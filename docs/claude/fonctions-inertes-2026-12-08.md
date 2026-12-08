# Fonctions éteintes en PROD : vérification d'inertie du 08/12

Relevé en lecture seule sur `09c30ff8` (main du 08/12). Complète `docs/claude/fonctions-inertes.md` (29/11, `529b700c`, 87 interrupteurs). Ici : les interrupteurs de `src/shared/Config/Features.luau` ajoutés depuis (comparaison avec `529b700c`) : **109** noms, hors variantes `…Dev`.

Règle vérifiée : en PROD (`ProductIds.IsDev` faux, `Features.X` faux) l'interrupteur ne doit ni créer d'objet, ni poser d'attribut, ni appeler de remote, ni changer de valeur, de son ou d'UI, ni écrire au profil. Méthode : lecture du code seule (aucun Play, aucun banc) : grep de chaque nom et de sa variante, puis lecture de chaque module qui a une boucle, un `Heartbeat`/`RenderStepped`, un `task.spawn`, un `Instance.new` ou une écriture au profil, pour voir si le test de l'interrupteur vient avant. Les lectures purement conditionnelles (`return X == true or (XDev == true and IsDev)`) sont comptées inertes sur la forme ; les modules à boucle ont été lus un par un.

## Résultat

- Interrupteurs vérifiés : **109**.
- **Aucun** n'a d'effet de jeu éteint : ni objet créé, ni attribut posé, ni remote appelé, ni valeur, son, UI ou profil changé.
- **Partiel** (boucle ou connexion permanente qui lit l'interrupteur puis sort, coût négligeable, sans effet visible) : marqué dans le tableau.
- Vrais en PROD, donc pas des « fonctions éteintes » : `LeaderboardHideDevs` (voulu ; effet visible : comptes de développeurs cachés), `V1CandidatePurchases` et `FittingRoomOffInTest` (vrais sans effet en PROD), `TutorialSkipInStudio` (Studio seulement).
- Rallumage sans republier : comme dans `fonctions-inertes.md` (lecture à l'usage via `Shared/LiveFeatures`, ou au prochain serveur pour ceux lus au chargement d'un module : `Config/Rewards.luau:38`, `Config/Monetization.luau:90,209,398,401`, `Config/Outlines.luau:69`, `Config/LiveEvents.luau:63-71`, `Config/Tools.luau:142`, `Config/Tutorial.luau:225`, `StoreHeistService.luau:745-760`, `ArmoredVanService.luau:185`, `NightCycleService.luau:112-122`).

## Points d'attention (aucun n'est un défaut en PROD)

1. Boucles qui tournent éteintes, sans effet : `ClientMotionController.luau:180` (Heartbeat sur un tag que seul le serveur pose), `Guard/ShutterPass.luau:133-141` (2 s), `PvPChaseFeelService.luau:157-166`, `LockpickService.luau:239-256`, `GuardLightConeController.luau:522`, `GuardSeenEdgeController.luau:164`, `TreadmillRhythmController.luau:365`, `HideOthersController.luau:381`, `ShopMarkController.luau:133`, `PadTextController.luau:195`, `ShopLockGateController.luau:384`. `GuardService.luau:1652` écrit un champ interne (`gaitWalk`) sans effet. Gravité : coût négligeable (une comparaison par image au plus).
2. Profil : `RewardService.luau:996-1008` et `:1087` n'écrivent `FirstSeenAt`, `BestHeistZone`, `GiftPreview` que si `HeistSecuredEvent`, `HeistZoneReference` ou `GiftPreview` sont allumés. Éteint : aucun champ ajouté.
3. `GuardService` : tous les interrupteurs `Guard*`, `Chase*`, `SingleChaser`, `StoreStealth`, `GuardAlert` sont lus à l'action (`Guard/Switch` ou `LiveFeatures.On`) ; seul `Guard/ShutterPass` démarre une boucle. `ChaseLog`, `NoticeLog` et `LightDiag` ne démarrent que sur un attribut posé à la main côté serveur. Non vérifié par Play : un banc de non-régression PROD (tous les interrupteurs à leur valeur fichier, `IsDev` faux) reste la preuve complète.

## Tableau

Inerte : oui = rien ne tourne en plus ; partiel = une boucle ou une connexion lit l'interrupteur puis sort ; non = un effet reste (aucun cas). Preuve : fichier:ligne qui lisent l'interrupteur (sous `src/`).

| Interrupteur | Inerte | Preuve | Correctif proposé |
| --- | --- | --- | --- |
| `AntiTheftTag` | oui | lecture conditionnelle : client/Controllers/Unbox/AntiTheftChains.luau:121 | - |
| `ArmoredVanBanner` | oui | lecture conditionnelle : client/Controllers/EventBannerController.luau:62 | - |
| `AurasRemoved` | oui (interrupteur Hot) | AuraMerge.OnChanged (server/Services/CosmeticService.luau:476) ne tire qu'au changement ; shared/Config/AuraMerge.luau:46-47 | - |
| `BatReachV2` | oui | lecture conditionnelle : server/Services/BatService.luau:422 | - |
| `BdOutlinesRarest` | oui | lecture conditionnelle : shared/Config/Outlines.luau:69 | - |
| `BoxFitsItem` | oui | lecture conditionnelle : client/Controllers/Reveal/Unbox.luau:3243 | - |
| `CatchThrowV2` | oui | lecture conditionnelle : server/Services/Guard/CatchRagdoll.luau:53 | - |
| `ChaseCloseFactor` | oui | lecture conditionnelle : server/Services/GuardService.luau:2486 server/Services/GuardService.luau:2502 | - |
| `ChaseCloseIntercept` | oui | lecture conditionnelle : server/Services/Guard/ChaseLog.luau:268 shared/ChaseClose.luau:59 | - |
| `ChaseCloseSmooth` | oui | lecture conditionnelle : server/Services/GuardService.luau:2540 server/Services/GuardService.luau:2567 | - |
| `ChaseFaceThief` | oui | lecture conditionnelle : client/Controllers/GuardViewController.luau:124 | - |
| `ChaseIntercept` | oui | lecture conditionnelle : client/Controllers/GuardViewController.luau:90 server/Services/Guard/ChaseLog.luau:269 | - |
| `ChaseOnTake` | oui | lecture conditionnelle : server/Services/GuardService.luau:812 server/Services/GuardService.luau:7470 | - |
| `ChaseRamp` | oui | lecture conditionnelle : server/Services/GuardService.luau:771 server/Services/GuardService.luau:2463 | - |
| `ChaseStopCatch` | oui | lecture conditionnelle : server/Services/Guard/ChaseLog.luau:270 server/Services/Guard/StopCatch.luau:50 | - |
| `ClientCosmetics` | oui | client/Controllers/CosmeticFxController.luau:310 sort si CosmeticFx.Enabled() faux ; server/Services/CosmeticService.luau:466-473 lit une fois, rien créé | - |
| `ClientMarkerSounds` | oui | lecture conditionnelle : server/Services/Npc/NearSound.luau:24 | - |
| `EventBannerResync` | oui | lecture conditionnelle : client/Controllers/EventBannerController.luau:208 | - |
| `ExclusiveShowcase` | oui | client/Controllers/ExclusiveShowcaseController.luau:393-396 : Start sort avant tout branchement | - |
| `FittingRoomOffInTest` | oui (vrai, agit sur TEST seulement) | shared/Config/Disguise.luau:21-23 : faux hors du jeu TEST (GameId == TestGameId) | - |
| `GiftPreview` | oui | lecture conditionnelle : server/Services/RewardService.luau:847 server/Services/RewardService.luau:855 | - |
| `GiftStoreReveal` | oui | lecture conditionnelle : server/Services/RewardService.luau:466 server/Services/RewardService.luau:639 | - |
| `GlassHealthBar` | oui | lecture conditionnelle : client/Controllers/WindowController.luau:212 | - |
| `GrabRefusedStop` | oui | lecture conditionnelle : client/Controllers/HeistController.luau:376 | - |
| `GuardAlert` | oui | lecture conditionnelle : client/Controllers/HeistController.luau:636 server/Services/Guard/DayAlert.luau:76 | - |
| `GuardConeEdgeFix` | oui | lecture conditionnelle : server/Services/Guard/ConeMatch.luau:48 server/Services/Guard/DayAlert.luau:80 | - |
| `GuardConeMatch` | oui | lecture conditionnelle : server/Services/Guard/ConeMatch.luau:47 shared/GuardLightCone.luau:77 | - |
| `GuardFlashlight` | oui | lecture conditionnelle : server/Services/Guard/DayAlert.luau:98 server/Services/Guard/Flashlight.luau:36 | - |
| `GuardGaitThrottle` | oui | lecture conditionnelle : server/Services/GuardService.luau:439 server/Services/GuardService.luau:1652 | - |
| `GuardInspect` | oui | lecture conditionnelle : server/Services/Guard/Inspect.luau:48 | - |
| `GuardLightCone` | partiel | RenderStepped permanent (client/Controllers/GuardLightConeController.luau:521-522) ; step sort au test GuardLightCone.On() (:460-466) | Coût négligeable. |
| `GuardLostSearch` | oui | lecture conditionnelle : server/Services/Guard/Inspect.luau:64 server/Services/Guard/Notice.luau:73 | - |
| `GuardNavV2` | oui | lecture conditionnelle : server/Services/Guard/Nav.luau:67 | - |
| `GuardNoticeTrot` | oui | lecture conditionnelle : client/Controllers/WitnessController.luau:149 server/Services/Guard/Notice.luau:71 | - |
| `GuardNoticeTrot2x` | oui | lecture conditionnelle : server/Services/Guard/Notice.luau:72 server/Services/GuardService.luau:958 | - |
| `GuardPatrolSmooth` | oui | lecture conditionnelle : server/Services/Guard/PatrolSmooth.luau:33 server/Services/GuardService.luau:476 | - |
| `GuardReturnSmooth` | oui | lecture conditionnelle : server/Services/GuardService.luau:4608 | - |
| `GuardRunUnstick` | oui | lecture conditionnelle : server/Services/GuardService.luau:979 server/Services/GuardService.luau:7258 | - |
| `GuardSignsV2` | oui | lecture conditionnelle : client/Controllers/WitnessController.luau:152 server/Services/GuardService.luau:976 | - |
| `GuardStateReadable` | oui | lecture conditionnelle : client/Controllers/GuardSeenEdgeController.luau:31 client/Controllers/WitnessController.luau:150 | - |
| `GuardStoreCatch` | oui | lecture conditionnelle : server/Services/Guard/StoreRun.luau:38 server/Services/GuardService.luau:7176 | - |
| `GuardStoreExitStop` | oui | lecture conditionnelle : server/Services/GuardService.luau:980 server/Services/GuardService.luau:7313 | - |
| `GuardThroughShutter` | partiel | boucle task.spawn toutes les 2 s (server/Services/Guard/ShutterPass.luau:128-141), puis revert() sans effet (:122-124) | Coût nul. |
| `HeistNoTimer` | oui | lecture conditionnelle : client/Controllers/HeistController.luau:636 | - |
| `HeistSecuredEvent` | oui | lecture conditionnelle : server/Services/RewardService.luau:897 server/Services/RewardService.luau:998 | - |
| `HeistZoneReference` | oui | lecture conditionnelle : server/Services/RebirthService.luau:538 server/Services/RewardService.luau:446 | - |
| `HudTouchRails` | oui | lecture conditionnelle : client/Controllers/HudController.luau:728 | - |
| `LeaderboardHideDevs` | non (voulu, vrai en PROD) | vrai aussi en PROD : les comptes de Config/Leaderboard.HiddenUserIds ne sont ni écrits ni montrés (server/Services/LeaderboardService.luau:70-72) | Aucun si voulu ; ce n'est pas une fonction éteinte. |
| `Lockpick` | partiel | LockpickService.Start : boucle `while true` (server/Services/LockpickService.luau:238-256) ; LockpickController.Start : boucle (client/Controllers/LockpickController.luau:631-640) ; remotes branchés mais onStart sort si faux (LockpickService.luau:164-166) | Coût négligeable. |
| `LockpickOnOpen` | oui | lecture conditionnelle : client/Controllers/LockpickController.luau:60 server/Services/LockpickService.luau:43 | - |
| `Luck3OnHold` | oui | lecture conditionnelle : shared/Config/Monetization.luau:90 shared/LaunchProfile.luau:343 | - |
| `MovingKickSwap` | oui | lecture conditionnelle : shared/Anim/HitVariants.luau:48 | - |
| `NightRefillSpread` | oui | lecture conditionnelle : server/Services/StoreHeistService.luau:759 | - |
| `NightWallClientMotion` | partiel | même Heartbeat de ClientMotionController (:180) ; server/Services/NightCycleService.luau:112-118 : WallMotion nil si faux | idem |
| `NoHitWhenCaught` | oui | lecture conditionnelle : server/Services/GuardService.luau:3018 server/Services/WindowService.luau:594 | - |
| `OneWindowAtATime` | oui | lecture conditionnelle : server/Services/WindowService.luau:651 | - |
| `OwnSignsOnly` | oui | lecture conditionnelle : client/Controllers/UpgradeController.luau:185 | - |
| `OwnerInventoryState` | oui | lecture conditionnelle : server/Services/InventoryService.luau:100 server/Services/InventoryService.luau:110 | - |
| `PadClientText` | partiel | boucle `while true` client (client/Controllers/PadTextController.luau:194-204) ; Refresh sort si faux (:176-178). Serveur : DisplayService.luau:1884-1890, 1938 | Coût négligeable. |
| `Passersby` | oui | PasserbyService.Start sort avant tout spawn ou Heartbeat (server/Services/PasserbyService.luau:780-784 ; Heartbeat :852 jamais atteint) | - |
| `PvPChaseFeel` | partiel | boucle task.spawn permanente (server/Services/PvPChaseFeelService.luau:157-166) ; Refresh ne montre rien éteint (:108-124) | Coût nul ; option : ne lancer la boucle que si Switch.On. |
| `RarityVeil` | oui | lecture conditionnelle : client/Controllers/Reveal/RarityVeil.luau:25 client/Controllers/Reveal/RarityVeil.luau:168 | - |
| `RebirthKeepAll` | oui | lecture conditionnelle : client/Controllers/RebirthController.luau:86 server/Services/RebirthService.luau:94 | - |
| `RetryAfterCatch` | oui | lecture conditionnelle : server/Services/TelemetryService.luau:532 server/Services/TelemetryService.luau:573 | - |
| `RevealCardV2` | oui | lecture conditionnelle : client/Controllers/Reveal/Card.luau:67 client/Controllers/RevealController.luau:197 | - |
| `RewardsRealGain` | oui | lecture conditionnelle : client/Controllers/RewardsController.luau:240 server/Services/RewardService.luau:372 | - |
| `RewardsV2` | oui | lecture conditionnelle : shared/Config/Rewards.luau:38 | - |
| `RobuxPriceStrict` | oui | lecture conditionnelle : shared/Config/Monetization.luau:401 | - |
| `SeenEdgeSignal` | partiel | RenderStepped permanent (client/Controllers/GuardSeenEdgeController.luau:163-165) ; step sort si faux (:121-127) | Coût négligeable. |
| `SettingsFix` | oui | lecture conditionnelle : client/Controllers/SettingsController.luau:176 server/Services/SettingsService.luau:46 | - |
| `ShelfSight` | oui | lecture conditionnelle : client/Controllers/HeistController.luau:219 server/Services/StoreHeistService.luau:855 | - |
| `ShopDefenseMark` | partiel | Heartbeat espacé (client/Controllers/ShopMarkController.luau:133-141) ; refresh ne lit rien si faux (:61) | Coût négligeable. |
| `ShopLockGate` | partiel | boucle `while true` client (client/Controllers/ShopLockGateController.luau:383-393) ; refresh ne crée rien si faux (:341-345) | Coût négligeable. |
| `ShopTabHitFix` | oui | lecture conditionnelle : client/Controllers/UI/Motion.luau:1611 | - |
| `ShutterClientMotion` | partiel | même Heartbeat de ClientMotionController (:180) ; server/Services/StoreHeistService.luau:751-757 : Motion nil si faux | idem |
| `SignAtUpgrade` | oui | lecture conditionnelle : client/Controllers/UpgradeController.luau:321 | - |
| `SingleChaser` | oui | lecture conditionnelle : server/Services/GuardService.luau:6103 | - |
| `SoundPass` | oui | client/Controllers/UI/SoundPass.luau:40-52 ; MusicController : duck 0 et silenceGain 1 au repos, égaliseur non créé (client/Controllers/MusicController.luau:556-583, 694-700) | - |
| `StealthLightOnCarry` | oui | lecture conditionnelle : client/Controllers/StealthController.luau:28 | - |
| `StoreNoLateEntry` | oui | lecture conditionnelle : server/Services/StoreHeistService.luau:811 | - |
| `StoreReqSigns` | oui | lecture conditionnelle : client/Controllers/StoreReqSignController.luau:81 client/Controllers/StoreReqSignController.luau:315 | - |
| `StoreStealth` | oui | lecture conditionnelle : client/Controllers/HeistController.luau:636 client/Controllers/WitnessController.luau:151 | - |
| `ToolIdle` | oui | lecture conditionnelle : client/Controllers/AnimationController.luau:79 shared/Anim/ToolIdle.luau:39 | - |
| `TrainTapSkip` | oui | lecture conditionnelle : client/Controllers/TrainingController.luau:108 client/Controllers/TrainingController.luau:165 | - |
| `TrainingTierPicker` | oui | lecture conditionnelle : shared/Config/Monetization.luau:398 | - |
| `TrainingTiers` | oui | lecture conditionnelle : client/Controllers/RobuxShop/TrainingTiers.luau:251 client/Controllers/RobuxShopController.luau:187 | - |
| `TreadmillLock` | oui | lecture conditionnelle : shared/TrainingZone.luau:52 | - |
| `TreadmillRhythm` | partiel | Heartbeat permanent (client/Controllers/TreadmillRhythmController.luau:365) ; step sort si faux (:288-297) | Coût négligeable. |
| `TreadmillSignShown` | oui | lecture conditionnelle : client/Controllers/UpgradeController.luau:634 | - |
| `TruckBoxZoneLuck` | oui | lecture conditionnelle : client/Controllers/ShelfOpenController.luau:122 client/Controllers/ShelfOpenController.luau:185 | - |
| `TutorialSkipInStudio` | oui (vrai, Studio seulement) | server/Services/TutorialService.luau:1728 : `IS_STUDIO and Features.TutorialSkipInStudio` | - |
| `TutorialV2` | oui | lecture conditionnelle : client/Controllers/TutorialController.luau:113 | - |
| `TutorialV3` | oui | lecture conditionnelle : shared/Config/Tutorial.luau:225 | - |
| `UnboxCounterSteps` | oui | lecture conditionnelle : shared/UnboxPlan.luau:592 | - |
| `UnboxCounterV2` | oui | lecture conditionnelle : client/Controllers/Reveal/Unbox.luau:3110 | - |
| `UnboxHideOthers` | partiel | Heartbeat permanent (client/Controllers/HideOthersController.luau:381) ; Step sort si faux (:340-343) | Coût négligeable. |
| `UnboxItemRoll` | oui | lecture conditionnelle : client/Controllers/AdminController.luau:399 shared/UnboxPlan.luau:696 | - |
| `UnboxSilhouettesPrevZone` | oui | lecture conditionnelle : shared/UnboxPlan.luau:660 shared/UnboxPlan.luau:1196 | - |
| `UnboxSmokeClear` | oui | lecture conditionnelle : client/Controllers/Reveal/Unbox.luau:376 client/Controllers/Reveal/Unbox.luau:3239 | - |
| `UnboxV5` | oui | lecture conditionnelle : shared/UnboxPlan.luau:73 | - |
| `V1CandidatePurchases` | oui (vrai = comme avant) | shared/Config/ProductIds.luau:170 et :182 n'agissent que sur `== false` | - |
| `VanBillboardDistance` | oui | lecture conditionnelle : shared/VanBillboard.luau:49 | - |
| `VanClientMotion` | partiel | ClientMotionController branche un Heartbeat permanent sans lire l'interrupteur (client/Controllers/ClientMotionController.luau:168-181) ; il ne suit que les modèles tagués par le serveur (server/Services/ArmoredVanService.luau:185-189 : VanMotion nil si faux) | Option : ne rien brancher si aucun interrupteur de mouvement n'est allumé. |
| `VanHitSound` | oui | lecture conditionnelle : client/Controllers/TruckController.luau:1231 | - |
| `WeaponsV2` | oui | lecture conditionnelle : shared/Config/Tools.luau:142 | - |
| `WeightAllBoxes` | oui | lecture conditionnelle : server/Services/ItemRainService.luau:345 server/Services/MonetizationService.luau:882 | - |
| `WheelStoreReveal` | oui | lecture conditionnelle : server/Services/WheelService.luau:240 | - |
| `WindowHPNear` | oui | lecture conditionnelle : server/Services/WindowService.luau:228 server/Services/WindowService.luau:826 | - |
| `WitnessGhost` | oui | lecture conditionnelle : server/Services/Npc/NpcAvoid.luau:78 | - |
