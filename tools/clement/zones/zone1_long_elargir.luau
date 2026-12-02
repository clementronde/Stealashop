--!nocheck
-- zone1_long_elargir.luau — élargit un pilote de zone 1 allongée (demande de Clément du 29/11 : « élargis aussi de 30 studs
-- de chaque côté »). À lancer une seule fois, après zone1_long_pilote.luau puis zone1_long_decor.luau, avec le même _G.Z1L.
-- Répartition des 60 studs gagnés (choix du chef Map) :
--   chaussée : ±46 → ±64 (92 → 128 studs) ; marquages, ligne de départ, de sortie et passage piéton étirés d'autant ;
--   trottoirs : 6,8 → 18,8 studs (bordure à ±64,4..65,2, dalles jusqu'à ±84) : de la place pour le mobilier, hors de la course ;
--   tout le front bâti (magasins, coques, enseignes, château d'eau, voisins, maisons, square, témoins, flaques, bulles,
--   arches de zone, panneaux) recule de 30 ; les lampadaires suivent la bordure (+18) ;
--   arche de Londres : agrandie de 1,5 (elle franchit ±89 au lieu de ±59) ; tours de l'horloge +30 ;
--   fond de rue : étiré de part et d'autre de son arcade centrale (±20 → inchangé, ±95 → ±125) ;
--   pelouses, allées, haies, mur de ville : +30.
-- Attribut ELARGI posé sur le dossier : le script refuse de s'appliquer deux fois.
local P = _G.Z1L or {}
local L = workspace[P.NAME or "_PROTO_ZONE1_LONG"]
local W, RW = 30, 18 -- recul du front bâti, élargissement de la demi-chaussée
if L:GetAttribute("ELARGI") then return L.Name .. " : déjà élargi" end

local R0, K0, K1, S1 = 46, 46.4, 47.2, 54 -- bord de chaussée, bordure, dalles du trottoir (vieux plan)
local function g(z) -- position nouvelle d'un |z| de sol
	if z <= R0 then return z * (R0 + RW) / R0 end
	if z <= K1 then return z + RW end
	if z <= S1 then return K1 + RW + (z - K1) * ((S1 + W) - (K1 + RW)) / (S1 - K1) end
	return z + W
end
local function sg(z, f) return z >= 0 and f(z) or -f(-z) end
local function remapExtents(p, f) -- pièce alignée : ses deux bords en z passent par f
	local lo, hi = p.Position.Z - p.Size.Z / 2, p.Position.Z + p.Size.Z / 2
	local nlo, nhi = sg(lo, f), sg(hi, f)
	local rot = p.CFrame - p.CFrame.Position
	local lz = math.abs(p.CFrame.LookVector.Z) > 0.99 and "Z" or (math.abs(p.CFrame.RightVector.Z) > 0.99 and "X" or (math.abs(p.CFrame.UpVector.Z) > 0.99 and "Y" or nil))
	if lz then
		local s = p.Size
		local w = nhi - nlo
		p.Size = Vector3.new(lz == "X" and w or s.X, lz == "Y" and w or s.Y, lz == "Z" and w or s.Z)
	end
	p.CFrame = CFrame.new(p.Position.X, p.Position.Y, (nlo + nhi) / 2) * rot
end
local function moveZ(inst, dz)
	if inst:IsA("Model") then inst:PivotTo(inst:GetPivot() + Vector3.new(0, 0, dz))
	elseif inst:IsA("BasePart") then inst.CFrame = inst.CFrame + Vector3.new(0, 0, dz)
	else for _, c in inst:GetChildren() do moveZ(c, dz) end end
end
local function centreZ(inst)
	if inst:IsA("BasePart") then return inst.Position.Z end
	if inst:IsA("Model") then return inst:GetBoundingBox().Position.Z end
	local n, s = 0, 0
	for _, d in inst:GetDescendants() do if d:IsA("BasePart") then n += 1 s += d.Position.Z end end
	return n > 0 and s / n or 0
end
local function away(inst, d) -- éloigne de l'axe de la rue
	local z = centreZ(inst)
	if math.abs(z) < 1 then return end
	moveZ(inst, (z > 0 and 1 or -1) * d)
end
local function groundAll(root) for _, p in root:GetDescendants() do if p:IsA("BasePart") then remapExtents(p, g) end end end

-- 1. sol
groundAll(L.Sol_Greybox)
groundAll(L.Neighborhood_Ground)
groundAll(L.MurDeVille)
remapExtents(L.TruckSpawn_Repere, g)
local G = L.Street_Zone1.Ground
for _, c in G:GetChildren() do
	if c.Name == "TachesMouillees" then for _, t in c:GetChildren() do away(t, W) end
	elseif c:IsA("BasePart") then remapExtents(c, g)
	else groundAll(c) end -- ligne de départ, passage piéton
end
task.wait()
-- 2. rue : arches de zone, panneaux, ambiance (+30), lampadaires (+18, ils suivent la bordure)
for _, f in { L.Street_Zone1.Gate, L.Street_Zone1.Signs, L.Street_Zone1.Ambience, L.Witnesses, L.FX_Bulles } do
	for _, c in f:GetChildren() do away(c, W) end
end
for _, c in L.Street_Zone1.Props:GetChildren() do away(c, RW) end
-- 3. front bâti
for _, n in { "PROTO_Z1_Superette", "PROTO_Z1_Kiosque", "ChateauDEau" } do away(L[n], W) end
for _, n in { "BandesEnseignes", "CoqueNord", "CoqueSud" } do for _, c in L[n]:GetChildren() do away(c, W) end end
local D = L:FindFirstChild("Decor_Allonge")
if D then
	for _, c in D:GetChildren() do away(c, c.Name:match("^Lamp_") and RW or W) end
end
task.wait()
-- 4. arche de Londres (agrandie, pied gardé à la même hauteur) et ses tours
do
	local A = L.Entree_Londres.ArcheEntree
	local cf0, s0 = A:GetBoundingBox()
	local k = (59 + W) / 59
	A:ScaleTo(A:GetScale() * k)
	local cf1, s1 = A:GetBoundingBox()
	A:PivotTo(A:GetPivot() + Vector3.new(cf0.X - cf1.X, (cf0.Y - s0.Y / 2) - (cf1.Y - s1.Y / 2), cf0.Z - cf1.Z))
	for _, c in L.Entree_Londres.ClockTowers:GetChildren() do away(c, W) end
end
-- 5. fond de rue : arcade centrale (±20) gardée, le reste étiré jusqu'à ±125 ; vitres et appuis répartis
do
	local function h(z) if z <= 20 then return z end return 20 + (z - 20) * (95 + W - 20) / (95 - 20) end
	for _, p in L.FondEtRessaut:GetDescendants() do
		if p:IsA("BasePart") then
			if p.Name:match("^Sol_") then remapExtents(p, g)
			elseif p.Name:match("Vitre") or p.Name:match("Appui") then
				p.CFrame = p.CFrame + Vector3.new(0, 0, sg(p.Position.Z, h) - p.Position.Z)
			else remapExtents(p, h) end
		end
	end
end
L:SetAttribute("ELARGI", W)
L:SetAttribute("Note", (L:GetAttribute("Note") or "") .. string.format(" ; élargi (chaussée ±%d, trottoirs jusqu'à ±%d) par zone1_long_elargir.luau", R0 + RW, S1 + W))
local n = 0 for _, d in L:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
return L.Name .. " : élargi, " .. n .. " pièces"
