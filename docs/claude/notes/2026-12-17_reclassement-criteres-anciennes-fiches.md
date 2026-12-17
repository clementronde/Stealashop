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

