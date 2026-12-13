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
