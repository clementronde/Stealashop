--!strict
-- Guard/ShutterPass (serveur, a599, 02/12 ; Cantin : « les vigiles doivent passer à travers le rideau de leur magasin,
-- ils restent parfois bloqués ») : module d'aide de GuardService (sous-dossier : le Loader ne le démarre pas).
-- Interrupteur Features.GuardThroughShutter (PROD) / GuardThroughShutterDev (DEV et TEST), lu toutes les CHECK s
-- (Config/LiveFeatures : rallumable sans republier).
--
-- Allumé : les pièces du rideau `Shutter` et de la porte `Door` (contrat 10.4) de chaque magasin PNJ de la map (tag
-- NPCStore, Find.inMap) encore dans le groupe « Default » passent dans le groupe GROUP. Ce groupe touche tout comme
-- « Default » (copié au premier besoin), sauf le groupe « Guards » de GuardService : les vigiles de jour, de nuit, les
-- policiers et les conducteurs (tous dans « Guards ») les traversent, rideau baissé, en chute ou levé ; les joueurs et
-- le reste restent bloqués comme avant. La solidité (CanCollide) reste à StoreHeistService (chute, pose, remontée) ;
-- le rideau local du voleur (StoreLockController) n'existe que chez lui et ne touche pas les vigiles du serveur.
-- Les rayons de la vue et du chemin des vigiles ne changent pas (un rideau baissé cache toujours, PathfindingService le
-- contourne toujours) : seule la collision change.
-- Éteint (ou coupé en jeu) : chaque pièce passée ici et encore dans GROUP revient à « Default », exactement comme avant.
-- Cantin 10/12 (Features.GuardReturnThroughShutter / …Dev ; bug 3 de docs/claude/notes/2026-12-10_poursuite-bugs.md : « pas de
-- chemin jusqu'à la réserve (passage fermé), il s'arrête devant la porte », puis « s'efface (retour trop long) ») : le
-- rideau baissé est solide (CanCollide, StoreHeistService) et PathfindingService le voit comme un mur ; la vitrine ne se
-- reconstruit qu'après le retour des vigiles (StoreReadyToReopen) : pour le calcul du chemin du retour, le magasin est
-- fermé, alors que le corps du vigile passe. Allumé avec GuardThroughShutter : chaque pièce passée dans GROUP reçoit un
-- PathfindingModifier MODIFIER (PassThrough = true) : le chemin passe par le rideau et la porte. Seuls les vigiles
-- calculent des chemins côté serveur (GuardService) ; les joueurs butent toujours (collisions inchangées). Coupé : les
-- modificateurs posés ici sont retirés.
-- Cantin et Clément 14/12 (Features.NpcWindowRegen / …Dev, avec GuardThroughShutter) : la vitrine `Window` de chaque magasin
-- PNJ (ses pièces encore dans « Default ») passe aussi dans GROUP, avec son PathfindingModifier (GuardReturnThroughShutter) :
-- les vigiles traversent la vitrine refaite (entrée et sortie), les joueurs butent dessus comme avant (la sortie de ceux qui
-- sont dedans se fait sur leur client, NpcGlassController). Coupé : ces pièces seules reviennent à « Default ».
-- Groupes indisponibles : rien ne change (un avertissement).
--
-- API :
--   ShutterPass.Start()                 au démarrage de GuardService : premier passage, puis toutes les CHECK s
--   ShutterPass.Sync() -> boolean       un passage tout de suite ; renvoie l'état de l'interrupteur
--   ShutterPass.GetState() -> { On: boolean, Parts: number, Stores: number, Group: string, Paths: number, Windows: number }
--       pour les bancs (Windows : pièces de vitrine passées, NpcWindowRegen)

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = (ReplicatedStorage :: any).Shared
local Find = require(Shared.Contract.Find) :: any
local Switch = require(script.Parent.Switch) :: any

local SWITCH = "GuardThroughShutter"
local GROUP = "GuardShutter"
local GUARD_GROUP = "Guards" -- même nom que GUARD_GROUP de GuardService
local DEFAULT_GROUP = "Default"
local STORE_TAG = "NPCStore" -- contrat 2.1
local NAMES = { "Shutter", "Door" } -- contrat 10.4 (Contract/Models)
local CHECK = 2 -- V0 proposé, absent du doc : interrupteur et nouveaux magasins revus à ce rythme (s)
local PATH_SWITCH = "GuardReturnThroughShutter" -- Cantin 10/12 (bug 3)
local MODIFIER = "GuardShutterPath" -- PathfindingModifier posé par ce module (nom)
local WINDOW_SWITCH = "NpcWindowRegen" -- 14/12 : vitrines des magasins PNJ traversées aussi
local WINDOW_NAME = "Window" -- contrat 10.4 (Contract/Models)

local ShutterPass = {}

local ready: boolean? = nil
local applied: { [BasePart]: boolean } = {}
local modifiers: { [BasePart]: any } = {} -- Cantin 10/12 : PathfindingModifier posé sur chaque pièce
local doneStores: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local started = false
local lastOn = false
local windowParts: { [BasePart]: boolean } = {} -- 14/12 : pièces de vitrine passées dans GROUP (sous-ensemble d'applied)
local doneWindows: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function setup(): boolean
	if ready == nil then
		local ok, err = pcall(function()
			local physics = game:GetService("PhysicsService")
			for _, name in { GROUP, GUARD_GROUP } do
				if not physics:IsCollisionGroupRegistered(name) then
					physics:RegisterCollisionGroup(name)
				end
			end
			-- Comme « Default » avec tous les groupes déjà là ; ceux enregistrés plus tard touchent tout par défaut.
			for _, info in physics:GetRegisteredCollisionGroups() do
				local other = (info :: any).name
				if type(other) == "string" and other ~= GROUP then
					physics:CollisionGroupSetCollidable(GROUP, other, physics:CollisionGroupsAreCollidable(DEFAULT_GROUP, other))
				end
			end
			physics:CollisionGroupSetCollidable(GROUP, GROUP, physics:CollisionGroupsAreCollidable(DEFAULT_GROUP, DEFAULT_GROUP))
			physics:CollisionGroupSetCollidable(GROUP, GUARD_GROUP, false)
		end)
		ready = ok
		if not ok then
			warn(`[Guard/ShutterPass] groupe de collision {GROUP} indisponible ({err}) : les vigiles butent sur les rideaux comme avant`)
		end
	end
	return ready == true
end

local function take(part: BasePart): boolean
	if applied[part] == nil and part.CollisionGroup == DEFAULT_GROUP then
		part.CollisionGroup = GROUP
		applied[part] = true
		return true
	end
	return false
end

-- 14/12 (NpcWindowRegen) : la vitrine du magasin.
local function applyWindow(store: Instance)
	local found = Find.path(store, WINDOW_NAME)
	if found ~= nil then
		local parts: { BasePart } = {}
		if found:IsA("BasePart") then
			table.insert(parts, found :: BasePart)
		end
		for _, descendant in found:GetDescendants() do
			if descendant:IsA("BasePart") then
				table.insert(parts, descendant :: BasePart)
			end
		end
		for _, part in parts do
			if take(part) then
				windowParts[part] = true
			end
		end
	end
	doneWindows[store] = true
end

-- 14/12 (NpcWindowRegen coupé) : les seules pièces de vitrine reviennent à « Default » (leur chemin part avec syncPaths).
local function revertWindows()
	for part in windowParts do
		if part.Parent ~= nil and part.CollisionGroup == GROUP then
			part.CollisionGroup = DEFAULT_GROUP
		end
		applied[part] = nil
	end
	table.clear(windowParts)
	table.clear(doneWindows)
end

local function apply(store: Instance)
	for _, name in NAMES do
		local found = Find.path(store, name)
		if found == nil then
			continue
		end
		if found:IsA("BasePart") then
			take(found :: BasePart)
		end
		for _, descendant in found:GetDescendants() do
			if descendant:IsA("BasePart") then
				take(descendant :: BasePart)
			end
		end
	end
	doneStores[store] = true
end

-- Cantin 10/12 (GuardReturnThroughShutter) : chemin permis à travers chaque pièce passée (on), ou retiré (off).
local function syncPaths(on: boolean)
	for part, modifier in modifiers do
		if not on or applied[part] == nil or part.Parent == nil or modifier.Parent ~= part then
			if modifier.Parent ~= nil then
				modifier:Destroy()
			end
			modifiers[part] = nil
		end
	end
	if not on then
		return
	end
	for part in applied do
		if modifiers[part] == nil and part.Parent ~= nil then
			local ok, made = pcall(function(): Instance
				local modifier: any = Instance.new("PathfindingModifier")
				modifier.Name = MODIFIER
				modifier.PassThrough = true
				modifier.Parent = part
				return modifier
			end)
			if ok then
				modifiers[part] = made
			end
		end
	end
end

local function revert()
	syncPaths(false)
	for part in applied do
		if part.Parent ~= nil and part.CollisionGroup == GROUP then
			part.CollisionGroup = DEFAULT_GROUP
		end
	end
	table.clear(applied)
	table.clear(doneStores)
	table.clear(windowParts)
	table.clear(doneWindows)
end

function ShutterPass.Sync(): boolean
	local on = Switch.On(SWITCH) == true
	if on and setup() then
		for part in applied do
			if part.Parent == nil then
				applied[part] = nil
				windowParts[part] = nil
			end
		end
		for _, store in CollectionService:GetTagged(STORE_TAG) do
			if store:IsA("Model") and not doneStores[store] and Find.inMap(store) then
				apply(store)
			end
		end
		if Switch.On(WINDOW_SWITCH) == true then
			for _, store in CollectionService:GetTagged(STORE_TAG) do
				if store:IsA("Model") and not doneWindows[store] and Find.inMap(store) then
					applyWindow(store)
				end
			end
		elseif next(windowParts) ~= nil or next(doneWindows) ~= nil then
			revertWindows()
		end
		syncPaths(Switch.On(PATH_SWITCH) == true)
	elseif not on and (lastOn or next(applied) ~= nil) then
		revert()
	end
	lastOn = on
	return on
end

function ShutterPass.Start()
	if started then
		return
	end
	started = true
	task.spawn(function()
		while true do
			local ok, err = pcall(ShutterPass.Sync)
			if not ok then
				warn(`[Guard/ShutterPass] {err}`)
			end
			task.wait(CHECK)
		end
	end)
end

function ShutterPass.GetState(): { On: boolean, Parts: number, Stores: number, Group: string, Paths: number, Windows: number }
	local parts = 0
	for _ in applied do
		parts += 1
	end
	local stores = 0
	for _ in doneStores do
		stores += 1
	end
	local paths = 0
	for _ in modifiers do
		paths += 1
	end
	local windows = 0
	for _ in windowParts do
		windows += 1
	end
	return { On = lastOn, Parts = parts, Stores = stores, Group = GROUP, Paths = paths, Windows = windows }
end

return ShutterPass
