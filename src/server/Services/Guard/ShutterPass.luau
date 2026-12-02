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
-- Groupes indisponibles : rien ne change (un avertissement).
--
-- API :
--   ShutterPass.Start()                 au démarrage de GuardService : premier passage, puis toutes les CHECK s
--   ShutterPass.Sync() -> boolean       un passage tout de suite ; renvoie l'état de l'interrupteur
--   ShutterPass.GetState() -> { On: boolean, Parts: number, Stores: number, Group: string }   pour les bancs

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

local ShutterPass = {}

local ready: boolean? = nil
local applied: { [BasePart]: boolean } = {}
local doneStores: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local started = false
local lastOn = false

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

local function take(part: BasePart)
	if applied[part] == nil and part.CollisionGroup == DEFAULT_GROUP then
		part.CollisionGroup = GROUP
		applied[part] = true
	end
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

local function revert()
	for part in applied do
		if part.Parent ~= nil and part.CollisionGroup == GROUP then
			part.CollisionGroup = DEFAULT_GROUP
		end
	end
	table.clear(applied)
	table.clear(doneStores)
end

function ShutterPass.Sync(): boolean
	local on = Switch.On(SWITCH) == true
	if on and setup() then
		for part in applied do
			if part.Parent == nil then
				applied[part] = nil
			end
		end
		for _, store in CollectionService:GetTagged(STORE_TAG) do
			if store:IsA("Model") and not doneStores[store] and Find.inMap(store) then
				apply(store)
			end
		end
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

function ShutterPass.GetState(): { On: boolean, Parts: number, Stores: number, Group: string }
	local parts = 0
	for _ in applied do
		parts += 1
	end
	local stores = 0
	for _ in doneStores do
		stores += 1
	end
	return { On = lastOn, Parts = parts, Stores = stores, Group = GROUP }
end

return ShutterPass
