# Luck P3 : éléments communs validés (Cantin, 18/12), éteint

Base `e9d6bfc2`. Interrupteur `LuckP3 = false` et `LuckP3Dev = false` (exception voulue à DEV = PROD). Rien poussé.
Statut : **Codé · Vérifié auto** (bancs ci-dessous) · Validé T- : sans objet tant que c'est éteint · En PROD : non.

## Ce qui est codé (tout derrière `LuckP3`)

| Élément validé | Où |
| --- | --- |
| Valeurs : références 1,66 (rareté) et 1,584 (poids), coefficients P3 (rareté 60 à 100 %, poids 80 à 100 %, mutations 36 à 100 %), D1 (exposant 0,5), K3 (0,4 ; 3 crans), exposants des mutations, plafonds | `src/shared/Config/LuckP3.luau` (neuf) |
| Les deux règles NON tranchées, isolées : `CombineBoosts(boosts)` et `ServerMutationRule(effectId, natural, x, server)` ; V0 = règle M (tout se multiplie, plafond ×50 ; exposants par effet, Luck bornée à ×100) | `Config/LuckP3.luau` |
| La règle, pure, commune au tirage et à l'affichage : `On`, `Coefficient`, `Boosts`, `Lucks`, `ContentWeights` (D1), `WeightLuck`, `EffectChances`, `RollEffect`, `ShelfOdds` (K3) | `src/shared/LuckP3.luau` (neuf) |
| Tirage : plus de ×N ; chance de l'ouverture = total des boosts ; Luck = coefficient(réussites de la série ; 0 sans série) × boosts ; rareté, poids, mutation par la règle P3 | `StoreHeistService.startReveal` (branche `elseif p3Rule ~= nil and not luckForced`), `drawShelfContent`, `drawItemRarity`, `itemRarityWeights`, `drawMutation` (paramètre facultatif `p3`) |
| Rayons sous Server Luck : `OpenLuck.ShelfOdds` (K3 allumé, `StockOdds` coupé) | `OpenLuck`, `StoreHeistService.drawRarity`, `ChanceDetails.ShelfStock` |
| Caisse exclusive : garde `OpenLuck.StockOdds` pour elle seule (les rayons n'y passent plus) ; ses chances et sa chance (`CrateLuck`) ne changent pas | `ChanceDetails.CrateWeights` (non touché) |
| `ShelfStepUp` 0,05 | inchangé (`ContentWeights` reçoit un 4e paramètre `exact` : la Luck multiplie telle quelle, même sous ×1, sans lire `LuckRecal`) |
| Vue des chances : `P3Lucks`, `Box` (une seule issue), `ShelfStock`, `Mutations`, `Weights` (neuf : sous 250 kg, Huge, Colossal, Titan, Cosmic) ; `ForOffer` donne mutations et poids pour toute offre de chance ; onglets crochetage d'OddsConform réutilisés | `ChanceDetails`, `RobuxShop/ChanceView` (lignes de poids à la suite des mutations, même gabarit) |
| « 1 IN N » : chance exacte de l'objet au tirage de référence (4/4 sans boost) | `ItemOdds.Chance` |

Non touché : InventoryController, pose au sol d'UnboxService, CarryService, nuit, PvPService, TrainingService, UI de Clément, modules `Rendu`, prix et produits Robux, `LuckRecal`, `Lockpick`, `ZoneLuckScale`, `UnboxPlan`.

## Vérifié automatiquement

- **Banc neuf `luckp3`** (`tools/ironix/bancs/luckp3-banc`, inscrit au lanceur avec `luckp3mut`) : 253 vérifications, 0 échec (on 219, off 34). Attentes en littéraux recopiés de `S-profils.csv`, `S-mutations.csv`, `S-rayons.csv`, `S-objets.csv` :
  - rayons K3, zones 1, 3, 6, Server ×2 / ×4 / ×8 (à 0,0006 point) ;
  - part de la meilleure rareté par colis et sur un colis au hasard, zones 1, 3, 6, 0/4 et 4/4, sans boost, ×3 Luck, Server ×8, cumul ×48 (à 0,00006 point) ;
  - poids (250 kg, 1 t, 10 t et plus) et mutations (7 effets, 0/4 à 4/4 et boosts, plafond ×50) ;
  - vrai tirage du serveur (fonctions extraites de `StoreHeistService`, 200 000 tirages par cas) = vue, rareté, mutation, poids, rayon ; composition de `startReveal` lue dans la source ;
  - sans compétence = 0/4 exactement ; deux calculs identiques ; chaque réussite monte ; compte restreint ; caisse exclusive aux chances publiées ;
  - coupé : `ShelfOdds` = `StockOdds`, vue = publié (rayon zone 3 ×2 : 0 / 97,01 / 2,99 ; colis Rare 66,80 % ; Server ×8 : 100 % mutés), aucune ligne de poids.
- **Mutants** (`mutants.sh`) : 13 sur 13 rouges (D1, références, coefficient, plafond, cumul additif, K3 sans plafond de crans, ancienne règle de rayon, mutation tirée avec la Luck de rareté, vue sans crochetage, cote, exposant Rainbow, tirage toujours à 4/4).
- **Typecheck A/B** (`e9d6bfc2` contre l'arbre) : 28 / 1 des deux côtés, aucune erreur nouvelle, require inconnus 0.
- **Bancs voisins** : voir la fin du rapport (résultat du lanceur).

## Points où la synthèse était ambiguë, et mon choix (à confirmer par le chef)

1. **Camion, fourgon, Fortune Tower, rayons d'événement (`startOpening`), pluie d'objets, colis offerts** : la synthèse dit « coefficient 100 %, ils gardent l'ancien équilibrage, non chiffré ». Choix : je ne les touche pas du tout (×N publié, `EventSofter`, `MinLuck`, mutations × Server Luck). Conséquence allumé : sous Server ×8, 100 % d'objets mutés sur un camion contre 25 % sur un rayon. Seule exception : la pluie d'objets tire la rareté de sa caisse par `drawRarity`, donc par K3 comme les rayons.
2. **Compteur « ×N LUCK » et cinématique** : aucune retouche de mise en scène. La chance affichée part du total des boosts (×1 sans boost, plus de ×N tiré), le crochetage ajoute toujours + 1,5 par réussite dans l'unité de la zone (`Lockpick.OpenLuck`, inchangé), et la vraie hausse est derrière (coefficients). Le compteur reste un score, pas le coefficient exact. Les gains visuels des coups (joueur sans compétence, jusqu'à ×4) ne sont pas touchés : le point 3 de la section 6 de la synthèse (« le compteur ne finit jamais au-dessus de la vraie valeur ») demande une décision de Clément, non faite.
3. **« 1 IN N »** : la synthèse laissait le choix (cote du joueur ou autre tournure). Choix : cote de l'objet au tirage de référence (4/4, sans boost), exacte et sans ×N ; l'échelle de zone de l'affichage n'est pas touchée. La cote propre au joueur demanderait de changer ce que le serveur envoie à la cinématique.
4. **Cadeau du groupe (×2) et tuile Box Luck** : absents de la formule de la synthèse. Choix : les deux entrent dans `CombineBoosts` (multipliés, sous le plafond ×50). La tuile vaut ×1 tant que le crochetage de l'ouverture est en vigueur.
5. **Méga tirage d'un admin** : multiplié après le total des boosts, donc hors plafond (outil d'admin, comme aujourd'hui).
6. **Chance imposée par le tuto** (`SetLuckOverride`) : garde le tirage publié avec sa chance ; contenu imposé : inchangé.
7. **Série d'une autre longueur que 4 tests** : coefficient interpolé dans la table de 5 valeurs.
8. **D1** : rayons de magasin seulement (zone donnée), comme `ShelfStepUp` (V0 de l'étude C).
9. **Caisse exclusive et roue** : leur chance reste `OpenLuck.Combine` / `Bought` (bonus additifs), pas `CombineBoosts` : aucune chance d'une offre vendue changée.
10. **`ServerMutationRule`** : appelée effet par effet (`effectId`, chance naturelle, Luck des mutations, Server Luck de l'ouvreur). Si la variante « plafond 50 % » a besoin du total de tous les effets à la fois, la signature devra s'élargir (`LuckP3.EffectChances` est le seul appelant).
11. **Arrondi sous ×1** : à 0/4 sans boost la Luck de rareté vaut 1,66 × 0,6 = 0,996 ; elle est appliquée telle quelle (comme le simulateur de l'étude).

## Risques et suite

- Risque joueur si allumé : valeur des offres vendues (×3 Luck, ×2 Luck, Server Luck) et revenu de tous les joueurs. Catégorie « économie critique » : accord de Cantin puis test humain avant tout allumage, DEV compris.
- Textes de la vue en anglais écrits dans le code (`TEXT.Weights`) avec les seuils 250 kg, 2,5 t, 50 t, 100 t recopiés de `Config/Weight` : à suivre si les seuils changent.
- Le bloc de `Features` est posé après `OddsConform` (pas en fin de table).
- Ligne à garder au lanceur à la fusion : `luckp3` et `luckp3mut`.
