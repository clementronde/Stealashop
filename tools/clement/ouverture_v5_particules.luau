--[[ VFX-005 v5 : essai d'effets en vrais émetteurs (ParticleEmitter et Beam), joués en temps réel.
Construit _PROTO_OUVERTURE_V4/FX_v5 dans le LAB, en Edit (barre de commande ou MCP).
Rejouable : détruit FX_v5 puis le refait. Aucun script laissé dans le jeu.
Valeurs relevées dans le LAB le 2026-12-10 après l'essai 1 filmé en Play (lot 4 compris).

Textures : copies locales dans le dossier content de Studio (rbxasset://textures/StealAShopFX/...).
- Kenney Particle Pack (CC0) : References/_Telechargements/2026-12-07_lot1/29_Kenney_Particle_Pack.
- LihFolk Asset Pack, VFX/Textures (statut shipped).
- v5/kb_* : Kronbits Particles (CC0), References/_Telechargements/2026-12-10_lot4/01_kronbits_particles
  (star_8, star_9, star_10, flare_13, flare_15, flare_24, impact_2, impact_8, impact_14, lines_1, lines_8,
  rounded_14, burst 21 et 23).
- v5/cj_* : Crisp Juice Free, 2026-12-10_lot4/02_crisp_juice, recoupées en 4 × 4 (16 images sur 256 px) :
  star_burst_gold, ring_shockwave_white, sparkle_twinkle_white_loop.
  Licence CC BY : crédit obligatoire « Crisp Juice Free by Anipixels »,
  https://github.com/Anipixels/crisp-juice-free (à mettre dans les crédits du jeu).
- v5/colonne_douce et v5/colonne_coeur : dégradés générés par nous (alpha gaussien horizontal).
Pour le vrai jeu, ces textures seront à publier au nom du groupe (rbxassetid à remplacer).

Le jeu de l'effet (minutage) est dans ouverture_v5_jouer.luau, lancé côté client pendant un Play.
Piège vu le 10/12 : une particule posée à plat (VelocityPerpendicular) qui naît dans une pièce qui
descend sous le sol est en partie cachée par le sol (arc au lieu d'un anneau). Onde et Sol ont donc
une pièce de 0,02 stud posée au-dessus du sol (y = 0,12 et 0,10).
]]

local PROTO = workspace:FindFirstChild("_PROTO_OUVERTURE_V4")
assert(PROTO, "_PROTO_OUVERTURE_V4 absent")
local old = PROTO:FindFirstChild("FX_v5")
if old then old:Destroy() end

local K = "rbxasset://textures/StealAShopFX/Kenney/"
local L = "rbxasset://textures/StealAShopFX/LihFolk/"
local V = "rbxasset://textures/StealAShopFX/v5/"
local CENTRE = Vector3.new(-118, 0.55, 6) -- pied de l'œuf
local S = 0.6 -- largeur de l'œuf aux premières étapes

local LAVANDE = Color3.fromHex("A98BF0")
local LAVANDE_COEUR = Color3.fromHex("E6DCFF")
local OR = Color3.fromHex("FFD45A")
local OR_PALE = Color3.fromHex("FFE9A8")
local BLANC = Color3.new(1, 1, 1)

local dossier = Instance.new("Folder")
dossier.Name = "FX_v5"

local function NS(points) -- {{t, v}, ...}
	local kp = {}
	for _, p in points do table.insert(kp, NumberSequenceKeypoint.new(p[1], p[2], p[3] or 0)) end
	return NumberSequence.new(kp)
end
local function CS(c0, c1) return ColorSequence.new(c0, c1 or c0) end

local function piece(nom, pos, taille)
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = taille or Vector3.new(0.2, 0.2, 0.2)
	p.Position = pos
	p.Parent = dossier
	return p
end

local function emetteur(parent, nom, props)
	local e = Instance.new("ParticleEmitter")
	e.Name = nom
	e.LightEmission = 1
	e.LightInfluence = 0
	e.Brightness = 2
	e.Rate = 0
	e.Enabled = false
	for k, v in props do e[k] = v end
	e.Parent = parent
	return e
end

-- 1. Particules qui montent lentement autour de l'œuf (5 à 12 visibles à la fois)
local montee = piece("Montee", CENTRE + Vector3.new(0, 0.2, 0), Vector3.new(2.4 * S * 1.6, 0.3, 2.4 * S * 1.6))
local apparition = NS({ { 0, 1 }, { 0.2, 0.1 }, { 0.7, 0.25 }, { 1, 1 } }) -- de rien à plein puis rien
local communs = {
	Shape = Enum.ParticleEmitterShape.Box,
	ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
	EmissionDirection = Enum.NormalId.Top,
	SpreadAngle = Vector2.new(12, 12),
	Acceleration = Vector3.new(0, 0.15, 0),
	Drag = 0.4,
}
local function avec(t)
	local r = table.clone(communs)
	for k, v in t do r[k] = v end
	return r
end
emetteur(montee, "DisquesFlous", avec({
	Texture = L .. "glow_soft.png", Color = CS(OR), Rate = 2.2,
	Lifetime = NumberRange.new(1.4, 2.2), Speed = NumberRange.new(0.5, 1.0),
	Size = NS({ { 0, 0.08 }, { 0.3, 0.24 }, { 1, 0.16 } }), Transparency = apparition,
}))
emetteur(montee, "Etincelles4", avec({
	Texture = V .. "kb_star4_doux.png", Color = CS(BLANC), Rate = 2.5,
	Lifetime = NumberRange.new(1.0, 1.8), Speed = NumberRange.new(0.6, 1.2),
	Size = NS({ { 0, 0 }, { 0.25, 0.26 }, { 0.6, 0.16 }, { 1, 0 } }), Transparency = apparition,
	RotSpeed = NumberRange.new(-40, 40),
}))
emetteur(montee, "Anneaux", avec({
	Texture = V .. "kb_anneau_fin.png", Color = CS(BLANC), Rate = 1.0,
	Lifetime = NumberRange.new(1.2, 1.8), Speed = NumberRange.new(0.4, 0.8),
	Size = NS({ { 0, 0.05 }, { 1, 0.22 } }), Transparency = NS({ { 0, 1 }, { 0.15, 0.2 }, { 1, 1 } }),
}))
emetteur(montee, "Petales", avec({
	Texture = L .. "flip_petals_8x8.png", Color = CS(BLANC), Rate = 1.2,
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	FlipbookFramerate = NumberRange.new(0.001), FlipbookStartRandom = true,
	Lifetime = NumberRange.new(1.6, 2.4), Speed = NumberRange.new(0.4, 0.9),
	Size = NS({ { 0, 0.1 }, { 0.3, 0.26 }, { 1, 0.18 } }), Transparency = NS({ { 0, 1 }, { 0.25, 0.35 }, { 0.7, 0.5 }, { 1, 1 } }),
	Rotation = NumberRange.new(-180, 180), RotSpeed = NumberRange.new(-60, 60),
}))
emetteur(montee, "Paillettes", avec({
	Texture = V .. "kb_trait_1.png", Color = CS(OR_PALE, OR), Rate = 2.0,
	Orientation = Enum.ParticleOrientation.VelocityParallel,
	Lifetime = NumberRange.new(0.9, 1.5), Speed = NumberRange.new(0.8, 1.5),
	Size = NS({ { 0, 0 }, { 0.3, 0.28 }, { 1, 0.1 } }), Transparency = apparition,
}))
emetteur(montee, "Scintille", {
	Texture = V .. "cj_scintille_4x4.png", Color = CS(BLANC), Rate = 1.6,
	Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
	EmissionDirection = Enum.NormalId.Top,
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Lifetime = NumberRange.new(0.8), Speed = NumberRange.new(0.2, 0.4),
	Size = NS({ { 0, 1.6 }, { 1, 1.8 } }), Transparency = NS({ { 0, 0.2 }, { 1, 0.3 } }),
	Rotation = NumberRange.new(-20, 20),
})

-- 2. Halo doux autour de l'œuf et disque lumineux au sol
local coeur = piece("Coeur", CENTRE + Vector3.new(0, 0.36, 0))
emetteur(coeur, "Halo", {
	Texture = L .. "glow_soft.png", Color = CS(BLANC), Rate = 4, LockedToPart = true,
	Lifetime = NumberRange.new(1.0), Speed = NumberRange.new(0),
	Size = NS({ { 0, 3.5 * S * 0.8 }, { 1, 3.5 * S } }), Transparency = NS({ { 0, 1 }, { 0.4, 0.9 }, { 1, 1 } }),
	Brightness = 0.6,
})
local sol = piece("Sol", Vector3.new(CENTRE.X, 0.1, CENTRE.Z), Vector3.new(0.02, 0.02, 0.02))
emetteur(sol, "DisqueSol", {
	Texture = L .. "glow_soft.png", Color = CS(BLANC), Rate = 3, LockedToPart = true,
	EmissionDirection = Enum.NormalId.Top, Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
	Lifetime = NumberRange.new(1.0), Speed = NumberRange.new(0.001),
	Size = NS({ { 0, 2.3 * S }, { 1, 2.5 * S } }), Transparency = NS({ { 0, 1 }, { 0.4, 0.55 }, { 1, 1 } }),
})

-- 3. Rafales des flashes : étoiles, paillettes, éclats, étoiles d'or, éclairs autocollants, onde au sol
local rafale = piece("Rafale", CENTRE + Vector3.new(0, 0.4, 0))
emetteur(rafale, "Etoiles", {
	Texture = V .. "kb_star4_fin.png", Color = CS(BLANC),
	Shape = Enum.ParticleEmitterShape.Sphere, SpreadAngle = Vector2.new(180, 180),
	Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(2.0, 4.0), Drag = 3,
	Acceleration = Vector3.new(0, 0.6, 0),
	Size = NS({ { 0, 0 }, { 0.12, 0.34 }, { 1, 0 } }), Transparency = NS({ { 0, 0 }, { 0.7, 0.2 }, { 1, 1 } }),
	RotSpeed = NumberRange.new(-90, 90),
})
emetteur(rafale, "PaillettesRafale", {
	Texture = L .. "spark_streak.png", Color = CS(OR_PALE, OR),
	Orientation = Enum.ParticleOrientation.VelocityParallel,
	SpreadAngle = Vector2.new(180, 180),
	Lifetime = NumberRange.new(0.35, 0.6), Speed = NumberRange.new(4, 7), Drag = 4,
	Size = NS({ { 0, 0.32 }, { 1, 0.05 } }), Transparency = NS({ { 0, 0 }, { 1, 1 } }),
})
emetteur(rafale, "Eclat", {
	Texture = V .. "kb_flare_grand.png", Color = CS(BLANC), LockedToPart = true,
	Lifetime = NumberRange.new(0.22), Speed = NumberRange.new(0),
	Size = NS({ { 0, 0.8 }, { 0.25, 2.6 }, { 1, 3.0 } }), Transparency = NS({ { 0, 0 }, { 1, 1 } }),
	Brightness = 3,
})
emetteur(rafale, "EtoilesOr", {
	Texture = V .. "cj_etoiles_or_4x4.png", Color = CS(BLANC), LockedToPart = true,
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Lifetime = NumberRange.new(0.6), Speed = NumberRange.new(0),
	Size = NS({ { 0, 2.6 }, { 1, 3.0 } }), Transparency = NS({ { 0, 0 }, { 0.8, 0 }, { 1, 1 } }),
	Brightness = 1.5, LightEmission = 0.4,
})
emetteur(rafale, "EclatOr", {
	Texture = V .. "kb_eclat_or_21.png", Color = CS(BLANC), LockedToPart = true,
	Lifetime = NumberRange.new(0.3), Speed = NumberRange.new(0),
	Size = NS({ { 0, 0.6 }, { 0.4, 2.2 }, { 1, 2.6 } }), Transparency = NS({ { 0, 0 }, { 0.5, 0.2 }, { 1, 1 } }),
	Rotation = NumberRange.new(0, 360),
})
-- éclairs autocollants : 2 à 4 par flash, 0,2 à 0,3 s, nés dans un volume serré autour de l'œuf
local eclairs = piece("Eclairs", CENTRE + Vector3.new(0, 0.5, 0), Vector3.new(1.4, 0.8, 0.3))
for nom, tex in { Eclairs = "spark_05.png", Eclairs2 = "spark_06.png" } do
	emetteur(eclairs, nom, {
		Texture = K .. tex, Color = CS(BLANC),
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		Lifetime = nom == "Eclairs" and NumberRange.new(0.22, 0.3) or NumberRange.new(0.2, 0.28),
		Speed = NumberRange.new(0),
		Size = NS({ { 0, 0.38 }, { 1, 0.48 } }), Transparency = NS({ { 0, 0 }, { 0.6, 0 }, { 1, 1 } }),
		Rotation = NumberRange.new(-25, 25), Brightness = 3,
	})
end
local onde = piece("Onde", Vector3.new(CENTRE.X, 0.12, CENTRE.Z), Vector3.new(0.02, 0.02, 0.02))
emetteur(onde, "Onde", {
	Texture = V .. "cj_onde_4x4.png", Color = CS(BLANC), LockedToPart = true,
	EmissionDirection = Enum.NormalId.Top, Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Lifetime = NumberRange.new(0.5), Speed = NumberRange.new(0.001),
	Size = NS({ { 0, 3.4 }, { 1, 3.4 } }), Transparency = NS({ { 0, 0.1 }, { 1, 0.2 } }),
})
emetteur(onde, "OndeRayons", {
	Texture = V .. "kb_onde_rayons.png", Color = CS(BLANC), LockedToPart = true,
	EmissionDirection = Enum.NormalId.Top, Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
	Lifetime = NumberRange.new(0.35), Speed = NumberRange.new(0.001),
	Size = NS({ { 0, 0.5 }, { 1, 2.8 } }), Transparency = NS({ { 0, 0.2 }, { 1, 1 } }),
})

-- 4. Colonnes de lumière : Beams face caméra, deux couches.
--    Enveloppe : bord gaussien large, LightEmission 0,25 (sinon la couleur blanchit sur le ciel clair).
--    Cœur : trait fin, LightEmission 1. Transparence pilotée au jeu (attribut TransparenceBase) :
--    apparition en une image, effacement en 0,3 à 0,5 s, toujours fondue vers le haut.
local function colonne(nom, haut, bas, largeurHaut, largeurBas, couleur, couleurCoeur)
	local ancre = piece(nom, bas)
	local a0 = Instance.new("Attachment"); a0.Name = nom .. "_Haut"; a0.Parent = ancre; a0.WorldPosition = haut
	local a1 = Instance.new("Attachment"); a1.Name = nom .. "_Bas"; a1.Parent = ancre; a1.WorldPosition = bas
	local function couche(n, tex, w0, w1, c, emission, base)
		local b = Instance.new("Beam")
		b.Name = n
		b.Attachment0 = a0; b.Attachment1 = a1
		b.Texture = V .. tex
		b.TextureMode = Enum.TextureMode.Stretch
		b.FaceCamera = true
		b.LightEmission = emission; b.LightInfluence = 0; b.Brightness = 1
		b.Width0 = w0; b.Width1 = w1
		b.Segments = 12
		b.Color = CS(c)
		b.Transparency = NumberSequence.new(1)
		b:SetAttribute("TransparenceBase", base) -- transparence à pleine visibilité, lue par le jeu
		b.Parent = ancre
	end
	couche("Enveloppe", "colonne_douce.png", largeurHaut * 3.96, largeurBas * 3.52, couleur, 0.25, 0.3)
	couche("CoeurCol", "colonne_coeur.png", largeurHaut * 0.7, largeurBas * 0.63, couleurCoeur or BLANC, 1, 0.25)
	return ancre
end
local pied = CENTRE + Vector3.new(0, 0.1, 0)
colonne("ColLavande", pied + Vector3.new(0, 28, 0), pied, 1.2, 0.8, LAVANDE, LAVANDE_COEUR)
colonne("RayonBiaisLavande", pied + Vector3.new(7, 26, 2), pied, 0.4, 0.25, LAVANDE, LAVANDE_COEUR)
colonne("ColOr", pied + Vector3.new(0, 28, 0), pied, 1.4, 1.0, OR, OR_PALE)
colonne("RayonFin1", pied + Vector3.new(-6, 26, 1), pied, 0.18, 0.12, BLANC)
colonne("RayonFin2", pied + Vector3.new(5, 26, -1), pied, 0.14, 0.1, BLANC)
colonne("ColRoseG", pied + Vector3.new(-2.2, 28, 0), pied + Vector3.new(-1.2, 0, 0), 2.4, 1.6, Color3.fromHex("FFC6E4"))
colonne("ColRoseD", pied + Vector3.new(2.2, 28, 0), pied + Vector3.new(1.2, 0, 0), 2.4, 1.6, Color3.fromHex("FFC6E4"))
colonne("ColFinale", pied + Vector3.new(0, 30, 0), pied, 6.5, 4.0, Color3.fromHex("FFE45C"), BLANC)

dossier.Parent = PROTO
return "FX_v5 construit : " .. #dossier:GetDescendants() .. " objets"
