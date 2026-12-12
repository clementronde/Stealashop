# Équilibrage du début de partie, v2 : ressenti des 30 premières minutes (L-770, partie 2)

Suite de [2026-12-12_equilibrage-debut.md](2026-12-12_equilibrage-debut.md), demandée par Cantin le 12/12. Ce travail ne fait que lire et simuler : rien n'a changé dans `src/` et rien n'a été poussé. Code lu : `main` au 12/12 (`5b5cecc3`, puis `a4a0e207` ; aucune valeur d'économie n'a changé entre les deux).

## 0. Méthode

- **Simulateur** : sim-v1 (branche `simulateur-v1`) sur les sources de `main`, avec le chargeur de sa branche. Copie de travail hors dépôt : `C:\Users\ironi\AppData\Local\Temp\claude\s\028555139077\scratchpad\sim\`, avec `joueur.luau` modifié et les rapports `diag2.luau` et `hier.luau`. Les variantes sont appliquées en mémoire sur le texte de `Config`, jamais sur le disque.
- **Ajouts à sim-v1 pour cette étude** :
  - **objet du tuto** : le meilleur Peu commun de la zone 1, chance ×1,5, exposé à t = 0. L'horloge démarre donc à la fin du braquage du tuto (environ 1 à 2 min de jeu réel) ;
  - **arbre** : un niveau s'achète dès qu'il coûte au plus 5 min du revenu et que l'argent est là (tuiles ouvertes sans renaissance : Reinforced Door, Door Breaker, Door Repair, Box Luck, Offline Time). Son effet n'est pas simulé ;
  - **relevés** : un relevé par minute, le journal des progrès et le résultat de chaque braquage réussi (revenu avant et après).
- **Profil « débutant », sans achat Robux** : trajets ×2,27 (longueur réelle des zones depuis L-576), rattrapé 1 fois sur 4, flânerie ×1,5, deux séances de 45 min par jour.
  - **Mêmes 101 parties** pour toutes les variantes (graines 1 à 101, flux de tirage séparés : le n-ième colis a les mêmes nombres de base partout).
  - Le profil « joueur moyen » des calages d'a479 à a513 sert pour le contrôle de la fin du jeu.
- **Progrès significatif** (définition de cette étude) : un niveau de tapis, un présentoir, une arme (kit d'une zone), un trail qui augmente la Speed affichée d'au moins 25 %, un niveau de l'arbre, ou un revenu qui monte d'au moins 25 % par rapport au dernier progrès de revenu.
  - **Premier achat significatif** : le premier des cinq achats ci-dessus.
  - **Amélioration réelle du revenu par un braquage** : revenu total après l'avoir exposé ≥ revenu avant × 1,25. Les seuils « > 0 » et « +10 % » sont donnés aussi.
- **Limites** :
  - le simulateur achète toujours au mieux et expose ses meilleurs objets : il reste optimiste ;
  - il impose la Speed du panneau pour entrer dans une zone ;
  - il ne compte ni les cadeaux du temps de jeu, ni le fourgon, le camion ou la roue, ni la vraie poursuite.
  - **Effet de séance** : la première séance dure 45 min. Le joueur qui n'a pas ouvert la zone 3 avant revient avec l'argent du hors ligne et l'ouvre vite. C'est pourquoi les entrées en zone 3 se groupent vers 48 à 53 min. La part « zone 3 avant 45 min » (dans la première séance) est donc donnée à part.

## 1. Les variantes

Toutes les clés sont dans `src/shared/Config/Economy.luau` (prix : `WEIGHT_V2_PRICES` ; revenus et Speed : `TABLE_2`, recopiée dans la table active), sauf le poids (`src/shared/Config/Weight.luau`, `TIERS_V2`).

| Variante | Contenu |
| --- | --- |
| **Actuelle** | le code d'aujourd'hui |
| **Petite** | `Income.Common` 1 → 2,5 ; arbre : Reinforced Door (et Door Breaker) 2 600 / 140 000 → 1 000 / 15 000, Door Repair 3 500 / 1,1M → 1 500 / 60 000, Box Luck 22 000 / 4,6M → 5 000 / 400 000 |
| **Moyenne** | `Income` Commun 1 → 3, Peu commun 25 → 30 ; arbre de la petite ; `OfflineTime1` 98M → 10M ; tapis, niveaux affichés 4 à 7 : 34K, 70K, 150K, 480K → 6K, 25K, 90K, 400K ; présentoirs 7 et 8 : 34K, 68K → 12K, 40K ; poids : paliers 1–2 kg, 2–5 kg, 10–20 kg de 6, 14, 24 % → 2, 8, 34 % |
| **4e à 1,5M / 1,75M / 2M** | la moyenne + kit de la zone 3 (Crowbar + aura du kit `Flame`, et `Fire`, son équivalente, au même prix) : 1,9M + 1,1M = 3,0M → 950K + 550K = **1,5M** / 1,1M + 650K = **1,75M** / 1,25M + 750K = **2,0M**. Speeds et vigiles actuels |
| **4e lissée** (1,75M) | la 4e à 1,75M + tapis, niveaux affichés 6 à 10 : 90K, 400K, 970K, 1,4M, 2,9M → 60K, 200K, 450K, 900K, 1,6M (pour réduire le trou du milieu de la zone 2, voir 2.3) |
| *Test de sensibilité* (pas une proposition) | 4e lissée sans le lissage du haut + Speed des zones 2 et 3 : 15K → 10K, 1,6M → 1,0M (vigiles des zones 2 et 3 environ −1,3 et −1,5 studs/s réels) |
| **Forte** | la moyenne + Speed des zones 2 et 3 : 6K et 600K + kit de la zone 3 à 1,0M (vigiles environ −3 studs/s) |

## 2. Résultats (débutant, 101 parties, mêmes graines)

### 2.1 Revenus ($/s, médiane [Q1 ; Q3])

| Variante | 5 min | 10 min | 15 min | 20 min | 30 min |
| --- | --- | --- | --- | --- | --- |
| Actuelle | 61 [32 ; 165] | 107 [59 ; 251] | 126 [65 ; 584] | 650 [188 ; 1,6K] | 2,6K [1K ; 8,7K] |
| Petite | 84 [38 ; 208] | 152 [82 ; 333] | 225 [98 ; 673] | 814 [344 ; 1,9K] | 3,3K [1,5K ; 14,3K] |
| Moyenne | 102 [58 ; 258] | 186 [109 ; 412] | 620 [252 ; 1,4K] | 1,7K [812 ; 4,6K] | 4,4K [2,3K ; 18,2K] |
| 4e (1,5M, 1,75M, 2M) | comme la moyenne | | | | |
| 4e lissée | 102 [58 ; 258] | 186 [109 ; 412] | 643 [252 ; 1,4K] | 1,7K [826 ; 4,8K] | 4,4K [2,1K ; 18,5K] |
| Sensibilité | 102 [58 ; 258] | 186 [109 ; 414] | 817 [332 ; 1,5K] | 1,9K [910 ; 4,9K] | 4,7K [2,1K ; 20,6K] |
| Forte | 102 [58 ; 258] | 199 [114 ; 422] | 781 [343 ; 1,5K] | 2,2K [945 ; 4,9K] | 5,3K [2,1K ; 20K] |

Le kit de la zone 3 ne change rien avant 30 min : il ne s'achète qu'après.

### 2.2 Temps de progression (minutes ; médiane [Q1 ; Q3 ; P90])

Pour toutes les variantes :
- **premier objet exposé par le joueur lui-même** (après celui du tuto) : 1,3 [1,3 ; 2,5 ; 2,5] ;
- **premier achat significatif** : 1,3 [1,2 ; 1,3 ; 1,3] (tapis 2 à 150 $ ou premier niveau de l'arbre).

Les premiers achats viennent donc tout de suite. Le manque de progrès se trouve plus loin (2.3).

| Variante | 1re hausse de revenu ≥ +25 % | 1re compétence | Zone 2 | Zone 3 | Zone 3 avant 45 min | Zone 3 avant 60 min |
| --- | --- | --- | --- | --- | --- | --- |
| Actuelle | 5,4 [2,8 ; 9,2 ; 14,7] | 2,7 [1,3 ; 5,4 ; 8,0] | 15,0 [13,3 ; 16,3 ; 17,5] | 53,3 [48,0 ; 65 ; 72] | 21 % | 65 % |
| Petite | 3,9 [2,7 ; 6,5 ; 13,2] | 1,5 [1,3 ; 3,7 ; 5,1] | 15,0 [13,2 ; 16,2 ; 17,6] | 51,8 [46,1 ; 57,5 ; 65] | 25 % | 80 % |
| Moyenne | 4,0 [2,7 ; 6,5 ; 11,8] | 1,3 [1,3 ; 1,3 ; 2,5] | 13,0 [11,6 ; 14,4 ; 16,4] | 49,7 [43,3 ; 53,2 ; 59,1] | 32 % | 91 % |
| 4e 1,5M | idem moyenne | idem | 13,0 [11,6 ; 14,4 ; 16,4] | 49,4 [42,0 ; 51,8 ; 54,6] | 34 % | 98 % |
| 4e 1,75M | idem | idem | idem | 49,4 [42,0 ; 51,8 ; 56,1] | 33 % | 98 % |
| 4e 2M | idem | idem | idem | 49,4 [42,0 ; 51,8 ; 57,7] | 33 % | 96 % |
| 4e lissée | 4,0 [2,7 ; 6,5 ; 11,8] | 1,3 [1,3 ; 1,3 ; 2,5] | 13,0 [11,6 ; 14,4 ; 16,4] | 47,9 [41,7 ; 51,8 ; 53,5] | 36 % | 97 % |
| Sensibilité | 4,0 [2,7 ; 6,5 ; 11,7] | 1,3 [1,3 ; 1,3 ; 2,7] | 11,7 [11,6 ; 13,0 ; 14,4] | 46,2 [39,5 ; 51,7 ; 53,3] | 46 % | 100 % |
| Forte | 4,0 [2,7 ; 6,5 ; 11,7] | 1,3 [1,3 ; 2,5 ; 2,7] | 11,6 [11,6 ; 11,8 ; 13,1] | 43,4 [34,4 ; 49,3 ; 51,8] | 54 % | 100 % |

1 partie sur 101 ne braque jamais en zone 2 : l'objet du tuto y est très lourd et le joueur saute directement à la zone 3.

Zones suivantes (premier braquage, médiane [Q1 ; Q3 ; P90]) et durée médiane des phases (par partie) :

| Variante | Zone 4 | Zone 5 | Zone 6 | Durée z3→z4 | Durée z4→z5 | Durée z5→z6 |
| --- | --- | --- | --- | --- | --- | --- |
| Actuelle | 3h05 [2h39 ; 3h44 ; 4h14] | 9h47 [8h28 ; 11h14 ; 13h28] | 30h02 [25h34 ; 36h49 ; 43h16] | 2h15 | 6h24 | 19h20 |
| Petite | 2h59 [2h23 ; 3h42 ; 4h12] | 9h48 [8h19 ; 11h03 ; 12h52] | 30h04 [24h54 ; 36h48 ; 42h48] | 2h07 | 6h16 (−2 %) | 19h25 (+0 %) |
| Moyenne | 2h42 [2h13 ; 3h32 ; 4h02] | 9h22 [8h17 ; 10h42 ; 12h45] | 30h03 [25h00 ; 37h34 ; 42h34] | 2h00 | 6h24 (0 %) | 19h55 (+3 %) |
| 4e 1,5M | 2h36 [2h13 ; 3h25 ; 3h55] | 9h19 [8h12 ; 10h57 ; 12h23] | 30h06 [25h34 ; 37h34 ; 42h48] | 1h45 | 6h30 (+2 %) | 19h55 (+3 %) |
| 4e 1,75M | 2h36 [2h13 ; 3h25 ; 3h55] | 9h22 [8h17 ; 10h57 ; 12h23] | 30h03 [25h34 ; 37h34 ; 42h48] | 1h45 | 6h30 (+2 %) | 19h55 (+3 %) |
| 4e 2M | 2h42 [2h13 ; 3h32 ; 4h02] | 9h22 [8h17 ; 10h57 ; 12h23] | 30h03 [25h34 ; 37h34 ; 42h48] | 1h53 | 6h24 (0 %) | 19h55 (+3 %) |
| 4e lissée | 2h42 [2h12 ; 3h29 ; 3h58] | 9h07 [8h17 ; 10h42 ; 12h13] | 30h04 [24h52 ; 37h34 ; 42h33] | 1h59 | 6h17 (−2 %) | 19h59 (+3 %) |
| Sensibilité | 2h35 [2h12 ; 3h25 ; 4h00] | 9h04 [8h17 ; 10h35 ; 12h02] | 29h19 [24h52 ; 37h34 ; 42h32] | 1h52 | 6h24 (0 %) | 20h04 (+4 %) |
| Forte | 2h30 [2h12 ; 3h22 ; 3h58] | 9h02 [7h47 ; 10h42 ; 12h22] | 29h19 [24h52 ; 37h34 ; 42h10] | 1h50 | 6h24 (0 %) | 19h32 (+1 %) |

Joueur moyen, contrôle de la fin du jeu (zone 6, médiane) : actuelle 20h16 ; petite 20h17 ; moyenne 20h47 ; 4e 1,5M et 1,75M 20h28 ; 4e 2M 20h45 ; 4e lissée 20h16 ; sensibilité 20h16 ; forte 20h28. L'écart va de 0 à +2,5 %. Durées z4→z5 et z5→z6 : de 4h14 à 4h27 et de 14h07 à 14h18 (actuelle : 4h14 et 14h11).

### 2.3 Le plus long trou sans progrès significatif dans les 30 premières minutes

| Variante | Médiane [Q1 ; Q3 ; P90] (min) | Joueurs avec un trou de plus de 5 min | Où tombe-t-il (début, médiane [Q1 ; Q3]) |
| --- | --- | --- | --- |
| Actuelle | 4,9 [4,4 ; 6,4 ; 7,0] | 47 % | 14,7 [9,3 ; 19,4] |
| Petite | 4,4 [3,6 ; 5,1 ; 6,5] | 29 % | 17,4 [12,2 ; 21,7] |
| Moyenne, 4e (les trois kits) | 4,7 [3,7 ; 6,0 ; 6,9] | 44 % | 20,0 [17,2 ; 23,2] |
| 4e lissée | 4,5 [3,5 ; 5,5 ; 6,9] | 38 % | 19,6 [17,1 ; 24,3] |
| Sensibilité | 4,9 [3,7 ; 6,2 ; 7,1] | 49 % | 19,3 [15,2 ; 22,9] |
| Forte | 4,9 [4,3 ; 6,2 ; 7,7] | 44 % | 21,6 [17,1 ; 24,4] |

**Lecture.**
- Aujourd'hui, le trou tombe vers 15 min : le joueur vient d'entrer en zone 2 et attend 34K pour le tapis 4.
- La moyenne avance tous les achats du début, puis laisse un trou vers 20 min : après le tapis 6 (90K), le tapis 7 coûte 400K.
- La petite garde des achats plus étalés, d'où le moins de trous (29 %).
- Le lissage du tapis de la 4e lissée ramène les trous à 38 %. Il faudrait des marches plus fines entre 15 et 25 min (tapis et trails), ou un objectif intermédiaire (quête, cadeau), pour passer sous 25 %.

## 3. Intérêt de changer de zone : les premiers braquages réussis

Pour chaque zone, voici la part des parties où le premier braquage réussi, puis le premier ou le deuxième, augmente le revenu total. Le calcul tient compte des objets déjà exposés, des présentoirs libres (un objet va sur un présentoir libre, sinon il remplace le moins bon s'il est meilleur, sinon il est vendu), du poids et des mutations.

**Zone 2 (transition 1→2), débutant :**

| Variante | Présentoir libre au 1er | 1er : > 0 / ≥ +10 % / ≥ +25 % | 1er ou 2e : > 0 / ≥ +10 % / **≥ +25 %** |
| --- | --- | --- | --- |
| Actuelle | 16 % | 96 / 64 / 46 % | 100 / 86 / **72 %** |
| Petite | 19 % | 99 / 69 / 55 % | 100 / 88 / **76 %** |
| Moyenne et 4e (les trois kits) | 48 % | 100 / 79 / 63 % | 100 / 89 / **79 %** |
| 4e lissée | 51 % | 100 / 80 / 63 % | 100 / 88 / **78 %** |
| Sensibilité | 67 % | 100 / 77 / 54 % | 100 / 87 / **72 %** |
| Forte | 76 % | 99 / 77 / 53 % | 100 / 87 / **74 %** |

**Réponse** : aujourd'hui, le premier braquage réussi de zone 2 augmente presque toujours le revenu (96 %), mais seulement de 25 % ou plus pour 46 % des joueurs. Après deux braquages, 72 % ont eu une hausse de 25 % ou plus, et 86 % une hausse de 10 % ou plus. Avec la moyenne ou la 4e : 63 % au premier, 79 % après deux.

Pourquoi « presque toujours > 0 » : les objets de la zone 1 valent 1 à 2 $/s, et l'objet du tuto (médiane 44 $/s aujourd'hui, 60 $/s avec la moyenne) occupe un seul présentoir. Le Commun de zone 2 dépasse donc souvent un Commun de zone 1 (84 % des tirages). Mais il apporte peu au total quand l'objet du tuto pèse lourd.

**Zones suivantes, débutant** (1er ou 2e braquage : > 0 / ≥ +25 %) :

| Variante | Zone 3 | Zone 4 | Zone 5 | Zone 6 (*) |
| --- | --- | --- | --- | --- |
| Actuelle | 98 / 55 % | 84 / 25 % | 79 / 29 % | 58 / 12 % |
| Moyenne | 100 / 54 % | 91 / 40 % | 87 / 39 % | 50 / 9 % |
| 4e lissée | 100 / 59 % | 90 / 39 % | 87 / 43 % | — |
| Forte | 100 / 56 % | 89 / 38 % | 89 / 44 % | 52 / 11 % |

(*) La partie s'arrête au premier braquage de la zone 6 : un seul braquage compté.

À partir de la zone 4, les présentoirs sont presque toujours pleins au premier braquage (0 à 2 % libres). Un objet de la nouvelle zone n'améliore alors le revenu de 25 % qu'une fois sur quatre à une fois sur trois. C'est voulu (la zone suivante paie surtout par ses objets rares), mais c'est le même ressenti que Clément décrit, en plus tard.

## 4. Hiérarchie des raretés : ce que veulent dire « ×3 » et « 30 »

- **Ce qui change** : `Income[rareté]` de la table 2, le revenu de base d'une rareté (zone 1, rang 1, 10 kg, sans mutation).
  - Commun : 1 → 3, soit ×3 ;
  - Peu commun : 25 → **30**, soit ×1,2. Ce n'est pas un ×30 : 30 est la nouvelle valeur.
- **Formule** : revenu = `Income[rareté]` × 10^(zone − 1) × 1,1^(rang − 1) × kg / 10 × mutation, arrondi à l'entier, 1 $/s au moins.
  - Le ×3 s'applique **avant** la zone, le rang, le poids et la mutation. Il multiplie donc tous les Communs de toutes les zones par 3, au même poids.
  - Seule exception : l'arrondi. En zone 1, beaucoup de Communs étaient arrondis à 1 $/s ; leur médiane réelle passe de 2 à 7 $/s.
- **Résultat** : entre Commun et Peu commun, l'écart passe de ×25 à ×10, le même que d'une zone à la suivante. Les autres marches ne bougent pas : Peu commun → Rare ×20,8 (au lieu de ×25), puis ×25 jusqu'au Divin.

Revenu à 10 kg, rang 1, sans mutation ($/s), avant → après (moyenne) :

| Zone | Commun | Peu commun | Rare (inchangé) |
| --- | --- | --- | --- |
| 1 | 1 → 3 | 25 → 30 | — |
| 2 | 10 → 30 | 250 → 300 | 6 250 |
| 3 | 100 → 300 | 2 500 → 3 000 | 62 500 |
| 4 | 1 000 → 3 000 | 25 000 → 30 000 | 625 000 |
| 5 | — | 250 000 → 300 000 | 6,25M |

Ce que gagne vraiment un objet volé (tirage complet, poids et mutation compris ; médiane [P10 ; P90], $/s) :

| Zone | Commun avant | Commun après | Peu commun avant | Peu commun après |
| --- | --- | --- | --- | --- |
| 1 | 2 [1 ; 21] | 7 [2 ; 63] | 42 [8 ; 421] | 56 [17 ; 505] |
| 2 | 17 [3 ; 158] | 56 [17 ; 477] | 413 [80 ; 4,5K] | 559 [178 ; 5,4K] |
| 3 | 165 [32 ; 1,7K] | 555 [171 ; 5,3K] | 4,2K [799 ; 45K] | 5,6K [1,7K ; 54K] |
| 4 | 1,6K [319 ; 15,8K] | 5,5K [1,6K ; 47,7K] | 40,5K [8K ; 401K] | 55,1K [16,8K ; 481K] |

Le changement des paliers de poids remonte aussi la médiane et le P10 des autres raretés (Rare de zone 2 : de 8,8K à 10,5K en médiane), sans changer leur moyenne, qui tient aux objets lourds.

**La hiérarchie reste lisible.** Probabilité qu'un objet tiré au hasard batte l'autre (20 000 paires, poids et mutation compris) :

| Comparaison | Actuelle | Petite | Moyenne |
| --- | --- | --- | --- |
| Commun z2 > Peu commun z1 | 32 % | 50 % | 50 % |
| Commun z2 > Commun z1 | 84 % | 85 % | 88 % |
| Commun z2 > Peu commun z2 | 6 % | 13 % | 10 % |
| Peu commun z2 > Rare z2 | 6 % | 6 % | 6 % |
| Commun z3 > Peu commun z2 | 31 % | 50 % | 49 % |
| Peu commun z3 > Peu commun z2 | 87 % | 87 % | 90 % |

Dans une même zone, une rareté plus haute bat la plus basse 9 fois sur 10. D'une zone à la suivante, « un cran de rareté = une zone » : le Commun de zone z+1 et le Peu commun de zone z font jeu égal (50 %), au lieu d'une perte nette aujourd'hui (32 %).

## 5. Objectifs de Cantin, variante par variante (débutant)

Critères retenus :
- **zones** : médiane dans l'intervalle ;
- **braquages de zone 2** : au moins 80 % des joueurs avec une hausse de revenu ≥ +25 % sur les deux premiers braquages réussis ; le seuil +10 % est donné entre parenthèses ;
- **progression régulière** (proposition, à valider par Cantin) : moins de 25 % des joueurs avec un trou de plus de 5 min dans les 30 premières minutes ;
- **fin du jeu** : durées des phases z4→z5 et z5→z6 à moins de 5 % de l'actuelle.

| Variante | Zone 2 (8–12 min) | Zone 3 (35–45 min) | ≥ 80 % en 2 braquages de z2 | Progression régulière (< 25 % de trous > 5 min) | Zones 4–6 (< 5 %) |
| --- | --- | --- | --- | --- | --- |
| Actuelle | non, 15,0 (+3,0) | non, 53,3 (+8,3) | non, 72 % (86 % à +10 %) | non, 47 % | référence |
| Petite | non, 15,0 (+3,0) | non, 51,8 (+6,8) | non, 76 % (88 %) | non, 29 % (+4 points) | oui (−2 % / +0 %) |
| Moyenne | non, 13,0 (+1,0) | non, 49,7 (+4,7) | non, 79 % (89 %) | non, 44 % | oui (0 % / +3 %) |
| 4e 1,5M | non, 13,0 (+1,0) | non, 49,4 (+4,4) | non, 79 % (89 %) | non, 44 % | oui (+2 % / +3 %) |
| 4e 1,75M | non, 13,0 (+1,0) | non, 49,4 (+4,4) | non, 79 % (89 %) | non, 44 % | oui (+2 % / +3 %) |
| 4e 2M | non, 13,0 (+1,0) | non, 49,4 (+4,4) | non, 79 % (89 %) | non, 44 % | oui (0 % / +3 %) |
| 4e lissée | non, 13,0 (+1,0) | non, 47,9 (+2,9) | non, 78 % (88 %) | non, 38 % | oui (−2 % / +3 %) |
| Sensibilité | **oui, 11,7** | non, 46,2 (+1,2) | non, 72 % (87 %) | non, 49 % | oui (0 % / +4 %) |
| Forte | **oui, 11,6** | **oui, 43,4** (Q3 49,3) | non, 74 % (87 %) | non, 44 % | oui (0 % / +1 %) |

**Ce que montre la simulation.**
1. **Le prix du kit de la zone 3 ne fait presque rien** sur la médiane (49,7 → 49,4 min, de 1,5M à 2M). Il raccourcit seulement la queue des joueurs lents : P90 de 59,1 à 54,6–57,7 min ; zone 3 avant 60 min de 91 % à 96–98 %. Ce qui retient vraiment l'entrée en zone 3, c'est la Speed de 1,6M (tapis 8 à 10) et la fin de la première séance.
2. **Seules les Speeds des panneaux font atteindre les objectifs de zone** : la forte (6K et 600K) les atteint en médiane. Avec 10K et 1,0M, la zone 2 est atteinte (11,7) et la zone 3 la manque de 1,2 min.
3. **Le critère des 80 % n'est atteint par aucune variante au seuil +25 %** (79 % au mieux). Il l'est par toutes au seuil +10 % (86 à 89 %), et à 100 % pour « le revenu augmente ».
4. **Aucune variante ne rend la progression régulière** au sens proposé : c'est une question d'échelle de prix entre 15 et 25 min, pas de niveau général.
5. **La fin du jeu tient partout** (moins de 4 % sur les durées des zones 4 à 6 ; zone 6 du joueur moyen à +2,5 % au plus).

## 6. Conséquences sur les profils existants et leur conversion

| Sujet | Toutes les variantes | En plus pour la 4e, la sensibilité et la forte |
| --- | --- | --- |
| Table de profil (`EconomyBT`, `WeightIncomeV2`) | inchangée : les profils PROD sont en table 3 (`Economy = 2`, `EconomyWeightV2 = true`). Changer des valeurs **dans** la table 3 ne déclenche **aucune conversion** (`EconomyProfile.Convert` n'agit que si la table du profil diffère de celle du serveur) | idem |
| Repères de conversion (`EconomyProfile`) | intacts : prix des 6 armes de kit (`Wrench`, `Crowbar`, `Hammer`, `Sledgehammer`, `FireAxe`, `AngleGrinder`) et `SpeedRequired` des zones 2 à 6 | **le prix de la Crowbar change** (et `SpeedRequired` pour la sensibilité et la forte). Seul effet : un profil encore en table 1 ou 2, converti après le changement, le sera avec la nouvelle courbe. La règle « un montant qui achetait une arme achète la même ; toute zone ouverte reste ouverte » tient, car les repères restent croissants. Bancs de conversion (a486, profils A9) à relancer |
| `EconomyBackup` | aucun effet : il ne sert qu'au retour vers une autre table (Before / After), qui n'est pas prévu | idem |
| Objets déjà exposés | revenu recalculé en jeu, jamais stocké : dès le chargement, Communs ×3 (×2,5 avec la petite), Peu communs ×1,2 ; leur poids déjà tiré ne bouge pas (seuls les nouveaux tirages suivent les nouveaux paliers). Record `BestIncome` relevé ; revente au receleur (120 × $/s) plus chère pour ces objets ; l'absence en cours (`Offline.Income`) est payée avec l'ancien revenu | idem |
| Argent | gardé tel quel ; les prix baissent, donc il achète plus. Aucun remboursement automatique de l'arbre, du tapis ou des présentoirs déjà payés | Crowbar déjà achetée à 3,0M : pas de remboursement |
| 2^53 | aucune valeur ne monte en haut du barème (Rares et au-delà inchangés). Le Peu commun de zone 5 passe de 250K à 300K $/s à 10 kg ; avec la traîne du poids (`WeightTail`), le plafond théorique était déjà au-delà de 2^53 aujourd'hui (garde-fou `Weight.TailMax`) : pas de risque nouveau | idem |
| Vigiles | inchangés | sensibilité et forte : `GuardSpeed` est calculé sur la Speed du panneau, donc les vigiles des zones 2 et 3 ralentissent |

## 7. Données réelles (TEST, PROD)

- **Ce qui est mesuré dans le jeu** (`Features.Analytics = true`, `Telemetry.Enabled = true` ; audit `docs/claude/notes/2026-12-09_audit-funnels.md`) :
  - funnel **Onboarding** du tuto, 14 étapes (`Tutorial.FunnelSteps`, `TutorialService`) ;
  - funnel **FirstSteps**, profils neufs : Arrive, Loaded, Treadmill, Window, Steal, Display, CashOut, Upgrade (`Config/Funnels`, `FunnelService`) ;
  - funnel **Progression**, Zone1 à Zone6 et Rebirth1 ;
  - événement custom **ZoneReached** : à la première entrée dans une zone, temps de jeu cumulé en secondes, champ `Zone`. C'est exactement la mesure « temps pour atteindre la zone 2, la zone 3 », au passage de l'arche et non au premier braquage ;
  - événements d'économie (sources et dépenses, par type).
  - Défauts connus (audit du 09/12) :
    - l'étape 4 de l'Onboarding porte un nom faux ;
    - les étapes 5 et 6 partent ensemble ;
    - aucun événement « colis ouvert » ni « poursuite semée ».
- **Où les lire** : Creator Hub, Analytics du jeu (Funnels / Onboarding, Retention, Economy, Custom events), pour l'univers PROD (10774998269) et l'univers TEST (10778712931).
  - Je **n'y ai pas accès** : ce sont des tableaux de bord du Creator Hub, liés au compte. À ma connaissance, aucune API Open Cloud publique ne les expose.
  - Le champ `ZonesReached` des profils pourrait se lire par l'API DataStore d'Open Cloud, mais il faut une clé en lecture que je n'ai pas. Ce serait de toute façon une lecture des sauvegardes réelles, à décider par Cantin.
- **Ce que Cantin doit exporter** (captures ou CSV) :
  - le funnel Onboarding et le funnel FirstSteps (nombre de joueurs par étape) ;
  - le funnel Progression (part arrivée en zone 2 et en zone 3) ;
  - pour ZoneReached, la répartition de la valeur (temps de jeu) par `Zone` ;
  - la rétention J1 ;
  - pour chaque chiffre : la période couverte et le nombre de joueurs.
- **Taille de l'échantillon et versions** :
  - **PROD** : V1 publiée le 11/12 (journal de la passation), d'abord privée, puis passée en public. Au 12/12, il y a donc au plus environ un jour de données, sur la version du 11/12. Les tableaux de bord de Roblox affichent les données avec du retard. Je ne connais pas le nombre de joueurs.
  - **TEST** : dernière publication tracée dans la passation, révision `af7f7b48` du 07/12 (publiée par Cantin). Une republication plus récente n'est pas tracée.
    - L'économie de TEST est celle du DEV (table 3, comme la PROD aujourd'hui), mais la version du 07/12 n'a pas les changements suivants (Shovel 4,7M le 11/12, échelle « ×N Speed », colis de zone, DEV = PROD du 11/12).
    - Achats Robux et badges y sont coupés.
    - Les testeurs ne sont pas des joueurs neufs typiques.
  - **Code d'aujourd'hui** : identique à la PROD du 11/12 pour toutes les valeurs de cette étude. Les commits du 11 au 12/12 n'en touchent aucune.
- **Conclusion** : aucune donnée réelle n'est disponible dans le dépôt. On ne peut ni confirmer ni infirmer le ressenti de Clément sans l'export de Cantin. La mesure la plus utile : la distribution de ZoneReached pour les zones 2 et 3 en PROD, à comparer aux 15 et 53 min du débutant simulé.

## 8. Gamepass ×2 Speed (à part de l'équilibrage)

Lu le 12/12 sur l'API publique de Roblox, sans clé (`apis.roblox.com/game-passes/v1/game-passes/<id>/product-info` et `/universes/<univers>/game-passes`) :

| Jeu | Gamepass | Prix chez Roblox | Prix dans `Config/Monetization` |
| --- | --- | --- | --- |
| PROD (univers 10774998269, place 121215476173365) | ×2 Speed, 2101984255 | **49 R$** | 49 R$ : **identique** |
| PROD | ×4 Speed, ×8, ×16, ×32, ×64 | 149, 299, 499, 799, 1 299 R$ | identiques |
| DEV (univers 10774974820) | ×2 Speed, 2099495015 | **149 R$** | 49 R$ : **écart** |
| DEV | Auto Collect, ×2 Cash, ×2 Training | 199, 449, 299 R$ | 99, 299, 149 R$ : écarts |

- **En PROD, le prix est bon (49 R$).** Le « 100 R$ » de Clément ne correspond à aucun prix lu. S'il a vu le bouton dans le DEV, ou dans TEST qui reprend les Id du DEV, il a pu lire 149 R$. Il faut lui demander où et sur quelle capture.
- **Les prix des gamepasses du DEV ne suivent pas le code** : à réaligner sur le Creator Hub (DEV), comme la PROD le 11/12, si le DEV doit montrer les mêmes prix.
- **Baisser le prix** (par exemple à 29 R$, la proposition v1) est une décision commerciale, indépendante de l'équilibrage gratuit. Elle se fait sur le Creator Hub (PROD et DEV) et dans `Config/Monetization`, tarification gérée et régionale coupées. Ceux qui ont payé 49 R$ ne sont pas remboursés.
- **Visibilité** : le bouton x2 SPEED du HUD est montré partout par le code, mais il est masqué par le bug g de L-770 (`SleepButton` à la même place). Le corriger d'abord.

## 9. Recommandation

**La 4e lissée, avec un kit de la zone 3 à 1,75M.** Elle reste entre la moyenne et la forte, garde les Speeds et les vigiles, et ne touche que des valeurs. Ce qu'elle apporte au débutant :
- revenu ×5 à 15 min (126 → 643 $/s) ;
- zone 2 à 13 min (au lieu de 15) ;
- zone 3 à 47,9 min (au lieu de 53,3), avec 97 % des joueurs en zone 3 avant 60 min (au lieu de 65 %) ;
- 78 % de hausses de 25 % ou plus en deux braquages de zone 2 ;
- un Commun de zone 2 au niveau d'un Peu commun de zone 1 ;
- fin du jeu inchangée.

Le kit à 1,5M ou 2M donne presque le même résultat : 1,75M garde l'ordre des armes (Stone Axe 210K < Crowbar fusionnée 1,75M < Shovel 4,7M).

**Compromis à accepter.**
1. Elle **manque les objectifs de zone** : 13 au lieu de 8 à 12 min, 48 au lieu de 35 à 45 min. Les atteindre en médiane demande de baisser la Speed des panneaux (10K et 1,0M pour la zone 2 seule ; 6K et 600K pour les deux) et donc de ralentir les vigiles. C'est le seul levier efficace d'après la simulation : je propose de le décider avec les données ZoneReached de la PROD, pas avant.
2. Le seuil des 80 % (+25 %) est manqué de peu (78–79 %). À +10 %, il est largement tenu.
3. La régularité (encore 38 % de joueurs avec un trou de plus de 5 min, vers la 20e minute) demande un travail sur l'échelle des prix entre 15 et 25 min, ou un objectif intermédiaire, au-delà de cette étude.
4. Le simulateur reste optimiste : le vrai débutant ira plus lentement. Les écarts entre variantes sont plus sûrs que les temps absolus.
