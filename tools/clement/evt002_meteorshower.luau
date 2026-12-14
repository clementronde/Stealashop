-- EVT-002 : METEOR SHOWER (Luck ×1,5 et chance de mutations), décor d'admin abuse à thème. Chef VFX et son, 12/12.
-- Des traits de météore en diagonale (carrés SquareParticle étirés dans le sens de la vitesse, braise orange, jamais un PNG plat
-- ni un tube), des étoiles de mutation (Diamond, Rainbow, Neon, prises sur les vrais FX_Mutation_*) et des lueurs violettes ;
-- ciel violet nuit léger. La chance de mutation elle-même (environ 1 sur 3) est du code de Cantin : ici seuls les signes.
-- V2 (12/12, après les captures du DEV v2261) : au débit réel (0,35 par case) on ne voyait presque aucun météore et les traits
-- étaient pâles sur le ciel. Maintenant : Rate 1,3 par case (environ 1,6 vivants par case), trait plus large (1,8), additif franc
-- (LightEmission 0,85, Brightness 3), cœur blanc-jaune puis orange vif, presque opaque jusqu'à la fin. Budget recalculé ci-dessous.
-- Sauvegarde : avant de remplacer un FX_Event_MeteorShower existant, il est copié dans ServerStorage/MapBackups/EVT002_<date> et
-- le nouveau modèle porte AvantVersion, AvantBudgetAlivePerCell, AvantBudgetAliveDesktopMax, AvantBudgetAliveMobileMax.
-- V3 (12/12, retour de Clément sur disco_meteor_icones.jpg, référence : l'admin abuse « Meteor » de Grow a Garden, ciel rouge) :
--   * map un peu rouge (orangé-rouge léger, même dosage que le vert validé de CLOVERFALL V2) : AtmColor #F5C2A8, AtmDecay #D2552D,
--     CcTint #FFE4D8, contraste +0,02, ColorShiftTop #45180C ; lueurs Glow_Ember braise au lieu de Glow_Violet ;
--   * une météorite de roche en feu tombe : émetteur Meteorite_Main (2,2), texture = Decal FX_Meteor_Single
--     (StealAShop-Art/VFX/Events/MeteorShower/FX_Meteor_Single.png, publiée par tools/clement/publier_meteor_pluie.ps1).
--     Tant que METEOR_DECAL_ID vaut 0 : on GARDE l'icône actuelle (texture de l'émetteur Meteorite_Main du FX_Event_MeteorShower
--     en place, sinon le Decal ICON_Z5_Meteorite d'Assets/Icons). La météorite garde son sens (roche en bas à gauche, flammes
--     vers le haut à droite) : Rotation ± 8°, pas de spin ;
--   * les traits de météore (Meteor_Streak) restent tels quels ; une seule couche d'étoiles de mutation (Diamond, Rainbow).
--   * volcan : optionnel, décrit dans EVT-002.md, pas construit ici.
-- Pas de Trail (invisible en Edit).
-- Construit sur le modèle de FX_Event_Cloverfall V2 (validé par Clément le 12/12, « bien dosé », DEV v2259) : mêmes noms
-- d'attributs, même RainCell (60 × 1 × 60, à 62 studs du sol), mêmes tailles (2,2 ± 0,4 et 1,4 ± 0,3), même débit (0,27 et 0,21),
-- même lueur (Rate 0,8). Règles de Clément : pluie d'icônes sur TOUTE la map (le code de Cantin clone la RainCell sur une grille),
-- petites et peu nombreuses, ciel légèrement teinté, aucune icône ajoutée dans l'UI. Aucun script dans le modèle, aucun Highlight.
--
-- V4 (13/12, « refaire les ambiances » sur le modèle de CLOVERFALL V2) : le CIEL devient vraiment rouge (la carte « un peu rouge » de Clément ;
-- référence : le Meteor de Grow a Garden, ciel rouge puis des météores qui tombent). La météorite FX_Meteor_Single 111075818650455, les traits,
-- les étoiles, le débit et le budget restent. Essais à l'image : _G.EVT002_MeteorShower_REGLER({ AtmOffset = 0.4 / 0.55 / 0.75 }).
-- Ajouts : garde Edit + DEV/LAB, relevé partagé de la lumière (_G.EVT002_LIGHT_ORIG), mode APERCU (pluie + ciel) retiré par
-- _G.EVT002_MeteorShower_OFF(), _REGLER sans rien écrire dans le modèle ; les attributs SetPiece* (volcan) de l'ancien modèle sont conservés.
--
-- À COLLER dans la barre de commande par l'exécutant Studio (LAB d'abord ; le DEV seulement sur demande).
--   DRY_RUN = true  : construit en mémoire, imprime le rapport et le budget, ne pose RIEN.
--   DRY_RUN = false : DEST = "LAB" pose Workspace/_PROTO_EVT_Pluie/FX_Event_MeteorShower ;
--                     DEST = "DEV" pose ReplicatedStorage/Assets/FX/FX_Event_MeteorShower (remplace seulement celui-là).
--                     APERCU = true pose en plus 3 × 3 RainCell sur la rue de la zone 1 (Workspace/_PROTO_EVT_Pluie/Apercu_MeteorShower).
-- Ensuite, en Edit, fenêtre Studio au premier plan (sinon les particules sont figées) :
--   _G.EVT002_MeteorShower_LUMIERE(true)        fondu de 2 s vers le ciel et la lumière du thème ; (false) remet l'ORIGINAL
--   _G.EVT002_MeteorShower_LUMIERE(true, 0.5)   idem « de nuit » (moitié de force)
--   _G.EVT002_MeteorShower_APERCU_STOP()        retire l'aperçu de pluie
-- Ne pas sauvegarder la place entre le « true » et le « false » : Lighting est à Clément, on le remet tel quel.

local DRY_RUN = true
local DEST = "LAB" -- "LAB" | "DEV"
local APERCU = true
local APERCU_CENTRE = Vector3.new(90, 0, 0) -- rue de la zone 1 : X 33 à 160, axe Z ≈ 0, sol Y 0 (à confirmer par l'exécutant)

local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

-- Garde (V4, 13/12) : Edit seulement ; DEV ou LAB seulement (jamais PROD, TEST ni un Play) ; DEST = "DEV" seulement dans la place DEV.
local DEV_PLACE_ID, LAB_GAME_ID = 131580149465482, 10779757060
local FORCER = false -- true seulement si l'exécutant a vérifié à la main qu'il est dans le DEV ou le LAB (place jamais sauvegardée : ids à 0)
local IN_DEV = game.PlaceId == DEV_PLACE_ID
local IN_LAB = game.GameId == LAB_GAME_ID
assert(not RunService:IsRunning(), "Edit seulement : arrêter le Play ou le serveur")
assert(IN_DEV or IN_LAB or FORCER, "DEV ou LAB seulement (PlaceId " .. tostring(game.PlaceId) .. ", GameId " .. tostring(game.GameId) .. ")")
assert(DEST ~= "DEV" or IN_DEV or FORCER, "DEST = DEV : seulement dans la place DEV")

local function hex(h: string): Color3 return Color3.fromHex(h) end
local function say(...) print("[EVT002 MeteorShower]", ...) end

-- Réglages communs de la pluie : IDENTIQUES à FX_Event_Cloverfall (le code de Cantin les lit sur le modèle).
local COMMON = {
	CellSize = 60, TopY = 62, ActiveRadius = 150, OffRadius = 190, MaxCells = 16, MaxCellsMobile = 9,
	RateScaleMobile = 0.8, OpenAirMaxY = 3, FadeTime = 2, NightFactor = 0.5, LowEnd = "TintOnly",
}

local THEME = {
	Id = "MeteorShower", Display = "METEOR SHOWER", Boost = "Luck ×1,5 + chance de mutations (environ 1 sur 3)", Strength = 1,
	-- V3 : map un peu rouge, orangé-rouge léger (valeurs à FORCE PLEINE ; Strength les mélange avec l'Atmosphere actuel).
	-- Avant (V2, violet nuit) : AtmColor B49AEA, AtmDecay 6A48B8, CcTint E4D8FF, ColorShiftTop 2A1A5A.
	-- V4 (13/12) : sur les captures le ciel restait bleu (le rouge est loin du bleu : un CcTint multiplié ne peut pas le rougir, seule
	-- la brume le peut). Color/Decay saturés comme le vert validé 96F58C, AtmOffset 0.55 pour que la brume colore le ciel à texture,
	-- CcTint plus chaud (min 0,75 comme D7FFCD), un peu plus sombre et contrasté (ciel d'orage, les traits orange ressortent).
	-- Avant (V3) : AtmColor F5C2A8, AtmDecay D2552D, AtmOffset 0.35, CcTint FFE4D8, ColorShiftTop 45180C, contraste +0.02.
	-- V5 (13/12 nuit, aperçus du DEV v2433 : ciel à peine teinté) : mesuré sur les captures, le ciel suit le CcTint (ciel × tint, à 5 près) ;
	-- l'Atmosphere ne le bouge pas. Le ciel du jeu est cyan-bleu : pour le rougir il faut d'abord écraser la saturation (delta -0,73 sur
	-- le +0,22 du jeu), puis un tint corail FF806E, un peu de contraste et de luminosité. Ciel moyen attendu #A3615A (teinte 6°, rouge
	-- corail), à comparer au ciel normal #73BBE0 : voir EVT-002.md « V4 des thèmes ». Ne PAS baisser Strength pour adoucir : à 0,6 le
	-- bleu revient et le ciel tourne au gris-violet.
	-- Avant (V4) : AtmColor FF8F6B, AtmDecay D2381E, AtmOffset 0.55, CcTint FFD2C0, saturation 0, contraste +0.03, luminosité -0.02, ColorShiftTop 4A1A0E.
	-- V6 (14/12, retour de Clément : « les teintes sont un peu trop fortes, Cloverfall est bien ; Météore rouge, mais moins impactant ») : même force que
	-- CLOVERFALL V2 (écart de couleur au ciel normal de l'ordre de 27, rue et façades qui gardent leurs couleurs). Plus de saturation écrasée :
	-- tint corail léger FFBCA8 seul. Limite mesurée : à cette force le ciel (bleu) ne devient pas rouge, il devient gris-bleu (#738A94) ; le rouge
	-- se lit sur la rue, les façades et les nuages (rosés), et par la brume (AtmColor/Decay corail) à l'horizon. Un ciel franchement rouge
	-- demanderait le double d'écart (c'était la V5, jugée trop forte).
	-- Avant (V5) : AtmColor FF9080, AtmDecay E8503C, CcTint FF806E, saturation -0,73, contraste +0,06, luminosité +0,05, ColorShiftTop D86048.
	Atm = { Color = hex("FF9A8C"), Decay = hex("E05A46"), Density = 0.36, Haze = 2, Glare = 0, Offset = 0.35 },
	Cc = { Tint = hex("FFBCA8"), Saturation = 0, Contrast = 0, Brightness = 0 },
	ColorShiftTop = hex("45180C"),
	Music = { Name = "MUS_Event_MeteorShower", Volume = 0.15 },
	Tilt = 25, -- degrés : la RainCell est roulée autour de Z par le code, toute la pluie tombe en diagonale
}

local SQUARE = "rbxasset://textures/particles/SquareParticle.png"
local SPARKLES = "rbxasset://textures/particles/sparkles_main.dds"

-- >>> THEME_ICONS
local STAR_FALLBACK = "rbxassetid://116430793597850" -- l'étoile des FX_Mutation_Diamond et Rainbow

-- Signe de mutation : texture et couleurs du premier émetteur à étoile du vrai FX_Mutation_<Id> (lu à la construction : la pluie
-- suit donc toujours le jeu). Si l'effet n'a pas d'émetteur (Neon), l'étoile standard avec la couleur de repli.
local function mutationSign(effectId: string, fallback: Color3): (string, ColorSequence)
	local assets = RS:FindFirstChild("Assets")
	local fx = assets and assets:FindFirstChild("FX")
	local mut = fx and fx:FindFirstChild("Mutations")
	local f = mut and mut:FindFirstChild("FX_Mutation_" .. effectId)
	local em = f and f:FindFirstChild("Emitters")
	if em then
		for _, e in em:GetChildren() do
			if e:IsA("ParticleEmitter") and e.Texture ~= "" and e.Texture ~= SQUARE then return e.Texture, e.Color end
		end
	end
	return STAR_FALLBACK, ColorSequence.new(fallback)
end

-- ID du Decal « FX_Meteor_Single » publié par publier_meteor_pluie.ps1 (la ligne OK donne le nombre). 0 = pas encore publié.
local METEOR_DECAL_ID = 111075818650455
local ICON_EMITTER = "Meteorite_Main" -- l'émetteur dont on garde la texture tant que l'ID vaut 0
local ICON_CURRENT = "ICON_Z5_Meteorite" -- repli : l'icône actuelle dans Assets/Icons

-- Rend (texture, étiquette). Avec un ID : l'ID d'image du Decal lu par InsertService:LoadAsset (Edit, une fois), sinon
-- rbxassetid://<id> tel quel. Avec 0 : l'icône ACTUELLE (texture de l'émetteur en place, sinon le Decal d'Assets/Icons).
local function iconTexture(): (string?, string)
	if METEOR_DECAL_ID > 0 then
		local ok, tex = pcall(function()
			local c = game:GetService("InsertService"):LoadAsset(METEOR_DECAL_ID)
			local d = c:FindFirstChildWhichIsA("Decal", true)
			local t = if d then d.Texture else ""
			c:Destroy()
			return t
		end)
		if ok and tex ~= "" then return tex, "FX_Meteor_Single (image " .. tex .. ")" end
		return "rbxassetid://" .. tostring(METEOR_DECAL_ID), "FX_Meteor_Single (Decal " .. METEOR_DECAL_ID .. ")"
	end
	local assets = RS:FindFirstChild("Assets")
	local fx = assets and assets:FindFirstChild("FX")
	local cur = fx and fx:FindFirstChild("FX_Event_" .. THEME.Id)
	local em = cur and cur:FindFirstChild(ICON_EMITTER, true)
	if em and em:IsA("ParticleEmitter") and em.Texture ~= "" then return em.Texture, "icône actuelle (" .. ICON_EMITTER .. " en place : " .. em.Texture .. ")" end
	local icons = assets and assets:FindFirstChild("Icons")
	local dec = icons and icons:FindFirstChild(ICON_CURRENT)
	if dec and dec:IsA("Decal") and dec.Texture ~= "" then return dec.Texture, "icône actuelle (" .. ICON_CURRENT .. " : " .. dec.Texture .. ")" end
	return nil, "(introuvable)"
end
-- <<< THEME_ICONS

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

-- Icône qui tombe : copie des réglages de Clover_Main / Clover_Small (V2). Opaque, LightEmission 0, entrée et sortie en fondu.
local FADE_ALPHA = { { 0, 1 }, { 0.06, 0 }, { 0.88, 0 }, { 1, 1 } }
local function iconEmitter(s: any): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Name = s.Name
	e.Texture = s.Texture
	e.Shape = Enum.ParticleEmitterShape.Box
	e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	e.EmissionDirection = Enum.NormalId.Bottom
	e.Orientation = s.Orientation or Enum.ParticleOrientation.FacingCamera
	e.Rate = s.Rate
	e.Lifetime = NumberRange.new(s.Life[1], s.Life[2])
	e.Speed = NumberRange.new(s.Speed[1], s.Speed[2])
	e.SpreadAngle = Vector2.new(s.Spread or 5, s.Spread or 5)
	e.Size = seq({ { 0, s.Size[1], s.Size[2] }, { 1, s.Size[1], s.Size[2] } })
	e.Transparency = seq(s.Alpha or FADE_ALPHA)
	e.Color = s.Color or ColorSequence.new(Color3.new(1, 1, 1))
	e.Rotation = NumberRange.new(-(s.Rotation or 20), s.Rotation or 20)
	e.RotSpeed = NumberRange.new(-(s.Spin or 45), s.Spin or 45)
	if s.Squash then e.Squash = s.Squash end
	e.LightEmission = s.LightEmission or 0
	e.LightInfluence = s.LightInfluence or 0.25
	e.Brightness = s.Brightness or 1
	e.Drag = 0
	e.ZOffset = s.ZOffset or 0
	e.LockedToPart = false
	e.Enabled = true
	e:SetAttribute("Mobile", s.Mobile == true)
	e:SetAttribute("Vivantes", math.floor(s.Rate * (s.Life[1] + s.Life[2]) / 2 * 100) / 100)
	return e
end

-- Lueurs de la couleur du thème : copie de Glow_Green (sparkles_main, Rate 0.8, LightEmission 1, Brightness 2).
local function glowEmitter(name: string, rate: number, color: ColorSequence): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Name = name
	e.Texture = SPARKLES
	e.Shape = Enum.ParticleEmitterShape.Box
	e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	e.EmissionDirection = Enum.NormalId.Bottom
	e.Orientation = Enum.ParticleOrientation.FacingCamera
	e.Rate = rate
	e.Lifetime = NumberRange.new(6, 9)
	e.Speed = NumberRange.new(4, 7)
	e.SpreadAngle = Vector2.new(25, 25)
	e.Size = seq({ { 0, 0, 0 }, { 0.2, 0.9, 0.3 }, { 1, 0, 0 } })
	e.Transparency = seq({ { 0, 1 }, { 0.2, 0.2 }, { 0.8, 0.3 }, { 1, 1 } })
	e.Color = color
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-40, 40)
	e.LightEmission = 1
	e.LightInfluence = 0
	e.Brightness = 2
	e.Drag = 0
	e.ZOffset = 0
	e.LockedToPart = false
	e.Enabled = true
	e:SetAttribute("Mobile", false) -- comme Glow_Green : la lueur n'est pas gardée sur téléphone
	e:SetAttribute("Vivantes", math.floor(rate * 7.5 * 100) / 100)
	return e
end

-- >>> THEME_LAYERS
local function makeLayers(): ({ Instance }, string)
	-- braise claire et vive : cœur blanc-jaune, puis orange franc ; plus de brun sombre (il disparaissait sur le ciel)
	local ember = cseq({ { 0, hex("FFFBE8") }, { 0.2, hex("FFE08A") }, { 0.6, hex("FF9A2E") }, { 1, hex("FF6A1A") } })
	-- V3 : lueurs de braise (jaune -> orange -> rouge) au lieu des lueurs violettes
	local braise = cseq({ { 0, hex("FFD27A") }, { 0.5, hex("FF7A2E") }, { 1, hex("E8361E") } })
	local dTex, dCol = mutationSign("Diamond", hex("7FDBFF"))
	local rTex, rCol = mutationSign("Rainbow", hex("FFFFFF"))
	local function star(name: string, tex: string, col: ColorSequence, mobile: boolean)
		return iconEmitter({ Name = name, Texture = tex, Color = col, Rate = 0.09, Life = { 7.8, 8.4 }, Speed = { 6.5, 7.5 }, Size = { 1.8, 0.3 },
			Spin = 60, LightEmission = 0.4, LightInfluence = 0, ZOffset = 0.5, Mobile = mobile })
	end
	local rockTex, rockLabel = iconTexture()
	local layers = {}
	if rockTex then
		-- la météorite garde son sens (pas de spin) ; LightInfluence 0 : ses flammes restent vives sous le ciel rouge.
		-- Même vitesse et même débit que Clover_Main (V2 validée) ; un peu plus rapide serait plus « chute », à juger à l'image.
		table.insert(layers, iconEmitter({ Name = "Meteorite_Main", Texture = rockTex, Rate = 0.27, Life = { 5.6, 6.2 }, Speed = { 8.5, 11.5 }, Size = { 2.2, 0.4 },
			Rotation = 8, Spin = 0, LightEmission = 0.15, LightInfluence = 0, ZOffset = 0.5, Mobile = true }))
	end
	-- trait de météore (inchangé depuis la V2) : apparaît d'un coup (pas de fondu d'entrée), très rapide, fin
	table.insert(layers, iconEmitter({ Name = "Meteor_Streak", Texture = SQUARE, Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = seq({ { 0, -4.5 }, { 1, -4.5 } }),
		Rate = 1.3, Life = { 1.1, 1.3 }, Speed = { 46, 56 }, Spread = 2, Size = { 1.8, 0.3 }, Color = ember, LightEmission = 0.85, LightInfluence = 0, Brightness = 3, ZOffset = 1,
		Spin = 0, Rotation = 0, Alpha = { { 0, 0 }, { 0.8, 0.05 }, { 1, 1 } }, Mobile = true }))
	-- signes de mutation : Diamond (gardé sur téléphone) et Rainbow ; Neon retiré pour laisser la place à la météorite
	table.insert(layers, star("Star_Diamond", dTex, dCol, true))
	table.insert(layers, star("Star_Rainbow", rTex, rCol, false))
	table.insert(layers, glowEmitter("Glow_Ember", 0.6, braise)) -- 0,6 (V2 : 0,8) pour laisser le budget à la météorite
	return layers, "météorite : " .. rockLabel .. " + traits de météore + signes de mutation (Diamond, Rainbow)"
end
-- <<< THEME_LAYERS

local function buildTheme(): (Model, { [string]: any })
	local m = Instance.new("Model")
	m.Name = "FX_Event_" .. THEME.Id
	m:SetAttribute("ThemeId", THEME.Id)
	m:SetAttribute("DisplayName", THEME.Display)
	m:SetAttribute("Boost", THEME.Boost)
	m:SetAttribute("Version", "V6 14/12 : ciel et rue rouge léger, même force que CLOVERFALL (CcTint FFBCA8, saturation 0, contraste 0, luminosité 0, AtmColor FF9A8C, AtmDecay E05A46, AtmOffset 0.35, ColorShiftTop 45180C) ; météorite en feu Meteorite_Main 2,2 (Decal FX_Meteor_Single " .. (if METEOR_DECAL_ID > 0 then tostring(METEOR_DECAL_ID) else "pas encore publié : icône actuelle gardée") .. "), traits de météore V2 (Rate 1,3, diagonale 25°), étoiles Diamond et Rainbow 1,8, lueurs Glow_Ember, Strength 1")
	m:SetAttribute("Strength", THEME.Strength)
	m:SetAttribute("FadeTime", COMMON.FadeTime)
	m:SetAttribute("NightFactor", COMMON.NightFactor)
	m:SetAttribute("LowEnd", COMMON.LowEnd)
	m:SetAttribute("AtmColor", THEME.Atm.Color)
	m:SetAttribute("AtmDecay", THEME.Atm.Decay)
	m:SetAttribute("AtmDensity", THEME.Atm.Density)
	m:SetAttribute("AtmHaze", THEME.Atm.Haze)
	m:SetAttribute("AtmGlare", THEME.Atm.Glare)
	m:SetAttribute("AtmOffset", THEME.Atm.Offset)
	m:SetAttribute("CcTint", THEME.Cc.Tint)
	m:SetAttribute("CcSaturationDelta", THEME.Cc.Saturation)
	m:SetAttribute("CcContrastDelta", THEME.Cc.Contrast)
	m:SetAttribute("CcBrightnessDelta", THEME.Cc.Brightness)
	m:SetAttribute("ColorShiftTop", THEME.ColorShiftTop)
	m:SetAttribute("MusicName", THEME.Music.Name)
	m:SetAttribute("MusicVolume", THEME.Music.Volume)
	for k, v in COMMON do
		if k ~= "FadeTime" and k ~= "NightFactor" and k ~= "LowEnd" then m:SetAttribute("Rain" .. k, v) end
	end
	m:SetAttribute("RainTilt", THEME.Tilt)
	if THEME.Cycle then -- teinte qui change lentement (Disco) : le code passe de Color1 à Color2 à Color3 puis revient à Color1
		m:SetAttribute("CycleTime", THEME.Cycle.Time) -- secondes pour UN TOUR COMPLET des 3 teintes
		for i, c in THEME.Cycle.Colors do m:SetAttribute("Color" .. i, c) end
	end

	local cell = Instance.new("Part")
	cell.Name = "RainCell"
	cell.Size = Vector3.new(COMMON.CellSize, 1, COMMON.CellSize)
	cell.CFrame = CFrame.new(0, COMMON.TopY, 0)
	cell.Anchored = true
	cell.Transparency = 1
	cell.CanCollide = false
	cell.CanTouch = false
	cell.CanQuery = false
	cell.CastShadow = false
	cell.Parent = m
	m.PrimaryPart = cell

	local list, iconLabel = makeLayers()
	local stats = { Emitters = 0, Desktop = 0, Mobile = 0, Icon = iconLabel }
	for _, e in list do
		e.Parent = cell
		stats.Emitters += 1
		stats.Desktop += e:GetAttribute("Vivantes")
		if e:GetAttribute("Mobile") then stats.Mobile += e:GetAttribute("Vivantes") * COMMON.RateScaleMobile end
	end
	-- V4 : icône du thème pour la pastille « en bas à droite » (ThemeIcon de UI_AdminAbuseBanner) : lue sur le modèle, pas dans une table du code.
	local mainIcon = cell:FindFirstChild("Meteorite_Main")
	if mainIcon and mainIcon:IsA("ParticleEmitter") and mainIcon.Texture ~= SQUARE then
		m:SetAttribute("ThemeIcon", mainIcon.Texture) -- image de la couche principale (rbxassetid://…)
		m:SetAttribute("ThemeIconDecalId", METEOR_DECAL_ID) -- Decal du groupe, 0 = pas encore publié
	end
	m:SetAttribute("BudgetAlivePerCell", math.floor(stats.Desktop * 10) / 10)
	m:SetAttribute("BudgetAliveDesktopMax", math.ceil(stats.Desktop * COMMON.MaxCells))
	m:SetAttribute("BudgetAliveMobileMax", math.ceil(stats.Mobile * COMMON.MaxCellsMobile))
	return m, stats
end

-- 1. Construction et rapport ----------------------------------------------------------------------------------------------
local labFolder: Folder? = nil
local destParent: Instance? = nil
if not DRY_RUN then
	labFolder = workspace:FindFirstChild("_PROTO_EVT_Pluie") :: Folder?
	if not labFolder then
		labFolder = Instance.new("Folder")
		labFolder.Name = "_PROTO_EVT_Pluie"
		labFolder:SetAttribute("Note", "Dossier de travail du chef VFX et son (EVT-002) : jamais lu par le jeu.")
		labFolder.Parent = workspace
	end
	if DEST == "LAB" then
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

local model, stats = buildTheme()
say(string.format("%s : %d émetteurs dans 1 case (%dx%d studs), icône %s", model.Name, stats.Emitters, COMMON.CellSize, COMMON.CellSize, stats.Icon))
say(string.format("budget : %.1f particules vivantes par case ; au plus %d sur ordinateur (%d cases), %d sur téléphone (%d cases, couches Mobile, Rate ×%.1f), 0 sur appareil faible",
	stats.Desktop, math.ceil(stats.Desktop * COMMON.MaxCells), COMMON.MaxCells, math.ceil(stats.Mobile * COMMON.MaxCellsMobile), COMMON.MaxCellsMobile, COMMON.RateScaleMobile))
if string.find(stats.Icon, "(introuvable)", 1, true) then warn("[EVT002] météorite introuvable (ni METEOR_DECAL_ID, ni Meteorite_Main en place, ni " .. ICON_CURRENT .. ") : pas de couche météorite. Lancer dans le DEV ou coller l'ID.") end
if METEOR_DECAL_ID <= 0 then warn("[EVT002] METEOR_DECAL_ID vaut 0 : FX_Meteor_Single pas encore publié (publier_meteor_pluie.ps1) ; l'icône actuelle est gardée.") end

local posed: Model? = nil
if DRY_RUN then
	model:Destroy()
	say("DRY_RUN : rien n'a été posé. Mettre DRY_RUN = false pour écrire dans " .. DEST)
else
	local old = (destParent :: Instance):FindFirstChild(model.Name)
	if old then
		-- sauvegarde d'abord (copie dans ServerStorage/MapBackups/EVT002_<date>), puis les attributs « Avant » sur le nouveau modèle
		local SS = game:GetService("ServerStorage")
		local mb = SS:FindFirstChild("MapBackups") or Instance.new("Folder")
		mb.Name = "MapBackups"
		mb.Parent = SS
		local bkName = "EVT002_" .. os.date("%Y-%m-%d")
		local bk = mb:FindFirstChild(bkName) or Instance.new("Folder")
		bk.Name = bkName
		bk.Parent = mb
		local copy = old:Clone()
		copy.Name = model.Name .. "_Avant_" .. os.date("%H%M%S")
		copy.Parent = bk
		model:SetAttribute("AvantVersion", old:GetAttribute("Version"))
		model:SetAttribute("AvantBudgetAlivePerCell", old:GetAttribute("BudgetAlivePerCell"))
		model:SetAttribute("AvantBudgetAliveDesktopMax", old:GetAttribute("BudgetAliveDesktopMax"))
		model:SetAttribute("AvantBudgetAliveMobileMax", old:GetAttribute("BudgetAliveMobileMax"))
		say("ancien modèle sauvegardé :", copy:GetFullName())
		old:Destroy()
	end
	model.Parent = destParent
	posed = model
	say("posé :", model:GetFullName())
end

-- 2. Aperçu sur la rue de la zone 1 (Edit seulement, hors du jeu) ----------------------------------------------------------
local function themeModel(): Model?
	if posed then return posed end
	local lab = workspace:FindFirstChild("_PROTO_EVT_Pluie")
	local m = lab and lab:FindFirstChild("FX_Event_" .. THEME.Id)
	if m then return m :: Model end
	local assetsRoot = RS:FindFirstChild("Assets")
	local fx = assetsRoot and assetsRoot:FindFirstChild("FX")
	local f = fx and fx:FindFirstChild("FX_Event_" .. THEME.Id)
	return if f then f :: Model else nil
end

local apercuName = "Apercu_" .. THEME.Id
_G["EVT002_" .. THEME.Id .. "_APERCU_STOP"] = function()
	local lab = workspace:FindFirstChild("_PROTO_EVT_Pluie")
	local a = lab and lab:FindFirstChild(apercuName)
	if a then a:Destroy() end
end

if APERCU and not DRY_RUN then
	_G["EVT002_" .. THEME.Id .. "_APERCU_STOP"]()
	local src = assert(themeModel(), "modèle introuvable").PrimaryPart :: BasePart
	local f = Instance.new("Folder")
	f.Name = apercuName
	f.Parent = labFolder
	local tilt = math.rad(THEME.Tilt)
	for ix = -1, 1 do
		for iz = -1, 1 do
			local c = src:Clone()
			c.Name = string.format("Cell_%d_%d", ix, iz)
			c.CFrame = CFrame.new(APERCU_CENTRE.X + ix * COMMON.CellSize, APERCU_CENTRE.Y + COMMON.TopY, APERCU_CENTRE.Z + iz * COMMON.CellSize) * CFrame.Angles(0, 0, tilt)
			c.Parent = f
		end
	end
	say("aperçu : 9 RainCell sur la rue de la zone 1 autour de", APERCU_CENTRE, "(retrait : _G.EVT002_" .. THEME.Id .. "_APERCU_STOP())")
end

-- 3. Ciel et lumière : fondu de FadeTime s, retour exact à l'original. Jamais ClockTime ni Ambient (SkyController les écrit).
local orig: any = nil
local fadeToken = 0
-- Réglage à l'image (_REGLER) : des valeurs d'essai qui passent devant les attributs du modèle, SANS les écrire dans l'asset.
local overrides: { [string]: any } = {}
local function attr(mdl: Instance, name: string): any
	local o = overrides[name]
	if o ~= nil then return o end
	return mdl:GetAttribute(name)
end
local function lerpN(a: number, b: number, t: number): number return a + (b - a) * t end
_G["EVT002_" .. THEME.Id .. "_LUMIERE"] = function(on: boolean, factor: number?)
	local mdl = assert(themeModel(), "FX_Event_" .. THEME.Id .. " introuvable")
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	assert(atm and cc, "Lighting sans Atmosphere ou ColorCorrection")
	orig = _G.EVT002_LIGHT_ORIG -- relevé partagé entre les 5 scripts : jamais un ciel déjà teinté pris pour l'original
	if not orig then
		orig = { Color = atm.Color, Decay = atm.Decay, Density = atm.Density, Haze = atm.Haze, Glare = atm.Glare, Offset = atm.Offset,
			Tint = cc.TintColor, Sat = cc.Saturation, Con = cc.Contrast, Bri = cc.Brightness, Shift = Lighting.ColorShift_Top }
		_G.EVT002_LIGHT_ORIG = orig
	end
	local k = if on then math.clamp((attr(mdl, "Strength") or 1) * (factor or 1), 0, 1) else 0
	local fade = attr(mdl, "FadeTime") or 2
	local cycleTime = attr(mdl, "CycleTime") :: number?
	fadeToken += 1
	local token = fadeToken
	local from = { atm.Color, atm.Decay, atm.Density, atm.Haze, atm.Glare, atm.Offset, cc.TintColor, cc.Saturation, cc.Contrast, cc.Brightness, Lighting.ColorShift_Top }
	local function cycleColor(now: number): Color3 -- lent : un tour complet en CycleTime s, adouci
		local n = 3
		local ph = (now / (cycleTime :: number)) % 1 * n
		local i = math.floor(ph)
		local f = ph - i
		f = f * f * (3 - 2 * f)
		return (attr(mdl, "Color" .. (i % n + 1)) :: Color3):Lerp(attr(mdl, "Color" .. ((i + 1) % n + 1)) :: Color3, f)
	end
	local function targets(now: number): { any }
		local tint = attr(mdl, "CcTint")
		local shift = attr(mdl, "ColorShiftTop")
		if cycleTime and on then
			tint = cycleColor(now)
			shift = Color3.new(tint.R * 0.25, tint.G * 0.25, tint.B * 0.25) -- un quart de la teinte sur le haut des faces
		end
		return {
			orig.Color:Lerp(attr(mdl, "AtmColor"), k), orig.Decay:Lerp(attr(mdl, "AtmDecay"), k),
			lerpN(orig.Density, attr(mdl, "AtmDensity"), k), lerpN(orig.Haze, attr(mdl, "AtmHaze"), k),
			lerpN(orig.Glare, attr(mdl, "AtmGlare"), k), lerpN(orig.Offset, attr(mdl, "AtmOffset"), k),
			orig.Tint:Lerp(tint, k), orig.Sat + attr(mdl, "CcSaturationDelta") * k,
			orig.Con + attr(mdl, "CcContrastDelta") * k, orig.Bri + attr(mdl, "CcBrightnessDelta") * k,
			orig.Shift:Lerp(shift, k),
		}
	end
	task.spawn(function()
		local t0 = os.clock()
		while token == fadeToken do
			local now = os.clock()
			local to = targets(now)
			local a = math.clamp((now - t0) / fade, 0, 1)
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
			if a >= 1 and not (cycleTime and on) then break end
			RunService.Heartbeat:Wait()
		end
		if token == fadeToken and not on then
			atm.Color, atm.Decay, atm.Density, atm.Haze, atm.Glare, atm.Offset = orig.Color, orig.Decay, orig.Density, orig.Haze, orig.Glare, orig.Offset
			cc.TintColor, cc.Saturation, cc.Contrast, cc.Brightness = orig.Tint, orig.Sat, orig.Con, orig.Bri
			Lighting.ColorShift_Top = orig.Shift
			orig = nil
			_G.EVT002_LIGHT_ORIG = nil
			say("lumière remise à l'original")
		end
	end)
	say(on and ("lumière vers " .. THEME.Id .. " (force " .. k .. ", fondu " .. fade .. " s)") or "retour à l'original")
end

-- 4. Mode APERCU (V4) : ciel + pluie d'aperçu, retirés d'un coup par _OFF() ------------------------------------------------
local ID = THEME.Id
local lastFactor = 1
local function valeurs(mdl: Instance)
	local names = { "Strength", "AtmColor", "AtmDecay", "AtmDensity", "AtmHaze", "AtmGlare", "AtmOffset", "CcTint", "CcSaturationDelta", "CcContrastDelta", "CcBrightnessDelta", "ColorShiftTop" }
	for _, n in names do
		local v = attr(mdl, n)
		if typeof(v) == "Color3" then v = "#" .. (v :: Color3):ToHex() end
		say("  " .. n .. " = " .. tostring(v))
	end
end
-- _REGLER({ AtmOffset = 0.7, Strength = 0.8 }[, facteur]) : essaie des valeurs de ciel sur l'aperçu (fondu de 2 s). Rien n'est écrit dans le
-- modèle : l'exécutant note les valeurs gardées dans son rapport, le Chef les reporte dans THEME. _REGLER({}) imprime les valeurs en cours.
_G["EVT002_" .. ID .. "_REGLER"] = function(values: { [string]: any }?, factor: number?)
	local mdl = assert(themeModel(), "FX_Event_" .. ID .. " introuvable")
	for k, v in (values or {}) do overrides[k] = v end
	lastFactor = factor or lastFactor
	_G["EVT002_" .. ID .. "_LUMIERE"](true, lastFactor)
	say("valeurs d'essai (facteur " .. lastFactor .. ") :")
	valeurs(mdl)
end
-- _OFF() : retire la pluie d'aperçu ET remet le ciel, la lumière et ColorShift_Top EXACTEMENT comme avant (valeurs relevées au premier appel).
_G["EVT002_" .. ID .. "_OFF"] = function()
	_G["EVT002_" .. ID .. "_APERCU_STOP"]()
	overrides = {}
	if _G.EVT002_LIGHT_ORIG then _G["EVT002_" .. ID .. "_LUMIERE"](false) end
	say("aperçu retiré")
end
if APERCU and not DRY_RUN then
	_G["EVT002_" .. ID .. "_LUMIERE"](true)
	say("APERCU : pluie et ciel en place. Essais de ciel : _G.EVT002_" .. ID .. "_REGLER({ AtmOffset = 0.7 }). Retrait : _G.EVT002_" .. ID .. "_OFF()")
end

say("prêt. _G.EVT002_" .. ID .. "_REGLER({...}) pour le ciel, puis _G.EVT002_" .. ID .. "_OFF()")
