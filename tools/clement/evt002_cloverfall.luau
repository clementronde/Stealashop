-- EVT-002 : décors d'admin abuse à thème (chef VFX et son, 12/12). Construit FX_Event_<Thème> : CLOVERFALL (pilote, ×Luck),
-- et, si on les demande dans BUILD, MONEY RAIN (×Cash), METEOR SHOWER, DISCO ALIBI.
--
-- PRINCIPE (corrections de Clément du 12/12) : rien ne tombe autour du joueur. Une PLUIE D'ICÔNES tombe sur toute la map,
-- comme une pluie de zone, avec nos icônes (trèfle, billets) ou, pour Meteor Shower et Disco, des signes de mutation pris
-- sur les vrais effets FX_Mutation_*. Pour ne pas tuer le téléphone, le modèle ne contient qu'UNE cellule de pluie
-- (RainCell : une pièce de CellSize × CellSize studs, invisible, avec ses ParticleEmitter). Le code client en clone une par case d'une
-- grille posée sur le monde (la grille est fixe, elle ne suit pas le joueur) et ne garde allumées que les MaxCells cases
-- à ciel ouvert les plus proches de la caméra. Une case sous un toit (rayon vers le bas) n'a jamais de pluie : rien ne tombe
-- dans les magasins ni devant l'intérieur des salles. Dans ce fichier, EVT002_PLUIE est l'implémentation de RÉFÉRENCE de ce
-- code (pour voir le rendu en Edit et pour que Cantin la porte) ; ce n'est PAS un script du jeu.
--
-- Aucun script dans le modèle. Tout est en attributs sur le modèle (lumière, fondu, musique, pluie, budget) :
-- le code les lit, il ne contient aucune valeur de décor.
--
-- À COLLER dans la barre de commande, par l'exécutant Studio, dans le LAB d'abord puis le DEV (jamais le DEV sans demande).
--   DRY_RUN = true  : construit en mémoire, imprime le rapport et le budget, ne pose RIEN.
--   DRY_RUN = false : DEST = "LAB" pose Workspace/_PROTO_EVT_Pluie/FX_Event_<Thème> (+ l'aperçu si APERCU_DECOR) ;
--                     DEST = "DEV" pose ReplicatedStorage/Assets/FX/FX_Event_<Thème> (remplace seulement celui-là).
-- Après la pose (LAB), en Edit :
--   _G.EVT002_DECOR()               pose l'aperçu (rue, magasin à toit, perso, barres de rareté) et place la caméra
--   _G.EVT002_PLUIE("Cloverfall")   pluie de référence autour de la caméra d'Edit ; _G.EVT002_PLUIE_STOP() l'arrête
--   _G.EVT002_LUMIERE("Cloverfall", true)  fondu de 2 s vers le ciel et la lumière du thème ; (…, false) remet l'ORIGINAL
--   _G.EVT002_LUMIERE("Cloverfall", true, 0.5)  même chose « de nuit » (moitié de force)
--   Ne pas sauvegarder la place entre le « true » et le « false » : Lighting est à Clément, on le remet tel quel.
-- Un Studio en arrière-plan fige les particules (capture vide) : mettre la fenêtre au premier plan.
-- Aucun Highlight. Aucun téléchargement, aucune publication : les icônes sont celles déjà dans Assets/Icons.

local DRY_RUN = true
local DEST = "LAB" -- "LAB" | "DEV"
local BUILD = { "Cloverfall" } -- "Cloverfall", "MoneyRain", "MeteorShower", "DiscoAlibi"
local APERCU_DECOR = true

local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local function hex(h: string): Color3 return Color3.fromHex(h) end
local function say(...) print("[EVT002]", ...) end

-- Réglages communs de la pluie (attributs du modèle ; V0 du chef VFX, à régler à l'image).
local COMMON = {
	CellSize = 60, -- studs : côté d'une case de la grille
	TopY = 62, -- hauteur du plan d'émission au-dessus du sol (sol = Y 0 sur toute la map, mesuré le 12/12)
	ActiveRadius = 150, -- studs : une case à moins de ça de la caméra peut pleuvoir
	OffRadius = 190, -- studs : au-delà, la case est éteinte (hystérésis, hors de vue)
	MaxCells = 16, -- cases allumées au plus (ordinateur)
	MaxCellsMobile = 9, -- cases allumées au plus (téléphone)
	RateScaleMobile = 0.8, -- le Rate des couches gardées sur téléphone est multiplié par ça
	OpenAirMaxY = 3, -- une case est « à ciel ouvert » si le rayon vers le bas touche à moins de 3 studs du sol
	FadeTime = 2, -- s : fondu de la lumière à l'entrée et à la sortie
	NightFactor = 0.5, -- la nuit, la teinte passe à moitié
	LowEnd = "TintOnly", -- appareil faible (ShatterController.IsLowEnd) : lumière seule, aucune pluie
}

-- Textures d'icônes : on prend le premier Decal qui existe dans Assets/Icons (pas de publication, pas de téléchargement).
local ICON_NAMES = {
	Clover = { "ICON_EVT_Clover", "UI_Icon_DP_Luck3" }, -- ICON_EVT_Clover = découpe dédiée, à faire si Clément veut un seul trèfle
	Cash = { "ICON_EVT_Cash", "UI_Icon_DP_Cash_1" }, -- liasse de billets verts, contour #040435
}
local SQUARE = "rbxasset://textures/particles/SquareParticle.png"
local STAR_FALLBACK = "rbxassetid://116430793597850" -- étoile des FX_Mutation_Diamond / Rainbow

local function iconTexture(key: string): (string?, string?)
	local assets = RS:FindFirstChild("Assets")
	local icons = assets and assets:FindFirstChild("Icons")
	for _, name in ICON_NAMES[key] do
		local d = icons and icons:FindFirstChild(name)
		if d and d:IsA("Decal") and d.Texture ~= "" then return d.Texture, name end
	end
	return nil, nil
end

-- Signe de mutation : texture et couleurs du premier émetteur du vrai FX_Mutation_<Id> (donc toujours d'accord avec le jeu).
local function mutationSign(effectId: string): (string, ColorSequence?)
	local assets = RS:FindFirstChild("Assets")
	local fx = assets and assets:FindFirstChild("FX")
	local m = fx and fx:FindFirstChild("Mutations")
	local f = m and m:FindFirstChild("FX_Mutation_" .. effectId)
	local em = f and f:FindFirstChild("Emitters")
	if em then
		for _, e in em:GetChildren() do
			if e:IsA("ParticleEmitter") then return e.Texture, e.Color end
		end
	end
	return STAR_FALLBACK, nil
end

local function seq(points: { { number } }): NumberSequence
	local k = {}
	for _, p in points do table.insert(k, NumberSequenceKeypoint.new(p[1], p[2], p[3] or 0)) end
	return NumberSequence.new(k)
end
local function cseq(points: { { any } }): ColorSequence
	local k = {}
	for _, p in points do table.insert(k, ColorSequenceKeypoint.new(p[1], p[2])) end
	return ColorSequence.new(k)
end

-- Couche de pluie : un ParticleEmitter qui tombe du plan de la case. Tout est lisible de jour : icônes opaques (LightEmission 0).
-- spec : Name, Texture, Rate, Life{a,b}, Speed{a,b}, Size{v,envelope}, Mobile (bool), + options.
local FADE_ALPHA = { { 0, 1 }, { 0.06, 0 }, { 0.88, 0 }, { 1, 1 } } -- entrée douce, sortie douce : une pluie reste allumée
local function rainEmitter(cell: BasePart, spec: any): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Name = spec.Name
	e.Texture = spec.Texture
	e.Shape = Enum.ParticleEmitterShape.Box
	e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	e.EmissionDirection = Enum.NormalId.Bottom
	e.Orientation = spec.Orientation or Enum.ParticleOrientation.FacingCamera
	e.Rate = spec.Rate
	e.Lifetime = NumberRange.new(spec.Life[1], spec.Life[2])
	e.Speed = NumberRange.new(spec.Speed[1], spec.Speed[2])
	e.SpreadAngle = Vector2.new(spec.Spread or 5, spec.Spread or 5)
	e.Size = seq({ { 0, spec.Size[1], spec.Size[2] }, { 1, spec.Size[1], spec.Size[2] } })
	e.Transparency = seq(spec.Alpha or FADE_ALPHA)
	e.Color = spec.Color or ColorSequence.new(Color3.new(1, 1, 1))
	e.Rotation = NumberRange.new(spec.Rotation or -20, -(spec.Rotation or -20))
	e.RotSpeed = NumberRange.new(-(spec.Spin or 45), spec.Spin or 45)
	if spec.Squash then e.Squash = spec.Squash end
	e.LightEmission = spec.LightEmission or 0 -- opaque : une particule additive disparaît sur notre ciel clair
	e.LightInfluence = spec.LightInfluence or 0.25 -- un peu sensible à la nuit, jamais noire
	e.Brightness = 1
	e.Drag = 0
	e.ZOffset = spec.ZOffset or 0
	e.LockedToPart = false
	e.Enabled = true
	e:SetAttribute("Mobile", spec.Mobile == true) -- couche gardée sur téléphone ?
	e:SetAttribute("Vivantes", spec.Rate * (spec.Life[1] + spec.Life[2]) / 2) -- particules vivantes par case (Rate × Lifetime)
	return e
end

-- Les 4 thèmes. Atm* = valeurs à FORCE PLEINE (Strength les mélange avec l'Atmosphere actuel : 0,5 = un peu vert, pas trop).
-- Cc* = écarts sur le ColorCorrection actuel (la teinte est multipliée). Valeurs V0 de départ : l'exécutant les règle à
-- l'image sur notre Lighting, de jour puis de nuit, rareté des objets lisible.
local function themes()
	local clover = iconTexture("Clover")
	local cash = iconTexture("Cash")
	local diaTex, diaCol = mutationSign("Diamond")
	local neonTex, neonCol = mutationSign("Neon")
	local rainTex, rainCol = mutationSign("Rainbow")
	local glitchPx = cseq({ { 0, hex("FF2E88") }, { 0.5, hex("2EF2FF") }, { 1, hex("FF2E88") } })
	local ember = cseq({ { 0, hex("FFE3B0") }, { 0.25, hex("FFA24D") }, { 1, hex("7A3A22") } })
	local pastel = cseq({ { 0, hex("FFC6E2") }, { 0.33, hex("BFF5DA") }, { 0.66, hex("C2DCFF") }, { 1, hex("FFC6E2") } })
	local flutter = seq({ { 0, -0.6 }, { 0.2, 0.6 }, { 0.4, -0.6 }, { 0.6, 0.6 }, { 0.8, -0.6 }, { 1, 0.6 } })
	return {
		Cloverfall = {
			Display = "CLOVERFALL", Boost = "Luck ×2", Strength = 0.5,
			Atm = { Color = hex("BFF2B0"), Decay = hex("55C268"), Density = 0.30, Haze = 2.0, Glare = 0, Offset = 0.35 },
			Cc = { Tint = hex("E6FFE0"), Saturation = 0, Contrast = 0, Brightness = 0 },
			ColorShiftTop = hex("153D1A"),
			Music = { Name = "MUS_Event_Cloverfall", Volume = 0.15 },
			Tilt = 0,
			IconName = clover and "Clover" or "(introuvable)",
			Layers = {
				{ Name = "Clover_Main", Texture = clover or SQUARE, Rate = 0.45, Life = { 5.6, 6.2 }, Speed = { 8.5, 11.5 }, Size = { 5, 1.2 }, Mobile = true },
				{ Name = "Clover_Small", Texture = clover or SQUARE, Rate = 0.35, Life = { 7.8, 8.4 }, Speed = { 6.5, 7.5 }, Size = { 2.6, 0.6 }, Mobile = false },
			},
		},
		MoneyRain = {
			Display = "MONEY RAIN", Boost = "Cash ×2", Strength = 0.5,
			Atm = { Color = hex("EBE6C8"), Decay = hex("C9B98A"), Density = 0.30, Haze = 1.8, Glare = 0, Offset = 0.35 },
			Cc = { Tint = hex("FFF4DC"), Saturation = -0.02, Contrast = 0, Brightness = 0 },
			ColorShiftTop = hex("3A2E10"),
			Music = { Name = "MUS_Event_MoneyRain", Volume = 0.15 },
			Tilt = 0,
			IconName = cash and "Cash" or "(introuvable)",
			Layers = {
				{ Name = "Cash_Main", Texture = cash or SQUARE, Rate = 0.45, Life = { 5.6, 6.2 }, Speed = { 8.5, 11.5 }, Size = { 4.6, 1.0 }, Spin = 30, Mobile = true },
				{ Name = "Cash_Small", Texture = cash or SQUARE, Rate = 0.35, Life = { 7.8, 8.4 }, Speed = { 6.5, 7.5 }, Size = { 2.4, 0.5 }, Spin = 30, Mobile = false },
			},
		},
		MeteorShower = {
			Display = "METEOR SHOWER", Boost = "Luck ×1,5 et chance de mutations", Strength = 0.5,
			Atm = { Color = hex("F1CCAD"), Decay = hex("A692B0"), Density = 0.30, Haze = 1.8, Glare = 0, Offset = 0.35 },
			Cc = { Tint = hex("FFEBDD"), Saturation = 0, Contrast = 0.02, Brightness = 0 },
			ColorShiftTop = hex("3A1A0C"),
			Music = { Name = "MUS_Event_MeteorShower", Volume = 0.15 },
			Tilt = 25, -- degrés : la pluie tombe en diagonale
			IconName = "signes de mutation (Diamond, Neon, Rainbow)",
			Layers = {
				-- étoiles de mutation : lentes, lisibles, dans les couleurs du vrai effet de chaque mutation
				{ Name = "Meteor_Streak", Texture = SQUARE, Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = seq({ { 0, -4.5 }, { 1, -4.5 } }),
					Rate = 0.6, Life = { 1.1, 1.3 }, Speed = { 46, 56 }, Size = { 1.6, 0.3 }, Color = ember, LightEmission = 0.35, Spin = 0,
					Rotation = 0, Alpha = { { 0, 0 }, { 0.7, 0.1 }, { 1, 1 } }, Mobile = true }, -- un trait apparaît d'un coup, sans fondu d'entrée
				{ Name = "Mutation_Diamond", Texture = diaTex, Color = diaCol, Rate = 0.12, Life = { 8.5, 9.5 }, Speed = { 5, 6 }, Size = { 2.4, 0.6 }, LightEmission = 0.2, Mobile = true },
				{ Name = "Mutation_Neon", Texture = neonTex, Color = neonCol, Rate = 0.12, Life = { 8.5, 9.5 }, Speed = { 5, 6 }, Size = { 2.4, 0.6 }, LightEmission = 0.2, Mobile = false },
				{ Name = "Mutation_Rainbow", Texture = rainTex, Color = rainCol, Rate = 0.12, Life = { 8.5, 9.5 }, Speed = { 5, 6 }, Size = { 2.4, 0.6 }, LightEmission = 0.2, Mobile = true },
			},
		},
		DiscoAlibi = {
			Display = "DISCO ALIBI", Boost = "Speed ×1,5 + Cash ×1,5 et chance de mutations", Strength = 0.45,
			Atm = { Color = hex("C9CCF2"), Decay = hex("8E8AD8"), Density = 0.30, Haze = 1.6, Glare = 0, Offset = 0.35 },
			Cc = { Tint = hex("F4F2FF"), Saturation = 0.02, Contrast = 0, Brightness = 0 },
			ColorShiftTop = hex("1E1838"),
			Music = { Name = "MUS_Event_DiscoAlibi", Volume = 0.15 },
			Tilt = 0,
			Cycle = { Time = 4, Colors = { hex("FFC6E2"), hex("BFF5DA"), hex("C2DCFF") } }, -- le code passe d'une couleur à l'autre en 4 s
			IconName = "confettis + signes de mutation (Rainbow, Glitch)",
			Layers = {
				{ Name = "Confetti", Texture = SQUARE, Color = pastel, Squash = flutter, Rate = 0.4, Life = { 7, 8 }, Speed = { 7, 9 }, Size = { 0.7, 0.25 },
					Spin = 300, Rotation = 0, LightEmission = 0.25, LightInfluence = 0.5, Mobile = true },
				{ Name = "Mutation_Rainbow", Texture = rainTex, Color = rainCol, Rate = 0.15, Life = { 8.5, 9.5 }, Speed = { 5, 6 }, Size = { 2.4, 0.6 }, LightEmission = 0.2, Mobile = true },
				{ Name = "Mutation_GlitchPixels", Texture = SQUARE, Color = glitchPx, Rate = 0.25, Life = { 6, 7 }, Speed = { 8, 10 }, Size = { 0.35, 0.1 },
					LightEmission = 0.2, Spin = 0, Rotation = 0, Alpha = { { 0, 1 }, { 0.05, 0 }, { 0.3, 0.7 }, { 0.4, 0 }, { 0.7, 0.8 }, { 0.8, 0 }, { 0.9, 0 }, { 1, 1 } }, Mobile = false },
			},
		},
	}
end

local function setAtm(m: Instance, d: any)
	m:SetAttribute("AtmColor", d.Atm.Color)
	m:SetAttribute("AtmDecay", d.Atm.Decay)
	m:SetAttribute("AtmDensity", d.Atm.Density)
	m:SetAttribute("AtmHaze", d.Atm.Haze)
	m:SetAttribute("AtmGlare", d.Atm.Glare)
	m:SetAttribute("AtmOffset", d.Atm.Offset)
	m:SetAttribute("CcTint", d.Cc.Tint)
	m:SetAttribute("CcSaturationDelta", d.Cc.Saturation)
	m:SetAttribute("CcContrastDelta", d.Cc.Contrast)
	m:SetAttribute("CcBrightnessDelta", d.Cc.Brightness)
	m:SetAttribute("ColorShiftTop", d.ColorShiftTop)
end

local function buildTheme(id: string, d: any): (Model, { [string]: number })
	local m = Instance.new("Model")
	m.Name = "FX_Event_" .. id
	m:SetAttribute("ThemeId", id)
	m:SetAttribute("DisplayName", d.Display)
	m:SetAttribute("Boost", d.Boost)
	m:SetAttribute("Version", "V0 chef VFX 12/12 : valeurs de départ, à régler à l'image")
	m:SetAttribute("Strength", d.Strength) -- 0 à 1 : force du ciel et de la lumière ; le seul bouton à tourner
	m:SetAttribute("FadeTime", COMMON.FadeTime)
	m:SetAttribute("NightFactor", COMMON.NightFactor)
	m:SetAttribute("LowEnd", COMMON.LowEnd)
	setAtm(m, d)
	m:SetAttribute("MusicName", d.Music.Name) -- Sound de Assets/Music (boucle) ; absent = pas de musique
	m:SetAttribute("MusicVolume", d.Music.Volume)
	for k, v in COMMON do
		if k ~= "FadeTime" and k ~= "NightFactor" and k ~= "LowEnd" then m:SetAttribute("Rain" .. k, v) end
	end
	m:SetAttribute("RainTilt", d.Tilt) -- degrés, roulis de la case (pluie en diagonale)
	if d.Cycle then
		m:SetAttribute("CycleTime", d.Cycle.Time)
		for i, c in d.Cycle.Colors do m:SetAttribute("Color" .. i, c) end
	end

	local cell = Instance.new("Part")
	cell.Name = "RainCell"
	cell.Size = Vector3.new(COMMON.CellSize, 1, COMMON.CellSize)
	cell.CFrame = CFrame.new(0, COMMON.TopY, 0)
	cell.Anchored = true -- ancrée, invisible, sans collision (un effet ne doit jamais pousser un joueur)
	cell.Transparency = 1
	cell.CanCollide = false
	cell.CanTouch = false
	cell.CanQuery = false
	cell.CastShadow = false
	cell.Parent = m
	m.PrimaryPart = cell

	local stats = { Emitters = 0, Desktop = 0, Mobile = 0 }
	for _, spec in d.Layers do
		local e = rainEmitter(cell, spec)
		e.Parent = cell
		stats.Emitters += 1
		stats.Desktop += e:GetAttribute("Vivantes")
		if spec.Mobile then stats.Mobile += e:GetAttribute("Vivantes") * COMMON.RateScaleMobile end
	end
	-- budget lisible par Cantin : particules vivantes par case, et au plus sur tout l'écran
	m:SetAttribute("BudgetAlivePerCell", math.floor(stats.Desktop * 10) / 10)
	m:SetAttribute("BudgetAliveDesktopMax", math.ceil(stats.Desktop * COMMON.MaxCells))
	m:SetAttribute("BudgetAliveMobileMax", math.ceil(stats.Mobile * COMMON.MaxCellsMobile))
	return m, stats
end

-- 1. Construction et rapport ------------------------------------------------------------------------------------------------
local defs = themes()
local labFolder: Folder? = nil
local destParent: Instance? = nil
if not DRY_RUN then
	if DEST == "LAB" then
		labFolder = workspace:FindFirstChild("_PROTO_EVT_Pluie") :: Folder?
		if not labFolder then
			labFolder = Instance.new("Folder")
			labFolder.Name = "_PROTO_EVT_Pluie"
			labFolder:SetAttribute("Note", "Dossier de travail du chef VFX et son (EVT-002) : jamais lu par le jeu. Script tools/clement/evt002_cloverfall.luau")
			labFolder.Parent = workspace
		end
		destParent = labFolder
	elseif DEST == "DEV" then
		local assetsRoot = RS:FindFirstChild("Assets")
		local fx = assetsRoot and assetsRoot:FindFirstChild("FX")
		assert(fx, "ReplicatedStorage/Assets/FX introuvable : on n'est pas dans le DEV")
		destParent = fx
	else
		error("DEST doit valoir LAB ou DEV")
	end
end

for _, id in BUILD do
	local d = assert(defs[id], "thème inconnu : " .. tostring(id))
	local model, stats = buildTheme(id, d)
	say(string.format("%s : %d émetteurs dans 1 case (%dx%d studs), icône %s", model.Name, stats.Emitters, COMMON.CellSize, COMMON.CellSize, d.IconName))
	say(string.format("  budget : %.1f particules vivantes par case ; au plus %d sur ordinateur (%d cases), %d sur téléphone (%d cases, couches « Mobile », Rate ×%.1f), 0 sur appareil faible",
		stats.Desktop, math.ceil(stats.Desktop * COMMON.MaxCells), COMMON.MaxCells, math.ceil(stats.Mobile * COMMON.MaxCellsMobile), COMMON.MaxCellsMobile, COMMON.RateScaleMobile))
	if d.IconName == "(introuvable)" then warn("[EVT002] aucune icône trouvée dans Assets/Icons : le thème tombe en carrés (SquareParticle). Lancer dans le DEV.") end
	if DRY_RUN then
		model:Destroy()
	else
		local old = (destParent :: Instance):FindFirstChild(model.Name)
		if old then old:Destroy() end
		model.Parent = destParent
		say("posé :", model:GetFullName())
	end
end
if DRY_RUN then say("DRY_RUN : rien n'a été posé. Mettre DRY_RUN = false pour écrire dans " .. DEST) end

-- 2. Aperçu et implémentation de référence (Edit seulement, jamais dans le jeu) ----------------------------------------------
local function themeModel(id: string): Model?
	local lab = workspace:FindFirstChild("_PROTO_EVT_Pluie")
	local m = lab and lab:FindFirstChild("FX_Event_" .. id)
	if m then return m :: Model end
	local assetsRoot = RS:FindFirstChild("Assets")
	local fx = assetsRoot and assetsRoot:FindFirstChild("FX")
	local f = fx and fx:FindFirstChild("FX_Event_" .. id)
	return if f then f :: Model else nil
end

local GROUND_Y = 400 -- sol de l'aperçu ; 0 dans la vraie map
local DECOR_ORIGIN = Vector3.new(-2000, GROUND_Y, 3000)

_G.EVT002_DECOR = function()
	local root = workspace:FindFirstChild("_PROTO_EVT_Pluie")
	assert(root, "lancer le script avec DRY_RUN = false, DEST = \"LAB\" d'abord")
	local old = root:FindFirstChild("Apercu")
	if old then old:Destroy() end
	local f = Instance.new("Folder")
	f.Name = "Apercu"
	f.Parent = root
	local function part(name: string, size: Vector3, pos: Vector3, color: Color3, transp: number?)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = CFrame.new(DECOR_ORIGIN + pos)
		p.Anchored = true
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Transparency = transp or 0
		p.Parent = f
		return p
	end
	part("Rue", Vector3.new(700, 2, 130), Vector3.new(0, -1, 0), hex("6B6D72"))
	part("Sol_Hors_Rue", Vector3.new(700, 2, 300), Vector3.new(0, -1, 215), hex("A89F8A"))
	-- un magasin avec toit : les cases au-dessus ne doivent jamais pleuvoir
	part("Magasin", Vector3.new(120, 40, 70), Vector3.new(0, 20, 105), hex("D9C7A8"))
	part("Vitrine", Vector3.new(77, 24, 0.5), Vector3.new(0, 14, 69.7), hex("9FD3F2"), 0.6)
	part("Toit_Auvent", Vector3.new(120, 1, 12), Vector3.new(0, 28, 64), hex("8A5A44"))
	part("Perso_5studs", Vector3.new(2, 5, 1), Vector3.new(0, 2.5, 0), hex("E58A3A"))
	-- 6 barres de rareté (approximatives) : la teinte du ciel ne doit pas les confondre
	local rar = { "B0B0B0", "4CC94C", "3D8BFF", "A55BFF", "FFB020", "FF4D4D" }
	for i, c in rar do part("Rarete_" .. i, Vector3.new(5, 1.5, 0.4), Vector3.new(-40 + i * 8, 4, -20), hex(c)) end
	-- le plafond d'un grand toit seul, pour voir une case couverte
	part("Toit_Seul", Vector3.new(60, 1, 60), Vector3.new(-200, 30, 20), hex("7B7B80"))
	local cam = workspace.CurrentCamera
	if cam then cam.CFrame = CFrame.lookAt(DECOR_ORIGIN + Vector3.new(-50, 14, -45), DECOR_ORIGIN + Vector3.new(0, 14, 40)) end
	_G.EVT002_GROUND_Y = GROUND_Y
	say("aperçu posé autour de", DECOR_ORIGIN, ": caméra placée, sol à Y", GROUND_Y)
end

-- Pluie de référence. Cases fixes sur le monde (grille CellSize), allumées autour de la caméra, éteintes au-delà de OffRadius,
-- jamais sous un toit. opts : groundY (0 dans la map), mobile (true = MaxCellsMobile et couches Mobile seulement).
local rainState: any = nil
_G.EVT002_PLUIE_STOP = function()
	if rainState then
		rainState.conn:Disconnect()
		rainState.folder:Destroy()
		rainState = nil
	end
end
_G.EVT002_PLUIE = function(id: string, opts: any?)
	_G.EVT002_PLUIE_STOP()
	opts = opts or {}
	local model = assert(themeModel(id), "FX_Event_" .. id .. " introuvable : poser d'abord le modèle")
	local tmpl = assert(model.PrimaryPart, "RainCell absente")
	local S = model:GetAttribute("RainCellSize")
	local topY = model:GetAttribute("RainTopY")
	local activeR, offR = model:GetAttribute("RainActiveRadius"), model:GetAttribute("RainOffRadius")
	local mobile = opts.mobile == true
	local maxCells = if mobile then model:GetAttribute("RainMaxCellsMobile") else model:GetAttribute("RainMaxCells")
	local openMax = model:GetAttribute("RainOpenAirMaxY")
	local scale = model:GetAttribute("RainRateScaleMobile")
	local tilt = math.rad(model:GetAttribute("RainTilt") or 0)
	local groundY = opts.groundY or _G.EVT002_GROUND_Y or 0
	local folder = Instance.new("Folder")
	folder.Name = "_EVT002_Pluie"
	folder.Parent = workspace
	local cells, eligible = {}, {}

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { folder }
	local function isOpen(cx: number, cz: number): boolean
		local key = cx .. "," .. cz
		if eligible[key] ~= nil then return eligible[key] end
		local open = 0
		for _, o in { { 0, 0 }, { 0.25, 0.25 }, { -0.25, 0.25 }, { 0.25, -0.25 }, { -0.25, -0.25 } } do
			local origin = Vector3.new(cx + o[1] * S, groundY + topY + 30, cz + o[2] * S)
			local ignore = { folder }
			local hit
			for _ = 1, 4 do -- on traverse les murs invisibles (limites de la map)
				params.FilterDescendantsInstances = ignore
				hit = workspace:Raycast(origin, Vector3.new(0, -(topY + 60), 0), params)
				if hit and hit.Instance:IsA("BasePart") and not hit.Instance:IsA("Terrain") and hit.Instance.Transparency >= 1 then table.insert(ignore, hit.Instance) else break end
			end
			if hit and hit.Position.Y - groundY <= openMax then open += 1 end
		end
		eligible[key] = open >= 3 -- sous un toit : jamais de pluie (magasins, salles, auvents larges)
		return eligible[key]
	end

	local acc = 0
	local conn = RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.25 then return end
		acc = 0
		local cam = workspace.CurrentCamera
		if not cam then return end
		local p = cam.CFrame.Position
		local ix0, iz0 = math.floor(p.X / S), math.floor(p.Z / S)
		local reach = math.ceil(activeR / S)
		local want = {}
		for ix = ix0 - reach, ix0 + reach do
			for iz = iz0 - reach, iz0 + reach do
				local cx, cz = (ix + 0.5) * S, (iz + 0.5) * S
				local dist = math.sqrt((cx - p.X) ^ 2 + (cz - p.Z) ^ 2)
				if dist <= activeR then table.insert(want, { ix = ix, iz = iz, cx = cx, cz = cz, d = dist }) end
			end
		end
		table.sort(want, function(a, b) return a.d < b.d end)
		local keep, n = {}, 0
		for _, w in want do -- les cases déjà allumées d'abord, puis les plus proches à ciel ouvert, jusqu'à maxCells
			if n >= maxCells then break end
			local key = w.ix .. "," .. w.iz
			if cells[key] or isOpen(w.cx, w.cz) then
				keep[key] = true
				n += 1
				if not cells[key] then
					local c = tmpl:Clone()
					c.CFrame = CFrame.new(w.cx, groundY + topY, w.cz) * CFrame.Angles(0, 0, tilt)
					for _, e in c:GetChildren() do
						if e:IsA("ParticleEmitter") then
							if mobile and not e:GetAttribute("Mobile") then e:Destroy() elseif mobile then e.Rate *= scale end
						end
					end
					c.Parent = folder
					cells[key] = { part = c, cx = w.cx, cz = w.cz }
				end
			end
		end
		for key, c in cells do
			local dist = math.sqrt((c.cx - p.X) ^ 2 + (c.cz - p.Z) ^ 2)
			if not keep[key] and dist > offR then
				for _, e in c.part:GetChildren() do if e:IsA("ParticleEmitter") then e.Enabled = false end end
				game:GetService("Debris"):AddItem(c.part, 10) -- les dernières gouttes finissent de tomber
				cells[key] = nil
			end
		end
	end)
	rainState = { conn = conn, folder = folder }
	say("pluie de référence :", id, mobile and "(téléphone)" or "(ordinateur)", "autour de la caméra d'Edit ; arrêt : _G.EVT002_PLUIE_STOP()")
end

-- Ciel et lumière : fondu de FadeTime s vers le thème, retour exact à l'original. Jamais ClockTime, jamais Ambient (SkyController
-- les écrit : alerte, couchant, nuit). On touche Atmosphere, ColorCorrection et ColorShift_Top seulement.
local orig: any = nil
local fadeToken = 0
local function lerpN(a: number, b: number, t: number): number return a + (b - a) * t end
_G.EVT002_LUMIERE = function(id: string, on: boolean, factor: number?)
	local model = assert(themeModel(id), "FX_Event_" .. id .. " introuvable")
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	assert(atm and cc, "Lighting sans Atmosphere ou ColorCorrection")
	if not orig then
		orig = { Color = atm.Color, Decay = atm.Decay, Density = atm.Density, Haze = atm.Haze, Glare = atm.Glare, Offset = atm.Offset,
			Tint = cc.TintColor, Sat = cc.Saturation, Con = cc.Contrast, Bri = cc.Brightness, Shift = Lighting.ColorShift_Top }
	end
	local k = if on then math.clamp((model:GetAttribute("Strength") or 1) * (factor or 1), 0, 1) else 0
	local fade = model:GetAttribute("FadeTime") or 2
	fadeToken += 1
	local token = fadeToken
	local from = { atm.Color, atm.Decay, atm.Density, atm.Haze, atm.Glare, atm.Offset, cc.TintColor, cc.Saturation, cc.Contrast, cc.Brightness, Lighting.ColorShift_Top }
	local function target(t: number) -- t = 0 original, 1 plein thème
		return {
			orig.Color:Lerp(model:GetAttribute("AtmColor"), t), orig.Decay:Lerp(model:GetAttribute("AtmDecay"), t),
			lerpN(orig.Density, model:GetAttribute("AtmDensity"), t), lerpN(orig.Haze, model:GetAttribute("AtmHaze"), t),
			lerpN(orig.Glare, model:GetAttribute("AtmGlare"), t), lerpN(orig.Offset, model:GetAttribute("AtmOffset"), t),
			orig.Tint:Lerp(model:GetAttribute("CcTint"), t), orig.Sat + model:GetAttribute("CcSaturationDelta") * t,
			orig.Con + model:GetAttribute("CcContrastDelta") * t, orig.Bri + model:GetAttribute("CcBrightnessDelta") * t,
			orig.Shift:Lerp(model:GetAttribute("ColorShiftTop"), t),
		}
	end
	local to = target(k)
	task.spawn(function()
		local t0 = os.clock()
		while true do
			if token ~= fadeToken then return end
			local a = math.clamp((os.clock() - t0) / fade, 0, 1)
			a = a * a * (3 - 2 * a)
			atm.Color = from[1]:Lerp(to[1], a)
			atm.Decay = from[2]:Lerp(to[2], a)
			atm.Density = lerpN(from[3], to[3], a)
			atm.Haze = lerpN(from[4], to[4], a)
			atm.Glare = lerpN(from[5], to[5], a)
			atm.Offset = lerpN(from[6], to[6], a)
			cc.TintColor = from[7]:Lerp(to[7], a)
			cc.Saturation = lerpN(from[8], to[8], a)
			cc.Contrast = lerpN(from[9], to[9], a)
			cc.Brightness = lerpN(from[10], to[10], a)
			Lighting.ColorShift_Top = from[11]:Lerp(to[11], a)
			if a >= 1 then break end
			RunService.Heartbeat:Wait()
		end
		if not on then
			atm.Color, atm.Decay, atm.Density, atm.Haze, atm.Glare, atm.Offset = orig.Color, orig.Decay, orig.Density, orig.Haze, orig.Glare, orig.Offset
			cc.TintColor, cc.Saturation, cc.Contrast, cc.Brightness = orig.Tint, orig.Sat, orig.Con, orig.Bri
			Lighting.ColorShift_Top = orig.Shift
			orig = nil
			say("lumière remise à l'original")
		end
	end)
	say(on and ("lumière vers " .. id .. " (force " .. k .. ", fondu " .. fade .. " s)") or "retour à l'original")
end

say("prêt. Aperçu : _G.EVT002_DECOR(), _G.EVT002_PLUIE(\"Cloverfall\"), _G.EVT002_LUMIERE(\"Cloverfall\", true)")
