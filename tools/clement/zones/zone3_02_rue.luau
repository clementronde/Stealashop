--!nocheck
-- Zone 3 Noel, script 02 : RUE ET ARCHE (map-zones, 08/12). Genere par Zone3_noel/_src/gen_z3_suite.py : ne pas editer ici, changer z3model.py.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, APRES zone3_00 et zone3_01 (et les scripts precedents de la suite, dans l'ordre).
-- Rejouable : sauvegarde le pilote entier dans ServerStorage/MapBackups/<date>_zone3_<numero>_<nom> (suffixe _n si le nom existe), puis refait SES pieces. Ne touche que Workspace/_PROTO_ZONE3_NOEL.
-- Aucun script, aucun Highlight, aucun tag, aucun attribut de jeu. Lighting, Terrain et les 4 dossiers d'Ironix intacts.
-- Contenu : sol et chaussee de neige (recoloration des plaques du gabarit, saturation poussee), berges de neige, traces de traineau, plaques d'egout, tirets, passage pieton, damier,
--   mots SLOW et VILLAGE peints, arche de bois « WINTER VILLAGE » (remplace les 3 volumes gris Arche_* du gabarit). Aucune piece devant les vitres.
local DATE, STEP_ID, STEP_NAME, STEP_FOLDER = "2026-12-08", "02", "rue", "Z3_Rue"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE3_NOEL"
local SUBNAME = nil          -- sous-modele de chaque magasin recevant les pieces de ce script (nil : dossier du pilote)
local EXPECTED = 182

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
DATA[#DATA + 1] = function() return "Rue/Berges", {
	{"Berge_-1_28","B",3041.825,0.8,66.224,7.649,1.6,3.743,-0.251,"F2F7FC","W",0,0,0},
	{"Berge_-1_42","B",3059.557,0.8,66.52,13.926,1.6,3.522,0.061,"F2F7FC","W",0,0,0},
	{"Berge_-1_63","B",3076.66,0.8,65.428,6.032,1.6,3.654,-5.169,"F2F7FC","W",0,0,0},
	{"Berge_-1_81","B",3095.981,0.8,65.082,8.323,1.6,2.676,5.971,"F2F7FC","W",0,0,0},
	{"Berge_-1_216","B",3231.661,0.8,65.88,10.531,1.6,3.217,-0.184,"F2F7FC","W",0,0,0},
	{"Berge_-1_233","B",3246.795,0.8,66.665,6.371,1.6,3.023,3.363,"F2F7FC","W",0,0,0},
	{"Berge_-1_246","B",3264.701,0.8,66.735,15.688,1.6,3.959,3.154,"F2F7FC","W",0,0,0},
	{"Berge_-1_272","B",3289.421,0.8,64.806,13.298,1.6,3.457,3.924,"F2F7FC","W",0,0,0},
	{"Berge_-1_292","B",3310.495,0.8,66.719,15.232,1.6,3.337,-1.617,"F2F7FC","W",0,0,0},
	{"Berge_1_28","B",3042.929,0.8,-66.987,9.858,1.6,3.296,-5.678,"F2F7FC","W",0,0,0},
	{"Berge_1_43","B",3060.288,0.8,-66.982,13.181,1.6,3.493,-0.102,"F2F7FC","W",0,0,0},
	{"Berge_1_66","B",3083.573,0.8,-65.055,13.482,1.6,3.696,0.678,"F2F7FC","W",0,0,0},
	{"Berge_1_90","B",3104.821,0.8,-64.925,7.807,1.6,3.227,5.125,"F2F7FC","W",0,0,0},
	{"Berge_1_206","B",3224.404,0.8,-65.518,15.583,1.6,4.38,5.537,"F2F7FC","W",0,0,0},
	{"Berge_1_232","B",3249.926,0.8,-65.727,14.832,1.6,3.276,-3.034,"F2F7FC","W",0,0,0},
	{"Berge_1_260","B",3274.039,0.8,-64.673,7.623,1.6,4.05,3.287,"F2F7FC","W",0,0,0},
	{"Berge_1_277","B",3294.384,0.8,-64.63,14.37,1.6,3.064,-2.522,"F2F7FC","W",0,0,0},
	{"Berge_1_300","B",3314.198,0.8,-64.674,7.706,1.6,3.209,4.79,"F2F7FC","W",0,0,0}
} end
DATA[#DATA + 1] = function() return "Rue/Details", {
	{"Egout_0","B",3114,0.2,16,0.16,2.6,2.6,0,"3E4551","D",0,0,90},
	{"Egout_1","B",3222,0.2,-18,0.16,2.6,2.6,0,"3E4551","D",0,0,90},
	{"Egout_2","B",3278,0.2,30,0.16,2.6,2.6,0,"3E4551","D",0,0,90},
	{"Trace_0_-12","B",3088,0.105,12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_1_-12","B",3112,0.105,12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_2_-12","B",3136,0.105,12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_3_-12","B",3160,0.105,12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_4_-12","B",3184,0.105,12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_5_-12","B",3208,0.105,12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_6_-12","B",3232,0.105,12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_7_-12","B",3256,0.105,12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_8_-12","B",3280,0.105,12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_9_-12","B",3304,0.105,12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_0_12","B",3088,0.105,-12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_1_12","B",3112,0.105,-12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_2_12","B",3136,0.105,-12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_3_12","B",3160,0.105,-12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_4_12","B",3184,0.105,-12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_5_12","B",3208,0.105,-12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_6_12","B",3232,0.105,-12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_7_12","B",3256,0.105,-12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_8_12","B",3280,0.105,-12,18,0.02,1.6,0,"7F96D2","S",0,0,0},
	{"Trace_9_12","B",3304,0.105,-12,18,0.02,1.6,0,"7F96D2","S",0,0,0}
} end
DATA[#DATA + 1] = function() return "Rue/Marques", {
	{"Marque_Tiret0","B",3074,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret1","B",3084.5,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret2","B",3095,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret3","B",3105.5,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret4","B",3116,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret5","B",3126.5,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret6","B",3137,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret7","B",3147.5,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret8","B",3158,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret9","B",3168.5,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret10","B",3179,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret11","B",3189.5,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret12","B",3200,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret13","B",3210.5,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret14","B",3221,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret15","B",3231.5,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret16","B",3242,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret17","B",3252.5,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret18","B",3263,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret19","B",3273.5,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret20","B",3284,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret21","B",3294.5,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret22","B",3305,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Tiret23","B",3315.5,0.12,0,5,0.04,0.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive0_-1","B",3080,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive1_-1","B",3091,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive2_-1","B",3102,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive3_-1","B",3113,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive4_-1","B",3124,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive5_-1","B",3135,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive6_-1","B",3146,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive10_-1","B",3190,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive11_-1","B",3201,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive12_-1","B",3212,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive13_-1","B",3223,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive14_-1","B",3234,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive15_-1","B",3245,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive16_-1","B",3256,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive17_-1","B",3267,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive18_-1","B",3278,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive19_-1","B",3289,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive20_-1","B",3300,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive21_-1","B",3311,0.12,52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive0_1","B",3080,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive1_1","B",3091,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive2_1","B",3102,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive3_1","B",3113,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive4_1","B",3124,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive5_1","B",3135,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive6_1","B",3146,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive10_1","B",3190,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive11_1","B",3201,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive12_1","B",3212,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive13_1","B",3223,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive14_1","B",3234,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive15_1","B",3245,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive16_1","B",3256,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive17_1","B",3267,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive18_1","B",3278,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive19_1","B",3289,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive20_1","B",3300,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Rive21_1","B",3311,0.12,-52,6,0.04,0.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Pieton0","B",3167,0.12,60,12,0.04,4.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Pieton1","B",3167,0.12,50.8,12,0.04,4.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Pieton2","B",3167,0.12,41.6,12,0.04,4.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Pieton3","B",3167,0.12,32.4,12,0.04,4.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Pieton4","B",3167,0.12,23.2,12,0.04,4.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Pieton5","B",3167,0.12,14,12,0.04,4.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Pieton6","B",3167,0.12,4.8,12,0.04,4.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Pieton7","B",3167,0.12,-4.4,12,0.04,4.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Pieton8","B",3167,0.12,-13.6,12,0.04,4.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Pieton9","B",3167,0.12,-22.8,12,0.04,4.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Pieton10","B",3167,0.12,-32,12,0.04,4.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Pieton11","B",3167,0.12,-41.2,12,0.04,4.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Pieton12","B",3167,0.12,-50.4,12,0.04,4.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Pieton13","B",3167,0.12,-59.6,12,0.04,4.6,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier0_0","B",3034,0.12,57,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier0_1","B",3037.2,0.12,57,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier1_0","B",3034,0.12,51.3,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier1_1","B",3037.2,0.12,51.3,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier2_0","B",3034,0.12,45.6,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier2_1","B",3037.2,0.12,45.6,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier3_0","B",3034,0.12,39.9,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier3_1","B",3037.2,0.12,39.9,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier4_0","B",3034,0.12,34.2,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier4_1","B",3037.2,0.12,34.2,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier5_0","B",3034,0.12,28.5,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier5_1","B",3037.2,0.12,28.5,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier6_0","B",3034,0.12,22.8,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier6_1","B",3037.2,0.12,22.8,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier7_0","B",3034,0.12,17.1,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier7_1","B",3037.2,0.12,17.1,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier8_0","B",3034,0.12,11.4,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier8_1","B",3037.2,0.12,11.4,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier9_0","B",3034,0.12,5.7,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier9_1","B",3037.2,0.12,5.7,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier10_0","B",3034,0.12,0,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier10_1","B",3037.2,0.12,0,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier11_0","B",3034,0.12,-5.7,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier11_1","B",3037.2,0.12,-5.7,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier12_0","B",3034,0.12,-11.4,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier12_1","B",3037.2,0.12,-11.4,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier13_0","B",3034,0.12,-17.1,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier13_1","B",3037.2,0.12,-17.1,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier14_0","B",3034,0.12,-22.8,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier14_1","B",3037.2,0.12,-22.8,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier15_0","B",3034,0.12,-28.5,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier15_1","B",3037.2,0.12,-28.5,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier16_0","B",3034,0.12,-34.2,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier16_1","B",3037.2,0.12,-34.2,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier17_0","B",3034,0.12,-39.9,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier17_1","B",3037.2,0.12,-39.9,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier18_0","B",3034,0.12,-45.6,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Damier18_1","B",3037.2,0.12,-45.6,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier19_0","B",3034,0.12,-51.3,3.2,0.04,5.7,0,"F4F6FA","S",0,0,0},
	{"Marque_Damier19_1","B",3037.2,0.12,-51.3,3.2,0.04,5.7,0,"13254C","S",0,0,0},
	{"Marque_Mot_Slow","B",3128,0.13,-26,8,0.03,16,180,"F4F6FA","S",1,0,0,{"SLOW","Top","F4F6FA","GothamBlack",16.406,0.5,0.5,0.86,0.8},false},
	{"Marque_Mot_Village","B",3086,0.13,22,8,0.03,22,180,"F4F6FA","S",1,0,0,{"VILLAGE","Top","F4F6FA","GothamBlack",16.406,0.5,0.5,0.86,0.8},false}
} end
DATA[#DATA + 1] = function() return "Rue/Arche", {
	{"Arche_Pilier-1","B",3014,21.5,70,8,43,10,0,"8A5A3B","T",0,3,0},
	{"Arche_Socle-1","B",3014,1.5,70,10.4,3,12.4,0,"59616D","T",0,1,0},
	{"Arche_Pilier1","B",3014,21.5,-70,8,43,10,0,"8A5A3B","T",0,3,0},
	{"Arche_Socle1","B",3014,1.5,-70,10.4,3,12.4,0,"59616D","T",0,1,0},
	{"Arche_Poutre","B",3014,40,0,8.6,8,152,0,"5E3B26","T",0,3,0},
	{"Arche_PoutreNeige","B",3014,44.6,0,9.6,1.2,152,0,"F2F7FC","W",0,0,0},
	{"Arche_BanderoleA","B",3009.3,40,0,0.8,6,62,0,"085A36","T",0,0,0,{"WINTER VILLAGE","Left","EFE3C2","GothamBlack",21.875,0.5,0.5,0.94,0.8},false},
	{"Arche_BanderoleB","B",3018.7,40,0,0.8,6,62,0,"085A36","T",0,0,0,{"WINTER VILLAGE","Right","EFE3C2","GothamBlack",21.875,0.5,0.5,0.94,0.8},false},
	{"Arche_Lumiere0","B",3009.8,36,70,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Arche_Lumiere1","B",3009.8,35.555,60,1,1,1,0,"DD0622","N",0,0,0},
	{"Arche_Lumiere2","B",3009.8,35.132,50,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Arche_Lumiere3","B",3009.8,34.753,40,1,1,1,0,"0B8E43","N",0,0,0},
	{"Arche_Lumiere4","B",3009.8,34.436,30,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Arche_Lumiere5","B",3009.8,34.198,20,1,1,1,0,"DD0622","N",0,0,0},
	{"Arche_Lumiere6","B",3009.8,34.05,10,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Arche_Lumiere7","B",3009.8,34,0,1,1,1,0,"0B8E43","N",0,0,0},
	{"Arche_Lumiere8","B",3009.8,34.05,-10,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Arche_Lumiere9","B",3009.8,34.198,-20,1,1,1,0,"DD0622","N",0,0,0},
	{"Arche_Lumiere10","B",3009.8,34.436,-30,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Arche_Lumiere11","B",3009.8,34.753,-40,1,1,1,0,"0B8E43","N",0,0,0},
	{"Arche_Lumiere12","B",3009.8,35.132,-50,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Arche_Lumiere13","B",3009.8,35.555,-60,1,1,1,0,"DD0622","N",0,0,0},
	{"Arche_Lumiere14","B",3009.8,36,-70,1,1,1,0,"FFD7A1","N",0,0,0}
} end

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

-- ---------------------------------------------------------------- 1. plaques du gabarit : couleurs de la passe de saturation (le gabarit les avait posees en gris-bleu pale)
local COL = { Tassee = "98A6DC", Neige = "F2F7FC" }
local recol = 0
for _, p in pilote.Transition:GetChildren() do
	if p:IsA("BasePart") and p.Name:sub(1, 12) == "Neige_Tassee" then p.Color = hex(COL.Tassee); recol += 1 end
end
for _, p in pilote.Sol:GetChildren() do
	if p:IsA("BasePart") then p.Color = hex(COL.Neige); recol += 1 end
end
note(("1. %d plaques du gabarit recolorees (chaussee tassee 98A6DC, neige F2F7FC)."):format(recol))
-- MaterialVariant des textures Poly Haven : a poser plus tard ; ce script ne fait que nommer la constante.
local SNOW_VARIANT = MS:FindFirstChild("Z3_Neige")
if SNOW_VARIANT and SNOW_VARIANT:IsA("MaterialVariant") then
	for _, p in pilote.Sol:GetChildren() do if p:IsA("BasePart") then p.MaterialVariant = "Z3_Neige" end end
	note("   MaterialVariant Z3_Neige appliquee au sol.")
else
	note("   MaterialVariant Z3_Neige absente de MaterialService : sol en Material.Snow seul (textures Poly Haven a importer).")
end
-- ---------------------------------------------------------------- 2. arche : les 3 volumes gris du gabarit sont remplaces par l'arche de bois
local ar = pilote:FindFirstChild("Arche")
if ar then ar:Destroy(); note("2. dossier Arche du gabarit (3 volumes gris) retire, remplace par Z3_Rue/Rue/Arche.") end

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
