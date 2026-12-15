BROUILLON DE LIGNE DE LIAISON (Clément -> Cantin), 15/12 au soir. Numéro L- à donner par le Chef de projet au moment d'écrire.
Suite de L-917 (IndexF2R) : l'Index v18c validé par Clément (Figma fXjkvf39sRhlsL94YicwDH, section 1323:4549) est converti.

Fichiers (tools/clement/) :
- f2r_ui_index_code_pret.luau : l'écran à poser dans le DEV, SANS les aperçus (une seule ZoneSection modèle, cachée). Même nom d'écran que la v17 : UI_Index_F2R (renommé UI_Index quand le code est adapté).
- f2r_ui_index_pret.luau : le même écran AVEC les 6 zones de la maquette (Preview_Zone1..6), pour la capture seulement.
- Régénération : figma2roblox/regen_all.sh (lignes Index : f2r_index_v18.py prep, f2r_convert.py x2, f2r_index_v18.py post).

1. Arbre (noms exacts ; « > » = enfant)
UI_Index_F2R > Root
  Tabs > WorldTab, LimitedTab, MutationsTab (TextButton). Chacun : Relief (Frame), Pressed (Frame), Label ; WorldTab et LimitedTab ont aussi Alert > AlertLabel (caché, comme la v17). WorldTab est posé choisi (Pressed visible, Relief caché).
  Window > Header > Title ; CloseButton (TextButton) ; Body >
    Panel > List (ScrollingFrame) > ZoneSection (Frame, Visible = false : le modèle à cloner)
            ScrollTrack > ScrollThumb
    ItemPanel > BigIcon > Rays, Shine, Icon ; ItemName ; Rarity ; EarnsLabel ; EarnsValue ; DetailMutations ; ClaimedLabel ;
                ItemClaimButton (TextButton, caché) > Label, CashIcon, RewardCash, SpeedIcon, RewardSpeed ; NotFoundLabel (caché)
    UnlockedBar > Track > Fill ; Counter ; BookIcon
    ClaimAllButton (TextButton, caché) > Label, BookIcon
ZoneSection >
  ZoneHeader > Rectangle 1, Rectangle 2, Rectangle 3, InnerTop, InnerSides, ZoneName, ZoneIcon > Icon + Silhouette,
               ZoneBar > Fill, ZoneCount, ZonePercent ; ZonePrizeLabel ; ZonePrizeName ; PrizeIcon > Icon ;
               ClaimButton (TextButton) > Rectangle 1, Rectangle 2, Rectangle 3, Rim, Label, Dim, PrizeLock
  Cards (Frame + UIGridLayout, 5 colonnes, SortOrder LayoutOrder) > Template (TextButton, caché) > Selected (caché), Silhouette (caché), Icon, Shine, ItemName, Rarity, Alert (caché) > AlertLabel

2. Ce que le code fait
- List : déjà réglée (UIListLayout SortOrder LayoutOrder, centrée, sans écart ; CanvasSize 0 + AutomaticCanvasSize Y). Pour chaque zone, dans l'ordre de Config : cloner ZoneSection dans List, Name = autre chose que « ZoneSection » et que « Preview_… » (ex. Zone_1), Visible = true, LayoutOrder = numéro de zone. Ne pas toucher à Size : la section a SizeConstraint RelativeXX, sa hauteur suit la largeur de List (388 x 273 de maquette, l'écart de 4 px entre deux zones est compris dans la section). Si le canvas s'écrase comme sur la boutique et les armes : AutomaticCanvasSize = None et CanvasSize = UDim2.fromOffset(0, UIListLayout.AbsoluteContentSize.Y) à chaque changement (comme WeaponShopController).
- ScrollTrack.ScrollThumb suit CanvasPosition (comme la v17) ; la barre Roblox de List reste celle du convertisseur (ScrollBarThickness 5).
- ZoneHeader de chaque zone : ZoneName (thème en capitales, comme la v17), ZoneIcon.Icon ou ZoneIcon.Silhouette (ImageLabel déjà teinté en noir, même Image ; la maquette montre la silhouette tant que l'objet n'est pas trouvé), ZoneBar.Fill (Size.X.Scale = part trouvée), ZoneCount « 5/12 », ZonePercent « 42% », ZonePrizeLabel « ZONE n PRIZE », ZonePrizeName (nom ou montant de la récompense), PrizeIcon.Icon.
- Couleurs d'en-tête dans la maquette (Rectangle 1 = fond, Rectangle 2 = dégradé haut -> bas) : zone 1 #467b25 / #3bd110 -> #7ed107 ; zone 2 #c11748 / #cb2d4b -> #cd6a7d (couleurs du modèle) ; zone 3 #d09f16 / #d1b217 -> #d1c68b ; zone 4 #683087 / #933ebc -> #a467c2 ; zone 5 #366180 / #5091be -> #8bb4d1 ; zone 6 = zone 1. Les textes de la maquette (WRENCH, $4.7K, TURBO…) ne sont que des aperçus : valeurs de Config.
- ClaimButton (ClaimIndexReward(zone), comme ZonePanel.ClaimButton de la v17), 3 états de la maquette (Figma 1331:10280) :
  LOCKED = Label « LOCKED », Dim visible, PrizeLock visible, Label posé tel quel (Position X 0,238, Size X 0,714 : à droite du cadenas) ;
  CLAIM = Label « CLAIM », Dim caché, PrizeLock caché, Label Position X 0, Size X 1 ;
  CLAIMED = Label « CLAIMED », Dim visible, PrizeLock caché, Label Position X 0, Size X 1.
- Cartes : pour chaque objet, cloner Cards.Template dans le Cards de sa section (LayoutOrder = ordre), Visible = true. Trouvé : ItemName, Icon. Pas trouvé : « ??? », Icon caché, Silhouette visible (même Image). Rarity = nom de la rareté. Fond = UIGradient du Template recoloré par rareté (maquette : Common #c8cdd5 -> #898f98, Uncommon #6de9b1 -> #25af70, Rare #6db9ff -> #2579c7, Epic #c288f9 -> #8342c1, Legendary #ffd45f -> #c79714, Mythic #ff768d -> #c72e48, Secret arc-en-ciel #ff4f4f, #ffc831, #4fe46b, #44a5ff, #b166f8) ; couleur du texte Rarity (maquette : #d8dbe1, #97f0c7, #97cdff, #d4aafb, #ffe18d, #ff9dae, blanc pour Secret). Carte choisie : Selected visible (état enfoncé), cachée sur les autres. Un appui montre l'objet dans ItemPanel.
- Cards a une hauteur fixe de 3 rangées : 15 cartes au plus par zone. Au-delà, prévenir Clément (la section devra grandir).
- Onglets : l'onglet choisi montre Pressed et cache Relief, les autres l'inverse ; Label descend de 0,1127 (Position Y Scale) quand l'onglet est enfoncé (WORLD posé à 0,376, LIMITED et MUTATIONS à 0,264). LimitedTab reste caché par le code (L-917) ; MutationsTab est livré (MUTATIONS). Tabs.WorldTab.Alert : comme la v17 (une zone à réclamer).
- Cards.Template.Alert : comme la v17 (pastille au coin haut droit de la carte), caché dans le modèle.
- ItemPanel : BigIcon.Icon, ItemName, Rarity (nouveau : nom de la rareté), EarnsValue « $11/s », DetailMutations « Shiny · Gold » (nouveau), ClaimedLabel « CLAIMED » (nouveau ; sens à confirmer avec Clément : objet trouvé ?).
  ItemClaimButton (CLAIM par objet, IDX-001) : même usage que dans la v17 (Label, RewardCash, RewardSpeed), posé à la place de ClaimedLabel (bas de ItemPanel) : montrer l'un ou l'autre, jamais les deux. NotFoundLabel « NOT FOUND YET » : même usage que dans la v17, sur la ligne EARNS (cacher EarnsLabel et EarnsValue quand il est montré).
- UnlockedBar : Counter « UNLOCKED 9 / 72 », Track.Fill (Size.X.Scale).
- ClaimAllButton « CLAIM ALL (N) » (L-917 point 3) : même usage que dans la v17, exactement le cadre de UnlockedBar et par-dessus (son BookIcon à la même place) : montrer ClaimAllButton et cacher UnlockedBar quand N zones sont à réclamer.

3. Ce qui n'existe plus (v17 -> v18c)
- Zone2Tab (l'onglet de zone qui faisait défiler les zones) : les 6 zones se suivent dans List.
- ZonePanel : ses éléments (ClaimButton, Label, Dim, PrizeLock, ZonePrizeName, ZonePrizeLabel, PrizeIcon.Icon) sont maintenant dans ZoneSection.ZoneHeader, un par zone.
- Cards n'est plus un ScrollingFrame : c'est un Frame par zone ; le défilement est celui de List.
- ZoneIcon n'est plus une image : c'est un Frame avec Icon et Silhouette.
Tout le reste de la v17 est gardé, mêmes noms et même style (états cachés remis tels quels : ClaimAllButton, ItemClaimButton, NotFoundLabel, Alert des onglets et des cartes).

4. Contrat (Contract/UI.luau, UI_Index), contrôle hors Studio (f2r_contrat.py, origin/main 93c149b8) sur f2r_ui_index_code_pret.luau :
trouvés et de la bonne classe : CloseButton, Tabs.WorldTab, Cards.Template (+ Icon, ItemName, Rarity, Silhouette), ItemPanel (+ BigIcon.Icon, ItemName, EarnsValue, DetailMutations), UnlockedBar.Counter, UnlockedBar.Fill, Tabs.LimitedTab, Tabs.MutationsTab, ScrollTrack.ScrollThumb.
Aussi trouvés (états cachés de la v17 remis) : Tabs.WorldTab.Alert, ItemPanel.NotFoundLabel, ClaimAllButton, ClaimAllButton.Label.
Ne passent plus : Cards (Frame, le contrat veut ScrollingFrame) ; ZonePanel.ClaimButton, ZonePanel.ClaimButton.Label, ZonePanel.ZonePrizeName (obligatoires, absents) ; facultatifs absents : Zone2Tab, ZonePanel.PrizeIcon.Icon, ZonePanel.ZonePrizeLabel, ZonePanel.ClaimButton.Dim, ZonePanel.ClaimButton.PrizeLock.
Proposition : List (ScrollingFrame) et List.ZoneSection obligatoires ; ZonePanel.* remplacé par ZoneHeader.* (ZoneHeader.ClaimButton BUTTON, ZoneHeader.ClaimButton.Label, ZoneHeader.ZonePrizeName obligatoires ; ZoneHeader.ZoneName, ZoneHeader.ZoneIcon.Icon, ZoneHeader.ZoneIcon.Silhouette, ZoneHeader.ZoneBar.Fill, ZoneHeader.ZoneBar.ZoneCount, ZoneHeader.ZoneBar.ZonePercent, ZoneHeader.PrizeIcon.Icon, ZoneHeader.ZonePrizeLabel, ZoneHeader.ClaimButton.Dim, ZoneHeader.ClaimButton.PrizeLock facultatifs) ; Cards en Frame ; ItemPanel.Rarity, ItemPanel.ClaimedLabel, Cards.Template.Selected facultatifs ; Zone2Tab retiré ; le reste inchangé. Find.path trouve le modèle ZoneSection en premier (premier enfant de List) : garder le modèle à sa place et cloner après lui.

5. Vérifié / pas vérifié
Vérifié hors Studio : les 2 scripts s'exécutent sur le banc (test_luau_stub.py : 156 instances pour _code, 987 avec les aperçus) ; contrôles du convertisseur : 0 erreur, croix réduite dans son bandeau (0 écart), aucun texte coupé, liseré blanc sur les 3 onglets (Relief et Pressed), la croix et chaque ClaimButton ; rendu hors Studio 844 x 390 (haut et défilé) presque identique aux captures Figma, et rendu des états cachés montrés (rendu_etats_v17_844x390.png : CLAIM ALL, CLAIM par objet, alertes) (Captures/2026-12-15_Index_v18/rendu_*.png).
Pas vérifié (Studio) : la mise en liste réelle (UIListLayout + SizeConstraint RelativeXX + canvas automatique), le défilement, le rendu à 749 x 389 et sur téléphone.
Images des aperçus sans ID publié (vides dans la capture, sans effet pour le code) : icônes WRENCH (2e08c17c), SLEDGEHAMMER (3feda08d) et 3 icônes de zone (7eb6aa0b, 22d07c0f, 558ac63f).

Test proposé (Clément, visuel) : poser f2r_ui_index_pret.luau dans le DEV, capture 844 x 390 en haut de liste et après défilement, à comparer aux captures Figma c_haut_844x390.png et c_defile_zone1-2_844x390.png.
