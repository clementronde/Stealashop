-- Steal a Shop, événements admin (24/12) : DISCO, nouveaux reflets. LAB, en Edit, sans Play. Remplace evt_disco_lab_2026-12-23.luau (rectangles refusés par Clément le 24/12). La boule et les ballons ne changent pas.
-- Rien n'est publié (images lues dans content/textures/StealAShopFX/event_v9/), aucun script posé, aucune boucle qui reste, aucune connexion.
-- Tout va dans Workspace/_PROTO_EVENT_ADMIN. ACTION = "RETIRER" efface ce dossier et remet la lumière et le ciel d'avant. NE PAS ENREGISTRER la place.
-- Écrit par StealAShop-Art/VFX_Calques/2026-12-24_Evenements_v2/lab/gen.py.
local ACTION = "POSER" -- "POSER", "BOUGER" (pose, tourne 8 s, mesure et s'arrête seul), "MESURER" (coût de ce qui est posé, 4 s, la caméra ne bouge pas) ou "RETIRER"
local DRY_RUN = true
local SCENE = "disco"
local CIEL = "soir" -- "soir" (ciel de soirée peint, lumière baissée) ou "jour" (ciel et lumière d'aujourd'hui, voile violet léger)
local SOIR = 0.45 -- part de la lumière du jour gardée le soir : 0.45 conseillé, 0.3 plus sombre
local INSTANT = 6
local TELEPHONE = false
local POINT = Vector3.new(104, 0, 6) -- le joueur
local OUVERTE = false
local MARCHE = 0 -- BOUGER : le joueur avance de tant de studs par seconde vers les zones

local NOM, T = "_PROTO_EVENT_ADMIN", "rbxasset://textures/StealAShopFX/event_v9/"
local AS, CS, RS, Lighting = game:GetService("AssetService"), game:GetService("CollectionService"), game:GetService("ReplicatedStorage"), game:GetService("Lighting")
assert(not game:GetService("RunService"):IsRunning(), "En Edit seulement, pas en Play")
assert(game.GameId == 10779757060, "Seulement dans le LAB (univers 10779757060)")
local V3, RGB, rad = Vector3.new, Color3.fromRGB, math.rad
local PLACE = {
	disco = CFrame.new(330, 62, 0) * CFrame.Angles(0, rad(90), 0),
}
local CHARNIERE = { Coque_D = V3(-9, 73.4, 0), Coque_G = V3(9, 73.4, 0) }
local PIECES = {
	{ g = "disco", nom = "Ballons", fichier = "disco_Ballons", taille = Vector3.new(97.543, 41.525, 96.904), centre = Vector3.new(0.0, 128.628, 0.0), color = "disco_color", roughness = "disco_roughness", metalness = "disco_metalness", normal = "disco_normal" },
	{ g = "disco", nom = "Calotte", fichier = "disco_Calotte", taille = Vector3.new(23.8, 28.417, 23.438), centre = Vector3.new(0.0, 86.309, 0.0), color = "disco_color", roughness = "disco_roughness", metalness = "disco_metalness", normal = "disco_normal" },
	{ g = "disco", nom = "Coque_D", fichier = "disco_Coque_D", taille = Vector3.new(37.445, 75.5, 75.5), centre = Vector3.new(-18.723, 37.5, 0.0), color = "disco_color", roughness = "disco_roughness", metalness = "disco_metalness", normal = "disco_normal" },
	{ g = "disco", nom = "Coque_G", fichier = "disco_Coque_G", taille = Vector3.new(37.445, 75.5, 75.5), centre = Vector3.new(18.723, 37.5, 0.0), color = "disco_color", roughness = "disco_roughness", metalness = "disco_metalness", normal = "disco_normal" },
	{ g = "disco", nom = "Herse", fichier = "disco_Herse", taille = Vector3.new(72.828, 15.038, 72.828), centre = Vector3.new(0.0, 101.731, 0.0), color = "disco_color", roughness = "disco_roughness", metalness = "disco_metalness", normal = "disco_normal" },
}

local function lisse(a, b, x) local u = math.clamp((x - a) / (b - a), 0, 1) return u * u * (3 - 2 * u) end

-- ==== retirer, et remettre la lumière
local REGLAGES = { "Brightness", "Ambient", "OutdoorAmbient", "ExposureCompensation", "EnvironmentDiffuseScale", "EnvironmentSpecularScale" }
local ancien = workspace:FindFirstChild(NOM)
local atm = Lighting:FindFirstChildOfClass("Atmosphere")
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
	for i, n in noms do print(("[EVT5] mesure %s : avec %.4f, sans %.4f, écart %.4f"):format(n, avec[i], sans[i], avec[i] - sans[i])) end
	return
end
if DRY_RUN then
	print(("[EVT5] essai à blanc : %s ; dossier déjà là : %s ; Atmosphere : %s"):format(ACTION .. " " .. SCENE, tostring(ancien ~= nil), atm and ("Density %.2f, Haze %.2f"):format(atm.Density, atm.Haze) or "absente"))
	return
end
if ancien then
	if atm and ancien:GetAttribute("AtmDensity") then
		for _, p in { "Color", "Decay", "Density", "Haze", "Glare", "Offset" } do atm[p] = ancien:GetAttribute("Atm" .. p) end
		print("[EVT5] lumière d'avant remise")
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
	if vrai then vrai.Parent = Lighting print("[EVT5] ciel d'avant remis") end
	print("[EVT5] retiré :", #ancien:GetDescendants(), "instances")
	ancien:Destroy()
end
if ACTION == "RETIRER" then return end
local F = Instance.new("Folder")
F.Name, F.Parent = NOM, workspace

local THEMES = {
	disco = {
		jour = { RGB(172, 142, 236), RGB(98, 62, 190), 0.28, 1.2, 0.35, RGB(240, 224, 255), -0.04, 0.06, -0.08 },
		soir = { RGB(134, 84, 176), RGB(70, 44, 130), 0.24, 1.1, 0.35, RGB(232, 222, 255), 0.06, 0.08, 0 },
	},
}
local th = THEMES[SCENE] and THEMES[SCENE][CIEL]
if th and atm then
	for _, p in { "Color", "Decay", "Density", "Haze", "Glare", "Offset" } do F:SetAttribute("Atm" .. p, atm[p]) end
	atm.Color, atm.Decay, atm.Density, atm.Haze, atm.Offset = th[1], th[2], th[3], th[4], th[5]
	local cc = Instance.new("ColorCorrectionEffect")
	if CIEL == "soir" then
		for _, p in REGLAGES do F:SetAttribute("Lum" .. p, Lighting[p]) end
		print(("[EVT5] lumière d'avant : Brightness %.2f, Exposure %.2f, Ambient %s, OutdoorAmbient %s"):format(Lighting.Brightness, Lighting.ExposureCompensation, tostring(Lighting.Ambient), tostring(Lighting.OutdoorAmbient)))
		Lighting.Brightness *= SOIR
		Lighting.Ambient = Lighting.Ambient:Lerp(RGB(74, 58, 128), 0.75)
		Lighting.OutdoorAmbient = Lighting.OutdoorAmbient:Lerp(RGB(74, 58, 128), 0.75)
		Lighting.ExposureCompensation -= 0.25
		Lighting.EnvironmentDiffuseScale *= 0.6
		local vrai, s = Lighting:FindFirstChildOfClass("Sky"), Instance.new("Sky")
		s.Name, s.CelestialBodiesShown, s.StarCount = "_PROTO_EVT_SKY", false, 0
		for p, n in { SkyboxFt = "ft", SkyboxLf = "lf", SkyboxBk = "bk", SkyboxRt = "rt", SkyboxUp = "haut", SkyboxDn = "bas" } do s[p] = T .. "ciel_soir_" .. n .. ".png" end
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
			print("[EVT5] vraie caisse :", nom)
			return
		end
	end
	warn("[EVT5] caisse absente :", table.concat(noms, ", "))
end
local t = INSTANT

-- ==== DISCO (24/12) : la boule projette de la lumière
-- FOULE : deux grandes nappes d'éclats (un Beam chacune), dessinées d'après la vraie boule, posées au sol et accrochées à l'axe qui tourne. Elles éclaircissent la matière (mode additif), sans jamais la recouvrir.
-- ÉCLATS VIFS : une centaine d'éclats nets, à leur vraie place, accrochés au même axe. Certains sont reliés à la boule par un rayon visible.
-- LAMPES : de vraies SpotLight suivent les éclats vifs les plus proches du joueur : sol, objets et joueurs prennent leur couleur.
-- FAÇADES : trajets calculés une fois, puis lus (moteur du 23/12).
local COUL = { RGB(255, 36, 156), RGB(255, 186, 24), RGB(24, 196, 255), RGB(138, 64, 255), RGB(255, 238, 222) } -- couleurs des facettes ; le blanc est en minorité
local bd = dossier("Boule")
local ang = OUVERTE and rad(44) or 0
local W, BX = rad(6.4), PLACE.disco.Position.X -- toute la fête tourne ensemble, autour de l'axe vertical de la boule
local TOURNE, REPOS = {}, {}
local function tourner(p) table.insert(TOURNE, p) table.insert(REPOS, p.CFrame + V3(-BX, 0, 0)) end
pieces("disco", bd, function(p, m, sa)
	local cf = CFrame.new(p.centre)
	local h = CHARNIERE[p.nom]
	if h then cf = CFrame.new(h) * CFrame.Angles(0, 0, p.nom == "Coque_D" and -ang or ang) * CFrame.new(p.centre - h) end
	m.CFrame = PLACE.disco * cf
	if h or p.nom == "Calotte" then
		sa.EmissiveMaskContent, sa.EmissiveTint, sa.EmissiveStrength = carte(p.color), Color3.new(1, 1, 1), CIEL == "soir" and 0.75 or 0.3 -- le soir, la boule reste claire
	elseif p.nom == "Ballons" then sa.Color = RGB(120, 105, 135) end
	if h then
		local c = maillage("ceinture", bd)
		c.Name, c.Size, c.Color, c.Material = "Ceinture", V3(0.85, 77.3, 77.3), RGB(255, 233, 168), Enum.Material.Neon
		c.CFrame = PLACE.disco * CFrame.new(h) * CFrame.Angles(0, 0, p.nom == "Coque_D" and -ang or ang) * CFrame.new(V3(p.nom == "Coque_D" and -0.45 or 0.45, 37.5, 0) - h)
		tourner(c)
	end
	if h or p.nom == "Calotte" then tourner(m) end -- les ballons et la structure restent fixes
end)
local centre = (PLACE.disco * CFrame.new(0, 37.5, 0)).Position
local HB = centre.Y
for _, o in { V3(-140, 0, -84), V3(-140, 0, 84), V3(0, 0, -84), V3(0, 0, 84) } do -- quatre projecteurs de toit
	local h = rayon(V3(centre.X + o.X, 200, o.Z), V3(0, -220, 0))
	local a = V3(centre.X + o.X, (h and h.Position.Y or 30) + 4, o.Z)
	bloc(F, "Projecteur", V3(4, 4, 5), CFrame.lookAt(a, centre), RGB(42, 47, 69))
	ruban("Lumiere", attache(CFrame.new(a)), attache(CFrame.new(centre - (centre - a).Unit * 36)), 2, 7, "rayon", RGB(255, 246, 224), NumberSequence.new(0.45, 0.6), { FaceCamera = true, LightEmission = 1 })
end
local moyeu = bloc(F, "Moyeu", V3(0.2, 0.2, 0.2), CFrame.new(BX, 0, 0), RGB(0, 0, 0), nil, 1)
tourner(moyeu)
local function point(parent, p)
	local a = Instance.new("Attachment")
	a.Parent, a.Position = parent, p
	return a
end
local function couche(p, long) -- point d'accroche à plat : le ruban court le long de "long", sa largeur reste horizontale
	local a = Instance.new("Attachment")
	a.Parent = moyeu
	a.CFrame = CFrame.fromMatrix(p, long, Vector3.yAxis:Cross(long))
	return a
end
-- hauteur du sol : la plus fréquente dans la rue autour du joueur, au dixième de stud
local compteY, SOL, meilleur = {}, 0, 0
for i = 0, 19 do
	for j = -4, 4 do
		local h = rayon(V3(POINT.X + (i - 8) * 13, 60, j * 9), V3(0, -80, 0))
		if h and math.abs(h.Position.Y) < 3 then
			local y = math.round(h.Position.Y * 10) / 10
			compteY[y] = (compteY[y] or 0) + 1
			if compteY[y] > meilleur then meilleur, SOL = compteY[y], y end
		end
	end
end
do
	local l = {}
	for y, n in compteY do table.insert(l, ("%.1f : %d"):format(y, n)) end
	table.sort(l)
	print("[EVT5] hauteurs du sol (stud : nombre de points) " .. table.concat(l, ", ") .. " ; retenue", SOL)
end
local FORCE = CIEL == "soir" and 1.15 or 1.9 -- éclat des taches : plafonné pour toujours voir les pavés au travers
local HAUT = 0.18 -- hauteur réelle au-dessus du sol. Pas de ZOffset : il enfonçait les taches dès que la caméra montait
for _, q in { { "nappe_pres", 118 }, { "nappe_loin", 320 } } do
	local k = ruban("Nappe", couche(V3(-q[2], SOL + HAUT, 0), Vector3.xAxis), couche(V3(q[2], SOL + HAUT, 0), Vector3.xAxis), 2 * q[2], 2 * q[2], q[1], RGB(255, 255, 255), NumberSequence.new(0.2), { FaceCamera = false, LightEmission = 1, Brightness = FORCE })
	print(("[EVT5] %s : largeur demandée %d, obtenue %.1f"):format(q[1], 2 * q[2], k.Width0))
end
-- éclats vifs et rayons
local TAU = 2 * math.pi
local rng, VIFS_SOL, nr = Random.new(31), {}, 0
for i = 0, (TELEPHONE and 59 or 99) do
	local relie = i % 2 == 0 -- un éclat sur deux est relié à la boule ; ceux-là tombent à portée de rue, pour que trois ou quatre rayons touchent toujours le sol devant le joueur
	local u = (i * 0.7549) % 1 -- sans rapport avec l'angle : sinon les éclats forment une spirale
	local r = relie and 92 + 146 * u or 58 + 245 * u ^ 0.8
	local az = (relie and i // 2 or i) * 2.39996 + rng:NextNumber(-0.12, 0.12)
	local dist = math.sqrt(r * r + HB * HB)
	local trav = (0.7 + 0.0046 * dist) * rng:NextNumber(0.8, 1.15)
	local long = trav * math.min(dist / HB, 2.4)
	local dir = V3(math.cos(az), 0, math.sin(az))
	local blanc = i % 7 == 3
	local c = blanc and COUL[5] or COUL[(i * 3 + i // 4) % 4 + 1]
	local p = dir * r + V3(0, SOL + HAUT + 0.03, 0)
	ruban("Eclat", couche(p - dir * long, dir), couche(p + dir * long, dir), 2 * trav, 2 * trav, "eclat", c, NumberSequence.new(blanc and 0.62 or 0.4), { FaceCamera = false, LightEmission = 1, Brightness = FORCE })
	if not blanc then table.insert(VIFS_SOL, { r = r, az = az, c = c, trav = trav }) end -- les lampes ne suivent que les couleurs
	if relie then
		nr += 1
		local o = V3(0, HB, 0)
		local d = (p - o).Unit
		ruban("Rayon", point(moyeu, o + d * 36), point(moyeu, p), 1.2, 2 * trav, "rayon", c,
			NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.5, 0.6), NumberSequenceKeypoint.new(1, 0.52) }), { FaceCamera = true, LightEmission = 1, Brightness = CIEL == "soir" and 1.2 or 2 })
	end
end
-- vraies lampes : une sur le joueur, les autres sur les éclats de couleur les plus proches
local LAMPES, NL = {}, TELEPHONE and 0 or 3
local function lampe(portee, angle)
	local s = bloc(F, "Lampe", V3(0.4, 0.4, 0.4), CFrame.new(BX, HB, 0), RGB(0, 0, 0), nil, 1)
	local l = Instance.new("SpotLight")
	l.Face, l.Range, l.Angle, l.Brightness, l.Shadows, l.Parent = Enum.NormalId.Front, portee, angle, 0, false, s
	return { s = s, l = l, f = 0 }
end
local LJ = lampe(34, 17)
LJ.l.Brightness = FORCE * 4.5
for i = 1, NL do LAMPES[i] = lampe(60, 10) end
local jx, jz, fin = POINT.X, POINT.Z, POINT.X + (ACTION == "BOUGER" and MARCHE * 8 or 0)
local COTE = V3(-0.45, 0.72, 0.53) * 24 -- d'où vient la lampe du joueur : en haut, de côté, un peu dans son dos quand il court vers la boule ; sinon la caméra ne verrait que son ombre
local tri, teinte, proche = 9, COUL[1], nil
local function eclairer(theta, dt, LOT, CIBLES, n) -- ne crée rien ; le choix des éclats est refait 8 fois par seconde
	tri += dt
	if tri > 0.12 then
		tri = 0
		for _, q in VIFS_SOL do q.libre = true end
		local function pres(x0, z0, dmax)
			local m, d0 = nil, dmax * dmax
			for _, q in VIFS_SOL do
				if q.libre then
					local a = q.az + theta
					local d = (BX + q.r * math.cos(a) - x0) ^ 2 + (q.r * math.sin(a) - z0) ^ 2
					if d < d0 then m, d0 = q, d end
				end
			end
			return m
		end
		proche = pres(jx, jz, 400) or proche
		for _, L in LAMPES do
			local garde = L.q -- une lampe garde son éclat tant qu'il est près : elle ne saute pas de l'un à l'autre
			if garde then
				local a = garde.az + theta
				if (BX + garde.r * math.cos(a) - jx) ^ 2 + (garde.r * math.sin(a) - jz) ^ 2 > 78 ^ 2 then L.q = nil else garde.libre = false end
			end
		end
		for _, L in LAMPES do
			if not L.q then
				L.q = pres(jx, jz, 70)
				if L.q then
					L.q.libre, L.f = false, 0
					L.l.Color, L.l.Angle = L.q.c, math.deg(2 * math.atan(L.q.trav * 1.5 / 42))
				end
			end
		end
	end
	if proche then
		local c = teinte:Lerp(proche.c, math.min(1, dt * 2.5)) -- la couleur du joueur glisse d'un reflet au suivant
		if c ~= teinte then teinte = c LJ.l.Color = c end
	end
	local pj = V3(jx, SOL + 3, jz)
	n += 1
	LOT[n], CIBLES[n] = LJ.s, CFrame.lookAt(pj + COTE, pj)
	for _, L in LAMPES do
		local force = 0
		if L.q then
			local a = L.q.az + theta
			local p = V3(BX + L.q.r * math.cos(a), SOL, L.q.r * math.sin(a))
			n += 1
			LOT[n], CIBLES[n] = L.s, CFrame.lookAt(p + (centre - p).Unit * 42, p)
			force = FORCE * 4 * (1 - lisse(50, 76, math.sqrt((p.X - jx) ^ 2 + (p.Z - jz) ^ 2)))
		end
		if math.abs(force - L.f) > 0.1 or (force == 0 and L.f ~= 0) then L.f = L.f + math.clamp(force - L.f, -dt * 8, dt * 8) L.l.Brightness = L.f end -- s'allume et s'éteint en douceur
	end
	return n
end

-- FAÇADES
local essais, prises = 0, 0
local R_MUR = TELEPHONE and 150 or 200
local RANGEES, MIROIRS, LIBRES = {}, {}, {}
local TEINTES = {}
for i, c in COUL do TEINTES[i] = ColorSequence.new(c) end
local function rangee(bx, haut, el, pas, rg)
	local r = { bx = bx, haut = haut, el = rad(el), N = 480, T = {}, pas = TAU / 480 }
	table.insert(RANGEES, r)
	local nb = math.max(4, math.round(360 * math.cos(r.el) / pas))
	for j = 0, nb - 1 do
		local h = (j * 7 + rg * 5) % 10
		table.insert(MIROIRS, { r = r, az = TAU * (j + 0.5 * (rg % 2) + 0.17 * math.sin(j * 5.3 + rg)) / nb, c = TEINTES[h < 1 and 5 or (h + j // 10) % 4 + 1], g = 0.75 + 0.45 * ((j * 0.618 + rg * 0.37) % 1), s = 0, but = 0, i = -1 })
	end
end
for bx = 30, 1230, 75 do
	if math.max(jx - bx, bx - fin, 0) < R_MUR + 38 then
		for i, q in TELEPHONE and { { 40, 10 }, { 24, 1 } } or { { 40, 20 }, { 40, 11 }, { 40, 1 }, { 24, 4 } } do rangee(bx, q[1], q[2], TELEPHONE and 16 or 11, i) end
	end
end
table.sort(RANGEES, function(a, b) return math.abs(a.bx - jx) < math.abs(b.bx - jx) end)
local c0, calc, pauses, tranche, longue = os.clock(), 0, 0, 0, 0
local function souffler() -- tranches de 1,5 ms : rien ne se fige
	local d = os.clock() - c0
	if d > 0.0015 then
		calc += d
		tranche = math.max(tranche, d)
		pauses += 1
		longue = math.max(longue, task.wait())
		c0 = os.clock()
	end
end
local coins = { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }
for _, r in RANGEES do
	local N, o = r.N, V3(r.bx, r.haut, 0)
		for i = 0, N - 1 do
			local az = i * r.pas
			if math.abs(math.sin(az)) < 0.8 then continue end -- hors de son tronçon de rue
			local d = V3(math.cos(r.el) * math.cos(az), -math.sin(r.el), math.cos(r.el) * math.sin(az))
			local h = rayon(o, d * 240)
			essais += 1
			souffler()
			if not h then continue end
			local n, p = h.Normal, h.Position
			if n:Dot(d) > 0 then n = -n end
			if math.abs(n.Y) >= 0.75 or math.abs(p.X - r.bx) > 39 or math.abs(n:Dot(d)) < 0.2 then continue end
			local lat = V3(-math.sin(az), 0, math.cos(az))
			local ver = lat:Cross(d)
			local u, v = lat - d * (lat:Dot(n) / d:Dot(n)), ver - d * (ver:Dot(n) / d:Dot(n))
			local dem = 0.8 + 0.0125 * h.Distance
			u, v = u.Unit * math.min(u.Magnitude, 1.6) * dem, v.Unit * math.min(v.Magnitude, 1.6) * dem
			for _, essai in { 1, 0.7, 0.45 } do -- un coin qui déborde du mur ou change de face : la tache rétrécit
				local bon = true
				for _, e in coins do
					local w = p + (u * e[1] + v * e[2]) * essai - o
					local hq = rayon(o, w.Unit * (w.Magnitude + 6))
					essais += 1
					if not hq or math.abs(hq.Distance - w.Magnitude) > 0.9 or math.abs(hq.Normal:Dot(n)) < 0.8 then bon = false break end
				end
				if bon then
					local x = u.Unit
					local y = n:Cross(x)
					r.T[i] = { s = essai * (1 - lisse(33.5, 38.5, math.abs(p.X - r.bx))), p = p, n = n, cf = CFrame.fromMatrix(p + n * 0.35, x, y), l = u.Magnitude, w = math.abs(v:Dot(y)) }
					break
				end
			end
		end
		local function lie(a, b) return a and b and a.n:Dot(b.n) > 0.9 and math.abs((b.p - a.p):Dot(a.n)) < 1.2 end
		local seuls = {}
		for i, a in r.T do if not (lie(r.T[(i - 1) % N], a) and lie(a, r.T[(i + 1) % N])) then table.insert(seuls, a) end end
		for _, a in seuls do a.s = 0 end -- au bord d'un mur, taille zéro : une tache ne saute jamais d'une face à l'autre
		for sens = 1, -1, -2 do -- et la taille monte ou descend en 0,35 s au moins
			for k = 0, 2 * N - 1 do
				local i = (sens * k) % N
				local a, avant = r.T[i], r.T[(i - sens) % N]
				if a then a.s = math.min(a.s, (avant and avant.s or 0) + 0.34) end
			end
		end
end
local PALIERS = {}
for i = 0, 10 do PALIERS[i] = NumberSequence.new(1 - 0.08 * i) end
local function neuve(part)
	local b = { part = part, a = point(part, Vector3.zero), z = point(part, Vector3.zero) }
	b.k = ruban("EclatMur", b.a, b.z, 1, 1, "eclat", COUL[1], PALIERS[0], { FaceCamera = false, LightEmission = 1, Brightness = FORCE, Enabled = false })
	return b
end
for _ = 1, math.ceil((TELEPHONE and 50 or 150) * (MARCHE > 0 and 1.6 or 1.25)) do
	table.insert(LIBRES, neuve(bloc(F, "Support", V3(0.2, 0.2, 0.2), CFrame.new(0, -50, 0), RGB(0, 0, 0), nil, 1)))
	souffler()
end
calc += os.clock() - c0
print(("[EVT5] trajets des façades : %d rangées, %d rayons, %.0f ms de calcul en %d tranches ; plus longue tranche %.1f ms, plus longue image %.1f ms"):format(#RANGEES, essais, calc * 1000, pauses + 1, tranche * 1000, longue * 1000))

local MURS, VIFS, LARGE = {}, {}, 0
local abs, sqrt, floor = math.abs, math.sqrt, math.floor
local function trier()
	table.clear(VIFS)
	LARGE = jx
	for _, q in MIROIRS do if q.b or abs(q.r.bx - jx) < R_MUR + 60 then table.insert(VIFS, q) end end
end
local function juger(q, theta) -- quelques fois par seconde : ce miroir est-il à montrer
	local r = q.r
	local i = ((q.az + theta) % TAU) // r.pas
	local A, B = r.T[i], r.T[(i + 1) % r.N]
	q.but = 0
	if A and B and (A.s > 0 or B.s > 0) then
		local D = sqrt((A.p.X - jx) ^ 2 + (A.p.Z - jz) ^ 2)
		if D < (q.b and R_MUR or R_MUR - 6) then q.but = 1 end
		q.loin = D > 45
	end
	if q.but == 1 and not q.b then
		q.b = table.remove(LIBRES)
		if not q.b then return end -- réserve vide : on attend qu'une tache soit rendue
		prises += 1
		q.b.k.Color, q.t, q.vu, q.s, q.palier = q.c, 0, false, 0, 0
		table.insert(MURS, q)
	end
end
local LOT, CIBLES, pair = {}, {}, 0
local function avancer(theta, dt) -- une image du mouvement
	pair = 1 - pair
	local pas, tour, n = dt / 0.3, CFrame.Angles(0, -theta, 0), 0
	for i, p in TOURNE do
		n += 1
		LOT[n], CIBLES[n] = p, tour * REPOS[i] + V3(BX, 0, 0)
	end
	n = eclairer(theta, dt, LOT, CIBLES, n)
	for i = #MURS, 1, -1 do
		local q = MURS[i]
		local b = q.b
		if q.s ~= q.but then -- s'allume et s'éteint en 0,3 s, par dix paliers
			q.s = q.but > q.s and math.min(q.but, q.s + pas) or math.max(q.but, q.s - pas)
			local p = floor(q.s * 10 + 0.5)
			if p ~= q.palier then b.k.Transparency, q.palier = PALIERS[p], p end
			if q.s == 0 then
				b.k.Enabled = false
				table.insert(LIBRES, b)
				q.b = nil
				MURS[i] = MURS[#MURS]
				MURS[#MURS] = nil
				continue
			end
		end
		if q.loin and i % 2 == pair and dt < 0.02 then continue end -- au-delà de 45 studs : une image sur deux, soit un pas de moins d'un tiers de stud
		local r = q.r
		local k = ((q.az + theta) % TAU) / r.pas
		local j = k // 1
		local A, B, f = r.T[j], r.T[(j + 1) % r.N], k % 1
		local s = A and B and (A.s + (B.s - A.s) * f) * q.g or 0
		if s < 0.05 then
			if q.vu then b.k.Enabled, q.vu, q.t = false, false, 0 end
			continue
		end
		n += 1
		LOT[n], CIBLES[n] = b.part, A.cf:Lerp(B.cf, f)
		local l = (A.l + (B.l - A.l) * f) * s
		if abs(l - q.t) > 0.05 then
			local w = 2 * (A.w + (B.w - A.w) * f) * s
			b.a.Position, b.z.Position, b.k.Width0, b.k.Width1 = V3(-l, 0, 0), V3(l, 0, 0), w, w
			q.t = l
			if not q.vu then b.k.Enabled, q.vu = true, true end
		end
	end
	for i = #LOT, n + 1, -1 do LOT[i], CIBLES[i] = nil, nil end
	workspace:BulkMoveTo(LOT, CIBLES, Enum.BulkMoveMode.FireCFrameChanged)
end
trier()
c0 = os.clock()
for _, q in VIFS do
	juger(q, W * t)
	souffler()
end
avancer(W * t, 9) -- tout allumé d'un coup
local nm, al = 0, 0
for _, q in MURS do if q.vu then nm += 1 end end
for _, L in LAMPES do if L.f > 0 then al += 1 end end
if OUVERTE then
	for i, q in { { "Rare", V3(-55, 60, -22) }, { "Epic", V3(-80, 22, 18) }, { "Legendary", V3(-100, 0, -4) } } do
		local p = centre + V3(q[2].X, 0, q[2].Z)
		local sol = rayon(V3(p.X, 90, p.Z), V3(0, -120, 0))
		caisse({ "BOX_Z6_" .. q[1], "BOX_" .. q[1] }, CFrame.new(p.X, (sol and sol.Position.Y or 0) + q[2].Y, p.Z) * CFrame.Angles(i < 3 and 0.5 or 0, rad(90 + i * 25), 0), 2)
	end
end
joueur(V3(POINT.X, 0.2, POINT.Z))
print(("[EVT5] disco %s%s : 2 nappes, %d éclats vifs, %d rayons, 1 lampe sur le joueur et %d sur %d au sol, %d éclats sur les façades, instant %.1f"):format(CIEL, TELEPHONE and ", téléphone" or "", TELEPHONE and 60 or 100, nr, al, NL, nm, t))
if ACTION == "BOUGER" then -- 2 s immobile, 8 s de mouvement, puis la boucle s'arrête d'elle-même
	local St = game:GetService("Stats")
	local r0, f0, n0, d0 = 0, 0, 0, os.clock()
	while os.clock() - d0 < 2 do
		task.wait()
		r0, f0, n0 = r0 + St.RenderCPUFrameTime, f0 + St.FrameTime, n0 + 1
	end
	local t0, images, pire, av, r1, f1, suivant, dt, lentes = os.clock(), 0, 0, 0, 0, 0, 0, 1 / 60, 0
	prises = 0
	while os.clock() - t0 < 8 and F.Parent do
		local a0 = os.clock()
		local theta = W * (t + a0 - t0)
		jx = POINT.X + MARCHE * (a0 - t0)
		local limite = prises + 4
		if abs(jx - LARGE) > 20 then trier() end
		for _ = 1, math.min(#VIFS, math.ceil(#VIFS * dt / 0.4)) do
			suivant = suivant % #VIFS + 1
			juger(VIFS[suivant], theta)
			if prises >= limite then break end
		end
		avancer(theta, dt)
		local cout = os.clock() - a0
		if cout > 0.002 then lentes += 1 end
		images += 1
		pire, av = math.max(pire, cout), av + cout
		dt = math.min(task.wait(), 0.1)
		r1, f1 = r1 + St.RenderCPUFrameTime, f1 + St.FrameTime
	end
	print(("[EVT5] mouvement : %d images en 8 s, calcul %.2f ms en moyenne, %.2f ms au pire, %d images au-dessus de 2 ms, %d éclats de façade pris"):format(images, av / images * 1000, pire * 1000, lentes, prises))
	print(("[EVT5] rendu : RenderCPU %.2f ms immobile, %.2f en mouvement ; image %.2f ms immobile, %.2f en mouvement"):format(r0 / n0 * 1000, r1 / images * 1000, f0 / n0 * 1000, f1 / images * 1000))
end
print("[EVT5] posé. Regarder, puis ACTION = \"RETIRER\". Ne pas enregistrer.")
