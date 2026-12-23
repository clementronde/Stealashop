--!strict
-- Cinématique d'ouverture d'un colis sur son rayon (vague 62, a204 ; décision de Cantin et Clément du 2026-11-15 ;
-- liaison L-198). Lu par RevealController et Controllers/Reveal (client). Aucune règle de jeu ici : la durée maximale
-- de la phase (RevealMaxSeconds), la protection de l'ouvreur, le tirage, le poids et l'attribut CeilingBroken sont
-- décidés par le serveur (a202, a203). Ici : ce que tout le monde voit, et la caméra de l'ouvreur.
-- Toutes les valeurs sont des V0 proposés, absents du doc. Unités : secondes, studs.

local DeepFreeze = require(script.Parent.DeepFreeze)

local Reveal = {
	-- Rig de caméra de Clément (facultatif) : ReplicatedStorage/<RigPath> = un Model avec un AnimationController et son
	-- Animator, une pièce CameraPart (la caméra suit son CFrame), une pièce ItemAnchor (où se tient l'objet, pivot en bas
	-- au centre) et un dossier Animations (noms : Contract/Animations.Reveal). Le code en pose une copie locale, ItemAnchor
	-- sur l'emplacement du rayon, sa face avant (−Z, LookVector) tournée vers l'allée du magasin.
	RigPath = { "Assets", "Cinematics", "CAM_Reveal" },
	CameraPart = "CameraPart",
	ItemAnchor = "ItemAnchor",
	OpenPrefix = "Open", -- Open<Rareté> : OpenCommon … OpenSecret (OpenDivine), ids de Config/Rarities
	GrowPrefix = "Grow", -- Grow<Classe> : GrowSmall, GrowLarge, GrowColossal (classe envoyée par le serveur)
	-- Une animation dont la longueur est encore 0 au bout de AnimLoadWait s (pas publiée au nom du groupe, id faux) :
	-- son étape passe au repli codé.
	AnimLoadWait = 0.6,

	-- Repli codé (rig ou animation absente) : mêmes étapes et mêmes marqueurs, à ces instants.
	Fallback = {
		OpenAt = 0.45, -- le colis s'ouvre (marqueur Open)
		RevealAt = 0.9, -- l'objet apparaît (Reveal)
		OpenEnd = 1.5, -- fin de l'étape d'ouverture
		PopTime = 0.3, -- l'objet sort de 0,2 à sa taille de départ (Back Out), au Reveal
		GrowTime = { Small = 0.8, Large = 1.6, Colossal = 2.4 }, -- de Grow à Top
		ExplodeAt = 0.65, -- Explode, en part de la croissance (le plafond saute avant la fin)
		LandHold = { Small = 0.9, Large = 1.1, Colossal = 1.6 }, -- de Top à Land (fin)
		Spin = 0.6, -- radians par seconde : l'objet tourne doucement sur lui-même après le Reveal
	},
	-- Plafond côté client : une scène ne dure jamais plus que cela (marqueur Land jamais atteint, animation bloquée).
	-- À garder SOUS le RevealMaxSeconds du serveur, par classe (le serveur finit de toute façon au sien).
	MaxSeconds = { Small = 6, Large = 8, Colossal = 10 },
	-- Après Land, l'objet local reste en place jusqu'au RevealEnded du serveur (l'objet passe alors sur la tête de
	-- l'ouvreur), au plus HoldMax s.
	HoldMax = 2,
	-- Taille de départ de la croissance (Scale du serveur = taille finale) ; plus petit si Scale l'est. a418, V0 (décision de
	-- Cantin 23/11, variante A2) : 2 (avant 1) = la taille de 10 kg (Weight.Reference) : comme avant, un objet de 10 kg ou
	-- moins ne grandit pas, la dernière silhouette de l'ouverture est déjà à sa taille, et la caméra ne fait pas 7 → 14 studs.
	StartScale = 2,
	PopFrom = 0.2,

	-- Caméra de l'ouvreur (repli codé ; avec l'animation, elle suit CameraPart, écart à ItemAnchor × taille).
	Camera = {
		-- a418 (variante A2) : Distance, Height et MinScale inchangés ; l'objet de base (×2) met la caméra à 14 studs, près de
		-- celle de l'ouverture (Config/Unbox.New.Camera : 11 studs) ; un mur ou un rayon la rapproche (Unbox.Clear, L-234).
		Distance = 7, -- devant l'objet, côté allée, pour une taille 1
		Height = 2.2, -- au-dessus du bas de l'objet, pour une taille 1
		LookHeight = 0.55, -- point visé : en part de la hauteur de l'objet
		MinScale = 0.7, -- la caméra ne s'approche pas plus que pour un objet de cette taille
		Smooth = 7, -- lissage du repli (plus grand = plus vif)
		BlendIn = 0.5, -- passage de la caméra du joueur à la cinématique, et d'une étape à l'autre
		-- Colossal, après Explode : la caméra sort du magasin, côté rue, vue de loin.
		FarBack = 26, -- studs devant la vitrine, plus 1,2 × la hauteur de l'objet
		FarUp = 14, -- studs au-dessus du sol, plus 0,6 × la hauteur de l'objet
	},
	-- f70c4 (Cantin, 18/11 : « retour au jeu fluide car fin anim trop brusque ») : à Land, l'ouvreur reprend la main
	-- tout de suite (caméra du jeu rendue, HUD rendu, RevealDone au serveur qui le libère), mais ce qu'il voit glisse en
	-- Time s du dernier plan vers la caméra du jeu, tournée derrière le perso (son inclinaison et son zoom d'avant la
	-- cinématique) ; champ de vision et bords d'UI_Unbox en fondu en même temps. Mort, départ, nouvelle cinématique,
	-- autre caméra scriptée : fin immédiate. 0 = d'un coup, comme avant.
	Return = {
		Time = 0.8, -- V0 : s
		Margin = 0.6, -- V0 : studs gardés devant un mur entre la tête du perso et la caméra (L-234)
		PitchMin = -1.1, -- V0 : radians (−63°) : inclinaison d'avant la cinématique bornée à cela…
		PitchMax = 0.2, -- V0 : … et à cela (+11°)
		-- f70c4, 2e passe (Play de fusion71) : le champ de vision revient en FovTime s (avant que la poursuite ou un
		-- autre code le reprenne : il décide alors, sans à-coup) ; un obstacle qui a rapproché la caméra la laisse
		-- s'éloigner à OutSpeed studs/s au plus (pas de saut), le retour finissant au plus Settle s après Time.
		FovTime = 0.2, -- V0 : s
		OutSpeed = 25, -- V0 : studs/s
		Settle = 0.5, -- V0 : s
	},
	-- HUD masqué chez l'ouvreur (Controllers/UI/HudMask) : seuls ces écrans restent (UI_Escape : le flash de la
	-- révélation, UiFeelController.RevealFlash, Épique et plus). Jamais touchés : HeistFeel.NeverMask.
	MaskKey = "Reveal",
	KeepScreens = { "UI_Escape", "UI_Unbox" }, -- UI_Unbox : le fondu des bords de la nouvelle ouverture (vague 73, L-246)
	FlashMinRarity = "Epic", -- flash et zoom d'UI_Escape chez l'ouvreur au Reveal, à partir de cette rareté

	-- Spectateurs : la scène se joue dans le monde (sans toucher leur caméra) s'ils sont à moins de cette distance.
	SpectatorMaxDistance = 300,

	-- Billboard au-dessus de l'objet, au Reveal : copie de BB_Reveal (Assets/UI, facultatif : ItemName, Rarity,
	-- Weight, Mutation) ; sans lui, un billboard V0 du code (mêmes noms).
	Board = "BB_Reveal",
	BoardV0Size = { X = 240, Y = 72 }, -- pixels
	BoardOffset = 1.5, -- studs au-dessus du haut de l'objet

	-- L-568 (Features.RevealCardV2 / RevealCardV2Dev ; Controllers/Reveal/Card) : la carte BB_Reveal se lit dans l'ordre,
	-- NEW! à la première obtention, HUD caché au moment fort, carte posée sur le haut de l'objet. Coupé : comme avant.
	Card = {
		Lines = "Lines", -- cadre des lignes de BB_Reveal (sans lui : les enfants directs du billboard)
		NewBadge = "NewBadge", -- « NEW! » : montré seulement si l'ouvreur n'a pas encore cet objet dans son Index
		OrderAttribute = "RevealOrder", -- attribut de Clément sur chaque ligne (1, 2, 3…) ; absent : avec les dernières
		StaggerAttribute = "RevealStagger", -- attribut du billboard (s entre deux lignes)
		PopAttribute = "RevealPop", -- attribut du billboard (taille de départ de chaque ligne)
		Stagger = 0.065, -- repli de RevealStagger (s), la valeur de Clément (L-568)
		Pop = 1.12, -- repli de RevealPop, la valeur de Clément (L-568)
		FadeTime = 0.1, -- s : fondu d'une ligne (L-568)
		PopTime = 0.1, -- s : UIScale de Pop à 1, Back Out (L-568)
		ScaleName = "RevealPopScale", -- UIScale posé par le code sur une ligne qui n'en a pas (retiré à la fin)
		-- Carte de Clément dont la hauteur est en studs (Size.Y.Scale) : son bas sur le haut de l'objet (offset = la moitié
		-- de sa hauteur, 1,9 stud pour 3,8) au lieu de BoardOffset ; carte en pixels (repli du code) : BoardOffset.
		LiftHalfHeight = true,
		-- HUD caché chez l'ouvreur au moment fort (Controllers/UI/HudMask, masque inverse : seuls ces écrans sont cachés,
		-- UI_TheftAlert, UI_Escape, UI_Chase, UI_Tutorial, UI_TutorialFocus, UI_Unbox et UI_Admin ne sont jamais touchés),
		-- posé au Reveal et retiré au bout de FocusSeconds[rareté] (ou à la fin de la scène). Jamais pendant une poursuite.
		FocusKey = "RevealFocus",
		FocusHide = {
			"UI_HUD",
			"UI_Hotbar",
			"UI_Toast",
			"UI_Notify",
			"UI_Announce",
			"UI_EventBanner",
			"UI_EventTop",
			"UI_ZoneBanner",
			"UI_HelpInvite",
		},
		FocusAlso = { "UI_Toast", "UI_Notify" }, -- écrans de HeistFeel.NeverMask que ce masque cache quand même (HudMask Also)
		-- V0 proposé (02/12) : secondes de HUD caché par rareté ; absente (Commun, Peu commun) : rien n'est caché.
		FocusSeconds = {
			Rare = 0.3,
			Epic = 0.6,
			Legendary = 0.9,
			Mythic = 1.2,
			Secret = 1.5,
			Divine = 1.5,
		},
	},

	-- Sons (Assets/Sounds, sous-dossiers permis ; absents : rien). Noms du relevé de la vague 31.
	Sounds = {
		Open = "Unbox_Open",
		Reveal = "Unbox_UpgradePop",
		Confetti = "Unbox_Confetti",
		-- Vague 72 (a246, L-229 B) : le plafond qui saute (avant : Glass_BreakShatter), puis ses débris DebrisDelay s après.
		Explode = "Ceiling_Crash",
		Debris = "Ceiling_Debris",
		DebrisDelay = 0.25, -- V0
		-- Début de l'étape Grow<Classe> et marqueur Land, par classe de taille.
		Grow = { Small = "Reveal_GrowSmall", Large = "Reveal_GrowLarge", Colossal = "Reveal_GrowColossal" },
		Land = { Small = "Reveal_Land", Large = "Reveal_Land", Colossal = "Reveal_LandColossal" },
		-- Au Reveal, en plus de Unbox_UpgradePop : Low jusqu'à Rare, Mid à partir de MidFrom (Épique), High à partir
		-- de HighFrom (Légendaire, Mythique, Secret, Divine).
		RarityLow = "Reveal_RarityLow",
		RarityMid = "Reveal_RarityMid",
		RarityHigh = "Reveal_RarityHigh",
		RarityMidFrom = "Epic",
		RarityHighFrom = "Legendary",
		-- Vague GC2 (a279, L-229 « boutons de fin qui montent ») : fin de l'ouverture chez l'ouvreur (Land), quand le
		-- HUD masqué revient à l'écran ; 2D. V0 proposé (Cantin, 2026-11-23) : l'ouverture n'a pas d'écran de boutons
		-- à elle, le retour du HUD en tient lieu.
		HudBack = "UI_Whoosh",
	},
	RevealFx = "FX_ShelfReveal", -- Assets/FX : émetteurs lancés au Reveal, aux couleurs de la rareté
	RevealEmit = 30, -- particules par émetteur (attribut EmitCount d'un émetteur, s'il y en a un, passe avant)

	-- Plafond du magasin (enfants facultatifs du magasin PNJ : Ceiling, CeilingFractured avec Shard_01…).
	Ceiling = {
		Attribute = "CeilingBroken", -- posé par le serveur sur le magasin (vrai pendant CeilingRepairSeconds)
		Name = "Ceiling",
		Fractured = "CeilingFractured",
		ShardPrefix = "Shard_",
		-- Plafond qui n'est qu'une pièce (greybox) : ces pièces du magasin (début du nom) sont cachées avec lui,
		-- sans quoi le toit reste au-dessus du trou. Un Ceiling en Model de Clément : rien d'autre n'est caché.
		GreyboxAlsoHide = { "RoofSlab", "CeilingLight_", "AC_" },
		-- Plafond cassé à l'écran sans CeilingBroken du serveur (attribut absent, ou pas encore arrivé) : remis au
		-- bout de LocalHold s.
		LocalHold = 8,
		-- Attribut arrivé avant la scène qui doit le casser : on attend son Explode, au plus PendingWait s (pas moins que
		-- MaxSeconds.Colossal : un serveur qui pose l'attribut dès RevealStarted ne fait pas disparaître le plafond avant).
		PendingWait = 10,
		ShardLife = 2.6, -- s avant l'effacement
		ShardFade = 0.5,
		Gravity = 70, -- studs/s²
		SpeedUp = { 18, 34 }, -- vitesse vers le haut, au départ
		SpeedOut = { 8, 22 }, -- vitesse vers l'extérieur, au départ
		Spin = 9, -- radians par seconde, au plus
		MaxShards = 40,
		LowEndShards = 8, -- appareil faible (ShatterController.IsLowEnd)
		-- Sans CeilingFractured : morceaux V0 de la couleur du plafond.
		V0Chunks = 16,
		V0ChunksLowEnd = 5,
		V0ChunkSize = { 1.2, 3.2 },
		Radius = 3, -- studs autour de l'objet, pour une taille 1 (× sa taille)
	},

	-- a220 (L-210 point 3, Clément 2026-11-16 : « s'il est plus gros que l'étagère, il la casse en sortant ») : repli
	-- codé, côté client, chez tous ceux qui voient la scène (Controllers/Reveal/Shelf). Pendant la croissance, chaque pièce
	-- du meuble que la boîte de l'objet (à sa taille montrée, posée sur l'emplacement) vient toucher est cachée en local et
	-- une copie tombe en morceau (vole, tourne, retombe au sol du magasin, s'efface) ; le meuble revient RestoreAfter s plus
	-- tard. Rien ne change sur le serveur (collisions, rayons, colis). Toutes les valeurs sont des V0.
	Shelf = {
		Enabled = true, -- interrupteur (false : rien ne casse, comme avant)
		-- Pièce du meuble = BasePart visible du magasin (Transparency < 1), hors Bounds, vitrine, rideau, porte, enseigne,
		-- plafond (Ceiling, CeilingFractured, GreyboxAlsoHide), murs invisibles ShelfCaps, colis et objets (tags ShelfBox,
		-- ShelfItem), vigiles et ce qui porte l'attribut NoShelfBreak (Contract/Attributes) ; pas plus grande que cela
		-- (studs) : le sol, les murs et les piliers ne cassent jamais.
		MaxPieceLength = 12, -- plus grand côté horizontal
		MaxPieceHeight = 9,
		Lift = 0.15, -- studs : bas de la boîte de l'objet au-dessus de l'emplacement (la planche qui le porte ne casse pas)
		Margin = 0.05, -- studs : jeu de contact
		-- En dessous de cette taille finale, rien ne casse (l'objet tient dans son rayon). a418, V0 (décision de Cantin 23/11,
		-- variante A2) : 2,1 (avant 1,05) garde les mêmes objets qu'avant (rien ne casse sous ≈ 11,6 kg ; avant ≈ 11,2 kg).
		MinScale = 2.1,
		MaxPieces = 24, -- morceaux qui volent au plus (les autres pièces touchées sont seulement cachées)
		LowEndPieces = 6, -- appareil faible (ShatterController.IsLowEnd)
		SpeedUp = { 8, 18 }, -- studs/s vers le haut, au départ
		SpeedOut = { 6, 16 }, -- studs/s vers l'extérieur (depuis l'axe de l'objet), au départ
		Spin = 7, -- radians par seconde, au plus
		Gravity = 70, -- studs/s²
		Life = 2.2, -- s avant l'effacement
		Fade = 0.5,
		RestoreAfter = 20, -- s après le dernier morceau cassé de ce magasin (comme le plafond, CeilingRepairSeconds)
		Sound = "Shelf_Break", -- Assets/Sounds, facultatif (absent : rien), joué une fois par scène
	},
	-- Cantin 08/12 (« quand il passe, sa lumière tombe en plein sur l'animation et on ne voit plus rien ») :
	-- Features.UnboxHideOthers / UnboxHideOthersDev, HideOthersController. Chez l'ouvreur seulement, tant que le HUD est
	-- masqué par sa cinématique (HudMask, clé MaskKey : de l'ouverture à Land), sont cachés en local : les vigiles (corps,
	-- lampe, cône de GuardLightCone, billboards), les autres joueurs (personnage, objet porté, auras, trails, nom), les
	-- témoins et la foule à NpcRadius studs. Tout est rendu à la fin, à l'état d'avant. Un vigile qui repère l'ouvreur
	-- (poursuite, ou GuardSign de l'ouvreur dans ShowOnSigns) ou un témoin qui appelle (« ! ») réapparaît aussitôt.
	HideOthers = {
		GuardFolder = "ActiveGuards", -- Workspace, GuardService
		ConeFolder = "GuardLightCones", -- Workspace, GuardLightConeController (chez ce client)
		CrowdFolder = "WitnessCrowd", -- Workspace, Config/Witness (foule, chez ce client)
		WitnessTag = "WitnessNpc", -- Shared/WitnessGauge.Tag
		NpcRadius = 40, -- V0 : studs autour de l'ouvreur, témoins et foule cachés
		ShowOnSigns = { "Seen", "Chase" }, -- V0 : GuardSign_<UserId> (Shared/WitnessGauge) qui fait réapparaître le vigile
	},
	-- Cantin 10/12 (Supérette, rayons serrés : « une étagère juste derrière nous », l'ouverture vue de trop près) :
	-- Features.UnboxAisleCamera / UnboxAisleCameraDev, Reveal/AisleCamera. Quand le rayon d'en face arrête la caméra de
	-- l'ouverture (ou de la révélation, hors rig CAM_Reveal) à moins de Keep × sa distance prévue, elle cherche un angle
	-- dégagé : plus haut (Lift), puis tournée le long de l'allée (Yaw, du côté opposé au perso d'abord), toujours dans le
	-- volume Bounds du magasin. Rien n'est rendu transparent. Aucun angle assez dégagé : la caméra d'avant (Unbox.Clear).
	AisleCamera = {
		Keep = 0.8, -- V0 : part de la distance prévue en dessous de laquelle la vue est « bouchée »
		Gain = 1.5, -- V0 : studs de plus qu'aujourd'hui pour garder le meilleur angle quand aucun n'atteint Keep
		Recheck = 0.25, -- V0 : s entre deux recherches complètes (entre les deux : seul l'angle choisi est remesuré)
		-- V0 : angles essayés dans l'ordre ; Yaw en degrés depuis l'axe de l'allée, Lift en studs ajoutés à la hauteur
		-- (× la taille montrée de l'objet pendant la révélation).
		Candidates = {
			{ Yaw = 0, Lift = 4 },
			{ Yaw = 0, Lift = 8 },
			{ Yaw = 0, Lift = 12 },
			{ Yaw = 40, Lift = 0 },
			{ Yaw = 40, Lift = 6 },
			{ Yaw = 70, Lift = 0 },
			{ Yaw = 70, Lift = 4 },
			{ Yaw = 85, Lift = 2 },
		},
	},
	-- Cantin 10/12 (Supérette, rayons serrés ; remplace AisleCamera, refusé : « reviens comme avant […] l'écran recule
	-- comme il était à la base, mais tu caches l'étagère qui bloque le visuel de l'animation ») : Features.UnboxHideShelves
	-- / UnboxHideShelvesDev, Reveal/HideShelves (la règle « qu'est-ce qu'une étagère » est dans son en-tête). Chez
	-- l'ouvreur, la caméra de l'ouverture (et de la révélation hors rig CAM_Reveal) garde sa place d'avant ; les meubles du
	-- magasin entre elle et la scène sont cachés en entier, en local, avec un fondu, puis rendus exactement. Studs, s.
	HideShelves = {
		FadeIn = 0.2, -- V0 : fondu d'entrée (s)
		FadeOut = 0.3, -- V0 : fondu de sortie (s), aussi sur une fin interrompue
		Radius = 1, -- V0 : demi-largeur de la boîte du balayage le long de chaque ligne caméra → scène
		StopShort = 1, -- V0 : le balayage s'arrête à cette distance du point à voir (le rayon d'où vient le colis : jamais)
		FloorSkin = 0.5, -- V0 : une pièce dont le haut est à moins de cela au-dessus du sol est du sol (jamais cachée)
		StandReach = 1.5, -- V0 : un meuble est posé au sol : le bas de sa boîte à moins de cela au-dessus du sol
		MaxHeight = 12, -- V0 : hauteur d'un meuble au plus (la salle de la zone 1 : 23,4 ; murs, plafond : jamais)
		MaxLength = 44, -- V0 : plus grand côté au sol d'un meuble au plus (rangées de 40 de MAP-028 ; murs : jamais)
		MaxParts = 600, -- V0 : pièces d'un meuble au plus
		MaxSiblings = 1500, -- V0 : règle 2 (pièces sœurs qui se touchent) seulement sous un parent d'au plus autant d'enfants
		Touch = 0.05, -- V0 : écart (studs) sous lequel deux pièces sœurs se touchent (règle 2)
		DecorMargin = 0.75, -- V0 : décor posé sur le meuble : entièrement dans sa boîte élargie de cela
		MaxUnits = 6, -- V0 : meubles cachés au plus par ouverture
		-- Jamais cachés, ni ce qui les contient : pièces du contrat du magasin (Contract/Models), et objets tagués (colis
		-- et objets des rayons, rayons d'évènement).
		Protected = { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart" },
		Tags = { "ShelfBox", "ShelfItem", "EventShelf" },
	},
}

export type Reveal = typeof(Reveal)

return DeepFreeze(Reveal)
