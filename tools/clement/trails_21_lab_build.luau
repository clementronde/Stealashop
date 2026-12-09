--!nocheck
-- VFX-002 étape 3 (chef VFX, 2026-12-09) : les 21 trails, un par rang d'arme, dans le LAB seulement.
-- Rejouable : sauvegarde les 5 trails d'avant (une fois), garde Poussiere, Turbo et Comete (Comete sans sa
-- lueur HeadGlow au torse, accord du Chef), refait Vent et Hyperespace (choix de Clément du 09/12) et
-- construit les 16 nouveaux dans ReplicatedStorage/Assets/FX/Trails. Aucun script dans les modèles.
-- Règle de Clément (09/12) : « Ce sont des trails, juste des éléments derrière le personnage lors de la
-- course » : tout part derrière (+Z), rien sur le perso, et le code coupe les particules à l'arrêt.
-- v2 (09/12, retour du Chef : « lames plates ») : sillage au ras du sol, depuis les pieds et les hanches,
-- particules et volume d'abord, rubans texturés aux pieds (ils ondulent avec la foulée), textures validées des
-- anciennes auras (flammes animées de Feu, éclairs d'Éclair et de Foudre, galaxie, plumes d'Ange).
-- Usage : coller dans la barre de commande du LAB, puis _G.TR21_CONSTRUIRE(), _G.TR21_APERCU() et, pour voir un
-- trail en course, _G.TR21_COURSE(r) puis screen_capture (caméra actuelle) ; _G.TR21_STOP() à la fin.

local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")

local APERCU_VITESSE = 30 -- studs/s, vitesse de course prise pour l'aperçu
local APERCU_ORIGINE = Vector3.new(4000, 200, 4000)
local BACKUP = "2026-12-09_Trails21"

local TEX = {
	Drip = "rbxassetid://139827032010850",
	Confetti = "rbxassetid://116795364510621",
	Bubble = "rbxassetid://110755074296243",
	Coins = "rbxassetid://93580691646372",
	CashStream = "rbxassetid://92032257547341",
	Dust = "rbxassetid://123137503028293",
	WindA = "rbxassetid://125283151882051",
	WindB = "rbxassetid://113083314207224",
	RunToxic = "rbxassetid://111399079580836",
	RunCandy = "rbxassetid://75741623485457",
	Leaves = "rbxassetid://17000888013",
	Puff = "rbxassetid://77605049065513",
	Snow = "rbxassetid://139077482189563",
	Comet = "rbxassetid://127285158778689",
	StepGlint = "rbxassetid://131021212965898",
	Sparkle = "rbxassetid://98471192881940",
	Bolt = "rbxassetid://133857674116862",
	Sparks = "rbxassetid://109836870688610",
	FlameCore = "rbxassetid://131510413731725",
	Ember = "rbxassetid://73699924686725",
	Smoke = "rbxassetid://89289805931242",
	Streaks = "rbxassetid://17006181290",
	Stars = "rbxassetid://11989899750",
	Stars2 = "rbxassetid://128771679117306",
	Galaxy = "rbxassetid://81850914175452",
	Reactor = "rbxassetid://123304181369029",
	Feather = "rbxassetid://132507699353884",
	Distort = "rbxassetid://122381863731356",
	Square = "rbxasset://textures/particles/SquareParticle.png",
	SmokeDds = "rbxasset://textures/particles/smoke_main.dds",
}

local C = Color3.fromRGB
local function NS(pts)
	local k = {}
	for _, p in pts do
		table.insert(k, NumberSequenceKeypoint.new(p[1], p[2], p[3] or 0))
	end
	return NumberSequence.new(k)
end
local function CS(...)
	local cols = { ... }
	if #cols == 1 then
		return ColorSequence.new(cols[1])
	end
	local k = {}
	for i, c in cols do
		table.insert(k, ColorSequenceKeypoint.new((i - 1) / (#cols - 1), c))
	end
	return ColorSequence.new(k)
end
local function NR(a, b)
	return NumberRange.new(a, b or a)
end

-- Ruban : transparence 1 contre le corps, presque opaque au milieu, 1 au bout (skill aura-vfx, trails).
local TR_RUBAN = NS({ { 0, 1 }, { 0.1, 0.15 }, { 0.65, 0.35 }, { 1, 1 } })
local TR_OPAQUE = NS({ { 0, 1 }, { 0.08, 0.05 }, { 0.7, 0.15 }, { 1, 1 } })
local WS_RUBAN = NS({ { 0, 0.6 }, { 0.3, 1 }, { 1, 0.3 } })

-- Pièces R15 du gabarit (mannequin standard, HumanoidRootPart à y = 3, comme FX_Trail_Hyperespace).
local PIECES = {
	HumanoidRootPart = { Vector3.new(2, 2, 1), Vector3.new(0, 3, 0) },
	UpperTorso = { Vector3.new(1.943, 1.698, 1.004), Vector3.new(0, 3.2496, 0) },
	Head = { Vector3.new(1.159, 1.182, 1.161), Vector3.new(0, 4.674, 0) },
	LeftHand = { Vector3.new(0.984, 0.316, 1.028), Vector3.new(-1.472, 2.135, 0) },
	RightHand = { Vector3.new(0.984, 0.316, 1.028), Vector3.new(1.472, 2.135, 0) },
	LeftFoot = { Vector3.new(1.009, 0.312, 1.001), Vector3.new(-0.498, -0.036, 0) },
	RightFoot = { Vector3.new(1.009, 0.312, 1.001), Vector3.new(0.498, -0.036, 0) },
}

local function newModel(name)
	local m = Instance.new("Model")
	m.Name = name
	for pname, d in PIECES do
		local p = Instance.new("Part")
		p.Name = pname
		p.Size = d[1]
		p.CFrame = CFrame.new(d[2])
		p.Transparency = 1
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Parent = m
	end
	m.PrimaryPart = m.HumanoidRootPart
	return m
end

local function att(m, part, name, pos)
	local p = m[part]
	local a = p:FindFirstChild(name)
	if not a then
		a = Instance.new("Attachment")
		a.Name = name
		a.Position = pos
		a.Parent = p
	end
	return a
end

-- Ruban (Trail natif) entre deux Attachments de la même pièce ; o.haut et o.bas en position locale.
local function ruban(m, part, name, haut, bas, o)
	local a0 = att(m, part, name .. "_Haut", haut)
	local a1 = att(m, part, name .. "_Bas", bas)
	local t = Instance.new("Trail")
	t.Name = name
	t.Attachment0 = a0
	t.Attachment1 = a1
	t.Color = o.color
	t.Transparency = o.trans or TR_RUBAN
	t.WidthScale = o.width or WS_RUBAN
	t.Lifetime = o.life
	t.LightEmission = o.le or 0
	t.LightInfluence = o.li or (1 - (o.le or 0))
	t.Brightness = o.br or 1
	t.FaceCamera = o.fc ~= false
	t.Texture = o.tex or ""
	t.TextureMode = o.mode or Enum.TextureMode.Stretch
	t.TextureLength = o.tl or 1
	t.MinLength = 0.05
	t.Parent = a0
	return t
end

-- Émetteur laissé derrière (LockedToPart faux, vitesse faible : les particules restent où le perso est passé).
local function emet(m, part, attName, pos, name, o)
	local a = att(m, part, attName, pos)
	local e = Instance.new("ParticleEmitter")
	e.Name = name
	e.Texture = o.tex
	e.Color = o.color
	e.Size = o.size
	e.Transparency = o.trans or NS({ { 0, 0 }, { 0.75, 0.2 }, { 1, 1 } })
	e.Lifetime = o.life
	e.Rate = o.rate
	e.Speed = o.speed or NR(0.5, 1)
	e.EmissionDirection = o.dir or Enum.NormalId.Top
	e.SpreadAngle = o.spread or Vector2.new(30, 30)
	e.Acceleration = o.accel or Vector3.zero
	e.Drag = o.drag or 0
	e.Rotation = o.rot or NR(0, 360)
	e.RotSpeed = o.rotspeed or NR(0, 0)
	e.LightEmission = o.le or 0
	e.LightInfluence = o.li or (1 - (o.le or 0))
	e.Brightness = o.br or 1
	e.Orientation = o.orient or Enum.ParticleOrientation.FacingCamera
	e.Squash = o.squash or NS({ { 0, 0 }, { 1, 0 } })
	e.ZOffset = o.z or 0
	e.LockedToPart = false
	e.Parent = a
	return e
end

-- Copie d'un émetteur validé d'une ancienne aura (Assets/FX/Auras, gardées malgré le retrait des auras, L-645)
-- ou d'un autre effet du jeu (Assets/FX) :
-- planches animées, réglages de flipbook et de lumière conservés ; o change les propriétés voulues.
local function copie(m, part, attName, pos, srcModel, srcName, name, o)
	local src
	-- modèle d'aura (Assets/FX/Auras) ou autre effet validé (Assets/FX, pas les Decals homonymes)
	local modele = RS.Assets.FX.Auras:FindFirstChild(srcModel)
	if not modele then
		for _, c in RS.Assets.FX:GetChildren() do
			if c.Name == srcModel and not c:IsA("Decal") then
				modele = c
			end
		end
	end
	for _, d in modele:GetDescendants() do
		if d:IsA("ParticleEmitter") and d.Name == srcName then
			src = d
			break
		end
	end
	assert(src, "émetteur introuvable : " .. srcModel .. "/" .. srcName)
	local a = att(m, part, attName, pos)
	local e = src:Clone()
	for k in e:GetAttributes() do
		e:SetAttribute(k, nil)
	end
	for _, tag in e:GetTags() do
		e:RemoveTag(tag)
	end
	e.Name = name
	e.LockedToPart = false
	e.Enabled = true
	for k, v in o do
		e[k] = v
	end
	e.Parent = a
	return e
end

-- Hauteurs utiles, en local du HumanoidRootPart (sol du mannequin à y = -3,04).
local Z = 0.5 -- dans le dos
local function hrp(y)
	return Vector3.new(0, y, Z)
end

local SPECS = {} -- [rang] = { nom, multiplicateur affiché, fonction de construction ou "garde" }

SPECS[1] = { "Sueur", "×1,5", function(m)
	-- v2 : gouttes à hauteur de hanche (jamais du torse), qui tombent au sol
	emet(m, "HumanoidRootPart", "Sueur", hrp(-0.8), "Gouttes", {
		-- Puff teinté : Drip et Bubble sont verts de base et donnent du « slime » (vu le 09/12)
		tex = TEX.Puff, color = CS(C(110, 190, 255)), size = NS({ { 0, 0.5 }, { 1, 0.28 } }),
		life = NR(0.5, 0.7), rate = 22, speed = NR(5, 8), spread = Vector2.new(35, 35),
		accel = Vector3.new(0, -35, 0), le = 0.15,
	})
	-- petites éclaboussures à chaque pas
	for _, pied in { "LeftFoot", "RightFoot" } do
		emet(m, pied, "Eclabousse", Vector3.new(0, 0, 0.3), "Eclabousse", {
			tex = TEX.Puff, color = CS(C(150, 215, 255)), size = NS({ { 0, 0.28 }, { 1, 0.12 } }),
			life = NR(0.35, 0.5), rate = 10, speed = NR(3, 5), spread = Vector2.new(50, 50),
			accel = Vector3.new(0, -35, 0), le = 0.2,
		})
	end
end }
SPECS[2] = { "Poussiere", "×2", "garde" }
SPECS[3] = { "Confettis", "×2,2", function(m)
	local couleurs = { Rouge = C(255, 70, 90), Jaune = C(255, 215, 50), Bleu = C(60, 170, 255), Vert = C(90, 230, 110) }
	for _, pied in { "LeftFoot", "RightFoot" } do
		for nomCouleur, col in couleurs do
			emet(m, pied, "Confettis", Vector3.new(0, 0, 0.3), "Papiers" .. nomCouleur, {
				tex = TEX.Confetti, color = CS(col), size = NS({ { 0, 0.5 }, { 1, 0.4 } }),
				life = NR(0.9, 1.3), rate = 5, speed = NR(4, 6), spread = Vector2.new(40, 40),
				accel = Vector3.new(0, -12, 0), drag = 1.5, rotspeed = NR(-300, 300), le = 0.15,
			})
		end
	end
end }
SPECS[4] = { "Ecume", "×2,3", function(m)
	-- Retouche du 09/12 (Chef) : vague cyan large au sol (fumée non additive, sinon elle blanchit sur sol clair),
	-- grosses bouffées d'écume blanches devant, bulles, rubans cyan opaques aux pieds.
	for _, pied in { "LeftFoot", "RightFoot" } do
		ruban(m, pied, "Vague", Vector3.new(0, 0.7, 0.3), Vector3.new(0, -0.05, 0.3), {
			color = CS(C(40, 210, 235), C(10, 140, 210)), life = 0.55, tex = TEX.WindA,
			mode = Enum.TextureMode.Wrap, tl = 3, le = 0.15, br = 1.3, trans = TR_OPAQUE,
		})
		emet(m, pied, "Ecume", Vector3.new(0, 0, 0.3), "Gouttes", {
			tex = TEX.Puff, color = CS(C(225, 250, 255)), size = NS({ { 0, 0.32 }, { 1, 0.15 } }),
			life = NR(0.4, 0.6), rate = 10, speed = NR(4, 6), spread = Vector2.new(40, 40),
			accel = Vector3.new(0, -30, 0), le = 0.2,
		})
	end
	emet(m, "HumanoidRootPart", "Vague", hrp(-2.3), "Eau", {
		tex = TEX.SmokeDds, color = CS(C(40, 200, 230), C(15, 130, 200)), size = NS({ { 0, 1.6 }, { 1, 2.6 } }),
		trans = NS({ { 0, 0.15 }, { 0.7, 0.35 }, { 1, 1 } }), life = NR(0.55, 0.75), rate = 30,
		speed = NR(0.3, 0.8), spread = Vector2.new(80, 80), le = 0.1, li = 0.6, z = -0.5,
	})
	emet(m, "HumanoidRootPart", "Mousse", hrp(-2.0), "Mousse", {
		tex = TEX.SmokeDds, color = CS(Color3.new(1, 1, 1), C(220, 245, 255)), size = NS({ { 0, 0.9 }, { 1, 1.5 } }),
		trans = NS({ { 0, 0.05 }, { 0.6, 0.25 }, { 1, 1 } }), life = NR(0.5, 0.8), rate = 24,
		speed = NR(0.5, 1.5), spread = Vector2.new(80, 80), accel = Vector3.new(0, 1, 0), le = 0.25, li = 0.4, z = 0.3,
	})
	emet(m, "HumanoidRootPart", "Vague", hrp(-2.2), "Bulles", {
		tex = TEX.Puff, color = CS(C(230, 250, 255)), size = NS({ { 0, 0.3 }, { 1, 0.4 } }),
		trans = NS({ { 0, 0.1 }, { 0.8, 0.3 }, { 1, 1 } }), life = NR(0.6, 0.9), rate = 16,
		speed = NR(2, 4), spread = Vector2.new(60, 60), accel = Vector3.new(0, 3, 0), le = 0.5, z = 0.5,
	})
end }
SPECS[5] = { "Encre", "×2,5", function(m)
	for _, pied in { "LeftFoot", "RightFoot" } do
		ruban(m, pied, "Vague", Vector3.new(0, 0.55, 0.3), Vector3.new(0, -0.05, 0.3), {
			color = CS(C(160, 90, 255), C(60, 25, 130)), life = 0.45, tex = TEX.WindB,
			mode = Enum.TextureMode.Wrap, tl = 3, le = 0.25,
		})
		emet(m, pied, "Encre", Vector3.new(0, 0, 0.3), "Gouttes", {
			tex = TEX.Puff, color = CS(C(130, 60, 230), C(40, 20, 80)), size = NS({ { 0, 0.45 }, { 1, 0.25 } }),
			life = NR(0.5, 0.7), rate = 14, speed = NR(5, 8), spread = Vector2.new(45, 45),
			accel = Vector3.new(0, -40, 0), le = 0,
		})
	end
	emet(m, "HumanoidRootPart", "Nappe", hrp(-2.5), "Nappe", {
		tex = TEX.Puff, color = CS(C(95, 35, 170), C(35, 12, 70)), size = NS({ { 0, 1.1 }, { 1, 1.6 } }),
		trans = NS({ { 0, 0.05 }, { 0.6, 0.2 }, { 1, 1 } }), life = NR(0.45, 0.7), rate = 40,
		speed = NR(0.5, 1), spread = Vector2.new(90, 90), le = 0, li = 0,
	})
	emet(m, "HumanoidRootPart", "Sol", hrp(-2.95), "Flaques", {
		tex = TEX.Puff, color = CS(C(30, 12, 60)), size = NS({ { 0, 1.4 }, { 1, 2 } }),
		trans = NS({ { 0, 0.2 }, { 0.7, 0.4 }, { 1, 1 } }), life = NR(1), rate = 6, speed = NR(0.01),
		spread = Vector2.zero, orient = Enum.ParticleOrientation.VelocityPerpendicular, le = 0, li = 0,
	})
end }
SPECS[6] = { "Pieces", "×2,6", function(m)
	for _, pied in { "LeftFoot", "RightFoot" } do
		emet(m, pied, "Pieces", Vector3.new(0, 0, 0.3), "Pieces", {
			tex = TEX.Coins, color = CS(Color3.new(1, 1, 1)), size = NS({ { 0, 0.55 }, { 1, 0.5 } }),
			life = NR(0.5, 0.7), rate = 6, speed = NR(5, 8), spread = Vector2.new(40, 40),
			accel = Vector3.new(0, -35, 0), rotspeed = NR(-300, 300), le = 0.1,
		})
	end
	emet(m, "HumanoidRootPart", "Sol", hrp(-2.75), "PiecesSol", {
		tex = TEX.Coins, color = CS(Color3.new(1, 1, 1)), size = NS({ { 0, 0.5 }, { 1, 0.45 } }),
		trans = NS({ { 0, 0 }, { 0.75, 0.1 }, { 1, 1 } }), life = NR(0.7, 0.9), rate = 8, speed = NR(0.01),
		spread = Vector2.new(60, 0), le = 0.1,
	})
	emet(m, "HumanoidRootPart", "Lueur", hrp(-2.5), "Lueur", {
		tex = TEX.Puff, color = CS(C(255, 205, 70), C(255, 160, 40)), size = NS({ { 0, 1.4 }, { 1, 2.4 } }),
		trans = NS({ { 0, 0.55 }, { 1, 1 } }), life = NR(0.4, 0.6), rate = 22, speed = NR(0.3, 0.8), le = 0.6,
	})
	emet(m, "HumanoidRootPart", "Lueur", hrp(-2.5), "Eclats", {
		tex = TEX.Sparkle, color = CS(C(255, 230, 120)), size = NS({ { 0, 0.35 }, { 1, 0 } }),
		life = NR(0.4, 0.7), rate = 10, speed = NR(1, 3), spread = Vector2.new(70, 70), le = 1,
	})
end }
SPECS[7] = { "Sable", "×2,8", function(m)
	for _, pied in { "LeftFoot", "RightFoot" } do
		ruban(m, pied, "Tourbillon", Vector3.new(0, 0.7, 0.3), Vector3.new(0, -0.05, 0.3), {
			color = CS(C(245, 215, 140), C(195, 145, 70)), life = 0.45, tex = TEX.WindB,
			mode = Enum.TextureMode.Wrap, tl = 3, le = 0.1, br = 1.2,
		})
		copie(m, pied, "Sable", Vector3.new(0, 0, 0.3), "FX_Unbox_Hit", "Dust", "Nuage", {
			Color = CS(C(225, 185, 115)), Size = NS({ { 0, 0.6 }, { 1, 2 } }), Rate = 12,
			Lifetime = NR(0.6, 0.9), Speed = NR(1, 2), SpreadAngle = Vector2.new(60, 60),
		})
		emet(m, pied, "Sable", Vector3.new(0, 0, 0.3), "Mottes", {
			tex = TEX.Puff, color = CS(C(205, 160, 95)), size = NS({ { 0, 0.4 }, { 1, 0.25 } }),
			life = NR(0.4, 0.6), rate = 8, speed = NR(4, 6), spread = Vector2.new(40, 40),
			accel = Vector3.new(0, -35, 0), le = 0,
		})
	end
end }
SPECS[8] = { "Vent", "×3", function(m)
	-- Souffles verts (LightEmission bas, sinon blancs sur sol clair) et vraies feuilles : plume de l'aura Angel teintée vert.
	for _, pied in { "LeftFoot", "RightFoot" } do
		ruban(m, pied, "Souffle", Vector3.new(0, 0.65, 0.3), Vector3.new(0, -0.05, 0.3), {
			color = CS(C(110, 240, 180), C(30, 190, 140)), life = 0.55, tex = TEX.WindA,
			mode = Enum.TextureMode.Wrap, tl = 4, le = 0.3, br = 2,
		})
	end
	ruban(m, "HumanoidRootPart", "Volute", hrp(-1), hrp(-1.9), {
		color = CS(C(140, 245, 200), C(40, 200, 160)), life = 0.5, tex = TEX.WindB,
		mode = Enum.TextureMode.Wrap, tl = 5, le = 0.3, br = 1.8,
	})
	copie(m, "HumanoidRootPart", "Feuilles", hrp(-1.8), "FX_Aura_Angel", "Feather", "Feuilles", {
		Color = CS(C(90, 200, 60), C(150, 230, 80)), Size = NS({ { 0, 0.55 }, { 1, 0.5 } }), Rate = 14,
		Lifetime = NR(0.8, 1.2), Speed = NR(2, 4), SpreadAngle = Vector2.new(80, 80),
		Acceleration = Vector3.new(0, -3, 0), Drag = 1, RotSpeed = NR(-250, 250), LightEmission = 0.1, LightInfluence = 0.8,
	})
	emet(m, "HumanoidRootPart", "Feuilles", hrp(-1.8), "Souffle", {
		tex = TEX.SmokeDds, color = CS(C(150, 240, 200)), size = NS({ { 0, 0.8 }, { 1, 1.6 } }),
		trans = NS({ { 0, 0.5 }, { 1, 1 } }), life = NR(0.4, 0.7), rate = 10, le = 0.2,
	})
end }
SPECS[9] = { "Neige", "×3,3", function(m)
	for _, pied in { "LeftFoot", "RightFoot" } do
		ruban(m, pied, "Givre", Vector3.new(0, 0.6, 0.3), Vector3.new(0, -0.05, 0.3), {
			color = CS(Color3.new(1, 1, 1), C(120, 190, 255)), life = 0.55, tex = TEX.WindA,
			mode = Enum.TextureMode.Wrap, tl = 4, le = 0.4, br = 1.5,
		})
		emet(m, pied, "Glace", Vector3.new(0, 0, 0.3), "Glacons", {
			tex = TEX.Square, color = CS(C(200, 235, 255)), size = NS({ { 0, 0.3 }, { 1, 0.2 } }),
			life = NR(0.4, 0.6), rate = 6, speed = NR(4, 6), spread = Vector2.new(40, 40),
			accel = Vector3.new(0, -35, 0), rotspeed = NR(-200, 200), le = 0.4,
		})
	end
	emet(m, "HumanoidRootPart", "Flocons", hrp(-1.5), "Flocons", {
		tex = TEX.Snow, color = CS(Color3.new(1, 1, 1)), size = NS({ { 0, 0.75 }, { 1, 0.55 } }),
		life = NR(1, 1.4), rate = 16, speed = NR(1, 3), spread = Vector2.new(90, 90),
		accel = Vector3.new(0, -3, 0), drag = 1, rotspeed = NR(-90, 90), le = 0.4,
	})
	emet(m, "HumanoidRootPart", "Poudreuse", hrp(-2.6), "Poudreuse", {
		tex = TEX.Puff, color = CS(C(235, 245, 255)), size = NS({ { 0, 0.9 }, { 1, 1.6 } }),
		trans = NS({ { 0, 0.3 }, { 1, 1 } }), life = NR(0.5, 0.8), rate = 20, speed = NR(0.5, 1), le = 0.2,
	})
end }
SPECS[10] = { "Empreintes", "×3,7", function(m)
	for _, pied in { "LeftFoot", "RightFoot" } do
		ruban(m, pied, "Lueur", Vector3.new(0, 0.45, 0.3), Vector3.new(0, -0.05, 0.3), {
			color = CS(C(160, 255, 170), C(60, 220, 100)), life = 0.5, tex = TEX.WindA,
			mode = Enum.TextureMode.Wrap, tl = 4, le = 0.7, br = 1.5,
		})
		local pos = Vector3.new(0, -0.14, 0.1)
		local plat = Enum.ParticleOrientation.VelocityPerpendicular
		-- Image de pied à publier (tools/clement/publier_empreintes_trail.ps1) ; en attendant, un ovale.
		emet(m, pied, "Empreinte", pos, "Empreinte", {
			tex = TEX.Puff, color = CS(C(90, 255, 120)), size = NS({ { 0, 0.55 }, { 1, 0.5 } }),
			trans = NS({ { 0, 0.1 }, { 0.7, 0.3 }, { 1, 1 } }), life = NR(1.6), rate = 8, speed = NR(0.01),
			spread = Vector2.zero, rot = NR(0), orient = plat, squash = NS({ { 0, 0.8 }, { 1, 0.8 } }),
			le = 0.7, z = 0.05,
		})
		emet(m, pied, "Empreinte", pos, "EmpreinteOmbre", {
			tex = TEX.Puff, color = CS(C(20, 60, 30)), size = NS({ { 0, 0.7 }, { 1, 0.65 } }),
			trans = NS({ { 0, 0.35 }, { 0.7, 0.5 }, { 1, 1 } }), life = NR(1.6), rate = 8, speed = NR(0.01),
			spread = Vector2.zero, rot = NR(0), orient = plat, squash = NS({ { 0, 0.8 }, { 1, 0.8 } }),
			le = 0, z = -0.05,
		})
		emet(m, pied, "Empreinte", pos, "Eclats", {
			tex = TEX.StepGlint, color = CS(C(140, 255, 160)), size = NS({ { 0, 0.3 }, { 1, 0 } }),
			life = NR(0.4, 0.6), rate = 6, speed = NR(1, 2), le = 1,
		})
	end
end }
SPECS[11] = { "CanneSucre", "×4", function(m)
	for _, pied in { "LeftFoot", "RightFoot" } do
		ruban(m, pied, "Sucre", Vector3.new(0, 0.6, 0.3), Vector3.new(0, -0.05, 0.3), {
			color = CS(Color3.new(1, 1, 1)), life = 0.55, tex = TEX.RunCandy, mode = Enum.TextureMode.Wrap,
			tl = 2, le = 0.2, trans = TR_OPAQUE,
		})
	end
	emet(m, "HumanoidRootPart", "Bonbons", hrp(-2.2), "BonbonsRouges", {
		tex = TEX.Puff, color = CS(C(255, 50, 70)), size = NS({ { 0, 0.5 }, { 1, 0.4 } }),
		trans = NS({ { 0, 0 }, { 0.8, 0.1 }, { 1, 1 } }), life = NR(0.6, 0.8), rate = 8, speed = NR(3, 5),
		spread = Vector2.new(60, 60), accel = Vector3.new(0, -20, 0), le = 0.3,
	})
	emet(m, "HumanoidRootPart", "Bonbons", hrp(-2.2), "BonbonsBlancs", {
		tex = TEX.Puff, color = CS(Color3.new(1, 1, 1)), size = NS({ { 0, 0.45 }, { 1, 0.35 } }),
		trans = NS({ { 0, 0 }, { 0.8, 0.1 }, { 1, 1 } }), life = NR(0.6, 0.8), rate = 6, speed = NR(3, 5),
		spread = Vector2.new(60, 60), accel = Vector3.new(0, -20, 0), le = 0.3,
	})
	emet(m, "HumanoidRootPart", "Bonbons", hrp(-2.2), "Paillettes", {
		tex = TEX.Sparkle, color = CS(C(255, 120, 130), Color3.new(1, 1, 1)), size = NS({ { 0, 0.4 }, { 1, 0 } }),
		life = NR(0.4, 0.7), rate = 8, speed = NR(1, 3), spread = Vector2.new(80, 80), le = 1,
	})
end }
SPECS[12] = { "Aurore", "×4,5", function(m)
	-- Rideau : colonnes de lumière fines et hautes (Squash POSITIF = plus haut ; négatif donnait une ligne laser, vu le 09/12),
	-- vertes puis bleues puis violettes, hautes comme le perso. LightEmission bas : sinon tout vire au blanc sur sol clair.
	emet(m, "HumanoidRootPart", "Rideau", hrp(-1.4), "Rideau", {
		tex = TEX.Puff, color = CS(C(30, 230, 120), C(40, 140, 255), C(150, 50, 255)), size = NS({ { 0, 1.1 }, { 1, 1.3 } }),
		trans = NS({ { 0, 0.15 }, { 0.5, 0.3 }, { 1, 1 } }), life = NR(0.6, 0.8), rate = 35, speed = NR(0.01),
		spread = Vector2.zero, squash = NS({ { 0, 1.6 }, { 1, 1.6 } }), rot = NR(0),
		orient = Enum.ParticleOrientation.FacingCameraWorldUp, le = 0.35, br = 1.6,
	})
	for _, pied in { "LeftFoot", "RightFoot" } do
		ruban(m, pied, "Voile", Vector3.new(0, 0.6, 0.3), Vector3.new(0, -0.05, 0.3), {
			color = CS(C(70, 255, 170), C(160, 80, 255)), life = 0.6, tex = TEX.WindA,
			mode = Enum.TextureMode.Wrap, tl = 5, le = 0.5, br = 1.5,
		})
	end
	emet(m, "HumanoidRootPart", "Poussiere", hrp(-1.5), "Poussiere", {
		tex = TEX.Sparkle, color = CS(C(120, 255, 190), C(180, 110, 255)), size = NS({ { 0, 0.3 }, { 1, 0 } }),
		life = NR(0.6, 0.9), rate = 10, speed = NR(1, 2), spread = Vector2.new(80, 80), le = 1,
	})
end }
SPECS[13] = { "Turbo", "×5", "garde" }
SPECS[14] = { "Eclair", "×6", function(m)
	-- Éclairs dessinés de l'aura Éclair (planches animées) et éclair fin de l'aura Foudre, en jaune, le long du sol.
	copie(m, "HumanoidRootPart", "Foudre", hrp(-1.7), "FX_Aura_Eclair", "Bolt", "Foudre", {
		Color = CS(C(255, 230, 100)), Size = NS({ { 0, 2.8 }, { 1, 2.8 } }), Rate = 14,
		Lifetime = NR(0.25, 0.35), Speed = NR(0), Rotation = NR(-30, 30),
	})
	copie(m, "HumanoidRootPart", "Foudre", hrp(-1.9), "FX_Aura_Foudre", "Eclairs", "EclairsFins", {
		Color = CS(C(255, 245, 170)), Size = NS({ { 0, 2.6 }, { 1, 3.2 } }), Rate = 20,
		Lifetime = NR(0.1, 0.16), Speed = NR(0), Rotation = NR(0, 360),
	})
	for _, pied in { "LeftFoot", "RightFoot" } do
		copie(m, pied, "Arcs", Vector3.new(0, 0.2, 0.3), "FX_Aura_Eclair", "Arc", "Arcs", {
			Color = CS(C(255, 225, 110)), Size = NS({ { 0, 1.5 }, { 1, 1.5 } }), Rate = 8,
			Lifetime = NR(0.3, 0.45), Speed = NR(0), ZOffset = 0,
		})
	end
	emet(m, "HumanoidRootPart", "Sol", hrp(-2.6), "Etincelles", {
		tex = TEX.Sparks, color = CS(C(255, 240, 120)), size = NS({ { 0, 0.6 }, { 1, 0 } }),
		life = NR(0.3, 0.5), rate = 26, speed = NR(2, 5), spread = Vector2.new(70, 70), le = 1,
	})
	emet(m, "HumanoidRootPart", "Sol", hrp(-2.6), "Lueur", {
		tex = TEX.Puff, color = CS(C(255, 225, 90)), size = NS({ { 0, 1.4 }, { 1, 2 } }),
		trans = NS({ { 0, 0.6 }, { 1, 1 } }), life = NR(0.3, 0.45), rate = 16, speed = NR(0.2), le = 0.7,
	})
end }
SPECS[15] = { "ArcEnCiel", "×7", function(m)
	-- Retouche du 09/12 (Chef) : 6 bandes pleines et saturées par pied (0,2 stud chacune, rouge en haut),
	-- sans texture et sans lumière propre : elles ondulent avec la foulée. Les textures de vent les rendaient pâles.
	local bandes = { C(255, 40, 40), C(255, 140, 0), C(255, 225, 0), C(40, 200, 60), C(30, 110, 255), C(140, 40, 255) }
	for _, pied in { "LeftFoot", "RightFoot" } do
		for i, col in bandes do
			local haut = 1.15 - (i - 1) * 0.2
			ruban(m, pied, "Bande" .. i, Vector3.new(0, haut, 0.3), Vector3.new(0, haut - 0.2, 0.3), {
				color = CS(col), life = 0.6, le = 0, li = 0.3, br = 1, trans = TR_OPAQUE,
			})
		end
	end
	local paillettes = { Rose = C(255, 120, 220), Jaune = C(255, 230, 90), Cyan = C(90, 230, 255), Violet = C(180, 110, 255) }
	for nom, col in paillettes do
		emet(m, "HumanoidRootPart", "Paillettes", hrp(-1.6), "Paillettes" .. nom, {
			tex = TEX.Stars2, color = CS(col), size = NS({ { 0, 0.45 }, { 1, 0 } }),
			life = NR(0.5, 0.8), rate = 4, speed = NR(1, 3), spread = Vector2.new(80, 80), le = 1,
		})
	end
end }
SPECS[16] = { "Comete", "×8", function(m)
	-- Refaite le 09/12 (accord du Chef) : queue de comète bleue et blanche au ras du sol (ruban Comet bas),
	-- halo bleu non additif, éclats aux pieds, étoiles et poussière d'étoiles, reflets au sol. Plus de trait à la taille.
	ruban(m, "HumanoidRootPart", "Queue", hrp(-1.5), hrp(-2.9), {
		color = CS(Color3.new(1, 1, 1), C(70, 170, 255), C(30, 90, 255)), life = 0.55, tex = TEX.Comet,
		le = 0.4, br = 1.6, trans = TR_OPAQUE,
	})
	for _, pied in { "LeftFoot", "RightFoot" } do
		ruban(m, pied, "Eclat", Vector3.new(0, 0.5, 0.3), Vector3.new(0, -0.05, 0.3), {
			color = CS(Color3.new(1, 1, 1), C(80, 180, 255)), life = 0.5, tex = TEX.WindA,
			mode = Enum.TextureMode.Wrap, tl = 3, le = 0.3, br = 2,
		})
	end
	emet(m, "HumanoidRootPart", "Halo", hrp(-2.2), "Halo", {
		tex = TEX.SmokeDds, color = CS(C(60, 150, 255), C(30, 70, 220)), size = NS({ { 0, 1.6 }, { 1, 2.6 } }),
		trans = NS({ { 0, 0.1 }, { 0.7, 0.35 }, { 1, 1 } }), life = NR(0.5, 0.7), rate = 30, speed = NR(0.3, 0.8),
		le = 0.15, li = 0.5, z = -0.5,
	})
	emet(m, "HumanoidRootPart", "Etoiles", hrp(-1.6), "Etoiles", {
		tex = TEX.Stars2, color = CS(Color3.new(1, 1, 1), C(150, 210, 255)), size = NS({ { 0, 0.6 }, { 1, 0 } }),
		life = NR(0.6, 0.9), rate = 14, speed = NR(1, 2.5), spread = Vector2.new(90, 90), le = 0.8,
	})
	emet(m, "HumanoidRootPart", "Etoiles", hrp(-1.6), "Poussiere", {
		tex = TEX.Sparkle, color = CS(C(170, 220, 255)), size = NS({ { 0, 0.25 }, { 1, 0 } }),
		life = NR(0.6, 1), rate = 30, speed = NR(1, 3), spread = Vector2.new(90, 90), le = 1,
	})
	emet(m, "HumanoidRootPart", "Sol", hrp(-2.9), "Reflets", {
		tex = TEX.Puff, color = CS(C(90, 180, 255)), size = NS({ { 0, 0.6 }, { 1, 0.9 } }),
		trans = NS({ { 0, 0.3 }, { 1, 1 } }), life = NR(0.6), rate = 10, speed = NR(0.01),
		spread = Vector2.new(60, 0), le = 0.6,
	})
end }
SPECS[17] = { "Lave", "×10", function(m)
	-- Flammes basses de l'aura Feu (montée réduite : 55 -> 10), croûte en mottes sombres (planche Dust de FX_Unbox_Hit),
	-- magma orange entre les mottes, braises, un peu de fumée.
	copie(m, "HumanoidRootPart", "Flammes", hrp(-2.6), "FX_Aura_Feu", "GroundFlames", "Flammes", {
		Size = NS({ { 0, 0 }, { 0.09, 0.5 }, { 0.24, 1 }, { 1, 1.5 } }), Rate = 40,
		Lifetime = NR(0.3, 0.45), Speed = NR(0.1), ZOffset = 0, Acceleration = Vector3.new(0, 10, 0),
	})
	copie(m, "HumanoidRootPart", "Roches", hrp(-2.6), "FX_Unbox_Hit", "Dust", "Roches", {
		Color = CS(C(75, 38, 22), C(35, 18, 12)), Size = NS({ { 0, 0.9 }, { 1, 1.1 } }),
		Transparency = NS({ { 0, 0 }, { 0.8, 0.1 }, { 1, 1 } }), Lifetime = NR(0.7, 0.9), Rate = 24,
		Speed = NR(0), Acceleration = Vector3.zero, Drag = 0, SpreadAngle = Vector2.zero,
		LightEmission = 0, LightInfluence = 1, ZOffset = 0.2,
	})
	emet(m, "HumanoidRootPart", "Sol", hrp(-2.75), "Magma", {
		tex = TEX.Puff, color = CS(C(255, 140, 30), C(220, 50, 10)), size = NS({ { 0, 1.4 }, { 1, 2 } }),
		trans = NS({ { 0, 0.15 }, { 1, 1 } }), life = NR(0.7, 0.9), rate = 22, speed = NR(0.01),
		spread = Vector2.zero, le = 1, br = 2, z = -0.3,
	})
	emet(m, "HumanoidRootPart", "Braises", hrp(-2), "Braises", {
		tex = TEX.Ember, color = CS(C(255, 170, 60), C(255, 70, 20)), size = NS({ { 0, 0.25 }, { 1, 0 } }),
		life = NR(0.7, 1.1), rate = 18, speed = NR(1, 3), spread = Vector2.new(50, 50),
		accel = Vector3.new(0, 6, 0), le = 1,
	})
	emet(m, "HumanoidRootPart", "Braises", hrp(-1.5), "Fumee", {
		tex = TEX.Smoke, color = CS(C(45, 35, 35)), size = NS({ { 0, 1 }, { 1, 2 } }),
		trans = NS({ { 0, 0.6 }, { 1, 1 } }), life = NR(1, 1.4), rate = 5, le = 0,
	})
end }
SPECS[18] = { "Hyperespace", "×12", function(m)
	-- Retouche du 09/12 (Chef) : éventail de traits fins saturés (carrés étirés dans le sens de la vitesse,
	-- Squash NÉGATIF avec VelocityParallel, peu de lumière propre), fils de couleur, grosses étoiles.
	local cols = { Cyan = C(40, 220, 255), Violet = C(140, 50, 255), Rose = C(255, 60, 200) }
	for nom, col in cols do
		emet(m, "HumanoidRootPart", "Traits", hrp(-1.5), "Trait" .. nom, {
			tex = TEX.Square, color = CS(col), size = NS({ { 0, 0.35 }, { 1, 0.2 } }),
			squash = NS({ { 0, -2.6 }, { 1, -2.6 } }), orient = Enum.ParticleOrientation.VelocityParallel, rot = NR(0),
			life = NR(0.35, 0.55), rate = 40, speed = NR(10, 16), dir = Enum.NormalId.Back,
			spread = Vector2.new(35, 10), drag = 2, le = 0.2, li = 0,
		})
	end
	local fils = { { "Rose", hrp(-0.8), C(255, 70, 200) }, { "Violet", hrp(-1.5), C(130, 50, 255) }, { "Cyan", hrp(-2.2), C(40, 210, 255) } }
	for _, f in fils do
		ruban(m, "HumanoidRootPart", "Fil" .. f[1], f[2], f[2] - Vector3.new(0, 0.2, 0), {
			color = CS(f[3]), life = 0.5, tex = TEX.WindB, mode = Enum.TextureMode.Wrap, tl = 4, le = 0.1, br = 1, trans = TR_OPAQUE,
		})
	end
	emet(m, "HumanoidRootPart", "Etoiles", hrp(-1.4), "Etoiles", {
		tex = TEX.Stars2, color = CS(C(255, 150, 240), C(130, 210, 255)), size = NS({ { 0, 1 }, { 1, 0 } }),
		life = NR(0.6, 0.9), rate = 10, speed = NR(1, 2), spread = Vector2.new(90, 90), le = 0.5,
	})
end }
SPECS[19] = { "Galaxie", "×16", function(m)
	-- Nébuleuses en spirale (texture de l'aura Galaxie) qui tournent, fumée violette, étoiles et débris au sol.
	emet(m, "HumanoidRootPart", "Nebuleuse", hrp(-1.7), "Nebuleuse", {
		tex = TEX.Galaxy, color = CS(C(170, 90, 255), C(255, 110, 216)), size = NS({ { 0, 2.2 }, { 1, 3 } }),
		trans = NS({ { 0, 0.2 }, { 0.7, 0.35 }, { 1, 1 } }), life = NR(0.6, 0.9), rate = 14, speed = NR(0.3),
		spread = Vector2.new(90, 90), rotspeed = NR(60, 120), le = 0.35,
	})
	emet(m, "HumanoidRootPart", "Nebuleuse", hrp(-2.2), "Fumee", {
		tex = TEX.SmokeDds, color = CS(C(90, 40, 190), C(30, 10, 80)), size = NS({ { 0, 1.4 }, { 1, 2.4 } }),
		trans = NS({ { 0, 0.3 }, { 1, 1 } }), life = NR(0.6, 0.9), rate = 20, speed = NR(0.3, 0.8), le = 0.1, li = 0.5,
	})
	for _, pied in { "LeftFoot", "RightFoot" } do
		ruban(m, pied, "Voile", Vector3.new(0, 0.6, 0.3), Vector3.new(0, -0.05, 0.3), {
			color = CS(C(255, 110, 220), C(140, 80, 255)), life = 0.7, tex = TEX.WindB,
			mode = Enum.TextureMode.Wrap, tl = 4, le = 0.5, br = 1.3,
		})
	end
	emet(m, "HumanoidRootPart", "Etoiles", hrp(-1.3), "Etoiles", {
		tex = TEX.Stars2, color = CS(Color3.new(1, 1, 1)), size = NS({ { 0, 0.55 }, { 1, 0.1 } }),
		life = NR(0.8, 1.2), rate = 14, speed = NR(1, 2), spread = Vector2.new(90, 90), le = 1,
	})
	emet(m, "HumanoidRootPart", "Sol", hrp(-2.85), "Debris", {
		tex = TEX.Puff, color = CS(C(110, 170, 255), C(255, 120, 230)), size = NS({ { 0, 0.3 }, { 1, 0.2 } }),
		life = NR(0.7, 0.9), rate = 10, speed = NR(0.01), spread = Vector2.new(60, 0), le = 0.8,
	})
end }
SPECS[20] = { "Phenix", "×20", function(m)
	-- Flammes animées de l'aura Feu (basses et moyennes), plumes de l'aura Ange en feu, braises, rubans de flamme aux pieds.
	copie(m, "HumanoidRootPart", "Flammes", hrp(-2), "FX_Aura_Feu", "GroundFlames", "Flammes", {
		Size = NS({ { 0, 0 }, { 0.09, 0.8 }, { 0.24, 1.6 }, { 1, 2.6 } }), Rate = 45,
		Lifetime = NR(0.35, 0.55), Speed = NR(0.1), ZOffset = 0,
	})
	copie(m, "HumanoidRootPart", "Flammes", hrp(-1), "FX_Aura_Feu", "GroundFlames", "FlammesHautes", {
		Size = NS({ { 0, 0 }, { 0.09, 0.6 }, { 0.24, 1.2 }, { 1, 1.9 } }), Rate = 25,
		Lifetime = NR(0.3, 0.45), Speed = NR(0.1), ZOffset = 0,
	})
	copie(m, "HumanoidRootPart", "Plumes", hrp(-1.2), "FX_Aura_Angel", "Feather", "Plumes", {
		Color = CS(C(255, 200, 80), C(255, 90, 30)), Size = NS({ { 0, 0.7 }, { 1, 0.9 } }), Rate = 14,
		Lifetime = NR(0.8, 1.2), Speed = NR(1, 3), SpreadAngle = Vector2.new(80, 80),
		Acceleration = Vector3.new(0, -2, 0), Drag = 1, RotSpeed = NR(-150, 150), LightEmission = 0.5,
	})
	emet(m, "HumanoidRootPart", "Plumes", hrp(-1.5), "Braises", {
		tex = TEX.Ember, color = CS(C(255, 190, 70), C(255, 80, 20)), size = NS({ { 0, 0.25 }, { 1, 0 } }),
		life = NR(0.6, 1), rate = 20, speed = NR(1, 2), accel = Vector3.new(0, 5, 0), le = 1,
	})
	for _, pied in { "LeftFoot", "RightFoot" } do
		ruban(m, pied, "Aile", Vector3.new(0, 0.7, 0.3), Vector3.new(0, -0.05, 0.3), {
			color = CS(C(255, 200, 80), C(255, 70, 20)), life = 0.6, tex = TEX.FlameCore,
			mode = Enum.TextureMode.Wrap, tl = 2, le = 0.9, br = 2,
		})
	end
end }
SPECS[21] = { "TrouNoir", "×25", function(m)
	-- Sillage noir (nuage sombre), spirale violette qui tourne vite, débris, bords violets aux pieds.
	emet(m, "HumanoidRootPart", "Ombre", hrp(-1.8), "Ombre", {
		tex = TEX.Puff, color = CS(C(8, 0, 16)), size = NS({ { 0, 2.4 }, { 1, 3.4 } }),
		trans = NS({ { 0, 0.15 }, { 0.6, 0.3 }, { 1, 1 } }), life = NR(0.5, 0.8), rate = 45, speed = NR(0.3, 0.8),
		spread = Vector2.new(90, 90), le = 0, li = 0,
	})
	emet(m, "HumanoidRootPart", "Ombre", hrp(-1.8), "Vortex", {
		tex = TEX.Galaxy, color = CS(C(170, 70, 255), C(90, 20, 200)), size = NS({ { 0, 3 }, { 1, 3.8 } }),
		trans = NS({ { 0, 0.15 }, { 0.7, 0.35 }, { 1, 1 } }), life = NR(0.6, 0.8), rate = 12, speed = NR(0.3),
		spread = Vector2.new(90, 90), rotspeed = NR(150, 250), le = 0.6, z = 0.3,
	})
	emet(m, "HumanoidRootPart", "Ombre", hrp(-1.8), "Debris", {
		tex = TEX.Square, color = CS(C(45, 35, 60)), size = NS({ { 0, 0.35 }, { 1, 0.2 } }),
		life = NR(0.5, 0.7), rate = 12, speed = NR(2, 4), spread = Vector2.new(90, 90),
		rotspeed = NR(-200, 200), le = 0, li = 1,
	})
	emet(m, "HumanoidRootPart", "Ombre", hrp(-1.8), "Paillettes", {
		tex = TEX.Sparkle, color = CS(C(210, 140, 255)), size = NS({ { 0, 0.35 }, { 1, 0 } }),
		life = NR(0.5, 0.8), rate = 10, speed = NR(1, 3), spread = Vector2.new(90, 90), le = 1,
	})
	for _, pied in { "LeftFoot", "RightFoot" } do
		ruban(m, pied, "Bord", Vector3.new(0, 0.6, 0.3), Vector3.new(0, -0.05, 0.3), {
			color = CS(C(200, 100, 255), C(110, 30, 230)), life = 0.6, tex = TEX.WindB,
			mode = Enum.TextureMode.Wrap, tl = 4, le = 0.6, br = 1.5,
		})
	end
end }
local function trailsFolder()
	return RS.Assets.FX.Trails
end

-- Construit (ou reconstruit) les 21 modèles. Les 3 gardés ne bougent pas, sauf Comete : sa lueur HeadGlow
-- est au torse, donc sur le perso (accord du Chef du 2026-12-09) ; elle part dans la sauvegarde.
function _G.TR21_CONSTRUIRE()
	local folder = trailsFolder()
	local backups = SS:FindFirstChild("MapBackups") or Instance.new("Folder")
	backups.Name = "MapBackups"
	backups.Parent = SS
	if not backups:FindFirstChild(BACKUP) then
		local b = Instance.new("Folder")
		b.Name = BACKUP
		for _, c in folder:GetChildren() do
			c:Clone().Parent = b
		end
		b.Parent = backups
	end
	local out = {}
	for rang = 1, 21 do
		local spec = SPECS[rang]
		local name = "FX_Trail_" .. spec[1]
		if spec[3] == "garde" then
			local m = folder:FindFirstChild(name)
			if name == "FX_Trail_Comete" and m then
				for _, d in m:GetDescendants() do
					if d:IsA("ParticleEmitter") and d.Name == "HeadGlow" then
						d:Destroy()
					end
				end
			end
			table.insert(out, `{rang} {name} gardé ({m and "présent" or "ABSENT"})`)
		else
			local old = folder:FindFirstChild(name)
			if old then
				old:Destroy()
			end
			local m = newModel(name)
			spec[3](m)
			m:PivotTo(CFrame.new(0, 3, 0))
			m.Parent = folder
			local n = 0
			for _, d in m:GetDescendants() do
				if d:IsA("Trail") or d:IsA("ParticleEmitter") then
					n += 1
				end
			end
			table.insert(out, `{rang} {name} construit ({n} effets)`)
		end
	end
	return table.concat(out, "\n")
end

-- Aperçu en Edit (_PROTO_TRAILS_21), v2 du 2026-12-09 : un mannequin R15 par trail (copie de
-- ServerStorage/AnimRigs/Rig_Player) qui reçoit les Attachments du modèle, tels quels (Trails et émetteurs
-- natifs, comme CosmeticService les copie). _G.TR21_COURSE(r) fait courir le mannequin r à APERCU_VITESSE vers
-- l'avant (-Z), pieds et mains en va-et-vient comme une foulée, caméra de côté qui le suit : en Edit, un Trail
-- se dessine dès que ses Attachments bougent et les particules restent où elles sont nées, comme en jeu.
-- _G.TR21_STOP() arrête la course. Rien de cet aperçu n'entre dans le jeu.
local FOULEE_HZ = 2.6 -- foulées par seconde, à la vitesse de course de l'aperçu
local PISTE_DEBUT, PISTE_FIN = 140, -130 -- z de la piste, par rapport à APERCU_ORIGINE

local function nomMannequin(r)
	return string.format("%02d_%s", r, SPECS[r][1])
end

function _G.TR21_APERCU()
	if _G.TR21_STOP then
		_G.TR21_STOP()
	end
	local old = workspace:FindFirstChild("_PROTO_TRAILS_21")
	if old then
		old:Destroy()
	end
	local root = Instance.new("Folder")
	root.Name = "_PROTO_TRAILS_21"
	local O = APERCU_ORIGINE
	local sol = Instance.new("Part")
	sol.Name = "Sol"
	sol.Anchored = true
	sol.Size = Vector3.new(900, 1, 320)
	sol.Position = O + Vector3.new(400, -0.5, 5)
	sol.Color = C(110, 165, 85)
	sol.Material = Enum.Material.SmoothPlastic
	sol.Parent = root
	local rig = SS.AnimRigs.Rig_Player
	local folder = trailsFolder()
	for rang = 1, 21 do
		local spec = SPECS[rang]
		local model = folder:FindFirstChild("FX_Trail_" .. spec[1])
		local base = O + Vector3.new((rang - 1) * 40, 0, 0)
		local man = rig:Clone()
		man.Name = nomMannequin(rang)
		for _, d in man:GetDescendants() do
			if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") or d:IsA("Animator") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = true
				d.Color = C(205, 200, 190) -- mannequin clair : les sillages sombres se lisent
				d.Material = Enum.Material.SmoothPlastic
			end
		end
		man:PivotTo(CFrame.new(base + Vector3.new(0, 3, 0)))
		-- pieds posés sur le sol (GetBoundingBox ne suffit pas : le rig garde des pièces loin de lui)
		local minY = math.huge
		for _, p in man:GetDescendants() do
			if p:IsA("BasePart") and p.Transparency < 1 then
				minY = math.min(minY, p.Position.Y - p.Size.Y / 2)
			end
		end
		man:PivotTo(man:GetPivot() + Vector3.new(0, base.Y - minY, 0))
		man.Parent = root
		local p = Instance.new("Part")
		p.Name = "Panneau"
		p.Anchored = true
		p.Size = Vector3.new(7, 0.2, 2.2)
		p.Position = base + Vector3.new(0, 0.1, -3.5)
		p.Color = C(20, 20, 20)
		p.Parent = man
		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Top
		sg.PixelsPerStud = 40
		sg.Parent = p
		local tl = Instance.new("TextLabel")
		tl.Size = UDim2.fromScale(1, 1)
		tl.BackgroundTransparency = 1
		tl.TextScaled = true
		tl.Font = Enum.Font.GothamBold
		tl.TextColor3 = Color3.new(1, 1, 1)
		tl.Text = `{rang}  {spec[1]}  {spec[2]}`
		tl.Rotation = 180
		tl.Parent = sg
		if model then
			-- Copie des Attachments avec tout ce qu'ils portent, puis liens des Trails vers les copies.
			local copies = {}
			for _, a in model:GetDescendants() do
				if a:IsA("Attachment") and a.Parent:IsA("BasePart") then
					local target = man:FindFirstChild(a.Parent.Name)
					if target and target:IsA("BasePart") then
						local copy = a:Clone()
						copy:SetAttribute("ApercuBase", copy.Position)
						copy.Parent = target
						copies[a] = copy
					end
				end
			end
			for a, copy in copies do
				for _, fx in copy:GetDescendants() do
					if fx:IsA("Trail") or fx:IsA("Beam") then
						fx.Attachment0 = copies[fx.Attachment0] or fx.Attachment0
						fx.Attachment1 = copies[fx.Attachment1] or fx.Attachment1
					end
					if fx:IsA("ParticleEmitter") or fx:IsA("Trail") then
						fx.Enabled = false -- à l'arrêt, rien (le code du jeu coupe aussi à l'arrêt)
					end
				end
			end
		end
	end
	root.Parent = workspace
	return "aperçu posé : 21 mannequins à " .. tostring(O)
end

-- Décalage d'une pièce en course (local, l'avant est -Z) : pieds en foulée, mains en balancier opposé.
local PHASES = { LeftFoot = 0, RightFoot = math.pi, LeftHand = math.pi, RightHand = 0 }
local function foulee(partName, ph)
	local phi = PHASES[partName]
	if not phi then
		return Vector3.zero
	end
	local a = ph + phi
	if partName:find("Foot") then
		return Vector3.new(0, 0.55 * math.max(0, math.sin(a)), -1.0 * math.cos(a))
	end
	return Vector3.new(0, 0.15 * math.sin(a), 1.0 * math.cos(a))
end

function _G.TR21_STOP()
	_G.TR21_JETON_COURSE = nil
	task.wait(0.05)
end

-- Fait courir le mannequin r en boucle sur la piste ; caméra de côté (le perso va vers la droite de l'image,
-- son sillage à gauche). Attend `attente` secondes (2,2 par défaut) puis rend la main : screen_capture sans
-- paramètres de caméra prend alors l'image.
function _G.TR21_COURSE(r, attente)
	_G.TR21_STOP()
	local root = workspace:FindFirstChild("_PROTO_TRAILS_21")
	local man = root and root:FindFirstChild(nomMannequin(r))
	assert(man, "mannequin introuvable : " .. tostring(r))
	local O = APERCU_ORIGINE
	local depart = man:GetPivot()
	local x, y = depart.Position.X, depart.Position.Y
	local rot = depart - depart.Position
	local attaches, effets = {}, {}
	for _, d in man:GetDescendants() do
		if d:IsA("Attachment") and d:GetAttribute("ApercuBase") then
			table.insert(attaches, d)
		elseif d:IsA("ParticleEmitter") or d:IsA("Trail") then
			table.insert(effets, d)
		end
	end
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = 50
	local jeton = {}
	_G.TR21_JETON_COURSE = jeton
	local function allumer(on)
		for _, e in effets do
			e.Enabled = on
			if not on and e:IsA("Trail") then
				e:Clear()
			end
		end
	end
	local function placer(z, ph)
		man:PivotTo(CFrame.new(x, y, z) * rot)
		for _, a in attaches do
			a.Position = a:GetAttribute("ApercuBase") + foulee(a.Parent.Name, ph)
		end
		local pos = Vector3.new(x, y, z)
		cam.CFrame = CFrame.lookAt(pos + Vector3.new(17, 2.5, 6), pos + Vector3.new(0, -0.3, 8))
	end
	task.spawn(function()
		local z = O.Z + PISTE_DEBUT
		placer(z, 0)
		task.wait()
		allumer(true)
		local t0 = os.clock()
		local last = t0
		while _G.TR21_JETON_COURSE == jeton and man.Parent do
			local now = os.clock()
			local dt = math.min(now - last, 0.05)
			last = now
			z -= APERCU_VITESSE * dt
			if z < O.Z + PISTE_FIN then
				allumer(false)
				z = O.Z + PISTE_DEBUT
				placer(z, 0)
				task.wait()
				allumer(true)
			end
			placer(z, (now - t0) * 2 * math.pi * FOULEE_HZ)
			task.wait()
		end
		allumer(false)
		for _, a in attaches do
			a.Position = a:GetAttribute("ApercuBase")
		end
		man:PivotTo(depart)
	end)
	task.wait(attente or 2.2)
	return r
end
