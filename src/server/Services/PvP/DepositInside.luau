--!strict
-- PvP/DepositInside (Cantin 11/12, jeu public : « quand quelqu'un vole mon objet et va derrière sa boutique, ça le met
-- directement dans sa boutique, alors qu'il n'est pas rentré »). Module d'aide, dans un sous-dossier de Services : le
-- Loader ne le charge pas comme un service. Lu par PvPService à chaque contrôle du dépôt (10 fois par seconde).
--
-- Le dépôt d'un objet volé se décidait sur l'emprise au sol de la `DepositZone` (63,4 × 79 studs, z −39,5 à +39,5 dans
-- le repère de la boutique) et le volume `Bounds` (64 × 36,3 × 80, z −40 à +40) : le gabarit entier, alors que la
-- boutique bâtie s'arrête à son mur du fond (niveau 1 : z +8, ShopGrowth.MinBack ; plus grande : attribut StageDepth).
-- La bande de 31,5 studs de place publique derrière le mur du fond déposait l'objet (relevé de la place DEV, 11/12).
--
-- Interrupteur allumé (Features.DepositInsideOnly partout, DepositInsideOnlyDev dans le jeu DEV ; Config/LiveFeatures.Hot) :
-- il faut en plus être devant le mur du fond posé, le même que Shared/ShopInside (ShopInside.BackWall, lu même quand
-- Features.ShopInsideBackWall est coupé). L'étage (Floor_2, sol à y 23,7) reste dans `Bounds` et devant ce mur : le dépôt
-- à l'étage reste permis, comme avant. Coupé : la règle d'avant, intacte.
--
--   DepositInside.On(features, isDev) -> boolean
--   DepositInside.BeforeBack(plot, point, back) -> boolean
--       `point` pas plus loin que `back` (z du mur du fond, repère du pivot de la boutique, avant vers −Z) ; `back` nil
--       (boutique entière, sans mur coupé) ou `plot` pas un Model : vrai (`Bounds` seul, comme avant).

local DepositInside = {}

function DepositInside.On(features: any, isDev: boolean): boolean
	return features.DepositInsideOnly == true or (features.DepositInsideOnlyDev == true and isDev)
end

function DepositInside.BeforeBack(plot: Instance, point: Vector3, back: number?): boolean
	if back == nil or not plot:IsA("Model") then
		return true
	end
	return (plot :: Model):GetPivot():PointToObjectSpace(point).Z <= back
end

return DepositInside
