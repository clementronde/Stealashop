# Caisses des zones 7 à 12 (22/12)

## Modèles
`BOX_Z<n>_Epic`, `_Legendary`, `_Mythic` pour les zones 7 à 10 et 12, validés par Clément le 22/12 : une vraie forme par rareté, plus seulement une couleur. Zone 11 (Château) : nouvelle version en attente de son avis. `BOX_Z8_Secret`, `BOX_Z10_Secret`, `BOX_Z11_Secret` : validés, publiés et posés dans le DEV (v2856).
Mêmes pièces que `BOX_Z7_*` (`Body`, `Tint`, `Inside`, `Lid` ou `Shell`, `CarryAttachment`, `LabelPoint`), corps et couvercle creux, 164 à 599 triangles, 3,85 studs de haut au plus. Pas encore publiées.

## À brancher avec les zones
1. `BoxModel.ByZone` : ajouter les zones 8 à 12 ; `ZONE_COUNT` s'arrête à 7.
2. Ajouter `Secret` aux zones 8, 10 et 11.
3. Sur les `_Secret`, `Tint` porte une texture arc-en-ciel : `Reveal/Unbox` (`TapeNames`), `CarryController` et `CarryService` recolorent `Tint` ; vérifier qu'elle reste visible.

## Caméra d'ouverture trop près pour les grosses caisses (calculé le 22/12, pas encore vu en jeu)
Les nouvelles caisses des zones 7 à 12 (Épique, Légendaire, Mythique) font 3,85 studs de haut au plus. Les 3 Secret déjà publiées font 6,48 (zone 11), 6,54 (zone 10) et 6,65 studs (zone 8).
Nous avons projeté les sommets des 21 caisses dans la caméra de `ShelfOpen/V29/Rendu` (`paintPick` : champ 44, distance 7,1, cible à 1,22). Elle montre environ 3,9 studs de haut au centre de la caisse, un peu moins pour ce qui est plus près d'elle.
- **Fin du crochetage (+32 %)** : le haut sort de l'écran pour toutes les Légendaire, Mythique et Secret, et pour l'Épique du Château : 16 caisses sur 21. Une caisse de 3,85 y monte à 5,08 studs.
- **Au repos** : 4 caisses de 3,85 touchent déjà le bord (jusqu'à 9 % au-dessus), et les 3 Secret sont coupées (leur sommet est 2 à 3 fois plus haut que le bord).
Demande : `f = max(1, q.crate.sz.Y * échelle / 3.6)`, et multiplier par `f` la distance et la hauteur de la cible dans `paintPick`. Calculé avec ce recul : 20 caisses sur 21 entrent en entier, Secret comprises ; reste un créneau de l'Épique du Château (6 % au-dessus). Les caisses de moins de 3,6 studs une fois agrandies ne changent pas.
Dans le film, le couvercle ouvert monte plus haut que la caisse fermée. Il faut diviser par 2,4 au lieu de 3,6 quand il s'ouvre : passer de l'un à l'autre avec `open`, pour ne pas faire sauter la caméra.
Les Secret ne sont pas rabaissées : à 3,85 studs, elles seraient plus petites que les Mythiques. Le recul règle leur cas sans republier. À vérifier en Play sur une Mythique de zone 6 et sur une Secret.

## Couleur de rareté derrière la vitre (mesure LAB du 22/12 ; PROPOSITION, à ne pas coder avant l'accord de Clément)
La vitre #7CC0FF à 0,35 ne change pas. Elle efface presque tout le bleu : le violet Épique et le rouge Mythique y sortent presque pareils (écart CIEDE2000 de 7 sur le liseré actuel des plots ; Légendaire et arc-en-ciel au vert : 6).
Seul un matériau Neon passe bien. Proposition : `Plot_<nn>_Lisere` plus haut (0,57 stud au lieu de 0,22), rayon 2,95, `Material = Neon`, plateau crème inchangé. Écarts mesurés avec les couleurs de `Config/Rarities` : Légendaire/Épique 53, Légendaire/Mythique 62, Épique/Mythique 11 ; avec un rouge #FF2200 sur la bande : environ 16.
Demande : la couleur posée par le code sur `Plot_<nn>_Lisere` doit suivre la rareté du colis présent, avec #FF2200 pour Mythique sur cette bande seulement. Rare et Peu commun en Neon deviennent le même turquoise : teinte de la bande à choisir pour les zones où les deux existent.
