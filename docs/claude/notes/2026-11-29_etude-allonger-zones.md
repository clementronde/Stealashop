# Étude : allonger la rue du couloir (chef Map, 29/11, v2 après le choix de Clément)

Demande de Clément : la zone 1 longue comme les zones 1 et 2 d'aujourd'hui, et les autres zones à l'échelle.

Choix de Clément : **allonger la rue**. Les bâtiments gardent leur taille, et on remplit avec des façades et du décor.
L'option « tout agrandir » est abandonnée.

Étude seule : rien n'a changé dans la map (relevé en Edit, en lecture seule, dans le DEV).

## Points à trancher (Clément et Cantin)

1. **Longueur des zones** (section 1). Deux enchaînements possibles :
   - **× 2,27 partout** : 200, 255, 314, 368, 427, 500, soit 2 064 studs. La zone 6 mesure 220 aujourd'hui, pas 150 : au
     même facteur, elle fait 500, pas 341 ;
   - **ma proposition** : la zone 1 à 200, puis + 30 par zone (200, 230, 260, 290, 320, 350), soit 1 650 studs.
     La rue grandit toujours, mais moins vite :
     - le retour de la zone 6 avec un objet passe d'environ 28 s à environ 45 s (au lieu de 56 s) ;
     - environ 8 700 pièces en plus au lieu de 12 800.
2. **Combien de magasins PNJ par zone** ? Ça change le jeu : le nombre de colis et de vigiles.
   - a) **les 2 mêmes, au milieu de la zone**, façades avant et après : sans code ;
   - b) **les 2 mêmes, décalés**, l'un au début côté nord, l'autre à la fin côté sud : la rue se parcourt, sans code ;
   - c) **3 ou 4 par zone** : plus de colis et de vigiles par zone. Il faut du code (`Config/Zones` Stores et StoreIds,
     ShelfBoxes, vigiles, StoreInfo), le contrat, et 6 à 12 modèles de magasins de plus (environ 1 000 à 1 500 pièces
     chacun).
   - Mon avis : b) pour la v1 (rien à coder, la rue se lit mieux), c) plus tard si la boucle le demande.
3. **Le décor qui remplit, et son budget** :
   - **façades à nous** dans le style de l'immeuble v2, déjà faites dans le pilote de la zone 1 (`_PROTO_ZONE1`,
     coques nord et sud). Peu de pièces si les façades de fond sont des blocs à texture de brique ;
   - **kits voxel** (Claude Design, convertis en pièces) : très beaux de près, mais lourds en pièces. À réserver aux
     points forts (un monument par zone) ;
   - **pack du Creator Store** : peu de pièces (MeshParts), mais un maillage par objet, des scripts à vider et une
     licence à vérifier ;
   - **budget proposé** : au plus 10 pièces par stud de rue en plus (les deux côtés). La zone 1 fait aujourd'hui 7,6,
     Londres 20,6. Petit décor sans ombre dès la pose (règles A et B des ombres), SurfaceGui avec une distance max.
     On a gagné 13 157 ombres aujourd'hui : il ne faut pas les reperdre.
4. **Ce que Cantin doit revoir dans le code** (section 3) : vitesses par zone, poursuite et `GiveUpLead`, temps de nuit,
   `StreamingTargetRadius`, trajet du fourgon.
5. **Ajouter du sol à la vraie map** : il faut prolonger la chaussée et les trottoirs. C'est contraire à la règle
   « ne rien ajouter au sol de la vraie map » : il faut l'accord de Clément.

## 0. Aujourd'hui (mesuré)

Le couloir va de x 30 (arche de la zone 1) à x 938, le long de l'axe x. La rue occupe z −60..60, et les deux magasins
de chaque zone se font face (80 × 108 studs chacun, |z| 46 à 162).

| Zone | Rue (x) | Longueur | Magasins (x) | Pièces (dont 2 magasins) | Pièces de rue par stud |
| --- | --- | --- | --- | --- | --- |
| 1 | 30..118 | 88 | 34..114 | 2 784 (2 115) | 7,6 |
| 2 | 118..230 | 112 | 128..208 | 4 476 (2 172) | 20,6 |
| 3 | 230..368 | 138 | 245..339 | 5 340 (2 884) | 17,8 |
| 4 | 368..530 | 162 | 402..482 | 4 402 (2 317) | 12,9 |
| 5 | 530..718 | 188 | 578..658 | 3 551 (2 316) | 6,6 |
| 6 | 718..938 | 220 | 778..858 | 2 845 (1 599) | 5,7 |
| Total | | **908** | | 23 398 | |

## 1. Longueur et pièces en plus

| Zone | Aujourd'hui | × 2,27 | Pièces en plus (× 2,27) | + 30 par zone | Pièces en plus (+ 30) |
| --- | --- | --- | --- | --- | --- |
| 1 | 88 | 200 | ≈ 850 | 200 | ≈ 850 |
| 2 | 112 | 255 | ≈ 2 950 | 230 | ≈ 2 430 |
| 3 | 138 | 314 | ≈ 3 130 | 260 | ≈ 2 170 |
| 4 | 162 | 368 | ≈ 2 660 | 290 | ≈ 1 650 |
| 5 | 188 | 427 | ≈ 1 580 | 320 | ≈ 870 |
| 6 | 220 | 500 | ≈ 1 600 | 350 | ≈ 740 |
| Total | 908 | **2 064** | **≈ 12 800 (+ 28 %)** | **1 650** | **≈ 8 700 (+ 19 %)** |

- Les pièces en plus sont estimées au même rythme que la rue actuelle de chaque zone. Avec le budget de 10 pièces par
  stud, Londres et Tokyo seraient moins denses dans la partie neuve, et le total baisserait encore.
- **Fps** (d'après L-570) :
  - les draw calls dépendent de ce qu'on voit d'un point de vue. Dans une rue plus longue, on voit plus loin : compter
    + 20 à + 40 % de draw calls de scène en regardant le long de la rue, jusqu'à la brume ;
  - la mémoire suit le total de pièces ;
  - à mesurer sur le pilote.

## 2. Ce qui bouge

| Élément | Aujourd'hui | Ce qu'il faut faire |
| --- | --- | --- |
| `ZoneGate` 1 à 6 (Workspace/Greybox/Corridor, tag) | x 30, 118, 268, 368, 530, 718 | Les poser au début de chaque nouvelle zone. Le code les lit par tag (ZoneGateController : la zone d'un joueur = sa position entre deux arches) : pas de code à changer |
| `NightWall` (Map/Entry) | x 12 et 27 | Ne bouge pas (avant la zone 1) |
| `NightPatrol` (12, deux par zone) | 52/96 … 755/830 | Recaler A et B à un tiers et deux tiers de chaque zone ; en ajouter si Cantin veut plus de vigiles de nuit dans des zones plus longues |
| `TruckSpawn` (6) | x 74, 168, 292, 442, 618, 818 | Au milieu de chaque zone |
| Magasins, vigiles de jour (`GuardSpawn`, `GuardPatrol`), témoins | dans et devant les magasins | Suivent leur magasin (on déplace le modèle entier) |
| Sol de la rue (Greybox/Corridor et le sol de chaque zone) | x 30..938 | À prolonger jusqu'à la nouvelle fin (accord de Clément) |
| Skyline (Far, Mid, Near) | x −2 600..1 531 | Avec 2 064 studs, le couloir finit à 2 094, au-delà de la Skyline : la prolonger ou la décaler. Avec 1 650, il finit à 1 680 : simple prolongation |
| Fond de la zone 6 (Backdrop) | x 866..924 | Le repousser à la nouvelle fin de rue |
| Tout ce qui suit une zone allongée | | Décalé en x d'autant (décalage cumulé) |

**Ce que Cantin doit revoir** :
- **vitesses par zone** (`Config/Zones` : `SpeedRequired`, `GuardSpeed`) : à vitesse égale, traverser une zone prend
  × 2,27 de temps (ou environ × 1,6 en moyenne avec + 30). Garder ces vitesses, ou les relever ?
- **poursuite et retour** (`Config/Chase`, `Balance.Carry`) :
  - de la zone 6 à la zone safe, environ 900 studs aujourd'hui, environ 1 800 avec × 2,27, environ 1 450 avec + 30 ;
  - avec un objet volé à vitesse fixe (32 studs/s), le retour passe d'environ 28 s à environ 56 s (× 2,27) ou
    environ 45 s (+ 30) ;
  - la poursuite, sans fin depuis le 11/11, s'allonge d'autant ;
  - `GiveUpLead` (120) ne sert plus qu'à l'échelle de la jauge du HUD : à garder, ou à mettre à l'échelle ;
- **temps de nuit** (`Night` : nuit 120 s, jour 8 min) : la nuit couvre un couloir plus long ;
- **`StreamingTargetRadius`** (1 024 aujourd'hui) : il charge déjà presque toute la map. Avec un couloir de 1 650 à
  2 094 studs, passer à 384–512 pour la mémoire et le fps, en gardant les arches et les points tagués toujours
  chargés ;
- **fourgon blindé, tour Fortune, camion** : lus par tag et par zone, trajet du fourgon à vérifier.

## 3. Plan du pilote : zone 1 seulement, dans le DEV, dossier `_PROTO_ZONE1_LONG`

Pourquoi le DEV plutôt que le LAB : le LAB est une copie plus ancienne. Il n'a ni la Banque v3, ni les ombres du jour,
ni les coques du pilote de la zone 1 (`_PROTO_ZONE1`), que le pilote réutilise. Un dossier `_PROTO_` du DEV, loin de
tout et sans Highlight, ne touche pas au jeu.

1. **Copie** : la zone 1 (`Map/Zone_1`), le tronçon de rue du Greybox, l'arche 1, et l'arche 2 et le début de la zone 2
   pour la transition. Copie posée loin de la map (comme `_PROTO_MAGASINS`), tags rangés dans `_Tags`, sans script ni
   Highlight.
2. **Rue de 200 studs** :
   - chaussée et trottoirs prolongés dans la copie seulement ;
   - les 2 magasins placés selon le choix de Clément (a ou b ; je prépare les deux, a et b côte à côte) ;
   - l'arche 2 recalée à + 200.
3. **Remplissage** :
   - les coques nord et sud du pilote (`_PROTO_ZONE1` : immeubles du style v2 en hauteurs alternées, fond fermé) ;
   - le décor de rue de la zone 1 (lampadaires, bancs, arbres, kiosques) au même rythme ;
   - budget : au plus 10 pièces par stud neuf ;
   - petit décor sans ombre, SurfaceGui avec une distance max.
4. **Repères** : NightPatrol A et B, TruckSpawn et témoins recalés dans la copie.
5. **Contrôles** : pièces et ombres comptées, z-fighting à 0, 0 Highlight, rayons de visibilité depuis la rue (pas de
   vide, pas de fond bleu).
6. **Avec le jeton DEV** : captures de jour depuis l'arche (vue le long de la rue), à mi-rue et devant chaque magasin ;
   draw calls en Edit comparés à la zone 1 actuelle. Planche pour Clément.
7. **Seulement après le oui de Clément sur le pilote** : la même chose dans la vraie map (sauvegarde, puis décalage de
   tout ce qui suit), puis les zones 2 à 6 une à une.

**Temps** :
- pilote : environ 1 jour (construction 4 à 6 h, contrôles et captures 1 à 2 h) ;
- ensuite, par zone : Londres et Tokyo environ 1 jour chacune (biomes denses), Los Angeles environ 0,75 jour, Paris et
  New York environ 0,5 jour chacune ;
- Skyline et fond : 0,5 jour ;
- **total côté map : 5 à 6 jours**, plus les tests en Play et le code de Cantin.
