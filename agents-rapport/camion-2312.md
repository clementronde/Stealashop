# Lot camion2312 : la scène d'arrivée du camion et le repère (L-1029)

Statut : Codé · Vérifié auto · essai de Cantin à faire. Base : integration-2212 (bf652e7f). Rien poussé, rien écrit dans Studio (lecture en Edit seulement).
Interrupteurs indépendants : `TruckCutscene` et `TruckGuide` à false, `TruckCutsceneDev` et `TruckGuideDev` à true.

## Ce qui change pour le joueur (DEV)

- Une seconde avant que le camion soit posé, le serveur annonce sa zone et sa place ; le jeu demande la rue à Roblox.
- À sa pose, la caméra court jusqu'à lui, il se renverse, les portes montrent 4 caisses, claquent, puis la caméra revient : 4,555 s en tout. Un toucher, un clic, une touche ou un bouton de manette la passe.
- Ensuite, fumée orange, et icône avec la zone et la distance ; au bord de l'écran avec une flèche quand le camion est hors champ ; cachée à moins de 50 studs.
- Coupés : le camion est posé tout de suite, aucun attribut, aucune protection, aucun travail par image, comme avant.

## Où c'est

| Fichier | Rôle |
| --- | --- |
| `src/client/Controllers/TruckSceneController.luau` | lit les attributs, demande la rue, lance la scène et le repère |
| `src/client/Controllers/Truck/Shots.luau` | la caméra (calcul seul) : `cameraAt` de Clément, étendu à tout regard |
| `src/client/Controllers/Truck/Scene.luau` | conditions, passage, déroulé, une seule sortie `finish` |
| `src/client/Controllers/Truck/Cargo.luau`, `Smoke.luau`, `Gui.luau`, `Guide.luau` | portes et caisses, fumée, écran de Clément, repère |
| `src/server/Services/Truck/SceneSafe.luau` | protection pendant la scène |
| `src/server/Services/TruckEventService.luau` | annonce, attributs, arrêts ; le choix de la zone n'est pas touché |
| `src/client/Controllers/TruckController.luau` | la copie locale de l'arrivée peut être gardée pour la scène |
| `src/shared/Config/TruckEvent.luau`, bloc `Cutscene` | tous les réglages, dont `OnlyFirst = false` (une fois par session) |
| `BatService.luau`, `GuardService.luau` | une ligne chacun (accroche) : `RevealState.IsProtected` lit aussi `TruckSceneSafe` |

Attributs du Workspace : `TruckZone`, `TruckPosition` (à l'annonce), `TruckEndsAt`, `TruckHP`, `TruckMaxHP` (à la pose), retirés dès qu'il part ou casse. `TruckHP` est republié au plus 2 fois par seconde. Ils n'existent que si la scène ou le repère est allumé : le lot de `UI_EventTop` (L-1030) devra ajouter son interrupteur à `Link.On` dans `TruckEventService`. Remote neuf : `TruckSceneDone` (client vers serveur, sans argument).

## Protection

- C'est la protection de l'ouverture d'une caisse, réutilisée : ni batte, ni équipement, ni vigile. Attribut à part, pour que la fin de l'une ne lève jamais l'autre.
- Donnée par le serveur seul, à la pose du camion, aux joueurs libres. Jamais à un porteur, à quelqu'un dans un magasin ou chez un autre joueur, poursuivi, en tuto, à terre. Aucun appel du client n'en donne.
- Elle tombe quand la scène est passée ou finie, quand il bouge de plus de 6 studs, frappe, prend un objet, et au plus tard 4,555 s après la pose (0,1 s de pas serveur en plus).
- **Sa boutique n'est pas protégée** : bloquer une porte ou une prise en cours pour 4,6 s aurait touché `PvPService` et surpris le voleur. À l'alerte de vol, la scène s'arrête et tout est rendu.
- Reste possible : un joueur qui trafique son jeu et ne dit rien garde 4,6 s de protection par camion, immobile.

## Écarts avec la note de Clément

1. **Secousse** : 0,55 × exp(−d / 0,11) repris, mais son sens n'est écrit nulle part : la caméra tremble de droite à gauche et de haut en bas à 60 rad/s. Le réglage du joueur CAMERA SHAKE la coupe.
2. **Choc à l'impact** : aucun son nommé ; `SFX_TruckHit` pris en attendant.
3. **Joueur tourné ailleurs que vers le fond de la rue** : sa note ne donne que 0° et 180°. Angle réel par le plus court ; durée du demi-tour (0,28 à 0,50 s) et hauteur (0 à 6 studs) en proportion. Au retour, la caméra revient toujours par la rue, jamais à travers les magasins.
4. **Batte** : instants repris (+ 1,34 et + 1,66), angles à moi (de −40° à +20°).
5. **Icône** : place au bord mesurée sur la planche (22 % et 44,5 % de l'écran) ; hauteur au-dessus du camion : 22 studs.
6. **Apparition des textes** : durées prises dans sa note de `UI_EventTop` (25 % à 100 % en 0,28 s ; 40 % à 100 % en 0,22 s).
7. **Message d'aujourd'hui gardé** : « A truck appeared in Zone 3! » s'affiche en même temps que « TRUCK INCOMING! ». À régler avec L-1030.
8. **Hauteurs** comptées depuis le repère `TruckSpawn`. Le sol mesuré dessous est au plus 0,3 stud plus bas.
9. **Joueur tout près du camion** (moins de 46 studs avant, ou à côté) : son code le traite comme « plus loin que le camion » : la caméra part 200 studs puis revient. Repris tel quel ; à regarder.
10. « HIT IT! » de la dernière image de la planche n'est ni dans sa note ni dans son écran : pas fait.

## V0 prises

- Pas de scène non plus pour un joueur dans un magasin qu'il braque (`StealthStore`), pendant l'alerte de vol, quand il écrit dans le chat ou a le menu Roblox ouvert.
- Nouvelle reçue plus de 0,4 s après la pose : pas de scène. Camion toujours pas là quand la caméra arrive (1,25 s) : elle est rendue.
- Rue « chargée » : Roblox a répondu en moins d'une seconde, le repère de la zone est là, et il y a un sol sous la caméra.
- Le joueur ne marche pas pendant la scène ; une touche tenue reprend tout de suite.
- « TAP TO SKIP » apparaît à 0,28 s (absent de sa première image). Toucher avant la passe aussi.

## Coût

- Sans camion : rien. Repère : un calcul de place d'écran par image quand l'icône est visible, sinon 4 contrôles par seconde ; 40 particules de fumée au plus.
- Scène : 4,6 s ; 4 caisses (14 éléments chacune) et 4 pièces de portes par image ; la copie du camion (265 à 355 pièces) reste 0,85 s de plus.
- Téléphone : la rue demandée d'avance. Pièces à moins de 128 studs du repère, lues dans le DEV : 3 915 en zone 1, 1 770 en zone 2, 1 348 en zone 3, 141 à 243 en zones 4 à 6. Rien n'est demandé si le joueur est occupé. Le vrai coût (mémoire, réseau) ne se mesure que sur un téléphone.

## Preuves

- Banc `camion2312` : 697 vérifications, 0 échec. Vrai code serveur et client. Caméra comparée aux nombres de la note (zones 1 et 4) et au code de Clément lui-même, 456 instants dans 5 positions : même caméra. 16 refus avant et pendant l'annonce, 15 arrêts à 3 instants (0,6, 2,8 et 4,2 s) avec caméra, champ, HUD, marche, textes et caisses rendus à l'image même.
- Mutants : 48 défauts, 48 rouges (deux survivants au premier passage : l'un a fait retirer une écriture inutile de la caméra, l'autre a donné un contrôle de plus).
- Bancs voisins, un à la fois, sur 1bd0395c : verts : a27, a97 et a425 (camion, fourgon), a192 et a252 (CatchScene), hudmaskintent (HudMask), a154 (remotes), admineventguards.
- **a312 (contrat des écrans) reste rouge, déjà rouge sur la base bf652e7f** : une seule ligne, `UI_GiftPicker` Root.CloseButton devenu obligatoire (a15478b0), pas de ce lot. `UI_TruckGuide` y est admis (556d7b74).
- Typecheck : 28 / 1, aucune nouvelle erreur.

Inscrire le banc : à la fin du tableau `BANCS=(` de `run-all-bancs.finale.sh` :
`"camion2312:$REPO/tools/ironix/bancs/camion2312-banc/run.sh:$REPO"`, puis `bancs.sh planifier camion2312`.

## Ce que Clément doit poser ou dire

- Poser `UI_TruckGuide` éteint : `tools/clement/ui_camion_scene_pose_2026-12-23.luau` a tous les noms attendus. Pas là le 23/12 au soir (lu en Edit) : la scène se joue sans texte et le repère n'est que la fumée.
- Répondre sur les écarts 1 à 5 et 9.

## Essai de 4 minutes, dans Studio

- **Préparer** : place DEV, Play, profil sorti du tuto, au hub, mains vides, face à la rue. Un camion : panneau admin, EVENTS, Truck, zone 3 (ou barre de commande côté serveur : `workspace:SetAttribute("TruckSpawnNow", 3)`).
- **Faire** :
  1. Zone 3, sans rien toucher : regarder la scène jusqu'au bout (1 min).
  2. Zone 6, dos à la rue ; toucher l'écran ou une touche au milieu (40 s).
  3. Aller en zone 4, camion en zone 1 (40 s).
  4. Prendre un objet, puis zone 2 : aucune scène (40 s).
  5. Zone 3 et, pendant la scène, commande `Explode` (40 s).
- **Observer** : la caméra revient toujours derrière le personnage, les boutons sont là, on remarche tout de suite ; la fumée orange se voit de loin.
- **Problème si** : caméra bloquée, HUD absent, personnage figé, écran vide pendant la course, scène avec un objet en main.
- **Déjà vérifié auto** : chaque refus, chaque arrêt, les instants, la protection. **Reste à voir** : le rendu, la rue qui se charge à temps, un téléphone.
