# L-976 · Deuxième lot · zones 2 à 6

Cantin et Ironix, les deux lots sont déjà dans le **DEV v2803**, historique vérifié. Le LAB v377 a servi au comparatif. Aucun changement de sources ni publication en PROD. Pas de recopie à faire.

**Le coût par image augmente de 2,2 % en moyenne sur ces cinq zones** (7,64 → 7,81 ms, pondération égale). La carte contient moins de pièces, mais le gain de fluidité global reste à démontrer. Sur le parcours commun, vérifier en priorité les deux façades de Z4 puis Z5 sur téléphone avant PROD.

| Zone | Temps par image en Play avant → après | Variation | Rendu CPU ms | Rendu GPU ms | Pièces mises en réserve |
|---|---:|---:|---:|---:|---:|
| 2 | 7,857 → 7,761 ms | −1,2 % | 6,558 → 6,481 | 1,867 → 1,656 | 437 |
| 3 | 7,827 → 7,511 ms | −4,0 % | 6,397 → 6,154 | 1,700 → 1,748 | 0 |
| 4 | 7,828 → 8,593 ms | +9,8 % | 6,478 → 7,062 | 1,859 → 1,888 | 0 |
| 5 | 7,630 → 8,147 ms | +6,8 % | 6,313 → 6,616 | 1,666 → 1,734 | 142 |
| 6 | 7,069 → 7,029 ms | −0,6 % | 5,782 → 5,697 | 1,550 → 1,368 | 90 |

[Comparatif des dix façades](Comparaison.jpg) · [Détail de la plage](Plage.jpg) · [Données Play](Play.json) · [Alternance en édition](AlternanceEdit.json)

Deux Play Studio Windows avec profil simulé, arrêtés. 1 275 × 739, champ 70°, trois passages A puis B par zone, médiane de 48 images par vue, moyenne des six médianes par zone et par état. Caméra sur la rue, vues vers −Z puis +Z. Trois points de réplication temporaires Z4 à Z6 dans les deux sessions. Premiers relevés incomplets exclus et parcours entier repris. Les figurants et objets générés varient, notamment en Z5. Les temps couvrent la scène chargée. Les variations entre sessions ne permettent pas d’attribuer un écart à une pièce précise.

L’alternance en édition, après / avant / avant / après, deux vues chaque fois, retrouve une hausse en Z4 (4,88 → 5,20 ms) et inverse le résultat Z5 (6,14 → 5,23 ms). En Z4 seuls trois détails en hauteur sortent des requêtes spatiales et 72 éclats de verre initialement invisibles ne projettent plus d’ombre. Les trois grandes ombres de silhouette, les lumières et les particules sont conservées. Pas de gain attendu sur les éclats avant bris. Si Z4 reste lente, isoler le coût des ombres de la scène et des effets pendant la casse.

Chaque ligne Play contient dans l’ordre les appels et triangles de scène, appels et triangles d’ombres, appels UI 3D, temps CPU de rendu, GPU et image en ms, instantané SceneAnalysis des appels et triangles, position, dimensions et nombre de descendants de zone. L’alternance reprend les huit premières valeurs.

## Portage ciblé

- Hub et Z1, [premier lot](../README.md). 1 929 ombres de détails désactivées et 26 limites de portée. Astra DEV isolée avec ses 432 pièces, contre 506 dans le LAB.
- Z2, entrées dégagées, rides et grappes en conflit retirées, cabines et palmiers espacés, volley décalé et filet réaligné. Aucun élément de décor visible isolé en hauteur détecté par le contrôle des boîtes englobantes de la plage. La zone derrière les cabines est plus dégagée. Le tutoriel masque une partie des enseignes dans les deux prises.
- Z3, sept ombres sous la neige et 283 éléments de toiture hors requêtes. Z2 à Z4, 216 ombres d’éclats désactivées. Z5 et Z6, 232 pièces entièrement contenues dans les dalles opaques mises en réserve et 255 détails du fond hors requêtes. Aucun changement de CanCollide ou CanTouch.
- DEV vérifié en édition, quatre plans de plage et contrôle à blanc de 1 955 et 1 149 références. Sauvegardes dans ServerStorage.L976_DEV_HubZ1 et ServerStorage.MapBackups.L976_DEV_Z2_6. Ne pas appliquer l’annulation du LAB au DEV.
- Contrôle partagé INCOMPLET faute de fiche L-976. Aucun Play DEV, test de casse, contrôle mobile réel ou validation artistique finale sur ce lot.
