# Tuto sans « JUMP » (L-1037) et colis du tapis de tri (L-1016), 24/12

Statut : **Codé · Vérifié auto**, pas joué, rien poussé.

## 1. Tuto : la prochaine étape au lieu de « JUMP TO GET OFF »
`TutoNoJump` : éteint en PROD, allumé au DEV (première minute du joueur). Coupé, tout est comme avant.

**Ce que voit le joueur**
- Tapis fini : la consigne suivante s'affiche en 1 s au plus, encore sur le tapis, avec son point pour la flèche (« GET $110 » ou « GO TO THE TOOL SHOP » ; tuto à 8 consignes : « COLLECT YOUR CASH » ou « BUY THE PLUNGER »).
- Pendant la course, la petite ligne est « SPEED HELPS YOU ESCAPE ». Elle vient de `TutoWhy` : à allumer en PROD en même temps.
- Après le tuto : « TAKE YOUR HOVERBOARD! » et « GO TO ZONE 2! », sans « JUMP OFF ».

**Comment il descend : avancer suffit.** Dès que la consigne envoie ailleurs que sur le tapis, pousser le joystick ou une touche fait descendre, par la même demande que le saut. Le serveur décide toujours de la fin de l'entraînement et rend la vitesse sur place. Le saut marche aussi.

**Pourquoi pas la descente automatique** : elle ne sert qu'une fois. Un joueur qui repasse sur le tapis à l'étape suivante y serait repris, sans texte pour l'aider. Avancer marche à chaque fois, et rien ne déplace le joueur : ni téléportation, ni chute, ni exception à l'anti-triche.

**Détails**
- Joystick jamais lâché : il descend dès que l'étape finit.
- Monté sur le tapis en passant : il est repris une seconde, puis repart s'il pousse toujours (`Tutorial.WalkOff.HeldTime`, V0).
- Pendant l'entraînement, la nuit au tapis, ou sans consigne : seul le saut fait descendre, comme avant (L-608).
- Place DEV relue dans Studio, sans rien écrire : tous les tapis posés ont au moins un bord ouvert, l'arrière ou les côtés. Le tapis du tuto est ouvert des deux côtés et derrière.

**Reste un risque** : après le tuto, hors consigne, seul un saut fait descendre et plus aucun texte ne le dit.

## 2. Tapis `Sorting` : les colis avancent
La fonction de Clément et ses trois lignes sont dans `TreadmillFxController`, sans retouche. Ses colis font le tour en 6,7 s et reviennent en boucle ; à l'arrêt, places et tailles sont rendues.
**Pas encore visible** : `PLOT_Treadmill_Sorting` n'est pas dans la place DEV ouverte aujourd'hui. Vérifié sur une ligne de 37 points écrite à la main, pas sur son modèle.

## Vérifié
- Banc neuf `tutosaut` : le vrai tuto joué du début à la zone 2 par un joueur qui ne suit que la consigne et ne saute jamais, sur le vrai tapis, au clavier et au doigt, avec 17 ou 8 consignes. Interrupteur coupé, ce même joueur reste coincé sur le tapis : c'est le défaut du 18/12. Neuf mutants rouges.
- Banc `tapisneufs` : colis à leur place au départ, 2,7 studs plus loin après 1 s, de retour après un tour. Trois mutants rouges de plus.
- `tutocourt2212` et `dixminutes` jouent maintenant `TutoNoJump` coupé, l'état de la PROD ; leurs attentes ne changent pas.
- Typecheck : 28 et 2 erreurs, les mêmes avant et après. La deuxième du nouveau solveur, `ZoneBannerController:223`, était déjà dans la base.
- `tutov4` interdisait tout envoi au serveur par l'écran du tuto. **Attente changée exprès** : un seul envoi, `TrainLeave`, une seule fois ; un second envoi ajouté sur une copie le fait rougir. L'autre place possible est `TrainingController`, hors de mon périmètre : à toi de voir.
- 43 bancs du tuto et du tapis : `Validation : OUI pour l'arbre src d53bba18ab6129b807590c3b953c041599ea59b4 = commit 786b7a08 (43 SUCCES)`. Dossier : `.lancements-bancs/20261224-150416-786b7a08`.
- `tutosaut` est inscrit au lanceur commun ; il y reste introuvable depuis `main` jusqu'à la fusion.

## À jouer (Cantin ou Clément)
Compte neuf, au téléphone : au bout du tapis, descend-il sans aide ? La flèche se voit-elle depuis le tapis ?
