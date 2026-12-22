--!strict
-- WeaponShopController (DEV-031, client) : la boutique d'armes et son écran UI_WeaponShop de
-- Clément (Partie 1, sections 2.2, 5.2, 5.9 et 7.2).
--
-- Rôle :
--   - une invite créée ici, côté client (ProximityPrompt « WeaponShopPrompt »), sur chaque comptoir
--     taggé WeaponShop de la map (hors _INBOX_CLEMENT) : posée sur sa pièce principale, sinon sur le
--     comptoir lui-même (pièce ou Attachment), sinon sur sa première pièce (même règle que
--     ShopService). Elle ouvre UI_WeaponShop, et reste cachée tant que l'écran n'est pas là ;
--   - l'écran (contrat 2.2) : une ligne par outil de Config/Tools, dans l'ordre de la boutique,
--     clonée depuis List.Template (qui reste invisible) et rangée à côté de lui, nommée
--     Tool_<nn>_<Id> avec LayoutOrder = rang (l'ordre tient avec un UIListLayout trié par nom
--     comme par LayoutOrder). Dans chaque ligne : ItemName (nom de l'outil), Power
--     (« Power: 20 »), Price (Format.money, « Free » pour les poings), BuyButton (caché si l'outil
--     est possédé), EquipButton (visible si possédé ; « Equipped » sur l'outil équipé quand c'est un
--     TextButton qui porte son propre texte), Icon (L-090 : l'icône de l'outil, Decal ICON_TOOL_<Id> lu
--     par son nom dans ReplicatedStorage/Assets/Icons par Contract/Icons, comme les icônes d'objets
--     de L-055 ; icône pas encore livrée : l'image du Template reste, une seule ligne dans la sortie
--     en Studio par icône manquante) ;
--   - BuyButton envoie BuyItem(toolId), EquipButton envoie EquipTool(toolId) ; le serveur
--     (ShopService) vérifie tout et prévient le joueur (Notify). La liste suit les attributs
--     OwnedTools et EquippedTool du Player (ShopService) : elle se met à jour après chaque achat
--     ou équipement ;
--   - CloseButton ferme l'écran ; il se ferme aussi quand le joueur s'éloigne du comptoir, meurt
--     ou réapparaît. Ouverture et fermeture animées (DEV-052) par UI/Motion : Motion.Open et
--     Motion.Close allument et éteignent l'écran ; une invite déclenchée pendant la fermeture la
--     rattrape ; un autre écran du groupe ScreenGroup qui s'ouvre (L-089) la ferme par le même
--     chemin (Motion.SetCloser) ;
--   - l'écran s'ouvre aussi quand le joueur marche sur la plaque ShopPad du comptoir
--     (ShopPadController, L-071, par Open plus bas) ; la distance de fermeture se compte alors depuis
--     la plaque.
-- Les éléments sont cherchés par leur nom parmi les descendants (Contract/Find). Tant que l'écran
-- manque (UI-002 pas encore livré), le contrôleur attend sans erreur, avec une seule ligne dans la
-- sortie en Studio. Un écran recréé (ResetOnSpawn) est rebranché. Seuls les textes, la visibilité,
-- les lignes clonées et ScreenGui.Enabled sont touchés (2.2, « Libre pour Ironix »), jamais un style ;
-- l'effet d'échelle de Motion est passager. Seule exception, demandée par Clément (L-176, vague 58) :
-- l'habillage de chaque carte selon son palier (Shared/ShopCardTier).
-- L-645 (Features.AurasRemoved / AurasRemovedDev, Config/AuraMerge) : Power et Price de chaque carte sont la puissance et
-- le prix de l'arme en jeu (compensés quand les auras sont retirées, ceux de Config/Tools sinon), réécrits à chaque mise
-- à jour des lignes (ouverture, achat, équipement) et au changement de l'interrupteur.
-- L-440 (Features.CosmeticRobuxBuy, Shared/ItemRobuxButton) : le bouton violet RobuxBuyButton de chaque carte (prix dans
-- RobuxPrice : celui de Roblox, « Soon » tant que le produit n'est pas créé) ouvre l'achat en Robux de l'arme ; caché
-- avec BuyButton quand l'arme est possédée, et toujours caché interrupteur coupé. Price (argent du jeu) ne change pas.
-- Chantier de fidélité du 16/12, lot D (F-063, Features.SpendFxL338 / …Dev, Controllers/UI/SpendFx) : achat confirmé (l'arme
-- arrive dans OwnedTools en BUY_SOUND_WAIT s au plus, comme Shop_Buy) : gerbe SpendBit depuis le BuyButton cliqué. Coupé :
-- comme avant.
--
-- API (client) :
--   WeaponShopController.Open(anchor)
--       Ouvre l'écran comme l'invite du comptoir ; il se ferme quand le joueur s'éloigne de `anchor`
--       (pièce ou Attachment) de plus de CLOSE_DISTANCE studs. Écran pas encore branché : rien.
--       Appelé par ShopPadController avec la plaque ShopPad du comptoir.
--   WeaponShopController.Leave(anchor)
--       Vague 66 : le joueur sort de la plaque `anchor` ; l'écran se ferme s'il a été ouvert depuis elle.
--   WeaponShopController.OpenOn(toolId) -> boolean
--       L-905 (BUY d'un bandeau Unlock, UnlockBannerController ; Features.UnlockBannerAction) : la prochaine ouverture de
--       l'écran, dans les FOCUS_SECONDS s, fait défiler la liste jusqu'à la carte de l'outil (Controllers/UI/ScrollTo).
--       Joueur à CLOSE_DISTANCE studs au plus d'un comptoir (ou écran déjà ouvert) : ouvert tout de suite, rend true ;
--       sinon false (l'écran s'ouvrira sur la carte quand il arrivera au comptoir). Jamais appelé : rien ne change.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Tools = require(Config:WaitForChild("Tools"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Icons = require(Shared:WaitForChild("Contract"):WaitForChild("Icons"))
local Format = require(Shared:WaitForChild("Format"))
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
local ShopCardTier = require(Shared:WaitForChild("ShopCardTier"))

type ToolDef = Tools.Tool

type Row = {
	tool: ToolDef,
	frame: GuiObject,
	buy: GuiButton?,
	equip: GuiButton?,
	equipText: string?, -- texte d'origine de l'EquipButton s'il porte son propre texte
}

type Screen = {
	gui: ScreenGui,
	rows: { Row },
	connections: { RBXScriptConnection },
}

type Shop = {
	inst: Instance,
	prompt: ProximityPrompt?,
	connections: { RBXScriptConnection },
}

-- Contrat (2.1 et 2.2) et attributs posés par ShopService (lus sans require).
local SCREEN = "UI_WeaponShop"
local SHOP_TAG = "WeaponShop"
local INBOX_NAME = "_INBOX_CLEMENT" -- livraisons pas encore posées : pas d'invite
local OWNED_ATTRIBUTE = "OwnedTools"
local EQUIPPED_ATTRIBUTE = "EquippedTool"
local PROMPT_NAME = "WeaponShopPrompt"
local ICON_PREFIX = "TOOL_" -- Icons.name("TOOL_Fists") = « ICON_TOOL_Fists » (L-090)

-- V0 proposés, absents du doc : textes (en anglais, L-036), portée de l'invite (le serveur accepte
-- 20 studs, ShopService), distance de fermeture de l'écran, délai avant de signaler l'écran
-- manquant (Roblox copie StarterGui à l'apparition du perso), délai pendant lequel un 2e clic sur
-- Buy du même outil est ignoré (le temps que le serveur réponde).
local ACTION_TEXT = "Shop"
local OBJECT_TEXT = "Weapon Shop"
local FREE_TEXT = "Free"
local POWER_FORMAT = "Power: %s"
local EQUIPPED_TEXT = "Equipped"
local PROMPT_DISTANCE = 10
local CLOSE_DISTANCE = PROMPT_DISTANCE + 4
local MISSING_SCREEN_DELAY = 10
local BUY_COOLDOWN = 1

local IS_STUDIO = RunService:IsStudio()

local WeaponShopController = {}

local localPlayer = Players.LocalPlayer
local net: any = nil
local shops: { [Instance]: Shop } = {}
local screen: Screen? = nil
local openAnchor: Instance? = nil -- pièce ou Attachment de l'invite qui a ouvert l'écran
local pendingUntil: { [string]: number } = {}
local templateWarned = false
local iconsWarned: { [string]: boolean } = {} -- icônes manquantes déjà signalées (une fois chacune)

------------------------------------------------------------------------------
-- Comptoirs et invites
------------------------------------------------------------------------------

local function inMap(inst: Instance): boolean
	if not inst:IsDescendantOf(Workspace) then
		return false
	end
	local inbox = Workspace:FindFirstChild(INBOX_NAME)
	return inbox == nil or not inst:IsDescendantOf(inbox)
end

-- Pièce ou Attachment où se pose l'invite d'un comptoir, ou nil (pas encore chargé).
local function anchorOf(inst: Instance): Instance?
	if inst:IsA("Model") then
		local primary = (inst :: Model).PrimaryPart
		if primary and primary:IsDescendantOf(inst) then
			return primary
		end
	elseif inst:IsA("BasePart") or inst:IsA("Attachment") then
		return inst
	end
	return inst:FindFirstChildWhichIsA("BasePart", true)
end

local function positionOf(anchor: Instance): Vector3?
	if anchor:IsA("BasePart") then
		return (anchor :: BasePart).Position
	elseif anchor:IsA("Attachment") then
		return (anchor :: Attachment).WorldPosition
	end
	return nil
end

------------------------------------------------------------------------------
-- Écran
------------------------------------------------------------------------------

-- Outils possédés d'après OwnedTools ; avant le profil, les poings seuls (possédés au départ).
local function ownedSet(): { [string]: boolean }
	local set: { [string]: boolean } = {}
	local value = localPlayer:GetAttribute(OWNED_ATTRIBUTE)
	if type(value) == "string" then
		for id in string.gmatch(value, "[^,]+") do
			set[id] = true
		end
	else
		set[Tools.DefaultId] = true
	end
	return set
end

-- Vague 72 (a246, L-229 B) : Shop_Buy quand le serveur confirme un achat demandé ici (l'objet arrive dans OWNED_ATTRIBUTE au
-- plus BUY_SOUND_WAIT s après la demande ; V0). UI_Success, lui, reste au clic seulement si Features.SuccessOnConfirm est coupé (Motion.Success).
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
				if SpendFx ~= nil then
					SpendFx.Confirm(`Tool:{id}`) -- lot D (F-063) : gerbe d'achat
				end
			elseif SpendFx ~= nil then
				SpendFx.Forget(`Tool:{id}`)
			end
		elseif now - at > BUY_SOUND_WAIT then
			asked[id] = nil
			if SpendFx ~= nil then
				SpendFx.Forget(`Tool:{id}`)
			end
		end
	end
end

-- L-645 : Config/AuraMerge (retrait des auras), cherché au premier besoin ; absent (bancs à liste de modules fixe) :
-- puissance et prix de Config/Tools.
local auraMergeModule: any = nil
local function auraMerge(): any
	if auraMergeModule == nil then
		local ok, result = pcall(function(): any
			local module = Config:FindFirstChild("AuraMerge")
			return if module ~= nil then (require :: any)(module) else nil
		end)
		auraMergeModule = if ok and type(result) == "table" then result else false
	end
	return if auraMergeModule ~= false then auraMergeModule else nil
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

-- L-440 : bouton Robux d'une carte (prix, ou caché) ; sans Shared/ItemRobuxButton, caché.
local function applyRobux(frame: Instance, tool: ToolDef, has: boolean)
	local helper = itemRobux()
	if helper ~= nil then
		helper.Apply(frame, tool.Id, has)
		return
	end
	local button = Find.path(frame, "RobuxBuyButton")
	if button ~= nil and button:IsA("GuiObject") and (button :: GuiObject).Visible then
		(button :: GuiObject).Visible = false
	end
end

-- Écrit `text` dans le TextLabel `name` de `root` s'il n'y est pas déjà.
local function writeLabel(root: Instance, name: string, text: string)
	local found = Find.path(root, name)
	if found and found:IsA("TextLabel") and (found :: TextLabel).Text ~= text then
		(found :: TextLabel).Text = text
	end
end

-- Power et Price d'une carte : la puissance et le prix de l'arme en jeu (L-645 : compensés quand les auras sont retirées).
local function writeStats(frame: Instance, tool: ToolDef)
	local merge = auraMerge()
	local power: number = if merge then merge.ToolPower(tool) else tool.Power
	local price: number = if merge then merge.ToolPrice(tool) else tool.Price
	writeLabel(frame, "Power", string.format(POWER_FORMAT, Format.short(power)))
	writeLabel(frame, "Price", if price <= 0 then FREE_TEXT else Format.money(price))
end

local function refreshRows()
	local current = screen
	if current == nil then
		return
	end
	local owned = ownedSet()
	local equipped = localPlayer:GetAttribute(EQUIPPED_ATTRIBUTE)
	for _, row in current.rows do
		writeStats(row.frame, row.tool)
		local has = owned[row.tool.Id] == true
		local buy = row.buy
		if buy then
			buy.Visible = not has
		end
		applyRobux(row.frame, row.tool, has) -- L-440 : caché comme BuyButton quand l'arme est possédée
		local equip = row.equip
		if equip then
			equip.Visible = has
			local original = row.equipText
			if original and equip:IsA("TextButton") then
				(equip :: TextButton).Text = if has and equipped == row.tool.Id then EQUIPPED_TEXT else original
			end
		end
	end
end

local function close()
	openAnchor = nil
	local current = screen
	if current then
		Motion.Close(current.gui)
	end
end

-- L-905 : outil sur lequel la prochaine ouverture se fait (BUY d'un bandeau Unlock), jusqu'à focusUntil (os.clock).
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

local function applyFocus()
	local current = screen
	local id = focusId
	if current == nil or id == nil then
		return
	end
	if os.clock() > focusUntil then
		focusId = nil
		return
	end
	for _, row in current.rows do
		if row.tool.Id == id then
			focusId = nil
			local frame = row.frame
			task.defer(showCard, frame)
			task.delay(FOCUS_SETTLE, showCard, frame)
			return
		end
	end
end

local function open(anchor: Instance)
	local current = screen
	if current == nil then
		return
	end
	openAnchor = anchor
	refreshRows()
	Motion.Open(current.gui)
	applyFocus() -- L-905 : rien sans OpenOn
end

function WeaponShopController.Open(anchor: Instance)
	open(anchor)
end

-- Vague 66 (a223, L-210 point 7) : le joueur sort de la zone `anchor` (plaque ShopPad) : fermé s'il a été ouvert là.
function WeaponShopController.Leave(anchor: Instance)
	if openAnchor ~= nil and openAnchor == anchor then
		close()
	end
end

-- L-905 : voir l'en-tête (API). Le comptoir le plus proche à CLOSE_DISTANCE studs au plus ouvre l'écran tout de suite.
function WeaponShopController.OpenOn(toolId: string): boolean
	focusId = toolId
	focusUntil = os.clock() + FOCUS_SECONDS
	if openAnchor ~= nil then
		applyFocus()
		return true
	end
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root == nil or not root:IsA("BasePart") or screen == nil then
		return false
	end
	local from = (root :: BasePart).Position
	for _, shop in shops do
		local prompt = shop.prompt
		local anchor = if prompt then prompt.Parent else nil
		local position = if anchor then positionOf(anchor) else nil
		if anchor and position and (position - from).Magnitude <= CLOSE_DISTANCE then
			open(anchor)
			return true
		end
	end
	return false
end

local function onBuy(tool: ToolDef, button: GuiObject?)
	local now = os.clock()
	if (pendingUntil[tool.Id] or 0) > now or ownedSet()[tool.Id] then
		return
	end
	pendingUntil[tool.Id] = now + BUY_COOLDOWN
	asked[tool.Id] = now
	if SpendFx ~= nil then
		SpendFx.Ask(`Tool:{tool.Id}`, button) -- lot D (F-063) : rien sans l'interrupteur
	end
	net.Client.BuyItem:Fire(tool.Id)
end

local function onEquip(tool: ToolDef)
	if localPlayer:GetAttribute(EQUIPPED_ATTRIBUTE) == tool.Id or not ownedSet()[tool.Id] then
		return
	end
	net.Client.EquipTool:Fire(tool.Id)
end

-- Le bouton `name` de `root` (cherché parmi les descendants), ou nil.
local function buttonIn(root: Instance, name: string): GuiButton?
	local found = Find.path(root, name)
	if found and found:IsA("GuiButton") then
		return found :: GuiButton
	end
	return nil
end

local function setText(root: Instance, name: string, text: string)
	local found = Find.path(root, name)
	if found and found:IsA("TextLabel") then
		(found :: TextLabel).Text = text
	end
end

local function buildRow(template: GuiObject, tool: ToolDef, connections: { RBXScriptConnection }): Row?
	local clone: Instance? = template:Clone()
	if clone == nil then
		return nil -- Archivable = false
	end
	local frame = clone :: GuiObject
	frame.Name = string.format("Tool_%02d_%s", tool.Order, tool.Id)
	frame.LayoutOrder = tool.Order
	setText(frame, "ItemName", tool.DisplayName)
	writeStats(frame, tool) -- L-645 : puissance et prix en jeu
	-- Enfant direct d'abord (une autre « Icon » plus bas, dans un bouton, n'est pas celle-ci).
	local icon = frame:FindFirstChild("Icon") or Find.path(frame, "Icon")
	if icon and (icon:IsA("ImageLabel") or icon:IsA("ImageButton")) then
		local image = Icons.get(ICON_PREFIX .. tool.Id)
		if image then
			(icon :: ImageLabel).Image = image
		elseif IS_STUDIO and not iconsWarned[tool.Id] then
			iconsWarned[tool.Id] = true
			print(`[WeaponShop] {Icons.name(ICON_PREFIX .. tool.Id)} pas encore dans ReplicatedStorage/Assets/Icons : la carte {tool.Id} garde l'image du Template`)
		end
	end
	local buy = buttonIn(frame, "BuyButton")
	local equip = buttonIn(frame, "EquipButton")
	local equipText: string? = nil
	if equip and equip:IsA("TextButton") and (equip :: TextButton).Text ~= "" then
		equipText = (equip :: TextButton).Text
	end
	if buy then
		table.insert(connections, Motion.Activated(buy):Connect(function()
			onBuy(tool, buy)
		end))
	end
	if equip then
		table.insert(connections, Motion.Activated(equip):Connect(function()
			onEquip(tool)
		end))
	end
	-- L-440 : RobuxBuyButton ouvre la fenêtre d'achat du produit de l'arme (Shared/ItemRobuxButton ; le serveur donne).
	local helper = itemRobux()
	local robuxButton = if helper ~= nil then helper.Of(frame) else nil
	if robuxButton ~= nil and robuxButton:IsA("GuiButton") then
		table.insert(connections, Motion.Activated(robuxButton :: GuiButton):Connect(function()
			helper.Prompt(tool.Id, ownedSet()[tool.Id] == true)
		end))
	end
	applyRobux(frame, tool, ownedSet()[tool.Id] == true)
	frame.Visible = true
	frame.Parent = template.Parent
	-- L-176 (a186) : fond, bordure, ombre et décor du palier (rang Order) ; 02/12 : raretés réparties sur toutes les armes.
	ShopCardTier.Apply(frame, tool.Order, { count = #Tools.List })
	return { tool = tool, frame = frame, buy = buy, equip = equip, equipText = equipText }
end

local function setPromptsEnabled()
	local enabled = screen ~= nil
	for _, shop in shops do
		local prompt = shop.prompt
		if prompt then
			prompt.Enabled = enabled
		end
	end
end

local function unbind()
	local current = screen
	if current == nil then
		return
	end
	screen = nil
	openAnchor = nil
	for _, connection in current.connections do
		connection:Disconnect()
	end
	for _, row in current.rows do
		row.frame:Destroy()
	end
	setPromptsEnabled()
end

-- 03/12 (Cantin : « on voit la dernière arme aux 3/4, on ne peut pas défiler jusqu'au bout ») : avec 21 cartes,
-- l'AutomaticCanvasSize de la liste (UIGridLayout, défilement en X) s'arrête environ 48 px avant la fin du contenu,
-- mesuré en DEV (5 802 px de canvas pour 5 850 de contenu). Le code fixe donc la taille du canvas à celle du contenu,
-- plus l'UIPadding, et la tient à jour.
-- 03/12, correctif (Cantin : « le weapon shop clignote ») : la CellSize de Clément est en Scale (1/3 de large). Avec
-- un canvas fixé, ce Scale se lit sur le canvas et non plus sur la fenêtre : cartes plus larges, contenu plus large,
-- canvas plus large… sans fin (mesuré en Edit sur une copie : 5 858 px puis 688 millions en quelques images). Le
-- code convertit donc la CellSize en pixels sur la fenêtre visible (AbsoluteWindowSize), même taille à l'écran à
-- l'arrondi près ; le contenu ne dépend plus du canvas, plus de boucle. La CellSize d'origine est gardée par layout.
local baseCellSize: { [UIGridLayout]: UDim2 } = setmetatable({}, { __mode = "k" }) :: any

local function fitCanvas(list: Instance?, connections: { RBXScriptConnection })
	if list == nil or not list:IsA("ScrollingFrame") then
		return
	end
	local frame = list :: ScrollingFrame
	local found = frame:FindFirstChildWhichIsA("UIGridStyleLayout")
	if found == nil then
		return
	end
	local layout = found :: UIGridStyleLayout
	local grid: UIGridLayout? = if layout:IsA("UIGridLayout") then layout :: UIGridLayout else nil
	if grid ~= nil and not baseCellSize[grid] then
		baseCellSize[grid] = grid.CellSize
	end
	local function px(u: UDim, along: number): number
		return u.Scale * along + u.Offset
	end
	local function refitCells()
		if grid == nil then
			return
		end
		local base = baseCellSize[grid] :: UDim2
		local window = frame.AbsoluteWindowSize
		if window.X <= 0 or window.Y <= 0 then
			return
		end
		local cell = UDim2.fromOffset(math.floor(px(base.X, window.X)), math.floor(px(base.Y, window.Y)))
		if grid.CellSize ~= cell then
			grid.CellSize = cell
		end
	end
	local function refit()
		local padding = frame:FindFirstChildOfClass("UIPadding")
		local size = frame.AbsoluteSize
		local content = layout.AbsoluteContentSize
		local x = content.X + (if padding then px(padding.PaddingLeft, size.X) + px(padding.PaddingRight, size.X) else 0)
		local y = content.Y + (if padding then px(padding.PaddingTop, size.Y) + px(padding.PaddingBottom, size.Y) else 0)
		local horizontal = frame.ScrollingDirection == Enum.ScrollingDirection.X
		local canvas = if horizontal then UDim2.fromOffset(math.ceil(x), 0) else UDim2.fromOffset(0, math.ceil(y))
		frame.AutomaticCanvasSize = Enum.AutomaticSize.None
		if frame.CanvasSize ~= canvas then
			frame.CanvasSize = canvas
		end
	end
	table.insert(connections, frame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(refitCells))
	table.insert(connections, layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(refit))
	table.insert(connections, frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		refitCells()
		refit()
	end))
	refitCells()
	refit()
end

local function bind(gui: ScreenGui)
	local current = screen
	if current and current.gui == gui then
		return
	end
	unbind()
	local found = Find.path(gui, "List.Template")
	if found == nil or not found:IsA("GuiObject") then
		if not templateWarned then
			templateWarned = true
			warn(`[WeaponShop] {SCREEN} : List.Template absent ou pas un GuiObject (contrat 2.2), écran pas branché`)
		end
		return
	end
	local template = found :: GuiObject
	template.Visible = false
	gui.Enabled = false
	Motion.SetCloser(gui, close) -- un autre écran du groupe ScreenGroup s'ouvre (L-089)
	-- Lignes d'exemple de la maquette de Clément (Preview_*, à côté du Template) : retirées de la
	-- copie du joueur, seules les lignes du code restent (liaison L-041).
	for _, sibling in (template.Parent :: Instance):GetChildren() do
		if string.sub(sibling.Name, 1, 8) == "Preview_" then
			sibling:Destroy()
		end
	end

	local connections: { RBXScriptConnection } = {}
	local rows: { Row } = {}
	for _, tool in Tools.List do
		local row = buildRow(template, tool, connections)
		if row then
			table.insert(rows, row)
		end
	end
	fitCanvas(template.Parent, connections)
	local closeButton = buttonIn(gui, "CloseButton")
	if closeButton then
		table.insert(connections, Motion.Activated(closeButton):Connect(close))
	end
	table.insert(connections, gui.AncestryChanged:Connect(function()
		if not gui:IsDescendantOf(localPlayer) then
			unbind()
		end
	end))
	screen = { gui = gui, rows = rows, connections = connections }
	refreshRows()
	setPromptsEnabled()
	if IS_STUDIO then
		print(`[WeaponShop] {SCREEN} branché : {#rows} outil(s)`)
	end
end

------------------------------------------------------------------------------
-- Invites des comptoirs
------------------------------------------------------------------------------

local function makePrompt(anchor: Instance): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT_NAME
	prompt.ActionText = ACTION_TEXT
	prompt.ObjectText = OBJECT_TEXT
	prompt.MaxActivationDistance = PROMPT_DISTANCE
	prompt.RequiresLineOfSight = false
	prompt.HoldDuration = 0
	prompt.Enabled = screen ~= nil
	prompt.Triggered:Connect(function()
		open(anchor)
	end)
	prompt.Parent = anchor
	return prompt
end

-- Pose l'invite sur la pièce actuelle du comptoir (elle change si le streaming retire la pièce).
local function ensurePrompt(shop: Shop)
	if shops[shop.inst] ~= shop then
		return -- comptoir retiré entre-temps
	end
	local anchor = anchorOf(shop.inst)
	local prompt = shop.prompt
	if prompt and anchor and prompt.Parent == anchor then
		return
	end
	if prompt then
		if openAnchor == prompt.Parent then
			close()
		end
		prompt:Destroy()
		shop.prompt = nil
	end
	if anchor then
		shop.prompt = makePrompt(anchor)
	end
end

local function attach(inst: Instance)
	if shops[inst] or not inMap(inst) then
		return
	end
	local shop: Shop = { inst = inst, prompt = nil, connections = {} }
	shops[inst] = shop
	local function later()
		task.defer(ensurePrompt, shop)
	end
	table.insert(shop.connections, inst.DescendantAdded:Connect(later))
	table.insert(shop.connections, inst.DescendantRemoving:Connect(later))
	ensurePrompt(shop)
end

local function detach(inst: Instance)
	local shop = shops[inst]
	if shop == nil then
		return
	end
	shops[inst] = nil
	for _, connection in shop.connections do
		connection:Disconnect()
	end
	local prompt = shop.prompt
	if prompt then
		if openAnchor == prompt.Parent then
			close()
		end
		prompt:Destroy()
	end
end

-- L'écran se ferme quand le joueur s'éloigne du comptoir (ou n'a plus de personnage).
local function onHeartbeat()
	local anchor = openAnchor
	if anchor == nil then
		return
	end
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local position = if anchor:IsDescendantOf(Workspace) then positionOf(anchor) else nil
	if root == nil or not root:IsA("BasePart") or position == nil then
		close()
	elseif (position - (root :: BasePart).Position).Magnitude > CLOSE_DISTANCE then
		close()
	end
end

function WeaponShopController.Start()
	-- Peut attendre que le serveur ait créé les remotes.
	net = require(Shared:WaitForChild("Net"):WaitForChild("Net") :: ModuleScript) :: any

	localPlayer:GetAttributeChangedSignal(OWNED_ATTRIBUTE):Connect(refreshRows)
	localPlayer:GetAttributeChangedSignal(OWNED_ATTRIBUTE):Connect(onOwnedForSound)
	localPlayer:GetAttributeChangedSignal(EQUIPPED_ATTRIBUTE):Connect(refreshRows)
	RunService.Heartbeat:Connect(onHeartbeat)
	-- L-645 : interrupteur AurasRemoved changé pendant la partie (Shared/LiveFeatures) : puissances et prix réécrits.
	local merge = auraMerge()
	if merge ~= nil then
		merge.OnChanged(refreshRows)
	end
	-- L-440 : prix Robux arrivé de Roblox : cartes réécrites.
	local helper = itemRobux()
	if helper ~= nil then
		helper.OnPrice(refreshRows)
	end

	CollectionService:GetInstanceAddedSignal(SHOP_TAG):Connect(attach)
	CollectionService:GetInstanceRemovedSignal(SHOP_TAG):Connect(detach)
	for _, inst in CollectionService:GetTagged(SHOP_TAG) do
		attach(inst)
	end

	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if child.Name == SCREEN and child:IsA("ScreenGui") then
			bind(child)
		end
	end)
	local existing = playerGui:FindFirstChild(SCREEN)
	if existing and existing:IsA("ScreenGui") then
		bind(existing)
	end
	task.delay(MISSING_SCREEN_DELAY, function()
		if screen == nil and IS_STUDIO then
			print(`[WeaponShop] écran {SCREEN} pas encore livré (UI-002) : la boutique d'armes attend l'écran`)
		end
	end)
end

return WeaponShopController
