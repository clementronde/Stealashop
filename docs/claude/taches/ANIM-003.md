# ANIM-003 — Animation d'ouverture du colis (Unbox_Open)

- **Statut** : TODO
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
