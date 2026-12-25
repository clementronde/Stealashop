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
- Pendant la scène, les autres joueurs voient le voleur frappé rester sur place, puis disparaître, au lieu de le voir passer la vitre.

## V0
- Garde-fou de la réparation : 60 s après l'heure prévue (85 s après la casse), elle se fait même avec quelqu'un dedans, qui ressort par la vitre comme avant. Boutique verrouillée avec un voleur dedans et porte cassée : jamais refermée sur lui.
- Trois noms, puis « +N » ; celui qui a l'objet d'abord.
- « They're escaping! » et « Jump through a window… » se taisent aussi pendant l'alerte : le propriétaire n'a plus le décompte à l'écran.
- Home run : pas pour quelqu'un qui a seulement cassé la porte ou qui est ressorti sans rien ; pas si l'un des deux est poursuivi par un vigile.
- WANTED ne se voit plus que quand l'alerte est finie : la carte barrée du dernier voleur frappé.

## Failles de L-982, toujours fermées (banc)
Objet refusé dans les mains pendant la scène, vol refusé chez le frappeur porte cassée, protection jusqu'au retour.

## Après la relecture du chef (25/12)
1. **Boutique verrouillée, scène arrêtée avant la fin** : le voleur était libéré sur place et le verrou le gardait dedans ; le coup ne le faisait plus sortir. Mon banc ne le voyait pas : il coupait `ShopInsideBackWall`, allumé au DEV et en PROD. Reproduit sur le code d'avant pour chaque raison (« Late », « Camera », « Unbox », « Error », « Playing », « Missing », « Loading », « Dead », texte inventé), frappeur mort ou parti, retour chez lui impossible. Corrigé à l'endroit où finit toute scène (`CutsceneService.release`) : encore dedans, il est projeté par la vitre comme aujourd'hui, ou posé devant la porte s'il n'y a plus de frappeur. « Reduced » : chez lui tout de suite, comme avant. Mort : il réapparaît chez lui.
2. **Coup donné dehors** : plus de « Kicked out! » ni de « … was kicked out of your shop! » ; le voleur lit « You can rob this shop again in 60s. », comme pour tout coup donné dehors.
3. Mesuré par le chef dans la vraie place : 44 endroits sur 49 par boutique donnent la scène pile à l'endroit du coup, 9 studs d'écart au plus ailleurs ; dehors, 65 sur 77 dans le hub et 54 sur 54 dans la rue ; 0,16 ms par calcul.

## Preuves
**Après la relecture** (arbre `src` `324cceba`, base `bcdbbced`) :
- `.lancements-bancs/20261225-032321-0f87f14a`, validation OUI : `braquee2512` (436 vérifications, dont le home run et ses 29 mutants), `scenes2412` (1 400), `scenes2412mut` (77 mutants).
- `.lancements-bancs/20261225-031118-633c7fdd`, même `src` : `verroupiege`, `vitresortie`, `duel2412`, `trouexpulsion`, `pvp2112` SUCCES ; les trois autres y ont dépassé 600 s (machine chargée), rejoués ci-dessus.
- Les scénarios `reel…` et leurs mutants ne tournent plus que dans `braquee2512`, pour tenir le délai du lanceur.
- `reelrefuse` changé exprès : la sortie se fait par la projection, donc jugée au relevé (2,2 s après) et non 0,5 s après.
- Typecheck : 28 / 1 des deux côtés.

**Avant la relecture** : code testé, arbre `src` `5a6a6de6`, le même pour les deux lancements.
- Banc neuf `braquee2512` (inscrit au lanceur commun) : 334 vérifications, 0 échec ; chaque point allumé et coupé, 10 mutants rouges, plus 12 pour le home run (scénarios `reel…` ajoutés à `scenes2412`, boutiques 2, 4 et 5).
- `.lancements-bancs/20261225-022232-86bbdc4d`, 8 SUCCES sur 8, validation OUI : `braquee2512`, `ecransvol`, `hautecran`, `duel2412`, `vitresortie`, `trouexpulsion`, `pvp2112`, `vitredefense`.
- `.lancements-bancs/20261225-021537-97d826e1` : `scenes2412`, `scenes2412mut` (89 mutants), `wanted2212`, `ouvriers2212`, `l898`, `vitreferme`, `verroupiege` SUCCES ; `braquee2512` y était rouge pour un nom de scénario mal lu par son script, corrigé depuis.
- `alerttapis` vert, lancé directement (sans reçu).
- Bancs changés exprès : `wanted2212`, `hautecran`, `ecransvol` et les scénarios d'avant de `scenes2412` tournent avec les nouveaux interrupteurs coupés, attentes inchangées ; `hautecran` compare 1 482 images à la version d'avant : identiques.
- Typecheck : 28 / 1 des deux côtés, aucune erreur nouvelle.

Pas démontré : le rendu, la fluidité, un vrai téléphone, la longueur de trois noms dans `ThiefName`.

## À regarder en jeu (Cantin et Clément, à deux ou trois)
1. Un voleur sort avec l'objet : pas de croix ; frappé : croix.
2. Frapper le dernier voleur au milieu de la boutique, puis un autre dehors : la scène part de là, sans qu'il traverse la vitre avant.
3. Porte cassée, voleur dedans plus de 30 s : pas d'ouvriers ; il sort, ils arrivent.
4. Pendant le braquage : un seul bandeau, avec les noms.
