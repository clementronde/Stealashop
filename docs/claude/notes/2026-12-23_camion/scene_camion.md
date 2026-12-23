CAMION : scène d'arrivée A, « la caméra court jusqu'au camion », et repère ensuite (choix de Clément, 23/12)

Pourquoi. Aujourd'hui, un message et une barre de vie : un joueur d'une autre zone ne sait pas où est le camion.
Référence : film_A.mp4 (rendu Blender, images et instants à suivre). Il s'agit du CAMION (ENV_Event_Truck), pas du fourgon blindé ; le même module peut servir ensuite au fourgon et à la Fortune Vault.

CE QUI MANQUE AU CODE (lu sur origin/main, 7bfcee4e)
1. Aucune scène : TruckController joue l'arrivée sur place, sans caméra.
2. Un joueur lointain n'a rien : le modèle est Atomic, donc absent chez lui ; la position, la zone, la fin et les PV ne sont lisibles nulle part ailleurs.
3. Pas de chargement de la rue avant la scène (aucun RequestStreamAroundAsync).
4. Pas de scène à passer, ni de conditions « joueur occupé ».
5. Pas de fumée, d'icône avec zone et distance, ni de flèche au bord.
6. La carte du haut (UI_EventTop) n'est pas lue pour le camion.
7. SpawnZones = 1 à 6 : zones 7 à 12 absentes.
8. Aucun interrupteur pour la scène.

INTERRUPTEURS (Config/Features) : TruckCutscene = false, TruckCutsceneDev = true ; TruckGuide = false, TruckGuideDev = true (le repère doit pouvoir vivre sans la scène).

DÉCLENCHEMENT
- TruckEventService choisit la zone, puis prévient les clients avant de poser le camion (1 s proposée), avec zone et place. Chaque client qui verra la scène demande le chargement de cette rue. Pas chargée à temps : pas de scène, carte et repère seuls.
- La scène se cale sur SpawnedAt, l'heure du serveur. Impact = ArriveDriveTime + ArriveSkidTime + ArriveTipTime, lus dans Config/TruckEvent (2,205 s avec les valeurs de la map courte). Jamais 2,205 en dur.
- Attributs proposés sur Workspace (le camion n'est pas là chez tout le monde) : TruckZone, TruckPosition, TruckEndsAt, TruckHP, TruckMaxHP.

QUI NE LA VOIT PAS (carte et repère seuls)
Porte un objet (Carrying) ; poursuivi (ChaseController.IsChased) ; ouvre une caisse (RevealProtected) ; tuto en cours (TutorialStep > 0) ; à terre ou mort ; fenêtre ouverte ; chargement pas fini (LoadingGate). Si l'un de ces états commence pendant la scène : elle s'arrête et la caméra est rendue tout de suite.
PASSER : toucher n'importe où (Scene.SkipHit), ou une touche. Caméra rendue aussitôt.
Pendant la scène, le joueur ne doit pas pouvoir être volé ni frappé : à décider côté serveur (4,6 s au plus).
Caméra : sauvée et rendue comme CatchSceneController (takeCamera, giveCamera) ; HUD caché par HudMask.

CAMÉRAS, une seule recette pour toutes les zones. Place = TruckSpawn. X = le long de la rue, Z = côté.
s = +1 si le LookVector du repère va vers +Z (zone 1), sinon -1 (zones 2 à 12) : la caméra reste du côté d'où vient le camion.
instant            oeil (X ; haut ; Z)     regarde (X ; haut ; Z)   champ
0,00               caméra du joueur
0,28               la même, 2,5 studs plus loin
1,25               -46 ; 8,5 ; -10 x s     10 ; 13,5 ; 0            64
impact - 0,10      -42 ; 9,5 ; -13 x s     -2 ; 11 ; -2 x s         60
impact + 0,30      -39 ; 12 ; -14 x s      -6 ; 9,2 ; -3,5 x s      56
impact + 1,80      -36 ; 11,5 ; -14 x s    -6 ; 9 ; -3,5 x s        53
impact + 2,35      caméra du joueur
Courbes : u³(6u²-15u+10) pour la course et le retour, u²(3-2u) ailleurs. Secousse à l'impact : 0,55 x exp(-d / 0,11).
Joueur à plus de 400 studs du camion, même côté : la caméra fait 200 studs devant lui, saute au moment où elle va le plus vite, puis fait les 200 derniers studs dans la rue du camion.
Joueur plus loin que le camion : de 0 à 0,50 s, demi-tour lisse autour du joueur (courbe u²(3-2u), 6 studs plus haut au milieu), puis la même course vers le camion, de 0,50 à 1,25 s, avec le même saut. À l'écran, la caméra avance toujours droit devant elle.
Retour dans ces deux cas : elle recule du camion, saute au milieu, puis finit de reculer jusqu'au joueur, déjà dans le sens de son regard.
Le demi-tour vaut pour un joueur tourné vers le fond de la rue ; dans le jeu, tourner de l'angle réel entre son regard et la direction du camion (0 à 180°, par le plus court). Même durée partout. Code exact : cameraAt dans tools/clement/video/camion_scene_A_LAB.luau.

PLACES (X ; haut ; Z de l'oeil à 1,25 / impact - 0,10 / impact + 0,30 / impact + 1,80)
Zone 1  camion 89.9 : 43.9 ; 8.5 ; -10 / 47.9 ; 9.5 ; -13 / 50.9 ; 12 ; -14 / 53.9 ; 11.5 ; -14
Zone 2  camion 235.2 : 189.2 ; 8.5 ; 10 / 193.2 ; 9.5 ; 13 / 196.2 ; 12 ; 14 / 199.2 ; 11.5 ; 14
Zone 3  camion 425.7 : 379.7 ; 8.5 ; 10 / 383.7 ; 9.5 ; 13 / 386.7 ; 12 ; 14 / 389.7 ; 11.5 ; 14
Zone 4  camion 643.2 : 597.2 ; 8.5 ; 10 / 601.2 ; 9.5 ; 13 / 604.2 ; 12 ; 14 / 607.2 ; 11.5 ; 14
Zone 5  camion 870.7 : 824.7 ; 8.5 ; 10 / 828.7 ; 9.5 ; 13 / 831.7 ; 12 ; 14 / 834.7 ; 11.5 ; 14
Zone 6  camion 1113.5 : 1067.5 ; 8.5 ; 10 / 1071.5 ; 9.5 ; 13 / 1074.5 ; 12 ; 14 / 1077.5 ; 11.5 ; 14
Zone 7  camion 1371.3 (calculé) : 1325.3 ; 8.5 ; 10 / 1329.3 ; 9.5 ; 13 / 1332.3 ; 12 ; 14 / 1335.3 ; 11.5 ; 14
Zone 8  camion 1643.8 (calculé) : 1597.8 ; 8.5 ; 10 / 1601.8 ; 9.5 ; 13 / 1604.8 ; 12 ; 14 / 1607.8 ; 11.5 ; 14
Zone 9  camion 1931.3 (calculé) : 1885.3 ; 8.5 ; 10 / 1889.3 ; 9.5 ; 13 / 1892.3 ; 12 ; 14 / 1895.3 ; 11.5 ; 14
Zone 10 camion 2234.8 (calculé) : 2188.8 ; 8.5 ; 10 / 2192.8 ; 9.5 ; 13 / 2195.8 ; 12 ; 14 / 2198.8 ; 11.5 ; 14
Zone 11 camion 2553.3 (calculé) : 2507.3 ; 8.5 ; 10 / 2511.3 ; 9.5 ; 13 / 2514.3 ; 12 ; 14 / 2517.3 ; 11.5 ; 14
Zone 12 camion 2885.8 (calculé) : 2839.8 ; 8.5 ; 10 / 2843.8 ; 9.5 ; 13 / 2846.8 ; 12 ; 14 / 2849.8 ; 11.5 ; 14
Hauteurs comptées depuis le sol du repère. Zones 1 à 6 : repères lus dans la place. Zones 7 à 12 : calculées (repère au milieu de la zone, comme en zone 6), à confirmer par camion_cameras_mesure.luau. Lire le repère, jamais ce tableau.

ÉCRAN UI_TruckGuide (neuf, éteint ; noms à ajouter au contrat)
Scene : SkipHit, SkipLabel ; Banner (Pop.PopScale, FaceIncoming, FaceCrash, EventTitle, EventText) ; Prompt (CratesText, HitText) ; Bat (Swing).
Marker : EventIcon, ZoneLabel, DistanceLabel, ArrowDown, ArrowSide. DeviceScale : même règle que UI_EventTop. La pointe est la flèche de bord du tuto (126678153641140), déjà publiée.
0,05 « TRUCK INCOMING! / ZONE n » ; impact « TRUCK CRASH! / GO TO ZONE n! » ; impact + 0,33 « CRATES INSIDE! » ; impact + 1,08 « HIT THE TRUCK! », deux coups de batte à + 1,34 et + 1,66. Jamais un nombre de caisses en dur.

CAMION PENDANT LA SCÈNE, sur la copie locale seulement : portes RearDoor_L et RearDoor_R ouvertes à impact + 0,25, claquées à + 1,00, caisses visibles entre les deux.

REPÈRE, local, tant que le camion est là
- Fumée orange : une pièce invisible et un ParticleEmitter (réglages dans le script LAB). Pas de rayon ni de halo.
- Marker au-dessus du camion ; hors champ, au bord de l'écran avec ArrowSide. À moins de 50 studs : caché.
- Carte du haut : UI_EventTop, CardTarget avec Looks.Truck (temps, PV). Elle remplace l'annonce StartEvent pour le camion, pour ne pas annoncer deux fois.

VALEURS : tout ce qui est réglable (durées, 400 studs, 50 studs, portes) dans un bloc Cutscene de Config/TruckEvent. Ce sont des V0.
À QUELLE FRÉQUENCE : à CHAQUE camion (choix de Clément, 23/12), sauf pour les joueurs occupés listés plus haut. Toujours passable d'un toucher.
ZONES 7 À 12 : ajouter à SpawnZones chaque zone au moment où elle s'ouvre ; son TruckSpawn_Repere est rangé sans tag.

SONS (existants) : SFX_TruckArrive à 0 ; SFX_TruckBrake au freinage ; choc à l'impact ; SFX_TruckAlarm au loin au retour.

À TESTER PAR UN HUMAIN : scène depuis le hub, depuis une zone plus loin que le camion, sur téléphone ; passer d'un toucher ; vol ou poursuite qui commence pendant la scène ; rue non chargée.
