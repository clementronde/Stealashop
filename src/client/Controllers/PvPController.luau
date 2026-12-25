--!strict
-- PvPController (DEV-041, DEV-040, DEV-044, client) : le vol entre joueurs côté joueur (Partie 1,
-- sections 6.1 et 6.4 ; contrat UI 2.2 ; boutique du hub, liaison L-050). Il ne fait que demander et
-- afficher : PvPService (serveur) décide de tout.
--
-- Rôle :
--   - Invites de vol : sur chaque objet exposé de la boutique d'un autre joueur (Model taggé
--     DisplayItem par DisplayService, attributs DisplaySlot et ItemId), une invite ProximityPrompt
--     créée ici sur la pièce principale de l'objet : « Steal », le nom de l'objet, maintien
--     PvP.StealGrabTime (1 s), portée PvP.StealMaxDistance − PROMPT_DISTANCE_MARGIN. Active
--     seulement si la boutique est ouverte au vol (attribut StealOpen de la parcelle, posé par
--     PvPService), mains vides (attribut Carrying du joueur, CarryService), joueur dans le volume
--     Bounds de la boutique, et pas d'interdiction de voler cette
--     boutique (attribut RobCooldown_<PlotIndex> du joueur local, heure serveur de fin, posé par
--     PvPService quand le propriétaire l'a frappé ou qu'il est mort dedans). Plus aucune protection
--     des boutiques (Cantin, 2026-11-12).
--     Début du maintien : StealItem(plotIndex, slotIndex) ; invite déclenchée : StealItem une seconde
--     fois (le serveur mesure le maintien entre les deux) et animation Grab.
--   - Panneau de repérage (6.1, point 1) : à PvP.ScoutDistance studs ou moins du volume Bounds de la
--     boutique d'un autre joueur, un panneau au-dessus de sa porte (PlotDoor/Window ; vague 55 : devant elle, côté
--     rue, PvP.ShopPanelForward studs), vu par le
--     joueur local seul (rangé dans son PlayerGui) ; a457 (L-335 point 3, Features.ShopInfoSafeZone / …Dev) : aussi
--     dès que le joueur local est dans une zone safe (Shared/SafeZone), quelle que soit la distance ;
--     panneau d'une boutique :
--       OwnerName  « Alice's Shop » ;
--       Income     valeur exposée, attribut ExposedIncome du propriétaire (DisplayService, sinon
--                  Income) : « +$12.4K/s » ;
--       HP         coups restants de la porte sur son maximum, « 7/40 » (L-163 ; WindowController.GetHP,
--                  sinon l'attribut MaxHP de la porte ; 0 si elle est cassée ; Format.hp) ;
--       Status     caché, sauf : « ROB AGAIN IN 42s » (interdiction du joueur local sur cette
--                  boutique), sinon « OPEN » (porte cassée, fenêtre de vol ouverte ; vague 33 : sans
--                  chrono, le voleur a tout son temps), sinon « LOCKED 23s » (verrou du propriétaire, L-163).
--                  Cantin 21/12 : « NEW PLAYER · CAN'T BE ROBBED YET » d'abord (débutant protégé, attribut
--                  NewPlayerShield), puis « SHIELDED 23h 59m » (bouclier de base, L-981) ; Features.RobBanDistinct : le verrou, puis « You can't rob this shop: 0:23 ».
--     Copie du billboard BB_ShopInfo de Clément (ReplicatedStorage/Assets/UI, mêmes 4 éléments, livré
--     le 2026-11-15, L-169 Q6 ; tailles et SizeOffset gardés tels quels) dès qu'il existe, sinon un
--     panneau V0 gris. Status peut être une pastille (cadre + texte) : le cadre est caché ou montré.
--     Vague 72 (a245, L-216 point 3) : OwnerAvatar et BestItem, facultatifs (voir AVATAR_FIELD et BEST_FIELD) ;
--     a316 (L-296) : BestIcon, l'icône ICON_ du meilleur objet (voir BEST_ICON_FIELD).
--   - Vague 54 (a176) : plus de coffre-fort, donc plus d'étiquette « SAFE » ni d'objet sans invite.
--   - Bot joueur (L-105, BotService) : sa boutique (attribut BotName de la parcelle, OwnerUserId = 0) a
--     les mêmes invites et le même panneau (« Bot's Shop », valeur exposée = attribut BotIncome).
--   - L'objet volé porté au-dessus de la tête : rien ici, CarryService (visuel serveur, BB_Carry,
--     contour rouge, malus) et CarryController (animations, outils rangés) suffisent.
-- Mobile : l'état de chaque boutique (volume, porte, droit de voler) est calculé une
-- fois par tour, puis lu par ses objets ; volume et porte sont gardés tant qu'ils sont dans la parcelle.
-- Vague 39 (a129, téléphone) : les objets d'une boutique ne sont revus qu'au tour où son état change
-- (numéro Version), ou tant que leur invite ou leur étiquette n'a pas pu être créée ; le tour reste à
-- REFRESH_INTERVAL, une invite s'allume donc au même tour qu'avant. Panneau : textes écrits s'ils changent.
--
-- API (client), pour les tests dans Studio :
--   PvPController.GetPanelText(plot) -> { OwnerName, Income, HP, Status, BestItem, BestIcon }?   panneau affiché, ou nil
--   PvPController.GetPrompt(itemModel) -> ProximityPrompt?                    invite d'un objet exposé

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Contract = Shared:WaitForChild("Contract")
local Items = require(Config:WaitForChild("Items"))
local PvP = require(Config:WaitForChild("PvP"))
local Rarities = require(Config:WaitForChild("Rarities"))
local Find = require(Contract:WaitForChild("Find"))
local Icons = require(Contract:WaitForChild("Icons"))
local UI = require(Contract:WaitForChild("UI"))
-- F-048 : repli signalé en DEV (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()
local Format = require(Shared:WaitForChild("Format"))
-- a468 : invite du vol seulement « dans la boutique » (Shared/ShopInside, la règle du serveur : dans Bounds et, sous
-- Features.ShopInsideBackWall / …Dev, devant le mur du fond posé). require protégé : sans le module (anciens bancs), Bounds seul.
local ShopInsideModule = Shared:FindFirstChild("ShopInside")
local ShopInside: { Contains: (Instance, BasePart, Vector3, number?) -> boolean }? = if ShopInsideModule
	then (function(): any
		local ok, result = pcall(require, ShopInsideModule :: any)
		return if ok and type(result) == "table" then result else nil
	end)()
	else nil

-- Ce que ce contrôleur utilise d'AnimationController et de WindowController.
type AnimationApi = {
	PlayPlayer: (name: string) -> AnimationTrack?,
}
type WindowApi = {
	GetHP: (windowId: string) -> (number?, number?),
}

export type PanelText = {
	OwnerName: string,
	Income: string,
	HP: string,
	Status: string?,
	BestItem: string?, -- vague 72 (a245) : nom du meilleur objet exposé, nil sans objet
	BestIcon: string?, -- a316 (L-296) : image ICON_ de ce même objet, nil sans objet ou sans icône livrée
}

type ItemWatch = {
	Model: Model,
	Plot: Model?, -- sa parcelle, trouvée à l'arrivée de l'objet
	Prompt: ProximityPrompt?,
	Seen: number?, -- Version de la boutique déjà appliquée à l'objet (nil : à refaire au prochain tour)
	Glass: RBXScriptConnection?, -- Cantin 21/12 (Features.DisplayGlass) : suivi de l'attribut UnderGlass
}

type PlotWatch = {
	Plot: Model,
	Bounds: BasePart?, -- gardés tant qu'ils sont dans la parcelle (streaming)
	Door: Instance?,
	Allowed: boolean, -- le joueur local peut voler ici en ce moment (revu à chaque tour)
	Mine: boolean, -- boutique du joueur local (revu à chaque tour)
	Hold: number, -- maintien de ses invites (revu à chaque tour ; L-905)
	Version: number, -- renouvelé quand Allowed, Mine ou Hold change : ses objets sont alors revus
	Gui: BillboardGui?,
	Point: Attachment?,
	Text: PanelText?,
}

local PLOT_TAG = "PlayerPlot" -- contrat 2.1
local DISPLAY_TAG = "DisplayItem" -- posé par DisplayService (tag de code)
local BOUNDS = "Bounds" -- contrat 10.4
local DOOR = "PlotDoor" -- boutique du hub (L-050)
local WINDOW = "Window"
local TEMPLATE_NAME = "BB_ShopInfo" -- livré par Clément (L-169 Q6), facultatif au contrat (Contract/UI)
local FIELDS = { "OwnerName", "Income", "HP", "Status" }
-- Vague 72 (a245, L-216 point 3), facultatifs dans BB_ShopInfo (absents du panneau V0 gris) : OwnerAvatar
-- (ImageLabel, miniature du propriétaire, cachée pour le bot et tant qu'elle n'est pas arrivée) et BestItem
-- (TextLabel, nom du meilleur objet exposé à la couleur de sa rareté, caché sans objet). Meilleur = même règle que
-- le socle « BEST ITEM » (Config/Vfx, Rarest.Pick = "Income") : le plus gros revenu, puis la plus haute rareté.
local AVATAR_FIELD = "OwnerAvatar"
local BEST_FIELD = "BestItem"
-- a316 (L-296, Clément, 2026-11-23) : BestIcon (ImageLabel, enfant de BestItem, caché dans le gabarit) reçoit l'image
-- ICON_<ItemId> du meilleur objet (Contract/Icons, comme l'inventaire et l'index), montrée seulement si elle est
-- livrée ; sans objet exposé, vidée et cachée (BestItem la cache aussi). BestLabel (« BEST ITEM ») : décor.
local BEST_ICON_FIELD = "BestIcon"
local RARITY_ATTRIBUTE = "Rarity" -- posé par DisplayService sur l'objet exposé
local GRAB_ANIMATION = "Grab" -- contrat 2.4
-- Posés par PlotService, DisplayService, WindowService, CarryService et PvPService (mêmes noms là-bas).
local OWNER_ATTRIBUTE = "OwnerUserId"
local PLOT_INDEX_ATTRIBUTE = "PlotIndex"
local SLOT_ATTRIBUTE = "DisplaySlot"
local ITEM_ID_ATTRIBUTE = "ItemId"
local INCOME_ATTRIBUTE = "Income"
local EXPOSED_INCOME_ATTRIBUTE = "ExposedIncome" -- sans les bonus de la boutique Robux (DEV-100)
local CARRYING_ATTRIBUTE = "Carrying"
local WINDOW_ID_ATTRIBUTE = "WindowId"
local MAX_HP_ATTRIBUTE = "MaxHP"
local BROKEN_ATTRIBUTE = "Broken"
local OPEN_ATTRIBUTE = "StealOpen"
local ROB_COOLDOWN_FORMAT = "RobCooldown_%d" -- sur le joueur local, posé par PvPService
local BOT_NAME_ATTRIBUTE = "BotName" -- PlotService : boutique du bot joueur (L-105)
local BOT_INCOME_ATTRIBUTE = "BotIncome" -- BotService : sa valeur exposée
-- Noms des objets créés ici (côté client seulement).
local PROMPT_NAME = "StealPrompt"
local PANEL_PREFIX = "ShopInfo_"
local POINT_NAME = "ShopInfoPoint"

-- Textes lus par le joueur, en anglais (L-036).
local ACTION_TEXT = "Steal"
local SHOP_NAME = "%s's Shop"
local HP_TEXT = "%s/%s" -- L-163 (a159) : coups restants de la porte, « 7/40 » (V0, à valider par Clément)
local STATUS = {
	Cooldown = "ROB AGAIN IN %ds", -- V0, à valider par Clément
	Open = "OPEN", -- V0, vague 33 : sans chrono (avant « OPEN: %ds »)
	Locked = "LOCKED %ds", -- V0, L-163 : boutique verrouillée par son propriétaire (SkillTreeService)
	Banned = "You can't rob this shop: %d:%02d", -- Cantin 21/12 (Features.RobBanDistinct), à la place de Cooldown
	NewPlayer = "NEW PLAYER · CAN'T BE ROBBED YET", -- Cantin 21/12 (Features.BeginnerRobShield), V0
}
local NEW_PLAYER_ATTRIBUTE = "NewPlayerShield" -- sur la parcelle, posé par PvPService (débutant protégé)
local LOCKED_UNTIL_ATTRIBUTE = "LockedUntil" -- Config/SkillTree.Lock.UntilAttribute, posé sur la parcelle

-- V0 proposé, absent du doc : invites et panneaux revus 5 fois par seconde.
local REFRESH_INTERVAL = 0.2
-- V0 proposé, absent du doc : invite visible un demi-stud avant la portée du serveur.
local PROMPT_DISTANCE_MARGIN = 0.5
-- a265 (vague 79), V0 proposé, absent du doc : relâché plus de 0,1 s avant la fin du maintien = annulé ("Cancel"
-- envoyé au serveur, qui vide le maintien). La marge évite d'annuler un maintien conclu si le relâché arrive avant Triggered.
local HOLD_CANCEL_MARGIN = 0.1
-- V0 proposé, absent du doc : panneau gris en attendant BB_ShopInfo (taille en studs), posé
-- PANEL_LIFT studs au-dessus du haut de la porte, au-dessus de la barre de PV BB_WindowHP.
local PANEL_SIZE = UDim2.fromScale(7, 3.2)
local PANEL_LIFT = 3.6
local TEXT_COLOR = Color3.new(1, 1, 1)
local STROKE_COLOR = Color3.fromHex("#1B1B24") -- contour du texte, planche 10.6
local INCOME_COLOR = Color3.fromHex("#35C93B") -- vert « acheter / OK », planche 10.6
local STATUS_COLOR = Color3.fromHex("#FF8C1A") -- orange « améliorations », planche 10.6

local localPlayer = Players.LocalPlayer

local PvPController = {}

local Net: any = nil
local animation: AnimationApi? = nil
local windows: WindowApi? = nil
local playerGui: Instance? = nil
local itemWatches: { [Instance]: ItemWatch } = {}
local plotWatches: { [Instance]: PlotWatch } = {}
local avatars: { [number]: string } = {} -- miniature par UserId ; "" = demandée, pas (encore) reçue
local icons: { [string]: string } = {} -- a316 (L-296) : image ICON_ par ItemId ; "" = pas livrée (cherchée une fois)

-- a457 (L-335 point 3, Clément 24/11 ; Features.ShopInfoSafeZone partout, ou ShopInfoSafeZoneDev dans le jeu DEV) :
-- les panneaux des boutiques des autres s'allument dès que le joueur local est dans une zone safe (Shared/SafeZone),
-- en plus de la règle PvP.ScoutDistance. Modules chargés s'ils sont là (bancs à liste de modules fixe).
local function optionalModule(parent: Instance, name: string): any
	local module = parent:FindFirstChild(name)
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		if ok and type(result) == "table" then
			return result
		end
	end
	return nil
end
local FeaturesCfg: any = optionalModule(Config, "Features") or {}
local ProductIdsCfg: any = optionalModule(Config, "ProductIds") or {}
local SafeZoneApi: any = optionalModule(Shared, "SafeZone")
local BaseShield: any = optionalModule(Config, "BaseShield") -- L-981
-- L-905 : maintien de l'invite de vol, 0 avec une prise Quick Grab payée (attributs posés par ContextOfferService).
local ContextOffers: any = optionalModule(Config, "ContextOffers")
local function holdTime(plot: Instance): number
	return if ContextOffers ~= nil then ContextOffers.HoldTime(localPlayer, plot, PvP.StealGrabTime) else PvP.StealGrabTime
end
local FIRST_COME: boolean = FeaturesCfg.StealFirstCome == true or (FeaturesCfg.StealFirstComeDev == true and ProductIdsCfg.IsDev == true) -- L-1051
local SAFE_ZONE_PANELS: boolean = SafeZoneApi ~= nil
	and (FeaturesCfg.ShopInfoSafeZone == true or (FeaturesCfg.ShopInfoSafeZoneDev == true and ProductIdsCfg.IsDev == true))

-- Outils ----------------------------------------------------------------------------------------

local function localRoot(): BasePart?
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

local function inside(part: BasePart, point: Vector3): boolean
	local p = part.CFrame:PointToObjectSpace(point)
	local h = part.Size / 2
	return math.abs(p.X) <= h.X and math.abs(p.Y) <= h.Y and math.abs(p.Z) <= h.Z
end

-- Distance de `point` au pavé `part` (0 dedans).
local function distanceTo(part: BasePart, point: Vector3): number
	local p = part.CFrame:PointToObjectSpace(point)
	local h = part.Size / 2
	local dx = math.max(math.abs(p.X) - h.X, 0)
	local dy = math.max(math.abs(p.Y) - h.Y, 0)
	local dz = math.max(math.abs(p.Z) - h.Z, 0)
	return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function number(instance: Instance, name: string): number?
	local value = instance:GetAttribute(name)
	return if type(value) == "number" and value == value then value else nil
end

-- Valeur exposée d'un joueur ($/s de ses objets, sans bonus).
local function exposedIncome(player: Player): number
	return number(player, EXPOSED_INCOME_ATTRIBUTE) or number(player, INCOME_ATTRIBUTE) or 0
end

local function ownerOf(plot: Model): Player?
	local id = number(plot, OWNER_ATTRIBUTE)
	if id == nil or id == 0 then
		return nil
	end
	return Players:GetPlayerByUserId(id)
end

local function isMine(plot: Model): boolean
	return number(plot, OWNER_ATTRIBUTE) == localPlayer.UserId
end

-- Propriétaire de la boutique, pour le panneau : nom affiché et valeur exposée d'un autre
-- joueur, ou du bot joueur (L-105 : attributs BotName de PlotService et BotIncome de BotService sur la
-- parcelle, OwnerUserId = 0) ; nil pour une boutique libre.
local function shopOwner(plot: Model): (string?, number)
	local owner = ownerOf(plot)
	if owner then
		return owner.DisplayName, exposedIncome(owner)
	end
	local botName = plot:GetAttribute(BOT_NAME_ATTRIBUTE)
	if type(botName) == "string" then
		return botName, number(plot, BOT_INCOME_ATTRIBUTE) or 0
	end
	return nil, 0
end

-- Parcelle (Model taggé PlayerPlot) qui contient `instance`, ou nil.
local function plotOf(instance: Instance): Model?
	local current = instance.Parent
	while current do
		if current:IsA("Model") and CollectionService:HasTag(current, PLOT_TAG) then
			return current :: Model
		end
		current = current.Parent
	end
	return nil
end

-- Volume Bounds de la boutique, gardé tant qu'il est dans la parcelle.
local function boundsOf(watch: PlotWatch): BasePart?
	local cached = watch.Bounds
	if cached and cached:IsDescendantOf(watch.Plot) then
		return cached
	end
	local found = Find.path(watch.Plot, BOUNDS)
	watch.Bounds = if found and found:IsA("BasePart") then found :: BasePart else nil
	return watch.Bounds
end

-- Porte de la boutique : l'objet Window de PlotDoor (sinon le premier Window de la parcelle).
local function doorOf(watch: PlotWatch): Instance?
	local cached = watch.Door
	if cached and cached:IsDescendantOf(watch.Plot) then
		return cached
	end
	local plot = watch.Plot
	local door = plot:FindFirstChild(DOOR, true)
	local window = if door then door:FindFirstChild(WINDOW, true) else nil
	watch.Door = window or plot:FindFirstChild(WINDOW, true)
	return watch.Door
end

-- Secondes restantes de l'interdiction du joueur local sur cette boutique (0 : aucune).
local function cooldownLeft(plot: Model): number
	local index = number(plot, PLOT_INDEX_ATTRIBUTE)
	if index == nil then
		return 0
	end
	local endsAt = number(localPlayer, string.format(ROB_COOLDOWN_FORMAT, index))
	if endsAt == nil then
		return 0
	end
	return math.max(0, endsAt - Workspace:GetServerTimeNow())
end

-- Peut-il voler dans cette boutique, en ce moment ? (Le serveur revérifie tout.)
local function canStealIn(watch: PlotWatch, root: BasePart?): boolean
	local plot = watch.Plot
	if isMine(plot) or plot:GetAttribute(OPEN_ATTRIBUTE) ~= true or cooldownLeft(plot) > 0 then
		return false
	end
	if localPlayer:GetAttribute(CARRYING_ATTRIBUTE) ~= nil then
		return false
	end
	if shopOwner(plot) == nil then
		return false
	end
	local bounds = boundsOf(watch)
	return root ~= nil and bounds ~= nil and (if ShopInside then ShopInside.Contains(plot, bounds, root.Position) else inside(bounds, root.Position))
end

local function mainPart(model: Model): BasePart?
	local primary = model.PrimaryPart
	if primary then
		return primary
	end
	local first = model:FindFirstChildWhichIsA("BasePart", true)
	return if first then first :: BasePart else nil
end

-- Élément `name` du panneau (montré ou caché) et le texte où écrire : lui-même s'il est un TextLabel,
-- sinon son premier TextLabel (pastille Status de BB_ShopInfo faite d'un cadre et d'un texte, L-169).
local function panelField(gui: Instance, name: string): (GuiObject?, TextLabel?)
	local found = Find.path(gui, name)
	if found == nil or not found:IsA("GuiObject") then
		return nil, nil
	end
	local element = found :: GuiObject
	if element:IsA("TextLabel") then
		return element, element :: TextLabel
	end
	local inner = element:FindFirstChildWhichIsA("TextLabel", true)
	return element, if inner then inner :: TextLabel else nil
end

-- Invites et étiquettes des objets exposés -----------------------------------------------------------

local function playGrab()
	local api = animation
	if api then
		pcall(api.PlayPlayer, GRAB_ANIMATION)
	end
end

local function makePrompt(watch: ItemWatch, plot: Model)
	local part = mainPart(watch.Model)
	local plotIndex = number(plot, PLOT_INDEX_ATTRIBUTE)
	local slot = number(watch.Model, SLOT_ATTRIBUTE)
	local itemId = watch.Model:GetAttribute(ITEM_ID_ATTRIBUTE)
	if part == nil or plotIndex == nil or slot == nil then
		return
	end
	local item = if type(itemId) == "string" then Items.ById[itemId] else nil
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT_NAME
	prompt.ActionText = ACTION_TEXT
	prompt.ObjectText = if item then item.DisplayName else ""
	prompt.HoldDuration = PvP.StealGrabTime
	prompt.MaxActivationDistance = math.max(PvP.StealMaxDistance - PROMPT_DISTANCE_MARGIN, 1)
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	-- a265 (vague 79) : étape envoyée avec chaque appel ; relâché avant la fin = "Cancel" (le serveur vide le maintien).
	local holdBegan: number? = nil
	local tapped = false
	prompt.PromptButtonHoldBegan:Connect(function()
		holdBegan = os.clock()
		Net.Client.StealItem:Fire(plotIndex, slot, "Begin") -- début du maintien
	end)
	prompt.PromptButtonHoldEnded:Connect(function()
		local began = holdBegan
		holdBegan = nil
		if began and os.clock() - began < prompt.HoldDuration - HOLD_CANCEL_MARGIN then
			Net.Client.StealItem:Fire(plotIndex, slot, "Cancel")
		end
	end)
	prompt.Triggered:Connect(function()
		holdBegan = nil
		-- Fin du maintien ; sans maintien (Quick Grab, L-905), l'appui n'a pas envoyé de début : c'est lui.
		tapped = prompt.HoldDuration <= 0
		Net.Client.StealItem:Fire(plotIndex, slot, if prompt.HoldDuration > 0 then "End" else "Begin")
		playGrab()
	end)
	if FIRST_COME then
		-- L-1051 : Quick Grab tapé derrière un autre voleur puis relâché perd sa place (déjà pris : sans effet).
		prompt.TriggerEnded:Connect(function()
			if tapped then
				tapped = false
				Net.Client.StealItem:Fire(plotIndex, slot, "Cancel")
			end
		end)
	end
	prompt.Parent = part
	watch.Prompt = prompt
end

local function removePrompt(watch: ItemWatch)
	local prompt = watch.Prompt
	if prompt then
		watch.Prompt = nil
		prompt:Destroy()
	end
end

local function refreshItem(watch: ItemWatch)
	local plot = watch.Plot
	local state = if plot then plotWatches[plot] else nil
	if plot == nil or state == nil then
		return
	end
	if watch.Seen == state.Version then
		return -- rien n'a changé dans sa boutique depuis le dernier tour (vague 39)
	end
	if state.Mine then
		removePrompt(watch)
		watch.Seen = state.Version
		return
	end
	if watch.Prompt == nil then
		makePrompt(watch, plot)
	end
	local prompt = watch.Prompt
	if prompt then
		-- Cantin 21/12 (Features.DisplayGlass) : objet encore sous sa vitre (attribut de DisplayGlassService), pas d'invite.
		local enabled = state.Allowed and watch.Model:GetAttribute("UnderGlass") ~= true
		if prompt.HoldDuration ~= state.Hold then
			prompt.HoldDuration = state.Hold
		end
		if prompt.Enabled ~= enabled then
			prompt.Enabled = enabled
		end
	end
	-- Invite pas encore possible (pièce absente) : réessayé au prochain tour.
	watch.Seen = if prompt ~= nil then state.Version else nil
end

-- Panneau de repérage ------------------------------------------------------------------------------------

local function template(): BillboardGui?
	local current: Instance? = ReplicatedStorage
	for _, segment in UI.BillboardFolder do
		current = if current then current:FindFirstChild(segment) else nil
	end
	local found = if current then current:FindFirstChild(TEMPLATE_NAME, true) else nil
	if found and found:IsA("BillboardGui") then
		return found
	end
	return nil
end

-- Panneau V0 en attendant BB_ShopInfo : les 4 éléments, l'un sous l'autre.
local function placeholderPanel(): BillboardGui
	local gui = Instance.new("BillboardGui")
	gui.Size = PANEL_SIZE
	gui.LightInfluence = 0
	for index, name in FIELDS do
		local label = Instance.new("TextLabel")
		label.Name = name
		label.Size = UDim2.fromScale(1, 1 / #FIELDS)
		label.Position = UDim2.fromScale(0, (index - 1) / #FIELDS)
		label.BackgroundTransparency = 1
		label.TextScaled = true
		label.FontFace = Font.fromEnum(Enum.Font.FredokaOne)
		label.TextColor3 = if name == "Income" then INCOME_COLOR elseif name == "Status" then STATUS_COLOR else TEXT_COLOR
		label.TextStrokeColor3 = STROKE_COLOR
		label.TextStrokeTransparency = 0
		label.Text = ""
		label.Parent = gui
	end
	return gui
end

local function doorBox(door: Instance): (CFrame?, Vector3?)
	if door:IsA("BasePart") then
		local part = door :: BasePart
		return part.CFrame, part.Size
	elseif door:IsA("Model") then
		return (door :: Model):GetBoundingBox()
	end
	return nil, nil
end

local function hidePanel(watch: PlotWatch)
	local gui, point = watch.Gui, watch.Point
	watch.Gui, watch.Point, watch.Text = nil, nil, nil
	if gui then
		gui:Destroy()
	end
	if point then
		point:Destroy()
	end
end

local function showPanel(watch: PlotWatch, door: Instance): BillboardGui?
	local existing = watch.Gui
	if existing and existing.Parent ~= nil then
		return existing
	end
	local parent = playerGui
	local part: BasePart? = nil
	if door:IsA("BasePart") then
		part = door :: BasePart
	elseif door:IsA("Model") then
		part = mainPart(door :: Model)
	end
	local cf, size = doorBox(door)
	if parent == nil or part == nil or cf == nil or size == nil then
		return nil
	end
	local model = template()
	if model == nil then
		FallbackSignal.Report(
			"ShopInfo",
			"billboard absent (ou pas un BillboardGui)",
			`ReplicatedStorage.{table.concat(UI.BillboardFolder, ".")}.{TEMPLATE_NAME}`
		)
	end
	local gui = if model then model:Clone() else placeholderPanel()
	gui.Name = PANEL_PREFIX .. watch.Plot.Name
	gui.ResetOnSpawn = false
	-- Point d'accroche au-dessus du milieu de la porte (les vantaux ne sont pas centrés). Vague 55 (a177, Cantin :
	-- « il est dans le mur ») : dans le plan de la porte, il tombait dans le linteau (Header de PlotDoor) ; il passe
	-- devant, côté rue, à PvP.ShopPanelForward studs du plan de la vitre (sa normale, à l'opposé du volume Bounds).
	local normal = if size.X < size.Z then cf.RightVector else cf.LookVector
	normal = Vector3.new(normal.X, 0, normal.Z)
	local bounds = boundsOf(watch)
	if bounds and (bounds.Position - cf.Position):Dot(normal) > 0 then
		normal = -normal
	end
	local forward = if normal.Magnitude > 1e-3 then normal.Unit * PvP.ShopPanelForward else Vector3.zero
	local point = Instance.new("Attachment")
	point.Name = POINT_NAME
	point.Parent = part
	point.WorldPosition = cf.Position + Vector3.new(0, size.Y / 2 + PANEL_LIFT, 0) + forward
	gui.Adornee = point
	gui.Parent = parent
	watch.Gui, watch.Point = gui, point
	return gui
end

local function doorHP(door: Instance): number
	if door:GetAttribute(BROKEN_ATTRIBUTE) == true then
		return 0
	end
	local maxHp = number(door, MAX_HP_ATTRIBUTE) or 0
	local windowId = door:GetAttribute(WINDOW_ID_ATTRIBUTE)
	local api = windows
	if api and type(windowId) == "string" then
		local ok, hp = pcall(api.GetHP, windowId)
		if ok and type(hp) == "number" then
			return hp
		end
	end
	return maxHp
end

-- Cantin 21/12 (Features.RobBanDistinct / …Dev), relu à chaque tour : l'interdiction du joueur local ne ressemble plus à un
-- verrou, et le vrai verrou passe avant elle : il s'affiche pareil chez tous les joueurs.
local function banDistinct(): boolean
	return FeaturesCfg.RobBanDistinct == true or (FeaturesCfg.RobBanDistinctDev == true and ProductIdsCfg.IsDev == true)
end

local function statusOf(plot: Model): string?
	if plot:GetAttribute(NEW_PLAYER_ATTRIBUTE) == true then
		return STATUS.NewPlayer
	end
	-- L-981 : bouclier de base ; attribut posé seulement interrupteur allumé (BaseShieldService).
	local shieldLeft = if BaseShield then BaseShield.Left(plot, Workspace:GetServerTimeNow()) else 0
	if shieldLeft > 0 then
		return string.format(BaseShield.PanelText, BaseShield.FormatTime(shieldLeft))
	end
	local distinct = banDistinct()
	local left = cooldownLeft(plot)
	if left > 0 and not distinct then
		return string.format(STATUS.Cooldown, math.ceil(left))
	end
	-- Cantin 17/12 (mini-jeu du verrou) : la fenêtre de vol reste ouverte pour l'intrus retenu dedans ; de dehors, la
	-- boutique est verrouillée : le verrou passe avant « OPEN » (avant le 17/12, jamais les deux à la fois).
	local lockedUntil = plot:GetAttribute(LOCKED_UNTIL_ATTRIBUTE)
	if type(lockedUntil) == "number" and lockedUntil > Workspace:GetServerTimeNow() then
		return string.format(STATUS.Locked, math.ceil(lockedUntil - Workspace:GetServerTimeNow()))
	end
	if left > 0 then
		local seconds = math.ceil(left)
		return string.format(STATUS.Banned, seconds // 60, seconds % 60)
	end
	if plot:GetAttribute(OPEN_ATTRIBUTE) == true then
		return STATUS.Open -- vague 33 : plus de chrono chez un joueur
	end
	return nil
end

-- Miniature (tête) du joueur `userId`, demandée une fois en tâche de fond ; nil tant qu'elle n'est pas arrivée (ou
-- si Roblox l'a refusée : pas de nouvel essai, l'élément reste caché).
local function avatarOf(userId: number): string?
	local cached = avatars[userId]
	if cached ~= nil then
		return if cached ~= "" then cached else nil
	end
	avatars[userId] = ""
	task.spawn(function()
		local ok, image = pcall(function(): string
			local url: string = Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
			return url -- (url, prête) : seule l'url sert
		end)
		if ok and type(image) == "string" and image ~= "" then
			avatars[userId] = image
		end
	end)
	return nil
end

-- a316 (L-296) : image ICON_<itemId> (Contract/Icons), cherchée une fois par objet ; nil si elle n'est pas livrée.
local function iconOf(itemId: string): string?
	local known = icons[itemId]
	if known == nil then
		known = Icons.get(itemId) or ""
		icons[itemId] = known
	end
	return if known ~= "" then known else nil
end

-- Meilleur objet exposé de la boutique (règle du socle « BEST ITEM », voir BEST_FIELD) : son nom, sa rareté et
-- son ItemId (a316 : pour BestIcon).
local function bestItemOf(plot: Model): (string?, Rarities.Rarity?, string?)
	local bestName: string?, bestRarity: Rarities.Rarity?, bestId: string?, bestIncome = nil, nil, nil, -math.huge
	for _, watch in itemWatches do
		if watch.Plot ~= plot or watch.Model.Parent == nil then
			continue
		end
		local itemId = watch.Model:GetAttribute(ITEM_ID_ATTRIBUTE)
		local item = if type(itemId) == "string" then Items.ById[itemId] else nil
		local rarityId: any = if item then watch.Model:GetAttribute(RARITY_ATTRIBUTE) or item.Rarity else nil
		local rarity = if type(rarityId) == "string" then Rarities.ById[rarityId] else nil
		if item == nil or rarity == nil then
			continue
		end
		local income = number(watch.Model, INCOME_ATTRIBUTE) or 0
		local current = bestRarity
		if current == nil or income > bestIncome or (income == bestIncome and rarity.Order > current.Order) then
			bestName, bestRarity, bestId, bestIncome = item.DisplayName, rarity, item.Id, income
		end
	end
	return bestName, bestRarity, bestId
end

-- OwnerAvatar et BestItem (facultatifs) : montrés ou cachés, écrits seulement s'ils changent.
local function refreshExtras(gui: BillboardGui, plot: Model, text: PanelText)
	local avatarElement = Find.path(gui, AVATAR_FIELD)
	if avatarElement and avatarElement:IsA("ImageLabel") then
		local image = avatarElement :: ImageLabel
		local owner = ownerOf(plot)
		local url = if owner then avatarOf(owner.UserId) else nil
		if image.Visible ~= (url ~= nil) then
			image.Visible = url ~= nil
		end
		if url and image.Image ~= url then
			image.Image = url
		end
	end
	local name, rarity, itemId = bestItemOf(plot)
	text.BestItem = name
	-- a316 (L-296) : BestIcon, l'image ICON_ du même objet ; vidée et cachée sans objet ou sans icône livrée.
	local texture = if name and itemId then iconOf(itemId) else nil
	text.BestIcon = texture
	local iconElement = Find.path(gui, BEST_ICON_FIELD)
	if iconElement and iconElement:IsA("ImageLabel") then
		local icon = iconElement :: ImageLabel
		local shown: string = if texture then texture else ""
		if icon.Image ~= shown then
			icon.Image = shown
		end
		if icon.Visible ~= (texture ~= nil) then
			icon.Visible = texture ~= nil
		end
	end
	local element, label = panelField(gui, BEST_FIELD)
	if element and label then
		if element.Visible ~= (name ~= nil) then
			element.Visible = name ~= nil
		end
		if name and label.Text ~= name then
			label.Text = name
		end
		if rarity and label.TextColor3 ~= rarity.Color then
			label.TextColor3 = rarity.Color
		end
	end
end

local function refreshPanel(watch: PlotWatch, root: BasePart?, safe: boolean?)
	local plot = watch.Plot
	local name, income = shopOwner(plot)
	local bounds = boundsOf(watch)
	local far = bounds ~= nil and root ~= nil and safe ~= true and distanceTo(bounds, root.Position) > PvP.ScoutDistance
	if name == nil or isMine(plot) or root == nil or bounds == nil or far then
		hidePanel(watch)
		return
	end
	local door = doorOf(watch)
	local gui = if door then showPanel(watch, door) else nil
	if door == nil or gui == nil then
		hidePanel(watch)
		return
	end
	local text: PanelText = {
		OwnerName = string.format(SHOP_NAME, name),
		Income = Format.income(income),
		HP = string.format(HP_TEXT, Format.hp(doorHP(door)), Format.hp(number(door, MAX_HP_ATTRIBUTE) or 0)),
		Status = statusOf(plot),
	}
	watch.Text = text
	for _, name in FIELDS do
		local element, label = panelField(gui, name)
		if element and label then
			local value = (text :: any)[name]
			local visible = value ~= nil
			local shown = if value ~= nil then value else ""
			if element.Visible ~= visible then
				element.Visible = visible
			end
			if label.Text ~= shown then
				label.Text = shown
			end
		end
	end
	refreshExtras(gui, plot, text)
end

-- Suivi ---------------------------------------------------------------------------------------------------------

-- Numéros d'état des boutiques, uniques pour toute la session (une boutique suivie à nouveau après le
-- streaming ne reprend jamais un numéro déjà vu par ses objets).
local lastVersion = 0
local function newVersion(): number
	lastVersion += 1
	return lastVersion
end

local function watchPlot(instance: Instance): PlotWatch?
	-- Seules les boutiques de la map : le gabarit PLOT_Shop de Clément (ReplicatedStorage/Assets/Plots)
	-- porte aussi le tag, et il était suivi comme une 7e boutique.
	if not instance:IsA("Model") or not instance:IsDescendantOf(Workspace) then
		return nil
	end
	local existing = plotWatches[instance]
	if existing then
		return existing
	end
	local watch: PlotWatch = {
		Plot = instance :: Model,
		Bounds = nil,
		Door = nil,
		Allowed = false,
		Mine = false,
		Hold = PvP.StealGrabTime,
		Version = newVersion(),
		Gui = nil,
		Point = nil,
		Text = nil,
	}
	plotWatches[instance] = watch
	return watch
end

local function unwatchPlot(instance: Instance)
	local watch = plotWatches[instance]
	if watch then
		plotWatches[instance] = nil
		hidePanel(watch)
	end
end

-- État d'une boutique pour ce tour : droit de voler et boutique du joueur local ;
-- Version monte quand l'un d'eux change (ses objets sont revus au même tour).
local function updatePlot(watch: PlotWatch, root: BasePart?)
	local plot = watch.Plot
	local mine = isMine(plot)
	local allowed = canStealIn(watch, root)
	local hold = holdTime(plot)
	local changed = mine ~= watch.Mine or allowed ~= watch.Allowed or hold ~= watch.Hold
	watch.Mine, watch.Allowed, watch.Hold = mine, allowed, hold
	if changed then
		watch.Version = newVersion()
	end
end

local function watchItem(instance: Instance)
	if not instance:IsA("Model") or itemWatches[instance] ~= nil then
		return
	end
	local plot = plotOf(instance)
	local watch: ItemWatch = { Model = instance :: Model, Plot = plot, Prompt = nil, Seen = nil, Glass = nil }
	itemWatches[instance] = watch
	local state = if plot then watchPlot(plot) else nil
	if state then
		updatePlot(state, localRoot())
	end
	refreshItem(watch)
	watch.Glass = instance:GetAttributeChangedSignal("UnderGlass"):Connect(function() -- Cantin 21/12 : vitre posée ou cassée
		watch.Seen = nil
		refreshItem(watch)
	end)
end

local function unwatchItem(instance: Instance)
	local watch = itemWatches[instance]
	if watch == nil then
		return
	end
	itemWatches[instance] = nil
	if watch.Glass then
		watch.Glass:Disconnect()
	end
	removePrompt(watch)
end

local function refreshAll()
	local root = localRoot()
	-- a457 (L-335 point 3) : joueur local en zone safe, calculé une fois par tour.
	local safe = SAFE_ZONE_PANELS and root ~= nil and SafeZoneApi.Contains(root.Position) == true
	for _, watch in plotWatches do
		updatePlot(watch, root)
		refreshPanel(watch, root, safe)
	end
	for _, watch in itemWatches do
		refreshItem(watch)
	end
end

-- API ---------------------------------------------------------------------------------------------------------

function PvPController.GetPanelText(plot: Instance): PanelText?
	local watch = plotWatches[plot]
	if watch == nil or watch.Gui == nil then
		return nil
	end
	return watch.Text
end

function PvPController.GetPrompt(itemModel: Instance): ProximityPrompt?
	local watch = itemWatches[itemModel]
	return if watch then watch.Prompt else nil
end

local function optional(name: string, field: string): any
	local module = script.Parent:FindFirstChild(name)
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		if ok and type(result) == "table" and type((result :: any)[field]) == "function" then
			return result
		end
	end
	return nil
end

function PvPController.Start()
	Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	playerGui = localPlayer:WaitForChild("PlayerGui")
	animation = optional("AnimationController", "PlayPlayer")
	windows = optional("WindowController", "GetHP")

	for _, plot in CollectionService:GetTagged(PLOT_TAG) do
		watchPlot(plot)
	end
	CollectionService:GetInstanceAddedSignal(PLOT_TAG):Connect(function(plot: Instance)
		watchPlot(plot)
	end)
	CollectionService:GetInstanceRemovedSignal(PLOT_TAG):Connect(unwatchPlot)
	for _, item in CollectionService:GetTagged(DISPLAY_TAG) do
		watchItem(item)
	end
	-- Avec StreamingEnabled, les objets exposés arrivent et repartent avec la zone autour du joueur.
	CollectionService:GetInstanceAddedSignal(DISPLAY_TAG):Connect(watchItem)
	CollectionService:GetInstanceRemovedSignal(DISPLAY_TAG):Connect(unwatchItem)
	localPlayer:GetAttributeChangedSignal(CARRYING_ATTRIBUTE):Connect(refreshAll)

	if RunService:IsStudio() then
		local watched = 0
		for _ in plotWatches do
			watched += 1
		end
		print(`[PvPController] {watched} boutique(s) suivie(s) pour le repérage et le vol`)
	end
	while true do
		task.wait(REFRESH_INTERVAL)
		xpcall(refreshAll, function(err: any)
			warn(`[PvPController] {err}`)
		end)
	end
end

return PvPController
