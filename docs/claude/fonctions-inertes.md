# Fonctions éteintes en PROD : sont-elles inertes ? Se rallument-elles sans republier ?

Relevé du 29/11, lecture du code seule (commit `529b700c`, aucun Play, aucun banc). Règle vérifiée : une fonction éteinte en PROD (`X = false` dans `src/shared/Config/Features.luau` ; son `XDev` ne compte pas en PROD) ne doit ni démarrer de minuteur ou de boucle, ni écrire dans le profil, ni ouvrir un achat. Liste des interrupteurs : `docs/claude/liste-lancement.md` (groupes C, E et D : 80 + 2 + 5 = **87 interrupteurs éteints en PROD**). Rien n'est corrigé ici : c'est un relevé pour le chef.

## Comment une clé `Feature_X` arrive dans le code

- Tout passe par le module `Config/Features` lui-même : dans un vrai jeu lancé, il renvoie la table « vivante » de `Shared/LiveFeatures` (`src/shared/Config/Features.luau:733-745`) ; chaque `Features.X` lit la valeur en vigueur. Ordre : commande d'admin `/feature` de ce serveur (interrupteurs de `Hot` seulement) > clé booléenne `Feature_X` de ConfigService (Creator Hub > Configs) > le fichier. Aucune lecture du code ne contourne cette table (aucun `rawget`, aucune copie de `Features` ; seul `LiveFeaturesService` la parcourt, pour l'état).
- **Au démarrage d'un serveur**, ConfigService est lu avant toute lecture d'interrupteur (le premier `require` attend au plus `BootWaitSeconds` = 5 s, `src/shared/Config/LiveFeatures.luau:19`) : tous les interrupteurs prennent alors la valeur du Creator Hub. Donc **tout interrupteur se rallume sans republier, au prochain serveur**.
- **Sur un serveur déjà lancé**, seuls ceux de `Config/LiveFeatures.Hot` changent (`src/shared/LiveFeatures.luau`, `takeConfig` : `atBoot or hot[name]`) ; pour les autres, la sortie dit « pris au prochain serveur ». Ils sont presque tous lus au chargement d'un module de `Config` (champ `Enabled = Features.X …` d'une table), ce qui le justifie.
- **Clients** : lecture seule. Le serveur pose la valeur en vigueur en attribut du module `Config/Features` ; le client l'attend au plus `ClientWaitSeconds` = 10 s à son premier `require`, puis suit `AttributeChanged`.
- Trois limites à connaître :
  1. ConfigService plus lent que 5 s au démarrage : ce serveur garde le fichier toute sa vie pour les interrupteurs hors `Hot` (la réponse tardive ne vaut que pour `Hot`).
  2. Client qui n'a pas reçu l'état en 10 s : ses modules chargés à ce moment gardent le fichier pendant toute sa session, alors que le serveur peut avoir la valeur du Creator Hub (désaccord client / serveur possible).
  3. Après un changement hors `Hot`, les anciens serveurs gardent l'ancienne valeur jusqu'à leur fermeture : pendant un temps, deux règles tournent ensemble. C'est sans gravité pour un effet visuel, mais pas pour `EconomyBT` et `ItemsV3`, qui convertissent le profil au chargement dans les deux sens (`DataService.switchEconomy` et `switchCatalog`, `src/server/Services/DataService.luau:691-720` et `:807-868`). Un joueur qui passe d'un nouveau serveur à un ancien est converti, puis reconverti. Pour ces deux-là, il faut fermer tous les serveurs juste après avoir posé la clé (Creator Hub, sans republier).

## Tableau

Inerte : **oui** = quand l'interrupteur est faux, rien ne tourne en plus de l'ancien comportement (la plupart sont des variantes, « faux = comme avant ») ; **partiel** = quelque chose tourne quand même, sans effet de jeu ; **non** = un effet de jeu reste. Lecture : **à chaud** = dans `Hot`, change sur un serveur lancé ; **prochain serveur** = lu au chargement d'un module, ou à l'usage mais hors `Hot` (marqué « à l'usage ») ; **republier** = la clé seule ne suffit pas.

| Interrupteur | Inerte en PROD | Ce qui tourne quand même (fichier:ligne) | Lecture |
| --- | --- | --- | --- |
| `RobuxShop` | partiel (voulu) | `MonetizationService.Init` : `ProcessReceipt` toujours branché (`MonetizationService.luau:1901`), reçus hors caisse refusés en `NotProcessedYet` (`:1383-1388`) ; boucle `Heartbeat` de `tickPlayer` (`:1871`) qui écrit `Boosts.Cash` et efface `Boosts.PersonalLuckEndsAt` du profil (`:571-597`, `:1558-1565`) : c'est le boost ×2 argent des récompenses, gardé exprès (DEV-101) ; `GetIncomeMultiplier` enveloppé (`:1831`) ; `RevealDone` branché (`:1851`, sans effet sans caisse en cours). Aucune fenêtre d'achat (`:554`, `:1221`). | prochain serveur (`Init`) |
| `RobuxCrate` | oui | Les lots sont dans `salesById` (`MonetizationService.luau:1768-1771`), mais `CRATE_PRODUCT.Ready` = `Crate.Ready and Crate.Live` (`:289`) : reçu refusé. | **republier** : Ids `Crate1`, `Crate3` et `Crate10` à 0 en PROD et en DEV (`Config/Monetization.luau:348-350`, `Config/ProductIds.luau:81-83`) |
| `ServerLuck` | oui | La branche « chance du serveur » de la boucle de `MonetizationService` ne tourne que si une tranche a été achetée (`luckClock`, `:1877`) ; produits `Ready = false` (`Config/Monetization.luau:265-267`). | **republier** : Ids `ServerLuck2`, `ServerLuck4` et `ServerLuck8` à 0 (`Config/Monetization.luau:265-267`, `Config/ProductIds.luau:77-79`) |
| `TrainingX4` | oui | — (gamepass ×2 Training, multiplicateur 2) | prochain serveur (`Config/Monetization.luau:182`) |
| `ExtraStandsGate` | oui | `PromptExtraStands` pas branché (`MonetizationService.luau:1922`) ; demande aussi `RobuxShop` | prochain serveur (`Config/Monetization.luau:324`) |
| `OpenNowOnLocked` | oui | — ; demande aussi `RobuxShop` (`Config/Monetization.luau:545`) | prochain serveur (à l'usage, hors `Hot`) |
| `LuckModelV2` | oui | Produit `Luck3` `Ready = false` (`Config/Monetization.luau:257`) : reçu refusé | prochain serveur (`Shared/OpenLuck.luau:74`) |
| `Traps` | partiel | `TrapService` : `Heartbeat` toujours branché (`TrapService.luau:631`), `Sync` de toutes les parcelles toutes les 2 s et `Step` toutes les 0,1 s, à vide (`:346-353`, `:533-537`) | prochain serveur (`Config/SkillTree.luau:295`, `Coded`) |
| `NewTraps` | oui | — ; demande `Traps` | prochain serveur (à l'usage, `TrapService.luau:125`) |
| `Bodyguards` | partiel | `ShopDefenseService.Start` : `while true` toutes les 0,1 s et `sync` chaque seconde (`ShopDefenseService.luau:1035-1047`), à vide (`syncKind` ne crée rien, `:922`). Retiré des profils DEV et TEST seulement (`DataService.luau:883-901`, jamais le store PROD) | prochain serveur (`Config/SkillTree.luau:204`) |
| `DoorGuard` | partiel | même boucle que `Bodyguards` (`ShopDefenseService.luau:1036`) | prochain serveur (`Config/SkillTree.luau:257`) |
| `Cameras` | oui | — (alerte refusée au vol, `SkillTreeService.luau:349`) | prochain serveur (`Config/SkillTree.luau:187`) |
| `CameraRadar` | oui | — (`ShopDefenseService.luau:767`) ; demande `Cameras` | prochain serveur |
| `CrossServerAnnounce` | partiel | `CrossServerAnnounce.Start` ouvre toujours un abonnement `MessagingService:SubscribeAsync` (`CrossServerAnnounce.luau:210-224`) et une accroche `OnCarryEnded` (`:204`) ; messages reçus ignorés (`:140`), aucun envoi (`:160`). Coût : un abonnement du quota du serveur | prochain serveur (à l'usage, hors `Hot`) |
| `PlayerCollision` | sans objet | Interrupteur inversé : `false` est le comportement voulu en PROD (les joueurs se traversent) ; `PlayerCollisionService.Start` tourne alors (`PlayerCollisionService.luau:94-105`) | prochain serveur (`Start`) |
| `EconomyBT` | oui | Conversion du profil seulement si son champ `Economy` diffère de la table du serveur (`DataService.luau:818-823`) : rien d'écrit en PROD | prochain serveur (`Config/Economy.luau:359`) ; fermer tous les serveurs (va-et-vient, voir plus haut) |
| `RebirthBT` | oui | — ; ne compte qu'avec `EconomyBT` (`Config/Economy.luau:391`) | prochain serveur |
| `WeightIncomeV2` | oui | — | prochain serveur (`Config/Economy.luau:374`) |
| `WeightTail` | oui | — | prochain serveur (`Config/Weight.luau:122`) |
| `HugeWeightSize` | oui | — | prochain serveur (`Config/Weight.luau:125`) |
| `ItemsV3` | oui | Renommage des objets du profil seulement si `ItemCatalog` diffère (`DataService.luau:698-702`) : rien d'écrit en PROD | prochain serveur (`Config/Items.luau:95`, `Config/Rarities.luau:31`) ; fermer tous les serveurs |
| `SkillBoxLuck` | oui | — (tuile `Coded = 0`, achat refusé, `SkillTreeService.luau:282`) | prochain serveur (`Config/SkillTree.luau:61`) |
| `SkillOfflineTime` | oui | — (tuiles « Soon », `Config/Offline.luau:59`) | prochain serveur (`Config/Offline.luau:45`) |
| `LuckAdditive` | oui | — | prochain serveur (`Shared/OpenLuck.luau:90`) |
| `WeeklyNoPrivate` | oui | — (faux : les serveurs privés comptent, comme avant) | prochain serveur (`WeeklyLeaderboardService.luau:82`) |
| `ZoneBoxEverywhere` | oui | — | prochain serveur (`Shared/ZoneBoxEverywhere.luau:67`) |
| `ZoneLuckScale` | oui | — | prochain serveur (à l'usage, `StoreHeistService.luau:3421`) |
| `BoxZoneTag` | oui | — (attribut posé seulement si `Shown`, `StoreHeistService.luau:1146`) | prochain serveur (à l'usage) |
| `UnboxBoxClimb` | oui | — | prochain serveur (à l'usage, `Shared/UnboxPlan.luau:71`) |
| `UnboxLuckClimb` | oui | — | prochain serveur (à l'usage, `Shared/UnboxPlan.luau:80`) |
| `UnboxHitLuck` | oui | — | prochain serveur (à l'usage, `Shared/UnboxPlan.luau:90`) |
| `UnboxClimbMatchesItem` | oui | — | prochain serveur (à l'usage, `Shared/UnboxPlan.luau:171`) |
| `AdminForceUnbox` | oui | — (commande refusée, `AdminService.luau:689-710`) | prochain serveur (à l'usage) |
| `TreadmillCasino` | oui | — | prochain serveur (`Config/Upgrades.luau:142`) ; demande aussi `PLOT_Treadmill_Casino` dans la place PROD |
| `ArmoredVanV2` | oui | — (fourgon d'avant) | prochain serveur (`ArmoredVanService.luau:156`) |
| `ArmoredVanBurst` | oui | — | prochain serveur (`ArmoredVanService.luau:151`) |
| `ChaseV3` | oui | — | prochain serveur (`Shared/ChaseV3.luau:38`) |
| `ChaseContactReach` | oui | — | prochain serveur (`Config/Chase.luau:70`) |
| `GuardScale` | oui | — | **à chaud** (`Guard/Scale.luau:30`) |
| `GuardDayPatrol` | oui | Contrôle dans la boucle de `GuardService`, qui tourne de toute façon | **à chaud** (`Guard/DayPatrol.luau:74`) |
| `GuardCatchRagdoll` | oui | — | **à chaud** (`Guard/CatchRagdoll.luau:120`) |
| `GuardCatchRagdollOnly` | oui | — ; demande `GuardCatchRagdoll` | **à chaud** (`Guard/CatchRagdoll.luau:128`) |
| `BatFreePvP` | oui | — | **à chaud** (`BatService.luau:408`) |
| `ShopGlassThrow` | oui | — | **à chaud** (`GlassThrowService.luau:125`) |
| `RevealSpotOutside` | oui | — | **à chaud** (`Reveal/Spot.luau:226`) |
| `NoIntactDoorEject` | oui | — | prochain serveur (à l'usage, `PvPService.luau:954`) |
| `ShopInsideBackWall` | oui | — | prochain serveur (`Shared/ShopInside.luau:45`) |
| `StolenOutlineVictimOnly` | oui | — | prochain serveur (`Shared/StolenOutline.luau:30`) |
| `EquipBestOrder` | oui | — | prochain serveur (`Shared/DisplayOrder.luau:77`) |
| `ShopBackPieceOffset` | oui | — | prochain serveur (`ShopStageService.luau:102`) |
| `BotWalk` | oui | — | prochain serveur (à l'usage, `BotService.luau:409`) |
| `SecuredFireworks` | oui | — | prochain serveur (à l'usage, `CelebrationService.luau:57`) |
| `ServerWinSound` | oui | — | prochain serveur (à l'usage, `CelebrationService.luau:62`) |
| `ValueAnnounce` | oui | — | prochain serveur (à l'usage, `Shared/Announce.luau:190`) |
| `DawnBoxAnnounce` | oui | — | prochain serveur (à l'usage, `Shared/Announce.luau:110`) |
| `RaritySizeEverywhere` | oui | — | prochain serveur (`Config/DisplaySize.luau:85`) |
| `DisplayRaritySize` | oui | — | prochain serveur (`Config/DisplaySize.luau:80`) |
| `BiggerTrophies` | oui | — | prochain serveur (`Config/DisplaySize.luau:90`) |
| `HeldIncomeAll` | oui | — | prochain serveur (`Config/HeldItem.luau:81`) |
| `HeldItemLevel` | oui | — | prochain serveur (`Config/HeldItem.luau:84`) |
| `HeldItemHandGrip` | oui | — | prochain serveur (`Config/HeldItem.luau:90`) |
| `HeistTension` | oui | — (client) | prochain serveur (`Shared/HeistTension.luau:38`) |
| `StealMusic` | oui | — (client) | prochain serveur (`Config/Music.luau:69`) |
| `LoadingReal` | oui | — (client, `ReplicatedFirst`) | prochain serveur (à l'usage, `Shared/LoadingGate.luau:37`) |
| `BdOutlines` | oui | — (client) | prochain serveur (`Config/Outlines.luau:40`) |
| `BdOutlinesHub` | oui | — (client) ; demande `BdOutlines` | prochain serveur (`Config/Outlines.luau:64`) |
| `TreadmillGainPops` | oui | — (client) | prochain serveur (`Config/TreadmillFX.luau:108`) |
| `PadPredict` | oui | — (client) | prochain serveur (`Config/CashFlash.luau:90`) |
| `GainFlyToCounter` | oui | — (client) | prochain serveur (`Config/HeistFeel.luau:105`) |
| `DisplayPlaceMoment` | oui | — (client) | prochain serveur (`Config/Displayed.luau:103`) |
| `InventoryScreen` | oui | — (client) | prochain serveur (`Config/Displayed.luau:30`) |
| `PanelFocus` | oui | — (client) | prochain serveur (à l'usage, `UI/PanelFocus.luau:62`) |
| `FullSpeedStick` | oui | — (client) | prochain serveur (à l'usage, `FullStickController.luau:44`) |
| `MutationTextureTint` | oui | — (client) | prochain serveur (`MutationFxController.luau:153`) |
| `AuraCarryMode` | oui | — (client) | prochain serveur (`CosmeticController.luau:579`, `Start`) |
| `OwnerSolidWalls` | oui | — (client) | prochain serveur (à l'usage, `PlotDoorController.luau:64`) |
| `RarestFloat` | oui | — (client) | prochain serveur (`ItemIdleController.luau:119`) |
| `ShopInfoSafeZone` | oui | — (client) | prochain serveur (`PvPController.luau:210`) |
| `RewardsClaimedGrey` | oui | — (client) | prochain serveur (`RewardsController.luau:209`) |
| `SkillTreePhoneZoom` | oui | — (client) | prochain serveur (`SkillTreeController.luau:861`) |
| `SafeLineFlash` | oui | — (client) | prochain serveur (à l'usage, `UiFeelController.luau:843`) |
| `SecuredCardV2` | oui | — (client) | prochain serveur (à l'usage, `Shared/SecuredTier.luau:88`) |
| `StrikeFeel` | oui | — (client) | prochain serveur (à l'usage, `Shared/Anim/StrikeFeel.luau:49`) |
| `HitVariants` | oui | — (client) | prochain serveur (à l'usage, `Shared/Anim/HitVariants.luau:37`) |
| `LuckTiers` | oui | — (client) | prochain serveur (à l'usage, `Shared/LuckTiers.luau:31`) |
| `UnboxSpacingV2` | oui | — (client) | prochain serveur (à l'usage, `Reveal/Unbox.luau:2233`) |
| `UnboxToolGrip` | oui | — (client) | prochain serveur (à l'usage, `Reveal/Unbox.luau:2301`) |

## Non inertes, par gravité

1. **Profil ou achat** : `RobuxShop` seulement, et c'est voulu. `ProcessReceipt` reste branché et refuse les reçus en `NotProcessedYet`, sans rien donner ni rien perdre (a485). La boucle `Heartbeat` écrit `Boosts.Cash` (boost ×2 argent des récompenses) et efface `Boosts.PersonalLuckEndsAt` dans le profil (`MonetizationService.luau:571-597`, `:1871`). Aucune fenêtre d'achat ne s'ouvre et aucun don n'est fait : ni caisse (`Ready` faux, `:289`), ni `Luck3`, ni `ServerLuck`.
2. **Minuteur ou boucle qui tourne à vide** :
   - `Bodyguards` et `DoorGuard` : `while true` toutes les 0,1 s, `ShopDefenseService.luau:1036`. Ces deux fonctions sont retirées du jeu (D, a515) : c'est la boucle la plus inutile.
   - `Traps` : `Heartbeat`, `TrapService.luau:631`, avec `Sync` de toutes les parcelles toutes les 2 s.
   - `CrossServerAnnounce` : abonnement `MessagingService`, `CrossServerAnnounce.luau:210`. Il prend une part du quota d'abonnements du serveur.
3. **Accroche inoffensive** : `RevealDone` branché pour la caisse (`MonetizationService.luau:1851`) ; `OnCarryEnded` de `CrossServerAnnounce` (`:204`).

Aucun interrupteur éteint n'ouvre d'achat ni n'écrit dans un profil de PROD en dehors du boost ×2 voulu. Les migrations `ItemsV3`, `EconomyBT` et le retrait des défenses n'écrivent rien en PROD, interrupteurs éteints.

## Ne se rallument pas sans republier

- `RobuxCrate` : les lots `Crate1`, `Crate3` et `Crate10` ont l'Id 0 en PROD comme en DEV (`Config/Monetization.luau:348-350`, `Config/ProductIds.luau:81-83`). La clé seule montre la caisse en « Soon » et n'en vend aucune. Il faut créer les produits, écrire leurs Ids, puis publier.
- `ServerLuck` : même cas, `ServerLuck2`, `ServerLuck4` et `ServerLuck8` ont l'Id 0 (`Config/Monetization.luau:265-267`, `Config/ProductIds.luau:77-79`).
- Sous condition de contenu de la place PROD, pas de code : `TreadmillCasino` demande `PLOT_Treadmill_Casino` (non vérifié ici).

Les **7 interrupteurs à chaud** se rallument sur un serveur lancé : `BatFreePvP`, `ShopGlassThrow`, `GuardScale`, `GuardDayPatrol`, `GuardCatchRagdoll`, `GuardCatchRagdollOnly`, `RevealSpotOutside` (`DenounceRecover`, `HeistPartnerBonus` et `IndexMutations` sont déjà allumés). Les 78 autres ne valent qu'**au prochain serveur**. Les serveurs déjà ouverts gardent l'ancienne valeur jusqu'à leur fermeture. Pour `EconomyBT` et `ItemsV3`, fermer tous les serveurs aussitôt (va-et-vient des profils).

Plusieurs interrupteurs hors `Hot` sont déjà lus à l'usage, côté serveur et dans une seule fonction. Ce sont des candidats à `Hot`, après vérification de leurs lectures côté client : `CrossServerAnnounce`, `SecuredFireworks`, `ServerWinSound`, `AdminForceUnbox`, `BotWalk`, `NoIntactDoorEject`, `NewTraps` et `ZoneLuckScale`.
