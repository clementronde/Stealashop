--!strict
-- Passants du marché (liaison L-585, L-587 ; Clément, 01/12) : des PNJ qui poussent un caddie et se baladent sur les
-- trottoirs d'une zone, sur le circuit des témoins (WitnessPaths). Lu par PasserbyService (serveur). Interrupteurs :
-- Features.Passersby (partout) et PassersbyDev (jeu DEV et TEST, Config/ProductIds.IsDev).
-- Toutes les valeurs sont « V0 proposé (02/12) » : absentes du doc, à régler en jeu.
-- Unités : secondes, studs, studs/s.

local DeepFreeze = require(script.Parent.DeepFreeze)

-- Les passants d'une zone : Count copies des modèles NPC_Passerby_Z<n>_<NN> de ReplicatedStorage/Assets/Passersby/Models
-- (chacun à son tour s'il y en a plusieurs), chacune avec une copie du caddie Cart de Assets/Passersby/Props.
-- Cart absent (nil) : passant sans caddie, les deux mains libres (zone 2, pirate, L-705). Feature : nom d un interrupteur
-- de Config/Features (et sa variante Dev) qui doit aussi être allumé pour cette zone ; absent = la zone suit Passersby seul.
export type ZoneSpec = { Zone: number, Count: number, Cart: string?, Feature: string?, Shout: boolean? }
-- Shout : le passant de cette zone crie à la casse (animation Shout, décision de Cantin du 11/12), derrière
-- Features.PasserbyShoutOnBreak, au lieu de s'enfuir.

local Passerby = {
	-- Assets de Clément (L-585) : ReplicatedStorage/Assets/<Folder>/<ModelsFolder> et /<PropsFolder>.
	Folder = "Passersby",
	ModelsFolder = "Models",
	PropsFolder = "Props",
	ModelPrefix = "NPC_Passerby_Z", -- suivi du numéro de la zone et de « _ » : NPC_Passerby_Z1_01
	CartRoot = "CartRoot", -- la PrimaryPart du caddie
	CartAnchor = "CartAnchor", -- Attachment de CartRoot : la place du HumanoidRootPart du passant
	ActiveFolder = "ActivePassersby", -- dossier créé par le code dans le Workspace (comme ActiveGuards), hors de la map

	Zones = {
		{ Zone = 1, Count = 3, Cart = "ENV_Z1_Caddie" }, -- V0 proposé (02/12) : 3 passants dans la zone 1 « le marché »
	{ Zone = 2, Count = 3, Cart = nil, Feature = "PassersbyZ2", Shout = true }, -- V0 (10/12, L-705) : le passant pirate, 3 dans la zone 2, sans caddie
	} :: { ZoneSpec },

	-- La balade (sur le circuit WitnessPaths de la zone, comme les témoins) ---------------------------------------------
	WalkSpeed = 5, -- V0 proposé (02/12) : un peu moins vite que les témoins (6), il pousse un caddie
	WalkAnimSpeed = 5, -- V0 proposé (02/12) : vitesse au sol pour laquelle Walk est faite (vitesse de lecture = WalkSpeed / ceci)
	WalkAnimMin = 0.5, -- V0 proposé (02/12) : bornes de la vitesse de lecture de Walk
	WalkAnimMax = 1.6,
	-- V0 proposé (02/12) : décalage (studs) sur la droite de son sens de marche ; 0 = sur le circuit même, entre les
	-- voies des deux témoins (Witness.Avoid.Lane). Aucun test d'obstacle : ne pas dépasser 1 sans regarder en jeu.
	LaneOffset = 0,
	PointReached = 2, -- V0 proposé (02/12) : un point du circuit est atteint à cette distance (à plat)
	PauseChance = 0.2, -- V0 proposé (02/12) : à chaque point atteint, chance de s'arrêter (Idle)…
	PauseMin = 2, -- V0 proposé (02/12) : … entre PauseMin…
	PauseMax = 5, -- V0 proposé (02/12) : … et PauseMax s
	StuckTime = 3, -- V0 proposé (02/12) : sans avancer d'un stud pendant ce temps, il vise le point suivant
	MoveRefresh = 2, -- V0 proposé (02/12) : MoveTo redonné à ce rythme (Humanoid.MoveTo lâche au bout de 8 s)
	StepInterval = 0.1, -- V0 proposé (02/12) : cadence de la boucle serveur

	-- Balade variée (Clément, 16/12, L-935 point 21 : « les passants sont trop linéaires ») : derrière Features.CrowdVariety
	-- (PROD) / CrowdVarietyDev (DEV et TEST). Coupé : la balade d'avant, au pas près. Toutes les valeurs sont « V0 proposé
	-- (16/12) » : à régler en jeu. Les animations restent Idle, Walk, Look, Flee, Shout (Walk jouée plus ou moins vite).
	Variety = {
		-- Allure : chaque passant tire à sa création un facteur dans [1 − PersonalityJitter, 1 + PersonalityJitter] (un flâneur,
		-- un pressé) et chaque tronçon un second dans [1 − LegJitter, 1 + LegJitter] ; vitesse = WalkSpeed × les deux.
		PersonalityJitter = 0.25,
		LegJitter = 0.15,
		-- À chaque point atteint (hors fuite) : demi-tour avec TurnBackChance (il repart par le tronçon qu'il vient de faire).
		-- Jamais de raccourci d'un point à l'autre : le circuit est le trottoir, un raccourci couperait la rue.
		TurnBackChance = 0.15,
		-- Arrêts (Idle) : plus fréquents et de durée variable (remplacent PauseChance, PauseMin, PauseMax).
		PauseChance = 0.4,
		PauseMin = 1,
		PauseMax = 8,
		-- Arrêt au milieu d'un tronçon : chance à chaque MoveRefresh (2 s) en marche ; V0 0,03, soit environ un arrêt par minute.
		MidStopChance = 0.03,
		-- Zigzag : l'écart sur le côté du trajet (studs) dérive à chaque MoveRefresh d'au plus WanderStep et reste dans
		-- ±WanderMax. Aucun test d'obstacle (voir LaneOffset) : la même prudence, ne pas dépasser 1.
		WanderMax = 0.8,
		WanderStep = 0.4,
	},

	-- Virages arrondis, vitesse par modèle, gestes à l'arrêt (L-1008 point 2, Cantin 22/12) : derrière Features.PasserbyLife2212.
	Life = {
		-- Virage : il quitte le tronçon à TurnCut studs du coin (au plus 40 % d'un tronçon) et le retrouve à TurnCut studs
		-- après, par TurnPoints points d'une courbe toujours à l'intérieur du coin. Il s'écarte du circuit de 0,25 × TurnCut
		-- au plus, soit 1,5 stud : moins que les PointReached = 2 studs dont il coupe déjà un coin sans ce réglage.
		TurnCut = 6, -- V0 (22/12)
		TurnPoints = 4, -- V0 (22/12)
		TurnReached = 1.5, -- V0 (22/12) : un point de la courbe est atteint à cette distance (à plat)
		TurnAngleMin = 15, -- V0 (22/12) : degrés ; moins : tout droit…
		TurnAngleMax = 150, -- V0 (22/12) : … plus (bout d'un aller-retour) : demi-tour sur place, comme avant
		TurnClear = 4, -- V0 (22/12) : studs ; largeur libre autour de la courbe (corps de 2) ; moins : coin sec, comme avant
		-- Attributs facultatifs WalkSpeed et WalkAnimSpeed du modèle, ramenés entre ces bornes (studs/s) ; absents ou pas un
		-- nombre : Passerby.WalkSpeed et WalkAnimSpeed. L'allure variée (Variety) s'applique par-dessus.
		OwnSpeedMin = 1.5, -- V0 (22/12) : le flâneur est à 3
		OwnSpeedMax = 10, -- V0 (22/12) : le pressé est à 8
		-- Gestes : à chaque arrêt, une des animations Pause_* du modèle, au hasard ; aucune possible : Idle.
		PausePrefix = "Pause_",
		WindowPause = "Pause_Window", -- tourné vers la vitrine de magasin PNJ la plus proche de sa zone
		WavePause = "Pause_Wave", -- tourné vers le joueur le plus proche, à WaveDistance au plus ; sinon pas de salut
		PhonePause = "Pause_Phone",
		Phone = "Phone", -- pièce du modèle, visible seulement pendant PhonePause
		WaveDistance = 15, -- V0 (22/12) : studs, à plat
		GestureMin = 2.5, -- V0 (22/12) : s ; un arrêt avec geste dure au moins ce temps (Pause_Wave dure 2,2 s)
	},

	-- Le bruit du braquage ---------------------------------------------------------------------------------------------
	-- Un coup validé sur la vitrine d'un magasin PNJ (WindowService.OnHit) à HearDistance studs ou moins : il s'arrête,
	-- se tourne vers la vitrine (avec son caddie, en TurnTime s) et joue Look pendant LookTime s (chaque coup relance).
	HearDistance = 40, -- V0 proposé (02/12)
	LookTime = 4, -- V0 proposé (02/12)
	TurnTime = 0.4, -- V0 proposé (02/12)
	-- Vitrine cassée (WindowService.OnBroken) à FleeHearDistance studs ou moins : il s'enfuit avec son caddie (Flee) sur
	-- le circuit, dans le sens qui l'éloigne de la vitrine, à FleeSpeed, jusqu'à FleeDistance studs de la vitrine, au
	-- plus FleeMaxTime s, puis reprend sa balade (Walk) dans ce sens.
	FleeHearDistance = 60, -- V0 proposé (02/12)
	FleeSpeed = 14, -- V0 proposé (02/12) : un peu moins vite que les témoins (16), il pousse un caddie
	FleeAnimSpeed = 14, -- V0 proposé (02/12) : vitesse au sol pour laquelle Flee est faite (vitesse de lecture = FleeSpeed / ceci)
	FleeDistance = 50, -- V0 proposé (02/12)
	FleeMaxTime = 6, -- V0 proposé (02/12)
	-- Le cri du pirate (décision de Cantin, 11/12 : « le shout du pirate va se déclencher à la casse »). Vitrine cassée à
	-- ShoutHearDistance studs ou moins : il s'arrête, se tourne vers elle et joue Shout ShoutTime s (chaque casse relance),
	-- puis reprend sa balade.
	ShoutHearDistance = 60, -- V0 proposé (Cantin, 11/12) : comme FleeHearDistance
	ShoutTime = 4, -- V0 proposé (Cantin, 11/12) : 3 tours de l'animation (1,33 s)
	ShoutSound = "Passerby_Shout", -- V0 proposé (Cantin, 11/12) : Sound de ReplicatedStorage/Assets/Sounds au marqueur Shout ; absent = muet
}

export type Passerby = typeof(Passerby)

return DeepFreeze(Passerby)
