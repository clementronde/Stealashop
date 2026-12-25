FORTUNE VAULT : SON ARRIVÉE (point 16 de L-1050, 25/12). Remplace la v1. Relu sur origin/main 524b500a.
Clément aime l'animation (chute, porte, or) : à garder telle quelle. Il refuse le style des annonces : elles sont refaites. D'où deux lots.

POURQUOI IL NE L'A PAS VU
Ce n'est pas un bug : aucune arrivée n'est codée. FortuneTowerService.spawnVault pose le coffre d'un coup, au sol, en streaming Atomic : il est absent chez un joueur trop loin. Seule annonce : la ligne « A giant vault appeared at the Fortune Tower! ».


=== LOT 1 : LA CHUTE. Peut partir maintenant, sans aucun écran ===

Fichier : tools/clement/video/CoffreArrivee.luau (client, visuel seul : ni dégâts, ni argent, ni remote).
  local vue = CoffreArrivee.New(coffre, { Telephone = bool, Parent = dossier })
  vue.Step(t) à chaque image (un point, pas deux-points), t = Workspace:GetServerTimeNow() - SpawnedAt ; vue.Fermer() à la fin
Il bouge le coffre du serveur chez le joueur seulement et le remet exactement à sa place. Joueur arrivé en retard : Step(t) pose directement l'état final.

Interrupteur proposé : VaultCutscene / VaultCutsceneDev.

Serveur (FortuneTowerService), comme TruckEventService :
- calculer la place 1 s avant (AnnounceTime du camion), puis poser les attributs Workspace VaultPosition et VaultZone. Les retirer au départ, à la casse, à la refermeture ;
- VaultZone : lire l'attribut Zone du repère FortuneVaultSpawn (aujourd'hui Config/FortuneTower écrit 6 en dur) ;
- pas de dégâts à la porte avant SpawnedAt + 2,95 s ;
- pushOut existe déjà, rien à ajouter ;
- protéger les joueurs qui regardent, comme Truck/SceneSafe.

Client :
- la chute se joue chez tous ceux qui ont le coffre chargé, même sans prise de caméra ;
- la caméra : réutiliser Truck/Scene et Truck/Shots, pas une autre scène. Les deux lisent TruckEvent.Cutscene en dur (CUT) : leur passer le bloc de l'événement. CoffreArrivee.CUT a la forme lue par Shots (Plans, Recoil, Turn, Course, Depth, Shake, ReturnTime, ReturnRise) ;
- ATTENTION : Scene lit aussi des champs que CoffreArrivee.CUT n'a pas. Textes et batte (Texts, Pop, BannerAt, HitAfter, BatSwing…), Screen et Smoke : à sauter pour ce lot, le coffre fait sa propre poussière. TruckBy (0,90), EndMargin, CrashSound et AlarmAtReturn (false) : à donner ;
- Shots.New : donner Side = 1 en dur. Le coffre regarde le hub, donc Shots.Side(regard, rue) tombe sur zéro et peut inverser la caméra ;
- la ligne de texte actuelle reste jusqu'au lot 2.

Déroulé (2,95 s) : 0 à 0,90 la caméra court jusqu'au coffre | 1,25 choc et secousse | 1,37 la porte s'ouvre, l'or déborde | 2,03 à 2,15 elle claque | 2,50 à 2,95 retour au joueur.

Cas limites :
- Scene.Busy() ou fenêtre ouverte : pas de caméra, le coffre tombe quand même ;
- joueur plus loin que le coffre (zone 7) : Shots fait déjà le demi-tour ;
- coffre pas reçu à 0,90 s : la scène s'arrête (TruckBy du camion) ;
- casse, départ ou refermeture : Fermer() ;
- ULTRA PERFORMANCE (nouveau) : Telephone = true (30 pièces d'or au lieu de 50) ; ton contrôleur coupe déjà particules et lumière.

Contour noir des cassables : il existe déjà, rien à coder. Le Highlight OutlineHighlight est dans le modèle, donc il suit la chute ; ShelfBoxController l'allume à moins de 100 studs de la caméra et ton serveur l'éteint à la casse. Clément lui donne seulement l'aspect de FX_Outline (#040435, Occluded), dans le modèle. L'or n'en a pas : il ne se casse pas.

Son du choc : SFX_TruckHit en attendant.
Coût, mesuré hors Studio seulement : environ 1 ms par image pendant 3 s, puis rien. 2 émetteurs, 1 lumière sans ombre. Rendu et coût dans Roblox : pas encore vus.


=== LOT 2 : L'ANNONCE. Suivra, ne rien coder ===

Clément refuse le style des annonces ; un style commun est en cours pour toutes. L'écran UI_VaultGuide de la v1 est retiré : il n'est pas posé, ne pas l'attendre sous ce nom ni sous cette forme.
Quand le nouveau style sera validé, tu recevras l'écran et ses noms. Resteront à brancher : l'annonce avec la zone, son passage en petite icône, et le repère du coffre avec la distance. La ligne de texte actuelle partira à ce moment-là.
