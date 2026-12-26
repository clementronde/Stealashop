--!strict
-- Mini-jeu du verrou (Cantin, 17/12 ; Features.LockTrapGame partout, LockTrapGameDev dans le jeu DEV, relus à chaque
-- appel : LiveFeatures.On). Lu par LockTrapService (serveur : qui est enfermé, décompte, sortie par les vitres) et
-- LockTrapController (client : compteur du haut de l'écran).
--
-- Règle : le propriétaire verrouille sa boutique (tout verrou : attribut LockedUntil de la parcelle) avec au moins un
-- autre joueur dedans → piège de Duration s pour ceux-là (quelle que soit la durée du verrou) : ni sortie ni entrée ; dedans,
-- l'intrus garde ses actions (vol au présentoir ou au sol, portage, coups : PvPService, Cantin 17/12). Ensuite ils sortent à pied en fonçant dans une vitre (les murs invisibles de la boutique les
-- laissent passer, eux seuls, de l'intérieur vers l'extérieur ; la vitre éclate : effet de GlassThrowService). Le décompte
-- d'un joueur ne repart jamais tant qu'il n'est pas ressorti : un verrou relancé ne l'enferme pas de nouveau.
--
-- Valeurs V0 proposées (17/12), à confirmer par Cantin ; textes en anglais (L-036), à valider par Clément.

local DeepFreeze = require(script.Parent.DeepFreeze)

local LockTrap = {
	-- Durée du piège, en secondes (Cantin 17/12 : « au lieu de 30 secondes, ça va être 15 secondes »).
	Duration = 15,
	-- Un joueur est « sorti » quand il est à plus de ExitMargin studs hors de la boutique (Shared/ShopInside) : il perd
	-- alors son droit de traverser (plus de retour). V0 : 3, comme GlassThrow.ClearMargin et ShopGlassExit.ExitMargin.
	ExitMargin = 3,
	-- La vitre éclate quand le joueur qui s'échappe arrive à BurstDistance studs de son plan en allant vers elle (V0 :
	-- 1,5, un demi-corps : l'éclat part au contact, pas après le passage).
	BurstDistance = 1.5,
	-- Vitesse minimale vers la vitre pour qu'elle éclate (studs/s ; V0 : 2, un joueur immobile contre la vitre ne la casse pas).
	BurstSpeed = 2,
	-- Cantin 21/12 (Features.UpperGlassBurst) : la vitre passée entre deux relevés éclate aussi, si le pas ne dépasse pas
	-- BurstMaxStep studs (V0 : 12, soit 360 studs/s à 30 relevés par seconde ; plus long : une téléportation).
	BurstMaxStep = 12,
	-- Cantin 21/12 (Features.OwnerWindowExit) : le propriétaire garde sa sortie par les vitres OwnerExitTime s après le
	-- départ du dernier intrus qui s'échappait (V0 : 10).
	OwnerExitTime = 10,

	-- Attributs du Player, posés par le serveur, lus par LockTrapController.
	--   StateAttribute : "Trapped" (enfermé, décompte), "Escape" (il peut sortir par les vitres),
	--                    "Hunt" (propriétaire : décompte), "Escaping" (propriétaire : ils s'échappent), "Chase"
	--                    (propriétaire, OwnerWindowExit : il peut sortir par les vitres lui aussi) ; absent : rien.
	--   EndsAtAttribute : heure serveur de fin du décompte (états Trapped et Hunt).
	StateAttribute = "LockTrapState",
	EndsAtAttribute = "LockTrapEndsAt",
	States = { Trapped = "Trapped", Escape = "Escape", Hunt = "Hunt", Escaping = "Escaping", Chase = "Chase" },

	-- Textes (V0, anglais). %d : secondes restantes, arrondies au-dessus.
	Texts = {
		Hunt = "You have %d s to hit the thieves in your shop!",
		Trapped = "Locked in! Escape in %d s",
		Escape = "Smash through a window to escape!",
		Escaping = "They're escaping!",
		Chase = "Jump through a window to chase them!", -- V0 (21/12, OwnerWindowExit)
		Timer = "%ds", -- élément Timer de l'écran de Clément (vide sans décompte)
	},

	-- Écran de Clément, facultatif (Contract/UI) : ScreenGui UI_LockTrap, TextLabel Message (la phrase) et Timer (« 15s »).
	Screen = "UI_LockTrap",
	MessageName = "Message",
	TimerName = "Timer",
	-- Repli du code (signalé par FallbackSignal) : une ligne de texte SOUS l'emplacement des annonces du haut (V0 : centre à
	-- 22 % de la hauteur de l'écran ; ne passe pas par la file TopSlot et ne la recouvre pas).
	FallbackScreen = "LockTrapV0",
	FallbackY = 0.22,
	FallbackWidth = 0.7,
	FallbackHeight = 0.06,

	-- Écran de duel au début du piège (L-1036, Clément et Cantin 24/12 ; Features.LockDuelIntro / …Dev) : propriétaire contre
	-- enfermés, chez ceux qui viennent d'entrer dans le piège. LockTrapService (serveur) et LockDuelController (client).
	Duel = {
		Lead = 0.3, -- s entre le verrou et l'ouverture : les clients préparent les avatars (note de Clément)
		-- Durée de l'écran, celle du module de Clément (DuelBandes.FIN). Aucun coup ne compte pour ceux qui le voient ; les
		-- Duration secondes du piège commencent à sa fin.
		Length = 1.3,
		LateMax = 0.5, -- s de retard sur l'ouverture (message ou préparation) au-delà desquelles l'écran ne s'ouvre pas
		MaxThieves = 5, -- voleurs à l'écran, le plus proche du propriétaire d'abord
		Screen = "UI_LockDuel",
		Weapon = "TOOL_Batte", -- ReplicatedStorage/Assets/Tools : arme montrée si le joueur n'en tient pas
		HideScreens = { "UI_TheftAlert", "UI_Intruders" }, -- cachés pendant l'écran (note de Clément)
	},

	-- Mini-jeu complet (Cantin 21/12, Features.LockChase) : textes de l'intrus, compteur de repli et écrans masqués.
	Chase = {
		Trapped = "Locked in! Escape through the window in %d s", -- V0
		Escape = "Escape through the window!", -- Cantin 21/12
		-- Repli : les secondes en grand sous la phrase (parts de l'écran).
		TimerY = 0.31, -- V0
		TimerHeight = 0.1, -- V0
		-- HUD allégé pendant le décompte et HideAfter s après (V0 : 10 ; un intrus qui reste dedans ne garde pas son HUD caché).
		HideAfter = 10,
		-- Masque inverse (UI/HudMask) : seulement ces écrans et ces parties du HUD (V0). Restent : barre d'outils (batte),
		-- bouton pour lâcher l'objet, chrono, messages, fenêtres ouvertes, boutique Robux.
		HideScreens = {
			"UI_NextPurchase",
			"UI_NextPurchase_F2R",
			"UI_TreadmillAd",
			"UI_EventPills_F2R",
			"UI_EventTop",
			"UI_EventBanner",
			"UI_ZoneBanner",
			"UI_Displayed",
			"UI_HelpInvite",
			"UI_Poll",
		},
		-- L-1036 (Clément 26/12, version A) : carte à droite, UI_LockTrap.Counter ; HideAlert : écrans du propriétaire qu'elle remplace.
		Counter = { Name = "Counter", HideAlert = { "UI_TheftAlert", "UI_Wanted" } },
		HudScreen = "UI_HUD",
		HideHud = { "NightCountdown", "BottomLeft", "TopLeftRow", "LeftRail", "LeftRailTouch", "RightRail", "RightRailTouch" },
	},
}

export type LockTrap = typeof(LockTrap)

return DeepFreeze(LockTrap)
