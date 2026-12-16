# Chantier de fidélité : lots, demande à Clément, décisions de Cantin, parcours humains (16/12/2026)

Inventaire et preuves : [INVENTAIRE.md](INVENTAIRE.md) (100 causes `F-NNN`, 190 anomalies tracées). Code lu sur `main` à HEAD `56870949`.

## Règles communes à tous les lots

- Ordre : P0, puis P1, puis P2, dans chaque lot comme entre les lots.
- Chaque lot **possède** la liste exacte de fichiers ci-dessous. Deux lots ne partagent aucun fichier. Seule exception : le bloc de fin de `src/shared/Config/Features.luau`, où chaque lot ajoute ses paires `X = false` / `XDev = true`.
- Un fichier qu'un lot doit lire sans le posséder reste en lecture seule. S'il faut le changer, l'agent le dit dans son rapport et le chef décide.
- Fidélité (CLAUDE.md, règle du 15/12) : le code n'écrit que des données. Aucune valeur visuelle neuve (durée, courbe, couleur, taille, caméra, son) sans réponse de Clément. Tout ce qui touche le film v22b passe par un bloc `-- ADAPT` déclaré. `compare.pl` et `blocs-adapt.txt` ne changent que par le chef, dans un commit à part.
- Preuve exigée de chaque lot : banc neuf vert allumé et coupé, **rouge sur la base** `56870949`. Typecheck A/B sans erreur ajoutée. Bancs voisins verts par le lanceur. Coupé = exactement comme avant.
- Rapport : statut `Codé` / `Vérifié auto`, avec la ligne de test humain à ajouter à un parcours (plus bas).

## Lots de code, vague 1 (en parallèle)

### Lot A : ouverture v22b (P0, puis P1, puis P2)

Un seul agent à la fois sur ce lot, en trois passes. Il possède tous les fichiers de l'ouverture.

| Passe | Causes | Interrupteur |
| --- | --- | --- |
| A0, par le chef | F-006 : fusion partielle de `worktree-agent-a6c1d15b182c0ae55`. Seulement la zone du QTE 30-60 %, LeadIn, KeepGoing et le plafond `serverMaxSeconds`, celui-ci mesuré d'abord par banc (Common + film Grosse). Ni taps vides, ni troncature du Grosse. Changement de `compare.pl` à part, avec l'accord de Cantin | `UnboxV22Fixes` / `…Dev` (existe sur la branche) |
| A1 (P0) | F-002 : assert d'obstacle remplacé par « décor caché sauf sol et murs » (ADAPT) ; F-011 : un seul système rend la caméra en fin de film ; F-013 : module de masquage local à compteur | `CinemaV22AisleFix`, `RevealHostFix1612` (à créer) |
| A2 (P1) | F-001 : raccord crochetage → film, sans 2e chute ; F-005 : réponses de Clément du 16/12 (L-922) ; F-004 : film qui s'adapte, flash de mutation seulement s'il y a une mutation, aucun retour à Chest ou Unbox ; F-007 : caisse de zone ; F-018 : niveau d'appareil figé par ouverture, effets validés gardés ; F-023 : plancher de 3 studs lié à BoxScale ; F-014 : vérifier si la v22b passe par `crateBegin` (Highlight) | `UnboxV22Answers1612`, `RevealDeviceLevel`, `UnboxBoxScaleFloor` (à créer) |
| A3 (P2) | F-010 : volume SFX sur le bus du film ; F-019 : hauteur des sons multipliée, pas réécrite | `CinemaV22PlayerSettings`, `UnboxSoundScale` (à créer) |
| Après réponses | F-003 (cadrage de Clément), F-008 (taille finale), F-012 (écrans par-dessus le film), F-022 (retrait de Chest v5 après F-021) | selon le cas |

**Fichiers possédés :**
- `src/client/Controllers/RevealController.luau`
- `src/client/Controllers/ShelfOpen/CinemaV22.luau`
- `src/client/Controllers/ShelfOpen/CinemaV22Scene.luau`
- `src/client/Controllers/Reveal/Unbox.luau`
- `src/client/Controllers/Reveal/RevealGrow.luau`
- `src/client/Controllers/Reveal/Ceiling.luau`
- `src/client/Controllers/Reveal/Shelf.luau`
- `src/client/Controllers/Reveal/Chest.luau`
- `src/client/Controllers/UI/LocalHide.luau` (nouveau)
- `src/client/Controllers/LockpickController.luau`
- `src/shared/Lockpick.luau`
- `src/shared/Config/Lockpick.luau`
- `src/shared/UnboxPlan.luau`
- `src/server/Services/Reveal/OpenPick.luau`
- `src/shared/Config/Reveal.luau`
- `src/shared/Config/Unbox.luau`
- `tools/ironix/bancs/cinemav22-banc/tests.luau`, et les nouveaux bancs du lot

**Lecture seule :** `ShatterController.luau` (IsLowEnd), `UI/LockpickSkin.luau`.

**Preuve :**
- banc `cinemav22` avec une allée de 5 studs et un meuble en face (rouge sur la base : film arrêté) ;
- `compare.pl` à 0 échec, avec les blocs déclarés par le chef ;
- bancs `crochetage`, `v22fixes` et `l768` verts ;
- banc neuf qui compte un seul écrivain de la caméra en fin de film et le perso toujours caché pendant le film ;
- validation visuelle de Clément (films côte à côte), puis T-875.

### Lot B1 : secousses, caméra et casse (P0, puis P2)

**Causes :**
- F-026 (P0) : un seul module de secousse en calque retiré à Camera−1. Il se tait quand une cinématique a la caméra, lit le réglage Shake et passe après CameraWall. La portée de CAMERA SHAKE est une décision de Cantin ; en attendant, la V0 garde la portée d'aujourd'hui.
- F-027 (P0) : l'arrêt sur image passe par un facteur d'AnimationController.
- F-028 (P2) : sous-pas de 1/30 pour les éclats.
- F-087 (P2) : son `Shop_BuildClick`.

**Fichiers possédés :**
- `src/client/Controllers/UI/CameraShake.luau` (nouveau)
- `src/client/Controllers/ShatterController.luau`
- `src/client/Controllers/GlassThrowController.luau`
- `src/client/Controllers/ShopBuildController.luau`
- `src/client/Controllers/UI/LockpickSkin.luau`
- `src/client/Controllers/CameraWallController.luau`
- `src/client/Controllers/AnimationController.luau`
- `src/client/Controllers/TreadmillRhythmController.luau`
- `src/shared/Config/ShopBuild.luau`
- `src/shared/Config/Shatter.luau`
- nouveaux bancs du lot

**Interrupteurs à créer :** `CameraShakeOwner`, `AnimFreezeFactor`, `ShatterSubstep`, `ShopBuildClickSound`.

**Preuve :**
- banc neuf : LookVector identique avant et après une casse ;
- aucune secousse avec une caméra Scriptable ;
- Speed rendue par AnimationController après le gel ;
- trajectoires identiques à 20 et 60 images/s ;
- bancs `foule1612` (partie wall), `reglages`, `tapisrythme` et casse verts.

### Lot B2 : animations du joueur oubliées (P1)

**Cause :** F-029. Sleep et Collect entrent au contrat ; Collect se joue sur la plaque (son au marqueur), Sleep après 2 min sans bouger. Alert et FX_AfkZzz attendent la réponse de Clément.

**Fichiers possédés :**
- `src/shared/Contract/Animations.luau`
- `src/client/Controllers/DisplayController.luau`
- `src/client/Controllers/AfkController.luau` (nouveau)
- nouveaux bancs du lot

**Lecture seule :** `AnimationController.luau` (lot B1).

**Interrupteur :** `PlayerAnimsL526` / `…Dev`.

**Preuve :**
- banc neuf (Collect à l'encaissement, Sleep à 120 s, rien coupé) ;
- ContractChecker sans ligne rouge (animations présentes dans la place, à lire par l'exécutant Studio).

### Lot C : masque du HUD (P0)

**Cause :** F-074. HudMask garde l'intention du propriétaire quand celui-ci ferme son écran pendant le masque. Ensuite, retrait des correctifs locaux (ZoneBanner a237, EventBannerResync) derrière l'interrupteur.

**Fichiers possédés :**
- `src/client/Controllers/UI/HudMask.luau`
- `src/client/Controllers/ZoneBannerController.luau`
- `src/client/Controllers/EventBannerController.luau`
- nouveaux bancs du lot

**Interrupteur :** `HudMaskIntent` / `…Dev`.

**Preuve :**
- banc neuf : écran fermé pendant une poursuite, il reste fermé à la fin (rouge sur la base) ;
- bancs du masque, de la poursuite et du tuto (`tutov7`, `tutov5`) verts.

### Lot D : boutique Robux, écrans F2R et gerbes d'achat (P0, puis P1, puis P2)

**Causes :**
- F-040 (P0) : un seul propriétaire des rayons ; `collectSpins` saute Spin et FigmaSpin.
- F-047 (P0) : l'écran Feedback attendu, avec rebranchement à ChildAdded.
- F-063 (P1) : gerbes d'achat (L-338) branchées au succès d'achat.
- F-042 (P2) : aide commune Relief / Pressed et retrait du SelectRing.

**Fichiers possédés :**
- `src/client/Controllers/RobuxShopController.luau`
- `src/client/Controllers/FeedbackController.luau`
- `src/client/Controllers/RobuxShop/ChanceView.luau`
- `src/client/Controllers/UpgradesListController.luau`
- `src/client/Controllers/Admin/PanelF2R.luau`
- `src/client/Controllers/UI/PressedState.luau` (nouveau)
- `src/client/Controllers/UI/SpendFx.luau` (nouveau)
- `src/client/Controllers/WeaponShopController.luau`
- `src/client/Controllers/UpgradeController.luau`
- `src/client/Controllers/UnlockBannerController.luau`
- nouveaux bancs du lot

**Interrupteurs :**
- à créer : `RobuxShopRaysOwner`, `FeedbackWaitScreen`, `SpendFxL338`, `F2RPressedStates` ;
- existant à réutiliser : `RobuxShopFixes1612` pour les rayons, si le chef préfère.

**Preuve :**
- banc `boutique1612` complété : une seule écriture de Rotation par image sur un Rays FigmaSpin ;
- banc neuf : UI_Feedback arrivé après le Start, puis le repli est détruit et l'écran est lu ;
- banc neuf : gerbe au succès et aucune sans achat ;
- banc neuf : Pressed et Relief selon l'onglet ;
- bancs `boutique1412`, `robuxbulles`, `achats1312`, `l467offres`, `bandeaux` et `panneaux1612` verts.

Achat : relecture profonde avant la PROD (règle « achats »), même si l'effet n'est que visuel.

### Lot E : Index (P0, puis P2)

**Causes :**
- F-050 (P0) : si la v18c et la v19 sont là ensemble, la v19 (ZonePanel) gagne toujours.
- F-049 (P2) : couleurs lues dans l'écran, après la réponse de Clément sur la palette.

**Fichiers possédés :**
- `src/client/Controllers/IndexController.luau`
- `tools/ironix/bancs/indexf2r-banc/`

**Interrupteur :** `IndexPreferV19` / `…Dev`.

**Preuve :** banc `indexf2r` avec deux écrans, dans les deux ordres d'arrivée (rouge sur la base).

### Lot F : échelle des boutons (P0, puis P2)

**Causes :**
- F-067 (P0) : un seul propriétaire de l'échelle du SpeedBoostButton.
- F-052 (P2) : `fitLimit` mesure le bouton sans le UIPadding TouchPad.

**Fichiers possédés :**
- `src/client/Controllers/HudMenuController.luau`
- `src/client/Controllers/UI/Motion.luau`
- nouveaux bancs du lot

**Interrupteurs à créer :** `SpeedBoostPulseOwner`, `FitLimitTouchPad`.

**Preuve :**
- banc neuf : un seul UIScale actif et survol rendu pendant le battement ;
- fitLimit identique avec et sans TouchPad ;
- bancs `hudoffres`, `ui1412` et `fideliteui` verts.

### Lot G : pastilles d'événements sur l'écran F2R (P1)

**Cause :** F-043. Les `Pill_*`, `Ribbon` et `Bubble` sont clonés depuis `UI_EventPills_F2R`. Le code n'écrit que les données : textes, icône, ×N, temps, visibilité et ordre. L'écran du code reste en repli.

**Fichiers possédés :**
- `src/client/Controllers/EventPillsController.luau`
- nouveaux bancs du lot

**Interrupteur :**
- à créer : `EventPillsF2R` / `…Dev` ;
- ensuite, pour la PROD : `EventPillsV4`, `EventPillsV4Finish` et `BoostPillsAll`, après T-861.

**Preuve :**
- banc neuf : aucune écriture de Size, Position, couleur ni UIStroke sur un clone, et repli seulement sans écran (rouge sur la base) ;
- bancs `pastilles`, `l851`, `l772` et `hud1612` verts ;
- capture comparée par Clément.

Les pastilles de bonus du lot G du 16/12 (F-064) attendent Clément.

### Lot H : événements et effets livrés (P1)

**Causes :**
- F-084 : `FX_TruckExplosion` à la place de l'Explosion native, avec un seul son.
- F-088 : rareté dans le remote Fireworks, RarityTint et MinRarity appliqués.
- F-020 : sons des rayons d'événement (`Unbox_OddsTick` sans hauteur, `Unbox_TierNote`).

**Fichiers possédés :**
- `src/client/Controllers/TruckController.luau`
- `src/client/Controllers/ArmoredVanController.luau`
- `src/shared/Config/TruckEvent.luau`
- `src/shared/Config/ArmoredVan.luau`
- `src/client/Controllers/VfxController.luau`
- `src/server/Services/CelebrationService.luau`
- `src/shared/Net/Definitions.luau`
- `src/client/Controllers/ShelfOpenController.luau`
- nouveaux bancs du lot

**Interrupteurs à créer :** `TruckExplosionFx`, `FireworksRarity`, `EventShelfSounds`.

**Preuve :**
- banc neuf : FX émis, pas d'Explosion native si l'asset existe, repli sinon ;
- rareté validée côté serveur (pas venue du client) ;
- tic sans hauteur ;
- `agent-skills:security-auditor` sur le remote Fireworks ;
- bancs `fourgon1412`, `giftvan` et camion verts.

### Lot I : objets exposés et robot (P2)

**Causes :**
- F-030 : phase de la boucle tirée de la position, un seul seuil de distance.
- F-037 : la Walk du robot est copiée depuis `Guard_Z1`.

**Fichiers possédés :**
- `src/client/Controllers/ItemLoopController.luau`
- `src/server/Services/BotService.luau`
- nouveaux bancs du lot

**Interrupteurs à créer :** `ItemLoopPhase`, `BotWalkFromGuard`.

**Preuve :** banc neuf (deux copies du même objet, phases différentes) et `botshop` vert.

### Lot J : ancien encaissement (P2)

**Cause :** F-069. Retrait contrôlé de `CollectFeelController`, rangé dans la Réserve.

**Fichiers possédés :**
- `src/client/Controllers/GainController.luau`
- `src/client/Controllers/CollectFeelController.luau`
- nouveaux bancs du lot

**Preuve :** bancs du compteur (`l816`, `l794`, `hud1612`) verts. Pas de nouvel interrupteur : l'ancien chemin est déjà coupé.

### Lot K : publication et état PROD (P0, puis P1)

**Causes :**
- F-041 (P0) : banc des paires « écran ou contenu présent ⇒ interrupteurs PROD », avec des profils de clés par fonction visuelle.
- F-057 (P1) : révision git inscrite dans `Shared/Version` à la publication.

**Fichiers possédés :**
- `src/shared/Version.luau`
- `tools/ironix/bancs/publication-paires-banc/` (nouveau)

**À la charge du chef**, car les sessions d'agents ne modifient pas `.claude` :
- `.claude/skills/interrupteurs-publication/SKILL.md` ;
- `.claude/skills/check-prod/SKILL.md` ;
- `docs/claude/publications.md`, avec le registre des clés `Feature_*`.

**Preuve :**
- le banc échoue sur la configuration PROD actuelle avec la place DEV (UI-11 reproduit), puis passe quand la paire est cohérente ;
- `Version` affiche la révision.

## Vague 2 (après la fusion des lots de la vague 1, qui partagent ces fichiers)

- **L, replis silencieux (F-048, P1).** Alerte DEV quand un repli remplace un écran présent, et ligne du ContractChecker. Le lot touche les contrôleurs à repli des lots A, D et F ; il passe donc après eux.
- **M, détection du téléphone (F-071, P1).** Nouveau `src/shared/Device.luau`, puis migration contrôleur par contrôleur, avec un banc qui refuse un nouvel usage direct.
- **N, interrupteurs hors registre (F-059, P2).** `Config/UiMotion.luau`, `HudController.luau` et commentaires de `Features`.
- **Après les décisions :**
  - F-022 : retrait de Chest v5 (lot A) ;
  - F-044 : séparation de `UiMatchMockups`, qui touche des fichiers des lots D et J ;
  - F-046 : retrait de la passe PaidBubble de `BubbleController`, après Clément ;
  - F-076 : retrait des tutos v2 à v5, après le test de la v7.

## Demande unique à Clément

À envoyer en un seul message. Par la règle du 18/11, la demande passe par Cantin, sauf si Cantin dit de l'envoyer directement. Chaque point a sa V0 : sans réponse, le code ne change pas le visuel.

> **Clément, voici tout ce que le code attend de toi après l'audit de fidélité du 16/12. Une réponse courte par point suffit (« oui V0 », « non », ou ta valeur).**
>
> **Ouverture v22b (ton film)**
> 1. (F-003) Le cadrage commun « plus haut, moins zoomé » : donne-le dans ton module, avec les valeurs de caméra (base, regard, champ). Le code ne compense rien.
> 2. (F-004) Le film d'un très gros poids (plus de 11 paliers) : des dates de plus calculées comme dans ta démo, ou un 4e film ? Et le choix du film (Commun / Or / Grosse) selon la rareté ou le poids ?
> 3. (F-005) Où s'affiche le verdict du tap (PERFECT / GOOD / NICE) : dans le film, à l'instant du tap ? (V0 : la vraie classe, un craquement par réussite, comme ta réponse du 16/12.)
> 4. (F-008) Taille finale de l'objet : remplace `gabarit(gain)*g` par l'échelle du jeu (le jeu te passe `echelle(kg)`) et règle le recul pour les gros objets.
> 5. (F-011) Fin du film : coupe sèche, ou retour doux de 0,8 s avec UI_Whoosh ?
> 6. (F-012) Qu'est-ce qui a le droit de passer par-dessus le film ? (V0 : rien, sauf l'alerte de vol.)
> 7. (F-010) Version réduite (« Réduire les mouvements ») : quels flashs et secousses enlever ?
> 8. (F-014) Blanchiment de la caisse pendant la montée : le code pose un Highlight, que tu interdis. Quelle matière ou quel VFX à la place ?
> 9. (F-018) Variante allégée pour téléphone faible : moins de particules mais plus grosses, comme ta méthode du 26/11. Laquelle signes-tu ?
> 10. (F-019) Montée de hauteur des sons de silhouettes (+6 % par silhouette) : tu la gardes ?
> 11. (F-022) Laquelle des deux « v5 » as-tu refusée le 13/12 (Chest / démo v11, ou l'ouverture L-768) ?
> 12. (F-015) Fumée de l'ouverture PROD : avec ou sans le dégagement du centre fait par le code ? Si tu la veux lisible, règle ta propre variante.
> 13. (F-016, F-017) Ouverture PROD au téléphone : le code a réduit les secousses (×0,5), l'orbite (×0,7) et les flashs, et ajouté le zoom de L-236. Tu signes ces valeurs, ou on revient aux tiennes ?
>
> **Animations**
> 14. (F-029) L'animation Alert du vigile sert-elle encore, maintenant qu'il ne se retourne plus vers la vitrine ? FX_AfkZzz avec Sleep : oui ?
> 15. (F-031, avec Cantin) Série de coups des 4 armes lourdes (Ancre, Pioche, Rame, Marteau de lave) : vidéo à valider, arme par arme.
> 16. (F-032) Joue T-447 (arrêt sur image des coups) et fixe les valeurs.
> 17. (F-033) Les foulées du tapis sont accélérées jusqu'à ×2,2 (demande de Cantin) : OK ?
> 18. (F-034) La foule du braquage se fige au-delà de 80 studs : OK, ou ralenti à la place ?
>
> **Interfaces**
> 19. (F-040) Rayons de la boutique : 18°/s comme ta maquette, ou −11,25°/s ?
> 20. (F-043) Pastilles FRIEND et VIP pour UI_EventPills_F2R (même style que les autres).
> 21. (F-064) Lot G du 16/12 : les pastilles de bonus et le petit « +$X » qui monte de la plaque (taille 0,6) sont des V0 du code. Valide-les, ou livre-les.
> 22. (F-046) Retire le liseré jaune dans `BB_TrainBubblePaid` lui-même ; le code enlèvera ensuite son filtre.
> 23. (F-063) Sur les boutons d'achat de la boutique v26, pose `FigmaBurst = true` et une ImageLabel enfant `FigmaBurstImg`.
> 24. (F-045, F-075) Reflets SheenFx et FW_GleamShine sur tes écrans F2R, et survol des cartes : tu les veux, écran par écran ?
> 25. (F-050) Renomme la v19 en `UI_Index` et range la v18c (L-937). (F-049) Où le code doit-il lire tes couleurs de zone ?
> 26. (F-051) Termine et renomme `UI_NextPurchase_F2R`.
> 27. (F-052) Après le correctif de `fitLimit`, revois le survol des boutons à TouchPad.
> 28. (F-053, F-100, F-054) « SMASHED! », « TOO WEAK FOR ZONE N! » et l'étiquette LOCK sont des V0 du code. Livre un écran, ou valide le V0.
> 29. (F-066) Flash coloré du perso sur le tapis et « ×N » à côté de Speed : valide, ou livre `UI_HUD.SpeedMultiplier`.
> 30. (F-099) Pose `ChancesButton` sur les cartes au hasard qui n'en ont pas.
> 31. (F-055) Range dans MapBackups les anciens écrans (UI_Index_v3, UI_AuraShop, OPENS IN).
> 32. (F-096) Parmi les 22 effets FrameWisp de L-425, lesquels veux-tu vraiment ?
>
> **Effets, sons, modèles**
> 33. (F-065) Trois questions de l'audit du 15/12 : flash du GoldGlow à chaque gain (PulseOnStep) ? flash et écrasement de la plaque (V0 a401) ? éclats de vitrine ancrés ?
> 34. (F-083) Séance d'écoute SON-001 : un son par coup, une seule couche à la casse.
> 35. (F-084) Un son pour l'explosion du fourgon ? (F-085) Le vigile qui te repère : bip, silence ou nouveau son ? (F-086) Gardes-tu les sons Roblox de saut et de chute ?
> 36. (F-089) Cône de lumière du vigile : le code dessine des formes Neon. Livre ton design (Beam ou émetteur), ou accepte le gris.
> 37. (F-090) Halo de rareté (V0 du 06/11) : tu le valides, ou tu livres FX_Halo_<Palier> ?
> 38. (F-077) Objets de la zone 1 v5.2 (L-559) : toujours voulus ? Si oui, pose les 12 ITM_Z1.
> 39. (F-078) Joue T-314, réécrit (tailles par rareté en PROD).
> 40. (F-079) Ajoute un TextLabel `Weight` dans BB_Carry.
> 41. (F-080, F-082) Objets exposés de loin à 15 images/s, et effets de mutation coupés au-delà de leur seuil : une vidéo te sera montrée, OK ?
> 42. (F-081) L'attribut Idle (Spin / Bob) sur certains ITM_ : garder, régler ou retirer ?
>
> **Ta façon de livrer**
> 43. (F-092) Pour tout ce qui bouge, livre un `Rendu.luau` ou une fiche chiffrée (durées, courbes), avec son empreinte, et ajoute la ligne « Livraison fidèle » à tes skills.
> 44. (F-039, ton exécutant Studio) Rattrape le journal de Studio (v2582 à v2647) et lis dans les 4 places :
>     - FX_TruckExplosion (F-084) ;
>     - BB_HeldIncome (F-068) ;
>     - les cartes sans ChancesButton (F-099) ;
>     - l'AnimationId de la Walk du pirate (F-097) ;
>     - les ITM_ avec Idle (F-081).

## Décisions de Cantin (chacune avec la recommandation du chef)

| # | Cause | Question | Recommandation |
| --- | --- | --- | --- |
| 1 | F-006 | Fusion partielle de UnboxV22Fixes et commit à part pour l'élargissement de `compare.pl` | Oui aux 4 corrections fonctionnelles. Non au film retouché. Le chef seul tient `compare.pl` |
| 2 | F-024 | Quelle ouverture la PROD montre d'ici T-875 (L-768 refusée par Clément) | Garder L-768 jusqu'à T-875 puis T-869, et noter dans `publications.md` l'état réel avec les surcharges |
| 3 | F-021 | Périmètre de la v22b : colis offerts, caisse exclusive, roue, récompenses, rayons d'événement, spectateurs | v22b partout, posée au sol devant le joueur hors rayon. Spectateurs : colis qui disparaît. À confirmer avec Clément |
| 4 | F-009 | Musique pendant le film | Baisse propre au film v22b après écoute en DEV, sans rallumer celle de l'ancienne ouverture |
| 5 | F-026 | Portée du réglage CAMERA SHAKE | Toutes les secousses du jeu, cinématiques comprises (le mode réduit reste à part) |
| 6 | F-031 | Cadence des armes lourdes | Cadence par arme (`Tools.HitInterval`, L-573), avec la correction de Power pour garder les dégâts |
| 7 | F-060 | Lot de publication « fidélité visuelle » : CollectCashFlyOff, PlaceIncomeFlyOff, ProtoFidelityUi, ProtoFidelityWorld (tests passés), puis ProtoFidelityChase après écoute | Oui. Ce sont des interrupteurs vivants, et les retraits « +$X » sont du visuel, pas de l'argent |
| 8 | F-044 | Séparer UiMatchMockups (points 2 à 7) pour l'allumer sans attendre T-866 | Oui, en vague 2 |
| 9 | F-056 | Alerte de vol v4 en PROD | Lecture de la place PROD d'abord. Si du contenu d'exemple est visible, cacher les éléments v4 tant que TheftAlertV4 est coupé |
| 10 | F-089 | Cône de lumière gris en PROD | Le garder jusqu'au design de Clément (gameplay utile) ; coupure possible sans republier |
| 11 | F-095 | Tuto v7 en PROD | Jouer la v7 en DEV (parcours G03) ; cinématique de fin à part (plans de Clément manquants) |
| 12 | F-098 | Offre du palier de vitesse | Jouer T-802 (G05), puis allumer OffersUnderDisplay |
| 13 | F-072 | AdminAnnounceBig en PROD | Lecture de la place PROD, puis allumage si l'écran est le ×4 |
| 14 | F-073 | FeaturedOffer | La ranger dans la Réserve : une seule offre sous Display (L-835) |
| 15 | F-036 | Chantier du magasin cassé | Le ranger dans la Réserve (L-909 l'a rendu sans objet) |
| 16 | F-025 | CAM_Reveal (L-520) | Retirer les 11 noms du contrat ; repli à faire valider par Clément |
| 17 | F-054 | Étiquette LOCK | Couper ShopLockButtonDev si le bouton au sol suffit |
| 18 | F-057 | Relever `/feature UnboxCamera` sur un serveur PROD et la version publiée du TEST | Oui, avant la prochaine série de retours des testeurs |
| 19 | F-061, F-094 | Registre de fidélité (état par place, retrait des anciens chemins) et banc statique des écritures | Oui au registre maintenant ; banc des écritures à base gelée ensuite |
| 20 | F-091, F-093 | Réécriture de la règle durable (section commune « Productions visuelles de Clément », gabarit de brief, tri maquette / contrôleur) | Oui. Le chef propose le texte, Cantin valide |
| 21 | F-062 | NEXT ZONE (SignsFix1612) en PROD | Après le passage de Clément en DEV (G05) |

## Parcours humains proposés (10 à 20 min, plusieurs vérifications par partie)

Ils réutilisent les parcours G01 à G16 de `agents/tests-1612/mission.md`. Chaque vérification s'ajoute au parcours existant : pas de nouvelle liste.

| Parcours | Base | Qui, où | Vérifications ajoutées (causes) |
| --- | --- | --- | --- |
| P-OUV | G06 Ouverture et inventaire | Clément (rendu), puis Cantin ; DEV ; PC puis téléphone | v22b dans 3 magasins de zones différentes (F-002, F-003), raccord sans 2e chute (F-001), taps et verdict (F-005), caisse de zone (F-007), gros poids (F-004), fin du film (F-011), musique (F-009), téléphone faible (F-018), crescendo des caisses (F-023) ; T-875, T-869 (F-024) |
| P-TAPIS | G05 Tapis et interface | Clément ; DEV ; PC et téléphone | NEXT ZONE « ZONE n » et vitesse réelle (F-062), pastilles F2R et T-861 (F-043), bouton qui bat sans perdre le survol (F-067), survol des cartes (F-052), bulles payantes (F-046), Dock au téléphone (F-070) ; Cantin : T-802 (F-098) |
| P-TUTO | G03 Tutoriel et première fuite | Clément puis Cantin ; compte neuf ; PC, téléphone | Tuto v7 complet (F-095), aucune ancienne flèche ni consigne (F-076), écrans fermés qui restent fermés après la fuite (F-074) |
| P-CASSE | G07 Vitrines et poursuite | Cantin (Clément pour le rendu) ; DEV | Caméra stable après 10 casses (F-026), CAMERA SHAKE coupé, animations après l'arrêt sur image (F-027), éclats à faible fps (F-028), sons de la casse après SON-001 (F-083), armes lourdes (F-031), T-447 (F-032), vigile vu en poursuite (F-035) |
| P-BOUTIQUE | G04 Offres et cadeaux, et G11 Achats | Cantin ; DEV puis isolé (achats) | Rayons de la boutique (F-040), états Pressed des onglets (F-042), gerbes d'achat et T-417 (F-063), ouverture d'un colis offert et de la caisse exclusive (F-021), T-866 (F-044) |
| P-BASE | G02 Boutique et étage | Clément ; DEV | Collect et Sleep (F-029), objets exposés en double (F-030), petit « +$X » de plaque (F-064), son Lego (F-087), T-314 (F-078) |
| P-EVENT | G01 Fourgon et nuit | Cantin, en duo ; DEV | Explosion FX du camion et du fourgon (F-084), feux d'artifice teintés (F-088), sons des rayons d'événement (F-020), « TOO WEAK » (F-100) |
| P-ADMIN | G10 Administration et courrier | Cantin ; DEV | Boîte aux lettres sur l'écran de Clément (F-047), Index v19 seul (F-050) |
| P-DUO | G09 PvP et verrous | Cantin, deux joueurs ; DEV | Spectateur d'une ouverture (F-021), sons des marqueurs vus de l'autre joueur (F-038), alerte de vol v4 et T-843 (F-056) |
| P-PROD | sans G (lecture et captures) | Cantin ; PROD | `/feature UnboxCamera` et version du TEST (F-057), capture de la boutique (F-058), annonces admin (F-072) |

Le passant pirate (F-097) va dans G08 Carte et passants, après la lecture de Studio. Le téléphone réel (F-016, F-071) va dans G12.
