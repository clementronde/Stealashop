# PLAN-001 — Plan d'action après le test de Clément du 13/12 au soir (PROD et DEV)

- **Statut** : EN COURS (ouvert le 13/12, 23 h). Tenu par le Chef de projet. Une ligne cochée = vérifiée dans le vrai jeu (capture), pas seulement « envoyée ».
- **Source** : message de Clément du 13/12 au soir (test de la PROD et du DEV, panneau Admin, carte, UI, ouverture), à relire en entier dans la conversation du Chef de projet. Rien de ce qui suit n'est à oublier : le plan est aussi dans la mémoire du Chef de projet et dans `_Vault/A_FAIRE_Checklist.md`.
- **Qui** : « Nous » = Clément + Chef de projet (UI, carte, visuels, scripts `tools/clement/`, pose dans le DEV par l'exécutant) ; « Cantin » = code (`src/`), publication DEV → PROD, interrupteurs PROD.

## 0. Ce qu'on a compris en vérifiant (13/12, 23 h)

- **La PROD n'est pas le DEV, et c'est en partie voulu** : décision C2 (24/11) : en PROD, seul ce qui a passé un test humain est allumé. Dans `Config/Features` (origin/main du 13/12), **96 interrupteurs sont allumés dans le DEV et éteints en PROD**, et la liste « Tests à faire » de la liaison compte **526 tests**. Beaucoup de ce que Clément n'a pas vu en PROD est fait dans le DEV mais éteint en PROD : classements plus bas et top 100 (`LeaderboardTop100`), panneaux des zones posés au sol (`StoreReqSignGround`), offres sous le bouton Display (`OffersUnderDisplay`), étapes du Free Gift (`FreeGiftSteps`, `FavoriteNativeOnly`), caisse exclusive (`RobuxCrate`), tuto v4 (`TutorialV4` et 20 autres `Tutorial*`), panneau Admin v5 (`AdminPanelV5`), thèmes de l'admin abuse (`AdminAbuseThemes`), ouverture v5 (`UnboxChestV5`, `UnboxCinemaV2`), fourgon, etc. En plus, la PROD n'a que ce que Cantin y a publié.
- **Le DEV n'est pas les maquettes** : audit en Play du 13/12 (AUD-002) : des écrans validés n'avaient jamais été posés ; les scripts de pose reconstruisent la maquette « à la main » (approximations) ; le code change des propriétés en jeu ; on validait sur maquette, sans capture du vrai jeu.

## 1. Panneau Admin (UI-019 ; écran : nous ; listes et actions : Cantin)

- [ ] A1. **GIVE** contient tout ce qu'on peut donner : objets, colis, trails, potions, gamepass, argent, vitesse, et aussi les **Mega Luck / Mega Lock / Mega Force** (déplacés depuis TITLES). (nous : écran ; Cantin : commandes)
- [ ] A2. GIVE : **retirer le sélecteur de poids en kg** (« 1000 kg… »), jugé laid. (nous + Cantin)
- [ ] A3. GIVE : **plus de défilement horizontal** sur les objets : grille qui passe à la ligne. (nous)
- [ ] A4. **TITLES** : seulement donner des titres (plus de Mega Lock ni de Mega Force ici). (nous + Cantin)
- [ ] A5. **TELEPORT** : plus de défilement horizontal. (nous)
- [ ] A6. ANNOUNCE : correct (un peu laid, pas prioritaire). (nous, plus tard)
- [ ] A7. **POLL qui marche** : une annonce avec une question, les choix dans des carrés en dessous, et le pourcentage de chaque choix qui se met à jour selon le nombre de joueurs qui ont répondu. (Cantin : code ; nous : écran du sondage chez les joueurs)
- [ ] A8. **STATS** : le bloc « Machine & Shop » est laid et incompréhensible : le refaire avec des libellés clairs (niveau du tapis, niveau de la boutique, rayons). (nous + Cantin)
- [ ] A9. **ABUSE + EVENTS + THEMES fusionnés en un seul onglet** (Clément, 13/12) : une ligne par boost (multiplicateur, durée) qui lance son décor (Luck → Cloverfall, Cash → Money Rain, Speed → Speed Storm ; Disco et Meteor Shower avec leur chance de mutation) ; les événements de la carte (fourgon, nuit, Fortune, live) **lançables sur tous les serveurs** ; préréglages WEEKEND / CLOVERFALL / SPEED HOUR retirés. (nous : écran ; Cantin : code)
- [ ] A10. **EVENTS** : défilement horizontal à retirer ; différence avec ABUSE à expliquer (ABUSE = boosts multiplicateur + durée pour TOUS les serveurs ; EVENTS = événements de la carte sur CE serveur : fourgon, nuit, Fortune, événements live).
- [ ] A11. **THEMES** : un seul thème (Cloverfall) : ajouter Money Rain, Disco, Meteor Shower et Speed (effets préparés dans EVT-002, à poser par nous ; `AdminAbuse.Themes` par Cantin).
- [x] A12. LOG = journal des actions des admins ; MAIL = boîte de réception des messages laissés dans les boîtes aux lettres des joueurs. (expliqué à Clément)
- [ ] A13. **Colonne d'onglets à gauche sur toute la hauteur** du panneau (aujourd'hui seulement au centre, et buguée). (nous)

## 2. Tapis, offres Robux selon l'endroit (ECO-001, L-817)

- [ ] B1. Anneau au sol des tapis : **contour seulement**, pas de disque plein (posé v2412 dans le DEV ; vérifier en jeu et en PROD). (nous ; L-844 Cantin)
- [ ] B2. Panneau « ALL ZONES OPEN » au-dessus du tapis : **seulement quand le joueur est sur le tapis**. (Cantin)
- [ ] B3. « ×2 SPEED only 19 R$ » : **sous le bouton Display** (pas sous le panneau du tapis), et **seulement sur le tapis** ; il disparaît ailleurs. (Cantin ; `OffersUnderDisplay` DEV seulement)
- [ ] B4. Dans sa base : **Lock 10 min pour 30 R$** (prix choisi par Clément le 13/12). (Cantin + produit Robux)
- [ ] B5. Devant la vitre d'un autre joueur : **casser la vitre d'un coup pour 20 R$**. (Cantin)
- [ ] B6. Dans le couloir (zone non safe) : **Guard Sleep** (vigile invisible 60 s) et plus de ×2 Speed. (Cantin)
- [ ] B7. Règle générale : une offre seulement quand le joueur en a besoin, à l'endroit où elle sert.

## 3. Écrans (pixel perfect avec les maquettes Figma validées)

- [ ] C1. **Boutique Robux** (UI-023 v8.6) pas comme la maquette (posée v2421, grilles `GridLarge`/`GridWide` vides côté code, L-900). (nous + Cantin)
- [ ] C2. **Temps de jeu et Daily** (UI-015 v19) pas comme la maquette (audit AUD-002). (nous ; READY! et reflets : Cantin, L-900)
- [ ] C3. **Free Gift** : icônes en place, mais **les fenêtres Like / Favorite / Join ne marchent pas** (Like = notre fenêtre avec vérification simulée ; Favorite et Join = fenêtres natives Roblox). (Cantin, L-884 ; `FreeGiftSteps` DEV seulement)
- [ ] C4. **Caisse exclusive** toujours absente (`RobuxCrate` DEV seulement). (Cantin)
- [ ] C5. **Améliorations** : icônes des boutons, textes MAX, boutons d'amélioration à revoir ; **la croix ne ferme pas** l'écran. (nous : écran ; Cantin : croix)
- [ ] C6. **Index** à refaire (déjà demandé, v4 refusée). (nous)
- [ ] C7. **Affichage de l'admin abuse** (UI-016 v4 validée) : le vieux bandeau violet Cloverfall en bas à droite est toujours là. Voulu : 10 s en haut de l'écran comme une annonce, sans logo ni prénom (« CLOVERFALL — ×2 luck on every box for 15:00 ») ; puis en bas à droite, au-dessus de « Night in… », l'icône de l'événement (trèfle) avec « ×2 » en bas à droite et le temps restant dessous ; au survol : « Admin abuse — Luck boosted ». (nous : pose ; Cantin : code)
- [x] C8. Armes, Trade shop, Pawn shop, roue : bons (Clément).

## 4. Carte (map)

- [ ] D1. **Magasins plus petits** dans les zones 3 à 6 (MAP-036) : DRY_RUN propre le 13/12 (z3 205, z4 220, z5 235, z6 250,6 ; 0 chevauchement) : **écriture à lancer**.
- [x] D2. Carte raccourcie (zones 1 et 2) et murs invisibles : bons (Clément).
- [ ] D3. **Panneaux des zones** (vitesse et force demandées) : **posés au sol et tournés vers le joueur**. (`StoreReqSignGround` DEV seulement ; l'orientation est nouvelle)
- [ ] D4. **Classements** Most Money, Fastest, Steal of the Week, Money This Week : **plus bas**, accessibles (`LeaderboardTop100` DEV seulement pour les deux premiers ; les deux de la semaine à baisser aussi).
- [ ] D5. **Boîte aux lettres** : ne marche toujours pas (L-805, Cantin).
- [ ] D6. Bonhomme de neige qui flotte (zone de Noël), autres personnages bugués à repérer.
- [ ] D7. Zone pirate : **trop de décor**, en retirer.
- [ ] D8. Zones : objets trop gros à réduire ; **OVNI devant le magasin de la zone Espace**.
- [ ] D9. **Retirer les poteaux** qui délimitent les zones.

## 5. Jeu (code, Cantin)

- [ ] E1 (corrigé le 14/12 : **ne pas toucher `DelayFactor`**, qui règle l'antivol des objets ; Long Lock = durée du verrou de boutique × 2, `docs/claude/gamepasses/LongLock.md`, 2 icônes à valider, question : l'antivol 2× plus court de l'ancien Quick Lock disparaît-il ?). **Quick Lock devient Long Lock** : le verrou dure **2 fois plus longtemps** (aujourd'hui `DelayFactor = 0.5` dans `Config/Monetization`, carte FastOpen) ; nom, texte et icône à changer.
- [ ] E2. **Plus aucun temps de recharge du verrou** : il reste 30 s (`LOCK_GAP`, L-786) ; Clément confirme 0 (13/12) : le verrou reste **manuel** (le joueur doit appuyer à chaque fois), donc un joueur AFK perd sa protection.
- [ ] E3. **Ouverture d'un colis (v5) beaucoup trop rapide**, on ne comprend rien : revenir à un rythme lisible (VFX-011 : nous ; minutage dans le code : Cantin).
- [ ] E4. **Tous les événements** (Money Rain, Disco, Meteor, Speed) avec leur décor (EVT-002).
- [ ] E5. **Allumer en PROD** ce qui est validé : décider avec Cantin d'une séance de test groupée (les 526 tests et les 96 interrupteurs DEV seulement).

## 6. Méthode (pour que ça n'arrive plus)

- [ ] F1. **Outil Figma → Roblox** (pixel perfect sans refaire à la main) : prototype sur le Daily 844 (`1014:6212`), puis Temps de jeu, Free Gift, boutique, améliorations.
- [x] F2 (13/12, 23 h 30 : rapport écrit, avis de ChatGPT dans `docs/claude/notes/2026-12-13_avis_chatgpt_organisation.md` ; ses 5 changements dans l'ordre : vue « DEV seulement » (faite : `docs/claude/DEV_SEULEMENT.md`, `tools/clement/dev_seulement.py`), ménage des 526 tests (tri obsolète / doublon / automatisable / groupé, risque R0 à R3, 12 parcours de jeu) + menu de test en jeu, TEST comme préproduction, tickets GitHub, puis l'outil Figma ; limite de travaux simultanés, définition de « terminé », identifiant de version testée ; décision C2 gardée mais « adaptée au risque, sur une version identifiée »). **Rapport** : pourquoi PROD ≠ DEV ≠ maquettes, notre organisation, comment font les gros studios ; analyse par ChatGPT ; propositions à Clément et Cantin (`docs/claude/notes/2026-12-13_rapport_ecarts_organisation.md`).
- [ ] F3. Règle déjà en place : un écran n'est « fait » qu'après capture dans le vrai jeu à 844 × 390, comparée à la maquette.

## Questions à Clément (une à la fois)

1. **RÉPONDU (13/12) : « Fusionner »** ; et « Events doivent pouvoir être mis sur tous les serveurs », « Je veux voir les thèmes » (aperçus EVT-002 lancés). ABUSE / EVENTS / THEMES : fusionner en un seul onglet (une ligne par boost avec multiplicateur et durée, le thème visuel lancé avec le boost : Luck → Cloverfall, Cash → Money Rain, Speed → Speed…), garder EVENTS pour les seuls événements de la carte (fourgon, nuit, Fortune), et retirer les préréglages WEEKEND / CLOVERFALL / SPEED HOUR ?
2. **RÉPONDU (13/12) : 30 R$.** Lock 10 min dans la base : 30 ou 50 R$ ?
3. **RÉPONDU (13/12) : « Oui, mais ça veut dire qu'il doit pas être AFK pour pouvoir tout le temps reset » : 0 délai, le verrou reste manuel.** Verrou sans aucun trou (E2) : un joueur resté dans sa base pourra reverrouiller sans arrêt ; on garde 0 quand même ?

## Journal

- 13/12, 23 h : plan ouvert (Chef de projet), d'après le message de Clément.

## Prototype Figma → Roblox (F1 de PLAN-001)

Fait le 13/12 par l'agent UI, sur le Daily 844 (`1014:6212`) et le Daily 667 (`1014:6673`). Rien posé dans Studio, rien poussé.

**Livrables** : `tools/clement/figma2roblox/` (extracteur `figma_extract.js` pour `use_figma`, convertisseur `f2r_convert.py`, plan commun `f2r_plan.py`, rendu `f2r_render.py`, planche `f2r_board.py`, essai à vide `test_luau_stub.py`, README avec les constantes de calibrage) ; script généré `tools/clement/f2r_ui015_daily.luau` (DRY_RUN = true, construit `UI_Rewards_F2R`, Enabled = false, sans toucher à `UI_Rewards`) ; planche `StealAShop-Art/Captures/2026-12-13_F2R/planche_figma_vs_rendu.png`.

**Ce qui marche** : lecture de 217 calques (pages Temps de jeu et Free Gift écartées) ; 212 instances construites avec les noms des calques Figma (`Day1`…`Day7`, `DayLabel`, `RewardName`, `RewardValue`, `DailyClaimButton`, `ClaimLabel`, `CloseButton`, `Tabs`…) ; cadres texte fusionnés en un TextLabel (39) ; dégradés, contours, coins, images (tuiles comprises), ombres dures. Le script passe la syntaxe Luau et tourne avec de faux Instance (noms clés présents, `Enabled = false`). Rendu du JSON contre l'export Figma : 0 boîte décalée de plus de 1 px sur 177 aux deux tailles ; pixels différents 8,2 % (844) et 9,9 % (667), dont 3,1 % et 3,7 % hors zones de texte. Écarts hors texte connus : icône du jour 2 (image corrompue dans Figma, remplacée par la vraie caisse Zone 3), lueur floue du jour 3 (liseré net), étoiles (approximation). Le texte du rendu utilise Arial Black et Impact, il n'est donc pas comparable.

**Ce qui reste** :
- 4 images sans ID publié, à publier par Clément : Pattern (`2ad3da3d`), Rays (`799494ab`), Quilt (`48d6dcc4`), Selected (`ef60b00a`) ; PNG dans `tools/clement/figma2roblox/data/images/`. Vérifier que la couronne (`99920440823806`) et la lueur (`130850617844067`) du DEV sont bien les images de la maquette.
- Constantes de calibrage non mesurées (taille du texte, hauteur de ligne, contours, coins) : à mesurer une fois en Studio (README).
- Texte et contours en pixels exacts seulement à 844 de large ; deux UIStroke (cadre + texte) sur un même TextLabel (2 cas) à vérifier en Studio.
- Non géré : ombres floues, masques, mode de fusion, dégradés radiaux, espacement des lettres.
- Pas encore fait : Temps de jeu, Free Gift, boutique, améliorations (relancer l'extracteur sur chaque cadre).

**Prochaine étape** : l'exécutant Studio lance `f2r_ui015_daily.luau` dans le LAB (DRY_RUN puis réel), active `UI_Rewards_F2R` sur une copie `_PHONE_CLAUDE`, capture en Play à 844 × 390 (accord de Clément requis) et la place à côté de l'export Figma ; on corrige les constantes de calibrage d'après l'écart, puis on généralise aux autres onglets.

### Résultat du lot Studio n° 19 (14/12, exécutant Studio, DEV v2469+, 1 Play accordé par Clément)

- **Posé** : `f2r_ui015_daily_pret.luau` lancé dans le DEV (DRY_RUN : 403 instances, seule image sans ID = `Studs`, calque caché ; puis écriture). `StarterGui/UI_Rewards_F2R` : 403 descendants, `Enabled = false`, 0 script, 0 Highlight ; `UI_Rewards` non touché ; aucun ancien F2R, donc pas de sauvegarde. Pas de `save_place` (demandé).
- **Capture** : 1 Play DEV, appareil personnalisé 844 × 390 (créé puis supprimé), UI de jeu masquée, fond uni #444444 derrière (celui de l'export Figma), pas d'achat. Prise d'écran Windows recadrée sur la fenêtre 844 × 390 (repérée par un cadre magenta), 2 prises identiques au pixel. Dossier `StealAShop-Art/Captures/2026-12-14_F2R_Daily/` : `figma_844x390.png`, `studio_844x390.png`, `planche_figma_vs_studio.png`, `ecart_844x390.png`.
- **Positions** : recherche locale ±6 px sur 16 boîtes (fenêtre, en-tête, croix, compte à rebours, Day1 à Day7, CLAIM, 3 onglets) : décalage 0 px partout, sauf en-tête et compte à rebours 1 px à droite (StreakLine -4 / -1 px : texte).
- **Pixels différents** (écart max des canaux > 24, boutons Roblox du coin masqués) : 21,9 % sur tout l'écran, 14,5 % hors texte. Hors cartes (fenêtre, en-tête, CLAIM, onglets) : 1,5 % hors texte ; cartes : 61 %.
- **Cause du reste (pas un défaut de position)** :
  1. **Les 5 images publiées par Clément sont des ID de Decal, pas d'Image** : `ContentProvider:PreloadAsync` = Failure pour Pattern 120051321046632, Quilt 75195276960665, Rays 138431340184143, Selected 105718417420872, caisse Zone 3 130444952867875. `GetObjects` donne le Decal et sa `Texture` (Image) : Pattern 106796926466727, Quilt 113386846132929, Rays 86335180426773, Selected 132077615745345, Z3Box 76905082886646 (les 5 chargent : Success). À remplacer dans `images_daily.json` / `IMG`, puis relancer (non fait : hors consigne).
  2. Icônes du DEV différentes de la maquette : Day 4 = caisse en carton (la maquette a un coffre sombre), Day 5 = liasses (la maquette a un marteau), billets plus gros. Les ID du DEV (132916962886674, 90748953656553, 137831162447641) se chargent, ce sont d'autres images.
  3. Texte : même hauteur de capitale (11 px pour Day N, TextSize 14) donc `text_k = 1,0` juste, mais Roblox Heavy est 12 % plus étroit que Figma Black (Day 1 : 33 px contre 37 ; « Legendary Item » 139 contre 160 ; ratio 0,86 à 0,89 partout) : probablement un espacement des lettres non géré. « 5 min cash » tient sur une ligne dans Roblox (60 px dans 66), sur deux dans Figma.
  4. Hauteur de ligne : à TextSize 12, `LineHeight` 0,833, l'écart entre lignes mesuré est de 10 px dans Roblox contre 13 px dans Figma (2 lignes de « Premium box ») : la valeur juste est près de 1,08 ; `line_natural` 1,2 est trop haut, environ 0,92 (à confirmer avec une copie à 2 lignes).
  5. Bande de contour de 3 px autour des cadres : fenêtre 0,6 % de pixels différents, CLAIM 10,5 %, cartes 7 à 14 % (27 % pour Day 2 : image manquante) ; coins non mesurables à l'œil, pas d'écart visible : `frame_stroke_k` et `corner_k` à 1,0 gardés. Contour de texte : non mesuré (texte trop différent).
- **À corriger dans l'outil** : `UI_Rewards_F2R` sort avec `ScreenInsets = DeviceSafeInsets` : sur l'appareil simulé la zone fait 844 × 370, la maquette est décalée de 20 px vers le bas et tronquée. J'ai mis `ScreenInsets = None` sur la copie pendant le Play seulement (le script devrait l'écrire).


### Corrections de l'outil après le lot Studio n° 19 (14/12, agent UI, rien posé dans Studio)

Outil : `tools/clement/figma2roblox/` ; script régénéré `tools/clement/f2r_ui015_daily.luau` (et sa copie `f2r_ui015_daily_pret.luau`, identique tant que rien de neuf n'est publié). Vérifié hors Studio : `f2r_render.py` (0 boîte décalée sur 177, 6,5 % de pixels différents dont 3,1 % hors texte, avec les vraies polices Montserrat Black / Luckiest Guy / Fredoka One lues dans le client Roblox), `test_luau_stub.py` (408 instances, mêmes noms, ScreenGui `Enabled = false`), planche `StealAShop-Art/Captures/2026-12-14_F2R_Daily/planche_hors_studio_v2.png`. À recapturer en Studio par l'exécutant.

1. **Images** : les 5 ID de Decal sont remplacés par les ID d'**image** trouvés au lot 19 (`images_daily.json`, champ `id`). Nouveau champ `decal` : un Decal publié est lu par le script de Studio (`InsertService:LoadAsset`, Texture du Decal, table `DECALS`) et son ID d'image est imprimé. `publier_f2r_images.ps1` reste en type Decal (Open Cloud ne publie pas d'autre type), le dit en tête, et le script de Studio fait la conversion, comme les autres scripts du dépôt (`decal.Texture`).
2. **Icônes** : le DEV avait d'autres images. On prend celles de la maquette (PNG exportés de Figma, déjà dans `data/images/`) : billets `6ec1179d`, coffre sombre `0a8c80d1`, marteau `e74d949c`. Elles n'ont pas encore d'ID : **Clément doit les publier**. La couronne (`99920440823806`) et la lueur (`130850617844067`) restent les ID du DEV, à vérifier à la recapture.
3. **Texte, vraie cause (mesurée, pas un espacement de lettres : aucun dans le Daily)** : Roblox ne dessine pas le corps demandé. Le corps réel = `TextSize` × 1,053 / (ascendante + descendante de la police). Montserrat (0,968 + 0,251 = 1,219) : × 0,86 ; Luckiest Guy (1,0) : × 1,05 (REWARDS 91 px contre 88). Mesuré sur 5 textes de la capture (rapport de largeur 0,85 à 0,89) et recoupé avec les deux polices. Le convertisseur calcule maintenant `TextSize` = corps Figma × (asc. + desc.) / 1,053 (Day N : 14 → 16 ; Day 7 : 24 → 28 ; Legendary Item : 19 → 22 ; REWARDS : 20 → 19). **Interligne** : Roblox écarte les lignes de `LineHeight` × corps dessiné (9 px mesuré à `TextSize` 12 et `LineHeight` 0,833, soit 0,833 × 10,4), pas de `LineHeight` × `TextSize` : `LineHeight` = hauteur de ligne Figma / corps dessiné (≈ 1,0 pour 100 %). `line_natural` passe à 1,0. Épaisseur du contour de texte (`ScaledSize`) recalée sur le nouveau `TextSize`. **À confirmer à la recapture** : largeur de « Day 7 », « Legendary Item », écart des 2 lignes de « Premium box » (12 px attendus), et la position verticale des textes d'une ligne (interligne changé).
4. **Écran** : `gui.ScreenInsets = Enum.ScreenInsets.None` (plus `IgnoreGuiInset`) : zone de 844 × 390.
5. **Pastilles « ! »** : le carré sombre venait du contour noir de `TabAlert` (cadre rond, `UICorner` 0,5) en `LineJoinMode = Miter` : Roblox le dessine carré autour du rond. Le convertisseur met maintenant `Round` sur tout cadre à coins arrondis (le fond du cadre n'était pas en cause : transparence 0, dégradé rouge seul). À confirmer à la recapture.
6. **Animations** (demande de Clément : gleams, rotations…) : le code de Cantin en joue déjà, par attributs, via `UiAttrFx` et `FramewispFx` (`Config/UiMotion.AttrFx`). Le convertisseur les pose donc, sans nouveau contrôleur, d'après `anims.json` (reprend les recettes déjà validées de l'écran UI-015 ; aucune version animée dans Figma n'a été lue). Posés : `Rays` (7) tournent, 8 reflets (7 cartes + face de CLAIM), icône du Day 7 qui se balance, 3 pastilles « ! » qui se balancent, 12 particules du Day 7 qui scintillent. Aperçu en Edit : `tools/clement/f2r_apercu_animations.luau`.

**À publier par Clément (une fois)** : depuis la racine du dépôt, la commande "pwsh -File tools\clement\publier_f2r_images.ps1" (clé API Open Cloud du groupe demandée au lancement, 3 images). Elle écrit les ID de Decal dans `data/f2r_images_ids.csv` et régénère `tools/clement/f2r_ui015_daily_pret.luau`. Essai sur une seule : "pwsh -File tools\clement\publier_f2r_images.ps1 -Limite 1". Ensuite l'exécutant lance `f2r_ui015_daily_pret.luau` (DRY_RUN puis écriture ; l'ID d'image de chaque Decal est imprimé, à reporter dans `images_daily.json` champ `id`), recapture à 844 × 390 et lance `f2r_apercu_animations.luau` (Edit, sur la copie affichée) pour filmer.

**Texte de liaison pour Cantin (écrans faits par l'outil Figma → Roblox, animations posées en attributs)**

Les écrans construits par l'outil (`UI_Rewards_F2R` pour commencer) portent des attributs d'animation sur leurs éléments. Aucun script dans l'UI : le code existant les joue. Rien à créer pour les quatre premiers, ils sont déjà lus par `UiAttrFx` et `FramewispFx` (valeurs de `Config/UiMotion.AttrFx`) :
- `FigmaSpin = true` avec `SpinSpeed` (degrés par seconde, nombre) : l'élément tourne en continu, sans pause (rayons derrière les cartes : 18 ; derrière le Day 7 : 12).
- `Gleam = "Loop"` : reflet blanc penché qui traverse l'élément, 3 s de passage (courbe Sine), 2 s de pause, bande de 0,22 ; chaque élément à son moment. Posé sur les 7 cartes et sur la face du bouton CLAIM.
- `Idle = "Wiggle"` : toutes les 4 s, balancement amorti de ± 12 degrés en 0,8 s, éléments décalés de 0,7 s. Posé sur l'icône du Day 7 et les pastilles « ! » des onglets.
- Tout s'arrête quand l'élément n'est pas affiché ou avec « animations réduites », et revient à l'état de la maquette.
- **Seule demande nouvelle : `UIAnim = "Twinkle"` avec `UIAnimPeriod` (secondes, 1,6)** : l'élément (12 petites étoiles et points du Day 7) « respire » : échelle de 0,55 à 1,15 et opacité de 1 à 0,4, en sinus sur la période, chaque élément décalé ; à ranger avec les autres dans `UiAttrFx`, même arrêt que ci-dessus. Les autres animations restent à lister avant d'en ajouter (ex. pulsation d'une carte « du jour »).
- Les attributs `F2R` (id du calque Figma) et les nœuds `F2R_*` (ombres, liserés fabriqués par l'outil) ne sont pas lus par le code.
- Le script d'aperçu `tools/clement/f2r_apercu_animations.luau` (Edit seulement) rejoue ces mêmes valeurs pour une capture ; il n'est pas du jeu.

**Tests** : recapture du Daily à 844 × 390 après la publication des 3 icônes : largeur des textes (Day 7, Legendary Item, CLAIM, REWARDS), écart des 2 lignes de « Premium box », position des textes d'une ligne, pastilles « ! » sans carré, icônes de la maquette (coffre, marteau, billets de même taille), zone de 844 × 390 ; puis aperçu des animations en Edit (rayons qui tournent, reflets, balancement, scintillement) ; ensuite le Daily 667 et les autres écrans.

### Retour de Clément sur le Daily posé (14/12) : tailles qui suivent l'écran, titre, croix, « ! » (agent UI, rien posé dans Studio)

Capture de Clément : `StealAShop-Art/Captures/2026-12-14_F2R_Daily/edit_v2.png`. Cause du « petit » : l'outil écrivait des tailles de texte et de contour en **pixels** (exactes seulement à 844 de large) ; la fenêtre, elle, grandit avec l'écran (×1,9 sur la capture).

**Modèle relu** : `StarterGui/UI_AuraShop` (Trail Shop, lecture seule) et sa maquette Figma (`711:4563`, 844 × 390). Bandeau = 0,164 de la hauteur de la fenêtre ; titre Montserrat Heavy en `TextScaled`, boîte de 0,86 du bandeau, contour 0,1 (`ScaledSize`) ; maquette : titre à 0,55 du bandeau (33 px dans 60), contour 2 px ; croix 44 px = 0,73 du bandeau, `TextScaled` à 0,7 de la croix, contours en `ScaledSize` (croix 0,055, fenêtre 0,006) ; pastille « ! » : `UI_Upgrades` `TabAlert` (0,38 de l'onglet, dégradé rouge, anneau, reflet, contour 0,1 en `ScaledSize`), même dessin que la nôtre.

**Maquette Figma corrigée** : nouveau cadre `v20 Daily 844 (modèle Trail Shop : titre, croix, textes)` (`1085:4549`, à droite du v19 gardé tel quel) : titre REWARDS de 20,4 à 26,7 px (0,55 du bandeau de 48,5), centré dans le bandeau ; croix de 29,3 à 34,9 px (0,72 du bandeau), centrée, à 0,14 du bandeau du bord droit ; étiquettes d'onglets de 10 à 11,5 px (minimum de 11). Le reste est inchangé.

**Convertisseur** (`f2r_plan.py`, `f2r_convert.py`, `f2r_render.py`) :
1. Texte en `TextScaled` + `TextWrapped` : la boîte de chaque texte = lignes × interligne de Figma (lignes comptées avec les vraies polices), ancrage gardé ; 65 textes. Le corps dessiné est celui de Figma à 844 et grandit avec la fenêtre. Plafond Roblox de TextSize 100 pris en compte.
2. Contours de cadres en `ScaledSize` (113 contours, plus aucun `FixedSize`), épaisseur = Figma / largeur de l'élément ; contour `Round` sur les cadres arrondis (pastilles).
3. Script régénéré (`f2r_ui015_daily.luau`, source `1085:4549`) et `f2r_ui015_daily_pret.luau` avec les 3 ID de Decal du CSV. Test à vide : 445 instances, mêmes noms, `Enabled = false`.
4. Rendu hors Studio aux tailles demandées, zoom ×3 : `f2r_render.py ... --screen 667 317 --crop ... --zoom 3`. Planche à côté de Trail Shop : `Captures/2026-12-14_F2R_Daily/planche_v20_vs_trail.png` (844 Figma / rendu, 667, 1920, zoom ×3 du bandeau) ; rendus `rendu_v20_844x390.png`, `rendu_v20_667x317.png`, `rendu_v20_1920x1080.png`, zooms `zoom3_v20_*`. À 667 × 317 : étiquettes d'onglets 9 px et noms de cartes 9,5 px (la fenêtre est à ×0,79) : sous les 11 px voulus, à décider avec la v20 du 667.

**Hypothèses à confirmer par la recapture (le rendu hors Studio ne les prouve pas)** : (a) en `TextScaled`, la hauteur de ligne de Roblox égale le corps dessiné (`scaled_k` = 1,0 dans `calib.json`) ; si un texte sort 10 % trop petit ou grand, corriger `scaled_k` et régénérer ; (b) l'épaisseur `ScaledSize` d'un cadre suit sa largeur (cohérent avec `UI_AuraShop`, deux mesures) ; (c) position verticale des textes d'une ligne (boîte plus serrée). Mesurer à 844 × 390, 667 × 317 et 1920 × 1080 : largeur de « Day 7 », « Legendary Item », REWARDS, CLAIM, hauteur du titre dans le bandeau, croix à 0,72 du bandeau, pastilles « ! » sans carré, contours non épaissis.

**Texte de liaison** : inchangé (attributs d'animation, voir plus haut) ; rien de plus pour Cantin.

### Résultat du lot Studio n° 21 (14/12, exécutant Studio, DEV, 1 Play accordé par Clément « Validé, Play OK » vers 13 h 52)

- **Posé** : `f2r_ui015_daily_pret.luau` (v20, 13 h 50) lancé dans le DEV, DRY_RUN puis écriture : 440 instances, `Enabled = false`, `ScreenInsets = None`, 0 script, 0 Highlight, `UI_Rewards` non touché. **Les 3 Decal sont résolus avant la construction** (faute du lot 20 corrigée) : 0a8c80d1 → 107184315483913, 6ec1179d → 105827468222409, e74d949c → 112951556408517. 15 images distinctes, `PreloadAsync` = Success pour toutes ; seule image sans ID : `Studs` (calque caché). Tous les textes sont en `TextScaled` (les 2 TextButton restants, `DailyClaimButton` et `CloseButton`, ont un texte vide) ; 0 `UIStroke` hors `ScaledSize`. Ancien F2R sauvegardé dans `ServerStorage/MapBackups/2026-12-14_UI_F2R_Daily`. Pas de `save_place`.
- **Capture** : 1 Play Solo, appareil personnalisé 844 × 390 (échelle réelle), UI du jeu cachée (le jeu rallume `UI_Hotbar` : mis sous le fond), copie F2R activée, fond #444444, prise d'écran Windows recadrée sur la fenêtre (repérée par un fond magenta, 844 × 390 exactement). Animations gelées pour comparer à une maquette fixe (attributs retirés sur la copie du Play, rotations remises, reflets `GleamFx` détruits) : 2 prises identiques au pixel. Même Play : 667 × 317 (`SetResolutionAsync`), 2 prises identiques. Les 2 boutons ronds Roblox du coin haut gauche sont masqués dans les mesures. Rien acheté ni réclamé. Arrêté, appareil supprimé.
- **Fichiers** (`StealAShop-Art/Captures/2026-12-14_F2R_Daily/`) : `studio_v20_844x390.png`, `studio_v20_667x317.png`, `planche_v20_figma_vs_studio.png`, `ecart_v20.png` (rouge = écart, vert = zones de texte).
- **Boîtes** (recherche locale ±6 px sur 15 boîtes : fenêtre, en-tête, croix, compte à rebours, Day1 à Day7, CLAIM, 3 onglets) : décalage 0 px sur 14 ; compte à rebours -1 / +2 px, mesure peu fiable (la boîte est presque toute en texte). Bords vérifiés : fenêtre, CLAIM identiques.
- **Pixels différents** (écart max des canaux > 24, coin masqué) : **15,1 % sur tout l'écran, 10,7 % hors texte** (texte = 23,7 % de l'aire). Hors cartes et hors texte : 3,6 % ; cartes hors texte : 39 %. Lot 19 : 21,9 % / 14,5 % ; les deux références Figma diffèrent (v19, v20), pas strictement comparable.
- **TextScaled, hauteur de capitale (1re lettre, Studio / Figma, ±1 px)** : REWARDS 19/18 (1,06), CLAIM 15/17 (0,88), Day 7 15/16 (0,94), $1,2M/s 13/14 (0,93), Legendary Item 11/13 (0,85) ; petits textes de 9 px : 1,00 (Day N, Premium box). **`scaled_k` ≈ 0,93** (moyenne des 5 glyphes ≥ 13 px ; 0,99 sur les 12 textes, bruit de ±1 px sur 9 px). Largeur de l'encre : REWARDS 1,02, CLAIM 1,02, compte à rebours 1,03, « Day 7 in 5 days! » 1,03 ; Day N, Premium box, Sledge hammer 0,88 ; Day 7 0,86 ; $1,2M/s 0,90 ; Legendary Item 0,83 (moyenne 0,92). Donc les textes Luckiest Guy / en-tête sortent à la bonne taille ; les textes Montserrat des cartes sortent 10 à 17 % trop étroits. À 667 × 317 les rapports sont les mêmes (échelle 0,790 : 0,83 à 1,06), donc TextScaled suit bien la fenêtre. « 5 min cash » tient sur une ligne dans Studio, sur deux dans Figma.
- **Écarts visibles restants** : (1) **le contour jaune du jour courant (Day 3) n'apparaît pas** : `Today` porte un `UIStroke` `Outer` (ffe600, 0,0647) mais `Day3` a `ClipsDescendants = true`, qui le coupe ; (2) Day 2 montre la caisse de la zone 3 (image du DEV), la maquette n'a pas d'icône (calque Figma corrompu) ; (3) scintillements du Day 7 en carrés orange (Figma : croix) ; (4) icône du Day 1 plus petite que celle de la maquette. Positions des textes d'une ligne : 0 à +2 px (CLAIM +1, $1,2M/s +2, Legendary Item +1).
- **Reste à faire** : régler `scaled_k` (0,93 ou par police), sortir le contour `Today` du clipping, puis recapturer ; Play 667 : pas de maquette Figma 667 à comparer (`planche` seulement à 844).

### Retours de Clément sur le Daily v20 en Play et mesures du lot 21 (14/12, agent UI, rien posé dans Studio)

**Maquette Figma** : nouveau cadre `1089:4549` « v21 Daily 844 » (copie du v20 `1085:4549`, qui reste). Day 1 : un petit billet seul (`UI_Icon_Daily_Billet`, billet volant validé de `build_offres.py`) ; Day 3 : la liasse actuelle, inchangée ; Day 6 : un gros coffre d'argent (`UI_Icon_Daily_CoffreArgent`, coffre 12H des offres sans médaille). Noms des cartes avec retour à la ligne explicite (« 5 min / cash »…). Fond des cartes : intact. Images dans `StealAShop-Art/Icons/Daily_F2R_2026-12-14/` et `data/images/` (`12ce2f24`, `7986e947`) ; JSON `data/daily844_v21.json`.

**Pourquoi les petits effets manquaient** : `UIAnim = "Twinkle"` n'est lu par aucun code (`grep UIAnim src/` : rien sur origin/main ; `UiAttrFx` ne connaît que Gleam, Idle, FigmaSpin). C'est du code à écrire, pas un élément invisible. Les 12 points (étoiles et ronds) du Day 7 portent déjà `UIAnim="Twinkle"` et `UIAnimPeriod=1.6`.

**Carrés jaunes** : la `STAR` de Figma devenait un `ImageLabel` avec la texture de particule de Roblox (un simple point) et le contour jaune de la `STAR` en `UIStroke` de cadre, donc un carré jaune autour d'un point. Corrigé : une vraie étoile à 4 branches (`etoile4.png`, rayon intérieur 0,28 comme Figma), aucun contour de cadre.

**Centrage des icônes** : mesuré dans Figma (encre) : zone libre entre le bas de « Day N » (15,5) et le haut du nom (69) = centre 42,3 ; icône à 42,7 : centrée à 0,4 px. Dans Studio, « 5 min cash », « Zone 3 box », « 15 min cash » tenaient sur 1 ligne (2 dans Figma), la zone libre changeait donc (centre 48) et les icônes semblaient hautes. Corrigé par les retours à la ligne explicites : 2 lignes partout, comme Figma. Toutes les images d'icône ont l'encre centrée (écart ≤ 0,5 %).

**Convertisseur** :
1. `TextScaled` : la boîte du texte = lignes × corps Figma × (ligne de la police / `roblox_em`), sans l'interligne de Figma. Les mesures du lot 21 s'expliquent ainsi : Roblox ignore `LineHeight` pour choisir la taille, puis dessine 0,863 (Montserrat) ou 1,055 (Luckiest Guy) du `TextSize`. Prévu : Montserrat interligne 100 % de 0,86 à 1,0 ; REWARDS de 1,06 à 1,0 ; CLAIM et compte à rebours (interligne automatique, 1,02 à 1,03) légèrement plus petits. `scaled_k` reste 1,0 (réglage fin, pas 0,93 : un facteur unique aurait remis les textes à interligne automatique trop petits).
2. Étoiles : image `etoile4`, sans `UIStroke`.
3. Contour jaune du jour courant : `Today` sort de `DayN` (qui coupe) et devient `Today_DayN`, juste après la carte (7 calques). **À dire à Cantin** : `Today` n'est plus enfant de `DayN`, mais frère `Today_DayN` dans `Streak`.
4. Rendu hors Studio à toute taille avec zoom ×3 : `f2r_render.py ... --screen W H --crop ... --zoom 3`. Planche avant/après : `Captures/2026-12-14_F2R_Daily/planche_v21_avant_apres.png`.

**À publier par Clément** (3 images, une seule commande) : « pwsh -File tools\clement\publier_f2r_images.ps1 » (« -Limite 1 » pour un essai). Le script note les ID dans `f2r_images_ids.csv` et réécrit `f2r_ui015_daily_pret.luau`. Sans publication, le script se pose quand même : « Images sans ID : 12ce2f24, 7986e947, etoile4 » (Day 1 et Day 6 sans icône, étoiles sans image).

**Demande de code pour Cantin (texte de liaison)** : « Lire l'attribut `UIAnim = "Twinkle"` (période `UIAnimPeriod`, 1,6 s par défaut) sur les ImageLabel et Frame des écrans, dans `UiAttrFx`, derrière `Features.UiAttrFx`. Mouvement : reprendre celui de `ShopCardTier` (étoile qui grossit et rétrécit : taille de 0,6 à 1,1 fois la taille posée, transparence de 0 à 0,6, rotation lente de 40 degrés par seconde), phase décalée par élément (au hasard fixe), valeurs dans `Config/UiMotion.AttrFx.Twinkle`. Rien à faire si l'élément est caché ou si l'écran est fermé. Éléments concernés : Particle_1 à Particle_12 de `UI_Rewards_F2R.Root.Window.DailyPage.Streak.Day7` (5 étoiles et 7 points). » De plus : `Today_DayN` (voir plus haut).

**À recapturer** par l'exécutant (844 × 390, puis 667 × 317) : largeur de « Day 7 », « Legendary Item », « Premium box », REWARDS, CLAIM (rapport Studio / Figma attendu 1,0) ; contour jaune du Day 3 ; étoiles du Day 7 (croix blanches à liseré jaune) ; icônes de Day 1, 3 et 6 centrées entre le titre et le nom. Les tests à vide : 423 instances.

## Daily v22 (14/12, agent UI) : images d'argent de la boutique, speed avec chaque argent

**Statut : READY_FOR_REVIEW** (maquette Figma + script régénéré ; rien écrit dans Studio). Clément refuse la v21 (le petit billet de Day 1 n'est pas celui de la boutique).

### Résultat
- **Figma** (page Actuel) : Daily `1094:4549` (v21 `1089:4549` gardée), Playtime `1094:5013` (même v22, page du temps de jeu visible).
- **Images d'argent = celles de la boutique v8.6**, dans l'ordre de valeur : Day 1 la liasse (`a4a554c0`, 40 px), Day 3 la pile de billets (`765a8148`, 45 px), Day 6 le coffre de billets (`f53d7292`, 50 px). Elles ont déjà un ID d'Image dans le DEV (lu sur `UI_RobuxShop_v2…Preview_1.ImageStack`) : liasse 126870071895711, pile 137100581185838, coffre 133718146413524. **Aucune publication nouvelle.** Les billet et coffre d'argent générés de la v21 sont retirés du script de publication.
- **Speed** sur chaque carte d'argent : `SpeedIcon` (basket rouge `UI_Icon_SpeedBoost`, rbxassetid 114903617420676, 24 px, en bas à droite de l'image d'argent) + deux lignes : `RewardName` « 5 min cash » et `RewardSpeed` « +5 min speed » (Day 1) ; 15 / 15 (Day 3) ; 30 / 30 (Day 6). Playtime : cartes « $1.2K cash », « $3K cash » et « $15K cash » ont `SpeedIcon` + `RewardSpeed` (« +5 / +10 / +30 min speed »). Texte en 10 px (la carte fait 85 px : « +30 min speed » = 76 px). La carte « ×2 Cash for 10 min » n'est pas un don d'argent : inchangée.
- **Régénéré** : `tools/clement/f2r_ui015_daily.luau` (221 instances) ; `f2r_ui015_daily_pret.luau` (IDs connus remplis) ; banc OK (427 instances, `Enabled=false`). Mesuré hors Studio à 844 × 390 (zoom ×3) : images entières et centrées, aucun texte ne déborde. À 667 × 317 le texte de 10 px tombe à 7,9 px : **sous la règle des 11 px**, à juger par Clément en Play.
- **Planche** : `StealAShop-Art/Captures/2026-12-14_F2R_Daily/planche_v21_v22_daily_playtime.png` (+ `rendu_v22_844x390.png`, `rendu_v22_667x317.png`, `zoom3_v22_cartes.png`). Le Playtime est vu en Figma seulement (le convertisseur ne le sort pas).
- **Boutique à jour ?** La page Actuel contient bien la v8.6 validée (`1033:5273`, 844 ; `1033:5997`, 667) : Cash ×2/×4/×8/MAX et Speed ×2/×4/×8/MAX, prix 19/49/99/199, mêmes images que le DEV. Écarts : le DEV a en plus les paliers Luck (Luck_2/4/8) absents de ce cadre ; MAX Cash = 6 copies du coffre dans Figma, 3 dans le DEV. Boutique non modifiée.

### Ce que Clément doit publier
Seulement l'étoile à 4 branches (déjà annoncée en v21), avec : "pwsh -File tools\clement\publier_f2r_images.ps1" (essai : "pwsh -File tools\clement\publier_f2r_images.ps1 -Limite 1"). Rien d'autre.

### Texte de liaison (pour Cantin, sans numéro)
Dans le Daily et dans le Playtime, chaque récompense d'argent donne aussi de la vitesse. La carte montre l'image d'argent, puis `SpeedIcon` (la basket rouge) et deux textes courts : `RewardName` (« N min cash ») et `RewardSpeed` (« +N min speed »). Ce que Cantin doit donner : en plus de l'argent, un gain de speed calculé comme l'argent (les minutes de tapis selon la vitesse du joueur), jamais une valeur écrite par l'UI ; les deux textes se remplissent depuis le même calcul. Les cartes qui ne donnent pas d'argent (caisses, marteau) n'ont ni `SpeedIcon` ni `RewardSpeed`. Noms nouveaux : `SpeedIcon`, `RewardSpeed` (Daily : Day1, Day3, Day6 ; Playtime : Preview_1, Preview_2, Preview_5). Rappel : `UIAnim="Twinkle"` n'est lu par aucun code (demande v21 inchangée), et les cadres `Today_Day1` à `Today_Day7` sont les contours de « jour courant », sortis de leur carte.

### Tests
Dans le DEV en Play à 844 × 390 : comparer à la planche, vérifier Day 1, Day 3, Day 6 (image entière, basket visible, deux lignes de texte sans débord), puis le Playtime. Mesurer les 5 tailles et la lisibilité du texte de 10 px sur téléphone.

## Daily v22 validé : texte minimal à 667 et Temps de jeu v23 (14/12, agent UI)

**Statut : READY_FOR_REVIEW** (maquette Figma + scripts régénérés ; rien écrit dans Studio). Le Daily v22 ne change pas de dessin.

### Résultat
- **Texte à 11 px sur petit téléphone** : l'outil pose un `UITextSizeConstraint` (`MinTextSize`) sur chaque texte qui tombe sous 11 px à 667 × 317 et qui tient encore agrandi. Daily : 29 textes plafonnés (titres « Day N », « Zone 3 box », « Premium box », « Sledge hammer »…) ; 844 inchangé. **Ne tiennent pas à 11 px dans leur carte (85 px de large) et restent à 7,9 px à 667** : les 6 lignes « N min cash » / « +N min speed » du Daily (Day 1, 3, 6), « Free Gift » (étiquette du HUD, non touchée) et « NEXT UPDATE IN … » du bandeau. Il faudrait une carte plus large ou un texte plus court : choix de Clément. Le Luau `tools/clement/f2r_ui015_daily.luau` est régénéré (221 instances, 29 contraintes) ; `f2r_ui015_daily_pret.luau` contient tous les IDs du CSV (Coffre, Marteau, Étoile 82885490079718 ; Pattern, Rays, Quilt, Selected gardent leurs IDs d'Image du DEV, les Decals du CSV ne chargent pas dans un ImageLabel) ; banc OK (456 instances, `Enabled=false`).
- **Temps de jeu v23** : Figma `1103:4549` (page Actuel ; v22 `1094:5013` gardée). Même recette de carte que le Daily : cartes 85 × 100 clonées des Day N, fond en dégradé par valeur, rayons et motif de points, titre de case à 14 px comme « Day 1 », image centrée, nom sur 2 lignes. Cases : 5 MIN liasse + basket « 2 min cash / +2 min speed » ; 10 MIN pile + basket « 5 min cash / +5 min speed » (ces deux prises : voile et coche du Daily) ; 15 MIN « READY! » caisse « Zone box » (halo jaune) ; 20 MIN « ×2 Cash / 10 min » ; 30 MIN coffre + basket « 25 min cash / +25 min speed » ; 45 MIN « Rare box / Zone 2 » en orange ; 1 HOUR multicolore comme le Day 7 (sunburst dans la case, étincelles), Flying Saucer « $156M/s ». Minutes d'argent lues dans `Config/Rewards.PlaytimeV2` (2, 5 et 25 min de revenus) ; aucune valeur inventée. Barre « NEXT GIFT » et repères du v19 validé, repères au-dessus de la barre, sans coins arrondis, repères pris avec la coche du Daily (pas de rond vert). Plus de fond noir arrondi ni de minuteur sous les cases, plus de bouton CLAIM dans la case.
- **Règles de Clément appliquées** : étapes par-dessus l'acquis ; 1 HOUR multicolore, sunburst dans la case ; ni pastilles noires arrondies ni rond vert à coche ; pas de grosse case cochée ; pas de CLAIM trop gros ; moins de mots par carte (plus de « Keep playing » par carte ; la phrase d'aide du bas est gardée) ; argent + basket + « +N min speed » comme le Daily.
- **Luau** : `tools/clement/f2r_ui015_playtime.luau` (240 instances) et `f2r_ui015_playtime_pret.luau` (banc OK : 481 instances, `Enabled=false`). Images : liasse, pile et coffre de la boutique, basket (IDs d'Image déjà dans le DEV) ; caisse, ×2, Rare box et Flying Saucer prises dans le DEV (`PlaytimePage.List.Preview_3/4/6/7.Icon`, 123386984775846, 90748953656553, 97801885378809, 91356518012367). **Rien à publier de plus.**
- **Planche** : `StealAShop-Art/Captures/2026-12-14_F2R_Daily/planche_daily_v22_playtime_v22_v23.png` (Daily v22, Playtime v22, v23 en Figma ; rendu 844 et 667 ; zooms ×3). Vérifié hors Studio : aucun texte ne déborde de sa carte à 844 et 667.

### Texte de liaison (pour Cantin, sans numéro)
Page du temps de jeu, nouvelle mise en page (même recette de carte que le Daily). Les noms du contrat restent : `Preview_<i>`, `RewardName` (titre « 5 MIN », « 15 MIN »…, « READY! » sur la case prête), `RewardDesc` (nom du gain), `Icon`, `Claimed`, `Progress`, `NextLabel`, `Marker_<i>`, `ClaimedBadge`. Nouveaux : `SpeedIcon` et `RewardSpeed` (« +N min speed ») sur les cases d'argent (5, 10 et 30 min), comme dans le Daily ; la vitesse donnée suit le calcul de l'argent (minutes de tapis selon la vitesse du joueur), jamais une valeur de l'UI. Le calque `Today_Preview_<i>` (contour de la case prête, sorti de la case) se montre sur la case à prendre ; `Claimed` (voile et coche) sur les cases prises. La case de 1 h (`Preview_7`) montre l'objet fixe, son nom et son $/s dans `RewardValue`.

### À recapturer (exécutant)
Daily puis Temps de jeu à 844 × 390 et 667 × 317 : titres et noms (plancher 11 px), les 6 lignes cash / speed (7,9 px à 667, à juger), halo de la case prête, coches, repères de la barre.

## Rewards : un seul écran à deux pages et images d'argent sans badge (14/12, agent UI)

- **Image d'argent corrigée** : les IDs lus sur `UI_RobuxShop_v2…ImageStack` (126870071895711, 137100581185838, 133718146413524) portent les badges « 10 MIN / 1H / 3H » (capture `edit_daily_v22.png`) : retirés. Les images de la maquette sans badge sont dans `figma2roblox/data/images/` : `a4a554c0.png` (liasse), `765a8148.png` (pile), `f53d7292.png` (coffre), 512 px à fond transparent. La liasse de Figma ne fait que 48 px à l'origine (elle reste un peu pixelisée agrandie). Ajoutées au script de publication (`UI_F2R_Liasse`, `UI_F2R_Pile`, `UI_F2R_CoffreBillets`). **Clément doit publier : "pwsh -File tools\clement\publier_f2r_images.ps1"** (3 images neuves ; essai : "pwsh -File tools\clement\publier_f2r_images.ps1 -Limite 1"). Tant qu'elles ne sont pas publiées, Day 1, Day 3, Day 6 et les cases 5, 10 et 30 min du Temps de jeu n'ont pas d'image.
- **Autres IDs repris du DEV, vérifiés au rendu** : basket `UI_Icon_SpeedBoost` (114903617420676) propre sur la capture du DEV ; caisse, ×2 Cash, Rare box et Flying Saucer du Temps de jeu (123386984775846, 90748953656553, 97801885378809, 91356518012367) propres sur `2026-12-13_UI015_v19_DEV/02_playtime.jpg` ; couronne et caisse Z3 propres sur `edit_daily_v22.png`.
- **Un seul écran** : `UI_Rewards_F2R` avec `DailyPage` et `PlaytimePage` (noms du contrat `UI.luau`, lus sans les toucher), `Tabs.DailyTab / PlaytimeTab / GiftTab`, `GiftPage`. Daily visible, Temps de jeu caché (le code ou l'onglet bascule). Sources : Daily v22 `1094:4549` + Temps de jeu v23 `1103:4549` fusionnés (`data/rewards844_v24.json`, aucun dessin changé). Scripts : `tools/clement/f2r_ui015_rewards.luau` et `f2r_ui015_rewards_pret.luau` (tous les IDs du CSV posés ; reste vide seulement ce qui n'est pas publié). Banc à vide : 824 instances, `Enabled = false`. Les scripts `f2r_ui015_daily.luau` et `f2r_ui015_playtime.luau` restent comme pages seules ; le script prêt à lancer est `rewards`.
- **`3f94caf2` sans ID : voulu** : ce sont les deux calques `Studs` cachés (de `Window` et de `Header`), jamais affichés.
- **Écart au contrat** : la liste des cartes du Temps de jeu s'appelle `Cards` (cadre) et non `List` (ScrollingFrame + `Template`) ; à adapter par Cantin, sinon `List` serait un ScrollingFrame qui couperait les halos.

### Corrections du 14/12 (suite) : `List`, images propres, Day 7
- **`List` et `Template`** (contrat `UI.luau`) : le conteneur des cartes du Temps de jeu s'appelle `List` (ScrollingFrame, sans barre ni défilement ; 520 × 224 avec 8 px de marge pour que les halos ne soient pas coupés) ; `Template` caché (clone de la carte d'argent, avec `Timer` et `ClaimButton` cachés, exigés par le contrat). Figma `1103:4549` mis à jour ; contenu extrait dans `data/playtime_page_v23.json`.
- **Images d'argent propres** : retirées de `publier_f2r_images.ps1` (Clément ne lance qu'une commande, celle de l'autre agent : `publier_images_manquantes_2026-12-14.ps1`, qui écrit `Icons/Manquantes_2026-12-14/ids.csv`). `figma2roblox/f2r_pret.py` lit les deux CSV (colonnes `ItemId`, `AssetId` ; clé = hash de 8 caractères contenu dans `ItemId`, ou nom listé dans `csv_names` de `images_daily.json`) : à accorder avec `LISTE.md` quand il paraît. Commande : `python -I -X utf8 f2r_pret.py` depuis `tools/clement/figma2roblox`. En attendant, liasse (`a4a554c0`), pile (`765a8148`) et coffre de billets (`f53d7292`) restent sans ID (jamais les images à badge). PNG prêts : `figma2roblox/data/images/<hash>.png` (512 px, fond transparent ; la liasse n'a que 48 px à l'origine).
- **Day 7 prêt pour un vrai objet** : Figma `1110:4577` (copie du v22, v22 gardée), point d'interrogation retiré ; noms inchangés : `Icon` (image de l'objet), `RewardName` (nom, 19 px), `RewardValue` (« $X/s », vert, sans fond). Textes provisoires « Legendary Item » / « $1.2M/s » en attendant l'objet à 10 milliards de $/s (nom, revenu et icône à recevoir ; l'icône doit avoir un ID d'Image).
- **Script** : `f2r_ui015_rewards.luau` (432 instances) et `f2r_ui015_rewards_pret.luau` ; à vide : 874 instances, `Enabled = false`.


## Repasse de tous les UI par le convertisseur : lot 1 (agent UI, 14/12)

Planches : `StealAShop-Art/Captures/2026-12-14_F2R_Repasse/` (`unlocked.png`, `ameliorations.png`, `boutique.png`, `day7_golden_rocket.png`). Scripts : `tools/clement/f2r_ui_unlocked.luau`, `f2r_ui_ameliorations.luau`, `f2r_ui_boutique.luau` et leurs `_pret.luau` (IDs de Decal posés par `f2r_pret.py`, qui traite maintenant 4 écrans). Écrans de test `UI_NextPurchase_F2R`, `UI_Upgrades_F2R`, `UI_RobuxShop_v2_F2R` (Enabled faux, ScreenInsets None) : ils ne remplacent pas les écrans du DEV. Le DEV n'a pas été relu (liste Studio trop lourde) : écarts maquette / DEV à vérifier par l'exécutant.

Instances (compte du convertisseur) : Unlocked 38, Améliorations 225, Boutique 496, Rewards 432 (le compte de classes du banc Luau, modificateurs UIStroke et UICorner compris, donne 875 pour le Rewards).
Pixels différents : Unlocked 9 à 10 % (contours, espacement du titre) ; Améliorations Defense 11 %, Attack 10 %, Money 7 % ; Boutique 11 % (Cash) et 19 % (Speed, flèches non tournées dans mon rendu).

Corrigé ou ajouté au convertisseur : contours ScaledSize du rendu (fraction de la largeur, comme Roblox) ; textes à plusieurs couleurs posés en RichText (valeurs « 60s -> 90s ») ; `f2r_prep.py` (Unlocked : bandeau seul ; Améliorations : noms BestLabel / ComingSoonLabel ; Boutique : Sparkle en étoile, GainArrow en cadres Shaft + 2 Head orange comme `ui023_boutique_v8_build.luau`, Price aplati en TextLabel, ImageStack > Cash_2 / Speed_2... > Img_1, Template caché + Preview_1..8 dans BoostsSection.Grid).

Écarts à connaître (dit sans corriger) :
- `UI_NextPurchase` n'est pas dans `Contract/UI.luau` (le bandeau est construit par `ui018_bandeau_achat.luau`) : à ajouter au contrat par Cantin si le code le lit.
- La maquette boutique v8.6 (`1033:5273`) ne contient que les 8 cartes Boost, pas la fenêtre ; la fenêtre v8.2 est faite de 492 vecteurs, non convertible. Cartes Cash x16 : 6 coffres en maquette, 3 dans le DEV (constat de la tâche UI-023, DEV non relu ici). Pas de carte Luck dans la v8.6.
- Améliorations : il n'existe pas de cadre 667 dans Figma ; le rendu 667 vient du cadre 844 mis à l'échelle.
- Mon rendu hors Studio ne tourne pas les pointes de flèche et ne dessine pas le RichText ; les deux sont posés dans les scripts.

Day 7 : Golden Rocket (`Exclusive_GoldenRocket`, Légendaire), ID d'Image 115511765475654 (AssetTypeId 1, utilisable tel quel), texte provisoire « $12.35B/s » (12 352 647 110 $/s, économie DEV table 2) : Cantin remplit la vraie valeur. Figma v24 `1110:4577`.

Images : liste des manquantes dans `StealAShop-Art/Icons/Manquantes_2026-12-14/A_AJOUTER_par_UI.md` ; ids.csv de l'autre agent lu (Liasse, Pile, CoffreBillets, CoffreMax posés dans Rewards, Boutique, Unlocked).

Écrans validés de la page Actuel (`673:371`) à repasser ensuite : Daily v22 `1094:4549`, Playtime v23 `1103:4549`, Unlocked v7.4 `1024:4589`, Améliorations v4 `953:4668`, Boutique v8.6 `1033:5273`, Odds v6.2 `1014:4549`, alerte de vol v3/v4 `949:5010`, Admin v7 `1047:4549` / annonces `884:4549`, tuto `893:4549` / `919:4549`, ruban d'événements `735:4549` / `759:4549`, Free Gift / Like v18c `1009:4549`, Index `673:1422` / `826:4549`, HUD réduit `882:4549`, barres de PV `963:4549` / `1012:4549`, BB_StoreReopen `1011:4549`.

À publier par Clément : les images de `A_AJOUTER_par_UI.md` (script de l'autre agent) ; commande déjà donnée pour les cinq images F2R : « pwsh -File tools\clement\publier_f2r_images.ps1 ».

Images trouvées sans publier (14/12, DEV non lisible car Studio en Play : lecture de Config/SkillTree et des scripts) : icône Robux, icône d'argent, Door HP, Door Repair, Adrenaline, Box Luck, Offline Time (IDs d'Image) et Bat Stun (Decal de ids.csv), posés dans `f2r_ui_boutique_pret.luau` et `f2r_ui_ameliorations_pret.luau`. Correspondance par le nom, à confirmer par l'exécutant en lecture du DEV. Restent absentes : Lock Time, Door Breaker, SNOW, MACHETE, Weld Surface, contour Robux, StarIcon (liste dans `A_AJOUTER_par_UI.md`). Quick Grab laissée vide.

### Boutique et fonds animés : retours de Clément sur le lot 1 (agent UI, 14/12)

**Chaussures (carte Speed).** La maquette (Figma v8.6 `1033:5273`) n'a qu'une seule image de chaussure (`3416a49c`, l'icône `UI_Icon_SpeedBoost`, ID d'Image 114903617420676) et la répète : 1 exemplaire au ×2, 2 au ×4, 3 au ×8, 8 au ×16. Clément veut 2, 4, 8 et « vraiment beaucoup ». Aucune image nouvelle n'est nécessaire, mais il manque **la disposition** de 2, 4, 8 et d'une grosse pile de chaussures, que je ne compose pas sans son accord. Il faut soit ses dispositions dans la maquette (Figma `1033:5273`, calque `ImageStack` de chaque carte Speed), soit son oui pour que je duplique la chaussure avec les tailles et inclinaisons de la pile actuelle. Même question pour les cartes Cash (liasse, tuile, coffre, pile de coffres : 1, 1, 1, 6 images aujourd'hui). Rien n'est changé dans `f2r_ui_boutique.luau`.

**Fonds animés, en attributs (posés dans les 4 scripts, par `anims.json`).**
- Les sunbursts (`Rays`) portent déjà `FigmaSpin = true` et `SpinSpeed = 18` (une tour en 20 s) : lus par `FramewispFx`, rien à coder.
- Les ronds du fond (`Pattern`, une image en tuiles) : **`UiAttrFx` ne sait pas les faire défiler** (il connaît Gleam, Idle, IconHover ; `Pattern` et `TileSize` n'y sont que des propriétés recopiées). Les 4 scripts posent donc `UIAnim = "Scroll"`, `UIAnimDirX = 1`, `UIAnimDirY = 1`, `UIAnimSpeed = 0.05` sur chaque `Pattern`. **Demande de code pour Cantin (texte de liaison)** : « Lire `UIAnim = "Scroll"` sur les ImageLabel en tuiles des écrans `UI_*`, dans `UiAttrFx`, derrière `Features.UiAttrFx`. Sens : `UIAnimDirX` et `UIAnimDirY` valent 1 (vers le bas à droite) ou -1 ; vitesse : `UIAnimSpeed` en **tuiles par seconde** (0,05 : une tuile en 20 s, donc lent) ; en continu. Boucle sans couture : à la mise en route, agrandir l'ImageLabel d'une tuile vers le haut et la gauche (Position = −TileSize × taille du parent, Size = 1 + TileSize), puis déplacer Position de 0 à +TileSize × taille du parent par cycle et recommencer à 0 : l'image se répète toutes les TileSize, le saut est invisible. Le parent coupe déjà (ClipsDescendants) sur les cartes. S'arrêter quand l'élément n'est pas affiché ou avec « animations réduites », comme Gleam, et remettre Position et Size de Clément. »

**Flèches jaunes du tuto** : image `FX_Tutorial_Arrow_B` (Decal 71395170386812, déjà publiée, PNG dans `StealAShop-Art/Publication/2026-12-10_Tuto_fleches/`) : rien à publier. Flèche rouge : `UI_Tuto_ArrowRed`, Image 101161860039872 (le Decal 108657823130433 ne charge pas dans un `ImageLabel`), rien à publier.

**Day 7 : Dragon Egg (14/12, remplace le Golden Rocket)** : `Z5_OeufDeDragon`, Légendaire, « $4.30B/s » provisoire (le code met la vraie valeur). Icône `ICON_Z5_OeufDeDragon` : ID d'Image 116843921147225 (AssetTypeId 1, groupe RoundStone Studio, lu dans `tools/clement/icons_v3_decals.luau`) ; le Decal publié est 112305202691214 (`icon_ids.csv`, ne charge pas dans un ImageLabel). PNG : `StealAShop-Art/Items/Icons_V3/ICON_Z5_OeufDeDragon.png`. Figma v24 `1110:4577` mis à jour (icône, « Dragon Egg », « $4.30B/s »), `f2r_ui015_rewards.luau` et `_pret` régénérés (432 instances, ID posé 2 fois). Planche : `Captures/2026-12-14_F2R_Repasse/day7_dragon_egg.png`.
