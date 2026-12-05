--!strict
-- Crochetage du cadenas (L-604, idée de Clément du 03/12 ; Features.Lockpick / LockpickDev). Lu par Shared/Lockpick
-- (la règle, pure), LockpickService (serveur : il tire les zones et juge chaque appui) et LockpickController (client :
-- invite, roue, touche E et bouton à l'écran). Le « cadenas » est l'antivol d'un objet posé au sol de SA boutique
-- (UnboxService, ShelfOpen.AntiTheft) : invite « Pick Lock » sur cet objet tant que son antivol court.
--
-- Une partie : Steps appuis. Une aiguille tourne sur la roue (un tour en TurnSeconds[étape] s) ; une zone de
-- WindowDegrees degrés est posée devant elle ; appuyer sur E (ou le bouton) quand l'aiguille est dans la zone. Réussi :
-- étape suivante, nouvelle zone, aiguille plus rapide ; raté (hors de la zone, ou aucun appui en MaxTurns tours) : la
-- partie s'arrête. Toutes les étapes réussies : le cadenas est crocheté, et Effect s'applique.
--
-- Toutes les valeurs sont des V0 proposés (agent L-604, 05/12), absentes du doc.

local DeepFreeze = require(script.Parent.DeepFreeze)

-- Effet d'une partie gagnée (décision de Clément, qui prime ; Cantin, 05/12 : « ça décrocherait le cadenas ») :
-- "Unlock" : le cadenas saute, l'antivol de l'objet est levé tout de suite (UnboxService.SkipWait de tout le temps
--            restant : « UNLOCKED! », l'objet devient prenable comme à la fin de son attente) ;
-- "None"   : aucun effet de jeu (le petit jeu seul).
-- QUESTION OUVERTE pour Clément : « ça améliorerait la chance d'avoir un bon item ». L'objet sous antivol est déjà tiré :
-- sur quel tirage porterait ce bonus (le prochain colis ouvert ?) ? Rien de codé ; Features.UnboxHitLuck n'est pas touché.
export type Effect = "None" | "Unlock"

local Lockpick = {
	Steps = 3, -- V0 : appuis réussis pour crocheter (au plus 10 : borne du remote LockpickPress)
	TurnSeconds = { 1.6, 1.35, 1.1 }, -- V0 : durée d'un tour de l'aiguille à chaque étape (la dernière valeur au-delà)
	WindowDegrees = 46, -- V0 : largeur de la zone dessinée (degrés) ; l'arc de Clément (UI_Lockpick.Dial.Zone) a cette largeur
	GraceDegrees = 6, -- V0 : marge comptée en plus de chaque côté de la zone (jamais dessinée)
	LeadIn = 0.8, -- V0 : s avant que l'aiguille parte, au début de la partie
	MinAheadDegrees = 120, -- V0 : la zone tombe au moins à cet angle devant l'aiguille (le temps de la voir)…
	MaxAheadDegrees = 270, -- … et au plus à celui-ci
	MaxTurns = 4, -- V0 : tours sans appui avant l'échec (« Too slow! »)
	MaxLag = 0.3, -- V0 : s ; l'heure d'appui que le client annonce est bornée à [réception − MaxLag, réception]
	MaxAttempts = 3, -- Cantin 05/12 : parties par objet et par antivol (en mémoire du serveur, pas sauvegardé)
	Cooldown = 1, -- V0 : s entre la fin d'une partie et la suivante (moins que ResultHold : l'invite revient après)
	Effect = "Unlock" :: Effect, -- décision de Clément (Cantin, 05/12), voir plus haut
	PromptKey = "F", -- V0 : touche de l'invite « Pick Lock » (E reste à « Take » / « Open Now » et à l'appui de la roue)
	PromptText = "Pick Lock", -- V0
	ResultHold = 1.2, -- V0 : s pendant lesquelles le résultat reste à l'écran avant que la roue se ferme
}

return DeepFreeze(Lockpick)
