# Vitrine des magasins PNJ : toujours refaite, et refaite à la capture (Cantin, 21/12, lot 2)

Base `3f8cec58`, branche `worktree-agent-a9697710f11e61a95`, rien poussé. Interrupteurs (X et XDev à `true`) :
`NpcCatchRepair`, `NpcCatchWorkers`, `WindowGlassUnstick`. Banc : `tools/ironix/bancs/vitrine2112-banc`.

## Fait

1. **Vitrine qui reste cassée.** Côté serveur, aucun chemin en faute : casseur dedans, parti, mort, déconnecté, rayons
   vides, nuit, refaite à l'aube puis recassée, recassée avec un intrus dedans, vigile sorti ; entière à 10,3 s partout
   (vrais services). Le défaut trouvé est chez le joueur : quand un effet cache la vitre en local (film d'ouverture) et
   qu'un AUTRE joueur la frappe à ce moment, `ShatterController` notait « cachée » comme état normal et le remettait à
   chaque casse. La vitre était refaite et solide, mais invisible pour ce joueur jusqu'à la fin de sa partie. Reproduit au
   banc (`vitrecoupe`), corrigé (`vitre`). Il faut deux joueurs : rien ne prouve que ce soit le cas vu par Cantin.
2. **Capture dans le magasin.** Cause de la boucle : fermé pour l'attrapé jusqu'aux 10 s alors que la vitre était ouverte ;
   chaque entrée le ressortait (3 fois sur 3 au banc, interrupteur coupé). Maintenant : sorti après le coup (2,4 s) et
   vitrine refaite dans le même pas ; il la recasse et rentre normalement. Une vitrine refaite pendant le coup n'annule plus
   sa sortie (avant, il restait dedans).
3. **Ouvriers.** Ceux de la casse F27 de Clément existent déjà dans le code (modules `Ouvriers`, `Nuage`, `Cadence`) : joués
   tels quels, 5 s, sans son, devant la vitrine réparée après une capture (`WindowRepairController`).

## V0 à confirmer

- Les autres joueurs déjà dedans restent et sortent à travers la vitre, comme après les 10 s ; un complice dehors doit recasser.
- Vitrine recassée par un autre pendant le coup : elle reste cassée pour lui.
- Ouvriers seulement après une capture, pas à la réparation normale des 10 s : le nuage couvre toute la façade 4,5 s et
  cacherait le vigile et la sortie à chaque braquage. À trancher par Cantin (et Clément pour le rendu).

## Reste

- Ligne du lanceur de bancs à ajouter à la fusion : `"vitrine2112:$REPO/tools/ironix/bancs/vitrine2112-banc/run.sh:$REPO"`.
- Rouges déjà sur la base (scénarios « coupe » qui attendent des interrupteurs PROD à `false`) : vitrepnj 8, vitrine1612 4,
  volsimple 20.
- Pour Clément : juger le nuage des ouvriers utilisé seul, sans façade cassée ; un son de réparation s'il en veut un.

## Preuves (vérifié auto, rien joué)

- Banc vitrine2112 : 133 vérifications, 0 échec (interrupteurs allumés et coupés ; sans la réparation, il rougit : 3 échecs).
- 14 bancs voisins sur ce lot et sur la base : 3 verts, 11 rouges, mêmes échecs ligne à ligne des deux côtés.
- Typecheck : 30 / 2 des deux côtés sur des copies `git archive` (28 / 1 annoncé au brief), aucune erreur ajoutée.
