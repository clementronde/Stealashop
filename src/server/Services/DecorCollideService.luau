--!strict
-- DecorCollideService (Cantin, 14/12 : « tout ce qui est stand de fruits, stand de t-shirts, stand fresh veg, les bancs,
-- tout ça, même les poteaux, il faut que tu retires qu'il y ait une collision parce que ça nous dérange de notre
-- poursuite ») : le joueur, le vigile qui le poursuit et les PNJ traversent le petit décor cosmétique de la map au lieu
-- de s'y arrêter net.
--
-- Interrupteur : Features.DecorNoCollide (PROD) / DecorNoCollideDev (DEV, TEST, LAB), lu une fois au Start
-- (LiveFeatures.On) : un changement est pris au prochain serveur. Coupé : rien, ni parcours de la map ni connexion.
-- Allumé : chaque BasePart de Workspace/Map retenue par la règle de Config/DecorCollide (nom de la pièce ou d'un
-- ancêtre dans Names, rien de protégé sur le chemin : Keep, tags du contrat) passe à CanCollide = false ; CanQuery et
-- CanTouch ne changent pas. Puis chaque pièce ajoutée ensuite sous la map (modèle posé ou recopié en route) suit la même
-- règle (DescendantAdded). La map n'est jamais modifiée dans Studio : tout se fait à l'exécution, sur le serveur.
-- Streaming : côté serveur, toutes les pièces sont là ; un client reçoit chaque pièce avec la valeur du serveur.
--
-- Conséquences voulues (le décor coupé ne compte plus comme un obstacle) : les rayons « RespectCanCollide » des vigiles
-- (vue, passage du corps Guard/Nav, poteau à contourner Guard/Sidestep, prise CatchReach) et PathfindingService
-- l'ignorent, comme le corps du vigile qui le traverse ; un voleur ne se cache plus derrière.
--
-- API (bancs) : DecorCollideService.IsDecor(part, map) -> boolean ; DecorCollideService.Apply(map) -> nombre de pièces
-- coupées ; DecorCollideService.Watch(map) -> RBXScriptConnection.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local Cfg = require(Shared.Config.DecorCollide) :: any
local Tags = require(Shared.Contract.Tags) :: any
local LiveFeatures = require(Shared.LiveFeatures) :: any

local SWITCH = "DecorNoCollide"
local MAP_NAME = "Map"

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

local function cut(part: Instance, map: Instance, memo: { [Instance]: string }?): boolean
	if part:IsA("BasePart") and (part :: BasePart).CanCollide and state(part, map, memo) == "decor" then
		(part :: BasePart).CanCollide = false
		return true
	end
	return false
end

function DecorCollideService.Apply(map: Instance): number
	local memo: { [Instance]: string } = {}
	local count, seen = 0, 0
	local batch = math.max(1, tonumber(Cfg.BatchSize) or 2000)
	for _, descendant in map:GetDescendants() do
		if descendant:IsA("BasePart") then
			seen += 1
			if cut(descendant, map, memo) then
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
		cut(descendant, map, nil)
	end)
end

local function run(map: Instance)
	DecorCollideService.Watch(map)
	local count = DecorCollideService.Apply(map)
	print(`[DecorCollideService] {count} pièce(s) de décor sans collision (Config/DecorCollide)`)
end

function DecorCollideService.Start()
	if not LiveFeatures.On(SWITCH) then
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
