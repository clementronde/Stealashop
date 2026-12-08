--!nocheck
-- Zone 3 Noel, script 10 : RETOUCHES du tour 2 de la repasse (map-zones, MAP-007, 09/12). A lancer en Edit dans le DEV, SANS Play, par l'executant Studio,
--   apres zone3_02 a zone3_07 et zone3_09. Rejouable : sauvegarde le pilote entier dans ServerStorage/MapBackups/<date>_zone3_10_retouches, puis refait SES pieces
--   (dossier Z3_Retouches, pieces RepIn2_* des deux interieurs). Les corrections de taille ou de position sont absolues : un second lancement donne le meme resultat.
-- Ne touche que Workspace/_PROTO_ZONE3_NOEL. Aucun script, aucun Highlight, aucun tag, aucun attribut de jeu. Lighting, Terrain, Workspace/Map, les prototypes des autres
--   sessions et les 4 dossiers d'Ironix intacts. Les scripts 02 a 07 et 09 ne sont pas modifies. Pieces du contrat (Window, WindowFractured, Shutter, Door, Bounds, SignPart, Floor) jamais touchees.
-- Ce que fait ce script, dans l'ordre (chaque point est compte dans le compte rendu) :
--   1. retire les anciennes plaques : Langue_Sable_*, Neige_Tache_*, Neige_Tassee_* de Transition, Trace_* de Rue/Details, plaques de mots de Z3_Repasse (elles restent dans la sauvegarde) ;
--   2. chaussee : neige tassee a tenons (dalles Plastic + Studs, trois tons bleutes plus soutenus que les trottoirs, jamais #FFFFFF), bord d'entree irregulier ;
--   3. transition douce sable -> neige : disques de sable (langues et grains) et taches de neige, chacun a sa hauteur, JAMAIS deux disques superposes au meme niveau ;
--      le sable reste dans les 30 premiers studs apres l'arche (x <= 3048), jamais au milieu de la zone ;
--   4. traces de luge et de pneus en bandes sur la chaussee (hors passages, mots, egouts) ;
--   5. dalles des trottoirs : comble les trous laisses par les anciennes plaques de sable ;
--   6. mots peints SLOW et VILLAGE : plus grands, lettres a l'endroit pour le joueur qui arrive de la zone 2 (il marche vers +X : bas des lettres de son cote, texte en travers de sa marche) ;
--   7. haut des vitrines (Atelier, Poste) : mur du fond prolonge jusqu'en haut (la paroi s'arretait a 30,6 : on voyait la salle claire derriere), ton plus soutenu, frise,
--      plafond de vitrine (les regards de pres passaient au-dessus du mur et voyaient le plafond clair de la salle), dessus des etageres garni dans les trous (jouets / courrier) ; rien devant la vitre ;
--   8. z-fighting : dossiers de bancs contre Neige_BancCap, Sapin_PointeH contre Sapin_Etoile0 ; Sapin_Etoile1 a 3 ne sont PAS des doublons (bras en croix tournes) : profondeurs decalees ;
--   9. pieces qui flottent : guirlandes IntGuirl* (cachees : retirees si la salle du fond n'est pas vue de la rue, sinon accrochees par un fil au mur), couronnes d'etal
--      (rapprochees du fond de l'etal), puis tout ce qui flotte encore recoit une attache ; ce qui tient deja n'est pas touche ;
--  10. mesures APRES : sable hors des 30 studs, disques au meme niveau, sens du texte, z-fighting, pieces qui flottent, rayons vers les vitres (0 arrete), haut des vitrines, budget.
-- Pas de pack, pas de sucre d'orge ni de sucrerie (decision de Clement du 07/12), or du decor #C39443 (jamais #FFC21A).
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE3_NOEL"
local XC, ZF = 3167, 120
local ARCHE_X = 3014                -- axe de l'arche (poutre de 8,6 de large : bord est a 3018,3)
local SABLE_X_MAX = 3048            -- 30 studs apres le bord est de l'arche
local ROUTE_X0, ROUTE_X1 = 3040, 3324
local RETIRER_CACHES_NOUVEAUX = true -- false : seulement compter les pieces d'interieur jamais vues
local DALLE_A, DALLE_B = "C6D4EC", "BACBE6"
local DATE = os.date("!%Y-%m-%d")

local out = {}
local function note(s) table.insert(out, s) end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z3 10] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote or not pilote:FindFirstChild("GAB_Magasin_Nord") or not pilote:FindFirstChild("GAB_Magasin_Sud") or not pilote:FindFirstChild("Z3_Decor") or not pilote:FindFirstChild("Z3_Repasse") then
	note("[Z3 10] ARRET : pilote incomplet (lancer zone3_02 a 07, puis zone3_09, d'abord). Rien n'a ete touche.")
	return fin()
end
local R09 = pilote.Z3_Repasse
local CS = game:GetService("ChangeHistoryService")
local MS = game:GetService("MaterialService")
local SS = game:GetService("ServerStorage")
CS:SetWaypoint("zone3_10 debut")

-- ---------------------------------------------------------------- sauvegarde du pilote
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = ("%s_zone3_10_retouches"):format(DATE)
local nm, kk = bname, 1
while mb:FindFirstChild(nm) do kk += 1; nm = bname .. "_" .. kk end
local bk = pilote:Clone(); bk.Name = nm; bk.Parent = mb
note(("sauvegarde : MapBackups/%s (%d descendants)."):format(nm, #bk:GetDescendants()))

local function countParts()
	local n = 0
	for _, d in pilote:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	return n
end
local partsAvant = countParts()

-- ---------------------------------------------------------------- nettoyage de ce que ce script refait
local oldT = pilote:FindFirstChild("Z3_Retouches")
if oldT then oldT:Destroy() end
local T = Instance.new("Folder"); T.Name = "Z3_Retouches"; T.Parent = pilote
local function sub(n) local f = Instance.new("Folder"); f.Name = n; f.Parent = T; return f end
local fRoute, fTrans, fTraces, fDalles, fTxt, fAtt = sub("Route"), sub("Transition_Douce"), sub("Traces_Route"), sub("Dalles_Comblees"), sub("Textes_Sol"), sub("Attaches")
local STORES = {
	{ s = 1, name = "GAB_Magasin_Nord", kind = "A", label = "Atelier" },
	{ s = -1, name = "GAB_Magasin_Sud", kind = "P", label = "Poste" },
}
for _, st in STORES do
	st.model = pilote[st.name]
	st.int = st.model:FindFirstChild("Interior")
	if not st.int then st.int = Instance.new("Model"); st.int.Name = "Interior"; st.int.Parent = st.model end
	for _, c in st.int:GetChildren() do
		if c.Name:sub(1, 7) == "RepIn2_" then c:Destroy() end
	end
end

-- ---------------------------------------------------------------- aides de construction
local STUDS_OK = MS:FindFirstChild("Studs") ~= nil
local function hex(h) return Color3.fromHex(h) end
local NEW = 0
local function paint(p, col, m)
	p.Color = hex(col)
	if m == "T" then
		p.Material = Enum.Material.Plastic
		if STUDS_OK then p.MaterialVariant = "Studs" end
	elseif m == "N" then p.Material = Enum.Material.Neon
	elseif m == "W" then p.Material = Enum.Material.Snow
	elseif m == "D" then p.Material = Enum.Material.Sand
	else p.Material = Enum.Material.SmoothPlastic end
end
-- o : collide, shadow, query (faux pour couper), tr, ball
local function mk(parent, name, size, cf, col, m, o)
	o = o or {}
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.CanCollide = o.collide == true
	p.CastShadow = o.shadow == true
	p.CanTouch = false
	p.CanQuery = o.query ~= false
	p.Transparency = o.tr or 0
	if o.ball then p.Shape = Enum.PartType.Ball end
	paint(p, col, m)
	p.Parent = parent
	NEW += 1
	return p
end
-- boite en repere de magasin : u (le long de la facade, 0 = axe de la vitre), v (profondeur derriere la facade), h (hauteur) ; s = +1 nord (Atelier), -1 sud (Poste)
local function bx(parent, name, s, u0, u1, v0, v1, h0, h1, col, m, o)
	return mk(parent, name, Vector3.new(u1 - u0, h1 - h0, v1 - v0), CFrame.new(XC + (u0 + u1) / 2, (h0 + h1) / 2, s * (ZF + (v0 + v1) / 2)), col, m, o)
end

-- ---------------------------------------------------------------- bibliotheque de mesure (la meme que zone3_08 et zone3_09)
local function axisOk(p)
	local c = p.CFrame
	local function ax(v) return math.abs(v.X) > 0.9995 or math.abs(v.Y) > 0.9995 or math.abs(v.Z) > 0.9995 end
	return ax(c.RightVector) and ax(c.UpVector) and ax(c.LookVector)
end
local function bounds(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return { q.X - hx, q.X + hx, q.Y - hy, q.Y + hy, q.Z - hz, q.Z + hz }
end
local function isGlass(p)
	local n = p.Name
	if n == "Window" or n == "Shutter" or n:sub(1, 6) == "Shard_" then return true end
	local a = p.Parent
	while a do
		if a.Name == "WindowFractured" then return true end
		a = a.Parent
	end
	return false
end
local function isProtected(p)
	local n = p.Name
	if isGlass(p) or n == "SignPart" or n == "Door" or n == "Bounds" or n == "Floor" then return true end
	return false
end
local function collectBoxes(root, onlyUnder)
	local items = {}
	local skipTop = { Sol = true, Transition = true, Trajets = true, Z3_NeigeFX = true }
	for _, d in root:GetDescendants() do
		if d:IsA("Part") and d.Shape == Enum.PartType.Block and d.Transparency < 0.95 and axisOk(d) then
			local top = d
			while top.Parent and top.Parent ~= root do top = top.Parent end
			if not skipTop[top.Name] and (not onlyUnder or onlyUnder(d)) then
				local b = bounds(d)
				table.insert(items, { p = d, b = b, v = (b[2] - b[1]) * (b[4] - b[3]) * (b[6] - b[5]) })
			end
		end
	end
	return items
end
local function scanPairs(items, cb)
	local grid = {}
	for i, it in items do
		local b = it.b
		for ix = math.floor(b[1] / 20), math.floor(b[2] / 20) do
			for iz = math.floor(b[5] / 20), math.floor(b[6] / 20) do
				local k = ix * 64 + (iz + 32)
				local g = grid[k]
				if not g then g = {}; grid[k] = g end
				table.insert(g, i)
			end
		end
	end
	local seen = {}
	for _, g in grid do
		for a = 1, #g - 1 do
			for c = a + 1, #g do
				local i, j = g[a], g[c]
				if i > j then i, j = j, i end
				local key = i * 100000 + j
				if not seen[key] then
					seen[key] = true
					cb(items[i], items[j])
				end
			end
		end
	end
end
local function colDiff(a, b) return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) end
local function zfightPair(a, b)
	local A, B = a.b, b.b
	local ov = {}
	for k = 0, 2 do ov[k] = math.min(A[k * 2 + 2], B[k * 2 + 2]) - math.max(A[k * 2 + 1], B[k * 2 + 1]) end
	for k = 0, 2 do
		local o1, o2 = (k + 1) % 3, (k + 2) % 3
		if ov[o1] > 0.05 and ov[o2] > 0.05 and ov[k] > 0.0 then
			if math.abs(A[k * 2 + 2] - B[k * 2 + 2]) < 0.012 then return k, 1 end
			if math.abs(A[k * 2 + 1] - B[k * 2 + 1]) < 0.012 and not (k == 1 and A[3] < 0.6) then return k, -1 end
		end
	end
	return nil
end
local function growPart(p, k, sgn, d)
	local c = p.CFrame
	local axes = { c.RightVector, c.UpVector, c.LookVector }
	for j = 1, 3 do
		local v = axes[j]
		local comp = (k == 0 and v.X) or (k == 1 and v.Y) or v.Z
		if math.abs(comp) > 0.999 then
			local s = p.Size
			p.Size = Vector3.new(j == 1 and s.X + d or s.X, j == 2 and s.Y + d or s.Y, j == 3 and s.Z + d or s.Z)
			p.CFrame = p.CFrame + Vector3.new(k == 0 and sgn * d / 2 or 0, k == 1 and sgn * d / 2 or 0, k == 2 and sgn * d / 2 or 0)
			return true
		end
	end
	return false
end
local function zfightScan(fix)
	local items = collectBoxes(pilote)
	local pairsFound, names, fixed = 0, {}, 0
	scanPairs(items, function(a, b)
		local k, sgn = zfightPair(a, b)
		if not k then return end
		if colDiff(a.p.Color, b.p.Color) < 0.02 and a.p.Material == b.p.Material then return end
		pairsFound += 1
		if #names < 10 then table.insert(names, a.p.Name .. " <> " .. b.p.Name) end
		if fix then
			local small = a.v <= b.v and a or b
			if not isProtected(small.p) then
				if growPart(small.p, k, sgn, 0.03) then fixed += 1 end
			else
				local big = small == a and b or a
				if not isProtected(big.p) and growPart(big.p, k, sgn, 0.03) then fixed += 1 end
			end
		end
	end)
	return pairsFound, names, fixed, #items
end
local function nonGlassParts()
	local t = {}
	for _, d in pilote:GetDescendants() do
		if d:IsA("BasePart") and not isGlass(d) then table.insert(t, d) end
	end
	return t
end
local STREET_ORIGINS = {}
for _, oz in { 92, 70, 30, 0, -30, -60, -92 } do
	for ox = -45, 45, 15 do table.insert(STREET_ORIGINS, Vector3.new(3167 + ox, math.abs(oz) < 90 and 5.4 or 5.8, oz)) end
end
local opP = OverlapParams.new()
opP.FilterType = Enum.RaycastFilterType.Include
opP.FilterDescendantsInstances = { pilote }

local rng = Random.new(3014)

-- ---------------------------------------------------------------- 1. retrait des anciennes plaques
local nOld = { langue = 0, tache = 0, tassee = 0, trace = 0, mots = 0 }
local transF = pilote:FindFirstChild("Transition")
if transF then
	for _, p in transF:GetChildren() do
		if p:IsA("BasePart") then
			local n = p.Name
			if n:sub(1, 12) == "Langue_Sable" then p:Destroy(); nOld.langue += 1
			elseif n:sub(1, 11) == "Neige_Tache" then p:Destroy(); nOld.tache += 1
			elseif n:sub(1, 12) == "Neige_Tassee" then p:Destroy(); nOld.tassee += 1 end
		end
	end
end
local detF = pilote.Z3_Rue:FindFirstChild("Rue") and pilote.Z3_Rue.Rue:FindFirstChild("Details")
if detF then
	for _, p in detF:GetChildren() do
		if p:IsA("BasePart") and p.Name:match("^Trace_%d+_%-?%d+$") then p:Destroy(); nOld.trace += 1 end
	end
end
local oldMots = R09:FindFirstChild("Textes_Sol")
if oldMots then
	for _, p in oldMots:GetChildren() do p:Destroy(); nOld.mots += 1 end
end
note(("1. anciennes pieces retirees (dans la sauvegarde) : %d Langue_Sable, %d Neige_Tache, %d Neige_Tassee, %d Trace_* de la chaussee, %d pieces de mots peints."):format(nOld.langue, nOld.tache, nOld.tassee, nOld.trace, nOld.mots))

-- ---------------------------------------------------------------- 2. chaussee : neige tassee a tenons
-- dalles de 23,3 x 20,6 (joint 0,4), dessus a 0,095 (sous les marquages, qui commencent a 0,10), dessous au ras du sol de neige (y 0) ; trois tons bleutes, plus soutenus que les trottoirs
local zA, zB = -63, 63
local ROWS_N, COLS_N = 6, 12
local rowH = (zB - zA) / ROWS_N
local colW = (ROUTE_X1 - ROUTE_X0) / COLS_N
local TONS = { "A3B4DF", "98AAD8", "ABBCE4" }
local nRoute, nRouteSkip = 0, 0
for j = 0, COLS_N - 1 do
	for i = 0, ROWS_N - 1 do
		local skipP = (j == 0 and 0.5) or (j == 1 and 0.18) or 0
		if rng:NextNumber() < skipP then
			nRouteSkip += 1
		else
			local x0 = ROUTE_X0 + j * colW + 0.2
			local x1 = ROUTE_X0 + (j + 1) * colW - 0.2
			if j == 0 then x0 += rng:NextNumber(0, 11) elseif j == 1 then x0 += rng:NextNumber(0, 3) end
			local z0 = zA + i * rowH + 0.2
			local z1 = zA + (i + 1) * rowH - 0.2
			local ton = TONS[(i * 7 + j * 13 + 3) % 3 + 1]
			mk(fRoute, ("Neige_Route_%02d_%d"):format(j + 1, i + 1), Vector3.new(x1 - x0, 0.095, z1 - z0), CFrame.new((x0 + x1) / 2, 0.0475, (z0 + z1) / 2), ton, "T")
			nRoute += 1
		end
	end
end
note(("2. chaussee : %d dalles de neige tassee a tenons (x %d a %d, |z| <= 63, tons %s), %d emplacements laisses vides au bord d'entree (bord irregulier) ; Neige_Tassee_* remplacees."):format(
	nRoute, ROUTE_X0, ROUTE_X1, table.concat(TONS, "/"), nRouteSkip))

-- ---------------------------------------------------------------- 3. transition douce sable -> neige : disques a hauteurs distinctes
-- La plateau de sable de la zone 2 finit a x 3030 (MAP-003). Avant 3030 : taches de neige sur le sable. Apres : langues et grains de sable sur la neige, jusqu'a x 3048 au plus.
-- Le damier d'entree (x 3032,4 a 3038,8) n'est jamais recouvert : les langues commencent a 3039,2.
local function ellExt(rx, rz, yawDeg)
	local c, s = math.cos(math.rad(yawDeg)), math.sin(math.rad(yawDeg))
	-- demi-etendue du rectangle englobant (plus grande que celle de l'ellipse : marge de securite, et c'est ce que mesure zone3_08)
	return rx * math.abs(c) + rz * math.abs(s), rx * math.abs(s) + rz * math.abs(c)
end
local discs = {}   -- tous les disques poses : { cx, cz, Rb, top, name }
local function disc(parent, name, cx, cz, rx, rz, yawDeg, top, col, mat)
	local th = 0.04
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = Enum.PartType.Cylinder
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = Vector3.new(th, rx * 2, rz * 2)
	p.CFrame = CFrame.new(cx, top - th / 2, cz) * CFrame.Angles(0, math.rad(yawDeg), 0) * CFrame.Angles(0, 0, math.pi / 2)
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = true
	p.CastShadow = false
	paint(p, col, mat)
	p.Parent = parent
	NEW += 1
	return p
end
-- spec : n, xfun(u), x0, x1, zmax, rx{a,b}, rz{a,b}, yaw, base (dessus du premier niveau), levels, cols, mat, prefix ; placed : liste partagee entre appels de meme famille
local function scatter(spec, placed)
	local made, tries = 0, 0
	while made < spec.n and tries < spec.n * 80 do
		tries += 1
		local cx = spec.xfun(rng:NextNumber())
		local cz = rng:NextNumber(-spec.zmax, spec.zmax)
		local rx = rng:NextNumber(spec.rx[1], spec.rx[2])
		local rz = rng:NextNumber(spec.rz[1], spec.rz[2])
		local yaw = rng:NextNumber(-spec.yaw, spec.yaw)
		local hx, hz = ellExt(rx, rz, yaw)
		if cx - hx >= spec.x0 and cx + hx <= spec.x1 and math.abs(cz) + hz <= spec.zmax then
			local ok = true
			local used = {}
			local Rb = math.max(rx, rz)
			for _, q in placed do
				local d = math.sqrt((cx - q.cx) ^ 2 + (cz - q.cz) ^ 2)
				if d < 0.45 * math.min(Rb, q.Rb) then ok = false; break end
				if d < Rb + q.Rb then used[q.lvl] = true end
			end
			if ok then
				local lvl
				local k0 = rng:NextInteger(0, spec.levels - 1)
				for k = 0, spec.levels - 1 do
					local kk2 = (k0 + k) % spec.levels
					if not used[kk2] then lvl = kk2; break end
				end
				if lvl then
					local top = spec.base + 0.02 * lvl
					local col = spec.cols[rng:NextInteger(1, #spec.cols)]
					local nmx = ("%s_%02d"):format(spec.prefix, #discs + 1)
					disc(fTrans, nmx, cx, cz, rx, rz, yaw, top, col, spec.mat)
					table.insert(placed, { cx = cx, cz = cz, Rb = Rb, lvl = lvl })
					table.insert(discs, { cx = cx, cz = cz, Rb = Rb, top = top, name = nmx, hx = hx })
					made += 1
				end
			end
		end
	end
	return made
end
local SABLE_COLS = { "E3C27A", "E7C77E", "F3D9A0", "D9B56C", "EBCB86" }
local NEIGE_COLS = { "E4ECF8", "DCE6F6", "D3DFF2", "EAF0FA" }
local placedSable, placedNeige = {}, {}
local nLangue = scatter({ n = 22, xfun = function(u) return 3040.4 + 6.8 * u end, x0 = 3039.2, x1 = SABLE_X_MAX, zmax = 63, rx = { 1.8, 3.2 }, rz = { 1.8, 4.6 }, yaw = 40,
	base = 0.115, levels = 10, cols = SABLE_COLS, mat = "D", prefix = "Langue_Sable" }, placedSable)
local nGrain = scatter({ n = 22, xfun = function(u) return 3039.6 + 8.2 * u end, x0 = 3039.2, x1 = SABLE_X_MAX, zmax = 63, rx = { 0.7, 1.6 }, rz = { 0.7, 1.6 }, yaw = 90,
	base = 0.115, levels = 10, cols = SABLE_COLS, mat = "D", prefix = "Langue_Sable" }, placedSable)
local nTache = scatter({ n = 24, xfun = function(u) return 3012 + 19 * math.sqrt(u) end, x0 = 3010.5, x1 = 3031.8, zmax = 62, rx = { 3, 6.5 }, rz = { 3, 8 }, yaw = 90,
	base = 0.07, levels = 10, cols = NEIGE_COLS, mat = "W", prefix = "Neige_Tache" }, placedNeige)
note(("3. transition douce : %d langues + %d grains de sable (x 3039,2 a %d, soit 30 studs apres l'arche, Material.Sand, hauteurs 0,115 a 0,295) et %d taches de neige sur le sable de la zone 2 (x 3010,5 a 3031,8) ; disques ronds ou ovales, jamais deux superposes au meme niveau."):format(
	nLangue, nGrain, SABLE_X_MAX, nTache))

-- ---------------------------------------------------------------- 4. traces de luge et de pneus en bandes sur la chaussee
local PLAQUES = {
	{ name = "Slow", text = "SLOW", cx = 3134, cz = -28, D = 12, L = 32 },
	{ name = "Village", text = "VILLAGE", cx = 3092, cz = 27, D = 12, L = 46 },
}
local EXCL = {
	{ 3157, 3177, -64, 64 },       -- passage pieton
	{ 3070, 3320, -1.8, 1.8 },     -- tirets de l'axe
	{ 3076, 3316, 50.8, 53.4 },    -- bords de voie
	{ 3076, 3316, -53.4, -50.8 },
	{ 3109, 3119, 11, 21 },        -- egouts
	{ 3217, 3227, -23, -13 },
	{ 3273, 3283, 25, 35 },
}
for _, pl in PLAQUES do
	table.insert(EXCL, { pl.cx - pl.D / 2 - 4.1, pl.cx + pl.D / 2 + 4.1, pl.cz - pl.L / 2 - 4.1, pl.cz + pl.L / 2 + 4.1 })
end
local nTrace, nTraceSkip = 0, 0
local function traceSet(spec)
	local rail
	if spec.kind == "luge" then rail = { w = 0.55, gap = 1.6, col = "8FA2D6" } else rail = { w = 1.1, gap = 2.8, col = "7F93CC" } end
	local a1, a2 = math.rad(spec.a), math.rad(spec.a + spec.da)
	local l1, l2 = spec.len * 0.55, spec.len * 0.45
	local d1 = Vector3.new(math.cos(a1), 0, math.sin(a1))
	local d2 = Vector3.new(math.cos(a2), 0, math.sin(a2))
	local sx, sz = spec.x0, spec.z0
	local mx, mz = sx + d1.X * l1, sz + d1.Z * l1
	local ex, ez = mx + d2.X * l2, mz + d2.Z * l2
	local pad = rail.gap / 2 + rail.w / 2 + 0.3
	local bx0, bx1 = math.min(sx, mx, ex) - pad, math.max(sx, mx, ex) + pad
	local bz0, bz1 = math.min(sz, mz, ez) - pad, math.max(sz, mz, ez) + pad
	local bad = bz0 < -62 or bz1 > 62
	for _, r in EXCL do
		if bx1 > r[1] and bx0 < r[2] and bz1 > r[3] and bz0 < r[4] then bad = true end
	end
	if bad then nTraceSkip += 1; return end
	for seg = 1, 2 do
		local px, pz = (seg == 1) and sx or mx, (seg == 1) and sz or mz
		local d = (seg == 1) and d1 or d2
		local l = (seg == 1) and l1 or l2
		local perp = Vector3.new(-d.Z, 0, d.X)
		for _, r in { -1, 1 } do
			local c = Vector3.new(px + d.X * l / 2, 0.105, pz + d.Z * l / 2) + perp * (r * rail.gap / 2)
			mk(fTraces, ("Trace_%s_%02d_%d_%s"):format(spec.kind == "luge" and "Luge" or "Pneu", nTrace + 1, seg, r < 0 and "G" or "D"),
				Vector3.new(l, 0.02, rail.w), CFrame.fromMatrix(c, d, Vector3.yAxis, perp), rail.col, "S")
		end
	end
	nTrace += 1
end
for _, t in {
	{ kind = "luge", x0 = 3052, z0 = -40, len = 46, a = 2, da = -4 },
	{ kind = "luge", x0 = 3108, z0 = 34, len = 46, a = -1.5, da = 3 },
	{ kind = "luge", x0 = 3182, z0 = -46, len = 60, a = 1, da = -3 },
	{ kind = "luge", x0 = 3190, z0 = 22, len = 56, a = -2, da = 4 },
	{ kind = "luge", x0 = 3100, z0 = -6, len = 20, a = 1.5, da = -2 },
	{ kind = "luge", x0 = 3250, z0 = -8, len = 60, a = -1, da = 2 },
	{ kind = "luge", x0 = 3290, z0 = 40, len = 30, a = 0, da = -5 },
	{ kind = "pneu", x0 = 3182, z0 = 10, len = 56, a = 1, da = -3 },
	{ kind = "pneu", x0 = 3250, z0 = -30, len = 58, a = -1, da = 2 },
	{ kind = "pneu", x0 = 3060, z0 = -22, len = 34, a = 2, da = -3 },
	{ kind = "pneu", x0 = 3290, z0 = -48, len = 28, a = 0, da = 2 },
	{ kind = "pneu", x0 = 3120, z0 = 56, len = 40, a = 0.5, da = -2 },
	{ kind = "pneu", x0 = 3200, z0 = -56, len = 50, a = -0.5, da = 1 },
	{ kind = "pneu", x0 = 3068, z0 = 14, len = 14, a = 3, da = -4 },
} do traceSet(t) end
note(("4. traces : %d jeux de traces (luge : 2 patins de 0,55 ; pneus : 2 bandes de 1,1), en deux segments qui se coudent, hauteur 0,115 ; %d ecartes (passage pieton, axe, egouts, mots peints)."):format(nTrace, nTraceSkip))

-- ---------------------------------------------------------------- 5. trottoirs : comble les trous des anciennes plaques de sable
local opObst = OverlapParams.new()
opObst.FilterType = Enum.RaycastFilterType.Include
local berges = pilote.Z3_Rue:FindFirstChild("Rue") and pilote.Z3_Rue.Rue:FindFirstChild("Berges")
local obstRoots = { pilote.Z3_Decor, pilote.Z3_Facades, pilote.GAB_Magasin_Nord, pilote.GAB_Magasin_Sud }
for _, nmf in { "Mobilier", "Congeres", "Traces" } do
	if R09:FindFirstChild(nmf) then table.insert(obstRoots, R09[nmf]) end
end
if berges then table.insert(obstRoots, berges) end
opObst.FilterDescendantsInstances = obstRoots
local opDal = OverlapParams.new()
opDal.FilterType = Enum.RaycastFilterType.Include
opDal.FilterDescendantsInstances = { R09:FindFirstChild("Sol_Dalles") or R09, fDalles }
local ROWS = { { 68.4, 81.4 }, { 82.0, 95.0 }, { 95.6, 108.6 }, { 109.2, 118.6 } }
local nFill, nFillSkip = 0, 0
for _, s in { 1, -1 } do
	for r, row in ROWS do
		for ix = 0, 18 do
			local cx = 3038 + 15 * ix
			local sx = 14.4
			local cz = s * (row[1] + row[2]) / 2
			local sz = row[2] - row[1]
			local deja = #workspace:GetPartBoundsInBox(CFrame.new(cx, 0.15, cz), Vector3.new(sx - 0.4, 0.1, sz - 0.4), opDal) > 0
			if not deja then
				if #workspace:GetPartBoundsInBox(CFrame.new(cx, 0.3, cz), Vector3.new(sx, 0.5, sz), opObst) > 0 then
					nFillSkip += 1
				else
					local ton = ((ix + r + (s > 0 and 0 or 1)) % 2 == 0) and DALLE_A or DALLE_B
					mk(fDalles, ("Neige_Dalle_F%03d"):format(nFill + 1), Vector3.new(sx, 0.2, sz), CFrame.new(cx, 0.15, cz), ton, "T")
					nFill += 1
				end
			end
		end
	end
end
note(("5. trottoirs : %d dalles a tenons ajoutees dans les trous des anciennes plaques de sable (%d emplacements laisses : decor, mobilier, berges)."):format(nFill, nFillSkip))

-- ---------------------------------------------------------------- 6. mots peints SLOW et VILLAGE : a l'endroit pour le joueur qui arrive de la zone 2
-- Sur la face Top d'une piece, le texte se lit le long de la direction de regard locale (LookVector) et son haut pointe vers -RightVector (verifie sur les captures g, h, i du tour 1 :
-- avec un lacet de -90 degres le texte courait vers +X, haut des lettres vers -Z). Ici lacet de 180 degres : texte vers +Z (en travers de la marche, de gauche a droite pour qui marche vers +X),
-- haut des lettres vers +X, bas des lettres du cote du joueur. La plaque est longue (L) le long de Z : la toile du SurfaceGui fait L x D studs, 10 pixels par stud.
local function mot(pl)
	local rot = CFrame.Angles(0, math.pi, 0)
	local function at(y) return CFrame.new(pl.cx, y, pl.cz) * rot end
	-- couches (dessus) : plaque sombre 0,17, bord clair 0,20, fond sombre 0,23, texte 0,26 ; chaque face est a 0,03 au moins des autres ; dessous de la plaque : 0,095 (dessus des dalles de chaussee)
	mk(fTxt, "Plaque_" .. pl.name, Vector3.new(pl.D + 2.2, 0.075, pl.L + 2.2), at(0.1325), "1B2A4A", "S")
	mk(fTxt, "Plaque_Bord_" .. pl.name, Vector3.new(pl.D + 1.2, 0.03, pl.L + 1.2), at(0.185), "F4F6FA", "S")
	mk(fTxt, "Plaque_Fond_" .. pl.name, Vector3.new(pl.D + 0.2, 0.03, pl.L + 0.2), at(0.215), "1B2A4A", "S")
	local tp = mk(fTxt, "Texte_" .. pl.name, Vector3.new(pl.D, 0.03, pl.L), at(0.245), "F4F6FA", "S", { tr = 1, query = false })
	local g = Instance.new("SurfaceGui")
	g.Name = "Gui_Top"; g.Face = Enum.NormalId.Top
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 10; g.LightInfluence = 0.3; g.MaxDistance = 700
	g.Parent = tp
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.AnchorPoint = Vector2.new(0.5, 0.5); l.Position = UDim2.fromScale(0.5, 0.5); l.Size = UDim2.fromScale(0.94, 0.88)
	l.Text = pl.text; l.TextScaled = true; l.TextWrapped = true
	l.Font = Enum.Font.GothamBlack; l.TextColor3 = hex("F4F6FA")
	l.Parent = g
end
for _, pl in PLAQUES do mot(pl) end
note("6. mots peints : SLOW 32 x 12 et VILLAGE 46 x 12 studs (avant 20 x 8,5 et 34 x 8,5), blanc sur plaque bleu nuit a bord clair, 10 pixels par stud, lacet 180 degres : texte en travers de la marche, haut des lettres vers +X.")

-- ---------------------------------------------------------------- 7. haut des vitrines : mur prolonge, ton plus soutenu, dessus des etageres garni
-- La paroi (Int_Paroi) s'arrete a h 30,6 et la fenetre monte a 35,04 : au-dessus on voyait la grande salle claire. Le mur RepIn2_MurHaut (v 11,9 a 13,0) monte de 30,4/30,5 a 36,4.
local nInt = {}
for _, st in STORES do
	local s, kind, int = st.s, st.kind, st.int
	local cnt = 0
	local function ib(name, u0, u1, v0, v1, h0, h1, col, m, o)
		cnt += 1
		return bx(int, "RepIn2_" .. name, s, u0, u1, v0, v1, h0, h1, col, m, o)
	end
	local function item(tag, uc, list)
		for q, r in list do
			ib(("%s_%d"):format(tag, q), uc + r[1], uc + r[2], r[3], r[4], r[5], r[6], r[7], r[8])
		end
	end
	-- tons plus soutenus pour les aplats clairs du mur (le verre teinte les clairs en blanc bleute)
	if kind == "A" then
		for i = 1, 11, 2 do
			local c = int:FindFirstChild("RepIn_MurRaie" .. i)
			if c then c.Color = hex("D6BE86") end
		end
		ib("MurHaut", -52.3, 52.3, 11.9, 13.0, 30.4, 36.4, "0E5A3A", "T")
		ib("Plafond", -52.3, 52.3, 1.6, 11.9, 35.04, 36.0, "0A3F2A", "T")
		ib("HautRuban", -52.3, 52.3, 11.6, 11.9, 31.0, 31.8, "C8281F", "S")
		for i = 0, 10 do
			local u = -45 + i * 9
			ib("HautEtoileH" .. i, u - 1.4, u + 1.4, 11.45, 11.9, 33.4, 34.2, "C39443", "S")
			ib("HautEtoileV" .. i, u - 0.4, u + 0.4, 11.4, 11.9, 32.6, 35.0, "C39443", "S")
		end
		-- soldat de bois
		item("Soldat", -42, {
			{ -1.1, -0.1, 8.2, 9.4, 29.0, 30.8, "1F43A3" }, { 0.1, 1.1, 8.2, 9.4, 29.0, 30.8, "1F43A3" },
			{ -1.2, 1.2, 8.0, 9.6, 30.8, 33.6, "C8281F" }, { -1.25, 1.25, 7.95, 9.65, 31.9, 32.3, "C39443", "S" },
			{ -1.9, -1.2, 8.3, 9.3, 31.0, 33.2, "C8281F" }, { 1.2, 1.9, 8.3, 9.3, 31.0, 33.2, "C8281F" },
			{ -0.7, 0.7, 8.3, 9.3, 33.6, 34.5, "E6BE9A", "S" }, { -0.85, 0.85, 8.2, 9.4, 34.5, 35.0, "22252C", "S" },
		})
		-- tambour
		item("Tambour", -24, {
			{ -2.2, 2.2, 7.2, 11.0, 29.05, 32.2, "C8281F", "T" },
			{ -2.3, 2.3, 7.1, 11.1, 29.0, 29.4, "C39443", "S" }, { -2.3, 2.3, 7.1, 11.1, 31.6, 32.0, "C39443", "S" },
			{ -1.9, 1.9, 7.5, 10.7, 32.2, 32.4, "EFE3C2", "S" },
			{ -1.2, -0.7, 8.4, 9.0, 32.4, 34.2, "8A5A3B", "S" }, { 0.7, 1.2, 9.0, 9.6, 32.4, 34.0, "8A5A3B", "S" },
		})
		-- renne en peluche
		item("Renne", 22.5, {
			{ -2.4, 2.4, 7.0, 10.6, 29.0, 31.8, "8A5A3B", "T" },
			{ -1.3, 1.3, 6.6, 8.6, 31.8, 34.2, "8A5A3B", "T" },
			{ -1.5, 1.5, 6.8, 8.8, 31.7, 32.4, "C8281F", "S" },
			{ -0.35, 0.35, 6.1, 6.6, 32.6, 33.1, "DD2A1F", "S" },
			{ -0.9, -0.5, 6.45, 6.6, 33.2, 33.7, "22252C", "S" }, { 0.5, 0.9, 6.45, 6.6, 33.2, 33.7, "22252C", "S" },
			{ -1.6, -1.1, 7.2, 7.9, 34.2, 35.0, "C98F5A", "S" }, { 1.1, 1.6, 7.2, 7.9, 34.2, 35.0, "C98F5A", "S" },
		})
		-- cubes ABC
		item("Cubes", 42.5, {
			{ -2.0, 0.0, 7.2, 9.2, 29.0, 31.0, "C8281F", "T" }, { 0.1, 2.1, 7.4, 9.4, 29.0, 31.0, "2A6FE0", "T" },
			{ -1.0, 1.0, 7.5, 9.3, 31.0, 33.0, "EFAF1E", "T" },
			{ -1.4, -0.6, 7.05, 7.2, 29.6, 30.4, "F2E9C9", "S" }, { 0.7, 1.5, 7.25, 7.4, 29.6, 30.4, "F2E9C9", "S" }, { -0.4, 0.4, 7.35, 7.5, 31.6, 32.4, "F2E9C9", "S" },
		})
		-- boule a neige : socle opaque, globe leger (transparence 0,4), sapin dedans
		item("Globe", 4.5, {
			{ -2.0, 2.0, 7.0, 10.8, 29.0, 30.2, "C39443", "T" },
			{ -0.5, 0.5, 8.4, 9.4, 30.2, 30.9, "5E3B26", "S" }, { -1.4, 1.4, 7.9, 9.9, 30.9, 32.0, "085A36", "S" }, { -0.9, 0.9, 8.2, 9.6, 32.0, 33.1, "0B8E43", "S" },
			{ -0.4, 0.4, 8.6, 9.2, 33.1, 33.6, "F4F6FA", "S" },
		})
		local ball = mk(int, "RepIn2_Globe_Verre", Vector3.new(4.4, 4.4, 4.4), CFrame.new(XC + 4.5, 32.4, s * (ZF + 8.9)), "BFE6FF", "S", { ball = true, tr = 0.4 })
		cnt += 1
	else
		for _, nmx in { "RepIn_MurPlaque" } do
			local c = int:FindFirstChild(nmx)
			if c then c.Color = hex("C9B488") end
		end
		ib("MurHaut", -52.3, 52.3, 11.9, 13.0, 30.5, 36.4, "14337F", "T")
		ib("Plafond", -52.3, 52.3, 1.6, 11.9, 35.04, 36.0, "0F2557", "T")
		ib("HautFilet", -52.3, 52.3, 11.6, 11.9, 31.0, 31.5, "C39443", "S")
		for i = 0, 11 do
			local u = -46.2 + i * 8.4
			ib("HautCase" .. i, u - 3.0, u + 3.0, 11.5, 11.9, 32.0, 35.0, "D8C597", "T")
			ib("HautCaseF" .. i, u - 2.4, u + 2.4, 11.3, 11.5, 32.5, 34.5, "1B2A4A", "T")
			if i % 2 == 0 then ib("HautTimbre" .. i, u - 1.0, u + 1.0, 11.1, 11.3, 33.0, 33.9, "C8281F", "S") end
		end
		-- sacs postaux (deux)
		for q, uc in { -42.5, 42 } do
			item("Sac" .. q, uc, {
				{ -1.8, 1.8, 7.0, 10.6, 29.0, 32.6, "A9B7C9", "T" },
				{ -0.9, 0.9, 8.2, 9.4, 32.6, 33.8, "A9B7C9", "T" },
				{ -1.3, 1.3, 7.8, 9.8, 33.8, 34.4, "8E9BB0", "S" },
				{ -1.1, 1.1, 8.0, 9.6, 32.8, 33.2, "8A5A3B", "S" },
				{ -0.9, 0.9, 6.85, 7.0, 30.4, 31.8, "F2E9C9", "S" },
			})
		end
		-- liasse de lettres
		item("Lettres", -23, {
			{ -3.0, 3.0, 7.0, 10.2, 29.0, 30.6, "EFE3C2", "T" }, { -2.8, 2.8, 7.2, 10.0, 30.6, 31.8, "DDE8F6", "T" },
			{ -0.5, 0.5, 6.9, 10.3, 29.05, 31.9, "C8281F", "S" }, { 1.0, 2.4, 6.9, 7.0, 29.4, 30.4, "1F43A3", "S" },
		})
		-- pile de colis
		item("Colis", 1, {
			{ -3.0, 3.0, 6.8, 10.8, 29.0, 32.0, "C98F5A", "T" }, { -2.2, 2.2, 7.3, 10.3, 32.0, 34.0, "B87D48", "T" },
			{ -0.4, 0.4, 6.7, 10.9, 29.05, 32.05, "22252C", "S" }, { -0.35, 0.35, 7.2, 10.4, 32.05, 34.05, "22252C", "S" },
			{ 0.9, 2.4, 6.7, 6.8, 30.0, 31.4, "F2E9C9", "S" },
		})
		-- boite aux lettres miniature
		item("Boite", 25, {
			{ -0.5, 0.5, 8.2, 9.2, 29.0, 30.6, "22252C", "S" },
			{ -1.6, 1.6, 7.4, 10.0, 30.6, 33.4, "C8281F", "T" }, { -1.8, 1.8, 7.2, 10.2, 33.4, 34.0, "9B1C14", "S" },
			{ -1.0, 1.0, 7.3, 7.4, 32.2, 32.5, "1B2A4A", "S" },
		})
	end
	-- ampoules accrochees sous le plafond de vitrine, tout contre la vitre (v 2,0 a 2,8), une tous les 6,4
	local BULBS = { "FF5A4A", "FFD7A1", "47D16C", "5AA9FF" }
	for i = 0, 14 do
		local u = -44.8 + i * 6.4
		ib("Ampoule" .. i, u - 0.4, u + 0.4, 2.0, 2.8, 34.64, 35.04, BULBS[i % 4 + 1], "N")
	end
	nInt[st.label] = cnt
end
note(("7. haut des vitrines : %d pieces RepIn2_* dans l'Atelier, %d dans la Poste (mur du fond prolonge jusqu'a h 36,4 avec frise, plafond de vitrine a h 35,04 avec 15 ampoules, dessus des etageres garni dans les trous : jouets / courrier) ; aplats clairs du mur recolores (Atelier D6BE86, Poste C9B488)."):format(nInt.Atelier or 0, nInt.Poste or 0))

-- sonde : une piece d'interieur est vue si un rayon de la rue l'atteint en premier (49 origines x 7 points)
local rpV = RaycastParams.new()
rpV.FilterType = Enum.RaycastFilterType.Include
rpV.FilterDescendantsInstances = nonGlassParts()
local function sees(p)
	local c, sz = p.CFrame, p.Size
	local pts = { c.Position }
	for _, o in { Vector3.new(0.4 * sz.X, 0, 0), Vector3.new(-0.4 * sz.X, 0, 0), Vector3.new(0, 0.4 * sz.Y, 0), Vector3.new(0, -0.4 * sz.Y, 0), Vector3.new(0, 0, 0.4 * sz.Z), Vector3.new(0, 0, -0.4 * sz.Z) } do
		table.insert(pts, (c * CFrame.new(o)).Position)
	end
	for _, pt in pts do
		for _, o in STREET_ORIGINS do
			local d = pt - o
			local res = workspace:Raycast(o, d.Unit * (d.Magnitude + 0.5), rpV)
			if res and res.Instance == p then return true end
		end
	end
	return false
end
local nTestI, nCachesI, nomsCaches = 0, 0, {}
for _, st in STORES do
	for _, p in st.int:GetChildren() do
		if p:IsA("BasePart") and p.Name:sub(1, 7) == "RepIn2_" and p.Name:sub(1, 12) ~= "RepIn2_Globe" then   -- le globe est translucide : son sapin est vu a travers
			nTestI += 1
			if nTestI % 25 == 0 then task.wait() end
			if not sees(p) then
				nCachesI += 1
				if #nomsCaches < 8 then table.insert(nomsCaches, p.Name:sub(8)) end
				if RETIRER_CACHES_NOUVEAUX then p:Destroy() end
			end
		end
	end
end
note(("   pieces RepIn2_ jamais vues de la rue : %d sur %d ; %s%s."):format(nCachesI, nTestI, RETIRER_CACHES_NOUVEAUX and "retirees" or "gardees (RETIRER_CACHES_NOUVEAUX = false)",
	#nomsCaches > 0 and (" (premieres : " .. table.concat(nomsCaches, ", ") .. ")") or ""))

-- ---------------------------------------------------------------- 8. z-fighting nomme : bancs et sapin
local rueDec = pilote.Z3_Decor.Decor:FindFirstChild("Rue")
local mobF = R09:FindFirstChild("Mobilier")
local nBancFix = 0
local function fixCap(assise, dossier, cap)
	if not (assise and dossier and cap) then return false end
	local a0, a1 = assise.Position.Z - assise.Size.Z / 2, assise.Position.Z + assise.Size.Z / 2
	local d0, d1 = dossier.Position.Z - dossier.Size.Z / 2, dossier.Position.Z + dossier.Size.Z / 2
	local z0, z1
	if dossier.Position.Z < assise.Position.Z then z0, z1 = d1 + 0.1, a1 else z0, z1 = a0, d0 - 0.1 end
	if z1 - z0 < 0.3 then return false end
	cap.Size = Vector3.new(cap.Size.X, cap.Size.Y, z1 - z0)
	cap.CFrame = CFrame.new(cap.Position.X, cap.Position.Y, (z0 + z1) / 2)
	return true
end
if rueDec and mobF then
	for _, p in rueDec:GetChildren() do
		local id = p.Name:match("^Banc(%d+)_Assise$")
		if id and axisOk(p) then
			if fixCap(p, rueDec:FindFirstChild("Banc" .. id .. "_Dossier"), mobF:FindFirstChild("Neige_BancCap" .. id)) then nBancFix += 1 end
		end
	end
	-- bancs poses par la repasse : la couche de neige de l'assise ne traverse plus le dossier
	for _, f in mobF:GetChildren() do
		local id = f.Name:match("^Banc(%d+)N$")
		if id then
			if fixCap(f:FindFirstChild("BancN" .. id .. "_Assise"), f:FindFirstChild("BancN" .. id .. "_Dossier"), f:FindFirstChild("BancN" .. id .. "_NeigeA")) then nBancFix += 1 end
		end
	end
end
local nSapinFix = 0
local ph = pilote.Z3_Decor:FindFirstChild("Sapin_PointeH", true)
if ph then ph.Size = Vector3.new(3.0, ph.Size.Y, 3.0); nSapinFix += 1 end
for k = 0, 3 do
	local e = pilote.Z3_Decor:FindFirstChild("Sapin_Etoile" .. k, true)
	if e then
		e.Size = Vector3.new(e.Size.X, (k == 0) and 10.4 or e.Size.Y, 3.2 - 0.04 * k)
		-- le bras bas de la branche verticale commence a 103,6 au lieu de 103 : son dessous n'est plus au meme niveau que celui de Sapin_PointeH (cache dans la cime)
		if k == 0 then e.Position = Vector3.new(e.Position.X, 108.8, e.Position.Z) end
		nSapinFix += 1
	end
end
note(("8. z-fighting nomme : %d couches de neige de bancs recoupees (plus de face commune avec le dossier) ; sapin : Sapin_PointeH ramene a 3,0 et Sapin_Etoile0 a 3 de profondeurs 3,20 / 3,16 / 3,12 / 3,08, bras bas de Sapin_Etoile0 a 103,6 (%d pieces). Sapin_Etoile1 a 3 sont les bras tournes de l'etoile, pas des doublons."):format(nBancFix, nSapinFix))

-- ---------------------------------------------------------------- 9. pieces qui flottent
local glassList = {}
for _, d in pilote:GetDescendants() do if d:IsA("BasePart") and isGlass(d) then table.insert(glassList, d) end end
-- 9a. guirlandes de la salle du fond (IntGuirl*) : cachees de la rue -> retirees ; sinon accrochees au mur du fond par un fil
local nGuirlGone, nGuirlHung = 0, 0
for _, st in STORES do
	local fond = st.int:FindFirstChild("Int_Fond")
	local ampoules = {}
	for _, p in st.int:GetChildren() do
		if p:IsA("BasePart") and p.Name:match("^IntGuirl%d+$") then table.insert(ampoules, p) end
	end
	if #ampoules > 0 and fond then
		local vues = {}
		for _, p in ampoules do
			if sees(p) then table.insert(vues, p) else p:Destroy(); nGuirlGone += 1 end
		end
		if #vues > 0 then
			local face = fond.Position.Z - st.s * fond.Size.Z / 2
			local xmin, xmax = math.huge, -math.huge
			for _, p in vues do
				p.Position = Vector3.new(p.Position.X, p.Position.Y, face - st.s * 0.5)
				xmin = math.min(xmin, p.Position.X - 0.5); xmax = math.max(xmax, p.Position.X + 0.5)
				nGuirlHung += 1
			end
			local yTop = vues[1].Position.Y + 0.5
			mk(fAtt, "RepIn2_GuirlFil_" .. st.label, Vector3.new(xmax - xmin, 0.2, 0.25), CFrame.new((xmin + xmax) / 2, yTop + 0.1, face - st.s * 0.125), "22252C", "S")
		end
	end
end
-- 9b. couronnes d'etal : accrochees au mur du fond de l'etal (elles flottaient devant, au-dessus du comptoir)
local nEtal = 0
local etals = pilote.Z3_Decor.Decor:FindFirstChild("Etals")
if etals then
	for _, p in etals:GetChildren() do
		local pre, kind, idx = p.Name:match("^(Etal%d+_%a+)_(Cour[NP]?)(%d+)$")
		local fond = pre and etals:FindFirstChild(pre .. "_Fond")
		if fond then
			local sg = fond.Position.Z > 0 and 1 or -1
			local face = fond.Position.Z - sg * fond.Size.Z / 2
			local z
			if kind == "Cour" or kind == "CourP" then
				z = face - sg * (p.Size.Z / 2 - 0.03)
			else
				local cour = etals:FindFirstChild(pre .. "_Cour" .. idx)
				if cour then z = face - sg * (cour.Size.Z - 0.03 + p.Size.Z / 2 - 0.03) end
			end
			if z then
				p.CFrame = CFrame.new(p.Position.X, p.Position.Y, z)
				nEtal += 1
			end
		end
	end
end
-- 9c. detection de ce qui flotte encore (meme critere que zone3_09 : bas a plus de 0,4 et rien ne touche la piece) et attache
local function isFloating(d)
	if not d:IsA("BasePart") or d.Transparency >= 0.95 then return false end
	local n = d.Name
	if n:find("Guirlande") or n:find("Fil") or n:find("Lumiere") or n:find("Ampoule") or n:find("Etoile") then return false end
	local b = bounds(d)
	if b[3] < 0.4 then return false end
	local hits = workspace:GetPartBoundsInBox(d.CFrame, d.Size + Vector3.new(0.3, 0.3, 0.3), opP)
	for _, h in hits do if h ~= d then return false end end
	return true
end
local function floatScope()
	local t = {}
	for _, d in pilote.Z3_Decor:GetDescendants() do
		local a, skip = d, false
		while a and a ~= pilote do if a.Name == "Guirlandes" then skip = true end; a = a.Parent end
		if not skip then table.insert(t, d) end
	end
	for _, d in R09:GetDescendants() do table.insert(t, d) end
	for _, d in T:GetDescendants() do table.insert(t, d) end
	for _, st in STORES do for _, d in st.int:GetChildren() do table.insert(t, d) end end
	return t
end
local floatsAvant = {}
for _, d in floatScope() do if isFloating(d) then table.insert(floatsAvant, d) end end
local DIRS = { Vector3.new(0, -1, 0), Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1), Vector3.new(0, 1, 0) }
local function attach(d)
	if not axisOk(d) then return false end
	local bd = bounds(d)
	local half = Vector3.new((bd[2] - bd[1]) / 2, (bd[4] - bd[3]) / 2, (bd[6] - bd[5]) / 2)
	local ex = table.clone(glassList)
	table.insert(ex, d)
	local rpA = RaycastParams.new()
	rpA.FilterType = Enum.RaycastFilterType.Exclude
	rpA.FilterDescendantsInstances = ex
	local bestDist, bestDir, bestOrigin
	for _, dir in DIRS do
		local off = math.abs(dir.X) * half.X + math.abs(dir.Y) * half.Y + math.abs(dir.Z) * half.Z
		local origin = d.Position + dir * off
		local res = workspace:Raycast(origin + dir * 0.02, dir * 6, rpA)
		if res then
			local dist = (res.Position - origin).Magnitude
			if not bestDist or dist < bestDist then bestDist, bestDir, bestOrigin = dist, dir, origin end
		end
	end
	if not bestDist then return false end
	local t = 0.4
	local len = bestDist + 0.15
	local mid = bestOrigin + bestDir * ((bestDist + 0.05) / 2)
	local size = Vector3.new(math.abs(bestDir.X) > 0.5 and len or t, math.abs(bestDir.Y) > 0.5 and len or t, math.abs(bestDir.Z) > 0.5 and len or t)
	mk(fAtt, "Attache_" .. d.Name, size, CFrame.new(mid), "22252C", "S")
	return true
end
local nAtt, noAtt = 0, {}
for _, d in floatsAvant do
	if d.Parent and isFloating(d) then   -- une attache posee plus tot peut deja la tenir
		if attach(d) then nAtt += 1 else table.insert(noAtt, (d:GetFullName():gsub("^Workspace%._PROTO_ZONE3_NOEL%.", ""))) end
	end
end
note(("9. pieces qui flottent : %d guirlandes IntGuirl retirees (salle du fond cachee de la rue), %d accrochees au mur par un fil ; %d pieces de couronnes d'etal rapprochees du fond de l'etal ; %d pieces flottaient encore, %d recoivent une attache (barre 0,4 vers le support le plus proche, 6 studs au plus), %d sans support a portee %s."):format(
	nGuirlGone, nGuirlHung, nEtal, #floatsAvant, nAtt, #noAtt, #noAtt > 0 and ("(" .. table.concat(noAtt, " ; ", 1, math.min(6, #noAtt)) .. ")") or ""))

-- ---------------------------------------------------------------- 10. z-fighting restant, puis mesures APRES
local zfN, zfNames, zfFixed, zfItems = zfightScan(true)
local zfApres, zfApresNames = zfightScan(false)
note(("10. z-fighting : %d paire(s) trouvee(s) sur %d pieces apres les retouches, %d piece(s) decalee(s) de 0,03 ; APRES : %d paire(s) %s. Premieres : %s"):format(zfN, zfItems, zfFixed, zfApres,
	#zfApresNames > 0 and ("(" .. table.concat(zfApresNames, " ; ", 1, math.min(4, #zfApresNames)) .. ")") or "", #zfNames > 0 and table.concat(zfNames, " ; ", 1, math.min(5, #zfNames)) or "aucune"))
-- sable : rien au-dela de 30 studs apres l'arche
local sableMax, nSableTot = -math.huge, 0
for _, d in pilote:GetDescendants() do
	if d:IsA("BasePart") and d.Material == Enum.Material.Sand and not d:IsDescendantOf(pilote.GAB_Magasin_Nord) and not d:IsDescendantOf(pilote.GAB_Magasin_Sud) then
		local b = bounds(d)
		nSableTot += 1
		sableMax = math.max(sableMax, b[2])
	end
end
-- disques : deux disques qui se recouvrent ne sont jamais au meme niveau (0,012 pres)
local nMeme = 0
for i = 1, #discs - 1 do
	for j = i + 1, #discs do
		local a, b = discs[i], discs[j]
		if math.sqrt((a.cx - b.cx) ^ 2 + (a.cz - b.cz) ^ 2) < a.Rb + b.Rb and math.abs(a.top - b.top) < 0.012 then nMeme += 1 end
	end
end
note(("   sable : %d pieces de sable hors interieurs, bord est le plus loin a x %.1f (limite %.1f : arche %d + 4,3 + 30) ; disques superposes au meme niveau : %d."):format(nSableTot, sableMax, SABLE_X_MAX + 0.3, ARCHE_X, nMeme))
-- sens du texte : lecture vers +Z (LookVector), haut des lettres vers +X (-RightVector)
for _, tp in fTxt:GetChildren() do
	if tp.Name:sub(1, 6) == "Texte_" then
		local lv, rv = tp.CFrame.LookVector, tp.CFrame.RightVector
		note(("   texte %s : lecture (%.2f, %.2f, %.2f), haut des lettres (%.2f, %.2f, %.2f) -> %s"):format(tp.Name:sub(7), lv.X, lv.Y, lv.Z, -rv.X, -rv.Y, -rv.Z, (lv.Z > 0.99 and -rv.X > 0.99) and "bon sens pour qui marche vers +X" or "A REVOIR"))
	end
end
-- rayons de la rue vers les deux vitres (4 704) et 12 studs libres
local ignorePat = { "^Window$", "^WindowFractured$", "^Shard_", "^Shutter$", "^Cadre", "^Sign_B", "^Marque", "^Trace", "^Egout", "^Passant_", "^Floor$" }
local function ignored(p)
	for _, pat in ignorePat do if p.Name:match(pat) then return true end end
	local a = p.Parent
	while a and a ~= pilote do
		if a.Name == "WindowFractured" then return true end
		a = a.Parent
	end
	return false
end
local excl = {}
for _, d in pilote:GetDescendants() do if d:IsA("BasePart") and ignored(d) then table.insert(excl, d) end end
local rp2 = RaycastParams.new()
rp2.FilterType = Enum.RaycastFilterType.Exclude
rp2.FilterDescendantsInstances = excl
local tot, bad, bnames = 0, 0, {}
local hxw = 76.97 / 2 - 1.0
for _, s in { 1, -1 } do
	for _, o in STREET_ORIGINS do
		for i = 0, 11 do
			for j = 0, 3 do
				local t = Vector3.new(XC - hxw + 2 * hxw * i / 11, 1.84 + (34 - 1.6) * j / 3, s * 120.375)
				local d = t - o
				tot += 1
				local res = workspace:Raycast(o, d.Unit * (d.Magnitude - 0.05), rp2)
				if res then bad += 1; if #bnames < 6 then table.insert(bnames, res.Instance:GetFullName()) end end
			end
		end
	end
end
note(("   rayons de la rue vers les deux vitres : %d lances, %d arrete(s) %s"):format(tot, bad, #bnames > 0 and ("(" .. table.concat(bnames, " ; ") .. ")") or ""))
for _, s in { 1, -1 } do
	local found = {}
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(XC, 17.65, s * 113.9), Vector3.new(76.6, 34.7, 11.8), opP) do
		if not ignored(p) and p.Name:sub(1, 5) ~= "Neige" and p.Transparency < 0.95 then table.insert(found, p:GetFullName()) end
	end
	note(("   12 studs devant la vitre %s : %d objet(s) %s"):format(s == 1 and "nord (Atelier)" or "sud (Poste)", #found, table.concat(found, " ; ", 1, math.min(#found, 4))))
end
-- haut des vitrines : ou finissent les rayons vers les rangees h 31,5 / 33,2 / 34,6 (attendu : le mur RepIn_ / RepIn2_, jamais la paroi pale ni le ciel)
local rpH = RaycastParams.new()
rpH.FilterType = Enum.RaycastFilterType.Include
rpH.FilterDescendantsInstances = nonGlassParts()
for _, st in STORES do
	local tally, tot2, ciel, autres = {}, 0, 0, 0
	for _, o in STREET_ORIGINS do
		for i = 0, 11 do
			for _, hh in { 31.5, 33.2, 34.6 } do
				local t = Vector3.new(XC - hxw + 2 * hxw * i / 11, hh, st.s * 120.375)
				local d = t - o
				tot2 += 1
				local res = workspace:Raycast(o, d.Unit * 700, rpH)
				if not res then ciel += 1
				else
					local g = res.Instance.Name:gsub("%d+", "#")
					tally[g] = (tally[g] or 0) + 1
					if res.Instance.Name:sub(1, 4) == "Int_" then autres += 1 end
				end
			end
		end
	end
	local top = {}
	for g, n in tally do table.insert(top, { g, n }) end
	table.sort(top, function(a, b) return a[2] > b[2] end)
	local parts = {}
	for i = 1, math.min(6, #top) do table.insert(parts, ("%s %d"):format(top[i][1], top[i][2])) end
	note(("   haut de la vitrine %s : %d rayons, %d dans le ciel, %d qui finissent sur la salle claire (Int_*, attendu 0) ; arrivees : %s"):format(st.label, tot2, ciel, autres, table.concat(parts, ", ")))
end
-- pieces qui flottent apres
local floatsApres, flotNames = 0, {}
for _, d in floatScope() do
	if isFloating(d) then floatsApres += 1; if #flotNames < 6 then table.insert(flotNames, d.Name) end end
end
note(("   pieces qui flottent APRES : %d %s"):format(floatsApres, #flotNames > 0 and ("(" .. table.concat(flotNames, " ; ") .. ")") or ""))
-- budget et interdits
local partsApres = countParts()
local gui, lights, emit, scr, hl, tg = 0, 0, 0, 0, 0, 0
local CollectionService = game:GetService("CollectionService")
for _, d in pilote:GetDescendants() do
	if d:IsA("SurfaceGui") then gui += 1 end
	if d:IsA("PointLight") then lights += 1 end
	if d:IsA("ParticleEmitter") then emit += 1 end
	if d:IsA("LuaSourceContainer") then scr += 1 end
	if d:IsA("Highlight") then hl += 1 end
	if #CollectionService:GetTags(d) > 0 then tg += 1 end
end
note(("   budget : %d pieces avant, %d apres (+%d posees par ce script) ; %d SurfaceGui, %d PointLight, %d ParticleEmitter ; %d script, %d Highlight, %d tag."):format(partsAvant, partsApres, NEW, gui, lights, emit, scr, hl, tg))
CS:SetWaypoint("zone3_10 fin")
note("[Z3 10] fait. Relancer zone3_08_controles.luau (attendu : 0 rayon arrete, 0 z-fighting, 0 piece qui flotte, 0 piece en double, sable a x <= 3048,3), puis refaire les captures dans Zone3_noel/repasse2_dev/.")
return fin()
