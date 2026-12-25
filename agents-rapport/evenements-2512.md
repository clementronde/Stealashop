# Événements, bandeau d'entrée de zone, musique et ordre des tapis (L-1050, points 10, 11, 12, 14, 15, 17 ; 25/12)

Base 8b0dda89. Statut : **Codé · Vérifié auto · jamais joué · pas en PROD**. Rien poussé.

| Interrupteur | Points | PROD | DEV |
| --- | --- | --- | --- |
| `EventZones` | 11, 12 (donne des objets) | false | true |
| `EventDisplay` | 10, 14, 15 (affichage et son) | true | true |
| `TreadmillNewLast` | 17 (modèles) | true | true |

Coupé : comme avant, à une correction près. Le sol d'une rue ne se mesure plus sur la tête d'un joueur qui s'y tient (les reflets de DISCO flottaient alors 5 studs trop haut).

## 10. Pastilles de boost
Cause : depuis `EventTop`, tout ce qui a une durée quittait le bas à droite pour la rangée du haut (`EventPillsController`, `moved`). Maintenant les pastilles restent toutes, sans ruban : l'annonce du haut le remplace.

## 11. DISCO
- Une seule boule pour tout le serveur. Toutes les 22 s elle part vers une autre rue (3 à 8 s de trajet), jamais deux fois la même de suite, zones ouvertes seulement.
- À chaque vague, la caisse de chacun tombe au hasard dans l'une des deux rues suivantes. Le joueur est prévenu : « Your crate just dropped in Zone 4: run! ». Où il se tient ne compte plus.
- Une rue de la vague au moins est à la portée de tous ; la caisse d'un joueur ne tombe jamais plus loin que ce qu'il peut braquer (zone 3 au minimum).
- **Inchangé** : 3 vagues, une caisse par joueur et par vague, 6 au plus par vague, contenu de la zone du joueur, raretés, droits, 75 s pour la prendre.
- Chez le joueur : boule, ballons, nappes et rayons voyagent ensemble ; les façades autour de lui gardent leurs taches. Rien n'est recalculé pendant un voyage, sauf quatre projecteurs reposés à l'arrivée.

Poids par zone (V0, `Config/EventActions.Zones.BallWeights`, une ligne) :

| Zone | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Poids | 100 | 75 | 56 | 42 | 32 | 24 | 18 | 13 | 10 | 8 | 6 | 4 |
| Chance, 12 zones | 26 % | 19 % | 14 % | 11 % | 8 % | 6 % | 5 % | 3 % | 3 % | 2 % | 2 % | 1 % |
| Chance, 6 zones | 30 % | 23 % | 17 % | 13 % | 10 % | 7 % | | | | | | |

Valeur moyenne reçue par événement, 3 caisses, en $/s d'objets exposés (vrais `Items`, `Rarities`, `Formulas`, 4 000 tirages par zone, sans poids ni mutation) :

| Joueur de zone | Un objet | Avant | Après | Si la caisse valait la zone où elle tombe |
| --- | --- | --- | --- | --- |
| 1 | 5,1 | 15 | 15 | environ × 190 |
| 3 | 3,8 K | 11 K | 11 K | environ × 0,3 |
| 6 | 13,5 B | 41 B | 41 B | environ × 0,07 |
| 12 | 3,2 × 10^18 | 9,5 × 10^18 | 9,5 × 10^18 | environ × 0,01 |

La dernière colonne dit pourquoi le contenu ne suit pas la rue : les débutants recevraient deux cents fois trop, les avancés presque rien. « Après » est un maximum : il faut maintenant courir jusqu'à la caisse.

## 12. METEOR SHOWER
- Trois météores par vague, chacun dans sa rue : le premier à la portée du joueur le plus faible, les autres au hasard. Avant : un pour deux joueurs, là où ils se tenaient.
- PV = 30 coups × force conseillée de la zone (`Zones[n].AdvisedDamage`), × joueurs ÷ 3 au-delà de trois joueurs. Un coup retire la force du frappeur, deux fois la force conseillée au plus : 30 coups au panneau, 15 au moins pour un joueur trop fort, 60 à moitié force.
- Cinq coups donnent toujours droit à une caisse, une par joueur et par vague.

| Zone | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Force conseillée | 1 | 2 | 300 | 10 K | 320 K | 2 M | 4 M | 16 M | 64 M | 256 M | 1,02 B | 4,1 B |
| PV, 1 à 3 joueurs | 30 | 60 | 9 K | 300 K | 9,6 M | 60 M | 120 M | 480 M | 1,92 B | 7,68 B | 30,7 B | 123 B |

**Pour la barre de PV de Clément**, attributs du modèle `Workspace/EventMeteor` : `MeteorHP`, `MeteorMaxHP` (dégâts), `MeteorZone`, `MeteorLanded` (vrai : au sol, frappable) ; `MeteorOpen` (cassé, avec son décor). `MeteorHits` et `MeteorMaxHits` restent, en coups. Aucun écran construit.

## 14. Entrée de zone
Pendant l'entrée de zone, la rangée des événements se met 8 px dessous au lieu de se cacher, puis remonte ; elle se déplace d'un coup, les transitions (point 23) attendent le film. RUN! et l'annonce d'un admin la cachent toujours. Le reste du haut ne bouge pas. Écran d'avant (sans `Icon_Zone<n>`) : elle se cache comme avant.

## 15. Musique
`MusicController` joue `MUS_Event_<Id>` à la place du fond, fondu de 2 s, puis le fond reprend où il en était. Vol, victime, poursuite, braquage et camion passent devant. Son absent : le fond continue, une seule ligne dans la sortie de Studio.
**Noms attendus dans `Assets/Music`** (ceux que Clément a déjà écrits sur ses `FX_Event_<Id>`) : `MUS_Event_Cloverfall`, `MUS_Event_MoneyRain`, `MUS_Event_SpeedStorm`, `MUS_Event_Disco`, `MUS_Event_MeteorShower`. Facultatif, événements sans thème : `MUS_Event_ItemRain`, `MUS_Event_HillKing`… Aucun n'est dans la place aujourd'hui. **Volume** : celui du Sound, comme les autres musiques ; `MusicVolume` (0,15) ne sert plus, il réglait une musique posée par-dessus le fond.

## 17. Tapis
Ce qui est vrai aujourd'hui : la PROD (47120c77) a 25 niveaux et 12 modèles, un tous les deux niveaux ; le dernier, Casino, arrive au niveau 22 et reste jusqu'au 25. Au DEV, les 13 nouveaux étaient glissés entre les anciens (3 à 25), les tapis de zone de 26 à 31.
Corrigé : 1 à 22 comme la PROD, puis **23 MoneyPress, 24 Vault, 25 SkyMall, 26 à 31 ceux des zones**. Un joueur à Casino a donc 9 tapis jamais vus à acheter. Prix, gains et nombre de niveaux : inchangés.
**Conséquence à trancher** : dix modèles n'ont plus de niveau (Supermarket, Ring, Pizzeria, Bowling, Garage, Sorting, FireTruck, Cinema, Concert, UFO). Les remettre demande dix niveaux de plus, donc des prix et des gains. Un joueur de la PROD déjà au niveau 25 n'a rien à acheter tant que la zone 7 est fermée.

## Questions pour Cantin
1. Une caisse ou un météore loin ne rapporte rien de plus qu'un proche. Faut-il un petit plus (par exemple un cran de rareté) pour donner envie d'y aller ?
2. Dix niveaux de tapis en plus pour les dix modèles : après 31, ou avant les tapis de zone ?

## À regarder en jeu (DEV)
Panneau admin, onglet ABUSE, THIS SERVER. DISCO : la boule qui part et arrive, la caisse retrouvée à temps. METEOR SHOWER : 30 coups au panneau, trop ou pas assez. Changer de zone pendant l'événement : la rangée sous le bandeau, surtout au téléphone. Pastille Luck ×2 en bas à droite.
Pour Clément : le voyage de la boule (ligne droite, départ et arrivée en douceur, projecteurs éteints pendant le trajet) est une V0, pas dans son script.

## Preuves
- Banc neuf `evenements2512` : 438 vérifications, 0 échec. Vrais services et contrôleurs, passes allumée, sans les modèles de Clément, coupée. `evenements2512mut` : 20 mutants, tous rouges (12 pour 11 et 12, 4 pour 14, 4 pour 15). Inscrits au lanceur.
- 10 : `eventtop`, scénario 12 (deux mutants). 14 : `hautecran`, parties « partage » (douze zones, puis chaque autre carte du haut avant et après : jamais l'une sur l'autre), et ses traces image par image, coupé : identiques à avant. 17 : `tapisneufs`, passe « last » (deux mutants), niveaux 1 à 31 écrits à la main.
- Voisins, lancements `20261225-022111-974a5d3d` et `20261225-023204-974a5d3d` : `discovolcan`, `abuseaction`, `hautecran`, `tapisneufs`, `l791`, `a477`, `admin1612`, `pastilles`, `hud1612`, `zones8a12`, `zoneslife`, `fidelitechase`, `l880`, puis `unlockv5`, `l851`, `zone7prep`, `portee` verts, sur le même arbre `src` d26ae912.
- Attentes changées exprès : `unlockv5` cherchait l'image d'un tapis neuf au niveau 3, elle se vérifie au 23 ; un mutant de `portee` vise maintenant `pickPlace` sans ambiguïté ; `discovolcan` et `abuseaction` tournent avec `EventZones` coupé (ils prouvent « comme avant »), `eventtop` et `hautecran` gardent `EventDisplay` coupé hors de leurs parties neuves.
- Typecheck : 28 / 1 avant et après, aucune différence.
- Place DEV lue en Edit : modèles du décor présents dans `Assets/FX/Evenements`, aucun `MUS_Event_*` dans `Assets/Music`, places de `UI_ZoneBanner` et `UI_EventTop`.

## Supposé, pas vérifié
- Le voyage de la boule avec ses vrais maillages, son coût sur un téléphone, et le trajet jusqu'à une caisse lointaine en 75 s : jamais vus en jeu.
- Les rues des zones 7 à 12 viennent de `ZoneMapService` au lancement ; ici, seulement des rues du banc.
- `EventZones` est à ranger dans la Réserve (doc hors de mes fichiers).
