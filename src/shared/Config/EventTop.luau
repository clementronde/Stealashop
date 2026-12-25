--!strict
-- Affichage des événements en haut de l'écran (L-1030, Clément et Cantin 23/12 ; Features.EventTop / EventTopDev) : valeurs de
-- EventTopController et de Controllers/EventTop. Règles : docs/claude/notes/2026-12-23_poses_soir/evenements_en_haut.md ; tout ce
-- qui vient de cette note est repris tel quel, le reste est marqué V0. Couleurs, icônes, noms et largeurs sont dans l'écran de
-- Clément (UI_EventTop.Looks), jamais ici.
-- Unités : secondes ; px de l'écran entier.

local DeepFreeze = require(script.Parent.DeepFreeze)

local EventTop = {
	Screen = "UI_EventTop",

	-- Rangée ---------------------------------------------------------------------------------------------
	-- DeviceScale selon la hauteur de l'écran : attributs ScalePhone, ScaleLarge et ScaleFull aux hauteurs PhoneHeight (V0),
	-- LargeHeight et FullHeight ; entre deux, en ligne droite (V0) ; au-delà de FullHeight, en proportion (V0).
	PhoneHeight = 390,
	LargeHeight = 710,
	FullHeight = 1080,
	-- Bord du haut : attributs TopSmall (largeur SmallWidth et moins), TopPhone (écran de moins de BigHeight px de haut, V0), TopLarge,
	-- TopTv (console). Largeur : attributs MaxWidthSmall à SmallWidth, MaxWidthPhone à PhoneWidth et au-delà.
	SmallWidth = 667,
	PhoneWidth = 844,
	BigHeight = 600,
	FullCards = 1, -- jusqu'à 1 effet : carte complète
	ShortCards = 3, -- 2 ou 3 : cartes courtes ; 4 et plus : tuiles
	-- Sous la rangée : 8 px (fois l'échelle), jamais plus haut que UnderMin ; l'alerte de vol, TheftGap px plus bas (62).
	UnderGap = 8,
	UnderMin = 60,
	TheftGap = 2,
	ListTime = 5, -- V0 : la liste ouverte d'un appui se referme seule

	-- Annonces -------------------------------------------------------------------------------------------
	-- Boosts reçus dans la même demi-seconde : une seule annonce. Un thème écrit ses boosts puis lui-même, un message à la fois
	-- (AdminAbuseService.startTheme) : chaque arrivée rouvre la demi-seconde, BatchMax en tout (V0).
	BatchTime = 0.5,
	BatchMax = 2,
	MinLeft = 2, -- V0 : moins de 2 s de reste, plus d'annonce
	ThemeGap = 5, -- V0 : un boost du thème, à son facteur, qui finit à moins de 5 s de lui vient de lui (mêmes messages)
	JoinGrace = 2, -- V0 : ce qui tourne déjà quand le joueur arrive n'est pas annoncé
	AnnounceTime = 3,
	SameEnd = 2, -- V0 : deux fins à moins de 2 s l'une de l'autre = « même durée »
	-- Échelle selon la largeur de l'écran ; en ligne droite entre deux largeurs, en proportion au-delà (V0).
	AnnounceScale = { { 667, 0.86 }, { 844, 1 }, { 1024, 1.2 }, { 1366, 1.3 }, { 1920, 1.75 } } :: { { number } },
	-- Titre de StartEvent : largeur = attribut TitleWidth, milieu à TitleLeft + TitleWidth / 2. Sans l'attribut (boosts) : CharWidth px
	-- par lettre, TitleMax au plus (V0, l'écart des titres de Clément : DISCO 124, METEOR SHOWER 254).
	TitleLeft = 112,
	CharWidth = 25,
	TitleMax = 254,

	-- Animations -----------------------------------------------------------------------------------------
	PanelFrom = 0.25,
	PanelTime = 0.28,
	PartFrom = 0.4,
	PartTime = 0.2, -- cartes et lignes
	TitleTime = 0.24,
	PartGap = 0.12,
	LeaveTime = 0.2,
	CardFrom = 0.5,
	CardTime = 0.3,
	CardGap = 0.1,
	GlideTime = 0.3,
	LastSeconds = 10,
	BeatFrom = 1.05,
	BeatTime = 0.3, -- V0 : retour de 1,05 à 1

	-- Fourgon : code prêt, éteint. Sa carte attend l'accord de Clément (bannière coupée depuis le 02/12, L-598).
	VanCard = false,

	-- L-1053 (Clément 25/12, Features.TopAnnounceV4 ; docs/claude/notes/2026-12-25_annonces_haut_ecran_v4.md) : entrées de zone et
	-- annonces, avec les écrans de Clément du 25/12 seulement (Looks.<Id>.AnnounceTitle ; ZoneName.Look et Name_Zone<n>). Ses valeurs,
	-- sauf celles marquées V0. Écrans d'avant : celles du dessus.
	V4 = {
		-- Mouvements du haut (UI/TopMotion)
		RiseTime = 0.28, -- l'ancienne monte hors de l'écran : Quad, In
		NextDelay = 0.12, -- la nouvelle part après l'ancienne
		DropTime = 0.36, -- elle descend : Back, Out…
		DropBack = 1.2, -- … léger : dépassement de sa note du matin (celui de Roblox : 1,7)
		GlideTime = 0.22, -- ce qui est dessous glisse : Quad, Out
		FadeTime = 0.15, -- mouvements réduits : simple fondu
		-- Entrée de zone
		ZoneSettle = 0.25, -- s dans la zone avant qu'elle vienne
		ZoneAgain = 10, -- s avant de remontrer la même
		-- Annonce d'événement
		AnnounceTime = 6,
		AnnounceScale = { { 667, 0.86 }, { 844, 1 }, { 1024, 1.2 }, { 1366, 1.3 }, { 1920, 1.6 } } :: { { number } },
		LineWidth = 54, -- px d'une copie de BoostList : « ×1.5 » seul
		NoMutationDrop = 8, -- px : sans mutation, tout descend
		OfferWait = 0.6, -- V0 : au plus, elle laisse sortir une offre d'achat avant de descendre (comme l'entrée de zone)
		VaultFall = 2.95, -- s : chute du coffre (fortune_vault_arrivee.md), son annonce vient après
		SceneMax = 15, -- V0 : au plus, l'annonce d'un camion ou d'un coffre attend la fin de sa scène
		WaitMax = 15, -- V0 : annonce encore dans la file du haut (longs messages) : la pastille se montre sans l'attendre
		-- L'emblème file en bas à droite
		TextFade = 0.16,
		FlyTime = 0.55,
		FlyBend = 0.8, -- V0 : courbe de l'arc ; 0 : tout droit, 1 : d'abord tout à droite, puis en bas
		LandTime = 0.18,
		LandFrom = 1.2, -- V0 : hauteur du petit rebond
		-- Pastilles : l'icône de l'événement est la plus à droite, son temps dessous. Téléphone : px depuis le coin bas droit. Ailleurs :
		-- la pastille de Clément, 57,7 px à 1920 × 1080 ; son temps en part de l'icône (y 965 à 987 sous une icône qui finit à 960,8).
		Corner = {
			Icon = 36.5,
			X = -121,
			Y = -58,
			Cells = 3, -- téléphone : cases en tout, puis « +N » dans la dernière
			MinCells = 2, -- barre d'outils trop près : l'événement et « +N »
			Gap = 8, -- px gardés avec le bouton de saut, la barre d'outils et « Night in »
			PhoneTime = { Height = 0.329, Gap = 0.048 }, -- 12 px, 1,75 px plus bas
			Time = { Height = 0.381, Gap = 0.072 },
		},
		More = "+%d",
		MoreName = "%d MORE", -- V0 : nom dans la bulle de « +N »
	},

	-- Événements live sans apparence dans Looks (Config/LiveEvents, formats sans effet chiffré) : carte aux couleurs de CardFull,
	-- telle que Clément l'a posée, image de leur ancienne pastille, nom de Config/LiveEvents. Lignes d'effet et largeurs V0. Un dossier
	-- Looks.Event_<Id> de Clément les remplace.
	Events = {
		ItemRain = { Effect = "GRAB THE ITEMS", Width = 254 },
		HillKing = { Effect = "HOLD THE FLAG", Width = 296 },
		Countdown = { Effect = "GET READY", Width = 296 },
		PotionRain = { Effect = "MORE POTIONS", Width = 254 },
	} :: { [string]: { Effect: string, Width: number } },

	-- Textes du jeu (anglais), ceux de la maquette ; Sources (la liste) : V0 d'après « ×2 EVENT · ×2 AD ».
	Texts = {
		Zone = "ZONE %d",
		More = "+%d",
		EndsIn = "%s ENDS IN",
		Over = "%s IS OVER! YOU GOT:",
		Mutation = "STOLEN ITEMS CAN TURN %s",
		MutationTag = "%s ITEMS",
		Event = "EVENT",
		Server = "SERVER",
		Ad = "AD",
		Boost = "BOOST",
		Separator = " · ",
	},
}

export type EventTop = typeof(EventTop)

return DeepFreeze(EventTop)
