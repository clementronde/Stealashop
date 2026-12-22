--!strict
-- StarterPackOfferController (client ; L-467 parties 6, 7 et 8, Clément 26/11 « 3 minutes après la fin du tuto », décisions
-- de Cantin du 15/12 tard ; Features.StarterPackAuto / StarterPackAutoDev, file : Features.AutoOfferQueue / …Dev).
--
-- Le serveur décide (MonetizationService.StarterAuto) : une seule fois par profil, Shared/AutoOffer.StarterDelay s après la
-- fin du tuto ou l'arrivée, si l'offre d'1 h court encore et que le pack n'est pas acheté, il pose l'attribut
-- StarterPackAutoOpen du Player. Ce contrôleur ouvre alors l'offre dès que le joueur est libre : jamais pendant le tuto
-- (attribut TutorialStep > 0), une poursuite ou une ouverture de colis (masque de Controllers/UI/HudMask), ni par-dessus une
-- autre fenêtre (Shared/FreeGiftAutoOpen.OtherWindow) ; file allumée, à son tour (Shared/AutoOffer : 3 min entre deux
-- ouvertures automatiques, le Starter Pack avant le Free Gift). L'offre finie entre-temps (achetée, heure écoulée :
-- StarterPackEndsAt retiré) : rien ne s'ouvre.
--
-- Écran : UI_StarterPack de Clément (Card, Card.BuyButton.Price.Amount, Card.Timer, NoThanksButton rouge), cherché par nom
-- dans l'écran : prix de Config/Monetization, compte à rebours depuis StarterPackEndsAt (« Ends in m:ss », comme la carte
-- Featured), BuyButton → fenêtre d'achat du produit StarterPack (reçu inchangé : MonetizationService), NoThanksButton ou fin
-- de l'offre → fermé. En attendant cet écran : la boutique Robux (RobuxShopController.Open, liste en haut : la carte
-- Featured du pack, ou la caisse si elle est en vente), dont la croix tient lieu de NO THANKS.
-- Coupé : rien ne s'ouvre (le serveur ne pose d'ailleurs pas l'attribut).
-- Un seul des deux interrupteurs : StarterPackAuto sans AutoOfferQueue, le pack s'ouvre dès que le joueur est libre, sans
-- écart ni priorité (le Free Gift garde sa seule garde : il peut s'ouvrir juste avant ou juste après) ; AutoOfferQueue
-- sans StarterPackAuto, le Free Gift seul, comme avant (aucune autre offre ouverte seule à attendre).
-- Aucun écran ne s'ouvre alors que rien ne bloque (UI absente, boutique pas prête) : nouvel essai à chaque tour, mais le
-- pack cesse de passer avant le Free Gift.
--
-- Cantin 22/12 (Features.OneOfferAtATime, Controllers/UI/OfferGate) : file commune à toutes les sollicitations (20 s après la
-- fin de la précédente), et jamais non plus en portant un objet ou dans un magasin ; coupée : la file d'avant (AutoOfferQueue).
--
-- Features.ScreenFixes2212 : un masque du HUD n'arrête plus le compte à rebours, et l'offre fermée ou finie sous un masque ne
-- revient pas.
--
-- API : StarterPackOfferController.Start() (Loader).
--       StarterPackOfferController.Close()   L-974 : ferme UI_StarterPack comme NoThanksButton (ButtonB, Config/Gamepad.Popups).

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local features = require(Config:WaitForChild("Features")) :: any
local Monetization = require(Config:WaitForChild("Monetization"))

local localPlayer = Players.LocalPlayer

local KEY = "StarterPack" -- Shared/AutoOffer.Priority, Config/Monetization.ProductByKey
local AUTO_ATTRIBUTE = "StarterPackAutoOpen" -- MonetizationService.StarterAuto.Attribute
local ENDS_ATTRIBUTE = "StarterPackEndsAt" -- MonetizationService (STARTER_ATTRIBUTE)
local SCREEN = "UI_StarterPack"
local SHOP_SCREEN = "UI_RobuxShop_v2" -- RobuxShopController (SCREEN)
local TIMER_TEXT = "Ends in %s" -- comme la carte Featured (RobuxShopController)
local REFRESH = 0.5

-- Module facultatif (bancs à liste de modules fixe) : nil s'il manque ou s'il est en erreur.
local function optional(parent: Instance?, name: string): any
	local module = if parent then parent:FindFirstChild(name) else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

local AutoOffer = optional(Shared, "AutoOffer")
local FreeGiftAutoOpen = optional(Shared, "FreeGiftAutoOpen") -- OtherWindow : une autre fenêtre allumée
local isDevGame = (function(): boolean
	local ids = optional(Config, "ProductIds")
	return ids ~= nil and ids.IsDev == true
end)()

local StarterPackOfferController = {}

local done = false
local running = false
local yielded = false -- un essai d'ouverture a échoué sans blocage : plus de priorité sur le Free Gift (AutoOffer.Want)
local uiFolder: Instance? = nil
local hudMask: any = nil
local motion: any = nil

local function switchOn(name: string): boolean
	return features[name] == true or (features[name .. "Dev"] == true and isDevGame)
end

local function ui(name: string): any
	uiFolder = uiFolder or script.Parent:FindFirstChild("UI")
	return optional(uiFolder, name)
end

local function serverNow(): number
	return Workspace:GetServerTimeNow()
end

-- Fin de l'offre (heure serveur), nil si elle n'est plus proposée.
local function endsAt(): number?
	local value = localPlayer:GetAttribute(ENDS_ATTRIBUTE)
	return if type(value) == "number" and value > serverNow() then value else nil
end

local function playerGui(): Instance?
	return localPlayer:FindFirstChildOfClass("PlayerGui")
end

-- Tuto en cours, masque du HUD (poursuite, ouverture de colis, cinématique) ou autre fenêtre allumée.
local function blocked(): boolean
	local step = localPlayer:GetAttribute("TutorialStep")
	if type(step) == "number" and step > 0 then
		return true
	end
	if hudMask == nil then
		hudMask = ui("HudMask") or false
	end
	if hudMask ~= false and type(hudMask.IsActive) == "function" and (hudMask :: any).IsActive() == true then
		return true
	end
	return FreeGiftAutoOpen ~= nil and FreeGiftAutoOpen.OtherWindow(playerGui(), nil) == true
end

local function duration(seconds: number): string
	local whole = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", whole // 60, whole % 60)
end

local function setText(object: Instance?, text: string)
	if object and (object:IsA("TextLabel") or object:IsA("TextButton")) and (object :: any).Text ~= text then
		(object :: any).Text = text
	end
end

-- Features.ScreenFixes2212 : Controllers/UI/HudMask, par qui l'écran se lit et s'écrit ; nil coupé ou sans lui (Enabled, comme avant).
local function maskApi(): any
	local api = ui("HudMask")
	return if api ~= nil and (api :: any).FixesOn ~= nil and (api :: any).FixesOn() then api else nil
end

local function isShown(gui: ScreenGui): boolean
	local api = maskApi()
	return if api then api.IsShown(gui) else gui.Enabled
end

local function close(gui: ScreenGui)
	if motion == nil then
		motion = ui("Motion") or false
	end
	local api = maskApi()
	if motion ~= false and api then
		motion.Close(gui, function()
			api.SetShown(gui, false) -- fin
		end)
	elseif motion ~= false then
		motion.Close(gui)
	elseif api then
		api.SetShown(gui, false)
	else
		gui.Enabled = false
	end
end

local function buy()
	local product = Monetization.ProductByKey[KEY]
	if product == nil or not product.Ready or product.Id == 0 or endsAt() == nil or Monetization.PurchasesBlocked() then
		return
	end
	local ok, err = pcall(function()
		MarketplaceService:PromptProductPurchase(localPlayer, product.Id)
	end)
	if not ok then
		warn(`[StarterPackOffer] fenêtre d'achat du Starter Pack : {err}`)
	end
end

local function click(button: Instance?, fn: () -> ())
	if button == nil or not button:IsA("GuiButton") then
		return
	end
	if motion == nil then
		motion = ui("Motion") or false
	end
	if motion ~= false and type(motion.Activated) == "function" then
		(motion :: any).Activated(button):Connect(function()
			fn()
		end)
	else
		(button :: GuiButton).Activated:Connect(function()
			fn()
		end)
	end
end

-- UI_StarterPack de Clément : branché une fois, ouvert, compte à rebours tant qu'il est allumé.
local bound: { [ScreenGui]: boolean } = {}
local function openScreen(gui: ScreenGui)
	local card = gui:FindFirstChild("Card", true)
	if not bound[gui] then
		bound[gui] = true
		local buyButton = if card then card:FindFirstChild("BuyButton", true) else nil
		click(buyButton, buy)
		click(gui:FindFirstChild("NoThanksButton", true), function()
			close(gui)
		end)
		local product = Monetization.ProductByKey[KEY]
		local price = if buyButton then buyButton:FindFirstChild("Price", true) else nil
		if product and price then
			setText(price:FindFirstChild("Amount"), tostring(product.Price))
		end
	end
	if motion == nil then
		motion = ui("Motion") or false
	end
	if motion ~= false then
		motion.Open(gui)
	else
		gui.Enabled = true
	end
	local timer = if card then card:FindFirstChild("Timer", true) else nil
	task.spawn(function()
		while isShown(gui) and gui.Parent ~= nil do
			-- Fermée par une autre fenêtre (Motion.Open) dont le masque l'a prise en pleine sortie : elle ne revient pas.
			local api = maskApi()
			if api and motion ~= false and motion.GetState(gui) == "Closed" then
				api.SetShown(gui, false)
				return
			end
			local ends = endsAt()
			if ends == nil then
				close(gui) -- achetée ou heure écoulée
				return
			end
			setText(timer, string.format(TIMER_TEXT, duration(ends - serverNow())))
			task.wait(REFRESH)
		end
	end)
end

-- Ouvre l'offre ; vrai si un écran s'est ouvert.
local function open(): boolean
	local gui = playerGui()
	local screen = if gui then gui:FindFirstChild(SCREEN) else nil
	if screen and screen:IsA("ScreenGui") then
		openScreen(screen)
		return screen.Enabled
	end
	local shop = optional(script.Parent, "RobuxShopController")
	if shop == nil or type(shop.Open) ~= "function" then
		return false
	end
	(shop :: any).Open()
	local shopGui = if gui then gui:FindFirstChild(SHOP_SCREEN) else nil
	return shopGui ~= nil and shopGui:IsA("ScreenGui") and shopGui.Enabled
end

-- File commune (22/12) : même règle que step, par OfferGate.
local function stepShared(gate: any)
	if not switchOn("StarterPackAuto") or endsAt() == nil then
		gate.Want(KEY, false)
		done = endsAt() == nil
		return
	end
	if not yielded then
		gate.Want(KEY, true)
	end
	if gate.Busy() or not gate.Turn(KEY) then
		return
	end
	if not open() then
		yielded = true -- rien ne bloque mais aucun écran : on réessaie sans retenir les autres
		gate.Want(KEY, false)
		return
	end
	done = true
	gate.Show(KEY)
	local gui = playerGui()
	local own = if gui then gui:FindFirstChild(SCREEN) else nil
	local shown = if own and own:IsA("ScreenGui") then own else (if gui then gui:FindFirstChild(SHOP_SCREEN) else nil)
	if shown and shown:IsA("ScreenGui") then
		gate.HideWhenClosed(KEY, shown)
	else
		gate.Hide(KEY)
	end
end

local function step()
	local gate = ui("OfferGate")
	if gate ~= nil and gate.On() then
		stepShared(gate)
		return
	end
	local queue = AutoOffer ~= nil and switchOn("AutoOfferQueue")
	if not switchOn("StarterPackAuto") or endsAt() == nil then
		if AutoOffer then
			AutoOffer.Want(KEY, false)
		end
		done = endsAt() == nil -- offre finie : plus rien ; coupé en route : on attend sans bloquer les autres
		return
	end
	if queue and not yielded then
		AutoOffer.Want(KEY, true) -- passe avant le Free Gift même s'il doit attendre (masque, fenêtre)
	end
	if blocked() or (queue and not AutoOffer.CanOpen(KEY, os.clock())) then
		return
	end
	if open() then
		done = true
		if queue then
			AutoOffer.Opened(KEY, os.clock())
		elseif AutoOffer then
			AutoOffer.Want(KEY, false)
		end
	elseif AutoOffer then
		-- Rien ne bloque mais aucun écran ne s'ouvre (UI absente, boutique pas prête) : on réessaie sans priorité, pour ne pas
		-- retenir le Free Gift jusqu'à la fin de l'offre.
		yielded = true
		AutoOffer.Want(KEY, false)
	end
end

local function begin()
	if running or done or localPlayer:GetAttribute(AUTO_ATTRIBUTE) ~= true then
		return
	end
	running = true
	task.spawn(function()
		while not done do
			step()
			if not done then
				task.wait(REFRESH)
			end
		end
		running = false
	end)
end

-- L-974 : refus sans achat, comme NoThanksButton (GamepadController, ButtonB).
function StarterPackOfferController.Close()
	local gui = playerGui()
	local screen = if gui then gui:FindFirstChild(SCREEN) else nil
	if screen and screen:IsA("ScreenGui") and isShown(screen) then
		close(screen)
	end
end

function StarterPackOfferController.Start()
	localPlayer:GetAttributeChangedSignal(AUTO_ATTRIBUTE):Connect(begin)
	begin()
end

return StarterPackOfferController
