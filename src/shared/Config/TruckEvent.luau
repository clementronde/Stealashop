--!strict
-- Événement camion (liaison L-049, décision de Clément du 2026-11-07 ; pas encore une tâche du
-- backlog). Un camion apparaît dans le couloir, les joueurs le cassent ensemble (PV partagés), il
-- explose et lâche ses colis, que tout le monde peut ramasser. Lu par TruckEventService (serveur) et
-- TruckController (client) ; interrupteur : Config/Features.TruckEvent.
--
-- Le doc ne fixe encore aucune valeur. Origine de chaque valeur, notée en commentaire :
--   « V0 provisoire, décision d'Ironix du 2026-11-07 » : décidé par Ironix, à reporter au journal du doc ;
--   « V0 »  V0 proposé, absent du doc, à régler en jeu.
-- Unités : secondes, studs, studs/s, radians/s.

local DeepFreeze = require(script.Parent.DeepFreeze)
local Balance = require(script.Parent.Balance)

-- Cantin 17/12 tard (Features.EventBoxesTop4 / EventBoxesTop4Dev) : au plus 4 colis par casse, les 4 meilleurs gardés
-- (« tu prends les 4 meilleurs dans toute la liste »). Lu une fois, au chargement. Modules absents (bancs) : coupé.
local function optionalSibling(name: string): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild(name)
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return {}
end
local TOP4_FEATURES: any = optionalSibling("Features")
local TOP4: boolean = TOP4_FEATURES.EventBoxesTop4 == true
	or (TOP4_FEATURES.EventBoxesTop4Dev == true and optionalSibling("ProductIds").IsDev == true)

-- Colis du camion, par type (clé de Balance.Heist.BoxTiers). Le temps de prise de chaque type est
-- celui des rayons (Balance.Heist.BoxTiers[Tier].GrabTime).
export type BoxCount = { Tier: string, Count: number }

-- Prototype de Clément (TruckBrakeAt 0,78 × TruckTime 3 s) : freins, et fin du roulage à vitesse constante.
local DRIVE_TIME = 0.78 * 3

local TruckEvent = {
	-- Apparition ---------------------------------------------------------------------------------
	SpawnIntervalMin = 8 * 60, -- V0 provisoire, décision d'Ironix du 2026-11-07 : un camion toutes les 8…
	SpawnIntervalMax = 12 * 60, -- V0 provisoire, décision d'Ironix du 2026-11-07 : … à 12 min, tiré au hasard
	SpawnZones = { 1, 2, 3, 4, 5, 6 }, -- V0 provisoire, décision d'Ironix du 2026-11-07 : zone tirée au hasard
	-- Seulement de jour : jamais pendant l'alerte ni la nuit. Un camion dû à ce moment-là attend le jour.
	MinDayLeft = 60, -- V0 : pas d'apparition si l'alerte de la nuit commence dans moins de 60 s
	DawnDelay = 30, -- V0 : pas d'apparition dans les 30 premières secondes du jour (ruée de l'aube)

	-- Vie du camion ------------------------------------------------------------------------------
	-- PV partagés, sans régénération = HPPerDamage × les dégâts conseillés de la zone où il passe
	-- (Zones[zone].AdvisedDamage) : 100, 1K, 30K, 1M, 32M, 200M (vague 68). V0 proposé (rééquilibrage v2, note
	-- equilibrage-v2-proposition.md, P2.6 ; avant : 1000 PV fixes) : un joueur seul au niveau du panneau, à
	-- 5 coups/s, le casse en 20 s (inchangé en passe 3). Calcul dans TruckEventService.
	HPPerDamage = 100,
	Lifetime = 3 * 60, -- V0 provisoire, décision d'Ironix du 2026-11-07 : pas cassé en 3 min, il part sans rien lâcher

	-- Colis --------------------------------------------------------------------------------------
	-- 12 colis, un par BoxSpawn_01 à _12, répartis au hasard sur les points.
	-- a440 (Features.ZoneBoxEverywhere) : chaque type devient un colis de zone (règle Config/Rewards.TierZoneBox : Standard
	-- → Zone, Premium → BestZone, Luxe → NextZone), zone de référence = celle du camion ; mêmes nombres.
	-- Cantin 17/12 tard (EventBoxesTop4) : les 4 meilleurs des 12 : les 2 Luxe (NextZone) et 2 Premium (BestZone).
	-- Cantin 21/12 (« camions trop forts ») : toujours 4 colis, mais 2 de la zone, 1 BestZone et 1 NextZone.
	Boxes = (if TOP4
		then {
			{ Tier = "Standard", Count = 2 },
			{ Tier = "Premium", Count = 1 },
			{ Tier = "Luxe", Count = 1 },
		}
		else {
			{ Tier = "Standard", Count = 6 }, -- V0 provisoire, décision d'Ironix du 2026-11-07
			{ Tier = "Premium", Count = 4 }, -- V0 provisoire, décision d'Ironix du 2026-11-07
			{ Tier = "Luxe", Count = 2 }, -- V0 provisoire, décision d'Ironix du 2026-11-07
		}) :: { BoxCount },
	BoxLifetime = 60, -- V0 provisoire, décision d'Ironix du 2026-11-07 : jamais ramassé, il disparaît (compté depuis l'atterrissage)
	-- L-166 (Q5, Clément : « c'est un événement, donc rare ») : à chaque ouverture d'un colis du camion, un objet de
	-- la zone suivante avec cette probabilité, sinon un objet de la zone du camion (L-033 : zone 1, Communs seulement).
	-- Retirée par Cantin le 27/11 (a516) : 0, l'objet sort de la zone du camion, SAUF pour les 2 colis NextZone : a530 (Cantin, 28/11), objet tiré dans la zone du camion + 1, étiquette « ZONE N+1 » (Shared/BoxZoneTag allumé ; camion en zone 6 : zone 6, sans étiquette).
	NextZoneChance = 0, -- avant : 0.1 (V0)
	ScatterRadius = 45, -- Cantin 11/12 : ×3 (avant 15) -- V0 provisoire, décision d'Ironix du 2026-11-07 : retombent dans ~15 studs autour du camion
	ScatterMinRadius = 18, -- Cantin 11/12 : ×3 (avant 6) -- V0 : pas plus près que 6 studs du centre du camion
	ScatterSpread = math.rad(50), -- V0 : écart au hasard autour de la direction centre du camion → point de sortie
	FlightTime = 1.1, -- V0 : durée du vol d'un colis
	FlightHeight = 9, -- V0 : hauteur de la cloche du vol, au-dessus de la ligne droite
	FlightSpins = 1.5, -- V0 : tours sur lui-même pendant le vol
	-- Colis qui ne se chevauchent pas au sol (demande d'Ironix du 2026-11-08, a42) : entre deux colis,
	-- au moins BoxGap studs bord à bord, d'après la largeur du modèle BOX_<Tier> de Clément. Sans place
	-- dans le cône de ScatterSpread, le point s'écarte de son côté, puis tout autour, puis plus loin.
	BoxGap = 10, -- Cantin 11/12 : ×3 (avant 1 : centre à centre ×3 jusqu à une largeur de 3,5) -- V0 : 1 stud entre deux colis (la largeur d'un colis + 1 stud, centre à centre)
	BoxFallbackWidth = 2, -- V0 : largeur d'un colis dont le modèle BOX_<Tier> n'est pas livré (bloc gris de CarryService)
	-- Invite des colis au sol (côté client) : quand plusieurs sont à portée, une seule s'allume, celle du
	-- colis le plus proche, un colis hors de l'axe de la caméra comptant plus loin : distance ×
	-- (1 + GrabCameraWeight × (1 − cos de l'angle)), donc × 1 devant, × 1,5 de côté, × 2 derrière.
	GrabCameraWeight = 0.5, -- V0

	-- Explosion (effet seulement, côté client : rien de ce qui compte n'en dépend) ------------------
	DebrisSpeedMin = 22, -- V0 : vitesse des pièces depuis BlastPoint…
	DebrisSpeedMax = 48, -- V0 : … tirée entre ces deux valeurs
	DebrisUpMin = 14, -- V0 : vitesse vers le haut, en plus…
	DebrisUpMax = 32, -- V0 : … tirée entre ces deux valeurs
	DebrisSpinMax = 7, -- V0 : rotation des pièces au plus (rad/s)
	DebrisGravity = 120, -- V0 : chute des pièces (studs/s²), un peu moins que la gravité du jeu
	DebrisBounce = 0.3, -- V0 : rebond au sol (part de la vitesse verticale gardée)
	DebrisLifetime = 3, -- V0 : les pièces restent 3 s…
	DebrisFadeTime = 1, -- V0 : … puis s'effacent en 1 s
	RemoveDelay = 4.5, -- V0 : le serveur retire la copie du camion 4,5 s après l'explosion (garder ≥ DebrisLifetime + DebrisFadeTime)
	ExplosionFx = true, -- V0 : explosion native de Roblox (feu et son) en attendant un effet de Clément
	ExplosionRadius = 14, -- V0 : taille de cette explosion (aucune force, aucun dégât)

	-- Sons de Clément (liaison L-071, point 7), des Sound cherchés par leur nom dans
	-- ReplicatedStorage/Assets/Sounds (sous-dossiers permis), joués côté client avec le volume et la
	-- portée de Clément. Absents : muets (une ligne en Studio). Le son de chaque coup reçu, SFX_TruckHit,
	-- est dans Config/HitFeedback.Truck.
	ExplosionSound = "SFX_TruckExplosion", -- à l'explosion, au point BlastPoint
	AlarmSound = "SFX_TruckAlarm", -- V0, choix d'Ironix : l'alarme se déclenche quand le camion est frappé…
	AlarmHold = 4, -- V0 : … et se tait 4 s après le dernier coup, ou à l'explosion (une boucle si Looped)
	-- Arrivée (vague 26, L-097 point 8 ; ui-feel-sons-victoire-camion.md : « SFX_TruckArrive au départ,
	-- SFX_TruckBrake à 78 % du trajet », trajet de 3 s dans le prototype de Clément) : sons 3D sur le camion,
	-- joués à son apparition (attribut SpawnedAt) chez ceux qui le voient arriver. Vague 29 (a97) : ils
	-- suivent le camion qui roule (copie locale de TruckController, voir plus bas).
	ArriveSound = "SFX_TruckArrive", -- klaxon, à l'apparition
	BrakeSound = "SFX_TruckBrake", -- freins à air…
	BrakeDelay = DRIVE_TIME, -- … 0,78 × 3 s après (valeurs du prototype de Clément, TruckBrakeAt × TruckTime) : début du dérapage
	ArriveMaxAge = 1, -- V0 proposé, absent du doc : camion reçu plus de 1 s après son apparition : pas de son d'arrivée

	-- Arrivée en roulant (vague 29, a97 ; L-105 point 2, vidéo docs/claude/references/camion/ENV_Event_Truck_Arrivee.mp4).
	-- Le serveur pose le camion à sa place finale dès l'apparition (PV, coups, colis : rien ne change) ;
	-- chaque client qui le voit arriver joue une copie locale, sans collision : le camion debout roule
	-- vers sa place, cabine devant, freine et dérape, se couche sur le côté (les deux conducteurs sont
	-- éjectés), retombe dans sa pose finale (FX_TruckDust), puis la copie laisse place au vrai camion.
	-- Pendant l'arrivée, le vrai camion (caché chez les clients) ne bloque personne : collisions et contacts
	-- coupés par le serveur, remis à la fin ; un joueur resté dedans en est sorti par le côté le plus proche.
	-- Un joueur qui arrive après voit le camion à sa place finale. ArriveDistance = 0 : plus d'arrivée.
	ArriveDistance = 90, -- prototype de Clément (TruckDistance) : point de départ, en studs derrière la place finale, dans l'axe du camion debout
	ArriveDriveTime = DRIVE_TIME, -- V0 proposé, absent du doc : roule à vitesse constante jusqu'aux freins (BrakeDelay)…
	ArriveSkidTime = 0.7, -- V0 proposé, absent du doc : … puis freine et dérape jusqu'à sa place (vitesse qui tombe à 0) ;
	-- vitesse de roulage = ArriveDistance / (ArriveDriveTime + ArriveSkidTime / 2), soit ~33 studs/s
	ArriveSwerveAngle = math.rad(20), -- V0 proposé, absent du doc : l'arrière chasse de 20° pendant le dérapage, puis revient
	ArriveTipTime = 0.55, -- V0 proposé, absent du doc : il se couche sur le côté (chute qui accélère) ; poussière à l'impact
	ArriveSettleTime = 0.3, -- V0 proposé, absent du doc : petit rebond après l'impact…
	ArriveSettleAngle = math.rad(5), -- V0 proposé, absent du doc : … de 5°
	-- Pose livrée par Clément : "Auto" (couché si ses conducteurs le sont, sinon si Pieces est plus large que
	-- haut ; sinon debout), "Lying" ou "Upright". Debout : le serveur le couche à sa place (ArriveTipSide).
	ArriveDeliveredPose = "Auto", -- V0 proposé, absent du doc
	ArriveTipSide = 1, -- V0 proposé, absent du doc : +1 = le toit part vers +X du pivot du camion, −1 vers −X (camion sans conducteur)
	ArrivePushMargin = 2, -- V0 proposé, absent du doc : joueur resté dans le camion à la fin : posé à 2 studs de son flanc
	-- Conducteurs éjectés (copie locale) : vol plané, chute, puis ils s'effacent (V0). Le vrai camion ne les
	-- montre plus (ils reviennent pour la poursuite à la fin du chrono, comme avant).
	DriverEjectAt = 0.35, -- V0 proposé, absent du doc : part de la chute où ils sont éjectés
	DriverEjectUp = 38, -- V0 proposé, absent du doc : vitesse vers le haut (studs/s)
	DriverEjectOut = 16, -- V0 proposé, absent du doc : vitesse vers l'extérieur du camion (studs/s)
	DriverEjectSpin = 6, -- V0 proposé, absent du doc : rotation en vol (rad/s)
	DriverGravity = 90, -- V0 proposé, absent du doc : chute (studs/s²)
	DriverLinger = 0.5, -- V0 proposé, absent du doc : au sol, puis…
	DriverFadeTime = 0.6, -- V0 proposé, absent du doc : … ils s'effacent

	-- Conducteurs (L-071, point 7) : les modèles avec un Humanoid que Clément range dans ENV_Event_Truck.
	-- Avec une animation Idle dans leur dossier Animations (Contract/Animations.Driver), le serveur la
	-- joue en boucle tant que le camion est là ; sans elle, ils restent immobiles.
	-- Poursuite (demande de Clément du 2026-11-10, liaison L-083 point 3) : à la fin du chrono du camion
	-- (Lifetime s après son apparition, ou plus tôt à l'alerte de la nuit), cassé ou non, les conducteurs
	-- réapparaissent d'un coup au point du camion et poursuivent les joueurs qui portent un colis de ce
	-- camion (GuardService.StartDriverChase : chemin, capture et coup du vigile de jour). Attrapé : le
	-- colis est perdu (il n'a pas de rayon où revenir), le joueur tombe comme avec un vigile.
	DriverChaseMax = 2, -- V0 proposé, absent du doc : un conducteur par porteur, 2 au plus (les 2 modèles de Clément), les porteurs les plus proches du camion d'abord
	-- Vitesse : la WalkSpeed actuelle du porteur poursuivi × ce multiplicateur, relue en continu. Un
	-- multiplicateur plutôt qu'une marge fixe : il rattrape au même rythme à 16 qu'à 70 studs/s (+3
	-- studs/s ferait +19 % à 16 mais +4 % à 70), et chaque conducteur suit son porteur, pas le plus rapide.
	DriverSpeedMultiplier = 1.2, -- V0 proposé, absent du doc : 20 % plus vite que son porteur
	-- V0 proposé, absent du doc : jamais moins vite (porteur ralenti ou immobilisé). Vague 61 (a198) : 20 à l'échelle 1,
	-- × Balance.Stats.RealSpeedScale (le camion, les pièces et l'éjection ne courent pas contre le joueur : inchangés).
	DriverMinSpeed = 20 * Balance.Stats.RealSpeedScale,
	DriverSpawnSpacing = 4, -- V0 proposé, absent du doc : écart entre les deux conducteurs à l'apparition (studs), de part et d'autre du pivot du camion

	-- Barre de vie au point HealthBarPoint (côté client) : BB_TruckHP de Clément (L-052), telle qu'il
	-- l'a faite. Ces deux valeurs ne servent qu'au repli, une copie de BB_WindowHP, tant qu'elle manque.
	HealthBarScale = 2, -- V0 : repli, deux fois la taille de la barre d'une vitrine (le camion fait 34 studs)
	HealthBarMaxDistance = 250, -- V0 : repli, visible de loin (la barre d'une vitrine garde la portée de Clément)

	-- Messages lus par le joueur (Notify à tous), en anglais (L-036) ----------------------------------
	Messages = {
		Spawned = "A truck appeared in Zone %d! Break it together!", -- V0 : %d = zone
		Exploded = "The truck exploded: grab the items!", -- V0
		Left = "The truck drove away.", -- V0 : pas cassé à temps
		LeftNight = "Night is coming: the truck drove away.", -- V0 : parti à l'alerte de la nuit
		-- a273 : « item » au lieu de « box » (l'objet sort tout de suite de la caisse) ; V0 proposé (Cantin, 23/11).
		-- lot98 : phrases d'a412 (sans « box » non plus).
		DriversChase = "The truck drivers are after you! Run to the safe zone!", -- V0 proposé, absent du doc : au porteur poursuivi
		DriverCaught = "Caught by a truck driver! You lost the loot.", -- V0 proposé, absent du doc : au porteur attrapé
	},
	GrabActionText = "Grab", -- V0 : invite d'un colis du camion au sol, au-dessus de « Premium Box »

	-- Mise en scène A de Clément et repère ensuite (L-1029, 23/12 ; docs/claude/notes/2026-12-23_camion/scene_camion.md et
	-- tools/clement/video/camion_scene_A_LAB.luau, repris tels quels). Features.TruckCutscene et TruckGuide, lus par
	-- TruckEventService, TruckSceneController et Controllers/Truck. Temps en s depuis SpawnedAt (l'apparition du camion),
	-- sauf « After » : depuis l'impact au sol = ArriveDriveTime + ArriveSkidTime + ArriveTipTime, jamais en dur.
	-- Places : X le long de la rue, Y au-dessus du repère TruckSpawn, Z sur le côté (× le sens du repère), en studs.
	Cutscene = {
		OnlyFirst = false, -- true : seulement au premier camion vu dans la session (Cantin y pense si elle lasse)
		AnnounceTime = 1, -- Clément : les clients sont prévenus 1 s avant que le camion soit posé
		StreamTime = 1, -- Clément : temps laissé à RequestStreamAroundAsync pour charger la rue
		StartWindow = 0.4, -- V0 : nouvelle reçue plus tard après l'apparition : pas de scène (la caméra sauterait)
		TruckBy = 1.25, -- V0 : camion toujours pas reçu quand la caméra arrive : la scène s'arrête
		EndMargin = 0.5, -- V0 : filet, scène rendue au plus tard ce temps après sa fin

		-- Caméra : le départ est la caméra du joueur, puis la même 2,5 studs plus loin, puis ces 4 plans, puis retour.
		Recoil = { Time = 0.28, Back = 2.5, Up = 0.7, LookUp = 1 }, -- Clément
		Depth = 79.16, -- LAB : point regardé par la caméra du joueur, à cette distance devant elle
		Plans = {
			{ At = 1.25, Eye = { X = -46, Y = 8.5, Z = -10 }, Look = { X = 10, Y = 13.5, Z = 0 }, Fov = 64 },
			{ After = -0.1, Eye = { X = -42, Y = 9.5, Z = -13 }, Look = { X = -2, Y = 11, Z = -2 }, Fov = 60 },
			{ After = 0.3, Eye = { X = -39, Y = 12, Z = -14 }, Look = { X = -6, Y = 9.2, Z = -3.5 }, Fov = 56 },
			{ After = 1.8, Eye = { X = -36, Y = 11.5, Z = -14 }, Look = { X = -6, Y = 9, Z = -3.5 }, Fov = 53 },
		} :: { { At: number?, After: number?, Eye: { X: number, Y: number, Z: number }, Look: { X: number, Y: number, Z: number }, Fov: number } },
		ReturnTime = 0.55, -- Clément : retour au joueur, de + 1,80 à + 2,35
		Course = 400, -- Clément : studs parcourus au plus ; plus loin (ou derrière), saut au milieu de la course
		ReturnRise = 6, -- LAB
		Turn = { Time = 0.5, Rise = 6 }, -- Clément : demi-tour complet autour du joueur, 6 studs plus haut au milieu
		Shake = { Size = 0.55, Decay = 0.11, Rate = 60 }, -- Clément : 0,55 × exp(−d / 0,11) à l'impact ; Rate (rad/s) V0

		-- Camion, sur la copie locale seulement.
		Doors = { "RearDoor_L", "RearDoor_R" } :: { string },
		DoorsOpenAfter = 0.25, -- Clément
		DoorsOpenTime = 0.2, -- LAB
		DoorsShutAfter = 1, -- Clément
		DoorsShutTime = 0.1, -- LAB
		DoorsAngle = 100, -- LAB (degrés)
		Crates = { "BOX_Rare", "BOX_Rare", "BOX_Epic", "BOX_Legendary" } :: { string }, -- LAB
		CrateSize = 4, -- LAB : plus grande dimension
		CrateDelay = 0.08, -- LAB
		CrateTime = 0.45, -- LAB
		CrateMouthHeight = 10.15, -- LAB : milieu de la caisse, camion debout
		Beacon = { Name = "Beacon", Color = { 255, 140, 26 }, Range = 26, High = 5, Low = 0.3, Period = 0.4 }, -- LAB

		-- Écran UI_TruckGuide de Clément (facultatif), partie Scene.
		Screen = "UI_TruckGuide",
		BannerAt = 0.05, -- Clément
		SkipLabelAt = 0.28, -- V0, planche A : pas encore là à 0,2 s
		SkipAfter = 0.5, -- Clément, 26/12 : rien ne passe la scène avant « Tap to skip » plus 0,5 s
		SkipFresh = 0.5, -- V0 : un clic, un toucher ou un saut moins de 0,5 s après le précédent est la suite d'une série, pas un geste pour passer
		CratesAfter = 0.33, -- Clément
		HitAfter = 1.08, -- Clément
		BatHitsAfter = { 1.34, 1.66 } :: { number }, -- Clément
		BatSwing = { Rest = -40, Hit = 20, Time = 0.12 }, -- V0 : angles (degrés) et durée d'un aller
		Pop = { From = 0.25, Time = 0.28 }, -- note de UI_EventTop : annonce de 25 % à 100 %, Back Out, 0,28 s
		PromptPop = { From = 0.4, Time = 0.22 }, -- note de UI_EventTop : textes de 40 % à 100 %, 0,20 à 0,24 s
		Texts = {
			Incoming = "TRUCK INCOMING !",
			IncomingZone = "Zone %d",
			Crash = "TRUCK CRASH !",
			CrashZone = "Go to zone %d !",
			Crates = "Crates inside !",
			Hit = "Hit the truck !",
		},

		-- Sons déjà livrés : klaxon et freins restent à TruckController.
		CrashSound = "SFX_TruckHit", -- V0 : « choc à l'impact », Clément n'a pas nommé le son
		AlarmAtReturn = true, -- Clément : SFX_TruckAlarm au loin pendant le retour

		-- Protection du serveur pendant la scène (Services/Truck/SceneSafe).
		SafeSettle = 0.6, -- V0 : temps laissé au joueur pour s'arrêter (il courait, retard du réseau)
		SafeMove = 6, -- V0 : studs ; passé ce temps, un pas plus long fait tomber la protection

		-- Repère, tant que le camion est là (Features.TruckGuide).
		HideNear = 50, -- Clément : plus près, l'icône est cachée
		MarkerHeight = 22, -- V0 : icône au-dessus du repère TruckSpawn
		Edge = { X = 0.22, Top = 0.16, Bottom = 0.72, Y = 0.445 }, -- V0, mesuré sur la planche : place au bord de l'écran (parts de l'écran)
		ArrowOffset = 48, -- pose de Clément : ArrowSide à 48 px du milieu
		TextEvery = 0.25, -- V0 : distance réécrite 4 fois par seconde
		HPEvery = 0.5, -- V0 : TruckHP republié au plus toutes les 0,5 s (jamais à chaque coup)
		Large = 710, -- mêmes seuils que UI_EventTop (hauteur de l'écran, px)
		Full = 1080,
		Smoke = { -- LAB : une pièce invisible et un ParticleEmitter
			Forward = 4,
			Height = 10,
			Before = 0.1, -- s avant l'impact
			Texture = "rbxasset://textures/particles/smoke_main.dds",
			From = { 255, 122, 20 },
			To = { 255, 176, 92 },
			SizeFrom = 5,
			SizeTo = 26,
			LifeMin = 7,
			LifeMax = 8,
			Rate = 5,
			SpeedMin = 12,
			SpeedMax = 15,
			Spread = 7,
			SpinMax = 15,
			LightInfluence = 0.5,
		},
	},
}

-- L-873 (Clément 13/12, Features.ShortCorridor / ShortCorridorDev, Balance.ShortCorridor) : map courte du DEV, mesurée le
-- 13/12 (vitrines à |z| 64,5 au lieu de 120,4 : 0,5357 ; couloir 1 320,8 au lieu de 2 437,6 : 0,5418). Remplacé ici, après
-- coup : les lignes plus haut restent les valeurs de l'interrupteur coupé.
--   ScatterRadius 45 → 24 et ScatterMinRadius 18 → 9,6 (× 0,5357, la place entre l'axe et les vitrines) : colis à 24 + 20
--     (LANDING_EXTRA_RADIUS de TruckEventService) = 44 studs au plus du camion posé sur l'axe, jamais dans une vitrine (64,5) ;
--     BoxGap (l'écart de Cantin entre deux colis, 11/12) ne change pas ;
--   ArriveDistance 90 → 49 (× 0,5418) : le camion de la zone 1 (x 89,9, tourné de 30°) partait de x 12, dans la bouche du
--     hub (ZoneGate_1 à x 30,4) ; il part de x 47,5. Vitesse gardée (33,46 studs/s) : ArriveDriveTime 2,34 → 1,274 et
--     ArriveSkidTime 0,7 → 0,381 (× 49 / 90) ; BrakeDelay (son des freins) suit ArriveDriveTime.
if Balance.ShortCorridor == true then
	local truck = TruckEvent :: any
	truck.ScatterRadius = 24
	truck.ScatterMinRadius = 9.6
	truck.ArriveDistance = 49
	truck.ArriveDriveTime = 1.274
	truck.ArriveSkidTime = 0.381
	truck.BrakeDelay = 1.274
end

export type TruckEvent = typeof(TruckEvent)

return DeepFreeze(TruckEvent)
