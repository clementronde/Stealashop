# Partie A — vigile et vitrine cassée (agent vigile, 17/12 tard)

Base : `d6d8c02d` (vérifiée). Commits (non poussés) : `488d7e52` (correctif + banc), `9cb721ff` (types).
Statut : **Codé · Vérifié auto** (banc neuf vert, typecheck A/B 27 / 0) · Validé T- : sans objet (visuel et ressenti, aucune fiche) · En PROD : non (`GuardRoundPastGlass = false`, `…Dev = true`).

## Cause (reproduite)

Banc sonde sur le vrai GuardService (harnais de vol-simple, magasin en zone 2) : à la casse, **aucune réaction** (le code de L-933, `GuardNoTurnOnGlass`, fait déjà son travail : pas de regard `Guard/Inspect.Noise`, au plus le « ? »). Trajectoire et orientation du vigile **identiques** avec et sans casse.
Ce qui reste : la ronde de jour elle-même (a518 / L-438, `Guard/DayPatrol.LookPoint` + `GuardPatrolSmooth`) **pivote le vigile face à la vitrine à chaque pause** (un point sur 3, 1,5 à 3 s, angle mesuré 0°). Vitrine cassée, le voleur se tient juste devant, sur le seuil désormais surveillé (`GuardConeEdgeFix`, `HeistOpen`) : la pause le met dans le cône → Notice (il s'arrête, se tourne vers lui, trotte) → « repéré tout de suite ». Vu du joueur : « il regarde la vitrine cassée ».

## Correctif (`Features.GuardRoundPastGlass` false / `GuardRoundPastGlassDev` true, en fin de fichier)

- `Guard/GlassMark.PastGlass(store)` : interrupteur allumé et `Window.Broken` (vitrine cherchée une fois par magasin, table faible).
- `GuardService.patrolStep`, pause de la ronde fluide : vitrine cassée → il **tourne le dos à la vitrine** (vers l'intérieur) au lieu de la regarder, puis, les 0,7 dernières secondes, vers le point suivant comme avant. Lu à chaque pas : une pause commencée avant la casse bascule aussi. Choix du dos plutôt que « face au point suivant » : mesuré, le pivot direct vers le point suivant (≈ 180°) balayait la vitrine au passage (2°) ; les deux pivots au plus court depuis/vers « dos à la vitrine » ne la balaient jamais.
- Ronde sans `GuardPatrolSmooth` : plus de petit pas vers la vitrine cassée.
- Inchangé : trajet, points, durées de pause, repérage dans le cône, jauge, poursuite, « ? » de L-933 ; vitrine intacte ou refaite (`NpcWindowRegen`) : la pause regarde la vitrine comme avant. Coupé : exactement le code d'avant.
- Coût : une lecture de table et d'attribut par pas de pause d'un vigile de jour.

## Bancs

- Neuf `vigilevitre` (`tools/ironix/bancs/vigile-vitre-banc/`, inscrit au lanceur) : angles mesurés sur le vigile simulé, sans formule du code. `pause` (allumé, cassée) : angle mini à la vitrine 73° (> 45°, pivots compris), dos à la vitrine 180° ; `intacte` : 0° (ronde d'avant) ; `pausecoupe` : 0° (le symptôme, l'ancien code) ; R1 : même trajet de ronde cassée ou intacte ; ni Notice, ni inspection, ni poursuite. 55 vérifications, 0 échec. Rougissait sur le symptôme avant le correctif (0° puis 2,1° avec une première version).
- `vol-simple` (vitre, vitresans) : rouge sur la base (W4, W5) car le magasin du banc est en zone 1, sans lampe depuis L-941 (`GuardZoneLight`) ; passé en zone 2 dans `tests.vol.luau` : vert.
- Lancement `/c/StealAShop/.lancements-bancs/20261217-230005-9cb721ff` (arbre identique au commit) : `vigilevitre` et `rondefluide` SUCCES ; `volsimple`, `nav`, `vigile0812`, `l806`, `l602`, `zonelight` ECHEC_JEU, motifs liés à l'alignement PROD du 17/12 (`f0cd3ef2`, 210 `X = true`) : leurs scénarios « coupé » attendent `X = false` dans le fichier (U1, V1 35, Z1 coupé…). Mêmes bancs sur la base `d6d8c02d` (`/c/StealAShop/.lancements-bancs/` du worktree base) : **mêmes échecs, mêmes nombres** (l602 17, nav 1, vigile0812 39, l806 12, zonelight 15) ; volsimple 22 sur la base → 20 ici (les 2 de la zone 1 corrigés). Aucune régression.
- Typecheck A/B : ancien solveur 27 / 27, nouveau 0 / 0, require inconnus 0.

## Ce que Cantin doit jouer

Rien d'obligatoire (aucune catégorie critique). À voir en jouant le DEV publié : casser une vitrine en zone 2 ou plus, rester devant ; le vigile continue sa ronde, ne se tourne plus vers la vitrine à ses pauses. Lancement de la sonde reproduisant le symptôme : `pausecoupe`.

## Hors périmètre, signalé

- Les bancs des vigiles à scénarios « coupé » sont rouges depuis l'alignement PROD du 17/12 : à remettre à jour (attentes du fichier) par le chef.
- `HotbarPhoneFix` (autre agent) est `true / true` : la consigne « X = false / XDev = true » des briefs et l'alignement dev = prod demandent un arbitrage du chef pour `GuardRoundPastGlass` (laissé à false en PROD ici, comme le brief).
