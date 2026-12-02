--!nocheck
-- zone1_long_elargir240.luau — porte un pilote de zone 1 déjà élargi (zone1_long_elargir.luau, façades à ±84) à
-- 240 studs d'une façade à l'autre (±120), comme Clément l'a demandé le 01/12 (« 240, c'est la largeur de la rue »).
-- La chaussée ne bouge pas (±64, 128 studs : on y court) ; les 72 studs vont aux trottoirs, qui passent de 18,8 à
-- 54,8 studs chacun, pour y mettre un marché vivant (zone1_marche.luau, à lancer ensuite).
--   sol : chaussée et bordures inchangées ; dalles du trottoir 65,2..84 → 65,2..120 ; au-delà de 84 : +36 ;
--   front bâti (magasins, coques, enseignes, château d'eau, voisins, maisons, square, abri de bus, témoins, flaques,
--   bulles, colonnes et drapeaux d'entrée, panneaux, tours de l'horloge) : +36 ;
--   lampadaires : restent le long de la bordure.
-- Attribut FACADE = 120 posé sur le dossier ; refuse de s'appliquer deux fois.
local P = _G.Z1L or {}
local L = workspace[P.NAME or "_PROTO_ZONE1_LONG"]
if L:GetAttribute("FACADE") == 120 then return L.Name .. " : déjà à 240 entre façades" end
if L:GetAttribute("ELARGI") ~= 30 then return L.Name .. " : passer d'abord zone1_long_elargir.luau" end
local W = 36
local R0, K1, S1 = 64, 65.3, 84 -- bord de chaussée, bord extérieur de la bordure, bord des dalles côté façades
local function g(z)
	if z <= K1 then return z end
	if z <= S1 then return K1 + (z - K1) * ((S1 + W) - K1) / (S1 - K1) end
	return z + W
end
local function sg(z) return z >= 0 and g(z) or -g(-z) end
local function remapExtents(p)
	local lo, hi = p.Position.Z - p.Size.Z / 2, p.Position.Z + p.Size.Z / 2
	local nlo, nhi = sg(lo), sg(hi)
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
local function away(inst, d)
	local z = centreZ(inst)
	if math.abs(z) < 1 then return end
	moveZ(inst, (z > 0 and 1 or -1) * d)
end
local function groundAll(root) for _, p in root:GetDescendants() do if p:IsA("BasePart") then remapExtents(p) end end end

groundAll(L.Sol_Greybox)
groundAll(L.Neighborhood_Ground)
groundAll(L.MurDeVille)
if L:FindFirstChild("Sol_Hub_Repere") then groundAll(L.Sol_Hub_Repere) end
for _, p in L.FondEtRessaut:GetDescendants() do if p:IsA("BasePart") then remapExtents(p) end end
local G = L.Street_Zone1.Ground
for _, c in G:GetChildren() do
	if c.Name == "TachesMouillees" then for _, t in c:GetChildren() do away(t, W) end
	elseif c:IsA("BasePart") then remapExtents(c)
	else groundAll(c) end
end
task.wait()
for _, f in { L.Street_Zone1.Gate, L.Street_Zone1.Signs, L.Street_Zone1.Ambience, L.Witnesses, L.FX_Bulles } do
	for _, c in f:GetChildren() do away(c, W) end
end
for _, n in { "PROTO_Z1_Superette", "PROTO_Z1_Kiosque", "ChateauDEau" } do away(L[n], W) end
for _, n in { "BandesEnseignes", "CoqueNord", "CoqueSud" } do for _, c in L[n]:GetChildren() do away(c, W) end end
for _, c in L.Decor_Allonge:GetChildren() do if not c.Name:match("^Lamp_") then away(c, W) end end
for _, c in L.Entree_Londres:GetChildren() do for _, t in c:GetChildren() do away(t, W) end end
L:SetAttribute("FACADE", 120)
L:SetAttribute("Note", (L:GetAttribute("Note") or "") .. " ; 240 entre façades (±120), chaussée 128, trottoirs 54,8 : zone1_long_elargir240.luau")
local n = 0 for _, d in L:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
return L.Name .. " : 240 entre façades, " .. n .. " pièces"
