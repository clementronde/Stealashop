# Caméra, barres, flashs et secousses de l'ouverture (VFX-005, essai 4) : ce qui manque dans le jeu

Fiche du chef VFX pour Cantin, 11/12. Elle complète `docs/claude/vfx/revelation-VFX-005.md` (L-706), qui ne parlait que des 9 effets `FX_Unbox_*`, de la croissance et du texte. Ici : tout ce que Clément a vu dans l'essai 4 (LAB v332, validé le 10/12) et qui ne vient pas de ces 9 effets.

**Les mots de Clément (11/12, après avoir joué la PROD)** : « L'animation d'ouverture du colis, avec les éclairs, et la caméra qui tourne. » Ce n'est pas ce qu'il a vu. Vidéo de référence : `StealAShop-Art/References/VFX/Apercus/2026-12-10_ouverture_v5/essai4/v5_essai4.mp4` (14,5 s, 24 images par seconde). Scripts du LAB : `tools/clement/ouverture_lab_v4.luau` (caméra l. 905-965, barres l. 716 et 1601, flashs l. 739, secousses l. 752, assombrissement l. 1240, halos d'écran l. 1402-1431), `ouverture_v5_sequence.luau`, `ouverture_v5_ressort.luau`.

## 1. Ce qui se voit dans l'essai 4, et où c'est dans le jeu

Lu dans `RevealController.luau`, `Reveal/Unbox.luau`, `Reveal/RevealGrow.luau`, `Reveal/GrowPlan.luau`, `Config/Unbox.luau` et `Config/Reveal.luau` de `origin/main` du 11/12 (lecture seule).

| # | Ce qu'on voit dans l'essai 4 | Dans le jeu aujourd'hui |
| --- | --- | --- |
| 1 | **Rapprochement** : plan large du jeu, puis la caméra descend et s'approche en 1,1 s, cachée sous un grand halo blanc (cut serré quand le halo tombe) | **Manque.** La caméra de l'ouverture est fixe, côté allée (Distance 11, Height 4,5, LookHeight 2, fondu d'entrée 0,6 s). Pas de rapprochement |
| 2 | **Caméra qui tourne** autour de l'objet : environ 260° en 13 s (15 → 25 → 22 → 13 °/s), élévation 14° puis 26° | **Manque.** Aucune orbite. À la révélation la caméra du repli est devant l'objet, côté allée, fixe (`Reveal.Camera`, Distance 7 × taille) |
| 3 | **Taille de l'objet à l'écran** : 7 % de la hauteur, puis 20 à 27 % à la fin, avec une pulsation de caméra à chaque étape du poids | **Diffère.** La caméra du jeu suit la taille de l'objet (7 × taille) : l'objet garde la même taille à l'écran. Rien ne « grossit » à l'image |
| 4 | **Croissance par rafales** : la taille suit le compteur, une montée de 0,45 s à chaque étape puis un palier | **Diffère.** `updateItem` fait une croissance continue (`Logic.growScale`, easeInOut). Le compteur monte par étapes (`GrowPlan`), pas la taille |
| 5 | **Barres noires** (8,2 % en haut, 8,5 % en bas), qui s'épaississent aux coups et se penchent de ±0,35 à 0,7° | **Manque** |
| 6 | **Flashs plein écran teintés**, 10 dans la séquence (opacité 0,12 à 0,5, montée en une image) | **Manque.** Il reste le zoom de champ de vision + `UI_Unbox.EdgeGlow` + `RarityVeil` (voile à l'éclatement) |
| 7 | **Secousses** de l'image (7), décalage de 2 à 5 % de la hauteur d'écran, 0,18 à 0,28 s | **Manque** (le jeu a la secousse de `GlassThrowController`, pas ici) |
| 8 | **Assombrissement** de la scène (44 % → 38 → 40 → 35 %), l'objet reste éclairé | **Manque** |
| 9 | **Halo d'écran** : grand halo blanc à l'éclatement (opacité 0,9) et halo or sur l'objet après COLOSSAL! | **Manque** (le voile de rareté est un autre effet, de la couleur de la rareté) |
| 10 | **Éclairs** : petits éclairs autour de l'objet à chaque frappe (2 à 5), teintés | **Branchés** (voir § 5), à confirmer visibles en Play |
| 11 | **Onde au sol** | **Branchée** (`Onde` dans les `FX_Unbox_*`) |
| 12 | Anneaux qui tournent (`AnneauTour`, `AnneauH`), éclairs d'écran (`Eclair_1` à `6`) | **Coupés dans l'essai 4** (refus du 09/12). Ne pas faire |
| 13 | Le texte de la pile tremble en sinus à 8 Hz, ±6 puis ±14 px sur 812, de 11,87 s à la fin | **Écart non tranché** : le LAB le fait, `revelation-VFX-005.md` dit « le texte ne vibre pas » (c'était pour les paliers). Pas transmis. À trancher avec Clément (§ 7) |

Hors caméra, pour mémoire : les teintes de l'objet aux frappes et le remplissage clair qui s'efface (`TEINTES`, `FIN_REMPLISSAGE` dans le LAB) n'ont pas d'équivalent non plus. À voir après la caméra.

## 2. Les moments du jeu où ça se joue

Règle : tout est accroché à un moment existant, jamais à un temps en secondes seul. Les durées en secondes sont celles de l'essai 4, pour le ressenti.

| Moment du jeu | Dans l'essai 4 (temps du LAB) |
| --- | --- |
| Plan large (Intro, Swell : le colis qui s'excite) | 4,10 à 4,55 |
| `Burst` (le colis éclate) | 4,30 |
| Fin du rapprochement, début de `Roll` / `Silhouettes` (le plan serré) | 5,667 |
| `Odds` : la cote « 1 IN N » apparaît | 6,267 |
| Montée de rareté (`Tier`, avec `FX_Unbox_TierColumn`) | 7,333 (Épique) |
| `Reveal` (Overexpose puis révélation) | 8,467 |
| `Grow` : étapes du poids (événements `Flash`, `Step`, `Milestone`, `Side`, `Accent` de `GrowPlan.events`) | 9,80 à 15,27 |
| `Top` (classe de taille, COLOSSAL!) | 15,90 |
| Texte et cote qui s'effacent | 17,31 |
| Fin (`Land`) : les barres sortent (0,57 s) et la caméra est rendue | 18,03 à 18,60 |

Le jeu a un `Grow` de 2,6 / 3,5 / 5,2 s (`RevealVfx.GrowWindow`), l'essai 4 a 6,1 s : les vitesses sont donc données en degrés par seconde et par phase, pas en angle total.

## 3. Ce qui manque, élément par élément

Tout concerne **l'ouvreur seul** : un spectateur garde sa caméra (règle de `Config/Reveal.SpectatorMaxDistance`) et ne voit ni barres, ni flash, ni secousse.

### C1. Caméra : rapprochement et orbite

**Quand.**
1. Rapprochement : commence 0,25 s après `Burst`, dure 1,1 s (Cubic InOut), et finit au plus tard au début de `Roll` / `Silhouettes`. Si `Roll` arrive plus tôt, raccourcir. Le cap (l'azimut) de la caméra de départ est gardé : l'orbite s'ajoute à ce cap.
2. Orbite : du début de `Roll` à `Land`, dans le sens inverse des aiguilles d'une montre vu de dessus (position de la caméra = centre + (sin az · cos él, sin él, cos az · cos él) × distance, az qui augmente).
3. Élévation : 14° au début de `Roll`, monte à 26° (Sine InOut) de la 1re étape du poids jusqu'à `Top`.

**Valeurs (V0 de l'essai 4).**
- Vitesse d'orbite, rampes linéaires : `Roll` 15 → 25 °/s ; de `Reveal` à `Top` 25 → 22 °/s (22 °/s tenus) ; à `Top`, 22 → 13 °/s en 0,55 s, puis 13 °/s jusqu'à `Land`. Total de l'essai 4 : environ 260° (moyenne 20 °/s).
- **Distance = H / (2 · tan(FOV/2) · h)**, avec H la hauteur montrée de l'objet (studs) et h sa hauteur à l'écran (fraction de la hauteur). Pour FOV 70 : distance = 0,714 · H / h. Le champ de vision n'est pas touché par la caméra du LAB (70 constant).
- **h(t)** (hauteur de l'objet à l'écran) :

  | Moment | h |
  | --- | --- |
  | Début de `Roll` (plan serré) | 0,098 |
  | `Odds` | 0,088 |
  | fin de `Roll` | 0,070 |
  | `Reveal` | 0,068 |
  | creux du pop, de `Reveal` + 0,13 à + 0,30 s | 0,048 |
  | `Reveal` + 0,70 s | 0,084 |
  | `Reveal` + 1,30 s | 0,096 |
  | niveau de repos avant chaque étape (étapes 1 à 6) | 0,103 · 0,133 · 0,161 · 0,180 · 0,201 · 0,212 |
  | pic à chaque étape, + 0,27 s après son début | 1,18 à 1,29 × le repos d'avant (0,126 · 0,157 · 0,192 · 0,222 · 0,254 · 0,272) |
  | `Top` | 0,24 un instant, puis 0,203 en 0,37 s |
  | de `Top` + 0,8 s à `Land` − 0,3 s | 0,200 |
  | `Land` | 0,168 en 0,3 s |

  La pulsation de caméra à chaque étape (pic puis retour en 0,6 s) est ce qui donne le « ressort » vu à l'écran. Le ressort de l'objet (largeur, `RevealGrow.Pose`) reste tel quel.
- **Visée au-dessus de l'objet** (pour laisser la place au texte au-dessus) : le point visé est au-dessus du centre de l'objet de d × tan(FOV/2) × 2 × a, avec a = 0 au début de `Roll`, 0,075 à `Odds` (Sine Out, 0,6 s), 0,117 à `Odds` + 0,78 s (Sine InOut), puis 0,14 (linéaire, de `Reveal` + 0,73 s à `Reveal` + 1,73 s). L'objet est alors à 57, 62 puis 64 % de la hauteur en partant du haut.
- Position de l'objet pendant l'orbite : l'objet tourne aussi sur lui-même à 30 °/s dès 0,73 s après `Reveal`, avec une inclinaison de ±3° (période 1,25 s). C'est déjà proche de `Reveal.Fallback.Spin` : à régler à l'œil.

**Code à toucher (Cantin).** Un calque « cinéma » appliqué dans `updateCamera` de `RevealController`, juste avant `camera.CFrame = result`, après le calcul de `target`. Garder `Unbox.Clear` à chaque image (rayon et sphère `CAM.Room`) : l'orbite traverse des rayons et des murs. En magasin étroit, borner le balayage cumulé à ±70° (V0, `OrbitMaxDeg`) tant que `Clear` rapproche la caméra de plus de 30 % ; à l'air libre, pas de borne. Après `Explode` d'un Colossal (caméra `FarBack` / `FarUp`), garder cette caméra et n'ajouter que l'orbite lente 13 °/s, ou rien : à tester.

**Taille de l'objet par rafales (C1 bis, diffère).** Pour que h(t) donne l'effet vu, la taille montrée suit le poids montré : `échelle = payload.Scale × DisplayScaleAt(kg montré) / DisplayScaleAt(kg final)` (`GrowPlan.value` donne le poids montré). Sans cela, la caméra qui s'approche ne fait que changer le cadrage d'un objet qui grandit en continu. À décider par Cantin : cela change `updateItem` (`RevealController`), pas la caméra.

### C2. Barres noires

**Quand.** Présentes dès la 1re image de la séquence dans le LAB (la vidéo commence avec). V0 : elles entrent à `Burst`, en glissant depuis le bord en 0,25 s (Quad Out) ; l'entrée n'a pas été montrée à Clément. Elles sortent en 0,57 s (Quad Out) et finissent à `Land`, au moment où la caméra est rendue (dans le LAB : 0,72 s après la disparition du texte).

**Valeurs.**
- Haut 8,2 % et bas 8,5 % de la hauteur d'écran, noires pleines, 1,2 × la largeur de l'écran pour que le roulis ne montre pas leurs bouts.
- Aux coups, elles s'épaississent (visible : la moitié de la valeur) : `Tier` + 1,1 point en 0,4 s ; `Reveal` + 1,9 en 0,6 ; étape `Flash` + 1,0 à 1,1 en 0,33 ; `Top` + 1,6 en 0,6 (Quad Out ; points de la hauteur d'écran).
- Roulis des barres seules (jamais la caméra) : voir C4.

**Assets.** Rien dans les Assets. Éléments facultatifs proposés dans `UI_Unbox` (écran déjà gardé visible pendant la révélation par `Reveal.KeepScreens`) : `BarTop` et `BarBottom` (Frame noirs, `Active` faux). Absents : le code les crée (V0), comme `BB_UnboxOdds`.

### C3. Flashs plein écran teintés

**Comment.** Un Frame plein écran dans `UI_Unbox` (nom proposé `Flash`, facultatif ; absent : créé par le code). Il apparaît en une image à l'opacité du tableau, tient 0,04 s (0,08 s à `Top`), puis redescend en Quad Out sur « descente ». Couleur : la teinte du tableau mêlée à 50 % de blanc (sans cela, un filtre jaune couvre l'image).

| Moment | Opacité | Teinte | Descente |
| --- | --- | --- | --- |
| `Burst` | 0,15 | F4FFE1 | 0,6 s |
| `Tier` (Épique) | 0,36 | couleur de la rareté (Épique : C9A6FF) | 0,20 s |
| `Reveal` | 0,50 | FFD75A | 0,35 s |
| `Flash` du poids (étapes impaires et chaque `Milestone`) | 0,28 à 0,30 | le milieu de la couleur de la ligne du poids (`WeightColors[..].Mid`) | 0,17 à 0,18 s |
| `Side` | 0,12 | F38270 | 0,22 s |
| `Accent` | 0,14 | F874D1 | 0,30 s |
| `Top` | 0,42 | FFE36A | 0,45 s |

Pour les rarétés autres qu'Épique, l'opacité de `Tier` vaut 0,36 (V0). Le texte de `BB_Reveal` est dans le monde : un flash d'écran le couvre un instant. C'est voulu (les flashs de l'essai 4 faisaient pareil) ; garder l'opacité sous 0,5.

### C4. Secousses

**Comment.** Un décalage de la caméra en parallèle (position et visée bougent ensemble : aucune rotation de la caméra). L'image saute de gauche à droite et de haut en bas en carré à **12 Hz** (le signe change toutes les 1/12 s), avec une amplitude qui décroît en ligne droite à zéro (facteur 1 − u). Le décalage vertical vaut `amp` ; l'horizontal, la moitié.

| Moment | Durée | Amplitude (px à 812 de haut, soit en fraction de la hauteur d'écran) | Roulis des barres |
| --- | --- | --- | --- |
| `Tier` | 0,25 s | 34 px (0,042) | ±0,6° |
| `Reveal` | 0,28 s | 42 px (0,052) | ±0,7° |
| étape `Flash` | 0,18 s | 18 px (0,022) | ±0,35° |
| `Top` | 0,28 s | 36 px (0,044) | ±0,7° |

Le roulis passe **seulement dans les barres** (l'image ne tourne pas). Le même modèle de secousse existe déjà dans `GlassThrowController` (`applyShake`) ; ici l'onde est un carré à 12 Hz, pas du bruit.

### C5. Assombrissement (le moins prioritaire)

Dans l'essai 4, deux plaques noires (sol et fond) assombrissent le décor, pas l'objet. Opacité du noir : monte à 0,44 en 0,75 s à `Odds` ; 0,38 à `Reveal` ; 0,40 à partir de la 1re étape + 0,2 s ; 0,35 après l'étape 5 (ou aux deux tiers du `Grow`) ; rendu **d'un coup** à `Top`. Dans le jeu, une plaque en monde est risquée (murs, rayons). V0 le plus simple : un `ColorCorrectionEffect` (Brightness ≈ −0,12, teinte bleu nuit) posé et retiré par le code ; il assombrit aussi l'objet, ce qui est accepté si l'objet reste lisible. À régler au Play ; couper si l'objet est noyé.

### C6. Halos d'écran

- Grand halo blanc à `Burst` : radial F4FFE1, diamètre de 0,8 à 1,0 × la hauteur d'écran, monte à 0,9 en 0,5 s, tient, s'efface en 0,12 s au rapprochement (cache le changement de plan). Le voile de rareté (`RarityVeil`) fait déjà un voile de la couleur de la rareté : si Clément veut le halo blanc **en plus**, c'est ce halo qui cache le rapprochement. Sans lui, le rapprochement se voit.
- Halo or à `Top` : radial FFE044 → FFB521, diamètre 2,8 × 1,3 × la largeur de l'objet à l'écran, opacité 0,35 × (0,9 → 0,35) sur 3 s.
- Les deux sont des radiales en 40 anneaux empilés (`reglerHalo`, `radialEcran` du LAB), comme `FX_Unbox_RadialGlow` côté monde. À poser dans `UI_Unbox` (noms proposés `BurstGlow`, `TopGlow`, facultatifs).

## 4. Valeurs pour `Config/Unbox` (proposées, à placer où tu veux)

```lua
RevealCinema = {
	Camera = {
		PushIn = { After = 0.25, Time = 1.1 }, -- s après Burst ; Cubic InOut ; finit au plus tard au début de Roll
		Elevation = { Start = 14, End = 26 }, -- degrés ; Sine InOut de la 1re étape à Top
		OrbitSpeed = { Roll = { 15, 25 }, Reveal = { 25, 22 }, Top = { 22, 13 }, TopRamp = 0.55 }, -- °/s, rampes linéaires
		OrbitMaxDeg = 70, -- V0 : en magasin étroit seulement (Unbox.Clear rapproche de plus de 30 %)
		ScreenHeight = { RollStart = 0.098, Odds = 0.088, RollEnd = 0.070, Reveal = 0.068, PopDip = 0.048, Grow = 0.116, StepRest = { 0.103, 0.133, 0.161, 0.180, 0.201, 0.212 }, StepPeak = 1.22, StepPeakAt = 0.27, Top = 0.203, Land = 0.168 },
		AimAbove = { Odds = 0.075, OddsLate = 0.117, Reveal = 0.14 },
	},
	Bars = { Top = 0.082, Bottom = 0.085, In = 0.25, Out = 0.57, Wide = 1.2,
		Bump = { Tier = { 0.011, 0.4 }, Reveal = { 0.019, 0.6 }, Step = { 0.010, 0.33 }, Top = { 0.016, 0.6 } } },
	Flash = {
		Burst = { 0.15, "F4FFE1", 0.6 }, Tier = { 0.36, nil, 0.2 }, Reveal = { 0.5, "FFD75A", 0.35 }, Step = { 0.29, nil, 0.17 },
		Side = { 0.12, "F38270", 0.22 }, Accent = { 0.14, "F874D1", 0.30 }, Top = { 0.42, "FFE36A", 0.45 },
		Hold = 0.04, TopHold = 0.08, White = 0.5, -- teinte mêlée à 50 % de blanc
	},
	Shake = { Hz = 12, Across = 0.5,
		Tier = { 0.25, 0.042, 0.6 }, Reveal = { 0.28, 0.052, 0.7 }, Step = { 0.18, 0.022, 0.35 }, Top = { 0.28, 0.044, 0.7 } }, -- durée, amplitude (hauteur d'écran), roulis des barres (°)
	Dim = { Odds = 0.44, OddsTime = 0.75, Reveal = 0.38, Grow = 0.40, Late = 0.35, Brightness = -0.12 },
}
```

## 5. Les éclairs : branchés ? visibles ?

**Branchés : oui, par le code.** Chaque `FX_Unbox_*` a un dossier `Bolts` (émetteurs `Eclairs`, `Eclairs2`, volume de 1,4 × 0,8 × 0,3 studs au pied de l'objet, 0,2 à 0,3 s). `RevealGrow.spawn` les clone, les met à l'échelle (distance / 6,77) et les lance : 2 à `TierColumn`, 4 à `RevealColumn`, 3 à chaque `WeightFlash` (couleur de la ligne du poids), 2 à `SideColumns`, 5 à `SizeClass`, 2 au dernier accent (`LastAccent.Bolts`). Ce sont les mêmes coups que dans l'essai 4 (`FRAPPES`).

**Pourquoi Clément ne les a peut-être pas vus.**
1. Ils sont petits (un volume de 1,4 × 0,8 studs pour une caméra à 6,77 studs) et très brefs. Sans la caméra qui s'approche et les flashs qui les entourent, ils se perdent dans le décor.
2. Avec 3 à 6 étapes au lieu de 7, il y a moins de `WeightFlash` (étapes impaires seulement).
3. **À vérifier d'abord : les 9 `FX_Unbox_*` et les 17 textures sont-ils dans la place PROD ?** Les modèles sont rangés dans `Assets/FX` du DEV (L-706). Un effet absent ne dit rien : `spawn` rend `nil` sans erreur et on ne voit aucun effet.

À confirmer en Play (je ne touche pas Studio) : lancer une ouverture Épique ou mieux et compter les gerbes d'éclairs au `Reveal`.

## 6. Interrupteur et garde-fous

**Interrupteur proposé** : `UnboxCameraDev` (DEV) et `UnboxCamera` (partout), lus au début de chaque cinématique (`Config/LiveFeatures.Hot`). DEV allumé, PROD éteint jusqu'au test humain (règle C2). Note : depuis le 11/12, Cantin fait le DEV identique à la PROD (L-765). Si c'est le cas ici aussi, allumer les deux à la livraison, après le test. Éteint : l'ouverture d'avant, exactement. On peut aussi découper : `UnboxCameraOrbit` pour C1 seul, si Clément veut les barres et les flashs sans l'orbite.

**Rendre la caméra.**
- Tout passe par la caméra déjà prise par `RevealController` (`takeCamera` / `giveCamera`) et par le retour de 0,8 s (`Reveal.Return`). Le calque cinéma ne s'applique qu'à l'image écrite par `updateCamera` ; il ne garde aucun état de caméra qui lui soit propre.
- Séquence coupée (mort, départ, nouvelle cinématique, `MaxSeconds`, scène de crochetage) : `finish` appelle déjà `releaseOpener`. Y ajouter un `Destroy` du cinéma : barres, flash, halos retirés ; `ColorCorrection` détruit ; liaisons de rendu défaites. Idempotent, comme `RevealGrow.Destroy`.
- Le champ de vision reste géré par `Unbox.stepScreen` et `Unbox.ScreenFade` (zoom existant, rendu à `Land`). Ne pas écrire `FieldOfView` ailleurs. Le zoom existant (`ZoomReveal` 0,12 × (1 + 0,3 × rang), max 0,35) s'ajoute au rapprochement : à tester ensemble, et à baisser si l'image s'emballe.

**Ne rien bloquer.** Les calques (`Flash`, `BarTop`, `BarBottom`, halos) ont `Active = false` et ne captent aucune entrée ; aucun `Modal` ; aucun changement de `WalkSpeed`, de `Humanoid` ni de contrôles. Ils vivent dans `UI_Unbox`, que le masque du HUD garde. Hors de la cinématique, ils sont à `Visible = false`.

**Confort, téléphone en premier.**
- Aucun roulis de la caméra : le roulis de ±0,35 à 0,7° ne touche que les barres.
- Secousse : au plus 5,2 % de la hauteur d'écran, 0,28 s. Orbite : 25 °/s au plus.
- Flashs : opacité 0,5 au plus ; l'écart le plus court de l'essai 4 est 0,24 s (environ 4 par seconde en pointe). Au plus 3 flashs par seconde : au-delà, l'opacité du 4e est divisée par 2.
- Animations réduites (`Settings.VfxReduced` ou « Réduire les mouvements » de Roblox) : ni orbite, ni secousse, ni roulis, ni pulsation de caméra ; le rapprochement devient un fondu (0,3 s) ; flashs à 0,15 au plus. Les barres restent fixes.
- `LowEnd` : pas d'assombrissement ni de halos d'écran.

## 7. À trancher (Clément, par le Chef de projet)

1. L'entrée des barres : à `Burst` en glissant (V0), ou dès le début de la séquence ?
2. Le tremblement du texte à 8 Hz (±6 à ±14 px) de l'essai 4 : le garde-t-on ? Ne pas l'ajouter sans réponse.
3. Le halo blanc à `Burst` (C6) s'ajoute-t-il au voile de rareté ?

## 8. Texte de liaison (sans numéro)

**Ouverture du colis : la caméra qui tourne, les barres noires, les flashs et les secousses de l'essai 4 ne sont pas dans le jeu (VFX-005)** (Clément, 11/12, après avoir joué la PROD : « L'animation d'ouverture du colis, avec les éclairs, et la caméra qui tourne » ; chef VFX). Les 9 `FX_Unbox_*` et la croissance « ressort » de L-706 sont branchés. Mais L-706 ne reprenait pas la mise en scène de l'essai 4 validé : rapprochement caché sous un halo blanc, orbite d'environ 260° autour de l'objet (15 → 25 → 22 → 13 °/s), objet qui passe de 7 % à 20-27 % de l'écran en pulsant à chaque étape, barres noires (8,2 % et 8,5 %), 10 flashs d'écran teintés, 7 secousses (12 Hz, jusqu'à 5 % de la hauteur), assombrissement du décor. Moments, valeurs, interrupteur `UnboxCameraDev` / `UnboxCamera` (DEV allumé, PROD éteint jusqu'au test) et garde-fous : `docs/claude/vfx/camera-eclairs-VFX-005.md`. **Éclairs** : branchés (dossier `Bolts` des `FX_Unbox_*`) ; vérifier que les 9 modèles et les 17 textures sont bien dans la place PROD. **À toi (code)** : le calque cinéma dans `updateCamera`, la taille par rafales (`updateItem`), la liste des éléments facultatifs de `UI_Unbox` (`Flash`, `BarTop`, `BarBottom`) à ajouter à `Contract/UI`. **À Clément (UI)** : habiller ces trois éléments s'il le veut. **Fini quand** : une ouverture Épique ou mieux montre le rapprochement, l'orbite, les barres, les flashs et les secousses de la vidéo, la caméra est rendue au joueur à la fin, rien ne bloque les contrôles après. Test à écrire.

## 9. Texte de test humain (sans numéro)

Clément, PC et un vrai téléphone, jeu DEV (après le code, interrupteur `UnboxCameraDev`) : ouvrir un colis qui donne un Épique ou mieux, avec un objet de plus de 1 000 kg (Colossal), puis un petit objet de moins de 100 kg. Vérifier : après l'éclatement, la caméra se rapproche sous un halo blanc puis tourne autour de l'objet jusqu'à la fin ; l'objet grandit à l'écran en pulsant à chaque étape du poids ; les barres noires se penchent à peine et s'épaississent aux coups ; un flash teinté et une secousse à la montée de rareté, à la révélation, à chaque étape claire et à COLOSSAL! ; les éclairs se voient ; la caméra revient au joueur à la fin sans saut ; couper le jeu en pleine ouverture (mort, départ) ne laisse ni barre ni flash ; les contrôles marchent tout de suite après ; sur téléphone, rien ne tourne de façon violente ; avec « Réduire les mouvements », ni orbite ni secousse. Claude vérifiera d'abord seul en Play le nombre de gerbes d'éclairs, que la caméra est rendue et que le jeu ne garde aucun calque ; il ne reste à l'humain que le rendu et la sensation.
