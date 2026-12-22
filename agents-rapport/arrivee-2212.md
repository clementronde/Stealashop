# L-1004 : arrivée dans le jeu, le joueur casse l'écran de chargement (22/12)

Base `868a7617`, branche `worktree-agent-a16f55766f12e6680`, rien poussé. Interrupteurs `LoadingBreak = false`,
`LoadingBreakDev = true`. Statut : Codé · Vérifié auto · pas encore joué · pas en PROD.

## Ce qui est fait

- `src/first/LoadingBreak.luau` (neuf) : la séquence. `LoadingScreen` reste seul à fermer l'écran (`finish`) ; à chaque fermeture il
  appelle `Restore`, qui rend caméra, champ, HUD et vrai personnage, puis `LoadingDone` et les contrôles.
- `src/first/LoadingConfig.luau` : toutes les valeurs dans `Break`.
- `src/server/Services/ArrivalService.luau` (neuf), champ `LoadingBreakSeen` du profil (gabarit `false`, sans changement de version),
  remote `LoadingBreakSeen` sans argument. Le client peut mentir : le champ ne choisit que sa propre arrivée, ni argent, ni stat, ni
  autre joueur n'en dépend.
- `Contract/UI` : `UI.First`, fiche facultative de `UI_Loading/Root/Shards`. Le ContractChecker ne la lit pas (l'écran est dans
  `ReplicatedFirst`) : aucune ligne nouvelle.
- Pas touchés : `LoadingGate`, `LoadingFlow`, `SpawnCameraController`, `CameraWallController`, contrôleurs du tuto et des gains hors ligne.

## Déroulé

1. Dès que tout est là sauf la fin des images : vitre lue, copie de l'avatar, zone demandée devant et derrière, images et animation
   préchargées, HudMask chargé.
2. À 90 % : casse, si tout est prêt. Coups, prises et lâchers suivent les marqueurs de l'animation, comptés dans l'ordre.
3. 0,27 s après le 3e lâcher (3,2 s) les derniers morceaux tombent ; 0,43 s après (3,36 s) demi-tour de 1,2 s ; fin vers 4,6 s.
4. Protection de la boutique levée à 100 % ou à la fin de la séquence, au premier des deux, donc jamais prolongée par le film.

## Ce qui garantit l'entrée

- Garde-fou dans `LoadingScreen`, séparé de la séquence : 9 s après son début (ou après 100 %), on entre.
- Mort, réapparition, personnage déplacé de plus de 2 studs, erreur dans une image ou un marqueur : fermeture tout de suite.
- Marqueur manquant : la séquence se termine à la fin de l'animation.
- Pas prêt 2,5 s après 90 % : entrée d'aujourd'hui ; la casse reste à voir à la visite suivante, une ligne dans la sortie dit pourquoi.

## Choix faits (V0)

- 2,5 s de délai de préparation après 90 % (la note dit « pas prêt à 90 % : pas de casse ») : avec un cache chaud, 90 % arrive
  avant que la copie soit prête, et la casse ne serait presque jamais vue.
- Première visite sans casse possible : entrée simple, pas de demi-tour.
- Chute des morceaux (la note ne la décrit pas) : 4,5 hauteurs d'écran par s², écart vers l'extérieur, 60 à 108 degrés par s.
- Barre, astuce et logo restent pendant les coups et s'effacent avec les derniers morceaux.
- Un morceau saisi rejoint la main en 0,08 s, sans saut.
- Casse interrompue par SKIP : comptée comme vue. SKIP avant 90 % : pas comptée.
- Reculer dans une caisse ou au-dessus du vide : le vrai personnage reste à sa place.
- Un mur sur le trajet : la caméra passe devant ; un mur opaque de face : pas de casse. Le vitrage d'une boutique ne compte pas.
- La copie perd outil, objet porté, traînées et panneaux ; elle garde corps, vêtements, visage, accessoires.
- Visites suivantes : l'écran s'efface en 0,4 s pendant le demi-tour.

## Écarts avec la note ou le film

- Le rebond de `Thief` et `Guard` : aucun code ne le lit (`Bounce`), rien à arrêter.
- Visée sur écran carré : rotation de 5,4 degrés sur iPad, 2,5 sur PC, soit environ 10 % de la largeur sur iPad (la note dit « quelques
  dizaines de pixels »).
- Le cadrage se règle sur le bassin du joueur, pas à 3 studs fixes du sol : même image pour un avatar petit ou grand.
- Joueur qui revient : il apparaît dans sa boutique ; au départ du demi-tour, la caméra est derrière sa vitrine (vitrage à 0,55).

## Images

Les 3 images de la vitre ne se préchargent plus que pour une première visite, interrupteur allumé : `Shards` sort de l'écran avant le
préchargement. Coupé, elles ne coûtent plus rien.

## Sons

Aucun. `LoadingBreak.Moment(nom, rang)` est appelé à chaque Impact, Grab, Release, Drop, Turn et Done : ils se brancheront là.

## Hors du dépôt

Une ligne `arrivee2212` ajoutée en fin de `BANCS` dans le lanceur commun (`run-all-bancs.finale.sh`). Avant la fusion, le banc ne
se trouve qu'avec `--repo` sur ce worktree : un lancement complet depuis `main` le dit introuvable.

## Preuves

- Banc `arrivee2212` (vrais `src/first`, `CameraWall`, `ArrivalService`, `ReconcileTable` de ProfileStore) : 1 072 vérifications, 0 échec.
  Il tourne sur un faux Roblox
- `mutants.sh` : 66 défauts, 66 rouges.
- Interrupteur coupé, sur ce même faux Roblox : même trace que la base (fondus, contrôles, attributs, remotes, préchargements, horaires) sur 5 parcours.
- Typecheck : 28 / 1, comme la base.
- Bancs voisins, arbre final contre base `868a7617` (28 demandés, 29 scénarios) : `Validation : NON`, sur la base aussi.
  - Verts : arrivee2212, a532, chargeprotege, spawncam, camerabox1712, preroll1712, ref1712preroll, offlinex2, tutocourt2212, l881,
    hudmaskintent (deux entrées), a36, a22-core, a442, a147.
  - Rouges, mêmes lignes d'échec et mêmes comptes que la base : a187, a192, a31, a486, a53, profils, foule1612, fideliteb1, tutov4,
    tutov5, tutov7, p1tuto.
  - p1divers : délai dépassé sur les deux arbres, donc INCOMPLET ; les parties jouées avant le délai donnent les mêmes lignes.
  - a187 (écran de chargement) plante avant sa première vérification, sur la base comme ici : il ne prouve rien. a532 et arrivee2212
    couvrent l'écran. `profils` est rouge sur la base : l'ancien profil est vérifié par arrivee2212 (`ReconcileTable`).
- Trouvé par ces bancs et corrigé : `LoadingConfig` créait un `Vector3`, ce qui faisait planter a532 (`f9b0c474`).

## Ce qu'un banc ne démontre pas

- Le rendu : avatar réel, cheveux et chapeaux, raccord de la vitre, main sur le morceau.
- La passation à la vraie caméra de Roblox, et la fluidité sur téléphone (jusqu'à 74 morceaux qui tombent).
- Que l'animation se charge et joue sur une copie locale en jeu.

## À poser ou confirmer par Clément

1. Créer `Assets/Animations/Player/LoadingBreak` (129456785758237) dans le DEV : sans lui, jamais de casse.
2. Confirmer la chute des morceaux, et le moment où barre, astuce et logo s'effacent.
3. Sons : sa réponse est attendue.

## Fiche de test (première minute du joueur)

- **Préparer** : DEV publié avec l'objet animation posé ; un compte secondaire neuf, sur téléphone.
- **Faire** : entrer sans rien toucher ; quitter ; revenir ; revenir encore et toucher SKIP pendant le demi-tour.
- **Observer** : son avatar casse l'écran, la caméra passe derrière lui, le tuto commence ; au retour, demi-tour seul.
- **Problème si** : écran bloqué, caméra ou boutons morts, personnage invisible ou en double, HUD absent, tuto qui démarre avant.
- **Déjà vérifié auto** : ordre des coups, SKIP à 12 instants de la séquence et avant 90 %, pannes, retour du joueur dans tous les cas.
- **Durée** : 3 min, une fois l'animation posée et le DEV publié.
