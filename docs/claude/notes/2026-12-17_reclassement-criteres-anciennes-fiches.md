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


# Second passage (lots 1, 2, 3, 5, 7 refaits ; seconde vérification indépendante `verif2.md`, `applicable2.tsv`)

## T-047 (RÉDUIRE)

- T-047 | Ironix, seul | Saut de Glitch porté (vague 38, L-131) : prends un objet avec la mutation Glitch (porté sur la tête), puis regarde un objet Glitch animé exposé → toutes les secondes environ, il fait un petit saut net, sans tremblement du portage ni de l'idle ; ses décalques restent à leur place pendant le saut (L-150 question 2). Pas joué par Claude : c'est un jugement de rendu (logique vue au banc a125).

## T-082 (RÉDUIRE)

- T-082 | Ironix, seul | Rendu de `BB_Carry` (L-170, a158) : porte un objet de taille Tiny, puis Big, puis un objet Rainbow → le billboard et l'arc-en-ciel restent lisibles et bien placés. Pas recouvert au banc par a171.

## T-384 (RÉDUIRE)

- T-384 | Clément ou Cantin, jeu DEV | Colis, poids et mutations (L-444) : ouvre 20 colis Communs en zone 2 sans chance achetée : n'en voir aucun au-dessus du Commun est normal (environ 15 % de chances d'en voir un ; critère réécrit le 16/12, la distribution est vérifiée par Claude : 200 000 tirages par les vraies fonctions, conformes à Config, `agents/tests-1612/verifs-claude-1612.md`). Compare deux objets de même rareté, un léger et un lourd → le lourd rapporte nettement plus. Pour un objet lourd ou muté, le $/s est le même sur la carte d'ouverture, sur le rayon, en main, porté et exposé. Une mutation tirée se voit sur l'objet (nom, effet) et augmente son $/s. Déjà mesuré par le Chef de projet en Edit le 27/11 (avant le changement) : parts de rareté, facteurs du poids, 13,5 % de mutations sur 20 000 tirages. (repris de T-373 et T-377) le $/s est sans décimales partout, total du HUD entier compris ; sur la carte « ITEM SECURED! », un objet muté ou lourd sorti d'un colis puis un objet volé à un joueur affichent le même $/s que l'objet une fois exposé.

## T-451 (RÉDUIRE)

- T-451 | Cantin, jeu DEV (panneau admin d'a527 disponible) | Compteur de chance par paliers (L-442, a523) : donne-toi une très grosse chance (admin : ServerLuck ou potion, jusqu'à ×1 000 000), puis ouvre un colis : le compteur « ×N LUCK » au-dessus du colis passe en K, puis M et B (« ×13.0K LUCK », « ×2.5M LUCK »), et sa couleur ou son style change à chaque palier ; les lignes « 1 IN N » aussi (« 1 IN 33K »). Vu par Claude (Play du lot 3) : « ×13.0K LUCK », « 1 IN 33K ». Reste : M, B et T, et le rendu des paliers (après les vrais `MinLuck`, L-441). **Mise à jour 08/12** : le panneau admin existe : jouer M, B et T ; luck affichée à l'échelle de la zone (`ZoneLuckScale`, T-535).

## T-542 (RÉDUIRE)

- T-542 | Cantin, PC, jeu DEV | Carte de révélation v2 (L-568, `RevealCardV2Dev`) : ouvre un colis → les lignes de la carte apparaissent une par une dans l'ordre (rareté, nom, NEW!, revenu, cote, mutation, poids), chacune avec un petit pop ; NEW! (en or) seulement pour un objet que tu n'as jamais eu ; la carte ne recouvre plus le haut de l'objet ; à partir de Rare, le HUD (dont les messages) se cache un instant au moment fort (Rare 0,3 s … Secret 1,5 s), jamais pendant une poursuite. À jouer avec T-629 (séance D) : avec `UnboxSmokeClearDev` la fumée de l'éclatement dégage le centre dès le premier objet, sans cacher le défilement ni la carte (V0 : décoratif et local). Vérifié par Claude : banc a591 (37 vérifications) et 44 bancs de l'ouverture.

## T-544 (RÉDUIRE)

- T-544 | Cantin, PC, jeu DEV | Voile de rareté et compteur v2 (L-567, `RarityVeilDev`, `UnboxCounterV2Dev`) : ouvre plusieurs colis → pendant les coups, le compteur « ×N LUCK » monte en continu (un chiffre à chaque image, jamais vers le bas), le trèfle collé au texte, la bulle seulement au changement de palier, le compteur grossit avec la caisse ; à l'éclatement d'un colis Rare ou mieux, les bords de l'écran se teintent de la couleur de la rareté puis s'effacent (rien tant que l'image de Clément n'est pas publiée). Vérifié par Claude : valeur finale du compteur identique à avant sur 64 cas (zones 1, 3, 6 ; luck ×1 à ×8), 23 bancs de l'ouverture.

## T-586 (RÉDUIRE)

- T-586 | Cantin, PC, jeu DEV | Luck des colis du camion (`TruckBoxZoneLuckDev`) : casse un camion de zone 4 et ouvre un colis → le compteur « ×N LUCK » monte jusqu'au même ordre de grandeur qu'un colis de rayon de zone 4 (environ ×1M ou plus), couleur de palier comprise ; même chose pour un colis du fourgon. Pas de « 1 IN N » sur ces colis (il faudrait un élément `Odds` dans `BB_Item`). Vérifié par Claude : banc luckcamion (5 808 vérifications) et 17 bancs de l'ouverture.

## T-606 (RÉDUIRE)

- T-606 | Cantin, PC, jeu DEV | Poids pour tous les colis, rendu et arbitrage (`WeightAllBoxesDev`) : gagne un cadeau lourd (500 kg et plus) dans le hub → la scène reste lisible, la taille Huge ou Colossal se voit ; dis si c'est voulu qu'un objet offert rapporte en moyenne bien plus qu'avant (×11,6 en moyenne, ×1,26 en médiane, calcul sur les paliers). Logique vérifiée par bancs poids, a526, a521, roll, a462, a527, fourgonbb (poids tiré pour la roue, le temps de jeu, le camion et la caisse exclusive ; même poids sur la carte, la barre et le présentoir ; interrupteur coupé = comme avant).

## T-610 (RÉDUIRE)

- T-610 | Cantin, PC, jeu DEV | Poids sans plafond (Cantin 07/12 : « c'est infini ») : (1) ouvre une dizaine de colis → certains objets dépassent 10 000 kg (`WeightTailDev` : environ un quart à 20 000 kg ou plus, 1 % à 100 000 kg ou plus ; forme prévue le 28/11, à confirmer) ; l'étiquette et la carte affichent le poids en K, M ou B kg (à savoir : la carte de l'ancienne ouverture écrit encore « 3 000 000 kg » au lieu de « 3M kg ») ; taille Titan ou Cosmic gardée ; (2) quitte et reviens : même poids, même taille, même revenu (avant, tout objet au-delà de 10 000 kg était ramené à 10 000 kg au chargement) ; (3) fais une renaissance : la télémétrie envoie l'argent réellement retiré. Vérifié par Claude : bancs poids (254 vérifications : profil chargé, sauvegardé, rechargé à 50 000 et 3 000 000 kg), a528a (268), a597, a164, a203, a49, a486, a521 verts, typecheck nouveau 0 et ancien 25. Repris de T-493 (16/12) : un objet de 60 000 kg est TITAN et de 120 000 kg COSMIC ; « 10K kg » et « 1M kg » sur le billboard et la barre d'objets ; un objet ne dépasse jamais la taille d'un objet de 10 000 kg (plafond réel ×160 avec `HugeWeightSize`, pas ×16). Ne sort pas automatiquement : touche l'argent et la sauvegarde.

## T-623 (RÉDUIRE)

- T-623 | Cantin, PC, jeu DEV (après le rangement des modèles par Clément, L-648, et après T-621 de Clément) | Zone 2 port pirate : ouvre une dizaine de colis en zone 2 → que des objets pirates, surtout Communs et Peu communs ; panneau admin, donne le Kraken → il s'expose et bouge en boucle. Revenus (Kraken comme un Rare, anciens objets de zone 2 et Hoverboard inchangés) : logique vérifiée par bancs a497, a486.

## T-629 (RÉDUIRE)

- T-629 | Cantin, PC, jeu DEV (2e joueur pour le point 3) | Ouverture du colis lisible (`UnboxSmokeClearDev`, `UnboxHideOthersDev`, Cantin 08/12) : (1) ouvre un Commun puis un Légendaire, et une feinte au panneau admin → l'impact garde sa fumée à l'éclatement, puis le centre se dégage dès le premier objet : on voit plusieurs silhouettes se succéder, la fumée part sur les côtés, basse ; (2) ouvre pendant qu'un vigile passe → ni vigile, ni lampe, ni cône, ni passants à moins de 40 studs pendant l'ouverture, tout revient après la révélation ; (3) avec un 2e joueur à côté → il disparaît aussi pendant l'ouverture, chez toi seulement ; (4) fais-toi voir pendant l'ouverture → le vigile réapparaît dès son « ? » (V0 : plus sûr que le « ! »). Déjà vérifié par Claude : bancs `fumee` (48) et `cacher` (31), roll, sonpass, v1cand, a486, typecheck.

## T-657 (RÉDUIRE)

- T-657 | Cantin, PC puis téléphone, Studio DEV | (10/12 : défilement 20 % plus rapide qu au 09/12) Défilement des objets à l'ouverture d'un colis (`UnboxRollOddsDev`, défilement ralenti) : (1) le défilement est environ deux fois plus lent (Commun : environ 4,3 s, 5,9 s avec feinte) et on lit chaque objet ; (2) chaque objet affiche son « 1 IN N », du plus petit au plus grand, et l'objet gagné garde le même chiffre que sur sa carte ; (3) feinte : un objet plus rare s'arrête avec son gros « 1 IN N », puis 2 ou 3 objets rapides, puis l'objet gagné ; (4) aucun nom de rareté avant la révélation ; (5) dis si la durée te va. Déjà vérifié par Claude (banc roll, 3 mutations rouges) : ordre croissant, objets ≤ l'objet gagné sauf la feinte, même N que la carte, format, interrupteur coupé = comme avant.

## T-673 (RÉDUIRE)

- T-673 | Cantin, jeu DEV (`ItemsChristmasSpaceDev`) | Objets de Noël (zone 3) et de l'Espace (zone 5), L-699, L-701, L-710 : ouvre une dizaine de colis en zone 3 puis en zone 5 → il ne sort que des objets de Noël et de l'Espace (blocs à la couleur de leur rareté tant que les modèles manquent), aux raretés de L-710 ; un ancien objet de ces zones déjà exposé garde son $/s ; l'Index montre les nouveaux objets.

## T-676 (RÉDUIRE)

- T-676 | Cantin, jeu DEV (`UnboxHideShelvesDev` ; la caméra des allées `UnboxAisleCamera` est coupée partout depuis le 10/12) | Étagère cachée pendant l'ouverture : dans la Supérette, ouvre un colis dos au rayon d'en face → la caméra est à la même place et aussi loin qu'avant ; le rayon qui bouchait la vue disparaît en fondu (en entier, produits compris) puis revient à l'identique à la fin ; recommence en te faisant attraper ou en sortant pendant l'ouverture → le rayon revient ; dans une allée large, rien n'est caché. Le sol, les murs et le plafond ne disparaissent jamais.

## T-697 (RÉDUIRE)

- T-697 | Cantin, Studio DEV (`ItemsPrehistoGreeceDev`) | Objets des zones 4 et 6 (L-736), rendu seulement : ouvre quelques colis en zone 4 puis en zone 6 → modèles ou blocs à la couleur de la rareté corrects ; l'Index montre 12 objets par zone. Logique vérifiée par banc l736 (seuls les 12 nouveaux objets sortent, raretés calées sur la zone, revenu des anciens objets inchangé).

## T-754 (RÉDUIRE)

- T-754 | Cantin, DEV (`UnboxCamera`) | Ouverture, garde-fous : meurs puis quitte en pleine ouverture : ni barre ni flash ne restent, les contrôles répondent tout de suite ; coupe `UnboxCamera` et `UnboxCameraDev` en pleine ouverture : retour à l'ouverture d'avant ; avec « Réduire les mouvements » (réglages Roblox), rien ne bouge ; dans un magasin étroit, la caméra ne traverse pas les murs.

## T-136 (RÉDUIRE)

- T-136 | Ironix, PC et téléphone | Présentoirs et réserve (L-202, L-208 point 3, a206) : regarde l'écran et la réserve, puis connecte un ancien compte qui a des objets non exposés → ils sont dans la réserve. Vu par Claude le 2026-11-16 : ouverture et fermeture, retrait en main ou en réserve avec le message, « Display Best », pose depuis la réserve, « No free display », le « +$/s » qui vole jusqu'au Cash ; reste pour toi : le rendu, le téléphone et l'ancien compte.

## T-270 (RÉDUIRE)

- T-270 | Ironix, seul | Plaques, mouvement des objets et `BB_Item` (L-304), après ton changement : en Play, expose 2 objets et attends 10 s. Les plaques sont plus grandes, le montant est écrit dessus, en blanc à contour noir, à l'endroit vu depuis le tapis central. Les objets flottent et montent et descendent doucement, pas tous ensemble. Marche sur une plaque : elle encaisse, son objet fait un tour et deux petits sauts. L'étiquette touche presque le haut de l'objet et le suit. Déjà vérifié par Claude en Edit : noms, tailles et contrat (aucune ligne rouge). Codé (fusion98, a317) ; au Play : objets qui flottent (±0,3 stud, environ 2,5 s), un tour et deux sauts à l'encaissement, figés au-delà de 120 studs, `BB_Item` au sommet avec « 10 KG »

## T-352 (RÉDUIRE)

- T-352 | Ironix, seul | Receleur, objet en main (a470, L-120 point 8 ; bug vu par Cantin) : un objet en main au receleur, touche 1 puis « Deal! » → l'argent reçu égale le prix affiché, la main est vide, l'objet est sorti de l'inventaire et de la barre ; main vide, touche 1 → « You're holding nothing, pal. ». Claude a vérifié en Play (fusion104) : l'offre arrive 0,04 s après la prise en main, avec le bon objet ; le choix 1 « $80 » n'est pas grisé ; « Sell my whole inventory » compte 15 objets, l'objet tenu une seule fois ; main vide → « $0 ». Pas fait : « Deal! » (la vente fait perdre l'objet du profil DEV) ; la touche 1 ne répond pas sans rendu. Claude peut le jouer seul au prochain Play si on accepte de vendre un petit objet.

## T-440 (RÉDUIRE)

- T-440 | Clément ou Ironix, seul, jeu DEV | Le propriétaire ne traverse plus ses vitres (L-334, a510). Marche contre chaque vitre : côtés, fond, façade, au-dessus de la porte, à l'étage, extension du niveau 2. Tu es arrêté partout, et tu sors et rentres par la porte. Dis où ça bloque à tort ou laisse passer. Vu par Claude (Play du lot 1) : arrêté aux deux côtés, au fond, à la façade et au-dessus de la porte ; sortie et entrée par la porte. Restent l'étage et l'extension du niveau 2.

## T-476 (RÉDUIRE)

- T-476 | Cantin, PC, jeu DEV | Reprise d'un objet exposé, plus de faux « inventaire plein » (a534) : dans ta boutique, ouvre l'inventaire (bouton du sac) et note le compteur ; reprends un objet exposé (Take) avec une case libre dans la barre du bas → pas de « Your inventory is full », l'objet est en main et dans la case, le compteur monte de 1. Avec 30 objets montrés (30 / 30), la reprise est refusée avec le même message.

## T-521 (RÉDUIRE)

- T-521 | Clément (rendu), PC, jeu DEV (`HugeWeightSizeDev`) | Gros objets, rendu seulement : la banane de 10 000 kg en main a la même taille que portée ; un objet énorme posé au rez-de-chaussée a son haut juste sous le plafond du rez-de-chaussée ; à dire : l'objet énorme tenu dans sa boutique traverse le plafond, est-ce gênant ? Logique vérifiée par bancs grosobjets et bigprompt (pose loin du perso, « No room here », reprise, vol et ramassage par la boîte avec E).

## T-636 (RÉDUIRE)

- T-636 | Cantin, Studio DEV (Start Server, 1 joueur) | Argent des plaques gardé à l'arrêt du serveur (`ShutdownCashSafeDev`) : laisse de l'argent s'accumuler sur tes plaques sans encaisser, note le montant total (solde + plaques), puis arrête le serveur depuis Studio (pas en quittant) ; relance et rejoins → ton solde contient l'argent des plaques. Déjà vérifié par Claude : banc `argent253` (376 contrôles : arrêt du serveur, départ normal sans double encaissement, gains au-delà de 2^53 gardés par `BigMoneySafeDev`).

## T-643 (RÉDUIRE)

- T-643 | Cantin, PC, jeu DEV (relance le Play) | Arbre de compétences révisé (`SkillTreeV2Dev`, décision de Cantin du 09/12) : (1) avec un profil qui avait acheté Walls et Cameras (sinon : clé `Feature_SkillTreeV2Dev = false` dans Configs, achète Walls 2 et Cameras 1, remets la clé) → environ 5 s après l'arrivée, « Refund: $X for removed upgrades », l'argent rendu une seule fois, les tuiles Walls, Cameras, Guards et Door Guard ont disparu ; (2) rejoins une 2e fois → rien n'est versé ; (3) un seul Offline Time à 2 niveaux, le plafond hors ligne n'a pas bougé pour qui avait les deux anciens ; (4) Traps s'ouvre après Reinforced Door 2 ; (5) le décor des caméras et des murs de la boutique est toujours visible. Déjà vérifié par Claude : bancs arbrev2 (remboursement exact et unique, fusion, interrupteur coupé, 8 régressions provoquées toutes détectées), a84, a85, a481, a486, typecheck.

## T-648 (RÉDUIRE)

- T-648 | Cantin, PC puis téléphone (simulateur), jeu DEV (`ShopLockButtonDev`, poussé le 09/12) | Lock de la boutique sur le bouton rouge : (1) dans ta boutique, l'étiquette « LOCK » est juste au-dessus du bouton rouge à côté de la porte coulissante, lisible, ni trop grosse ni trop petite ; (2) l'invite E « Shop Lock » est devant le bouton rouge et plus sur la porte ; elle verrouille comme avant ; (3) un 2e joueur ne voit ni l'étiquette ni l'invite sur ta boutique. Déjà vérifié par Claude (bancs) : place de l'invite, repli sur la porte sans bouton, étiquette chez le propriétaire seul, interrupteur coupé = comme avant.

## T-658 (RÉDUIRE)

- T-658 | Cantin, Studio DEV (Play Solo) | Boutique du joueur, étage (L-681, L-691) : monte l'échelle ; (1) les écrans d'amélioration des présentoirs de l'étage te font face ; (2) une fois les présentoirs au niveau max, l'écran du niveau suivant est à l'étage, contre le mur en face de l'échelle, lisible et atteignable ; (3) en bas, rien n'a changé. Déjà vérifié par Claude en Edit (sans Play) : 8 points tournés de 180°, `StageUpgradePoint_2` à l'étage (capture `StealAShop-Art/Captures/2026-12-09_MAP020/etage_depuis_echelle.jpg`).

## T-693 (RÉDUIRE)

- T-693 | Cantin, Studio DEV (`PlaceOnUpperFloorDev`) | Objet sous antivol posé à l'étage (Cantin 10/12 soir) : étage acheté, monte, pose un objet verrouillé au sol de l'étage → il reste à l'étage ; quitte et reviens → toujours à l'étage ; au rez-de-chaussée, rien ne change. V0 : un joueur du bas qui clique le plafond pose en bas ; étage disparu → l'objet retombe au rez-de-chaussée après 2 s. Déjà vérifié par Claude (banc etagepose).

## T-723 (RÉDUIRE)

- T-723 | Cantin, Studio DEV, PC puis téléphone (`PlaceRayIgnoreShellDev`) | Pose en dézoomant (L-755.4) : caméra au plus loin, puis au-dessus du toit, puis depuis l'étage : le fantôme est vert et le clic pose l'objet.

## T-727 (RÉDUIRE)

- T-727 | Cantin, Studio DEV puis jeu DEV, compte avec Auto Collect (`AutoCollectEveryDev`) | Encaissement automatique toutes les 10 s : l'argent des plaques passe dans ton argent une fois toutes les 10 s, pas chaque seconde.

## T-729 (RÉDUIRE)

- T-729 | Cantin, Studio DEV (V1 candidate supprimée le 14/12 : jouer le DEV habituel) (`PlotHPBarBigDev`) | Barre de PV des boutiques des joueurs deux fois plus grande, sous la plaque « SHOP N » ; celle des magasins PNJ inchangée.

## T-740 (RÉDUIRE)

- T-740 | Cantin, DEV | Display best avec les objets au sol (DisplayBestFloor) : poser un objet, appuyer sur Display best pendant l'antivol : il reste au sol ; après « UNLOCKED! » : il passe sur un présentoir si c'est un des meilleurs, le moins bon exposé part en réserve.

## T-498 (RÉDUIRE)

- T-498 | Cantin, PC, jeu DEV | Tapis sans bonus au clic (bug « chaque clic donne un ×2 », Cantin 28/11) : cours sur ton tapis, puis clique ou touche l'écran plusieurs fois → le gain par seconde ne change pas ; seule une bulle ×N prise multiplie un gain. Vu par les bancs : `TapBonus` = 0, un tap dans la seconde rapporte +1 comme sans tap.

## T-539 (RÉDUIRE)

- T-539 | Cantin, PC, jeu DEV (`WeaponsV2Dev`) | 21 armes, rendu seulement : ouvre la boutique d'armes → chaque ligne a la bonne icône ; achète Plunger puis Frying Pan → le coup de la ventouse puis de la poêle se joue bien sur la vitre. Logique vérifiée par bancs a486, a513 (ordre des 21 lignes, prix, achat, équipement, vitrine de zone 1 en moins de coups qu'aux poings).

## T-541 (RÉDUIRE)

- T-541 | Cantin, PC, jeu DEV | 3 coups par arme lourde (L-573, `HitVariantsDev`) : frappe une vitrine avec le Marteau, la Masse, la Hache d'incendie puis la Disqueuse → chacune joue ses 3 coups (la disqueuse : Cut, Sweep, Rise), son lourd au contact, petit arrêt sur image (court au marteau, plus long à la masse) ; à 5 clics par seconde la masse peut être coupée avant le contact (cadence des vitrines inchangée, décision de Cantin du 02/12). Vérifié par Claude : bancs a538 (série de chaque arme) et 28 bancs des coups et des sons.

## T-543 (RÉDUIRE)

- T-543 | Cantin, PC, jeu DEV | Raretés des cartes de la boutique d'armes : ouvre la boutique d'armes → les 21 cartes vont de Commun à Divin, environ 3 par rareté (3 Divines au lieu de 14). Vérifié par Claude : bancs des boutiques (a134, a186, a19, a217, a304, a39).

## T-546 (RÉDUIRE)

- T-546 | Cantin, PC, jeu DEV | Tenue des outils et coups lourds (L-562, L-580 ; `ToolIdleDev`, `MovingKickSwapDev`) : prends en main la Masse, le Marteau, la Hache, la Disqueuse, le Pied-de-biche, puis quelques armes nouvelles (Pelle, Rame, Tronçonneuse, Poêle) → hors des coups, l'arme repose sur l'épaule au lieu de pencher à 45° ; un coup passe par-dessus et la tenue revient ; aux poings en courant, plus de coup de pied (jab ou crochet à la place) ; la Pioche, la Rame, le Marteau de lave et la Hache d'obsidienne frappent avec les coups de la masse ou de la hache (manche hors du bras). Vérifié par Claude : banc a594 (137 vérifications) et 26 bancs des coups et de l'économie.

## T-553 (RÉDUIRE)

- T-553 | Cantin, PC et téléphone, jeu DEV | Boutique d'armes jusqu'au bout, sans clignoter : ouvre la boutique d'armes → elle reste stable (la 1re version du 03/12 la faisait clignoter : cartes et liste grandissaient sans fin), cartes de la même taille qu'avant ; fais défiler jusqu'à la dernière des 21 armes → sa carte se voit en entier, plus coupée aux 3/4. Déjà vérifié par Claude dans Studio sur une copie de l'écran (21 cartes, écran caché puis affiché) : taille stable, 21e carte entière au bout. Reste à voir : le rendu en jeu, et sur téléphone.

## T-557 (RÉDUIRE)

- T-557 | Cantin, PC, jeu DEV, avec un trail ×2 ou plus | Bulles du tapis sans « ×2 » (`TreadmillGainPopsDev`) : sur ton tapis, clique une bulle ×3 → le « +X Speed » qui vole n'a plus de petit « ×2 » et X est la Speed gagnée trail compris : le compteur Speed du HUD monte exactement de X. Ce n'était que de l'affichage : le serveur versait déjà le bon gain. À jouer à la suite de T-626 (même fonction de bulles, `TreadmillRhythmDev` ajoute un « ×N » près du compteur et change la cadence) : vérifie que le « +X Speed » reste exact avec le nouveau rythme.

## T-574 (RÉDUIRE)

- T-574 | Cantin, PC, jeu DEV | Gain du panneau du tapis dans la même unité que le HUD (retour testeur n°15, TreadmillSignShownDev) : équipe un trail (par exemple Turbo ×5) → le panneau du tapis passe de « +6/s » à « +30/s », comme les gains qui volent vers le compteur et comme les bulles ; il change dès qu'on change de trail ou qu'on achète une passe d'entraînement.

## T-626 (RÉDUIRE)

- T-626 | Cantin, PC puis téléphone (simulateur), jeu DEV (`TreadmillRhythmDev`, refait le 09/12 au soir) | Bulles du tapis, règle simple de Cantin : (1) sans bulle, le rythme et les pops sont ceux d'avant, le pass ne change pas le rythme (il grossit seulement les pops) ; (2) clic sur une bulle ×2 : les 2 secondes de tapis qui suivent valent ×2, avec 2 fois plus de pops de la même valeur, répartis partout comme le 08/12, et le compteur Speed en bas à gauche monte d'autant ; (3) bulle ×10 ou ×20 : 3 secondes ×N, beaucoup de pops (PC : valeur normale ; téléphone : regroupés par 2), sans saccade ; (4) aucun pop décimal ; (5) « ×N » et éclair pendant l'effet seulement. (6) jamais deux bulles en même temps sur le tapis. Déjà vérifié par Claude (bancs) : total = N × le gain normal, nombre de pops ×N, valeurs entières, interrupteur coupé = comme avant.

## T-684 (RÉDUIRE)

- T-684 | Cantin, Studio DEV (V1 candidate supprimée le 14/12 : jouer le DEV habituel) (`AurasRemoved`, allumé en PROD par le commit de sortie) | Retrait des auras (L-645, 07/12) : avec un profil qui avait acheté et équipé des auras → aucune aura ne s'affiche ni ne compte, le bâtiment des auras est la boutique de trails (« Trail Shop »), aucun bouton ni texte ne parle encore d'aura (HUD, tuto, récompenses, réglages) ; les dégâts de l'arme équipée compensent l'ancien bonus (une vitrine de la zone se casse dans le même temps qu'avant avec l'arme conseillée).

## T-726 (RÉDUIRE)

- T-726 | Cantin, Studio DEV (`TreadmillPopsScatterDev`) | Pops du tapis éparpillés tout autour du perso (devant, derrière, à des hauteurs différentes), comme avant le 08/12 ; une bulle ×2 en double le nombre. (repris de T-353) cours 5 s sur le tapis de ta boutique : 6 « +N » par seconde, jamais empilés, sans « ×N » (avec un trail, déjà multipliés), plus de « +X » 2D qui vole vers le compteur ; lisibles sur téléphone.

## T-751 (RÉDUIRE)

- T-751 | Cantin, DEV, après la pose de `BB_TreadmillGoal` par Clément (L-778) | Objectif du tapis : sur le tapis de ta boutique, « NEXT ZONE », la vitesse de la zone suivante (par ex. « 15K SPEED ») et une barre qui monte avec ta Speed ; au-delà de la zone 6 : « ALL ZONES OPEN », « NEW ZONE » et le compte à rebours ou « SOON » ; le bouton ×N SPEED reste dessous, rien ne se chevauche (PC puis téléphone).

## T-148 (RÉDUIRE)

- T-148 | Ironix, PC et téléphone | Boutique Robux v2 sans image figée (L-211 point 3, a216) : ouvre et ferme `UI_RobuxShop_v2` trois fois → plus d'arrêt d'environ 0,15 s à partir de la 2e ouverture ; la cascade des cartes rejoue à chaque fois ; prix et états à jour. Pas vu en Play par Claude ; vérifié au banc a216 (ouverture de ~340 ms à ~2 ms dans le faux Roblox).

## T-599 (RÉDUIRE)

- T-599 | Cantin, téléphone, jeu DEV | Onglets de la boutique Robux au doigt (`ShopTabHitFixDev`) : touche chaque onglet (Offers, Gamepasses, Boosts, Cash) près des bords → la liste change ; puis fais glisser la liste : aucun onglet ne se déclenche par erreur. Logique vérifiée par bancs onglets, a38, a39, a238, l617, a37, a597 (clic jusqu'au bord, interrupteur coupé = comme avant).

## T-644 (RÉDUIRE)

- T-644 | Cantin, Studio DEV (Start Server, 1 joueur ; « Enable Studio Access to API Services » allumé, sinon rien ne s'écrit) | Server Luck gardée à l'arrêt du serveur (`ServerLuckKeepDev`, décision de Cantin du 09/12) : (1) barre de commande serveur `workspace:SetAttribute("MonetizationTest","Player1 ServerLuck8")`, attends 1 min, puis la même chose avec `ServerLuck4` ; (2) arrête le serveur, relance Start Server → « Player1's ×8 LUCK resumed for 29 min! », bandeau « SERVER LUCK ×8 », le ×4 en attente derrière ; (3) quitte et reviens dans ce même serveur → aucune nouvelle reprise. Limites connues : un plantage sans arrêt propre perd encore la file ; un reçu donné pendant l'arrêt n'est pas rendu. Déjà vérifié par Claude : banc serverluckkeep (6 scénarios, 66 contrôles, 7 régressions provoquées toutes détectées), bancs des achats, typecheck.

## T-660 (RÉDUIRE)

- T-660 | Cantin, Studio DEV (Play Solo), PC puis téléphone (simulateur), une fois les Ids DEV posés | Armes et trails en Robux (L-696, `CosmeticRobuxBuyDev`) : (1) sur une arme ou un trail à partir du 8e rang, le bouton violet à droite de BUY montre le bon prix en Robux, et « Soon » tant que l'Id DEV vaut 0 ; (2) sur les 7 premiers rangs et sur les auras, aucun bouton violet ; (3) l'achat (fenêtre de test de Studio) donne l'arme ou le trail tout de suite, sans toucher à l'argent du jeu, et le bouton disparaît ; (4) après un rejoin, l'objet est toujours là. Déjà vérifié par Claude : banc `l440` (prix, rangs non vendus, reçu rejoué deux fois, objet déjà possédé, interrupteur éteint), pas de Play.

## T-743 (RÉDUIRE)

- T-743 | Cantin, DEV | Tapis et boutique Robux : sur son tapis, « ×2 SPEED » sous le panneau, puis ×4 après l'achat de test, rien après ×64 ni hors du tapis ; boutique Robux : plus de carte Open Now, plus de bouton Odds sur les Luck (la caisse le garde), ×4 et ×8 Server Luck cachés avant le ×2 ; Open Now toujours proposé sur un objet sous antivol (E). Repris de T-139 (16/12) : avec la caisse allumée (DEV), elle bouge en boucle de 4 s avec une secousse vers 2,8 s (Clément juge le rendu).

## T-756 (RÉDUIRE)

- T-756 | Cantin, Studio DEV (`BubblesPaid` ; commande Studio `workspace:SetAttribute("MonetizationTest","<toi> Bubble50")`) | Bulles payantes : sur le tapis, la commande donne un boost ×50 (gains du tapis multipliés pendant 3 s) ; hors du tapis, message « saved », puis le boost s'applique en remontant ; les bulles ×2 à ×7 apparaissent toujours, gratuites. Une fois les produits créés : une bulle ×10 ou plus montre son prix, un clic ouvre l'achat, rien n'est donné sans paiement.

## T-760 (RÉDUIRE)

- T-760 | Cantin, Studio DEV, achats de test (`CashTiers`, `SpeedPacks`) | Prix et paliers (L-807) : la boutique affiche ×2 Speed 19, ×2 Cash 19, ×4 Speed 49 ; achète ×4 Cash puis ×16 Cash → le revenu dit ×16 (pas ×32) et la boutique ne montre qu'une carte Cash ; BUY SPEED est sous BUY CASH, achète « 10 Minutes of Speed » → ta Speed monte d'environ 10 min de ton tapis, une seule fois. Déjà vérifié par le banc l807 (prix, palier le plus haut seul, reçu en double donné une fois). Déjà vérifié par Claude en Play le 14/12 (compte qui a tous les passes) : pas de cumul ×32 des passes, une seule carte Cash et une Speed (OWNED), SPEED sous CASH, prix de Config, Speed10 (+X = la carte). Reste : prix affichés et achat ×4 puis ×16 avec un compte sans passes. |

## T-502 (RÉDUIRE)

- T-502 | Cantin, PC, jeu DEV | Colis offert hors du gros cadeau (bug de Cantin du 28/11) : réclame un colis dans la zone des récompenses (RewardsZone) → il s'ouvre devant le perso, hors du modèle du cadeau ; même chose pour la caisse exclusive.

## T-520 (RÉDUIRE)

- T-520 | Cantin, PC, jeu DEV | Récompenses du jour, vrai gain (L-549, a7c1fb07 ; `RewardsRealGainDev`) : ouvre les récompenses → les jours d'argent (1, 3, 6) affichent un montant en $ qui suit ton revenu ; « Day 7 in N days! » sous les jours ; réclame le jour 1 → l'argent reçu est exactement le montant affiché. Pour Clément : les montants longs (« $12.4K ») tiennent dans les cases.

## T-530 (RÉDUIRE)

- T-530 | Cantin, PC, jeu DEV | Colis gagné à la roue (6778acb2 ; `WheelStoreRevealDev`) : gagne une BOX puis une RARE BOX à la roue (panneau admin si besoin) et ouvre-les → pendant la charge, le compteur « ×N LUCK » s'affiche et part de ×1 (ou de ta luck achetée) ; la cote affichée est à l'échelle de la zone de l'objet qui sort ; l'écran des chances de la roue montre toujours les vraies chances. Déjà vérifié par Claude : suite complète des bancs verte sur 08bf1c7e (376 + a171 seul).

## T-551 (RÉDUIRE)

- T-551 | Cantin, PC, jeu DEV, profil neuf (`GiftPreviewDev`, `RewardsV2Dev`) | Aperçu du cadeau : après ton premier objet exposé, quand le tuto te rend la main, un seul petit message annonce le prochain cadeau du calendrier (souvent « Finish the tutorial to claim your daily gift: … » tant que le tuto n'est pas fini), l'écran des récompenses reste fermé, et le message ne revient jamais ; dans le Creator Dashboard, après environ 24 h : événements `RetryAfterCatch` et `HeistSecured` (Day, Zone, Gift). Zone de référence (camion ou fourgon, magasin, cadeau) et J7 = colis de la zone suivante : logique vérifiée par banc a598.

## T-688 (RÉDUIRE)

- T-688 | Cantin, PC puis téléphone (simulateur), Studio DEV (`WheelRealSpinDev`) | Roue comme une vraie (Cantin 10/12 soir ; remplace T-654) : ouvre la roue et tourne 3 fois → pendant le tour, textes et icônes tournent avec la roue ; à l'arrêt, le lot sous la flèche se lit droit, celui du bas est à l'envers, aucun texte penché de travers ; le lot annoncé est celui sous la flèche ; au téléphone, rien ne saute au départ du tour. À l'arrêt, le secteur gagnant peut pencher de 6,75° au plus (`Config/Wheel.Jitter` = 0,3, arrêt pas toujours au centre) : gardé, Cantin 10/12 : « un petit léger décalage, c'est bien, c'est réaliste ». Déjà vérifié par Claude (banc rouevraie, 34 contrôles, rouge sur l'ancien code ; a511, a266 verts).

## T-744 (RÉDUIRE)

- T-744 | Cantin, DEV puis compte neuf | Cadeau du groupe et OG au J2 : un compte membre du groupe reçoit un colis de sa meilleure zone 20 s après son arrivée (une seule fois) ; un non-membre voit « Like the game and join the group for a free gift! » ; réclamer le J2 des récompenses de connexion donne le titre OG. Depuis le 12/12 : un compte neuf qui n'a pas encore réclamé le J2 n'a PAS le titre OG (plus de « première semaine »).

## T-750 (RÉDUIRE)

- T-750 | Cantin, DEV (`Playtime7`) | Temps de jeu (page de Clément, 12/12) : avec un joueur de zone 1, les cases 45 min et 1 h affichent « Rare box · Zone 2 » et « Epic box · Zone 4 » ; 20 min donne un ×2 cash de 10 min (aucun objet) ; 30 min environ 25 min de revenus ; 45 min un vrai Rare de zone 2, 1 h un Épique de zone 4 ; un palier réclamé ne se redonne pas. Avec un joueur de zone 5 : les deux cases disent « Zone 5 » et les dons suivent. Les icônes et textes des cases sont ceux de la page de Clément.

## T-755 (RÉDUIRE)

- T-755 | Cantin, Studio DEV (`GroupGiftClaim` ; commande Studio `workspace:SetAttribute("GroupGiftTest","nonmember <toi>")`, puis `"member <toi>"`, `"reset <toi>"`) | Free Gift : non membre, CLAIM refusé avec un message ; membre, CLAIM donne ×2 de chance 30 min (attribut `GiftLuck` = 2), la prochaine ouverture de colis a bien la chance doublée ; un 2e CLAIM dit « already claimed » ; quitte et reviens : le temps restant est gardé. Dans le jeu DEV publié, avec un vrai compte : rejoindre le groupe par le bouton JOIN, puis CLAIM.

## T-195 (RÉDUIRE)

- T-195 | Ironix, téléphone, compte neuf | Premier braquage (L-233, a239, L-216 point 1) : sur un vrai téléphone avec un compte neuf, chronomètre du lancement au premier objet exposé (calcul : 58 s pour un nouveau joueur qui lit les bulles ; au-delà de 90 s, dis ce qui a coincé). Pour un humain (compte neuf, vrai téléphone).

## T-589 (RÉDUIRE)

- T-589 | Cantin, PC, jeu DEV, profil neuf | Tuto v3 (`TutorialV3Dev`, il faut aussi `WeaponsV2Dev` pour le Plunger ; décision de Cantin du 05/12) : (1) casse la vitrine de la Supérette sans entrer → « Sneak into the store! » ; (2) entre, mets-toi dans le faisceau du vigile → « Stay out of the guard's light! » et l'ouverture du colis est refusée ; hors de la lumière → « Open a box on the shelf! », « Watch your luck go up! », « Grab your item and run! » ; (3) à l'étape de l'arme → « Buy the Plunger! », aucun argent donné, « Step on the green pad to collect! » tant qu'il manque de l'argent ; (4) après l'aura → passage direct au vol du bot (ou fin du tuto sans bot), plus de « Next goal: Zone 2! ». Dis si le vigile du tuto doit aussi te repérer pour de vrai (V0 : non, il reste lent et sa jauge ne monte pas). Vérifié par Claude : banc tutov3 (87 vérifications : off, on, sans Plunger en vente, profil sauvegardé à l'étape 9).

## T-776 (RÉDUIRE)

- T-776 | Cantin, DEV, compte neuf (`TutorialNoPaidOffers`, `TutorialTrainCheer`) | Tuto sans offres payantes (L-821) : jusqu'à la fin du tuto, aucune bulle payante, aucun bouton ×2 Speed ni ×N au tapis, aucune fenêtre d'achat qui s'ouvre seule ; à la fin des 10 s de tapis, « +X Speed! » s'affiche ; une fois le tuto fini, les offres reviennent. Vérifié aux bancs `l821` (24/0) et `l821tier` (6/0).

## T-777 (RÉDUIRE)

- T-777 | Cantin et un 2e joueur, DEV (`TutorialSafe`, `BatGlassHint`) | Tuto protégé (L-824) : compte neuf, pas de batte (case 2 vide, rien dans l'inventaire) puis elle arrive à la fin du tuto ; le 2e joueur frappe la porte ou prend un objet de la boutique du joueur en tuto → refusé avec « This player is still in the tutorial! », puis permis une fois le tuto fini ; un coup de batte devant une vitrine de magasin PNJ → « Use your tool to break windows! » (pas plus d'une fois toutes les 5 s). Vérifié au banc `l824`.

## T-092 (RÉDUIRE)

- T-092 | Ironix, seul | MAJ et Admin Abuse chaque samedi (L-186, a184) : l'écran des codes affiche le compte à rebours jusqu'au prochain samedi 16 h (heure de Paris), qui baisse chaque seconde. Logique vérifiée par bancs a162 et a167 (rendez-vous du samedi 16 h, Admin Abuse ×2 lancé seul 30 min, chaque semaine). Raté le 2026-11-15 (Cantin) : le compte à rebours ne s'affiche pas, `UI_Settings.UpdateCountdown` manque (L-191, à Clément).

## T-494 (RÉDUIRE)

- T-494 | Cantin, PC, jeu DEV | Colis « ZONE N » du camion et du fourgon V2 (L-498, a530) : (1) camion en zone 2 : ouvre un colis « ZONE 3 » → l'objet est un Z3_… avec sa cote et son $/s de zone 3 ; les autres colis donnent des Z2_… (2) fourgon V2 cassé au palier « ZONE 5 » : 3 colis « ZONE 6 » donnent des Z6_… et les 9 autres, sans étiquette, des Z5_… ; l'annonce dit « Zone 5 boxes » ; (3) la pastille bleue de Clément est au-dessus du colis étiqueté, et jamais sur un rayon PNJ ; en zone 6, aucun colis n'a d'étiquette.

## T-565 (RÉDUIRE)

- T-565 | Cantin, PC, jeu DEV | Fourgon blindé au meilleur équipement (Cantin 05/12) : chaque palier est réglé pour 3 joueurs avec la meilleure arme et la meilleure aura en vente pour sa zone, qui le cassent en 20 s en frappant sans arrêt. Seuils en DEV (nouvelles armes allumées) : zone 6 = 1,2 milliard, zone 5 = 370M, zone 4 = 22,5M, zone 3 = 1,32M, zone 2 = 28 200, zone 1 = 900 (avant : 600M, 96M, 3M, 90 000, 3 000, 300). Lance le fourgon depuis le panneau admin et frappe-le avec ton équipement : la jauge doit avancer à un rythme juste, ni cassée en 2 s, ni hors d'atteinte. Calcul vérifié par les bancs a516 et a517 ; pas joué. **Seuils recalculés le 15/12 sans aura (banc, par le chef)** : Z1 900, Z2 28 200, Z3 990 000, Z4 22,5M, Z5 184,8M, Z6 1,2 G ; les anciens chiffres de cette ligne sont périmés. Le fourgon ne se lance pas dans le DEV tant que les arches ZoneGate manquent (L-924).

## T-601 (RÉDUIRE)

- T-601 | Cantin, PC puis téléphone (paysage et portrait), jeu DEV | Jauge du fourgon blindé selon la distance (`VanBillboardDistanceDev`, Cantin 06/12 : « l'UI du camion blindé ne doit pas être visible dans toute la map et sa grosseur doit varier selon la distance ») : panneau admin, bouton « Van » ; la jauge disparaît au-delà de 250 studs du fourgon, est petite mais lisible de loin, a la même taille qu'avant à 40 studs, plus grande de près sans déborder de l'écran ; `/feature VanBillboardDistanceDev off` → comme avant en 1 s. Elle reste visible à travers les murs dans ces 250 studs (dis s'il faut la cacher derrière les murs). Valeurs V0 : `Config/ArmoredVan.BillboardDistance`. Vérifié par Claude : banc fourgonbb (39 vérifications), bancs a595, a425, a509, a516, a442 verts, typecheck nouveau 0 et ancien 25 ; rien vu en Play.

## T-628 (RÉDUIRE)

- T-628 | Cantin, PC, jeu DEV (bouton « Van » du panneau admin en Studio) | Son des coups sur le fourgon blindé (`VanHitSoundDev`, Cantin 08/12) : frappe le fourgon → le même son que sur le camion (`SFX_TruckHit`), de plus en plus aigu quand ses PV baissent ; un 2e joueur qui frappe à côté s'entend aussi (à moins de 100 studs). Déjà vérifié par Claude : bancs a27 et a52 (camion) verts, typecheck.

## T-708 (RÉDUIRE)

- T-708 | Cantin, Studio DEV (`NextZoneCountdownDev`, clé `NextZone_UnixTime` absente ou 0) | Mur NEW ZONE (décision du 11/12) : au bout de la zone 6, le mur affiche « NEW ZONE IN » et un compte à rebours jusqu'au samedi 16 h (Paris), le même que « NEXT UPDATE IN » des récompenses ; avec la clé à -1 → « NEW ZONE / SOON ».

## T-728 (RÉDUIRE)

- T-728 | Cantin, Studio DEV (le verrou de boutique est revenu depuis, L-786) | Retraits de l'après-midi : la boutique Robux n'a plus « View all tiers » ; à la tombée de la nuit, un joueur du couloir voit « Night has fallen: back to your shop! » et revient chez lui sans saut gênant. Logique vérifiée par banc nuitmaison (aucun vigile de nuit, téléportation depuis le couloir et les magasins, zone safe immobile, objet porté jamais gardé ; 107/0).

## T-741 (RÉDUIRE)

- T-741 | Cantin, DEV (un serveur, puis deux comptes sur le DEV publié) | Admin abuse libre (12/12) : lancer Luck ×2,5 pour 2 min puis Cash ×0,5 pour « 1h30 » : 2 rangs lisibles dans la bannière, 2 lignes STOP dans le panneau ; deux vrais serveurs : 2 boosts lancés sur A apparaissent sur B dans la seconde ; un serveur ouvert après les rattrape. Annonce de 120 s : reste 120 s ; renvoyer tout de suite : « Wait ». Logique vérifiée par banc adminabuse (remplacement « replaces », STOP d'un boost, STOP ALL, ×0 et ×101 refusés, durées « 1s » et « 1m30 », relecture d'un serveur en retard ; 180/0).

## T-745 (RÉDUIRE)

- T-745 | Cantin, DEV | Camion et fourgon blindé : les colis au sol sont bien espacés (au moins 10 studs) et aucun ne tombe dans un mur, dans l'eau ou hors de la rue, dans chaque zone.

## T-015 (RÉDUIRE)

- T-015 | Ironix, seul | Son du Claim hors ligne (L-097) : barre de commande (serveur) `workspace:SetAttribute("OfflineTest", "TonPseudo 3600")` → l'écran des gains hors ligne s'ouvre avec la somme. Clique Claim → `Offline_Claim` au clic, puis `Cash_Collect` quand l'argent arrive dans le total. Dis si l'enchaînement des deux sons te va (trop proches, trop forts…). Vu par Claude (14/11) : l'écran s'ouvre avec la somme, Claim verse tout et ferme l'écran (ton profil a été remis comme avant) ; reste à toi : l'enchaînement des deux sons `Offline_Claim` puis `Cash_Collect` (trop proches, trop forts ?).

## T-065 (RÉDUIRE)

- T-065 | Ironix, seul | Appui réel sur E (L-166, a148, a152) : dans le Studio piloté par Claude, aucune invite ne s'affiche, Claude a donc joué les maintiens par les remotes. Coffre (`workspace:SetAttribute("FortuneTest", true)`) et camion (`TruckSpawnNow`) : « Open » puis « Steal » à la main, aussi en arrivant en courant → les invites apparaissent à la bonne portée et le maintien marche ; dans ta boutique : « Take » sur un objet exposé, puis « Display » sur un présentoir libre. Après le départ du camion (« Leave » ou « Explode »), ses colis restent sur la chaussée jusqu'à 61 s, sans collision : gênants à l'œil ou pas ? Repris de T-058 (16/12) : un colis du coffre rapporté en zone safe se retrouve dans l'inventaire comme un colis du camion (touche la sauvegarde).

## T-322 (RÉDUIRE)

- T-322 | Ironix, seul, puis Clément, PC | Statue du n° 1 (L-331, fusion100, a430). Avec `WeeklyStatueTest` = ton UserId, la statue prend ton avatar : 18 studs, pieds posés sur le dessus du socle. Puis Clément dit si le rendu va. Déjà vérifié par Claude : 18,00 studs, `Plastic`, bras pendants, nom sur la plaque ; avec 0, statue dorée, « ??? », pieds à 47,00 sur le socle. Raté le 2026-11-24 : avec l'avatar (le test et le vrai n° 1, sur les deux statues), les pieds sont à 41,2 alors que le dessus du socle est à 47,0 : les jambes sont dans le socle (capture `F100_Statue_Avatar3`). À corriger d'abord dans `LeaderboardStatueService` (`dress()`). Corrigé le 2026-11-25 (fusion101, a447), rejoué par Claude en Play : pieds à 47,00 sur le socle, 18,00 studs, toutes les pièces ancrées, stable. Reste : l'avis de Clément sur le rendu. Vérifié par Claude (16/12, MCP + Play DEV) : pieds sur le socle (écart 0,00), nom sur les deux socles, a430 vert ; l'avatar (18 studs) est 1,71 fois la statue dorée réduite (10,51 studs) : taille à trancher par Clément (L-944).

## T-474 (RÉDUIRE)

- T-474 | Cantin, PC, jeu DEV | Vrai écran de chargement (L-517, a532) : (1) connexion normale → la barre monte par paliers jusqu'à 100 %, sans jamais redescendre, et le texte d'étape change (« 42% · Loading your save ») ; on ne bouge pas avant la fermeture ; la bulle du tuto et « Welcome back » viennent après. (2) Connexion lente (Studio, File > Studio Settings > Network > Incoming Replication Lag = 2 à 3 s) → l'écran reste le temps qu'il faut ; au pire on entre à 45 s, avec une ligne `[LoadingScreen] chargement pas fini…` dans la sortie. (3) Bouton Skip, visible à 5 s → on entre tout de suite, les contrôles reviennent, aucune erreur, le tuto et les gains hors ligne s'ouvrent normalement.

## T-602 (RÉDUIRE)

- T-602 | Cantin, PC puis téléphone, jeu DEV | Réglages qui marchent (`SettingsFixDev`, Cantin 06/12 : « dans réglages des boutons ne fonctionnent pas ») : ouvre les réglages (engrenage) et bascule chaque rangée (le ON/OFF glisse) : PERFORMANCE MODE retire les ombres et les flous (auras au quart) ; OTHERS' AURAS coupe les particules et traînées des autres joueurs ; CAMERA SHAKE et FLASHING LIGHTS OFF à la casse d'une vitrine ; FOV OFF en poursuite ; HUD SIZE (0,85 / 1 / 1,15) change la taille des boutons du HUD sans les décaler ; quitte et reviens : tout est gardé. Sur téléphone, glisse le curseur MUSIC sans que la liste défile. Dis si les V0 de HUD SIZE, PERFORMANCE MODE et OTHERS' AURAS te vont. Vérifié par Claude : banc reglages (71 vérifications), bancs a312, a521, a425, fourgonbb, onglets, a37 verts, typecheck nouveau 0 et ancien 25 ; rien vu en Play.

## T-627 (RÉDUIRE)

- T-627 | Cantin, PC, jeu DEV (casque conseillé) | Passe son (`SoundPassDev`), après ton test du 08/12 : la musique ne bouge plus (`Config/Music.SoundPass` : `MusicDuck` et `MusicSilence` à false, rallumables) ; restent (1) achète un nœud de l'arbre → le son `Unlock` (un seul son) ; (2) pose un objet sur un présentoir (message de succès) → petit son de succès ; (3) profil neuf : chaque étape du tuto validée → son de succès, jamais sur un « Passer ». Déjà vérifié par Claude : banc `sonpass` (on, off, réglage du 08/12, câblage), typecheck.

## T-739 (RÉDUIRE)

- T-739 | Cantin, DEV | Boutons : dans l'arbre de compétences, spammer NEED / MAX LEVEL : le bouton reste à sa place ; passer la souris sur des boutons en entrant par le haut et par le bas : le pop va au bout. (Claude n'a pas pu reproduire le 2e bug dans Studio : cause déduite du code.)

## T-030 (RÉDUIRE)

- T-030 | Ironix, à deux | Camion cassé à deux (ancienne L-104). Pas joué par Claude (14/11) : il faut deux vrais joueurs. Repris de T-058 (16/12) : même chose avec le coffre de la Fortune Tower (DEV, `FortuneTest`) : frappe à deux, la barre de PV baisse chez les deux joueurs, puis la porte disparaît et on entre.

## T-071 (RÉDUIRE)

- T-071 | Ironix, à deux | Bonus d'amis (L-168, a160) : deux comptes amis Roblox dans le même serveur → sur chacun, `FriendsInServer = 1`, `FriendBonus = 0,15`, et le revenu des présentoirs ×1,15. Vu par Claude seul (15/11) : 0, 0 et revenu inchangé.

## T-191 (RÉDUIRE)

- T-191 | Ironix, à six, PC | 6 boutiques (L-232, a235) : Test > Clients and Servers avec 6 joueurs → chacun reçoit sa boutique et son tapis, aucune ligne « 6 sur 8 » ; régler aussi Max Players = 6 dans les paramètres du jeu. Vu par Claude le 2026-11-17 : ContractChecker sans ligne PlayerPlot ni Treadmill, joueur sur `PLOT_Shop_03`, bot sur `_06`. Pour un humain (six joueurs).

## T-214 (RÉDUIRE)

- T-214 | Ironix, à deux, PC | Chance du serveur (L-235, a247 ; L-375, a476 ; `Features.ServerLuckDev`) : quand les produits « ×2/×4/×8 Server Luck » existent au nom du groupe (DEV et PROD), un joueur achète ×2 → les deux voient l'annonce et la bannière « ×2 LUCK for 30 min! » à 29:59, son `Shop_Buy` ; 10 min plus tard, il achète ×8 → ×8 tout de suite pendant 30 min, puis le ×2 reprend ses 20 min ; un colis ouvert avec Box Luck 5 a une chance × 8 × 1,5. Pour un humain (deux joueurs, vrai achat Robux). Pas joué par Claude : `MonetizationTest` passe par un reçu et demande `RobuxShop` allumé.

## T-245 (RÉDUIRE)

- T-245 | Ironix, à deux | Vol d'un objet posé au sol d'une boutique (vague 79, a265) : le 2e joueur pose un objet au sol de sa boutique ; casse sa porte, relâche « Steal » sur l'objet à la moitié et rappuie 1 à 2 s après le 1er appui → rien n'est pris avant la fin du 2e maintien ; un maintien complet prend l'objet du premier coup. Pas joué par Claude (20/11) : il faut un vrai 2e joueur ; seuls les refus du serveur (appel sans étape, étape inconnue) sont vérifiés.

## T-259 (RÉDUIRE)

- T-259 | Deux vrais joueurs, PC | Étiquettes des objets vues de la rue (fusion87, a301, `Features.ShopSpy`, L-287) : place-toi dans la rue à moins de 40 studs de la boutique de l'autre joueur. Les étiquettes de ses objets exposés passent devant les murs et restent lisibles quand elles se superposent ; une fois que le propriétaire est entré chez lui, rien ne change pour lui. Dis aussi si 40 studs est la bonne portée. Déjà vérifié par Claude au Play, sur la boutique du bot : la bascule se fait à 40 studs (oui à 38,5 studs, non à 41,5 et 49 studs), et rien ne change chez soi. Pas vu : le rendu (la capture MCP ne dessine pas ces billboards) et l'intérieur d'une boutique adverse (seul le propriétaire peut entrer).

## T-273 (RÉDUIRE)

- T-273 | deux joueurs, PC | Joueurs qui se traversent (fusion96-97, a400). Marchez l'un dans l'autre, sautez l'un sur l'autre, frappez-vous à la batte : on se traverse, on ne peut plus se pousser ni se projeter, mais on touche toujours le décor, les vigiles, le mur de nuit et les portes. Déjà vérifié par Claude au Play : groupe de collision `Players` (ne se touche pas lui-même), batte en `Players` en main et `Default` rangée, `NightPass` la nuit au couloir.

## T-288 (RÉDUIRE)

- T-288 | Cantin ou Clément, PC, à deux, jeu DEV | Intrus projeté à travers une vitre (L-291, fusion98, a315). Dans le jeu DEV, le propriétaire frappe à la batte un intrus dans sa boutique : l'intrus part en ragdoll à travers la vitre dans le sens du coup, la vitre se troue puis se répare au bout de 6 s, la caméra secoue chez les deux. Dites si la vitesse du vol, le trou et la secousse vont. Déjà vérifié par Claude : pas joué (il faut un vrai propriétaire qui frappe : le bot ne vient pas dans la boutique)

## T-351 (RÉDUIRE)

- T-351 | Ironix, à deux | Boutique, intrus et contour rouge (a468, a483, décision de Cantin du 25/11 ; jeu DEV) : dans Studio, Test à 2 joueurs. Player2 se colle au mur du fond de la boutique de Player1, porte intacte → ni téléportation ni bannière ; porte cassée → rouge et bannière chez Player1, qui s'éteignent à environ 20 studs derrière la boutique ; Player2 vole un objet → chez Player1, l'objet sur sa tête a un contour rouge ; chez Player2, aucun rouge (barre de commande client de Player1 : `TheftAlertController.GetState().ItemOutlines` → 1) ; dépôt, coup de batte, mort ou départ → plus de rouge (`ItemOutlines` → 0) ; vol chez le bot → personne ne voit de rouge. Dis si le contour se voit bien. Déjà vérifié par Claude hors Studio : bancs a468 (329 contrôles) et a483 (265). Pas joué en Play : il faut deux joueurs.

## T-355 (RÉDUIRE)

- T-355 | Ironix, à deux | Feux d'artifice et annonces de valeur (a475, L-371, L-372 ; jeu DEV) : ramène un objet volé en zone safe → les feux (`FX_Escape` en attendant `FX_Fireworks`) partent aux deux `FireworksPoint`, un tir à la fois par point, et les deux joueurs les voient ; prends puis ramène un objet d'au moins 25 000 $/s (un Mythique) → l'autre joueur voit « … is escaping with … worth … », puis « … got a … worth … » (jamais deux fois en 10 s) ; vole un Légendaire chez un joueur → un 3e joueur voit « … stole a … worth … from … ». Dis si les feux rendent bien et si les phrases tiennent dans la bannière. Déjà vérifié par Claude hors Studio : banc a475 (128 contrôles). Pas joué en Play : ramener un objet fait gagner le profil DEV, et les annonces demandent deux joueurs. Repris de T-367 (08/12) : 

## T-435 (RÉDUIRE)

- T-435 | Ironix, à deux, jeu DEV | Batte libre dans le couloir (L-485, a503) : frappe le 2e joueur dans le couloir, mains vides → il part en l'air environ une demi-seconde dans le sens du coup, retombe couché, se relève vers 2 s ; un 2e coup juste après le relevé passe. Près d'un mur, il ne le traverse pas. En zone safe, aucun coup sauf sur un voleur ou un intrus dans ta boutique. Dis si la sensation te va. Vu par Claude (bancs) : 0,45 s en l'air, relevé à 2,05 s, mur et plafond respectés.

## T-445 (RÉDUIRE)

- T-445 | Clément et un 2e joueur, jeu DEV | Fourgon blindé V2 (L-489, L-457, a516) : casse le fourgon à plusieurs ; la jauge en 6 paliers montre la zone en cours, l'annonce dit « Armored van broken: Zone N boxes! » et 12 colis tombent, ouvrables par tous. Vu par Claude : banc a516 (paliers, seuils fixes, fuite à 150 s sans colis, répartition des 12 colis, chance ≥ ×3). Vu par Claude (Play du lot 1) : jauge de repli en 6 paliers, la zone suit le temps de 6 à 1, le seuil baisse, fuite à 150 s sans colis. Restent la casse à plusieurs, l'annonce et les 12 colis.

## T-518 (RÉDUIRE)

- T-518 | Cantin et un 2e joueur, jeu DEV | Panneaux d'amélioration visibles par leur seul propriétaire (L-550, a7c1fb07 ; `OwnSignsOnlyDev`) : chacun dans sa boutique → chacun ne voit que ses panneaux (tapis, présentoirs), aucun chez l'autre ni sur une parcelle libre ; après un changement de parcelle, ils suivent ; l'achat marche sur les siens.

## T-547 (RÉDUIRE)

- T-547 | Cantin et un 2e joueur, PC, jeu DEV | Mouvements joués chez chaque joueur (L-561, L-563 ; `VanClientMotionDev`, `NightWallClientMotionDev`, `ShutterClientMotionDev`) : fourgon blindé fluide, qu'on frappe en roulant, qui s'arrête net à la casse et dont les colis tombent au bon endroit, vu aussi par un joueur qui arrive pendant le trajet ; mur de nuit qui monte et descend sans saut et reste solide ; rideau d'un magasin qui tombe puis remonte (et le rideau local du voleur) ; fps et débit réseau à comparer à la mesure du 29/11 (fourgon : 0,3 à 0,7 Mo/s par joueur avant). Vérifié par Claude : banc a595 et 44 bancs du fourgon, du camion, de la nuit, des rideaux et des vitrines.

## T-548 (RÉDUIRE)

- T-548 | Cantin et un 2e joueur, PC, jeu DEV | Trafic réseau allégé (L-561, L-563 ; `PadClientTextDev`, `GuardGaitThrottleDev`, `OwnerInventoryStateDev`, `WindowHPNearDev`, `TrainTapSkipDev`) : plaques d'argent dont le montant monte normalement de près, et qui s'éteignent loin de la caméra (au-delà de 150 studs) ; ramassage juste ; inventaire et objet en main corrects pour chaque joueur ; barre de vie d'une vitre qui apparaît quand on s'en approche pendant qu'un autre la frappe ; vigile en poursuite qui court sans à-coups. Vérifié par Claude : banc a596 et 143 bancs des boutiques, de l'inventaire, des vigiles et des vitrines.

## T-567 (RÉDUIRE)

- T-567 | Cantin, à deux, jeu DEV | Batte qui rate moins (Cantin 05/12 : « elle rate trop ») : poursuis un joueur qui court et frappe-le à la batte → le coup touche jusqu'à environ 7 studs + une marge (vitesse de la cible × (ton ping + 0,1 s), 6 studs au plus), et dans un cône de 150° devant toi (avant : 7 studs nets, 120°). Une cible arrêtée n'a pas de marge. Interrupteur BatReachV2Dev (modifiable à chaud) ; le bot de boutique garde l'ancienne portée. Bancs de la batte verts ; pas joué.

## T-591 (RÉDUIRE)

- T-591 | Cantin et un 2e joueur, PC, jeu DEV | Sons des PNJ joués chez les joueurs proches (`ClientMarkerSoundsDev`, audit L-566) : (1) fais-toi attraper par un vigile de jour, puis de nuit → le bruit d'impact s'entend sur le vigile, au même volume qu'avant ; (2) fais appeler la police par un témoin → appel, flashs et arrivée de la police s'entendent ; (3) prends un coup de batte du bot → son souffle s'entend ; (4) le 2e joueur à plus de 100 studs n'entend rien, tout près il entend tout. Rien d'autre ne doit changer à l'oreille. Vérifié par Claude : banc sonsclient (coupé = son serveur comme avant ; allumé = aucun son serveur, envoi aux seuls joueurs à moins de 100 studs), typecheck nouveau 0 et ancien 25 ; rien entendu en Play.

## T-607 (RÉDUIRE)

- T-607 | Cantin et un 2e joueur, jeu DEV (ou Studio, Clients and Servers à 2) | Plus d'entrée après les 10 s (L-635, `StoreNoLateEntryDev`, accord de Cantin du 07/12) : A casse la vitrine d'un magasin PNJ, entre et se cache ; B arrive après les 10 s du chrono → B est ressorti devant la vitrine avec « Too late: this store is closing! » et le rideau reste baissé chez lui seul jusqu'à la réouverture ; A reste libre dedans ; quand A sort et que la vitrine est refaite, B peut braquer à son tour. `/feature StoreNoLateEntryDev off` → B peut entrer comme avant. Vérifié par Claude : banc l616 (360 vérifications, dont le scénario entreeferme 28/0), heistnotimer, tutov3, unevitrine, a486 verts, typecheck nouveau 0 et ancien 25.

## T-642 (RÉDUIRE)

- T-642 | Cantin et un 2e joueur, dont un vrai téléphone, jeu DEV | 21 trails à plusieurs (L-661) : chacun voit le trail de l'autre de près et au-delà de 60 studs ; VISUAL EFFECTS OFF coupe les trails ; 6 joueurs qui courent avec Lave, Phénix et Trou noir sans chute d'images, trail lisible sur petit écran.

## T-651 (RÉDUIRE)

- T-651 | Cantin et un 2e compte, jeu DEV (`DoorBreakerDev`) | Door Breaker et porte de boutique : (1) Door Breaker 0 contre Reinforced Door 0 : la porte casse en 30 coups ; (2) Door Breaker 5 contre Reinforced Door 5 : en 25 coups, environ 5 s seul (cadence du serveur : 5 coups par seconde, toutes armes) : juge si le défenseur a le temps de réagir ; (3) aucune décimale sur la barre de PV de la porte ni sur le panneau ; (4) dans l'arbre, Reinforced Door affiche « 50 HP » au niveau 5 et le détail « 30 base + 20 from upgrades » ; achat des 5 niveaux de Door Breaker (tuile visible quand Clément aura livré `Tile_DoorBreaker`, L-680). Déjà vérifié par Claude (banc doorbreaker, 265 contrôles, 4 mutations rouges) : PV, dégâts, cumul à deux, nombre de coups, arrondi, prix, interrupteur coupé = comme avant. **Depuis L-694** : la tuile Door Breaker est dans l'arbre du DEV (à droite du centre), avec son icône ; vérifie aussi qu'elle ne recouvre aucune tuile.

## T-706 (RÉDUIRE)

- T-706 | Cantin et un 2e joueur, Studio DEV puis jeu DEV (`PlayerTitlesDev`) | Titres au-dessus de la tête (L-741, L-752) : (1) ton nom apparaît au-dessus de ta tête, sans titre ; (2) inventaire, onglet TITLES : une carte par titre que tu possèdes (dans Studio, les 3) ; (3) EQUIP sur OWNER → arc-en-ciel qui défile, contour noir, « EQUIPPED » sur la carte ; (4) clic sur la carte → le titre disparaît ; (5) rejoindre → le choix est gardé ; (6) à deux : chacun voit le nom et le titre de l'autre ; un compte sans rôle n'a aucune carte.

## T-722 (RÉDUIRE)

- T-722 | Cantin et un 2e joueur, Studio DEV (`CarryWeightLabelDev`) | Poids porté (L-755.3) : vole un objet : « N kg » au-dessus de l'objet porté, vu par l'autre joueur, jusqu'à la zone safe.

## T-736 (RÉDUIRE)

- T-736 | Cantin, DEV, deux joueurs | Dépôt seulement dans la boutique (DepositInsideOnly) : voler un objet chez l'autre, courir derrière SA propre boutique : l'objet reste porté ; entrer par la porte : dépôt ; à l'étage : dépôt. Claude a mesuré : 31,5 studs derrière le mur du fond déposaient l'objet avant.

## T-748 (RÉDUIRE)

- T-748 | Cantin, DEV, deux joueurs A et B (`ShopGlassRebuildWithInside`) | Vitre qui se referme avec quelqu'un dedans : B casse la porte de A, entre, prend un objet et reste dedans environ 30 s : la vitre revient et B n'est pas téléporté ; B sort à pied à travers la vitre avec l'objet et le dépose chez lui ; de dehors, B ne peut plus entrer sans recasser ; (12/12, nouvelle règle) resté dedans, B peut encore prendre un objet après la reconstruction, sortir et le déposer ; s'il sort, il ne peut plus rien prendre sans recasser ; boutique verrouillée pendant que la porte est cassée : la porte attend que B sorte, comme avant.

## T-763 (RÉDUIRE)

- T-763 | Cantin, DEV, deux joueurs (`ShopAttackerMark`, `ShopDefenseFling`, `LockBrokenDoor`) | Défense (L-800) : B tape ta vitre → B en rouge, tu le frappes loin de ta porte → il vole à environ 60 studs ; porte cassée, tu verrouilles → porte refaite, B sorti. |

## T-048 (RÉDUIRE)

- T-048 | Ironix, téléphone | Perf téléphone (vague 39, L-152) : sur un vrai téléphone, dans une boutique pleine (dont un Secret), regarde les objets exposés de près puis recule à 40 et 70 studs, et tourne le dos → de près, rien ne change (mouvement, halo, rayons) ; au loin, le mouvement reste fluide à l'œil, la lumière du halo s'éteint sans clignoter à la limite ; le jeu reste fluide.

## T-049 (RÉDUIRE)

- T-049 | Ironix, téléphone | Perf téléphone (vague 39, L-152) : sur un vrai téléphone, porte un objet arc-en-ciel, puis rien, pendant une nuit (compte à rebours affiché) et à côté d'une boutique d'un autre joueur → l'arc-en-ciel du porteur tourne, le compte à rebours baisse d'une seconde à chaque seconde, l'invite de vol s'allume dès qu'on s'approche ; aucune saccade nouvelle.

## T-193 (RÉDUIRE)

- T-193 | Ironix, téléphone | Foule sur un vrai téléphone (L-232, a236) : même sortie → pas d'à-coup quand la foule se forme. Vu par Claude dans Studio le 2026-11-17 : une image de 140 à 485 ms à la formation (toutes les personnes créées dans la même image), puis le rythme normal. Pour un humain (vrai téléphone).

## T-244 (RÉDUIRE)

- T-244 | Ironix, téléphone | Relâcher une invite de maintien (vague 79, a265) : sur téléphone, commence à ouvrir un colis ou à prendre un objet, laisse glisser le doigt hors de l'invite à la moitié, puis rappuie → rien ne s'ouvre ni n'est pris au 2e appui avant sa fin, et un maintien complet réussit du premier coup ; dis si le relâché se sent bien au doigt. Vérifié par Claude dans Studio le 20/11 pour l'ouverture, la prise, le vol d'un objet exposé et le ramassage au sol (étapes « Begin », « Cancel » et « End » reçues par le serveur, rien donné au 2e début).

## T-253 (RÉDUIRE)

- T-253 | Ironix, téléphone | Clic au doigt sur un bouton qui s'écrase (fusion84, a290, L-270, L-275) : sur un vrai téléphone, appuie au bord d'un bouton (Displays, croix d'une boutique, Inventaire, Réglages) et relâche au bord : un seul clic. Puis glisse le doigt loin du bouton avant de relâcher : aucun clic. Juge la sensation. Vu par Claude à la souris : un seul clic au bord de Displays et de la croix de la boutique Robux, aucun après un glissé loin ; en sortant puis revenant sur le bouton pendant l'appui, Roblox donne le clic lui-même.

## T-392 (RÉDUIRE)

- T-392 | Cantin, vrai téléphone, jeu DEV publié | Magasins PNJ avec leurs produits (L-452) : entre dans un magasin de chaque zone → note les images par seconde, la mémoire et le temps d'arrivée du magasin au streaming, et compare avec avant les kits si tu as des mesures. Vu par Claude : pièces des `Interior` (1 252 à 2 366 depuis v1460) ; triangles mesurés avant les pavés (52 000 à 1 363 522).

## T-572 (RÉDUIRE)

- T-572 | Cantin, téléphone (ou Studio, simulateur), jeu DEV | Colonnes tactiles du HUD (retour testeur n°16, HudTouchRailsDev) : sur téléphone, les colonnes de gauche et de droite sont les versions tactiles de Clément (LeftRailTouch, RightRailTouch, grands boutons), plus celles du PC ; sur PC, rien ne change. Tous les boutons des colonnes ouvrent bien leur écran. Déjà vérifié par Claude en Play (Galaxy A06 simulé, clavier coupé) : colonnes tactiles affichées, colonnes PC cachées ; reste à toucher les boutons sur un vrai téléphone.

## T-579 (RÉDUIRE)

- T-579 | Cantin, téléphone, jeu DEV | Streaming à 512 studs (Cantin 05/12, réglage de la place DEV) : le jeu est plus fluide sur téléphone ; juger si le décor lointain (zones, skyline) apparaît trop tard en courant dans le couloir. Essai de Claude : 36 100 pièces chez le client au lieu de 52 500, 12 magasins chargés, aucune erreur.

## T-631 (RÉDUIRE)

- T-631 | Cantin, vrai téléphone puis manette (ou simulateur d'appareil de Studio pour une première lecture), jeu DEV | Marche à pleine vitesse dès que le stick sort de la zone morte (`FullSpeedStickDev`, a443, Cantin 24/11 : « qu'on ne puisse pas être ralenti ») : (1) au téléphone, avance le stick virtuel d'un tout petit peu, tout juste hors du centre (le petit cercle bouge à peine) → le perso marche déjà à sa vitesse normale (16), pas à moitié ; pousse le stick à fond → même vitesse ; relâche → il s'arrête tout de suite ; (2) cours en cercle en tournant le stick doucement : aucune vitesse intermédiaire, aucun ralentissement dans les virages ; (3) même chose à la manette (stick gauche, un quart de course puis plein) ; (4) au clavier (WASD) → rien ne change ; (5) avec un objet volé sur la tête (vitesse fixe 16 : `Carry.StolenItemWalkSpeed`) et sur le tapis → vitesses inchangées ; (6) zone morte : un effleurement sous 0,2 de course (`Config/Gamepad.FullStick.DeadZone`) ne fait pas bouger le perso. À juger : est-ce que 0,2 est trop sensible (le perso part au moindre contact sur le stick virtuel) ? Réglage : `DeadZone`. Pas encore joué : il faut un vrai téléphone ou une manette (Shared/FullStick, FullStickController).

## T-283 (RÉDUIRE)

- T-283 | Cantin ou Clément, PC | Construction de la boutique « en mode Lego » (L-297, fusion98, a406). Achète un présentoir, puis un niveau de résistance : les pièces tombent une par une, avec des clics qui montent et un léger tremblement, puis le panneau des présentoirs revient. Dis si le rythme et le son te vont. Déjà vérifié par Claude : pas joué (le profil DEV a déjà tout acheté, aucune construction à lancer)

## T-314 (RÉDUIRE)

- T-314 | Clément, en Play | Taille des objets exposés (L-354, L-363, L-367, a459c ; jeu DEV, `Features.DisplayRaritySizeDev`) : dans ta boutique, regarde les objets exposés à côté du perso : dis si la taille te plaît ; deux objets voisins ne se chevauchent pas à l'œil, chaque objet reste posé sur son socle bas (rez-de-chaussée et étage), `BB_Item` reste juste au-dessus. Logique vérifiée par bancs a459c, a459 et a459b (tailles par rareté et par poids, plafond de l'étage ; 55, 41 et 13 vérifications, 0 échec).

## T-318 (RÉDUIRE)

- T-318 | Clément ou Cantin, PC | Places de l'étage (L-321, fusion100, a427). Sur une boutique au niveau 5 (étage acheté, aucune place à l'étage), achète le niveau 6 : `DisplayStand_31` se construit « en mode Lego », sa plaque `CollectPad_31` apparaît avec lui, et les places 32 à 38 restent cachées. Dis aussi si le rendu de l'étage et du hub te va. Pas joué par Claude : l'achat avec l'argent du jeu a été refusé par la sécurité de Claude, et aucun crochet de test n'a servi (aucune commande admin ne donne le niveau 6). Déjà vérifié par Claude : étage et plaques aux niveaux 5, 8 et 13 (places et plaques de l'étage cachées, puis montrées avec leur achat) ; places bonus 21 à 24 cachées sans le gamepass.

## T-331 (RÉDUIRE)

- T-331 | Clément, PC | Latence des plaques (L-365, a472, `Features.PadPredictDev`) : en jeu DEV publié, vide 4 plaques en courant → le kaching sonne dès le pas, un seul par plaque ; le compteur est juste environ une demi-seconde après, sans jamais reculer ; un « +$X » par plaque. Dis si c'est assez immédiat. Déjà vérifié par Claude : banc a472, 64 contrôles (son à l'image du pas, rien de l'argent avant le serveur, refus sans effet). Pas joué en Play (fusion104) : la mesure image par image demande le rendu.

## T-332 (RÉDUIRE)

- T-332 | Clément, en Play | Vitre de la porte de la boutique (L-381). Déjà vérifié par Claude en Edit : plus aucune vitre en `Glass` dans la porte, capture avant/après au même endroit (le reflet rose de l'intérieur a disparu), ContractChecker sans ligne nouvelle. En Play : (1) regarde la porte d'une boutique de près, de dehors puis de dedans : plus de reflet de la boutique dans la vitre ; (2) frappe-la : la vitre creusée a le même verre que la vitre intacte (pas de saut de couleur ni de reflet au premier coup) ; (3) casse-la : les éclats ont le même verre.

## T-354 (RÉDUIRE)

- T-354 | Clément, PC | Equip Best dans l'ordre (a484, décision de Cantin du 25/11) : dans ta boutique, appuie sur Equip Best et regarde en entrant par la porte : le meilleur objet est sur le premier présentoir à ta gauche, puis le mur gauche vers le fond, puis le mur droit. Dis si « gauche » est bien ta gauche en entrant. Logique vérifiée par banc a484 (ordre des présentoirs, étage, gamepass en dernier, message « already on display » ; 62/0) et au Play fusion104.

## T-363 (RÉDUIRE)

- T-363 | Clément, PC | Socle devant la boutique (L-368, L-306, a459 ; jeu DEV, `Features.RarestFloatDev`) : expose plusieurs objets → le socle montre celui au plus gros $/s et l'écrit (« +$…/s ») ; l'objet y flotte exactement comme dans la boutique (hauteur, rythme). Dis si la taille et le flottement te plaisent. Claude a vérifié en Play (fusion105) : `RarestItem` à la taille de l'objet du présentoir 02 (6,04 × 9,04 × 7,92), le haut à 11,7 sous `LabelPoint` (13,35). Pas vu : le flottement (pas de rendu).

## T-375 (RÉDUIRE)

- T-375 | Clément ou Cantin, jeu DEV | Minimum de taille par rareté partout (L-434, a496 ; `Features.RaritySizeEverywhereDev`) : porte en main et sur la tête un objet de 1 000 kg ou plus, puis un Commun minuscule ; dis si un gros objet gêne trop la vue et si les petits restent lisibles. Logique vérifiée par banc a496 (minimums 4, 5 et 7 studs, plafonds retirés au-delà de 1 000 kg, présentoirs et socle inchangés ; 39/0).

## T-399 (RÉDUIRE)

- T-399 | Clément, PC, jeu DEV | Tapis Gold v3 et panneau du tapis (L-459) : sur une boutique au niveau Gold, cours sur le tapis → la bande défile, les éclats sortent sous les pas, l'arche brille, le bouton d'amélioration est à sa place. Sur une boutique neuve, le panneau d'amélioration du tapis est à droite au niveau 1, puis à chaque amélioration. Vu par Claude en Edit : Gold v3 dans `Assets/Plots` (v1408), mêmes enfants ; `Frame/UpgradePoint` à (8,4 ; 0 ; −4) sur les 7 tapis et le Silver (v1445).

## T-418 (RÉDUIRE)

- T-418 | Clément, PC et téléphone, jeu DEV | Boucles v2 des objets exposés (L-478) : expose 3 objets différents, dont un du lot Meshy (`Z6_DragonDeDiamant` ou `Z4_TropheeDeStar`), un objet exclusif (GoldenRocket ou GoldenGramophone), puis 2 copies du même objet → chaque objet fait anticipation, geste, tenue puis retour en environ 5 s, sans saut à la reprise ; les ailes et l'étoile bougent ; après le code de Cantin, les 2 copies ne bougent plus ensemble. Vu par Claude en Edit : les 88 ID se chargent, durent 4,6 à 5,6 s, ont la bonne pose du haut ; ContractChecker sans rouge.

## T-456 (RÉDUIRE)

- T-456 | Clément, PC, jeu DEV | Sol et murs de la boutique sans scintillement (L-509) : dans une boutique à 1 rayon puis à 4 rayons, regarde de loin (depuis la porte et depuis le haut, caméra éloignée) le carrelage et le tapis de l'allée, puis le plafond du rez-de-chaussée et le sol de l'étage une fois l'étage acheté, puis le mur du fond vu de derrière → rien ne scintille. Le sol se teste dès maintenant, le mur du fond après le code de L-509. Vu par Claude en Edit : gabarit et 6 boutiques assemblés avec leurs étages, aucune paire de faces dans le même plan, carreaux à 0,03 au-dessus du sol ; reste le rendu à l'écran, de loin, en vrai Play. Code poussé (dbf60659). (repris de T-516) rien ne scintille non plus sur les murs du hub ni dans la rue de New York.

## T-462 (RÉDUIRE)

- T-462 | Clément, PC, jeu DEV | Mutations sur les objets texturés (L-512), après le code : un objet Diamond exposé est tout bleu, comme du cristal ; un objet Gold est tout doré. Code poussé (dbf60659).

## T-463 (RÉDUIRE)

- T-463 | Clément ou Cantin, PC, jeu DEV | Pose sur un présentoir (L-503), rien à coder : pose un objet sur un présentoir → l'éclat blanc et les étoiles sont environ 2 fois plus grands qu'avant et se voient de loin.

## T-496 (RÉDUIRE)

- T-496 | Clément, PC et téléphone, jeu DEV | Tapis Casino (L-539), après le code et avec l'interrupteur allumé : monter l'amélioration du tapis jusqu'au palier Casino → le tapis de la boutique devient le Casino, à la même place ; en courant, les trois rouleaux tournent sur leur axe sans sortir de la machine, le levier s'abaisse à chaque gain, et on ne bute ni sur les rambardes ni sur la machine ; le panneau d'amélioration est à sa place ; rendu de jour, de nuit et sur téléphone. Vu par Claude : taille, bande libre, triangles, aucun script, places de la bande et des points identiques au Gold, pivots, ContractChecker sans erreur, captures à côté du Gold.

## T-515 (RÉDUIRE)

- T-515 | Clément, PC et téléphone, jeu DEV | Panneau devant les boutiques des joueurs (`BB_ShopInfo` : propriétaire, revenu, meilleur objet ; Cantin 29/11 : « trop collé au magasin, on ne voit pas bien ») : le code le pose maintenant à 6 studs devant la vitre au lieu de 3 (`Config/PvP.ShopPanelForward`), même hauteur. Regarde les 6 boutiques depuis la rue et de biais → le panneau se lit en entier, n'entre pas dans la façade ni dans le décor, et ne cache pas la porte. Dis la bonne distance si 6 ne va pas (c'est un seul nombre à changer). Si c'est une autre UI devant la boutique qui gêne (panneaux d'amélioration, socle BEST ITEM), dis laquelle.

## T-561 (RÉDUIRE)

- T-561 | Clément, PC et téléphone, jeu DEV | Panneaux d'amélioration (L-607, relance de L-411) : achète les présentoirs un par un → le panneau est devant le prochain présentoir, pas au fond (reprend T-428). Code poussé (d74f6f6e), interrupteur SignAtUpgradeDev ; l'invite de repli et la portée d'achat du serveur ne changent pas.

## T-562 (RÉDUIRE)

- T-562 | Clément, PC et téléphone, jeu DEV | Tapis tenu (L-608) : monte sur le tapis, marche avec les flèches puis le joystick → tu restes dessus ; saute → tu sors. Code poussé (7ce6fc13, TreadmillLockDev) : cercle de 6 studs (V0) ; vérifier aussi que la plaque d'argent, les présentoirs et le point d'apparition ne sont pas dans le cercle.

## T-564 (RÉDUIRE)

- T-564 | Clément, PC, jeu DEV | Best item en noir (L-609) : devant ta boutique, l'objet du socle « BEST ITEM » a le contour noir de loin et de près. Code poussé (cf3138b6), interrupteur BdOutlinesRarestDev ; aucun contour sur la boutique d'un autre joueur.

## T-621 (RÉDUIRE)

- T-621 | Clément, PC, jeu DEV (après L-648 : objets au catalogue et rangés) | Objets pirates de la zone 2 : expose les 12 dans ta boutique (au moins un par rareté, dont le Kraken et le perroquet). Chacun bouge en boucle sans saut ni à-coup, l'avant tourné vers la rue, à une taille lisible à côté du perso ; la longue-vue et le tonneau bougent très peu : assez, ou à renforcer ? Porté sur la tête pendant la fuite, l'objet reste en place. Déjà vérifié par Claude en Edit (OBJ-008) : os, boucle de 2,4 s jouée sur les 12, tailles, avant, collisions, 0 script ; ContractChecker sans ligne sur ces objets.

## T-633 (RÉDUIRE)

- T-633 | Clément, PC, jeu DEV | Badge de l'antivol (L-546, a7c1fb07 ; `AntiTheftTagDev`) : ramène un objet sous antivol dans ta boutique et pose-le → un badge gris clair clipsé de travers sur la face avant, lumière rouge qui clignote, plus de chaînes ; lisible à 20 studs sur un petit, un moyen et un grand objet ; le clignotement accélère dans les 3 dernières secondes ; à « UNLOCKED! », le badge se tasse, saute en demi-tour et s'efface en 0,65 s. À juger : la lumière éteinte et la hauteur du saut (V0 du code). Pas encore de bip ni d'éclat : il faut un Sound et un ParticleEmitter sous `Body/FxPoint`.

## T-665 (RÉDUIRE)

- T-665 (OBJ-012, échelle de l'étage de la boutique, DEV v2070) : dans ta boutique, monter à l'étage par l'échelle et redescendre. On sort proprement en haut (sans rester coincé sous la rambarde) et on redescend sans devoir sauter ; on ne rate pas l'échelle en arrivant par la façade. Déjà vérifié par Claude, en Edit : 15 contrôles OK, 3,2 studs de vide devant l'échelle, garde-corps ouvert côté façade, noms du contrat PLOT_* inchangés.

## T-704 (RÉDUIRE)

- T-704 | Clément | Zones 3, 4 et 6 dans le DEV : voler puis exposer quelques objets de chaque zone (dont le T-Rex, le traîneau et la Foudre de Zeus). Chacun apparaît à la bonne taille, face avant vers la rue, sans socle ; ceux qui ont une boucle bougent ; l'icône s'affiche dans l'Index (L-751).

## T-718 (RÉDUIRE)

- T-718 | Clément | Zone 5 dans le DEV : voler puis exposer chaque objet de l'Espace. Il apparaît à la bonne taille, face avant vers la rue, sans socle ; la soucoupe, l'alien, la planète et le trou noir bougent, les autres restent immobiles ; chaque icône s'affiche dans l'Index (L-748).

## T-295 (RÉDUIRE)

- T-295 | Clément, PC et téléphone | Hub en jardin (L-322, L-329). Déjà vérifié par Claude en Edit : chemins à pied vers les 6 portes, l'arrière des 6 boutiques, les 4 stands et la zone 1 (17 sur 17) ; rien de plein dans une boutique. En Play : (1) monte sur les massifs, les terrasses et les talus : rien ne bloque ni ne fait sauter bizarrement ; (2) essaie de sortir du hub en sautant contre les murs de terre (aussi depuis les terrasses des coins) : on doit rester dedans ; (3) cours de l'arrivée à chaque porte et derrière les boutiques : rien ne gêne (sur la place, il n'y a plus que des petites fleurs, sans collision) ; le socle Rarest Pull, plus loin de la vitre, te va-t-il ?  (4) le hub te plaît-il vu à hauteur de joueur (murs de 30 à 42 avec l'herbe qui déborde, damier égal partout, brins d'herbe, chênes et sapins de tailles variées) ? (5) sur téléphone, le hub reste-t-il fluide (19 805 pièces, dont 10 673 de déco et 2 980 de murs de terre) ?

## T-325 (RÉDUIRE)

- T-325 | Clément, seul, jeu DEV | Contours « façon BD » (L-305, L-344, fusion101, a446 et a451). En Play, marche du hub à ta boutique puis dans la Superette : un contour fin bleu nuit sur le cadeau, le noob, la roue, les 4 comptoirs et leur vendeur, la porte de ta boutique, le tapis, les objets exposés, le présentoir à acheter, les panneaux d'amélioration, la vitrine (plus après la casse), les colis, l'objet sorti et ceux au sol de la boutique ; rien sur les plaques, les classements, les arches et le décor. L'élément dont l'invite s'affiche passe en blanc ; pendant l'ouverture d'un colis, plus de contour dessus. Dis si ça fait propre de face et de côté, et si 60 studs c'est assez loin. Déjà vérifié par Claude en Play : 120 colis sans ancien contour, réserve fixe de 60, blanc devant « Open », coupé pendant l'ouverture (il reste environ 0,2 s au début), 12 colis du camion sur 12 avec le contour. Ajout a473 (L-369, `Features.BdOutlinesHubDev`) : dans la zone safe, les 6 stands (4 comptoirs, cadeau, roue) et ta boutique (porte, tapis, objets exposés, présentoir, panneau) gardent leur contour à toute distance ; ton outil en main et l'objet porté, partout ; les boutiques des autres, seulement de près (à deux joueurs) ; le rouge du vol ne change pas. Pas joué par Claude au Play de fusion104 (rendu). **Mise à jour 08/12** : la liste d'objets est d'avant T-383 : les contours ne sont plus que dans le hub (`BdOutlinesHub`) ; hors du hub (Superette, colis), ne plus en attendre. (repris de T-383) ta propre vitre n'a jamais de contour.

## T-337 (RÉDUIRE)

- T-337 | Clément, en Play | Hub, zones au sol et classements (L-390). Déjà vérifié par Claude en Edit : les zones rectangulaires sont sous les 4 stands (calées sur la plaque `ShopPad`) et les disques ronds sous la roue, le cadeau et le noob, au-dessus du damier ; `ShopPad` et `WheelZone` intactes ; les classements Income et Speed ne sont cachés par rien depuis l'arrivée (rayons). En Play : (1) les zones au sol se voient-elles bien (rectangles sous les stands), et marcher dessus ouvre-t-il toujours le stand (Pawn Shop, Aura, Armes, Robux) ou la roue ? (2) les classements Income et Speed, à droite du cadeau, sur leurs pieds plus hauts, se lisent-ils depuis l'arrivée et te plaisent-ils ?

## T-390 (RÉDUIRE)

- T-390 | Clément, PC, jeu DEV | La nuit en DEV (L-450) : attends la nuit (ou passe-la par la commande de test) → le mur de nuit est une barricade (nervures, plinthe jaune et noir, feux), le couloir est fermé, les lumières de nuit et les vigiles de nuit sont là ; dis si la nuit te va. Vu par Claude : la barricade posée en Edit (v1334 et suivantes), tag `NightWall` inchangé ; la nuit refusée en DEV au Play du chef DA (`NightCycle` coupé).

## T-391 (RÉDUIRE)

- T-391 | Clément, PC, jeu DEV | Rue et ciel sans repères de travail (L-451) : marche dans le couloir, puis regarde le ciel du hub → plus de carrés bleus au milieu de la rue (repères NightPatrol), plus de pièces dans le ciel vers y 600 ; les vigiles de nuit font toujours leur ronde. Vu par Claude en Edit : les 12 repères en `Transparency` 1, même place et même tag.

## T-472 (RÉDUIRE)

- T-472 | Clément, PC, jeu DEV | Stand du prêteur (L-515), après le code : dans le hub, l'étiquette du stand du prêteur affiche « SELL ». **Corrigé le 15/12 (87932bd6)** : le code ne réécrit plus « PAWN SHOP » ; à revoir à l'œil.

## T-523 (RÉDUIRE)

- T-523 | Clément, PC (et téléphone si possible), jeu DEV | Ombres coupées (L-564) : de jour, fais le tour du hub et des zones 1 à 6. Aucune ombre ne doit manquer sous un objet que tu vois, rien ne doit paraître flotter. Dis si c'est plus fluide qu'avant. Déjà vérifié par Claude : 11 vues avant/après identiques en Edit ; ContractChecker sans ligne rouge.

## T-625 (RÉDUIRE)

- T-625 | Clément, PC et téléphone, jeu DEV | Nouvel éclairage de jour « Adapte » (L-652) : (1) dans le hub, de jour : ombres lavande, soleil chaud, rien de délavé ; un objet Légendaire exposé se voit bien (L-087) ; (2) dans la rue de la zone 1 puis dans un magasin (Jeux vidéo) : l'intérieur est un peu plus clair qu'avant ; (3) attends la nuit puis l'aube : la nuit doit rester belle (le soleil chaud, les reflets à 0,3 et la correction de couleur du jour y restent) et l'aube revient au nouveau jour. Déjà vérifié par Claude : valeurs posées et relues dans le DEV (v1942), captures en Edit identiques à l'essai du LAB, ContractChecker inchangé (33 · 59 · 7, aucune ligne rouge).

## T-640 (RÉDUIRE)

- T-640 | Clément, PC, jeu DEV (Play) | Zones 2 et 3 retouchées (L-660, MAP-009) : en courant dans la rue, la route de la zone 1 finit droite sur le sable et le sable droit sur la neige, sans marche ni arche ; aucun mot au sol en zone 3, enseignes lisibles par leur symbole ; la plage de la zone 2 se lit de loin (palmiers en maillage, ancre, rochers gris à facettes, plus aucun tenon) sans cacher les navires ; rien devant les vitres ; figurants debout et à l'échelle, sans gêner. Déjà vérifié par Claude en Edit : 0 z-fighting, 0 pièce dans les 12 studs devant les vitres, rien sous le sol, captures v6 et v7 vues par Clément.

## T-663 (RÉDUIRE)

- T-663 (MAP-021, murs invisibles des bords, DEV v2067) : faire le tour du Hub et des zones 1 à 3 en longeant les bords. On ne tombe nulle part, on ne sort pas de la map, et aucun mur invisible ne bloque un chemin normal (parcelles, tapis, boutiques, entrées des magasins). Déjà vérifié par Claude : 95 murs posés dans `Workspace/Map/Bounds_Invisible` (Hub 82, zones 1 à 4 : 13), tous les bords relevés couverts, aucun mur avec script, tag ou Highlight. Le mur `Bnd_Hub_Xm_24` (vers 16,8 ; 2,9 ; -304) borde une dalle sans chemin derrière : gardé. Pas encore de mur au-delà de x 998 (zones 4 à 6 à faire au portage).

## T-664 (RÉDUIRE)

- T-664 (MAP-012c/d, jonction des zones 2 et 3 à x 592, DEV v2070) : passer de la zone 2 à la zone 3 en courant. La bannière de la zone 3 s'affiche à la sortie du sable, juste après la proue des navires ; pas de trou, de marche ni de pièce coupée à la jonction ; la nuit, les vigiles de la zone 3 patrouillent bien devant ses magasins. Déjà vérifié par Claude : `ZoneGate_3` posé à x 592 (tag `ZoneGate`, `Zone` = 3, sans script), neige et fin de la zone 2 à 592,00, 9 points `NightPatrol` de `Zone` = 3 en place, ContractChecker sans ligne rouge.

## T-669 (RÉDUIRE)

- T-669 (MAP-013, navires de la zone 2, Clément, PC, jeu DEV, déjà posé le 10/12) : devant chacun des 2 navires, depuis la rue, la herse se voit sur 17 studs de haut et ne cache pas la vitre ; l'enseigne noire porte la tête de mort et les os croisés, lisibles de loin ; aucune bannière en double devant la vitre ; on casse la vitre et on braque comme ailleurs. Claude a vérifié dans Studio les objets posés (map013c_01, map013c_02, map013d) ; reste le rendu à l'œil.

## T-780 (RÉDUIRE)

- T-780 | Clément, DEV (`AdminAbuseThemes`) | Pluies d'admin abuse (L-791, L-843) : depuis le panneau Admin, lancer CLOVERFALL, puis MONEY RAIN, DISCO et METEOR SHOWER. Pour chacun : la pluie d'images tombe sur toute la map (pas seulement dans la rue), le ciel prend la teinte du thème, la pluie s'arrête sous un toit et pendant l'ouverture d'un colis. Si c'est bon, Cantin allume `AdminAbuseThemes` en PROD. Déjà vérifié : rien, test visuel.

## T-785 (RÉDUIRE)

- T-785 | Cantin, deux joueurs, DEV (`HeistGreedyFix`, `UnboxFullInventoryGuard`) | Braquage (audit 13/12) : J1 casse la Supérette sans entrer, J2 y entre et reste caché ; après les 10 s du chrono, J1 frappe le Kiosque : les coups portent, sans « greedy » ; avec 30 objets, maintenir E sur un colis (PNJ, camion ou fourgon) : message « Your inventory is full… » et rien ne s'ouvre. Vérifié auto : greedyfix (73), fullguard (42). À regarder : la barre de maintien qui se remplit jusqu'au refus. Repris de T-126 (16/12) : pendant que J1 ouvre un colis de rayon, J2 ne peut pas le frapper à la batte, ni lui faire déclencher une poursuite ; si J1 quitte pendant l'ouverture, l'objet reste libre sur le rayon (banc a202 : à relancer sur l'arbre actuel).

## T-786 (RÉDUIRE)

- T-786 | Cantin, DEV (`VehicleBoxZoneRarity`, `GiftZoneFromHeist`) | Raretés et cadeaux (décisions n° 1 et 5) : camion en zone 5 (ou fourgon palier 4 ou 5) : chaque objet est de la zone de son colis ; profil `BestHeistZone` 1, J2 réclamé, `WheelTest "force 2"` : objet de zone 1 (avant : 3). Vérifié auto : a530 (153), giftzone (56).

## T-787 (RÉDUIRE)

- T-787 | Cantin, DEV (`LeaderboardIncomeNow`, `StowSaveNow`) | Record et sauvegarde (audit 13/12) : noter son record « Most money/s », lancer un admin abuse Cash ×10, le laisser finir, attendre 2 min : le record ne dépasse pas le revenu sans boost ; braquer en zone 1, ranger l'objet, arrêter le serveur avant 5 min : au retour, l'objet est là. Vérifié auto : l6record, stowsave (55), relecture profonde. À surveiller : écritures DataStore à 6 joueurs avec la pluie d'objets.

## T-788 (RÉDUIRE)

- T-788 | Cantin, DEV (`LuckRushEffect`, `AdminEventGuards` ; décisions n° 9 à 11) | Admin et événements : LUCK ×3 lancé puis 5 colis PNJ → à l'écran, le « ×N LUCK » final monte environ 3 fois plus haut ; texte du fourgon juste avant la nuit : « comes back after the night » lisible. Logique vérifiée par bancs admineventguards, adminjournal, adminprod, evdecisions (Van puis Truck refusé, Night « Studio only for now. », PROD simulée sans Night ni Day, 20 refus d'un non-admin = une ligne, `/feature` au journal) ; LUCK ×3 = LiveEventShelfLuck 3 vu par Claude en Play le 14/12.

## T-790 (RÉDUIRE)

- T-790 | Cantin, DEV, compte hors du groupe (`GroupGiftClaimCache`) | Free Gift avec le vrai groupe Roblox : CLAIM 5 fois hors groupe → même message ; rejoindre le groupe, attendre 10 s, CLAIM → cadeau (cache réel de Roblox). Logique vérifiée par bancs questretry, inventairestate, ragdollstate, indextool, freegift (inventaire rempli à l'arrivée, relevé 3 à 4 s après la capture, Wrench de l'Index tout de suite, quête et annonce).

## T-792 (RÉDUIRE)

- T-792 | Cantin, DEV (`PaidEffectKept`) | Achats et récompenses (décision n° 13 ; les points 1 et 2, `Luck3Stack` et `RewardIncomeNoTemp`, passés par Claude le 14/12) : un Play avec `CashTiersDev`, `VIPPassDev` et `TrainingTiersDev` à false, puis donner ×16 Cash, VIP et ×64 Speed : effets actifs, cartes absentes de la boutique. Vérifié auto : achatsdecisions (121), a489, a38, a247. Avant `PaidEffectKept = true` en PROD : une ligne dans le `run.sh` de l807 et de l804 (rapport du lot, `agents/fix-1312/achats-decisions-rapport.md`).

## T-794 (RÉDUIRE)

- T-794 | Cantin, DEV (`CarryNeverLost`) | Objet porté jamais perdu, inventaire plein (décision 4) : avec 30 objets, ouvrir puis prendre un objet du camion, ou ramasser un objet de pluie → refusé, « Your inventory is full… », l'objet reste ; avec 29, braquer, se faire offrir un objet (panneau admin) puis arriver en zone safe → l'objet est rangé, compteur « 31 / 30 », plus aucune prise ; vol chez un joueur avec inventaire rempli pendant la fuite → l'objet est gardé ; propriétaire à l'inventaire plein qui ramasse son objet volé au sol → il revient sur son présentoir. Vérifié auto : banc carrynotlost (118 vérifications, passes on et off), bancs voisins 40 SUCCES sur 41 (le rouge, stowsave, corrigé depuis : 55). Relecture profonde conseillée avant la PROD (sauvegarde des objets). |

## T-862 (RÉDUIRE)

- T-862 | Cantin, DEV, puis Clément pour le rendu (`NextZoneTreadmillOnly`, `UnlockBannerAction` ; L-905) | Monter sur le tapis : le bandeau Next Zone descend du haut du HUD, reste, et remonte quand on descend. Bandeau Unlock (assez d'argent) : BUY du tapis achète tout de suite (« Treadmill Lv N ») ; BUY d'une arme ou d'un trail ouvre la boutique directement sur la carte (loin du comptoir : un message, puis la boutique s'ouvre sur la carte à l'arrivée). Déjà vérifié au banc bandeaux (70 vérifications). |

## T-863 (RÉDUIRE)

- T-863 | Cantin, DEV, une fois `UI_Rewards` posé (`RewardCashSpeed`, `DailyDragonEgg`, `UiTwinkle`, `RewardsCardsV23` ; L-904) | Récompenses : chaque argent du Daily et du temps de jeu donne aussi de la vitesse (« +X speed », comme le HUD) ; jour 7 = Dragon Egg (inventaire plein : refusé, rien de perdu) ; étoiles qui scintillent sur le jour 7 ; case prête « READY! », touchée = réclamée. Déjà vérifié au banc recompenses1412 (123 vérifications) et par une relecture profonde. Argent : PROD seulement après ce test. |

## T-865 (RÉDUIRE)

- T-865 | Clément, DEV, téléphone (844 × 390) puis PC (`TutorialV5Fix` ; L-905, 4 défauts du 14/12) | Rejouer le tuto avec un profil remis à l'étape 1 : (1) chevrons jaunes `FX_Tuto_GroundArrows` posés au sol du joueur vers l'objectif, flèche rouge `FX_Tuto_Arrow3D` dans le monde, plus de chevrons 2D sur le joueur ; (2) SELECT YOUR FISTS et les autres cases : rectangle, flèche et main pile sur la case (plus de 58 px de décalage) ; (3) GO TO YOUR SHOP : le rectangle englobe toute la boutique ; (4) pendant le tuto, ADMIN et les colonnes de boutons du HUD cachés, rendus à la fin. Déjà vérifié au banc tutov5 (236 vérifications) et par 18 bancs du tuto ; Studio pas ouvert pendant le codage : les positions exactes sont à voir en jeu. Reprend aussi T-716 (tri du 15/12, docs/claude/notes/2026-12-15_tests-retires.md). |

## T-866 (RÉDUIRE)

- T-866 | Clément (rendu), DEV (`BarsHpStyle`, `UiMatchMockups` ; L-853, L-900) | Barres créées par le code (tuto : `ProgressBar`, `GoalBar`, `HoldRing.Fill`) au style de la barre de PV ; L-900 : boutique sans cartes d'exemple dans `GridLarge` / `GridWide`, `UI_Offline` qui attend la fermeture des autres fenêtres, plus de reflet sur un bouton grisé ni sur les ombres, « READY! » sur la case prête, images du Free Gift préchargées, solde dans `BalanceBox.BalanceLabel`, `UI_Upgrades` qui cache le reste de l'UI. Déjà vérifié au banc ui1412 (125 vérifications) et 35 bancs voisins. |

## T-867 (RÉDUIRE)

- T-867 | Cantin, deux serveurs et deux comptes, DEV, une fois `UI_Poll` posé (`AdminPollsTab`, `AdminTitlesTab` ; L-856) | Admin : POLLS → lancer un sondage (question + 2 à 4 réponses) : les joueurs le voient, votent une fois chacun (un 2e vote refusé), END NOW le ferme ; titres de la semaine : AWARD donne FASTEST, RICHEST ou BEST THIEF jusqu'au lundi 00:00 UTC, un seul détenteur par titre et par semaine, même sur deux serveurs ; GIVE TITLE donne un titre pour toujours (gardé au rejoin). Un compte non admin ne voit ni ne lance rien. Déjà vérifié au banc adminv6b (100 vérifications) et par une relecture profonde (le cas des deux détenteurs a été corrigé). Sauvegarde : PROD seulement après ce test. |

## T-868 (RÉDUIRE)

- T-868 | Cantin, DEV, téléphone puis PC (`TreadmillAd`, `PreRollWait` ; L-911) | Pub récompensée du tapis : sur son tapis, la carte « Watch ad » apparaît si une pub est disponible (sinon rien : jeu DEV sans doute pas éligible) ; pub vue jusqu'au bout → ×2 sur les gains du tapis 30 s, compteur qui continue même si on descend ; ailleurs que sur son tapis, jamais de carte. Pre-roll : arriver sur téléphone avec une pub de chargement → boutique, argent et tuto seulement une fois dans le jeu ; ligne de log `[DataService] … pub de chargement finie après N s`. Déjà vérifié : banc l911 (170 vérifications), relecture profonde (0 critique), `Player.Presence` = `Connected` en Play Studio (aucune attente). |

## T-870 (RÉDUIRE)

- T-870 | Clément (rendu), puis Cantin, DEV (`BubblePaidTints` ; L-914) | Bulles payantes du tapis à la couleur de leur icône : sur son tapis, attendre (ou faire apparaître) des bulles ×10, ×20, ×50 et ×100 → ×10 violet, ×20 rouge, immobiles ; ×50 et ×100 arc-en-ciel qui tourne sans arrêt (un tour en 4 s) ; ×7 payante et bulles gratuites comme avant ; « animations réduites » des réglages : rien ne tourne. À juger : couleurs à côté des icônes, vitesse de rotation, liseré doré gardé ou non. Déjà vérifié : banc l914 (28 vérifications, passes allumée et coupée : couleurs, angles, ×7, modèle intact, repli), typecheck A/B identique. | **16/12 (Clément, bulles ×10/×20/×50/×100 vues sur le tapis en Play DEV)** : couleurs OK ; **retirer le liseré (contour) jaune** des bulles payantes. Test gardé jusqu'au retrait.

## T-875 (RÉDUIRE)

- T-875 | Clément (rendu, avec ses films), puis Cantin, DEV, PC puis téléphone (`UnboxCinemaV22` ; L-912, L-922) | Cinématique v22b en jeu : ouvrir un colis de rayon avec 0, 2 puis 4 réussites de crochetage → le film de Clément (caméra, caisse qui blanchit, LUCK avec PERFECT à chaque réussite, index, « 1 IN », poids, mutation, sons) puis l'objet en main ; mourir ou se faire attraper pendant le film → rien ne reste à l'écran ; Clément : `CinemaV22Scene.Reference("Or" | "Commun" | "Grosse")` dans la supérette de la zone 1, à comparer à ses films. Déjà vérifié : banc cinemav22 (1 875 vérifications : fichier de Clément identique hors 21 blocs ADAPT déclarés, films joués jusqu'au bout, deux ouvertures qui se chevauchent, fermeture en cours), 69 bancs voisins verts, typecheck identique. |

## T-877 (RÉDUIRE)

- T-877 | Cantin, DEV, PC puis téléphone (`LockShopServerRange` ; audit du 15/12) | Verrou de boutique contrôlé par le serveur : à sa porte (invite sur le bouton rouge `ShutterButton`), verrouiller marche du premier coup, aussi sur téléphone avec de la latence (aucun refus à tort) ; le bouton au sol quand Clément l'aura posé ; acheter Lock 10 min depuis le couloir : il s'applique (achat jamais refusé pour la distance). Un script qui verrouille depuis le couloir n'est plus accepté (vérifié par banc). Déjà vérifié : banc lockshoprange (43 vérifications : 12 studs acceptés, 25 refusés, porte d'un autre joueur refusée, coupé = comme avant ; mutants rouges), relecture profonde sans critique, 16 bancs voisins verts. |

## T-878 (RÉDUIRE)

- T-878 | Cantin, DEV puis PROD (`RtbfKeysFix` ; audit du 15/12, droit à l'effacement) | DEV : écrire un message à la boîte aux lettres, attendre 30 s, onglet MAIL du panneau admin : le message est là, expéditeur « Anonymous » (plus d'UserId gardé). PROD seulement (le journal admin n'écrit qu'en vraie PROD), après accord de Cantin et interrupteur allumé par ConfigService : donner un objet à un autre joueur, onglet LOG : la ligne est là, cible « a player ». Déjà vérifié : banc rtbf (53 vérifications : aucune clé ne mêle deux UserId, AwardTitle et commande d'un non-admin anonymisés, échec d'écriture sans perte, LOG sans doublon), relecture profonde corrigée, 6 bancs admin verts. (repris de T-832) DEV : un appui sur un jour d'avant dans l'onglet MAIL change la liste. |

## T-879 (RÉDUIRE)

- T-879 | Cantin (deux comptes), puis Clément (rendu), DEV, après pose et renommage de l'admin v10 (`AdminF2R` ; L-918, L-923) | Panneau admin v10 : choisir un autre joueur dans PLAYERS puis GIVE (l'objet va bien à lui) ; ANNOUNCE (texte, durée, THIS/ALL) ; MEGA (luck, lock, force, puis Clear) ; STOP d'un boost lancé dans ABUSE ; RESET d'un poste puis RESET WHOLE PROFILE avec la confirmation (sur un compte de test) ; un sondage en cours puis End ; l'onglet choisi est marqué. Déjà vérifié : banc adminf2r (207 vérifications sur la maquette v10, ancien écran et coupé comme avant), 21 bancs admin verts, contrat sans rouge pour le renommage. Repris de T-742 (16/12) : l'étiquette de cible nomme le joueur choisi ; si la cible quitte, retour à soi (« You ») avec un message. |

## T-880 (RÉDUIRE)

- T-880 | Clément (rendu), puis Cantin, DEV, après pose et renommage de l'Index v18c (`IndexF2R` ; L-917, L-927) | Ouvrir l'Index : les 6 zones se suivent en défilant, chaque en-tête a sa couleur, son nom, sa barre et son bouton (LOCKED, CLAIM quand la zone est complète, CLAIMED ensuite) ; une carte ouvre sa fiche (rareté, mutations, gains) ; objet pas trouvé en silhouette ; CLAIM ALL quand plusieurs zones sont prêtes ; onglet MUTATIONS. Déjà vérifié : banc indexf2r (356 vérifications), 9 bancs Index verts, contrat sans rouge pour le renommage. Repris de T-871 (16/12) : une carte ouvre sa fiche avec EARNS et l'icône à la couleur de la rareté ; Clément juge les couleurs des cartes et du BigIcon. |

## T-881 (RÉDUIRE)

- T-881 | Clément (rendu), DEV (`AdminF2R`, `UiMatchMockups` ; L-918, L-915, L-927) | Admin v10 : la cible (« TARGET : » vert, nom blanc), le sondage en cours, les boosts de la cible et la fenêtre RESET s'affichent en deux couleurs comme ta maquette ; boutique v26 : aucune carte Server Luck n'a de bouton cadeau. Déjà vérifié : bancs adminf2r (209 vérifications, textes exacts) et boutique1412, 15 bancs verts. | **16/12 (Clément, captures `docs/claude/captures/2026-12-16_seance3/`)** : « TARGET : » vert + nom blanc OK ; Server Luck sans cadeau OK ; **le sondage lancé n'affiche aucune fenêtre pour y répondre** (seulement « A poll is running: END NOW first ») ; boosts de la cible : pas trouvés par Clément (où s'affichent-ils ?) ; en-têtes POLL et RESET d'une seule couleur (jaune) : est-ce voulu ? Test gardé.

## T-883 (RÉDUIRE)

- T-883 | Cantin, DEV, compte neuf puis compte ancien (`StarterPackAuto`, `AutoOfferQueue` ; L-467, L-928) | Attention : la remise à zéro admin garde le drapeau « déjà proposé » (`Monetization.StarterAutoShown`) : un compte neuf par essai. Finir le tuto : 3 min après, le Starter Pack s'ouvre seul (écran de Clément, ou la boutique Robux en attendant), une seule fois ; NO THANKS (ou la croix) le ferme ; le Free Gift ne s'ouvre pas moins de 3 min après ; rien ne s'ouvre pendant une poursuite ou une ouverture de colis ; en rejoignant, plus rien. Compte ancien dont l'heure d'offre court : 3 min après l'arrivée ; heure écoulée ou pack acheté : jamais. Déjà vérifié : banc l467offres (61 vérifications), 16 bancs voisins verts ; relecture profonde sans point critique (achat sans clic attrapé par le banc, 113 vérifications). Repris de T-149 (16/12) : compte neuf : la carte `Featured` (pack de départ) est visible avec son minuteur ; offre finie ou pack acheté : `Featured` caché, les autres cartes en place (sous-cas « compte ancien, heure écoulée »), sans achat réel. |

## T-884 (RÉDUIRE)

- T-884 | Cantin, DEV (`TreadmillLevelRobux` ; L-467, L-928) | Sur son tapis, le panneau montre un bouton Robux « +1 LEVEL » au prix du palier (19 R$ aux 6 premiers achats, 39, 79, 149 puis 299) ; un achat monte le tapis d'un niveau, comme l'achat en $ ; bouton caché pendant le tuto, au niveau max et sur le tapis d'un autre ; deux clics rapides n'ouvrent qu'une fenêtre. Produits DEV créés le 15/12 (Tier 1 à 5). Déjà vérifié : banc l467level (299 vérifications, 6 passes dont « prod » : rien ne s'allume en PROD), relecture profonde (2 défauts corrigés : fenêtre unique, palier offert qui expire au bout de 2 min), 19 bancs d'achats verts. Avant la PROD : prix validés par Cantin, 5 produits PROD hors vente, `TutorialNoPaidOffers` allumé avec. |

## T-885 (RÉDUIRE)

- T-885 | Cantin (achat, déjà allumé dans le DEV), puis Clément (rendu), DEV (`BannerRemoteBuy`, `TreadmillAd` ; Cantin 16/12), parcours boutique et tapis | (1) Bandeau du haut « NEW TRAIL UNLOCKED! » → BUY : la traînée se voit derrière soi tout de suite. (2) Monter sur son tapis quand la carte « Watch ad » apparaît : petit pop (de 60 % à 100 %, léger rebond, 0,35 s), à juger. Logique vérifiée par bancs panneaux1612 (EquipCosmetic envoyé après l'achat d'un trail du bandeau) et l911 ; l'ancien point (3) (étiquette de rareté retirée au début de l'ouverture) est prouvé par crochetarbre, v22fixes, cinemav22, v22partout (revu avec Cantin le 17/12).

## T-886 (RÉDUIRE)

- T-886 | Cantin (compte neuf ou tuto remis à zéro, PC puis téléphone), puis Clément (rendu), DEV (`TutorialDirectRoll` ; L-941), séance du tuto | Ouvrir les deux colis du tuto : juger le rendu, le rythme, la caméra et le compteur du défilement direct (ni film, ni caisse, ni coups), puis la révélation et le poids. Logique vérifiée par bancs t2tuto (choix de l'ouverture, départ direct, film v22b hors tuto) et tutogift ; cadeau de fin (Galaxy Projector, message) validé par Cantin le 16/12.

## T-889 (RÉDUIRE)

- T-889 | Cantin, DEV (`RewardsReadyLabel`), parcours récompenses | Daily avec l'inventaire plein : l'alerte « INVENTORY FULL! » se voit par-dessus la fenêtre des récompenses (non vérifié). Logique vérifiée par banc rewardsready (60 : « 15 MIN » à l'arrivée, « READY! » à 15 min, prise au toucher, puis redit « 15 MIN » ; cause : texte d'exemple de `Preview_3`).

## T-890 (RÉDUIRE)

- T-890 | Clément (rendu), DEV (`RewardsTextShadow`, `UpgradesListSlots` ; 16/12 nuit), parcours boutique et récompenses | (2) Récompenses : « Sledgehammer » et les autres textes sans ombre sombre décalée (J2, J7, temps de jeu) ; la page Free Gift reste neutre pendant le chargement. (3) Upgrades : chaque onglet montre ses lignes à leur place, rendu correct. Logique vérifiée par bancs boutiquev26 (plus de « x1 » sur Lock 10 min et Sleeping Guards, « MAX » au dernier palier), rewards1612, upgclic (toutes les lignes présentes, appui hors d'un bouton visible sans achat).

## T-891 (RÉDUIRE)

- T-891 | Cantin, DEV (`UnboxCinemaEverywhere` ; 16/12 nuit), parcours ouverture des colis | Ouvrir un colis des récompenses (jour, semaine, temps de jeu) et de la roue : le film d'ouverture de Clément (v22b) est bien posé devant le joueur. Logique vérifiée par bancs v22partout (film partout, caisse exclusive à l'ancienne, L-947), cinemav22, murnuit (mur de nuit sur plusieurs nuits, bug du 16/12), zonelight (lampe de zone 3 à 13,3 studs).

## T-438 (RÉDUIRE)

- T-438 | Clément, PC et téléphone | Carte ITEM SECURED et `BB_Gain` (L-407, L-476, a507) : vole un objet qui a son icône → la carte montre l'objet, pas une caisse. Sur le tapis, « +1 » puis « +250 » : le nombre reste collé à la chaussure et le groupe reste centré. Vu par Claude : bancs a507 (icône ou BoxIcon caché, largeur du texte). Vu par Claude (Play du lot 1) : 30 cartes avec le revenu du serveur ; l'icône de l'objet montrée, la caisse cachée. À corriger (lot 3, code) : le label `Weight` garde ton texte de maquette (« 85 KG » pour un objet de 5 kg), le code ne le remplit pas encore.

## T-449 (RÉDUIRE)

- T-449 | Clément, PC et téléphone, jeu DEV | ITEM SECURED et annonces (L-396, L-465, L-405, a521) : ramène un Commun, un Légendaire et un Mythique : objet 3D qui tourne, sunburst par palier, flash de la couleur de la rareté, poids juste sur la carte. Avec deux serveurs : un gros objet est annoncé sur l'autre. Vu par Claude (Play du lot 3) : poids juste (« 2.5 kg », « 17.6 kg »), flash gris d'un Commun. Reste : Légendaire et Mythique, téléphone, deux serveurs. **Raté chez Cantin (28/11)** : une banane (objet faible) ramenée chez lui, et aucune carte ITEM SECURED. La carte doit sortir pour tout objet ramené : correctif en cours (a535). **Corrigé (a534, poussé 877dafc4)** : les objets d'un ancien catalogue, invisibles, étaient comptés dans les 30 places de l'inventaire ; le rangement de la banane était refusé, donc pas de carte. À rejouer avec le même compte : la banane donne la carte.

## T-747 (RÉDUIRE)

- T-747 (L-770, Clément, PROD ou DEV après les correctifs de Cantin) : quitter et revenir : l'inventaire est là ; les cadeaux de 20 et 60 min donnent ce qu'ils affichent, sans valeur folle ; on peut rentrer à nouveau dans la boutique d'un autre joueur ; une arme plus forte coûte plus cher ; le bouton « x2 SPEED » n'affiche qu'un texte.

## T-894 (RÉDUIRE)

- T-894 | Cantin, DEV (`UnlockBannerAlways`, `AlertBadgeOpens`, `ShowcaseOpensShop`, `AutoEquipFastestTrail`, `ShopLikesBot` ; 17/12), parcours boutique et HUD | Seulement ce qui se voit (la logique est prouvée par les bancs panneaux1612, alertclic, vitrine1712, trailrapide, likesbot, l911) : (1) fermer un bandeau Unlocked par la croix : il redescend en glissant environ 30 s plus tard tant que l'achat reste payable ; (2) cliquer sur le coin qui dépasse d'un « ! » (Index, Récompenses, Upgrades) : l'écran s'ouvre une seule fois, au bon onglet ou à la bonne zone ; (3) marcher sur la caisse exclusive du hub ou cliquer son bouton : la boutique Robux s'ouvre déjà défilée sur Exclusive Crate ; (4) acheter un trail plus rapide (argent du jeu) : il apparaît tout de suite derrière soi ; (5) seul, devant le socle BEST ITEM du bot : invite « Like », le chiffre passe de 0 à 1 ; (6) après le tuto, la carte « 2X SPEED / Watch ad » n'apparaît jamais hors du tapis. |


# Troisième passage (17/12 après-midi, décision de Cantin : critères techniques sans preuve sortis des fiches, au suivi technique `docs/claude/chantier-tests/suivi-technique.tsv`)

## T-015 (RÉDUIRE)

- T-015 | Ironix, seul | Son du Claim hors ligne (L-097) : Préparer : Studio, `OfflineTest "<toi> 3600"`. Faire : cliquer Claim. Observer : l'argent versé = la somme affichée, une seule fois, l'écran se ferme ; les deux sons (Offline_Claim puis Cash_Collect) s'enchaînent bien. Problème si : argent différent, sons trop proches ou trop forts. Déjà vérifié auto : offlinex2 (crédit exact et fermeture, simulés). Durée : 1,5 min.

## T-030 (RÉDUIRE)

- T-030 | Ironix, à deux | Camion et coffre de la Fortune Tower cassés à deux : Préparer : `duo-pvp` ; panneau admin StartEvent Truck ; `FortuneTest` (Studio seulement) puis Open. Faire : Casser le camion à deux, ramasser un colis ; puis frapper à deux le coffre de la Fortune Tower jusqu'à la porte. Observer : même barre de PV chez les deux, explosion et colis au même moment, sans désynchronisation visible ; au coffre : la barre baisse chez les deux, la porte disparaît, on entre (aucune preuve sur le coffre). Problème si : barre ou colis désynchronisés, PV du coffre non partagés, entrée impossible. Déjà vérifié auto : a27 (104 : PV partagés du camion, explosion, 12 colis au sol). Durée : 2 min.

## T-034 (RÉDUIRE)

- T-034 | Ironix ou Clément, téléphone | Écrans et boutons d'au moins 44 px de haut (ancienne L-104 ; reprend la partie téléphone de T-133, T-138 et T-202) : sur un vrai téléphone, tous les écrans, dont la boutique Robux (L-203, L-204, L-208 point 5, L-233, a238) : boutons d'au moins 44 px, aucun texte coupé, pas de décor suspendu ; fais défiler la boutique Robux au doigt jusqu'en bas → fluide, boutons d'au moins 44 px, la dernière rangée (3 h, 5 h, 12 h) entière, les noms des cartes lisibles. Pas joué par Claude (14/11) : il faut un vrai téléphone (toucher, glisser, pincer, taille réelle des boutons). Repris de T-201, T-139 et T-168 (16/12) : sur la boutique Robux, au vrai téléphone sans payer : un clic sur un prix donne la lueur (contour de 5 px) puis un fondu à la fermeture de la fenêtre d'achat annulé, et le HUD caché revient ; le décor est caché ; les prix à 3 ou 4 chiffres de la page Cash se lisent. Vérifié par Claude (16/12, mesure MCP des 48 écrans dans un cadre de 844 × 390) : boutons sous 44 px listés en L-944, à agrandir par Clément ; tous les textes tiennent (TextFits). Reste : un vrai téléphone après sa pose.

## T-047 (RÉDUIRE)

- T-047 | Ironix, seul | Saut de Glitch porté (L-131) : Préparer : GiveItem avec la mutation Glitch (panneau admin), si possible un objet à décalques ; le porter puis l'exposer. Faire : Porter l'objet Glitch quelques secondes en marchant, puis regarder le même objet Glitch animé exposé dans la boutique. Observer : Un saut net environ toutes les secondes (la période n'est pas prouvée par banc) ; les décalques restent à leur place pendant le saut ; le saut paraît net, sans tremblement du portage ni de l'idle. Problème si : le saut est flou ou irrégulier, un décalque bouge ou disparaît, le portage ou l'idle tremble. Déjà vérifié auto (bancs) : a125 (le saut a lieu, copie décalée, aucune pièce déplacée). Durée : 2 min.

## T-051 (RÉDUIRE)

- T-051 | Ironix, seul | Sensation du rythme de 5 coups par seconde (vague 40, L-157) : cliquer vite sur une vitrine ne doit pas sembler « perdre » des clics, l'animation suit. Vu par Claude : plafond côté serveur et clic gardé (bancs).

## T-060 (RÉDUIRE)

- T-060 | Ironix, seul | Sensation des sauts contre les rayons (L-140, L-164) : dans la Superette et le MagasinDeJouets, saute plusieurs fois contre une gondole et un grand meuble → on ne s'y accroche pas, on retombe dans l'allée, et le mur invisible ne se sent pas comme un obstacle bizarre (pas de rebond étrange, pas de perso bloqué). Vu par Claude : aucune image en grimpe sur 6 à 14 sauts, retour au sol en moins de 0,41 s, aucune fausse alerte « Fly ».

## T-065 (RÉDUIRE)

- T-065 | Ironix, seul | Appui réel sur E (L-166, a148, a152) : Préparer : Studio, StartEvent Truck, FortuneTest, boutique avec un objet et un présentoir. Faire : maintenir E sur Open, Steal, Take, Display, aussi en courant ; rapporter un colis du coffre en zone safe ; regarder les colis restants après le départ du camion. Observer : invites à la bonne portée, maintien OK ; colis restants (jusqu'à 61 s, sans collision) gênants ou non ; le colis du coffre est dans l'inventaire comme un colis du camion, sans perte ni doublon. Problème si : invite absente, colis perdu ou doublé. Déjà vérifié auto : aucun retenu (a152 assertions non lues). Durée : 3,5 min.

## T-071 (RÉDUIRE)

- T-071 | Ironix, à deux | Bonus d'amis (L-168) : Préparer : deux comptes réellement amis Roblox dans le même serveur DEV, un présentoir chacun. Faire : Lire `FriendsInServer` et `FriendBonus` chez les deux, puis comparer le revenu d'un présentoir avec et sans l'ami. Observer : 1 et 0,15 chez les deux (le vrai `IsFriendsWith` ne se simule pas) ; revenu des présentoirs ×1,15 (aucune assertion). Problème si : 0 et 0, ou revenu inchangé. Déjà vérifié auto : a160 (74 : calcul du bonus et attributs, `IsFriendsWith` simulé). Durée : 3 min.

## T-082 (RÉDUIRE)

- T-082 | Ironix, seul | Rendu de `BB_Carry` (L-170) : Préparer : GiveItem : un objet Tiny, un Big, un Rainbow (panneau admin). Faire : Porter chaque objet à tour de rôle (Tiny, Big, Rainbow), regarder le billboard au-dessus de la tête, de face et en tournant la caméra. Observer : Le billboard et l'arc-en-ciel sont lisibles ; le billboard est bien placé pour Tiny comme pour Big (placement non prouvé par banc) ; le style suit la mutation. Problème si : billboard coupé, trop haut ou trop bas selon la taille, illisible, arc-en-ciel figé. Déjà vérifié auto (bancs) : a158 et a125 (style du BB_Carry par mutation). Durée : 2 min.

## T-087 (RÉDUIRE)

- T-087 | Ironix, PC et téléphone | Témoin qui filme la casse (L-185, L-172, a182, a221 ; L-260 ; reprend T-180 et T-231) : frappe une vitrine de zone 1 → un témoin marche vers la vitre pendant que son « ? » monte ; 8 s plus tard, « ! », appel, puis le policier ; le passage de sa course à la photo paraît-il fluide ? après l'appel, il prend des photos avec un flash qui part de son téléphone ; fuis ou entre en zone safe → il reprend sa balade. Dis si le flash se voit bien, et juge le rendu du flash, de la course et de la foule, sur PC et sur téléphone. Pas vu en Play par Claude ; vérifié au banc a182. Raté le 2026-11-15 (Cantin) : le témoin trop loin arrive trop tard à la vitre (a196, vague 60) ; le flash se voit mal et le téléphone n'est pas droit dans la main (L-191, à Clément). **Corrigé en partie (fusion54, a196, 2026-11-15), à refaire** : un témoin à 100 studs arrive à la vitre avant le « ! » (il marche plus vite, au plus 32 studs/s), et le flash part 2 fois ; le visuel du flash et du téléphone reste à Clément (L-191, L-193). Vérifié au banc a196. **Refait par Clément (2026-11-16, L-191)** : flash plus fort et net, téléphone redressé dans la main des 12 témoins. À revoir en Play. Vu par Claude le 2026-11-18 : freinage de 24 à 4 studs/s sur ses derniers studs, rotation en 0,36 s, fondu de la course à la pose en 0,34 s.

## T-092 (RETIRER)

- T-092 | Ironix, seul | MAJ et Admin Abuse du samedi (L-186) : Préparer : écran des codes. Faire : l'ouvrir et regarder une minute. Observer : le compte à rebours vise le samedi 16 h Paris et baisse chaque seconde ; l'Admin Abuse ×2 part seul le samedi (journal du 12/12 ou samedi 19/12). Problème si : compte figé ou absent. Déjà vérifié auto : a511 (calcul, bascule d'horloge). Durée : 1 min.

## T-103 (RÉDUIRE)

- T-103 | Ironix, seul | Capture mise en scène (L-192, L-184, a192, a252 ; L-264 ; reprend T-235) : fais-toi attraper par un vigile avec un objet, de jour puis de nuit → HUD et musique coupés, « CAUGHT! » tamponné ; de nuit, bandes noires au renvoi à la base ; tout revient ensuite ; environ 2 s après la scène, la caméra revient derrière ton perso et tu peux la tourner à la souris. Vu : la capture se déclenche de jour comme de nuit (Claude, 16/11), et la caméra est maintenant le plan large de côté d'a252, validé par Cantin le 2026-11-18 ; Claude a vu le 2026-11-19 la caméra repasser en `Custom` et suivre le perso ; reste pour toi : le tampon, la musique coupée, les bandes noires de nuit et la souris.

## T-104 (RÉDUIRE)

- T-104 | Ironix, seul | Alerte et HUD en poursuite (L-192, L-184, a192) : casse une vitrine → 1er palier (`HeistHint` s'il est posé), puis « RUN! » et bords rouges qui battent toutes les 1,2 s ; pendant la poursuite, le HUD se cache sauf `UI_Chase`, et le chrono (`DropButton` retiré, fusion98, a415), et le vigile qui te poursuit est en rouge ; à la fin, tout revient ; même chose sur téléphone. Vu par Claude le 2026-11-16 : `UI_Chase` s'affiche pendant la poursuite avec le HUD réduit, les battements de cœur partent sous 10 studs, tout revient à la fin ; reste pour toi : « RUN! », les bords rouges, le vigile en rouge et l'essai sur téléphone. Vérifié aussi au banc a192. Repris de T-035 (16/12) : la poursuite et la casse se lisent sur un vrai téléphone (toucher, taille réelle), pas seulement dans l'émulateur.

## T-136 (RÉDUIRE)

- T-136 | Ironix, PC et téléphone | Présentoirs et réserve (L-202, L-208 point 3, a206) : Préparer : Objets non exposés (GiveItem un à la fois), présentoirs pleins puis libres ; simulateur téléphone ; un ancien compte avec des objets non exposés. Faire : Ouvrir l'écran des présentoirs et la réserve ; retirer un objet en main et en réserve ; Display Best ; poser depuis la réserve jusqu'à « No free display » ; connecter l'ancien compte. Observer : Tout fonctionne (ouverture, fermeture, retrait, Display Best, pose depuis la réserve, « No free display », « +$/s » qui vole jusqu'au Cash) ; le rendu de l'écran et de la réserve est bon sur PC et sur téléphone ; l'ancien compte retrouve ses objets non exposés dans la réserve, sans perte ni doublon. Problème si : un objet disparaît ou se duplique, un message manque, l'écran déborde sur téléphone. Déjà vérifié auto (bancs) : aucun banc au lanceur (Claude l'a vu en Play le 16/11 : ouverture, retrait, Display Best, pose, « No free display »). Durée : 4 min.

## T-191 (RETIRER)

- T-191 | Ironix, à six, PC | 6 boutiques à six joueurs (L-232) : Préparer : Studio, Test > Clients and Servers à 6 ; Max Players = 6 dans les paramètres des trois places. Faire : Lancer à 6, lire la sortie du ContractChecker, ouvrir Game Settings de chaque place pour Max Players. Observer : chacun reçoit sa boutique et son tapis ; aucune ligne « 6 sur 8 » (PlayerPlot et Treadmill = 6) ; Max Players = 6 sur DEV, TEST et PROD (aucune preuve). Problème si : un joueur sans boutique, une ligne « 6 sur 8 », Max Players différent de 6. Déjà vérifié auto : a185 (23 : ordre d'attribution des bases, mais ni 6 joueurs ni 7e refusé). Texte « bot sur _06 » retiré (BotShop coupé). Durée : 4 min.

## T-195 (RÉDUIRE)

- T-195 | Ironix, téléphone, compte neuf | Premier braquage au téléphone (L-233, a239) : Préparer : compte neuf, vrai téléphone. Faire : chronométrer du lancement au premier objet exposé, pendant le passage téléphone de T-857. Observer : moins de 90 s (58 s calculé) ; l'étape où tu hésites en lisant les bulles. Problème si : plus de 90 s. Déjà vérifié auto : aucun retenu (tutotelemetry, assertions non lues). Durée : 1 min.

## T-214 (RÉDUIRE)

- T-214 | Ironix, à deux, PC | Chance du serveur ×2 / ×4 / ×8 à deux (`ServerLuckDev`) : Préparer : `duo-pvp` ; `MonetizationTest <joueur> ServerLuck2`, puis 4, puis 8 ; Box Luck 5 donné ; `RobuxShop` allumé. Faire : Acheter ×2, puis ×4, puis ×8 à la suite, regarder les deux écrans, ouvrir un colis avec Box Luck 5 sous ×8 ; faire un seul vrai achat Robux. Observer : annonce et bannière « ×2 LUCK for 30 min! » à 29:59 chez les deux, son `Shop_Buy`, chaque palier monte tout de suite et le plus faible reprend son reste ; chance d'un colis Box Luck 5 × ×8 × 1,5 (aucune assertion explicite) ; vrai achat Robux (prix, reçu, débit : joué par Cantin, C2). Problème si : l'autre joueur ne voit rien, palier qui ne monte pas, mauvais reçu. Déjà vérifié auto : serverluckstairs (156) et a247 (34) : escalier et file ; achats1312 (234) : refus, pas de double don ; a476 (76) et chancesvraies (54) : chances. Durée : 4 min.

## T-244 (RÉDUIRE)

- T-244 | Ironix, téléphone | Relâcher une invite de maintien sur téléphone (a265) : Préparer : zone 1 de jour, vitrine cassée, vrai téléphone. Faire : Commencer à ouvrir un colis, glisser le doigt hors de l'invite à la moitié, rappuyer ; idem sur un objet. Observer : rien ne s'ouvre ni n'est pris avant la fin du 2e appui, un maintien complet réussit du premier coup (aucune preuve du Cancel et ré-appui) ; le relâché se sent bien au doigt. Problème si : ouverture ou prise au 2e appui trop tôt, ou maintien refusé. Déjà vérifié auto : rien sur Cancel (a10 : heist PNJ seulement) ; a105 et a116 : chemin heureux. Durée : 3 min.

## T-245 (RETIRER)

- T-245 | Ironix, à deux | Vol d'un objet posé au sol, relâché à la moitié (a265) : Préparer : `duo-pvp` ; B pose un objet au sol de sa boutique, A casse la porte. Faire : A maintient « Steal » sur l'objet, relâche à la moitié, rappuie 1 à 2 s plus tard ; puis un maintien complet. Observer : rien n'est pris avant la fin du 2e maintien ; un maintien complet prend l'objet du premier coup, une seule fois ; le serveur refuse l'appel sans étape et l'étape inconnue ; durée 2 s en DEV (`StealHoldLongerDev`), 1 s en PROD (aucune preuve sur ces quatre points). Problème si : objet pris trop tôt ou deux fois, ou maintien complet refusé. Déjà vérifié auto : rien : a10 ne couvre que le heist PNJ. Durée : 3 min.

## T-249 (RÉDUIRE)

- T-249 | Ironix, seul | Quêtes et roue à l'écran (vague 80, a266, L-268) : une fois `UI_Quests`, `QuestsButton` et `WheelButton` livrés par Clément, ouvre les quêtes, lis-les, réclame une quête finie ; ouvre la roue (bouton ou zone du hub), fais ton tour gratuit → l'écran se lit bien, la roue s'arrête sur le lot donné, les pastilles s'allument et s'éteignent quand il faut. Vérifié par Claude dans Studio le 20/11 (sans écran) : progression, lots, refus des doubles, tour gratuit par jour, BOX et RARE BOX de la bonne rareté. Avec un compte dont l'objet le plus haut est en zone 5, réclame aussi la quête StealPlayer → un Légendaire de zone 5 arrive (Notify et inventaire). Vague 81 (a268) : StealPlayer en zone 6 donne un Secret, vérifié par Claude le 20/11 ; en zone 5, seulement par un appel direct au serveur.

## T-252 (RÉDUIRE)

- T-252 | Clément ou Ironix, seul, PC | Foule du braquage : allure, rendu et sons jusqu'à la fin du vol (fusion84, a289, L-274, L-278 ; L-232, a236 ; L-235, a240 ; reprend T-192 et T-203) : braque un magasin de jour, sors avec l'objet et rentre en base → la foule apparaît sans qu'on la voie se construire ; des deux côtés du passage elle a l'air naturelle : accessoires et pancartes bien tenus, rôles lisibles (pour, contre, crieur, photographe), flash des photos ; cris, huées, photos et `Crowd_Gasp` à la casse s'entendent bien, sans cacophonie ; juge l'allure de la foule qui reste devant le magasin pendant le retour puis s'efface au dépôt. Puis fais-toi attraper par un vigile de jour en portant l'objet : la foule doit s'effacer aussitôt. Vu par Claude le 2026-11-17 : 24 personnes (20 en mode appareil faible) en ~0,5 s, image la plus longue 47 ms (avant : 140 à 485 ms), copies des `NPC_Crowd` avec leurs accessoires, personne devant la vitrine, aucune collision, le voleur la traverse, aucune foule la nuit, aucun son absent, aucune erreur. Vu par Claude au Play (a289) : elle se forme dès l'entrée (24 membres en moins d'1 s), reste tant qu'on porte (10 s après la sortie, à 135 studs) et s'efface 0,69 s après le dépôt, 0,76 s après un objet perdu, 6,6 s après une sortie sans objet. Pas vu : un voleur attrapé de jour avec l'objet. Pour un humain (rendu, son).

## T-253 (RÉDUIRE)

- T-253 | Ironix, téléphone | Clic au doigt sur un bouton qui s'écrase (a290, L-270, L-275) : Préparer : vrai téléphone. Faire : Appuyer au bord de Displays, de la croix d'une boutique, de l'Inventaire, de Réglages et relâcher au bord ; glisser loin avant de relâcher. Observer : un seul clic au bord, aucun clic après glissé (a290 rouge sur ce contrôle) ; la sensation. Problème si : double clic ou clic après glissé. Déjà vérifié auto : a290 : 63 vérifications sur 64, M1 rouge (StarterPackOfferController) : non valable. Durée : 2 min.

## T-272 (RÉDUIRE)

- T-272 | Cantin ou Clément, PC | Barre de PV des vitrines par paliers (fusion96-97, a284, perf). Frappe une vitrine 2 ou 3 fois, puis laisse-la remonter : la barre monte par petits paliers (2 par seconde) au lieu d'un mouvement continu. Dis si ça reste agréable. Déjà vérifié par Claude au Play : environ 2 `WindowHP` par seconde pendant la remontée.

## T-280 (RÉDUIRE)

- T-280 | Cantin, place publiée, compte de 13 ans ou plus | Notifications Roblox (fusion96-97, a410), après la création des 3 Notification Strings, du secret et d'« Allow HTTP Requests » (L-309) : Préparer compte 13+, 2e compte. Faire : accepter la demande, quitter, se faire voler par le 2e compte fenêtre en arrière-plan. Observer : une notification Roblox arrive. Problème si : rien ne vient. Déjà vérifié : a410 (planification, vol, délai, interrupteur, 39/0). Durée : 6 min. Reste à écrire : assertion du délai de 4 min.

## T-283 (RÉDUIRE)

- T-283 | Cantin ou Clément, PC | Construction de la boutique « en mode Lego » (L-297, a406) : Préparer : SetShopLevel 1 ou ResetStat Base, puis GiveCash (le profil DEV a tout acheté). Faire : Acheter un présentoir, puis un niveau de résistance. Observer : Les pièces tombent une par une, avec des clics qui montent et un léger tremblement ; le son te va ; à la fin le panneau des présentoirs revient (achat jusqu'à la construction et au retour du panneau : aucun banc, à ton regard). Problème si : Les pièces ne tombent pas, le rythme ou le son ne te vont pas, le panneau ne revient pas. Déjà vérifié auto (bancs) : a406 (37 : ordre, nombre, durées du plan, repli Config/ShopBuild). Durée : 3 min.

## T-288 (RÉDUIRE)

- T-288 | Cantin ou Clément, PC, à deux, jeu DEV | Intrus projeté à travers la vitre (L-291, a315) : Préparer : `duo-pvp`, B intrus dans la boutique de A, batte en main. Faire : A frappe B à la batte. Observer : B part à travers la vitre dans le sens du coup, trou de la vitre, secousse de caméra chez les deux (aucune preuve de la réception client) ; vitesse du vol, trou et secousse vont-ils. Problème si : trop lent, trop fort, secousse absente chez l'un. Déjà vérifié auto : a315 (194 : sens du coup, trou, réparation à 6 s, refus intrus hors boutique ou frappeur non propriétaire). Durée : 2 min.

## T-292 (RÉDUIRE)

- T-292 | Cantin ou Clément, vraie manette | Jouer à la manette (fusion98, a419, L-314 point 2). Ouvre chaque menu : un bouton est choisi, B ferme ; essaie YES/NO, les curseurs à la croix, L1/R1 pour la barre d'objets, R2 pour poser, l'invite Y du panneau d'amélioration et « Press A again » à la renaissance. Dis ce qui gêne. Connu, pas encore corrigé : l'invite Y dit « Unlock display » même quand le prochain achat est l'étage. Déjà vérifié par Claude : pas joué (pas de manette en Studio)

## T-293 (RETIRER)

- T-293 | Cantin, Creator Hub, 24 h après la publication | Entonnoirs du lancement (fusion98, a414, L-315 point 3). Dans le Creator Hub (Analytics), les 7 entonnoirs (FirstSteps, Progression, RobuxShop, WeaponShop, AuraShop, PlayerTheft, onboarding du tutoriel) ont des données, et l'économie montre le coffre de la semaine, les dons du tuto, la prime au complice, le receleur et les codes. Déjà vérifié par Claude : les 7 étapes de l'entonnoir Progression partent au chargement, sans avertissement

## T-295 (RÉDUIRE)

- T-295 | Clément, PC et téléphone | Hub en jardin (L-322, L-329) : Préparer : Teleport 0 puis 1 à 6 ; un téléphone pour la dernière étape. Faire : Courir de l'arrivée à chaque porte et derrière les boutiques, monter sur massifs, terrasses et talus, sauter contre les murs de terre (aussi depuis les terrasses des coins), regarder le hub à hauteur de joueur, 30 s sur téléphone. Observer : Rien ne bloque ni ne fait sauter bizarrement ; on ne sort pas du hub ; le socle Rarest Pull plus loin de la vitre te va ; le hub te plaît ; il reste fluide sur téléphone (19 805 pièces) ; (aucun banc : 17 chemins sur 17 en Edit seulement). Problème si : Bloqué, saut anormal, sortie du hub, hub saccadé. Déjà vérifié auto (bancs) : Aucun banc. Durée : 8 min.

## T-303 (RÉDUIRE)

- T-303 | Clément, PC et téléphone | Tension du braquage (L-340, a465, `Features.HeistTensionDev`) : braque la Superette, ouvre un colis et ramène l'objet chez toi → pendant la phase discrète, aucun chrono « HEIST » (`HeistNoTimer` : seul « POLICE IN 8s » reste, plus de décompte pendant la révélation) ; dès que tu tiens l'objet, une file de chevrons jaunes au sol s'allume en vague jusqu'à ta boutique, ils disparaissent quand tu les dépasses et suivent quand tu changes de route ; « RUN! » en grand, bords rouges, HUD vidé sauf `UI_Chase`, vigile rouge à travers les murs ; à la porte, flash jaune bref puis « ITEM SECURED! ». Dis si les chevrons se voient bien (taille, couleur, espacement) et si la vague se lit ; le bandeau « Night in … » va-t-il jusqu'au bord de l'écran ? Claude a vérifié en Play (fusion104) : 40 chevrons `FX_ChaseChevron` à 0,13 stud du sol, tous les 5,5 à 6 studs (240 studs de chemin, la limite `Chevrons.Max`), « RUN! », un seul Highlight sur le vigile, `DropButton` caché, chevrons et Highlight retirés à la capture ; banc a465. Pas vu : la vague, les chevrons dépassés, le détour, le HUD vidé, le flash et « ITEM SECURED! » (il fallait ramener l'objet). Règle gardée (13/11) : le chrono se cache pendant « RUN! ». **Mise à jour 08/12** : le chrono HEIST est caché avec `HeistNoTimer` (T-582) ; la tension (chevrons, « RUN! ») ne change pas. (repris de T-480) l'argent et la colonne de boutons de gauche s'effacent vite dès que tu tiens l'objet, et reviennent quand tu le déposes dans ta boutique ou que tu te fais attraper.

## T-314 (RÉDUIRE)

- T-314 | Clément, en Play | Taille des objets exposés (L-354, L-363, L-367, a459c ; `DisplayRaritySizeDev`) : Préparer : GiveItem de plusieurs raretés et poids (dont les plus gros), puis Equip Best ; boutique avec étage. Faire : Se tenir à côté du perso devant les présentoirs, au rez-de-chaussée puis à l'étage. Observer : La taille te plaît ; deux objets voisins ne se chevauchent pas à l'œil (limite de voisin prouvée sur un gabarit simulé, pas sur la vraie boutique) ; chaque objet reste sur son socle bas et BB_Item juste au-dessus (la pose sur le socle n'est prouvée par aucun banc). Problème si : Un objet déborde sur son voisin, flotte au-dessus du socle ou s'enfonce dedans, BB_Item est décalé. Déjà vérifié auto (bancs) : a459c (55 : tailles, voisin P1/P6, plafond), a459 (41), a459b (13) : le calcul des tailles seulement. Durée : 3 min.

## T-318 (RÉDUIRE)

- T-318 | Clément ou Cantin, PC | Places de l'étage (L-321, a427) : Préparer : SetShopLevel 5 (étage acheté, aucune place à l'étage) + GiveCash. Faire : Acheter le niveau 6 pour de vrai, puis regarder l'étage et le hub. Observer : DisplayStand_31 se construit « en mode Lego », sa plaque CollectPad_31 apparaît avec lui, les places 32 à 38 restent cachées (le chemin d'achat réel jusqu'au serveur n'a aucun banc) ; le rendu de l'étage et du hub te va. Problème si : Aucun présentoir ne vient, la plaque 31 manque, des places 32 à 38 se montrent, l'étage est laid. Déjà vérifié auto (bancs) : a427 (19 : StandAt, newStands 3 vers 6, place 31 montrée et 32 à 38 cachées, niveaux 5, 8, 13, bonus 21 à 24 sans gamepass) ; a406 (37) pour la construction. Durée : 3 min.

## T-322 (RÉDUIRE)

- T-322 | Ironix, seul, puis Clément, PC | Statue du n° 1 (L-331, L-944) : Préparer : `WeeklyStatueTest` = ton UserId. Faire : regarder la statue. Observer : avatar sur le socle avec le nom sur la plaque, pieds sur le dessus du socle, 18 studs ; 1,71 fois la dorée : taille à trancher et rendu (Clément) ; avec 0 : statue dorée « ??? ». Problème si : jambes dans le socle, taille ou rendu refusés. Déjà vérifié auto : aucun retenu (a430 assertions non lues). Durée : 2 min.

## T-325 (RÉDUIRE)

- T-325 | Clément, seul, jeu DEV | Contours « façon BD » dans le hub (L-305, L-344, L-369, `BdOutlinesHubDev`) : Préparer : Teleport hub puis ta boutique ; un 2e joueur pour les boutiques voisines. La liste de la fiche d'origine est d'avant T-383 : contours dans le hub seulement. Faire : Marcher du hub à ta boutique, regarder de face et de côté, ouvrir un colis. Observer : Contour fin bleu nuit sur cadeau, noob, roue, 4 comptoirs et vendeur, porte, tapis, objets exposés, présentoir, panneaux ; rien sur plaques, classements, arches, décor ; ta vitre sans contour ; blanc sur l'élément dont l'invite s'affiche ; contour coupé pendant l'ouverture d'un colis (a446, a451, a473 rouges : banc périmé) ; ça fait propre, 60 studs assez loin. Problème si : Contour manquant ou en trop, rendu sale, distance trop courte. Déjà vérifié auto (bancs) : Aucun banc vert (a446, a451, a473 ECHEC_JEU sur ce même arbre : ShelfOpenState absent du faux Shared). Durée : 5 min.

## T-332 (RÉDUIRE)

- T-332 | Clément, en Play | Vitre de la porte de la boutique (L-381) : Préparer : Teleport boutique ; crochet WindowService._Hit pour le coup. Faire : Regarder la porte de près, dehors puis dedans ; la frapper ; la casser. Observer : Plus de reflet de la boutique dans la vitre ; la vitre creusée a le même verre que l'intacte, sans saut de couleur au premier coup ; les éclats ont le même verre (aucun banc : seul le relevé en Edit existe, il ne compte pas). Problème si : Reflet visible, saut de couleur au coup, éclats d'un autre verre. Déjà vérifié auto (bancs) : Aucun banc. Durée : 2 min.

## T-333 (RÉDUIRE)

- T-333 | Clément, seul, PC | Son de l'amélioration de la boutique en mode Lego (L-384), une fois le code de Cantin branché : achète un présentoir, un niveau de résistance et l'étage → le clic de chaque pièce monte bien sans devenir trop aigu, il n'est ni trop fort ni trop serré sur l'étage, et `Unlock` part avec les étincelles. Claude a fait écouter ce son à Clément dans une démo en Play, pas dans le jeu.

## T-334 (RÉDUIRE)

- T-334 | Clément et Ironix, à deux, PC | Musique du vol (L-385), codée par a477, `Features.StealMusicDev` : (a) casse un magasin PNJ et vole un objet → à la prise, le fond se coupe net et `MUS_Steal` part tout de suite, plus fort que le fond, jusqu'en zone safe (puis `Heist_Escape` et le fond) ou à la capture ; (b) l'un vole un objet dans la boutique de l'autre → le voleur entend `MUS_Steal`, le volé entend `MUS_Victim` et la sirène, jusqu'à ce que l'objet soit à l'abri ou rattrapé. Aussi : 1er coup sur la porte d'une boutique de joueur → `MUS_Heist` ; au dépôt, `MUS_Steal` sort en 0,3 s et le fond revient environ 0,8 s après ; objet rattrapé à la batte → fondu. Dis si c'est trop fort, trop faible ou trop lent (et si `MUS_Heist`, à 0,4, doit monter vers 0,6). Claude a fait écouter les musiques en Edit et mesuré les volumes ; en Play (fusion104), au magasin PNJ : vitrine cassée → `MUS_Heist` et `Heist_Breath` ; objet du colis → `MUS_Steal` tout de suite, fond coupé, gardé pendant la poursuite ; capture → coupé, ambiance revenue. Pas joué : le (b) et la boutique de joueur (il faut deux joueurs). Repris de T-161 (08/12) : 

## T-337 (RÉDUIRE)

- T-337 | Clément, en Play | Hub, zones au sol et classements (L-390) : Préparer : Teleport hub. Faire : Regarder depuis l'arrivée, marcher sur chaque zone au sol (4 stands, roue). Observer : Les zones se voient bien ; marcher dessus ouvre le stand (Pawn Shop, Aura, Armes, Robux) ou la roue (aucun banc) ; classements Income et Speed lisibles depuis l'arrivée et plaisants. Problème si : Zone invisible, stand qui ne s'ouvre pas, classement illisible. Déjà vérifié auto (bancs) : Aucun banc. Durée : 2 min.

## T-350 (RETIRER)

- T-350 | Ironix, seul, jeu DEV publié | Interrupteurs rallumés sans republier (a442, décision C2) : Creator Hub > le jeu DEV > Configs : crée `Feature_ShopGlassThrow = true` et publie → dans un serveur déjà ouvert, sans le quitter, le propriétaire d'une boutique casse sa vitre en moins de 5 min et la console F9 (serveur) montre `[LiveFeatures] ConfigService à chaud : ShopGlassThrow = true` ; crée `Feature_ItemsV3 = true` → un serveur neuf l'a, pas l'ancien ; supprime les deux clés et publie. Dans le chat : `/feature`, `/feature ShopGlassThrow off`, `/feature ShopGlassThrow reset`, `/feature ChaseV3 on`, `/feature Truc on` → l'état, « off », retour au fichier, « next server only », « Unknown switch » ; tapé par un compte qui n'est pas admin → « Not allowed. ». Claude a vérifié en Play (fusion104) : la ligne de démarrage `Live: DenounceRecover, HeistPartnerBonus, IndexMutations, ShopGlassThrow, ShopGlassThrowDev`, la bascule à chaud par `ConfigService:SetTestingValue` (attribut client à true en moins d'1 s), ItemsV3 « pris au prochain serveur », une valeur « oui » ignorée, puis le retour au fichier ; la commande `LiveFeaturesCommand` existe. Pas joué : le chat (pas pilotable par Claude) et le jeu publié. À savoir : chaque bascule de test fait écrire par Roblox environ 90 lignes « ConfigService: Config value not found for key … » dans la sortie (message du moteur, pas une erreur du jeu).

## T-352 (RÉDUIRE)

- T-352 | Ironix, seul | Receleur, objet en main (a470, L-120 point 8) : Préparer : Un petit objet donné (GiveItem) ; se placer devant le receleur. Faire : Objet en main au receleur : touche 1 puis « Deal! » ; puis main vide, touche 1. Observer : L'argent reçu égale le prix affiché, la main est vide, l'objet a quitté l'inventaire et la barre ; main vide : « You're holding nothing, pal. ». Problème si : l'argent diffère du prix, l'objet reste dans l'inventaire ou la barre, le message manque. Déjà vérifié auto (bancs) : a470 (vente simulée : argent = total affiché, objet retiré du profil, 2e appel refusé, objet tenu compté une fois). La vente réelle fait perdre l'objet du profil DEV (C2). Durée : 2 min.

## T-354 (RETIRER)

- T-354 | Clément, PC | Equip Best dans l'ordre (a484) : Préparer : Boutique avec plusieurs objets ; GiveItem si besoin. Faire : Entrer par la porte, appuyer sur Equip Best. Observer : Le meilleur objet est sur le premier présentoir à ta gauche en entrant, puis le mur gauche vers le fond, puis le mur droit : « gauche » est-elle bien ta gauche (a484 utilise une géométrie recopiée, pas la vraie boutique). Problème si : Le meilleur est à ta droite ou ailleurs. Déjà vérifié auto (bancs) : a484 (62 : ordre des présentoirs, étage, gamepass en dernier, message « already on display »). Durée : 2 min.

## T-363 (RÉDUIRE)

- T-363 | Clément, PC | Socle devant la boutique (L-368, L-306, a459b ; `RarestFloatDev`) : Préparer : 3 objets de $/s différents exposés (GiveItem). Faire : Regarder le socle devant la boutique. Observer : Le socle montre l'objet au plus gros $/s et écrit « +$…/s » (prouvé) ; il flotte comme dans la boutique, hauteur et rythme (aucun banc) ; taille et flottement te plaisent. Problème si : Mauvais objet sur le socle, flottement différent de la boutique, taille ou flottement laids. Déjà vérifié auto (bancs) : a459b (13 : Income du socle). Durée : 2 min.

## T-366 (RÉDUIRE)

- T-366 | Ironix, seul, Studio en mock ou profil d'essai | Dose Luck3 (a489, derrière `LuckModelV2Dev`) : `MonetizationTest = "<toi> Luck3"` → message « ×3 Luck for 30 min: rarer boxes! », attributs `PersonalLuck = 3` et fin à +30 min ; 2e fois → la dose repart à 30 min, facteur 3 ; quitter et revenir → attributs remis, même fin ; ouvrir des colis pendant la dose → chance ×3 ; modèle R2 coupé → le reçu reste NotProcessedYet. Claude a vérifié en Play (fusion106) : la sortie « dose Luck3 testable » et la fin de dose (attributs retirés en 5 s, « chance personnelle finie »). Pas joué : les points 2 à 4 et 6 (profil DEV sauvé). **fusion107 (2026-11-26)** : Claude a joué en Studio, en mode simulé (play f107) : le message, les attributs, la 2e dose qui repart à 30 min sans cumul, la chance ×3 sur les colis (×288, ×360) et la fin de la dose. Il reste pour un humain : quitter et revenir pendant la dose (profil d'essai sauvegardé), et la sensation de la chance ×3.

## T-372 (RÉDUIRE)

- T-372 | Clément, PC et téléphone, jeu DEV | Une fenêtre ouverte cache le reste de l'UI (L-430, a492 ; `Features.PanelFocusDev`) : ouvre une fenêtre par son bouton, puis une autre ; la 1re se ferme, et seule la fenêtre reste. Tout revient tel quel à la fermeture. Sous Display, la barre du bas reste. Un achat refusé montre son message. Ouvre une fenêtre pendant une poursuite : RUN!, puis le retour se fait sans clignotement. Ouvre aussi une fenêtre pendant une annonce du serveur. Claude a vérifié : au banc a492 (50 contrôles) ; au Play f107b, Inventory, WeaponShop, Index, SkillTree, Rewards, Settings et Admin cachent HUD, Hotbar et Offline, tout revient, `UI_Displayed` garde la barre du bas, et `PanelFocusTest = false` rend l'UI d'avant. Pas joué : les vrais clics, le Toast, la poursuite et l'annonce. Il reste le rendu, la sensation et le téléphone.

## T-384 (RÉDUIRE)

- T-384 | Clément ou Cantin, jeu DEV | Colis, poids et mutations (L-444) : Préparer : Serveur DEV, profil en zone 2 (Teleport 2). Objet lourd et muté : GiveItem (mutation, zone) ; poids forcé seulement avec ForceNextUnbox (éteint aujourd'hui). Faire : Ouvrir 20 colis Communs en zone 2 sans chance achetée ; mettre côte à côte un objet léger et un lourd de même rareté ; suivre un objet lourd ou muté de la carte d'ouverture au rayon, en main, porté puis exposé, en lisant son $/s ; noter un objet muté tiré. Observer : Rarement quelque chose au-dessus du Commun (aucun est normal, environ 15 % d'en voir un ; la distribution n'est pas prouvée par un reçu) ; le $/s est identique sur les 5 surfaces ; la mutation se voit (nom, effet) et le $/s monte ; aucun $/s n'a de décimales (HUD, carte ITEM SECURED, objet volé). Le lourd rapporte nettement plus : déjà prouvé, pas à regarder. Problème si : un $/s diffère d'une surface à l'autre, une décimale apparaît, la mutation est invisible, la distribution semble fausse. Déjà vérifié auto (bancs) : a203 et poids (revenu selon le poids), a528a C9 (revenu = poids × effet) ; distribution mesurée à 200 000 tirages le 16/12 (agents/tests-1612/verifs-claude-1612.md, hors reçu). Durée : 6 min.

## T-390 (RÉDUIRE)

- T-390 | Clément, PC, jeu DEV | La nuit en DEV (L-450) : Préparer : Nuit : NightSkipTo en Studio seulement (refusé en ligne) ; en DEV publié attendre la nuit (mode TESTS à coder). Faire : Regarder la barricade, la rue, les lumières et un vigile de nuit. Observer : Barricade (nervures, plinthe jaune et noir, feux), couloir fermé (tag et collision : aucun banc) ; lumières de nuit allumées (aucun banc) ; vigiles de nuit présents ; la nuit te va. Problème si : Pas de barricade, couloir ouvert, lumières éteintes, nuit laide. Déjà vérifié auto (bancs) : murnuit (45 : synchro client du mur, @20261217-113948-68ee15af), nuitmaison et tutonight (vigiles de nuit et retour à la boutique). Durée : 4 min.

## T-391 (RETIRER)

- T-391 | Clément, PC, jeu DEV | Rue et ciel sans repères de travail (L-451) : Préparer : Aucune ; une nuit pour la ronde (voir T-390). Faire : Marcher dans le couloir, regarder le ciel du hub, attendre la ronde. Observer : Plus de carrés bleus au milieu de la rue, plus de pièces dans le ciel vers y 600, vigiles de nuit en ronde (aucun banc : relevé Edit seulement). Problème si : Carrés bleus, pièces dans le ciel, vigile immobile. Déjà vérifié auto (bancs) : Aucun banc. Durée : 2 min.

## T-392 (RÉDUIRE)

- T-392 | Cantin, vrai téléphone, jeu DEV publié | Magasins PNJ avec leurs produits (L-452) : Préparer : `zone-n` (1 à 6) sur le DEV publié, vrai téléphone. Faire : Entrer dans un magasin de chaque zone. Observer : images par seconde, mémoire et temps d'arrivée du magasin au streaming (mesures par Claude dans les logs d'un Play de Cantin) ; pièces et triangles des `Interior` remesurés (Edit, aucune preuve) ; comparaison avec tes mesures d'avant les kits si tu en as ; faut-il alléger encore (décision après mesures). Problème si : fluidité mauvaise, attente longue, magasin trop lourd. Déjà vérifié auto : rien (aucune mesure d'avant les kits chez Claude). Durée : 6 min.

## T-395 (RÉDUIRE)

- T-395 | Clément et Cantin, à deux, jeu DEV | Son de victoire du serveur (L-455) : l'un ramène un objet en zone safe → l'autre entend le son de victoire depuis la ligne safe, plus fort s'il est près, à peine s'il est au fond du couloir ; celui qui ramène l'objet n'entend que son propre son. Deux retours en moins de 2 s ne font qu'un seul son. Le son est celui que Clément aura choisi à l'écoute.

## T-399 (RÉDUIRE)

- T-399 | Clément, PC, jeu DEV | Tapis Gold v3 et panneau du tapis (L-459) : Préparer : SetTreadmill palier Gold ; une 2e boutique neuve (ResetStat Base) pour le panneau au niveau 1. Faire : Courir sur le tapis Gold, puis sur une boutique neuve améliorer le tapis. Observer : La bande défile, les éclats sortent sous les pas, l'arche brille ; le panneau d'amélioration est à droite au niveau 1 puis à chaque amélioration, facile à trouver et à toucher (aucun banc : seul un relevé Edit existe). Problème si : Bande fixe, pas d'éclats, panneau mal placé ou introuvable. Déjà vérifié auto (bancs) : Aucun banc. Durée : 3 min.

## T-405 (RÉDUIRE)

- T-405 | Clément, PC, jeu DEV | Flash de la ligne safe (L-465) : ramène un Commun, un Épique et un Légendaire → l'écran devient plein à la couleur de la rareté pendant 2 images puis s'efface très vite (jamais une « forme » de flash) ; le HUD revient à la même image, la carte juste après, le son juste après.

## T-418 (RÉDUIRE)

- T-418 | Clément, PC et téléphone, jeu DEV | Boucles v2 des objets exposés (L-478) : Préparer : GiveItem de 3 objets dont un Meshy (Z6_DragonDeDiamant ou Z4_TropheeDeStar) et un exclusif (GoldenRocket ou GoldenGramophone), plus 2 copies du même objet. Faire : Regarder la boucle de chaque objet sur PC, puis la boutique pleine sur téléphone. Observer : Anticipation, geste, tenue puis retour en 5 s sans saut à la reprise ; ailes et étoile qui bougent ; les 2 copies ne bougent plus ensemble (aucun banc) ; boucles fluides sur téléphone ; les 88 boucles se chargent (aucun banc, relevé Edit seulement). Problème si : Saut à la reprise, copies synchrones, boucle absente ou saccadée. Déjà vérifié auto (bancs) : Aucun banc. Durée : 5 min.

## T-419 (RÉDUIRE)

- T-419 | Clément ou Ironix, vrai téléphone, son coupé, jeu DEV, compte neuf | Le tuto sans le son (L-482, L-469) : fais le tuto du début à la fin, au téléphone, le son coupé → note l'étape où tu hésites et ce que tu n'as pas compris sans le son.

## T-426 (RÉDUIRE)

- T-426 | Clément, PC et téléphone, casque, jeu DEV | Réglages (L-432) : ouvre les réglages → les rangées de confort et de performance sont là et la liste défile. Fais glisser MUSIC puis SOUND EFFECTS → un petit tic doux à chaque cran, un peu plus aigu en montant et plus grave en descendant, jamais criard ; fais défiler la liste → des tics plus doux qui ne se chevauchent pas, même en allant vite. Pas encore entendu par Clément (son du PC). **16/12 (Clément, Play DEV) : raté** : aucun tic quand on glisse les curseurs MUSIC et SOUND EFFECTS ; un tic seulement au clic sur le curseur. Attendu : un tic doux à chaque cran pendant le glissement.

## T-427 (RÉDUIRE)

- T-427 | Clément, jeu DEV publié | Images des offres (L-352) : ouvre la fenêtre d'achat de chaque gamepass et de chaque produit → elle montre la nouvelle image, et les cartes de la boutique aussi ; Quick Lock n'est plus vide. Claude ne peut pas le vérifier : il faut le jeu publié, après la modération de Roblox.

## T-429 (RÉDUIRE)

- T-429 | Clément, PC et téléphone, jeu DEV | Boutons : coins et refus (repasse UI ; règle du rouge de L-406) : parcours les écrans → les boutons ont des coins presque droits, comme Shop, Index et Upgrades du HUD ; tous les boutons de refus (NO, NO THANKS, SKIP du tuto, refus du prêteur sur gages) sont rouges, et SKIP est assez grand pour le doigt. Vu par Claude en Edit : 739 `UICorner` à 0,055 ; SKIP à 96 × 44 px en 844 × 390.

## T-440 (RETIRER)

- T-440 | Clément ou Ironix, seul, jeu DEV | Le propriétaire ne traverse plus ses vitres (L-334, a510) : Préparer : Étage et extension du niveau 2 achetés (SetShopLevel, GiveCash). Faire : Marcher contre chaque vitre de l'étage puis de l'extension du niveau 2. Observer : Tu es arrêté à l'étage et à l'extension du niveau 2 (aucun trou) ; dis où ça bloque à tort ou laisse passer. Problème si : tu traverses une vitre, ou tu es bloqué à tort. Déjà vérifié auto (bancs) : a456 (barrières PlotBarrier solides pour le propriétaire, porte traversable, linteau solide) ; Claude vu en Play : côtés, fond, façade, au-dessus de la porte. Durée : 2 min.

## T-450 (RÉDUIRE)

- T-450 | Clément et un 2e joueur, jeu DEV | Gains (L-447, L-466, L-370, a524) : les billets volent jusqu'au compteur, qui sursaute ; un objet posé passe au blanc, montre « +$X/s » et des étoiles ; le $/s de l'objet que tient l'autre joueur se voit au-dessus de lui. Vu par Claude (Play du lot 3) : 6 billets et rebond de `CashIcon`, Highlight blanc 0,22 s, étoiles à +0,5 s, « +$1/s » 1,5 s, `HeldIncome` posé sur l'outil. Reste : le rendu, et le $/s vu par un 2e joueur. Vu par Cantin (28/11) : billets et pose OK ; l'éclat blanc et les étoiles de la pose doivent être au moins 2 fois plus grands (L-503, Clément).

## T-451 (RÉDUIRE)

- T-451 | Cantin, jeu DEV (panneau admin) | Compteur de chance par paliers (L-442, a523, `ZoneLuckScale`) : Préparer : Panneau admin : MegaLuck (×1 000 au plus), empiler AdminAbuse luck, potion et Server Luck pour atteindre K puis M. B et T ne sont pas préparables aujourd'hui (extension à coder, ForceNextUnbox éteint). Faire : Ouvrir un colis avec chaque niveau de chance atteint (K, puis M si possible) et lire le compteur et la ligne « 1 IN N » avant l'éclatement. Observer : « ×N LUCK » et « 1 IN N » passent en K, M (B et T quand ils seront préparables) sans décimale en trop (« ×13.0K LUCK », « 1 IN 33K ») ; la couleur ou le style change à chaque palier. Problème si : un palier garde le format d'avant, la couleur ne change pas, un chiffre dépasse de son cadre. Déjà vérifié auto (bancs) : a526 (formats K et T, échelle de zone), a527 (panneau admin). Durée : 3 min.

## T-456 (RÉDUIRE)

- T-456 | Clément, PC, jeu DEV | Sol et murs de la boutique sans scintillement (L-509) : Préparer : Boutique à 1 rayon puis à 4 rayons, étage acheté (SetShopLevel, SetRayons). Faire : Regarder de loin, depuis la porte et d'en haut caméra éloignée : carrelage et tapis de l'allée, plafond du rez-de-chaussée, sol de l'étage, mur du fond vu de derrière (aussi murs du hub et rue de New York). Observer : Rien ne scintille ; aucune paire de faces dans le même plan (aucun banc : relevé Edit seulement). Problème si : Scintillement sur un sol, un plafond ou un mur. Déjà vérifié auto (bancs) : Aucun banc. Durée : 3 min.

## T-462 (RÉDUIRE)

- T-462 | Clément, PC, jeu DEV | Mutations sur les objets texturés (L-512) : Préparer : GiveItem avec mutation Diamond puis Gold sur un objet texturé. Faire : Exposer l'objet et le regarder. Observer : Diamond : tout bleu comme du cristal ; Gold : tout doré ; aucune pièce texturée oubliée (aucun banc). Problème si : Une partie de l'objet garde sa couleur d'origine. Déjà vérifié auto (bancs) : Aucun banc. Durée : 1 min.

## T-463 (RÉDUIRE)

- T-463 | Clément ou Cantin, PC, jeu DEV | Pose sur un présentoir (L-503) : Préparer : Un objet à poser. Faire : Le poser, puis reculer. Observer : L'éclat blanc et les étoiles sont environ 2 fois plus grands qu'avant et se voient de loin (taille des émetteurs : aucun banc). Problème si : Même taille qu'avant, invisibles de loin. Déjà vérifié auto (bancs) : Aucun banc. Durée : 1 min.

## T-469 (RÉDUIRE)

- T-469 | Clément, jeu DEV, après la décision de L-498 | Étiquette « ZONE N » (L-498) : un colis d'une zone plus haute porte une pastille bleue « ZONE N » au-dessus de son étiquette. Code poussé (dbf60659).

## T-472 (RETIRER)

- T-472 | Clément, PC, jeu DEV | Stand du prêteur (L-515) : Préparer : Teleport hub. Faire : Regarder l'étiquette du stand du prêteur. Observer : Elle affiche « SELL » et ne repasse pas à « PAWN SHOP ». Problème si : « PAWN SHOP » affiché. Déjà vérifié auto (bancs) : Aucun banc. Durée : 1 min.

## T-474 (RETIRER)

- T-474 | Cantin, PC, jeu DEV | Vrai écran de chargement (L-517, a532) : Préparer : connexion normale. Faire : regarder le chargement, cliquer Skip une fois. Observer : barre sans recul ; entrée immédiate au Skip, contrôles rendus, tuto et gains hors ligne normaux. Problème si : recul de la barre, Skip sans effet. Déjà vérifié auto : a532 (paliers, attente 45 s). Durée : 1 min.

## T-476 (RÉDUIRE)

- T-476 | Cantin, PC, jeu DEV | Reprise d'un objet exposé, plus de faux « inventaire plein » (a534) : Préparer : Quelques objets exposés et une case libre dans la barre ; GiveItem jusqu'à 30 pour le cas plein. Faire : Ouvrir l'inventaire (compteur noté), reprendre un objet exposé (Take), puis quitter et revenir. Observer : Pas de « Your inventory is full » ; l'objet est en main et dans la case ; le compteur monte de 1 ; après reconnexion, aucun objet perdu ni dupliqué. Problème si : faux message d'inventaire plein, compteur inchangé, objet perdu ou en double. Déjà vérifié auto (bancs) : a534 (reprise avec case libre, refus à 30/30 avec le message, aucun objet perdu en simulation). Durée : 2 min.

## T-489 (RÉDUIRE)

- T-489 | Clément, vrai téléphone, jeu DEV | Arbre d'améliorations sur téléphone (L-531) : ouvre l'arbre → il s'ouvre zoomé sur la dernière tuile achetée, et chaque texte de tuile se lit. Vu par Claude en Edit : au zoom 2,2, les textes des tuiles font 11 px et plus (« LOCKED » 12 px). Une fois passé, Cantin décide d'allumer `SkillTreePhoneZoom` en PROD. Repris de T-415 (16/12) : le glisser déplace la vue.

## T-490 (RETIRER)

- T-490 | Clément, PC, jeu DEV | Inventaire (L-533), après le code : le compteur ne contredit pas les cartes affichées ; le liseré de chaque carte a la couleur de sa rareté.

## T-491 (RÉDUIRE)

- T-491 | Clément, PC et téléphone, jeu DEV | HUD et roue (L-535), après le code : le « + » à côté de l'argent ouvre la page Argent de la boutique Robux, et se touche facilement sur téléphone ; un message déjà vu revient en petite pilule à droite, sans couvrir le centre ; la roue dit « Spins left: N » et le cache à 0.

## T-494 (RÉDUIRE)

- T-494 | Cantin, PC, jeu DEV | Colis « ZONE N » du camion et du fourgon (L-498) : Préparer : StartEvent Truck zone 2 puis StartEvent Van, Break. Faire : regarder une pastille « ZONE 3 » ; casser le fourgon au palier « ZONE 5 ». Observer : pastille bleue au-dessus du colis, jamais sur un rayon PNJ (Clément) ; annonce « Zone 5 boxes » ; aucune étiquette en zone 6. Problème si : pastille sur un rayon, annonce fausse. Déjà vérifié auto : a517 (camion Z3, fourgon 3 colis Z6 et 9 Z5) ; pas l'annonce. Durée : 1,5 min.

## T-496 (RÉDUIRE)

- T-496 | Clément, PC et téléphone, jeu DEV | Tapis Casino (L-539) : Préparer : SetTreadmill palier Casino (à confirmer dans la commande) ; nuit en Studio (NightSkipTo) ou attendre ; interrupteur Casino allumé. Faire : Monter l'amélioration du tapis jusqu'au Casino, puis courir de jour, de nuit et sur téléphone. Observer : Le tapis devient le Casino à la même place, panneau d'amélioration à sa place ; on court sans buter sur les rambardes ni sur la machine ; les trois rouleaux tournent sur leur axe sans sortir, le levier s'abaisse à chaque gain ; rendu jour, nuit, téléphone (aucun banc : relevé Edit seulement). Problème si : Tapis décalé, bute sur une rambarde, rouleau qui sort, rendu laid. Déjà vérifié auto (bancs) : Aucun banc. Durée : 5 min.

## T-498 (RETIRER)

- T-498 | Cantin, PC, jeu DEV | Tapis sans bonus au clic (bug « chaque clic donne un ×2 », 28/11) : Préparer : Sur son tapis. Faire : Courir sur le tapis puis cliquer ou toucher l'écran plusieurs fois en regardant le gain par seconde. Observer : Le gain par seconde ne change pas avec les clics (seule une bulle ×N prise multiplie un gain : prouvé). Problème si : le gain monte avec les clics. Déjà vérifié auto (bancs) : a134 (TapBonus = 0) et bullerythme (seule une bulle multiplie). Durée : 1 min.

## T-501 (RÉDUIRE)

- T-501 | Cantin, PC, jeu DEV, profil au tuto pas fini | Flèche du tuto seulement pendant un vrai tuto (L-453) : avec un profil dont le tuto n'a jamais été fini mais qui a déjà braqué, entre en jeu, braque un magasin de la zone 2, rentre chez toi → aucune flèche du tuto. Vu par les bancs (a169, cas L-453) : la flèche apparaissait avant le correctif, plus après. Limite : un vieux profil sauvegardé à l'étape 5 ou plus garderait ses flèches (tapis, comptoirs).

## T-502 (RETIRER)

- T-502 | Cantin, PC, jeu DEV | Colis offert hors du gros cadeau (bug du 28/11) : Préparer : DEV PC ; RewardTest (Studio) pour un colis réclamable, MonetizationTest pour la caisse exclusive (DEV). Faire : réclamer un colis dans RewardsZone, puis la caisse exclusive. Observer : l'ouverture a lieu devant le perso, hors du modèle du cadeau, dans les deux cas. Problème si : s'ouvre dans ou derrière le cadeau. Déjà vérifié auto : aucun (banc `revealspot` à écrire). Durée : 1 min.

## T-503 (RÉDUIRE)

- T-503 | Clément, PC, jeu DEV | Objet tenu pris par le bas (Cantin 28/11, glace arc-en-ciel, axolotl ; interrupteur `HeldItemHandGripDev`) : prends en main un petit objet (glace arc-en-ciel, axolotl) puis un grand → la main tient l'objet par le bas, il ne flotte plus devant la main.

## T-506 (RÉDUIRE)

- T-506 | Cantin, jeu TEST, PC + vrai téléphone sur le même serveur, environ 15 min | Gel du serveur de 5 à 7 s à la tombée de la nuit (risque de sortie) : (1) arrête tout ce qui tourne sur ton PC à part Studio ; note la version de TEST jouée ; (2) rejoins TEST avec le PC et le téléphone sur le même serveur ; (3) sur le PC, ouvre le MicroProfiler du serveur (Ctrl+F6, puis l'onglet du serveur) juste avant la tombée de la nuit : une vraie tombée de la nuit d'abord (le compte à rebours du HUD dit quand) ; pour la 2e fois, tu peux la lancer par le panneau admin (section Events, « Night »), en notant si le gel est le même ; (4) à la tombée de la nuit, note l'heure du gel vue sur le téléphone, et fais une capture du MicroProfiler (bouton Dump) autour de ce moment ; (5) recommence une 2e fois ; (6) envoie au chef code les 2 fichiers de capture, les heures et ce que tu as vu (le serveur fige-t-il, ou seulement l'image ?). Le chef code en tire le bloc qui prend le temps et une hypothèse à tester. Ne pas clore sur deux passages à faible charge. Mise à jour 08/12 : étalement de la tombée de la nuit codé (`NightFreezeFixDev`, banc `nuitgel`) ; protocole : sur TEST, PC et téléphone, F9 › MicroProfiler côté serveur, enregistrer 15 s à partir de 10 s avant la nuit, chronométrer le gel sur le téléphone ; 2e nuit (panneau admin, Night) après `/feature NightFreezeFixDev off`, même enregistrement ; plus haute barre au-dessus de 100 ms = calcul, sinon réseau ; envoyer les 2 fichiers de %LOCALAPPDATA%Robloxogsmicroprofile et les durées. Suspect n° 1 déjà corrigé par `NightWallClientMotion` (à allumer en PROD avec T-547).

## T-513 (RÉDUIRE)

- T-513 | Cantin, LAB, Studio à 2 joueurs (Test > Clients and Servers, 2), environ 5 min | Spectateur arrivé en retard pendant une ouverture (analyse du braquage, conclusion 3 ; cas ouvert jusqu'à cette observation) : le joueur A ouvre un colis dans un magasin PNJ (de préférence un colis à beaucoup d'actions, zone 3 ou plus) pendant que le joueur B est **à plus de 300 studs** du magasin ; B s'approche du magasin **avant la fin** de l'ouverture. Depuis l'écran de B : le colis est-il au bon endroit (sur le rayon, ou là où A frappe) ? les gestes de A correspondent-ils à ce que B voit (A frappe-t-il un colis, ou le vide) ? Fais une capture vidéo de l'écran de B : Clément jugera le rendu sur la même capture. Ce que le code fait aujourd'hui : B ne reçoit pas la scène s'il était à plus de 300 studs au départ (RevealController.luau:1455). Repris de T-223 (16/12) : sous-cas « spectateur présent dès le début » : B à moins de 300 studs voit l'ouverture v5/v22b de façon cohérente (rendu, Clément juge).

## T-515 (RÉDUIRE)

- T-515 | Clément, PC et téléphone, jeu DEV | Panneau devant les boutiques des joueurs (BB_ShopInfo, `Config/PvP.ShopPanelForward`) : Préparer : 6 boutiques occupées (bots ou comptes). Faire : Regarder les 6 boutiques depuis la rue et de biais, sur PC et téléphone. Observer : Le panneau se lit en entier, n'entre pas dans la façade ni le décor, ne cache pas la porte ; dis la bonne distance si 6 ne va pas ; dis quelle autre UI gêne (aucun banc sur la position ni les boîtes). Problème si : Panneau coupé, dans la façade ou devant la porte. Déjà vérifié auto (bancs) : Aucun banc. Durée : 3 min.

## T-518 (RÉDUIRE)

- T-518 | Cantin et un 2e joueur, jeu DEV | Panneaux d'amélioration visibles par leur propriétaire seul (L-550, `OwnSignsOnlyDev`) : Préparer : deux boutiques, `GiveCash` à A. Faire : Chacun dans sa boutique, changer de parcelle, acheter une amélioration sur son panneau (argent du jeu). Observer : chacun ne voit que ses panneaux ; les panneaux suivent après un changement de parcelle (assertion non nommée) ; l'achat marche sur les siens (argent du jeu, joué par Cantin). Problème si : panneau chez l'autre ou sur parcelle libre, achat refusé. Déjà vérifié auto : a52 (79 : 6 panneaux, 3 chacun, parcelle libre 0 ; clic d'achat partiel). Durée : 1 min.

## T-521 (RÉDUIRE)

- T-521 | Clément (rendu), PC, jeu DEV | Gros objets, rendu seulement (`HugeWeightSizeDev`) : Préparer : Banane de 10 000 kg et un objet énorme (poids forcé : ForceNextUnbox éteint, à allumer). Faire : Tenir la banane puis la porter ; poser l'objet énorme au rez-de-chaussée ; le tenir dans la boutique. Observer : La banane de 10 000 kg en main a la même taille que portée ; l'objet énorme posé a son haut juste sous le plafond ; dis si l'objet énorme qui traverse le plafond en main est gênant. Problème si : deux tailles différentes, l'objet dépasse ou flotte sous le plafond. Déjà vérifié auto (bancs) : grosobjets et bigprompt (portée de prise, invite à portée, « No room here », reprise, vol et ramassage par la boîte) : ils ne couvrent pas la taille ni la hauteur. Durée : 3 min.

## T-530 (RETIRER)

- T-530 | Cantin, PC, jeu DEV | Colis gagné à la roue (`WheelStoreRevealDev`) : Préparer : WheelTest force (Studio), panneau admin. Faire : gagner une BOX puis une RARE BOX, les ouvrir. Observer : pendant la charge le compteur « ×N LUCK » part de ×1 (ou de ta luck achetée) ; la cote affichée est à l'échelle de la zone de l'objet qui sort. Problème si : compteur absent ou faux, cote d'une autre zone. Déjà vérifié auto : a266 (rareté et zone), a511 (vraies chances), rouevraie ; rien sur le compteur ni sur l'échelle de la cote. Durée : 1,5 min.

## T-539 (RÉDUIRE)

- T-539 | Cantin, PC, jeu DEV (`WeaponsV2Dev`) | 21 armes, rendu seulement : Préparer : GiveCash puis acheter Plunger et Frying Pan (ou GiveWeapon). Faire : Ouvrir la boutique d'armes et faire défiler les 21 lignes ; acheter Plunger puis Frying Pan, les équiper et frapper une vitrine de la zone 1 (aussi aux poings pour comparer). Observer : Les 21 lignes sont dans l'ordre, chacune avec la bonne icône ; l'achat et l'équipement marchent ; la vitrine de zone 1 casse en moins de coups qu'aux poings ; le coup de la ventouse puis de la poêle se joue bien sur la vitre. Problème si : une icône manque ou ne correspond pas, un achat échoue, le coup ne se joue pas ou pas sur la vitre. Déjà vérifié auto (bancs) : a486 (prix de la table 2 et croissants). Durée : 3 min.

## T-540 (RÉDUIRE)

- T-540 | Cantin, PC, jeu DEV | Passants du marché avec caddie (`PassersbyDev`) : en zone 1, de jour → 3 passants poussent leur caddie sur le trottoir (mains sur la poignée, caddie qui suit sans trembler) ; frappe une vitrine près d'eux → ils se tournent vers elle quelques secondes ; casse-la → ils s'enfuient avec leur caddie ; tu les traverses sans être bloqué ; la nuit, ils ne sont plus là. Vérifié par Claude : banc a590 (231 vérifications : coupé, allumé, assets ou circuit absents, fuite) et bancs des témoins (a100, a182, a196, a221, a236, f70c2, a269, a411).

## T-541 (RÉDUIRE)

- T-541 | Cantin, PC, jeu DEV (`HitVariantsDev`) | 3 coups par arme lourde (L-573) : Préparer : GiveWeapon : Marteau, Masse, Hache d'incendie, Disqueuse ; une vitrine. Faire : Frapper une vitrine avec chaque arme (quelques coups chacune), puis cliquer 5 fois par seconde avec la masse. Observer : Chaque arme joue ses coups en variant (marteau, masse, hache : 3 coups ; disqueuse : Cut, Sweep, Rise, à vérifier car le banc n'en attend que 2) ; son lourd au contact, petit arrêt sur image court au marteau et plus long à la masse ; à 5 clics par seconde la masse peut être coupée avant le contact (cadence inchangée). Problème si : le même coup se répète, le son manque ou arrive en retard, l'arrêt sur image est absent ou trop long. Déjà vérifié auto (bancs) : a538 (série de coups sans répétition immédiate pour les armes lourdes). Durée : 4 min.

## T-542 (RÉDUIRE)

- T-542 | Cantin, PC, jeu DEV | Carte de révélation v2 (L-568, `RevealCardV2Dev` ; fumée `UnboxSmokeClearDev` : avec T-629) : Préparer : Un colis Commun puis un Rare ou mieux, avec un grand et un petit objet (ForceNextUnbox éteint : sinon tirages au hasard en zone profonde). Faire : Ouvrir un Commun, puis un Rare ou mieux ; regarder la carte et le haut de l'objet. Observer : La carte ne recouvre pas le haut de l'objet (grand comme petit) ; les lignes arrivent dans un rythme naturel avec leur pop. Problème si : la carte cache le haut de l'objet, les lignes arrivent d'un bloc ou à contretemps. Déjà vérifié auto (bancs) : a591 (ordre des lignes, NEW! en or, pop 1,12 vers 1, carte posée au haut de l'objet, HUD caché de Rare 0,3 s à Secret 1,5 s et jamais en poursuite). À jouer avec T-629. Durée : 2 min.

## T-543 (RETIRER)

- T-543 | Cantin, PC, jeu DEV | Raretés des cartes de la boutique d'armes : Préparer : Rien. Faire : Ouvrir la boutique d'armes et lire la rareté de chaque carte. Observer : Les 21 cartes vont de Commun à Divin, environ 3 par rareté, dont 3 Divines. Problème si : une rareté sur-représentée, plus de 3 Divines. Déjà vérifié auto (bancs) : aucun banc n'asserte la répartition. Durée : 1 min.

## T-544 (RÉDUIRE)

- T-544 | Cantin, PC, jeu DEV | Voile de rareté et compteur v2 (L-567, `RarityVeilDev`, `UnboxCounterV2Dev`) : Préparer : Chance empilée pour franchir un palier (MegaLuck au plus ×1 000) ; colis Rare puis Légendaire en zone profonde (ForceNextUnbox éteint). Faire : Ouvrir 3 colis en regardant le compteur pendant les coups, puis l'éclatement d'un Rare ou mieux. Observer : Le trèfle est collé au texte, la bulle n'apparaît qu'au changement de palier, le compteur grossit avec la caisse ; la valeur finale est celle d'avant (non prouvée : 64 cas mesurés hors reçu) ; à l'éclatement Rare+, les bords de l'écran se teintent puis s'effacent (rien à voir tant que l'image de Clément n'est pas publiée). Problème si : le compteur saute ou redescend, le trèfle flotte, la bulle revient à chaque coup, la teinte reste. Déjà vérifié auto (bancs) : a462 (compteur monotone, format LUCK, par image). Durée : 3 min.

## T-546 (RÉDUIRE)

- T-546 | Cantin, PC, jeu DEV (`ToolIdleDev`, `MovingKickSwapDev`) | Tenue des outils et coups lourds (L-562, L-580) : Préparer : GiveWeapon : Masse, Marteau, Hache, Disqueuse, Pied-de-biche, Pelle, Rame, Tronçonneuse, Poêle, Pioche, Marteau de lave, Hache d'obsidienne. Faire : Prendre chaque arme en main, la laisser au repos, frapper une vitrine, courir aux poings. Observer : Hors des coups l'arme repose sur l'épaule (pas à 45°), un coup passe par-dessus et la tenue revient ; la Pioche, la Rame, le Marteau de lave et la Hache d'obsidienne frappent avec les coups de la masse ou de la hache, manche hors du bras. (Aux poings en courant, plus de coup de pied : prouvé.). Problème si : arme qui penche, manche dans le bras, coup identique à un coup de pied. Déjà vérifié auto (bancs) : a594 (tenue de chaque arme, aucun coup de pied aux poings en mouvement). Durée : 4 min.

## T-547 (RÉDUIRE)

- T-547 | Cantin et un 2e joueur, PC, jeu DEV | Mouvements joués chez chaque joueur (L-561, L-563 ; `VanClientMotionDev`, `NightWallClientMotionDev`, `ShutterClientMotionDev`) : Préparer : `duo-pvp`, StartEvent Van, 2e client qui rejoint pendant le trajet ; nuit forcée (NightSkipTo en Studio) ; une vitrine PNJ. Faire : Frapper le fourgon en roulant jusqu'à la casse ; regarder le mur de nuit monter et descendre ; casser une vitrine PNJ. Observer : fourgon fluide, qui s'arrête net, colis au bon endroit, vu aussi par l'arrivant (aucune preuve à l'écran) ; mur de nuit sans saut et solide ; rideau qui tombe et remonte, rideau local du voleur (a595 en lecture de source) ; fps et débit réseau à comparer à la mesure du 29/11 (aucune mesure : Claude lit les logs d'un Play de Cantin). Problème si : saut, fourgon qui téléporte, rideau qui saute, débit supérieur à 0,7 Mo/s par joueur. Déjà vérifié auto : a595 (47 : courbes, segment, tags, arrivant) ; murnuit (90 : portail chez l'arrivant) ; bug PROD connu du portail entrouvert. Durée : 3 min.

## T-548 (RÉDUIRE)

- T-548 | Cantin et un 2e joueur, PC, jeu DEV | Trafic réseau allégé (L-561, L-563 ; `PadClientTextDev`, `GuardGaitThrottleDev`, `OwnerInventoryStateDev`, `WindowHPNearDev`, `TrainTapSkipDev`) : Préparer : `duo-pvp`, boutique qui produit ; deux joueurs devant une vitrine PNJ ; vitrine cassée, vigile de jour. Faire : S'éloigner puis approcher d'une plaque d'argent et la ramasser ; s'approcher d'une vitrine qu'un autre frappe ; fuir le vigile. Observer : montant de la plaque lisible qui monte de près ; ramassage juste (solde comparé, argent du jeu : joué par Cantin) ; barre de vie de la vitre qui apparaît à l'approche (aucune preuve) ; objet en main correct chez chacun ; vigile en poursuite sans à-coups. Problème si : plaque figée, solde faux, barre absente, à-coups. Déjà vérifié auto : a596 (62 : plaques, prévision égale à la caisse du serveur, inventaire par joueur) ; inventairestate (15) ; hotbar (20). Durée : 3 min.

## T-553 (RÉDUIRE)

- T-553 | Cantin, PC et téléphone, jeu DEV | Boutique d'armes jusqu'au bout, sans clignoter : Préparer : Boutique d'armes ; simulateur téléphone. Faire : Ouvrir la boutique d'armes sur PC puis sur téléphone et défiler jusqu'à la dernière carte. Observer : La boutique reste stable (aucun clignotement, cartes de la même taille qu'avant) ; la 21e carte se voit en entier. Problème si : clignotement, cartes ou liste qui grandissent, dernière carte coupée. Déjà vérifié auto (bancs) : aucun banc (relevé en Studio sur une copie de l'écran, hors preuve). Durée : 2 min.

## T-557 (RETIRER)

- T-557 | Cantin, PC, jeu DEV, avec un trail ×2 ou plus (`TreadmillGainPopsDev`) | Bulles du tapis sans « ×2 » (avec `TreadmillRhythmDev`) : Préparer : GiveTrail (×2 ou plus) ; bulle ×3 : TreadmillBoostTest (Studio). Faire : Sur son tapis, cliquer une bulle ×3 et regarder le « +X Speed » qui vole et le compteur Speed du HUD. Observer : Le « +X Speed » n'a pas de petit « ×2 » ; le compteur Speed du HUD monte exactement de X, avec le rythme de T-626. Problème si : un « ×2 » s'affiche, le compteur monte d'un autre montant que X. Déjà vérifié auto (bancs) : a480 (+X trail compris, copie habillée sans ×N), bullerythme (total montré = total crédité). À jouer à la suite de T-626. Durée : 1 min.

## T-561 (RÉDUIRE)

- T-561 | Clément, PC et téléphone, jeu DEV | Panneaux d'amélioration (L-607 ; `SignAtUpgradeDev`) : Préparer : SetShopLevel 1 + GiveCash. Faire : Acheter les présentoirs un par un, sur PC puis un coup d'œil sur téléphone. Observer : Le panneau est devant le prochain présentoir à chaque achat, pas au fond (niveaux 1 à 13, aucun banc) ; l'invite de repli et la portée d'achat serveur ne changent pas (aucun banc) ; le panneau reste facile à toucher. Problème si : Panneau au fond, invite ou portée changées, panneau intouchable. Déjà vérifié auto (bancs) : Aucun banc. Durée : 2 min.

## T-562 (RÉDUIRE)

- T-562 | Clément, PC et téléphone, jeu DEV | Tapis tenu (L-608 ; `TreadmillLockDev`) : Préparer : Une boutique ; Teleport au tapis. Faire : Monter sur le tapis, marcher aux flèches puis au joystick, sauter ; regarder la plaque d'argent, les présentoirs et l'apparition. Observer : On reste sur le tapis en marchant (cercle de 6 studs) ; le saut fait sortir ; la plaque, les présentoirs et le point d'apparition ne sont pas dans le cercle ; au joystick sur téléphone on reste dessus (aucun banc). Problème si : On tombe du tapis en marchant, on ne sort pas en sautant, un élément est dans le cercle. Déjà vérifié auto (bancs) : Aucun banc. Durée : 2 min.

## T-564 (RÉDUIRE)

- T-564 | Clément, PC, jeu DEV | Best item en noir (L-609 ; `BdOutlinesRarestDev`) : Préparer : Objet exposé ; boutique voisine occupée. Faire : Regarder le socle « BEST ITEM » de loin et de près, puis la boutique voisine. Observer : Contour noir sur l'objet du socle, de loin et de près ; aucun contour sur la boutique d'un autre joueur (aucun banc). Problème si : Pas de contour noir, ou contour chez le voisin. Déjà vérifié auto (bancs) : Aucun banc. Durée : 1 min.

## T-565 (RÉDUIRE)

- T-565 | Cantin, PC, jeu DEV | Fourgon blindé au meilleur équipement : Préparer : GiveWeapon (meilleure arme) + GiveSpeed + StartEvent Van, DEV. Faire : frapper le fourgon d'une zone une minute, si possible à 3 joueurs. Observer : la jauge avance à un rythme juste (environ 20 s à 3 joueurs), ni cassée en 2 s ni hors d'atteinte ; seuils de Config (Z1 900 à Z6 1,2 G) cohérents. Problème si : cassé en 2 s ou hors d'atteinte. Déjà vérifié auto : aucun (banc `fourgonseuils` à écrire). Durée : 1,5 min.

## T-567 (RÉDUIRE)

- T-567 | Cantin, à deux, jeu DEV | Batte qui rate moins (`BatReachV2Dev`) : Préparer : `duo-pvp`, une cible qui court dans le couloir. Faire : Poursuivre un joueur qui court et le frapper ; frapper un joueur arrêté. Observer : le coup touche jusqu'à environ 7 studs + marge (vitesse × (ping + 0,1 s), 6 studs au plus) sur la cible qui court ; cône de 150° ; cible arrêtée sans marge (aucune preuve : aucun banc de `BatReachV2`) ; « elle ne rate plus trop ». Problème si : la batte rate encore trop, ou touche trop loin. Déjà vérifié auto : rien (a30 sans cas ReachV2). Phrase du bot retirée (BotShop coupé). Durée : 3 min.

## T-572 (RETIRER)

- T-572 | Cantin, téléphone (ou Studio, simulateur), jeu DEV | Colonnes tactiles du HUD (retour testeur n°16, `HudTouchRailsDev`) : Préparer : simulateur d'appareil (Galaxy A06) ou vrai téléphone. Faire : Toucher chaque bouton des colonnes gauche et droite ; tester un PC. Observer : colonnes tactiles de Clément affichées avec de grands boutons, colonnes PC cachées (cas tablette avec clavier non couvert) ; sur PC rien ne change (aucune preuve) ; tous les boutons ouvrent leur écran (a73, a74, a85 ne couvrent que Index et Inventaire). Problème si : colonne PC visible sur téléphone, bouton sans effet. Déjà vérifié auto : a73 (33), a74, a85 (178) : Index et Inventaire seulement. Durée : 2 min.

## T-574 (RETIRER)

- T-574 | Cantin, PC, jeu DEV (`TreadmillSignShownDev`) | Gain du panneau du tapis dans la même unité que le HUD (retour testeur n°15) : Préparer : GiveTrail Turbo ×5 puis un autre trail ; GiveGamepass pour la passe d'entraînement. Faire : Lire le panneau du tapis sans trail, avec Turbo ×5, après un changement de trail, après une passe. Observer : Avec Turbo ×5 le panneau passe de « +6/s » à « +30/s », comme les gains qui volent et les bulles ; il change dès qu'on change de trail ou qu'on prend une passe. Problème si : le panneau garde l'ancienne valeur ou ne correspond pas aux gains qui volent. Déjà vérifié auto (bancs) : aucun banc. Durée : 2 min.

## T-579 (RÉDUIRE)

- T-579 | Cantin, téléphone, jeu DEV | Streaming à 512 studs (décision de réglage, L-839) : Préparer : place DEV, vrai téléphone, `zone-n`. Faire : Courir dans le couloir de zone en zone. Observer : le jeu est plus fluide ; le décor lointain (zones, skyline) n'apparaît pas trop tard ; le réglage (`StreamingTargetRadius` 512, `MinRadius` 64, Opportunistic) est bien chargé (lecture MCP en Edit, sans banc) ; décision de Cantin : réglage actuel ou V0 de L-839. Problème si : décor qui arrive tard, saccades. Déjà vérifié auto : rien (essai de Claude : 36 100 pièces au lieu de 52 500, sans reçu). Durée : 2 min.

## T-580 (RÉDUIRE)

- T-580 | Cantin + un 2e joueur (ou Studio, Clients and Servers à 2), PC, jeu DEV | Braquage sous surveillance (L-616, `StoreStealthDev`, avec `GuardAlertDev`), un seul parcours dans un magasin de zone 1 : (1) casse la vitrine et entre ; ton image s'assombrit en 1,5 s, celle du 2e joueur resté dehors ne change pas ; (2) attends à couvert derrière un rayon (le « dos » d'un rayon central) bien au-delà de l'ancien chrono de 10 s : aucun vigile ne part, tu n'es pas sorti, la vitrine reste cassée ; (3) avance dans le faisceau : la tache de lumière au sol et sur les rayons dit où il regarde, le « ? » monte ; recule derrière le rayon : il redescend ; (4) va ouvrir un colis : sous la lumière, refus et message « The guard's light is on you! Hide before opening. » ; hors de la lumière, l'ouverture part ; (5) à la fin de la cinématique, file vers l'abri dès que tu peux bouger : pendant 1,5 s le vigile ne part pas parce qu'il te voit ; à couvert ou sorti sans être vu à ce moment-là, rien ; encore visible dans le magasin, poursuite (c'est ce mouvement qui dit si 1,5 s convient, `Guards.Stealth.CarryGrace`) ; (6) sors : l'image redevient celle du monde à cet instant (nuit comprise si elle est tombée). Dire aussi si l'image sombre est trop forte ou trop faible (valeurs d'aperçu, `Guards.Stealth.Darkness`). **Séquence A/B, dans le même Play à deux** : (7) A (toi) caché dedans, B arrive après les 10 s : B entre et SON image s'assombrit (la tienne reste sombre, celle de personne d'autre) ; B sort puis revient : il reste dehors ; (8) toi dans la lumière jusqu'à un « ? » presque plein, puis à couvert ; B passe dans la lumière : ton « ? » redescend, celui de B part de zéro (chacun voit le sien) ; toi de nouveau dans la lumière : c'est toi que le vigile poursuit, même si B est plus près ; le « ! » se voit chez les deux ; (9) quand le dernier sort, le magasin se ferme et la vitrine se refait. Vérifié par Claude : banc l616 (143 vérifications, dont entrée de B, refus au retour, jauges séparées et cible ; avant : 107 : cachette au-delà de 100 s sans vigile ni sortie forcée, sortie à mains vides sans poursuite, mur, comptoir bas, lampe, ouverture refusée, grâce, et les cas coupés comme avant) ; dans le DEV, les rayons centraux (6,7 studs) cachent tout le corps depuis les 10 points de ronde de la Superette (125 cas sur 125). **Mise à jour 08/12** : point 5 : la grâce de 1,5 s est passée à 0 (`ChaseOnTake`, T-598) : le vigile part tout de suite si tu es vu ; point 7 : B n'entre plus après les 10 s (`StoreNoLateEntry`, T-607) : B reste dehors ; sans objet, un vigile qui te voit court t'attraper (`GuardStoreCatch`, T-624).

## T-583 (RÉDUIRE)

- T-583 | Cantin, PC, jeu DEV | Pas de colis à travers une étagère (`ShelfSightDev`) : depuis l'allée voisine, à travers un rayon → aucune invite « Open » ni « Steal » ; de face, colis enfoncé dans son rayon → l'invite apparaît et le colis s'ouvre ; comptoir bas → ouvrable. Signale tout endroit où un mur invisible bloque à tort. Vérifié par Claude : banc heistnotimer (de face, à travers, à moitié dans le rayon, comptoir, interrupteur coupé) ; l'invite cachée côté client n'a pas de banc.

## T-584 (RÉDUIRE)

- T-584 | Cantin, PC, jeu DEV | Vraie lampe torche (`GuardFlashlightDev`) : regarde un vigile de jour en ronde sans entrer → lampe grise en main droite, faisceau allumé pendant toute la ronde ; tiens-toi au bord du faisceau → le « ? » ne monte que dans la lumière ; la nuit → les vigiles de nuit ont aussi la lampe en main (leur détection ne change pas). Le bras balance mais le faisceau reste fixe (il dit vrai) en attendant l'animation de Clément (L-623). Vérifié par Claude : banc l616 (scénarios lampe et lampeoff), l602, a518, a599, a21-night.

## T-586 (RETIRER)

- T-586 | Cantin, PC, jeu DEV | Luck des colis du camion (`TruckBoxZoneLuckDev`) : Préparer : StartEvent Truck (ou TruckSpawnNow 4 en Studio) puis StartEvent Van (ou ArmoredVanNow true) : camion de zone 4 et fourgon cassés. Faire : Casser le camion de zone 4, ouvrir un colis ; casser le fourgon, ouvrir un colis ; comparer au compteur d'un colis de rayon de la zone 4. Observer : Le compteur ×N LUCK monte au même ordre que sur un rayon de zone 4 (environ ×1M ou plus), couleur de palier comprise, pour le camion comme pour le fourgon ; aucune ligne « 1 IN N ». Problème si : compteur beaucoup plus bas qu'au rayon, couleur de palier absente, « 1 IN N » affiché. Déjà vérifié auto (bancs) : aucun banc au lanceur sur ce point (fourgonbb : poids et luck du fourgon seulement). Durée : 3 min.

## T-590 (RÉDUIRE)

- T-590 | Cantin, PC puis téléphone, jeu DEV, de jour | Cône de lumière du vigile (`GuardLightConeDev`, avec `GuardAlertDev` et `StoreStealthDev`) : (1) entre dans un magasin PNJ de jour → le faisceau et la tache au sol en éventail se voient bien, la tache s'arrête aux rayons ; (2) avance dans la tache → la couleur passe à l'orange puis au rouge en même temps que le « ? », rouge pendant le « ! » ; (3) l'image est-elle assez sombre pour que le cône ressorte ? (4) sur téléphone, avec deux vigiles visibles, le jeu reste fluide ; (5) `GuardStateReadableDev` : la lampe du vigile vise le joueur qu'il a remarqué (pas un autre dans le magasin) ; (6) la tache au sol est coupée au bord des meubles, elle ne passe pas sous un rayon. Les signes (loupe, « ! », « ? » rouge) sont ceux de `GuardSignsV2` (T-630). Vérifié par Claude : banc cône (92 vérifications : même origine, portée et angle que la détection du vigile sur 7 623 points, coupure par un mur, rien de créé interrupteur coupé), bancs l616, l602 et tutov3 verts, typecheck nouveau 0 et ancien 25 ; rien vu en Play.

## T-591 (RÉDUIRE)

- T-591 | Cantin et un 2e joueur, PC, jeu DEV | Sons des PNJ joués chez les joueurs proches (`ClientMarkerSoundsDev`) : Préparer : `zone-1`, vitrine cassée, un 2e joueur à moins de 100 studs puis à plus de 100. Faire : Se faire attraper par le vigile ; faire appeler la police par un témoin. Observer : on entend l'impact sur le vigile au même volume, puis l'appel, les flashs et la sirène ; le 2e joueur à plus de 100 studs n'entend rien, tout près il entend tout. Problème si : silence ou volume différent. Déjà vérifié auto : sonsclient (42 : envoi aux seuls joueurs proches, rayon 100, aucun son serveur). « De nuit » et « bot » retirés (NightGuards, BotShop coupés). Durée : 2 min.

## T-597 (RETIRER)

- T-597 | Cantin, PC, Studio DEV, Supérette de jour | Déplacement des vigiles V2 (`GuardNavV2Dev`, Cantin 06/12) : Préparer : GuardNavCourse, Teleport 1. Faire : parcours « on » seulement (étapes 1 à 6). Observer : détour sans pousser, reprise sans téléportation. Problème si : une observation est fausse. Déjà vérifié auto : nav. Durée : 3 min (Claude lit `[GuardNav]`).

## T-599 (RETIRER)

- T-599 | Cantin, téléphone, jeu DEV | Onglets de la boutique Robux au doigt (`ShopTabHitFixDev`) : Préparer : PROD v7 sur téléphone (la v26 du DEV n'a plus d'onglets). Faire : toucher 2 onglets près du bord, puis faire glisser la liste. Observer : l'onglet réagit ; aucun déclenchement en glissant ; vrai tactile. Problème si : onglet raté ou déclenché par erreur. Déjà vérifié auto : onglets (clic au bord, glisser, liste, interrupteur). Durée : 0,5 min.

## T-602 (RÉDUIRE)

- T-602 | Cantin, PC puis téléphone, jeu DEV | Réglages qui marchent (`SettingsFixDev`) : Préparer : DEV, PC puis téléphone. Faire : casser une vitrine et fuir un vigile avec chaque réglage ; glisser MUSIC sur téléphone ; quitter et revenir. Observer : pas de secousse ni de flash, FOV fixe, HUD sans décalage aux 3 tailles, OTHERS' AURAS coupe les effets d'un 2e joueur ; réglages gardés ; curseur MUSIC sans défilement ; les V0 de HUD SIZE, PERFORMANCE MODE et OTHERS' AURAS te vont-elles ? Problème si : effet resté, HUD décalé, réglage perdu. Déjà vérifié auto : reglages (lecture et sauvegarde simulée). Durée : 4 min.

## T-608 (RETIRER)

- T-608 | Cantin, Studio DEV, Supérette de jour (Cantin joue, Claude lit les logs) | Bout du cône et seuil du magasin (`GuardConeEdgeFixDev`, suite de T-604) : Préparer : GuardNoticeLog, Supérette de jour. Faire : frôler le bout du cône, rester sur le seuil. Observer : repéré sans retard (Claude lit les logs). Problème si : une observation est fausse. Déjà vérifié auto : trot (610). Durée : 2 min.

## T-610 (RÉDUIRE)

- T-610 | Cantin, PC, jeu DEV | Poids sans plafond (`WeightTailDev`, `HugeWeightSize`) : Préparer : Un objet de 3M kg et un de 60 000 / 120 000 kg donnés (poids : ForceNextUnbox éteint, à allumer) ; profil riche (GiveCash) pour la renaissance ; départ puis retour de session. Faire : Ouvrir une dizaine de colis ; quitter puis revenir avec l'objet à 3M kg ; faire une renaissance avec un profil riche et lire le log. Observer : Des objets dépassent 10 000 kg (environ ¼ à 20 000 kg ou plus, 1 % à 100 000 kg ou plus) ; étiquette et carte en K, M, B kg (la carte de l'ancienne ouverture écrit encore « 3 000 000 kg », écart connu) ; taille Titan ou Cosmic gardée, sans dépasser un objet de 10 000 kg (le plafond ×16 contre ×160 reste à lever) ; après départ et retour, même poids, même taille, même revenu ; à la renaissance, la télémétrie envoie l'argent réellement retiré. Problème si : un objet retombe à 10 000 kg au retour, le revenu change, la télémétrie ne correspond pas à l'argent retiré, une taille déborde. Déjà vérifié auto (bancs) : a528a (seuils, revenu poids × effet) et poids (profil chargé, sauvegardé, rechargé à 50 000 et 3 000 000 kg, simulé). Ne sort pas automatiquement : touche l'argent et la sauvegarde (C2). Durée : 6 min.

## T-617 (RETIRER)

- T-617 | Cantin, jeu DEV (vigile) | Réserves des magasins PNJ à 5 studs (L-630) : dans un magasin de chaque zone 1, 3, 4, 5 et 6, laisse le vigile faire sa ronde jusqu'à la réserve. Il passe entre le rayon de réserve et le mur sans se bloquer ni se coller au rayon. Vérifié par Claude, en Edit et sans Play : largeur de 5,05 studs dans les 10 réserves, seules les 30 pièces de rayon ont bougé, aucun rayon dans un mur ni sur un carton, aucun colis qui flotte, captures avant et après (`StealAShop-Art/Map/MAP-004/`). Reste à voir avec un vrai vigile : son chemin dans la réserve et dans la Banque, dont les meubles n'ont pas bougé.

## T-621 (RÉDUIRE)

- T-621 | Clément, PC, jeu DEV (après L-648 : objets au catalogue et rangés) | Objets pirates de la zone 2 (L-648) : Préparer : GiveItem des 12 objets pirates (au moins un par rareté, dont le Kraken et le perroquet). Faire : Les exposer, les regarder, puis courir avec l'un sur la tête. Observer : Les 12 sont au catalogue, exposables, boucle de 2,4 s sans saut ni à-coup, avant tourné vers la rue, taille lisible (aucun banc : relevé Edit seulement, l748 ne couvre que les zones 3 à 6) ; la longue-vue et le tonneau bougent assez ou à renforcer ? ; porté sur la tête pendant la fuite, l'objet reste en place. Problème si : Boucle saccadée, objet de travers, trop petit, objet qui glisse sur la tête. Déjà vérifié auto (bancs) : Aucun banc. Durée : 5 min.

## T-625 (RÉDUIRE)

- T-625 | Clément, PC et téléphone, jeu DEV | Nouvel éclairage de jour « Adapte » (L-652) : Préparer : Teleport hub puis zone 1 ; nuit et aube (NightSkipTo en Studio, sinon attendre). Faire : Regarder le hub, la rue de la zone 1, l'intérieur d'un magasin (Jeux vidéo), un Légendaire exposé, puis la nuit et l'aube. Observer : Ombres lavande, soleil chaud, rien de délavé ; Légendaire bien visible ; intérieur un peu plus clair ; nuit belle ; aube qui revient au nouveau jour ; valeurs de Lighting (aucun banc). Problème si : Délavé, intérieur sombre, nuit abîmée, aube qui ne revient pas. Déjà vérifié auto (bancs) : Aucun banc. Durée : 6 min.

## T-626 (RÉDUIRE)

- T-626 | Cantin, PC puis téléphone (simulateur), jeu DEV (`TreadmillRhythmDev`) | Bulles du tapis, règle simple de Cantin : Préparer : TreadmillBoostTest (Studio) : bulle ×10 puis ×20 forcées ; simulateur téléphone ; GiveGamepass pour le pass d'entraînement. Faire : Cliquer une bulle ×10 puis une ×20 sur PC puis sur téléphone et regarder l'effet jusqu'à sa fin. Observer : 3 secondes à ×N avec beaucoup de pops (regroupés par 2 sur téléphone), sans saccade ; « ×N » et éclair visibles pendant l'effet seulement ; aucun pop décimal (assertion non retrouvée). Problème si : saccade, un « ×N » ou un éclair qui reste après l'effet, un pop avec décimale. Déjà vérifié auto (bancs) : bullerythme (rythme sans bulle, ×2, jamais deux bulles), tapisrythme (3 s à partir de ×10). Durée : 3 min.

## T-628 (RÉDUIRE)

- T-628 | Cantin, PC, jeu DEV (bouton « Van » du panneau admin en Studio) | Son des coups sur le fourgon (`VanHitSoundDev`) : Préparer : StartEvent Van (panneau), casque ; un 2e joueur. Faire : frapper le fourgon, puis le 2e joueur frappe à côté. Observer : le même son que le camion (`SFX_TruckHit`), plus aigu quand les PV baissent, l'autre s'entend à moins de 100 studs, agréable. Problème si : pas de son, hauteur fixe, rien à 100 studs. Déjà vérifié auto : aucun (banc `vanhitsound` à écrire ; a27 et a52 portent sur le camion). Durée : 1,5 min.

## T-629 (RÉDUIRE)

- T-629 | Cantin, PC, jeu DEV (2e joueur pour le point 3) | Ouverture du colis lisible (`UnboxSmokeClearDev`, `UnboxHideOthersDev`) : Préparer : Colis Commun puis Légendaire et une feinte (ForceNextUnbox éteint ; sinon tirages) ; un vigile qui passe près du joueur ; un 2e joueur ou bot à côté. Faire : Ouvrir un Commun puis un Légendaire ; ouvrir pendant qu'un vigile passe, puis se faire voir en cours d'ouverture ; refaire avec un 2e joueur à côté. Observer : Après l'éclatement, plusieurs silhouettes se succèdent et la fumée part basse sur les côtés ; le vigile réapparaît dès son « ? » quand on se fait voir (la logique du « ? » n'est pas prouvée, seule celle du « ! » l'est) ; le 2e joueur disparaît aussi chez toi seulement. Problème si : la fumée cache le défilement, le vigile ne réapparaît pas, le 2e joueur reste visible ou disparaît chez l'autre. Déjà vérifié auto (bancs) : fumee (déclenchement du dégagement), cacher (vigile, lampe, cône, passants dans 40 studs, retour après la révélation, 2e personnage caché en local). À jouer avec T-542. Durée : 4 min.

## T-631 (RÉDUIRE)

- T-631 | Cantin, vrai téléphone puis manette (ou simulateur d'appareil de Studio pour une première lecture), jeu DEV | Marche à pleine vitesse dès la zone morte (`FullSpeedStickDev`, a443) : Préparer : vrai téléphone puis manette (ou simulateur d'appareil). Faire : Avancer le stick virtuel à peine hors du centre, à fond, relâcher, tourner en cercle ; avec un objet volé et sur le tapis ; effleurer sous 0,2. Observer : vitesse normale (16) dès la sortie de la zone morte, arrêt net au relâché, aucun ralentissement dans les virages ; vitesses inchangées avec l'objet porté et sur le tapis (aucune assertion sur `WalkSpeed`) ; même chose à la manette (matériel) ; 0,2 est-il trop sensible. Problème si : marche à moitié, ralentissement, départ au moindre contact. Déjà vérifié auto : a443 (415 : calcul du stick, zone morte 0,2, clavier inchangé) ; a450 (59 : FullStickController). Durée : 4 min.

## T-633 (RÉDUIRE)

- T-633 | Clément, PC, jeu DEV | Badge de l'antivol (L-546 ; `AntiTheftTagDev`) : Préparer : 3 objets de tailles différentes sous antivol, à poser. Faire : Les poser, regarder à 20 studs, attendre la fin du chrono. Observer : Badge gris clair clipsé sur la face avant, lumière rouge qui clignote, plus de chaînes (position et échelle prouvées, la disparition des chaînes non) ; lisible à 20 studs sur petit, moyen, grand ; le clignotement accélère dans les 3 dernières secondes (aucun banc) ; à « UNLOCKED! » le badge se tasse, saute en demi-tour et s'efface en 0,65 s ; juge la lumière éteinte et la hauteur du saut. Problème si : Badge de travers ou illisible, chaînes visibles, clignotement constant, saut raté. Déjà vérifié auto (bancs) : fidelitemonde antivol (position 0,6 / 0,3125 / z -1, échelle 0,84, point visé, dos collé, CanQuery). Durée : 4 min.

## T-634 (RÉDUIRE)

- T-634 | Cantin, Studio DEV puis jeu DEV (après L-656 : passants rangés et branchés) | Passants de Noël de la zone 3 (lutins R15 et pingouin à rig non R15) : (1) les deux lutins marchent sur leurs trajets (`Walk`), s'arrêtent (`Idle`), regardent, appellent la police et fuient comme les témoins des autres zones, le costume suit les membres ; (2) le pingouin conduit par `WitnessService` se dandine (`Walk`) et s'arrête (`Idle`) sans tomber, sans glisser dans le sol ni bloquer sur une marche de 1 stud ; aucun message « Failed to load animation » ; (3) de la rue, à 40 studs, on reconnaît le lutin et le pingouin. Déjà vérifié par Claude dans le LAB en Edit (08/12) : tailles, pieds au sol, Idle et Walk du pingouin image par image (aucun jour entre les pièces, boucles sans saut), animations des lutins par `StepAnimations`, 0 script ; Idle et Walk du pingouin publiées et chargées dans le modèle (2,4 s et 0,8 s, en boucle, priorités Idle et Movement).

## T-640 (RÉDUIRE)

- T-640 | Clément, PC, jeu DEV | Zones 2 et 3 retouchées (L-660, MAP-009) : Préparer : Teleport zones 2 et 3. Faire : Courir la rue de la zone 1 à la neige, regarder la plage et les enseignes. Observer : La route finit droite sur le sable et le sable sur la neige sans marche ni arche ; aucun mot au sol en zone 3, enseignes lisibles par leur symbole ; rien devant les vitres, rien sous le sol, figurants debout (aucun banc) ; la plage se lit de loin sans cacher les navires. Problème si : Marche ou arche à la jonction, mot au sol, obstacle devant une vitre, plage illisible. Déjà vérifié auto (bancs) : Aucun banc. Durée : 6 min.

## T-642 (RÉDUIRE)

- T-642 | Cantin et un 2e joueur, dont un vrai téléphone, jeu DEV | 21 trails à plusieurs (L-661) : Préparer : `GiveTrail` Lave, Phénix, Trou noir à chacun, deux joueurs dont un téléphone ; Studio à 6 clients pour les fps. Faire : Courir à 20 puis 80 studs de l'autre ; couper VISUAL EFFECTS ; courir à 6. Observer : chacun voit le trail de l'autre de près et au-delà de 60 studs (aucune assertion client de distance) ; VISUAL EFFECTS OFF coupe les trails (aucune preuve) ; pas de chute d'images à 6 (fps mesuré par Claude dans les logs) ; trail lisible sur petit écran. Problème si : trail invisible, qui reste après OFF, ou saccadé. Déjà vérifié auto : trails21 (2514 : configuration et serveur seulement). Durée : 3 min.

## T-643 (RÉDUIRE)

- T-643 | Cantin, PC, jeu DEV (relance le Play) | Arbre de compétences révisé (`SkillTreeV2Dev`, décision du 09/12) : Préparer : Profil ancien avec Walls 2 et Cameras 1 achetés (clé Feature_SkillTreeV2Dev = false dans Configs, achats, clé remise). Faire : Rejoindre, attendre environ 5 s le message de remboursement, regarder l'arbre et la boutique ; quitter, rejoindre une 2e fois. Observer : « Refund: $X for removed upgrades » une seule fois, l'argent rendu exactement, les tuiles Walls, Cameras, Guards et Door Guard ont disparu ; la 2e connexion ne verse rien ; le décor des caméras et des murs de la boutique est toujours visible. (Un seul Offline Time à 2 niveaux et Traps après Reinforced Door 2 : prouvés, à ne pas regarder.). Problème si : remboursement versé deux fois ou d'un autre montant, une tuile retirée reste, le décor de la boutique disparaît. Déjà vérifié auto (bancs) : arbrev2 (Refunded, Removed, fusion Offline Time, Traps après Reinforced Door 2, interrupteur), a84 et a85 (tuiles). C2 : argent versé joué par Cantin. Durée : 4 min.

## T-645 (RÉDUIRE)

- T-645 | Cantin, Studio DEV v1991 (Play, 1 joueur) | Braquage dans les nouvelles zones : dans chacune des zones 1 (marché), 2 (pirate) et 3 (Noël), casse la vitrine d'un magasin, ouvre un colis du rayon, sème le vigile et rentre à la boutique ; regarde aussi que le vigile de jour apparaît devant chaque magasin, que les rayons se remplissent la nuit, que le camion passe et que le tuto d'un compte neuf avance jusqu'au bout. Déjà vérifié par Claude en Edit, sans Play : 6 `NPCStore` conformes au contrat, ContractChecker 0 ligne rouge, rue sans ancienne route (captures `StealAShop-Art/Captures/2026-12-09_MAP012_Placement/`). Sur les navires, la vitre fait 22,85 de haut au lieu de 34 : dire si elle se casse et se traverse bien. Liaison L-669. Repris de T-695 et T-250 (16/12) : aucun magasin n'apparaît trop tard pendant la course ; les témoins et passants se croisent naturellement (pas de façon robotique) et attendent au passage étroit.

## T-647 (RÉDUIRE)

- T-647 | Cantin, Studio DEV (Play Solo ; Supérette et navires tout de suite, Kiosque et zone 3 après les corrections de Clément, L-671) | Nouvelles zones et vitesse dans les magasins (`StoreSpeedCapDev`, règle de Cantin du 09/12) : (1) Supérette : entre par la vitre cassée en courant → tu passes à la vitesse du hub (40) quelle que soit ta Speed, elle revient à la sortie ; 5 ou 6 allers-retours par la vitre : aucune ligne `[AntiCheatService]`, aucun retour en arrière ; (2) ouvre le colis le plus au fond (ShelfSlot_02 ou _06), sors en courant → le vigile te suit un peu moins vite que toi dans le magasin (ligne `[GuardService]` « poursuite V3 … à 33 » environ), tu le distances jusqu'à la vitre, dehors il reprend sa poursuite habituelle ; recommence et arrête-toi au milieu : il t'attrape au contact ; (3) suis le vigile de ronde : dis s'il ne regarde jamais vers les colis (ronde le long des murs, L-671 point 3) ; (4) navire nord ou sud : casse la vitre depuis les pontons, fais le tour des 10 colis (chacun s'ouvre et se voit ?), regarde le vigile traverser tonneaux et caisses et sauter dans le bassin puis rentrer ; (5) après L-671 : le vigile du Kiosque tourne dans tout le magasin, celui de la zone 3 vient jusqu'à la vitrine, tous les colis de la zone 3 s'ouvrent. Déjà vérifié par Claude : mesures en Edit des 6 magasins (`docs/claude/notes/2026-12-09_audit-nouvelles-zones.md`), banc storespeed (vitesse dedans et dehors, anti-triche aux allers-retours, vigile à 0,92, capture à l'arrêt, interrupteur coupé), 21 bancs du vigile et du braquage.

## T-651 (RÉDUIRE)

- T-651 | Cantin et un 2e compte, jeu DEV (`DoorBreakerDev`) | Door Breaker et porte de boutique (`DoorBreakerDev`) : Préparer : `SetSkill` Door Breaker 5 et Reinforced Door 5, `duo-pvp`, `GiveCash`. Faire : Casser la porte à 5/5 ; lire la barre de PV de la porte et la liste Upgrades ; acheter 1 niveau de Door Breaker. Observer : le défenseur a-t-il le temps de réagir en 5 s ; aucune décimale sur la barre de PV de la porte (assertion absente sur la barre) ; Reinforced Door « 50 HP » et « 30 base + 20 from upgrades » dans la liste Upgrades (aucune preuve du texte) ; achat d'un niveau (argent du jeu : joué par Cantin). Problème si : trop rapide, décimale, texte faux. Déjà vérifié auto : doorbreaker (265 : 30 coups à 0/0, 25 coups en 4,8 s à 5/5, PV, cumul, prix, interrupteur coupé). Phrase de la tuile Door Breaker retirée (l'arbre est remplacé par la liste). Durée : 2 min.

## T-657 (RÉDUIRE)

- T-657 | Cantin, PC puis téléphone, Studio DEV | Défilement ralenti et cote des objets (`UnboxRollOddsDev`) : Préparer : Colis Commun et feinte (ForceNextUnbox éteint ; sinon plusieurs colis), PC puis simulateur téléphone. Faire : Ouvrir un Commun et une feinte sur PC puis sur téléphone en suivant le défilement. Observer : Le défilement dure environ deux fois plus (Commun ≈ 4,3 s, 5,9 s avec feinte) ; la feinte montre un objet plus rare, puis 2 ou 3 rapides, puis l'objet gagné ; aucun nom de rareté avant la révélation ; la durée te va, PC puis téléphone. (Le « 1 IN N » croissant, avec le chiffre de la carte sur l'objet gagné, est prouvé : à ne pas regarder.). Problème si : le défilement est trop lent ou trop rapide, la feinte saute une étape, un nom de rareté apparaît avant la fin. Déjà vérifié auto (bancs) : l755cote (« 1 IN N » croissant, chiffre de la carte). roll est revenu SUCCES sur a9da30ee (attente corrigée, L-941) mais n'a pas été relu pour ces critères : ils restent regardés. Durée : 3 min.

## T-658 (RÉDUIRE)

- T-658 | Cantin, Studio DEV (Play Solo) | Boutique du joueur, étage (L-681, L-691) : Préparer : Étage acheté, présentoirs au niveau max (SetShopLevel, GiveCash). Faire : Monter l'échelle, regarder les écrans des présentoirs de l'étage puis aller à l'écran du niveau suivant ; redescendre. Observer : Les écrans d'amélioration des présentoirs de l'étage te font face ; l'écran du niveau suivant est à l'étage, contre le mur en face de l'échelle, lisible et atteignable ; en bas rien n'a changé. Problème si : un écran tourne le dos, l'écran suivant est inatteignable ou illisible, un élément du bas a bougé. Déjà vérifié auto (bancs) : aucun banc (le relevé en Edit du 09/12 n'est pas une preuve). Durée : 2 min.

## T-665 (RÉDUIRE)

- T-665 | Clément, PC, jeu DEV | Échelle de l'étage de la boutique (OBJ-012) : Préparer : Boutique avec étage (SetShopLevel 5 ou plus). Faire : Monter par l'échelle, sortir en haut, redescendre, puis arriver par la façade. Observer : On sort proprement en haut sans rester coincé, on redescend sans sauter, on ne rate pas l'échelle par la façade (aucun banc : 15 contrôles en Edit seulement). Problème si : Coincé sous la rambarde, obligation de sauter, échelle ratée. Déjà vérifié auto (bancs) : Aucun banc. Durée : 2 min.

## T-669 (RÉDUIRE)

- T-669 | Clément, PC, jeu DEV | Navires de la zone 2 (MAP-013) : Préparer : Teleport zone 2 ; crochet WindowService._Hit pour la vitre. Faire : Regarder l'enseigne de loin, casser une vitre de navire et braquer. Observer : La herse se voit sur 17 studs et ne cache pas la vitre, aucune bannière en double (aucun banc) ; l'enseigne noire porte la tête de mort et les os croisés, lisibles de loin ; on casse la vitre et on braque comme ailleurs (les bancs de vitre PNJ ne couvrent pas les navires). Problème si : Herse cachée, enseigne illisible, vitre qui ne casse pas. Déjà vérifié auto (bancs) : vitrepnj (103) et vitres889 (84) : vitre PNJ générique, pas les navires. Durée : 4 min.

## T-670 (RÉDUIRE)

- T-670 | Clément, Studio DEV, simulateur d'appareil (un iPhone et un Android, en paysage puis en portrait), après L-709 | Arbre de compétences sur téléphone : ouvre l'arbre → (1) le panneau de détail et toutes les tuiles restent hors de l'encoche et des coins arrondis ; (2) le bouton Fermer ferme l'arbre du premier coup, sans faire sauter le perso, et ne touche ni le bouton de saut ni le joystick ; (3) une fois SkillTreeV2 allumé : Traps touche Reinforced Door et la tuile centrale, plus aucune rangée vide entre elles. (repris de T-312) (4) la phrase de 2 à 3 lignes sous le nom de chaque compétence (Guards surtout, 94 caractères) est lisible, sans recouvrir l'icône ni le niveau ; la tuile Cameras est cachée (en Réserve).

## T-679 (RETIRER)

- T-679 | Cantin, Studio DEV (map v2107 ou plus récente) | Zones 4, 5 et 6 (L-717 à L-719, L-722) : traverse les trois zones, approche un magasin de chacune puis braque-le (vitre, colis, vigile) → le panneau d'approche affiche « Mammoth Mart », « Rex & Co. », « UFO Mart », « Lab 51 », « Olympus » ou « Sparta » ; le braquage se passe comme en zones 1 à 3 ; aucune ligne « nom absent de Config/Zones » dans la sortie. Le bandeau de zone dit « Prehistoric Valley », « Space Station », « Ancient Greece ».

## T-681 (RÉDUIRE)

- T-681 (L-581 ; ancien T-534 en double) Clément, PC, jeu DEV, après le code de Cantin : dans la boutique d'armes, les 14 nouvelles armes ont leur icône. Prends-en au moins une par famille (Ventouse, Massue tiki, Pioche, Tronçonneuse) et frappe une vitrine : l'arme se tient dans le bon sens, la frappe part du bon côté, et l'outil ne traverse ni la tête ni le buste ; avec la tronçonneuse, la main gauche tient la poignée de côté. Vu par Claude : les 28 assets « Approved », l'orientation (maillage publié identique à l'aperçu), le contrat des outils, le contrôle des coups sur les vrais sommets, les captures dans le DEV.

## T-697 (RÉDUIRE)

- T-697 | Cantin, Studio DEV (`ItemsPrehistoGreeceDev`) | Objets des zones 4 et 6 (L-736), rendu seulement : Préparer : Teleport 4 puis 6, colis en zone. Faire : Ouvrir quelques colis en zone 4 puis en zone 6 ; ouvrir l'Index de chaque zone. Observer : Modèles ou blocs à la couleur de leur rareté ; l'Index montre 12 objets par zone (compte non prouvé par banc). Problème si : une couleur fausse, un objet manquant à l'Index. Déjà vérifié auto (bancs) : l736 (seuls les 12 nouveaux objets sortent, raretés calées sur la zone, revenu des anciens inchangé). Durée : 2 min.

## T-704 (RÉDUIRE)

- T-704 | Clément | Zones 3, 4 et 6 dans le DEV (L-751) : Préparer : GiveItem des objets des zones 3, 4 et 6 (dont le T-Rex, le traîneau, la Foudre de Zeus) ; Index ouvert. Même séance G que T-718. Faire : Les exposer, les regarder, ouvrir l'Index. Observer : Taille correcte, face avant vers la rue, sans socle (aucun banc) ; ceux qui ont une boucle bougent ; l'icône de chacun s'affiche dans l'Index (affichage : aucun banc). Problème si : Objet de travers, à la mauvaise taille, avec socle, icône manquante. Déjà vérifié auto (bancs) : l748 et l6catalogue (chaque id est au catalogue). Durée : 6 min.

## T-706 (RÉDUIRE)

- T-706 | Cantin et un 2e joueur, Studio DEV puis jeu DEV (`PlayerTitlesDev`) | Titres au-dessus de la tête (L-741, L-752, `PlayerTitlesDev`) : Préparer : `GiveTitle` Owner, deux comptes. Faire : Regarder son nom, ouvrir l'onglet TITLES, EQUIP sur OWNER, cliquer pour retirer, quitter puis revenir, regarder l'autre joueur. Observer : nom sans titre au-dessus de la tête (rendu) ; une carte par titre possédé (dans le DEV s'ajoutent les titres de la semaine et VIP) ; arc-en-ciel qui défile, contour noir, « EQUIPPED » ; le choix est gardé après retour (champ sauvegardé : joué par Cantin) ; chacun voit le nom et le titre de l'autre (vue croisée non couverte). Problème si : titre perdu, arc-en-ciel figé, pas de carte. Déjà vérifié auto : l741 (79 : données, retrait, compte sans rôle, faux profil). Durée : 2 min.

## T-708 (RÉDUIRE)

- T-708 | Cantin, Studio DEV (`NextZoneCountdownDev`, clé `NextZone_UnixTime` absente ou 0) | Mur NEW ZONE (`NextZoneCountdownDev`) : Préparer : Teleport 6 + GiveSpeed. Faire : regarder le mur au bout de la zone 6. Observer : « NEW ZONE IN » et le compte à rebours lisibles (Clément), mur bien posé ; clé à -1 : « NEW ZONE / SOON ». Problème si : illisible, mur absent. Déjà vérifié auto : a721 (textes, compte à rebours, clé -1). Durée : 1 min.

## T-710 (RÉDUIRE)

- T-710 | Clément | Retours du 11/12 (L-755) : 1) en ouvrant un colis, le « 1 IN N » monte en continu, sans répéter la même cote ; 2) après la casse, la vitesse ne reste pas au maximum puis ne chute pas d'un coup (à tester en ligne aussi) ; 3) pendant la poursuite, le vigile est 1,5 fois plus grand que le joueur et le poids s'affiche sur l'objet porté ; 4) dans sa boutique, caméra éloignée, on peut poser un objet.

## T-718 (RÉDUIRE)

- T-718 | Clément | Zone 5, l'Espace, dans le DEV (L-748) : Préparer : GiveItem de chaque objet de l'Espace. Même séance G que T-704. Faire : Les exposer, les regarder, ouvrir l'Index. Observer : Taille correcte, face avant vers la rue, sans socle (aucun banc) ; la soucoupe, l'alien, la planète et le trou noir bougent, les autres restent immobiles (aucun banc) ; chaque icône s'affiche dans l'Index. Problème si : Un objet à la mauvaise taille, un animé immobile, un immobile qui bouge, icône manquante. Déjà vérifié auto (bancs) : l748 et l6catalogue (chaque id est au catalogue). Durée : 4 min.

## T-722 (RÉDUIRE)

- T-722 | Cantin et un 2e joueur, Studio DEV (`CarryWeightLabelDev`) | Poids porté (L-755.3, `CarryWeightLabelDev`) : Préparer : `duo-pvp`. Faire : Voler un objet et marcher jusqu'à la zone safe, A regardant B. Observer : « N kg » lisible au-dessus de l'objet porté ; vu par l'autre joueur (aucune preuve de réplication) ; reste affiché jusqu'à la zone safe (aucune assertion). Problème si : absent chez l'autre, ou qui disparaît trop tôt. Déjà vérifié auto : l755 (12 : format « 12.5 kg », ajout au billboard, un seul Weight). Durée : 1 min.

## T-723 (RETIRER)

- T-723 | Cantin, Studio DEV, PC puis téléphone (`PlaceRayIgnoreShellDev`) | Pose en dézoomant (L-755.4) : Préparer : Étage acheté (SetShopLevel, GiveCash), un objet en main. Faire : Dézoomer au maximum et poser ; poser depuis au-dessus du toit ; poser depuis l'étage ; PC puis téléphone. Observer : Dans les 3 vues, le fantôme est vert et le clic pose l'objet. Problème si : fantôme rouge ou clic sans effet. Déjà vérifié auto (bancs) : l755p4 (le rayon de pose traverse le toit et le mur en simulation). Durée : 3 min.

## T-726 (RÉDUIRE)

- T-726 | Cantin, Studio DEV (`TreadmillPopsScatterDev`) | Pops du tapis éparpillés (`TreadmillPopsScatterDev`, repris de T-353) : Préparer : DEV, sur le tapis de ta boutique. Faire : courir 10 s, cliquer une bulle ×2, refaire au simulateur téléphone. Observer : les « +N » apparaissent tout autour (devant, derrière, hauteurs variées), lisibles et loin du HUD ; aucun « ×N » ni « +X » 2D qui vole vers le compteur (avec un trail aussi). Problème si : alignés en colonne, collés, illisibles, un « ×N » ou un « +X » 2D. Déjà vérifié auto : tapisscatter (4 côtés, hauteurs, écart, 6 par seconde), tapisrythme (bulle ×2, total montré = total crédité) ; rien sur « ×N » et « +X » 2D. Durée : 1 min.

## T-728 (RÉDUIRE)

- T-728 | Cantin, Studio DEV (le verrou de boutique est revenu depuis, L-786) | Retraits de l'après-midi : Préparer : une nuit proche (NightSkipTo « Night 20 », Studio seulement). Faire : ouvrir la boutique Robux ; être dans le couloir à la tombée de la nuit. Observer : plus de « View all tiers » ; « Night has fallen: back to your shop! » et retour chez soi sans saut gênant. Problème si : bouton encore là, saut de caméra. Déjà vérifié auto : nuitmaison (message, téléportation, objet porté non gardé). Durée : 2,5 min.

## T-733 (RÉDUIRE)

- T-733 | Cantin, jeu PROD (ou DEV publié), manette puis casque VR | Console et VR (activés sur le Creator Hub, jamais testés ; Cantin 11/12) : à la manette : menus, boutons, achats, caméra, tuto ; en VR : même parcours. Un appareil qui ne passe pas se désactive sur le Creator Hub, sans republier.

## T-736 (RETIRER)

- T-736 | Cantin, DEV, deux joueurs | Dépôt seulement dans la boutique (`DepositInsideOnly`) : Préparer : `duo-pvp`, B vole un objet chez A, boutique réelle de B. Faire : Courir derrière SA propre boutique avec l'objet ; entrer par la porte ; monter à l'étage. Observer : derrière le mur du fond l'objet reste porté ; par la porte : dépôt ; à l'étage : dépôt (géométrie réelle de la boutique non couverte : depotdedans tourne sur une fausse parcelle). Problème si : dépôt derrière la boutique, ou refus à la porte ou à l'étage. Déjà vérifié auto : depotdedans (30 : vrai `depositAllowed` de PvPService sur parcelle simulée). Fonction en PROD depuis le 11/12 : retirable le 18/12 par la règle des 7 jours si aucun bug signalé (Cantin). Durée : 3 min.

## T-739 (RÉDUIRE)

- T-739 | Cantin, DEV | Boutons NEED / MAX LEVEL de la liste Upgrades (`UpgradesList`) : spam et survol : Préparer : Admin GiveCash 0, ouvrir Upgrades du HUD (boutons NEED visibles), souris. Faire : Spammer NEED puis MAX LEVEL ; passer la souris sur un bouton en entrant par le haut, puis par le bas. Observer : le bouton reste à sa place sous le spam (aucune preuve sur la liste Upgrades) ; le pop de survol va au bout dans les deux sens (le 2e bug n'a jamais été reproduit hors vraie souris). Problème si : le bouton bouge, ou le pop reste à moitié. Déjà vérifié auto : fxshake (13) : même secousse et survol, mais sur l'ancien arbre SkillTree, pas sur la liste. Durée : 1 min.

## T-741 (RÉDUIRE)

- T-741 | Cantin, DEV (un serveur, puis deux comptes sur le DEV publié) | Admin abuse libre (12/12) : Préparer : deux comptes admin sur le DEV publié. Faire : lancer Luck ×2,5 2 min puis Cash ×0,5 « 1h30 » ; regarder le 2e serveur ; annonce de 120 s puis renvoi immédiat. Observer : 2 rangs dans la bannière, 2 lignes STOP ; 2 boosts sur B en 1 s ; le revenu est réellement divisé par 2 puis revient (argent) ; « Wait » au renvoi. Problème si : un boost absent sur B, revenu inchangé. Déjà vérifié auto : adminabuse (rangs, STOP, durées, replaces). Durée : 5 min.

## T-743 (RÉDUIRE)

- T-743 | Cantin, DEV | Tapis et boutique Robux (repris de T-139) : Préparer : DEV, un objet sous antivol (GiveItem puis pose). Faire : appuyer sur E sur l'objet ; regarder la caisse une boucle. Observer : Open Now proposé avec le bon palier (touche réelle) ; la caisse bouge en boucle de 4 s avec une secousse vers 2,8 s (Clément). Problème si : pas de proposition, caisse figée. Déjà vérifié auto : tierbtn, opennowboutique, robuxbulles, chancesvraies (×2 SPEED, plus de carte Open Now, Luck cachés, chances montrées depuis le 13/12). Durée : 3 min.

## T-744 (RÉDUIRE)

- T-744 | Cantin, DEV puis compte neuf | Titre OG au J2 (les critères sur le colis automatique du membre et le message du non-membre sont périmés : retirés) : Préparer : DEV, compte neuf (RewardTest « days 1 » en Studio). Faire : réclamer le J2 des récompenses de connexion, quitter, revenir. Observer : le titre OG est présent après la reconnexion (sauvegarde) et absent avant la réclamation. Problème si : titre perdu ou donné sans réclamer. Déjà vérifié auto : j2j7 (OG au J2, une fois, absent avant ; profil simulé). Durée : 2 min.

## T-745 (RETIRER)

- T-745 | Cantin, DEV | Colis du camion et du fourgon espacés : Préparer : StartEvent Truck et Van dans 2 zones au moins. Faire : ouvrir les colis, marcher entre eux. Observer : écart d'au moins 10 studs ; aucun colis dans un mur, dans l'eau ou hors de la rue. Problème si : colis collés ou coincés. Déjà vérifié auto : aucun (banc `colisespacement` à écrire). Durée : 3 min.

## T-747 (RÉDUIRE)

- T-747 | Clément, PROD ou DEV après les correctifs de Cantin (L-770) | Reprise de session et cadeaux : Préparer : GiveItem puis rejoin ; RewardTest play 20 et 60 min ; duo-pvp. Faire : quitter et revenir ; réclamer les cadeaux ; entrer dans la boutique d'un autre joueur ; acheter une arme plus forte. Observer : CRITIQUE : l'inventaire est là au retour ; les cadeaux de 20 et 60 min donnent ce qu'ils affichent, sans valeur folle (argent) ; entrer chez un autre joueur ; arme plus forte plus chère ; « x2 SPEED » n'affiche qu'un texte (ces trois derniers non prouvés). Problème si : inventaire perdu, valeur fausse. Déjà vérifié auto : recompenses1412 (123 : cadeau de 1 h « Flying Saucer »). Durée : 6 min.

## T-748 (RÉDUIRE)

- T-748 | Cantin, DEV, deux joueurs A et B (`ShopGlassRebuildWithInside`) | Vitre qui se referme avec quelqu'un dedans (`ShopGlassRebuildWithInside`) : Préparer : `duo-pvp`, A et B ; boutique de A garnie. Faire : B casse la porte de A, entre, prend un objet, reste 30 s, sort à pied à travers la vitre, dépose chez lui ; de dehors, B tente d'entrer ; refaire en restant dedans après la reconstruction ; verrouiller pendant la casse. Observer : la vitre revient sans téléporter B (à l'écran) ; sortie avec l'objet et dépôt chez B (vol complet : joué par Cantin) ; resté dedans B peut encore prendre un objet, sorti plus rien sans recasser (assertion non nommée) ; boutique verrouillée pendant la casse : la porte attend que B sorte en PROD, la porte est refaite et B sorti en DEV (aucune preuve nommée). Problème si : B téléporté, bloqué dedans, ou entre sans recasser. Déjà vérifié auto : vitreferme (62 : porte refaite à 30 s, B dedans, verre solide) ; vitresortie (52) ; volsave (3284 : transfert sauvegardé). Durée : 2 min.

## T-751 (RÉDUIRE)

- T-751 | Cantin, DEV, après la pose de `BB_TreadmillGoal` par Clément (L-778) | Objectif du tapis (L-778, `BB_TreadmillGoal`) : Préparer : tapis de ta boutique, GiveSpeed juste sous un seuil de zone puis au-delà de la zone 6. Faire : regarder le panneau puis le bouton ×N, PC puis téléphone ; refaire avec une autre Speed. Observer : « NEXT ZONE », la vitesse suivante (« 15K SPEED »), une barre qui monte avec la Speed (deux valeurs différentes), le panneau bien posé sur le tapis, le bouton ×N dessous sans chevauchement ni texte coupé ; après la zone 6 « ALL ZONES OPEN ». Problème si : barre figée, panneau absent ou mal posé, chevauchement. Déjà vérifié auto : treadmillgoal (textes, format, compte à rebours, SOON ; barre testée à 0 seulement). Durée : 1,5 min.

## T-754 (RÉDUIRE)

- T-754 | Cantin, jeu DEV (`UnboxCamera`) | Ouverture, garde-fous (`UnboxCameraDev`) : Préparer : Profil de zone 1 (magasin étroit) ; réglage Roblox « Réduire les mouvements » ; panneau Configs pour couper UnboxCamera. Faire : Ouvrir un colis et mourir (ou quitter) en plein milieu ; rouvrir ; ouvrir avec « Réduire les mouvements » activé ; ouvrir dans le magasin le plus étroit. Observer : Après mort ou départ en pleine ouverture : ni barre ni flash ne restent et les contrôles répondent tout de suite (la mort et le départ eux-mêmes ne sont pas prouvés par banc) ; avec « Réduire les mouvements », rien ne bouge ; dans le magasin étroit, la caméra ne traverse pas les murs. Problème si : une barre ou un flash reste, les contrôles ne répondent pas, la caméra traverse un mur, un mouvement persiste. Déjà vérifié auto (bancs) : unboxcamera (fin d'ouverture nettoyée, couper l'interrupteur à chaud ramène l'ouverture d'avant). Durée : 4 min.

## T-755 (RÉDUIRE)

- T-755 | Cantin, Studio DEV (`GroupGiftClaim` ; commande Studio `workspace:SetAttribute("GroupGiftTest","nonmember <toi>")`, puis `"member <toi>"`, `"reset <toi>"`) | Free Gift (`GroupGiftClaim`) : Préparer : `GroupGiftTest "nonmember <toi>"` puis `"member <toi>"` (Studio) ; un vrai compte non membre dans le DEV publié. Faire : JOIN puis CLAIM, quitter et revenir. Observer : non membre refusé avec un message ; membre ×2 chance 30 min, prochaine ouverture doublée ; 2e CLAIM « already claimed » ; temps restant gardé ; vrai groupe. Problème si : CLAIM accordé à un non-membre, temps perdu. Déjà vérifié auto : freegift (non membre, membre, 2e CLAIM, formule). Durée : 3 min.

## T-756 (RÉDUIRE)

- T-756 | Cantin, Studio DEV (`BubblesPaid` ; commande Studio `workspace:SetAttribute("MonetizationTest","<toi> Bubble50")`) | Bulles payantes (`BubblesPaid`) : Préparer : `MonetizationTest "<toi> Bubble50"` (Studio) ; bulle ×10 ou plus : aucun crochet aujourd'hui (préparation `bulles-payantes` à coder). Faire : sur le tapis, hors tapis, remonter, rejoin ; voir le prix d'une bulle ≥ ×10, ouvrir l'achat, Annuler. Observer : ×50 pendant 3 s ; hors tapis « saved » puis boost en remontant (sauvegarde) ; prix visible sur la bulle, un clic n'ouvre qu'une fenêtre d'achat ; rien sans paiement. Problème si : boost perdu, achat sans paiement. Déjà vérifié auto : bullespayantes, bulle7, robuxbulles. Durée : 3 min.

## T-758 (RETIRER)

- T-758 | Cantin, DEV publié (`FirstHeistEvent`, `ToolBoughtEvent`) | Télémétrie du premier braquage (12/12) : après un premier braquage de la zone 1 et un achat d'arme sur le DEV publié, les événements `FirstHeistZone` et `ToolBought` arrivent dans le Creator Hub (Custom events). Logique vérifiée par banc firstheist (contenu des événements, une seule fois par zone, rien pour camion, cadeau ou admin, Origin New/Old ; 44/0).

## T-761 (RÉDUIRE)

- T-761 | Cantin et un 2e joueur, Studio DEV, achat de test (`VIPPass`) | VIP (L-804) : achète le VIP → titre « VIP » au-dessus de ta tête vu par l'autre joueur, [VIP] en or devant ton nom dans le chat, revenu +10 %. Déjà vérifié par le banc l804 (effets, interrupteur coupé = rien). |

## T-763 (RÉDUIRE)

- T-763 | Cantin, DEV, deux joueurs (`ShopAttackerMark`, `ShopDefenseFling`, `LockBrokenDoor`) | Défense de la boutique (L-800, `ShopAttackerMark`, `ShopDefenseFling`, `LockBrokenDoor`) : Préparer : `duo-pvp`. Faire : B tape la vitre de A ; A frappe B loin de sa porte ; porte cassée, A verrouille ; comparer avec le bandeau v4. Observer : B en rouge chez A seul ; B vole à environ 60 studs avec effet et son de l'impact (Clément) ; porte refaite et B sorti au verrou (assertion nommée absente) ; bandeau v4 « HIT THEM! » et marque rouge se lisent bien ensemble. Problème si : mal lisible, pas de vol, B reste dedans. Déjà vérifié auto : l800 (49 : marque de 20 s, projection, verrou de 60 s). Durée : 3 min.

## T-765 (RÉDUIRE)

- T-765 | Cantin, DEV, deux joueurs, compte admin (`AdminTargetBoosts`) | Admin ciblé (L-797) : ×1000 sur la cible → son prochain colis sort énorme, le suivant normal ; méga lock 2 min → l'autre ne casse pas sa porte ; méga force → vitrine PNJ cassée d'un coup ; titre OWNER donné puis retiré. |

## T-771 (RÉDUIRE)

- T-771 | Cantin, DEV (`CashPadPitchRamp`, `LeaderboardTop100`) | Plaques et classements (L-794, L-793) : 10 plaques d'affilée, écouter le son qui monte, plafonne puis retombe après une pause ; sur le DEV publié, le panneau Top 100 défile avec de vraies données. Vérifié auto : banc l794 (crans 0 à 8 puis plafond, retour après 1,2 s, 100 lignes) ; Claude en Play le 14/12 (+6 % par plaque, retour à 1,0). |

## T-772 (RETIRER)

- T-772 | Cantin, DEV publié (`QuitAnalytics` ; Creator Hub > Analytics > View Events) | Analytics de départ (L-811) : compte neuf, 2 min de jeu puis quitter, puis revenir : `SessionPulse`, `TutorialStepTime`, `FirstUnbox`, `SessionEnd`, `QuitAfter` et `ReturnVisit` arrivent dans le Creator Hub. Studio n'envoie rien. Logique vérifiée par banc l811 (quels événements, quand, interrupteur coupé = rien ; 146/0).

## T-776 (RÉDUIRE)

- T-776 | Cantin, DEV, compte neuf (`TutorialNoPaidOffers`, `TutorialTrainCheer`) | Tuto sans offres payantes (L-821) : Préparer : compte neuf. Faire : jouer le tuto jusqu'à la fin des 10 s de tapis, puis après. Observer : aucune fenêtre d'achat qui s'ouvre seule ; « +X Speed! » à la fin du tapis ; tapis net sans chevauchement sur téléphone ; les offres reviennent. Problème si : fenêtre d'achat, offre visible pendant le tuto. Déjà vérifié auto : l821 (bulles), l821tier (boutons ×N). Durée : 2 min.

## T-777 (RÉDUIRE)

- T-777 | Cantin et un 2e joueur, DEV (`TutorialSafe`, `BatGlassHint`) | Tuto protégé (L-824, `TutorialSafe`, `BatGlassHint`) : Préparer : un 2e joueur, compte neuf. Faire : tuto en cours : le 2e joueur frappe la porte ou prend un objet ; coup de batte devant une vitrine PNJ. Observer : pas de batte avant la fin, puis elle arrive ; refus « This player is still in the tutorial! » puis permis ; « Use your tool to break windows! » (une fois par 5 s au plus) ; première minute fluide (ces deux interrupteurs sont éteints en PROD : ce test ouvre leur allumage, C2). Problème si : vol possible pendant le tuto, message absent. Déjà vérifié auto : l824 (50 vérifications, DEV). Durée : 2 min.

## T-778 (RETIRER)

- T-778 | Clément ou Cantin, DEV, compte neuf (`TutorialPlaceGuide`) | Poser l'objet (L-826) : en ramenant l'objet du tuto, un anneau pulse à l'entrée de ta boutique ; dedans, l'invite « Put it down to unlock it! » montre la bonne touche sur PC et la case sur téléphone ; poser l'objet à l'anneau marche, puis le temps du déverrouillage s'affiche sur l'objet. Vérifié au banc `tutoguide` (70/0) ; le rendu et la pose à cet endroit restent à voir.

## T-779 (RETIRER)

- T-779 | Clément ou Cantin, DEV, compte neuf (`TutorialSmashHint`) | Casser la vitre (L-827) : en sortant de ta boutique, « SMASH! » rebondit sur la vitre de la Supérette, se voit de loin et en faisant le tour du magasin, puis disparaît quand la vitre casse. Vérifié au banc `tutoguide`.

## T-780 (RÉDUIRE)

- T-780 | Clément, DEV | Pluies d'admin abuse (L-791, L-843 ; `AdminAbuseThemes`) : Préparer : Panneau Admin ; un colis à ouvrir ; un toit. Faire : Lancer CLOVERFALL, MONEY RAIN, DISCO et METEOR SHOWER, sous un toit et pendant l'ouverture d'un colis. Observer : Pour chacun : la pluie couvre toute la map, le ciel prend la teinte du thème, la pluie s'arrête sous un toit et pendant l'ouverture (aucun banc) ; les 4 pluies sont belles et lisibles ; MONEY RAIN, DISCO, METEOR SHOWER : boosts et durées sans banc. Problème si : Pluie seulement dans la rue, ciel inchangé, pluie sous un toit, pluie laide. Déjà vérifié auto (bancs) : l791 (71 : lancement CLOVERFALL seulement). Durée : 7 min.

## T-786 (RETIRER)

- T-786 | Cantin, DEV | Raretés et cadeaux (`VehicleBoxZoneRarity`, `GiftZoneFromHeist`) : Préparer : Teleport 5 puis StartEvent Truck (ou Van palier 4 ou 5). Faire : Ouvrir les colis du camion ou du fourgon et regarder la zone de chaque objet. Observer : Chaque objet est de la zone de son colis (a530 absent du lanceur : aucun banc sur l'arbre actuel). Problème si : Un objet d'une autre zone que son colis. Déjà vérifié auto (bancs) : giftzone (125 : BestHeistZone 1, J2 réclamé, WheelTest force 2 = objet de zone 1). Durée : 4 min.

## T-797 (RÉDUIRE)

- T-797 | Cantin, DEV (`WheelRewardsCloseOnLeave`) | Roue et récompenses fermées hors zone (L-843.2) : en sortant à pied de la zone de la roue puis de celle du cadeau gratuit, l'écran ne se ferme pas au bord de la zone mais environ 2 studs après (ressenti de la marge). Logique vérifiée par banc l843ferme (82 : fermeture à la sortie, ouverture par le HUD hors zone gardée, tour en cours → lot en notification).

## T-799 (RÉDUIRE)

- T-799 | Cantin, deux joueurs, DEV (`ShopLockNoReentry`) | Grille du verrou (L-823) : B casse la porte de A, entre, sort par la vitre refermée, reste collé devant et essaie de rentrer → la vitre bloque ; A verrouille, B pousse contre la vitre pendant que la grille remonte → B ne rentre pas ; sortie normale en marchant et en courant → aucun accrochage ni rebond ; méga lock admin sur A pendant que sa porte est cassée → la porte se refait, B (sorti) ne rentre pas. Vérifié auto : banc l823 (70 vérifications, 11 échecs sur l'arbre coupé), 12 bancs voisins SUCCES. Reste : le ressenti avec la vraie physique (`ReturnSlack` 0,5). À trancher plus tard : `ShopGlassExit.Locked` faux quand `ShopLock` est coupé à chaud. Reprend aussi T-571 (tri du 15/12, docs/claude/notes/2026-12-15_tests-retires.md). |

## T-801 (RÉDUIRE)

- T-801 | Clément, DEV (`EventPillsV4`, `AdminAbuseThemes`) | Pastilles d'événements v4 (L-851) : lancer LUCK ×2 6 min et CASH ×3 depuis le panneau Admin, puis CLOVERFALL → un ruban de 10 s par boost (« ×2 LUCK 6 MIN », couleur de l'événement), puis une pastille avec icône et ×N en bas à droite ; PC : survol ouvre la bulle (nom, ligne, « 5:42 LEFT ») ; téléphone : toucher, se referme seule après 5 s, pastilles au-dessus du bouton de saut ; le fourgon garde sa bannière, le carré SPEED WEEKEND disparaît. Vérifié auto : banc l851 (64 vérifications), a167, a285, a294, a297, adminabuse, l791 (7 SUCCES). À juger : rendu, police Montserrat Heavy, signes de repli (⚡ 💥 🚚 🧪 🎁) faute d'icônes, couleurs V0 (jaune, bleu, orange, violet). |

## T-803 (RÉDUIRE)

- T-803 | Cantin, DEV (`TreadmillZoneEnter`) | Tapis par la UseZone (L-825) : sauter par-dessus le tapis et retomber sur la console, entrer par l'avant, par un coin, par le haut → on monte et on court tout de suite ; descendre en sautant puis rester dans l'anneau → ne remonte pas ; sortir de l'anneau et revenir → remonte ; tuto étape 6 et autre joueur près du tapis → pas de montée pour lui. Point connu : après une descente, aller sur la console puis revenir sur la bande remonte (règle d'avant). Vérifié auto : banc l825 (108 vérifications, 4 passes), 21 bancs SUCCES. Touche la première minute du joueur : test humain avant la PROD. Anneau et couleur : Clément. |

## T-805 (RETIRER)

- T-805 | Cantin, DEV (`GiftZoneVanWeekly`) | **16/12 : seul le classement de la semaine est concerné (le fourgon V2 ne lit pas la zone de référence, banc `giftvan` 198 contrôles ; L-937).** Cadeaux du fourgon blindé et du classement de la semaine : même règle que les autres cadeaux, l'objet est de la plus haute zone braquée (`BestHeistZone`, bornée aux zones) ; profil avec `BestHeistZone` 1 qui reçoit un cadeau de fourgon ou du classement → objet de zone 1 (avant : meilleure zone possédée) ; profil sans le champ ou `HeistZoneReference` coupé → comme avant. Vérifié auto : relecture du commit 0d0d292f (ArmoredVanService, WeeklyLeaderboardService) ; aucun banc propre trouvé, `giftzone` couvre la règle des autres cadeaux : à compléter si besoin. |

## T-806 (RÉDUIRE)

- T-806 | Cantin, DEV (`AdminPanelV5`) | Panneau Admin v5 (L-856) : ABUSE : LUCK ×2 6 min et CASH ×3 10 min en THIS SERVER puis LAUNCH → tournent ici, rien sur un second serveur DEV, puis ALL SERVERS → les deux les ont ; THEMES : onglet à part, CLOVERFALL en THIS SERVER donne ciel et trèfles ici seulement ; STATS : `-` et `+` sur un autre joueur, le niveau suit ; GIVE : un appui donne l'objet avec la mutation choisie ; EVENTS : ITEM RAIN en RUNNING avec le temps restant, STOP l'arrête, TRUCK part pendant ITEM RAIN ; RESET : la ligne CASH ouvre la confirmation, « reset » en minuscules ne fait rien, RESET remet l'argent seul à 0 ; ANNOUNCE : ligne de chat de 7 s (tête, nom), THIS SERVER ici seulement, ALL SERVERS partout ; un seul anneau d'onglet à la fois ; PROD simulée (`AdminSimulateEnv = "PROD"` + `AdminProdSafety`) : IRONIX01 ou charmentvideo donne argent et vitesse avec une ligne au journal, un admin par le seul rang du groupe non. Vérifié auto : banc adminv5 (170 vérifications, mutations rouges 17), relecture sécurité sans critique. Reste : rendu et ressenti. |

## T-811 (RÉDUIRE)

- T-811 | Cantin, DEV, poursuite dans le couloir (`DecorNoCollide` ; Cantin 14/12) | Décor traversé : vigile aux trousses, courir tout droit à travers le décor : zone 1, les étals du marché (fruits, t-shirts, Fresh Veg), les bancs, les terrasses (tables, chaises, parasols), les mâts des fanions, les lampadaires, la poubelle et l'abribus ; zone 3, les étals de Noël, la patinoire et le sapin ; zone 5, la soucoupe, le robot, la fusée et les rochers de l'entrée. On passe sans s'arrêter, le vigile aussi. Accroupi derrière un étal, le vigile ne doit pas mieux te voir qu'avant. Restent solides : murs, façades, vitrines, portes, sols, trottoirs, et au hub les clôtures, statues, arbres et rochers (bancs, lampadaires et jardinières du hub traversés). Déjà vérifié : banc decorcollide (63 vérifications, passes on et off, vue du vigile arrêtée par un étal), inventaire de la place DEV par lecture (394 pièces visées). À voir : la sortie serveur dit « [DecorCollideService] 394 pièce(s) de décor traversées par les joueurs et les vigiles (groupe DecorPass) » ; un vigile qui recalcule un chemin peut encore contourner un étal (le pathfinding ne connaît pas les groupes). |

## T-813 (RÉDUIRE)

- T-813 | Cantin (tactile, profil neuf), puis Clément (rendu), DEV (`TutorialV4`, `TutorialTrain5`, `TutorialBatLater`, `TutorialSpawnSafe`, `TutorialTelemetry` ; Cantin 14/12, document de l'autre IA) | Tuto v4 : jouer le « Play court » de `agents/fix-1412b/tutov4-rapport.md` section 5 (hors git, sur le PC d'Ironix ; Claude le donne) : parcours de 3 à 5 min au tactile (Device Emulator : téléphone étroit puis tablette, puis souris), les quatre essais tactiles de la section 03 du document (loin puis longer la vitre ; un coup, attendre, recommencer ; laisser casser puis hésiter ; lampe puis ouverture), les tests de rupture ; dire « fini » et Claude lit les lignes `[TutoV4]` du journal serveur. À voir : une seule consigne à la fois (« SMASH THE WINDOW! », « KEEP HITTING THE GLASS », « GO INSIDE », « GO TO THE BOX », « RUN TO SAFETY! », « SELECT YOUR ITEM », « PLACE IT ON THE FLOOR », « STEP ON THE GREEN PAD », « BUY THE PLUNGER »…), le geste qui suit l'appareil, rien sur le joystick ni le saut, fin sur « BREAK WINDOWS FASTER » puis « STEAL ANOTHER ITEM ». Vérifié auto : banc tutov4 (273 vérifications, téléphone, clavier, manette, coupé et allumé), 15 bancs du tuto verts sur main (lancement 20261213-*-a4007a8b), typecheck A/B identique. Repli gris tant que Clément n'a pas posé TUT-002. **Depuis L-893 (14/12 nuit), la référence est le déroulé v5.1** : suivre `docs/claude/tuto/TUT-002_v5_1_planche.jpg` image par image : 1 rectangle éclairé sous un voile sombre, au plus 1 ligne au sol et 1 flèche rouge, flèche de bord seule hors de l'écran ; aucun chevron aux pieds, aucun coin doré, aucune flèche en l'air ; pas de voile en fuite, la nuit, sous la lampe ; « 3s » + barre à l'antivol ; « $X / $110 » + barre à COLLECT MORE CASH, jamais de ventouse au-dessus du tapis ; anneau qui part de midi et se vide si on relâche ; à noter : le voile gêne-t-il la marche vers la vitrine ? **En plus depuis la tranche 2 (`7ea75d0b`)** : la section 4 de `agents/fix-1412b/tutov4b-rapport.md` (aide graduée : 4 s sans frapper près de la vitre, 2 erreurs de suite, 8 s sans rien ; lampe : flèche vers un point au sol hors du faisceau ; anneau qui se remplit ; vignette qui vole jusqu'à sa case ; coins sur le futur présentoir ; pose refusée 2 fois ; manette ; boutique ouverte mesurée). À noter : un point hors lumière inatteignable, une aide qui revient en boucle pendant qu'on agit. (repris de T-789 et T-809) à l'étape 7, bulle et flèche vers l'objet au sol ; deux comptes neufs, B arrive plus de 10 s après la casse de A : pas de « Sneak into the store! » ; A en boutique frappe B (en tuto) entré chez lui : le coup passe ; aucun bouton Skip à aucune étape ; à la fin, la bulle dit « Your bat is only for hitting players! No hits in the safe zone, except to defend your shop. » et la batte arrive dans la barre en même temps, puis y reste ; plus de « Protect your shop: Reinforced Door and Lock! ». |

## T-818 (RÉDUIRE)

- T-818 | Clément, DEV (`AdminL880` ; L-880) | Annonces et Admin : lancer un admin abuse Luck ×2 3 min (THIS SERVER) → pluie de trèfles et ciel vert, qui finissent avec l'abuse ; envoyer 6 annonces All Server → 5 lignes empilées, la plus ancienne part ; à l'effacement, le cercle de l'avatar et les contours disparaissent avec le texte ; onglet GIVE : plus de bouton Potion. Vérifié auto : banc l880 (rouge sur la base, coupé = avant), 9 bancs admin voisins verts sur main `80f86bf9`, typecheck identique. Reste le rendu. |

## T-820 (RÉDUIRE)

- T-820 | Cantin, DEV, compte hors du groupe (`FreeGiftSteps` ; L-884), une fois `LikePopup` posée par Clément | Free Gift en 3 fenêtres : onglet Free Gift → LIKE ouvre la fenêtre, « I LIKED IT » → CHECKING... environ 2,5 s puis LIKED! ; FAVORITE ouvre la fenêtre de favori de Roblox (dire si elle s'ouvre bien pour la place, et si « Favorite » met FAVORITED!) ; CLAIM reste grisé et refusé ; JOIN ouvre l'invitation du groupe ; une fois membre, CLAIM donne le cadeau, un 2e CLAIM dit « already claimed ». Sans `LikePopup` : LIKE se coche au toucher, comme avant. Vérifié auto : banc l884 (61 vérifications, rouge sur la base, coupé = avant), 16 bancs voisins verts sur main `8946aeda`, typecheck identique ; serveur inchangé (seule l'appartenance au groupe débloque le cadeau). Non couvert par les bancs : la vraie réponse de Roblox au favori d'une place, le rendu. (repris de T-838) si la fenêtre native de favori échoue (place non publiée, API refusée), l'étape FAVORITE se coche toute seule, sans fenêtre à nous. |

## T-825 (RÉDUIRE)

- T-825 | Cantin, DEV (`StoreReqSignGround` ; Cantin 14/12) | Panneaux des magasins posés au sol : dans le couloir, les panneaux « MINI MART · Speed · Strength » à côté des magasins touchent le sol (avant : ~2 studs au-dessus de la chaussée depuis la map courte). Vérifié auto : diagnostic mesuré dans le DEV (8 panneaux à 1,9-2,1 studs du sol), bancs des panneaux verts (l772, a94, a226, a262). Reste à le voir. Reprend aussi T-752 (tri du 15/12, docs/claude/notes/2026-12-15_tests-retires.md). |

## T-828 (RÉDUIRE)

- T-828 | Cantin, DEV, map courte de Clément (`ShortCorridor` ; L-873) | Couloir court : (1) poursuite en zone 1 puis zone 3 : le vigile reste sur les talons sans coller (écart ~20 studs), la fuite garde sa tension ; (2) camion en zone 1 : il arrive en roulant depuis la zone 1 (plus depuis le hub), ses colis tombent sur la chaussée, aucun dans une vitrine ; (3) foule et témoin qui fuit : restent sur la chaussée de leur côté sans boucher la rue. Vérifié auto : banc l873 (valeurs ramenées allumé, anciennes coupé ; ×1,4, vitesses, temps de zone et économie identiques), bancs de poursuite, témoins, camion, fourgon. Fourgon : 150 s gardés (V0 de Cantin), trajet repris dans le lot du fourgon. |

## T-841 (RÉDUIRE)

- T-841 | Cantin, ressenti | même ouverture en DEV, sur PC et téléphone : durée (3,3 s Commun à 6,9 s Secret), commandes rendues à la fin, aucun saccade ; ouvrir aussi un colis du camion et un colis offert. Coupé (`/feature UnboxChestV5Dev off` ou Configs) : l'ouverture d'aujourd'hui. |

## T-843 (RÉDUIRE)

- T-843 | Clément (rendu), deux joueurs, DEV (`TheftAlertV4` ; L-898) | Se faire braquer par un second joueur : « HIT THEM! », pseudo du voleur, icône et $/s de l'objet, aucun chrono sur le bandeau ; casser une vitrine : bloc POLICE « POLICE » puis « 9s » sur deux lignes, rouge à 3 s ; les deux ensemble : le bandeau descend sous le bloc POLICE et remonte quand la police part. Déjà vérifié au banc l898 (allumé et coupé). |

## T-857 (RÉDUIRE)

- T-857 | Cantin, DEV, compte neuf, PC (1366 × 710 et 1920 × 1022) puis téléphone (`TutorialV5`, `PlaceIncomeFlyOff` ; L-905) | Tuto v5 : (1) casser la vitre de la Supérette → tout de suite GO TO THE BOX, rectangle sur un colis, jamais GO INSIDE (noter si « GO IN THE SHOP » apparaît encore, et où) ; (2) prendre l'objet → RUN TO YOUR SHOP!, flèche vers la sortie puis vers sa boutique ; (3) GO TO YOUR SHOP → le rectangle prend toute la boutique, le reste sombre ; (4) SELECT YOUR ITEM → rectangle exactement sur la case (PC et téléphone) ; (5) DISPLAY YOUR ITEM → le rectangle reste même de près ; à la pose, plus de gros « +$X/s » qui vole, particules toujours là ; (6) boutique d'outils → flèche rouge qui rebondit sur BUY ; (7) BREAK WINDOWS FASTER → rectangle sur la case de la ventouse ; (8) second vol guidé : STEAL ANOTHER ITEM, GO TO THE BOX, colis « ×10 LUCK », objet ramené, puis TUTORIAL COMPLETE! (cadeau Galaxy Projector validé par Cantin le 16/12) ; (9) quitter pendant le second vol et revenir → le Galaxy Projector une seule fois ; quitter avant les 15 min et revenir après → étape 3 à l'arrivée. Déjà vérifié au banc tutov5 (130 vérifications) et par 20 bancs du tuto. (repris de T-847 et T-852) 1er colis = Jelly Double-Decker comme avant ; le colis du second vol est tiré à chance ×10 (Peu commun 6,9 % au lieu de 2,7 %, pas garanti), le suivant revient à la chance normale ; touche la sauvegarde : PROD seulement après ce test ; la vitrine de la zone 1 a 5 PV (barre et texte « 5 ») et se casse en 3 à 5 coups. Repris de T-507 (16/12) : avec un compte neuf, le tuto va jusqu'au bout, flèches comprises (garde-fou de la règle « tuto périmé »). |

## T-858 (RÉDUIRE)

- T-858 | Cantin, DEV, après création des produits sur Roblox (`VipAndX2Boosts`, `ServerLuckLowPrices`, `RobuxTierCardsV86`, `LockOffersL901` ; L-886, L-888, L-890, L-901) | Boutique Robux : VIP « +15% income, +15% speed » (pastille VIP du HUD « +15% ») et plus de +10 s de verrou ; ×2 Cash et ×2 Speed à 19 R$ : revenu ×2 et gains du tapis ×2 pendant 30 min, pastille pendant toute la durée, rachat = +30 min ; Server Luck 19 / 49 / 99 R$ (×4 après ×2, ×8 rachetable) ; une seule carte par échelle de paliers ; Lock 10 min à 30 R$ : la boutique se verrouille 10 min ; carte FastOpen « Long Lock ». Avant la création des produits, ces cartes sont « Soon ». Déjà vérifié aux bancs boutique1412 et lockfor, et par une relecture profonde. Achats : PROD seulement après ce test. Joué par Claude le 15/12 en Studio DEV (achats par le crochet MonetizationTest, même don qu un reçu) : produits créés, plus de « Soon », prix 19 / 19 / 30 et Server Luck 19 / 49 / 99 ; ×2 Cash : revenu 552 → 1 104 $/s, 30 min, rachat +30 min ; ×2 Speed 30 min ; Lock 10 min : boutique verrouillée 598 s ; Server Luck ×2 puis carte ×4 (« 2x → 4x »), puis ×8 rachetable sans « 8x → 8x » ; VIP « +15% income, +15% speed » sans +10 s. **Raté** : en-têtes des cartes restés sur l exemple de la maquette (packs « +$1.2K », boosts « DOUBLE Luck! 1x → 2x »), correctif en cours. Reste à Cantin : un achat par la vraie fenêtre Roblox. |

## T-870 (RÉDUIRE)

- T-870 | Clément (rendu), puis Cantin, DEV (`BubblePaidTints` ; L-914) | Bulles payantes teintées : Préparer : bulles-payantes (faire apparaître x10, x20, x50, x100) ; réglage « animations réduites » ensuite. Faire : regarder les bulles sur son tapis ; activer « animations réduites ». Observer : couleurs à côté des icônes (x10 violet, x20 rouge), vitesse de rotation x50 et x100, liseré jaune bien retiré (Clément 16/12) ; « animations réduites » : rien ne tourne (non prouvé au banc). Problème si : liseré encore là, bulle qui tourne en animations réduites. Déjà vérifié auto : l914 (56 : couleurs, immobile x10 et x20, arc-en-ciel 4 s, x7 et gratuites intactes). Durée : 4 min (Clément).

## T-897 (RÉDUIRE)

- T-897 | Clément (rendu), PC puis téléphone, DEV, compte neuf ou tuto remis à l'étape 1 (`TutorialSpawnCamera` ; L-956, 17/12), séance C du tuto | Logique prouvée par le banc spawncam (direction, attribut, interrupteurs) et les bancs du tuto. À voir : à la première image jouable, la caméra regarde vers la vitrine du Mini Mart (couloir, zone 1), dos à la zone sûre, sans tourner la caméra à la main ; la flèche de « GO TO THE MINI MART » est dans le champ ; la caméra se tourne ensuite librement (aucun à-coup ni retour forcé) ; mourir et réapparaître pendant le tuto ne la retourne pas.

