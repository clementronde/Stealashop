--!strict
-- L-755 point 4 (Cantin 11/12, V0 validée) : « caméra éloignée, le clic pour poser un objet ne marche pas, le rayon touche
-- sûrement le toit ou les murs ». Le rayon de visée de la pose (InventoryController.aim) ignore le toit et les murs de la
-- boutique : tout ce qui, dans la parcelle, n'est pas un sol valide (normale vers le haut ET à la hauteur d'un sol, bas ou
-- étage) est écarté et le rayon repart derrière. Rien ne change à l'écran. Le serveur reste seul juge du point
-- (UnboxService.findFloor : son propre rayon vers le bas, aucune valeur du client n'est crue).
-- Features.PlaceRayIgnoreShell (partout) ou PlaceRayIgnoreShellDev (jeu DEV) ; coupé : un seul rayon, comme avant.
local Features = require(script.Parent.Config.Features) :: any

local MAX_SKIPS = 12 -- V0 proposé (Cantin, 11/12) : écarts au plus par visée (toit, murs, plafonds)

local isDev = false
pcall(function()
	isDev = (require(script.Parent.Config.ProductIds) :: any).IsDev == true
end)

local PlaceRay = {}

function PlaceRay.On(): boolean
	return Features.PlaceRayIgnoreShell == true or (Features.PlaceRayIgnoreShellDev == true and isDev)
end

-- Rayon de la visée. `isFloor(point, normal)` dit si le point touché est un sol valide pour la pose ; sinon, et si la
-- pièce touchée est dans `plot`, elle est ajoutée aux exclusions et le rayon repart. Hors de la parcelle (ou interrupteur
-- coupé) : le premier résultat, comme avant. `params` est modifié (exclusions).
function PlaceRay.Cast(
	workspace: any,
	origin: Vector3,
	direction: Vector3,
	params: RaycastParams,
	plot: Instance?,
	isFloor: (Vector3, Vector3) -> boolean
): RaycastResult?
	local result = workspace:Raycast(origin, direction, params)
	if result == nil or plot == nil or not PlaceRay.On() then
		return result
	end
	local skipped = 0
	while result ~= nil and skipped < MAX_SKIPS do
		local hit = result.Instance
		if hit == nil or not hit:IsDescendantOf(plot) or isFloor(result.Position, result.Normal) then
			return result
		end
		local list = params.FilterDescendantsInstances
		table.insert(list, hit)
		params.FilterDescendantsInstances = list
		skipped += 1
		result = workspace:Raycast(origin, direction, params)
	end
	return result
end

return PlaceRay
