# Fiche : l'animation du début, et comment la refaire chez nous

Benchmark « [W4] +1 Évolution du tueur » (vidéo du 12/12). Vue d'ensemble : [Analyse.md](Analyse.md).

**Sources**
- **Extraits** (muets) : `extraits/intro_00-20s.mp4`, `extraits/tuto_0m19-1m03.mp4`.
- **Planches** (`images/planches/`) :
  - `intro_10ips_01` à `07` : l'intro à 10 i/s ;
  - `mesure_30ips_intro_cri.jpg`, `mesure_30ips_intro_compteur_etapes.jpg`, `mesure_30ips_intro_titre_objectif.jpg` : les mesures à 30 i/s.
- **Images** (`images/`) : `00m00s1_intro_carte_boss.jpg`, `00m01s2_intro_cri.jpg`, `00m05s7_intro_retour_etapes.jpg`, `00m09s5_intro_flash_atterrissage.jpg`, `00m11s6_intro_sous_titre.jpg`, `00m15s8_intro_titre_objectif.jpg`, `00m19s95_premiere_image_jeu.jpg`.
- **Spectre** : `images/spectres/spectre_intro_00-20s.png`.

## 1. Chez eux : ce que raconte l'intro
En 19 s, elle dit : « Voici le boss final. Tu l'as attaqué, il t'a renvoyé tout au début. Remonte les 17 étapes. »
- Elle montre le but, la carte, et le verbe du jeu (frapper).
- Elle finit au point de départ, face à la première porte.
- La première consigne du tuto arrive 0,7 s après la fin.

## 2. Plan par plan
Les temps viennent des planches à 10 i/s, les détails des planches à 30 i/s. Les changements de plan détectés tombent à 0,63, 1,83, 2,40, 3,50, 4,20, 4,80, 5,50, 8,77, 9,50, 10,70, 11,53, 13,33, 15,23 et 19,17 s.

| # | Temps (s) | Caméra | Action | Texte | Son (déduit du spectre) |
|---|---|---|---|---|---|
| 1 | 0,00 – 0,63 | fixe | La carte-titre du boss se termine (le début n'a pas été filmé) | Nom du boss en bas à gauche (x ≈ 16 %), dégradé blanc → rose, contour sombre, 6,5 % de la hauteur, sur un coup de pinceau rouge. Il s'efface de 0,3 à 0,5 s | silence |
| 2 | 0,63 – 1,83 | par-dessus l'épaule du boss, dans une rue rouge | le héros au loin | **Le cri** (le nom du boss) : apparaît en 3 images (0,867 → 0,933) en montant de 1 %, penché à −8°, 6 % de la hauteur. Il tient 0,73 s et s'efface en 0,1 s | silence jusqu'à 1,85 s |
| 3 | 1,83 – 2,40 | contre-plongée penchée | le héros court | — | grave, avec deux notes vers 330 et 880 Hz |
| 4 | 2,40 – 3,50 | plan large : un portail, une lune rouge | le héros saute (2,6 s) ; un éclat brille sur la lame (3,0 – 3,2 s) | — | petits tics aigus (3,3 – 4,0 s) |
| 5 | 3,50 – 4,20 | gros plan sur les yeux du boss | un éclat rouge en croix passe sur l'œil (3,8 – 4,0 s) | — | — |
| 6 | 4,20 – 4,80 | plan large | le héros tombe sur le boss | — | — |
| 7 | 4,80 – 5,07 | **image d'impact** | 4,800 : 1 image blanche (95 %, barres comprises). 4,833 – 4,933 : 4 images en noir et blanc très contrasté. 4,967 – 5,000 : 2 images de retour à la couleur. **233 ms en tout** | — | coup sur toute la bande à 4,85 s |
| 8 | 5,07 – 5,50 | — | un éclair blanc et un tourbillon de traits blancs ; le héros est projeté. 1 image grise à la coupe (5,500) | — | — |
| 9 | 5,50 – 8,77 | **la caméra suit le héros qui vole en arrière au-dessus de la carte** | lignes de vitesse sur les bords, traînée blanche derrière lui, ciel qui passe du rouge au bleu, anneaux roses au départ | **« ◀◀ ÉTAPE 17 »**, qui descend jusqu'à 1. Il apparaît en 6 images (0,2 s), en haut au centre (y ≈ 18 %), à 5 % de la hauteur. 16 changements en 3,3 s, de 0,13 à 0,27 s chacun, au passage de chaque étape. À chaque changement, il grossit à 1,05 – 1,10 puis revient en 2 à 3 images | souffle qui monte (5,0 → 9,6 s) |
| 10 | 8,77 – 9,50 | depuis le point de départ | le héros tombe du ciel | — | — |
| 11 | 9,50 – 10,70 | — | **Flash d'atterrissage** : 3 images (9,500 – 9,567) à 66 % de blanc, allumé et coupé net. Nuage de poussière blanche et éclats violets qui s'effacent en 1 s environ. Le héros est à terre sur la dalle de départ, l'épée plantée | — | gros fracas à 9,6 – 9,7 s, puis une note tenue vers 400 Hz (9,8 – 11,0 s) |
| 12 | 10,70 – 11,53 | plan bas, proche | — | **Sous-titre** (une phrase : il a été renvoyé au tout début). Fondu de 0,2 s (11,0 – 11,2), en bas au centre (y ≈ 84 %), 3,5 % de la hauteur, blanc contouré. Il reste jusqu'à 13,1 – 13,2 s | petit coup à 11,9 s |
| 13 | 11,53 – 13,33 | — | le héros se relève et serre son épée | (sous-titre) | petit coup à 13,0 s |
| 14 | 13,33 – 15,23 | par-dessus l'épaule, la caméra avance vers la porte « Étape 1 · Force recommandée 10 » | — | **Titre de l'objectif** à 14,733 : fondu de 0,1 s, sans rebond, 6,25 % de la hauteur. Un coup de pinceau rouge apparaît derrière en 1 image (14,800), sur 73 % de la largeur. Une ligne jaune de 3 phrases courtes arrive 0,63 s plus tard (fondu de 0,15 s), à 3 % de la hauteur | montée à 14,6 s, puis coup à 14,8 – 15,0 s |
| 15 | 15,23 – 19,00 | **grue qui monte et recule** (15 → 18,2 s) : toute la carte, alignée vers la lune rouge, le but final | — | Les textes s'effacent en 0,2 s (18,2 – 18,4). Puis le monde passe au noir en 0,57 s (18,43 → 19,00, régulier), et le noir tient 5 images (19,00 → 19,13) | musique (15 – 18,5 s), puis silence (18,6 – 19,1 s) |
| Jeu | 19,17 – 19,67 | caméra du joueur | **Fondu d'entrée de 0,5 s.** Le HUD est déjà là. La barre du serveur et les chevrons arrivent à 19,9 s, avec la première consigne | — | musique du jeu dès 19,2 s |

**Ce qui vaut pour toute l'intro**
- Des **barres noires** restent tout le long : 10,2 % en haut, 10,4 % en bas. Elles disparaissent sous le noir final, sans animation de sortie.
- **15 plans en 19 s**, soit 1,3 s par plan en moyenne.
- **Aucun bouton pour passer** n'est visible. Les réglages proposent « Rejouer les cinématiques des boss ».
- Le son est en retard d'environ 100 ms sur l'image dans toute la capture : dans le jeu, il tombe sans doute pile.

## 3. Pourquoi ça marche
- **Elle montre la fin avant le début** : le joueur sait où il va (le boss, la lune rouge au bout de la carte).
- **Elle donne une raison de commencer à zéro** (« tu as été renvoyé ») : le niveau 1 n'est plus vexant.
- **Le vol en arrière fait visiter la carte et compter les étapes** (17 → 1). Le joueur apprend la structure du jeu sans lire.
- **Elle finit pile là où le jeu commence**, sur la dalle de départ, face à la première porte. La première consigne arrive 0,7 s après.
- **Les grands moments sont des coupes franches** : 1 image blanche, 3 images de flash. Les textes entrent en 0,1 à 0,2 s.
- **Le son suit les temps forts** : silence au début, un coup sur l'impact, une montée pendant le vol, un fracas à l'atterrissage, un coup sur le titre.

## 4. Chez nous : « le casse raté » (proposition, à valider par Clément)
L'idée : montrer la zone 6 et l'objet Secret, le danger (le vigile), puis renvoyer le joueur sur la SAFE ZONE, devant sa boutique vide.

Elle finit comme le demande L-840 : apparition sur « SAFE ZONE », tourné vers les magasins.

Les textes ci-dessous sont nos propres mots, en anglais, et restent à choisir (question 3).

| # | Durée | Caméra | Action | Texte |
|---|---|---|---|---|
| 1 | 1,4 s | zone 6, de nuit, plan large sur la devanture du magasin le plus rare | notre voleur sort avec un objet Secret qui brille (halo de rareté) | — |
| 2 | 0,9 s | contre-champ, plan moyen | le vigile de la zone 6 se retourne, un « ! » rouge au-dessus de lui | un cri court (« HEY! »), penché à −8° |
| 3 | 0,6 s | plan large | le vigile charge et frappe | — |
| 4 | 0,27 s | **image d'impact** | 1 image blanche, 4 images en noir et blanc contrasté, 2 images de retour | — |
| 5 | 3,0 s | la caméra suit le voleur, projeté en arrière au-dessus du couloir | les zones défilent, de 6 à 1 ; lignes de vitesse sur les bords ; traînée blanche | « ZONE 6 », qui descend d'un cran au passage de chaque zone, jusqu'à « ZONE 1 » |
| 6 | 1,0 s | depuis la SAFE ZONE | il retombe sur la SAFE ZONE : flash à 66 % pendant 0,1 s, poussière. Il a perdu l'objet | — |
| 7 | 1,8 s | plan bas, proche | il se relève devant sa boutique vide | sous-titre court (« Back to square one... ») |
| 8 | 2,6 s | grue qui recule et monte : le hub, puis le couloir jusqu'à la zone 6 | — | titre de l'objectif, puis une ligne de 3 verbes à +0,63 s (« SMASH • GRAB • ESCAPE ») |
| 9 | 1,2 s | noir (0,57 s, tenu 0,13 s), puis fondu d'entrée de 0,5 s | caméra du joueur sur la SAFE ZONE, tournée vers les magasins | la première consigne du tuto, 0,5 s après |

**Total : environ 13 s.** Le dernier cadrage de l'intro doit être celui de la caméra du joueur à l'apparition : comme chez eux, le fondu d'entrée montre alors le même lieu.

### 4.1 Construction dans Roblox
Tous les noms ci-dessous sont des propositions. Ils sont à annoncer dans la liaison avant de construire (contrat UI 2.2, `Contract/Animations.luau`).

**Caméra**
- Des Parts `CAM_Intro_01` à `CAM_Intro_09`, ancrées et invisibles, posées par Clément dans la map, sur le modèle de `CAM_Reveal`.
- Le code (Cantin) passe la caméra en `Scriptable`. Une coupe est un placement immédiat ; un mouvement est un tween de `CFrame` (`Sine`, `InOut`).
- Pendant le vol, la caméra suit l'acteur par derrière et un peu au-dessus.

**Acteurs**
- Des copies que seul le joueur voit (côté client) :
  - le voleur : notre mascotte ou l'avatar du joueur (question 2) ;
  - le vigile de la zone 6, avec notre tenue de `Guard_Z6`.
- Les animations sont faites par Clément et publiées au nom du groupe :
  - pour le voleur : `Intro_Grab`, `Intro_Flung` (marqueur `Impact`), `Intro_Fly` (en boucle), `Intro_Land` (marqueur `Land`), `Intro_GetUp` ;
  - pour le vigile : `Intro_GuardShout` (marqueur `Shout`), `Intro_GuardSwing` (marqueur `Impact`).
- Les marqueurs `Impact`, `Land` et `Shout` existent déjà dans la liste du contrat.

**Le vol**
- Le voleur suit une courbe au-dessus du couloir, de la zone 6 à la zone 1, en 3 s.
- « ZONE N » change quand l'acteur franchit la limite d'une zone : c'est sa position qui le déclenche, comme chez eux.
- Streaming : les zones doivent être chargées pendant le vol (L-839). Il faut les précharger le long du chemin (`Player:RequestStreamAroundAsync`) avant de lancer l'intro, ou la cacher derrière l'écran de chargement.

**UI** : un ScreenGui `UI_Intro` (`IgnoreGuiInset` activé, `DisplayOrder` au-dessus du HUD, `ResetOnSpawn` désactivé), qui contient :
- `BarTop` et `BarBottom` : des Frames noires de 8 % de la hauteur, comme l'ouverture de l'essai 4 (eux : 10 %) ;
- `Flash` : une Frame blanche plein écran, au-dessus des barres ;
- `Shout` : un TextLabel avec `Rotation` à −8, un `UIGradient` à nos couleurs et un `UIStroke` ;
- `ZoneCounter` : un TextLabel avec un `UIScale` ;
- `Subtitle`, `Title`, `Subline` : des TextLabels ;
- `TitleBand` : une ImageLabel avec notre bande derrière le titre (par exemple un ruban « caution » jaune et noir ; question 4) ;
- `Fade` : une Frame noire plein écran ;
- `SkipButton` : un bouton validé, d'au moins 44 px, qui apparaît après 2 s.

Les tailles sont en Scale, avec un `UIAspectRatioConstraint` sur les blocs de texte. `TextScaled` va avec `TextWrapped`. Aucun script dans l'UI.

**Image d'impact**
- `Flash` passe à `BackgroundTransparency` 0 pendant 1 image.
- Puis un `ColorCorrectionEffect` placé sous la caméra (pas dans `Lighting`, qui est à Clément) prend `Saturation` −1, `Contrast` 0,8 et `Brightness` 0,1 pendant 0,13 s.
- Il revient ensuite à 0 en 0,07 s.

**Atterrissage**
- `Flash` passe à 0,34 pendant 0,1 s, allumé et coupé net.
- Un `ParticleEmitter:Emit` lance la poussière et les éclats, aux couleurs de notre sol. Ils s'effacent en 1 s.

**Les tweens**, à partir des mesures chez eux :

| Élément | Entrée | Tenue | Sortie |
|---|---|---|---|
| `BarTop`, `BarBottom` | glissent en 0,43 s (`Quad`, `Out`) dès le début | toute l'intro | retirées pendant le noir final |
| `Shout` | `TextTransparency` de 1 à 0 et montée de 1 %, en 0,1 s (`Quad`, `Out`) | 0,73 s | fondu de 0,1 s |
| `Flash` (impact) | 0 d'un coup | 1 image | d'un coup, puis le noir et blanc |
| `ZoneCounter` | fondu de 0,2 s. À chaque zone : `UIScale` de 1 à 1,1 en 0,05 s (`Quad`, `Out`), puis retour à 1 en 0,06 s (`Quad`, `In`) | jusqu'à l'atterrissage | coupé par le flash |
| `Flash` (atterrissage) | 0,34 d'un coup | 0,1 s | d'un coup |
| `Subtitle` | fondu de 0,2 s | 2 s environ | fondu de 0,1 s |
| `Title` + `TitleBand` | texte en fondu de 0,1 s ; la bande en 1 image, 0,07 s après | 2,3 s | fondu de 0,2 s |
| `Subline` | 0,63 s après le titre, fondu de 0,15 s | — | fondu de 0,2 s |
| `Fade` | vers le noir en 0,57 s (`Linear`) | noir pendant 0,13 s | vers le jeu en 0,5 s (`Quad`, `Out`) |

**Sons**
- Environ 5 sons, un par temps fort, graves et familiers, sans aigu (goût de Clément) :
  - silence au début ;
  - un coup sur l'impact ;
  - un souffle sous le vol ;
  - un fracas à l'atterrissage ;
  - un coup sur le titre ;
  - puis la musique du hub.
- On ne reprend pas leurs tics aigus sur les éclats.
- Le choix se fait dans SON-008.

**Quand la jouer**
- Seulement au tout premier lancement (profil neuf), derrière un interrupteur (Cantin).
- « Replay intro » dans `UI_Settings`.

**Ordre de travail**
1. Storyboard fait de captures du vrai jeu, pas une maquette. Clément le valide.
2. Clément anime, avec les rigs de `ServerStorage/AnimRigs`.
3. Cantin code.
4. Clément teste en Play.

## 5. Ce que l'intro coûte en temps
- **Chez eux** : 19 s d'intro, puis la première action réussie 7 s après la prise en main, soit 26 s après l'arrivée.
- **Chez nous** : notre plan vise une première action en moins de 10 s. Avec une intro de 13 s, elle arriverait vers 20 s après l'arrivée. Le bouton pour passer garde les 10 s possibles.
- C'est un choix de Clément (question 1).

## 6. Ce qu'on ne reprend pas
Leur boss, leurs noms, leur coup de pinceau rouge, leurs kanji, leurs phrases, leur lune rouge, leur style anime, leur musique et leurs sons. On garde seulement la structure (le but montré d'abord, le retour au départ, le compteur qui descend, la grue finale) et les durées.

## 7. Questions pour Clément
1. Veut-on une intro au premier lancement ? Si oui, de 13 s environ avec un bouton pour passer ? Sinon, le tuto démarre tout de suite.
2. Le héros : notre mascotte (le voleur masqué au pull rayé) ou l'avatar du joueur ?
3. Les textes : le cri, le sous-titre, le titre et sa ligne de 3 verbes. Garde-t-on les propositions ci-dessus ?
4. La bande derrière le titre : un ruban « caution » jaune et noir, ou autre chose ?
