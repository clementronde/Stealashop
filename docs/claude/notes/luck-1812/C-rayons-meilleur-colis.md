# Étude Luck 18/12, partie C : meilleur colis de chaque zone et rayons (Server Luck)

Demande de Cantin du 18/12, points 6 et 7. Étude seulement : rien n'est changé dans `src/`, aucune valeur, aucun interrupteur. Base `b2c0b70e`.

## 0. En bref

1. **Meilleur colis** : aujourd'hui la Luck n'y change aucune rareté (zone 3, colis Rare : 66,80 % de Rare de ×1 à ×110). Règle recommandée **D1** : les raretés **sous** le colis ont leur poids × x^-0,5 (x = Luck relative à la référence 4/4 sans boost). Zone 3, colis Rare : 60,9 % (0/4 en variante Moyenne) → 66,8 % (4/4) → 77,7 % (×3) → 87,0 % (×11) → 92,0 % (×33). Le déclassement reste possible (8 % à ×33), aucune rareté absente de la zone n'apparaît, tous les colis suivent la même règle (la Luck fait aussi baisser les Communs des autres colis).
2. **ShelfStepUp** : garder **0,05**. Les tables de rayon (`Rarities.ZoneOdds`) ont été réglées avec cette valeur ; 0,10 augmente de 7 à 23 % le revenu moyen d'un joueur SANS boost (Secret de la zone 6 : 0,035 % → 0,045 %), ce qui contredit « 4/4 = l'ancien équilibrage ». D1 rend déjà la Luck visible sur tous les colis sans toucher la base.
3. **Rayons** : la règle actuelle (`OpenLuck.StockOdds`) sature dès ×1,5 en zone 3 et dès ×1,63 en zones 4 à 6 : ×2, ×4 et ×8 y donnent le même rayon, et la rareté la plus basse disparaît. Règle recommandée **K3, « par cran »** : chaque rareté × f^(0,4 × k), k = crans au-dessus de la plus basse de la zone (plafonné à 3), puis ramené à 100 %. ×2, ×4 et ×8 améliorent chacun le rayon, la plus basse reste présente (zone 3 : 33 → 27 → 22 → 17 %), Secret du rayon de la zone 6 : 0,045 % → 0,08 / 0,13 / 0,21 %.
4. **À faire valider par Cantin (offre vendue)** : avec K3, le **Server Luck ×2** améliore MOINS le rayon qu'aujourd'hui dans toutes les zones (zone 3 : revenu moyen du rayon ×1,19 au lieu de ×1,47) ; ×4 et ×8 améliorent PLUS. Avec D1 en plus, la perte au ×2 se réduit (zone 3 : ×1,47 au lieu de ×1,69, rayon et contenu ensemble). Aucune règle qui garde la rareté la plus basse à ×2 ne peut égaler l'actuel ×2 des zones 3 à 6 sans exploser au ×8 (section 4.4).
5. **Dépendance critique** : la caisse exclusive (99 R$) utilise la même fonction `OpenLuck.StockOdds` (`ChanceDetails.CrateWeights`, lue par `MonetizationService`). Changer `StockOdds` changerait en silence les chances d'une offre vendue : la nouvelle règle des rayons doit être une fonction à part (ou un changement de la caisse validé à part).

## 1. Méthode

- Script : `tools/ironix/equilibrage/sim-v1/etudes/luck-1812/run-C.sh` (+ `C.luau`). Il charge les **vrais modules** de `src/` dans le faux arbre du banc `chancesvraies` : `ShelfBoxes.ContentWeights` (table du colis, raretés de la zone, `ShelfStepUp`, montée au-dessus du colis), `OpenLuck.StockOdds`, `Rarities.ZoneOdds`, `Items.ByZone` et `DrawWeight`, `Formulas.ItemIncome`. Les règles proposées (D1 à D3, K1 à K4) sont appliquées **par-dessus** la sortie de ces modules, sans recopier leurs formules. Les variantes de `ShelfStepUp` sont des copies en mémoire du texte de `Config/ShelfOpen`.
- Nombres : **espérances exactes**. Contrôle : 100 000 tirages avec les vraies fonctions du serveur extraites de `StoreHeistService` (`drawShelfContent`, `drawRarity`) sur 5 colis et 3 rayons : plus grand écart 0,19 point (bruit attendu ; `C-sortie.txt`, fin).
- **x** = Luck relative : x = 1 est le joueur 4/4 sans boost, qui doit retrouver l'ancien équilibrage gratuit. La Luck passée au vrai `ContentWeights` est L = 1,67 × x (1,67 = moyenne exacte de l'ancienne table du ×N ; la montée au-dessus du colis est presque linéaire en L, donc L = 1,67 redonne l'ancienne moyenne). Les parties A et B fixent la vraie table déterministe ; ici seule compte la position relative x.
- Profils indicatifs (Luck additive comme aujourd'hui, crochetage multiplicatif) : 0/4 ou sans compétence en variante Moyenne x = 0,6 (Douce 0,8) ; 4/4 x = 1 ; ×2 permanent ou Server ×2 x = 2 ; ×3 Luck x = 3 ; Server ×4 x = 4 ; Server ×8 x = 8 ; ×3 + Server ×8 x = 11 ; avec l'événement LUCK ×3 en plus x = 33.
- Revenu « à 10 kg » : revenu moyen de l'objet sorti (rareté et objet, `Formulas.ItemIncome` pondéré par `DrawWeight`), sans poids ni mutation. Dans le nouveau modèle déterministe, le poids et la mutation sont tirés indépendamment de la rareté à Luck donnée : leurs gains (parties A et B) **multiplient** ceux de ce document. La Luck garde son effet sur le poids et les mutations dans tous les colis, meilleur colis compris.
- Monotonie vérifiée par le script : pour chaque règle, chaque zone, chaque colis et x de 0,6 à 33, le revenu moyen ne baisse jamais et la part « rareté ≥ r » ne baisse jamais, pour toute rareté r (une réussite de plus ne dégrade jamais) : **0 violation**.

## 2. Meilleur colis : la Luck réduit les déclassements

### 2.1 Les règles comparées

Pour un colis de rareté B, chaque rareté R **sous** B (k = crans sous B) a son poids multiplié par g(x), puis tout est ramené à 100 %. La rareté du colis et le dessus suivent la règle d'aujourd'hui (`AboveBox`, `ShelfStepUp`). Une rareté absente de la zone reste à 0.

| Règle | g(x) | Idée |
| --- | --- | --- |
| D0 (actuelle) | 1 | la Luck n'agit qu'au-dessus du colis |
| D1 | x^-0,5 | déclassements réduits en racine |
| D2 | x^-1 | déclassements divisés par la Luck |
| D3 | x^(-0,5·k) | plus un déclassement est profond, plus il fond |

À x = 1, toutes les règles donnent exactement l'ancien équilibrage (le pivot est la référence 4/4). Sous x = 1 (0/4, sans compétence), les déclassements remontent un peu : le crochetage se sent aussi sur le meilleur colis.

### 2.2 Part de la rareté du colis dans le meilleur colis de chaque zone (revenu à 10 kg rapporté à x = 1)

| Zone, colis | Règle | x 0,6 (0/4 Moyenne) | x 0,8 | x 1 (4/4) | x 2 | x 3 | x 8 | x 11 | x 33 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1, Peu commun | D0 | 73,65 % | 73,65 % | 73,65 % | 73,65 % | 73,65 % | 73,65 % | 73,65 % | 73,65 % |
| | **D1** | 68,41 % (×0,93) | 71,43 % | 73,65 % | 79,81 % | 82,88 % (×1,12) | 88,77 % | 90,26 % (×1,21) | 94,14 % (×1,26) |
| | D2 | 62,65 % (×0,86) | 69,10 % | 73,65 % | 84,83 % | 89,35 % (×1,20) | 95,72 % | 96,85 % | 98,93 % (×1,32) |
| 2 et 3, Rare | D0 | 66,80 % | 66,80 % | 66,80 % | 66,80 % | 66,80 % | 66,80 % | 66,80 % | 66,80 % |
| | **D1** | 60,91 % (×0,92) | 64,28 % | 66,80 % | 73,99 % | 77,70 % (×1,16) | 85,05 % | 86,97 % (×1,29) | 92,04 % (×1,36) |
| | D2 | 54,69 % (×0,83) | 61,68 % | 66,80 % | 80,09 % | 85,78 % (×1,27) | 94,15 % | 95,68 % | 98,52 % (×1,45) |
| | D3 | 59,01 % (×0,89) | 63,52 % | 66,80 % | 75,62 % | 79,83 % (×1,19) | 87,45 % | 89,27 % | 93,78 % (×1,39) |
| 4, Épique | D1 | 59,00 % | 62,43 % | 65,01 % | 72,43 % | 76,29 % (×1,17) | 84,01 % | 86,04 % (×1,31) | 91,43 % (×1,39) |
| 5, Légendaire | D1 | 58,32 % | 61,77 % | 64,37 % | 71,87 % | 75,78 % (×1,17) | 83,63 % | 85,70 % (×1,32) | 91,21 % (×1,40) |
| 6, Secret | D1 | 57,35 % | 60,83 % | 63,45 % | 71,06 % | 75,04 % (×1,18) | 83,08 % | 85,20 % (×1,33) | 90,89 % (×1,42) |
| 6, Secret | D2 | 51,02 % | 58,14 % | 63,45 % | 77,64 % | 83,89 % | 93,28 % | 95,02 % | 98,28 % (×1,53) |

Toutes les valeurs, tous les colis et toutes les règles : `C1_contenu_colis.csv`.

Lecture :
- **D2** rend le meilleur colis presque garanti dès les gros boosts (98 % à ×33) et pénalise le plus 0/4 (zone 3 : 54,7 %, soit 12 points de moins que l'ancien gratuit). Écarté.
- **D3** ressemble à D1 avec une règle plus difficile à expliquer (un exposant par cran) pour un gain minime. Écarté.
- **D1** : progression lisible à chaque palier, déclassement encore possible avec les plus gros boosts (zone 6 : 9 % à ×33), gain de revenu limité dans le meilleur colis (×1,16 à ×3, ×1,36 à ×33 à 10 kg). Le coefficient 0,5 est le réglage à affiner.

### 2.3 Les autres colis profitent aussi de D1

D1 s'applique à tous les colis : c'est le point 5A de Cantin (« diminuer les chances d'obtenir une rareté inférieure »), que la règle actuelle ne fait pas (« la chance ne fait pas baisser les raretés sous le colis », document d'hier, 4.3).

| Colis Peu commun de la zone 3 (le plus courant) | x 0,6 | x 1 | x 3 | x 11 | x 33 |
| --- | --- | --- | --- | --- | --- |
| D0 Commun / Peu commun / Rare | 26,2 / 73,2 / 0,57 | 26,1 / 73,0 / 0,95 | 25,6 / 71,6 / 2,79 | 23,8 / 66,6 / 9,52 | 20,0 / 56,0 / 24,0 |
| D1 Commun / Peu commun / Rare | 31,4 / 68,0 / 0,53 | 26,1 / 73,0 / 0,95 | 16,6 / 80,3 / 3,13 | 8,6 / 80,0 / 11,4 | 4,2 / 67,1 / 28,7 |
| Revenu à 10 kg rapporté à x = 1 : D0 / D1 | ×0,91 / ×0,85 | ×1 / ×1 | ×1,46 / ×1,63 | ×3,13 / ×3,75 | ×6,72 / ×8,05 |

Avec ×3 Luck, le joueur voit enfin les Communs baisser (26 % → 17 %) au lieu de rester à 25,6 %. Le surcroît de revenu dû à D1 reste modéré (×1,63 au lieu de ×1,46 à ×3).

### 2.4 Exemples d'objets, colis Rare de la zone 3, règle D1

Part de la rareté (`C1_contenu_colis.csv`) × part de l'objet dans sa rareté (`DrawWeight` du catalogue zone 3 : 28,68 / 26,07 / 23,70 / 21,55 %, document d'hier 2.4).

| Objet | x 0,6 (0/4 Moyenne) | x 1 (4/4, ancien gratuit) | x 3 (×3 Luck) | x 11 (×3 + Server ×8) |
| --- | --- | --- | --- | --- |
| Decorated Tree (Rare) | 17,47 % | 19,16 % | 22,28 % | 24,94 % |
| Santa's Sleigh (Rare) | 13,13 % | 14,39 % | 16,74 % | 18,74 % |
| Snow Globe (Peu commun) | 8,04 % | 6,83 % | 4,58 % | 2,68 % |
| Glass Ornament (Commun) | 3,18 % | 2,70 % | 1,81 % | 1,06 % |

### 2.5 Dépendances si D1 est retenu

- Mettre la règle dans `ShelfBoxes.ContentWeights` : le tirage du serveur (`StoreHeistService.itemRarityWeights`), la cote « 1 IN N » (`ItemOdds`) et la vue « Odds » (`ChanceDetails`) la lisent tous ; une seule source, comme aujourd'hui.
- Le pivot x = 1 doit être la Luck de référence de la nouvelle table déterministe (constante de Config). Deux appelants passent aujourd'hui `luck = 1` en voulant dire « sans Luck » : `UnboxService` (ligne 1969) et la démo client `CinemaV22` (ligne 260). Si la référence n'est pas 1, ces appels deviendraient « sous la référence » (plus de déclassements) : à revoir avec la table des parties A et B.
- La Luck sous ×1 passe aujourd'hui par `LuckRecal.Boost` (recalage du crochetage, à supprimer selon la décision de Cantin) : D1 la remplace naturellement pour le dessous du colis.
- Rayons d'événement, camion, tour : `ContentWeights` sans zone ; D1 s'y appliquerait aussi si on ne la limite pas aux rayons (à décider ; V0 : rayons de magasin seulement, comme `ShelfStepUp`).

## 3. ShelfStepUp

`ShelfStepUp` divise la montée au-dessus du colis (×0,05 par cran). Objet sorti d'un colis pris au hasard du rayon (sans Server Luck), règle D0 ; revenu à 10 kg rapporté à ShelfStepUp 0,05 et x = 1 (`C2_shelfstepup.csv`, aussi avec D1).

| ShelfStepUp | Revenu x = 1 (base), zones 1 / 2 / 3 / 4 / 5 / 6 | Revenu x = 11, zones 1 / 2 / 3 / 4 / 5 / 6 | Rare zone 3 (objet) x 1 / 3 / 11 | Secret zone 6 (objet) x 1 / 3 / 11 |
| --- | --- | --- | --- | --- |
| 0,03 | 0,96 / 0,95 / 0,94 / 0,97 / 0,97 / 0,92 | 1,51 / 1,70 / 1,81 / 1,38 / 1,39 / 1,85 | 1,71 / 2,44 / 5,21 % | 0,032 / 0,037 / 0,060 % |
| **0,05 (actuel)** | 1 / 1 / 1 / 1 / 1 / 1 | 1,88 / 2,21 / 2,40 / 1,66 / 1,67 / 2,59 | 1,96 / 3,16 / 7,55 % | 0,035 / 0,046 / 0,089 % |
| 0,10 | 1,09 / 1,14 / 1,15 / 1,07 / 1,08 / 1,23 | 2,70 / 3,38 / 3,69 / 2,31 / 2,32 / 4,63 | 2,57 / 4,90 / 12,74 % | 0,045 / 0,077 / 0,185 % |
| 0,15 | 1,19 / 1,28 / 1,30 / 1,15 / 1,15 / 1,52 | 3,40 / 4,42 / 4,79 / 2,88 / 2,90 / 6,88 | 3,17 / 6,56 / 17,15 % | 0,061 / 0,121 / 0,310 % |
| 0,20 | 1,28 / 1,42 / 1,45 / 1,23 / 1,23 / 1,87 | 4,00 / 5,36 / 5,74 / 3,40 / 3,42 / 9,31 | 3,78 / 8,15 / 20,94 % | 0,081 / 0,177 / 0,459 % |
| 0,30 | 1,46 / 1,72 / 1,75 / 1,39 / 1,40 / 2,75 | 5,00 / 7,01 / 7,29 / 4,31 / 4,33 / 14,58 | 4,96 / 11,14 / 27,19 % | 0,137 / 0,324 / 0,809 % |

Conclusion : **garder 0,05**.
- Toute autre valeur change la base de TOUS les joueurs, boost ou non (0,10 : +7 à +23 % de revenu moyen à x = 1). Elle casse l'objectif « 4/4 = ancien équilibrage » et les repères de calibrage de `ZoneOdds` (Secret de 0,02 à 0,05 %, rareté qui apparaît de 1 à 3 %), sauf à recalibrer `ZoneOdds` en même temps.
- La zone 6 réagit le plus (4 crans du Rare au Secret) : à 0,20, Secret ×2,3 à la base et ×10 de revenu à x = 11 contre ×2,6 : risque d'inflation et de jackpots.
- Le défaut ressenti d'aujourd'hui (pourcentages « qui ne bougent pas ») vient surtout de ce que le dessous du colis ne baisse jamais ; D1 le corrige sans toucher la base. Si Cantin veut quand même une montée plus visible, 0,10 avec `ZoneOdds` recalibrés est la seule variante raisonnable (à mesurer dans un second temps).

## 4. Rayons et Server Luck

### 4.1 Saturation actuelle (`OpenLuck.StockOdds`, règle K0)

Rareté des colis mis en rayon, en % (de la plus basse à la plus haute de la zone) :

| Zone | ×1 | ×1,5 | ×2 | ×4 | ×8 | Saturé à |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 97 / 3 | 95,5 / 4,5 | 94 / 6 | 88 / 12 | 76 / 24 | ×33,3 |
| 2 | 74 / 24,8 / 1,2 | 61 / 37,2 / 1,8 | 48 / 49,6 / 2,4 | **0** / 95,38 / 4,62 | 0 / 95,38 / 4,62 | ×3,85 |
| 3 | 33 / 65 / 2 | **0** / 97,01 / 2,99 | 0 / 97,01 / 2,99 | idem | idem | ×1,49 |
| 4 | 38,5 / 37,5 / 21,2 / 2,8 | 7,75 / 56,25 / 31,8 / 4,2 | **0** / 60,98 / 34,47 / 4,55 | idem | idem | ×1,63 |
| 5 | 38,7 / 37,5 / 21 / 2,8 | 8,05 / 56,25 / 31,5 / 4,2 | **0** / 61,17 / 34,26 / 4,57 | idem | idem | ×1,63 |
| 6 | 38,9 / 36,4 / 24,235 / 0,42 / 0,045 | 8,35 / 54,6 / 36,35 / 0,63 / 0,07 | **0** / 59,57 / 39,66 / 0,69 / 0,07 | idem | idem | ×1,63 |

Dans les zones 3 à 6, ×2, ×4 et ×8 donnent exactement le même rayon. Contrôle par 100 000 tirages de `drawRarity` (zone 3 ×2, zone 6 ×8, zone 2 ×4) : écart ≤ 0,2 point.

### 4.2 Les règles comparées (toutes : poids de `ZoneOdds` multipliés, puis ramenés à 100 % ; la plus basse n'est jamais vidée)

| Règle | Facteur de la rareté située k crans au-dessus de la plus basse de la zone |
| --- | --- |
| K1 | f pour toute rareté au-dessus de la plus basse (k ≥ 1) |
| K2 | f^(0,5·k), sans plafond |
| **K3** | f^(0,4·min(k, 3)) |
| K4 | f^(0,5·min(k, 3)) |

Balayage complet de β (0,30 à 0,50) et du plafond de k (2, 3, sans) : `C5_balayage_rayon.csv` et `C-sortie.txt`.

### 4.3 Rayons obtenus (% des colis mis en rayon)

| Zone | Règle | ×1 | ×2 | ×4 | ×8 |
| --- | --- | --- | --- | --- | --- |
| 1 | K3 | 97 / 3 | 96,1 / 3,9 | 94,9 / 5,1 | 93,4 / 6,6 |
| 2 | K3 | 74 / 24,8 / 1,2 | 68,0 / 30,1 / 1,9 | 61,3 / 35,7 / 3,0 | 53,9 / 41,5 / 4,6 |
| 3 | K3 | 33 / 65 / 2 | 27,0 / 70,2 / 2,9 | 21,7 / 74,3 / 4,0 | 17,1 / 77,4 / 5,5 |
| 3 | K4 | 33 / 65 / 2 | 25,6 / 71,3 / 3,1 | 19,3 / 76,0 / 4,7 | 14,2 / 79,0 / 6,9 |
| 4 | K3 | 38,5 / 37,5 / 21,2 / 2,8 | 29,3 / 37,7 / 28,1 / 4,9 | 21,1 / 35,7 / 35,2 / 8,1 | 14,2 / 31,9 / 41,4 / 12,6 |
| 5 | K3 | 38,7 / 37,5 / 21 / 2,8 | 29,5 / 37,7 / 27,9 / 4,9 | 21,2 / 35,8 / 34,9 / 8,1 | 14,4 / 32,0 / 41,1 / 12,6 |
| 6 | K3 | 38,9 / 36,4 / 24,2 / 0,42 / 0,045 | 29,9 / 36,9 / 32,4 / 0,74 / 0,08 | 21,8 / 35,6 / 41,2 / 1,24 / 0,13 | 15,2 / 32,7 / 50,0 / 1,99 / 0,21 |
| 6 | K4 | idem | 27,8 / 36,7 / 34,6 / 0,85 / 0,09 | 18,3 / 34,3 / 45,7 / 1,58 / 0,17 | 11,2 / 29,7 / 56,0 / 2,74 / 0,29 |
| 6 | K2 | idem | 27,7 / 36,7 / 34,6 / 0,85 / 0,13 | 18,3 / 34,2 / 45,6 / 1,58 / 0,34 | 11,2 / 29,6 / 55,7 / 2,73 / 0,83 |

- K1 ne fait qu'enlever des colis de la plus basse : les raretés du dessus gardent leurs proportions entre elles (zone 6 : Secret 0,045 → 0,07 % à ×8). Peu de progrès pour les raretés rares ; écarté.
- K2 sans plafond fait exploser le Secret de la zone 6 (colis Secret ×18 à ×8 ; objet Secret 1 sur 135, section 4.5). Écarté.
- K3 et K4 : chaque palier améliore réellement, la plus basse reste présente à ×8 (zones 3 à 6 : 11 à 17 % au lieu de 0).

### 4.4 Effet sur le revenu : rayon seul, puis rayon et contenu

Rayon seul (contenu de référence x = 1), revenu moyen à 10 kg d'un colis pris au hasard, rapporté à ×1, pour ×2 / ×4 / ×8 :

| Règle | Zone 1 | Zone 2 | Zone 3 | Zone 4 | Zone 5 | Zone 6 |
| --- | --- | --- | --- | --- | --- | --- |
| K0 actuelle | 1,26 / 1,77 / 2,80 | 1,90 / 3,55 / 3,55 | 1,47 / 1,47 / 1,47 | 1,62 / 1,62 / 1,62 | 1,63 / 1,63 / 1,63 | 1,63 / 1,63 / 1,63 |
| β 0,30, k ≤ 3 | 1,06 / 1,13 / 1,21 | 1,25 / 1,58 / 1,99 | 1,14 / 1,30 / 1,49 | 1,43 / 2,00 / 2,73 | 1,43 / 2,00 / 2,74 | 1,39 / 1,90 / 2,55 |
| **K3 (β 0,40, k ≤ 3)** | 1,08 / 1,18 / 1,31 | 1,35 / 1,84 / 2,51 | 1,19 / 1,43 / 1,71 | 1,60 / 2,47 / 3,63 | 1,60 / 2,47 / 3,64 | 1,54 / 2,31 / 3,37 |
| K4 (β 0,50, k ≤ 3) | 1,10 / 1,24 / 1,43 | 1,46 / 2,15 / 3,17 | 1,25 / 1,56 / 1,96 | 1,79 / 3,01 / 4,70 | 1,79 / 3,02 / 4,71 | 1,71 / 2,80 / 4,40 |

Rayon et contenu ensemble (contenu à x = f, Server Luck seule), revenu à 10 kg rapporté à ×1, et part des objets de la rareté la plus basse de la zone à ×1 / ×2 / ×8 :

| Règles | Zone 1 | Zone 2 | Zone 3 | Zone 4 | Zone 5 | Zone 6 |
| --- | --- | --- | --- | --- | --- | --- |
| K0 + D0 (actuelles) | 1,35 / 2,02 / 3,29 (97/94/78 %) | 2,14 / 4,86 / 6,50 (80/60/24) | 1,69 / 2,12 / 2,93 (50/25/24) | 1,74 / 1,97 / 2,40 (50/19/18) | 1,75 / 1,97 / 2,41 (50/19/18) | 1,91 / 2,46 / 3,50 (50/19/18) |
| **K3 + D1** | 1,20 / 1,52 / 2,03 (97/95/88) | 1,64 / 2,75 / 4,69 (80/73/55) | 1,47 / 2,23 / 3,49 (50/41/24) | 1,88 / 3,36 / 5,72 (50/38/18) | 1,88 / 3,37 / 5,75 (50/38/18) | 1,98 / 3,96 / 8,05 (50/39/19) |
| K4 + D1 | 1,23 / 1,59 / 2,17 | 1,76 / 3,16 / 5,65 | 1,54 / 2,41 / 3,83 | 2,09 / 4,04 / 7,17 | 2,10 / 4,06 / 7,21 | 2,19 / 4,74 / 10,21 |

Le compromis est inévitable : garder la rareté la plus basse à ×2 (demande de Cantin) retire au ×2 une partie de son effet actuel dans les zones où l'actuel vide la plus basse d'un coup. Pour retrouver le ×2 d'aujourd'hui en zone 3 (×1,47 rayon seul), il faudrait β ≈ 1, ce qui donne au ×8 un Secret de la zone 6 plusieurs dizaines de fois plus fréquent. **Conséquence commerciale à présenter à Cantin** (point 8 : aucune réduction sans son accord) :
- Server ×2 (19 R$) : moins bon qu'aujourd'hui dans les zones 1 à 3 (zone 3, rayon et contenu : ×1,47 au lieu de ×1,69 ; zone 2 : ×1,64 au lieu de ×2,14 ; zone 1 : ×1,20 au lieu de ×1,35), à peu près égal ou meilleur dans les zones 4 à 6 ;
- Server ×4 (49 R$) et ×8 (99 R$) : nettement meilleurs dans les zones 3 à 6, moins bons dans les zones 1 et 2 (où l'actuel n'est pas saturé).
- Ces chiffres sont à 10 kg : le poids et les mutations (parties A et B) s'y ajoutent dans les deux cas.

### 4.5 Zone 6 : Mythiques et Secrets (objet sorti d'un colis pris au hasard du rayon)

Rayon et contenu (x = f), part des objets Mythiques et Secrets, et revenu à 10 kg rapporté à ×1 :

| Règles | ×1 | ×2 | ×4 | ×8 |
| --- | --- | --- | --- | --- |
| K0 + D0 (actuelles) | M 0,50 %, S 0,035 % (1 sur 2 896) | M 1,16 %, S 0,066 % (1 sur 1 513), ×1,91 | M 1,84 %, S 0,085 % (1 sur 1 179), ×2,46 | M 3,13 %, S 0,121 % (1 sur 830), ×3,50 |
| K0 + D1 | idem | M 1,29 %, S 0,074 % (1 sur 1 354), ×2,12 | M 2,19 %, S 0,103 % (1 sur 972), ×2,94 | M 3,91 %, S 0,154 % (1 sur 648), ×4,39 |
| **K3 + D1** | idem | M 1,18 %, S 0,077 % (1 sur 1 293), ×1,98 | M 2,67 %, S 0,172 % (1 sur 581), ×3,96 | M 5,76 %, S 0,385 % (1 sur 260), ×8,05 |
| K4 + D1 | idem | M 1,30 %, S 0,088 % (1 sur 1 138), ×2,19 | M 3,11 %, S 0,216 % (1 sur 464), ×4,74 | M 6,85 %, S 0,520 % (1 sur 192), ×10,21 |
| K2 + D1 (écartée) | idem | M 1,30 %, S 0,115 % (1 sur 873) | M 3,13 %, S 0,347 % (1 sur 288) | M 6,87 %, S 0,961 % (1 sur 104), ×15,35 |

Avec K3 + D1, sous Server ×8 en zone 6, le Secret reste exceptionnel (1 ouverture sur 260 au lieu de 1 sur 830 aujourd'hui) et le Mythique sort environ 1 fois sur 17. C'est l'endroit où le risque d'inflation est le plus fort (revenu ×8 à 10 kg, avant le poids) : si Cantin le juge trop fort, β 0,30 (rayon seul ×2,55 à ×8 au lieu de ×3,37) est le réglage de repli.

## 5. Recommandation pour la synthèse

1. **Contenu des colis : D1**, déclassements × (Luck / Luck de référence)^-0,5, sur tous les colis des rayons de magasin, dans `ShelfBoxes.ContentWeights`. Le meilleur colis devient sensible à la Luck (zone 3 : 60,9 % à 0/4 Moyenne, 66,8 % à 4/4, 77,7 % à ×3, 87,0 % à ×11), les Communs baissent enfin avec la Luck, aucune rareté nouvelle dans une zone, monotone (0 violation).
2. **ShelfStepUp : 0,05 inchangé** (base calibrée ; toute autre valeur change les tirages de tous les joueurs).
3. **Rayons : K3**, colis × f^(0,4·min(k,3)) pour la Server Luck, la plus basse jamais vidée. ×2, ×4, ×8 progressent dans toutes les zones ; Secret de la zone 6 à ×8 : 1 sur 260 (aujourd'hui 1 sur 830). Réglage : β (0,30 à 0,50).
4. **À trancher par Cantin** : la baisse du ×2 dans les zones 1 à 3 et du ×4 / ×8 dans les zones 1 et 2 (offres vendues, section 4.4), contre le gain des ×4 et ×8 dans les zones 3 à 6.
5. **À ne pas oublier au codage** : nouvelle fonction pour les rayons, sans toucher `OpenLuck.StockOdds` tant que la caisse exclusive s'en sert (`ChanceDetails.CrateWeights`, `MonetizationService`) ; vue « Odds » (`ChanceDetails`, ligne 345, colonne « After » de la Server Luck) à brancher sur la même fonction ; pivot de D1 = Luck de référence de la table déterministe (appels avec `luck = 1` de `UnboxService` et `CinemaV22` à revoir) ; « 1 IN N » (`ItemOdds`) suit automatiquement `ContentWeights`.

Supposé, non mesuré ici : la valeur exacte de la Luck de référence et des coefficients du crochetage (parties A et B) ; l'effet du poids et des mutations, qui multiplie les revenus de ce document.

## 6. Fichiers

- `docs/claude/notes/luck-1812/C1_contenu_colis.csv` : toutes les zones, tous les colis, règles D0 à D3, x de 0,6 à 33 (parts de chaque rareté, revenu à 10 kg).
- `docs/claude/notes/luck-1812/C2_shelfstepup.csv` : ShelfStepUp 0,03 à 0,30, règles D0 et D1, objet d'un colis au hasard du rayon.
- `docs/claude/notes/luck-1812/C3_rayons.csv` : rareté des colis mis en rayon, règles K0 à K4, Server Luck ×1 à ×8.
- `docs/claude/notes/luck-1812/C4_objets_rayon.csv` : objet sorti d'un colis au hasard du rayon, K0 à K4 × D0, D1, D3.
- `docs/claude/notes/luck-1812/C5_balayage_rayon.csv` : balayage β et plafond de k.
- `docs/claude/notes/luck-1812/C-sortie.txt` : sortie texte complète, dont le contrôle par 100 000 tirages.
- Script : `tools/ironix/equilibrage/sim-v1/etudes/luck-1812/run-C.sh` et `C.luau` (`bash run-C.sh` depuis la racine du dépôt).
