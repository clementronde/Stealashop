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


## Repasse : CLAIM refait, page Free Gift, contrôles automatiques (14/12, soir)

- **CLAIM** (retour de Clément : « pas dans le bon style ») : refait dans Figma avec la recette des boutons verts de la boutique v8.6 (« 19 ») et BUY des bandeaux Unlocked : rebord `#5b920e` avec contour `#0d0d14` de 6,5 % de la hauteur, face `#6eff03` → `#5dff00` à 87,6 % de la hauteur (ombre dessous, avec son contour), contour intérieur blanc, coins à 6 % de la hauteur, losanges à l'échelle de la boutique, texte centré sur la face (ombre non comptée), pas de soleil. Boutons touchés (20) : `DailyClaimButton` de Daily v22 `1094:4714`, Playtime v23 (`1110:4573`, `1094:4806`), Free Gift `1014:5418`, `1103:4947`, `1094:4932`, et les mêmes dans les cadres v19 844/667 et la maquette Free Gift. Planche avant/après : `StealAShop-Art/Captures/2026-12-14_F2R_Repasse/claim/planche_claim_avant_apres.png` (à côté de « 19 » et BUY, zoom x4).
- **GiftPage** n'est plus vide : Free Gift v19 (`1014:5352`) mise à l'échelle x1,1 dans la fenêtre 540 x 278 (`tools/clement/figma2roblox/f2r_gift_merge.py`, entrée `data/rewards844_v25.json`). Planche : `Captures/2026-12-14_F2R_Repasse/freegift.png`. Écarts à signaler sans corriger : le contrat attend en facultatif `LikeCard.Hint`, `LikedLabel`, `Check`, `GroupCard.JoinedLabel`, `ClaimedPill`, `ClaimFx`, que la maquette n'a pas (elle a `DoneVeil`, `DoneStamp`) ; le tampon DONE tourné et le dessin des boutons Roblox (vecteurs) ne sont pas rendus par mon rendu hors Studio.
- **Images à publier** (PNG exportés de Figma, jamais redessinés) : `GiftIcon` (`data/images/3cc833d5.png`), `howtolik.png` et `howtofav.png` (les dessins du bouton Roblox « like » et « favori », 192 x 192) ; ajoutés à `tools/clement/publier_f2r_images.ps1`. Commande pour Clément : "C:\Users\Charment\Documents\Stealashop\tools\clement\publier_f2r_images.ps1" (PowerShell, il demande la clé Open Cloud du groupe). Manque encore : le dessin de la carte groupe (`GroupCard.HowToShot`, `1014:5406`), non exporté. Puis relancer `python -I -X utf8 f2r_pret.py` pour poser les ID.
- **Contrôles automatiques** : `tools/clement/figma2roblox/f2r_checks.py`, appelé par `f2r_convert.py` (`--strict` pour échouer sur les alertes) ; README mis à jour. Le contrôle des noms du contrat ne lit que les chemins littéraux non facultatifs.

## Lot 2 : odds v6.2 (UI-025), 14/12 soir

- Source Figma : `1014:4550` (844, ×3 Luck, ZONE 3) et `1014:4672` (667, ZONE 6, 5 onglets, colonne qui défile). Prep : `f2r_prep.py odds` (noms du contrat `UI_ChanceDetails` : `Root`, `Title`, `Note`, `ZoneBar.PrevButton/NextButton/ZoneName`, `BoxTabs.Template.BoxName`, `Rarities.Template.RarityName/Now/After`, `Items.Template.ItemName/Now/After`, `Close`). Chaque liste = un `Template` caché + `Preview_n` (les lignes de la maquette). Scripts : `tools/clement/f2r_ui_odds.luau` (844) et `f2r_ui_odds_667.luau`, `_pret` pour le 844. Écarts hors Studio : 4,9 % (844) et 5,9 % (667), texte seulement et losanges (Overlay non rendu). Contrôles : 0 erreur, 0 nom du contrat absent.
- Écarts avec le contrat, signalés sans corriger : en-têtes de colonnes `NOW` / `AFTER` posés comme `ColNow` / `ColAfter` dans `Rarities` et `Items` (le contrat les attend dans `Root.Columns.Now/After/WhenActive`, facultatifs) ; pas de `WhenActive` ni de `Shelf` dans la maquette ; `TabSelected`, `ScrollTrack`, `ScrollThumb`, `TabsScrollTrack/Thumb` sont du décor hors contrat.
- Chevrons de la barre de zone : vecteurs dans Figma, exportés en PNG (`chevprev.png`, `chevnext.png`), ajoutés à `publier_f2r_images.ps1` avec `GroupIcon` (icône du groupe de la carte JOIN, `3a0d557c.png`).
- Free Gift : le 33 % venait de la fenêtre, plus grande dans Daily v22 (540 x 322) que dans Free Gift v19 (483 x 296) ; la page convertie telle quelle (`freegift_direct.png`) est à 4,8 %. `Rotation = -12` est bien posée sur les `DoneStamp`.

**Écart Figma à trancher par Clément (Récompenses)** : c'est le même écran avec trois pages (Daily, Playtime, Free Gift), mais la fenêtre du Free Gift v19 (`1014:5067`) mesure 483 x 296 alors que celles de Daily v22 et Playtime v23 mesurent 540 x 322. J'ai mis la page Free Gift à l'échelle x1,1 dans la fenêtre de 540 x 322 (`f2r_gift_merge.py`) ; il faudrait que la maquette du Free Gift reprenne la taille de la fenêtre du Daily.

### Lot 2 : alerte de vol (UI-021, Figma v3 `949:5112`, aucune v4 trouvée)
- Script `tools/clement/f2r_ui_alerte.luau` (+ `_pret`), écran `UI_TheftAlert_F2R`, `ScreenInsets = None`, 17 instances. Noms du contrat : `Banner`, `ThiefName`, `ItemName` (absent de la maquette), `Arrow`, `ItemChip`, `ItemIcon`, `ItemRate`. Fond de la maquette (sol, immeubles) retiré ; `HeistTimer` ("POLICE IN 9s") non converti ici (autre élément).
- Flèche (vecteur) exportée en PNG : `data/images/thfarrow.png`. `ItemIcon` : l'icône est posée par le code (l'image de la maquette n'est qu'un exemple, jamais publiée).
- Planche : `Captures/2026-12-14_F2R_Repasse/alerte.png` (7,0 % de pixels différents, surtout le texte).
- À publier par Clément : `"C:\Users\Charment\Documents\Stealashop\tools\clement\publier_f2r_images.ps1"` (ajoute UI_F2R_ThiefArrow), puis `python -I -X utf8 f2r_pret.py` depuis `figma2roblox/`.
- Écart : la maquette n'a pas de `ItemName` visible (le contrat le prévoit) ; `ThiefName` est facultatif côté contrat.

### Motif des boutons (croisillons des onglets, retour de Clément) : corrigé dans le convertisseur
- Cause : l'image du croisillon (`214bdeef`) fait 700 x 700 dans Figma mais son PNG exporté fait 128 x 128 ; le convertisseur mesurait la tuile sur le PNG (tuile = 8,8 px au lieu de 48 px), d'où le « damier ». En plus Figma pose le motif en fusion OVERLAY (lignes de la teinte du bouton), que Roblox n'a pas : lignes grises.
- Corrections (général, tous les écrans) : `data/image_orig_sizes.json` (tailles d'origine ; `figma_extract.js` relève maintenant `iw/ih`) lu par `f2r_plan.py` ; un motif en OVERLAY / MULTIPLY est teinté de la couleur du fond avec transparence 0,5 (`_tint_blended_image`). Le motif reste dans la face du bouton (Rectangle 3, 0,886 de la hauteur), sous le contour, pas sur l'ombre. Les Quilt des CLAIM, BUY et « 19 » (70 px, sans fusion) ne changent pas : leur taille d'origine était déjà celle du PNG.
- Contrôle ajouté à `f2r_checks.py` : alerte TUILE si la taille d'origine d'une image en tuiles est inconnue.
- Régénérés : Rewards (v25), Unlocked, Améliorations, Odds 844 et 667, puis `f2r_pret.py`. Odds : 4,1 % (844) et 5,0 % (667) de pixels différents. Planche `Captures/2026-12-14_F2R_Repasse/odds.png`.
- Les IDs publiés (GroupIcon, ChevronPrev, ChevronNext, et ThiefArrow) sont déjà dans `data/f2r_images_ids.csv` ; posés dans les `_pret`.

### UI_Feedback (boîte aux lettres, UI-020, Figma `760:4647` écrire / `760:4697` envoyé) : script prêt, à poser dans le DEV
- Script `tools/clement/f2r_ui_feedback.luau` (+ `_pret`), écran `UI_Feedback_F2R`, `ScreenInsets = None`, 42 instances. Planche `Captures/2026-12-14_F2R_Repasse/feedback.png` (4,3 % de pixels différents ; écarts voulus listés ci-dessous).
- Noms du contrat (tous présents) : `Window`, `Window.Title`, `Window.MessageBox` (TextBox : invite « Write your message here… » grisée, champ vide, `MultiLine`, taille de texte fixe 13 car un champ qui défile ne peut pas être en TextScaled), `Window.SendButton`, `Window.CloseButton`, `Window.CharCount` (« 0/300 », aligné à droite), `Window.Status` (« READY. », largeur de la maquette « envoyé » pour la réponse du serveur) ; en plus du contrat : `BugButton`, `IdeaButton` (la maquette les a ; le contrat de `src` ne les cite pas : à annoncer à Cantin). Calque `Dim` : sur IDEA (non sélectionné) visible, sur SEND caché (grisé quand le champ est vide).
- Écarts avec les règles / l'écran validé, à signaler à Clément : (1) bandeau bleu saturé (`#4fb0ff` vers `#1f78e0`, Luckiest Guy 30) au lieu du bandeau bleu clair des fenêtres validées (Odds, Index) : gardé tel que dans la maquette « top » ; (2) croix : la maquette la faisait à 1,0 du bandeau, remise à 0,72 et centrée (règle d'en-tête) ; (3) SEND refait avec la recette des verts validés (rebord `#5b920e`, contour `#0d0d14` 6,5 %, face 87,6 %, coins 6 %) comme CLAIM ; BUG et IDEA gardent l'ancien dessin (carreaux + rayons) car ce sont des sélecteurs : à valider ; (4) le motif des carreaux attend le choix de Clément (planche `odds_tiles_variantes.png`).
- Ajouté au convertisseur (général) : classe `TextBox` (invite, champ vide) ; masque Figma = groupe qui coupe (`ClipsDescendants` + coins du masque) et la forme du masque n'est plus dessinée (BUG apparaissait en aplat vert). Ce dernier changement touche tous les écrans : à contrôler au prochain regénéré (Daily, Gift).
- Tailles à mesurer dans le DEV par l'exécutant (fenêtre 620 x 268 sur 844 x 390 = 73 % x 69 %, boutons de 44 et 46 px de haut : ≥ 44 OK).
- Texte de liaison (pour Cantin) : « UI_Feedback : ScreenGui facultatif ; lit Window, Window.Title, Window.MessageBox (TextBox), Window.SendButton, Window.CloseButton, Window.CharCount, Window.Status ; en plus BugButton et IdeaButton (sélecteur BUG / IDEA, avec un calque Dim sur celui qui n'est pas choisi), SendButton a un calque Dim (caché) pour l'état grisé. Le champ est vide au départ, avec l'invite grisée. »

### Variantes du motif des onglets odds (retour de Clément : « on ne voit que ça »)
- Planche `Captures/2026-12-14_F2R_Repasse/odds_tiles_variantes.png` : A opacité /2, B carreaux /2, C les deux, à 844 (zoom x3 des onglets + écran entier). Rien d'autre n'est régénéré ; les variantes passent par `F2R_OVL_OP` et `F2R_OVL_TILE` (inactifs par défaut).
- Corrections après relecture du Chef (déjà dans la planche finale) : rayons de BUG/IDEA dans la case (masque = groupe qui coupe), BUG sélectionné en bleu clair à croisillons comme Figma. Couleurs des deux états (à citer à Cantin) : BUG sélectionné = bleu clair `#62b1e8` vers `#aadbff` (rebord `#366180`, contour jaune), IDEA non sélectionné = vert `#467b25` avec calque `Dim` `#0a0b10` à 50 %. Si le code change la couleur à la sélection, il échange ces deux états.
- Contrôle ajouté à `f2r_checks.py` : RAYONS (un Sunburst / Rays visible qui sort de sa case sans cadre qui coupe) ; testé en retirant le masque. « Couleur d'un bouton différente de Figma » : non mesurable dans le convertisseur (le plan vient des couleurs de Figma) ; elle se lit sur la colonne Écarts de la planche.

### Motif C des boutons (choix de Clément, 14/12) : appliqué
- Figma : plus de 2 000 rectangles à croisillons (hash `214bdeef`) de la page Actuel : opacité et `scalingFactor` divisés par 2 (marqueur `f2r_tool/patC`, aucun autre changement).
- Convertisseur : opacité Roblox = 0,5 x celle de Figma ; `f2r_patch_c.py` pour les anciennes extractions. Régénérés : Rewards, Unlocked, Améliorations (Defense), Odds 844 et 667, Feedback ; `f2r_pret.py` relancé. Concernés : onglets Odds, SEND/BUG/IDEA, CLAIM du Gift, BUY du Unlocked (selon écran), onglets Upgrades. Non concernés (Quilt 70 px) : CLAIM du Daily et du Playtime, « 19 » de la boutique.
- Masque Figma (général) : planches Unlocked, Améliorations, Daily et Odds revues, aucun changement visible ; moins d'instances (le calque masque n'est plus un cadre vide : Rewards 528 à 524, Unlocked 38 à 37, Améliorations 225 à 220, Odds 132 à 126).
- Onglets de la v6 de l'admin qui disparaissent avec la v7 (choix de Clément) : CODES, MODERATE, SWITCHES, SERVERS, WATCH, UPDATE (et la fiche PLAYERS). À signaler à Cantin.

### Admin v7 : coque + GIVE, et corrections de Clément du 14/12 (agent UI)

**Admin (coque + GIVE, 844)** : script `tools/clement/f2r_ui_admin.luau` (+ `_pret`), écran `UI_Admin_F2R`, planche `Captures/2026-12-14_F2R_Repasse/admin_give.png` (3,2 % de pixels différents). Noms : `Root`, `Header.CloseButton`, `Tabs`, `<X>Tab`, `GiveSection` (`KindRow` avec `ItemKindButton`… et `Selected`, `SearchRow.SearchBox` (TextBox) + `MutationButton`, `GiveRow.GiveButton`, `ChoiceList`).
- **Tous les items** (demande de Clément) : `ChoiceList` est un `ScrollingFrame` (défilement vertical, `AutomaticCanvasSize` Y, barre de 5 px visible, doigt sur téléphone), avec **un seul `Template` caché** (TextButton, enfants `Icon` et `Selected`) et un `UIGridLayout` (6 colonnes, 2 rangées entières dans la fenêtre, jamais de rangée coupée). Le script ne contient plus aucun `Preview_n` (`--drop-previews`). Le code remplit la grille en clonant `Template`, pour tous les types (ITEM, BOX, TRAIL…) et la recherche ; le tri se fait par `LayoutOrder`.
- Écarts au contrat (à annoncer à Cantin) : `TargetSection.TargetLabel`, `GiveSection.MutationTitle`, `DangerSection.ResetRow.ResetProfileButton` absents de v7. Le code bascule `Dim` et `Selected` ensemble sur les `*KindButton`. L'en-tête (Figma y = 49) recouvre la barre Roblox.

**Corrections** (convertisseur : `f2r_prep.py`, `f2r_plan.py`, `f2r_convert.py`, `f2r_render.py`) :
- Boutique : la flèche ×1 → ×2 est le PNG de Figma (`data/images/gainarrow.png`, clé `gainarro`), plus aucune forme dessinée. `f2r_ui_boutique.luau` régénéré. Planche `boutique_fleche.png`.
- Améliorations : texte des progressions en taille fixe, la même partout (RichText sans `TextScaled`), valeur d'arrivée en vert gardée (`<font color="#9aff09">`) ; ADRENALINE retirée de Figma (2 cartes, `953:4790` et `953:5367`) et du script ; l'aperçu dessine la couleur des balises. Planche `ameliorations.png`. Les autres onglets (ATTACK, MONEY) n'ont pas de carte de vitesse.
- Free Gift : tampon DONE centré en hauteur et en largeur ; rayons des boutons dans leur cadre (règle du masque) ; liseré intérieur LIKE / FAVORITE / JOIN à la recette validée (blanc 0,55 → 0, 3,5 % de la hauteur). Le tampon tourné n'est pas rendu par mon aperçu (à voir sur la capture du DEV). Planche `freegift.png`.
- Feedback : BUG rouge (rouge de l'en-tête admin, rebord à 0,55), IDEA bleu (le bleu qu'avait BUG), textes à 16 px, même recette. `BugButton` et `IdeaButton` ne sont pas au contrat : à annoncer à Cantin. Planche `feedback.png`.
- Onglets DEFENSE / ATTACK / MONEY : le liseré clair intérieur (`Rim`) est bien dans le script (4 `Rim`, Thickness 0,014, dégradé blanc 0,55 → 0) et dans mon rendu ; odds (1), admin (1) aussi. Si la capture du DEV ne le montre pas, c'est le rendu Studio de l'`UIStroke` Inner d'un cadre transparent : à vérifier par l'exécutant.
- `REGLES_CLEMENT.md` : règles 13 à 17 (jamais de flèche dessinée, même taille des progressions, tampon centré, liseré recette, grille avec un seul `Template`).

**À publier par Clément** (images ajoutées : flèche de la boutique, 4 icônes d'onglets admin) :
`"C:\Users\Charment\Documents\Stealashop\tools\clement\publier_f2r_images.ps1"`
puis, depuis `tools\clement\figma2roblox` : `python -I -X utf8 f2r_pret.py`.
Scripts à reposer par l'exécutant : `f2r_ui_boutique`, `f2r_ui_ameliorations`, `f2r_ui015_rewards`, `f2r_ui_feedback`, `f2r_ui_admin` (versions `_pret`).

### Free Gift : liseré et tampon, images sans ID (agent UI, 14/12)

- Liseré blanc intérieur de CLAIM, LIKE, FAVORITE, JOIN (et SEND, BUG, IDEA de Feedback) : copié de la construction des onglets et du « 19 » de la boutique (cadre `Rim` au-dessus de la face, contour intérieur blanc 0,55 → 0, 3,5 % de la hauteur), au lieu d'un contour sur la face. Règle 18 de `REGLES_CLEMENT.md`. Dans Figma, ces boutons avaient le contour sur la face : la maquette n'est pas modifiée, le convertisseur applique la construction (`f2r_prep.rim_recipe`).
- Tampon DONE : mon rendu mesurait l'encre 4 px trop haute (capitales de Luckiest Guy). La boîte descend de 0,11 × la hauteur du rectangle ; encre centrée au pixel près. Règle 19. Mon aperçu dessine maintenant la `Rotation` (-12°).
- Planches : `freegift_844_entier.png` (cadre Figma v19 entier, 844 × 390) et `freegift_zoom3.png` (zoom ×3 sur les boutons et les tampons).
- Images sans ID : Studs `3f94caf2` = image déjà dans le DEV (`rbxassetid://3014551673`, `BB_Rarest.Plaque.Studs`), ID mis dans `f2r_images_ids.csv`, pas republié. Images posées par le code (icônes d'objets, IconImage, ItemIcon, GroupIcon caché) : `f55de05d`, `caf49ce0`, `c8fd38a1`, `0fa512ff`, `dc7e10ea`, `0fe147dc`, `323fda63`, `60e1a963`, `646697a2`, `c14cdc9d`, `d7e4bc5b`, `e7d953d8` retirées des scripts (ImageLabel vides). À publier : `db9e951b` (contour Robux, boutique), `42d764a9` (étoile, onglet ATTACK), `cc407469` (cadenas, carte LOCK TIME), ajoutées à `publier_f2r_images.ps1` sous `UI_F2R_RobuxOutline`, `UI_F2R_StarIcon`, `UI_F2R_LockIcon`. Commande : `"C:\Users\Charment\Documents\Stealashop\tools\clement\publier_f2r_images.ps1"`, puis `python -I -X utf8 f2r_pret.py` depuis `tools\clement\figma2roblox`.

### Alerte de vol B (UI-021 v5, Figma 1143:4549) : convertie (agent UI, 14/12)

Script `tools/clement/f2r_ui_alerte.luau` (+ `_pret`), écran `UI_TheftAlert_F2R`, 27 instances ; planche `Captures/2026-12-14_F2R_Repasse/alerte_B.png` (7,0 % de pixels différents, le reste vient du texte, du décor de la maquette et de l'icône de l'objet). Remplace l'alerte v3.
- Noms du contrat : `Banner`, `ThiefName`, `Arrow` (ImageLabel), `ItemChip`, `ItemIcon` (ImageLabel vide, posé par le code), `ItemRate`, `Hint` (Frame) + `HintLabel` (TextLabel). Autres : `Window`, `Header`, `Title`, `ArrowCard`.
- La flèche est le PNG de Figma déjà publié (`UI_F2R_ThiefArrow`, 101177698704435) : il contient déjà l'inclinaison de -35° ; l'ImageLabel est posé sans rotation (32,67 × 36,67 px, position mesurée dans la capture Figma). Rien de nouveau à publier.
- Les images des cartes (Pattern, Rays) sont celles du Daily, déjà publiées. Pas de fond sombre ni de voile : la fenêtre est dessinée dans le bandeau.
- Rien à publier ; `f2r_pret.py` pose tous les ID.

### Admin v7, onglet TITLES (1078:4597), 844 (agent UI, 14/12)

Script `tools/clement/f2r_ui_admin.luau` (+ `_pret`) : coque + `GiveSection` visible + `TitlesSection` cachée (le code allume la section de l'onglet choisi), 222 instances. Planche `Captures/2026-12-14_F2R_Repasse/admin_titles.png` (fenêtre entière, 3,0 % de pixels différents ; les écarts sont des liserés de texte et les têtes d'avatar, posées par le code). Fonctions : `f2r_prep.admin_titles` (une section) et `admin_merge` (ajoute la section au panneau fusionné `data/rep_admin_all.json`).
- Noms pour Cantin (UI-019) : `TitlesSection` > `SectionTitle`, `TitleRow` (`TitleOwnerButton`, `TitleOgButton`, `TitleTesterButton`, `TitleVipButton`, chacun avec son anneau doré `Selected`, visible sur OG dans la maquette), `TitleActionRow` (`GiveTitleButton`, `RemoveTitleButton`), `WeeklyList` (ScrollingFrame, grille de 3 colonnes, `AutomaticCanvasSize` Y, un seul `Template` caché : `Icon`, `EntryName`, `Avatar`, `HolderLabel`, `ValueLabel`, `AwardButton`). Pas de `Preview_n` dans le script. Les icônes (vitesse, argent, vigile) et l'avatar sont posés par le code.
- Le doré de OG, dessiné sur la face dans Figma, est devenu l'anneau `Selected` : chaque bouton a le même contour noir de 2,4 px.

### Admin v7, onglet TELEPORT (1077:5376), 844 (agent UI, 14/12)

`f2r_ui_admin.luau` (+ `_pret`) : coque + GIVE (visible) + TITLES + TELEPORT (cachées), 229 instances. Planche `Captures/2026-12-14_F2R_Repasse/admin_teleport.png` (fenêtre entière, 1,6 % de pixels différents). Fonction `f2r_prep.admin_teleport`.
- Noms (contrat `TeleportSection.ZoneList` + UI-019) : `TeleportSection` > `SectionTitle`, `ZoneList` (ScrollingFrame, grille de 4 colonnes, `AutomaticCanvasSize` Y, un seul `Template` caché : `Icon`, `EntryName`, anneau `Selected`). Pas de `Preview_n` dans le script. Le Template est la carte ZONE 1 (rose) : la couleur de chaque carte (SAFE ZONE bleu, ZONE 1 rose, 2 vert, 3 violet, 4 orange, 5 turquoise, 6 bleu) et l'icône de SAFE ZONE (panier) sont à poser par le code, selon la maquette.
- Image à publier : `7897f314` (icône de zone, flèches vertes) sous `UI_F2R_ZoneIcon`, ajoutée à `publier_f2r_images.ps1`. Commande : `"C:\Users\Charment\Documents\Stealashop\tools\clement\publier_f2r_images.ps1"`, puis `python -I -X utf8 f2r_pret.py` depuis `tools\clement\figma2roblox`.

### Admin v7, onglet POLLS (1077:6117) - 14/12
- `f2r_prep.admin_polls`, fusion `PollsSection` dans `rep_admin_all.json`, script `tools/clement/f2r_ui_admin.luau` (266 instances, test stub sans erreur). Planche `Captures/2026-12-14_F2R_Repasse/admin_polls.png` (2,3 % de pixels differents).
- Noms : `PollQuestionBox` (TextBox), `AnswerBox1Row..4Row` (chacune `AnswerBoxN` TextBox + `Letter`/`LetterLabel`), `PollDurationList` (grille 3 colonnes, un seul `Template` cache avec `Selected`), `LaunchPollButton`, `SectionTitle`.
- Absents de la maquette v7 : `PollResultList`, `EndPollButton`, `PollStatus` (a signaler a Cantin ; ils existent dans le DEV).
- A publier (une fois en fin d'admin) : `UI_F2R_AdminTabPolls` (`b22fe5a4`) et `UI_F2R_ZoneIcon` (`7897f314`), deja dans `publier_f2r_images.ps1`.

### Admin v7, onglet STATS (1078:5446) - 14/12
- `f2r_prep.admin_stats`, fusion dans `rep_admin_all.json`, script `tools/clement/f2r_ui_admin.luau` (356 instances, test stub sans erreur). Planche `Captures/2026-12-14_F2R_Repasse/admin_stats.png` (2,7 % de pixels differents).
- Deux sections, comme le contrat : `StatsSection` (`SectionTitle`, `CashRow` : `CashBox` TextBox + `GiveCashButton`, `SpeedRow` : `SpeedBox` + `GiveSpeedButton`) et `BaseSection` (`SectionTitle`, `TreadmillRow`, `ShopLevelRow`, `RayonsRow` : `EntryName`, `…MinusButton`, `…LevelLabel` (TextLabel), `…PlusButton`, `RangeHint`).
- Ecart de noms a signaler a Cantin : Figma dit `CashGiveButton` / `SpeedGiveButton`, le contrat et le DEV lisent `GiveCashButton` / `GiveSpeedButton` ; j'ai pris ceux du contrat. Nouveaux textes sans contrat : `StatName`, `NowLabel`, `RangeHint`.
- A publier : `UI_F2R_StatSpeed` (`646697a2`, icone chaussure) ajoute a `publier_f2r_images.ps1`. L'icone CASH (`6798aa54`) a deja un ID.

### Admin v7, onglet ABUSE (1080:4605 boosts + 1080:5449 evenements) - 14/12
- `f2r_prep.admin_abuse`, fusion dans `rep_admin_all.json`, script `tools/clement/f2r_ui_admin.luau` (407 instances, test stub sans erreur). Planche `Captures/2026-12-14_F2R_Repasse/admin_abuse.png` : vue du haut 2,9 %, vue defilee (evenements) 2,6 %.
- Un seul volet qui defile, comme la maquette : `AdminAbuseSection` > `AbuseList` (ScrollingFrame) = `BoostsTitle`, `BoostList` (grille 2 colonnes, un `Template` cache : `RowIcon`, `EntryName`, `ThemeLabel`, `RowFactorBox`, `RowMinutesBox`, `Selected`), `EventsTitle`, `EventList` (grille 2 colonnes, un `Template` cache : `RowIcon`, `EntryName`, `StateLabel`, `EventAction` > `ActionLabel`, `Selected`). Fixes sous le volet : `ScopeThisButton`, `ScopeAllButton`, `LaunchEventButton`.
- Pour Cantin : `EventsTitle` est a 205 px dans le volet (sous le bas visible), donc rien d'une carte n'est coupe au defilement 0 ; les listes sont a la taille de 6 boosts et 2 rangees d'evenements, `EventList` doit grandir avec le nombre d'evenements. Le bouton GO/ON/STOP s'appelle `EventAction` (pas `…Button`, car il est dans une carte deja cliquable). Etat actif d'une ligne de boost (fond vert, contour jaune) : a poser par le code sur le `Template` cloné ; la maquette montre LUCK et CASH actifs. `ThemeLabel` absent des lignes sans theme.
- A publier : icones de rail `UI_F2R_AdminTabMail` (`73ef0b2c`), `UI_F2R_AdminTabLog` (`d0bcf3a1`), `UI_F2R_AdminTabAbuse` (`a02ba686`), ajoutees a `publier_f2r_images.ps1`. Les icones de lignes (trefle, chaussure, boule disco, lune...) sont posees par le code.

### Admin v7, onglet LOG (1077:9535) - 14/12
- `f2r_prep.admin_log`, fusion dans `rep_admin_all.json`, script `tools/clement/f2r_ui_admin.luau` (456 instances, test stub sans erreur). Planche `Captures/2026-12-14_F2R_Repasse/admin_log.png` (3,4 % de pixels differents).
- Noms (contrat deja en place) : `LogSection` > `SectionTitle`, `FilterAll`, `FilterMe`, `FilterBans`, `FilterEvents` (TextButton), `DateLabel`, `LogList` (ScrollingFrame, grille 1 colonne, un `Template` cache : `Time`, `Who`, `Action`, `Server`), `LogHeader` (`HeaderTime`, `HeaderWho`, `HeaderAction`, `HeaderServer`, fixes). `LogList` a une marge haute de 26 px (UIPadding) pour que les lignes passent sous les en-tetes.
- Convertisseur : nouvelle cle `pad` (UIPadding a la main) lue par `f2r_plan` ; sans effet sur les autres ecrans.
- Aucune image a publier de plus (l'icone de rail LOG est deja dans le script de publication).

### Admin v7, onglet MAIL (1077:10372) et rail complet - 14/12
- MAIL : `f2r_prep.admin_mail`, planche `Captures/2026-12-14_F2R_Repasse/admin_mail.png` (3,5 %). `MailSection` > `SectionTitle`, `DayList` (grille 4 colonnes, un `Template` cadre qui porte un `DayButton`), `CountLabel`, `MailList` (ScrollingFrame, grille 1 colonne, un `Template` : `Avatar` (ImageLabel vide, tete posee par le code), `SenderName`, `When`, `MessageText`).
- Rail : `f2r_prep.admin_rail`, planche `admin_rail.png` (haut 3,8 %, defile jusqu'a ABUSE 3,6 % ; les icones d'objets et de lignes ne sont pas dessinees, elles sont posees par le code). `Tabs` (ScrollingFrame) = `PlayersTab`, `GiveTab`, `TitlesTab`, `TeleportTab`, `AnnounceTab`, `PollsTab`, `MailTab`, `LogTab`, `StatsTab`, `AbuseTab` (10 onglets, 46 px, pas 55,2). La piste et la poignee dessinees (`RailTrack`, `RailThumb`) sont retirees : la barre native de Roblox les remplace.
- Script final : `tools/clement/f2r_ui_admin.luau` (521 instances, test stub sans erreur), version `_pret` regeneree.
- Hors contrat / manquants a signaler a Cantin : `TargetSection.TargetLabel`, `GiveSection.MutationTitle`, `DangerSection.ResetRow.ResetProfileButton` (absents de la v7) ; `CashGiveButton`/`SpeedGiveButton` de Figma lus `GiveCashButton`/`GiveSpeedButton` ; `EventAction` ; `StatName`, `NowLabel`, `RangeHint`, `LogHeader`.
- **A publier par Clement (une seule fois, fin de l'admin)** : 6 images, toutes dans `publier_f2r_images.ps1` : `UI_F2R_ZoneIcon` (`7897f314`), `UI_F2R_AdminTabPolls` (`b22fe5a4`), `UI_F2R_StatSpeed` (`646697a2`), `UI_F2R_AdminTabMail` (`73ef0b2c`), `UI_F2R_AdminTabLog` (`d0bcf3a1`), `UI_F2R_AdminTabAbuse` (`a02ba686`). Commande : `"C:\Users\Charment\Documents\Stealashop\tools\clement\publier_f2r_images.ps1"`, puis, depuis `tools\clement\figma2roblox`, `python -I -X utf8 f2r_pret.py` pour regenerer `f2r_ui_admin_pret.luau` (l'exécutant devra peut-être passer de l'ID de Decal a l'ID d'Image par `LoadAsset`).

### Reconversion avec l'onglet « Moyen » : odds v6.2 (1014:4550 et 1014:4672) - 14/12
- Le Figma dessine l'etat enfonce avec des calques ordinaires (face descendue de 5 px, `Rectangle 1` sans rebord, face x 0,82, `InnerTop` et `InnerSides` en degrades a transparence) : le convertisseur les rend tels quels en Frame + UIGradient, sans changement de code. `TabSelected` (cadre jaune) n'existe plus dans la maquette, donc plus dans le script.
- Scripts regeneres : `tools/clement/f2r_ui_odds.luau` (844, 127 instances) et `f2r_ui_odds_667.luau` (147 instances), tests stub et controles : 0 erreur. Planches `Captures/2026-12-14_F2R_Repasse/odds_moyen.png` (4,0 %), `odds_moyen_zoom3.png` (zoom x3 des onglets) et `odds_moyen_667.png` (5,0 %).
- Images : rien de nouveau ; reste `caf49ce0` (icone de l'onglet, posee par le code).

### Reconversion avec l'onglet « Moyen » : ameliorations (953:4669 Defense, section 953:4668) - 14/12
- Figma `953:4669` re-extrait (onglet DEFENSE enfonce, plus de cadre jaune) ; `953:4668` est la section v4 (3 onglets x telephone/PC) et `969:4549` la planche avant/apres de la meme v4 : meme ecran, pas de script a part. Seul Defense est converti (les onglets ATTACK et MONEY n'ont pas de script, comme avant).
- Script regenere : `tools/clement/f2r_ui_ameliorations.luau` (188 instances, controles 0 erreur) et sa version `_pret` (`f2r_pret.py` : plus aucune image sans ID). Planches `ameliorations_moyen.png` (2,8 %) et `ameliorations_moyen_zoom3.png` (4,2 %, onglets). Rien a publier.

### Ameliorations : pages ATTACK et MONEY (953:4889, 953:5084) - 14/12
- Le contrat (`UI.luau`, UPG-001 L-801) ne connait **pas** de `DefenseSection` / `AttackSection` / `MoneySection` : une seule liste `Window.List` (un `Template`), que le code filtre par onglet (`Tabs.DefenseTab` / `AttackTab` / `MoneyTab`, `Category` de `Config/SkillTree`). Les trois pages de Figma ont la meme structure ; elles ne different que par les lignes dessinees (Figma seulement) et trois elements que le Template/la liste n'avait pas encore.
- Ajoutes au script `tools/clement/f2r_ui_ameliorations.luau` (357 instances, controles 0 erreur) : dans `Template`, `BestTag` > `BestLabel` (contrat) et `ProposalTag` > `ProposalLabel` (hors contrat, pastille PROPOSAL des lignes de ATTACK) ; dans `List`, `ComingSoon` > `ComingSoonLabel` (contrat) ; tous caches. `AttackPreview` et `MoneyPreview` (caches, dans `List`) portent les lignes dessinees des deux autres pages (Door Breaker, Bat Stun, Quick Grab ; Box Luck, Offline Time) pour comparer chaque page en les allumant a la main.
- Planches : `ameliorations_atk.png` (3,4 %) et `ameliorations_mon.png` (2,9 %), avec l'onglet de la page enfonce (barre d'onglets de chaque maquette).
- Ecarts a savoir : le cadre `ComingSoon` est en pointilles dans Figma, Roblox n'a pas de contour pointille (trait plein) ; seul `DefenseTab` porte `InnerTop` / `InnerSides` dans le script, le code devra donner l'etat enfonce a l'onglet choisi (a decider avec Cantin) ; `TabAlert` (pastille « ! ») est dessine sur DEFENSE dans les pages ATTACK et MONEY.
- A publier en plus (dans `publier_f2r_images.ps1`) : `UI_F2R_SkillDoorBreaker` (`91dd6f22`) et `UI_F2R_SkillQuickGrab` (`026e03ab`), icones des lignes de ATTACK, absentes du DEV.

### Onglets a deux etats (`Relief` + `Pressed`) : regle du convertisseur et bascule pour Cantin - 14/12
- **Regle** : `f2r_prep.py two_states <json> <Conteneur>` (fonction `two_states_tab`), appelee apres la preparation de chaque ecran sur le conteneur des onglets (odds : `BoxTabs` ; ameliorations : `Tabs` ; admin, feedback, index : a leur tour). Chaque onglet recoit deux cadres de sa taille, `Relief` (face, rebord bas, motif) et `Pressed` (contour noir de la face seule, face x 0,82, liseré melange 55 % vers `#1A335C` / 44 % vers `#386190`, `InnerTop`, `InnerSides`), un seul visible : celui de l'etat choisi par defaut dans Figma. Le texte et l'icone (`Label`, `TabIcon`) restent au niveau de l'onglet, au contrat. L'etat que Figma ne dessine pas est calcule par les valeurs exactes de REGLES_CLEMENT.md n° 11 (relief de l'onglet choisi : retour inverse, a 1 / 255 pres). Regeneres : `f2r_ui_odds.luau` (844), `f2r_ui_odds_667.luau`, `f2r_ui_ameliorations.luau` (+ `_pret`). Planches de bascule (test) : `odds_bascule_test.png`, `ameliorations_bascule_test.png` ; planches normales inchangees (odds 4,7 % en zoom, ameliorations 4,2 %).
- **Bascule exacte, pour Cantin** (onglet `Tab`, etat Relief -> Pressed ; l'inverse pour revenir) :
  1. `Tab.Relief.Visible = false` ; `Tab.Pressed.Visible = true`.
  2. Rebord bas : rien a faire, il vit dans `Relief` (le contour noir de `Pressed` entoure la face seule, sans rebord).
  3. Decalage de la face : deja dans `Pressed` (la face y est descendue du rebord, 5/44 de la hauteur d'un onglet de 44 px, 5,8/46,1 pour les ameliorations) ; il reste a descendre le texte et l'icone du meme decalage : `Tab.Label.Position = UDim2.new(P.X.Scale, P.X.Offset, P.Y.Scale + s, P.Y.Offset)` avec `s` = `Tab.Pressed:FindFirstChildWhichIsA("GuiObject").Position.Y.Scale` (la premiere couche de `Pressed`, le contour, est posee a `s`). Idem pour `Tab.TabIcon` s'il existe ; au retour, soustraire `s`.
  4. Rien d'autre : plus de cadre jaune `Selected` a allumer (il reste cache), `TabAlert` et `Shade` ne changent pas.
- Hors contrat : `Relief`, `Pressed`, `InnerTop`, `InnerSides` sont des noms nouveaux a annoncer dans la liaison.

### Admin en « Enfoncé Moyen » (14/12) : rail, sous-onglets et boutons de choix

Script `tools/clement/f2r_ui_admin.luau` (+ `_pret`), 777 instances, test stub sans erreur, aucune image à publier de plus. Reconstruction rejouable : `tools/clement/figma2roblox/admin_rebuild.sh` puis `f2r_convert.py ... --drop-previews`. Planche : `Captures/2026-12-14_F2R_Repasse/admin_moyen_choix.png` (4,1 % GIVE, 8,5 % LOG, 9,6 % ABUSE : l'écart vient du jaune de la maquette Figma, qui n'est pas encore aligné). Le jaune « choisi » n'existe plus nulle part dans le script.

**Ce qui a deux états (`Relief` + `Pressed`)** :
- rail `Tabs` : 10 onglets, `GiveTab` enfoncé par défaut ;
- puces de GIVE (`ItemKindButton` ... `MegaKindButton`), `ItemKindButton` enfoncée ;
- titres `TitleOwnerButton|OgButton|TesterButton|VipButton` (OG enfoncé) ;
- `PollDurationList.Template` (la durée choisie) ;
- `FilterAll|FilterMe|FilterBans|FilterEvents` (ALL enfoncé) ;
- `ScopeThisButton`, `ScopeAllButton` (THIS SERVER enfoncé) ;
- `DayList.Template.DayButton` ;
- `BoostList.Template` (ligne d'ABUSE) : au repos fond sombre ; actif = fond vert gardé + enfoncé.

**Bascule pour Cantin, par bouton de choix** (même règle que les onglets) :
1. choisi : `Relief.Visible = false`, `Pressed.Visible = true` ; sinon l'inverse.
2. `Selected` jaune : toujours caché, ne plus l'allumer.
3. `Dim` (voile gris des puces non choisies) : visible seulement au repos, caché quand le bouton est choisi.
4. Boutons à rebord (puces, durées, filtres, THIS/ALL SERVER, jours) : `Label` descend de `s` = `Position.Y.Scale` de la première couche de `Pressed` quand le bouton est enfoncé.
5. Cartes sans rebord (titres, lignes d'ABUSE) : pas de décalage ; `Relief` et `Pressed` portent le fond et le contour ; ligne active = `Pressed` avec le fond vert ; ligne inactive = `Relief` sombre. Le texte ne bouge pas.
6. Noms nouveaux à annoncer dans la liaison : `Relief`, `Pressed`, `InnerTop`, `InnerSides`.

**À signaler** : les tuiles d'objets du catalogue GIVE (`ChoiceList`) gardent leur cadre jaune (DONUT), Clément ne les a pas citées : à confirmer. Dans la planche, le rail montre GIVE enfoncé sur chaque section (rendu fixe : le code enfonce l'onglet de la section ouverte). Figma garde encore le jaune sur OG, 1 MIN, ALL, THIS SERVER et les lignes actives, l'agent Figma l'alignera ; la règle n° 11 fait foi.

**Ajout (14/12, demande du Chef)** : les tuiles d'objets du catalogue GIVE (`ChoiceList.Template`) ont aussi `Relief` + `Pressed`, `Selected` jaune caché (script `f2r_ui_admin.luau` : 781 instances, test stub sans erreur ; planche `Captures/2026-12-14_F2R_Repasse/admin_give_tuiles.png`, 4,8 %). Pour Cantin : la couleur de rareté se pose sur `Relief` ET sur `Pressed` (dans `Pressed`, la couleur de rareté ×0,82) ; la tuile choisie montre `Pressed`, les autres `Relief`. Pas de décalage de texte (pas de rebord).

### Feedback en « Enfoncé Moyen » (14/12)
Script `tools/clement/f2r_ui_feedback.luau` régénéré (63 instances, test stub sans erreur, aucune image à publier). Planche `Captures/2026-12-14_F2R_Repasse/feedback_moyen.png` (6,6 % : la maquette Figma garde BUG bleu et IDEA vert, le script a BUG rouge et IDEA bleu, choix du 14/12 déjà noté plus haut). Commande : `f2r_prep.py feedback ...` puis `f2r_prep.py feedback_states data/rep_feedback.json`.
- `BugButton` et `IdeaButton` portent `Relief` + `Pressed` ; BUG enfoncé par défaut, IDEA au repos avec son `Dim` visible.
- Bascule pour Cantin (même règle que les onglets) : choisi = `Relief.Visible = false`, `Pressed.Visible = true`, `Label` descend de `s` (= `Position.Y.Scale` de la première couche de `Pressed`) ; l'autre bouton inverse ; `Dim` visible seulement sur le bouton non choisi. Le liseré blanc `Rim` vit dans `Relief` (absent de l'enfoncé).
- `SendButton` n'est pas un bouton de choix : il garde son `Dim` « grisé quand rien n'est écrit », sans deux états.

### Règle « les non choisis ne sont pas grisés » (14/12, Clément)
Appliquée dans le convertisseur (`two_states_tab` cache `Dim` ; `f2r_prep.py dim_off` pour les écrans déjà préparés) et ajoutée à `REGLES_CLEMENT.md`.
- **Admin** et **Feedback** régénérés (`f2r_ui_admin.luau` 777 instances, `f2r_ui_feedback.luau` 63 instances, tests stub sans erreur). Puces de GIVE, filtres du LOG, durées, THIS/ALL SERVER, jours du MAIL et IDEA : en relief, couleur normale, sans voile. Planche `admin_moyen_choix.png`, `feedback_moyen.png`.
- **Odds** et **Améliorations** : rien à régénérer. Leurs onglets non choisis ont déjà la même couleur que le choisi (aucun `Dim`) et `Shade` est un cadre sans fond. Scripts inchangés.
- **Pour Cantin** : `Dim` reste caché, ne plus l'allumer pour marquer un bouton non choisi (seulement pour un bouton désactivé). Dans la bascule des boutons de choix, retirer la ligne sur `Dim`.

### Contraintes Figma (14/12) : faites dans le convertisseur
Les trois changements de `UI-016.md` (« Placement sur PC ») sont posés : `figma_extract.js` (`ser` lit `ch` / `cv`), `f2r_plan.convert` (`cons` sur les enfants directs de l'écran, ombres et cadres remontés compris), `f2r_convert.spec` (`AnchorPoint` + `Position` en Scale + Offset). Mode d'emploi dans `README.md` (extraction sans écrire dans Figma, l'extracteur stocké dans le fichier n'est pas modifié).
- **Essai** : `Window` du Feedback forcé en `MAX` / `CENTER` donne `Position = UDim2.new(1,-112,0.579487,0)`, `AnchorPoint = (1,0.5)` : à 844 pareil qu'avant, à 1920 collé à droite. Test stub sans erreur.
- **Non-régression** : admin, feedback et odds régénérés = texte identique (seuls les noms de fichier dans les commentaires diffèrent). Les anciens JSON n'ont pas de `ch` / `cv` : aucun écran converti ne bouge.
- **Limite** : ça ne règle que les enfants directs de l'écran ; la pastille d'événements garde besoin de deux jeux de valeurs (téléphone / PC), voir la section plus haut. Pour que ça serve, l'agent Figma doit poser les contraintes (droite, bas, centre) dans les maquettes ; aujourd'hui tout est `MIN`.

### Admin v7 finale : Figma aligné, conversion à jour, planches (14/12, agent UI)
- Figma `1047:4549` : plus de jaune de sélection ni de voile `Dim` ; choix en « enfoncé Moyen » (puces, tuiles, titres, durées, filtres, jours, THIS SERVER, lignes d'ABUSE) ; liseré blanc interne ajouté aux 4 boutons de titre (12 instances).
- `f2r_prep.py` : le relief n'a jamais les rayons (`Group 1` caché), l'enfoncé les garde (`RAYS_ON_PRESSED`, option `--rays` de `two_states`) ; liseré `Rim` dans `Relief` et `Pressed` des boutons de titre. `admin_rebuild.sh` rejoué, `f2r_ui_admin.luau` + `_pret` régénérés (test stub sans erreur ; `f2r_pret.py` a aussi réécrit les autres `_pret`, contenu identique).
- Planches : `Captures/2026-12-14_F2R_Repasse/admin_v7_final_<onglet>.png` (Figma / rendu / écarts + zoom ×3 des éléments enfoncés) et `admin_v7_final_planche.jpg`. Écarts 1,9 à 3,9 % (icônes d'objets et de rail posées par le code, texte). Exports Figma dans `figma_v7_final/`. L'export JSON n'a pas été refait : le préparateur calcule les états depuis l'ancienne extraction, le rendu est comparé à la maquette neuve.
- **Pas fait** : rail en couleurs, GIVE avec tout le catalogue et ses vraies icônes (86 PNG de 19 Mo : impossible à poser dans Figma par l'outil, 50 000 caractères par appel), en-tête et boutons de Feedback, planches `ameliorations_v2_*` / `odds_v2_*`, liseré sur les cartes (tuiles, lignes).

## Admin v7 : rail en couleurs et GIVE avec vraies icônes (14/12, suite)
- Rail : 7 couleurs validées en rotation (PLAYERS bleu, GIVE rose, TITLES jaune, TELEPORT cyan, ANNOUNCE violet, POLLS vert, MAIL rouge, LOG bleu, STATS rose, ABUSE jaune), liseré blanc intérieur teinte → blanc 0,75 ; onglet choisi enfoncé « Moyen » dans sa couleur. Figma 1047:4549 (170 onglets) et `admin_rail_colors` dans `f2r_prep.py` (appelé par `admin_rebuild.sh`).
- GIVE : 12 vraies icônes réduites à 128 px (dossier scratch, hors dépôt), noms de Config/Items, couleur par rareté (tuiles existantes), barre de défilement (clone de RailTrack/RailThumb). Template : `ItemIcon`, `ItemName` (renommés dans `admin_give`).
- Planche : `StealAShop-Art/Captures/2026-12-14_F2R_Repasse/admin_v7_final_planche.jpg`.
- Reste : durées des events (ABUSE), Feedback v2, liseré des onglets améliorations / odds.

### Boutique v9 : conversion Figma vers Roblox (14/12, agent UI) - READY_FOR_REVIEW
- **Maquette** : Figma `1168:4549` (validée). Retouches faites dans Figma à la demande de Clément : sous-titre de la caisse devenu « EXCLUSIVE ITEMS ONLY » (10 copies, centré sous le titre) ; bouton ODDS ferré à droite (même marge que les boutons du bas, 13,8 px sur 714).
- **Scripts rejouables** (LAB, en Edit, sauvegarde `ServerStorage/MapBackups/2026-12-14_UI_F2R_Boutique`) : `tools/clement/f2r_ui_boutique_v9.luau` (avec les cartes d'aperçu `Preview_n`, pour mesurer) et `f2r_ui_boutique_v9_code.luau` (sans aperçus : seulement les `Template` cachés, pour Cantin). Jumeaux `_pret` faits par `f2r_pret.py` (8 IDs posés ; 22 images restent sans ID tant que Clément n'a pas publié). Test au stub : 0 erreur (3694 et 1653 instances). Convertisseur : 0 erreur, 32 alertes (images sans ID, plus le contrôle de contrat qui ne sait pas lire la liste du contrat de cet écran).
- **Préparateur** : `figma2roblox/f2r_prep_boutique.py` (nouveau ; `f2r_prep.py` non touché). Il retire les états grisés de la maquette : voile `Locked` des cartes Server Luck ×4 et ×8 (le code les cache tant que ×2 n'est pas acheté) et voile `DisabledVeil` des cartes Cash MAX et Speed MAX (le texte MAX reste). Aucun bouton d'achat n'est grisé. Pas d'onglets ni de choix dans cet écran : la règle des deux états n'a rien à faire ici. Tous les boutons sont les validés (BuyButton vert, GiftButton violet, ODDS bleu).
- **Textes coupés** : cause = boîtes de texte exactement aussi larges que les lettres (le contour dépassait). Correctif : chaque texte à largeur automatique est élargi de 3 px de chaque côté (sans bouger le texte), les cadres sans dessin (BuyRow, sections, pastilles VIP, lignes de prix) dépassent de 4 à 6 px, étiquettes de rareté remontées de 2 px, sous-titres de cartes de boost remontés de 1 px. Contrôle à part : `figma2roblox/f2r_check_textes.py` (bornes de texte dans leur boîte et dans le parent, 2 px de marge ; encre + contour dans chaque cadre qui coupe ; ancêtres de la liste ignorés). Résultat : 324 textes, 0 fautif à 844 × 390, 844 × 421 et PC (la fenêtre est en Scale, le contrôle vaut pour toutes les tailles). Aucun titre n'est une image : tous sont des TextLabel (contour UIStroke, dégradé UIGradient).
- **Images coupées à l'export** (trouvé pendant le contrôle) : sept PNG exportés de Figma étaient rognés par leur carte (couronne VIP, filigranes et icônes des cartes boost, icônes des passes, pack de départ, rayons). Réexportés entiers depuis l'image d'origine (`data/images/` : 5c177679, e7a685e1, 1b4dc353, b0ad0c67, 23dedc7c, 3df6bae1, 5ae5b0b9, 8bc5a9c1, 7a1521f2).
- **Écart pixel** (rendu hors Studio, Pillow) : 844 × 421 : 4,6 % de pixels différents hors texte (motif de points incliné, ombres) ; 844 × 390 : 2,4 %. Boîtes de plus de 1 px d'écart : les textes (boîte recalculée par TextScaled) et les tuiles tournées.
- **Planches** : `StealAShop-Art/Captures/2026-12-14_Boutique_complete/conversion_v9.png` et `titres_x6.png` (les deux bouts de chaque titre, zoom ×6).
- **À publier par Clément** (22 images sans ID, PNG dans `figma2roblox/data/images/`), puis relancer `f2r_pret.py` :
  1. `pwsh -File "C:\Users\Charment\Documents\Stealashop\tools\clement\publier_f2r_images.ps1"`
  2. dans `tools\clement\figma2roblox` : `python -I -X utf8 f2r_pret.py`
  Images : OddIcon1 à 6, IconOpenInstantly, IconServerLuck, IconAutoCollect, IconFourDisplays, IconCash300, IconQuickLock, IconCash10, IconCash30, IconStarterPack, RaysShop, SectionIcon, ShopTile, ShopHeaderIcon, LeanWiggle, VipCrown, CrateChest (noms `UI_F2R_...`). Déjà couvertes par l'autre lot : liasse, pile, coffre de billets.
- **Liaison pour Cantin** (noms de l'écran `UI_RobuxShop_v2`) : `Crate` (+ `BuyRow` nouveau, qui range `BuyButton1` à `3`, `Odds.Odd_1` à `Odd_6.Chance`, `ChancesButton` à droite), `Featured` (pack de départ, `BuyButton`, `Timer`), `VipFeatured` (nom nouveau, hors contrat : à ajouter), `GamepassesSection`, `BoostsSection`, `CashSection`, `SpeedSection` avec chacune `Grid.Template` caché (`Icon`, `ItemName`, `Price`, `BuyButton`, `GiftButton` nouveau pour les cadeaux). `Title` des cartes devient `ItemName` ; sur les packs Cash et Speed c'est le texte `Effect` qui devient `ItemName`. **Manque** : les `Tabs.OffersTab/GamepassesTab/CashTab/BoostsTab` obligatoires du contrat n'existent pas dans la maquette v9 (pas d'onglets) : à décider avec Clément.
- **Une carte par ligne de boost** : le contrat le permet (il n'exige que les 4 enfants du Template ; des enfants en plus ne sont pas une erreur). Dans `BoostsSection.Grid` : `Template` (Server Luck), `Template_Cash`, `Template_Speed`, `Template_OpenNow`, tous cachés. Cash et Speed portent les états ×2, ×4, ×8, ×16 comme variantes cachées de `ImageStack` (`Cash_2` à `Cash_16`, `Speed_2` à `Speed_16`, chacune avec ses `Img_n`) et un `MaxLabel` caché dans le bouton ; le code affiche la variante du niveau et remplit `TitleMult`, `ItemName`, `GainFrom`, `Gain`, `Effect`. Leurs positions changent selon l'état (largeur automatique dans Figma) : le code les place.

## Admin v7 : ABUSE à jour, avec DURATION (14/12, étape 4)

Figma (page Actuel, section Admin v7 `1047:4549`, vue téléphone 844 seulement) : `1080:4605` boosts, `1216:4807` thèmes, `1080:5449`, `1216:4963`, `1216:5117` événements (haut, milieu, fin). Planche : `C:\Users\Charment\Documents\StealAShop-Art\Captures\2026-12-14_F2R_Repasse\admin_v7_abuse_v2.jpg` (Figma / rendu / écart + zoom ×3, « textes coupés : 0 » sur les 5 vues).

- Avant : LUCK/CLOVERFALL, CASH/MONEY RAIN, SPEED/SPEED STORM, WEAK GLASS, TRUCKS, DISCO « MUTATION LUCK » (libellé inventé), VAN, NIGHT, FORTUNE, ITEM RAIN.
- Après : 5 boosts (Config/AdminAbuse : LUCK, CASH, SPEED, WEAK GLASS, TRUCKS) ; 5 thèmes validés EVT-002 (CLOVERFALL, MONEY RAIN, SPEED STORM, DISCO, METEOR SHOWER, chacun avec son icône et sa couleur) ; 5 événements live de Config/LiveEvents (ADMIN ABUSE, LUCK ×3, SALE NIGHT, ITEM RAIN, SPEED WEEKEND) avec DURATION en minutes avant GO / STOP ; TRUCK et VAN (Config/Admin OnlineEvents, un seul coup, sans durée).
- Retirés : NIGHT et DAY (AdminEventCleanup), FORTUNE / FortuneOpen / FortuneSeal (tour coupée jusqu'à la MAJ 2), POTION RAIN (Features.Potions = false), boost DISCO « MUTATION LUCK ».
- À signaler : les sous-libellés « SPEED + CASH » (DISCO) et « LUCK + MUTATIONS » (METEOR SHOWER) viennent d'EVT-002, pas de Config (seul CLOVERFALL y existe) ; durées d'exemple 15 min = valeur de LiveEvents (ADMIN ABUSE 30, SALE NIGHT 10, ITEM RAIN 15), à lire dans Config par le code. Cadres téléphone 667 et PC d'ABUSE pas encore refaits.
- Convertisseur : `f2r_prep.py admin_abuse` réécrit (AbuseList défilant : BoostsTitle, BoostList, ThemesTitle, ThemeList, EventsTitle, EventList ; lignes d'événement `RowIcon`, `EntryName`, `StateLabel`, `RowMinutesBox` (durée), `DurationLabel`, `EventAction > ActionLabel`, `Selected`) ; `admin_rebuild.sh` l'appelle ; `f2r_fit_boxes.py` élargit les boîtes de texte trop étroites ; `admin_header_fit` (titre et puce PROD).

### Texte de liaison (sans numéro)
Écran UI_Admin, onglet ABUSE : le volet `AdminAbuseSection.AbuseList` défile et porte trois listes : `BoostList` (Template : `RowIcon`, `EntryName`, `RowFactorBox`, `RowMinutesBox`, `Selected`), `ThemeList` (Template : `RowIcon`, `EntryName`, `ThemeLabel`, `RowMinutesBox`, `Selected`) et `EventList` (Template : `RowIcon`, `EntryName`, `StateLabel`, `RowMinutesBox` = durée en minutes, `DurationLabel`, `EventAction` > `ActionLabel`, `Selected`). Les lignes TRUCK et VAN n'ont pas de durée : le code masque `RowMinutesBox` et `DurationLabel` pour les événements ponctuels. Valeurs (durées par défaut, liste des événements) lues dans Config par le code, jamais dans l'UI.

## Feedback v2 (14/12, étape 5)

Figma (section 759:4550, page Actuel) : écrire téléphone `760:4647`, envoyé téléphone `760:4697`, écrire PC `760:4549`, envoyé PC `760:4597`. Planche : `C:\Users\Charment\Documents\StealAShop-Art\Captures\2026-12-14_F2R_Repasse\feedback_v2.jpg` (Figma / rendu / écart, zoom ×3 de l'en-tête, de BUG / IDEA et de SEND, vue PC). Textes coupés : 0 ; tous les cadres de texte font au moins 13 px de haut à 844 × 390 (nouveau contrôle `f2r_check_textes.py`).

- En-tête cloné de la fenêtre Admin (même bande de 48 px, Luckiest Guy 24, croix de 44 px dans la bande, même contour) ; seule la couleur reste bleue. PC : même en-tête ×1,7.
- BUG rouge et IDEA bleu aux couleurs de nos boutons validés : le choisi (BUG) est enfoncé Moyen, l'autre en relief avec le liseré blanc ; plus de voile gris sur IDEA. Textes de 14 px (28 sur PC) centrés dans la face.
- SEND : vert validé, soleil visible et contenu dans le cadre du bouton.
- Contenu du téléphone descendu de 12 px sous la bande plus haute ; la fenêtre grandit d'autant.
- Convertisseur : `feedback()` ne recolore plus ni ne rescale la croix (Figma fait foi) ; `f2r_fit_boxes.py` élargit les trois boîtes trop étroites.

### Texte de liaison (sans numéro)
Écran UI_Feedback : noms inchangés (`Window`, `Header`, `Title`, `CloseButton`, `Hint`, `BugButton`, `IdeaButton`, `MessageBox`, `CharCount`, `Status`, `SendButton`). Le code ne pose plus de voile sur le bouton non choisi : le bouton choisi passe en enfoncé (états `Relief` / `Pressed` de chaque bouton, un seul visible), l'autre reste en relief. `SendButton` garde son calque `Dim`, caché par défaut, visible après l'envoi.

### Boutique v9 : étiquettes de rareté coupées dans Roblox (14/12, agent UI) - READY_FOR_REVIEW
- Cause : Roblox ne dessine pas un texte TextScaled sous ~12 px de haut ; les étiquettes (EPIC, LEGENDARY...) avaient des cadres de 7 à 11 px.
- Figma (section 1168:4549, les 10 copies de la caisse, PC compris) : étiquette de rareté en cadre de 13 px de haut, corps 10,5, contour et ombre proportionnels, centrée en bas de sa tuile (3 px de marge) ; tuiles de chances +6 px de haut (cadre Odds aussi) ; tuile LEGENDARY (Odd_3) +11 px de large, écarts entre tuiles resserrés à 5,6 px (largeur de l'Odds inchangée). Rien rogné.
- Convertisseur : `f2r_plan.py` (`MIN_BOX_H` = 13) donne 13 px de haut au moins à toute boîte TextScaled à plancher MinTextSize ; `f2r_check_textes.py` : nouvelle règle « tout cadre de texte >= 13 px de haut à 844 x 390 » (0 faute, 324 textes, 6 vues). `f2r_prep.py` et `f2r_check_studio.luau` intacts.
- Reconverti : `tools/clement/f2r_ui_boutique_v9.luau` (3694 instances), `_code.luau` (1653), `_pret` (f2r_pret.py), stub 0 erreur. Écart pixel hors texte : 844 x 421 = 4,50 %, 844 x 390 = 2,37 %. Planche : `StealAShop-Art/Captures/2026-12-14_Boutique_complete/conversion_v9b.png` (zoom x3 des étiquettes).
- Reste : l'exécutant repose le script, relance `f2r_check_studio.luau` (attendu : TextFits = true sur les 6 étiquettes). Liaison : noms inchangés.

## Liseré des onglets, améliorations et odds (14/12, étape 6) et invite du Feedback

Planches : `C:\Users\Charment\Documents\StealAShop-Art\Captures\2026-12-14_F2R_Repasse\odds_v2.jpg` et `ameliorations_v2.jpg` (Figma avant / après, rendu, écart, zoom ×3 des onglets avec le bouton LIKE validé en référence). Textes coupés : 0 ; cadres de texte ≥ 13 px à 844 (proportionnel pour la vue 667).

- Odds (Figma `1014:4549`, 4 vues, tous les onglets de rareté) : le contour de face des onglets au repos faisait 5 px (12,8 % de la face ; 3,9 à 6,5 px sur 667 et PC) ; il est ramené à 6,25 % de la face (dessin de CLAIM / LIKE : dégradé de la face vers le blanc). Au rendu Roblox, `f2r_prep.py two_states … --rim` remplace ce contour par le cadre « Rim » validé (blanc 0,55 → 0, 3,5 % de la hauteur, contour noir du rebord à 6,5 %), aux deux états (au repos et enfoncé mélangé). Noms et enfoncé UNCOMMON inchangés.
- Améliorations (Figma `953:4668`, `969:4549`, 12 vues) : les onglets au repos portaient déjà le liseré validé (Rim blanc 0,55 → 0, 1,62 px = 3,5 % de 46,1) ; vérifié sur toutes les vues, rien changé dans Figma ni dans les noms.
- Textes : boîtes trop étroites élargies (`f2r_fit_boxes.py`), en-têtes de colonnes des odds décalés de 2 px (`odds_fit`), titre « Upgrades » élargi. Le contrôle ignore maintenant un texte entièrement hors d'un cadre qui défile et applique les 13 px proportionnellement à la largeur de l'écran dessiné.
- Contour noir des onglets des odds : encore 5 px sur 44 (les boutons validés : 2,44 px sur 39). Non touché, c'est la variante « contour plus fin » de la tâche UI-025.
- Feedback : l'invite « Write your message here… » est en `PlaceholderText` de la TextBox (Text vide) avec `PlaceholderColor3` = gris de la maquette `#6b7186` (champ `placeholder_c` posé par `feedback()`, lu par le plan, le script et le rendu).

## ABUSE 667 et PC, liseré des onglets d'améliorations (étape 7, 14/12)

**Résultat**
- Cadres ABUSE 667 et PC refaits dans la section Admin v7 de la page Actuel, à partir des 5 vues 844 validées (clone mis à l'échelle ×0,79 pour 667, ×2 pour PC, mêmes noms). 667 : boosts `1080:4891`, thèmes `1227:4694`, événements `1080:5737`, milieu `1227:5136`, fin `1227:5432`. PC : boosts `1080:4294`, thèmes `1227:5867`, événements `1080:5144`, milieu `1227:6307`, fin `1227:6601` (les 3 nouveaux PC sont posés plus bas dans la section pour ne pas se chevaucher). Planche : `StealAShop-Art\Captures\2026-12-14_F2R_Repasse\admin_v7_abuse_v2_667_pc.jpg`.
- Onglets non choisis des améliorations (24 onglets, Defense/Attack/Money, 12 vues) : même cadre Rim que les odds (6,25 % de la face, dégradé face -> blanc 0,75), dans Figma et dans le script (`f2r_prep.py tabs_rim_v2`). Planche `ameliorations_v2.jpg` refaite (avant / après / rendu / LIKE).
- Régénérés : `tools/clement/f2r_ui_admin.luau` (+ `_pret`), `f2r_ui_feedback.luau` (+ `_pret`), `f2r_ui_ameliorations.luau` (+ `_pret`), `f2r_ui_odds.luau`, `f2r_ui_odds_667.luau`.

**Tests**
- 10 cadres ABUSE : 0 texte sous la hauteur mini (13 px à l'échelle) et 0 texte qui dépasse son cadre parent (contrôle fait dans Figma).
- Vues 844 d'ABUSE : textes coupés : 0 (5 vues). Feedback : textes coupés : 0, 0 alerte. Améliorations : textes coupés : 0, 0 erreur. Admin : 0 erreur, 16 alertes connues (noms de contrat absents, images sans ID).
- Test à blanc Luau : admin (Frame 424, TextButton 46, ScrollingFrame 8), feedback (Frame 34, TextBox 1), améliorations OK.
- Contrôle final dans Studio (`f2r_check_studio.luau`) : à lancer par l'exécutant Studio.

**Liaison (texte sans numéro)**
ABUSE : mêmes noms que le 844 pour les 667 et PC (AbuseList, BoostList, ThemeList, EventList, RowMinutesBox, DurationLabel, EventAction). Rien de nouveau à brancher. Onglets d'améliorations : liseré intérieur désormais visible (cadre `Rim` dans chaque onglet), même recette que les odds.

**Correctif convertisseur (14/12)** : `f2r_ui_feedback(.luau, _pret)` visait `UI_Feedback` (le vrai écran) ; maintenant `SCREEN = "UI_Feedback_F2R"` et `BACKUP_FOLDER = "2026-12-14_UI_F2R_Feedback"` (régénéré avec `--screen UI_Feedback_F2R --backup UI_F2R_Feedback`). `f2r_convert.py` refuse désormais tout `--screen` qui ne finit pas par `_F2R`. Tous les `f2r_ui_*.luau` visent un écran `_F2R`.

**Correctifs convertisseur (14/12, suite)** : texte riche (plusieurs couleurs, taille fixe) : marge +3 px en largeur, hauteur >= 13 px et >= texte + 2 px (`f2r_plan.py`, branches texte nu et cadre fusionné) ; corrigeait les 3 `ValueLabel` d'Améliorations coupés d'1 px. Dossier de sauvegarde par écran (`2026-12-14_UI_F2R_<Écran>` : Admin, TheftAlert, Upgrades, RobuxShop (ancienne boutique), EventPills, ChanceDetails, NextPurchase, Feedback) ; défaut du convertisseur = un dossier par écran. Boutique v9 non touchée.

## Écarts des captures DEV du 14/12 (convertisseur corrigé, admin / améliorations / feedback / odds régénérés)

**Résultat**
- Rail et listes qui défilent : `ScrollingFrame` dont le contenu dépasse la fenêtre (rail `Tabs` : CanvasSize Y = 2,0 ; `AbuseList` : 4,0) reçoit un CanvasSize réel et ses enfants sont placés en Scale de ce canvas (avant : CanvasSize 0 + AutomaticCanvasSize, enfants écrasés, 5 onglets sur 10 et liste ABUSE vide). Les listes remplies par le code (Template) gardent AutomaticCanvasSize.
- Onglet choisi par vue : le script porte maintenant `POSE` (nil par défaut = état de la maquette). Pour la vue ABUSE : `POSE = { Tab = "AbuseTab", Sections = { "AdminAbuseSection" } }` (Relief caché / Pressed montré sur l'onglet cité, relief sur les autres, seules les sections citées visibles). Le défilement du rail jusqu'à l'onglet reste à poser par l'exécutant (CanvasPosition).
- Icône billet : l'ID posé était celui du Decal (122984746669099) ; images_daily.json a maintenant la Texture 105184095154255 (admin, améliorations, boutique v9 : ligne IMG remplacée). `f2r_pret.py` refuse (ERREUR) un ID de Decal dans IMG.
- Icônes Door HP et Door Repair : les ID repris de Config/SkillTree étaient les icônes VERRE. Retirés : les deux images de la maquette (`data/images/15b89164.png`, `677fb272.png`) sont ajoutées à `publier_f2r_images.ps1` (UI_F2R_SkillDoorHP, UI_F2R_SkillDoorRepair) ; elles restent vides tant qu'elles ne sont pas publiées (accord de Clément et clé nécessaires). Non vérifié : les autres icônes « ID repris de Config/SkillTree » (Adrenaline, Box Luck, Offline Time, pages Attack et Money) peuvent différer de la maquette de la même façon.
- Contours noirs (feedback, odds) : Roblox calcule le `UIStroke` en ScaledSize sur le PLUS PETIT côté de l'élément, pas sur sa largeur. Le convertisseur divisait par la largeur : un bandeau, un onglet ou un champ large et bas avait un contour 3 à 10 fois trop fin ou invisible. Corrigé dans `f2r_plan.py` (et dans le rendu `f2r_render.py`). Vaut pour tous les écrans à la prochaine régénération (alerte, events, unlocked, boutique, rewards ne sont pas régénérés ici).
- Titre des odds trop étroit : l'espacement des lettres de la maquette (5 %) n'existe pas dans Roblox ; le corps est agrandi pour garder la largeur (plafond +12 %).

**Tests**
- Contrôle automatique : admin 0 erreur (16 alertes connues), feedback 0 / 0, améliorations 0 / 7, odds 844 0 / 4, odds 667 0 / 6. Textes coupés : 0 (odds, améliorations, feedback). Test à blanc Luau : OK (admin, feedback, améliorations).
- Rendu Python du feedback : contours noirs de la fenêtre, du bandeau, de BUG / IDEA, de SEND et du champ conformes à la maquette. À reposer dans le DEV par l'exécutant.

**Liaison (texte sans numéro)**
Aucun nom de contrat changé. Rail Admin : `Tabs` défile (CanvasSize réel). Contours : épaisseur plus fidèle à la maquette sur Feedback et Odds.

**Contours recalculés sur les autres écrans (14/12)** : `f2r_ui_alerte`, `f2r_ui_events`, `f2r_ui_unlocked`, `f2r_ui_boutique` (ancienne), `f2r_ui_boutique_v9`, `f2r_ui_boutique_v9_code`, `f2r_ui015_rewards` (+ `_pret`) : seules les valeurs `Thickness` des `UIStroke` ont changé (plus petit côté de l'élément ; 5, 1, 6, 27, 165, 67 et 45 contours modifiés), le reste du contenu est identique (reprise de la valeur dans une génération neuve, appariée contour par contour). Contrôles : mêmes nombres d'instances et de contours, test à blanc Luau OK. Textes coupés (contrôle 13 px à jour, contenu inchangé) : alerte 0, unlocked 0, boutique v9 0, events 2, rewards 21, boutique ancienne 52 (états superposés, déjà le cas avant). Le réglage d'espacement des lettres devient une option `--ls-fit` (odds seulement).

## Fenêtres réduites, ratio verrouillé, sous la barre Roblox (14/12, « Oui, réduis »)

**Résultat** : convertisseur (`f2r_convert.py --fit window|banner`, `--fit-node`, `--fit-lock`) ; `ScreenInsets = CoreUISafeInsets` partout (le contrôle automatique l'exige maintenant). Fenêtres : racine (Root, ou Window pour Feedback) en `Size 0,75 × 0,80` centrée, `UIAspectRatioConstraint` au ratio de la maquette (FitWithinMaxSize) + `UISizeConstraint` MaxSize 1000 px (hauteur au même ratio). Bandeaux : taille de téléphone gardée (Scale calculé sur la zone sûre de 332 px), ratio verrouillé, centrés en largeur, MaxSize = taille de téléphone × 1,58 (1000 / 633, comme la fenêtre en PC). Régénérés avec leurs `_pret` : boutique v9 et v9_code, rewards, admin, feedback, odds (844 et 667), améliorations, alerte, unlocked, events (Ribbon et pastille verrouillés ; le catalogue plein écran verrouillé en entier au ratio 844 × 390 ; `f2r_ui_events_pret` = IDs repris de l'ancien).

**Taille à 844 × 332 (zone sûre) et en PC (px, plafond 1000)** : le ratio verrouillé fait que la fenêtre est limitée par la largeur (75 %) ou par la hauteur (80 %). Largeur / hauteur obtenues : boutique 68 % × 80 % (échelle 0,68), rewards 56 % × 80 % (0,75), admin 75 % × 80 % (0,83), feedback 70 % × 80 % (0,95), odds 72 % × 80 % (0,77), améliorations 75 % × 76 % (0,78). PC 1920 × 1080 : 1000 px de large, hauteur 462 / 562 / 421 / 452 / 437 / 398 (même ordre). Bandeaux : alerte 440 × 104 (52 %) → 695 px en PC ; unlocked 272 × 76 → 430 px ; ruban d'événement 844 → 1333 px, pastille 73 → 115 px, catalogue 844 × 332 → 1333 px.

**Seuils franchis par la réduction (à 844 × 332)** : voir le rapport de chaque génération (`RÉDUCTION : …`). Polices < 11 px : boutique (Rarity 7,1, Label 8,2, OncePerPlayer 8,2, ItemName 9,4…), rewards (TodayLabel 6,5, RewardName 7,8, RewardDesc 7,8, TabLabel 8,4…), admin (nombreux textes de 9,3 à 10,8), odds (en-têtes 9,3), améliorations (BestTag 8,8, AlertLabel 9,4), feedback (CharCount 10,7), events (noms de pastille du catalogue 10,3). Boutons < 44 px : boutique (BuyButton 34, CloseButton 29, ChancesButton 15), rewards (ClaimButton 29, FavoriteButton 25, CloseButton 26…), admin (boutons de 36 à 38), odds (Close 35, flèches 34), améliorations (BuyButton 34, onglets 36, Close 25), feedback (boutons 42 à 44). Rien n'a été agrandi : décision de Clément.

**Tests** : contrôles automatiques 0 erreur ; test à blanc Luau OK (tous les scripts et `_pret`).

**Liaison (texte sans numéro)** : aucun nom changé. Les racines des fenêtres tiennent dans 75 % × 80 % de la zone sûre (CoreUISafeInsets), ratio verrouillé, 1000 px au plus ; les bandeaux sont verrouillés au ratio.

## Retours téléphone sur les écrans réduits (14/12 nuit) : bandeaux, admin / feedback, Index

**Résultat**
- Bandeaux (alerte de vol, Unlocked) : `--fit banner --banner-k 0.6 --banner-top 0.012` : 60 % de la taille de la maquette, en haut au centre, collés au bord haut de la zone sûre (1,2 % de la hauteur, sous la barre Roblox grâce à `CoreUISafeInsets`), ratio verrouillé, plafond PC = taille téléphone × 1,58. Plancher de police 11 px (`MinTextSize`). **Alerte régénérée** (`f2r_ui_alerte` + `_pret`). **Unlocked** : option prête dans le convertisseur, **non régénéré** (l'agent Figma corrige la partie dessin).
- Pastilles d'events : options `--banner-top` (ruban « x2 LUCK 6 MIN » tout en haut au centre) et `--corner-y` (pastilles ancrées en bas à droite, collées au bord droit, au-dessus du bloc bas droit du HUD ; les suivantes s'ajoutent vers la gauche, c'est le code). **Events non régénéré** (la bulle est corrigée côté Figma).
- Admin et Feedback : `--win-w 0.65` (65 % de la largeur au plus au téléphone, même plafond PC de 1000 px). Échelles à 844 x 332 : admin 0,72, feedback 0,89. Régénérés (+ `_pret`).
- **Index v6d** : nouveau `tools/clement/f2r_ui_index.luau` + `_pret` (`UI_Index_F2R`, `--fit window`), à partir des vues A (1239:4550), B (1239:4922) et C (1239:5278) ; préparation `f2r_prep.py index_v6d` (A en base ; de C : `ItemClaimButton` et `ClaimAllButton` ; de B : texte NOT FOUND YET). Pose par défaut = vue A. `Root` = rail + fenêtre, en-tête compris (668,6 x 312).
  - Noms : `Root`, `Tabs.WorldTab` et `Tabs.LimitedTab` (`Relief`, `Pressed`, `Label`, `Alert`), `Window.Header`, `Window.CloseButton`, `Window.Body.Panel` (`Zone2Tab`, `Cards` avec `Template` et `Preview_1` à `Preview_12`, `ZoneBar` avec `Fill`, `ZoneCount`, `ZonePrizeText`, `PrizeGift`, `ScrollTrack`), `ItemPanel` (`BigIcon`, `ItemName`, `RarityChance`, `EarnsLabel`, `EarnsValue`, `ClaimedLabel`, `ItemClaimButton` caché, `NotFoundLabel` caché), `ZonePanel` (`PrizeIcon`, `ZonePrizeLabel`, `ZonePrizeName`, `ClaimButton`), `UnlockedBar` (`Track.Fill`, `Counter`, `BookIcon`), `ClaimAllButton` (caché, même place, `Label`, `BookIcon`).
  - `Cards.Template` (caché, 72 x 64) : `Icon`, `ItemName`, `Rarity`, `Shine`, `Silhouette` (caché, image teintée en noir par le code), `Alert` (caché, même point rouge que les onglets). Silhouettes des aperçus : une image teintée en noir (nouvelle clé `tint` du plan), plus d'aplat noir carré. `BookIcon` : ID 90733951567919 (livre déjà dans le DEV).
  - Boutons : `ClaimButton`, `ItemClaimButton`, `ClaimAllButton` avec liseré `Rim` (recette des boutons validés) ; onglets à deux états (`two_states --rim`).

**Seuils (844 x 332, échelle 0,85 pour l'Index ; 0,72 admin ; 0,89 feedback ; 60 % alerte)** : voir les lignes `RÉDUCTION` de chaque génération.
- Index : police < 11 px : `ZonePrizeLabel` 9,6 (« ZONE 2 PRIZE » ne tient pas à 11 px dans 98 px) ; cadres de texte < 13 px : AlertLabel, ClaimedLabel, Counter, EarnsLabel, EarnsValue, ItemName, Label, Rarity, RarityChance, RewardCash, RewardSpeed, ZoneCount, ZonePrizeLabel, ZonePrizeText (11,1 à 12,8) ; boutons < 44 px : ClaimButton 37,5, CloseButton 29,7, WorldTab et LimitedTab 40. Cases : la rareté UNCOMMON ne tient pas à 11 px dans 72 px (pas d'espacement négatif dans Roblox) : TextScaled la réduit vers 10 px.
- Alerte : cadres < 13 px : HintLabel 11,1, ItemRate 9,7, Title 12,5. Admin : nombreux cadres de texte 9,6 à 10,9 et boutons 31,8 à 33,2. Feedback : CharCount 11,5, Hint et Status 12,3 ; boutons 38,9 à 40,7. Rien n'a été agrandi.

**Tests** : contrôles automatiques 0 erreur (Index 41 alertes : images sans ID, contrat de l'ancien `UI_Index`, 4 aperçus coupés = défilement de la 3e rangée, texte < 11 px) ; test à blanc Luau OK (alerte, admin, feedback, index, + `_pret`) ; `f2r_pret.py` 0 erreur ; `f2r_check_textes.py` : 0 pour alerte, admin, feedback ; Index 26 cas, tous des marges de 1,5 px aux bords des cases ou la rareté UNCOMMON (voir plus haut). Rendu Python de l'Index dans les poses A et C conforme à la maquette (icônes des cases absentes du rendu : PNG non exportés). Images sans ID restantes (Index) : icônes d'objets et de zone, fournies par le code (Template.Icon, Silhouette, ZoneIcon).

**Liaison (texte sans numéro)** : Index v6d, écran `UI_Index_F2R` (script `f2r_ui_index.luau`) : `Tabs.WorldTab` et `Tabs.LimitedTab` (`Label`, `Alert`), `Window.Body.Panel.Zone2Tab` (onglet de zone, clonable pour les autres zones), `Cards.Template` (`Icon`, `ItemName`, `Rarity`, `Silhouette`, `Alert`), `ItemPanel` (`BigIcon`, `ItemName`, `RarityChance`, `EarnsLabel`, `EarnsValue`, `ClaimedLabel`, `ItemClaimButton`, `NotFoundLabel` nouveau), `ZoneBar`, `ZonePanel`, `UnlockedBar` (`Track.Fill`, `Counter`, `BookIcon`) et `ClaimAllButton` au même endroit, un seul visible à la fois. Alerte de vol : bandeau réduit à 60 % en haut au centre. Pastilles d'events (à venir) : ruban en haut au centre, pastilles en bas à droite, les suivantes vers la gauche.

### Régénération depuis Figma après les corrections de maquette (14/12 nuit, suite)

- Outils : `f2r_delta.py` (empreinte de l'arbre -> `use_figma` ne renvoie que les nœuds changés), `f2r_delta_patch.py` (reporte le delta sur un fichier déjà préparé), `odds_chain.sh`, `upg_chain.sh`, `f2r_prep.py rewards_fit` et `admin_fit_views` (boîtes de texte élargies, une vue par section), `admin_abuse` adapté aux vraies lignes `Template` du Figma v7.
- Régénérés : Unlocked (`--banner-top`), Events (ruban haut centre, pastilles bas droite), odds 844 et 667, améliorations, rewards (textes agrandis), admin (textes agrandis, 788 instances). Textes coupés : 0 partout sauf rewards (15, dont 3 faux positifs « ! » et les lignes de gain à 10 px non touchées). Test à blanc : OK sur tous.
- **Boutique v9 régénérée (14/12 nuit)** : delta Figma par pièce (carte EXCLUSIVE CRATE 270 px, coffre 116 px, tuiles d'odds 68 / 68 / 124 / 86 / 86 / 82, rareté et pourcentages 16,4 px, sous-titres et textes de cartes 16,6 px, bouton ODDS 76 x 32, puces VIP à 16,6 px) reporté sur `data/boutique_v9_raw.json` par `figma2roblox/f2r_boutique_v3_patch.py` (105 nœuds, rejouable ; ancienne extraction : `boutique_v9_raw_avant_v3.json`) ; positions de `f2r_prep_boutique.py` recalées (liste 4395,6 px). Convertisseur : `f2r_prep_boutique.py data/boutique_v9_390.json --h 390 --viewport 287 --scroll 0`, puis `f2r_convert.py ... --screen UI_RobuxShop_v2_F2R --backup UI_F2R_Boutique --fit window` (+ `--drop-previews` pour `_code`). 0 erreur, 33 alertes (images sans ID), textes coupés 0, test à blanc 3651 et 1628 instances. À l'échelle 0,681 (844 x 332) : polices < 11 px aucune ; cadres < 13 px : Chance, Rarity 12,9 ; boutons < 44 px : BuyButton 34,5, ChancesButton 21,8, CloseButton 28,6, GiftButton 34,5. Plus de plancher de 11 px (UITextSizeConstraint) : les textes sont assez grands.
- Sous les seuils (échelle de réduction) : polices < 11 px : admin (EntryName, ItemName, Label, ThemesTitle 10), améliorations (ComingSoon 10,8), rewards (RewardDesc/Name/Speed 7,8). Boutons < 44 px : voir le rapport de chaque script (croix 22 à 32 px, onglets 31 à 36 px).

### Régressions du DEV v2513 : Rewards cassé, textes coupés dans Roblox, pastilles, publication (14/12 nuit, agent UI) - READY_FOR_REVIEW
- **Rewards en (0,0)** : la cause est `f2r_delta_patch.py`. Il reportait aussi x et y de la racine de chaque extraction, qui valent toujours (0,0) : 10 nœuds (Header, Day2 à Day7, PlaytimePage, CloseButton, Tabs) perdaient leur place. Données `data/rewards844_v25.json` restaurées, et le patch saute désormais x et y de la racine. Nouveau garde `figma2roblox/f2r_garde_positions.py` (compare le nombre de `Position (0,0,0,0)` de chaque script à celui de HEAD ; alerte si +15 %). 0 alerte.
- **Règle Studio dans le convertisseur** (`f2r_convert.py`, `MIN_REAL_BOX = 13`) : chaque cadre de texte visible fait au moins 13 px réels à 844 x 390 (réduction réelle `s390`, hauteur de zone 390), sans changer la maquette (le cadre grandit en gardant son ancrage, dans son parent) ; les textes sur une ligne sont élargis de 10 % du côté libre (« SNOW $180K »). Ligne imprimée : « RÈGLE STUDIO ... N cadres agrandis, M boîtes élargies, K restent trop bas ». Dernier passage : 0 « trop bas » partout. Reste l'autorité : `f2r_check_studio.luau` (TextFits réel) à relancer par l'exécutant.
- **Pastilles d'events** : marge intérieure à droite (le coin décale la pastille de son débordement + 4 px), bulle et trèfle « ×2 » ne sortent plus.
- **Une commande régénère tout** : `figma2roblox/regen_all.sh` (boutique, rewards, admin, odds 844 et 667, améliorations, unlocked, events, alerte, feedback, Index, puis le garde et `f2r_pret.py`). Les events utilisent `data/images_events.json` + `data/classes_events.json`.
- **Publication des images** : `publier_f2r_images.ps1` n'écrit plus aucun `.luau` (les `_pret` viennent uniquement de `f2r_pret.py`, que le script lance au début et à la fin). Il publie toutes les images sans ID de tous les écrans (liste `data/images_sans_id.txt`, recalculée par `f2r_pret.py`, nom `UI_F2R_Hash_<clé>`), saute et signale les PNG absents de `data/images`.
- **Index : 11 PNG manquent** dans `data/images` (le MCP Figma ne sait pas les écrire sur le disque ; `getImageByHash` est vide). À exporter de Figma (clic droit, Export, PNG 4x) sous le nom de la clé : 65a29eb3 (1239:4770), 18b38418 (1239:4777), 5d888d47 (1239:4791), 719fb7ea (1239:4797), 8838ace4 (1239:4803), 455bc409 (1239:4811), 6f2a63ee (1239:4818), 5fedd28d (1239:5581), 82cd973e (1239:4832), 0082ccc9 (1239:4846), 7f35fe61 (1239:4853). Ensuite la même commande les publie.
- **Texte de liaison (sans numéro)** : les scripts `f2r_*_pret.luau` régénérés remplacent les précédents (Rewards, Admin, Unlocked, Events, Index, Améliorations, Alerte, Feedback, Odds 844 et 667, Boutique v9 et v9_code). Rien ne change pour Cantin : mêmes noms, mêmes écrans.
- **Tests (texte sans numéro)** : test à blanc OK sur tous les scripts et leurs `_pret` (Rewards 1073, Admin 1981, Unlocked 102, Events 93, Index 488, Améliorations 775, Alerte 56, Feedback 153, Odds 361 et 497, Boutique v9 3651, v9_code 1628 instances). À relancer par l'exécutant : `f2r_check_studio.luau` à 844 x 390, 844 x 421 et 1920 x 1022.

## Lot du 15/12 d'après les mesures réelles de Studio (DEV v2518) — UI-agent

Outil : `tools/clement/figma2roblox/` (`bash regen_all.sh`, puis `python -I -X utf8 f2r_pret.py`). Contrôles : stub 0 erreur sur les 24 scripts, `f2r_garde_positions.py` 0 alerte, RÈGLE STUDIO « 0 restent trop bas » partout.

- **Boutique** : cause du bas coupé = `CanvasSize.Y` en Scale se compte sur la hauteur du PARENT de la liste, pas sur la liste (4139,7 = 15,0857 x fenêtre 274,4). Option `--canvas-parent` (boutique et Index seulement). Puces d'odds de la carte EXCLUSIVE CRATE réduites à 72 % (raretés gardées à 12 px réels) : boutons Robux à 265 sur 287 visibles, soit environ 16 px réels de marge.
- **Textes coupés** : règle recalée sur Studio (`_text_need`) : hauteur >= lignes x MinTextSize x LineHeight, sans minimum 12,4 px réels, UIPadding retiré, largeur du texte au corps dessiné 0,864 x S. Bandeaux : échelle réelle à 844 x 390 = k du bandeau (et non k x 390/332). Pastille admin : ContextBar décalée de 20 px vers la gauche (la croix ne couvre plus « Charment »).
- **Bandeaux** : alerte, ruban et Unlocked en `ScreenInsets = None` (dans la barre Roblox) ; alerte k 0,7, Unlocked k 0,9 (x1,5), pastilles d'events k 0,5 collées en bas à droite au-dessus de « Night in » (y 0,90), les suivantes s'alignent à gauche sur la même ligne.
- **Index (v7)** : `f2r_index_v7.py` refait les cartes à 3 colonnes (98 x 80, icône 56, raretés >= 12 px réels), icônes des objets et de la zone = Decals déjà publiés du DEV (ICON_Z2_*, UI_Index_Zone2, textures lues dans Studio, notées dans `images_daily.json`). Plus aucun PNG à publier pour l'Index ; les 11 nœuds Figma listés plus haut ne servent plus. Les cartes 9 à 12 (silhouettes) portent des icônes de remplacement du port pirate (CoeurMaudit, Kraken, BateauPirate, ChapeauDePirate) : exemple seulement, le code remplit les vraies icônes.
- **Unlocked** : l'icône vide est celle du trail, remplie par le code (cadre `Icon` du bandeau, aucun PNG). La croix reçoit la même règle de texte (cadre X agrandi).
- **PC (1920 x 1080, barre 36 px)** : fenêtres plafonnées à 1000 px (`UISizeConstraint`), bandeaux à leur taille téléphone x PC_K avec ratio verrouillé ; le rendu PC ne se vérifie pas hors Studio : l'exécutant relance `f2r_check_studio.luau` à 844 x 390, 844 x 421 et 1920 x 1022.
- **Reste** : les autres ScrollingFrame (listes de l'admin, odds, améliorations) ont probablement le même étirement de `CanvasSize`; non touchées (validées par Clément). `ValueLabel` des améliorations non TextScaled : agrandi à la règle, à confirmer sur la mesure Studio.

Texte de liaison (sans numéro) : « Écrans F2R régénérés d'après les mesures du DEV v2518 : à reposer par l'exécutant, dans l'ordre, les `_pret` de rewards, admin, unlocked, events, index, améliorations, alerte, feedback, odds, odds_667, boutique_v9 et boutique_v9_code (`tools/clement/`), puis relancer `f2r_check_studio.luau` à 844 x 390, 844 x 421 et 1920 x 1022. Noms inchangés. L'Index prend ses icônes dans les Decals ICON_Z2_* et UI_Index_Zone2 déjà publiés ; plus aucune image sans ID (`data/images_sans_id.txt` vide). »

## Lot du 15/12, suite : DEV v2522 (UI-agent)

Contrôles : stub 0 erreur sur les 24 scripts, `f2r_garde_positions.py` 0 alerte, RÈGLE STUDIO 0 trop bas partout, 0 image sans ID. Outils : `bash regen_all.sh`, puis `f2r_pret.py`.

- **Rewards** : le chevauchement vient de « +x min speed » trop large qui passe sur 2 lignes sous « x min cash » (Day1, 3, 6). `f2r_rewards_v8.py` (données `rewards844_v26.json`) : icône 32, « x min cash » puis « +x min speed » (2 lignes possibles) l'une sous l'autre, sans recouvrement. Le plateau Daily / Playtime / Free Gift que Clément voit en PC est le HUD de la partie gauche/droite du jeu, derrière la fenêtre : pas dans ce script, non touché.
- **Admin** : règle sans passage à 2 lignes (`--no-wrap2`) ; « MUTATION: NONE » sur une seule ligne (bouton élargi de 150 à 180, recherche réduite de 320 à 290) ; 5e onglet entier (`--canvas-parent` : la liste Tabs était étirée de 16 %) ; recherche en TextScaled une ligne (`--textbox-scaled`) : suit la taille de la fenêtre en PC.
- **Pastilles d'events** : bulle Cloverfall agrandie x2 dans la maquette (`f2r_events_v8.py`, `events844_v2.json`) : ses trois textes, à 12 px réels, tiennent dans la bulle, sur trois lignes, collée à la pastille.
- **Index** : PIRATE PORT = Decal `ICON_Z2_BateauPirate` (UI_Index_Zone2 est Big Ben). Noms d'objets à 12 de maquette (raretés à 11), cartes à 3 colonnes ; fenêtre remontée de 11 px (`--win-cy 0,465`, marge au-dessus de « Night in ») ; en PC plafond 1250 px (`--max-pc`). Même remontée pour Odds. L'image du bateau de la maquette (nœud Figma 1239:4770, clé `65a29eb3`) peut être publiée par Clément si on la préfère au Decal du jeu.
- **Alerte** : pastille d'objet élargie (84 -> 108) pour « $68.8K/s » ; titre descendu de 4 px (banner-top 0,01). Le cadre `ItemIcon` est vide dans le script : c'est le code qui y pose l'icône de l'objet volé (pas une image de la maquette).
- **Améliorations** : les 3 `ValueLabel` (texte riche en taille fixe) sont élargis aux largeurs mesurées par Studio (91 / 135 / 114 px) et à 24 px de haut.
- Nouveaux réglages du convertisseur : `--no-wrap2`, `--textbox-scaled`, `--win-cy`, `--max-pc`.

## Lot du 15/12, v2525 (UI-agent)

- **Ombres** : le convertisseur ne déplaçait pas les `F2R_Shadow_<nom>` d'un texte qu'il agrandissait ou séparait (ombre fantôme de « 5 min cash / +5 min speed » sur Rewards). Chaque ombre porte maintenant son texte (`sh_base`) et reprend sa boîte, son UIPadding et son alignement + son décalage. Contrôle `CONTACTS` : 0 ombre qui ne suit pas son texte sur les 12 scripts.
- **Contrôle hors Studio ajouté** (`f2r_convert.py`, ligne `CONTACTS` et `ÉCART 3 px`) : chevauchement de textes (rectangle estimé au corps réel), écart minimal de 3 px réels entre un texte et le bord de son parent (décalage automatique quand l'autre côté a la place), ombre qui ne suit pas.
- **Index** : la grille (`UIGridLayout`) était restée à 4 colonnes de 72 x 64 : Roblox compte ses Scale sur le CANVAS (cellule = 80 / hauteur du canvas) ; maintenant 3 colonnes de 98 x 80, 4 rangées, la 2e rangée entière au-dessus de la barre 4/12. Noms d'objets et raretés à corps fixe égal (`fixed_px` 13 = UITextSizeConstraint Min = Max). « $4.7K » et LOCKED écartés.
- **Alerte** : icône d'objet et « $68.8K/s » recentrés dans la pastille. **Pastille Cloverfall** : bord bas à 0,88 (trèfle ×2 à 7 px de « Night in »). **Boutique** : prix barrés 297 / 990 remontés de 4 px. **Odds** : contours de texte des onglets arrondis (Round).
- **Rewards** : « Zone 3 box » écarté de son icône ; « Day n » à 3 px du bord.
- Reste à voir sur capture : écart PLAYERS / GIVE de l'Admin (onglet sélectionné), chevauchements de la boutique avec aperçus (45, dans les cartes Preview seulement ; 1 dans la version `_code`).

## Lot du 15/12, v2528 : finitions (UI-agent)

Stub 0 erreur sur les 24 scripts, garde de positions 0 alerte, 0 texte trop bas, 0 image sans ID.

- **Index** : noms (TextSize 14) et raretés (12) en corps FIXE, sans TextScaled (TextScaled à 2 lignes dans une boîte basse tombait à ~6 px, vu sur la capture v8) ; le nom garde la place de 2 lignes en haut de carte. Cartes de 96 x 80 : 3 x 96 + 2 x 5 = 298 sur 304, la place de la barre de défilement (5 px) reste à droite (le canvas faisait 287,8 pour une fenêtre visible de 282,8).
- **Unlocked** : k 1,1 : 35,5 % de la largeur de l'écran au téléphone (référence Snipe for Animals 35-40 %), plafond PC = taille téléphone x 1,58 comme les autres bandeaux.
- **Admin** : les 8 boutons de type prennent la largeur de leur texte (`f2r_admin_v9.py`, `rep_admin_all_v9.json`) ; TELEPORT et ANNOUNCE reculés avec leur icône ; l'onglet sélectionné GIVE n'a plus sa face descendue de 5,1 (écart PLAYERS / GIVE = les autres).
- **Alerte** : « $68.8K/s » au centre de la pastille violette, l'icône de l'objet (posée par le code) derrière. **Boutique** : prix barrés 297 / 990 à 18 de maquette, cadre de 24 de haut, sans rognure. **Rewards** : noms à 4 de marge et plafond de corps 15 (`max_ts`) : en PC le texte ne touche plus les bords.
- Constaté : les libellés Daily / Playtime / Free Gift à droite de la fenêtre Rewards sont dans mon script (DailyTab, PlaytimeTab, GiftTab), pas dans le HUD : « Playtime » et « Free Gift » touchent le bord de leur onglet (contrôle `CONTACTS`). Non touchés dans ce lot.

## Lot du 15/12, v2532 (UI-agent)

Stub 0 erreur sur les 24 scripts, garde de positions 0 alerte, 0 ombre différente de son texte sur les 12 écrans, 0 image sans ID.

- **Index** : retour à TextScaled + TextWrapped sur 2 lignes possibles, `UITextSizeConstraint` Min 12 / Max 18 pour les noms, Min 11 / Max 15 pour les raretés ; boîte du nom de 31 px réels (2 lignes), de la rareté 15 ; le texte grandit avec la fenêtre en PC. Cartes de 94 (3 x 94 + 2 x 5 = 292 sur 304) : la 3e colonne laisse la barre + 2 px. Option du convertisseur : `ts_range` [min, max, hauteur réelle] dans le JSON.
- **Ombres** : `_sync_shadows` + passe finale `sync_all_shadows` : chaque ombre reprend le dictionnaire de texte de son texte (Size, TextWrapped, TextScaled, UITextSizeConstraint Min et Max, LineHeight, police, alignement, UIPadding) ; seules la position (décalage), la couleur et la transparence changent. Contrôle ajouté : une ombre dont une propriété diffère de son texte est signalée (`ombre différente de son texte (...)`), ligne `CONTACTS`.
- **Admin** : reculs d'onglet recalculés avec la marge de la règle Studio (TELEPORT 9,8, ANNOUNCE 8,5, PLAYERS 4,2 de maquette). **Boutique** : le trait des prix barrés part du début des chiffres (x 19,5) et ne couvre que leur largeur (pas l'icône Robux).

## Lot du 15/12, v2536 : petits défauts (UI-agent)

Stub 0 erreur sur les 24 scripts, garde de positions 0 alerte, 0 ombre différente de son texte, 0 image sans ID.

- **Index** : noms centrés à la même hauteur (va Center) et à 5 de marge ; onglets WORLD / LIMITED à 70 de large, texte à 6 de maquette des bords ; barre UNLOCKED décalée de 4 à gauche et 3 en bas (le livre et le vert ne touchent plus le bord) ; panneau de détail plus aéré ; « EARNS » et « $11/s » écartés (centres 52 et 104).
- **Pastilles d'events** : bulle à ×1,9, bord bas à 0,89 (≥ 4 px sous « Display », ≥ 4 px au-dessus de « Night in ») ; ruban à 0,0105 de la hauteur : 4 px sous le bord haut au téléphone, 11 px en PC (le texte passe sous la barre de 36 px).
- **Alerte, Unlocked** : bord haut à 0,0103 de la hauteur = 4 px à 844 x 390. **Boutique** : « 1 CRATE », « 3 CRATES », « 10 CRATES » remontés de 3,5. **Admin** : boutons ITEM…MEGA avec 7 de marge de chaque côté, rangée de 584 (6 de marge à droite), icône d'ANNOUNCE ramenée à 24 pour laisser 8 au texte, croix décalée de 12 vers l'intérieur.
