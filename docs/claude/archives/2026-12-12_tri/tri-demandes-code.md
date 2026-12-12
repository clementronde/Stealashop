# Tri des demandes de code de la liaison (29/11)

Sur `main` (7be1c70d), 87 lignes de la liaison pour Ironix (`Pour` = Ironix) sont « À faire », « À brancher » ou « Question ». Tri fait sans Studio, sans Play, sans bancs : par `git log`, par `grep` dans `src/` et par la lecture des lignes. « Codé » veut dire « à vérifier en jeu », jamais « fait » : aucune ligne n'est fermée ici.

Limites : les commits de code citent rarement un `L-` (ils citent `aNNN`), donc la preuve est surtout dans les commentaires du code. Sans trace trouvée, c'est « Pas fait (aucune trace) ». Les interrupteurs sont lus dans `src/shared/Config/Features.luau` ; « PROD non / DEV oui » vient de la valeur du fichier.

Remarque : L-519 et L-520 existent deux fois dans la liaison (une ligne pour Clément, une pour Ironix : ContractChecker `Template`, question `CAM_Reveal`). Deux numéros en double à corriger.

## 1. Tableau

Abréviations : **C** Codé · **P** En partie · **N** Pas fait · **K** Attend Clément · **D** Attend une décision · **S** Sans objet ou remplacée.

| L- | Titre court | Cat. | Preuve | Ce qui manque |
| --- | --- | --- | --- | --- |
| L-306 | Socle du plus rare, `BB_Item/Weight` | C | b0cd218d ; `ItemIdleController.luau:85-121` ; `RarestFloat` PROD non, DEV oui | Rien côté code ; à voir en jeu (T-314, T-363) |
| L-320 | Display, Index, arbre à la taille Figma | S | Studio fait, « rien à coder » | Vérifier en Play (T-294) que l'arbre cache bien tout le HUD |
| L-322 | Hub en jardin | P | 4bc960f5 (`WindSway` au contrat, `Tags.luau:74-77`) | Balancement au vent « pas encore lu par le code » ; `ReturnTimeout` du bot non revu |
| L-323 | Hub en demi-octogone | S | c0848c44 (Studio) | Rien à coder ; revoir `ReturnTimeout`/tuto/flèches à la vérif (T-296) |
| L-329 | Hub : jardin recalé | S | Studio seul (« rien de nouveau à brancher ») | Réponse sur le coût de 19 805 pièces (téléphone) |
| L-333 | Index : onglets de mutations | C | `IndexController.luau:83-90, 592, 1127` ; `IndexMutations` allumé partout | Test T-298 |
| L-336 | Caisse exclusive : bulle au survol | N | aucun `Tooltip` dans `src/` | Tout le code (`MouseEnter`, `ItemName`, `Income`) |
| L-337 | Rayon sans saut, titres qui brillent | P | rayons de `RobuxShopController.luau:1289` (a253) | Le `t % RaysPeriod` fait toujours le saut ; reflet `GleamFx` sur les `ItemName` absent |
| L-338 | Billets qui jaillissent à l'achat | N | aucun `SpendBit` | Tout le code (gabarits `CashFly` de Clément) |
| L-350 | Roue en 8 parts, EPIC BOX 2 % | P | 114f78ad (UI) | `Config/Wheel.luau:57` garde STRENGTH POTION, pas d'EPIC BOX ; textes sur 2 lignes, halo |
| L-355 | 5 trails validés | C | `CosmeticController.luau:365,440` (`isMoving`, arrêt des particules) | À voir en jeu |
| L-362 | `UI_Rewards` : temps de jeu en 7 cases | P | aa97b18e (UI) | `Config/Rewards.luau:85-90` : 4 paliers au lieu de 7, placement par case |
| L-381 | Reflets de la vitre cassable | S | Studio fait | Rien |
| L-383 | Boutique Robux allumée au lancement | P | `UserOwnsGamePassAsync` : `MonetizationService.luau:447` (a274) | `Features.RobuxShop = false` même en DEV (seul `RobuxShopPreview` est vrai) ; Ids Creator Hub, prix de L-351 |
| L-384 | Son `Shop_BuildClick` en mode Lego | N | aucune trace | Jouer le son à chaque pièce posée |
| L-391 | `CameraRadar_Beep` | C | `ShopDefense.luau:63`, `CameraAlertController.luau:15-17` ; `CameraRadar` PROD non, DEV oui | Rien |
| L-393 | Panneau admin d'après les références | P | `AdminController.luau:390` (liste `PlayerList`) | Onglets `Body.<Page>`, carte touchée = cible : pas de trace |
| L-394 | Nom et titre au-dessus de la tête | N | seul le modèle existe (636c7e6f) ; aucun `PlayerTag` en code | Brancher `BB_PlayerTag`, attribuer OG, Testeur, Owner |
| L-395 | Discord : rôle Owner en `#FFC52E` | S | hors code, rôle au-dessus de Clément | Cantin le change |
| L-397 | Display à 3 lignes, DISPLAY BEST vert | S | Studio seul | Rien |
| L-399 | Offre Robux `FeaturedOffer` | N | aucune trace | Tout le code |
| L-404 | Cacher la barre du bas sur téléphone | N | `UiMotion.luau:752` : `UI_Displayed` garde `UI_Hotbar` | Tout |
| L-406 | Offre « Garder l'objet » | N | aucune trace | Tout (écran, prix 19/49 R$, duplication pour la victime) |
| L-408 | Roue : points d'EPIC BOX vers 5 MIN CASH | N | dépend de L-350 | Ajouter l'EPIC BOX puis reporter sa différence |
| L-409 | Zoom de survol qui reste | N | aucune trace | Corriger `UiMotion` Hover |
| L-411 | Panneau d'amélioration qui suit l'endroit | N | `UpgradeController.luau:23, 119-121` : `StageUpgradePoint_n` d'abord | Prendre `DisplayUpgradePoint` en premier |
| L-412 | Arbre : gain en vert sous la tuile | N | relancée par L-531 | Voir L-531 |
| L-425 | Effets d'UI FrameWisp, `UiFxV2` | P | `FramewispFx.luau`, `UiAttrFx` (allumés partout), `UiMotion.luau:756-772` | Pas d'interrupteur `UiFxV2` ; la liste de priorités du catalogue n'est pas faite |
| L-427 | Auras : flammes qui changent de forme | N | aucune trace | Tout |
| L-428 | Cadeau gratuit : groupe, notifications | N | aucun `PromptJoinAsync` | Tout |
| L-431 | Vidéos : tout le jeu DEV | D | question du chef vidéo | La liste V1 de `liste-lancement.md` est la réponse ; Cantin choisit |
| L-432 | Réglages complets | P | `Config/Settings.luau` : Music, Sfx, Vfx, Click | Les 6 options de confort/performance, son qui suit le curseur |
| L-439 | Joueur AFK qui dort | N | aucune trace de `Sleep` ni d'état AFK | Détecter l'AFK 2 min, jouer `Sleep`, ZZZ |
| L-440 | Robux sur arme, aura, trail | N | aucun `RobuxBuyButton` | Tout (produits Robux à créer) |
| L-443 | Contours noirs seulement quand ça sert | N | `OutlineController.luau:50-54` contourne au contraire sa boutique | Retirer les contours sur sa vitre et dans sa boutique |
| L-445 | Retours du 27/11 : titres, admin, Diamond | P | a542 `MutationTextureTint` (`Features.luau:126-128`, PROD non, DEV oui) | Titres (L-394) et admin (L-393) |
| L-446 | Paliers intermédiaires, braquage à plusieurs | P | `HeistPartnerBonus` allumé (a286) | `Config/Tools.luau` : 7 armes en face à face avec les zones ; pas de paliers d'armes, d'auras ni de trails |
| L-449 | Plus de colis dans les magasins PNJ | D | « dis combien tu en veux » | Cantin : combien de `ShelfSlot` |
| L-450 | Allumer la nuit en DEV | C | `Features.luau:29` : `NightCycle = true` partout (liste de lancement, ligne 176) | Rien (la ligne est périmée) ; T-390 |
| L-451 | Repères `NightPatrol` invisibles | D | `GuardService.luau:170-172` lit le tag, pas la couleur | Écrire la réponse (« le code ne lit que le tag ») |
| L-452 | Magasins PNJ : mesure téléphone | K | mesure du chef Map | Mesure sur un vrai téléphone |
| L-453 | Plus de flèche au sol après le tuto | C | 751da433, d2f89f22 ; `TutorialService.luau:840` | À voir en jeu |
| L-454 | Tuto : cible entourée de jaune | N | aucun `Highlight` dans le tuto ; `Tutorial.luau:277` garde `ArrowAsset` | Tout |
| L-456 | Bulles ×N : une seule à la fois | P | `BubbleController.luau:11`, `Bubbles.luau:48` (lit `BB_TrainBubble`) | `Config/Bubbles.luau:35` : `MaxAtOnce = 2` (doit être 1) ; taille téléphone |
| L-460 | 25 tapis : attributs génériques | N | `TreadmillFxController` reste une fonction par thème | Tout |
| L-463 | Ouverture : rareté et revenu sous les silhouettes | N | `Reveal/Unbox.luau` sans cela | Tout |
| L-464 | Sons : coup à « RUN! », tics de la cote | P | `OddsTick` : `Unbox.luau:2394` (a462) | Calage de `Heist_Grab` avec `RunBanner`, grands moments plus forts |
| L-467 | Robux au bon moment | P | `OpenNowOnLocked` (`Features.luau:634-636`, PROD non, DEV oui) | Prix sur le panneau du tapis (`UpgradeController.luau:31`), +1 présentoir, offre de vitesse, objet exclusif géant, Starter Pack à 3 min |
| L-468 | Offre d'entrée presque gratuite | N | aucune trace | Tout |
| L-469 | Tuto : barre de progression, cadeau de fin | N | aucun `ProgressBar` | Tout |
| L-470 | Objet trop gros : magasin PNJ cassé | N | aucune trace | Tout |
| L-471 | Chantier : ouvriers | N | aucune trace (`TOOL_Worker_`, `Animations.Worker` absents du contrat) | Contrat à élargir, code des ouvriers |
| L-472 | Boutique Robux v3 : reste au code | P | `RobuxShopController.luau` existe | Détail de la ligne non recoupé (boutique éteinte : `RobuxShop` false) |
| L-473 | Index : récompense, CLAIM, détail | P | `IndexController.luau:55-77` (silhouettes, `ClaimAllButton`) | Détail au clic, positions téléphone : non recoupés |
| L-477 | Gerbes au clic | C | `FramewispFx.luau:13-14, 457` (`FigmaBurst`, `FigmaBurstImg`) ; `FramewispFx` allumé | À voir en jeu |
| L-478 | `Boucle` des objets exposés | P | `ItemLoopController.luau` joue la `Boucle` | Départ décalé des copies : pas de trace |
| L-479 | Questions animation/3D : Grip, camion, colis | D | questions | Réponses à écrire |
| L-480 | Lancement : audience, page, heure du samedi | D | décisions de lancement | Cantin |
| L-483 | ContractChecker : `Template` dans `Template` | N | `ContractChecker.luau:1269-1271` | Ignorer un `Template` qui a un ancêtre `Template` |
| L-484 | Tuto : consigne en haut | N | aucun `TopBanner` | Tout |
| L-491 | Mutations : ce qu'il faut livrer | S | réponse des chefs : « tout est là » | Fermer |
| L-499 | Pied-de-biche et objets penchés | S | remplacée par L-510 | Fermer |
| L-510 | `ToolIdle` hors coups | P | 75602d79 : `HeldItem.Pitch = 0` | Jouer `ToolIdle_*` : aucune trace |
| L-513 | Tapis : couper le pas, `Train_Tick` | N | aucun `Train_Tick` ; `FootstepController` existe | Tout |
| L-514 | Ambiance par zone `ZoneLooks` | N | aucun `ZoneLooks` | Tout |
| L-515 | Stand « SELL » | N | `Hub.luau:69` : `PawnShop = "PAWN SHOP"` | Une ligne : passer à `"SELL"` |
| L-519 | ContractChecker (doublon de L-483) | N | idem L-483 | idem |
| L-520 | `CAM_Reveal` : se joue-t-elle encore ? | D | `RevealController.luau:12`, `Reveal.luau:15` (repli codé) | Réponse de Cantin ; l'ouverture est sur place (`Unbox`) |
| L-521 | Ambiance de Londres V1.1 | N | idem L-514 | idem |
| L-522 | New York : `FX_Z6_PoudrePas` | N | aucune trace | Tout |
| L-523 | Index : récompense par objet | N | `Config/Index.luau` ne donne qu'un objet par zone | Argent + vitesse par objet, tri par rareté, nom de zone |
| L-524 | LAB | S | effa676b, ef7b24f5 (`GameEnv.luau:29,47`), db441723 | Fermer (LAB prêt) |
| L-525 | Cacher colonne et argent en portant | N | aucune trace | Interrupteur DEV à créer |
| L-526 | `Sleep`, `Collect`, `Alert` | N | absents de `Contract/Animations.luau` | Contrat et jeu des animations |
| L-530 | Récompenses du jour : vrai gain | N | `RewardsController.luau:19-21` ne touche pas `DayLabel`/`RewardName` | Tout |
| L-531 | Arbre : `Info.Gain` | N | aucun `Gain` dans `SkillTreeController` | Écrire le gain (réponse de Cantin : `SkillTreePhoneZoom` allumé en PROD après T-489) |
| L-532 | Boutique Robux : réussite à la fin de l'achat | N | `UiMotion.luau:201` : `SkipScreens` inchangé | Ajouter la boutique Robux / décaler la réussite |
| L-533 | Inventaire : compteur, liseré | P | a534 `InventoryState.Stored` (`InventoryController.luau:1486`) | Liseré de rareté sur `RarityFrame` : pas de trace |
| L-535 | HUD : « + » de l'argent, notifications | N | aucun `PlusBadge` | Tout |
| L-545 | Rebirth : seul l'argent part | N | `RebirthService.luau:366-375` remet encore Strength, outils, auras à zéro | Réécrire la remise à zéro |
| L-546 | Antivol : badge à la place des chaînes | N | `Unbox/AntiTheftChains.luau` toujours là | Tout |
| L-547 | Entraînement en paliers ×2 à ×64 | N | aucune trace (`TrainingX4` existe) | Tout |
| L-548 | Caisse exclusive du hub | N | aucune trace | Billboard d'achat du lot de 3 |
| L-549 | Récompenses du jour refaites | N | idem L-530 | « Day 7 in N days! », vrai gain |
| L-550 | Panneaux d'amélioration : seulement les siens | N | `UpgradeController.luau:419, 785` : `showSign` pour tous | Ne poser que les siens |
| L-551 | Auras, armes, zones | D | question de Cantin, 29/11 | Réponse sur l'équilibre ; effets qui cachent l'objet |
| L-553 | Ouverture en 3 temps | N | aucune trace de `BoxFractured` ni des 3 temps | Tout |

## 2. Comptes

| Catégorie | Nombre | Lignes |
| --- | --- | --- |
| Codé (à vérifier en jeu) | 7 | 306, 333, 355, 391, 450, 453, 477 |
| En partie | 18 | 322, 337, 350, 362, 383, 393, 425, 432, 445, 446, 456, 464, 467, 472, 473, 478, 510, 533 |
| Pas fait | 45 | 336, 338, 384, 394, 399, 404, 406, 408, 409, 411, 412, 427, 428, 439, 440, 443, 454, 460, 463, 468, 469, 470, 471, 483, 484, 513, 514, 515, 519, 521, 522, 523, 525, 526, 530, 531, 532, 535, 545, 546, 547, 548, 549, 550, 553 |
| Attend Clément | 1 | 452 |
| Attend une décision | 7 | 431, 449, 451, 479, 480, 520, 551 |
| Sans objet ou remplacée | 9 | 320, 323, 329, 381, 395, 397, 491, 499, 524 |
| **Total** | **87** | |

Constat : les lignes de Clément posées en Studio (L-320 à L-397) ont gardé « À faire » alors que leur partie code est vide ou faite ; L-450 est périmée (`NightCycle` allumé partout) ; L-453 est la seule à avoir son commit cité. Aucune des « Codé » n'est une preuve de réussite en jeu.

## 3. Les lignes « Pas fait » et « En partie », par fonction

Interrupteur = ligne de `docs/claude/liste-lancement.md`. « Aucun » : fonction neuve, sans entrée dans `Config/Features` (à créer, règle C2).

| Groupe | Lignes (P = en partie) | Interrupteur de la liste |
| --- | --- | --- |
| A. Boutique Robux et achats (12) | 337 P, 383 P, 467 P, 472 P, 336, 399, 406, 440, 468, 532, 547, 548 | `RobuxShop` (ligne 158, PROD et DEV non, « ? »), `RobuxCrate`, `ServerLuck`, `TrainingX4`, `ExtraStandsGate` (section Boutique Robux, lignes 28-31), `OpenNowOnLocked` (ligne 126). Offres 399, 406, 440, 468 : aucun |
| B. Récompenses, roue, Index, arbre (10) | 350 P, 362 P, 473 P, 408, 412, 428, 523, 530, 531, 549 | `Wheel`, `Index`, `Quests` (lignes 174, 183, 184, allumés), `SkillTreePhoneZoom` (ligne 119) pour 531, `RewardsClaimedGrey` ; le reste : aucun |
| C. Interface, HUD, réglages, admin (12) | 393 P, 425 P, 432 P, 445 P, 533 P, 338, 394, 404, 409, 443, 525, 535 | `Settings` (ligne 179, allumé) pour 432 ; `UiAttrFx`, `FramewispFx` (lignes 186-187, allumés) pour 425 ; `BdOutlines`, `BdOutlinesHub` (lignes 76-77) pour 443 ; `PanelFocus` (ligne 81) pour 404 ; `MutationTextureTint` pour 445 ; le reste : aucun (525 : interrupteur DEV demandé) |
| D. Tuto (3) | 454, 469, 484 | Aucun (le tuto n'a pas de ligne dans la liste) |
| E. Ouverture de colis, sons (3) | 464 P, 463, 553 | `UnboxBoxClimb`, `UnboxLuckClimb`, `UnboxHitLuck`, `LuckTiers`, `UnboxSpacingV2` (lignes 60-61, 109-110, 115) ; 553 : aucun |
| F. Tapis et entraînement (4) | 456 P, 460, 513, 522 | `TreadmillGainPops` (ligne 78) pour la zone ; 456, 460, 513, 522 : aucun |
| G. Braquage, magasins PNJ, armes (3) | 446 P, 470, 471 | `HeistPartnerBonus` (allumé) pour 446 ; 470 et 471 : aucun |
| H. Joueur : objet en main, animations (4) | 510 P, 478 P, 439, 526 | `HeldItemHandGrip` (ligne 131) pour 510 ; `Sleep`, `Collect`, `Alert` et la boucle : aucun |
| I. Boutique du joueur (4) | 411, 546, 550, 384 | `ShopFloor2` (ligne 192) pour la zone ; `Traps`, `Cameras` (lignes 37, 40) voisins ; les 4 : aucun |
| J. Hub et ambiance de zone (4) | 322 P, 514, 515, 521 | 322 : tag `WindSway` ; 514 et 521 : aucun (`NightCycle`, ligne 176, concerne la nuit, pas `ZoneLooks`) ; 515 : une valeur de `Config/Hub` |
| K. Renaissance (1) | 545 | `Rebirth` (ligne 175, oui/oui, « ? ») et `RebirthBT` (ligne 162) |
| L. Outillage et VFX (3) | 483, 519, 427 | Aucun (483 et 519 : même demande, deux lignes) |

Groupes par taille : A (12), C (12), B (10), puis F, H, I, J (4 chacun), puis D, E, G, L (3 chacun), puis K (1).

À noter pour la V1 : les groupes dont l'interrupteur est déjà dans la liste (A, B, C en partie) se rangent selon la décision « Au lancement ? » de Cantin ; les groupes « aucun » (D, F, G, H, L et une bonne part de A et I) doivent d'abord recevoir leur interrupteur de `Config/Features` pour pouvoir rester éteints en PROD.
