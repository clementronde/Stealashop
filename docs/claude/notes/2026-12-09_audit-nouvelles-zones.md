# Audit des nouvelles zones 1 à 3 dans la vraie map du DEV (09/12)

Demande de Cantin (09/12) : « tout a été agrandi, il faut revoir le pathing du vigile, la nouvelle disposition des box :
est-ce qu'on peut bien les prendre, est-ce que c'est bien visible ; peut-être la course, comment on se fait repérer ; est-ce
que le vigile ne rentre pas dans des murs ». Suite de L-669 (portage des zones 1 à 3, DEV v1991). Ajout de Cantin du même
jour : limite de vitesse dans les magasins (Features.StoreSpeedCap, plus bas).

## Méthode

- Place DEV (131580149465482), datamodel **Edit**, lecture seule : rien créé, déplacé ni supprimé ; aucun Play.
- Vigile : agent du code (`GuardService.agentFor` + `Guard/Scale`) mesuré sur `ReplicatedStorage/Assets/Guards/Guard_Z1..Z3`
  mis à l'échelle 1,5 hors du DataModel : boîte 5,92 de large → rayon plafonné à **2,5** (`Guards.Scale.AgentRadiusMax`),
  hauteur **8,5** (Z1, Z3) et **10,8** (Z2), saut permis, escalade coupée, `WaypointSpacing` 4.
- Chemins : `PathfindingService:CreatePath(agent):ComputeAsync` depuis `GuardSpawn` vers les points de ronde (posés par
  Clément, sinon recalculés comme `Guard/DayPatrol.Points`, place libre comprise), vers chaque colis, vers l'intérieur de la
  vitrine. Chaque chemin refait **sans saut** (et avec un rayon de 1,8) pour savoir si un saut est indispensable.
  Limites : en Edit, la vitrine est fermée (le passage vitrine → rue n'est pas calculable, seulement le passage libre
  devant elle), et les volumes du code (`PathAvoid` sur les `Promo_*`, `ShelfCaps` au-dessus des rayons) n'existent pas
  encore : je les ai déduits du code.
- Joueur : agent rayon 1,5 × 5 ; place debout = point du sol le plus proche du colis où un corps R15 tient (2 × 4,8 × 2)
  et d'où la ligne œil → colis est libre ; portée comparée à `Balance.Heist.GrabMaxDistance − 0,5 = 7,5`.
- Repérage : la ronde recalculée en entier (tous les segments, un échantillon tous les 2 studs) ; pour chaque colis, part
  du tour où la lampe (à 4,8 au-dessus des pieds) voit la place debout à **37 studs** au plus (`Alert.Range` 35 + marges de
  `ConeMatch`), ligne libre à travers les pièces solides (`rayParams` du vigile), et part où il est aussi dans le **cône
  de 40°** (lampe tournée dans le sens de la marche).
- Murs : pièces solides invisibles et décor visible sans collision dans la bande de marche (sol à sol + 9) de chaque Bounds.

## Résumé par gravité

**Bloquant**
1. **Zone 3, les deux magasins** (`STORE_Z3_MagasinNord`, `STORE_Z3_MagasinSud`) : le vigile apparaît derrière un mur plein
   (`Interior/Int_Paroi`, 110,5 × 30,1, de x 739,75 à 850,25, z ±132,4 à ±133,6), dans une salle fermée de 143 studs de
   profondeur ; chemin `GuardSpawn` → derrière la vitrine : **NoPath**. Il ne voit ni ne rejoint personne (pas de ronde
   utile, pas de poursuite dans le magasin, la lampe ne traverse pas la paroi). Le joueur, lui, n'a qu'une bande de
   4,6 studs entre la vitre et la planche basse. **5 colis sur 10 (`ShelfSlot_06` à `_10`, y = 20) sont hors de portée**
   (17,5 studs du joueur le plus proche, portée 7,5 ; la planche haute `Int_Planche1` est à 14,95, inatteignable) ; les
   5 autres flottent à 5 studs au-dessus de `Int_Planche0`. Le magasin de Noël est encore un gabarit gris (note de
   `Map/Zone_3`) : à finir avant d'y braquer.
2. **Kiosque** (`STORE_Z1_Kiosque`) : `GuardSpawn` est dans un meuble (`Interior/Gondoles_Copie/Gondole_4`), et le fond du
   magasin est coupé du reste par 3 rangées de gondoles dont les passages font **3,5 à 3,8 studs** (2,1 à hauteur des
   `Promo_A` posés en bout), pour 5 nécessaires au vigile (L-630). Sans saut : **NoPath** vers 9 points de ronde sur 10 ;
   en jeu, `PathAvoid` interdit les `Promo_*` : le vigile reste bloqué au fond. 4 points de ronde posés par Clément sont
   dans des meubles (`GuardPatrol_01`, `_02`, `_03`, `_09`).

**Gênant**
3. **Supérette** : la ronde posée par Clément (`GuardPatrol_01` à `_10`) suit les murs ; la lampe voit les places des
   colis 02, 03 et 09 **0 %** du tour, 04, 06, 07, 08 et 10 entre 1 et 5 % (jamais dans le cône), 01 et 05 environ 16 %
   (9 % dans le cône). Se faire repérer en ouvrant un colis y est presque impossible.
4. **Navires** : le décor bas sans collision est traversé par le vigile et les joueurs (environ 24 pièces par navire, coques à part : tonneaux,
   caisses, canons `Salle_Z2/Decor/Amas*`, `Canon*`, tonneaux des îlots `Salle_Z2/Ilots/Ilot*_Tonneau_Corps`), dont l'amas
   à 7 à 11 studs du `GuardSpawn` du navire nord. Le chemin du vigile passe à travers.
5. **Retour du vigile** : magasins de 157 studs de profondeur, `GuardSpawn` au fond de la Supérette et du Kiosque
   (167 et 173 studs de chemin depuis la vitrine) ; à 10 studs/s et 20 s au plus (`RETURN_MAX_DURATION`), un vigile qui
   rentre d'une poursuite dans la rue s'efface souvent en route au lieu d'arriver (comportement prévu, plus fréquent).

**Cosmétique**
6. Navires : `Door` est un repère dans le mur (`Mur_Devant_G`, `Mur_07`) et le point devant la porte tombe dans le bassin
   (sol à −3,7, `Map/Zone_2/Sol_Z2/Eau/Fond_Bassin_N`) : seul le repli du retour (`Balance.Guard.ReturnEnd` = « Reserve »)
   y mène, rarement.
7. Supérette et Kiosque : le comptoir (`Interior/Counter`, 19,5 × 3,4) occupe 9 studs de la largeur de la vitre, côté
   gauche : on entre par les 68 autres.
8. Zone 3 : les jouets de la vitrine (`Ours*`, `Train*`, `Casse*`, `Sac*`, `Paquet*`) sont sans collision : on les traverse.

**Ce qui va bien** : Supérette et navires, tous les colis atteignables (place debout à 2,1 à 4,8 studs, portée 7,5),
aucun enfoncé dans un meuble (Supérette et Kiosque : 4 studs libres dans le dos de la place debout ; navires non mesuré), aucun chemin du vigile impossible, aucune pièce
solide invisible dans les magasins, passage de la vitrine libre ; sur les navires, les sauts du chemin sur les îlots sont
des raccourcis (le même point est joignable sans saut) et `ShelfCaps` coupe le dessus des îlots en jeu.

## Tableau par magasin

| Magasin | Chemins du vigile (spawn → ronde, colis, vitrine) | Colis (portée, vue, place) | Repérage (part du tour, ≤ 37 studs / cône 40°) | Murs, décor | Course (vitrine → colis le plus loin) |
| --- | --- | --- | --- | --- | --- |
| `STORE_Z1_Superette` | Tous Success ; 10 points posés, tour 359 studs (36 s à 10) ; spawn → vitrine 167 ; 3 raccourcis par-dessus `Promo_A` (interdits en jeu, chemin sans saut existant) | 10/10, place à 3,1, vue libre, dos libre | 01 : 16 / 9 % ; 05 : 19 / 9 % ; 04, 06, 07, 08, 10 : 1 à 5 / 0 % ; **02, 03, 09 : 0 / 0 %** | Rien d'invisible ; comptoir devant 9 studs de vitre | 135 studs |
| `STORE_Z1_Kiosque` | **Spawn dans `Gondoles_Copie/Gondole_4`** ; sans saut : NoPath vers 9 points sur 10 ; passages du fond 3,5 à 3,8 (2,1 au droit des `Promo_A`) ; **`GuardPatrol_01`, `_02`, `_03`, `_09` dans des meubles** | 10/10, place à 3,1 à 3,4 | 01 à 10 : 3 à 40 % / 0 à 10 % (ronde recalculée en ligne droite là où le chemin manque) | Rien d'invisible | 175 studs |
| `STORE_Z2_NavireNord` | Tous Success sans saut ; ronde générée (11 points, 411 studs, 41 s) ; spawn → vitrine 48 | 10/10, place à 2,1 (rayons) et 4,8 (îlots) | 22 à 37 % / 4 à 14 % | environ 24 décors traversables (amas près du spawn) ; `Door` dans le mur | 134 studs |
| `STORE_Z2_NavireSud` | Tous Success sans saut ; ronde générée (11 points, 408 studs) | 10/10, idem | 22 à 36 % / 5 à 12 % | environ 24 décors traversables (amas, canons du fond) | 136 studs |
| `STORE_Z3_MagasinNord` | **Spawn derrière `Int_Paroi` : NoPath vers la vitrine** | **06 à 10 hors de portée (y 20)** ; 01 à 05 à 3,5, flottent à 5 studs | 0 % (mur plein) | Jouets sans collision | ≤ 40 studs (bande de 4,6 le long de la vitre) |
| `STORE_Z3_MagasinSud` | Idem | Idem | 0 % | Sacs et paquets sans collision | Idem |

Temps de course (vitesses de `Config`, échelle réelle × 2) pour le colis le plus loin, aller puis retour avec l'objet :

| | Joueur dedans | Avec l'objet | Supérette (135) | Kiosque (175) | Navire (135) |
| --- | --- | --- | --- | --- | --- |
| Aujourd'hui, zone 1 (joueur neuf) | 32 | 28,8 | 4,2 + 4,7 s | 5,5 + 6,1 s | — |
| Aujourd'hui, zone 2 au panneau | 44 | 39,6 | — | — | 3,1 + 3,4 s |
| Avec StoreSpeedCap (tous) | 40 | 36 | 3,4 + 3,75 s | 4,4 + 4,9 s | 3,4 + 3,75 s |

Vigile : ronde à 10 ; poursuite V3 de base `PanelCarrySpeed` (28,8 en zone 1, 39,6 en zone 2, 50,4 en zone 3) ; avec
StoreSpeedCap, dans le magasin, au plus 0,92 × 36 = **33,1** derrière un porteur. Le chrono de 10 s (`Heist.Duration`,
`StoreNoLateEntry`) ne gêne pas : on entre en 0 s (la vitre est la face du volume). La lampe (35 studs) couvre au plus
22 % de la profondeur d'un magasin : ce sont les gondoles hautes (7,5) et la place de la ronde qui décident du repérage,
pas la portée ; je n'ai donc changé aucune distance du vigile (voir « Code »).

## Code (ce commit)

1. `Config/Zones` : `StoreIds` des zones 2 et 3 sur les nouveaux noms (`NavireNord`, `NavireSud` ; `MagasinNord`,
   `MagasinSud`) ; noms affichés V0 « Pirate Ship », « Treasure Ship » (aucune enseigne écrite sur les navires) et
   « Santa's Workshop », « North Pole Post » (enseignes de MAP-003). `Theme` et `City` des zones 2 et 3 (bandeau
   d'entrée : « Toys / LONDON », « Electronics / TOKYO ») **pas changés : question à Cantin**. `Zones[n].ReturnDistance`
   n'est lu par personne (champ mort).
2. Rien d'autre ne dépendait de l'ancienne rue : aucune position, longueur ni nom de `Greybox`/`Corridor` dans `src/`
   (confirmé, comme L-638).
3. Distances du vigile : **aucune valeur changée**. Les mesures montrent que le repérage dépend de la place des points de
   ronde et des gondoles, pas de `Alert.Range`, `ConeMatch` ni `Notice` ; les corrections vont dans la map (Clément).
4. **Limite de vitesse dans les magasins** (Cantin 09/12, interrupteur neuf `StoreSpeedCap = false` /
   `StoreSpeedCapDev = true`, `Config/LaunchProfile` régénéré) :
   - `Shared/StoreZone` (neuf) : un joueur est-il dans le volume `Bounds` d'un `NPCStore` de la map ;
   - `StatsService` : dans un magasin, exactement le calcul de la zone safe (étape 1 = `SafeZoneSpeed.WalkSpeed` = 40, puis
     les modificateurs : colis PNJ × 0,9 = 36, étourdi = 0, ouverture de colis = 0 ; objet volé à un joueur : la vitesse
     fixe « zone safe » 34), au même contrôle de 0,2 s ; `StatsService.InStore(player)`. C'est un **remplacement** comme
     la zone safe : un joueur neuf (32) va à 40 dans un magasin ;
   - anti-triche : rien à changer (il garde la plus haute WalkSpeed des 2 dernières s) ; prouvé par le banc (allers-retours
     sans détection, et une vraie triche dans le magasin encore détectée) ;
   - `Guard/StoreSpeed` (neuf) + `GuardService._StoreCap` dans `setWalkSpeed` : vigile de jour qui court après un joueur
     (poursuite, ou course de la ronde) encore dans un magasin : au plus `Balance.StoreSpeedCap.GuardFactor` (0,92, « V0
     Cantin 09/12 : 5 à 10 % sous le joueur ») × la WalkSpeed de ce joueur, jamais plus que la vitesse du code ; joueur
     immobilisé (WalkSpeed 0) ou sorti : rien ; `_StoreCapRefresh` rend la vitesse du code dès qu'il sort. Capture au
     contact inchangée (joueur arrêté : rejoint à 33,1 et attrapé). Rampe (`ChaseRamp`) : elle peut démarrer plus tard
     (le vigile limité ne « court » pas assez pour la déclencher dans le magasin) ; dehors elle reprend ses règles.
   - Banc neuf `storespeed` (51 contrôles, verts ; deux mutations du code rougissent le banc).

## Pour Clément (prêt à copier dans la liaison)

**Corrections de map demandées par l'audit des magasins agrandis** (Ironix, 09/12, mesures du code en Edit, place DEV
lecture seule ; détail : `docs/claude/notes/2026-12-09_audit-nouvelles-zones.md`). Règle de largeur rappelée (L-630) : le
vigile à l'échelle 1,5 a besoin de **5 studs** entre deux meubles d'une allée qu'il emprunte.
1. **Zone 3, les deux magasins (bloquant)** : `Workspace/Map/Zone_3/STORE_Z3_MagasinNord` et `…/STORE_Z3_MagasinSud`.
   (a) `Interior/Int_Paroi` (110,5 × 30,1, juste derrière l'étagère de vitrine) ferme toute la salle : le `GuardSpawn`
   (`Floor/GuardSpawn`, x 844, z ±135) est derrière, sans chemin vers la vitrine. Il faut soit des ouvertures d'au moins
   5 studs dans la paroi (ou la retirer et meubler la salle comme la zone 1), soit poser le `GuardSpawn` et le parcours
   devant la paroi. (b) `ShelfSlot_06` à `_10` (y = 20, sur `Int_Planche1` à 14,95) sont hors de portée : un colis doit
   être à 8 studs au plus au-dessus du sol où se tient le joueur (place debout à 7,5 studs du colis au plus). (c)
   `ShelfSlot_01` à `_05` (y = 6) flottent à 5 studs au-dessus de `Int_Planche0` (haut à 0,95) : les poser sur la planche.
2. **Kiosque (bloquant)** : `Workspace/Map/Zone_1/STORE_Z1_Kiosque`. (a) `Floor/GuardSpawn` (177,2 ; 0,5 ; −267,8) est
   dans `Interior/Gondoles_Copie/Gondole_4` (copie en trop ?) : à poser dans une allée libre. (b) Les passages entre
   `Interior/Gondoles_Fond/GondoleFond_1` à `_6` font 3,5 à 3,8 studs, et 2,1 au droit des `Promo_A` posés en bout de
   gondole (le vigile ne passe jamais sur un `Promo_*`) : élargir à 5 studs au moins (raccourcir les gondoles ou retirer
   les `Promo_A` des bouts), sinon le fond du magasin est coupé du reste pour le vigile. (c) `GuardPatrol/GuardPatrol_01`
   (166 ; −237,7), `_02` (166 ; −218,2), `_03` (166 ; −191,2, dans `Ilots/Ilot_18`) et `_09` (94 ; −237,8) sont dans des
   meubles : à déplacer dans l'allée voisine (ou supprimer tout le dossier `GuardPatrol` : le code pose alors la ronde
   devant chaque colis, place libre comprise).
3. **Supérette (gênant)** : `Workspace/Map/Zone_1/STORE_Z1_Superette/GuardPatrol` : la ronde suit les murs et la lampe ne voit presque jamais les
   colis (02, 03 et 09 jamais ; 04, 06 à 08 et 10 jamais dans le cône). Faire passer 3 ou 4 points dans les allées
   intérieures entre les gondoles (là où sont les `ShelfSlot`), ou supprimer le dossier `GuardPatrol` (ronde calculée
   devant les colis, comme sur les navires : 22 à 37 % du tour en vue).
4. **Navires (gênant)** : `Workspace/Map/Zone_2/Navires/ENV_Z2_Navire_Maillages/STORE_Z2_NavireNord` et `…Sud` : les
   tonneaux, caisses et canons de `Salle_Z2/Decor` (`Amas1_*`, `Amas2_*`, `Amas3_*`, `Canon1_*`, `Canon2_*`) et les
   tonneaux des îlots (`Salle_Z2/Ilots/Ilot*_Tonneau_Corps`) sont sans collision : vigile et joueurs les traversent
   (l'amas `Amas2` est à 7 à 11 studs du `GuardSpawn` du navire nord). Mettre `CanCollide` sur les gros (≥ 2,5 studs),
   `CollisionFidelity` Box, ou les écarter des allées.
5. **Pour info (cosmétique)** : sur les navires, `Door` est dans le mur (`Salle_Z2/Collision_Coque/Mur_Devant_G`,
   `Mur_07`) et devant elle il y a le bassin (sol à −3,7) ; il ne sert qu'au repli du retour du vigile. Rien à faire si
   tu préfères.

## Pour Cantin (un parcours de Play, 8 min environ, DEV, Play Solo)

À lancer après les corrections de Clément pour la zone 3 et le Kiosque ; Supérette et navires se testent dès maintenant.
Sortie à lire : les lignes `[GuardService]` (« remarque », « poursuite V3 de … à N studs/s », « point de ronde … injoignable »,
« s'efface ») et `[StatsService]`.

1. **Supérette, vitesse dans le magasin (2 min)** : entre par la vitre cassée en courant. Attendu : tu passes tout de
   suite à la même vitesse qu'au hub (40), quelle que soit ta Speed ; à la sortie, ta vitesse revient. Fais 5 ou 6
   allers-retours par la vitre : aucune ligne `[AntiCheatService]` dans la sortie, aucun retour en arrière.
2. **Supérette, la course (2 min)** : ouvre le colis le plus au fond (ShelfSlot_02 ou _06), prends l'objet, sors en
   courant. Attendu : le vigile te poursuit dans le magasin un peu moins vite que toi (ligne « poursuite V3 … à 33 »
   environ, ou moins), tu le distances jusqu'à la vitre ; dehors il reprend sa poursuite habituelle. Recommence et
   **arrête-toi** au milieu du magasin : il doit t'attraper au contact.
3. **Supérette, le repérage (1 min)** : suis le vigile de ronde et ouvre un colis dans une allée intérieure quand il
   passe au bout. Dis si tu as l'impression qu'il ne regarde jamais vers les colis (ronde le long des murs).
4. **Navire nord ou sud (2 min)** : casse la vitre (on y arrive par les pontons), fais le tour des 10 colis : chacun
   s'ouvre-t-il, se voit-il bien ? Regarde le vigile traverser les tonneaux et caisses (décor sans collision) et dis si
   ça gêne. Sors avec un objet : regarde s'il saute du navire dans le bassin et remonte proprement, et s'il rentre
   ensuite jusqu'à son point ou s'efface en route.
5. **Kiosque et zone 3 (1 min, après les corrections)** : le vigile du Kiosque doit tourner dans tout le magasin (pas
   bloqué au fond) ; en zone 3, il doit pouvoir venir jusqu'à la vitrine et tous les colis doivent s'ouvrir.

Ce que le banc a déjà prouvé sans Play : la vitesse dans un magasin et sa sortie, l'anti-triche aux allers-retours, le
vigile limité à 0,92 × ta marche dans un magasin puis rendu dehors, la capture si tu t'arrêtes, l'interrupteur coupé
identique à avant. Ce qui demande ton Play : la sensation de la course, le réseau réel (ping), les vrais chemins à
travers la vitrine cassée et le bassin des navires.
