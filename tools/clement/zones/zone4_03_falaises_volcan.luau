--!nocheck
-- Zone 4 Prehistoire : volcan et falaises (maillages Blender)
-- Zone 4 Prehistoire (MAP-011, etape 4), script 03. Genere par tools/clement/zones/_src_zone4/build.py : ne pas editer ici, changer les fragments *.lua de _src_zone4.
-- Coordonnees DE LA MAP (repere du placement MAP-012) : la zone 4 va de x 998 (fin de la neige de la zone 3) a x 1448 ; rue en z = 0 ; dessus du sol y = 0.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, dans l'ordre (voir MAP-011.md). DRY_RUN = true par defaut : tout est calcule et compte, rien n'est ecrit.
-- Garde DEV par PlaceId. Sauvegarde du pilote dans ServerStorage/MapBackups/<date>_zone4_03_falaises_volcan avant toute ecriture. ChangeHistoryService.
-- Ne touche que Workspace/_PROTO_ZONE4_PREHISTOIRE. Aucun Script, aucun Highlight, aucun tag, Lighting / Terrain / 4 dossiers d'Ironix intacts.
local DRY_RUN = true
local DATE = "2026-12-09"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE4_PREHISTOIRE"
local X0, X1, XC = 998, 1448, 1223          -- debut, fin, centre des magasins (vitres x 1184,5 a 1261,5)
local STEP_ID, STEP_NAME = "03", "falaises_volcan"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z4 %s] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(STEP_ID, game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")
note(("[Z4 %s] %s : %s"):format(STEP_ID, STEP_NAME, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))

local function hex(h) return Color3.fromHex(h) end
local MATS = {
	S = Enum.Material.SmoothPlastic, F = Enum.Material.Fabric, W = Enum.Material.Wood, G = Enum.Material.Grass, D = Enum.Material.Ground,
	L = Enum.Material.Slate, B = Enum.Material.Basalt, N = Enum.Material.Neon, Gl = Enum.Material.Glass, SD = Enum.Material.Sandstone, P = Enum.Material.Plastic,
}
local nParts = 0
-- mk : une piece. o = { cf, rx, ry, rz (degres), tr, coll, shadow, query, wedge }
local function mk(parent, name, cx, cy, cz, sx, sy, sz, col, mat, o)
	o = o or {}
	local p = Instance.new(o.wedge and "WedgePart" or "Part")
	p.Name = name
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = Vector3.new(sx, sy, sz)
	p.CFrame = o.cf or (CFrame.new(cx, cy, cz) * CFrame.Angles(0, math.rad(o.ry or 0), 0) * CFrame.Angles(math.rad(o.rx or 0), 0, math.rad(o.rz or 0)))
	p.Color = hex(col)
	p.Material = MATS[mat] or mat
	p.Transparency = o.tr or 0
	p.CanCollide = o.coll == true
	p.CastShadow = o.shadow == true
	p.CanQuery = o.query ~= false
	p.CanTouch = false
	p.Parent = parent
	nParts += 1
	return p
end
local function fold(parent, name)
	local f = Instance.new("Folder"); f.Name = name; f.Parent = parent
	return f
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
local function backup(pilote)
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
	local base = ("%s_zone4_%s_%s"):format(DATE, STEP_ID, STEP_NAME)
	local nm, k = base, 1
	while mb:FindFirstChild(nm) do k += 1; nm = base .. "_" .. k end
	local bk = pilote:Clone(); bk.Name = nm; bk.Parent = mb
	return nm, #bk:GetDescendants()
end
local function stats(root)
	local parts, scripts, highlights, tags = 0, 0, 0, 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then parts += 1 end
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("Highlight") then highlights += 1 end
		if #CollectionService:GetTags(d) > 0 then tags += 1 end
	end
	return parts, scripts, highlights, tags
end

-- ---------------------------------------------------------------- aides des maillages Blender (importes a la main par Clement, voir MAP-011)
-- FBX : StealAShop-Art/Env/Zone4_Prehistoire/ENV_Z4_<Lot>.fbx (Volcan, Os, Fougeres, Falaises), Importateur 3D, reglages par defaut.
-- Chaque FBX arrive dans Workspace en un Model « ENV_Z4_<Lot> » ; ce script cherche les racines par NOM (jamais par ordre ni par pivot) :
-- d'abord dans ServerStorage/Assets/Env/Zone4_Prehistoire, puis dans Workspace. Le calibrage (taille, pied, sens) est fait sur les boites des MeshParts.
local COLORS = {
	Volcan_Roche = "6B3E34", Volcan_Lave = "FF5A1F", Os = "EBDCB4", Crane = "EBDCB4", Defense = "EBDCB4", Base = "EBDCB4", Orbites = "4E3F36",
	Cote = "EBDCB4", Coque = "EBDCB4", Taches = "8C6B45", Nid = "8A5A2B", Trunk = "8A5A2B", Fronds = "2E8B4F", Crosse = "62BC52",
	Roche = "82523F", Bord = "C98A5E", Eau = "2BB5A6",
}
local missing = {}
local function envFolder()
	local a = SS:FindFirstChild("Assets")
	local e = a and a:FindFirstChild("Env")
	return e and e:FindFirstChild("Zone4_Prehistoire")
end
local function findRoot(name)
	local env = envFolder()
	if env then
		local m = env:FindFirstChild(name, true)
		if m and m:IsA("Model") then return m end
	end
	for _, c in workspace:GetChildren() do
		if c.Name:match("^ENV_Z4_") and c:IsA("Model") then
			local m = (c.Name == name) and c or c:FindFirstChild(name, true)
			if m and m:IsA("Model") then return m end
		end
	end
	return nil
end
local function need(name)
	local m = findRoot(name)
	if not m then missing[#missing + 1] = name end
	return m
end
local function meshParts(m)
	local t = {}
	for _, d in m:GetDescendants() do if d:IsA("BasePart") then t[#t + 1] = d end end
	return t
end
local function aabbOf(list)
	local mn, mx = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
	for _, p in list do
		local b = bounds(p)
		mn = Vector3.new(math.min(mn.X, b[1]), math.min(mn.Y, b[3]), math.min(mn.Z, b[5]))
		mx = Vector3.new(math.max(mx.X, b[2]), math.max(mx.Y, b[4]), math.max(mx.Z, b[6]))
	end
	return mn, mx
end
local function centerOf(m, partName)
	local p = m:FindFirstChild(partName, true)
	if not p then return nil end
	local b = bounds(p)
	return Vector3.new((b[1] + b[2]) / 2, (b[3] + b[4]) / 2, (b[5] + b[6]) / 2)
end
-- sens du maillage : direction horizontale (x, z) du centre de la piece « marque » par rapport au centre de la piece « base », unitaire
local function dirXZ(m, markName, baseName)
	local a, b = centerOf(m, markName), centerOf(m, baseName)
	if not (a and b) then return nil end
	local v = Vector3.new(a.X - b.X, 0, a.Z - b.Z)
	if v.Magnitude < 1e-3 then return nil end
	return v.Unit
end
local function angleOf(v) return math.atan2(v.X, v.Z) end
-- habille un clone : couleur par nom, mat, ni collision ni ombre (decor), CollisionFidelity Box
local function style(m, colorsOverride)
	for _, d in m:GetDescendants() do
		if d:IsA("MeshPart") then
			local base = d.Name:gsub("%.%d+$", "")   -- 09/12 : Blender suffixe les doublons (Fronds.001, Roche.003) : on cherche la couleur sans le suffixe
			local hx = (colorsOverride and (colorsOverride[d.Name] or colorsOverride[base])) or COLORS[d.Name] or COLORS[base] or "B3A08C"
			d.Color = hex(hx)
			d.Material = (d.Name == "Volcan_Lave") and Enum.Material.Neon or Enum.Material.SmoothPlastic
			d.TextureID = ""
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
			d.CastShadow = false
			d.CollisionFidelity = Enum.CollisionFidelity.Box
			for _, c in d:GetChildren() do if c:IsA("SurfaceAppearance") then c:Destroy() end end
		end
	end
end
-- pose une copie : pied (x, y, z), lacet yaw (radians), taille voulue par opt.h (hauteur), opt.len (longueur en x), opt.wid (largeur en z) ou opt.k (echelle)
-- opt.anchor = nom d'une piece dont le centre (x, z) sert de pied (defenses) ; opt.drop = enfoncement en y ; opt.colors = surcharge de couleurs
local function place(tpl, parent, name, x, y, z, yaw, opt)
	opt = opt or {}
	local m = tpl:Clone()
	m.Name = name
	local mn, mx = aabbOf(meshParts(m))
	local k = opt.k or 1
	if opt.h then k = opt.h / (mx.Y - mn.Y) elseif opt.len then k = opt.len / (mx.X - mn.X) elseif opt.wid then k = opt.wid / (mx.Z - mn.Z) end
	m:ScaleTo(k * m:GetScale())
	mn, mx = aabbOf(meshParts(m))
	local bc = Vector3.new((mn.X + mx.X) / 2, mn.Y, (mn.Z + mx.Z) / 2)
	if opt.anchor then
		local c = centerOf(m, opt.anchor)
		if c then bc = Vector3.new(c.X, mn.Y, c.Z) end
	end
	local piv = m:GetPivot()
	local rot = piv - piv.Position
	m:PivotTo(CFrame.new(x, y - (opt.drop or 0), z) * CFrame.Angles(0, yaw or 0, 0) * CFrame.new(-(bc - piv.Position)) * rot)
	local base = m:FindFirstChild("Base", true)
	if base and opt.anchor == "Base" then base:Destroy() end       -- la marque de pied n'est plus utile
	style(m, opt.colors)
	m.Parent = parent
	return m
end
-- range les imports (Workspace/ENV_Z4_*) dans ServerStorage/Assets/Env/Zone4_Prehistoire apres usage (hors DRY_RUN)
local function storeImports()
	local moved = 0
	for _, c in workspace:GetChildren() do
		if c.Name:match("^ENV_Z4_") and c:IsA("Model") then
			local a = SS:FindFirstChild("Assets")
			if not a then a = Instance.new("Folder"); a.Name = "Assets"; a.Parent = SS end
			local e = a:FindFirstChild("Env")
			if not e then e = Instance.new("Folder"); e.Name = "Env"; e.Parent = a end
			local z = e:FindFirstChild("Zone4_Prehistoire")
			if not z then z = Instance.new("Folder"); z.Name = "Zone4_Prehistoire"; z.Parent = e end
			c.Parent = z
			moved += 1
		end
	end
	return moved
end

-- ---------------------------------------------------------------- MAP-019 (09/12) : aides pour le lot ENV_Z4_Decor2 (maillages Blender de decor_2)
-- FBX : StealAShop-Art/Env/Zone4_Prehistoire/ENV_Z4_Decor2.fbx, publie par publier_zone4_decor2.ps1 puis charge par charger_zone4_decor2.luau (Workspace/ENV_Z4_Import_Decor2).
-- Racines : ENV_Z4_Canyon_Mur_A/B, ENV_Z4_Canyon_Angle_G/D, ENV_Z4_Volcan_Massif, ENV_Z4_Squelette_Gros, ENV_Z4_Nid_Panier, ENV_Z4_Cycas_A/B/C.
-- Blender suffixe les pieces homonymes (Roche.001...) : tout est lu par nom SANS le suffixe numerique. Les modules de canyon portent deux petits reperes
-- caches dans la roche (Repere_Avant, Repere_Arriere) : leur difference donne le sens du devant ; le script les retire apres usage.
-- Ces fonctions ne sont ajoutees qu'aux scripts 03 et 04 (build.py) : mesh.lua reste identique, donc les scripts des magasins aussi.
local function baseName(n) return (n:gsub("%.%d+$", "")) end
local function partBase(m, base)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and baseName(d.Name) == base then return d end
	end
	return nil
end
local function centerBase(m, base)
	local p = partBase(m, base)
	if not p then return nil end
	local b = bounds(p)
	return Vector3.new((b[1] + b[2]) / 2, (b[3] + b[4]) / 2, (b[5] + b[6]) / 2)
end
local function dirBase(m, markBase, refBase)
	local a, b = centerBase(m, markBase), centerBase(m, refBase)
	if not (a and b) then return nil end
	local v = Vector3.new(a.X - b.X, 0, a.Z - b.Z)
	if v.Magnitude < 1e-3 then return nil end
	return v.Unit
end
local function rotXZ(v, yaw)         -- meme convention que CFrame.Angles(0, yaw, 0)
	local c, s = math.cos(yaw), math.sin(yaw)
	return Vector3.new(v.X * c + v.Z * s, 0, -v.X * s + v.Z * c)
end
-- sens d'un module : devant (unitaire, XZ) et direction du bras principal pour une piece d'angle (perpendiculaire au devant ; nulle pour un mur droit)
local function wallDirs(m)
	local f = dirBase(m, "Repere_Avant", "Repere_Arriere")
	local ca, cb, cr = centerBase(m, "Repere_Avant"), centerBase(m, "Repere_Arriere"), centerBase(m, "Roche")
	if not (f and ca and cb and cr) then return nil, nil end
	local mid = (ca + cb) / 2
	local arm = Vector3.new(mid.X - cr.X, 0, mid.Z - cr.Z)
	arm = arm - f * arm:Dot(f)
	return f, arm
end
-- direction du bras de l'angle `tpl` une fois son devant tourne vers `front` (sans rien poser)
local function armAfter(tpl, front)
	local f, arm = wallDirs(tpl)
	if not f then return nil end
	return rotXZ(arm, angleOf(front) - angleOf(f))
end
-- pose un module de canyon : devant tourne vers o.front (Vector3 XZ), echelle o.k (ou o.len = longueur voulue le long du mur), face avant du pied sur z = o.zfront,
-- bord ouest sur x = o.x0 ou bord est sur x = o.x1. Le sol de Blender (z = 0) est a y = -drop ; le pied enterre de 4 (Blender) descend dessous.
local function placeWall(tpl, parent, name, o)
	local m = tpl:Clone()
	m.Name = name
	local f0 = wallDirs(m)
	if not f0 then m:Destroy(); return nil end
	local mn0, mx0 = aabbOf(meshParts(m))
	local ext = (math.abs(f0.X) > 0.5) and (mx0.Z - mn0.Z) or (mx0.X - mn0.X)
	local k = o.k or (o.len / ext)
	m:ScaleTo(k * m:GetScale())
	local f = wallDirs(m)
	local yaw = angleOf(o.front) - angleOf(f)
	m:PivotTo(CFrame.Angles(0, yaw, 0) * m:GetPivot())
	local mn, mx = aabbOf(meshParts(m))
	local A = centerBase(m, "Repere_Avant")
	local dx, dz
	if math.abs(o.front.X) > 0.5 then
		-- 10/12 : mur dont le devant regarde +-x (fond de l'horizon, bout de la rue) : o.xfront = x de la face avant du pied, o.z0 = bord de z le plus petit
		local frontFace = A.X + o.front.X * 13 * k
		dx = o.xfront - frontFace
		dz = o.z0 and (o.z0 - mn.Z) or 0
	else
		local frontFace = A.Z + o.front.Z * 13 * k           -- le repere est a 13 (Blender) derriere la face avant du pied
		dx = o.x0 and (o.x0 - mn.X) or (o.x1 and (o.x1 - mx.X) or 0)
		dz = o.zfront - frontFace
	end
	local dy = (-(o.drop or 0.5)) - (mn.Y + 4 * k)
	m:PivotTo(m:GetPivot() + Vector3.new(dx, dy, dz))
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and baseName(d.Name):match("^Repere_") then d:Destroy() end
	end
	style(m, o.colors)
	m.Parent = parent
	return m, k
end

-- 10/12 (suites) : etire un modele NON uniformement autour de son pivot, dans son propre repere (sx le long de x, sy en hauteur, sz le long de z), en agissant sur la taille
-- de chaque MeshPart et sur sa position relative. Sert au volcan de toile de fond (plus haut que large). Renvoie le clone (sans parent), ou nil et le nom de la piece
-- dont la rotation n'est pas alignee sur le pivot (etirement impossible : le script s'arrete alors, rien n'est ecrit).
local function stretchModel(src, sx, sy, sz)
	local m = src:Clone()
	local piv = m:GetPivot()
	local S = Vector3.new(sx, sy, sz)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			local rel = piv:ToObjectSpace(p.CFrame)
			local rot = rel - rel.Position
			if math.abs(rot.RightVector.X) < 0.999 or math.abs(rot.UpVector.Y) < 0.999 then
				m:Destroy()
				return nil, p.Name
			end
			p.Size = p.Size * S
			p.CFrame = piv * (CFrame.new(rel.Position * S) * rot)
		end
	end
	return m
end

-- MAP-017 (09/12) : relief refait d'apres planche_rue_v1.png. MAP-019 (09/12) : il utilise les maillages Blender du lot ENV_Z4_Decor2 quand ils sont charges
-- (pans de canyon continus Canyon_Mur_A/B + angles G/D, volcan massif) et garde les anciens (Falaise_A a D, Volcan) en REPLI quand ils ne le sont pas.
--   Mur du fond (les deux cotes) : 4 modules bout a bout de x 998 a 1448, face avant sur z +-286 (derriere les magasins), 8 studs de recouvrement jamais : ils se touchent (bords a la meme hauteur).
--   Mur de devant (plus bas, echelle 0,83) : dans les deux intervalles entre les magasins et les bords de la zone, avec une piece d'angle qui revient vers la rue
--   (NO et SO a l'entree, SE a la sortie) ; l'intervalle est nord appartient au volcan. La rue reste ouverte vers la zone 5 : rien ne coupe la chaussee ni les trottoirs.
--   Volcan massif : MAP-019 suites du 10/12 : TOILE DE FOND DERRIERE le mur nord (z 326 a 564, x 1233 a 1448), etire (x1,5 en x, x2 en hauteur, x1,15 en z) : sommet a y 201, il
--   depasse le mur (105) de la rue ; coulees vers la rue (-z), aucun lacet. Il quitte l'emprise des magasins (ils vont grandir) et cache la mer de ce cote.
--   Horizon ferme (10/12) : falaises lointaines continues derriere le mur (z +-600, echelle 1,875), sol de fond sous le volcan, et un bout de rue TEMPORAIRE (x 1448 a 1755) pour qu'aucun rayon
--   ne finisse dans l'eau ; le dossier Horizon_Bout_Temporaire est a retirer quand la zone 5 est posee.
-- A lancer APRES le chargement des FBX (charger_zone4_decor2.luau et charger_zone4_maillages.luau).
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote or not pilote:FindFirstChild("Sol") then
	note("[Z4 03] ARRET : pilote absent : lancer zone4_00_sol_et_rue.luau d'abord. Rien n'a ete touche.")
	return fin()
end
local cMurA, cMurB, cAngG, cAngD = findRoot("ENV_Z4_Canyon_Mur_A"), findRoot("ENV_Z4_Canyon_Mur_B"), findRoot("ENV_Z4_Canyon_Angle_G"), findRoot("ENV_Z4_Canyon_Angle_D")
local volcanNew = findRoot("ENV_Z4_Volcan_Massif")
local useWalls = (cMurA and cMurB and cAngG and cAngD) and true or false
local volcan, tplF
if not volcanNew then volcan = need("ENV_Z4_Volcan") end
if not useWalls then tplF = { A = need("ENV_Z4_Falaise_A"), B = need("ENV_Z4_Falaise_B"), C = need("ENV_Z4_Falaise_C"), D = need("ENV_Z4_Falaise_D") } end
if #missing > 0 then
	note(("[Z4 03] ARRET : maillages absents : %s. Charger ENV_Z4_Decor2 (charger_zone4_decor2.luau) ou les anciens FBX (charger_zone4_maillages.luau), puis relancer. Rien n'a ete touche."):format(table.concat(missing, ", ")))
	return fin()
end
note(("[Z4 03] maillages : murs %s ; volcan %s."):format(useWalls and "Decor2 (Canyon_Mur et Angle)" or "anciens (Falaise_A a D, REPLI)", volcanNew and "Decor2 (Volcan_Massif)" or "ancien (Volcan, REPLI)"))

local box = Instance.new("Folder")
box.Name = "Z4_Relief"
local F = fold(box, "Falaises")
-- 09/12 : la roche est reechauffee (8A5638 au lieu de 82523F) : sous le Lighting violet la capture v2 virait au mauve, la planche est brun-rouge chaud
local ROCHE = { Roche = "8A5638" }
local ZR, ZF = 286, 186

if useWalls then
	local FN, FS = Vector3.new(0, 0, -1), Vector3.new(0, 0, 1)     -- devant d'un mur nord (regarde la rue, z decroissant) et d'un mur sud
	-- 1. mur du fond : 4 modules par cote, x 998 a 1448, face avant a z +-286 ; A et B en alternance (leurs bords sont identiques : pas de trou)
	local LENB = (1448 - 998) / 4
	local kB
	for s = 1, -1, -2 do
		for i = 0, 3 do
			local tpl = ((i + (s > 0 and 0 or 1)) % 2 == 0) and cMurA or cMurB
			local m, k = placeWall(tpl, F, ("Canyon_Fond_%s%d_%s"):format(s > 0 and "N" or "S", i + 1, tpl == cMurA and "A" or "B"),
				{ front = s > 0 and FN or FS, len = LENB, zfront = s * ZR, x0 = 998 + i * LENB, colors = ROCHE })
			kB = k
		end
	end
	-- 2. mur de devant, echelle 0,83 (plus bas : les gradins se lisent). Pieces d'angle : on choisit G ou D selon le sens du bras (miroir l'un de l'autre).
	local KF = 0.83
	local function corner(tag, front, zfront, wantArmX, atEast)
		local tpl, nm = cAngG, "G"
		local a1 = armAfter(cAngG, front)
		if a1 and a1.X * wantArmX < 0 then tpl, nm = cAngD, "D" end
		local o = { front = front, k = KF, zfront = zfront, colors = ROCHE }
		if atEast then o.x1 = 1448 else o.x0 = 998 end
		local m = placeWall(tpl, F, ("Canyon_Angle_%s_%s"):format(tag, nm), o)
		local mn, mx = aabbOf(meshParts(m))
		return m, mn, mx
	end
	local function straight(tag, tpl, front, zfront, x0, x1)
		local o = { front = front, k = KF, zfront = zfront, colors = ROCHE }
		if x0 then o.x0 = x0 else o.x1 = x1 end
		return placeWall(tpl, F, ("Canyon_Devant_%s_%s"):format(tag, tpl == cMurA and "A" or "B"), o)
	end
	local _, nwMn, nwMx = corner("NO", FN, ZF, 1, false)         -- entree nord : bras vers +x
	straight("NO", cMurB, FN, ZF, nwMx.X, nil)
	local _, swMn, swMx = corner("SO", FS, -ZF, 1, false)        -- entree sud
	straight("SO", cMurA, FS, -ZF, swMx.X, nil)
	local _, seMn, seMx = corner("SE", FS, -ZF, -1, true)        -- sortie sud : bras vers -x
	straight("SE", cMurB, FS, -ZF, nil, seMn.X)
	note(("1. canyon : 8 modules du fond (echelle %.3f, x 998 a 1448 d'un seul tenant, 2 cotes) + 3 angles et 3 modules de devant (echelle %.2f), roche #8A5638, sans collision ni ombre."):format(kB or 0, KF))
else
	-- REPLI : les 20 blocs de MAP-017 (anciennes falaises A a D qui se recouvrent)
	local DEP = { A = 50.33 / 76.2, B = 46.58 / 77.47, C = 40.73 / 80.58, D = 50.25 / 76.8 }
	local MOD = {
		{ "A", 1035, 1, ZR, 74 }, { "B", 1095, 1, ZR, 78 }, { "C", 1162, 1, ZR, 92 }, { "D", 1228, 1, ZR, 72 }, { "A", 1290, 1, ZR, 74 }, { "C", 1356, 1, ZR, 92 }, { "B", 1409, 1, ZR, 78 },
		{ "C", 1044, -1, ZR, 92 }, { "D", 1104, -1, ZR, 72 }, { "A", 1166, -1, ZR, 74 }, { "B", 1232, -1, ZR, 78 }, { "C", 1296, -1, ZR, 92 }, { "A", 1360, -1, ZR, 74 }, { "D", 1412, -1, ZR, 72 },
		{ "A", 1035, 1, ZF, 74 }, { "D", 1104, 1, ZF, 76 },
		{ "D", 1035, -1, ZF, 74 }, { "B", 1104, -1, ZF, 76 }, { "B", 1342, -1, ZF, 78 }, { "A", 1411, -1, ZF, 74 },
	}
	for i, m in MOD do
		local key, x, s, zf, len = m[1], m[2], m[3], m[4], m[5]
		local zc = s * (zf + len * DEP[key] / 2)
		local yaw = ((i % 2 == 0) and 180 or 0) + ((s < 0) and 180 or 0)
		place(tplF[key], F, ("Falaise_%s%02d_%s"):format(zf == ZR and "Fond" or "Devant", i, key), x, 0, zc, math.rad(yaw), { len = len, drop = 1, colors = ROCHE })
	end
	note(("1. falaises (REPLI) : %d modules en 2 couches, roche #8A5638, sans collision ni ombre."):format(#MOD))
end

-- 2. volcan
local V
local SXv, SZv, SHv = 1.5, 1.15, 2.0      -- etirement : plus haut que large (la rue le voit au-dessus du mur : le haut seul compte)
if volcanNew then
	local st, bad = stretchModel(volcanNew, SXv, SHv, SZv)
	if not st then
		note(("[Z4 03] ARRET : la piece %s du volcan n'est pas alignee sur le pivot : etirement impossible. Rien n'a ete touche."):format(tostring(bad)))
		return fin()
	end
	local smn, smx = aabbOf(meshParts(st))
	local xcen = 1447.5 - (smx.X - smn.X) / 2         -- bord est a 1447,5
	local zcen = 326 + (smx.Z - smn.Z) / 2            -- pied avant a z 326 : enfoui dans le mur (dos a 327), rien devant le mur
	V = place(st, box, "Volcan", xcen, -2.9, zcen, 0, { k = 1 })
	st:Destroy()
else
	V = place(volcan, box, "Volcan", 1376, 0, 205, 0, { len = 144, drop = 1 })
end
V.Parent = box
local vmn, vmx = aabbOf(meshParts(V))
note(("2. volcan (toile de fond, etire x%.2f / x%.2f / x%.2f) : boite x %.0f a %.0f, y %.0f a %.0f, z %.0f a %.0f (centre x %.0f, z %.0f) ; sommet a y %.0f."):format(SXv, SHv, SZv, vmn.X, vmx.X, vmn.Y, vmx.Y, vmn.Z, vmx.Z, (vmn.X + vmx.X) / 2, (vmn.Z + vmx.Z) / 2, vmx.Y))
V:SetAttribute("CratereY", vmx.Y)
V:SetAttribute("CratereX", (vmn.X + vmx.X) / 2)
V:SetAttribute("CratereZ", (vmn.Z + vmx.Z) / 2)

-- 3. horizon ferme : falaises lointaines, sol de fond, bout de rue temporaire (voir l'en-tete)
local Hz, Ht
if useWalls then
	local FN, FS = Vector3.new(0, 0, -1), Vector3.new(0, 0, 1)
	local FARC = { Roche = "9C6A4E" }          -- roche lointaine, un peu plus claire (brume de distance), meme famille que la roche du mur
	local KH, LH, ZH = 1.875, 225, 600           -- 120 x 1,875 = 225 de long, face avant a z +-600 (le volcan finit a z 564), hauteur 157 a 211
	Hz = fold(box, "Horizon_Fond")
	Ht = fold(box, "Horizon_Bout_Temporaire")
	Ht:SetAttribute("Temporaire", true)
	Ht:SetAttribute("Note", "Bout de rue provisoire du pilote : a retirer quand la zone 5 est posee a x 1448.")
	local nRidge = 0
	for s = 1, -1, -2 do
		for i = 0, 2 do
			local tpl = ((i + (s > 0 and 0 or 1)) % 2 == 0) and cMurA or cMurB
			placeWall(tpl, i < 2 and Hz or Ht, ("Horizon_%s%d"):format(s > 0 and "N" or "S", i + 1),
				{ front = s > 0 and FN or FS, k = KH, zfront = s * ZH, x0 = 998 + i * LH, colors = FARC })
			nRidge += 1
		end
	end
	for i = 0, 5 do          -- falaise du bout (devant vers -x), z -675 a 675 ; fermee avec les deux falaises de cote
		local tpl = (i % 2 == 0) and cMurA or cMurB
		placeWall(tpl, Ht, ("Horizon_Bout%d"):format(i + 1), { front = Vector3.new(-1, 0, 0), k = KH, xfront = 1673, z0 = -675 + i * LH, colors = FARC })
		nRidge += 1
	end
	-- sols de fond (dessus a y 0, comme Sol/) : sous le volcan et derriere le mur, pour que l'eau ne se voie pas ; le bout de la rue prolonge la chaussee
	local DALLE = { coll = false }
	mk(Hz, "Herbe_Loin_N", 1223, -2, 511, 450, 4, 358, "4A7E3E", "G", DALLE)      -- z 332 a 690 (le sol de la zone s'arrete a 332)
	mk(Hz, "Herbe_Loin_S", 1223, -2, -511, 450, 4, 358, "4A7E3E", "G", DALLE)
	mk(Ht, "Herbe_Bout_N", 1561.5, -2, 377, 227, 4, 626, "4A7E3E", "G", DALLE)     -- x 1448 a 1675, z 64 a 690
	mk(Ht, "Herbe_Bout_S", 1561.5, -2, -377, 227, 4, 626, "4A7E3E", "G", DALLE)
	mk(Ht, "Terre_Bout", 1561.5, -2, 0, 227, 4, 128, "B5693A", "D", DALLE)         -- la chaussee continue jusqu'a la falaise du bout
	note(("3. horizon : %d modules de falaise lointaine (echelle %.3f : N et S x 998 a 1448 en 2 modules + 1 module temporaire chacun, bout de rue 6 modules, hauteur de 157 a 211), 5 dalles de sol de fond (2 permanentes, 3 du bout de rue temporaire)."):format(nRidge, KH))
	for _, f in Hz:GetChildren() do
		if f:IsA("Model") then
			local mn, mx = aabbOf(meshParts(f))
			note(("   %s : x %.0f a %.0f, y %.0f a %.0f, z %.0f a %.0f."):format(f.Name, mn.X, mx.X, mn.Y, mx.Y, mn.Z, mx.Z))
		end
	end
else
	note("3. horizon : NON pose (lot Decor2 absent, repli des falaises) : charger charger_zone4_decor2.luau.")
end

local parts, scripts, highlights, tags = stats(box)
local inside = 0
for _, d in box:GetDescendants() do
	if d:IsA("BasePart") and not (Ht and d:IsDescendantOf(Ht)) then
		local b = bounds(d)
		if b[1] < X0 - 0.5 or b[2] > X1 + 0.5 then inside += 1 end
	end
end
note(("4. relief : %d pieces (MeshPart), %d script, %d Highlight, %d tag ; %d piece(s) hors de x %d a %d (le bout de rue temporaire n'est pas compte)."):format(parts, scripts, highlights, tags, inside, X0, X1))
-- boites des modules du mur (z de la face avant, pour la repasse : mur du fond a +-286, devant a +-186)
for _, f in F:GetChildren() do
	local mn, mx = aabbOf(meshParts(f))
	note(("   %s : x %.0f a %.0f, y %.0f a %.0f, z %.0f a %.0f."):format(f.Name, mn.X, mx.X, mn.Y, mx.Y, mn.Z, mx.Z))
end

if DRY_RUN then
	box:Destroy()
	note("[Z4 03] DRY_RUN termine : rien n'a ete ecrit.")
else
	CS:SetWaypoint("zone4_03 debut")
	local nm, n = backup(pilote)
	note(("   sauvegarde : MapBackups/%s (%d descendants)."):format(nm, n))
	local old = pilote:FindFirstChild("Z4_Relief")
	if old then old:Destroy() end
	box.Parent = pilote
	-- la dalle sous l'ancien volcan (x 1255 a 1448, z 332 a 440) ne sert plus : la retirer (elle porterait de l'herbe visible derriere le mur)
	local sol = pilote:FindFirstChild("Sol")
	local dalle = sol and sol:FindFirstChild("Herbe_Fond_Volcan")
	if dalle then dalle:Destroy(); note("   dalle Sol/Herbe_Fond_Volcan retiree (le volcan ne couvre plus z 332 a 440).") end
	local moved = storeImports()
	if moved > 0 then note(("   %d import(s) ENV_Z4_* ranges dans ServerStorage/Assets/Env/Zone4_Prehistoire."):format(moved)) end
	CS:SetWaypoint("zone4_03 fin")
	note("[Z4 03] relief pose. Sauvegarder le .rbxl, ajouter la ligne du journal de Studio.")
end
return fin()
