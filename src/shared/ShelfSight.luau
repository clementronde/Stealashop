--!strict
-- ShelfSight (Cantin 05/12 : « on peut prendre un colis à travers une étagère » ; Features.ShelfSight / ShelfSightDev,
-- lu à chaque appel par Shared/LiveFeatures). Même règle au serveur (StoreHeistService.reachRefusal : ouverture d'un
-- colis et prise de l'objet sorti refusées) et au client (HeistController : l'invite se cache dans le même cas).
--
-- Règle : le joueur voit le point visé (l'Attachment ShelfSlot_xx du colis) si au moins une des deux lignes, depuis son
-- HumanoidRootPart ou depuis sa tête, n'est coupée par aucun décor solide. Ne coupent pas : les pièces non solides
-- (CanCollide ou CanQuery false), les personnages (joueurs, vigiles, tout modèle avec un Humanoid), le volume Bounds
-- et le dossier ShelfBoxes du magasin (les colis), les objets portés ou sortis (tags CarriedItem, ShelfItem), les
-- objets lâchés (Workspace/CarryDrops), et tout contact à Margin studs ou moins du point visé (un colis à moitié dans
-- son rayon reste prenable de face). Valeurs V0 proposées, absentes du doc.
--
-- API (serveur et client) :
--   ShelfSight.On() -> boolean                                   interrupteur en vigueur
--   ShelfSight.Origins(character) -> { Vector3 }                  HumanoidRootPart et tête (absents : rien)
--   ShelfSight.Clear(origins, target, store?) -> boolean          une ligne libre au moins (aucune origine : vrai)

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local ShelfSight = {}

ShelfSight.Switch = "ShelfSight"
ShelfSight.Margin = 1.5 -- V0 : studs autour du point visé où un contact ne compte pas (bord du rayon)
ShelfSight.MaxSteps = 6 -- V0 : personnages traversés au plus sur une ligne avant de conclure « coupée »

local IGNORED_TAGS = { "CarriedItem", "ShelfItem" }
local IGNORED_FOLDERS = { "ActiveGuards", "CarryDrops" }

function ShelfSight.On(): boolean
	local module = script.Parent:FindFirstChild("LiveFeatures")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, value = pcall(function(): any
		return (require(module) :: any).On(ShelfSight.Switch)
	end)
	return ok and value == true
end

function ShelfSight.Origins(character: Model?): { Vector3 }
	local origins: { Vector3 } = {}
	if character == nil then
		return origins
	end
	for _, name in { "HumanoidRootPart", "Head" } do
		local part = character:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			table.insert(origins, (part :: BasePart).Position)
		end
	end
	return origins
end

local function baseIgnore(store: Instance?): { Instance }
	local list: { Instance } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character then
			table.insert(list, character)
		end
	end
	for _, name in IGNORED_FOLDERS do
		local folder = Workspace:FindFirstChild(name)
		if folder then
			table.insert(list, folder)
		end
	end
	for _, tag in IGNORED_TAGS do
		for _, instance in CollectionService:GetTagged(tag) do
			table.insert(list, instance)
		end
	end
	if store then
		for _, name in { "Bounds", "ShelfBoxes" } do
			local found = store:FindFirstChild(name, true)
			if found then
				table.insert(list, found)
			end
		end
	end
	return list
end

-- Modèle avec un Humanoid au-dessus de `part` (personnage, vigile), ou nil.
local function characterOf(part: Instance): Instance?
	local node = part.Parent
	while node ~= nil and node ~= Workspace do
		if node:IsA("Model") and node:FindFirstChildOfClass("Humanoid") then
			return node
		end
		node = node.Parent
	end
	return nil
end

local function lineClear(origin: Vector3, target: Vector3, ignore: { Instance }): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true
	local list = table.clone(ignore)
	for _ = 1, ShelfSight.MaxSteps do
		local direction = target - origin
		if direction.Magnitude <= ShelfSight.Margin then
			return true
		end
		params.FilterDescendantsInstances = list
		local hit = Workspace:Raycast(origin, direction, params)
		if hit == nil or (hit.Position - target).Magnitude <= ShelfSight.Margin then
			return true
		end
		local body = characterOf(hit.Instance)
		if body == nil then
			return false -- décor solide entre lui et le colis
		end
		table.insert(list, body)
	end
	return false
end

function ShelfSight.Clear(origins: { Vector3 }, target: Vector3, store: Instance?): boolean
	if #origins == 0 then
		return true
	end
	local ignore = baseIgnore(store)
	for _, origin in origins do
		if lineClear(origin, target, ignore) then
			return true
		end
	end
	return false
end

return ShelfSight
