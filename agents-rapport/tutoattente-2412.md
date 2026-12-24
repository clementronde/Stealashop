# Tuto : l'attente de l'antivol se voit, et les explications en grand (L-1040, 24/12)

Statut : **Codé · Vérifié auto**, pas joué, rien poussé. Interrupteur `TutoWaitBar` : DEV seul. Place DEV v2960 relue en Edit, en lecture seule.

## Ce que voit le joueur
- **L'antivol** : la barre apparaît d'un petit rebond avec son cadenas et se remplit sans à-coups, avec « WAIT 5 SECONDS », « WAIT 4 SECONDS »… Puis barre pleine, cadenas ouvert, « UNLOCKED! », et TAKE YOUR ITEM. Pas de coche verte à ce passage.
- **La petite ligne** : SPEED en violet sous RUN ON THE TREADMILL, WINDOWS en orange sous GO TO THE TOOL SHOP.
- **La batte prise en main** pour la première fois après le tuto : « BAT: ONLY FOR HITTING PLAYERS! » en grand, 3 s.
- **La batte sur une vitrine** : « BREAK WINDOWS WITH YOUR TOOL! » en grand, 3 s, à la place du petit message du bas.

## Écarts et choix, par rapport à la note de Clément
| Sujet | Ce qui est fait | Pourquoi |
| --- | --- | --- |
| Moment de la phrase de la batte | À la première prise en main après le tuto, pas à la fin du tuto | `Hints.BatOutro` ne s'affiche plus depuis `TutorialBatLater` (DEV et PROD) : c'est la ligne `BatTip` qui explique la batte |
| Ligne `BatTip` | Son titre « BAT: FOR HITTING PLAYERS » laisse la place à la carte ; la règle de la zone safe reste 6 s en haut | Sinon la même phrase deux fois à l'écran |
| Durée de « UNLOCKED! » | 0,5 s au moins, et jusqu'à l'indice du serveur, qui contrôle toutes les 0,5 s : 0,5 à 0,6 s en général, plus si le réseau traîne | Le serveur reste maître |
| Tuto à 8 consignes (éteint) | « UNLOCKED! » remplace « UNLOCKS IN 1s » dans la petite ligne ; la consigne reste DISPLAY YOUR ITEM | Le décompte est là dans ce tuto |
| Son | Le tic déjà joué à ce passage, au moment de « UNLOCKED! ». `UI_Tuto_Unlock`, absent de la place, le remplacera tout seul | Un seul son par geste |
| Message du cadeau | Sur une seule ligne, interrupteur allumé | La nouvelle petite ligne n'en tient qu'une |
| Autres messages du bas | Ils attendent les 3 s de la carte, puis reviennent | « Jamais les deux » |
| Pendant une poursuite | Le petit message du bas, comme avant | Le masque de la poursuite cache `UI_Explain`, le message serait perdu |

Valeurs V0 : rebond en 0,35 s (celui du message du cadeau) ; la carte s'éteint sans animation.

## Contrat (`Contract/UI.luau`, pas touché)
Dans `UI_TutorialObjective`, après `ProgressBar.Fill` :
```lua
		{ Path = "ProgressBar.LockIcon", Class = "GuiObject", Optional = true, Note = "pas de cadenas pendant l'antivol" },
		{ Path = "ProgressBar.LockOpenIcon", Class = "GuiObject", Optional = true, Note = "pas de cadenas ouvert à « UNLOCKED! »" },
```
Après la table de cet écran :
```lua
table.insert(UI.Screens, { Name = "UI_Explain", Class = "ScreenGui", Optional = true, Elements = { { Path = "Card.Message", Class = "TextLabel", Optional = true, Note = "petit message du bas à la place" } } :: { Element } })
```

## Code
- `TutorialV4Controller` : `V7S.Wait` lit `UnlockAt` sur l'objet du joueur posé au sol, `V7S.FillWait` remplit la barre à chaque image, `V7S.DrawWait` montre les cadenas. `Shared/TutorialV4` : consigne, part passée, textes en couleur.
- Fichier neuf `Controllers/UI/Explain.luau`, appelé par `NotifyController` ; `UI_Explain` ajouté à `PanelFocus.Keep`. Textes dans `Config/Tutorial` et `Config/Bat`.
- `TutorialController`, `BatController` et le serveur : pas touchés.

## Place et téléphone (calculé sur les tailles posées, pas vu en jeu)
Consigne à 13 % de la hauteur, carte à 74 %, de 19 à 81 % de la largeur : elle ne touche ni la consigne ni le bouton de saut de Roblox (844 × 390 : carte jusqu'à x 684, saut à partir de x 749 ; tablette 1024 × 768 : 829 et 854). Elle laisse passer les touches.

## Preuves
- **Bancs, commit `31b48578`** (arbre `src` c6c4e903), dossiers dans `.lancements-bancs/` ; 45 bancs verts, 2 rouges d'avant :
  - `20261224-181442-31b48578` : `Validation : OUI` ; `tutoattente` (509 vérifications), `tutov4`, `l842`, `batrewind`, `coups2212` ;
  - `20261224-165638-31b48578` : `tutoattentemut`, `tutosaut`, `tutocourt2212`, `dixminutes`, `tutoreward2212`, `tutogift`, `tutohotbar`, `tutojump`, `tutoguide`, `tutodefend`, `tutonight`, `debut2212` (ses quatre délais, dus à la charge du PC, sont rejoués à côté) ;
  - `20261224-182513-31b48578` : `tutov5`, `tutov7coupe`, `hud1612`, `panneaux1612`, `coteobjet`, `bandeau2212`, `petitssons`, `unlockv5`, `ecransvol`, `centreui`, `argentmanque`, `correctifsecrans`, `petitsecrans` ;
  - `20261224-165641-31b48578` (arrêté à 19 reçus, tous verts, la suite rejouée au-dessus) : `l824`, `a503`, `a492`, `a508`, `hudmaskintent`, `a477`, `a68`, `a472`, `a507`, `a521`, `l794`, `l816`, `l881`, `sons1412`, `fidelitechase`.
- **Deux rouges, une seule cause, déjà sur la base** : `tutov7` (171 sur 172), et `tutogiftcoupe` qui rejoue `tutov7`. La règle « aucune taille en pixels » date de la v7 ; la coche de 24 px de Clément (L-1037, commit `a8705702`) la contredit. Rejoué sur `36b034a9` sans mon code : même échec. Banc pas touché ; ligne 447 de `tutov7-banc/pure.luau`, à remplacer par :
```lua
check(not has((string.gsub(VC, "check%.Size = UDim2%.fromOffset%(size, size%)", "")), "fromOffset"), "aucune taille ni position en pixels (sauf la coche, 24 px : L-1037)")
```
- **Coupé = comme avant** : tout ce qui est à l'écran, image par image (consigne, petite ligne, coche, barre, messages du bas, sons, masques), comparé à l'arbre `36b034a9` : 50 états, identiques, avec les écrans d'aujourd'hui et ceux d'avant.
- **Typecheck** : 28 / 1 avant comme après, aucune différence.
- **Mutants** : 39, un par règle, tous rouges (`tutoattentemut`).

## Risque pour le joueur
P2 (affichage), mais dans la première minute : DEV jusqu'à l'essai. Le serveur décide seul de la fin de l'antivol ; objet introuvable : le décompte d'avant, sans barre.
**Avant la PROD** : publier la nouvelle petite ligne sans `TutoWaitBar` ni `TutoRewardScreen` écrirait le message du cadeau en deux lignes minuscules.

## Essai de Cantin (DEV, compte secondaire neuf, 4 min)
1. **Préparer** : DEV publié avec cette version, téléphone si possible, compte neuf.
2. **Faire** : jouer le tuto en entier ; à la fin, prendre la batte en main, puis frapper une vitrine avec.
3. **Observer** : la barre et son cadenas après PLACE IT ON THE FLOOR, « UNLOCKED! », puis les deux phrases en grand.
4. **Problème si** : la barre saute ou reste, une balise `<font…>` se lit, une phrase cache un bouton, ou tu n'as pas le temps de lire.
