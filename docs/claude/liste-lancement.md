# Liste de lancement : tableau des fonctions

Généré par `tools/ironix/tableau-lancement.py` sur le commit `1e4ea1a1`. On ne remplit à la main que les colonnes **Au lancement ?** (`oui`, `non` ou `?`) et **Remarque** : le script les garde quand on le relance ; tout le reste est recalculé.

## Comment lire

- **198 fonctions** = les 364 lignes de `src/shared/Config/Features.luau`, une paire `X` / `XDev` comptant pour une fonction.
- **Groupes exclusifs** : chaque fonction est dans un seul groupe, choisi dans cet ordre : allumée en PROD → A ; éteinte partout → D ; sinon (éteinte en PROD, allumée en DEV) : un test ouvert → C, des tests reliés mais tous hors liste → B, aucun test relié → E.
- Compte : A 30 + C 153 + B 0 + E 7 + D 8 = 198.
- **PROD / DEV** : valeur du fichier (`X` pour la PROD ; `X` ou `XDev` pour DEV et TEST). Les clés `Feature_*` posées dans les Configs du Creator Hub du jeu PROD ne sont pas lues ici : elles peuvent changer la valeur réelle.
- **Test relié** : (1) un T- cité dans le commentaire de l'interrupteur ou dans une ligne L- qu'il cite ; (2) le nom de l'interrupteur, entre accents graves ou écrit `Features.X` / `Feature_X`, cité dans une ligne de test ouverte ou dans une ligne L- (liaison ou historique) ; (3) le numéro d'agent (aNNN) du commentaire cité dans une ligne de test ouverte. Les cas (2) et (3) seuls sont marqués « (lien indirect) » : à relire, un test peut y être relié à tort.
- **« Aucun test relié automatiquement »** veut dire que ces trois recherches ne trouvent rien. Ce n'est **pas** une couverture vérifiée comme absente : un test peut exister sous un autre nom, et les bancs ne sont pas comptés.
- **Hors liste** : un T- relié qui n'est plus dans « Tests à faire » : passé, ou retiré sans objet ; le script ne sait pas lequel.
- **Règle C2** : en PROD, seul ce qui a passé un test humain s'allume. Cocher une fonction = la vouloir au lancement ; ses tests ouverts passent alors en priorité.

# Partie 1 — Les fonctions à choisir pour la V1

Éteintes en PROD aujourd'hui. Pour chacune : allumée au lancement de la V1 ? Clément propose, Cantin décide.


## C. Éteintes en PROD, allumées en DEV, au moins un test humain encore ouvert — 153


### Boutique Robux

| Au lancement ? | Fonction | Ce que ça fait | PROD | DEV | Tests ouverts | Hors liste | Lignes L- | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| oui | `RobuxCrate` (+ `RobuxCrateDev`) | Caisse exclusive dans la boutique Robux | non | oui | T-133, T-134, T-139, T-141, T-195, T-220, T-232, T-255 | T-118, T-138, T-166, T-217 | L-200, L-204, L-208, L-213, L-215, L-216, L-260, L-273 | avec la boutique Robux (oui, Clément 07/12) |
| oui | `ServerLuck` (+ `ServerLuckDev`) | Chance du serveur vendue en Robux (avec la boutique) | non | oui | T-214, T-353, T-356 | — | L-375, L-433 | avec la boutique Robux (oui, Clément 07/12) |
| non | `TrainingX4` (+ `TrainingX4Dev`) | Le gamepass « ×2 Training » devient « ×4 Training », sans se cumuler avec ×2 Speed | non | oui | T-360, T-361, T-427 | — | L-351, L-352, L-423, L-634 | Clément 07/12 : le ×2 Training n'existe pas, on retire ; remplacé par les paliers TrainingTiers (L-634) |
| oui | `ExtraStandsGate` (+ `ExtraStandsGateDev`) | La carte « +4 Displays » n'apparaît que si la boutique a ses présentoirs bonus | non | oui | T-360, T-361 | — | L-351, L-416 | avec la boutique Robux (oui, Clément 07/12) |

### Boutique du joueur et défense

| Au lancement ? | Fonction | Ce que ça fait | PROD | DEV | Tests ouverts | Hors liste | Lignes L- | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| non | `Traps` (+ `TrapsDev`) | Pièges de la boutique (tuile de l'arbre achetable) | non | oui | T-059, T-189, T-195, T-211, T-246, T-247, T-248, T-256, T-271, T-358 | T-026, T-028, T-203, T-216 | L-137, L-163, L-216, L-218, L-229, L-235, L-373, L-520 | Clément 07/12 : boutique du joueur et défense plus tard |
| non | `NewTraps` (+ `NewTrapsDev`) | Nouvelle disposition des pièges (banane, trappe) ; demande les pièges allumés | non | oui | T-190, T-256 | — | L-218, L-231, L-268 | Clément 07/12 : boutique du joueur et défense plus tard |
| non | `CameraRadar` (+ `CameraRadarDev`) | Caméras niveau 3 : voleur en rouge vif et bip de radar | non | oui | T-059, T-161, T-358 | T-026, T-028, T-159 | L-163, L-175, L-373, L-391 | Clément 07/12 : boutique du joueur et défense plus tard |
| non | `Cameras` (+ `CamerasDev`) | Tuile Caméras niveaux 1 et 2 (alerte, voleur surligné) | non | oui | T-059, T-247, T-358 | T-026, T-028 | L-137, L-163, L-373 | Clément 07/12 : boutique du joueur et défense plus tard |
| non | `ShopGlassThrow` (+ `ShopGlassThrowDev`) | L'intrus frappé par le propriétaire traverse la vitre en ragdoll | non | oui | T-288, T-293, T-350, T-360 | — | L-291, L-315, L-423 | Clément 07/12 : boutique du joueur et défense plus tard |
| non | `NoIntactDoorEject` (+ `NoIntactDoorEjectDev`) | Plus de sortie forcée d'une boutique à la porte intacte | non | oui | T-351 (lien indirect) | — | — | Clément 07/12 : boutique du joueur et défense plus tard (c'est un correctif : Cantin peut le garder) |
| non | `ShopInsideBackWall` (+ `ShopInsideBackWallDev`) | « Dans la boutique » s'arrête au mur du fond (plus de vol à travers le mur) | non | oui | T-351 (lien indirect) | — | — | Clément 07/12 : boutique du joueur et défense plus tard (correctif contre le vol à travers le mur : Cantin peut le garder) |
| non | `EquipBestOrder` (+ `EquipBestOrderDev`) | Equip Best range les objets dans l'ordre des présentoirs vu depuis l'entrée | non | oui | T-354 (lien indirect) | — | — | Clément 07/12 : boutique du joueur et défense plus tard |
| non | `DisplayRaritySize` (+ `DisplayRaritySizeDev`) | Taille des objets exposés selon leur rareté | non | oui | T-314, T-363 | — | L-354, L-367 | Clément 07/12 : boutique du joueur et défense plus tard |
| non | `BiggerTrophies` (+ `BiggerTrophiesDev`) | Objets exposés plus gros (au moins 2,5 studs de haut) | non | oui | T-370, T-458 | — | L-429, L-502 | Clément 07/12 : boutique du joueur et défense plus tard |
| non | `RaritySizeEverywhere` (+ `RaritySizeEverywhereDev`) | Taille minimale par rareté partout : en main, porté, au sol, à l'ouverture | non | oui | T-375 (lien indirect) | — | L-434, L-591 | Clément 07/12 : boutique du joueur et défense plus tard |
| non | `RarestFloat` (+ `RarestFloatDev`) | L'objet du socle du plus rare flotte comme sur les présentoirs | non | oui | T-314, T-363 | — | L-306, L-368 | Clément 07/12 : boutique du joueur et défense plus tard |

### Braquage, poursuite, couloir

| Au lancement ? | Fonction | Ce que ça fait | PROD | DEV | Tests ouverts | Hors liste | Lignes L- | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| oui | `ChaseV3` (+ `ChaseV3Dev`) | Nouvelle poursuite du vigile (plus rapide, toujours derrière, éjection à la capture) | non | oui | T-500, T-552 (lien indirect) | — | — |  |
| oui | `StolenOutlineVictimOnly` (+ `StolenOutlineVictimOnlyDev`) | Le contour rouge d'un objet volé n'est vu que par la victime | non | oui | T-351 (lien indirect) | — | — |  |
| oui | `HeistTension` (+ `HeistTensionDev`) | Tension pendant le vol : flèches au sol jusqu'à sa boutique, vigile surligné, chrono | non | oui | T-303, T-327 | — | L-340 |  |
| oui | `StealMusic` (+ `StealMusicDev`) | Musique du vol, musique de la victime, musique du braquage d'une boutique | non | oui | T-161, T-334 | — | L-377, L-385 |  |
| oui | `SecuredFireworks` (+ `SecuredFireworksDev`) | Feux d'artifice vus de tous quand un objet est ramené en zone safe | non | oui | T-355, T-367 | — | L-371 |  |
| oui | `ValueAnnounce` (+ `ValueAnnounceDev`) | Annonces à tout le serveur pour les objets de grande valeur | non | oui | T-355 | — | L-372 |  |
| oui | `UnboxBoxClimb` (+ `UnboxBoxClimbDev`) | Caisse exclusive : le colis monte d'une rareté à chaque coup, avec le bon modèle de colis | non | oui | T-335, T-357, T-594, T-606 | — | L-281, L-356 | caisse exclusive : avec la boutique Robux (oui, Clément 07/12) |
| oui | `UnboxLuckClimb` (+ `UnboxLuckClimbDev`) | Pendant les coups sur un colis, c'est le « ×N LUCK » qui monte ; le « 1 IN N » vient à la fin | non | oui | T-222, T-335, T-357, T-594, T-606 | — | L-376 |  |
| oui | `UnboxClimbMatchesItem` (+ `UnboxClimbMatchesItemDev`) | La montée de rareté d'un colis de rayon suit l'objet tiré | non | oui | T-335, T-357, T-594, T-606 (lien indirect) | — | — |  |
| oui | `ZoneBoxEverywhere` (+ `ZoneBoxEverywhereDev`) | Colis de zone partout (camion, cadeaux, codes, Fortune Tower), plus de Standard / Premium / Luxe | non | oui | T-362, T-538 (lien indirect) | — | L-362, L-577 | les colis Standard, Premium et Luxe n'existent plus (20/11) |
| oui | `BatFreePvP` (+ `BatFreePvPDev`) | Batte libre dans le couloir : tout le monde frappe tout le monde, ragdoll, plus d'immunité | non | oui | T-435, T-595 (lien indirect) | — | L-485 | décision de Cantin (26/11) |

### Déplacements et contrôles

| Au lancement ? | Fonction | Ce que ça fait | PROD | DEV | Tests ouverts | Hors liste | Lignes L- | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| oui | `FullSpeedStick` (+ `FullSpeedStickDev`) | Au stick (manette, téléphone), on court toujours à pleine vitesse | non | oui | T-500, T-552 (lien indirect) | — | — | téléphone et manette |

### Interface et effets

| Au lancement ? | Fonction | Ce que ça fait | PROD | DEV | Tests ouverts | Hors liste | Lignes L- | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| oui | `BdOutlines` (+ `BdOutlinesDev`) | Contours « façon BD » sur ce qui est interactif | non | oui | T-307, T-325, T-383 | — | L-305, L-344, L-369, L-443, L-557 | contours noirs validés |
| oui | `BdOutlinesHub` (+ `BdOutlinesHubDev`) | Ces contours toujours visibles dans le hub et sa boutique ; demande `BdOutlinesDev` allumé | non | oui | T-325, T-383, T-564 | — | L-305, L-369, L-443, L-557, L-609 |  |
| oui | `TreadmillGainPops` (+ `TreadmillGainPopsDev`) | Gain du tapis affiché en 3D autour du joueur, avec un son | non | oui | T-150, T-353, T-557 (lien indirect) | — | L-433 |  |
| oui | `PadPredict` (+ `PadPredictDev`) | Son et flash des plaques d'argent joués tout de suite, sans attendre le serveur | non | oui | T-331 | — | L-365 |  |
| oui | `InventoryScreen` (+ `InventoryScreenDev`) | Le bouton du sac ouvre l'inventaire au lieu des objets exposés | non | oui | T-330, T-346 | — | L-364, L-380 |  |
| oui | `PanelFocus` (+ `PanelFocusDev`) | Quand une fenêtre est ouverte, les autres écrans disparaissent | non | oui | T-372 | — | L-430 | règle du 26/11 : une fenêtre ouverte cache le reste |

### Économie, progression, récompenses

| Au lancement ? | Fonction | Ce que ça fait | PROD | DEV | Tests ouverts | Hors liste | Lignes L- | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| oui | `ItemsV3` (+ `ItemsV3Dev`) | Catalogue d'objets v3 (objets drôles, boucles animées) ; les objets des profils sont renommés | non | oui | T-321, T-350 | — | L-327, L-339, L-554 | Cantin 29/11 : le nouveau catalogue à la sortie |
| oui | `SkillOfflineTime` (+ `SkillOfflineTimeDev`) | Deux tuiles de l'arbre : +30 min de gains hors ligne chacune | non | oui | T-356, T-444 (lien indirect) | — | — |  |
| oui | `SkillBoxLuck` (+ `SkillBoxLuckDev`) | Tuile « chance des colis » de l'arbre achetable | non | oui | T-214, T-356 | — | L-374 |  |
| oui | `EconomyBT` (+ `EconomyBTDev`) | Nouvelle économie « B/T » (table 2 : prix, raretés, tapis, classements à part) ; les profils sont convertis | non | oui | T-054, T-241, T-243, T-539, T-605 (lien indirect) | T-365 | L-424, L-544, L-554 | Cantin 29/11 : la nouvelle économie à la sortie (demandée récemment, on la fait avant la sortie) |
| oui | `RebirthBT` (+ `RebirthBTDev`) | Renaissance permise avec la nouvelle économie | non | oui | T-054, T-241, T-243, T-364, T-539, T-549, T-605 (lien indirect) | T-365 | L-424, L-544, L-545, L-554, L-632 | Cantin 29/11 : la renaissance se décide dans ce tableau (L-545 mis de côté) — proposition : oui, variante A de Cantin (L-632) et seul l'argent part (RebirthKeepAll) |
| oui | `LuckModelV2` (+ `LuckModelV2Dev`) | Nouveau calcul de la chance (achetée × arbre × serveur, sans plafond) | non | oui | T-054, T-214, T-241, T-243, T-356, T-366, T-539, T-605 (lien indirect) | T-365 | L-401, L-414, L-424 | va avec la nouvelle économie ; Cantin confirme |
| oui | `WeeklyNoPrivate` (+ `WeeklyNoPrivateDev`) | Les serveurs privés payants ne comptent pas dans les classements de la semaine | non | oui | T-360, T-361 | — | L-351 | classements justes |

### Autres (absentes de la fiche du 27/11)

| Au lancement ? | Fonction | Ce que ça fait | PROD | DEV | Tests ouverts | Hors liste | Lignes L- | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| oui | `ShopTabHitFix` (+ `ShopTabHitFixDev`) | Cantin (06/12 : « les boutons de catégories du shop sont parfois cliquables sans que l'action ne se passe ») : un bouton rangé par un layout (onglets … | non | oui | T-599 (lien indirect) | — | L-631 | correctif |
| oui | `ChaseContactReach` (+ `ChaseContactReachDev`) | 28/11 (Cantin : « le vigile court sur le joueur environ 1 seconde puis l'attrape, même s'il n'est pas encore tout près » ; capture seulement au contac… | non | oui | T-500 (lien indirect) | — | — |  |
| oui | `ChaseCloseFactor` (+ `ChaseCloseFactorDev`) | 03/12 (Cantin : « à même différence de speed, le vigile doit nous attraper environ 2 fois plus tôt ») : sous le panneau seulement (Speed affichée < pa… | non | oui | T-552 (lien indirect) | — | — |  |
| oui | `WitnessGhost` (+ `WitnessGhostDev`) | 01/12 (Cantin : « enlève la collision des bots qui se baladent dans la map ») : les joueurs traversent les témoins (PNJ qui se promènent dans le coulo… | non | oui | T-534 (lien indirect) | — | — |  |
| oui | `Passersby` (+ `PassersbyDev`) | 02/12 (L-585, L-587, Clément) : passants du marché qui poussent un caddie sur les trottoirs de la zone 1, sur le circuit des témoins ; regardent au br… | non | oui | T-540, T-556 (lien indirect) | — | L-585, L-587, L-590 | ta demande (L-585) |
| oui | `PadClientText` (+ `PadClientTextDev`) | 02/12 (audit fps L-561 point 4, L-563 point 4 : trafic réseau répétitif) : le serveur ne réécrit plus chaque seconde le montant des plaques CollectPad… | non | oui | T-548 (lien indirect) | — | L-561, L-563 | fluidité (audit fps L-561, L-563) |
| oui | `GuardGaitThrottle` (+ `GuardGaitThrottleDev`) | 02/12 (L-561 point 5, L-563) : AnimationTrack:AdjustSpeed et le choix Run ou Sprint d'un vigile ne sont refaits que si sa WalkSpeed a changé de plus d… | non | oui | T-548 (lien indirect) | — | L-561, L-563 | fluidité (audit fps L-561, L-563) |
| oui | `OwnerInventoryState` (+ `OwnerInventoryStateDev`) | 02/12 (L-561 point 6, L-563 point 6) : l'état de l'inventaire (Shared/InventoryState, 3,5 à 5 Ko) n'est plus un attribut du Player, répliqué aux 6 jou… | non | oui | T-548 (lien indirect) | — | L-561, L-563 | fluidité (audit fps L-561, L-563) |
| oui | `WindowHPNear` (+ `WindowHPNearDev`) | 02/12 (L-561 point 8) : WindowHP (PV d'une vitrine ou d'une porte) n'est plus envoyé à tous, mais aux joueurs à moins de Shatter.HitBroadcastRadius st… | non | oui | T-548 (lien indirect) | — | L-561 | fluidité (audit fps L-561, L-563) |
| oui | `TrainTapSkip` (+ `TrainTapSkipDev`) | 02/12 (L-561 point 8) : le client n'envoie plus TrainTap au tapis tant que Training.Treadmill.TapBonus vaut 0 (le serveur n'en fait rien d'autre que c… | non | oui | T-548 (lien indirect) | — | L-561 | fluidité (audit fps L-561, L-563) |
| oui | `BotWalk` (+ `BotWalkDev`) | a539 (L-506) : le robot de la boutique (BotService) joue Walk en revenant à sa place, au lieu de Run ; T-453 pas encore passé (C2) : false en PROD, al… | non | oui | T-453 | — | L-506 |  |
| oui | `MutationTextureTint` (+ `MutationTextureTintDev`) | a542 (L-512, Clément 28/11 : « l'effet diamant, tout est bleu ») : sur les objets texturés, une mutation dont FX_Mutation_<Id> porte TextureMode = "Ti… | non | oui | T-462 | — | L-512 | ta demande (L-512) |
| oui | `ArmoredVanBurst` (+ `ArmoredVanBurstDev`) | a509 (L-457, Clément 26/11) : à la casse du fourgon, le colis de chaque casseur récompensé jaillit derrière lui et s'ouvre sur place comme ceux du cam… | non | oui | T-397, T-445, T-601 | — | L-457 | ta demande (L-457) |
| oui | `ArmoredVanV2` (+ `ArmoredVanV2Dev`) | a516 (décision de Cantin, 27/11) : fourgon V2, jauge en 6 paliers de 25 s (zone 6 au départ, zone 1 à la fin), seuils de dégâts fixes, 12 colis de la … | non | oui | T-397, T-445, T-465, T-565, T-601 (lien indirect) | — | L-457, L-489 | décision de Cantin (27/11) |
| oui | `VanClientMotion` (+ `VanClientMotionDev`) | a595 (audit réseau et fps L-561, L-563) : gros mouvements joués chez chaque client au lieu d'être répliqués image par image (Shared/ClientMotion, Clie… | non | oui | T-547, T-552, T-595, T-601 (lien indirect) | — | L-561, L-563 | fluidité (audit fps L-561, L-563) |
| oui | `VanBillboardDistance` (+ `VanBillboardDistanceDev`) | Cantin (06/12 : « il faut que l'UI du camion blindé ne soit pas visible dans toute la map et que la grosseur de l'UI varie selon la distance ») : bill… | non | oui | T-601 (lien indirect) | — | — |  |
| oui | `NightWallClientMotion` (+ `NightWallClientMotionDev`) | mur de nuit : montée et descente (NightCycleService)  | non | oui | T-547 (lien indirect) | — | — | fluidité (audit fps L-561, L-563) |
| oui | `ShutterClientMotion` (+ `ShutterClientMotionDev`) | rideaux des magasins PNJ : chute et remontée (StoreHeistService)  | non | oui | T-547 (lien indirect) | — | — | fluidité (audit fps L-561, L-563) |
| oui | `LoadingReal` (+ `LoadingRealDev`) | a532 (Cantin, 28/11) : vrai écran de chargement (ReplicatedFirst/First/LoadingScreen et LoadingFlow) : on entre dans le jeu quand le jeu, le profil, l… | non | oui | T-474 (lien indirect) | — | L-517 |  |
| oui | `ShopBackPieceOffset` (+ `ShopBackPieceOffsetDev`) | a540 (L-509, Clément 27/11) : boutique coupée, les pièces fines du fond (ShopStageService) sont posées ShopGrowth.BackPieceOffset derrière le nouveau … | non | oui | T-456 | — | L-509 |  |
| oui | `BdOutlinesRarest` (+ `BdOutlinesRarestDev`) | L-609 (Clément, 03/12 : « le best item devant notre shop doit avoir le contour noir ») : l'objet du grand socle « BEST ITEM » (copie RarestItem posée … | non | oui | T-564 | — | L-609 | ta demande (L-609) |
| oui | `AuraCarryMode` (+ `AuraCarryModeDev`) | a541 (L-511, piste A, Clément 28/11) : pendant qu'un joueur porte (attribut Carrying du Player, CarryService), chez tous les joueurs, chaque Attachmen… | non | oui | T-461, T-592 | — | L-511, L-551 | ta demande (L-511) |
| oui | `SecuredCardV2` (+ `SecuredCardV2Dev`) | a521 (L-405, Clément 25 et 26/11) : carte ITEM SECURED spectaculaire (Controllers/Escape/SecuredCard, réglages Config/SecuredCard) : l'objet en 3D dan… | non | oui | T-368, T-423, T-449, T-602, T-606 | — | L-396, L-405 | ta demande (L-405) |
| oui | `SafeLineFlash` (+ `SafeLineFlashDev`) | a521 (L-465, Clément 26/11) : à l'arrivée en zone safe, UI_Escape.Flash plein sur 2 images puis effacé en 0,15 s, à la couleur de la rareté de l'objet… | non | oui | T-405, T-449, T-602, T-606 | — | L-465 |  |
| oui | `CrossServerAnnounce` (+ `CrossServerAnnounceDev`) | a521 (L-405, Clément 25/11 : « oui les plus grosses ») : un objet ramené de très grande valeur (ou un Secret) est annoncé sur les autres serveurs (Mes… | non | oui | T-368, T-423, T-449, T-467, T-602, T-606 | — | L-405, L-495 |  |
| oui | `UnboxHitLuck` (+ `UnboxHitLuckDev`) | a523 (L-462, Clément 26/11 : « chaque coup de l'animation fait monter la luck ») : pendant l'ouverture d'un colis de rayon, la chance tirée est la bas… | non | oui | T-335, T-451, T-495, T-535, T-538, T-576, T-606 | T-402 | L-376, L-462, L-537, L-604 |  |
| oui | `LuckTiers` (+ `LuckTiersDev`) | a523 (L-442, Clément 27/11 : « plein de versions en fonction des paliers de luck ») : le compteur « ×N LUCK » (BB_ShelfOpen.Row.Luck, BB_UnboxOdds.Odd… | non | oui | T-382, T-451, T-495, T-524, T-525 | — | L-442, L-537, L-567, L-568 |  |
| oui | `RarityVeil` (+ `RarityVeilDev`) | L-567 point 1 (chef UI 29/11, « l'effet premium de Break and Steal an Egg ») : voile de rareté UI_RarityVeil.Veil chez l'ouvreur à l'éclatement du col… | non | oui | T-524, T-542, T-544 | — | L-567, L-592 |  |
| oui | `UnboxCounterV2` (+ `UnboxCounterV2Dev`) | L-567 point 2 : compteur BB_UnboxOdds v2 pendant les coups : trèfle Odds.LuckIcon collé au texte, montée continue (un chiffre par image, jusqu'à la mê… | non | oui | T-524, T-542, T-544, T-559 | — | L-567, L-592, L-599 |  |
| oui | `UnboxV5` (+ `UnboxV5Dev`) | a593 (Cantin 02/12 ; L-553, L-573 point 2 ; Config/Unbox.New.V5, Shared/UnboxPlan, Controllers/Reveal/Unbox) : ouverture v5, aperçu. Plus de bond sur … | non | oui | T-527, T-545, T-576, T-594 | — | L-553, L-573, L-593, L-597, L-604 | Clément 07/12 : oui |
| oui | `UnboxCounterSteps` (+ `UnboxCounterStepsDev`) | L-599 (Clément 02/12 : « pas continu, mais à des moments cruciaux ») : avec le compteur v2 (UnboxCounterV2), le « ×N LUCK » monte par paliers : il mon… | non | oui | T-559 | — | L-599 | ta demande (L-599) |
| oui | `UnboxItemRoll` (+ `UnboxItemRollDev`) | Cantin (06/12, suite de L-600, aperçu) : à l'ouverture d'un colis de rayon de magasin PNJ, à la place du passage des silhouettes, un défilement d'obje… | non | oui | T-594 (lien indirect) | — | L-600, L-627 | Clément 07/12 : oui |
| oui | `BoxFitsItem` (+ `BoxFitsItemDev`) | L-601 (Clément 02/12 : « la boîte doit être proportionnelle à l'item ») : avec l'espacement v2 (UnboxSpacingV2), le colis grossi de l'ouverture vise l… | non | oui | T-560 | — | L-601 | ta demande (L-601) |
| oui | `WeightIncomeV2` (+ `WeightIncomeV2Dev`) | a513 (Cantin, 27/11 ; liaison L-444 b) : poids → revenu proportionnel (10 kg ×1, 100 kg ×10, 10 000 kg ×1 000 : Config/Weight.IncomeExponentV2), palie… | non | oui | T-373, T-384, T-441, T-442, T-539, T-605 | — | L-444 | va avec la nouvelle économie ; Cantin confirme |
| oui | `WeightTail` (+ `WeightTailDev`) | a528 (Cantin, 28/11) : poids sans limite au-dessus de 10 000 kg. a528a : étiquettes Titan (Weight.TitanFrom) et Cosmic (Weight.CosmicFrom) au-dessus d… | non | oui | T-493, T-505 (lien indirect) | — | L-536 | va avec la nouvelle économie ; Cantin confirme |
| oui | `HugeWeightSize` (+ `HugeWeightSizeDev`) | Cantin 28/11, variante A : la courbe de la taille Config/Weight.ScaleCurve passe à ×5 à 100 kg, ×12 à 500 kg, ×20 à 1 000 kg, ×40 à 2 500 kg, ×80 à 5 … | non | oui | T-505, T-521 (lien indirect) | — | — | va avec la nouvelle économie ; Cantin confirme |
| oui | `WeightAllBoxes` (+ `WeightAllBoxesDev`) | Cantin (06/12 : « il faut mettre en place le poids pour tous les colis du jeu, ils sont oubliés dans certains colis ») : l'objet de chaque colis reçoi… | non | oui | T-606 (lien indirect) | — | — | va avec la nouvelle économie ; Cantin confirme |
| oui | `LuckAdditive` (+ `LuckAdditiveDev`) | a513 (Cantin, 27/11, « tout V0 ») : les bonus de chance s'additionnent comme le joueur les lit (×3 et ×2 donnent ×5 : la somme des bonus actifs, ×1 sa… | non | oui | T-373, T-384, T-441, T-442, T-539, T-605 (lien indirect) | — | L-444 | va avec la nouvelle économie ; Cantin confirme |
| oui | `UnboxSpacingV2` (+ `UnboxSpacingV2Dev`) | a536 (L-502 et L-504, recette du chef animation du 28/11 ; Config/Unbox.New StandFaceGap à EndStandMinGap, Controllers/Reveal/Unbox) : espacement v2 d… | non | oui | T-458, T-459 | — | L-502, L-504 |  |
| oui | `UnboxToolGrip` (+ `UnboxToolGripDev`) | a536 (L-508, Controllers/Reveal/Unbox.takeTool et poseTool) : un TOOL_Unbox_* livré en Tool est posé dans la main avec son Grip (Handle = RightGripAtt… | non | oui | T-455 | — | L-508 |  |
| oui | `OwnerSolidWalls` (+ `OwnerSolidWallsDev`) | a456 (L-334, Clément 24/11 : « tes vitres te bloquent aussi, tu sors par la porte ») : dans sa boutique, le propriétaire ne traverse plus que sa porte… | non | oui | T-440 | — | L-050, L-334 | ta demande (L-334) |
| oui | `RewardsClaimedGrey` (+ `RewardsClaimedGreyDev`) | a508 (L-474 point 1, chef UI 26/11) : récompense réclamée, DailyClaimButton et WeeklyClaimButton de UI_Rewards prennent le dégradé gris ClaimedGradien… | non | oui | T-414, T-439 | — | L-474 |  |
| oui | `SkillTreePhoneZoom` (+ `SkillTreePhoneZoomDev`) | a508 (L-475 point 2, Clément 26/11 : textes des tuiles de 5 à 8 px sur téléphone) : sur téléphone (tactile sans clavier), l'arbre de compétences s'ouv… | non | oui | T-349, T-415, T-439, T-489 | — | L-475, L-531 | téléphone |
| oui | `GuardScale` (+ `GuardScaleDev`) | a518 (L-437, Clément 27/11 : « les vigiles doivent être 1,5 fois plus gros que les joueurs ») : chaque vigile de magasin et de nuit en jeu est mis à C… | non | oui | T-378, T-446, T-584, T-595, T-603, T-604 | — | L-437 | ta demande (L-437) |
| oui | `GuardDayPatrol` (+ `GuardDayPatrolDev`) | a518 (L-438, Clément 27/11 : « les vigiles doivent tourner dans le magasin au lieu qu'ils apparaissent de nulle part ») : un vigile par magasin PNJ fa… | non | oui | T-379, T-446, T-568, T-584, T-595, T-603, T-604 | — | L-438, L-602 | ta demande (L-438) |
| oui | `GuardCatchRagdoll` (+ `GuardCatchRagdollDev`) | a518 (L-426, Clément 25/11 et 26/11) : attrapé par un vigile de magasin, le voleur part en ragdoll assez loin (Guard/CatchRagdoll, Config/Guards.Catch… | non | oui | T-446, T-584, T-595, T-603, T-604 | — | L-426 |  |
| oui | `GuardCatchRagdollOnly` (+ `GuardCatchRagdollOnlyDev`) | a537 (L-501, Clément 28/11 : « Ragdoll seul ») : à la capture de jour en ragdoll (GuardCatchRagdoll ci-dessus), seul le ragdoll se joue : plus de Knoc… | non | oui | T-457, T-595 | — | L-501 | ta demande (L-501) |
| oui | `CatchThrowV2` (+ `CatchThrowV2Dev`) | a600 (02/12, premier aperçu, à juger avec Clément) : à la capture de jour en ragdoll (GuardCatchRagdoll ci-dessus), projection qui croît avec la vites… | non | oui | T-446, T-457, T-595 (lien indirect) | — | — | Clément 07/12 : oui |
| oui | `StrikeFeel` (+ `StrikeFeelDev`) | a519 (L-448, Clément 26/11, repasse animation point 12) : coups plus secs et course portée calée, sur le joueur local (Shared/Anim/StrikeFeel, valeurs… | non | oui | T-388, T-447 | — | L-448 |  |
| oui | `HitVariants` (+ `HitVariantsDev`) | a538 (L-505, Clément 27/11) : coups variés, une série de Hit_* par arme (Config/Tools.HitAnimations), tirée au hasard à chaque frappe de vitrine, jama… | non | oui | T-452, T-514, T-517, T-527, T-541 | — | L-505, L-562, L-573 |  |
| oui | `ToolIdle` (+ `ToolIdleDev`) | L-562 (suite de L-510 ; Clément 29/11 : « mettez-les sur l'épaule plutôt que de les laisser là brimbalant ») : outil ou petit objet en main, hors coup… | non | oui | T-454, T-460, T-514, T-517, T-546 | — | L-499, L-500, L-507, L-510, L-562 | ta demande (L-562) |
| oui | `MovingKickSwap` (+ `MovingKickSwapDev`) | L-562 (Clément 29/11) : Hit_Fists_Kick anime les jambes ; quand le perso bouge (Humanoid.MoveDirection.Magnitude au- dessus de Config/AnimFeel.MovingK… | non | oui | T-514, T-517, T-546 | — | L-562 |  |
| oui | `WeaponsV2` (+ `WeaponsV2Dev`) | 01/12 (L-578, L-579, L-581, Clément : 21 armes au lieu de 7) : les 12 armes intermédiaires de Config/Tools (New) dans la boutique d'armes. Éteint : le… | non | oui | T-539, T-589 (lien indirect) | — | L-578, L-579, L-581, L-586 | 21 armes, ta demande (L-578) |
| oui | `NoHitWhenCaught` (+ `NoHitWhenCaughtDev`) | Règle de Cantin (29/11) : une fois la capture confirmée par le serveur (vigile de jour ou de nuit, policier, conducteur : GuardService.IsStunned, posé… | non | oui | T-522 (lien indirect) | — | — | règle de Cantin |
| oui | `OneWindowAtATime` (+ `OneWindowAtATimeDev`) | Règle de Cantin (06/12) : une vitrine à la fois. Dès son premier coup compté sur la vitrine d'un magasin PNJ, un joueur ne fait plus aucun dégât à la … | non | oui | T-603 (lien indirect) | — | — | règle de Cantin (06/12) |
| oui | `OpenNowOnLocked` (+ `OpenNowOnLockedDev`) | a520 (L-410, Clément 25/11 : « skip le temps en cliquant sur E ») : E sur son objet posé encore sous antivol ouvre la fenêtre d'achat d'Open Now (pali… | non | oui | T-407, T-448 | — | L-410, L-467 | avec la boutique Robux (oui, Clément 07/12) |
| oui | `DawnBoxAnnounce` (+ `DawnBoxAnnounceDev`) | a457 (L-335 point 2, Clément 24/11) : l'annonce des caisses rares part au lever du jour (fin de la nuit), une seule phrase « A LEGENDARY box is in Zon… | non | oui | T-299, T-343, T-395 | — | L-335 |  |
| oui | `ShopInfoSafeZone` (+ `ShopInfoSafeZoneDev`) | a457 (L-335 point 3, Clément 24/11) : les panneaux BB_ShopInfo des boutiques des autres s'allument dès que le joueur local est dans une zone `SafeZone… | non | oui | T-299, T-343, T-395 | — | L-335 |  |
| oui | `ServerWinSound` (+ `ServerWinSoundDev`) | a522 (L-455, Clément 26/11) : un objet ramené en zone safe fait entendre aux autres joueurs le son de victoire du serveur Heist_ServerWin, en 3D à l'e… | non | oui | T-299, T-395 | — | L-455 |  |
| oui | `HeldIncomeAll` (+ `HeldIncomeAllDev`) | a469 (Cantin, 25/11) : le revenu de l'objet tenu en main (BB_HeldIncome, « $300/s ») vu par tous les joueurs, pas seulement le porteur (Config/HeldIte… | non | oui | T-198, T-450 (lien indirect) | — | L-370 |  |
| oui | `HeldItemHandGrip` (+ `HeldItemHandGripDev`) | Cantin 28/11 (objets tenus qui flottent devant la main : glace arc-en-ciel, axolotl) : la main prend un petit objet de l'inventaire par le bas (Config… | non | oui | T-503 (lien indirect) | — | — |  |
| oui | `GainFlyToCounter` (+ `GainFlyToCounterDev`) | a524 (L-447, Clément 26/11, repasse point 11) : les billets d'un gain ponctuel (récompense, prime de l'index) et des gains hors ligne réclamés s'écart… | non | oui | T-387, T-450 | — | L-447 |  |
| oui | `DisplayPlaceMoment` (+ `DisplayPlaceMomentDev`) | a524 (L-466, Clément 26/11) : objet posé sur un présentoir chez le joueur local (GainController.incomeFly) : l'objet blanc puis ses couleurs (Highligh… | non | oui | T-406, T-450 | — | L-466 |  |
| oui | `BoxZoneTag` (+ `BoxZoneTagDev`) | a517 (demande de Cantin, 27/11) : étiquette « ZONE N » sur un colis d'une zone plus haute que celle de l'endroit (rayon d'événement du camion ou du fo… | non | oui | T-469, T-494, T-538, T-565, T-606 (lien indirect) | — | L-498 |  |
| oui | `AdminForceUnbox` (+ `AdminForceUnboxDev`) | a527 (Cantin, 28/11, pour une vidéo) : commande d'admin ForceNextUnbox (Config/Admin, AdminService) : l'admin choisit l'objet, le poids et la mutation… | non | oui | T-451, T-492, T-594, T-606 (lien indirect) | — | — | commande d'admin seulement (vidéos) |
| oui | `TreadmillCasino` (+ `TreadmillCasinoDev`) | L-539 (Clément, 28/11 : « Oui, validé ») : tapis Casino, PLOT_Treadmill_Casino, ajouté à la fin de Config/Upgrades.TreadmillVariants (MachineVariantSe… | non | oui | T-496 | — | L-539 | validé (L-539) |
| oui | `ZoneLuckScale` (+ `ZoneLuckScaleDev`) | L-441, L-538 (Cantin 28/11, variante B) : à l'ouverture d'un colis de rayon de magasin PNJ, la luck (« ×N LUCK ») et la cote (« 1 IN N », BB_UnboxOdds… | non | oui | T-382, T-495, T-535, T-555 | — | L-441, L-538 | va avec la nouvelle économie ; Cantin confirme |
| oui | `AntiTheftTag` (+ `AntiTheftTagDev`) | L-546 (Clément, 28/11 : « Antivol c'est top ») : sur un objet sous antivol posé au sol, le badge de magasin ReplicatedStorage/Assets/FX/FX_AntiTheft/T… | non | oui | T-517, T-522, T-576 | — | L-546, L-604 |  |
| oui | `OwnSignsOnly` (+ `OwnSignsOnlyDev`) | L-550 (Clément, 29/11 : « on ne voit que nos panneaux d'amélioration, pas les autres ») : UpgradeController ne pose les panneaux UpgradeSign que sur l… | non | oui | T-517, T-518, T-522 | — | L-550 |  |
| oui | `SignAtUpgrade` (+ `SignAtUpgradeDev`) | L-607 (relance de L-411, Clément 03/12 : « le panneau d'amélioration doit être à l'endroit de l'amélioration ») : UpgradeController pose le panneau de… | non | oui | T-428, T-561 | — | L-411, L-607 |  |
| oui | `ExclusiveShowcase` (+ `ExclusiveShowcaseDev`) | L-548 (Clément, 28/11) : caisse exclusive du hub (ENV_Hub_ExclusiveShowcase, ExclusiveShowcaseController) : billboard BB_ExclusiveShowcase (prix du lo… | non | oui | T-407, T-517, T-519, T-522 | — | L-467, L-548 | avec la boutique Robux (oui, Clément 07/12) |
| oui | `RewardsRealGain` (+ `RewardsRealGainDev`) | L-549 (Clément, 28/11) : UI_Rewards, DailyPage : le vrai gain dans DayN.RewardName (jour d'argent : montant calculé par RewardService, attribut Reward… | non | oui | T-517, T-520, T-522 | — | L-549 |  |
| oui | `GrabRefusedStop` (+ `GrabRefusedStopDev`) | 29/11 (Cantin : Grab part au Triggered, avant la réponse du serveur) : prise d'un objet du rayon refusée par le serveur (pas d'attribut Carrying après… | non | oui | T-522 (lien indirect) | — | — | correctif |
| oui | `WheelStoreReveal` (+ `WheelStoreRevealDev`) | Cantin 29/11 (« la luck manque sur le colis de la roue ») : l'ouverture du colis gagné à la roue (BOX, RARE BOX ; WheelService, MonetizationService.St… | non | oui | T-530 (lien indirect) | — | — |  |
| oui | `GiftStoreReveal` (+ `GiftStoreRevealDev`) | 01/12 (Cantin : « les colis [offerts], ça soit exactement comme dans la zone où est le colis ») : l'ouverture d'un colis de zone offert (récompenses d… | non | oui | T-538 (lien indirect) | — | — |  |
| oui | `RevealCardV2` (+ `RevealCardV2Dev`) | L-568 (Cantin 02/12, validé en DEV) : la carte de révélation BB_Reveal (RevealController, Controllers/Reveal/Card, Config/Reveal.Card) : lignes montré… | non | oui | T-525, T-542, T-544 | — | L-568, L-592 |  |
| oui | `RebirthKeepAll` (+ `RebirthKeepAllDev`) | L-545 (Clément, 28/11 : « Seul l'argent part ») : à la renaissance, le joueur ne perd que son argent (Cash) ; il garde objets, colis, présentoirs, Spe… | non | oui | T-549 (lien indirect) | — | L-545, L-595 | ta décision : seul l'argent part (L-545) |
| oui | `TrainingTiers` (+ `TrainingTiersDev`) | L-547 (Clément, 28/11) : entraînement en paliers ×2 → ×4 → ×8 → ×16 → ×32 → ×64 (Config/Monetization.TrainingTiers : DoubleTraining redevient le ×2, l… | non | oui | T-549 (lien indirect) | — | L-547, L-595, L-634 | ta demande (L-547) ; Clément 07/12 : pas de palier ×2 Training, les paliers vont de ×4 à ×64 (L-634) |
| oui | `TrainingTierPicker` (+ `TrainingTierPickerDev`) | L-617 (Cantin, 05/12) : avec TrainingTiers, la carte Training de la boutique Robux écrit « Treadmill gains: ×A → ×B » (gain actuel → gain du palier de… | non | oui | T-581 | — | L-617 | avec la boutique Robux (oui, Clément 07/12) |
| oui | `RobuxPriceStrict` (+ `RobuxPriceStrictDev`) | L-617 (Cantin, 05/12) : boutique Robux ouverte, une offre en vente dont le prix n'est pas (encore) lu chez Roblox écrit « Buy » dans Price, jamais le … | non | oui | T-581 | — | L-617 | avec la boutique Robux (oui, Clément 07/12) |
| oui | `RewardsV2` (+ `RewardsV2Dev`) | L-577 (Clément, 01/12) : récompenses du jour v2 (Config/Rewards.DailyV2) : J2 = le colis Épique, J7 = colis de zone NextZone (a598), J5 = une arme (Ki… | non | oui | T-549, T-551 (lien indirect) | — | L-577, L-595 |  |
| oui | `GuardThroughShutter` (+ `GuardThroughShutterDev`) | a599 (Cantin, 02/12 : « les vigiles restent parfois bloqués ») : le rideau (`Shutter`) et la porte (`Door`) de chaque magasin PNJ passent dans le grou… | non | oui | T-550, T-552, T-584, T-595 (lien indirect) | — | — | correctif |
| oui | `SingleChaser` (+ `SingleChaserDev`) | a599 (Cantin, 02/12 : « un seul vigile qui poursuit, toujours le même ») : un seul vigile de jour par magasin PNJ en poursuite (au lieu de Balance.Gua… | non | oui | T-550, T-552, T-584, T-595 (lien indirect) | — | L-118, L-615, L-618, L-635 | Clément 07/12 : oui (réponse A à L-615) ; avec la réponse C à L-618 : personne n'entre après les 10 s (L-635) |
| oui | `PvPChaseFeel` (+ `PvPChaseFeelDev`) | a599 (Cantin, 02/12 : « même ressenti quand on vole chez un joueur ») : pendant le portage d'un objet volé dans une boutique (joueur ou bot, payload P… | non | oui | T-550, T-552, T-584, T-595 (lien indirect) | — | — |  |
| oui | `GiftPreview` (+ `GiftPreviewDev`) | a598 (Cantin, 02/12) : aperçu du cadeau du jour (RewardService, Config/Rewards.Preview) : UNE fois par profil, un message Notify juste après le premie… | non | oui | T-551 (lien indirect) | — | — |  |
| oui | `RetryAfterCatch` (+ `RetryAfterCatchDev`) | a598 (Cantin, 02/12) : événement custom RetryAfterCatch (TelemetryService) : après une capture déjà comptée (GuardCatch), le premier coup accepté par … | non | oui | T-551 (lien indirect) | — | — | mesure pour le tableau de bord |
| oui | `HeistSecuredEvent` (+ `HeistSecuredEventDev`) | a598 (Cantin, 02/12) : événement custom HeistSecured (RewardService) : un objet volé dans un magasin PNJ rangé sous antivol à l'entrée de la zone safe… | non | oui | T-551 (lien indirect) | — | — | mesure pour le tableau de bord |
| oui | `HeistZoneReference` (+ `HeistZoneReferenceDev`) | a598 (Cantin, 02/12) : zone de référence des cadeaux de RewardService (J2, J4, J7, paliers de 15 et 60 min, coffre de la semaine) = la zone la plus ha… | non | oui | T-551 (lien indirect) | — | — |  |
| oui | `TreadmillLock` (+ `TreadmillLockDev`) | L-608 (Clément, 03/12 : « une zone en cercle autour du treadmill […] pour sortir, il faut sauter ») : zone de montée du tapis = un cercle de Training.… | non | oui | T-562 | — | L-608 | ta demande (L-608) |
| oui | `GuardAlert` (+ `GuardAlertDev`) | L-602 (Clément 03/12) : le vigile de ronde (GuardDayPatrol) passe en alerte quand un joueur entre dans son magasin : lampe allumée, jauge « ? » au-des… | non | oui | T-568, T-580, T-588, T-590 | — | L-602, L-616 | ta demande (L-602) |
| oui | `StoreStealth` (+ `StoreStealthDev`) | L-616 (Cantin, 05/12, décision durable : braquage sous surveillance ; demande GuardAlert pour la jauge) : le chrono du braquage ne sert plus qu'à entr… | non | oui | T-580, T-582, T-588, T-590 | — | L-616, L-635 | décision durable de Cantin (L-616) ; Clément 07/12 : sans le point (3), personne n'entre après les 10 s (réponse C à L-618, L-635, Cantin confirme) |
| oui | `StealthLightOnCarry` (+ `StealthLightOnCarryDev`) | Cantin (06/12 : « quand on a récupéré l'item après un colis, il ne faut plus que le magasin soit noir à l'intérieur ») : avec StoreStealth, dès que le… | non | oui | T-600 (lien indirect) | — | — |  |
| oui | `ClientCosmetics` (+ `ClientCosmeticsDev`) | Cantin (06/12, audit L-566) : les effets d'aura et de trail (copies des FX_Aura_* / FX_Trail_* de Clément, pièces WeldTo, aura et trail V0) ne sont pl… | non | oui | T-592 (lien indirect) | — | L-566 | fluidité (L-566) |
| oui | `GuardFlashlight` (+ `GuardFlashlightDev`) | Cantin (05/12 : « il faut que le vigile ait une vraie lampe torche lorsqu'il patrouille ») : une lampe torche en main droite des vigiles de magasin et… | non | oui | T-584 (lien indirect) | — | L-623 | il faut d'abord ton modèle de lampe (L-623) |
| oui | `GuardLightCone` (+ `GuardLightConeDev`) | Cantin (05/12 : « il faut que la lumière du vigile qui patrouille soit vraiment visible, limite que ça fasse un cône de lumière […], rend l'ambiance p… | non | oui | T-590 (lien indirect) | — | L-624, L-628 | il faut d'abord ton design du cône (L-624, L-628) |
| oui | `ClientMarkerSounds` (+ `ClientMarkerSoundsDev`) | Cantin (06/12, audit L-566) : les 7 sons ponctuels des PNJ (Catch_Impact des vigiles de jour, de nuit et des conducteurs ; appel, flash et arrivée de … | non | oui | T-591 (lien indirect) | — | L-566 | fluidité (L-566) |
| oui | `GuardPatrolSmooth` (+ `GuardPatrolSmoothDev`) | Cantin (06/12 : « le garde ne marche pas fluidement dans le magasin quand il patrouille ») : le vigile de jour en ronde passe ses points sans s'arrête… | non | oui | T-593 (lien indirect) | — | — |  |
| oui | `GuardNavV2` (+ `GuardNavV2Dev`) | Cantin (06/12 : « reprends le déplacement des vigiles en DEV […] je veux que le vigile contourne proprement les étagères et les murs en ronde, en insp… | non | oui | T-597 (lien indirect) | — | — |  |
| oui | `SettingsFix` (+ `SettingsFixDev`) | Cantin (06/12 : « dans réglages, des boutons ne fonctionnent pas ») : les 6 rangées de la maquette du 22/11 (L-432), montrées dans UI_Settings depuis … | non | oui | T-426, T-602 | — | L-432 | correctif |
| oui | `ChaseOnTake` (+ `ChaseOnTakeDev`) | Cantin (05/12 : « lorsque l'on choppe l'item, le vigile doit nous poursuivre ») : avec GuardAlert, l'objet sorti d'un colis d'un magasin PNJ fait part… | non | oui | T-568, T-585 | — | L-602 |  |
| oui | `HeistNoTimer` (+ `HeistNoTimerDev`) | Cantin (05/12 : « retirer le chrono heist vu que y a plus de temps pendant un braquage, et mettre une musique tension lors du braquage ») : avec le br… | non | oui | T-582 (lien indirect) | — | — |  |
| oui | `ShelfSight` (+ `ShelfSightDev`) | Cantin (05/12 : « on peut prendre un colis à travers une étagère ») : ouverture d'un colis et prise de l'objet sorti refusées par le serveur quand un … | non | oui | T-583 (lien indirect) | — | — | correctif |
| oui | `GuardInspect` (+ `GuardInspectDev`) | Cantin (05/12, premier aperçu du vigile intelligent ; avec GuardAlert et StoreStealth) : le vigile de ronde qui a assez aperçu un joueur (Guards.Inspe… | non | oui | T-588 (lien indirect) | — | — | va avec le braquage sous surveillance |
| oui | `GuardConeMatch` (+ `GuardConeMatchDev`) | Cantin (06/12 : « parfois, je traverse le faisceau de sa lampe sans réaction visible. Vérifie si le cône que je vois à l'écran correspond à celui que … | non | oui | T-604 (lien indirect) | — | — | correctif |
| oui | `GuardNoticeTrot` (+ `GuardNoticeTrotDev`) | Cantin (06/12 : « dès que le vigile m'aperçoit dans sa lumière, il interrompt sa ronde, se tourne vers moi et commence à me suivre au petit trot penda… | non | oui | T-604 (lien indirect) | — | — |  |
| non | `ShopDefenseMark` (+ `ShopDefenseMarkDev`) | L-605 (Clément, 03/12) : défense de la boutique. Chaque coup compté sur la porte d'un vrai joueur marque le frappeur sur cette boutique (PvP.DefenseMa… | non | oui | T-351, T-570 | — | L-605 | Clément 07/12 : défense plus tard (L-605) |
| non | `ShopLockGate` (+ `ShopLockGateDev`) | L-606 (Clément, 03/12 : « la vitre est juste pareil, juste il y a un texte ») : une grille de fer tombe devant la porte d'une boutique de joueur verro… | non | oui | T-571 | — | L-606 | Clément 07/12 : défense plus tard (L-606) |
| non | `GlassHealthBar` (+ `GlassHealthBarDev`) | L-610 (Clément, 03/12 ; apparence seulement) : barre de vie BB_GlassHealth de Clément au-dessus de la porte des boutiques de joueurs (WindowController… | non | oui | T-563 | — | L-610 | Clément 07/12 : défense plus tard (L-610) |
| oui | `TutorialV2` (+ `TutorialV2Dev`) | L-603 (Clément, 03/12 : tuto « horrible, incompréhensible » ; paquet du chef UI du 30/11) : tutoriel plus lisible, côté client seulement (TutorialCont… | non | oui | T-569 | — | L-262, L-603 | ta demande (L-603) |
| oui | `TutorialV3` (+ `TutorialV3Dev`) | Décision de Cantin (05/12 : « on ne va plus donner d'argent pour aider à acheter l'arme car il va devoir acheter "plunger" et tu retires l'étape 9 et … | non | oui | T-580, T-589 | — | L-616 | décision de Cantin (05/12) |
| non | `Lockpick` (+ `LockpickDev`) | L-604(Clément, 03/12 ; effet décidé par Clément, Cantin 05/12) : crochetage du cadenas d'un objet posé sous antivol (Config/Lockpick, Shared/Lockpick,… | non | oui | T-576 | — | L-544, L-554, L-604, L-621 | Clément 07/12 : le crochetage se joue pendant l'ouverture du colis, pour augmenter la chance de cette ouverture, pas sur l'objet posé sous antivol ; le code actuel est à refaire (L-604) |
| oui | `TruckBoxZoneLuck` (+ `TruckBoxZoneLuckDev`) | 05/12 (Cantin : « les colis des camions doivent avoir un ui de luck pareil que selon leur zones comme tous les autres colis, juste il n'y a pas l'anim… | non | oui | T-586 (lien indirect) | — | L-623 |  |

## B. Éteintes en PROD, allumées en DEV, tests reliés tous hors de la liste (passés ou retirés) — 0


## E. Éteintes en PROD, allumées en DEV, aucun test relié automatiquement — 7


### Autres (absentes de la fiche du 27/11)

| Au lancement ? | Fonction | Ce que ça fait | PROD | DEV | Tests ouverts | Hors liste | Lignes L- | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| oui | `ChaseRamp` (+ `ChaseRampDev`) | 01/12 (Cantin et le conseiller : essai DEV en zone 3 ; Chase.V3.Ramp, Guard/ChaseRamp) : sous le panneau, rampe de rapprochement du vigile de magasin … | non | oui | — | — | L-544, L-554 | Clément 07/12 : oui ; à vérifier avec ChaseCloseFactor (oui aussi), les deux rapprochent le vigile sous le panneau |
| oui | `RevealSpotOutside` (+ `RevealSpotOutsideDev`) | Bug de Cantin du 28/11 (server/Services/Reveal/Spot, Config/Unbox.RevealSpot) : l'ouverture d'un colis offert (récompenses, roue) ou de la caisse excl… | non | oui | — | — | — | correctif |
| oui | `BatReachV2` (+ `BatReachV2Dev`) | Cantin (05/12, « la batte rate trop ») : portée du coup + marge = vitesse réelle de la cible × (ping du frappeur + Bat.ReachV2.PadLatency), au plus Ba… | non | oui | — | — | — |  |
| oui | `HudTouchRails` (+ `HudTouchRailsDev`) | Retours des testeurs du 05/12 (Cantin : « corrige tout ce qui est à toi »). PROD éteint (règle C2), DEV allumé. n°16 : sur téléphone, colonnes tactile… | non | oui | — | — | L-614 | retours téléphone (L-614) |
| oui | `EventBannerResync` (+ `EventBannerResyncDev`) | n°3 : la bannière d'événement rallumée par HudMask à la fin d'une poursuite sans rien à montrer se recoupe (EventBannerController).  | non | oui | — | — | — | correctif |
| oui | `TreadmillSignShown` (+ `TreadmillSignShownDev`) | n°15 : le panneau d'amélioration du tapis donne le gain par seconde dans l'unité du HUD et des bulles (× trail, × boost d'entraînement) au lieu du gai… | non | oui | — | — | — |  |
| oui | `HeldItemLevel` (+ `HeldItemLevelDev`) | a531 (L-500, Cantin 28/11) : objet de l'inventaire tenu en main redressé (Config/HeldItem.Pitch et Roll : il tourne sur lui-même, à la même place deva… | non | oui | — | — | L-500 |  |

## D. Éteintes partout (DEV compris) — 8

Éteintes même en DEV : à allumer seulement sur décision (certaines sont retirées de la V1, voir leurs lignes L-).

| Au lancement ? | Fonction | Ce que ça fait | PROD | DEV | Tests ouverts | Hors liste | Lignes L- | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| oui | `RobuxShop` | Boutique Robux ouverte (gamepasses, produits, leurs effets) | non | non | T-214, T-319, T-325, T-348, T-360, T-407 (lien indirect) | — | L-015, L-050, L-066, L-067, L-071, L-165, L-305, L-369, L-383, L-399, L-467, L-554 | Clément 07/12 : oui ; Cantin crée lui-même les produits et les gamepasses (29/11) |
| non | `PlayerCollision` | `true` = les joueurs se bousculent comme avant ; `false` = ils se traversent (contre le « fling ») | non | non | T-273 (lien indirect) | — | — | les joueurs se traversent, contre le « fling » |
| non | `ArmoredVanBanner` (+ `ArmoredVanBannerDev`) | L-598 (Clément, 02/12) : le fourgon dans la bannière d'événement UI_EventBanner (« HEIST OF THE CENTURY », Soon et Road, EventBannerController). Étein… | non | non | T-558 | — | L-598 | ta demande : plus de fourgon dans la bannière (L-598) |
| non | `NightRefillSpread` (+ `NightRefillSpreadDev`) | tombée de la nuit : rayons remplis sur 0,75 s au lieu d'un magasin par image (StoreHeistService) 02/12 : coupé au DEV aussi ; avec lui, l'annonce de l… | non | non | — | — | — | coupé même en DEV |
| non | `Bodyguards` (+ `BodyguardsDev`) | Agent de sécurité qui poursuit le voleur | non | non | T-059, T-247, T-356, T-358, T-444 | T-026, T-028, T-285 | L-137, L-163, L-373 | Clément 07/12 : défense plus tard |
| non | `DoorGuard` (+ `DoorGuardDev`) | Garde à la porte qui repousse le voleur | non | non | T-059, T-356, T-358, T-444 | T-026, T-028, T-285 | L-137, L-163, L-366, L-373 | retiré (L-488) |
| non | `UnboxSilhouettesPrevZone` (+ `UnboxSilhouettesPrevZoneDev`) | L-600 (Clément 02/12, décisions de Cantin du 05/12) : à l'ouverture d'un colis en zone N ≥ 2, les silhouettes noires sont tous les objets de la zone N… | non | non | — | — | L-600 | remplacé par UnboxItemRoll |
| non | `StoreReqSigns` (+ `StoreReqSignsDev`) | Cantin (05/12) : « enlever les écrans devant les magasins pour les prérequis de force et speed ». Panneaux plantés StoreReqSign de L-108 point 5 (Stor… | non | non | T-587 (lien indirect) | — | L-108, L-623 | Cantin : enlever ces panneaux (05/12) |

# Partie 2 — Pour information


## A. Déjà allumées en PROD — 30

Rien à décider sauf si tu veux en éteindre une.

| Au lancement ? | Fonction | Ce que ça fait | PROD | DEV | Tests ouverts | Hors liste | Lignes L- | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
|  | `RobuxShopPreview` | Bouton Shop et boutique en vitrine, sans achat, tant que la boutique est éteinte | oui | oui | — | — | L-071 |  |
|  | `Index` | Index des objets | oui | oui | — | — | L-071 |  |
| oui | `Rebirth` | Renaissance (voir le piège plus bas : coupée sur DEV et TEST par la nouvelle économie) | oui | oui | T-189, T-190, T-195, T-212, T-213, T-271, T-605 | T-097 | L-168, L-173, L-187, L-216, L-229, L-231, L-554 | Cantin 29/11 : la renaissance se décide dans ce tableau (L-545 mis de côté) — proposition : la garder, avec RebirthBT |
|  | `NightCycle` | Cycle jour / nuit (mur du couloir, vigiles de nuit, ciel) | oui | oui | T-390 (lien indirect) | — | L-450 |  |
|  | `AntiCheat` | Contrôle des déplacements (anti-triche) | oui | oui | — | — | — |  |
|  | `TruckEvent` | Événement du camion | oui | oui | — | — | L-049 |  |
|  | `Settings` | Bouton et écran des réglages | oui | oui | — | — | L-095, L-159 |  |
|  | `FortuneTower` | Événement de la Fortune Tower (il faut le modèle dans la map) | oui | oui | T-058 | — | L-108, L-145 |  |
|  | `WeeklyChest` | Coffre hebdomadaire | oui | oui | T-246, T-247, T-248, T-439, T-466 (lien indirect) | — | L-169, L-268, L-342, L-490 |  |
|  | `WitnessCrowd` | Foule de PNJ qui filme le voleur à la sortie d'un magasin | oui | oui | T-087, T-178, T-540 (lien indirect) | — | L-210, L-219 |  |
|  | `Quests` | Quêtes quotidiennes | oui | oui | T-249 (lien indirect) | — | — |  |
|  | `Wheel` | Roue de la fortune du hub, un tour gratuit par jour | oui | oui | T-076, T-249, T-443 (lien indirect) | — | L-165, L-350, L-481 |  |
|  | `HeistPartnerBonus` | Prime au complice d'un braquage à deux | oui | oui | T-195 | T-203, T-216 | L-216, L-235 |  |
|  | `UiAttrFx` | Effets d'UI posés par Clément (reflets, survol, balancement) | oui | oui | T-254, T-301 (lien indirect) | — | L-337 |  |
|  | `FramewispFx` | Effets des boutons faits avec Framewisp ; demande `UiAttrFx` allumé | oui | oui | T-257, T-368, T-417, T-423, T-449 (lien indirect) | — | L-283, L-405, L-477 |  |
|  | `ShopSpy` | Étiquettes des objets d'un autre joueur visibles à travers sa façade | oui | oui | T-259 (lien indirect) | — | L-287 |  |
|  | `Badges` | Badges du jeu (sur TEST, aucun badge n'est donné de toute façon) | oui | oui | — | — | — |  |
|  | `ExperienceNotifications` | Notifications Roblox hors du jeu (demande d'accord, envois) | oui | oui | T-279, T-280 (lien indirect) | — | — |  |
|  | `IndexMutations` | Mutations déjà obtenues visibles dans l'index | oui | oui | T-279, T-280, T-298 (lien indirect) | — | L-333 |  |
|  | `ShopFloor2` | 2e étage de la boutique (il faut le modèle `Floor_2`) | oui | oui | T-111, T-190, T-282 | — | L-217, L-231, L-277, L-294, L-402 |  |
|  | `ArmoredVan` | Fourgon blindé toutes les 30 min dans le couloir | oui | oui | T-284, T-397, T-445, T-465, T-558 (lien indirect) | T-316 | L-318, L-457, L-489, L-598 |  |
|  | `WeeklyLeaderboards` | Classements de la semaine ($/s et vols) | oui | oui | T-284 (lien indirect) | — | — |  |
|  | `Analytics` | Mesures envoyées au tableau de bord Roblox | oui | oui | T-293 (lien indirect) | — | — |  |
|  | `FittingRoom` | Cabine d'essayage : déguisement, dénonciation | oui | oui | T-287, T-297, T-425, T-540 | — | L-113, L-312, L-326 |  |
|  | `FittingRoomOffInTest` | Cantin (05/12) : « enlever le disguise dans la version test, en physique et dans l'arbre de compétences » : dans le jeu TEST seulement (GameEnv.TestGa… | oui | oui | — | — | — |  |
|  | `Gamepad` | Jeu à la manette (menus, boutons B, L1 / R1) | oui | oui | T-292 (lien indirect) | — | — |  |
|  | `SafeZoneSpeed` | Même vitesse pour tous en zone safe, léger ralenti si l'on porte un objet volé | oui | oui | T-317 | — | L-319 |  |
|  | `DenounceRecover` | Le voleur attrapé après une dénonciation donne son objet au dénonciateur | oui | oui | T-320 | — | L-328 |  |
|  | `LeaderboardHideDevs` | Cantin (05/12) : les deux développeurs (Config/Leaderboard.HiddenUserIds) n'apparaissent dans aucun classement, dans tous les jeux : allumé en PROD au… | oui | oui | — | — | — |  |
|  | `TutorialSkipInStudio` | Cantin (06/12 : « enlève le fait que lorsque l'on lance Studio Play on a le tuto ») : dans Studio seulement (RunService:IsStudio()), un joueur au prof… | oui | oui | T-596 (lien indirect) | — | — |  |
