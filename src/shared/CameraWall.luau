--!strict
-- CameraWall (liaison L-933, Clément 16/12 : « dans certains magasins, on voit à travers les murs : un joueur collé au
-- mur qui tourne la caméra voit l'extérieur »). Partie pure (sans service Roblox, testée par le banc foule1612) de
-- Controllers/CameraWallController : la distance à laquelle la caméra doit rester du joueur pour qu'une sphère de
-- rayon `radius` (plus grande que le plan proche de la caméra) ne touche aucun mur entre le joueur et elle.
--
-- La caméra de Roblox (Poppercam) ne repousse que sur le trajet du rayon et les coins du plan proche : collée à un mur
-- et tournée, elle laisse le mur dans son plan proche. Ici : un lancer de sphère de `origin` vers la caméra ; une pièce
-- touchée qui ne peut pas cacher (personnage, quasi transparente, déjà touchée au départ) est écartée et on relance.
-- Aucun mur n'est modifié : seule la caméra se rapproche, jamais elle ne s'éloigne.

local CameraWall = {}

export type Hit = { Instance: Instance, Distance: number }
-- cast(ignored) : le premier contact de la sphère hors `ignored`, ou nil. Distance = trajet du centre de la sphère.
export type Caster = (ignored: { Instance }) -> Hit?
-- hides(instance) : cette pièce peut-elle cacher la vue (collidable, opaque, pas un personnage) ?
export type Judge = (instance: Instance) -> boolean

-- Distance finale caméra-joueur : `distance` si rien ne gêne, sinon le contact le plus proche qui cache, jamais sous
-- `minDistance`. `maxChecks` relances au plus.
function CameraWall.Resolve(distance: number, minDistance: number, maxChecks: number, cast: Caster, hides: Judge): number
	if distance <= minDistance then
		return distance
	end
	local ignored: { Instance } = {}
	for _ = 1, maxChecks do
		local hit = cast(ignored)
		if hit == nil or hit.Distance >= distance then
			return distance
		end
		if hit.Distance > 1e-3 and hides(hit.Instance) then
			return math.max(hit.Distance, minDistance)
		end
		table.insert(ignored, hit.Instance) -- ne cache pas, ou la sphère le touchait déjà au départ
	end
	return distance
end

return CameraWall
