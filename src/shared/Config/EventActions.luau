--!strict
-- Actions des admin abuse à thème (L-1023, décision de Clément, oui de Cantin, 23/12 : « quelque chose à faire tout de suite »).
-- Lu par EventActionsService (serveur) ; interrupteur : Config/Features.EventActions. Toutes les valeurs sont V0, à régler en jeu ;
-- quantité et contenu mesurés au simulateur (tools/ironix/equilibrage/sim-v1/etudes/abuseaction-2312).
--
-- Une vague toutes les WaveInterval s, Waves au plus par lancement, à l'heure de début du thème : la même sur tous les serveurs.
-- Unités : secondes, studs.

local DeepFreeze = require(script.Parent.DeepFreeze)

local EventActions = {
	-- Id du thème (Config/AdminAbuse.Themes) de chaque action.
	DiscoTheme = "Disco",
	MeteorTheme = "MeteorShower",

	-- Rythme ------------------------------------------------------------------------------------------
	-- 3 vagues = 3 caisses par joueur au plus. La dernière est finie 5 min 30 après le début (un thème dure 6 min).
	Waves = 3,
	FirstDelay = 10,
	WaveInterval = 110,
	LateStart = 5, -- vague manquée de plus de 5 s (serveur qui démarre) : elle n'a pas lieu ici
	MinDayLeft = 45, -- pas de vague si la nuit tombe dans moins de 45 s (couloir fermé) : elle n'a pas lieu

	-- Caisses -----------------------------------------------------------------------------------------
	-- Une par joueur et par vague, de SA zone (la plus haute braquée), aux chances des rayons de cette zone. ExactRarity : l'objet est
	-- de la rareté de la caisse (la chance compte pour le poids et les mutations), comme la Fortune Tower.
	MaxCrates = 6, -- par vague, tout le serveur
	ExactRarity = true,
	StoreIdPrefix = "Truck_EventAction_", -- « Truck_ » : pas de magasin, pas de vigile de jour, comme le camion
	CrateSpacing = 6, -- centre à centre
	CenterClearance = 8, -- place libre autour du centre de la vague (ou du météore)
	RingRadius = 5, -- sans autre place : en cercle autour du centre, dans CenterClearance

	-- DISCO ------------------------------------------------------------------------------------------
	BallHeight = 45, -- boule au-dessus de la rue
	BallMoveTime = 3, -- elle va d'une zone à l'autre, puis lâche ses caisses
	CrateRadius = 30, -- caisses à 30 studs au plus (de chaque côté) sous la boule
	CrateLifetime = 75,

	-- METEOR SHOWER ------------------------------------------------------------------------------------
	PlayersPerMeteor = 2, -- 1 météore pour 1 ou 2 joueurs, 2 pour 3 ou 4…
	MaxMeteors = 3,
	-- PV en COUPS (un coup = 1, quelle que soit l'arme) = HitsPerPlayer × joueurs présents ÷ météores, arrondi au-dessus.
	HitsPerPlayer = 30, -- 6 s à 5 coups par seconde
	MinHits = 5, -- coups comptés par le serveur pour avoir droit à une caisse
	MeteorSpacing = 22,
	FallTime = 2.5,
	FallFrom = Vector3.new(60, 150, 0), -- départ de la chute, depuis le point d'impact
	MeteorLifetime = 60, -- pas cassé : il part sans rien laisser
	MeteorCrateRadius = 16,
	MeteorCrateLifetime = 40,

	NoticeInterval = 2, -- au plus un message de refus par joueur toutes les 2 s

	-- Modèles de Clément, dans ReplicatedStorage/Assets (dossier proposé : Events). Absents : repli du code, jeu DEV et Studio seulement.
	BallAsset = "ENV_Event_DiscoBall", -- pivot au centre de la boule
	MeteorAsset = "ENV_Event_Meteor", -- pivot en bas au centre
	FallbackBallSize = 24,
	FallbackMeteorSize = 10,
	-- Posés sur le météore : coups restants et de départ, pour la barre que fera Clément.
	HitsAttribute = "MeteorHits",
	MaxHitsAttribute = "MeteorMaxHits",

	-- Décor sur la map (Clément 24/12, Shared/EventDecor ; Features.EventDiscoReflections, EventDiscoReflectionsPhone, EventVolcano,
	-- EventMeteorDrops). Lu seulement quand ses modèles sont dans ReplicatedStorage/Assets/FX/Evenements. Le mouvement et les
	-- couleurs sont dans ses scripts (Shared/EventDecor) ; ici, les réglages de jeu, tous V0.
	Decor = {
		BallOpenHold = 2, -- la boule reste ouverte 2 s (elle s'ouvre et se referme en 1 s, valeur de Clément)
		FadeTime = 2, -- soirée et ciel : fondu d'entrée et de sortie, comme les thèmes
		-- Roches du volcan : « 3 à 5 s de vol » selon la distance (studs par seconde), écart de l'arc 60 à 160 (son tirage).
		RockSpeed = 400,
		RockFlightMin = 3,
		RockFlightMax = 5,
		RockSideMin = 60,
		RockSideMax = 160,
		RockSpacing = 25, -- entre deux points de chute (son tirage)
		RockPlayerClear = 12, -- jamais sur un joueur : personne à moins de 12 studs du point au moment du tirage
		RockPathClear = 90, -- les 90 derniers studs du vol sans rien de visible (porte de zone, guirlande, auvent)
		RockShadowLead = 1, -- ombre au sol 1 s avant l'impact
		-- Coups restants ÷ coups de départ : fendu à 2/3, prêt à s'ouvrir à 1/3, ouvert quand il est cassé.
		CrackShare = 0.66,
		ReadyShare = 0.33,
		Messages = {
			DiscoWave = "DISCO: the ball above your street is dropping crates! One for each player: run!",
			MeteorWave = "METEOR SHOWER: the volcano is throwing meteors into the street! Break them together!",
		},
	},

	-- L-1050 points 11 et 12 (Clément 25/12 : « la boule se promène d'une zone à l'autre et lâche des caisses au hasard ; plus la zone
	-- est loin, plus c'est rare » ; « les météorites tombent un peu partout ; plus la zone est loin, plus elles sont dures à casser » ;
	-- Features.EventZones). Le nombre de caisses (une par joueur et par vague), leur contenu (la zone de leur joueur) et leur rareté ne
	-- changent pas : seule la rue où elles tombent est tirée, jamais la zone de l'objet. Tout V0.
	Zones = {
		-- Zones tirées : 1 à la plus haute qu'un joueur présent peut braquer (Shared/EventReach), 3 au moins : une caisse se ramasse sans
		-- force, et la zone 3 est à une quinzaine de secondes de marche. Celle d'un joueur ne tombe jamais plus loin que ce que LUI peut atteindre.
		MinReach = 3,

		-- DISCO : chance de chaque zone d'être la prochaine de la boule (parts, [zone]) : × 0,75 par zone.
		BallWeights = { 100, 75, 56, 42, 32, 24, 18, 13, 10, 8, 6, 4 },
		StopInterval = 22, -- la boule repart toutes les 22 s, tout l'événement (5 rues par vague)
		DropStops = 2, -- les caisses d'une vague tombent au hasard dans ses 2 premières rues : elles ont le temps d'être prises
		TravelSpeed = 150, -- d'une rue à l'autre, entre TravelMin et TravelMax secondes ; puis elle s'ouvre en 1 s et lâche
		TravelMin = 3,
		TravelMax = 8,

		-- METEOR SHOWER : un météore par rue, la première à la portée du plus faible des présents, les autres au hasard.
		Meteors = 3,
		-- PV = HitsPerPlayer × max(1, joueurs ÷ météores) × force conseillée de la zone (Zones[n].AdvisedDamage) ; un coup retire la force du
		-- frappeur, MaxStrength fois la force conseillée au plus : au panneau 30 coups (6 s), plus fort 15 au moins, deux fois trop faible 60.
		MaxStrength = 2,
		-- Posés sur le météore, pour la barre de PV de Clément (en plus de MeteorHits et MeteorMaxHits, les mêmes PV comptés en coups).
		HPAttribute = "MeteorHP",
		MaxHPAttribute = "MeteorMaxHP",
		ZoneAttribute = "MeteorZone",
		LandedAttribute = "MeteorLanded", -- vrai : au sol, il peut être frappé

		Messages = {
			DiscoWave = "DISCO: the ball is travelling the street and drops crates at random! One for each player!",
			Crate = "Your crate just dropped in Zone %d: run!",
			InBall = "Your crate is still inside the ball: follow it!",
			MeteorWave = "METEOR SHOWER: meteors are falling everywhere! The farther the zone, the tougher they are!",
		},
	},

	-- Textes du jeu (anglais), bandeau Notify d'avant.
	Messages = {
		DiscoWave = "DISCO: the ball drops crates in Zone %d! One for each player: run!",
		MeteorWave = "METEOR SHOWER: meteors crashed in Zone %d! Break them together!",
		MeteorBroken = "Meteor destroyed! One of the crates is yours.",
		OtherZone = "This crate is from Zone %d. Yours is a Zone %d crate.",
		AlreadyOpened = "One crate per player each wave. Wait for the next one!",
		NotEntitled = "This crate isn't yours. Join the next wave!",
	},
}

local meteorTotal = EventActions.FallTime + EventActions.MeteorLifetime + EventActions.MeteorCrateLifetime
assert(meteorTotal <= EventActions.WaveInterval, "Config.EventActions : météore et ses caisses plus longs que WaveInterval")
assert(EventActions.BallMoveTime + EventActions.CrateLifetime <= EventActions.WaveInterval, "Config.EventActions : caisses plus longues que WaveInterval")
assert(EventActions.Decor.RockFlightMax + EventActions.MeteorLifetime + EventActions.MeteorCrateLifetime <= EventActions.WaveInterval, "Config.EventActions : roche du volcan et ses caisses plus longues que WaveInterval")
assert(EventActions.BallMoveTime >= 1, "Config.EventActions : la boule s'ouvre en 1 s, dans BallMoveTime")
local spread = EventActions.Zones
assert(EventActions.WaveInterval % spread.StopInterval == 0, "Config.EventActions : une vague doit contenir un nombre entier de rues de la boule")
assert((spread.DropStops - 1) * spread.StopInterval + spread.TravelMax + 1 + EventActions.CrateLifetime <= EventActions.WaveInterval, "Config.EventActions : caisses de la dernière rue plus longues que WaveInterval")
assert(EventActions.RingRadius <= EventActions.CenterClearance, "Config.EventActions : cercle de secours hors de la place libre")

export type EventActions = typeof(EventActions)

return DeepFreeze(EventActions)
