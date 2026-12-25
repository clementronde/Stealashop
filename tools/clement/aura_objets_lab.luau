--[[
	aura_objets_lab.luau (VFX, 23/12) : aura du Grimoire et vrai feu du Graal, LAB, en Edit, sans Play, rien de publié.
	Maillages, cartes et planche de feu : content/textures/StealAShopFX/aura_objets_v3 (ce PC seulement).
	Tout va dans Workspace/_PROTO_AURA_OBJETS : Grimoire et Graal aux présentoirs 1 et 3 (même côté), voisins sans aura en face (2 et 4).
	ARG = { ACTION = "POSER" | "VUE" | "RETIRER", VARIANTE = "A" | "B" | "C", SANS = false, VUE = "...", INSTANT = 0.3, DRY_RUN = false }
	VUE : duo, grimoire_pres, grimoire_cote, grimoire_loin, graal_pres, graal_haut, graal_loin. v3 (23/12) : pierres runiques,
	grandes pages, feu violet des pages, œil à fente qui s'allume (voile) ; feu C par défaut.
	INSTANT fige l'orbite, le flottement, l'éclair de l'oeil et le vacillement à cet instant ; sans INSTANT, tout bouge.
]]

local ARG = (...) or {} :: any
local DRY_RUN = ARG.DRY_RUN ~= false
local ACTION = ARG.ACTION or "POSER"
local VARIANTE = ARG.VARIANTE or "C"
local SANS = ARG.SANS == true
local VUE = ARG.VUE or "duo"
local INSTANT: number? = ARG.INSTANT

local DOSSIER = "_PROTO_AURA_OBJETS"
local T = "rbxasset://textures/StealAShopFX/aura_objets_v3/"
local AS = game:GetService("AssetService")
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
assert(not RunService:IsRunning(), "En Edit seulement, pas en Play")
assert(game.GameId == 10779757060, "Seulement dans le LAB (univers 10779757060)")

local V3, V2, NR, RGB = Vector3.new, Vector2.new, NumberRange.new, Color3.fromRGB
local G = _G :: any
local function NS(...: number): NumberSequence
	local a, k = { ... }, {}
	for i = 1, #a, 2 do
		table.insert(k, NumberSequenceKeypoint.new(a[i], a[i + 1]))
	end
	return NumberSequence.new(k)
end
local function CSq(...: Color3): ColorSequence
	local a = { ... }
	if #a == 1 then
		return ColorSequence.new(a[1])
	end
	local k = {}
	for i, c in a do
		table.insert(k, ColorSequenceKeypoint.new((i - 1) / (#a - 1), c))
	end
	return ColorSequence.new(k)
end

local function stop()
	if G.AuraObjets then
		G.AuraObjets:Disconnect()
		G.AuraObjets = nil
	end
end

---------------------------------------------------------------- retrait
if ACTION == "RETIRER" then
	local F = Workspace:FindFirstChild(DOSSIER)
	print("[aura] à retirer :", F and #F:GetDescendants() or 0)
	if F and not DRY_RUN then
		stop()
		local cam = Workspace.CurrentCamera
		local kind, cf, fov, focus = F:GetAttribute("CamType"), F:GetAttribute("CamCF"), F:GetAttribute("CamFov"), F:GetAttribute("CamFocus")
		F:Destroy()
		G.AuraObjetsUpdate = nil
		if kind then
			cam.CFrame, cam.FieldOfView, cam.Focus = cf :: CFrame, fov :: number, focus :: CFrame
			task.delay(1, function()
				cam.CameraType = (Enum.CameraType :: any)[kind]
			end)
		end
		print("[aura] retiré, caméra rendue")
	end
	return
end

---------------------------------------------------------------- vues
local function camera(F: Instance, cf: CFrame, fov: number)
	local cam = Workspace.CurrentCamera
	if F:GetAttribute("CamType") == nil then
		F:SetAttribute("CamType", cam.CameraType.Name)
		F:SetAttribute("CamCF", cam.CFrame)
		F:SetAttribute("CamFov", cam.FieldOfView)
		F:SetAttribute("CamFocus", cam.Focus)
	end
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = cf
	cam.Focus = cf * CFrame.new(0, 0, -(F:GetAttribute("Dist") or 12))
	cam.FieldOfView = fov
end

local function vue(nom: string)
	local F = assert(Workspace:FindFirstChild(DOSSIER), "rien de posé : ACTION = \"POSER\" d'abord")
	local g, c = F:GetAttribute("Grimoire") :: CFrame, F:GetAttribute("Graal") :: CFrame
	local function voir(base: CFrame, devant: number, cote: number, haut: number, viseY: number, fov: number)
		local cible = base.Position + V3(0, viseY, 0)
		local f, r = base.LookVector, base.RightVector
		local oeil = cible + f * devant + r * cote + V3(0, haut, 0)
		F:SetAttribute("Dist", (oeil - cible).Magnitude)
		camera(F, CFrame.lookAt(oeil, cible), fov)
	end
	local milieu = g:Lerp(c, 0.5)
	if nom == "grimoire_pres" then voir(g, 12, 4, 2.5, 3, 45)
	elseif nom == "grimoire_cote" then voir(g, 8, -10, 3, 3, 45)
	elseif nom == "grimoire_loin" then voir(g, 26, 7, 8, 2.5, 50)
	elseif nom == "graal_pres" then voir(c, 11, -3, 2.5, 4, 45)
	elseif nom == "graal_haut" then voir(c, 8, 0, 8, 3.8, 45)
	elseif nom == "graal_loin" then voir(c, 26, -7, 8, 2.5, 50)
	else voir(milieu, 21, 0, 4.5, 3.4, 45) end
	print("[aura] vue", nom)
end

local function figer(t: number?)
	stop()
	local update = G.AuraObjetsUpdate
	assert(update, "rien de posé")
	if t then
		update(t)
	else
		local t0 = os.clock()
		G.AuraObjets = RunService.Heartbeat:Connect(function()
			if Workspace:FindFirstChild(DOSSIER) then
				update(os.clock() - t0)
			else
				stop()
			end
		end)
	end
end

if ACTION == "VUE" then
	if not DRY_RUN then
		if INSTANT then
			figer(INSTANT)
		end
		vue(VUE)
	end
	return
end

---------------------------------------------------------------- pose
local plot, slots
for _, p in CS:GetTagged("PlayerPlot") do
	if p:IsDescendantOf(Workspace) then
		local s = {}
		for i = 1, 4 do
			local a = p:FindFirstChild(string.format("DisplaySlot_%02d", i), true)
			if a and a:IsA("Attachment") then
				table.insert(s, a)
			end
		end
		if #s == 4 and (not plot or p.Name < plot.Name) then
			plot, slots = p, s
		end
	end
end
assert(plot and slots, "aucune parcelle PlayerPlot avec DisplaySlot_01 à 04 dans Workspace")
if DRY_RUN then
	print("[aura] essai à blanc : parcelle", plot:GetFullName(), "variante", VARIANTE, "dossier déjà là :", Workspace:FindFirstChild(DOSSIER) ~= nil)
	for i = 1, 4 do
		print("  présentoir", i, slots[i].WorldPosition, "regarde", slots[i].WorldCFrame.LookVector)
	end
	return
end

stop()
local vieux = Workspace:FindFirstChild(DOSSIER)
local camAttr = {}
if vieux then
	camAttr = vieux:GetAttributes()
	vieux:Destroy()
end
local F = Instance.new("Folder")
F.Name = DOSSIER
for k, v in camAttr do
	if string.sub(k, 1, 3) == "Cam" then
		F:SetAttribute(k, v)
	end
end
F.Parent = Workspace

local function invisible(nom: string, taille: Vector3, cf: CFrame): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Transparency = nom, taille, cf, 1
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = F
	return p
end

local function maille(nom: string, k: number): MeshPart
	local mp = AS:CreateMeshPartAsync(Content.fromUri(T .. nom .. ".mesh"), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise })
	mp.Name = nom
	mp.Size = mp.Size * k
	mp.Anchored, mp.CanCollide, mp.CanQuery, mp.CanTouch = true, false, false, false
	return mp
end

local function cartes(mp: MeshPart, nom: string, liste: { string }): SurfaceAppearance
	local sa = Instance.new("SurfaceAppearance")
	local champs = { color = "ColorMapContent", metallic = "MetalnessMapContent", roughness = "RoughnessMapContent", normal = "NormalMapContent", emission = "EmissiveMaskContent" }
	for _, c in liste do
		local ok, err = pcall(function()
			(sa :: any)[champs[c]] = Content.fromObject(AS:CreateEditableImageAsync(Content.fromUri(T .. nom .. "_" .. c .. ".png")))
			if c == "emission" then
				sa.EmissiveStrength = 1.5
			end
		end)
		if not ok then
			warn("[aura] carte non posée :", nom, c, err)
		end
	end
	sa.Parent = mp
	return sa
end

local function emetteur(parent: BasePart, nom: string, props: { [string]: any }): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Name = nom
	for k, v in props do
		(e :: any)[k] = v
	end
	e.Enabled = not SANS
	e.Parent = parent
	return e
end

-- halo de rareté tel que le jeu le pose aujourd'hui (Shared/RarityHalo.AddDisplayed) ; avec l'aura, les HaloSparkles
-- génériques sont éteints (proposition pour Cantin), la lumière et les rayons restent
local function halo(boite: CFrame, taille: Vector3, couleur: Color3, b: number, r: number, rate: number, s: number, rayons: number, etincelles: boolean)
	local part = invisible("RarityHalo", taille + V3(0.6, 0.6, 0.6), boite)
	local l = Instance.new("PointLight")
	l.Name, l.Color, l.Brightness, l.Range, l.Shadows, l.Parent = "HaloLight", couleur, b, r, false, part
	emetteur(part, "HaloSparkles", {
		Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = CSq(couleur), LightEmission = 0.3, LightInfluence = 0, Rate = rate,
		Lifetime = NR(0.9, 1.5), Speed = NR(0.3, 0.8), Acceleration = V3(0, 0.6, 0), Size = NS(0, s, 1, 0), Transparency = NS(0, 0.2, 1, 1),
		Rotation = NR(0, 360), RotSpeed = NR(-90, 90), Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
	}).Enabled = etincelles
	if rayons > 0 then
		local radius = math.max(taille.X, taille.Y) / 2 + 1.2
		local centre = Instance.new("Attachment")
		centre.Name, centre.Position, centre.Parent = "RaysCenter", V3(0, 0, taille.Z / 2 + 0.3), part
		for i = 1, rayons do
			local a = (i - 1) * 2 * math.pi / rayons
			local bout = Instance.new("Attachment")
			bout.Position, bout.Parent = centre.Position + V3(math.cos(a) * radius, math.sin(a) * radius, 0), part
			local beam = Instance.new("Beam")
			beam.Attachment0, beam.Attachment1, beam.Color = centre, bout, CSq(couleur)
			beam.Width0, beam.Width1, beam.Transparency = 0.05, radius * 0.4, NS(0, 0.6, 1, 1)
			beam.LightEmission, beam.LightInfluence, beam.FaceCamera, beam.Segments, beam.Parent = 0.3, 0, true, 1, bout
		end
	end
	return part
end

local function etiquette(nom: string, rarete: string, couleur: Color3, haut: Vector3)
	local assets = RS:FindFirstChild("Assets")
	local ui = assets and assets:FindFirstChild("UI")
	local tpl = ui and ui:FindFirstChild("BB_Item")
	if not tpl or not tpl:IsA("BillboardGui") then
		return
	end
	local ancre = invisible("Etiquette", V3(0.1, 0.1, 0.1), CFrame.new(haut))
	local gui = tpl:Clone()
	for enfant, texte in { ItemName = nom, Rarity = string.upper(rarete), Income = "", Weight = "", Mutation = "" } do
		local t = gui:FindFirstChild(enfant, true)
		if t and t:IsA("TextLabel") then
			t.Visible, t.Text = texte ~= "", texte
			if enfant == "Rarity" then
				t.TextColor3 = couleur
			end
		end
	end
	gui.StudsOffset, gui.StudsOffsetWorldSpace, gui.Adornee, gui.Enabled, gui.Parent = V3(0, 0, 0), V3(0, 0, 0), ancre, true, ancre
end

local VIOLET, OR = Color3.fromHex("#A855F7"), Color3.fromHex("#FFC21A")
local bouge: { (number) -> () } = {}
local bilan = {}

local function flottement(slot: number, t: number): number
	return 0.3 * math.sin(t * 2 * math.pi / 2.6 + (slot - 1) * 0.7)
end

---------------------------------------------------------------- voisins sans aura (contexte)
for slot, info in { [2] = { "Z5_AlienEnBocal", "Alien Specimen" }, [4] = { "Z4_TRex", "T-Rex" } } do
	local source
	for _, racine in { RS:FindFirstChild("Assets"), SS:FindFirstChild("Assets") } do
		if racine and not source then
			for _, d in racine:GetDescendants() do
				if d:IsA("Model") and d.Name == "ITM_" .. info[1] then
					source = d
					break
				end
			end
		end
	end
	if source then
		local m = source:Clone()
		for _, d in m:GetDescendants() do
			if d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("ProximityPrompt") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
			end
		end
		for _, d in { m, table.unpack(m:GetDescendants()) } do
			for _, tag in CS:GetTags(d) do
				CS:RemoveTag(d, tag)
			end
		end
		m.Parent = F
		local pivot = slots[slot].WorldCFrame
		m:PivotTo(pivot)
		local boite, taille = m:GetBoundingBox()
		m:ScaleTo(m:GetScale() * math.max(1, 5 / math.max(taille.X, taille.Y, taille.Z)))
		m:PivotTo(pivot)
		boite, taille = m:GetBoundingBox()
		m:PivotTo(m:GetPivot() + V3(0, pivot.Position.Y + 0.6 - (boite.Position.Y - taille.Y / 2), 0))
		boite, taille = m:GetBoundingBox()
		halo(boite, taille, VIOLET, 0.5, 5, 4, 0.3, 0, true)
		etiquette(info[2], "Epic", VIOLET, boite.Position + V3(0, taille.Y / 2 + 0.8, 0))
	else
		warn("[aura] voisin introuvable :", info[1])
	end
end

---------------------------------------------------------------- GRIMOIRE : pierres runiques et pages en orbite, feu violet, oeil
do
	local k = 5 / 4.4 -- minimum Épique : 5 studs
	local taille = V3(4.204, 4.4, 2.008) * k
	local w, h, d = taille.X, taille.Y, taille.Z
	local base = slots[1].WorldCFrame + V3(0, 0.6, 0) -- bas de l'objet, face vers -Z local
	F:SetAttribute("Grimoire", base)
	local livre = maille("Grimoire", k)
	local sa = cartes(livre, "Grimoire", { "color", "metallic", "roughness", "normal", "emission" })
	livre.Parent = F
	local hal = halo(base * CFrame.new(0, h / 2, 0), taille, VIOLET, 0.5, 5, 4, 0.3, 0, SANS)
	etiquette("Spellbook", "Epic", VIOLET, base.Position + V3(0, h + 2.1, 0))

	local function piece(nom: string, echelle: number, matiere: Enum.Material, couleur: Color3): MeshPart
		local mp = maille(nom, echelle)
		mp.Material, mp.Color, mp.Transparency = matiere, couleur, if SANS then 1 else 0
		mp.Parent = F
		return mp
	end
	-- 3 pierres runiques (éclat sombre + signe en Neon devant et derrière) et 2 grandes pages
	local elements = {}
	for i, nom in { "rune1", "page1", "rune2", "page2" } do
		if string.sub(nom, 1, 4) == "page" then
			elements[i] = { page = true, mp = piece(nom, 1.35, Enum.Material.SmoothPlastic, RGB(255, 255, 255)) }
		else
			local signe = {}
			for _, z in { -0.135, 0.135 } do
				local s = piece(nom, 1.15, Enum.Material.Neon, RGB(70, 20, 255))
				s.CastShadow = false
				table.insert(signe, { mp = s, z = z })
			end
			elements[i] = { page = false, mp = piece("pierre" .. string.sub(nom, 5), 0.9, Enum.Material.SmoothPlastic, RGB(255, 255, 255)), signe = signe }
		end
	end

	local function boiteEmission(nom: string, t2: Vector3, y: number): (Part, number)
		return invisible(nom, t2, base * CFrame.new(0, y, 0)), y
	end
	local haut = boiteEmission("MagiePages", V3(w * 0.55, 0.1, d * 0.4), h * 0.95)
	local VOLUTE = {
		Texture = T .. "feu_blanc_4x4.png", FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
		FlipbookFramerate = NR(18, 26), FlipbookStartRandom = true, LightInfluence = 0, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, EmissionDirection = Enum.NormalId.Top,
		LockedToPart = true,
	}
	local function volute(nom: string, p: { [string]: any }): ParticleEmitter
		local props: any = table.clone(VOLUTE)
		for key, v in p do
			props[key] = v
		end
		return emetteur(haut, nom, props)
	end
	local e1 = volute("Volutes", {
		-- v4 (23/12, 16 h 30) : violet plus lisible de loin : flammes 45 % plus hautes, plateau opaque plus long
		Color = CSq(RGB(180, 130, 255), RGB(110, 55, 245), RGB(60, 16, 175)), LightEmission = 0.25, Brightness = 2, Rate = 8,
		Lifetime = NR(0.7, 0.95), Speed = NR(0.5, 0.85), SpreadAngle = V2(10, 10), Size = NS(0, 1.35, 0.3, 1.9, 1, 0.7),
		Squash = NS(0, 0, 1, 0.3), Transparency = NS(0, 0.35, 0.12, 0.05, 0.7, 0.25, 1, 1), Rotation = NR(-12, 12), ZOffset = 0.2,
	})
	-- v4 : jumeau sombre derrière (LightEmission 0), pour que le violet tienne sur le ciel clair et de loin
	local e0 = volute("VolutesSombres", {
		Color = CSq(RGB(70, 25, 150), RGB(40, 10, 105)), LightEmission = 0, Brightness = 1, Rate = 4,
		Lifetime = NR(0.7, 0.95), Speed = NR(0.45, 0.75), SpreadAngle = V2(8, 8), Size = NS(0, 1.7, 0.3, 2.3, 1, 0.9),
		Squash = NS(0, 0, 1, 0.3), Transparency = NS(0, 0.6, 0.15, 0.3, 0.65, 0.5, 1, 1), Rotation = NR(-12, 12), ZOffset = 0.1,
	})
	local BRAISE = {
		Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = CSq(RGB(195, 160, 255), RGB(120, 60, 255), RGB(70, 20, 200)),
		LightEmission = 0.3, LightInfluence = 0, Brightness = 2.5, Lifetime = NR(1.1, 1.7), Speed = NR(0.9, 1.7), SpreadAngle = V2(22, 22),
		Drag = 0.6, Acceleration = V3(0, 0.5, 0), Size = NS(0, 0.34, 0.6, 0.24, 1, 0), Transparency = NS(0, 0, 0.75, 0.05, 1, 1),
		Rotation = NR(0, 360), RotSpeed = NR(-90, 90), Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, Rate = 7,
	}
	local braises = emetteur(haut, "Braises", BRAISE)

	-- l'oeil : un voile à fente sur l'iris (violet-blanc), éteint hors de l'éclair, et une gerbe d'étincelles
	local voile = maille("voile_oeil", k)
	voile.Material, voile.Color, voile.CastShadow, voile.Transparency = Enum.Material.Neon, RGB(255, 255, 255), false, 1
	voile.Parent = F
	local decalVoile = V3(-0.19, 0.42, -0.7175) * k + V3(0, h / 2, -0.03)
	local yeux = invisible("GerbeOeil", V3(1.4 * k, 0.7 * k, 0.05), base * CFrame.new(decalVoile))
	local gerbe = emetteur(yeux, "Gerbe", BRAISE)
	gerbe.Color, gerbe.Rate, gerbe.Lifetime, gerbe.Speed = CSq(RGB(255, 235, 255), RGB(190, 90, 255), RGB(100, 25, 210)), 45, NR(0.35, 0.6), NR(2.5, 4)
	gerbe.SpreadAngle, gerbe.Drag, gerbe.Size, gerbe.EmissionDirection = V2(65, 65), 3, NS(0, 0.3, 1, 0), Enum.NormalId.Front
	local oeil = invisible("LumiereOeil", V3(0.2, 0.2, 0.2), base * CFrame.new(0, h * 0.55, -d / 2 - 0.9))
	local lum = Instance.new("PointLight")
	lum.Name, lum.Range, lum.Shadows, lum.Parent = "Aura", 8, false, oeil

	table.insert(bouge, function(t: number)
		local b = base + V3(0, flottement(1, t), 0)
		livre.CFrame = b * CFrame.new(0, h / 2, 0)
		hal.CFrame = livre.CFrame
		haut.CFrame = b * CFrame.new(0, h * 0.95, 0)
		voile.CFrame = b * CFrame.new(decalVoile)
		yeux.CFrame = voile.CFrame
		oeil.CFrame = b * CFrame.new(0, h * 0.55, -d / 2 - 0.9)
		-- orbite inclinée : passe BAS devant (l'oeil reste libre), HAUT derrière ; un tour en 12 s
		for i, el in elements do
			local a = t * 2 * math.pi / 12 + (i - 1) * 2 * math.pi / #elements
			local bob = 0.2 * math.sin(t * 2.2 + i * 1.9)
			local p = V3(math.sin(a) * (w / 2 + 1.0), h * (0.48 - 0.50 * math.cos(a)) + bob, -math.cos(a) * (d / 2 + 1.25))
			-- toujours de face (jamais vues par la tranche) : elles pivotent seulement un peu en tournant
			local lacet = CFrame.Angles(0, -0.6 * math.sin(a) + math.rad(12 * math.sin(t * 0.9 + i * 2)), 0)
			local penche = if el.page
				then CFrame.Angles(math.rad(-16 + 10 * math.sin(t * 1.7 + i)), 0, math.rad(22 * math.sin(t * 1.3 + i)))
				else CFrame.Angles(0, 0, math.rad(12 * math.sin(t * 1.1 + i)))
			local cf = b * CFrame.new(p) * lacet * penche
			el.mp.CFrame = cf
			for _, s in el.signe or {} do
				s.mp.CFrame = cf * CFrame.new(0, 0, s.z)
			end
		end
		-- l'oeil s'allume toutes les 4,5 s : monte en 0,12 s, tient 0,33 s, retombe en 0,65 s
		local q = t % 4.5
		local f = if SANS then 0 elseif q < 0.12 then q / 0.12 elseif q < 0.45 then 1 elseif q < 1.1 then 1 - (q - 0.45) / 0.65 else 0
		sa.EmissiveStrength = 1.5 + 1.0 * f
		voile.Transparency = if f > 0.35 then 0 else 1 -- tout ou rien : jamais deux fentes
		gerbe.Enabled = f > 0.6
		lum.Color = RGB(135, 60, 255):Lerp(RGB(190, 110, 255), f)
		lum.Brightness = if SANS then 0 else 1.6 + 2.2 * f -- v4 : 1,2 -> 1,6
	end)
	table.insert(bilan, ("Grimoire : 2 pierres, 2 pages, 1 voile (environ 1 250 triangles), %.0f particules vivantes, 1 lumière")
		:format(e1.Rate * 0.83 + e0.Rate * 0.83 + braises.Rate * 1.4))
end

---------------------------------------------------------------- GRAAL : vrai feu dans la coupe
do
	local k = 5 / 4.83 -- minimum Légendaire : 5 studs
	local taille = V3(3.692, 4.83, 2.689) * k
	local h = taille.Y
	local feuY = 3.918 * k -- attache « Feu » (hauteur du bord de la coupe)
	local base = slots[3].WorldCFrame + V3(0, 0.6, 0)
	F:SetAttribute("Graal", base)
	local coupe = maille("Graal", k)
	cartes(coupe, "Graal", { "color", "metallic", "roughness", "normal", "emission" })
	coupe.Parent = F
	local hal = halo(base * CFrame.new(0, h / 2, 0), taille, OR, 0.8, 7.5, 7, 0.35, 8, SANS)
	etiquette("Holy Grail", "Legendary", OR, base.Position + V3(0, h + 2.4, 0))

	local foyer = invisible("Feu", V3(0.7, 0.05, 0.7), base * CFrame.new(0, feuY + 0.25, 0))
	local PLANCHE = {
		Texture = T .. "feu_4x4.png", FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
		FlipbookFramerate = NR(22, 30), FlipbookStartRandom = true,
	}
	local COMMUN = {
		LightInfluence = 0, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp, LockedToPart = true,
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, EmissionDirection = Enum.NormalId.Top,
	}
	local function couche(nom: string, a: { [string]: any }, b: { [string]: any }?): ParticleEmitter
		local props = table.clone(COMMUN)
		for key, v in a do
			(props :: any)[key] = v
		end
		for key, v in b or {} do
			(props :: any)[key] = v
		end
		return emetteur(foyer, nom, props)
	end
	local liste = {}
	if VARIANTE == "A" then -- textures de feu livrées avec Roblox
		table.insert(liste, couche("Flammes", {
			Texture = "rbxasset://textures/particles/fire_main.dds", Color = CSq(RGB(255, 225, 110), RGB(255, 120, 15), RGB(180, 30, 0)),
			LightEmission = 0.6, Brightness = 2, Rate = 24, Lifetime = NR(0.45, 0.7), Speed = NR(1.4, 2.2), SpreadAngle = V2(6, 6),
			Size = NS(0, 1.15, 0.35, 1.05, 1, 0.2), Transparency = NS(0, 0.3, 0.15, 0.05, 0.7, 0.3, 1, 1), Rotation = NR(-25, 25), RotSpeed = NR(-40, 40),
		}))
	else
		table.insert(liste, couche("Flammes", PLANCHE, {
			Color = CSq(RGB(255, 235, 185), RGB(255, 185, 110), RGB(225, 105, 70)), LightEmission = 0.3, Brightness = 1.4, Rate = 9,
			Lifetime = NR(0.55, 0.8), Speed = NR(0.8, 1.5), SpreadAngle = V2(7, 7), Size = NS(0, 1.3, 0.3, 1.65, 1, 0.75),
			Squash = NS(0, 0, 1, 0.3), Transparency = NS(0, 0.35, 0.12, 0.05, 0.65, 0.25, 1, 1), Rotation = NR(-7, 7), ZOffset = 0.1,
		}))
		table.insert(liste, couche("Coeur", PLANCHE, {
			Color = CSq(RGB(255, 228, 150), RGB(255, 170, 60)), LightEmission = 0.45, Brightness = 1.6, Rate = 6,
			Lifetime = NR(0.3, 0.45), Speed = NR(0.4, 0.8), Size = NS(0, 0.75, 1, 0.5), Transparency = NS(0, 0.3, 0.2, 0.15, 1, 1),
			Rotation = NR(-10, 10), ZOffset = 0.35,
		}))
		if VARIANTE == "C" then -- jumeau sombre derrière : tient la couleur de jour
			table.insert(liste, couche("Sombre", PLANCHE, {
				Color = CSq(RGB(200, 70, 30), RGB(150, 40, 12)), LightEmission = 0, Brightness = 1, Rate = 5,
				Lifetime = NR(0.4, 0.6), Speed = NR(0.7, 1.1), Size = NS(0, 1.5, 0.35, 1.8, 1, 0.8), Squash = NS(0, 0, 1, 0.35),
				Transparency = NS(0, 0.6, 0.2, 0.4, 0.7, 0.65, 1, 1), ZOffset = -0.15,
			}))
		end
	end
	table.insert(liste, couche("Braises", {
		Texture = "rbxasset://textures/particles/SquareParticle.png", Color = CSq(RGB(255, 235, 140), RGB(255, 130, 20), RGB(200, 40, 0)),
		LightEmission = 0.6, Brightness = 3, Rate = 4, Lifetime = NR(0.8, 1.4), Speed = NR(2.2, 3.4), SpreadAngle = V2(20, 20), Drag = 1.4,
		Acceleration = V3(0, 1.2, 0), Size = NS(0, 0.13, 0.7, 0.08, 1, 0), Squash = NS(0, 1.2, 1, 0.2), Transparency = NS(0, 0, 0.8, 0.1, 1, 1),
		Orientation = Enum.ParticleOrientation.VelocityParallel, LockedToPart = false,
	}))
	local source = invisible("LumiereFeu", V3(0.2, 0.2, 0.2), base * CFrame.new(0, feuY + 0.9, -0.4))
	local lum = Instance.new("PointLight")
	lum.Name, lum.Color, lum.Range, lum.Shadows, lum.Parent = "Aura", RGB(255, 145, 45), 10, false, source

	table.insert(bouge, function(t: number)
		local b = base + V3(0, flottement(3, t), 0)
		coupe.CFrame = b * CFrame.new(0, h / 2, 0)
		hal.CFrame = coupe.CFrame
		foyer.CFrame = b * CFrame.new(0, feuY + 0.25, 0)
		-- la lumière vacille et se déplace : les reflets courent sur l'or
		local n1, n2, n3 = math.noise(t * 7, 0.3), math.noise(t * 17, 4.1), math.noise(t * 4, 9.7)
		source.CFrame = b * CFrame.new(n3 * 0.7, feuY + 0.9 + n1 * 0.25, -0.4 + n2 * 0.4)
		lum.Brightness = if SANS then 0 else 1.5 + n1 * 0.9 + n2 * 0.6
	end)
	local vivantes = 0
	for _, e in liste do
		vivantes += e.Rate * (e.Lifetime.Min + e.Lifetime.Max) / 2
	end
	table.insert(bilan, ("Graal variante %s : %d émetteurs (%.0f particules vivantes), 1 lumière"):format(VARIANTE, #liste, vivantes))
end

local function tout(t: number)
	for _, f in bouge do
		f(t)
	end
end
G.AuraObjetsUpdate = tout
tout(INSTANT or 0)
figer(INSTANT)
vue(VUE)
for _, ligne in bilan do
	print("[aura]", ligne)
end
print("[aura] posé : variante", VARIANTE, if SANS then "SANS aura (jeu d'aujourd'hui)" else "avec aura", "; attendre 3 s avant la capture")
