# Simulateur de l'économie candidate V1 (sim-v1)

Note du 01/12/2026 (session d'Ironix), demandée par Cantin et la conseillère externe à la suite du [dossier du rééquilibrage](reequilibrage-dossier.md). **Aucun changement du jeu** : rien dans `src/`. Tout ce qui suit est mesuré ; **rien n'est décidé dans le jeu**.

Base : `main` au commit `68dcf173` (sources du jeu inchangées sur cette branche).

## 1. Mode d'emploi

```bash
bash tools/ironix/equilibrage/sim-v1/sim.sh                          # temps de progression, 101 parties (≈ 30 s)
MODE=cadeau GRAINE=18 bash tools/ironix/equilibrage/sim-v1/sim.sh    # caisse « Épique ou mieux » en zone 2 (≈ 40 s)
MODE=arme bash tools/ironix/equilibrage/sim-v1/sim.sh                # Shovel candidate contre la Crowbar (≈ 75 s)
MODE=reperes bash tools/ironix/equilibrage/sim-v1/sim.sh             # repères de la conversion des profils
MODE=tout bash tools/ironix/equilibrage/sim-v1/sim.sh                # les quatre
# Études du 12/12 (section 8) : MODE=rythme, creux ou catalogue, avec VARIANTE, PROFIL=debutant, ACHATS=indispensables ou armes
bash tools/ironix/equilibrage/sim-v1/historique/a513.sh 9d1c4fde     # l'ancien simulateur d'a513 v2 (22 h 31)
```

Variables : `GRAINES` (101 ; graines 1 à N), `GRAINE` (0 = la graine dont la zone 6 est la médiane), `ENV` (`v1` par défaut ; `dev` = le jeu DEV avec tous ses `…Dev` ; `prod` = la PROD telle quelle), `PROFIL` (`moyen` ou `chanceux`), `VITESSE` (`panneau` ou `aucune`), `FORCE` (`panneau` ou `chrono`), `CADEAU_ZONE` (2). Il faut le `luau` de rokit (`~/.rokit/bin/luau.exe`), comme pour les bancs.

**Ce qu'il lit et ce qu'il ne lit pas.** `sim.sh` assemble les vraies sources (`src/shared/Config/*`, `ItemWeight`, `OpenLuck`, `EconomyProfile`, `Format`) avec le chargeur commun (`tools/ironix/commun/charge.luau`) et les fichiers du dossier :

- `jeu.luau` : charge les modules **tels quels** (la table active de `Config/Economy` s'applique d'elle-même) ; les interrupteurs de la candidate se changent **en mémoire**, sur le texte de `Config/Features` (`Nom = false,` → `true,`), et une arme candidate s'ajoute **en mémoire** (une ligne dans `Config/Tools.List`, son prix dans les trois `ToolPrices` de `Config/Economy`) : le jeu la voit alors comme une vraie arme (boutique, kits, conversion des profils). Les tirages passent par les fonctions du jeu : `ShelfBoxes.ZoneOdds` et `ContentWeights`, `OpenLuck` (R2, additif), `Items.Pick`, `Mutations.Roll`, `ItemWeight.Roll`, `Formulas.ItemIncome` et `RoundIncome`, `Mutations.IncomeMultiplier` ; la casse suit `WindowService` (un coup tous les 1/5 s, le premier à t = 0, régénération entre deux coups, chrono de 8 s).
- `joueur.luau` : le comportement du joueur simulé (hypothèses, pas des valeurs du jeu).
- `objectifs.luau` : **les objectifs de design, à part** (temps visés par zone) ; jamais recalculés depuis le jeu.
- `rapport.luau` : le rapport ; il commence toujours par commit, catalogue, interrupteurs, profil, définition des jalons et hypothèse de Speed.
- `historique/` : l'archive du simulateur d'a513 v2 (section 3).

Chargeur commun : deux ajouts (`oublieModules()`, et `FindFirstChild`/`WaitForChild` qui trouvent un dossier comme `Config`) ; `tools/ironix/poursuite/modele.sh`, `tableaux.sh` et `orphelins.sh` relancés le 12/12 : ils marchent comme avant.

### 1.1 Interrupteurs de la candidate V1 (allumés en mémoire, environnement PROD)

| Interrupteur | Pourquoi |
| --- | --- |
| `EconomyBT` | décision de Cantin du 29/11 (V1) |
| `ItemsV3` | décision de Cantin du 29/11 (V1) |
| `WeightIncomeV2` | joué en DEV depuis le 27/11 ; change le revenu (× kg / 10) et **les prix** (table 2 bis) |
| `LuckModelV2` | joué en DEV depuis le 27/11 ; chance R2 (sans effet sans chance achetée) |
| `LuckAdditive` | joué en DEV depuis le 27/11 ; bonus additionnés (sans effet sans chance achetée) |

Le rapport relit ce que les modules en ont fait : table 2 bis, catalogue v3, chance R2 additive, renaissance coupée. **Pas allumés**, parce que rien de ce qu'ils changent n'est simulé : `ZoneBoxEverywhere`, `ArmoredVanV2`, `SkillOfflineTime`, `SkillBoxLuck`, `ServerLuck`, `TrainingX4`, `WeightTail`, `HugeWeightSize`, `UnboxHitLuck`, `ZoneLuckScale`, `BoxZoneTag`, `ChaseV3`. `ENV=dev` (tous les `…Dev` du jeu DEV) donne exactement les mêmes temps.

### 1.2 Profil simulé (le « joueur moyen » d'a479, a497 et a513)

Il tape 60 % du temps et prend la moitié des bulles (gain du tapis ×1,304 avec `TapBonus = 0` ; c'était ×1,70 avant le 28/11) ; 25 % de flânerie ; obtient la moitié des colis de sa zone à chaque nuit (10 sur 20) ; il est rattrapé 8 fois sur 100 (tirage, pas de vraie poursuite) ; trajets ×1,2 ; braque 25 % du temps de jour (40 % quand l'argent manque) ; deux sessions de 45 min par jour, hors ligne du jeu entre elles (50 %, 2 h) ; aucune chance achetée, aucun gamepass. Il achète ce qui raccourcit son arrivée dans la zone suivante (tapis, trail), un présentoir s'il se rembourse en 30 min, puis le kit le moins cher qui casse la vitrine suivante. Le profil `chanceux` a en plus ×3 Luck, serveur ×2 et arbre ×1,5 en permanence.

Pas simulés : fourgon, camion, Fortune Tower, roue, récompenses (sauf la caisse du mode `cadeau`), quêtes, vol entre joueurs, poursuite, longueur réelle des trajets (les zones ×2,27 de L-576), renaissance.

### 1.3 Les jalons (relevés séparément ; Cantin tranchera la définition de « zone atteinte »)

| Jalon | Définition exacte |
| --- | --- |
| *panneau* | première fois que la Speed affichée atteint `SpeedRequired` de la zone |
| *ouverte* | il a la vitesse voulue (voir l'hypothèse) **et** vient d'acheter le kit le moins cher qui casse la vitrine |
| **(a) premier objet** | premier objet de cette zone possédé, **cadeau compris** (provenance notée : braquage ou cadeau) |
| **(b) premier braquage** | premier objet que le joueur a **lui-même pris** dans un magasin de la zone et **rapporté en zone safe** ; aide notée : seul en zones 2 à 5, **à deux en zone 6** (partenaire au kit). C'est la définition des temps historiques (9 min… 22 h 31) |

### 1.4 Hypothèse de Speed (à signaler)

**Le simulateur impose encore la Speed du panneau** (`SpeedRequired`) pour ouvrir une zone, donc pour y braquer (`VITESSE=panneau`, par défaut, comme a479, a497 et a513). Ce n'est **pas une règle du jeu** : les arches ne bloquent personne et le vigile de l'option A ne rattrape pas un porteur à la moitié du panneau. Sans cette barrière (`VITESSE=aucune`, la Speed ne sert plus qu'aux trajets), le joueur moyen arrive en zone 6 en **13 h 22** au lieu de 22 h 51 (zones 2 à 5 : 4 min, 23 min, 46 min, 3 h 08). La force reste celle du kit du panneau (`FORCE=panneau`) ; `FORCE=chrono` prend le minimum qui casse dans les 8 s.

## 2. Temps de la candidate V1 (101 parties, joueur moyen, graines 1 à 101)

| Zone | Panneau (méd.) | Ouverte (méd.) | (a) 1er objet (méd.) | (b) min | (b) Q1 | **(b) médiane** | (b) Q3 | (b) max | Objectif (repère) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | 9 min | 9 min | 11 min | 5 min | 11 min | **11 min** | 11 min | 12 min | 9 min |
| 3 | 33 min | 38 min | 41 min | 21 min | 32 min | **41 min** | 46 min | 58 min | 41 min |
| 4 | 1 h 56 | 1 h 56 | 1 h 57 | 1 h 32 | 1 h 47 | **1 h 57** | 2 h 14 | 3 h 31 | 1 h 51 |
| 5 | 6 h 30 | 6 h 46 | 6 h 47 | 4 h 34 | 6 h 07 | **6 h 47** | 7 h 33 | 14 h 41 | 6 h 34 |
| 6 | 21 h 55 | 22 h 50 | 22 h 51 | 15 h 14 | 19 h 52 | **22 h 51** | 27 h 02 | 38 h 17 | 22 h 31 |

Sans caisse ni lot, (a) et (b) coïncident. Profil `chanceux` : zone 6 en 14 h 05 (a513 v2 : 11 h 44, avec l'ancien bonus au tap). Graine de référence (zone 6 médiane) : 18.

## 3. Le scénario historique des 22 h 31

**Retrouvé.** Le simulateur d'a513 v2 était dans le dossier de travail de sa session (`…/scratchpad/a513/sim`, lancé par `run1.sh -` avec `racine.sh`, `a513.luau`, `fin.luau`, `equilibrage/bt497.sh` et `rapport_a497.luau`) ; ses graines sont 1 à 101, son générateur est déterministe. Il est maintenant archivé dans `tools/ironix/equilibrage/sim-v1/historique/` (copie exacte ; seul ajout : la ligne `DISPERSION`), et `historique/a513.sh <commit>` le relance sur `src/shared` de n'importe quel commit, avec les mêmes changements qu'a513 (catalogue v3 et poids V2 forcés, hors ligne 50 % et 2 h).

| Sources | Parties | z6 min | Q1 | **médiane** | Q3 | max |
| --- | --- | --- | --- | --- | --- | --- |
| `9d1c4fde` (a513 v2, 27/11) | 101 | 12 h 12 | 17 h 57 | **22 h 31** | 26 h 34 | 42 h 42 |
| `68dcf173` (main d'aujourd'hui) | 101 | 15 h 06 | 20 h 17 | **24 h 02** | 28 h 31 | 49 h 22 |
| `68dcf173` avec `TapBonus = 0.5` (diagnostic) | 101 | 12 h 12 | 17 h 57 | **22 h 31** | 26 h 34 | 42 h 42 |
| `9d1c4fde` | 303 | 12 h 12 | 18 h 05 | 22 h 31 | 27 h 02 | 52 h 11 |
| `68dcf173` | 303 | 15 h 06 | 20 h 16 | 24 h 17 | 28 h 49 | 64 h 21 |

(Zones 2 à 5 à `9d1c4fde` : 9 min, 41 min, 1 h 51, 6 h 34, à l'identique du rapport d'a513 v2.)

**22 h 31 est reproduit exactement** avec l'outil et les sources d'a513 v2. **L'écart d'aujourd'hui (24 h 02) vient d'un seul changement** : `Training.Treadmill.TapBonus` 0,5 → 0 (commit `622f5434`, 28/11, bug « chaque clic donne ×2 ») ; le joueur moyen tape 60 % du temps, son tapis passe de ×1,70 à ×1,30. Remettre 0,5 en mémoire redonne 22 h 31 à la minute. L'autre changement qui touche ce calcul, la vitrine de la zone 6 à 6 s (`b0ca62ce`, PV 108 786 611 → 101 694 915), n'a **aucun effet** ici : le joueur simulé arrive avec le kit du panneau et un partenaire au kit, et la casse ne pèse que quelques secondes par braquage. Rien n'a été ajusté pour retomber sur 22 h 31 ; « 22 h 31 » reste le repère historique (`objectifs.luau`).

**sim-v1 contre l'ancien outil, mêmes sources** : 22 h 51 (101 parties) et 23 h 17 (303) contre 24 h 02 et 24 h 17. L'écart d'environ 1 h (4 %) vient de ce que sim-v1 fait autrement, sans changer le comportement : flux aléatoires séparés par usage (les parties ne tirent pas les mêmes nombres), mutation par `Mutations.Roll` du jeu, casse en coups entiers, colis par nuit lus dans `Config/Zones`. Il reste dans la dispersion (Q1–Q3 de 20 h à 27 h). Hypothèses d'a513 que sim-v1 garde telles quelles : profil, Speed du panneau imposée, kit du panneau, présentoirs (4 + 4, l'étage et ses 8 places), durées (entrée 3 s, dépôt 6 s, 60 studs jusqu'à la boutique, ouverture 5,2 s + 1,95 s par rareté), 10 colis par nuit.

## 4. Caisse « Épique ou mieux » reçue en zone 2

Commande exacte : `MODE=cadeau GRAINE=18 bash tools/ironix/equilibrage/sim-v1/sim.sh` (commit de ce dossier ; 101 parties pour le résumé).

Le cadeau est `Rewards.Daily[7]` (`Kind = Box`, `BoxRarity = Epic`, `MinZone = 2`), donné comme `RewardService` → `UnboxService.GiveBoxRarityItem`, juste après le premier braquage réussi en zone 2. Zone tirée = max(meilleure zone des objets, `MinZone`, `ShelfBoxes.FirstZone.Epic` = **4**).

**Constat de code** : `GiveBoxRarityItem` ne pose **aucun poids** sur l'objet (`UnboxService.luau`, entrée `{ Id, Source, At, Zone, Mutation }`) : l'objet a les 10 kg de référence, ×1. Le dossier du rééquilibrage (1.12) le multipliait par le poids moyen ×11,6 : c'est faux, le cadeau vaut ×1 (le revenu de base de l'objet, × sa mutation).

**Graine 18** (la médiane) :

- objet reçu : `Z4_MontreDiamant` (Épique, zone 4), sans mutation : **15,6M $/s** ;
- revenu juste avant : **98 $/s** ; juste après : **15,6M $/s** (×159 000), à 11 min de jeu ;
- achats rendus possibles : une minute de ce revenu (937M) paie les tapis 4 à 12, le kit de la zone 3 (3M) et celui de la zone 4 (420M) ; le receleur le rachèterait 1,8B ;
- **contrôle des tirages** : le premier colis ordinaire après le cadeau (n° 9, zone 2, à 11 min) a les mêmes nombres dans les deux parcours (0,126667 ; 0,365277 ; 0,301372 ; 0,511388 ; 0,219245 ; 0,197082 ; 0,345984) et donne le même objet (`Z2_SucetteTourbillon`, Commun, 2,7 kg). Flux séparés : colis ordinaires (n-ième colis = n-ième flux), autres hasards (rattrapé ou non), cadeaux ;
- **divergence** : identiques jusqu'au cadeau (11 min). Le premier achat qui diffère est le n° 10 (sans caisse : présentoir 3 à 16 min ; avec : tapis 6 à 12 min) ; le premier braquage dans une autre zone est le n° 17 (sans caisse en zone 2 à 21 min, avec caisse déjà en zone 3) : le revenu ×159 000 paie aussitôt tapis et kits, et le joueur change de zone plus tôt.

| Zone | (a) sans caisse | (a) avec caisse | (b) sans caisse | (b) avec caisse |
| --- | --- | --- | --- | --- |
| 3 | 42 min (braquage) | 21 min (braquage) | 42 min | 21 min |
| 4 | 1 h 45 (braquage) | **11 min (cadeau)** | 1 h 45 | **49 min** |
| 5 | 7 h 31 | 6 h 46 | 7 h 31 | 6 h 46 |
| 6 | 22 h 51 | 22 h 14 | 22 h 51 (à deux) | 22 h 14 (à deux) |

**Sur 101 parties** (médianes de (b)) : zone 3 41 min → 21 min ; zone 4 1 h 57 → **46 min** ; zone 5 6 h 47 → 5 h 13 ; zone 6 22 h 51 → 21 h 01. Le premier objet de zone 4 vient du cadeau dans 101 parties sur 101. Revenu après ÷ avant : ×191 au moins, ×180 000 en médiane, ×1,3 million au plus. Sans la barrière de Speed (`VITESSE=aucune`), le joueur saute la zone 3 et braque la zone 4 à 6 min ; zone 6 : 13 h 22 → 12 h 03.

Lecture : la caisse fait gagner surtout le début (zone 4 plus d'une heure plus tôt), et peu à la fin (−1 h 50 sur ~23 h), parce que l'objet de zone 4, sans poids, est vite dépassé par les objets lourds volés ensuite. Le raccourci est réel mais borné tant que la Speed du panneau est exigée ; il devient bien plus fort si elle ne l'est pas.

## 5. La Shovel (zone 3) contre la Crowbar

`MODE=arme` ; partie de référence : graine 18, le joueur ouvre la zone 3 à **41 min** avec un revenu de 4,6K $/s et 3M en poche ; il possède Shine (×2) ; Fire (×3) est payable ; Storm (×4, 70M) et Poison (×5, 210M) sont hors de portée. Vitrine de la zone 3 : 8 159 PV, 3 %/s, 5 coups/s, 8 s.

| Arme (Power) | sans aura | Shine ×2 (possédée) | Fire ×3 (payable) | Storm ×4 | Poison ×5 |
| --- | --- | --- | --- | --- | --- |
| Crowbar (100) | ne casse pas | ne casse pas | 33 coups, 6,4 s, **marge 1,6 s** | 24 coups, marge 3,4 s | 18 coups, marge 4,6 s |
| Shovel A (150) | ne casse pas | 33 coups, 6,4 s, marge 1,6 s | 21 coups, marge 4,0 s | 15 coups, marge 5,2 s | 12 coups, marge 5,8 s |
| Shovel B (200) | ne casse pas | 24 coups, 4,6 s, marge 3,4 s | 15 coups, marge 5,2 s | 11 coups, marge 6,0 s | 9 coups, marge 6,4 s |
| Shovel C (300) | 33 coups, 6,4 s, marge 1,6 s | 15 coups, marge 5,2 s | 10 coups, marge 6,2 s | 8 coups, marge 6,6 s | 6 coups, marge 7,0 s |

(Coups entiers, le premier à t = 0, régénération entre deux coups ; marge = temps restant au chrono au coup qui casse.)

| Jeu de valeurs | Power | Prix table 1 / table 2 bis | Payée en (revenu à 41 min) | Coût en braquages | Kit de zone 3 choisi | (b) z3 / z4 / z6 (méd. 101) | Achat retardé (graine 18, Shovel achetée dès la zone 3) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Crowbar (jeu) | 100 | 3,1K / 1,9M | 7 min | 5,5 | Crowbar + Fire (3,0M) | 41 min / 1 h 57 / 22 h 51 | — |
| **A** : la Crowbar sans aura | 150 | 5K / 2,5M | 9 min | 7,2 | **Shovel** (avec Shine) | 38 min / 1 h 56 / 23 h 01 | tapis 10 : +7 s ; rien d'autre |
| **B** : confort juste après la Crowbar | 200 | 12K / 9M | 32 min | 25,9 | Crowbar + Fire | 41 min / 1 h 57 / 22 h 51 | Turbo (trail) +48 s ; z6 de la partie 22 h 48 |
| **C** : palier vers la zone 4 | 300 | 25K / 30M | 1 h 46 | 86,3 | Crowbar + Fire | 41 min / 1 h 57 / 22 h 51 | rien de mesurable (achetée à 50 min) |

« Coût en braquages » = minutes de revenu du moment ÷ durée moyenne d'un braquage de zone 2 dans la partie de référence (74 s, entraînement entre deux braquages compris).

Effets :

- **A** remplace le kit de la zone 3 (Shovel 2,5M + Shine déjà possédée, au lieu de Crowbar + Fire 3,0M) : même marge (1,6 s), zone 3 ouverte ~3 min plus tôt en médiane ; la Crowbar devient inutile au joueur qui suit le panneau. À ne retenir que si l'on veut une seconde voie d'entrée en zone 3.
- **B** est une arme de confort : la vitrine tombe en 4,6 s avec Shine (marge 3,4 s) ou 2,8 s avec Fire ; elle ne change pas les temps et retarde de moins d'une minute l'achat suivant. C'est la **V0 proposée** pour la place « juste après la Crowbar » de L-579.
- **C** casse la zone 3 sans aura et fait une marche vers la zone 4 (Ship Oar, Hammer ensuite) ; à 30M elle coûte 86 braquages au moment d'entrer en zone 3, et le joueur ne l'achète que vers 50 min.

Les prix de la table 2 sans poids V2 (a497) ont été pris égaux à ceux de la table 2 bis, faute de règle : à fixer si `WeightIncomeV2` ne sort pas.

## 6. Repères de la conversion des profils

`EconomyProfile` prend pour repères les armes de `Economy.Tables[1].ToolPrices` **de prix > 0**, triées par prix de la table 1, et lit leur prix dans chaque table. Contrôle par l'API publique `ConvertMoney(montant, 1, 2)`, avant et après l'ajout en mémoire :

| Monde | 1K | 3,1K (Crowbar) | 5K | 12K | 25K | 88K (Hammer) | 1,2M | 69M | 1B |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| jeu (7 armes) | 31,4K | 1,9M | 3,7M | 12,7M | 35,7M | 210M | 1,1T | 6Qa | 86,9Qa |
| + Shovel A | 31,4K | 1,9M | **2,5M** | **9,6M** | **30M** | 210M | 1,1T | 6Qa | 86,9Qa |
| + Shovel B | 31,4K | 1,9M | **3,2M** | **9M** | **28,7M** | 210M | 1,1T | 6Qa | 86,9Qa |
| + Shovel C | 31,4K | 1,9M | **3,5M** | **11,3M** | **30M** | 210M | 1,1T | 6Qa | 86,9Qa |
| + Shovel sans prix en table 1 (t1 = 0) | 31,4K | 1,9M | 3,7M | 12,7M | 35,7M | 210M | 1,1T | 6Qa | 86,9Qa |
| + Shovel en désordre (t1 50K, t2 bis 300M > Hammer) | **le module s'arrête** : « repères de la table 2 pas croissants » | | | | | | | | |

- **Les repères des 6 armes payantes ne bougent pas** (Wrench 300 → 400, Crowbar 3,1K → 1,9M, Hammer 88K → 210M, Sledgehammer 1,2M → 1,1T, FireAxe 9,9M → 800T, AngleGrinder 69M → 6Qa).
- **Mais une arme payante ajoutée devient un 7e repère** : entre la Crowbar et le Hammer, la courbe passe par elle, et la conversion de tout montant entre 3,1K et 88K change (à 12K : −24 % avec A, −29 % avec B). Avec 14 armes de plus, ce sont 20 repères au lieu de 6.
- Une arme dont l'ordre des prix diffère entre les deux tables **arrête le module** (donc le chargement des profils à la bascule).
- **Pour figer les repères** : écrire dans `EconomyProfile` la liste fixe des 6 armes repères (`{ "Wrench", "Crowbar", "Hammer", "Sledgehammer", "FireAxe", "AngleGrinder" }`) au lieu de la déduire de `ToolPrices` ; c'est un changement de code (Ironix, banc a486 à mettre à jour). Mettre le prix table 1 d'une nouvelle arme à 0 ne convient pas : elle serait gratuite en PROD.

## 7. Les choix à présenter à Cantin et Clément

1. **Définition de « zone atteinte »** : (a) premier objet de la zone, cadeau compris, ou (b) premier objet volé soi-même et rapporté (zone 6 à deux). Sans lot, elles coïncident ; avec la caisse Épique, la zone 4 est « atteinte » à 11 min en (a) et à 46 min en (b) (médiane).
2. **La barrière de Speed** : le simulateur l'impose, le jeu non. Avec elle, zone 6 en 22 h 51 ; sans elle, 13 h 22. Garder la cible de ~20 h demande soit une vraie barrière de Speed dans le jeu, soit des prix de force recalés sur une Speed « de confort ».
3. **La cible elle-même** : la V1 candidate donne 22 h 51 (Q1–Q3 : 19 h 52 – 27 h 02) contre le repère de 22 h 31 ; l'écart vient de la suppression du bonus au tap (28/11), pas des prix. Faut-il recaler les prix du tapis pour retrouver le rythme d'avant, ou accepter ~+1 h 30 ?
4. **La caisse Épique (J7, J2 avec L-577, coffre de la semaine)** : un objet de zone 4 sans poids, ×159 000 de revenu pour un joueur de zone 2, la zone 4 une heure plus tôt. Garder, plafonner à la meilleure zone braquée, ou poser un poids ?
5. **La Shovel** : A (seconde voie d'entrée en zone 3), B (confort, V0 proposée) ou C (palier vers la zone 4) ; puis la même méthode pour les 13 autres armes.
6. **Les repères de conversion** : figer la liste des 6 armes repères dans `EconomyProfile` avant d'ajouter les 14 armes (V0 proposée), ou accepter que la conversion change entre deux armes.

**Restent des propositions non arbitrées** (rien de cela n'est dans le jeu) : le **plafonnement des cadeaux en objets** (caisse Épique, fourgon, roue, palier de 60 min) ; le **catalogue v5.2 au lancement** (L-559, validé par Clément, pas codé ; la V1 décidée le 29/11 est le v3) ; les **valeurs des nouvelles armes** (Power, prix, zones des 14 armes de L-579).

## 8. Deux comportements d'achat, deux profils de plus, trois rapports d'étude (12/12/2026)

Cette section vient des études v1 à v3 de l'équilibrage du début (L-802 et L-803). Le simulateur est maintenant dans `main`. Rien dans `src/` n'a changé.

### 8.1 Mode d'emploi

```bash
# Le comportement par défaut et les modes ci-dessus sont inchangés (mêmes sorties qu'avant, vérifié).
MODE=rythme VARIANTE=v5gb PROFIL=debutant ACHATS=indispensables bash tools/ironix/equilibrage/sim-v1/sim.sh
MODE=rythme VARIANTE=v5gb PROFIL=debutant ACHATS=armes          bash tools/ironix/equilibrage/sim-v1/sim.sh
MODE=creux  VARIANTE=base PROFIL=debutant ACHATS=armes          bash tools/ironix/equilibrage/sim-v1/sim.sh
MODE=catalogue VARIANTE=v5gb bash tools/ironix/equilibrage/sim-v1/sim.sh   # prix du tapis, des armes, de l'arbre…
```

| Variable | Valeurs | Effet |
| --- | --- | --- |
| `ACHATS` | `indispensables` (défaut), `armes` | Le comportement d'achat (8.2). Vaut pour tous les modes. |
| `PROFIL` | `moyen` (défaut), `chanceux`, `debutant` | Le profil du joueur (8.3). |
| `MODE` | `rythme`, `creux`, `catalogue` en plus de `temps`, `cadeau`, `arme`, `reperes`, `tout` | Les rapports d'étude (8.4). |
| `VARIANTE` | `base` (défaut), `petite`, `moyenne`, `forte`, `q15`, `q175`, `q20`, `q175t`, `q175s`, `comp`, `q175l`, `v5` + lettres (`v5gb`…) | Une proposition de valeurs (8.5). Seulement pour `rythme`, `creux` et `catalogue`. |

Les trois modes d'étude jouent en PROD (`Env = prod`) : les interrupteurs de la V1 sont maintenant allumés dans `Config/Features`, donc `ENV=v1` donne le même monde (le simulateur ne les change plus s'ils sont déjà allumés). Ils donnent au joueur l'arbre de compétences (une tuile s'achète dès qu'elle coûte au plus 5 min de revenu) et l'objet du tuto exposé à t = 0. Les modes par défaut (`temps`…) gardent le joueur de la v1 : ni arbre, ni objet du tuto.

### 8.2 Les deux comportements

- **`ACHATS=indispensables`** : tapis, trails utiles, présentoirs, et le kit (arme + aura) qui ouvre la zone suivante. C'est le joueur de la v1 et de l'étude v2. Il n'achète aucune arme qu'il ne lui faut pas pour la vitrine suivante.
- **`ACHATS=armes`** : la même chose, plus les armes intermédiaires. Règle : la moins chère des armes plus fortes que la sienne, utilisables dans sa zone, dès qu'elle coûte **au plus 5 min de revenu** (`ArmesSecondes = 300`). Elle compte comme un progrès si la force monte d'**au moins 50 %**.

### 8.3 Les profils

| Profil | Trajets | Rattrapé | Flânerie |
| --- | --- | --- | --- |
| `moyen` | ×1,2 | 8 sur 100 | 1,25 |
| `debutant` | ×2,27 | 25 sur 100 | 1,5 |

Le reste (60 % de tapes, moitié des bulles, moitié des colis, 2 sessions de 45 min) est le même. Les trois valeurs du débutant sont celles de l'étude, **pas une mesure de production**.

### 8.4 Les rapports

- **`rythme`** (étude v2) : revenus à 5, 10, 15, 20 et 30 min ; premier objet ; premier achat significatif ; première hausse de revenu de +25 % ; première compétence ; plus long creux des 30 premières minutes ; temps d'arrivée dans les zones 2 à 6 ; braquages de chaque zone (part des parties où l'objet est utile, et où le présentoir est libre) ; revenu de l'objet du tuto ; durées entre zones.
- **`creux`** (étude v3, 60 min) : achats avant 30 min (part des parties et moment médian) ; progrès par tranche de 5 min ; pour chaque creux de plus de 5 min, ce qui l'ouvre, ce qui le ferme, la zone, ce qu'attend le joueur.
- **`catalogue`** : les prix de ce que le joueur peut acheter (tapis, présentoirs, trails, armes avec leur temps de casse, auras, arbre) dans la variante choisie.

### 8.5 Les variantes (fichier d'étude daté)

`tools/ironix/equilibrage/sim-v1/etudes/variantes-2026-12-12.luau`. Une variante change **en mémoire** des lignes de `Config/Economy` et `Config/Weight`. Elle décrit **une proposition**, pas le jeu : `base` est le jeu tel quel. Si une ligne de Config a changé depuis, le simulateur s'arrête et dit quelle ligne manque : il faut alors mettre à jour le fichier d'étude. Un nouveau lot d'études = un nouveau fichier daté (et une ligne dans `sim.sh`).

### 8.6 « Progrès significatif » et « période creuse »

Un **progrès significatif** est l'un de ces événements :

- le premier objet exposé (revenu > 0), ou une hausse du revenu de **+25 %** ou plus (braquage, objet posé) ;
- l'achat d'un niveau de tapis, d'un présentoir ou d'une tuile de l'arbre ;
- l'achat d'un trail dont le multiplicateur est au moins **25 % plus haut** que celui qu'on a ;
- l'achat du kit d'arme de la zone suivante, ou (avec `ACHATS=armes`) d'une arme qui augmente la force d'au moins **50 %**.

Une **période creuse** est un intervalle de **plus de 5 min** entre deux progrès significatifs, en comptant t = 0 et la fin de la fenêtre (30 min pour `rythme`, 60 min pour `creux`) comme bornes. **L'entraînement sans achat compte comme creux** : le joueur court sur le tapis, sa Speed monte, mais rien ne change à l'écran. L'entrée dans une zone n'est pas un progrès (le rapport `creux` donne aussi la variante qui la compte : « définition avec entrée de zone »).

### 8.7 Chiffres de référence reproduits

Profil `debutant`, 101 parties, `rythme`, `main` du 12/12 : `VARIANTE=v5gb` avec `ACHATS=armes` donne zone 2 en 11,5 min, zone 3 en 43,1 min, creux de plus de 5 min dans 17 % des parties et 64 % de braquages de zone 2 avec présentoir libre. `VARIANTE=base` avec `ACHATS=armes` : 14,0 min, 51,7 min, 43 %, 20 %. Avec `ACHATS=indispensables`, `v5gb` : 13,0 min, 47,8 min, 28 %, 51 %. Ces sorties sont identiques, ligne par ligne, aux fichiers de l'étude.

## 9. Limites actuelles

Le simulateur compte l'argent, la vitesse et la force d'un joueur **seul**, sur la moyenne. Il ne dit pas ce que ressent un vrai joueur. À lire avec ces limites :

**Ce qui est simplifié**

- **Bulles du tapis** : seulement la moyenne, dans le gain (valeur moyenne d'une bulle ÷ délai moyen, fois la part prise). Pas de bulle isolée, pas de chance.
- **Cadeaux du temps de jeu**, **roue**, **camion**, **fourgon blindé**, **Fortune Tower**, **pluie** : absents. Seul le cadeau en caisse Épique a son mode (`cadeau`).
- **Arbre de compétences** : on simule l'achat des tuiles, **pas leurs effets** (sauf ce que les prix de Config changent déjà). Une tuile « chance » ne change donc ni les colis ni les mutations.
- **PvP et vols entre joueurs** : aucun. Personne ne vole la boutique du joueur simulé, et il ne vole personne.
- **Poursuite** : pas de vigile ni de course. Un braquage est une durée (trajet, casse, ouverture, retour) multipliée par le facteur du profil, avec une chance d'être rattrapé.
- **Séances de 45 min** : deux par jour, avec le hors ligne payé entre elles. Un vrai joueur joue des séances très différentes (5 min, 3 h).
- **Une seule partie à la fois**, seul sur son serveur, sans serveur plein ni chance de serveur.

**Le comportement des débutants réels est supposé**

- Le simulateur achète **au mieux** (le meilleur achat selon son plan), expose ses meilleurs objets et **impose la Speed du panneau** avant de passer en zone suivante. Un vrai débutant achète au hasard, garde des objets faibles et peut entrer sans la Speed (le jeu ne l'impose pas).
- Les trois valeurs du profil `debutant` (×2,27, 25 %, 1,5) ont été choisies pour coller à ce qu'on croit. **Elles ne viennent d'aucune mesure.**

**Comment l'améliorer avec les données de production**

1. **`ZoneReached`** : l'heure d'arrivée de chaque joueur dans chaque zone, donne la vraie courbe des zones 2 et 3 à comparer à la médiane simulée.
2. **`HeistSecured`** : les braquages réussis (zone, objet, temps depuis le début), donnent le vrai rythme de braquage et la vraie part de rattrapés pour caler `Caught` et `Trip`.
3. **Futur événement du premier braquage par zone** : permettrait de mesurer ce que le simulateur appelle « premier braquage » (la définition (b) de la section 1.3) sans le déduire.
4. Caler ensuite `Debutant` (et un profil « régulier ») sur les médianes et quartiles réels, puis mettre à jour la table de la section 8.3. Tant que ce n'est pas fait, n'utiliser les chiffres que **en relatif** (une variante contre une autre, avec le même profil).

**Le mode `cadeau` ne tourne plus** sur `main` du 12/12 : il s'arrête sur « Rewards.Daily[J7] n'est plus un colis de rareté » (le J7 est maintenant un objet Légendaire de n'importe quelle zone, L-738). Le résultat est le même avant et après ce travail. Pour `MODE=tout`, cela vaut aussi. À reprendre si on veut rejouer la caisse Épique.
