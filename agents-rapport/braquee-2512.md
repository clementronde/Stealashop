# Boutique braquée (L-1050 points 1, 3, 4 et 5, 25/12)

Base `8b0dda89`. Statut : **Codé · Vérifié auto**, pas joué. Rien poussé, aucune action dans Studio.

| Interrupteur | PROD / DEV | Points |
| --- | --- | --- |
| `RobbedOneDisplay` | true / true (affichage seul) | 1 et 5 |
| `HomeRunLastThief` (avec `HomeRunScene`) | false / true | 3 |
| `RepairWhenEmpty` | false / true | 4 |

## Ce qui change
1. **WANTED** (`WantedController`) : croix seulement si le voleur a reçu un coup de batte pendant qu'il est dedans (attribut `BatStun` de `BatService`, celui du son du coup). Sorti avec ou sans objet : la carte part sans croix. REVENGE attendait déjà que les cartes soient parties : il prend le relais sans autre changement.
2. **Home run** (`CutsceneService`, `Shared/Cutscene/Stage`, `Cutscene/Scene`) :
   - Cause du « sorti de la vitre pour être frappé » : le vrai coup projetait le voleur à travers la vitre pendant les 0,35 s d'avant la scène, puis le film le montrait dedans, devant la vitre de gauche. La projection est retenue quand la scène part ; il reste là où il a été frappé jusqu'à son retour chez lui (5,65 s).
   - Le repère du film est posé pour que la personne frappée soit à l'endroit réel. Caméras, trajets et durées de Clément inchangés (`Data.luau` pas touché, banc `donnees`). La vitre qui éclate est celle que le corps traverse, à l'instant où il la traverse ; par la porte ou dehors, aucune.
   - Dernier voleur seulement : aucun autre dedans, annoncé à la porte, ni en fuite avec un objet. Dedans, ou dehors avec un objet de cette boutique. Le verrou n'est plus demandé.
3. **Réparation** (`WindowService.repairOnceEmpty`) : au plus tôt à 25 s, les ouvriers commencent quand plus personne n'est dedans, la porte revient 5 s après ; quelqu'un entre, ils s'arrêtent et recommencent. Verrou posé sur des voleurs dedans, ou vitre trouée pendant un braquage : pas d'ouvriers.
4. **Un seul affichage** (`TheftAlertController`) : les noms de tous les voleurs dans `ThiefName` de l'écran de Clément ; tant que l'alerte est là, ni WANTED, ni « You have 3 s… ». Aucun élément créé.

## À trancher par Cantin
Le point 4 renverse sa demande du 12/12 (« elle doit se refermer même s'il y a quelqu'un à l'intérieur », `ShopGlassRebuildWithInside`, allumé partout) : la porte reste ouverte plus longtemps, d'autres voleurs peuvent donc entrer pendant ce temps. Au DEV, la demande du 25/12 gagne ; la PROD ne change pas.

## Limites du home run
- Le film a besoin de place : 13 studs à droite, 16 derrière, la vue sur le ciel. Dans la boutique, si un mur ou un meuble gêne, la scène glisse au plus près du coup vers la place de Clément, qui sert toujours en dernier. Dehors, elle tourne par 30° ; aucune orientation dégagée : le coup normal.
- Dehors, loin du lobby, le glissement vers la rue (0,46 s, vue du voleur) part de plus loin : à juger à l'œil.
- Les places réelles des six boutiques n'ont pas été mesurées (pas de Studio) : à quelle fréquence la scène glisse, inconnu.
- Pendant la scène, les autres joueurs voient le voleur frappé rester sur place, puis disparaître, au lieu de le voir passer la vitre.

## V0
- Garde-fou de la réparation : 60 s après l'heure prévue (85 s après la casse), elle se fait même avec quelqu'un dedans, qui ressort par la vitre comme avant. Boutique verrouillée avec un voleur dedans et porte cassée : jamais refermée sur lui.
- Trois noms, puis « +N » ; celui qui a l'objet d'abord.
- « They're escaping! » et « Jump through a window… » se taisent aussi pendant l'alerte : le propriétaire n'a plus le décompte à l'écran.
- Home run : pas pour quelqu'un qui a seulement cassé la porte ou qui est ressorti sans rien ; pas si l'un des deux est poursuivi par un vigile.
- WANTED ne se voit plus que quand l'alerte est finie : la carte barrée du dernier voleur frappé.

## Failles de L-982, toujours fermées (banc)
Objet refusé dans les mains pendant la scène, vol refusé chez le frappeur porte cassée, protection jusqu'au retour, client qui refuse la scène : libéré et sorti de la boutique.

## Preuves
