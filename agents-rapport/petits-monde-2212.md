# Petits points du monde (22/12, lot `petits-monde`)

Base : `integration-2212` à `e163f6cf`. Commits : `38f54596`, `363c0a8c`, `72066039`, `8efcc56e`, puis ce rapport. Rien poussé, rien écrit dans
Studio, aucun Play. **Aucune valeur existante ne change.** Statut : `Codé`, `Vérifié auto` (détail plus bas).

## Ce que le joueur verra

1. **Pluie d'objets (L-186)** : elle tombe dans les six zones. Avant, seulement en zone 1 : contrairement à la fiche, une pièce
   `Street` existe encore, mais une seule (`Map/Zone_1/Sol_Greybox/Ground/Street`), donc rien en zones 2 à 6. Une zone sans
   `Street` prend le sol entre ses deux magasins (`ItemRainService.luau:330`), à plat, sans toit au-dessus (`:254`) ni mur à côté
   (`:286`). Sans aucun point libre, le lancement est refusé avec « ITEM RAIN can't start: no free ground found in the street. »
   au lieu d'être annoncé (`:665`). La pluie n'est à aucun horaire : le lancement d'admin est la seule entrée.
2. **Contours (L-443)** : dans sa boutique, plus de contour sur les portes de boutique (vitre comprise), les comptoirs, la roue, le
   cadeau et les vendeurs du hub ; son tapis et ses objets exposés gardent le leur (`OutlineController.luau:155` et `:692`). Tout
   revient en sortant. Dehors, sa porte garde son contour : L-443 dit aussi « jamais sur sa propre vitre », mais la vitre est dans
   le modèle de la porte ; la séparer est un choix à part, non fait.
3. **Vent (L-322 b), DEV seulement** : arbres, buissons et fleurs du hub balancent, à 60 studs de la caméra au plus, 400 pièces au
   plus, les plus proches d'abord. Rien sur écran tactile ni en qualité basse (`WindSwayController.luau`).

Pour nous, dans la sortie de Studio :

4. **Zones préparées (L-785)** : une ligne par zone, « zone 9 préparée, pas encore allumée : X objet(s) et Y icône(s) », sans rouge
   (`ContractChecker.luau:1118`, `:1146`). Un objet inconnu reste rouge. Zone 7 : comparée à la liste de `Config/Items`, donc une faute
   de frappe reste rouge. Zones 8 à 12, sans liste : **tout nom `Z8_` à `Z12_` est accepté**, une faute n'y est pas vue. Le rouge du
   jour vient de la zone 9 (8 objets, 8 icônes posés) ; la zone 7 était déjà réglée par `20ded6cb`.
5. **Template dans un Template (L-483, L-519)** : plus un doublon ; deux côte à côte le restent (`:1375`).
6. **Fortune Vault (L-796 point 7)** : `WindowFractured` et `BreaksAway` facultatifs au contrat (`Models.luau:720`, `:735`).

## Interrupteurs (fin de `Config/Features`)

| Nom | X / XDev | Coupé |
| --- | --- | --- |
| `ItemRainGround` | true / true | comme avant (passe coupée du banc) |
| `OutlineOwnShopOff` | true / true | comme avant (passe coupée du banc) |
| `WindSway` | false / true | rien ne bouge, rien n'est suivi |

Les points 4 à 6 n'ont pas d'interrupteur : contrôle de contrat, sans effet sur le jeu.

## Preuves

- **Banc neuf `tools/ironix/bancs/petitsmonde-banc`** : 124 vérifications, 0 échec. Sur la base : 27 échecs (pluie 9, contours 7, contrat 10, et le
  vent absent). 14 mutants, au moins un par correctif, tous attrapés.
- **Pluie dans la vraie place** (Edit, lecture seule ; copie de l'algorithme de `38f54596`, pas le service lui-même) : 1 500 tirages par zone.
  Points valables, zones 1 à 6 : 1497, 1478, 1495, 1500, 1351, 1499. Aucun dans un magasin, sol entre 0,00 et 0,18.
- **Bancs voisins** : aucun nouvel échec par rapport à `e163f6cf`, un seul banc à la fois.
  - Verts : a39, a436, l748, perf3, zone7, zone7prep, colline. a429 : sauté (0 vérification).
  - Déjà rouges sur la base, mêmes nombres d'échecs : a188 (6), a42 (2), a123 (7), lotl1612 (1), l796v3 (2, arrêté : `FortuneVaultBreak`
    absent de `Features`).
  - **a446, a451 et a473 (contours) s'arrêtent déjà sur la base** (« ShelfOpenState absent de Shared ») : ils ne protègent plus
    `OutlineController`. Seul le banc neuf couvre les contours ici ; ces trois bancs sont à réparer.
  - a188 avait d'abord 6 échecs de plus avec mon premier code (volume invisible au-dessus de la rue) : corrigé par `8efcc56e`, puis a188,
    perf3 et colline relancés ; les autres datent de `72066039` (seul `ItemRainService` a changé depuis).
- **Typecheck A/B** : 28 / 1 des deux côtés, aucune différence, « require inconnus : 0 » (`e163f6cf` contre `8efcc56e`).

### Coût du vent

- Relevé dans la place : 389 modèles, 793 parties `Sway_*`, 6 067 pièces ; le banc rejoue ces positions et ces nombres.
- Animées ensemble : 261 pièces au Spawn, 376 au pire point. Au plus 400 pièces et 30 poses par seconde.
- Calcul des 400 poses, dans Studio sur le PC de Cantin, sans toucher de pièce : 0,14 ms par pose, soit **environ 0,07 ms par image** à 60
  images par seconde. Dans le banc (faux `CFrame`, plus lent) : 0,7 à 1,4 ms par image, sans valeur pour le jeu.
- **Pas mesuré** : le déplacement lui-même (`BulkMoveTo`) et le rendu, qui demandent un Play. Le calcul seul ne justifie pas de
  l'éteindre ; la PROD reste à false tant que le vrai coût n'est pas vu (étiquette « WindSway » du MicroProfiler, `GetStats()`).

## Valeurs V0

- `Config/ItemRain` : `GroundTolerance` 1,5 stud ; `DecorHeight` 1 ; `SideHeight` 1,5 ; texte `Messages.NoGround`.
- `ItemRainService` : `GROUND_STEPS` 16, `GROUND_NORMAL` 0,9, `START_TRIES` 5. `ContractChecker` : `LAST_PREPARED_ZONE` 12.
- `WindSwayController` (en tête du fichier : je n'avais pas de `Config` à moi pour le vent) : portée 60 studs, 400 pièces, 30 poses
  par seconde, tri toutes les 0,5 s, reprise 20 s après une baisse, angle au plus 15 degrés, fondu de 15 studs. Le mouvement (période 3 s,
  rafales, 6 degrés au plus) reprend `GardenVFX.lua` de Clément.

## Lignes à poser par le chef

- `src/shared/Contract/Tags.luau:84` : remplacer `(facultatif ; pas encore lu par le code, L-322)` par `(facultatif ; lu par WindSwayController, L-322)`,
  et à la ligne 82 retirer « Pas encore lu par le code : […] reste à coder (L-322 (b)) ».
- `src/shared/Contract/Attributes.luau`, table `Read`, « Map et modèles » :
  `{ Name = "SwayAngle", On = "modèle WindSway du hub (degrés, L-322)", By = "WindSwayController" },`
- `run-all-bancs.finale.sh`, fin de `BANCS` : `"petitsmonde:$REPO/tools/ironix/bancs/petitsmonde-banc/run.sh:$REPO"` (environ 2 min 30).
- `Config/LiveEvents`, `Config/Items` : rien à ajouter. Quand la zone 9 entre au code, sa liste va dans `Items.OtherAssets` et le contrôle
  devient strict pour elle.
- Liaison : L-483 et L-519 (ligne Ironix) à fermer ; L-186, L-785, L-796 point 7, L-443 et L-322 (b) : réponse à écrire.

## Ce qui manque chez Clément

Rien d'indispensable. Une pièce `Street` posée dans une zone reste prioritaire sur le calcul.

## Risque, et ce que seul un humain peut juger

- Risque faible : visuel, et un événement d'admin. Pire cas de la pluie : un objet posé à un endroit gênant.
- En jouant (avis, pas de fiche) : le vent plaît-il, et le jeu reste-t-il fluide au milieu du jardin ? L'arrêt des contours à l'entrée de sa boutique
  se voit-il trop ?
