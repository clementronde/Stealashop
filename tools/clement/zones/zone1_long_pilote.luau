--!nocheck
-- zone1_long_pilote.luau — pilote « allonger la rue » de la zone 1 (29/11, choix de Clément, feu vert du Chef de projet).
-- Étape 1 : copie de Workspace/_PROTO_ZONE1 (zone de 132 studs, x 1630..1762) dans un dossier neuf, rallongée à LEN studs.
--   - l'entrée (arche, drapeaux, panneau WELCOME, plan, voisins côté hub) reste au début de la zone ;
--   - les 2 magasins et ce qui va avec (coques, enseignes, château d'eau, témoins, bulles, flaques, passage piéton,
--     repère du camion) sont centrés au milieu de la zone (x 130 pour 200 studs, 150 pour 240) ;
--   - la sortie (voisins côté Londres, arche de Londres, fond de rue, ligne de sortie) va au bout ;
--   - le sol (chaussée, trottoirs, bordures, pelouses, allées, haies) est allongé sur les 200 studs.
-- Les dalles de trottoir sont refaites en dalles égales d'environ 12 studs entre les deux pièces de bout. Ne touche pas _PROTO_ZONE1.
-- Aucun tag, aucun script, aucun Highlight (la source n'en a pas, vérifié le 29/11).
-- Paramètres (29/11, deux versions côte à côte pour Clément) :
--   _G.Z1L = { NAME = "_PROTO_ZONE1_LONG", OX = 2400, LEN = 200 }      (par défaut)
--   _G.Z1L = { NAME = "_PROTO_ZONE1_LONG240", OX = 3200, LEN = 240 }
-- OX : décalage entre la vraie map et le pilote (x du pilote = x de la map + OX) ; LEN : longueur de la zone.
-- Le voisin côté hub du sud (Voisin_Hub_Pierre_80_PanCoupe, 72 studs) est reculé de 28 studs vers le hub, pour libérer le
-- tronçon sud avant les magasins (accord du Chef de projet, pilote seulement).
local P = _G.Z1L or {}
local NAME, OX, LEN = P.NAME or "_PROTO_ZONE1_LONG", P.OX or 2400, P.LEN or 200
local SRC = workspace._PROTO_ZONE1
local old = workspace:FindFirstChild(NAME)
if old then old:Destroy() end
local DST = Instance.new("Folder")
DST.Name = NAME
DST:SetAttribute("Note", string.format("Pilote zone 1 allongée à %d studs (x %d..%d = x 30..%d de la map) ; tools/clement/zones/zone1_long_pilote.luau", LEN, 30 + OX, 30 + LEN + OX, 30 + LEN))
DST:SetAttribute("OX", OX) DST:SetAttribute("LEN", LEN)
DST.Parent = workspace

local D0, D1 = 30 + OX, 30 + LEN + OX    -- destination (la source va de 1630 à 1762, 132 studs)
local IN = OX - 1600                     -- décalages : entrée, magasins (centrés), sortie
local OUT = IN + (LEN - 132)
local MID = IN + (LEN - 132) / 2
local VOISIN_RECUL = -28

local function shift(inst, dx)
	if inst:IsA("Model") then inst:PivotTo(inst:GetPivot() + Vector3.new(dx, 0, 0))
	elseif inst:IsA("BasePart") then inst.CFrame = inst.CFrame + Vector3.new(dx, 0, 0)
	else for _, c in inst:GetChildren() do shift(c, dx) end end
end
-- étire une pièce qui court sur toute la zone : son début et sa fin suivent l'entrée et la sortie
local function stretch(p)
	local x0 = p.Position.X - p.Size.X / 2 + IN
	local x1 = p.Position.X + p.Size.X / 2 + OUT
	p.Size = Vector3.new(x1 - x0, p.Size.Y, p.Size.Z)
	p.CFrame = CFrame.new((x0 + x1) / 2, p.Position.Y, p.Position.Z) * (p.CFrame - p.CFrame.Position)
end
local function put(srcChild, parent)
	local c = srcChild:Clone()
	return c, function() c.Parent = parent task.wait() end
end
local function folderLike(src, parent)
	local f = Instance.new(src.ClassName)
	f.Name = src.Name
	if src:IsA("Model") then f.WorldPivot = src.WorldPivot + Vector3.new(IN, 0, 0) end
	f.Parent = parent
	return f
end

-- 1. sol de base
do
	local sg = folderLike(SRC.Sol_Greybox, DST)
	local g = folderLike(SRC.Sol_Greybox.Ground, sg)
	for _, p in SRC.Sol_Greybox.Ground:GetChildren() do
		local c = p:Clone()
		if p.Name:match("^SideWall_%a1$") then shift(c, IN)
		elseif p.Name:match("^SideWall_%a2$") then shift(c, OUT)
		else stretch(c) end
		c.Parent = g
	end
	local ng = SRC.Neighborhood_Ground:Clone()
	for _, p in ng:GetChildren() do if p:IsA("BasePart") then stretch(p) end end
	ng.WorldPivot = ng.WorldPivot + Vector3.new(IN, 0, 0)
	ng.Parent = DST
	local mur = SRC.MurDeVille:Clone()
	for _, p in mur:GetChildren() do if p:IsA("BasePart") then stretch(p) end end
	mur.Parent = DST
	task.wait()
end

-- 2. rue : sol détaillé, entrée, lampadaires, ambiance, panneaux
do
	local st = folderLike(SRC.Street_Zone1, DST)
	local g = folderLike(SRC.Street_Zone1.Ground, st)
	local tileN, tileS
	for _, p in SRC.Street_Zone1.Ground:GetChildren() do
		local n = p.Name
		local c = p:Clone()
		if n == "StartLine" or n:match("^Pavement_%a1$") or n:match("^Pavement_%a1_Front$") then shift(c, IN) c.Parent = g
		elseif n:match("^ExitLine") or n:match("^Pavement_%a11$") or n:match("^Pavement_%a11_Front$") then shift(c, OUT) c.Parent = g
		elseif n == "Kerb_N1" or n == "Kerb_S1" then
			if n == "Kerb_S1" then -- la bordure sud était en 3 morceaux : une seule pièce sur toute la longueur
				c.Size = Vector3.new(SRC.Street_Zone1.Ground.Kerb_S3.Position.X + SRC.Street_Zone1.Ground.Kerb_S3.Size.X / 2 - (p.Position.X - p.Size.X / 2), c.Size.Y, c.Size.Z)
				c.CFrame = CFrame.new(p.Position.X - p.Size.X / 2 + c.Size.X / 2, c.Position.Y, c.Position.Z)
			end
			stretch(c) c.Parent = g
		elseif n == "Kerb_S2" or n == "Kerb_S3" then c:Destroy()
		elseif n:match("^Pavement_%a%d+$") then
			if n == "Pavement_N2" then tileN = c elseif n == "Pavement_S2" then tileS = c else c:Destroy() end
		elseif n:match("^EdgeLine") then c:Destroy() -- refaites plus bas, en 2 traits de part et d'autre du passage piéton
		else shift(c, MID) c.Parent = g end -- passage piéton, flaques
	end
	-- dalles égales d'environ 12 studs entre les pièces de bout
	for _, t in { tileN, tileS } do
		local x0, x1 = D0 + 12, D1 - 12
		local k = math.floor((x1 - x0) / 12 + 0.5)
		local w = (x1 - x0) / k
		for i = 1, k do
			local c = t:Clone()
			c.Name = (t == tileN and "Pavement_N" or "Pavement_S") .. (i + 1)
			c.Size = Vector3.new(w, c.Size.Y, c.Size.Z)
			c.CFrame = CFrame.new(x0 + (i - 0.5) * w, t.Position.Y, t.Position.Z)
			c.Parent = g
		end
		t:Destroy()
	end
	-- lignes jaunes de rive : du début +15,8 au passage piéton, puis du passage piéton à la fin −9
	local ref = SRC.Street_Zone1.Ground.EdgeLine_N1
	local pp0, pp1 = 1687.8 + MID, 1704.2 + MID
	for _, side in { 1, -1 } do
		for i, seg in { { D0 + 15.8, pp0 }, { pp1, D1 - 9 } } do
			local c = ref:Clone()
			c.Name = (side > 0 and "EdgeLine_N" or "EdgeLine_S") .. i
			c.Size = Vector3.new(seg[2] - seg[1], c.Size.Y, c.Size.Z)
			c.CFrame = CFrame.new((seg[1] + seg[2]) / 2, ref.Position.Y, side * math.abs(ref.Position.Z))
			c.Parent = g
		end
	end
	task.wait()
	local gate = SRC.Street_Zone1.Gate:Clone()
	for _, m in gate:GetChildren() do shift(m, m.Name:match("2$") and OUT or IN) end
	gate.Parent = st
	local signs = SRC.Street_Zone1.Signs:Clone() shift(signs, IN) signs.Parent = st
	-- le plan de la ville (TownMap) recule de 1,3 stud vers l'arche : la 1re maison du sud commence à x 37,2
	signs.TownMap:PivotTo(signs.TownMap:GetPivot() + Vector3.new(-1.3, 0, 0))
	local amb = SRC.Street_Zone1.Ambience:Clone() shift(amb, MID) amb.Parent = st
	-- lampadaires : repris tels quels, placés tous les 25 studs côté sud, et en bout de magasin côté nord (étape 2)
	local props = SRC.Street_Zone1.Props:Clone() shift(props, MID) props.Parent = st
	local fac = SRC.Street_Zone1.Facades:Clone() fac.Parent = st
	task.wait()
end

-- 3. magasins, coques, enseignes, château d'eau, témoins, bulles, repère du camion : au milieu (+34)
for _, n in { "PROTO_Z1_Superette", "PROTO_Z1_Kiosque", "BandesEnseignes", "ChateauDEau", "Witnesses", "FX_Bulles", "TruckSpawn_Repere" } do
	local c = SRC[n]:Clone() shift(c, MID) c.Parent = DST task.wait()
end
for _, n in { "CoqueNord", "CoqueSud" } do
	local c = SRC[n]:Clone()
	for _, m in c:GetChildren() do
		if m.Name == "Voisin_Hub_Pierre_80_PanCoupe" then shift(m, IN + VOISIN_RECUL)
		elseif m.Name:match("^Voisin_Hub") then shift(m, IN)
		elseif m.Name:match("^Voisin_Londres") then shift(m, OUT)
		else shift(m, MID) end
	end
	c.WorldPivot = c.WorldPivot + Vector3.new(MID, 0, 0)
	c.Parent = DST task.wait()
end
-- 4. sortie : arche de Londres, fond de rue
for _, n in { "Entree_Londres", "FondEtRessaut" } do
	local c = SRC[n]:Clone() shift(c, OUT) c.Parent = DST task.wait()
end

local n = 0 for _, d in DST:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
local n0 = 0 for _, d in SRC:GetDescendants() do if d:IsA("BasePart") then n0 += 1 end end
return string.format("%s : %d pièces (source %d)", NAME, n, n0)
