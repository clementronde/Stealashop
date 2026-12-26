# Chrono du mini-jeu du verrou, à droite

`UI_LockTrap`, chrono du verrou, v2. **Clément a choisi A, la carte (26/12).** Ce qui est noté « B seulement » ou « En B » ne sert pas. **Ordre** : ton code cherche `UI_LockTrap.Counter` et, s'il est absent, garde l'écran d'aujourd'hui ; on pose dès qu'il est dans le DEV. Avant, la phrase s'écrirait par-dessus le chiffre.

**Demande de Clément (26/12)** : « pas tout afficher au centre […] Peut-être le mettre à droite […] Mettre que ce qui est essentiel. » Donc centre et haut vides, tout à droite, à la place de `RightRail`.

**Écran** : `UI_LockTrap.Counter`, à la place de `Banner`. Sa place est réglée pour téléphone et ordinateur : ne plus le déplacer (sans `Banner`, `place` ne fait plus rien sur cet écran).
- `Timer` : « 12s », vide à la fin (comme aujourd'hui).
- `Message` : vide pendant le décompte. À la fin, son attribut `EscapeText` (voleur) ou `EscapingText` (propriétaire). RichText allumé.
- `Red` et `Green` : cachés. `Green` pour le voleur en `Escape`, `Red` pour le propriétaire en `Escaping` et `Chase`. En B, ils sont dans `Gauge` : cherche-les en profondeur.
- `LockIcon` : visible pour le voleur en `Trapped` seulement.
- `Thieves` : visible pour le propriétaire seulement. `Template` : `Avatar`, `Holding` (cadre or, avec `ItemIcon`), `Cross`. Attribut `MaxHeads` (5 en A, 3 en B), les porteurs d'abord. Mêmes données que `UI_Wanted`.
- A seulement : `Timer` a deux places en attributs, `OwnerPosition` et `ThiefPosition` (à droite du cadenas).
- B seulement : `Gauge.Track.Fill`, `Size = UDim2.fromScale(1, temps restant / Duration)`.

**Ce que le code doit changer**
1. **Montrer l'écran au propriétaire** pendant `Hunt`, `Escaping` et `Chase`. Aujourd'hui il ne le voit jamais en `Hunt` : `LockTrapController.Step` le couvre dès que `AlertPlate()` répond, même si `UI_TheftAlert` est fermée, et `quietLockLine` (`TheftAlertController`) le fait taire dans les trois états.
2. **Cacher `UI_TheftAlert` et `UI_Wanted` tant que le propriétaire a un état du verrou**, puis les rendre si le vol continue. `UI_TheftAlert` est dans `HeistFeel.NeverMask` : l'ajouter à `Chase.HideScreens` ne suffira pas, il faut aussi `Also`, à vérifier avec un masque inverse. La sirène et la batte ne changent pas.
3. **Cacher aussi les annonces à tout le serveur** (`UI_Announce`) pendant le décompte : elles arrivent en haut au centre.
4. Le reste de `Chase.HideHud` et `HideScreens` est bon. Restent à l'écran : barre d'objets, `DropButton`, manette et saut.

`LockChase` est éteint en PROD : sans lui, le HUD reste et la colonne de droite est prise. Allumer le nouvel écran avec `LockChase` seulement.

**À tester en jeu** : deux joueurs, au téléphone et sur ordinateur. Le voleur et le propriétaire lisent les mêmes secondes à droite. Rien en haut au centre pendant 15 s. L'alerte rouge revient si le voleur sort avec l'objet.
