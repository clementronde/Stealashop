# Un tapis par niveau : tableau à jour (23/12)

Les 12 tapis actuels restent au premier niveau où le joueur les voit aujourd'hui. Il reste donc 13 places de 1 à 25, rangées du plus simple au plus spectaculaire. Les tapis de zone viennent après, un par zone.

## Le compte
- 13 places pour les nouveaux : **les 13 sont dessinés. Il ne manque aucun thème.**
- Tapis de zone (26 à 31) : les 6 sont dessinés.
- En réserve, chez moi : fête foraine et tapis volant (tapis volant prêt et vu dans le LAB, fête foraine en aperçu seulement).
- La barque du Nil passe à la zone 10 (Égypte), ce qui libère une place. Si Clément la veut avant 25 : elle prend le 21, l'OVNI le 23, les billets la réserve.

## De 1 à 25
| Niveau | Tapis | Nom publié | État |
| --- | --- | --- | --- |
| 1 | Base | Base | en place |
| 2 | Argent | Silver | en place |
| 3 | **Chariot de supermarché** | Supermarket | prêt, vu dans le LAB |
| 4 | Or | Gold | en place |
| 5 | **Ring de boxe** | Ring | dessiné, équipe B |
| 6 | Caisse enregistreuse | CashRegister | en place |
| 7 | **Pizzeria** | Pizzeria | dessiné, équipe B |
| 8 | Police | Police | en place |
| 9 | **Bowling** | Bowling | dessiné, équipe B |
| 10 | Lasers | LaserVault | en place |
| 11 | **Garage** | Garage | prêt, vu dans le LAB |
| 12 | Glace | Ice | en place |
| 13 | **Tri de colis** | Sorting | prêt, vu dans le LAB |
| 14 | Toxique | Toxic | en place |
| 15 | **Camion de pompiers** | FireTruck | dessiné, équipe B |
| 16 | Bonbons | Candy | en place |
| 17 | **Cinéma** | Cinema | prêt, vu dans le LAB |
| 18 | Feu | Fire | en place |
| 19 | **Concert** | Concert | prêt, vu dans le LAB |
| 20 | Vide | Void | en place |
| 21 | **OVNI** | UFO | prêt, vu dans le LAB |
| 22 | Casino | Casino | en place |
| 23 | **Planche à billets** | MoneyPress | dessiné, équipe B |
| 24 | **Coffre-fort** | Vault | dessiné, équipe B |
| 25 | **Mall céleste** | SkyMall | prêt, le plus riche, vu dans le LAB |

Noms de l'équipe B lus dans `publication_metiers`. Le camion s'appelle bien `FireTruck`, à ne pas confondre avec `Fire`, déjà dans le jeu.

## Après 25 : un tapis par zone
| Niveau | Zone | Tapis | Nom publié | État |
| --- | --- | --- | --- | --- |
| 26 | 7, Japon | Pont japonais | Japan | validé, dans publier_tout.ps1 |
| 27 | 8, Animalerie | Roue du hamster | Hamster | dessiné |
| 28 | 9, Viking | Forge de Thor | Forge | dessiné |
| 29 | 10, Égypte | Barque du Nil | Egypt | prêt, vu dans le LAB |
| 30 | 11, Chevalier | Château au dragon | Castle | dessiné |
| 31 | 12, Atlantide | Tortue | Turtle | dessiné |

Seul le niveau 26 existe dans le code (22/12). Les niveaux 27 à 31, leurs prix et leurs gains sont à décider avec Cantin.

## Idées de secours, si Clément refuse un thème
Aucune ne reprend une forme déjà faite (véhicule, bateau, guitare, roue, bobine, presse, four, animal, escalator).
- **Livre de magie :** le joueur court entre les pages ouvertes, qui servent de flancs ; en course, les pages se tournent et des lettres s'envolent.
- **Pelleteuse :** les chenilles servent de flancs, le bras jaune passe au-dessus de l'écran et le godet se balance ; poussière de chantier.
- **Plante carnivore :** deux grandes feuilles en flancs, la gueule ouverte devant, qui claque ; pollen.
- **Manette de jeu géante :** les deux poignées sont les flancs, l'écran est entre les sticks ; les boutons s'allument au rythme des pas.
- **Baignoire à mousse :** le bord blanc sert de rambarde, le pommeau de douche est devant ; bulles et canard.

## Texte pour Cantin (sans numéro)
`Upgrades.TreadmillLevelVariants` sait déjà donner un tapis par niveau, mais `variantFor` s'arrête à 26 (`for shown = …, 26, -1`). Demande : descendre jusqu'à 1 et remplir la table de 1 à 26 avec les noms ci-dessus. Il faut les 26 lignes, les 12 actuels compris : avec des trous, le niveau 4 afficherait le chariot du niveau 3.
Un tapis pas encore posé est sauté (`templateOf` rend nil) : le joueur garde celui d'avant. On peut donc poser les nouveaux un par un, sans retoucher la table.
`TreadmillTierEvery` et `TreadmillVariants` ne servent plus que de secours.
Effets : pour chaque nouveau tapis, une ligne dans `VARIANTS` de `TreadmillFxController`, `{ folder = "<Nom>FX", build = void }`.
Pièces mobiles, facultatif, une seule fonction pour tous : un MeshPart qui porte `RunAxis` ("X" ou "Z") tourne autour de son pivot pendant la course, soit de `RunSpin` tours par seconde, soit en va-et-vient de `RunSwing` degrés, `RunTempo` fois par seconde.
