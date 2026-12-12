# ANIM-003 — Animation d'ouverture du colis (Unbox_Open)

- **Statut** : DONE (10/12)
- **Owner** : animateur ; executant-studio pour les images de Studio
- **Priorité** : P1 (demande de Clément du 10/12)
- **Studio requis** : oui, LAB en Edit, jeton LAB, pour les images de contrôle
- **Liens** : L-725 (séquence d'ouverture, pour Ironix) ; L-706 (VFX-005) ; ouverture v5 (L-573, L-593)

## Objectif
Une seule animation du joueur qui **ouvre le colis**. Elle remplace dans la séquence les animations d'outils (`Unbox_Hammer`, `Unbox_Saw`…), qui restent dans le jeu sans être jouées.

## Ses mots (Clément, 10/12)
« Tu gardes les animations de scie, etc. Tu les mets de côté. Juste, il nous faut une animation où le mec ouvre le colis. Et ensuite, on a l'animation du colis […] où le colis s'excite, grandit […] jusqu'à la taille annoncée. Et après ça, donc le colis s'ouvre. »

## Contrat proposé (à confirmer par Ironix dans L-725)
- Nom : `Unbox_Open`, emplacement `ReplicatedStorage/Assets/Animations/Player/Unbox_Open`.
- Sans boucle, priorité Action, corps entier.
- Marqueur `Impact` au moment où le couvercle cède. C'est sur ce marqueur que le code lance la croissance du colis.
- Le perso fait face au colis posé au sol, comme dans les animations d'ouverture actuelles (même distance, même hauteur de colis que `Unbox_Hammer`).

## Fini quand…
- L'animation est générée dans Blender. Les articulations sont contrôlées image par image : coudes et genoux en charnière, aucune main qui traverse le corps ni le colis.
- Une vidéo de contrôle à plus de 10 i/s est envoyée au Chef de projet, avec des images de Studio.
- Le `.rbxmx` est exporté, avec la commande de publication au nom du groupe, que Clément lance lui-même.
- La ligne du registre de la liaison est prête, sans numéro.

## Dépend de
Rien côté code pour fabriquer l'animation. Le branchement est fait par Ironix (L-725).

## Résultat (10/12)
- `Unbox_Open` est publiée au nom du groupe sous l'**ID 77342955189651** (CSV `Guards/anim_ids_unbox_open_2026-12-10.csv`). Registre de la liaison et test **T-685** : commit 025c93d0.
- Mouvement, sur 41 images (1,33 s à 30 i/s) : pas vers le colis, prise du couvercle à deux mains au bord avant (image 8), effort avec tremblement de ±3° pieds plantés (images 14 à 17), arrachage, **`Impact` à l'image 20**, recul en tenant le couvercle, puis retour exact à STAND (image 40).
- Sans boucle, priorité Action, corps entier. Colis à 3,2 studs devant, comme `Unbox_Hammer`.
- Contrôles (`open_check.py`) :
  - coudes de 0 à 70° ; genoux en charnière ; poignets à 0° ;
  - pieds au sol à ±0,001 ; pied droit fixe pendant l'effort ;
  - mains contre les jambes ≥ +0,01 ; mains contre le colis ≥ +0,03, pour les colis de 0,95 à 1,23 de haut et de 1,6 à 2,1 de large.
  - Écart accepté : mains à 0,12-0,18 du corps au repos, comme STAND lui-même.
- Vidéo de contrôle : `Guards/Anims_Unbox_Open_2026-12-10/Unbox_Open_controle.mp4`. Les 8 images de Studio sont dans `studio/`. Le Chef de projet accepte le buste penché et le visage caché pendant la prise.
- Scripts dans `Guards/_scripts/` : `open_gen.py`, `open_check.py`, `open_video.py`, `open_studio_luau.py`. Script d'images : `tools/clement/anim003_unbox_open_images.luau`, corrigé ensuite pour éclairer le R15.
- Reste à faire hors animation :
  - l'exécutant crée l'objet `Animation` `ReplicatedStorage/Assets/Animations/Player/Unbox_Open` dans le DEV ;
  - Ironix fait le branchement (L-725) ;
  - test humain T-685.
