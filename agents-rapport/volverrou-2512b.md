# L-1051 : verrou posé pendant une prise, et « premier commencé, premier servi » (25/12)

Branche `worktree-agent-a73ccbaeb3bff412f`, base c0f0f2d6d. Commits de code : c0c1c17bc, puis 9c4966a01 (réponse de Cantin et relecture).
Interrupteur neuf : `StealFirstCome = false`, `StealFirstComeDev = true` (bloc en fin de `Config/Features`).

## Ce qui change pour le joueur (interrupteur allumé)

- Un voleur tient « Steal », le propriétaire verrouille : la prise va au bout, l'objet part sur sa tête. Le mini-jeu du verrou commence comme avant.
- Boutique déjà verrouillée : comme avant. Fermée à qui est dehors ; un voleur enfermé par le mini-jeu peut encore commencer une prise (Cantin 17/12, confirmé le 25/12).
- Plusieurs voleurs sur le même objet : il va à celui qui a appuyé le premier et qui tient toujours, même si un autre finit avant lui.
- Le premier relâche, s'éloigne, est frappé, meurt, quitte le jeu ou passe à un autre objet : le suivant prend sa place. S'il avait déjà fini, il reçoit l'objet en 0,1 s au plus.
- Celui qui perd l'objet lit « Eve grabbed it first! » (nom du gagnant).
- Quick Grab prend tout de suite s'il est le premier. Sinon il attend tant que le joueur reste appuyé ; il lâche, il perd sa place (Cantin 25/12). La prise payée n'est retirée que si l'objet est pris.
- Bouclier, tuto, débutant, chargement, interdiction après un coup : la prise tombe à tout moment, comme avant.

## Où

- `src/server/Services/PvPService.luau` : bloc « Premier commencé, premier servi » (règles en tête), puis `holdLost`, `behindAnother`, `takeHeld`, `finishHold`, `serveHolds`, `openHold` avant `onStealItem`. Présentoir, objet au sol et bot passent par le même chemin.
- `closeShop` n'est plus appelé au verrou tant que quelqu'un tient une prise : la fenêtre de vol reste ouverte pour lui seul (`staysInside`, même mécanisme que le mini-jeu du verrou). Sans le mini-jeu, il est sorti devant la porte avec l'objet dès qu'il l'a.
- **Côté client** : au verrou, rien à changer. Les boutons (`PvPController` au présentoir, `UnboxController` au sol) suivent l'attribut `StealOpen`, que le serveur garde pendant la prise ; vérifié image par image avec le vrai `PvPController`, écran de duel compris. Ajout dans les deux : un Quick Grab relâché envoie « Cancel » (`TriggerEnded`), interrupteur allumé seulement ; joué au banc pour `PvPController`, relu pour `UnboxController`.
- `Config/PvP`, `Services/PvP/*` : pas touchés, aucune valeur nouvelle.

## Bornes (rien ne reste bloqué)

- Une prise commencée sous verrou ne retient personne dedans (`Hold.UnderLock`) : sans le mini-jeu, renvoyer « Begin » sans fin n'empêche pas la sortie.
- Une place se perd 2 s après son début si elle n'est pas conclue (1 s de maintien + 1 s de marge, valeurs d'avant). Un client qui appuie sans jamais finir retarde donc le suivant de 1 s au plus.
- Chaque nouveau « Begin » repart à la fin de la file : l'envoyer en boucle ne garde aucune place.
- Portée et droits du premier sont revérifiés à l'instant où un autre finit, sans attendre le passage du serveur.
- L'objet n'est donné qu'une fois : prise faite par les mêmes fonctions qu'avant (`grant`, `grantFloor`), dépôt et transfert inchangés.

## Preuves

- **`volverrou2512`** (neuf) : 370 vérifications, 0 échec, 18 mutants rouges. Passages avec et sans le mini-jeu du verrou, allumé et coupé. Coupé : mêmes attentes vertes sur l'ancien `PvPService` au premier commit.
- **`offresuncoup`** : passage neuf `file`, vrai `ContextOfferService` : Eve commence, Bob tape un Quick Grab payé, Eve prend, les prises de Bob restent ; tapé puis lâché : rien. Deux mutants. Repères de `prise` et `rate` mis à jour (lignes déplacées), attentes inchangées.
- **`scenes2412`** : scénario neuf `reelattente` (joué par `braquee2512`), vrai `CutsceneService`. Bob attend dedans : le propriétaire frappe le premier, pas de scène (Bob est encore là), l'objet va à Bob ; frappé à son tour, Bob est le dernier, la scène part et l'objet rentre, un seul exemplaire. Une scène ne peut donc pas commencer pendant qu'un autre attend.
- **Lancement** `.lancements-bancs/20261225-115707-9c4966a0` : 23 SUCCES sur 23 (dont `volverrou2512`, `verroupiege`, `pvp2112`, `duel2412`, `offresuncoup`, `braquee2512`), arbre src c9984246 identique au commit. `pvp2112` et `vitrepresentoir` (`20261225-121729-1377c777`), puis `bouclierbase`, rejoués après leur ligne ajoutée : même arbre src.
- **Interrupteur allumé de force** (copie de `src`, à la main) : `verroupiege` 153 vérifications, 0 échec, attentes intactes. Verts aussi : `pvp2112`, `vitrepresentoir`, `bouclierbase`, `bulle7`, `grosobjets`, `bigprompt`, `tenuinfos`, `stowsave`, `carrynotlost`, `lockchase`, `scenes2412` (1400). `clicpose` rate 4 contrôles hors du lanceur, pareil interrupteur éteint : sans rapport.
- `pvp2112`, `vitrepresentoir`, `bouclierbase` : une ligne ajoutée au faux Roblox (`TriggerEnded`, absent), sinon `PvPController` n'y démarre pas interrupteur allumé. Les attentes ne changent pas. D'autres vieux bancs avec `PvPController` ou `UnboxController` pourront la demander quand `StealFirstCome` passera à `true`.
- Typecheck : 28 / 1 avant et après, aucune différence.
- Premier commit : 53 voisins verts (`20261225-110232-c0c1c17b`), 2 délais verts relancés (`20261225-113134-c0c1c17b`).

## V0 prises

1. Un maintien mené au bout (durée entière, mesurée au serveur) garde sa place même si le joueur relâche ou rappuie.
2. Le coup léger de la zone safe (`Push`) ne fait pas perdre son tour ; un vrai coup du propriétaire ou du bot, oui.
3. Texte : « %s grabbed it first! ».

## À savoir

- Hors demande, comme avant : si un voleur de dehors recasse la porte pendant qu'un autre, resté dedans, tient une prise, celle-ci tombe (`openShop` ferme l'ancienne fenêtre).
- `PvPService` : 18 variables locales libres en tête de fichier (28 avant), limite de Luau à 200.
- Rien à poser par Clément.

## Risque et test humain

- Risque : objet pris par le mauvais voleur, ou prise perdue au verrou (P1). Aucun objet perdu ni doublé : le transfert ne change pas.
- Les bancs couvrent les règles. Reste le ressenti à deux ou trois joueurs dans le DEV : un voleur appuie, l'autre appuie juste après, le premier relâche ; puis verrou à mi-prise.
- PROD : allumer après cet essai.
