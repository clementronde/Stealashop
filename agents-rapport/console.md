# Manette / console : check-up et correctifs (Cantin, 18/12)

Branche `worktree-agent-a51892f2c0eb8a157`, base `0bdac209`, commits `0ab483d4` et `48ad7d81` (rien poussé).
Interrupteur : `Features.GamepadSupport` / `GamepadSupportDev` (true), en plus de `Features.Gamepad` (a419, déjà allumé).

## À essayer par Cantin, manette branchée sur PC (DEV publié après fusion, ~8 min)

Préparation : brancher une manette Xbox ou PlayStation, la toucher une fois (le jeu passe en mode manette).

1. Bouton **Select / View** de la manette, aller sur le bouton de la boutique Robux du HUD, **A** : la boutique s'ouvre avec un bouton déjà choisi ; ouvrir la carte Training (vue des paliers) : la sélection est dans la vue ; **B** ferme la vue, **B** ferme la boutique, le perso remarche.
2. Ouvrir les récompenses : l'onglet Daily est choisi ; stick à droite sur **Playtime** puis **Gift**, **A** : l'onglet change.
3. Ouvrir l'Index (Index de Clément) et les réglages : bouton choisi à l'ouverture, **B** ferme.
4. Prendre un objet sous antivol et lancer le crochetage : le bouton affiche **PRESS X** (ou PRESS SQUARE), et **X** marche.
5. Parcours rapide : tapis (**R2** pour courir, **A** pour sauter et sortir), casse de vitrine et ouverture d'un colis (**R2**), fuite, pose au sol (**R2**), barre du bas (**L1 / R1**).
Attendu : rien de bloqué, chaque fenêtre a un bouton choisi et se ferme par B. Problème si : une fenêtre sans bouton choisi, B sans effet, une action impossible. La console reste décochée sur le Creator Hub (L-934) tant que ce passage n'est pas fait : à recocher par Cantin ensuite, sans republier.

## Ce qui existait déjà (a419, a432, tuto v4/v5)

Sélection du premier bouton et B pour les écrans du groupe `ScreenGroup`, L1/R1 pour la barre du bas, R2 pour la pose (a432), R2 pour le tapis, outils (poings, armes, batte, casse) par `Tool.Activated` (R2 natif), invites (ProximityPrompt) avec leur touche manette native (X, Y pour les améliorations et le déguisement), « Press A again to rebirth », curseurs des réglages au D-pad, receleur (B), tuile de l'arbre choisie au stick, gestes du tuto à la manette (« PRESS R2 », « PRESS R1 FOR YOUR ITEM », crochetage).

## Check-up geste par geste (état après correctif)

| Geste | Manette | Classe avant | Note |
| --- | --- | --- | --- |
| Tuto (gestes écrits) | oui | — | Gamepad dans Config/Tutorial ; « OpenBag » sans texte manette (aucun geste écrit), voir besoins tuto |
| Tapis, saut pour sortir | R2, A | — | TrainingController (R2), saut natif |
| Casse de vitrine, ouverture du colis et taps | R2 | — | Tool.Activated |
| Crochetage (antivol, QTE de l'ouverture) | X | P1 texte | « PRESS E » affiché : **corrigé** (« PRESS X », nom lu sur la manette) |
| Vol, fuite, batte | stick, R2 | — | invites natives, Tool.Activated |
| Barre du bas | L1 / R1 | — | a419 |
| Pose au sol | R2, B | — | a432 |
| Présentoirs, verrou, améliorations | X / Y | — | ProximityPrompt (texte de touche natif) |
| Ouvrir un menu du HUD | Select puis A | P1 | navigation native de Roblox (AutoSelectGuiEnabled) ; peu visible, voir Clément |
| Boutique Robux (pas de `ScreenGroup` dans la place) | oui | **P0** | ni bouton choisi ni B : **corrigé** (fenêtre = fermeture de Motion) |
| Vues sur la boutique : paliers Training, vue des chances, cadeau | oui | **P0** | la sélection était ramenée dans la boutique dessous toutes les 0,2 s : vue inutilisable ; **corrigé** (Config/Gamepad.Popups, B = leur Close) |
| Récompenses (pas de `ScreenGroup`), onglets Playtime et Gift (cadres) | oui | **P1** | onglets cadres jamais sélectionnables : **corrigé** (Gamepad.Clickable, A) |
| Index F2R, arbre, roue, réglages, améliorations, renaissance | oui | P1 | les écrans sans `ScreenGroup` mais avec fermeture sont maintenant des fenêtres (sélection + B) |
| Inventaire, boutique d'armes, receleur, UI_Displayed | oui | — | `ScreenGroup` déjà posé |
| Starter Pack (s'ouvre seul), sondage UI_Poll | Select puis A | P1 / P2 | aucune fermeture exposée par leur contrôleur : non traité (voir reste à faire) |
| Achats Robux | A puis fenêtre Roblox | — | fenêtre native |
| Hors ligne (UI_Offline) | A sur Claim | — | B volontairement sans effet (pas de croix) |
| Caméra | stick droit | — | caméra native ; zoom de CameraZoomController à la molette seulement (P2) |
| Admin | exclu | | |

## Ce que les bancs prouvent

- `manette1812` (neuf, inscrit au lanceur) : 41 vérifications, vrai GamepadController, Shared/Gamepad, Config, LockpickSkin : fenêtre sans ScreenGroup choisie, vue par-dessus qui garde la sélection et se ferme par B (sa Close), retour dans la boutique, B ferme la boutique, onglet cadre choisi puis cliqué par A (une fois, pas sur un vrai bouton, pas caché), PRESS X / PRESS E / TAP!, clavier inchangé, passe coupée = comme avant (menu ScreenGroup d'a419 toujours choisi). Arbre de base : rouge. Mutants rouges : sans HasCloser (5), sans Close des vues (1), A sans clic (4), cadre pas Selectable (2), PRESS X retiré (1).
- Le faux Roblox suppose que `UserInputService.InputBegan` reçoit ButtonA quand un cadre est sélectionné (vrai chez Roblox, même traité) : seul un Play le confirme (geste 2).
- Bancs voisins (70 qui chargent GamepadController, Shared/Gamepad, Config/Gamepad, UI/Motion, Rewards ou Lockpick ; lancement 20261218-150627-48ad7d81) : 55 verts, 15 rouges (j2j7, a294, a432, promesses, l821, l860, carrynotlost, l884, l894, clement1412, l467level, v22fixes, fideliteb1, lotl1612, p1divers), tous rouges à l'identique sur la base 0bdac209 (mêmes comptes de vérifications et d'échecs) : aucun lié à ce lot.
- Typecheck A/B : ancien solveur 28 / 28, nouveau 1 / 1, aucune erreur nouvelle.

## Choix techniques

- Input Action System recommandé par Roblox, mais le projet lie tout par ContextActionService (a419, crochetage, receleur) et l'IAS demande un réglage du Workspace : gardé CAS pour ce lot, migration à part si Cantin la veut.
- Une fenêtre pour la manette = attribut `ScreenGroup` (comme avant), ou fermeture enregistrée par son contrôleur (`Motion.HasCloser`, ajouté), ou vue de `Config/Gamepad.Popups`.
- Aucun visuel changé ; seuls `GuiService.SelectedObject` et `Selectable` des onglets cadres (visible seulement à la manette, cadre de sélection de Roblox).

## Pour Clément (UI, à écrire dans la liaison)

1. HUD à la manette : on y entre par le bouton Select (natif) ; proposer soit une aide « Select : menus » visible à la manette, soit un ordre de navigation voulu (NextSelection*) entre les boutons du HUD.
2. Onglets des récompenses (DailyTab, PlaytimeTab, GiftTab) : en faire des `TextButton`/`ImageButton` comme les autres onglets (le code les gère déjà comme cadres).
3. Cadre de sélection : celui de Roblox par défaut (gris) ; un `SelectionImageObject` aux couleurs du jeu serait plus lisible à la télé.
4. Télé (10 pieds) : textes et boutons des fenêtres à revoir à 1920 × 1080 vu de loin (taille minimale, zone sûre) ; boutons du HUD en haut de l'écran sous la zone sûre.
5. Starter Pack et sondage : une croix sélectionnable (et, côté code, une fermeture exposée) pour que B les ferme.

## Besoins pour les autres agents (fichiers non touchés)

- Tuto (TutorialService / TutorialV4Controller / Config/Tutorial) : `Gestures.OpenBag` sans texte `Gamepad` (le guide n'écrit rien à la manette) ; proposer « PRESS SELECT » ou ouvrir le sac par un bouton ; `V5.TapItem.Gamepad` dit « PRESS {key} FOR YOUR ITEM » : cohérent.
- Luck (ChanceView, UI_ChanceDetails) : la vue est maintenant fenêtre manette par `Config/Gamepad.Popups` (appel de `ChanceView.Close` existant, rien modifié) ; ses onglets de caisses sont des TextButton (OK).

## Reste à faire (code, P1/P2)

- Starter Pack (`StarterPackOfferController`) et `UI_Poll` : exposer une fonction `Close` puis les ajouter à `Config/Gamepad.Popups`.
- Aides « Click » / « Tap » écrites dans l'UI de Clément (textes posés dans la place) non relues ici.
- Passage à l'Input Action System : à décider.
