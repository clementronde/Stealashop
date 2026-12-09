--!nocheck
-- MAP-009, script 01 : zone 2, coupure droite avec la zone 1 (map-zones, 08/12). A lancer en Edit dans le DEV, SANS Play, par l'executant Studio.
-- Demande de Clement (08/12) : « on retire la transition de sable entre la route de la zone 1 et le sable de la zone 2, et on fait des coupures straight ».
-- Ce que fait le script (pilote _PROTO_ZONE2_PIRATE_V6 seulement) :
--   1. retire Transition_Z1 (les 3 Langue_Sable posees sur la route, rotations de +-9 degres) ;
--   2. retire les taches de sable Tache_N1..3 et Tache_S1..5 de Sol_Z2/Transition ;
--   3. Route_Transition (les 50 studs de route grise qui continuaient la zone 1 dans la zone 2, x 2610 a 2660) devient du sable,
--      meme couleur, meme matiere, meme epaisseur et meme dessus (y 0) que Sable_Plateau : la route de la zone 1 finit a x 2610 (coupure
--      droite, perpendiculaire a la rue), le sable commence a x 2610, sans dentelle ;
--   4. controle : plus aucune piece de la zone 2 en Sand/Langue/Tache a x < 2609,9, aucun dessus plat de la zone 2 qui recouvre Route_Transition
--      a la meme hauteur (z-fighting), liste (sans rien toucher) des pieces de la zone 1 qui depassent x 2610,5.
-- Rien n'est cree de plus. Aucun Script, aucun Highlight, aucun tag. Lighting, Workspace/Map, zone 1 et zone 3 intacts.
-- Sauvegarde : ServerStorage/MapBackups/2026-12-08_MAP009_zone2_coupures (le pilote entier). Un second lancement ne fait rien (attribut MAP009_Z2_COUPURE).
local DEV_PLACE_ID = 131580149465482
local PILOTE, PILOTE_Z1 = "_PROTO_ZONE2_PIRATE_V6", "_PROTO_ZONE1_LONG"
local X_COUPURE = 2610
local DATE = "2026-12-08"
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 01] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
local sol = pilote and pilote:FindFirstChild("Sol_Z2")
local route = sol and sol:FindFirstChild("Transition") and sol.Transition:FindFirstChild("Route_Transition")
local plateau = sol and sol:FindFirstChild("Sable") and sol.Sable:FindFirstChild("Sable_Plateau")
if not (pilote and route and plateau) then
	note("[MAP009 01] ARRET : pilote de la zone 2 incomplet (Sol_Z2/Transition/Route_Transition ou Sol_Z2/Sable/Sable_Plateau introuvable). Rien n'a ete touche.")
	return fin()
end
if pilote:GetAttribute("MAP009_Z2_COUPURE") then
	note("[MAP009 01] deja fait (attribut MAP009_Z2_COUPURE) : rien a faire.")
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
CS:SetWaypoint("map009_01 debut")

local function aabb(p)
	local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = p.CFrame:GetComponents()
	local s = p.Size
	local hx = (math.abs(r00) * s.X + math.abs(r01) * s.Y + math.abs(r02) * s.Z) / 2
	local hy = (math.abs(r10) * s.X + math.abs(r11) * s.Y + math.abs(r12) * s.Z) / 2
	local hz = (math.abs(r20) * s.X + math.abs(r21) * s.Y + math.abs(r22) * s.Z) / 2
	return x - hx, x + hx, y - hy, y + hy, z - hz, z + hz
end

-- ---------------------------------------------------------------- sauvegarde
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = DATE .. "_MAP009_zone2_coupures"
local nm, kk = bname, 1
while mb:FindFirstChild(nm) do kk += 1; nm = bname .. "_" .. kk end
local bk = pilote:Clone(); bk.Name = nm; bk.Parent = mb
local nBefore = #pilote:GetDescendants()
note(("[MAP009 01] sauvegarde : MapBackups/%s (%d descendants)."):format(nm, #bk:GetDescendants()))

-- ---------------------------------------------------------------- 1 et 2. retraits
local removed = 0
local tz1 = pilote:FindFirstChild("Transition_Z1")
if tz1 then
	removed += #tz1:GetDescendants() + 1
	tz1:Destroy()
	note("   Transition_Z1 retire (langues de sable sur la route).")
end
local tr = sol.Transition
local nTache = 0
for _, c in tr:GetChildren() do
	if c ~= route and c:IsA("BasePart") and (c.Name:match("^Tache_") or c.Name:match("^Langue_Sable")) then
		c:Destroy()
		nTache += 1
	end
end
removed += nTache
note(("   %d taches de sable retirees de Sol_Z2/Transition."):format(nTache))

-- ---------------------------------------------------------------- 3. Route_Transition devient du sable (coupure droite a x 2610)
local xa0, xb0 = aabb(route)
local pxa, pxb, pya, pyb = aabb(plateau)
note(("   Route_Transition avant : x %.2f a %.2f, y %.2f a %.2f, matiere %s ; Sable_Plateau : y %.2f a %.2f, matiere %s"):format(xa0, xb0, select(3, aabb(route)), select(4, aabb(route)), route.Material.Name, pya, pyb, plateau.Material.Name))
route.Material = plateau.Material
route.MaterialVariant = plateau.MaterialVariant
route.Color = plateau.Color
route.Reflectance = 0
route.CastShadow = false
local ry = (pya + pyb) / 2
route.Size = Vector3.new(route.Size.X, plateau.Size.Y, route.Size.Z)
route.CFrame = CFrame.new(route.Position.X, ry, route.Position.Z) * route.CFrame.Rotation
local rxa, rxb, rya, ryb = aabb(route)
note(("   Route_Transition apres : sable, x %.2f a %.2f (coupure droite a x %.2f), dessus a y %.2f (Sable_Plateau %.2f)."):format(rxa, rxb, rxa, ryb, pyb))
if math.abs(rxa - X_COUPURE) > 0.1 then note(("   ECART : la coupure est a x %.2f au lieu de %d."):format(rxa, X_COUPURE)) end

-- ---------------------------------------------------------------- 4. controles
local nSandOut, nZ = 0, 0
local zex = {}
for _, d in pilote:GetDescendants() do
	if d:IsA("BasePart") then
		local xa = aabb(d)
		if xa < X_COUPURE - 0.1 and (d.Material == Enum.Material.Sand or d.Name:match("^Langue_Sable") or d.Name:match("^Tache_")) then nSandOut += 1 end
	end
end
local rl, rr, _, rt, rza, rzb = aabb(route)
for _, d in sol:GetDescendants() do
	if d:IsA("BasePart") and d ~= route and d.Transparency < 0.95 and d.Size.Y <= 4.5 then
		local xa, xb, _, yb, za, zb = aabb(d)
		if math.abs(yb - rt) < 0.011 and math.min(xb, rr) - math.max(xa, rl) > 0.05 and math.min(zb, rzb) - math.max(za, rza) > 0.05 and d.Color ~= route.Color then
			nZ += 1
			if #zex < 3 then zex[#zex + 1] = d:GetFullName() end
		end
	end
end
note(("   controle : %d piece(s) de sable ou de transition a x < %d (doit etre 0) ; %d dessus plat de meme hauteur qui recouvre Route_Transition (doit etre 0) %s"):format(nSandOut, X_COUPURE, nZ, #zex > 0 and ("(" .. table.concat(zex, ", ") .. ")") or ""))

local p1 = workspace:FindFirstChild(PILOTE_Z1)
if p1 then
	local over = {}
	for _, d in p1:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.95 and not d:IsDescendantOf(p1:FindFirstChild("Entree_Londres") or p1) then
			local _, xb = aabb(d)
			if xb > X_COUPURE + 0.5 and d.Size.Y < 6 then over[#over + 1] = ("%s (x jusqu'a %.1f)"):format(d:GetFullName(), xb) end
		end
	end
	for _, d in p1:GetDescendants() do
		if d:IsA("BasePart") and d:IsDescendantOf(p1:FindFirstChild("Entree_Londres") or p1) == false and d.Material == Enum.Material.Sand then over[#over + 1] = "SABLE en zone 1 : " .. d:GetFullName() end
	end
	note(("   zone 1 (lecture seule) : %d piece(s) basse(s) qui depassent x %.1f : %s"):format(#over, X_COUPURE + 0.5, #over > 0 and table.concat(over, " ; ", 1, math.min(6, #over)) or "aucune"))
end
local nScript, nHl = 0, 0
for _, d in pilote:GetDescendants() do
	if d:IsA("LuaSourceContainer") then nScript += 1 end
	if d:IsA("Highlight") then nHl += 1 end
end
pilote:SetAttribute("MAP009_Z2_COUPURE", true)
note(("[MAP009 01] fait : %d piece(s) retiree(s), descendants %d -> %d, scripts %d, Highlight %d (doivent etre 0)."):format(removed, nBefore, #pilote:GetDescendants(), nScript, nHl))
CS:SetWaypoint("map009_01 fin")
return fin()
