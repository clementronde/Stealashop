-- Steal a Shop, événements admin (24/12) : VOLCAN, nouvelle fumée. LAB, en Edit, sans Play. Copie de evt_disco_volcan_lab_2026-12-23.luau (v4, validé) : volcan, lave, ciel rouge, météores et caisse identiques, seule la fumée change.
-- Rien n'est publié (maillages et images lus dans content/textures/StealAShopFX/event_v8/), aucun script posé, aucune boucle qui reste, aucune connexion.
-- Tout va dans Workspace/_PROTO_EVENT_ADMIN. ACTION = "RETIRER" efface ce dossier et remet la lumière et le ciel d'avant. NE PAS ENREGISTRER la place.
-- Écrit par StealAShop-Art/VFX_Calques/2026-12-24_Evenements_v2/lab/gen.py.
local ACTION = "POSER" -- "POSER" (dure 17 s : la fumée grandit puis se fige), "FUMER" (la relance), "FIGER", "MESURER" ou "RETIRER"
local DRY_RUN = true
local SCENE = "volcan" -- "volcan" ou "tirage"
local CIEL = "neuf"
local INSTANT = 6 -- seconde du film montrée
-- volcan
local NAPPES, GOUTTES_MAX = 43, 40 -- téléphone : 20 et 12
local FUMEE = 1 -- téléphone : 0.5
local VUE = "lobby" -- "parcelle", "lobby", "entree", "zone3" ou "chute" : place le personnage, la lueur et les roches pour cette image
local IMPACT = Vector3.new(500, 0, -4) -- où tombe la roche montrée (zone 3)
local METEORE = "chute" -- "chute" (ombre au sol), "fendu" ou "ouvert" (vraie caisse)

local NOM, T = "_PROTO_EVENT_ADMIN", "rbxasset://textures/StealAShopFX/event_v8/"
local AS, CS, RS, Lighting = game:GetService("AssetService"), game:GetService("CollectionService"), game:GetService("ReplicatedStorage"), game:GetService("Lighting")
assert(not game:GetService("RunService"):IsRunning(), "En Edit seulement, pas en Play")
assert(game.GameId == 10779757060, "Seulement dans le LAB (univers 10779757060)")
local V3, RGB, rad = Vector3.new, Color3.fromRGB, math.rad
local K = 1.45 -- échelle du volcan
local PLACE = {
	volcan = CFrame.new(-1000, 0, 0) * CFrame.Angles(0, rad(-90), 0),
}
local PIECES = {
	{ g = "volcan", nom = "Volcan_Lave", fichier = "volcan_lave", taille = Vector3.new(631.329, 452.962, 644.775), centre = Vector3.new(37.482, 189.32, -125.894), color = "volcan_lave_color", emission = "volcan_lave_emission", lueur = 3, rug = 0.55 },
	{ g = "volcan", nom = "Volcan_Roche", fichier = "volcan_roche", taille = Vector3.new(942.654, 473.258, 902.536), centre = Vector3.new(4.816, 190.025, 16.598), color = "volcan_roche_color", emission = "volcan_roche_emission", lueur = 2, rug = 0.9 },
	{ g = "meteor", nom = "Coeur", fichier = "meteor_Coeur", taille = Vector3.new(3.81, 2.836, 3.039), centre = Vector3.new(0.0, 3.057, 0.0), color = "meteor_color", roughness = "meteor_roughness", metalness = "meteor_metallic", normal = "meteor_normal", emission = "meteor_emission", lueur = 3 },
	{ g = "meteor", nom = "Eclat_01", fichier = "meteor_Eclat_01", taille = Vector3.new(4.81, 4.889, 2.848), centre = Vector3.new(-1.255, 3.742, 2.648), color = "meteor_color", roughness = "meteor_roughness", metalness = "meteor_metallic", normal = "meteor_normal", emission = "meteor_emission", lueur = 3, etats = { fendu = CFrame.new(-0.2558, 0.2127, 0.1246, 0.997, -0.0204, 0.0742, 0.0235, 0.9989, -0.0401, -0.0733, 0.0417, 0.9964), pret = CFrame.new(-0.6623, 0.5195, 0.4905, 0.9857, -0.0407, 0.1636, 0.0553, 0.9948, -0.0857, -0.1593, 0.0935, 0.9828), eclats = CFrame.new(-10.2822, -2.7172, -4.5832, -0.9324, 0.0240, -0.3606, -0.3484, 0.2049, 0.9147, 0.0959, 0.9785, -0.1827) } },
	{ g = "meteor", nom = "Eclat_02", fichier = "meteor_Eclat_02", taille = Vector3.new(4.588, 4.716, 3.895), centre = Vector3.new(3.061, 3.8, 1.838), color = "meteor_color", roughness = "meteor_roughness", metalness = "meteor_metallic", normal = "meteor_normal", emission = "meteor_emission", lueur = 3, etats = { fendu = CFrame.new(0.0056, 0.173, 0.4746, 0.9973, 0.0653, 0.0332, -0.0668, 0.9967, 0.0463, -0.0301, -0.0483, 0.9984), pret = CFrame.new(0.2049, 0.4654, 1.1695, 0.987, 0.1409, 0.0768, -0.1481, 0.984, 0.0985, -0.0617, -0.1086, 0.9922), eclats = CFrame.new(-13.3754, -2.6795, 8.3378, 0.1240, 0.8655, -0.4853, 0.8015, 0.2009, 0.5632, 0.5850, -0.4589, -0.6688) } },
	{ g = "meteor", nom = "Eclat_03", fichier = "meteor_Eclat_03", taille = Vector3.new(4.814, 2.824, 4.187), centre = Vector3.new(-1.816, 1.474, 1.155), color = "meteor_color", roughness = "meteor_roughness", metalness = "meteor_metallic", normal = "meteor_normal", emission = "meteor_emission", lueur = 3, etats = { fendu = CFrame.new(-0.2847, -0.152, 0.1301, 0.9977, -0.0129, 0.0673, 0.0092, 0.9985, 0.0543, -0.0679, -0.0536, 0.9963), pret = CFrame.new(-0.7528, -0.1875, 0.3859, 0.9887, -0.033, 0.1465, 0.0153, 0.9927, 0.1199, -0.1494, -0.1163, 0.9819), eclats = CFrame.new(-10.6069, 0.0711, 13.0535, -0.3199, 0.6752, 0.6646, -0.5828, -0.6933, 0.4238, 0.7470, -0.2518, 0.6154) } },
	{ g = "meteor", nom = "Eclat_04", fichier = "meteor_Eclat_04", taille = Vector3.new(5.66, 3.65, 5.409), centre = Vector3.new(0.071, 6.716, 0.318), color = "meteor_color", roughness = "meteor_roughness", metalness = "meteor_metallic", normal = "meteor_normal", emission = "meteor_emission", lueur = 3, etats = { fendu = CFrame.new(0.3296, 0.3719, 0.3135, 0.9972, -0.0539, 0.0525, 0.0516, 0.9976, 0.0454, -0.0548, -0.0425, 0.9976), pret = CFrame.new(0.7492, 1.0686, 0.69, 0.9863, -0.1212, 0.1119, 0.1098, 0.9886, 0.1031, -0.1231, -0.0894, 0.9884), eclats = CFrame.new(-2.4582, -5.2067, 13.2729, 0.2542, 0.1010, -0.9618, 0.0297, 0.9932, 0.1122, 0.9666, -0.0572, 0.2495) } },
	{ g = "meteor", nom = "Eclat_05", fichier = "meteor_Eclat_05", taille = Vector3.new(4.45, 2.623, 5.033), centre = Vector3.new(2.287, 1.312, -0.538), color = "meteor_color", roughness = "meteor_roughness", metalness = "meteor_metallic", normal = "meteor_normal", emission = "meteor_emission", lueur = 3, etats = { fendu = CFrame.new(0.1609, 0.0085, -0.07, 0.9971, 0.0758, -0.0054, -0.076, 0.9962, -0.0425, 0.0022, 0.0428, 0.9991), pret = CFrame.new(0.5109, 0.0782, -0.153, 0.986, 0.1658, -0.0162, -0.1666, 0.9817, -0.0927, 0.0005, 0.0941, 0.9956), eclats = CFrame.new(11.8813, 0.2244, -3.8307, 0.2904, 0.2234, 0.9304, 0.6673, -0.7442, -0.0297, 0.6858, 0.6296, -0.3652) } },
	{ g = "meteor", nom = "Eclat_06", fichier = "meteor_Eclat_06", taille = Vector3.new(3.55, 5.525, 5.246), centre = Vector3.new(-3.225, 4.092, -0.597), color = "meteor_color", roughness = "meteor_roughness", metalness = "meteor_metallic", normal = "meteor_normal", emission = "meteor_emission", lueur = 3, etats = { fendu = CFrame.new(-0.3753, 0.0793, -0.4755, 0.9991, 0.0057, 0.0431, -0.0024, 0.9971, -0.0756, -0.0434, 0.0755, 0.9962), pret = CFrame.new(-1.0557, 0.2745, -1.068, 0.9954, 0.0167, 0.094, -0.0009, 0.9862, -0.1658, -0.0955, 0.165, 0.9817), eclats = CFrame.new(8.3024, -2.8334, -8.7953, 0.2836, 0.8419, -0.4590, -0.9585, 0.2642, -0.1074, 0.0309, 0.4704, 0.8819) } },
	{ g = "meteor", nom = "Eclat_07", fichier = "meteor_Eclat_07", taille = Vector3.new(4.355, 5.241, 4.437), centre = Vector3.new(2.932, 4.312, -1.833), color = "meteor_color", roughness = "meteor_roughness", metalness = "meteor_metallic", normal = "meteor_normal", emission = "meteor_emission", lueur = 3, etats = { fendu = CFrame.new(0.578, 0.0834, 0.1249, 0.9969, -0.0355, 0.0697, 0.0328, 0.9987, 0.0396, -0.071, -0.0372, 0.9968), pret = CFrame.new(3.4068, 0.8649, 0.1334, 0.9852, -0.0814, 0.1509, 0.0683, 0.9936, 0.0899, -0.1572, -0.0783, 0.9845), eclats = CFrame.new(7.5999, -2.7502, -15.4830, 0.5917, -0.2917, 0.7515, 0.8056, 0.2496, -0.5373, -0.0308, 0.9234, 0.3826) } },
	{ g = "meteor", nom = "Eclat_08", fichier = "meteor_Eclat_08", taille = Vector3.new(4.977, 2.513, 3.659), centre = Vector3.new(-0.58, 1.607, -2.24), color = "meteor_color", roughness = "meteor_roughness", metalness = "meteor_metallic", normal = "meteor_normal", emission = "meteor_emission", lueur = 3, etats = { fendu = CFrame.new(-0.0034, -0.36, -0.4802, 0.9995, -0.0212, 0.0219, 0.0229, 0.9964, -0.0814, -0.0201, 0.0819, 0.9964), pret = CFrame.new(-0.951, -0.4885, -1.2527, 0.9978, -0.0441, 0.0502, 0.0524, 0.9827, -0.1777, -0.0415, 0.1799, 0.9828), eclats = CFrame.new(-6.6452, -0.2770, -12.3562, 0.4892, 0.6719, -0.5561, -0.2392, -0.5098, -0.8264, -0.8387, 0.5373, -0.0887) } },
	{ g = "meteor", nom = "Eclat_09", fichier = "meteor_Eclat_09", taille = Vector3.new(5.019, 3.939, 3.383), centre = Vector3.new(-1.012, 4.632, -2.713), color = "meteor_color", roughness = "meteor_roughness", metalness = "meteor_metallic", normal = "meteor_normal", emission = "meteor_emission", lueur = 3, etats = { fendu = CFrame.new(-0.3822, 0.2965, -0.0619, 0.9981, 0.0376, -0.0486, -0.0345, 0.9974, 0.0628, 0.0508, -0.061, 0.9968), pret = CFrame.new(-2.0197, 2.5371, -0.3664, 0.9909, 0.0864, -0.1034, -0.0715, 0.9876, 0.1398, 0.1142, -0.1311, 0.9848), eclats = CFrame.new(-9.2469, -3.0937, -12.4342, 0.9382, 0.3316, -0.0989, -0.2179, 0.3443, -0.9132, -0.2688, 0.8784, 0.3953) } },
}

local COULEE = { { 41.8, 20.0, -324.3, 93.5 }, { 41.1, 48.0, -293.5, 87.5 }, { 27.1, 76.0, -267.1, 78.2 }, { 16.2, 104.0, -241.6, 73.8 }, { 9.6, 132.0, -217.5, 68.4 }, { 3.3, 160.0, -196.7, 61.5 }, { -4.1, 188.0, -182.4, 60.7 }, { -3.4, 216.0, -171.2, 58.6 }, { 0.9, 244.0, -159.8, 58.9 }, { 4.2, 272.0, -155.6, 60.2 }, { 7.9, 300.0, -151.7, 64.1 }, { 7.2, 328.0, -149.1, 70.1 }, { 13.0, 356.0, -101.9, 75.7 } } -- milieu, hauteur, profondeur, largeur de la grande coulée (repère du modèle)
local function lisse(a, b, x) local u = math.clamp((x - a) / (b - a), 0, 1) return u * u * (3 - 2 * u) end
local function mel(a, b, k) return a + (b - a) * k end

-- ==== retirer, et remettre la lumière
local REGLAGES = { "Brightness", "Ambient", "OutdoorAmbient", "ExposureCompensation", "EnvironmentDiffuseScale", "EnvironmentSpecularScale" }
local ancien = workspace:FindFirstChild(NOM)
local atm = Lighting:FindFirstChildOfClass("Atmosphere")
if ACTION == "FUMER" or ACTION == "FIGER" then
	assert(ancien, "rien de posé")
	for _, k in ancien:GetDescendants() do if k:IsA("ParticleEmitter") then k.TimeScale = ACTION == "FUMER" and 1 or 0 end end
	return
end
if ACTION == "MESURER" then
	assert(ancien, "rien de posé à mesurer")
	local St, noms = game:GetService("Stats"), { "SceneTriangleCount", "SceneDrawcallCount", "FrameTime", "RenderCPUFrameTime", "RenderGPUFrameTime" }
	local function moyenne()
		task.wait(0.7)
		local s = {}
		for _ = 1, 60 do
			task.wait()
			for i, n in noms do
				local ok, v = pcall(function() return St[n] end)
				s[i] = ok and (s[i] or 0) + v / 60 or 0
			end
		end
		return s
	end
	local avec = moyenne()
	ancien.Parent = nil
	local ok, sans = pcall(moyenne)
	ancien.Parent = workspace
	assert(ok, sans)
	for i, n in noms do print(("[EVT4] mesure %s : avec %.4f, sans %.4f, écart %.4f"):format(n, avec[i], sans[i], avec[i] - sans[i])) end
	return
end
if DRY_RUN then
	print(("[EVT4] essai à blanc : %s ; dossier déjà là : %s ; Atmosphere : %s"):format(ACTION .. " " .. SCENE, tostring(ancien ~= nil), atm and ("Density %.2f, Haze %.2f"):format(atm.Density, atm.Haze) or "absente"))
	return
end
if ancien then
	if atm and ancien:GetAttribute("AtmDensity") then
		for _, p in { "Color", "Decay", "Density", "Haze", "Glare", "Offset" } do atm[p] = ancien:GetAttribute("Atm" .. p) end
		print("[EVT4] lumière d'avant remise")
	end
	for _, p in REGLAGES do
		local v = ancien:GetAttribute("Lum" .. p)
		if v ~= nil then Lighting[p] = v end
	end
	local cc = Lighting:FindFirstChild("_PROTO_EVT_CC")
	if cc then cc:Destroy() end
	local faux = Lighting:FindFirstChild("_PROTO_EVT_SKY")
	if faux then faux:Destroy() end
	local vrai = ancien:FindFirstChildOfClass("Sky")
	if vrai then vrai.Parent = Lighting print("[EVT4] ciel d'avant remis") end
	print("[EVT4] retiré :", #ancien:GetDescendants(), "instances")
	ancien:Destroy()
end
if ACTION == "RETIRER" then return end
local F = Instance.new("Folder")
F.Name, F.Parent = NOM, workspace

local THEMES = {
	volcan = {
		valide = { RGB(255, 154, 140), RGB(224, 90, 70), 0.17, 1, 0.35, RGB(255, 188, 168), 0, 0 },
		neuf = { RGB(236, 150, 122), RGB(176, 74, 56), 0.13, 0.8, 0.35, RGB(248, 234, 228), 0, 0.02 }, -- le rouge vient du ciel peint : la rue garde ses couleurs, un peu plus sombre qu'en v3, SHOP 3 reste violet
	},
}
local th = THEMES[SCENE] and CIEL ~= "aucun" and (THEMES[SCENE][CIEL] or THEMES[SCENE].valide)
if th and atm then
	for _, p in { "Color", "Decay", "Density", "Haze", "Glare", "Offset" } do F:SetAttribute("Atm" .. p, atm[p]) end
	atm.Color, atm.Decay, atm.Density, atm.Haze, atm.Offset = th[1], th[2], th[3], th[4], th[5]
	local cc = Instance.new("ColorCorrectionEffect")
	if SCENE == "volcan" and CIEL == "neuf" then -- quatre faces différentes, en tournant à droite : Ft, Lf (zones), Bk, Rt (volcan). Ni soleil ni lune
		local vrai, s = Lighting:FindFirstChildOfClass("Sky"), Instance.new("Sky")
		s.Name, s.CelestialBodiesShown, s.StarCount = "_PROTO_EVT_SKY", false, 0
		for p, n in { SkyboxFt = "ft", SkyboxLf = "lf", SkyboxBk = "bk", SkyboxRt = "rt", SkyboxUp = "haut", SkyboxDn = "bas" } do s[p] = T .. "ciel_rouge_" .. n .. ".png" end
		if vrai then vrai.Parent = F end -- rangé dans le dossier d'essai, remis par RETIRER
		s.Parent = Lighting
	end
	cc.Name, cc.TintColor, cc.Saturation, cc.Contrast, cc.Brightness, cc.Parent = "_PROTO_EVT_CC", th[6], th[7], th[8], th[9] or 0, Lighting
end

-- ==== outils
local cartes, modelesMesh = {}, {}
local function carte(nom)
	if not cartes[nom] then cartes[nom] = Content.fromObject(AS:CreateEditableImageAsync(Content.fromUri(T .. nom .. ".png"))) end
	return cartes[nom]
end
local function dossier(nom)
	local f = Instance.new("Folder")
	f.Name, f.Parent = nom, F
	return f
end
local function maillage(fichier, parent)
	if not modelesMesh[fichier] then
		modelesMesh[fichier] = AS:CreateMeshPartAsync(Content.fromUri(T .. fichier .. ".mesh"), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise })
	end
	local m = modelesMesh[fichier]:Clone()
	m.Anchored, m.CanCollide, m.CanQuery, m.CanTouch, m.CastShadow = true, false, false, false, false
	m.Parent = parent
	return m
end
local function habit(m, color, emission, force, autres)
	local sa = Instance.new("SurfaceAppearance")
	sa.ColorMapContent = carte(color)
	for prop, nom in autres or {} do sa[prop] = carte(nom) end
	if emission then
		sa.EmissiveMaskContent = carte(emission)
		sa.EmissiveTint, sa.EmissiveStrength = Color3.new(1, 1, 1), force
	end
	sa.Parent = m
	return sa
end
local function bloc(parent, nom, taille, cf, couleur, matiere, transp)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material, p.Transparency = nom, taille, cf, couleur, matiere or Enum.Material.SmoothPlastic, transp or 0
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = parent
	return p
end
local porte = bloc(F, "Porteur", V3(0.1, 0.1, 0.1), CFrame.new(), RGB(0, 0, 0), nil, 1)
local function attache(cf)
	local a = Instance.new("Attachment")
	a.Parent = porte
	a.WorldCFrame = cf
	return a
end
local function ruban(nom, a, b, w0, w1, texture, couleur, transp, props)
	local k = Instance.new("Beam")
	k.Name, k.Attachment0, k.Attachment1, k.Width0, k.Width1, k.Segments = nom, a, b, w0, w1, 1
	k.Texture, k.TextureMode, k.TextureLength, k.TextureSpeed = T .. texture .. ".png", Enum.TextureMode.Stretch, 1, 0
	k.LightInfluence, k.Brightness, k.Color, k.Transparency = 0, 1, ColorSequence.new(couleur), transp
	for p, v in props or {} do k[p] = v end
	k.Parent = porte
	return k
end
local CREUX = RaycastParams.new()
CREUX.FilterType, CREUX.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { F }
local function rayon(o, d) -- les pièces invisibles (limites, Bounds, zone safe) n'arrêtent pas la lumière : on les ignore
	for _ = 1, 16 do
		local h = workspace:Raycast(o, d, CREUX)
		if not h or h.Instance.Transparency < 0.9 then return h end
		CREUX:AddToFilter(h.Instance)
	end
	return nil
end
local function pieces(groupe, parent, fait)
	for _, p in PIECES do
		if p.g ~= groupe then continue end
		local m = maillage(p.fichier, parent)
		m.Name, m.Size = p.nom, p.taille
		local sa = habit(m, p.color, p.emission, p.lueur or 2, { RoughnessMapContent = p.roughness, MetalnessMapContent = p.metalness, NormalMapContent = p.normal })
		fait(p, m, sa)
	end
end
local function joueur(ou)
	local cf = CFrame.new(ou) * CFrame.Angles(0, rad(-90), 0)
	for _, b in { { 1, 2, -0.5, 1, "2F6FDB" }, { 1, 2, 0.5, 1, "2F6FDB" }, { 2, 1.9, 0, 2.95, "E8E8EE" }, { 1, 1.9, -1.5, 2.95, "F2C28B" }, { 1, 1.9, 1.5, 2.95, "F2C28B" }, { 1.15, 1.15, 0, 4.45, "F2C28B" } } do
		bloc(F, "Perso", V3(b[1] * 0.97, b[2], 1), cf * CFrame.new(b[3], b[4], 0), Color3.fromHex(b[5]))
	end
end
local function caisse(noms, cf, echelle)
	local boites = RS.Assets:FindFirstChild("Boxes")
	for _, nom in noms do
		local src = boites and boites:FindFirstChild(nom, true)
		if src then
			local c = src:Clone()
			for _, d in c:GetDescendants() do if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanQuery = true, false, false end end
			c.Parent = F
			c:ScaleTo(src:GetScale() * echelle)
			c:PivotTo(cf)
			print("[EVT4] vraie caisse :", nom)
			return
		end
	end
	warn("[EVT4] caisse absente :", table.concat(noms, ", "))
end
local t = INSTANT

-- ==== VOLCAN
if SCENE == "volcan" then
	local cv = PLACE.volcan
	local VX = cv.Position.X
	local a = lisse(0.2, 1.7, t)
	pieces("volcan", dossier("Volcan"), function(p, m, sa)
		m.Size, m.CFrame = p.taille * K, cv * CFrame.new(p.centre * K)
		if p.nom == "Volcan_Roche" then sa.Color, sa.EmissiveStrength = RGB(150, 118, 118), mel(1.5, 5, a) else sa.EmissiveStrength = mel(1, 7, a) end
	end)
	local function repere(p, x)
		x = x.Magnitude > 1 and x.Unit or Vector3.yAxis
		return CFrame.fromMatrix(p, x, x:Cross(math.abs(x.X) > 0.9 and Vector3.zAxis or Vector3.xAxis).Unit)
	end
	-- la coulée : des rubans bout à bout, la texture défile vers le bas (TextureSpeed), révélés du haut vers le bas
	local front = mel(390, 0, lisse(1.4, 5.6, t))
	local function pt(i) local c = COULEE[math.clamp(i, 1, #COULEE)] return (cv * CFrame.new(V3(c[1], c[2] + 2, c[3] - 7) * K)).Position end
	local function tangente(i) return (pt(i - 1) - pt(i + 1)).Unit end -- vers le bas ; la même des deux côtés d'un raccord : pas de cassure
	local long = 0
	for i = #COULEE, 2, -1 do
		if COULEE[i][2] < front then break end
		local pas = (pt(i - 1) - pt(i)).Magnitude
		local k = ruban("Coulee", attache(repere(pt(i), tangente(i) * 9)), attache(repere(pt(i - 1), tangente(i - 1) * 9)), COULEE[i][4] * K, COULEE[i - 1][4] * K, "coulee", RGB(255, 255, 255), NumberSequence.new(0),
			{ FaceCamera = true, Segments = 6, CurveSize0 = pas / 3, CurveSize1 = pas / 3, LightEmission = 0.25, Brightness = 1.5, TextureSpeed = 0.5, TextureMode = Enum.TextureMode.Wrap, TextureLength = 220 })
		k:SetTextureOffset(-(long / 220) % 1)
		long += pas
	end
	-- colonne : un jet continu. Chaque nappe est la parabole du magma, tracée par deux Beams dont la texture monte ; le bout se déchire
	local G, TD, CAD, HB, LAC = 112, 1.4, 22, 400 * K, 360 * K
	local jr, na = Random.new(21), 0
	for q = 1, NAPPES do
		local f = (q * 0.618) % 1
		local g = f < 0.28 and { 26, 10, 32, 0.84, 1.18, 50, 74, 0.8 } or f < 0.62 and { 30, 34, 66, 0.6, 0.95, 34, 52, 0.93 } or { 34, 58, 98, 0.34, 0.68, 22, 36, 0.93 } -- rayon, écart, hauteur, largeur, part de la parabole : étroit en bas, évasé en haut, il retombe en parapluie
		local an, r0, vl, la = 2.4 * q + jr:NextNumber(-0.3, 0.3), g[1] * jr:NextNumber(0.6, 1), jr:NextNumber(g[2], g[3]), jr:NextNumber(g[6], g[7])
		local v0 = math.sqrt(2 * G * 430 * jr:NextNumber(g[4], g[5]) * (1 + 0.07 * math.sin(t * 1.9 + q))) -- dans le jeu : la même onde lente, à chaque image
		local T = math.min(t - TD, 2 * v0 / G * g[8])
		if T <= 0.05 then continue end
		na += 1
		local o, v = V3(VX + math.cos(an) * r0, LAC - 22, math.sin(an) * r0), V3(math.cos(an) * vl, v0, math.sin(an) * vl)
		local function P(d) return o + v * d - V3(0, 0.5 * G * d * d, 0) end
		local function Vt(d) return v - V3(0, G * d, 0) end
		for _, s in { { 0, 0.5, "jet_corps" }, { 0.36, 1, "jet_langues" } } do
			local d0, d1 = s[1] * T, s[2] * T
			local bout = s[3] == "jet_langues"
			local k = ruban("Jet", attache(repere(P(d0), Vt(d0))), attache(repere(P(d1), Vt(d1))), la * (0.6 + 1.05 * s[1]), la * (0.6 + 1.05 * s[2]), s[3], RGB(255, 255, 255),
				bout and NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0), NumberSequenceKeypoint.new(0.6, 0.1), NumberSequenceKeypoint.new(1, 1) }) or NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.75, 0), NumberSequenceKeypoint.new(1, 1) }),
				{ FaceCamera = true, Segments = 14, LightEmission = 0.25, Brightness = 1.5, TextureMode = Enum.TextureMode.Wrap, TextureLength = 260, TextureSpeed = 1.1,
				CurveSize0 = Vt(d0).Magnitude * (d1 - d0) / 3, CurveSize1 = Vt(d1).Magnitude * (d1 - d0) / 3 })
			k.Color = bout and ColorSequence.new(RGB(255, 225, 190), RGB(255, 130, 60)) or ColorSequence.new(RGB(255, 255, 255), RGB(255, 225, 190))
			k:SetTextureOffset(q * 0.37 % 1)
		end
	end
	-- petites gouttes étirées, couchées sur leur vitesse
	local gr, cd, n = Random.new(3), dossier("Colonne"), 0
	for k = 0, math.max(0, math.floor((t - TD) * CAD)) do
		local an, ec, taille = gr:NextNumber(0, 6.283), math.sqrt(gr:NextNumber()), gr:NextNumber(3.2, 7)
		local t0 = TD + k / CAD
		local d = t - t0
		if d < 0 or n >= GOUTTES_MAX then continue end
		local gv = math.sqrt(2 * G * mel(260, 430, lisse(TD, TD + 0.6, t0))) * (1 - 0.2 * ec ^ 2)
		local y, vy, age = LAC - 8 + gv * d - 0.5 * G * d * d, gv - G * d, d / (2 * gv / G)
		if y < LAC - 20 and d > 1 then continue end
		n += 1
		local chaud = mel(0.95, 0.55, lisse(0.12, 1.02, age))
		local nom = chaud > 0.75 and "vif" or "moyen"
		local lat = V3(math.cos(an) * ec * 20, 0, math.sin(an) * ec * 46)
		local m = maillage("goutte" .. k % 3, cd)
		m.Size = m.Size * taille * V3(1, 1.7 + 2 * math.min(1, math.abs(vy) / 150), 1)
		local c = repere(V3(VX, y, 0) + V3(math.cos(an), 0, math.sin(an)) * ec * 66 + lat * d, lat + V3(0, vy, 0))
		m.CFrame = c * CFrame.Angles(0, 0, rad(-90)) -- l'axe Y de la goutte suit sa vitesse
		habit(m, "magma_" .. nom, "magma_" .. nom, nom == "vif" and 3 or 2)
	end
	-- météores en arc, traînée de feu et de fumée
	local sol = rayon(IMPACT + V3(0, 120, 0), V3(0, -160, 0))
	local I = sol and sol.Position or IMPACT
	local function meteore(cf, s, etat)
		pieces("meteor", F, function(p, m, sa)
			if p.nom == "Coeur" then m:Destroy() return end -- le coffre du modèle laisse la place à la vraie caisse
			sa.EmissiveStrength = 5
			local e = p.etats and (etat == "fendu" and p.etats.fendu or etat == "ouvert" and p.etats.eclats) or CFrame.identity
			if etat == "fendu" then e = e.Rotation + e.Position * 2.3 end -- "ouvert" : places finales déjà dans etats.eclats, l'avant de la caisse est dégagé
			m.Size, m.CFrame = p.taille * s, cf * CFrame.new((e * CFrame.new(p.centre)).Position * s) * e.Rotation
		end)
	end
	-- une roche : du cratère au couloir, par-dessus le lobby. Grosse près du volcan, à sa vraie taille (9 studs) à l'arrivée
	local depart = V3(VX, HB - 10, 0)
	local function traj(fin, k, ecart)
		local D = (fin - depart).Magnitude
		return depart:Lerp(fin, k) + V3(0, 4 * math.max(140, 0.275 * D - 140) * k * (1 - k), 4 * ecart * k * (1 - k)) -- écart : en éventail, du côté opposé à la chute, pour rentrer dans la rue sans toucher une façade
	end
	local function roche(fin, k, q, ecart)
		local s = mel(4.5, 1, k)
		meteore(CFrame.new(traj(fin, k, ecart)) * CFrame.Angles(q, q * 2, 0) * CFrame.new(0, -4.27 * s, 0), s)
		for _, r in { { "Fumee", 0.2, 9, 17, RGB(58, 44, 48), 0 }, { "Feu", 0.1, 8.5, 1, RGB(255, 140, 40), 0.75 } } do
			local seg = 6
			for j = 0, seg - 1 do
				local k0, k1 = k - r[2] * j / seg, k - r[2] * (j + 1) / seg
				if k1 < 0 then break end
				ruban("Traine" .. r[1], attache(CFrame.new(traj(fin, k0, ecart))), attache(CFrame.new(traj(fin, k1, ecart))), mel(r[3], r[4], j / seg) * mel(4.5, 1, k0), mel(r[3], r[4], (j + 1) / seg) * mel(4.5, 1, k1), "traine", r[5],
					NumberSequence.new(0.12 + 0.88 * j / seg, 0.12 + 0.88 * (j + 1) / seg), { FaceCamera = true, LightEmission = r[6], ZOffset = r[6] })
			end
		end
	end
	for q, w in { { 110, 18, 0.34, -110 }, { 260, -24, 0.5, 120 }, { 640, 22, 0.44, -260 }, { 880, -15, 0.2, 300 }, { 1100, 12, 0.6, -190 }, { 400, -20, 0.62, 160 } } do roche(V3(w[1], 0, w[2]), w[3], q, w[4]) end
	-- le météore de la rue
	if METEORE == "chute" then
		roche(I, VUE == "zone3" and 0.8 or 0.965, 7, 30) -- zone3 : elle arrive de derrière et va passer au-dessus du joueur ; chute : à 0,2 s du sol
		local o = maillage("goutte1", F) -- ombre au contour irrégulier, pas un rond
		o.Name, o.Size, o.CFrame, o.Color, o.Material, o.Transparency = "Ombre", V3(11, 0.12, 9), CFrame.new(I + V3(0, 0.1, 0)), RGB(20, 12, 14), Enum.Material.SmoothPlastic, 0.3
	else
		meteore(CFrame.new(I) * CFrame.Angles(0, 0.6, 0), 1, METEORE)
		if METEORE == "fendu" then
			local m = maillage("goutte1", F)
			m.Size *= 2.75
			m.CFrame = CFrame.new(I + V3(0, 4.2, 0))
			habit(m, "magma_vif", "magma_vif", 4)
		else
			caisse({ "BOX_Z6_Epic", "BOX_Epic" }, CFrame.new(I) * CFrame.Angles(0, rad(90), 0), 3.2) -- 10 studs de haut, deux fois le joueur
			for _, q in { { V3(15, 1.3, 9), 2 }, { V3(13, 1.3, -11), 1.1 } } do -- deux lampes chaudes posées bas devant elle et tournées vers le haut : la caisse est éclairée, jamais le sol
				local s = bloc(F, "LumiereCaisse", V3(2, 2, 0.2), CFrame.lookAt(I + q[1], I + V3(0, 8, 0)), RGB(255, 220, 180), nil, 1)
				local l = Instance.new("SurfaceLight")
				l.Face, l.Angle, l.Range, l.Brightness, l.Color, l.Shadows, l.Parent = Enum.NormalId.Front, 38, 24, q[2], RGB(255, 226, 190), false, s
			end
		end
	end
	local P = ({ parcelle = V3(-74, 0.2, 134), lobby = V3(-112, 0.2, 7), entree = V3(32, 0.2, 3), zone3 = V3(416, 0.2, 4), chute = V3(530, 0.2, 7) })[VUE]
	local ph = rayon(P + V3(0, 14, 0), V3(0, -30, 0))
	joueur(ph and ph.Position or P)
	if VUE == "entree" or VUE == "zone3" then -- lueur rouge qui vient du volcan : une seule lampe chez chaque joueur, basse, dans son dos et tournée vers le haut : elle colore le joueur, jamais la chaussée
		local s = bloc(F, "Lueur", V3(2, 2, 0.2), CFrame.lookAt(P + V3(-12, 1.5, 0), P + V3(0, 6.5, 0)), RGB(255, 90, 30), nil, 1)
		local l = Instance.new("SurfaceLight")
		l.Face, l.Angle, l.Range, l.Brightness, l.Color, l.Shadows, l.Parent = Enum.NormalId.Front, 36, 22, 2, RGB(255, 84, 30), false, s
	end
	print(("[EVT4] volcan, instant %.1f : %d nappes, %d gouttes (320 triangles), impact en %s"):format(t, na, n, tostring(I)))
	-- fumée : deux ParticleEmitter, une planche de 16 images qui se fondent l'une dans l'autre. Le panache monte, s'élargit et penche avec le vent ; orange près du cratère, gris-brun, puis clair et transparent
	local function suite(cles, k) local s = {} for i, c in cles do s[i] = NumberSequenceKeypoint.new(c[1], c[2], k and c[3] or 0) end return NumberSequence.new(s) end
	local function teinte(cles) local s = {} for i, c in cles do s[i] = ColorSequenceKeypoint.new(c[1], RGB(c[2], c[3], c[4])) end return ColorSequence.new(s) end
	local FUMEES = {
		{ nom = "Panache", rate = 4.6, vie = { 12.5, 15.5 }, v = { 90, 122 }, ouv = 12, drag = 0.16, acc = V3(-3, 1, -5), pos = V3(-70, 60, 6), boite = { 90, 150 }, le = 0.06,
			taille = { { 0, 130, 16 }, { 0.2, 240, 34 }, { 0.5, 415, 52 }, { 1, 500, 56 } },
			coul = { { 0, 255, 150, 70 }, { 0.13, 255, 136, 70 }, { 0.25, 200, 114, 82 }, { 0.4, 154, 108, 96 }, { 0.65, 166, 132, 124 }, { 1, 214, 178, 164 } },
			transp = { { 0, 1 }, { 0.05, 0.12 }, { 0.32, 0.24 }, { 0.62, 0.46 }, { 0.82, 0.78 }, { 1, 1 } } },
		{ nom = "Base", rate = 5, vie = { 3.6, 5 }, v = { 62, 92 }, ouv = 24, drag = 0.3, acc = V3(0, 6, -6), pos = V3(-15, 55, 0), boite = { 60, 170 }, le = 0.5,
			taille = { { 0, 80, 10 }, { 0.5, 140, 20 }, { 1, 190, 24 } },
			coul = { { 0, 255, 176, 84 }, { 0.4, 255, 124, 52 }, { 1, 196, 84, 56 } },
			transp = { { 0, 1 }, { 0.12, 0.35 }, { 0.45, 0.5 }, { 1, 1 } } },
	}
	local fumees = {}
	for _, e in FUMEES do
		local p = bloc(F, "Fumee_" .. e.nom, V3(e.boite[1], 4, e.boite[2]), CFrame.new(V3(VX, LAC, 0) + e.pos), RGB(0, 0, 0), nil, 1)
		local k = Instance.new("ParticleEmitter")
		k.Name, k.Texture = "FX_FumeeVolcan_" .. e.nom, T .. "fumee_volcan_4x4.png"
		k.FlipbookLayout, k.FlipbookMode, k.FlipbookStartRandom = Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot, false
		local fondu = pcall(function() k.FlipbookBlendFrames = true end)
		k.Rate, k.Lifetime, k.Speed, k.Drag, k.Acceleration = e.rate * FUMEE, NumberRange.new(e.vie[1], e.vie[2]), NumberRange.new(e.v[1], e.v[2]), e.drag, e.acc
		k.SpreadAngle, k.EmissionDirection, k.Rotation, k.RotSpeed = Vector2.new(e.ouv, e.ouv), Enum.NormalId.Top, NumberRange.new(-40, 40), NumberRange.new(-5, 5)
		k.Size, k.Color, k.Transparency = suite(e.taille, true), teinte(e.coul), suite(e.transp)
		k.LightEmission, k.LightInfluence, k.Brightness = e.le, 0, 1
		k.Parent = p
		table.insert(fumees, k)
		local z = k.Size.Keypoints
		print(("[EVT4] fumée %s : %d particules vivantes au plus, taille au bout %.0f demandée, %.0f obtenue, fondu entre images : %s"):format(e.nom, math.ceil(k.Rate * e.vie[2]), e.taille[#e.taille][2], z[#z].Value, tostring(fondu)))
	end
	print("[EVT4] la fumée grandit : attendre 17 s avant de figer")
	task.wait(17)
	for _, k in fumees do k.TimeScale = 0 end -- figée pour les images ; ACTION = "FUMER" la relance
end

-- ==== TIRAGE : la règle de placement donnée à Cantin, jouée 40 fois
if SCENE == "tirage" then
	local zones = {}
	for _, s in CS:GetTagged("NPCStore") do
		local b, z = s:FindFirstChild("Bounds", true), s:GetAttribute("Zone")
		if not (b and b:IsA("BasePart") and z and s:IsDescendantOf(workspace)) then continue end
		local e = b.CFrame:VectorToWorldSpace(b.Size)
		local dx, dz = math.max(math.abs(e.X), b.Size.X * math.abs(b.CFrame.RightVector.X) + b.Size.Z * math.abs(b.CFrame.LookVector.X)) / 2, (b.Size.X * math.abs(b.CFrame.RightVector.Z) + b.Size.Z * math.abs(b.CFrame.LookVector.Z)) / 2
		local q = zones[z] or { x0 = math.huge, x1 = -math.huge, zs = {} }
		q.x0, q.x1 = math.min(q.x0, b.Position.X - dx), math.max(q.x1, b.Position.X + dx)
		table.insert(q.zs, { b.Position.X - dx, b.Position.X + dx, b.Position.Z - dz, b.Position.Z + dz })
		zones[z] = q
	end
	local liste, magasins = {}, {}
	for z, q in zones do table.insert(liste, z) for _, r in q.zs do table.insert(magasins, r) end end
	table.sort(liste)
	assert(#liste > 0, "aucun magasin NPCStore avec Bounds et Zone dans le Workspace")
	local rng, poses, essais, refus = Random.new(), {}, 0, { hauteur = 0, magasin = 0, encombre = 0, safe = 0, trajet = 0, proche = 0 }
	local over = OverlapParams.new()
	over.FilterType, over.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { F }
	local function test(x, z)
		local h = rayon(V3(x, 300, z), V3(0, -320, 0))
		if not h or h.Normal.Y < 0.95 or math.abs(h.Position.Y) > 2 then return nil, "hauteur" end -- un toit ou un auvent arrête le rayon : refusé
		for _, m in magasins do
			if x > m[1] - 8 and x < m[2] + 8 and z > m[3] - 8 and z < m[4] + 8 then return nil, "magasin" end
		end
		for _, s in CS:GetTagged("SafeZone") do
			if s:IsA("BasePart") then
				local l = s.CFrame:PointToObjectSpace(V3(x, s.Position.Y, z))
				if math.abs(l.X) < s.Size.X / 2 + 12 and math.abs(l.Z) < s.Size.Z / 2 + 12 then return nil, "safe" end
			end
		end
		for _, p in workspace:GetPartBoundsInBox(CFrame.new(h.Position + V3(0, 8.5, 0)), V3(13, 13, 13), over) do
			if p.CanCollide and p.Transparency < 1 then return nil, "encombre" end
		end
		local D = V3(x + 1000, 570, z).Magnitude -- les 90 derniers studs du vol : ni porte de zone, ni guirlande, ni auvent
		local pente = (570 + 4 * math.max(140, 0.275 * D - 140)) / D
		if rayon(h.Position + V3(-3, 3 * pente, 0), V3(-1, pente, (z > 0 and -1 or 1) * 4 * rng:NextNumber(60, 160) / D).Unit * 90) then return nil, "trajet" end
		for _, q in poses do if (q - h.Position).Magnitude < 25 then return nil, "proche" end end
		return h.Position
	end
	local compte = {}
	for i = 1, 40 do
		local z = liste[(i - 1) % #liste + 1]
		local q = zones[z]
		for _ = 1, 30 do
			essais += 1
			local p, raison = test(rng:NextNumber(math.max(90, q.x0), q.x1), rng:NextNumber(-60, 60))
			if p then
				table.insert(poses, p)
				compte[z] = (compte[z] or 0) + 1
				bloc(F, "Chute_Z" .. z, V3(9, 0.4, 9), CFrame.new(p + V3(0, 0.3, 0)), RGB(255, 60, 20), Enum.Material.Neon, 0.2)
				bloc(F, "Repere", V3(1, 60, 1), CFrame.new(p + V3(0, 30, 0)), RGB(255, 60, 20), Enum.Material.Neon, 0.4)
				break
			end
			refus[raison] += 1
		end
	end
	for _, z in liste do print(("[EVT4] zone %s : x %.0f à %.0f, %d points posés"):format(tostring(z), zones[z].x0, zones[z].x1, compte[z] or 0)) end
	print(("[EVT4] %d points sur 40, %d essais ; refus : hauteur %d, magasin %d, encombré %d, safe %d, trajet %d, trop proche %d"):format(#poses, essais, refus.hauteur, refus.magasin, refus.encombre, refus.safe, refus.trajet, refus.proche))
end
print("[EVT4] posé. Regarder, puis ACTION = \"RETIRER\". Ne pas enregistrer.")
