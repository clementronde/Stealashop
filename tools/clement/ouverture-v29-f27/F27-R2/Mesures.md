# L-953 · Relevé du 17 décembre 2026

DEV ouvert en Édition, place 131580149465482, version affichée 2697. Comparaison avec la révision Git 41ee2047. Aucun Play, aucune pose, aucune sauvegarde. Ces résultats ne valent ni preuve de la version enregistrée ni validation visuelle.

## Décor

Sur des clones de zone hors de la place, les fonctions Frame et Contacts du jeu ont reçu en mémoire les raccords Decor et forceFull du guide. Volume a été remplacé par un repère de révélation pour isoler les dégâts. Les ouvriers et la cadence F27 ont tourné avec le repli de fumée intégré, sans création d'image. Aucun son. Sur chaque copie, absence de débris avant l'impact, contact partiel, signal complet, débris côté rue, restauration après cinq secondes, seconde lecture tardive puis annulation. Aucun écart de transparence parmi les 10 568 pièces indexées. Les six panneaux visibles SignPart sont tombés. Pour les deux panneaux SurfaceGui, la face imprimée regarde vers le haut. Les six autres SignPart sont transparents. Z4 utilise une corde de lanterne pour l'impact partiel.

`ext` compte les racines complémentaires, `targets` les pièces indexées, `hits` les pièces du contact partiel, `partial` et `full` les nombres de morceaux animés cumulés aux deux instants. `near` identifie le point de sondage, pas nécessairement la pièce cassée.

```text
STORE_Z1_Kiosque ext=3 targets=1529 hits=7 partial=5 board=true full=41 near=SignPart
STORE_Z1_Superette ext=4 targets=1208 hits=7 partial=5 board=true full=41 near=SignPart
STORE_Z2_NavireNord ext=0 targets=1136 hits=25 partial=5 board=true full=19 near=SignPart
STORE_Z2_NavireSud ext=0 targets=1136 hits=25 partial=5 board=true full=19 near=SignPart
STORE_Z3_MagasinNord ext=1 targets=1182 hits=15 partial=5 board=true full=21 near=SignPart
STORE_Z3_MagasinSud ext=1 targets=1138 hits=12 partial=5 board=true full=21 near=SignPart
STORE_Z4_MammothMart ext=0 targets=879 hits=4 partial=4 board=false full=16 near=Lanterne_Corde_D
STORE_Z4_RexCo ext=0 targets=760 hits=3 partial=4 board=false full=16 near=Lanterne_Corde_D
STORE_Z5_Lab51 ext=2 targets=361 hits=7 partial=4 board=false full=28 near=SignPart
STORE_Z5_UfoMart ext=16 targets=478 hits=7 partial=4 board=false full=28 near=SignPart
STORE_Z6_Olympus ext=61 targets=410 hits=17 partial=4 board=false full=16 near=SignPart
STORE_Z6_Sparte ext=15 targets=351 hits=18 partial=4 board=false full=16 near=SignPart
roots=103
```

## Essai de volumes

Objets et échelles du catalogue DEV, Film.For et Rendu.timeline injectés dans une copie en mémoire de Volume, sans modifier les interrupteurs du jeu. Sans mutation, pied à 20 studs derrière le centre de façade et à 0,1 stud du sol. Croissance à partir de la révélation, pas de 0,10 s. Puis, si nécessaire, passage centré vers la rue par pas de 0,5 stud, bas du volume à 5,5 studs du sol. Ce trajet synthétique compare les magasins avec les mêmes objets, indépendamment de leur zone de tirage. Les listes sont dans l'ordre des magasins ci-dessus. Il ne s'agit pas d'une capture de portage.

Pose à mi-hauteur de la révision lue.

```text
Z1_Canette67 1.6 lead=1.49 mark=1.79 size=4.0x3.3x2.4 clean=12 partial=0 full=0 [0,0,0,0,0,0,0,0,0,0,0,0]
Z1_Canette67 50.0 lead=2.64 mark=4.96 size=7.6x6.2x4.5 clean=10 partial=2 full=0 [0,0,3,3,0,0,0,0,0,0,0,0]
Z2_Kraken 500.0 lead=2.64 mark=7.12 size=52.8x29.3x54.7 clean=0 partial=12 full=0 [279,212,253,253,244,239,122,81,58,126,75,90]
Z2_Kraken 10000.0 lead=2.64 mark=12.65 size=704.0x390.6x729.6 clean=0 partial=0 full=12 [1529,1208,1136,1136,1182,1138,879,760,361,478,410,351]
```

Avec PoseV29, orientation de Base vers la rue. Le nombre de contacts change à 500 kg. Le contrôle mathématique de la pose a comparé 180 combinaisons de hauteur, orientation et âge avec les formules de la scène V29.

```text
Z1_Canette67 1.6 lead=1.49 mark=1.79 size=4.0x3.3x2.4 clean=12 partial=0 full=0 [0,0,0,0,0,0,0,0,0,0,0,0]
Z1_Canette67 50.0 lead=2.64 mark=4.96 size=7.6x6.2x4.5 clean=10 partial=2 full=0 [0,0,3,3,0,0,0,0,0,0,0,0]
Z2_Kraken 500.0 lead=2.64 mark=7.12 size=52.8x29.3x54.7 clean=0 partial=12 full=0 [270,203,234,234,216,182,83,72,60,126,64,86]
Z2_Kraken 10000.0 lead=2.64 mark=12.65 size=704.0x390.6x729.6 clean=0 partial=0 full=12 [1529,1208,1136,1136,1182,1138,879,760,361,478,410,351]
```

## Limites du contrôle commun

Les douze noms audio recherchés par Son ont un Sound dans Assets/Sounds sur ce DEV. Le groupe SFX, l'atténuation, le chargement, la fumée avec textures, le streaming, le mouvement et le rendu simultané chez deux joueurs ne sont pas validés en jeu.

```text
[Contrôle] place 131580149465482 (attendue 131580149465482), version ouverte 2697 ; contrat 41ee2047 ; profil candidat
[Contrôle] NON_MESURE version enregistrée de la place : l'historique des versions ne se lit pas d'ici (à relever dans Studio, Historique des versions)
[Contrôle] INFO contrat de la place : porte des fiches
[Contrôle] profil candidat : INCOMPLET (0 cible(s), 0 mesure(s))
[Contrôle] INCOMPLET REGLE  |  | attendu : règles cohérentes avec Contract/UI | observé : Contract/UI : aucune fiche (UI.Fiches) | responsable : code | preuve : Controle.plan
[Contrôle] INCOMPLET ZERO_ECRAN  |  | attendu : au moins un écran à contrôler | observé : aucun | responsable : code | preuve : Controle.plan
[Contrôle] bilan : INCOMPLET ; INCOMPLET 2, ECART 0, A_POSER 0, PISTE 0, NON_MESURE 0, INFO 0
[Contrôle] FIN INCOMPLET
```
