--!strict
-- RailAlertController (vague 34, L-127 point 3, client) : les pastilles « ! » des boutons de la colonne de
-- gauche du HUD, posées cachées par Clément dans UI_HUD.LeftRail (PC) et LeftRailTouch (téléphone) ; les
-- deux exemplaires de chaque pastille suivent la même règle. Allumage et battement : UI/AlertBadge (Visible,
-- UIScale Pulse 1 → 1,15 → 1 en 0,8 s). Une pastille s'éteint quand l'action est faite, pas à l'ouverture
-- de l'écran. Rien n'est envoyé au serveur : tout est lu sur ce qu'il publie.
--
--   IndexButton.IndexAlert         une prime de zone de l'Index à réclamer : zone complète (attribut
--                                  IndexDiscovered) pas encore réclamée (IndexClaimed) ; Config/Index,
--                                  IndexService. Éteinte si Features.Index est coupé.
--   InventoryButton.InventoryAlert un objet à poser ou prêt à exposer :
--                                    - un objet de l'inventaire sous antivol, à poser au sol de sa boutique
--                                      (champ AntiTheft de l'attribut InventoryState, Shared/InventoryState) ;
--                                    - un objet à lui posé au sol dont l'antivol est fini (« UNLOCKED! ») :
--                                      Model taggé FloorItem, OwnerUserId = son UserId, UnlockAt passé (heure
--                                      serveur ; UnboxService), à reprendre pour l'exposer.
--   RebirthButton.RebirthAlert     une renaissance possible (vague 72, a244 : Features.Rebirth à true) :
--                                  attribut Rebirths posé (RebirthService), RebirthItemOwned vrai (objet requis
--                                  hors sol, revu chaque seconde par le serveur) et attribut Cash au moins égal
--                                  à l'argent du palier suivant (Config/Rebirths). Même règle que ConfirmButton
--                                  (RebirthController) ; l'argent des plaques n'est pas compté. Cantin (06/12) :
--                                  éteinte aussi tant que RebirthZoneReady est false (verrou de zone, table 2).
--   SkillTreeButton.SkillTreeAlert une amélioration achetable : une compétence ouverte (OpensWhen), niveau
--                                  suivant codé (Coded), avec un prix, pas au maximum, et l'argent du joueur
--                                  (attribut Cash) au moins égal à ce prix. Même règle que l'écran
--                                  (SkillTreeController : prix blanc, BuyButton) et que SkillTreeService. Une tuile
--                                  à renaissance encore fermée (L-173, SkillTree.NeedsRebirth) ne compte pas.
-- Recalcul : à chaque changement d'un attribut du joueur ou d'un tag FloorItem (une fois par image au plus),
-- et toutes les REFRESH s (fin d'un antivol). HUD recréé (ResetOnSpawn) : rebranché.
--
-- API (client ; bancs, barre de commande en Studio) :
--   RailAlertController.GetState() -> { Index: boolean, Inventory: boolean, Rebirth: boolean, SkillTree: boolean }
--   RailAlertController.Refresh()   recalcule tout de suite

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Features = require(Config:WaitForChild("Features"))
local Index = require(Config:WaitForChild("Index"))
local SkillTree = require(Config:WaitForChild("SkillTree"))
local InventoryState = require(Shared:WaitForChild("InventoryState"))
local AlertBadge = require(Shared:WaitForChild("AlertBadge"))

type AlertState = { Index: boolean, Inventory: boolean, Rebirth: boolean, SkillTree: boolean }

local HUD = "UI_HUD"
-- Pastilles de Clément (L-127 point 3), une par bouton de la colonne, dans LeftRail et LeftRailTouch.
local INDEX_ALERT = "IndexAlert"
local INVENTORY_ALERT = "InventoryAlert"
local REBIRTH_ALERT = "RebirthAlert"
local SKILL_TREE_ALERT = "SkillTreeAlert"
local CASH_ATTRIBUTE = "Cash" -- DataService
local REBIRTH_OWNED_ATTRIBUTE = "RebirthItemOwned" -- RebirthService (vague 72)
local REBIRTH_ZONE_ATTRIBUTE = "RebirthZoneReady" -- RebirthService (Cantin, 06/12) : false = zone demandée pas braquée
-- Objet sous antivol posé au sol (UnboxService, vague 31).
local FLOOR_ITEM_TAG = "FloorItem"
local OWNER_ATTRIBUTE = "OwnerUserId"
local UNLOCK_AT_ATTRIBUTE = "UnlockAt"
-- V0 proposé, absent du doc : cadence (s) du recalcul de ce qui dépend de l'heure (antivol, colis).
local REFRESH = 0.5

local RailAlertController = {}

local localPlayer = Players.LocalPlayer
local hud: ScreenGui? = nil
local badges: { [string]: { GuiObject } } = {}
local state: AlertState = { Index = false, Inventory = false, Rebirth = false, SkillTree = false }
local dirty = true

------------------------------------------------------------------------------
-- Règles
------------------------------------------------------------------------------

local function indexPending(): boolean
	if not Features.Index then
		return false
	end
	local discovered = Index.Decode(localPlayer:GetAttribute(Index.Attribute))
	local claimed = Index.DecodeZones(localPlayer:GetAttribute(Index.ClaimedAttribute))
	return #Index.ClaimableZones(discovered, claimed) > 0
end

-- Lot perf-client (22/12, ClientRepeatLite) : inventaire relu seulement quand son texte change (refresh passe à chaque
-- changement d'attribut du joueur : vitesse, argent…).
local repeatLite: () -> boolean = function(): boolean
	return false
end
pcall(function()
	repeatLite = (require((Shared :: any):FindFirstChild("PerfLite")) :: any).Watch("ClientRepeatLite")
end)
local seenText: any = nil
local seenPending: boolean? = nil

-- Un objet sous antivol à poser au sol de sa boutique ?
local function antiTheftPending(): boolean
	local text = localPlayer:GetAttribute(InventoryState.Attribute)
	local known = seenPending
	if known ~= nil and text == seenText and repeatLite() then
		return known
	end
	local pending = false
	for _, item in InventoryState.Decode(text).Items do
		if item.AntiTheft == true and item.Slot == nil then
			pending = true
			break
		end
	end
	seenText, seenPending = text, pending
	return pending
end

local function inventoryPending(now: number): boolean
	if antiTheftPending() then
		return true
	end
	for _, model in CollectionService:GetTagged(FLOOR_ITEM_TAG) do
		if model:GetAttribute(OWNER_ATTRIBUTE) == localPlayer.UserId then
			local unlockAt = model:GetAttribute(UNLOCK_AT_ATTRIBUTE)
			if type(unlockAt) == "number" and unlockAt <= now then
				return true -- antivol fini : à reprendre et exposer
			end
		end
	end
	return false
end

-- Vague 72 (a244) : la renaissance est ouverte (Features.Rebirth) ; pastille allumée quand la prochaine est
-- possible d'après ce que publie RebirthService : attribut Rebirths posé, RebirthItemOwned vrai, argent (attribut
-- Cash) au moins égal à celui du palier suivant (Config/Rebirths, chargé au premier besoin : false = introuvable).
local rebirthsConfig: any = nil
local function rebirthPending(): boolean
	local done = SkillTree.RebirthsOf(localPlayer:GetAttribute(SkillTree.RebirthsAttribute))
	if done == nil or localPlayer:GetAttribute(REBIRTH_OWNED_ATTRIBUTE) ~= true then
		return false
	end
	-- Cantin (06/12) : verrou de zone de la table 2 (absent : aucun verrou), comme ConfirmButton.
	if localPlayer:GetAttribute(REBIRTH_ZONE_ATTRIBUTE) == false then
		return false
	end
	local cash = localPlayer:GetAttribute(CASH_ATTRIBUTE)
	if type(cash) ~= "number" or cash ~= cash then
		return false
	end
	if rebirthsConfig == nil then
		local ok, result = pcall(function(): any
			local module = Config:FindFirstChild("Rebirths")
			return if module and module:IsA("ModuleScript") then require(module) :: any else false
		end)
		rebirthsConfig = if ok and result then result else false
	end
	if rebirthsConfig == false then
		return false
	end
	local tier = rebirthsConfig.Get(done + 1)
	return tier ~= nil and cash >= tier.Cash
end

local function levelOf(id: string): number
	local value = localPlayer:GetAttribute(SkillTree.AttributePrefix .. id)
	if type(value) ~= "number" or value ~= value then
		return 0
	end
	return math.max(0, math.floor(value))
end

local function skillTreePending(): boolean
	local cash = localPlayer:GetAttribute(CASH_ATTRIBUTE)
	if type(cash) ~= "number" or cash ~= cash then
		return false -- profil pas encore chargé
	end
	local rebirths = SkillTree.RebirthsOf(localPlayer:GetAttribute(SkillTree.RebirthsAttribute)) -- L-173 : nil = renaissance coupée
	for _, skill in SkillTree.List do
		local opens = skill.OpensWhen
		if (opens == nil or levelOf(opens.Id) >= opens.Level) and SkillTree.NeedsRebirth(skill, levelOf(skill.Id), rebirths) == nil then
			local level = levelOf(skill.Id)
			local price = skill.Prices[level + 1]
			if level < skill.MaxLevel and level + 1 <= skill.Coded and price ~= nil and cash >= price then
				-- a411 : une compétence dont la tuile est facultative (TileOptional : Tile_FittingRoom, pas encore livrée)
				-- n'allume la pastille que si sa tuile est dans UI_SkillTree (sinon rien à acheter dans l'arbre).
				local gui = if skill.TileOptional then localPlayer:FindFirstChildOfClass("PlayerGui") else nil
				local tree = if gui then gui:FindFirstChild("UI_SkillTree") else nil
				if not skill.TileOptional or (tree ~= nil and tree:FindFirstChild(skill.Tile, true) ~= nil) then
					return true
				end
				-- Cantin 09/12 : ou sous un ancien nom annoncé (OldTiles : Tile_OfflineTime1 du nœud fusionné OfflineTime).
				local oldTiles: { string } = skill.OldTiles or {}
				for _, oldTile in oldTiles do
					if tree ~= nil and tree:FindFirstChild(oldTile, true) ~= nil then
						return true
					end
				end
			end
		end
	end
	return false
end

------------------------------------------------------------------------------
-- Pastilles
------------------------------------------------------------------------------

local function bind(gui: ScreenGui)
	hud = gui
	badges = {}
	for _, name in { INDEX_ALERT, INVENTORY_ALERT, REBIRTH_ALERT, SKILL_TREE_ALERT } do
		badges[name] = AlertBadge.Find(gui, name)
	end
	dirty = true
end

local function refresh()
	dirty = false
	local now = Workspace:GetServerTimeNow()
	state = {
		Index = indexPending(),
		Inventory = inventoryPending(now),
		Rebirth = rebirthPending(), -- vague 72 : voir l'en-tête
		SkillTree = skillTreePending(),
	}
	local gui = hud
	if gui == nil or gui.Parent == nil then
		return
	end
	local function set(name: string, on: boolean)
		local list = badges[name]
		if list then
			AlertBadge.SetAll(list, on)
		end
	end
	set(INDEX_ALERT, state.Index)
	set(INVENTORY_ALERT, state.Inventory)
	set(REBIRTH_ALERT, state.Rebirth)
	set(SKILL_TREE_ALERT, state.SkillTree)
end

function RailAlertController.Refresh()
	refresh()
end

function RailAlertController.GetState(): AlertState
	return table.clone(state)
end

function RailAlertController.Start()
	localPlayer.AttributeChanged:Connect(function()
		dirty = true
	end)
	CollectionService:GetInstanceAddedSignal(FLOOR_ITEM_TAG):Connect(function()
		dirty = true
	end)
	CollectionService:GetInstanceRemovedSignal(FLOOR_ITEM_TAG):Connect(function()
		dirty = true
	end)
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if dirty or elapsed >= REFRESH then
			elapsed = 0
			refresh()
		end
	end)

	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if child.Name == HUD and child:IsA("ScreenGui") then
			bind(child :: ScreenGui)
		end
	end)
	local existing = playerGui:FindFirstChild(HUD)
	if existing and existing:IsA("ScreenGui") then
		bind(existing :: ScreenGui)
	end
	refresh()
end

return RailAlertController
