--!strict
-- GÉNÉRÉ par tools/ironix/profil-lancement.pl : ne jamais le modifier à la main. Pour le changer : le tableau
-- docs/claude/liste-lancement.md ou tools/ironix/profil-lancement.exceptions.tsv, puis relancer le script.
--
-- Profil de fonctions « V1Candidate » (Cantin, 07/12) : la configuration prévue pour la sortie de la V1, jouable sur le
-- jeu DEV pour une séance de validation sans toucher au DEV habituel. Choix du profil et règles : Config/LaunchMode ;
-- logique : Shared/LaunchProfile (branchée dans Shared/LiveFeatures, avant toute lecture de Config/Features) ; rapport
-- de démarrage : LaunchProfileService (serveur) et LaunchProfileController (client), lignes « [V1Candidate] ».
-- Règle : une fonction de On a X = true, une fonction de Off a X = false, et TOUTE variante XDev de Config/Features
-- est lue false : le DEV lit ce que la PROD lirait. Une fonction absente des deux listes garde le X du fichier.

local DeepFreeze = require(script.Parent.DeepFreeze)

export type Note = { Status: string, Source: string, Note: string }
export type OpenDecision = { Switch: string, V0: string, Source: string, Text: string }
export type Profile = { On: { string }, Off: { string } }

local LaunchProfile = {
	GeneratedAt = "2026-12-10",
	Source = {
		Table = "docs/claude/liste-lancement.md",
		TableCommit = "10472808",
		Exceptions = "tools/ironix/profil-lancement.exceptions.tsv",
		Plan = "docs/claude/plan-de-sortie.md",
		BaseCommit = "5643df13", -- commit sur lequel le script a tourné (le module est dans le suivant)
	},
	-- Empreinte du contenu des profils (FNV-1a 32 bits), recalculée en jeu : un module retouché à la main se voit.
	Fingerprint = "d59169e5",
	Profiles = {
		V1Candidate = {
			-- Fonctions allumées (150).
			On = {
				"RobuxShop", -- condition : Cantin 07/12 ; plan 3.2 ; tableau : oui
				"RobuxCrate", -- condition : Cantin 07/12 ; plan 3.2 ; tableau : oui
				"ShopTabHitFix", -- tableau : oui
				"Rebirth", -- tableau : oui
				"ChaseV3", -- tableau : oui
				"ChaseContactReach", -- tableau : oui
				"ChaseRamp", -- ouverte : plan 2 et 3.6 question 2 ; tableau : oui
				"ChaseCloseFactor", -- tableau : oui
				"WitnessGhost", -- tableau : oui
				"Passersby", -- tableau : oui
				"FullSpeedStick", -- condition : plan 4.4 ; tableau : oui
				"PadClientText", -- tableau : oui
				"GuardGaitThrottle", -- tableau : oui
				"OwnerInventoryState", -- tableau : oui
				"WindowHPNear", -- tableau : oui
				"TrainTapSkip", -- tableau : oui
				"BotWalk", -- tableau : oui
				"MutationTextureTint", -- tableau : oui
				"ArmoredVanBurst", -- tableau : oui
				"ArmoredVanV2", -- tableau : oui
				"VanClientMotion", -- tableau : oui
				"VanBillboardDistance", -- tableau : oui
				"NightWallClientMotion", -- tableau : oui
				"ShutterClientMotion", -- tableau : oui
				"LoadingReal", -- tableau : oui
				"NoIntactDoorEject", -- ouverte : plan 3.3 et 3.6 question 4 ; tableau : non
				"ShopInsideBackWall", -- ouverte : plan 3.3 et 3.6 question 4 ; tableau : non
				"ShopBackPieceOffset", -- tableau : oui
				"ItemsV3", -- tableau : oui
				"SkillOfflineTime", -- tableau : oui
				"BdOutlines", -- tableau : oui
				"BdOutlinesHub", -- tableau : oui
				"BdOutlinesRarest", -- tableau : oui
				"StolenOutlineVictimOnly", -- tableau : oui
				"HeistTension", -- tableau : oui
				"StealMusic", -- tableau : oui
				"TreadmillGainPops", -- tableau : oui
				"PadPredict", -- tableau : oui
				"InventoryScreen", -- tableau : oui
				"SecuredFireworks", -- tableau : oui
				"AuraCarryMode", -- tableau : oui
				"SecuredCardV2", -- tableau : oui
				"SafeLineFlash", -- tableau : oui
				"CrossServerAnnounce", -- tableau : oui
				"ValueAnnounce", -- tableau : oui
				"SkillBoxLuck", -- tableau : oui
				"ServerLuck", -- condition : Cantin 07/12 ; plan 3.2 ; tableau : oui
				"UnboxBoxClimb", -- condition : plan 3.2 ; tableau : oui
				"UnboxLuckClimb", -- tableau : oui
				"UnboxClimbMatchesItem", -- tableau : oui
				"UnboxHitLuck", -- tableau : oui
				"LuckTiers", -- tableau : oui
				"RarityVeil", -- tableau : oui
				"UnboxCounterV2", -- tableau : oui
				"UnboxV5", -- tableau : oui
				"UnboxCounterSteps", -- tableau : oui
				"UnboxItemRoll", -- tableau : oui
				"BoxFitsItem", -- tableau : oui
				"EconomyBT", -- tableau : oui
				"RebirthBT", -- tableau : oui
				"LuckModelV2", -- tableau : oui
				"Luck3OnHold", -- ouverte : Cantin 07/12 ; plan 3.2 et 3.6 question 6 ; absente du tableau
				"WeightIncomeV2", -- tableau : oui
				"WeightTail", -- tableau : oui
				"HugeWeightSize", -- tableau : oui
				"WeightAllBoxes", -- ouverte : plan 3.2 et 3.6 question 3 ; tableau : oui
				"LuckAdditive", -- tableau : oui
				"ZoneBoxEverywhere", -- tableau : oui
				"UnboxSpacingV2", -- tableau : oui
				"RevealSpotOutside", -- tableau : oui
				"UnboxToolGrip", -- tableau : oui
				"ExtraStandsGate", -- tableau : oui
				"PanelFocus", -- tableau : oui
				"BatFreePvP", -- tableau : oui
				"BatReachV2", -- tableau : oui
				"HudTouchRails", -- tableau : oui
				"EventBannerResync", -- tableau : oui
				"TreadmillSignShown", -- tableau : oui
				"OwnerSolidWalls", -- tableau : oui
				"RewardsClaimedGrey", -- tableau : oui
				"SkillTreePhoneZoom", -- tableau : oui
				"GuardScale", -- tableau : oui
				"GuardDayPatrol", -- tableau : oui
				"GuardCatchRagdoll", -- tableau : oui
				"GuardCatchRagdollOnly", -- tableau : oui
				"CatchThrowV2", -- tableau : oui
				"StrikeFeel", -- tableau : oui
				"HitVariants", -- tableau : oui
				"ToolIdle", -- tableau : oui
				"MovingKickSwap", -- tableau : oui
				"WeaponsV2", -- tableau : oui
				"NoHitWhenCaught", -- tableau : oui
				"OneWindowAtATime", -- tableau : oui
				"OpenNowOnLocked", -- tableau : oui
				"DawnBoxAnnounce", -- tableau : oui
				"ShopInfoSafeZone", -- tableau : oui
				"ServerWinSound", -- tableau : oui
				"HeldIncomeAll", -- tableau : oui
				"HeldItemLevel", -- condition : plan 4.4 ; tableau : oui
				"HeldItemHandGrip", -- tableau : oui
				"GainFlyToCounter", -- tableau : oui
				"DisplayPlaceMoment", -- tableau : oui
				"BoxZoneTag", -- tableau : oui
				"AdminForceUnbox", -- tableau : oui
				"TreadmillCasino", -- tableau : oui
				"ZoneLuckScale", -- tableau : oui
				"AntiTheftTag", -- tableau : oui
				"OwnSignsOnly", -- tableau : oui
				"SignAtUpgrade", -- tableau : oui
				"ExclusiveShowcase", -- condition : plan 3.2 ; tableau : oui
				"RewardsRealGain", -- tableau : oui
				"GrabRefusedStop", -- tableau : oui
				"WheelStoreReveal", -- tableau : oui
				"GiftStoreReveal", -- tableau : oui
				"RevealCardV2", -- tableau : oui
				"RebirthKeepAll", -- tableau : oui
				"RebirthCashWarning", -- ajout : Cantin 08/12 ; RebirthController ; absente du tableau
				"TrainingTiers", -- tableau : oui
				"TrainingTierPicker", -- tableau : oui
				"RobuxPriceStrict", -- tableau : oui
				"RewardsV2", -- tableau : oui
				"GuardThroughShutter", -- tableau : oui
				"SingleChaser", -- tableau : oui
				"PvPChaseFeel", -- tableau : oui
				"GiftPreview", -- tableau : oui
				"RetryAfterCatch", -- tableau : oui
				"HeistSecuredEvent", -- tableau : oui
				"HeistZoneReference", -- tableau : oui
				"TreadmillLock", -- tableau : oui
				"GuardAlert", -- tableau : oui
				"StoreStealth", -- tableau : oui
				"StoreNoLateEntry", -- tableau : oui
				"StealthLightOnCarry", -- tableau : oui
				"ClientCosmetics", -- tableau : oui
				"GuardFlashlight", -- ouverte : plan 3.2 et 3.6 question 12 ; tableau : oui
				"GuardLightCone", -- ouverte : plan 3.2 et 3.6 question 12 ; tableau : oui
				"ClientMarkerSounds", -- tableau : oui
				"GuardPatrolSmooth", -- tableau : oui
				"GuardNavV2", -- tableau : oui
				"SettingsFix", -- tableau : oui
				"ChaseOnTake", -- ouverte : plan 3.2 et 3.6 question 11 ; tableau : oui
				"HeistNoTimer", -- tableau : oui
				"ShelfSight", -- tableau : oui
				"GuardInspect", -- tableau : oui
				"GuardConeMatch", -- tableau : oui
				"GuardConeEdgeFix", -- ouverte : Cantin 07/12 ; plan 3.5 ; test T-608 ; absente du tableau
				"GuardNoticeTrot", -- tableau : oui
				"TutorialV2", -- tableau : oui
				"TutorialV3", -- tableau : oui
				"TruckBoxZoneLuck", -- tableau : oui
			},
			-- Fonctions éteintes (45).
			Off = {
				"ChaseIntercept", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"ChaseStopCatch", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"ChaseCloseIntercept", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"ChaseFaceThief", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"ChaseCloseSmooth", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"GuardReturnSmooth", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"GuardSignsV2", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"GuardRunUnstick", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"GuardStoreExitStop", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"Traps", -- tableau : non
				"NewTraps", -- tableau : non
				"PlayerCollision", -- tableau : non
				"VanHitSound", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"ArmoredVanBanner", -- tableau : non
				"NightRefillSpread", -- tableau : non
				"Bodyguards", -- tableau : non
				"DoorGuard", -- tableau : non
				"CameraRadar", -- tableau : non
				"Cameras", -- tableau : non
				"ShopGlassThrow", -- tableau : non
				"TreadmillRhythm", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"EquipBestOrder", -- tableau : non
				"UnboxSilhouettesPrevZone", -- tableau : non
				"UnboxSmokeClear", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"UnboxHideOthers", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"V1CandidatePurchases", -- ouverte : chef code et Cantin 07/12 ; Config/ProductIds ; absente du tableau
				"DisplayRaritySize", -- tableau : non
				"BiggerTrophies", -- tableau : non
				"RaritySizeEverywhere", -- tableau : non
				"RarestFloat", -- tableau : non
				"TrainingX4", -- tableau : non
				"WeeklyNoPrivate", -- ouverte : plan 3.2 et 3.6 question 10 ; tableau : oui
				"AurasRemoved", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"GuardNoticeTrot2x", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"GuardLostSearch", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"GuardStoreCatch", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"GuardStateReadable", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"SeenEdgeSignal", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"ShopDefenseMark", -- tableau : non
				"ShopLockGate", -- tableau : non
				"GlassHealthBar", -- tableau : non
				"Lockpick", -- tableau : non
				"LockpickOnOpen", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
				"StoreReqSigns", -- tableau : non
				"SoundPass", -- tableau : choix vide (V0 : éteinte, la valeur PROD du fichier)
			},
		},
	} :: { [string]: Profile },
	-- Valeurs qui ne viennent pas du seul tableau : ajout, exception, condition ou décision ouverte.
	Notes = {
		GuardConeEdgeFix = { Status = "ouverte", Source = "Cantin 07/12 ; plan 3.5 ; test T-608", Note = "bout du cône et seuil du magasin ; dans la candidate, verdict de Cantin attendu en Play" },
		NoIntactDoorEject = { Status = "ouverte", Source = "plan 3.3 et 3.6 question 4", Note = "tableau : non (Clément, « Cantin peut le garder ») ; correctif : plus de sortie forcée d'une boutique à la porte intacte ; V0 oui" },
		ShopInsideBackWall = { Status = "ouverte", Source = "plan 3.3 et 3.6 question 4", Note = "tableau : non (Clément, « Cantin peut le garder ») ; correctif : plus de vol à travers le mur du fond ; V0 oui" },
		WeeklyNoPrivate = { Status = "ouverte", Source = "plan 3.2 et 3.6 question 10", Note = "tableau : oui ; son test T-361 se joue en PROD, serveurs privés ouverts : impossible avant la sortie ; V0 éteinte, serveurs privés fermés" },
		RobuxShop = { Status = "condition", Source = "Cantin 07/12 ; plan 3.2", Note = "interface ouverte avec les offres du jour J ; dans Studio les achats sont des achats de test (permis, aucun Robux pris) ; dans le DEV publié aucun achat n'aboutit tant que V1CandidatePurchases reste coupé" },
		V1CandidatePurchases = { Status = "ouverte", Source = "chef code et Cantin 07/12 ; Config/ProductIds", Note = "achats Robux pendant une séance candidate : dans Studio, PERMIS (achats de test : aucun Robux pris, ProcessReceipt appelé ; Cantin 07/12 : « on peut tester les achats sans vraiment acheter ») ; dans le DEV publié, V0 coupés (comme sur le jeu TEST : la boutique s'ouvre avec les offres du jour J, chaque carte dit « Not available in test », aucune fenêtre d'achat, aucun reçu accordé), à permettre seulement sur décision explicite de Cantin (clé Feature_V1CandidatePurchases = true du jeu DEV) ; un client du DEV publié qui n'a pas encore reçu l'état du serveur n'ouvre aucun achat" },
		RobuxCrate = { Status = "condition", Source = "Cantin 07/12 ; plan 3.2", Note = "caisse exclusive visible, « Soon » tant que ses produits manquent (Crate1, Crate3, Crate10 à l'Id 0)" },
		ServerLuck = { Status = "condition", Source = "Cantin 07/12 ; plan 3.2", Note = "Server Luck visible, « Soon » tant que ses produits manquent (ServerLuck2, 4 et 8 à l'Id 0)" },
		UnboxBoxClimb = { Status = "condition", Source = "plan 3.2", Note = "ne sert qu'à la caisse exclusive : suit RobuxCrate" },
		ExclusiveShowcase = { Status = "condition", Source = "plan 3.2", Note = "socle de la caisse exclusive du hub : suit RobuxCrate" },
		Luck3OnHold = { Status = "ouverte", Source = "Cantin 07/12 ; plan 3.2 et 3.6 question 6", Note = "×3 Luck en attente d'une décision explicite (objet payant au hasard, questionnaire de maturité) ; V0 : carte visible, « Soon », rien de vendu" },
		ChaseRamp = { Status = "ouverte", Source = "plan 2 et 3.6 question 2", Note = "rampe en zones 3 et 6 seulement (Config/Chase) : la sortie telle quelle convient-elle ? V0 oui" },
		WeightAllBoxes = { Status = "ouverte", Source = "plan 3.2 et 3.6 question 3", Note = "revenu des objets offerts selon leur poids (en moyenne ×11,6) : à confirmer par Cantin après T-606 ; V0 oui" },
		ChaseOnTake = { Status = "ouverte", Source = "plan 3.2 et 3.6 question 11", Note = "annule la « discrétion » voulue par Clément le 05/12 (le vigile part à chaque prise) ; V0 garder, informer Clément" },
		GuardFlashlight = { Status = "ouverte", Source = "plan 3.2 et 3.6 question 12", Note = "attend le modèle de lampe de Clément (L-623) ; allumée dans la candidate avec la version grise du code pour la valider ; à la sortie : V0 attendre sa livraison" },
		GuardLightCone = { Status = "ouverte", Source = "plan 3.2 et 3.6 question 12", Note = "attend le design du cône de Clément (L-624, L-628) ; allumée dans la candidate avec la version grise du code pour la valider ; à la sortie : V0 attendre sa livraison" },
		FullSpeedStick = { Status = "condition", Source = "plan 4.4", Note = "aucun test écrit : à écrire et à jouer avant de l'allumer en PROD (règle C2)" },
		HeldItemLevel = { Status = "condition", Source = "plan 4.4", Note = "aucun test écrit : à écrire et à jouer avant de l'allumer en PROD (règle C2)" },
		RebirthCashWarning = { Status = "ajout", Source = "Cantin 08/12 ; RebirthController", Note = "l écran de renaissance dit que tout l argent part et ce qui est gardé ; va avec RebirthKeepAll" },
	} :: { [string]: Note },
	-- Décisions ouvertes : la valeur du profil est une V0 (Switch vide : décision sans interrupteur).
	Open = {
		{ Switch = "ChaseRamp", V0 = "oui", Source = "plan 2 et 3.6 question 2", Text = "rampe en zones 3 et 6 seulement (Config/Chase) : la sortie telle quelle convient-elle ? V0 oui" },
		{ Switch = "ChaseIntercept", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "ChaseStopCatch", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "ChaseCloseIntercept", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "ChaseFaceThief", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "ChaseCloseSmooth", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "GuardReturnSmooth", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "GuardSignsV2", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "GuardRunUnstick", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "GuardStoreExitStop", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "VanHitSound", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "NoIntactDoorEject", V0 = "oui", Source = "plan 3.3 et 3.6 question 4", Text = "tableau : non (Clément, « Cantin peut le garder ») ; correctif : plus de sortie forcée d'une boutique à la porte intacte ; V0 oui" },
		{ Switch = "ShopInsideBackWall", V0 = "oui", Source = "plan 3.3 et 3.6 question 4", Text = "tableau : non (Clément, « Cantin peut le garder ») ; correctif : plus de vol à travers le mur du fond ; V0 oui" },
		{ Switch = "TreadmillRhythm", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "UnboxSmokeClear", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "UnboxHideOthers", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "Luck3OnHold", V0 = "oui", Source = "Cantin 07/12 ; plan 3.2 et 3.6 question 6", Text = "×3 Luck en attente d'une décision explicite (objet payant au hasard, questionnaire de maturité) ; V0 : carte visible, « Soon », rien de vendu" },
		{ Switch = "V1CandidatePurchases", V0 = "non", Source = "chef code et Cantin 07/12 ; Config/ProductIds", Text = "achats Robux pendant une séance candidate : dans Studio, PERMIS (achats de test : aucun Robux pris, ProcessReceipt appelé ; Cantin 07/12 : « on peut tester les achats sans vraiment acheter ») ; dans le DEV publié, V0 coupés (comme sur le jeu TEST : la boutique s'ouvre avec les offres du jour J, chaque carte dit « Not available in test », aucune fenêtre d'achat, aucun reçu accordé), à permettre seulement sur décision explicite de Cantin (clé Feature_V1CandidatePurchases = true du jeu DEV) ; un client du DEV publié qui n'a pas encore reçu l'état du serveur n'ouvre aucun achat" },
		{ Switch = "WeightAllBoxes", V0 = "oui", Source = "plan 3.2 et 3.6 question 3", Text = "revenu des objets offerts selon leur poids (en moyenne ×11,6) : à confirmer par Cantin après T-606 ; V0 oui" },
		{ Switch = "WeeklyNoPrivate", V0 = "non", Source = "plan 3.2 et 3.6 question 10", Text = "tableau : oui ; son test T-361 se joue en PROD, serveurs privés ouverts : impossible avant la sortie ; V0 éteinte, serveurs privés fermés" },
		{ Switch = "AurasRemoved", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "GuardFlashlight", V0 = "oui", Source = "plan 3.2 et 3.6 question 12", Text = "attend le modèle de lampe de Clément (L-623) ; allumée dans la candidate avec la version grise du code pour la valider ; à la sortie : V0 attendre sa livraison" },
		{ Switch = "GuardLightCone", V0 = "oui", Source = "plan 3.2 et 3.6 question 12", Text = "attend le design du cône de Clément (L-624, L-628) ; allumée dans la candidate avec la version grise du code pour la valider ; à la sortie : V0 attendre sa livraison" },
		{ Switch = "ChaseOnTake", V0 = "oui", Source = "plan 3.2 et 3.6 question 11", Text = "annule la « discrétion » voulue par Clément le 05/12 (le vigile part à chaque prise) ; V0 garder, informer Clément" },
		{ Switch = "GuardConeEdgeFix", V0 = "oui", Source = "Cantin 07/12 ; plan 3.5 ; test T-608", Text = "bout du cône et seuil du magasin ; dans la candidate, verdict de Cantin attendu en Play" },
		{ Switch = "GuardNoticeTrot2x", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "GuardLostSearch", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "GuardStoreCatch", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "GuardStateReadable", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "SeenEdgeSignal", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "LockpickOnOpen", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "SoundPass", V0 = "non", Source = "tableau", Text = "colonne « Au lancement ? » vide (ligne ajoutée, pas encore remplie) : V0 = éteinte, la valeur PROD du fichier" },
		{ Switch = "", V0 = "", Source = "Cantin 07/12 (« uniquement sur le DEV ») ; brief du chef (« DEV/TEST »)", Text = "jeux où le profil peut se charger : V0 le jeu DEV seul (Config/LaunchMode.Games) ; TEST et LAB l'ignorent" },
		{ Switch = "", V0 = "", Source = "Config/LaunchMode", Text = "en Studio sans attribut, la clé distante du jeu DEV s'applique aussi ; l'attribut « Dev » la bloque ; V0 ainsi" },
	} :: { OpenDecision },
	-- Lignes du tableau ou des exceptions sans interrupteur dans Config/Features, le jour de la génération.
	NoSwitch = {} :: { string },
	-- Interrupteurs de Config/Features absents du tableau et des exceptions, le jour de la génération : X du fichier.
	NotInTable = {"ChaseToSafeLine", "PassersbyZ2", "ItemsChristmasSpace", "BubbleSounds", "TrapSlipSound", "ServerLuckKeep", "UnboxRollOdds", "UnboxRevealGrow", "UnboxAisleCamera", "UnboxHideShelves", "SkillTreeBonusText", "SkillTreeV2", "SkillTreeReadable", "DoorBreaker", "RagdollCap", "ToolIdleOwnPoses", "AdminProdSafety", "ChanceDetailsView", "StealthZoneDim", "GuardConeInstantRed", "ShopLockButton", "ShutterFallbackLook", "WindowHPScale", "RemoteGuards", "NightFreezeFix", "BigMoneySafe", "ShutdownCashSafe", "SilentFailFix", "Trails21", "StoreSpeedCap", "WitnessPasserby", "StealSaveVictimFirst", "NightRoutes", "WheelUpright", "CosmeticRobuxBuy"} :: { string },
	-- Fonctions du tableau sans choix à faire (déjà allumées en PROD) : X du fichier.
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
		"FittingRoom",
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
		On = 150,
		Off = 45,
		Switches = 484, -- lignes de Config/Features le jour de la génération
		Functions = 259, -- une paire X / XDev compte pour une fonction
	},
}

export type LaunchProfile = typeof(LaunchProfile)

return DeepFreeze(LaunchProfile)
