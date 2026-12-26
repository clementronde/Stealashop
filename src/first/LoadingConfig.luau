--!strict
-- Réglages de l'écran de chargement (ReplicatedFirst, liaison L-177), lus par LoadingScreen (même dossier).
-- Ce module ne dépend pas de ReplicatedStorage/Shared : il tourne avant que Shared soit arrivé chez le client.
-- Valeurs sans mention : celles de L-177. « V0 » : V0 proposé, absent du doc et de la liaison.
-- Textes du joueur en anglais, comme le reste de l'UI (L-036).

export type LoadingConfig = {
	ScreenName: string,
	ScreenWait: number,
	SkipDelay: number,
	MaxDuration: number,
	FadeTime: number,
	TipIntervalMin: number,
	TipIntervalMax: number,
	BarTweenTime: number,
	TipPrefix: string,
	Weights: { Screen: number, Game: number, Assets: number },
	BatchSize: number,
	Preload: { { string } },
	PreloadClasses: { string },
	Tips: { string },
	AuraTip: { From: string, To: string },
	LockTip: { From: string, To: string },
	NightTip: { From: string, To: string },
	MaxWait: number,
	CheckInterval: number,
	DoneAttribute: string,
	ProfileAttribute: string,
	StepOrder: { string },
	StepWeights: { [string]: number },
	StepText: { [string]: string },
	Screens: { string },
	RealPreload: { { string } },
	RealPreloadClasses: { string },
	Break: any,
}

local LoadingConfig: LoadingConfig = {
	ScreenName = "UI_Loading", -- ReplicatedFirst/UI_Loading, l'écran de Clément
	ScreenWait = 1, -- V0 : secondes d'attente de UI_Loading dans ReplicatedFirst ; sans lui, écran Roblox par défaut
	SkipDelay = 5, -- SkipButton visible après 5 s
	MaxDuration = 20, -- fermeture au plus tard 20 s après le départ, même si un chargement bloque
	FadeTime = 0.4, -- fondu de sortie
	TipIntervalMin = 4, -- une astuce au hasard toutes les 4 à 5 s
	TipIntervalMax = 5,
	BarTweenTime = 0.25, -- V0 : tween court de la barre (évite les sauts) ; à 100 %, l'écran attend sa fin
	-- Début gardé devant chaque astuce : repris du texte de Clément (Root.Tip) s'il en a un, sinon celui-ci.
	TipPrefix = '<font color="#FFD23A">TIP:</font> ',
	-- Part de la barre de chaque étape (somme 1), V0 : l'écran lui-même (illustration et logo), le jeu
	-- (game:IsLoaded), puis les assets préchargés en lots.
	Weights = { Screen = 0.1, Game = 0.4, Assets = 0.5 },
	BatchSize = 20, -- V0 : assets par appel à PreloadAsync
	-- Dossiers préchargés après game:IsLoaded(), depuis ReplicatedStorage (absents : sautés).
	Preload = {
		{ "Assets", "UI" },
		{ "Assets", "Icons" },
		{ "Assets", "Animations", "Player" },
	},
	-- Classes préchargées dans ces dossiers (un seul objet par image ou animation), V0.
	PreloadClasses = { "ImageLabel", "ImageButton", "Decal", "Texture", "Animation" },
	-- Astuces de Clément (L-177), corrigées pour le jeu d'aujourd'hui (rééquilibrage v2 : plus de banc ni de
	-- coffre-fort ; vague 58, a187) : 115 caractères au plus.
	Tips = {
		"At night a wall closes the street. Rob the stores before it rises!",
		"Run on your treadmill to get faster. Buy better tools to smash windows faster!",
		"Stores further down the street hold rarer items.",
		"Display stolen items in your shop to earn cash every second.",
		"Guards never enter the safe zone. Reach it before they catch you!",
		"Trails boost your speed. Better weapons hit harder!", -- L-819 (14/12) : auras retirées partout, plus jamais montrée
		"Other players can rob your shop too. Lock it and hit thieves with your bat!",
	},
	-- L-645 (Features.AurasRemoved / AurasRemovedDev, lu par LoadingScreen dès que ReplicatedStorage/Shared est là) : auras
	-- retirées, l'astuce From est remplacée par To. V0 proposé.
	AuraTip = {
		From = "Auras boost your strength, trails boost your speed.",
		To = "Trails boost your speed. Better weapons hit harder!",
	},
	-- Cantin 11/12 (Features.ShopLock à false, V1 candidate ; lu par LoadingScreen comme AuraTip) : verrou de la boutique
	-- éteint, l'astuce From est remplacée par To (sans « Lock »). V0 proposé.
	LockTip = {
		From = "Other players can rob your shop too. Lock it and hit thieves with your bat!",
		To = "Other players can rob your shop too. Hit thieves with your bat!",
	},
	-- Cantin 23/12 (Features.NightStreetOpen / NightStreetOpenDev, lu par LoadingScreen comme AuraTip) : plus de mur la nuit,
	-- l'astuce From est remplacée par To. V0 proposé.
	NightTip = {
		From = "At night a wall closes the street. Rob the stores before it rises!",
		To = "Every store restocks at nightfall and at dawn. Be the first one in!",
	},
	-- a532 (Cantin, 28/11) : vrai déroulé (Features.LoadingReal / LoadingRealDev, lu dès que ReplicatedStorage/Shared
	-- est là ; éteint : le déroulé ci-dessus, inchangé). LoadingFlow (même dossier) suit les étapes de StepOrder.
	MaxWait = 45, -- V0 : au-delà, on entre quand même ; une ligne dans la sortie dit les étapes pas finies
	CheckInterval = 0.1, -- V0 : secondes entre deux relevés des étapes
	-- Attribut du Player posé à la fermeture de l'écran (Skip, fin, MaxWait, écran absent) ; même nom que
	-- Shared/LoadingGate.Attribute (lu par le tuto et l'écran des gains hors ligne).
	DoneAttribute = "LoadingDone",
	-- Cantin 18/12 (Features.ShopHiddenWhileLoading) : à la fermeture, le remote ReplicatedStorage/Remotes/<ShieldRemote> part
	-- vers le serveur (sa boutique devient visible et volable), au plus tôt ShieldSignalAfter s de jeu (time()) : le serveur
	-- refuse un signal reçu moins de PvP.LoadingShield.MinSeconds (3) s après l'arrivée. ShieldRemoteWait : attente du remote.
	ShieldRemote = "LoadingFinished",
	ShieldSignalAfter = 4,
	ShieldRemoteWait = 30,
	ProfileAttribute = "ProfileLoaded", -- posé par DataService (serveur) quand le profil est chargé
	StepOrder = { "Screen", "Game", "Profile", "Character", "Screens", "Stream", "Assets" },
	-- Part de la barre de chaque étape (somme 1), V0.
	StepWeights = { Screen = 0.05, Game = 0.2, Profile = 0.15, Character = 0.1, Screens = 0.1, Stream = 0.1, Assets = 0.3 },
	-- Texte de l'étape en cours : Root.Step de Clément s'il existe, sinon après le pourcentage (repli), V0.
	StepText = {
		Screen = "Loading",
		Game = "Loading the street",
		Profile = "Loading your save",
		Character = "Spawning",
		Screens = "Loading the HUD",
		Stream = "Loading the area",
		Assets = "Loading assets",
	},
	Screens = { "UI_HUD", "UI_Hotbar" }, -- attendus dans le PlayerGui (s'ils sont dans StarterGui), puis préchargés
	-- Ajoutés à Preload et PreloadClasses dans le vrai déroulé : les sons de base de l'UI.
	RealPreload = {
		{ "Assets", "Sounds", "UI" },
	},
	RealPreloadClasses = { "Sound" },
	-- L-1004 (Clément et Cantin 22/12, Features.LoadingBreak) : l'arrivée dans le jeu, LoadingBreak (même dossier). Sans mention :
	-- note de Clément du 22/12 et son film (tools/clement/ui_chargement_film_prep_2026-12-22.luau).
	Break = {
		At = 0.9, -- la casse part à 90 %
		SeenAttribute = "LoadingBreakSeen", -- attribut du Player (ArrivalService) : true, casse déjà vue ; absent : ni casse ni demi-tour
		AvatarAttribute = "LoadingBreakAvatar", -- attribut du Player (ArrivalService) : avatar complet (vêtements, accessoires)
		SeenRemote = "LoadingBreakSeen", -- remote, à la fin de la casse
		PrepareWait = 2.5, -- V0 : passé ce temps après 90 %, demi-tour seul si l'avatar, la zone ou les images ne sont pas là
		Guard = 9, -- V0 : s après le début (ou 100 %), on entre dans le jeu quoi qu'il arrive
		StreamWait = 5, -- V0 : délai donné à RequestStreamAroundAsync (devant et derrière le joueur)
		StillTime = 0.3, -- V0 : le personnage ne bouge plus depuis ce temps (posé par le serveur)
		MovedLimit = 2, -- V0 : studs ; plus loin, le serveur l'a déplacé : la séquence s'arrête
		AnimationDelay = 0.4,
		AnimationSpeed = 1.25,
		HoldBeforeEnd = 0.15, -- V0 : dernière pose tenue (s d'animation avant sa fin)
		StickTime = 0.08, -- V0 : un morceau saisi rejoint la main sans saut
		DropAfter = 0.27, -- derniers morceaux, après le 3e Release (vers 3,2 s)
		TurnAfter = 0.43, -- demi-tour, après le 3e Release (image 84 du film, 3,36 s)
		TurnTime = 1.2,
		LeaveFade = 0.2, -- fondu du SKIP et de la fin
		-- Clément 25/12 (docs/claude/notes/2026-12-25_chargement_sons.md) : [moment][rang] = Sound de ReplicatedStorage/<SoundFolder>, volume
		-- réglé sur l'objet. Grab, Release, Turn, Done : pas de son. Absents : la casse est muette.
		SoundFolder = { "Assets", "Sounds", "UI" },
		Sounds = {
			Impact = { "Loading_GlassHit1", "Loading_GlassHit2" },
			Drop = { "Loading_GlassBreak" },
		} :: { [string]: { string } },
		SoundStop = 0.1, -- SKIP : le son en cours se tait en 0,1 s
		StepBack = 1.6, -- l'animation recule le joueur d'autant : centre du demi-tour
		StepBackMax = 2.5, -- V0 : borne du recul du vrai personnage
		GroundReach = 8, -- V0 : le sol se cherche jusqu'à ces studs sous le bassin
		GroundStep = 0.5, -- V0 : même sol, à ces studs près
		BodyBox = { 2.5, 3, 2.5 }, -- V0 : place libre demandée pour reculer le vrai personnage
		HeadHeight = 1.5, -- hauteur du point suivi par la caméra de jeu
		CameraRadius = 0.45, -- comme Config/Camera.WallClearance
		SeeThrough = 0.25, -- comme Config/Camera.WallIgnoreTransparency
		Camera = {
			Aspect = 844 / 390, -- téléphone sur lequel la vitre est découpée
			FrontAngle = 10,
			FrontDistance = 16.6,
			FrontFov = 40,
			FrontEye = 0.2,
			FrontAim = -0.1,
			BackDistance = 12.5,
			BackFov = 70,
			BackEye = 4.5,
			BackAim = 1.5,
		},
		-- V0, à confirmer par Clément : chute d'un morceau (hauteurs d'écran par s², écart vers l'extérieur, degrés par s).
		Fall = { Gravity = 4.5, Push = 0.35, Spin = 60, Time = 0.8 },
	},
}

table.freeze(LoadingConfig.Weights)
table.freeze(LoadingConfig.StepOrder)
table.freeze(LoadingConfig.StepWeights)
table.freeze(LoadingConfig.StepText)
table.freeze(LoadingConfig.Screens)
for _, path in LoadingConfig.RealPreload do
	table.freeze(path)
end
table.freeze(LoadingConfig.RealPreload)
table.freeze(LoadingConfig.RealPreloadClasses)
for _, path in LoadingConfig.Preload do
	table.freeze(path)
end
table.freeze(LoadingConfig.Preload)
table.freeze(LoadingConfig.PreloadClasses)
table.freeze(LoadingConfig.Tips)
table.freeze(LoadingConfig.AuraTip)
table.freeze(LoadingConfig.LockTip)
table.freeze(LoadingConfig.NightTip)
table.freeze(LoadingConfig.Break.SoundFolder)
for _, files in LoadingConfig.Break.Sounds do
	table.freeze(files)
end
table.freeze(LoadingConfig.Break.Sounds)
table.freeze(LoadingConfig.Break.Camera)
table.freeze(LoadingConfig.Break.Fall)
table.freeze(LoadingConfig.Break)

return table.freeze(LoadingConfig)
