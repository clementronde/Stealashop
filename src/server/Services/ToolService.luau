--!strict
-- ToolService (DEV-013) : outils de casse possédés, outil équipé et dégâts par coup
-- (Partie 1, sections 5.2, 7.1 et 7.2 ; sauvegarde 9.5 : Tools.Owned et Tools.Equipped).
--
-- On garde tous les outils achetés et on en équipe un (5.2). L'outil équipé est donné au
-- joueur sous forme de Tool Roblox, rendu à chaque apparition dès que le Backpack est prêt :
-- c'est le premier outil du Backpack, touche 1 (Balance.Hotbar.ToolSlot). La barre Roblox est cachée
-- depuis L-079 : on l'équipe depuis l'écran UI_Inventory ou avec les touches 1 et 2 (InventoryController).
-- Modèle : le `TOOL_*` de Clément (Config.Tools, champ Asset), cherché par son nom dans
-- ReplicatedStorage/Assets (Assets/Tools prévu) ; tant qu'il n'est pas livré, une poignée
-- grise V0. Les poings n'ont pas de modèle : Tool sans poignée. Le Tool porte l'attribut
-- `ToolId` (Id de Config.Tools), lu par HitController (client).
-- Aucun remote ici : les achats passeront par ShopService (BuyItem), les coups par WindowService.
--
-- La batte (DEV-043, 6.2 ; valeurs : Config/Bat) : tout le monde l'a, en slot 2 de la hotbar
-- (Bat.HotbarSlot). Un Tool fait du modèle `TOOL_Batte` de Clément (Bat.Asset, même recherche et
-- même préparation que les outils de casse), poignée grise V0 s'il n'est pas livré, nommé Bat.DisplayName.
-- Donné juste après l'outil de casse, à chaque apparition comme lui : la hotbar de Roblox range les
-- outils dans l'ordre où ils arrivent dans le Backpack, et un outil de casse remplacé (achat, Equip)
-- reprend la place libérée, le slot 1. Jamais avant l'outil de casse (profil pas encore chargé : ni
-- l'un ni l'autre). Elle porte l'attribut `BatTool` = true et jamais `ToolId` : HitController,
-- TutorialController et WindowService (IsHoldingTool) ne la prennent pas pour un outil de casse.
-- Son coup : BatService (serveur) et BatController (client).
-- L-824 (Features.TutorialSafe / …Dev) : pendant le tuto (attribut TutorialStep > 0 du Player, posé par TutorialService),
-- pas de batte : retirée au début, jamais redonnée, attribut BatHidden = true sur le Player ; donnée (et BatHidden
-- retiré) dès que TutorialStep repasse à 0. Le tuto n'en a besoin à aucune étape (portes cassées à l'outil).
--
-- Bat Bat, l'arme de la 3e nuit gagnée (L-1043, Features.NightBatBat, Config/Tools.NightWeapon) : à qui a gagné assez de nuits
-- (NightsSurvived du profil, Config/NightQuests.Has), jamais écrite dans Tools.Owned ; un coup vaut celui de la meilleure arme possédée.
-- Tools.Equipped peut la garder ; plus à lui, interrupteur coupé ou modèle absent : sa meilleure arme en main, rien n'est écrit.
--
-- API (serveur) :
--   ToolService.GetHitDamage(player) -> number
--       Dégâts par coup (v2, Cantin 2026-11-14) = puissance de l'outil équipé × M aura : c'est la
--       « Strength » du HUD et des panneaux. Plus de Force. 0 tant que le profil n'est pas chargé.
--       L-645 (Features.AurasRemoved, Config/AuraMerge) : puissance compensée de l'outil (× l'aura du kit de sa zone, à la
--       place du multiplicateur d'aura), sans aura.
--   ToolService.GetAuraMultiplier(player) -> number
--       Point d'accroche : renvoie 1. CosmeticService le remplace par le multiplicateur de
--       l'aura équipée (ToolService.GetAuraMultiplier = function(player) ... end).
--       Une erreur ou une valeur qui n'est pas un nombre > 0 compte pour 1.
--   ToolService.Equip(player, toolId) -> boolean
--       Équipe un outil possédé et remplace le Tool donné (remis en main s'il y était).
--       false si le profil n'est pas chargé, l'outil inconnu ou pas possédé.
--   ToolService.Grant(player, toolId) -> boolean
--       Ajoute l'outil aux outils possédés, sans l'équiper (boutique d'armes, DEV-031). false pour l'arme de nuit : elle se mérite.
--   ToolService.Owns(player, toolId) -> boolean
--   ToolService.GetEquippedId(player) -> string?
--       Outil équipé ; un outil enregistré inconnu ou pas possédé compte comme les poings.
--   ToolService.IsHoldingTool(player) -> boolean
--       true si le joueur a son outil de casse en main (vérifié par WindowService). La batte n'en
--       est pas un.
--   ToolService.HoldTool(player) -> boolean
--       Cantin 14/12 (tuto v4, décision 1 « poings prêts » ; appelé par TutorialService à l'apparition des étapes 1 et 2) :
--       met l'outil de casse en main (le donne d'abord s'il manque), si le personnage est vivant et n'a aucun Tool en main
--       (on ne lui retire rien). true s'il l'a en main après l'appel. Sans yield.
--   ToolService.IsHoldingBat(player) -> boolean
--       true si le joueur a la batte en main (vérifié par BatService à chaque SwingBat).
--   ToolService.RefreshDamage(player)
--       Recalcule l'attribut Damage du Player. Appelé ici au chargement du profil, à chaque Equip et à chaque arme donnée ;
--       CosmeticService l'appelle quand l'aura équipée change (après avoir remplacé GetAuraMultiplier).
--
-- Attribut du Player (écrit seulement ici) : Damage = GetHitDamage, les dégâts d'un coup avec
-- l'outil équipé, les poings par défaut (7.1). Le HUD l'affiche (HudController, DEV-021) ; il ne
-- sert qu'à l'affichage : WindowService rappelle GetHitDamage à chaque coup.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Bat = require(Shared.Config.Bat)
local Formulas = require(Shared.Config.Formulas)
local Tools = require(Shared.Config.Tools)
local ProfileTypes = require(Shared.Types.Profile)

local DataService = require(script.Parent.DataService)

-- L-645 (Features.AurasRemoved) : Config/AuraMerge, chargé s'il est là (bancs à liste de modules fixe : auras d'avant).
local AuraMerge: any = (function(): any
	local ok, result = pcall(function(): any
		local module = Shared.Config:FindFirstChild("AuraMerge")
		return if module ~= nil then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end)()

-- L-1043 : Config/NightQuests, chargé s'il est là (bancs à liste de modules fixe : personne n'a l'arme de nuit).
local NightQuests: any = (function(): any
	local ok, result = pcall(function(): any
		return (require :: any)(Shared.Config:FindFirstChild("NightQuests"))
	end)
	return if ok and type(result) == "table" then result else nil
end)()

-- L-824 (Features.TutorialSafe, ou TutorialSafeDev dans le jeu DEV) : pas de batte pendant le tuto. Config/Features et
-- Config/ProductIds chargés s'ils sont là (bancs à liste de modules fixe) ; sans eux : coupé, la batte d'avant.
local TutorialSafeConfig: { Features: any, IsDev: boolean } = (function()
	local function load(name: string): any
		local ok, result = pcall(function(): any
			local module = Shared.Config:FindFirstChild(name)
			return if module ~= nil then (require :: any)(module) else nil
		end)
		return if ok and type(result) == "table" then result else nil
	end
	local ids = load("ProductIds")
	return { Features = load("Features"), IsDev = ids ~= nil and ids.IsDev == true }
end)()

type Data = ProfileTypes.Data
type ToolDef = Tools.Tool

-- Attribut du Tool donné au joueur : Id de l'outil (Config.Tools). Même nom dans HitController.
local TOOL_ID_ATTRIBUTE = "ToolId"
-- Attribut du Tool de la batte (true). Même nom dans BatController et HitController.
local BAT_ATTRIBUTE = "BatTool"
-- L-824 : attribut du Player posé par TutorialService (étape en cours, 0 ou absent : pas de tuto) ; attribut posé ici,
-- true tant que la batte est retenue pendant le tuto (lu par HotbarController et InventoryController).
local TUTORIAL_STEP_ATTRIBUTE = "TutorialStep"
local TUTORIAL_OUTRO_ATTRIBUTE = "TutorialOutro" -- Cantin 14/12 (Features.TutorialBatOutro), posé par TutorialService
local BAT_HIDDEN_ATTRIBUTE = "BatHidden"
-- Attribut du Player lu par le HUD (même nom dans HudController).
local DAMAGE_ATTRIBUTE = "Damage"
-- Attribut du Player posé par StatsService : la Force, qui entre dans les dégâts.
-- Dossier des modèles de Clément (9.2).
local ASSETS_FOLDER = "Assets"
-- V0 proposé, absent du doc : poignée grise des outils dont le TOOL_* n'est pas encore livré.
local PLACEHOLDER_SIZE = Vector3.new(0.4, 0.4, 2.5)
local PLACEHOLDER_COLOR = Color3.fromRGB(150, 150, 150)

local ToolService = {}

local liveTools: { [Player]: Tool } = {} -- Tool de casse donné, dans le Backpack ou en main
local liveBats: { [Player]: Tool } = {} -- batte donnée, dans le Backpack ou en main
local warnedAssets: { [string]: boolean } = {}
local auraHookWarned = false

function ToolService.GetAuraMultiplier(_player: Player): number
	return 1
end

local function owns(data: Data, toolId: string): boolean
	if toolId == Tools.NightWeapon.Id then
		return NightQuests ~= nil and NightQuests.Has(data.NightsSurvived, "Weapon")
	end
	return table.find(data.Tools.Owned, toolId) ~= nil
end

-- L'arme dont `toolId` a la puissance pour ce joueur (L-1043, Config/Tools.PowerSource).
local function powerSource(data: Data, toolId: string): ToolDef
	return Tools.PowerSource(toolId, function(id: string): boolean
		return owns(data, id)
	end) or Tools.ById[Tools.DefaultId]
end

-- Outil en main : l'équipé du profil s'il est connu et possédé, sinon l'outil de départ (les poings) ; l'arme de nuit plus à lui ou pas
-- en jeu : la meilleure possédée.
local function heldDef(data: Data): ToolDef
	local id = data.Tools.Equipped
	local def = Tools.ById[id]
	if def ~= nil and owns(data, def.Id) then
		return def
	end
	return if id == Tools.NightWeapon.Id then powerSource(data, id) else Tools.ById[Tools.DefaultId]
end

-- L'arme dont la force compte : celle en main ; l'arme de nuit : la meilleure possédée.
local function equippedDef(data: Data): ToolDef
	return powerSource(data, heldDef(data).Id)
end

local function auraMultiplier(player: Player): number
	-- L-645 (Features.AurasRemoved, Config/AuraMerge, lu à chaque coup) : auras retirées, plus de multiplicateur d'aura ;
	-- à sa place, la compensation de l'arme équipée (l'aura du kit de sa zone, AuraMerge.ZoneMultiplier) : un coup vaut
	-- alors la puissance compensée de l'arme (AuraMerge.ToolPower), calculée de la même façon.
	if AuraMerge ~= nil and AuraMerge.On() then
		local data = DataService.Get(player)
		local def = if data then equippedDef(data) else Tools.ById[Tools.DefaultId]
		return AuraMerge.ZoneMultiplier(def.TargetZones[1])
	end
	local ok, value = pcall(ToolService.GetAuraMultiplier, player)
	if ok and type(value) == "number" and value > 0 and value < math.huge then
		return value
	end
	if not auraHookWarned then
		auraHookWarned = true
		warn(`[ToolService] GetAuraMultiplier : erreur ou valeur invalide ({value}), multiplicateur 1 utilisé`)
	end
	return 1
end

-- Pièces d'un outil cloné : jamais ancrées, sans collision ni masse (elles suivent la main),
-- et soudées à la poignée si elles ne tiennent à rien. Les soudures déjà là (les WeldToHandle des
-- modèles de Clément, MOD-027) sont lues dans l'outil : GetJoints ne marche pas hors du Workspace.
local function prepareParts(tool: Tool, handle: BasePart)
	local joined: { [BasePart]: boolean } = {}
	for _, descendant in tool:GetDescendants() do
		if descendant:IsA("WeldConstraint") or descendant:IsA("JointInstance") then
			local joint = descendant :: any
			local ends: { Instance? } = { joint.Part0, joint.Part1 }
			for _, part in ends do
				if part ~= nil and part:IsA("BasePart") then
					joined[part :: BasePart] = true
				end
			end
		end
	end
	for _, descendant in tool:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = false
			descendant.CanCollide = false
			descendant.Massless = true
			if descendant ~= handle and not joined[descendant] then
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = handle
				weld.Part1 = descendant
				weld.Parent = descendant
			end
		end
	end
end

-- Tool fait du modèle TOOL_* de Clément, ou nil s'il n'est pas livré ou n'a pas de Handle.
local function fromAsset(assetName: string): Tool?
	local assets = ReplicatedStorage:FindFirstChild(ASSETS_FOLDER)
	local asset = if assets then assets:FindFirstChild(assetName, true) else nil
	if asset == nil then
		return nil
	end
	local clone = asset:Clone()
	local tool: Tool
	if clone:IsA("Tool") then
		tool = clone
	else
		-- Livré en Model : son contenu passe dans un Tool.
		tool = Instance.new("Tool")
		for _, child in clone:GetChildren() do
			child.Parent = tool
		end
		clone:Destroy()
	end
	-- Jamais de script dans un outil (CLAUDE.md, modèles et scripts FX).
	for _, descendant in tool:GetDescendants() do
		if descendant:IsA("LuaSourceContainer") then
			descendant:Destroy()
		end
	end
	local handle = tool:FindFirstChild("Handle")
	if handle == nil or not handle:IsA("BasePart") then
		if not warnedAssets[assetName] then
			warnedAssets[assetName] = true
			warn(`[ToolService] {asset:GetFullName()} : pas de pièce « Handle » en enfant direct (10.4), poignée grise utilisée`)
		end
		tool:Destroy()
		return nil
	end
	tool.RequiresHandle = true
	prepareParts(tool, handle :: BasePart)
	return tool
end

-- Tool V0 : poignée grise (modèle pas livré), ou rien en main (`withHandle` false : les poings).
local function placeholder(withHandle: boolean): Tool
	local tool = Instance.new("Tool")
	if not withHandle then
		tool.RequiresHandle = false -- les poings : rien en main
		return tool
	end
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = PLACEHOLDER_SIZE
	handle.Color = PLACEHOLDER_COLOR
	handle.Material = Enum.Material.SmoothPlastic
	handle.CanCollide = false
	handle.Massless = true
	handle.Parent = tool
	tool.RequiresHandle = true
	return tool
end

local function buildTool(def: ToolDef): Tool
	local asset = def.Asset
	local tool = (if asset then fromAsset(asset) else nil) or placeholder(asset ~= nil)
	tool.Name = def.DisplayName
	tool.ToolTip = def.DisplayName
	tool.CanBeDropped = false
	tool:SetAttribute(TOOL_ID_ATTRIBUTE, def.Id)
	return tool
end

-- La batte : TOOL_Batte de Clément, sinon une poignée grise V0 ; attribut BatTool, jamais ToolId.
local function buildBat(): Tool
	local tool = fromAsset(Bat.Asset)
	if tool == nil then
		if not warnedAssets[Bat.Asset] then
			warnedAssets[Bat.Asset] = true
			print(`[ToolService] {Bat.Asset} pas trouvé dans ReplicatedStorage/{ASSETS_FOLDER} : batte en poignée grise V0`)
		end
		tool = placeholder(true)
	end
	local bat = tool :: Tool
	bat.Name = Bat.DisplayName
	bat.ToolTip = Bat.DisplayName
	bat.CanBeDropped = false
	bat:SetAttribute(BAT_ATTRIBUTE, true)
	return bat
end

-- `tool` est-il au joueur, dans son Backpack actuel ou en main ?
local function isLive(player: Player, tool: Tool?): boolean
	if tool == nil then
		return false
	end
	local parent = tool.Parent
	return parent ~= nil and (parent == player.Character or parent == player:FindFirstChildOfClass("Backpack"))
end

local function hasLiveTool(player: Player): boolean
	return isLive(player, liveTools[player])
end

-- L-824 : batte retenue, interrupteur allumé et tuto en cours (TutorialStep > 0, relu à chaque appel).
local function batHidden(player: Player): boolean
	local features = TutorialSafeConfig.Features
	if features == nil or not (features.TutorialSafe == true or (features.TutorialSafeDev == true and TutorialSafeConfig.IsDev)) then
		return false
	end
	-- Cantin 14/12 (Features.TutorialBatOutro) : le message de fin du tuto explique la batte, elle est donnée dès lui.
	if player:GetAttribute(TUTORIAL_OUTRO_ATTRIBUTE) == true then
		return false
	end
	local step = player:GetAttribute(TUTORIAL_STEP_ATTRIBUTE)
	return type(step) == "number" and step > 0
end

-- Donne la batte si elle manque, seulement une fois l'outil de casse donné : elle arrive après lui
-- dans le Backpack, donc en slot 2 (Bat.HotbarSlot). L-824 : pendant le tuto, la retire à la place.
local function ensureBat(player: Player)
	if player.Parent ~= Players then
		return
	end
	if batHidden(player) then
		local old = liveBats[player]
		liveBats[player] = nil
		if old then
			old:Destroy()
		end
		player:SetAttribute(BAT_HIDDEN_ATTRIBUTE, true)
		return
	end
	if player:GetAttribute(BAT_HIDDEN_ATTRIBUTE) ~= nil then
		player:SetAttribute(BAT_HIDDEN_ATTRIBUTE, nil)
	end
	if not hasLiveTool(player) or isLive(player, liveBats[player]) then
		return
	end
	local backpack = player:FindFirstChildOfClass("Backpack")
	if backpack == nil then
		return
	end
	local old = liveBats[player]
	if old then
		old:Destroy()
	end
	local bat = buildBat()
	bat.Parent = backpack
	liveBats[player] = bat
end

-- (Re)donne l'outil équipé : l'ancien Tool est détruit d'abord, pour que le nouveau reprenne
-- son slot de la hotbar, puis remis en main si l'ancien y était.
local function giveTool(player: Player)
	local data = DataService.Get(player)
	local backpack = player:FindFirstChildOfClass("Backpack")
	if data == nil or backpack == nil then
		return
	end
	local character = player.Character
	local old = liveTools[player]
	local wasHeld = old ~= nil and character ~= nil and old.Parent == character
	if old then
		old:Destroy()
	end
	local tool = buildTool(heldDef(data))
	tool.Parent = backpack
	liveTools[player] = tool
	if wasHeld and character then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			humanoid:EquipTool(tool)
		end
	end
end

-- Donne l'outil s'il manque (nouvelle apparition, nouveau Backpack, profil tout juste chargé), puis
-- la batte derrière lui.
local function ensureTool(player: Player)
	if player.Parent ~= Players then
		return
	end
	if not hasLiveTool(player) then
		giveTool(player)
	end
	ensureBat(player)
end

local function watchPlayer(player: Player)
	-- Le Backpack est refait à chaque apparition : on attend la fin de l'apparition (defer).
	player.CharacterAdded:Connect(function()
		task.defer(ensureTool, player)
	end)
	player.ChildAdded:Connect(function(child: Instance)
		if child:IsA("Backpack") then
			task.defer(ensureTool, player)
		end
	end)
	-- L-824 : début du tuto (batte retirée) et fin (TutorialStep à 0 : batte donnée).
	player:GetAttributeChangedSignal(TUTORIAL_STEP_ATTRIBUTE):Connect(function()
		ensureBat(player)
	end)
	-- Cantin 14/12 : message de fin du tuto (TutorialOutro, posé par TutorialService) : batte donnée.
	player:GetAttributeChangedSignal(TUTORIAL_OUTRO_ATTRIBUTE):Connect(function()
		ensureBat(player)
	end)
	task.defer(ensureTool, player)
end

function ToolService.GetHitDamage(player: Player): number
	local data = DataService.Get(player)
	if data == nil then
		return 0
	end
	-- L-645 : auras retirées, auraMultiplier rend la compensation de l'arme (voir plus haut) : Power × M de sa zone.
	return Formulas.HitDamage(equippedDef(data).Power, auraMultiplier(player))
end

function ToolService.Equip(player: Player, toolId: string): boolean
	local data = DataService.Get(player)
	if data == nil or Tools.ById[toolId] == nil or not owns(data, toolId) then
		return false
	end
	if data.Tools.Equipped ~= toolId then
		data.Tools.Equipped = toolId
		giveTool(player) -- reprend le slot 1 libéré ; la batte garde le sien
		ensureBat(player)
	else
		ensureTool(player)
	end
	ToolService.RefreshDamage(player)
	return true
end

function ToolService.Grant(player: Player, toolId: string): boolean
	local data = DataService.Get(player)
	if data == nil or Tools.ById[toolId] == nil or toolId == Tools.NightWeapon.Id then
		return false
	end
	if not owns(data, toolId) then
		local before = heldDef(data).Id
		table.insert(data.Tools.Owned, toolId)
		-- L-1043 : l'arme de nuit équipée suit la meilleure arme ; quand elle n'est pas en jeu, c'est cette arme-là qui est en main.
		if heldDef(data).Id ~= before then
			giveTool(player)
			ensureBat(player)
		end
		ToolService.RefreshDamage(player)
	end
	return true
end

function ToolService.Owns(player: Player, toolId: string): boolean
	local data = DataService.Get(player)
	return data ~= nil and owns(data, toolId)
end

function ToolService.GetEquippedId(player: Player): string?
	local data = DataService.Get(player)
	return if data then heldDef(data).Id else nil
end

function ToolService.IsHoldingTool(player: Player): boolean
	local tool = liveTools[player]
	local character = player.Character
	return tool ~= nil and character ~= nil and tool.Parent == character
end

function ToolService.HoldTool(player: Player): boolean
	if ToolService.IsHoldingTool(player) then
		return true
	end
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if character == nil or humanoid == nil or humanoid.Health <= 0 or character:FindFirstChildOfClass("Tool") ~= nil then
		return false
	end
	ensureTool(player)
	local tool: Tool? = liveTools[player]
	if tool == nil or tool.Parent ~= player:FindFirstChildOfClass("Backpack") then
		return false
	end
	humanoid:EquipTool(tool)
	return tool.Parent == character
end

function ToolService.IsHoldingBat(player: Player): boolean
	local bat: Tool? = liveBats[player]
	local character = player.Character
	return bat ~= nil and character ~= nil and bat.Parent == character
end

function ToolService.RefreshDamage(player: Player)
	if DataService.Get(player) ~= nil then
		player:SetAttribute(DAMAGE_ATTRIBUTE, ToolService.GetHitDamage(player))
	end
end

function ToolService.Init()
	Players.PlayerAdded:Connect(watchPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		liveTools[player] = nil
		liveBats[player] = nil
	end)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	DataService.OnProfileLoaded(function(player: Player)
		ensureTool(player)
		ToolService.RefreshDamage(player)
	end)
end

return ToolService
