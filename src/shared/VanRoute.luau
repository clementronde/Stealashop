--!strict
-- VanRoute (Cantin 14/12, Play DEV sur la map courte : « l'armored van ne va pas jusqu'au bout de la zone 6, il s'arrête au
-- bout de la zone 5 ») : bouts du trajet du fourgon blindé. Le trajet d'ArmoredVanService relie les arches ZoneGate de la
-- zone 1 à la zone 6 ; or chaque arche est le DÉBUT de sa zone : il s'arrêtait à l'entrée de la zone 6. Calcul pur (sur le
-- plan horizontal ; Y de l'arche voisine) :
--   - départ : avancé de `rear` studs sur le premier segment (l'arrière du fourgon sur la première arche, pas dans la
--     bouche du hub) ; segment trop court : inchangé ;
--   - arrivée : un point ajouté dans le prolongement du dernier segment, jusqu'au mur de fin le plus proche devant la
--     dernière arche (`walls` : positions des NextZoneWall), moins `front` (l'avant du fourgon) et `margin` ; aucun mur
--     devant, ou trop près : rien d'ajouté (le trajet d'avant).
-- Interrupteur Features.VanRouteEnd / VanRouteEndDev (lu par ArmoredVanService au départ de chaque fourgon) ; coupé : le
-- trajet d'avant, d'arche à arche.
--
-- API :
--   VanRoute.Switch                                              nom de l'interrupteur
--   VanRoute.Ends(points, walls, rear, front, margin) -> ({ Vector3 }, boolean)   trajet neuf, vrai si l'arrivée a été ajoutée

local VanRoute = {}

VanRoute.Switch = "VanRouteEnd"

-- Direction horizontale (unitaire) de a vers b, et sa longueur ; nil si les deux se confondent.
local function flat(a: Vector3, b: Vector3): (number?, number?, number)
	local dx, dz = b.X - a.X, b.Z - a.Z
	local length = math.sqrt(dx * dx + dz * dz)
	if length < 1e-3 then
		return nil, nil, 0
	end
	return dx / length, dz / length, length
end

function VanRoute.Ends(points: { Vector3 }, walls: { Vector3 }, rear: number, front: number, margin: number): ({ Vector3 }, boolean)
	local route = table.clone(points)
	local count = #route
	if count < 2 then
		return route, false
	end
	local first, second = route[1], route[2]
	local sx, sz, startLength = flat(first, second)
	if sx and sz and rear > 0 and rear < startLength then
		route[1] = Vector3.new(first.X + sx * rear, first.Y, first.Z + sz * rear)
	end
	local last = route[count]
	local ex, ez = flat(route[count - 1], last)
	if ex == nil or ez == nil then
		return route, false
	end
	local nearest = math.huge
	for _, wall in walls do
		local along = (wall.X - last.X) * ex + (wall.Z - last.Z) * ez
		if along > 0 and along < nearest then
			nearest = along
		end
	end
	local reach = nearest - math.max(front, 0) - math.max(margin, 0)
	if nearest == math.huge or reach <= 1 then
		return route, false
	end
	table.insert(route, Vector3.new(last.X + ex * reach, last.Y, last.Z + ez * reach))
	return route, true
end

return VanRoute
