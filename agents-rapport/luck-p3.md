# Luck P3 : implémentation (Cantin, 18/12, décision définitive comprise)

Base `e9d6bfc2`. Interrupteurs : `LuckP3 = false` (PROD, attend l'accord final de Cantin), `LuckP3Dev = true` (jeu DEV) ; `LockpickSeriesEvent = true` et `…Dev = true` (mesure seule). Rien poussé.
Statut : **Codé · Vérifié auto** (bancs ci-dessous) · Validé humainement : non (à jouer par Cantin sur le DEV publié) · En PROD : non.

## Ce qui est codé

| Élément | Où |
| --- | --- |
| Valeurs : références 1,66 (rareté) et 1,584 (poids), coefficients P3 (rareté 60 à 100 %, poids 80 à 100 %, mutations 36 à 100 %), D1 (0,5), K3 (0,4 ; 3 crans), exposants des mutations | `src/shared/Config/LuckP3.luau` (neuf) |
| `CombineBoosts` : multiplication intégrale, **aucun plafond** (×48, ×144 avec l'événement) ; `ServerMutationRule` : mutations normales de P3, sans la variante MS, **sans plafond de Luck** | `Config/LuckP3.luau` |
| La règle, pure, commune au tirage et à l'affichage (`On`, `Coefficient`, `Boosts`, `Lucks`, `ContentWeights`, `WeightLuck`, `EffectChances`, `RollEffect`, `ShelfOdds`) | `src/shared/LuckP3.luau` (neuf) |
| Tirage : plus de ×N ; chance de l'ouverture = total des boosts (`OpenLuck.P3Boosts`) ; Luck = coefficient(réussites ; 0 sans série) × boosts ; rareté (D1), poids, mutation par la règle P3 | `StoreHeistService.startReveal`, `drawShelfContent`, `drawItemRarity`, `itemRarityWeights`, `drawMutation` (paramètre facultatif `p3`) |
| Rayons sous Server Luck : `OpenLuck.ShelfOdds` (K3 allumé, `StockOdds` coupé) | `OpenLuck`, `StoreHeistService.drawRarity`, `ChanceDetails.ShelfStock` |
| Caisse exclusive, allumé : bonus multipliés (`CrateLuck`) et plus de saturation à ×2,5 (`CrateWeights`, règle continuée en cascade) ; coupé : `StockOdds` et chances publiées, inchangées | `ChanceDetails` |
| Vue des chances : `P3Lucks`, `Box`, `ShelfStock`, `Mutations`, `Weights` (neuf) ; `ForOffer` donne mutations et poids pour toute offre de chance ; onglets crochetage d'OddsConform réutilisés | `ChanceDetails`, `RobuxShop/ChanceView` |
| « 1 IN N » : chance exacte de l'objet au tirage de référence (4/4, sans boost) | `ItemOdds.Chance` |
| Mesure `LockpickSeries` (réussites ; champs Level, Device, End et zone) : appareil envoyé par le client avec chaque appui (3e argument facultatif de `LockpickPress`, entier borné de 1 à 3) | `StoreHeistService.Pick.Measure`, `Reveal/OpenPick.Device`, `Net/Definitions`, `LockpickController`, `Config/Telemetry` |
| `ShelfStepUp` 0,05 | inchangé (`ShelfBoxes.ContentWeights` reçoit un 4e paramètre `exact`) |

Non touché : InventoryController, pose au sol d'UnboxService, CarryService, nuit, PvPService, TrainingService, UI de Clément, modules `Rendu`, prix et produits Robux, `LuckRecal`, `Lockpick`, `ZoneLuckScale`, `UnboxPlan`, aucun champ de profil.

## Anciens plafonds qui neutralisaient un boost : ce que j'ai trouvé, ce que j'ai fait

| Plafond | Effet | Fait |
| --- | --- | --- |
| Plafond ×50 des boosts (ma V0, règle M) | ×144 ramené à ×50 | **Retiré** |
| Luck des mutations bornée à ×100 (garde-fou de l'étude B) | ×144 = ×100 pour les mutations | **Retiré** ; le total des effets atteint 100 % seulement vers ×1 000 (méga tirage d'admin), où il est ramené à 100 % en gardant les proportions |
| Mutations publiées : chaque effet × Server Luck, 100 % d'objets mutés dès ×7, ×3 Luck et ×2 Luck sans effet | boosts personnels sans effet, Server ×8 saturée | **Remplacé** sur les colis de rayon (allumé) |
| Rayons publiés (`StockOdds`) : saturés dès ×1,5 à ×3,85, ×2 = ×4 = ×8 dans les zones 3 à 6 | Server ×4 et ×8 sans effet sur le rayon | **Remplacé** par K3 (allumé) |
| Meilleur colis de chaque zone : aucune rareté changée par la Luck | ×3 Luck sans effet sur ce colis (le problème de départ de Cantin) | **Corrigé** par D1 (allumé) |
| Caisse exclusive : saturée à ×2,5, bonus additionnés | ×3, ×8 et ×48 donnaient la même caisse | **Retiré** derrière `LuckP3` : bonus multipliés, règle continuée (tableau 9 de `TABLEAU-FINAL.md`). Point commercial à regarder : voir « Risques » |
| Roue (`Wheel.LuckyWeights`, `OpenLuck.Shift`, bonus additionnés) | même saturation que la caisse | **Non touché** (hors des colis ; aucun tour payant en vente). À décider |
| Camions, fourgon, Fortune Tower, rayons d'événement (`startOpening`), colis offerts | ×N tiré, bonus additionnés (×3 et ×8 = ×11), mutations publiées, `EventSofter` | **Non touché** (la synthèse les laissait à l'ancien équilibrage, non chiffrés). À décider : ils ne suivent pas « multiplication intégrale » |

## Vérifié automatiquement

- **Banc `luckp3`** (`tools/ironix/bancs/luckp3-banc`, inscrit au lanceur avec `luckp3mut`) : 305 vérifications, 0 échec (on 265, off 34, depot 6).
  - Littéraux de l'étude (`S-profils`, `S-mutations`, `S-rayons`, `S-objets`) : rayons K3, part de la meilleure rareté par colis (zones 1, 3, 6 ; 0/4 et 4/4 ; sans boost, ×3, Server ×8, ×48), poids (250 kg, 1 t, 10 t et plus), mutations.
  - **Propriétés demandées par Cantin, sans la formule** : 1 050 cas (6 zones × chaque colis × 10 paliers de Luck de ×1 à ×2 880 × 0/4 à 4/4) : probabilités ≥ 0, total 100 %, ni NaN ni infini ; P(rareté ≥ r) jamais en baisse et en vraie hausse à chaque palier, meilleur colis de chaque zone compris ; chaque réussite améliore ; poids (5 classes et 13 paliers) et mutations (7 effets) en dominance stricte ; 56 « achat ajouté à un état de boosts » (gamepass, dose, palier de Server Luck, avec ou sans événement) tous bénéfiques, rayon compris ; ×50 < ×100 < ×144 pour les mutations ; jamais 100 % d'objets mutés à ×144.
  - **Vue = serveur exactement** : 3 390 bornes de tirage (fonctions extraites de `StoreHeistService`, hasard posé juste avant et juste après chaque borne) tombent sur les pourcentages cumulés de la vue ; plus 200 000 tirages par cas (rareté, mutation, poids, rayon).
  - Caisse exclusive : chances publiées jusqu'à ×2,5, attentes calculées à la main au-delà (×3 à ×288), meilleure case en hausse à chaque palier.
  - Mesure : remote borné, événement, valeur et champs joués sur un faux TelemetryService, interrupteur coupé = rien.
  - Coupé (off) et fichier tel quel côté PROD (depot) : rayons = `StockOdds`, vue = publié, aucune ligne de poids.
- **Mutants** : voir la fin (20 mutants).
- **Typecheck A/B** (`e9d6bfc2` contre l'arbre) : 28 / 1 des deux côtés, aucune erreur nouvelle, require inconnus 0.
- **Bancs voisins** : voir la fin.

## Tableau pour Cantin

`docs/claude/notes/luck-1812/TABLEAU-FINAL.md` (écrit par le banc avec les vrais modules). Extrait, zone 3, 4/4 :

| | Sans boost | ×2 | ×3 | ×8 | ×48 | ×144 |
| --- | --- | --- | --- | --- | --- | --- |
| Colis Peu commun : Commun | 26,1 % | 19,8 % | 16,6 % | 10,3 % | 3,09 % | 1,03 % |
| Colis Peu commun : Peu commun | 73,0 % | 78,2 % | 80,3 % | 81,3 % | 59,8 % | 34,6 % |
| Colis Peu commun : Rare | 0,94 % | 2,02 % | 3,11 % | 8,40 % | 37,1 % | 64,4 % |
| Meilleur colis (Rare) : Commun | 9,41 % | 7,37 % | 6,32 % | 4,23 % | 1,90 % | 1,13 % |
| Meilleur colis (Rare) : Peu commun | 23,8 % | 18,6 % | 16,0 % | 10,7 % | 4,80 % | 2,85 % |
| Meilleur colis (Rare) : Rare | 66,8 % | 74,0 % | 77,7 % | 85,1 % | 93,3 % | 96,0 % |
| Objets mutés | 14,2 % | 17,1 % | 19,1 % | 25,1 % | 42,1 % | 58,4 % |
| Rainbow | 0,20 % | 0,28 % | 0,35 % | 0,57 % | 1,39 % | 2,40 % |
| Poids de 250 kg et plus | 6,39 % | 9,12 % | 11,2 % | 18,2 % | 40,0 % | 57,5 % |
| dont Colossal (2,5 t et plus) | 1,49 % | 2,52 % | 3,40 % | 6,87 % | 20,8 % | 34,9 % |

Chaque objet, le 0/4, la zone 6, les rayons et la caisse : dans le fichier.

## Choix pris là où les textes laissaient deux lectures

1. **Camions, fourgon, Fortune Tower, rayons d'événement, colis offerts** : non touchés (tableau des plafonds). La pluie d'objets tire la rareté de sa caisse par `drawRarity`, donc par K3.
2. **Compteur « ×N LUCK » et cinématique** : aucune retouche. La chance affichée part du total des boosts (×1 sans boost), le crochetage ajoute toujours + 1,5 par réussite dans l'unité de la zone, la vraie hausse est derrière (coefficients). Les gains visuels des coups du joueur sans compétence ne sont pas touchés (décision de Clément à prendre, synthèse section 6 point 3).
3. **« 1 IN N »** : cote de l'objet au tirage de référence (4/4, sans boost), la même pour tous ; pas la cote du joueur.
4. **Cadeau du groupe (×2) et tuile Box Luck** : dans `CombineBoosts` (multipliés). Avec le cadeau, le plus gros cumul est ×288.
5. **Méga tirage d'un admin** : multiplié après le total des boosts.
6. **Chance imposée par le tuto** : tirage publié avec sa chance ; contenu imposé : inchangé.
7. **Série d'une autre longueur que 4 tests** : coefficient interpolé.
8. **Caisse exclusive** : règle publiée continuée (quand la rareté la plus basse est vidée, la suivante fond à son tour) plutôt qu'une nouvelle formule, pour ne rien retirer aux petits boosts (×2 : toujours 10 / 10 / 50 / 20 / 8 / 2).
9. **Mesure** : envoyée seulement pour une série finie par ses tests (pas une série coupée par un départ) ; appareil « Unknown » tant que le joueur n'a envoyé aucun appui ; `LockpickSeriesEvent` allumé partout (mesure seule, règle « interrupteur neuf = true »).
10. **Attribution du commit** : ligne du modèle qui a réellement écrit le code.

## Risques concrets (jeu, sauvegardes, progression)

- **Caisse exclusive (offre vendue)** : allumé, la meilleure case (Golden Planet, 1 %) vaut 1 % × la chance du joueur : 8 % sous Server ×8, 48 % à ×48, **100 % à partir de ×100**. Un lot de 10 caisses (799 R$) pendant un cumul complet donne environ 5 Golden Planet. C'est la suite logique de « plus de plafond », mais c'est un objet payant au hasard : à confirmer par Cantin avant la PROD. Retour simple : c'est isolé dans `ChanceDetails.CrateLuck` et `CrateWeights`.
- **Grands nombres** : sans plafond, ×144 donne 35 % d'objets de 2,5 t et plus. L'étude montrait déjà des revenus au-dessus de 2^53 $/s en zone 6 pour le jeu publié (P99,9 de 31 Qa au cumul avec événement) ; ils deviennent plus fréquents. Je n'ai pas vérifié comment l'argent et les revenus au-dessus de 2^53 sont sauvegardés et affichés : à contrôler avant d'allumer la PROD (sujet déjà connu des risques de sortie). Aucun nouveau champ de profil, aucune migration.
- **Probabilités** : aucune NaN, aucun infini, aucun total différent de 100 % jusqu'à ×2 880 (banc).
- **Remote `LockpickPress`** : un 3e argument facultatif, borné ; cadence inchangée ; une valeur fausse ne fausse que la statistique du joueur.
- **Offres vendues** : la valeur de ×3 Luck, ×2 Luck et Server Luck change dans le DEV dès la prochaine publication du DEV (c'est la décision) ; la PROD ne change pas tant que `LuckP3 = false`.

## À jouer par Cantin (DEV publié, après fusion et republication)

Catégorie « économie critique et achats » : une ouverture sans boost, une avec ×3 Luck sur le meilleur colis d'une zone (la vue « Odds » doit montrer Now ≠ After), une série de crochetage ratée puis réussie, une caisse exclusive sous boost, sur PC et téléphone. Les nombres eux-mêmes sont prouvés par le banc.

## Résultats des bancs (lanceur, commit `343550c7`, arbre `src` identique au commit)

- Lancement `.lancements-bancs/20261218-150821-343550c7` : 31 scénarios, **SUCCES 23**, ECHEC_JEU 6, ERREUR_INFRA 2.
- Verts : `luckp3` (305), `luckrecal`, `chancesvraies`, `oddsconform`, `oddsconformmut`, `odds2`, `robuxcrate`, `crochetfilm`, `v29qte`, `v29selection`, `freegift`, `l795`, `l797`, `evdecisions`, `l885`, `fvloot`, `v22partout`, `catalogue950`, `oddsfix`, `publicationpaires`, `firstheist`, `l811`, `ref1712v22`.
- Rouges **à l'identique sur la base `e9d6bfc2`** (relancés sur un worktree de la base, mêmes comptes d'échecs) : `promesses` (4), `fullguard` (6), `v22fixes`, `crochetarbre`, `lotl1612` (1), `pc1712jeuA` (1). Seule différence : `pc1712jeuA` cite maintenant `LuckP3` en plus d'`UnboxAudio61` dans les interrupteurs où PROD et DEV diffèrent ; c'est l'exception voulue (DEV allumé, PROD en attente de Cantin), l'attente de ce banc sera à mettre à jour à la fusion.
- ERREUR_INFRA : `lockpicktiming` et `lockpicktimingcoupe`, scripts absents du dépôt (sans rapport).
- **Mutants** (`mutants.sh`, lancé directement) : 20 sur 20 rouges (D1 retiré ou inversé, références, coefficient, événement ignoré, plafond ×50 remis, boosts additionnés, K3 sans plafond de crans, ancienne règle de rayon, mutation tirée avec la Luck de rareté, plafond ×100 des mutations remis, vue sans crochetage, cote, exposant Rainbow, tirage toujours à 4/4, caisse saturée, caisse additive, mesure à valeur fixe, appareil non borné).
- Un rouge que j'avais causé au premier passage (`freegift` : compte des lectures du cadeau dans `StoreHeistService`) est corrigé (lecture des boosts déplacée dans `OpenLuck.P3Boosts`).
