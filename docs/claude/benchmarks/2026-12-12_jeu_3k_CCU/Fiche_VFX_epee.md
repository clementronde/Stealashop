# Fiche : le coup d'épée, et comment le refaire chez nous

Benchmark « [W4] +1 Évolution du tueur » (vidéo du 12/12). Vue d'ensemble : [Analyse.md](Analyse.md).

**Sources**
- **Extraits** (muets) :
  - `extraits/coup_ralenti_x4_0m49s85.mp4` : un coup, ralenti ×4 ;
  - `extraits/brise_ralenti_x4_2m47s2.mp4` : la casse, ralentie ×4 ;
  - `extraits/coup_special_ralenti_x4_2m54s85.mp4` : le coup spécial, ralenti ×4 ;
  - `extraits/coups_premiers_0m49s5-0m53.mp4` ;
  - `extraits/coups_combo_brise_special_2m46-2m58.mp4`.
- **Planches à 30 i/s** (`images/planches/`, une case = 33 ms) :
  - `mesure_30ips_premier_coup_zoom_0m49s97.jpg` ;
  - `mesure_30ips_premiers_coups_0m49s6.jpg` ;
  - `mesure_30ips_coups_1m13.jpg` ;
  - `mesure_30ips_coups_3m10.jpg`, `mesure_30ips_coups_3m11.jpg` ;
  - `mesure_30ips_avant_brise_2m46s9.jpg`, `mesure_30ips_brise_2m47s4.jpg` ;
  - `mesure_30ips_coup_special_2m54s6.jpg`.
- **Images** : `images/00m50s1_arc_coup_zoom_x2.jpg`, `images/00m50s03_coup_flash_cible.jpg`, `images/02m47s37_brise.jpg`, `images/02m55s1_coup_special.jpg`.
- **Spectres** : `images/spectres/spectre_premiers_coups_48s5-52s5.png`, `images/spectres/spectre_combo_brise_special_166-178s.png`.

## 1. Chez eux : un coup, image par image
Premier coup sur le mannequin, de 0:49,867 à 0:50,233. Une image dure 33 ms.

| Temps | Ce qu'on voit |
|---|---|
| 49,867 | Le compteur « X1 HITS · +2 POWER » apparaît au-dessus de la cible : le coup est compté |
| 49,933 | Le chiffre « +2 » apparaît au-dessus de la cible : une petite épée, puis le nombre en jaune → orange, contour brun-noir `#0E0513` |
| 49,967 | L'épée est armée à gauche, avec une fine traînée sur la lame |
| **50,000** | **L'arc apparaît d'un coup, déjà grand.** La Force du HUD passe de 22 à 23 |
| 50,033 | **Flash de la cible** : le bambou devient blanc-vert et le sol blanc autour s'illumine, pendant 2 images (`images/00m50s03_coup_flash_cible.jpg`) |
| 50,067 – 50,100 | L'arc est complet autour du personnage, à hauteur de poitrine. Des étoiles blanches à 4 branches et des traits fins entourent la cible |
| 50,133 | L'arc commence à pâlir |
| 50,167 | L'arc est à moitié effacé ; les premiers éclats verts (des cubes) partent de la cible |
| 50,200 – 50,233 | L'arc est presque parti, le coup suivant s'arme ; les éclats volent |

**Les mesures**
- **Durée de vie de l'arc : 6 images, soit 0,2 s.** Il reste plein pendant 4 images et s'efface en 2. Il ne grandit pas : il naît à sa taille. En fin de partie, quand les coups s'enchaînent, chaque arc vit 3 à 5 images (0,10 à 0,17 s).
- **Forme** : un croissant plat qui entoure le personnage, sur 25 à 35 % de la largeur de l'écran selon la distance de la caméra. Son orientation change à chaque coup de la série : horizontal, diagonal, vertical.
- **Couches**, vues au zoom ×2 (`images/00m50s1_arc_coup_zoom_x2.jpg`) :
  - le bord d'attaque est blanc pur `#FFFFFF`, épais de 8 à 12 px ;
  - le remplissage est laiteux et s'efface vers l'intérieur : `#DCDEED` sur un sol `#938EE6`, soit un blanc à environ 70 % ;
  - de fins traits blancs partent de l'arc.
- **Couleur** : l'arc est blanc, sans aucune teinte. La couleur vient de la cible, avec les éclats verts du bambou.
- **Ordre des retours** : sur ce premier coup, le compteur et le chiffre arrivent 70 à 130 ms **avant** l'arc. La Force et le flash de la cible arrivent avec l'arc.
- **Cadence** : un coup toutes les **0,30 s**, avec des écarts de 0,27 à 0,32 s, soit environ 3,3 coups par seconde. Mesuré sur 8 coups de 2:53,2 à 2:55,4, et sur 9 coups de 3:10,1 à 3:12,2.
- **Chiffre flottant** : il monte d'environ 65 px (6,5 % de la hauteur) en 0,27 s, à une vitesse presque constante. Il est encore là 0,63 s après sa naissance.
- **Compteur de coups** : « X1 HITS » jusqu'à « X29 HITS », en haut à droite de la cible, avec « +N POWER » dessous. Les coups spéciaux ajoutent des mots : « CHOP! », « CRITICAL! +8 ».
- **Force du HUD** : elle défile presque à chaque image, sans sauter.

## 2. Chez eux : la cible qui casse (« BRISÉ ! »)

| Temps | Ce qu'on voit |
|---|---|
| 2:47,267 | Gros flash vert-blanc sur la cible |
| 2:47,300 | « BRISÉ ! » (orange, contour sombre) et « BREAK BONUS! +403 » au-dessus ; le compteur passe à X2 HITS |
| 2:47,367 | « BRISÉ ! » grossit d'un cran. La Force saute de 1,23K à 1,42K, puis défile |
| 2:47,4 – 2:48,1 | 20 à 30 cubes verts jaillissent et retombent au sol ; la cible se reforme |
| 2:48,200 – 2:48,233 | Coup de fin de série : **un arc géant blanc pur couvre la moitié de l'écran**, pendant 2 images |
| 2:48,267 – 2:48,400 | Retour en 5 images : le canal rouge mesuré passe par 233, 151, 133, 81, puis 57. **Le flash dure environ 0,23 s en tout** |

Son : un souffle sur toute la bande à 2:47,45, avec une longue queue qui descend pendant environ 2 s.

## 3. Chez eux : le coup spécial

| Temps | Ce qu'on voit |
|---|---|
| 2:54,933 | Gros flash blanc à droite du personnage |
| 2:54,967 | Un bandeau apparaît en haut à gauche : une icône et le nom du coup, en blanc sur un fond sombre en biseau, à environ 4,5 % de la hauteur. Un nuage blanc entoure le personnage, et des éclats verts partent |
| 2:55,0 – 2:55,3 | 3 arcs blancs s'enchaînent autour du personnage, puis le nuage retombe |
| 2:55,333 | Le compteur passe à X20 HITS ; le bandeau reste au moins jusqu'à 2:55,567 |

Son : deux salves très claires, jusqu'à 12 kHz, de 2:55,0 à 2:55,3.

## 4. Chez eux : le son de chaque coup (déduit des spectres, à écouter)
- **Un son par coup**, au rythme des coups, soit environ 3 par seconde.
- **Deux parties** :
  - un bruit sourd et grave (200 à 300 Hz), qui descend un peu et dure environ 0,1 s ;
  - une note courte qui descend de 900 à 700 Hz, en 0,1 à 0,15 s.
  
  Il y a peu d'aigus : pas de « tchink » métallique.
- **La casse** a un souffle avec une longue queue. **Le coup spécial** a deux salves claires.
- **L'écart avec l'image** : le son arrive 90 à 190 ms après le flash, environ 100 ms en moyenne. C'est le même écart que partout dans la capture : dans le jeu, le son tombe sans doute avec le flash.
- **À écouter par Clément**, dans `video_2229.mp4` : 0:49,5 – 0:53 et 2:46 – 2:58.

## 5. Pourquoi ça marche
- L'arc naît entier, en une image : le coup se lit tout de suite, sans attendre qu'une traînée se dessine.
- Le blanc pur se voit sur tous les décors, et il ne se bat pas avec les couleurs du jeu.
- L'arc ne vit que 0,2 s : à 3 coups par seconde, l'écran ne devient pas une bouillie.
- La cible réagit (flash, éclats) dans l'image qui suit l'arc : on sent que le coup a touché.
- Le gain est dit trois fois : par le chiffre au-dessus de la cible, par le compteur de coups et par la Force du HUD qui défile.
- Les grosses récompenses (la casse, le coup spécial) coupent la routine.

## 6. Chez nous : la recette
**Où ça sert**
- Chaque coup sur la vitrine d'un magasin PNJ : `HitWindow` et les `Hit_<Arme>_*`.
- La porte d'une boutique de joueur.
- Le camion.
- Le colis, quand le personnage s'acharne dessus.

**Avec nos armes**
- Ce sont celles de `Config/Tools` : batte, marteau, masse, hache d'incendie, pied-de-biche, disqueuse, ventouse, poêle, ancre, tronçonneuse, et les autres.
- Leurs coups ont déjà le marqueur `Impact`.
- Les coups de la batte et du marteau ont aussi `SwingStart` et `SwingEnd` (L-580).

**Attention** : le 05/12, Clément a jugé le slash C « trop anime » et l'a archivé. La version ci-dessous est plus sobre : blanc seul, 0,2 s, aucun dégradé de couleurs. Elle se valide sur une vidéo dans le LAB avant tout branchement.

### 6.1 L'arc : la traînée des coups, suite de L-580
**V1**, déjà prévue par L-580 :
- un `Trail` sur l'arme, entre deux `Attachment` placés au pied et au bout de la partie qui frappe ;
- il s'allume à `SwingStart` et s'éteint à `SwingEnd` ;
- il tourne côté client, derrière l'interrupteur `SwingTrail` / `SwingTrailDev` (code de Cantin) ;
- les noms des deux Attachments sont à fixer avec lui dans la liaison.

| Propriété | Valeur V0 | D'où elle vient |
|---|---|---|
| `Lifetime` | 0,18 s | l'arc vit 6 images chez eux |
| `Transparency` | 0 de 0 à 60 %, puis 1 à la fin | plein pendant 4 images, effacé en 2 |
| `WidthScale` | de 1 à 0,3 | bord épais, queue fine |
| `Color` | blanc `#FFFFFF` | l'arc est blanc chez eux |
| `LightEmission` / `LightInfluence` | 1 / 0 | se voit de nuit comme de jour |
| `Texture` | une bande, avec un bord opaque d'un côté et un fondu de l'autre | les couches mesurées au zoom |
| `FaceCamera` | false | le croissant garde son plan |
| `MinLength` | 0,05 | — |

La largeur de l'arc est l'écart entre les deux Attachments : la longueur de la tête de l'arme plus 1 stud environ. Elle se règle à l'œil dans le LAB. Rappel : sur un Trail, l'axe vertical de l'image court le long du ruban.

**V2**, pour les coups lourds et la casse :
- un croissant en 3D, `FX_SwingArc` : un MeshPart plat en demi-lune, d'au plus 200 triangles, avec une texture à fondu ;
- il est cloné au marqueur `Impact`, posé dans le plan du coup, et naît à sa taille ;
- il tient 0,1 s, puis passe de `Transparency` 0 à 1 en 0,1 s (`Quad`, `In`), en tournant de 20° dans le sens du coup ;
- un seul arc vivant à la fois par joueur.

### 6.2 L'impact, au marqueur `Impact`
**Ce qu'on a déjà** (`Config/Shatter`) :
- les fissures ;
- un flash au point de frappe (`FlashColor` 220, 240, 255 ; `FlashTime` 0,18 s) ;
- un léger tremblement pour celui qui frappe (0,1 s) ;
- un son de verre qui monte avec les dégâts (`PitchMin` 0,9, `PitchMax` 1,35).

Il faut seulement vérifier que le flash part dans l'image qui suit l'arc (0 à 33 ms).

**Ce qu'on ajoute** (V0 à régler à l'œil) :
- **Étoiles**, `FX_HitSparkle` : un `ParticleEmitter` avec `Rate` à 0 et `:Emit(4 à 6)` à chaque coup. Étoile blanche à 4 branches, `Size` de 0,6 à 0, `Lifetime` 0,2 à 0,35, `Speed` 4 à 8, `LightEmission` 1, `Drag` 6.
- **Éclats de la cible**, `FX_HitDebris` : `:Emit(5 à 8)` par coup, et 20 à 30 à la casse.
  - Ce sont des carrés, avec la texture intégrée `SquareParticle`, aux couleurs de la cible : verre de la vitrine (bleu très clair), bois ou carton pour un colis.
  - `Size` 0,15 à 0,3, `Lifetime` 0,4 à 0,6, `Speed` 8 à 14, `SpreadAngle` 50, `Acceleration` (0, −30, 0), `RotSpeed` ±200.
- **Pas de `Highlight` pour le flash** : Roblox en affiche 31 au plus (leçon de L-557).

### 6.3 Le chiffre et le compteur
- Notre chiffre flottant existe déjà (`Config/HitFeedback.Damage`) : blanc avec un contour sombre, il monte de 3,5 studs, vit 0,9 s, naît à 40 % et prend sa taille en 0,15 s. Il est donc déjà proche du leur.
- Il lui manque deux choses :
  - une icône à gauche, par exemple l'icône `ICON_` de l'arme en main ;
  - peut-être une couleur chaude (question 3 d'[Analyse.md](Analyse.md)).
  
  Le modèle à habiller est `BB_Damage`, avec son `Label`, déjà au contrat.
- **Chez nous, tout part au marqueur `Impact`** : chiffre, flash et son en même temps. C'est plus net que leur décalage de 70 à 130 ms.
- Un compteur « x12 » près de la vitrine, s'il est voulu (question 4) : à chaque coup, `UIScale` de 1,25 à 1 en 0,1 s (`Quad`, `Out`). « SMASH! » quand la vitrine cède (L-827).

### 6.4 La casse : la récompense de fin de série
Chez nous, c'est la vitrine qui cède. On y met :
- l'arc V2 en grand, plein pendant 2 images, puis effacé en 0,17 s ;
- 20 à 30 éclats de verre ;
- le « SMASHED! » qui existe déjà dans le code ;
- le gain : l'accès au rayon.

Le son de la casse existe déjà (DEV-051) : on garde une seule couche.

### 6.5 Le son
- **Un son par coup**, au marqueur `Impact`. C'est le code qui le joue, côté client (rien dans l'animation), dans l'image du flash : visez 0 à 30 ms d'écart.
- **Goût de Clément** : grave et court, familier, sans aigu ni couches. Leur coup (bruit sourd de 200 à 300 Hz et note courte de 900 à 700 Hz) va dans ce sens.
- Pas de « whoosh » à `SwingStart`, sauf si Clément le demande.
- Le choix se fait dans SON-008, par écoute à l'aveugle.

### 6.6 Coût et réglages
- L'arc et les éclats ne s'affichent que pour le joueur local et pour les autres joueurs à moins de 60 studs. La valeur existe déjà : `HitFeedback.Damage.OtherMaxDistance`.
- Le mode performance des réglages coupe les étoiles et les éclats, mais garde l'arc, comme leur « Réduire les effets ».
- On utilise toujours `:Emit`, jamais un `Rate` qui tourne en permanence. Un seul arc vivant par arme.

### 6.7 À montrer à Clément (vidéo dans le LAB)
Avec la batte, puis le marteau, faire 8 coups sur une vitrine, filmés de dos puis de côté. On vérifie trois choses :
- l'arc se lit bien ;
- il ne cache pas la vitrine ;
- il ne fait pas « anime ».

## 7. Ce qu'on ne reprend pas
Leurs mots (« CHOP! », « BRISÉ ! », « CRITICAL! »), leur bandeau de coup spécial avec son kanji, leurs icônes, leurs sons et leurs éclats verts de bambou. Nos éclats prennent la matière de nos cibles.
