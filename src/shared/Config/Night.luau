--!strict
-- Cycle jour / nuit, une seule horloge par serveur (Partie 1, section 5.12, NightCycleService).
-- Un cycle = Jour (8 min, dont l'alerte des 30 dernières secondes) puis Nuit (4 min rue ouverte, 2 min rue fermée) ;
-- l'aube est instantanée.

local DeepFreeze = require(script.Parent.DeepFreeze)
local Balance = require(script.Parent.Balance)

-- Vague 61 (a198) : vitesse réelle × Balance.Stats.RealSpeedScale (k) pour la poursuite (ChaseSpeed,
-- ChaseSpeedBonus) et la borne du pas (GaitSpeedMax, pour que les pieds suivent toujours) ; la ronde
-- (PatrolSpeed) ne court pas contre le joueur et ne change pas.
local K = Balance.Stats.RealSpeedScale

-- L'aube n'est pas une phase : c'est le passage instantané de Night à Day.
export type Phase = "Day" | "Warning" | "Night"

local Night = {
	DayDuration = 8 * 60,
	WarningDuration = 30, -- les 30 dernières secondes du jour
	NightDuration = 2 * 60, -- rue fermée la nuit (Features.NightStreetOpen coupé)
	-- Cantin 24/12 : « la durée de la nuit va durer la moitié de la durée du jour » : 8 min de jour, 4 min de nuit. Rue ouverte
	-- seulement (NightStreetOpen) : fermée, on attendrait 4 min devant le mur.
	OpenNightDuration = 4 * 60,
	-- V0 d'Ironix (2026-11-08, liaison L-078), absent du doc : dès que plus aucun joueur n'est dans le
	-- couloir, la nuit ne dure plus qu'au plus ce nombre de secondes (on n'attend plus devant le mur
	-- pour rien). Les rayons se remplissent toujours à la tombée de la nuit.
	EmptyCorridorRemaining = 15, -- s (30 au départ ; 15, Cantin, 2026-11-14)

	WarningText = "NIGHT FALLS IN 30s", -- doc : « LA NUIT TOMBE DANS 30 S », en anglais (L-036)

	-- Compte à rebours UI_HUD.NightCountdown (HudController), en anglais (L-036). %s = « 7:42 »
	-- (« 45s » sous une minute), %d = secondes.
	DayCountdownText = "Night in %s", -- liaison L-036 : « Nuit dans … » devient « Night in … »
	WarningCountdownText = "NIGHT FALLS IN %ds", -- V0 proposé, absent du doc : WarningText qui décompte (30s → 1s)
	NightCountdownText = "Dawn in %s", -- V0 proposé, absent du doc : pendant la nuit, temps avant l'aube

	-- Mur de nuit (tag `NightWall`, livré baissé : état jour). La nuit, il monte de sa hauteur
	-- (boîte englobante), ou de son attribut RiseHeight s'il en a un (proposition à Clément).
	WallRiseTime = 3, -- V0 proposé, absent du doc : durée de la montée (s)
	WallLowerTime = 2, -- V0 proposé, absent du doc : durée de la descente, à l'aube (s)
	-- T-506 (Features.NightFreezeFix / NightFreezeFixDev) : à la tombée de la nuit, les rayons des magasins et les
	-- vigiles de nuit sont répartis sur cette durée (s), rien dans l'image de la tombée. V0 du chef code (08/12), absent
	-- du doc : moins que WallRiseTime, tout est en place quand le mur est en haut.
	FreezeFixWindow = 2.4,
	-- V0 proposé, absent du doc : marge (studs) au-delà de chaque face du mur. Un joueur à plus de
	-- cette distance du côté safe n'est plus « dans le couloir » ; à plus de cette distance du côté
	-- couloir sans y avoir été à la tombée de la nuit, il y est entré : il est renvoyé chez lui.
	WallSideMargin = 4,

	-- Vigiles de nuit (tag `NightPatrol` sur les points de ronde)
	GuardsPerZone = 2,
	DetectionRange = 40, -- dans le cône de la lampe torche
	DetectionConeAngle = 45, -- V0 proposé, absent du doc : demi-angle du cône, en degrés
	PatrolSpeed = 10, -- V0 proposé, absent du doc : WalkSpeed pendant la ronde
	PatrolPause = 2, -- V0 proposé, absent du doc : pause à chaque point de ronde (s)
	-- Cantin 09/12 (Features.NightRoutes / NightRoutesDev, Guard/NightRoutes) : rondes nommées (attribut Route des points
	-- NightPatrol), un vigile par route. Pause à chaque point tirée entre RoutePauseMin et RoutePauseMax (s), sauf attribut
	-- Pause du point (décision de Cantin : 2 à 3 s).
	RoutePauseMin = 2,
	RoutePauseMax = 3,
	-- Balayage de la lampe pendant la pause : ±SweepAngle degrés autour du cap du point (V0 de Cantin : 45), SweepTime s
	-- par aller d'un bord à l'autre (V0 du chef code, absent du doc : un balayage complet en 2 × 1,2 = 2,4 s).
	SweepAngle = 45,
	SweepTime = 1.2,
	-- Coût par stud du volume d'un magasin PNJ (Bounds) pour le chemin de ronde et de retour de ces vigiles (V0 du chef
	-- code, absent du doc) : ils passent autour ; un détour jusqu'à ~50 fois plus long reste préféré à la traversée.
	RouteStoreCost = 50,
	ChaseSpeedBonus = 4 * K, -- (× k) règle d'avant L-108 : vitesse conseillée de la zone + 4, gardée comme plancher
	-- V0 proposé, absent du doc (liaison L-108 point 2, Clément, 2026-11-12) : vigiles de nuit très
	-- rapides, presque impossibles à semer. Poursuite à ChaseSpeed dans toutes les zones (au moins
	-- vitesse conseillée + ChaseSpeedBonus), au-dessus de Balance.Stats.MaxWalkSpeed (70) : on
	-- ne les distance plus, il faut gagner la zone safe ou repasser le mur (la potion Speed, qui montait
	-- jusqu'à 140, est retirée du jeu depuis le 2026-11-14). Pas d'abandon au temps ni à l'avance
	-- (Cantin, 2026-11-11), seulement en zone safe ou hors du couloir.
	ChaseSpeed = 80 * K, -- 80 à l'échelle 1 (vague 61 : × k ; plafond du joueur 70 × k)
	-- V0 proposé, absent du doc : borne haute de la vitesse de lecture de Run et Walk des vigiles de
	-- nuit (celle des vigiles de jour reste 1,6). Run est faite pour ~20 studs/s : à 80, ×4 garde les
	-- pieds au sol au lieu de glisser.
	GaitSpeedMax = 4 * K, -- (× k, vague 61)
	CatchDistance = 4, -- V0 proposé, absent du doc : même valeur que le vigile de jour (5.5)

	-- Attrapé la nuit : colis rendu au magasin, retour à sa base, étourdi 2 s, aucune autre perte
	CaughtStunDuration = 2,
	-- V0 proposé, absent du doc : entre le coup du vigile (marqueur Impact de Catch) et le retour
	-- à la base, le temps de voir le coup (s).
	SendHomeDelay = 0.6,

	-- Pendant le bouclier débutant (PvP.BeginnerShieldDuration), les vigiles de nuit ignorent le joueur
	IgnoreShieldedPlayers = true,

	-- Ciel et lumière, côté client seulement, pendant le jeu (SkyController) : la place n'est jamais
	-- modifiée. Le jour, ce sont les réglages de Clément (Lighting) ; ces valeurs ne servent qu'à
	-- l'alerte et à la nuit. Toutes V0 proposées, absentes du doc.
	Sky = {
		DuskClockTime = 18.2, -- l'alerte amène le soleil jusqu'au couchant : « ciel qui rougit » (5.12)
		DuskTint = Color3.fromRGB(255, 120, 90), -- couleur mêlée à l'ambiance extérieure pendant l'alerte
		DuskTintAmount = 0.5, -- part de DuskTint à la fin de l'alerte (0 à 1)
		NightClockTime = 0, -- minuit
		NightOutdoorAmbient = Color3.fromRGB(70, 80, 125), -- nuit bleutée, assez claire pour jouer
		NightAmbient = Color3.fromRGB(45, 50, 80),
		NightBrightness = 1,
		TransitionTime = 3, -- tombée de la nuit et lever du jour (s)
		-- Vague GC3 (a283, audit a271 point 6) : pendant l'alerte et les bascules, Lighting n'est réécrit que si l'heure a
		-- bougé d'au moins ClockStep heures, ou ApplyInterval s après la dernière écriture ; l'état final toujours écrit.
		ClockStep = 0.02, -- V0 proposé (Cantin, 23/11)
		ApplyInterval = 0.1, -- V0 proposé (Cantin, 23/11)
	},

	-- Sons d'ambiance des zones (AmbienceController, liaison L-221) : tout Sound du Workspace avec l'attribut
	-- PlayAt = "Day" joue le jour (alerte comprise), "Night" la nuit ; fondu de cette durée au changement.
	AmbienceFade = 3, -- V0 proposé, absent du doc (s) : même durée que le ciel (Sky.TransitionTime)

	-- Vague 72 (a246, L-229 B) : sons de la nuit (Assets/Sounds/Night ; absents : muets). Start et End en 2D chez chaque
	-- joueur (SkyController), au changement de phase vu en jeu (pas à l'arrivée en pleine nuit) ; WallRise en 3D sur
	-- chaque mur NightWall qui monte (NightCycleService).
	Sounds = {
		Start = "Night_Start",
		End = "Night_End",
		WallRise = "Night_WallRise",
	},
}

export type Night = typeof(Night)

return DeepFreeze(Night)
