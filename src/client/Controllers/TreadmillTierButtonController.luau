--!strict
-- TreadmillTierButtonController (client ; Clément via Cantin, 11/12, jeu public : « Quand le joueur marche sur le tapis,
-- on voit un bouton, en dessous du display, pour dire : tu peux gagner 2 fois plus de Speed. Ensuite pareil pour le ×4,
-- le ×8, etc. jusqu'à ×64. Et il disparaît après ×64. »). Interrupteur Features.TreadmillTierButton /
-- TreadmillTierButtonDev, seulement avec l'échelle Speed (Features.TrainingTiers, Monetization.TrainingTiers.Enabled).
--
-- Le « display » du tapis : le panneau d'amélioration UpgradeSign posé par UpgradeController au-dessus de l'UpgradePoint
-- du tapis de la boutique du joueur (copie dans Workspace/UpgradeSigns, pièce Board : « Lv 1 → 2 », « +1/s > +2/s »,
-- BuyButton). Le bouton se pose juste sous Board (UpgradeController.GetTreadmillBoard) ; sans panneau (UpgradeSign absent,
-- repli sur les invites), au-dessus du UsePoint du tapis.
--
-- Pendant une séance au tapis (attribut TrainingMachine = "Treadmill" du Player, posé par TrainingService), le bouton
-- propose le palier juste au-dessus du plus haut possédé (Pass<Clé>, achat hors jeu compris) : « ×2 SPEED », puis ×4,
-- ×8, ×16, ×32, ×64 ; rien une fois ×64 possédé, rien hors du tapis. Il attend que le serveur connaisse la possession
-- de chaque palier créé (PassKnown<Clé>, comme le bouton x2 SPEED du HUD), pour ne jamais proposer un palier déjà possédé.
-- Prix et achat : ceux de la vue des paliers de la boutique Robux (RobuxShopController.TiersApi : prix lu chez Roblox,
-- même fenêtre d'achat PromptGamePassPurchase) ; boutique pas branchée, jeu TEST, vitrine ou achats fermés : pas de
-- bouton (comme le HUD). Le serveur décide de tout : l'effet arrive par les attributs Pass<Clé>, et le bouton passe seul
-- au palier suivant.
--
-- Visuel : une copie du SpeedBoostButton de Clément (UI_HUD, « ONLY ⏣ 49 ») dans un BillboardGui du code, textes de la
-- copie seulement (Label et LabelShadow : « ×N SPEED », Price.Amount : le prix) ; sans ce bouton (ou sans Label), un
-- bouton du code aux mêmes noms (attribut CodeFallback). Taille fixe en pixels (≥ 44 px de haut sur téléphone).
--
-- L-835 (Clément, 12/12 ; Features.OffersUnderDisplay / OffersUnderDisplayDev) : allumé, plus de billboard sous le panneau
-- du tapis (aucun BB_TreadmillTier créé) : la même offre est montrée par le HUD, dans la colonne de droite sous
-- DisplayedButton (HudMenuController, bouton SpeedBoostButton, textes et achat par HudOffer / BuyOffer ci-dessous).
-- Coupé : le billboard, comme avant.
--
-- API :
--   TreadmillTierButtonController.OfferKey(attribute) -> string?   clé du gamepass proposé, `attribute(nom)` lisant les
--                                                                    attributs du Player (bancs)
--   TreadmillTierButtonController.OffersUnderDisplay() -> boolean  interrupteur L-835
--   TreadmillTierButtonController.TierEnabled() -> boolean         bouton du palier suivant allumé (échelle Speed comprise)
--   TreadmillTierButtonController.HudOffer() -> { Key, Label, Price }?   offre à montrer sous Display (tapis, palier connu,
--                                                                    achats ouverts), nil sinon
--   TreadmillTierButtonController.BuyOffer(key)                    ouvre l'achat si l'offre est encore celle de `key`

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Features = require(Config:WaitForChild("Features")) :: any
local ProductIds = require(Config:WaitForChild("ProductIds")) :: any
local Monetization = require(Config:WaitForChild("Monetization")) :: any
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find")) :: any
-- F-048 : repli signalé en DEV (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()

type TiersApi = {
	price: (id: number) -> number?,
	buy: (key: string) -> (),
	unavailable: () -> string?,
}

local MACHINE_ATTRIBUTE = "TrainingMachine" -- TrainingService
local MACHINE_TREADMILL = "Treadmill"
local PASS_PREFIX = "Pass" -- MonetizationService : Pass<Clé>
local PASS_KNOWN_PREFIX = "PassKnown" -- MonetizationService : réponse de Roblox reçue pour ce gamepass
local TREADMILL_TAG = "Treadmill"
local PLOT_TAG = "PlayerPlot"
local OWNER_ATTRIBUTE = "OwnerUserId"
local HUD_NAME = "UI_HUD"
local HUD_BUTTON = "SpeedBoostButton" -- bouton x2 SPEED de Clément (L-303)
local GUI_NAME = "BB_TreadmillTier"
local CODE_FALLBACK_ATTRIBUTE = "CodeFallback"
-- Textes en anglais (L-036), V0 du chef code (11/12) : « ×N SPEED » comme la demande de Clément.
local TEXT = { Label = "×%d SPEED", Buy = "Buy" }
-- V0 proposés, absents du doc : taille du bouton (px, ≥ 44 de haut), écart sous Board (studs), hauteur au-dessus du
-- UsePoint sans panneau (studs), distance d'affichage (studs), rythme de mise à jour (s).
local SIZE = Vector2.new(190, 58)
local GAP = 0.3
local NO_SIGN_HEIGHT = 7.5
local MAX_DISTANCE = 80
local REFRESH = 0.25
local FALLBACK_COLOR = Color3.fromHex("F2553A") -- CardColor du ×2 Speed (Config/Monetization)

local TreadmillTierButtonController = {}

local localPlayer = Players.LocalPlayer
local gui: BillboardGui? = nil
local button: GuiButton? = nil
local shownKey: string? = nil
local upgradeApi: any = nil
local shopApi: any = nil

local function readAttribute(name: string): any
	return localPlayer:GetAttribute(name)
end

local function switchOn(): boolean
	return Features.TreadmillTierButton == true or (Features.TreadmillTierButtonDev == true and ProductIds.IsDev == true)
end

function TreadmillTierButtonController.OffersUnderDisplay(): boolean
	return Features.OffersUnderDisplay == true or (Features.OffersUnderDisplayDev == true and ProductIds.IsDev == true)
end

function TreadmillTierButtonController.TierEnabled(): boolean
	local tiers = Monetization.TrainingTiers
	return switchOn() and tiers ~= nil and tiers.Enabled == true
end

function TreadmillTierButtonController.OfferKey(attribute: (name: string) -> any): string?
	local tiers = Monetization.TrainingTiers
	if not switchOn() or tiers == nil or tiers.Enabled ~= true then
		return nil
	end
	-- L-821 : pas d'offre payante pendant le tuto (Features.TutorialNoPaidOffers) ; elle revient à la fin du tuto.
	if Monetization.TutorialNoPaidOffersAt(attribute("TutorialStep")) then
		return nil
	end
	if attribute(MACHINE_ATTRIBUTE) ~= MACHINE_TREADMILL then
		return nil
	end
	local highest = 0
	for index, step in tiers.Ladder do
		local pass = Monetization.PassByKey[step.Key]
		if pass and pass.Id > 0 and attribute(PASS_KNOWN_PREFIX .. step.Key) ~= true then
			return nil -- possession pas encore connue : rien plutôt qu'un palier peut-être déjà possédé
		end
		if attribute(PASS_PREFIX .. step.Key) == true then
			highest = index
		end
	end
	local nextStep = tiers.Ladder[highest + 1]
	if nextStep == nil then
		return nil -- ×64 possédé
	end
	local pass = Monetization.PassByKey[nextStep.Key]
	if pass == nil or pass.Ready ~= true or pass.Id <= 0 then
		return nil
	end
	return nextStep.Key
end

-- Contrôleurs voisins (déjà chargés par le Loader), lus sans erreur s'ils manquent.
local function sibling(name: string, field: string): any
	local module = script.Parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" and type((result :: any)[field]) == "function" then result else nil
end

local function tiersApi(): TiersApi?
	shopApi = shopApi or sibling("RobuxShopController", "TiersApi")
	if shopApi == nil then
		return nil
	end
	local ok, api = pcall(shopApi.TiersApi)
	return if ok and type(api) == "table" then api :: any else nil
end

local function priceText(pass: any, api: TiersApi): string
	local price = api.price(pass.Id)
	return if price then tostring(math.floor(price)) elseif Monetization.PriceStrict then TEXT.Buy else tostring(pass.Price)
end

function TreadmillTierButtonController.HudOffer(): { Key: string, Label: string, Price: string }?
	local key = TreadmillTierButtonController.OfferKey(readAttribute)
	local api = if key then tiersApi() else nil
	if key == nil or api == nil or api.unavailable() ~= nil then
		return nil
	end
	local pass = Monetization.PassByKey[key]
	return { Key = key, Label = string.format(TEXT.Label, math.floor(pass.Multiplier or 1)), Price = priceText(pass, api) }
end

function TreadmillTierButtonController.BuyOffer(key: string)
	local api = tiersApi()
	if api and api.unavailable() == nil and TreadmillTierButtonController.OfferKey(readAttribute) == key then
		api.buy(key) -- même chemin que la vue des paliers de la boutique Robux (PromptGamePassPurchase)
	end
end

-- Point du bouton : (adornee, décalage en studs, monde) sous Board, sinon au-dessus du UsePoint du tapis.
local function anchor(): (Instance?, Vector3)
	upgradeApi = upgradeApi or sibling("UpgradeController", "GetTreadmillBoard")
	local board: BasePart? = nil
	if upgradeApi then
		local ok, found = pcall(upgradeApi.GetTreadmillBoard)
		local candidate: any = if ok then found else nil
		if typeof(candidate) == "Instance" and (candidate :: Instance):IsA("BasePart") then
			board = candidate :: BasePart
		end
	end
	if board then
		local cf, size = board.CFrame, board.Size
		local halfY = (math.abs(cf.RightVector.Y) * size.X + math.abs(cf.UpVector.Y) * size.Y + math.abs(cf.LookVector.Y) * size.Z) / 2
		return board, Vector3.new(0, -(halfY + GAP), 0)
	end
	for _, plot in CollectionService:GetTagged(PLOT_TAG) do
		if plot:GetAttribute(OWNER_ATTRIBUTE) == localPlayer.UserId then
			for _, machine in CollectionService:GetTagged(TREADMILL_TAG) do
				local point = if machine:IsDescendantOf(plot) then Find.path(machine, "UsePoint") else nil
				if point and point:IsA("Attachment") then
					return point, Vector3.new(0, NO_SIGN_HEIGHT, 0)
				end
			end
		end
	end
	return nil, Vector3.zero
end

local function newLabel(name: string, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.Text = ""
	label.Parent = parent
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1.5
	stroke.Color = Color3.fromRGB(40, 20, 10)
	stroke.Parent = label
	return label
end

-- Bouton du code, aux noms du SpeedBoostButton de Clément (Label, Price.Amount).
local function buildFallback(): GuiButton
	local made = Instance.new("TextButton")
	made.Text = ""
	made.AutoButtonColor = true
	made.BackgroundColor3 = FALLBACK_COLOR
	made:SetAttribute(CODE_FALLBACK_ATTRIBUTE, true)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.2, 0)
	corner.Parent = made
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = Color3.fromRGB(60, 20, 10)
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = made
	local label = newLabel("Label", made)
	label.Position = UDim2.fromScale(0.05, 0.06)
	label.Size = UDim2.fromScale(0.9, 0.52)
	local price = Instance.new("Frame")
	price.Name = "Price"
	price.BackgroundTransparency = 1
	price.Position = UDim2.fromScale(0.15, 0.6)
	price.Size = UDim2.fromScale(0.7, 0.34)
	price.Parent = made
	local currency = newLabel("RobuxIcon", price)
	currency.Text = "R$"
	currency.TextColor3 = Color3.fromRGB(255, 215, 80)
	currency.Size = UDim2.fromScale(0.3, 1)
	local amount = newLabel("Amount", price)
	amount.TextColor3 = Color3.fromRGB(255, 215, 80)
	amount.TextXAlignment = Enum.TextXAlignment.Left
	amount.Position = UDim2.fromScale(0.34, 0)
	amount.Size = UDim2.fromScale(0.66, 1)
	return made
end

-- Copie du SpeedBoostButton de Clément, ou nil (absent, ou sans Label).
local function copyOfHudButton(): GuiButton?
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local hud = if playerGui then playerGui:FindFirstChild(HUD_NAME) else nil
	local found = if hud then hud:FindFirstChild(HUD_BUTTON, true) else nil
	local label: Instance? = if found then Find.path(found, "Label") else nil
	if found == nil or not found:IsA("GuiButton") or label == nil or not label:IsA("TextLabel") then
		return nil
	end
	local copy = (found :: GuiButton):Clone()
	for _, descendant in copy:GetDescendants() do
		if descendant:IsA("LuaSourceContainer") then
			descendant:Destroy() -- jamais de script dans l'UI ; par sûreté sur la copie
		end
	end
	return copy
end

-- Signal de clic de Controllers/UI/Motion.Activated (a290, L-270 : relâché dans le bord du bouton écrasé compris) ; sans
-- Motion (banc), l'Activated de Roblox. Même aide que HudMenuController.
local function clicked(target: GuiButton): RBXScriptSignal
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("Motion") else nil
	if module and module:IsA("ModuleScript") then
		local ok, motion = pcall(require, module)
		if ok and type(motion) == "table" and type((motion :: any).Activated) == "function" then
			return (motion :: any).Activated(target)
		end
	end
	return target.Activated
end

local function ensureGui(): (BillboardGui?, GuiButton?)
	local current, currentButton = gui, button
	if current and current.Parent and currentButton and currentButton.Parent == current then
		return current, currentButton
	end
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return nil, nil
	end
	if current then
		current:Destroy()
	end
	local made = Instance.new("BillboardGui")
	made.Name = GUI_NAME
	made.ResetOnSpawn = false
	made.Active = true
	made.AlwaysOnTop = true
	made.LightInfluence = 0
	made.MaxDistance = MAX_DISTANCE
	made.Size = UDim2.fromOffset(SIZE.X, SIZE.Y)
	made.SizeOffset = Vector2.new(0, -0.5) -- le haut du bouton au point : sous le panneau
	made.Enabled = false
	local copied = copyOfHudButton()
	if copied == nil then
		FallbackSignal.Report(
			"TreadmillTierButton",
			`élément {HUD_BUTTON} (bouton avec Label) manquant : bouton gris du code`,
			`PlayerGui.{HUD_NAME}.{HUD_BUTTON}`
		)
	end
	local pick = copied or buildFallback()
	pick.Name = "TierButton"
	pick.AnchorPoint = Vector2.zero
	pick.Position = UDim2.fromScale(0, 0)
	pick.Size = UDim2.fromScale(1, 1)
	pick.Visible = true
	pick.Active = true
	pick.Parent = made
	clicked(pick):Connect(function()
		local key = shownKey
		local api = tiersApi()
		if key and api and api.unavailable() == nil and TreadmillTierButtonController.OfferKey(readAttribute) == key then
			api.buy(key) -- même chemin que la vue des paliers de la boutique Robux (PromptGamePassPurchase)
		end
	end)
	made.Parent = playerGui
	gui, button, shownKey = made, pick, nil
	return made, pick
end

local function setText(root: Instance, path: string, text: string)
	local label = Find.path(root, path)
	if label and (label:IsA("TextLabel") or label:IsA("TextButton")) and (label :: any).Text ~= text then
		(label :: any).Text = text
	end
end

local function hide()
	local current = gui
	if current and current.Enabled then
		current.Enabled = false
	end
end

local function refresh()
	-- L-835 : sous Display (HUD), jamais de billboard.
	if TreadmillTierButtonController.OffersUnderDisplay() then
		hide()
		return
	end
	local key = TreadmillTierButtonController.OfferKey(readAttribute)
	local api = if key then tiersApi() else nil
	if key == nil or api == nil or api.unavailable() ~= nil then
		hide()
		return
	end
	local adornee, offset = anchor()
	if adornee == nil then
		hide()
		return
	end
	local current, currentButton = ensureGui()
	if current == nil or currentButton == nil then
		return
	end
	local pass = Monetization.PassByKey[key]
	local priceLabel = priceText(pass, api)
	local labelText = string.format(TEXT.Label, math.floor(pass.Multiplier or 1))
	setText(currentButton, "Label", labelText)
	setText(currentButton, "LabelShadow", labelText)
	setText(currentButton, "Price.Amount", priceLabel)
	shownKey = key
	if current.Adornee ~= adornee then
		current.Adornee = adornee
	end
	if current.StudsOffsetWorldSpace ~= offset then
		current.StudsOffsetWorldSpace = offset
	end
	if not current.Enabled then
		current.Enabled = true
	end
end

function TreadmillTierButtonController.Start()
	task.spawn(function()
		while true do
			local ok, err = pcall(refresh :: any)
			if not ok then
				warn(`[TreadmillTierButton] {err}`)
				task.wait(5)
			end
			task.wait(REFRESH)
		end
	end)
end

return TreadmillTierButtonController
