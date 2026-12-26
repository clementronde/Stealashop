--!strict
-- Scènes « home run » et « police » (L-982, Clément 24/12 ; Features.HomeRunScene / …Dev et PoliceScene / …Dev). Caméras, places et
-- durées : Shared/Cutscene/Data, copie conforme du fichier de Clément (docs/claude/cutscenes/cutscenes_donnees.luau). Ici, seulement
-- ce que sa note donne en plus (docs/claude/notes/2026-12-24_cutscenes_home_run_police.md) et les V0 du code.
-- Lu par CutsceneService (serveur), CutsceneController et Controllers/Cutscene (client).
-- Short : le film court du home run (L-1050 point 3, Clément 25/12 ; Features.HomeRunShort / …Dev). Son calcul est Shared/Cutscene/Plan,
-- copie conforme de tools/clement/video/homerun_plan.luau ; ici, les valeurs de sa note (docs/claude/notes/2026-12-25_home_run_v8.md).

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

	Short = {
		-- Secondes depuis le clic. Control, Home : comme Scenes ; Duration : fin de la vue.
		Scenes = {
			HomeRunHitter = { Control = 4.4, Duration = 4.75 },
			HomeRunVictim = { Control = 7.517, Home = 2.967, Duration = 7.85 },
		} :: { [string]: { Control: number, Home: number?, Duration: number } },
		NoItem = 3.15, -- aucun objet à rendre : la vue du frappeur finit là, et il a la main
		Remote = { HomeRunHitter = "HomeRunHitter8", HomeRunVictim = "HomeRunVictim8" } :: { [string]: string }, -- remote Cutscene, `scene`
		LastStart = 0.6, -- V0 de Clément : une première image plus tardive part de là, pour ne jamais sauter le départ
		RestFov = 70, -- champ de vision de Roblox, que le jeu ne change qu'un instant : rendu à la fin
		SpeedLines = { 0.7, 2.7 },
		Item = { Lift = 6, Up = 30, Fall = 6, Back = 1.6, Spin = 260 }, -- l'objet volé après le départ : studs au-dessus des pieds, studs/s, studs/s², studs/s vers le frappeur, degrés/s
		ItemCatch = CFrame.new(35.5, 0, 1), -- du frappeur au repère des clés StolenItem du plan « loin »
		-- Transparences : au-delà d'Unseen, un rayon passe ; dès Glass (V0 : les vitrines des magasins sont à 0,35), une vitre se casse et
		-- toute autre pièce laisse passer. Near : studs entre la personne frappée et une boutique dont les vitres comptent.
		Sight = { Unseen = 0.95, Glass = 0.3, Near = 115 },

		-- Fumée : réglages de chaque genre dans Plan.Emitters ; ici, ce qui dépend de la texture.
		Air = "rbxassetid://120201187840706", -- FX_Air_Doux (l'image ; 73997285799133 est son Decal, L-580)
		SmokeOf = { "ENV_Event_Volcano", "FX_FumeeVolcan_Panache" }, -- planche du volcan : l'image est lue sur son émetteur (Assets/FX/Evenements)
		SmokeRotation = 180,
		SmokeSpin = 35,
		Holders = 4, -- supports par genre, pris à tour de rôle
		HolderSize = 0.2, -- studs, V0
		RingThick = 0.05,

		-- Pièces, par genre de Plan.Chips. Count : réserve (ordinateur, téléphone) ; Colors : à tour de rôle ; sans Colors : celle du mur touché.
		Chips = {
			Speck = { Class = "Part", Count = { 20, 10 }, Colors = { "F7F8FD", "D9DEEE" } },
			Tile = { Class = "Part", Count = { 14, 14 }, Colors = { "E6E9F5", "F7F8FD" } },
			Brick = { Class = "Part", Count = { 18, 9 } },
			Edge = { Class = "Part", Count = { 16, 16 } },
			Shard = { Class = "WedgePart", Count = { 24, 12 }, Colors = { "FFFFFF", "7FD6FF" }, Material = "Glass", Transparency = 0.15 },
			Hole = { Class = "Part", Count = { 6, 6 }, Colors = { "141A33" } },
			Star = { Class = "WedgePart", Count = { 16, 16 }, Colors = { "FFFFFF", "FFFFFF", "FFF3B0", "FFF3B0" }, Material = "Neon" }, -- deux coins par branche
			Coin = { Class = "Cylinder", Count = { 18, 18 }, Colors = { "FFC21A" } },
		} :: { [string]: { Class: string, Count: { number }, Colors: { string }?, Material: string?, Transparency: number? } },
	},
}

export type Cutscene = typeof(Cutscene)

return DeepFreeze(Cutscene)
