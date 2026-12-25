--!strict
-- UnlockBannerController (client ; L-905, Clément 14/12 ; UI-018 v7.4, L-838, L-891) : le bandeau « tu peux acheter »
-- UI_NextPurchase de Clément. Interrupteur Features.UnlockBannerAction / …Dev (Shared/LiveFeatures, lu à chaque contrôle
-- et à chaque clic) ; coupé : aucun bandeau, aucun achat, comme avant.
--
-- Quand (Shared/UnlockBannerRules, contrôle toutes les CHECK s) : l'argent du joueur (attribut Cash) paie la prochaine arme
-- non possédée (Config/Tools, prix en jeu d'AuraMerge comme la boutique), la prochaine amélioration du tapis (Formulas,
-- seulement dans sa boutique : le serveur n'y vend le tapis que là) ou le prochain trail (Config/Cosmetics) ; dans cet
-- ordre. Un seul bandeau à la fois, GAP s au moins entre deux, une fois par article et par séance (un niveau de tapis =
-- un article). Jamais sur le tapis (l'objectif Next Zone y est), en poursuite, en portage (attribut Carrying) ni pendant
-- le tuto (attribut TutorialStep) ; un bandeau à l'écran remonte dès que l'un d'eux commence.
--
-- Écran (contrat UI, Contract/UI.luau) : UI_NextPurchase > Banner. Le code pose les attributs Kind et ItemId de Banner,
-- montre Style<Kind> et cache les autres, écrit Title (« NEW WEAPON UNLOCKED! »…), ItemName, Price, l'image de Icon
-- (ICON_TOOL_<Id>, ICON_Trail_<Nom> ; tapis : l'image de Clément), place PriceIcon juste après le texte du nom (+3 px)
-- et Price à l'écart de Clément après PriceIcon (v7.4), cache GoButton. Subtitle n'est pas touché (caché par Clément).
-- Mouvement : Banner descend du haut de l'écran (ENTER s, Quad Out) jusqu'à la place de Clément, TimerBar.Fill passe de
-- 1 à 0 en SHOW_SECONDS s, puis il remonte (LEAVE s). Aucun clic pris pendant la descente.
--
-- BUY (Rules.BuyAction) :
--   - tapis : achat tout de suite, BuyItem("Treadmill") ; le serveur (ShopService) vérifie argent, niveau, prix et place.
--     Achat confirmé (TreadmillLevel monte en BUY_WAIT s au plus) : ItemName écrit le niveau obtenu (« LEVEL 6 »),
--     Icon fait un saut (Motion.Pop), Motion.Success sur BUY, puis le bandeau remonte après RESULT_HOLD s. Refusé : le
--     serveur prévient (Notify), le bandeau remonte ;
--   - arme ou trail : la boutique s'ouvre sur la carte de l'objet (WeaponShopController.OpenOn, AuraShopController.OpenOn),
--     tout de suite si le joueur est au comptoir, sinon à son arrivée (le serveur ne vend qu'au comptoir) avec un message.
-- La croix ferme. Aucune valeur ne part du client : seul l'Id de l'amélioration est envoyé.
--
-- Lot H du 16/12 (Clément, L-935 point 12, L-932 rappel a ; interrupteurs relus à chaque clic) :
--   - Features.SignsFix1612 / …Dev : cause de « BUY ne marche pas » : dans l'écran v7.4, BuyButton est une zone de toucher
--     transparente qui CONTIENT le bouton vert validé (Pill, un bouton lui aussi) ; le clic sur le vert va à Pill, jamais à
--     BuyButton. Allumé : un clic sur un bouton posé dans BuyButton ou CloseButton compte comme un clic sur lui (aucun
--     visuel touché) ;
--   - Features.BannerRemoteBuy / …Dev (décision de Cantin, 16/12) : BUY d'une arme ou d'un trail achète tout de suite par
--     BuyItem(Id), partout où le bandeau s'affiche (ShopService l'accepte loin du comptoir pour la prochaine arme ou le
--     prochain trail non possédés, hors poursuite, portage, tuto et sans personnage vivant). Achat confirmé (OwnedTools
--     ou OwnedCosmetics contient l'Id en BUY_WAIT s au plus) : saut de l'icône, Motion.Success sur BUY, prix caché, puis le
--     bandeau remonte après RESULT_HOLD s (le suivant vient GAP s plus tard). Refusé : le serveur prévient, le bandeau remonte.
--   Coupé : comme avant (BUY ouvre la boutique sur l'objet).
-- Chantier de fidélité du 16/12, lot D (F-063, Features.SpendFxL338 / …Dev, Controllers/UI/SpendFx) : achat confirmé (bought) :
-- gerbe SpendBit depuis BuyButton. Coupé : comme avant.
-- Cantin 17/12, L-935 points 30-31 (Features.UnlockBannerAlways / …Dev, lu à chaque contrôle) : cause de « plus aucun
-- Unlocked alors que j'ai l'argent » : `seen` marquait un article montré (fermé ou expiré) pour toute la séance. Allumé :
-- `seen` n'est plus passé à Rules.Pick ; le meilleur article payable redescend GAP s après la fin du précédent, avec les
-- mêmes blocages. Coupé : une fois par article et par séance, comme avant.
-- Cantin 17/12 (Features.BannerBestPick / …Dev, lu à chaque contrôle) : le bandeau propose la meilleure arme (puis le
-- meilleur trail) que l'argent paie (Rules.BestAffordable), plus la suivante ; BUY l'achète d'un coup (ShopService
-- l'accepte loin du comptoir). Coupé : la prochaine non possédée, comme avant.
-- Cantin 17/12 tard (Features.BannerTakeTurns / …Dev, lu à chaque contrôle) : « si en même temps le trail et le weapon
-- font pop, il faut que ce soit chacun son tour ». Allumé : Rules.PickTurn, à tour de rôle après le genre du dernier
-- bandeau montré (arme, trail, tapis dans sa boutique, arme…) ; un seul payable : lui. GAP inchangé entre deux bandeaux.
-- Coupé : Rules.Pick, l'arme d'abord, comme avant.
--
-- Cantin 22/12 (Features.OneOfferAtATime, Controllers/UI/OfferGate) : le bandeau prend son tour dans la file commune (en bas de
-- l'ordre), attend pendant une fenêtre, un film ou un braquage, et remonte si le joueur ouvre une fenêtre. Coupé : comme avant.
--
-- L-1014 (Features.UnlockCardsV5 / …Dev, lu à chaque bandeau ; Clément 23/12, cartes v5) : ValueRow montrée avec la valeur
-- portée et la nouvelle (trail « ×2.6 », puissance de l'arme, « +6/s » du tapis), dans les nombres de la boutique et du
-- panneau du tapis ; une valeur de plus de 5 caractères : ValueOnly seule ; écart posé par Clément (attribut Gap) recalculé
-- avec le texte et la taille ; fond et texte à la couleur du trail (attributs Back_<Id> et Text_<Id> de StyleTrail), rendus
-- ensuite ; achat réussi : Owned à la place de BuyButton ; tapis : l'image du Decal UI_Icon_Treadmill_<Variante> du niveau
-- proposé. Élément, attribut ou image absent, ou coupé : comme avant.
--
-- Cantin 24/12 (Features.WeaponOfferOnFail, DisplayOfferOnFull ; MomentOfferController) : le même bandeau pour l'achat proposé au
-- moment où le joueur bloque, hors de son tour de rôle et de GAP, même trop cher : BUY part quand même, le serveur refuse et la
-- suite est celle de tout refus (Shared/CashShort). Mêmes blocages, plus ceux de l'offre (Moment.Blocked). Bouton Robux
-- facultatif de Clément (Banner.RobuxBuyButton, prix dans Content.RobuxPrice ; Shared/ItemRobuxButton), montré seulement là, sur
-- une arme en vente en Robux dont le prix est écrit ; sans lui, l'achat en argent du jeu seul.
--
-- API : UnlockBannerController.Close() -> boolean   comme la croix ; faux : rien à fermer (ButtonB, Config/Gamepad.Cards)
--       UnlockBannerController.WeaponOffer() -> Candidate?   l'arme à proposer (Rules.WeaponToOffer), nil : aucune
--       UnlockBannerController.OnOwnPlot() -> boolean        dans sa boutique (le serveur n'y vend les présentoirs que là)
--       UnlockBannerController.CanOffer() -> boolean         le bandeau peut descendre maintenant pour une offre
--       UnlockBannerController.Offer(candidate, moment) -> boolean   montre l'offre ; faux : rien d'affiché
--       (règles : Shared/UnlockBannerRules pour les bancs).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Tools = require(Config:WaitForChild("Tools")) :: any
local Cosmetics = require(Config:WaitForChild("Cosmetics")) :: any
local Upgrades = require(Config:WaitForChild("Upgrades")) :: any
local Formulas = require(Config:WaitForChild("Formulas")) :: any
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures")) :: any
local Format = require(Shared:WaitForChild("Format")) :: any
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find")) :: any
local Icons = require(Shared:WaitForChild("Contract"):WaitForChild("Icons")) :: any
local Rules = require(Shared:WaitForChild("UnlockBannerRules"))
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))
-- Chantier de fidélité, lot D (F-063, Features.SpendFxL338) : Controllers/UI/SpendFx s'il est là ; absent (bancs à liste de
-- modules fixe) : aucune gerbe, comme avant.
local SpendFx: any = (function(): any
	local ok, result = pcall(function(): any
		local ui = script.Parent:FindFirstChild("UI")
		local module = if ui then ui:FindFirstChild("SpendFx") else nil
		if module == nil or not module:IsA("ModuleScript") then
			return nil
		end
		return (require :: any)(module)
	end)
	return if ok and type(result) == "table" then result else nil
end)()

-- Cantin 22/12 : file commune ; absente (bancs à liste de modules fixe) : comme avant.
local OfferGate: any = (function(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("OfferGate") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- L-1057 (Features.MomentSounds, UI/MomentCues) : NextPurchase_Pop quand le bandeau descend. Absent (bancs à liste de modules fixe) : comme avant.
local cues: any = (function(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("MomentCues") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
local OFFER_KEY = "UnlockBanner" -- Shared/AutoOffer.Order
-- Cantin 24/12 (Features.TopNoOverlap, Controllers/UI/TopSpace) : jamais sur une autre carte du haut (ITEM SECURED, alerte de vol,
-- annonce…) : il attend que sa place soit libre, et repart si une carte la prend. Absent (bancs) ou coupé : comme avant.
local TopSpace: any = (function(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("TopSpace") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
local AFTER_CARRY = 1 -- s, V0 : l'objet vient d'être rendu, ITEM SECURED arrive (deux messages du serveur, dans n'importe quel ordre)
local WATCH = 0.2 -- s entre deux regards tant que le bandeau est à l'écran

local SWITCH = "UnlockBannerAction"
local FIX = "SignsFix1612" -- lot H du 16/12 : clic des boutons posés dans BUY et la croix
local REMOTE_BUY = "BannerRemoteBuy" -- lot H : achat d'une arme ou d'un trail depuis le bandeau
local ALWAYS = "UnlockBannerAlways" -- Cantin 17/12, L-935 points 30-31 : un article payable revient tant qu'il l'est
local BEST = "BannerBestPick" -- Cantin 17/12 : la meilleure arme (le meilleur trail) que l'argent paie, pas la suivante
local TURNS = "BannerTakeTurns" -- Cantin 17/12 tard : arme, trail et tapis payables proposés chacun son tour
local CARDS_V5 = "UnlockCardsV5" -- L-1014 : valeurs, couleurs du trail et Owned des cartes v5 de Clément
local SCREEN = "UI_NextPurchase"
local UPGRADE_ID = "Treadmill"
local KINDS = { "Trail", "Weapon", "Upgrade", "Zone" }
-- L-1042 (Clément 24/12) : textes des cartes validées ; le nom s'écrit en capitales, le tapis « LEVEL 2 ».
local TITLES: { [string]: string } = {
	Trail = "NEW TRAIL!",
	Weapon = "NEW WEAPON!",
	Upgrade = "NEW TREADMILL!", -- la seule amélioration proposée
}
local TEXT = {
	Level = "LEVEL %d",
	GoWeapon = "Go to the Weapon Shop: it will open on %s.",
	GoTrail = "Go to the Trail Shop: it will open on %s.",
}
-- V0 proposés (UI-018 v7 et L-891 : 7 s, descente de l'ordre de 0,35 s ; v2 : 30 s entre deux bandeaux).
local SHOW_SECONDS = 7
local ENTER = 0.35
local LEAVE = 0.25
local GAP = 30
local CHECK = 1
local BUY_WAIT = 5
local RESULT_HOLD = 1.2
local POP_FROM = 1.3
local MISSED = 2 -- s, V0 (24/12) : une offre de moment coupée avant n'a pas pu se lire, elle ne compte pas
local PRICE_ICON_GAP = 3 -- px entre le nom et les billets (v7.4)
local VALUE_MAX = 5 -- L-1014 : caractères au plus pour montrer les deux valeurs
local TREADMILL_ICON = "UI_Icon_Treadmill_%s" -- L-1014 : Decal d'Assets/Icons, comme UI_Icon_Zone<n> (jamais ICON_)
local TREADMILL_MODEL = "PLOT_Treadmill_%s" -- Assets/Plots, copié par MachineVariantService
local VALUE_ICONS = { Trail = "IconSpeed", Weapon = "IconStrength", Upgrade = "IconSpeed" } -- L-1014 : attributs de ValueRow

-- Attributs posés par le serveur.
local CASH = "Cash"
local OWNED_TOOLS = "OwnedTools"
local OWNED_COSMETICS = "OwnedCosmetics"
local EQUIPPED_TOOL = "EquippedTool"
local EQUIPPED_TRAIL = "EquippedTrail"
local LEVEL = "TreadmillLevel"
local LEVEL_SUFFIX = "Level" -- ShopService : TreadmillLevel, DisplaySlotsLevel
local FLOOR_STANDS = "FloorStands" -- DisplayService
local MACHINE = "TrainingMachine"
local CARRYING = "Carrying"
local TUTORIAL_STEP = "TutorialStep"
local PLOT_TAG = "PlayerPlot"
local OWNER = "OwnerUserId"

local ROBUX_BUTTON = "RobuxBuyButton" -- 24/12 : bouton facultatif de Clément (Shared/ItemRobuxButton)

type Candidate = Rules.Candidate
-- 24/12 : l'offre au moment où le joueur bloque.
export type Moment = {
	Key: string, -- sa clé dans la file commune (Shared/AutoOffer.Order)
	Blocked: () -> boolean, -- ce n'est plus le moment : le bandeau remonte
	Missed: () -> (), -- remonté avant MISSED s
}

-- L-1014 : ce que les cartes v5 changent dans l'écran, et l'état posé par Clément, rendu à chaque nouveau bandeau.
type Values = { row: GuiObject, icon: ImageLabel, before: TextLabel, arrow: GuiObject, after: TextLabel, only: TextLabel }
type Card = {
	values: Values?, -- nil : un élément de ValueRow manque
	owned: GuiObject?,
	back: UIGradient?, -- fond de StyleTrail
	texts: { UIGradient }, -- ItemName, ValueAfter, ValueOnly
	posed: { [UIGradient]: ColorSequence },
	dressed: boolean, -- le dernier bandeau a changé quelque chose
}

type View = {
	gui: ScreenGui,
	banner: GuiObject,
	rest: UDim2,
	iconImage: string, -- image de Clément dans Icon (tapis, ou icône manquante)
	priceGap: UDim, -- Price.X − PriceIcon.X de Clément
	card: Card,
	connections: { RBXScriptConnection },
}

local UnlockBannerController = {}

local localPlayer = Players.LocalPlayer
local net: any = nil
local view: View? = nil
local current: Candidate? = nil
local moment: Moment? = nil -- `current` est une offre de MomentOfferController ; nil : bandeau ordinaire
local shownAt = 0
local shownLevel = 0 -- niveau de l'amélioration au moment où le bandeau est descendu
local lastEnd = -math.huge
local busy = false -- achat du tapis en attente de la réponse du serveur
local token = 0
local seen: { [string]: boolean } = {}
local lastKind: string? = nil -- genre du dernier bandeau montré (TURNS)
local robuxWatched = false -- OnPrice branché une fois (24/12)
local slide: Tween? = nil
local timer: Tween? = nil

local function sibling(name: string, field: string): any
	local module = script.Parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" and type((result :: any)[field]) == "function" then result else nil
end

local auraMergeModule: any = nil
local function auraMerge(): any
	if auraMergeModule == nil then
		local module = Config:FindFirstChild("AuraMerge")
		local ok, result = pcall(function(): any
			return if module ~= nil then (require :: any)(module) else nil
		end)
		auraMergeModule = if ok and type(result) == "table" then result else false
	end
	return auraMergeModule
end

local function toolPrice(tool: any): number
	local merge = auraMerge()
	return if merge then merge.ToolPrice(tool) else tool.Price
end

local function ownedSet(attribute: string, default: string?): { [string]: boolean }
	local set: { [string]: boolean } = {}
	local value = localPlayer:GetAttribute(attribute)
	if type(value) == "string" then
		for id in string.gmatch(value, "[^,]+") do
			set[id] = true
		end
	elseif default ~= nil then
		set[default] = true
	end
	return set
end

-- L'arme dont celle en main a la puissance (L-1043 : l'arme de nuit vaut la meilleure possédée).
local function equippedPower(): any
	local equipped = localPlayer:GetAttribute(EQUIPPED_TOOL)
	local owned = ownedSet(OWNED_TOOLS, Tools.DefaultId)
	return Tools.PowerSource(if type(equipped) == "string" then equipped else Tools.DefaultId, function(id: string): boolean
		return owned[id] == true
	end) or Tools.ById[Tools.DefaultId]
end

local function number(attribute: string): number
	local value = localPlayer:GetAttribute(attribute)
	return if type(value) == "number" and value == value then value else 0
end

-- Cantin 17/12 (BEST, lu à chaque contrôle) : la dernière entrée que l'argent paie, meilleure que la meilleure déjà
-- possédée ; aucune : rien (plus de repli sur une moins bonne). Coupé : la suivante non possédée, comme avant
-- (Rules.Pick ne la montre que si l'argent la paie).
local function chosen(list: { Rules.Entry }, owned: { [string]: boolean }): Rules.Entry?
	if LiveFeatures.On(BEST) then
		return Rules.BestAffordable(list, owned, number(CASH))
	end
	return Rules.NextUnowned(list, owned)
end

local function weapons(): { Rules.Entry }
	local list: { Rules.Entry } = {}
	for _, tool in Tools.List do
		table.insert(list, { Id = tool.Id, Order = tool.Order, Price = toolPrice(tool) })
	end
	return list
end

local function nextWeapon(): Rules.Entry?
	return chosen(weapons(), ownedSet(OWNED_TOOLS, Tools.DefaultId))
end

local function nextTrail(): Rules.Entry?
	local list: { Rules.Entry } = {}
	for _, def in Cosmetics.Trails do
		table.insert(list, { Id = def.Id, Order = def.Order, Price = def.Price, Retired = def.Retired })
	end
	return chosen(list, ownedSet(OWNED_COSMETICS, nil))
end

-- Le joueur est-il dans sa boutique ? Même règle que ShopService (volume Bounds, sinon emprise de la parcelle) ; pour
-- choisir le bandeau seulement : le serveur revérifie à l'achat.
local function onOwnPlot(): boolean
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root == nil or not root:IsA("BasePart") then
		return false
	end
	local position = (root :: BasePart).Position
	for _, plot in CollectionService:GetTagged(PLOT_TAG) do
		if plot:IsA("Model") and plot:GetAttribute(OWNER) == localPlayer.UserId then
			local bounds = Find.path(plot, "Bounds")
			if bounds and bounds:IsA("BasePart") then
				local p = (bounds :: BasePart).CFrame:PointToObjectSpace(position)
				local half = (bounds :: BasePart).Size / 2
				return math.abs(p.X) <= half.X and math.abs(p.Y) <= half.Y and math.abs(p.Z) <= half.Z
			end
			local box, size = (plot :: Model):GetBoundingBox()
			local p = box:PointToObjectSpace(position)
			return math.abs(p.X) <= size.X / 2 and math.abs(p.Z) <= size.Z / 2
		end
	end
	return false
end

local function candidate(): Candidate?
	local level = number(LEVEL)
	local input: Rules.PickInput = {
		cash = number(CASH),
		weapon = nextWeapon(),
		trail = nextTrail(),
		upgradeId = UPGRADE_ID,
		upgradeCost = Formulas.UpgradeCost(UPGRADE_ID, level),
		upgradeLevel = level,
		upgradeAllowed = onOwnPlot(),
		-- Cantin 17/12, L-935 points 30-31 (ALWAYS) : plus de « vu » pour la séance ; le meilleur article payable revient
		-- GAP s après la fin du précédent. Coupé : une fois par article et par séance, comme avant.
		seen = if LiveFeatures.On(ALWAYS) then {} else seen,
	}
	-- Cantin 17/12 tard (TURNS) : chacun son tour après le dernier montré. Coupé : l'arme d'abord, comme avant.
	if LiveFeatures.On(TURNS) then
		return Rules.PickTurn(input, lastKind)
	end
	return Rules.Pick(input)
end

-- Ce qui empêche un bandeau (et fait remonter celui qui est à l'écran).
type Blocks = { onTreadmill: boolean, chased: boolean, carrying: boolean, tutorial: boolean }

local function blocks(): Blocks
	local tutorialStep = localPlayer:GetAttribute(TUTORIAL_STEP)
	local chased = false
	local chase = sibling("ChaseController", "IsChased")
	if chase then
		local ok, result = pcall(chase.IsChased)
		chased = ok and result == true
	end
	return {
		onTreadmill = localPlayer:GetAttribute(MACHINE) == "Treadmill",
		chased = chased,
		carrying = localPlayer:GetAttribute(CARRYING) ~= nil,
		tutorial = tutorialStep ~= nil and tutorialStep ~= 0,
	}
end

------------------------------------------------------------------------------
-- Écran
------------------------------------------------------------------------------

-- Enfant direct de Banner d'abord (un bouton cloné peut contenir un « Title » ou un « Icon » à lui), puis le contrat.
local function child(path: string): Instance?
	local v = view
	if v == nil then
		return nil
	end
	return v.banner:FindFirstChild(path) or Find.path(v.banner, path)
end

local function setText(path: string, text: string)
	local label = child(path)
	if label and label:IsA("TextLabel") and (label :: TextLabel).Text ~= text then
		(label :: TextLabel).Text = text
	end
end

local function setVisible(path: string, visible: boolean)
	local item = child(path)
	if item and item:IsA("GuiObject") and (item :: GuiObject).Visible ~= visible then
		(item :: GuiObject).Visible = visible
	end
end

-- v7.4 : PriceIcon juste après le texte du nom, Price à l'écart de Clément après PriceIcon.
local function placePrice()
	local v = view
	local name = child("ItemName")
	local icon = child("PriceIcon")
	local price = child("Price")
	if v == nil or name == nil or not name:IsA("TextLabel") or icon == nil or not icon:IsA("GuiObject") then
		return
	end
	local x = (name :: TextLabel).Position.X
	local iconX = UDim.new(x.Scale, x.Offset + (name :: TextLabel).TextBounds.X + PRICE_ICON_GAP)
	local iconObject = icon :: GuiObject
	iconObject.Position = UDim2.new(iconX, iconObject.Position.Y)
	if price and price:IsA("GuiObject") then
		local priceObject = price :: GuiObject
		priceObject.Position = UDim2.new(UDim.new(iconX.Scale + v.priceGap.Scale, iconX.Offset + v.priceGap.Offset), priceObject.Position.Y)
	end
end

-- Sa place à l'écran : celle de Clément, ou plus bas sous la rangée des événements (L-1030, attribut posé par EventTop/Under :
-- son bas, en px de l'écran entier).
local function placeOf(v: View): UDim2
	local low, rest = localPlayer:GetAttribute("EventTopBottom"), v.rest
	if type(low) == "number" then
		rest += UDim2.fromOffset(0, math.max(low - (rest.Y.Scale * (v.banner.Parent :: GuiObject).AbsoluteSize.Y + rest.Y.Offset), 0))
	end
	return rest
end

-- Une autre carte du haut occupe sa place, ou arrive (TopSpace).
local wasCarrying, freeAt = false, -math.huge -- l'objet était porté au dernier regard ; heure où on l'a vu rendu
local function taken(v: View, carrying: boolean): boolean
	if TopSpace == nil or not TopSpace.On() then
		return false
	end
	if wasCarrying and not carrying then
		freeAt = os.clock()
	end
	wasCarrying = carrying
	if carrying or os.clock() - freeAt < AFTER_CARRY then
		return true
	end
	return TopSpace.Taken(v.banner, placeOf(v)) ~= nil
end

local function away(v: View): UDim2
	return UDim2.new(v.rest.X.Scale, v.rest.X.Offset, -0.5, 0) -- au-dessus de l'écran (le bandeau fait 30 % au plus)
end

local function stopTimer()
	local running = timer
	timer = nil
	if running then
		running:Cancel()
	end
end

local function leave()
	local v = view
	token += 1
	stopTimer()
	busy = false
	if current ~= nil then
		lastEnd = os.clock()
		if OfferGate ~= nil then
			OfferGate.Hide(if moment then moment.Key else OFFER_KEY)
		end
	end
	current = nil
	moment = nil
	if v == nil or not v.banner.Visible then
		return
	end
	local mine = token
	local previous = slide
	if previous then
		previous:Cancel()
	end
	local tween = TweenService:Create(v.banner, TweenInfo.new(LEAVE, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = away(v) })
	slide = tween
	tween.Completed:Connect(function(state: Enum.PlaybackState)
		if state == Enum.PlaybackState.Completed and token == mine then
			v.banner.Visible = false
		end
	end)
	tween:Play()
end

-- Image du Decal `name` d'Assets/Icons (sinon d'Assets) ; nil : pas livrée.
local function decalOf(name: string): string?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	if assets == nil then
		return nil
	end
	for _, root in { assets:FindFirstChild("Icons") or assets, assets } do
		local decal = root:FindFirstChild(name, true)
		if decal and decal:IsA("Decal") and decal.Texture ~= "" then
			return decal.Texture
		end
	end
	return nil
end

-- L-1014 : tapis du niveau proposé, par la règle de MachineVariantService (Upgrades.TreadmillVariantFor), et son image ; nil :
-- pas d'image livrée.
local function treadmillIcon(): string?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	if assets == nil then
		return nil
	end
	local shown = Formulas.TreadmillShownLevel(number(LEVEL) + 1)
	local plots = assets:FindFirstChild("Plots")
	local variant = Upgrades.TreadmillVariantFor(shown, LiveFeatures.On("TreadmillNewModels"), function(name: string): boolean
		return plots ~= nil and plots:FindFirstChild(string.format(TREADMILL_MODEL, name)) ~= nil
	end)
	return decalOf(string.format(TREADMILL_ICON, variant))
end

local function iconOf(c: Candidate): string?
	if c.icon ~= nil then
		return decalOf(c.icon) or "" -- jamais l'image d'un autre article
	elseif c.kind == "Weapon" then
		return Icons.get("TOOL_" .. c.id)
	elseif c.kind == "Trail" then
		local def = Cosmetics.ById[c.id]
		local texture: string = if def then def.Texture else ""
		return Icons.get(if string.sub(texture, 1, 3) == "FX_" then string.sub(texture, 4) else texture)
	elseif c.kind == "Upgrade" and LiveFeatures.On(CARDS_V5) then
		return treadmillIcon()
	end
	return nil
end

local function itemName(c: Candidate): string
	if c.name ~= nil then
		return c.name
	elseif c.kind == "Weapon" then
		local tool = Tools.ById[c.id]
		return if tool then tool.DisplayName else c.id
	elseif c.kind == "Trail" then
		local def = Cosmetics.ById[c.id]
		return if def then def.DisplayName else c.id
	end
	return string.format(TEXT.Level, Formulas.TreadmillShownLevel(number(LEVEL) + 1))
end

-- L-1014, cartes v5 ------------------------------------------------------------------------------------------------

-- Gain du tapis dans l'unité du panneau du tapis (UpgradeController, Features.TreadmillSignShown) : × trail × gamepasses.
local function treadmillFactor(): number
	if not LiveFeatures.On("TreadmillSignShown") then
		return 1
	end
	local ok, value = pcall(function(): number
		local trail = localPlayer:GetAttribute("TrailMultiplier")
		local Monetization = require(Config:FindFirstChild("Monetization") :: ModuleScript) :: any
		return (if type(trail) == "number" and trail > 0 then trail else 1)
			* Monetization.TrainingMultiplier(function(key: string): boolean
				return localPlayer:GetAttribute("Pass" .. key) == true
			end)
	end)
	return if ok and type(value) == "number" and value == value and value > 0 then value else 1
end

-- Valeur portée et valeur proposée, écrites ; nil : rien à montrer.
local function valuesOf(c: Candidate): (string?, string?)
	if c.kind == "Trail" then
		local new = Cosmetics.ById[c.id]
		local worn = localPlayer:GetAttribute(EQUIPPED_TRAIL)
		local old = if type(worn) == "string" then Cosmetics.ById[worn] else nil
		if new == nil then
			return nil, nil
		end
		return string.format("×%g", if old then old.Multiplier else 1), string.format("×%g", new.Multiplier)
	elseif c.kind == "Weapon" then
		local new = Tools.ById[c.id]
		local old = equippedPower()
		if new == nil or old == nil then
			return nil, nil
		end
		local merge = auraMerge()
		local function power(tool: any): string
			return Format.short(if merge then merge.ToolPower(tool) else tool.Power)
		end
		return power(old), power(new)
	elseif c.kind == "Upgrade" and c.id == UPGRADE_ID then
		local level, factor = number(LEVEL), treadmillFactor()
		return `+{Format.short(Formulas.TreadmillGain(level) * factor)}/s`, `+{Format.short(Formulas.TreadmillGain(level + 1) * factor)}/s`
	end
	return nil, nil
end

-- Le même écart (attribut Gap, en largeurs de Banner) entre la valeur d'avant, la flèche et la nouvelle.
local function placeValues()
	local v = view
	local values = if v then v.card.values else nil
	if v == nil or values == nil or not values.row.Visible or not values.arrow.Visible then
		return
	end
	local gap = values.row:GetAttribute("Gap")
	local width = v.banner.AbsoluteSize.X
	if type(gap) ~= "number" or width <= 0 then
		return
	end
	local arrow, after = values.arrow, values.after
	local arrowX = values.before.Position.X.Scale + values.before.TextBounds.X / width + gap
	arrow.Position = UDim2.new(UDim.new(arrowX, arrow.Position.X.Offset), arrow.Position.Y)
	after.Position = UDim2.new(UDim.new(arrowX + arrow.Size.X.Scale + gap, after.Position.X.Offset), after.Position.Y)
end

-- Remet l'écran de Clément tel que posé, puis habille la carte de `c`. Coupé et jamais habillée : rien n'est touché.
local function dress(v: View, c: Candidate)
	local card = v.card
	local on = LiveFeatures.On(CARDS_V5)
	if not on and not card.dressed then
		return
	end
	card.dressed = on
	local values = card.values
	for gradient, color in card.posed do
		gradient.Color = color
	end
	if card.owned then
		card.owned.Visible = false
	end
	if values then
		values.row.Visible = false
	end
	if not on then
		return
	end
	if c.kind == "Trail" then
		local style = child("StyleTrail")
		local back = if style then style:GetAttribute("Back_" .. c.id) else nil
		local text = if style then style:GetAttribute("Text_" .. c.id) else nil
		if card.back and typeof(back) == "ColorSequence" then
			card.back.Color = back
		end
		if typeof(text) == "ColorSequence" then
			for _, gradient in card.texts do
				gradient.Color = text
			end
		end
	end
	local before, after = valuesOf(c)
	local icon = if values and VALUE_ICONS[c.kind] then values.row:GetAttribute(VALUE_ICONS[c.kind]) else nil
	if values == nil or before == nil or after == nil or type(icon) ~= "string" or type(values.row:GetAttribute("Gap")) ~= "number" then
		return
	end
	local both = (utf8.len(before) or #before) <= VALUE_MAX and (utf8.len(after) or #after) <= VALUE_MAX
	values.icon.Image = icon
	values.before.Text, values.after.Text, values.only.Text = before, after, after
	values.before.Visible, values.arrow.Visible, values.after.Visible = both, both, both
	values.only.Visible = not both
	values.row.Visible = true
	placeValues()
	task.defer(placeValues) -- TextBounds du nouveau texte
end

-- 24/12 : l'arme proposée s'achète aussi en Robux, si Clément a posé le bouton : montré seulement quand ItemRobuxButton y écrit un
-- prix (« Soon » ou achats fermés : caché).
local function robuxApi(): any
	local ok, api = pcall(function(): any
		return (require :: any)(Shared:FindFirstChild("ItemRobuxButton"))
	end)
	return if ok and type(api) == "table" then api else nil
end

local function refreshRobux()
	local v, c = view, current
	local button = child(ROBUX_BUTTON)
	if v == nil or button == nil or not button:IsA("GuiObject") then
		return
	end
	local shown = false
	if c ~= nil and moment ~= nil and c.kind == "Weapon" then
		local api = robuxApi()
		if api ~= nil then
			api.Apply(v.banner, c.id, ownedSet(OWNED_TOOLS, nil)[c.id] == true)
			local _, label = api.Of(v.banner)
			shown = button.Visible and label ~= nil and tonumber(label.Text) ~= nil
		end
	end
	button.Visible = shown
end

local function show(c: Candidate)
	local v = view
	if v == nil then
		return
	end
	token += 1
	current = c
	busy = false
	shownAt = os.clock()
	shownLevel = number(c.id .. LEVEL_SUFFIX)
	if moment == nil then
		seen[c.key] = true
		lastKind = c.kind
	end
	local banner = v.banner
	banner:SetAttribute("Kind", c.kind)
	banner:SetAttribute("ItemId", c.id)
	for _, kind in KINDS do
		setVisible("Style" .. kind, kind == c.kind)
	end
	setText("Title", c.title or TITLES[c.kind] or "")
	setText("ItemName", string.upper(itemName(c)))
	setText("Price", Format.money(c.price))
	setVisible("PriceIcon", true)
	setVisible("Price", true)
	setVisible("BuyButton", true)
	setVisible("GoButton", false)
	local icon = child("IconTile.Icon") or child("Icon")
	if icon and (icon:IsA("ImageLabel") or icon:IsA("ImageButton")) then
		(icon :: any).Image = iconOf(c) or v.iconImage
	end
	refreshRobux()
	dress(v, c)
	placePrice()
	task.defer(placePrice) -- TextBounds du nouveau texte
	local fill = child("TimerBar.Fill")
	stopTimer()
	if fill and fill:IsA("GuiObject") then
		local fillObject = fill :: GuiObject
		local size = fillObject.Size
		fillObject.Size = UDim2.new(1, 0, size.Y.Scale, size.Y.Offset)
		local tween = TweenService:Create(fill, TweenInfo.new(SHOW_SECONDS, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, size.Y.Scale, size.Y.Offset) })
		timer = tween
		tween:Play()
	end
	local previous = slide
	if previous then
		previous:Cancel()
	end
	banner.Position = away(v)
	banner.Visible = true
	local tween = TweenService:Create(banner, TweenInfo.new(ENTER, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = placeOf(v) })
	slide = tween
	tween:Play()
	if cues then
		cues.Play("NextPurchase_Pop")
	end
	local mine = token
	task.delay(ENTER + SHOW_SECONDS, function()
		if token == mine and not busy then
			leave()
		end
	end)
end

-- Achat confirmé : tapis, le niveau obtenu ; arme ou trail (lot H, newLevel nil), le nom reste ; un saut de l'icône,
-- puis le bandeau remonte.
local function bought(newLevel: number?)
	local c = current
	local v = view
	if c == nil or v == nil then
		return
	end
	if newLevel ~= nil and c.id == UPGRADE_ID then
		setText("ItemName", string.format(TEXT.Level, Formulas.TreadmillShownLevel(newLevel)))
	end
	setVisible("PriceIcon", false)
	setVisible("Price", false)
	local target = child("IconTile") or child("Icon")
	if target and target:IsA("GuiObject") then
		Motion.Pop(target :: GuiObject, POP_FROM, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
	end
	local buy = child("BuyButton")
	if buy and buy:IsA("GuiButton") then
		Motion.Success(buy :: GuiButton, nil)
		if SpendFx ~= nil then
			SpendFx.Burst(buy :: GuiButton) -- lot D (F-063) : gerbe d'achat ; rien sans l'interrupteur
		end
		local owned = v.card.owned
		if owned and v.card.dressed then -- L-1014 : « OWNED! » à la place du bouton
			owned.Visible = true;
			(buy :: GuiButton).Visible = false
		end
	end
	local mine = token
	task.delay(RESULT_HOLD, function()
		if token == mine then
			leave()
		end
	end)
end

-- 24/12 (relecture) : l'amélioration affichée a changé de niveau ou de prix (achetée au panneau de la boutique, en Robux…). BUY
-- paierait la suivante, à un prix jamais montré : le bandeau remonte et rien ne part (même garde qu'UpgradeController.onBuy).
local function outdated(c: Candidate): boolean
	if c.kind ~= "Upgrade" then
		return false
	end
	local level = number(c.id .. LEVEL_SUFFIX)
	if level ~= shownLevel then
		return true
	elseif c.id == UPGRADE_ID then
		return Formulas.UpgradeCost(c.id, level) ~= c.price
	end
	local ShopFloor = require(Shared:WaitForChild("ShopFloor")) :: any -- présentoirs et étage
	return ShopFloor.StandCost(level, number(FLOOR_STANDS)) ~= c.price
end

local function onBuy()
	local c = current
	if c == nil or busy or os.clock() < shownAt + ENTER then
		return -- pas de clic pendant la descente
	end
	if not LiveFeatures.On(SWITCH) then
		leave()
		return
	end
	if outdated(c) then
		leave()
		return
	end
	-- Lot H (BannerRemoteBuy) : arme ou trail achetés tout de suite aussi ; confirmés par OwnedTools / OwnedCosmetics.
	local direct = c.kind ~= "Upgrade" and LiveFeatures.On(REMOTE_BUY)
	local immediate = direct
	if Rules.BuyAction(c.kind) == "Buy" then
		immediate = true -- le tapis (comme avant)
	end
	if immediate and moment ~= nil and number(CASH) < c.price then
		net.Client.BuyItem:Fire(c.id) -- 24/12 : le serveur refuse, prévient et propose de l'argent (CashShort)
		leave()
		return
	end
	if immediate then
		busy = true
		stopTimer()
		local levelName = c.id .. LEVEL_SUFFIX
		local before = number(levelName)
		local mine = token
		local watched = if c.kind == "Weapon" then OWNED_TOOLS elseif c.kind == "Trail" then OWNED_COSMETICS else levelName
		local connection: RBXScriptConnection? = nil
		connection = localPlayer:GetAttributeChangedSignal(watched):Connect(function()
			if direct then
				if token == mine and ownedSet(watched, nil)[c.id] then
					if connection then
						connection:Disconnect()
					end
					if c.kind == "Trail" then
						-- Cantin (16/12) : le trail acheté par le bandeau s'équipe tout de suite (avant l'effet d'achat, qui peut échouer)
						net.Client.EquipCosmetic:Fire(c.id)
					end
					bought(nil)
				end
				return
			end
			local now = number(levelName)
			if now > before and token == mine then
				if connection then
					connection:Disconnect()
				end
				bought(now)
			end
		end)
		task.delay(BUY_WAIT, function()
			if connection then
				connection:Disconnect()
			end
			if token == mine and busy then
				leave() -- refusé (le serveur a prévenu) ou sans réponse
			end
		end)
		net.Client.BuyItem:Fire(c.id)
		return
	end
	local shopName = if c.kind == "Weapon" then "WeaponShopController" else "AuraShopController"
	local shop = sibling(shopName, "OpenOn")
	local opened = false
	if shop then
		local ok, result = pcall(shop.OpenOn, c.id)
		opened = ok and result == true
	end
	if not opened then
		local notify = sibling("NotifyController", "Show")
		if notify then
			pcall(notify.Show, string.format(if c.kind == "Weapon" then TEXT.GoWeapon else TEXT.GoTrail, itemName(c)), "Info")
		end
	end
	leave()
end

-- Bouton Robux de l'arme proposée : la fenêtre d'achat de Roblox, au clic seulement ; le serveur donne l'arme (MonetizationService).
local function onRobux()
	local c = current
	local button = child(ROBUX_BUTTON)
	if c == nil or moment == nil or busy or os.clock() < shownAt + ENTER or button == nil or not (button :: any).Visible then
		return
	end
	local api = robuxApi()
	leave()
	if api ~= nil then
		api.Prompt(c.id, ownedSet(OWNED_TOOLS, nil)[c.id] == true)
	end
end

local function unbind()
	local v = view
	view = nil
	if v then
		for _, connection in v.connections do
			connection:Disconnect()
		end
	end
	if current ~= nil and OfferGate ~= nil then
		OfferGate.Hide(if moment then moment.Key else OFFER_KEY) -- écran parti, bandeau affiché : sa place est rendue
	end
	current = nil
	moment = nil
end

-- L-1014 : éléments des cartes v5 présents dans l'écran, et leurs dégradés posés.
local function cardOf(banner: GuiObject): Card
	local function gradientOf(owner: Instance?): UIGradient?
		return if owner then owner:FindFirstChildOfClass("UIGradient") else nil
	end
	local row = Find.path(banner, "ValueRow")
	local icon = Find.path(banner, "ValueRow.ValueIcon")
	local before = Find.path(banner, "ValueRow.ValueBefore")
	local arrow = Find.path(banner, "ValueRow.Arrow")
	local after = Find.path(banner, "ValueRow.ValueAfter")
	local only = Find.path(banner, "ValueRow.ValueOnly")
	local values: Values? = nil
	if
		(row and row:IsA("GuiObject"))
		and (icon and icon:IsA("ImageLabel"))
		and (before and before:IsA("TextLabel"))
		and (arrow and arrow:IsA("GuiObject"))
		and (after and after:IsA("TextLabel"))
		and (only and only:IsA("TextLabel"))
	then
		values = { row = row, icon = icon, before = before, arrow = arrow, after = after, only = only }
	end
	local owned = Find.path(banner, "Owned")
	local card: Card = {
		values = values,
		owned = if owned and owned:IsA("GuiObject") then owned else nil,
		back = gradientOf(Find.path(banner, "StyleTrail")),
		texts = {},
		posed = {},
		dressed = false,
	}
	for _, owner in { banner:FindFirstChild("ItemName") or Find.path(banner, "ItemName"), after, only } do
		local gradient = gradientOf(owner)
		if gradient then
			table.insert(card.texts, gradient)
			card.posed[gradient] = gradient.Color
		end
	end
	if card.back then
		card.posed[card.back] = card.back.Color
	end
	return card
end

local function bind(gui: ScreenGui)
	local v0 = view
	if v0 and v0.gui == gui then
		return
	end
	unbind()
	local found = Find.path(gui, "Banner")
	if found == nil or not found:IsA("GuiObject") then
		return
	end
	local banner = found :: GuiObject
	banner.Visible = false
	local icon = (Find.path(banner, "IconTile.Icon") or Find.path(banner, "Icon"))
	local priceIcon = (banner:FindFirstChild("PriceIcon") or Find.path(banner, "PriceIcon"))
	local price = (banner:FindFirstChild("Price") or Find.path(banner, "Price"))
	local gap = UDim.new(0, 13)
	if priceIcon and price and priceIcon:IsA("GuiObject") and price:IsA("GuiObject") then
		local a = (priceIcon :: GuiObject).Position.X
		local b = (price :: GuiObject).Position.X
		gap = UDim.new(b.Scale - a.Scale, b.Offset - a.Offset)
	end
	local made: View = {
		gui = gui,
		banner = banner,
		rest = banner.Position,
		iconImage = if icon and (icon:IsA("ImageLabel") or icon:IsA("ImageButton")) then (icon :: any).Image else "",
		priceGap = gap,
		card = cardOf(banner),
		connections = {},
	}
	view = made
	local values = made.card.values
	if values then
		table.insert(made.connections, values.before:GetPropertyChangedSignal("TextBounds"):Connect(placeValues))
		table.insert(made.connections, banner:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeValues))
	end
	local buy = (banner:FindFirstChild("BuyButton") or Find.path(banner, "BuyButton"))
	if buy and buy:IsA("GuiButton") then
		table.insert(made.connections, Motion.Activated(buy :: GuiButton):Connect(onBuy))
	end
	local function onClose()
		UnlockBannerController.Close()
	end
	local close = (banner:FindFirstChild("CloseButton") or Find.path(banner, "CloseButton"))
	if close and close:IsA("GuiButton") then
		table.insert(made.connections, Motion.Activated(close :: GuiButton):Connect(onClose))
	end
	-- Lot H (SignsFix1612, relu au clic) : un bouton posé DANS BuyButton ou CloseButton (Pill, le vert validé) prend le clic.
	local function bindInner(root: Instance?, handler: () -> ())
		if root == nil then
			return
		end
		for _, inner in root:GetDescendants() do
			if inner:IsA("GuiButton") then
				table.insert(made.connections, Motion.Activated(inner :: GuiButton):Connect(function()
					if LiveFeatures.On(FIX) then
						handler()
					end
				end))
			end
		end
	end
	bindInner(buy, onBuy)
	bindInner(close, onClose)
	local robux = Find.path(banner, ROBUX_BUTTON) -- 24/12, facultatif
	if robux and robux:IsA("GuiObject") then
		robux.Visible = false
		if robux:IsA("GuiButton") then
			table.insert(made.connections, Motion.Activated(robux :: GuiButton):Connect(onRobux))
		end
		bindInner(robux, onRobux)
		local api: any = if robuxWatched then nil else robuxApi()
		if api ~= nil then
			robuxWatched = true
			api.OnPrice(refreshRobux) -- prix arrivé de Roblox pendant que l'offre est à l'écran
		end
	end
	local name = (banner:FindFirstChild("ItemName") or Find.path(banner, "ItemName"))
	if name and name:IsA("TextLabel") then
		table.insert(made.connections, (name :: TextLabel):GetPropertyChangedSignal("TextBounds"):Connect(placePrice))
	end
	table.insert(made.connections, gui.AncestryChanged:Connect(function()
		if not gui:IsDescendantOf(localPlayer) then
			unbind()
		end
	end))
end

-- Image du tapis que donne le prochain niveau (CashShortController, L-1039) ; nil : pas livrée.
function UnlockBannerController.TreadmillIcon(): string?
	return treadmillIcon()
end

function UnlockBannerController.Close(): boolean
	if current == nil or busy or os.clock() < shownAt + ENTER then
		return false
	end
	leave()
	return true
end

function UnlockBannerController.WeaponOffer(): Candidate?
	local entry = Rules.WeaponToOffer(
		weapons(),
		ownedSet(OWNED_TOOLS, Tools.DefaultId),
		equippedPower().Id,
		number(CASH)
	)
	return if entry then { kind = "Weapon", id = entry.Id, price = entry.Price, key = "Weapon:" .. entry.Id } else nil
end

UnlockBannerController.OnOwnPlot = onOwnPlot

function UnlockBannerController.CanOffer(): boolean
	local v = view
	if v == nil or current ~= nil or not LiveFeatures.On(SWITCH) then
		return false
	end
	local b = blocks()
	return not (b.onTreadmill or b.chased or b.carrying or b.tutorial) and not taken(v, b.carrying)
end

-- La place dans la file commune est déjà prise par l'appelant (OfferGate.WaitTurn) ; rendue ici quand le bandeau remonte.
function UnlockBannerController.Offer(c: Candidate, asked: Moment): boolean
	if not UnlockBannerController.CanOffer() then
		return false
	end
	moment = asked
	show(c)
	return true
end

local function check()
	local on = LiveFeatures.On(SWITCH)
	if not on and view == nil then
		return -- coupé : rien n'est branché ni montré
	end
	if view == nil then
		local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
		local gui = if playerGui then playerGui:FindFirstChild(SCREEN) else nil
		if gui and gui:IsA("ScreenGui") then
			bind(gui :: ScreenGui)
		end
		if view == nil then
			return
		end
	end
	local b = blocks()
	local gated = OfferGate ~= nil and OfferGate.On()
	local gateBusy = gated and OfferGate.Busy()
	gateBusy = taken(view :: View, b.carrying) or gateBusy
	if current ~= nil then
		local asked = moment
		local isBlocked = b.onTreadmill or b.chased or b.carrying or b.tutorial or gateBusy or outdated(current) or (asked ~= nil and asked.Blocked())
		if (not on or isBlocked) and not busy then
			local missed = os.clock() < shownAt + ENTER + MISSED
			leave()
			if asked ~= nil and missed then
				asked.Missed()
			end
		end
		return
	end
	if gateBusy or (gated and not OfferGate.Turn(OFFER_KEY)) then
		return
	end
	if Rules.CanShow({
		on = on,
		shown = false,
		onTreadmill = b.onTreadmill,
		chased = b.chased,
		carrying = b.carrying,
		tutorial = b.tutorial,
		sinceLast = os.clock() - lastEnd,
		gap = GAP,
	}) then
		local c = candidate()
		if c then
			show(c)
			if gated then
				OfferGate.Show(OFFER_KEY)
			end
		end
	end
end

function UnlockBannerController.Start()
	net = require(Shared:WaitForChild("Net"):WaitForChild("Net") :: ModuleScript) :: any
	task.spawn(function()
		while true do
			local ok, err = pcall(check :: any)
			if not ok then
				warn(`[UnlockBanner] {err}`)
				task.wait(5)
			end
			task.wait(if current ~= nil and TopSpace ~= nil and TopSpace.On() then WATCH else CHECK)
		end
	end)
end

return UnlockBannerController
