--!strict
-- Tapis de course animés (liaison L-093 question 3, L-097 point 2) : ce que TreadmillFxController
-- (client, visuel seulement) fait bouger sur chaque PLOT_Treadmill_<Variante> pendant qu'un joueur y
-- court. Valeurs de Clément : docs/claude/notes/boutique-joueur-MOD-015-016.md (sections « Tapis … »,
-- valeurs « en course ») ; celles marquées V0 sont des propositions, absentes du doc.
-- Unités : studs, secondes, radians par seconde.

local DeepFreeze = require(script.Parent.DeepFreeze)

-- a480 : module de Config chargé s'il est là (bancs à liste de modules fixe), comme Config/Outlines.
local function optional(name: string): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild(name)
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return {}
end
local Features: any = optional("Features")
local ProductIds: any = optional("ProductIds")

local TreadmillFX = {
	-- Défilement de Belt.BeltTexture.OffsetStudsV pendant la course (note Ice, reprise pour tous :
	-- « 3 studs/s à vide, 9 avec un joueur dessus »).
	BeltSpeed = 9,
	-- Tapis au repos (L-106 point 7, accord de Clément) : la bande défile lentement, à 3 studs/s, sur les
	-- tapis sans coureur à moins de ActiveDistance de la caméra. 0 = bande immobile au repos.
	IdleBeltSpeed = 3,
	-- V0 : seuls les tapis à moins de cette distance de la caméra sont animés (performance).
	ActiveDistance = 150,
	-- V0 : période (s) du contrôle « qui court, sur quel tapis, assez près ? ».
	CheckInterval = 0.5,

	-- Pulsation commune : p = 0,5 + 0,5·sin(ω t) (V0 : forme du « sinus » des notes). Les couleurs qui
	-- « pulsent » partent de la couleur posée par Clément (7CFF2E pour ToxicGoo, FFD6EA pour les flèches
	-- Candy, FF4FA3 pour CandyGlow) et vont vers To de Amount·p.
	Gold = {
		HaloSpeed = 1.1, -- rotation de GoldFX.Halo1 à 4 autour de Y (impairs −, pairs +)
		WingLight = { Min = 0.6, Max = 1.2, Omega = 3 }, -- L-142 (Clément) : Max 2,2 → 1,2 ; L-161 (Clément) : Min 0,6
		GlowTint = 0.3, -- V0 : GoldGlow va de sa couleur vers le blanc de 0,3·p (« faire pulser »)
		GlowOmega = 3, -- V0
	},
	CashRegister = {
		BillsRate = 9, -- CashFX.DrawerFX.Bills.Rate en course (3 au repos)
		StreamSpeed = 0.9, -- CashFX.PillarFXn.Stream.TextureSpeed en course (0,35 au repos)
		RegisterLight = { Min = 1.3, Max = 1.9, Omega = 3 },
		GlowTint = 0.3, -- V0 : GlowMint vers le blanc de 0,3·p
		GlowOmega = 3, -- V0
	},
	Police = {
		Cycle = 0.9, -- rouge-rouge puis bleu-bleu
		FlashStarts = { 0, 0.2 }, -- débuts des deux flashs dans le cycle
		FlashTime = 0.12,
		BlueOffset = 0.45,
		DimFactor = 0.65, -- SirenRed / SirenBlue assombries à 65 % hors flash
		LightOn = 2, -- PoliceFX.Light_*.Light pendant un flash (0 sinon) ; L-142 (Clément) : 6 → 2
		SweepSpeed = 4.5, -- Sweep_red et Sweep_blue autour de Y, sens opposés
		TrailOffset = Vector3.new(0.9, -0.5, 0.4), -- attaches du RunTrail sur le HumanoidRootPart (±X)
	},
	LaserVault = {
		AlarmRate = 9, -- a = max(0, sin(rate·t))², 9 en course
		AlarmLow = Color3.fromHex("3A0A10"),
		AlarmHigh = Color3.fromHex("FF3B5C"),
		AlarmLight = 1.5, -- Alarm*.Light = 1,5a ; L-142 (Clément) : 3 → 1,5
		FlashAbove = 0.9, -- Emit(1) des Alarm*.Flash quand a > 0,9…
		FlashGap = 0.3, -- … au plus une fois toutes les 0,3 s
		BeamFlicker = { Min = 0.05, Max = 0.13 }, -- transparence des Beam
		LaserBeamsFlicker = { Min = 0, Max = 0.05 }, -- transparence de LaserBeams
		ScanGate = { Center = 3.5, Amplitude = 2.5, Omega = 0.8 }, -- hauteur dans le repère du tapis
		CamScan = { Amplitude = 0.45, Omega = 0.9, Phase = 1.7 }, -- lacet ± A·sin(ω t + phase·i)
	},
	Ice = {
		ArrowsTransparency = { Min = 0, Max = 0.25 },
		CrownLight = { Min = 1.6, Max = 2.6, Omega = 3 },
		FrostRingSpeed = 0.12,
		GlowTint = 0.3, -- V0 : CrystalGlow vers le blanc de 0,3·p
		GlowOmega = 3, -- V0
	},
	Toxic = {
		Goo = { To = Color3.fromHex("EAFFC8"), Amount = 0.18, Omega = 2.2 },
		GooLight = { Min = 1.5, Max = 2.1, Omega = 2.2 },
		Arrows = { To = Color3.fromHex("1F4A12"), Omega = 12 },
		Lantern = { Base = 1.3, Amplitude = 0.4, Omega = 13, Noise = 0.15 }, -- Noise : V0
		TrailOffset = Vector3.new(0.6, -2.7, 0.3),
	},
	Candy = {
		PeppermintSpeed = 2.5, -- autour de l'axe avant-arrière, sens horaire vu de l'avant
		PeppermintCenter = Vector3.new(0, 2.45, -3.1), -- dans le repère du tapis
		Glow = { To = Color3.new(1, 1, 1), Amount = 0.3, Omega = 2.6 },
		SprinkleLight = { Min = 1.2, Max = 1.8, Omega = 2.6 },
		Arrows = { To = Color3.fromHex("FF4FA3"), Omega = 12 },
		PopCount = 30,
		PopGap = { Min = 0.4, Max = 1 },
		TrailOffset = Vector3.new(0.8, -1.5, 0.4),
	},
	-- a480 (Clément via Cantin, 25/11) : le gain du tapis sort AUTOUR du joueur, dans le monde 3D (copies de BB_Gain de
	-- Clément posées à des angles et hauteurs variés autour du HumanoidRootPart), au lieu du « +X » 2D qui volait vers le
	-- compteur (Config/Hud.TrainGainFly). Le nombre affiché est la Speed finale (Formulas.ShownSpeed, trail compris), sans
	-- « ×N ». PerSecond fois plus d'apparitions qu'avant (Hud.TreadmillGain.ChunksPerSecond = 1), même total : seul
	-- l'affichage est découpé, le serveur verse toujours le gain d'une seconde d'un coup (TrainingService, TREADMILL_TICK).
	-- Un son à chaque apparition, sans saturer (MaxVoices, VolumeScale). Logique pure : Shared/GainPops. Unités : studs, s.
	GainPops = {
		-- Interrupteur : Features.TreadmillGainPops (partout) ou TreadmillGainPopsDev (jeu DEV seulement, ProductIds.IsDev).
		Enabled = Features.TreadmillGainPops == true
			or (Features.TreadmillGainPopsDev == true and ProductIds.IsDev == true),
		PerSecond = 6, -- Cantin 25/11 : 6 fois plus d'apparitions (1 par seconde avant)
		Period = 1, -- s couvertes par les apparitions d'une seconde : TREADMILL_TICK de TrainingService
		MinPiece = 0.1, -- plus petit morceau affiché (Format.short montre des dixièmes) : moins d'apparitions en dessous
		Life = 0.75, -- V0 : durée de vie d'une apparition (comme Hud.TreadmillGain.Life)
		Rise = 1.5, -- V0 : montée pendant sa vie
		-- Placement autour du joueur (repère du monde, centré sur le HumanoidRootPart) : distance horizontale entre
		-- RadiusMin et Radius, angle au hasard, hauteur entre HeightMin et HeightMax (V0).
		RadiusMin = 2,
		Radius = 4,
		HeightMin = -0.5,
		HeightMax = 3,
		MinSpacing = 1.8, -- V0 : écart minimal avec les apparitions encore visibles (Tries essais, sinon la plus éloignée)
		Tries = 10,
		Scale = 1, -- V0 : échelle de la copie de BB_Gain
		-- Son : Assets/Sounds/<Sound> (Train_Gain existe ; retiré du tapis par L-118 point 7, repris pour cette demande).
		Sound = "Train_Gain",
		VolumeScale = 0.6, -- V0 : volume du modèle × VolumeScale à chaque apparition
		MaxVoices = 3, -- V0 : au plus 3 copies en même temps ; au-delà, l'apparition reste muette
		PitchJitter = 0.06, -- V0 : hauteur × (1 ± PitchJitter)
		-- L-743 (Clément, 10/12 ; Features.TreadmillSoundCalm) : le son calme, qui remplace MaxVoices et PitchJitter : un seul Sound
		-- relancé, un tic au plus toutes les MinGap s (les autres apparitions restent visibles, muettes), hauteur fixe.
		Calm = { MaxVoices = 1, MinGap = 0.3, PitchJitter = 0 },
	},
	-- Cantin (08/12 : « sur le tapis de course, je veux que les multiplicateurs se voient dans la fréquence des gains et
	-- dans les foulées du personnage », vidéo de référence) : rythme du tapis. Interrupteur Features.TreadmillRhythm /
	-- TreadmillRhythmDev, lu à chaque usage (Shared/LiveFeatures.On, Config/LiveFeatures.Hot) ; allumé, il passe avant
	-- GainPops. Logique : Shared/TreadmillRhythm ; affichage : TreadmillRhythmController, GainController.RhythmPop ;
	-- multiplicateur : attribut TreadmillMultiplier du Player, publié par TrainingService = celui de la bulle, écrit
	-- avant chaque crédit (Cantin, 09/12 : seule une bulle accélère ; le pass et les paliers grossissent chaque
	-- apparition, pas la cadence). Le serveur crédite une fois par seconde (crédits × N d'une bulle compris) : seul
	-- l'affichage est découpé. Unités : s, studs.
	Rhythm = {
		-- Cadence : BasePerSecond apparitions par seconde ; un crédit d'une bulle ×N en a N fois plus, de la même valeur
		-- chacune (Cantin, 09/12 : « s'il y avait 5 pops de 1, maintenant il y en a 10 quand il y a un ×2 »), au plus
		-- MaxPerSecond (PC) ou MaxPerSecondPhone (téléphone) ; au-delà, chaque apparition regroupe plusieurs gains
		-- (entiers, même total).
		-- V0 : 2 à ×1 comme la vidéo (2/s, 1 à 2 visibles), 4 à ×2 (3 visibles, le suivant naît pendant la montée).
		-- Cantin 10/12 soir : « on a l'impression qu'on gagne presque des gains par seconde alors qu'avant, il y avait plein
		-- de petits pops » : 6 à ×1, la cadence de GainPops.PerSecond qu'il avait validée le 25/11 (avant : 2).
		BasePerSecond = 6,
		-- Plafond de lisibilité et de performances (V0 du chef code, 09/12 : « qu'il y en ait beaucoup ») : PC 40/s (×2 à
		-- ×20 exacts : N fois plus), téléphone 20/s (×2 à ×10 exacts, ×20 regroupées par 2).
		MaxPerSecond = 40,
		MaxPerSecondPhone = 20,
		-- Disposition du 08/12 (Cantin, 09/12 : « que ça pop un peu de partout comme avant ») : une colonne lisible tient
		-- LaneRate apparitions par seconde ; au-delà, colonnes côte à côte, LaneGap studs entre deux (repère de la caméra),
		-- au plus MaxLanes (PC, V0 5 : ×10 et plus) ou MaxLanesPhone (téléphone, V0 3 : écran étroit).
		LaneRate = 4,
		LaneGap = 1.6,
		MaxLanes = 5,
		MaxLanesPhone = 3,
		Period = 1, -- s entre deux crédits du serveur : TREADMILL_TICK de TrainingService
		HoldMax = 0.12, -- V0 : s qu'un battement attend un crédit du serveur en retard (≈ 7 images), puis il passe
		IdleAfter = 1.5, -- V0 : s sans crédit (après l'attendu) avant que la grille s'arrête (descendu du tapis)
		MinPiece = 1, -- Cantin (09/12 : aucun nombre décimal) : morceaux entiers (moins de morceaux plutôt qu'un décimal)
		-- Vie d'une apparition (mesures de la vidéo) : grossit de 0 à PopPeak en PopTime s, revient à 1 à SettleAt s ;
		-- monte de Rise studs (≈ 5 % de la hauteur d'écran à 15 studs de la caméra, V0) en RiseTime s à partir de
		-- RiseDelay s (Quad Out) ; opaque jusqu'à FadeAt s, puis fondu linéaire de FadeTime s ; Life = FadeAt + FadeTime.
		Life = 0.75,
		PopTime = 0.1,
		PopPeak = 1.28,
		SettleAt = 0.22,
		RiseDelay = 0.1,
		RiseTime = 0.5,
		Rise = 1.1,
		FadeAt = 0.57,
		FadeTime = 0.18,
		-- Place (repère de la caméra, BillboardGui.StudsOffset, depuis le HumanoidRootPart) : au-dessus et un peu à gauche
		-- de la tête, dispersion nulle (vidéo). V0. Cantin (11/12, Features.TreadmillPopsScatter) : allumé, Above, Left et les
		-- colonnes ne servent plus : chaque apparition est tirée autour du joueur avec les réglages de GainPops (RadiusMin à
		-- MinSpacing, Tries), comme le 25/11.
		Above = 3.4,
		Left = 0.8,
		Scale = 1, -- V0 : échelle de la copie de BB_Gain
		-- Foulées : vitesse de lecture de TreadmillRun (AdjustSpeed seulement, l'animation n'est pas touchée) = 1 à ×1,
		-- First à ×2, + Step par doublement, au plus Max (V0 : ×2 1,35 ; ×4 1,52 ; ×8 1,69 ; ×16 1,86 ; ×32 2,03 ; ×64 2,2).
		Strides = { First = 1.35, Step = 0.17, Max = 2.2 },
		-- Bulle prise (le multiplicateur monte ; mesure de la vidéo du 09/12) : le perso vire à la couleur Speed (celle de
		-- BB_Gain : attribut SpeedColor, sinon UiMotion.FloatGain.Colors.Speed) en Rise s, la garde tant que le « ×N » est
		-- là (fin du bonus du serveur), puis revient en fondu de Fade s. Highlight passager du code, détruit à la fin ; rien
		-- n'est laissé dans le perso.
		Flash = { Rise = 0.17, Fade = 0.5, Name = "RhythmFlash" },
		-- « ×N » à droite du nombre Speed du HUD pendant le bonus de la bulle (multiplicateur > 1, sur le tapis : de la
		-- prise au premier crédit sans bulle, Config/Bubbles.BoostCredits), net à l'apparition et à la fin. Élément facultatif de Clément UI_HUD.<Element>
		-- (TextLabel, nom proposé) ; sans lui, un petit TextLabel du code (Name) posé dans le nombre Speed, à sa droite
		-- (Gap px), hauteur Size × celle du nombre. V0.
		Label = { Element = "SpeedMultiplier", Name = "RhythmMultiplier", Text = "×%s", Gap = 4, Size = 0.8 },
		-- Son : Assets/Sounds/<Sound> (le son des gains du tapis) au plus une fois toutes les MinGap s (4 par seconde, la
		-- cadence de la vidéo à ×2), au plus MaxVoices à la fois. V0.
		Sound = {
			Name = "Train_Gain",
			MinGap = 0.25,
			VolumeScale = 0.6,
			PitchJitter = 0.06,
			MaxVoices = 3,
			-- L-743 (Clément, 10/12 ; Features.TreadmillSoundCalm) : remplace MinGap, MaxVoices et PitchJitter (voir GainPops.Calm).
			Calm = { MaxVoices = 1, MinGap = 0.3, PitchJitter = 0 },
		},
	},
	-- L-1005 (Clément 24/12, Features.ZoneGoalV9) : barre vers la zone suivante, version 2 (Controllers/UI/ZoneGoalFx). Valeurs de sa
	-- note docs/claude/notes/2026-12-24_barre_zone_code.md, sans changement ; « V0 » : la note ne la donne pas. Unités : s, et px du
	-- modèle (320 × 58), multipliés par l'échelle du bandeau (1 au téléphone, PcScale sur ordinateur).
	ZoneGoal = {
		Design = "v9", -- attribut Design de BB_TreadmillGoal
		PcScale = 1.75, -- 560 × 101 px
		FillTime = 0.12, -- nombre, remplissage et compteur Speed (Linear)
		Stale = 2.5, -- V0 : un gain annoncé que le rythme n'a pas montré après ce temps compte quand même
		-- Un « + » : apparition, pause, vol (0,76 s en tout).
		Flight = {
			PerSecond = 5,
			NearX = 38, -- départ : une fois à gauche, une fois à droite du joueur, entre NearX et FarX, ± SpreadY en hauteur
			FarX = 104,
			SpreadY = 24,
			PopTime = 0.1, -- 0 à PopPeak (Back, Out)
			PopPeak = 1.28,
			PopOver = 1.70158, -- dépassement de Back dans Roblox
			SettleTime = 0.06, -- PopPeak à 1 (Linear)
			Hold = 0.24,
			Rise = 10, -- montée entre le départ et la fin de la pause
			FlyTime = 0.36, -- Quad, In
			EndScale = 0.38,
			Bend = 40, -- écart au plus sur le côté : c × sin(pi × u)
			FadeTime = 0.12, -- V0 : bandeau caché pendant un vol, le « + » rétrécit et disparaît
		},
		Push = { Time = 0.18, Peak = 1.045 }, -- demi-sinus
		Entry = { Time = 0.35, Over = 1.9 }, -- 0 à 100 % (Back, Out, dépassement 1,9)
		-- « Petit éclat blanc au bout du remplissage » : une étoile blanche, le temps de la poussée (taille et durée V0).
		Glint = { Time = 0.18, Size = 14, Color = Color3.new(1, 1, 1) },
		Party = {
			Delay = 0.1, -- après la dernière arrivée
			FlashTime = 0.16, -- BackgroundTransparency 0 à 1 (Linear)
			Peak = 1.2, -- 100 % à 120 % puis 100 % en PeakTime (demi-sinus), puis respiration
			PeakTime = 0.3,
			Breath = 0.012,
			BreathTime = 0.9,
			Star = {
				Count = 46,
				CountWeak = 20, -- appareil modeste (ShatterController.IsLowEnd)
				Colors = { Color3.fromRGB(255, 214, 60), Color3.new(1, 1, 1), Color3.fromRGB(255, 150, 40) },
				StartX = 130, -- départ : ellipse autour du centre
				StartY = 20,
				SpeedMin = 90,
				SpeedMax = 300,
				LifeMin = 0.5,
				LifeMax = 1.15,
				Reach = 0.75, -- distance = vitesse × vie × Reach × (1 - (1 - u) ^ Slow), hauteur × Flat, chute Fall × u²
				Slow = 2.2,
				Flat = 0.8,
				Fall = 60,
				Size = 14, -- × (SizeMin à SizeMax) × (From à To pendant sa vie)
				SizeMin = 0.6,
				SizeMax = 1.1,
				From = 2.6,
				To = 1,
			},
		},
	},
	-- L-539 (Clément, 28/11) : tapis Casino (Features.TreadmillCasino / TreadmillCasinoDev). Noms relevés par le chef 3D
	-- (journal de Studio, 28/11) : chaque rouleau (Model de 7 MeshParts) tourne d'un bloc autour de l'axe X de son pivot ;
	-- le levier (3 MeshParts, pivot à sa base) s'abaisse autour de son X à chaque gain de vitesse (attribut Speed du
	-- coureur qui monte), puis remonte avec un petit rebond ; Casino_glow_gold (Neon) pulse comme GoldGlow. Toutes les
	-- valeurs sont des V0 de la liaison. Signe d'une vitesse ou d'un angle : le sens de rotation.
	Casino = {
		Reels = {
			{ Name = "CasinoReelLeft", Speed = 8 }, -- rad/s en course
			{ Name = "CasinoReelCenter", Speed = 9.5 },
			{ Name = "CasinoReelRight", Speed = 11 },
		},
		IdleReelSpeed = 1, -- rad/s au repos (tapis sans coureur, près de la caméra, comme IdleBeltSpeed) ; 0 = immobiles
		Lever = {
			Name = "CasinoLever",
			Angle = math.rad(-35), -- abaissé
			Down = 0.12, -- s pour descendre (sinus sortant)
			Up = 0.35, -- s pour remonter, avec le rebond
			Back = 1.70158, -- rebond « back out » : environ 10 % de l'angle au-dessus du repos ; 0 = sans rebond
		},
		Glow = "Casino_glow_gold",
		GlowTint = 0.3, -- comme Gold : vers le blanc de 0,3·p
		GlowOmega = 3,
	},
	Fire = {
		Brazier = { Base = 2, Amplitude = 0.7 }, -- f = 0,5·sin 11t + 0,3·sin 23t + 0,2·sin 5t
		EmberFrom = Color3.fromHex("FF5A17"),
		EmberTo = Color3.fromHex("FFA040"),
		EmberBase = 0.2,
		EmberAmount = 0.15,
	},
}

export type TreadmillFX = typeof(TreadmillFX)

return DeepFreeze(TreadmillFX)
