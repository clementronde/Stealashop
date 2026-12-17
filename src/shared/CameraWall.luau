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

-- Cantin 17/12 tard (« dans les nouvelles zones, le dézoom permet de voir en dehors du magasin ; il faut que ce soit
-- comme le Mini Mart ») : dans les magasins PNJ des zones 2, 4, 5 et 6, les murs et le plafond qu'on voit n'ont pas de
-- collision et la coque qui en a une est invisible (Transparency 1, CanQuery coupé) ; Poppercam et Resolve ne s'arrêtent
-- sur aucun des deux. Le volume Bounds du magasin (contrat 10.4) épouse la salle (murs et plafond sur ses faces, dans
-- les 12 magasins, lecture du DEV le 17/12) : la caméra y reste, sauf par la vitrine, qu'on traverse comme au Mini Mart.
-- Box : demi-tailles de Bounds et vitrine, rectangle (HoleX1..HoleX2, HoleY1..HoleY2) de la face z = HoleSide * HZ
-- (HoleSide 1 ou -1 ; 0 : pas de vitrine), le tout dans le repère de Bounds.
export type Box = {
	HX: number,
	HY: number,
	HZ: number,
	HoleSide: number,
	HoleX1: number,
	HoleX2: number,
	HoleY1: number,
	HoleY2: number,
}

-- Distance maximale de la caméra le long de la direction unitaire (dx, dy, dz) depuis (ox, oy, oz), tous deux dans le
-- repère de Bounds, pour qu'une sphère de rayon `radius` reste dans le volume ; nil si l'origine est hors du volume ou
-- si la sortie passe par la vitrine (à `radius` de ses bords). Jamais négative.
function CameraWall.BoxExit(box: Box, ox: number, oy: number, oz: number, dx: number, dy: number, dz: number, radius: number): number?
	if math.abs(ox) > box.HX or math.abs(oy) > box.HY or math.abs(oz) > box.HZ then
		return nil
	end
	local best, exitZ = math.huge, false
	if dx > 1e-9 then
		best = math.min(best, (box.HX - radius - ox) / dx)
	elseif dx < -1e-9 then
		best = math.min(best, (radius - box.HX - ox) / dx)
	end
	if dy > 1e-9 then
		best = math.min(best, (box.HY - radius - oy) / dy)
	elseif dy < -1e-9 then
		best = math.min(best, (radius - box.HY - oy) / dy)
	end
	local tz = math.huge
	if dz > 1e-9 then
		tz = (box.HZ - radius - oz) / dz
	elseif dz < -1e-9 then
		tz = (radius - box.HZ - oz) / dz
	end
	if tz <= best then
		best, exitZ = tz, true
	end
	if best == math.huge then
		return nil
	end
	best = math.max(best, 0)
	if exitZ and box.HoleSide ~= 0 and dz * box.HoleSide > 0 then
		local x, y = ox + dx * best, oy + dy * best
		if x >= box.HoleX1 + radius and x <= box.HoleX2 - radius and y >= box.HoleY1 + radius and y <= box.HoleY2 - radius then
			return nil
		end
	end
	return best
end

return CameraWall
