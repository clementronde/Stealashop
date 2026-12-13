--!strict
-- DecorCollideService (Cantin, 14/12 : « tout ce qui est stand de fruits, stand de t-shirts, stand fresh veg, les bancs,
-- tout ça, même les poteaux, il faut que tu retires qu'il y ait une collision parce que ça nous dérange de notre
-- poursuite ») : les joueurs et le vigile qui les poursuit traversent le petit décor cosmétique de la map au lieu de
-- s'y arrêter net ; le décor cache toujours le voleur au vigile (chef code, 14/12 : la vue reste comme avant).
--
-- Interrupteur : Features.DecorNoCollide (PROD) / DecorNoCollideDev (DEV, TEST, LAB), lu une fois au Start
-- (LiveFeatures.On) : un changement est pris au prochain serveur. Coupé : rien, ni groupe, ni parcours, ni connexion.
-- Allumé : le groupe de collision Config/DecorCollide.Group est créé, non collidable avec PassGroups (« Players »,
-- « NightPass », « Guards ») ; chaque BasePart de Workspace/Map retenue par la règle (nom de la pièce ou d'un ancêtre
-- dans Names, rien de protégé sur le chemin : Keep, tags du contrat), solide et encore dans « Default », passe dans ce
-- groupe. CanCollide, CanQuery et CanTouch ne changent pas ; une pièce déjà dans un autre groupe n'est jamais prise.
-- Puis chaque pièce ajoutée ensuite sous la map suit la même règle (DescendantAdded). La map n'est jamais modifiée dans
-- Studio : tout se fait à l'exécution, sur le serveur (groupes et CollisionGroup se répliquent ; streaming : côté
-- serveur toutes les pièces sont là, un client reçoit chaque pièce avec son groupe).
--
-- Ce qui ne change pas (le décor reste solide pour « Default » et les autres groupes) : vue des vigiles et rayons de
-- GuardService (rayParams du groupe « Default », RespectCanCollide : vue, sol, prise CatchReach, Guard/Sidestep qui
-- contourne un poteau), PathfindingService (ne connaît pas les groupes : les chemins calculés contournent toujours le
-- décor), témoins et passants (groupe « Witnesses »), bot, verre lancé, objets. Seul Guard/Nav (rayons du corps, du
-- groupe du vigile) voit le décor comme passable, comme son corps qui le traverse.
-- Suppose PlayerCollisionService actif (Features.PlayerCollision = false) : un personnage resté en « Default » heurte
-- encore le décor.
--
-- API (bancs) : DecorCollideService.IsDecor(part, map) -> boolean ; DecorCollideService.Apply(map) -> nombre de pièces
-- prises ; DecorCollideService.Watch(map) -> RBXScriptConnection.

local CollectionService = game:GetService("CollectionService")
local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local Cfg = require(Shared.Config.DecorCollide) :: any
local Tags = require(Shared.Contract.Tags) :: any
local LiveFeatures = require(Shared.LiveFeatures) :: any

local SWITCH = "DecorNoCollide"
local MAP_NAME = "Map"
local DEFAULT_GROUP = "Default"

local DecorCollideService = {}

-- Tags qui protègent une pièce et tout ce qu'elle contient : ceux du contrat, sauf les tags visuels du décor.
local protectedTags: { [string]: boolean } = {}
for _, spec in Tags.List do
	protectedTags[spec.Tag] = true
end
for _, tag in Tags.CodeTags do
	protectedTags[tag] = true
end
for _, tag in Cfg.DecorTags do
	protectedTags[tag] = nil
end

local function matches(list: { string }, name: string): boolean
	for _, pattern in list do
		if string.match(name, pattern) then
			return true
		end
	end
	return false
end

local function isProtected(node: Instance): boolean
	if matches(Cfg.Keep, node.Name) then
		return true
	end
	for _, tag in CollectionService:GetTags(node) do
		if protectedTags[tag] then
			return true
		end
	end
	return false
end

-- État d'un nœud sous la map : "keep" (protégé, lui ou un ancêtre), "decor" (décor, lui ou un ancêtre), "none".
-- `memo` évite de remonter les mêmes ancêtres pour chaque pièce au démarrage.
local function state(node: Instance, map: Instance, memo: { [Instance]: string }?): string
	if node == map then
		return "none"
	end
	local known = memo and memo[node]
	if known then
		return known
	end
	local parent = node.Parent
	local result: string
	if parent == nil then
		result = "keep" -- hors de la map
	else
		local above = state(parent, map, memo)
		if above == "keep" or isProtected(node) then
			result = "keep"
		elseif above == "decor" or matches(Cfg.Names, node.Name) then
			result = "decor"
		else
			result = "none"
		end
	end
	if memo then
		memo[node] = result
	end
	return result
end

local function isUnder(node: Instance, map: Instance): boolean
	return node == map or node:IsDescendantOf(map)
end

function DecorCollideService.IsDecor(part: Instance, map: Instance): boolean
	return part:IsA("BasePart") and isUnder(part, map) and part ~= map and state(part, map, nil) == "decor"
end

local function take(part: Instance, map: Instance, memo: { [Instance]: string }?): boolean
	if
		part:IsA("BasePart")
		and (part :: BasePart).CanCollide
		and (part :: BasePart).CollisionGroup == DEFAULT_GROUP
		and state(part, map, memo) == "decor"
	then
		(part :: BasePart).CollisionGroup = Cfg.Group
		return true
	end
	return false
end

-- Le groupe du décor, non collidable avec les personnages ; false s'il est indisponible (alors rien n'est pris).
local function setupGroup(): boolean
	local ok, err = pcall(function()
		for _, name in { Cfg.Group, table.unpack(Cfg.PassGroups) } do
			if not PhysicsService:IsCollisionGroupRegistered(name) then
				PhysicsService:RegisterCollisionGroup(name)
			end
		end
		for _, name in Cfg.PassGroups do
			PhysicsService:CollisionGroupSetCollidable(Cfg.Group, name, false)
		end
	end)
	if not ok then
		warn(`[DecorCollideService] groupe de collision {Cfg.Group} indisponible ({err}) : le décor reste solide`)
	end
	return ok
end

function DecorCollideService.Apply(map: Instance): number
	local memo: { [Instance]: string } = {}
	local count, seen = 0, 0
	local batch = math.max(1, tonumber(Cfg.BatchSize) or 2000)
	for _, descendant in map:GetDescendants() do
		if descendant:IsA("BasePart") then
			seen += 1
			if take(descendant, map, memo) then
				count += 1
			end
			if seen % batch == 0 then
				task.wait()
			end
		end
	end
	return count
end

function DecorCollideService.Watch(map: Instance): RBXScriptConnection
	return map.DescendantAdded:Connect(function(descendant: Instance)
		take(descendant, map, nil)
	end)
end

local function run(map: Instance)
	DecorCollideService.Watch(map)
	local count = DecorCollideService.Apply(map)
	print(`[DecorCollideService] {count} pièce(s) de décor traversées par les joueurs et les vigiles (groupe {Cfg.Group})`)
end

function DecorCollideService.Start()
	if not LiveFeatures.On(SWITCH) or not setupGroup() then
		return
	end
	local map = Workspace:FindFirstChild(MAP_NAME)
	if map then
		run(map)
		return
	end
	local connection: RBXScriptConnection
	connection = Workspace.ChildAdded:Connect(function(child: Instance)
		if child.Name == MAP_NAME then
			connection:Disconnect()
			run(child)
		end
	end)
end

return DecorCollideService
