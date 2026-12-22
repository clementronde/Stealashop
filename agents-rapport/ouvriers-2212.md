# Lot F : les ouvriers à chaque réparation de vitrine (Cantin 22/12)

Base `a51521b2`. Statut : **Codé · Vérifié auto**. Rien poussé, rien écrit dans Studio, aucun Play.
Interrupteur : `WindowRepairWorkers` / `WindowRepairWorkersDev` (true / true, fin de `Config/Features`). Coupé : ouvriers après une capture dans un magasin PNJ seulement (`NpcCatchWorkers`), comme avant.

## Ce qui est fait

| Réparation | Quand les ouvriers jouent |
| --- | --- |
| Magasin PNJ, 10 s après la casse | de 5 s à 10 s : ils finissent quand la vitrine revient |
| Magasin PNJ après une capture | au moment où elle est refaite (comme le 21/12) |
| Porte d'une boutique, refaite à son heure (30 s) | de 25 s à 30 s |
| Porte d'une boutique qui attend (boutique verrouillée avec un intrus) ou refaite d'un coup (verrou, intrus éjecté, bot parti, changement de propriétaire) | au moment où elle est refaite |
| Vitres `Pane_*` traversées (bas et étage, trou de 6 s) | de 1 s à 6 s, du côté de la vitre |
| Aube | au moment où elles sont refaites, voir la règle ci-dessous |

- **La règle du serveur ne bouge pas** : 10 s, 30 s et 6 s comme avant. `WindowService` publie seulement l'heure de début (`WindowRepairAt`), commune à tous. Pour les vitres `Pane_*`, chaque client part du message `GlassThrow` déjà envoyé à tous : même durée, écart égal au délai du réseau.
- **Aube, en masse** : pas de cas à part. Chaque joueur ne voit que les façades les plus proches de sa caméra, à 150 studs au plus : 2 au tactile, 4 ailleurs.
- Visuel seul : aucune pièce solide, aucun son. Recassée pendant la réparation : arrêt net, tout est retiré.
- Pas de scène pendant sa propre cinématique d'ouverture, ni là où les ouvriers de la casse F27 travaillent déjà.
- Modules de Clément (`Nuage`, `Ouvriers`, `Cadence`) lus tels quels, non modifiés. Aucun fichier d'un autre lot touché.

## Point 3 (L-979, point 5)

- **Chrono** : `HeistNoTimer` est une décision de Cantin du 05/12 (« retirer le chrono heist… mettre une musique tension »). Je ne l'ai pas renversée. Le petit décompte au-dessus de la vitrine (`NpcGlassController`) existe déjà et reste. Les ouvriers annoncent maintenant aussi le retour de la vitrine, dès 5 s.
- **Invite « E Open » : cause NON prouvée, RIEN corrigé.**
  - Écarté par lecture : écran masqué par le HUD, invite au style du jeu, ligne de vue (libre sur les 12 magasins × 10 emplacements, mesurée en Edit).
  - Hypothèse 1 : pendant le tuto, l'anneau « HOLD » de `UI_TutorialGesture` (environ 104 px) se pose sur le colis, là où s'affiche l'invite (environ 72 px), et la recouvre. Le code du tuto ne montre cet anneau que si l'invite est active.
  - Hypothèse 2 : le rapport du 21/12 dit que son outil bloquait la caméra et faisait disparaître les invites.
  - Une capture d'écran d'un vrai joueur au colis, pendant le tuto puis après, départage. Le correctif serait dans `TutorialV4Controller` (lot B) ou `HeistController`, hors de mes fichiers.

## Preuves

- Banc neuf `ouvriers2212` : 125 vérifications, 0 échec, lancé directement (pas de reçu : il n'est pas encore inscrit au lanceur). Passes allumées et coupées (magasin PNJ, porte de boutique, client) ; 3 mutants rouges (scène sans avance, heure gardée à la casse, pas de limite de scènes).
- Code final (arbre `08291cbf`) : `vitrine2112` et `vitreferme` SUCCES, validation OUI.
- Avant les deux derniers commits, qui ne corrigent que des types : `vitresortie`, `verroupiege`, `a315` SUCCES ; `vitrepnj`, `vitrine1612`, `l953casse` rouges, avec les 41 mêmes lignes d'échec sur la base.
- Typecheck A/B : 28 / 1 des deux côtés, aucune erreur nouvelle. Fait dans mon dossier (`scratchpad/tcF`), jamais dans `scratchpad/tc` ; pas à refaire.
- `vitrine2112` changé exprès : il garde la règle du 21/12 avec l'interrupteur coupé (attentes inchangées), et son faux Roblox reçoit `UserInputService` et les remotes.

Ligne à ajouter au lanceur (hors dépôt, je ne l'ai pas touché) :
`"ouvriers2212:$REPO/tools/ironix/bancs/ouvriers2212-banc/run.sh:$REPO" # 22/12 (Cantin) : ouvriers à chaque réparation de vitrine, boutiques comprises`

## V0

- 2 scènes au tactile (ta demande), **4 ailleurs** : à l'aube, tout le couloir se répare d'un coup (`Config/StoreSmash`).
- Vitre de l'étage : les ouvriers restent au sol, le nuage monte à environ 31 studs. Les faire monter serait un changement dans le module de Clément.
- La scène garde sa taille de magasin PNJ (nuage d'environ 66 studs) devant une façade de boutique de 64.

## Pas vérifié

- Le rendu devant une boutique : débordement sur les voisines, surtout 02 et 05 qui sont tournées à 45°, et vue du voleur qui ressort pendant les 5 dernières secondes (le nuage est côté rue).
- Le départ d'un bot et l'éjection d'un intrus passent par la même fonction que le cas testé, sans contrôle à part.
- Le coût sur un vrai téléphone (environ 116 pièces visibles par scène dans le banc).

## À regarder en jeu (Cantin)

Casser une vitrine PNJ et attendre 10 s ; casser la porte d'une boutique et attendre 30 s, une fois dehors, une fois dedans.
