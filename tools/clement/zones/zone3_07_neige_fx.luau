--!nocheck
-- Zone 3 Noel, script 07 : NEIGE ET FUMEE (map-zones, 08/12). Genere par Zone3_noel/_src/gen_z3_suite.py : ne pas editer ici, changer z3model.py.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, APRES zone3_00 et zone3_01 (et les scripts precedents de la suite, dans l'ordre).
-- Rejouable : sauvegarde le pilote entier dans ServerStorage/MapBackups/<date>_zone3_<numero>_<nom> (suffixe _n si le nom existe), puis refait SES pieces. Ne touche que Workspace/_PROTO_ZONE3_NOEL.
-- Aucun script, aucun Highlight, aucun tag, aucun attribut de jeu. Lighting, Terrain et les 4 dossiers d'Ironix intacts.
-- Contenu : la neige qui tombe (UN ParticleEmitter natif sur une piece invisible au-dessus de la zone 3, texture livree avec le client, aucun script) et la fumee des cheminees (un ParticleEmitter par cheminee).
--   Reglage telephone et allumage dans la zone 3 seulement : a la charge du code (attributs RateBureau et RateMobile poses sur la piece). Rien d'autre.
local DATE, STEP_ID, STEP_NAME, STEP_FOLDER = "2026-12-08", "07", "neige_fx", "Z3_NeigeFX"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE3_NOEL"
local SUBNAME = nil          -- sous-modele de chaque magasin recevant les pieces de ce script (nil : dossier du pilote)
local EXPECTED = 0

local out = {}
local function note(s) table.insert(out, s) end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z3 %s] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(STEP_ID, game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote or not pilote:FindFirstChild("GAB_Magasin_Nord") or not pilote:FindFirstChild("GAB_Magasin_Sud") then
	note(("[Z3 %s] ARRET : %s (ou ses deux magasins GAB_) est absent : lancer zone3_01_gabarit.luau d'abord. Rien n'a ete touche."):format(STEP_ID, PILOTE))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local MS = game:GetService("MaterialService")
local SS = game:GetService("ServerStorage")
CS:SetWaypoint("zone3_" .. STEP_ID .. " debut")

-- ---------------------------------------------------------------- sauvegarde du pilote
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = ("%s_zone3_%s_%s"):format(DATE, STEP_ID, STEP_NAME)
local nm, k = bname, 1
while mb:FindFirstChild(nm) do k += 1; nm = bname .. "_" .. k end
local bk = pilote:Clone(); bk.Name = nm; bk.Parent = mb
note(("sauvegarde : MapBackups/%s (%d descendants)."):format(nm, #bk:GetDescendants()))

-- ---------------------------------------------------------------- aides de construction
local MATS = {
	T = { Enum.Material.Plastic, "Studs" }, S = { Enum.Material.SmoothPlastic, "" }, N = { Enum.Material.Neon, "" }, G = { Enum.Material.Glass, "" },
	W = { Enum.Material.Snow, "" }, I = { Enum.Material.Ice, "" }, A = { Enum.Material.Sand, "" }, D = { Enum.Material.DiamondPlate, "" },
}
local STUDS_OK = MS:FindFirstChild("Studs") ~= nil
local function hex(h) return Color3.fromHex(h) end

local function addText(p, t)
	local g = Instance.new("SurfaceGui")
	g.Name = "Gui_" .. t[2]
	g.Face = Enum.NormalId[t[2]]
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = t[5]
	g.LightInfluence = 0.3
	g.MaxDistance = 700
	g.Parent = p
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromScale(t[6], t[7])
	l.Size = UDim2.fromScale(t[8], t[9])
	l.Text = t[1]
	l.TextScaled = true
	l.TextWrapped = true
	l.Font = Enum.Font[t[4]]
	l.TextColor3 = hex(t[3])
	l.Parent = g
end

local function build(parent, r)
	local p = Instance.new(r[2] == "W" and "WedgePart" or "Part")
	p.Name = r[1]
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = Vector3.new(r[6], r[7], r[8])
	local cf = CFrame.new(r[3], r[4], r[5])
	if r[9] ~= 0 then cf = cf * CFrame.Angles(0, math.rad(r[9]), 0) end
	if r[14] ~= 0 then cf = cf * CFrame.Angles(0, 0, math.rad(r[14])) end
	p.CFrame = cf
	p.Color = hex(r[10])
	local mm = MATS[r[11]]
	p.Material = mm[1]
	if mm[2] ~= "" and STUDS_OK then p.MaterialVariant = mm[2] end
	p.Transparency = r[12]
	local fl = r[13]
	p.CanCollide = bit32.band(fl, 1) ~= 0
	p.CastShadow = bit32.band(fl, 2) ~= 0
	p.CanQuery = bit32.band(fl, 4) == 0
	p.CanTouch = false
	if string.sub(r[1], 1, 5) == "Egout" then p.Shape = Enum.PartType.Cylinder end
	if r[15] then addText(p, r[15]) end
	if r[16] then
		local l = Instance.new("PointLight")
		l.Color = hex(r[16][1]); l.Range = r[16][2]; l.Brightness = r[16][3]; l.Shadows = false
		l.Parent = p
	end
	p.Parent = parent
	return p
end

-- ---------------------------------------------------------------- nettoyage de ce que ce script refait
local stepFolder = pilote:FindFirstChild(STEP_FOLDER)
if stepFolder then stepFolder:Destroy() end
stepFolder = Instance.new("Folder"); stepFolder.Name = STEP_FOLDER; stepFolder.Parent = pilote
if SUBNAME then
	for _, sn in { "GAB_Magasin_Nord", "GAB_Magasin_Sud" } do
		local old = pilote[sn]:FindFirstChild(SUBNAME)
		if old then old:Destroy() end
	end
end
local cache = {}
local function folderFor(path)
	if cache[path] then return cache[path] end
	local first, rest = path:match("^([^/]+)/?(.*)$")
	local base
	local store = pilote:FindFirstChild(first)
	if store and store:IsA("Model") and SUBNAME then
		base = store:FindFirstChild(SUBNAME)
		if not base then base = Instance.new("Model"); base.Name = SUBNAME; base.Parent = store end
	else
		base = stepFolder
		for seg in path:gmatch("[^/]+") do
			local c = base:FindFirstChild(seg)
			if not c then c = Instance.new("Folder"); c.Name = seg; c.Parent = base end
			base = c
		end
	end
	cache[path] = base
	return base
end

local DATA = {}


local n, tri = 0, 0
for _, fn in DATA do
	local path, rows = fn()
	local dest = folderFor(path)
	for _, r in rows do
		build(dest, r)
		n += 1
		tri += (r[2] == "W") and 8 or 12
	end
end
note(("%d pieces posees (attendu %d)%s, environ %d triangles."):format(n, EXPECTED, n == EXPECTED and "" or " : ECART", tri))

local Z0, Z1 = 3030, 3324
local fx = stepFolder
-- ---------------------------------------------------------------- neige : une seule piece, un seul emetteur (volume 294 x 280 a 85 de haut)
local sn = Instance.new("Part")
sn.Name = "Neige_Emetteur"
sn.Anchored = true; sn.CanCollide = false; sn.CanQuery = false; sn.CanTouch = false; sn.CastShadow = false; sn.Transparency = 1
sn.Size = Vector3.new(Z1 - Z0, 1, 280); sn.Position = Vector3.new((Z0 + Z1) / 2, 88, 0)
sn:SetAttribute("RateBureau", 160); sn:SetAttribute("RateMobile", 55); sn:SetAttribute("Note", "Neige de la zone 3 : couper ou reduire (RateMobile) sur telephone, allumer seulement dans la zone 3.")
sn.Parent = fx
local e = Instance.new("ParticleEmitter")
e.Name = "Neige"
e.Texture = "rbxasset://textures/particles/SquareParticle.png"
e.Rate = 160
e.Lifetime = NumberRange.new(9, 11)
e.Speed = NumberRange.new(8, 11)
e.EmissionDirection = Enum.NormalId.Bottom
e.SpreadAngle = Vector2.new(6, 6)
e.Shape = Enum.ParticleEmitterShape.Box
e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
e.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
e.Acceleration = Vector3.new(1.5, 0, 0.5)
e.Drag = 0
e.RotSpeed = NumberRange.new(-60, 60)
e.Rotation = NumberRange.new(0, 360)
e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0.4) })
e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.06, 0.15), NumberSequenceKeypoint.new(0.9, 0.2), NumberSequenceKeypoint.new(1, 1) })
e.Color = ColorSequence.new(Color3.fromHex("FFFFFF"))
e.LightEmission = 0.15
e.LightInfluence = 0.6
e.Orientation = Enum.ParticleOrientation.FacingCamera
e.Parent = sn
note("1. neige : 1 piece invisible (294 x 280 a y 88) + 1 ParticleEmitter, Rate 160 (RateMobile 55 pour Cantin).")
-- ---------------------------------------------------------------- fumee des cheminees
local SMOKE = {{"Fumee_Chem1",3137,92.6,150},{"Fumee_Chem2",3197,94.6,160},{"Fumee_Chem3",3101,84.6,140},{"Fumee_ChemP1",3109,92.6,-160},{"Fumee_ChemP2",3225,92.6,-160},{"Fumee_Maison_N1_Ch",3058.314,68.6,152.4},{"Fumee_Maison_N2_Ch",3077.592,59.6,152.4},{"Fumee_Maison_S4_Ch",3079.201,65.6,-152.4},{"Fumee_Maison_N5_Ch",3255.581,65.6,152.4},{"Fumee_Maison_N6_Ch",3276.74,60.6,152.4},{"Fumee_Maison_S7_Ch",3256.985,67.6,-152.4},{"Fumee_Maison_S8_Ch",3274.459,58.6,-152.4},{"Fumee_Maison_S9_Ch",3295.056,64.6,-152.4},{"Fumee_Maison_S10_Ch",3311.499,62.6,-152.4}}
local sf = Instance.new("Folder"); sf.Name = "Fumees"; sf.Parent = fx
for _, s in SMOKE do
	local p = Instance.new("Part")
	p.Name = s[1]; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Transparency = 1
	p.Size = Vector3.new(2, 0.5, 2); p.Position = Vector3.new(s[2], s[3], s[4])
	p.Parent = sf
	local fe = Instance.new("ParticleEmitter")
	fe.Name = "Vapeur"
	fe.Texture = "rbxasset://textures/particles/smoke_main.dds"
	fe.Rate = 3
	fe.Lifetime = NumberRange.new(5, 7)
	fe.Speed = NumberRange.new(3, 4.5)
	fe.EmissionDirection = Enum.NormalId.Top
	fe.SpreadAngle = Vector2.new(10, 10)
	fe.Acceleration = Vector3.new(1.2, 0.4, 0.3)
	fe.Rotation = NumberRange.new(0, 360)
	fe.RotSpeed = NumberRange.new(-15, 15)
	fe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(1, 5.5) })
	fe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(0.7, 0.8), NumberSequenceKeypoint.new(1, 1) })
	fe.Color = ColorSequence.new(Color3.fromHex("F4F6FA"))
	fe.LightInfluence = 0.8
	fe.Parent = p
end
note(("2. fumee : %d cheminees, un ParticleEmitter chacune (Rate 3)."):format(#SMOKE))

-- ---------------------------------------------------------------- controles de fin
local scripts, highlights, tags, parts = 0, 0, 0, 0
local CollectionService = game:GetService("CollectionService")
for _, d in pilote:GetDescendants() do
	if d:IsA("LuaSourceContainer") then scripts += 1 end
	if d:IsA("Highlight") then highlights += 1 end
	if d:IsA("BasePart") then parts += 1 end
	if #CollectionService:GetTags(d) > 0 then tags += 1 end
end
note(("pilote entier : %d pieces, %d script, %d Highlight, %d tag."):format(parts, scripts, highlights, tags))
CS:SetWaypoint("zone3_" .. STEP_ID .. " fin")
note(("[Z3 %s] fait. Sauvegarder le .rbxl, ajouter la ligne du journal de Studio."):format(STEP_ID))
return fin()
