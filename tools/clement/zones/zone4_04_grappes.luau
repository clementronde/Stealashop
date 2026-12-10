--!nocheck
-- Zone 4 Prehistoire : les 4 grappes (fougeres, squelette, mare et geyser, nid)
-- Zone 4 Prehistoire (MAP-011, etape 4), script 04. Genere par tools/clement/zones/_src_zone4/build.py : ne pas editer ici, changer les fragments *.lua de _src_zone4.
-- Coordonnees DE LA MAP (repere du placement MAP-012) : la zone 4 va de x 998 (fin de la neige de la zone 3) a x 1448 ; rue en z = 0 ; dessus du sol y = 0.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, dans l'ordre (voir MAP-011.md). DRY_RUN = true par defaut : tout est calcule et compte, rien n'est ecrit.
-- Garde DEV par PlaceId. Sauvegarde du pilote dans ServerStorage/MapBackups/<date>_zone4_04_grappes avant toute ecriture. ChangeHistoryService.
-- Ne touche que Workspace/_PROTO_ZONE4_PREHISTOIRE. Aucun Script, aucun Highlight, aucun tag, Lighting / Terrain / 4 dossiers d'Ironix intacts.
local DRY_RUN = true
local DATE = "2026-12-09"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE4_PREHISTOIRE"
local X0, X1, XC = 998, 1448, 1223          -- debut, fin, centre des magasins (vitres x 1184,5 a 1261,5)
local STEP_ID, STEP_NAME = "04", "grappes"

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

-- MAP-017 (09/12) : les 4 grappes refaites en GRANDS REPERES, comme sur planche_rue_v1.png (un grand repere + 2 ou 3 petits, du sol vide entre elles), et la piste d'empreintes de la rue.
--   A : trio de cycas serres (h 78 / 66 / 58, troncs epaissis) + 2 rochers              ouest, trottoir nord
--   B : squelette de T-Rex de 118 de long (crane vers +x, vers la rue qui continue) + 2 rochers    ouest, trottoir sud
--   C : mare de 84 de large + geyser + 2 rochers (le volcan se dresse derriere, script 03)   est, trottoir nord
--   D : nid de 80 de large, 5 oeufs de 22 a 30, 4 defenses de 38 qui se referment dessus + 2 rochers   est, trottoir sud
--   R : 8 empreintes de dinosaure de 2,3 fois l'ancienne taille, alternees G / D le long de la chaussee (a plat, 0,12 de haut)
-- MAP-019 suites du 10/12 (revue DA) : A = UN grand cycas + 2 petits (au lieu de 3 grands), B = squelette reduit a 88 de long + 2 rochers, os et defenses en creme (jamais blancs),
-- D = nid decale vers l'ouest (x 1368, hors de l'angle de la sortie), defenses sur la moitie du nid qui regarde la rue (vues de la chaussee), rochers hors des magasins.
-- Reserve plate (x 1148 a 1298, |z| 66 a 107,5) : rien dedans ; fougeres x <= 1146, pas de grappe entre x 1146 et 1304.
-- MAP-019 (09/12) : quand le lot ENV_Z4_Decor2 est charge, A utilise les trois Cycas (tronc lisse, couronne en eventail, crosse), B le Squelette_Gros (os de 4 a 7, 120 de long),
-- D le Nid_Panier (panier tresse de 80 de large) ; sinon les anciens maillages (Fougere_A a C, Squelette, Nid) restent en REPLI. Memes positions, meme reserve plate.
-- A lancer APRES l'import des FBX (Os, Fougeres, Falaises, Decor2). Sans eux, le script le dit et ne pose rien. N'ecrit que dans le pilote ; remplace l'ancien dossier Rue (3 petites empreintes de 00).
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote or not pilote:FindFirstChild("Sol") then
	note("[Z4 04] ARRET : pilote absent : lancer zone4_00_sol_et_rue.luau d'abord. Rien n'a ete touche.")
	return fin()
end
local cyc = { A = findRoot("ENV_Z4_Cycas_A"), B = findRoot("ENV_Z4_Cycas_B"), C = findRoot("ENV_Z4_Cycas_C") }
local useCyc = (cyc.A and cyc.B and cyc.C) and true or false
local squelNew, nestNew = findRoot("ENV_Z4_Squelette_Gros"), findRoot("ENV_Z4_Nid_Panier")
local fern = useCyc and {} or { A = need("ENV_Z4_Fougere_A"), B = need("ENV_Z4_Fougere_B"), C = need("ENV_Z4_Fougere_C") }
local rock = { A = need("ENV_Z4_Rocher_A"), B = need("ENV_Z4_Rocher_B"), C = need("ENV_Z4_Rocher_C") }
local squel = squelNew or need("ENV_Z4_Squelette")
local nest = nestNew or need("ENV_Z4_Nid")
local egg, tuskA = need("ENV_Z4_Oeuf"), need("ENV_Z4_Defense_A")
local mare, geyser = need("ENV_Z4_Mare"), need("ENV_Z4_Geyser")
if #missing > 0 then
	note(("[Z4 04] ARRET : maillages absents : %s. Importer les FBX (voir MAP-011), puis relancer. Rien n'a ete touche."):format(table.concat(missing, ", ")))
	return fin()
end

local box = Instance.new("Folder")
box.Name = "Z4_Grappes"
local TURQ = { Taches = "2BB5A6" }
local ROC = { Roche = "C98A5E" }
local BONE = "D2BE95"                         -- os creme (entre EBDCB4 et C9B48A), gris chaud qui tient sous le Lighting violet : jamais blanc
local BONEC = { Os = BONE, Crane = BONE, Defense = BONE, Base = BONE }
local EGGSHELL = "DDC99B"          -- petits rochers en roche claire (palette), pour qu'ils se detachent du mur brun et de l'herbe
note(("[Z4 04] maillages : cycas %s ; squelette %s ; nid %s."):format(useCyc and "Decor2 (Cycas A a C, tronc lisse)" or "anciens (Fougere A a C, REPLI)", squelNew and "Decor2 (Squelette_Gros)" or "ancien (REPLI)", nestNew and "Decor2 (Nid_Panier)" or "ancien (REPLI)"))

-- trone epaissi : la Trunk de chaque fougere est elargie de 1,5 (x, z) autour de son axe, la hauteur ne change pas ; le pied reste au sol
local function fatTrunk(m, f)
	for _, d in m:GetDescendants() do
		if d:IsA("MeshPart") and (d.Name:gsub("%.%d+$", "")) == "Trunk" then
			d.Size = Vector3.new(d.Size.X * f, d.Size.Y, d.Size.Z * f)
		end
	end
end

-- A : trio serre, couronnes qui se recouvrent comme sur la planche ; couronne a plus de 35 du sol, hors de la reserve plate (x <= 1146)
local GA = fold(box, "Grappe_A_Fougeres")
if useCyc then
	-- 10/12 : UN grand cycas (A, echelle 0,85 : 58 de haut pour 76 de couronne) + 2 petits (B 0,45 : 26 de haut pour 37 de couronne ; C 0,38 : 19 pour 29), a x <= 1146 (hors reserve plate) ;
	-- les petits restent a z >= 104 (couloir des passants z 72 a 79 degage)
	place(cyc.A, GA, "Cycas_A", 1056, 0, 120, math.rad(20), { k = 0.85, drop = 1 })
	place(cyc.B, GA, "Cycas_B", 1094, 0, 108, math.rad(140), { k = 0.45, drop = 0.6 })
	place(cyc.C, GA, "Cycas_C", 1100, 0, 142, math.rad(260), { k = 0.38, drop = 0.5 })
else
	fatTrunk(place(fern.A, GA, "Fougere_A", 1062, 0, 118, math.rad(20), { h = 78, drop = 1 }), 1.5)
	fatTrunk(place(fern.B, GA, "Fougere_B", 1088, 0, 112, math.rad(140), { h = 66, drop = 1 }), 1.5)
	fatTrunk(place(fern.C, GA, "Fougere_C", 1100, 0, 140, math.rad(260), { h = 58, drop = 1 }), 1.5)
end
place(rock.A, GA, "Rocher_A1", 1040, 0, 94, math.rad(30), { len = 18, drop = 0.8, colors = ROC })
place(rock.B, GA, "Rocher_A2", 1032, 0, 146, math.rad(100), { len = 13, drop = 0.8, colors = ROC })

-- B : squelette de 88 de long (10/12 : reduit de 120 a 88), crane vers +x ; queue a l'ouest
local GB = fold(box, "Grappe_B_Squelette")
local head = dirBase(squel, "Crane", "Os")
local yawS = head and (angleOf(Vector3.new(1, 0, 0)) - angleOf(head)) or 0
place(squel, GB, "Squelette_Rex", 1074, 0, -122, yawS, { len = squelNew and 88 or 86, drop = 0.5, colors = BONEC })
place(rock.C, GB, "Rocher_B1", 1128, 0, -98, math.rad(70), { len = 16, drop = 0.8, colors = ROC })
place(rock.A, GB, "Rocher_B2", 1024, 0, -100, math.rad(210), { len = 11, drop = 0.8, colors = ROC })

-- C : mare de 84 de large (profondeur 57, bord a 9 de haut), geyser au milieu (vapeur posee par le script 06), 2 rochers
local GC = fold(box, "Grappe_C_Mare")
place(mare, GC, "Mare", 1376, 0, 112, 0, { len = 84, drop = 0.2 })
place(geyser, GC, "Geyser", 1376, 2, 112, math.rad(40), { len = 26, colors = ROC })
place(rock.C, GC, "Rocher_C1", 1431, 0, 100, math.rad(200), { len = 18, drop = 0.8, colors = ROC })
place(rock.B, GC, "Rocher_C2", 1322, 0, 98, math.rad(310), { len = 13, drop = 0.8, colors = ROC })

-- D : nid de 80 de large, 5 oeufs, 4 defenses (2 de chaque cote, penchees vers le centre), 2 rochers
local GD = fold(box, "Grappe_D_Nid")
local NX, NZ = 1368, -130            -- 10/12 : decale de 8 vers l'ouest (le nid entrait dans l'angle SE du mur), sans lacet (boite de 80 de large)
place(nest, GD, "Nid_D", NX, 0, NZ, 0, { len = 80, drop = 0.4, colors = nestNew and { Fond = "5E3B1E" } or nil })
local EGGS = {
	{ "Oeuf_D1", -13, -8, 24, 20, nil }, { "Oeuf_D2", 11, -12, 26, 100, TURQ }, { "Oeuf_D3", 15, 8, 22, 200, nil },
	{ "Oeuf_D4", -9, 13, 25, 300, TURQ }, { "Oeuf_D5", 0, 0, 30, 60, nil },
}
for _, e in EGGS do
	place(egg, GD, e[1], NX + e[2], 4, NZ + e[3], math.rad(e[5]), { h = e[4], colors = { Coque = EGGSHELL, Taches = e[6] and e[6].Taches or nil } })
end
-- defenses : le sens de courbure est lu sur le maillage (centre de « Defense » par rapport a « Base »), puis le lacet les fait se refermer vers le centre du nid
local cA, cB = centerOf(tuskA, "Defense"), centerOf(tuskA, "Base")
local curveSign = (cA and cB and (cA.X - cB.X) < 0) and -1 or 1
local function tuskToward(name, x, z, tx, tz)
	local u = Vector3.new(tx - x, 0, tz - z).Unit
	place(tuskA, GD, name, x, 0, z, angleOf(u) - angleOf(Vector3.new(curveSign, 0, 0)), { anchor = "Base", h = 38, drop = 1.5, colors = BONEC })
end
-- 10/12 : les 4 defenses sont sur la moitie du nid qui regarde la rue (rayon 52, angles 25, 70, 110 et 155 degres depuis +x vers la rue) et se referment vers le centre : de la chaussee, a
-- hauteur d'yeux, on les voit au-dessus du bord du nid (avant : D1, D3 et D4 etaient derriere lui, 0 vue sur 36). Rien d'autre ne change (38 de haut, memes oeufs).
for i, a in { 25, 70, 110, 155 } do
	tuskToward(("Defense_D%d"):format(i), NX + 52 * math.cos(math.rad(a)), NZ + 52 * math.sin(math.rad(a)), NX, NZ)
end
place(rock.B, GD, "Rocher_D1", 1320, 0, -150, math.rad(40), { len = 14, drop = 0.8, colors = ROC })
place(rock.C, GD, "Rocher_D2", 1428, 0, -128, math.rad(160), { len = 15, drop = 0.8, colors = ROC })

-- R : piste d'empreintes (talon + 3 orteils, a plat) ; orteils vers +x : lacet -90 degres ; pas de 52, alternees z -24 / +22
local RU = fold(box, "Rue_Empreintes")
local SC = 2.3
local PISTE = {
	{ 1030, -24, -84 }, { 1082, 22, -96 }, { 1136, -26, -88 }, { 1188, 24, -94 }, { 1242, -22, -86 }, { 1296, 26, -92 }, { 1350, -24, -84 }, { 1404, 22, -96 },
}
for i, e in PISTE do
	local cf = CFrame.new(e[1], 0.1, e[2]) * CFrame.Angles(0, math.rad(e[3]), 0)
	local function loc(dx, dz, a) return cf * CFrame.new(dx * SC, 0, dz * SC) * CFrame.Angles(0, math.rad(a), 0) end
	mk(RU, ("Empreinte_%d_Talon"):format(i), 0, 0, 0, 7 * SC, 0.12, 6 * SC, "8F4F2B", "D", { cf = loc(0, 4.5, 0) })
	mk(RU, ("Empreinte_%d_Orteil_G"):format(i), 0, 0, 0, 2.8 * SC, 0.12, 8 * SC, "8F4F2B", "D", { cf = loc(-4.2, -3.5, 18) })
	mk(RU, ("Empreinte_%d_Orteil_C"):format(i), 0, 0, 0, 2.8 * SC, 0.12, 9.5 * SC, "8F4F2B", "D", { cf = loc(0, -4.5, 0) })
	mk(RU, ("Empreinte_%d_Orteil_D"):format(i), 0, 0, 0, 2.8 * SC, 0.12, 8 * SC, "8F4F2B", "D", { cf = loc(4.2, -3.5, -18) })
end

local parts, scripts, highlights, tags = stats(box)
local out_, plate = 0, 0
for _, d in box:GetDescendants() do
	if d:IsA("BasePart") then
		local b = bounds(d)
		if b[1] < X0 - 0.5 or b[2] > X1 + 0.5 or math.abs(((b[5] + b[6]) / 2)) > 150 then out_ += 1 end
		-- reserve plate : x 1148 a 1298, |z| 66 a 107,5, rien de plus de 2 de haut
		if d:IsA("MeshPart") and b[4] > 2 and b[2] > 1148 and b[1] < 1298 and ((b[5] < 107.5 and b[6] > 66) or (-b[6] < 107.5 and -b[5] > 66)) then plate += 1; note("   RESERVE : " .. d:GetFullName()) end
	end
end
note(("1. 4 grappes + piste : %d pieces (dont 32 d'empreintes), %d script, %d Highlight, %d tag ; %d piece(s) hors de la zone ou au-dela du trottoir (|z| 150) ; %d MeshPart dans la reserve plate (attendu 0)."):format(parts, scripts, highlights, tags, out_, plate))
-- boite de chaque grande piece : la couronne des fougeres doit rester a x <= 1146 et a plus de 35 du sol sur le couloir des passants (z 72 a 79)
for _, g in { GA, GB, GC, GD } do
	for _, f in g:GetChildren() do
		if f:IsA("Model") and not f.Name:match("^Rocher") and not f.Name:match("^Oeuf") then
			local mn, mx = aabbOf(meshParts(f))
			note(("   %s : x %.0f a %.0f, y %.0f a %.0f, z %.0f a %.0f."):format(f.Name, mn.X, mx.X, mn.Y, mx.Y, mn.Z, mx.Z))
		end
	end
end

if DRY_RUN then
	box:Destroy()
	note("[Z4 04] DRY_RUN termine : rien n'a ete ecrit.")
else
	CS:SetWaypoint("zone4_04 debut")
	local nm, n = backup(pilote)
	note(("   sauvegarde : MapBackups/%s (%d descendants)."):format(nm, n))
	local old = pilote:FindFirstChild("Z4_Grappes")
	if old then old:Destroy() end
	local oldRue = pilote:FindFirstChild("Rue")           -- les 3 petites empreintes du script 00 : remplacees par la piste ci-dessus
	if oldRue then oldRue:Destroy(); note("   ancien dossier Rue (3 empreintes) retire.") end
	box.Parent = pilote
	local moved = storeImports()
	if moved > 0 then note(("   %d import(s) ENV_Z4_* ranges dans ServerStorage/Assets/Env/Zone4_Prehistoire."):format(moved)) end
	CS:SetWaypoint("zone4_04 fin")
	note("[Z4 04] grappes posees. Sauvegarder le .rbxl, ajouter la ligne du journal de Studio.")
end
return fin()
