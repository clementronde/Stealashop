--!strict
-- AuraShopController (DEV-032, client) : boutique d'auras et de trails, écran UI_AuraShop de
-- Clément (contrat 2.2, UI-003 ; Partie 1, sections 5.9, 5.10 et 7.4).
--
-- Rôle :
--   - une invite (ProximityPrompt « AuraShopPrompt » : « Shop », « Aura Shop »), créée ici côté
--     client sur le comptoir taggé AuraShop (sa PrimaryPart, sinon sa première pièce), ouvre
--     l'écran ; CloseButton le ferme, et il se ferme seul quand le joueur s'éloigne du comptoir ;
--     marcher sur la plaque ShopPad du comptoir l'ouvre aussi (ShopPadController, L-071, par Open
--     plus bas) : la distance de fermeture se compte alors depuis la plaque ;
--   - deux onglets, Tabs.AurasTab et Tabs.TrailsTab (auras à l'ouverture, puis le dernier
--     onglet choisi). Une ligne par aura ou par trail de Config/Cosmetics, dans l'ordre des
--     paliers, clonée depuis List.Template :
--       ItemName     nom affiché (Config, en anglais)
--       Bonus        « ×20 Strength » (aura) ou « ×12 Speed » (trail) ; vague 42 (L-157 point 3, Clément)
--       Price        prix, Format.money (« $15K »)
--       Icon         icône de Clément ICON_Trail_… (ICON_Aura_… plus tard ; L-171), sinon la texture
--                    FX_Aura_… ou FX_Trail_… (Decals de ReplicatedStorage/Assets)
--                    si elle est livrée ; sinon l'image posée dans le Template reste
--       BuyButton    visible tant que l'objet n'est pas possédé : envoie BuyItem(id), traité par
--                    ShopService
--       EquipButton  visible quand l'objet est possédé : envoie EquipCosmetic(id) ; son texte dit
--                    « Equip », ou « Unequip » sur l'objet équipé
--     Les lignes suivent les attributs OwnedCosmetics, EquippedAura et EquippedTrail du Player
--     (posés par CosmeticService) : elles se mettent à jour après chaque achat ou équipement ;
--   - tant que UI_AuraShop manque (UI-003 pas encore livré), l'invite reste mais n'ouvre rien :
--     une seule ligne dans la sortie, en Studio. Un écran recréé (ResetOnSpawn) est rebranché, fermé ;
--   - ouverture et fermeture animées (DEV-052) par UI/Motion : Motion.Open et Motion.Close
--     allument et éteignent l'écran ; une réouverture pendant la fermeture la rattrape. Vague 65 (a217) : les
--     lignes restent écran fermé et l'ouverture ne fait que les mettre à jour (possédé, équipé) ; elles sont
--     refaites seulement quand la liste change (autre onglet, écran recréé).
-- Les éléments sont cherchés par leur nom parmi les descendants de l'écran (Contract/Find). Seuls
-- sont touchés : Enabled de l'écran, les textes, la visibilité, le nom et l'ordre des lignes
-- clonées, l'image de Icon (2.2, « Libre pour Ironix ») ; jamais un style (l'effet d'échelle de
-- Motion est passager), sauf l'habillage de chaque carte selon son palier, demandé par Clément (L-176,
-- vague 58 : Shared/ShopCardTier). Texte d'un bouton :
-- écrit sur le bouton s'il en porte déjà un, sinon dans le premier TextLabel qu'il contient.
-- Casse : un texte d'exemple en capitales (« AURA NAME », « EQUIP ») donne un texte en capitales
-- (« SPARK », « UNEQUIP ») ; sinon le texte est écrit tel quel.
-- Le serveur décide tout (prix, argent, possession) : le client demande et affiche.
-- L-645 (Features.AurasRemoved / AurasRemovedDev, Config/AuraMerge, relu à chaque ouverture et à chaque changement de
-- l'interrupteur) : auras retirées, l'onglet Tabs.AurasTab est masqué (Visible, à l'exécution seulement ; StarterGui
-- inchangé) et la boutique s'ouvre sur les trails ; un clic sur l'onglet Auras ne fait rien. Rendues : l'onglet masqué
-- ici réapparaît. Le comptoir et l'écran ne changent pas. L-647 (Cantin, 08/12 : bâtiment gardé en boutique de trails) :
-- auras retirées, l'invite dit « Trail Shop » (« Aura Shop » sinon), réécrite à chaque changement de l'interrupteur ;
-- l'étiquette du bâtiment (« TRAILS ») est écrite par HubController (Config/Hub.AurasRemovedLabels).
-- L-440 (Features.CosmeticRobuxBuy, Shared/ItemRobuxButton) : le bouton violet RobuxBuyButton de chaque carte de trail
-- (prix dans RobuxPrice : celui de Roblox, « Soon » tant que le produit n'est pas créé) ouvre l'achat en Robux du trail ;
-- caché avec BuyButton quand le trail est possédé, sur les cartes d'aura (aucun produit) et interrupteur coupé. Price
-- (argent du jeu) ne change pas.
--
-- API (client) :
--   AuraShopController.Open(anchor)
--       Ouvre l'écran comme l'invite du comptoir ; il se ferme quand le joueur s'éloigne de la pièce
--       `anchor` de plus de CLOSE_DISTANCE studs. Écran absent : rien (une ligne en Studio). Appelé
--       par ShopPadController avec la plaque ShopPad du comptoir.
--   AuraShopController.OpenOn(id) -> boolean
--       L-905 (BUY d'un bandeau Unlock, UnlockBannerController ; Features.UnlockBannerAction) : la prochaine ouverture de
--       l'écran, dans les FOCUS_SECONDS s, se fait sur l'onglet de l'objet (trail ou aura) et fait défiler la liste jusqu'à
--       sa carte (Controllers/UI/ScrollTo). Joueur à CLOSE_DISTANCE studs au plus d'un comptoir (ou écran déjà ouvert) :
--       ouvert tout de suite, rend true ; sinon false (l'écran s'ouvrira sur la carte à l'arrivée). Jamais appelé : rien
--       ne change.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cosmetics = require(Shared:WaitForChild("Config"):WaitForChild("Cosmetics"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Format = require(Shared:WaitForChild("Format"))
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))
local ShopCardTier = require(Shared:WaitForChild("ShopCardTier"))

-- L-645 : Config/AuraMerge (retrait des auras), cherché au premier besoin ; absent (bancs à liste de modules fixe) :
-- les auras d'avant.
local auraMergeModule: any = nil
local function auraMerge(): any
	if auraMergeModule == nil then
		local ok, result = pcall(function(): any
			local module = Shared:WaitForChild("Config"):FindFirstChild("AuraMerge")
			return if module ~= nil then (require :: any)(module) else nil
		end)
		auraMergeModule = if ok and type(result) == "table" then result else false
	end
	return if auraMergeModule ~= false then auraMergeModule else nil
end
local function aurasRemoved(): boolean
	local merge = auraMerge()
	return merge ~= nil and merge.On() == true
end

-- L-440 (Features.CosmeticRobuxBuy) : Shared/ItemRobuxButton (bouton violet RobuxBuyButton, achat en Robux), cherché au
-- premier besoin ; absent (bancs à liste de modules fixe) : le bouton reste caché, comme avant le 27/11.
local itemRobuxModule: any = nil
local function itemRobux(): any
	if itemRobuxModule == nil then
		local ok, result = pcall(function(): any
			local module = Shared:FindFirstChild("ItemRobuxButton")
			return if module ~= nil then (require :: any)(module) else nil
		end)
		itemRobuxModule = if ok and type(result) == "table" then result else false
	end
	return if itemRobuxModule ~= false then itemRobuxModule else nil
end

-- L-440 : bouton Robux d'une carte (prix, ou caché) ; aura (aucun produit) ou sans Shared/ItemRobuxButton : caché.
local function applyRobux(frame: Instance, id: string, owned: boolean)
	local helper = itemRobux()
	if helper ~= nil then
		helper.Apply(frame, id, owned)
		return
	end
	local button = Find.path(frame, "RobuxBuyButton")
	if button ~= nil and button:IsA("GuiObject") and (button :: GuiObject).Visible then
		(button :: GuiObject).Visible = false
	end
end

type Kind = "Aura" | "Trail"
type Cosmetic = typeof(Cosmetics.Auras[1])

type Row = {
	def: Cosmetic,
	frame: GuiObject,
	buy: GuiObject?,
	equip: GuiObject?,
	equipText: Instance?, -- TextButton ou TextLabel où écrire « Equip » / « Unequip »
}

-- Écran branché.
type Shop = {
	gui: ScreenGui,
	template: GuiObject?,
	connections: { RBXScriptConnection },
	rows: { Row },
	rowsTab: Kind?, -- onglet des lignes en place (vague 65, a217) ; nil = aucune
}

local SCREEN = "UI_AuraShop"
local SHOP_TAG = "AuraShop"
local PROMPT_NAME = "AuraShopPrompt"
local ROW_PREFIX = "Item_" -- nom des lignes clonées (jamais « Template »)
local ROOT_PART = "HumanoidRootPart"
local ASSETS_FOLDER = "Assets" -- textures de Clément, depuis ReplicatedStorage
local TRAIL_ROTATION_ATTRIBUTE = "TrailIconRotation" -- L-176 : sur List.Template, Rotation du visuel d'un trail

-- Attributs du Player posés par CosmeticService (mêmes noms là-bas).
local OWNED_ATTRIBUTE = "OwnedCosmetics"
local AURA_ATTRIBUTE = "EquippedAura"
local TRAIL_ATTRIBUTE = "EquippedTrail"

-- V0 proposé, absent du doc : textes (en anglais, L-036), portée de l'invite, et distance au
-- comptoir (studs) au-delà de laquelle l'écran se ferme.
local ACTION_TEXT = "Shop"
local OBJECT_TEXT = "Aura Shop"
local OBJECT_TEXT_TRAILS = "Trail Shop" -- L-647 (Cantin, 08/12) : auras retirées, bâtiment gardé en boutique de trails
local EQUIP_TEXT = "Equip"
local UNEQUIP_TEXT = "Unequip"
local PROMPT_DISTANCE = 10
local CLOSE_DISTANCE = 16

local IS_STUDIO = RunService:IsStudio()

local AuraShopController = {}

local localPlayer = Players.LocalPlayer
local net: any = nil
local shop: Shop? = nil
local tab: Kind = "Aura"
local openAt: BasePart? = nil -- pièce du comptoir d'où l'écran est ouvert ; nil = fermé
local prompts: { [Instance]: ProximityPrompt } = {}
local shopConnections: { [Instance]: { RBXScriptConnection } } = {}
local reported: { [string]: boolean } = {}

-- Une ligne de sortie par sujet, en Studio seulement.
local function reportOnce(key: string, message: string)
	if IS_STUDIO and not reported[key] then
		reported[key] = true
		print(message)
	end
end

-- Données --------------------------------------------------------------------------------------

local function ownedSet(): { [string]: boolean }
	local set: { [string]: boolean } = {}
	local value = localPlayer:GetAttribute(OWNED_ATTRIBUTE)
	if type(value) == "string" then
		for id in string.gmatch(value, "[^,]+") do
			set[id] = true
		end
	end
	return set
end

local function equippedId(kind: string): string?
	local value = localPlayer:GetAttribute(if kind == "Aura" then AURA_ATTRIBUTE else TRAIL_ATTRIBUTE)
	return if type(value) == "string" then value else nil
end

-- « ×20 Strength », « ×1.25 Speed » (%g : 1.25 reste 1.25, 2 s'écrit 2). Vague 42 (L-157 point 3) : « Strength »,
-- le mot du HUD (Clément) ; « Speed » avec la majuscule pour rester pareil (V0 proposé, absent du doc).
local function bonusText(def: Cosmetic): string
	local word = if def.Kind == "Aura" then "Strength" else "Speed"
	return `×{string.format("%g", def.Multiplier)} {word}`
end

-- Texture du premier Decal de Clément nommé `name` (ReplicatedStorage/Assets, sous-dossiers
-- compris), ou nil. Un Decal, pas le premier objet de ce nom : les modèles d'effet portent les mêmes
-- noms (L-042). Vague 65 (a217, comme a216 pour la boutique Robux) : tout Assets est lu en une seule passe à
-- la première ligne (avant : une passe de tout Assets par appel, 2 à 3 par ligne, à chaque ouverture), puis
-- gardé jusqu'au prochain branchement de l'écran (bind) ou au prochain Decal ajouté dans Assets.
local assetTextures: { [string]: string }? = nil
local function textureOf(name: string): string?
	local textures = assetTextures
	if textures == nil then
		local assets = ReplicatedStorage:FindFirstChild(ASSETS_FOLDER)
		if assets == nil then
			return nil
		end
		local read: { [string]: string } = {}
		for _, found in assets:GetDescendants() do
			if found:IsA("Decal") and read[found.Name] == nil and (found :: Decal).Texture ~= "" then
				read[found.Name] = (found :: Decal).Texture -- le premier, comme Find.all avant
			end
		end
		assetTextures = read
		textures = read
	end
	return (textures :: { [string]: string })[name]
end

-- L-171 (a181) : nom de l'icône de boutique d'un cosmétique, depuis sa texture : FX_Trail_Vent → ICON_Trail_Vent
-- (FX_Aura_Flamme → ICON_Aura_Flamme, quand Clément livrera celles des auras).
local function shopIconName(texture: string): string
	return "ICON_" .. (if string.sub(texture, 1, 3) == "FX_" then string.sub(texture, 4) else texture)
end

-- Écran ----------------------------------------------------------------------------------------

-- En capitales si le texte d'exemple de Clément l'est (« AURA NAME » : noms en capitales, planche
-- 10.6), sinon tel quel : la casse suit son style sans qu'on le touche.
local function matchCase(sample: string, text: string): string
	if string.find(sample, "%a") ~= nil and sample == string.upper(sample) then
		return string.upper(text)
	end
	return text
end

-- Écrit `text` dans `element` s'il affiche un texte, à la casse de son texte actuel.
local function writeText(element: Instance?, text: string)
	if element and (element:IsA("TextLabel") or element:IsA("TextButton")) then
		local label = element :: any
		label.Text = matchCase(label.Text, text)
	end
end

-- Écrit `text` dans l'élément `name` de `root` ; élément absent : rien (le ContractChecker le
-- signale).
local function setText(root: Instance, name: string, text: string)
	writeText(Find.path(root, name), text)
end

-- Où écrire le texte d'un bouton : le bouton s'il porte déjà un texte, sinon le premier TextLabel
-- qu'il contient (bouton habillé) ; nil pour un bouton sans texte, auquel on n'en ajoute pas.
local function textHolder(button: Instance): Instance?
	if button:IsA("TextButton") and (button :: TextButton).Text ~= "" then
		return button
	end
	return button:FindFirstChildWhichIsA("TextLabel", true)
end

local function guiObject(root: Instance, name: string): GuiObject?
	local found = Find.path(root, name)
	return if found and found:IsA("GuiObject") then found :: GuiObject else nil
end

-- Clic sur un élément : Activated pour un bouton, sinon toucher ou clic gauche sur le cadre.
local function onClick(element: Instance?, handler: () -> ()): RBXScriptConnection?
	if element == nil then
		return nil
	end
	if element:IsA("GuiButton") then
		return Motion.Activated(element :: GuiButton):Connect(function()
			handler()
		end)
	end
	if element:IsA("GuiObject") then
		return (element :: GuiObject).InputBegan:Connect(function(input: InputObject)
			local inputType = input.UserInputType
			if inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.Touch then
				handler()
			end
		end)
	end
	return nil
end

local function clearRows(current: Shop)
	for _, row in current.rows do
		row.frame:Destroy()
	end
	table.clear(current.rows)
	current.rowsTab = nil
end

-- Boutons et texte d'équipement de chaque ligne, d'après les attributs du Player.
-- Vague 72 (a246, L-229 B) : Shop_Buy quand le serveur confirme un achat demandé ici (l'aura ou le trail arrive dans
-- OWNED_ATTRIBUTE au plus BUY_SOUND_WAIT s après la demande ; V0). UI_Success, lui, reste au clic seulement si Features.SuccessOnConfirm est coupé (Motion.Success).
local BUY_SOUND = "Shop_Buy"
local BUY_SOUND_WAIT = 5
local asked: { [string]: number } = {} -- id -> os.clock() de la demande

local function onOwnedForSound()
	local owned = ownedSet()
	local now = os.clock()
	for id, at in asked do
		if owned[id] then
			asked[id] = nil
			if now - at <= BUY_SOUND_WAIT then
				Motion.PlaySound(BUY_SOUND)
			end
		elseif now - at > BUY_SOUND_WAIT then
			asked[id] = nil
		end
	end
end

local function refreshRows()
	local current = shop
	if current == nil then
		return
	end
	local owned = ownedSet()
	for _, row in current.rows do
		local def = row.def
		local isOwned = owned[def.Id] == true
		local buy, equip, label = row.buy, row.equip, row.equipText
		if buy then
			buy.Visible = not isOwned
		end
		if equip then
			equip.Visible = isOwned
		end
		applyRobux(row.frame, def.Id, isOwned) -- L-440 : caché comme BuyButton quand le trail est possédé
		writeText(label, if isOwned and equippedId(def.Kind) == def.Id then UNEQUIP_TEXT else EQUIP_TEXT)
	end
end

-- Lignes de l'onglet ouvert, clonées depuis List.Template.
local function buildRows()
	local current = shop
	if current == nil then
		return
	end
	clearRows(current)
	local template = current.template
	if template == nil then
		return
	end
	local sorted = table.clone(if tab == "Aura" then Cosmetics.Auras else Cosmetics.Trails)
	table.sort(sorted, function(a: Cosmetic, b: Cosmetic): boolean
		return a.Order < b.Order
	end)
	for _, def in sorted do
		local frame = template:Clone()
		frame.Name = ROW_PREFIX .. def.Id
		frame.LayoutOrder = def.Order
		frame.Visible = true
		setText(frame, "ItemName", def.DisplayName)
		setText(frame, "Bonus", bonusText(def))
		setText(frame, "Price", Format.money(def.Price))
		-- L-171 : l'icône de boutique ICON_<Kind>_<Nom> de Clément, sinon le Decal FX_<Kind>_<Nom> (texture du ruban).
		local texture = textureOf(shopIconName(def.Texture)) or textureOf(def.Texture)
		local icon = Find.path(frame, "Icon")
		if texture and icon and (icon:IsA("ImageLabel") or icon:IsA("ImageButton")) then
			(icon :: any).Image = texture
		end
		local buy = guiObject(frame, "BuyButton")
		local equip = guiObject(frame, "EquipButton")
		local id = def.Id
		onClick(buy, function()
			if not ownedSet()[id] then
				asked[id] = os.clock()
			end
			net.Client.BuyItem:Fire(id)
		end)
		onClick(equip, function()
			net.Client.EquipCosmetic:Fire(id)
		end)
		-- L-440 : RobuxBuyButton ouvre la fenêtre d'achat du produit du trail (Shared/ItemRobuxButton ; le serveur donne).
		local helper = itemRobux()
		local robuxButton = if helper ~= nil then helper.Of(frame) else nil
		onClick(robuxButton, function()
			helper.Prompt(id, ownedSet()[id] == true)
		end)
		table.insert(current.rows, {
			def = def,
			frame = frame,
			buy = buy,
			equip = equip,
			equipText = if equip then textHolder(equip) else nil,
		})
		frame.Parent = template.Parent
		-- L-176 (a186) : fond, bordure, ombre et décor du palier de la carte (rang Order, comme Preview_<n>) ; une
		-- texture d'effet FX_ (blanche) prend la couleur de l'objet, une icône déjà en couleurs non ; trails couchés.
		local cardIcon = ShopCardTier.IconOf(frame)
		local effect = textureOf(def.Texture)
		local trailRotation = template:GetAttribute(TRAIL_ROTATION_ATTRIBUTE)
		ShopCardTier.Apply(frame, def.Order, {
			tint = if effect and cardIcon and cardIcon.Image == effect then def.Color else nil,
			rotation = if def.Kind == "Trail" and type(trailRotation) == "number" then trailRotation else nil,
			-- L-661 (Features.Trails21) : Order = rang de 1 à 21, réparti sur les paliers comme les armes du même rang
			-- (WeaponShopController : count = #Tools.List) ; 8 cartes ou moins (auras, 5 trails) : rien ne change.
			count = #sorted,
		})
	end
	current.rowsTab = tab
	refreshRows()
end

local function closeShop()
	openAt = nil
	local current = shop
	if current then
		-- Vague 65 (a217) : lignes gardées écran fermé (avant : retirées puis toutes reclonées à chaque
		-- ouverture) ; l'ouverture les met à jour.
		Motion.Close(current.gui)
	end
end

local function setTab(kind: Kind)
	tab = kind
	if openAt then
		buildRows()
	end
end

-- L-645 : onglet Auras masqué ici (pour le remontrer à l'identique quand les auras reviennent), ou nil.
local auraTabHidden: GuiObject? = nil

-- L-645 : auras retirées, onglet Auras masqué et onglet Trails choisi ; rendues, l'onglet masqué ici réapparaît.
local trailTabHidden: GuiObject? = nil

-- L-786 point 2 (Features.TrailShopOneTab) : Shared/LiveFeatures, protégé (absent : onglet visible, comme avant).
local function oneTabOn(): boolean
	local module = Shared:FindFirstChild("LiveFeatures")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, live = pcall(require, module :: any)
	if not ok or type(live) ~= "table" or type((live :: any).On) ~= "function" then
		return false
	end
	local okOn, on = pcall((live :: any).On, "TrailShopOneTab")
	return okOn and on == true
end

local function applyAuraTab(current: Shop)
	-- L-786 point 2 : auras retirées et interrupteur allumé, l'onglet Trails (le seul qui reste) est masqué aussi.
	local trailsTab = guiObject(current.gui, "Tabs.TrailsTab")
	if aurasRemoved() and oneTabOn() then
		if trailsTab and trailsTab.Visible then
			trailsTab.Visible = false
			trailTabHidden = trailsTab
		end
	elseif trailTabHidden ~= nil then
		local hidden = trailTabHidden
		trailTabHidden = nil
		if hidden == trailsTab and hidden.Parent ~= nil then
			hidden.Visible = true
		end
	end
	local aurasTab = guiObject(current.gui, "Tabs.AurasTab")
	if aurasRemoved() then
		if aurasTab and aurasTab.Visible then
			aurasTab.Visible = false
			auraTabHidden = aurasTab
		end
		if tab == "Aura" then
			tab = "Trail"
		end
	elseif auraTabHidden ~= nil then
		local hidden = auraTabHidden
		auraTabHidden = nil
		if hidden == aurasTab and hidden.Parent ~= nil then
			hidden.Visible = true
		end
	end
end

-- L-1050 point 8 (Clément, 25/12 : « la barre horizontale est bloquée, on ne voit pas le dernier » ; Features.Screens2512 /
-- …Dev, lu au branchement de l'écran). Même cause et même remède que la boutique d'armes le 03/12 (WeaponShopController.fitCanvas) :
-- l'AutomaticCanvasSize de List s'arrête avant la fin d'un UIGridLayout qui défile en X, d'autant plus court qu'il y a de cartes
-- (27 trails). Le canvas prend la largeur du contenu ; la CellSize de Clément, en Scale, est posée en pixels sur la fenêtre
-- visible, sinon elle se lirait sur le canvas, qui grandirait sans fin. Écran livré avec un canvas en Scale (celui de Clément du
-- 25/12) : sa CellSize se lit déjà sur ce canvas, la part de la fenêtre est donc CellSize.X.Scale × CanvasSize.X.Scale (1/27 × 9 =
-- 1/3) ; l'ancien (canvas à 0) : CellSize.X.Scale. Taille de Clément gardée par layout : un écran rebranché la retrouve.
local baseCellSize: { [UIGridLayout]: UDim2 } = setmetatable({}, { __mode = "k" }) :: any
local function fitCanvas(list: Instance?, keep: (RBXScriptConnection?) -> ())
	local module = Shared:FindFirstChild("LiveFeatures")
	local ok, on = pcall(function(): any
		return (require :: any)(module).On("Screens2512")
	end)
	if not ok or on ~= true or list == nil or not list:IsA("ScrollingFrame") then
		return
	end
	local frame = list :: ScrollingFrame
	local found = frame:FindFirstChildOfClass("UIGridLayout")
	if found == nil or frame.ScrollingDirection ~= Enum.ScrollingDirection.X then
		return
	end
	local grid = found :: UIGridLayout
	local made, share = grid.CellSize, frame.CanvasSize.X.Scale
	local cell = baseCellSize[grid]
		or (if share > 0 then UDim2.new(made.X.Scale * share, made.X.Offset, made.Y.Scale, made.Y.Offset) else made)
	baseCellSize[grid] = cell
	local function refit()
		local window = frame.AbsoluteWindowSize
		if window.X <= 0 or window.Y <= 0 then
			return
		end
		local size = UDim2.fromOffset(math.floor(cell.X.Scale * window.X + cell.X.Offset), math.floor(cell.Y.Scale * window.Y + cell.Y.Offset))
		if grid.CellSize ~= size then
			grid.CellSize = size
		end
		local padding = frame:FindFirstChildOfClass("UIPadding")
		local sides = if padding
			then (padding.PaddingLeft.Scale + padding.PaddingRight.Scale) * frame.AbsoluteSize.X + padding.PaddingLeft.Offset + padding.PaddingRight.Offset
			else 0
		frame.AutomaticCanvasSize = Enum.AutomaticSize.None
		local canvas = UDim2.fromOffset(math.ceil(grid.AbsoluteContentSize.X + sides), 0)
		if frame.CanvasSize ~= canvas then
			frame.CanvasSize = canvas
		end
	end
	keep(frame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(refit))
	keep(frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit))
	keep(grid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(refit))
	refit()
end

local function bind(gui: ScreenGui)
	local old = shop
	if old then
		for _, connection in old.connections do
			connection:Disconnect()
		end
		clearRows(old)
	end
	openAt = nil
	assetTextures = nil -- vague 65 (a217) : textures relues pour ce nouvel écran
	gui.Enabled = false -- fermé jusqu'à l'invite
	Motion.SetCloser(gui, closeShop) -- un autre écran du groupe ScreenGroup s'ouvre (L-089)

	local template = guiObject(gui, "List.Template")
	if template == nil then
		reportOnce("template", `[AuraShop] {SCREEN}.List.Template introuvable : la liste restera vide`)
	else
		-- Lignes d'exemple de la maquette de Clément (Preview_*, à côté du Template) : retirées de
		-- la copie du joueur, seules les lignes du code restent (liaison L-041).
		for _, sibling in (template.Parent :: Instance):GetChildren() do
			if string.sub(sibling.Name, 1, 8) == "Preview_" then
				sibling:Destroy()
			end
		end
	end
	local current: Shop = { gui = gui, template = template, connections = {}, rows = {} }
	shop = current
	local function keep(connection: RBXScriptConnection?)
		if connection then
			table.insert(current.connections, connection)
		end
	end
	-- Vague 65 (a217) : un Decal livré en cours de partie fait relire Assets à la prochaine ligne faite.
	local assets = ReplicatedStorage:FindFirstChild(ASSETS_FOLDER)
	if assets then
		keep(assets.DescendantAdded:Connect(function(descendant: Instance)
			if descendant:IsA("Decal") then
				assetTextures = nil
			end
		end))
	end
	fitCanvas(if template then template.Parent else nil, keep)
	keep(onClick(Find.path(gui, "CloseButton"), closeShop))
	keep(onClick(Find.path(gui, "Tabs.AurasTab"), function()
		if aurasRemoved() then
			return -- L-645 : onglet masqué, plus d'aura à montrer
		end
		setTab("Aura")
	end))
	keep(onClick(Find.path(gui, "Tabs.TrailsTab"), function()
		setTab("Trail")
	end))
end

-- Écran branché encore présent, ou celui de PlayerGui (branché au passage), ou nil.
local function currentShop(): Shop?
	local current = shop
	if current and current.gui.Parent ~= nil then
		return current
	end
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local gui = if playerGui then playerGui:FindFirstChild(SCREEN) else nil
	if gui and gui:IsA("ScreenGui") then
		bind(gui :: ScreenGui)
		return shop
	end
	return nil
end

-- L-905 : objet sur lequel la prochaine ouverture se fait (BUY d'un bandeau Unlock), jusqu'à focusUntil (os.clock).
local FOCUS_SECONDS = 120
local FOCUS_SETTLE = 0.6 -- s : la carte est recentrée après l'animation d'ouverture (Motion.Open change l'échelle)
local focusId: string? = nil
local focusUntil = 0

-- Controllers/UI/ScrollTo, cherché au premier besoin ; absent (bancs à liste de modules fixe) : la liste ne défile pas.
local scrollToModule: any = nil
local function showCard(frame: GuiObject)
	if scrollToModule == nil then
		local ok, result = pcall(function(): any
			local folder = script.Parent:FindFirstChild("UI")
			local module = if folder ~= nil then folder:FindFirstChild("ScrollTo") else nil
			return if module ~= nil then (require :: any)(module) else nil
		end)
		scrollToModule = if ok and type(result) == "table" then result else false
	end
	if scrollToModule ~= false and frame.Parent ~= nil then
		scrollToModule.Show(frame)
	end
end

-- Onglet de l'objet attendu (nil : pas d'objet attendu, ou délai passé).
local function focusTab(): Kind?
	local id = focusId
	if id == nil then
		return nil
	end
	if os.clock() > focusUntil then
		focusId = nil
		return nil
	end
	local def = Cosmetics.ById[id]
	return if def ~= nil then def.Kind else nil
end

local function applyFocus(current: Shop)
	local id = focusId
	if id == nil then
		return
	end
	for _, row in current.rows do
		if row.def.Id == id then
			focusId = nil
			local frame = row.frame
			task.defer(showCard, frame)
			task.delay(FOCUS_SETTLE, showCard, frame)
			return
		end
	end
end

local function openShop(counter: BasePart)
	local current = currentShop()
	if current == nil then
		reportOnce("screen", `[AuraShop] écran {SCREEN} absent de PlayerGui (UI-003 pas encore livré) : la boutique ne s'ouvre pas`)
		return
	end
	openAt = counter
	local wanted = focusTab() -- L-905 : nil sans OpenOn (comme avant)
	if wanted ~= nil and not (wanted == "Aura" and aurasRemoved()) then
		tab = wanted :: Kind
	end
	applyAuraTab(current) -- L-645 : auras retirées, ouverture sur les trails
	-- Vague 65 (a217) : lignes de l'onglet déjà en place = simple mise à jour ; sinon (première ouverture, autre
	-- onglet, écran recréé) elles sont faites.
	if current.rowsTab == tab and #current.rows > 0 then
		refreshRows()
	else
		buildRows()
	end
	Motion.Open(current.gui)
	applyFocus(current) -- L-905 : rien sans OpenOn
end

function AuraShopController.Open(anchor: BasePart)
	openShop(anchor)
end

-- L-905 : voir l'en-tête (API). Le comptoir le plus proche à CLOSE_DISTANCE studs au plus ouvre l'écran tout de suite.
function AuraShopController.OpenOn(id: string): boolean
	focusId = id
	focusUntil = os.clock() + FOCUS_SECONDS
	local current = shop
	if openAt ~= nil and current ~= nil then
		-- Écran déjà ouvert : le bon onglet (lignes refaites), puis la carte.
		local wanted = focusTab()
		if wanted ~= nil and wanted ~= tab and not (wanted == "Aura" and aurasRemoved()) then
			setTab(wanted :: Kind)
		end
		applyFocus(current)
		return true
	end
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild(ROOT_PART) else nil
	if root == nil or not root:IsA("BasePart") then
		return false
	end
	local from = (root :: BasePart).Position
	for _, prompt in prompts do
		local part = prompt.Parent
		if part and part:IsA("BasePart") and ((part :: BasePart).Position - from).Magnitude <= CLOSE_DISTANCE then
			openShop(part :: BasePart)
			return true
		end
	end
	return false
end

-- Vague 66 (a223, L-210 point 7) : le joueur sort de la plaque `anchor` : fermé s'il a été ouvert depuis elle.
function AuraShopController.Leave(anchor: BasePart)
	if openAt ~= nil and openAt == anchor then
		closeShop()
	end
end

-- Fermeture quand le joueur s'éloigne du comptoir, ou que le comptoir ou l'écran disparaît.
local function checkOpen()
	local counter = openAt
	if counter == nil then
		return
	end
	local current = shop
	if current == nil or current.gui.Parent == nil or counter.Parent == nil then
		closeShop()
		return
	end
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild(ROOT_PART) else nil
	if root and root:IsA("BasePart") and ((root :: BasePart).Position - counter.Position).Magnitude > CLOSE_DISTANCE then
		closeShop()
	end
end

-- Comptoirs ------------------------------------------------------------------------------------

local function promptPart(counter: Instance): BasePart?
	if counter:IsA("BasePart") then
		return counter :: BasePart
	end
	if counter:IsA("Model") then
		local primary = (counter :: Model).PrimaryPart
		if primary and primary:IsDescendantOf(counter) then
			return primary
		end
	end
	return counter:FindFirstChildWhichIsA("BasePart", true)
end

-- L-647 : texte de l'invite, relu à chaque pose et à chaque changement de l'interrupteur (« Trail Shop » auras retirées).
local function objectText(): string
	return if aurasRemoved() then OBJECT_TEXT_TRAILS else OBJECT_TEXT
end

-- Pose l'invite si elle manque (comptoir tout juste chargé, ou pièce de l'invite sortie du
-- streaming).
local function ensurePrompt(counter: Instance)
	local existing = prompts[counter]
	if existing then
		if existing:IsDescendantOf(counter) then
			return
		end
		existing:Destroy()
		prompts[counter] = nil
	end
	local part = promptPart(counter)
	if part == nil then
		return -- pas encore chargé : DescendantAdded rappellera
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT_NAME
	prompt.ActionText = ACTION_TEXT
	prompt.ObjectText = objectText()
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = PROMPT_DISTANCE
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function()
		openShop(part)
	end)
	prompt.Parent = part
	prompts[counter] = prompt
end

local function addCounter(counter: Instance)
	if shopConnections[counter] or not counter:IsDescendantOf(Workspace) then
		return
	end
	shopConnections[counter] = {
		counter.DescendantAdded:Connect(function(descendant: Instance)
			if descendant:IsA("BasePart") then
				ensurePrompt(counter)
			end
		end),
		counter.DescendantRemoving:Connect(function(descendant: Instance)
			local prompt = prompts[counter]
			if prompt and prompt.Parent == descendant then
				task.defer(ensurePrompt, counter)
			end
		end),
	}
	ensurePrompt(counter)
end

local function removeCounter(counter: Instance)
	local connections = shopConnections[counter]
	if connections then
		for _, connection in connections do
			connection:Disconnect()
		end
		shopConnections[counter] = nil
	end
	local prompt = prompts[counter]
	if prompt then
		prompt:Destroy()
		prompts[counter] = nil
	end
end

function AuraShopController.Start()
	-- Peut attendre que le serveur ait créé les remotes.
	net = require(Shared:WaitForChild("Net"):WaitForChild("Net") :: ModuleScript) :: any

	for _, attribute in { OWNED_ATTRIBUTE, AURA_ATTRIBUTE, TRAIL_ATTRIBUTE } do
		localPlayer:GetAttributeChangedSignal(attribute):Connect(refreshRows)
	end
	localPlayer:GetAttributeChangedSignal(OWNED_ATTRIBUTE):Connect(onOwnedForSound)
	-- L-440 : prix Robux arrivé de Roblox : lignes réécrites.
	local helper = itemRobux()
	if helper ~= nil then
		helper.OnPrice(refreshRows)
	end

	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if child.Name == SCREEN and child:IsA("ScreenGui") then
			bind(child :: ScreenGui)
		end
	end)
	local existing = playerGui:FindFirstChild(SCREEN)
	if existing and existing:IsA("ScreenGui") then
		bind(existing :: ScreenGui)
	end

	CollectionService:GetInstanceAddedSignal(SHOP_TAG):Connect(addCounter)
	CollectionService:GetInstanceRemovedSignal(SHOP_TAG):Connect(removeCounter)
	for _, counter in CollectionService:GetTagged(SHOP_TAG) do
		addCounter(counter)
	end

	RunService.Heartbeat:Connect(checkOpen)

	-- L-645 : interrupteur changé pendant la partie (Shared/LiveFeatures) : boutique ouverte remise d'accord tout de suite
	-- (onglet Auras masqué ou rendu, lignes de l'onglet choisi) ; fermée, l'ouverture suivante le fait.
	local merge = auraMerge()
	if merge ~= nil then
		merge.OnChanged(function()
			-- L-647 : invites des comptoirs réécrites (« Aura Shop » ↔ « Trail Shop »), boutique ouverte ou non.
			local text = objectText()
			for _, prompt in prompts do
				prompt.ObjectText = text
			end
			local current = shop
			if current == nil or openAt == nil then
				return
			end
			applyAuraTab(current)
			if current.rowsTab ~= tab then
				buildRows()
			end
		end)
	end
end

return AuraShopController
