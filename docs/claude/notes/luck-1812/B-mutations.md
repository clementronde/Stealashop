# Étude Luck 18/12 — partie B : mutations (point 5C de la demande de Cantin)

Étude seulement : aucune valeur de jeu, aucun interrupteur ni fichier de `src/` modifié. Base `b2c0b70e`.

- Script : `tools/ironix/equilibrage/sim-v1/etudes/luck-1812/B-mutations.sh` (+ `.luau`), qui charge les **vrais modules** comme le banc `chancesvraies` : `Config/*` (Mutations, Weight, Rarities, ShelfBoxes, ShelfOpen, Items, Formulas, Monetization), `Shared/ItemWeight`, `LuckRecal`, `Lockpick`, `OpenLuck`, et les fonctions du serveur extraites de `StoreHeistService` (`drawLuck`, `drawLuckV2`, `drawShelfContent`).
- Méthode des chiffres : % de mutation **exacts** (formules fermées) ; règle publiée mesurée sur 400 000 appels du vrai `Mutations.Roll` ; revenus sur **100 000 ouvertures par zone et par profil** (rareté, objet, poids et revenu par les vrais modules). Les moyennes de revenu sont aussi données en **espérance exacte du poids** (paliers de `ItemWeight.TierChances` et loi de Pareto de la queue), car la queue de poids (α = 2, variance infinie) fait varier une moyenne tirée de ± 25 % ; médianes et percentiles sont, eux, stables.
- CSV (même dossier) : `B-inventaire`, `B-publie-serveur`, `B-tailles-poids`, `B-mutations-par-luck`, `B-controles`, `B-crochetage`, `B-revenus`, `B-jackpots`.

## 0. En bref

1. **Aujourd'hui, seule la Server Luck touche les mutations**, et elle les rend **systématiques** : ×2 → 28 % d'objets mutés, ×4 → 57 %, **×8 → 100 %** (plus aucun objet sans mutation, Rainbow 1,4 %). Le ×N tiré, la chance personnelle (×3, gamepass ×2), l'événement, le cadeau du groupe et le crochetage n'ont **aucun** effet sur les mutations.
2. Le ×N tiré n'a jamais touché les mutations : sa suppression ne change rien pour elles et ne casse aucune corrélation mutation ↔ rareté ou poids (il n'y en avait pas).
3. Trois formules étudiées (P1, P2, P3) ; toutes donnent **exactement la table actuelle à Luck ×1** (4/4 sans boost = référence), ne font **jamais baisser** la qualité quand la Luck monte (vérifié sur 400 points de ×0,3 à ×1 000) et restent loin des 100 % : 36 à 41 % d'objets mutés pour le plus gros cumul réaliste (×42).
4. **Recommandation : P1, « exposants par effet »** (même mécanisme que les paliers de poids) : Rainbow ×2,8 avec Server ×8, ×6,5 avec le cumul + événement, mais toujours 1 sur 77 au mieux ; ordre des effets jamais inversé ; chances exactes affichables.
5. Avec la Luck réelle seule, le crochetage ne fait monter les mutations que de **12,4 à 14,2 %** (variante Moyenne) : peu ressenti. Pour un vrai ressenti, il faut une progression propre aux mutations (section 4) : c'est un arbitrage pour Cantin.
6. **Incohérence à signaler sur une offre vendue** : les Server Luck ×2, ×4, ×8 changent aujourd'hui les chances de mutation (jusqu'à 100 %), mais la vue des chances de l'offre ne montre que les raretés (section 7).

## 1. Inventaire des mutations (code à `b2c0b70e`)

### 1.1 Mutations d'effet (`Config/Mutations.Effects`) : les seules tirées au hasard

| Effet | Chance naturelle | Soit 1 sur | Revenu |
| --- | --- | --- | --- |
| Shiny | 6 % | 17 | ×1,5 |
| Gold | 3 % | 33 | ×2 |
| Neon | 2 % | 50 | ×2,5 |
| Diamond | 1,5 % | 67 | ×3 |
| Glitch | 1 % | 100 | ×4 |
| Hacked | 0,5 % | 200 | ×6 |
| Rainbow | 0,2 % | 500 | ×10 |
| **Aucune** | **85,8 %** | | ×1 |

Espérance du multiplicateur de revenu : **×1,193**. Une mutation d'effet au plus par objet ; le revenu de l'objet est multiplié (`Mutations.IncomeMultiplier` = facteur du poids × effet). L'index a une colonne par effet (`IndexMutations`, 7 colonnes par objet, hors objet du tuto).

### 1.2 Mutations de taille : des étiquettes du poids, pas des tirages

`Tiny` et `Big` ne sont plus ni tirées ni lues (vieux profils). `Huge` (≥ 250 kg), `Colossal` (≥ 2 500 kg), `Titan` (≥ 50 000 kg) et `Cosmic` (≥ 100 000 kg) sont posées par `ItemWeight.SizeMutationFor(poids)` : aucun revenu en plus (le poids fait déjà le revenu), seulement l'étiquette et l'effet de taille. Elles suivent donc la Luck du **poids** (partie C).

| Luck du poids | Huge | Colossal | Titan | Cosmic |
| --- | --- | --- | --- | --- |
| Référence ancienne (×N tiré, sans boost) | 4,77 % | 1,49 % | 0,0093 % | 0,0031 % |
| ×1 déterministe (tables actuelles) | 4,00 % | 1,04 % | 0,0060 % | 0,0020 % |
| ×8 déterministe | 9,54 % | 4,97 % | 0,038 % | 0,013 % |
| ×42 déterministe | 16,5 % | 14,9 % | 0,14 % | 0,046 % |

(`B-tailles-poids.csv` ; « Huge » compte ici le palier 250 à 2 500 kg seulement.)

### 1.3 Où l'effet est tiré, et avec quelle chance

| Chemin | Tirage d'effet | Luck appliquée |
| --- | --- | --- |
| Colis de magasin PNJ (`startReveal` → `drawShelfContent` → `drawMutation`) | `Mutations.Roll` | **Server Luck de l'ouvreur seule** (`OpenLuck.ServerLuckFor` : rien pour un compte restreint par PolicyService) |
| Rayons d'événement, fourgon, Fortune Tower (`startOpening` → `drawShelfContent`) | idem | idem ; Fortune Tower impose en plus une taille (`SizeOdds` : Huge 80, Colossal 20) |
| Pluie d'objets (`DrawForZone`) | idem | Server Luck du serveur (pas d'ouvreur) |
| Camion (`TruckEventService`), colis offerts (`UnboxService`), admin | `Mutations.Roll(random)` | aucune |
| Caisse exclusive (Robux) | **aucun effet** tiré | poids seul, à ×1 |
| Objet du tuto (`TutorialOnly`) | jamais | — |

Règle publiée (`Mutations.Roll(rng, luck)`) : chaque effet × Server Luck, pris sur « aucune » ; quand le total dépasse 100 %, « aucune » disparaît et tout est ramené à 100 %. Mesuré sur le vrai module (400 000 tirages) :

| Server Luck | Objets mutés | Diamond ou mieux | Hacked | Rainbow |
| --- | --- | --- | --- | --- |
| aucune | 14,3 % | 3,2 % | 0,49 % | 0,21 % |
| ×2 | 28,4 % | 6,4 % | 1,0 % | 0,41 % |
| ×4 | 56,6 % | 12,8 % | 2,0 % | 0,83 % |
| ×8 | **100 %** | 22,5 % | 3,6 % | 1,42 % |

Deux défauts : la règle ne **favorise pas les effets rares** (toutes les chances × le même facteur : la part de Rainbow parmi les mutations reste 1,4 %) et elle **sature dès ×7** (100 % d'objets mutés : exactement ce que Cantin ne veut pas).

## 2. Les trois formules proposées

Notation : **L = Luck réelle déterministe de l'ouverture** (coefficient de crochetage × boosts × événement, règle des parties A et D) ; **L = 1 = 4/4 sans boost = référence** ; c = chance naturelle de l'effet (table 1.1). Les trois formules valent exactement la table naturelle à L = 1 et acceptent L < 1 (joueur sans crochetage : moins de mutations, sans jamais tomber à 0).

| | Formule | Idée |
| --- | --- | --- |
| **P1 — Exposants par effet** | chance(effet) = c × L^e, e = 0,20 (Shiny), 0,25, 0,30, 0,35, 0,40, 0,45, 0,50 (Rainbow) | Comme les paliers de poids (`LuckExponent`) : plus l'effet est rare, plus la Luck le fait monter. Croissance lente (racine au plus) |
| **P2 — Total plafonné + glissement** | total = 50 / (1 + 2,52 × L^−0,5) ; partage entre effets ∝ c × L^(0,6 × rang/6) | Le total ne dépasse jamais 50 % ; la Luck déplace les mutations vers les plus rares |
| **P3 — Meilleur de n** | n = L^0,33 tirages « virtuels », on garde le meilleur : P(effet ≥ k) = 1 − (1 − Q_k)^n | La définition « joueur » de la luck (×8 ≈ meilleur de 2) ; effets exceptionnels qui restent exceptionnels |

P0 (règle publiée appliquée à toute la Luck) est gardée comme repoussoir.

### 2.1 % de mutation par catégorie selon la Luck (exact, `B-mutations-par-luck.csv`)

| L | Profil type | Formule | Mutés | Shiny | Gold | Neon | Diamond | Glitch | Hacked | Rainbow | E[×] |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | référence (4/4) | toutes | 14,2 % | 6,0 | 3,0 | 2,0 | 1,5 | 1,0 | 0,50 | 0,20 | 1,193 |
| 0,6 | sans crochetage (Moyenne) | P1 | 12,4 % | 5,42 | 2,64 | 1,72 | 1,25 | 0,82 | 0,40 | 0,155 | 1,163 |
| | | P2 | 11,8 % | 5,30 | 2,52 | 1,60 | 1,14 | 0,72 | 0,34 | 0,130 | 1,149 |
| | | P3 | 12,1 % | 5,16 | 2,56 | 1,70 | 1,27 | 0,85 | 0,42 | 0,169 | 1,164 |
| 3 | ×3 Luck | P1 | 19,1 % | 7,47 | 3,95 | 2,78 | 2,20 | 1,55 | 0,82 | 0,346 | 1,281 |
| | | P2 | 20,4 % | 7,30 | 4,08 | 3,03 | 2,54 | 1,89 | 1,05 | 0,471 | 1,325 |
| | | P3 | 19,8 % | 8,19 | 4,18 | 2,82 | 2,13 | 1,43 | 0,72 | 0,287 | 1,272 |
| 8 | Server ×8 | P0 (publié) | **100 %** | 42,3 | 21,1 | 14,1 | 10,6 | 7,0 | 3,5 | 1,41 | 2,359 |
| | | P1 | 25,1 % | 9,09 | 5,05 | 3,73 | 3,11 | 2,30 | 1,28 | 0,566 | 1,398 |
| | | P2 | 26,4 % | 7,96 | 4,90 | 4,02 | 3,71 | 3,05 | 1,88 | 0,924 | 1,492 |
| | | P3 | 26,2 % | 10,6 | 5,57 | 3,81 | 2,91 | 1,96 | 0,99 | 0,397 | 1,368 |
| 42 | ×2 perm. + ×3 + Server ×8 + événement ×3 | P1 | 40,4 % | 12,7 | 7,64 | 6,14 | 5,55 | 4,46 | 2,69 | 1,30 | 1,728 |
| | | P2 | 36,0 % | 7,51 | 5,46 | 5,28 | 5,76 | 5,58 | 4,05 | 2,36 | 1,869 |
| | | P3 | 40,9 % | 15,4 | 8,70 | 6,19 | 4,85 | 3,33 | 1,70 | 0,685 | 1,600 |
| 200 | essai de résistance | P1 | 64,6 % | 17,3 | 11,3 | 9,80 | 9,58 | 8,33 | 5,43 | 2,83 | 2,314 |
| | | P2 | 42,4 % | 5,73 | 4,87 | 5,51 | 7,02 | 7,95 | 6,76 | 4,59 | 2,290 |
| | | P3 | 58,5 % | 19,7 | 12,4 | 9,38 | 7,66 | 5,43 | 2,81 | 1,14 | 1,923 |

Les autres valeurs de L (0,4 à 200, dont ×2, ×14, ×84, ×100) sont dans le CSV.

### 2.2 Contrôles (`B-controles.csv`, 400 points de L = 0,3 à 1 000)

| | L = 1 → table actuelle | Qualité jamais en baisse (P(effet ≥ k) croissant pour tout k) | Espérance croissante | Mutés à L = 200 | Mutés à L = 1 000 |
| --- | --- | --- | --- | --- | --- |
| P0 | oui | oui | oui | 100 % | 100 % |
| P1 | oui | oui | oui | 64,6 % | 100 % |
| P2 | oui | oui | oui | 42,4 % | 46,3 % |
| P3 | oui | oui | oui | 58,5 % | 77,6 % |

P1 n'a pas de plafond dur ; il atteint 50 % vers ×84 (pile la plus forte réaliste avec le cadeau du groupe). Garde-fou conseillé si P1 est retenu : Luck des mutations bornée à ×100 (au-delà : seul un méga tirage d'admin y arrive).

### 2.3 « Objet intéressant » (Diamond ou mieux) après 5, 10, 20 ouvertures

| L | Formule | 5 | 10 | 20 | Rainbow en 20 |
| --- | --- | --- | --- | --- | --- |
| 0,6 | P1 / P2 / P3 | 12,4 / 11,1 / 12,8 % | 23,3 / 21,0 / 24,0 % | 41,2 / 37,6 / 42,3 % | 3,1 / 2,6 / 3,3 % |
| 1 | toutes | 15,0 % | 27,8 % | 47,8 % | 3,9 % |
| 8 | P1 / P2 / P3 | 31,3 / 39,5 / 27,6 % | 52,9 / 63,4 / 47,6 % | 77,8 / 86,6 / 72,5 % | 10,7 / 16,9 / 7,6 % |
| 8 | publié | 72,1 % | 92,2 % | 99,4 % | 24,7 % |
| 42 | P1 / P2 / P3 | 52,9 / 62,4 / 42,8 % | 77,9 / 85,8 / 67,3 % | 95,1 / 98,0 / 89,3 % | 23,0 / 37,9 / 12,8 % |

## 3. Comparaison des formules

| Critère | P1 Exposants | P2 Plafond + glissement | P3 Meilleur de n |
| --- | --- | --- | --- |
| Faveur aux effets rares (Rainbow ×8 / ×42 par rapport à ×1) | ×2,8 / ×6,5 | ×4,6 / ×11,8 | ×2,0 / ×3,4 |
| Mutés au plus gros cumul réaliste (×42) | 40 % | 36 % | 41 % |
| Ordre des effets (Shiny le plus courant… Rainbow le plus rare) | **toujours gardé** | **inversé** dès ×42 (Glitch > Shiny), Shiny baisse quand la Luck monte | toujours gardé |
| Caractère exceptionnel du Rainbow à ×42 | 1 sur 77 | 1 sur 42 | 1 sur 146 |
| Plafond | aucun (50 % vers ×84) | 50 % au plus | lent (78 % à ×1 000) |
| Cohérence avec le reste | même règle que les paliers de poids (`LuckExponent`) | règle à part | règle à part |
| Chances affichables (point 10) | une ligne par effet, formule fermée | idem | idem |
| Explication au joueur | « la Luck aide plus les mutations rares » | idem, mais total plafonné | « ×8 Luck ≈ meilleur de 2 tirages » |

P2 donne le plus de Rainbow aux gros payeurs : c'est l'effet le plus fort sur le revenu des boosts (E[×] 1,87 à ×42) mais il banalise les effets rares ; P3 est le plus prudent mais la Luck aide peu les effets rares.

## 4. Crochetage : ce que chaque réussite apporte aux mutations

Luck des mutations = coefficient de la variante × boosts (`B-crochetage.csv`). Objets mutés, sans boost :

| Réussites | Moyenne (0,6→1), P1 | P2 | P3 | Moyenne² pour les seules mutations (0,36→1), P1 | P2 | P3 |
| --- | --- | --- | --- | --- | --- | --- |
| sans crochetage = 0/4 | 12,4 % | 11,8 % | 12,1 % | 10,8 % | 9,6 % | 10,4 % |
| 1/4 | 12,9 % | 12,5 % | 12,7 % | 11,8 % | 10,9 % | 11,4 % |
| 2/4 | 13,4 % | 13,1 % | 13,3 % | 12,6 % | 12,0 % | 12,4 % |
| 3/4 | 13,8 % | 13,7 % | 13,8 % | 13,4 % | 13,2 % | 13,3 % |
| 4/4 | 14,2 % | 14,2 % | 14,2 % | 14,2 % | 14,2 % | 14,2 % |

- Chaque réussite monte toujours les mutations (aucune baisse), dans les trois formules et les trois variantes.
- **Le gain est faible** avec le coefficient commun : +1,8 point de 0/4 à 4/4 (Moyenne, P1), +0,8 (Douce), +2,7 (Forte). Le joueur le sentira peu : les formules amortissent volontairement la Luck (racine au plus) pour protéger les gros boosts.
- Piste « progression par caractéristique » (idée de Cantin) : **coefficient au carré pour les seules mutations** (0,36 / 0,49 / 0,64 / 0,81 / 1) → 10,8 → 14,2 % avec P1 (+31 % de mutations entre 0/4 et 4/4). Coût pour un débutant sans crochetage : 14,2 → 10,8 % d'objets mutés, revenu moyen −4,7 % (E[×] 1,193 → 1,137) ; faible à côté de la rareté et du poids (− 35 % environ ensemble avec Moyenne, section 5).
- Variante qui protège les débutants (à arbitrer, elle contredit « 4/4 = référence » pour les mutations seulement) : 0/4 = table naturelle, et les réussites montent au-dessus (4/4 ≈ L = 1,67 → 16,2 % mutés avec P1, revenu +3 %).
- Avec les gros boosts (×14), la progression reste visible : P1 25,5 % (0/4) → 29,4 % (4/4) ; Moyenne² 22,1 % → 29,4 %.

## 5. Simulation jointe rareté × poids × mutation (`B-revenus.csv`, `B-jackpots.csv`)

**Hypothèse provisoire pour la rareté et le poids** (en attendant les tables déterministes des parties A et C) : on garde les **marges de l'ancienne référence** en tirant un ×N **indépendant** pour la rareté et un autre pour le poids (corrélation supprimée, comme le ferait une table déterministe), multipliés par L. Profils : sans crochetage = L 0,6 (Moyenne) ; boosts avec 4/4. Colis : rareté tirée dans `ShelfBoxes.ZoneOdds` de la zone, sans Server Luck sur le stock (pour isoler l'ouverture). « Publié » = vrai chemin d'aujourd'hui (`drawLuckV2` : table du ×N déformée par les boosts, bonus additifs, événement ; mutation × Server Luck), joueur sans crochetage.

### 5.1 Revenu moyen (espérance exacte du poids) rapporté à l'ancienne référence, zones 1 à 6

| Profil | L | P1 | P2 | P3 | Publié |
| --- | --- | --- | --- | --- | --- |
| Sans crochetage / 0/4 | 0,6 | 0,62 à 0,66 | 0,62 à 0,65 | 0,63 à 0,66 | (= ancien) |
| 4/4 sans boost | 1 | 0,86 à 1,01 | idem | idem | 0,98 à 1,03 |
| ×2 permanent | 2 | 1,68 à 1,86 | 1,71 à 1,90 | 1,67 à 1,85 | 1,80 à 2,13 |
| ×3 temporaire | 3 | 2,49 à 2,86 | 2,57 à 2,96 | 2,47 à 2,84 | 2,82 à 3,65 |
| Server ×8 | 8 | 6,6 à 9,2 | 7,0 à 9,9 | 6,4 à 9,0 | **21 à 35** |
| ×2 + ×3 + Server ×8 | 14 | 12 à 19 | 13 à 21 | 12 à 19 | **52 à 92** |
| + événement ×3 | 42 | 48 à 87 | 52 à 94 | 44 à 81 | **145 à 283** |
| Résistance | 200 | 262 à 529 | 259 à 524 | 218 à 440 | — |

- La formule de mutation pèse peu sur la moyenne : entre P1, P2 et P3, l'écart est de ± 8 % à ×42. Ce sont la rareté et le poids qui font l'inflation. La part des mutations se lit directement dans E[×] : à ×42, ×1,45 (P1), ×1,57 (P2), ×1,34 (P3) par rapport à la référence ; aujourd'hui Server ×8 seule donne ×1,98 (100 % mutés).
- Les écarts « publié » ×3 à ×4 plus forts que les propositions viennent de la double prise en compte des boosts dans la table du ×N (partie A) **et** des mutations à 100 %.
- À 4/4 sans boost, la seule suppression de la corrélation ×N rareté ↔ poids coûte jusqu'à −14 % de revenu moyen en zone 6 (0,86) et −5 % en zones 1, 3, 4 : à transmettre aux parties A et C pour le recalage (aucun effet des mutations : elles n'étaient pas corrélées).

### 5.2 Médiane et queue, zone 4 (exemple ; toutes zones dans le CSV)

| Profil | Mode | Médiane | P90 | P99 |
| --- | --- | --- | --- | --- |
| Référence 4/4 | ancien | 13 673 $/s | 1,32 M | 67 M |
| Sans crochetage | P1 | 11 217 | 1,09 M | 44 M |
| Server ×8 | P1 / publié | 37 125 / 85 800 | 7,2 M / 22,6 M | 646 M / 2,0 B |
| Cumul + événement | P1 / publié | 355 982 / 1,44 M | 100 M / 715 M | 9,9 B / 35 B |

### 5.3 Jackpots : mutation × poids extrême × haute rareté (probabilité par ouverture)

Rareté, poids et mutation sont indépendants à L fixé (plus de ×N commun) : la probabilité d'un jackpot est le produit des trois, qui montent chacun avec L. Exemple zone 6 (haute rareté = Mythique) :

| Profil | Mythique × ≥ 2 500 kg × Hacked ou Rainbow | Rainbow × ≥ 50 000 kg (toute rareté) |
| --- | --- | --- |
| Référence 4/4 | 1 sur 1,8 M | 1 sur 4,0 M |
| Sans crochetage (P1) | 1 sur 3,9 M | 1 sur 8,2 M |
| Server ×8 : P1 / P2 / P3 / publié | 1 sur 45 000 / 30 000 / 60 000 / 8 500 | 1 sur 240 000 / 147 000 / 342 000 / — |
| Cumul + événement ×42 : P1 / P2 / P3 / publié | 1 sur 2 070 / 1 290 / 3 460 / 840 | 1 sur 31 000 / 17 000 / 59 000 / — |

- Toutes les propositions font **moins** de jackpots que le publié pour les joueurs boostés.
- Le jackpot extrême est porté par la queue de poids (Pareto, sans plafond jusqu'à 10¹² kg) bien plus que par la mutation (×10 au plus) : pour la référence, 69 à 93 % du revenu moyen vient du 1 % d'objets les plus chers selon la zone (`part_moyenne_top1pct`). Une mutation Rainbow sur un Cosmic n'ajoute qu'un ×10 à un ×10 000 déjà là. Risque d'inflation à traiter côté poids (partie C), pas côté mutations.
- Sur un serveur où tout le monde ouvre avec ×42, un Diamond ou mieux tombe en moyenne toutes les 7 ouvertures avec P1 (toutes les 6 avec P2, toutes les 9 avec P3), contre toutes les 4 aujourd'hui sous Server ×8 (22,5 %).

## 6. Recommandation pour la synthèse : P1, « exposants par effet »

1. **Même règle que le poids** (chance × L^exposant par palier) : une seule idée de la Luck pour tout le jeu, faciles à expliquer et à afficher.
2. **Favorise vraiment les effets rares** sans les banaliser : Rainbow ×2,8 sous Server ×8 (1 sur 177), ×6,5 au cumul ×42 (1 sur 77) ; l'ordre Shiny > Gold > … > Rainbow est gardé à toute Luck (P2 l'inverse).
3. **Jamais systématique** dans la plage réelle : 25 % de mutés sous Server ×8 (100 % aujourd'hui), 40 % à ×42, 50 % vers ×84 ; garde-fou : Luck des mutations bornée à ×100.
4. **Qualité jamais en baisse** (dominance vérifiée) et 4/4 sans boost = exactement la table d'aujourd'hui.
5. Chances **exactes et affichables** effet par effet pour les colonnes Now / After (point 10).

Si Cantin veut des mutations plus spectaculaires pour les gros boosts : P2 (plafond 50 %, Rainbow jusqu'à 2,4 % à ×42). Si la priorité est de garder les mutations rares rares : P3.

Pour le ressenti du crochetage : garder le coefficient commun (Moyenne) donne +1,8 point seulement ; le coefficient au carré pour les seules mutations (+31 % de mutations de 0/4 à 4/4, −4,7 % de revenu pour un débutant) est la piste à présenter à Cantin avec la progression par caractéristique.

## 7. Incohérences et conséquences pour les joueurs qui ont payé

- **Offre vendue (Server Luck ×2, ×4, ×8)** : elle multiplie aujourd'hui les chances de mutation (×8 : 100 % d'objets mutés), mais la vue des chances de l'offre (`ChanceDetails` : rayon et colis) ne montre que les raretés, et le « 1 IN N » donne les chances naturelles. Les chances d'objets payants au hasard réellement changées par l'achat ne sont donc pas toutes montrées : **à signaler à Cantin comme incohérence sur une offre commercialisée** (règle Roblox des paid random items, point 10). Les textes des cartes (« Whole server · 30 min ») ne promettent rien sur les mutations.
- **Réduction d'un avantage vendu** : avec n'importe quelle formule proposée, Server ×8 passe de 100 % à 25 à 26 % d'objets mutés (E[×] 2,36 → 1,40 avec P1). En échange, ×3 Luck et le gamepass ×2 (aucun effet sur les mutations aujourd'hui) en gagnent : ×3 seul 14,2 → 19,1 % ; ×2 seul 14,2 → 17,1 %. Accord de Cantin nécessaire (point 8).
- Comptes restreints par PolicyService : aujourd'hui, ils n'ont pas la Server Luck sur les mutations (`ServerLuckFor`) ; la nouvelle Luck des mutations doit garder la même règle (boosts payants exclus pour eux, crochetage et événement gardés).

## 8. Ce qui est vérifié, supposé, à jouer

- Vérifié automatiquement : inventaire et chemins (lecture du code) ; règle publiée mesurée sur le vrai `Mutations.Roll` ; % exacts, dominance et monotonie des trois formules ; revenus et jackpots avec les vrais modules de rareté, d'objet, de poids et de revenu.
- Supposé : la Luck réelle L (coefficient × boosts × événement) vient des parties A et D ; rareté et poids des propositions approchés par « marges de l'ancienne référence, ×N indépendants, × L » en attendant leurs tables ; stock des rayons sans Server Luck.
- À jouer : rien pour les calculs. Le ressenti (« je vois plus de mutations quand je réussis le crochetage ») relève du Play de Cantin une fois une formule choisie.
