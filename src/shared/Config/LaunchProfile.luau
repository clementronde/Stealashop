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
	GeneratedAt = "2026-12-14",
	Source = {
		Table = "docs/claude/liste-lancement.md",
		TableCommit = "10472808",
		Exceptions = "tools/ironix/profil-lancement.exceptions.tsv",
		Plan = "docs/claude/plan-de-sortie.md",
		BaseCommit = "f9350ee1", -- commit sur lequel le script a tourné (le module est dans le suivant)
	},
	-- La règle du profil, dite telle quelle au démarrage.
	Rule = "DEV moins les exclusions de Cantin (10/12)",
	-- Empreinte du contenu des profils (FNV-1a 32 bits), recalculée en jeu : un module retouché à la main se voit.
	Fingerprint = "6de3f3e8",
	Profiles = {
		V1Candidate = {
			-- Fonctions allumées (423).
			On = {
				"RobuxShop", -- DEV : RobuxShop = true ; avant : condition : Cantin 07/12 ; plan 3.2 ; tableau : oui, « Clément 07/12 : oui ; Cantin crée lui-même les produits et les gamepasses (29/11) »
				"RobuxShopPreview", -- DEV : RobuxShopPreview = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ShopTabHitFix", -- DEV : ShopTabHitFix = true ; avant : tableau : oui, « correctif »
				"Index", -- DEV : Index = true ; avant : tableau : sans choix, déjà allumée en PROD
				"NightCycle", -- DEV : NightCycle = true ; avant : tableau : sans choix, déjà allumée en PROD
				"AntiCheat", -- DEV : AntiCheat = true ; avant : tableau : sans choix, déjà allumée en PROD
				"TruckEvent", -- DEV : TruckEvent = true ; avant : tableau : sans choix, déjà allumée en PROD
				"Settings", -- DEV : Settings = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ChaseV3", -- DEV : ChaseV3 = true ; avant : tableau : oui
				"ChaseContactReach", -- DEV : ChaseContactReach = true ; avant : tableau : oui
				"ChaseRamp", -- DEV : ChaseRamp = true ; avant : ouverte : plan 2 et 3.6 question 2 ; tableau : oui, « Clément 07/12 : oui ; à vérifier avec ChaseCloseFactor (oui aussi), les deux rapprochent le vigile sous le panneau »
				"ChaseCloseFactor", -- DEV : ChaseCloseFactor = true ; avant : tableau : oui
				"ChaseIntercept", -- DEV : ChaseIntercept = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ChaseStopCatch", -- DEV : ChaseStopCatch = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ChaseCloseIntercept", -- DEV : ChaseCloseIntercept = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ChaseFaceThief", -- DEV : ChaseFaceThief = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ChaseCloseSmooth", -- DEV : ChaseCloseSmooth = true ; avant : tableau : sans choix, déjà allumée en PROD
				"GuardReturnSmooth", -- DEV : GuardReturnSmooth = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ChaseResumeCalm", -- DEV : ChaseResumeCalm = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"GuardReturnThroughShutter", -- DEV : GuardReturnThroughShutter = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"CatchThrowForward", -- DEV : CatchThrowForward = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"ChaseCatchHoldFix", -- DEV : ChaseCatchHoldFix = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"GuardSignsV2", -- DEV : GuardSignsV2 = true ; avant : tableau : sans choix, déjà allumée en PROD
				"GuardRunUnstick", -- DEV : GuardRunUnstick = true ; avant : tableau : sans choix, déjà allumée en PROD
				"GuardStoreExitStop", -- DEV : GuardStoreExitStop = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ChaseToSafeLine", -- DEV : ChaseToSafeLine = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"WitnessGhost", -- DEV : WitnessGhost = true ; avant : tableau : oui
				"Passersby", -- DEV : Passersby = true ; avant : tableau : oui, « ta demande (L-585) »
				"PassersbyZ2", -- DEV : PassersbyZ2 = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"PasserbyShoutOnBreak", -- DEV : PasserbyShoutOnBreak = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"FullSpeedStick", -- DEV : FullSpeedStick = true ; avant : condition : plan 4.4 ; tableau : oui, « téléphone et manette »
				"PadClientText", -- DEV : PadClientText = true ; avant : tableau : oui, « fluidité (audit fps L-561, L-563) »
				"GuardGaitThrottle", -- DEV : GuardGaitThrottle = true ; avant : tableau : oui, « fluidité (audit fps L-561, L-563) »
				"OwnerInventoryState", -- DEV : OwnerInventoryState = true ; avant : tableau : oui, « fluidité (audit fps L-561, L-563) »
				"WindowHPNear", -- DEV : WindowHPNear = true ; avant : tableau : oui, « fluidité (audit fps L-561, L-563) »
				"TrainTapSkip", -- DEV : TrainTapSkip = true ; avant : tableau : oui, « fluidité (audit fps L-561, L-563) »
				"FortuneTower", -- DEV : FortuneTower = true ; avant : tableau : sans choix, déjà allumée en PROD
				"WeeklyChest", -- DEV : WeeklyChest = true ; avant : tableau : sans choix, déjà allumée en PROD
				"WitnessCrowd", -- DEV : WitnessCrowd = true ; avant : tableau : sans choix, déjà allumée en PROD
				"Quests", -- DEV : Quests = true ; avant : tableau : sans choix, déjà allumée en PROD
				"Wheel", -- DEV : Wheel = true ; avant : tableau : sans choix, déjà allumée en PROD
				"HeistPartnerBonus", -- DEV : HeistPartnerBonus = true ; avant : tableau : sans choix, déjà allumée en PROD
				"UiAttrFx", -- DEV : UiAttrFx = true ; avant : tableau : sans choix, déjà allumée en PROD
				"FramewispFx", -- DEV : FramewispFx = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ShopSpy", -- DEV : ShopSpy = true ; avant : tableau : sans choix, déjà allumée en PROD
				"BotWalk", -- DEV : BotWalk = true ; avant : tableau : oui
				"Badges", -- DEV : Badges = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ExperienceNotifications", -- DEV : ExperienceNotifications = true ; avant : tableau : sans choix, déjà allumée en PROD
				"IndexMutations", -- DEV : IndexMutations = true ; avant : tableau : sans choix, déjà allumée en PROD
				"MutationTextureTint", -- DEV : MutationTextureTint = true ; avant : tableau : oui, « ta demande (L-512) »
				"ShopFloor2", -- DEV : ShopFloor2 = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ArmoredVan", -- DEV : ArmoredVan = true ; avant : tableau : sans choix, déjà allumée en PROD
				"VanHitSound", -- DEV : VanHitSound = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ArmoredVanBurst", -- DEV : ArmoredVanBurst = true ; avant : tableau : oui, « ta demande (L-457) »
				"ArmoredVanV2", -- DEV : ArmoredVanV2 = true ; avant : tableau : oui, « décision de Cantin (27/11) »
				"VanClientMotion", -- DEV : VanClientMotion = true ; avant : tableau : oui, « fluidité (audit fps L-561, L-563) »
				"VanBillboardDistance", -- DEV : VanBillboardDistance = true ; avant : tableau : oui
				"NightWallClientMotion", -- DEV : NightWallClientMotion = true ; avant : tableau : oui, « fluidité (audit fps L-561, L-563) »
				"ShutterClientMotion", -- DEV : ShutterClientMotion = true ; avant : tableau : oui, « fluidité (audit fps L-561, L-563) »
				"WeeklyLeaderboards", -- DEV : WeeklyLeaderboards = true ; avant : tableau : sans choix, déjà allumée en PROD
				"Analytics", -- DEV : Analytics = true ; avant : tableau : sans choix, déjà allumée en PROD
				"LoadingReal", -- DEV : LoadingReal = true ; avant : tableau : oui
				"FittingRoomOffInTest", -- DEV : FittingRoomOffInTest = true ; avant : tableau : sans choix, déjà allumée en PROD
				"Gamepad", -- DEV : Gamepad = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ShopGlassThrow", -- DEV : ShopGlassThrow = true ; ÉTAIT NON (tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard ») : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"NoIntactDoorEject", -- DEV : NoIntactDoorEject = true ; avant : ouverte : plan 3.3 et 3.6 question 4 ; tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard (c'est un correctif : Cantin peut le garder) »
				"ShopInsideBackWall", -- DEV : ShopInsideBackWall = true ; avant : ouverte : plan 3.3 et 3.6 question 4 ; tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard (correctif contre le vol à travers le mur : Cantin peut le garder) »
				"DepositInsideOnly", -- DEV : DepositInsideOnly = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"ShopBackPieceOffset", -- DEV : ShopBackPieceOffset = true ; avant : tableau : oui
				"SafeZoneSpeed", -- DEV : SafeZoneSpeed = true ; avant : tableau : sans choix, déjà allumée en PROD
				"DenounceRecover", -- DEV : DenounceRecover = true ; avant : tableau : sans choix, déjà allumée en PROD
				"ItemsV3", -- DEV : ItemsV3 = true ; avant : tableau : oui, « Cantin 29/11 : le nouveau catalogue à la sortie »
				"ItemsChristmasSpace", -- DEV : ItemsChristmasSpace = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"ItemsPrehistoGreece", -- DEV : ItemsPrehistoGreece = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"SkillOfflineTime", -- DEV : SkillOfflineTime = true ; avant : tableau : oui
				"BdOutlines", -- DEV : BdOutlines = true ; avant : tableau : oui, « contours noirs validés »
				"BdOutlinesHub", -- DEV : BdOutlinesHub = true ; avant : tableau : oui
				"BdOutlinesRarest", -- DEV : BdOutlinesRarest = true ; avant : tableau : oui, « ta demande (L-609) »
				"StolenOutlineVictimOnly", -- DEV : StolenOutlineVictimOnly = true ; avant : tableau : oui
				"HeistTension", -- DEV : HeistTension = true ; avant : tableau : oui
				"StealMusic", -- DEV : StealMusic = true ; avant : tableau : oui
				"TreadmillGainPops", -- DEV : TreadmillGainPops = true ; avant : tableau : oui
				"TreadmillRhythm", -- DEV : TreadmillRhythm = true ; avant : tableau : sans choix, déjà allumée en PROD
				"BubbleSounds", -- DEV : BubbleSounds = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"TreadmillSoundCalm", -- DEV : TreadmillSoundCalm = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"TreadmillPopsScatter", -- DEV : TreadmillPopsScatter = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"ChaseMusicOnSpotted", -- DEV : ChaseMusicOnSpotted = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"TrapSlipSound", -- DEV : TrapSlipSound = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"PadPredict", -- DEV : PadPredict = true ; avant : tableau : oui
				"EquipBestOrder", -- DEV : EquipBestOrder = true ; ÉTAIT NON (tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard ») : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"InventoryScreen", -- DEV : InventoryScreen = true ; avant : tableau : oui
				"SecuredFireworks", -- DEV : SecuredFireworks = true ; avant : tableau : oui
				"AuraCarryMode", -- DEV : AuraCarryMode = true ; avant : tableau : oui, « ta demande (L-511) »
				"SecuredCardV2", -- DEV : SecuredCardV2 = true ; avant : tableau : oui, « ta demande (L-405) »
				"SafeLineFlash", -- DEV : SafeLineFlash = true ; avant : tableau : oui
				"CrossServerAnnounce", -- DEV : CrossServerAnnounce = true ; avant : tableau : oui
				"ValueAnnounce", -- DEV : ValueAnnounce = true ; avant : tableau : oui
				"SkillBoxLuck", -- DEV : SkillBoxLuck = true ; avant : tableau : oui
				"ServerLuck", -- DEV : ServerLuck = true ; avant : condition : Cantin 07/12 ; plan 3.2 ; tableau : oui, « avec la boutique Robux (oui, Clément 07/12) »
				"ServerLuckKeep", -- DEV : ServerLuckKeep = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"ServerLuckStairs", -- DEV : ServerLuckStairs = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"ServerLuckHideNext", -- DEV : ServerLuckHideNext = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"UnboxBoxClimb", -- DEV : UnboxBoxClimb = true ; avant : condition : plan 3.2 ; tableau : oui, « caisse exclusive : avec la boutique Robux (oui, Clément 07/12) »
				"UnboxLuckClimb", -- DEV : UnboxLuckClimb = true ; avant : tableau : oui
				"UnboxClimbMatchesItem", -- DEV : UnboxClimbMatchesItem = true ; avant : tableau : oui
				"UnboxHitLuck", -- DEV : UnboxHitLuck = true ; avant : tableau : oui
				"LuckTiers", -- DEV : LuckTiers = true ; avant : tableau : oui
				"RarityVeil", -- DEV : RarityVeil = true ; avant : tableau : oui
				"UnboxCounterV2", -- DEV : UnboxCounterV2 = true ; avant : tableau : oui
				"UnboxV5", -- DEV : UnboxV5 = true ; avant : tableau : oui, « Clément 07/12 : oui »
				"UnboxCounterSteps", -- DEV : UnboxCounterSteps = true ; avant : tableau : oui, « ta demande (L-599) »
				"UnboxItemRoll", -- DEV : UnboxItemRoll = true ; avant : tableau : oui, « Clément 07/12 : oui »
				"UnboxRollOdds", -- DEV : UnboxRollOdds = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"UnboxOddsCountUp", -- DEV : UnboxOddsCountUp = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"UnboxSmokeClear", -- DEV : UnboxSmokeClear = true ; avant : tableau : sans choix, déjà allumée en PROD
				"UnboxRevealGrow", -- DEV : UnboxRevealGrow = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"UnboxOpenSequence", -- DEV : UnboxOpenSequence = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"UnboxHideOthers", -- DEV : UnboxHideOthers = true ; avant : tableau : sans choix, déjà allumée en PROD
				"UnboxHideShelves", -- DEV : UnboxHideShelves = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"BoxFitsItem", -- DEV : BoxFitsItem = true ; avant : tableau : oui, « ta demande (L-601) »
				"EconomyBT", -- DEV : EconomyBT = true ; avant : tableau : oui, « Cantin 29/11 : la nouvelle économie à la sortie (demandée récemment, on la fait avant la sortie) »
				"LuckModelV2", -- DEV : LuckModelV2 = true ; avant : tableau : oui, « va avec la nouvelle économie ; Cantin confirme »
				"WeightIncomeV2", -- DEV : WeightIncomeV2 = true ; avant : tableau : oui, « va avec la nouvelle économie ; Cantin confirme »
				"WeightTail", -- DEV : WeightTail = true ; avant : tableau : oui, « va avec la nouvelle économie ; Cantin confirme »
				"HugeWeightSize", -- DEV : HugeWeightSize = true ; avant : tableau : oui, « va avec la nouvelle économie ; Cantin confirme »
				"WeightAllBoxes", -- DEV : WeightAllBoxes = true ; avant : ouverte : plan 3.2 et 3.6 question 3 ; tableau : oui, « va avec la nouvelle économie ; Cantin confirme »
				"LuckAdditive", -- DEV : LuckAdditive = true ; avant : tableau : oui, « va avec la nouvelle économie ; Cantin confirme »
				"ZoneBoxEverywhere", -- DEV : ZoneBoxEverywhere = true ; avant : tableau : oui, « les colis Standard, Premium et Luxe n'existent plus (20/11) »
				"DisplayRaritySize", -- DEV : DisplayRaritySize = true ; ÉTAIT NON (tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard ») : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"BiggerTrophies", -- DEV : BiggerTrophies = true ; ÉTAIT NON (tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard ») : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"UnboxSpacingV2", -- DEV : UnboxSpacingV2 = true ; avant : tableau : oui
				"RevealSpotOutside", -- DEV : RevealSpotOutside = true ; avant : tableau : oui, « correctif »
				"UnboxToolGrip", -- DEV : UnboxToolGrip = true ; avant : tableau : oui
				"RaritySizeEverywhere", -- DEV : RaritySizeEverywhere = true ; ÉTAIT NON (tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard ») : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"RarestFloat", -- DEV : RarestFloat = true ; ÉTAIT NON (tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard ») : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TrainingX4", -- DEV : TrainingX4 = true ; ÉTAIT NON (tableau : non, « Clément 07/12 : le ×2 Training n'existe pas, on retire ; remplacé par les paliers TrainingTiers (L-634) ») : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ExtraStandsGate", -- DEV : ExtraStandsGate = true ; avant : tableau : oui, « avec la boutique Robux (oui, Clément 07/12) »
				"WeeklyNoPrivate", -- DEV : WeeklyNoPrivate = true ; ÉTAIT NON (ouverte : plan 3.2 et 3.6 question 10 ; tableau : oui, « classements justes ») : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"PanelFocus", -- DEV : PanelFocus = true ; avant : tableau : oui, « règle du 26/11 : une fenêtre ouverte cache le reste »
				"BatFreePvP", -- DEV : BatFreePvP = true ; avant : tableau : oui, « décision de Cantin (26/11) »
				"BatReachV2", -- DEV : BatReachV2 = true ; avant : tableau : oui
				"HudTouchRails", -- DEV : HudTouchRails = true ; avant : tableau : oui, « retours téléphone (L-614) »
				"LeaderboardHideDevs", -- DEV : LeaderboardHideDevs = true ; avant : tableau : sans choix, déjà allumée en PROD
				"EventBannerResync", -- DEV : EventBannerResync = true ; avant : tableau : oui, « correctif »
				"TreadmillSignShown", -- DEV : TreadmillSignShown = true ; avant : tableau : oui
				"OwnerSolidWalls", -- DEV : OwnerSolidWalls = true ; avant : tableau : oui, « ta demande (L-334) »
				"RewardsClaimedGrey", -- DEV : RewardsClaimedGrey = true ; avant : tableau : oui
				"SkillTreePhoneZoom", -- DEV : SkillTreePhoneZoom = true ; avant : tableau : oui, « téléphone »
				"SkillTreeBonusText", -- DEV : SkillTreeBonusText = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"SkillTreeV2", -- DEV : SkillTreeV2 = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"SkillTreeReadable", -- DEV : SkillTreeReadable = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"DoorBreaker", -- DEV : DoorBreaker = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"GuardScale", -- DEV : GuardScale = true ; avant : tableau : oui, « ta demande (L-437) »
				"GuardDayPatrol", -- DEV : GuardDayPatrol = true ; avant : tableau : oui, « ta demande (L-438) »
				"GuardCatchRagdoll", -- DEV : GuardCatchRagdoll = true ; avant : tableau : oui
				"GuardCatchRagdollOnly", -- DEV : GuardCatchRagdollOnly = true ; avant : tableau : oui, « ta demande (L-501) »
				"CatchThrowV2", -- DEV : CatchThrowV2 = true ; avant : tableau : oui, « Clément 07/12 : oui »
				"RagdollCap", -- DEV : RagdollCap = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"StrikeFeel", -- DEV : StrikeFeel = true ; avant : tableau : oui
				"HitVariants", -- DEV : HitVariants = true ; avant : tableau : oui
				"ToolIdle", -- DEV : ToolIdle = true ; avant : tableau : oui, « ta demande (L-562) »
				"ToolIdleOwnPoses", -- DEV : ToolIdleOwnPoses = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"MovingKickSwap", -- DEV : MovingKickSwap = true ; avant : tableau : oui
				"WeaponsV2", -- DEV : WeaponsV2 = true ; avant : tableau : oui, « 21 armes, ta demande (L-578) »
				"NoHitWhenCaught", -- DEV : NoHitWhenCaught = true ; avant : tableau : oui, « règle de Cantin »
				"OneWindowAtATime", -- DEV : OneWindowAtATime = true ; avant : tableau : oui, « règle de Cantin (06/12) »
				"OpenNowOnLocked", -- DEV : OpenNowOnLocked = true ; avant : tableau : oui, « avec la boutique Robux (oui, Clément 07/12) »
				"OpenNowShopHidden", -- DEV : OpenNowShopHidden = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"DawnBoxAnnounce", -- DEV : DawnBoxAnnounce = true ; avant : tableau : oui
				"ShopInfoSafeZone", -- DEV : ShopInfoSafeZone = true ; avant : tableau : oui
				"ServerWinSound", -- DEV : ServerWinSound = true ; avant : tableau : oui
				"HeldIncomeAll", -- DEV : HeldIncomeAll = true ; avant : tableau : oui
				"CarryWeightLabel", -- DEV : CarryWeightLabel = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"HeldItemLevel", -- DEV : HeldItemLevel = true ; avant : condition : plan 4.4 ; tableau : oui
				"HeldItemHandGrip", -- DEV : HeldItemHandGrip = true ; avant : tableau : oui
				"GainFlyToCounter", -- DEV : GainFlyToCounter = true ; avant : tableau : oui
				"DisplayPlaceMoment", -- DEV : DisplayPlaceMoment = true ; avant : tableau : oui
				"BoxZoneTag", -- DEV : BoxZoneTag = true ; avant : tableau : oui
				"BoxPerZone", -- DEV : BoxPerZone = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"AdminProdSafety", -- DEV : AdminProdSafety = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"AdminWorldEventsOnline", -- DEV : AdminWorldEventsOnline = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"TreadmillCasino", -- DEV : TreadmillCasino = true ; avant : tableau : oui, « validé (L-539) »
				"ZoneLuckScale", -- DEV : ZoneLuckScale = true ; avant : tableau : oui, « va avec la nouvelle économie ; Cantin confirme »
				"AntiTheftTag", -- DEV : AntiTheftTag = true ; avant : tableau : oui
				"OwnSignsOnly", -- DEV : OwnSignsOnly = true ; avant : tableau : oui
				"SignAtUpgrade", -- DEV : SignAtUpgrade = true ; avant : tableau : oui
				"ExclusiveShowcase", -- DEV : ExclusiveShowcase = true ; avant : condition : plan 3.2 ; tableau : oui, « avec la boutique Robux (oui, Clément 07/12) »
				"RewardsRealGain", -- DEV : RewardsRealGain = true ; avant : tableau : oui
				"GrabRefusedStop", -- DEV : GrabRefusedStop = true ; avant : tableau : oui, « correctif »
				"WheelStoreReveal", -- DEV : WheelStoreReveal = true ; avant : tableau : oui
				"GiftStoreReveal", -- DEV : GiftStoreReveal = true ; avant : tableau : oui
				"RevealCardV2", -- DEV : RevealCardV2 = true ; avant : tableau : oui
				"TrainingTiers", -- DEV : TrainingTiers = true ; avant : tableau : oui, « ta demande (L-547) ; Clément 07/12 : pas de palier ×2 Training, les paliers vont de ×4 à ×64 (L-634) »
				"TreadmillTierButton", -- DEV : TreadmillTierButton = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"RobuxPriceStrict", -- DEV : RobuxPriceStrict = true ; avant : tableau : oui, « avec la boutique Robux (oui, Clément 07/12) »
				"ChanceDetailsView", -- DEV : ChanceDetailsView = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"RewardsV2", -- DEV : RewardsV2 = true ; avant : tableau : oui
				"GuardThroughShutter", -- DEV : GuardThroughShutter = true ; avant : tableau : oui, « correctif »
				"SingleChaser", -- DEV : SingleChaser = true ; avant : tableau : oui, « Clément 07/12 : oui (réponse A à L-615) ; avec la réponse C à L-618 : personne n'entre après les 10 s (L-635) »
				"PvPChaseFeel", -- DEV : PvPChaseFeel = true ; avant : tableau : oui
				"GiftPreview", -- DEV : GiftPreview = true ; avant : tableau : oui
				"RetryAfterCatch", -- DEV : RetryAfterCatch = true ; avant : tableau : oui, « mesure pour le tableau de bord »
				"HeistSecuredEvent", -- DEV : HeistSecuredEvent = true ; avant : tableau : oui, « mesure pour le tableau de bord »
				"HeistZoneReference", -- DEV : HeistZoneReference = true ; avant : tableau : oui, « . À allumer avec EconomyBT, RebirthBT, HeistZoneReference et RebirthKeepAll (note 2026-12-08_renaissance-chemin.md) »
				"DailyJ2J7", -- DEV : DailyJ2J7 = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"Playtime7", -- DEV : Playtime7 = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"TreadmillLock", -- DEV : TreadmillLock = true ; avant : tableau : oui, « ta demande (L-608) »
				"GuardAlert", -- DEV : GuardAlert = true ; avant : tableau : oui, « ta demande (L-602) »
				"StoreStealth", -- DEV : StoreStealth = true ; avant : tableau : oui, « décision durable de Cantin (L-616) ; Clément 07/12 : sans le point (3), personne n'entre après les 10 s (réponse C à L-618, L-635, Cantin confirme) »
				"StoreNoLateEntry", -- DEV : StoreNoLateEntry = true ; avant : tableau : oui, « V0 chef : oui. À allumer avec `SingleChaser` et `StoreStealth` (sans lui, un joueur faible entre derrière un joueur fort et repart sans poursuite). Réponse C de Clément à L-618, accord de Cantin le 07/12. »
				"StealthLightOnCarry", -- DEV : StealthLightOnCarry = true ; avant : tableau : oui
				"StealthZoneDim", -- DEV : StealthZoneDim = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"ClientCosmetics", -- DEV : ClientCosmetics = true ; avant : tableau : oui, « fluidité (L-566) »
				"AurasRemoved", -- DEV : AurasRemoved = true ; avant : tableau : sans choix, déjà allumée en PROD
				"GuardFlashlight", -- DEV : GuardFlashlight = true ; avant : ouverte : plan 3.2 et 3.6 question 12 ; tableau : oui, « il faut d'abord ton modèle de lampe (L-623) »
				"GuardLightCone", -- DEV : GuardLightCone = true ; avant : ouverte : plan 3.2 et 3.6 question 12 ; tableau : oui, « il faut d'abord ton design du cône (L-624, L-628) »
				"ClientMarkerSounds", -- DEV : ClientMarkerSounds = true ; avant : tableau : oui, « fluidité (L-566) »
				"GuardPatrolSmooth", -- DEV : GuardPatrolSmooth = true ; avant : tableau : oui
				"GuardNavV2", -- DEV : GuardNavV2 = true ; avant : tableau : oui
				"SettingsFix", -- DEV : SettingsFix = true ; avant : tableau : oui, « correctif »
				"ChaseOnTake", -- DEV : ChaseOnTake = true ; avant : ouverte : plan 3.2 et 3.6 question 11 ; tableau : oui
				"ChaseOnStoreExit", -- DEV : ChaseOnStoreExit = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"HeistNoTimer", -- DEV : HeistNoTimer = true ; avant : tableau : oui
				"ShelfSight", -- DEV : ShelfSight = true ; avant : tableau : oui, « correctif »
				"GuardInspect", -- DEV : GuardInspect = true ; avant : tableau : oui, « va avec le braquage sous surveillance »
				"GuardConeMatch", -- DEV : GuardConeMatch = true ; avant : tableau : oui, « correctif »
				"GuardConeEdgeFix", -- DEV : GuardConeEdgeFix = true ; avant : ouverte : Cantin 07/12 ; plan 3.5 ; test T-608 ; absente du tableau
				"GuardNoticeTrot", -- DEV : GuardNoticeTrot = true ; avant : tableau : oui
				"GuardNoticeTrot2x", -- DEV : GuardNoticeTrot2x = true ; avant : tableau : sans choix, déjà allumée en PROD
				"GuardLostSearch", -- DEV : GuardLostSearch = true ; avant : tableau : sans choix, déjà allumée en PROD
				"GuardStoreCatch", -- DEV : GuardStoreCatch = true ; avant : tableau : sans choix, déjà allumée en PROD
				"GuardStateReadable", -- DEV : GuardStateReadable = true ; avant : tableau : sans choix, déjà allumée en PROD
				"GuardConeInstantRed", -- DEV : GuardConeInstantRed = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"ShopLockGate", -- DEV : ShopLockGate = true ; ÉTAIT NON (tableau : non, « Clément 07/12 : défense plus tard (L-606) ») : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ShopLockButton", -- DEV : ShopLockButton = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"ShopLock", -- DEV : ShopLock = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"ShutterFallbackLook", -- DEV : ShutterFallbackLook = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"WindowHPScale", -- DEV : WindowHPScale = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"PlotHPBarBig", -- DEV : PlotHPBarBig = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"TutorialV2", -- DEV : TutorialV2 = true ; avant : tableau : oui, « ta demande (L-603) »
				"TutorialArrowModel", -- DEV : TutorialArrowModel = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"TutorialArrowsCleanup", -- DEV : TutorialArrowsCleanup = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"DisplayedRemoveHidden", -- DEV : DisplayedRemoveHidden = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"DisplayBestFloor", -- DEV : DisplayBestFloor = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"TutorialV3", -- DEV : TutorialV3 = true ; avant : tableau : oui, « décision de Cantin (05/12) »
				"LockpickSkin", -- DEV : LockpickSkin = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"StoreReqSigns", -- DEV : StoreReqSigns = true ; ÉTAIT NON (tableau : non, « Cantin : enlever ces panneaux (05/12) ») : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TruckBoxZoneLuck", -- DEV : TruckBoxZoneLuck = true ; avant : tableau : oui
				"SoundPass", -- DEV : SoundPass = true ; avant : tableau : sans choix, déjà allumée en PROD
				"RemoteGuards", -- DEV : RemoteGuards = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"NightFreezeFix", -- DEV : NightFreezeFix = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"BigMoneySafe", -- DEV : BigMoneySafe = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"ShutdownCashSafe", -- DEV : ShutdownCashSafe = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"SilentFailFix", -- DEV : SilentFailFix = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"Trails21", -- DEV : Trails21 = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"StoreSpeedCap", -- DEV : StoreSpeedCap = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"StoreSpeedEase", -- DEV : StoreSpeedEase = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"WitnessPasserby", -- DEV : WitnessPasserby = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"WitnessFallback", -- DEV : WitnessFallback = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"StealSaveVictimFirst", -- DEV : StealSaveVictimFirst = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"ThiefHitByAnyone", -- DEV : ThiefHitByAnyone = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"NightTeleportHome", -- DEV : NightTeleportHome = true ; avant : ajout : Cantin 11/12 : « quand la nuit est là, tu vas faire téléporter tout le monde à leur magasin […] cette option-là, elle est valable juste parce qu'on attend de refaire bien les vigiles de nuit » ; absente du tableau
				"WheelUpright", -- DEV : WheelUpright = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"WheelRealSpin", -- DEV : WheelRealSpin = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"CosmeticRobuxBuy", -- DEV : CosmeticRobuxBuy = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"AutoCollectPopHud", -- DEV : AutoCollectPopHud = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"AutoCollectEvery", -- DEV : AutoCollectEvery = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"NextZoneCountdown", -- DEV : NextZoneCountdown = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"PlaceOnUpperFloor", -- DEV : PlaceOnUpperFloor = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"PlaceRayIgnoreShell", -- DEV : PlaceRayIgnoreShell = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"CorridorSpeedScale", -- DEV : CorridorSpeedScale = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"HeistUiSafeHide", -- DEV : HeistUiSafeHide = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"PlayerTitles", -- DEV : PlayerTitles = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"PromiseFixes", -- DEV : PromiseFixes = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"BigItemPrompt", -- DEV : BigItemPrompt = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"CameraZoomOut", -- DEV : CameraZoomOut = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"FeedbackBox", -- DEV : FeedbackBox = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"GroupJoinGift", -- DEV : GroupJoinGift = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"DailyJ2OGTitle", -- DEV : DailyJ2OGTitle = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"AdminAbuse", -- DEV : AdminAbuse = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"AdminAnnounce", -- DEV : AdminAnnounce = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"RefusedHitNoFx", -- DEV : RefusedHitNoFx = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"ShopGlassExitThrough", -- DEV : ShopGlassExitThrough = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"BoostButtonReadyOnly", -- DEV : BoostButtonReadyOnly = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"ShopGlassRebuildWithInside", -- DEV : ShopGlassRebuildWithInside = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"TreadmillGoalBoard", -- DEV : TreadmillGoalBoard = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"StoreReqSignFlat", -- DEV : StoreReqSignFlat = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"UnboxCamera", -- DEV : UnboxCamera = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"GroupGiftClaim", -- DEV : GroupGiftClaim = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"BubblesPaid", -- DEV : BubblesPaid = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"FirstHeistEvent", -- DEV : FirstHeistEvent = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"ToolBoughtEvent", -- DEV : ToolBoughtEvent = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"GuardBlindDuringUnbox", -- DEV : GuardBlindDuringUnbox = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"CashTiers", -- DEV : CashTiers = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"SpeedPacks", -- DEV : SpeedPacks = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"VIPPass", -- DEV : VIPPass = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"LockTimeLeft", -- DEV : LockTimeLeftDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TrailShopOneTab", -- DEV : TrailShopOneTabDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"LeaderboardTop100", -- DEV : LeaderboardTop100Dev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"CashPadPitchRamp", -- DEV : CashPadPitchRampDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TreadmillGainSoundOff", -- DEV : TreadmillGainSoundOff = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"PlaytimeFixedItem", -- DEV : PlaytimeFixedItem = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"PlaytimePolish", -- DEV : PlaytimePolish = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"GuardStoreSpeedMatch", -- DEV : GuardStoreSpeedMatchDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"RevealOnCrate", -- DEV : RevealOnCrateDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"AdminTargetBoosts", -- DEV : AdminTargetBoosts = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"AdminAbuseThemes", -- DEV : AdminAbuseThemes = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"LockNoCooldown", -- DEV : LockNoCooldown = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"ShopAttackerMark", -- DEV : ShopAttackerMarkDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ShopDefenseFling", -- DEV : ShopDefenseFlingDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"LockBrokenDoor", -- DEV : LockBrokenDoorDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"UpgradesList", -- DEV : UpgradesList = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"QuitAnalytics", -- DEV : QuitAnalyticsDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"OutlineDecorFix", -- DEV : OutlineDecorFix = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"TutorialSafe", -- DEV : TutorialSafeDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"BatGlassHint", -- DEV : BatGlassHintDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialNoPaidOffers", -- DEV : TutorialNoPaidOffersDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialTrainCheer", -- DEV : TutorialTrainCheerDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialSmashHint", -- DEV : TutorialSmashHintDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialPlaceGuide", -- DEV : TutorialPlaceGuideDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"SleepGuardsBoost", -- DEV : SleepGuardsBoost = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"NightWallClientSync", -- DEV : NightWallClientSyncDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ArmoredVanSpawnFix", -- DEV : ArmoredVanSpawnFixDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"AdminEventGuards", -- DEV : AdminEventGuards = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"IndexToolRefresh", -- DEV : IndexToolRefreshDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"RagdollStateFix", -- DEV : RagdollStateFixDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"InventoryStateResend", -- DEV : InventoryStateResendDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialDefendAllowed", -- DEV : TutorialDefendAllowedDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"QuestClaimRetry", -- DEV : QuestClaimRetryDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"GroupGiftClaimCache", -- DEV : GroupGiftClaimCacheDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"AnnounceResubscribe", -- DEV : AnnounceResubscribeDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"AdminDenyLogThrottle", -- DEV : AdminDenyLogThrottle = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"AdminFeatureLog", -- DEV : AdminFeatureLog = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"TutorialStep7Guide", -- DEV : TutorialStep7GuideDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialStoreClosedSkip", -- DEV : TutorialStoreClosedSkipDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"PaidBubbleKeep", -- DEV : PaidBubbleKeep = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"VehicleBoxZoneRarity", -- DEV : VehicleBoxZoneRarityDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ServerLuckPolicyServer", -- DEV : ServerLuckPolicyServer = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"GrantEffectLast", -- DEV : GrantEffectLast = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"SpeedPackMessageFix", -- DEV : SpeedPackMessageFix = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"HeistGreedyFix", -- DEV : HeistGreedyFixDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"UnboxFullInventoryGuard", -- DEV : UnboxFullInventoryGuardDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"LeaderboardIncomeNow", -- DEV : LeaderboardIncomeNowDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"GiftZoneFromHeist", -- DEV : GiftZoneFromHeistDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"AdminEventCleanup", -- DEV : AdminEventCleanup = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"LuckRushEffect", -- DEV : LuckRushEffectDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"FreeBubbleWaitsPaid", -- DEV : FreeBubbleWaitsPaid = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"StowSaveNow", -- DEV : StowSaveNowDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"Luck3Stack", -- DEV : Luck3Stack = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"PaidEffectKept", -- DEV : PaidEffectKeptDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"RewardIncomeNoTemp", -- DEV : RewardIncomeNoTemp = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"BubbleNoneDuringBoost", -- DEV : BubbleNoneDuringBoost = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"CarryNeverLost", -- DEV : CarryNeverLostDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ShopLockNoReentry", -- DEV : ShopLockNoReentryDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"FallSafetyNet", -- DEV : FallSafetyNetDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"CollectCashFlyOff", -- DEV : CollectCashFlyOffDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"WheelRewardsCloseOnLeave", -- DEV : WheelRewardsCloseOnLeaveDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"GroupGiftItem", -- DEV : GroupGiftItemDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"FeedbackKind", -- DEV : FeedbackKindDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"EventPillsV4", -- DEV : EventPillsV4Dev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"OffersUnderDisplay", -- DEV : OffersUnderDisplayDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TreadmillZoneEnter", -- DEV : TreadmillZoneEnterDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"UnboxCinemaV2", -- DEV : UnboxCinemaV2Dev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"GiftZoneVanWeekly", -- DEV : GiftZoneVanWeeklyDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"AdminPanelV5", -- DEV : AdminPanelV5 = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"PlotSignRemoved", -- DEV : PlotSignRemovedDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"InventoryFullAlert", -- DEV : InventoryFullAlertDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialBatOutro", -- DEV : TutorialBatOutroDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialNoSkip", -- DEV : TutorialNoSkipDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"StoreInfoFar", -- DEV : StoreInfoFarDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"DecorNoCollide", -- DEV : DecorNoCollideDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialTelemetry", -- DEV : TutorialTelemetryDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialNightRescue", -- DEV : TutorialNightRescueDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialV4", -- DEV : TutorialV4Dev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialTrain5", -- DEV : TutorialTrain5Dev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialBatLater", -- DEV : TutorialBatLaterDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialSpawnSafe", -- DEV : TutorialSpawnSafeDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"Zone2Easy", -- DEV : Zone2EasyDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialGuardNoCatch", -- DEV : TutorialGuardNoCatchDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"VeilMaskFix", -- DEV : VeilMaskFixDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"RewardsUnboxTidy", -- DEV : RewardsUnboxTidy = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"AdminL880", -- DEV : AdminL880 = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"ChanceDropScreen", -- DEV : ChanceDropScreen = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"FreeGiftSteps", -- DEV : FreeGiftStepsDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"RewardsIcons", -- DEV : RewardsIconsDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"RobuxTierCards", -- DEV : RobuxTierCards = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"WindowHPOnGlass", -- DEV : WindowHPOnGlassDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"WindowGlintsHide", -- DEV : WindowGlintsHideDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"StoreReqSignGround", -- DEV : StoreReqSignGroundDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"CrateHoverPlaced", -- DEV : CrateHoverPlacedDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"VanCountdown", -- DEV : VanCountdownDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"StarterPackToolCheck", -- DEV : StarterPackToolCheckDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"SpeedAddSafe", -- DEV : SpeedAddSafeDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ShortCorridor", -- DEV : ShortCorridorDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ChaseSprintRestore", -- DEV : ChaseSprintRestoreDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"AdminScopeRows", -- DEV : AdminScopeRows = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"AdminLogTab", -- DEV : AdminLogTab = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"AdminMailTab", -- DEV : AdminMailTab = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"AdminAbusePresets", -- DEV : AdminAbusePresets = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"AdminSwitchesTab", -- DEV : AdminSwitchesTab = true ; avant : absente du tableau : X du fichier = true, variante Dev éteinte
				"VanRouteEnd", -- DEV : VanRouteEndDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"VanGaugeDecimals", -- DEV : VanGaugeDecimalsDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"VanTooWeak", -- DEV : VanTooWeakDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"FeedbackPromptStreaming", -- DEV : FeedbackPromptStreamingDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"UpgradesBestTag", -- DEV : UpgradesBestTagDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"FavoriteNativeOnly", -- DEV : FavoriteNativeOnlyDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"FortuneVaultBreak", -- DEV : FortuneVaultBreakDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"UnboxChestV5", -- DEV : UnboxChestV5Dev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"CrateEachReveal", -- DEV : CrateEachRevealDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TheftAlertV4", -- DEV : TheftAlertV4Dev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"AdminAnnounceBig", -- DEV : AdminAnnounceBigDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"LikePopupButtons", -- DEV : LikePopupButtonsDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ChanceHeadingTitles", -- DEV : ChanceHeadingTitlesDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"TutorialSecondBoxLuck", -- DEV : TutorialSecondBoxLuckDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"FortuneVaultLootMix", -- DEV : FortuneVaultLootMixDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ShopLockFloorButton", -- DEV : ShopLockFloorButtonDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"LockPlusFive", -- DEV : LockPlusFiveDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"BubbleSevenPaid", -- DEV : BubbleSevenPaidDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"StealHoldLonger", -- DEV : StealHoldLongerDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"GuardDropForever", -- DEV : GuardDropForeverDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"Zone1WindowHP5", -- DEV : Zone1WindowHP5Dev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"FreeGiftAutoOpen", -- DEV : FreeGiftAutoOpenDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
				"ShopLikes", -- DEV : ShopLikesDev = true ; ÉTAIT NON (absente du tableau : X du fichier = false, variante Dev éteinte) : allumée par la règle du 10/12, à exclure par Cantin s'il ne la veut pas
			},
			-- Fonctions éteintes (36).
			Off = {
				"RobuxCrate", -- EXCLUE par Cantin : Cantin 11/12 : « Vérifie si les items dans la caisse sont présents […] si les gens reçoivent bien les items et si les icônes sont bien là. Si tout est clair et net avec cette caisse-là, si tout est OK, tu peux laisser la caisse » (allumée dans le DEV)
				"Rebirth", -- EXCLUE par Cantin : Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod » (éteinte aussi dans le DEV)
				"Traps", -- EXCLUE par Cantin : Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard) (éteinte aussi dans le DEV)
				"NewTraps", -- EXCLUE par Cantin : Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard) (éteinte aussi dans le DEV)
				"PlayerCollision", -- éteinte aussi dans le DEV ; avant : tableau : non, « les joueurs se traversent, contre le « fling » »
				"BotShop", -- EXCLUE par Cantin : Cantin 10/12 : « le bot, dans le bot shop, tu vas le dégager en V1 candidate ainsi qu'en prod » (éteinte aussi dans le DEV)
				"ArmoredVanBanner", -- éteinte aussi dans le DEV ; avant : tableau : non, « ta demande : plus de fourgon dans la bannière (L-598) »
				"NightRefillSpread", -- éteinte aussi dans le DEV ; avant : tableau : non, « coupé même en DEV »
				"Bodyguards", -- éteinte aussi dans le DEV ; avant : tableau : non, « Clément 07/12 : défense plus tard »
				"DoorGuard", -- éteinte aussi dans le DEV ; avant : tableau : non, « retiré (L-488) »
				"CameraRadar", -- EXCLUE par Cantin : Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard) (éteinte aussi dans le DEV)
				"Cameras", -- EXCLUE par Cantin : Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard) (éteinte aussi dans le DEV)
				"FittingRoom", -- EXCLUE par Cantin : Cantin 10/12 : « il faut enlever en V1 candidate et en prod, du coup, le fitting room qui est présent dans les magasins » (éteinte aussi dans le DEV)
				"UnboxSilhouettesPrevZone", -- éteinte aussi dans le DEV ; avant : tableau : non, « remplacé par UnboxItemRoll »
				"UnboxAisleCamera", -- éteinte aussi dans le DEV ; avant : absente du tableau : X du fichier = false, variante Dev éteinte
				"RebirthBT", -- EXCLUE par Cantin : Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod » (éteinte aussi dans le DEV)
				"Luck3OnHold", -- éteinte aussi dans le DEV ; avant : absente du tableau : X du fichier = false, variante Dev éteinte
				"V1CandidatePurchases", -- outil de test, coupé pour une raison technique : chef code et Cantin 07/12 ; Config/ProductIds
				"AdminForceUnbox", -- EXCLUE par Cantin : Cantin 10/12 : « le V1 candidate doit représenter tout ce qui se passe pour la prod » (éteinte aussi dans le DEV)
				"RebirthKeepAll", -- EXCLUE par Cantin : Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod » (éteinte aussi dans le DEV)
				"RebirthCashWarning", -- EXCLUE par Cantin : Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod » (éteinte aussi dans le DEV)
				"TrainingTierPicker", -- EXCLUE par Cantin : Cantin 11/12 : « En V1 candidate, tu vas retirer dans le Robux Shop tous les all tiers […] c'est vraiment pas beau. On les mettra plus tard » (éteinte aussi dans le DEV)
				"LuckOddsHidden", -- éteinte aussi dans le DEV ; avant : absente du tableau : X du fichier = false, variante Dev éteinte
				"SeenEdgeSignal", -- éteinte aussi dans le DEV ; avant : tableau : choix vide, V0 du chef : éteinte (la valeur PROD du fichier)
				"ShopDefenseMark", -- EXCLUE par Cantin : Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard) (éteinte aussi dans le DEV)
				"GlassHealthBar", -- EXCLUE par Cantin : Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard) (éteinte aussi dans le DEV)
				"TutorialSkipInStudio", -- EXCLUE par Cantin : Cantin 10/12 : « non, tu le remets en V1 candidate parce que le V1 candidate doit représenter tout ce qui se passe pour la prod » (éteinte aussi dans le DEV)
				"Lockpick", -- EXCLUE par Cantin : Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod » (éteinte aussi dans le DEV)
				"LockpickOnOpen", -- EXCLUE par Cantin : Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod » (éteinte aussi dans le DEV)
				"NightRoutes", -- EXCLUE par Cantin : Cantin 11/12 : « En V1 candidate, retire les vigiles de nuit » (éteinte aussi dans le DEV)
				"NightGuards", -- EXCLUE par Cantin : Cantin 11/12 : « En V1 candidate, retire les vigiles de nuit » (éteinte aussi dans le DEV)
				"Potions", -- EXCLUE par Cantin : Cantin 10/12 : « lance tout » (potions retirées de la V1 et de la PROD, réponse de Clément L-738 : « Potion retiré du v1 ») (éteinte aussi dans le DEV)
				"Zone7", -- éteinte aussi dans le DEV ; avant : absente du tableau : X du fichier = false, variante Dev éteinte
				"AdminAllowedExact", -- éteinte aussi dans le DEV ; avant : absente du tableau : X du fichier = false, variante Dev éteinte
				"InvisibleBoost", -- EXCLUE par Cantin : Cantin 14/12 : « pour cette tâche-là, on va pas la sortir maintenant en prod. Tu la mets en réserve aux prochaines mises à jour » (éteinte aussi dans le DEV)
				"TutorialV4Marks", -- éteinte aussi dans le DEV ; avant : absente du tableau : X du fichier = false, variante Dev éteinte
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
		{ Switch = "RebirthBT", Source = "Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod »", Note = "renaissance : pour une prochaine mise à jour" },
		{ Switch = "AdminForceUnbox", Source = "Cantin 10/12 : « le V1 candidate doit représenter tout ce qui se passe pour la prod »", Note = "commande d'admin du DEV (ForceNextUnbox, a527, pour une vidéo) : absente de la PROD, donc éteinte dans la candidate" },
		{ Switch = "RebirthKeepAll", Source = "Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod »", Note = "renaissance : pour une prochaine mise à jour" },
		{ Switch = "RebirthCashWarning", Source = "Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod »", Note = "renaissance : pour une prochaine mise à jour" },
		{ Switch = "TrainingTierPicker", Source = "Cantin 11/12 : « En V1 candidate, tu vas retirer dans le Robux Shop tous les all tiers […] c'est vraiment pas beau. On les mettra plus tard »", Note = "vue « View all tiers » de la boutique Robux : plus tard" },
		{ Switch = "ShopDefenseMark", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		{ Switch = "GlassHealthBar", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		{ Switch = "TutorialSkipInStudio", Source = "Cantin 10/12 : « non, tu le remets en V1 candidate parce que le V1 candidate doit représenter tout ce qui se passe pour la prod »", Note = "aide de Studio du DEV (06/12) : dans une séance candidate, un profil neuf a le tuto comme en PROD" },
		{ Switch = "Lockpick", Source = "Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod »", Note = "test d\\x27habileté (crochetage) : pour une prochaine mise à jour" },
		{ Switch = "LockpickOnOpen", Source = "Cantin 10/12 : « il faut retirer tout ce qu'il y a en rapport avec la renaissance, ainsi que le test d'habileté lorsque l'on ouvre un colis […] ça sera pour une prochaine mise à jour, mais on l'enlève en V1 candidate ainsi qu'en prod »", Note = "test d\\x27habileté (crochetage) : pour une prochaine mise à jour" },
		{ Switch = "NightRoutes", Source = "Cantin 11/12 : « En V1 candidate, retire les vigiles de nuit »", Note = "rondes des vigiles de nuit : sans effet tant que NightGuards est coupé" },
		{ Switch = "NightGuards", Source = "Cantin 11/12 : « En V1 candidate, retire les vigiles de nuit »", Note = "vigiles de nuit retirés en attendant de les refaire" },
		{ Switch = "Potions", Source = "Cantin 10/12 : « lance tout » (potions retirées de la V1 et de la PROD, réponse de Clément L-738 : « Potion retiré du v1 »)", Note = "potions, inventaire des potions, tuiles PotionLuck et PotionTime : gardés dans le DEV" },
		{ Switch = "InvisibleBoost", Source = "Cantin 14/12 : « pour cette tâche-là, on va pas la sortir maintenant en prod. Tu la mets en réserve aux prochaines mises à jour »", Note = "Invisible (L-832) : carte de l onglet Boosts, invisible aux joueurs et aux vigiles sans objet ; codé, éteint partout (Réserve)" },
	} :: { Excluded },
	-- Outils de test (statut « outil ») : Value = la valeur du profil ; Dev = allumé dans le DEV. À exclure par Cantin s'il le veut.
	Tools = {
		{ Switch = "V1CandidatePurchases", Value = "non", Dev = false, Source = "chef code et Cantin 07/12 ; Config/ProductIds", Note = "RAISON TECHNIQUE : soupape de séance, pas une fonction du jeu (true partout dans le fichier = comme avant) ; dans le profil elle coupe les vrais achats ; achats Robux pendant une séance candidate : dans Studio, PERMIS (achats de test : aucun Robux pris, ProcessReceipt appelé ; Cantin 07/12 : « on peut tester les achats sans vraiment acheter ») ; dans le DEV publié, V0 coupés (comme sur le jeu TEST : la boutique s'ouvre avec les offres du jour J, chaque carte dit « Not available in test », aucune fenêtre d'achat, aucun reçu accordé), à permettre seulement sur décision explicite de Cantin (clé Feature_V1CandidatePurchases = true du jeu DEV) ; un client du DEV publié qui n'a pas encore reçu l'état du serveur n'ouvre aucun achat" },
	} :: { Tool },
	-- Fonctions que l'ancienne règle éteignait (« non » du tableau, V0 du chef, absente du tableau) et que la règle du 10/12
	-- allume, parce qu'elles sont allumées dans le DEV : à exclure par Cantin s'il ne les veut pas.
	WasOff = {
		{ Switch = "ShopGlassThrow", Was = "tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard »" },
		{ Switch = "EquipBestOrder", Was = "tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard »" },
		{ Switch = "DisplayRaritySize", Was = "tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard »" },
		{ Switch = "BiggerTrophies", Was = "tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard »" },
		{ Switch = "RaritySizeEverywhere", Was = "tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard »" },
		{ Switch = "RarestFloat", Was = "tableau : non, « Clément 07/12 : boutique du joueur et défense plus tard »" },
		{ Switch = "TrainingX4", Was = "tableau : non, « Clément 07/12 : le ×2 Training n'existe pas, on retire ; remplacé par les paliers TrainingTiers (L-634) »" },
		{ Switch = "WeeklyNoPrivate", Was = "ouverte : plan 3.2 et 3.6 question 10 ; tableau : oui, « classements justes »" },
		{ Switch = "ShopLockGate", Was = "tableau : non, « Clément 07/12 : défense plus tard (L-606) »" },
		{ Switch = "StoreReqSigns", Was = "tableau : non, « Cantin : enlever ces panneaux (05/12) »" },
		{ Switch = "LockTimeLeft", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TrailShopOneTab", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "LeaderboardTop100", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "CashPadPitchRamp", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "GuardStoreSpeedMatch", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "RevealOnCrate", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "ShopAttackerMark", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "ShopDefenseFling", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "LockBrokenDoor", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "QuitAnalytics", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialSafe", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "BatGlassHint", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialNoPaidOffers", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialTrainCheer", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialSmashHint", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialPlaceGuide", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "NightWallClientSync", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "ArmoredVanSpawnFix", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "IndexToolRefresh", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "RagdollStateFix", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "InventoryStateResend", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialDefendAllowed", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "QuestClaimRetry", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "GroupGiftClaimCache", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "AnnounceResubscribe", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialStep7Guide", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialStoreClosedSkip", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "VehicleBoxZoneRarity", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "HeistGreedyFix", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "UnboxFullInventoryGuard", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "LeaderboardIncomeNow", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "GiftZoneFromHeist", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "LuckRushEffect", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "StowSaveNow", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "PaidEffectKept", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "CarryNeverLost", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "ShopLockNoReentry", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "FallSafetyNet", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "CollectCashFlyOff", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "WheelRewardsCloseOnLeave", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "GroupGiftItem", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "FeedbackKind", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "EventPillsV4", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "OffersUnderDisplay", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TreadmillZoneEnter", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "UnboxCinemaV2", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "GiftZoneVanWeekly", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "PlotSignRemoved", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "InventoryFullAlert", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialBatOutro", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialNoSkip", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "StoreInfoFar", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "DecorNoCollide", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialTelemetry", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialNightRescue", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialV4", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialTrain5", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialBatLater", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialSpawnSafe", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "Zone2Easy", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialGuardNoCatch", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "VeilMaskFix", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "FreeGiftSteps", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "RewardsIcons", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "WindowHPOnGlass", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "WindowGlintsHide", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "StoreReqSignGround", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "CrateHoverPlaced", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "VanCountdown", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "StarterPackToolCheck", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "SpeedAddSafe", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "ShortCorridor", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "ChaseSprintRestore", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "VanRouteEnd", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "VanGaugeDecimals", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "VanTooWeak", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "FeedbackPromptStreaming", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "UpgradesBestTag", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "FavoriteNativeOnly", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "FortuneVaultBreak", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "UnboxChestV5", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "CrateEachReveal", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TheftAlertV4", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "AdminAnnounceBig", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "LikePopupButtons", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "ChanceHeadingTitles", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "TutorialSecondBoxLuck", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "FortuneVaultLootMix", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "ShopLockFloorButton", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "LockPlusFive", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "BubbleSevenPaid", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "StealHoldLonger", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "GuardDropForever", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "Zone1WindowHP5", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "FreeGiftAutoOpen", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
		{ Switch = "ShopLikes", Was = "absente du tableau : X du fichier = false, variante Dev éteinte" },
	} :: { WasOff },
	-- Fonctions éteintes dans le DEV mais allumées dans le profil sur décision de Cantin (ligne « oui » des exceptions).
	BeyondDev = {
	} :: { BeyondDev },
	-- Valeurs qui ne viennent pas de la seule règle : ajout, exception, condition, décision ouverte, exclusion, outil.
	Notes = {
		Traps = { Status = "exclu", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		NewTraps = { Status = "exclu", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		CameraRadar = { Status = "exclu", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		Cameras = { Status = "exclu", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
		ShopDefenseMark = { Status = "exclu", Source = "Cantin 10/12 : « la défense de la boutique, je suis d'accord avec lui » (Clément 07/12 : boutique du joueur et défense plus tard)", Note = "défense de la boutique : après la V1" },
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
		NightTeleportHome = { Status = "ajout", Source = "Cantin 11/12 : « quand la nuit est là, tu vas faire téléporter tout le monde à leur magasin […] cette option-là, elle est valable juste parce qu'on attend de refaire bien les vigiles de nuit »", Note = "provisoire : à la tombée de la nuit, tout joueur hors zone safe rentre à sa boutique (vigiles de nuit retirés)" },
		ChaseRamp = { Status = "ouverte", Source = "plan 2 et 3.6 question 2", Note = "rampe en zones 3 et 6 seulement (Config/Chase) : la sortie telle quelle convient-elle ? V0 oui" },
		WeightAllBoxes = { Status = "ouverte", Source = "plan 3.2 et 3.6 question 3", Note = "revenu des objets offerts selon leur poids (en moyenne ×11,6) : à confirmer par Cantin après T-606 ; V0 oui" },
		ChaseOnTake = { Status = "ouverte", Source = "plan 3.2 et 3.6 question 11", Note = "annule la « discrétion » voulue par Clément le 05/12 (le vigile part à chaque prise) ; V0 garder, informer Clément" },
		GuardFlashlight = { Status = "ouverte", Source = "plan 3.2 et 3.6 question 12", Note = "attend le modèle de lampe de Clément (L-623) ; allumée dans la candidate avec la version grise du code pour la valider ; à la sortie : V0 attendre sa livraison" },
		GuardLightCone = { Status = "ouverte", Source = "plan 3.2 et 3.6 question 12", Note = "attend le design du cône de Clément (L-624, L-628) ; allumée dans la candidate avec la version grise du code pour la valider ; à la sortie : V0 attendre sa livraison" },
		FullSpeedStick = { Status = "condition", Source = "plan 4.4", Note = "aucun test écrit : à écrire et à jouer avant de l'allumer en PROD (règle C2)" },
		HeldItemLevel = { Status = "condition", Source = "plan 4.4", Note = "aucun test écrit : à écrire et à jouer avant de l'allumer en PROD (règle C2)" },
		InvisibleBoost = { Status = "exclu", Source = "Cantin 14/12 : « pour cette tâche-là, on va pas la sortir maintenant en prod. Tu la mets en réserve aux prochaines mises à jour »", Note = "Invisible (L-832) : carte de l onglet Boosts, invisible aux joueurs et aux vigiles sans objet ; codé, éteint partout (Réserve)" },
	} :: { [string]: Note },
	-- Décisions ouvertes : V0 = la valeur du profil (Switch vide : décision sans interrupteur).
	Open = {
		{ Switch = "GuardConeEdgeFix", V0 = "oui", Source = "Cantin 07/12 ; plan 3.5 ; test T-608", Text = "bout du cône et seuil du magasin ; dans la candidate, verdict de Cantin attendu en Play" },
		{ Switch = "NoIntactDoorEject", V0 = "oui", Source = "plan 3.3 et 3.6 question 4", Text = "tableau : non (Clément, « Cantin peut le garder ») ; correctif : plus de sortie forcée d'une boutique à la porte intacte ; V0 oui" },
		{ Switch = "ShopInsideBackWall", V0 = "oui", Source = "plan 3.3 et 3.6 question 4", Text = "tableau : non (Clément, « Cantin peut le garder ») ; correctif : plus de vol à travers le mur du fond ; V0 oui" },
		{ Switch = "WeeklyNoPrivate", V0 = "oui", Source = "plan 3.2 et 3.6 question 10", Text = "tableau : oui ; son test T-361 se joue en PROD, serveurs privés ouverts : impossible avant la sortie ; V0 éteinte, serveurs privés fermés [règle du 10/12 : allumée, comme dans le DEV ; l'ancienne V0 « non » ne suffit plus à l'éteindre : à exclure par Cantin s'il ne la veut pas]" },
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
	NotInTable = {"ChaseResumeCalm", "GuardReturnThroughShutter", "CatchThrowForward", "ChaseCatchHoldFix", "ChaseToSafeLine", "PassersbyZ2", "PasserbyShoutOnBreak", "DepositInsideOnly", "ItemsChristmasSpace", "ItemsPrehistoGreece", "BubbleSounds", "TreadmillSoundCalm", "TreadmillPopsScatter", "ChaseMusicOnSpotted", "TrapSlipSound", "ServerLuckKeep", "ServerLuckStairs", "ServerLuckHideNext", "UnboxRollOdds", "UnboxOddsCountUp", "UnboxRevealGrow", "UnboxOpenSequence", "UnboxAisleCamera", "UnboxHideShelves", "Luck3OnHold", "SkillTreeBonusText", "SkillTreeV2", "SkillTreeReadable", "DoorBreaker", "RagdollCap", "ToolIdleOwnPoses", "OpenNowShopHidden", "CarryWeightLabel", "BoxPerZone", "AdminProdSafety", "AdminWorldEventsOnline", "TreadmillTierButton", "ChanceDetailsView", "LuckOddsHidden", "DailyJ2J7", "Playtime7", "StealthZoneDim", "ChaseOnStoreExit", "GuardConeInstantRed", "ShopLockButton", "ShopLock", "ShutterFallbackLook", "WindowHPScale", "PlotHPBarBig", "TutorialArrowModel", "TutorialArrowsCleanup", "DisplayedRemoveHidden", "DisplayBestFloor", "LockpickSkin", "RemoteGuards", "NightFreezeFix", "BigMoneySafe", "ShutdownCashSafe", "SilentFailFix", "Trails21", "StoreSpeedCap", "StoreSpeedEase", "WitnessPasserby", "WitnessFallback", "StealSaveVictimFirst", "ThiefHitByAnyone", "WheelUpright", "WheelRealSpin", "CosmeticRobuxBuy", "AutoCollectPopHud", "AutoCollectEvery", "NextZoneCountdown", "PlaceOnUpperFloor", "PlaceRayIgnoreShell", "CorridorSpeedScale", "HeistUiSafeHide", "PlayerTitles", "PromiseFixes", "BigItemPrompt", "CameraZoomOut", "FeedbackBox", "GroupJoinGift", "DailyJ2OGTitle", "AdminAbuse", "AdminAnnounce", "RefusedHitNoFx", "ShopGlassExitThrough", "BoostButtonReadyOnly", "ShopGlassRebuildWithInside", "TreadmillGoalBoard", "StoreReqSignFlat", "Zone7", "UnboxCamera", "GroupGiftClaim", "BubblesPaid", "FirstHeistEvent", "ToolBoughtEvent", "GuardBlindDuringUnbox", "CashTiers", "SpeedPacks", "VIPPass", "LockTimeLeft", "TrailShopOneTab", "LeaderboardTop100", "CashPadPitchRamp", "TreadmillGainSoundOff", "PlaytimeFixedItem", "PlaytimePolish", "GuardStoreSpeedMatch", "RevealOnCrate", "AdminTargetBoosts", "AdminAbuseThemes", "LockNoCooldown", "ShopAttackerMark", "ShopDefenseFling", "LockBrokenDoor", "UpgradesList", "QuitAnalytics", "OutlineDecorFix", "TutorialSafe", "BatGlassHint", "TutorialNoPaidOffers", "TutorialTrainCheer", "TutorialSmashHint", "TutorialPlaceGuide", "SleepGuardsBoost", "NightWallClientSync", "ArmoredVanSpawnFix", "AdminEventGuards", "IndexToolRefresh", "RagdollStateFix", "InventoryStateResend", "TutorialDefendAllowed", "QuestClaimRetry", "GroupGiftClaimCache", "AnnounceResubscribe", "AdminDenyLogThrottle", "AdminFeatureLog", "AdminAllowedExact", "TutorialStep7Guide", "TutorialStoreClosedSkip", "PaidBubbleKeep", "VehicleBoxZoneRarity", "ServerLuckPolicyServer", "GrantEffectLast", "SpeedPackMessageFix", "HeistGreedyFix", "UnboxFullInventoryGuard", "LeaderboardIncomeNow", "GiftZoneFromHeist", "AdminEventCleanup", "LuckRushEffect", "FreeBubbleWaitsPaid", "StowSaveNow", "Luck3Stack", "PaidEffectKept", "RewardIncomeNoTemp", "BubbleNoneDuringBoost", "CarryNeverLost", "ShopLockNoReentry", "FallSafetyNet", "CollectCashFlyOff", "WheelRewardsCloseOnLeave", "GroupGiftItem", "FeedbackKind", "EventPillsV4", "OffersUnderDisplay", "TreadmillZoneEnter", "UnboxCinemaV2", "GiftZoneVanWeekly", "AdminPanelV5", "PlotSignRemoved", "InventoryFullAlert", "TutorialBatOutro", "TutorialNoSkip", "StoreInfoFar", "DecorNoCollide", "TutorialTelemetry", "TutorialNightRescue", "TutorialV4", "TutorialTrain5", "TutorialBatLater", "TutorialSpawnSafe", "Zone2Easy", "TutorialGuardNoCatch", "VeilMaskFix", "RewardsUnboxTidy", "AdminL880", "ChanceDropScreen", "FreeGiftSteps", "RewardsIcons", "RobuxTierCards", "WindowHPOnGlass", "WindowGlintsHide", "StoreReqSignGround", "CrateHoverPlaced", "VanCountdown", "StarterPackToolCheck", "SpeedAddSafe", "ShortCorridor", "ChaseSprintRestore", "TutorialV4Marks", "AdminScopeRows", "AdminLogTab", "AdminMailTab", "AdminAbusePresets", "AdminSwitchesTab", "VanRouteEnd", "VanGaugeDecimals", "VanTooWeak", "FeedbackPromptStreaming", "UpgradesBestTag", "FavoriteNativeOnly", "FortuneVaultBreak", "UnboxChestV5", "CrateEachReveal", "TheftAlertV4", "AdminAnnounceBig", "LikePopupButtons", "ChanceHeadingTitles", "TutorialSecondBoxLuck", "FortuneVaultLootMix", "ShopLockFloorButton", "LockPlusFive", "BubbleSevenPaid", "StealHoldLonger", "GuardDropForever", "Zone1WindowHP5", "FreeGiftAutoOpen", "ShopLikes"} :: { string },
	-- Fonctions du tableau sans choix à faire (déjà allumées en PROD), rangées par la règle.
	Untouched = {
		"RobuxShopPreview",
		"Index",
		"NightCycle",
		"AntiCheat",
		"TruckEvent",
		"Settings",
		"ChaseIntercept",
		"ChaseStopCatch",
		"ChaseCloseIntercept",
		"ChaseFaceThief",
		"ChaseCloseSmooth",
		"GuardReturnSmooth",
		"GuardSignsV2",
		"GuardRunUnstick",
		"GuardStoreExitStop",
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
		"VanHitSound",
		"WeeklyLeaderboards",
		"Analytics",
		"FittingRoomOffInTest",
		"Gamepad",
		"SafeZoneSpeed",
		"DenounceRecover",
		"TreadmillRhythm",
		"UnboxSmokeClear",
		"UnboxHideOthers",
		"LeaderboardHideDevs",
		"AurasRemoved",
		"GuardNoticeTrot2x",
		"GuardLostSearch",
		"GuardStoreCatch",
		"GuardStateReadable",
		"SoundPass",
	} :: { string },
	Counts = {
		TableRows = 220,
		TableYes = 146,
		TableNo = 24,
		TableOpen = 0,
		TableBlank = 50,
		On = 423,
		Off = 36,
		DevOn = 424, -- fonctions allumées dans le DEV (X ou XDev) le jour de la génération
		Excluded = 22,
		Tools = 1,
		WasOff = 106,
		BeyondDev = 0,
		Switches = 879, -- lignes de Config/Features le jour de la génération
		Functions = 459, -- une paire X / XDev compte pour une fonction
	},
}

export type LaunchProfile = typeof(LaunchProfile)

return DeepFreeze(LaunchProfile)
