# centreui (L-1025) : tout ce qui grossit part de son centre

## Ce qui change pour le joueur
Les animations de taille ci-dessous gardent le centre de l'élément fixe. Durées, courbes et tailles inchangées ; au repos, `AnchorPoint` et `Position` de Clément sont rendus exactement.

La cause du compte à rebours : `UI_HUD.HeistTimer.Box` est ancré en (0, 0) et saute à chaque seconde ; il s'étirait donc depuis son coin haut gauche vers le bas à droite.

## (a) Corrigé dans le code
| Élément | Ancre dans l'écran | Animation |
|---|---|---|
| UI_HUD.HeistTimer.Box (HEIST, POLICE IN) | 0, 0 | saut à chaque seconde |
| UI_HUD.HeistTimer | 0,5 ; 0 | apparition, disparition |
| UI_Chase.RunBanner | 0,5 ; 0 | entrée et battement |
| UI_Escape.Banner, Banner.BoxIcon | 0,5 ; 0 et 0,5 ; 1 | entrée, sortie |
| UI_Escape.SecuredBanner, SecuredBanner.ItemIcon | 0,5 ; 0 et 0, 0 | chute et saut |
| UI_TheftAlert.Banner | 0,5 ; 0 | ouverture, fermeture (aussi quand il descend sous le chrono de police) |
| UI_SkillTree : CashPill, Hint, HelpLabel, InfoPanel, CloseButton | bords | ouverture, fermeture, sauts |
| UI_Announce.Banner (Appear = Pop) | 0,5 ; 0 | entrée, sortie |
| Header.Title de Wheel, Rebirth, WeaponShop, AuraShop, Settings, FittingRoom, Index_v3, Displayed, DiamondShop (Appear = Stamp) | 0 ; 0,5 | tampon |
| UI_NextPurchase_F2R.Banner.Icon | 0, 0 | saut à l'achat |
| UI_Index_v3.Root.Window, Window.Detail.IconFrame.DetailIcon, Window.Rewards | 0, 0 | entrée, sauts |
| Copies de BB_Gain.Row (« +X ») | 0, 0 | apparition au-dessus du joueur, sur la plaque, au tapis |
| Copie de UI_HUD.CashFly.CounterPop (« +$X » du compteur) | 0 ; 0,5 | apparition |

Règle commune dans `Controllers/UI/Motion` : `Motion.Center(élément, uiScale)` et `Motion.Uncenter`. Pop, ScaleTo, Open, Close, Show, Hide, Swap et Appear (Pop, Stamp) l'appliquent seuls : un futur écran animé par eux est centré, quel que soit son `AnchorPoint`, sauf s'il est rangé par une liste ou une grille.

Texte sans fond collé à gauche ou à droite de sa case (titres, « +$X ») : le point fixe est le milieu du texte, pas de la case, sinon le texte glisserait de côté.

## (b) À coller pour Clément
**À changer dans l'écran** (même place à l'écran au repos, `Size` inchangée) :

| Chemin | AnchorPoint actuel | Position actuelle | AnchorPoint à mettre | Position à mettre |
|---|---|---|---|---|
| StarterGui.UI_Rewards.Root.Tabs.DailyTab.TabAlert | 0, 0 | {0.7236, 0}, {-0.14904, 0} | 0.5, 0.5 | {0.91173, 0}, {0.17378, 0} |
| StarterGui.UI_Rewards.Root.Tabs.PlaytimeTab.TabAlert | 0, 0 | {0.7236, 0}, {-0.14904, 0} | 0.5, 0.5 | {0.91173, 0}, {0.17378, 0} |
| StarterGui.UI_Lockpick.ResultLabel | 0.5, 1 | {0.71, 0}, {0.36, -10} | 0.5, 0.5 | {0.71, 0}, {0.33322, -10} |
| StarterGui.UI_Lockpick.ResultLabelShadow | 0.5, 1 | {0.71, 0}, {0.36504, -10} | 0.5, 0.5 | {0.71, 0}, {0.33826, -10} |
| ReplicatedStorage.Assets.UI.BB_GuardShout.Bubble | 0.5, 0 | {0.45, 0}, {0, 0} | 0.5, 0.5 | {0.45, 0}, {0.36, 0} |
| ReplicatedStorage.Assets.UI.BB_GuardShout.Bang | 0.5, 1 | {0.94, 0}, {0.95, 0} | 0.5, 0.5 | {0.94, 0}, {0.45, 0} |
| ReplicatedStorage.Assets.UI.BB_ShelfOpen.Row | 0, 0 | {0, 0}, {0, 0} | 0.5, 0.5 | {0.5, 0}, {0.5, 0} |

Les éléments du tableau (a) n'ont pas besoin d'être changés.

**Éléments rangés par un UIListLayout ou un UIGridLayout** : la liste les place elle-même, ni l'`AnchorPoint` ni la `Position` ne peuvent les recentrer, et le code n'y touche pas. Relevés le 23/12 :
- gain : `UI_HUD.BottomLeft.StatsPanel.CashRow` et `SpeedRow` (liste verticale, gauche/bas), `CashRow.CashIcon` et `CashRow.Income` (liste horizontale, gauche/centre) ;
- boutons du HUD : enfants de `UI_HUD.LeftRail`, `LeftRailTouch`, `TopLeftRow` ; cases de `UI_Hotbar.Bar` ;
- cartes et onglets : `UI_WeaponShop.Root.List`, `UI_AuraShop.Root.List`, `UI_DiamondShop.Root.Window.PacksList` et `Root.Tabs`, `UI_Displayed.Dock.Panel.List`, `UI_Inventory.Root.Window.Tabs`, `UI_Rebirth.Root.Window.Body`, `UI_Index_v3` (List, Cards, Categories, MutationTabs) ;
- autres : `UI_Toast.Stack`, `UI_PawnShop.Dialog.Choices`, lignes de `BB_Reveal.Lines`.

Solution possible, à décider ensemble : dans chaque élément, un cadre intérieur (taille {1, 0}, {1, 0}, ancre 0.5, 0.5, position {0.5, 0}, {0.5, 0}) qui contient tout le dessin ; le code ferait grossir ce cadre et non la case. Il faut un nom convenu et un petit ajout côté code.

## Laissé volontairement
- `UI_TutorialGesture` Hand et Cursor : le point fixe est le bout du doigt.
- Barre d'objectif du tapis (copie de BB_TreadmillGoal) : elle s'adapte à la largeur de l'écran en restant collée à sa marge du haut.
- Barres de progression, volets noirs de la capture, zoom de l'arbre, panneau 3D des présentoirs : ils se remplissent ou s'ouvrent d'un côté exprès.
- Modules visuels de Clément (Rendu.luau, Audio61, ShelfOpen/V29) : ni modifiés, ni relevés élément par élément.
- Contrôleurs d'autres agents, non modifiés : WantedController (sa croix passe par Motion.Pop, donc corrigée sauf si elle est dans une liste), IndexController (idem).

## Vu au passage, pas corrigé
`IndexController.deny` (bouton qui tremble quand il n'y a rien à réclamer) lit la `Position` pendant le survol et la réécrit telle quelle : si la souris part pendant le tremblement, un bouton pas centré peut rester décalé. Même défaut que celui corrigé dans `SkillTree/Fx.shake` le 11/12 (`Motion.Unplaced` / `Motion.Placed`).

## Coût
Rien par image : une ou deux lectures de taille au début de chaque animation. Pour les éléments à contrainte (RUN!, bandeaux), un signal sur la taille du parent, coupé à la fin.

## Preuves
- Banc neuf `centreui` : 123 vérifications, 0 échec, vrais Motion, Appear, HudController, UiFeelController, SecuredBanner, GainController et `placeBanner`. À chaque image, le centre reste à moins de 0,05 px de sa place de repos ; à la fin, `AnchorPoint` et `Position` d'origine. 20 mutants, tous rouges.
- Voisins verts sur f8c3b60b : a299, a222, f73c1, fxshake, bandeau2212, l898, a507, a189 (reçu « Validation : OUI »).
- Typecheck : 28 / 1, aucune erreur nouvelle.
- Limite : la géométrie du banc est calculée par un faux Roblox (un UIScale grossit autour de l'AnchorPoint). Le rendu réel, dont la mesure du texte des titres, n'a pas été vu en Play. Les bancs exécutés ne couvrent pas la fenêtre de l'arbre avec son vrai contrôleur (éléments recréés à leurs mesures) ni `UI_NextPurchase_F2R` et `UI_Index_v3` (corrigés par la fonction commune, pas rejoués un par un).

## À regarder en jeu
Un braquage jusqu'à la fin du chrono (HEIST, POLICE IN, RUN!), l'objet ramené, un « +$X », puis l'ouverture de l'arbre et d'une boutique.
