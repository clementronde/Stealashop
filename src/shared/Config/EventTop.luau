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
