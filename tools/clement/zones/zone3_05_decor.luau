--!nocheck
-- Zone 3 Noel, script 05 : DECOR (map-zones, 08/12). Genere par Zone3_noel/_src/gen_z3_suite.py : ne pas editer ici, changer z3model.py.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, APRES zone3_00 et zone3_01 (et les scripts precedents de la suite, dans l'ordre).
-- Rejouable : sauvegarde le pilote entier dans ServerStorage/MapBackups/<date>_zone3_<numero>_<nom> (suffixe _n si le nom existe), puis refait SES pieces. Ne touche que Workspace/_PROTO_ZONE3_NOEL.
-- Aucun script, aucun Highlight, aucun tag, aucun attribut de jeu. Lighting, Terrain et les 4 dossiers d'Ironix intacts.
-- Contenu : sapin geant en briques (112 de haut, etoile #C39443), patinoire (4 patineurs immobiles, decor), 6 etals de marche (lumiere #FFD7A1), 12 lampadaires, 2 guirlandes de rue, 2 bonshommes de neige, bancs, poubelles ;
--   les repères des 4 passants (Trajets/Passants, aucun PNJ), retrait du volume reserve du gabarit (Monument_Reserve). Rien devant les vitres (12 studs libres).
local DATE, STEP_ID, STEP_NAME, STEP_FOLDER = "2026-12-08", "05", "decor", "Z3_Decor"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE3_NOEL"
local SUBNAME = nil          -- sous-modele de chaque magasin recevant les pieces de ce script (nil : dossier du pilote)
local EXPECTED = 614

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
DATA[#DATA + 1] = function() return "Decor/Sapin", {
	{"Sapin_Socle","B",3058.5,0.4,104,30,0.8,30,0,"98A6DC","S",0,0,0},
	{"Sapin_Tronc","B",3058.5,6.8,104,7,12,7,0,"8A5A3B","T",0,1,0},
	{"Sapin_Pied","B",3058.5,1.6,104,11,2.4,11,0,"5E3B26","T",0,1,0},
	{"Sapin_B0a","B",3058.5,15.4,104,36.96,6.8,36.96,0,"085A36","T",0,2,0},
	{"Sapin_B0b","B",3058.5,15.4,104,36.96,6.7,36.96,45,"085A36","T",0,2,0},
	{"Sapin_H0a","B",3058.5,22.65,104,26.611,7.7,26.611,0,"0B8E43","T",0,2,0},
	{"Sapin_H0b","B",3058.5,22.65,104,26.611,7.6,26.611,45,"0B8E43","T",0,2,0},
	{"Sapin_N0","B",3058.5,19.1,104,33.264,0.6,33.264,22.5,"F2F7FC","W",0,0,0},
	{"Sapin_Lumiere0_0","B",3085.185,16.6,104,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere0_1","B",3077.488,16.7,96.135,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere0_2","B",3077.369,16.8,85.131,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere0_3","B",3066.365,16.9,85.012,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere0_4","B",3058.5,17,77.315,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere0_5","B",3050.635,17.1,85.012,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere0_6","B",3039.631,17.2,85.131,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere0_7","B",3039.512,17.3,96.135,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere0_8","B",3031.815,17.4,104,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere0_9","B",3039.512,17.5,111.865,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere0_10","B",3039.631,17.6,122.869,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere0_11","B",3050.635,17.7,122.988,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere0_13","B",3066.365,17.9,122.988,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere0_14","B",3077.369,18,122.869,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere0_15","B",3077.488,18.1,111.865,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Boule0_0","B",3080.622,14.2,99.516,2.2,2.2,2.2,11.459,"DD0622","S",0,0,0},
	{"Sapin_Boule0_1","B",3073.47,15.5,85.207,2.2,2.2,2.2,51.459,"C39443","S",0,0,0},
	{"Sapin_Boule0_2","B",3057.841,16.8,78.115,2.2,2.2,2.2,91.459,"1360D6","S",0,0,0},
	{"Sapin_Boule0_3","B",3041.909,14.2,85.22,2.2,2.2,2.2,131.459,"EFE3C2","S",0,0,0},
	{"Sapin_Boule0_4","B",3035.382,15.5,100.528,2.2,2.2,2.2,171.459,"DE5693","S",0,0,0},
	{"Sapin_Boule0_5","B",3039.679,16.8,115.515,2.2,2.2,2.2,211.459,"DD0622","S",0,0,0},
	{"Sapin_Boule0_7","B",3066.021,15.5,123.133,2.2,2.2,2.2,291.459,"1360D6","S",0,0,0},
	{"Sapin_Boule0_8","B",3077.331,16.8,114.242,2.2,2.2,2.2,331.459,"EFE3C2","S",0,0,0},
	{"Sapin_B1a","B",3058.5,29.9,104,31.504,6.8,31.504,0,"085A36","T",0,2,0},
	{"Sapin_B1b","B",3058.5,29.9,104,31.504,6.7,31.504,45,"085A36","T",0,2,0},
	{"Sapin_H1a","B",3058.5,37.15,104,22.683,7.7,22.683,0,"1AAD56","T",0,2,0},
	{"Sapin_H1b","B",3058.5,37.15,104,22.683,7.6,22.683,45,"1AAD56","T",0,2,0},
	{"Sapin_N1","B",3058.5,33.6,104,28.354,0.6,28.354,22.5,"F2F7FC","W",0,0,0},
	{"Sapin_Lumiere1_0","B",3074.759,31.1,97.126,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere1_1","B",3074.41,31.2,87.856,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere1_2","B",3065.136,31.3,87.643,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere1_3","B",3058.335,31.4,81.335,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere1_4","B",3051.626,31.5,87.741,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere1_5","B",3042.356,31.6,88.09,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere1_6","B",3042.143,31.7,97.364,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere1_7","B",3035.835,31.8,104.165,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere1_8","B",3042.241,31.9,110.874,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere1_9","B",3042.59,32,120.144,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere1_11","B",3058.665,32.2,126.665,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere1_12","B",3065.374,32.3,120.259,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere1_13","B",3074.644,32.4,119.91,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere1_14","B",3074.857,32.5,110.636,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere1_15","B",3081.165,32.6,103.835,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Boule1_0","B",3074.584,28.7,93.168,2.2,2.2,2.2,33.959,"C39443","S",0,0,0},
	{"Sapin_Boule1_1","B",3062.214,30,84.968,2.2,2.2,2.2,78.959,"1360D6","S",0,0,0},
	{"Sapin_Boule1_2","B",3047.668,31.3,87.916,2.2,2.2,2.2,123.959,"EFE3C2","S",0,0,0},
	{"Sapin_Boule1_3","B",3039.468,28.7,100.286,2.2,2.2,2.2,168.959,"DE5693","S",0,0,0},
	{"Sapin_Boule1_4","B",3042.416,30,114.832,2.2,2.2,2.2,213.959,"DD0622","S",0,0,0},
	{"Sapin_Boule1_6","B",3069.332,28.7,120.084,2.2,2.2,2.2,303.959,"1360D6","S",0,0,0},
	{"Sapin_Boule1_7","B",3077.532,30,107.714,2.2,2.2,2.2,348.959,"EFE3C2","S",0,0,0},
	{"Sapin_B2a","B",3058.5,44.4,104,26.048,6.8,26.048,0,"085A36","T",0,2,0},
	{"Sapin_B2b","B",3058.5,44.4,104,26.048,6.7,26.048,45,"085A36","T",0,2,0},
	{"Sapin_H2a","B",3058.5,51.65,104,18.755,7.7,18.755,0,"0B8E43","T",0,2,0},
	{"Sapin_H2b","B",3058.5,51.65,104,18.755,7.6,18.755,45,"0B8E43","T",0,2,0},
	{"Sapin_N2","B",3058.5,48.1,104,23.443,0.6,23.443,22.5,"F2F7FC","W",0,0,0},
	{"Sapin_Lumiere2_0","B",3071.532,45.6,90.581,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere2_1","B",3063.939,45.7,90.306,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere2_2","B",3058.227,45.8,85.296,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere2_3","B",3052.663,45.9,90.471,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere2_4","B",3045.081,46,90.968,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere2_5","B",3044.806,46.1,98.561,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere2_6","B",3039.796,46.2,104.273,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere2_7","B",3044.971,46.3,109.837,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere2_8","B",3045.468,46.4,117.419,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere2_10","B",3058.773,46.6,122.704,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere2_11","B",3064.337,46.7,117.529,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere2_12","B",3071.919,46.8,117.032,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere2_13","B",3072.194,46.9,109.439,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere2_14","B",3077.204,47,103.727,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere2_15","B",3072.029,47.1,98.163,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Boule2_0","B",3074.206,43.2,100.816,2.2,2.2,2.2,11.459,"1360D6","S",0,0,0},
	{"Sapin_Boule2_1","B",3065.351,44.5,90.62,2.2,2.2,2.2,62.888,"EFE3C2","S",0,0,0},
	{"Sapin_Boule2_2","B",3052.45,45.8,90.611,2.2,2.2,2.2,114.316,"DE5693","S",0,0,0},
	{"Sapin_Boule2_3","B",3043.425,43.2,100.17,2.2,2.2,2.2,165.745,"DD0622","S",0,0,0},
	{"Sapin_Boule2_5","B",3058.051,45.8,122.38,2.2,2.2,2.2,268.602,"1360D6","S",0,0,0},
	{"Sapin_Boule2_6","B",3071.831,43.2,115.174,2.2,2.2,2.2,320.031,"EFE3C2","S",0,0,0},
	{"Sapin_B3a","B",3058.5,58.9,104,20.592,6.8,20.592,0,"085A36","T",0,2,0},
	{"Sapin_B3b","B",3058.5,58.9,104,20.592,6.7,20.592,45,"085A36","T",0,2,0},
	{"Sapin_H3a","B",3058.5,66.15,104,14.826,7.7,14.826,0,"1AAD56","T",0,2,0},
	{"Sapin_H3b","B",3058.5,66.15,104,14.826,7.6,14.826,45,"1AAD56","T",0,2,0},
	{"Sapin_N3","B",3058.5,62.6,104,18.533,0.6,18.533,22.5,"F2F7FC","W",0,0,0},
	{"Sapin_Lumiere3_0","B",3062.775,60.1,93.003,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere3_1","B",3058.176,60.2,89.202,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere3_2","B",3053.747,60.3,93.201,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere3_3","B",3047.807,60.4,93.765,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere3_4","B",3047.503,60.5,99.725,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere3_5","B",3043.702,60.6,104.324,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere3_6","B",3047.701,60.7,108.753,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere3_7","B",3048.265,60.8,114.693,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere3_9","B",3058.824,61,118.798,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere3_10","B",3063.253,61.1,114.799,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere3_11","B",3069.193,61.2,114.235,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere3_12","B",3069.497,61.3,108.275,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere3_13","B",3073.298,61.4,103.676,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere3_14","B",3069.299,61.5,99.247,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere3_15","B",3068.735,61.6,93.307,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Boule3_0","B",3069.096,57.7,94.639,2.2,2.2,2.2,41.459,"EFE3C2","S",0,0,0},
	{"Sapin_Boule3_1","B",3055.966,59,91.501,2.2,2.2,2.2,101.459,"DE5693","S",0,0,0},
	{"Sapin_Boule3_2","B",3047.217,60.3,100.216,2.2,2.2,2.2,161.459,"DD0622","S",0,0,0},
	{"Sapin_Boule3_4","B",3061.034,59,116.499,2.2,2.2,2.2,281.459,"1360D6","S",0,0,0},
	{"Sapin_Boule3_5","B",3069.783,60.3,107.784,2.2,2.2,2.2,341.459,"EFE3C2","S",0,0,0},
	{"Sapin_B4a","B",3058.5,73.4,104,15.136,6.8,15.136,0,"085A36","T",0,2,0},
	{"Sapin_B4b","B",3058.5,73.4,104,15.136,6.7,15.136,45,"085A36","T",0,2,0},
	{"Sapin_H4a","B",3058.5,80.65,104,10.898,7.7,10.898,0,"0B8E43","T",0,2,0},
	{"Sapin_H4b","B",3058.5,80.65,104,10.898,7.6,10.898,45,"0B8E43","T",0,2,0},
	{"Sapin_N4","B",3058.5,77.1,104,13.622,0.6,13.622,22.5,"F2F7FC","W",0,0,0},
	{"Sapin_Lumiere4_0","B",3058.18,74.6,93.051,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere4_1","B",3054.878,74.7,95.93,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere4_2","B",3050.532,74.8,96.484,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere4_3","B",3050.233,74.9,100.855,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere4_4","B",3047.551,75,104.32,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere4_5","B",3050.43,75.1,107.622,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere4_6","B",3050.984,75.2,111.968,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere4_8","B",3058.82,75.4,114.949,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere4_9","B",3062.122,75.5,112.07,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere4_10","B",3066.468,75.6,111.516,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere4_11","B",3066.767,75.7,107.145,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere4_12","B",3069.449,75.8,103.68,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere4_13","B",3066.57,75.9,100.378,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere4_14","B",3066.016,76,96.032,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere4_15","B",3061.645,76.1,95.733,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Boule4_0","B",3067.791,72.2,102.117,2.2,2.2,2.2,11.459,"DE5693","S",0,0,0},
	{"Sapin_Boule4_1","B",3059.646,73.5,94.001,2.2,2.2,2.2,83.459,"DD0622","S",0,0,0},
	{"Sapin_Boule4_2","B",3050.568,74.8,100.378,2.2,2.2,2.2,155.459,"C39443","S",0,0,0},
	{"Sapin_Boule4_4","B",3062.971,73.5,111.916,2.2,2.2,2.2,299.459,"EFE3C2","S",0,0,0},
	{"Sapin_B5a","B",3058.5,87.9,104,9.68,6.8,9.68,0,"085A36","T",0,2,0},
	{"Sapin_B5b","B",3058.5,87.9,104,9.68,6.7,9.68,45,"085A36","T",0,2,0},
	{"Sapin_H5a","B",3058.5,95.15,104,6.97,7.7,6.97,0,"1AAD56","T",0,2,0},
	{"Sapin_H5b","B",3058.5,95.15,104,6.97,7.6,6.97,45,"1AAD56","T",0,2,0},
	{"Sapin_N5","B",3058.5,91.6,104,8.712,0.6,8.712,22.5,"F2F7FC","W",0,0,0},
	{"Sapin_Lumiere5_0","B",3056.056,89.1,98.66,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere5_1","B",3053.257,89.2,99.127,1,1,1,0,"FFD7A1","N",0,0,0}
} end
DATA[#DATA + 1] = function() return "Decor/Sapin", {
	{"Sapin_Lumiere5_3","B",3051.347,89.4,104.261,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere5_4","B",3053.16,89.5,106.444,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere5_6","B",3056.452,89.7,109.504,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere5_7","B",3058.761,89.8,111.153,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere5_8","B",3060.944,89.9,109.34,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere5_9","B",3063.743,90,108.873,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere5_10","B",3064.004,90.1,106.048,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere5_11","B",3065.653,90.2,103.739,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere5_12","B",3063.84,90.3,101.556,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere5_13","B",3063.373,90.4,98.757,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere5_14","B",3060.548,90.5,98.496,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Lumiere5_15","B",3058.239,90.6,96.847,1,1,1,0,"FFD7A1","N",0,0,0},
	{"Sapin_Boule5_0","B",3061.93,86.7,98.827,2.2,2.2,2.2,56.459,"DD0622","S",0,0,0},
	{"Sapin_Boule5_1","B",3053.327,88,100.57,2.2,2.2,2.2,146.459,"C39443","S",0,0,0},
	{"Sapin_Boule5_2","B",3055.07,89.3,109.173,2.2,2.2,2.2,236.459,"1360D6","S",0,0,0},
	{"Sapin_Boule5_3","B",3063.673,86.7,107.43,2.2,2.2,2.2,326.459,"EFE3C2","S",0,0,0},
	{"Sapin_Pointe","B",3058.5,101.5,104,5,5,5,0,"085A36","T",0,0,0},
	{"Sapin_PointeH","B",3058.5,104.6,104,3.2,3.2,3.2,0,"0B8E43","T",0,0,0},
	{"Sapin_Etoile0","B",3058.5,108.5,104,2.4,11,3.2,0,"C39443","S",0,0,0},
	{"Sapin_Etoile1","B",3058.5,108.5,104,2.4,11,3.2,0,"C39443","S",0,0,45},
	{"Sapin_Etoile2","B",3058.5,108.5,104,2.4,11,3.2,0,"C39443","S",0,0,90},
	{"Sapin_Etoile3","B",3058.5,108.5,104,2.4,11,3.2,0,"C39443","S",0,0,135},
	{"Sapin_EtoileCoeur","B",3058.5,108.5,104,4.4,4.4,3.4,0,"C39443","S",0,0,0},
	{"Cadeau_Pied0","B",3083.816,2.585,96.169,4.77,4.77,4.77,17.189,"DD0622","T",0,0,0},
	{"Cadeau_PiedR0","B",3083.816,5.12,96.169,0.8,0.3,4.97,17.189,"C39443","S",0,0,0},
	{"Cadeau_Pied1","B",3072.86,2.716,81.728,5.032,5.032,5.032,57.189,"1360D6","T",0,0,0},
	{"Cadeau_PiedR1","B",3072.86,5.382,81.728,0.8,0.3,5.232,57.189,"C39443","S",0,0,0},
	{"Cadeau_Pied2","B",3055.184,2.775,77.708,5.149,5.149,5.149,97.189,"2EA83F","T",0,0,0},
	{"Cadeau_PiedR2","B",3055.184,5.499,77.708,0.8,0.3,5.349,97.189,"C39443","S",0,0,0},
	{"Cadeau_Pied3","B",3039.06,2.937,85.991,5.473,5.473,5.473,137.189,"EFAF1E","T",0,0,0},
	{"Cadeau_PiedR3","B",3039.06,5.823,85.991,0.8,0.3,5.673,137.189,"C39443","S",0,0,0},
	{"Cadeau_Pied4","B",3032.032,2.714,102.7,5.028,5.028,5.028,177.189,"642FA5","T",0,0,0},
	{"Cadeau_PiedR4","B",3032.032,5.378,102.7,0.8,0.3,5.228,177.189,"C39443","S",0,0,0},
	{"Cadeau_Pied5","B",3037.389,2.915,120.018,5.429,5.429,5.429,217.189,"EFE3C2","T",0,0,0},
	{"Cadeau_PiedR5","B",3037.389,5.779,120.018,0.8,0.3,5.629,217.189,"C39443","S",0,0,0},
	{"Cadeau_Pied6","B",3052.624,1.932,129.84,3.464,3.464,3.464,257.189,"DD0622","T",0,0,0},
	{"Cadeau_PiedR6","B",3052.624,3.814,129.84,0.8,0.3,3.664,257.189,"C39443","S",0,0,0},
	{"Cadeau_Pied7","B",3070.608,2.412,127.572,4.424,4.424,4.424,297.189,"1360D6","T",0,0,0},
	{"Cadeau_PiedR7","B",3070.608,4.774,127.572,0.8,0.3,4.624,297.189,"C39443","S",0,0,0},
	{"Cadeau_Pied8","B",3082.927,2.938,114.274,5.475,5.475,5.475,337.189,"2EA83F","T",0,0,0},
	{"Cadeau_PiedR8","B",3082.927,5.825,114.274,0.8,0.3,5.675,337.189,"C39443","S",0,0,0}
} end
DATA[#DATA + 1] = function() return "Decor/Patinoire", {
	{"Patinoire_Glace","B",3057.5,0.3,-104,52,0.3,44,0,"7FD6F2","I",0,0,0},
	{"Patinoire_Ligne1","B",3057.5,0.47,-104,0.8,0.04,40,0,"1360D6","S",0,0,0},
	{"Patinoire_Ligne2","B",3057.5,0.5,-104,46,0.04,0.8,0,"DD0622","S",0,0,0},
	{"Patinoire_Bande0","B",3034.389,2.3,-81.4,5.778,4,1.2,0,"085A36","T",0,1,0},
	{"Patinoire_BandeN0","B",3034.389,4.6,-81.4,5.778,0.5,1.6,0,"F2F7FC","W",0,1,0},
	{"Patinoire_Bande1","B",3034.389,2.3,-126.6,5.778,4,1.2,0,"EFE3C2","T",0,1,0},
	{"Patinoire_BandeN1","B",3034.389,4.6,-126.6,5.778,0.5,1.6,0,"F2F7FC","W",0,1,0},
	{"Patinoire_Bande2","B",3040.167,2.3,-81.4,5.778,4,1.2,0,"085A36","T",0,1,0},
	{"Patinoire_BandeN2","B",3040.167,4.6,-81.4,5.778,0.5,1.6,0,"F2F7FC","W",0,1,0},
	{"Patinoire_Bande3","B",3040.167,2.3,-126.6,5.778,4,1.2,0,"EFE3C2","T",0,1,0},
	{"Patinoire_BandeN3","B",3040.167,4.6,-126.6,5.778,0.5,1.6,0,"F2F7FC","W",0,1,0},
	{"Patinoire_Bande4","B",3045.944,2.3,-81.4,5.778,4,1.2,0,"085A36","T",0,1,0},
	{"Patinoire_BandeN4","B",3045.944,4.6,-81.4,5.778,0.5,1.6,0,"F2F7FC","W",0,1,0},
	{"Patinoire_Bande5","B",3045.944,2.3,-126.6,5.778,4,1.2,0,"EFE3C2","T",0,1,0},
	{"Patinoire_BandeN5","B",3045.944,4.6,-126.6,5.778,0.5,1.6,0,"F2F7FC","W",0,1,0},
	{"Patinoire_Bande6","B",3051.722,2.3,-81.4,5.778,4,1.2,0,"085A36","T",0,1,0},
	{"Patinoire_BandeN6","B",3051.722,4.6,-81.4,5.778,0.5,1.6,0,"F2F7FC","W",0,1,0},
	{"Patinoire_Bande7","B",3051.722,2.3,-126.6,5.778,4,1.2,0,"EFE3C2","T",0,1,0},
	{"Patinoire_BandeN7","B",3051.722,4.6,-126.6,5.778,0.5,1.6,0,"F2F7FC","W",0,1,0},
	{"Patinoire_Bande8","B",3057.5,2.3,-81.4,5.778,4,1.2,0,"085A36","T",0,1,0},
	{"Patinoire_BandeN8","B",3057.5,4.6,-81.4,5.778,0.5,1.6,0,"F2F7FC","W",0,1,0},
	{"Patinoire_Bande9","B",3063.278,2.3,-81.4,5.778,4,1.2,0,"EFE3C2","T",0,1,0},
	{"Patinoire_BandeN9","B",3063.278,4.6,-81.4,5.778,0.5,1.6,0,"F2F7FC","W",0,1,0},
	{"Patinoire_Bande10","B",3063.278,2.3,-126.6,5.778,4,1.2,0,"085A36","T",0,1,0},
	{"Patinoire_BandeN10","B",3063.278,4.6,-126.6,5.778,0.5,1.6,0,"F2F7FC","W",0,1,0},
	{"Patinoire_Bande11","B",3069.056,2.3,-81.4,5.778,4,1.2,0,"EFE3C2","T",0,1,0},
	{"Patinoire_BandeN11","B",3069.056,4.6,-81.4,5.778,0.5,1.6,0,"F2F7FC","W",0,1,0},
	{"Patinoire_Bande12","B",3069.056,2.3,-126.6,5.778,4,1.2,0,"085A36","T",0,1,0},
	{"Patinoire_BandeN12","B",3069.056,4.6,-126.6,5.778,0.5,1.6,0,"F2F7FC","W",0,1,0},
	{"Patinoire_Bande13","B",3074.833,2.3,-81.4,5.778,4,1.2,0,"EFE3C2","T",0,1,0},
	{"Patinoire_BandeN13","B",3074.833,4.6,-81.4,5.778,0.5,1.6,0,"F2F7FC","W",0,1,0},
	{"Patinoire_Bande14","B",3074.833,2.3,-126.6,5.778,4,1.2,0,"085A36","T",0,1,0},
	{"Patinoire_BandeN14","B",3074.833,4.6,-126.6,5.778,0.5,1.6,0,"F2F7FC","W",0,1,0},
	{"Patinoire_Bande15","B",3080.611,2.3,-81.4,5.778,4,1.2,0,"EFE3C2","T",0,1,0},
	{"Patinoire_BandeN15","B",3080.611,4.6,-81.4,5.778,0.5,1.6,0,"F2F7FC","W",0,1,0},
	{"Patinoire_Bande16","B",3080.611,2.3,-126.6,5.778,4,1.2,0,"085A36","T",0,1,0},
	{"Patinoire_BandeN16","B",3080.611,4.6,-126.6,5.778,0.5,1.6,0,"F2F7FC","W",0,1,0},
	{"Patinoire_BandeC0_-1","B",3030.9,2.3,-85.143,1.2,4,6.286,0,"085A36","T",0,1,0},
	{"Patinoire_BandeCN0_-1","B",3030.9,4.6,-85.143,1.2,0.5,6.286,0,"F2F7FC","W",0,1,0},
	{"Patinoire_BandeC0_1","B",3084.1,2.3,-85.143,1.2,4,6.286,0,"085A36","T",0,1,0},
	{"Patinoire_BandeCN0_1","B",3084.1,4.6,-85.143,1.2,0.5,6.286,0,"F2F7FC","W",0,1,0},
	{"Patinoire_BandeC1_-1","B",3030.9,2.3,-91.429,1.2,4,6.286,0,"EFE3C2","T",0,1,0},
	{"Patinoire_BandeCN1_-1","B",3030.9,4.6,-91.429,1.2,0.5,6.286,0,"F2F7FC","W",0,1,0},
	{"Patinoire_BandeC1_1","B",3084.1,2.3,-91.429,1.2,4,6.286,0,"EFE3C2","T",0,1,0},
	{"Patinoire_BandeCN1_1","B",3084.1,4.6,-91.429,1.2,0.5,6.286,0,"F2F7FC","W",0,1,0},
	{"Patinoire_BandeC2_-1","B",3030.9,2.3,-97.714,1.2,4,6.286,0,"085A36","T",0,1,0},
	{"Patinoire_BandeCN2_-1","B",3030.9,4.6,-97.714,1.2,0.5,6.286,0,"F2F7FC","W",0,1,0},
	{"Patinoire_BandeC2_1","B",3084.1,2.3,-97.714,1.2,4,6.286,0,"085A36","T",0,1,0},
	{"Patinoire_BandeCN2_1","B",3084.1,4.6,-97.714,1.2,0.5,6.286,0,"F2F7FC","W",0,1,0},
	{"Patinoire_BandeC3_-1","B",3030.9,2.3,-104,1.2,4,6.286,0,"EFE3C2","T",0,1,0},
	{"Patinoire_BandeCN3_-1","B",3030.9,4.6,-104,1.2,0.5,6.286,0,"F2F7FC","W",0,1,0},
	{"Patinoire_BandeC3_1","B",3084.1,2.3,-104,1.2,4,6.286,0,"EFE3C2","T",0,1,0},
	{"Patinoire_BandeCN3_1","B",3084.1,4.6,-104,1.2,0.5,6.286,0,"F2F7FC","W",0,1,0},
	{"Patinoire_BandeC4_-1","B",3030.9,2.3,-110.286,1.2,4,6.286,0,"085A36","T",0,1,0},
	{"Patinoire_BandeCN4_-1","B",3030.9,4.6,-110.286,1.2,0.5,6.286,0,"F2F7FC","W",0,1,0},
	{"Patinoire_BandeC4_1","B",3084.1,2.3,-110.286,1.2,4,6.286,0,"085A36","T",0,1,0},
	{"Patinoire_BandeCN4_1","B",3084.1,4.6,-110.286,1.2,0.5,6.286,0,"F2F7FC","W",0,1,0},
	{"Patinoire_BandeC5_-1","B",3030.9,2.3,-116.571,1.2,4,6.286,0,"EFE3C2","T",0,1,0},
	{"Patinoire_BandeCN5_-1","B",3030.9,4.6,-116.571,1.2,0.5,6.286,0,"F2F7FC","W",0,1,0},
	{"Patinoire_BandeC5_1","B",3084.1,2.3,-116.571,1.2,4,6.286,0,"EFE3C2","T",0,1,0},
	{"Patinoire_BandeCN5_1","B",3084.1,4.6,-116.571,1.2,0.5,6.286,0,"F2F7FC","W",0,1,0},
	{"Patinoire_BandeC6_-1","B",3030.9,2.3,-122.857,1.2,4,6.286,0,"085A36","T",0,1,0},
	{"Patinoire_BandeCN6_-1","B",3030.9,4.6,-122.857,1.2,0.5,6.286,0,"F2F7FC","W",0,1,0},
	{"Patinoire_BandeC6_1","B",3084.1,2.3,-122.857,1.2,4,6.286,0,"085A36","T",0,1,0},
	{"Patinoire_BandeCN6_1","B",3084.1,4.6,-122.857,1.2,0.5,6.286,0,"F2F7FC","W",0,1,0},
	{"Patineur0_Jambe","B",3043.5,1.8,-99,1.8,3,1.4,28.648,"13254C","T",0,0,0},
	{"Patineur0_Corps","B",3043.5,4.9,-99,2.8,3.4,1.8,28.648,"DD0622","T",0,0,0},
	{"Patineur0_Tete","B",3043.5,7.9,-99,2,2,2,28.648,"F2C9A0","S",0,0,0},
	{"Patineur0_Bonnet","B",3043.5,9.4,-99,2.4,1,2.4,28.648,"0B8E43","T",0,0,0},
	{"Patineur1_Jambe","B",3055.5,1.8,-112,1.8,3,1.4,114.592,"13254C","T",0,0,0},
	{"Patineur1_Corps","B",3055.5,4.9,-112,2.8,3.4,1.8,114.592,"1360D6","T",0,0,0},
	{"Patineur1_Tete","B",3055.5,7.9,-112,2,2,2,114.592,"F2C9A0","S",0,0,0},
	{"Patineur1_Bonnet","B",3055.5,9.4,-112,2.4,1,2.4,114.592,"DD0622","T",0,0,0},
	{"Patineur2_Jambe","B",3069.5,1.8,-96,1.8,3,1.4,229.183,"13254C","T",0,0,0},
	{"Patineur2_Corps","B",3069.5,4.9,-96,2.8,3.4,1.8,229.183,"EFAF1E","T",0,0,0},
	{"Patineur2_Tete","B",3069.5,7.9,-96,2,2,2,229.183,"F2C9A0","S",0,0,0},
	{"Patineur2_Bonnet","B",3069.5,9.4,-96,2.4,1,2.4,229.183,"13254C","T",0,0,0},
	{"Patineur3_Jambe","B",3077.5,1.8,-110,1.8,3,1.4,57.296,"13254C","T",0,0,0},
	{"Patineur3_Corps","B",3077.5,4.9,-110,2.8,3.4,1.8,57.296,"DE5693","T",0,0,0},
	{"Patineur3_Tete","B",3077.5,7.9,-110,2,2,2,57.296,"F2C9A0","S",0,0,0},
	{"Patineur3_Bonnet","B",3077.5,9.4,-110,2.4,1,2.4,57.296,"EFE3C2","T",0,0,0},
	{"Patinoire_PortiqueM-1","B",3051.9,6,-81.4,1.2,12,1.4,0,"5E3B26","T",0,0,0},
	{"Patinoire_PortiqueN-1","B",3051.9,12.4,-81.4,1.8,0.8,1.8,0,"F2F7FC","W",0,0,0},
	{"Patinoire_PortiqueM1","B",3063.1,6,-81.4,1.2,12,1.4,0,"5E3B26","T",0,0,0},
	{"Patinoire_PortiqueN1","B",3063.1,12.4,-81.4,1.8,0.8,1.8,0,"F2F7FC","W",0,0,0},
	{"Patinoire_PortiquePl","B",3057.5,10.6,-81,11.6,3.4,0.8,0,"DD0622","T",0,0,0,{"ICE RINK","Back","EFE3C2","GothamBlack",38.603,0.5,0.5,0.92,0.8},false},
	{"Patinoire_PortiqueBord","B",3057.5,12.3,-81,12.8,0.5,0.9,0,"C39443","S",0,0,0},
	{"Lampadaire_Rink-1-1_Socle","B",3029.9,0.7,-79.8,2.2,1.4,2.2,0,"59616D","T",0,0,0},
	{"Lampadaire_Rink-1-1_Fut","B",3029.9,6.5,-79.8,0.9,13,0.9,0,"13254C","T",0,0,0},
	{"Lampadaire_Rink-1-1_Lanterne","B",3029.9,14.6,-79.8,2.4,3.2,2.4,0,"FFD7A1","N",0,0,0},
	{"Lampadaire_Rink-1-1_Toit","B",3029.9,16.8,-79.8,3.6,0.8,3.6,0,"13254C","T",0,0,0},
	{"Lampadaire_Rink-1-1_Neige","B",3029.9,17.5,-79.8,3.8,0.8,3.8,0,"F2F7FC","W",0,0,0},
	{"Lampadaire_Rink1-1_Socle","B",3085.1,0.7,-79.8,2.2,1.4,2.2,0,"59616D","T",0,0,0},
	{"Lampadaire_Rink1-1_Fut","B",3085.1,6.5,-79.8,0.9,13,0.9,0,"13254C","T",0,0,0},
	{"Lampadaire_Rink1-1_Lanterne","B",3085.1,14.6,-79.8,2.4,3.2,2.4,0,"FFD7A1","N",0,0,0},
	{"Lampadaire_Rink1-1_Toit","B",3085.1,16.8,-79.8,3.6,0.8,3.6,0,"13254C","T",0,0,0},
	{"Lampadaire_Rink1-1_Neige","B",3085.1,17.5,-79.8,3.8,0.8,3.8,0,"F2F7FC","W",0,0,0},
	{"Lampadaire_Rink11_Socle","B",3085.1,0.7,-128.2,2.2,1.4,2.2,0,"59616D","T",0,0,0},
	{"Lampadaire_Rink11_Fut","B",3085.1,6.5,-128.2,0.9,13,0.9,0,"13254C","T",0,0,0},
	{"Lampadaire_Rink11_Lanterne","B",3085.1,14.6,-128.2,2.4,3.2,2.4,0,"FFD7A1","N",0,0,0},
	{"Lampadaire_Rink11_Toit","B",3085.1,16.8,-128.2,3.6,0.8,3.6,0,"13254C","T",0,0,0},
	{"Lampadaire_Rink11_Neige","B",3085.1,17.5,-128.2,3.8,0.8,3.8,0,"F2F7FC","W",0,0,0},
	{"Lampadaire_Rink-11_Socle","B",3029.9,0.7,-128.2,2.2,1.4,2.2,0,"59616D","T",0,0,0},
	{"Lampadaire_Rink-11_Fut","B",3029.9,6.5,-128.2,0.9,13,0.9,0,"13254C","T",0,0,0},
	{"Lampadaire_Rink-11_Lanterne","B",3029.9,14.6,-128.2,2.4,3.2,2.4,0,"FFD7A1","N",0,0,0},
	{"Lampadaire_Rink-11_Toit","B",3029.9,16.8,-128.2,3.6,0.8,3.6,0,"13254C","T",0,0,0},
	{"Lampadaire_Rink-11_Neige","B",3029.9,17.5,-128.2,3.8,0.8,3.8,0,"F2F7FC","W",0,0,0}
} end
DATA[#DATA + 1] = function() return "Decor/Etals", {
	{"Etal0_couronnes_Comptoir","B",3260,2,90.1,14,4,3.8,0,"C98F5A","T",0,1,0},
	{"Etal0_couronnes_Plan","B",3260,4.3,90,15,0.6,4.8,0,"5E3B26","T",0,0,0},
	{"Etal0_couronnes_Fond","B",3260,7.9,96.9,14,6.6,1,0,"C98F5A","T",0,1,0},
	{"Etal0_couronnes_MontantG","B",3253.2,8.3,88.9,1,7.4,1,0,"5E3B26","T",0,0,0},
	{"Etal0_couronnes_MontantD","B",3266.8,8.3,88.9,1,7.4,1,0,"5E3B26","T",0,0,0},
	{"Etal0_couronnes_MontantFG","B",3253.2,2.3,96.5,1,4.6,1,0,"5E3B26","T",0,0,0},
	{"Etal0_couronnes_MontantFD","B",3266.8,2.3,96.5,1,4.6,1,0,"5E3B26","T",0,0,0},
	{"Etal0_couronnes_ToitPlan","B",3260,12.4,92,17,0.8,12.4,0,"5E3B26","T",0,0,0},
	{"Etal0_couronnes_Auvent0","B",3252.917,10.7,85.3,2.833,2.6,1,0,"DD0622","T",0,0,0},
	{"Etal0_couronnes_Auvent1","B",3255.75,10.7,85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal0_couronnes_Auvent2","B",3258.583,10.7,85.3,2.833,2.6,1,0,"DD0622","T",0,0,0},
	{"Etal0_couronnes_Auvent3","B",3261.417,10.7,85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal0_couronnes_Auvent4","B",3264.25,10.7,85.3,2.833,2.6,1,0,"DD0622","T",0,0,0},
	{"Etal0_couronnes_Auvent5","B",3267.083,10.7,85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal0_couronnes_Neige","B",3260,13.5,92,17.8,1.4,13.2,0,"F2F7FC","W",0,0,0},
	{"Etal0_couronnes_Lumiere","B",3260,11.25,88.9,12,0.5,1,0,"FFD7A1","N",0,0,0,false,{"FFD7A1",14,1}},
	{"Etal0_couronnes_Cour0","B",3255.2,6.6,91.4,2.8,3.2,0.8,0,"0B8E43","T",0,0,0},
	{"Etal0_couronnes_CourN0","B",3255.2,5.6,90.9,1,0.8,0.2,0,"DD0622","T",0,0,0},
	{"Etal0_couronnes_Cour1","B",3258.4,6.6,91.4,2.8,3.2,0.8,0,"0B8E43","T",0,0,0},
	{"Etal0_couronnes_CourN1","B",3258.4,5.6,90.9,1,0.8,0.2,0,"DD0622","T",0,0,0},
	{"Etal0_couronnes_Cour2","B",3261.6,6.6,91.4,2.8,3.2,0.8,0,"0B8E43","T",0,0,0},
	{"Etal0_couronnes_CourN2","B",3261.6,5.6,90.9,1,0.8,0.2,0,"DD0622","T",0,0,0},
	{"Etal0_couronnes_Cour3","B",3264.8,6.6,91.4,2.8,3.2,0.8,0,"0B8E43","T",0,0,0},
	{"Etal0_couronnes_CourN3","B",3264.8,5.6,90.9,1,0.8,0.2,0,"DD0622","T",0,0,0},
	{"Etal0_couronnes_CourP0","B",3256,10,95.4,3,2.4,1.2,0,"085A36","T",0,0,0},
	{"Etal0_couronnes_CourP1","B",3260.4,10,95.4,3,2.4,1.2,0,"085A36","T",0,0,0},
	{"Etal0_couronnes_CourP2","B",3264.8,10,95.4,3,2.4,1.2,0,"085A36","T",0,0,0},
	{"Etal1_jouets_Comptoir","B",3282,2,90.1,14,4,3.8,0,"C98F5A","T",0,1,0},
	{"Etal1_jouets_Plan","B",3282,4.3,90,15,0.6,4.8,0,"5E3B26","T",0,0,0},
	{"Etal1_jouets_Fond","B",3282,7.9,96.9,14,6.6,1,0,"C98F5A","T",0,1,0},
	{"Etal1_jouets_MontantG","B",3275.2,8.3,88.9,1,7.4,1,0,"5E3B26","T",0,0,0},
	{"Etal1_jouets_MontantD","B",3288.8,8.3,88.9,1,7.4,1,0,"5E3B26","T",0,0,0},
	{"Etal1_jouets_MontantFG","B",3275.2,2.3,96.5,1,4.6,1,0,"5E3B26","T",0,0,0},
	{"Etal1_jouets_MontantFD","B",3288.8,2.3,96.5,1,4.6,1,0,"5E3B26","T",0,0,0},
	{"Etal1_jouets_ToitPlan","B",3282,12.4,92,17,0.8,12.4,0,"5E3B26","T",0,0,0},
	{"Etal1_jouets_Auvent0","B",3274.917,10.7,85.3,2.833,2.6,1,0,"0B8E43","T",0,0,0},
	{"Etal1_jouets_Auvent1","B",3277.75,10.7,85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal1_jouets_Auvent2","B",3280.583,10.7,85.3,2.833,2.6,1,0,"0B8E43","T",0,0,0},
	{"Etal1_jouets_Auvent3","B",3283.417,10.7,85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal1_jouets_Auvent4","B",3286.25,10.7,85.3,2.833,2.6,1,0,"0B8E43","T",0,0,0},
	{"Etal1_jouets_Auvent5","B",3289.083,10.7,85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal1_jouets_Neige","B",3282,13.5,92,17.8,1.4,13.2,0,"F2F7FC","W",0,0,0},
	{"Etal1_jouets_Lumiere","B",3282,11.25,88.9,12,0.5,1,0,"FFD7A1","N",0,0,0,false,{"FFD7A1",14,1}},
	{"Etal1_jouets_Cube0","B",3276.8,5.6,90.4,2,2,2,0,"DD0622","T",0,0,0},
	{"Etal1_jouets_Cube1","B",3279.4,5.6,90.4,2,2,2,0,"1360D6","T",0,0,0},
	{"Etal1_jouets_Cube2","B",3282,5.6,90.4,2,2,2,0,"EFAF1E","T",0,0,0},
	{"Etal1_jouets_Train","B",3285.85,5.5,90.3,4.7,1.8,2.6,0,"13254C","T",0,0,0},
	{"Etal1_jouets_TrainB","B",3284.65,7.4,90.3,2.3,2,2.6,0,"DD0622","T",0,0,0},
	{"Etal2_chocolat_Comptoir","B",3304,2,90.1,14,4,3.8,0,"C98F5A","T",0,1,0},
	{"Etal2_chocolat_Plan","B",3304,4.3,90,15,0.6,4.8,0,"5E3B26","T",0,0,0},
	{"Etal2_chocolat_Fond","B",3304,7.9,96.9,14,6.6,1,0,"C98F5A","T",0,1,0},
	{"Etal2_chocolat_MontantG","B",3297.2,8.3,88.9,1,7.4,1,0,"5E3B26","T",0,0,0},
	{"Etal2_chocolat_MontantD","B",3310.8,8.3,88.9,1,7.4,1,0,"5E3B26","T",0,0,0},
	{"Etal2_chocolat_MontantFG","B",3297.2,2.3,96.5,1,4.6,1,0,"5E3B26","T",0,0,0},
	{"Etal2_chocolat_MontantFD","B",3310.8,2.3,96.5,1,4.6,1,0,"5E3B26","T",0,0,0},
	{"Etal2_chocolat_ToitPlan","B",3304,12.4,92,17,0.8,12.4,0,"5E3B26","T",0,0,0},
	{"Etal2_chocolat_Auvent0","B",3296.917,10.7,85.3,2.833,2.6,1,0,"DD0622","T",0,0,0},
	{"Etal2_chocolat_Auvent1","B",3299.75,10.7,85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal2_chocolat_Auvent2","B",3302.583,10.7,85.3,2.833,2.6,1,0,"DD0622","T",0,0,0},
	{"Etal2_chocolat_Auvent3","B",3305.417,10.7,85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal2_chocolat_Auvent4","B",3308.25,10.7,85.3,2.833,2.6,1,0,"DD0622","T",0,0,0},
	{"Etal2_chocolat_Auvent5","B",3311.083,10.7,85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal2_chocolat_Neige","B",3304,13.5,92,17.8,1.4,13.2,0,"F2F7FC","W",0,0,0},
	{"Etal2_chocolat_Lumiere","B",3304,11.25,88.9,12,0.5,1,0,"FFD7A1","N",0,0,0,false,{"FFD7A1",14,1}},
	{"Etal2_chocolat_Tasse0","B",3298.8,5.3,90.5,1.8,1.4,1.8,0,"EFE3C2","T",0,0,0},
	{"Etal2_chocolat_Cafe0","B",3298.8,6.1,90.5,1.4,0.2,1.4,0,"5E3B26","T",0,0,0},
	{"Etal2_chocolat_Tasse1","B",3301.3,5.3,90.5,1.8,1.4,1.8,0,"EFE3C2","T",0,0,0},
	{"Etal2_chocolat_Cafe1","B",3301.3,6.1,90.5,1.4,0.2,1.4,0,"5E3B26","T",0,0,0},
	{"Etal2_chocolat_Tasse2","B",3303.8,5.3,90.5,1.8,1.4,1.8,0,"EFE3C2","T",0,0,0},
	{"Etal2_chocolat_Cafe2","B",3303.8,6.1,90.5,1.4,0.2,1.4,0,"5E3B26","T",0,0,0},
	{"Etal2_chocolat_Marmite","B",3308.1,6.6,91.6,4.2,4,4.4,0,"DD0622","T",0,0,0},
	{"Etal2_chocolat_MarmiteB","B",3308.1,8.9,91.6,4.8,0.6,5,0,"3E4551","T",0,0,0},
	{"Etal3_tricot_Comptoir","B",3260,2,-90.1,14,4,3.8,0,"C98F5A","T",0,1,0},
	{"Etal3_tricot_Plan","B",3260,4.3,-90,15,0.6,4.8,0,"5E3B26","T",0,0,0},
	{"Etal3_tricot_Fond","B",3260,7.9,-96.9,14,6.6,1,0,"C98F5A","T",0,1,0},
	{"Etal3_tricot_MontantG","B",3253.2,8.3,-88.9,1,7.4,1,0,"5E3B26","T",0,0,0},
	{"Etal3_tricot_MontantD","B",3266.8,8.3,-88.9,1,7.4,1,0,"5E3B26","T",0,0,0},
	{"Etal3_tricot_MontantFG","B",3253.2,2.3,-96.5,1,4.6,1,0,"5E3B26","T",0,0,0},
	{"Etal3_tricot_MontantFD","B",3266.8,2.3,-96.5,1,4.6,1,0,"5E3B26","T",0,0,0},
	{"Etal3_tricot_ToitPlan","B",3260,12.4,-92,17,0.8,12.4,0,"5E3B26","T",0,0,0},
	{"Etal3_tricot_Auvent0","B",3252.917,10.7,-85.3,2.833,2.6,1,0,"1360D6","T",0,0,0},
	{"Etal3_tricot_Auvent1","B",3255.75,10.7,-85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal3_tricot_Auvent2","B",3258.583,10.7,-85.3,2.833,2.6,1,0,"1360D6","T",0,0,0},
	{"Etal3_tricot_Auvent3","B",3261.417,10.7,-85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal3_tricot_Auvent4","B",3264.25,10.7,-85.3,2.833,2.6,1,0,"1360D6","T",0,0,0},
	{"Etal3_tricot_Auvent5","B",3267.083,10.7,-85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal3_tricot_Neige","B",3260,13.5,-92,17.8,1.4,13.2,0,"F2F7FC","W",0,0,0},
	{"Etal3_tricot_Lumiere","B",3260,11.25,-88.9,12,0.5,1,0,"FFD7A1","N",0,0,0,false,{"FFD7A1",14,1}},
	{"Etal3_tricot_Echarpe0","B",3254.8,5.3,-90.2,1.8,1.4,2.4,0,"DD0622","T",0,0,0},
	{"Etal3_tricot_Pendu0","B",3254.8,8.5,-96.2,1.4,5,0.4,0,"DD0622","T",0,0,0},
	{"Etal3_tricot_Echarpe1","B",3257,5.3,-90.2,1.8,1.4,2.4,0,"EFE3C2","T",0,0,0},
	{"Etal3_tricot_Pendu1","B",3257,7.9,-96.2,1.4,6.2,0.4,0,"EFE3C2","T",0,0,0},
	{"Etal3_tricot_Echarpe2","B",3259.2,5.3,-90.2,1.8,1.4,2.4,0,"0B8E43","T",0,0,0},
	{"Etal3_tricot_Pendu2","B",3259.2,8.5,-96.2,1.4,5,0.4,0,"0B8E43","T",0,0,0},
	{"Etal3_tricot_Echarpe3","B",3261.4,5.3,-90.2,1.8,1.4,2.4,0,"1360D6","T",0,0,0},
	{"Etal3_tricot_Pendu3","B",3261.4,7.9,-96.2,1.4,6.2,0.4,0,"1360D6","T",0,0,0},
	{"Etal3_tricot_Echarpe4","B",3263.6,5.3,-90.2,1.8,1.4,2.4,0,"EFAF1E","T",0,0,0},
	{"Etal3_tricot_Pendu4","B",3263.6,8.5,-96.2,1.4,5,0.4,0,"EFAF1E","T",0,0,0},
	{"Etal4_marrons_Comptoir","B",3282,2,-90.1,14,4,3.8,0,"C98F5A","T",0,1,0},
	{"Etal4_marrons_Plan","B",3282,4.3,-90,15,0.6,4.8,0,"5E3B26","T",0,0,0},
	{"Etal4_marrons_Fond","B",3282,7.9,-96.9,14,6.6,1,0,"C98F5A","T",0,1,0},
	{"Etal4_marrons_MontantG","B",3275.2,8.3,-88.9,1,7.4,1,0,"5E3B26","T",0,0,0},
	{"Etal4_marrons_MontantD","B",3288.8,8.3,-88.9,1,7.4,1,0,"5E3B26","T",0,0,0},
	{"Etal4_marrons_MontantFG","B",3275.2,2.3,-96.5,1,4.6,1,0,"5E3B26","T",0,0,0},
	{"Etal4_marrons_MontantFD","B",3288.8,2.3,-96.5,1,4.6,1,0,"5E3B26","T",0,0,0},
	{"Etal4_marrons_ToitPlan","B",3282,12.4,-92,17,0.8,12.4,0,"5E3B26","T",0,0,0},
	{"Etal4_marrons_Auvent0","B",3274.917,10.7,-85.3,2.833,2.6,1,0,"DD0622","T",0,0,0},
	{"Etal4_marrons_Auvent1","B",3277.75,10.7,-85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal4_marrons_Auvent2","B",3280.583,10.7,-85.3,2.833,2.6,1,0,"DD0622","T",0,0,0},
	{"Etal4_marrons_Auvent3","B",3283.417,10.7,-85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal4_marrons_Auvent4","B",3286.25,10.7,-85.3,2.833,2.6,1,0,"DD0622","T",0,0,0},
	{"Etal4_marrons_Auvent5","B",3289.083,10.7,-85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal4_marrons_Neige","B",3282,13.5,-92,17.8,1.4,13.2,0,"F2F7FC","W",0,0,0},
	{"Etal4_marrons_Lumiere","B",3282,11.25,-88.9,12,0.5,1,0,"FFD7A1","N",0,0,0,false,{"FFD7A1",14,1}},
	{"Etal4_marrons_Brasero","B",3278.25,5.8,-91.2,5.5,2.4,3.6,0,"3E4551","T",0,0,0},
	{"Etal4_marrons_Braise","B",3278.25,7.2,-91.2,4.3,0.4,2.8,0,"E7680B","N",0,0,0},
	{"Etal4_marrons_Sac0","B",3282.85,5.6,-90,1.7,2,2,0,"8A5A3B","T",0,0,0},
	{"Etal4_marrons_Sac1","B",3284.75,5.6,-90,1.7,2,2,0,"8A5A3B","T",0,0,0},
	{"Etal4_marrons_Sac2","B",3286.65,5.6,-90,1.7,2,2,0,"8A5A3B","T",0,0,0},
	{"Etal4_marrons_Cone0","B",3288.3,5.4,-89.9,1.2,1.6,1.4,0,"EFE3C2","T",0,0,0},
	{"Etal5_boules_Comptoir","B",3304,2,-90.1,14,4,3.8,0,"C98F5A","T",0,1,0},
	{"Etal5_boules_Plan","B",3304,4.3,-90,15,0.6,4.8,0,"5E3B26","T",0,0,0},
	{"Etal5_boules_Fond","B",3304,7.9,-96.9,14,6.6,1,0,"C98F5A","T",0,1,0},
	{"Etal5_boules_MontantG","B",3297.2,8.3,-88.9,1,7.4,1,0,"5E3B26","T",0,0,0},
	{"Etal5_boules_MontantD","B",3310.8,8.3,-88.9,1,7.4,1,0,"5E3B26","T",0,0,0},
	{"Etal5_boules_MontantFG","B",3297.2,2.3,-96.5,1,4.6,1,0,"5E3B26","T",0,0,0},
	{"Etal5_boules_MontantFD","B",3310.8,2.3,-96.5,1,4.6,1,0,"5E3B26","T",0,0,0},
	{"Etal5_boules_ToitPlan","B",3304,12.4,-92,17,0.8,12.4,0,"5E3B26","T",0,0,0},
	{"Etal5_boules_Auvent0","B",3296.917,10.7,-85.3,2.833,2.6,1,0,"0B8E43","T",0,0,0},
	{"Etal5_boules_Auvent1","B",3299.75,10.7,-85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal5_boules_Auvent2","B",3302.583,10.7,-85.3,2.833,2.6,1,0,"0B8E43","T",0,0,0},
	{"Etal5_boules_Auvent3","B",3305.417,10.7,-85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal5_boules_Auvent4","B",3308.25,10.7,-85.3,2.833,2.6,1,0,"0B8E43","T",0,0,0},
	{"Etal5_boules_Auvent5","B",3311.083,10.7,-85.3,2.833,2.6,1,0,"EFE3C2","T",0,0,0},
	{"Etal5_boules_Neige","B",3304,13.5,-92,17.8,1.4,13.2,0,"F2F7FC","W",0,0,0},
	{"Etal5_boules_Lumiere","B",3304,11.25,-88.9,12,0.5,1,0,"FFD7A1","N",0,0,0,false,{"FFD7A1",14,1}},
	{"Etal5_boules_Boule0","B",3298.2,5.3,-90.3,1.4,1.4,1.4,0,"DD0622","S",0,0,0},
	{"Etal5_boules_BouleP0","B",3298.2,9,-96.4,1.4,2,0.8,0,"DD0622","S",0,0,0},
	{"Etal5_boules_Boule1","B",3299.9,5.3,-90.3,1.4,1.4,1.4,0,"C39443","S",0,0,0},
	{"Etal5_boules_BouleP1","B",3299.9,10,-96.4,1.4,2,0.8,0,"C39443","S",0,0,0}
} end
DATA[#DATA + 1] = function() return "Decor/Etals", {
	{"Etal5_boules_Boule2","B",3301.6,5.3,-90.3,1.4,1.4,1.4,0,"1360D6","S",0,0,0},
	{"Etal5_boules_BouleP2","B",3301.6,11,-96.4,1.4,2,0.8,0,"1360D6","S",0,0,0},
	{"Etal5_boules_Boule3","B",3303.3,5.3,-90.3,1.4,1.4,1.4,0,"2EA83F","S",0,0,0},
	{"Etal5_boules_BouleP3","B",3303.3,9,-96.4,1.4,2,0.8,0,"2EA83F","S",0,0,0},
	{"Etal5_boules_Boule4","B",3305,5.3,-90.3,1.4,1.4,1.4,0,"EFE3C2","S",0,0,0},
	{"Etal5_boules_BouleP4","B",3305,10,-96.4,1.4,2,0.8,0,"EFE3C2","S",0,0,0},
	{"Etal5_boules_Boule5","B",3306.7,5.3,-90.3,1.4,1.4,1.4,0,"DE5693","S",0,0,0},
	{"Etal5_boules_BouleP5","B",3306.7,11,-96.4,1.4,2,0.8,0,"DE5693","S",0,0,0},
	{"Etal5_boules_Boule6","B",3308.4,5.3,-90.3,1.4,1.4,1.4,0,"C39443","S",0,0,0},
	{"Etal5_boules_BouleP6","B",3308.4,9,-96.4,1.4,2,0.8,0,"C39443","S",0,0,0},
	{"Etal5_boules_Boule7","B",3310.1,5.3,-90.3,1.4,1.4,1.4,0,"DD0622","S",0,0,0},
	{"Etal5_boules_BouleP7","B",3310.1,10,-96.4,1.4,2,0.8,0,"DD0622","S",0,0,0}
} end
DATA[#DATA + 1] = function() return "Decor/Lampadaires", {
	{"Lampadaire0_Socle","B",3034,0.7,68,2.2,1.4,2.2,0,"59616D","T",0,0,0},
	{"Lampadaire0_Fut","B",3034,7.5,68,0.9,15,0.9,0,"13254C","T",0,0,0},
	{"Lampadaire0_Lanterne","B",3034,16.6,68,2.4,3.2,2.4,0,"FFD7A1","N",0,0,0},
	{"Lampadaire0_Toit","B",3034,18.8,68,3.6,0.8,3.6,0,"13254C","T",0,0,0},
	{"Lampadaire0_Neige","B",3034,19.5,68,3.8,0.8,3.8,0,"F2F7FC","W",0,0,0},
	{"Lampadaire0_Couronne","B",3034,11.4,68,3,3,0.8,0,"0B8E43","T",0,0,0},
	{"Lampadaire0_Noeud","B",3034,9.6,68,1.6,1.2,1,0,"DD0622","T",0,0,0},
	{"Lampadaire1_Socle","B",3076,0.7,68,2.2,1.4,2.2,0,"59616D","T",0,0,0},
	{"Lampadaire1_Fut","B",3076,7.5,68,0.9,15,0.9,0,"13254C","T",0,0,0},
	{"Lampadaire1_Lanterne","B",3076,16.6,68,2.4,3.2,2.4,0,"FFD7A1","N",0,0,0},
	{"Lampadaire1_Toit","B",3076,18.8,68,3.6,0.8,3.6,0,"13254C","T",0,0,0},
	{"Lampadaire1_Neige","B",3076,19.5,68,3.8,0.8,3.8,0,"F2F7FC","W",0,0,0},
	{"Lampadaire1_Couronne","B",3076,11.4,68,3,3,0.8,0,"0B8E43","T",0,0,0},
	{"Lampadaire1_Noeud","B",3076,9.6,68,1.6,1.2,1,0,"DD0622","T",0,0,0},
	{"Lampadaire2_Socle","B",3258,0.7,68,2.2,1.4,2.2,0,"59616D","T",0,0,0},
	{"Lampadaire2_Fut","B",3258,7.5,68,0.9,15,0.9,0,"13254C","T",0,0,0},
	{"Lampadaire2_Lanterne","B",3258,16.6,68,2.4,3.2,2.4,0,"FFD7A1","N",0,0,0},
	{"Lampadaire2_Toit","B",3258,18.8,68,3.6,0.8,3.6,0,"13254C","T",0,0,0},
	{"Lampadaire2_Neige","B",3258,19.5,68,3.8,0.8,3.8,0,"F2F7FC","W",0,0,0},
	{"Lampadaire2_Couronne","B",3258,11.4,68,3,3,0.8,0,"0B8E43","T",0,0,0},
	{"Lampadaire2_Noeud","B",3258,9.6,68,1.6,1.2,1,0,"DD0622","T",0,0,0},
	{"Lampadaire3_Socle","B",3282,0.7,68,2.2,1.4,2.2,0,"59616D","T",0,0,0},
	{"Lampadaire3_Fut","B",3282,7.5,68,0.9,15,0.9,0,"13254C","T",0,0,0},
	{"Lampadaire3_Lanterne","B",3282,16.6,68,2.4,3.2,2.4,0,"FFD7A1","N",0,0,0},
	{"Lampadaire3_Toit","B",3282,18.8,68,3.6,0.8,3.6,0,"13254C","T",0,0,0},
	{"Lampadaire3_Neige","B",3282,19.5,68,3.8,0.8,3.8,0,"F2F7FC","W",0,0,0},
	{"Lampadaire3_Couronne","B",3282,11.4,68,3,3,0.8,0,"0B8E43","T",0,0,0},
	{"Lampadaire3_Noeud","B",3282,9.6,68,1.6,1.2,1,0,"DD0622","T",0,0,0},
	{"Lampadaire4_Socle","B",3306,0.7,68,2.2,1.4,2.2,0,"59616D","T",0,0,0},
	{"Lampadaire4_Fut","B",3306,7.5,68,0.9,15,0.9,0,"13254C","T",0,0,0},
	{"Lampadaire4_Lanterne","B",3306,16.6,68,2.4,3.2,2.4,0,"FFD7A1","N",0,0,0},
	{"Lampadaire4_Toit","B",3306,18.8,68,3.6,0.8,3.6,0,"13254C","T",0,0,0},
	{"Lampadaire4_Neige","B",3306,19.5,68,3.8,0.8,3.8,0,"F2F7FC","W",0,0,0},
	{"Lampadaire4_Couronne","B",3306,11.4,68,3,3,0.8,0,"0B8E43","T",0,0,0},
	{"Lampadaire4_Noeud","B",3306,9.6,68,1.6,1.2,1,0,"DD0622","T",0,0,0},
	{"Lampadaire5_Socle","B",3034,0.7,-68,2.2,1.4,2.2,0,"59616D","T",0,0,0},
	{"Lampadaire5_Fut","B",3034,7.5,-68,0.9,15,0.9,0,"13254C","T",0,0,0},
	{"Lampadaire5_Lanterne","B",3034,16.6,-68,2.4,3.2,2.4,0,"FFD7A1","N",0,0,0},
	{"Lampadaire5_Toit","B",3034,18.8,-68,3.6,0.8,3.6,0,"13254C","T",0,0,0},
	{"Lampadaire5_Neige","B",3034,19.5,-68,3.8,0.8,3.8,0,"F2F7FC","W",0,0,0},
	{"Lampadaire5_Couronne","B",3034,11.4,-68,3,3,0.8,0,"0B8E43","T",0,0,0},
	{"Lampadaire5_Noeud","B",3034,9.6,-68,1.6,1.2,1,0,"DD0622","T",0,0,0},
	{"Lampadaire6_Socle","B",3076,0.7,-68,2.2,1.4,2.2,0,"59616D","T",0,0,0},
	{"Lampadaire6_Fut","B",3076,7.5,-68,0.9,15,0.9,0,"13254C","T",0,0,0},
	{"Lampadaire6_Lanterne","B",3076,16.6,-68,2.4,3.2,2.4,0,"FFD7A1","N",0,0,0},
	{"Lampadaire6_Toit","B",3076,18.8,-68,3.6,0.8,3.6,0,"13254C","T",0,0,0},
	{"Lampadaire6_Neige","B",3076,19.5,-68,3.8,0.8,3.8,0,"F2F7FC","W",0,0,0},
	{"Lampadaire6_Couronne","B",3076,11.4,-68,3,3,0.8,0,"0B8E43","T",0,0,0},
	{"Lampadaire6_Noeud","B",3076,9.6,-68,1.6,1.2,1,0,"DD0622","T",0,0,0},
	{"Lampadaire7_Socle","B",3258,0.7,-68,2.2,1.4,2.2,0,"59616D","T",0,0,0},
	{"Lampadaire7_Fut","B",3258,7.5,-68,0.9,15,0.9,0,"13254C","T",0,0,0},
	{"Lampadaire7_Lanterne","B",3258,16.6,-68,2.4,3.2,2.4,0,"FFD7A1","N",0,0,0},
	{"Lampadaire7_Toit","B",3258,18.8,-68,3.6,0.8,3.6,0,"13254C","T",0,0,0},
	{"Lampadaire7_Neige","B",3258,19.5,-68,3.8,0.8,3.8,0,"F2F7FC","W",0,0,0},
	{"Lampadaire7_Couronne","B",3258,11.4,-68,3,3,0.8,0,"0B8E43","T",0,0,0},
	{"Lampadaire7_Noeud","B",3258,9.6,-68,1.6,1.2,1,0,"DD0622","T",0,0,0},
	{"Lampadaire8_Socle","B",3282,0.7,-68,2.2,1.4,2.2,0,"59616D","T",0,0,0},
	{"Lampadaire8_Fut","B",3282,7.5,-68,0.9,15,0.9,0,"13254C","T",0,0,0},
	{"Lampadaire8_Lanterne","B",3282,16.6,-68,2.4,3.2,2.4,0,"FFD7A1","N",0,0,0},
	{"Lampadaire8_Toit","B",3282,18.8,-68,3.6,0.8,3.6,0,"13254C","T",0,0,0},
	{"Lampadaire8_Neige","B",3282,19.5,-68,3.8,0.8,3.8,0,"F2F7FC","W",0,0,0},
	{"Lampadaire8_Couronne","B",3282,11.4,-68,3,3,0.8,0,"0B8E43","T",0,0,0},
	{"Lampadaire8_Noeud","B",3282,9.6,-68,1.6,1.2,1,0,"DD0622","T",0,0,0},
	{"Lampadaire9_Socle","B",3306,0.7,-68,2.2,1.4,2.2,0,"59616D","T",0,0,0},
	{"Lampadaire9_Fut","B",3306,7.5,-68,0.9,15,0.9,0,"13254C","T",0,0,0},
	{"Lampadaire9_Lanterne","B",3306,16.6,-68,2.4,3.2,2.4,0,"FFD7A1","N",0,0,0},
	{"Lampadaire9_Toit","B",3306,18.8,-68,3.6,0.8,3.6,0,"13254C","T",0,0,0},
	{"Lampadaire9_Neige","B",3306,19.5,-68,3.8,0.8,3.8,0,"F2F7FC","W",0,0,0},
	{"Lampadaire9_Couronne","B",3306,11.4,-68,3,3,0.8,0,"0B8E43","T",0,0,0},
	{"Lampadaire9_Noeud","B",3306,9.6,-68,1.6,1.2,1,0,"DD0622","T",0,0,0}
} end
DATA[#DATA + 1] = function() return "Decor/Guirlandes", {
	{"Guirlande_A_Ampoule0","B",3040,36,68,1.4,1.4,1.4,0,"DD0622","N",0,0,0},
	{"Guirlande_A_Fil0","B",3040,35.118,63.143,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_A_Ampoule1","B",3040,35.071,58.286,1.4,1.4,1.4,0,"C39443","N",0,0,0},
	{"Guirlande_A_Fil1","B",3040,34.261,53.429,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_A_Ampoule2","B",3040,34.286,48.571,1.4,1.4,1.4,0,"1360D6","N",0,0,0},
	{"Guirlande_A_Fil2","B",3040,33.546,43.714,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_A_Ampoule3","B",3040,33.643,38.857,1.4,1.4,1.4,0,"0B8E43","N",0,0,0},
	{"Guirlande_A_Fil3","B",3040,32.975,34,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_A_Ampoule4","B",3040,33.143,29.143,1.4,1.4,1.4,0,"EFE3C2","N",0,0,0},
	{"Guirlande_A_Fil4","B",3040,32.546,24.286,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_A_Ampoule5","B",3040,32.786,19.429,1.4,1.4,1.4,0,"DE5693","N",0,0,0},
	{"Guirlande_A_Fil5","B",3040,32.261,14.571,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_A_Ampoule6","B",3040,32.571,9.714,1.4,1.4,1.4,0,"DD0622","N",0,0,0},
	{"Guirlande_A_Fil6","B",3040,32.118,4.857,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_A_Ampoule7","B",3040,32.5,0,1.4,1.4,1.4,0,"C39443","N",0,0,0},
	{"Guirlande_A_Fil7","B",3040,32.118,-4.857,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_A_Ampoule8","B",3040,32.571,-9.714,1.4,1.4,1.4,0,"1360D6","N",0,0,0},
	{"Guirlande_A_Fil8","B",3040,32.261,-14.571,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_A_Ampoule9","B",3040,32.786,-19.429,1.4,1.4,1.4,0,"0B8E43","N",0,0,0},
	{"Guirlande_A_Fil9","B",3040,32.546,-24.286,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_A_Ampoule10","B",3040,33.143,-29.143,1.4,1.4,1.4,0,"EFE3C2","N",0,0,0},
	{"Guirlande_A_Fil10","B",3040,32.975,-34,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_A_Ampoule11","B",3040,33.643,-38.857,1.4,1.4,1.4,0,"DE5693","N",0,0,0},
	{"Guirlande_A_Fil11","B",3040,33.546,-43.714,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_A_Ampoule12","B",3040,34.286,-48.571,1.4,1.4,1.4,0,"DD0622","N",0,0,0},
	{"Guirlande_A_Fil12","B",3040,34.261,-53.429,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_A_Ampoule13","B",3040,35.071,-58.286,1.4,1.4,1.4,0,"C39443","N",0,0,0},
	{"Guirlande_A_Fil13","B",3040,35.118,-63.143,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_A_Ampoule14","B",3040,36,-68,1.4,1.4,1.4,0,"1360D6","N",0,0,0},
	{"Guirlande_B_Ampoule0","B",3306,36,68,1.4,1.4,1.4,0,"DD0622","N",0,0,0},
	{"Guirlande_B_Fil0","B",3306,35.118,63.143,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_B_Ampoule1","B",3306,35.071,58.286,1.4,1.4,1.4,0,"C39443","N",0,0,0},
	{"Guirlande_B_Fil1","B",3306,34.261,53.429,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_B_Ampoule2","B",3306,34.286,48.571,1.4,1.4,1.4,0,"1360D6","N",0,0,0},
	{"Guirlande_B_Fil2","B",3306,33.546,43.714,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_B_Ampoule3","B",3306,33.643,38.857,1.4,1.4,1.4,0,"0B8E43","N",0,0,0},
	{"Guirlande_B_Fil3","B",3306,32.975,34,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_B_Ampoule4","B",3306,33.143,29.143,1.4,1.4,1.4,0,"EFE3C2","N",0,0,0},
	{"Guirlande_B_Fil4","B",3306,32.546,24.286,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_B_Ampoule5","B",3306,32.786,19.429,1.4,1.4,1.4,0,"DE5693","N",0,0,0},
	{"Guirlande_B_Fil5","B",3306,32.261,14.571,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_B_Ampoule6","B",3306,32.571,9.714,1.4,1.4,1.4,0,"DD0622","N",0,0,0},
	{"Guirlande_B_Fil6","B",3306,32.118,4.857,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_B_Ampoule7","B",3306,32.5,0,1.4,1.4,1.4,0,"C39443","N",0,0,0},
	{"Guirlande_B_Fil7","B",3306,32.118,-4.857,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_B_Ampoule8","B",3306,32.571,-9.714,1.4,1.4,1.4,0,"1360D6","N",0,0,0},
	{"Guirlande_B_Fil8","B",3306,32.261,-14.571,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_B_Ampoule9","B",3306,32.786,-19.429,1.4,1.4,1.4,0,"0B8E43","N",0,0,0},
	{"Guirlande_B_Fil9","B",3306,32.546,-24.286,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_B_Ampoule10","B",3306,33.143,-29.143,1.4,1.4,1.4,0,"EFE3C2","N",0,0,0},
	{"Guirlande_B_Fil10","B",3306,32.975,-34,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_B_Ampoule11","B",3306,33.643,-38.857,1.4,1.4,1.4,0,"DE5693","N",0,0,0},
	{"Guirlande_B_Fil11","B",3306,33.546,-43.714,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_B_Ampoule12","B",3306,34.286,-48.571,1.4,1.4,1.4,0,"DD0622","N",0,0,0},
	{"Guirlande_B_Fil12","B",3306,34.261,-53.429,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_B_Ampoule13","B",3306,35.071,-58.286,1.4,1.4,1.4,0,"C39443","N",0,0,0},
	{"Guirlande_B_Fil13","B",3306,35.118,-63.143,0.25,0.25,9.714,0,"22252C","T",0,0,0},
	{"Guirlande_B_Ampoule14","B",3306,36,-68,1.4,1.4,1.4,0,"1360D6","N",0,0,0}
} end
DATA[#DATA + 1] = function() return "Decor/Rue", {
	{"BonhommeA_Bas","B",3292,5.5,76,11,11,11,0,"F2F7FC","W",0,2,0},
	{"BonhommeA_Mil","B",3292,14.3,76,8.14,7.04,8.14,0,"F2F7FC","W",0,0,0},
	{"BonhommeA_Tete","B",3292,20.9,76,5.72,5.72,5.72,0,"F2F7FC","W",0,0,0},
	{"BonhommeA_Nez","B",3292,21.12,72.48,0.88,0.88,2.64,0,"E7680B","S",0,0,0},
	{"BonhommeA_OeilG","B",3290.68,22.44,73.03,0.77,0.77,0.44,0,"22252C","S",0,0,0},
	{"BonhommeA_OeilD","B",3293.32,22.44,73.03,0.77,0.77,0.44,0,"22252C","S",0,0,0},
	{"BonhommeA_Echarpe","B",3292,18.04,76,6.38,1.43,6.38,0,"DD0622","T",0,0,0},
	{"BonhommeA_Chapeau","B",3292,24.64,76,4.84,2.64,4.84,0,"22252C","T",0,0,0},
	{"BonhommeA_Bord","B",3292,23.32,76,7.26,0.55,7.26,0,"22252C","T",0,0,0},
	{"BonhommeA_Bouton0","B",3292,15.62,72.48,0.77,0.77,0.55,0,"22252C","S",0,0,0},
	{"BonhommeA_Bouton1","B",3292,13.64,72.48,0.77,0.77,0.55,0,"22252C","S",0,0,0},
	{"BonhommeA_Bouton2","B",3292,11.66,72.48,0.77,0.77,0.55,0,"22252C","S",0,0,0},
	{"BonhommeA_BrasG","B",3285.62,16.06,76,4.62,0.55,0.55,28.648,"5E3B26","T",0,0,0},
	{"BonhommeA_BrasD","B",3298.38,16.06,76,4.62,0.55,0.55,-28.648,"5E3B26","T",0,0,0},
	{"BonhommeB_Bas","B",3314,4,-108,8,8,8,0,"F2F7FC","W",0,0,0},
	{"BonhommeB_Mil","B",3314,10.4,-108,5.92,5.12,5.92,0,"F2F7FC","W",0,0,0},
	{"BonhommeB_Tete","B",3314,15.2,-108,4.16,4.16,4.16,0,"F2F7FC","W",0,0,0},
	{"BonhommeB_Nez","B",3314,15.36,-110.56,0.64,0.64,1.92,0,"E7680B","S",0,0,0},
	{"BonhommeB_OeilG","B",3313.04,16.32,-110.16,0.56,0.56,0.32,0,"22252C","S",0,0,0},
	{"BonhommeB_OeilD","B",3314.96,16.32,-110.16,0.56,0.56,0.32,0,"22252C","S",0,0,0},
	{"BonhommeB_Echarpe","B",3314,13.12,-108,4.64,1.04,4.64,0,"DD0622","T",0,0,0},
	{"BonhommeB_Chapeau","B",3314,17.92,-108,3.52,1.92,3.52,0,"22252C","T",0,0,0},
	{"BonhommeB_Bord","B",3314,16.96,-108,5.28,0.4,5.28,0,"22252C","T",0,0,0},
	{"BonhommeB_Bouton0","B",3314,11.36,-110.56,0.56,0.56,0.4,0,"22252C","S",0,0,0},
	{"BonhommeB_Bouton1","B",3314,9.92,-110.56,0.56,0.56,0.4,0,"22252C","S",0,0,0},
	{"BonhommeB_Bouton2","B",3314,8.48,-110.56,0.56,0.56,0.4,0,"22252C","S",0,0,0},
	{"BonhommeB_BrasG","B",3309.36,11.68,-108,3.36,0.4,0.4,28.648,"5E3B26","T",0,0,0},
	{"BonhommeB_BrasD","B",3318.64,11.68,-108,3.36,0.4,0.4,-28.648,"5E3B26","T",0,0,0},
	{"Banc0_Assise","B",3040,1.9,128,6.4,0.5,1.8,0,"C98F5A","T",0,0,0},
	{"Banc0_Dossier","B",3040,3.4,127.3,6.4,2.4,0.4,0,"C98F5A","T",0,0,0},
	{"Banc0_Pied-1","B",3037.4,0.9,128,0.5,1.8,1.6,0,"13254C","T",0,0,0},
	{"Banc0_Pied1","B",3042.6,0.9,128,0.5,1.8,1.6,0,"13254C","T",0,0,0},
	{"Banc1_Assise","B",3260,1.9,-76,6.4,0.5,1.8,0,"C98F5A","T",0,0,0},
	{"Banc1_Dossier","B",3260,3.4,-76.7,6.4,2.4,0.4,0,"C98F5A","T",0,0,0},
	{"Banc1_Pied-1","B",3257.4,0.9,-76,0.5,1.8,1.6,0,"13254C","T",0,0,0},
	{"Banc1_Pied1","B",3262.6,0.9,-76,0.5,1.8,1.6,0,"13254C","T",0,0,0},
	{"Banc2_Assise","B",3310,1.9,76,6.4,0.5,1.8,0,"C98F5A","T",0,0,0},
	{"Banc2_Dossier","B",3310,3.4,75.3,6.4,2.4,0.4,0,"C98F5A","T",0,0,0},
	{"Banc2_Pied-1","B",3307.4,0.9,76,0.5,1.8,1.6,0,"13254C","T",0,0,0},
	{"Banc2_Pied1","B",3312.6,0.9,76,0.5,1.8,1.6,0,"13254C","T",0,0,0},
	{"Poubelle0_Corps","B",3076,1.7,130,2,3.4,2,0,"085A36","T",0,0,0},
	{"Poubelle0_Neige","B",3076,3.6,130,2.4,0.5,2.4,0,"F2F7FC","W",0,0,0},
	{"Poubelle1_Corps","B",3256,1.7,-80,2,3.4,2,0,"085A36","T",0,0,0},
	{"Poubelle1_Neige","B",3256,3.6,-80,2.4,0.5,2.4,0,"F2F7FC","W",0,0,0},
	{"Poubelle2_Corps","B",3250,1.7,80,2,3.4,2,0,"085A36","T",0,0,0},
	{"Poubelle2_Neige","B",3250,3.6,80,2.4,0.5,2.4,0,"F2F7FC","W",0,0,0}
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

-- ---------------------------------------------------------------- volumes reserves du gabarit (sapin et patinoire) : remplaces par les vrais decors
local mr = pilote:FindFirstChild("Monument_Reserve")
if mr then mr:Destroy(); note("1. dossier Monument_Reserve du gabarit retire (sapin et patinoire construits).") end
-- ---------------------------------------------------------------- reperes des 4 passants (lutins et pingouins, OBJ-009) : donnees seulement, aucun PNJ
local tr = pilote:FindFirstChild("Trajets")
local old = tr:FindFirstChild("Passants")
if old then old:Destroy() end
local ps = Instance.new("Folder"); ps.Name = "Passants"; ps.Parent = tr
local PATHS = {N1={"Loop",{{3082,72},{3110,72},{3140,72},{3140,79},{3110,79},{3082,79}}},N2={"PingPong",{{3200,72},{3236,72},{3272,72}}},S1={"Loop",{{3092,-72},{3120,-72},{3140,-72},{3140,-79},{3120,-79},{3092,-79}}},S2={"PingPong",{{3200,-72},{3236,-72},{3272,-72}}}}
for pname, def in PATHS do
	for i, pt in def[2] do
		local p = Instance.new("Part")
		p.Name = ("Passant_%s_%02d"):format(pname, i)
		p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
		p.Size = Vector3.new(2, 0.4, 2); p.Position = Vector3.new(pt[1], 0.3, pt[2])
		p.Material = Enum.Material.Neon; p.Color = Color3.fromHex("2BB3B1"); p.Transparency = 0.35
		p:SetAttribute("Trajet", pname); p:SetAttribute("Ordre", i); p:SetAttribute("Mode", def[1])
		p.Parent = ps
	end
end
note("2. 4 trajets de passants poses dans Trajets/Passants (2 par trottoir ; reperes visibles, a masquer quand le code lit WitnessPaths/Zone_3).")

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
