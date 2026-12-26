# Lire le jeu sans le son : besoin pour Cantin

État : **les cinq remèdes sont validés par Clément (26/12)**. Code lu sur `origin/main` 30b4de00 (25/12, 22 h 15), rien lancé en jeu.
Planche : `planche.jpg`. Toutes les durées et tailles « proposé » sont des V0 à juger en jeu.

## Règles pour les cinq
- Un interrupteur par point, `X = false` et `XDev = true`.
- Tout est local au client. Le serveur ne change que pour le point 1 (une raison en plus).
- Tout grossit depuis le centre : `UIScale`, `AnchorPoint` 0,5 / 0,5.
- Aucun nouveau flash d'écran, aucune secousse de caméra, aucun `Highlight`, halo, rayon ou fumée.
- Au plus trois flashs par seconde, tous effets confondus. Ici un seul clignotement, sur une barre (point 3) : coupé si `Settings.Flag(player, "Flash")` est faux.
- Le tremblement de la barre de vitre veut déjà dire « touché » (`BB_GlassHealth`) : ne pas le reprendre pour un refus.

## 1. Fin d'un vol chez moi : repris ou perdu
- **Aujourd'hui** : `PvPService` envoie `TheftAlert(victim, false)` dans les trois cas (`returnItem`, `dropTheft`, réussite). L'alerte se ferme pareil ; seul un message du bas change. En DEV, `REVENGE!` aide pour l'objet perdu.
- **Demande** : une raison en plus dans l'envoi : `Returned`, `Dropped` ou `Stolen`. Sans raison : comme avant.
- **Effet** : la carte du voleur concerné reste 700 ms, puis sort comme aujourd'hui.
  - `Returned` : l'objet de la carte saute, 1 → 1,25 en 100 ms (Back Out), puis 1 en 120 ms ; bord de carte vert.
  - `Stolen` : l'objet rétrécit, 1 → 0 en 200 ms (Quad In) ; carte grisée, bord rouge sombre.
  - `Dropped` : même saut, bord orange. L'objet est encore à reprendre au sol.
- La croix de `WANTED` reste réservée au voleur frappé. Pas de nouveau texte.
- S'il reste un autre vol en cours : la carte joue sa fin, l'alerte reste.
- `REVENGE!` attend la fin des 700 ms.
- À vérifier par toi : en PROD `WantedList` est éteint et `RobbedCards` allumé. Les cartes s'y remplissent-elles ?

## 2. Coup refusé
- **Aujourd'hui** : avec `RefusedHitNoFx`, le bras part sans impact. Un message en bas donne la raison, sauf depuis la zone safe : aucun message.
- **Déclencheur** : marqueur `Impact` du geste, quand `RefusedHit.windowRefused(...)` rend une raison. Pas d'attente du serveur.
- **Effet** : un « 0 » gris (#BEC3CD) au point visé, avec le modèle `BB_Damage` et le même saut que les dégâts (0,4 → 1 en 150 ms). Vie 600 ms, 36 px de haut, sans dérive, sans signe « - ».
- Au plus un « 0 » toutes les 500 ms.
- Accroche : `DamageNumberController` n'a pas d'API et rejette les dégâts nuls ; il lui faut une fonction locale, par exemple `ShowRefused(point)`.

## 3. Trop lent : la vitre se répare
- **Aujourd'hui** : après le chrono (`BreakTimer`, 8 s), `WindowService` remet `WindowHP` au maximum. La barre se remplit en 0,12 s (`Shatter.HPBar.TweenTime`), avec un message en bas.
- **Déclencheur** : `WindowHP` revient à `MaxHP` en une fois, avec au moins 10 % de gagnés, vitre non cassée.
- **Effet** : `Fill` blanc 80 ms, puis remplissage en 400 ms (Quad Out). Rien sur le verre.
- Vérifier : pas de déclenchement quand un événement change les PV, ni à la reconstruction après casse (elle a déjà sa barre, `NpcGlassController`).

## 4. Objet tombé au sol
- **Aujourd'hui** : « You got hit! Your item fell to the ground. » ; l'objet apparaît au sol, ancré, sans mouvement.
- **Déclencheur** : un modèle avec l'attribut `BatDrop` arrive dans `Workspace/CarryDrops`. Pas pour ceux déjà là quand on arrive.
- **Effet**, chez tous les joueurs à moins de 100 studs : deux sauts sur place, 1,2 stud en 320 ms puis 0,5 stud en 180 ms. Copie locale du mouvement, position finale inchangée, pas de rotation.
- La formule de saut d'`ItemIdleController.FloatMotion` peut servir ; ses réglages actuels (0,7 s, un tour) sont ceux de l'encaissement.
- L'invite de ramassage ne doit pas bouger. L'objet que le vigile ramène au rayon n'est pas concerné.

## 5. D'où vient le vigile
- **Aujourd'hui** : `RUN!` et les bords rouges battent (transparence 0,1 à 0,6, un battement toutes les 1,2 s). Dans nos deux films de poursuite, le vigile n'est jamais à l'image.
- **Déclencheur** : `ChaseController.GetGuard()`, position du vigile vue de la caméra.
- **Effet** : seul le bord du côté du vigile garde son battement ; les autres montent à 0,9 de transparence en 200 ms.
  - Derrière : `Bottom`. À gauche ou à droite, à plus de 45° : `Left` ou `Right`.
  - Vigile à l'image, ou pas encore chargé : comme aujourd'hui.
- Changer de bord seulement après 300 ms du même côté, pour ne pas sautiller.
- Rien n'est ajouté à l'écran. À confirmer dans Studio : `UI_Chase.ScreenEdges` a bien trois bandes `Left`, `Right`, `Bottom` séparées (lu dans un commentaire du code). Sinon Clément les sépare, sans changer les noms.

## Deux points plus petits, après les cinq
- **Nuit** : « NIGHT FALLS IN 2s » est tout petit. Sur les 5 dernières secondes, `NightCountdown` saute une fois par seconde (1 → 1,25 → 1 en 200 ms). Utile surtout en PROD, où la nuit ramène encore chez soi ; en DEV la rue reste ouverte (`NightStreetOpenDev`).
- **Verrou** : au départ du compte « Locked 23s », le bouton saute une fois (1 → 1,15 → 1 en 200 ms).
- **Repéré** : rien à coder. `SeenEdgeSignal` existe, allumé en DEV, éteint en PROD. À juger pendant l'essai.

## Écarts vus en lisant
- (corrigé par toi le 25/12, L-432) **`FlashRow` incomplet** : seul `ShatterController` lit `Settings.Flag(player, "Flash")`. Le flash plein écran du retour (`UiFeelController`, trois endroits) ne le lit pas. Un joueur qui coupe les flashs le voit quand même. À corriger en premier.
- **`ShakeRow`** : les secousses de `GlassThrow` et `ShopBuild` ne le lisent pas encore (ta décision attendue).
- **Capture de jour** : « CAUGHT! » est coupé exprès (Clément, 28/11, « Ragdoll seul »). Ne pas le remettre.

## Limite avec le travail voisin
Le chiffre de dégâts au contact, la bulle du tapis et la plaque d'encaissement sont dans `_pas_encore/gestes_nintendo_2026-12-25/`. 
**Tranché** : sur un coup refusé, seulement le « 0 » gris, aucun chiffre de dégâts.
