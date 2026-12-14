# Figma → Roblox (prototype F1 de PLAN-001)

Génère un script Luau rejouable qui construit un écran à l'identique d'une maquette Figma validée. Les noms des calques Figma deviennent les noms des instances (jamais inventés). Aucun script dans l'UI.

## Lancer

1. **Lire Figma** : coller `figma_extract.js` dans `use_figma` (lecture seule, `skillNames: "figma-use"`), après avoir réglé `ROOT_ID` (cadre 844 ou 667) et `PRUNE` (pages cachées à ne pas lire). Retour limité à 64 Ko : le script s'arrête à 62 000 octets. Enregistrer le retour dans `data/<nom>.json`.
2. **Images** : pour chaque hash de `images`, récupérer le PNG brut (`figma.getImageByHash(h).getBytesAsync()`, en base64 par morceaux de 60 000 car.) dans `data/images/<8 premiers car. du hash>.png`. Renseigner `images_daily.json` (clé → `id` publié) ; sans ID, le script Luau l'affiche en tête.
3. **Convertir** : `python -I f2r_convert.py data/daily844.json --screen UI_Rewards_F2R --images images_daily.json --image-dir data/images --out ../f2r_ui015_daily.luau --calib calib.json --classes classes.json`
4. **Vérifier hors Studio** : `python -I f2r_render.py data/daily844.json --image-dir data/images --figma-png <export Figma>.png --out rendu.png --diff ecart.png` (pixels différents, boîtes décalées > 1 px) ; `python -I test_luau_stub.py ../f2r_ui015_daily.luau` (le script tourne avec de faux Instance : noms et nombre d'instances) ; `luau.exe` pour la syntaxe. `f2r_board.py` assemble la planche.
5. **Studio** : l'exécutant lance le script dans le LAB, en Edit, `DRY_RUN = true` d'abord. Il crée `UI_Rewards_F2R` (Enabled = false, StarterGui), sauvegarde l'ancien dans `ServerStorage/MapBackups/<date>_UI_F2R_Daily`, ne touche pas à `UI_Rewards`.

## Géré

Positions et tailles en Scale relatives au parent ; `UIAspectRatioConstraint` sur `Root` ; fonds pleins et dégradés linéaires (`UIGradient`, sens et arrêts recalés, transparence par arrêt) ; images (Stretch, Fit, Crop, Tile avec `TileSize`) ; `UIStroke` (cadres : FixedSize, Inner/Outer/Center ; textes : ScaledSize, Contextual) ; `UICorner` ; opacité cascadée ; calques cachés (`Visible = false`) ; rotation ; `TextLabel` en taille fixe (pas de TextScaled), police Montserrat/Luckiest Guy/Fredoka via `Font.new`, alignements, hauteur de ligne, majuscules ; ombres portées dures (frère `F2R_Shadow_<nom>`), ombres intérieures dures (liseré `F2R_Inner`), remplissages en plus (`F2R_Fill2`). Un cadre qui ne contient qu'un texte (`DayLabel`, `RewardName`, `ClaimLabel`…) devient **un seul TextLabel** du nom du cadre (nom du contrat), avec `UIPadding` pour le décalage du texte. Noms finissant par `Button` → `TextButton` (ou `--classes`). Chaque instance porte l'attribut `F2R` = id du calque Figma. Les nœuds `F2R_*` sont fabriqués par l'outil : le code du jeu ne les lit pas.

## Pas géré (avertissement affiché)

Ombres floues (rendues nettes), masques, miroirs, modes de fusion, dégradés radiaux/angulaires, espacement des lettres, texte à plusieurs styles (premier style seul), contours en pointillés, coins de rayons différents (moyenne), filtres d'image. Étoiles Figma → `sparkles_main.dds` teinté (approximation). **Tailles fixes (texte, contours) exactes seulement à 844 de large** : sur un autre écran, `UIAspectRatioConstraint` agrandit les cadres mais pas le texte ni les `UIStroke` en pixels ; l'option `--ref-width` ajuste les tailles fixes à un cadre de référence. Le rendu PIL utilise Arial Black/Impact faute de Montserrat/Luckiest Guy : le texte n'y est pas comparable au pixel (l'écart est donné avec et sans les boîtes de texte).

## Constantes de calibrage (`calib.json`, valeurs par défaut non mesurées)

| Constante | Défaut | Sens | Mesure (une fois, dans Studio) |
| --- | --- | --- | --- |
| `text_k` | 1,0 | TextSize = taille Figma × `text_k` (entier) | TextLabel Montserrat Heavy TextSize 40 : comparer sa hauteur de capitale à Figma 40 px |
| `line_natural` | 1,2 | LineHeight = hauteur de ligne Figma / `line_natural` | texte sur 2 lignes : écart des lignes Roblox / TextSize |
| `text_stroke_k` | 1,0 | épaisseur UIStroke de texte = contour Figma / corps × `text_stroke_k` | contour 2 px sur 20 px : comparer l'épaisseur visible |
| `frame_stroke_k` | 1,0 | épaisseur UIStroke de cadre (px) | cadre avec contour 4 px Inner : comparer |
| `corner_k` | 1,0 | UICorner = rayon / plus petit côté × `corner_k` | cadre 100 × 50, rayon 10 : comparer |

Mesurer : poser un cadre d'essai de chaque sorte dans le LAB à 844 × 390, capturer, comparer à l'export Figma, corriger la constante, relancer la conversion.
