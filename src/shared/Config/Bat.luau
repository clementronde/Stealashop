--!strict
-- La batte, slot 2 (Partie 1, sections 6.2, 6.4 et 9.4). Lu par BatService (serveur), ToolService
-- (la batte donnée à chaque apparition), BatController (client), CarryService et TruckEventService
-- (colis au sol).
-- Usage 1 : le propriétaire frappe le voleur de sa boutique (même en zone safe).
-- Usage 2 : n'importe qui frappe un porteur de colis PNJ hors zone safe ; le colis tombe au sol.
-- Un objet volé à un joueur ne tombe jamais au sol : il revole vers le présentoir de son propriétaire.
-- a503 (Features.BatFreePvP / …Dev) : hors zone safe, n'importe qui frappe n'importe qui, sans immunité, en ragdoll.
-- Valeurs sans mention : celles du doc. « V0 » : V0 proposé, absent du doc, à régler en jeu.
-- Unités : secondes, studs, studs/s, degrés.

local DeepFreeze = require(script.Parent.DeepFreeze)

local Bat = {
	DisplayName = "Bat",
	Asset = "TOOL_Batte", -- modèle de Clément (convention 10.3), nom confirmé le 2026-11-07 (MOD-027)
	HotbarSlot = 2,

	-- Le coup, identique pour les deux usages ; un seul coup réussi suffit
	Range = 7, -- entre les HumanoidRootPart du frappeur et de la cible, mesuré par le serveur
	Cooldown = 0.8,
	StunDuration = 2, -- voleur ou porteur étourdi 2 s
	HitImmunity = 3, -- 6.4 : immunité aux coups de batte après en avoir reçu un
	FrontHalfAngle = 60, -- V0 : « devant le frappeur » = à 60° au plus de son regard, à l'horizontale (cône de 120°)
	PointBlankRange = 3, -- V0 : plus près que ça (à l'horizontale), la cible est touchée quel que soit l'angle
	-- Cantin (05/12, « elle rate trop » ; Features.BatReachV2 / …Dev) : le frappeur voit la cible en retard (ping) et le
	-- coup part à l'Impact, jusqu'à ImpactMaxWait s après le clic. Marge ajoutée à Range = vitesse horizontale réelle de
	-- la cible × (ping du frappeur + PadLatency), au plus PadMax ; une cible arrêtée n'a pas de marge.
	ReachV2 = {
		PadLatency = 0.1, -- s, V0
		PadMax = 6, -- studs, V0 (portée au plus 13 studs)
		FrontHalfAngle = 75, -- V0 : cône de 150° au lieu de 120°
	},
	-- Cantin 21/12 (Features.BatServerRewind / …Dev, Services/PvP/BatRewind) : le coup jugé comme le frappeur l'a vu, sans la
	-- marge de ReachV2 (le cône reste le sien). Secondes ; UpSeconds et ViewSeconds : tampons de réplication de Roblox mesurés le
	-- 24/11 (Config/Chase.ClientView : 0,34 s en tout, dont 0,12 d'affichage), qui restent à ping 0.
	Rewind = {
		ViewSeconds = 0.12, -- l'image d'un autre joueur chez le frappeur, en plus de son ping (aller-retour)
		UpSeconds = 0.22, -- le personnage du frappeur, copie du serveur en retard sur son coup
		MaxSeconds = 0.4, -- V0 : retour en arrière au plus (ping de 280 ms) ; au-delà, un ping gonflé exprès ne gagne rien
		WindowSeconds = 0.025, -- V0 : incertitude des deux tampons, essayée de part et d'autre ; plus : moins de coups vus refusés, plus de coups vus ratés comptés (banc batrewind)
		PaceSeconds = 0.1, -- V0 : chemin récent d'où vient l'allure du frappeur
		JumpStuds = 10, -- V0 : saut entre deux relevés au-delà de 1,5 fois sa marche + ça = téléportation, relevé vidé
		StallSeconds = 0.2, -- V0 : trou de réseau au plus compté dans ce saut (un joueur resté immobile, puis téléporté)
		CooldownSlack = 0.25, -- V0 : un coup peut arriver en avance d'autant (gigue) ; la cadence moyenne reste 1 par Cooldown
		PredictMemory = 1, -- V0 : s pendant lesquelles le son joué d'avance chez le frappeur remplace celui de la confirmation
	},
	-- 25/12 (Features.BatSeenHit / …Dev, avec BatServerRewind ; banc batte2512) : un coup vu touché compte, même en courant très
	-- vite. Les tampons de Rewind ne sont connus qu'à peu près : à 140 studs/s, 0,1 s d'erreur fait 14 studs. Le serveur attend donc
	-- la vraie place du frappeur ; le client, lui, n'envoie pas un coup qu'il voit manquer de peu. Tout est V0.
	SeenHit = {
		UpSlack = 0.12, -- s : un coup refusé pour sa place est rejugé de UpSeconds − ça à UpSeconds + ça après son arrivée
		ViewSlack = 0.08, -- s : erreur admise sur l'image de la cible, au lieu de Rewind.WindowSeconds
		MaxStuds = 24, -- studs : ces deux écarts ensemble, au plus (170 studs/s et 0,2 s en feraient 34) ; aucun à l'arrêt
		CooldownSlack = 0.42, -- s, au lieu de Rewind.CooldownSlack : le coup part au clic ou à l'Impact (0,167 s d'écart) ; même cadence
		AnswerSeconds = 0.1, -- s après l'aller-retour : sans réponse du serveur à l'Impact, le coup est refusé, pas de son de choc
	},
	ImpactMaxWait = 0.3, -- V0 : le coup part au marqueur Impact de SwingBat, au plus tard 0,3 s après le clic (comme les vitrines)

	-- Knockback du porteur de colis (usage 2) : force absente du doc
	KnockbackHorizontalSpeed = 40, -- V0 proposé, absent du doc : studs/s, dans le sens du coup
	KnockbackVerticalSpeed = 20, -- V0 proposé, absent du doc : studs/s vers le haut
	KnockbackDuration = 0.15, -- V0 : durée de la poussée (celle du coup du vigile)

	-- Cantin 21/12 (Features.SafeZoneBat / …Dev) : coup léger entre deux joueurs en zone safe, une petite poussée et rien
	-- d'autre. V0 : environ 2,4 studs dans le sens du coup.
	SafePush = {
		HorizontalSpeed = 16,
		VerticalSpeed = 6,
		Duration = 0.15,
	},

	-- L-986 (Cantin 22/12 ; Features.SafeHitInPlace / …Dev) : le coup léger ne déplace plus la cible, SafePush ne sert plus. Elle
	-- encaisse sur place (animations Pushed*), avec l'effet et le son de Clément ; pas encore posés : Bat.HitSound seul.
	SafeHit = {
		Effect = "FX_PlayerHit", -- Model de ReplicatedStorage/Assets/FX ; ses attributs Arret et Duration l'emportent
		Sound = "Batte_Coup", -- Sound de ReplicatedStorage/Assets/Sounds
		Stop = 0.04, -- s : arrêt sur image du frappeur et de la cible
		Duration = 0.4, -- s : vie de l'effet
		SwingLead = 2, -- studs : la batte arrive de la droite du frappeur, d'autant (côté touché)
		HeadGap = 0.12, -- studs : l'effet à côté de la tête
		HeadLift = 0.1,
	},

	-- a503 (décision de Cantin du 26/11) : PvP libre à la batte dans le couloir, sous Features.BatFreePvP (PROD) ou
	-- Features.BatFreePvPDev (jeu DEV). Hors zone safe, n'importe qui frappe n'importe qui (usage « Free » : cible qui
	-- ne porte rien), plus d'immunité après un coup (HitImmunity ignorée), et chaque coup dans le couloir éjecte la
	-- cible en ragdoll (mécanique de la référence « Steal an Egg », docs/references/Poursuite.md) : poussée dans le
	-- sens du coup, vers le haut, RagdollAirTime s en l'air, couchée, relevée RagdollTime s après le coup, assommée
	-- jusqu'à StunDuration. Une cible déjà au sol ou assommée par la batte ne se refrappe pas. Coupé : comme avant.
	RagdollAirTime = 0.45, -- V0 proposé (Cantin, 26/11) : temps de vol jusqu'à la hauteur de départ, sur sol plat ; couché, le corps finit ≈ 0,04 s plus bas (référence : 0,45 à 0,5 s en l'air)
	RagdollBackSpeed = 20, -- V0 proposé (Cantin, 26/11) : studs/s à l'horizontale dans le sens du coup (≈ 10 studs en l'air)
	RagdollTime = 2, -- V0 proposé (Cantin, 26/11) : du coup au relevé, à la fin de StunDuration (référence : relevé 2 à 2,5 s après le coup)
	RagdollWallMargin = 2, -- V0 proposé (Cantin, 26/11) : la poussée s'arrête à 2 studs d'un mur ou d'un plafond (rayon)
	-- Articulations du ragdoll : celles de Config/GlassThrow (RagdollUpperAngle, RagdollTwist), même module Shared/Ragdoll.

	-- L-580, film validé par Clément le 26/12 (Features.BatImpactFeel / …Dev ; note 2026-12-26_coup_de_batte.md) : dans la rue, la
	-- cible se plie sur la batte puis s'envole, au lieu de tomber en ragdoll tout de suite. Serveur : BatService (launch) ; client :
	-- Shared/Anim/BatImpact. Coupé, ou animation pas chargée chez la cible : le ragdoll ci-dessus.
	ImpactFeel = {
		ContactSeconds = 0.167, -- du clic au contact à l'écran du frappeur (marqueur Impact de SwingBat, départ compris)
		Stop = 0.12, -- arrêt du frappeur et de la cible, si le coup touche (dans le vide : AnimFeel.Hitstop)
		FoldRate = 0.556, -- vitesse de BatLaunchShort pendant l'arrêt : ses images 0 à 2, le corps se plie
		StartRate = 0.8, -- tous les coups de batte : vitesse du geste au clic…
		SwingRate = 1.6, -- … puis à SwingStart ; 1 après l'Impact. 0,1 s ÷ 0,8 + 0,067 s ÷ 1,6 = 0,167 s : le contact ne bouge pas
		-- Caméra du frappeur (valeurs de GlassThrow.ShakeHitter*), Angle en degrés.
		Shake = { Duration = 0.2, Amplitude = 0.22, AngleDegrees = 0.8, Frequency = 22 },
		LaunchWait = 0.5, -- V0 : s ; contact jamais annoncé à la cible (coup interrompu) : Stunned
		PreviewMax = 0.6, -- V0 : s ; pose tenue d'avance sur la cible chez le frappeur, au plus
		GroundMargin = 0.5, -- V0 : studs ; plus haut que ça sous ses pieds, la cible est encore en l'air
	},

	-- Colis au sol après un coup (usage 2)
	DroppedLifetime = 90, -- Cantin 18/12 : 1 min 30 (avant 15 s) ; sans être ramassé, il retourne sur son rayon d'origine (ou chez sa victime)
	DroppedGrabTime = 0.5, -- prise en 0,5 s, mains vides, quel que soit le type de colis
	DroppedGrabMaxDistance = 8, -- GrabDropped (9.4)
	GrabActionText = "Grab", -- V0 : invite d'un colis tombé au sol, au-dessus de « Premium Box » (comme le camion)

	-- Son du coup qui touche (vague 26, ui-feel-sons-victoire-camion.md : « à jouer quand le serveur
	-- confirme un coup ») : Sound de Clément dans Assets/Sounds, joué en 3D sur la cible par chaque
	-- client quand l'attribut BatStun de la cible apparaît (posé par BatService à chaque coup réussi).
	HitSound = "SwingBat_Hit",

	-- Messages lus par le joueur (Notify), en anglais (L-036)
	Messages = {
		-- Vague 50 (a158) : ce qui tombe est un objet (le colis porté n'existe plus) ; les clés gardent leur nom.
		BoxKnockedDown = "You got hit! Your item fell to the ground.", -- V0 : au porteur frappé (usage 2)
		TargetShielded = "Beginner shield: you can't knock their item down yet.", -- V0 : au frappeur (6.4)
		TargetShieldedFree = "Beginner shield: you can't hit them yet.", -- a503, V0 : au frappeur, cible qui ne porte rien
		UseTool = "Use your tool to break windows!", -- L-824 (Features.BatGlassHint), texte de Clément : batte sur une vitrine PNJ
	},
	-- L-1040 (texte de Clément, 24/12 ; Features.TutoWaitBar) : Messages.UseTool en grand dans UI_Explain (NotifyController).
	UseToolExplain = 'BREAK <font color="#FFB82E">WINDOWS</font> WITH YOUR TOOL!',
	-- L-824 (Features.BatGlassHint) : au plus un message UseTool toutes les GlassHintInterval s par joueur. V0 :
	GlassHintInterval = 5,
}

export type Bat = typeof(Bat)

return DeepFreeze(Bat)
