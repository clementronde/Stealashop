# Commit de sortie : lot 1 allumé en PROD (branche `sortie/lot1`, 09/12)

Pour Cantin. Branche **non fusionnée** : elle se fusionne le jour de la sortie, **après** les tests humains de la liste
ci-dessous (règle C2). Base : main `79a947a7`. Commit du code : `4f55044f` (seul `src/shared/Config/Features.luau` change).

Sources : décision de Cantin du 08/12 (`RobuxShop` et `EconomyBT` dans le fichier, passation section 0) ;
`docs/claude/plan-de-sortie.md` 5.2 et 5.3 (lot 1, 20 fonctions) ; `Config/LaunchProfile` (profil `V1Candidate`).

## 1. Ce que le commit allume (20 interrupteurs PROD, `X = false` → `X = true`)

Les variantes `…Dev` ne changent pas (le DEV lisait déjà ces fonctions allumées). Les commentaires du fichier, qui disent
encore « Interrupteur PROD : false », sont gardés tels quels. Fichier toujours en CRLF.
`perl tools/ironix/profil-lancement.pl --verifier` : profil à jour (150 allumées, 45 éteintes, 29 sans choix, 12 hors
tableau, 34 décisions ouvertes, empreinte `d59169e5` inchangée) ; les 20 sont toutes dans `On` du profil.

| Système | Interrupteur | Tests humains à passer avant la fusion |
| --- | --- | --- |
| Boutique Robux | `RobuxShop` | T-360 (à mettre à jour : la boutique s'ouvre par la clé `Feature_RobuxShop` du DEV), T-407, T-319, T-348 |
| Économie | `EconomyBT` | T-241, T-243, T-054 (les trois à mettre à jour), T-539, T-605 |
| Chance | `LuckModelV2` | T-366, T-356 |
| Chance | `LuckAdditive` | T-442 |
| Poids et revenu | `WeightIncomeV2` | T-442, T-384, T-373, T-441 |
| Poids et revenu | `WeightTail` | T-493 |
| Poids et revenu | `HugeWeightSize` | T-521, T-505 |
| Catalogue | `ItemsV3` | T-321 |
| Catalogue | `WeaponsV2` | T-539, T-589 |
| Catalogue | `TreadmillCasino` | T-496 |
| Colis | `ZoneBoxEverywhere` | T-362 (à mettre à jour), T-538 |
| Renaissance | `RebirthBT` | T-605, T-364 (à mettre à jour) |
| Renaissance | `RebirthKeepAll` | T-605, T-549 (à mettre à jour) |
| Renaissance, cadeaux | `HeistZoneReference` | T-551, T-605 |
| Récompenses | `RewardsV2` | T-551, T-549 |
| Récompenses | `RewardsRealGain` | T-520 |
| Récompenses | `GiftPreview` | T-551 |
| Arbre | `SkillOfflineTime` | T-444, T-356 |
| Arbre | `SkillBoxLuck` | T-356 |
| Tutoriel | `TutorialV2` | T-569 (à mettre à jour) |

Tous ces T- sont encore ouverts dans la liaison au 09/12. Les séances E (profil neuf, économie), D (colis, luck, poids)
et F (boutique Robux) de `docs/claude/tri-tests-2026-12-08.md` les couvrent presque tous.
**Retiré du lot 1 du plan** : `WeightAllBoxes`, encore en décision ouverte (question 3 du plan, après T-606) ; il se lit
à chaud et s'allume par clé. Renaissance : les quatre (`EconomyBT`, `RebirthBT`, `HeistZoneReference`, `RebirthKeepAll`)
sont bien allumés ensemble. Un test raté = son interrupteur revient à `false` sur la branche avant la fusion
(attention aux chaînes : sans `EconomyBT`, les trois autres de la renaissance tombent aussi).

**Pas dans ce commit, à trancher** : `BigMoneySafe` (argent au-delà de 2^53, T-636) et `ShutdownCashSafe` (argent des
plaques gardé à l'arrêt) sont hors tableau, éteints en PROD. Ce sont des correctifs de l'argent : V0 les ajouter au
commit après T-636, car l'économie de la table 2 monte bien plus haut que 2^53.

## 2. Bancs sur ce commit (09/12)

Bancs qui lisent l'environnement PROD (`.lancements-bancs/20261209-193449-4f55044f`) : 3 verts (a296, a483, a506),
9 rouges, 1 erreur du lanceur. Sur main `79a947a7` (`20261209-193620-79a947a7`) : seuls a486 (10 échecs de « modules » :
Zones et Balance « = avant a486 ») et a596 (correctif perl sur `GuardService`, T7) étaient déjà rouges.
Les rouges nouveaux viennent tous **des bancs**, qui décrivent la PROD d'avant le lot 1, pas d'un défaut du jeu :

- prodmode (30 échecs) : attend la table 1, le catalogue v2, l'argent et les objets d'un vieux profil inchangés. Avec le
  lot 1, la PROD tourne en table 2 et catalogue v3, et un vieux profil est **converti** (argent ×, objets renommés en v3) :
  c'est le point A9 de `2026-12-09_manques-sortie.md`, à prouver sur des profils synthétiques avant la publication ;
- v1cand (11), a485 (22 dans « serveur off »), a515 (5), a598 (6) : attendent `RobuxShop`, `EconomyBT`, `SkillOfflineTime`,
  `GiftPreview`… éteints en PROD (achats accordés au lieu d'être gardés pour plus tard : normal, la boutique est ouverte) ;
- l617, chancesvue, v1cand (scénario hud) : s'arrêtent, car ils remplacent le texte `RobuxShop = false,` dans le fichier ;
- a467 (1) : Door Guard coûte 1,5e9 en table 2 et le banc donne 50 M ;
- a486 : en plus des 10 rouges de main, les contrôles « jeu PROD : coupé ».

Suite complète : section 4. À faire avant la fusion : adapter ces bancs (attente « lot 1 allumé en
PROD »), sans quoi prodmode ne protège plus la PROD.

## 3. Les 34 décisions ouvertes (profil `V1Candidate`, `Open`)

Proposition V0 pour la PROD de la sortie. « Clé » = allumée après coup par `Feature_X` dans les Configs du Creator Hub.

**Poursuite (6)**
- `ChaseRamp` (rampe en zones 3 et 6) : **oui** par clé avec le lot 3 ; T-532 et T-533 passés, T-552 à jouer.
- `ChaseIntercept`, `ChaseStopCatch` (T-611) : **non** au jour J ; clé après T-611.
- `ChaseCloseIntercept`, `ChaseCloseSmooth` : **non** ; pas de test écrit, et le second dépend du premier.
- `ChaseFaceThief` (T-624) : **non** au jour J ; visuel seul, clé après T-624.

**Vigile du jour (13)**
- `ChaseOnTake` (T-568, T-585) : **oui** par clé ; voulu par Cantin le 05/12, informer Clément (discrétion perdue).
- `GuardConeEdgeFix` (T-608) : **oui** par clé après T-608 ; c'est un correctif.
- `GuardFlashlight`, `GuardLightCone` : **non** tant que la lampe et le cône de Clément ne sont pas livrés (L-623, L-624).
- `GuardReturnSmooth`, `GuardSignsV2`, `GuardRunUnstick`, `GuardStoreExitStop`, `GuardNoticeTrot2x`, `GuardLostSearch`,
  `GuardStoreCatch`, `GuardStateReadable` : **non** au jour J ; tout se juge dans le parcours T-630 (et T-624) ; clés
  ensemble si T-630 passe, car ils réglent le même vigile.
- `SeenEdgeSignal` : **non** ; éteint aussi en DEV (variante `Dev` à false), donc jamais vu en jeu.

**Boutique du joueur (2)**
- `NoIntactDoorEject`, `ShopInsideBackWall` : **oui** par clé ; ce sont des correctifs (vol à travers le mur), le « non »
  de Clément laissait le choix à Cantin ; T-351.

**Colis et poids (4)**
- `WeightAllBoxes` : **oui** par clé après T-606 (revenu des objets offerts ×11,6 en moyenne : à confirmer par Cantin).
- `UnboxSmokeClear`, `UnboxHideOthers` (T-629) : **oui** par clé si T-629 passe ; lisibilité de l'ouverture, sans effet
  sur l'argent.
- `LockpickOnOpen` (T-612) : **non** ; change la luck (+1,5 par réussite) et demande l'écran `UI_Lockpick`.

**Son et tapis (3)**
- `TreadmillRhythm` (T-626), `SoundPass` (T-627), `VanHitSound` (T-628) : **oui** par clé si leur test passe ; visuel et
  son seulement.

**Boutique Robux (3)**
- `Luck3OnHold` : **oui** (carte « Soon », rien de vendu) tant que Cantin n'a pas tranché l'objet payant au hasard.
- `V1CandidatePurchases` : **non** dans le DEV publié (achats de test seulement dans Studio) ; n'agit pas en PROD.
- `WeeklyNoPrivate` : **non** ; son test ne se joue qu'en PROD ; serveurs privés fermés au lancement.

**Auras (1)**
- `AurasRemoved` : **oui** par clé (à chaud), car Cantin a décidé le 07/12 de retirer les auras (L-645) et `WeaponsV2`,
  au lot 1, porte leur bonus. Il n'a pas de test écrit : en écrire un (achat refusé, dégâts de l'arme du kit, tuto sans
  l'étape 8) avant de poser la clé.

**Mode V1 candidate, sans interrupteur (2)**
- Jeux où le profil se charge : **DEV seul** (TEST et LAB l'ignorent) ; ne touche pas la PROD.
- Studio sans attribut : la clé distante du DEV s'applique, l'attribut « Dev » la bloque ; **garder ainsi**.

## 4. Suite complète sur ce commit

`suite.sh` sur l'arbre src `177a617d` : **ROUGE**, 286 verts sur 441 ; 152 ECHEC_JEU et 2 ERREUR_LANCEUR en phase 1
(`.lancements-bancs/20261209-193957-4f55044f`), a171 rouge en phase 2 (54 échecs : inventaire, colis ;
`20261209-201634-92d63066`). Les 155 rouges relancés sur `C:/StealAShop` (main `d99acc58`, `20261209-202237-d99acc58`) :
152 verts ; rouges déjà sur main : a486, a596 ; a171 au délai sur main (lancé avec 14 bancs à la fois, sans verdict).
Donc **environ 152 bancs tournent rouge à cause du lot 1** : la plupart ne sont pas jugés dans le jeu DEV et lisent
`X` du fichier, ce qui les fait passer en table 2, catalogue v3, colis de zone, nouveau tuto et armes v2 (exemples :
`Zone1SpeedRequired` dans 10 bancs de poursuite, prix de la table 2, objets v2 introuvables, étapes du tuto). Ils
n'ont pas été triés un par un : un vrai défaut peut s'y cacher. Avant la fusion, il faut les rebaser sur « lot 1
allumé », c'est-à-dire figer les valeurs attendues ou les faire couper le lot 1 dans leur faux arbre. Liste des ids
dans le reçu de la phase 1. Seul le lanceur commun peut le faire ; ce commit ne touche pas `src/`.

## 5. Le jour de la sortie

1. **Avant la fusion** : les tests de la section 1 sont passés (lignes retirées de la liaison). Un test raté : remettre
   son interrupteur à `false` sur la branche, relancer `perl tools/ironix/profil-lancement.pl --verifier`.
2. Prouver la conversion des vieux profils PROD (A9) : banc sur profils synthétiques v5, lot 1 allumé.
3. `git checkout sortie/lot1 && git rebase origin/main` (conflit dans `Features.luau` : garder les deux côtés, CRLF ;
   chercher `^<<<<<<<` dans `src`) ; régénérer `LaunchProfile` si le tableau a changé ; bancs adaptés (section 2), typecheck,
   suite complète verte ; fusionner dans main et pousser (accord d'Ironix).
4. Relire le diff de `Features.luau` contre main : seules ces 20 lignes passent à `true` (plus les ajouts décidés
   entre-temps) ; contrôle de `publication-prod.md`, étape 3, à refaire sur ce commit.
5. Publier en suivant `docs/claude/notes/publication-prod.md` (étapes 2 à 6) : Play de contrôle sur DEV, copie locale,
   `tools/prod-check.luau` à 0, attribut `LaunchProfile` absent, publication au nom du groupe (« Écraser »), puis
   « Shut Down All Servers ».
6. **Vérifier** sur la PROD encore privée : console F9 serveur, `[LiveFeatures]` donne `EconomyBT = true`, `ItemsV3 = true`,
   `RobuxShop = true` sans clé ; deux comptes : boucle complète, quitter et revenir (sauvegarde), compte neuf (tuto),
   un vieux compte (profil converti, argent et objets cohérents), un vrai achat de contrôle dans la boutique Robux.
7. Puis les lots 2 à 9 par clés `Feature_X` (plan 5.3, étapes 2 à 11), une publication de config, « Shut Down All
   Servers », et l'ouverture au public. Secours : une clé `Feature_X = false` coupe une fonction sans republier (pour
   `EconomyBT` et `ItemsV3`, fermer tous les serveurs aussitôt : les profils se reconvertissent).
