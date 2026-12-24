--!strict
-- Interrupteurs à chaud (a442, 25/11 ; check-up a417 P5, condition de la décision C2 de Cantin du 24/11) : rallumer
-- ou éteindre un interrupteur de Config/Features en PROD sans republier. Logique : Shared/LiveFeatures ; commande
-- d'admin : server/Services/LiveFeaturesService. Toutes les valeurs sont V0 proposées (2026-11-25), absentes du doc.
--
-- Où se règle un interrupteur en ligne : Creator Hub > le jeu > Configs, une clé booléenne KeyPrefix .. <Nom>
-- (« Feature_ChaseV3 » = true ou false), publiée. Clé absente : la valeur du fichier Config/Features. DEV et PROD
-- sont deux jeux : chacun a ses propres clés.

local DeepFreeze = require(script.Parent.DeepFreeze)

local LiveFeatures = {
	-- false = le fichier seul, comme avant a442 (ni ConfigService, ni attributs, ni commande d'admin).
	Enabled = true,
	-- Clé de ConfigService d'un interrupteur : KeyPrefix .. son nom dans Config/Features, de type booléen.
	KeyPrefix = "Feature_",
	-- Serveur : attente maximale de la première lecture de ConfigService au démarrage, avant que les services ne
	-- lisent leurs interrupteurs. Au-delà : le fichier ; la réponse tardive ne vaut que pour les interrupteurs de Hot.
	BootWaitSeconds = 5,
	-- Client : attente maximale de l'état posé par le serveur (attribut ReadyAttribute du module Config/Features).
	ClientWaitSeconds = 10,
	-- Serveur : nouvel essai de ConfigService après une erreur de lecture.
	RetrySeconds = 60,
	-- Attribut du module Config/Features posé par le serveur quand son état est prêt (les clients l'attendent).
	ReadyAttribute = "LiveFeaturesReady",
	-- Interrupteurs qui changent sur un serveur déjà lancé (ConfigService ou commande d'admin) : lus seulement au
	-- moment de l'action, côté serveur comme côté client (inventaire d'a442). Tous les autres prennent la valeur de
	-- ConfigService au prochain serveur : ils sont lus au chargement d'un module ou dans Init / Start, et un
	-- changement en cours de route laisserait le client et le serveur, ou deux services, en désaccord.
	-- Ajouter un nom ici seulement après avoir vérifié que chaque lecture se fait au moment de l'action.
	Hot = {
		DenounceRecover = true, -- DisguiseService, à la capture par la police
		HeistPartnerBonus = true, -- StoreHeistService, à la rentrée en base de l'objet
		IndexMutations = true, -- IndexController, à l'affichage de l'index
		ShopGlassThrow = true, -- GlassThrowService.IsEnabled, au coup du propriétaire
		ShopGlassThrowDev = true,
		BatFreePvP = true, -- a503 : BatService, à chaque coup de batte (règle, immunité, ragdoll)
		BatFreePvPDev = true,
		DepositInsideOnly = true, -- Cantin 11/12 : PvPService.depositAllowed, à chaque contrôle du dépôt (10 fois par seconde)
		DepositInsideOnlyDev = true,
		ShopGlassRebuildWithInside = true, -- Cantin 12/12 : PvPService.rebuildGate, à chaque contrôle du point d'attente de la reconstruction (serveur seul)
		ShopGlassRebuildWithInsideDev = true,
		BatReachV2 = true, -- Cantin (05/12) : BatService, à chaque coup (marge de portée, angle)
		BatReachV2Dev = true,
		BatServerRewind = true, -- Cantin 21/12 : BatRewind.On, à chaque relevé et à chaque coup ; BatController, à chaque coup (son)
		BatServerRewindDev = true,
		TutorialSkipInStudio = true, -- Cantin (06/12) : TutorialService.start, à chaque arrivée sur la parcelle (Studio seulement)
		AurasRemoved = true, -- L-645 (07/12) : Config/AuraMerge, lu à chaque coup, achat, équipement, don et ouverture de boutique ; CosmeticService et les boutiques se remettent à jour au changement
		AurasRemovedDev = true,
		RemoteGuards = true, -- 08/12 (revue des remotes) : PotionService et PawnShopService, à chaque PickPotion et appel au receleur
		RemoteGuardsDev = true,
		UiCenterScale = true, -- L-1025 (23/12) : Motion.centerScale, relu à chaque animation de taille
		UiCenterScaleDev = true,
		NextZoneCountdown = true, -- L-721 (10/12) : NextZoneService et NextZoneController, relus chaque seconde ou minute
		NextZoneCountdownDev = true,
		GuardScale = true, -- a518 : GuardService, à l'apparition de chaque vigile (Guard/Scale)
		GuardScaleDev = true,
		CarryWeightLabel = true, -- L-755 : CarryService.itemLabel, à chaque objet soulevé (Carry/WeightLabel)
		CarryWeightLabelDev = true,
		GuardDayPatrol = true, -- a518 : GuardService, à chaque image (Guard/DayPatrol : ronde posée ou retirée)
		GuardDayPatrolDev = true,
		GuardAlert = true, -- L-602 : GuardService._AlertTick, à chaque image (Guard/DayAlert : coupé, tag, jauge et lampe retirés)
		GuardAlertDev = true,
		StoreStealth = true, -- L-616 : lu à chaque appel (StoreHeistService.Stealth, Guard/DayAlert, WindowService)
		StoreStealthDev = true,
		StoreNoLateEntry = true, -- L-635 : StoreHeistService.NoLateEntry, à chaque entrée d'un joueur dans un magasin PNJ
		StoreNoLateEntryDev = true,
		StealthLightOnCarry = true, -- Cantin 06/12 : StealthController, à chaque changement de portage ou d'entrée (client seulement)
		StealthLightOnCarryDev = true,
		StealthZoneDim = true, -- Cantin 10/12 : StealthController, à chaque entrée dans un magasin PNJ (client seulement)
		StealthZoneDimDev = true,
		GuardFlashlight = true, -- Cantin 05/12 : lampe en main (Guard/Flashlight) ; jour : à chaque pas, nuit : à la pose du vigile
		GuardFlashlightDev = true,
		GuardLightCone = true, -- Cantin 05/12 : GuardLightConeController (pas du client), Guard/DayAlert (lampe), StealthController (entrée)
		GuardLightConeDev = true,
		ClientMarkerSounds = true, -- 06/12 (L-566) : Npc/NearSound, à chaque son (le client joue ce que le serveur lui envoie)
		ClientMarkerSoundsDev = true,
		GuardPatrolSmooth = true, -- Cantin 06/12 : Guard/PatrolSmooth, lu à chaque pas de ronde de jour (GuardService)
		GuardPatrolSmoothDev = true,
		GuardNavV2 = true, -- Cantin 06/12 : Guard/Nav, lu à chaque pas de ronde, d'inspection et de poursuite (GuardService)
		GuardNavV2Dev = true,
		NightRoutes = true, -- Cantin 09/12 : Guard/NightRoutes, lu à chaque tombée de la nuit (GuardService.StartNightPatrol)
		NightRoutesDev = true,
		NightGuards = true, -- Cantin 11/12 : NightCycleService, lu à chaque tombée de la nuit (vigiles de nuit lancés ou non)
		NightTeleportHome = true, -- Cantin 11/12 (provisoire) : NightCycleService, lu à chaque tombée de la nuit
		VanBillboardDistance = true, -- Cantin 06/12 : ArmoredVanController, relu chaque seconde tant qu'un fourgon est là (client seulement)
		VanBillboardDistanceDev = true,
		SettingsFix = true, -- Cantin 06/12 : SettingsController (à chaque clic, à chaque envoi), SettingsService (au chargement, à chaque sauvegarde)
		SettingsFixDev = true,
		ChaseOnTake = true, -- Cantin 05/12 : GuardService._ChaseOnTake, à chaque prise d'un objet sur le rayon
		ChaseOnTakeDev = true,
		ChaseOnStoreExit = true, -- Cantin 10/12 soir : GuardService._ChaseOnTake (à chaque prise) et _ExitWatchTick (à chaque pas)
		ChaseOnStoreExitDev = true,
		HeistNoTimer = true, -- Cantin 05/12 : HeistController, à chaque chrono reçu et à chaque InHeist (client seulement)
		HeistNoTimerDev = true,
		ShelfSight = true, -- Cantin 05/12 : StoreHeistService (reachRefusal) et HeistController, à chaque vérification
		ShelfSightDev = true,
		GuardInspect = true, -- Cantin 05/12 : Guard/Inspect, lu à chaque repérage et à chaque pas de ronde (GuardService)
		GuardInspectDev = true,
		GuardConeMatch = true, -- Cantin 06/12 : Guard/ConeMatch (chaque contrôle de GuardService._AlertTick), GuardLightConeController (pas du client)
		GuardConeMatchDev = true,
		GuardConeEdgeFix = true, -- Cantin 07/12 : Guard/ConeMatch (marge de portée) et Guard/DayAlert.AtSill (seuil), à chaque contrôle de GuardService._AlertTick
		GuardConeEdgeFixDev = true,
		GuardNoticeTrot = true, -- Cantin 06/12 : Guard/Notice (chaque contrôle et chaque pas de ronde), WitnessController (pas du client)
		GuardNoticeTrotDev = true,
		GuardNoticeTrot2x = true, -- Cantin 07/12 soir : Guard/Notice (Fast : chaque contrôle de GuardService._AlertTick et départ du trot), Guard/Readable
		GuardNoticeTrot2xDev = true,
		GuardConeInstantRed = true, -- Cantin 09/12 : GuardLightConeController.colorFor, lu à chaque pas (client seulement)
		GuardConeInstantRedDev = true,
		GuardStateReadable = true, -- Cantin 07/12 : Guard/Readable (chaque contrôle et chaque pas de GuardService), WitnessController, GuardLightConeController, GuardNoticeCourse (pas du client)
		GuardStateReadableDev = true,
		SeenEdgeSignal = true, -- Cantin 07/12 : GuardSeenEdgeController, relu à chaque pas (client seulement ; « /feature SeenEdgeSignalDev on »)
		SeenEdgeSignalDev = true,
		GuardCatchRagdoll = true, -- a518 : GuardService, à chaque capture par un vigile de magasin (Guard/CatchRagdoll)
		GuardCatchRagdollDev = true,
		GuardCatchRagdollOnly = true, -- a537 : GuardService et Guard/CatchRagdoll, à chaque capture en ragdoll (L-501)
		GuardCatchRagdollOnlyDev = true,
		CatchThrowV2 = true, -- a600 : Guard/CatchRagdoll.Throw, à chaque capture en ragdoll
		CatchThrowV2Dev = true,
		RagdollCap = true, -- Cantin 09/12 : Shared/RagdollCap, lu à chaque projection (Guard/CatchRagdoll.Throw, BatService)
		RagdollCapDev = true,
		ChaseCloseFactor = true, -- 03/12 : GuardService._LawSpeed, à chaque image de poursuite
		ChaseCloseFactorDev = true,
		ChaseIntercept = true, -- Cantin 07/12 : Shared/ChaseIntercept, lu à chaque pas de poursuite (GuardService) et à chaque image du client (GuardViewController)
		ChaseInterceptDev = true,
		ChaseStopCatch = true, -- Cantin 07/12 : Guard/StopCatch, lu à chaque pas de poursuite et à chaque capture (GuardService)
		ChaseStopCatchDev = true,
		ChaseCloseIntercept = true, -- Cantin 07/12 soir : Shared/ChaseClose, lu à chaque pas de poursuite (GuardService, Guard/Close) et à chaque image du client (GuardViewController)
		ChaseCloseInterceptDev = true,
		ChaseFaceThief = true, -- Cantin 08/12 : GuardViewController, à chaque image (orientation affichée du vigile, client seulement)
		ChaseFaceThiefDev = true,
		GuardLostSearch = true, -- Cantin 08/12 : Guard/StoreRun et Guard/Notice, à chaque contrôle et à chaque pas de ronde (GuardService)
		GuardLostSearchDev = true,
		GuardStoreCatch = true, -- Cantin 08/12 : Guard/StoreRun, à chaque pas de ronde et à chaque jauge pleine (GuardService)
		GuardStoreCatchDev = true,
		TreadmillRhythm = true, -- Cantin 08/12 : TrainingService (publication du multiplicateur, crochets de Studio), GainController et TreadmillRhythmController, à chaque gain et à chaque image
		TreadmillRhythmDev = true,
		TreadmillSoundCalm = true, -- L-743 : GainController, à chaque son d'un gain du tapis (client seulement)
		TreadmillSoundCalmDev = true,
		TreadmillGainSoundOff = true, -- L-809 : GainController, à chaque son d'un gain du tapis (client seulement)
		TreadmillGainSoundOffDev = true,
		TreadmillPopsScatter = true, -- Cantin 11/12 : GainController.RhythmPop, à chaque apparition du tapis (client seulement)
		TreadmillPopsScatterDev = true,
		ChaseMusicOnSpotted = true, -- Cantin 11/12 : MusicController, MUS_Steal seulement si un vigile poursuit (client seulement)
		ChaseMusicOnSpottedDev = true,
		ChaseCloseSmooth = true, -- Cantin 08/12 : Shared/ChaseClose (chaque pas, client et serveur), GuardService._SmoothLaw (chaque pas de poursuite)
		ChaseCloseSmoothDev = true,
		GuardReturnSmooth = true, -- Cantin 08/12 : GuardService.walkHome, à chaque pas du retour
		GuardReturnSmoothDev = true,
		ChaseResumeCalm = true, -- Cantin 10/12 : GuardService.startChase et _LawSpeed, à chaque pas de poursuite (Guard/ChaseResume)
		ChaseResumeCalmDev = true,
		ChaseSprintRestore = true, -- Cantin 14/12 : GuardService._LawSpeed, à chaque pas de poursuite (plafond de ChaseResumeCalm réservé à la reprise)
		ChaseSprintRestoreDev = true,
		GuardReturnThroughShutter = true, -- Cantin 10/12 : Guard/ShutterPass.Sync (toutes les 2 s), GuardService._ReturnFade (chaque pas du retour)
		GuardReturnThroughShutterDev = true,
		CatchThrowForward = true, -- Cantin 10/12 : Guard/CatchRagdoll.Forward, à chaque capture en ragdoll
		CatchThrowForwardDev = true,
		GuardSignsV2 = true, -- Cantin 08/12 : GuardService (chaque contrôle de ronde), WitnessController (chaque image)
		GuardSignsV2Dev = true,
		GuardRunUnstick = true, -- Cantin 08/12 : GuardService._Unstick, à chaque pas de ronde
		GuardRunUnstickDev = true,
		GuardStoreExitStop = true, -- Cantin 08/12 : GuardService._ExitStop, à chaque contrôle de ronde
		GuardStoreExitStopDev = true,
		ChaseToSafeLine = true, -- Cantin 10/12 : GuardService._SafeLine, à chaque point visé d'une poursuite dans la zone safe
		ChaseToSafeLineDev = true,
		NoHitWhenCaught = true, -- 29/11 : WindowService, à chaque coup HitWindow (joueur attrapé : aucun dégât)
		NoHitWhenCaughtDev = true,
		OneWindowAtATime = true, -- Cantin 06/12 : WindowService, à chaque coup HitWindow sur la vitrine d'un magasin PNJ
		OneWindowAtATimeDev = true,
		RevealSpotOutside = true, -- MonetizationService (Reveal/Spot), à chaque ouverture d'un colis offert ou de la caisse
		RevealSpotOutsideDev = true,
		WeightAllBoxes = true, -- Cantin 06/12 : Prize/Weigh.On, à chaque objet donné ou sorti d'un colis (serveur seulement)
		WeightAllBoxesDev = true,
		TruckBoxZoneLuck = true, -- 05/12 : StoreHeistService (TruckLuck), à chaque ouverture d'un colis de camion ou de fourgon
		TruckBoxZoneLuckDev = true,
		UnboxItemRoll = true, -- Cantin 06/12 : Reveal/Unbox.Begin, à chaque ouverture (client seulement, décoratif)
		UnboxItemRollDev = true,
		UnboxRollOdds = true, -- Cantin 09/12 : Reveal/Unbox.Begin, à chaque ouverture (client seulement, décoratif)
		UnboxRollOddsDev = true,
		UnboxOddsCountUp = true, -- L-755 (11/12) : Reveal/Unbox.Begin, à chaque ouverture (client seulement, décoratif)
		UnboxOddsCountUpDev = true,
		UnboxSmokeClear = true, -- Cantin 08/12 : Reveal/Unbox.Begin, à chaque ouverture (client seulement, décoratif)
		UnboxSmokeClearDev = true,
		UnboxRevealGrow = true, -- L-706 (10/12) : RevealController, au début de chaque cinématique (client seulement, décoratif)
		UnboxRevealGrowDev = true,
		UnboxOpenSequence = true, -- L-725 (10/12) : Reveal/Unbox.Begin et UnboxPlan.longest, à chaque ouverture (plafonds : le plus long des deux)
		UnboxOpenSequenceDev = true,
		UnboxHideOthers = true, -- Cantin 08/12 : HideOthersController, au début de chaque cinématique de l'ouvreur (client seulement)
		UnboxHideOthersDev = true,
		UnboxHideShelves = true, -- Cantin 10/12 : Reveal/Unbox.Begin, à chaque ouverture (client seulement, décoratif)
		UnboxHideShelvesDev = true,
		UnboxCamera = true, -- L-768 : RevealController, au début de chaque ouverture et toutes les Cinema.HotCheck s pendant (client seulement, décoratif)
		UnboxCameraDev = true,
		RevealOnCrate = true, -- L-789 : RevealController et Reveal/Unbox.Begin au début de chaque ouverture, UnboxPlan.longest (plafonds : le plus long des deux)
		RevealOnCrateDev = true,
		ShopTabHitFix = true, -- Cantin 06/12 : UI/Motion, à chaque relâché d'un bouton rangé par un layout (client seulement)
		ShopTabHitFixDev = true,
		LockpickOnOpen = true, -- L-604 (07/12) : StoreHeistService.Pick (à chaque ouverture), LockpickService et LockpickController (à chaque invite)
		LockpickOnOpenDev = true,
		LockpickSkin = true, -- L-745 / L-749 : Controllers/UI/LockpickSkin.On, à chaque test et à chaque pop (client seulement, décoratif)
		LockpickSkinDev = true,
		SoundPass = true, -- Cantin 08/12 : Controllers/UI/SoundPass.On, à chaque geste (client seulement : musique, sons d'UI)
		SoundPassDev = true,
		NightFreezeFix = true, -- T-506 : NightCycleService, à chaque tombée de la nuit (rayons et vigiles de nuit étalés)
		NightFreezeFixDev = true,
		SilentFailFix = true, -- 08/12 : Shared/SilentFailFix.On, à chaque code, fin d'achat de gamepass et tour de roue (serveur seulement)
		SilentFailFixDev = true,
		ServerLuckKeep = true, -- 09/12 : Shared/ServerLuckKeep.On, à chaque arrêt du serveur et à chaque chargement de profil (serveur seulement)
		ServerLuckKeepDev = true,
		ServerLuckStairs = true, -- L-731 : Shared/ServerLuckStairs.On, à chaque demande d'achat (serveur), clic et mise à jour des cartes (client)
		ServerLuckStairsDev = true,
		ServerLuckHideNext = true, -- Cantin 11/12 : Shared/ServerLuckStairs.HideNext, à chaque mise à jour des cartes (client)
		ServerLuckHideNextDev = true,
		StealSaveVictimFirst = true, -- Cantin 09/12 : PvPService, à chaque dépôt d'un objet volé (serveur seulement)
		StealSaveVictimFirstDev = true,
		PromiseFixes = true, -- 11/12 : Shared/PromiseFixes.On, à chaque reçu Robux, réclamation, rangement d'objet et fin de portage (serveur seulement)
		PromiseFixesDev = true,
		BigItemPrompt = true, -- Cantin 11/12 : Shared/BigItemPrompt.On, à chaque prise (serveur) et à chaque invite (client)
		BigItemPromptDev = true,
		ThiefHitByAnyone = true, -- Cantin 11/12 : Services/PvP/RobRules, à chaque coup, chute et ramassage (serveur seulement)
		ThiefHitByAnyoneDev = true,
		UnboxCinemaV2 = true, -- L-843 : RevealController, au début de chaque ouverture (client seulement, décoratif)
		UnboxCinemaV2Dev = true,
		TutorialNightRescue = true, -- Cantin 14/12 : NightCycleService, à chaque tombée de la nuit, joueur par joueur (serveur seulement)
		TutorialNightRescueDev = true,
		StowSaveNow = true, -- audit 13/12 (L6c) : UnboxService.stowItem, à chaque rangement d'un objet de braquage (serveur seulement)
		StowSaveNowDev = true,
		LockShopServerRange = true, -- audit 15/12 : SkillTree.LockServerRange, à chaque demande de verrou (SkillTreeService, serveur seulement)
		LockShopServerRangeDev = true,
		ServerOffersHidden = true, -- L-984 (22/12) : Monetization.ServerOfferHidden, à chaque carte et clic (client), à chaque demande d'achat (serveur)
		ServerOffersHiddenDev = true,
		RarityDiscoverySpeed = true, -- Cantin 22/12 : IndexService.rarityFindsOn, à chaque rangement et chargement de profil (serveur seul)
		RarityDiscoverySpeedDev = true,
		StoreHazards = true, -- Cantin 18/12 : StoreHazardService à chaque contrôle, StoreHazardController toutes les 0,5 s
		StoreHazardsDev = true,
		ClientRepeatLite = true, -- Cantin 22/12 : DisplayController, ExclusiveShowcaseController, CosmeticController, à chaque pas (client seul)
		ClientRepeatLiteDev = true,
		HeistFixes2212 = true, -- 22/12 : StoreHeistService, UnboxService, Heist/HeistStores, à chaque appel
		HeistFixes2212Dev = true,
		CovetedItems = true, -- L-1007 : CovetedService et Config/Coveted, à chaque vol et à chaque modèle construit
		CovetedItemsDev = true,
		HitThroughOwnGlass = true, -- L-1044 : PvP/OwnGlass.On, à chaque coup de batte arrêté par un mur (serveur seul)
		HitThroughOwnGlassDev = true,
	} ::{ [string]: boolean },
	-- Interrupteurs réglés par le fichier Config/Features seulement : leur clé ConfigService est ignorée (une ligne dans la
	-- console), parce qu'ils doivent changer dans la même publication que la place.
	FileOnly = {
		ExclusiveCrateFive = true, -- L-985 : caisse à 5 objets, avec l'écran v33 et le billboard à 5 cases de Clément
		ExclusiveCrateFiveDev = true,
	} :: { [string]: boolean },
	-- Qui peut se servir de la commande d'admin : la même règle que le panneau admin (AdminService.IsAdmin, réglée
	-- dans Config/Admin : tout le monde en Studio, Admin.UserIds, rang Admin.MinGroupRank du groupe du studio) ; pas
	-- de liste à part ici (décision du 25/11).
	-- Commande de chat : « /feature » (état), « /feature <Nom> on|off » (surcharge de ce serveur), « /feature <Nom> reset ».
	ChatAlias = "/feature",
	-- Textes du jeu (anglais), montrés au seul admin (remote Notify).
	Messages = {
		NotAdmin = "Not allowed.",
		ServerOnly = "Server only.",
		Unknown = "Unknown switch: %s",
		NotHot = "%s changes on the next server only (Creator Hub > Configs).",
		BadValue = "Use: /feature <Name> on|off|reset",
		Set = "%s = %s on this server (admin).",
		Cleared = "%s back to %s (%s).",
		Off = "Live switches are off.",
	},
}

export type LiveFeatures = typeof(LiveFeatures)

return DeepFreeze(LiveFeatures)
