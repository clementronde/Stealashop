--!strict
-- Moments et petite pluie des zones (L-1038, Clément 24/12 ; Features.ZoneCalmMoments, ZoneAmbience) : quand ils partent
-- (ZoneLifeController). Durées et distances de Clément : docs/claude/notes/2026-12-24_zones_vivantes.md, sauf celles marquées V0.
-- Ce qu'on voit (gestes, tailles, couleurs) est dans Shared/ZoneLife, son module, jamais ici. Unités : secondes, studs.

local DeepFreeze = require(script.Parent.DeepFreeze)

export type Moment = {
	Make: string, -- fonction de Shared/ZoneLife
	Model: string, -- dans ReplicatedStorage/Assets/FX/ZoneLife
	Pieces: { string }, -- pièces que la fonction attend, chacune avec son attribut Offset : il en manque une, rien ne part
	From: "Middle" | "Origin", -- repère de l'objet, fonction de Shared/ZoneLife : milieu des deux magasins, ou attribut de la zone
	Layers: { string }?, -- la pluie : boîtes d'émission (ParticleEmitter et attributs de LayerAttributes)
	Off: boolean?, -- pas encore validé par Clément : ne part jamais. Le rallumer = retirer ce mot de sa ligne
}

local ZoneMoments = {
	-- Zone → ce qui y passe ; une zone validée de plus par Clément : une ligne. Deux dans la même zone : jamais ensemble, et la
	-- première de la liste passe devant quand les deux peuvent partir.
	Zones = {
		[1] = { { Make = "Umbrella", Model = "FX_Umbrella", From = "Middle", Pieces = { "Red", "White", "Shaft", "Handle" } } },
		[2] = { {
			Make = "Crab",
			Model = "FX_Crab",
			From = "Middle",
			Pieces = { "Shell", "Belly", "Eyes", "Pupils", "LegsA", "LegsB", "ArmR", "ArmL", "ClawR", "ClawL" },
		} },
		[3] = { {
			Make = "Sleigh",
			Model = "FX_Sleigh",
			From = "Middle",
			Pieces = { "Body", "Runners", "Sack", "SantaRed", "SantaSkin", "SantaWhite", "Deer", "Nose", "Antlers", "Harness", "Legs" },
		} },
		[4] = { {
			Off = true, -- 24/12 : pas validé
			Make = "Pterodactyl",
			Model = "FX_Pterodactyl",
			From = "Middle",
			Pieces = { "Body", "Beak", "Eyes", "Wing1R", "Wing1L", "Bone1R", "Bone1L", "Wing2R", "Wing2L", "Bone2R", "Bone2L" },
		} },
		[5] = { {
			Make = "Rover",
			Model = "FX_Rover",
			From = "Middle",
			Pieces = { "Body", "Gold", "Panels", "Antenna", "Head", "Lenses", "Pupils", "Tyre", "Rim" },
		} },
		[6] = { { Make = "Amphora", Model = "FX_Amphora", From = "Middle", Pieces = { "Clay", "Black", "Pattern" } } },
		[7] = { {
			Make = "PaperCrane",
			Model = "FX_PaperCrane",
			From = "Middle",
			Pieces = { "Body", "Neck", "Beak", "Tail", "WingR", "WingL", "EdgeR", "EdgeL" },
		} },
		[8] = { {
			Make = "Hamster",
			Model = "FX_Hamster",
			From = "Middle",
			Pieces = { "Ring", "Glass", "Body", "Cream", "Black", "PawsA", "PawsB" },
		} },
		[9] = { { Make = "Shield", Model = "FX_Shield", From = "Middle", Pieces = { "Red", "Cream", "Iron" } } },
		[10] = { { Make = "DryGrass", Model = "FX_DryGrass", From = "Origin", Pieces = { "Light", "Dark", "Puff" } } },
		[11] = {
			{ Make = "Rain", Model = "FX_Rain", From = "Origin", Pieces = { "Puddle", "Ripple", "Crown" }, Layers = { "Near", "Curtain", "Back" } },
			{
				Make = "BabyDragon",
				Model = "FX_BabyDragon",
				From = "Middle",
				Pieces = { "Body", "Belly", "Spikes", "Eyes", "Pupils", "WingR", "WingL", "BoneR", "BoneL" },
			},
		},
		[12] = { {
			Make = "MantaRay",
			Model = "FX_MantaRay",
			From = "Middle",
			Pieces = { "Back", "Belly", "Horns", "Eyes", "Tail", "Wing1R", "Wing1L", "Under1R", "Under1L", "Wing2R", "Wing2L", "Under2R", "Under2L" },
		} },
	} :: { [number]: { Moment } },
	LayerAttributes = { "Alive", "Near", "Far", "Width", "Height" },

	StayTime = 8, -- dans la zone depuis
	GuardRange = 90, -- un vigile qui poursuit quelqu'un plus près : rien
	GapMin = 60, -- depuis la fin du dernier moment, au hasard entre les deux
	GapMax = 100,
	RainFirst = 180, -- première pluie au plus tôt, depuis l'arrivée dans le jeu (V0 : « après 3 minutes au plus tôt »)
	RainGapMin = 8 * 60, -- d'une pluie à la suivante, au hasard entre les deux
	RainGapMax = 12 * 60,
	RainMinQuality = 4, -- qualité graphique réglée à la main à 1, 2 ou 3 : pas de pluie

	PollTime = 1, -- V0 : entre deux regards quand rien ne passe (aucun travail par image)
	CheckTime = 0.25, -- V0 : entre deux regards aux conditions pendant un moment
	OriginRetry = 5, -- V0 : repère de la zone pas encore là (streaming)

	-- Commande de chat « /moment » (ZoneMomentTriggerService ; Studio et jeu DEV, admins) : attribut du Player, un nombre qui
	-- change à chaque demande ; le client joue le moment de sa zone sans attendre (deux dans la zone : l'un, puis l'autre), ou dit
	-- ce qui l'empêche.
	TestAlias = "/moment",
	TestAttribute = "ZoneMomentTest",
	Messages = {
		Playing = "Zone %d moment: %s.",
		Refused = "Zone %d: no moment now, %s.",
	},
}

export type ZoneMoments = typeof(ZoneMoments)

return DeepFreeze(ZoneMoments)
