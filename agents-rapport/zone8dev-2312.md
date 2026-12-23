# Zone 8 (Pet Shop) ouverte dans le DEV (L-1026, 23/12)

Base `8e9bf144`, commit de code `61d6f652`, bancs `b4b82138`, `integration-2212` fusionnée (`d1417fe5`). Statut : **Codé · Vérifié auto**, pas joué. Rien poussé ; la place n'a été que lue. `Zone8 = false` (PROD), `Zone8Dev = true` (DEV, et aussi TEST et LAB).

## Ce qui change au DEV
- La rue continue de la zone 7 à la zone 8 ; on y braque PET PALACE et EXOTIC PETS (12 animaux, 156 B à 2,4 Qa par seconde ; panneau : 800 T de Speed ; arme Fish Bone, 6 Qi).
- **Fortune Tower** : V0, `ZoneMapService` ne pose jamais `FortuneVaultSpawn` pour les zones 7 à 12. La tour reste à son seul point, en zone 6.
- **Index** : en-têtes des zones 7 (rose cerisier) et 8 (orange), V0 du code. Avant, elles gardaient la couleur du modèle, celle de la zone 2.
- **Traînée Paws** : le code attend maintenant `FX_Trail_Paws`, le nom écrit à Clément en L-1026 (il attendait `FX_Trail_Pattes`).

## Point 1, lignes « à poser par le chef » de `zones8a12-2212.md`
Déjà posées par d'autres lots : `LuckTiers`, `Lockpick`, `UnboxPlan`, `IndexController` (texte du prix), retrait du ×3, sons et arrêts des armes, `OTHER_ICON_IDS`. Posé ici : couleurs de l'Index.
**Pas posé, exprès : `FunnelService.MAX_ZONE`.** L'étape 7 de l'entonnoir Progression est la première renaissance ; un numéro d'étape est déjà noté dans les profils. Ajouter les zones 7 et 8 fausserait cette mesure. Les zones atteintes au-delà de 6 sont déjà envoyées par `TelemetryService`.

## Point 3, ce qui manque et son repli (lu dans le code, pas joué)
| Manque | Ce que le joueur voit | Payé sans effet ? |
| --- | --- | --- |
| `PLOT_Treadmill_PetShop` | niveau 27 : le tapis Japan reste | non, la Speed monte (550 M à 3,2 B par seconde) ; l'apparence ne change pas |
| `FX_Trail_Paws`, `ICON_Trail_Paws` | traînée proposée, ruban orange simple dans le dos ; en boutique, l'image du gabarit | non, ruban visible et ×64 |
| `Guard_Z7`, `Guard_Z8` | vigile de la zone 6 | sans objet |

## Point 4, la rue (mesures de la place, Edit)
- Sol sans trou : zone 7 de x 1238,8 à 1503,8, zone 8 de 1503,8 à 1783,8, chaussée à la même hauteur (0,1), trottoirs à 0,4.
- Rien de solide en travers de la chaussée (|z| < 50) de x 1190 à 1783, sauf les fins que le code retire. Côtés fermés par `Z8R_Col_voisins_*` et les magasins.
- `MapEnd_Z7` rangé, `MapEnd_Z8` seul. **Le mur « NEW ZONE IN » est au bout de la zone 8, x 1783,6** ; il annonce la mise à jour suivante. Aucun autre `NextZoneWall`, même dans les aperçus.
- Aperçus `_PREVIEW_ZONES/Zone_7` et `Zone_8` rangés en jeu ; ceux de 9 à 12 restent, derrière le mur.
- Les deux magasins ont vitre, 40 éclats, rideau, porte, 10 emplacements, point du vigile, enseigne. Zone_8 : aucun script, 15 lumières.

## Point 5, les objets articulés (15 modèles : 12 de la zone 8, Chameau, ChatEgyptien, Cobra)
- **Conformes** : `Root` en `PrimaryPart`, invisible et seul ancré ; chaque pièce reliée à `Root` par des `Motor6D` ; aucune pièce oubliée, aucun nom R15, aucun doublon, aucun script ; `Animator` et `Animations/Boucle` avec un ID ; `ItemId` juste ; pieds au bas de `Root`.
- Pièces, `Root` compris : 6 à 11, sauf le Paon (14).
- Passage par `ItemJoints` : exposé, porté, tenu, flottement ; les autres copies sont entièrement ancrées (rayon, films, socle), donc immobiles sans erreur. Pas de nouvel endroit à brancher depuis `animaux-2312.md`.
- **Écarts pour Clément**
  1. **Taille** : plus grand côté de 5,0 à 10,5 studs. Les objets des zones 1 à 7 ne dépassent pas 6. BebeLicorne 10,5 ; BebeTigreBlanc 10,5 ; BebePanda 10,4 ; AxolotlDore 7,0. Sur un présentoir, le code les réduit à la place ; porté ou en main il n'y a pas de plafond, et un Mythique ou un Secret peut doubler avec le poids : 21 studs ou plus. Est-ce voulu ? Sinon, ramener les trois grands vers 6 studs.
  2. `CollisionFidelity` est `Default` sur toutes les pièces ; la règle est `Box`. Aucun effet de jeu (sans collision), un peu de mémoire.
  3. Paon : 7 plumes séparées, le plus lourd à dessiner sur téléphone.

## Point 6, un débutant peut-il recevoir un objet de zone 8 ? Non
| Source | Règle |
| --- | --- |
| Roue, temps de jeu, codes, quêtes, colline, semaine, fourgon | `BestHeistZone`, une zone au-dessus au plus ; en zone 1 ou 2 : jamais au-delà de la 3 |
| Jour 7 | Dragon Egg, objet fixe. `anyZone` (n'importe quelle zone) n'est appelé que si `DailyDragonEgg` est coupé : à corriger avant de le couper un jour |
| Pluie d'objets, camion | zones 1 à 6 seulement |
| Fortune Tower | zones 2 à 6 |
| DISCO, METEOR | caisse de la zone du joueur, même si l'événement tombe en zone 8 |
| Magasin vedette | choisi parmi les zones que les présents peuvent braquer ; deux colis, à voler soi-même |
Rien à corriger. Le seuil des annonces par revenu suit la dernière zone (règle du 22/12) : de 9,8 T à 97,7 T $/s au DEV.

## Preuves
- **Commit fusionné `d1417fe5`** : `zone7dev` 182, `zones8a12`, `armes812`, `zone7prep` 434, `zone7`, `animaux` : 6 succès, un à la fois, Validation OUI (reçu `20261223-154303-d1417fe5`).
- **Mutants de `zone7dev`** : 13 sur 13 rouges, dont le neuf (`tour` : la Fortune Tower aurait un second point). Joués avant la dernière retouche du banc, pas rejoués.
- **Avant la fusion, `b4b82138`** : 17 bancs, 16 succès (en plus : `l758`, `zone2easy`, `vigilesmagasin`, `tapisneufs`, `barrezone8`, `petitsmonde`, `fourgon1412`, `publicationpaires`, `abuseaction`, `etats`).
- **Un rouge attendu, pas corrigé (banc d'un autre lot) : `unlockv5`**, ligne 220 : le dernier tapis vendu au DEV est le 27, plus le 26. À remplacer par 19 + la dernière zone ouverte. Toujours rouge après la fusion.
- **Attentes** : ces bancs partent de toutes les zones coupées ; seule la section 3 bis de `zone7dev` lit le fichier et compte les zones allumées. Essayé avec `Zone9Dev` allumé : `zone7dev`, `zone7`, `zone7prep`, `zones8a12` verts sans retouche.
- **Typecheck** : 28 / 1, aucune différence avec `integration-2212`.

## Pas prouvé
Rendu, raccord des sols, lumière, animaux qui bougent en jeu, poursuite, téléphone.

## Fiche d'essai (4 min, seul, DEV publié avec ce code)
- **Préparer** (panneau Admin) : `GiveSpeed` 1T, puis 10T, 100T, 1000T (chaque don est limité à 10 fois la Speed du joueur) ; `GiveWeapon` FishBone ; `Teleport` 7.
- **Faire** : 1. marcher de la zone 7 à la zone 8, puis jusqu'au mur du fond. 2. Casser une vitrine, ouvrir un colis, rentrer avec l'animal. 3. L'exposer, le reprendre en main.
- **Observer** : aucun mur à la jonction, bandeau « Pet Shop », compte à rebours sur le mur du fond ; l'animal bouge porté, exposé et tenu.
- **Problème si** : bloqué vers x 1504, vigile nu, animal figé ou en morceaux, ou si gros qu'il cache l'écran (essayer `GiveItem` Z8_BebeLicorne).
- **Déjà vérifié auto** : tags, passage, fin de rue, prix, chances, tour en zone 6.
