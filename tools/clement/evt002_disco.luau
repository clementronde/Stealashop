-- EVT-002 : DISCO (Speed ×1,5 + Cash ×1,5 et chance de mutations), décor d'admin abuse à thème. Chef VFX et son, 12/12.
-- Des confettis pastel qui voltigent, des étoiles arc-en-ciel (le signe de la mutation Rainbow, lu sur le vrai FX_Mutation_Rainbow)
-- et des lueurs arc-en-ciel ; la teinte du ciel et de la lumière change LENTEMENT entre rose, menthe et bleu (attributs Color1 à 3
-- et CycleTime = un tour complet en 15 s, adouci, jamais un flash). La chance de mutation (environ 1 sur 3) est du code de Cantin.
-- Pas de boule à facettes 3D (un objet qui suivrait la caméra n'a pas de sens dans une pluie de map) : la boule est une icône de la pluie (V3).
-- Construit sur le modèle de FX_Event_Cloverfall V2 (validé par Clément le 12/12, « bien dosé », DEV v2259) : mêmes noms
-- d'attributs, même RainCell (60 × 1 × 60, à 62 studs du sol), mêmes tailles (2,2 ± 0,4 et 1,4 ± 0,3), même débit (0,27 et 0,21),
-- même lueur (Rate 0,8). Règles de Clément : pluie d'icônes sur TOUTE la map (le code de Cantin clone la RainCell sur une grille),
-- petites et peu nombreuses, ciel légèrement teinté, aucune icône ajoutée dans l'UI. Aucun script dans le modèle, aucun Highlight.
--
-- V2 (12/12, après les captures du DEV v2261) : les confettis ressortaient blancs ; maintenant ColorSequence franche
-- (rose FF2E93, jaune FFE600, cyan 00E5FF, vert 2EE86B, violet A02EFF), LightEmission 0, LightInfluence 0, taille 1,1.
-- V3 (12/12, retour de Clément sur disco_meteor_icones.jpg : « l'icône grise ne se lit pas comme une boule disco ») :
--   * une VRAIE boule disco qui tombe : émetteurs DiscoBall_Main (2,2) et DiscoBall_Small (1,4), texture = Decal FX_DiscoBall_Single
--     (boule à facettes violettes, roses et cyan, contour sombre ; StealAShop-Art/VFX/Events/Disco/FX_DiscoBall_Single.png,
--     publiée par tools/clement/publier_discoball_pluie.ps1). Tant que DISCOBALL_DECAL_ID vaut 0 : on GARDE l'icône actuelle
--     (texture de l'émetteur DiscoBall_Main du FX_Event_Disco en place, sinon le Decal ICON_Exclusive_DiscoBall d'Assets/Icons) ;
--   * thème un peu violet (comme le vert validé de CLOVERFALL V2) : AtmColor #DCC4F5, AtmDecay #8E5CD6, CcTint #F2E6FF,
--     ColorShiftTop #2E1A45 ; la teinte qui cycle reste, mais dans les violets (lilas rose, lavande, violet bleuté) ;
--   * les confettis colorés restent ; une seule couche d'étoiles Rainbow (signe de mutation), lueurs rose-violet-cyan.
-- Sauvegarde : avant de remplacer un FX_Event_Disco existant, il est copié dans ServerStorage/MapBackups/EVT002_<date> et le
-- nouveau modèle porte AvantVersion, AvantBudgetAlivePerCell, AvantBudgetAliveDesktopMax, AvantBudgetAliveMobileMax.
-- V4 (13/12, « refaire les ambiances » sur le modèle de CLOVERFALL V2) : seul le CIEL change (boule FX_DiscoBall_Single 98361658677158,
-- confettis, étoiles, lueurs, débit et budget restent). Sur les captures du 12/12 le ciel restait bleu : ici violet plus net, AtmOffset 0.5 ;
-- essais à l'image par _G.EVT002_Disco_REGLER({ AtmOffset = 0.35 / 0.5 / 0.7 }). Ajouts : garde Edit + DEV/LAB, relevé partagé de la
-- lumière (_G.EVT002_LIGHT_ORIG), mode APERCU (pluie + ciel) retiré par _G.EVT002_Disco_OFF(), _REGLER sans rien écrire dans le modèle.
--
-- À COLLER dans la barre de commande par l'exécutant Studio (LAB d'abord ; le DEV seulement sur demande).
--   DRY_RUN = true  : construit en mémoire, imprime le rapport et le budget, ne pose RIEN.
--   DRY_RUN = false : DEST = "LAB" pose Workspace/_PROTO_EVT_Pluie/FX_Event_Disco ;
--                     DEST = "DEV" pose ReplicatedStorage/Assets/FX/FX_Event_Disco (remplace seulement celui-là).
--                     APERCU = true pose en plus 3 × 3 RainCell sur la rue de la zone 1 (Workspace/_PROTO_EVT_Pluie/Apercu_Disco).
-- Ensuite, en Edit, fenêtre Studio au premier plan (sinon les particules sont figées) :
--   _G.EVT002_Disco_LUMIERE(true)        fondu de 2 s vers le ciel et la lumière du thème ; (false) remet l'ORIGINAL
--   _G.EVT002_Disco_LUMIERE(true, 0.5)   idem « de nuit » (moitié de force)
--   _G.EVT002_Disco_APERCU_STOP()        retire l'aperçu de pluie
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
local function say(...) print("[EVT002 Disco]", ...) end

-- Réglages communs de la pluie : IDENTIQUES à FX_Event_Cloverfall (le code de Cantin les lit sur le modèle).
local COMMON = {
	CellSize = 60, TopY = 62, ActiveRadius = 150, OffRadius = 190, MaxCells = 16, MaxCellsMobile = 9,
	RateScaleMobile = 0.8, OpenAirMaxY = 3, FadeTime = 2, NightFactor = 0.5, LowEnd = "TintOnly",
}

local THEME = {
	Id = "Disco", Display = "DISCO", Boost = "Speed ×1,5 + Cash ×1,5 + chance de mutations (environ 1 sur 3)", Strength = 1,
	-- V3 : un peu violet, même dosage que le vert validé de CLOVERFALL V2 (Density 0,36, Haze 2, Strength 1).
	-- Avant (V2) : AtmColor C8B8F5, AtmDecay 8F8AE8, CcTint F4F2FF, ColorShiftTop 1E1838, cycle rose FFDCEE / menthe D2FAE6 / bleu D6E8FF.
	-- CcTint est la teinte de base, le code la remplace par le cycle Color1 -> Color2 -> Color3
	-- V4 (13/12) : « thème un peu violet » mais le ciel restait bleu sur les captures (le Sky à texture domine l'Atmosphere). Le violet est
	-- voisin du bleu : un CcTint lilas (multiplié) suffit à le pousser ; AtmOffset 0.5 laisse la brume Color/Decay colorer le ciel.
	-- Avant (V3) : AtmColor DCC4F5, AtmDecay 8E5CD6, AtmOffset 0.35, CcTint F2E6FF, cycle F6DCFF / E6DCFF / DCE2FF.
	-- V5 (14/12, retour de Clément : « les teintes sont un peu trop fortes, Cloverfall est bien ; Disco ça doit être violet, mais moins impactant ») :
	-- même force que CLOVERFALL V2 (écart de couleur au ciel normal de l'ordre de 27, rue et façades qui gardent leurs couleurs), violet léger.
	-- Mesuré sur les captures : le ciel suit le CcTint (ciel × tint, à 5 près) ; un tint violet léger (vert coupé à 80 %) donne un ciel bleu-violet
	-- (teinte 216-220° contre 200°) et une rue lilas ; le violet franc demanderait un écart double (trop fort). AtmOffset 0.35, saturation 0 comme CLOVERFALL.
	-- Avant (V4) : AtmColor C9A2FF, AtmDecay 7A46E0, AtmOffset 0.5, CcTint E8D4FF, saturation +0.02, cycle F0D2FF / E2D0FF / D4D8FF.
	-- V6 (14/12 soir, retour de Clément sur le DEV v2455 : « je trouvais pas assez violet »). Mesuré sur la prise V5 : ciel #6C91E2, teinte 221°
	-- (bleu, des nuages roses), écart au ciel normal 32 ; la V4 (#5F9CE4, 212°, écart 24) était encore plus bleue. Il manquait de la TEINTE, pas de
	-- force : un ciel bleu × un tint ne devient violet que si le vert est coupé fort ET si la saturation du jeu (+0,22) est d'abord écrasée
	-- (sinon le bleu reste vif). Ici : saturation -0,45, luminosité +0,06, tint rose-violet (vert à 70 %). Ciel attendu #9789C6 (teinte 253°,
	-- violet lavande), écart au ciel normal d'environ 31 (modèle ; le réel est 2 à 3 plus haut, donc 33 à 35) et rue à 24 (CLOVERFALL : 21),
	-- donc rue et façades lisibles, un peu lilas. Pas de ciel violet saturé : il demanderait un écart de 45 et une rue magenta.
	-- Avant (V5) : AtmColor D2A8FF, AtmDecay 8250DC, CcTint F0CCFF, saturation 0, luminosité 0, ColorShiftTop 2E1A45, cycle FFC8F0 / F0C8FF / DCCEFF.
	Atm = { Color = hex("D0A0FF"), Decay = hex("8444E8"), Density = 0.36, Haze = 2, Glare = 0, Offset = 0.35 },
	Cc = { Tint = hex("FFB2E6"), Saturation = -0.45, Contrast = 0, Brightness = 0.06 },
	ColorShiftTop = hex("3A1E5A"),
	Music = { Name = "MUS_Event_Disco", Volume = 0.15 },
	Tilt = 0,
	Cycle = { Time = 15, Colors = { hex("FFB0DC"), hex("FFB2F0"), hex("EABAFF") } }, -- V6 : violet rosé, violet, violet bleuté (teinte du ciel 257°, 252°, ~240°) ; Time = un tour complet, en secondes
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

-- ID du Decal « FX_DiscoBall_Single » publié par publier_discoball_pluie.ps1 (la ligne OK donne le nombre). 0 = pas encore publié.
local DISCOBALL_DECAL_ID = 98361658677158
local ICON_EMITTER = "DiscoBall_Main" -- l'émetteur dont on garde la texture tant que l'ID vaut 0
local ICON_CURRENT = "ICON_Exclusive_DiscoBall" -- repli : l'icône actuelle dans Assets/Icons

-- Rend (texture, étiquette). Avec un ID : l'ID d'image du Decal lu par InsertService:LoadAsset (Edit, une fois), sinon
-- rbxassetid://<id> tel quel. Avec 0 : l'icône ACTUELLE (texture de l'émetteur en place, sinon le Decal d'Assets/Icons).
local function iconTexture(): (string?, string)
	if DISCOBALL_DECAL_ID > 0 then
		local ok, tex = pcall(function()
			local c = game:GetService("InsertService"):LoadAsset(DISCOBALL_DECAL_ID)
			local d = c:FindFirstChildWhichIsA("Decal", true)
			local t = if d then d.Texture else ""
			c:Destroy()
			return t
		end)
		if ok and tex ~= "" then return tex, "FX_DiscoBall_Single (image " .. tex .. ")" end
		return "rbxassetid://" .. tostring(DISCOBALL_DECAL_ID), "FX_DiscoBall_Single (Decal " .. DISCOBALL_DECAL_ID .. ")"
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
	e.Brightness = 1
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
	-- V2 : couleurs FRANCHES (rose, jaune, cyan, vert, violet), par paliers courts : chaque confetti change de couleur en tombant.
	-- SquareParticle est blanc pur : il ne blanchit pas ; ce qui blanchissait V1, c'étaient les pastels + LightEmission 0,25 +
	-- LightInfluence 0,5 (soleil et teinte du ciel par-dessus). Ici LightEmission 0 et LightInfluence 0.
	local vivid = cseq({
		{ 0, hex("FF2E93") }, { 0.18, hex("FF2E93") }, { 0.22, hex("FFE600") },
		{ 0.38, hex("FFE600") }, { 0.42, hex("00E5FF") },
		{ 0.58, hex("00E5FF") }, { 0.62, hex("2EE86B") },
		{ 0.78, hex("2EE86B") }, { 0.82, hex("A02EFF") }, { 1, hex("A02EFF") },
	})
	-- V3 : reflets de boule disco (rose, violet, cyan) au lieu de l'arc-en-ciel complet
	local arc = cseq({ { 0, hex("FF5BD8") }, { 0.5, hex("B05BFF") }, { 1, hex("5BE8FF") } })
	local flutter = seq({ { 0, -0.6 }, { 0.2, 0.6 }, { 0.4, -0.6 }, { 0.6, 0.6 }, { 0.8, -0.6 }, { 1, 0.6 } }) -- le confetti se retourne en tombant
	local rTex, rCol = mutationSign("Rainbow", hex("FFFFFF"))
	local ballTex, ballLabel = iconTexture()
	local layers = {}
	if ballTex then
		-- la boule pend à son crochet : presque droite (± 10°), tourne à peine ; LightInfluence 0 pour garder ses facettes vives
		-- sous le ciel violet, une pointe de LightEmission (0,1) pour qu'elle brille sans halo
		table.insert(layers, iconEmitter({ Name = "DiscoBall_Main", Texture = ballTex, Rate = 0.27, Life = { 5.6, 6.2 }, Speed = { 8.5, 11.5 }, Size = { 2.2, 0.4 },
			Rotation = 10, Spin = 20, LightEmission = 0.1, LightInfluence = 0, ZOffset = 0.5, Mobile = true }))
		table.insert(layers, iconEmitter({ Name = "DiscoBall_Small", Texture = ballTex, Rate = 0.21, Life = { 7.8, 8.4 }, Speed = { 6.5, 7.5 }, Size = { 1.4, 0.3 },
			Rotation = 10, Spin = 20, LightEmission = 0.1, LightInfluence = 0, ZOffset = 0.5, Mobile = false }))
	end
	table.insert(layers, iconEmitter({ Name = "Confetti", Texture = SQUARE, Color = vivid, Squash = flutter, Rate = 0.3, Life = { 7, 8 }, Speed = { 7, 9 }, Size = { 1.1, 0.3 },
		Spin = 300, Rotation = 0, LightEmission = 0, LightInfluence = 0, Mobile = true }))
	-- signe de mutation : une seule couche d'étoiles Rainbow, plus rare (la boule disco est la vedette)
	table.insert(layers, iconEmitter({ Name = "Star_Rainbow", Texture = rTex, Color = rCol, Rate = 0.09, Life = { 7.8, 8.4 }, Speed = { 6.5, 7.5 }, Size = { 1.8, 0.3 },
		Spin = 60, LightEmission = 0.4, LightInfluence = 0, ZOffset = 0.5, Mobile = false }))
	table.insert(layers, glowEmitter("Glow_Disco", 0.4, arc)) -- 0,4 (V2 : 0,6) pour laisser le budget à la boule
	return layers, "boule disco : " .. ballLabel .. " + confettis + signes de mutation Rainbow"
end
-- <<< THEME_LAYERS

local function buildTheme(): (Model, { [string]: any })
	local m = Instance.new("Model")
	m.Name = "FX_Event_" .. THEME.Id
	m:SetAttribute("ThemeId", THEME.Id)
	m:SetAttribute("DisplayName", THEME.Display)
	m:SetAttribute("Boost", THEME.Boost)
	m:SetAttribute("Version", "V6 14/12 soir : ciel violet lavande nettement violet (AtmColor D0A0FF, AtmDecay 8444E8, AtmOffset 0.35, saturation -0,45, luminosité +0,06, cycle violet rosé FFB0DC / violet FFB2F0 / violet bleuté EABAFF en 15 s); vraie boule disco DiscoBall_Main 2,2 et DiscoBall_Small 1,4 (Decal FX_DiscoBall_Single " .. (if DISCOBALL_DECAL_ID > 0 then tostring(DISCOBALL_DECAL_ID) else "pas encore publié : icône actuelle gardée") .. "), confettis francs, étoiles Rainbow 1,8, lueurs Glow_Disco rose-violet-cyan, Strength 1")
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
	local mainIcon = cell:FindFirstChild("DiscoBall_Main")
	if mainIcon and mainIcon:IsA("ParticleEmitter") and mainIcon.Texture ~= SQUARE then
		m:SetAttribute("ThemeIcon", mainIcon.Texture) -- image de la couche principale (rbxassetid://…)
		m:SetAttribute("ThemeIconDecalId", DISCOBALL_DECAL_ID) -- Decal du groupe, 0 = pas encore publié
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
if string.find(stats.Icon, "(introuvable)", 1, true) then warn("[EVT002] boule disco introuvable (ni DISCOBALL_DECAL_ID, ni DiscoBall_Main en place, ni " .. ICON_CURRENT .. ") : pas de couche boule. Lancer dans le DEV ou coller l'ID.") end
if DISCOBALL_DECAL_ID <= 0 then warn("[EVT002] DISCOBALL_DECAL_ID vaut 0 : FX_DiscoBall_Single pas encore publié (publier_discoball_pluie.ps1) ; l'icône actuelle est gardée.") end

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
