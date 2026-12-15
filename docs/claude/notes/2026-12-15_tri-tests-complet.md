# Tri complet de la liste « Tests à faire » (15/12 au soir, 521 tests, lecture seule)

Six agents en lecture seule, un paquet chacun ; chaque classement a sa preuve (fichier:ligne, commit, interrupteur, ligne de la liaison). Rien n'est encore retiré de la liaison : décisions de Cantin d'abord.

| Paquet | Tests | À retirer | Déjà en PROD (règle des 7 jours) | Vérifiable par le chef | Humain | Questions |
|---|---|---|---|---|---|---|
| 00 (T-023 … T-657) | 72 | 11 | (38 humains déjà allumés en PROD) | 1 | 59 | 1 |
| 01 (T-673 … T-015) | 96 | 17 | 55 (48 le 18/12, 7 le 20/12) | 4 | 16 | 4 |
| 02 (T-038 … T-457) | 100 | 33 | (21 humains déjà allumés en PROD) | 2 | 59 | 6 |
| 03 (T-481 … T-714) | 85 | 38 | 10 (le 18/12) | 4 | 33 | 5 |
| 04 (T-717 … T-813) | 83 | 18 | 27 (le 20/12) | 10 | 27 | 1 |
| 05 (T-814 … T-747) | 85 | 10 | (quelques-uns le 18 et le 20/12) | 4 | 69 | 2 |
| **Total** | **521** | **127** | **92 classés, plus environ 60 humains déjà allumés** | **25** | **263** | **19** |

Aucun test n'a de preuve d'un passage humain (pas de commit « passé », rien dans la séance du 14/12 pour ces numéros) : la liste n'est pas « pleine de choses faites mais non cochées », elle est pleine de choses obsolètes, et de fonctions en PROD que la règle des 7 jours peut retirer.

Rapports détaillés par paquet ci-dessous.


---

## Paquet 00

### Tri paquet 00 (72 tests) - lecture seule, main 304c0c68

Légende : **HUMAIN\*** = demande un humain, MAIS la fonction est allumée en PROD (`X = true` dans `Features.luau`, et à `9c40e2d2`, la source publiée le 13/12 22 h) : la règle « 7 jours en PROD sans bug = test passé » (CLAUDE.md:43, Cantin 15/12) la fait passer le **18/12** (allumée par la V1 du 11/12) ou au plus tard le **20/12** (publication du 13/12, `docs/claude/publications.md`). Aucun test du paquet n'a de commit « passé » ni de trace dans `seance-1412-resultats.md` (T-768 y est seulement « vu en Play par Claude », pas passé humain). Le tri de ce matin (`agents/fix-1512/tri-tests.md`) disait GARDER pour tous sauf les cas notés ; je reprends, et ajoute 11 retraits trouvés par recoupement.

| T- | catégorie | qui / quoi | preuve |
|---|---|---|---|
| T-023 | HUMAIN | Cantin 2 min : vitesse du porteur (valeur = 16 x échelle du couloir, plus « 16 ») | Balance.luau:305 `StolenItemWalkSpeed = 16 * CORRIDOR_REAL_SPEED_SCALE` ; ligne à reformuler |
| T-051 | HUMAIN | Cantin 1 min, à coupler à T-272 : 5 coups/s | Balance.luau:154 `MaxHitsPerSecond = 5` ; plafond vu aux bancs |
| T-060 | HUMAIN | Cantin 3 min : sauts contre rayons ; reformuler « MagasinDeJouets » (n'existe plus : Supérette/Kiosque) | Zones.luau:176 (`StoreIds`), 0 occurrence de MagasinDeJouets |
| T-074 | HUMAIN | Cantin 2 min : safe, chrono POLICE ; retirer « ou HEIST » | `HeistNoTimer = true` (Features) |
| T-078 | HUMAIN | Cantin 2 min : rendu POLICE IN 8s et zooms ; retirer la partie HEIST | `HeistNoTimer = true` ; tri-tests.md |
| T-103 | HUMAIN | Cantin 3 min : capture de jour (tampon, musique, souris) ; retirer « de nuit » | `NightGuards = false` (Features.luau:2197, Réserve) |
| T-104 | HUMAIN | Cantin 3 min PC + 2 min téléphone : RUN!, bords rouges, vigile rouge | liaison T-104 (reste déjà listé) |
| T-116 | QUESTION | voir Q1 | Chase.luau:154 `LagPingFactor = 2` (V0) ; poursuite validée T-619 le 08/12 |
| T-272 | HUMAIN | Cantin ou Clément 1 min (barre PV par paliers), avec T-051/T-655 | pas d'interrupteur ; déjà vérifié Play |
| T-500 | HUMAIN\* | Cantin 3 min : capture au contact seulement | `ChaseContactReach = true`, allumé 11/12 ; banc a443 |
| T-522 | HUMAIN\* | Cantin 3 min : prise refusée, coups sans dégâts après capture (retirer « de nuit ») | `GrabRefusedStop`, `NoHitWhenCaught` = true ; reçu 2026-12-01 pour le serveur |
| T-550 | HUMAIN\* | Cantin 5 min (points 1 et 3 ; le point 2 « deux voleurs » est caduc : L-615 répondu, T-607 `StoreNoLateEntry`) | `GuardThroughShutter`, `SingleChaser`, `PvPChaseFeel` = true ; banc a599 |
| T-552 | HUMAIN\* | Cantin 3 min : poursuite plus serrée sous le panneau (zone 6) | `ChaseCloseFactor = true` ; bancs a443/a599/a595 |
| T-554 | CLAUDE_PEUT | Claude : lire `AdvicePanel.strengthText(Zones[6])` (Luau hors Play / banc) = « Strength 4M » sans « x2 players » ; 1 min de coup d'oeil de Cantin ensuite, avec T-679 | AdvicePanel.luau:94-100 (03/12), pas d'interrupteur |
| T-568 | A_RETIRER | doublon : lampe et portée = T-590 + T-584 ; signes = T-630 ; la « discrétion » est annulée par `ChaseOnTake` (T-598) puis `ChaseOnStoreExit` (T-691) | la ligne dit elle-même « (a) annulée, (b) se joue dans T-630 » |
| T-580 | HUMAIN\* | Cantin + 2e joueur, 15 min. Points 5 (grâce 1,5 s) et 7 (B entre) déjà dits caducs dans la ligne ; point 5 aussi remplacé par T-691 | `StoreStealth`, `GuardAlert`, `StoreNoLateEntry` = true ; banc l616 143 |
| T-582 | HUMAIN\* | Cantin 3 min : musique de vol sans chrono | `HeistNoTimer = true` ; banc heistnotimer |
| T-583 | HUMAIN\* | Cantin 3 min : pas de colis à travers un rayon (l'invite cachée n'a pas de banc) | `ShelfSight = true` |
| T-584 | HUMAIN\* | Cantin 2 min, dans le même Play que T-590 ; retirer la phrase vigiles de nuit | `GuardFlashlight = true` ; `NightGuards = false` |
| T-590 | HUMAIN\* | Cantin 5 min PC + téléphone : cône de lumière | `GuardLightCone`, `GuardStateReadable` = true ; banc cône 92 |
| T-593 | HUMAIN\* | Cantin 2 min : ronde fluide (le point « retour » est repris par T-630 (5)) | `GuardPatrolSmooth`, `GuardReturnSmooth` = true |
| T-595 | HUMAIN\* | Cantin 3 min : ragdoll de capture 2 fois moins fort | `CatchThrowV2 = true` ; banc a600 |
| T-597 | HUMAIN\* | Cantin 15 min Studio (parcours Supérette). Proposition : ne jouer que « on » (`/feature ... off` inutile maintenant que c'est allumé partout) | `GuardNavV2 = true` ; banc nav 152 |
| T-598 | A_RETIRER | remplacé par T-691 (Cantin 10/12 soir : le vigile ne part qu'à la SORTIE du magasin, `ChaseOnStoreExit`) : l'attendu « part tout de suite, vu ou caché » est faux | Features.luau:1756-1764 |
| T-600 | HUMAIN\* | Cantin 2 min : image claire une fois l'objet pris | `StealthLightOnCarry = true` |
| T-603 | HUMAIN\* | Cantin 3 min : une vitrine à la fois | `OneWindowAtATime = true` ; banc unevitrine 114 |
| T-608 | HUMAIN\* | Cantin 5 min Studio + Claude lit les logs au mot « fini » | `GuardConeEdgeFix = true` ; banc trot 451 |
| T-617 | HUMAIN | Cantin 5 min (à faire avec T-630) : chemin du vigile dans la réserve et la Banque ; la largeur 5,05 est mesurée | mesures Edit 06/12, L-630 |
| T-630 | HUMAIN\* | Cantin 10 min Studio : parcours unique du vigile ; couvre aussi T-593 (5) | 8 interrupteurs = true ; banc vigile0812 539 |
| T-645 | HUMAIN | Cantin 10 min Studio : braquage zones 1 à 3, tuto compte neuf jusqu'au bout (compte neuf obligatoire) | ContractChecker 0 rouge vérifié en Edit (liaison L-669) ; carte en PROD depuis 13/12 |
| T-647 | HUMAIN\* | Cantin 10 min Studio : vitesse en magasin (1-2), ronde (3), navires (4), L-671 (5) | `StoreSpeedCap = true` ; banc storespeed |
| T-653 | HUMAIN\* | Cantin 2 min, GARDER (décision du tri du 15/12 : la PROD a encore l'ancienne version) ; le DEV a déjà le rideau remplacé par la vitrine 10 s | `ShutterFallbackLook = true` ; `NpcWindowRegenDev` (c70d061a), `tests-retires.md` l.3 |
| T-655 | HUMAIN\* | Cantin 2 min : barre PV (ne garder que camion et Fortune Tower, selon le tri) | `WindowHPScale = true` ; banc l610 |
| T-656 | HUMAIN\* | Cantin 3 min : ragdoll plafonné à 100 studs | `RagdollCap = true` ; banc ragdollcap |
| T-674 | HUMAIN\* | Cantin 2 min : zone 2 moins sombre | `StealthZoneDim = true` ; réglage `DarknessByZone[2]` |
| T-675 | HUMAIN\* | Cantin 3 min : poursuite jusqu'à la ligne de la safe (x3) | `ChaseToSafeLine = true` ; logs `[SafeLine]` en secours |
| T-677 | HUMAIN\* | Cantin 5 min : 3 mini-vérifs de poursuite (profil Speed zone 2) | `ChaseResumeCalm`, `GuardReturnThroughShutter`, `CatchThrowForward` = true |
| T-679 | HUMAIN | Cantin 5 min Studio (map v2107+) : noms des panneaux et bandeaux zones 4 à 6, à coupler avec T-554 | Zones.luau:214-238, L-722 |
| T-691 | HUMAIN\* | Cantin 3 min : le vigile part à la sortie (c'est le test qui REMPLACE T-598) | `ChaseOnStoreExit = true` ; banc chaseexit 101 |
| T-696 | HUMAIN\* | Cantin 3 min : UI du vol retirée en zone safe | `HeistUiSafeHide = true` ; banc safehide |
| T-721 | HUMAIN\* | Cantin 1 min : décélération à l'entrée du magasin | `StoreSpeedEase = true` |
| T-724 | HUMAIN\* | Cantin 3 min + Claude lit `[VigieTP]` | `ChaseCatchHoldFix = true` |
| T-725 | HUMAIN\* | Cantin 2 min : musique du vol seulement quand repéré | `ChaseMusicOnSpotted = true` |
| T-738 | HUMAIN | Cantin 3 min : coups refusés sans effet (pas d'interrupteur retrouvé : il passe par la règle des 7 jours seulement si coupé/allumé en PROD à vérifier) | ligne seule |
| T-768 | HUMAIN | Cantin 2 min : vigile dans le magasin ne rattrape pas ; DEV seulement (`GuardStoreSpeedMatch` PROD false) ; Claude a vu 36,8 contre 40,0 en Play le 14/12 ; reste « dehors il reprend sa vitesse » | Features (PROD false, Dev true) ; liaison |
| T-087 | HUMAIN | Cantin 5 min PC + Clément 3 min téléphone : flash, course, foule (raté le 15/11, flash et téléphone refaits par Clément 16/11, à revoir) | commit 2a173ef2 ; liaison L-191 ; banc a182/a196 |
| T-178 | A_RETIRER | doublon de T-087 (même scène : témoin qui court, Snapping, flash) ; vérifié aux bancs a221 | texte des deux lignes |
| T-250 | A_RETIRER | obsolète : coordonnées de l'ancienne zone 1/4/6 ; les zones 1 à 3 ont été remplacées (map v1991, 09/12) et 4 à 6 refaites ; la foule se juge dans T-087, T-634, T-645 | commit 3e579a43 ; Zones.luau:176-238 |
| T-276 | HUMAIN | Cantin ou Clément 1 min : foule figée hors écran (déjà vu en Play) | pas d'interrupteur ; `WitnessCrowd = true` |
| T-534 | HUMAIN\* | Cantin 1 min : traverser les témoins | `WitnessGhost = true` |
| T-540 | HUMAIN\* | Cantin 3 min : passants au caddie (+ T-556 fusionné : aucun nom au-dessus de la tête) | `Passersby = true` ; banc a590 231 |
| T-634 | HUMAIN | Cantin 5 min Studio zone 3 : lutins et pingouin (animations déjà vérifiées par Claude en Edit 08/12) | liaison L-656 |
| T-047 | HUMAIN | Cantin ou Clément 2 min : saut de Glitch porté (rendu) ; la mutation existe toujours | Mutations.luau:85 |
| T-082 | HUMAIN | Cantin ou Clément 2 min : BB_Carry Tiny/Big/Rainbow | UI.luau:198 ; Mutations.luau:87 |
| T-132 | A_RETIRER | le poids s'affiche déjà sur étiquette/carte/barre en « K/M/B kg » : couvert par T-610 (1) et T-384 ; l'exemple « 1,250 kg » est de l'ancien format | ligne T-610 ; `Shared/ItemWeight` |
| T-362 | A_RETIRER | cadeaux J2/J7 refaits (T-786 : J2 suit la zone braquée ; T-863 : J7 Dragon Egg, `tests-retires.md` T-699) ; camion = T-586 ; Fortune Tower vue en Play (fusion105) | Features `ZoneBoxEverywhere = true` ; Features.luau:1021 comment obsolète |
| T-373 | A_RETIRER | doublon de T-384 (« $/s identique carte, rayon, main, exposé ») ; ajouter à T-384 « sans décimales » | ligne T-384 ; banc a493 |
| T-377 | A_RETIRER | à fusionner dans T-384/T-449 (carte ITEM SECURED) ; banc a502 couvre le serveur | ligne T-384, `tests-retires.md` T-423 |
| T-384 | HUMAIN | Clément ou Cantin 5 min : poids, mutations, $/s partout (absorbe T-373, T-377) | mesure Edit 27/11 |
| T-442 | A_RETIRER | périmé : « tapis 6 = 150K » faux (`TreadmillCosts[6] = 480_000`), poids V2 remplacé par poids sans plafond (T-610), luck affichée = T-535 | Economy.luau:341 |
| T-451 | HUMAIN | Cantin 5 min : ×N LUCK en M/B/T via panneau admin (déjà vu : K) | `ZoneLuckScale = true` ; liaison T-451 |
| T-493 | A_RETIRER | fusion dans T-610 : Titan/Cosmic, « 10K kg », « 1M kg » et le tirage admin au-delà de 10 000 kg existent (« a528b pas fait » est caduc) | Features.luau:962-970 (`WeightTail`) |
| T-535 | HUMAIN\* | Cantin 3 min : luck affichée avec luck achetée | `ZoneLuckScale = true` ; banc a526 |
| T-542 | HUMAIN\* | Cantin 3 min : carte de révélation v2 (avec T-544, T-629 : même Play d'ouverture) | `RevealCardV2`, `UnboxSmokeClear` = true ; banc a591 |
| T-544 | HUMAIN\* | Cantin 3 min dans le même Play que T-542 : compteur monte en continu, voile de rareté | `RarityVeil`, `UnboxCounterV2` = true |
| T-586 | HUMAIN\* | Cantin 3 min : luck des colis du camion zone 4 | `TruckBoxZoneLuck = true` ; banc luckcamion 5 808 |
| T-594 | A_RETIRER | remplacé par T-657 (défilement plus lent et plus rapide de 20 % le 10/12, chaque objet avec « 1 IN N », feinte) + T-629 (fumée) : les rythmes chiffrés (0,32 s à 0,09 s, 4 objets) sont périmés | ligne T-657 ; `UnboxRollOdds = true` |
| T-606 | HUMAIN\* | Cantin 3 min : poids sur tous les colis (la question « revenu x11,6 voulu ? » est en PROD depuis le 11/12 sans retour) | `WeightAllBoxes = true` ; banc poids 179 |
| T-610 | HUMAIN\* | Cantin 4 min : poids sans plafond, K/M/B, Titan/Cosmic (absorbe T-493) | `WeightTail = true` ; banc poids 254 |
| T-623 | HUMAIN | Cantin 3 min : zone 2 pirate, 74/24,8/1,2, Kraken Rare via admin | Items.luau:575, 846 ; catalogue comparé |
| T-629 | HUMAIN\* | Cantin 5 min (2e joueur pour le point 3) : ouverture lisible | `UnboxHideOthers`, `UnboxSmokeClear` = true ; bancs fumee 48, cacher 31 |
| T-657 | HUMAIN\* | Cantin 4 min PC + téléphone : défilement lent avec « 1 IN N » (absorbe T-594) | `UnboxRollOdds = true` ; banc roll |

## Décompte
- A_RETIRER : 11 (T-132, T-178, T-250, T-362, T-373, T-377, T-442, T-493, T-568, T-594, T-598)
- DEJA_FAIT : 0 (aucune preuve de passage humain ; rien n'est en PROD depuis 7 jours)
- CLAUDE_PEUT : 1 (T-554)
- QUESTION : 1 (T-116)
- HUMAIN : 59, dont **38 HUMAIN\*** retirables d'elles-mêmes le 18/12 (au plus tard le 20/12) par la règle des 7 jours si aucun bug n'est signalé

## QUESTION
1. **Règle des 7 jours : date de départ.** Les 38 HUMAIN\* sont allumées par la source du 11/12 mais `publications.md` ne note que la publication PROD du 13/12 (22 h) : démarre-t-on le compte au 11/12 (retrait le 18/12) ou au 13/12 (retrait le 20/12) ? Reco : 13/12 (la seule publication prouvée), donc retrait le 20/12 ; et noter avant la date de la V1 du 11/12 dans `publications.md`.
2. **T-116** (retard réseau du vigile, `LagPingFactor` 2 en V0) : le retirer et garder 2, puisque la poursuite est validée (T-619, 08/12) ? Reco : oui, retirer ; à rouvrir seulement si un testeur parle de saccades de vigile.
3. **T-597 et T-753-style « off/on »** : accepter de ne jouer que « on » (l'ancien code n'existe plus en pratique, tout est allumé en PROD) pour passer de 15 à 5 min ? Reco : oui.
4. (info) **T-653** : à retirer quand la vitrine refaite en 10 s (`NpcWindowRegen`, PROD false) part en PROD, pas avant (conclusion du tri du 15/12 reprise).

---

## Paquet 01

### Tri du paquet 01 (96 tests), lecture seule, main 304c0c68, 15/12/2026

Lecture : « DEJA_FAIT 18/12 » = interrupteur (ou code sans interrupteur) en PROD depuis la V1 du 11/12 au soir (`77f4c030`, X = true vérifié dans `Features.luau` à cette révision), donc 7 jours sans bug signalé le 18/12 (règle CLAUDE.md du 15/12). « DEJA_FAIT 20/12 » = allumé par la publication PROD du 13/12 à 22 h 13 (`docs/claude/publications.md`, X = true à `9c40e2d2` mais pas au 11/12). Rien n'est retirable AVANT ces dates : à retirer ce jour-là si Cantin, les testeurs et les journaux n'ont signalé aucun bug. Limite : la PROD a moins de 2 000 visiteurs par mois (passation, L-911), « sans bug signalé » pèse donc peu pour ce qui est rare (étage, admin, vigiles).

| T- | catégorie | qui / quoi | preuve |
|---|---|---|---|
| T-673 | DEJA_FAIT 18/12 | rien (objets Noël et Espace) | `ItemsChristmasSpace` X=true depuis 11/12 ; Index refait (T-871) |
| T-676 | DEJA_FAIT 18/12 | rien | `UnboxHideShelves` X=true depuis 11/12 ; `UnboxAisleCamera` éteinte partout |
| T-697 | DEJA_FAIT 18/12 | rien | `ItemsPrehistoGreece` X=true depuis 11/12 ; banc l736 |
| T-720 | DEJA_FAIT 18/12 | rien (sera refait par la cinématique v22b, T-875, quand elle sera allumée) | `UnboxOddsCountUp` X=true depuis 11/12 |
| T-754 | DEJA_FAIT 20/12 | rien (en partie couvert par T-875 : mort ou prise pendant le film) | `UnboxCamera` X=true seulement depuis la publication du 13/12 |
| T-136 | DEJA_FAIT 18/12 | rien (présentoirs/réserve, fonction de base) | code sans interrupteur, vu par Claude le 16/11, exercé par T-476/T-740/T-693 ; téléphone couvert par T-195/T-419 |
| T-243 | A_RETIRER | l'arbre est remplacé par la liste d'améliorations | `UpgradesList` true (L-801, `Features.luau:2644`), T-764 passé le 14/12 (`agents/fix-1412/seance-1412-resultats.md`) ; prix de l'arbre = table 2 de Config |
| T-267 | A_RETIRER | rien | voile et billets vus par Claude ; son = T-331 (Cash_Pad au contact) + banc a317 (`Cash_Pad`, jamais `Cash_Collect`) + banc l794 ; T-864 coupe le son passif |
| T-270 | DEJA_FAIT 18/12 | rien (plaques, flottement, `BB_Item`) | code et modèle en PROD depuis V1 (a317, 17/11), vus à chaque Play ; T-876 couvre le badge |
| T-281 | CLAUDE_PEUT | Claude : banc de somme (Config/Economy Floor2Cost+Floor2Costs contre le total prélevé par ShopStageService/DisplayService) ; fenêtre de vente d'Display = lecture du contrat | HUD de nuit et bot déjà vus le 24/11 ; bot retiré (`BotShop` = false, Réserve §1) ; table 1 de `ShopGrowth` remplacée par `ECO.Floor2*` (`ShopGrowth.luau:92`) |
| T-352 | DEJA_FAIT 18/12 | rien (note : la vente touche à l'argent ; « Deal! » jamais joué par Claude) | fix a470 en PROD depuis V1, sans interrupteur ; offre et main vide vus par Claude (fusion104) |
| T-440 | HUMAIN | Cantin, 5 min, Play Solo DEV, avec T-658 et T-693 (étage et extension du niveau 2 seulement) | `OwnerSolidWalls` X=true depuis 11/12 ; côtés, fond, façade, porte déjà vus par Claude |
| T-476 | DEJA_FAIT 18/12 | rien | fix a534 (`040bfbf7`, 28/11), sans interrupteur, en PROD depuis V1 |
| T-521 | DEJA_FAIT 18/12 | rien (question à part : « l'objet énorme tenu traverse le plafond, gênant ? ») | `HugeWeightSize` X=true depuis 11/12 |
| T-636 | DEJA_FAIT 18/12 | rien (les serveurs PROD ont redémarré à la publication du 13/12 22 h : aucun report d'argent perdu = preuve) | `ShutdownCashSafe` et `BigMoneySafe` X=true depuis 11/12 ; banc argent253 (376) |
| T-638 | A_RETIRER | rien | l'écran visé est l'arbre, remplacé par la liste (`UpgradesList` true, T-764 passé) ; banc arbrebonus 268 contrôles |
| T-643 | DEJA_FAIT 18/12 | rien (note : remboursement d'argent, banc arbrev2 avec 8 régressions détectées) | `SkillTreeV2` X=true depuis 11/12 |
| T-646 | A_RETIRER | rien | tuiles de l'arbre remplacées par la liste (L-801, `UpgradesList`) ; banc arbrelisible 1 768 contrôles |
| T-648 | DEJA_FAIT 18/12 | rien | `ShopLockButton` X=true depuis 11/12 ; banc lockbutton |
| T-658 | HUMAIN | Cantin, 3 min, Play Solo DEV (monter l'échelle), avec T-440 et T-693 | modèle posé dans la place (capture `2026-12-09_MAP020/etage_depuis_echelle.jpg`), `StageUpgradePoint_2` absent de la place DEV à la lecture MCP du jour (renommé ou déplacé : à regarder dans la séance) |
| T-693 | HUMAIN | Cantin, même séance étage (2 min) | `PlaceOnUpperFloor` X=true depuis 11/12 mais l'étage est rare ; banc etagepose |
| T-723 | DEJA_FAIT 18/12 | rien | `PlaceRayIgnoreShell` X=true depuis 11/12 |
| T-727 | DEJA_FAIT 18/12 | rien (réservé aux comptes avec Auto Collect) | `AutoCollectEvery` X=true depuis 11/12 ; déjà fusionné avec T-687 au tri du matin |
| T-729 | DEJA_FAIT 18/12 | rien | `PlotHPBarBig` X=true depuis 11/12 ; plaque « SHOP N » retirée du DEV (`PlotSignRemovedDev`) |
| T-740 | DEJA_FAIT 20/12 | rien | `DisplayBestFloor` X=true seulement depuis la publication du 13/12 ; banc displaybestfloor |
| T-769 | HUMAIN | Cantin, 5 min, compte neuf, dans la séance du tuto (T-857) : étape 8 « Trail » | `LockTimeLeft` et `TrailShopOneTab` éteints en PROD ; le reste joué par Claude le 14/12 |
| T-771 | HUMAIN | Cantin, 1 min, DEV publié : panneau Top 100 | plafond au 8e cran = banc l794 (`P1d`, ≈ 1,59, `MaxSteps` = 8) ; +6 % par plaque joué le 14/12 ; `CashPadPitchRamp` et `LeaderboardTop100` éteints en PROD |
| T-241 | QUESTION | voir questions | prix de la table 1 ; auras retirées ; sim-v1 |
| T-242 | QUESTION | voir questions | « pas joué », 6 à 8 h ; paliers L-820 en cours de redécision |
| T-498 | DEJA_FAIT 18/12 | rien | `TapBonus` = 0, sans interrupteur, banc ; en PROD depuis V1 |
| T-539 | DEJA_FAIT 18/12 | rien | `WeaponsV2` X=true depuis 11/12 ; bancs économie |
| T-541 | DEJA_FAIT 18/12 | rien | `HitVariants` X=true depuis 11/12 |
| T-543 | DEJA_FAIT 18/12 | rien (partie de `WeaponsV2`) | `WeaponsV2` X=true depuis 11/12 |
| T-546 | DEJA_FAIT 18/12 | rien | `ToolIdle` et `MovingKickSwap` X=true depuis 11/12 |
| T-553 | DEJA_FAIT 18/12 | rien (reste « téléphone » : peu probable de poser problème, même écran que T-539) | boutique d'armes en PROD depuis V1 |
| T-557 | DEJA_FAIT 18/12 | rien | `TreadmillGainPops` et `TreadmillRhythm` X=true depuis 11/12 ; T-773 passé le 14/12 |
| T-574 | DEJA_FAIT 18/12 | rien | `TreadmillSignShown` X=true depuis 11/12 |
| T-626 | DEJA_FAIT 18/12 | rien | `TreadmillRhythm` X=true depuis 11/12 |
| T-641 | DEJA_FAIT 18/12 | rien | `Trails21` X=true depuis 11/12 ; Claude a joué les 21 dans le LAB |
| T-684 | DEJA_FAIT 18/12 | rien | `AurasRemoved` X=true depuis 11/12 (commit de sortie, ligne du test elle-même) |
| T-695 | DEJA_FAIT 18/12 | rien (devient caduc dans le DEV avec la map courte, T-828, `ShortCorridor` : « valeurs ramenées ») | `CorridorSpeedScale` X=true depuis 11/12 |
| T-726 | DEJA_FAIT 18/12 | rien | `TreadmillPopsScatter` X=true depuis 11/12 |
| T-751 | DEJA_FAIT 20/12 | rien | `TreadmillGoalBoard` X=true depuis le 13/12 ; `BB_TreadmillGoal` posé dans `ReplicatedStorage.Assets.UI` (lu par MCP) ; banc treadmillgoal |
| T-139 | A_RETIRER | rien (écran refait, animations jugées dans T-133) | boutique Robux v8/v26 en DEV (304c0c68), `UI_DiamondShop` et `UI_PurchaseGlow` présents dans la place ; T-133 |
| T-148 | A_RETIRER | rien | écran refait (v26) ; mesure faite au banc a216 ; T-133 |
| T-149 | A_RETIRER | rien | `Featured` existe dans `UI_RobuxShop_v2` (lu par MCP) ; pack de départ rejoué : T-783(2) passé le 14/12 et T-826 |
| T-319 | CLAUDE_PEUT | Claude, 3 min, Play Studio DEV (sur demande de Cantin) : `MonetizationTest "<toi> ExtraStands"`, mesurer l'apparition des places 21 à 24 ; `ExtraStandsGate` true | `RobuxShop` true partout ; le test disait « boutique coupée » : plus vrai |
| T-366 | DEJA_FAIT 18/12 | rien | `LuckModelV2` X=true depuis 11/12 ; T-792(1) Luck3Stack passé le 14/12 ; Claude a joué f107 |
| T-448 | A_RETIRER | rien (doublon T-743, dernier point) | `OpenNowOnLocked` allumé ; T-743 : « Open Now toujours proposé sur un objet sous antivol (E) » |
| T-599 | DEJA_FAIT 18/12 | rien | `ShopTabHitFix` X=true depuis 11/12 ; banc onglets 32 contrôles |
| T-644 | DEJA_FAIT 18/12 | rien (la reprise après arrêt de serveur est invisible côté joueur ; banc serverluckkeep 66 contrôles) | `ServerLuckKeep` X=true depuis 11/12 |
| T-660 | DEJA_FAIT 18/12 | rien (note : achats Robux, banc l440 vert) | `CosmeticRobuxBuy` X=true depuis 11/12 |
| T-732 | A_RETIRER | rien (doublon plus complet : T-660) | même fonction, mêmes prix |
| T-743 | HUMAIN | Cantin, 5 min, DEV, boutique Robux + tapis, groupé avec T-802 et T-858 (cible de fusion du tri du matin ; « ×2 SPEED sous le panneau » est remplacé par « sous Display », T-802) | rien d'obsolète prouvé ; tri de la liste du 15/12 |
| T-749 | DEJA_FAIT 20/12 | rien | `BoostButtonReadyOnly` X=true seulement depuis le 13/12 ; banc boostready |
| T-756 | DEJA_FAIT 20/12 | rien | `BubblesPaid` X=true seulement depuis le 13/12 ; T-773 passé le 14/12 |
| T-760 | DEJA_FAIT 20/12 | rien (reste : acheter ×4 puis ×16 avec un compte sans passes ; se fera tout seul à la première vente) | `CashTiers` et `SpeedPacks` X=true depuis le 13/12 ; partie compte riche passée le 14/12 |
| T-076 | A_RETIRER | rien | aucun code actif (LAUNCH retiré, `Codes.luau:4`) donc seul « Invalid code. » reste, vu par remote ; `CodeBox` existe (lu par MCP) ; compte à rebours : T-708/T-092 |
| T-248 | QUESTION | voir questions | `WeeklyChest` absent de la place (MCP) ; `Features.WeeklyChest` = true en PROD |
| T-249 | QUESTION | voir questions | `UI_Quests`, `QuestsButton`, `WheelButton` absents (MCP) ; `Quests` = true en PROD |
| T-443 | A_RETIRER | rien | chances = `Config/Wheel` (vu en Play lot 1) + banc chancesvraies/a511 ; compte « PolicyService » introuvable ; roue refaite (T-688) |
| T-444 | A_RETIRER | rien | cap 2 h puis Offline Time à 4 niveaux (L-801, T-764 passé le 14/12) ; Guards/Door Guard éteints (`Bodyguards`, `DoorGuard`) ; banc a515 |
| T-502 | DEJA_FAIT 18/12 | rien | fix a7c1fb07 (29/11), sans interrupteur, en PROD depuis V1 |
| T-520 | DEJA_FAIT 18/12 | rien (la case « montants longs » est refaite en v23, T-863) | `RewardsRealGain` X=true depuis 11/12 |
| T-530 | DEJA_FAIT 18/12 | rien | `WheelStoreReveal` X=true depuis 11/12 |
| T-538 | DEJA_FAIT 18/12 | rien | `GiftStoreReveal` X=true depuis 11/12 |
| T-551 | DEJA_FAIT 18/12 | rien (la télémétrie `RetryAfterCatch`/`HeistSecured` se lit au Creator Dashboard, hors de portée de Claude) | `GiftPreview`, `HeistZoneReference`, `RewardsV2` X=true depuis 11/12 |
| T-688 | DEJA_FAIT 18/12 | rien | `WheelRealSpin` X=true depuis 11/12 ; banc rouevraie |
| T-744 | HUMAIN | Cantin, 3 min, compte neuf : réclamer le J2 donne le titre OG ; la partie « colis 20 s après l'arrivée » est remplacée par CLAIM (T-755) | tri du matin : « retirer le colis 20 s » |
| T-750 | DEJA_FAIT 18/12 | rien | `Playtime7` X=true depuis 11/12 ; T-770 passé le 14/12 |
| T-755 | DEJA_FAIT 20/12 | rien (JOIN du groupe réel : un joueur PROD le fait seul) | `GroupGiftClaim` X=true seulement depuis le 13/12 |
| T-054 | A_RETIRER | rien (profil vide : doublon de T-857) | tri du matin (tuto entier = T-857) ; store DEV neuf `PlayerData_DEV_BT_20261125` |
| T-195 | A_RETIRER | rien (le chrono du premier braquage se lira dans la télémétrie du tuto v5) | `TutorialTelemetry` (éteinte en PROD, `Features.luau:3119`), banc tutotelemetry ; T-857 sur téléphone |
| T-419 | HUMAIN | Clément (ou Cantin), 10 min, vrai téléphone, son coupé, sur le tuto v5 : à jouer dans la séance T-857 | tuto v5 DEV seulement |
| T-501 | A_RETIRER | rien | banc a169 (cas L-453) ; flèches refaites en v4/v5 (chevrons T-865) ; cas limité aux vieux profils |
| T-507 | A_RETIRER | rien | banc a169 (A169-F) ; même raison que T-501 |
| T-569 | DEJA_FAIT 18/12 | rien (à retirer au plus tard quand le tuto v5 sera allumé en PROD) | `TutorialV2` X=true depuis 11/12 ; gardé au tri du matin « la PROD a l'ancienne version » |
| T-589 | DEJA_FAIT 18/12 | rien (même remarque ; la question « le vigile du tuto doit-il te repérer ? » est ouverte, V0 = non) | `TutorialV3` X=true depuis 11/12 ; banc tutov3 |
| T-776 | HUMAIN | Cantin, compte neuf, séance du tuto (T-857) : pas d'offre payante pendant le tuto | `TutorialNoPaidOffers` et `TutorialTrainCheer` éteints en PROD ; bancs l821 24/0 et l821tier 6/0 |
| T-777 | HUMAIN | Cantin + un 2e joueur, 5 min : frapper la porte d'un joueur en tuto | `TutorialSafe` et `BatGlassHint` éteints en PROD ; banc l824 |
| T-778 | HUMAIN | Clément ou Cantin, compte neuf, 3 min (anneau + invite de pose) | `TutorialPlaceGuide` éteint en PROD ; banc tutoguide 70/0 |
| T-779 | HUMAIN | Clément ou Cantin, compte neuf, 1 min (« SMASH! » sur la vitre) | `TutorialSmashHint` éteint en PROD ; banc tutoguide |
| T-092 | HUMAIN | Cantin, 0 min : constater le samedi 19/12 à 16 h (Paris) que l'Admin Abuse part seul et que le compte à rebours existe | `UpdateCountdown` existe dans `UI_Rewards.Root.Window.Header` (MCP) ; `Codes.NextUpdateAt` partagé avec T-708 ; bancs a162/a167 |
| T-475 | DEJA_FAIT 18/12 | rien (fourgon seul = 2,8 G PV, voir questions) | `ArmoredVan` X=true, fix a533 sans interrupteur, en PROD depuis V1 |
| T-494 | DEJA_FAIT 18/12 | rien (la règle de rareté des colis véhicule a changé en DEV : T-786) | fix a530 en PROD depuis V1 |
| T-565 | CLAUDE_PEUT | Claude, banc a516/a517 : recalculer les seuils avec la Config actuelle (auras retirées, 21 armes) et réécrire le test sans « aura » ; le jeu humain se fait dans T-445 | seuils cités du 05/12, avant `AurasRemoved` (07/12) ; séance du 14/12 : fourgon seul = 2 816 638 200 PV |
| T-573 | DEJA_FAIT 18/12 | rien (admin seul peut lancer l'événement) | `EventBannerResync` X=true depuis 11/12 |
| T-601 | DEJA_FAIT 18/12 | rien | `VanBillboardDistance` X=true depuis 11/12 ; banc fourgonbb |
| T-628 | DEJA_FAIT 18/12 | rien | `VanHitSound` X=true depuis 11/12 |
| T-652 | A_RETIRER | rien | panneau admin refait : v5/v6 en PROD le 13/12, F2R en DEV (T-806, T-860, T-872) ; bancs adminonglets et a98 |
| T-708 | DEJA_FAIT 18/12 | rien | `NextZoneCountdown` X=true depuis 11/12 |
| T-728 | DEJA_FAIT 18/12 | rien | `NightTeleportHome` X=true depuis 11/12 (chaque nuit en PROD l'exerce) ; `NightGuards` false (Réserve) ; View all tiers = T-618 fusionné dans T-743 |
| T-741 | HUMAIN | Cantin, 10 min, un serveur puis deux comptes sur le DEV publié (admin seul : la règle des 7 jours ne joue pas) | `AdminAbuse*` X=true depuis le 13/12 ; bancs adminabuse |
| T-742 | HUMAIN | Cantin, 2 min : à regrouper avec T-872 (panneau F2R), PLAYERS n'est pas encore branché par Clément | tri du matin : T-347 fusionné ici ; la pastille « Target: Nom () » montre des parenthèses vides à vérifier |
| T-745 | CLAUDE_PEUT | Claude : lecture MCP de la géométrie des 6 zones et banc de placement des colis (distance entre colis ≥ 10 studs, hors murs, eau et hors chaussée), banc fourgon1412 | fourgon et camion sans test de placement connu |
| T-015 | HUMAIN | Cantin ou Clément, 2 min avec `OfflineTest` : à joindre à T-712 (bouton ×10 hors ligne, Clément) | enchaînement `Offline_Claim` puis `Cash_Collect` : jugement d'oreille |

## Questions

1. T-248 et T-249 (coffre de la semaine, quêtes) : `UI_Quests`, `QuestsButton`, `WheelButton` et `WeeklyChest` n'existent pas dans la place DEV (lu par MCP le 15/12) alors que `Quests` et `WeeklyChest` sont à true dans `Features.luau` jusqu'en PROD : ces tests ne peuvent pas se jouer. Recommandation : retirer les deux tests, ranger quêtes + coffre dans la Réserve (ou les couper) et demander à Clément s'il compte les livrer (L-268) ; la partie roue de T-249 est déjà dans T-688.
2. T-241 et T-242 (prix ressentis et rythme zones 2 à 4, « 6 à 8 h pour la zone 6 ») : écrits pour la table 1 et avant la suppression des auras ; le rythme est en cours de redécision (L-820 paliers, « zone 7 à 3,2 Qa inatteignable, à corriger avant le 18/12 »). Recommandation : retirer les deux, juger le rythme par sim-v1 et la télémétrie PROD (`FirstHeistZone`), et ne rejouer qu'une partie complète quand les paliers sont arrêtés.
3. Règle des 7 jours : l'appliquer aussi au code sans interrupteur déjà en PROD depuis la V1 (T-136, T-270, T-352, T-476, T-498, T-502, T-475, T-494) ? Et jusqu'où quand la PROD a peu de joueurs et que la fonction est rare (étage, admin, argent comme T-636/T-643/T-352) ? Recommandation : oui pour tout ce qui est joué à chaque session, non pour l'étage et l'admin (séance de 5 min de Cantin).
4. T-565 : le fourgon seul vaut 2,8 G PV dans la séance du 14/12 (≈ 281 000 coups à 10 000) : le seuil « 3 joueurs, 20 s, meilleure arme » est-il encore voulu avec les 21 armes ? Recommandation : que Claude recalcule les seuils au banc et te donne le nombre de coups par palier.
5. T-521 : « l'objet énorme tenu dans sa boutique traverse le plafond, est-ce gênant ? » : question de rendu à trancher par Cantin ou Clément (recommandation : non tant que ça ne gêne pas la pose).

---

## Paquet 02

### Tri paquet 02 (100 tests) - lecture seule, main 304c0c68, 15/12/2026

Notes : (1) aucune preuve de test humain passé n'a été trouvée pour ce paquet (aucun commit « passé », aucune ligne dans seance-1412-resultats.md) : donc 0 DEJA_FAIT. (2) « retirable le 18/12 ou le 20/12 » = règle des 7 jours du CLAUDE.md:43 (interrupteur X true en PROD depuis la V1 du 11/12 `77f4c030`, ou la publication du 13/12 `publications.md`) ; ces tests restent HUMAIN tant que la date n'est pas passée. (3) PROD « encore privée » le 11/12 d'après la passation : la règle des 7 jours n'a alors aucun testeur pour signaler un bug (question Q0).

| T- | catégorie | qui / quoi | preuve |
|---|---|---|---|
| T-038 | A_RETIRER | HUD de nov. (L-133/135) refait depuis (HUD v3 L-202, rails tactiles T-572, T-197) ; moins sûr | Liaison L-202 ; Features HudTouchRails |
| T-065 | HUMAIN | Cantin 5 min : vrai E (camion, Take/Display). Partie coffre = Fortune Vault refaite (T-839, T-846), à retirer de la ligne | FortuneTowerService:64 ; T-839/T-846 |
| T-100 | QUESTION | Q1 : sensation « argent qui décompte » (nov.), vue à chaque achat ; reco retirer | banc a190 vert ; aucune trace de passage |
| T-110 | A_RETIRER | Carte de révélation remplacée par l'ouverture v5 (PROD 13/12) puis v22b (DEV) ; moins sûr | publications.md ; UnboxCinemaV22 DEV |
| T-134 | A_RETIRER | HUD v3 de nov. ; RebirthButton = renaissance en Réserve (RebirthBT false/false) ; reste couvert par T-572 | Features.luau:919,924 ; Réserve §1 |
| T-160 | CLAUDE_PEUT | MCP Studio lecture : chercher `Unused` sous UI_TheftAlert ; absent = retirer. Plus aucune référence `Unused` dans src/ ni Contract | grep src : 0 résultat ; L-175 fermée (Historique) |
| T-184 | A_RETIRER | Index/défilement de nov. refaits (Index validé IndexF2R, T-871) ; moins sûr | T-871, T-479 |
| T-186 | QUESTION | Q1 : contour unique par stand (a223, nov.) ; reco retirer (T-774 a vérifié les contours le 14/12) | seance-1412 T-774 |
| T-224 | QUESTION | Q1 : fenêtres « vidéo E » jugées par Claude en mesures (19/11) ; fenêtres refaites depuis ; reco retirer | L-263 ; boutique v26, Index v18c |
| T-239 | A_RETIRER | Tri de l'index refait : T-479 (commun → rare) puis Index F2R T-871 ; moins sûr | T-479, T-871 |
| T-262 | A_RETIRER | Survol par le haut corrigé le 11/12 (6e606c00) ; test identique = T-739 (plus récent) | git 6e606c00 ; T-739 |
| T-322 | HUMAIN | Clément 2 min : avis sur le rendu de la statue (hauteur 47,0 déjà rejouée par Claude en fusion101) | ligne T-322 ; commit 38842278 |
| T-323 | A_RETIRER | Défilement top 100 = T-771 (`LeaderboardTop100`, panneau Top 100 sur DEV publié) | T-771 |
| T-415 | HUMAIN | Clément téléphone 2 min : zoom de départ de l'arbre ; la partie « sans UI_Index/v2 » est dépassée (Index F2R, T-871) | L-475 ; Contract/UI.luau:245,315 |
| T-474 | HUMAIN | Cantin 5 min (connexion lente + Skip) ; LoadingReal true en PROD dès le 11/12 : retirable seul le 18/12 (règle 7 j) ; T-775 couvre le rendu | Features.luau:442-443 ; CLAUDE.md:43 |
| T-602 | HUMAIN | Cantin 5 min PC + téléphone (curseur) ; SettingsFix true en PROD dès le 11/12 : retirable le 18/12 ; « auras au quart » obsolète (auras retirées) | Features.luau:1746 ; tri-tests |
| T-627 | HUMAIN | Cantin 3 min (3 sons) ; SoundPass true en PROD dès le 11/12 : retirable le 18/12 | Features.luau:2069 |
| T-659 | CLAUDE_PEUT | MCP Studio lecture : textes de zone dans l'Index (UI_Index / F2R) = PIRATE PORT, CHRISTMAS VILLAGE ; aucun LONDON/TOKYO/TOYS/ELECTRONICS | L-695 ; Claude l'a déjà fait en Edit, à refaire sur l'Index F2R |
| T-739 | HUMAIN | Cantin 3 min (arbre + survol haut/bas), correctif 6e606c00 non vu par un humain | git 6e606c00 |
| T-746 | A_RETIRER | Limites 5/jour, 25 s, 10 car. prouvées par le banc feedback-banc ; envoi réel = T-832/T-836 ; refus par message = banc | Config/Feedback.luau:22-27 ; tools/ironix/bancs/feedback-banc/tests.luau:182 |
| T-025 | A_RETIRER | Doublon plus récent et plus précis : T-649, T-735, T-736, T-748 | ces tests |
| T-030 | HUMAIN | Cantin + 1 joueur 5 min (camion cassé à deux) ; à grouper avec T-547 | ligne T-030 |
| T-036 | A_RETIRER | Vol d'un objet exposé couvert par T-649, T-735 ; invite et étiquettes vues par Claude le 19/11 | T-649, T-735 |
| T-050 | QUESTION | Q2 : mesure PvPController à plusieurs ; reco : garder la correction, retirer le test et mesurer après la sortie | ligne T-050 ; décision du 14/11 |
| T-058 | A_RETIRER | Fortune Tower refaite en Fortune Vault : T-839 (casse) et T-846 (6 caisses 2/2/2) ; « 8 colis » obsolète | T-839, T-846 |
| T-066 | A_RETIRER | Règles de porte refaites (T-748, T-763) ; police vue par Claude ; 3 joueurs introuvables ; moins sûr | ShopGlassRebuildWithInse, LockBrokenDoor |
| T-071 | HUMAIN | Cantin + ami Roblox 3 min (FriendBonus 0,15) ; pas d'interrupteur, code dans Hud/Hub | grep FriendBonus src |
| T-079 | A_RETIRER | Frapper un porteur : T-735 (voleur frappé par tous, objet tombe 15 s) | T-735 |
| T-126 | A_RETIRER | Ouvreur protégé : T-629 (UnboxHideOthers) ; ouverture refaite v5/v22b | T-629 |
| T-137 | A_RETIRER | Poursuite refaite (SingleChaser, ChaseV3) : T-550, T-580 ; moins sûr | tri-tests T-550, T-580 |
| T-191 | HUMAIN | Cantin 5 min : Studio Test > 6 clients (un seul humain) ; le Max Players = 6 se lit sans humain (Open Cloud, CLAUDE_PEUT) | ligne T-191 |
| T-214 | HUMAIN | Cantin 10 min, 2 comptes, vrai achat Robux (argent) ; échelle ×2/×4/×8 refaite : T-743, T-858 | T-743, T-858, T-783(1) |
| T-223 | A_RETIRER | Spectateur d'ouverture : T-629 ; v22b change tout (question T-513) | T-629, L-922 |
| T-228 | A_RETIRER | Doublon exact de T-355 (3e joueur voit « stole a Légendaire ») | T-355 |
| T-245 | HUMAIN | Cantin + 1 joueur 3 min (vol au sol, relâché à moitié) ; refus serveur vérifiés par banc | ligne T-245 |
| T-259 | HUMAIN | Cantin + 1 joueur 3 min ; ShopSpy true en PROD dès le 11/12 : retirable le 18/12 ; 40 studs vérifiés par Claude | Features.luau:341 |
| T-273 | HUMAIN | Cantin + 1 joueur 1 min ; comportement par défaut depuis a400 (23/11) ; PlayerCollision = false (se traversent) | Features.luau:346 |
| T-288 | HUMAIN | Cantin + Clément 5 min, avec T-763 ; ShopGlassThrow true en PROD (à chaud) | Features.luau:483 |
| T-317 | A_RETIRER | Vitesses changées (marche ×2,67, objet volé 16) ; couvert par T-695, T-736 ; moins sûr | Features.luau:2290 ; T-631(5) |
| T-351 | HUMAIN | Cantin + 1 joueur 10 min (contour rouge) ; téléportation d'intrus obsolète (vitre jetée) : simplifier | T-351 ; ShopGlassThrow |
| T-355 | HUMAIN | Cantin + Clément (+ 3e pour Légendaire) 5 min ; banc a475 128 contrôles | T-355 |
| T-386 | A_RETIRER | Paliers refaits (Zone2Easy, paliers L-820, zone 7) : la liste attendue n'existe plus ; moins sûr | passation (études paliers) |
| T-398 | A_RETIRER | Doublon : T-435 (batte couloir), T-735, T-763 | ces tests |
| T-435 | HUMAIN | Cantin + 1 joueur 3 min, avec T-567 (batte) | T-435 |
| T-445 | HUMAIN | Cantin + Clément 5 min (casser le fourgon à plusieurs, annonce, 12 colis) ; banc a516 | T-445 |
| T-446 | A_RETIRER | Reprise d'objet par un 2e joueur = T-735 ; ragdoll = T-595, T-457 | T-735 |
| T-499 | A_RETIRER | PV zone 6 et « meilleure aura » périmés (auras retirées, paliers L-820) | Features AurasRemoved ; Zones.luau:18 |
| T-513 | QUESTION | Q3 : spectateur en retard ; avec v22b (« spectateurs voient l'ancienne ouverture », L-922) : attendre la décision de Cantin | L-922 |
| T-518 | HUMAIN | Cantin + 1 joueur 3 min ; OwnSignsOnly true en PROD dès le 11/12 : retirable le 18/12 | Features.luau:1417 |
| T-547 | HUMAIN | Cantin + 1 joueur 10 min (fps et réseau fourgon) ; Van/NightWall/ShutterClientMotion true en PROD dès le 11/12 : retirable le 18/12 | Features.luau:411-425 |
| T-548 | HUMAIN | Cantin + 1 joueur 5 min ; interrupteurs true en PROD dès le 11/12 : retirable le 18/12 | Features.luau:265-293 |
| T-567 | HUMAIN | Cantin + 1 joueur 3 min ; BatReachV2 true en PROD dès le 11/12 : retirable le 18/12 | Features.luau:1116 |
| T-591 | HUMAIN | Cantin + 1 joueur 4 min ; ClientMarkerSounds true en PROD dès le 11/12 : retirable le 18/12 ; « puis de nuit » à retirer (Réserve) | Features.luau:1716 |
| T-592 | A_RETIRER | Auras retirées ; trails = T-642 | Features.luau:1688 ; T-642 |
| T-607 | HUMAIN | Cantin + 1 joueur 5 min ; StoreNoLateEntry true en PROD dès le 11/12 : retirable le 18/12 | Features.luau:1652 |
| T-642 | HUMAIN | Cantin + 1 joueur + vrai téléphone 10 min ; Trails21 true en PROD dès le 11/12 : retirable le 18/12 | Features.luau:2121 |
| T-649 | HUMAIN | Cantin + 2e compte 5 min ; StealSaveVictimFirst true en PROD dès le 11/12 : retirable le 18/12 mais sauvegardes : je conseille de le jouer | Features.luau:2169 ; banc volsave |
| T-651 | HUMAIN | Cantin + 2e compte 5 min ; DoorBreaker true en PROD dès le 11/12 : retirable le 18/12 ; non-recouvrement de la tuile = CLAUDE_PEUT par MCP | Features.luau:1187 |
| T-706 | HUMAIN | Cantin + 2e joueur 5 min ; PlayerTitles true en PROD dès le 11/12 : retirable le 18/12 | Features.luau:2324 |
| T-722 | HUMAIN | Cantin + 2e joueur 2 min ; CarryWeightLabel true en PROD dès le 11/12 : retirable le 18/12 | Features.luau:1326 |
| T-735 | HUMAIN | Cantin + 2 joueurs 10 min ; ThiefHitByAnyone true en PROD dès le 13/12 : retirable le 20/12 | Features.luau:2179 |
| T-736 | HUMAIN | Cantin + 1 joueur 3 min ; DepositInsideOnly true en PROD dès le 13/12 : retirable le 20/12 | Features.luau:506 |
| T-748 | HUMAIN | Cantin + 1 joueur 5 min ; ShopGlassRebuildWithInside true en PROD dès le 13/12 : retirable le 20/12 | Features.luau:2433 |
| T-761 | HUMAIN | Cantin 5 min : achat de test VIP (argent) ; VIPPass true en PROD dès le 13/12 mais passage humain requis (achat) | Features.luau:2531 ; banc l804 |
| T-763 | HUMAIN | Cantin + 1 joueur 10 min ; X false/XDev true : encore éteint en PROD | Features.luau:2621-2637 |
| T-765 | HUMAIN | Cantin + 1 joueur 5 min ; AdminTargetBoosts true en PROD depuis le 13/12 (admins seuls) : retirable le 20/12 | Features.luau:2596 |
| T-035 | A_RETIRER | Poursuite et casse refaites (ChaseV3, ProtoFidelityChase) ; texte vague de nov. | Features ProtoFidelityChase |
| T-048 | HUMAIN | Cantin téléphone 5 min, séance téléphone unique avec T-049, T-193, T-244, T-253, T-275, T-392, T-579 | ligne T-048 |
| T-049 | HUMAIN | Même séance téléphone que T-048 (2 min) | ligne T-049 |
| T-168 | A_RETIRER | Boutique Robux refaite (v26, T-858, T-859) ; prix Cash = autre écran | publications.md ; commit 304c0c68 |
| T-172 | A_RETIRER | PLACE remplacé par la pose d'un clic (ClickToPlace, T-855) | T-855 |
| T-193 | HUMAIN | Même séance téléphone (2 min) ; à-coup de formation de la foule mesuré 140 à 485 ms | ligne T-193 |
| T-197 | A_RETIRER | HUD téléphone refait (rails tactiles de Clément) : T-572 | T-572 |
| T-201 | A_RETIRER | Boutique Robux refaite (v26, v8.6) ; lueur d'achat de nov. | commit 304c0c68 ; T-858 |
| T-240 | QUESTION | Q1 : temps de prise 0,3/0,6/1 s au doigt (mesuré 0,28/0,6/1) ; reco retirer | ligne T-240 |
| T-244 | HUMAIN | Même séance téléphone (3 min) ; protocole Begin/Cancel/End vérifié par Claude | ligne T-244 |
| T-253 | HUMAIN | Même séance téléphone (2 min) ; boutons repris le 11/12 (6e606c00, ee731c9d) | git 6e606c00 |
| T-275 | HUMAIN | Même séance téléphone (1 min) | ligne T-275 |
| T-292 | HUMAIN | Cantin ou Clément, manette 10 min ; à grouper avec T-733 | ligne T-292 |
| T-324 | A_RETIRER | Plus de carré : pose d'un clic (T-855) | T-855 |
| T-392 | HUMAIN | Cantin téléphone 10 min (fps et mémoire magasins) ; kits sans mesure d'avant | ligne T-392 |
| T-572 | HUMAIN | Cantin téléphone 3 min ; HudTouchRails true en PROD dès le 11/12 : retirable le 18/12 | Features.luau:1120 |
| T-579 | HUMAIN | Cantin téléphone 5 min (séance T-392) ; la décision de streaming L-839 (V0 rayon 256) peut changer le réglage | passation (étude streaming) |
| T-631 | HUMAIN | Cantin téléphone puis manette 5 min ; FullSpeedStick true en PROD dès le 11/12 : retirable le 18/12 | Features.luau:256 |
| T-733 | HUMAIN | Cantin manette 10 min puis casque VR 10 min (sinon désactiver sur le Creator Hub) | ligne T-733 |
| T-072 | HUMAIN | Cantin 2 min sur le jeu publié (invitation du noob) ; code HubService | grep src |
| T-280 | HUMAIN | Cantin 10 min, compte 13+ et 2e compte, jeu publié | ligne T-280 |
| T-293 | HUMAIN | Cantin 5 min dans le Creator Hub (Analytics) | ligne T-293 |
| T-328 | HUMAIN | Cantin 5 min sur le DEV publié, compte sans badges ; Claude peut relire ensuite la liste de badges du compte (API publique) | Liaison e3efd8f7 |
| T-350 | HUMAIN | Cantin 10 min : Creator Hub Configs + commande /feature dans le chat (non pilotable par Claude) ; le reste vu par Claude fusion104 | ligne T-350 |
| T-361 | A_RETIRER | Aucun serveur privé ouvert ; banc a485 couvre ; à rouvrir quand ils le seront (Réserve ou post-lancement) | Features.luau:1094 |
| T-364 | A_RETIRER | Doublon de T-328 (badges) ; Reborn sans objet (RebirthBT false/false) | Features.luau:919,924 |
| T-376 | HUMAIN | Cantin 5 min, jeu TEST (profil neuf, boutique « Not available in test ») | ligne T-376 |
| T-436 | A_RETIRER | Barre de PV des vitrines refaite (WindowHPOnGlass, T-823, T-655) ; moins sûr | passation (L-889) |
| T-506 | HUMAIN | Cantin 15 min (TEST, MicroProfiler PC + téléphone) ; NightFreezeFix et NightWallClientMotion true en PROD dès le 11/12 : tester quand même, risque de sortie | Features.luau:2091 |
| T-578 | HUMAIN | Cantin 2 min ; LeaderboardHideDevs true en PROD dès le 11/12 : retirable le 18/12 | Features.luau:1124 |
| T-758 | HUMAIN | Cantin 5 min DEV + Creator Hub (Custom events) ; FirstHeistEvent true en PROD dès le 13/12 | Features.luau:2493 |
| T-772 | HUMAIN | Cantin 5 min DEV publié + Creator Hub ; QuitAnalytics X false, DEV seulement | Features.luau:2652 |
| T-447 | HUMAIN | Clément 3 min (coups secs, pieds qui ne glissent plus) ; animations seulement vues par Claude | ligne T-447 |
| T-457 | A_RETIRER | Ragdoll de capture rejoué en T-595 (portées divisées par 2 le 06/12) ; CatchThrowV2 true en PROD dès le 11/12 | ligne T-457 (mise à jour 08/12) ; Features.luau:1220 |

## Questions

- **Q0** (la plus importante) : la règle « 7 jours en PROD sans bug » vaut-elle si la PROD n'a presque aucun joueur (privée le 11/12) ? Elle ferait retirer 21 lignes le 18 et le 20/12 (cf. colonne « retirable »). Reco : oui pour le visuel et le confort, non pour sauvegardes, argent et achats (T-649, T-761, T-214 restent à jouer).
- **Q1** : T-100, T-186, T-224, T-240 (sensations de novembre, vues à chaque Play depuis) : les retirer ? Reco : oui, sans les jouer.
- **Q2** : T-050 (mesure de `PvPController` à 8 joueurs) : garder la correction et retirer le test, à mesurer après la sortie ? Reco : oui.
- **Q3** : T-513 (spectateur arrivé en retard pendant l'ouverture) : attendre la décision sur v22b (les spectateurs verraient l'ancienne ouverture, L-922) ? Reco : garder la ligne, décision d'abord.
- **Q4** (moins urgent) : 33 A_RETIRER dont une dizaine « moins sûr » (T-038, T-110, T-184, T-239, T-066, T-137, T-317, T-386, T-436) : OK pour retirer ? Reco : oui, la preuve de remplacement est dans la colonne.

---

## Paquet 03

### Tri paquet 03 (85 tests) - lecture seule, main 304c0c68, 15/12/2026

Règle des 7 jours (CLAUDE.md:43, Cantin 15/12) : ce qui est allumé en PROD depuis le V1 du 11/12 (commit 4272a15a) est retirable le 18/12 s'il n'y a eu aucun bug ; la publication du 13/12 (docs/claude/publications.md) le 20/12. Aujourd'hui (15/12) aucune n'est encore atteinte : les DEJA_FAIT ci-dessous disent « le 18/12 ». Le tri du matin (agents/fix-1512/tri-tests.md) a tout gardé sauf T-537 (fusionné dans T-682) ; je le dépasse ici parce que deux gros chantiers de DEV ont remplacé les écrans testés : ouverture v22 (`UnboxCinemaV22Dev` true, L-912/L-922, T-840, T-875) et Index v18c / boutique v26 / admin F2R (L-915, L-917, T-871, T-872, `IndexF2RDev` true, `UiMatchMockupsDev` true).

| T- | catégorie | qui / quoi | preuve |
|---|---|---|---|
| T-481 | HUMAIN | Clément, 2 min : encaisse sur une plaque, le poing se serre, le son part au bon moment. À grouper dans la séance « animations joueur » | Contrôles Blender et lecture Studio déjà faits (ligne du test) ; rendu seul reste |
| T-503 | DEJA_FAIT | Retirable le 18/12 : `HeldItemHandGrip` true en PROD depuis 11/12 | Features.luau:1340 ; 4272a15a ; T-632 couvre aussi la tenue en main |
| T-514 | A_RETIRER | Fusionné dans T-517 (qui répète déjà « vole un objet et cours avec (T-514) ») | Ligne T-517 |
| T-517 | HUMAIN | Clément, 5 min : armes en course et outils sur l'épaule. Séance « armes » unique (avec T-514, T-527, T-528, T-529, T-536, T-661, T-681) | Poids des os et Blender déjà vérifiés ; reste le rendu avec la vraie course Roblox |
| T-527 | HUMAIN | Clément, 5 min : seulement les coups lourds (marteau, masse, hache, disqueuse). Retirer la partie « Ouverture » (une seule animation `Unbox_Open` depuis L-725, puis film v22) | `UnboxOpenSequence` true (Features.luau:874) ; T-702, T-875 |
| T-528 | HUMAIN | Clément, 3 min : batte et marteau, dans la séance armes. Recoupe T-527 pour le marteau | Mesures image par image déjà faites (L-580) |
| T-529 | HUMAIN | Clément, 2 min : manche masse et hache vs avant-bras, vue de côté. Recoupe T-527 | « Pas encore vu : en jeu » (ligne du test) |
| T-536 | HUMAIN | Clément, 5 min : ventouse, poêle, ancre, tronçonneuse (il dit aussi si elles sont agréables) | Vidéo déjà vue par Clément, chargement des 12 vérifié |
| T-632 | DEJA_FAIT | Retirable le 18/12 : `HeldItemLevel` true en PROD depuis 11/12, réglé par mesure le 09/12 | Features.luau:1332 ; 4272a15a |
| T-661 | HUMAIN | Clément, 3 min : rame, machette, massue tiki sur l'épaule (marche, course) ; dans la séance armes | Contrôles à chaque image déjà faits ; « reste le rendu en jeu » |
| T-681 | HUMAIN | Clément, 3 min : une arme par famille, icônes de la boutique d'armes ; séance armes | 28 assets Approved et contrôle des coups déjà vérifiés |
| T-252 | DEJA_FAIT | Retirable le 18/12 : `WitnessCrowd` true en PROD, mesures de coût déjà faites (24 personnes en 0,5 s) | Features.luau:300 ; ligne du test (« Vu par Claude ») |
| T-411 | A_RETIRER | Ouvriers du chantier : aucun code ne les joue (0 résultat de `NPC_Worker` ou `Workers` dans src), et la vitre revient seule après 10 s sans rideau | `grep` src ; T-856 ; L-471 (« rangés » seulement) |
| T-453 | HUMAIN | Clément, 2 min : seulement le policier (`Sprint`, `PickUp`) ; retirer le robot de boutique (`Bodyguards` false) | Features.luau:449 ; ligne du test (« pas encore vu en Play ») |
| T-482 | HUMAIN | Clément, 2 min : `Alert` du vigile puis course sans temps mort ; groupé avec les animations de vigile | Lecture Studio et Blender déjà faites ; `GuardAlert` true (Features.luau:1631) |
| T-483 | HUMAIN | Clément, 3 min : `CallPolice` v2 (témoin au téléphone) et `PickUp` v2 ; groupé avec T-711 | Contrôles et vidéo avant/après déjà faits |
| T-497 | A_RETIRER | Doublon plus récent T-680 (vigiles à thème, costumes, tenue au sprint) ; la partie « de nuit » est en Réserve | Réserve §1 « Vigiles de nuit » ; ligne T-680 |
| T-537 | DEJA_FAIT | Déjà fusionné dans T-682 (tri du matin) ; `Passersby` true en PROD depuis 11/12, vidéo vue par Clément : retirable le 18/12 | Features.luau:239 ; tri-tests.md |
| T-667 | HUMAIN | Clément, 3 min : passant pirate zone 2 (tangue, montre du doigt, `Shout`) | 5 animations contrôlées image par image ; reste le rendu |
| T-680 | HUMAIN | Clément, 5 min : se faire repérer dans chaque zone (6 vigiles à thème, lampe dans la main) | 352 images par vigile contrôlées dans le LAB |
| T-682 | DEJA_FAIT | Retirable le 18/12 : passant à caddie, `Passersby` true en PROD depuis 11/12, vidéo v2 validée par Clément | Features.luau:239 ; ligne du test |
| T-707 | DEJA_FAIT | Retirable le 18/12 : `PasserbyShoutOnBreak` true en PROD depuis 11/12 | Features.luau:250 ; 4272a15a |
| T-711 | HUMAIN | Cantin ou Clément, 10 min : 2 magasins par zone 2 à 6, le témoin à thème photographie et appelle ; recoupe T-483 | Banc witfb (57 contrôles) ; tri du 15/12 a retiré T-689 en le renvoyant ici |
| T-304 | A_RETIRER | Ouverture ancienne : contour et invite coupés (RevealId) déjà vérifiés ; reste l'étiquette qui clignote (3 sur 33). Couvert par le film v22 (T-875) | `UnboxCinemaV22Dev` true (Features.luau:3821) ; T-875 |
| T-335 | A_RETIRER | Doublon T-840 (luck verte avec trèfle, silhouettes, tics et sons de l'essai 4) et T-875 ; L-725 a déjà supprimé les coups d'outil | tests-retires.md du 13/12 (ligne 122) ; T-840 |
| T-441 | A_RETIRER | Mutation visible : couvert par T-875 (film avec poids et mutation) ; le même $/s est vérifié au banc a512 | T-875 ; ligne du test (banc a512) |
| T-469 | HUMAIN | Clément, 2 min : pastille bleue « ZONE N » sur un colis d'une zone plus haute | Code seul poussé (dbf60659), jamais regardé ; `BoxZoneTagController` existe |
| T-505 | DEJA_FAIT | Retirable le 18/12 : `HugeWeightSize` true en PROD depuis 11/12, 6 points de courbe au banc a528a | Features.luau:992 ; la partie « Grosse » est aussi dans T-875 |
| T-524 | A_RETIRER | Compteur de luck et voile de rareté : doublon T-875 (LUCK avec PERFECT) et T-840 | T-875, T-840 |
| T-525 | A_RETIRER | Carte de l'objet : lignes dans l'ordre : doublon T-875 (index, « 1 IN », poids, mutation) | T-875 |
| T-531 | A_RETIRER | Colis gagné à la roue, même rendu que le rayon : doublon T-841 (« colis offert ») et T-875 | T-841 |
| T-559 | A_RETIRER | Luck par paliers : doublon T-840 et T-875 ; `UnboxCounterSteps` true en PROD depuis 11/12 | Features.luau:802 |
| T-560 | A_RETIRER | Caisse proportionnelle à l'objet : doublon T-875 (« caisse qui blanchit et grandit ») et T-767 | `BoxFitsItem` true en PROD (Features.luau:904) |
| T-668 | A_RETIRER | Révélation VFX-005 (colonnes, 99 puis 100) : doublon T-875 et T-840 ; validé par Clément (commit 2281a79f) | Commits 2281a79f, c31d5da8 |
| T-702 | A_RETIRER | Ouverture L-725 : remplacée par le film v22 (T-875) et le crochetage (T-869) ; la consigne `LockpickOnOpenDev` est déjà sans objet | tri du 15/12 (« Simplifier ») ; T-869, T-875 |
| T-753 | A_RETIRER | Caméra de l'ouverture : doublon T-875 (caméra, caisse, flashs de l'essai 4 de Clément) ; garde-fous dans T-754 | T-875, T-754 |
| T-767 | A_RETIRER | `RevealOnCrate` (PROD false) : doublon T-875 et T-840 ; déjà joué par Claude le 14/12 (seance-1412-resultats.md) | agents/fix-1412/seance-1412-resultats.md |
| T-034 | CLAUDE_PEUT | Boutons ≥ 44 px : mesurer en Edit tous les `UI_*` à 844 × 390 (MCP Studio, ou `rbx-device-simulator-lua`) ; le toucher réel peut passer dans une séance téléphone de Cantin | Ancien test du 14/11 ; la boutique visée est remplacée par la v26 |
| T-133 | A_RETIRER | Boutique Robux v2 (Pop, Stamp, survol) : remplacée par la v26 (`UiMatchMockupsDev`), couverte par T-866, T-858, T-829 | L-915 ; Features.luau:3729 |
| T-205 | HUMAIN | Clément, 2 min : bouton Display, le geste qui ne marchait pas le 17/11. À fusionner dans une ligne « Display » avec T-229, T-294, T-330, T-341 (8 min PC + simulateur) | « Vu par Claude 17/11 » : seul reste le geste de Clément |
| T-220 | A_RETIRER | `UI_AuraShop` n'existe plus (`AurasRemoved` true) ; boutique d'armes couverte par T-553 et T-539 | Features.luau:1688 ; liaison T-553 |
| T-229 | HUMAIN | Clément, 2 min : pastille `InventoryAlert` et bouton Displays avec `UI_Offline` ouvert (groupe Display) | `UI_Offline` refait (T-866, T-712) : à relire avant |
| T-254 | A_RETIRER | Effets d'UI de novembre (Gleam, Hang, pluie de billets) : couverts par T-874 (fidélité aux prototypes) et T-866. Voir QUESTION 2 | T-874, T-866 |
| T-257 | A_RETIRER | Effets des boutons Framewisp : idem T-254 | T-874 |
| T-260 | A_RETIRER | Ouverture et fermeture des écrans : idem ; plusieurs écrans visés n'existent plus (boutique v2, Index v3) | T-874 ; L-915, L-917 |
| T-261 | HUMAIN | Cantin ou Clément, 2 min avec une souris : survol de Equip, boutique d'armes seule (plus d'auras) | tri du 15/12 (« Boutiques d'armes et de trails ») |
| T-277 | A_RETIRER | Survol des cartes de la boutique Robux : la boutique est la v26 ; survol du ×10 dans T-829 | L-915 ; T-829 |
| T-279 | A_RETIRER | Index > MUTATIONS « 1/7 » : écran remplacé, `MutationsTab` caché dans l'Index v18c | L-917 ; T-871 |
| T-291 | HUMAIN | Cantin, 3 min sur vrai téléphone (signe « × » et messages courts) : à mettre dans une séance téléphone avec T-034 | Textes déjà vus en jeu par Claude |
| T-294 | HUMAIN | Clément, 3 min : garder seulement (1) Display 6 lignes PC / 3 téléphone ; retirer (2) Index et (3) arbre (T-871, T-670). Groupe Display | Mesuré en Edit sur 5 tailles |
| T-298 | A_RETIRER | Onglets MUTATIONS de l'Index : écran remplacé (plus d'onglets, une liste qui défile) | L-917 ; T-871 |
| T-299 | HUMAIN | Clément, 5 min : (2) panneaux au-dessus des boutiques des autres (2 joueurs) ; (1) annonce de la caisse Légendaire à vérifier contre les annonces v4 | Annonce mesurée en Edit ; T-843 et T-844 refont les annonces |
| T-301 | A_RETIRER | Rayon et reflets de la boutique Robux : boutique remplacée par la v26 (T-866 : plus de reflet sur un bouton grisé) | L-915 ; T-866 |
| T-312 | A_RETIRER | Phrases des compétences sur téléphone : fusionner dans T-670 (arbre sur téléphone) ; tuile Cameras cachée (`Cameras` false, en Réserve) | Features.luau:461 ; Réserve §1 |
| T-330 | HUMAIN | Clément, 2 min au simulateur téléphone : bouton Display carré, à droite (groupe Display) | `RightRailTouch` branché (a471), mesuré hors écran |
| T-336 | CLAUDE_PEUT | Vérifier par MCP en Edit que les 82 `ICON_` v3 existent et sont approuvés (déjà fait en Edit le 26/11) ; le rendu dans l'Index passe dans T-871 | Ligne du test ; T-871 |
| T-340 | A_RETIRER | Annonce en haut : annonces et pastilles refaites (`TheftAlertV4`, `EventPillsV4`, `AdminAnnounceBig`) : T-843, T-844, T-801 | T-843, T-844, T-801 |
| T-341 | HUMAIN | Clément, 3 min : Display 3 lignes plus grandes, contours foncés, DISPLAY BEST vert (groupe Display) | Mesuré en Edit aux 5 tailles ; jamais vu en Play |
| T-346 | DEJA_FAIT | Retirable le 18/12 : `InventoryScreen` true en PROD depuis 11/12, banc a478 (57 contrôles). Si Cantin veut un vrai essai : HOLD et SELL, 3 min | Features.luau:660 ; sans l'onglet POTIONS (`Potions` false, Réserve) |
| T-372 | DEJA_FAIT | Retirable le 18/12 : `PanelFocus` true en PROD depuis 11/12, banc a492 et Play f107b | Features.luau:1102 ; 4272a15a |
| T-387 | HUMAIN | Clément, 3 min : billets qui volent vers le compteur (récompense, plaque, hors ligne) ; fusionner avec T-796 | `UI_HUD.CashFly.Bill` vu en Edit, « rien vu en jeu » |
| T-407 | HUMAIN | Cantin sur compte neuf et Clément pour le socle exclusif, 10 min : les offres arrivent une seule à la fois ; vérifier d'abord le recoupement avec T-776, T-802, T-826 | « Starter Pack 3 min après le tuto » est à relire contre le tuto v5 (T-776) |
| T-408 | A_RETIRER | Offre d'entrée au tapis : la règle est maintenant « aucune offre pendant le tuto » (T-776), Starter Pack vérifié par T-826 | T-776, T-826 |
| T-412 | A_RETIRER | Boutique Robux v3 (4 onglets) : la v26 n'a plus d'onglets (`Tabs.*Tab` facultatifs) ; T-858, T-845 | L-915 |
| T-414 | A_RETIRER | Récompense en gris CLAIMED : T-821 et T-863 ; compteur de l'inventaire : T-490 ; fond flouté déjà vu | T-821, T-863, T-490 |
| T-417 | HUMAIN | Clément, 3 min : gerbes d'icônes au clic (achat, Display Best, Equip Best, Shop) ; boutique v26 pas encore renommée, à rejouer dessus | « pas encore vu en Play » (ligne) |
| T-421 | A_RETIRER | Inventaire (L-418) : fusionné dans T-346 qui reprend Hold, Sell, Confirm ; potions retirées (Réserve) | Ligne T-346 ; Features.luau:2315 |
| T-427 | HUMAIN | Clément, 5 min sur le jeu DEV publié : image de chaque gamepass et produit ; « Quick Lock » devient « Long Lock » (L-901) | Seul Roblox publié peut le dire |
| T-429 | HUMAIN | Clément, 3 min : coins presque droits, boutons de refus rouges ; retirer « SKIP du tuto » (T-809, plus de Skip) | 739 `UICorner` vérifiés en Edit |
| T-430 | HUMAIN | Clément, 5 min : HUD téléphone, onglets à gauche ; retirer boutique d'auras et REBIRTH (Réserve, `Rebirth` false) | Features.luau:40, 1688 |
| T-437 | A_RETIRER | Admin sur TEST avec potion : admin refait (F2R, T-872, T-860) et déjà en PROD depuis le 13/12 ; potions en Réserve | publications.md ; T-872 |
| T-439 | A_RETIRER | Doublon de T-865 (tuto : HUD et boutons cachés), T-866 (UI_Offline attend), T-821 (récompense réclamée), T-670 (arbre) ; l'Index v3 n'est plus l'écran du DEV | T-865, T-866, T-821, T-670 |
| T-478 | A_RETIRER | Récompense d'Index par objet : écran remplacé par l'Index v18c (`ItemClaimButton` caché, vraie récompense de zone) | L-917 ; T-871 |
| T-479 | A_RETIRER | Index (nom de zone, liseré de rareté) : refait dans l'Index v18c ; T-871, T-490 (liseré de l'inventaire) | L-917 |
| T-486 | A_RETIRER | Textes à 11 px sur Index, rebirth, récompenses : trois écrans remplacés ou en Réserve (Index v18c, `RewardsCardsV23Dev`, `Rebirth` false) | L-917 ; Réserve §1 |
| T-487 | A_RETIRER | Choix d'UI du 28/11 (jours bleu et or, rebirth) : récompenses refaites (v23), rebirth en Réserve ; « + » de l'argent dans T-491 | T-863 ; Réserve §1 |
| T-489 | DEJA_FAIT | Retirable le 18/12 : `SkillTreePhoneZoom` true en PROD depuis 11/12 ; T-670 re-teste l'arbre sur téléphone | Features.luau:1149 |
| T-490 | HUMAIN | Clément, 2 min : compteur de l'inventaire et liseré de rareté ; avec T-346 ou T-874 | Code déjà poussé, ligne sans « vu par Claude » |
| T-491 | HUMAIN | Clément, 3 min : « + » de l'argent (la page Argent de la boutique n'existe plus : la v26 est une seule page), pilule de message, « Spins left » de la roue | L-915 : à réécrire avant de jouer |
| T-558 | CLAUDE_PEUT | Lire le code (`ArmoredVanBanner` false partout) et le banc de la bannière : plus de fenêtre « HEIST OF THE CENTURY » ; un événement live reste affiché. Aucun humain | Features.luau:406-407 ; commit eac7b551 |
| T-662 | A_RETIRER | Images de zone de l'Index sur téléphone (navire, sapin) : l'Index v18c n'a plus de grande image de zone, seulement `ZoneIcon` | L-917 ; T-871 |
| T-670 | HUMAIN | Clément, 10 min : arbre au simulateur d'appareil (encoche, bouton Fermer, tuile Traps) ; `SkillTreeV2` déjà true, donc (3) jouable ; y ajouter les phrases de T-312 | Features.luau:1166 ; commit 6d8e6eb8 |
| T-703 | CLAUDE_PEUT | Les 12 `ICON_` des objets pirates : lire dans Assets/Icons par MCP (présence, modération, contour) ; le rendu dans la liste de l'Index passe par T-871 | L-750 ; T-871 |
| T-712 | HUMAIN | Clément, 3 min : le bouton ×10 de l'écran hors ligne, PC et simulateur téléphone | L-716, L-742 ; `UI_Offline` refait (T-866) |
| T-714 | A_RETIRER | J7 = « LEGENDARY BOX » est périmé : J7 = Dragon Egg (T-863), J2 suit la zone ; couvert par T-863 et T-821 | tri du 15/12 (« Simplifier ») ; T-863 |

## QUESTION
1. (Cantin) L'ouverture du colis du DEV est maintenant le film v22 (`UnboxCinemaV22Dev` true) ; la PROD garde l'ancienne ouverture. Peut-on retirer les 14 tests de l'ancienne ouverture (T-304, T-335, T-441, T-524, T-525, T-531, T-559, T-560, T-668, T-702, T-753, T-767 + T-527 partie « Ouverture » + T-514) au profit de T-840, T-841 et T-875 ? Recommandation : oui ; l'ancienne ouverture en PROD passe sous la règle des 7 jours (18/12).
2. (Cantin) Écrans de novembre remplacés (boutique v26, Index v18c, admin F2R, annonces v4, récompenses v23) : retirer T-133, T-254, T-257, T-260, T-277, T-279, T-298, T-301, T-340, T-412, T-414, T-437, T-439, T-478, T-479, T-486, T-487, T-662 ? Recommandation : oui, T-866, T-871, T-872, T-874 les remplacent ; Clément ne rejouera pas des écrans qui n'existent plus.
3. (Cantin) La règle des 7 jours vaut-elle aussi pour les tests de rendu de Clément (T-503, T-632, T-682, T-707...) ? Je la lis ainsi (vrai bug signalé ou non) ; sinon ces tests restent à Clément. Recommandation : oui, avec date d'allumage de publications.md/4272a15a.
4. (Clément, via Cantin) Séances groupées possibles : « armes » (T-517, T-527, T-528, T-529, T-536, T-661, T-681 : environ 20 min), « animations PNJ » (T-453, T-482, T-483, T-667, T-680, T-711, T-481 : environ 20 min), « Display » (T-205, T-229, T-294, T-330, T-341 : 8 min). Recommandation : les proposer à Clément comme 3 lignes.
5. (Cantin) T-407 : l'offre « Starter Pack 3 min après le tuto » et « +1 DISPLAY » sont-elles encore la règle depuis le tuto v5 (T-776, T-802) ? Sinon retirer T-407 sauf le socle exclusif.

---

## Paquet 04

### Tri paquet 04 (83 tests, main 304c0c68, 15/12)

Légende : DEJA_FAIT_20/12 = allumé en PROD (publication du 13/12, publications.md) : la règle des 7 jours (CLAUDE.md, 15/12) le fait passer le 20/12 s'il n'y a aucun bug signalé ; (Q1) = contenu de la place (map, modèles, lumière) et non un interrupteur : voir question Q1. Les retraits « fusion » ajoutent leur contrôle à la ligne indiquée. Aucune preuve d'un passage humain trouvée pour ce paquet (ni commit « passé », ni séance du 14/12, ni liaison).

| T- | catégorie | qui / quoi | preuve |
|---|---|---|---|
| T-717 | DEJA_FAIT_20/12 | Clément ; rien si pas de bug | `Trails21` = true en PROD (Features.luau:2121), publié 13/12 ; 16 Decals vus en Edit |
| T-775 | HUMAIN | Clément, 5 min, vrai téléphone + iPad | écran C validé par Clément le 12/12 (L-819), posé DEV v2275 ; seul le rendu tactile reste ; capture et contrat vérifiés |
| T-111 | DEJA_FAIT_20/12 (Q1) | Clément ; rien si pas de bug | Claude l'a joué en Play le 22/11 (4 à 20 présentoirs, aller-retour) ; boutique en PROD depuis 13/12 ; manque seulement 6/10/14 et le rendu |
| T-198 | A_RETIRER | fusion dans T-375 | `BB_HeldIncome` = objet porté lisible ; T-375 juge déjà l'objet en main ; valeur $/s vue par Claude le 17/11 |
| T-278 | A_RETIRER | fusion dans T-515 | Même billboard `BB_ShopInfo` (T-515 le regarde sur les 6 boutiques) ; icône du meilleur objet vue en Play par Claude |
| T-283 | HUMAIN | Clément ou Cantin, 2 min | « mode Lego » jamais joué (profil DEV a tout acheté) ; rythme et son = ressenti ; profil neuf ou boutique remise à 0 via admin |
| T-302 | CLAUDE_PEUT | MCP Studio lecture | Lire `PLOT_Shop/Floor_2/Frame_Etage/Back_L1` : `HideFromStage` absent, `CanCollide` vrai, vitre/socle/corniche présents (retiré en Edit le 24/11, 6a2225fd) |
| T-314 | DEJA_FAIT_20/12 | Clément ; rien si pas de bug | `DisplayRaritySize` = true PROD (Features.luau:1032) ; tailles aussi bancées (a459c) |
| T-318 | CLAUDE_PEUT | Claude, Play DEV (profil de test) sinon Cantin 3 min | Étage et plaques niveaux 5, 8, 13 déjà vus ; reste l'achat du niveau 6 : refusé par la sécurité de Claude avec l'argent du jeu ; DEV = Claude décide seul (Cantin 27/11) via profil test |
| T-321 | A_RETIRER | fusion dans T-418 | Boucles v3 (9/9 jouent) ; T-418 (boucles v2, 88 IDs) juge les mêmes vitesse/saccades |
| T-331 | DEJA_FAIT_20/12 | Clément ; rien si pas de bug | `PadPredict` = true PROD (Features.luau:646) ; banc a472 64 contrôles ; absorbe T-305 |
| T-332 | DEJA_FAIT_20/12 (Q1) | Clément | Vitre de porte en Edit vérifiée (plus de `Glass`) ; contenu de la place PROD du 13/12 ; reste le coup d'œil de près |
| T-353 | A_RETIRER | doublon T-726 + T-791 | « 6 +N/s autour du perso » = T-726 (`TreadmillPopsScatter` true, Features.luau:628) ; son `Train_Gain` coupé et passé (`TreadmillGainSoundOff`, séance 14/12, T-791) ; test de 11/2026 périmé |
| T-354 | DEJA_FAIT_20/12 | Clément ; rien si pas de bug | `EquipBestOrder` = true PROD (Features.luau:653) ; ordre vérifié en Play (fusion104) ; reste « gauche = ta gauche » (évident) |
| T-363 | DEJA_FAIT_20/12 | Clément ; rien si pas de bug | `RarestFloat` = true PROD (Features.luau:1077) ; taille vérifiée en Play ; absorbe T-424 et le flottement |
| T-370 | A_RETIRER | fusion dans T-375 | Bug d'échelle des 37 objets corrigé (a491, fusion107) et bancé ; tailles minimum = T-314 / T-375 |
| T-375 | DEJA_FAIT_20/12 | Clément ; rien si pas de bug | `RaritySizeEverywhere` = true PROD (Features.luau:1072) ; banc a496 39 contrôles + Play f107b ; ajouter : objet porté lisible (T-198) et gros objet qui ne gêne pas la vue |
| T-399 | HUMAIN | Clément, 3 min | Gold v3 posé (v1408) ; bande, éclats, arche, panneau = rendu ; absorbe T-400 et T-504 |
| T-400 | A_RETIRER | fusion dans T-399 | Mêmes effets du tapis Gold en course ; la roue Cardboard « quand livré » : à ne tester que si livrée |
| T-418 | DEJA_FAIT_20/12 (Q1) | Clément ; rien si pas de bug | 88 ID chargées en Edit (4,6 à 5,6 s) ; objets exposés visibles en PROD depuis 13/12 ; absorbe T-321 |
| T-424 | A_RETIRER | fusion dans T-363 | Même socle BEST ITEM (revenu vert + « 1 IN N ») ; T-363 le regarde |
| T-456 | DEJA_FAIT_20/12 | Clément ; rien si pas de bug | `ShopBackPieceOffset` = true PROD (Features.luau:512) ; scintillement sol/mur vu aussi dans T-516 |
| T-462 | HUMAIN | Clément, 2 min | Code poussé le 28/11 (4e9b8edb) ; Diamond tout bleu / Gold tout doré = rendu, jamais vu |
| T-463 | HUMAIN | Clément ou Cantin, 1 min | Éclat ×2,2 posé en v1504 (L-503) ; vu en Play à faire ; absorbe T-468 (même Play, lisible sur téléphone) |
| T-468 | A_RETIRER | fusion dans T-463 | Même Play : « +$X/s » de la pose (GainPop livré v1505, mesuré aux 5 tailles) |
| T-496 | DEJA_FAIT_20/12 | Clément ; rien si pas de bug | `TreadmillCasino` = true PROD (Features.luau:1396) ; modèle validé par Clément (L-539, 28/11) |
| T-504 | A_RETIRER | fusion dans T-399 | Même panneau d'amélioration du tapis Gold ; T-399 le juge |
| T-515 | HUMAIN | Clément, 2 min | `ShopPanelForward` = 6 (PvP.luau:67) ; distance à juger de loin ; absorbe T-278 |
| T-561 | DEJA_FAIT_20/12 | Clément ; rien si pas de bug | `SignAtUpgrade` = true PROD (Features.luau:1424) |
| T-562 | DEJA_FAIT_20/12 | Clément ; rien si pas de bug | `TreadmillLock` = true PROD (Features.luau:1622) ; cercle 6 studs V0 |
| T-564 | DEJA_FAIT_20/12 | Clément ; rien si pas de bug | `BdOutlinesRarest` = true PROD (Features.luau:566) |
| T-621 | HUMAIN | Clément, 5 min (à grouper avec T-704, T-718) | 12 objets pirates : os, boucle 2,4 s, tailles vus en Edit ; reste rendu, boucles et « assez bougé ? » |
| T-633 | DEJA_FAIT_20/12 | Clément ; rien si pas de bug | `AntiTheftTag` = true PROD (Features.luau:1411) ; reste bip/éclat (non codé : Sound/ParticleEmitter sous `Body/FxPoint`) |
| T-665 | DEJA_FAIT_20/12 (Q1) | Clément | 15 contrôles Edit OK ; échelle dans la place PROD du 13/12 ; sinon Clément 2 min |
| T-671 | A_RETIRER | Réserve §1 Défense | `GlassHealthBar` = false/false (Features.luau:1938-1940) ; barre de PV de la vitre rangée dans la Réserve |
| T-704 | HUMAIN | Clément, 5 min (grouper avec T-621, T-718) | objets zones 3, 4, 6 ; tailles, face avant, boucles ; icônes Index : l'Index a été refait (T-871) |
| T-718 | HUMAIN | Clément, 5 min (grouper avec T-704) | objets zone 5 ; boucles soucoupe, alien, planète, trou noir ; icônes dans l'Index refait |
| T-757 | A_RETIRER | zone 7 éteinte | `Zone7` = false et `Zone7Dev` = false (Features.luau:2456-2458) : test injouable ; garder une ligne « zone 7 » dans la Réserve |
| T-295 | DEJA_FAIT_20/12 (Q1) | Clément | hub en jardin, 17/17 chemins vérifiés en Edit ; hub en PROD depuis 13/12 |
| T-307 | A_RETIRER | fusion dans T-325 | « à juger avec T-325 » : même contour bleu nuit ; plus de `SelectionBox` dans `Assets/Boxes` |
| T-325 | DEJA_FAIT_20/12 | Clément ; rien si pas de bug | `BdOutlinesHub` = true PROD (Features.luau:559) ; absorbe T-307, T-383, T-516 |
| T-337 | DEJA_FAIT_20/12 (Q1) | Clément | zones au sol et classements vérifiés en Edit ; hub en PROD |
| T-383 | A_RETIRER | fusion dans T-325 | L-443 (aucun contour dans ta boutique) = mêmes contours `BdOutlinesHub` ; ajouter à T-325 : ta vitre jamais contourée |
| T-390 | DEJA_FAIT_20/12 (Q1) | Clément | `NightCycle` = true (Features.luau:41) ; barricade posée v1334 ; « les vigiles de nuit sont là » est retiré (`NightGuards`/`NightRoutes` false, Réserve §1) |
| T-391 | CLAUDE_PEUT | MCP Studio lecture | Lire les 12 repères `NightPatrol` (Transparency = 1) et chercher des pièces à y ≈ 600 ; vu en Edit le 24/11 ; ronde des vigiles de nuit retirée (Réserve) |
| T-472 | CLAUDE_PEUT | Claude, code d'abord | `Hub.Labels.PawnShop` vaut encore « PAWN SHOP » (Hub.luau:91) ; relance de Clément le 14/12 (L-515) : passer à « SELL » puis grep ; test faux tant que non fait |
| T-516 | A_RETIRER | fusion dans T-325 + T-456 | Contours noirs (T-325) et scintillement (T-456) ; 0 Highlight et z-fighting vus en Edit |
| T-519 | A_RETIRER | Réserve §1 Caisse exclusive | `RobuxCrate` = false PROD (Features.luau:29) ; Cantin 14/12 « le colis exclusif sort pas en prod » ; la ligne dit elle-même « à ne jouer que si elle sort » |
| T-523 | DEJA_FAIT_20/12 (Q1) | Clément | ombres coupées (L-564), 11 vues identiques en Edit ; place PROD du 13/12 |
| T-625 | DEJA_FAIT_20/12 (Q1) | Clément | éclairage « Adapte » (L-652), choix de Clément, posé v1942 ; PROD 13/12 |
| T-640 | DEJA_FAIT_20/12 (Q1) | Clément | zones 2 et 3 retouchées, captures v6/v7 vues par Clément ; PROD 13/12 |
| T-663 | HUMAIN | Clément, 5 min | 95 murs posés vérifiés ; reste le tour à pied ; zones 4 à 6 sans mur au-delà de x 998 (« au portage ») : à faire |
| T-664 | DEJA_FAIT_20/12 (Q1) | Clément | `ZoneGate_3` x 592, vérifié en Edit ; retirer la partie « vigiles de nuit » (Réserve §1) |
| T-669 | DEJA_FAIT_20/12 (Q1) | Clément | navires zone 2 posés le 10/12 et vérifiés dans Studio ; PROD 13/12 |
| T-780 | DEJA_FAIT_20/12 | Clément ; rien si pas de bug | `AdminAbuseThemes` = true PROD (Features.luau:2605) depuis 13/12 ; la fin de la ligne (« Cantin allume en PROD ») est périmée |
| T-781 | HUMAIN | Cantin, 5 min | `NightWallClientSync`, `ArmoredVanSpawnFix` : X false ; fourgon vu en Play 14/12 ; reste le portail de nuit chez un joueur arrivé de nuit (2e client) |
| T-785 | HUMAIN | Cantin + 2e joueur, 10 min | `HeistGreedyFix`, `UnboxFullInventoryGuard` X false ; bancs 73 et 42 ; 2 joueurs obligatoires |
| T-786 | CLAUDE_PEUT | Claude, banc + Play DEV | Bancs a530 (153) et giftzone (56) verts ; reste un profil `BestHeistZone` 1 : réclamer J2 et lire la zone de l'objet ; camion zone 5 trop gros à casser seul. Absorbe T-805 |
| T-787 | HUMAIN | Cantin, 5 min (DEV publié) | `LeaderboardIncomeNow`, `StowSaveNow` X false ; sauvegarde = test humain avant PROD (CLAUDE.md) ; banc l6record, stowsave 55 |
| T-788 | CLAUDE_PEUT | Claude pour `LuckRushEffect` ; reste DEJA_FAIT_20/12 | `AdminEventGuards`/`Cleanup`/`DenyLogThrottle`/`FeatureLog` = true PROD (Features.luau:2733, 2898, 2787, 2794) ; `LuckRushEffect` X false : banc evdecisions 69 + `LiveEventShelfLuck` = 3 vu 14/12 ; texte du fourgon = créneau horaire non lançable à la main |
| T-789 | A_RETIRER | fusion dans T-813 | `TutorialStep7Guide`, `StoreClosedSkip`, `DefendAllowed` : tuto à rejouer en entier avec T-813 (compte neuf) |
| T-790 | HUMAIN | Cantin, 8 min (2 joueurs, compte hors groupe) | 6 interrupteurs X false ; bancs verts ; séance 14/12 : compte hors groupe, batte d'un autre, Index zone 1 finie impossibles seul |
| T-792 | CLAUDE_PEUT | Claude, Play DEV 5 min (MonetizationTest) | points 1 et 2 passés le 14/12 ; point 3 (`PaidEffectKept`, 3 flags à false puis ×16 Cash, VIP, ×64 Speed) même méthode ; banc achatsdecisions 121 |
| T-794 | HUMAIN | Cantin, 10 min | `CarryNeverLost` X false ; inventaire/sauvegarde ; banc 118 ; relecture profonde conseillée avant PROD |
| T-795 | CLAUDE_PEUT | Claude, Play DEV 3 min | téléportation sous y = -35 avec `AntiCheatStrict`, lire la ligne « chute de » ; banc l828 17 contrôles ; zone 2/camion/étage/tuto à marcher (Cantin 2 min) |
| T-796 | QUESTION | Clément (une phrase) | `CollectCashFlyOff` : doute dans la ligne sur quel « +$X » Clément voulait retirer |
| T-797 | HUMAIN | Cantin, 2 min | `WheelRewardsCloseOnLeave` X false ; banc l843ferme 41 ; marge 2 studs à marcher |
| T-798 | HUMAIN | Cantin, 3 min (compte du vrai groupe) | `GroupGiftItem` X false ; banc l860 37 ; manque le vrai groupe et l'écran de Clément (maquettes v9) |
| T-799 | HUMAIN | Cantin + 2e joueur, 10 min | `ShopLockNoReentry` X false ; banc l823 70 ; ressenti physique (`ReturnSlack` 0,5) ; absorbe T-571 (déjà fusionné) |
| T-800 | HUMAIN | Clément, 3 min (téléphone) | `FeedbackKind` X false ; bancs l858/feedback ; client sans banc ; PROD : mailbox absentes de la map PROD |
| T-801 | HUMAIN | Clément, 5 min (PC + téléphone) | `EventPillsV4` X false ; banc l851 64 ; rendu, police, couleurs V0 |
| T-802 | HUMAIN | Cantin (achat réel) + Clément (rendu), 5 min | `OffersUnderDisplay` X false ; banc hudoffres 24 ; vrai achat = argent ; absorbe T-269, T-348 |
| T-803 | HUMAIN | Cantin, 5 min | `TreadmillZoneEnter` X false ; première minute du joueur : test humain avant PROD ; banc l825 108 |
| T-804 | HUMAIN | Clément, 5 min (PC + téléphone) | `UnboxCinemaV2` X false ; banc 54 ; peut être remplacé par `UnboxCinemaV22` (agent v22b en cours, passation 15/12) : attendre sa fusion |
| T-805 | A_RETIRER | fusion dans T-786 | même règle de zone des cadeaux (`GiftZoneVanWeekly`) ; banc giftzone étendu 453f9cb2 ; à allumer en PROD après T-786 (passation 15/12) |
| T-806 | DEJA_FAIT_20/12 | Cantin ; rien si pas de bug | `AdminPanelV5` = true PROD (Features.luau:3068) depuis 13/12 ; banc adminv5 170 ; écran refait par T-860 / T-872 |
| T-807 | CLAUDE_PEUT | MCP Studio lecture + log | Lire que `PlotDoor.NameSign` est absent des 6 parcelles et de `Assets/Plots/PLOT_Shop` dans le DEV ; banc l858sign 31 ; PROD intacte |
| T-808 | HUMAIN | Clément 3 min (rendu, son, téléphone) | `InventoryFullAlert` X false ; banc l842 113 |
| T-809 | A_RETIRER | fusion dans T-813 | même parcours du tuto (compte neuf) ; 20 bancs du tuto verts |
| T-810 | HUMAIN | Cantin, 1 min | `StoreInfoFar` X false ; FAR_FACTOR = 2 ; « assez loin ? » = jugement |
| T-811 | HUMAIN | Cantin, 10 min | `DecorNoCollide` X false ; poursuite en zones 1, 3, 5 ; ressenti |
| T-812 | CLAUDE_PEUT | Claude, Play DEV profil remis au tuto | `workspace:SetAttribute("NightSkipTo","Night 20")` ; banc tutonight 127 passe par le vrai chemin du colis |
| T-813 | HUMAIN | Cantin 5 min au tactile + Clément (rendu) | tuto v4 : `TutorialV4` etc. X false ; banc tutov4 273 ; absorbe T-789, T-809 ; compte neuf |

## QUESTION
- Q1 (Cantin) : la règle des 7 jours s'applique-t-elle aussi au CONTENU de la place PROD (map, modèles, lumière, hub, zones 1 à 3, échelle, navires), pas seulement aux interrupteurs ? Recommandation : oui, tout ce qui est dans la place PROD du 13/12 sans bug signalé passe le 20/12 (12 tests (Q1) : T-111, T-332, T-418, T-665, T-295, T-337, T-390, T-523, T-625, T-640, T-664, T-669). Sinon Clément doit les jouer (environ 25 min au total).
- Q2 (Clément) : T-796, le « gros +$X qui vole vers le compteur » à retirer, est-ce l'encaissement d'une plaque (déjà retiré par `CollectCashFlyOff`), le « +$X/s » de la pose (`IncomeFly`) ou les billets de récompense (`billFly`) ? Recommandation : lui demander une vidéo courte ou la phrase.
- Q3 (Cantin) : T-757 (zone 7) est retiré car `Zone7` est éteinte (Features.luau:2456) et la zone 7 n'est pas dans la Réserve ; faut-il l'y ajouter pour ne pas perdre ses 12 objets ? Recommandation : oui, une ligne dans la Réserve §1 avec T-757 comme test à rejouer.
- Q4 (Cantin) : T-804 (ouverture v2 lot A) sera remplacé si `UnboxCinemaV22` (agent v22b en cours) est fusionné ; attendre V22 et retirer T-804 à ce moment-là ? Recommandation : oui.

---

## Paquet 05

### Tri paquet 05 (85 tests, main 304c0c68, lecture seule)

Constats de base :
- Aucun test du paquet n'a de preuve « passé par un humain » après sa création : les T-814 à T-878 datent des 14 et 15/12, tous `X = false` / `XDev = true` (Features.luau, lignes 3169 à 3849), sauf `AdminL880` (true en PROD).
- La règle des 7 jours (CLAUDE.md, 25bf1187) ne rend personne DEJA_FAIT aujourd'hui : PROD publique le 11/12 (flags du profil V1 allumés par 4272a15a), PROD du 13/12 (publications.md : panneau Admin v5/v6). Premières échéances : **18/12** pour HeistTension, HeistNoTimer, StealMusic, TreadmillRhythm, SafeLineFlash, ServerWinSound, PlayerTitles, HeistUiSafeHide (tous true en PROD) ; **20/12** pour AdminL880, AdminLogTab, AdminMailTab, AdminSwitchesTab.
- Séance de Claude du 14/12 (`agents/fix-1412/seance-1412-resultats.md`) : ne couvre aucun test de ce paquet (elle couvre T-759 à T-793).
- « Play de Claude » (catégorie CLAUDE_PEUT) = Play Studio DEV comme la séance du 14/12, avec l'accord de Cantin.

| T- | catégorie | qui / quoi | preuve |
| --- | --- | --- | --- |
| T-814 | HUMAIN | Cantin, 3 min : colis depuis les récompenses, plus de voile noir (daily puis temps de jeu). Banc `veilmask` vert. | `VeilMaskFix` false/true (Features:3185) ; bug de Cantin du 14/12 |
| T-815 | HUMAIN | Cantin, 5 min, compte en tuto : le vigile ne t'attrape pas, tient ~10 studs. Banc tutoguard vert. | `TutorialGuardNoCatch` (3178) |
| T-816 | HUMAIN | Cantin, 10 min, profil neuf : zone 2 facile (panneaux, casse 6,5 s, fuite). Bancs zone2easy + simulateur verts. À jouer dans le même passage que T-857. | `Zone2Easy` (3169) |
| T-818 | HUMAIN | Clément, 3 min : rendu pluie de trèfles, annonces empilées, GIVE sans Potion. Banc l880 vert. Part PROD : `AdminL880` true depuis le 13/12, règle des 7 jours atteinte le 20/12. | `AdminL880` true/true (3205) ; publications.md 13/12 |
| T-820 | HUMAIN | Cantin, compte hors groupe, 10 min. Dépend de `LikePopup` posée par Clément. Absorbe T-838. À faire dans le même passage que T-853. | `FreeGiftSteps` (3223) ; L-884 |
| T-821 | HUMAIN | Clément, 3 min : coche `ClaimedBadge`, `OBJ3D_Z5_SoucoupeVolante`, `OBJ3D_Z3_RenneDore`. Noms déjà relus par MCP. | `RewardsIcons` (3231) |
| T-823 | HUMAIN | Cantin 2 min (barre juste au-dessus de la tête, `HeadLift` 3 studs) puis Clément 1 min (barre devant les noms, `AlwaysOnTop`). Cantin a déjà validé le reste le 14/12 (« tout est bon sauf la hauteur »). | commits 88204fbd, 90d94ed1 ; `WindowHPOnGlass` (3251) |
| T-824 | HUMAIN | Cantin, 2 min : décompte « NEXT ZONE IN Ns » (admin « Van »). Rendu du texte : Clément. À faire avec T-834 (même Van). | `VanCountdown` (3274) |
| T-825 | HUMAIN | Cantin, 1 min : panneaux au sol dans le couloir. Reprend T-752 (déjà fusionné ce matin). | `StoreReqSignGround` (3264) ; tests-retires.md ligne 7 |
| T-826 | CLAUDE_PEUT | Play Studio DEV : `MonetizationTest` StarterPack puis Speed10, puis 1 min de tapis, lire les logs. Même méthode que T-783 (2) de la séance du 14/12. 92 contrôles de banc et relecture profonde déjà faits. | séance 14/12 (T-783 joué ainsi) ; `StarterPackToolCheck`, `SpeedAddSafe` (3281, 3289) |
| T-827 | HUMAIN | Cantin, 5 min : ruée du vigile à gros Speed (zone 2 puis 3). **Bug aussi en PROD** (`ChaseSprintRestore` false en PROD, 3305) : à rallumer dès que c'est joué. | Features:3305 ; ligne du test |
| T-828 | HUMAIN | Cantin, 10 min : couloir court (poursuite ~20 studs, camion zone 1, foule). | `ShortCorridor` (3297) ; L-873 |
| T-829 | HUMAIN | Cantin, 1 min : survol BUY ×10, le bouton ne saute plus. À faire avec T-842. | `CrateHoverPlaced` (3269) |
| T-831 | HUMAIN | Cantin, 2 min : onglet LOG (jeu DEV en ligne). Part PROD : `AdminLogTab` true depuis le 13/12, 7 jours le 20/12. À jouer dans la séance admin avec T-872. | publications.md 13/12 |
| T-832 | A_RETIRER | Doublon de T-878 (partie DEV : message boîte aux lettres, 30 s, onglet MAIL). Fusionner dans T-878 en ajoutant « un appui sur un jour d'avant change la liste ». | T-878 ligne DEV ; banc adminv6 |
| T-833 | HUMAIN | Cantin, 10 min, deux serveurs : SWITCHES (GuardScale, ALL SERVERS). Même séance que T-860 et T-867. | banc adminv6 (W) ; `AdminSwitchesTab` true en PROD depuis le 13/12 |
| T-834 | HUMAIN | Cantin, 5 min : trajet du fourgon jusqu'à la zone 6 et vitesse 8,2 studs/s (question de réglage). | `VanRouteEnd` (3355) ; banc fourgon1412 |
| T-835 | HUMAIN | Cantin 5 min (jauge en centièmes, message TOO WEAK) + Clément (rendu du message). | `VanGaugeDecimals`, `VanTooWeak` (3361, 3368) |
| T-836 | HUMAIN | Cantin, 3 min : invite « Send feedback » sur la boîte après Play neuf. Si OK, `FeedbackPromptStreaming` true en PROD (3376 : false). | banc l805 rouge sur base, vert après |
| T-837 | HUMAIN | Clément, 3 min : BEST unique par onglet, `BestOutline` à confirmer. Dépend de la pose d'`UI_Upgrades` v4. | `UpgradesBestTag` (3384) ; banc l801b |
| T-838 | A_RETIRER | Doublon de T-820 (étape FAVORITE de Free Gift). Fusionner dans T-820 en ajoutant « si la fenêtre native échoue, l'étape se coche toute seule ». | `FavoriteNativeOnly` (3391) ; banc l884 |
| T-839 | HUMAIN | Clément, 3 min, PC : casse de la Fortune Vault (`FortuneTest` = "Open" en Studio). Dépend de la pose de son modèle v3. | banc l796v3 ; ligne du test |
| T-840 | A_RETIRER | Remplacé par T-875 pour les colis de rayon : `beginV22` (RevealController.luau:2724) passe avant `beginChest` (:2728), donc la v5 ne joue plus sur un rayon en DEV. Le rendu v5 reste à juger sur caisse exclusive, colis du camion et colis offert (T-841, T-842). | RevealController.luau:2724-2728 ; Features:3402-3412, 3819 |
| T-841 | HUMAIN | Cantin, 10 min, PC et téléphone : durée et ressenti de l'ouverture v5, à réduire à la caisse exclusive, au colis du camion et au colis offert (le rayon est jugé dans T-875). | idem T-840 |
| T-842 | HUMAIN | Cantin, 3 min : lot ×3 puis ×10 de la caisse exclusive. Banc l894 (vrai MonetizationService) vert. | L-894 ; `UnboxChestV5` |
| T-843 | HUMAIN | Clément + un 2e joueur, 10 min : bandeau « HIT THEM! » et bloc POLICE. Banc l898 vert. | `TheftAlertV4` (3430) |
| T-844 | HUMAIN | Cantin, 3 min, PC puis téléphone : annonce de 70 signes. Avec `AdminF2R` en DEV, l'ANNONCE du nouvel écran ne fait rien tant que Clément ne l'a pas posée (L-918) : à jouer sur l'ancien panneau. | `AdminAnnounceBig` (3437) ; T-872 |
| T-845 | HUMAIN | Clément, 3 min : pilule « I LIKED IT », croix, titres « ITEM RARITY » / « BOX ON SHELF ». Reprend T-637. | tests-retires.md |
| T-846 | CLAUDE_PEUT | Play Studio DEV : `FortuneOpen`, ouvrir les 6 caisses, lire raretés (2 Secrets, 2 Légendaires, 2 Épiques) et durée 0,6 s dans les logs, puis refaire avec un boost de luck. Banc fvloot (480 caisses) déjà vert. | `FortuneVaultLootMix` (3464) |
| T-847 | A_RETIRER | Doublon de T-857 point 8 (second vol guidé, colis ×10 LUCK). La chance 6,9 % contre 2,7 % ne se constate pas à l'œil : couverte par le banc l882. Ajouter à T-857 « 1er colis = Jelly Double-Decker, colis suivant à chance normale ». La sauvegarde sera couverte par T-857. | `TutorialSecondBoxLuck` (3457) ; banc l882 |
| T-848 | HUMAIN | Cantin + 2e joueur, 5 min : bouton au sol du verrou. Dépend de la pose de `LockButton` par Clément. Séance « verrou » avec T-859 et T-877. | `ShopLockFloorButton` (3472) |
| T-849 | CLAUDE_PEUT | Play Studio DEV : `BuySkill` Lock niveau 1 puis 2, lire le verrou (35 puis 40 s) et la tuile +5s. Méthode de T-764 (séance 14/12). Banc lockplus5 déjà vert. | `LockPlusFive` (3478) ; séance 14/12 T-764 |
| T-850 | HUMAIN | Cantin + 2e joueur, 10 min : bulle ×7 payante (produit créé le 15/12), maintien de 2 s pour voler chez l'autre. Bancs bulle7 verts. | `BubbleSevenPaid`, `StealHoldLonger` (3486, 3493) |
| T-851 | HUMAIN | Cantin, 5 min : attrapé hors du magasin, l'objet reste au sol. Banc clement1412. | `GuardDropForever` (3501) |
| T-852 | A_RETIRER | Doublon : la vitrine de zone 1 à 5 PV est vue en passant dans T-857 (1) et T-816. Ajouter à T-857 « barre et texte 5, cassée en 3 à 5 coups ». Banc clement1412 + zone2easy. | `Zone1WindowHP5` (3507) ; commit c594feca |
| T-853 | HUMAIN | Cantin, 10 min d'attente, compte hors groupe : page Free Gift qui s'ouvre seule. Même compte que T-820. | `FreeGiftAutoOpen` (3515) |
| T-854 | HUMAIN | Cantin + 2e joueur, 10 min : likes de boutique, sauvegarde (PROD seulement après ce test). Banc likes (48) + relecture profonde. | `ShopLikes` (3524) |
| T-855 | HUMAIN | Cantin, 5 min, PC puis téléphone : clic pour poser l'objet. Banc clicpose (57). | `ClickToPlace` (3533) |
| T-856 | HUMAIN | Cantin + 2e joueur, 10 min : vitrine PNJ qui se régénère, jamais coincé. Banc vitrepnj (103) + 17 bancs voisins. | `NpcWindowRegen` (3545) |
| T-857 | HUMAIN | Cantin, 15 min, compte neuf, PC (2 tailles) puis téléphone : tuto v5. Absorbe T-847 et T-852. Même passage que T-816 et T-865 (Clément). | `TutorialV5`, `PlaceIncomeFlyOff` (3559, 3565) ; banc tutov5 (130) |
| T-858 | HUMAIN | Cantin, 2 min : UN vrai achat par la fenêtre Roblox (produits créés, tout le reste joué par Claude le 15/12). Le « Raté » sur les en-têtes des cartes est corrigé : 6eec0b00, mergé dans main (rapport boutique-entetes-rapport.md, « FAIT AVEC RÉSERVES »). La boutique v26 est arrivée depuis (304c0c68) : à regarder en passant. Achats : PROD seulement après ce test. | ligne du test ; `git merge-base` : 6eec0b00 est dans main |
| T-859 | HUMAIN | Cantin + 2e joueur, 5 min : Long Lock avec le pass FastOpen, relance à la main. Séance verrou (T-848, T-877). Banc longlock (122). | `LongLockFactor`, `LockNoGap` (3580, 3587) |
| T-860 | HUMAIN | Cantin, deux serveurs, 10 min, dépend de l'écran de Clément. Séance admin avec T-833, T-867, T-872. Banc admin1412 (605). | `AdminEventsTab` etc. (3609) |
| T-861 | CLAUDE_PEUT | Reste seulement « icônes des événements (Clément) » : vérifier par MCP (lecture seule) que les icônes SPEED, WEAK GLASS, TRUCKS, ITEM RAIN existent dans l'écran des pastilles du DEV. Les pastilles de boost ont déjà été jouées par Claude le 15/12 (c61659d4). | ligne du test ; commit c61659d4 |
| T-862 | HUMAIN | Cantin 5 min, puis Clément pour le rendu : bandeau Next Zone et BUY. Banc bandeaux (70). | `NextZoneTreadmillOnly`, `UnlockBannerAction` (3669, 3679) |
| T-863 | HUMAIN | Cantin, 10 min : récompenses (vitesse, Dragon Egg, READY!). Argent : PROD seulement après ce test. `UI_Rewards` F2R posé le 15/12 (d8920d17). | `RewardCashSpeed`, `DailyDragonEgg` (3641, 3648) |
| T-864 | HUMAIN | Clément au casque, 2 min : plus de `Cash_Collect` à chaque rentrée passive. Banc sons1412. | `PassiveIncomeSilent` (3572) |
| T-865 | HUMAIN | Clément, 10 min, téléphone puis PC : chevrons, rectangles, ADMIN caché. Reprend T-716. Même passage que T-857. | `TutorialV5Fix` (3738) ; tests-retires.md ligne 73 |
| T-866 | HUMAIN | Clément, 5 min de rendu des barres. Les points de structure de L-900 (`GridLarge`/`GridWide` sans cartes d'exemple, `BalanceBox.BalanceLabel`) se lisent par MCP si on veut les sortir. | `BarsHpStyle` (3716) ; banc ui1412 (125) |
| T-867 | HUMAIN | Cantin, deux comptes, 15 min : sondages et titres. Sauvegarde : PROD seulement après ce test. Séance admin. | `AdminPollsTab` (3745) ; banc adminv6b (100) |
| T-868 | HUMAIN | Cantin, téléphone, 10 min. Le DEV n'est sans doute pas éligible aux pubs (la carte peut ne jamais apparaître) ; le pre-roll ne se voit que sur téléphone avec une pub de chargement. | `TreadmillAd` (3761) ; banc l911 (170) |
| T-869 | HUMAIN | Cantin, 10 min, PC puis téléphone : crochetage avant l'ouverture, vitesse de l'aiguille et taille de l'arc à juger. Bancs crochetage (439) et l749. | `LockpickOnOpen` (2027, 2032) |
| T-870 | HUMAIN | Clément (rendu) puis Cantin, 5 min : couleurs des bulles payantes. Banc l914 (28). | `BubblePaidTints` (3775) |
| T-871 | HUMAIN | Cantin puis Clément, 10 min : nouvel Index F2R. Banc indexf2r (117). | `IndexF2R` (3782) |
| T-872 | HUMAIN | Cantin, 15 min : nouvel écran Admin F2R, onglet par onglet. Séance admin avec T-831, T-833, T-860, T-867. Banc adminf2r (150). | `AdminF2R` (3790) |
| T-873 | HUMAIN | Cantin, PC, 5 min : musique de tension (0,6 s et 0,5 s) et bulles du vigile. Banc fidelitechase (45). | `ProtoFidelityChase` (3798) |
| T-874 | HUMAIN | Clément (rendu) puis Cantin, 10 min : fidélité de l'interface (onglets, curseur ×1,35, cascade hors ligne…). Banc fideliteui (95). | `ProtoFidelityUi` (3809) |
| T-875 | HUMAIN | Clément (ses films) puis Cantin, 15 min, PC puis téléphone : cinématique v22b. Absorbe T-840 pour les colis de rayon. Banc cinemav22 (1 875 vérifications). | `UnboxCinemaV22` (3819) ; RevealController.luau:2724 |
| T-876 | HUMAIN | Clément, 10 min, PC puis téléphone : effets du monde (badge antivol, paillettes, tapis Gold). Question L-922 point 9. Banc fidelitemonde (72). | `ProtoFidelityWorld` (3829) |
| T-877 | HUMAIN | Cantin, 10 min, PC puis téléphone avec latence : verrou à la porte. Séance verrou. Banc lockshoprange (43). | `LockShopServerRange` (3836) |
| T-878 | HUMAIN | Cantin, 2 min en DEV (message boîte, MAIL « Anonymous ») ; absorbe T-832. La partie PROD (journal admin, ligne LOG « a player ») attend l'accord de Cantin et l'interrupteur ConfigService. Banc rtbf (53). | `RtbfKeysFix` (3847) |
| T-189 | QUESTION | Écoute du sound design, test fourre-tout du 17/11 (T-207 à T-209 inclus) : voir la question 1. Seul Clément peut juger. | L-229, L-235 ; tri-tests.md ligne 534 (« garder », sans preuve) |
| T-271 | A_RETIRER | Son de fin d'ouverture : l'ouverture est refaite en v5 et v22b (T-875 juge les sons de la cinématique). Le test jugeait le `Land` de l'ancienne ouverture, encore présente en PROD mais en cours de remplacement. | RevealController.luau:2724-2728 ; T-875 |
| T-333 | HUMAIN | Clément, 3 min, PC : sons du mode Lego (clic de chaque pièce, `Unlock`). Code toujours là (`ShopBuildController.luau`, `Config/ShopBuild.luau`). | grep src |
| T-344 | HUMAIN | Clément, 5 min, casque : trailer. Le tri de ce matin propose le trailer actuel v7 au lieu de v4 (tri-tests.md ligne 538, simplification non appliquée). | tri-tests.md |
| T-404 | HUMAIN | Clément, 3 min : coup sonore avec « RUN! » et grands moments plus forts. Le point « tics de l'ouverture » est à juger dans T-875 (nouvelle ouverture). | L-464 ; T-875 |
| T-426 | HUMAIN | Clément, 3 min, PC et téléphone : sons du curseur des réglages. À jouer avec T-874 (qui change le curseur : rond ×1,35). | L-432 ; `ProtoFidelityUi` |
| T-666 | HUMAIN | Clément, 3 min, casque : pops des bulles, peau de banane. Flag `TreadmillRhythm` true en PROD depuis le 11/12 : règle des 7 jours le 18/12. Point 3 (« tics légers pendant l'effet ») à revoir à cause de la question 2. | `TreadmillRhythm` true/true (606) ; L-703, L-704 |
| T-713 | QUESTION | Clément : tic du tapis « environ 3 par seconde » : voir la question 2. | L-809 ; `TreadmillGainSoundOff` true (2555) ; séance 14/12 T-791 |
| T-303 | HUMAIN | Clément, 5 min, PC et téléphone : chevrons jaunes, « RUN! », flash. Absorbe T-480 (HUD vidé). `HeistTension` et `HeistNoTimer` true en PROD depuis le 11/12 : règle des 7 jours le 18/12, retirable si rien n'est signalé. | Features:581, 1776 ; commit 4272a15a |
| T-327 | A_RETIRER | Bande jaune à « RUN! » vue le 25/11 sur l'ouverture d'alors. Cette ouverture est refaite (v5, v22b : caméra, caisse, scène). Fusionner dans T-875 : « pas de bande jaune au moment de RUN! ». Sinon, pièce `Shelf_*_Price*` à regarder dans Studio. | L-360 ; RevealController ; T-875 |
| T-405 | HUMAIN | Clément, 1 min : flash de la ligne safe. `SafeLineFlash` true en PROD (688) : règle des 7 jours le 18/12. | Features:688 |
| T-431 | HUMAIN | Clément, 1 min : feux d'artifice plus bas. | L-482, v1334 |
| T-438 | HUMAIN | Clément, 3 min, PC et téléphone : carte ITEM SECURED avec icône, `BB_Gain` du tapis. À faire avec T-449. Le label `Weight` « 85 KG » (lot 3) est à revérifier. | a507 ; T-449 |
| T-449 | HUMAIN | Clément (Légendaire, Mythique, téléphone, deux serveurs) + Cantin (rejouer la banane du 28/11, corrigée par a534/877dafc4). 5 min. Fusions déjà faites de T-423 et T-467. | tests-retires.md lignes 83 et 85 |
| T-480 | A_RETIRER | Fusionner dans T-303 : « dès que tu tiens l'objet, HUD vidé sauf `UI_Chase` » couvre la colonne de boutons et l'argent qui s'effacent. Aucun interrupteur propre à L-525 dans `src`. | T-303 ; grep src L-525 |
| T-176 | HUMAIN | Clément et Cantin, 5 min : objet énorme sur la tête (translucide chez le porteur, plein chez l'autre). | a220 |
| T-334 | HUMAIN | Clément et Cantin, 10 min : musique du vol. (a) se joue seul, (b) à deux. `StealMusic` true en PROD depuis le 11/12 : règle des 7 jours le 18/12. | `StealMusic` true/true (587) |
| T-380 | A_RETIRER | L'AFK qui s'endort n'est pas codé : aucun contrôleur AFK ni `FX_AfkZzz` dans `src` (seule mention : Config/Boosts.luau:88, « prototype hors du jeu »). La ligne dit elle-même « Reste : le code ». À remettre le jour où L-439 est codée. | grep src ; L-439 |
| T-385 | HUMAIN | Clément et Cantin, 5 min : titres (`PlayerTitles` true en PROD, 7 jours le 18/12) et effet Diamond. Peut fusionner avec T-706 (titres, autre paquet). | Features:2324 |
| T-395 | HUMAIN | Clément et Cantin, 5 min : son de victoire du serveur. `ServerWinSound` true en PROD (1315) : règle des 7 jours le 18/12. | Features:1315 |
| T-410 | A_RETIRER | Casse du magasin par l'objet géant : seul le plafond (`Ceiling_Crash`) existe ; devanture déchiquetée, ouvriers et pancarte UNDER CONSTRUCTION absents de `src`. Test prématuré, la demande reste L-470 / L-471. | grep src (aucun Worker ni UNDER CONSTRUCTION) |
| T-450 | HUMAIN | Clément + 2e joueur, 5 min : billets, éclat blanc 2 fois plus grand (L-503), $/s de l'autre joueur. Cantin a validé billets et pose le 28/11. | L-447, L-503 ; tri 534-558 |
| T-710 | HUMAIN | Clément, 10 min : retours du 11/12 (L-755). Le point 1 (« 1 IN N » qui monte) est refait par les ouvertures v5 et v22b : à juger dans T-875. Restent 2, 3 et 4. | L-755 |
| T-747 | HUMAIN | Cantin, 10 min, DEV ou PROD : quitter/revenir (inventaire), rentrer chez un autre joueur, prix des armes (Config/Economy.luau:140 monte avec la puissance), « x2 SPEED ». Cadeaux 20 et 60 min : déjà réglés par T-770 (séance 14/12 : 15 min = « Zone box », 1 h = « Flying Saucer »). | L-770 ; séance 14/12 |

## Décompte
- HUMAIN : 69
- A_RETIRER : 10 (T-832, T-838, T-840, T-847, T-852, T-271, T-327, T-480, T-380, T-410)
- CLAUDE_PEUT : 4 (T-826, T-846, T-849, T-861)
- QUESTION : 2 (T-189, T-713)
- DEJA_FAIT : 0

## Retraits probables au 18/12 et 20/12 (règle des 7 jours, si rien n'est signalé)
- 18/12 : T-303 (HeistTension, HeistNoTimer), T-334 (StealMusic), T-385 (PlayerTitles, titres seulement), T-395 (ServerWinSound), T-405 (SafeLineFlash), T-666 (TreadmillRhythm).
- 20/12 : la part PROD de T-818 (AdminL880), T-831 (AdminLogTab), T-833 (AdminSwitchesTab).

## Séances de regroupement conseillées
- Compte neuf : T-816, T-857 (absorbe T-847 et T-852), T-865 (Clément).
- Compte hors groupe : T-820 (absorbe T-838), T-853.
- Verrou à deux : T-848, T-859, T-877.
- Admin à deux serveurs : T-831, T-833, T-860, T-867, T-872.
- Fourgon : T-824, T-834, T-835.
- Boutique Robux : T-829, T-842, T-858.

## QUESTION
1. **T-189** (sound design, test fourre-tout du 17/11 couvrant 42 sons) : Clément a-t-il déjà écouté les sons en jeu depuis, ou fait-on retirer ce test et rouvrir des tests par son quand il juge un son précis ? Recommandation : le retirer (la PROD publique tourne avec ces sons depuis le 11/12, aucun retour signalé dans la liaison), et l'écoute reste couverte par T-404, T-426, T-666, T-864, T-873 et T-875.
2. **T-713** (et point 3 de T-666) : le tic du tapis « environ 3 par seconde » existe-t-il encore ? L-809 (12/12) a retiré le son `Train_Gain` des gains du tapis (`TreadmillGainSoundOff` true, y compris en PROD) et Claude a mesuré le 14/12 « 10 s de tapis, aucun son joué » (T-791). Recommandation : retirer T-713 et ne garder dans T-666 que les pops de bulles et la peau de banane, sauf si Clément confirme qu'un tic faible du ×4/×2 doit rester.
3. (Pour mémoire, pas bloquant) T-380 et T-410 : retirer de la liste jusqu'à ce que L-439 (AFK) et L-470/L-471 (devanture, ouvriers) soient codés ? Recommandation : oui.
