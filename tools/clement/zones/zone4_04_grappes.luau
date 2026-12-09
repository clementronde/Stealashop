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
			local hx = (colorsOverride and colorsOverride[d.Name]) or COLORS[d.Name] or "B3A08C"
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

-- Les 4 grappes (un grand repere + 2 ou 3 petits, sol vide entre elles) : maillages Blender, aucune piece de decor en plus.
--   A : 3 fougeres geantes (cycas a crosse, h 55 a 70) + 1 rocher            ouest, trottoir nord
--   B : squelette de T-Rex (62 de long, crane vers l'ouest) + nid de 3 oeufs + 1 rocher   ouest, trottoir sud
--   C : mare turquoise + geyser + 2 rochers                                   est, trottoir nord
--   D : nid d'oeufs geants (5) + 3 cotes de mammouth + 1 crane de mammouth   est, trottoir sud
-- A lancer APRES l'import des FBX ENV_Z4_Os.fbx, ENV_Z4_Fougeres.fbx et ENV_Z4_Falaises.fbx (rochers, mare, geyser). Sans eux, le script le dit et ne pose rien.
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote or not pilote:FindFirstChild("Sol") then
	note("[Z4 04] ARRET : pilote absent : lancer zone4_00_sol_et_rue.luau d'abord. Rien n'a ete touche.")
	return fin()
end
local fern = { A = need("ENV_Z4_Fougere_A"), B = need("ENV_Z4_Fougere_B"), C = need("ENV_Z4_Fougere_C") }
local rock = { A = need("ENV_Z4_Rocher_A"), B = need("ENV_Z4_Rocher_B"), C = need("ENV_Z4_Rocher_C") }
local squel, nest, egg, rib, skull = need("ENV_Z4_Squelette"), need("ENV_Z4_Nid"), need("ENV_Z4_Oeuf"), need("ENV_Z4_Cote"), need("ENV_Z4_CraneMammouth")
local mare, geyser = need("ENV_Z4_Mare"), need("ENV_Z4_Geyser")
if #missing > 0 then
	note(("[Z4 04] ARRET : maillages absents : %s. Importer les FBX (voir MAP-011), puis relancer. Rien n'a ete touche."):format(table.concat(missing, ", ")))
	return fin()
end

local box = Instance.new("Folder")
box.Name = "Z4_Grappes"
local TURQ = { Taches = "2BB5A6" }

-- A : fougeres (taille voulue en hauteur ; couronne large de 1,2 fois la hauteur, a plus de 35 studs du sol : le couloir des passants z 72-79 reste libre en bas)
local GA = fold(box, "Grappe_A_Fougeres")
place(fern.A, GA, "Fougere_A", 1046, 0, 105, math.rad(20), { h = 70, drop = 1 })
place(fern.B, GA, "Fougere_B", 1100, 0, 98, math.rad(140), { h = 62, drop = 1 })
place(fern.C, GA, "Fougere_C", 1138, 0, 108, math.rad(260), { h = 55, drop = 1 })
place(rock.A, GA, "Rocher_A", 1072, 0, 114, math.rad(30), { len = 14, drop = 0.8 })

-- B : squelette (crane vers l'ouest : sens lu sur les pieces Crane et Os), nid de 3 oeufs, rocher
local GB = fold(box, "Grappe_B_Squelette")
local head = dirXZ(squel, "Crane", "Os")
local yawS = head and (angleOf(Vector3.new(-1, 0, 0)) - angleOf(head)) or 0
place(squel, GB, "Squelette_Rex", 1062, 0, -100, yawS, { len = 64, drop = 0.5 })
place(nest, GB, "Nid_B", 1120, 0, -104, 0, { len = 20, drop = 0.3 })
place(egg, GB, "Oeuf_B1", 1117, 0.6, -106, math.rad(10), { h = 9 })
place(egg, GB, "Oeuf_B2", 1123, 0.6, -107, math.rad(80), { h = 8.2, colors = TURQ })
place(egg, GB, "Oeuf_B3", 1120, 0.6, -100.5, math.rad(150), { h = 9.6 })
place(rock.B, GB, "Rocher_B", 1141, 0, -92, math.rad(70), { len = 12, drop = 0.8 })

-- C : mare (40 x 26), geyser au milieu (la vapeur est posee par le script 06), deux rochers
local GC = fold(box, "Grappe_C_Mare")
place(mare, GC, "Mare", 1345, 0, 100, 0, { len = 40, drop = 0.2 })
place(geyser, GC, "Geyser", 1345, 1.2, 100, math.rad(40), { len = 10 })
place(rock.C, GC, "Rocher_C1", 1395, 0, 96, math.rad(200), { len = 15, drop = 0.8 })
place(rock.A, GC, "Rocher_C2", 1413, 0, 111, math.rad(310), { len = 11, drop = 0.8 })

-- D : nid d'oeufs geants (5 oeufs de 12 a 18), 3 cotes de mammouth en rang, crane de mammouth face a la rue (+z)
local GD = fold(box, "Grappe_D_Nid")
place(nest, GD, "Nid_D", 1345, 0, -100, math.rad(15), { len = 38, drop = 0.4 })
place(egg, GD, "Oeuf_D1", 1339, 1.2, -104, math.rad(20), { h = 14 })
place(egg, GD, "Oeuf_D2", 1350, 1.2, -105, math.rad(100), { h = 16, colors = TURQ })
place(egg, GD, "Oeuf_D3", 1352, 1.2, -96, math.rad(200), { h = 12 })
place(egg, GD, "Oeuf_D4", 1340, 1.2, -95, math.rad(300), { h = 13, colors = TURQ })
place(egg, GD, "Oeuf_D5", 1345.5, 1.2, -100, math.rad(60), { h = 18 })
for i, x in { 1392, 1404, 1416 } do
	place(rib, GD, ("Cote_D%d"):format(i), x, 0, -96, 0, { h = 26, drop = 0.5 })
end
local face = dirXZ(skull, "Orbites", "Crane")
local yawK = face and (angleOf(Vector3.new(0, 0, 1)) - angleOf(face)) or 0
place(skull, GD, "Crane_Mammouth_D", 1378, 0, -128, yawK, { len = 26, drop = 0.4 })

local parts, scripts, highlights, tags = stats(box)
local out_ = 0
for _, d in box:GetDescendants() do
	if d:IsA("BasePart") then
		local b = bounds(d)
		if b[1] < X0 - 0.5 or b[2] > X1 + 0.5 or math.abs(((b[5] + b[6]) / 2)) > 150 then out_ += 1 end
	end
end
note(("1. 4 grappes : %d pieces (MeshPart), %d script, %d Highlight, %d tag ; %d piece(s) hors de la zone ou au-dela du trottoir (|z| 150)."):format(parts, scripts, highlights, tags, out_))
-- couronnes de fougeres : boite de chaque modele (le couloir des passants z 72-79 doit rester libre sous y 30)
for _, f in GA:GetChildren() do
	if f.Name:match("^Fougere") then
		local mn, mx = aabbOf(meshParts(f))
		note(("   %s : x %.0f a %.0f, y %.0f a %.0f, z %.0f a %.0f."):format(f.Name, mn.X, mx.X, mn.Y, mx.Y, mn.Z, mx.Z))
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
	box.Parent = pilote
	local moved = storeImports()
	if moved > 0 then note(("   %d import(s) ENV_Z4_* ranges dans ServerStorage/Assets/Env/Zone4_Prehistoire."):format(moved)) end
	CS:SetWaypoint("zone4_04 fin")
	note("[Z4 04] grappes posees. Sauvegarder le .rbxl, ajouter la ligne du journal de Studio.")
end
return fin()
