# Texte pour Cantin : le carrosse du hibou, validé par Clément le 26/12 (réponse au point 1 de L-1060)

Dans le DEV depuis la **v3092**.

**Modèle** : `ReplicatedStorage/Assets/Night/Night_OwlCart`, avec tes noms : `ItemSpot_01` à `_03` (Attachments sous `Root`). Aucun script, aucune animation.

- **Où** : 14 × 7 studs au sol, 11 de haut ; pivot au sol, au centre ; comptoir vers -Z. Garde environ 10 studs libres devant. L'endroit dans le lobby reste à choisir par Clément.
- **Hibou** : `Night_OwlDealer` se pose sur `Root/PlaceHibou` (au sol, à côté de la grande roue), même orientation que le carrosse.
- **Les trois objets visibles sont du décor** : masque d'oni (`Decor_01`), boussole (`Decor_02`), couronne sur le siège (`Decor_03`). Ce sont des copies inertes : pas d'`ItemId`, pas de tag, pas de collision. Ne mets pas d'invite dessus.
- **Collisions** : une seule boîte invisible, `Collision`. **Lumière** : une seule, `Root/Lumiere`, sans ombre.

**Montrer l'objet vraiment en vente, si tu veux** (rien d'obligatoire, le carrosse est complet sans) : `Decor_0n` et `ItemSpot_0n` ont le même numéro.
1. Retire `Decor_0n`.
2. Clone le modèle `ITM_` de l'objet et mets-le à l'échelle avec `ScaleTo`, d'un seul facteur, pour qu'il tienne dans l'attribut `TailleMax` d'`ItemSpot_0n` (Vector3 : largeur, hauteur, profondeur en studs). Mesure les pièces visibles, pas la pièce `Root` invisible.
3. Pose le dessous de l'objet sur le point, face vers -Z, ancré, sans collision, ses lumières éteintes.

`TailleMax` : 1,8 × 2,3 × 1,8 pour les places 1 et 2 ; 2,3 × 2,7 × 2,4 pour la 3.

**Pas encore décidé** : s'il vend ou s'il achète, ce qu'il propose, le prix. Ne code pas la vente avant la réponse de Clément.
**À voir sur téléphone** si tu mets des invites : les places 1 et 2 ne sont qu'à 1,85 stud l'une de l'autre.
