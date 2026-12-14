# Règles de Clément pour l'outil Figma → Roblox (et tout écran d'UI)

Tenu à jour à chaque retour de Clément. Toute session ou tout agent qui fait un écran les relit avant de rendre quoi que ce soit, et le convertisseur vérifie lui-même ce qui se mesure (section « Contrôles automatiques »). Une erreur listée ici ne doit plus revenir. Source détaillée : `StealAShop-Art/_Vault/Savoir/Gouts_de_Clement.md` (lignes du 13 et du 14/12).

## Jamais

1. **Jamais redessiner un visuel** (flèche, chevrons, particules, piles de billets ou de chaussures, icône) : prendre **le PNG de Figma** ou l'asset déjà validé et le mettre dans le jeu. S'il manque, le dire à Clément, qui publie ou fournit l'image (14/12 : flèche rouge refaite en cubes, chevrons redessinés, liasse pixelisée).
2. **Jamais un bouton inventé** : la recette validée seulement (`_Vault/UI/Boutons_valides.md`, verts de prix de la boutique v8.6, BUY des bandeaux Unlocked) : contour sombre, **ombre avec son contour**, coins presque droits (6 %), **texte centré sur le bouton sans compter l'ombre** (14/12 : CLAIM du Daily vert clair à losanges refusé).
3. **Jamais d'en-tête différent des fenêtres validées** : bandeau cloné de la boutique de trails ; titre à 0,55 de la hauteur du bandeau, centré verticalement ; croix à environ 0,72 du bandeau, à l'intérieur ; pas de carré noir sous la croix.
4. **Jamais une image de pack de temps** (badges « 10 MIN », « 1H », « 3H ») à la place de l'image propre de la maquette.
5. **Jamais un ID de Decal** dans un ImageLabel : résoudre l'ID d'image (LoadAsset) et vérifier `Success`.
6. **Jamais de contour blanc sur un onglet sélectionné**, jamais de fond noir à bords arrondis pour un temps, jamais de rond vert avec coche (« trop IA »), jamais de carré à point blanc pour une étoile.
7. **Jamais un élément coupé** : pas de carte ou de bouton à moitié visible, pas de contour rogné par `ClipsDescendants` (le contour du jour courant sort de la carte : `Today_DayN`), pas d'onglet qui passe au-dessus d'une autre frame.
8. **Jamais changer un nom du contrat** (`src/shared/Contract/UI.luau`) : `List` et non `Cards`, `DailyPage`, `PlaytimePage`, `GiftPage`… Un écart se signale, il ne se « corrige » pas de notre côté.
9. **Jamais de Highlight**, jamais de forme Neon qui imite un halo ; effets en particules, Beam, Trail, lumières, ou animations UI par attributs.

## Toujours

1. **Textes** : en proportion de l'écran (TextScaled + `UITextSizeConstraint`), **11 px minimum** sur le plus petit téléphone (667 × 317), aucun débordement ; facteur de police Montserrat 0,863, Luckiest Guy 1,055 ; Roblox ignore `LineHeight`.
2. **`ScreenInsets = None`** pour un écran plein (sinon 844 × 370).
3. **Pastilles « ! »** rondes, sans fond carré (contour Round, pas Miter).
4. **Icônes centrées verticalement** entre le titre et le nom de la case ; noms sur 2 lignes quand ils le sont dans Figma.
5. **Argent** : les images d'argent de la boutique, par valeur croissante (liasse, pile, coffre, plusieurs coffres) ; **chaque argent donné rapporte aussi de la vitesse** (basket rouge `UI_Icon_SpeedBoost` + « +N min speed »).
6. **Quantités visibles** : autant d'objets que le multiplicateur (×2 = 2 chaussures, ×4 = 4…), avec les images de Clément.
7. **Animations** (aucun script dans l'UI) : attributs lus par le code de Cantin — rayons et sunbursts qui tournent (`FigmaSpin`), reflets (`Gleam`), petites étoiles qui scintillent (`Twinkle`), **ronds du fond qui défilent lentement en diagonale vers le bas à droite** (`Scroll`).
8. **Day 7 / grosse récompense** : un objet qui donne envie et respire la richesse (Day 7 = Dragon Egg), valeur lue dans Config.
9. **Vérifier avant de montrer** : rendu à 844 × 390, 667 × 317 et 1920 × 1080, **zoom ×3**, planche « Figma | rendu | écarts » ; un écran n'est fini qu'après une capture dans le DEV comparée à la maquette.
10. **Un sujet à la fois** : un écran montré, validé, posé dans le DEV, puis envoyé à Cantin dans la liaison.

## Ce que Clément a aimé (à garder)

- Daily v22 et Playtime v23 (recette de carte : rayons, motif de points, gros titre, image centrée, nom en gros sur 2 lignes).
- Boutique v8.6 (« magnifique »), améliorations v4, bandeaux Unlocked (« clearly nice »).
- Particules de pose d'un objet sur le présentoir (« pixel perfect »).
- Admin panel v5 (« vraiment une bonne tête »).

## Contrôles automatiques (dans le convertisseur)

À chaque génération, le convertisseur refuse ou signale :
- un texte sous 11 px à 667 × 317, ou qui déborde de son cadre ;
- une image sans ID, ou un ID connu comme Decal ;
- un nom absent du contrat ou renommé ;
- un `ScreenInsets` autre que `None` ;
- un élément coupé par un parent qui coupe (`ClipsDescendants`) ;
- un contour en Miter sur un cadre rond.
