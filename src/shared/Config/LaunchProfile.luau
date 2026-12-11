--!strict
-- GÉNÉRÉ par tools/ironix/profil-lancement.pl : ne jamais le modifier à la main. Pour le changer : Config/Features,
-- tools/ironix/profil-lancement.exceptions.tsv (exclusions de Cantin, outils de test) ou le tableau
-- docs/claude/liste-lancement.md, puis relancer le script.
--
-- Profil de fonctions « V1Candidate » (Cantin, 07/12) : la configuration prévue pour la sortie de la V1, jouable sur le
-- jeu DEV pour une séance de validation sans toucher au DEV habituel. Choix du profil et règles : Config/LaunchMode ;
-- logique : Shared/LaunchProfile (branchée dans Shared/LiveFeatures, avant toute lecture de Config/Features) ; rapport
-- de démarrage : LaunchProfileService (serveur) et LaunchProfileController (client), lignes « [V1Candidate] ».
-- Règle : « DEV moins les exclusions de Cantin (10/12) ». Toute fonction allumée dans le DEV (X ou XDev à true dans
-- Config/Features) est dans On ; elle n'est dans Off que si Cantin l'a exclue explicitement (Excluded), si c'est un outil
-- de test coupé pour une raison technique (Tools), ou si elle est éteinte aussi dans le DEV (sauf décision de Cantin
-- d'allumer hors du DEV : BeyondDev). Les « non » d'avant (tableau, Clément, V0 du chef) n'éteignent plus : WasOff les
-- liste. Shared/LaunchProfile pose X = la valeur du profil et lit TOUTE variante XDev à false : la candidate lit les X.

local DeepFreeze = require(script.Parent.DeepFreeze)

export type Note = { Status: string, Source: string, Note: string }
export type OpenDecision = { Switch: string, V0: string, Source: string, Text: string }
export type Profile = { On: { string }, Off: { string } }
export type Excluded = { Switch: string, Source: string, Note: string }
export type Tool = { Switch: string, Value: string, Dev: boolean, Source: string, Note: string }
export type WasOff = { Switch: string, Was: string }
export type BeyondDev = { Switch: string, Source: string }

local LaunchProfile = {
	GeneratedAt = "2026-12-11",
	Source = {
		Table = "docs/claude/liste-lancement.md",
		TableCommit = "10472808",
		Exceptions = "tools/ironix/profil-lancement.exceptions.tsv",
		Plan = "docs/claude/plan-de-sortie.md",
		BaseCommit = "ad4f99b6", -- commit sur lequel le script a tourné (le module est dans le suivant)
	},
	-- La règle du profil, dite telle quelle au démarrage.
	Rule = "DEV moins les exclusions de Cantin (10/12)",
	-- Empreinte du contenu des profils (FNV-1a 32 bits), recalculée en jeu : un module retouché à la main se voit.
	Fingerprint = "91167b57",
	Profiles = {
		V1Candidate = {
			-- Fonctions allumées (260).
			On = {
				"RobuxShop", -- éteinte dans le DEV, allumée sur décision de Cantin (condition : Cantin 07/12 ; plan 3.2)
				"RobuxShopPreview", -- DEV : RobuxShopPreview = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ShopTabHitFix", -- DEV : ShopTabHitFixDev = true ; avant : tableau : oui, « correctif »
				"Index", -- DEV : Index = true ; avant : tableau : sans choix, déjà allumée en PROD
				"NightCycle", -- DEV : NightCycle = true ; avant : tableau : sans choix, déjà allumée en PROD
				"AntiCheat", -- DEV : AntiCheat = true ; avant : tableau : sans choix, déjà allumée en PROD
				"TruckEvent", -- DEV : TruckEvent = true ; avant : tableau : sans choix, déjà allumée en PROD
				"Settings", -- DEV : Settings = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ChaseV3", -- DEV : ChaseV3Dev = true ; avant : tableau : oui
				"ChaseContactReach", -- DEV : ChaseContactReachDev = true ; avant : tableau : oui
				"ChaseRamp", -- DEV : ChaseRampDev = true ; avant : ouverte : plan 2 et 3.6 question 2 ; tableau : oui, « Clément 07/12 : oui ; à vérifier avec ChaseCloseFactor (oui aussi), les deux rapprochent le vigile sous le panneau »
				"ChaseCloseFactor", -- DEV : ChaseCloseFactorDev = true ; avant : tableau : oui
				"ChaseIntercept", -- DEV : ChaseInterceptDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ChaseStopCatch", -- DEV : ChaseStopCatchDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ChaseCloseIntercept", -- DEV : ChaseCloseInterceptDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ChaseFaceThief", -- DEV : ChaseFaceThiefDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ChaseCloseSmooth", -- DEV : ChaseCloseSmoothDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"GuardReturnSmooth", -- DEV : GuardReturnSmoothDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ChaseResumeCalm", -- DEV : ChaseResumeCalmDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"GuardReturnThroughShutter", -- DEV : GuardReturnThroughShutterDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"CatchThrowForward", -- DEV : CatchThrowForwardDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ChaseCatchHoldFix", -- DEV : ChaseCatchHoldFixDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"GuardSignsV2", -- DEV : GuardSignsV2Dev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"GuardRunUnstick", -- DEV : GuardRunUnstickDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"GuardStoreExitStop", -- DEV : GuardStoreExitStopDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ChaseToSafeLine", -- DEV : ChaseToSafeLineDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"WitnessGhost", -- DEV : WitnessGhostDev = true ; avant : tableau : oui
				"Passersby", -- DEV : PassersbyDev = true ; avant : tableau : oui, « ta demande (L-585) »
				"PassersbyZ2", -- DEV : PassersbyZ2Dev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"PasserbyShoutOnBreak", -- DEV : PasserbyShoutOnBreakDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"FullSpeedStick", -- DEV : FullSpeedStickDev = true ; avant : condition : plan 4.4 ; tableau : oui, « téléphone et manette »
				"PadClientText", -- DEV : PadClientTextDev = true ; avant : tableau : oui, « fluidité (audit fps L-561, L-563) »
				"GuardGaitThrottle", -- DEV : GuardGaitThrottleDev = true ; avant : tableau : oui, « fluidité (audit fps L-561, L-563) »
				"OwnerInventoryState", -- DEV : OwnerInventoryStateDev = true ; avant : tableau : oui, « fluidité (audit fps L-561, L-563) »
				"WindowHPNear", -- DEV : WindowHPNearDev = true ; avant : tableau : oui, « fluidité (audit fps L-561, L-563) »
				"TrainTapSkip", -- DEV : TrainTapSkipDev = true ; avant : tableau : oui, « fluidité (audit fps L-561, L-563) »
				"FortuneTower", -- DEV : FortuneTower = true ; avant : tableau : sans choix, déjà allumée en PROD
				"WeeklyChest", -- DEV : WeeklyChest = true ; avant : tableau : sans choix, déjà allumée en PROD
				"WitnessCrowd", -- DEV : WitnessCrowd = true ; avant : tableau : sans choix, déjà allumée en PROD
				"Quests", -- DEV : Quests = true ; avant : tableau : sans choix, déjà allumée en PROD
				"Wheel", -- DEV : Wheel = true ; avant : tableau : sans choix, déjà allumée en PROD
				"HeistPartnerBonus", -- DEV : HeistPartnerBonus = true ; avant : tableau : sans choix, déjà allumée en PROD
				"UiAttrFx", -- DEV : UiAttrFx = true ; avant : tableau : sans choix, déjà allumée en PROD
				"FramewispFx", -- DEV : FramewispFx = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ShopSpy", -- DEV : ShopSpy = true ; avant : tableau : sans choix, déjà allumée en PROD
				"BotWalk", -- DEV : BotWalkDev = true ; avant : tableau : oui
				"Badges", -- DEV : Badges = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ExperienceNotifications", -- DEV : ExperienceNotifications = true ; avant : tableau : sans choix, déjà allumée en PROD
				"IndexMutations", -- DEV : IndexMutations = true ; avant : tableau : sans choix, déjà allumée en PROD
				"MutationTextureTint", -- DEV : MutationTextureTintDev = true ; avant : tableau : oui, « ta demande (L-512) »
				"ShopFloor2", -- DEV : ShopFloor2 = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ArmoredVan", -- DEV : ArmoredVan = true ; avant : tableau : sans choix, déjà allumée en PROD
				"VanHitSound", -- DEV : VanHitSoundDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ArmoredVanBurst", -- DEV : ArmoredVanBurstDev = true ; avant : tableau : oui, « ta demande (L-457) »
				"ArmoredVanV2", -- DEV : ArmoredVanV2Dev = true ; avant : tableau : oui, « décision de Cantin (27/11) »
				"VanClientMotion", -- DEV : VanClientMotionDev = true ; avant : tableau : oui, « fluidité (audit fps L-561, L-563) »
				"VanBillboardDistance", -- DEV : VanBillboardDistanceDev = true ; avant : tableau : oui
				"NightWallClientMotion", -- DEV : NightWallClientMotionDev = true ; avant : tableau : oui, « fluidité (audit fps L-561, L-563) »
				"ShutterClientMotion", -- DEV : ShutterClientMotionDev = true ; avant : tableau : oui, « fluidité (audit fps L-561, L-563) »
				"WeeklyLeaderboards", -- DEV : WeeklyLeaderboards = true ; avant : tableau : sans choix, déjà allumée en PROD
				"Analytics", -- DEV : Analytics = true ; avant : tableau : sans choix, déjà allumée en PROD
				"LoadingReal", -- DEV : LoadingRealDev = true ; avant : tableau : oui
				"FittingRoomOffInTest", -- DEV : FittingRoomOffInTest = true ; avant : tableau : sans choix, déjà allumée en PROD
				"Gamepad", -- DEV : Gamepad = true ; avant : tableau : sans choix, déjà allumée en PROD
				"NoIntactDoorEject", -- DEV : NoIntactDoorEjectDev = true ; avant : ouverte : plan 3.3 et 3.6 question 4 ; tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard (c'est un correctif : Cantin peut le garder) »
				"ShopInsideBackWall", -- DEV : ShopInsideBackWallDev = true ; avant : ouverte : plan 3.3 et 3.6 question 4 ; tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard (correctif contre le vol à travers le mur : Cantin peut le garder) »
				"ShopBackPieceOffset", -- DEV : ShopBackPieceOffsetDev = true ; avant : tableau : oui
				"SafeZoneSpeed", -- DEV : SafeZoneSpeed = true ; avant : tableau : sans choix, déjà allumée en PROD
				"DenounceRecover", -- DEV : DenounceRecover = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ItemsV3", -- DEV : ItemsV3Dev = true ; avant : tableau : oui, « Cantin 29/11 : le nouveau catalogue à la sortie »
				"ItemsChristmasSpace", -- DEV : ItemsChristmasSpaceDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ItemsPrehistoGreece", -- DEV : ItemsPrehistoGreeceDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"SkillOfflineTime", -- DEV : SkillOfflineTimeDev = true ; avant : tableau : oui
				"BdOutlines", -- DEV : BdOutlinesDev = true ; avant : tableau : oui, « contours noirs validés »
				"BdOutlinesHub", -- DEV : BdOutlinesHubDev = true ; avant : tableau : oui
				"BdOutlinesRarest", -- DEV : BdOutlinesRarestDev = true ; avant : tableau : oui, « ta demande (L-609) »
				"StolenOutlineVictimOnly", -- DEV : StolenOutlineVictimOnlyDev = true ; avant : tableau : oui
				"HeistTension", -- DEV : HeistTensionDev = true ; avant : tableau : oui
				"StealMusic", -- DEV : StealMusicDev = true ; avant : tableau : oui
				"TreadmillGainPops", -- DEV : TreadmillGainPopsDev = true ; avant : tableau : oui
				"TreadmillRhythm", -- DEV : TreadmillRhythmDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"BubbleSounds", -- DEV : BubbleSoundsDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TreadmillSoundCalm", -- DEV : TreadmillSoundCalmDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TreadmillPopsScatter", -- DEV : TreadmillPopsScatterDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ChaseMusicOnSpotted", -- DEV : ChaseMusicOnSpottedDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TrapSlipSound", -- DEV : TrapSlipSoundDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"PadPredict", -- DEV : PadPredictDev = true ; avant : tableau : oui
				"EquipBestOrder", -- DEV : EquipBestOrderDev = true ; ÉTAIT NON (tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard ») : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"InventoryScreen", -- DEV : InventoryScreenDev = true ; avant : tableau : oui
				"SecuredFireworks", -- DEV : SecuredFireworksDev = true ; avant : tableau : oui
				"AuraCarryMode", -- DEV : AuraCarryModeDev = true ; avant : tableau : oui, « ta demande (L-511) »
				"SecuredCardV2", -- DEV : SecuredCardV2Dev = true ; avant : tableau : oui, « ta demande (L-405) »
				"SafeLineFlash", -- DEV : SafeLineFlashDev = true ; avant : tableau : oui
				"CrossServerAnnounce", -- DEV : CrossServerAnnounceDev = true ; avant : tableau : oui
				"ValueAnnounce", -- DEV : ValueAnnounceDev = true ; avant : tableau : oui
				"SkillBoxLuck", -- DEV : SkillBoxLuckDev = true ; avant : tableau : oui
				"ServerLuck", -- DEV : ServerLuckDev = true ; avant : condition : Cantin 07/12 ; plan 3.2 ; tableau : oui, « avec la boutique Robux (oui, Clément 07/12) »
				"ServerLuckKeep", -- DEV : ServerLuckKeepDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ServerLuckStairs", -- DEV : ServerLuckStairsDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"UnboxBoxClimb", -- DEV : UnboxBoxClimbDev = true ; avant : condition : plan 3.2 ; tableau : oui, « caisse exclusive : avec la boutique Robux (oui, Clément 07/12) »
				"UnboxLuckClimb", -- DEV : UnboxLuckClimbDev = true ; avant : tableau : oui
				"UnboxClimbMatchesItem", -- DEV : UnboxClimbMatchesItemDev = true ; avant : tableau : oui
				"UnboxHitLuck", -- DEV : UnboxHitLuckDev = true ; avant : tableau : oui
				"LuckTiers", -- DEV : LuckTiersDev = true ; avant : tableau : oui
				"RarityVeil", -- DEV : RarityVeilDev = true ; avant : tableau : oui
				"UnboxCounterV2", -- DEV : UnboxCounterV2Dev = true ; avant : tableau : oui
				"UnboxV5", -- DEV : UnboxV5Dev = true ; avant : tableau : oui, « Clément 07/12 : oui »
				"UnboxCounterSteps", -- DEV : UnboxCounterStepsDev = true ; avant : tableau : oui, « ta demande (L-599) »
				"UnboxItemRoll", -- DEV : UnboxItemRollDev = true ; avant : tableau : oui, « Clément 07/12 : oui »
				"UnboxRollOdds", -- DEV : UnboxRollOddsDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"UnboxOddsCountUp", -- DEV : UnboxOddsCountUpDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"UnboxSmokeClear", -- DEV : UnboxSmokeClearDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"UnboxRevealGrow", -- DEV : UnboxRevealGrowDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"UnboxOpenSequence", -- DEV : UnboxOpenSequenceDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"UnboxHideOthers", -- DEV : UnboxHideOthersDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"UnboxHideShelves", -- DEV : UnboxHideShelvesDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"BoxFitsItem", -- DEV : BoxFitsItemDev = true ; avant : tableau : oui, « ta demande (L-601) »
				"EconomyBT", -- DEV : EconomyBTDev = true ; avant : tableau : oui, « Cantin 29/11 : la nouvelle économie à la sortie (demandée récemment, on la fait avant la sortie) »
				"LuckModelV2", -- DEV : LuckModelV2Dev = true ; avant : tableau : oui, « va avec la nouvelle économie ; Cantin confirme »
				"Luck3OnHold", -- éteinte dans le DEV, allumée sur décision de Cantin (ouverte : Cantin 07/12 ; plan 3.2 et 3.6 question 6)
				"WeightIncomeV2", -- DEV : WeightIncomeV2Dev = true ; avant : tableau : oui, « va avec la nouvelle économie ; Cantin confirme »
				"WeightTail", -- DEV : WeightTailDev = true ; avant : tableau : oui, « va avec la nouvelle économie ; Cantin confirme »
				"HugeWeightSize", -- DEV : HugeWeightSizeDev = true ; avant : tableau : oui, « va avec la nouvelle économie ; Cantin confirme »
				"WeightAllBoxes", -- DEV : WeightAllBoxesDev = true ; avant : ouverte : plan 3.2 et 3.6 question 3 ; tableau : oui, « va avec la nouvelle économie ; Cantin confirme »
				"LuckAdditive", -- DEV : LuckAdditiveDev = true ; avant : tableau : oui, « va avec la nouvelle économie ; Cantin confirme »
				"ZoneBoxEverywhere", -- DEV : ZoneBoxEverywhereDev = true ; avant : tableau : oui, « les colis Standard, Premium et Luxe n'existent plus (20/11) »
				"DisplayRaritySize", -- DEV : DisplayRaritySizeDev = true ; ÉTAIT NON (tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard ») : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"BiggerTrophies", -- DEV : BiggerTrophiesDev = true ; ÉTAIT NON (tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard ») : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"UnboxSpacingV2", -- DEV : UnboxSpacingV2Dev = true ; avant : tableau : oui
				"RevealSpotOutside", -- DEV : RevealSpotOutsideDev = true ; avant : tableau : oui, « correctif »
				"UnboxToolGrip", -- DEV : UnboxToolGripDev = true ; avant : tableau : oui
				"RaritySizeEverywhere", -- DEV : RaritySizeEverywhereDev = true ; ÉTAIT NON (tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard ») : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"RarestFloat", -- DEV : RarestFloatDev = true ; ÉTAIT NON (tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard ») : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TrainingX4", -- DEV : TrainingX4Dev = true ; ÉTAIT NON (tableau : non, « Clément 07/12 : le ×2 Training n'existe pas, on retire ; remplacé par les paliers TrainingTiers (L-634) ») : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ExtraStandsGate", -- DEV : ExtraStandsGateDev = true ; avant : tableau : oui, « avec la boutique Robux (oui, Clément 07/12) »
				"WeeklyNoPrivate", -- DEV : WeeklyNoPrivateDev = true ; ÉTAIT NON (ouverte : plan 3.2 et 3.6 question 10 ; tableau : oui, « classements justes ») : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"PanelFocus", -- DEV : PanelFocusDev = true ; avant : tableau : oui, « règle du 26/11 : une fenêtre ouverte cache le reste »
				"BatFreePvP", -- DEV : BatFreePvPDev = true ; avant : tableau : oui, « décision de Cantin (26/11) »
				"BatReachV2", -- DEV : BatReachV2Dev = true ; avant : tableau : oui
				"HudTouchRails", -- DEV : HudTouchRailsDev = true ; avant : tableau : oui, « retours téléphone (L-614) »
				"LeaderboardHideDevs", -- DEV : LeaderboardHideDevs = true ; avant : tableau : sans choix, déjà allumée en PROD
				"EventBannerResync", -- DEV : EventBannerResyncDev = true ; avant : tableau : oui, « correctif »
				"TreadmillSignShown", -- DEV : TreadmillSignShownDev = true ; avant : tableau : oui
				"OwnerSolidWalls", -- DEV : OwnerSolidWallsDev = true ; avant : tableau : oui, « ta demande (L-334) »
				"RewardsClaimedGrey", -- DEV : RewardsClaimedGreyDev = true ; avant : tableau : oui
				"SkillTreePhoneZoom", -- DEV : SkillTreePhoneZoomDev = true ; avant : tableau : oui, « téléphone »
				"SkillTreeBonusText", -- DEV : SkillTreeBonusTextDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"SkillTreeV2", -- DEV : SkillTreeV2Dev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"SkillTreeReadable", -- DEV : SkillTreeReadableDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"DoorBreaker", -- DEV : DoorBreakerDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"GuardScale", -- DEV : GuardScaleDev = true ; avant : tableau : oui, « ta demande (L-437) »
				"GuardDayPatrol", -- DEV : GuardDayPatrolDev = true ; avant : tableau : oui, « ta demande (L-438) »
				"GuardCatchRagdoll", -- DEV : GuardCatchRagdollDev = true ; avant : tableau : oui
				"GuardCatchRagdollOnly", -- DEV : GuardCatchRagdollOnlyDev = true ; avant : tableau : oui, « ta demande (L-501) »
				"CatchThrowV2", -- DEV : CatchThrowV2Dev = true ; avant : tableau : oui, « Clément 07/12 : oui »
				"RagdollCap", -- DEV : RagdollCapDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"StrikeFeel", -- DEV : StrikeFeelDev = true ; avant : tableau : oui
				"HitVariants", -- DEV : HitVariantsDev = true ; avant : tableau : oui
				"ToolIdle", -- DEV : ToolIdleDev = true ; avant : tableau : oui, « ta demande (L-562) »
				"ToolIdleOwnPoses", -- DEV : ToolIdleOwnPosesDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"MovingKickSwap", -- DEV : MovingKickSwapDev = true ; avant : tableau : oui
				"WeaponsV2", -- DEV : WeaponsV2Dev = true ; avant : tableau : oui, « 21 armes, ta demande (L-578) »
				"NoHitWhenCaught", -- DEV : NoHitWhenCaughtDev = true ; avant : tableau : oui, « règle de Cantin »
				"OneWindowAtATime", -- DEV : OneWindowAtATimeDev = true ; avant : tableau : oui, « règle de Cantin (06/12) »
				"OpenNowOnLocked", -- DEV : OpenNowOnLockedDev = true ; avant : tableau : oui, « avec la boutique Robux (oui, Clément 07/12) »
				"DawnBoxAnnounce", -- DEV : DawnBoxAnnounceDev = true ; avant : tableau : oui
				"ShopInfoSafeZone", -- DEV : ShopInfoSafeZoneDev = true ; avant : tableau : oui
				"ServerWinSound", -- DEV : ServerWinSoundDev = true ; avant : tableau : oui
				"HeldIncomeAll", -- DEV : HeldIncomeAllDev = true ; avant : tableau : oui
				"CarryWeightLabel", -- DEV : CarryWeightLabelDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"HeldItemLevel", -- DEV : HeldItemLevelDev = true ; avant : condition : plan 4.4 ; tableau : oui
				"HeldItemHandGrip", -- DEV : HeldItemHandGripDev = true ; avant : tableau : oui
				"GainFlyToCounter", -- DEV : GainFlyToCounterDev = true ; avant : tableau : oui
				"DisplayPlaceMoment", -- DEV : DisplayPlaceMomentDev = true ; avant : tableau : oui
				"BoxZoneTag", -- DEV : BoxZoneTagDev = true ; avant : tableau : oui
				"AdminProdSafety", -- DEV : AdminProdSafetyDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"AdminWorldEventsOnline", -- DEV : AdminWorldEventsOnlineDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TreadmillCasino", -- DEV : TreadmillCasinoDev = true ; avant : tableau : oui, « validé (L-539) »
				"ZoneLuckScale", -- DEV : ZoneLuckScaleDev = true ; avant : tableau : oui, « va avec la nouvelle économie ; Cantin confirme »
				"AntiTheftTag", -- DEV : AntiTheftTagDev = true ; avant : tableau : oui
				"OwnSignsOnly", -- DEV : OwnSignsOnlyDev = true ; avant : tableau : oui
				"SignAtUpgrade", -- DEV : SignAtUpgradeDev = true ; avant : tableau : oui
				"ExclusiveShowcase", -- DEV : ExclusiveShowcaseDev = true ; avant : condition : plan 3.2 ; tableau : oui, « avec la boutique Robux (oui, Clément 07/12) »
				"RewardsRealGain", -- DEV : RewardsRealGainDev = true ; avant : tableau : oui
				"GrabRefusedStop", -- DEV : GrabRefusedStopDev = true ; avant : tableau : oui, « correctif »
				"WheelStoreReveal", -- DEV : WheelStoreRevealDev = true ; avant : tableau : oui
				"GiftStoreReveal", -- DEV : GiftStoreRevealDev = true ; avant : tableau : oui
				"RevealCardV2", -- DEV : RevealCardV2Dev = true ; avant : tableau : oui
				"TrainingTiers", -- DEV : TrainingTiersDev = true ; avant : tableau : oui, « ta demande (L-547) ; Clément 07/12 : pas de palier ×2 Training, les paliers vont de ×4 à ×64 (L-634) »
				"RobuxPriceStrict", -- DEV : RobuxPriceStrictDev = true ; avant : tableau : oui, « avec la boutique Robux (oui, Clément 07/12) »
				"ChanceDetailsView", -- DEV : ChanceDetailsViewDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"RewardsV2", -- DEV : RewardsV2Dev = true ; avant : tableau : oui
				"GuardThroughShutter", -- DEV : GuardThroughShutterDev = true ; avant : tableau : oui, « correctif »
				"SingleChaser", -- DEV : SingleChaserDev = true ; avant : tableau : oui, « Clément 07/12 : oui (réponse A à L-615) ; avec la réponse C à L-618 : personne n'entre après les 10 s (L-635) »
				"PvPChaseFeel", -- DEV : PvPChaseFeelDev = true ; avant : tableau : oui
				"GiftPreview", -- DEV : GiftPreviewDev = true ; avant : tableau : oui
				"RetryAfterCatch", -- DEV : RetryAfterCatchDev = true ; avant : tableau : oui, « mesure pour le tableau de bord »
				"HeistSecuredEvent", -- DEV : HeistSecuredEventDev = true ; avant : tableau : oui, « mesure pour le tableau de bord »
				"HeistZoneReference", -- DEV : HeistZoneReferenceDev = true ; avant : tableau : oui, « . À allumer avec EconomyBT, RebirthBT, HeistZoneReference et RebirthKeepAll (note 2026-12-08_renaissance-chemin.md) »
				"DailyJ2J7", -- DEV : DailyJ2J7Dev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"Playtime7", -- DEV : Playtime7Dev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TreadmillLock", -- DEV : TreadmillLockDev = true ; avant : tableau : oui, « ta demande (L-608) »
				"GuardAlert", -- DEV : GuardAlertDev = true ; avant : tableau : oui, « ta demande (L-602) »
				"StoreStealth", -- DEV : StoreStealthDev = true ; avant : tableau : oui, « décision durable de Cantin (L-616) ; Clément 07/12 : sans le point (3), personne n'entre après les 10 s (réponse C à L-618, L-635, Cantin confirme) »
				"StoreNoLateEntry", -- DEV : StoreNoLateEntryDev = true ; avant : tableau : oui, « V0 chef : oui. À allumer avec `SingleChaser` et `StoreStealth` (sans lui, un joueur faible entre derrière un joueur fort et repart sans poursuite). Réponse C de Clément à L-618, accord de Cantin le 07/12. »
				"StealthLightOnCarry", -- DEV : StealthLightOnCarryDev = true ; avant : tableau : oui
				"StealthZoneDim", -- DEV : StealthZoneDimDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ClientCosmetics", -- DEV : ClientCosmeticsDev = true ; avant : tableau : oui, « fluidité (L-566) »
				"AurasRemoved", -- DEV : AurasRemovedDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"GuardFlashlight", -- DEV : GuardFlashlightDev = true ; avant : ouverte : plan 3.2 et 3.6 question 12 ; tableau : oui, « il faut d'abord ton modèle de lampe (L-623) »
				"GuardLightCone", -- DEV : GuardLightConeDev = true ; avant : ouverte : plan 3.2 et 3.6 question 12 ; tableau : oui, « il faut d'abord ton design du cône (L-624, L-628) »
				"ClientMarkerSounds", -- DEV : ClientMarkerSoundsDev = true ; avant : tableau : oui, « fluidité (L-566) »
				"GuardPatrolSmooth", -- DEV : GuardPatrolSmoothDev = true ; avant : tableau : oui
				"GuardNavV2", -- DEV : GuardNavV2Dev = true ; avant : tableau : oui
				"SettingsFix", -- DEV : SettingsFixDev = true ; avant : tableau : oui, « correctif »
				"ChaseOnTake", -- DEV : ChaseOnTakeDev = true ; avant : ouverte : plan 3.2 et 3.6 question 11 ; tableau : oui
				"ChaseOnStoreExit", -- DEV : ChaseOnStoreExitDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"HeistNoTimer", -- DEV : HeistNoTimerDev = true ; avant : tableau : oui
				"ShelfSight", -- DEV : ShelfSightDev = true ; avant : tableau : oui, « correctif »
				"GuardInspect", -- DEV : GuardInspectDev = true ; avant : tableau : oui, « va avec le braquage sous surveillance »
				"GuardConeMatch", -- DEV : GuardConeMatchDev = true ; avant : tableau : oui, « correctif »
				"GuardConeEdgeFix", -- DEV : GuardConeEdgeFixDev = true ; avant : ouverte : Cantin 07/12 ; plan 3.5 ; test T-608 ; absente du tableau
				"GuardNoticeTrot", -- DEV : GuardNoticeTrotDev = true ; avant : tableau : oui
				"GuardNoticeTrot2x", -- DEV : GuardNoticeTrot2xDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"GuardLostSearch", -- DEV : GuardLostSearchDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"GuardStoreCatch", -- DEV : GuardStoreCatchDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"GuardStateReadable", -- DEV : GuardStateReadableDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"GuardConeInstantRed", -- DEV : GuardConeInstantRedDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ShutterFallbackLook", -- DEV : ShutterFallbackLookDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"WindowHPScale", -- DEV : WindowHPScaleDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"PlotHPBarBig", -- DEV : PlotHPBarBigDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialV2", -- DEV : TutorialV2Dev = true ; avant : tableau : oui, « ta demande (L-603) »
				"TutorialArrowModel", -- DEV : TutorialArrowModelDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialV3", -- DEV : TutorialV3Dev = true ; avant : tableau : oui, « décision de Cantin (05/12) »
				"LockpickSkin", -- DEV : LockpickSkinDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TruckBoxZoneLuck", -- DEV : TruckBoxZoneLuckDev = true ; avant : tableau : oui
				"SoundPass", -- DEV : SoundPassDev = true ; ÉTAIT NON (tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"RemoteGuards", -- DEV : RemoteGuardsDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"NightFreezeFix", -- DEV : NightFreezeFixDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"BigMoneySafe", -- DEV : BigMoneySafeDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ShutdownCashSafe", -- DEV : ShutdownCashSafeDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"SilentFailFix", -- DEV : SilentFailFixDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"Trails21", -- DEV : Trails21Dev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"StoreSpeedCap", -- DEV : StoreSpeedCapDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"StoreSpeedEase", -- DEV : StoreSpeedEaseDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"WitnessPasserby", -- DEV : WitnessPasserbyDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"WitnessFallback", -- DEV : WitnessFallbackDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"StealSaveVictimFirst", -- DEV : StealSaveVictimFirstDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"NightTeleportHome", -- éteinte dans le DEV, allumée sur décision de Cantin (ajout : Cantin 11/12 : « quand la nuit est là, tu vas faire téléporter tout le monde à leur magasin […] cette option-là, elle est valable juste parce qu'on attend de refaire bien les vigiles de nuit »)
				"WheelUpright", -- DEV : WheelUprightDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"WheelRealSpin", -- DEV : WheelRealSpinDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"CosmeticRobuxBuy", -- DEV : CosmeticRobuxBuyDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"AutoCollectPopHud", -- DEV : AutoCollectPopHudDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"AutoCollectEvery", -- DEV : AutoCollectEveryDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"NextZoneCountdown", -- DEV : NextZoneCountdownDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"PlaceOnUpperFloor", -- DEV : PlaceOnUpperFloorDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"PlaceRayIgnoreShell", -- DEV : PlaceRayIgnoreShellDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"CorridorSpeedScale", -- DEV : CorridorSpeedScaleDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"HeistUiSafeHide", -- DEV : HeistUiSafeHideDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"PlayerTitles", -- DEV : PlayerTitlesDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
			},
			-- Fonctions éteintes (35).
			Off = {
				"RobuxCrate", -- EXCLUE par Cantin : Cantin 11/12 : « Vérifie si les items dans la caisse sont présents […] si les gens reçoivent bien les items et si les icônes sont bien là. Si tout est clair et net avec cette caisse-là, si tout est OK, tu peux laisser la caisse » (allumée dans le DEV)
				"Rebirth", -- EXCLUE par Cantin : Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod » (allumée dans le DEV)
				"Traps", -- EXCLUE par Cantin : Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard) (allumée dans le DEV)
				"NewTraps", -- EXCLUE par Cantin : Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard) (allumée dans le DEV)
				"PlayerCollision", -- éteinte aussi dans le DEV ; avant : tableau : non, « les joueurs se traversent, contre le « fling » »
				"BotShop", -- EXCLUE par Cantin : Cantin 10/12 : « le bot, dans le bot shop, tu vas le dégager en V1 candidate ainsi qu'en prod » (allumée dans le DEV)
				"ArmoredVanBanner", -- éteinte aussi dans le DEV ; avant : tableau : non, « ta demande : plus de fourgon dans la bannière (L-598) »
				"NightRefillSpread", -- éteinte aussi dans le DEV ; avant : tableau : non, « coupé même en DEV »
				"Bodyguards", -- éteinte aussi dans le DEV ; avant : tableau : non, « Clément 07/12 : défense plus tard »
				"DoorGuard", -- éteinte aussi dans le DEV ; avant : tableau : non, « retiré (L-488) »
				"CameraRadar", -- EXCLUE par Cantin : Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard) (allumée dans le DEV)
				"Cameras", -- EXCLUE par Cantin : Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard) (allumée dans le DEV)
				"FittingRoom", -- EXCLUE par Cantin : Cantin 10/12 : « il faut enlever en V1 candidate et en prod, du coup, le fitting room qui est présent dans les magasins » (allumée dans le DEV)
				"ShopGlassThrow", -- EXCLUE par Cantin : Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard) (allumée dans le DEV)
				"UnboxSilhouettesPrevZone", -- éteinte aussi dans le DEV ; avant : tableau : non, « remplacé par UnboxItemRoll »
				"UnboxAisleCamera", -- éteinte aussi dans le DEV ; avant : absente du tableau : X du fichier = false, variante Dev éteinte
				"RebirthBT", -- EXCLUE par Cantin : Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod » (allumée dans le DEV)
				"V1CandidatePurchases", -- outil de test, coupé pour une raison technique (allumé dans le DEV) : chef code et Cantin 07/12 ; Config/ProductIds
				"AdminForceUnbox", -- EXCLUE par Cantin : Cantin 10/12 : « le V1 candidate doit représenter tout ce qui se passe pour la prod » (allumée dans le DEV)
				"RebirthKeepAll", -- EXCLUE par Cantin : Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod » (allumée dans le DEV)
				"RebirthCashWarning", -- EXCLUE par Cantin : Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod » (allumée dans le DEV)
				"TrainingTierPicker", -- EXCLUE par Cantin : Cantin 11/12 : « En V1 candidate, tu vas retirer dans le Robux Shop tous les all tiers […] c'est vraiment pas beau. On les mettra plus tard » (allumée dans le DEV)
				"SeenEdgeSignal", -- éteinte aussi dans le DEV ; avant : tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)
				"ShopDefenseMark", -- EXCLUE par Cantin : Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard) (allumée dans le DEV)
				"ShopLockGate", -- EXCLUE par Cantin : Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard) (allumée dans le DEV)
				"ShopLockButton", -- EXCLUE par Cantin : Cantin 11/12 : « il faut désactiver en prod et en V1 candidate le lock » (allumée dans le DEV)
				"ShopLock", -- EXCLUE par Cantin : Cantin 11/12 : « il faut désactiver en prod et en V1 candidate le lock » (allumée dans le DEV)
				"GlassHealthBar", -- EXCLUE par Cantin : Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard) (allumée dans le DEV)
				"TutorialSkipInStudio", -- EXCLUE par Cantin : Cantin 10/12 : « non, tu le remets en V1 candidate parce que le V1 candidate doit représenter tout ce qui se passe pour la prod » (allumée dans le DEV)
				"Lockpick", -- EXCLUE par Cantin : Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod » (allumée dans le DEV)
				"LockpickOnOpen", -- EXCLUE par Cantin : Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod » (allumée dans le DEV)
				"StoreReqSigns", -- éteinte aussi dans le DEV ; avant : tableau : non, « Cantin : enlever ces panneaux (05/12) »
				"NightRoutes", -- EXCLUE par Cantin : Cantin 11/12 : « En V1 candidate, retire les vigiles de nuit » (allumée dans le DEV)
				"NightGuards", -- EXCLUE par Cantin : Cantin 11/12 : « En V1 candidate, retire les vigiles de nuit » (allumée dans le DEV)
				"Potions", -- EXCLUE par Cantin : Cantin 10/12 : « lance tout » (potions retirées de la V1 et de la PROD, réponse de Clément L-738 : « Potion retiré du v1 ») (allumée dans le DEV)
			},
		},
	} :: { [string]: Profile },
	-- Exclusions explicites de Cantin (statut « exclu ») : seules à éteindre une fonction allumée dans le DEV.
	Excluded = {
		{ Switch = "RobuxCrate", Source = "Cantin 11/12 : « Vérifie si les items dans la caisse sont présents […] si les gens reçoivent bien les items et si les icônes sont bien là. Si tout est clair et net avec cette caisse-là, si tout est OK, tu peux laisser la caisse »", Note = "caisse exclusive : objets et icônes présents, mais jamais achetée (aucun produit créé, T-255 pas passé) : hors de la V1" },
		{ Switch = "Rebirth", Source = "Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod »", Note = "renaissance : pour une prochaine mise à jour" },
		{ Switch = "Traps", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		{ Switch = "NewTraps", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		{ Switch = "BotShop", Source = "Cantin 10/12 : « le bot, dans le bot shop, tu vas le dégager en V1 candidate ainsi qu'en prod »", Note = "boutique du bot et étapes du bot du tuto : gardées dans le DEV" },
		{ Switch = "CameraRadar", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		{ Switch = "Cameras", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		{ Switch = "FittingRoom", Source = "Cantin 10/12 : « il faut enlever en V1 candidate et en prod, du coup, le fitting room qui est présent dans les magasins »", Note = "cabine d'essayage : retirée des boutiques et de l'arbre en PROD et dans la candidate, gardée dans le DEV" },
		{ Switch = "ShopGlassThrow", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		{ Switch = "RebirthBT", Source = "Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod »", Note = "renaissance : pour une prochaine mise à jour" },
		{ Switch = "AdminForceUnbox", Source = "Cantin 10/12 : « le V1 candidate doit représenter tout ce qui se passe pour la prod »", Note = "commande d'admin du DEV (ForceNextUnbox, a527, pour une vidéo) : absente de la PROD, donc éteinte dans la candidate" },
		{ Switch = "RebirthKeepAll", Source = "Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod »", Note = "renaissance : pour une prochaine mise à jour" },
		{ Switch = "RebirthCashWarning", Source = "Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod »", Note = "renaissance : pour une prochaine mise à jour" },
		{ Switch = "TrainingTierPicker", Source = "Cantin 11/12 : « En V1 candidate, tu vas retirer dans le Robux Shop tous les all tiers […] c'est vraiment pas beau. On les mettra plus tard »", Note = "vue « View all tiers » de la boutique Robux : plus tard" },
		{ Switch = "ShopDefenseMark", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		{ Switch = "ShopLockGate", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		{ Switch = "ShopLockButton", Source = "Cantin 11/12 : « il faut désactiver en prod et en V1 candidate le lock »", Note = "bouton rouge et étiquette « LOCK » du verrou de la boutique : retirés avec le verrou" },
		{ Switch = "ShopLock", Source = "Cantin 11/12 : « il faut désactiver en prod et en V1 candidate le lock »", Note = "verrou de la boutique du joueur (invite E, tuile Lock, remote LockShop) : retiré de la V1 et de la PROD" },
		{ Switch = "GlassHealthBar", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		{ Switch = "TutorialSkipInStudio", Source = "Cantin 10/12 : « non, tu le remets en V1 candidate parce que le V1 candidate doit représenter tout ce qui se passe pour la prod »", Note = "aide de Studio du DEV (06/12) : dans une séance candidate, un profil neuf a le tuto comme en PROD" },
		{ Switch = "Lockpick", Source = "Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod »", Note = "test d\\x27habileté (crochetage) : pour une prochaine mise à jour" },
		{ Switch = "LockpickOnOpen", Source = "Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod »", Note = "test d\\x27habileté (crochetage) : pour une prochaine mise à jour" },
		{ Switch = "NightRoutes", Source = "Cantin 11/12 : « En V1 candidate, retire les vigiles de nuit »", Note = "rondes des vigiles de nuit : sans effet tant que NightGuards est coupé" },
		{ Switch = "NightGuards", Source = "Cantin 11/12 : « En V1 candidate, retire les vigiles de nuit »", Note = "vigiles de nuit retirés en attendant de les refaire" },
		{ Switch = "Potions", Source = "Cantin 10/12 : « lance tout » (potions retirées de la V1 et de la PROD, réponse de Clément L-738 : « Potion retiré du v1 »)", Note = "potions, inventaire des potions, tuiles PotionLuck et PotionTime : gardés dans le DEV" },
	} :: { Excluded },
	-- Outils de test (statut « outil ») : Value = la valeur du profil ; Dev = allumé dans le DEV. À exclure par Cantin s'il le veut.
	Tools = {
		{ Switch = "V1CandidatePurchases", Value = "non", Dev = true, Source = "chef code et Cantin 07/12 ; Config/ProductIds", Note = "RAISON TECHNIQUE : soupape de séance, pas une fonction du jeu (true partout dans le fichier = comme avant) ; dans le profil elle coupe les vrais achats ; achats Robux pendant une séance candidate : dans Studio, PERMIS (achats de test : aucun Robux pris, ProcessReceipt appelé ; Cantin 07/12 : « on peut tester les achats sans vraiment acheter ») ; dans le DEV publié, V0 coupés (comme sur le jeu TEST : la boutique s'ouvre avec les offres du jour J, chaque carte dit « Not available in test », aucune fenêtre d'achat, aucun reçu accordé), à permettre seulement sur décision explicite de Cantin (clé Feature_V1CandidatePurchases = true du jeu DEV) ; un client du DEV publié qui n'a pas encore reçu l'état du serveur n'ouvre aucun achat" },
	} :: { Tool },
	-- Fonctions que l'ancienne règle éteignait (« non » du tableau, V0 du chef, absente du tableau) et que la règle du 10/12
	-- allume, parce qu'elles sont allumées dans le DEV : à exclure par Cantin s'il ne les veut pas.
	WasOff = {
		{ Switch = "ChaseIntercept", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "ChaseStopCatch", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "ChaseCloseIntercept", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "ChaseFaceThief", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "ChaseCloseSmooth", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "GuardReturnSmooth", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "ChaseResumeCalm", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "GuardReturnThroughShutter", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "CatchThrowForward", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "ChaseCatchHoldFix", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "GuardSignsV2", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "GuardRunUnstick", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "GuardStoreExitStop", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "ChaseToSafeLine", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "PassersbyZ2", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "PasserbyShoutOnBreak", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "VanHitSound", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "ItemsChristmasSpace", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "ItemsPrehistoGreece", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TreadmillRhythm", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "BubbleSounds", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TreadmillSoundCalm", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TreadmillPopsScatter", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "ChaseMusicOnSpotted", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TrapSlipSound", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "EquipBestOrder", Was = "tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard »" },
		{ Switch = "ServerLuckKeep", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "ServerLuckStairs", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "UnboxRollOdds", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "UnboxOddsCountUp", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "UnboxSmokeClear", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "UnboxRevealGrow", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "UnboxOpenSequence", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "UnboxHideOthers", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "UnboxHideShelves", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "DisplayRaritySize", Was = "tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard »" },
		{ Switch = "BiggerTrophies", Was = "tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard »" },
		{ Switch = "RaritySizeEverywhere", Was = "tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard »" },
		{ Switch = "RarestFloat", Was = "tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard »" },
		{ Switch = "TrainingX4", Was = "tableau : non, « Clément 07/12 : le ×2 Training n'existe pas, on retire ; remplacé par les paliers TrainingTiers (L-634) »" },
		{ Switch = "WeeklyNoPrivate", Was = "ouverte : plan 3.2 et 3.6 question 10 ; tableau : oui, « classements justes »" },
		{ Switch = "SkillTreeBonusText", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "SkillTreeV2", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "SkillTreeReadable", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "DoorBreaker", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "RagdollCap", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "ToolIdleOwnPoses", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "CarryWeightLabel", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "AdminProdSafety", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "AdminWorldEventsOnline", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "ChanceDetailsView", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "DailyJ2J7", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "Playtime7", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "StealthZoneDim", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "AurasRemoved", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "ChaseOnStoreExit", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "GuardNoticeTrot2x", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "GuardLostSearch", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "GuardStoreCatch", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "GuardStateReadable", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "GuardConeInstantRed", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "ShutterFallbackLook", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "WindowHPScale", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "PlotHPBarBig", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialArrowModel", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "LockpickSkin", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "SoundPass", Was = "tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)" },
		{ Switch = "RemoteGuards", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "NightFreezeFix", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "BigMoneySafe", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "ShutdownCashSafe", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "SilentFailFix", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "Trails21", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "StoreSpeedCap", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "StoreSpeedEase", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "WitnessPasserby", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "WitnessFallback", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "StealSaveVictimFirst", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "WheelUpright", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "WheelRealSpin", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "CosmeticRobuxBuy", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "AutoCollectPopHud", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "AutoCollectEvery", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "NextZoneCountdown", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "PlaceOnUpperFloor", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "PlaceRayIgnoreShell", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "CorridorSpeedScale", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "HeistUiSafeHide", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "PlayerTitles", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
	} :: { WasOff },
	-- Fonctions éteintes dans le DEV mais allumées dans le profil sur décision de Cantin (ligne « oui » des exceptions).
	BeyondDev = {
		{ Switch = "RobuxShop", Source = "Cantin 07/12 ; plan 3.2" },
		{ Switch = "Luck3OnHold", Source = "Cantin 07/12 ; plan 3.2 et 3.6 question 6" },
		{ Switch = "NightTeleportHome", Source = "Cantin 11/12 : « quand la nuit est là, tu vas faire téléporter tout le monde à leur magasin […] cette option-là, elle est valable juste parce qu'on attend de refaire bien les vigiles de nuit »" },
	} :: { BeyondDev },
	-- Valeurs qui ne viennent pas de la seule règle : ajout, exception, condition, décision ouverte, exclusion, outil.
	Notes = {
		Traps = { Status = "exclu", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		NewTraps = { Status = "exclu", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		CameraRadar = { Status = "exclu", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		Cameras = { Status = "exclu", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		ShopGlassThrow = { Status = "exclu", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		ShopDefenseMark = { Status = "exclu", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		ShopLockGate = { Status = "exclu", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		GlassHealthBar = { Status = "exclu", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		FittingRoom = { Status = "exclu", Source = "Cantin 10/12 : « il faut enlever en V1 candidate et en prod, du coup, le fitting room qui est présent dans les magasins »", Note = "cabine d'essayage : retirée des boutiques et de l'arbre en PROD et dans la candidate, gardée dans le DEV" },
		Rebirth = { Status = "exclu", Source = "Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod »", Note = "renaissance : pour une prochaine mise à jour" },
		RebirthBT = { Status = "exclu", Source = "Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod »", Note = "renaissance : pour une prochaine mise à jour" },
		RebirthKeepAll = { Status = "exclu", Source = "Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod »", Note = "renaissance : pour une prochaine mise à jour" },
		RebirthCashWarning = { Status = "exclu", Source = "Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod »", Note = "renaissance : pour une prochaine mise à jour" },
		Lockpick = { Status = "exclu", Source = "Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod »", Note = "test d\\x27habileté (crochetage) : pour une prochaine mise à jour" },
		LockpickOnOpen = { Status = "exclu", Source = "Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod »", Note = "test d\\x27habileté (crochetage) : pour une prochaine mise à jour" },
		BotShop = { Status = "exclu", Source = "Cantin 10/12 : « le bot, dans le bot shop, tu vas le dégager en V1 candidate ainsi qu'en prod »", Note = "boutique du bot et étapes du bot du tuto : gardées dans le DEV" },
		Potions = { Status = "exclu", Source = "Cantin 10/12 : « lance tout » (potions retirées de la V1 et de la PROD, réponse de Clément L-738 : « Potion retiré du v1 »)", Note = "potions, inventaire des potions, tuiles PotionLuck et PotionTime : gardés dans le DEV" },
		TrainingTierPicker = { Status = "exclu", Source = "Cantin 11/12 : « En V1 candidate, tu vas retirer dans le Robux Shop tous les all tiers […] c'est vraiment pas beau. On les mettra plus tard »", Note = "vue « View all tiers » de la boutique Robux : plus tard" },
		NightGuards = { Status = "exclu", Source = "Cantin 11/12 : « En V1 candidate, retire les vigiles de nuit »", Note = "vigiles de nuit retirés en attendant de les refaire" },
		NightRoutes = { Status = "exclu", Source = "Cantin 11/12 : « En V1 candidate, retire les vigiles de nuit »", Note = "rondes des vigiles de nuit : sans effet tant que NightGuards est coupé" },
		RobuxCrate = { Status = "exclu", Source = "Cantin 11/12 : « Vérifie si les items dans la caisse sont présents […] si les gens reçoivent bien les items et si les icônes sont bien là. Si tout est clair et net avec cette caisse-là, si tout est OK, tu peux laisser la caisse »", Note = "caisse exclusive : objets et icônes présents, mais jamais achetée (aucun produit créé, T-255 pas passé) : hors de la V1" },
		ShopLock = { Status = "exclu", Source = "Cantin 11/12 : « il faut désactiver en prod et en V1 candidate le lock »", Note = "verrou de la boutique du joueur (invite E, tuile Lock, remote LockShop) : retiré de la V1 et de la PROD" },
		ShopLockButton = { Status = "exclu", Source = "Cantin 11/12 : « il faut désactiver en prod et en V1 candidate le lock »", Note = "bouton rouge et étiquette « LOCK » du verrou de la boutique : retirés avec le verrou" },
		AdminForceUnbox = { Status = "exclu", Source = "Cantin 10/12 : « le V1 candidate doit représenter tout ce qui se passe pour la prod »", Note = "commande d'admin du DEV (ForceNextUnbox, a527, pour une vidéo) : absente de la PROD, donc éteinte dans la candidate" },
		TutorialSkipInStudio = { Status = "exclu", Source = "Cantin 10/12 : « non, tu le remets en V1 candidate parce que le V1 candidate doit représenter tout ce qui se passe pour la prod »", Note = "aide de Studio du DEV (06/12) : dans une séance candidate, un profil neuf a le tuto comme en PROD" },
		GuardConeEdgeFix = { Status = "ouverte", Source = "Cantin 07/12 ; plan 3.5 ; test T-608", Note = "bout du cône et seuil du magasin ; dans la candidate, verdict de Cantin attendu en Play" },
		NoIntactDoorEject = { Status = "ouverte", Source = "plan 3.3 et 3.6 question 4", Note = "tableau : non (Clément, « Cantin peut le garder ») ; correctif : plus de sortie forcée d'une boutique à la porte intacte ; V0 oui" },
		ShopInsideBackWall = { Status = "ouverte", Source = "plan 3.3 et 3.6 question 4", Note = "tableau : non (Clément, « Cantin peut le garder ») ; correctif : plus de vol à travers le mur du fond ; V0 oui" },
		WeeklyNoPrivate = { Status = "ouverte", Source = "plan 3.2 et 3.6 question 10", Note = "tableau : oui ; son test T-361 se joue en PROD, serveurs privés ouverts : impossible avant la sortie ; V0 éteinte, serveurs privés fermés" },
		RobuxShop = { Status = "condition", Source = "Cantin 07/12 ; plan 3.2", Note = "interface ouverte avec les offres du jour J ; dans Studio les achats sont des achats de test (permis, aucun Robux pris) ; dans le DEV publié aucun achat n'aboutit tant que V1CandidatePurchases reste coupé" },
		V1CandidatePurchases = { Status = "outil", Source = "chef code et Cantin 07/12 ; Config/ProductIds", Note = "RAISON TECHNIQUE : soupape de séance, pas une fonction du jeu (true partout dans le fichier = comme avant) ; dans le profil elle coupe les vrais achats ; achats Robux pendant une séance candidate : dans Studio, PERMIS (achats de test : aucun Robux pris, ProcessReceipt appelé ; Cantin 07/12 : « on peut tester les achats sans vraiment acheter ») ; dans le DEV publié, V0 coupés (comme sur le jeu TEST : la boutique s'ouvre avec les offres du jour J, chaque carte dit « Not available in test », aucune fenêtre d'achat, aucun reçu accordé), à permettre seulement sur décision explicite de Cantin (clé Feature_V1CandidatePurchases = true du jeu DEV) ; un client du DEV publié qui n'a pas encore reçu l'état du serveur n'ouvre aucun achat" },
		ServerLuck = { Status = "condition", Source = "Cantin 07/12 ; plan 3.2", Note = "Server Luck visible, « Soon » tant que ses produits manquent (ServerLuck2, 4 et 8 à l'Id 0)" },
		UnboxBoxClimb = { Status = "condition", Source = "plan 3.2", Note = "ne sert qu'à la caisse exclusive : suit RobuxCrate" },
		ExclusiveShowcase = { Status = "condition", Source = "plan 3.2", Note = "socle de la caisse exclusive du hub : suit RobuxCrate" },
		Luck3OnHold = { Status = "ouverte", Source = "Cantin 07/12 ; plan 3.2 et 3.6 question 6", Note = "×3 Luck en attente d'une décision explicite (objet payant au hasard, questionnaire de maturité) ; V0 : carte visible, « Soon », rien de vendu" },
		NightTeleportHome = { Status = "ajout", Source = "Cantin 11/12 : « quand la nuit est là, tu vas faire téléporter tout le monde à leur magasin […] cette option-là, elle est valable juste parce qu'on attend de refaire bien les vigiles de nuit »", Note = "provisoire : à la tombée de la nuit, tout joueur hors zone safe rentre à sa boutique (vigiles de nuit retirés)" },
		ChaseRamp = { Status = "ouverte", Source = "plan 2 et 3.6 question 2", Note = "rampe en zones 3 et 6 seulement (Config/Chase) : la sortie telle quelle convient-elle ? V0 oui" },
		WeightAllBoxes = { Status = "ouverte", Source = "plan 3.2 et 3.6 question 3", Note = "revenu des objets offerts selon leur poids (en moyenne ×11,6) : à confirmer par Cantin après T-606 ; V0 oui" },
		ChaseOnTake = { Status = "ouverte", Source = "plan 3.2 et 3.6 question 11", Note = "annule la « discrétion » voulue par Clément le 05/12 (le vigile part à chaque prise) ; V0 garder, informer Clément" },
		GuardFlashlight = { Status = "ouverte", Source = "plan 3.2 et 3.6 question 12", Note = "attend le modèle de lampe de Clément (L-623) ; allumée dans la candidate avec la version grise du code pour la valider ; à la sortie : V0 attendre sa livraison" },
		GuardLightCone = { Status = "ouverte", Source = "plan 3.2 et 3.6 question 12", Note = "attend le design du cône de Clément (L-624, L-628) ; allumée dans la candidate avec la version grise du code pour la valider ; à la sortie : V0 attendre sa livraison" },
		FullSpeedStick = { Status = "condition", Source = "plan 4.4", Note = "aucun test écrit : à écrire et à jouer avant de l'allumer en PROD (règle C2)" },
		HeldItemLevel = { Status = "condition", Source = "plan 4.4", Note = "aucun test écrit : à écrire et à jouer avant de l'allumer en PROD (règle C2)" },
	} :: { [string]: Note },
	-- Décisions ouvertes : V0 = la valeur du profil (Switch vide : décision sans interrupteur).
	Open = {
		{ Switch = "GuardConeEdgeFix", V0 = "oui", Source = "Cantin 07/12 ; plan 3.5 ; test T-608", Text = "bout du cône et seuil du magasin ; dans la candidate, verdict de Cantin attendu en Play" },
		{ Switch = "NoIntactDoorEject", V0 = "oui", Source = "plan 3.3 et 3.6 question 4", Text = "tableau : non (Clément, « Cantin peut le garder ») ; correctif : plus de sortie forcée d'une boutique à la porte intacte ; V0 oui" },
		{ Switch = "ShopInsideBackWall", V0 = "oui", Source = "plan 3.3 et 3.6 question 4", Text = "tableau : non (Clément, « Cantin peut le garder ») ; correctif : plus de vol à travers le mur du fond ; V0 oui" },
		{ Switch = "WeeklyNoPrivate", V0 = "oui", Source = "plan 3.2 et 3.6 question 10", Text = "tableau : oui ; son test T-361 se joue en PROD, serveurs privés ouverts : impossible avant la sortie ; V0 éteinte, serveurs privés fermés [règle du 10/12 : allumée, comme dans le DEV ; l'ancienne V0 « non » ne suffit plus à l'éteindre : à exclure par Cantin s'il ne la veut pas]" },
		{ Switch = "Luck3OnHold", V0 = "oui", Source = "Cantin 07/12 ; plan 3.2 et 3.6 question 6", Text = "×3 Luck en attente d'une décision explicite (objet payant au hasard, questionnaire de maturité) ; V0 : carte visible, « Soon », rien de vendu" },
		{ Switch = "ChaseRamp", V0 = "oui", Source = "plan 2 et 3.6 question 2", Text = "rampe en zones 3 et 6 seulement (Config/Chase) : la sortie telle quelle convient-elle ? V0 oui" },
		{ Switch = "WeightAllBoxes", V0 = "oui", Source = "plan 3.2 et 3.6 question 3", Text = "revenu des objets offerts selon leur poids (en moyenne ×11,6) : à confirmer par Cantin après T-606 ; V0 oui" },
		{ Switch = "ChaseOnTake", V0 = "oui", Source = "plan 3.2 et 3.6 question 11", Text = "annule la « discrétion » voulue par Clément le 05/12 (le vigile part à chaque prise) ; V0 garder, informer Clément" },
		{ Switch = "GuardFlashlight", V0 = "oui", Source = "plan 3.2 et 3.6 question 12", Text = "attend le modèle de lampe de Clément (L-623) ; allumée dans la candidate avec la version grise du code pour la valider ; à la sortie : V0 attendre sa livraison" },
		{ Switch = "GuardLightCone", V0 = "oui", Source = "plan 3.2 et 3.6 question 12", Text = "attend le design du cône de Clément (L-624, L-628) ; allumée dans la candidate avec la version grise du code pour la valider ; à la sortie : V0 attendre sa livraison" },
		{ Switch = "", V0 = "", Source = "Cantin 07/12 (« uniquement sur le DEV ») ; brief du chef (« DEV/TEST »)", Text = "jeux où le profil peut se charger : V0 le jeu DEV seul (Config/LaunchMode.Games) ; TEST et LAB l'ignorent" },
		{ Switch = "", V0 = "", Source = "Config/LaunchMode", Text = "en Studio sans attribut, la clé distante du jeu DEV s'applique aussi ; l'attribut « Dev » la bloque ; V0 ainsi" },
	} :: { OpenDecision },
	-- Lignes du tableau ou des exceptions sans interrupteur dans Config/Features, le jour de la génération.
	NoSwitch = {} :: { string },
	-- Interrupteurs de Config/Features absents du tableau et des exceptions, le jour de la génération (rangés par la règle).
	NotInTable = {"ChaseResumeCalm", "GuardReturnThroughShutter", "CatchThrowForward", "ChaseCatchHoldFix", "ChaseToSafeLine", "PassersbyZ2", "PasserbyShoutOnBreak", "ItemsChristmasSpace", "ItemsPrehistoGreece", "BubbleSounds", "TreadmillSoundCalm", "TreadmillPopsScatter", "ChaseMusicOnSpotted", "TrapSlipSound", "ServerLuckKeep", "ServerLuckStairs", "UnboxRollOdds", "UnboxOddsCountUp", "UnboxRevealGrow", "UnboxOpenSequence", "UnboxAisleCamera", "UnboxHideShelves", "SkillTreeBonusText", "SkillTreeV2", "SkillTreeReadable", "DoorBreaker", "RagdollCap", "ToolIdleOwnPoses", "CarryWeightLabel", "AdminProdSafety", "AdminWorldEventsOnline", "ChanceDetailsView", "DailyJ2J7", "Playtime7", "StealthZoneDim", "ChaseOnStoreExit", "GuardConeInstantRed", "ShutterFallbackLook", "WindowHPScale", "PlotHPBarBig", "TutorialArrowModel", "LockpickSkin", "RemoteGuards", "NightFreezeFix", "BigMoneySafe", "ShutdownCashSafe", "SilentFailFix", "Trails21", "StoreSpeedCap", "StoreSpeedEase", "WitnessPasserby", "WitnessFallback", "StealSaveVictimFirst", "WheelUpright", "WheelRealSpin", "CosmeticRobuxBuy", "AutoCollectPopHud", "AutoCollectEvery", "NextZoneCountdown", "PlaceOnUpperFloor", "PlaceRayIgnoreShell", "CorridorSpeedScale", "HeistUiSafeHide", "PlayerTitles"} :: { string },
	-- Fonctions du tableau sans choix à faire (déjà allumées en PROD), rangées par la règle.
	Untouched = {
		"RobuxShopPreview",
		"Index",
		"NightCycle",
		"AntiCheat",
		"TruckEvent",
		"Settings",
		"FortuneTower",
		"WeeklyChest",
		"WitnessCrowd",
		"Quests",
		"Wheel",
		"HeistPartnerBonus",
		"UiAttrFx",
		"FramewispFx",
		"ShopSpy",
		"Badges",
		"ExperienceNotifications",
		"IndexMutations",
		"ShopFloor2",
		"ArmoredVan",
		"WeeklyLeaderboards",
		"Analytics",
		"FittingRoomOffInTest",
		"Gamepad",
		"SafeZoneSpeed",
		"DenounceRecover",
		"LeaderboardHideDevs",
		"TutorialSkipInStudio",
	} :: { string },
	Counts = {
		TableRows = 220,
		TableYes = 146,
		TableNo = 24,
		TableOpen = 0,
		TableBlank = 50,
		On = 260,
		Off = 35,
		DevOn = 283, -- fonctions allumées dans le DEV (X ou XDev) le jour de la génération
		Excluded = 25,
		Tools = 1,
		WasOff = 89,
		BeyondDev = 3,
		Switches = 552, -- lignes de Config/Features le jour de la génération
		Functions = 295, -- une paire X / XDev compte pour une fonction
	},
}

export type LaunchProfile = typeof(LaunchProfile)

return DeepFreeze(LaunchProfile)
