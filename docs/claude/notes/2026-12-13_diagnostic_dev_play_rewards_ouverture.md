# Diagnostic DEV Play du 13/12 : Rewards et ouverture de colis

Mesures en Client, un seul Play Solo, DEV, téléphone simulé 844 x 390 (ViewportSize 844 x 370, zone sûre 844 x 312, inset haut 58) et PC 1920 x 1080. Planches : `planche_rewards_play.png`, `planche_ouverture_play.png`.

Limites : pas d'entrée souris dans le MCP. La fenêtre Rewards a été ouverte par `RewardsController.Open()` (la fonction que le bouton appelle). Les onglets ont été montrés en basculant `Visible` des pages côté Client. Les billboards du monde n'apparaissent pas dans les captures vidéo : leurs positions viennent des lectures Client.

## 1. Rewards

### Cartes « buggées » (onglet Playtime) : CODE (Cantin)
- Le `List` de la page Playtime contient 14 `Tier_*` : 7 copies bien placées (108 x 77, positions des `Preview_*`) puis 7 copies du `Template` (104 x 76) toutes à (0, 0), empilées sur la carte 1 (« Gift at 60 min », 45:16, CLAIMED, check). C'est la carte abîmée des captures.
- Le StarterGui est correct : 1 `Template` + `Preview_1` à `Preview_7`, aucun layout dans `List`.
- Cause : `RewardsController.bind` (ligne ~1112) passe 2 fois sur le même écran. Le 1er passage clone les `Preview` puis les détruit (ligne ~1236). Le 2e passage n'en trouve plus : `previews` vide, `placed = false`, `buildRows` clone 7 fois le `Template` à (0, 0). Pourquoi `bind` est appelé 2 fois n'est pas isolé (piste : `Start()` branche l'écran déjà présent, puis `ChildAdded`).
- Correctif proposé : `bind` sort si `List` contient déjà des `Tier_*`, ou ne rebâtit pas un écran déjà branché. Gravité : Gênant (visible à chaque ouverture).

### CLAIM trop gros : UI (Clément)
Tailles réelles en px (téléphone, fenêtre 606 x 265) :
- Daily : `DailyClaimButton` 218 x 44 (36 % de la largeur), bas à 282 pour un bas de fenêtre à 288.
- Free Gift : `ClaimButton` 397 x 44 (65 % de la largeur), `Background` 410 x 49 : il touche le bas de la fenêtre (3 px de marge) et colle aux 3 cartes (bas à 237, CLAIM à 241).
- PC : Daily 365 x 60, Gift 664 x 98.
- La hauteur de 44 px est le minimum tactile : on ne descend pas en dessous. Piste : largeur réduite (par ex. 40 % comme sur Daily) et une marge sous le bouton.

### « On ne voit pas tout » : UI
- Daily : rien de coupé sur 844 x 390 (CLAIM, « Day 7 in 7 days! », 7 cartes entières). Textes petits : `DayLabel` 12 px de haut, `RewardName` 21 px.
- Playtime : seule la carte 1 est abîmée (voir plus haut). Textes de carte 11 à 13 px de haut sur téléphone.
- Free Gift : `LikeButton`, `FavoriteButton`, `JoinButton` : `Label` de 32 x 20 pour « FAVORITE », `TextFits = false` sur les 6 labels (`Label` et `LabelShadow`). Le texte déborde de sa boîte, lisible ici mais fragile.
- Les 3 pastilles `TabAlert` (25 x 25) chevauchent les icônes d'onglet, et leur « ! » (barre 5 x 10, point 5 x 5) ne se lit pas à cette taille.
- Les onglets (`Tabs`, x 69 à 155) sont hors de `Window` (x 162) mais dans `Root` : voulu, pas coupé.
- Au premier affichage de Free Gift, `GiftIcon` et les 3 `HowToShot` étaient encore vides (images chargées environ 1 s plus tard).

## 2. Ouverture d'un colis (zone 1, Kiosque, colis ShelfSlot_02)

### Caisse trop plein écran : CODE (Cantin) + asset manquant (Clément)
- Le journal dit : « [Reveal] Assets/Cinematics/CAM_Reveal absent : cinématique en repli codé (L-198) ». La caméra du repli codé se met à 6 à 7 studs de la caisse (`BoxScale` 2.2), FOV 70.
- Mesure sur la vidéo (844 x 390) : la caisse prend 88 à 93 % de la largeur et 77 % de la hauteur de l'image, 30 à 40 % des pixels, de 7,0 s à 8,5 s.
- Correctif proposé : distance de caméra du repli plus grande (cible : 50 à 60 % de la largeur), ou livrer `CAM_Reveal`.

### Stats d'objet qui se superposent : CODE (Cantin), billboards de Clément
- Pendant la cinématique, deux billboards sont actifs en même temps dans `_RevealFX` : `UnboxOdds` (copie de `BB_UnboxOdds`, 6 x 2,6 studs, décalé de +2,3) puis `RevealCrateBoard`, puis `UnboxOdds` avec `RevealBoard` (copie de `BB_Reveal`, 7 x 3,8 studs, décalé de +1,5). Ils se recouvrent presque en hauteur. « 1 IN 3 » est écrit deux fois (`UnboxOdds.Odds` et `RevealBoard.Odds`), et `Weight` et `Odds` se trouvent aussi sur `RevealCrateBoard`.
- Dans `BB_Reveal` de l'asset, les 7 labels sont tous à Position (0, 0) : l'écartement vient du code (relevé : Rarity 12, ItemName 35, NewBadge 73, Income 90, Odds 113, Weight 140 px), sans chevauchement entre eux.
- Après l'ouverture, `BB_Carry` (nom, rareté, $/s) est sur la tête, caméra proche : le texte monte au bord haut et recouvre les boutons Rewards, Invite et Settings (`TopLeftRow`). `Weight` est placé à y = -20, hors du billboard : « 1.5 kg » est coupé par le haut de l'écran.
- Le toast « Quest complete! » (`UI_Toast`) passe sur la hotbar pendant ce temps.
- Correctif proposé : un seul billboard de stats à la fois (couper `UnboxOdds` quand `RevealBoard` arrive), `BB_Carry` avec un décalage plus haut et le poids dans le cadre, `UI_Toast` à placer sous la hotbar ou au-dessus de la hotbar sans la couvrir.

## 3. À noter
- `UI_Offline` (« Offline Cash », 64,9 K en attente) se ré-affiche tout seul après chaque `UI_Veil` et couvre la scène : je l'ai caché côté Client sans cliquer CLAIM. Joueur qui revient après absence : la fenêtre barre l'écran pendant l'ouverture.
- Colis cassé : la vitrine se répare (`Broken` redevient `false`) quelques secondes après la casse ; le vigile voit le joueur à 33 studs et l'attrape en 1,6 s s'il traverse le magasin. La première tentative (Superette) a fini par un « Caught » et la nuit.
- Effets sur le profil de test, pour mémoire : quête BreakWindow finie, 2 détections AntiCheat (Studio, détection seule), `Cash` non touché (28 805), aucun CLAIM pris.
