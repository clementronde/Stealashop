--[[ VFX-005 : les effets 3D de la révélation « façon œuf » (essai 4 du LAB, validé par Clément le 10/12/2026) rangés en
modèles FX_ dans ReplicatedStorage/Assets/FX (règle de Clément du 01/12 : un effet validé devient un FX_ des Assets).
À ne pas confondre avec l'« ouverture v5 » du jeu (actions du perso, 29/11, UnboxV5Dev) : ici, ce sont les effets de la
révélation qui suit (montée de rareté, compteur de poids, classe de taille).

Cible : le jeu DEV (et le LAB pour un aperçu). En Edit, par la barre de commande ou execute_luau, avec le jeton de Studio.
Rejouable : ne détruit et ne refait que les 9 modèles ci-dessous (enfants directs de Assets/FX), ne touche à rien d'autre.
Aucun script, aucun Highlight.

Textures : 17 PNG dans StealAShop-Art/FX/Ouverture_VFX005/Textures (FX_UnboxTex_*.png, licences dans LICENCES.md).
  1. Clément les publie au nom du groupe :
       pwsh -File "C:\Users\Charment\Documents\StealAShop-Art\FX\_src\publier_fx.ps1" -Dossier "C:\Users\Charment\Documents\StealAShop-Art\FX\Ouverture_VFX005\Textures" -Filtre "FX_UnboxTex_*.png"
  2. python tools/clement/fx_unbox_vfx005_ids.py  (recopie les ID de fx_ids.csv dans la table DECALS ci-dessous) ;
  3. ce script, en Edit : chaque ID de Decal est lu par InsertService:LoadAsset pour en tirer l'ID de l'image.
  Dans le DEV, il refuse de construire s'il manque un ID. Dans le LAB seulement, une texture sans ID prend la copie
  locale du dossier content de Studio (aperçu visible sur ce PC seulement).

Échelle : tout est réglé comme dans le prototype, pour une caméra à 6,77 studs de l'objet (attribut RefCameraDistance).
Le prototype multipliait à chaque image les positions, Size, Speed et Acceleration des émetteurs et la largeur des Beams
par (distance caméra-objet / 6,77) : les effets gardent leur taille à l'écran pendant que l'objet grandit. Model:ScaleTo
fait le même travail autour du pivot (le pied de l'objet). Les pièces au sol (Ground) restent au ras du sol.
Prototype : tools/clement/ouverture_v5_particules.luau (émetteurs), ouverture_v5_sequence.luau (coups, largeurs des
colonnes, essai 4), ouverture_lab_v4.luau (plaques radiales). Note : _Vault/VFX/FX_Unbox_VFX005.md.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InsertService = game:GetService("InsertService")

local DEV_PLACE = 131580149465482
local LAB_PLACE = 97573431489081
assert(game.PlaceId == DEV_PLACE or game.PlaceId == LAB_PLACE, "à lancer dans le DEV ou dans le LAB seulement")
local assets = ReplicatedStorage:FindFirstChild("Assets")
local dossierFX = assets and assets:FindFirstChild("FX")
assert(dossierFX, "ReplicatedStorage/Assets/FX absent")

-- ID des Decals publiés (fx_ids.csv), écrits par fx_unbox_vfx005_ids.py ; 0 = pas encore publié
local DECALS = {
	Bolt1 = 135973395497733, -- FX_UnboxTex_Bolt1
	Bolt2 = 70669991241547, -- FX_UnboxTex_Bolt2
	ColumnCore = 124974659335241, -- FX_UnboxTex_ColumnCore
	ColumnSoft = 99888576100408, -- FX_UnboxTex_ColumnSoft
	Flare = 115765522166802, -- FX_UnboxTex_Flare
	GlowSoft = 72899754266042, -- FX_UnboxTex_GlowSoft
	GoldBurst = 130523888667088, -- FX_UnboxTex_GoldBurst
	GoldStars4x4 = 102433847577911, -- FX_UnboxTex_GoldStars4x4
	Petals8x8 = 114409944887553, -- FX_UnboxTex_Petals8x8
	RayWave = 80349548509197, -- FX_UnboxTex_RayWave
	RingThin = 128976813706361, -- FX_UnboxTex_RingThin
	Shockwave4x4 = 74751169094627, -- FX_UnboxTex_Shockwave4x4
	SparkStreak = 114574965303718, -- FX_UnboxTex_SparkStreak
	Star4Soft = 134631593974040, -- FX_UnboxTex_Star4Soft
	Star4Thin = 78461223471660, -- FX_UnboxTex_Star4Thin
	Streak = 111923307974717, -- FX_UnboxTex_Streak
	Twinkle4x4 = 128433146677703, -- FX_UnboxTex_Twinkle4x4
}
-- copies locales du prototype (aperçu dans le LAB seulement)
local LOCAL = "rbxasset://textures/StealAShopFX/"
local COPIE_LOCALE = {
	Bolt1 = "Kenney/spark_05.png", Bolt2 = "Kenney/spark_06.png",
	ColumnCore = "v5/colonne_coeur.png", ColumnSoft = "v5/colonne_douce.png",
	Flare = "v5/kb_flare_grand.png", GlowSoft = "LihFolk/glow_soft.png", GoldBurst = "v5/kb_eclat_or_21.png",
	GoldStars4x4 = "v5/cj_etoiles_or_4x4.png", Petals8x8 = "LihFolk/flip_petals_8x8.png", RayWave = "v5/kb_onde_rayons.png",
	RingThin = "v5/kb_anneau_fin.png", Shockwave4x4 = "v5/cj_onde_4x4.png", SparkStreak = "LihFolk/spark_streak.png",
	Star4Soft = "v5/kb_star4_doux.png", Star4Thin = "v5/kb_star4_fin.png", Streak = "v5/kb_trait_1.png",
	Twinkle4x4 = "v5/cj_scintille_4x4.png",
}

local TEX = {}
local manquants, locales = {}, 0
for cle, decalId in DECALS do
	local image
	if decalId > 0 then
		local ok, modele = pcall(InsertService.LoadAsset, InsertService, decalId)
		if ok and modele then
			local d = modele:FindFirstChildWhichIsA("Decal", true)
			image = d and d.Texture
			modele:Destroy()
		end
	end
	if image and image ~= "" then
		TEX[cle] = image
	elseif game.PlaceId == LAB_PLACE then
		TEX[cle] = LOCAL .. COPIE_LOCALE[cle]
		locales += 1
	else
		table.insert(manquants, cle .. " (" .. decalId .. ")")
	end
end
if #manquants > 0 then
	table.sort(manquants)
	error("rien n'est construit, image introuvable : " .. table.concat(manquants, ", ")
		.. ". Publier les textures puis lancer fx_unbox_vfx005_ids.py (voir l'en-tête).")
end

-------------------------------------------------------------------------------------------------- construction
local NOMS = {
	"FX_Unbox_Ambient", "FX_Unbox_TierColumn", "FX_Unbox_RevealColumn", "FX_Unbox_WeightStep", "FX_Unbox_WeightFlash",
	"FX_Unbox_WeightMilestone", "FX_Unbox_SideColumns", "FX_Unbox_SizeClass", "FX_Unbox_RadialGlow",
}
-- un homonyme plus bas dans Assets/FX masquerait le modèle (FindFirstChild(name, true) du code) : on s'arrête
for _, nom in NOMS do
	for _, d in dossierFX:GetDescendants() do
		assert(d.Name ~= nom or d.Parent == dossierFX, "homonyme de " .. nom .. " dans " .. d:GetFullName())
	end
end

local LAVANDE, LAVANDE_COEUR = Color3.fromHex("A98BF0"), Color3.fromHex("E6DCFF")
local OR, OR_PALE = Color3.fromHex("FFD45A"), Color3.fromHex("FFE9A8")
local BLANC = Color3.new(1, 1, 1)

local function NS(points)
	local kp = {}
	for _, p in points do table.insert(kp, NumberSequenceKeypoint.new(p[1], p[2], p[3] or 0)) end
	return NumberSequence.new(kp)
end
local function CS(c0, c1) return ColorSequence.new(c0, c1 or c0) end

local function modele(nom, duree, role)
	local m = Instance.new("Model")
	m.Name = nom
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CastShadow = false
	root.Transparency = 1
	root.Size = Vector3.new(0.2, 0.2, 0.2)
	root.CFrame = CFrame.new() -- pivot : pied de l'objet ; −Z (LookVector) vers la caméra
	root.Parent = m
	m.PrimaryPart = root
	if duree then m:SetAttribute("Duration", duree) end
	m:SetAttribute("RefCameraDistance", 6.77)
	m:SetAttribute("Role", role)
	m:SetAttribute("Source", "VFX-005, révélation façon œuf, essai 4 du LAB validé par Clément le 10/12/2026")
	return m, root
end

-- pièce invisible à `offset` du pied (les émetteurs en volume ont besoin d'une pièce, pas d'un Attachment)
local function piece(m, nom, offset, taille)
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = taille or Vector3.new(0.2, 0.2, 0.2)
	p.CFrame = CFrame.new(offset)
	p.Parent = m
	return p
end

-- émetteur à Rate 0 lancé par Emit(EmitCount) ; `couleur` : "RarityColor" ou "WeightColor" (le code teinte)
local function emetteur(parent, nom, props, emitCount, couleur)
	local e = Instance.new("ParticleEmitter")
	e.Name = nom
	e.LightEmission = 1
	e.LightInfluence = 0
	e.Brightness = 2
	e.Rate = 0
	for k, v in props do e[k] = v end
	if emitCount then e:SetAttribute("EmitCount", emitCount) end
	if couleur then e:SetAttribute(couleur, true) end
	e.Parent = parent
	return e
end

-- Modèles d'émetteurs (réglages de ouverture_v5_particules.luau, inchangés)
local E = {}
function E.Etoiles(p, n)
	return emetteur(p, "Stars", {
		Texture = TEX.Star4Thin, Color = CS(BLANC),
		Shape = Enum.ParticleEmitterShape.Sphere, SpreadAngle = Vector2.new(180, 180),
		Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(2.0, 4.0), Drag = 3,
		Acceleration = Vector3.new(0, 0.6, 0),
		Size = NS({ { 0, 0 }, { 0.12, 0.34 }, { 1, 0 } }), Transparency = NS({ { 0, 0 }, { 0.7, 0.2 }, { 1, 1 } }),
		RotSpeed = NumberRange.new(-90, 90),
	}, n)
end
function E.Paillettes(p, n)
	return emetteur(p, "Glitter", {
		Texture = TEX.SparkStreak, Color = CS(OR_PALE, OR),
		Orientation = Enum.ParticleOrientation.VelocityParallel,
		SpreadAngle = Vector2.new(180, 180),
		Lifetime = NumberRange.new(0.35, 0.6), Speed = NumberRange.new(4, 7), Drag = 4,
		Size = NS({ { 0, 0.32 }, { 1, 0.05 } }), Transparency = NS({ { 0, 0 }, { 1, 1 } }),
	}, n)
end
function E.Eclat(p, n)
	return emetteur(p, "Flash", {
		Texture = TEX.Flare, Color = CS(BLANC), LockedToPart = true,
		Lifetime = NumberRange.new(0.22), Speed = NumberRange.new(0),
		Size = NS({ { 0, 0.8 }, { 0.25, 2.6 }, { 1, 3.0 } }), Transparency = NS({ { 0, 0 }, { 1, 1 } }),
		Brightness = 3,
	}, n)
end
function E.EtoilesOr(p, n)
	return emetteur(p, "GoldStars", {
		Texture = TEX.GoldStars4x4, Color = CS(BLANC), LockedToPart = true,
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Lifetime = NumberRange.new(0.6), Speed = NumberRange.new(0),
		Size = NS({ { 0, 2.6 }, { 1, 3.0 } }), Transparency = NS({ { 0, 0 }, { 0.8, 0 }, { 1, 1 } }),
		Brightness = 1.5, LightEmission = 0.4,
	}, n)
end
function E.EclatOr(p, n)
	return emetteur(p, "GoldBurst", {
		Texture = TEX.GoldBurst, Color = CS(BLANC), LockedToPart = true,
		Lifetime = NumberRange.new(0.3), Speed = NumberRange.new(0),
		Size = NS({ { 0, 0.6 }, { 0.4, 2.2 }, { 1, 2.6 } }), Transparency = NS({ { 0, 0 }, { 0.5, 0.2 }, { 1, 1 } }),
		Rotation = NumberRange.new(0, 360),
	}, n)
end
-- éclairs autocollants : 2 à 5 par coup, nés dans un volume serré autour de l'objet
function E.Eclairs(m, n, couleur, attribut)
	local p = piece(m, "Bolts", Vector3.new(0, 0.5, 0), Vector3.new(1.4, 0.8, 0.3))
	for i, tex in { TEX.Bolt1, TEX.Bolt2 } do
		emetteur(p, i == 1 and "Bolt1" or "Bolt2", {
			Texture = tex, Color = CS(couleur),
			Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
			Lifetime = i == 1 and NumberRange.new(0.22, 0.3) or NumberRange.new(0.2, 0.28),
			Speed = NumberRange.new(0),
			Size = NS({ { 0, 0.38 }, { 1, 0.48 } }), Transparency = NS({ { 0, 0 }, { 0.6, 0 }, { 1, 1 } }),
			Rotation = NumberRange.new(-25, 25), Brightness = 3,
		}, i == 1 and math.ceil(n / 2) or math.floor(n / 2), attribut)
	end
	return p
end
-- onde au sol : pièce de 0,02 stud juste au-dessus du sol (sinon le sol cache une partie de l'anneau)
local function sol(m)
	return piece(m, "Ground", Vector3.new(0, 0.02, 0), Vector3.new(0.02, 0.02, 0.02))
end
function E.Onde(p, n)
	return emetteur(p, "Shockwave", {
		Texture = TEX.Shockwave4x4, Color = CS(BLANC), LockedToPart = true,
		EmissionDirection = Enum.NormalId.Top, Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Lifetime = NumberRange.new(0.5), Speed = NumberRange.new(0.001),
		Size = NS({ { 0, 3.4 }, { 1, 3.4 } }), Transparency = NS({ { 0, 0.1 }, { 1, 0.2 } }),
	}, n)
end
function E.OndeRayons(p, n)
	return emetteur(p, "RayWave", {
		Texture = TEX.RayWave, Color = CS(BLANC), LockedToPart = true,
		EmissionDirection = Enum.NormalId.Top, Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		Lifetime = NumberRange.new(0.35), Speed = NumberRange.new(0.001),
		Size = NS({ { 0, 0.5 }, { 1, 2.8 } }), Transparency = NS({ { 0, 0.2 }, { 1, 1 } }),
	}, n)
end
local function rafale(m)
	return piece(m, "Burst", Vector3.new(0, 0.4, 0))
end

-- Colonne de lumière : deux Beams face caméra (enveloppe douce, cœur fin), du haut (Attachment0) au pied.
-- Largeurs de l'essai 4 : celles de FX_v5 × élargissement de l'essai 2a × largeur de l'essai 3.
-- Attributs lus par le code : BaseTransparency (pleine visibilité), FadeTime (effacement), Delay (départ après la
-- pose du modèle), RarityColor (la colonne prend la couleur de la rareté : enveloppe = la couleur, cœur = la couleur
-- mêlée à 70 % de blanc). Le modèle est livré invisible (Transparency 1).
local function colonne(m, nom, haut, bas, wHaut, wBas, couleur, couleurCoeur, opts)
	opts = opts or {}
	local ancre = piece(m, nom, bas)
	local a0 = Instance.new("Attachment"); a0.Name = "BeamTop"; a0.Parent = ancre; a0.WorldPosition = haut
	local a1 = Instance.new("Attachment"); a1.Name = "BeamBottom"; a1.Parent = ancre; a1.WorldPosition = bas
	local largeur = opts.largeur or 1
	local function couche(n, tex, w0, w1, c, emission, base)
		local b = Instance.new("Beam")
		b.Name = n
		b.Attachment0 = a0
		b.Attachment1 = a1
		b.Texture = tex
		b.TextureMode = Enum.TextureMode.Stretch
		b.FaceCamera = true
		b.LightEmission = emission
		b.LightInfluence = 0
		b.Brightness = 1
		b.Width0 = w0
		b.Width1 = w1
		b.Segments = 12
		b.Color = CS(c)
		b.Transparency = NumberSequence.new(1)
		b:SetAttribute("BaseTransparency", base)
		b:SetAttribute("FadeTime", opts.fade)
		if opts.delay then b:SetAttribute("Delay", opts.delay) end
		if opts.rarete then b:SetAttribute("RarityColor", true) end
		b.Parent = ancre
	end
	couche("Envelope", TEX.ColumnSoft, wHaut * 3.96 * 1.6 * largeur, wBas * 3.52 * 1.6 * largeur, couleur, 0.25, 0.18)
	couche("Core", TEX.ColumnCore, wHaut * 0.7 * 1.25 * largeur, wBas * 0.63 * 1.25 * largeur, couleurCoeur or BLANC, 1, 0.25)
	ancre:SetAttribute("BehindObject", 0.75) -- reculée derrière l'objet de 0,75 largeur d'objet, vue de la caméra
	return ancre
end
local PIED = Vector3.new(0, 0.1, 0)

local construits = {}
local function ranger(m)
	local old = dossierFX:FindFirstChild(m.Name)
	if old then old:Destroy() end
	m.Parent = dossierFX
	table.insert(construits, m.Name .. " (" .. #m:GetDescendants() .. ")")
end

-- 1. FX_Unbox_Ambient : particules qui montent lentement autour de l'objet, de l'apparition de la cote à la fin.
--    Effet continu : chaque émetteur garde son débit dans RateBase ; le code règle Rate = RateBase × rythme
--    (rythme : 0,5 à l'apparition de la cote, 0,8 à la première montée de rareté, 1,4 à la révélation, 2 à la
--    classe de taille, 0 quand les textes s'effacent).
do
	local m = modele("FX_Unbox_Ambient", nil, "continu, RateBase × rythme")
	local zone = piece(m, "Rise", Vector3.new(0, 0.2, 0), Vector3.new(2.304, 0.3, 2.304))
	local apparition = NS({ { 0, 1 }, { 0.2, 0.1 }, { 0.7, 0.25 }, { 1, 1 } })
	local function monte(nom, rate, props, sansCommuns)
		local t = sansCommuns and {} or {
			Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
			EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(12, 12),
			Acceleration = Vector3.new(0, 0.15, 0), Drag = 0.4,
		}
		for k, v in props do t[k] = v end
		local e = emetteur(zone, nom, t)
		e:SetAttribute("RateBase", rate)
		e.Enabled = false
		return e
	end
	monte("SoftDiscs", 2.2, {
		Texture = TEX.GlowSoft, Color = CS(OR),
		Lifetime = NumberRange.new(1.4, 2.2), Speed = NumberRange.new(0.5, 1.0),
		Size = NS({ { 0, 0.08 }, { 0.3, 0.24 }, { 1, 0.16 } }), Transparency = apparition,
	})
	monte("Sparkles4", 2.5, {
		Texture = TEX.Star4Soft, Color = CS(BLANC),
		Lifetime = NumberRange.new(1.0, 1.8), Speed = NumberRange.new(0.6, 1.2),
		Size = NS({ { 0, 0 }, { 0.25, 0.26 }, { 0.6, 0.16 }, { 1, 0 } }), Transparency = apparition,
		RotSpeed = NumberRange.new(-40, 40),
	})
	monte("Rings", 1.0, {
		Texture = TEX.RingThin, Color = CS(BLANC),
		Lifetime = NumberRange.new(1.2, 1.8), Speed = NumberRange.new(0.4, 0.8),
		Size = NS({ { 0, 0.05 }, { 1, 0.22 } }), Transparency = NS({ { 0, 1 }, { 0.15, 0.2 }, { 1, 1 } }),
	})
	monte("Petals", 1.2, {
		Texture = TEX.Petals8x8, Color = CS(BLANC),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		FlipbookFramerate = NumberRange.new(0.001), FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1.6, 2.4), Speed = NumberRange.new(0.4, 0.9),
		Size = NS({ { 0, 0.1 }, { 0.3, 0.26 }, { 1, 0.18 } }), Transparency = NS({ { 0, 1 }, { 0.25, 0.35 }, { 0.7, 0.5 }, { 1, 1 } }),
		Rotation = NumberRange.new(-180, 180), RotSpeed = NumberRange.new(-60, 60),
	})
	monte("Glitter", 2.0, {
		Texture = TEX.Streak, Color = CS(OR_PALE, OR),
		Orientation = Enum.ParticleOrientation.VelocityParallel,
		Lifetime = NumberRange.new(0.9, 1.5), Speed = NumberRange.new(0.8, 1.5),
		Size = NS({ { 0, 0 }, { 0.3, 0.28 }, { 1, 0.1 } }), Transparency = apparition,
	})
	monte("Twinkle", 1.6, {
		Texture = TEX.Twinkle4x4, Color = CS(BLANC),
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		EmissionDirection = Enum.NormalId.Top,
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Lifetime = NumberRange.new(0.8), Speed = NumberRange.new(0.2, 0.4),
		Size = NS({ { 0, 1.6 }, { 1, 1.8 } }), Transparency = NS({ { 0, 0.2 }, { 1, 0.3 } }),
		Rotation = NumberRange.new(-20, 20),
	}, true)
	ranger(m)
end

-- 2. FX_Unbox_TierColumn : la rareté monte (essai 4 : Épique, flash violet). Colonne à la couleur de la rareté,
--    rayon en biais, 2 éclairs blancs, onde au sol, 10 étoiles.
do
	local m = modele("FX_Unbox_TierColumn", 1.2, "coup : la rareté montrée monte")
	colonne(m, "Column", PIED + Vector3.new(0, 28, 0), PIED, 1.2, 0.8, LAVANDE, LAVANDE_COEUR,
		{ largeur = 1.5 * 2, fade = 0.45, rarete = true })
	colonne(m, "SlantRay", PIED + Vector3.new(7, 26, 2), PIED, 0.4, 0.25, LAVANDE, LAVANDE_COEUR,
		{ largeur = 1.4 * 1.5, fade = 0.4, rarete = true })
	E.Eclairs(m, 2, BLANC)
	E.Etoiles(rafale(m), 10)
	E.Onde(sol(m), 1)
	ranger(m)
end

-- 3. FX_Unbox_RevealColumn : la révélation (essai 4 : or, Légendaire). Colonne d'or, deux rayons blancs fins en biais
--    (0,28 et 0,88 s après), 4 éclairs or, étoiles d'or, éclat or, éclat blanc, 14 paillettes, 12 étoiles, onde et
--    onde à rayons. Colonne d'or gardée à la largeur de l'essai 2 (essai 3 : à × 2, trait jaune quand la caméra est
--    proche).
do
	local m = modele("FX_Unbox_RevealColumn", 1.4, "coup : la révélation de l'objet")
	colonne(m, "Column", PIED + Vector3.new(0, 28, 0), PIED, 1.4, 1.0, OR, OR_PALE, { largeur = 1.2, fade = 0.6 })
	colonne(m, "ThinRay1", PIED + Vector3.new(-6, 26, 1), PIED, 0.18, 0.12, BLANC, nil, { fade = 0.3, delay = 0.283 })
	colonne(m, "ThinRay2", PIED + Vector3.new(5, 26, -1), PIED, 0.14, 0.1, BLANC, nil, { fade = 0.3, delay = 0.883 })
	E.Eclairs(m, 4, OR)
	local r = rafale(m)
	E.EtoilesOr(r, 1); E.EclatOr(r, 1); E.Eclat(r, 1); E.Paillettes(r, 14); E.Etoiles(r, 12)
	local g = sol(m)
	E.Onde(g, 1); E.OndeRayons(g, 1)
	ranger(m)
end

-- 4. FX_Unbox_WeightStep : une étape du compteur de poids sans flash (6 étoiles, 6 paillettes).
do
	local m = modele("FX_Unbox_WeightStep", 1.2, "coup : étape du poids (une sur deux)")
	local r = rafale(m)
	E.Etoiles(r, 6); E.Paillettes(r, 6)
	ranger(m)
end

-- 5. FX_Unbox_WeightFlash : une étape du poids avec flash (une sur deux) : 3 éclairs à la couleur de la ligne du
--    poids (attribut WeightColor), éclat or, 10 étoiles.
do
	local m = modele("FX_Unbox_WeightFlash", 1.2, "coup : étape du poids avec flash (une sur deux)")
	E.Eclairs(m, 3, Color3.fromHex("FFE45C"), "WeightColor")
	local r = rafale(m)
	E.EclatOr(r, 1); E.Etoiles(r, 10)
	ranger(m)
end

-- 6. FX_Unbox_WeightMilestone : le « bam » des paliers 100 et 1 000 kg, joué en plus de FX_Unbox_WeightFlash :
--    étoiles d'or, 30 paillettes, 10 étoiles, éclat blanc, onde et onde à rayons.
do
	local m = modele("FX_Unbox_WeightMilestone", 1.2, "coup : palier 100 ou 1 000 kg")
	local r = rafale(m)
	E.EtoilesOr(r, 1); E.Paillettes(r, 30); E.Etoiles(r, 10); E.Eclat(r, 1)
	local g = sol(m)
	E.Onde(g, 1); E.OndeRayons(g, 1)
	ranger(m)
end

-- 7. FX_Unbox_SideColumns : les colonnes rose-blanc de chaque côté (essai 4 : vers la 5e étape), 2 éclairs roses,
--    onde au sol.
do
	local m = modele("FX_Unbox_SideColumns", 1.0, "coup : accent des dernières étapes")
	local rose = Color3.fromHex("FFC6E4")
	colonne(m, "ColumnL", PIED + Vector3.new(-2.2, 28, 0), PIED + Vector3.new(-1.2, 0, 0), 2.4, 1.6, rose, nil, { largeur = 2, fade = 0.45 })
	colonne(m, "ColumnR", PIED + Vector3.new(2.2, 28, 0), PIED + Vector3.new(1.2, 0, 0), 2.4, 1.6, rose, nil, { largeur = 2, fade = 0.45 })
	E.Eclairs(m, 2, Color3.fromHex("FF5879"))
	E.Onde(sol(m), 1)
	ranger(m)
end

-- 8. FX_Unbox_SizeClass : la classe de taille tombe (COLOSSAL!) : 5 éclairs or, éclat blanc, étoiles d'or,
--    24 paillettes, 24 étoiles, onde ; très large colonne jaune 0,3 s après (0,9 s). Sans éclat or ni rayons d'onde
--    (essai 4 : sinon l'objet est noyé).
do
	local m = modele("FX_Unbox_SizeClass", 1.6, "coup : la classe de taille")
	colonne(m, "WideColumn", PIED + Vector3.new(0, 30, 0), PIED, 6.5, 4.0, Color3.fromHex("FFE45C"), BLANC,
		{ largeur = 1.2, fade = 0.9, delay = 0.3 })
	E.Eclairs(m, 5, OR)
	local r = rafale(m)
	E.Eclat(r, 1); E.EtoilesOr(r, 1); E.Paillettes(r, 24); E.Etoiles(r, 24)
	E.Onde(sol(m), 1)
	ranger(m)
end

-- 9. FX_Unbox_RadialGlow : plaque de lumière radiale (14 disques empilés, sans bord), reprise de la v4. Sert au disque
--    au sol, au halo derrière l'objet, au halo or entre les frappes et au cœur blanc de la fin. Le code la tourne
--    (face Front vers la caméra, ou à plat pour le sol), la dimensionne et règle l'opacité de chaque disque :
--    opacité voulue au centre o → BackgroundTransparency = (1 − o)^(1/14), o plafonné à 0,97 (attribut RingCount).
do
	local m = modele("FX_Unbox_RadialGlow", nil, "plaque : opacité réglée par le code")
	local p = piece(m, "Plate", Vector3.new(0, 1, 0), Vector3.new(4, 4, 0.05))
	local g = Instance.new("SurfaceGui")
	g.Name = "Glow"
	g.Face = Enum.NormalId.Front
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 50
	g.LightInfluence = 0
	g.Brightness = 1.3
	g.Parent = p
	local N = 14
	for i = 1, N do
		local f = Instance.new("Frame")
		f.Name = string.format("Ring_%02d", i)
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(0.5, 0.5)
		local r = (i / N) ^ 0.7
		f.Size = UDim2.fromScale(r, r)
		f.BorderSizePixel = 0
		f.BackgroundColor3 = BLANC
		f.BackgroundTransparency = 1
		f.ZIndex = N + 1 - i
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = f
		f.Parent = g
	end
	m:SetAttribute("RingCount", N)
	ranger(m)
end

for _, m in dossierFX:GetChildren() do
	if table.find(NOMS, m.Name) then
		for _, d in m:GetDescendants() do
			assert(not d:IsA("LuaSourceContainer") and not d:IsA("Highlight"), "script ou Highlight dans " .. m.Name)
		end
	end
end
return ("%d FX_ rangés dans Assets/FX : %s%s"):format(#construits, table.concat(construits, ", "),
	locales > 0 and (" ; ATTENTION, aperçu local : " .. locales .. " textures locales, visibles sur ce PC seulement") or "")
