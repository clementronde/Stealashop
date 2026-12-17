# Tri des bancs rouges après l'alignement DEV = PROD (17/12 tard)

Statut : **Codé · Vérifié auto pour 48 bancs** (reçus SUCCES sur l'arbre fusionné avec `origin/main`) ; **tri fait pour les 264, mise à jour NON faite pour environ 205** (69 du dépôt, 136 des notes hors dépôt). Rien poussé.

## Vrais défauts du jeu

**Aucun trouvé, mais ce n'est démontré que pour une partie.**
- Démontré (cause = seulement l'alignement et les identifiants) : 189 bancs rouges sur l'arbre f9e8663e redeviennent verts, sans changer le banc, sur une copie de `src` où seules les lignes de f0cd3ef2 (210 interrupteurs), de d6d8c02d et d04caad0 (identifiants, `RobuxCatalogL950`), `CameraStoreWalls` et `GuardRoundPastGlass` reprennent leur valeur d'avant. Ce sont des attentes écrites pour « éteint en PROD » ou « Id 0 », pas un comportement cassé.
- Non démontré : cette preuve dit que rien d'autre n'a cassé ces bancs. Elle ne dit pas que chaque fonction se comporte bien une fois allumée en PROD ; cela repose sur les passes « jeu DEV » des mêmes bancs (vertes) et sur le fait que le code lit `X or (XDev and IsDev)`.
- 13 bancs des notes et 6 du dépôt restent rouges même sur la copie d'avant : cause autre que l'alignement, non analysée à fond (tableau « Autres causes »). Leurs motifs sont des garde-fous de structure (remote pas en fin de liste, compte d'appels `ScaleTo`, contrat d'écran) ou des fonctions rangées en Réserve ; aucun ne décrit un défaut de jeu, mais je ne les ai pas relus un par un.

## Ce que j'ai fait, et ce que je n'ai pas fait

- Lancements : état réel `…/.lancements-bancs/20261217-233609-f9e8663e` (264 bancs) ; copie d'avant l'alignement `…/20261217-234726-f9e8663e` (arbre « DIFFÉRENT du commit », voulu) ; final après `git merge origin/main` : `…/20261218-003145-9431b080` (120 bancs du dépôt, arbre identique au commit, src inchangé pendant).
- 48 bancs du dépôt mis à jour, chacun avec sa copie `.avant-alignement`, aucune attente retirée : littéraux passés à `true`, passes « coupé » qui remettent X ET XDev à false, passes « prod » qui remettent X à false sur leur copie (et une passe `prodon` ajoutée quand la PROD allumée n'était plus couverte), passes Id 0 qui posent elles-mêmes Id 0, ou banc d'avant gardé avec la décision postérieure remise à false sur sa copie (l804, l807, giftzone, freegift).
- crochetarbre : corrigé en partie seulement (reste rouge).
- **Pas fait** : les 69 autres bancs rouges du dépôt et les 136 bancs rouges des notes (hors dépôt : `…/side-session-notes/local_8069…/`, que je ne possède pas et que d'autres agents lisent en même temps). Je n'ai pas étendu `sortie-lot1-banc/coupe.sh`.
- Une erreur de ma part, corrigée avant commit : j'avais passé à `true` les attentes de l789, l894 et unboxcinemav2, alors que ces interrupteurs sont `false / false` (Réserve) ; remis tels quels. Ces trois bancs sont rouges pour une autre raison (ils attendent encore `…Dev = true`).
- Trailer des commits : `Claude Fable 5.2` (consigne de session), pas `Opus 5.5` comme le dit le brief.

## Décision à prendre par le chef (assistant commun de coupe)

124 des 138 bancs des notes passent par un `coupe.sh` (surtout `sortie-lot1-banc/coupe.sh`, liste `LOT1`). Ajouter à cette liste les interrupteurs alignés rendrait d'un coup verts environ 120 bancs des notes (c'est exactement ce que montre la copie d'avant). Je ne l'ai pas fait pour deux raisons : le fichier est hors de mon périmètre, et 150 scripts du dépôt passent aussi par cette enveloppe : ceux dont les attentes viennent d'être mises à `true` (les miens, camerabox1712, pc1712-jeu-alignes…) rougiraient. Proposition : une liste à part, appliquée seulement aux scripts situés dans le dossier des notes, puis relance des 136. À défaut, mise à jour banc par banc comme ci-dessous (constaté : 48 bancs simples en une heure environ ; ceux qui restent sont les plus longs : tuto, vigiles, verrous, mondes croisés).

## ERREUR_INFRA et DELAI

| Banc | Verdict | Cause | Action |
| --- | --- | --- | --- |
| lockpicktiming, lockpicktimingcoupe, testprep | ERREUR_INFRA (persistant) | le lanceur a une entrée vers `tools/ironix/bancs/lockpicktiming-banc/` et `testprep-banc/`, absents de `main` | retirer ou réparer ces 3 entrées du lanceur (hors dépôt) |
| intercept | DELAI deux fois (622 s, 844 vérifications, 0 échec au moment de la coupure) | banc long, lancé sous charge (deux lancements de 264 en même temps) | à relancer seul avec `F104_DELAI` rallongé ; pas un échec du jeu |

## Bancs mis à jour (reçu vert : `20261218-003145-9431b080/recus/<id>.recu`)

| Banc | Cause | Action | Reçu |
| --- | --- | --- | --- |
| catalogue950 | Ids réels posés par d04caad0 : la passe posait ses Ids seulement sur « Id = 0 » | Ids de banc posés quelle que soit la valeur ; la passe id0 pose elle-même Id 0 | SUCCES, 754 vérif. |
| robuxbulles | cartes Server Cash / Speed du L-950 (RobuxCatalogL950 allumé, vrais Ids) grisées « Needs ×N » dans la passe coupegris | attente précisée : aucun « Needs » ailleurs, les 4 cartes L-950 nommées en coupegris | SUCCES, 262 vérif. |
| boutique1412 | échelle Cash prolongée à ×32 / ×64 (RobuxCatalogL950) | dernier palier attendu = ×64 (« ×64 Cash! 64x »), possédés jusqu'à ×64 | SUCCES, 528 vérif. |
| achatsdecisions | VipAndX2Boosts (VIP +15 % revenus et tapis) et RewardCashSpeed (« 2 min cash ») allumés en PROD | littéraux : 0,15, ×18,4, ×73,6, ligne « 2 min cash » sans somme (versement toujours vérifié) | SUCCES, 258 vérif. |
| fileannonces | TopAnnounceQueue et PurchaseRibbonOff allumés en PROD ; passe coupe ne coupait que …Dev | coupe = X et XDev ; passe prod = X remis à false (+ EventPillsV4) ; nouvelle passe prodon (PROD allumée) ; PurchaseRibbonOff coupé (X et XDev) | SUCCES, 76 vérif. |
| stowsave | passe dev supposait le fichier à false / true | la passe dev pose elle-même StowSaveNow = false, …Dev = true | SUCCES, 110 vérif. |
| rtbf | contrôle « RtbfKeysFix = false en PROD » | littéral true | SUCCES, 53 vérif. |
| bulle7 | BubbleSevenPaid et StealHoldLonger allumés en PROD ; Id PROD de Bubble7 créé (d6d8c02d) | littéraux true, Id 3747317560 | SUCCES, 93 vérif. |
| opennowprice | contrôle « OpenNowPriceTag = false (PROD) » | littéraux true | SUCCES, 22 vérif. |
| bullespayantes | BubbleSevenPaid allumé : ×7 payante, donc max gratuit ×5 quand tous les Ids sont à 0 | littéral ×5 | SUCCES, 196 vérif. |
| l804 | trois décisions postérieures allumées partout (VipAndX2Boosts L-886, PaidEffectKept n° 13, AdminTitlesTab L-856) | banc d'avant gardé : ces trois interrupteurs (X et XDev) remis à false sur sa copie, contrôle qu'ils le sont | SUCCES, 82 vérif. |
| l807 | PaidEffectKept (n° 13) et RobuxCatalogL950 allumés partout | banc d'avant gardé : les deux (X et XDev) remis à false sur sa copie | SUCCES, 90 vérif. |
| giftzone | DailyDragonEgg (L-904) allumé partout : J7 = Dragon Egg | banc d'avant gardé : DailyDragonEgg (X et XDev) remis à false sur sa copie | SUCCES, 125 vérif. |
| freegift | GroupGiftItem (L-860) et GroupGiftClaimCache allumés partout | banc d'avant gardé : les deux (X et XDev) remis à false sur sa copie, le scénario cache rallume le sien | SUCCES, 94 vérif. |
| admin1612 | contrôle lu « AdminFixes1612 = false (PROD) » | littéral true | SUCCES, 145 vérif. |
| hud1612 | contrôle lu « HudFixes1612 éteint en PROD » | littéral true | SUCCES, 178 vérif. |
| l805 | contrôle « FeedbackPromptStreaming = false » | littéral true | SUCCES, 28 vérif. |
| l851 | contrôle lu « EventPillsV4 éteint en PROD » | littéral true | SUCCES, 64 vérif. |
| l858 | contrôle « FeedbackKind : PROD false » | littéral true | SUCCES, 52 vérif. |
| l858sign | contrôle « PlotSignRemoved = false (PROD) » | attendu = true dans la passe allumée, false dans la passe coupée (qui coupait déjà X et XDev) | SUCCES, 31 vérif. |
| l823 | contrôle « ShopLockNoReentry = false (PROD) » | attendu = true dans la passe allumée, false dans la passe coupée (qui coupait déjà X et XDev) | SUCCES, 70 vérif. |
| pastilles | contrôles lus « BoostPillsAll, EventPillsV4Finish éteints en PROD » | littéraux true | SUCCES, 68 vérif. |
| pastillescoupe | même contrôle que l851 (EventPillsV4 éteint en PROD) | corrigé par l851 | SUCCES, 64 vérif. |
| pillsf2r | contrôle lu « EventPillsF2R éteint en PROD » | littéral true | SUCCES, 47 vérif. |
| poses2417 | contrôle lu « AdminAnnounceBig = false (PROD) » | littéral true | SUCCES, 22 vérif. |
| rubanachats | contrôle lu « PurchaseRibbonOff éteint en PROD » | littéral true | SUCCES, 16 vérif. |
| spawncam | contrôle « TutorialSpawnCamera = false (PROD) » | littéral true | SUCCES, 15 vérif. |
| vandecompte | contrôle « VanCountdown PROD éteint » | littéral true | SUCCES, 20 vérif. |
| murnuit | contrôle « NightWallClientSync = false (C2) » | littéral true | SUCCES, 90 vérif. |
| decorcollide | contrôle « DecorNoCollide = false (C2) » | littéral true | SUCCES, 126 vérif. |
| bandeaux | contrôles « NextZoneTreadmillOnly, UnlockBannerAction, BannerTakeTurns = false (PROD) » | littéraux true | SUCCES, 99 vérif. |
| b2animsjoueur | contrôle « PlayerAnimsL526 : PROD coupé » | littéral true | SUCCES, 56 vérif. |
| evdecisions | « fichier du dépôt en PROD : coupé » (LuckRushEffect) | attendu allumé | SUCCES, 138 vérif. |
| fourgon1412 | « VanRouteEnd, VanGaugeDecimals éteints en PROD » | littéraux true | SUCCES, 60 vérif. |
| tutonight | la passe on cherchait la ligne « TutorialNightRescue = false » | la passe pose true quelle que soit la valeur, une ligne exigée | SUCCES, 127 vérif. |
| alertclic | mondes « PROD (fichier) coupé » et « …Dev coupé » | fichier attendu allumé ; mondes coupés qui remettent eux-mêmes X (et X + XDev) à false ; …Dev seul : DEV allumé, PROD coupé ; X seul : PROD allumé | SUCCES, 153 vérif. |
| fideliteui | idem (ProtoFidelityUi) | idem | SUCCES, 109 vérif. |
| telephone | idem (HotbarPhoneFix) | idem | SUCCES, 72 vérif. |
| ui1412 | idem (BarsHpStyle, UiMatchMockups) | idem | SUCCES, 169 vérif. |
| t2tuto | garde « TutorialDirectRoll = false » ; off coupait …Dev seul ; prod = fichier | garde à true ; off coupe X et XDev ; prod remet X à false ; nouvelle passe prodon | SUCCES, 264 vérif. |
| v22partout | idem (UnboxCinemaEverywhere) | idem | SUCCES, 872 vérif. |
| trailrapide | idem (AutoEquipFastestTrail) | garde à true ; off coupe X et XDev ; prod remet X à false | SUCCES, 252 vérif. |
| eventloot | garde « EventBoxesTop4 = false » ; off = fichier | garde à true ; la passe off remet X à false | SUCCES, 12 vérif. |
| wheelnopotions | garde « WheelNoPotions = false » ; off = fichier | garde à true ; la passe off remet WheelNoPotions et WheelMinOnePercent à false | SUCCES, 34 vérif. |
| panneaux1612 | garde à false ; coupes par …Dev seul ; prod = fichier | garde à true ; chaque coupe remet X et XDev à false ; prod remet les X à false (dont NextZoneTreadmillOnly) | SUCCES, 1082 vérif. |
| l6record | passe dev supposait le fichier à false / true | la passe dev pose elle-même false / true | SUCCES, 210 vérif. |
| offlinex2 | Id PROD créé (d6d8c02d) : Id de banc posé seulement sur « Id = 0 » ; passe prod = fichier | Id de banc posé quelle que soit la valeur ; la passe prod pose elle-même false / true | SUCCES, 300 vérif. |
| l911 | Id PROD d'AdSpeedX2 créé, suivi d'un commentaire sur la ligne | Id de banc posé, reste de la ligne retiré | SUCCES, 384 vérif. |
| crochetarbre | garde « LockpickSkill = false » ; coupes par …Dev seul ; contrôles F1 à F5, T, R, L des parties « règle » | EN PARTIE : garde, coupes X et XDev, contrôle 0b ; restent les parties règle (attentes « éteint en PROD ») | ECHEC_JEU, 474 vérif. |

## Dépôt : encore rouges, verts sur la copie d'avant (attente périmée par l'alignement ou les Ids ; à mettre à jour)

Recette : littéral « éteint en PROD » → `true` ; passe coupée → X et XDev à false ; passe « prod (fichier) » → X remis à false sur la copie ; décision postérieure → remise à false sur la copie du banc d'avant. Vérifier d'abord la valeur réelle de l'interrupteur (certains sont en Réserve).

| Banc | Premier motif (lancement final) |
| --- | --- |
| a590 |  ÉCHEC balade n°2 : Walk joue, WalkSpeed 5 ¦ ÉCHEC balade n°3 : Walk joue, WalkSpeed 5 ¦ ÉCHEC coup : n°1 ne bouge pas pendant Look |
| adminannonce | banc adminannonce : interrupteur pas coupé dans la passe client coupe : 0 vérification(s), 1 échec(s) |
| adminjournal |  ÉCHEC X1 ON8 vidage : 4 lignes écrites, celle de l'admin en premier (3) ¦ ÉCHEC X1 FULL2 les 600 lignes d'admins d'un autre serveur et celle d'Owner sont gardées ¦ |
| carrynotlost | ÉCHEC 2b Bob prend les Chips ¦ [vol on]   ÉCHEC 2e allumé : Chips déposées chez Bob, un seul propriétaire ¦ [vol on]   ÉCHEC 2f allumé : 31 objets chez Bob (au- |
| chancesvraies | ÉCHEC Config du 13/12 : Reveal.TableLuck vrai, Reveal.EventLuck faux (sinon : refaire les attentes) ¦ ÉCHEC A sans admin abuse : Épique tiré par le serveur 5.278 % d |
| crochetarbre |  ÉCHEC F1 LockpickSkill : éteint en PROD (C2) ¦ ÉCHEC F3 LockpickOnOpen (false / Dev true) et SkillBoxLuck (true / Dev true) ¦ ÉCHEC F1 LockpickSkill : éteint en P |
| etiquettetaille |  ÉCHEC : PROD (ItemLabelScale = false) : BB_Item exposé inchangé (40, 0, 19.2, 0) ¦ ÉCHEC : PROD : BB_Carry inchangé (400, 120, 126.72, 61) ¦ ÉCHEC : PROD : BB_It |
| fideliteb1 |  ERREUR dans une tâche : [string "client/Controllers/WindowController.luau"]:630: BillboardGui « BB_WindowHP_STORE_Z1_Superette » : membre inconnu « SizeOffs ¦ ERREU |
| fidelitechase |  ÉCHEC M2 coupé : à 0,3 s, environ 15 % (2 s, comme avant) (0.5555555555555557) ¦ ÉCHEC M3 coupé : à 0,65 s, environ un tiers (1) ¦ ÉCHEC M3b coupé : à 1 s, la |
| fidelitef |  ÉCHEC T3 coupé : fitLimit mesure le bouton avec sa marge, comme avant : × 1,05 (1.100) ¦ ÉCHEC C1 coupé : UIScale Pulse dans le bouton, pas d'horloge (comme avant) |
| fidelitemonde | banc fidelitemonde (effets du monde, copie conforme 15/12) : Features sans ProtoFidelityWorld (arbre d'avant l'audit) : 0 vérification(s), 1 échec(s) |
| foule1612 |  ÉCHEC Features : CameraWallFix éteint en PROD, CameraWallFixDev allumé ¦ ÉCHEC IsVarietyOn suit le jeu et l'interrupteur (true) ¦ ÉCHEC cut/off : toujours WalkSpe |
| fullguard |  ÉCHEC 0b fichier tel quel : UnboxFullInventoryGuard = false, …Dev = true ¦ ÉCHEC 0b fichier tel quel : UnboxFullInventoryGuard = false, …Dev = true ¦ ÉCHEC 1b c |
| greedyfix |  ÉCHEC 0b HeistGreedyFix = false (lu true) ¦ ÉCHEC 1a Ids = S1,S2,S3 (lu S2,S3) ¦ ÉCHEC 3c coupé : HeistStores d'Alice = A, comme avant (lu nil) |
| grosobjets |  ÉCHEC : Config/Features : « HugeGrabNearFoot = false » trouvé une fois ¦ ÉCHEC : PROD : HugeGrabNearFoot éteint (règle C2) ¦ ÉCHEC : DEV, HugeGrabNearFootDev c |
| j2j7 |  ÉCHEC J7 = Légendaire de n'importe quelle zone ¦ ÉCHEC J7 n°1 : 0 objet(s), nil, zone nil, rareté nil ¦ ÉCHEC J7 n°1 noté |
| l467level |  [noid]   ÉCHEC palier 1 : Id 3747317637 ¦ [noid]   ÉCHEC palier 2 : Id 3747317645 ¦ [noid]   ÉCHEC palier 3 : Id 3747317649 |
| l605 |  ÉCHEC ShopMarkController éteint, aucun contour |
| l772 |  ERREUR dans une tâche : [string "client/Controllers/StoreInfoController.luau"]:270: BillboardGui « BB_StoreInfo_STORE_Z3_Electronique » : membre inconnu « M ¦ ÉCHE |
| l786 |  ÉCHEC SkillTree.LockCooldown() = 30 (trouvé 0) ¦ ÉCHEC verrou de 30 s (trouvé 0) ¦ ÉCHEC LockReadyAt = fin + 30 s (dans nil s) |
| l796 | banc l796 : 13 vérification(s), 2 échec(s) |
| l796v3 | banc l796v3 (Fortune Vault qui se casse en entier, L-796 v3) : 0 vérification(s), 2 échec(s) |
| l800 |  ÉCHEC verrou posé porte cassée (reste nil) ¦ ÉCHEC porte refaite ¦ ÉCHEC fenêtre de vol fermée |
| l801 |  ÉCHEC Lock : 4 niveaux, 60 à 150 s (trouvé 4 : 35, 40, 45, 50) ¦ ÉCHEC verrou de 150 s (trouvé 0) ¦ ÉCHEC verrou de 30 s (trouvé 0) |
| l806 |  ÉCHEC K0 vu à 15 studs : repéré, il part vers lui ¦ ÉCHEC K2 lâché dès le début de l'ouverture (nil s) ¦ ÉCHEC K4 il reprend sa ronde à la marche (10.00) sa |
| l816 |  [on]   ÉCHEC E1 allumé : aucun « +$X » créé à l'encaissement (2) |
| l821 |  [on]   ÉCHEC tuto, allumé : tirage gratuit sous ×10 exactement 56.4→2 79→3 90.3→4 96.5→5 99.999→5 |
| l821tier |  ÉCHEC : DEV, interrupteur coupé, tuto étape 6 : ×2 proposé comme avant |
| l824 |  ÉCHEC tuto fini : la même prise passe ¦ ÉCHEC Cy vole Dan ¦ ÉCHEC coupé : prise acceptée comme avant |
| l860 |  ÉCHEC Z3_RenneDore dans l'inventaire ¦ ÉCHEC un seul objet ajouté (pas de colis en plus) ¦ ÉCHEC GroupGift = true, GroupGiftClaimed = true |
| l873 |  ÉCHEC : fichier : ShortCorridor = false, ShortCorridorDev = true ¦ ÉCHEC : PROD (fichier) : Balance.ShortCorridor = false (vu true) ¦ ÉCHEC : PROD (fichier) : zone  |
| l882 |  ÉCHEC : Features : ligne attendue ^\sTutorialSecondBoxLuck = false, ¦ [on]   ÉCHEC fin du message (STEAL ANOTHER ITEM) : étape 0 ¦ [on]   ÉCHEC plus de tuto en cou |
| l884 |  ÉCHEC Day 7 : « Legendary Box » (lu : « Dragon Egg ») ¦ ÉCHEC membre : cadeau donné ¦ ÉCHEC 2e CLAIM : « already claimed », rien de redonné |
| l898 |  [alerte on]   ÉCHEC Bob prend la Canette de soda ¦ [alerte on]   ÉCHEC pseudo et nom de l'objet écrits comme avant ¦ [alerte on]   ÉCHEC ItemIcon = ICON_Z1_Canette |
| lockbutton |  ÉCHEC Curtain niveau 1 = 60 s (L-801) (trouvé 35) ¦ ÉCHEC verrou de 30 s (trouvé 0) ¦ ÉCHEC LockReadyAt = fin + 120 s (dans 0 s) |
| lockfor |  ÉCHEC verrou normal de 40 s : 30 s + 10 s de VIP (trouvé 0) |
| lockplus5 |  ÉCHEC niveau 0 : verrou de 30 s (trouvé 0) ¦ ÉCHEC niveau 0 : message « Shop locked for 30s! » (trouvé « rien ») ¦ ÉCHEC niveau 0 : recharge 120 s après la f |
| longlock |  ÉCHEC Ada : verrou de 30 s (trouvé 0) ¦ ÉCHEC Ada : « Shop locked for 30s! » (trouvé « nil ») ¦ ÉCHEC Ada : LockReadyAt = fin + 0 s (trouvé nil) |
| p1divers |  [armes coupee]   ÉCHEC T-539 vitrine de zone 1 : 15 PV en PROD (5) ¦ [armes coupee]   ÉCHEC T-539 vitrine de zone 1 : 15 coups aux poings, 8 à la ventouse (5, 3) ¦  |
| p1tuto |  [coupee/pur] ÉCHEC passe coupee : chaîne du tuto v7 et ses voisins à false (X et XDev, vue PROD) TutorialV4=true/true TutorialV5=true/true TutorialV5Fix=true ¦ [coup |
| promesses |  [serveur on]   ÉCHEC portage fini « InventoryFull » (les deux passes) ¦ [serveur on]   ÉCHEC rien rangé, message « inventory full » (les deux passes) ¦ [serveur |
| ragdollstate |  ÉCHEC R0 Features.RagdollStateFix = false (scénario batcatchoff) ¦ ÉCHEC R4 coupé : ragdoll de capture par-dessus celui de la batte (comme avant) ¦ ÉCHEC R5 coup� |
| ref1712rtbf |  [profils on]   ÉCHEC exclusions de Cantin (tsv) toutes lues fausses par le serveur (LockpickOnOpen) ¦ [profils on]   ÉCHEC I rechargé identique à la sauvegarde, hor |
| tailleminimum |  ÉCHEC F1 interrupteur : DisplayMinSizeFix = false (PROD), DisplayMinSizeFixDev = true (DEV) ¦ ÉCHEC F4 allumé dans le jeu DEV, coupé en PROD (valeurs du fichier) ¦ |
| tenuinfos |  [client off]   ÉCHEC O1 Item a1 : BB_HeldIncome comme avant ¦ [client off]   ÉCHEC O1 Item b1 : BB_HeldIncome comme avant ¦ [client off]   ÉCHEC O1 Item g1 : BB_Hel |
| treadmillgoal |  ÉCHEC : DEV : billboard copié sous PlayerGui et allumé ¦ ÉCHEC : posé sur le Board du tapis ¦ ÉCHEC : script retiré de la copie |
| tutoaudit |  ÉCHEC T2 : étape 7, 0 $, rien d'exposé ¦ ÉCHEC T2 coupé : comme avant, CollectCash sans flèche ¦ ÉCHEC T2 coupé : objet en inventaire : CollectCash sans flèch |
| tutodefend |  ÉCHEC T1 voleur en tuto : coup refusé ¦ ÉCHEC T1c voleur en tuto, en zone safe : coup refusé ¦ ÉCHEC T2 intrus en tuto : coup refusé |
| tutogift |  [pur] ÉCHEC Features : TutorialGiftMessage = false, TutorialGiftMessageDev = true ¦ [pur] ÉCHEC Config/Features chargé : éteint en PROD, allumé au DEV ¦ [pur] ÉC |
| tutogiftcoupe |  [tutov5 coupé] [pur] ÉCHEC Features : TutorialV5 = false, TutorialV5Dev = true ¦ [tutov5 coupé] [pur] ÉCHEC Config/Features chargé : TutorialV5 éteint en PROD, al |
| tutoguard |  ÉCHEC 0 Chase.V3 : HoldDistance 24, HoldSeconds 0,5, ReturnGain 1,5, ReturnSurplusFactor 2,5 ¦ ÉCHEC 0 Chase.V3 : HoldDistance 24, HoldSeconds 0,5, ReturnGain 1,5, Re |
| tutoguide |  ÉCHEC Features : TutorialSmashHint false (PROD) ¦ ÉCHEC Config/Features chargé : PROD éteint, DEV allumé ¦ ÉCHEC jeu PROD : repère éteint |
| tutov4 |  [pur] ÉCHEC Features : TutorialV4 = false, TutorialV4Dev = true ¦ [pur] ÉCHEC Config/Features chargé : TutorialV4 éteint en PROD, allumé au DEV ¦ [pur] ÉCHEC Tut |
| tutov5 |  [pur] ÉCHEC Features : TutorialV5 = false, TutorialV5Dev = true ¦ [pur] ÉCHEC Config/Features chargé : TutorialV5 éteint en PROD, allumé au DEV ¦ [pur] ÉCHEC Tut |
| tutov7 |  [pur] ÉCHEC Features : TutorialV7 = false, TutorialV7Dev = true ¦ [pur] ÉCHEC Config/Features chargé : TutorialV7 éteint en PROD, allumé au DEV ¦ [pur] ÉCHEC Tut |
| tutov7coupe |  [tutov5 coupé] [pur] ÉCHEC Features : TutorialV5 = false, TutorialV5Dev = true ¦ [tutov5 coupé] [pur] ÉCHEC Config/Features chargé : TutorialV5 éteint en PROD, al |
| v22hote |  ÉCHEC options.degager absent (coupé) ¦ ÉCHEC options.hote faux (coupé) ¦ ÉCHEC coupé : film arrêté par l'assert de la démo, comme avant (nil) |
| verroupiege |  ÉCHEC Eve, enfermée, prend la Canette de soda sur le présentoir 1 d'Ada ¦ ÉCHEC Eve porte l'objet volé (vol en cours chez Ada) ¦ ÉCHEC Eve dehors porte toujours  |
| vitrepnj |  ÉCHEC 0 Features : NpcWindowRegenDev allumé (DEV), NpcWindowRegen = false ici (PROD éteint) ¦ ÉCHEC 0 NpcWindowRegen.On() et StoreHeistService.Regen.On() = l'interr |
| vitres889 | banc vitres889 (barre de PV sur la vitre L-889, reflets L-869) : 0 vérification(s), 4 échec(s) |
| vitrine1612 |  ÉCHEC : dedans, coupe : vitrine visible comme avant ¦ ÉCHEC : en train de passer : meme etat ¦ ÉCHEC : 1,5 stud dehors (sortie en cours) : meme etat |
| volsimple |  ÉCHEC U1 PROD : les quatre à false (fichier) ¦ ÉCHEC V1 Guards.Alert.Range = 35 (25) ¦ ÉCHEC V2 zone de suivi Notice.Trot2xRange = 70 (50) |
| zone2easy |  ÉCHEC : fichier : Zone2Easy = false, Zone2EasyDev = true ¦ ÉCHEC : PROD coupé : zone 1 PV 15 (vu 5) ¦ ÉCHEC : PROD coupé : zone 2 Strength 10 (vu 2) |
| zonelight | ÉCHEC U0 GuardZoneLightDev à true dans le fichier ; GuardZoneLight à false (fichier) ¦ ÉCHEC Z1 coupé, zone 1 : portée commune (nil ; 0.000) ¦ ÉCHEC Z1 coupé, z |

Notes sur ce groupe : l467level et l911 ont aussi une enveloppe `pc1712-achats-*` verte faite par un autre agent ; longlock de même (`pc1712-achats-longlock`). j2j7, l884, l860 : DailyDragonEgg, GroupGiftItem et GroupGiftClaimCache (même remède que giftzone et freegift), plus d'autres écarts (texte du jour 1, Republish compté par le VIP). l806, zonelight, volsimple : vigiles (GuardZoneLight, GuardRoundPastGlass). lockbutton, lockfor, lockplus5, l786, l800, l801 : verrou (LockShopServerRange, L-801, VipAndX2Boosts). clement1412, zone2easy, l873 : interrupteurs croisés (Zone1WindowHP5, Zone2Easy, ShortCorridor) : chaque monde « coupé » doit remettre les trois.

## Dépôt : rouges aussi sur la copie d'avant (autre cause)

| Banc | Cause constatée |
| --- | --- |
| l789, l894, unboxcinemav2 | attendent `XDev = true` alors que RevealOnCrate, UnboxChestV5, CrateEachReveal, UnboxCinemaV2 sont `false / false` (Réserve) : rouges d'avant l'alignement |
| clement1412 | en plus de l'alignement : `FreeGiftAutoOpenDev = true` attendu, il est `false / false` |
| cinemav22, ref1712exist | sur l'arbre réel : attentes « UnboxCinemaV22 éteint en PROD » et passe coupée par …Dev seul (alignement) ; sur ma copie d'avant, la partie « comparaison » manquait de la démo (copie sans `docs/`), donc pas concluant de ce côté |

## Notes (hors dépôt) : rouges sur f9e8663e, verts sur la copie d'avant (122)

Tous : attente périmée par l'alignement ou les Ids, non mis à jour.

a08 a105 a107 a112 a116 a118 a121 a123 a124 a126 a135 a142 a149 a151 a157 a159 a16 a165 a169 a173 a175 a177 a194 a197 a199 a20 a202 a208 a216 a219 
a230 a241 a247 a25 a259 a261 a266 a28 a284 a285 a29 a295 a30 a300 a303 a309 a319 a32 a34 a35 a36 a408 a423 a426 a431 a432 a44 a443 a465 a467 a469 
a471 a476 a485 a487 a49 a504 a506 a517 a520 a524 a53 a531 a535 a597 a598 a599 a60 a61 a62 a64 a67 a70 a71 a81 a84 a85 a96 a98 a99 adminonglets 
adminprod arbrebonus arbrelisible auras autopop botshop chaseexit close cone crochetage echecsilencieux etats l440 l602 l603 l610 l616 l617 nav 
prodmode remotes2 robrules safeline sonpass trails21 trot tutov3 unevitrine vigile0812 volsave serverluckkeep 

Dont, dans la liste prioritaire : serverluckkeep, a247, a520, l440 (achats, argent). Motifs relevés : a247 nombre de produits en vente (catalogue L-950 et 11 produits du 17/12) ; a520 FastOpen qui n'est plus « antivol ÷ 2 » ; l440 « trail pas équipé » (AutoEquipFastestTrail) ; serverluckkeep lectures du crédit et « crédit laissé pour un serveur qui la vend » (à relire en premier : c'est le seul de la liste dont je n'ai pas vu le détail).

## Notes : autres causes (rouges aussi sur la copie d'avant)

| Banc | Motif | Historique |
| --- | --- | --- |
| a154, a411 | remote attendu « en fin de Net/Definitions » : des remotes plus récents le suivent | verts jusqu'à 0fddd1ec |
| a312 | contrat UI : `Screens.UI_LockTrap` | vert jusqu'à 0fddd1ec |
| a440 | « règles dev » 7 échecs | vert jusqu'à 0fddd1ec |
| pc-steal | garde-fou : nombre d'appels `ScaleTo` côté client changé | vert jusqu'à 0fddd1ec |
| profils | exclusions de Cantin (LockpickOnOpen), profil rechargé : 5 écarts | sauvegardes : à relire en priorité |
| a09, a290, a446, a451, a473, a593 | déjà rouges à 0fddd1ec, avant l'alignement (marqueurs d'animation, contrôleurs d'écran, contours, ouverture v5) | rouges anciens |
| a486 | partie « chance » arrêtée avant la fin, 19 échecs dans « modules » | rouge sur ses 5 derniers lancements (dont d6d8c02d) ; touche l'économie et la chance : à relire, peut dépendre du recalage de la chance en cours |
| a31 | Reel.luau supprimé : SAUTÉ (DESACTIVE sur la copie), ECHEC_JEU sur l'arbre réel | à passer en SAUTÉ |
| prodcheck | SUCCES sur l'arbre réel | sorti des rouges |
