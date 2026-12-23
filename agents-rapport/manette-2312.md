# Lot manette2312 (23/12) : un joueur console peut-il tout faire ?

Statut : Codé, Vérifié auto (voir « Preuves »). Pas joué : aucune place Studio ouverte pendant ce lot, rien n'a été vu à l'écran.
Interrupteur : `Features.GamepadSupport` (déjà allumé partout). Coupé : comme avant.

**Réponse courte.** Côté code, oui : je n'ai pas trouvé d'action nécessaire au jeu sans chemin à la manette. Il reste les marges de quelques écrans de Clément (L-980), l'essai de 8 min de Cantin, et trois petites limites (plus bas).

## Ce que le code change

| Trouvé | Classe | Correction |
|---|---|---|
| Le sondage prenait les commandes pendant une fuite, un vol ou un combat : le stick naviguait dans l'écran, le perso s'arrêtait | P0 | Joueur occupé (objet porté, dans un magasin, vigile aux trousses, outil ou arme en main) : simple carte. Poursuite commencée sondage ouvert : la main est rendue |
| `UI_Revenge` : ni B, ni sélection | P1 | B la ferme ; Select mène à GET IT BACK ; elle ne prend jamais la main. Elle part aussi seule au bout de 12 s |
| Bandeau « Unlock », conseil après une capture, pub du tapis : ouverts seuls, B sans effet | P1 | Même règle (`Config/Gamepad.Cards`) |
| Sortir des boutons du HUD : seulement par Select | P1 | B rend la main |
| Bulles gratuites du tapis : seulement au pointeur | P1 | R2 prend la plus grosse. Message une fois par séance : « Press R2 to pop the bubbles! » |
| SKIP du chargement et de l'arrivée : pas choisi | P1 | Choisi dès qu'il se montre, A le presse ; rendu à la fermeture |
| « Ready! Tap CLAIM. » au Free Gift | P2 | « Ready! Press CLAIM. » à la manette |
| Marges télé des éléments placés par le code | L-980 | Voir plus bas |

B ne ferme une carte que si rien d'autre ne s'en sert : une fenêtre ouverte passe d'abord, la pose d'un objet garde B pour elle.

V0 prises : R2 pour les bulles ; les deux textes ; « occupé » compte un outil en main ; une bulle payante n'est jamais ouverte par R2 (pas de fenêtre d'achat par mégarde).

## Tableau : ce qui est neuf depuis le 18/12

`C/` = `src/client/Controllers/`. « Lu » = vu dans le code, pas joué.

| Quoi | Manette | Preuve |
|---|---|---|
| Tuto, consignes | oui | Textes manette : `src/shared/Config/Tutorial.luau:752-759`, `:912`, `:924` |
| Consignes d'après le tuto | oui | Aucun geste écrit : `Config/Tutorial.luau:1004` |
| Arrivée, SKIP | corrigé | `src/first/LoadingScreen.local.luau:376` ; banc `arrivee2212` |
| Cadeau du Hoverboard, OK | oui (lu) | Fenêtre par sa fermeture : `C/UI/TutoReward.luau:373` |
| Carte d'achat `UI_Obtained` | oui (lu) | `Config/Gamepad.Popups`, `C/PurchasedCardController.luau` |
| `UI_Revenge` | corrigé | `C/GamepadController.luau:285` ; banc `manette1812` |
| `UI_StealWin` | oui | Part seule en 2,5 s, B la ferme aussi |
| WANTED, prime, objet convoité | rien à presser | Affichage seul |
| Bouclier, verrou | oui (lu) | Invite ProximityPrompt : `C/ShopLockController.luau:224` |
| Sondage | corrigé | `C/GamepadController.luau:148`, `:163` |
| Crochetage | oui | X : `C/LockpickController.luau:749` ; « PRESS X » |
| Bouton E dynamique | oui (lu) | Image du bouton de la manette : `C/PromptDynamic/Look.luau:220` |
| Barre du bas cachée sous Display | oui (lu) | L1 / R1 sans effet barre éteinte : `C/HotbarController.luau`, `cycle` |
| Tapis | oui | Sortie par le saut (A) |
| Bulles gratuites | corrigé | `C/BubbleController.luau:531` ; banc `robuxbulles` |
| Bulles payantes | gênant (P2) | Pas de bouton ; les paliers de Speed s'achètent dans la boutique |
| Upgrades, Index | oui (lu) | `C/UpgradesListController.luau:728`, `C/IndexController.luau:2749` |
| Météores | oui (lu) | Cible d'arme, comme une vitre : outil et R2 (`EventActionsService.luau:336`) |
| DISCO, colline, nuit ouverte | oui (lu) | Marcher, invites |
| Mini-jeu du verrou | oui (lu) | Frapper une vitre, R2 ; l'écran ne fait qu'afficher |
| « Tout vendre » | oui (lu) | Choix par A, B = non : `C/PawnShopController.luau:579` |
| Boutique à paliers | oui (lu) | Fenêtre ; vues dans `Popups` |
| Essais de gamepass | rien à presser | Donnés par le serveur |
| Bulle d'explication des boosts | gênant (P2) | Survol ou toucher seulement ; le ruban dit déjà l'essentiel |
| Infobulles de la caisse du hub | gênant (P2) | Survol seulement ; demandé à Clément (L-980). L'achat marche en marchant dessus |

Éteints partout, non vérifiés : Gear, TopItems, UpdateLog, StoreHazards, DisplayGlass.

## Télé (1920 × 1080 : 96 px à gauche et à droite, 54 en haut et en bas)

Placé par le code :

| Élément | Avant | Maintenant, console seule |
|---|---|---|
| Rangée du haut du HUD (`TopLeftRow`), avec une barre Roblox de 58 px | 7 px du haut | 54 px |
| Objectif de zone, sans barre de Roblox | 4 px du haut | 54 px (avec barre : 62, inchangé) |
| Invites du bouton E dynamique | 12 px des bords | 96 et 54 px |
| Compteurs, nuit, barre du bas, DROP | hors marges | dans les marges **dès que la pose du HUD (L-1005) est faite**, pas avant |

Hors marges mais seulement en repli (écran de Clément absent) : pastilles d'événement (19 px à droite), minuteurs de potion (19 px à gauche). Pas touchés.

Attendu faute de vraie console : la hauteur de la barre de Roblox à la télé. Le calcul la lit, il marche avec ou sans.

### Pour Clément (mesures du 21/12, L-980 ; non remesurées, Studio fermé)

| Écran | Élément | Mesuré | Il faut |
|---|---|---|---|
| `UI_NextPurchase_F2R` | `CloseButton` | dépasse de 11 px en haut | 54 |
| `UI_TreadmillAd` | `CloseButton` | 0 px à droite | 96 |
| `UI_TreadmillAd` | titre | 39 px | 96 |
| `UI_TheftAlert` | `Title` | 20 px du haut | 54 |
| `UI_SkillTree` | `CloseButton` | 28 px à droite | 96 |
| `UI_Displayed` | `CloseButton` | 28 px à droite | 96 |
| `UI_EventPills_F2R` | `Ribbon` | 11 px du haut | 54 |

`CashPlusButton`, `NightCountdown` et `Cash` : le code les rentre sur console une fois la pose L-1005 faite (correction du 23/12 au soir : elle ne l'était pas dans le DEV). `UI_Revenge`, `UI_StealWin`, `UI_Wanted` et `UI_Obtained` sont arrivés après cette mesure : à mesurer. À trancher aussi : une image de bouton R2 sur les bulles.

## Essai de Cantin (8 min, dans Studio)

**Préparer** : manette branchée au PC. Device Simulator sur l'écran console, *Display scaling* sur *Fit to window*. Play, puis toucher la manette une fois. Ne plus toucher la souris : le jeu repasserait en mode clavier.

1. **Arrivée (1 min)** : SKIP est encadré, **A** entre dans le jeu, le perso marche tout de suite.
2. **Boutique et récompenses (2 min)** : **Select**, bouton de la boutique, **A**. Ouvrir les paliers de Speed : **B** ferme la vue, **B** ferme la boutique. Même chose avec récompenses, Index, Upgrades, Display. Puis **Select** et **B** : le perso remarche.
3. **Tapis (1 min)** : une bulle arrive, le message dit « Press R2 to pop the bubbles! », **R2** la prend. **A** pour sortir.
4. **Braquage (2 min)** : **R2** casse la vitre et ouvre le colis, **X** au crochetage, fuite, pose avec **R2**, **L1 / R1** pour la barre. Les invites montrent un bouton de manette, jamais « E ».
5. **Cartes (2 min)** : pendant une fuite, lancer un sondage au panneau admin (ou demander à quelqu'un) : le perso ne s'arrête pas, **B** le ferme. Bandeau « Unlock » : **B** le ferme ; au suivant, **Select** va sur BUY.

**Attendu** : rien ne bloque, rien ne prend la main en pleine course.
**Problème si** : une fenêtre sans bouton encadré, B sans effet, le perso figé, un texte « CLICK » ou « E ».
`UI_Revenge` demande un deuxième joueur qui vole : à regarder lors d'un essai à deux.

Ne se vérifie pas dans Studio : fluidité réelle, lisibilité à 3 m, vraie zone rognée de la télé.

## Avant de cocher « Console »

1. L'essai ci-dessus passé.
2. Les marges de Clément posées (L-980).
3. Ces changements publiés en PROD.
4. Classification d'âge vérifiée au Creator Hub (Cantin).

## Preuves

- `manette1812` : 110 vérifications, 0 échec, 10 mutants sur 10 rouges (cartes, sondage, sortie du HUD, marges).
- Scénarios ajoutés à `arrivee2212` (SKIP), `robuxbulles` (R2), `hudappareil` (marges).
- Commit d7f5a945, « Validation : OUI », 12 bancs verts : les quatre ci-dessus, `boutone2212`, `unlockv5`, `ecransvol`, `l911`, `retour2212`, `barrezone8`, `hud1612`, `correctifsecrans`. Une ligne de `TreadmillGoalController` a ensuite été typée (cba12a22) : `hudappareil`, `barrezone8` et `manette1812` rejoués, verts.
- Typecheck : 28 / 1, comme la base.
- Le faux Roblox suppose que Select pose `GuiService.SelectedObject`. Roblox a aussi un curseur virtuel à la manette : si Select l'ouvre à la place, B et les fenêtres marchent, mais « Select mène à la carte » ne joue pas. Le geste 5 le dira.

## Fichiers

`GamepadController`, `Config/Gamepad` ; accroches : `BubbleController`, `UnlockBannerController`, `HelpInviteController`, `TreadmillAdController` (une fonction `Close` chacun pour les trois derniers), `RewardsController`, `HudMenuController`, `TreadmillGoalController`, `PromptDynamicController`, `UI/HudDevice` (`TvMargin`), `first/LoadingScreen`.

## Suite du 23/12 au soir : `TvPosition` (L-980) et `CashRow.Content` (L-1025)

**`TvPosition`**, nouveau `TvPositionController` : sur console seulement, l'élément prend la place écrite dans l'attribut.

- Format : attribut `TvPosition`, type **UDim2**, sur le `GuiObject` lui-même. C'est la place complète voulue à 1920 × 1080, avec l'`AnchorPoint` d'aujourd'hui. Exemple : `UI_Displayed.Dock`, `Position` = `{1, -20}, {0.5, 16}`, `TvPosition` = `{1, -100}, {0.5, 16}`. Son script le fait déjà ainsi.
- Écran plus grand (4K) : seul l'écart en px entre les deux places grandit.
- Appliqué dès que l'élément arrive, avant que ses animations retiennent leur place de repos ; retiré de la copie du joueur ensuite, donc jamais deux fois.
- Ignoré sur `UI_HUD.TopLeftRow`, `BottomLeft`, `NightCountdown`, `DropButton` et `UI_Hotbar.Bar` : le code les place déjà.
- Absent, d'un autre type, hors console ou `GamepadSupport` coupé : rien n'est écrit.
- Différences avec sa proposition : pas de `Position` recalculée en entier en 4K, pas de seconde application sur une copie, éléments du code exclus, coupure par l'interrupteur.

**Studio** : Roblox dit que `IsTenFootInterface` n'est vrai que sur une vraie console. Dans Studio seulement, un grand écran (`ViewportDisplaySize = Large`) compte donc comme une télé, pour que l'essai montre les marges. Pas vérifié : que l'écran console du Device Simulator donne bien `Large`. Contrôle simple au début de l'essai : la rangée du haut du HUD descend nettement sous le haut de l'écran.

**`CashRow.Content`** : l'icône et le revenu sont trouvés avec ou sans `Content`. Avec, c'est `Content` qui grossit, autour du milieu de son dessin (ses 42 px de décalage à droite sont comptés). Sans, comme avant. Autres lecteurs de `CashRow` vus : `HudDevice`, `RobuxShopController`, `HudController`, `PotionController` cherchent par nom, `Content` ne les gêne pas.

**À poser maintenant** : les 11 `TvPosition` et les 7 ancres tout de suite ; `CONTENT = true` et la pose du HUD (L-1005) dès que ce code est dans `main` et dans Studio. Le code de L-1005 est déjà dans `main`, allumé partout ; tant que la pose n'est pas faite, rien ne bouge.

**Accroches** : `UI/Motion` (`Motion.Inner`, point fixe d'un cadre `Content`), `CollectFeelController` (une ligne), `UI/HudDevice` (grand écran dans Studio).

Preuves : `hudappareil` 239 vérifications et 5 mutants neufs rouges, `centreui` 143 vérifications et 23 mutants rouges dont 3 neufs, typecheck 28 / 1.
