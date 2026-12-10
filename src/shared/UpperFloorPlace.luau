--!strict
-- UpperFloorPlace (Cantin, 10/12 au soir : « Lorsque l'on pose un item qui est lock à l'étage du haut, lorsqu'on le pose
-- par terre, ça le met à l'étage du bas, alors que ça devrait le mettre à l'étage du haut. ») : pose d'un objet sous
-- antivol sur le sol de l'étage de sa boutique. Features.PlaceOnUpperFloor (partout) ou PlaceOnUpperFloorDev (jeu DEV,
-- TEST, LAB : Config/ProductIds.IsDev), lu à chaque appel. Règles communes au serveur (UnboxService : findFloor, objets
-- posés à l'étage) et au client (InventoryController : aperçu de la pose). Coupé : Level rend nil, la pose cherche le sol
-- du bas seulement, comme avant.
--
-- L'étage : le Model Floor_2 (Config/ShopGrowth.Floor2.ModelName) enfant direct de la boutique, c'est-à-dire montré
-- (étage acheté ; ShopStageService le range hors du monde sinon). Son sol est à Rise studs au-dessus de celui du bas :
-- l'écart de hauteur entre sa première place (DisplaySlot_31, Floor2.FirstSlot) et DisplaySlot_01 de la boutique (les
-- présentoirs du haut sont ceux du bas montés d'un étage, tools/clement/grande_boutique_v1). Place absente, ou écart pas
-- plus grand que Unbox.FloorRayUp : pas d'étage (Level rend nil).
--
-- API (sans yield, ne lève jamais) :
--   UpperFloorPlace.On() -> boolean
--   UpperFloorPlace.Floor(plot) -> Instance?            Floor_2 montré dans la boutique, sinon nil
--   UpperFloorPlace.Rise(plot, floor) -> number?        hauteur (studs) du sol de l'étage au-dessus du sol du bas
--   UpperFloorPlace.Level(plot, bottom) -> Vector3?
--       Allumé et étage montré : le point du sol de l'étage à l'aplomb de `bottom` (bas de Bounds, le sol du bas) ;
--       sinon nil.
--   UpperFloorPlace.Aims(bottom, level, aimY, rootY?) -> boolean
--       La pose vise-t-elle l'étage ? Le point visé est plus près du sol de l'étage que de celui du bas, et le joueur
--       (HumanoidRootPart à la hauteur rootY) est à l'étage (rootY ≥ niveau de l'étage). Un joueur du bas qui clique le
--       plafond pose en bas, comme avant.
--   UpperFloorPlace.IsUpper(bottomY, y) -> boolean
--       Un objet posé à la hauteur `y` est-il au-dessus du rez-de-chaussée (plus de Unbox.FloorRayUp au-dessus du bas de
--       Bounds) ? Vrai seulement pour un objet posé à l'étage.
--   UpperFloorPlace.Slots(floor) -> { Attachment }      places DisplaySlot_xx posées dans Floor_2 (présentoirs de l'étage)

local Config = script.Parent.Config
local Features = require(Config.Features) :: any
local ShopGrowth = require(Config.ShopGrowth)
local Unbox = require(Config.Unbox)

local isDev = false
pcall(function()
	isDev = (require(Config.ProductIds) :: any).IsDev == true
end)

local FLOOR_NAME = ShopGrowth.Floor2.ModelName
local UPPER_SLOT = string.format("DisplaySlot_%02d", ShopGrowth.Floor2.FirstSlot)
local GROUND_SLOT = "DisplaySlot_01"
local SLOT_PATTERN = "^DisplaySlot_%d+$"

local UpperFloorPlace = {}

-- Caches par Floor_2 (clés faibles : un Floor_2 retiré s'en va seul). Les places ne bougent pas une fois l'étage posé.
local riseOf: { [Instance]: number } = setmetatable({}, { __mode = "k" }) :: any
local slotsOf: { [Instance]: { Attachment } } = setmetatable({}, { __mode = "k" }) :: any

function UpperFloorPlace.On(): boolean
	return Features.PlaceOnUpperFloor == true or (Features.PlaceOnUpperFloorDev == true and isDev)
end

function UpperFloorPlace.Floor(plot: Instance?): Instance?
	if plot == nil then
		return nil
	end
	local floor = plot:FindFirstChild(FLOOR_NAME)
	return if floor ~= nil and floor.Parent == plot then floor else nil
end

function UpperFloorPlace.Rise(plot: Instance, floor: Instance): number?
	local cached = riseOf[floor]
	if cached ~= nil then
		return cached
	end
	local ok, rise = pcall(function(): number?
		local upper = floor:FindFirstChild(UPPER_SLOT, true)
		local ground = plot:FindFirstChild(GROUND_SLOT, true)
		if upper == nil or ground == nil or not upper:IsA("Attachment") or not ground:IsA("Attachment") then
			return nil
		end
		if ground:IsDescendantOf(floor) then
			return nil
		end
		local dy = (upper :: Attachment).WorldPosition.Y - (ground :: Attachment).WorldPosition.Y
		return if dy == dy and dy > Unbox.FloorRayUp and dy < math.huge then dy else nil
	end)
	local value: number? = if ok then rise else nil
	if value ~= nil then
		riseOf[floor] = value -- illisible (places pas encore là côté client) : relu au prochain appel
	end
	return value
end

function UpperFloorPlace.Level(plot: Instance?, bottom: Vector3): Vector3?
	if not UpperFloorPlace.On() then
		return nil
	end
	local floor = UpperFloorPlace.Floor(plot)
	if floor == nil then
		return nil
	end
	local rise = UpperFloorPlace.Rise(plot :: Instance, floor)
	if rise == nil then
		return nil
	end
	return bottom + Vector3.new(0, rise, 0)
end

function UpperFloorPlace.Aims(bottom: Vector3, level: Vector3, aimY: number, rootY: number?): boolean
	if rootY == nil or rootY ~= rootY or rootY < level.Y then
		return false
	end
	return aimY - bottom.Y >= (level.Y - bottom.Y) / 2
end

function UpperFloorPlace.IsUpper(bottomY: number, y: number): boolean
	return y - bottomY > Unbox.FloorRayUp
end

function UpperFloorPlace.Slots(floor: Instance): { Attachment }
	local cached = slotsOf[floor]
	if cached then
		return cached
	end
	local out: { Attachment } = {}
	for _, inst in floor:GetDescendants() do
		if inst:IsA("Attachment") and string.match(inst.Name, SLOT_PATTERN) then
			table.insert(out, inst :: Attachment)
		end
	end
	if #out > 0 then
		slotsOf[floor] = out
	end
	return out
end

return UpperFloorPlace
