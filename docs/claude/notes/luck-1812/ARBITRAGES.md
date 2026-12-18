# Luck : les deux derniers arbitrages (Cantin, 18/12)

Étude seulement, rien de changé dans `src/`. Base `main` à `e9d6bfc2`. Tout part de P3 (validée) et des briques de la synthèse (vrais modules, espérances et percentiles exacts). Script : `tools/ironix/equilibrage/sim-v1/etudes/luck-1812/ARB-arbitrages/run-ARB.sh` (30 s). Contrôle : la colonne « P3 » redonne les chiffres de `SYNTHESE.md` (zone 6, cumul : ×422 / ×428).

Les quatre combinaisons :
- **P3** : la proposition de la synthèse (tout se multiplie, plafond ×50 ; mutations « exposants par effet »).
- **P3 + RD** : rendements décroissants. Jusqu'à ×16 rien ne change ; au-dessus, ×16 + la moitié du reste ; plafond ×50 (×24 → ×20, ×48 → ×32, ×144 → ×50). Appliqué au cumul des boosts, avant les coefficients du crochetage.
- **P3 + MS** : mutations « plafond 50 % » de l'étude B (total = 50 % / (1 + 2,52 × L^-0,5), glissement vers les effets rares).
- **P3 + RD + MS** : les deux (ton intuition).

V0 prises : la formule MS remplace la formule des mutations pour **toute** la Luck (crochetage, boosts perso, serveur), pas seulement sous Server Luck : une seule règle, affichable. « Secret lourd » = Secret d'une tonne et plus. Zones 1 et 3 n'ont pas de Secret : voir la meilleure rareté dans le CSV.

## 1. Recommandation (5 lignes)

1. **P3 + RD + MS, ton intuition, tient.** RD ne touche que les cumuls au-dessus de ×16 : aucun achat seul ne change, ni ×2 permanent + Server ×8 (×16 pile).
2. **RD ne ramène pas la zone 6 au publié** : cumul complet à 4/4, ×422 / ×428 → ×249 / ×185, et ×270 / ×192 avec MS (publié ×164 / ×84) ; Secret lourd 1 sur 318 → 1 sur 492 (publié 1 sur 1 540). Le reste de l'écart ne vient plus du cumul (×32 retenu, contre ×30 réel aujourd'hui) mais du rayon K3 sous Server ×8 et des déclassements réduits, tous deux validés. Pour l'égalité en zone 6 il faudrait ramener ×48 à environ ×24 (pente 0,25), mais les zones 1 et 3 passeraient très sous le publié : je ne le recommande pas.
3. **Prix de RD** : en zones 1 et 3, le cumul complet passe sous le publié (revenu moyen à 4/4 avec RD + MS, zone 1 : ×56 contre ×86 ; zone 3 : ×107 contre ×131). Chaque achat ajouté au cumul garde pourtant plus de valeur qu'aujourd'hui (section 5). L'affichage doit dire la vraie valeur (×32, pas ×48) : accord commercial à donner avant la PROD.
4. **MS rend le Rainbow plus fréquent, pas les mutations** : sous Server ×8 à 4/4, objets mutés 25,1 → 26,4 %, Rainbow 0,57 → 0,92 % (publié 100 % et 1,41 %), revenu + 7 %. À elle seule, elle ne rend pas la Server Luck « spectaculaire pour tous » ; au cumul complet le Rainbow dépasse le publié (2,1 à 2,5 % contre 1,41 %) et le joueur à 0/4 sans boost perd un peu (10,8 → 9,6 % d'objets mutés).
5. **Rayons déjà remplis** : l'étude surestimait le bénéfice de la Server Luck de 3 à 11 % sur les 30 minutes (section 6). Le vrai sujet est le ressenti : après l'achat, rien ne change sur les rayons avant la nuit suivante (4 minutes en moyenne, 8 au pire). Un regarnissage à l'achat le rendrait visible tout de suite : à trancher, non simulé.

## 2. Économie de fin de jeu : revenu moyen / médian du rayon, par rapport à l'ancien joueur sans boost

| Boosts (Luck brute) | Zone | Réussites | Publié | P3 | P3 + RD | P3 + MS | P3 + RD + MS |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Server ×8 (×8) | 1 | 0/4 | ×33,7 / ×6,0 | ×6,5 / ×1,99 | ×6,5 / ×1,99 | ×6,7 / ×2,0 | ×6,7 / ×2,0 |
| Server ×8 (×8) | 1 | 2/4 | ×37,3 / ×6,8 | ×8,0 / ×2,2 | ×8,0 / ×2,2 | ×8,4 / ×2,3 | ×8,4 / ×2,3 |
| Server ×8 (×8) | 1 | 4/4 | ×40,9 / ×7,7 | ×9,6 / ×2,5 | ×9,6 / ×2,5 | ×10,3 / ×2,6 | ×10,3 / ×2,6 |
| Server ×8 (×8) | 3 | 0/4 | ×39,9 / ×9,3 | ×10,1 / ×4,4 | ×10,1 / ×4,4 | ×10,5 / ×4,4 | ×10,5 / ×4,4 |
| Server ×8 (×8) | 3 | 2/4 | ×44,4 / ×10,5 | ×13,0 / ×5,1 | ×13,0 / ×5,1 | ×13,7 / ×5,2 | ×13,7 / ×5,2 |
| Server ×8 (×8) | 3 | 4/4 | ×49,2 / ×11,7 | ×16,2 / ×5,9 | ×16,2 / ×5,9 | ×17,3 / ×6,1 | ×17,3 / ×6,1 |
| Server ×8 (×8) | 6 | 0/4 | ×48,7 / ×22,1 | ×22,2 / ×22,2 | ×22,2 / ×22,2 | ×22,9 / ×22,6 | ×22,9 / ×22,6 |
| Server ×8 (×8) | 6 | 2/4 | ×54,4 / ×25,9 | ×29,2 / ×27,7 | ×29,2 / ×27,7 | ×30,7 / ×28,3 | ×30,7 / ×28,3 |
| Server ×8 (×8) | 6 | 4/4 | ×60,2 / ×30,1 | ×37,0 / ×32,5 | ×37,0 / ×32,5 | ×39,5 / ×33,4 | ×39,5 / ×33,4 |
| ×2 perm. + ×3 + Server ×8 (×48) | 1 | 0/4 | ×78,4 / ×15,0 | ×49,7 / ×15,2 | ×30,5 / ×7,8 | ×53,9 / ×15,8 | ×32,9 / ×8,1 |
| ×2 perm. + ×3 + Server ×8 (×48) | 1 | 2/4 | ×82,4 / ×16,8 | ×66,4 / ×21,6 | ×40,3 / ×10,7 | ×72,1 / ×22,3 | ×43,8 / ×11,1 |
| ×2 perm. + ×3 + Server ×8 (×48) | 1 | 4/4 | ×86,3 / ×18,5 | ×84,4 / ×29,4 | ×51,1 / ×14,1 | ×91,0 / ×30,0 | ×55,5 / ×14,5 |
| ×2 perm. + ×3 + Server ×8 (×48) | 3 | 0/4 | ×119 / ×22,7 | ×95,6 / ×43,9 | ×57,0 / ×20,3 | ×104 / ×45,4 | ×61,4 / ×21,1 |
| ×2 perm. + ×3 + Server ×8 (×48) | 3 | 2/4 | ×125 / ×25,9 | ×129 / ×65,9 | ×77,1 / ×30,2 | ×140 / ×67,7 | ×83,8 / ×31,5 |
| ×2 perm. + ×3 + Server ×8 (×48) | 3 | 4/4 | ×131 / ×29,4 | ×165 / ×92,5 | ×98,9 / ×42,3 | ×178 / ×93,6 | ×107 / ×43,6 |
| ×2 perm. + ×3 + Server ×8 (×48) | 6 | 0/4 | ×148 / ×66,8 | ×239 / ×187 | ×139 / ×97,5 | ×260 / ×195 | ×150 / ×101 |
| ×2 perm. + ×3 + Server ×8 (×48) | 6 | 2/4 | ×156 / ×75,0 | ×328 / ×287 | ×192 / ×137 | ×356 / ×298 | ×208 / ×142 |
| ×2 perm. + ×3 + Server ×8 (×48) | 6 | 4/4 | ×164 / ×83,5 | ×422 / ×428 | ×249 / ×185 | ×455 / ×439 | ×270 / ×192 |

- Sans boost, RD ne change rien et MS presque rien (0/4 : ×0,64 à ×0,74 au lieu de ×0,66 à ×0,75).
- Cumul + événement ×3 (×144) : plafond ×50 dans les deux cas, RD ne change rien (zone 6 à 4/4 : ×444 / ×471, ×478 / ×482 avec MS ; publié ×488 / ×516).
- RD touche aussi les joueurs **sans achat perso** quand un événement LUCK ×3 tombe pendant une Server ×8 (×24 → ×20) : zone 6 à 4/4, ×168 → ×131 (publié ×212).
- Autres profils (×3 + Server ×8, ×2 + ×3 + Server ×4, P99) : `ARB-combinaisons.csv`.

## 3. Zone 6 : un Secret · un Secret d'une tonne et plus (une ouverture sur N)

Les mutations ne changent pas ces chances : P3 = P3 + MS, et P3 + RD = P3 + RD + MS.

| Boosts | Réussites | Publié | P3 (et P3 + MS) | P3 + RD (et P3 + RD + MS) |
| --- | --- | --- | --- | --- |
| Aucun boost | 0/4 | 1 sur 3 310 · 1 sur 328 000 | 1 sur 3 440 · 1 sur 158 000 | 1 sur 3 440 · 1 sur 158 000 |
| Aucun boost | 2/4 | 1 sur 3 090 · 1 sur 160 000 | 1 sur 3 130 · 1 sur 132 000 | 1 sur 3 130 · 1 sur 132 000 |
| Aucun boost | 4/4 | 1 sur 2 900 · 1 sur 108 000 | 1 sur 2 900 · 1 sur 114 000 | 1 sur 2 900 · 1 sur 114 000 |
| Server ×8 | 0/4 | 1 sur 752 · 1 sur 4 930 | 1 sur 343 · 1 sur 3 900 | 1 sur 343 · 1 sur 3 900 |
| Server ×8 | 2/4 | 1 sur 699 · 1 sur 4 420 | 1 sur 295 · 1 sur 3 110 | 1 sur 295 · 1 sur 3 110 |
| Server ×8 | 4/4 | 1 sur 654 · 1 sur 3 990 | 1 sur 260 · 1 sur 2 570 | 1 sur 260 · 1 sur 2 570 |
| ×3 + Server ×8 | 0/4 | 1 sur 547 · 1 sur 2 680 | 1 sur 183 · 1 sur 1 070 | 1 sur 204 · 1 sur 1 330 |
| ×3 + Server ×8 | 2/4 | 1 sur 518 · 1 sur 2 490 | 1 sur 152 · 1 sur 835 | 1 sur 171 · 1 sur 1 040 |
| ×3 + Server ×8 | 4/4 | 1 sur 492 · 1 sur 2 330 | 1 sur 133 · 1 sur 685 | 1 sur 149 · 1 sur 850 |
| ×2 perm. + ×3 + Server ×8 | 0/4 | 1 sur 423 · 1 sur 1 710 | 1 sur 118 · 1 sur 478 | 1 sur 152 · 1 sur 761 |
| ×2 perm. + ×3 + Server ×8 | 2/4 | 1 sur 406 · 1 sur 1 620 | 1 sur 100 · 1 sur 379 | 1 sur 127 · 1 sur 596 |
| ×2 perm. + ×3 + Server ×8 | 4/4 | 1 sur 391 · 1 sur 1 540 | 1 sur 88 · 1 sur 318 | 1 sur 111 · 1 sur 492 |
| Server ×8 + événement ×3, sans achat perso | 0/4 | 1 sur 365 · 1 sur 1 330 | 1 sur 183 · 1 sur 1 070 | 1 sur 204 · 1 sur 1 330 |
| Server ×8 + événement ×3, sans achat perso | 2/4 | 1 sur 352 · 1 sur 1 270 | 1 sur 152 · 1 sur 835 | 1 sur 171 · 1 sur 1 040 |
| Server ×8 + événement ×3, sans achat perso | 4/4 | 1 sur 341 · 1 sur 1 220 | 1 sur 133 · 1 sur 685 | 1 sur 149 · 1 sur 850 |

## 4. Mutations : objets mutés / Rainbow (identiques dans toutes les zones)

RD ne joue que sur les deux dernières lignes de boosts (valeur entre parenthèses).

| Boosts | Réussites | Publié | P3 (RD : P3 + RD) | P3 + MS (RD : P3 + RD + MS) |
| --- | --- | --- | --- | --- |
| Aucun boost | 0/4 | 14,2 % / 0,20 % | 10,8 % / 0,12 % | 9,61 % / 0,083 % |
| Aucun boost | 2/4 | 14,2 % / 0,20 % | 12,6 % / 0,16 % | 12,0 % / 0,14 % |
| Aucun boost | 4/4 | 14,2 % / 0,20 % | 14,2 % / 0,20 % | 14,2 % / 0,20 % |
| ×3 Luck | 0/4 | 14,2 % / 0,20 % | 14,5 % / 0,21 % | 14,6 % / 0,21 % |
| ×3 Luck | 2/4 | 14,2 % / 0,20 % | 16,9 % / 0,28 % | 17,7 % / 0,34 % |
| ×3 Luck | 4/4 | 14,2 % / 0,20 % | 19,1 % / 0,35 % | 20,4 % / 0,47 % |
| Server ×8 | 0/4 | 100,0 % / 1,41 % | 18,9 % / 0,34 % | 20,1 % / 0,46 % |
| Server ×8 | 2/4 | 100,0 % / 1,41 % | 22,2 % / 0,45 % | 23,6 % / 0,69 % |
| Server ×8 | 4/4 | 100,0 % / 1,41 % | 25,1 % / 0,57 % | 26,4 % / 0,92 % |
| ×3 + Server ×8 | 0/4 | 100,0 % / 1,41 % | 25,7 % / 0,59 % (RD : 24,4 % / 0,54 %) | 26,9 % / 0,97 % (RD : 25,8 % / 0,86 %) |
| ×3 + Server ×8 | 2/4 | 100,0 % / 1,41 % | 30,2 % / 0,78 % (RD : 28,7 % / 0,72 %) | 30,4 % / 1,38 % (RD : 29,3 % / 1,24 %) |
| ×3 + Server ×8 | 4/4 | 100,0 % / 1,41 % | 34,4 % / 0,98 % (RD : 32,6 % / 0,89 %) | 33,0 % / 1,77 % (RD : 32,0 % / 1,60 %) |
| ×2 perm. + ×3 + Server ×8 | 0/4 | 100,0 % / 1,41 % | 31,3 % / 0,83 % (RD : 27,8 % / 0,68 %) | 31,1 % / 1,47 % (RD : 28,7 % / 1,16 %) |
| ×2 perm. + ×3 + Server ×8 | 2/4 | 100,0 % / 1,41 % | 36,9 % / 1,11 % (RD : 32,8 % / 0,91 %) | 34,4 % / 2,01 % (RD : 32,1 % / 1,62 %) |
| ×2 perm. + ×3 + Server ×8 | 4/4 | 100,0 % / 1,41 % | 42,1 % / 1,39 % (RD : 37,3 % / 1,13 %) | 36,7 % / 2,51 % (RD : 34,6 % / 2,06 %) |
| Server ×8 + événement ×3, sans achat perso | 0/4 | 100,0 % / 1,41 % | 25,7 % / 0,59 % (RD : 24,4 % / 0,54 %) | 26,9 % / 0,97 % (RD : 25,8 % / 0,86 %) |
| Server ×8 + événement ×3, sans achat perso | 2/4 | 100,0 % / 1,41 % | 30,2 % / 0,78 % (RD : 28,7 % / 0,72 %) | 30,4 % / 1,38 % (RD : 29,3 % / 1,24 %) |
| Server ×8 + événement ×3, sans achat perso | 4/4 | 100,0 % / 1,41 % | 34,4 % / 0,98 % (RD : 32,6 % / 0,89 %) | 33,0 % / 1,77 % (RD : 32,0 % / 1,60 %) |

- Server ×2 et ×4 à 4/4 : 17,1 → 18,0 % et 20,7 → 22,1 % d'objets mutés (publié 28,4 % et 56,8 %).
- Avec MS, la part d'objets mutés monte **moins** vite aux grosses Luck (plafond 50 %) : c'est le Rainbow et les effets rares qui montent.

## 5. Valeur de chaque achat, à 4/4 : revenu moyen / médian multiplié par…

« Seul » : contre le même joueur sans boost. « Ajouté au cumul » : acheté en dernier, quand les deux autres sont déjà actifs.

| Achat | Zone | Situation | Publié | P3 | P3 + RD | P3 + MS | P3 + RD + MS |
| --- | --- | --- | --- | --- | --- | --- | --- |
| ×2 permanent (199 R$) | 1 | seul | ×1,95 / ×1,16 | ×1,86 / ×1,19 | ×1,86 / ×1,19 | ×1,90 / ×1,20 | ×1,90 / ×1,20 |
| ×2 permanent (199 R$) | 1 | ajouté au cumul des deux autres | ×1,39 / ×1,55 | ×2,4 / ×3,4 | ×1,79 / ×2,1 | ×2,3 / ×3,3 | ×1,79 / ×2,1 |
| ×2 permanent (199 R$) | 3 | seul | ×2,1 / ×1,28 | ×2,1 / ×1,55 | ×2,1 / ×1,55 | ×2,1 / ×1,57 | ×2,1 / ×1,57 |
| ×2 permanent (199 R$) | 3 | ajouté au cumul des deux autres | ×1,53 / ×1,64 | ×2,4 / ×3,8 | ×1,85 / ×2,4 | ×2,4 / ×3,7 | ×1,85 / ×2,4 |
| ×2 permanent (199 R$) | 6 | seul | ×2,2 / ×1,29 | ×2,2 / ×1,54 | ×2,2 / ×1,54 | ×2,2 / ×1,56 | ×2,2 / ×1,56 |
| ×2 permanent (199 R$) | 6 | ajouté au cumul des deux autres | ×1,54 / ×1,62 | ×2,5 / ×3,7 | ×1,90 / ×2,1 | ×2,5 / ×3,7 | ×1,90 / ×2,1 |
| ×3 Luck (79 R$) | 1 | seul | ×3,1 / ×1,32 | ×2,8 / ×1,36 | ×2,8 / ×1,36 | ×2,9 / ×1,39 | ×2,9 / ×1,39 |
| ×3 Luck (79 R$) | 1 | ajouté au cumul des deux autres | ×1,58 / ×1,79 | ×3,9 / ×6,0 | ×2,4 / ×2,9 | ×3,9 / ×5,8 | ×2,4 / ×2,8 |
| ×3 Luck (79 R$) | 3 | seul | ×3,6 / ×1,52 | ×3,3 / ×1,93 | ×3,3 / ×1,93 | ×3,4 / ×1,95 | ×3,4 / ×1,95 |
| ×3 Luck (79 R$) | 3 | ajouté au cumul des deux autres | ×1,81 / ×1,90 | ×4,2 / ×7,4 | ×2,5 / ×3,4 | ×4,1 / ×7,2 | ×2,5 / ×3,4 |
| ×3 Luck (79 R$) | 6 | seul | ×3,7 / ×1,56 | ×3,5 / ×2,0 | ×3,5 / ×2,0 | ×3,7 / ×2,0 | ×3,7 / ×2,0 |
| ×3 Luck (79 R$) | 6 | ajouté au cumul des deux autres | ×1,83 / ×1,92 | ×4,4 / ×6,4 | ×2,6 / ×2,8 | ×4,4 / ×6,3 | ×2,6 / ×2,8 |
| Server ×8 (99 R$) | 1 | seul | ×40,9 / ×7,7 | ×9,9 / ×2,5 | ×9,9 / ×2,5 | ×10,6 / ×2,6 | ×10,6 / ×2,6 |
| Server ×8 (99 R$) | 1 | ajouté au cumul des deux autres | ×10,5 / ×9,8 | ×14,9 / ×15,4 | ×9,0 / ×7,4 | ×15,2 / ×15,2 | ×9,2 / ×7,4 |
| Server ×8 (99 R$) | 3 | seul | ×49,2 / ×11,7 | ×17,1 / ×5,8 | ×17,1 / ×5,8 | ×18,2 / ×6,0 | ×18,2 / ×6,0 |
| Server ×8 (99 R$) | 3 | ajouté au cumul des deux autres | ×12,6 / ×13,0 | ×21,9 / ×31,0 | ×13,1 / ×14,2 | ×22,3 / ×30,6 | ×13,5 / ×14,2 |
| Server ×8 (99 R$) | 6 | seul | ×60,2 / ×30,1 | ×39,3 / ×31,9 | ×39,3 / ×31,9 | ×41,9 / ×32,8 | ×41,9 / ×32,8 |
| Server ×8 (99 R$) | 6 | ajouté au cumul des deux autres | ×14,6 / ×32,3 | ×50,9 / ×123 | ×30,0 / ×53,1 | ×51,9 / ×122 | ×30,8 / ×53,4 |

- Aucun achat seul ne change avec RD.
- Avec P3, le dernier achat du cumul vaut bien plus que son étiquette en revenu médian (×3 Luck : ×6 à ×7) ; RD le ramène près de l'étiquette (×2,8 à ×3,4), toujours au-dessus du publié (×1,8 à ×1,9).
- 0/4 et 2/4 : `ARB-achats.csv`.

## 6. Server Luck achetée rayons déjà remplis

Ce que fait le code : les rayons ne sont tirés qu'au démarrage et à chaque tombée de la nuit (`NightCycleService` → `StoreHeistService.RefillAll`, un seul appelant) ; `drawRarity` lit la Server Luck à cet instant ; un colis pris ne revient pas avant la nuit ; acheter une Server Luck ne touche aucun colis posé. Le contenu, le poids et les mutations, eux, suivent le boost dès l'achat.

Simulation du rythme réel (`Config/Night` : jour 8 min, nuit 2 min ; boost 30 min ; achat et ouvertures de jour) : sur les 24 minutes d'ouverture sous le boost, **4 minutes (17 %) se font sur le rayon d'avant l'achat**. Selon l'hypothèse : 14 % (nuits écourtées, couloir vide) à 20 % (achat à un instant quelconque). En retour, le dernier rayon tiré sous le boost sert encore 4 minutes après sa fin, gratuitement.

Server Luck seule, à 4/4, revenu moyen / médian contre l'ancien sans boost :

| Boost | Zone | Modèle | Étude : rayon regarni | Rayon d'avant l'achat | Réel, moyenne des 30 min | Écart sur le moyen | Après le boost, sur le rayon encore boosté |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Server ×2 | 6 | Publié | ×4,1 / ×6,0 | ×2,5 / ×1,42 | ×3,8 / ×4,9 | -7 % | ×1,63 / ×4,2 |
| Server ×2 | 6 | P3 + RD + MS | ×3,2 / ×2,7 | ×2,1 / ×1,58 | ×3,0 / ×2,5 | -6 % | ×1,45 / ×1,78 |
| Server ×4 | 6 | Publié | ×14,0 / ×10,8 | ×8,6 / ×2,6 | ×13,1 / ×8,7 | -7 % | ×1,63 / ×4,2 |
| Server ×4 | 6 | P3 + RD + MS | ×11,1 / ×8,7 | ×5,0 / ×2,6 | ×10,0 / ×7,0 | -9 % | ×2,2 / ×2,9 |
| Server ×8 | 1 | Publié | ×40,9 / ×7,7 | ×25,6 / ×4,7 | ×38,3 / ×7,0 | -6 % | ×2,7 / ×1,40 |
| Server ×8 | 1 | P3 + RD + MS | ×10,3 / ×2,6 | ×8,5 / ×2,4 | ×10,0 / ×2,6 | -3 % | ×1,27 / ×1,06 |
| Server ×8 | 3 | Publié | ×49,2 / ×11,7 | ×33,7 / ×5,6 | ×46,6 / ×10,4 | -5 % | ×1,47 / ×2,5 |
| Server ×8 | 3 | P3 + RD + MS | ×17,3 / ×6,1 | ×11,8 / ×3,8 | ×16,3 / ×5,6 | -5 % | ×1,62 / ×1,85 |
| Server ×8 | 6 | Publié | ×60,2 / ×30,1 | ×36,9 / ×6,8 | ×56,3 / ×23,6 | -7 % | ×1,63 / ×4,2 |
| Server ×8 | 6 | P3 + RD + MS | ×39,5 / ×33,4 | ×13,2 / ×4,8 | ×35,1 / ×25,5 | -11 % | ×3,2 / ×5,0 |

- Les chiffres « Server Luck » des sections 2 à 5 et de la synthèse sont donc à lire environ 5 % plus bas (11 % en zone 6 avec le rayon K3, médian − 24 %), et la comparaison avec le publié ne change pas (lui aussi perd 5 à 7 %).
- Non simulé : l'épuisement des rayons (les meilleurs colis partent les premiers et ne reviennent qu'à la nuit), qui réduit encore un peu le bénéfice pour un serveur plein.
- 0/4, 2/4, Server ×2 et ×4 dans toutes les zones : `ARB-rayons-benefice.csv` ; durées par hypothèse : `ARB-rayons.csv`.

## 7. Mesure du crochetage

**Non, rien n'est mesuré aujourd'hui.** `Config/Telemetry.Events` n'a aucun événement de crochetage ; `Reveal/OpenPick` connaît le résultat (`Done(réussites, raison)`) mais ne l'envoie nulle part ; le serveur ne connaît pas l'appareil (`PreferredInput` n'est lu que côté client). Les « réussites moyennes » de la synthèse restent des hypothèses.

Mesure légère proposée (non codée) : un événement custom `LockpickSeries` par série finie, par `TelemetryService.LogEvent` (déjà en place).

| Élément | Contenu |
| --- | --- |
| Valeur | nombre de réussites (0 à 4) : la moyenne et la répartition se lisent directement |
| Champ 1 | `Level` : niveau de la compétence, lu par le serveur (`Skill_BoxLuck`) |
| Champ 2 | `Device` : Touch, KeyboardMouse ou Gamepad, annoncé par le client à l'ouverture (valeur parmi trois, validée ; sert seulement à la mesure, aucun effet en jeu) |
| Champ 3 | `End` : Picked, Miss ou Late, suivi de la zone (par exemple `Miss_Z3`) |
| Coût | un envoi par ouverture avec série ; au plus 5 niveaux × 3 appareils × 18 fins = 270 combinaisons (limite Roblox 8 000) ; 1 nom sur 100 ; très loin des 240 requêtes par minute à 6 joueurs |
| Risque joueur | aucun (mesure seule) ; l'appareil vient du client : une valeur fausse ne fausse que la statistique de ce joueur |
| Interrupteur | derrière `Features`, comme les autres mesures ; preuve : banc de `OpenPick` (un événement par série, bonne valeur) |

Avec deux semaines de données : taux de 0/4 à 4/4 par niveau et par appareil, donc le vrai revenu moyen de P3 pour un joueur réel, et l'écart téléphone / PC à corriger par les fenêtres du crochetage plutôt que par les coefficients.

## 8. Fichiers

| Fichier (même dossier, séparateur `;`) | Contenu |
| --- | --- |
| `ARB-combinaisons.csv` | publié et les 4 combinaisons × 13 profils de boosts × 0/4, 2/4, 4/4 × zones 1, 3, 6 : revenu moyen, médian, P99, meilleure rareté, meilleure rareté lourde (1 t, 10 t), objets mutés, Rainbow |
| `ARB-achats.csv` | valeur de chaque achat, seul et ajouté au cumul |
| `ARB-rayons.csv`, `ARB-rayons-benefice.csv` | rythme réel des rayons et bénéfice corrigé de la Server Luck |

Vérifié automatiquement : tout ce qui précède (calcul exact sur les vrais modules). Supposé : le moment de l'achat et des ouvertures dans le cycle jour / nuit ; la formule MS appliquée à toute la Luck. À jouer par Cantin : rien pour ces calculs.
