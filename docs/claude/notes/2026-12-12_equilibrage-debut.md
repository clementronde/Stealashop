# Équilibrage du début de partie (L-770, partie 2) — étude du 12/12

Demande : Cantin (12/12, « essaie de voir ce que tu peux faire »), d'après le retour de Clément (L-770 : jeu trop dur au début, Commun de zone 2 à 3 $/s, arbre trop cher, x2 Speed à 100 Robux trop cher). Les propositions vont à Clément pour validation. **Rien n'est changé dans `src/`** : lecture du code et simulation seulement. « Trop dur de descendre d'étage » (map) n'est pas traité ici.

## 0. Sur quoi tout repose

- **Table active** : `Config/Features` a `EconomyBT = true` et `WeightIncomeV2 = true` partout, donc la table de profil 3 (`TABLE_2_WEIGHT_V2` de `Config/Economy.luau` : revenus de la table 2, prix de `WEIGHT_V2_PRICES`), catalogue v3, auras retirées (`AurasRemoved` : l'arme du kit coûte en plus le prix de l'aura du kit). PROD = DEV.
- **Revenu d'un objet** (`Formulas.ItemIncome` puis `Mutations.IncomeMultiplier`) = `Income[rareté]` (Commun 1, Peu commun 25, Rare 625…) × 10^(zone − 1) × 1,1^(rang − 1) × **kg / 10** (poids V2, `Weight.IncomeExponentV2 = 1`) × mutation, arrondi, 1 $/s au moins (`RoundIncome`).
- **Simulateur** : `sim-v1` (branche `simulateur-v1`, worktree `.claude/worktrees/agent-aa93e72e513e3829d`, note `docs/claude/simulateur-v1.md` de cette branche). **Il marche sur le code d'aujourd'hui** (commit 5b5cecc3) à une condition : utiliser le `tools/ironix/commun/charge.luau` de sa branche ; celui de `main` n'a pas `oublieModules()` (erreur « attempt to call a nil value », `Outil/jeu:100`). Il retrouve les temps connus (joueur moyen : zone 6 en 20 h 16, contre 21 h 11 dans sa note du 01/12). Pour cette étude, une copie de travail (hors dépôt, `C:\Users\ironi\AppData\Local\Temp\claude\s\028555139077\scratchpad\sim\`) ajoute un relevé minute par minute, un profil « débutant » et les variantes patchées en mémoire (`diag.luau`).
- **Ce que le simulateur ne compte pas** : le tuto (objet offert, Plunger), les cadeaux du temps de jeu, le fourgon, le camion, la roue, l'arbre, la vraie poursuite. Il achète toujours au mieux et expose toujours ses meilleurs objets : **ses chiffres sont optimistes**. Les auras y sont achetées à part (même total que l'arme fusionnée).
- **Deux profils** : *joueur moyen* (celui de tous les calages depuis a479 : trajets ×1,2, rattrapé 8 %) et *débutant* (ajouté ici : trajets ×2,27, la longueur réelle des zones depuis L-576 que sim-v1 ne compte pas ; rattrapé 25 % ; flânerie ×1,5). 101 parties chacun, graines 1 à 101.

## 1. Diagnostic des 30 premières minutes (code d'aujourd'hui)

### 1.1 Pourquoi un Commun de zone 2 à 3 $/s

Ce n'est ni la table 1 ni un bug : c'est **le poids**. Un Commun de zone 2 vaut 10 $/s **à 10 kg** ; le revenu suit le poids (1 kg = ×0,1, 3 kg = ×0,3). Les paliers `Weight.TiersV2` donnent 20 % des tirages sous 5 kg et 42 % sous 10 kg. 3 kg → 3 $/s ; 7 kg → 7 $/s (les deux chiffres de Clément).

Deuxième cause, la vraie raison du « le revenu doit monter avec la zone » : **un cran de rareté vaut ×25 et une zone ×10**. Un Peu commun de zone 1 (25 $/s à 10 kg ; l'objet du tuto, le Bus en gélatine, rang 3 : 30 $/s) rapporte 2,5 fois un Commun de zone 2 (10 $/s). Or 79 % des objets de la zone 2 sont des Communs. En entrant en zone 2, le joueur vole donc surtout des objets **moins bons que celui du tuto**.

Revenu d'un objet volé (tirage complet du jeu, 20 000 colis par zone, chance de base) :

| Zone | Rareté (part) | P10 | Médiane | Moyenne | P90 |
| --- | --- | --- | --- | --- | --- |
| 1 | Commun (97 %) | 1 | 2 | 31 | 21 |
| 1 | Peu commun (3 %) | 8 | 42 | 1,8K | 421 |
| 2 | Commun (79 %) | **3** | **17** | 248 | 158 |
| 2 | Peu commun (20 %) | 80 | 413 | 6K | 4,5K |
| 2 | tout | 4 | **26** | 2,9K | 809 |
| 3 | tout | 59 | 1K | 64K | 24K |

La moyenne vaut 10 à 100 fois la médiane : la progression tient à quelques objets lourds, pas à l'objet ordinaire. Le joueur qui n'en a pas eu reste bloqué.

### 1.2 Chronologie (médiane de 101 parties ; revenu Q1 entre crochets)

| Minute | Débutant : revenu | Débutant : zone | Joueur moyen : revenu | Joueur moyen : zone |
| --- | --- | --- | --- | --- |
| 2 | 1 $/s [0] | 1 | 10 $/s [5] | 1 |
| 5 | 5 à 12 $/s | 1 | 21 à 25 $/s | 1 |
| 10 | 25 $/s [12] | 1 (2 % en zone 2) | 77 $/s [30] | 2 |
| 15 | 52 $/s [25] | 58 % en zone 2 | 1,8K $/s [826] | 2 |
| 20 | 241 $/s [76] | 2 | 3,6K $/s [1,3K] | 2 |
| 30 | 2,3K $/s [608] | 2 (3 % en zone 3) | 6,6K $/s [2,6K] | 27 % en zone 3 |

Premier braquage par zone, médiane [Q1 ; Q3] :

| Zone | Débutant | Joueur moyen | Objectif de design |
| --- | --- | --- | --- |
| 2 | 17 min [15 ; 18] | 9 min [8 ; 11] | 9 min |
| 3 | 55 min [48 ; 63] | 37 min [31 ; 44] | 41 min |
| 4 | 2 h 58 | 1 h 43 | 1 h 51 |
| 6 | 30 h 34 | 20 h 16 | 22 h 31 |

Achats du débutant (minute médiane) : tapis 2 (150 $) 3,9 ; tapis 3 (450 $) 5,2 ; trails Sweat à Foam (40 à 720 $) 5 à 7 ; présentoirs 5 et 6 (600 $, 1,6K) 8 et 11 ; **Wrench + Shine (kit de la zone 2, 530 $) 14,6** ; tapis 4 (34K) 19,2 ; présentoir 7 (34K) 23,3 ; tapis 7 (480K) 29,5 ; **Crowbar + Flame (kit de la zone 3, 3,0M) 46,7**, et seulement 72 parties sur 101 avant 60 min.

Arbre (pas simulé) : avec le revenu du débutant, le niveau 2 de Reinforced Door ou Door Breaker (140K) coûte 10 min de revenu à la minute 20 ; Door Repair 2 (1,1M) 1 h 16 ; Box Luck 2 (4,6M) 5 h 20. Pour le débutant Q1 de la minute 30 (608 $/s) : 4 min, 30 min et 2 h. Le saut du niveau 1 au niveau 2 est de ×54 (porte), ×314 (réparation) et ×209 (Box Luck).

### 1.3 Ce qui bloque, dans l'ordre

1. **L'objet ordinaire ne rapporte rien** : médiane 17 $/s pour un Commun de zone 2, 3 $/s au P10, moins que l'objet du tuto. Rareté ×25 contre zone ×10, et le poids divise par 10 les objets légers.
2. **Le mur de la zone 3** : kit à 3,0M (Crowbar 1,9M + Flame 1,1M), plus 1,6M de Speed, qui demande le tapis 8 ou 9 (≈ 2 à 3M cumulés). Débutant : 55 min en médiane, 63 min au Q3.
3. **Les sauts de prix ×75** au milieu de la zone 2 : tapis 4 (450 $ → 34K), présentoir 7 (1,6K → 34K).
4. **L'arbre** : niveaux 2 chiffrés pour la zone 3 et au-delà.
5. **x2 Speed** : le code dit **49 R$** (`Config/Monetization`, `DoubleSpeed.Price`, a485), mais le bouton du tapis (`TreadmillTierButtonController`) et la boutique affichent **le prix lu chez Roblox** (`GetProductInfoAsync`). Si Clément voit 100, le prix du gamepass chez Roblox (PROD `2101984255`, DEV `2099495015`) n'est plus celui du code : à vérifier sur le Creator Hub. Pour la visibilité : le bouton `SpeedBoostButton` du HUD est censé se montrer partout (a319), mais il partage sa place avec `SleepButton` (bug g de L-770) ; c'est sans doute pour ça que Clément ne le voit que sur le tapis.

## 2. Trois propositions

Toutes les valeurs sont dans `src/shared/Config/Economy.luau` sauf mention contraire. Les prix sont ceux de `WEIGHT_V2_PRICES` (table active) ; `TABLE_2.Income` et `TABLE_2.SpeedRequired` servent aussi à la table active (`TABLE_2_WEIGHT_V2` est une copie de `TABLE_2`). L'arbre n'est pas simulé ; ses effets sont calculés à part.

### 2.1 Petite : les Communs remontent, l'arbre baisse

| Où | Clé | Avant → après |
| --- | --- | --- |
| `TABLE_2.Income` | `Common` | 1 → **2,5** (un Commun de zone z+1 vaut un Peu commun de zone z) |
| `WEIGHT_V2_PRICES.SkillPrices` | `GlassThickness` niv. 1 et 2 (Reinforced Door ; Door Breaker en recopie les prix) | 2 600 et 140 000 → **1 000 et 15 000** |
| idem | `GlassRegen` niv. 1 et 2 (Door Repair) | 3 500 et 1 100 000 → **1 500 et 60 000** |
| idem | `BoxLuck` niv. 1 et 2 | 22 000 et 4 600 000 → **5 000 et 400 000** |
| Creator Hub (PROD `2101984255`, DEV `2099495015`) | prix du gamepass ×2 Speed | **remettre 49 R$**, comme le code, tarification gérée et régionale coupées ; corriger le bug g (`SleepButton` caché tant que `Ready` est faux) pour que le bouton du HUD se voie partout |

Effet simulé (débutant) : Commun de zone 2 au P10 de 3 → 8 $/s, médiane de 17 → 42 $/s ; revenu à 10 min de 25 → 62 $/s, à 15 min de 52 → 110 $/s, à 30 min de 2,3K → 2,8K $/s ; zone 2 en 16 min (17), zone 3 en 52 min (55). Joueur moyen : zone 3 en 32 min (37). Arbre : le niveau 2 de la porte passe de 10 min à 1 min de revenu à la minute 20.
Plus tard : zone 4 à 6 inchangées (joueur moyen : zone 6 en 20 h 17 contre 20 h 16). Les Communs n'existent qu'en zones 1 à 4, où ils pèsent peu à côté des Rares.

### 2.2 Moyenne : la petite, plus un barème « une rareté = une zone » en bas, moins d'objets très légers, sans saut ×75

En plus de la petite (`Common` passe à 3, pas 2,5) :

| Où | Clé | Avant → après |
| --- | --- | --- |
| `TABLE_2.Income` | `Common`, `Uncommon` | 1 et 25 → **3 et 30** (×10 entre Commun et Peu commun, comme entre deux zones) |
| `src/shared/Config/Weight.luau`, `TIERS_V2` | `Chance` des paliers 1–2 kg, 2–5 kg, 10–20 kg | 6, 14, 24 → **2, 8, 34** (total toujours 100 ; les paliers lourds ne bougent pas) |
| `WEIGHT_V2_PRICES.TreadmillCosts` | entrées 3 à 6 (niveaux affichés 4 à 7) | 34 000, 70 000, 150 000, 480 000 → **6 000, 25 000, 90 000, 400 000** |
| `WEIGHT_V2_PRICES.DisplaySlotCosts` | entrées 3 et 4 (7e et 8e présentoir) | 34 000, 68 000 → **12 000, 40 000** |
| `WEIGHT_V2_PRICES.SkillPrices` | `OfflineTime1` (1er niveau d'Offline Time) | 98 000 000 → **10 000 000** |
| `src/shared/Config/Monetization.luau`, `Passes`, `DoubleSpeed` | `Price` | 49 → **29**, **et le même prix chez Roblox** (Creator Hub, PROD et DEV) ; le bouton du HUD visible partout (bug g corrigé) |

Effet simulé (débutant) : Commun de zone 2 au P10 de 3 → 17 $/s, médiane de 17 → 56 $/s ; Peu commun de zone 1 à 56 $/s, au niveau du Commun de zone 2 ; Peu commun de zone 2 à 559 $/s, au niveau du Commun de zone 3 (555). Revenu à 10 min de 25 → 78 $/s, à 15 min de 52 → 265 $/s, à 20 min de 241 → 940 $/s, à 30 min de 2,3K → 3,5K $/s ; zone 2 en 15 min (17), zone 3 en 52 min (55). Joueur moyen : zone 2 en 7 min (9), zone 3 en 31 min (37), zone 4 en 1 h 38 (1 h 43).
Plus tard : zone 5 en 6 h 02 (6 h 11), zone 6 en 20 h 17 (20 h 16), inchangée.

### 2.3 Forte : la moyenne, plus une zone 3 plus proche

En plus de la moyenne :

| Où | Clé | Avant → après |
| --- | --- | --- |
| `TABLE_2.SpeedRequired` | zones 2 et 3 | 15 000 et 1 600 000 → **6 000 et 600 000** |
| `WEIGHT_V2_PRICES.ToolPrices` | `Crowbar` | 1 900 000 → **700 000** |
| `WEIGHT_V2_PRICES.CosmeticPrices` | `Flame` (lu par le kit de la zone 3, `AuraMerge`) et `Fire` (son équivalente) | 1 100 000 → **300 000** (kit de la zone 3 : 3,0M → **1,0M**) |
| x2 Speed | | comme la moyenne, plus une invite unique à la première séance de tapis après le tuto (code d'Ironix, UI de Clément) |

Effet simulé (débutant) : zone 2 en 12 min (17), zone 3 en 42 min (55) ; revenu à 15 min de 52 → 539 $/s, à 30 min de 2,3K → 5,1K $/s. Joueur moyen : zone 2 en 6 min, zone 3 en 21 min (37), zone 4 en 1 h 26 (1 h 43).
Plus tard : zone 5 en 6 h 01 (6 h 11), zone 6 en 19 h 51 (20 h 16, −2 %).
Ordre des armes gardé : Stone Axe 210K < Crowbar fusionnée 1,0M < Shovel 4,7M.

### 2.4 Risques

| Risque | Petite | Moyenne | Forte |
| --- | --- | --- | --- |
| Argent au-delà de 2^53 | aucun : rien ne monte en haut du barème | aucun (le haut des revenus vient des Rares et au-delà, inchangés) | aucun |
| Profils existants | leurs Communs exposés rapportent ×2,5 dès le chargement (revenu calculé en jeu, jamais stocké) ; record `BestIncome` relevé ; revente au receleur (120 × $/s) ×2,5 | Communs ×3 et Peu communs ×1,2 ; poids déjà tirés gardés (seuls les nouveaux tirages changent) | en plus : les **repères de conversion** d'`EconomyProfile` (prix des armes de kit, `SpeedRequired` des zones) bougent ; un profil encore en table 1 se convertira autrement (règle « toute zone ouverte reste ouverte » gardée). Les vigiles des zones 2 et 3 ralentissent avec la Speed du panneau (`GuardSpeed` est calculé dessus : environ −3 studs/s réels) |
| Achats faits | arbre : ceux qui ont payé 140K ou 1,1M ne sont pas remboursés (baisse de prix ordinaire) | x2 Speed à 29 R$ : ceux qui l'ont payé 49 R$ (ou 149, l'écart du 11/12) l'ont payé plus cher ; pas de remboursement par Roblox. Variante sans ce risque : garder 49 R$ | Crowbar et Flame déjà achetées plus cher ; même remarque |
| Bancs | relancer les bancs de l'économie (a486, a497, a513, profils A9) | idem, plus les bancs du poids (`ItemWeight`, cotes « 1 IN N » : les objets légers deviennent plus rares) | idem, plus les bancs de conversion des profils |
| Robux | prix Roblox à remettre au prix du code sur le **Creator Hub** (le code n'affiche que le prix lu chez Roblox) | changer **les deux** : `Config/Monetization` et le Creator Hub, PROD et DEV | idem |

## 3. Recommandation

**La moyenne.** Elle corrige ce que Clément a ressenti : un objet de zone 2 vaut au moins celui de la zone 1, le Commun à 3 $/s devient rare (P10 à 17 $/s), le revenu à 15 min est ×5, et les sauts ×75 disparaissent. Elle ne touche que des valeurs (aucun code). Elle ne change ni les repères de conversion des profils ni les vigiles, et elle laisse les zones 4 à 6 identiques au simulateur. Le mur de la zone 3 (kit à 3,0M) reste pour le débutant (52 min) : on garde la partie « zone 3 » de la forte comme deuxième temps, si Clément trouve encore le début trop dur après l'avoir jouée. Pour le x2 Speed, il faut d'abord vérifier sur le Creator Hub pourquoi Clément voit 100 R$ au lieu de 49.
