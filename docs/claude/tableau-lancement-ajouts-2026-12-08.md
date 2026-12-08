# Lignes à ajouter au tableau de lancement (proposition du 08/12/2026)

À appliquer par le chef (relancer `tools/ironix/tableau-lancement.py` suffit à faire apparaître les lignes ; ce fichier donne le contenu à relire et les décisions à prendre). Aucune ligne n'est cochée : la colonne **Au lancement ?** est vide pour Clément et Cantin. Dans **Remarque**, la partie « V0 chef : » est ma proposition ; Clément ou Cantin l'efface en remplissant la colonne.

Source : `NotInTable` de `src/shared/Config/LaunchProfile.luau:253` (21 interrupteurs lus comme en PROD tant qu'ils ne sont pas dans le tableau), plus les 2 des 3 « absentes » du plan 3.5 qui manquent encore (`StoreNoLateEntry`, `GuardConeEdgeFix`). La 3e, `TrainingTiersNoX2`, **n'existe plus** (retirée avec L-644, `Features.luau:1240`) : aucune ligne. `LockpickOnOpen` (annoncé par le plan 3.5 « quand il arrive ») est dans `NotInTable` : ligne ajoutée, V0 non. **23 lignes** : 21 + 2.

Rappel des groupes : C = éteinte en PROD, allumée en DEV, au moins un test ouvert ; E = même chose, aucun test ouvert ; D = éteinte partout.

## C. Éteintes en PROD, allumées en DEV, au moins un test humain encore ouvert — 13 lignes

### Braquage, poursuite, couloir

| Au lancement ? | Fonction | Ce que ça fait | PROD | DEV | Tests ouverts | Hors liste | Lignes L- | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
|  | `StoreNoLateEntry` (+ `StoreNoLateEntryDev`) | Après les 10 s du chrono, plus personne n'entre dans un magasin PNJ, même vitrine cassée | non | oui | T-607 | — | L-616, L-618, L-635, L-637 | V0 chef : oui. À allumer avec `SingleChaser` et `StoreStealth` (sans lui, un joueur faible entre derrière un joueur fort et repart sans poursuite). Réponse C de Clément à L-618, accord de Cantin le 07/12. |
|  | `GuardConeEdgeFix` (+ `GuardConeEdgeFixDev`) | Le vigile garde un peu de portée au bout du cône et surveille aussi le joueur sur le seuil de la vitrine | non | oui | T-608 | T-604 | — | V0 chef : oui, après T-608. À allumer avec `GuardAlert` et `GuardConeMatch`. Correctif demandé par Cantin le 07/12 (« oui les 2 »). |
|  | `ChaseIntercept` (+ `ChaseInterceptDev`) | Quand le voleur fait demi-tour, le vigile vient à sa rencontre par un pas de côté borné au lieu de courir derrière lui | non | oui | T-611 | — | — | V0 chef : oui, comme repli. À allumer avec `ChaseV3`. Remplacé par `ChaseCloseIntercept` quand celui-ci est allumé (il reste la base si l'autre est coupé) ; T-611 est à réécrire pour la version à courte distance. |
|  | `ChaseStopCatch` (+ `ChaseStopCatchDev`) | Quand le voleur s'arrête, le vigile finit sa charge et l'attrape au contact visible, au lieu d'attendre le retard de ping | non | oui | T-611 | — | — | V0 chef : oui. À allumer avec `ChaseV3`. Recoupe `ChaseCloseIntercept` (charge jusqu'au contact), les deux ne se gênent pas. |
|  | `ChaseFaceThief` (+ `ChaseFaceThiefDev`) | Pendant la poursuite, le corps du vigile regarde toujours le joueur poursuivi (visuel seulement, trajectoire inchangée) | non | oui | T-624 | — | — | V0 chef : oui. À allumer avec `ChaseV3` ; marche seul. Demande de Cantin après T-619 (le vigile courait à 90°). |
|  | `GuardLostSearch` (+ `GuardLostSearchDev`) | Le vigile qui perd le joueur de vue court au dernier endroit vu, cherche sur place, puis abandonne | non | oui | T-624 | T-614 | — | V0 chef : oui. À allumer avec `GuardNoticeTrot` (déjà « oui ») ; `GuardSignsV2` en change les signes. |
|  | `GuardStoreCatch` (+ `GuardStoreCatchDev`) | Dans le magasin, le vigile qui repère un joueur sans objet court droit sur lui et l'attrape : ragdoll puis sortie, rien à perdre | non | oui | T-624 | — | — | V0 chef : oui. À allumer avec `GuardNoticeTrot`, `GuardLostSearch` et `StoreStealth`. |

### Interface et effets

| Au lancement ? | Fonction | Ce que ça fait | PROD | DEV | Tests ouverts | Hors liste | Lignes L- | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
|  | `VanHitSound` (+ `VanHitSoundDev`) | Chaque coup sur le fourgon blindé joue le son des coups sur le camion, plus aigu quand ses PV baissent | non | oui | T-628 | — | — | V0 chef : oui. À allumer avec le fourgon blindé (`ArmoredVanV2`) ; sans lui, rien à entendre. Son déjà livré (`SFX_TruckHit`). |
|  | `TreadmillRhythm` (+ `TreadmillRhythmDev`) | Sur le tapis, le multiplicateur se voit dans la cadence des gains, les foulées et un « ×N » près du compteur | non | oui | T-626 | — | — | V0 chef : oui. Marche seul ; à juger avec `TreadmillGainPops` et `TreadmillSignShown` (mêmes bulles). Crédits du serveur inchangés. |
|  | `UnboxSmokeClear` (+ `UnboxSmokeClearDev`) | À l'ouverture d'un colis, la fumée de l'éclatement dégage le centre dès le premier objet du défilement | non | oui | T-629 | — | — | V0 chef : oui. À allumer avec `UnboxItemRoll` et `UnboxV5` ; sans le défilement, rien à dégager. Décoratif et local. |
|  | `UnboxHideOthers` (+ `UnboxHideOthersDev`) | Pendant l'ouverture, l'ouvreur ne voit plus les vigiles, les autres joueurs ni les témoins proches (chez lui seulement) | non | oui | T-629 | — | — | V0 chef : oui. À allumer avec `UnboxV5`. Local, rien côté serveur ; un vigile qui le repère réapparaît aussitôt. |
|  | `SoundPass` (+ `SoundPassDev`) | Passe son : son d'arbre acheté, son de succès au tuto et aux notifications, limite de répétition ; la musique ne bouge plus à l'ouverture (réglages `MusicDuck` et `MusicSilence` coupés le 08/12) | non | oui | T-627 | — | L-651 | V0 chef : oui. Marche seul ; sons déjà livrés (16 sons encore absents de Studio, L-651, ne bloquent pas). |

### Autres (absentes de la fiche du 27/11)

| Au lancement ? | Fonction | Ce que ça fait | PROD | DEV | Tests ouverts | Hors liste | Lignes L- | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
|  | `LockpickOnOpen` (+ `LockpickOnOpenDev`) | Le crochetage se joue pendant l'ouverture du colis : chaque test de précision réussi ajoute +1,5 de luck, +6 au plus ; remplace le crochetage de l'objet sous antivol | non | oui | T-612 | T-576 | L-604, L-621, L-637 | V0 chef : non (comme `Lockpick` : « au lancement : non », L-637). À allumer avec `Lockpick` éteint (il le remplace) ; l'écran `UI_Lockpick` de Clément n'est pas fait (L-621) ; T-612 gelé. |

## E. Éteintes en PROD, allumées en DEV, aucun test relié — 9 lignes

### Braquage, poursuite, couloir

| Au lancement ? | Fonction | Ce que ça fait | PROD | DEV | Tests ouverts | Hors liste | Lignes L- | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
|  | `ChaseCloseIntercept` (+ `ChaseCloseInterceptDev`) | Poursuite à courte distance : dès que le voleur tourne ou s'arrête, le vigile vise le point où il sera et le coupe, sans plafond de largeur | non | oui | — | T-619 | — | V0 chef : oui (T-619 passé, Cantin 07/12 soir). À allumer avec `ChaseV3` et `ChaseCloseSmooth` ; REMPLACE `ChaseIntercept`. Le test T-611 est à réécrire pour lui. |
|  | `ChaseCloseSmooth` (+ `ChaseCloseSmoothDev`) | Avec `ChaseCloseIntercept` : un petit zigzag ne fait plus pivoter le vigile ni freiner puis repartir | non | oui | — | — | — | V0 chef : oui. Dépend de `ChaseCloseIntercept` (sans lui, aucun effet). Aucun test : à couvrir par la ligne « vigile 08/12 soir » (tri-tests, 5.3). |
|  | `GuardNoticeTrot2x` (+ `GuardNoticeTrot2xDev`) | Le vigile de ronde court 2 fois plus vite quand il t'a repéré et te suit jusqu'à 70 studs, sauf ligne de vue coupée plus de 1,5 s | non | oui | — | T-614 | — | V0 chef : oui. Dépend de `GuardNoticeTrot` (« oui »). T-614 est remplacé par T-624 ; le trot à 18 a été vu par Cantin à T-604. |
|  | `GuardStateReadable` (+ `GuardStateReadableDev`) | L'état du vigile se lit par joueur (« ? » qui sursaute, contour, lampe qui vise le joueur, tache coupée aux meubles) | non | oui | — | T-613 | — | V0 chef : oui pour la lampe et la tache, mais `GuardSignsV2` remplace ses signes (« ? »). À décider avec lui. À allumer avec `GuardAlert` et `StoreStealth`. |
|  | `GuardSignsV2` (+ `GuardSignsV2Dev`) | Signes du vigile de ronde : loupe quand il cherche, « ! » dès qu'il te voit, « ? » rouge qui se vide quand il t'a perdu | non | oui | — | — | — | V0 chef : oui. À allumer avec `GuardStoreCatch`, `GuardLostSearch` et `StoreStealth` ; remplace `GuardStateReadable` pour les signes. Aucun test : ligne « vigile 08/12 soir » à écrire. |
|  | `GuardRunUnstick` (+ `GuardRunUnstickDev`) | Le vigile qui court vers un joueur repéré contourne l'étagère qui le bloque au lieu de rester collé | non | oui | — | — | — | V0 chef : oui. Dépend de `GuardStoreCatch` (la course). Aucun test : ligne « vigile 08/12 soir ». |
|  | `GuardStoreExitStop` (+ `GuardStoreExitStopDev`) | Un joueur sans objet attrapé ou cherché par le vigile : dès qu'il a passé la porte, le vigile s'arrête, rentre et reprend sa ronde (ni épuisement ni recherche dehors) | non | oui | — | — | — | V0 chef : oui. Dépend de `GuardStoreCatch` et `GuardLostSearch`. Aucun test : ligne « vigile 08/12 soir ». |
|  | `GuardReturnSmooth` (+ `GuardReturnSmoothDev`) | Le vigile qui revient à sa réserve après une capture dehors ne saccade plus (sa vue du but qui clignote ne l'arrête plus) | non | oui | — | — | — | V0 chef : oui. Marche seul. Aucun test : à ajouter à T-593 ou à la ligne « vigile 08/12 soir ». |

### Économie, progression, récompenses

| Au lancement ? | Fonction | Ce que ça fait | PROD | DEV | Tests ouverts | Hors liste | Lignes L- | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
|  | `AurasRemoved` (+ `AurasRemovedDev`) | Les auras sont retirées du jeu : plus d'aura achetable ni équipable, leur bonus passe sur les armes de chaque zone (et leur prix sur l'arme du kit) ; boutique d'auras sur l'onglet Trails | non | oui | — | T-620, T-622 | L-645, L-647 | V0 chef : oui (Cantin 07/12 : « ok, retirer »). À allumer avec `EconomyBT` et `WeaponsV2` (table 2) : la compensation vient de `Config/AuraMerge`. Rend sans objet `AuraCarryMode` et les tests T-141, T-461, T-526, T-616 ; garde les trails (`ClientCosmetics`). **Décision à poser clairement : aujourd'hui `AuraCarryMode` est « oui » dans le tableau.** |

## D. Éteinte partout (DEV compris) — 1 ligne

| Au lancement ? | Fonction | Ce que ça fait | PROD | DEV | Tests ouverts | Hors liste | Lignes L- | Remarque |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
|  | `SeenEdgeSignal` (+ `SeenEdgeSignalDev`) | Un liseré au bord de l'écran tant que le vigile te voit, toi (état « vu »), même si un autre joueur est dans le magasin | non | non | — | — | — | V0 chef : non. Éteinte partout : Cantin l'allume lui-même pour essayer (`/feature SeenEdgeSignalDev on`) ; version grise du code, pas de design de Clément. À allumer avec `GuardStateReadable`. Aucun test. |

## Total et vérification

| Groupe | Lignes |
| --- | --- |
| C (avec test ouvert) | 13 : `StoreNoLateEntry`, `GuardConeEdgeFix`, `ChaseIntercept`, `ChaseStopCatch`, `ChaseFaceThief`, `GuardLostSearch`, `GuardStoreCatch`, `VanHitSound`, `TreadmillRhythm`, `UnboxSmokeClear`, `UnboxHideOthers`, `SoundPass`, `LockpickOnOpen` |
| E (sans test) | 9 : `ChaseCloseIntercept`, `ChaseCloseSmooth`, `GuardNoticeTrot2x`, `GuardStateReadable`, `GuardSignsV2`, `GuardRunUnstick`, `GuardStoreExitStop`, `GuardReturnSmooth`, `AurasRemoved` |
| D (éteinte partout) | 1 : `SeenEdgeSignal` |
| **Total** | **23** (21 de `NotInTable` + `StoreNoLateEntry` + `GuardConeEdgeFix`) |

Après l'ajout : le tableau passe de 198 à 221 fonctions ; relancer `perl tools/ironix/profil-lancement.pl` pour que `NotInTable` retombe à 0 et que `StoreNoLateEntry` et `GuardConeEdgeFix` ne soient plus des « ajouts » du fichier d'exceptions.

## Décisions que ces lignes posent à Clément et à Cantin

1. **`AurasRemoved`** : oui ou non. Oui rend `AuraCarryMode` sans objet et change les armes (compensation) : à décider avant la séance E.
2. **`GuardSignsV2` contre `GuardStateReadable`** : le premier remplace les signes du second ; garder les deux allumés, ou seulement la lampe de `GuardStateReadable` ?
3. **`ChaseIntercept` / `ChaseCloseIntercept`** : garder les deux (repli) ou seulement le second.
4. **`LockpickOnOpen`** : V0 non ; si Clément le veut au lancement, il faut `UI_Lockpick` (L-621) et la réécriture de T-612.
5. **`SeenEdgeSignal`** : reste éteint ; Cantin l'essaie quand il veut.
