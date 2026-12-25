--!strict
-- ExclusiveShowcaseController (L-548, Clément 28/11 ; client) : la caisse exclusive du hub, ENV_Hub_ExclusiveShowcase
-- posé par Clément (place v1663). Noms et valeurs : Config/Hub.Showcase ; lot et chances : Config/Monetization.Crate.
-- Seulement avec Features.ExclusiveShowcase (partout) ou ExclusiveShowcaseDev dans le jeu DEV (Config/ProductIds.IsDev) ;
-- coupé : Start ne branche rien, la caisse reste immobile, sans billboard ni achat.
--
--   - billboard : BB_ExclusiveShowcase (gabarit de Clément sous ReplicatedStorage/Assets) cloné dans le PlayerGui (un
--     billboard du Workspace ne reçoit pas les clics), Adornee = Root.LabelPoint du modèle. Montré seulement quand la caisse
--     se vend ici comme dans la boutique Robux : Monetization.Crate.Live, des chances, et PolicyService qui permet les
--     objets payants au hasard pour ce joueur (lu une fois ; erreur : caché). Prix du lot de Showcase.PackCount
--     (Monetization.Crate.Packs) dans Root.BuyButton.Content.Price, chances dans Root.Odds.Odd_n.Chance, écrites comme
--     la boutique ; lot pas en vente (Crate.Ready faux, Id à 0 dans ce jeu) : « Soon » ; jeu TEST : « Not available in
--     test » ;
--   - achat : marcher sur PromptPart (entrée dans sa boîte, règles de Shared/HubZone : une fois par approche ; un
--     personnage qui apparaît dedans n'ouvre rien) ou cliquer Root.BuyButton ouvre la fenêtre d'achat de Roblox du
--     produit de ce lot (MarketplaceService:PromptProductPurchase), le chemin même des cartes de la caisse dans la
--     boutique : le reçu est celui de MonetizationService (Crate<Count>), aucun nouveau remote, rien d'autre n'est
--     envoyé. Lot pas en vente : pas de fenêtre, une ligne dans la sortie (une fois par raison). Cantin 17/12, L-935 point 33
--     (Features.ShowcaseOpensShop) : à la place, la boutique Robux s'ouvre sur la section de la caisse (voir `use`) ;
--   - mouvement : à moins de Showcase.AnimDistance studs de la caméra, CrateDisplay.ExclusiveCrate tourne autour de la
--     verticale du pivot de CrateDisplay (un tour en SpinPeriod s) et flotte de ± FloatHeight (sinus de FloatPeriod s),
--     en gardant sa pente : PivotTo depuis la pose de Clément lue une fois (rien ne s'accumule). FxAnchor ne bouge pas.
-- Seuls sont touchés : la copie du billboard (Adornee, Active, ResetOnSpawn, textes du prix et des chances) et le pivot
-- local de la caisse ; jamais un modèle ni une UI de Clément. Avec StreamingEnabled, le modèle et ses pièces arrivent et
-- repartent : relus à chaque pas.
--
-- API (client) :
--   ExclusiveShowcaseController.GetState() -> { Showcases: number, Billboards: number, Prompts: number, ShopOpens: number }
--       pour un test

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Features = require(Config:WaitForChild("Features"))
local Hub = require(Config:WaitForChild("Hub"))
local Settings = require(Config:WaitForChild("Settings"))
local Monetization = require(Config:WaitForChild("Monetization"))
local ProductIds = require(Config:WaitForChild("ProductIds"))
local HubZone = require(Shared:WaitForChild("HubZone"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local PerfLite = require(Shared:WaitForChild("PerfLite")) -- Cantin 18/12 (MobilePerfLite)
local SHOWCASE_VIEW_RADIUS = 12 -- V0 : studs autour de l'axe (caisse, rotation, flottement)

-- Cantin 22/12 (mobile, ClientRepeatLite) : au-delà de MaxDistance + LUCK_MARGIN studs, le billboard n'est pas dessiné : la
-- chance du joueur n'est pas recalculée à chaque pas ; elle l'est à l'image même où la caméra revient en deçà (animate).
local LUCK_MARGIN = 60 -- V0, studs

-- Cantin 22/12 (mobile ; Features.ClientScanQuery / ClientScanQueryDev, lu à chaque parcours) : recherche faite par le moteur
-- (QueryDescendants : #Nom ou classes, IsA) au lieu de lire toute la map en Luau ; coupé, module ou méthode absents :
-- GetDescendants, comme avant. L'appelant refait toujours son propre test.
local scanQuery: () -> boolean = function(): boolean
	return false
end
pcall(function()
	scanQuery = (require((Shared :: any):FindFirstChild("PerfLite")) :: any).Watch("ClientScanQuery")
end)
local function scan(selector: string): { Instance }
	if scanQuery() then
		local ok, found = pcall(function(): any
			return (Workspace :: any):QueryDescendants(selector)
		end)
		if ok and type(found) == "table" then
			return found
		end
	end
	return Workspace:GetDescendants()
end

-- Cantin 22/12 (mobile ; Features.ClientRepeatLite / ClientRepeatLiteDev) : chances des cases pas recalculées tant que la
-- caisse est trop loin pour être lue.
local repeatLite: () -> boolean = function(): boolean
	return false
end
pcall(function() -- facultatif (faux arbres des bancs) : absent, comme avant
	repeatLite = (require((Shared :: any):FindFirstChild("PerfLite")) :: any).Watch("ClientRepeatLite")
end)

type CratePack = Monetization.CratePack

type Showcase = {
	model: Instance, -- Model (ou Folder)
	crate: Instance?, -- Model ou pièce
	rel: CFrame?, -- pose de Clément dans le repère de l'axe (lue une fois)
	axis: Vector3?, -- point de l'axe vertical (pivot de CrateDisplay)
	billboard: BillboardGui?,
	adornee: Instance?,
	promptPart: BasePart?,
	inside: boolean,
	tip: GuiObject?, -- Tooltip de case ouvert (ShowcaseTooltip), un seul à la fois
}

local SHOWCASE = Hub.Showcase
local CRATE = Monetization.Crate
local ASSETS = "Assets"
local CELLS_KEY = "cells" -- L-985 : clé de sayOnce, billboard qui ne correspond pas à la caisse

local localPlayer = Players.LocalPlayer
local showcases: { [Instance]: Showcase } = {}
local policy: "unknown" | "allowed" | "restricted" = "unknown"
local stateRoot: BasePart? = nil
local clock = 0
local luckAsleep = false -- ClientRepeatLite : chances pas recalculées au dernier pas (caisse trop loin)
local prompts = 0 -- fenêtres d'achat ouvertes (GetState)
local shopOpens = 0 -- L-935 point 33 : boutique ouverte sur la caisse (GetState)
local said: { [string]: boolean } = {}
local claimed: { [InputObject]: boolean } = setmetatable({}, { __mode = "k" }) :: any -- toucher posé sur une case (ShowcaseTooltip)

local ExclusiveShowcaseController = {}

local function sayOnce(key: string, message: string)
	if not said[key] then
		said[key] = true
		warn(`[ExclusiveShowcase] {message}`)
	end
end

local function enabled(): boolean
	return Features.ExclusiveShowcase == true or (Features.ExclusiveShowcaseDev == true and ProductIds.IsDev == true)
end

-- Le lot vendu ici, ou nil s'il n'est pas dans Monetization.Crate.Packs.
local function packOf(): CratePack?
	for _, pack in CRATE.Packs do
		if pack.Count == SHOWCASE.PackCount then
			return pack
		end
	end
	return nil
end

-- La caisse se montre ici : comme la section Crate de la boutique Robux. 01/12 (L-583) : et seulement si le SERVEUR a
-- lu la règle Roblox du compte et qu'elle permet les objets payants au hasard (attribut PaidRandomItems de
-- MonetizationService = « allowed » ; relu à chaque pas de la caisse, Hub.Tick).
-- L-985 (22/12) : et seulement si le billboard de Clément a exactement une case Odd_<n> par objet de la caisse (même règle
-- que la boutique) : un objet tirable pas affiché, ou une case en trop, fausserait l'information d'achat.
local cellsFit = false -- vu bon une fois ; tant que non, recompté chaque seconde (gabarit pas encore arrivé)
local cellsAt = 0 -- os.clock() du prochain compte
local function shown(): boolean
	if not (CRATE.Live == true and #CRATE.Odds > 0 and policy == "allowed" and localPlayer:GetAttribute("PaidRandomItems") == "allowed") then
		return false
	end
	if not cellsFit and os.clock() >= cellsAt then
		cellsAt = os.clock() + 1
		local assets = ReplicatedStorage:FindFirstChild(ASSETS)
		local template = if assets then Find.path(assets, SHOWCASE.Billboard) else nil
		local fits, count = false, 0
		if template then
			fits, count = Find.numbered(template, "Odd_", #CRATE.Odds)
		end
		cellsFit = fits
		if not fits then
			sayOnce(CELLS_KEY, `caisse du hub retirée de la vente : {count} case(s) Odd_<n> dans {SHOWCASE.Billboard}, {#CRATE.Odds} objets dans Monetization.Crate (Features.ExclusiveCrateFive et le billboard vont ensemble)`)
		end
	end
	return cellsFit
end

-- Chef code (07/12) : achats Robux fermés MAINTENANT (Monetization.PurchasesBlocked : jeu TEST, séance V1 candidate du
-- jeu DEV publié, ou client du jeu DEV publié qui n'a pas encore reçu l'état du serveur). Lu à chaque appel, jamais gardé.
local function purchasesOff(): boolean
	local blockedNow: (() -> (boolean, string?))? = (Monetization :: any).PurchasesBlocked
	if blockedNow ~= nil then
		return blockedNow() == true
	end
	return Monetization.PurchasesDisabled == true
end
-- Achats fermés à la dernière écriture des prix : quand ça change (état du serveur enfin reçu), `step` les réécrit.
local paintedOff = false
local paintedOdds = "" -- 18/12 (CrateLuck) : les chances écrites dans les cases (textes joints), pour ne réécrire qu'au changement

-- Raison pour laquelle le lot ne se vend pas maintenant, ou nil.
local function notForSale(pack: CratePack?): string?
	if not shown() then
		return "caisse cachée (Monetization.Crate.Live, chances, PolicyService ou règle du serveur PaidRandomItems)"
	elseif Monetization.PurchasesDisabled == true then
		return "jeu TEST (Config/ProductIds.PurchasesDisabled)"
	elseif purchasesOff() then
		return "achats fermés sur ce client (jeu DEV publié : état du serveur pas encore reçu, ou profil reçu en retard qui coupe les achats)"
	elseif pack == nil then
		return `aucun lot de {SHOWCASE.PackCount} dans Monetization.Crate.Packs`
	elseif CRATE.Ready ~= true then
		return "don pas encore codé (Monetization.Crate.Ready = false)"
	elseif pack.Id == 0 then
		return `produit Crate{pack.Count} à l'Id 0 dans ce jeu (Config/ProductIds : pas encore créé sur le Creator Hub)`
	end
	return nil
end

-- a290 (L-270) : signal de clic de Controllers/UI/Motion.Activated (relâché dans le bord du bouton écrasé par
-- Press = Squash compris, un seul clic par appui), comme les autres contrôleurs ; sans Motion (banc), l'Activated de Roblox.
local function clicked(button: GuiButton): RBXScriptSignal
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("Motion") else nil
	if module and module:IsA("ModuleScript") then
		local ok, motion = pcall(require, module)
		if ok and type(motion) == "table" and type((motion :: any).Activated) == "function" then
			return (motion :: any).Activated(button)
		end
	end
	return button.Activated
end

local function buy()
	local pack = packOf()
	local reason = notForSale(pack)
	if reason ~= nil or pack == nil then
		sayOnce(`buy:{reason}`, `pas de fenêtre d'achat du lot de {SHOWCASE.PackCount} : {reason}`)
		return
	end
	local id = pack.Id
	local ok, err = pcall(function()
		MarketplaceService:PromptProductPurchase(localPlayer, id)
	end)
	if ok then
		prompts += 1
	else
		sayOnce(`prompt:{err}`, `fenêtre d'achat du lot de {pack.Count} ({id}) : {err}`)
	end
end

-- Cantin 17/12, L-935 point 33 (Features.ShowcaseOpensShop, ShowcaseOpensShopDev dans le jeu DEV ; lu à chaque usage) :
-- marcher sur PromptPart ou cliquer BuyButton ouvre la boutique Robux sur la section de la caisse (RobuxShopController.OpenOn,
-- chemin des « + » du HUD), sans fenêtre d'achat. Caisse cachée ici (donc aussi dans la boutique) : rien, comme buy() ;
-- boutique pas branchée : buy(). Coupé : buy(), comme avant.
local function opensShop(): boolean
	return Features.ShowcaseOpensShop == true or (Features.ShowcaseOpensShopDev == true and ProductIds.IsDev == true)
end

local function use()
	if said[CELLS_KEY] and not shown() then
		return -- L-985 : déjà dit, une seule ligne
	end
	if not opensShop() then
		buy()
		return
	end
	if not shown() then
		sayOnce("shop:hidden", "boutique pas ouverte : caisse cachée (Monetization.Crate.Live, chances, PolicyService ou PaidRandomItems)")
		return
	end
	local module = script.Parent:FindFirstChild("RobuxShopController")
	if module and module:IsA("ModuleScript") then
		local ok, shop = pcall(require, module)
		if ok and type(shop) == "table" and type((shop :: any).OpenOn) == "function" and (shop :: any).OpenOn("Offers") == true then
			shopOpens += 1
			return
		end
	end
	sayOnce("shop:missing", "boutique Robux pas branchée : fenêtre d'achat directe du lot")
	buy()
end

------------------------------------------------------------------------------
-- Billboard
------------------------------------------------------------------------------

local function textHolder(element: Instance?): Instance?
	if element == nil then
		return nil
	end
	if element:IsA("TextLabel") or element:IsA("TextButton") or element:IsA("TextBox") then
		return element
	end
	return element:FindFirstChildWhichIsA("TextLabel", true)
end

local function setText(root: Instance, path: string, text: string)
	local holder = textHolder(Find.path(root, path))
	if holder and (holder :: any).Text ~= text then
		(holder :: any).Text = text
	end
end

-- Cantin 18/12 (Features.CrateLuck) : textes des cases à la chance actuelle du joueur (Shared/ChanceDetails.CrateTexts, les
-- nombres du tirage) ; nil : coupé ou module absent, Crate.Odds comme avant.
local function luckTexts(): { string }?
	local ok, texts = pcall(function(): any
		local details: any = (require :: any)(Shared:WaitForChild("ChanceDetails"))
		return details.CrateTexts(details.PartsOf(localPlayer))
	end)
	return if ok and type(texts) == "table" then texts else nil
end

local function paintBillboard(billboard: BillboardGui)
	local pack = packOf()
	paintedOff = purchasesOff()
	local lucky = luckTexts()
	paintedOdds = if lucky then table.concat(lucky, "|") else ""
	local price = if paintedOff
		then SHOWCASE.TestText
		elseif notForSale(pack) ~= nil or pack == nil then SHOWCASE.SoonText
		else tostring(math.floor(pack.Price))
	setText(billboard, SHOWCASE.Price, price)
	for index, chance in CRATE.Odds do
		local text = if chance == math.floor(chance) then string.format("%d%%", chance) else string.format("%.1f%%", chance)
		setText(billboard, string.format(SHOWCASE.Odd, index), if lucky and lucky[index] then lucky[index] else text)
	end
	-- Cantin 18/12 (L-966, Features.ShowcaseItemInfo) : chaque case du billboard reçoit aussi le nom et le revenu de base de
	-- son objet (10 kg, sans mutation : Formulas.ItemIncome), comme les cases de la boutique Robux ; les icônes restent celles
	-- de Clément. Coupé ou objet inconnu : textes de Clément inchangés.
	if Features.ShowcaseItemInfo == true then
		local ok, err = pcall(function()
			local Items: any = (require :: any)(Config:WaitForChild("Items"))
			local Formulas: any = (require :: any)(Config:WaitForChild("Formulas"))
			local Format: any = (require :: any)(Shared:WaitForChild("Format"))
			for index, itemId in CRATE.Items do
				local def = Items.ById[itemId]
				local odd = Find.path(billboard, string.format("Root.Odds.Odd_%d", index))
				if def and odd then
					setText(odd, "ItemName", def.DisplayName)
					local okIncome, income = pcall(Formulas.ItemIncome, itemId, nil)
					if okIncome and type(income) == "number" and income == income then
						setText(odd, "Income", `+{Format.money(income)}/s`)
					end
				end
			end
		end)
		if not ok then
			warn(`[ExclusiveShowcase] cases de la caisse : {err}`)
		end
	end
end

local function dropBillboard(showcase: Showcase)
	showcase.tip = nil
	local billboard = showcase.billboard
	if billboard then
		billboard:Destroy()
	end
	showcase.billboard = nil
	showcase.adornee = nil
end

-- Clément 18/12 (L-966, Features.ShowcaseTooltip, …Dev dans le jeu DEV ; lu à chaque événement) : survol (souris) ou toucher
-- (téléphone) d'une case Root.Odds.Odd_n du billboard ouvre son Tooltip (nom et revenu de l'objet), les autres restent
-- cachés ; sortie du survol, ou toucher ailleurs, le ferme. Aucun achat : BuyButton et PromptPart ne sont pas touchés.
local function tooltipOn(): boolean
	return Features.ShowcaseTooltip == true or (Features.ShowcaseTooltipDev == true and ProductIds.IsDev == true)
end

local function setTip(showcase: Showcase, tip: GuiObject?)
	local open = showcase.tip
	if open == tip then
		return
	end
	if open ~= nil then
		open.Visible = false
	end
	if tip ~= nil then
		tip.Visible = true
	end
	showcase.tip = tip
end

local function closeAllTips()
	for _, showcase in showcases do
		setTip(showcase, nil)
	end
end

-- UserInputService lu à la demande (un faux Roblox de banc peut ne pas l'avoir) ; absent : pas de survol ni de toucher ailleurs.
local function inputService(): any?
	local ok, service = pcall(function(): any
		return game:GetService("UserInputService")
	end)
	return if ok then service else nil
end

-- Dernier appareil utilisé : au doigt, Roblox émet aussi MouseEnter / MouseLeave, qui ne doivent pas refermer le Tooltip.
local function touching(): boolean
	local ok, last = pcall(function(): any
		return (inputService() :: any):GetLastInputType()
	end)
	return ok and last == Enum.UserInputType.Touch
end

local function wireTooltips(showcase: Showcase, billboard: BillboardGui)
	for index = 1, #CRATE.Odds do
		local odd = Find.path(billboard, string.format("Root.Odds.Odd_%d", index))
		local tip = if odd then odd:FindFirstChild("Tooltip") else nil
		if odd == nil or tip == nil or not odd:IsA("GuiObject") or not tip:IsA("GuiObject") then
			continue
		end
		local cell, bubble = odd :: GuiObject, tip :: GuiObject
		cell.MouseEnter:Connect(function()
			if tooltipOn() and not touching() then
				setTip(showcase, bubble)
			end
		end)
		cell.MouseLeave:Connect(function()
			if showcase.tip == bubble and not touching() then
				setTip(showcase, nil)
			end
		end)
		cell.InputBegan:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.Touch then
				claimed[input] = true
				if tooltipOn() then
					setTip(showcase, bubble)
				end
			end
		end)
	end
end

local function makeBillboard(showcase: Showcase, adornee: Instance)
	showcase.adornee = adornee -- noté même sans gabarit : pas de nouvelle recherche dans Assets à chaque pas
	local assets = ReplicatedStorage:FindFirstChild(ASSETS)
	local template = if assets then Find.path(assets, SHOWCASE.Billboard) else nil
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if template == nil or not template:IsA("BillboardGui") then
		sayOnce("template", `ReplicatedStorage/{ASSETS}/…/{SHOWCASE.Billboard} introuvable ou pas un BillboardGui : pas de billboard`)
		return
	end
	if playerGui == nil then
		showcase.adornee = nil -- réessayé au pas suivant
		return
	end
	local billboard = (template :: BillboardGui):Clone()
	billboard.Adornee = adornee
	billboard.Active = true -- le bouton reçoit les clics
	billboard.ResetOnSpawn = false
	paintBillboard(billboard)
	wireTooltips(showcase, billboard)
	local button = Find.path(billboard, SHOWCASE.BuyButton)
	if button and button:IsA("GuiButton") then
		clicked(button :: GuiButton):Connect(use)
	elseif button and button:IsA("GuiObject") then
		(button :: GuiObject).InputBegan:Connect(function(input: InputObject)
			local kind = input.UserInputType
			if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
				use()
			end
		end)
	end
	billboard.Parent = playerGui
	showcase.billboard = billboard
end

------------------------------------------------------------------------------
-- Modèle (relu à chaque pas : streaming)
------------------------------------------------------------------------------

local function pivotOf(target: Instance): CFrame?
	if target:IsA("Model") then
		return (target :: Model):GetPivot()
	elseif target:IsA("BasePart") then
		return (target :: BasePart).CFrame
	end
	return nil
end

local function refreshShowcase(showcase: Showcase)
	local model = showcase.model
	-- Caisse : pose de Clément lue une fois, dans le repère de l'axe vertical du pivot de CrateDisplay.
	local crate = showcase.crate
	if crate == nil or crate.Parent == nil then
		crate = Find.path(model, SHOWCASE.Crate)
		local base = if crate then pivotOf(crate) else nil
		if crate and base then
			local display = Find.path(model, SHOWCASE.Display)
			local displayPivot = if display then pivotOf(display) else nil
			local axis = if displayPivot then displayPivot.Position else base.Position
			showcase.crate = crate
			showcase.axis = axis
			showcase.rel = CFrame.new(axis):Inverse() * base
		else
			showcase.crate = nil
		end
	end
	-- Billboard : seulement quand la caisse se montre ici, sur un LabelPoint présent.
	local adornee = if shown() then Find.path(model, SHOWCASE.LabelPoint) else nil
	if adornee ~= showcase.adornee or (showcase.billboard ~= nil and showcase.billboard.Parent == nil) then
		dropBillboard(showcase)
		if adornee then
			makeBillboard(showcase, adornee)
		end
	end
	local part = showcase.promptPart
	if part == nil or part.Parent == nil then
		local found = Find.path(model, SHOWCASE.PromptPart)
		showcase.promptPart = if found and found:IsA("BasePart") then found :: BasePart else nil
		showcase.inside = false
	end
end

local function considerModel(instance: Instance)
	if instance.Name ~= SHOWCASE.Model or not (instance:IsA("Model") or instance:IsA("Folder")) or showcases[instance] ~= nil then
		return
	end
	if not Find.inMap(instance) then
		return -- copie de travail (_SHOWROOM…, _PREVIEW…) : jamais lue
	end
	local showcase: Showcase = { model = instance, inside = false }
	showcases[instance] = showcase
	refreshShowcase(showcase)
end

local function rootPart(): BasePart?
	local character = localPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if humanoid == nil or root == nil or not root:IsA("BasePart") then
		return nil
	end
	local health = (humanoid :: any).Health
	if type(health) == "number" and health <= 0 then
		return nil
	end
	return root :: BasePart
end

-- Un billboard de la caisse peut-il être vu d'ici ? Sans caméra ni portée connue (0, infinie) : oui.
local function readable(): boolean
	local camera = Workspace.CurrentCamera
	for _, showcase in showcases do
		local billboard, axis = showcase.billboard, showcase.axis
		if billboard ~= nil then
			local reach = (billboard :: any).MaxDistance
			if camera == nil or axis == nil or type(reach) ~= "number" or reach <= 0 then
				return true
			end
			if (camera.CFrame.Position - axis).Magnitude <= reach + LUCK_MARGIN then
				return true
			end
		end
	end
	return false
end

-- Toutes les Hub.Tick s : modèles relus, entrée sur PromptPart.
local function step()
	local root = rootPart()
	local position = if root then root.Position else nil
	local prime = root ~= nil and root ~= stateRoot -- nouveau personnage : l'état est posé sans rien ouvrir
	stateRoot = root
	-- 07/12 : les achats viennent de s'ouvrir ou de se fermer (état du serveur enfin reçu) : prix réécrits.
	local repaint = purchasesOff() ~= paintedOff
	-- 18/12 (CrateLuck) : la chance du joueur a changé (boost commencé ou fini) : chances des cases réécrites.
	luckAsleep = repeatLite() and not readable()
	if not repaint and not luckAsleep then
		local lucky = luckTexts()
		repaint = (if lucky then table.concat(lucky, "|") else "") ~= paintedOdds
	end
	for model, showcase in showcases do
		if not model:IsDescendantOf(Workspace) then
			dropBillboard(showcase)
			showcases[model] = nil
			continue
		end
		refreshShowcase(showcase)
		local billboard = showcase.billboard
		if repaint and billboard then
			paintBillboard(billboard)
		end
		local part = showcase.promptPart
		if part then
			local isIn, entered = HubZone.step(showcase.inside, part.CFrame, part.Size, position)
			showcase.inside = isIn
			-- L-821 : pas de fenêtre d'achat qui surgit pendant le tuto (Features.TutorialNoPaidOffers) ; le clic reste libre.
			if entered and not prime and not Monetization.TutorialNoPaidOffers(localPlayer) then
				use()
			end
		end
	end
end

local function runStep()
	local ok, err = pcall(step :: any) -- :: any : sans lui, l'ancien solveur croit que pcall ne renvoie qu'une valeur
	if not ok then
		sayOnce("step", `pas de la caisse du hub : {err}`)
	end
end

-- Chaque image : la caisse tourne et flotte, à moins de AnimDistance studs de la caméra.
local function animate(dt: number)
	clock += dt
	if luckAsleep and readable() then
		runStep() -- la caisse redevient lisible : chances à jour dans cette image
	end
	if Settings.UltraPerf(localPlayer) then
		return -- ULTRA PERFORMANCE (Cantin 25/12) : la caisse garde sa pose
	end
	local camera = Workspace.CurrentCamera
	local angle = 2 * math.pi * clock / math.max(SHOWCASE.SpinPeriod, 0.1)
	local lift = SHOWCASE.FloatHeight * math.sin(2 * math.pi * clock / math.max(SHOWCASE.FloatPeriod, 0.1))
	for _, showcase in showcases do
		local crate, rel, axis = showcase.crate, showcase.rel, showcase.axis
		if crate == nil or rel == nil or axis == nil or crate.Parent == nil then
			continue
		end
		if camera ~= nil and (camera.CFrame.Position - axis).Magnitude > SHOWCASE.AnimDistance then
			continue
		end
		-- MobilePerfLite (Cantin 18/12) : hors du champ, la caisse garde sa pose ; elle repart à la pose de clock.
		if PerfLite.OffScreen(axis, SHOWCASE_VIEW_RADIUS) then
			continue
		end
		local cframe = CFrame.new(axis.X, axis.Y + lift, axis.Z) * CFrame.Angles(0, angle, 0) * rel
		if crate:IsA("Model") then
			(crate :: Model):PivotTo(cframe)
		elseif crate:IsA("BasePart") then
			(crate :: BasePart).CFrame = cframe
		end
	end
end

-- PolicyService (règle Roblox des objets payants au hasard), lu une fois ; une erreur garde la caisse cachée.
local function readPolicy()
	if CRATE.Live ~= true then
		return
	end
	task.spawn(function()
		local ok, info = pcall(function(): any
			return game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(localPlayer)
		end)
		if ok and type(info) == "table" and type(info.ArePaidRandomItemsRestricted) == "boolean" then
			policy = if info.ArePaidRandomItemsRestricted then "restricted" else "allowed"
		else
			policy = "restricted"
			sayOnce("policy", `PolicyService pas lu ({if ok then "réponse inattendue" else tostring(info)}) : caisse cachée`)
		end
	end)
end

function ExclusiveShowcaseController.GetState(): { Showcases: number, Billboards: number, Prompts: number, ShopOpens: number }
	local count, billboards = 0, 0
	for _, showcase in showcases do
		count += 1
		if showcase.billboard ~= nil then
			billboards += 1
		end
	end
	return { Showcases = count, Billboards = billboards, Prompts = prompts, ShopOpens = shopOpens }
end

function ExclusiveShowcaseController.Start()
	if not enabled() then
		return -- coupé : rien n'est branché
	end
	readPolicy()
	-- Toucher ailleurs que sur une case : le Tooltip ouvert se ferme (le toucher d'une case est noté dans `claimed`).
	pcall(function()
		(inputService() :: any).InputBegan:Connect(function(input: InputObject)
			if input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			task.defer(function()
				if claimed[input] then
					claimed[input] = nil
				else
					closeAllTips()
				end
			end)
		end)
	end)
	Workspace.DescendantAdded:Connect(considerModel)
	for _, instance in scan("#" .. SHOWCASE.Model) do
		considerModel(instance)
	end
	RunService.Heartbeat:Connect(animate)
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed < Hub.Tick then
			return
		end
		elapsed = 0
		runStep()
	end)
end

return ExclusiveShowcaseController
