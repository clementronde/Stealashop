--!strict
-- Scènes « home run » et « police » (L-982, Clément 24/12 ; Features.HomeRunScene / …Dev et PoliceScene / …Dev). Caméras, places et
-- durées : Shared/Cutscene/Data, copie conforme du fichier de Clément (docs/claude/cutscenes/cutscenes_donnees.luau). Ici, seulement
-- ce que sa note donne en plus (docs/claude/notes/2026-12-24_cutscenes_home_run_police.md) et les V0 du code.
-- Lu par CutsceneService (serveur), CutsceneController et Controllers/Cutscene (client).

local DeepFreeze = require(script.Parent.DeepFreeze)

local Cutscene = {
	Lead = 0.35, -- s, V0 : entre la décision du serveur et la première image, pour que les deux joueurs partent à la même heure
	LateMax = 1, -- s, V0 : message, avatars ou animations arrivés plus tard que ça : pas de scène, le jeu d'aujourd'hui
	EndMargin = 0.5, -- s, V0 : passé la durée prévue, tout est rendu de force
	StreamTime = 4, -- s, V0 : attente au plus de RequestStreamAroundAsync, lancé dès la décision
	HomeWait = 3, -- s, V0 : retour à la boutique qui n'aboutit pas (PlotService attend le chargement 2 s au plus) : libéré quand même

	-- Secondes depuis la première image. Control : « main rendue » ; Home : le serveur ramène le joueur dans sa boutique (home run :
	-- entre 5,62 et 7,93 ; police : 4,55).
	Scenes = {
		HomeRunHitter = { Control = 8.067 },
		HomeRunVictim = { Control = 10.2, Home = 5.65 },
		Police = { Control = 6.733, Home = 4.55 },
	} :: { [string]: { Control: number, Home: number? } },

	SafeAttribute = "CutsceneSafe", -- Player : dans une scène (posé et retiré par CutsceneService, lu par GuardService, CarryService et StoreHeistService)
	SpeedKey = "Cutscene", -- StatsService.SetSpeedModifier
	StealRefused = "This player can't be robbed for a few seconds!", -- V0 : voleur refusé pendant la scène de sa victime

	-- Ce que Clément pose (dossier ReplicatedStorage/Assets/Cutscenes, animations du contrat). Un seul absent : pas de scène.
	Folder = { "Assets", "Cutscenes" },
	Needs = {
		HomeRun = {
			Models = { "FX_HomeRunPlanet", "FX_HomeRunClouds", "FX_HomeRunMiniMap", "FX_HomeRunSign", "Stars", "FaceScared", "FaceSad" },
			Player = { "HomeRunHitter", "HomeRunThiefSeen", "HomeRunVictim", "HomeRunSpace", "HomeRunCrash" },
			Police = {},
		},
		Police = {
			Models = { "FX_CatchCage", "FaceScared", "FaceSad" },
			Player = { "PoliceCaught", "PoliceHome" },
			Police = { "PoliceCatchScene" },
		},
	} :: { [string]: { Models: { string }, Player: { string }, Police: { string } } },
	Cop = "NPC_Police", -- Assets/Guards
	Bat = "TOOL_Batte", -- Assets/Tools

	GlassAt = 3.5, -- marqueur Glass : la vitre Pane_FL éclate au passage du corps
	SparkAt = 5.51, -- l'étincelle dans le ciel, là où la personne disparaît (vue du frappeur)
	Spark = "FX_HomeRunSpark", -- V0 : effet facultatif de Clément (Assets/Cutscenes), absent le 24/12 : rien
	ItemHeight = 2.4, -- studs : hauteur de l'objet volé dans la scène
	SpaceScale = 0.25, -- la copie du joueur dans la vue de l'espace
	SpaceWorld = 1 / 20, -- la petite map, la planète et la caméra de cette vue
	FaceFrames = 4 / 60, -- s : un visage remplace l'autre en 4 images
	White = Color3.fromHex("#FFFCED"),

	-- Traits de vitesse : nombre et angle de la note ; le reste, V0 (en parts de l'écran, une part de largeur par seconde).
	Lines = {
		Count = 14,
		PhoneCount = 8,
		Tilt = 8, -- degrés
		Color = Color3.fromRGB(255, 255, 255),
		Night = Color3.fromRGB(24, 32, 78), -- « quelques-uns bleu nuit » : un sur NightEvery
		NightEvery = 5,
		Transparency = 0.2,
		Length = { 0.16, 0.42 },
		Thick = { 0.004, 0.011 }, -- part de la hauteur
		Speed = 5,
	},
}

export type Cutscene = typeof(Cutscene)

return DeepFreeze(Cutscene)
