# Tests retirés de la liaison, 2e vague (15/12 au soir)

Décision de Cantin : retirer les tests A_RETIRER sûrs du tri complet (`2026-12-15_tri-tests-complet.md`), sauf ceux dont le remplaçant n existe que dans le DEV, les « moins sûr » et ceux liés à une question ouverte (gardés). Pour remettre un test : recopier sa ligne ci-dessous dans « Tests à faire ».

## T-568

Raison et preuve (tri) : doublon : lampe et portée = T-590 + T-584 ; signes = T-630 ; la « discrétion » est annulée par `ChaseOnTake` (T-598) puis `ChaseOnStoreExit` (T-691) || la ligne dit elle-même « (a) annulée, (b) se joue dans T-630 »

```
- T-568 | Cantin, PC, jeu DEV | Vigile de ronde en alerte (L-602, 123154cd, GuardAlertDev) : casse une vitrine et entre → lampe et « ? » au-dessus du vigile ; la jauge monte seulement dans le faisceau (35 studs, environ 2 s), baisse derrière lui ou derrière un mur ; pleine : « ! » et poursuite, abandon après 10 s sans objet ; prendre un objet le fait partir tout de suite. Juger distances et rendu (vigile à l'échelle 1,5). Bancs verts ; pas joué. **Discrétion (86e227a8, décision de Clément)** : ouvre un colis dans le dos du vigile et prends l'objet → personne ne part ; passe devant lui avec l'objet → « ! » et départ immédiat ; refais un vol dans son dos et sors sans passer devant lui → aucun vigile, même à la fin du chrono ; prendre un objet sous ses yeux → départ immédiat. Le vigile ne repère le porteur que dans le magasin, jamais à travers la vitrine (V0 de Claude). **Mise à jour 08/12** : (a) la partie « discrétion » est annulée par `ChaseOnTake` (grâce 0, T-598) ; (b) avec `GuardSignsV2` allumé, plus de jauge de soupçon : loupe quand il cherche, « ! » dès qu'il te voit dans la lumière, « ? » rouge qui se vide quand il t'a perdu : les signes se jouent dans la nouvelle ligne « vigile 08/12 soir » ; ne garder ici que la lampe, la portée et l'échelle.
```

## T-598

Raison et preuve (tri) : remplacé par T-691 (Cantin 10/12 soir : le vigile ne part qu'à la SORTIE du magasin, `ChaseOnStoreExit`) : l'attendu « part tout de suite, vu ou caché » est faux || Features.luau:1756-1764

```
- T-598 | Cantin, PC, jeu DEV | Poursuite directe après la prise (Cantin 06/12, `Guards.Stealth.CarryGrace` 1,5 → 0) : ouvre un colis de rayon et prends l'objet → le vigile du magasin part tout de suite, sans attente ; vu ou caché, il part quand même (ChaseOnTake). Vérifié par Claude : banc l616 adapté (grâce 0 : poursuite dès la prise, même caché ensuite), bancs l602, heistnotimer, nav, tutov3, skiptuto, rondefluide verts, typecheck nouveau 0 et ancien 25.
```

## T-178

Raison et preuve (tri) : doublon de T-087 (même scène : témoin qui court, Snapping, flash) ; vérifié aux bancs a221 || texte des deux lignes

```
- T-178 | Ironix, seul | Témoin qui fonce (L-215 point 4, a221) : premier coup sur la vitrine → le témoin court (WalkSpeed ≥ 24), puis `Snapping` devient vrai et `WitnessFlash` monte avant la casse. Pas joué par Claude le 2026-11-17 (le temps du Play était épuisé) ; vérifié au banc a221.
```

## T-132

Raison et preuve (tri) : le poids s'affiche déjà sur étiquette/carte/barre en « K/M/B kg » : couvert par T-610 (1) et T-384 ; l'exemple « 1,250 kg » est de l'ancien format || ligne T-610 ; `Shared/ItemWeight`

```
- T-132 | Ironix, seul | Texte du poids (L-198, a203), une fois `Weight` livré par Clément : le poids (« 1,250 kg ») s'affiche sur l'étiquette d'un objet exposé, d'un objet porté, sur le socle « BEST ITEM » et dans les cases de la barre du bas. Pas vu en Play par Claude ; vérifié au banc a203.
```

## T-442

Raison et preuve (tri) : périmé : « tapis 6 = 150K » faux (`TreadmillCosts[6] = 480_000`), poids V2 remplacé par poids sans plafond (T-610), luck affichée = T-535 || Economy.luau:341

```
- T-442 | Clément ou Cantin, jeu DEV | Poids V2 (L-444 b, a513 v2) : ouvre des colis à ×8 de chance ou plus ; les objets de 1 000 kg et plus sortent nettement plus souvent qu'à ×1 ; un objet de 100 kg rapporte ×10 un objet de 10 kg ; avec ×3 LUCK et le serveur ×2, la chance affichée vaut ×5 ; le tapis 6 coûte 150K. Juge le rythme de la zone 1 à la zone 3. Vu par Claude : banc a513 (79 vérifications : chances par palier, prix, temps de zone simulés). Vu par Claude (Play du lot 1) : tapis 6 à 150K ; ×3 LUCK et serveur ×2 donnent ×5 ; 20 ouvertures de zone 1, toutes Communes, revenus justes (kg / 10) ; 8 ouvertures à ×8 (un objet de 842 kg), trop peu pour juger « plus souvent ».
```

## T-594

Raison et preuve (tri) : remplacé par T-657 (défilement plus lent et plus rapide de 20 % le 10/12, chaque objet avec « 1 IN N », feinte) + T-629 (fumée) : les rythmes chiffrés (0,32 s à 0,09 s, 4 objets) sont périmés || ligne T-657 ; `UnboxRollOdds = true`

```
- T-594 | Cantin, PC puis téléphone (simulateur, portrait et paysage), jeu DEV | Défilement d'objets à l'ouverture (`UnboxItemRollDev`, Cantin 06/12 ; remplace le passage des silhouettes pour les colis de rayon des magasins PNJ) : panneau admin, section des trois boutons Natural, Normal, Feint (le choix vaut pour toutes les ouvertures suivantes jusqu'au prochain clic). (1) En zone 2, ouvre un colis en Normal puis en Feint, puis refais avec une rareté Rare ou plus → un seul objet visible à la fois au-dessus du colis, les premiers reconnaissables, puis ça accélère ; en Feint, un objet se pose, le son se coupe 0,35 s, le colis tressaute et 2 ou 3 objets passent vite avant le vrai gain ; (2) la carte, la cote, NEW! et le son de récompense n'arrivent qu'avec l'objet gagné ; (3) la valeur finale du compteur de luck et le moment où tu récupères tes déplacements ne changent pas ; (4) en Commun la fenêtre est courte (0,6 s : 4 objets, feinte presque invisible), dis si c'est gênant ; (5) choisis le rythme (Count 8, intervalles 0,32 → 0,09 s, pause 0,35 s) et la fréquence naturelle des feintes (`FeintChance` 0,25), réglages dans `Config/Unbox.New.ItemRoll`. À jouer avec T-629 (séance D) : avec `UnboxSmokeClearDev` la fumée de l'éclatement dégage le centre dès le premier objet, sans cacher le défilement ni la carte (V0 : décoratif et local). Vérifié par Claude : banc roll (85 vérifications) ; 06/12 au soir : animation de base remise (17e1a6ea, « tout V0 ») : le colis éclate et disparaît comme avant, les objets en couleurs prennent la place des silhouettes (même ancrage, nuage, zoom et bords), le vrai objet tremble puis devient blanc ; ni cote ni nom de rareté pendant le défilement ; feinte = l'objet posé sursaute avec un nuage et un coup de caméra ; à juger : premier objet affiché 1 à 2 s en Légendaire et plus, vrai objet qui tremble 0,2 s (avant 0,6 s) ; banc roll 155 vérifications, a462 et 17 bancs de l'ouverture verts ; 06/12 : feinte rendue lisible en Commun et Peu commun (pause gardée à 0,30 s en Commun, 0,35 s au-dessus, 061567f2) : refais Feint sur au moins deux colis de zone 2 donnant du Commun ou du Peu commun, bancs l599, l600, l601, a593, a527, tutov3, l616 verts, typecheck nouveau 0 et ancien 25 ; rien vu en Play. ; 07/12 : défilement plus lent (choix B de Cantin, c67b1700) : toujours 8 objets, le premier au moins 0,40 s, chacun au moins 0,15 s ; la révélation s'allonge seulement là où c'était trop court (sans feinte : +0,90 s en Commun, +0,45 s en Peu commun ; avec feinte : jusqu'à +1,70 s en Commun) ; à juger : en Commun, Peu commun et Rare sans feinte, le rythme est plat (0,40 s puis 0,15 s par objet, V0 `Slow.Squeeze`) au lieu d'accélérer ; banc roll 317 vérifications et 14 bancs de l'ouverture verts
```

## T-243

Raison et preuve (tri) : l'arbre est remplacé par la liste d'améliorations || `UpgradesList` true (L-801, `Features.luau:2644`), T-764 passé le 14/12 (`agents/fix-1412/seance-1412-resultats.md`) ; prix de l'arbre = table 2 de Config

```
- T-243 | Ironix, seul | Prix de l'arbre (L-266) : ouvre l'arbre et choisis une tuile → `NodePrice` et `NeedButton` montrent le nouveau prix (plus de « $250K » ni de « Need $4M »). Pas vu par Claude le 20/11 : `UI_Offline` restait ouvert et l'arbre ne s'ouvrait pas derrière. **Joué par Claude le 2026-11-24 (testeur 1, profil DEV non neuf, PC)** : arbre ouvert : prix « $1.3K » (Walls 1), Glass $1.9K, GlassRegen $2.6K, PotionLuck $1.7K, plus aucun « $250K ». Pas vu : `NeedButton` (profil trop riche). Reste : un profil pauvre. **fusion106 (2026-11-26)** : en DEV, les prix de l'arbre sont ceux de l'économie B/T (a486) ; ceux cités ici sont ceux de PROD. **Mise à jour 08/12** : écrit du 20/11 au 26/11 : à relire ; prix de la table 2 (L-266 est ancien) ; il reste à voir `NeedButton` avec un profil pauvre.
```

## T-638

Raison et preuve (tri) : rien || l'écran visé est l'arbre, remplacé par la liste (`UpgradesList` true, T-764 passé) ; banc arbrebonus 268 contrôles

```
- T-638 | Cantin, PC, jeu DEV (relance le Play) | Vrai bonus dans l'arbre de compétences (`SkillTreeBonusTextDev`) : ouvre l'arbre → plus de « +0% » partout : chaque nœud acheté montre ce qu'il donne vraiment, dans son unité (« +30 min », « ×1.1 luck », « +8 hits »…) ; un nœud au niveau 0 montre « +0 » dans son unité. Les décisions sur le contenu de l'arbre (Walls, Cameras, Offline Time…) sont dans `docs/claude/notes/2026-12-08_arbre-competences-audit.md`. Déjà vérifié par Claude : banc `arbrebonus` (268 contrôles).
```

## T-646

Raison et preuve (tri) : rien || tuiles de l'arbre remplacées par la liste (L-801, `UpgradesList`) ; banc arbrelisible 1 768 contrôles

```
- T-646 | Cantin, PC puis simulateur de téléphone, jeu DEV (relance le Play) | Arbre de compétences lisible (`SkillTreeReadableDev`, demande et maquette de Cantin du 09/12, L-667) : (1) chaque tuile montre le nom seul en blanc, la valeur actuelle avec son unité en vert (Reinforced Door « 80 hits » au maximum, Door Repair « 6%/s », Box Luck « ×1 », Offline Time « 5h max »…), le niveau en haut, le prix ou MAX en bas ; (2) sélectionne la porte au maximum → « Base 40 hits / Upgrade bonus +40 hits », « Total 80 hits » : tu dois pouvoir dire « elle tient 80 coups » sans réfléchir ; (3) sélectionne une compétence achetable → « Total A → B » avec le prix : « ce que j'ai et ce que je gagne si j'achète » ; Fitting Room → « Unlock fitting room » ; (4) sur téléphone, l'aide dit « Drag to move, pinch to zoom ». Tant que Clément n'a pas livré les lignes `Breakdown` (L-667), ces textes sont dans les deux cases actuelles du panneau ; la mise en page (arbre resserré, détail en bas sur téléphone) est à Clément. Déjà vérifié par Claude : banc arbrelisible (1 768 contrôles, les deux arbres, porte 5/5 = 80 coups égal à ce que le serveur applique), bancs de l'arbre, suite complète.
```

## T-267

Raison et preuve (tri) : rien || voile et billets vus par Claude ; son = T-331 (Cash_Pad au contact) + banc a317 (`Cash_Pad`, jamais `Cash_Collect`) + banc l794 ; T-864 coupe le son passif

```
- T-267 | Ironix, seul | Jus des plaques (L-299) : expose 4 objets, attends 30 s, vide 01 → 03 → 04 → 02 en courant → le voile vert se renforce à chaque plaque ; le compteur et le kaching partent à l'arrivée du premier billet, pas avant. Avec VISUAL EFFECTS sur OFF : compteur et kaching tout de suite. Branché (fusion98, a317) ; le kaching est `Cash_Pad`, jamais `Cash_Collect` ; en plus, la plaque flashe et s'enfonce et les billets sortent en fontaine. Déjà vérifié par Claude : voile et billets en fontaine vus, mais le son n'a pas pu être jugé : l'écran des gains hors ligne était ouvert (interdit d'y toucher), et dans ce cas le jeu garde exprès l'ancien encaissement (`Cash_Collect`). **À refaire par un humain avec l'écran des gains hors ligne fermé** : on doit entendre `Cash_Pad`, jamais `Cash_Collect`.
```

## T-448

Raison et preuve (tri) : rien (doublon T-743, dernier point) || `OpenNowOnLocked` allumé ; T-743 : « Open Now toujours proposé sur un objet sous antivol (E) »

```
- T-448 | Ironix ou Cantin, jeu DEV, boutique Robux allumée | Open Now par E (L-410, a520) : sur un objet posé encore sous antivol, E propose Open Now ; un vrai achat ne débloque que l'objet visé. Vu par Claude (Play du lot 3) : boutique éteinte, l'invite reste celle d'avant, rien de cassé.
```

## T-732

Raison et preuve (tri) : rien (doublon plus complet : T-660) || même fonction, mêmes prix

```
- T-732 | Cantin, Studio DEV (achats de test) | Armes et trails en Robux : le bouton violet affiche le prix (Phoenix 399, Void 499), l'achat de test donne l'arme ou le trail une seule fois.
```

## T-076

Raison et preuve (tri) : rien || aucun code actif (LAUNCH retiré, `Codes.luau:4`) donc seul « Invalid code. » reste, vu par remote ; `CodeBox` existe (lu par MCP) ; compte à rebours : T-708/T-092

```
- T-076 | Ironix, téléphone | Code cadeau (L-168, a162 ; LAUNCH retiré par a511, L-492), une fois `CodeBox` livré par Clément : saisis LAUNCH puis un code quelconque, au clavier puis sur un vrai téléphone → « Invalid code. » ; le compte à rebours de la MAJ se lit bien. Vu par Claude : refus et compte à rebours justes par les remotes (banc a162). Vu par Claude (Play du lot 1) : LAUNCH puis un code quelconque → « Invalid code. » par le remote. Restent la saisie dans `CodeBox` et le téléphone.
```

## T-444

Raison et preuve (tri) : rien || cap 2 h puis Offline Time à 4 niveaux (L-801, T-764 passé le 14/12) ; Guards/Door Guard éteints (`Bodyguards`, `DoorGuard`) ; banc a515

```
- T-444 | Clément ou Cantin, jeu DEV ou TEST | Hors ligne à 2 h et défenses retirées (L-488, a515) : pars plus de 3 h avec des objets exposés ; au retour, tu touches la moitié de 2 h de revenus (3 h avec les deux nœuds Offline Time). Les tuiles Guards et Door Guard sont en « Soon ». Vu par Claude : banc a515 (plafond, taux, migration des profils DEV et TEST). Vu par Claude (Play du lot 1) : retour simulé de 4 h → 2 h comptées × 0,5, montant juste ; Guards en « Soon » ; Door Guard reste « LOCKED » tant que sa tuile n'est pas atteinte.
```

## T-134

Raison et preuve (tri) : HUD v3 de nov. ; RebirthButton = renaissance en Réserve (RebirthBT false/false) ; reste couvert par T-572 || Features.luau:919,924 ; Réserve §1

```
- T-134 | Ironix, PC et téléphone | HUD v3 (L-202, L-208 point 1, a205) : regarde la rangée du haut à côté des boutons de Roblox → centrée dans la barre, à 8 px du dernier bouton ; plus de bouton « More » ; `RebirthButton` n'apparaît qu'après une renaissance. Vu par Claude le 2026-11-16 : sur PC, bord gauche à `TopbarInset.Min.X + 8` et centre au milieu de la barre (après correction, 6407e8a), RebirthButton et cadenas bons ; reste pour toi : le rendu et le téléphone.
```

## T-262

Raison et preuve (tri) : Survol par le haut corrigé le 11/12 (6e606c00) ; test identique = T-739 (plus récent) || git 6e606c00 ; T-739

```
- T-262 | Cantin ou Clément, PC | Survol quand la souris arrive **par le haut** (Motion, a290), avec une vraie souris. Entre sur un bouton par le haut (Buy d'une boutique, ou la croix de fermeture), puis bouge un peu dessus : le survol doit rester allumé. Vu par Claude avec la souris MCP : il s'allume puis s'éteint au mouvement suivant. Par le côté, il reste allumé. Cause probable : à l'entrée, `Motion.luau` lit la position d'avant de la souris (`watchHover`, puis `learn` qui garde un mauvais décalage de la barre du haut). Dis si tu le vois aussi : Ironix corrigera.
```

## T-746

Raison et preuve (tri) : Limites 5/jour, 25 s, 10 car. prouvées par le banc feedback-banc ; envoi réel = T-832/T-836 ; refus par message = banc || Config/Feedback.luau:22-27 ; tools/ironix/bancs/feedback-banc/tests.luau:182

```
- T-746 | Cantin, DEV | Boîte aux lettres (12/12 : 5 par jour, 25 s) : envoyer un message de 10 caractères ou plus : « Thanks! » ; renvoyer avant 25 s : « Please wait a few seconds… » ; après 25 s : accepté ; 6e message du jour : refusé ; taper /feedback : les messages apparaissent.
```

## T-025

Raison et preuve (tri) : Doublon plus récent et plus précis : T-649, T-735, T-736, T-748 || ces tests

```
- T-025 | Ironix, à deux | Vol entre joueurs (ancienne L-104) : vol d'un objet dans la boutique de l'autre, porte et rideau de la boutique, batte. Pas joué par Claude (14/11) : il faut deux vrais joueurs.
```

## T-036

Raison et preuve (tri) : Vol d'un objet exposé couvert par T-649, T-735 ; invite et étiquettes vues par Claude le 19/11 || T-649, T-735

```
- T-036 | Ironix, à deux | Vol d'un objet exposé (L-141) : un autre joueur vole un objet exposé de ta boutique → l'invite apparaît au bon endroit. Vu par Claude le 2026-11-19 : objets des rayons 1 à 3 tournés vers l'allée, étiquette lisible, plaque de gain devant, `DisplayUpgradePoint` présent.
```

## T-079

Raison et preuve (tri) : Frapper un porteur : T-735 (voleur frappé par tous, objet tombe 15 s) || T-735

```
- T-079 | Ironix, à deux | Coup de batte sur un porteur d'objet (L-170, a158) : le 2e joueur porte un objet volé, tu le frappes à la batte → « You got hit! Your item fell to the ground. » chez lui, l'objet tombe ; tu le ramasses → le vigile du magasin te poursuit. Vu par Claude seul (15/11) : chute simulée par le serveur, le vigile change de cible à la reprise.
```

## T-228

Raison et preuve (tri) : Doublon exact de T-355 (3e joueur voit « stole a Légendaire ») || T-355

```
- T-228 | Ironix, à trois, PC | Vol annoncé (L-240 point 3, a254) : un joueur vole un objet Légendaire ou plus chez un autre → le 3e joueur voit l'annonce, le voleur non.
```

## T-398

Raison et preuve (tri) : Doublon : T-435 (batte couloir), T-735, T-763 || ces tests

```
- T-398 | Clément et Cantin, à deux, jeu DEV | Frapper un autre joueur (L-458) : frappe l'autre dans sa boutique, puis dans la rue → le coup touche ; dans la zone safe, rien. Pas encore vu par Claude : il faut le correctif.
```

## T-446

Raison et preuve (tri) : Reprise d'objet par un 2e joueur = T-735 ; ragdoll = T-595, T-457 || T-735

```
- T-446 | Clément et un 2e joueur, PC, jeu DEV | Vigiles (L-426, a518) : pris dehors, tu pars en ragdoll, l'objet reste au sol, le vigile rentre ; un 2e joueur peut reprendre l'objet. L-501 est répondu et codé (ragdoll seul : voir T-457). Vu par Cantin (28/11) : taille ×1,5 et ronde OK. Vu par Claude (Play du lot 3) : ragdoll de 23 à 27 studs dehors, relevé à 2 s, objet au sol, vigile rentré. Reste : la reprise de l'objet par un 2e joueur. a600 (02/12) : la reprise de l'objet par un 2e joueur compte aussi pendant le vol de la projection (l'objet tombe au point de capture).
```

## T-499

Raison et preuve (tri) : PV zone 6 et « meilleure aura » périmés (auras retirées, paliers L-820) || Features AurasRemoved ; Zones.luau:18

```
- T-499 | Cantin et un 2e joueur, PC, jeu DEV | Vitrine de la zone 6 à 101 694 915 PV (V0 de Cantin, `LastZoneBreakTime` 6) : seul, même avec la potion de force, la vitrine ne tombe pas dans le chrono ; à deux, avec la meilleure arme et la meilleure aura de la zone 6, elle tombe avec environ 2 s de marge. Vu par les bancs (a226) : seul 14,3 s, potion 8,3 s, à deux 5,8 s pour 8 s de chrono, à 5 coups/s.
```

## T-592

Raison et preuve (tri) : Auras retirées ; trails = T-642 || Features.luau:1688 ; T-642

```
- T-592 | Cantin et un 2e joueur, PC, jeu DEV | Auras et trails construits chez chaque joueur (`ClientCosmeticsDev`, audit L-566) : (1) A et B équipent chacun une aura et un trail → chacun voit ceux de l'autre, identiques à avant ; (2) B s'éloigne à plus de 220 studs puis revient → ses effets disparaissent puis reviennent ; (3) B change d'aura, meurt, réapparaît puis quitte la partie → aucun effet ne reste, rien en double ; (4) pendant une cinématique (ouverture d'un colis), si l'autre joueur arrive tout près, dis si son aura gêne. Vérifié par Claude : banc clientfx (40 vérifications : même forme que le relevé du serveur, distance, changement, mort, streaming, départ, effets coupés), bancs a19, a37, a226, a541 verts, typecheck nouveau 0 et ancien 25 ; rien vu en Play.
```

## T-220

Raison et preuve (tri) : `UI_AuraShop` n'existe plus (`AurasRemoved` true) ; boutique d'armes couverte par T-553 et T-539 || Features.luau:1688 ; liaison T-553

```
- T-220 | Clément, PC | Boutiques d'armes et d'auras (L-260 a et b), après tes réglages : ouvre `UI_WeaponShop` puis `UI_AuraShop` → le texte des boutons Equip se lit, et les fenêtres sont assez grandes. Vu par Claude le 2026-11-18 : avec `Fill` sous le texte, les boutons Equip reviennent ; les deux écrans s'ouvrent à leur taille de StarterGui (556 × 330 px).
```

## T-197

Raison et preuve (tri) : HUD téléphone refait (rails tactiles de Clément) : T-572 || T-572

```
- T-197 | Ironix, téléphone | HUD (L-233, a230) : sur un vrai téléphone (iPhone SE compris), `NightCountdown` à sa place téléphone et les 4 pastilles du `BottomRow` sans chevauchement. Vu par Claude le 2026-11-17 : textes « +30% », « +10% », « x4 » avec minuteur et « x2 » justes, `GetBonuses()` d'accord. Pour un humain (vrai téléphone).
```

## T-361

Raison et preuve (tri) : Aucun serveur privé ouvert ; banc a485 couvre ; à rouvrir quand ils le seront (Réserve ou post-lancement) || Features.luau:1094

```
- T-361 | Ironix, PROD | Serveurs privés hors des classements de la semaine (a485, `Features.WeeklyNoPrivate`) : quand les serveurs privés seront ouverts, avec l'interrupteur allumé en PROD, voler sur un vrai serveur privé ne fait pas monter les classements de la semaine ; sur un serveur public, si. Claude a vérifié : banc a485, partie « hebdo » (serveur privé simulé).
```

## T-364

Raison et preuve (tri) : Doublon de T-328 (badges) ; Reborn sans objet (RebirthBT false/false) || Features.luau:919,924

```
- T-364 | Ironix, jeu DEV publié | Badges des 4 derniers Ids (a488, `Config/Badges`) : dans le vrai jeu DEV (pas Studio), avec un profil qui a un objet Secret, la zone 6 et 1M/s, les badges Secret Finder, End of the Street et Millionaire Shop sont donnés (Reborn seulement quand la renaissance sera rallumée, `RebirthBT`). Claude a vérifié en Play (fusion105) : les 9 Ids ont les bons noms et sont tous allumés (`a488-verif-badges.luau`) ; mais Studio répond « refusé par Roblox » à la remise des 4 nouveaux, alors que les 4 anciens sont « déjà possédés » (sans doute une limite de Studio ou un badge trop neuf). **Mise à jour 08/12** : la renaissance est allumée au DEV depuis `RebirthBTDev` (06/12) : le badge Reborn est aussi attendu.
```

## T-457

Raison et preuve (tri) : Ragdoll de capture rejoué en T-595 (portées divisées par 2 le 06/12) ; CatchThrowV2 true en PROD dès le 11/12 || ligne T-457 (mise à jour 08/12) ; Features.luau:1220

```
- T-457 | Clément, PC, jeu DEV | Capture de jour, ragdoll seul (L-501), après le code : fais-toi attraper de jour par un vigile → seul le ragdoll se joue, sans `Knockdown` ni plan large de capture ; à la fin, le perso se relève (`GetUp`). Code poussé (dbf60659). a600 (02/12, premier aperçu, CatchThrowV2Dev allumé en DEV) : la projection suit la vitesse réelle du vigile au choc. Repères en terrain dégagé (zone 1, vigile de 26,8 studs/s) : vigile qui marche (8 studs/s et moins) ≈ 9 studs en l'air, poursuite ordinaire ≈ 18, charge rapide (35 studs/s et plus) ≈ 27,5, toujours 0,5 s en l'air ; le torse bascule dès le choc ; avec une aura, le corps se couche au sol. Pour Cantin : filme du point de vue du joueur un contact lent puis une charge rapide, au même endroit et avec la même aura ; note les trois lignes `[CatchThrowV2]` de la sortie du serveur (vitesse du vigile au choc, premier contact avec le sol à ±1 stud, distance finale). Puis un passage près d'un mur : le corps s'arrête avant, sans y entrer. À surveiller : si presque toutes les captures partent au plus loin, il faudra monter les repères (Config/Guards.CatchRagdoll.V2). Le relevé, les articulations, la batte et la vitre attendent ce verdict. **03/12, verdict de Cantin sur le 1er aperçu : « pas du tout assez puissant ».** V1 poussée (Config/Guards.CatchRagdoll.V2) : 0,7 s en l'air au lieu de 0,5 (sommet à environ 12 studs au lieu de 6) ; vigile qui marche ≈ 21 studs en l'air, poursuite ordinaire ≈ 35, charge rapide ≈ 52,5, puis la glissade. À rejouer comme ci-dessus ; si c'est encore trop faible, colle les trois lignes `[CatchThrowV2]` : si « après les murs » est bien plus bas que « projection », c'est un mur ou la marquise qui coupe le vol, pas la puissance. **03/12, V2 (demande de Cantin, remplace la V1)** : (1) la projection part dans le sens où tu courais juste avant la capture (vitesse réelle de ta racine) ; à moins de 4 studs/s, dans le sens d'arrivée du vigile ; la puissance suit toujours la vitesse du vigile au choc ; (2) trajectoire basse et longue : 0,3 s de vol, sommet ≈ 2,2 studs, portées ≈ 9 studs (vigile lent), ≈ 18 (choc ordinaire), ≈ 27 (charge rapide), réglées en studs : baisser la hauteur garde la portée. Une 4e ligne `[CatchThrowV2]` donne la direction prise (élan du porteur, arrivée du vigile ou repli), ta vitesse et le sommet. À regarder : en courant tout droit, plus jamais renvoyé en arrière ; et la glissade après l'atterrissage (vitesse au sol de 60 à 90 studs/s), que montre la « distance finale ». **03/12, ×5 (Cantin : « environ 5 fois plus fort, surtout en horizontal »)** : portées 45, 90 et 135 studs en l'air (vitesse horizontale 150 à 450 studs/s), même hauteur (0,3 s, sommet ≈ 2,2 studs). À regarder : la glissade, et un passage près d'un mur (le vol est raccourci pour s'arrêter avant). **05/12, joué par Claude en Play dans Studio DEV (version ×5, mesures du serveur, rendu non jugé)** : (1) en courant tout droit à 20 studs/s, la projection part dans le sens de la course (« élan du porteur ») : plus de renvoi en arrière ; vigile à 24 studs/s au choc (rapport 0,90), sol touché à 83,5 studs (attendu ≈ 83,6) ; (2) contre la façade de la Superette, le vol est coupé à 0 (« 0.0 après les murs ») et le corps s'arrête à 0,6 stud devant le mur, sans y entrer ; (3) joueur immobile : capture « coincé », vigile à 0 studs/s au choc, sol touché à 45,2 studs (plancher). **Problème : la glissade.** Rien ne la freine (physique seule) : distance finale 194,9 studs pour 45 en l'air, et 458,8 studs pour 83,5 en l'air ; capturé en zone 1 (x = 104), le perso finit en zone 5 (x = 562), à travers les portes des zones 2 à 5. Freinage à décider par Cantin avant de rejouer. Reste pour un humain : la sensation à l'écran, avec une aura, et le relevé (`GetUp`). **05/12, Cantin : « on laisse comme ça », glissade gardée ; le ragdoll dure jusqu'au bout.** Avant, le relevé tombait toujours 2 s après le choc, en pleine glissade (les 459 studs ci-dessus étaient la place à 2 s). Maintenant (V2 seulement) : relevé quand le corps va à moins de 3 studs/s, jamais avant 2 s ni après 8 s (`Config/Guards.CatchRagdoll.V2.StillSpeed` et `MaxTime`). À regarder en rejouant : le perso glisse jusqu'à s'arrêter, puis se relève (`GetUp`) ; la « distance finale » sera plus longue qu'avant. **Mise à jour 08/12** : depuis le 06/12 (T-595) les portées citées (45, 90 et 135 studs) sont divisées par 2 et le ragdoll est 2 fois moins fort. Colonne Qui gardée « Clément », mais Cantin juge (demande du 02/12).
```

## T-411

Raison et preuve (tri) : Ouvriers du chantier : aucun code ne les joue (0 résultat de `NPC_Worker` ou `Workers` dans src), et la vitre revient seule après 10 s sans rideau || `grep` src ; T-856 ; L-471 (« rangés » seulement)

```
- T-411 | Clément, PC, jeu DEV | Ouvriers du chantier (L-471) : regarde les ouvriers pendant la réparation → chacun tape au marteau, visse ou porte la planche sur l'épaule, puis s'essuie le front ; l'outil est dans la main, dans le bon sens ; les coudes plient normalement ; les pieds ne glissent pas quand il porte la planche. Vu par Claude en Edit (v1364) : chargement, propriétaire (groupe), priorités, boucles et marqueurs des 6 animations.
```

## T-421

Raison et preuve (tri) : Inventaire (L-418) : fusionné dans T-346 qui reprend Hold, Sell, Confirm ; potions retirées (Réserve) || Ligne T-346 ; Features.luau:2315

```
- T-421 | Clément, PC et téléphone, jeu DEV | Inventaire (L-418) : ouvre l'inventaire → onglets en colonne à gauche, croix et Equip Best à la taille des boutons du HUD, rien ne déborde ; un clic sur une carte place l'objet ; Hold met l'objet en main (pastille IN HAND) ; Sell ouvre la confirmation et NO la ferme ; les potions ont leurs cartes. Dis si Hold et Sell (40 px au téléphone) se touchent bien. Vu par Claude en Edit : mesures à 1920 × 1080 (onglets 224 × 70, 7 cartes par ligne) et à 844 × 390 (onglets 147 × 46, croix 44 × 44, 5 cartes par ligne).
```

## T-198

Raison et preuve (tri) : fusion dans T-375 || `BB_HeldIncome` = objet porté lisible ; T-375 juge déjà l'objet en main ; valeur $/s vue par Claude le 17/11

```
- T-198 | Clément ou Ironix, PC | `BB_HeldIncome` (L-233, a230) : prends un petit objet puis un gros → le revenu (« $…/s ») au-dessus de l'objet en main reste lisible et à bonne hauteur. Vu par Claude le 2026-11-17 : « $1.7/s », comme `GetState()`. Pour un humain (rendu).
```

## T-278

Raison et preuve (tri) : fusion dans T-515 || Même billboard `BB_ShopInfo` (T-515 le regarde sur les 6 boutiques) ; icône du meilleur objet vue en Play par Claude

```
- T-278 | Clément, PC | Icône du meilleur objet (L-296, fusion96-97, a316). `BB_ShopInfo` d'une boutique montre l'icône du meilleur objet exposé ; retire tous les objets exposés : l'icône et `BestItem` disparaissent. Déjà vérifié par Claude au Play : icône du meilleur objet chez le bot ; objets posés sur le marbre des socles (y 2,75).
```

## T-321

Raison et preuve (tri) : fusion dans T-418 || Boucles v3 (9/9 jouent) ; T-418 (boucles v2, 88 IDs) juge les mêmes vitesse/saccades

```
- T-321 | Clément, PC, jeu DEV | Boucles des objets v3 (L-327, L-339, fusion100, a429). Regarde tes objets exposés, puis un objet porté en main : chacun joue sa `Boucle`. Dis si les boucles te vont (vitesse, saccades). Déjà vérifié par Claude : catalogue v3 actif en DEV (profil renommé au chargement) ; plus aucun modèle « pas au catalogue » ; 9 objets exposés sur 9 jouent leur boucle de près, aucun au-delà de 100 studs. Pas vu : un objet porté.
```

## T-370

Raison et preuve (tri) : fusion dans T-375 || Bug d'échelle des 37 objets corrigé (a491, fusion107) et bancé ; tailles minimum = T-314 / T-375

```
- T-370 | Clément ou Ironix, en Play | Trophées plus gros (L-429) : avec `GiveItem`, donne un objet du lot Meshy (`Z1_GlaceArcEnCiel`) puis un objet à l'échelle 1 (`Z1_BoissonSigma`), au même poids de 10 kg, et pose-les sur deux présentoirs voisins : ils ont la même hauteur, au moins celle du perso. Ouvre un colis Common : il fait au moins 0,6 fois le perso. Déjà vérifié par Claude en Edit : les hauteurs d'aujourd'hui et le bug d'échelle, sans le code corrigé. **fusion107 (2026-11-26)** : le bug d'échelle des 37 objets du lot Meshy (`GetScale` = 3,57) est corrigé dans le code (a491) ; Clément n'a rien à refaire. Claude a vérifié : au banc a491, le calcul (5 studs pour les deux objets à 10 kg, colis à 3 studs) ; au Play f107b, 7 Communs de 10 kg à 5,00 studs sur leur présentoir, un Rare de 10 kg à 5,60, et le colis de l'ouverture à 2,95 studs. Pas joué : `GiveItem` (glace et boisson côte à côte, Mythique de 10 kg, objet plat), et `BiggerTrophiesDev` coupé. Il reste aussi le ressenti en jeu.
```

## T-400

Raison et preuve (tri) : fusion dans T-399 || Mêmes effets du tapis Gold en course ; la roue Cardboard « quand livré » : à ne tester que si livrée

```
- T-400 | Clément, PC, jeu DEV | Effets et mouvements des tapis (L-460) : cours sur le tapis Gold → des pièces d'or sautent derrière toi à chaque « +X » et tournent ; arrête-toi : tout s'éteint sauf les étincelles des torches et les plumes. Sur le tapis Cardboard (quand il est livré) → la roue de hamster ne tourne que quand tu cours. Pas encore vu par Claude : il faut le code.
```

## T-424

Raison et preuve (tri) : fusion dans T-363 || Même socle BEST ITEM (revenu vert + « 1 IN N ») ; T-363 le regarde

```
- T-424 | Clément, PC, jeu DEV | Socle devant la boutique (L-389) : regarde le socle → il affiche « BEST ITEM », le revenu en vert et « 1 IN N ». Le billboard ne sort pas dans une capture en Edit : pas vu par Claude.
```

## T-468

Raison et preuve (tri) : fusion dans T-463 || Même Play : « +$X/s » de la pose (GainPop livré v1505, mesuré aux 5 tailles)

```
- T-468 | Clément, téléphone, jeu DEV | « +$X/s » de la pose (L-497) : en posant un objet sur un présentoir, le « +$X/s » au-dessus se lit sans effort.
```

## T-504

Raison et preuve (tri) : fusion dans T-399 || Même panneau d'amélioration du tapis Gold ; T-399 le juge

```
- T-504 | Clément, PC, jeu DEV | Panneau d'amélioration du tapis Gold (bug de Cantin du 28/11, voir L-520) : monte ton tapis aux niveaux affichés 4 et 5 (palier Gold) → le panneau d'amélioration te fait face comme aux autres paliers.
```

## T-307

Raison et preuve (tri) : fusion dans T-325 || « à juger avec T-325 » : même contour bleu nuit ; plus de `SelectionBox` dans `Assets/Boxes`

```
- T-307 | Clément, seul | Contour des colis sans arêtes (L-344) : en Play, entre dans la Superette → les colis des rayons proches ont un contour bleu nuit qui suit leur forme, sans les arêtes de boîte qu'on voyait à travers. Vu par Claude (24/11, en Edit seulement) : plus aucune `SelectionBox` dans `Assets/Boxes`, `OutlineHighlight` en `#040435`, aucun script ; pas joué, il faut ton accord pour un Play. Joué par Claude le 2026-11-25 (fusion101) : dans le jeu DEV, les colis prennent maintenant le contour de L-305 (aucun ancien `OutlineHighlight`). À juger avec T-325.
```

## T-671

Raison et preuve (tri) : Réserve §1 Défense || `GlassHealthBar` = false/false (Features.luau:1938-1940) ; barre de PV de la vitre rangée dans la Réserve

```
- T-671 | Clément, Studio DEV, après L-712 | Barre de PV des boutiques des joueurs : frappe la vitre d'une boutique de joueur (2e joueur, ou Clients and Servers à 2) → la barre de PV apparaît au-dessus de la vitrine, plus au milieu ; lisible de près et de loin, sans chevaucher `BB_ShopInfo` ni l'enseigne.
```


## Retirés après les vérifications du chef (15/12 au soir, Studio DEV, lecture et Play, rien modifié dans la place)

- Ligne d'origine : - T-554 | Cantin, PC, jeu DEV | Zone 6 à « Strength 4M » : le panneau devant la Banque et la Salle des coffres, l'étiquette au-dessus de la vitrine et la bannière d'arrivée en zone 6 écrivent « Strength 4M », sans « ×2 players » ; la couleur reste verte seulement à 4M de dégâts ; les PV de la vitrine n'ont pas bougé.
  - Preuve :  PASSÉ (code) | En Edit, `AdvicePanel.strengthText(Zones[6])` = « Strength 4M » (AdvisedDamage 2M × LastZoneTeamSize 2), sans « ×2 players » ; zones 1 à 5 : Strength 1 / 2 / 300 / 10K / 320K. WindowHP zone 6 = 101 694 915 (inchangé, Balance). Couleur comparée à 4M (`teamSize`). Le panneau, l'étiquette et la bannière passent tous par `strengthText`. Reste le coup d'œil de 1 min de Cantin ; la bannière d'arrivée en zone 6 ne s'affichera pas tant que les ZoneGate manquent. 
- Ligne d'origine : - T-281 | Ironix, seul | À revoir au prochain Play (relevés du Play du hub, fusion95) : le coût total de l'agrandissement de la boutique dépasse de 1 000 $ la somme des prix de `Config/ShopGrowth` ; le HUD se cache à l'annonce de la nuit ; la fenêtre de vente de l'écran Display se ferme-t-elle quand on ouvre un autre écran ; le bot paraît être à 20 studs au moment de son coup. **Joué par Claude le 2026-11-24 (testeur 1, profil DEV non neuf, PC)** : le HUD reste visible à l'annonce de la nuit (bon) ; le bot frappe à environ 6 studs côté serveur ; la fenêtre de vente de l'écran Display : pas finie (aucun autre écran ne s'ouvre depuis le HUD pendant Display) ; le coût total de l'agrandissement : pas vérifié (il faut un achat).
  - Preuve :  PASSÉ (code) | Le coût prélevé est `ShopFloor.StandCost` = `FLOOR.Cost` puis `FLOOR.Costs[n]` (`ShopFloor.luau:128-138`), qui sont exactement `ECO.Floor2Cost` et `Floor2Costs` : pas d'écart de 1 000 $. Mesuré en Play : étage 3 700 000 $, 1re place 6 200 000 $ (au revenu près). Fenêtre de vente d'UI_Displayed : `Motion.SetCloser` → `closePanel` → `Close()` → `hideConfirm()` (DisplayedController 805-875), donc elle se ferme quand un autre menu du groupe s'ouvre. Bot retiré ; HUD de nuit déjà vu le 24/11. 
- Ligne d'origine : - T-319 | Ironix, seul, jeu DEV avec la boutique Robux allumée | Places bonus de l'étage (L-321, fusion100, a427). Avec le gamepass « ExtraStands » (`MonetizationTest`), les 4 places bonus 21 à 24 de l'étage apparaissent-elles en moins d'1 s ? Pas joué par Claude : `Features.RobuxShop` est éteint, et le test a répondu « boutique coupée ».
  - Preuve :  PASSÉ | Play : SetRayons 2 (niveau 4), puis achat de l'étage par `BuyItem DisplaySlots` : `Floor_2` posé, DisplayStand_21 à _24 visibles (12/12 pièces chacun) **0,10 s** après l'achat, 31 et 32 cachés, message « 2nd floor built! ». Le compte possède déjà le pass ExtraStands (vrai pass Roblox) : le don par `MonetizationTest` n'a pas été rejoué à part. 
- Ligne d'origine : - T-160 | Ironix, seul | Sans `Banner.Unused` (L-175, a227) : quand Clément l'aura retiré → l'alerte s'affiche encore et le ContractChecker ne donne que 3 lignes orange. Pas joué par Claude le 2026-11-17 (le temps du Play était épuisé) ; vérifié au banc a227.
  - Preuve :  PASSÉ | Edit : aucun `Unused` sous `StarterGui.UI_TheftAlert` (les seuls `Banner.Unused` restants sont dans `MapBackups`). En Play, le ContractChecker ne donne sur UI_TheftAlert que 2 lignes orange facultatives (ItemName, ItemIcon), aucune sur `Unused`. src : 0 référence. 
- Ligne d'origine : - T-659 | Cantin, Studio DEV (Play Solo), PC puis téléphone | Index (L-695) : la zone 2 s'appelle « PIRATE PORT » et la zone 3 « CHRISTMAS VILLAGE », dans la liste comme dans la barre au-dessus de la progression ; plus aucun « LONDON », « TOKYO », « TOYS » ni « ELECTRONICS » ; rien d'autre n'a bougé. Déjà vérifié par Claude en Edit (sans Play) : 6 textes changés, le reste identique, rien ne déborde.
  - Preuve :  PASSÉ | Edit et Play : UI_Index_v3 et UI_Index_F2R n'ont aucun texte LONDON, TOKYO, TOYS ni ELECTRONICS. Zone 2 = « PIRATE PORT » et zone 3 = « CHRISTMAS VILLAGE » (ZoneName et ZoneTitle de la v3, Zone2Tab de la F2R) ; le code écrit `upper(Theme)` (aucune zone n'a de City). Remarque hors test : dans la v3, les zones 4 à 6 s'appellent encore LOS ANGELES, PARIS, NEW YORK (dans Config : Prehistoric Valley, Space Station, Ancient Greece) ; la F2R passe avant la v3 en DEV. 
- Ligne d'origine : - T-336 | Clément, seul, PC, jeu DEV | Icônes des objets v3 (L-388). Ouvre l'index : les objets v3 montrent leur icône (plus de carré vide ni d'ancienne icône v2). Vole un objet v3 : son icône est dans la hotbar et sur la carte de l'objet. Déjà vérifié par Claude en Edit : 82 Decals `ICON_` créés, 82 images chargées, modération approuvée, ContractChecker sans ligne sur ces icônes. Pas vu : l'UI en Play.
  - Preuve :  PASSÉ | Edit : les 143 objets de `Config/Items` ont chacun leur Decal `ICON_<Id>` dans `Assets/Icons` (304 ICON_ en tout). Les 143 images se chargent en 512 × 512 (`CreateEditableImageAsync`). Z3_AppareilPhotoInstantane était en Failure au premier préchargement, mais l'image se charge. Le rendu dans l'Index passe par T-871. 
- Ligne d'origine : - T-703 | Clément | Jeu DEV, PC : ouvrir l'Index sur la zone 2. Les 12 objets pirates ont leur image, lisible et pas coupée, avec le même contour que ceux de la zone 1 (L-750).
  - Preuve :  PASSÉ | Les 12 icônes pirates (ChapeauDePirate … Kraken) existent, se chargent en 512 × 512, avec un contour sombre comme la zone 1 (94 à 100 % des pixels de bord sombres ; zone 1 : 75 à 80 %), aucune ne touche le bord (marge 15 à 17 px). Remarque à Clément : plusieurs sont collées en haut (Chapeau y 31-343, Boussole, Bateau en bouteille, Cœur maudit), avec un grand vide en bas. Le rendu dans la liste passe par T-871. 
- Ligne d'origine : - T-558 | Clément, PC, jeu DEV | Fourgon sans annonce (L-598) : attends l'annonce du fourgon blindé → plus de fenêtre « HEIST OF THE CENTURY » dans la bannière d'événement ; un événement live ou une chance du serveur s'y montre toujours. Code poussé (eac7b551) : rallumer ArmoredVanBanner (ou ArmoredVanBannerDev) remet l'ancienne annonce sans republier.
  - Preuve :  PASSÉ (code) ; Play impossible | `ArmoredVanBanner = false` et `ArmoredVanBannerDev = false` (Features 406-407) → `vanBannerOn` faux → `VAN = nil` dans EventBannerController : plus de « HEIST OF THE CENTURY » dans la bannière ; les autres événements restent (LiveEvent et chance du serveur vus dans les pastilles). Le fourgon ne se lance pas dans la place (ZoneGate) pour le voir en vrai. 
- Ligne d'origine : - T-302 | Clément, en Play | Fond de l'étage de la boutique. Claude a retiré en Edit l'attribut `HideFromStage = 2` de `PLOT_Shop/Floor_2/Frame_Etage/Back_L1` (venu par copie du fond du rez-de-chaussée) ; `grande_boutique_v1.luau` ne le recopie plus. En Play, boutique au niveau 2 avec l'étage acheté : le fond de l'étage (vitre, socle, corniche, colonnes du fond) se voit et bloque le passage. Pas vu en Play par Claude.
  - Preuve :  PASSÉ | Edit : `PLOT_Shop/Floor_2/Frame_Etage/Back_L1` (Model) n'a pas `HideFromStage`, ni lui ni ses enfants. Plinth_B, Cornice_B, Column_BR et Column_BL ont CanCollide vrai ; Pane_B (vitre) a CanCollide faux comme toutes les vitres. Le passage est bloqué par `PlotBarrier.Barrier_B1` (invisible, y 0,35 à 36,55, z 7,8). En Play, l'étage posé avait son fond visible. 
- Ligne d'origine : - T-795 | Cantin, DEV (`FallSafetyNet`) | Filet de chute (L-828) : tomber d'un trou de la map, ou se téléporter sous y = -35 avec `AntiCheatStrict` → remis au dernier point au sol, vivant, ligne « chute de » dans le journal serveur ; ne jamais se déclencher en zone 2 (eau, quais), dans un camion, à l'étage d'une boutique, ni pendant le tuto. Vérifié auto : banc l828 (17 contrôles allumé, 12 coupé, mutation rouge), lancement 6 SUCCES. V0 à confirmer : `FallMinY = -10` et marge 20 (seuil -30), non mesurés dans Studio ; si un lieu voulu est plus bas, baisser `FallMinY` dans `Config/AntiCheat`. |
  - Preuve :  PASSÉ | Play : `AntiCheatStrict = true`, puis téléport à (-174, -40, 40) → aussitôt (-174, 3, 40), vivant (100 PV), même personnage. Log : « chute de IRONIX01 en (-174, -40, 40) : remis au dernier point au sol (-174, 3, 40) ». Seuil −30 : aucune pièce de jeu avec CanCollide n'a son dessus sous −10 dans `Map`, sauf les lattes du NightWall enfoncées. Les 2 min de Cantin (zone 2, camion, étage, tuto) restent si on les veut. 
- Ligne d'origine : - T-846 | Cantin, DEV (`FortuneVaultLootMix` ; Cantin 14/12) | Fortune Vault : la casser (ou commande admin FortuneOpen) et ouvrir les 6 caisses → 2 Secrets, 2 Légendaires, 2 Épiques, chaque objet de la rareté de sa caisse, pas de « ×N LUCK », ouverture courte (0,6 s) ; refaire avec un boost de luck actif : même résultat. Déjà vérifié au banc fvloot (480 caisses simulées, chance ×1 et ×30). |
  - Preuve :  PASSÉ | Play, `FortuneTest` true puis Open, deux fois : « 6 colis à rareté fixe (caisses Epic, Epic, Legendary, Legendary, Secret, Secret) », dans un ordre différent à chaque fois. Ouverts avec la chance du serveur ×8 active : caisse Epic → objet Epic (Z5_SoucoupeVolante) ; caisse Secret → objet Secret (Secret_ToilettesEnOr) ; « sortie dans 0.6 s » ; côté client, aucun texte « LUCK » ni RevealPick. Objets pas ramassés : rien dans le profil. 
- Ligne d'origine : - T-849 | Cantin, DEV (`LockPlusFive` ; Clément 14/12) | Arbre : acheter Lock niveau 1 puis 2 → tuile « +5s » puis « +10s », verrou de 35 puis 40 s (au lieu de 45 et 60). Déjà vérifié au banc lockplus5. |
  - Preuve :  PASSÉ | Play : BuySkill GlassThickness puis Curtain ×2 → « Lock upgraded: 35s! » puis « Lock upgraded: 40s! » ; Config/SkillTree.Bonus de Curtain : « +5s » et « +10s » (le texte d'Info.Gain) ; tuile : Gain « 40s », « Lv 2/4 ». LockShop : « Shop locked for 80s! » (40 s × 2, Long Lock du pass FastOpen du compte). Remis : `SkillTest reset` et 1 806 100 $ rendus. 

## Fusions (15/12 tard)

- Ligne d'origine : - T-373 | Clément ou Cantin, jeu DEV | $/s de l'ouverture et $/s sans décimales (L-435, a493) : ouvre 3 colis, dont un objet muté et lourd, et note le « +$X/s » de l'écran d'ouverture. Range l'objet, expose-le et compare avec le $/s sous l'objet dans la boutique : c'est le même chiffre, sans décimales. Le total du HUD est entier aussi. Claude a vérifié : au banc a493 ; au Play f107b, le revenu envoyé par le serveur est entier sur 4 ouvertures (1, 8, 6, 3), égal au $/s de l'objet exposé et à `BB_Item.Income`, et le total du HUD est entier (3 606). Pas lu : le texte de `BB_Reveal` pendant la scène.
  - Reporté : T-384 : sans décimales, total du HUD entier
- Ligne d'origine : - T-377 | Claude ou Cantin, jeu DEV | $/s juste sur la carte « ITEM SECURED! » (a502) : ramène en zone safe un objet muté ou lourd sorti d'un colis, puis un objet volé à un joueur ; la carte affiche le même $/s que l'objet une fois exposé (le serveur l'envoie dans ItemSecured). Claude a vérifié au banc a502 (39 contrôles : revenu du serveur, mutation et poids compris, côté colis et côté vol ; repli si absent) ; pas encore joué en Play.
  - Reporté : T-384 : carte ITEM SECURED (objet de colis puis objet volé, même $/s)
- Ligne d'origine : - T-383 | Clément, PC, jeu DEV | Contours seulement dans le hub (L-443) : entre dans ta boutique → plus de contour noir sur ta vitre, ni sur les stands et les shops du hub. Ressors dans le hub → les contours des stands reviennent ; ta propre vitre n'en a jamais. Pas encore vu par Claude : il faut le code.
  - Reporté : T-325 : ta vitre jamais contourée
- Ligne d'origine : - T-516 | Clément, PC, jeu DEV | Contours noirs revenus (L-557, L-558), après la republication du DEV par Cantin : dans le hub et dans une zone, les contours sombres « façon BD » sont de nouveau autour des personnages, des objets exposés et des vigiles ; rien ne scintille sur les murs du hub ni dans la rue de New York. Vu par Claude en Edit : 0 Highlight allumé dans le Workspace (240 avant), z-fighting de la map 8 479 → 4 858 paires ; reste le rendu en jeu.
  - Reporté : T-456 : plus de scintillement sur les murs du hub et la rue de New York (contours déjà couverts par T-325, mise à jour 08/12)
- Ligne d'origine : - T-312 | Clément, téléphone | Phrase des compétences (L-348, L-332, fusion100, a431) : ouvre l'arbre de compétences sur téléphone (Test > Device) et clique Guards, puis Cameras → sous le nom, une phrase de 2 à 3 lignes dit à quoi sert la compétence, lisible, sans recouvrir l'icône ni le niveau. Vu par Claude : mesuré hors écran à 5 tailles (aucun chevauchement, 11 px au plus petit pour une phrase de 70 caractères). Vu en Play par Claude (fusion100, PC) : phrases et effets chiffrés de Walls, Cameras, Guards et Reinforced Door, aucune ligne rouge. 4 phrases dépassent 70 caractères (Cameras 99, Guards 94, FittingRoom 84, Walls 71) : regarde surtout Cameras et Guards.
  - Reporté : T-670 : point (4), phrases des compétences lisibles (Cameras caché, en Réserve)
- Ligne d'origine : - T-832 | Cantin, jeu DEV en ligne (pas Studio) | Onglet MAIL : écrire un message à la boîte aux lettres, attendre 30 s, ouvrir MAIL : le message du jour apparaît avec le pseudo ; un appui sur un jour d'avant change la liste. En Studio : liste vide et « read on the online game only ». Vérifié auto : banc adminv6 (M, O). |
  - Reporté : T-878 : un appui sur un jour d avant change la liste
- Ligne d'origine : - T-838 | Cantin puis Clément, DEV (`FavoriteNativeOnly` ; L-884) | Free Gift, étape FAVORITE : seulement la fenêtre native de Roblox ; si elle échoue (place non publiée, API refusée), l'étape se coche tout de suite, sans fenêtre à nous. Vérifié auto : banc l884 (scénarios favold et favnew, 92 contrôles). |
  - Reporté : T-820 : étape FAVORITE cochée seule si la fenêtre native échoue
- Ligne d'origine : - T-847 | Cantin, DEV, compte neuf (`TutorialSecondBoxLuck` ; L-882) | Tuto : 1er colis = Jelly Double-Decker comme avant ; le colis ouvert après « STEAL ANOTHER ITEM » est tiré à chance ×10 (pas garanti : Peu commun 6,9 % au lieu de 2,7 %) ; le colis suivant revient à la chance normale. Déjà vérifié au banc l882 (allumé et coupé). Touche la sauvegarde : PROD seulement après ce test. |
  - Reporté : T-857 : 1er colis Jelly, colis ×10 puis chance normale, sauvegarde
- Ligne d'origine : - T-852 | Cantin, DEV (`Zone1WindowHP5` ; Clément 14/12) | Vitrine de la zone 1 : 5 PV (barre et texte « 5 »), cassée en 3 à 5 coups pendant le tuto. Déjà vérifié au banc clement1412 et zone2easy. |
  - Reporté : T-857 : vitrine zone 1 à 5 PV, cassée en 3 à 5 coups
- Ligne d'origine : - T-789 | Cantin, DEV, compte neuf (`TutorialStep7Guide`, `TutorialStoreClosedSkip`, `TutorialDefendAllowed`) | Tuto (audit 13/12) : Skip dès l'objet posé au sol, 10 s de tapis : à l'étape 7, bulle et flèche vers l'objet au sol ; deux comptes neufs, B arrive plus de 10 s après la casse de A : pas de « Sneak into the store! » ; A en boutique frappe B (en tuto) entré chez lui : le coup passe. Vérifié auto : tutoaudit, tutodefend.
  - Reporté : T-813 : étape 7, pas de Sneak into the store, défense en tuto
- Ligne d'origine : - T-809 | Cantin, DEV, compte neuf (`TutorialBatOutro`, `TutorialNoSkip` ; Cantin 14/12) | Tuto sans Skip et batte expliquée : jouer tout le tuto avec un compte neuf → aucun bouton Skip à aucune étape ; à la fin, la bulle dit « Your bat is only for hitting players! No hits in the safe zone, except to defend your shop. » et la batte arrive dans la barre en même temps ; plus de « Protect your shop: Reinforced Door and Lock! » ; après le message, la batte reste. Vérifié auto : 20 bancs du tuto verts (skiptuto, tutoaudit, tutov3, l603, l824…, lancement 20261213-115345-98dcbe46), typecheck A/B identique ; pas encore de banc propre aux deux interrupteurs. Texte en V0 : Clément peut le reformuler. |
  - Reporté : T-813 : texte de la batte, plus de Skip, plus de Protect your shop
- Ligne d'origine : - T-480 | Clément, PC et téléphone, jeu DEV | Essai : écran vidé pendant le port (L-525), après le code : vole un objet dans un magasin PNJ → la colonne de boutons de gauche et l'argent s'effacent vite ; dépose l'objet dans ta boutique, ou fais-toi attraper → ils reviennent. Dis si tu le gardes.
  - Reporté : T-303 : argent et boutons effacés puis de retour
- Ligne d'origine : - T-054 | Ironix, seul | Compte neuf sur la place DEV publiée (vague 40, L-157) : profil vide (Speed 0, Strength 1), le tuto passe l'étape 6 au tapis seul ; un compte qui avait joué en DEV repart aussi de zéro. **fusion106 (2026-11-26)** : le jeu DEV lit un store neuf (`PlayerData_DEV_BT_20261125`, a486) : tout compte y repart de zéro ; l'ancien `PlayerData` n'est ni lu ni effacé. **Mise à jour 08/12** : écrit avant le tuto v3 (étapes 3, 7 et 9 changées) : ici, ne vérifier que le profil vide et le départ du tuto ; le tuto en entier est dans T-589.
  - Reporté : rien à reporter (profil vide : doublon de T-857)
- Ligne d'origine : - T-353 | Clément, PC et téléphone | Gain du tapis autour du joueur (a480, `Features.TreadmillGainPopsDev`) : cours 5 s sur le tapis de ta boutique → 6 « +N » par seconde apparaissent autour du perso, jamais empilés, sans « ×N », et il n'y a plus de « +X » 2D qui vole vers le compteur ; avec un trail, les nombres sont déjà multipliés (pas de « ×2 ») ; on n'entend jamais plus de 3 `Train_Gain` à la fois. Dis si le son est agréable (`Train_Gain` avait été retiré en L-118 point 7) et si les nombres se lisent sur téléphone. Claude a vérifié en Play (fusion104) : 2 s sur le tapis donnent +64 Speed et 3 `Train_Gain` ; banc a480 hors Studio (découpage, rayon, hauteurs, écart). Pas vu : les « +N » (pas de rendu dans ce Play). **Question (2026-11-26)** : L-433, point 4. **Le 28/11** : Clément remplace `Train_Gain` par `Train_Tick` et fait couper le bruit de pas sur le tapis (L-513) : la partie son de ce test passe en T-470.
  - Reporté : T-726 : 6 +N par seconde, sans ×N, plus de +X 2D ; son déjà passé (T-791 absent de la liste, Train_Gain coupé)

## Retraits décidés par Cantin (15/12 tard, questions du tri)

- T-241 : rythme des zones d'avant le retrait des auras : à juger avec sim-v1 et la télémétrie PROD (Cantin 15/12)
  - Ligne d'origine : - T-241 | Ironix, seul | Prix ressentis en zones 2 à 4 (L-266) : avec un profil qui débute, joue de la zone 1 à la zone 4 → chaque achat (tapis, présentoirs, pied-de-biche 3,1K, marteau 88K, auras) paraît à sa place, ni trop tôt ni trop tard. Vu par Claude : tous les prix affichés suivent `Config`. **fusion106 (2026-11-26)** : en DEV, les prix sont ceux de l'économie B/T (a486, table 2 de `Config/Economy`) ; les prix cités ici sont ceux de PROD. **Mise à jour 08/12** : les prix cités sont ceux de la table 1 : à rejouer en table 2 avec les 21 armes ; les auras sont retirées si `AurasRemoved` est allumé (L-645) : leur prix est alors compté dans l'arme du kit.
- T-242 : rythme des zones d'avant le retrait des auras : à juger avec sim-v1 et la télémétrie PROD (Cantin 15/12)
  - Ligne d'origine : - T-242 | Ironix, seul | Rythme en zones 2 à 4 (L-266) : même partie → passer d'une zone à la suivante prend un temps qui va (cible : 6 à 8 h pour atteindre la zone 6) ; note le temps passé dans chaque zone. Pas joué par Claude.
- T-038 : « moins sûr » du tri : remplaçant donné dans docs/claude/notes/2026-12-15_tri-tests-complet.md, paquet 02 (Cantin 15/12 : retirer)
  - Ligne d'origine : - T-038 | Ironix, PC et téléphone | Placements de l'UI (L-133, L-135) : passe une arche → « Speed 22 » et « Damage 40K » ont la même taille ; fais-toi voler pendant que tu ramènes un objet en base → « ESCAPED! » ne touche plus l'alerte de vol ; 3 messages du bas à la fois → ils ne touchent ni la colonne de droite ni les cases ; sur téléphone, « Night in » et les boutons sociaux restent à gauche du bouton de saut.
- T-100 : sensation de novembre, vue à chaque Play depuis (Cantin 15/12)
  - Ligne d'origine : - T-100 | Ironix, seul | Argent qui décompte après un achat (L-192, a190) : achète une arme ou une aura → l'argent descend en 1,9 s, avec « -$X » rouge à côté si `CashSpent` est posé ; dis si la sensation va. Pas vu en Play par Claude ; vérifié au banc a190.
- T-110 : « moins sûr » du tri : remplaçant donné dans docs/claude/notes/2026-12-15_tri-tests-complet.md, paquet 02 (Cantin 15/12 : retirer)
  - Ligne d'origine : - T-110 | Ironix, seul | Reflet et arc-en-ciel des raretés (L-192, a189) : sur une vraie carte d'objet Mythique et Secret → le reflet passe, l'arc-en-ciel tourne ses couleurs sans bord uni. Pas vu en Play par Claude ; vérifié au banc a189.
- T-184 : « moins sûr » du tri : remplaçant donné dans docs/claude/notes/2026-12-15_tri-tests-complet.md, paquet 02 (Cantin 15/12 : retirer)
  - Ligne d'origine : - T-184 | Ironix, PC et téléphone | Sensation de l'entrée au défilement et du survol borné (a222). Pour un humain (rendu, vrai téléphone).
- T-186 : sensation de novembre, vue à chaque Play depuis (Cantin 15/12)
  - Ligne d'origine : - T-186 | Ironix, PC | Un seul contour par stand (L-215 point 7, a223) : après le choix de Clément, chaque stand n'a qu'un contour, qui suit la zone. Pour un humain (rendu).
- T-224 : sensation de novembre, vue à chaque Play depuis (Cantin 15/12)
  - Ligne d'origine : - T-224 | Ironix, PC et téléphone | Fenêtres comme la vidéo de référence E (L-259, L-263) : ouvre la boutique d'armes, passe aux auras, ferme par le bouton puis par un clic (ou un toucher) hors de la fenêtre → juge l'ouverture, la fermeture, le voile et le flou contre la vidéo ; sur téléphone, un toucher dans la fenêtre ne la ferme pas, hors de la fenêtre si. Vu par Claude le 2026-11-19 (Studio à 15 images/s) : ouverture 0,5 → 1,055 à 0,19 s → 1 à 0,39 s ; fermeture 1 → 1,04 → 0,5 en 0,14 s, sans fondu ; voile à 0,62 gardé des armes aux auras ; aucun voile sur `UI_Displayed` ; un clic dans la fenêtre, même 2 px sous le bord, ne la ferme pas ; en poursuite, fenêtre et voile partent ensemble et reviennent après.
- T-239 : « moins sûr » du tri : remplaçant donné dans docs/claude/notes/2026-12-15_tri-tests-complet.md, paquet 02 (Cantin 15/12 : retirer)
  - Ligne d'origine : - T-239 | Ironix, seul | Index trié (L-266) : ouvre l'index et parcours chaque zone → dans chaque rareté, les objets vont du moins au plus rentable (la cote « 1 IN N » monte avec eux). Vu par Claude le 20/11 dans le code et les données : en zone 1, du Commun Canette (1 $/s, 1 IN 9) à l'Épi de maïs (2,85 $/s, 1 IN 26) ; pas regardé à l'écran.
- T-050 : mesure de PvPController à 8 joueurs : à faire après la sortie avec de vrais serveurs (Cantin 15/12)
  - Ligne d'origine : - T-050 | Ironix, à plusieurs | Mesure de `PvPController` (vague 39, perf téléphone ; décision de Cantin du 14/11 : on garde la correction et on la mesure à plusieurs) : au premier test avec plusieurs vrais joueurs, le plus de boutiques occupées possible (idéalement 8), préviens Claude avant de jouer → il profile le jeu côté client 10 s dans une boutique et 10 s à 80 studs, et compare `refreshAll` à la mesure du 14/11 (environ 2 ms sur 10 s avec 2 boutiques). Si la correction ne gagne toujours rien, on la retire (remettre le fichier d'avant la vague 39, commande dans `docs/claude/notes/perf-telephone.md`).
- T-066 : « moins sûr » du tri : remplaçant donné dans docs/claude/notes/2026-12-15_tri-tests-complet.md, paquet 02 (Cantin 15/12 : retirer)
  - Ligne d'origine : - T-066 | Ironix, à trois | Police et porte (L-166, a151) : Player1 et Player2 frappent la même vitrine sans la casser → 8 s plus tard, deux `NPC_Police_Z1`, un sur chacun, et plus aucun à la fin ; Player2 et Player3 entrent dans la boutique de Player1 par la porte cassée, Player1 frappe Player2 → la porte reste cassée tant que Player3 est dedans, puis revient ; Player2 prend un objet et sort, Player1 le frappe dehors → la porte revient tout de suite. Vu par Claude seul (14/11) : un policier pour un casseur, porte reconstruite à l'éjection quand la boutique est vide.
- T-137 : « moins sûr » du tri : remplaçant donné dans docs/claude/notes/2026-12-15_tri-tests-complet.md, paquet 02 (Cantin 15/12 : retirer)
  - Ligne d'origine : - T-137 | Ironix, à deux | Double capture (a211) : A et B dans le même magasin ; A se fait attraper avec l'objet juste avant la fin du chrono, B reste dedans → un seul « Caught! » pour A, et seul B a un vigile à la fin du chrono. Vu par Claude le 2026-11-16 : seul, un seul « Caught! » et aucun vigile en trop ; l'intrus sans objet est toujours poursuivi.
- T-317 : « moins sûr » du tri : remplaçant donné dans docs/claude/notes/2026-12-15_tri-tests-complet.md, paquet 02 (Cantin 15/12 : retirer)
  - Ligne d'origine : - T-317 | Cantin et Clément, PC, à deux | Vitesse dans la zone safe (L-319, fusion100, a426). Le 1er vole un objet dans la boutique du 2e, qui le poursuit dans le hub. Dites si la victime peut rattraper le voleur, sans que le voleur paraisse trop lent. Déjà vérifié par Claude, seul contre le bot : 40 dans la boutique et dans le hub, vitesse du profil dans le couloir ; avec l'objet volé, 34 dans la zone safe et 32 dès la sortie ; aucune ligne AntiCheat.
- T-386 : « moins sûr » du tri : remplaçant donné dans docs/claude/notes/2026-12-15_tri-tests-complet.md, paquet 02 (Cantin 15/12 : retirer)
  - Ligne d'origine : - T-386 | Clément et Cantin, à trois (un 3e compte), jeu DEV | Paliers intermédiaires et braquage à plusieurs (L-446) : trois joueurs avec l'arme et l'aura du palier d'en dessous frappent ensemble une vitrine de la zone → elle casse dans le chrono. Seul, au même palier → on n'y arrive pas. Pas encore vu par Claude : il faut la nouvelle liste de paliers.
- T-240 : sensation de novembre, vue à chaque Play depuis (Cantin 15/12)
  - Ligne d'origine : - T-240 | Ironix, téléphone | Temps de prise (L-266) : sur téléphone, prends un colis Commun (zone 1), un Rare ou Épique et un Légendaire (zone 6) → 0,3 s, 0,6 s et 1 s ; dis si ça paraît juste au doigt. Mesuré par Claude dans Studio le 20/11 : 0,28 s, 0,6 s et 1 s.
- T-436 : « moins sûr » du tri : remplaçant donné dans docs/claude/notes/2026-12-15_tri-tests-complet.md, paquet 02 (Cantin 15/12 : retirer)
  - Ligne d'origine : - T-436 | Ironix, seul, jeu TEST (vrai serveur) | Barres de PV après le streaming (L-486, a504) : va en zone 3 à 6 → chaque vitrine a sa barre ; retourne au hub puis reviens → la barre est revenue ; tape une vitrine, éloigne-toi, reviens → les PV entamés sont gardés. Vu par Claude (banc a504, 32 vérifications) : la vitre qui part puis revient refait sa barre, sans doublon.
- T-407 : paquet « Robux au bon moment » (L-467, toujours « À faire ») jamais codé : ni NO THANKS, ni Starter Pack ouvert 3 min après le tuto, ni objet exclusif géant (vérifié dans src le 15/12) ; à remettre quand ce sera codé (Cantin 15/12)
  - Ligne d'origine : - T-407 | Clément, PC et téléphone, jeu DEV, compte de test | Robux au bon moment et objet exclusif géant (L-467) : chaque offre arrive au bon moment (prix Robux sur le panneau du tapis, « +1 DISPLAY » quand tous les présentoirs sont pris, « OPEN NOW » sur l'objet verrouillé), une seule à la fois, et se refuse par le bouton rouge NO THANKS. Sur un compte neuf, le Starter Pack s'ouvre seul 3 minutes après la fin du tuto, une seule fois. En zone safe, l'objet exclusif géant se voit sur son socle en face du noob, sans cacher le noob, les stands ni la porte de la zone 1 ; marcher sur le tapis doré devant ouvre l'achat une seule fois, sans relancer l'invite à chaque pas. Vu par Claude en Edit : socle posé (v1251), place libre, aucune pièce à moins de 2 studs, ContractChecker sans ligne sur le socle.
- T-757 : zone 7 éteinte (`Zone7` false) : rangée dans la Réserve avec ses 12 objets, T-757 à rejouer à son retour (Cantin 15/12)
  - Ligne d'origine : - T-757 (L-785, objets de la zone 7) : quand la zone 7 est allumée dans le DEV, ouvrir un colis de chaque rareté et exposer les 12 objets : rendu, taille à côté du perso, boucles du dragon, du renard et de la carpe, icônes dans l'Index. Déjà vérifié par Claude : 12 modèles réimportés conformes (un maillage, os, triangles, tailles), boucles de 73 clés.
- T-189 : écoute de 42 sons du 17/11, couverte par T-404, T-426, T-666, T-864, T-873, T-875 (Cantin 15/12)
  - Ligne d'origine : - T-189 | Clément (ou Ironix), PC | Écoute du sound design (L-229 ; L-235, a246 ; reprend T-207, T-208 et T-209), une fois le code de Cantin branché : ouvre un colis de chaque rareté et de tailles différentes (paliers, silhouettes, révélation : Grow, Land ou LandColossal, Ceiling_Crash puis Ceiling_Debris, Rarity Low, Mid ou High au bon moment ; objet colossal qui casse le plafond), fais-toi attraper (chute, plaquage), braque devant la foule (cris, huées, photos), fais venir la police (`Police_Arrive` en 3D), passe une nuit et une aube (à la tombée de la nuit, près puis loin du couloir → le mur et les rideaux s'entendent de près, pas de loin ; au Magasin de jouets, `Shutter_Close` ne sonne pas en double, vu deux fois par Claude), achète une arme, ramasse et bois une potion (`Potion_Pick`, `Potion_Drink` en 3D), déclenche un piège → dis les sons trop forts, trop faibles, pas au bon moment ou qui ne vont pas. Claude a vérifié que les 42 sons se chargent (`PreloadAsync`), pas leur rendu : il ne peut pas les écouter ; vu par Claude le 2026-11-17 : `Shop_Buy`, `Index_Reward`, `Unlock`, `Night_Start`, `Night_WallRise`, `Shutter_Close`, `Night_End` partent. Pour un humain (son).
- T-713 : tic du tapis retiré par L-809 (`TreadmillGainSoundOff` true, aussi en PROD ; aucun son mesuré le 14/12) (Cantin 15/12)
  - Ligne d'origine : - T-713 | Clément | Dans le DEV, une fois le code de L-743 fait : courir 1 min sur le tapis sans bulle, puis prendre une bulle ×10. On entend un tic court, environ 3 par seconde, jamais deux à la fois, sans note qui monte ; l'oreille ne fatigue pas au bout d'une minute ; pendant la bulle, les tics du boost restent légers.
- T-380 : AFK qui s'endort (L-439) pas codé : à remettre quand ce sera codé (Cantin 15/12)
  - Ligne d'origine : - T-380 | Clément et Cantin, à deux, jeu DEV | Joueur AFK qui s'endort (L-439) : reste 2 minutes sans rien toucher hors du tapis → ton perso s'endort, des « Z » montent au-dessus de sa tête, et l'autre joueur le voit. Bouge → tu te réveilles aussitôt et les « Z » disparaissent. Sur le tapis, 2 minutes sans toucher → tu ne t'endors pas. Il somnole debout : la tête tombe en trois temps puis se relève d'un coup, et les « Z » montent deux fois toutes les 4 s. `Sleep` est livrée et posée (L-526, 2026-11-28 ; vu par Claude dans Studio : groupe, boucle 4 s, priorité Idle, 2 marqueurs `Snore`). Reste : le code et l'effet `FX_AfkZzz` rangé dans `Assets/FX`.
- T-410 : devanture avec ouvriers (L-470, L-471) pas codée : à remettre quand ce sera codé (Cantin 15/12)
  - Ligne d'origine : - T-410 | Clément et Cantin, à deux, PC, jeu DEV | Casse par l'objet géant (L-470, L-471) : ouvre un colis qui donne un objet géant dans un magasin PNJ → le décor proche casse et le plafond se troue, débris au sol. Sors → la devanture a un grand trou déchiqueté, avec fissures et éclats ; les morceaux du mur, les éclats de vitre et le cadre sont au sol (rien ne flotte, rien n'est planté debout), en tas jusque sur la route ; le store pend, l'enseigne penche mais se lit. Le rideau descend, la pancarte UNDER CONSTRUCTION et les rubans s'affichent, 2 ou 3 ouvriers réparent avec leurs sons jusqu'à la réouverture, où tout est remis à neuf. Le 2e joueur voit la même chose. Vu par Claude en Edit : la maquette `CASSE_Superette` validée par Clément (v1293).
