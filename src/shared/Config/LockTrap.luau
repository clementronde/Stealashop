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

	-- Attributs du Player, posés par le serveur, lus par LockTrapController.
	--   StateAttribute : "Trapped" (enfermé, décompte), "Escape" (il peut sortir par les vitres),
	--                    "Hunt" (propriétaire : décompte), "Escaping" (propriétaire : ils s'échappent) ; absent : rien.
	--   EndsAtAttribute : heure serveur de fin du décompte (états Trapped et Hunt).
	StateAttribute = "LockTrapState",
	EndsAtAttribute = "LockTrapEndsAt",
	States = { Trapped = "Trapped", Escape = "Escape", Hunt = "Hunt", Escaping = "Escaping" },

	-- Textes (V0, anglais). %d : secondes restantes, arrondies au-dessus.
	Texts = {
		Hunt = "You have %d s to hit the thieves in your shop!",
		Trapped = "Locked in! Escape in %d s",
		Escape = "Smash through a window to escape!",
		Escaping = "They're escaping!",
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
}

export type LockTrap = typeof(LockTrap)

return DeepFreeze(LockTrap)
