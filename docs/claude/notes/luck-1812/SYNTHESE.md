# Refonte de la Luck : synthèse et trois propositions (demande de Cantin du 18/12)

Étude seulement : rien n'est changé dans `src/`, aucune valeur de jeu, aucun interrupteur, aucune offre. Base `main` à `3660319d`.
Cette synthèse s'appuie sur les quatre études du même dossier : `A-reference.md` (carte du ×N, référence, boosts), `B-mutations.md`, `C-rayons-meilleur-colis.md`, `D-conformite.md`.
Tous les chiffres viennent des vrais modules du jeu (espérances et percentiles exacts ; temps de progression : simulateur sim-v1, 101 parties). Méthode et limites : section 7.

Vocabulaire des tableaux :
- **Ancien** : le jeu avant le crochetage (×N tiré au hasard, sans série). C'est aussi ce qu'a **aujourd'hui** un joueur qui n'a pas la compétence, et un joueur qui réussit 4/4.
- **Publié** : le jeu d'aujourd'hui pour un joueur qui a la compétence (chance recalée : moins de 4/4 = moins bien que l'ancien).
- **×0,68** veut dire « 68 % de l'ancien ». **Rayon** = un colis pris au hasard sur le rayon de la zone.
- **Revenu moyen** : tiré par les rares objets très lourds (un tiers du revenu moyen vient de 0,3 % des ouvertures). **Revenu médian** : l'ouverture ordinaire, ce que le joueur voit le plus souvent.

## 1. Résumé (une page)

### Ce qui est commun aux trois propositions (le socle)

1. **Plus de ×N tiré au hasard.** Luck d'une ouverture = coefficient du crochetage × boosts. Deux joueurs avec les mêmes boosts et les mêmes réussites ont exactement les mêmes chances. Plus de boost compté deux fois.
2. **Sans compétence = 0/4**, exactement. Chaque réussite monte les chances. **4/4 = l'ancien équilibrage** (à 2 % près sur l'ouverture ordinaire, voir compromis 1).
3. **La Luck agit sur trois choses** :
   - la rareté : plus d'objets au-dessus du colis, **et moins de déclassements en dessous** (nouveau) ;
   - le poids : les paliers lourds, comme aujourd'hui ;
   - les mutations (nouveau) : les effets rares montent plus que les courants, sans jamais devenir systématiques (25 % d'objets mutés sous Server ×8, au lieu de 100 % aujourd'hui).
4. **Meilleur colis de la zone** : la Luck y réduit les déclassements. Colis Rare de la zone 3 : 66,8 % de Rare à 4/4, 77,7 % avec ×3 Luck, 85 % avec Server ×8 (aujourd'hui 66,8 % partout).
5. **Rayons sous Server Luck** : ×2, ×4 et ×8 améliorent chacun le rayon, la rareté la plus basse ne disparaît plus. Zone 6, colis Secret en rayon : 0,045 % → 0,08 % / 0,13 % / 0,21 %.
6. **Boosts : une seule règle, tout se multiplie** (×2 permanent × ×3 Luck × Server ×8 = ×48), avec un plafond total à ×50. Chaque achat vaut son étiquette, quel que soit ce que le joueur a déjà.
7. **Caisse exclusive** : sa propre table, séparée de celle des rayons, chances inchangées.
8. `ShelfStepUp` reste à 0,05.

### Les trois propositions : la progression du crochetage

Part de l'ancien équilibrage selon les réussites (sans compétence = colonne 0/4) :

| Proposition | Rareté 0/4 → 4/4 | Poids 0/4 → 4/4 | Mutations 0/4 → 4/4 |
| --- | --- | --- | --- |
| **P1 Douce** | 80 / 85 / 90 / 95 / 100 % | 80 / 85 / 90 / 95 / 100 % | 80 / 85 / 90 / 95 / 100 % |
| **P2 Moyenne** (ta préférence de départ) | 60 / 70 / 80 / 90 / 100 % | 60 / 70 / 80 / 90 / 100 % | 60 / 70 / 80 / 90 / 100 % |
| **P3 Par caractéristique** (recommandée) | 60 / 70 / 80 / 90 / 100 % | 80 / 85 / 90 / 95 / 100 % | 36 / 49 / 64 / 81 / 100 % |

La variante Forte (40 → 100 %) a été simulée et écartée : sans compétence, le revenu moyen tombe à ×0,38 à ×0,47 de l'ancien, comme le pire cas publié aujourd'hui.

### Ancien, publié et les trois propositions en un tableau (zone 3, sans boost)

| | Ancien | Publié | P1 Douce | P2 Moyenne | P3 Par caractéristique |
| --- | --- | --- | --- | --- | --- |
| Sans compétence : revenu moyen / médian | ×1 / ×1 | ×1 / ×1 | ×0,76 / ×0,87 | ×0,58 / ×0,71 | ×0,68 / ×0,75 |
| Compétence, 0/4 | — | ×0,37 / ×0,73 | ×0,76 / ×0,87 | ×0,58 / ×0,71 | ×0,68 / ×0,75 |
| Compétence, 2/4 | — | ×0,69 / ×0,88 | ×0,85 / ×0,94 | ×0,76 / ×0,87 | ×0,81 / ×0,89 |
| Compétence, 4/4 | — | ×1 / ×1 | ×0,95 / ×1,02 | ×0,95 / ×1,02 | ×0,95 / ×1,02 |
| Objets mutés, sans compétence → 4/4 | 14,2 % | 14,2 % | 13,4 → 14,2 % | 12,4 → 14,2 % | 10,8 → 14,2 % |
| Meilleur colis (Rare), part de Rare, 0/4 → 4/4 | 66,8 % | 66,8 % | 64,3 → 66,8 % | 60,9 → 66,8 % | 60,9 → 66,8 % |
| Arrivée en zone 6, joueur qui ne crochète jamais | 19 h 43 | 19 h 43 (compétence à 0/4 : 26 h 21) | 19 h 32 | 23 h 16 | 21 h 46 |
| Arrivée en zone 6, réussite moyenne (hypothèse) | — | 22 h 42 | 20 h 52 | 21 h 46 | 21 h 02 |

Les temps de zone ont une précision d'environ ± 7 % (101 parties) : seuls les écarts de plus d'une heure et demie en zone 6 comptent.

### Ce qui change pour le joueur

- **Joueur sans la compétence** : il perd une partie de ce qu'il a aujourd'hui (c'est la conséquence directe de « sans compétence = 0/4 » et « 4/4 = l'ancien »). P1 : presque rien sur l'ouverture ordinaire. P2 : la plus forte baisse. P3 : entre les deux, la baisse porte surtout sur la rareté et les mutations, peu sur le poids.
- **Joueur qui a la compétence** : il n'est plus puni. Aujourd'hui, un 0/4 lui donne ×0,37 du revenu moyen ; avec les propositions, ×0,58 à ×0,76, et chaque réussite monte de là.
- **Le début du jeu** : les deux colis du tuto gardent leur contenu imposé ; l'arrivée en zone 2 reste à 8 minutes dans tous les cas ; la compétence coûte 6 000 $ au niveau 1 et s'achète dès le début de l'arbre (lu dans `Config/SkillTree`), donc en zone 2.
- **Acheteur de ×3 Luck ou du ×2 permanent** : l'ouverture ordinaire s'améliore (médiane + 23 à + 32 %), les mutations montent enfin avec son boost (14,2 → 17 à 19 %), le meilleur colis réagit ; le revenu moyen baisse un peu (− 6 à − 12 %) parce que le boost n'est plus compté deux fois.
- **Acheteur de Server Luck** : c'est le seul vrai perdant, surtout au ×8 (section 5).

### Recommandation : P3, par caractéristique

1. **Chaque réussite se voit tout de suite** là où le joueur regarde : la rareté (60 → 100 %) et les mutations (objets mutés + 31 % entre 0/4 et 4/4, Rainbow exactement 60 / 70 / 80 / 90 / 100 %). Avec P1, une réussite ne vaut que + 5 % ; avec P2, les mutations ne bougent que de 12,4 à 14,2 %.
2. **Le débutant est mieux protégé qu'avec P2** : le poids, qui fait l'essentiel du revenu moyen, ne perd que 20 % (revenu moyen ×0,66 à ×0,75 au lieu de ×0,56 à ×0,64 ; temps de zone 6 + 10 % au pire au lieu de + 18 %).
3. **Le compteur spectaculaire garde un sens simple** : il suit le coefficient de rareté (60 → 100 %), les autres caractéristiques restent derrière, dans la vue « Odds ».
4. Si tu préfères un seul chiffre à expliquer : **P2**. Si la priorité absolue est de ne rien retirer au joueur sans compétence : **P1**, mais le crochetage se sentira peu.

### Accords à te demander avant tout code

| # | Sujet | Ce qu'il faut trancher |
| --- | --- | --- |
| 1 | Progression du crochetage | P1, P2 ou P3 ; dans tous les cas le joueur sans compétence perd par rapport à aujourd'hui (tableau ci-dessus) |
| 2 | **Server Luck ×2 / ×4 / ×8 (19 / 49 / 99 R$)** | Leur avantage baisse nettement (zone 3, revenu moyen : ×3,6 → ×2,3 ; ×11,8 → ×6,0 ; ×49 → ×16). Trois causes, toutes demandées : boost compté une fois, mutations plus à 100 %, rareté la plus basse gardée en rayon. Détail et pistes de compensation en section 5 |
| 3 | ×3 Luck (79 R$) et ×2 permanent (199 R$, achat définitif) | Revenu moyen − 12 % et − 6 % (les deux ensemble − 28 %), médian + 29 % et + 23 %, mutations en plus |
| 4 | Règle de cumul | « Tout se multiplie, plafond ×50 » (recommandé) ou « personnel + serveur » comme aujourd'hui (les cumuls perdent alors 50 à 75 %) |
| 5 | 4/4 un peu sous l'ancien en revenu moyen | − 2,5 à − 6 % selon la zone : ce sont les jackpots « rareté et poids ensemble » de l'ancien ×N, irrécupérables sans surpayer l'ouverture ordinaire |
| 6 | Deux écarts déjà en vente, indépendants de la refonte (étude D) | Le ×2 Luck permanent n'a aucun bouton « Odds » ; les colonnes Now / After ne tiennent pas compte du crochetage. À corriger avec la refonte ou avant |

## 2. Tableaux de comparaison

### 2.1 Crochetage, sans boost : revenu moyen / médian du rayon par rapport à l'ancien (zone 1 · zone 3 · zone 6)

| Réussites | Publié (compétence) | P1 Douce | P2 Moyenne | P3 Par caractéristique | Forte (écartée) |
| --- | --- | --- | --- | --- | --- |
| 0/4 | ×0,39 / ×0,83 · ×0,37 / ×0,73 · ×0,37 / ×0,68 | ×0,80 / ×0,97 · ×0,76 / ×0,87 · ×0,75 / ×0,86 | ×0,64 / ×0,92 · ×0,58 / ×0,71 · ×0,56 / ×0,70 | ×0,75 / ×0,95 · ×0,68 / ×0,75 · ×0,66 / ×0,74 | ×0,47 / ×0,87 · ×0,40 / ×0,53 · ×0,38 / ×0,53 |
| 1/4 | ×0,56 / ×0,89 · ×0,54 / ×0,82 · ×0,53 / ×0,78 | ×0,84 / ×0,98 · ×0,81 / ×0,91 · ×0,79 / ×0,90 | ×0,72 / ×0,95 · ×0,67 / ×0,79 · ×0,65 / ×0,78 | ×0,80 / ×0,96 · ×0,75 / ×0,82 · ×0,73 / ×0,81 | ×0,60 / ×0,91 · ×0,53 / ×0,67 · ×0,51 / ×0,66 |
| 2/4 | ×0,71 / ×0,93 · ×0,69 / ×0,88 · ×0,69 / ×0,86 | ×0,89 / ×0,99 · ×0,85 / ×0,94 · ×0,84 / ×0,94 | ×0,80 / ×0,97 · ×0,76 / ×0,87 · ×0,75 / ×0,86 | ×0,86 / ×0,98 · ×0,81 / ×0,89 · ×0,80 / ×0,88 | ×0,72 / ×0,95 · ×0,67 / ×0,79 · ×0,65 / ×0,78 |
| 3/4 | ×0,86 / ×0,97 · ×0,85 / ×0,94 · ×0,84 / ×0,94 | ×0,93 / ×1,00 · ×0,90 / ×0,98 · ×0,89 / ×0,98 | ×0,89 / ×0,99 · ×0,85 / ×0,94 · ×0,84 / ×0,94 | ×0,91 / ×1,00 · ×0,88 / ×0,95 · ×0,87 / ×0,95 | ×0,84 / ×0,98 · ×0,81 / ×0,91 · ×0,79 / ×0,90 |
| 4/4 | ×1,00 / ×1,00 · ×1,00 / ×1,00 · ×1,00 / ×1,00 | ×0,97 / ×1,01 · ×0,95 / ×1,02 · ×0,94 / ×1,02 | ×0,97 / ×1,01 · ×0,95 / ×1,02 · ×0,94 / ×1,02 | ×0,97 / ×1,01 · ×0,95 / ×1,02 · ×0,94 / ×1,02 | ×0,97 / ×1,01 · ×0,95 / ×1,02 · ×0,94 / ×1,02 |
| Réussite moyenne, hyp. niveau 1 | ×0,68 / ×0,92 · ×0,67 / ×0,86 · ×0,66 / ×0,83 | ×0,88 / ×0,99 · ×0,85 / ×0,93 · ×0,83 / ×0,94 | ×0,79 / ×0,96 · ×0,74 / ×0,85 · ×0,73 / ×0,84 | ×0,85 / ×0,98 · ×0,80 / ×0,87 · ×0,79 / ×0,86 | ×0,70 / ×0,94 · ×0,65 / ×0,75 · ×0,63 / ×0,74 |
| Réussite moyenne, hyp. niveau 5 | ×0,81 / ×0,95 · ×0,80 / ×0,91 · ×0,80 / ×0,90 | ×0,91 / ×1,00 · ×0,89 / ×0,97 · ×0,88 / ×0,97 | ×0,86 / ×0,98 · ×0,83 / ×0,91 · ×0,82 / ×0,91 | ×0,90 / ×0,99 · ×0,86 / ×0,92 · ×0,85 / ×0,93 | ×0,81 / ×0,97 · ×0,77 / ×0,85 · ×0,76 / ×0,84 |

« Réussite moyenne » : hypothèse, pas une mesure (aucune donnée de jeu). Niveau 1 : 85 / 70 / 50 / 30 % de réussite aux tests 1 à 4, soit 0/4 15 %, 1/4 25 %, 2/4 30 %, 3/4 21 %, 4/4 9 %. Niveau 5 : 90 / 85 / 80 / 70 %, soit 43 % de 4/4.

La médiane bouge beaucoup dans les zones 3 à 6 parce que la moitié des objets y sont de la rareté la plus basse : un petit déplacement de rareté fait passer l'objet médian d'une rareté à l'autre.

### 2.2 Revenus de l'objet sorti, en $/s (rayon, sans boost)

**Zone 1** (un colis pris au hasard sur le rayon, $/s de l'objet sorti)

| Fonctionnement | Moyen | P10 | Médian | P75 | P90 | P99 |
| --- | --- | --- | --- | --- | --- | --- |
| Ancien (avant crochetage) = publié sans compétence | 49,9 | 0,402 | 2,11 | 6,23 | 27 | 801 |
| Publié, compétence, 0/4 | 19,4 | 0,367 | 1,75 | 4,26 | 12,7 | 223 |
| Publié, compétence, 2/4 | 35,4 | 0,389 | 1,96 | 5,38 | 20,2 | 530 |
| Publié, compétence, réussite moyenne (hyp.) | 33,9 | 0,386 | 1,93 | 5,2 | 19,1 | 497 |
| P1 Douce, sans compétence ou 0/4 | 40 | 0,396 | 2,04 | 5,85 | 23,8 | 644 |
| P2 Moyenne, sans compétence ou 0/4 | 31,8 | 0,386 | 1,95 | 5,32 | 19,8 | 492 |
| P3 Par caractéristique, sans compétence ou 0/4 | 37,4 | 0,389 | 1,99 | 5,63 | 22,6 | 617 |
| P1, réussite moyenne (hyp.) | 43,8 | 0,4 | 2,09 | 6,09 | 25,6 | 712 |
| P2, réussite moyenne (hyp.) | 39,3 | 0,395 | 2,03 | 5,79 | 23,4 | 631 |
| P3, réussite moyenne (hyp.) | 42,3 | 0,396 | 2,06 | 5,97 | 24,9 | 697 |
| P1, P2, P3 : 4/4 | 48,2 | 0,404 | 2,13 | 6,37 | 27,8 | 791 |

**Zone 3** (un colis pris au hasard sur le rayon, $/s de l'objet sorti)

| Fonctionnement | Moyen | P10 | Médian | P75 | P90 | P99 |
| --- | --- | --- | --- | --- | --- | --- |
| Ancien (avant crochetage) = publié sans compétence | 65,4 K | 61 | 1,08 K | 5,16 K | 22,3 K | 775 K |
| Publié, compétence, 0/4 | 24,5 K | 55 | 785 | 3,93 K | 12,2 K | 228 K |
| Publié, compétence, 2/4 | 45,5 K | 58,7 | 955 | 4,63 K | 17,3 K | 481 K |
| Publié, compétence, réussite moyenne (hyp.) | 43,6 K | 58,1 | 931 | 4,52 K | 16,4 K | 445 K |
| P1 Douce, sans compétence ou 0/4 | 49,7 K | 58,5 | 937 | 4,75 K | 19,2 K | 582 K |
| P2 Moyenne, sans compétence ou 0/4 | 37,8 K | 55,2 | 766 | 4,22 K | 15,5 K | 404 K |
| P3 Par caractéristique, sans compétence ou 0/4 | 44,5 K | 55,8 | 805 | 4,4 K | 17,2 K | 518 K |
| P1, réussite moyenne (hyp.) | 55,3 K | 59,9 | 1,01 K | 4,97 K | 20,9 K | 664 K |
| P2, réussite moyenne (hyp.) | 48,8 K | 58,1 | 916 | 4,69 K | 18,8 K | 566 K |
| P3, réussite moyenne (hyp.) | 52,4 K | 58,4 | 938 | 4,79 K | 19,9 K | 630 K |
| P1, P2, P3 : 4/4 | 62 K | 61,3 | 1,1 K | 5,24 K | 22,9 K | 769 K |

**Zone 6** (un colis pris au hasard sur le rayon, $/s de l'objet sorti)

| Fonctionnement | Moyen | P10 | Médian | P75 | P90 | P99 |
| --- | --- | --- | --- | --- | --- | --- |
| Ancien (avant crochetage) = publié sans compétence | 487 B | 38 M | 841 M | 8 B | 70,7 B | 2,31 T |
| Publié, compétence, 0/4 | 179 B | 34,2 M | 568 M | 5,28 B | 49,7 B | 894 B |
| Publié, compétence, 2/4 | 336 B | 36,5 M | 722 M | 6,82 B | 61,5 B | 1,63 T |
| Publié, compétence, réussite moyenne (hyp.) | 322 B | 36,2 M | 699 M | 6,61 B | 59,9 B | 1,54 T |
| P1 Douce, sans compétence ou 0/4 | 363 B | 36,8 M | 723 M | 6,92 B | 63,3 B | 1,85 T |
| P2 Moyenne, sans compétence ou 0/4 | 272 B | 35 M | 586 M | 5,66 B | 54,1 B | 1,42 T |
| P3 Par caractéristique, sans compétence ou 0/4 | 320 B | 35,4 M | 621 M | 6,04 B | 57,4 B | 1,66 T |
| P1, réussite moyenne (hyp.) | 406 B | 37,5 M | 787 M | 7,47 B | 67,2 B | 2,05 T |
| P2, réussite moyenne (hyp.) | 356 B | 36,6 M | 705 M | 6,78 B | 62,4 B | 1,81 T |
| P3, réussite moyenne (hyp.) | 383 B | 36,8 M | 727 M | 7 B | 64,1 B | 1,94 T |
| P1, P2, P3 : 4/4 | 458 B | 38,3 M | 857 M | 8,14 B | 71,6 B | 2,33 T |

Zones 2, 4 et 5 : section 7.3.

### 2.3 Par type de colis : revenu moyen / médian par rapport à l'ancien (sans boost)

| Zone | Colis | Ancien, $/s (moyen / médian) | Publié, compétence, 0/4 | P1 à 0/4 | P2 à 0/4 | P3 à 0/4 | P1, P2, P3 à 4/4 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Commun | 37,5 / 2,03 | ×0,38 / ×0,84 | ×0,79 / ×0,97 | ×0,63 / ×0,93 | ×0,74 / ×0,95 | ×0,95 / ×1,01 |
| 1 | Peu commun | 450 / 25 | ×0,42 / ×0,84 | ×0,83 / ×0,92 | ×0,65 / ×0,81 | ×0,77 / ×0,84 | ×1,00 / ×1,01 |
| 2 | Commun | 337 / 16,8 | ×0,36 / ×0,84 | ×0,76 / ×0,97 | ×0,60 / ×0,93 | ×0,71 / ×0,95 | ×0,93 / ×1,01 |
| 2 | Peu commun | 6,63 K / 262 | ×0,35 / ×0,84 | ×0,73 / ×0,92 | ×0,55 / ×0,81 | ×0,64 / ×0,83 | ×0,92 / ×1,01 |
| 2 | Rare | 106 K / 5,17 K | ×0,42 / ×0,86 | ×0,82 / ×0,90 | ×0,64 / ×0,77 | ×0,75 / ×0,79 | ×1,00 / ×1,01 |
| 3 | Commun | 3,37 K / 168 | ×0,36 / ×0,84 | ×0,76 / ×0,97 | ×0,60 / ×0,93 | ×0,71 / ×0,95 | ×0,93 / ×1,01 |
| 3 | Peu commun | 66,3 K / 2,62 K | ×0,35 / ×0,84 | ×0,73 / ×0,92 | ×0,55 / ×0,81 | ×0,64 / ×0,83 | ×0,92 / ×1,01 |
| 3 | Rare | 1,06 M / 51,7 K | ×0,42 / ×0,86 | ×0,82 / ×0,90 | ×0,64 / ×0,77 | ×0,75 / ×0,79 | ×1,00 / ×1,01 |
| 4 | Commun | 33,9 K / 1,68 K | ×0,36 / ×0,84 | ×0,76 / ×0,97 | ×0,60 / ×0,93 | ×0,70 / ×0,95 | ×0,93 / ×1,01 |
| 4 | Peu commun | 704 K / 26,2 K | ×0,34 / ×0,84 | ×0,71 / ×0,92 | ×0,53 / ×0,81 | ×0,62 / ×0,83 | ×0,91 / ×1,01 |
| 4 | Rare | 14,1 M / 507 K | ×0,36 / ×0,85 | ×0,73 / ×0,90 | ×0,54 / ×0,76 | ×0,64 / ×0,78 | ×0,93 / ×1,01 |
| 4 | Épique | 225 M / 10,6 M | ×0,42 / ×0,86 | ×0,82 / ×0,89 | ×0,64 / ×0,76 | ×0,75 / ×0,78 | ×1,00 / ×1,01 |
| 5 | Peu commun | 9,72 M / 423 K | ×0,34 / ×0,83 | ×0,73 / ×0,97 | ×0,56 / ×0,93 | ×0,66 / ×0,95 | ×0,91 / ×1,01 |
| 5 | Rare | 177 M / 6,57 M | ×0,34 / ×0,84 | ×0,71 / ×0,92 | ×0,53 / ×0,81 | ×0,62 / ×0,83 | ×0,91 / ×1,01 |
| 5 | Épique | 3,54 B / 129 M | ×0,36 / ×0,85 | ×0,73 / ×0,90 | ×0,54 / ×0,77 | ×0,64 / ×0,78 | ×0,93 / ×1,01 |
| 5 | Légendaire | 55,8 B / 2,6 B | ×0,42 / ×0,86 | ×0,82 / ×0,89 | ×0,64 / ×0,75 | ×0,75 / ×0,77 | ×1,00 / ×1,01 |
| 6 | Rare | 2,45 B / 106 M | ×0,34 / ×0,83 | ×0,73 / ×0,97 | ×0,56 / ×0,93 | ×0,66 / ×0,95 | ×0,91 / ×1,01 |
| 6 | Épique | 45 B / 1,66 B | ×0,34 / ×0,84 | ×0,71 / ×0,92 | ×0,53 / ×0,81 | ×0,62 / ×0,83 | ×0,91 / ×1,01 |
| 6 | Légendaire | 952 B / 31,6 B | ×0,34 / ×0,84 | ×0,71 / ×0,90 | ×0,52 / ×0,76 | ×0,61 / ×0,78 | ×0,91 / ×1,01 |
| 6 | Mythique | 20 T / 673 B | ×0,35 / ×0,85 | ×0,72 / ×0,89 | ×0,53 / ×0,75 | ×0,63 / ×0,77 | ×0,92 / ×1,01 |
| 6 | Secret | 343 T / 15,5 T | ×0,42 / ×0,87 | ×0,82 / ×0,89 | ×0,64 / ×0,72 | ×0,75 / ×0,75 | ×1,00 / ×1,01 |

Lecture : dans le meilleur colis de chaque zone, le 4/4 retrouve exactement l'ancien (×1,00). Dans les autres, il manque 5 à 9 % de revenu moyen (compromis 1). Sans compétence, la baisse est la même dans tous les colis d'une proposition, à quelques points près.

### 2.4 Boosts, zone 3 : revenu moyen / médian / P99 du rayon par rapport à l'ancien joueur sans boost

**Zone 3** : revenu moyen / médian / P99 du rayon, rapportés à l'ancien joueur sans boost

| Boost | Ancien = publié sans compétence (ou 4/4) | Publié, compétence, réussite moyenne (hyp.) | Proposé à 4/4 (P1, P2, P3) | Proposé, P2 à 0/4 | Proposé, P3 à 0/4 | Proposé, P2, réussite moyenne (hyp.) |
| --- | --- | --- | --- | --- | --- | --- |
| ×2 Luck permanent | ×2,1 / ×1,3 / ×2,2 | ×1,5 / ×1,1 / ×1,5 | ×2,0 / ×1,6 / ×2,3 | ×1,1 / ×1,2 / ×1,3 | ×1,4 / ×1,2 / ×1,6 | ×1,5 / ×1,4 / ×1,7 |
| ×3 Luck 30 min | ×3,6 / ×1,5 / ×3,5 | ×2,7 / ×1,3 / ×2,7 | ×3,2 / ×2,0 / ×3,5 | ×1,8 / ×1,5 / ×2,0 | ×2,1 / ×1,6 / ×2,5 | ×2,4 / ×1,7 / ×2,7 |
| ×3 + ×2 permanent | ×10,4 / ×2,3 / ×10,5 | ×9,0 / ×2,0 / ×8,4 | ×7,5 / ×3,0 / ×7,5 | ×3,9 / ×2,2 / ×4,1 | ×4,6 / ×2,3 / ×4,8 | ×5,5 / ×2,5 / ×5,5 |
| Server ×2 | ×3,6 / ×3,2 / ×3,8 | ×2,6 / ×2,9 / ×2,7 | ×2,3 / ×1,9 / ×2,6 | ×1,4 / ×1,5 / ×1,5 | ×1,6 / ×1,5 / ×1,9 | ×1,8 / ×1,7 / ×2,0 |
| Server ×4 | ×11,8 / ×5,1 / ×11,6 | ×9,5 / ×4,6 / ×9,0 | ×6,0 / ×3,2 / ×5,9 | ×3,4 / ×2,5 / ×3,5 | ×4,0 / ×2,6 / ×4,1 | ×4,5 / ×2,8 / ×4,6 |
| Server ×8 | ×49,2 / ×11,7 / ×96,9 | ×44,1 / ×10,3 / ×82,9 | ×16,2 / ×5,9 / ×21,3 | ×8,6 / ×4,1 / ×8,7 | ×10,1 / ×4,4 / ×10,6 | ×12,0 / ×4,8 / ×13,3 |
| ×2 permanent + Server ×8 | ×72,7 / ×15,4 / ×153,3 | ×66,8 / ×13,6 / ×141,5 | ×39,7 / ×12,4 / ×76,5 | ×20,4 / ×7,0 / ×31,0 | ×23,5 / ×7,9 / ×39,9 | ×29,0 / ×9,1 / ×52,1 |
| ×3 + Server ×8 | ×85,9 / ×17,9 / ×178,8 | ×79,7 / ×15,7 / ×167,9 | ×67,9 / ×24,2 / ×125,3 | ×34,6 / ×10,9 / ×65,3 | ×39,4 / ×12,8 / ×77,3 | ×49,4 / ×15,6 / ×94,7 |
| cumul ×3 + ×2 perm + Server ×8 | ×131,4 / ×29,4 / ×251,5 | ×124,4 / ×25,6 / ×242,1 | ×165,0 / ×92,5 / ×267,4 | ×86,3 / ×34,6 / ×154,5 | ×95,6 / ×43,9 / ×165,6 | ×121,8 / ×56,6 / ×208,3 |
| cumul + événement ×3 | ×381,2 / ×206,3 / ×512,5 | ×373,4 / ×192,3 / ×506,3 | ×173,5 / ×100,0 / ×278,4 | ×91,0 / ×37,4 / ×161,8 | ×100,6 / ×47,4 / ×172,8 | ×128,3 / ×61,2 / ×217,6 |
| événement ×3 seul | ×2,9 / ×1,5 / ×3,1 | ×2,1 / ×1,3 / ×2,2 | ×3,2 / ×2,0 / ×3,5 | ×1,8 / ×1,5 / ×2,0 | ×2,1 / ×1,6 / ×2,5 | ×2,4 / ×1,7 / ×2,7 |

Zones 1 et 6 : section 7.4. Le Server Luck compte ici tous ses effets (rayon regarni sous le boost, contenu, poids, mutations).

### 2.5 Mutations par catégorie (en %, identiques dans toutes les zones)

| Profil | Objets mutés | Shiny | Gold | Neon | Diamond | Glitch | Hacked | Rainbow | Revenu moyen |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Ancien et publié, sans Server Luck (tout joueur) | 14,2 % | 6,00 | 3,00 | 2,00 | 1,50 | 1,00 | 0,50 | 0,20 | ×1,193 |
| P1 à 0/4 | 13,4 % | 5,74 | 2,84 | 1,87 | 1,39 | 0,92 | 0,45 | 0,18 | ×1,179 |
| P2 à 0/4 | 12,4 % | 5,42 | 2,64 | 1,72 | 1,25 | 0,81 | 0,40 | 0,15 | ×1,163 |
| P2 à 2/4 | 13,4 % | 5,74 | 2,84 | 1,87 | 1,39 | 0,92 | 0,45 | 0,18 | ×1,179 |
| P3 à 0/4 | 10,8 % | 4,89 | 2,32 | 1,47 | 1,05 | 0,67 | 0,32 | 0,12 | ×1,137 |
| P3 à 1/4 | 11,8 % | 5,20 | 2,51 | 1,61 | 1,17 | 0,75 | 0,36 | 0,14 | ×1,152 |
| P3 à 2/4 | 12,6 % | 5,49 | 2,68 | 1,75 | 1,28 | 0,84 | 0,41 | 0,16 | ×1,166 |
| P3 à 3/4 | 13,4 % | 5,75 | 2,85 | 1,88 | 1,39 | 0,92 | 0,46 | 0,18 | ×1,180 |
| Propositions à 4/4 | 14,2 % | 6,00 | 3,00 | 2,00 | 1,50 | 1,00 | 0,50 | 0,20 | ×1,193 |
| Proposé, ×2 permanent, 4/4 | 17,1 % | 6,89 | 3,57 | 2,46 | 1,91 | 1,32 | 0,68 | 0,28 | ×1,244 |
| Proposé, ×3 Luck, 4/4 | 19,1 % | 7,47 | 3,95 | 2,78 | 2,20 | 1,55 | 0,82 | 0,35 | ×1,281 |
| Publié, Server ×2 | 28,4 % | 12,00 | 6,00 | 4,00 | 3,00 | 2,00 | 1,00 | 0,40 | ×1,386 |
| Proposé, Server ×2, 4/4 | 17,1 % | 6,89 | 3,57 | 2,46 | 1,91 | 1,32 | 0,68 | 0,28 | ×1,244 |
| Publié, Server ×4 | 56,8 % | 24,00 | 12,00 | 8,00 | 6,00 | 4,00 | 2,00 | 0,80 | ×1,772 |
| Proposé, Server ×4, 4/4 | 20,7 % | 7,92 | 4,24 | 3,03 | 2,44 | 1,74 | 0,93 | 0,40 | ×1,311 |
| Publié, Server ×8 | 100,0 % | 42,25 | 21,13 | 14,09 | 10,56 | 7,04 | 3,52 | 1,41 | ×2,359 |
| Proposé, Server ×8, 4/4 | 25,1 % | 9,09 | 5,04 | 3,73 | 3,11 | 2,30 | 1,27 | 0,57 | ×1,398 |
| Proposé, cumul ×48, 4/4 | 42,1 % | 13,01 | 7,90 | 6,39 | 5,82 | 4,70 | 2,85 | 1,39 | ×1,765 |
| Proposé, cumul + événement (plafond ×50), 4/4 | 42,6 % | 13,12 | 7,98 | 6,47 | 5,90 | 4,78 | 2,91 | 1,41 | ×1,776 |

Les propositions font monter les mutations avec **tous** les boosts (aujourd'hui : Server Luck seule) et avec le crochetage. Elles ne deviennent jamais systématiques : 42 % d'objets mutés au plus gros cumul, Rainbow 1 sur 71 au mieux.

### 2.6 « Objet intéressant » après 5, 10 et 20 ouvertures

Définition retenue : un objet de la meilleure rareté de la zone, **ou** de 250 kg et plus (Huge et au-dessus), **ou** avec une mutation Diamond ou mieux.

| Profil | Zone | Par ouverture | Après 5 | Après 10 | Après 20 |
| --- | --- | --- | --- | --- | --- |
| Ancien, sans boost | 3 | 11,0 % | 44 % | 69 % | 90 % |
| Ancien, sans boost | 6 | 9,3 % | 39 % | 62 % | 86 % |
| Publié, compétence, 0/4 | 3 | 7,4 % | 32 % | 54 % | 79 % |
| Publié, compétence, 0/4 | 6 | 6,0 % | 27 % | 46 % | 71 % |
| Publié, compétence, réussite moyenne (hyp.) | 3 | 9,3 % | 38 % | 62 % | 86 % |
| Publié, compétence, réussite moyenne (hyp.) | 6 | 7,7 % | 33 % | 55 % | 80 % |
| P1 à 0/4 | 3 | 10,1 % | 41 % | 65 % | 88 % |
| P1 à 0/4 | 6 | 8,5 % | 36 % | 59 % | 83 % |
| P2 à 0/4 | 3 | 8,9 % | 37 % | 60 % | 84 % |
| P2 à 0/4 | 6 | 7,4 % | 32 % | 54 % | 79 % |
| P3 à 0/4 | 3 | 9,2 % | 38 % | 62 % | 85 % |
| P3 à 0/4 | 6 | 7,8 % | 33 % | 55 % | 80 % |
| P2 à 2/4 | 3 | 10,1 % | 41 % | 65 % | 88 % |
| P2 à 2/4 | 6 | 8,5 % | 36 % | 59 % | 83 % |
| P3 à 2/4 | 3 | 10,2 % | 42 % | 66 % | 88 % |
| P3 à 2/4 | 6 | 8,6 % | 36 % | 59 % | 84 % |
| Propositions à 4/4 | 3 | 11,2 % | 45 % | 69 % | 91 % |
| Propositions à 4/4 | 6 | 9,4 % | 39 % | 63 % | 86 % |
| Ancien, ×3 Luck | 3 | 17,3 % | 61 % | 85 % | 98 % |
| Ancien, ×3 Luck | 6 | 14,5 % | 54 % | 79 % | 96 % |
| Proposé, ×3 Luck, 4/4 | 3 | 18,6 % | 64 % | 87 % | 98 % |
| Proposé, ×3 Luck, 4/4 | 6 | 15,6 % | 57 % | 82 % | 97 % |
| Ancien, Server ×8 | 3 | 45,6 % | 95 % | 100 % | 100 % |
| Ancien, Server ×8 | 6 | 38,9 % | 92 % | 99 % | 100 % |
| Proposé, Server ×8, 4/4 | 3 | 32,6 % | 86 % | 98 % | 100 % |
| Proposé, Server ×8, 4/4 | 6 | 24,5 % | 75 % | 94 % | 100 % |
| Ancien, cumul + événement | 3 | 72,4 % | 100 % | 100 % | 100 % |
| Ancien, cumul + événement | 6 | 57,7 % | 99 % | 100 % | 100 % |
| Proposé, cumul + événement, 4/4 | 3 | 67,0 % | 100 % | 100 % | 100 % |
| Proposé, cumul + événement, 4/4 | 6 | 50,1 % | 97 % | 100 % | 100 % |

### 2.7 Temps de progression entre les zones (premier braquage réussi dans la zone, médiane)

| Cas (joueur moyen, sans boost, 101 parties) | Zone 2 | Zone 3 | Zone 4 | Zone 5 | Zone 6 |
| --- | --- | --- | --- | --- | --- |
| Ancien = publié sans compétence | 8 min | 35 min | 1 h 37 | 6 h 01 | 19 h 43 |
| Publié, compétence, 0/4 toujours | 8 min | 43 min | 1 h 51 | 7 h 21 | 26 h 21 |
| Publié, compétence, hyp. niveau 1 | 8 min | 41 min | 1 h 41 | 6 h 41 | 22 h 42 |
| Publié, compétence, hyp. niveau 5 | 8 min | 36 min | 1 h 42 | 6 h 29 | 21 h 41 |
| P1 Douce, sans compétence (0/4) | 8 min | 36 min | 1 h 41 | 6 h 01 | 19 h 32 |
| P1 Douce, hyp. niveau 1 | 8 min | 41 min | 1 h 41 | 6 h 11 | 20 h 52 |
| P2 Moyenne, sans compétence (0/4) | 8 min | 42 min | 1 h 45 | 6 h 31 | 23 h 16 |
| P2 Moyenne, hyp. niveau 1 | 8 min | 41 min | 1 h 43 | 6 h 21 | 21 h 46 |
| P2 Moyenne, hyp. niveau 5 | 8 min | 36 min | 1 h 41 | 6 h 01 | 21 h 35 |
| P3 Par caractéristique, sans compétence (0/4) | 8 min | 42 min | 1 h 42 | 6 h 04 | 21 h 46 |
| P3 Par caractéristique, hyp. niveau 1 | 8 min | 41 min | 1 h 41 | 6 h 01 | 21 h 02 |
| Forte, sans compétence (0/4) | 8 min | 46 min | 1 h 51 | 7 h 11 | 26 h 16 |
| Forte, hyp. niveau 1 | 8 min | 41 min | 1 h 45 | 6 h 46 | 22 h 31 |
| Propositions, 4/4 toujours | 8 min | 36 min | 1 h 41 | 5 h 59 | 18 h 21 |

- Simulateur sim-v1, joueur moyen, sans boost, PROD ; seul le tirage du colis change d'une ligne à l'autre.
- Précision : environ ± 7 %. Preuve : « 4/4 toujours » donne 18 h 21 et l'ancien 19 h 43 alors que leurs tirages sont presque identiques.
- Ce qui ressort vraiment : zone 2 inchangée partout ; P1 ne change rien ; P2 et P3 sans jamais crocheter coûtent environ 7 minutes en zone 3 et 2 à 3 h 30 en zone 6 ; Forte et le publié à 0/4 coûtent 6 h 30 en zone 6.
- Un joueur réel achète la compétence en zone 2 (6 000 $) : sa ligne est « réussite moyenne », pas « sans compétence ».

## 3. Exemples concrets d'objets, avec leurs vraies chances

Chance que l'objet sorte d'une ouverture (rareté × part de l'objet dans sa rareté). Le poids et la mutation se tirent ensuite, à part.

**Zone 3, un colis pris au hasard sur le rayon**

| Objet (rareté) | Revenu à 10 kg | Ancien | Publié, compétence, 0/4 | P1 à 0/4 | P2 à 0/4 | P3 à 0/4 | Propositions à 4/4 | Publié, ×3 Luck | Proposé, ×3 Luck, 4/4 | Publié, Server ×8 | Proposé, Server ×8, 4/4 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Glass Ornament (Commun) | 100 $/s | 14,30 % | 14,40 % | 14,75 % | 15,34 % | 15,34 % | 14,30 % | 14,00 % | 12,36 % | 6,67 % | 6,94 % |
| Snow Globe (Peu commun) | 2,5 K $/s | 13,82 % | 13,85 % | 13,43 % | 12,89 % | 12,89 % | 13,82 % | 13,70 % | 15,29 % | 18,61 % | 18,53 % |
| Decorated Tree (Rare) | 62,5 K $/s | 0,56 % | 0,43 % | 0,51 % | 0,45 % | 0,45 % | 0,56 % | 0,98 % | 1,03 % | 3,40 % | 3,20 % |
| Santa's Sleigh (Rare) | 83,2 K $/s | 0,42 % | 0,32 % | 0,38 % | 0,34 % | 0,34 % | 0,42 % | 0,74 % | 0,77 % | 2,55 % | 2,41 % |

**Zone 3, colis Peu commun**

| Objet (rareté) | Revenu à 10 kg | Ancien | Publié, compétence, 0/4 | P1 à 0/4 | P2 à 0/4 | P3 à 0/4 | Propositions à 4/4 | Publié, ×3 Luck | Proposé, ×3 Luck, 4/4 | Publié, Server ×8 | Proposé, Server ×8, 4/4 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Glass Ornament (Commun) | 100 $/s | 7,49 % | 7,54 % | 8,13 % | 9,01 % | 9,01 % | 7,49 % | 7,32 % | 4,76 % | 6,79 % | 2,95 % |
| Snow Globe (Peu commun) | 2,5 K $/s | 20,92 % | 21,07 % | 20,34 % | 19,51 % | 19,51 % | 20,92 % | 20,45 % | 23,03 % | 18,98 % | 23,32 % |
| Decorated Tree (Rare) | 62,5 K $/s | 0,27 % | 0,0747 % | 0,21 % | 0,15 % | 0,15 % | 0,27 % | 0,91 % | 0,89 % | 2,91 % | 2,41 % |
| Santa's Sleigh (Rare) | 83,2 K $/s | 0,20 % | 0,0561 % | 0,16 % | 0,11 % | 0,11 % | 0,20 % | 0,69 % | 0,67 % | 2,19 % | 1,81 % |

**Zone 3, colis Rare**

| Objet (rareté) | Revenu à 10 kg | Ancien | Publié, compétence, 0/4 | P1 à 0/4 | P2 à 0/4 | P3 à 0/4 | Propositions à 4/4 | Publié, ×3 Luck | Proposé, ×3 Luck, 4/4 | Publié, Server ×8 | Proposé, Server ×8, 4/4 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Glass Ornament (Commun) | 100 $/s | 2,70 % | 2,70 % | 2,90 % | 3,18 % | 3,18 % | 2,70 % | 2,70 % | 1,81 % | 2,70 % | 1,21 % |
| Snow Globe (Peu commun) | 2,5 K $/s | 6,83 % | 6,83 % | 7,34 % | 8,04 % | 8,04 % | 6,83 % | 6,83 % | 4,58 % | 6,83 % | 3,07 % |
| Decorated Tree (Rare) | 62,5 K $/s | 19,16 % | 19,16 % | 18,43 % | 17,47 % | 17,47 % | 19,16 % | 19,16 % | 22,28 % | 19,16 % | 24,39 % |
| Santa's Sleigh (Rare) | 83,2 K $/s | 14,39 % | 14,39 % | 13,85 % | 13,12 % | 13,12 % | 14,39 % | 14,39 % | 16,74 % | 14,39 % | 18,33 % |

**Zone 6, un colis pris au hasard sur le rayon**

| Objet (rareté) | Revenu à 10 kg | Ancien | Publié, compétence, 0/4 | P1 à 0/4 | P2 à 0/4 | P3 à 0/4 | Propositions à 4/4 | Publié, ×3 Luck | Proposé, ×3 Luck, 4/4 | Publié, Server ×8 | Proposé, Server ×8, 4/4 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Amphora (Rare) | 62,5 M $/s | 14,34 % | 14,46 % | 14,65 % | 15,06 % | 15,06 % | 14,34 % | 13,92 % | 12,85 % | 4,93 % | 5,45 % |
| Spartan Armor (Épique) | 1,56 B $/s | 9,47 % | 9,43 % | 9,36 % | 9,21 % | 9,21 % | 9,47 % | 9,59 % | 9,92 % | 13,82 % | 9,47 % |
| Pegasus (Légendaire) | 39,1 B $/s | 6,02 % | 5,96 % | 5,78 % | 5,47 % | 5,47 % | 6,02 % | 6,20 % | 7,12 % | 11,03 % | 15,31 % |
| Zeus' Lightning Bolt (Mythique) | 977 B $/s | 0,50 % | 0,34 % | 0,44 % | 0,38 % | 0,38 % | 0,50 % | 1,01 % | 1,06 % | 4,29 % | 5,74 % |
| Solid Gold Toilet (Secret) | 24,4 T $/s | 0,0345 % | 0,0302 % | 0,0319 % | 0,0291 % | 0,0291 % | 0,0345 % | 0,0487 % | 0,0542 % | 0,15 % | 0,38 % |

**Zone 6, colis Légendaire**

| Objet (rareté) | Revenu à 10 kg | Ancien | Publié, compétence, 0/4 | P1 à 0/4 | P2 à 0/4 | P3 à 0/4 | Propositions à 4/4 | Publié, ×3 Luck | Proposé, ×3 Luck, 4/4 | Publié, Server ×8 | Proposé, Server ×8, 4/4 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Spartan Armor (Épique) | 1,56 B $/s | 6,77 % | 6,81 % | 7,29 % | 8,00 % | 8,00 % | 6,77 % | 6,62 % | 4,45 % | 6,17 % | 2,82 % |
| Pegasus (Légendaire) | 39,1 B $/s | 24,15 % | 24,31 % | 23,29 % | 22,11 % | 22,11 % | 24,15 % | 23,63 % | 27,50 % | 22,01 % | 28,46 % |
| Zeus' Lightning Bolt (Mythique) | 977 B $/s | 0,88 % | 0,24 % | 0,68 % | 0,48 % | 0,48 % | 0,88 % | 2,99 % | 3,01 % | 9,59 % | 8,31 % |
| Solid Gold Toilet (Secret) | 24,4 T $/s | 0,0098 % | 0,0027 % | 0,0076 % | 0,0054 % | 0,0054 % | 0,0098 % | 0,0332 % | 0,0335 % | 0,11 % | 0,0923 % |

**Zone 1, un colis pris au hasard sur le rayon**

| Objet (rareté) | Revenu à 10 kg | Ancien | Publié, compétence, 0/4 | P1 à 0/4 | P2 à 0/4 | P3 à 0/4 | Propositions à 4/4 | Publié, ×3 Luck | Proposé, ×3 Luck, 4/4 | Publié, Server ×8 | Proposé, Server ×8, 4/4 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Dubai Chocolate (Commun) | 1 $/s | 15,31 % | 15,40 % | 15,34 % | 15,38 % | 15,38 % | 15,31 % | 15,00 % | 15,02 % | 11,90 % | 13,93 % |
| Jelly Double-Decker (Peu commun) | 30,2 $/s | 0,91 % | 0,74 % | 0,84 % | 0,77 % | 0,77 % | 0,91 % | 1,50 % | 1,47 % | 7,44 % | 3,56 % |

À lire : avec les propositions, un boost fait enfin **baisser** les objets de la rareté la plus basse (Glass Ornament dans un colis Peu commun de la zone 3 : 7,5 % → 4,8 % avec ×3 Luck ; aujourd'hui 7,3 %). P2 et P3 ont les mêmes chances d'objets (même coefficient de rareté) : ils ne diffèrent que par le poids et les mutations.

## 4. Les compromis

1. **4/4 ne peut pas être exactement l'ancien.** L'ancien ×N servait à la fois à la rareté et au poids : une ouverture à ×10 donnait ensemble « rareté qui monte » et « objet lourd ». Sans ×N, ces deux tirages sont indépendants. Choix fait : rareté et poids recalés séparément (rareté ×1,66, poids ×1,58 de l'ancienne échelle). Résultat à 4/4 : raretés identiques, poids identiques, médiane + 2 %, P90 + 1 à 3 %, P99 ± 1 %, mais revenu moyen − 2,5 à − 6 % et jackpots « meilleure rareté et 10 t » − 10 à − 16 %. Les retrouver demanderait une Luck plus haute, qui surpaierait toutes les ouvertures ordinaires.
2. **Sans compétence, le joueur a moins qu'aujourd'hui.** C'est mécanique : aujourd'hui il a 100 % de l'ancien, et tu veux que 4/4 soit ce 100 %. Seule la taille de la marche se choisit (P1, P2, P3).
3. **Le crochetage se sent, ou le débutant est protégé : pas les deux à fond.** P1 protège et se sent peu ; P2 se sent et coûte le plus ; P3 met la marche là où elle se voit (rareté, mutations) et l'adoucit là où elle coûte (poids).
4. **Mutations : rares ou généreuses.** La formule retenue garde le Rainbow exceptionnel (1 sur 177 sous Server ×8) ; en échange le Server Luck perd son effet le plus fort d'aujourd'hui (100 % d'objets mutés à ×8).
5. **Rayons : garder la rareté la plus basse à ×2 retire au ×2 une partie de son effet actuel**, puisque aujourd'hui il la vide d'un coup dans les zones 3 à 6. En échange ×4 et ×8 progressent enfin.
6. **Cumul des boosts : simple et fidèle à l'étiquette, ou prudent.** « Tout se multiplie » redonne aux cumuls à peu près leur valeur publiée, mais en zone 6 le cumul complet dépasse le publié (×422 contre ×164 de revenu moyen). Le plafond ×50 garantit que le pire cas reste sous le pire cas d'aujourd'hui (cumul + événement : ×444 contre ×488). « Personnel + serveur » ne gonfle rien mais retire 50 à 75 % aux cumuls.
7. **Plus de bonne ni de mauvaise ouverture avant le tirage.** Aujourd'hui 55 % des ouvertures sont à ×1 et 2 % à ×8 ou ×10 ; demain toutes ont la même Luck. C'est ta décision ; le suspense reste dans le tirage et dans l'affichage.

## 5. Achats vendus dont l'avantage change (ton accord est requis pour les baisses)

Revenu du rayon par rapport à un joueur sans boost : **publié → proposé** (à 4/4, règle « tout se multiplie »). « Avant le crochetage » = publié (les boosts n'ont pas changé depuis).

| Achat | Luck réelle (publié → proposé) | Zone 1, moyen / médian | Zone 3, moyen / médian | Zone 6, moyen / médian | Mutations | Verdict |
| --- | --- | --- | --- | --- | --- | --- |
| **×2 Luck permanent** (199 R$, définitif) | ×2,18 → ×2,00 | ×1,9 → ×1,8 / ×1,2 → ×1,2 | ×2,1 → ×2,0 / ×1,3 → ×1,6 | ×2,2 → ×2,0 / ×1,3 → ×1,6 | 14,2 → 17,1 % | moyen − 6 %, ouverture ordinaire meilleure |
| **×3 Luck** (79 R$, 30 min) | ×3,54 → ×3,00 | ×3,1 → ×2,7 / ×1,3 → ×1,4 | ×3,6 → ×3,2 / ×1,5 → ×2,0 | ×3,7 → ×3,3 / ×1,6 → ×2,0 | 14,2 → 19,1 % | moyen − 12 %, ouverture ordinaire meilleure |
| ×3 Luck + ×2 permanent | ×8,7 → ×6,0 | ×8,2 → ×5,7 / ×1,9 → ×1,9 | ×10,4 → ×7,5 / ×2,3 → ×3,0 | ×11,3 → ×8,3 / ×2,6 → ×3,5 | 14,2 → 23,2 % | **moyen − 28 %**, médian + 32 % |
| **Server Luck ×2** (19 R$) | ×2,18 → ×2,00 | ×2,7 → ×1,9 / ×1,4 → ×1,2 | ×3,6 → ×2,3 / ×3,2 → ×1,9 | ×4,1 → ×3,1 / ×6,0 → ×2,7 | 28,4 → 17,1 % | **baisse : moyen − 24 à − 35 %, médian jusqu'à − 55 %** |
| **Server Luck ×4** (49 R$) | ×5,08 → ×4,00 | ×9,8 → ×4,2 / ×2,5 → ×1,6 | ×11,8 → ×6,0 / ×5,1 → ×3,2 | ×14,0 → ×10,6 / ×10,8 → ×8,5 | 56,8 → 20,7 % | **baisse : moyen − 24 à − 57 %** |
| **Server Luck ×8** (99 R$) | ×13,0 → ×8,0 | ×40,9 → ×9,6 / ×7,7 → ×2,5 | ×49,2 → ×16,2 / ×11,7 → ×5,9 | ×60,2 → ×37,0 / ×30,1 → ×32,5 | 100 → 25,1 % | **forte baisse : moyen − 39 à − 76 %** (médian zone 6 inchangé) |
| ×2 permanent + Server ×8 | ×18,1 → ×16 | ×55 → ×22 / ×10 → ×5 | ×73 → ×40 / ×15 → ×12 | ×90 → ×96 / ×43 → ×67 | 100 → 30,6 % | baisse en zones basses, égal en zone 6 |
| ×3 Luck + Server ×8 | ×20,9 → ×24 | ×62 → ×36 / ×12 → ×9 | ×86 → ×68 / ×18 → ×24 | ×107 → ×168 / ×52 → ×115 | 100 → 34,4 % | baisse en zone 1, hausse en zone 6 |
| ×3 + ×2 + Server ×8 | ×30,3 → ×48 | ×86 → ×84 / ×19 → ×29 | ×131 → ×165 / ×29 → ×92 | ×164 → ×422 / ×84 → ×428 | 100 → 42,1 % | hausse (inflation en zone 6 : compromis 6) |
| Le même + événement ×3 | ×91 → ×50 (plafond) | ×209 → ×89 / ×88 → ×32 | ×381 → ×173 / ×206 → ×100 | ×488 → ×444 / ×516 → ×471 | 100 → 42,6 % | baisse (plafond) |
| Événement LUCK ×3 seul (gratuit) | ×3,00 → ×3,00 | ×2,6 → ×2,7 | ×2,9 → ×3,2 / ×1,5 → ×2,0 | ×3,0 → ×3,3 | 14,2 → 19,1 % | hausse légère |
| Caisse exclusive (99 / 249 / 799 R$) | inchangée | — | — | — | — | aucune baisse : table séparée, mêmes chances |
| VIP (249 R$) | — | — | — | — | — | aucun effet sur la Luck, non concerné |

Pourquoi le Server Luck baisse, et de combien pour chaque cause (zone 3, ×8) :
- le boost n'est plus compté deux fois : Luck ×13 → ×8 (ta décision 1) ;
- les mutations ne sont plus multipliées par 8 : revenu ×2,36 → ×1,40 (ta demande : pas de mutation systématique) ;
- le rayon garde sa rareté la plus basse (ta demande 7) : cela pèse au ×2, mais rend le ×4 et le ×8 meilleurs qu'aujourd'hui sur le rayon des zones 3 à 6.

Si tu veux limiter cette baisse, trois leviers, du moins risqué au plus risqué : (a) ne rien changer au tirage et ajuster l'offre (prix ou durée du Server Luck) ; (b) rayon plus généreux (exposant 0,5 au lieu de 0,4 : zone 6 sous ×8, Secret 1 sur 192 au lieu de 1 sur 260, étude C) ; (c) mutations plus fortes pour le Server Luck (formule « plafond 50 % » de l'étude B : Rainbow 0,9 % sous ×8). Aucun ne rend le ×8 d'aujourd'hui sans rendre aussi les 100 % d'objets mutés.

Achats **déjà faits** : le seul achat définitif touché est le ×2 Luck permanent (revenu moyen − 6 %, médian + 23 %, mutations + 20 %) ; les autres sont des doses de 30 minutes, seules les doses en cours le jour de la mise à jour sont concernées.

Sous la règle « personnel + serveur » (au lieu de « tout se multiplie »), les trois lignes de cumul avec Server ×8 deviennent, en zone 3 : ×21, ×24 et ×33 de revenu moyen (publié : ×73, ×86, ×131). Tableau complet en 7.5.

## 6. Ce que l'affichage devra montrer (étude D, conformité Roblox)

Règle Roblox : un boost de chance vendu en Robux doit montrer, **avant l'achat**, toutes les chances réelles et toutes les conditions qui les font varier.

1. **Deux couches séparées.** Valeur interne du serveur : trois Luck (rareté, poids, mutation) = coefficient × boosts, sans hasard. Représentation : le compteur « ×N LUCK » à l'échelle de la zone, ses animations et ses sons, inchangés. Le compteur est un **score**, jamais présenté comme une probabilité (aucun « % » à côté).
2. **Chaque réussite du crochetage = une vraie hausse**, affichée dans l'unité de la zone (« +15K » en zone 3, « +1,5M » en zone 4), jamais « +0,10 ». Le gain affiché suit le coefficient de rareté.
3. **Le compteur ne finit jamais au-dessus de la vraie valeur.** Les gains des coups restent une montée vers la valeur réelle, et non plus un excédent au-dessus d'elle (aujourd'hui jusqu'à ×4). Seule retouche visible de la v22b : à présenter à Clément.
4. **Vue « Odds »** : pour un joueur qui a la compétence, un rang « Lockpick result : 0/4 · 1/4 · 2/4 · 3/4 · 4/4 », ouvert sur 0/4 (le minimum garanti), avec la phrase « Your odds depend on how many lockpick tests you pass ». Pour un joueur sans la compétence : une seule série de colonnes (= 0/4).
5. **Trois sections de plus dans la vue** : objets (à remettre), poids par paliers (moins de 250 kg, Huge, Colossal, Titan, Cosmic), mutations (les 7 effets), en colonnes Now / After. Et l'effet des boosts sur la caisse exclusive.
6. **Le ×2 Luck permanent reçoit son bouton « Odds »** (aujourd'hui absent).
7. **Plafond affiché** : « Total luck is capped at ×50 » si la règle de cumul recommandée est retenue.
8. **« 1 IN N »** : afficher la vraie cote de l'objet pour ce joueur (recommandé), ou changer la tournure pour qu'elle ne se lise plus comme une probabilité.
9. **Textes des cartes** : « Rarer boxes for 30 min » du ×3 Luck est faux aujourd'hui (il ne change pas les colis du rayon) ; proposer « Better items & heavier for 30 min ».
10. **PolicyService** : inchangé, les boosts payants ne pèsent pas sur les tirages d'un compte restreint ; le crochetage et l'événement, gratuits, restent.

## 7. Détail technique

### 7.1 Les règles simulées

Notation : x = Luck relative ; x = 1 = joueur à 4/4 sans boost = ancienne référence. Pour chaque caractéristique, x = coefficient(réussites) × boosts.

| Élément | Règle simulée | Source |
| --- | --- | --- |
| Boosts | B = ×2 (gamepass) × ×3 (dose) × Server × événement, borné à 50 | cette synthèse |
| Rareté au-dessus du colis | vraie `ShelfBoxes.ContentWeights(colis, 1,66 × x, zone)` (`ShelfStepUp` 0,05 inchangé) | étude A, section 3 |
| Rareté sous le colis (D1) | poids des raretés sous le colis × x^-0,5, tous les colis de rayon | étude C, section 2 |
| Poids | vrai `ItemWeight.TierChances(1,584 × x)` | étude A, section 3 |
| Mutations (P1 de l'étude B) | chance naturelle × x^e, e = 0,20 (Shiny), 0,25, 0,30, 0,35, 0,40, 0,45, 0,50 (Rainbow) ; x borné à 100 | étude B, section 2 |
| Rayon sous Server Luck (K3) | rareté k crans au-dessus de la plus basse × f^(0,4 × min(k, 3)) | étude C, section 4 |
| Caisse exclusive | fonction à part (copie figée de l'actuel `OpenLuck.StockOdds`), chances inchangées | étude C, point 5 |
| Coefficients | P1 : 0,80 / 0,85 / 0,90 / 0,95 / 1 partout. P2 : 0,6 / 0,7 / 0,8 / 0,9 / 1 partout. P3 : rareté comme P2, poids comme P1, mutations = carré de P2 | demande, point 4 ; étude B, section 4 |

V0 pour ce qui n'a pas de série de crochetage (camion, fourgon, Fortune Tower, pluie d'objets) : coefficient 100 % (ils gardent l'ancien équilibrage), non chiffré ici. Tuto : contenu imposé, inchangé.

Rayons sous Server Luck (% des colis mis en rayon, de la rareté la plus basse à la plus haute ; étude C) :

| Zone | Sans boost | ×2 : publié → proposé | ×8 : publié → proposé |
| --- | --- | --- | --- |
| 1 | 97 / 3 | 94 / 6 → 96,1 / 3,9 | 76 / 24 → 93,4 / 6,6 |
| 3 | 33 / 65 / 2 | 0 / 97 / 3 → 27 / 70,2 / 2,8 | 0 / 97 / 3 → 17,1 / 77,4 / 5,5 |
| 6 | 38,9 / 36,4 / 24,2 / 0,42 / 0,045 | 0 / 59,6 / 39,7 / 0,69 / 0,07 → 29,9 / 36,9 / 32,4 / 0,74 / 0,08 | 0 / 59,6 / 39,7 / 0,69 / 0,07 → 15,2 / 32,7 / 50,0 / 1,99 / 0,21 |

### 7.2 Méthode, contrôles, limites

- Scripts : `tools/ironix/equilibrage/sim-v1/etudes/luck-1812/S-synthese/` : `run-S.sh` (+ `S.luau`, environ 4 minutes), `run-S-temps.sh` (+ `S-temps.luau`, environ 2 minutes), `tables.py` (mise en tableaux des CSV, aucun calcul de jeu).
- `S.luau` réutilise le harnais et les briques exactes de l'étude A (`A-reference/harnais.luau`, tête de `ref.luau`) : vrais modules `ShelfBoxes.ContentWeights`, `ItemWeight`, `Mutations`, `Formulas.ItemIncome`, `OpenLuck` (table du ×N, `StockOdds`), `LuckRecal`, `Lockpick`. Les règles proposées sont appliquées par-dessus leur sortie. Espérances et percentiles exacts (pas de tirage).
- « Publié, compétence » : ×N de la vraie table, puis `LuckRecal.DrawLuck(base, Lockpick.OpenLuck(base, réussites))`, mutations et rayon publiés.
- Contrôles : 4/4 sans boost contre l'ancien, par zone : moyen ×0,941 à ×0,975, médiane ×1,013 à ×1,019, P90 ×1,013 à ×1,029, P99 ×0,988 à ×1,008 : identique à la ligne « deux valeurs » de l'étude A. Rayons K3 et meilleur colis D1 : mêmes chiffres que l'étude C. Mutations : mêmes chiffres que l'étude B.
- Temps de progression : `sim-v1` tel quel (joueur moyen, PROD, 101 graines), où seul `J.Colis` est remplacé en mémoire par chaque modèle.
- **Supposé, non mesuré** : les taux de réussite au crochetage (aucune donnée de jeu) ; le moment où le joueur achète la compétence ; le comportement des joueurs boostés. Le simulateur de progression ne joue ni boosts, ni événements, ni camion, ni fourgon.
- Les profils Server Luck supposent un rayon entièrement regarni sous le boost.
- À jouer par Cantin : rien pour ces calculs. Le ressenti du crochetage et du compteur se jugera en Play une fois la proposition choisie.

### 7.3 Revenus en $/s, zones 2, 4 et 5 (rayon, sans boost)

**Zone 2** (un colis pris au hasard sur le rayon, $/s de l'objet sorti)

| Fonctionnement | Moyen | P10 | Médian | P75 | P90 | P99 |
| --- | --- | --- | --- | --- | --- | --- |
| Ancien (avant crochetage) = publié sans compétence | 3,17 K | 3,91 | 25,2 | 148 | 805 | 24 K |
| Publié, compétence, 0/4 | 1,2 K | 3,53 | 19,5 | 87,2 | 472 | 10,1 K |
| Publié, compétence, 2/4 | 2,22 K | 3,76 | 22,7 | 120 | 637 | 16,9 K |
| Publié, compétence, réussite moyenne (hyp.) | 2,12 K | 3,73 | 22,2 | 115 | 610 | 16,1 K |
| P1 Douce, sans compétence ou 0/4 | 2,44 K | 3,82 | 23,8 | 130 | 702 | 19,5 K |
| P2 Moyenne, sans compétence ou 0/4 | 1,86 K | 3,68 | 21,8 | 107 | 583 | 15 K |
| P3 Par caractéristique, sans compétence ou 0/4 | 2,19 K | 3,72 | 22,6 | 117 | 643 | 17,5 K |
| P1, réussite moyenne (hyp.) | 2,7 K | 3,87 | 24,7 | 140 | 757 | 21,6 K |
| P2, réussite moyenne (hyp.) | 2,39 K | 3,8 | 23,5 | 128 | 688 | 19 K |
| P3, réussite moyenne (hyp.) | 2,57 K | 3,82 | 24 | 133 | 725 | 20,5 K |
| P1, P2, P3 : 4/4 | 3,02 K | 3,94 | 25,7 | 152 | 821 | 24 K |

**Zone 4** (un colis pris au hasard sur le rayon, $/s de l'objet sorti)

| Fonctionnement | Moyen | P10 | Médian | P75 | P90 | P99 |
| --- | --- | --- | --- | --- | --- | --- |
| Ancien (avant crochetage) = publié sans compétence | 9,57 M | 608 | 13,4 K | 129 K | 1,29 M | 61,7 M |
| Publié, compétence, 0/4 | 3,79 M | 548 | 9,15 K | 85,2 K | 895 K | 29,7 M |
| Publié, compétence, 2/4 | 6,86 M | 585 | 11,6 K | 110 K | 1,11 M | 46,8 M |
| Publié, compétence, réussite moyenne (hyp.) | 6,55 M | 579 | 11,2 K | 107 K | 1,08 M | 44,6 M |
| P1 Douce, sans compétence ou 0/4 | 7,55 M | 588 | 11,6 K | 112 K | 1,15 M | 51,6 M |
| P2 Moyenne, sans compétence ou 0/4 | 5,79 M | 560 | 9,38 K | 92 K | 977 K | 40,4 M |
| P3 Par caractéristique, sans compétence ou 0/4 | 6,81 M | 566 | 9,94 K | 98,3 K | 1,04 M | 46,1 M |
| P1, réussite moyenne (hyp.) | 8,37 M | 600 | 12,6 K | 121 K | 1,22 M | 56,5 M |
| P2, réussite moyenne (hyp.) | 7,41 M | 585 | 11,3 K | 110 K | 1,13 M | 50,5 M |
| P3, réussite moyenne (hyp.) | 7,97 M | 588 | 11,6 K | 113 K | 1,16 M | 53,7 M |
| P1, P2, P3 : 4/4 | 9,33 M | 612 | 13,7 K | 132 K | 1,31 M | 62,2 M |

**Zone 5** (un colis pris au hasard sur le rayon, $/s de l'objet sorti)

| Fonctionnement | Moyen | P10 | Médian | P75 | P90 | P99 |
| --- | --- | --- | --- | --- | --- | --- |
| Ancien (avant crochetage) = publié sans compétence | 2,38 B | 152 K | 3,36 M | 32,3 M | 321 M | 15,3 B |
| Publié, compétence, 0/4 | 940 M | 137 K | 2,27 M | 21,2 M | 223 M | 7,38 B |
| Publié, compétence, 2/4 | 1,7 B | 146 K | 2,89 M | 27,5 M | 277 M | 11,6 B |
| Publié, compétence, réussite moyenne (hyp.) | 1,63 B | 145 K | 2,79 M | 26,6 M | 270 M | 11,1 B |
| P1 Douce, sans compétence ou 0/4 | 1,87 B | 147 K | 2,89 M | 28 M | 286 M | 12,8 B |
| P2 Moyenne, sans compétence ou 0/4 | 1,44 B | 140 K | 2,34 M | 23 M | 243 M | 10 B |
| P3 Par caractéristique, sans compétence ou 0/4 | 1,69 B | 142 K | 2,48 M | 24,5 M | 258 M | 11,4 B |
| P1, réussite moyenne (hyp.) | 2,08 B | 150 K | 3,14 M | 30,2 M | 303 M | 14 B |
| P2, réussite moyenne (hyp.) | 1,84 B | 146 K | 2,82 M | 27,4 M | 281 M | 12,5 B |
| P3, réussite moyenne (hyp.) | 1,98 B | 147 K | 2,91 M | 28,3 M | 289 M | 13,3 B |
| P1, P2, P3 : 4/4 | 2,32 B | 153 K | 3,42 M | 32,8 M | 326 M | 15,5 B |

### 7.4 Boosts, zones 1 et 6

**Zone 1** : revenu moyen / médian / P99 du rayon, rapportés à l'ancien joueur sans boost

| Boost | Ancien = publié sans compétence (ou 4/4) | Publié, compétence, réussite moyenne (hyp.) | Proposé à 4/4 (P1, P2, P3) | Proposé, P2 à 0/4 | Proposé, P3 à 0/4 | Proposé, P2, réussite moyenne (hyp.) |
| --- | --- | --- | --- | --- | --- | --- |
| ×2 Luck permanent | ×1,9 / ×1,2 / ×1,8 | ×1,4 / ×1,0 / ×1,4 | ×1,8 / ×1,2 / ×1,8 | ×1,1 / ×1,1 / ×1,2 | ×1,3 / ×1,1 / ×1,4 | ×1,4 / ×1,1 / ×1,4 |
| ×3 Luck 30 min | ×3,1 / ×1,3 / ×2,6 | ×2,4 / ×1,2 / ×2,1 | ×2,7 / ×1,4 / ×2,4 | ×1,6 / ×1,2 / ×1,6 | ×1,9 / ×1,2 / ×1,9 | ×2,1 / ×1,3 / ×2,0 |
| ×3 + ×2 permanent | ×8,2 / ×1,9 / ×8,3 | ×7,1 / ×1,7 / ×6,6 | ×5,7 / ×1,9 / ×4,9 | ×3,2 / ×1,5 / ×2,9 | ×3,8 / ×1,6 / ×3,3 | ×4,3 / ×1,7 / ×3,7 |
| Server ×2 | ×2,7 / ×1,4 / ×2,3 | ×2,0 / ×1,2 / ×1,7 | ×1,9 / ×1,2 / ×1,8 | ×1,2 / ×1,1 / ×1,2 | ×1,4 / ×1,1 / ×1,4 | ×1,5 / ×1,1 / ×1,5 |
| Server ×4 | ×9,8 / ×2,5 / ×9,1 | ×8,0 / ×2,2 / ×6,9 | ×4,2 / ×1,6 / ×3,5 | ×2,5 / ×1,3 / ×2,2 | ×3,0 / ×1,4 / ×2,6 | ×3,3 / ×1,5 / ×2,8 |
| Server ×8 | ×40,9 / ×7,7 / ×60,1 | ×37,0 / ×6,7 / ×55,0 | ×9,6 / ×2,5 / ×9,9 | ×5,5 / ×1,8 / ×4,7 | ×6,5 / ×2,0 / ×5,8 | ×7,4 / ×2,1 / ×6,8 |
| ×2 permanent + Server ×8 | ×54,5 / ×10,4 / ×77,2 | ×50,5 / ×9,1 / ×72,7 | ×21,7 / ×4,9 / ×28,9 | ×11,8 / ×2,9 / ×13,3 | ×13,6 / ×3,3 / ×16,6 | ×16,2 / ×3,7 / ×20,5 |
| ×3 + Server ×8 | ×62,0 / ×12,0 / ×85,5 | ×57,8 / ×10,6 / ×81,2 | ×35,7 / ×8,8 / ×46,0 | ×19,1 / ×4,3 / ×25,1 | ×21,7 / ×5,2 / ×29,3 | ×26,5 / ×6,0 / ×35,3 |
| cumul ×3 + ×2 perm + Server ×8 | ×86,3 / ×18,5 / ×109,2 | ×82,0 / ×16,6 / ×105,6 | ×84,4 / ×29,4 / ×97,8 | ×44,8 / ×11,8 / ×56,5 | ×49,7 / ×15,2 / ×60,5 | ×62,6 / ×18,4 / ×76,1 |
| cumul + événement ×3 | ×209,4 / ×88,2 / ×197,1 | ×205,5 / ×82,8 / ×194,9 | ×88,7 / ×31,9 / ×101,9 | ×47,1 / ×12,6 / ×59,1 | ×52,2 / ×16,3 / ×63,1 | ×65,8 / ×19,8 / ×79,5 |
| événement ×3 seul | ×2,6 / ×1,3 / ×2,3 | ×2,0 / ×1,1 / ×1,8 | ×2,7 / ×1,4 / ×2,4 | ×1,6 / ×1,2 / ×1,6 | ×1,9 / ×1,2 / ×1,9 | ×2,1 / ×1,3 / ×2,0 |

**Zone 6** : revenu moyen / médian / P99 du rayon, rapportés à l'ancien joueur sans boost

| Boost | Ancien = publié sans compétence (ou 4/4) | Publié, compétence, réussite moyenne (hyp.) | Proposé à 4/4 (P1, P2, P3) | Proposé, P2 à 0/4 | Proposé, P3 à 0/4 | Proposé, P2, réussite moyenne (hyp.) |
| --- | --- | --- | --- | --- | --- | --- |
| ×2 Luck permanent | ×2,2 / ×1,3 / ×2,2 | ×1,5 / ×1,1 / ×1,4 | ×2,0 / ×1,6 / ×2,4 | ×1,1 / ×1,1 / ×1,2 | ×1,4 / ×1,2 / ×1,5 | ×1,5 / ×1,3 / ×1,7 |
| ×3 Luck 30 min | ×3,7 / ×1,6 / ×4,4 | ×2,9 / ×1,3 / ×2,8 | ×3,3 / ×2,0 / ×4,7 | ×1,8 / ×1,5 / ×2,0 | ×2,1 / ×1,6 / ×2,7 | ×2,5 / ×1,7 / ×3,1 |
| ×3 + ×2 permanent | ×11,3 / ×2,6 / ×15,5 | ×9,7 / ×2,2 / ×12,9 | ×8,3 / ×3,5 / ×13,1 | ×4,2 / ×2,3 / ×6,3 | ×4,9 / ×2,5 / ×8,1 | ×6,0 / ×2,8 / ×9,3 |
| Server ×2 | ×4,1 / ×6,0 / ×6,0 | ×2,9 / ×5,2 / ×3,7 | ×3,1 / ×2,7 / ×4,2 | ×1,8 / ×2,0 / ×2,0 | ×2,1 / ×2,1 / ×2,6 | ×2,4 / ×2,3 / ×2,9 |
| Server ×4 | ×14,0 / ×10,8 / ×20,7 | ×11,3 / ×9,2 / ×16,1 | ×10,6 / ×8,5 / ×15,8 | ×5,7 / ×5,5 / ×8,5 | ×6,7 / ×6,0 / ×10,6 | ×7,9 / ×6,8 / ×11,9 |
| Server ×8 | ×60,2 / ×30,1 / ×99,9 | ×53,9 / ×25,5 / ×83,9 | ×37,0 / ×32,5 / ×50,7 | ×19,0 / ×19,7 / ×25,0 | ×22,2 / ×22,2 / ×29,3 | ×26,9 / ×25,9 / ×35,2 |
| ×2 permanent + Server ×8 | ×89,8 / ×43,4 / ×208,2 | ×82,5 / ×37,2 / ×175,5 | ×96,0 / ×66,9 / ×219,6 | ×47,4 / ×38,6 / ×71,4 | ×54,6 / ×43,3 / ×90,6 | ×68,8 / ×50,3 / ×129,1 |
| ×3 + Server ×8 | ×106,6 / ×51,5 / ×290,6 | ×98,8 / ×44,7 / ×251,5 | ×168,4 / ×115,2 / ×443,7 | ×82,9 / ×59,2 / ×175,1 | ×94,4 / ×67,5 / ×221,9 | ×120,8 / ×80,7 / ×303,0 |
| cumul ×3 + ×2 perm + Server ×8 | ×164,5 / ×83,5 / ×570,6 | ×155,6 / ×74,2 / ×532,6 | ×422,0 / ×427,8 / ×1133,8 | ×216,0 / ×154,5 / ×569,4 | ×239,3 / ×187,5 / ×632,3 | ×308,9 / ×245,9 / ×823,5 |
| cumul + événement ×3 | ×488,1 / ×515,8 / ×1520,6 | ×478,0 / ×474,2 / ×1496,5 | ×444,2 / ×470,6 / ×1195,3 | ×228,2 / ×165,7 / ×602,8 | ×252,4 / ×202,0 / ×665,9 | ×325,7 / ×266,9 / ×869,7 |
| événement ×3 seul | ×3,0 / ×1,5 / ×3,5 | ×2,2 / ×1,3 / ×2,1 | ×3,3 / ×2,0 / ×4,7 | ×1,8 / ×1,5 / ×2,0 | ×2,1 / ×1,6 / ×2,7 | ×2,5 / ×1,7 / ×3,1 |

### 7.5 Règle de cumul : « tout se multiplie » (M) contre « personnel + serveur » (A)

Revenu moyen / médian du rayon par rapport à l'ancien joueur sans boost.

| Cumul (à 4/4) | Zone | Publié | Règle M (tout se multiplie, plafond ×50) | Règle A (personnel + serveur) | Sans plafond (pour mémoire) |
| --- | --- | --- | --- | --- | --- |
| ×2 permanent + Server ×8 | 1 | ×55 / ×10 | ×22 / ×5 | ×12 / ×3 | — |
| ×2 permanent + Server ×8 | 3 | ×73 / ×15 | ×40 / ×12 | ×21 / ×7 | — |
| ×2 permanent + Server ×8 | 6 | ×90 / ×43 | ×96 / ×67 | ×50 / ×40 | — |
| ×3 + Server ×8 | 1 | ×62 / ×12 | ×36 / ×9 | ×14 / ×3 | — |
| ×3 + Server ×8 | 3 | ×86 / ×18 | ×68 / ×24 | ×24 / ×8 | — |
| ×3 + Server ×8 | 6 | ×107 / ×52 | ×168 / ×115 | ×57 / ×44 | — |
| cumul ×3 + ×2 perm + Server ×8 | 1 | ×86 / ×19 | ×84 / ×29 | ×18 / ×4 | — |
| cumul ×3 + ×2 perm + Server ×8 | 3 | ×131 / ×29 | ×165 / ×92 | ×33 / ×10 | — |
| cumul ×3 + ×2 perm + Server ×8 | 6 | ×164 / ×84 | ×422 / ×428 | ×80 / ×57 | — |
| cumul + événement ×3 | 1 | ×209 / ×88 | ×89 / ×32 | ×72 / ×23 | ×272 / ×294 |
| cumul + événement ×3 | 3 | ×381 / ×206 | ×173 / ×100 | ×140 / ×71 | ×513 / ×935 |
| cumul + événement ×3 | 6 | ×488 / ×516 | ×444 / ×471 | ×356 / ×317 | ×1340 / ×4064 |

### 7.6 Inflation et jackpots (une ouverture sur N)

| Profil | Zone | Meilleure rareté et ≥ 1 t | Meilleure rareté et ≥ 10 t | Rainbow et ≥ 10 t | Meilleure rareté, ≥ 2,5 t, Hacked ou Rainbow | P99,9 ($/s) | Part du revenu moyen venant des ≥ 10 t |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Ancien, sans boost | 3 | 1 sur 1 828 | 1 sur 14 135 | 1 sur 160 497 | 1 sur 432 583 | 7,24 M | 35 % |
| Ancien, sans boost | 6 | 1 sur 108 353 | 1 sur 853 877 | 1 sur 160 497 | 1 sur 25,8 M | 45,7 T | 35 % |
| P2 à 0/4 | 3 | 1 sur 3 584 | 1 sur 33 536 | 1 sur 338 236 | 1 sur 1,15 M | 4,29 M | 29 % |
| P2 à 0/4 | 6 | 1 sur 192 713 | 1 sur 1,8 M | 1 sur 338 236 | 1 sur 61,7 M | 29 T | 29 % |
| P3 à 0/4 | 3 | 1 sur 2 935 | 1 sur 25 749 | 1 sur 335 265 | 1 sur 1,16 M | 4,99 M | 31 % |
| P3 à 0/4 | 6 | 1 sur 157 813 | 1 sur 1,38 M | 1 sur 335 265 | 1 sur 62,6 M | 34,1 T | 31 % |
| Propositions à 4/4 | 3 | 1 sur 2 015 | 1 sur 16 825 | 1 sur 164 118 | 1 sur 488 538 | 6,86 M | 33 % |
| Propositions à 4/4 | 6 | 1 sur 113 952 | 1 sur 951 654 | 1 sur 164 118 | 1 sur 27,6 M | 44,5 T | 33 % |
| Publié, Server ×8 | 3 | 1 sur 49 | 1 sur 219 | 1 sur 2 763 | 1 sur 1 366 | 404 M | 55 % |
| Publié, Server ×8 | 6 | 1 sur 3 993 | 1 sur 17 874 | 1 sur 2 763 | 1 sur 110 717 | 3,76 Qa | 55 % |
| Proposé, Server ×8, 4/4 | 3 | 1 sur 88 | 1 sur 483 | 1 sur 9 532 | 1 sur 7 012 | 151 M | 48 % |
| Proposé, Server ×8, 4/4 | 6 | 1 sur 2 572 | 1 sur 14 038 | 1 sur 9 532 | 1 sur 203 868 | 2,03 Qa | 48 % |
| Publié, cumul | 3 | 1 sur 18 | 1 sur 72 | 1 sur 1 509 | 1 sur 485 | 733 M | 59 % |
| Publié, cumul | 6 | 1 sur 1 542 | 1 sur 6 085 | 1 sur 1 509 | 1 sur 40 982 | 9,19 Qa | 59 % |
| Proposé, cumul, règle M | 3 | 1 sur 11 | 1 sur 42 | 1 sur 1 038 | 1 sur 330 | 804 M | 59 % |
| Proposé, cumul, règle M | 6 | 1 sur 318 | 1 sur 1 265 | 1 sur 1 038 | 1 sur 9 823 | 31,5 Qa | 59 % |
| Proposé, cumul, règle A | 3 | 1 sur 44 | 1 sur 219 | 1 sur 4 621 | 1 sur 2 620 | 264 M | 52 % |
| Proposé, cumul, règle A | 6 | 1 sur 1 307 | 1 sur 6 428 | 1 sur 4 621 | 1 sur 76 998 | 4,82 Qa | 52 % |
| Publié, cumul + événement | 3 | 1 sur 7 | 1 sur 22 | 1 sur 775 | 1 sur 165 | 1,32 B | 63 % |
| Publié, cumul + événement | 6 | 1 sur 557 | 1 sur 1 896 | 1 sur 775 | 1 sur 14 125 | 31,6 Qa | 63 % |
| Proposé, cumul + événement, règle M (plafond ×50) | 3 | 1 sur 10 | 1 sur 40 | 1 sur 991 | 1 sur 310 | 830 M | 59 % |
| Proposé, cumul + événement, règle M (plafond ×50) | 6 | 1 sur 305 | 1 sur 1 205 | 1 sur 991 | 1 sur 9 224 | 32,9 Qa | 59 % |

- Sans boost, les propositions font un peu **moins** de jackpots que l'ancien (corrélation perdue) : aucun risque d'inflation pour les joueurs gratuits.
- Server ×8 : deux à cinq fois moins de jackpots « poids et mutation » qu'aujourd'hui ; en zone 6, un peu plus de Secrets lourds (rayon K3).
- Le risque est au cumul complet en zone 6 avec la règle « tout se multiplie » (Secret de 1 t et plus : 1 sur 318 contre 1 sur 1 542 publié). Le plafond ×50 borne ce cas ; la règle A le ramène au niveau publié.
- Dans tous les cas, le jackpot vient du poids (un tiers à 60 % du revenu moyen vient des objets de 10 t et plus), pas des mutations.

### 7.7 Ce que le code devra toucher (rappel des études, rien n'est fait)

- Tirage : `StoreHeistService` (`drawLuck`, `drawLuckV2`, `startReveal`, `drawMutation`, `drawRarity`), `OpenLuck` (`LuckTable`, `Combine`, nouvelle fonction de rayon, `StockOdds` gardé pour la caisse), `ShelfBoxes.ContentWeights` (D1, pivot = Luck de référence ; appels `luck = 1` d'`UnboxService` et de `CinemaV22` à revoir), `ItemWeight`, `Mutations.Roll`, `LuckRecal` et `Lockpick.OpenLuck` (remplacés par les coefficients).
- Affichage : `ChanceDetails` (Now / After, résultat du crochetage, poids, mutations, `DoubleLuck`), `ItemOdds` (« 1 IN N »), `ZoneLuckScale`, `UnboxPlan` et `Unbox.New.HitLuck` (gains des coups), `ShelfOpenState`, `Logic.MaxLuck`, `CinemaV22`.
- Tuto (`Tutorial.ShelfLuck`, `SecondBoxLuck`), bancs `chancesvraies`, `odds2`, `luckrecal`, `evdecisions`, `freegift`, `l795`.
- Tout derrière un interrupteur de `Config/Features` ; argent et achats : test humain avant la PROD (C2).

### 7.8 Fichiers

| Fichier (même dossier, séparateur `;`) | Contenu |
| --- | --- |
| `S-profils.csv` | tous les profils : modèle, règle de cumul, boost, crochetage, 6 zones, rayon et chaque colis ; revenu moyen, P10, médiane, P75, P90, P99, rapports à l'ancien, meilleure rareté, poids, mutations, objet intéressant |
| `S-mutations.csv` | les 7 effets par profil |
| `S-jackpots.csv` | combinaisons extrêmes, P99,9, part du revenu venant des 10 t et plus |
| `S-objets.csv` | chance de chaque objet, zones 1, 3 et 6, rayon et chaque colis |
| `S-rayons.csv` | colis mis en rayon, règle publiée et K3, Server Luck ×1 à ×8 |
| `S-temps.csv` | temps de progression par zone (Q1, médiane, Q3) |

Colonnes « modèle » : `ACT` = fonctionnement actuel (ancien sans compétence, publié avec), `P1`, `P2`, `P3`, `FORTE`. Règle de cumul : `M` (tout se multiplie, plafond ×50), `A` (personnel + serveur), `L` (sans plafond, pour mémoire).
