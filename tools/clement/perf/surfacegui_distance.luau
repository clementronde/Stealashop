--!nocheck
-- surfacegui_distance.luau — chef UI, audit fps du 29/11 (demande du Chef de projet, mesure du chef Map : −10 à −30 % de
-- draw calls avec une MaxDistance). Donne une MaxDistance aux SurfaceGui de Workspace/Map/Zone_* qui n'en ont pas (0 =
-- dessinés à toute distance). Barre de commande, en Edit. Retour en arrière : surfacegui_distance_remettre.luau.
--
-- Règle, panneau par panneau :
--   - trois points de vue par magasin PNJ, à hauteur d'yeux (5 studs) : dedans (10 studs après la porte), au seuil (la
--     porte), au milieu de la chaussée en face de la porte (z = 0) ;
--   - panneau DANS un magasin (dans sa pièce Bounds) : distance au plus loin de ces trois points + MARGE, au moins
--     MIN_INTERIEUR (en-têtes de rayon, promos, réserve, frigo, écrans… lus de près ou à travers la vitrine) ;
--   - panneau DEHORS : on prend les trois points du magasin le plus proche ; petit (plus grand côté de la pièce < 8
--     studs) : au moins MIN_PETIT_DEHORS ; grand (enseigne, façade, grand écran) : au moins MIN_GRAND_DEHORS, parce qu'il
--     se voit du bout de la rue ;
--   - toujours arrondi à la dizaine au-dessus. Rien d'autre ne change : seule MaxDistance, et l'attribut
--     `MaxDistanceAvant` (la valeur d'avant, 0) pour le retour en arrière.
local MARGE = 20
local MIN_INTERIEUR = 120
local MIN_PETIT_DEHORS = 150
local MIN_GRAND_DEHORS = 350
local GRAND = 8 -- studs
local OEIL = 5

local CS = game:GetService("CollectionService")

local stores = {}
for _, s in CS:GetTagged("NPCStore") do
	local door = s:FindFirstChild("Door", true)
	local b = s:FindFirstChild("Bounds", true)
	if door and b and b:IsA("BasePart") and s:IsDescendantOf(workspace.Map) then
		local d = door:GetPivot().Position
		local inward = Vector3.new(0, 0, math.sign(b.Position.Z - d.Z))
		table.insert(stores, {
			model = s,
			bounds = b,
			points = {
				Vector3.new(d.X, OEIL, d.Z) + inward * 10,
				Vector3.new(d.X, OEIL, d.Z),
				Vector3.new(d.X, OEIL, 0),
			},
		})
	end
end

local function inside(b: BasePart, p: Vector3): boolean
	local l = b.CFrame:PointToObjectSpace(p)
	local h = b.Size / 2
	return math.abs(l.X) <= h.X and math.abs(l.Y) <= h.Y + 2 and math.abs(l.Z) <= h.Z
end

local function far(points, p: Vector3): number
	local m = 0
	for _, q in points do
		m = math.max(m, (q - p).Magnitude)
	end
	return m
end

local counts = { interieur = 0, petit = 0, grand = 0 }
local changed = 0
for _, z in workspace.Map:GetChildren() do
	if z.Name:match("^Zone_") then
		for _, g in z:GetDescendants() do
			if g:IsA("SurfaceGui") and g.MaxDistance == 0 then
				local part = g.Adornee or g.Parent
				if part and part:IsA("BasePart") then
					local p = part.Position
					local home, best = nil, math.huge
					for _, s in stores do
						if inside(s.bounds, p) then
							home = s
							best = -1
							break
						end
						local dd = (s.points[3] - p).Magnitude
						if dd < best then
							best = dd
							home = s
						end
					end
					local need = far(home.points, p) + MARGE
					local kind
					if best == -1 then
						kind = "interieur"
						need = math.max(need, MIN_INTERIEUR)
					elseif math.max(part.Size.X, part.Size.Y, part.Size.Z) < GRAND then
						kind = "petit"
						need = math.max(need, MIN_PETIT_DEHORS)
					else
						kind = "grand"
						need = math.max(need, MIN_GRAND_DEHORS)
					end
					g:SetAttribute("MaxDistanceAvant", g.MaxDistance)
					g.MaxDistance = math.ceil(need / 10) * 10
					counts[kind] += 1
					changed += 1
				end
			end
		end
	end
end
return string.format("%d SurfaceGui réglés : %d dans un magasin, %d petits dehors, %d grands dehors",
	changed, counts.interieur, counts.petit, counts.grand)
