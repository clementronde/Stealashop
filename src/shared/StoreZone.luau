--!strict
-- StoreZone (Cantin 09/12, Features.StoreSpeedCap / StoreSpeedCapDev) : « le joueur est-il dans un magasin PNJ ? », pour
-- la limite de vitesse dans les magasins (StatsService) et la course du vigile de jour qui suit cette limite
-- (Guard/StoreSpeed). Même règle que les autres lecteurs des magasins : un Model taggé `NPCStore` (contrat 2.1) dans la
-- map jouée (règle de Contract/Find.inMap, recopiée ici comme dans Shared/SafeZone pour que ce module reste sans
-- dépendance : des bancs le chargent seul) ; son volume = sa pièce `Bounds` (contrat 10.4), cherchée parmi ses
-- descendants (les navires de la zone 2 la rangent plus bas que le modèle), gardée en cache tant qu'elle reste dans le
-- magasin. Serveur et client ; lecture seule.
--
-- API :
--   StoreZone.Contains(position) -> Model?        le magasin PNJ dont le volume Bounds contient `position`, ou nil
--   StoreZone.ContainsPlayer(player) -> boolean   son HumanoidRootPart (personnage vivant) est dans un magasin PNJ
--   StoreZone.InsideBox(cframe, size, position) -> boolean   calcul pur (bancs)

local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local TAG = "NPCStore" -- contrat 2.1 (Contract/Tags)
local BOUNDS = "Bounds" -- contrat 10.4 (Contract/Models)
local WORK_PREFIX = "_" -- dossiers de travail (inMap)

local boundsCache: { [Instance]: BasePart } = setmetatable({}, { __mode = "k" }) :: any

local StoreZone = {}

-- Dans la map jouée : dans le Workspace, aucun ancêtre (sous le Workspace) dont le nom commence par « _ ».
local function inMap(instance: Instance): boolean
	if not instance:IsDescendantOf(Workspace) then
		return false
	end
	local node: Instance? = instance
	while node ~= nil and node ~= Workspace do
		if string.sub(node.Name, 1, #WORK_PREFIX) == WORK_PREFIX then
			return false
		end
		node = node.Parent
	end
	return true
end

function StoreZone.InsideBox(cframe: CFrame, size: Vector3, position: Vector3): boolean
	local p = cframe:PointToObjectSpace(position)
	return math.abs(p.X) <= size.X / 2 and math.abs(p.Y) <= size.Y / 2 and math.abs(p.Z) <= size.Z / 2
end

-- La pièce Bounds du magasin (cache vérifié : toujours dans ce magasin), ou nil.
local function boundsOf(store: Instance): BasePart?
	local known: BasePart? = boundsCache[store]
	if known ~= nil and known:IsDescendantOf(store) then
		return known
	end
	local found = store:FindFirstChild(BOUNDS, true)
	if found ~= nil and found:IsA("BasePart") then
		boundsCache[store] = found
		return found
	end
	return nil
end

function StoreZone.Contains(position: Vector3): Model?
	for _, store in CollectionService:GetTagged(TAG) do
		if store:IsA("Model") and inMap(store) then
			local box = boundsOf(store)
			if box ~= nil and StoreZone.InsideBox(box.CFrame, box.Size, position) then
				return store :: Model
			end
		end
	end
	return nil
end

function StoreZone.ContainsPlayer(player: Player): boolean
	local character = player.Character
	if character == nil then
		return false
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid ~= nil and humanoid.Health <= 0 then
		return false
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		return false
	end
	return StoreZone.Contains((root :: BasePart).Position) ~= nil
end

return StoreZone
