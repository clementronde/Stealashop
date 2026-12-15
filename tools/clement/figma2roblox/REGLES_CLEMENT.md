# Règles de Clément pour l'outil Figma → Roblox (et tout écran d'UI)

Tenu à jour à chaque retour de Clément. Toute session ou tout agent qui fait un écran les relit avant de rendre quoi que ce soit, et le convertisseur vérifie lui-même ce qui se mesure (section « Contrôles automatiques »). Une erreur listée ici ne doit plus revenir. Source détaillée : `StealAShop-Art/_Vault/Savoir/Gouts_de_Clement.md` (lignes du 13 et du 14/12).

## Jamais
- Jamais retirer un contenu validé (sous-titre, étiquettes de rareté, puce) pour gagner de la place : réduire l'image, les marges ou les espaces (14/12, boutique).
- **Jamais deux onglets collés** (redit le 14/12 sur l'Index) : toujours un écart visible entre onglets.
- Jamais de cadre dans un cadre sans raison ; jamais de bouton qui répète un texte déjà affiché (NOT FOUND sous « NOT FOUND YET ») ; un bouton n'existe que s'il fait une action (14/12).
- Jamais de contour blanc intérieur sur une carte de zone / d'image (réservé aux boutons et onglets) (14/12).

1. **Jamais redessiner un visuel** (flèche, chevrons, particules, piles de billets ou de chaussures, icône) : prendre **le PNG de Figma** ou l'asset déjà validé et le mettre dans le jeu. S'il manque, le dire à Clément, qui publie ou fournit l'image (14/12 : flèche rouge refaite en cubes, chevrons redessinés, liasse pixelisée).
2. **Jamais un bouton inventé** : la recette validée seulement (`_Vault/UI/Boutons_valides.md`, verts de prix de la boutique v8.6, BUY des bandeaux Unlocked) : contour sombre, **ombre avec son contour**, coins presque droits (6 %), **texte centré sur le bouton sans compter l'ombre** (14/12 : CLAIM du Daily vert clair à losanges refusé).
3. **Jamais d'en-tête différent des fenêtres validées** : bandeau cloné de la boutique de trails ; titre à 0,55 de la hauteur du bandeau, centré verticalement ; croix à environ 0,72 du bandeau, à l'intérieur ; pas de carré noir sous la croix.
4. **Jamais une image de pack de temps** (badges « 10 MIN », « 1H », « 3H ») à la place de l'image propre de la maquette.
5. **Jamais un ID de Decal** dans un ImageLabel : résoudre l'ID d'image (LoadAsset) et vérifier `Success`.
6. **Jamais de contour blanc ni jaune sur un onglet sélectionné** (14/12 : il est enfoncé, voir « Toujours » n° 11), jamais de fond noir à bords arrondis pour un temps, jamais de rond vert avec coche (« trop IA »), jamais de carré à point blanc pour une étoile.
7. **Jamais un élément coupé** : pas de carte ou de bouton à moitié visible, pas de contour rogné par `ClipsDescendants` (le contour du jour courant sort de la carte : `Today_DayN`), pas d'onglet qui passe au-dessus d'une autre frame.
8. **Jamais changer un nom du contrat** (`src/shared/Contract/UI.luau`) : `List` et non `Cards`, `DailyPage`, `PlaytimePage`, `GiftPage`… Un écart se signale, il ne se « corrige » pas de notre côté.
9. **Jamais de Highlight**, jamais de forme Neon qui imite un halo ; effets en particules, Beam, Trail, lumières, ou animations UI par attributs.
10. **Jamais un motif de bouton différent de Figma** (14/12, odds) : les carreaux du motif (croisillons fins) ont la même taille, la même transparence et la même place que dans Figma — dans la face du bouton, sous le contour, jamais sur l'ombre ; corrigé dans le convertisseur pour tous les boutons. Et le motif reste **discret** : « on ne voit que ça » (14/12) → carreaux plus petits ou moins opaques, jamais plus visibles que le texte. Choix du 14/12 : **variante C** = opacité divisée par 2 et carreaux 2 fois plus petits que la maquette d'origine.
11. **Motif des boutons = variante C (Clément, 14/12)** : le croisillon (image `214bdeef`, fusion OVERLAY) a une opacité **divisée par 2** et des carreaux **2 fois plus petits** qu'au premier essai (« on ne voit que ça »). Appliqué dans Figma sur tous les rectangles concernés (donnée `f2r_tool/patC = 1`) et dans le convertisseur (`_tint_blended_image` : opacité Roblox = 0,5 x l'opacité de Figma, teinte de la couleur du fond ; `f2r_patch_c.py` met à niveau une ancienne extraction une seule fois). Le Quilt de 70 px (Daily CLAIM, « 19 », BUY) est un autre motif : inchangé.
12. **Un masque Figma n'est jamais dessiné** : le groupe qui le porte coupe ses enfants (`ClipsDescendants`, coins du masque) ; les rayons restent dans leur case.
- Jamais une croix plus haute ou plus large que le rectangle de son bandeau, sur téléphone comme sur PC (redit le 15/12 pour le feedback et l'admin en PC) : contrôle automatique obligatoire aux 3 tailles.
- Jamais un bouton (ni son ombre) qui dépasse de la frame qui le contient (15/12, boutons de prix de la boutique) : contrôle automatique aux 4 tailles.
- Jamais deux compteurs qui disent presque la même chose côte à côte (Index : « UNLOCKED 9/72 » + « 4/12 … AT 12/12 » refusé le 15/12) ; jamais un libellé d'état inutile (« CLAIMED », « COMMON 74 % » dans le détail de l'Index).
- Jamais de prix barré ni de promotion dans la boutique (15/12).
- Jamais interpréter une référence de Clément de mémoire : mesurer l'image (position d'un texte par rapport au bord, tailles relatives) avant de donner la consigne (15/12, « tu n'as pas vraiment regardé les images »).

## Toujours
- Toujours les alertes et bandeaux (vol, Unlocked, ruban d'event) en haut au centre, presque collés au bord haut, petits (14/12).
- Toujours une bordure complète sur chaque fenêtre et sur le haut de son bandeau de titre ; croix petite et centrée verticalement sur la face du bandeau (14/12).
- Toujours des cadres et bandeaux rectangulaires (coins presque droits), jamais arrondis (rappel 14/12, Unlocked).
- **Fenêtre ≤ 75 % × 80 % au téléphone, ≤ 1000 px en PC, sous la barre Roblox, ratio verrouillé** (14/12, « Oui, réduis ») : la racine d'une fenêtre (boutique, rewards, admin, feedback, odds, améliorations ; onglets compris) fait `Size 0,75 × 0,80` de la zone sûre, avec `UIAspectRatioConstraint` au ratio de la maquette (`FitWithinMaxSize`) et `UISizeConstraint` de 1000 px de large au plus. Un bandeau (alerte de vol, nouvel achat, pastilles d'événement) garde sa taille de téléphone, ratio verrouillé, et grandit en PC comme la fenêtre (× 1,58). Option `--fit window|banner` du convertisseur (`--fit-node`, `--fit-lock`) ; il liste ensuite les polices < 11 px, cadres de texte < 13 px et boutons < 44 px de haut que la réduction provoque.
- **Bandeaux et fenêtres plus petits, retours téléphone (14/12 nuit)** : alerte de vol et Unlocked à 60 % de la maquette (`--banner-k 0.6`), en haut au centre, collés au bord haut de la zone sûre (`--banner-top 0.012`) ; ruban des événements tout en haut au centre, pastilles en bas à droite collées au bord droit (`--corner-y`), les suivantes vers la gauche ; Admin et Feedback à 65 % de la largeur au plus (`--win-w 0.65`). Police 11 px au minimum partout. Un écran de fenêtre sur plusieurs vues d'état (Index) : vue de base + éléments cachés repris des autres vues (`f2r_prep.py index_v6d`).
- Toujours le texte de rareté dans la couleur de sa rareté (14/12, Index).
- Toujours un écart visible entre un onglet latéral et le cadre de la fenêtre : un onglet ne touche jamais la fenêtre (redit 14/12).
- Rail d'onglets : une couleur par onglet (couleurs de boutons validés), jamais tous de la même couleur (admin, 14/12).
- Listes d'objets : tous les objets du jeu, chacun avec sa vraie icône ICON_ (jamais une tuile vide ou une sélection partielle) (14/12).
- Onglets et boutons NON sélectionnés (état Relief) : contour blanc interne aussi, comme tous nos boutons (14/12).
- Pas assez d'argent : le bouton d'achat reste normal (jamais grisé) ; alerte rouge seulement après le clic (14/12).

0. **Tout ce qui est choisi = enfoncé « Moyen »** : onglets ET boutons de choix (titres, durées, filtres, lignes actives, THIS / ALL SERVERS) ; jamais de contour jaune pour l'état choisi (Clément, 14/12).
0. **Contour interne blanc sur TOUS les boutons** (CLAIM, LIKE, FAVORITE, JOIN, prix, onglets…), recopié de la construction des boutons qui l'ont déjà (14/12) ; un texte dans un tampon (DONE) est centré verticalement dans son rectangle.
0. **Liseré clair intérieur des onglets** (DEFENSE / ATTACK / MONEY, et tout onglet qui l'a dans Figma) toujours rendu (14/12 : « il manque le contour interne… des onglets »).
0. **Contours des boutons et onglets = épaisseur des boutons du HUD** (14/12 : « ils sont trop gros là »), en proportion de la hauteur du bouton.

1. **Textes** : en proportion de l'écran (TextScaled + `UITextSizeConstraint`), **11 px minimum** sur le plus petit téléphone (667 × 317), aucun débordement ; facteur de police Montserrat 0,863, Luckiest Guy 1,055 ; Roblox ignore `LineHeight`.
2. **`ScreenInsets = CoreUISafeInsets`** (depuis le 14/12 : les fenêtres se posent sous la barre Roblox, zone sûre de 844 × 332 à 844 × 390 ; avant : `None`, elles passaient dessous).
3. **Pastilles « ! »** rondes, sans fond carré (contour Round, pas Miter).
4. **Icônes centrées verticalement** entre le titre et le nom de la case ; noms sur 2 lignes quand ils le sont dans Figma.
5. **Argent** : les images d'argent de la boutique, par valeur croissante (liasse, pile, coffre, plusieurs coffres) ; **chaque argent donné rapporte aussi de la vitesse** (basket rouge `UI_Icon_SpeedBoost` + « +N min speed »).
6. **Quantités visibles** : autant d'objets que le multiplicateur (×2 = 2 chaussures, ×4 = 4…), avec les images de Clément.
7. **Animations** (aucun script dans l'UI) : attributs lus par le code de Cantin — rayons et sunbursts qui tournent (`FigmaSpin`), reflets (`Gleam`), petites étoiles qui scintillent (`Twinkle`), **ronds du fond qui défilent lentement en diagonale vers le bas à droite** (`Scroll`).
8. **Day 7 / grosse récompense** : un objet qui donne envie et respire la richesse (Day 7 = Dragon Egg), valeur lue dans Config.
9. **Vérifier avant de montrer** : rendu à 844 × 390, 667 × 317 et 1920 × 1080, **zoom ×3**, planche « Figma | rendu | écarts » ; un écran n'est fini qu'après une capture dans le DEV comparée à la maquette.
10. **Un sujet à la fois** : un écran montré, validé, posé dans le DEV, puis envoyé à Cantin dans la liaison.
11. **Onglet choisi = enfoncé « Moyen »** (Clément, 14/12 ; plus **aucun contour jaune ni blanc** pour la sélection ; les autres onglets restent en relief). Valeurs exactes, contour noir inchangé :
    - ombre basse retirée (`Lip` / rebord masqué : le contour noir entoure la face seule) ; face **descendue de la hauteur de l'ombre** (5/44 d'un onglet de 44 px) ; texte et icône descendent avec la face, inchangés ;
    - face **× 0,82** (chaque couleur du `UIGradient` de la face multipliée par 0,82) ;
    - liseré intérieur (`Rim`, `UIStroke` Inner + `UIGradient`) assombri : mélange à 55 % vers `#1A335C` pour la couleur du haut, à 44 % vers `#386190` pour celle du bas ;
    - `InnerTop` : Frame de la taille de la face, `UICorner` de la face, fond `#0A0B10`, `UIGradient` Rotation 90, `Transparency` 0,50 en haut → 1 à 55 % de la hauteur ;
    - `InnerSides` : même Frame, `UIGradient` Rotation 0, `Transparency` 0,72 aux deux bords → 1 à 14 % et à 86 % de la largeur ;
    - pas de « inner shadow » dans Roblox : tout est en Frame + `UIGradient` + position. L'onglet choisi est celui qui porte `InnerTop` ; l'ancien cadre jaune (`TabSelected`, `Selected`) est supprimé ou caché.
    - **Deux états dans chaque onglet** (14/12) : `Relief` et `Pressed` (cadres de la taille de l'onglet, un seul visible) ; `Pressed` = contour noir de la face seule, face assombrie, `InnerTop`, `InnerSides`. Le texte et l'icône (`Label`, `TabIcon`) sont à part, au niveau de l'onglet. Règle appliquée par `f2r_prep.py two_states <json> <Conteneur>` après la préparation de chaque écran (odds : `BoxTabs` ; améliorations : `Tabs` ; admin, feedback, index : leurs rails), jamais à la main.
    - Figma : composant « Onglet · état (Relief / Enfoncé Moyen) » `1162:4572`, valeurs écrites dans le cadre `1156:4549`. Appliqué le 14/12 aux odds v6.2, améliorations v4, admin v7 (onglets et sous-onglets), feedback, index v2.

12. **Écarts égaux entre étages empilés** (Clément, 14/12, carte VIP) : quand une carte empile trois étages (titre, rangée de pastilles ou de tuiles, boutons), les **deux écarts** entre étages sont égaux, mesurés de bord à bord sur ce qu'on voit : bas visible du titre (contour compris), haut et bas de la rangée, haut du bouton **contour noir compris**, bas du bouton **sans l'ombre** (le rebord foncé du dessous). Jamais des pastilles collées aux boutons avec du vide sous le titre. À vérifier sur toute carte à plusieurs étages (VIP, caisse exclusive, Starter Pack) : on mesure en pixels sur un zoom ×3, pas à l'œil.
- Toujours, dans une case de récompense : icône centrée dans la case, texte petit et serré collé en bas, sous l'icône (redit le 15/12, jours 1, 3, 6, téléphone et PC).
- Toujours mettre l'objet en avant : c'est l'élément le plus important d'une case (boutique, Index, alerte de vol) ; on réduit le texte ou les marges avant de réduire l'objet (15/12).
- Toujours des largeurs de cases de rareté en crescendo dans la boutique : une rareté plus haute n'est jamais moins large qu'une plus basse (15/12, Légendaire plus large que Mythique refusé).
- Index : 4 objets par ligne, nom en haut de la case, icône la plus grande possible (15/12).
- Alerte de vol : la valeur ($/s) en bas de la case, l'objet en 3D au-dessus (15/12).
- Bandeau « New trail / weapon unlocked » : l'icône du trail ou de l'arme concerné (15/12).
- Boutique : le pourcentage de chaque rareté au-dessus de sa case, hors de la case ; la case est pour l'objet (le plus grand possible) et le nom de rareté (15/12).
- Toujours un bandeau de titre collé à la frame du dessous (aucun espace) et plus large qu'elle, débordant des deux côtés (15/12, Unlocked).
- Toujours montrer la progression d'une récompense par la quantité de son icône, pour chaque récompense de la case : argent (billet, liasse, coffre) ET speed (1, 2, 3 chaussures) (15/12).
- Boutons d'achat multiple : prix en gros dans le bouton (taille inchangée), « Buy x1 / x3 / x10 » petit, À CHEVAL sur le bord bas du bouton (moitié dedans, moitié dessous) ; les % d'objets petits, à cheval sur le bord haut de leur carte (15/12).

## Refusé (à ne plus refaire)
- Index v5 (14/12) : copier une référence = mêmes proportions mesurées (largeur des colonnes, taille des cases, place du vide), pas seulement la même liste d'éléments. Nos fenêtres sont toujours trop grosses : mesurer la référence en % de l'écran et s'y tenir. Une case d'objet = nom au-dessus, objet, rareté en dessous, rien d'autre.
- En-tête de fenêtre différent des autres (Feedback, 14/12) : toujours cloner l'en-tête d'une fenêtre validée, titre centré verticalement sur la face du bandeau.

- Sélection d'un onglet par **contour jaune** (double ou à la place du noir, fin ou épais) : « ça fonctionne pas » (14/12).

- Alerte de vol v3/v4 (14/12) : grand bandeau rouge plat en dégradé, rond noir avec icône, panneau intérieur assombri : « trop IA, pas dans la DA des autres UI ».

13. **Jamais une flèche dessinée** (14/12, boutique) : la flèche jaune ×1 → ×2, la flèche de l'alerte, les chevrons sont le PNG exporté de Figma (`data/images/gainarrow.png`, `thfarrow.png`, `chevprev.png`), posé en ImageLabel. Aucune flèche faite de cadres ou de formes, dans aucun écran.
14. **Une seule taille pour toutes les lignes de progression** (14/12, améliorations) : « 60 s → 90 s », « 38 HP → 42 HP », « 3 %/s → 4 %/s »… ont la même taille fixe sur chaque ligne (celle de « 38 HP → 42 HP »). Un texte RichText (valeur d'arrivée en vert par `<font color>`) n'est jamais en `TextScaled` : Roblox calculerait la taille sur la chaîne avec ses balises. L'aperçu hors Studio dessine la vraie couleur des balises.
15. **Un tampon est centré dans son rectangle** (14/12, Free Gift) : le texte du tampon (DONE…) occupe toute la largeur du rectangle et est centré en largeur ET en hauteur (`TextYAlignment = Center`), jamais collé en haut de sa boîte.
16. **Liseré intérieur des boutons = recette validée** : blanc 0,55 → 0 (arrêts 0 / 0,55 / 0,9), épaisseur 3,5 % de la hauteur, contour noir extérieur 6,5 % de la hauteur (`f2r_prep.rim_recipe`, appliqué à LIKE / FAVORITE / JOIN / BUG / IDEA).
17. **Une grille que le code remplit** (14/12, admin GIVE) : un `ScrollingFrame` (défilement vertical, `AutomaticCanvasSize` Y, barre de 5 px visible) avec un seul `Template` caché et un `UIGridLayout` à rangées entières ; les `Preview_n` ne vivent que dans Figma (`--drop-previews`).
18. **Liseré blanc intérieur sur tous les boutons, copié des boutons existants** (14/12, Free Gift) : jamais un contour posé sur la face. Chaque bouton qui l'a dans Figma reçoit la construction des onglets et du « 19 » de la boutique : cadre `Rim` de la taille de la face, mêmes coins, sans fond, contour INTÉRIEUR blanc 0,55 → 0, 3,5 % de la hauteur, au-dessus de la face (`f2r_prep.rim_recipe`, appliqué à CLAIM, LIKE, FAVORITE, JOIN, SEND, BUG, IDEA).
19. **Tampon centré à l'encre, pas à la boîte** (14/12) : en Luckiest Guy, les capitales sont plus hautes que le centre de la ligne ; la boîte du texte descend de 0,11 × la hauteur du rectangle (`STAMP_DY`, mesuré sur mon rendu : encre à 204,5 pour un rectangle centré à 204,5).
20. **Images posées par le code** (icône de l'objet : `ItemIcon`, `Icon_<objet>`, `Icon_lean…`, `IconImage`) : le calque reste un ImageLabel vide, jamais une image à publier (`f2r_prep.strip_code_images`).

## Ce que Clément a aimé (à garder)
- Index v6d (14/12) : mise en page copiée aux proportions mesurées de sa référence, une seule couche de fond, barre du bas qui devient CLAIM ALL, raretés en couleur.
- Odds (14/12) : contour blanc intérieur des onglets non choisis = cadre Rim de LIKE / CLAIM (6,25 % de la face), visible au zoom ×3 ; c'est la mesure pour tous les onglets.
- Feedback v2 (14/12) : l'en-tête d'une fenêtre se clone de l'admin (bande, police, croix), seule la couleur change.
- Admin ABUSE (14/12) : une ligne par événement avec DURATION en minutes + GO / STOP (STOP rouge quand il tourne, ligne cerclée de vert), liste tenue à jour depuis Config.
- Admin v7 (14/12) : rail en couleurs (palette admin_rail_colors) et tuiles GIVE avec la vraie icône, couleur de rareté.
- Pastilles d'events v4 (14/12) : ruban texte sans fond, vrai trèfle sans fond avec ×N en bas à droite toujours visible, bulle sombre au survol (1165:4549).
- Boutique v9 complète (14/12) : caisse exclusive, Starter Pack, VIP, Long Lock, boosts en une carte par ligne, Buy Cash et Buy Speed en tuiles (1168:4549).

- Alerte de vol B convertie : bandeau rose, nom du voleur, objet volé, flèche = PNG de Figma (14/12).
- Free Gift converti : contour interne blanc sur tous les boutons, DONE incliné et centré dans son tampon (14/12).
- Les 8 cartes de boost de la boutique v8.6 converties (Cash et Speed ×2 → MAX), flèche = PNG de Figma (14/12).
- Daily v22 et Playtime v23 (recette de carte : rayons, motif de points, gros titre, image centrée, nom en gros sur 2 lignes).
- Boutique v8.6 (« magnifique »), améliorations v4, bandeaux Unlocked (« clearly nice »).
- Particules de pose d'un objet sur le présentoir (« pixel perfect »).
- Admin panel v5 (« vraiment une bonne tête »), puis v7 choisie (14/12).
- Alerte de vol v5 piste B (14/12) : petite fenêtre Rewards + cartes du Daily, faite uniquement de nos briques.
- 15/12 : admin, drop chances, pastilles d'events, feedback et améliorations F2R validés au téléphone et en PC (DEV v2542).
- 15/12 : carte pub du tapis v5 (copie mesurée d'une référence qui marche, seule l'icône change) ; Récompenses v16, Index v17, alerte de vol v14 validés.

## Contrôles automatiques (dans le convertisseur)
- **Contrôle final dans Studio, obligatoire (14/12)** : après la pose, lancer `figma2roblox/f2r_check_studio.luau` (TextFits à 844 × 390, 844 × 421 et 1920 × 1022) ; « 0 coupés » avant de montrer l'écran. Le rendu hors Studio ne suffit pas : Roblox ne dessine pas un texte TextScaled sous ≈ 12 px, un cadre de 7 px coupe le mot (« EPIC » devenu « EPI » dans la boutique v9 posée). Tout cadre de texte fait au moins 13 px de haut à 844 × 390.
- Titres exportés en image : contour et ombre jamais rognés (export avec les bornes de rendu, marge) ; un pixel opaque sur le bord gauche ou droit de l'image = coupé (14/12, « les titres sont crop à gauche et à droite »).
- Avant tout envoi : chaque texte (TextBounds) tient dans son cadre et dans celui de son parent avec 2 px de marge, à 844 × 390, 844 × 421 et PC ; « textes coupés : 0 » écrit sur la planche (14/12, étiquettes EPIC / LEGENDARY rognées dans la boutique v9).

À chaque génération, le convertisseur refuse ou signale :
- un texte sous 11 px à 667 × 317, ou qui déborde de son cadre ;
- une image sans ID, ou un ID connu comme Decal ;
- un nom absent du contrat ou renommé ;
- un `ScreenInsets` autre que `CoreUISafeInsets` ;
- un élément coupé par un parent qui coupe (`ClipsDescendants`) ;
- un contour en Miter sur un cadre rond ;
- un motif en tuiles dont la taille d'origine Figma est inconnue (TUILE) ;
- des rayons (Sunburst, Rays) qui sortent de leur case sans cadre qui coupe (RAYONS).

- **Boutons de choix** (14/12, Clément) : plus de jaune pour l'état choisi ; `Relief` + `Pressed` comme les onglets, `Selected` caché, `Dim` visible au repos seulement. Commande : `f2r_prep.py admin_choice_states` (admin) ; `admin_rebuild.sh` reconstruit tout.

- **Les non choisis ne sont pas grisés** (14/12, Clément) : quand un bouton ou un onglet est enfoncé, les autres restent dans leur couleur normale, en relief, sans voile. `Dim` reste caché (il n'existe plus que pour un bouton désactivé, comme SEND sans texte) ; `Shade` est un cadre vide, rien ne s'assombrit. Dans le convertisseur : `two_states_tab` cache `Dim`, `f2r_prep.py dim_off <json...>` le fait pour les écrans déjà préparés.
- **Croix (15/12)** : le convertisseur mesure chaque `CloseButton` / `Close` dans son bandeau (`CROIX`) : marge d'au moins 3 px réels en haut et en bas à 844 x 390 et à 1920 x 1022 ; une croix trop grande est réduite autour de son centre.
