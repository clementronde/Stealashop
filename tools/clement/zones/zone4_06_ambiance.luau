--!nocheck
-- Zone 4 Prehistoire : ambiance (particules natives, Lighting intact)
-- Zone 4 Prehistoire (MAP-011, etape 4), script 06. Genere par tools/clement/zones/_src_zone4/build.py : ne pas editer ici, changer les fragments *.lua de _src_zone4.
-- Coordonnees DE LA MAP (repere du placement MAP-012) : la zone 4 va de x 998 (fin de la neige de la zone 3) a x 1448 ; rue en z = 0 ; dessus du sol y = 0.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, dans l'ordre (voir MAP-011.md). DRY_RUN = true par defaut : tout est calcule et compte, rien n'est ecrit.
-- Garde DEV par PlaceId. Sauvegarde du pilote dans ServerStorage/MapBackups/<date>_zone4_06_ambiance avant toute ecriture. ChangeHistoryService.
-- Ne touche que Workspace/_PROTO_ZONE4_PREHISTOIRE. Aucun Script, aucun Highlight, aucun tag, Lighting / Terrain / 4 dossiers d'Ironix intacts.
local DRY_RUN = true
local DATE = "2026-12-09"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE4_PREHISTOIRE"
local X0, X1, XC = 998, 1448, 1223          -- debut, fin, centre des magasins (vitres x 1184,5 a 1261,5)
local STEP_ID, STEP_NAME = "06", "ambiance"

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

-- Ambiance de la zone : particules NATIVES sans script (cendres et braises du cratere, vapeur du geyser). Le Lighting n'est pas touche (pas d'Atmosphere, pas de ColorCorrection :
-- les valeurs proposees a Cantin sont dans l'attribut Ambiance_Proposee du pilote). Aucun Highlight, aucune autre lumiere que les 2 PointLight de chaque magasin (4 au total).
-- A lancer APRES zone4_03 (volcan) et zone4_04 (geyser). Les emetteurs sont sur des pieces d'ancrage invisibles (CanQuery coupe).
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote then
	note("[Z4 06] ARRET : pilote absent. Rien n'a ete touche.")
	return fin()
end
local box = Instance.new("Folder")
box.Name = "Z4_Ambiance"
local relief = pilote:FindFirstChild("Z4_Relief")
local volc = relief and relief:FindFirstChild("Volcan")
local craterY = (volc and volc:GetAttribute("CratereY")) or 201
local craterX = (volc and volc:GetAttribute("CratereX")) or 1355      -- 10/12 : volcan de fond derriere le mur nord (x 1262 a 1448, z 326 a 564, sommet y 201)
local craterZ = (volc and volc:GetAttribute("CratereZ")) or 445
if not volc then note("   volcan absent (zone4_03 pas lance) : cratere suppose a y 201, x 1355, z 445.") end
local geyserTop = 8
local gy = pilote:FindFirstChild("Z4_Grappes") and pilote.Z4_Grappes:FindFirstChild("Grappe_C_Mare") and pilote.Z4_Grappes.Grappe_C_Mare:FindFirstChild("Geyser")
local geyserX, geyserZ = 1376, 112
if gy then
	local mn, mx = aabbOf(meshParts(gy))
	geyserTop = mx.Y; geyserX = (mn.X + mx.X) / 2; geyserZ = (mn.Z + mx.Z) / 2
else
	note("   geyser absent (zone4_04 pas lance) : sommet suppose a y 8.")
end

local function anchor(name, x, y, z)
	local p = mk(box, name, x, y, z, 1, 1, 1, "FFFFFF", "S", { tr = 1, query = false })
	return p
end
local function emitter(parent, name, props)
	local e = Instance.new("ParticleEmitter")
	e.Name = name
	for k, v in props do e[k] = v end
	e.Parent = parent
	return e
end
-- cendres : colonne grise chaude qui monte et s'etale (grosses particules lentes)
local a1 = anchor("Ancre_Cendres", craterX, craterY + 1, craterZ)
emitter(a1, "Cendres", {
	Rate = 9, Lifetime = NumberRange.new(9, 14), Speed = NumberRange.new(10, 16), SpreadAngle = Vector2.new(18, 18), Acceleration = Vector3.new(6, 1, 2),
	Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-8, 8), LightEmission = 0, LightInfluence = 1,
	Color = ColorSequence.new(hex("8C7B6B"), hex("4E3F36")),
	Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 26), NumberSequenceKeypoint.new(0.5, 54), NumberSequenceKeypoint.new(1, 86) }),     -- 10/12 : x1,6 (le volcan est a 430 de la rue)
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.7, 0.75), NumberSequenceKeypoint.new(1, 1) }),
	EmissionDirection = Enum.NormalId.Top,
})
-- braises : petits points orange qui jaillissent du cratere
local a2 = anchor("Ancre_Braises", craterX, craterY - 4, craterZ)
emitter(a2, "Braises", {
	Rate = 5, Lifetime = NumberRange.new(3, 5), Speed = NumberRange.new(24, 38), SpreadAngle = Vector2.new(28, 28), Acceleration = Vector3.new(0, -10, 0),
	LightEmission = 1, LightInfluence = 0, Color = ColorSequence.new(hex("FF8A3D"), hex("E23B1E")),
	Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.4), NumberSequenceKeypoint.new(1, 0.2) }),
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
	EmissionDirection = Enum.NormalId.Top,
})
-- vapeur du geyser : blanc chaud
local a3 = anchor("Ancre_Vapeur", geyserX, geyserTop, geyserZ)
emitter(a3, "Vapeur", {
	Rate = 9, Lifetime = NumberRange.new(3, 4.5), Speed = NumberRange.new(14, 22), SpreadAngle = Vector2.new(8, 8), Acceleration = Vector3.new(0, 2, 0),
	Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-20, 20), LightEmission = 0.1, LightInfluence = 1,
	Color = ColorSequence.new(hex("F2E6D0"), hex("D9C8AA")),
	Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 4), NumberSequenceKeypoint.new(1, 16) }),
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) }),
	EmissionDirection = Enum.NormalId.Top,
})
note("1. ambiance : 3 emetteurs natifs (cendres, braises, vapeur), 3 pieces d'ancrage invisibles ; aucune lumiere ajoutee ; Lighting intact.")

local parts, scripts, highlights, tags = stats(box)
local lights = 0
for _, d in pilote:GetDescendants() do if d:IsA("PointLight") then lights += 1 end end
note(("2. %d piece(s), %d script, %d Highlight, %d tag ; PointLight dans tout le pilote : %d (4 au plus)."):format(parts, scripts, highlights, tags, lights))

if DRY_RUN then
	box:Destroy()
	note("[Z4 06] DRY_RUN termine : rien n'a ete ecrit.")
else
	CS:SetWaypoint("zone4_06 debut")
	local nm, n = backup(pilote)
	note(("   sauvegarde : MapBackups/%s (%d descendants)."):format(nm, n))
	local old = pilote:FindFirstChild("Z4_Ambiance")
	if old then old:Destroy() end
	box.Parent = pilote
	CS:SetWaypoint("zone4_06 fin")
	note("[Z4 06] ambiance posee. Les particules ne naissent pas si une fenetre Roblox Player est devant Studio. Sauvegarder le .rbxl, ajouter la ligne du journal de Studio.")
end
return fin()
