# L-976 · Budget visuel du LAB

Cantin, le LAB v376 est sauvegardé, historique vérifié. Départ v374. Deux Play avec profil simulé, tous deux arrêtés. Aucun changement dans le DEV, la PROD ou src/. Le LAB diffère du DEV, ses compteurs de départ lui sont propres. Ne pas recopier la place entière.

**Décision proposée** — garder les réductions ciblées après vérification sur téléphone. La passe des ombres coûte moins de géométrie. Le gain de FPS mobile reste inconnu.

## Mesures

Studio Windows, 1 275 × 739, champ 70°, jour 14 h 30 dans le jeu. Même parcours de six vues dans chaque Play, deux passages par session, sans déplacement de l’avatar. Moyenne à poids égal des médianes de 48 images par vue pour les temps. SceneAnalysisService fournit un instantané de la scène, ombres comprises, par vue et passage.

| Indicateur | Avant | Après | Écart |
|---|---:|---:|---:|
| Temps par image | 5,682 ms | 5,375 ms | −5,4 % |
| Rendu CPU | 4,987 ms | 4,696 ms | −5,8 % |
| Rendu GPU | 1,957 ms | 1,468 ms | −25,0 % |
| Appels de dessin | 333,2 | 294,8 | −11,5 % |
| Triangles | 596 051 | 450 975 | −24,3 % |

**Variabilité importante** — le premier passage après modification tire la moyenne vers le bas. Au deuxième passage seul, 5,491 → 5,438 ms par image (−1,0 %), GPU 2,007 → 1,945 ms. La vitrine passe de 307 à 349 appels moyens malgré le retrait du prototype. Le jardin monte de 26 320 à 42 886 triangles en moyenne, mais revient à 26 020 au deuxième passage. Les ombres varient entre images. Ces chiffres ne prédisent pas les gains sur appareil.

Contrôle supplémentaire dans le même second Play, quatre vues (hub, rue, jardin, vitrine), huit mesures par vue, 36 images par mesure. Réactivation temporaire côté client de 1 875 ombres et 25 portées, sans le prototype ni les 54 ornements. Ordre après, avant, avant, après, avant, après, après, avant. Les triangles de la passe ombres passent de **655 680 à 616 096 (−6,0 %)**, les appels d’ombres de 251,75 à 247,69. Temps par image 5,146 → 5,174 ms (+0,5 %), GPU 2,214 → 2,187 ms. Aucun gain stable de fluidité démontré dans ce contrôle. Il ne couvre pas la totalité du lot.

## Périmètre et retour arrière

- [Inventaire](Inventaire.json) de Workspace. Pièces 38 183 → 37 677. CastShadow 10 478 → 8 132 (−22,4 %), dont 1 929 détails et 417 éléments de démonstration. Non ancrées 586 → 541. Lumières actives 69 → 65. Aucun ancrage forcé.
- Dans le jardin, 588 petits éléments de clôture, 125 petits segments hauts et 54 ornements. Sur les parcelles, 96 liserés. Z1, 1 066 détails des coques de fond. Les troncs principaux, feuillages, vitrines à casser, personnages et marchandises restent en place.
- Les 26 SurfaceGui sans distance limite sur 106 ont une portée. 13 cercles à 240 studs, huit étiquettes intérieures à 160, quatre faces d’enseigne à 340, mur de Z6 à 1 600. Sur le trajet hub vers Auras, marge minimale de 122 studs pour le cercle. Le tutoriel a repris la caméra après la mesure. Pas de validation exhaustive de chaque transition.
- Démo _PROTO_VFX011_ASTRA déplacée dans ServerStorage.L976_LAB_374, 1 964 descendants. Mannequin et ours de test retirés de la supérette. Pas de Map/Rig ni de Map/Noob orphelins dans cette version. Les mannequins d’invitation et de classements restent en place.
- [Comparaison](Comparaison.png) à gauche avant, au milieu après, à droite différence amplifiée ×4. Revue indépendante 9,5/10 sur sept vues fixes. Micro-ombres atténuées sur clôtures et fenêtres, aucune perte de repère relevée. À vérifier sur mobile en mouvement et de nuit. Contrôle commun INCOMPLET, pas de fiche L-976 dans Contract/UI.
- [Retour arrière LAB](Annuler.luau) en simulation par défaut. Les 1 955 références ont été retrouvées. Sur cette version uniquement, activer RESTORE pour rétablir les propriétés et le prototype. Ne pas appliquer au DEV.

## Couverture de la carte

[Inventaire par zone](Zones.json) après modification. [Douze axes de façade](Edit12.json) relevés en édition, une vue vers chaque côté de la route. Chiffres de la vue entière, sans attribution à un objet isolé. Les tests Play avant/après couvrent le hub et Z1. Les autres zones ont été inspectées en édition.

| Zone | Appels A / B | Triangles A / B |
|---|---:|---:|
| 1 | 111 / 115 | 65 094 / 256 248 |
| 2 | 73 / 74 | 63 168 / 67 058 |
| 3 | 61 / 73 | 47 140 / 56 770 |
| 4 | 58 / 162 | 45 044 / 60 286 |
| 5 | 40 / 49 | 28 905 / 34 882 |
| 6 | 35 / 41 | 18 192 / 20 560 |

Contrôler sur téléphone en priorité la vue supérette Z1 et Mammoth Mart Z4. Z3 concentre 202 des 341 particules/s théoriques, neige et fumées comprises. Vérifier la visibilité à distance avant tout arrêt local. Les 65 lumières de carte portent de 8 à 36 studs, sans ombres dynamiques activées sur ces sources. Les 285 maillages en fidélité précise sont des parties de personnages. Aucun changement de modèles ou de particules importants. Sur les 13 textures référencées par numéro inspectées, 12 dimensions décodées mesurables, maximum 1 024 × 512, Studs non mesurable. Pas de réduction arbitraire.

Données [avant 1](PlayAvant.json), [avant 2](PlayAvant2.json), [après 1](PlayApres.json), [après 2](PlayApres2.json), [alternance](Alternance.json). Colonnes 1 à 8 des tableaux dans l’ordre des appels et triangles de scène, appels et triangles d’ombres, appels UI 3D, CPU, GPU, temps image en ms. Colonnes 9 et 10 des deux Play pour les appels et triangles de SceneAnalysisService.
