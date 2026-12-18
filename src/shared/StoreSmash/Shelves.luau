--!strict
-- Shelves (L-953, casse F27 ; Cantin 18/12 : « les trucs qu'il ne faut pas qui se cassent, c'est tout ce qui est colis dans le
-- magasin, et le truc sur lequel est posé le colis, la petite étagère […] sinon les autres personnes ne peuvent pas prendre de
-- colis » ; Features.SmashKeepShelves / SmashKeepShelvesDev). Raccord de Shared/StoreSmash/Contacts (module de Clément,
-- jamais retouché), le même au serveur (StoreSmashService) et au client (Controllers/StoreSmash/Contacts, lu par Navire) :
--   - pièces gardées : tout le dossier ShelfBoxes du magasin (colis du rayon avec leur prompt et leur étiquette, objets
--     posés sur un rayon ; StoreHeistService) et le présentoir de chaque ShelfSlot (Config/StoreSmash.Keep…) ;
--   - elles sortent de l'index (4e retour : Navire ne cache, ne découpe ni ne rejoue jamais une pièce hors de l'index, même à
--     l'effondrement) et des contacts (le serveur ne les compte pas, un impact qui ne touche qu'elles n'est pas envoyé) ;
--   - le reste de la casse est celui de Contacts, inchangé (façades, enseigne, décor, raccord Z4, effondrement).
-- Interrupteur coupé : les retours de Contacts tels quels (comme avant).
--
-- API
--   Shelves.Wrap(shop, ...) -> ...      ... = les retours de Contacts(shop) (quatre, ou six avec le raccord Z4)
--   Shelves.Kept(shop, parts) -> { [BasePart]: true }   pièces gardées parmi les clés de `parts` (bancs)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = (ReplicatedStorage :: any).Shared
local Config = require(Shared.Config.StoreSmash) :: any
local LiveFeatures = require(Shared.LiveFeatures) :: any

local SWITCH = "SmashKeepShelves"
local BOXES_FOLDER = "ShelfBoxes" -- StoreHeistService : colis du rayon et objets posés, enfant du modèle du magasin
local SLOT_PATTERN = "^ShelfSlot_%d%d$" -- Contract/Models : Attachment ShelfSlot_01 à _10

local Shelves = {}

local function inBoxes(boxes: Instance?, part: Instance): boolean
	return boxes ~= nil and part:IsDescendantOf(boxes)
end

function Shelves.Kept(shop: Instance, parts: { [any]: any }): { [any]: boolean }
	local slots: { Vector3 } = {}
	for _, d in shop:GetDescendants() do
		if d:IsA("Attachment") and string.match(d.Name, SLOT_PATTERN) ~= nil then
			table.insert(slots, d.WorldPosition)
		end
	end
	local boxes = shop:FindFirstChild(BOXES_FOLDER)
	local radius, below, above, biggest = Config.KeepRadius, Config.KeepBelow, Config.KeepAbove, Config.KeepMaxSize
	local kept: { [any]: boolean } = {}
	for key in parts do
		local p: any = key
		if typeof(p) ~= "Instance" or not (p :: any):IsA("BasePart") then
			continue
		end
		local part = p :: BasePart
		if inBoxes(boxes, part) then
			kept[part] = true
			continue
		end
		local size = part.Size
		if math.max(size.X, size.Y, size.Z) > biggest then
			continue
		end
		local pos = part.Position
		for _, at in slots do
			local dx, dy, dz = pos.X - at.X, pos.Y - at.Y, pos.Z - at.Z
			if dy >= -below and dy <= above and dx * dx + dz * dz <= radius * radius then
				kept[part] = true
				break
			end
		end
	end
	return kept
end

function Shelves.Wrap(shop: Instance, scan: any, ...: any): ...any
	local rest: any = table.pack(...)
	local indexed = rest[3]
	if LiveFeatures.On(SWITCH) ~= true or type(scan) ~= "function" or type(indexed) ~= "table" then
		return scan, ...
	end
	local kept = Shelves.Kept(shop, indexed)
	for p in kept do
		indexed[p] = nil
	end
	local boxes = shop:FindFirstChild(BOXES_FOLDER)
	local function filtered(cf: CFrame, size: Vector3, forceFull: boolean?): any
		local hit: any = (scan :: any)(cf, size, forceFull)
		if hit == nil then
			return nil
		end
		local hits: { any } = {}
		for _, p in hit.hits do
			if kept[p] == nil and not inBoxes(boxes, p) then
				table.insert(hits, p)
			end
		end
		if #hits == 0 and not hit.full then
			return nil
		end
		hit.hits = hits
		return hit
	end
	return filtered, table.unpack(rest, 1, rest.n)
end

return Shelves
