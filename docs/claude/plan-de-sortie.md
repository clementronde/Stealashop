# Plan de sortie de la V1 (préparé le 07/12/2026)

Pour Cantin, à partir du tableau de lancement rempli par Clément le 07/12.
Analyse seule : rien n'est modifié dans `src/` ni dans la liaison, aucun Play, aucun banc, aucun Studio.

**Base lue** :

- main `c50ec163` (code identique à `bdcf5fbe`) ;
- `docs/claude/liste-lancement.md` (commits de Clément `317c238e`, `1e4ea1a1`, `1ebcf3be`) ;
- `src/shared/Config/Features.luau`, `Config/LiveFeatures.luau`, `Shared/LiveFeatures.luau`, `LiveFeaturesService.luau` ;
- la liste « Tests à faire » de la liaison (473 lignes) et son historique dans git ;
- la section 0 de la passation, `docs/claude/fonctions-inertes.md`, `docs/claude/interrupteurs-test.md`, `docs/claude/notes/publication-prod.md`.

**Limites** :

- Les durées sont des estimations.
- « supposé » = pas vérifiable ici (Creator Hub, contenu de la place PROD).
- Le tri des tests (4.1) et le choix du test de chaque fonction sont une proposition. Le chef valide avant de retirer une ligne de la liaison.
- Les lots de la section 5 sont un rangement proposé, pas une décision.

---

## 1. Résumé

### En 6 lignes

1. Clément veut **145 fonctions** au lancement. **1 seule est déjà allumée en PROD** (`Rebirth`). Les **144 autres sont éteintes en PROD**.
2. **Aucune des 144 n'est prête à allumer aujourd'hui.** 3 ont leur propre test humain passé, mais chacune dépend de fonctions pas encore testées.
3. Il reste **149 tests à jouer** : 92 pour Cantin (environ 13 h 30), 57 pour Clément (environ 5 h 35). 22 sont à mettre à jour avant d'être joués, 2 sont bloqués.
4. **2 fonctions « oui » n'ont aucun test écrit** : `FullSpeedStick` et `HeldItemLevel`.
5. **2 fonctions « oui » ne se rallument pas sans republier** : `RobuxCrate` et `ServerLuck` (produits Robux pas créés, Id à 0).
6. Le mécanisme « allumer sans republier » n'a **aucun test passé sur un jeu publié** (T-350 toujours ouvert). L'allumage par clés repose dessus.

### Les chiffres

| Question | Nombre | Détail et preuve |
| --- | --- | --- |
| Fonctions du tableau | 198 | 145 « oui », 24 « non », 0 « ? », 29 déjà allumées sans choix à faire |
| Fonctions dans `Features.luau` aujourd'hui | 201 | 370 lignes ; 3 fonctions de plus que le tableau (section 3.5) |
| « oui » déjà allumées en PROD | 1 | `Rebirth` (`Features.luau:36`). Les 29 autres fonctions allumées n'ont pas de choix (colonne vide) |
| « oui » éteintes en PROD | 144 | 143 allumées en DEV ; 1 éteinte partout : `RobuxShop` (`Features.luau:23`) |
| … dont le test humain est passé | 3 | `ChaseRamp` : T-532 et T-533 passés par Cantin le 01/12 (commits `1d694c0c`, `5c6cf3f1`). `GuardNoticeTrot` et `GuardConeMatch` : T-604 passé par Cantin le 07/12 (commit `5b3c1957`) |
| … prêtes à allumer aujourd'hui | 0 | `ChaseRamp` dépend de `ChaseV3` (T-500 et T-552 ouverts). Les deux autres dépendent de `GuardAlert` et `StoreStealth` (T-580, T-582, T-590 ouverts) |
| … qui attendent encore un test humain | 139 | 149 tests ouverts retenus (section 4), en comptant ceux des 3 fonctions absentes du tableau |
| … sans aucun test écrit | 2 | `FullSpeedStick` (le tableau la relie à T-500 et T-552, qui ne la testent pas), `HeldItemLevel` |
| … pas rallumables sans republier | 2 | `RobuxCrate`, `ServerLuck` : Id à 0 (`Config/Monetization.luau:327-329` et `:423-425`, `Config/ProductIds.luau`, `ServerLuck2` à `Crate10`). Touchées avec elles : `UnboxBoxClimb`, `ExclusiveShowcase` |
| … qui changent sur un serveur ouvert (« à chaud ») | 31 | Liste `Hot` de `Config/LiveFeatures.luau:31-104`. Les 113 autres : au prochain serveur |
| Absentes du tableau, à ajouter | 3 | `TrainingTiersNoX2` (T-609), `StoreNoLateEntry` (T-607), `GuardConeEdgeFix` (T-608) |

**Correction du tableau** : son groupe E annonce 7 fonctions « sans test relié ». En vrai, 5 ont un test que le script n'a pas relié (`RevealSpotOutside` → T-502, `BatReachV2` → T-567, `HudTouchRails` → T-572, `EventBannerResync` → T-573, `TreadmillSignShown` → T-574), `ChaseRamp` a ses tests passés, et seule `HeldItemLevel` n'a rien.

**Preuves partielles déjà vues par Cantin** (le test reste ouvert pour le reste) :

- `GuardScale` et `GuardDayPatrol` : « Vu par Cantin (28/11) : taille ×1,5 et ronde OK » (texte de T-446).
- `GuardInspect` : le verdict de T-604 dit « inspection validée » ; son test T-588 est encore dans la liste.
- `ChaseV3` : pas de test à son nom. Cantin l'a jouée le 01/12 en zones 3 et 6 (T-532, T-533 : « ressenti nickel »).

---

## 2. Les 2 « ? »

Il n'y a **plus de « ? »** dans le tableau. Les deux « ? » du commit `317c238e` (11 h 24) étaient `Lockpick` et `ChaseRamp`. Clément a répondu à 12 h 42 (commit `1e4ea1a1`) : **`ChaseRamp` oui, `Lockpick` non**. L-544 le dit aussi (« 0 ? »). Reste à Cantin de confirmer.

### `ChaseRamp` (réponse de Clément : oui)

| Point | Réponse |
| --- | --- |
| Ce que ça fait | Sous le panneau de la zone, le vigile de magasin de jour se rapproche peu à peu du voleur. Au panneau et au-dessus, rien ne change (`Features.luau:61`). |
| Où | **Zones 3 et 6 seulement** : `Ramp.Zones = { [3] = true, [6] = true }` (`Config/Chase.luau:378`). Jamais la zone 1 (`Chase.luau:372`). Le commentaire dit : « valeurs de l'essai, à trancher après (valeur et autres zones) ». |
| Ce qui dépend d'elle | Rien ne dépend d'elle. Elle dépend de `ChaseV3` (c'est une rampe de la loi V3). `ChaseCloseFactor` multiplie par 2 « la loi et la rampe » sous le panneau (`Chase.luau:393-396`). |
| Tests | T-532 (zone 3) et T-533 (zone 6) passés par Cantin le 01/12, **avant** `ChaseCloseFactor` (03/12). T-552 (ouvert) joue les deux ensemble en zone 6. |
| Remarque de Clément | « à vérifier avec ChaseCloseFactor (oui aussi), les deux rapprochent le vigile sous le panneau ». |
| **V0 pour Cantin** | **Oui**, allumée avec `ChaseV3` et `ChaseCloseFactor`, après T-552. Garder les zones 3 et 6 (réglage que Cantin a gardé le 01/12). Étendre aux zones 2, 4 et 5 demande un essai : c'est un changement de `Config/Chase`, donc une publication. Question pour Cantin : la sortie avec la rampe en zones 3 et 6 seulement, ça lui va ? |

### `Lockpick` (réponse de Clément : non)

| Point | Réponse |
| --- | --- |
| Ce que fait le code d'aujourd'hui | Sur un objet posé sous antivol dans sa boutique : invite « Pick Lock », roue, 3 appuis réussis au bon moment, jugés par le serveur. Réussi : l'antivol est levé tout de suite (`Features.luau:1387-1394`, commit `28544308`). |
| Ce que Clément voulait | Le crochetage se joue **pendant l'ouverture du colis** et augmente la chance de cette ouverture (réponse du 07/12, L-604). Le code d'aujourd'hui est donc à revoir. |
| Décision de Cantin du 07/12 | +1,5 de luck par test réussi, +6 au plus, ajouté et non multiplié ; un nouvel interrupteur `LockpickOnOpenDev` est « en cours », et « au lancement : non » (L-637). **`LockpickOnOpen` n'existe pas encore sur main** (aucune ligne dans `src/`). |
| Ce qui dépend de lui | Rien. Il touche l'antivol (`AntiTheftTag`, oui). Le crochetage actuel lève l'antivol gratuitement : il concurrence « Open Now » (`OpenNowOnLocked`, payant) et le gamepass Quick Lock. Raison de plus pour le laisser éteint. |
| Tests | T-576 décrit l'ancien crochetage : dépassé. L'écran `UI_Lockpick` n'est pas fait (L-621). |
| **V0 pour Cantin** | **Non** au lancement, pour les deux versions. Éteindre aussi `LockpickDev` sur DEV et TEST dès que `LockpickOnOpen` arrive, pour que les testeurs ne voient pas deux crochetages. Réécrire T-576 pour la nouvelle version. |

---

## 3. Dépendances et incohérences

### 3.1 Les blocs à allumer ensemble

Preuve « code » = lu dans le fichier cité. Preuve « commentaire » = les interrupteurs se citent dans leur commentaire de `Features.luau` ; pas relu ligne à ligne dans les services.

| Bloc | Fonctions (toutes « oui ») | Pourquoi ensemble | Si on en oublie une |
| --- | --- | --- | --- |
| Économie « table 2 » | `EconomyBT`, `WeightIncomeV2`, puis `WeightTail`, `HugeWeightSize`, `WeightAllBoxes`, `LuckModelV2`, `LuckAdditive`, `ItemsV3`, `WeaponsV2` | Code : `WeightIncomeV2` n'a d'effet qu'avec la table 2 et change ses prix (`Config/Economy.luau:394-404`). Le DEV les joue ensemble (table 2 depuis le 26/11, 21 armes depuis le 01/12, poids pour tous les colis depuis le 06/12). | `EconomyBT` sans `WeightIncomeV2` = une table 2 aux prix non remis à l'échelle, jamais jouée. `EconomyBT` et `ItemsV3` convertissent les profils au chargement, dans les deux sens (`DataService.luau:699`, `:812`). |
| Renaissance | `Rebirth` (allumée), `EconomyBT`, `RebirthBT`, `HeistZoneReference`, `RebirthKeepAll` | Code : avec la table 2, la renaissance est coupée sans `RebirthBT` (`Economy.luau:417`). Le verrou « braquer la zone 6 » lit `BestHeistZone`, que seul `HeistZoneReference` crée (`RewardService.luau:981`, `UnboxService.luau:102`). | `EconomyBT` seul : la renaissance, allumée en PROD aujourd'hui, disparaît. `RebirthBT` sans `HeistZoneReference` : champ absent = zone 0, donc **refus « Rob the zone 6 first! » pour tout le monde, sans fin** (`RebirthService.luau:194-206`, `:533-540`). |
| Braquage sous surveillance | `GuardDayPatrol` → `GuardAlert` → `StoreStealth` → `HeistNoTimer`, `GuardInspect`, `GuardConeMatch`, `GuardNoticeTrot`, `StealthLightOnCarry`, `GuardLightCone`, `GuardFlashlight`, `ChaseOnTake` ; plus `GuardConeEdgeFix` et `StoreNoLateEntry` (absentes du tableau) | Commentaire : presque toutes disent « avec GuardAlert » ou « avec StoreStealth » (`Features.luau:1165` à `:1335`) ; pour `GuardLightCone`, c'est son test T-590 qui le dit. | Une fonction du bas sans `StoreStealth` ou `GuardAlert` ne fait rien, ou donne un mélange jamais joué. |
| Un seul vigile | `SingleChaser`, `StoreNoLateEntry` | Décision : avec un seul vigile par magasin, un joueur faible entrait derrière un joueur fort et repartait sans poursuite (L-618). Réponse C de Clément, accord de Cantin le 07/12 (L-635, L-637). | `SingleChaser` sans `StoreNoLateEntry` : la faille de L-618 est en PROD. |
| Tuto v3 | `TutorialV3`, `WeaponsV2`, `StoreStealth`, `TutorialV2` | Commentaire : l'étape 7 vend le Plunger (`WeaponsV2`), l'étape 3 suit le braquage sous surveillance (`Features.luau:1377`). | Sans `WeaponsV2` : repli sur la clé à molette et son don. Sans `StoreStealth` : étape 3 jamais jouée ainsi. |
| Poursuite V3 | `ChaseV3` → `ChaseContactReach`, `ChaseCloseFactor`, `ChaseRamp` | Code : la rampe et le facteur sont dans `Chase.V3` (`Chase.luau:377-396`). | Sans `ChaseV3`, la rampe et le facteur ne font rien. `ChaseContactReach` garderait une partie de son effet (portée de contact, `Features.luau:54`) : un mélange jamais joué. |
| Paliers Training | `RobuxShop` → `TrainingTiers` → `TrainingTiersNoX2`, `TrainingTierPicker` | Code : `TRAINING_NO_X2 = TRAINING_TIERS and …` (`Monetization.luau:201`), `TrainingPicker = … and TRAINING_TIERS` (`:388`). | `TrainingTiers` sans `TrainingTiersNoX2` : l'échelle ×2 → ×64 que Clément a refusée (L-634 : « le ×2 Training n'existe pas »). |
| Luck affichée par zone | `ZoneLuckScale` → `WheelStoreReveal`, `GiftStoreReveal`, `TruckBoxZoneLuck` | Commentaire : « il faut aussi ZoneLuckScale » (`Features.luau:1410`). | Les colis offerts, de la roue et du camion afficheraient une autre échelle que les rayons. |
| Chaînes d'affichage | `BdOutlines` → `BdOutlinesHub` → `BdOutlinesRarest` ; `UnboxCounterV2` → `UnboxCounterSteps` ; `StrikeFeel` → `HitVariants` → `MovingKickSwap` ; `GuardCatchRagdoll` → `GuardCatchRagdollOnly`, `CatchThrowV2` ; `ArmoredVanBurst` → `ArmoredVanV2` → `VanBillboardDistance` | Commentaire. | La fonction du bas seule ne fait rien. |
| Moitié serveur, moitié client | `ClientCosmetics`, `VanClientMotion`, `NightWallClientMotion`, `ShutterClientMotion`, `PadClientText`, `ClientMarkerSounds` | Le serveur arrête de faire, le client fait à sa place. Les deux doivent lire la même valeur. | Voir 5.2 : un client qui n'a pas reçu l'état en 10 s garde la valeur du fichier. Avec `ClientCosmetics` (lu une fois au démarrage, `CosmeticService.luau:234`), ce joueur ne verrait aucune aura ni aucun trail de la session. |

### 3.2 Fonctions « oui » qui butent sur un « non », une fonction éteinte ou un contenu manquant

| Fonction « oui » | Le problème | Preuve | V0 |
| --- | --- | --- | --- |
| `RobuxShop` et tout le lot 8 (13 fonctions) | `RobuxShop` est éteinte partout, DEV compris. C'est le seul « oui » sans variante `Dev`. Les tests disent « boutique Robux ouverte » sans dire comment on l'ouvre en DEV. | `Features.luau:23` ; T-360 demande de changer `src/` ; T-581, T-609 | Supposé : clé `Feature_RobuxShop` dans les Configs du jeu DEV. À confirmer par Cantin et à écrire dans les tests. |
| `RobuxCrate`, `ServerLuck` | Produits pas créés : Id à 0 en PROD et en DEV. La clé seule montre « Soon ». | `Monetization.luau:327-329`, `:423-425` | Éteintes au lancement. Créer les produits, écrire les Ids, republier, puis jouer T-214 et T-255. |
| `UnboxBoxClimb`, `ExclusiveShowcase` | Ne servent qu'à la caisse exclusive (montée du colis, socle du hub : « Soon » sans produit). | `Features.luau:473`, `:1008` ; T-519 | Suivent `RobuxCrate`. |
| `LuckModelV2` + `RobuxShop` | Les deux allumés, la dose « ×3 Luck » devient vendable (`Ready = LUCK_V2`). C'est un objet payant au hasard : règle de Roblox et questionnaire de maturité à revoir. La passation dit que ce produit est « une étape séparée ». | `Monetization.luau:81`, `:319` ; passation, section 2, point 12 | À vérifier avant d'allumer la boutique. Question pour Cantin. |
| `GuardFlashlight`, `GuardLightCone` | Remarques de Clément : « il faut d'abord ton modèle de lampe (L-623) », « il faut d'abord ton design du cône (L-624, L-628) ». Le code a une version grise. | tableau, colonne Remarque | Allumées quand Clément a livré, ou avec la version grise si Cantin l'accepte. |
| `TrainingTiers` | Son commentaire cite `TrainingX4` (« non »). Pas de dépendance : avec les paliers, `DoubleTraining` vaut ×4 par l'échelle. Mais il lui faut `TrainingTiersNoX2`, absente du tableau. Question L-639 ouverte (×2 Speed multiplié ou non ; V0 multiplié). | `Monetization.luau:245-262` | Ajouter `TrainingTiersNoX2` en « oui ». |
| `HugeWeightSize`, `BoxFitsItem`, `AntiTheftTag`, `DisplayPlaceMoment` | Leurs tests se jouent sur DEV, où les 4 fonctions de taille « non » sont allumées (`DisplayRaritySize`, `BiggerTrophies`, `RaritySizeEverywhere`, `RarestFloat`). En PROD, les objets exposés n'auront pas ces tailles. | tableau ; `Features.luau:630` (le code prévoit le cas « même sans RaritySizeEverywhere ») | Voir 3.3 : rejouer ces tests avec les 17 « non » éteints. |
| `ChaseOnTake` | Elle annule la « discrétion » voulue par Clément le 05/12 (un objet pris hors de la vue du vigile ne le fait pas partir). Avec elle, le vigile part à chaque prise, grâce de 0 s. | `Features.luau:1270` ; `Config/Guards.luau:166` ; T-598 | Garder (demande de Cantin du 05/12). Le dire à Clément. |
| `WeightAllBoxes` | V0 prise sans Cantin : le revenu des objets offerts suit leur poids, en moyenne ×11,6 (médiane ×1,26). Remarque du tableau : « Cantin confirme ». Pas encore confirmé. | passation, V0 n° 1 ; T-606 | Oui si Cantin confirme après T-606. Sinon `Feature_WeightAllBoxes` reste absent. |
| `WeeklyNoPrivate` | Son test (T-361) se joue en PROD, serveurs privés ouverts. Impossible avant la sortie. | T-361 | Éteinte au lancement ; garder les serveurs privés fermés (publication-prod, « points à vérifier », n° 4). |
| `HeistTension` | Son test (T-303) dit « le chrono reste visible ». `HeistNoTimer` (oui) cache le chrono HEIST. | `Features.luau:1282` | Mettre T-303 à jour. |
| `PvPChaseFeel` | Cite `Bodyguards` (« non »). Sans effet : repli prévu sur l'avatar du bot ou du propriétaire. | `Features.luau:1118` | Rien à faire. |

### 3.3 Fonctions « non »

- **Aucune fonction « non » n'est allumée en PROD.** Rien à éteindre en PROD.
- **17 fonctions « non » sont allumées en DEV et en TEST** : `TrainingX4`, `Traps`, `NewTraps`, `CameraRadar`, `Cameras`, `ShopGlassThrow`, `NoIntactDoorEject`, `ShopInsideBackWall`, `EquipBestOrder`, `DisplayRaritySize`, `BiggerTrophies`, `RaritySizeEverywhere`, `RarestFloat`, `ShopDefenseMark`, `ShopLockGate`, `GlassHealthBar`, `Lockpick`.
  - Conséquence : Cantin, Clément et les testeurs jouent un jeu qui n'est pas celui de la sortie. Aucun test n'a été joué dans la configuration exacte de la PROD.
  - V0 : avant les séances, éteindre ces 17 sur le DEV (clés `Feature_<Nom>Dev = false` dans les Configs du jeu DEV, sans toucher `src/`), ou au moins jouer une répétition finale dans cette configuration (section 4.4).
- **7 fonctions « non » sont éteintes partout** : `PlayerCollision`, `ArmoredVanBanner`, `NightRefillSpread`, `Bodyguards`, `DoorGuard`, `UnboxSilhouettesPrevZone`, `StoreReqSigns`. Cohérent.
- **2 « non » sont des correctifs** : `NoIntactDoorEject` (plus de sortie forcée d'une boutique à la porte intacte) et `ShopInsideBackWall` (plus de vol à travers le mur du fond). Clément écrit lui-même : « c'est un correctif : Cantin peut le garder ». V0 : **oui** pour les deux, test T-351 (à deux). Question pour Cantin.

### 3.4 Fonctions déjà allumées en PROD : 22 sur 30 ont encore des tests ouverts

La règle C2 dit : en PROD, seul ce qui a passé un test humain est allumé. Ces 22 fonctions sont allumées et ont encore des tests ouverts reliés (liens du script, pas tous justes).

| Fonction allumée en PROD | Tests ouverts reliés |
| --- | --- |
| `Rebirth` | T-189, T-190, T-195, T-212, T-213, T-271, T-605 |
| `NightCycle` | T-390 |
| `FortuneTower` | T-058 |
| `WeeklyChest` | T-246, T-247, T-248, T-439, T-466 |
| `WitnessCrowd` | T-087, T-178, T-540 |
| `Quests` | T-249 |
| `Wheel` | T-076, T-249, T-443 |
| `HeistPartnerBonus` | T-195 |
| `UiAttrFx` | T-254, T-301 |
| `FramewispFx` | T-257, T-368, T-417, T-423, T-449 |
| `ShopSpy` | T-259 |
| `ExperienceNotifications` | T-279, T-280 |
| `IndexMutations` | T-279, T-280, T-298 |
| `ShopFloor2` | T-111, T-190, T-282 |
| `ArmoredVan` | T-284, T-397, T-445, T-465, T-558 |
| `WeeklyLeaderboards` | T-284 |
| `Analytics` | T-293 |
| `FittingRoom` | T-287, T-297, T-425, T-540 |
| `Gamepad` | T-292 |
| `SafeZoneSpeed` | T-317 |
| `DenounceRecover` | T-320 |
| `TutorialSkipInStudio` | T-596 |

Les 8 autres n'ont aucun test relié : `RobuxShopPreview`, `Index`, `AntiCheat`, `TruckEvent`, `Settings`, `Badges`, `FittingRoomOffInTest`, `LeaderboardHideDevs`.

V0 : les garder allumées (Clément n'a mis aucun « non » dans cette partie), et trier leurs vieux tests avec Cantin. Question pour Cantin : veut-il en éteindre une au lancement (par exemple `FortuneTower`, dont le test T-058 est toujours ouvert) ?

### 3.5 Tableau et `Features.luau`

- **Fonctions du tableau qui n'existent plus dans `Features`** : aucune (198 sur 198 retrouvées).
- **Interrupteurs de `Features` absents du tableau** : 3 fonctions (6 lignes), ajoutées le 07/12 après le remplissage de Clément (11 h 24).

| Interrupteur | Ce qu'il fait | Demandé par | Test | Faut-il redemander ? |
| --- | --- | --- | --- | --- |
| `StoreNoLateEntry` (`Features.luau:1186`, à chaud) | Après les 10 s du chrono, plus personne n'entre dans un magasin PNJ | Réponse C de Clément à L-618 ; accord de Cantin le 07/12 (L-637) | T-607 | Non. V0 **oui** : sa décision est déjà écrite, et la remarque de Clément sur `StoreStealth` et `SingleChaser` la suppose. |
| `GuardConeEdgeFix` (`Features.luau:1324`, à chaud) | Deux correctifs de détection : bout du cône, seuil du magasin | Cantin, 07/12 (« oui les 2 ») | T-608 | Non pour Clément (correctif). V0 **oui**, à confirmer par Cantin après T-608. |
| `TrainingTiersNoX2` (`Features.luau:1074`) | Les paliers Training vont de ×4 à ×64 ; ×2 Speed reste une offre à part | Clément, 07/12 (L-634) | T-609 | Non pour le « oui » (c'est sa demande). La question L-639 (×2 Speed multiplié ou non) est déjà posée à Clément. |

- **`LockpickOnOpen`** : annoncé dans L-637, pas encore dans le code. À ajouter au tableau en « non » quand il arrive.
- **Les interrupteurs du 06/12** (`GuardNoticeTrot`, `GuardConeMatch`, `OneWindowAtATime`, `WeightAllBoxes`, `SettingsFix`, `VanBillboardDistance`, `ShopTabHitFix`, `StealthLightOnCarry`, `ClientMarkerSounds`, `ClientCosmetics`, `GuardNavV2`, `GuardPatrolSmooth`, `UnboxItemRoll`) **sont dans le tableau**, tous en « oui » de Clément. `RebirthBTDev` y est avec `RebirthBT`. `TutorialSkipInStudio` est dans la partie « déjà allumées » (Studio seulement). Rien à redemander.
- À noter : 115 des 144 « oui » sont dans la rubrique « Autres », décrites par le commentaire brut du code. Clément les a acceptées en bloc. Cantin décide en dernier (L-544, étape 3).
- À faire par le chef : relancer `tools/ironix/tableau-lancement.py` pour que les 3 nouvelles lignes apparaissent et que T-604 sorte des « tests ouverts ».

### 3.6 Questions pour Cantin, avec une V0

| N° | Question | V0 |
| --- | --- | --- |
| 1 | Le jour J, comment allumer : tout par des clés `Feature_X`, ou l'économie dans le fichier ? | Lot 1 (économie, catalogue) écrit dans `Config/Features` à la publication du jour J ; le reste par clés. Raison en 5.2. |
| 2 | `ChaseRamp` en zones 3 et 6 seulement, ça va pour la sortie ? | Oui, tel quel. |
| 3 | `WeightAllBoxes` : les objets offerts rapportent en moyenne ×11,6. Voulu ? | Oui, après T-606. |
| 4 | `NoIntactDoorEject` et `ShopInsideBackWall` : « non » de Clément, mais ce sont des correctifs. | Oui pour les deux. |
| 5 | Les 3 absentes du tableau. | Oui pour les trois. |
| 6 | Boutique Robux au jour J : avec ou sans la caisse exclusive, la Server Luck et ×3 Luck ? | Boutique oui ; caisse et Server Luck plus tard (produits à créer) ; ×3 Luck à vérifier (3.2). |
| 7 | Les 17 « non » encore allumés sur DEV et TEST. | Les éteindre sur DEV avant les séances. |
| 8 | Les 22 fonctions déjà allumées avec des tests ouverts. | Les garder ; trier leurs tests. |
| 9 | `GuardInspect` : clore T-588 sur la foi du verdict de T-604 ? | Oui si Cantin confirme. |
| 10 | `WeeklyNoPrivate` : test impossible avant la sortie. | Éteinte ; serveurs privés fermés. |
| 11 | `ChaseOnTake` annule la discrétion de Clément. | Garder ; informer Clément. |
| 12 | `GuardFlashlight` et `GuardLightCone` : sortir avec la version grise si Clément n'a pas livré ? | Non : attendre sa livraison, comme il l'écrit. |

---

## 4. Les tests à jouer avant la sortie

### 4.1 D'abord, le tri (proposition)

Le tableau relie 163 tests ouverts aux fonctions « oui ». Après relecture :

| Sort | Nombre | Tests |
| --- | --- | --- |
| Retenus | 140 | dans les séances ci-dessous |
| Ajoutés (le script ne les avait pas reliés) | 9 | T-502, T-567, T-572, T-573, T-574, T-598, T-607, T-608, T-609 |
| **Total à jouer** | **149** | 92 Cantin, 57 Clément |
| Passé depuis le tableau | 1 | T-604 (Cantin, 07/12) |
| Dépassés, à retirer ou à fusionner | 11 | T-222 → T-545, T-544, T-594 ; T-378 et T-379 → T-446 et T-593 ; T-388 → T-447 ; T-397 → T-445 ; T-428 → T-561 (il le dit : « reprend T-428 ») ; T-452 → T-527 et T-541 ; T-454 → T-546 ; T-458 (parle de `Unbox_Slam` et de la téléportation, retirés par l'ouverture v5, `Features.luau:531`) ; T-576 (ancien crochetage) ; T-585 → T-598 (dit « 1,5 s » ; la grâce est à 0, `Guards.luau:166`) |
| Doublon probable | 1 | T-368 → T-449 et T-423 (ITEM SECURED) |
| À retirer le jour où la fonction s'allume | 1 | T-150 (« ce test reste celui du PROD » tant que `TreadmillGainPops` est éteint) |
| Mal reliés : ils ne testent pas la fonction | 9 | T-134, T-139, T-141, T-195, T-220, T-232 (reliés à `RobuxCrate`) ; T-349 (relié à `SkillTreePhoneZoom`) ; T-350 (relié à `ItemsV3` et `ChaseV3`, cités comme exemples) ; T-514 (jambes pendant le portage, relié à `HitVariants`, `ToolIdle` et `MovingKickSwap`). T-141 cite `Features.NewAuras`, retiré du code. T-195 et T-350 restent utiles ailleurs (section 4.4). |

**22 tests retenus sont à mettre à jour avant d'être joués** : T-054, T-133, T-161, T-241, T-243, T-303, T-325, T-335, T-360, T-362, T-364, T-446, T-451, T-457, T-459, T-460, T-549, T-550, T-568, T-569, T-580, T-581. La raison est dans la dernière colonne de chaque tableau.

« À jour » veut dire : rien de contraire trouvé dans le code ni dans les décisions récentes. Ce n'est pas une relecture mot à mot de chaque test.

**2 tests sont bloqués** : T-214 (produits Server Luck pas créés) et T-361 (se joue en PROD, serveurs privés ouverts).

**La colonne « Qui » de la liaison n'est pas à jour** pour les tests d'avant le 28/11 (« Ironix, seul »…). Règle de Cantin (L-542) : rendu visuel et animations pour Clément, le reste pour Cantin. C'est cette règle qui range les tests ci-dessous.

### 4.2 Les séances de Cantin, dans l'ordre

Ordre : la séance qui touche le plus de fonctions « oui » pas encore touchées passe en premier. Dans chaque séance, le test qui valide le plus de fonctions passe en premier.

| Ordre | Séance | Tests | Durée estimée | Fonctions « oui » touchées (nouvelles) |
| --- | --- | --- | --- | --- |
| 1 | Seul, PC : vigile, braquage, poursuite | 22 | 2 h 45 | 29 |
| 2 | À deux joueurs | 18 | 3 h | 23 de plus |
| 3 | Seul, PC : colis, luck, poids | 19 | 2 h 40 | 20 de plus |
| 4 | Seul, PC : profil neuf, économie, progression | 14 | 2 h 20 | 17 de plus |
| 5 | Seul, PC : boutique Robux allumée | 8 | 1 h | 11 de plus |
| 6 | Téléphone | 4 | 30 min | 4 de plus |
| 7 | Jeu publié, hors Studio | 5 | 50 min, hors attentes | 3 de plus |
| 8 | Studio DEV avec logs | 2 | 25 min | 2 de plus |
| | **Total Cantin** | **92** | **environ 13 h 30** | **109** |

Conseil : jouer la séance 8 (logs) au début de la séance 1. C'est le même magasin (la Supérette, de jour) et la suite directe de T-604.

Le compte porte sur 147 fonctions : les 144 du tableau et les 3 absentes (V0 « oui »). Les 38 autres : 34 n'ont que des tests de Clément (4.3), 2 n'ont aucun test (4.4), et 2 ont leur test déjà passé (`GuardNoticeTrot`, `GuardConeMatch`). `ChaseRamp`, dont les tests sont passés, est rejouée avec `ChaseCloseFactor` par T-552.

#### Séance 1 — Seul, PC, DEV : vigile, braquage, poursuite (22 tests, environ 2 h 45)

Ferme presque tout le lot « braquage sous surveillance » (26 fonctions) et le lot « poursuite » (11).

| Test | Ce qu'il vérifie | Fonctions « oui » validées | Nb | Durée estimée | Qui (liaison) | Encore à jour ? |
| --- | --- | --- | --- | --- | --- | --- |
| T-550 | Vigile qui traverse son rideau, un seul vigile par magasin, ressenti PvP | `SingleChaser`, `GuardThroughShutter`, `PvPChaseFeel` | 3 | 15 min | Cantin | À mettre à jour : point 2 : L-615 répondu (A) et L-635 codé ; le point à deux se joue avec T-607 |
| T-552 | Poursuite 2 fois plus serrée sous le panneau (zone 6, puis une autre zone) | `ChaseV3`, `ChaseCloseFactor`, `ChaseRamp` | 3 | 15 min | Cantin | À jour |
| T-590 | Cône de lumière du vigile (PC, puis téléphone) | `GuardAlert`, `StoreStealth`, `GuardLightCone` | 3 | 10 min | Cantin | À jour. Note : design du cône attendu de Clément (L-624, L-628) |
| T-457 | Capture de jour : ragdoll seul, projection selon la vitesse | `GuardCatchRagdollOnly`, `CatchThrowV2` | 2 | 10 min | Clément | À mettre à jour : ses portées (45, 90, 135 studs) sont divisées par 2 depuis le 06/12 (T-595) ; colonne Qui = Clément, mais Cantin juge (demande du 02/12) |
| T-500 | Capture du vigile seulement au contact (zones 1 et 3) | `ChaseV3`, `ChaseContactReach` | 2 | 10 min | Cantin | À jour |
| T-522 | Prise refusée qui s'arrête ; plus de dégâts une fois attrapé (de nuit) | `NoHitWhenCaught`, `GrabRefusedStop` | 2 | 10 min | Cantin | À jour |
| T-546 | Tenue des outils sur l'épaule, coups lourds en mouvement | `ToolIdle`, `MovingKickSwap` | 2 | 5 min | Cantin | À jour |
| T-580 | Braquage sous surveillance : parcours complet (seul), séquence A/B (à deux) | `GuardAlert`, `StoreStealth` | 2 | 20 min | Cantin + un 2e joueur | À mettre à jour : point 5 : grâce de 1,5 s passée à 0 (`Guards.luau:166`) ; point 7 : B n'entre plus après les 10 s (T-607) |
| T-582 | Braquage sans chrono HEIST, musique et respiration | `StoreStealth`, `HeistNoTimer` | 2 | 5 min | Cantin | À jour |
| T-593 | Ronde fluide du vigile | `GuardDayPatrol`, `GuardPatrolSmooth` | 2 | 3 min | Cantin | À jour |
| T-595 | Ragdoll de la capture 2 fois moins fort | `GuardCatchRagdoll`, `CatchThrowV2` | 2 | 5 min | Cantin | À jour |
| T-534 | Témoins traversables dans le couloir | `WitnessGhost` | 1 | 3 min | Cantin | À jour |
| T-540 | Passants du marché avec caddie (zone 1, de jour) | `Passersby` | 1 | 5 min | Cantin | À jour |
| T-541 | 3 coups par arme lourde, son et arrêt sur image | `HitVariants` | 1 | 5 min | Cantin | À jour |
| T-556 | Passants sans nom au-dessus de la tête | `Passersby` | 1 | 2 min | Cantin | À jour |
| T-568 | Vigile de ronde en alerte : jauge, « ! », poursuite | `GuardAlert` | 1 | 10 min | Cantin | À mettre à jour : la partie « discrétion » est annulée par `ChaseOnTake` (grâce 0, T-598) ; le « ? » n'apparaît plus qu'au repérage (T-604) |
| T-583 | Pas de colis à travers une étagère | `ShelfSight` | 1 | 5 min | Cantin | À jour |
| T-584 | Lampe torche en main du vigile, de jour et de nuit | `GuardFlashlight` | 1 | 5 min | Cantin | À jour. Note : modèle de lampe de Clément pas livré (L-623) : version grise du code |
| T-588 | Vigile qui inspecte le dernier endroit aperçu | `GuardInspect` | 1 | 10 min | Cantin | À jour. Note : le verdict de T-604 dit déjà « inspection validée » : à clore avec Cantin |
| T-598 | Poursuite directe après la prise (grâce 0) | `ChaseOnTake` | 1 | 3 min | Cantin | À jour |
| T-600 | Image claire une fois l'objet pris | `StealthLightOnCarry` | 1 | 3 min | Cantin | À jour |
| T-603 | Une vitrine à la fois | `OneWindowAtATime` | 1 | 5 min | Cantin | À jour |

#### Séance 2 — À deux joueurs, ou Studio « Clients and Servers » à 2 (18 tests, environ 3 h)

| Test | Ce qu'il vérifie | Fonctions « oui » validées | Nb | Durée estimée | Qui (liaison) | Encore à jour ? |
| --- | --- | --- | --- | --- | --- | --- |
| T-548 | Trafic réseau allégé : plaques, inventaire, vitrines, tapis | `PadClientText`, `GuardGaitThrottle`, `OwnerInventoryState`, `WindowHPNear`, `TrainTapSkip` | 5 | 15 min | Cantin et un 2e joueur | À jour |
| T-446 | Capture en ragdoll dehors, objet repris par un 2e joueur | `GuardScale`, `GuardDayPatrol`, `GuardCatchRagdoll` | 3 | 10 min | Clément et un 2e joueur | À mettre à jour : L-501 est répondu et codé (T-457) : il reste la reprise par un 2e joueur ; taille ×1,5 et ronde déjà vues OK par Cantin le 28/11 |
| T-547 | Fourgon, mur de nuit et rideaux animés chez chaque joueur | `VanClientMotion`, `NightWallClientMotion`, `ShutterClientMotion` | 3 | 15 min | Cantin et un 2e joueur | À jour |
| T-355 | Feux d'artifice et annonce d'un objet de grande valeur | `SecuredFireworks`, `ValueAnnounce` | 2 | 10 min | Ironix | À jour |
| T-445 | Fourgon blindé V2 cassé à plusieurs (paliers, 12 colis) | `ArmoredVanBurst`, `ArmoredVanV2` | 2 | 15 min | Clément et un 2e joueur | À jour |
| T-161 | Alerte de vol entre deux joueurs (bannière, sirène, flèche) | `StealMusic` | 1 | 10 min | Ironix et Clément | À mettre à jour : écrit du 17/11 au 26/11 : à relire |
| T-214 | Chance du serveur achetée en Robux, vue par les deux joueurs | `ServerLuck` | 1 | 15 min | Ironix | Bloqué : produits ServerLuck2, 4 et 8 pas créés (Id 0) |
| T-334 | Musique du vol, de la victime, du braquage d'une boutique | `StealMusic` | 1 | 10 min | Clément et Ironix | À jour |
| T-351 | Intrus dans une boutique, contour rouge vu par la victime seule | `StolenOutlineVictimOnly` | 1 | 10 min | Ironix | À jour |
| T-367 | Feux d'artifice de la zone safe vus par les deux joueurs | `SecuredFireworks` | 1 | 5 min | Ironix et Clément | À jour |
| T-395 | Son de victoire entendu par l'autre joueur | `ServerWinSound` | 1 | 5 min | Clément et Cantin | À jour |
| T-435 | Batte libre dans le couloir, ragdoll du joueur frappé | `BatFreePvP` | 1 | 5 min | Ironix | À jour |
| T-518 | Panneaux d'amélioration vus par leur seul propriétaire | `OwnSignsOnly` | 1 | 5 min | Cantin et un 2e joueur | À jour |
| T-565 | Seuils du fourgon blindé réglés pour 3 joueurs bien équipés | `ArmoredVanV2` | 1 | 20 min | Cantin | À jour |
| T-567 | Batte qui rate moins sur une cible qui court | `BatReachV2` | 1 | 5 min | Cantin | À jour |
| T-591 | Sons des PNJ joués chez les joueurs proches | `ClientMarkerSounds` | 1 | 10 min | Cantin et un 2e joueur | À jour |
| T-592 | Auras et trails construits chez chaque joueur | `ClientCosmetics` | 1 | 10 min | Cantin et un 2e joueur | À jour |
| T-607 | Plus d'entrée dans un magasin après les 10 s | `StoreNoLateEntry` | 1 | 5 min | Cantin et un 2e joueur | À jour |

T-565 est réglé pour 3 joueurs. T-445 demande « plusieurs » joueurs. T-580 a aussi une partie à deux (séquence A/B), à jouer ici après sa mise à jour.

#### Séance 3 — Seul, PC, DEV : colis, luck, poids (19 tests, environ 2 h 40)

| Test | Ce qu'il vérifie | Fonctions « oui » validées | Nb | Durée estimée | Qui (liaison) | Encore à jour ? |
| --- | --- | --- | --- | --- | --- | --- |
| T-451 | Compteur de chance en K, M, B avec une très grosse chance (admin) | `UnboxHitLuck`, `LuckTiers`, `ServerLuck` | 3 | 10 min | Cantin | À mettre à jour : dit attendre le panneau admin d'a527 : il existe |
| T-442 | Poids V2 et chance additionnée (×3 et ×2 = ×5), rythme des zones 1 à 3 | `WeightIncomeV2`, `LuckAdditive` | 2 | 15 min | Clément ou Cantin | À jour |
| T-535 | Luck affichée à l'échelle de la zone, avec et sans luck achetée | `UnboxHitLuck`, `ZoneLuckScale` | 2 | 5 min | Cantin | À jour |
| T-538 | Colis offerts à l'échelle de leur zone | `ZoneBoxEverywhere`, `GiftStoreReveal` | 2 | 5 min | Cantin | À jour |
| T-544 | Voile de rareté et compteur v2 | `RarityVeil`, `UnboxCounterV2` | 2 | 5 min | Cantin | À jour |
| T-594 | Défilement d'objets à l'ouverture (Natural, Normal, Feint), PC puis téléphone | `UnboxV5`, `UnboxItemRoll` | 2 | 15 min | Cantin | À jour |
| T-362 | Colis de zone au camion, à la Fortune Tower, aux cadeaux J2 et J4 | `ZoneBoxEverywhere` | 1 | 15 min | Ironix | À mettre à jour : dit « J7 = objet Épique » : avec `RewardsV2`, J7 = colis de la zone suivante (T-551) |
| T-384 | Poids et mutations : 20 colis, lourd contre léger | `WeightIncomeV2` | 1 | 15 min | Clément ou Cantin | À jour |
| T-492 | Prochain colis choisi par l'admin | `AdminForceUnbox` | 1 | 5 min | Cantin | À jour |
| T-493 | Étiquettes TITAN et COSMIC, poids en « K kg » | `WeightTail` | 1 | 5 min | Cantin | À jour |
| T-494 | Colis « ZONE N » du camion et du fourgon | `BoxZoneTag` | 1 | 10 min | Cantin | À jour |
| T-502 | Colis offert ouvert hors du gros cadeau | `RevealSpotOutside` | 1 | 5 min | Cantin | À jour |
| T-521 | Gros objets : pose, reprise et vol d'un objet de 10 000 kg | `HugeWeightSize` | 1 | 10 min | Cantin | À jour |
| T-530 | Colis gagné à la roue : compteur et cote à l'échelle de la zone | `WheelStoreReveal` | 1 | 5 min | Cantin | À jour |
| T-542 | Carte de révélation v2, ligne par ligne | `RevealCardV2` | 1 | 5 min | Cantin | À jour |
| T-545 | Ouverture v5 (plus de bond, masse, charge selon la rareté) | `UnboxV5` | 1 | 10 min | Cantin | À jour |
| T-555 | Luck des colis du camion et du fourgon à l'échelle de leur zone | `ZoneLuckScale` | 1 | 5 min | Cantin | À jour |
| T-586 | Luck des colis du camion (zone 4) et du fourgon | `TruckBoxZoneLuck` | 1 | 5 min | Cantin | À jour |
| T-606 | Poids pour tous les colis (roue, cadeaux, camion, caisse) | `WeightAllBoxes` | 1 | 10 min | Cantin | À jour |

#### Séance 4 — Seul, PC, DEV : profil neuf, économie, progression (14 tests, environ 2 h 20)

T-589, T-569 et T-551 demandent un profil neuf : les jouer d'une traite, dans cet ordre.

| Test | Ce qu'il vérifie | Fonctions « oui » validées | Nb | Durée estimée | Qui (liaison) | Encore à jour ? |
| --- | --- | --- | --- | --- | --- | --- |
| T-551 | Aperçu du cadeau, zone de référence, J7 (profil neuf) ; événements au Creator Hub 24 h après | `HeistZoneReference`, `RewardsV2`, `GiftPreview`, `RetryAfterCatch`, `HeistSecuredEvent` | 5 | 15 min | Cantin | À jour |
| T-605 | Renaissance de la nouvelle économie (verrou zone 6, seul l'argent part) | `EconomyBT`, `RebirthBT`, `RebirthKeepAll`, `HeistZoneReference` | 4 | 10 min | Cantin | À jour |
| T-539 | 21 armes dans la boutique d'armes, achat du Plunger et de la poêle | `EconomyBT`, `WeaponsV2` | 2 | 10 min | Cantin | À jour |
| T-549 | Renaissance « seul l'argent part », carte Training, J2 et J5 | `RebirthKeepAll`, `RewardsV2` | 2 | 10 min | Cantin | À mettre à jour : point 1 : la renaissance n'est plus coupée au DEV (T-605) ; point 2 : repris par T-581 et T-609 |
| T-589 | Tuto v3 en entier (profil neuf) | `WeaponsV2`, `TutorialV3` | 2 | 15 min | Cantin | À jour |
| T-241 | Prix ressentis de la zone 1 à la zone 4 | `EconomyBT` | 1 | 30 min | Ironix | À mettre à jour : les prix cités sont ceux de la table 1 ; à rejouer en table 2 avec les 21 armes |
| T-243 | Prix affichés dans l'arbre d'améliorations | `EconomyBT` | 1 | 5 min | Ironix | À mettre à jour : écrit du 20/11 au 26/11 : à relire |
| T-440 | Le propriétaire ne traverse plus ses vitres | `OwnerSolidWalls` | 1 | 5 min | Clément ou Ironix | À jour |
| T-474 | Vrai écran de chargement (normal, lent, Skip) | `LoadingReal` | 1 | 10 min | Cantin | À jour |
| T-520 | Récompenses du jour : montant affiché = montant reçu | `RewardsRealGain` | 1 | 5 min | Cantin | À jour |
| T-557 | Bulles du tapis sans « ×2 » (avec un trail) | `TreadmillGainPops` | 1 | 3 min | Cantin | À jour |
| T-569 | Tuto lisible (objectif en une ligne, cibles encadrées), compte neuf | `TutorialV2` | 1 | 15 min | Cantin | À mettre à jour : d'avant le tuto v3 (étapes 3, 7, 9 changées) : à jouer avec T-589 |
| T-573 | Bannière d'événement qui ne revient plus figée | `EventBannerResync` | 1 | 5 min | Cantin | À jour |
| T-574 | Panneau du tapis dans la même unité que le HUD | `TreadmillSignShown` | 1 | 3 min | Cantin | À jour |

#### Séance 5 — Seul, PC, DEV : boutique Robux allumée (8 tests, environ 1 h)

Condition : la boutique allumée sur le DEV (3.2). T-448 demande un vrai achat Robux.

| Test | Ce qu'il vérifie | Fonctions « oui » validées | Nb | Durée estimée | Qui (liaison) | Encore à jour ? |
| --- | --- | --- | --- | --- | --- | --- |
| T-581 | Carte Training et « View all tiers » | `TrainingTiers`, `TrainingTierPicker`, `RobuxPriceStrict` | 3 | 10 min | Cantin | À mettre à jour : dit « liste ×2 à ×64 » : ×4 à ×64 avec `TrainingTiersNoX2` (T-609) |
| T-255 | Scène d'ouverture de la caisse exclusive (attribut `MonetizationTest`, en Studio) | `RobuxCrate`, `UnboxBoxClimb` | 2 | 10 min | Clément ou Ironix | À jour |
| T-319 | Places bonus de l'étage avec le gamepass +4 Displays | `RobuxShop`, `ExtraStandsGate` | 2 | 5 min | Ironix | À jour |
| T-360 | Boutique Robux de L-351 (cartes, Open Now, +4 Displays, classement privé) | `RobuxShop`, `ExtraStandsGate` | 2 | 15 min | Ironix | À mettre à jour : demande de changer `src/` ; « ×4, pas ×8, avec ×2 Speed » contredit L-634 et L-639 |
| T-609 | Paliers Training sans ×2 (×4 à ×64) | `TrainingTiers`, `TrainingTiersNoX2` | 2 | 5 min | Cantin | À jour |
| T-366 | Dose ×3 Luck de 30 min (attribut de test, Studio) | `LuckModelV2` | 1 | 5 min | Ironix | À jour |
| T-448 | Open Now par E sur un objet sous antivol (vrai achat) | `OpenNowOnLocked` | 1 | 5 min | Ironix ou Cantin | À jour |
| T-599 | Onglets de la boutique Robux cliquables jusqu'au bord (PC, puis téléphone) | `ShopTabHitFix` | 1 | 5 min | Cantin | À jour |

#### Séance 6 — Téléphone (4 tests, environ 30 min)

S'y ajoutent les parties « téléphone » de 3 tests des autres séances : T-590 (cône), T-594 (défilement), T-599 (onglets).

| Test | Ce qu'il vérifie | Fonctions « oui » validées | Nb | Durée estimée | Qui (liaison) | Encore à jour ? |
| --- | --- | --- | --- | --- | --- | --- |
| T-415 | Arbre zoomé sur la dernière tuile, au téléphone | `SkillTreePhoneZoom` | 1 | 5 min | Ironix | À jour |
| T-572 | Colonnes tactiles du HUD au téléphone | `HudTouchRails` | 1 | 5 min | Cantin | À jour |
| T-601 | Jauge du fourgon selon la distance (PC, puis téléphone) | `VanBillboardDistance` | 1 | 10 min | Cantin | À jour |
| T-602 | Réglages qui marchent (PC, puis téléphone) | `SettingsFix` | 1 | 10 min | Cantin | À jour |

#### Séance 7 — Jeu publié, hors Studio (5 tests, environ 50 min hors attentes)

T-444 demande une absence de plus de 3 h. T-467 demande deux serveurs.

| Test | Ce qu'il vérifie | Fonctions « oui » validées | Nb | Durée estimée | Qui (liaison) | Encore à jour ? |
| --- | --- | --- | --- | --- | --- | --- |
| T-054 | Compte neuf sur le DEV publié : profil vide, départ du tuto | `EconomyBT` | 1 | 10 min | Ironix | À mettre à jour : écrit du 14/11 au 26/11 (tuto d'avant la v3) : à relire |
| T-361 | Serveurs privés hors des classements de la semaine | `WeeklyNoPrivate` | 1 | 10 min | Ironix | Bloqué : se joue en PROD, serveurs privés ouverts : impossible avant la sortie |
| T-364 | Badges des 4 derniers Ids sur le DEV publié | `RebirthBT` | 1 | 10 min | Ironix | À mettre à jour : dit que la renaissance est coupée au DEV : plus vrai depuis `RebirthBTDev` (06/12) |
| T-444 | Gains hors ligne plafonnés à 2 h (absence de plus de 3 h) | `SkillOfflineTime` | 1 | 10 min | Clément ou Cantin | À jour |
| T-467 | Annonce d'un gros objet d'un serveur à l'autre (deux serveurs) | `CrossServerAnnounce` | 1 | 10 min | Clément | À jour |

#### Séance 8 — Studio DEV avec logs : Cantin joue, Claude lit les logs (2 tests, environ 25 min)

| Test | Ce qu'il vérifie | Fonctions « oui » validées | Nb | Durée estimée | Qui (liaison) | Encore à jour ? |
| --- | --- | --- | --- | --- | --- | --- |
| T-597 | Déplacement des vigiles V2 : parcours avec repères, off puis on | `GuardNavV2` | 1 | 15 min | Cantin | À jour |
| T-608 | Bout du cône et seuil du magasin | `GuardConeEdgeFix` | 1 | 10 min | Cantin | À jour |

### 4.3 Les tests de Clément : rendu visuel et animations (57 tests, environ 5 h 35)

34 fonctions « oui » ne dépendent que de ces tests : `ItemsV3`, `SkillBoxLuck`, `TreadmillCasino`, `UnboxLuckClimb`, `UnboxClimbMatchesItem`, `UnboxCounterSteps`, `BoxFitsItem`, `UnboxSpacingV2`, `UnboxToolGrip`, `MutationTextureTint`, `AntiTheftTag`, `HeistTension`, `SecuredCardV2`, `SafeLineFlash`, `DawnBoxAnnounce`, `ShopInfoSafeZone`, `BdOutlines`, `BdOutlinesHub`, `BdOutlinesRarest`, `TreadmillLock`, `PadPredict`, `InventoryScreen`, `PanelFocus`, `RewardsClaimedGrey`, `GainFlyToCounter`, `DisplayPlaceMoment`, `HeldIncomeAll`, `HeldItemHandGrip`, `StrikeFeel`, `BotWalk`, `AuraCarryMode`, `SignAtUpgrade`, `ShopBackPieceOffset`, `ExclusiveShowcase`.

20 autres fonctions ont un test de Clément et un test de Cantin.

| Test | Ce qu'il vérifie | Fonctions « oui » validées | Nb | Durée estimée | Qui (liaison) | Encore à jour ? |
| --- | --- | --- | --- | --- | --- | --- |
| T-356 | Arbre : tuiles Box Luck et Offline Time | `LuckModelV2`, `SkillOfflineTime`, `SkillBoxLuck` | 3 | 10 min | Clément | À jour |
| T-450 | Gains : billets, pose, « $/s » de l'objet tenu par l'autre joueur | `GainFlyToCounter`, `DisplayPlaceMoment`, `HeldIncomeAll` | 3 | 10 min | Clément et un 2e joueur | À jour |
| T-524 | Compteur « ×N LUCK » et voile de rareté (rendu) | `LuckTiers`, `RarityVeil`, `UnboxCounterV2` | 3 | 10 min | Clément | À jour |
| T-299 | Annonce « box in Zone N » au lever du jour, panneaux des boutiques | `DawnBoxAnnounce`, `ShopInfoSafeZone` | 2 | 10 min | Clément | À jour |
| T-357 | Montée de rareté du colis pendant les coups (rayon et caisse exclusive) | `UnboxClimbMatchesItem`, `UnboxBoxClimb` | 2 | 10 min | Clément | À jour |
| T-383 | Contours seulement dans le hub | `BdOutlines`, `BdOutlinesHub` | 2 | 5 min | Clément | À jour |
| T-407 | Offres Robux au bon moment, objet exclusif géant (compte de test) | `RobuxShop`, `OpenNowOnLocked` | 2 | 15 min | Clément | À jour |
| T-449 | ITEM SECURED et flash par rareté | `SecuredCardV2`, `SafeLineFlash` | 2 | 10 min | Clément | À jour |
| T-133 | Boutique Robux : animations des cartes et règles des boutons | `RobuxCrate` | 1 | 10 min | Clément ou Ironix | À mettre à jour : écrit le 16/11 pour l'ancienne boutique : à relire avec `UI_RobuxShop_v2` |
| T-198 | Revenu « $/s » lisible au-dessus de l'objet en main | `HeldIncomeAll` | 1 | 3 min | Clément ou Ironix | À jour |
| T-303 | Tension du vol : chevrons au sol, « RUN! », vigile surligné | `HeistTension` | 1 | 10 min | Clément | À mettre à jour : dit « le chrono reste visible » : faux avec `HeistNoTimer` (chrono HEIST caché) |
| T-307 | Contour des colis sans arêtes | `BdOutlines` | 1 | 3 min | Clément | À jour |
| T-321 | Boucles d'animation des objets du catalogue v3 | `ItemsV3` | 1 | 5 min | Clément | À jour |
| T-325 | Contours « façon BD » du hub à la Supérette | `BdOutlines` | 1 | 5 min | Clément | À mettre à jour : liste d'objets d'avant T-383 (contours seulement dans le hub) |
| T-327 | Bande jaune parasite à « RUN! » | `HeistTension` | 1 | 5 min | Clément ou Cantin | À jour |
| T-330 | Bouton Display sur téléphone | `InventoryScreen` | 1 | 3 min | Clément | À jour |
| T-331 | Latence des plaques d'argent (jeu DEV publié) | `PadPredict` | 1 | 5 min | Clément | À jour |
| T-335 | « ×N LUCK » qui monte pendant les coups, sons des tics | `UnboxLuckClimb` | 1 | 5 min | Clément | À mettre à jour : parle des silhouettes : remplacées par le défilement (`UnboxItemRoll`) sur les rayons |
| T-343 | Panneau `BB_ShopInfo` lisible de loin et de près | `ShopInfoSafeZone` | 1 | 3 min | Clément ou Ironix | À jour |
| T-346 | Écran d'inventaire (onglets, Place, Unequip, Equip Best) | `InventoryScreen` | 1 | 5 min | Clément | À jour |
| T-348 | Offre Robux au-dessus du bouton Display, au téléphone | `RobuxShop` | 1 | 3 min | Clément | À jour |
| T-353 | « +N » du tapis autour du joueur | `TreadmillGainPops` | 1 | 5 min | Clément | À jour |
| T-372 | Une fenêtre ouverte cache le reste de l'UI | `PanelFocus` | 1 | 5 min | Clément | À jour |
| T-373 | Même « $/s » de l'ouverture à l'exposition, sans décimales | `WeightIncomeV2` | 1 | 5 min | Clément ou Cantin | À jour |
| T-382 | Compteur de chance par paliers (K, M, B, T), téléphone compris | `LuckTiers` | 1 | 10 min | Clément | À jour |
| T-387 | Billets qui volent jusqu'au compteur | `GainFlyToCounter` | 1 | 5 min | Clément | À jour |
| T-405 | Flash de la ligne safe à la couleur de la rareté | `SafeLineFlash` | 1 | 5 min | Clément | À jour |
| T-406 | Pose sur un présentoir (blanc, « +$X/s », étoiles) | `DisplayPlaceMoment` | 1 | 5 min | Clément | À jour |
| T-414 | Récompense réclamée en gris CLAIMED | `RewardsClaimedGrey` | 1 | 5 min | Clément | À jour |
| T-423 | Carte ITEM SECURED (objet 3D, nom, ligne rareté · $/s · poids) | `SecuredCardV2` | 1 | 5 min | Clément | À jour |
| T-426 | Réglages : tics des curseurs (au casque) | `SettingsFix` | 1 | 5 min | Clément | À jour |
| T-439 | Fenêtres et récompenses au téléphone | `RewardsClaimedGrey` | 1 | 5 min | Clément | À jour |
| T-441 | Objet muté et pesé : rendu de la mutation | `WeightIncomeV2` | 1 | 5 min | Clément | À jour |
| T-447 | Coups plus secs (Clément juge) | `StrikeFeel` | 1 | 5 min | Clément | À jour |
| T-453 | Robot et policier qui marchent sans glisser | `BotWalk` | 1 | 5 min | Clément | À jour |
| T-455 | Outil de l'ouverture tenu comme en main | `UnboxToolGrip` | 1 | 5 min | Clément | À jour |
| T-456 | Sol et murs de la boutique sans scintillement | `ShopBackPieceOffset` | 1 | 5 min | Clément | À jour |
| T-459 | Fin de l'ouverture : perso au sol, à distance de l'objet | `UnboxSpacingV2` | 1 | 3 min | Clément | À mettre à jour : écrit avant l'ouverture v5 (recul de 0,8 stud) : à relire |
| T-460 | Tenue des outils hors coups | `ToolIdle` | 1 | 5 min | Clément | À mettre à jour : d'avant L-562 (arme sur l'épaule) : à fusionner avec T-546 |
| T-461 | Aura réduite pendant le port d'un objet (avec un 2e joueur) | `AuraCarryMode` | 1 | 5 min | Clément et un 2e joueur | À jour |
| T-462 | Mutations Diamond et Gold sur les objets texturés | `MutationTextureTint` | 1 | 3 min | Clément | À jour |
| T-465 | Jauge du fourgon blindé V2, variante C | `ArmoredVanV2` | 1 | 5 min | Clément et un 2e joueur | À jour |
| T-469 | Pastille « ZONE N » sur un colis d'une zone plus haute | `BoxZoneTag` | 1 | 3 min | Clément | À jour |
| T-489 | Arbre lisible sur un vrai téléphone | `SkillTreePhoneZoom` | 1 | 5 min | Clément | À jour |
| T-495 | Luck à l'ouverture : compteur au trèfle, zone 1 puis zone 6 | `UnboxHitLuck` | 1 | 5 min | Clément | À jour |
| T-496 | Tapis Casino (rouleaux, levier), PC et téléphone | `TreadmillCasino` | 1 | 10 min | Clément | À jour |
| T-503 | Objet tenu pris par le bas | `HeldItemHandGrip` | 1 | 3 min | Clément | À jour |
| T-505 | Taille selon le poids (1 000 à 10 000 kg) | `HugeWeightSize` | 1 | 10 min | Clément | À jour |
| T-517 | Badge de l'antivol sur l'objet posé | `AntiTheftTag` | 1 | 5 min | Clément | À jour |
| T-519 | Caisse exclusive du hub qui tourne, billboard | `ExclusiveShowcase` | 1 | 5 min | Clément | À jour |
| T-525 | Carte de révélation (rendu, taille de NEW!) | `RevealCardV2` | 1 | 5 min | Clément | À jour |
| T-527 | Coups lourds : 3 coups par arme, à l'arrêt et en courant | `HitVariants` | 1 | 10 min | Clément | À jour |
| T-559 | Compteur de luck qui monte par paliers | `UnboxCounterSteps` | 1 | 5 min | Clément | À jour |
| T-560 | Colis proportionnel à l'objet | `BoxFitsItem` | 1 | 5 min | Clément | À jour |
| T-561 | Panneau d'achat devant le prochain présentoir | `SignAtUpgrade` | 1 | 5 min | Clément | À jour |
| T-562 | Tapis tenu : on reste dessus, on sort en sautant | `TreadmillLock` | 1 | 5 min | Clément | À jour |
| T-564 | Contour noir du « BEST ITEM » | `BdOutlinesRarest` | 1 | 3 min | Clément | À jour |

### 4.4 Tests à écrire, et tests de risque hors fonctions

Le chef leur donne le prochain numéro T- au moment de les écrire.

| Test | Pour qui | Pourquoi |
| --- | --- | --- |
| `FullSpeedStick` : marche à pleine vitesse dès que le stick sort de la zone morte | Cantin, vrai téléphone et manette | Aucun test (`Features.luau:85`) |
| `HeldItemLevel` : objet tenu en main redressé | Clément | Aucun test (`Features.luau:924`) |
| Argent au-delà de 9 Qa : le plus petit gain et le plus petit achat comptent, puis quitter et revenir | Cantin, DEV, panneau admin | Risque 2^53 (section 6). La renaissance de la table 2 coûte 250 Qa et plus (T-605). |
| Un vrai achat Robux donné une seule fois, y compris en quittant pendant l'achat | Cantin, DEV, boutique allumée | Risque « unicité des achats » (section 6) |
| Répétition générale dans la configuration de la PROD : les « oui » allumés, les 17 « non » éteints, boucle complète d'un profil neuf | Cantin, puis à deux et au téléphone | Aucun test n'a été joué dans cette configuration (3.3) |

Déjà écrits, à jouer aussi avant la sortie (ils ne valident pas une fonction « oui », mais un risque) :

| Test | Risque | État |
| --- | --- | --- |
| T-350 | Allumer sans republier, sur un jeu publié | Ouvert depuis le 26/11. « Pas joué : le chat et le jeu publié. » |
| T-506 | Gel du serveur de 5 à 7 s à la tombée de la nuit | Ouvert. Protocole MicroProfiler, sur TEST, 15 min. |
| T-507, T-501 | Flèche du tuto sur les vieux profils | Ouverts. |
| T-195 | Premier braquage sur un vrai téléphone, compte neuf | Ouvert depuis le 17/11. À relire avec le tuto v3. |
| T-191 | 6 joueurs, 6 boutiques | Ouvert. |

---

## 5. Le jour de la sortie

### 5.1 Comment on allume une fonction en PROD sans republier

1. Creator Hub > le jeu **PROD** (GameId 10774998269, `Config/GameEnv.luau`) > **Configs**.
2. Créer une clé **booléenne** `Feature_<Nom>` = `true`. Le préfixe est `Feature_` (`Config/LiveFeatures.luau:16`). Le nom est celui de `Config/Features`, à la lettre et à la casse près.
   - En PROD, c'est toujours `Feature_X`, jamais `Feature_XDev` : la variante `Dev` ne compte que sur DEV, TEST et LAB (`Config/GameEnv.luau`).
3. **Publier** la config. Une clé non publiée n'est pas lue.
4. Quand la valeur est prise :
   - **Interrupteurs « à chaud »** (liste `Hot`, `Config/LiveFeatures.luau:31-104`) : sur les serveurs déjà ouverts, dès que Roblox annonce la nouvelle config (`Shared/LiveFeatures.luau:223`). Parmi les fonctions à allumer, 33 sont à chaud : 31 du tableau, plus `StoreNoLateEntry` et `GuardConeEdgeFix`.
   - **Tous les autres** : seulement au démarrage d'un serveur (`Shared/LiveFeatures.luau:192`). Un serveur ouvert garde l'ancienne valeur et écrit « pris au prochain serveur » (`:200`). Il faut donc « Shut Down All Servers » dans le Creator Hub (pas une publication), ou attendre de nouveaux serveurs (`docs/claude/interrupteurs-test.md`, étape 3).
5. Vérifier, console F9 du serveur :
   - `[LiveFeatures] ConfigService au démarrage : X = true, …` (`Shared/LiveFeatures.luau:207`) : chaque interrupteur changé y est.
   - `[LiveFeaturesService] Config: ok. Overrides: …` (`LiveFeaturesService.luau:144`).
   - Dans le chat, `/feature` donne le même état, coupé à 200 caractères (`LiveFeaturesService.luau:32`). Admins : UserIds 296770611 et 5011925897, et le propriétaire du groupe, rang 255 (`Config/Admin.luau:97-104`).
   - **Une clé absente de « Overrides » n'a pas été prise** (faute de frappe, pas publiée, pas un booléen, serveur trop ancien).
6. Secours : `/feature <Nom> on|off|reset`, pour les interrupteurs à chaud seulement, sur ce seul serveur, jusqu'à sa fermeture.

Ordre de priorité : commande d'admin > clé du Creator Hub > fichier (`Shared/LiveFeatures.luau:11-14`).

### 5.2 Ce qu'une clé ne peut pas faire

| Limite | Preuve | Conséquence |
| --- | --- | --- |
| Le code doit déjà être dans la place PROD | La clé ne fait que changer un booléen | Une publication de main vers PROD est de toute façon nécessaire avant le jour J (supposé : la PROD n'a pas le code d'aujourd'hui). |
| `RobuxCrate`, `ServerLuck` | Id à 0 (`Monetization.luau:327-329`, `:423-425`) | Créer les produits, écrire les Ids, republier. |
| Une valeur chiffrée (zones de la rampe, prix, durées) | `Config/*`, pas un booléen | Publication. |
| Un modèle, un écran ou une animation absents de la place | Contenu, pas code | Publication de la place. Exemples : lampe du vigile (L-623), tapis Casino (`PLOT_Treadmill_Casino`), écran `UI_Lockpick`. |
| ConfigService muet plus de 5 s au démarrage | `Config/LiveFeatures.luau:19` ; `Shared/LiveFeatures.luau:282` | **Ce serveur garde les valeurs du fichier toute sa vie**, sauf pour les 33 à chaud. Avec `EconomyBT` et `ItemsV3` posés par clé, il tournerait en table 1 et catalogue v2, et convertirait les profils des joueurs qui y entrent. |
| Client qui n'a pas reçu l'état en 10 s | `Config/LiveFeatures.luau:21` ; `Shared/LiveFeatures.luau:315` | Ce joueur garde le fichier pour les modules déjà chargés : désaccord avec le serveur pour sa session. |
| Anciens serveurs après un changement | `Shared/LiveFeatures.luau:192` | Deux règles tournent en même temps tant qu'ils vivent. Pour `EconomyBT` et `ItemsV3` : fermer tous les serveurs tout de suite (`docs/claude/fonctions-inertes.md`, limite 3). |
| Nombre de clés | 147 clés à taper à la main (127 si le lot 1 passe par le fichier) | Une faute de frappe est ignorée sans erreur. Limite du nombre de clés par jeu : pas vérifiée (supposé suffisant). |
| Pas de test passé en ligne | T-350 ouvert | À jouer d'abord sur le DEV publié, puis à blanc sur la PROD privée. |

**D'où la V0 de la question 1** : écrire le **lot 1** (économie et catalogue, 20 fonctions) à `true` dans `Config/Features` pour la publication du jour J, et allumer les lots 2 à 9 par des clés. Le lot 1 convertit les profils : il ne doit jamais dépendre d'une réponse de ConfigService en 5 s. Les autres lots sont visuels ou de gameplay : une clé en retard est sans gravité, et une clé `= false` les éteint si un problème apparaît. Tout reste rallumable ou coupable sans republier, comme le veut C2. C'est à Cantin de trancher : L-544 (étape 6) prévoyait tout par clés.

### 5.3 L'ordre, et la liste des interrupteurs

**Avant** (quelques jours) : T-350 sur le DEV publié. Puis une répétition à blanc sur la PROD encore privée (`publication-prod.md`, section 3 : cette fiche date du 14/11 au 24/11, ses réglages de l'étape 2 sont dépassés ; à remettre à jour).

**Le jour J**, jeu encore privé :

| Étape | Quoi | Moyen | Condition |
| --- | --- | --- | --- |
| 0 | Publier main sur la PROD, depuis une copie nettoyée par `tools/prod-check.luau` | Publication | Aucune ligne rouge du ContractChecker sur la copie |
| 1 | Lot 1 : économie, catalogue, progression (20) | V0 : dans le fichier, à l'étape 0. Sinon clés, puis « Shut Down All Servers » | Tests du lot passés |
| 2 | Lot 2 : braquage sous surveillance et vigile (26, dont 22 à chaud) | Clés | Après le lot 1 (`TutorialV3` a besoin de `WeaponsV2`) |
| 3 | Lot 3 : poursuite, couloir, PvP (11) | Clés | `ChaseV3` avec ses trois réglages |
| 4 | Lot 4 : ouverture des colis, luck affichée (22) | Clés | `ZoneLuckScale` avec les trois « reveal » |
| 5 | Lot 5 : interface, retours, confort (40) | Clés | Chaînes de 3.1 |
| 6 | Lot 6 : fluidité (10) | Clés | Toutes ensemble, puis vérifier à deux |
| 7 | Lot 7 : fourgon blindé (3) | Clés | — |
| 8 | Lot 9 : mesure (2) | Clés | — |
| 9 | Publier la config une seule fois, puis « Shut Down All Servers » | Creator Hub | Toutes les clés des lots validés |
| 10 | Vérifications de 5.4 | — | — |
| 11 | Lot 8 : boutique Robux (13), **en dernier** | Clés ; `RobuxCrate` et `ServerLuck` : Ids + publication | Un vrai achat de contrôle ; questionnaire de maturité revu |
| 12 | Ouvrir le jeu au public | Creator Hub | Tout ce qui précède est vert |

Tant que le jeu est privé, l'ordre des lots 1 à 9 ne compte pas : une seule publication de config les prend tous au prochain serveur. Si une partie s'allume après l'ouverture, garder cet ordre. Une fonction dont un test a raté reste sans clé.

Dans les tableaux ci-dessous, « Tests à passer avant » reprend les tests retenus en section 4.

#### Lot 1 — Économie, catalogue, progression (20)

| Fonction | Clé à créer (jeu PROD) | Prise d'effet | `Features.luau` | Tests à passer avant |
| --- | --- | --- | --- | --- |
| `EconomyBT` | `Feature_EconomyBT` | prochain serveur | L575 | T-241 (à mettre à jour), T-243 (à mettre à jour), T-054 (à mettre à jour), T-539, T-605 |
| `WeightIncomeV2` | `Feature_WeightIncomeV2` | prochain serveur | L601 | T-442, T-384, T-373, T-441 |
| `LuckAdditive` | `Feature_LuckAdditive` | prochain serveur | L654 | T-442 |
| `LuckModelV2` | `Feature_LuckModelV2` | prochain serveur | L593 | T-366, T-356 |
| `WeightTail` | `Feature_WeightTail` | prochain serveur | L608 | T-493 |
| `HugeWeightSize` | `Feature_HugeWeightSize` | prochain serveur | L630 | T-521, T-505 |
| `WeightAllBoxes` | `Feature_WeightAllBoxes` | à chaud | L646 | T-606 |
| `ItemsV3` | `Feature_ItemsV3` | prochain serveur | L334 | T-321 |
| `WeaponsV2` | `Feature_WeaponsV2` | prochain serveur | L863 | T-539, T-589 |
| `RebirthBT` | `Feature_RebirthBT` | prochain serveur | L582 | T-605, T-364 (à mettre à jour) |
| `RebirthKeepAll` | `Feature_RebirthKeepAll` | prochain serveur | L1058 | T-605, T-549 (à mettre à jour) |
| `HeistZoneReference` | `Feature_HeistZoneReference` | prochain serveur | L1147 | T-551, T-605 |
| `RewardsV2` | `Feature_RewardsV2` | prochain serveur | L1094 | T-551, T-549 (à mettre à jour) |
| `RewardsRealGain` | `Feature_RewardsRealGain` | prochain serveur | L1015 | T-520 |
| `GiftPreview` | `Feature_GiftPreview` | prochain serveur | L1125 | T-551 |
| `ZoneBoxEverywhere` | `Feature_ZoneBoxEverywhere` | prochain serveur | L664 | T-362 (à mettre à jour), T-538 |
| `SkillOfflineTime` | `Feature_SkillOfflineTime` | prochain serveur | L340 | T-444, T-356 |
| `SkillBoxLuck` | `Feature_SkillBoxLuck` | prochain serveur | L459 | T-356 |
| `TreadmillCasino` | `Feature_TreadmillCasino` | prochain serveur | L968 | T-496 |
| `TutorialV2` | `Feature_TutorialV2` | prochain serveur | L1367 | T-569 (à mettre à jour) |

#### Lot 2 — Braquage sous surveillance et vigile de magasin (26)

| Fonction | Clé à créer (jeu PROD) | Prise d'effet | `Features.luau` | Tests à passer avant |
| --- | --- | --- | --- | --- |
| `GuardScale` | `Feature_GuardScale` | à chaud | L803 | T-446 (à mettre à jour) |
| `GuardDayPatrol` | `Feature_GuardDayPatrol` | à chaud | L809 | T-446 (à mettre à jour), T-593 |
| `GuardAlert` | `Feature_GuardAlert` | à chaud | L1165 | T-580 (à mettre à jour), T-568 (à mettre à jour), T-590 |
| `StoreStealth` | `Feature_StoreStealth` | à chaud | L1176 | T-580 (à mettre à jour), T-582, T-590 |
| `StoreNoLateEntry` | `Feature_StoreNoLateEntry` | à chaud | L1186 | T-607 |
| `SingleChaser` | `Feature_SingleChaser` | prochain serveur | L1110 | T-550 (à mettre à jour) |
| `GuardThroughShutter` | `Feature_GuardThroughShutter` | prochain serveur | L1102 | T-550 (à mettre à jour) |
| `GuardNoticeTrot` | `Feature_GuardNoticeTrot` | à chaud | L1335 | plus aucun ; déjà passés : T-604 |
| `GuardConeMatch` | `Feature_GuardConeMatch` | à chaud | L1311 | plus aucun ; déjà passés : T-604 |
| `GuardConeEdgeFix` | `Feature_GuardConeEdgeFix` | à chaud | L1324 | T-608 |
| `GuardInspect` | `Feature_GuardInspect` | à chaud | L1299 | T-588 |
| `GuardNavV2` | `Feature_GuardNavV2` | à chaud | L1253 | T-597 |
| `GuardPatrolSmooth` | `Feature_GuardPatrolSmooth` | à chaud | L1241 | T-593 |
| `GuardFlashlight` | `Feature_GuardFlashlight` | à chaud | L1214 | T-584 |
| `GuardLightCone` | `Feature_GuardLightCone` | à chaud | L1224 | T-590 |
| `HeistNoTimer` | `Feature_HeistNoTimer` | à chaud | L1282 | T-582 |
| `ChaseOnTake` | `Feature_ChaseOnTake` | à chaud | L1270 | T-598 |
| `StealthLightOnCarry` | `Feature_StealthLightOnCarry` | à chaud | L1195 | T-600 |
| `ShelfSight` | `Feature_ShelfSight` | à chaud | L1291 | T-583 |
| `OneWindowAtATime` | `Feature_OneWindowAtATime` | à chaud | L880 | T-603 |
| `NoHitWhenCaught` | `Feature_NoHitWhenCaught` | à chaud | L871 | T-522 |
| `GrabRefusedStop` | `Feature_GrabRefusedStop` | prochain serveur | L1022 | T-522 |
| `GuardCatchRagdoll` | `Feature_GuardCatchRagdoll` | à chaud | L815 | T-446 (à mettre à jour), T-595 |
| `GuardCatchRagdollOnly` | `Feature_GuardCatchRagdollOnly` | à chaud | L822 | T-457 (à mettre à jour) |
| `CatchThrowV2` | `Feature_CatchThrowV2` | à chaud | L830 | T-457 (à mettre à jour), T-595 |
| `TutorialV3` | `Feature_TutorialV3` | prochain serveur | L1377 | T-589 |

#### Lot 3 — Poursuite, couloir, PvP (11)

| Fonction | Clé à créer (jeu PROD) | Prise d'effet | `Features.luau` | Tests à passer avant |
| --- | --- | --- | --- | --- |
| `ChaseV3` | `Feature_ChaseV3` | prochain serveur | L46 | T-500, T-552 |
| `ChaseContactReach` | `Feature_ChaseContactReach` | prochain serveur | L54 | T-500 |
| `ChaseCloseFactor` | `Feature_ChaseCloseFactor` | à chaud | L67 | T-552 |
| `ChaseRamp` | `Feature_ChaseRamp` | prochain serveur | L61 | T-552 ; déjà passés : T-532, T-533 |
| `PvPChaseFeel` | `Feature_PvPChaseFeel` | prochain serveur | L1118 | T-550 (à mettre à jour) |
| `FullSpeedStick` | `Feature_FullSpeedStick` | prochain serveur | L85 | **aucun test écrit** |
| `WitnessGhost` | `Feature_WitnessGhost` | prochain serveur | L72 | T-534 |
| `Passersby` | `Feature_Passersby` | prochain serveur | L78 | T-540, T-556 |
| `BatFreePvP` | `Feature_BatFreePvP` | à chaud | L756 | T-435 |
| `BatReachV2` | `Feature_BatReachV2` | à chaud | L762 | T-567 |
| `StolenOutlineVictimOnly` | `Feature_StolenOutlineVictimOnly` | prochain serveur | L368 | T-351 |

#### Lot 4 — Ouverture des colis et luck affichée (22)

| Fonction | Clé à créer (jeu PROD) | Prise d'effet | `Features.luau` | Tests à passer avant |
| --- | --- | --- | --- | --- |
| `UnboxV5` | `Feature_UnboxV5` | prochain serveur | L531 | T-545, T-594 |
| `UnboxItemRoll` | `Feature_UnboxItemRoll` | à chaud | L559 | T-594 |
| `UnboxLuckClimb` | `Feature_UnboxLuckClimb` | prochain serveur | L481 | T-335 (à mettre à jour) |
| `UnboxClimbMatchesItem` | `Feature_UnboxClimbMatchesItem` | prochain serveur | L489 | T-357 |
| `UnboxHitLuck` | `Feature_UnboxHitLuck` | prochain serveur | L499 | T-495, T-451 (à mettre à jour), T-535 |
| `LuckTiers` | `Feature_LuckTiers` | prochain serveur | L507 | T-451 (à mettre à jour), T-382, T-524 |
| `RarityVeil` | `Feature_RarityVeil` | prochain serveur | L514 | T-544, T-524 |
| `UnboxCounterV2` | `Feature_UnboxCounterV2` | prochain serveur | L521 | T-544, T-524 |
| `UnboxCounterSteps` | `Feature_UnboxCounterSteps` | prochain serveur | L539 | T-559 |
| `RevealCardV2` | `Feature_RevealCardV2` | prochain serveur | L1049 | T-542, T-525 |
| `BoxFitsItem` | `Feature_BoxFitsItem` | prochain serveur | L566 | T-560 |
| `UnboxSpacingV2` | `Feature_UnboxSpacingV2` | prochain serveur | L690 | T-459 (à mettre à jour) |
| `UnboxToolGrip` | `Feature_UnboxToolGrip` | prochain serveur | L704 | T-455 |
| `ZoneLuckScale` | `Feature_ZoneLuckScale` | prochain serveur | L978 | T-535, T-555 |
| `WheelStoreReveal` | `Feature_WheelStoreReveal` | prochain serveur | L1033 | T-530 |
| `GiftStoreReveal` | `Feature_GiftStoreReveal` | prochain serveur | L1041 | T-538 |
| `TruckBoxZoneLuck` | `Feature_TruckBoxZoneLuck` | à chaud | L1410 | T-586 |
| `BoxZoneTag` | `Feature_BoxZoneTag` | prochain serveur | L954 | T-494, T-469 |
| `RevealSpotOutside` | `Feature_RevealSpotOutside` | à chaud | L698 | T-502 |
| `AdminForceUnbox` | `Feature_AdminForceUnbox` | prochain serveur | L960 | T-492 |
| `MutationTextureTint` | `Feature_MutationTextureTint` | prochain serveur | L195 | T-462 |
| `AntiTheftTag` | `Feature_AntiTheftTag` | prochain serveur | L985 | T-517 |

#### Lot 5 — Interface, retours visuels et sonores, confort (40)

| Fonction | Clé à créer (jeu PROD) | Prise d'effet | `Features.luau` | Tests à passer avant |
| --- | --- | --- | --- | --- |
| `HeistTension` | `Feature_HeistTension` | prochain serveur | L376 | T-303 (à mettre à jour), T-327 |
| `StealMusic` | `Feature_StealMusic` | prochain serveur | L383 | T-334, T-161 (à mettre à jour) |
| `SecuredFireworks` | `Feature_SecuredFireworks` | prochain serveur | L419 | T-355, T-367 |
| `ValueAnnounce` | `Feature_ValueAnnounce` | prochain serveur | L453 | T-355 |
| `SecuredCardV2` | `Feature_SecuredCardV2` | prochain serveur | L435 | T-449, T-423 |
| `SafeLineFlash` | `Feature_SafeLineFlash` | prochain serveur | L441 | T-449, T-405 |
| `CrossServerAnnounce` | `Feature_CrossServerAnnounce` | prochain serveur | L447 | T-467 |
| `ServerWinSound` | `Feature_ServerWinSound` | prochain serveur | L910 | T-395 |
| `DawnBoxAnnounce` | `Feature_DawnBoxAnnounce` | prochain serveur | L896 | T-299 |
| `ShopInfoSafeZone` | `Feature_ShopInfoSafeZone` | prochain serveur | L903 | T-299, T-343 |
| `BdOutlines` | `Feature_BdOutlines` | prochain serveur | L347 | T-325 (à mettre à jour), T-383, T-307 |
| `BdOutlinesHub` | `Feature_BdOutlinesHub` | prochain serveur | L354 | T-383 |
| `BdOutlinesRarest` | `Feature_BdOutlinesRarest` | prochain serveur | L361 | T-564 |
| `TreadmillGainPops` | `Feature_TreadmillGainPops` | prochain serveur | L389 | T-353, T-557 |
| `TreadmillLock` | `Feature_TreadmillLock` | prochain serveur | L1156 | T-562 |
| `TreadmillSignShown` | `Feature_TreadmillSignShown` | prochain serveur | L777 | T-574 |
| `PadPredict` | `Feature_PadPredict` | prochain serveur | L396 | T-331 |
| `InventoryScreen` | `Feature_InventoryScreen` | prochain serveur | L412 | T-346, T-330 |
| `PanelFocus` | `Feature_PanelFocus` | prochain serveur | L748 | T-372 |
| `HudTouchRails` | `Feature_HudTouchRails` | prochain serveur | L766 | T-572 |
| `SettingsFix` | `Feature_SettingsFix` | à chaud | L1263 | T-602, T-426 |
| `LoadingReal` | `Feature_LoadingReal` | prochain serveur | L259 | T-474 |
| `SkillTreePhoneZoom` | `Feature_SkillTreePhoneZoom` | prochain serveur | L797 | T-489, T-415 |
| `RewardsClaimedGrey` | `Feature_RewardsClaimedGrey` | prochain serveur | L790 | T-414, T-439 |
| `GainFlyToCounter` | `Feature_GainFlyToCounter` | prochain serveur | L940 | T-387, T-450 |
| `DisplayPlaceMoment` | `Feature_DisplayPlaceMoment` | prochain serveur | L947 | T-406, T-450 |
| `HeldIncomeAll` | `Feature_HeldIncomeAll` | prochain serveur | L917 | T-450, T-198 |
| `HeldItemHandGrip` | `Feature_HeldItemHandGrip` | prochain serveur | L932 | T-503 |
| `HeldItemLevel` | `Feature_HeldItemLevel` | prochain serveur | L924 | **aucun test écrit** |
| `StrikeFeel` | `Feature_StrikeFeel` | prochain serveur | L838 | T-447 |
| `HitVariants` | `Feature_HitVariants` | prochain serveur | L844 | T-541, T-527 |
| `ToolIdle` | `Feature_ToolIdle` | prochain serveur | L851 | T-546, T-460 (à mettre à jour) |
| `MovingKickSwap` | `Feature_MovingKickSwap` | prochain serveur | L858 | T-546 |
| `BotWalk` | `Feature_BotWalk` | prochain serveur | L180 | T-453 |
| `AuraCarryMode` | `Feature_AuraCarryMode` | prochain serveur | L427 | T-461 |
| `OwnerSolidWalls` | `Feature_OwnerSolidWalls` | prochain serveur | L783 | T-440 |
| `OwnSignsOnly` | `Feature_OwnSignsOnly` | prochain serveur | L992 | T-518 |
| `SignAtUpgrade` | `Feature_SignAtUpgrade` | prochain serveur | L1000 | T-561 |
| `ShopBackPieceOffset` | `Feature_ShopBackPieceOffset` | prochain serveur | L319 | T-456 |
| `EventBannerResync` | `Feature_EventBannerResync` | prochain serveur | L773 | T-573 |

#### Lot 6 — Fluidité : moitié serveur, moitié client (10)

| Fonction | Clé à créer (jeu PROD) | Prise d'effet | `Features.luau` | Tests à passer avant |
| --- | --- | --- | --- | --- |
| `PadClientText` | `Feature_PadClientText` | prochain serveur | L94 | T-548 |
| `GuardGaitThrottle` | `Feature_GuardGaitThrottle` | prochain serveur | L101 | T-548 |
| `OwnerInventoryState` | `Feature_OwnerInventoryState` | prochain serveur | L109 | T-548 |
| `WindowHPNear` | `Feature_WindowHPNear` | prochain serveur | L116 | T-548 |
| `TrainTapSkip` | `Feature_TrainTapSkip` | prochain serveur | L122 | T-548 |
| `VanClientMotion` | `Feature_VanClientMotion` | prochain serveur | L228 | T-547 |
| `NightWallClientMotion` | `Feature_NightWallClientMotion` | prochain serveur | L239 | T-547 |
| `ShutterClientMotion` | `Feature_ShutterClientMotion` | prochain serveur | L241 | T-547 |
| `ClientMarkerSounds` | `Feature_ClientMarkerSounds` | à chaud | L1233 | T-591 |
| `ClientCosmetics` | `Feature_ClientCosmetics` | prochain serveur | L1205 | T-592 |

#### Lot 7 — Fourgon blindé (3)

| Fonction | Clé à créer (jeu PROD) | Prise d'effet | `Features.luau` | Tests à passer avant |
| --- | --- | --- | --- | --- |
| `ArmoredVanBurst` | `Feature_ArmoredVanBurst` | prochain serveur | L211 | T-445 |
| `ArmoredVanV2` | `Feature_ArmoredVanV2` | prochain serveur | L217 | T-445, T-465, T-565 |
| `VanBillboardDistance` | `Feature_VanBillboardDistance` | à chaud | L236 | T-601 |

#### Lot 8 — Boutique Robux (13)

Pour `RobuxCrate` et `ServerLuck`, la clé ne suffit pas : il faut d'abord créer les produits, écrire leurs Ids dans `Config/Monetization` et publier. `UnboxBoxClimb` et `ExclusiveShowcase` les suivent.

| Fonction | Clé à créer (jeu PROD) | Prise d'effet | `Features.luau` | Tests à passer avant |
| --- | --- | --- | --- | --- |
| `RobuxShop` | `Feature_RobuxShop` | prochain serveur | L23 | T-360 (à mettre à jour), T-407, T-319, T-348 |
| `ExtraStandsGate` | `Feature_ExtraStandsGate` | prochain serveur | L734 | T-360 (à mettre à jour), T-319 |
| `OpenNowOnLocked` | `Feature_OpenNowOnLocked` | prochain serveur | L889 | T-448, T-407 |
| `ExclusiveShowcase` | `Feature_ExclusiveShowcase` | prochain serveur | L1008 | T-519 |
| `TrainingTiers` | `Feature_TrainingTiers` | prochain serveur | L1066 | T-609, T-581 (à mettre à jour) |
| `TrainingTiersNoX2` | `Feature_TrainingTiersNoX2` | prochain serveur | L1074 | T-609 |
| `TrainingTierPicker` | `Feature_TrainingTierPicker` | prochain serveur | L1082 | T-581 (à mettre à jour) |
| `RobuxPriceStrict` | `Feature_RobuxPriceStrict` | prochain serveur | L1088 | T-581 (à mettre à jour) |
| `ShopTabHitFix` | `Feature_ShopTabHitFix` | à chaud | L33 | T-599 |
| `WeeklyNoPrivate` | `Feature_WeeklyNoPrivate` | prochain serveur | L740 | T-361 (bloqué) |
| `RobuxCrate` | `Feature_RobuxCrate` | prochain serveur | L25 | T-255, T-133 (à mettre à jour) |
| `UnboxBoxClimb` | `Feature_UnboxBoxClimb` | prochain serveur | L473 | T-357, T-255 |
| `ServerLuck` | `Feature_ServerLuck` | prochain serveur | L465 | T-214 (bloqué), T-451 (à mettre à jour) |

#### Lot 9 — Mesure (2)

| Fonction | Clé à créer (jeu PROD) | Prise d'effet | `Features.luau` | Tests à passer avant |
| --- | --- | --- | --- | --- |
| `RetryAfterCatch` | `Feature_RetryAfterCatch` | prochain serveur | L1131 | T-551 |
| `HeistSecuredEvent` | `Feature_HeistSecuredEvent` | prochain serveur | L1138 | T-551 |

### 5.4 Ce qu'il faut vérifier juste après

| Quoi | Où | Attendu |
| --- | --- | --- |
| Les clés sont prises | Console F9 du serveur | `[LiveFeatures] ConfigService au démarrage : …` avec chaque nom ; `[LiveFeaturesService] Config: ok. Overrides: …` |
| ConfigService a répondu | Console F9 du serveur | Aucune ligne `ConfigService n'a pas répondu en 5 s`, `en erreur au démarrage` (`Shared/LiveFeatures.luau:282`, `:289`), ni `n'est pas un booléen : ignoré` (`:173`) |
| ContractChecker | Sortie du Play sur la copie (étape 0) | Aucune ligne rouge |
| Sauvegarde | Console F9 du serveur | `[DataService] DataStore « PlayerData » actif` (`DataService.luau:1273`). Aucune ligne `conversion de l'économie impossible` ni `passage au catalogue … impossible` (`:1010`, `:1015`) |
| Économie | En jeu, compte neuf | La table 2 est bien là : prix et 21 armes comme sur le DEV, tapis à 25 niveaux (`Config/Economy.luau:7-8`). Le tuto v3 démarre. |
| Renaissance | Panneau admin | Refus « Rob the zone 6 first! » avant la zone 6, puis renaissance possible (T-605) |
| Auras et trails | À deux | Chacun voit ceux de l'autre. Ligne `[CosmeticService] Features.ClientCosmetics : effets … construits chez chaque client` (`CosmeticService.luau:434`) |
| Assets | Console F9 | Aucun `Failed to load animation` ni `Failed to load sound` |
| Achat | Un vrai achat (par exemple ×2 Speed, 49 R$, `Monetization.luau:218`) | Donné une fois ; gardé après avoir quitté et être revenu |
| Sauvegarde du joueur | Quitter, revenir | Argent, objets et Speed gardés |
| Analytics | Creator Hub, 24 h après | Entonnoirs et événements (T-293, T-551) |

### 5.5 Ce qui reste éteint, et pourquoi

| Quoi | Pourquoi |
| --- | --- |
| Les 24 « non » de Clément | Boutique du joueur et défense remises à plus tard ; `TrainingX4` et `Lockpick` remplacés ; 7 déjà éteintes partout. Sauf `NoIntactDoorEject` et `ShopInsideBackWall` si Cantin dit oui (question 4). |
| `RobuxCrate`, `ServerLuck`, `UnboxBoxClimb`, `ExclusiveShowcase` | Produits pas créés. |
| `WeeklyNoPrivate` | Pas testable avant la sortie. |
| `GuardFlashlight`, `GuardLightCone` | Attendent la lampe et le cône de Clément (L-623, L-624, L-628), sauf décision contraire. |
| `FullSpeedStick`, `HeldItemLevel` | Aucun test écrit. |
| Toute fonction « oui » dont un test rate ou n'est pas joué | Règle C2. Elle reste codée, sa clé se pose plus tard. |
| `LockpickOnOpen` | Pas encore dans le code ; « non » au lancement (L-637). |

Toutes les variantes `…Dev` restent à `true` dans le fichier : elles n'ont aucun effet en PROD.

---

## 6. Risques de sortie

Liste de la mémoire du chef (« Risques à fermer avant la sortie ») et de la passation (section 2, point 12).

| Risque | État aujourd'hui | Preuve |
| --- | --- | --- |
| Argent au-delà de 2^53 (environ 9 Qa) | **Ouvert** | La passation le liste encore dans « Reste ouvert » (suivi du 29/11 : « profil à plus de 2^53 à relire après DataStore »). Aucun test écrit. Plus pressant avec la table 2 : la renaissance coûte de 250 Qa à 300 Qi (`Features.luau:587`). Les classements sont déjà protégés (`Config/Leaderboard.luau:7-8`, `:71`) ; rien d'équivalent n'est écrit pour l'argent du profil. |
| Gel du serveur de 5 à 7 s à la tombée de la nuit | **Ouvert** | T-506 écrit le 29/11 (`871facdb`), toujours dans la liste, aucun verdict. |
| Vieux profils avec un tuto resté ouvert | **Code fait, test ouvert** | `febc93cf` (29/11). T-507 et T-501 ouverts. Limite écrite dans T-507 : un vieux profil sans vol à un joueur ni renaissance garde ses flèches. |
| Unicité des achats et des dons d'objets | **Code fait, aucun test humain** | `a4f87807` (don raté gardé dans `PendingGrants`, redonné une fois ; 15 occurrences dans `MonetizationService.luau`). Aucun test d'achat réel passé : T-448, T-319, T-360 ouverts. Reste aussi « deux profils du vol PvP sauvés séparément » (passation, suivi du 29/11). |
| Première boucle sur téléphone et à plusieurs | **Ouvert** | T-195 (17/11) et T-191 ouverts. Passation (état au 03/12) : « Vu en jeu : rien depuis le 01/12 » pour les récompenses, et une liste de sujets « jamais vus en jeu ». |
| Revue des remotes | **Faite le 29/11, à compléter** | `docs/claude/inventaire-remotes.md` (`088df6da`, `097f80fb`, `718fc351`). Trous connus : bulles du tapis à l'auto-clic (Cantin laisse, 29/11), vitrine à l'auto-clic au plafond de 5 coups/s, `BuyItem` et `BuySkill` sans contrôle de distance. Depuis : `LockpickStart`, `LockpickPress` (éteints au lancement) et 6 arguments de `SaveSettings`, pas revus (`Net/Definitions.luau`, +82 lignes depuis `529b700c`). |
| Fonctions éteintes vraiment inertes | **Fait le 29/11 pour 87 fonctions ; 171 sont éteintes en PROD aujourd'hui** | `docs/claude/fonctions-inertes.md` (relevé sur `529b700c`). Les boucles à vide trouvées ont été corrigées (`0a94f725`). Les quelque 80 fonctions ajoutées depuis ne sont pas relevées. |
| « Rallumable sans republier » sur un serveur démarré | **Ouvert** | T-350 toujours dans la liste : « Pas joué : le chat et le jeu publié ». |
| Objets payants au hasard (L-583) | **En partie fait** | Refus par le serveur des comptes restreints : fait (`PaidRandomPolicy`, `HeldReceipts`, banc a584). Reste : la vue « Détails des chances » avant l'achat, le questionnaire de maturité à refaire dès qu'une de ces offres s'allume (`publication-prod.md`, « À refaire quand »), et le cas ×3 Luck (3.2). |
| Achat Robux d'Ethandu72 sur TEST après la version restaurée | **Ouvert, aucune trace** | Aucune mention dans le dépôt (liaison, historique, docs). À savoir : les achats sont coupés sur TEST depuis le 26/11 (`ProductIds.PurchasesDisabled`). |

Risques nouveaux, vus pendant cette analyse :

| Risque | Preuve | Parade |
| --- | --- | --- |
| DEV n'est pas la PROD : 17 « non » allumés en DEV | 3.3 | Répétition générale (4.4). |
| Un serveur PROD qui démarre sans réponse de ConfigService tourne dans l'ancienne économie | 5.2 | Lot 1 dans le fichier (question 1). |
| `RebirthBT` sans `HeistZoneReference` : renaissance refusée à tous | 3.1 | Les allumer ensemble ; vérification de 5.4. |
| `SingleChaser` sans `StoreNoLateEntry` : faille de L-618 | 3.1 | Les allumer ensemble. |
| 149 tests ouverts pour 144 fonctions, 22 à mettre à jour | 4.1 | Trier d'abord ; jouer par séances. |
| Aucun test d'achat réel passé ; boutique éteinte par défaut, même en DEV | 3.2 | Séance 5, puis l'achat de contrôle du jour J. |
