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

-- MAP-017 (09/12) : relief refait d'apres planche_rue_v1.png. Un MUR DE CANYON CONTINU des deux cotes (deux couches de falaises qui se recouvrent, la mer ne se voit plus entre elles)
-- et un volcan plus pres de l'axe, dans l'intervalle est nord (x 1304 a 1448), derriere la mare. La rue continue vers la zone 5 au-dela de 1448 : rien ne coupe la chaussee ni les trottoirs.
-- Maillages Blender a facettes (ENV_Z4_Volcan et ENV_Z4_Falaise_A a D deja publies), sans collision ni ombre. A lancer APRES l'import des FBX (ranges dans ServerStorage/Assets/Env/Zone4_Prehistoire).
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote or not pilote:FindFirstChild("Sol") then
	note("[Z4 03] ARRET : pilote absent : lancer zone4_00_sol_et_rue.luau d'abord. Rien n'a ete touche.")
	return fin()
end
local volcan = need("ENV_Z4_Volcan")
local tplF = { A = need("ENV_Z4_Falaise_A"), B = need("ENV_Z4_Falaise_B"), C = need("ENV_Z4_Falaise_C"), D = need("ENV_Z4_Falaise_D") }
if #missing > 0 then
	note(("[Z4 03] ARRET : maillages absents : %s. Importer ENV_Z4_Volcan.fbx et ENV_Z4_Falaises.fbx (Importateur 3D, reglages par defaut), puis relancer. Rien n'a ete touche."):format(table.concat(missing, ", ")))
	return fin()
end

local box = Instance.new("Folder")
box.Name = "Z4_Relief"
local F = fold(box, "Falaises")
-- rapport profondeur / largeur des 4 modules (mesure sur les boites Blender : 76,2 x 50,3 / 77,5 x 46,6 / 80,6 x 40,7 / 76,8 x 50,3)
local DEP = { A = 50.33 / 76.2, B = 46.58 / 77.47, C = 40.73 / 80.58, D = 50.25 / 76.8 }
-- 09/12 : la roche est reechauffee (8A5638 au lieu de 82523F) : sous le Lighting violet la capture v2 virait au mauve, la planche est brun-rouge chaud
local ROCHE = { Roche = "8A5638" }
-- { module, x du centre, cote (+1 nord / -1 sud), z du bord avant (cote rue), largeur en x }
-- couche du fond : bord avant a z 286, derriere les magasins (leur salle finit a z 279) ; 7 modules par cote qui se recouvrent de 10 a 22, de x 998 a 1448 d'un seul tenant
-- couche de devant : bord avant a z 186, seulement dans les deux intervalles entre les magasins et la coupure (x 998 a 1143 et 1303 a 1448) ; l'intervalle est nord appartient au volcan
local ZR, ZF = 286, 186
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
note(("1. falaises : %d modules en 2 couches (fond : 14 modules continus de x 998 a 1448 ; devant : 6 dans les intervalles), roche brune chaude #8A5638, sans collision ni ombre."):format(#MOD))

-- volcan : pres de l'axe sans toucher la rue. Centre (1376 ; 205), largeur 144 (x 1304 a 1448, collee a la fin de la zone), hauteur environ 157.
-- Son bord le plus bas arrive a z 133 (la pente haute commence vers z 150) : les trottoirs et la chaussee restent libres, la rue passe sous lui vers la zone 5 sans qu'il la ferme.
local VX, VZ = 1376, 205
local V = place(volcan, box, "Volcan", VX, 0, VZ, 0, { len = 144, drop = 1 })
V.Parent = box
local vmn, vmx = aabbOf(meshParts(V))
note(("2. volcan : boite x %.0f a %.0f, y %.0f a %.0f, z %.0f a %.0f (centre x %d, z %d)."):format(vmn.X, vmx.X, vmn.Y, vmx.Y, vmn.Z, vmx.Z, VX, VZ))
V:SetAttribute("CratereY", vmx.Y)
V:SetAttribute("CratereX", (vmn.X + vmx.X) / 2)
V:SetAttribute("CratereZ", (vmn.Z + vmx.Z) / 2)

local parts, scripts, highlights, tags = stats(box)
local inside = 0
for _, d in box:GetDescendants() do
	if d:IsA("BasePart") then
		local b = bounds(d)
		if b[1] < X0 - 0.5 or b[2] > X1 + 0.5 then inside += 1 end
	end
end
note(("3. relief : %d pieces (MeshPart), %d script, %d Highlight, %d tag ; %d piece(s) hors de x %d a %d."):format(parts, scripts, highlights, tags, inside, X0, X1))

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
