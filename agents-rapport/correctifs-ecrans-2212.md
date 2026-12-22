# Écrans fermés sous un masque du HUD (B2, B3, B4) et lecture des écrans restants (22/12)

Base `8f79323e`, branche `worktree-agent-a236a10b7c88c8d2c`, rien poussé, aucun Play, rien écrit dans Studio (4 écrans lus).
Interrupteur : `ScreenFixes2212` true / true (`Config/Features.luau:5212`) ; coupé = comme avant.

## Ce que le joueur verra

- La carte d'aide, l'offre Starter Pack, le sondage et le feedback, fermés pendant qu'une fenêtre, une poursuite ou une ouverture les
  cache, ne reviennent plus se coller à l'écran après.
- Le cadre du tuto (`UI_TutorialFocus`) ne revient plus avec son voile sur une ancienne consigne.
- SEND du feedback se rend si le serveur ne répond pas (avant : bouton mort jusqu'à la reconnexion).

## V0

| Valeur | Où | Remarque |
| --- | --- | --- |
| `REPLY_WAIT = 6` s sans réponse avant de rendre SEND | `FeedbackController.luau:56` | à ranger dans `Config/Feedback`, hors de ma liste |
| texte montré alors : `Messages.Cooldown` (existant) | `Config/Feedback.luau:61` | « Please wait a few seconds… » ; un texte « pas envoyé » serait plus juste |

## Lignes à poser par le chef

1. Lanceur : `"correctifsecrans:$REPO/tools/ironix/bancs/correctifsecrans-banc/run.sh:$REPO"`.
2. **Cause commune, dans `UI/Motion.luau:1054`** (hors de ma liste, non posée, non testée). `Motion.Close` ne prévient `HudMask` que si
   l'écran est déjà masqué au moment de l'appel. Un masque qui arrive pendant la sortie (0,16 s) garde « allumé » et le rend ensuite. Les
   cinq écrans ci-dessus sont couverts par leur contrôleur ; toutes les autres fenêtres ne le sont pas. Remplacer
   `leave(gui, CLOSE, after)` par :

   ```lua
   leave(gui, CLOSE, function()
   	-- ScreenFixes2212 : masque arrivé pendant la sortie, l'écran ne revient pas avec lui
   	if masked(gui) and (hudMask :: any).FixesOn ~= nil and (hudMask :: any).FixesOn() then
   		(hudMask :: any).NoteClosed(gui)
   	end
   	if after then
   		after()
   	end
   end)
   ```

   Touche toutes les fenêtres : bancs de `Motion` à passer avant de la poser.
3. `PurchasedCardController.luau:215`, si la ligne 2 n'est pas posée : `Motion.Close(gui, function() HudMask.SetShown(gui, false) end)`.
4. Même défaut, fermeture directe par `Enabled` (masque de poursuite ou d'ouverture seulement ; les deux premiers sont dans
   `PanelFocus.Keep`). Dans chacun, `HudMask.IsShown(current.screen)` pour lire et `HudMask.SetShown(current.screen, false)` pour fermer :
   - `RobuxShop/ChanceView.luau:783`, `:1106-1107`, `:1113` ;
   - `RobuxShop/TrainingTiers.luau:308`, `:376-377`, `:383` ;
   - `GiftController.luau:323`, `:383-384`, `:390` (fonction coupée) ;
   - `UiFeelController.luau:785` : `HudMask.SetShown(state.screen, false)` ;
   - `AdminAnnouncementController.luau:510` et `:597` : `HudMask.SetShown(view.gui, false)`, `HudMask.SetShown(shown.gui, false)`.

## Ce qui manque chez Clément

Rien.

## Risque pour le joueur

Faible : lecture et écriture de l'état d'un écran ; ni argent, ni achat, ni sauvegarde. Le Starter Pack est une offre payante : seul son
affichage change, le bouton d'achat et son prix non. Retour arrière : interrupteur, sans republier.

## Ce que seul un humain peut juger

Rien d'obligatoire, aucune fiche proposée. À observer en jouant : la carte d'aide quand on ouvre une boutique juste après une capture.

## Fait

| Défaut | Cause prouvée au banc | Correctif |
| --- | --- | --- |
| B2 `UI_HelpInvite` revient et reste | `hide()` lit `Enabled`, déjà faux sous le masque : il ne ferme rien. Vrai chemin rejoué : capture, carte par la file, fenêtre ouverte, `yieldToPlayer` | `HelpInviteController.luau:100-140`, `:222`, `:419` |
| B3 feedback : SEND mort | `waiting` ne retombe qu'à la réponse ; un appel jeté par le débit de `Net` n'en a pas | `FeedbackController.luau:300-312` |
| B3 feedback : revient | `Close`, `IsOpen`, `wasOpen` et la fermeture à 1,5 s lisent `Enabled` ; cette dernière fermait aussi un écran rouvert | `:227-272`, `:448-490` |
| B4 cadre du tuto bloqué | un masque qui cache aussi le bouton visé fait passer `hideFocus` écran déjà éteint | `TutorialController.luau:900-915` |
| Dormant `UI_StarterPack` | comme B2, plus le compte à rebours et une fenêtre du même groupe ouverte par-dessus | `StarterPackOfferController.luau:130-152`, `:216-222`, `:336` |
| Dormant `UI_Poll` | comme B2, plus la fin du sondage | `PollController.luau:150-182`, `:226-235` |
| File des offres | `HideWhenClosed` croyait fermée une offre seulement cachée et donnait sa place | `UI/OfferGate.luau:105-114` |

Porte commune : `HudMask.FixesOn()`.

## Lecture des écrans restants (décrit seulement, aucun de ces fichiers touché)

Aucun P0. Pour les six : la seule façon trouvée de voir une fenêtre revenir seule est la ligne 2 ci-dessus. Aucun texte de modèle laissé
visible par le code dans ce qui est lu. Lus au code, pas joués. **Pas tout lu** : ouverture, fermeture, branchement et réapparition
seulement ; ni le remplissage des cartes de l'Index, ni le début de `SettingsController` et `SkillTreeController`, ni les sous-modules
`Admin/PanelV5`, `V6b`, `V7`, `PanelF2R`, `TargetBoosts`.

| Écran | Constat |
| --- | --- |
| `PurchasedCardController` (DEV seul) | **Le plus gênant, très rare** : un masque pris pendant les 0,16 s de sortie rend la carte avec `shownGui = nil` (`:209-216`) ; OK, fond et bouton B ne font alors plus rien jusqu'à l'achat suivant. Lignes 2 ou 3. Masque toujours rendu, erreurs comprises ; boutons branchés une fois |
| `IndexController` | v3, v4 et F2R : connexions coupées au rebranchement, anciens index éteints, cartes retirées après la sortie et reconstruites si on rouvre. Rien d'autre |
| `SettingsController` | glissement d'un curseur arrêté à la fermeture, défilement rendu. Rien |
| `SkillTreeController` | ne s'ouvre pas tant que `SkillTree.UpgradesList` est allumé. Rien |
| `UpgradesListController` | seul contrôleur sans `ChildAdded` pour son écran (`:975`) : recopié à la réapparition, il coûterait un appui perdu. N'arrive pas : `UI_Upgrades` a `ResetOnSpawn` et `Enabled` à faux dans la place DEV |
| Onglet Admin | P2, admins seuls : quand le serveur change les onglets permis, `bindTabs` est rappelé (`PanelV6.TabsAttribute`, dans `Start`) : le panneau revient au premier onglet, et chaque onglet est branché une fois de plus (sans effet visible, même page) |

Vérifié et sans action (réécrit en continu, ou déjà par `HudMask`) : `LockTrapController:176`, `GearController:142`,
`TutorialController:1464` et `:1541`, `TutorialV4Controller:2371`, `OfflineController:407`, `DisguiseController`, `TreadmillAdController`.
Risque faible, non corrigé : `InvisibleController:388`, `LockpickController:670` ; `PollController`, le minuteur garde l'ancienne copie
si l'écran est recopié (n'arrive pas : `ResetOnSpawn` faux).

## Vérifié automatiquement

- **Banc neuf** `correctifsecrans` (vrais `HudMask`, `Motion`, `OfferGate`, `AutoOffer` et les cinq contrôleurs) : 110 vérifications,
  0 échec (allumé 55, coupé 55). Sur la base `8f79323e` : 27 échecs allumé, 0 coupé (la passe coupée attend les défauts d'avant).
- **Mutants** : 13, un correctif retiré à chaque fois, 13 rouges (`CE_MUTANTS=1`). `packfin` n'était plus vu après un ajout : cas
  S9 et S10 écrits pour lui.
- **Typecheck A/B** : 28 / 1 des deux côtés, aucune erreur neuve, 0 require inconnu.
- **Bancs voisins** : 50 lancés, 32 verts. Les 18 autres rejoués sur `8f79323e` :
  - 16 rouges avec exactement les mêmes échecs que la base : `a105`, `a169`, `a197`, `a431`, `a465`, `l882`, `l894`, `lotl1612`, `tutoaudit`,
    `tutogift`, `tutoguide`, `tutohotbar`, `tutov3`, `tutov4`, `tutov5`, `tutov7` ;
  - `l805` : rouge de mon fait (faux Roblox sans `HudMask`), corrigé, vert ensuite (28 / 0) ;
  - `tutoreward2212` : pas lancé, son script n'est pas dans cette base (autre lot).
- Le dernier correctif (recherche de `HudMask` dans `FeedbackController`) est venu après ces 50 bancs : `feedback`, `l805` et `l467offres` rejoués dessus, verts.

Limite : le faux Roblox ne joue ni la mise en page ni les vraies durées de rendu.

## Suite (22/12, après fusion dans `integration-2212`, base `124f43a8`)

- `Motion.Close` (ligne 2 posée par le chef) : banc au vrai `Motion`, `PanelFocus` coupé puis allumé, interrupteur allumé et coupé. Masque
  arrivé pendant la sortie : la fenêtre ne revient pas, la suite `after` est jouée une fois. Rouverte pendant la sortie, avant ou après
  l'arrivée du masque : elle reste ouverte, et la suite de la fermeture annulée n'est pas jouée.
- Section 4 posée : `RobuxShop/ChanceView`, `RobuxShop/TrainingTiers`, `GiftController`, `AdminAnnouncementController` lisent `IsShown` et
  s'éteignent par `SetShown`, sous `ScreenFixes2212`. **Reste** : `UiFeelController:785`, laissé au chef.
- Retiré, rendu inutile par `Motion.Close` : la suite `SetShown` de `HelpInviteController.hide` et de `StarterPackOfferController.close`, et la
  surveillance de l'état `Closed` dans son minuteur. Leurs cas de banc restent, et rougissent avec le mutant `motion`.
- **Vérifié auto** : `correctifsecrans` 206 vérifications, 0 échec (103 allumé, 103 coupé) ; 15 mutants, 15 rouges, dont `motion`, `chances`,
  `paliers`, `cadeau`, `annonce` ; typecheck A/B 28 / 1, aucune erreur neuve.
- **Bancs voisins** : 29, comparés à `124f43a8` : 22 verts (`cadeau` au deuxième passage, 988 / 0 : le premier avait dépassé les 600 s,
  machine chargée) ; 7 rouges avec les mêmes échecs que la base : `a597`, `adminannonce`, `boutiquev26`, `catalogue950`, `l617`, `l885`,
  `oddsfix`.
- Limite : `adminannonce` s'arrête avant sa première vérification, sur la base aussi (« interrupteur pas coupé ») ; pour les annonces,
  la preuve vient de `adminannounce`, `fileannonces` et des cas A1 à A4 du banc neuf.
