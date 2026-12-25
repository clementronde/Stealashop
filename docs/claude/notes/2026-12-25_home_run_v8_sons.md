# Home run v8 : instants à sonoriser (25/12, agent cutscenes)

Pour l'agent son. Aucun son choisi ici : seulement QUAND, COMBIEN DE TEMPS et CE QU'ON VOIT.
**0,000 s = le clic du frappeur.** Scène validée par Clément le 25/12 ; les temps viennent de `Plan.Times` (homerun_plan.luau).
Le code peut accrocher chaque son au nom de la première colonne.

## Vue du frappeur (4,75 s)

| Nom | De | À | Ce qu'on voit | Poids |
| --- | --- | --- | --- | --- |
| Swing | 0,000 | 0,167 | la batte part, un pas en avant | léger, coupé net par le coup |
| **Impact** | **0,167** | 0,45 | la batte touche, l'image s'arrête, la caméra plonge | **le plus fort de la scène**, un seul son court et grave |
| Hold | 0,25 | 0,634 | tout est figé, il tremble sur la batte | presque rien : le creux fait la force du départ |
| **Launch** | **0,634** | 1,20 | il part, la poussière du sol part avec lui, 14 carreaux arrachés | fort, un souffle qui s'ouvre |
| TilesFall | 1,30 | 1,70 | les carreaux retombent | petit, facultatif |
| Glass OU Wall | voir plus bas | + 0,8 | il traverse la vitre ou le mur | fort, juste après Launch : ne pas couvrir l'un par l'autre |
| Away | 0,80 | 2,834 | il s'éloigne, de plus en plus petit | un seul son qui baisse et s'éloigne, coupé à Star |
| **Star** | **2,834** | 3,15 | l'étincelle au loin, il a disparu | petit, clair mais pas aigu |
| Back | 3,150 | | coupe : retour sur le frappeur | rien |
| **Catch** | **3,350** | 3,55 | l'objet lui tombe dans la main (18 pièces en même temps) | moyen, satisfaisant, un seul son |
| Lift | 3,750 | 4,40 | il lève l'objet | rien, ou la fin de Catch |
| Control | 4,400 | | la main est rendue | rien |

Sans objet à rendre : la scène du frappeur s'arrête à 3,15. Ni Back, ni Catch, ni Lift.

## Vitre ou mur

L'instant dépend de la distance entre la personne frappée et l'obstacle : le code le donne (`plan.Pass`, `plan.Kind`).

| Distance | 2 studs | 4 | 8 | 15 | 30 | 60 |
| --- | --- | --- | --- | --- | --- | --- |
| Instant | 0,65 s | 0,68 | 0,74 | 0,82 | 0,98 | 1,25 |

- **Glass** : une vitrine entière éclate, 24 éclats partent avec lui ; débris qui retombent pendant 0,8 s.
- **Wall** : un trou à sa forme ; 34 morceaux de mur et du plâtre, plus sourd et plus lourd que la vitre.
- **Open** (dehors, rien devant) : aucun des deux.

## Vue de l'éjecté (7,85 s)

Il reçoit la scène un peu après le frappeur : elle commence chez lui à 0,167, sur l'impact. Pas de Swing.

| Nom | De | À | Ce qu'on voit | Poids |
| --- | --- | --- | --- | --- |
| Impact, Hold, Launch, Glass / Wall | mêmes instants | | mêmes images | mêmes sons |
| Wind | 0,80 | 4,00 | le vent monte avec la vitesse | grandit, il s’éteint à 4,0 |
| Street | 1,866 | | coupe : la caméra est dans la rue, il arrive vers elle | rien |
| SignHit | 2,157 | 2,40 | il heurte l'enseigne | moyen, mat |
| SignSpin | 2,277 | 2,539 | l'enseigne tourne | petit, facultatif |
| Whoosh | 2,537 | | il frôle la caméra | court |
| **Space** | **4,027** | 5,25 | l'espace (plan validé) | **silence** ou un fond très bas |
| Fall | 5,297 | 5,587 | il tombe vers sa base | monte vite |
| **Crash** | **5,587** | 5,90 | à plat ventre chez lui | fort, mat, un peu comique |
| Legs | 6,007 | | ses jambes retombent | petit |
| Dizzy | 6,137 | 6,45 | sonné | petit, facultatif |
| GetUp | 6,457 | | il se relève | petit |
| Control | 7,517 | | la main est rendue | rien |

## Règles
- Un seul son par geste (goût de Clément). Priorité si trop de sons : Impact, Launch, Glass / Wall, Crash, Catch, Star.
- `SwingBat_Impact` et `Bat.HitSound` jouent déjà sur un coup normal : pendant la scène, Impact les REMPLACE, sinon deux coups s'entendent.
- Les autres joueurs autour : Impact, Launch et Glass / Wall en 3D à l'endroit du coup, rien d'autre.

## Où en est chaque son (25/12, relu dans les dossiers)
Page d'écoute, sons numérotés 1 à 9 : `StealAShop-Art/Sons/2026-12-25_Moments_forts/ecouter_moments_forts.html`. Clément n'a encore choisi aucun numéro. Seuls 1 à 4 servent au home run ; 5 et 6 : météorite tombée, 7 : caisse disco, 8 : duel, 9 : météorite qui casse.

| Instant | État |
| --- | --- |
| Impact | prêt : `Batte_Coup`, choisi par Clément, déjà publié (75976280585380) |
| Away | fichier choisi par Clément (envol « boucle 1 », `HomeRun_Tournoiement.ogg`), pas publié ; `publier_son_batte.ps1 -Envol 1` |
| Launch | candidat n° 1 (HLAW3), à choisir, pas publié |
| Glass | candidats n° 2 et 3 (VIT1, VIT2), notés pour une vitrine frappée, pas pour cette scène ; à choisir |
| Wall | candidat n° 4 (HWAV1), à choisir, pas publié |
| Star | trois candidats du 22/12 (`Sons/2026-12-22_HomeRun_final`), à choisir |
| Catch, Crash | manquent : meilleurs essais à 7,9 et 8,7 sur 10 (objet rattrapé, retombée), pas proposés |
| SignHit, Whoosh, Wind, Space, Fall, Legs, Dizzy, GetUp | rien de fait ; facultatifs selon la priorité ci-dessus |
