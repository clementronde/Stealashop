# L-1051 : verrou posé pendant une prise, et « premier commencé, premier servi » (25/12)

Branche `worktree-agent-a73ccbaeb3bff412f`, base c0f0f2d6d. Commit de code : c0c1c17bc.
Interrupteur neuf : `StealFirstCome = false`, `StealFirstComeDev = true` (bloc en fin de `Config/Features`).

## Ce qui change pour le joueur (interrupteur allumé)

- Un voleur tient « Steal », le propriétaire verrouille : la prise va au bout, l'objet part sur sa tête. Le mini-jeu du verrou commence comme avant.
- Boutique déjà verrouillée : une prise ne commence plus. Message : « This shop is locked: too late to steal! ».
- Plusieurs voleurs sur le même objet : il va à celui qui a appuyé le premier et qui tient toujours, même si un autre finit avant lui.
- Le premier relâche, s'éloigne, est frappé, meurt, quitte le jeu ou passe à un autre objet : le suivant prend sa place. S'il avait déjà fini, il reçoit l'objet en 0,1 s au plus.
- Celui qui perd l'objet lit « Eve grabbed it first! » (nom du gagnant).
- Quick Grab prend tout de suite s'il est le premier. Sinon il attend son tour ; la prise payée n'est retirée que si l'objet est pris.
- Bouclier, tuto, débutant, chargement, interdiction après un coup : la prise tombe à tout moment, comme avant.

## Où

- `src/server/Services/PvPService.luau` : bloc « Premier commencé, premier servi » (règles en tête), puis `holdLost`, `behindAnother`, `takeHeld`, `finishHold`, `serveHolds`, `openHold` avant `onStealItem`. Présentoir, objet au sol et bot passent par le même chemin.
- `closeShop` n'est plus appelé au verrou tant que quelqu'un tient une prise : la fenêtre de vol reste ouverte pour lui seul (`staysInside`, même mécanisme que le mini-jeu du verrou). Sans le mini-jeu, il est sorti devant la porte avec l'objet dès qu'il l'a.
- **Côté client : rien à changer.** Les boutons sont ceux de `PvPController` (présentoirs) et `UnboxController` (objets au sol). Ils s'éteignent quand l'attribut `StealOpen` de la boutique disparaît ; le serveur le garde maintenant pendant la prise. Vérifié image par image avec le vrai `PvPController`, écran de duel compris ; `UnboxController` lit le même attribut (relu, pas joué au banc).
- `Config/PvP`, `Services/PvP/*` : pas touchés, aucune valeur nouvelle.

## Bornes (rien ne reste bloqué)

- Une place se perd 2 s après son début si elle n'est pas conclue (1 s de maintien + 1 s de marge, valeurs d'avant). Un client qui appuie sans jamais finir retarde donc le suivant de 1 s au plus.
- Chaque nouveau « Begin » repart à la fin de la file : l'envoyer en boucle ne garde aucune place.
- Portée et droits du premier sont revérifiés à l'instant où un autre finit, sans attendre le passage du serveur.
- L'objet n'est donné qu'une fois : prise faite par les mêmes fonctions qu'avant (`grant`, `grantFloor`), dépôt et transfert inchangés.

## Preuves

- **Banc neuf `volverrou2512`** : 355 vérifications, 0 échec. Vrais PvPService, SkillTreeService, LockTrapService, GlassThrowService, BaseShieldService, WindowService, DisplayService, PlotService, CarryService, BatService et PvPController. Bouchons : temps de jeu, tuto, bot, objets au sol, compteur Quick Grab (le vrai est dans `offresuncoup`).
  - `on` (sans le mini-jeu du verrou) et `piege` (avec, écran de duel compris) : verrou à mi-prise, verrou d'avant, 36 combinaisons d'ordre de départ et de fin à trois voleurs, chaque façon de perdre son tour, « Begin » en boucle, place gardée hors de portée, prise jamais conclue, Quick Grab, protections, sol, bot, départs.
  - `off` et `offpiege` : mêmes attentes vertes sur l'ancien `PvPService` de c0f0f2d6d (`PVP_AVANT=…`) : coupé = comme avant.
  - L'ancien code rate 96 des attentes du nouveau comportement : le banc voit bien le défaut.
  - 15 mutants, tous rouges. Pas de mutant pour « frappé perd son tour » : trois protections se recouvrent (interdiction, sortie de la boutique, ressortie à chaque passage) ; le cas est joué.
  - Vert aussi avec les réglages réels du dépôt, sans la remise des vieux interrupteurs (`SORTIE_LOT1_COUPE=1`).
- **Voisins**, lancement `.lancements-bancs/20261225-110232-c0c1c17b` (arbre src 6130ccac, identique au commit) : 53 SUCCES sur 55, 2 délais (`offresuncoup`, `braquee2512`), aucun échec. Les deux délais relancés seuls : `.lancements-bancs/20261225-113134-c0c1c17b`, 2 SUCCES (délai porté à 40 min).
- **Voisins avec l'interrupteur allumé de force** (copie de `src`, lancés à la main) : 26 bancs, 25 verts. `verroupiege` : 9 échecs, tous sur « Eve / Fay, enfermée, vole encore » : c'est la V0 1. Ce banc est vert aujourd'hui parce qu'il tourne en réglage PROD (interrupteur éteint) ; il rougira le jour où `StealFirstCome` passera à `true`. Pas modifié.
- `offresuncoup` : deux mutants (`prise`, `rate`) visaient les lignes de la dépense Quick Grab, qui ont changé de place ; repères mis à jour, attentes inchangées.
- Typecheck : 28 / 1 avant et après, aucune différence.

## V0 prises

1. Un voleur **enfermé** par le mini-jeu ne peut plus commencer une prise pendant le verrou (« seul le début d'une prise est refusé une fois verrouillé »). Cantin avait décidé le contraire le 17/12 (« Dedans, ils gardent leurs actions »). Verrou fini, il peut de nouveau. Revenir au 17/12 : retirer les trois appels à `lockRefusal` dans `PvPService`.
2. Son bouton « Steal » reste affiché ; il lit le message s'il appuie.
3. Le coup léger de la zone safe (`Push`, sans effet) ne fait pas perdre son tour ; un vrai coup du propriétaire ou du bot, oui.
4. Un maintien déjà fini garde sa place même si le joueur relâche ou rappuie.
5. Textes : « %s grabbed it first! », « This shop is locked: too late to steal! ».

## À savoir

- `LockTrapService` (autre équipe) dit encore en tête que les enfermés « gardent leurs actions » : à corriger si la V0 1 est gardée.
- Hors demande, comme avant : si un voleur de dehors recasse la porte pendant qu'un autre, resté dedans, tient une prise, celle-ci tombe (`openShop` ferme l'ancienne fenêtre).
- `PvPService` : 18 variables locales libres en tête de fichier (28 avant), limite de Luau à 200.
- Rien à poser par Clément.

## Risque et test humain

- Risque : objet pris par le mauvais voleur, ou prise perdue au verrou (P1). Aucun objet perdu ni doublé : le transfert ne change pas.
- Les bancs couvrent les règles. Reste le ressenti à deux ou trois joueurs dans le DEV : un voleur appuie, l'autre appuie juste après, le premier relâche ; puis verrou à mi-prise.
- PROD : allumer après cet essai.
