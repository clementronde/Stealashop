# Reclassement par critère (17/12) : texte d'avant des fiches changées

Règle permanente de Cantin du 17/12 (CLAUDE.md « Humain ou banc »). Fiches réduites ou retirées après vérification indépendante (`agents/tests-1712-criteres/verif.md`, `applicable.tsv`) ; preuves : bancs SUCCES sur l'arbre src a9da30ee. Texte d'avant gardé ici (aucune preuve historique supprimée).

## T-072 (RÉDUIRE)

- T-072 | Ironix, seul | Invitation du noob (L-168, a160) : sur un vrai client (jeu publié), entre dans la zone du noob → l'invitation Roblox s'ouvre, une seule fois par entrée. Vu par Claude : zone vue par le serveur, aucune erreur ; dans Studio, rien ne s'ouvre.

## T-116 (RÉDUIRE)

- T-116 | Ironix, seul | Retard réseau du vigile (L-193, a193) : avec `ChaseDebug`, compare le ping que la sortie écrit (`GetNetworkPing`) avec celui de Shift+F3 ; s'il vaut l'aller-retour (le même chiffre), passe `Config/Chase.LagPingFactor` à 1. Pas vu en Play par Claude.

## T-275 (RETIRER)

- T-275 | Cantin ou Clément, téléphone | Changement rapide d'objet en main (fusion96-97, a276). Sur téléphone, change plusieurs fois d'objet tenu, vite, comme en jeu normal : aucun refus. Déjà vérifié par Claude au Play : 12 demandes d'un coup, 6 passent et le reste est refusé ; 5 changements espacés de 0,7 s passent tous.

## T-276 (RÉDUIRE)

- T-276 | Cantin ou Clément, PC | Foule figée hors de l'écran (fusion96-97, a281, perf). Pendant un braquage, tourne vite la caméra puis reviens vers la foule : personne ne reste figé au bord de l'écran. Déjà vérifié par Claude au Play : à 143 studs, 24 membres sur 24 en pause ; de près, aucun.

## T-280 (RÉDUIRE)

- T-280 | Cantin, place publiée, compte de 13 ans ou plus | Notifications Roblox (fusion96-97, a410), après la création des 3 Notification Strings, du secret et d'« Allow HTTP Requests » (L-309) : accepte la demande après 4 min de jeu, quitte le jeu et fais-toi voler un objet par un 2e compte pendant que la fenêtre n'est pas au premier plan : une notification Roblox arrive. Déjà vérifié par Claude au Play : en Studio, rien ne part (« (Studio, pas envoyé) »).

## T-376 (RÉDUIRE)

- T-376 | Cantin, jeu TEST « Steal a shop [TEST] » (GameId 10778712931) | Jeu TEST traité comme le DEV, achats coupés (a500, `Config/GameEnv`) : avec un profil neuf, les nouveautés du DEV sont là (catalogue v3, nouveaux gains de la table 2, objet du tuto). La boutique Robux est visible, chaque carte affiche « Not available in test » à la place du prix, et un clic n'ouvre aucune fenêtre Roblox. Aucun badge n'est reçu, et la sortie n'a aucune erreur d'achat. Claude a vérifié au banc a500 (322 contrôles : détection DEV, TEST et PROD par GameId simulé, Pick = 0, aucun reçu accordé sur TEST) et aux bancs ciblés (54 bancs, typecheck inchangé). a501 : sur TEST, les profils sont dans `PlayerData_TEST_20261126` et les classements portent le suffixe `_T20261126` : un testeur qui avait déjà joué sur TEST repart de zéro, et les classements du TEST sont vides au départ (banc a501, 156 contrôles). Pas joué : rien sur le jeu TEST lui-même.

## T-500 (RÉDUIRE)

- T-500 | Cantin, PC, jeu DEV | Capture du vigile seulement au contact (Cantin 28/11 ; interrupteur `ChaseContactReachDev`) : en zone 1 puis en zone 3, prends un objet et laisse-toi rattraper en courant, arrête-toi net ; puis tourne à côté du vigile et fonce-lui dessus → la capture n'arrive qu'au contact, jamais à un pas d'écart, et le vigile ne s'arrête plus à environ 3 studs devant toi. Vu par les bancs (a443) : à 3,5 studs pas de capture, à 2 studs capture. Si c'est bon : `ChaseContactReach` peut s'allumer en PROD.

## T-552 (RÉDUIRE)

- T-552 | Cantin, PC, jeu DEV | Poursuite plus serrée sous le panneau (`ChaseCloseFactorDev`, Chase.V3.CloseFactor 2) : en zone 6 avec environ 20T de Speed (panneau à 30T), vole un objet et fuis tout droit vers la safe → le vigile se rapproche environ 2 fois plus vite qu'avant et t'attrape avant la safe ; au panneau et au-dessus, rien ne change (il garde son écart). Refais-le dans une autre zone, avec le même rapport de Speed. Pas encore joué par Claude ; bancs a443, a599 et a595 verts.

## T-582 (RÉDUIRE)

- T-582 | Cantin, PC, jeu DEV | Braquage sans chrono, ressenti de la musique (`HeistNoTimerDev`, avec `StoreStealthDev`) : reste plusieurs minutes dans un magasin après la casse → dis si `MUS_Heist` et la respiration en boucle sont de trop. Logique vérifiée par banc heistnotimer (« POLICE IN 8s » puis plus de chrono HEIST, musique du 1er coup jusqu'à la sortie, arrêt à la capture ou à la sortie).

## T-593 (RÉDUIRE)

- T-593 | Cantin, PC, jeu DEV, de jour | Ronde fluide du vigile (`GuardPatrolSmoothDev`, Cantin 06/12 : « le garde ne marche pas fluidement dans le magasin quand il patrouille ») : regarde 1 minute le vigile d'un magasin de zone 1 → il marche sans à-coups, ne s'arrête qu'environ un point sur 3, pivote doucement (vers la vitrine puis vers le point suivant) et repart sans glisser. Puis `/feature GuardPatrolSmoothDev off` → l'ancienne ronde revient (arrêt à chaque point, petit glissement vers la vitrine, demi-tour d'un coup). Seul effet de jeu : il regarde moins souvent vers la vitrine. Ajout 08/12 (`GuardReturnSmoothDev`) : fais-toi attraper dehors sans objet, puis regarde-le revenir vers sa réserve → marche continue, sans saccade (couvert aussi par T-630 point 5). Vérifié par Claude : banc rondefluide (54 vérifications : coupé 22 % du temps en marche, 6,1 studs entre deux arrêts, pivot de 114° en une image ; allumé 44 %, 17,7 studs, 4° par image, aucun glissement), bancs l602, l616, cone, tutov3 verts, typecheck nouveau 0 et ancien 25 ; rien vu en Play.

## T-597 (RÉDUIRE)

- T-597 | Cantin, PC, Studio DEV, Supérette de jour | Déplacement des vigiles V2 (`GuardNavV2Dev`, Cantin 06/12) : barre de commande serveur `workspace:SetAttribute("GuardNavCourse", true)` → repères numérotés au sol dans la Supérette et chemin du vigile en boules. Parcours avec `on` seulement (Cantin 15/12 : l'ancien déplacement n'est plus en service, 5 min au lieu de 15) : (1) départ dans l'allée extérieure ; (2) longe le rayon A ; (3) angle droit devant `Shelf_A_EndA` ; (4) cache-toi 1 s dans l'allée centrale ; (5) réapparais devant le bout du rayon ; (6) sors par la vitrine. Puis la même chose à vitesse max, puis sors et attends devant le rideau baissé. Attendu (on) : le vigile prend le virage sans pousser contre le meuble, sans demi-tour au milieu du détour, repart dès qu'un passage s'ouvre, traverse le rideau tout droit ; si tu montes sur un rayon puis redescends, il reprend sans téléportation ni capture à travers le meuble. Relevé : une ligne `[GuardNav]` dans la sortie à la fin de chaque poursuite ou inspection (temps bloqué, recalculs, demi-tours, poussées) et le total dans l'attribut `GuardNavTotal` du Workspace (`GuardNavReset` le remet à zéro) : écris « check » après chaque passage, Claude compare off et on. Vérifié par Claude : banc nav (152 vérifications ; parcours `Shelf_A_EndA` : 7 MoveTo sur 42 coupaient un meuble avant, 0 sur 50 après ; voleur sur un rayon 3 s : poussé 2,77 s et 10 calculs avant, 0 s et 5 calculs après ; rideau traversé en 0,35 s), 15 bancs du vigile verts, typecheck nouveau 0 et ancien 25 ; rien vu en Play.

## T-600 (RÉDUIRE)

- T-600 | Cantin, PC, jeu DEV | Image claire une fois l'objet pris (`StealthLightOnCarryDev`, Cantin 06/12 : « quand on a récupéré l'item après un colis, il ne faut plus que le magasin soit noir à l'intérieur ») : entre dans un magasin PNJ (image sombre), ouvre un colis, prends l'objet → l'image s'éclaircit en fondu et reste claire tant que tu portes l'objet, même dans le magasin ; le cône du vigile reste visible. V0 : tout objet porté éclaircit l'image, même venu d'ailleurs. Vérifié par Claude : bancs cone (107 vérifications, allumé et coupé), l616, tutov3, heistnotimer, a442 verts, typecheck nouveau 0 et ancien 25.

## T-608 (RÉDUIRE)

- T-608 | Cantin, Studio DEV, Supérette de jour (Cantin joue, Claude lit les logs) | Bout du cône et seuil du magasin (`GuardConeEdgeFixDev`, suite de T-604) : `workspace:SetAttribute("GuardNoticeLog", true)` ; (1) frôle le bout du cône (vers 35 studs du vigile) → il te repère sans retard (log « marge de portée ») ; (2) vitrine cassée, reste éclairé sur le seuil devant l'entrée (à moins de 6 studs, côté rue) → la jauge monte et il te repère (log « seuil ») ; avec l'objet volé au seuil → poursuite tout de suite, comme dedans (V0) ; écris « fini », Claude lit les logs. Vérifié par Claude : banc trot (451 vérifications, scénarios seuil et seuilcoupe), cone, l602, heistnotimer, nav, rondefluide, tutov3, skiptuto, unevitrine, a486, sonsclient, a599 verts, l616 (360) et a518 (267) verts, typecheck nouveau 0 et ancien 25.

## T-630 (RÉDUIRE)

- T-630 | Cantin, Studio DEV, Supérette de jour puis la rue (Cantin joue, Claude lit les logs au mot « fini » ; relance le Play) | Vigile du 08/12, parcours unique (remplace T-624 ; `ChaseFaceThiefDev`, `GuardLostSearchDev`, `GuardStoreCatchDev`, `ChaseCloseSmoothDev`, `GuardReturnSmoothDev`, `GuardSignsV2Dev`, `GuardRunUnstickDev`, `GuardStoreExitStopDev`) : (1) entre dans la Supérette → loupe au-dessus du vigile ; montre-toi dans sa lumière → « ! » rouge, il court droit sur toi ; cache-toi derrière une étagère → « ? » rouge qui se vide en 3 s, il court au dernier endroit vu et cherche ; reste caché → loupe, il reprend sa ronde ; (2) mets une étagère entre toi et lui → il la contourne, ne reste pas collé ; (3) repéré sans objet, sors du magasin → il s'arrête à la porte, sans animation d'épuisement, le grillage se ferme pour toi ; (4) vole un objet, fais de petits zigzags sur la route → il ne pivote plus et ne freine plus ; un vrai crochet, large puis serré → il prend l'intérieur ; reviens droit sur lui → il te coupe la route et t'attrape ; son corps te regarde toujours ; (5) fais-toi attraper dehors et regarde-le revenir → marche fluide. Relevés : `[VigieRegard]`, `[VigieSignes]`, `[VigieBlocage]`, `[VigieSortie]`, `[VigieOscillation]`, `[VigieRetour]`. Déjà vérifié par Claude : banc `vigile0812` (539 contrôles) et 16 bancs du vigile verts, typecheck.

## T-653 (RÉDUIRE)

- T-653 | Cantin, Studio DEV (Play Solo) | Rideau après un vol dans les navires (zone 2) et les magasins de Noël (zone 3) (`ShutterFallbackLookDev`) : après avoir pris un colis et être sorti, un rideau métallique gris tombe devant la vitrine chez toi seul, et tu ne butes plus contre un mur invisible ; il remonte à la fin ; en zone 1, le rideau de Clément ne change pas. Déjà vérifié par Claude (banc a318) : habillage seulement sur un rideau transparent, modèle d'origine intact, interrupteur coupé = comme avant. **Depuis L-690** : sur ces 4 magasins, c'est la herse de bois (navires) et le rideau à lattes enneigé (Noël) qui tombent, plus le gris de secours.

## T-655 (RÉDUIRE)

- T-655 | Cantin, PC, Studio DEV | Barre de PV des vitrines (`WindowHPScaleDev`, L-678) : sur les magasins PNJ, la barre agrandie de Clément (environ la moitié de la vitrine) se lit depuis la rue ; sur les boutiques des joueurs, elle revient petite (environ 9 × 1,4 studs) et ne dépasse pas la vitre ; camion et Fortune Tower : barre lisible, pas énorme. Déjà vérifié par Claude (banc l610) : taille selon la largeur de la vitre, bornes, portée, interrupteur coupé = comme avant.

## T-656 (RÉDUIRE)

- T-656 | Cantin, Studio DEV (Play Solo) | (refait le 10/12 : freinage en courbe, le corps ralentit peu à peu et s arrête vers 100 studs, plus d arrêt net) Ragdoll plafonné (`RagdollCapDev`) : fonce droit sur le vigile et fais-toi attraper plusieurs fois ; tu ne pars plus à plus de 100 studs environ (avant : jusqu'à 337 studs de glissade) ; les projections normales gardent la même allure ; la sortie montre `[RagdollCap] … arrêté` quand le plafond coupe. Juge si 100 studs est encore trop. Déjà vérifié par Claude (banc ragdollcap, 3 mutations rouges) : plafonds 230 studs/s à l'horizontale, 60 vers le haut, arrêt à 100 studs, capture et batte, interrupteur coupé = comme avant.

## T-674 (RÉDUIRE)

- T-674 | Cantin, jeu DEV (`StealthZoneDimDev`) | Assombrissement moins fort en zone pirate : entre dans un magasin de la zone 2 puis dans un de la zone 1 ou 3 → l'image de la zone 2 est environ 20 % moins sombre (moins grise, moins bleutée) ; même fondu. Trop ou pas assez : un seul réglage, `Config/Guards.Stealth.DarknessByZone[2]` (0,8).

## T-677 (RÉDUIRE)

- T-677 | Cantin, Studio DEV, profil à la Speed recommandée de la zone 2 (`ChaseResumeCalmDev`, `GuardReturnThroughShutterDev`, `CatchThrowForwardDev`) | Poursuite, bugs du 10/12 : (1) fais-toi attraper, reprends l'objet tombé → le vigile repart 1 s après, à peu près à ta vitesse, sans bond ; (2) après une capture dans la rue → il rentre à pied jusqu'à sa réserve (il traverse le rideau baissé) et ne disparaît plus sous tes yeux ; (3) fais demi-tour vers lui et fais-toi attraper → tu es projeté loin de lui, jamais vers lui ni derrière lui. Note l'heure de la vidéo si ça coince.

## T-720 (RETIRER)

- T-720 | Cantin, Studio DEV (`UnboxOddsCountUpDev`) | Cote du défilé (L-755.1) : ouvre un colis de rayon en zone 3 ou plus : le « 1 IN N » monte sans arrêt, ne se répète jamais d'un objet au suivant, ralentit à la fin et finit sur la cote de la carte.

## T-721 (RÉDUIRE)

- T-721 | Cantin, Studio DEV (`StoreSpeedEaseDev`) | Entrée d'un magasin à pleine vitesse (L-755.2) : la vitesse descend en douceur (environ 0,3 s), sans à-coup ; même douceur en ressortant.

## T-724 (RÉDUIRE)

- T-724 | Cantin, Studio DEV (`VigieTPLog` pour lire) | Vigile qui ne se téléporte plus à la capture (`ChaseCatchHoldFixDev`) : `workspace:SetAttribute("VigieTPLog", true)`, fais-toi attraper après un demi-tour : aucun saut du vigile à l'écran ; la sortie `[VigieTP]` finit par « 0 SAUT » (Claude lit les logs au mot « fini »).

## T-725 (RÉDUIRE)

- T-725 | Cantin, Studio DEV (`ChaseMusicOnSpottedDev`) | Musique du vol : prends un objet sans être vu : la musique de fond continue ; fais-toi repérer : la musique du vol part ; sème le vigile : retour au fond.

## T-738 (RÉDUIRE)

- T-738 | Cantin, DEV | Coups refusés sans effet (RefusedHitNoFx) : frapper une 2e vitrine pendant la 1re (« Finish the window »), frapper pendant un braquage (« greedy »), frapper depuis la zone safe, frapper la porte d'une boutique dont on vient d'être sorti (« rob again in 60s ») : geste seulement, ni son d'impact, ni éclats, ni secousse ; les coups valides gardent leur ressenti.

## T-768 (RÉDUIRE)

- T-768 | Cantin, DEV (`GuardStoreSpeedMatch`) | Vigile dans le magasin (L-795) : fais-toi poursuivre dans un magasin → il ne te rattrape pas en sprintant ; dehors, il reprend sa vitesse. Déjà vérifié par Claude en Play le 14/12 : dans le Kiosque, vigile 36,8 pour ta marche 40,0, il ne te rattrape pas. Reste : « dehors il reprend sa vitesse » avec un objet, ressenti. |

## T-800 (RÉDUIRE)

- T-800 | Clément, PC et téléphone, DEV (`FeedbackKind`) | Boîte aux lettres bug ou idée (L-858) : rendu des boutons BUG et IDEA et de l'anneau doré `SelectRing` (aucun banc sur le client). Logique vérifiée par bancs l858 et feedback (tag `[bug]` ou `[idea]` lu par `/feedback`, SEND sans choix, message de 298 emojis). Sans `Window.BugButton` et `Window.IdeaButton` dans `UI_Feedback`, tout part en idée. Note : en PROD, la map n'a pas les 7 `ENV_Hub_Mailbox` (tag `FeedbackBox`) ni `UI_Feedback` : à publier avec la map.

## T-815 (RÉDUIRE)

- T-815 | Cantin, DEV, compte en tuto (`TutorialGuardNoCatch` ; Cantin 14/12) | Vigile du tuto qui « fait semblant » : casse la vitrine de la zone 1, prends l'objet, sors → le vigile court jusqu'à toi puis reste derrière à distance fixe sans jamais t'attraper ; arrête-toi 5 s (il s'arrête à environ 10 studs, sans te toucher ni te pousser), repars, fais demi-tour vers lui (pas de capture). Puis, avec un compte qui a fini le tuto, même vol en zone 1 → attrapé comme avant. Vérifié auto : banc tutoguard (vrai GuardService, réseau simulé : jamais attrapé, 10 studs tenus, hors tuto attrapé, coupé = avant). Reste le ressenti : distance à l'écran en course (~20 studs au banc) et à l'arrêt, vigile figé quand tu t'arrêtes. Distance réglable : `Config/Guards.TutorialHold.Distance`. 17/12 (L-957) : début joué par le Claude de Clément dans le LAB v346 (jusqu'à RUN!, vu deux fois), capture non confirmée ; reprendre au Mini Mart et vérifier l'arrêt à 10 studs pendant 5 s. |

## T-821 (RÉDUIRE)

- T-821 | Clément, DEV (`RewardsIcons` ; L-862, L-864) | Récompenses et icônes : ouvrir Récompenses, onglet temps de jeu, prendre une case → la coche `ClaimedBadge` de son repère apparaît (et seulement celle-là ; le repère 7 n'a pas de coche dans le DEV) ; la case 1 h montre la soucoupe 3D (`OBJ3D_Z5_SoucoupeVolante`), la page Free Gift le renne (`OBJ3D_Z3_RenneDore`) ; icônes BoxLuck et Offline Time dans l'arbre. Vérifié auto : banc recicones (rouge sur la base, coupé = avant), 18 bancs voisins verts sur main ; noms relus dans le DEV par MCP (repères sous `Progress.Track`, les deux `OBJ3D_*` présents). Reste le rendu. |

## T-824 (RÉDUIRE)

- T-824 | Cantin, puis Clément (rendu), DEV (`VanCountdown`) | Décompte du fourgon blindé : « NEXT ZONE IN Ns » sous « ZONE n » et « LAST ZONE! » se lisent de près et de loin (police, largeur). Logique vérifiée par banc vandecompte (20 : une seconde à la fois, reprise à la zone suivante, dernière zone, coupé = texte fixe).

## T-827 (RÉDUIRE)

- T-827 | Cantin, DEV, gros Speed (`ChaseSprintRestore` ; bug de Cantin du 14/12 : les vigiles ne sprintaient plus) | Ruée du vigile au départ : zone 2 avec beaucoup de Speed, puis zone 3 sous le panneau → le vigile fonce vers toi dès qu'il sort, puis tient l'écart ; après une capture et une reprise de l'objet, pas de téléportation ni de bond. Cause : le plafond de `ChaseResumeCalm` (10/12) s'appliquait à toute la poursuite, plus seulement aux reprises (aussi en PROD). Vérifié auto : banc sprintdepart (ruée 140,7 au départ, écart ramené en 1,4 s ; coupé = le défaut d'aujourd'hui ; reprise sans bond). Si OK : `ChaseSprintRestore = true` en PROD, à chaud (`/feature`, il est dans `LiveFeatures.Hot`). |

## T-834 (RÉDUIRE)

- T-834 | Cantin, DEV, fourgon blindé, map courte, `VanRouteEndDev` | vérifié auto : banc fourgon1412 (trajet de x 46,15 au mur de fin moins l'avant, x 1 272,3, mesuré dans le DEV ; coupé = d'arche à arche), bancs du fourgon verts. À jouer (admin « Van ») : le fourgon part de l'entrée du couloir sans dépasser dans le hub, traverse les 6 zones et va jusqu'au bout de la zone 6 (arrêt juste avant le mur « NEW ZONE ») ; la jauge garde ses paliers de 25 s ; sa vitesse (8,2 studs/s) te convient-elle ? |

## T-835 (RÉDUIRE)

- T-835 | Cantin, puis Clément (rendu), DEV, fourgon blindé (`VanGaugeDecimalsDev`, `VanTooWeakDev`) | En zone 6 avec une arme faible : la jauge en centièmes et le message rouge « TOO WEAK FOR ZONE 6! EASIER IN 14s » se lisent bien (taille, place au-dessus de la jauge). Logique vérifiée par banc fourgon1412 (« 42.37 % », message sous 0,3 % chez le frappeur seul, décompte, 3 s, au plus une fois toutes les 6 s, arme forte sans message, coupé = rien).

## T-837 (RÉDUIRE)

- T-837 | Clément (rendu), DEV (`UpgradesBestTag` ; L-801) | Écran UI_Upgrades v4 : rendu de l'étiquette BEST, du contour doré si `BestOutline` est posé (nom proposé par le code, à confirmer) et de « MORE UPGRADES COMING SOON » sous les lignes d'un onglet qui en a moins de 4. Logique vérifiée par banc l801b (34 : une seule BEST par onglet, la moins chère payable, jamais à 0 $, passe à la suivante après l'achat, coupé = avant).

## T-844 (RÉDUIRE)

- T-844 | Cantin, PC puis téléphone, DEV (`AdminAnnounceBig` ; L-895) | Panneau admin, annonce de 70 signes (71 refusée) puis courte : texte lisible, environ ×2,8 sur PC, 3 lignes au plus, voile qui s'efface avec l'annonce. Déjà vérifié au banc poses2417 et adminannounce. |

## T-845 (RÉDUIRE)

- T-845 | Clément, DEV (`ChanceHeadingTitles` ; L-583) | Boutique Robux, Détails des chances : les titres « ITEM RARITY », « BOX ON SHELF » et Now / After buying (Chance pour la caisse) sont bien placés au-dessus des colonnes. Logique vérifiée par bancs l884 (pilule « I LIKED IT » et croix : chacune son action, une seule fois) et l885 (textes des titres). Reprend aussi T-637 (tri du 15/12).

## T-848 (RÉDUIRE)

- T-848 | Cantin, DEV, après la pose de `LockButton` par Clément (`ShopLockFloorButton` ; L-906) | Marcher sur le bouton au sol de sa boutique : il se déclenche au vrai contact du pied, et le Timer affiche « Locked 23s » puis « Ready in 1:42 ». Logique vérifiée par banc lockbutton (66 : même durée et recharge que le bouton d'écran, 2e joueur sans effet).

## T-850 (RÉDUIRE)

- T-850 | Cantin, DEV (`BubbleSevenPaid` ; Clément 14/12) | Tapis : la bulle ×5 reste gratuite, la ×7 coûte 2 R$ (produit Bubble7 créé le 15/12, DEV 3746305060) ; en courant sur le tapis, la ×7 apparaît et son achat par la vraie fenêtre Roblox donne l'effet (C2 : achat). Logique vérifiée par banc bulle7 (93 : tirage, prix, ×7 absente sans produit, vol chez un joueur en 2 s `StealHoldLonger`).

## T-859 (RÉDUIRE)

- T-859 | Cantin, deux joueurs, DEV (`LongLockFactor`, `LockNoGap` ; L-901) | Avec le gamepass FastOpen : le verrou dure 2 fois plus (35 → 70 s avec Lock niveau 1 ; VIP + pass = 80 s) ; sans le pass : comme avant. Après la fin d'un verrou, on peut le relancer tout de suite, mais seulement à la main (bouton d'écran ou bouton au sol en marchant dessus ; rester immobile dessus ne le relance pas). Déjà vérifié au banc longlock (122 vérifications). |

