# Pose automatique d'un objet sous antivol (AutoFloorPlace, Cantin 18/12) : rapport

Statut : **FAIT AVEC RÉSERVES** (une V0 à confirmer : `Unbox.MaxPlacedBoxes = 8` gardé, voir plus bas).
Base `85b7fc53`. Commits : `8466db46` (code et banc), `d1a810c5` (bancs voisins en passe coupée), `a49efcf9` (types), plus ce rapport. Rien poussé.
Statuts : Codé · Vérifié auto (lancement `/c/StealAShop/.lancements-bancs/20261218-142919-a49efcf9`, arbre src `e4cd81b2…` identique au commit) · Validé : sans objet (à jouer) · En PROD : non.

## V0 (ce que le joueur voit)

- Dans **sa** boutique (pied dans l'emprise de Bounds, étage compris), avec un objet sous antivol :
  - **PlaceButton** de la carte (et `InventoryController.PlaceItem`, barre du bas) : posé **tout de suite**, sans mode pose (préférence : ses pieds) ;
  - en main ou en mode pose : **premier clic, appui ou R2 n'importe où** (mur, vide, étage) : posé ; le point visé n'est qu'une préférence.
- Le **serveur** choisit la place (`UnboxService.autoFloor` → `Shared/AutoFloorSpot`) : sol du **rez-de-chaussée**, la place libre la plus proche du point visé ramené au sol (hors de Bounds, vide, autre boutique, NaN : l'entrée, 3 studs au-delà du passage de la porte).
- Zone permise : tout le sol intérieur du rez-de-chaussée, découpé en cases de 1 stud, sauf : bord de Bounds (EdgeMargin 1), décor solide entre 0,1 et 5 studs (murs, plinthes, cabine, présentoirs, échelle, porte), 1 stud autour des vitres `ShopGlass` visibles (celles qu'on traverse en étant projeté), passage de la porte (PlotDoor + 1 de chaque côté, 6 studs vers l'intérieur), 2,5 studs autour de chaque `DisplaySlot_xx` du rez-de-chaussée.
- Taille : la boîte du modèle de l'objet (construit à part puis jeté), au moins BoxFootprint 2 × 2 ; **1 stud d'écart** entre objets.
- **Repli garanti** (dit dans le brief, choisi ainsi) : 1) écart de 1 stud ; 2) grille plus serrée, bord à bord sans chevaucher ; 3) le moins de cases déjà prises sous lui (empilement léger décalé) ; 4 à 6) les mêmes à la taille d'un colis 2 × 2 (objet énorme). Refus seulement sans aucun sol lisible (comme avant).
- Aperçu : caché quand l'interrupteur est allumé (la place visée n'est pas la place choisie). Une erreur de lecture de la boutique côté serveur (pcall) reprend la pose d'avant, jamais de blocage.
- Inchangé : antivol, `MaxPlacedBoxes`, Spot, vol au sol (PvPService/IsStealable), reprise, étage existant (objets déjà posés en haut), tuto (même remote PlaceBox, OnItemPlaced ; geste valable seulement hors tuto ou avec l'indice `PlaceFloorItem`, comme ClickToPlace).
- Interrupteurs `AutoFloorPlace = true`, `AutoFloorPlaceDev = true` (lus à chaque pose, `LiveFeatures.On`). Coupé : exactement la pose d'avant (ClickToPlace sous les pieds, ou point visé, PlaceOnUpperFloor, refus « No room here »).

## Fichiers

`src/shared/AutoFloorSpot.luau` (neuf : règle pure + lecture de la boutique), `src/server/Services/UnboxService.luau` (autoFloor, branchement dans placeFloorItem), `src/client/Controllers/InventoryController.luau` (clic, appui, R2, PlaceButton, aperçu), `src/shared/Config/Unbox.luau` (table `Auto`), `src/shared/Config/Features.luau` (bloc en fin de table). Banc : `tools/ironix/bancs/poseauto-banc/` (run.sh, tests.luau, fixture.luau, coupe.sh, a432/a520/clicpose-coupe.sh).

## Preuves

- **Banc neuf `poseauto`** : 63 vérifications, 0 échec (vrai module et vrai Config/Unbox chargés tels quels). Gabarit relevé dans la place ouverte dans Studio (lecture seule) : les 6 parcelles avec leur vraie position et rotation (0°, 45°, 90°, 135°, 180°…), disposition identique dans le repère de Bounds (87 pièces, écart 6e-5) ; plus la boutique complète (Stage_1 à 5 + Floor_2). Attentes en littéraux (faces des plinthes, présentoirs x ±24, cabine, porte, échelle), contrôlées par le calcul du banc :
  - chaque parcelle : 30 objets à la suite (visées : centre, présentoir, porte, mur du fond, étage, autre boutique, rien, NaN, cabine, tapis dehors…), 0 refus, tous à hauteur 0, jamais hors intérieur / présentoir / cabine / porte, 0 chevauchement, écart ≥ 1, aucun repli, 1er objet exactement au point visé ;
  - clic à l'étage → rez-de-chaussée à l'aplomb ; 30 objets dans la boutique complète ;
  - client menteur (autre boutique, très loin, tapis, infini) : posé à l'entrée de SA boutique ;
  - 400 objets : 0 refus, 357 sans chevauchement puis 43 en repli, toujours hors décor ; objet 90 × 90 : posé à la taille d'un colis ; aucun sol : nil.
- **Mutants** (copie du module) : `MUTANT=occupe` (objets posés ignorés) 13 échecs ; `MUTANT=presentoir` 8 échecs.
- **Lecture réelle dans Studio** (copie conforme de `Collect` exécutée en Edit sur les 6 parcelles) : 124 pièces lues, 87 dans la bande (= relevé), 13 vitres, porte trouvée.
- **Passe coupée** : `clicpose` (57/0), `a432`, `a520` passent maintenant par `poseauto-banc/coupe.sh` (copie de src, AutoFloorPlace et …Dev à false). Lanceur (hors dépôt) : entrées `a432`, `a520`, `clicpose` → `$H/poseauto-bancs/<id>.sh` (lance le `<id>-coupe.sh` du dépôt s'il existe, sinon l'entrée d'avant : main reste juste avant la fusion), nouvelle entrée `poseauto` (SAUTÉ sans poseauto-banc) ; copie `run-all-bancs.finale.sh.avant-poseauto`.
- **Voisins** (lancement ci-dessus) : poseauto, clicpose, etagepose, etageposeoff, l755p4 verts ; a432, a520, tutoguide, tutov5 rouges **à l'identique de la base** (lancement `20261218-141100-85b7fc53`, mêmes lignes ÉCHEC : interrupteurs PROD/DEV et ClickToPlace, antérieurs).
- **Typecheck A/B** : base 28 / 1, après 28 / 1, aucune erreur nouvelle, require inconnus 0.

## Pas vérifié automatiquement (à jouer)

- Le chemin serveur complet en jeu (autoFloor dans un vrai serveur : sonde du modèle, `GetBoundingBox`, raycast final) : les harnais à faux Roblox ne savent pas lire la géométrie ; la règle est prouvée par le banc, la lecture par Studio.
- Le client avec l'interrupteur allumé n'a pas de banc dédié (les harnais clicpose/a520 supposent la pose d'avant).

## Ce que Cantin doit regarder en jouant (DEV, ~5 min, compte secondaire)

Préparer : ramener un objet volé dans sa boutique. Faire : 1) carte de l'inventaire → PlaceButton : l'objet se pose tout de suite, près de soi ; 2) en main, cliquer le mur, le plafond ou le vide : posé quand même au sol, près du point visé ; 3) à l'étage, cliquer le sol de l'étage : posé au rez-de-chaussée en dessous ; 4) poser 5 à 8 objets à la suite au même endroit : ils s'écartent sans se coller, jamais sur un présentoir ni dans la porte ; 5) tuto d'un profil neuf : l'étape « pose au sol » avance. Problème si : refus « No room here », objet invisible ou hors de la boutique, objet coincé dans un mur, tuto bloqué. Gros objet (Huge) : vérifier qu'il ne déborde pas sur un présentoir.

## Question / V0 à trancher

`Unbox.MaxPlacedBoxes = 8` est gardé : le 9e objet au sol reste refusé (« trop d'objets au sol »). Le brief demande « toujours de la place » : la place existe (400 objets testés), mais ce plafond est une valeur de jeu. Proposition V0 : le garder ; Cantin dit s'il faut le relever.
