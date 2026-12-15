# Figma → Roblox (prototype F1 de PLAN-001)

Génère un script Luau rejouable qui construit un écran à l'identique d'une maquette Figma validée. Les noms des calques Figma deviennent les noms des instances (jamais inventés). Aucun script dans l'UI.

## Lancer

1. **Lire Figma** : coller `figma_extract.js` dans `use_figma` (lecture seule, `skillNames: "figma-use"`), après avoir réglé `ROOT_ID` (cadre 844 ou 667) et `PRUNE` (pages cachées à ne pas lire). Retour limité à 64 Ko : le script s'arrête à 62 000 octets. Enregistrer le retour dans `data/<nom>.json`.
2. **Images** : pour chaque hash de `images`, récupérer le PNG brut (`figma.getImageByHash(h).getBytesAsync()`, en base64 par morceaux de 60 000 car.) dans `data/images/<8 premiers car. du hash>.png`. Renseigner `images_daily.json` : clé → `id` = ID d'**image** (celui qui charge dans un ImageLabel) ou `decal` = ID de Decal publié par `publier_f2r_images.ps1` (le script Luau lit alors la Texture du Decal par `InsertService:LoadAsset` au lancement et imprime l'ID d'image). Un ID de Decal mis dans `id` ne charge pas. Sans ID, le script Luau l'affiche en tête.
3. **Convertir** : `python -I f2r_convert.py data/daily844.json --screen UI_Rewards_F2R --images images_daily.json --image-dir data/images --out ../f2r_ui015_daily.luau --calib calib.json --classes classes.json --anims anims.json`
4. **Vérifier hors Studio** : `python -I f2r_render.py data/daily844.json --image-dir data/images --figma-png <export Figma>.png --out rendu.png --diff ecart.png` (pixels différents, boîtes décalées > 1 px) ; `python -I test_luau_stub.py ../f2r_ui015_daily.luau` (le script tourne avec de faux Instance : noms et nombre d'instances) ; `luau.exe` pour la syntaxe. `f2r_board.py` assemble la planche.
5. **Studio** : l'exécutant lance le script dans le LAB, en Edit, `DRY_RUN = true` d'abord. Il crée `UI_Rewards_F2R` (Enabled = false, StarterGui), sauvegarde l'ancien dans `ServerStorage/MapBackups/<date>_UI_F2R_Daily`, ne touche pas à `UI_Rewards`.

## Géré

Positions et tailles en Scale relatives au parent ; `UIAspectRatioConstraint` sur `Root` ; fonds pleins et dégradés linéaires (`UIGradient`, sens et arrêts recalés, transparence par arrêt) ; images (Stretch, Fit, Crop, Tile avec `TileSize`) ; `UIStroke` (cadres : FixedSize, Inner/Outer/Center ; textes : ScaledSize, Contextual) ; `UICorner` ; opacité cascadée ; calques cachés (`Visible = false`) ; rotation ; `TextLabel` en taille fixe (pas de TextScaled), police Montserrat/Luckiest Guy/Fredoka via `Font.new`, alignements, hauteur de ligne, majuscules ; ombres portées dures (frère `F2R_Shadow_<nom>`), ombres intérieures dures (liseré `F2R_Inner`), remplissages en plus (`F2R_Fill2`). Un cadre qui ne contient qu'un texte (`DayLabel`, `RewardName`, `ClaimLabel`…) devient **un seul TextLabel** du nom du cadre (nom du contrat), avec `UIPadding` pour le décalage du texte. Noms finissant par `Button` → `TextButton` (ou `--classes`). Chaque instance porte l'attribut `F2R` = id du calque Figma. Les nœuds `F2R_*` sont fabriqués par l'outil : le code du jeu ne les lit pas.

## Tailles qui suivent l'écran (14/12, retour de Clément : « les textes ne suivent pas la taille de l'écran »)

Réglage `scaled` de `calib.json` (1 par défaut ; 0 = anciennes tailles en pixels, exactes seulement à 844 de large). Comme la fenêtre Trail Shop (`UI_AuraShop`) :
- **Texte** en `TextScaled` + `TextWrapped` : Roblox prend le corps qui remplit la hauteur de la boîte. La boîte de chaque texte est donc ramenée à *lignes × interligne de Figma* (lignes comptées avec les vraies polices, retours de Figma gardés), en gardant son ancrage (haut, centre, bas) ; un cadre sans dessin qui entoure le texte s'agrandit au besoin. Le corps dessiné égale le corps de Figma à 844 ; il grandit avec la fenêtre (`Root` à rapport fixe) ; plafond de 100 de TextSize chez Roblox. Contour de texte en `ScaledSize` (déjà). **Mesuré en Studio (lot 21)** : `TextScaled` choisit le `TextSize` d'après (hauteur de la boîte / lignes), sans tenir compte de `LineHeight`, puis Roblox dessine un corps de `TextSize` × (`roblox_em` / ligne de la police) : 0,863 en Montserrat, 1,055 en Luckiest Guy. La boîte vaut donc lignes × corps de Figma × (ligne de la police / `roblox_em`) ; `scaled_k` (1,0) n'est plus qu'un réglage fin. Avant ce calcul : Montserrat en interligne 100 % sortait 12 % trop étroit, en interligne automatique à la bonne taille, Luckiest Guy 2 à 6 % trop grand.
- **Étoiles** (`STAR` de Figma) : image `etoile4.png` (étoile à 4 branches, liseré jaune), sans contour de cadre (il dessinait un carré jaune) ; à publier avec `publier_f2r_images.ps1`.
- **Cadre qui coupe** : un calque de recouvrement à contour extérieur (ex. `Today`) sort de son cadre, posé juste après, nommé `<calque>_<cadre>` (`Today_Day3`).
- **Contours de cadres** en `ScaledSize`, `Thickness` = épaisseur Figma / largeur de l'élément (mesuré sur `UI_AuraShop` : `Root` 0,006 pour 4 px sur 717 px, croix 0,055 pour 3 px sur 53 px). Tout cadre à coins arrondis garde un contour `Round`.
- Rendu hors Studio à toute taille : `f2r_render.py ... --screen 667 317` (échelle de la fenêtre = min(L / 844, H / 390)), `--crop X0 Y0 X1 Y1 --zoom 3` pour le zoom x3 du vault.

## Animations (attributs, jamais de script)

`anims.json` : règles (nom du calque, ancêtre facultatif) → attributs posés sur l'instance, lus par `UiAttrFx` / `FramewispFx` du code de Cantin : `FigmaSpin` + `SpinSpeed` (rotation), `Gleam = "Loop"` (reflet), `Idle = "Wiggle"` (balancement) ; `UIAnim = "Twinkle"` + `UIAnimPeriod` est la seule demande nouvelle. Aperçu en Edit : `tools/clement/f2r_apercu_animations.luau`. Texte de liaison pour Cantin : PLAN-001.md.

## Pas géré (avertissement affiché)

Ombres floues (rendues nettes), masques, miroirs, modes de fusion, dégradés radiaux/angulaires, espacement des lettres (aucun dans le Daily), texte à plusieurs styles (premier style seul), contours en pointillés, coins de rayons différents (moyenne), filtres d'image. Étoiles Figma → `sparkles_main.dds` teinté (approximation). **Tailles fixes (texte, contours) exactes seulement à 844 de large** : sur un autre écran, `UIAspectRatioConstraint` agrandit les cadres mais pas le texte ni les `UIStroke` en pixels ; l'option `--ref-width` ajuste les tailles fixes à un cadre de référence. Le rendu PIL utilise Arial Black/Impact faute de Montserrat/Luckiest Guy : le texte n'y est pas comparable au pixel (l'écart est donné avec et sans les boîtes de texte).

## Constantes de calibrage (`calib.json`, texte mesuré le 14/12 sur la capture du Daily 844 ; contours et coins gardés à 1,0)

| Constante | Défaut | Sens | Mesure (une fois, dans Studio) |
| --- | --- | --- | --- |
| `roblox_em` | 1,053 | **mesuré le 14/12** : Roblox dessine un corps de TextSize × `roblox_em` / (ascendante + descendante de la police), pas TextSize. Montserrat (1,219) : 0,86 ; Luckiest Guy (1,0) : 1,05. Le convertisseur calcule donc TextSize = corps Figma × (asc. + desc.) / `roblox_em` (Day N : 14 → 16) | largeur d'un texte Roblox / Figma (Day 7, Legendary Item, CLAIM, REWARDS) |
| `scaled`, `scaled_k`, `scaled_margin` | 1, 1,0, 1,0 | voir « Tailles qui suivent l'écran » : `scaled_k` à mesurer (TextScaled) | un texte TextScaled de hauteur connue |
| `text_k` | 1,0 | réglage fin en plus (aucun) | — |
| `line_natural` | 1,0 | **mesuré** : Roblox écarte les lignes de LineHeight × corps dessiné ; LineHeight = hauteur de ligne Figma / corps dessiné (≈ 1,0 pour 100 %) | texte sur 2 lignes : écart des lignes |
| `text_stroke_k` | 1,0 | épaisseur UIStroke de texte = contour Figma / corps × `text_stroke_k` | contour 2 px sur 20 px : comparer l'épaisseur visible |
| `frame_stroke_k` | 1,0 | épaisseur UIStroke de cadre (px) | cadre avec contour 4 px Inner : comparer |
| `corner_k` | 1,0 | UICorner = rayon / plus petit côté × `corner_k` | cadre 100 × 50, rayon 10 : comparer |

Mesurer : poser un cadre d'essai de chaque sorte dans le LAB à 844 × 390, capturer, comparer à l'export Figma, corriger la constante, relancer la conversion.

## Texte minimal sur petit téléphone (14/12)

Un texte TextScaled reçoit un `UITextSizeConstraint` (`MinTextSize` = 11 x police / `roblox_em`, soit 11 px dessinés) quand son corps tombe sous 11 px à 667 x 317 (`SMALL_SCALE` 0,79 dans `f2r_plan.py`) **et** que le texte agrandi tient sur le même nombre de lignes dans 90 % (`FIT_MARGIN`) de sa boîte rétrécie. Sinon il reste proportionnel et l'outil le signale (« texte sous 11 px à 667 x 317 »). Le rendu (`f2r_render.py`) applique le même plancher. Sortie d'un seul écran avec les deux pages : le Playtime sort dans `f2r_ui015_playtime.luau` (extraction avec `PRUNE = ["DailyPage","GiftPage"]`), le Daily dans `f2r_ui015_daily.luau`.

## Règles de Clément et contrôles automatiques (14/12)

Relire `REGLES_CLEMENT.md` avant chaque écran. Le convertisseur applique lui-même `f2r_checks.py` à chaque génération et affiche « CONTRÔLES AUTOMATIQUES » : erreur (code de sortie 3) pour un ID de Decal dans un ImageLabel ou un `ScreenInsets` autre que `None` ; alertes pour un texte sous 11 px à 667 x 317, une image sans ID (le script `_pret` pose ensuite les Decal publiés), un nom obligatoire du contrat absent (`src/shared/Contract/UI.luau` lu sur origin/main, chemins littéraux seulement), un contour ou un texte coupé par un parent `ClipsDescendants`, un contour Miter sur un cadre rond. `--strict` fait aussi échouer sur les alertes.

## Contraintes Figma (14/12)
Les enfants directs de l'écran gardent leurs contraintes : `MAX` = collé au bord (AnchorPoint 1, Position Scale 1 + Offset = distance au bord en px), `CENTER` = centré en Scale, `MIN` (défaut) = comme avant. Les autres (`SCALE`, `LEFT_RIGHT`) sont traités comme `MIN` avec une alerte. Le `Root` garde son centrage par AspectRatio.
- Extraction : `figma_extract.js` lit maintenant `constraints` (clés `ch`, `cv`, seulement si elles ne sont pas `MIN`). L'extracteur stocké dans le fichier Figma n'est pas modifié : l'appel le corrige à la volée, sans écrire dans Figma :
  `const src = figma.root.getSharedPluginData("f2r_tool","ex"); const a = '  if (n.visible === false) o.hidden = true;\n'; const patched = src.replace(a, a + '  if (n.constraints) { if (n.constraints.horizontal !== "MIN") o.ch = n.constraints.horizontal; if (n.constraints.vertical !== "MIN") o.cv = n.constraints.vertical; }\n'); const fn = new AF("ROOT_ID","PRUNE", patched);`
- Plan : `f2r_plan.convert` pose `cons` sur les enfants directs (ombres et cadres remontés compris). Rendu : `f2r_convert.spec`.
- Vérifié : admin, feedback et odds régénérés = identiques au texte près (aucun écran sans contrainte ne bouge).
