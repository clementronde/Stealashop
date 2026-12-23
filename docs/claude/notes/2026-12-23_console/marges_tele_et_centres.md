CONSOLE : MARGES TÉLÉ (L-980) ET CENTRES (L-1025) — 23/12

Rien n'est encore posé dans le DEV. Script prêt : tools/clement/console_ancres_pose_2026-12-23.luau.

1. CE QUE TON CODE FAIT DÉJÀ
HudDevice (insideTv) rentre TopLeftRow, BottomLeft, NightCountdown et la barre d'objets, mais seulement si UI_HUD.BottomLeft porte PhonePosition (HudDevice.Ready). Je ne trouve aucune trace de la pose de hud_v2_pose_2026-12-22 dans le DEV : si elle manque, argent, vitesse et « Night in » restent hors marge.

2. CE QUI RESTE TROP PRÈS DU BORD (px à 1920 × 1080, avant -> après)
  UI_TheftAlert.Banner                 haut 11 -> 59
  UI_EventPills_F2R.Ribbon             haut 42 -> 58 (texte visible)
  UI_EventPills_F2R.Pills              droite 57 -> 97
  UI_SkillTree.CloseButton             droite 29 -> 101
  UI_SkillTree.InfoPanel               gauche 42 -> 102
  UI_Displayed.Dock                    droite 20 -> 100
  UI_TreadmillAd.F2R_RailPC            droite 10 -> 110
  UI_NextPurchase ... Window.Banner    haut 20 -> 58 environ (calculé)
  UI_Revenge.Panel, UI_StealWin.Panel  haut 41 -> 61 (calculé)
  UI_Escape.SecuredBanner              haut 41 -> 61 (calculé)
Laissés : fond des rails gauche et droit du HUD, à 92-93 px (les boutons, eux, sont dans la marge). UI_NextPurchase_F2R : plus allumé par le code.

Un UDim2 ne sait pas reconnaître une télé, et un PC peut aussi être en 1920 × 1080. L'écran seul ne suffit donc pas : on pose l'attribut TvPosition (UDim2) sur ces 11 éléments, ton code l'applique sur console. Position ne change pas : sans ton code, rien ne bouge.

À écrire chez toi : proposition complète dans
docs/claude/notes/2026-12-23_console/TvPositionController_proposition.luau
(syntaxe lue par Luau, jamais lancée dans Roblox). Points importants :
  - avant les autres contrôleurs : UnlockBannerController, SecuredBanner et TheftScreensController retiennent la place de repos ;
  - refait sur chaque écran recréé au respawn ;
  - TvPosition vaut pour 1080 px de haut, le module la met à l'échelle ;
  - à vérifier : TheftAlertController écrit lui-même la place de la bannière (lignes 554-570), et TvPosition est à ajouter à Contract/Attributes.
La doc Roblox marque IsTenFootInterface comme remplacée par GuiService.ViewportDisplaySize (Large = télé). Elle marche encore ; à toi de voir.

3. LES 7 CENTRES (L-1025) : rien à coder
TabAlert (Daily et Playtime), ResultLabel et son ombre, Bubble, Bang, Row de BB_ShelfOpen : AnchorPoint 0.5, 0.5, Position compensée, tes valeurs.

4. CashRow.Content : À FAIRE CHEZ TOI D'ABORD
  - GainController.luau:1416 : refs.row:FindFirstChild(BILL.IconPop.Name) ne cherche que les enfants directs. Avec Content, CashIcon n'est plus trouvé et ne rebondit plus, sans erreur. Remplacer par Find.path(refs.row, BILL.IconPop.Name).
  - Faire grossir Content au lieu de la ligne : bump (l. 1155), padPop (l. 1910) et cashRow() de CollectFeelController (l. 108).
  - Content est aussi large que la ligne (430 px) alors que le dessin en couvre environ 346 : grossir autour de 0.5 le décale un peu à gauche. Au moment du sursaut : c = milieu du dessin / largeur de Content ; AnchorPoint = (c, 0.5), Position = {c, 0}, {0.5, 0}. La place au repos ne change pas.
Dis-nous quand c'est fait : on pose alors Content (interrupteur CONTENT du script, éteint pour l'instant).

Non vérifié : aucune vraie console, aucun Play. Les textes de moins de 24 px à la télé sont un autre chantier.
