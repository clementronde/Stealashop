-- map009_19_palmiers_mesh.luau — MAP-009, cinquieme passe : les 19 palmiers de la plage de la zone 2 refaits en VRAIS MAILLAGES.
-- Retour de Clement (09/12) : « j'ai l'impression que les feuilles de palmier sont buggees ». Les palmes etaient 3 WedgeParts separes
-- (eclats pointus, trous), le tronc des cylindres en marches. Les palmiers sont maintenant modelises dans Blender d'apres la reference de Clement
-- (palmiers « pate a modeler » : tronc en segments renfles, couronne de 8 feuilles larges et epaisses qui retombent), un FBX :
--   StealAShop-Art/Env/Zone2_Palmiers/ENV_Zone2_Palmiers.fbx  (3 Empty : ENV_Zone2_Palmier_A droit, _B courbe, _C tres penche ;
--   chacun 3 maillages : Trunk_<v>, Leaves_<v>, Coconuts_<v> ; 1 136 / 1 056 / 1 136 triangles ; aucune texture).
-- A LANCER APRES QUE CLEMENT A IMPORTE LE FBX (Importateur 3D, reglages par defaut) : le modele arrive dans Workspace sous le nom
-- « ENV_Zone2_Palmiers » (ou deja range dans ServerStorage/Assets/Env/Zone2_Palmiers : le script cherche aux deux endroits).
--
-- Ce que fait le script (tout dans _PROTO_ZONE2_PIRATE_V6/Decor_Plage, Decor_Plage_V2, Decor_Plage_V3, rien d'autre) :
--   1. releve les 19 palmiers (reperes par Palmier_Tronc1 et Palmier_Cime, groupes par l'ordre de creation dans leur dossier) : pied, sommet du tronc,
--      hauteur, sens et rapport de la pente (distance horizontale pied-sommet / hauteur) ;
--   2. choisit une variante, de facon FIXE, d'apres le rapport de pente : la plus proche de A 0,12 (droit), B 0,208 (courbe), C 0,30 (tres penche) ;
--   3. calibre le modele importe SANS se fier a son pivot ni a ses axes (le pied et le sens de la pente sont retrouves par les boites des trois
--      maillages), pose une copie au meme pied, a la meme hauteur (Model:ScaleTo), dans le meme sens de pente (rotation autour de Y) ;
--   4. range le modele importe dans ServerStorage/Assets/Env/Zone2_Palmiers (gabarits A, B, C) ;
--   5. sauvegarde les 19 anciens palmiers dans ServerStorage/MapBackups/2026-12-09_MAP009_palmiers_mesh (un dossier par palmier, ses pieces clonees
--      avec leur position ; attribut Dossier = chemin du dossier d'origine : on peut tout remettre) ;
--   6. detruit les anciennes pieces et pose les 19 Model « Palmier_Mesh_<variante>_<nn> » (Trunk, Leaves, Coconuts) dans le meme dossier que l'ancien.
-- Couleurs : tronc brun rouille, feuilles vert franc, noix brunes (Color de la MeshPart ; SmoothPlastic, aucune variante : pas de tenons).
-- Reglages : Anchored, CanCollide, CanTouch et CastShadow coupes, CollisionFidelity = Box, aucun Script, aucun Highlight.
-- Controles AVANT d'ecrire (rien n'est touche si l'un echoue) : 19 palmiers trouves, calibrage des 3 gabarits, groupes coherents, voie de course |z| >= 20
-- libre et |z| <= 90,5 pour la boite de chaque palmier (la couronne est reduite par pas de 7 % si elle depasse, 6 fois au plus, sinon arret).
--
-- Garde DEV par PlaceId ; attribut MAP009_Z2_PALMIERS_MESH sur le pilote contre un second passage ; ChangeHistoryService ; compte rendu imprime.
-- DRY_RUN = true : fait tous les controles et affiche le plan, n'ecrit rien dans la place.
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE2_PIRATE_V6"
local ATTR = "MAP009_Z2_PALMIERS_MESH"
local BACKUP = "2026-12-09_MAP009_palmiers_mesh"
local DRY_RUN = false
local EXPECTED_PALMS = 19             -- releve du 09/12 : 3 + 3 + 3 + 1 (V2) et 3 + 3 + 3 (V3)
local SINK = 0.04                     -- le pied entre de 4 centiemes dans le sable (le bas du tronc est plat, pas de socle)
local ZMAX = 90.5                     -- le decor ne depasse jamais |z| = 90,5
local LANE_Z = 20                     -- voie de course libre
local MODEL_PREFIX = "ENV_Zone2_Palmier_"

local TRUNK_COLOR = Color3.fromRGB(176, 98, 52)
local LEAF_COLOR = Color3.fromRGB(64, 200, 80)
local NUT_COLOR = Color3.fromRGB(91, 53, 32)

-- Mesures faites dans Blender (ENV_Zone2_Palmiers.json), en studs, pied du tronc a l'origine, pente vers +Y :
-- ratio = decalage horizontal du sommet / hauteur du tronc ; H = hauteur du sommet du tronc ; trunkH = hauteur de la boite du maillage Trunk ;
-- footMin = distance du pied au bord de la boite du tronc, le long de la pente ; leanExt / latExt = largeur de la boite du tronc le long de la pente et de travers.
local VARIANTS = {
	A = { ratio = 0.12, H = 12.5, trunkH = 12.62, footMin = 1.1154, leanExt = 3.0555, latExt = 2.2404, tris = 1136, label = "droit" },
	B = { ratio = 0.208, H = 12.5, trunkH = 12.6416, footMin = 1.0909, leanExt = 4.0276, latExt = 2.2353, tris = 1056, label = "courbe" },
	C = { ratio = 0.3, H = 12.5, trunkH = 12.6603, footMin = 1.1321, leanExt = 5.211, latExt = 2.2161, tris = 1136, label = "tres penche" },
}
local KEYS = { "A", "B", "C" }

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end

if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 19] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
if not (pilote and pilote:FindFirstChild("Sol_Z2")) then
	note("[MAP009 19] ARRET : pilote de la zone 2 incomplet. Rien n'a ete touche.")
	return fin()
end
if pilote:GetAttribute(ATTR) then
	note("[MAP009 19] deja fait (attribut " .. ATTR .. ") : rien a faire. Pour rejouer : restaurer la sauvegarde puis retirer l'attribut.")
	return fin()
end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")

-- ---------------------------------------------------------------- aides
local function aabb(p)
	local cf, s = p.CFrame, p.Size
	local mn, mx = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			for _, sz in { -1, 1 } do
				local w = cf:PointToWorldSpace(Vector3.new(s.X / 2 * sx, s.Y / 2 * sy, s.Z / 2 * sz))
				mn = Vector3.new(math.min(mn.X, w.X), math.min(mn.Y, w.Y), math.min(mn.Z, w.Z))
				mx = Vector3.new(math.max(mx.X, w.X), math.max(mx.Y, w.Y), math.max(mx.Z, w.Z))
			end
		end
	end
	return mn, mx
end
local function aabbOf(list)
	local mn, mx = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
	for _, p in ipairs(list) do
		local a, b = aabb(p)
		mn = Vector3.new(math.min(mn.X, a.X), math.min(mn.Y, a.Y), math.min(mn.Z, a.Z))
		mx = Vector3.new(math.max(mx.X, b.X), math.max(mx.Y, b.Y), math.max(mx.Z, b.Z))
	end
	return mn, mx
end
local function countParts(r)
	local n = 0
	for _, d in r:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	return n
end
-- bas reel d'un cylindre couche ou incline (la boite englobante deborde)
local function lowY(p)
	if p.ClassName == "Part" and p.Shape == Enum.PartType.Cylinder then
		local ay = math.abs(p.CFrame.RightVector.Y)
		return p.Position.Y - (p.Size.X / 2 * ay + p.Size.Y / 2 * math.sqrt(math.max(0, 1 - ay * ay)))
	end
	local mn = aabb(p)
	return mn.Y
end
local function axisOf(v, name) if name == "X" then return v.X else return v.Z end end

local roots = {}
for _, n in ipairs({ "Decor_Plage", "Decor_Plage_V2", "Decor_Plage_V3" }) do
	local f = pilote:FindFirstChild(n)
	if f then roots[#roots + 1] = f end
end
if #roots == 0 then
	note("[MAP009 19] ARRET : aucun dossier Decor_Plage*. Rien n'a ete touche.")
	return fin()
end
local before = countParts(pilote)
local beforeRoots = {}
for _, r in ipairs(roots) do beforeRoots[r.Name] = countParts(r) end

-- ---------------------------------------------------------------- 1. gabarits importes
local function findTemplates()
	local env = SS:FindFirstChild("Assets") and SS.Assets:FindFirstChild("Env")
	local candidates = {}
	if env and env:FindFirstChild("Zone2_Palmiers") then candidates[#candidates + 1] = { inst = env.Zone2_Palmiers, imported = false } end
	for _, c in workspace:GetChildren() do
		if c.Name:match("^ENV_Zone2_Palmiers") or c.Name:match("^Zone2_Palmiers") then candidates[#candidates + 1] = { inst = c, imported = true } end
	end
	for _, cand in ipairs(candidates) do
		local found = {}
		for _, k in ipairs(KEYS) do
			local m = cand.inst:FindFirstChild(MODEL_PREFIX .. k, true)
			if m and m:IsA("Model") then found[k] = m end
		end
		if found.A and found.B and found.C then return found, cand end
	end
	return nil, nil
end
local templates, source = findTemplates()
if not templates then
	note("[MAP009 19] ARRET : gabarits introuvables. Importer d'abord StealAShop-Art/Env/Zone2_Palmiers/ENV_Zone2_Palmiers.fbx (Importateur 3D, reglages par defaut) ; "
		.. "le modele doit contenir ENV_Zone2_Palmier_A, _B et _C (Workspace/ENV_Zone2_Palmiers ou ServerStorage/Assets/Env/Zone2_Palmiers). Rien n'a ete touche.")
	return fin()
end

local function partsOfModel(m)
	local t = { Trunk = {}, Leaves = {}, Coconuts = {} }
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			for k, list in pairs(t) do
				if d.Name:match("^" .. k) then list[#list + 1] = d end
			end
		end
	end
	return t
end

-- retrouve le pied (point du sol sous le centre du bas du tronc), le sens de la pente et l'echelle d'import SANS se fier au pivot ni aux axes
local function calibrate(model, v)
	local t = partsOfModel(model)
	if #t.Trunk ~= 1 or #t.Leaves ~= 1 or #t.Coconuts ~= 1 then
		return nil, ("%s : %d Trunk, %d Leaves, %d Coconuts trouves (1 de chaque attendu)"):format(model.Name, #t.Trunk, #t.Leaves, #t.Coconuts)
	end
	local tmn, tmx = aabb(t.Trunk[1])
	local u = (tmx.Y - tmn.Y) / v.trunkH
	if u < 0.005 or u > 500 then return nil, ("%s : hauteur du tronc %.2f, attendu %.2f (echelle d'import %.3f)"):format(model.Name, tmx.Y - tmn.Y, v.trunkH, u) end
	local ext = tmx - tmn
	local axis = ext.X > ext.Z and "X" or "Z"
	local other = axis == "X" and "Z" or "X"
	local eL, eW = axisOf(ext, axis), axisOf(ext, other)
	if math.abs(eL - v.leanExt * u) > 0.25 * v.leanExt * u or math.abs(eW - v.latExt * u) > 0.25 * v.latExt * u then
		return nil, ("%s : boite du tronc %.2f x %.2f, attendu %.2f (pente) x %.2f (travers) a l'echelle %.3f"):format(model.Name, eL, eW, v.leanExt * u, v.latExt * u, u)
	end
	local cmn, cmx = aabb(t.Coconuts[1])
	local cc, tc = (cmn + cmx) / 2, (tmn + tmx) / 2
	local d = axisOf(cc, axis) - axisOf(tc, axis)
	if math.abs(d) < 0.15 * u then return nil, ("%s : sens de la pente indecidable (ecart des noix %.3f)"):format(model.Name, d) end
	local sgn = d > 0 and 1 or -1
	local fm = v.footMin * u
	local footL = sgn > 0 and (axisOf(tmn, axis) + fm) or (axisOf(tmx, axis) - fm)
	local fx, fz
	if axis == "X" then fx, fz = footL, tc.Z else fx, fz = tc.X, footL end
	local foot = Vector3.new(fx, tmn.Y, fz)
	local lean = axis == "X" and Vector3.new(sgn, 0, 0) or Vector3.new(0, 0, sgn)
	-- controle croise : les noix sont bien du cote de la pente par rapport au pied, et au-dessus
	local toNuts = Vector3.new(cc.X - foot.X, 0, cc.Z - foot.Z)
	if toNuts.Magnitude < 0.2 * u or toNuts.Unit:Dot(lean) < 0.95 or cc.Y < foot.Y + 0.8 * v.H * u then
		return nil, ("%s : controle croise du calibrage rate (noix a %.2f du pied, cos %.2f)"):format(model.Name, toNuts.Magnitude, toNuts.Magnitude > 0 and toNuts.Unit:Dot(lean) or 0)
	end
	return { foot = foot, lean = lean, u = u, axis = axis, sign = sgn, H = v.H * u }, nil
end

local calib = {}
for _, k in ipairs(KEYS) do
	local c, err = calibrate(templates[k], VARIANTS[k])
	if not c then
		note("[MAP009 19] ARRET : calibrage du gabarit rate : " .. err .. ". Rien n'a ete touche.")
		return fin()
	end
	calib[k] = c
	note(("   gabarit %s (%s, %d triangles) : echelle d'import %.3f, pente le long de l'axe %s (signe %+d), pied (%.2f, %.2f, %.2f)."):format(
		k, VARIANTS[k].label, VARIANTS[k].tris, c.u, c.axis, c.sign, c.foot.X, c.foot.Y, c.foot.Z))
end

-- ---------------------------------------------------------------- 2. releve des 19 palmiers
local function leafFolders(root, acc)
	local has = false
	for _, c in root:GetChildren() do if c:IsA("BasePart") then has = true break end end
	if has then acc[#acc + 1] = root end
	for _, c in root:GetChildren() do
		if c:IsA("Folder") or c:IsA("Model") then leafFolders(c, acc) end
	end
end
local folders = {}
for _, r in ipairs(roots) do leafFolders(r, folders) end

local palms = {}     -- { folder, parts, foot, top, H, lean (Vector3 horizontal), ratio, key }
local problems = {}
for _, folder in ipairs(folders) do
	local current
	-- correctif (dossier a un seul palmier : l'ordre des enfants n'est plus celui de la creation) : tout Palmier_* est a ce palmier
	local nT, t1 = 0, nil
	for _, c in folder:GetChildren() do
		if c:IsA("BasePart") and c.Name == "Palmier_Tronc1" then nT += 1; t1 = c end
	end
	if nT == 1 then
		current = { folder = folder, parts = {}, trunk1 = t1 }
		palms[#palms + 1] = current
	end
	for _, c in folder:GetChildren() do
		if c:IsA("BasePart") and c.Name:sub(1, 8) == "Palmier_" then
			local nm = c.Name
			if not (nm:match("^Palmier_Tronc%d+$") or nm == "Palmier_Cime" or nm:match("^Palmier_Palme%d+_%d+[ab]$") or nm:match("^Palmier_Noix%d$")) then
				problems[#problems + 1] = ("%s : piece inconnue %s (ni tronc, ni cime, ni palme, ni noix)"):format(folder:GetFullName(), nm)
			end
			if c.Name == "Palmier_Tronc1" and nT ~= 1 then
				current = { folder = folder, parts = {}, trunk1 = c }
				palms[#palms + 1] = current
			end
			if current then
				current.parts[#current.parts + 1] = c
				if c.Name == "Palmier_Cime" then current.cime = (current.cime or 0) + 1; current.cimePart = c end
				if c.Name:match("^Palmier_Noix%d$") then current.nuts = (current.nuts or 0) + 1 end
			else
				problems[#problems + 1] = ("%s : %s avant tout Palmier_Tronc1 (ordre des enfants inattendu)"):format(folder:GetFullName(), c.Name)
			end
		end
	end
end
if #palms ~= EXPECTED_PALMS then
	problems[#problems + 1] = ("%d palmier(s) trouve(s) au lieu de %d"):format(#palms, EXPECTED_PALMS)
end
local totalOld = 0
for i, p in ipairs(palms) do
	p.id = ("%s_%02d"):format(p.folder.Name, i)
	totalOld += #p.parts
	if p.cime ~= 1 or p.nuts ~= 3 then
		problems[#problems + 1] = ("%s : %s Cime et %s Noix (1 et 3 attendues)"):format(p.id, tostring(p.cime), tostring(p.nuts))
	end
end
if #problems > 0 then
	for _, s in ipairs(problems) do note("   PROBLEME : " .. s) end
	note("[MAP009 19] ARRET : le releve des palmiers est incoherent. Rien n'a ete touche.")
	return fin()
end

for i, p in ipairs(palms) do
	local gy = lowY(p.trunk1)
	if math.abs(gy) > 0.6 then gy = 0 end
	p.foot = Vector3.new(p.trunk1.Position.X, gy, p.trunk1.Position.Z)
	local ct = p.cimePart.Position
	p.top = Vector3.new(ct.X, ct.Y - 0.1, ct.Z)     -- la boule de la cime est posee 0,1 au-dessus du sommet du tronc
	p.H = p.top.Y - gy
	local lv = Vector3.new(p.top.X - p.foot.X, 0, p.top.Z - p.foot.Z)
	p.lean = lv
	p.ratio = lv.Magnitude / p.H
	if p.H < 3 or p.H > 30 then
		problems[#problems + 1] = ("%s : hauteur %.2f hors de 3 a 30"):format(p.id, p.H)
	end
	local best, bd = "A", 1e9
	for _, k in ipairs(KEYS) do
		local dd = math.abs(VARIANTS[k].ratio - p.ratio)
		if dd < bd then best, bd = k, dd end
	end
	p.key = best
end
-- controle de groupe : chaque piece est a moins de 0,95 x la hauteur du tronc du pied (rayon de la couronne et du tronc)
for _, p in ipairs(palms) do
	local lim = 0.95 * p.H + 2
	for _, c in ipairs(p.parts) do
		local d = math.sqrt((c.Position.X - p.foot.X) ^ 2 + (c.Position.Z - p.foot.Z) ^ 2)
		if d > lim or c.Position.Y < p.foot.Y - 0.5 or c.Position.Y > p.top.Y + 0.6 * p.H then
			problems[#problems + 1] = ("%s : %s hors du palmier (distance %.1f, y %.1f)"):format(p.id, c.Name, d, c.Position.Y)
			break
		end
	end
end
if #problems > 0 then
	for _, s in ipairs(problems) do note("   PROBLEME : " .. s) end
	note("[MAP009 19] ARRET : groupes de pieces incoherents. Rien n'a ete touche.")
	return fin()
end

-- ---------------------------------------------------------------- 3. copies a poser (en memoire) et controles
local function setupPart(p, nm)
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CastShadow = false
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.Material = Enum.Material.SmoothPlastic
	p.MaterialVariant = ""
	p.Color = nm == "Trunk" and TRUNK_COLOR or (nm == "Leaves" and LEAF_COLOR or NUT_COLOR)
	for _, ch in p:GetChildren() do
		if ch:IsA("SurfaceAppearance") or ch:IsA("Texture") or ch:IsA("Decal") then ch:Destroy() end
	end
end
local function cleanName(n) return n:match("^(%a+)_") or n:match("^(%a+)") or n end

local function build(p, k, scale)
	local c = calib[k]
	local m = templates[k]:Clone()
	m.PrimaryPart = nil
	m.WorldPivot = CFrame.new(c.foot)
	m:ScaleTo(scale)
	local l0 = c.lean
	local l1 = p.lean.Magnitude > 0.3 and p.lean.Unit or l0
	local theta = math.atan2(l0.Z, l0.X) - math.atan2(l1.Z, l1.X)
	m:PivotTo(CFrame.new(p.foot.X, p.foot.Y - SINK, p.foot.Z) * CFrame.Angles(0, theta, 0))
	return m
end
local function checkBox(m)
	local list = {}
	for _, d in m:GetDescendants() do if d:IsA("BasePart") then list[#list + 1] = d end end
	local mn, mx = aabbOf(list)
	local minAbs = (mn.Z < 0 and mx.Z > 0) and 0 or math.min(math.abs(mn.Z), math.abs(mx.Z))
	local maxAbs = math.max(math.abs(mn.Z), math.abs(mx.Z))
	return minAbs >= LANE_Z and maxAbs <= ZMAX, mn, mx, minAbs, maxAbs
end

local plans = {}
local counts = { A = 0, B = 0, C = 0 }
local flags = {}
local maxTopShift, maxScaleDown = 0, 0
for i, p in ipairs(palms) do
	local c = calib[p.key]
	local scale = p.H / c.H
	local k, m, ok, mn, mx, minAbs, maxAbs = 1.0, nil, false, nil, nil, 0, 0
	for it = 1, 7 do
		m = build(p, p.key, scale * k)
		ok, mn, mx, minAbs, maxAbs = checkBox(m)
		if ok then break end
		m:Destroy()
		m = nil
		k = k * 0.93
	end
	if not m then
		note(("   PROBLEME : %s (variante %s, hauteur %.2f) : la boite sort de |z| %d a %.1f meme reduite a %.0f %%."):format(p.id, p.key, p.H, LANE_Z, ZMAX, k * 100))
		note("[MAP009 19] ARRET : un palmier ne tient pas dans la plage autorisee. Rien n'a ete touche.")
		for _, q in ipairs(plans) do q.model:Destroy() end
		return fin()
	end
	if k < 0.999 then
		flags[#flags + 1] = ("%s : couronne et tronc reduits a %.0f %% pour rester entre |z| %d et %.1f"):format(p.id, k * 100, LANE_Z, ZMAX)
		maxScaleDown = math.max(maxScaleDown, 1 - k)
	end
	-- ecart du sommet : les noix doivent etre pres de l'ancien sommet
	local nuts = partsOfModel(m).Coconuts[1]
	local nmn, nmx = aabb(nuts)
	local nc = (nmn + nmx) / 2
	local shift = math.sqrt((nc.X - p.top.X) ^ 2 + (nc.Z - p.top.Z) ^ 2)
	maxTopShift = math.max(maxTopShift, shift)
	counts[p.key] += 1
	plans[#plans + 1] = { palm = p, model = m, key = p.key, scale = scale * k, shift = shift, minAbs = minAbs, maxAbs = maxAbs, top = nc.Y }
end

note(("[MAP009 19] zone 2 AVANT : %d pieces (Decor_Plage %d, V2 %d, V3 %d) ; %d palmiers en %d pieces."):format(before,
	beforeRoots.Decor_Plage or 0, beforeRoots.Decor_Plage_V2 or 0, beforeRoots.Decor_Plage_V3 or 0, #palms, totalOld))
note(("   plan : variante A (droit) %d, B (courbe) %d, C (tres penche) %d ; %d pieces posees (3 par palmier) ; ecart maximal entre l'ancien sommet et les noix %.2f studs."):format(
	counts.A, counts.B, counts.C, #plans * 3, maxTopShift))
for i, q in ipairs(plans) do
	local p = q.palm
	note(("   %02d %s : hauteur %.2f, pente %.3f -> %s, echelle %.3f, |z| de %.1f a %.1f"):format(i, p.id, p.H, p.ratio, q.key, q.scale, q.minAbs, q.maxAbs))
end
for _, f in ipairs(flags) do note("   ECART : " .. f) end
if DRY_RUN then
	for _, q in ipairs(plans) do q.model:Destroy() end
	note("[MAP009 19] DRY_RUN : rien n'a ete ecrit.")
	return fin()
end

-- ---------------------------------------------------------------- 4. ecriture : gabarits, sauvegarde, remplacement
CS:SetWaypoint("map009_19 debut")
local function folderAt(parent, name)
	local f = parent:FindFirstChild(name)
	if not f then f = Instance.new("Folder"); f.Name = name; f.Parent = parent end
	return f
end
-- gabarits : ServerStorage/Assets/Env/Zone2_Palmiers (les 3 Model, parties reglees comme les copies)
local lib = folderAt(folderAt(folderAt(SS, "Assets"), "Env"), "Zone2_Palmiers")
for _, k in ipairs(KEYS) do
	local m = templates[k]
	for _, d in m:GetDescendants() do
		if d:IsA("MeshPart") then setupPart(d, cleanName(d.Name)) end
	end
	if m.Parent ~= lib then m.Parent = lib end
end
if source and source.imported and source.inst.Parent and source.inst ~= lib then
	local left = 0
	for _, d in source.inst:GetDescendants() do if d:IsA("BasePart") then left += 1 end end
	if left == 0 then source.inst:Destroy() else note(("   %d piece(s) restent dans %s (non touchees)."):format(left, source.inst:GetFullName())) end
end
note("   gabarits ranges dans ServerStorage/Assets/Env/Zone2_Palmiers (A, B, C).")

local mb = folderAt(SS, "MapBackups")
local bname, kk = BACKUP, 1
while mb:FindFirstChild(bname) do kk += 1; bname = BACKUP .. "_" .. kk end
local bk = Instance.new("Folder")
bk.Name = bname
local nBk = 0
for i, p in ipairs(palms) do
	local f = Instance.new("Folder")
	f.Name = ("%02d_%s"):format(i, p.id)
	f:SetAttribute("Dossier", p.folder:GetFullName())
	f:SetAttribute("Variante", p.key)
	f:SetAttribute("Hauteur", p.H)
	for _, c in ipairs(p.parts) do
		local cl = c:Clone()
		cl.Parent = f
		nBk += 1
	end
	f.Parent = bk
end
bk.Parent = mb
local nBkCount = 0
for _, d in bk:GetDescendants() do if d:IsA("BasePart") then nBkCount += 1 end end
if nBkCount ~= totalOld then
	bk:Destroy()
	for _, q in ipairs(plans) do q.model:Destroy() end
	note(("[MAP009 19] ARRET : la sauvegarde (%d pieces) ne correspond pas aux anciens palmiers (%d). Les gabarits sont ranges, aucun palmier n'a ete modifie."):format(nBkCount, totalOld))
	return fin()
end
note(("   sauvegarde : ServerStorage/MapBackups/%s (%d pieces, egale aux 19 anciens palmiers)."):format(bname, nBkCount))

local removed, placed = 0, 0
for i, q in ipairs(plans) do
	local p = q.palm
	for _, c in ipairs(p.parts) do c:Destroy(); removed += 1 end
	local m = q.model
	m.Name = ("Palmier_Mesh_%s_%02d"):format(q.key, i)
	m:SetAttribute("Variante", q.key)
	m:SetAttribute("Hauteur", p.H)
	for _, d in m:GetDescendants() do
		if d:IsA("MeshPart") then
			local nm = cleanName(d.Name)
			d.Name = nm
			setupPart(d, nm)
			placed += 1
		end
	end
	m.Parent = p.folder
end
pilote:SetAttribute(ATTR, true)
CS:SetWaypoint("map009_19 fin")

-- ---------------------------------------------------------------- compte rendu
local after = countParts(pilote)
local afterRoots = {}
for _, r in ipairs(roots) do afterRoots[r.Name] = countParts(r) end
local nScript, nHl, nVar = 0, 0, 0
for _, d in pilote:GetDescendants() do
	if d:IsA("LuaSourceContainer") then nScript += 1 end
	if d:IsA("Highlight") then nHl += 1 end
end
for _, r in ipairs(roots) do
	for _, d in r:GetDescendants() do
		if d:IsA("MeshPart") and d.Name == "Trunk" and d.MaterialVariant ~= "" then nVar += 1 end
	end
end
note(("[MAP009 19] zone 2 APRES : %d pieces (avant %d ; %+d, soit %+.1f %%) ; Decor_Plage %d -> %d, V2 %d -> %d, V3 %d -> %d."):format(
	after, before, after - before, (after - before) / before * 100, beforeRoots.Decor_Plage or 0, afterRoots.Decor_Plage or 0,
	beforeRoots.Decor_Plage_V2 or 0, afterRoots.Decor_Plage_V2 or 0, beforeRoots.Decor_Plage_V3 or 0, afterRoots.Decor_Plage_V3 or 0))
note(("   %d anciennes pieces retirees, %d MeshParts posees (19 palmiers : A %d, B %d, C %d) ; %d Script, %d Highlight dans le pilote ; attribut %s pose."):format(
	removed, placed, counts.A, counts.B, counts.C, nScript, nHl, ATTR))
note("   a capturer : 16 (palmiers de pres, grappe 09_K1_N_x2939), 05 et 06 (rue depuis chaque bout, y 3,5, z 0) ; puis relancer map009_00_controles.luau (0 z-fighting, 0 rayon arrete, 0 script, 0 Highlight) et save_place.")
return fin()
