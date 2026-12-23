--!strict
-- HeldItemService (demande de Cantin du 2026-11-14, agent a142) : un objet de l'inventaire choisi dans la
-- barre du bas UI_Hotbar va DANS LA MAIN du joueur, comme un outil, visible par tous, à la taille qu'il a sur
-- un présentoir (modèle ITM_ de Clément à l'échelle du jeu, mutation de taille Tiny à Colossal comprise).
--
-- Rôle :
--   - remote HoldItem(itemUid) (HotbarController → InventoryController.HoldItem ; Net a contrôlé la forme et
--     le débit). Refusé, rien ne change (une ligne en Studio), si : profil pas chargé, personnage absent ou
--     mort, portage en cours (attribut Carrying de CarryService), objet qui n'est pas à lui ou inconnu du
--     catalogue, exposé (Display), au coffre-fort (Vault), tenu par un voleur (DisplayService.IsHeld), posé
--     au sol sous antivol (Spot), ou absent de l'état de l'inventaire (InventoryService : pas encore révélé
--     après une ouverture). Accepté : l'objet tenu avant (s'il y en a un) est rangé, puis un Tool neuf est
--     fait et mis en main (Humanoid:EquipTool, qui range l'outil de casse ou la batte). Le même uid déjà en
--     main : rien ne change ;
--   - le Tool : un modèle construit par DisplayService.BuildFloorItem (le même que sur un présentoir : copie
--     d'ITM_ ou bloc V0, Model:ScaleTo de la mutation, halo de rareté RarityHalo, attributs ItemId,
--     MutationSize, MutationEffect…), nommé HeldItem, tag de code CarriedItem (MutationFxController y montre
--     l'effet de la mutation, comme sur un objet porté), sans BB_Item (Cantin 17/12, HeldItem.Info : avec le BB_Item d'un
--     objet exposé, nom, rareté, $/s, mutation et poids, vu par tous). Ses pièces sont désancrées, sans
--     collision, ni contact, ni requête, sans masse, et soudées à une poignée invisible Handle au centre de
--     la boîte de l'objet. Tool.Grip suit Config/HeldItem (petit objet au bout de la main, gros objet tenu
--     par-dessous, centré devant le corps). Attribut HeldItemUid du Tool = son uid ; attribut HeldItem du
--     Player = l'uid tenu (absent sinon). CanBeDropped = false ;
--   - rien de ce qui compte ne vient du Tool : aucun service ne le lit, l'objet reste à sa place dans le
--     profil (Items), exposable, vendable et posable une seule fois comme avant. Le Tool est détruit dès qu'il
--     n'est plus en main (rangé par le client, autre outil ou autre objet pris, Humanoid:UnequipTools du
--     portage), à la mort, au retrait du personnage, au départ, à la fin du profil, au début d'un portage
--     (colis ou objet pris), et dès que l'objet ne peut plus être tenu (exposé, vendu, volé, au coffre-fort,
--     posé au sol) : revérifié à chaque changement de l'état de l'inventaire (attribut InventoryState) et
--     toutes les CheckInterval s. Il n'est jamais rangé dans le Backpack.
-- Braquage : l'outil de casse remplace l'objet tenu (touche, barre, écran, ou mis en main tout seul près
-- d'une vitrine cassable, InventoryController) ; WindowService ne compte que l'outil de casse.
--
-- API (côté serveur) :
--   HeldItemService.GetHeld(player) -> string?   uid de l'objet tenu en main (nil : rien)
--   HeldItemService.Stow(player)                 range l'objet tenu (rien s'il n'y en a pas)
--   HeldItemService.Give(player, itemUid) -> boolean
--       Vague 44 (a152) : met l'objet en main de lui-même (fin de l'antivol, UnboxService ; objet volé déposé,
--       PvPService) si le joueur a les mains libres : vivant, sans portage, AUCUN Tool en main (ni outil de
--       casse, ni batte, ni autre objet : V0 proposé, absent du doc, on ne lui retire rien de la main). L'état
--       de l'inventaire est d'abord réécrit (InventoryService.Refresh), puis les mêmes contrôles que HoldItem.
--       true : l'objet est en main ; false : il reste dans l'inventaire (la barre du bas lui donne sa
--       première case vide, HotbarController). Sans yield.
--   HeldItemService.OnInventoryState(player)
--       02/12 (Features.OwnerInventoryState) : l'état de l'inventaire de ce joueur vient de changer ; appelé par
--       InventoryService quand il n'écrit plus l'attribut InventoryState du Player (remote au seul propriétaire).
--       Même contrôle qu'au changement de l'attribut (l'objet tenu est rangé s'il n'est plus dans l'état). Sans yield.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local HeldItem = require(Shared.Config.HeldItem)
local Formulas = require(Shared.Config.Formulas) -- a469 : $/s de l'objet tenu (Tool, IncomeAttribute)
local Items = require(Shared.Config.Items)
local Mutations = require(Shared.Config.Mutations)
local ItemWeight = require(Shared.ItemWeight) -- vague 62 (a203)
local WeightConfig = require(Shared.Config.Weight)
local InventoryState = require(Shared.InventoryState)
local Net = require(Shared.Net.Net)
local RarityHalo = require(Shared.RarityHalo)
local ProfileTypes = require(Shared.Types.Profile)

local DataService = require(script.Parent.DataService)

type Data = ProfileTypes.Data
type ItemEntry = ProfileTypes.Item

-- Ce que ce service utilise de DisplayService (chargé au premier appel : pas de require croisé au chargement).
type DisplayApi = {
	-- held : Cantin 29/11 (bug 1) ; label : Cantin 17/12 (HeldItem.Info, BB_Item sur l'objet tenu)
	BuildFloorItem: (ownerUserId: number, pivot: CFrame, itemUid: string, entry: ItemEntry, held: boolean?, label: boolean?) -> Model?,
	IsHeld: (player: Player, itemUid: string) -> boolean,
	RaritySizeEverywhere: (() -> boolean)?, -- a496 (absent dans les bancs plus anciens : comme avant)
}

type Held = {
	uid: string,
	tool: Tool,
	connections: { RBXScriptConnection },
}

local CARRYING_ATTRIBUTE = "Carrying" -- CarryService : portage en cours
local HANDLE_NAME = "Handle"
local HANDLE_SIZE = Vector3.new(0.2, 0.2, 0.2) -- poignée invisible
-- Le modèle est construit à la place du joueur, puis soudé à la main : construit à y = -500 (l'ancienne
-- valeur), il arrivait pile à workspace.FallenPartsDestroyHeight et Roblox le détruisait souvent avec le Tool
-- avant que la soudure de la main ne le rattrape (vu en Play le 2026-11-14, 8 fois sur 10).
local BUILD_FALLBACK = CFrame.new(0, 50, 0) -- sans personnage : au-dessus du sol, loin de la hauteur de destruction

local function buildPivot(player: Player): CFrame
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root.CFrame
	end
	return BUILD_FALLBACK
end

local IS_STUDIO = RunService:IsStudio()

local HeldItemService = {}
HeldItemService.Priority = 120 -- après DataService, DisplayService et InventoryService

local held: { [Player]: Held } = {}
local displayApi: DisplayApi? = nil
local noticed: { [string]: boolean } = {}

local function log(message: string)
	if IS_STUDIO then
		print(`[HeldItemService] {message}`)
	end
end

local function once(key: string, message: string)
	if not noticed[key] then
		noticed[key] = true
		log(message)
	end
end

-- Vague 44 (a152) : InventoryService, chargé au premier appel de Give (il ne charge pas ce service).
-- 02/12 (Features.OwnerInventoryState) : GetState, l'état publié (attribut du Player, ou celui envoyé au seul propriétaire).
type InventoryApi = { Refresh: (player: Player) -> (), GetState: ((player: Player) -> InventoryState.State)? }
local inventoryApi: InventoryApi? = nil

local function inventory(): InventoryApi?
	if inventoryApi == nil then
		local module = script.Parent:FindFirstChild("InventoryService")
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module)
			if ok and type(result) == "table" then
				inventoryApi = result :: any
			end
		end
	end
	return inventoryApi
end

local function display(): DisplayApi?
	if displayApi == nil then
		local module = script.Parent:FindFirstChild("DisplayService")
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module)
			if ok and type(result) == "table" then
				displayApi = result :: any
			else
				once("display", `DisplayService pas chargé : {result}`)
			end
		end
	end
	return displayApi
end

------------------------------------------------------------------------------
-- L'objet peut-il être tenu ?
------------------------------------------------------------------------------

local function isDisplayed(data: Data, uid: string): boolean
	for _, stored in data.Display do
		if stored == uid then
			return true
		end
	end
	return false
end

local function inVault(data: Data, uid: string): boolean
	for _, stored in data.Vault do
		if stored == uid then
			return true
		end
	end
	return false
end

-- Dans l'état de l'inventaire publié (pas exposé) : objet révélé, montré au joueur.
local function inInventoryState(player: Player, uid: string): boolean
	-- 02/12 (Features.OwnerInventoryState) : l'état publié par InventoryService (coupé : l'attribut du Player, comme avant).
	local api = inventory()
	local state = if api and api.GetState
		then api.GetState(player)
		else InventoryState.Decode(player:GetAttribute(InventoryState.Attribute))
	for _, item in state.Items do
		if item.Uid == uid then
			return item.Slot == nil
		end
	end
	return false
end

-- Raison du refus, ou nil si l'objet `uid` peut être tenu par `player`.
local function refusal(player: Player, uid: string): string?
	local data = DataService.Get(player)
	if data == nil then
		return "profil pas chargé"
	end
	local entry = data.Items[uid]
	if type(entry) ~= "table" or Items.ById[entry.Id] == nil then
		return "objet absent de son profil"
	end
	if isDisplayed(data, uid) then
		return "exposé"
	end
	if inVault(data, uid) then
		return "au coffre-fort"
	end
	if (entry :: any).Spot ~= nil then
		return "posé au sol"
	end
	local api = display()
	if api and api.IsHeld(player, uid) then
		return "tenu par un voleur"
	end
	if not inInventoryState(player, uid) then
		return "pas dans l'état de l'inventaire"
	end
	return nil
end

------------------------------------------------------------------------------
-- Le Tool
------------------------------------------------------------------------------

-- Boîte des pièces du modèle (sans le halo) dans le repère de `frame` : centre et taille. `visibleOnly` (HandGrip) :
-- sans les pièces invisibles (Transparency = 1) ; aucune pièce visible : toutes, comme avant.
local function measure(model: Model, frame: CFrame, visibleOnly: boolean?): (Vector3, Vector3)
	local lo: Vector3? = nil
	local hi: Vector3? = nil
	for _, descendant in model:GetDescendants() do
		if
			descendant:IsA("BasePart")
			and descendant.Name ~= RarityHalo.DisplayPart
			and not (visibleOnly == true and (descendant :: BasePart).Transparency >= 1)
		then
			local part = descendant :: BasePart
			local half = part.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local point = frame:PointToObjectSpace(part.CFrame * Vector3.new(sx * half.X, sy * half.Y, sz * half.Z))
						local low: Vector3 = lo or point
						local high: Vector3 = hi or point
						lo = Vector3.new(math.min(low.X, point.X), math.min(low.Y, point.Y), math.min(low.Z, point.Z))
						hi = Vector3.new(math.max(high.X, point.X), math.max(high.Y, point.Y), math.max(high.Z, point.Z))
					end
				end
			end
		end
	end
	local low: Vector3? = lo
	local high: Vector3? = hi
	if low == nil or high == nil then
		if visibleOnly == true then
			return measure(model, frame, false)
		end
		return Vector3.zero, Vector3.zero
	end
	return (low + high) / 2, high - low
end

-- Objet tenu à deux mains (animation HoldItem) : même règle qu'AnimationController.NeedsTwoHands (attribut Weight du
-- modèle, sinon sa taille MutationSize ; noms et tailles comme là-bas).
local TWO_HAND_SIZES: { [string]: boolean } = { Big = true, Huge = true, Colossal = true, Titan = true, Cosmic = true }
local function twoHandsOf(model: Model): boolean
	local weight = model:GetAttribute(WeightConfig.Attribute)
	if type(weight) == "number" then
		return weight >= WeightConfig.TwoHandsFrom
	end
	local size = model:GetAttribute("MutationSize")
	return type(size) == "string" and TWO_HAND_SIZES[size] == true
end

-- Prise en main (Config/HeldItem) : où va le centre de l'objet, dans le repère de la main. `twoHands` : pose HoldItem
-- (HoldPitch, HoldRoll au lieu de Pitch, Roll).
local function gripOf(size: Vector3, twoHands: boolean?): CFrame
	local large = math.max(size.X, size.Y, size.Z) > HeldItem.LargeSize
	local offset = Vector3.new(
		if large then -HeldItem.LargeCenterShift else 0,
		if large then size.Y / 2 - HeldItem.LargeBelowHand else 0,
		-(size.Z / 2 + HeldItem.Forward)
	)
	if HeldItem.HandGrip and not large then
		-- Cantin 28/11 : la main dans l'objet, à GripHeight de sa hauteur depuis le bas et GripDepth de sa profondeur
		-- depuis l'arrière (avant : centre à hauteur de main, face arrière Forward devant elle, l'objet flottait).
		offset = Vector3.new(0, size.Y * (0.5 - HeldItem.GripHeight), -size.Z * (0.5 - HeldItem.GripDepth))
	end
	local yaw = CFrame.Angles(0, math.rad(HeldItem.Yaw), 0)
	if HeldItem.Level then
		-- a531 (L-500) : même place, objet tourné sur son centre de Pitch (axe X de la main) puis de Roll (axe -Z).
		-- 09/12 : valeurs mesurées sur la pose réellement jouée (ToolIdle_Item, ou HoldItem à deux mains ; Config/HeldItem).
		local pitch = if twoHands == true then HeldItem.HoldPitch else HeldItem.Pitch
		local roll = if twoHands == true then HeldItem.HoldRoll else HeldItem.Roll
		local level = CFrame.Angles(math.rad(pitch), 0, 0) * CFrame.Angles(0, 0, -math.rad(roll))
		return (CFrame.new(offset) * level * yaw):Inverse()
	end
	return (CFrame.new(offset) * yaw):Inverse()
end

local function buildTool(player: Player, uid: string, entry: ItemEntry): Tool?
	local api = display()
	if api == nil then
		return nil
	end
	-- Cantin 29/11 (bug 1, Config/Weight.HugeSize) : `held` = true, la taille du porté (au plus Weight.CarryMaxScale).
	-- Cantin 17/12 (HeldItem.Info) : avec le BB_Item d'un objet exposé (nom, rareté, $/s, mutation, poids), vu par tous.
	local model = if HeldItem.Info
		then api.BuildFloorItem(player.UserId, buildPivot(player), uid, entry, WeightConfig.HugeSize == true, true)
		elseif WeightConfig.HugeSize then api.BuildFloorItem(player.UserId, buildPivot(player), uid, entry, true)
		else api.BuildFloorItem(player.UserId, buildPivot(player), uid, entry)
	if model == nil then
		return nil
	end
	model.Name = HeldItem.ModelName
	-- Vague 62 (a203) : un objet lourd (poids, Config/Weight) se tient à sa taille, au plus Weight.HeldMaxScale (V0),
	-- pour ne pas cacher le joueur. Échec : la taille du présentoir, sans bruit.
	-- a491 (L-429 point 1) : plafond compté depuis l'échelle propre du modèle livré (attribut Weight.BaseScaleAttribute
	-- posé par DisplayService, absent = 1) ; un modèle à l'échelle 1 : comme avant.
	-- a496 (Cantin, 26/11 ; DisplaySize.Everywhere) : plus aucun plafond en main ; l'objet garde la taille de BuildFloorItem
	-- (la plus grande de sa taille par rareté et de celle de son poids).
	local everywhere = api.RaritySizeEverywhere
	-- Cantin 29/11 (bug 1, Config/Weight.HugeSize) : en main, la vraie taille, comme porté, sans HeldMaxScale (BuildFloorItem
	-- avec `held` : au plus Weight.CarryMaxScale, la taille du modèle à 10 000 kg). Coupé : comme avant.
	local uncapped = type(everywhere) == "function" and everywhere() == true
	uncapped = uncapped or WeightConfig.HugeSize
	local okBase, base = pcall(model.GetAttribute, model, WeightConfig.BaseScaleAttribute)
	local cap = WeightConfig.HeldMaxScale * (if okBase and type(base) == "number" and base > 0 and base < math.huge then base else 1)
	if not uncapped and model:GetScale() > cap then
		pcall(model.ScaleTo, model, cap)
	end
	-- a178 (Cantin, 15/11) : objet encore sous antivol (profil : AntiTheft, UnlockAt) : UnboxController y montre
	-- le même verrou qu'au sol (BB_AntiTheft), jusqu'à la fin de l'antivol. Visuel seulement. Posé avant le tag.
	if entry.AntiTheft == true then
		model:SetAttribute(HeldItem.LockedAttribute, true)
		local unlockAt = entry.UnlockAt
		if type(unlockAt) == "number" and unlockAt == unlockAt then
			model:SetAttribute(HeldItem.UnlockAtAttribute, unlockAt)
		end
	end
	CollectionService:AddTag(model, HeldItem.CarriedTag)
	local pivot = model:GetPivot()
	local center, size = measure(model, pivot, HeldItem.HandGrip)

	local handle = Instance.new("Part")
	handle.Name = HANDLE_NAME
	handle.Size = HANDLE_SIZE
	handle.Transparency = 1
	handle.CanCollide = false
	handle.CanTouch = false
	handle.CanQuery = false
	handle.Massless = true
	handle.Anchored = false
	handle.CFrame = pivot * CFrame.new(center)

	-- L-1018 : objet articulé (Shared/ItemJoints) : ses pièces portées par Root ne sont pas soudées. nil : comme avant.
	local jointsModule = Shared:FindFirstChild("ItemJoints")
	local driven: { [BasePart]: CFrame }? = if jointsModule then (require(jointsModule :: any) :: any).Driven(model) else nil
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			local part = descendant :: BasePart
			part.Anchored = false
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			part.Massless = true
			if driven == nil or driven[part] == nil then
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = handle
				weld.Part1 = part
				weld.Parent = part
			end
		end
	end

	local def = Items.ById[entry.Id]
	local tool = Instance.new("Tool")
	tool.Name = Mutations.ItemName(def.DisplayName, Mutations.Sanitize(entry.Mutation))
	tool.ToolTip = tool.Name
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.Grip = gripOf(size, twoHandsOf(model))
	tool:SetAttribute(HeldItem.ToolAttribute, uid)
	-- a469 : le $/s de l'objet, lu par HeldIncomeController chez tous les joueurs (même règle qu'InventoryService :
	-- rareté, zone et rang de l'objet, mutation et poids compris, sans bonus), arrondi comme lui (a493 :
	-- Formulas.RoundIncome ; a524) : le porteur et les autres lisent le même nombre. Coupé (IncomeForAll) : rien.
	if HeldItem.IncomeForAll then
		local income = Formulas.RoundIncome(Formulas.ItemIncome(def.Id) * Mutations.IncomeMultiplier(entry.Mutation, entry.Weight))
		tool:SetAttribute(HeldItem.IncomeAttribute, income)
	end
	handle.Parent = tool
	model.Parent = tool
	return tool
end

------------------------------------------------------------------------------
-- Tenir, ranger
------------------------------------------------------------------------------

local function stow(player: Player)
	local current = held[player]
	if current == nil then
		return
	end
	held[player] = nil
	for _, connection in current.connections do
		connection:Disconnect()
	end
	if current.tool.Parent ~= nil then
		current.tool:Destroy()
	end
	if player:GetAttribute(HeldItem.PlayerAttribute) == current.uid then
		player:SetAttribute(HeldItem.PlayerAttribute, nil)
	end
end

local function recheck(player: Player)
	local current = held[player]
	if current == nil then
		return
	end
	local reason = refusal(player, current.uid)
	if reason ~= nil then
		log(`{player.Name} : {current.uid} rangé ({reason})`)
		stow(player)
	elseif player:GetAttribute(CARRYING_ATTRIBUTE) ~= nil then
		stow(player)
	end
end

local function onHoldItem(player: Player, itemUid: string)
	local current = held[player]
	if current and current.uid == itemUid and current.tool.Parent == player.Character then
		return -- déjà en main
	end
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if character == nil or humanoid == nil or humanoid.Health <= 0 then
		log(`{player.Name} : HoldItem({itemUid}) refusé : personnage absent ou mort`)
		return
	end
	if player:GetAttribute(CARRYING_ATTRIBUTE) ~= nil then
		log(`{player.Name} : HoldItem({itemUid}) refusé : portage en cours`)
		return
	end
	local reason = refusal(player, itemUid)
	if reason ~= nil then
		log(`{player.Name} : HoldItem({itemUid}) refusé : {reason}`)
		return
	end
	local data = DataService.Get(player) :: Data -- vérifié par refusal
	local tool = buildTool(player, itemUid, data.Items[itemUid])
	if tool == nil then
		log(`{player.Name} : HoldItem({itemUid}) : modèle pas construit`)
		return
	end
	stow(player)
	local backpack = player:FindFirstChildOfClass("Backpack")
	tool.Parent = backpack or character
	humanoid:EquipTool(tool)
	if tool.Parent ~= character then
		tool:Destroy()
		return
	end
	local entry: Held = { uid = itemUid, tool = tool, connections = {} }
	held[player] = entry
	player:SetAttribute(HeldItem.PlayerAttribute, itemUid)
	table.insert(
		entry.connections,
		tool.AncestryChanged:Connect(function()
			if held[player] == entry and tool.Parent ~= player.Character then
				stow(player) -- rangé, remplacé par un autre outil, personnage retiré
			end
		end)
	)
	table.insert(
		entry.connections,
		humanoid.Died:Connect(function()
			if held[player] == entry then
				stow(player)
			end
		end)
	)
end

------------------------------------------------------------------------------
-- API
------------------------------------------------------------------------------

function HeldItemService.GetHeld(player: Player): string?
	local current = held[player]
	return if current then current.uid else nil
end

function HeldItemService.Stow(player: Player)
	stow(player)
end

function HeldItemService.Give(player: Player, itemUid: string): boolean
	local character = player.Character
	if character == nil or character:FindFirstChildOfClass("Tool") ~= nil then
		return false -- mains prises (outil, batte, autre objet) : il reste dans l'inventaire
	end
	local api = inventory()
	if api then
		api.Refresh(player) -- l'objet doit être dans l'état de l'inventaire (refusal)
	end
	onHoldItem(player, itemUid)
	return HeldItemService.GetHeld(player) == itemUid
end

-- 02/12 (Features.OwnerInventoryState) : voir l'API.
function HeldItemService.OnInventoryState(player: Player)
	local ok, err = pcall(recheck :: any, player)
	if not ok then
		warn(`[HeldItemService] objet tenu de {player.Name} : {err}`)
	end
end

local function watchPlayer(player: Player)
	player:GetAttributeChangedSignal(InventoryState.Attribute):Connect(function()
		recheck(player)
	end)
	player:GetAttributeChangedSignal(CARRYING_ATTRIBUTE):Connect(function()
		if player:GetAttribute(CARRYING_ATTRIBUTE) ~= nil then
			stow(player) -- un colis ou un objet pris : mains libres
		end
	end)
	player.CharacterRemoving:Connect(function()
		stow(player)
	end)
end

function HeldItemService.Init()
	Net.Server.HoldItem:Connect(onHoldItem)
	Players.PlayerAdded:Connect(watchPlayer)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	Players.PlayerRemoving:Connect(stow)
	DataService.OnProfileReleasing(stow)
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed < HeldItem.CheckInterval then
			return
		end
		elapsed = 0
		for player in table.clone(held) do
			local ok, err = pcall(recheck :: any, player) -- :: any : sans lui, l'ancien solveur croit que pcall ne renvoie qu'une valeur
			if not ok then
				warn(`[HeldItemService] objet tenu de {player.Name} : {err}`)
			end
		end
	end)
end

return HeldItemService
