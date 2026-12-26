# Liste fermée des sons de la sortie (26/12/2026)

**Lu, pas écouté.** Code : `origin/main` c25f50e6. Sons : place DEV, lus en Édition le 26/12, rien n'a été modifié.

- **135 sons** sont dans `Assets/Sounds`.
- **53 noms sont cherchés par le code et absents.** 26 sont dans une fonction allumée en PROD aujourd'hui. De ces 26, 21 n'ont pas de vrai repli (`Reward_Claim` en a un dans l'Index seulement) et 5 en ont un : `Guard_Notice`, `Gift_Unlock`, `Tab_Switch`, `UI_Error_InventoryFull`, `Vault_Land`.
- **La liste tient en 22 sons** : 9 déjà choisis (1, 2, 5, 6, 9, 10, 13, 14, 18), dont le 9 à licencier. **13 restent à choisir** (3, 4, 7, 8, 11, 12, 15, 16, 17, 19, 20, 21, 22).
- Les armes n'y sont pas : aucun son d'arme, jamais.

**PROD** : « oui » = allumé dans `Config/Features`. « après essai » = éteint aujourd'hui. Cantin veut tout sortir, et ce qui passe ses sept essais s'allume (L-1059).

## 1. Le tableau, du plus au moins important

| N° | Moment | Nom(s) exact(s) dans le jeu | Durée et ressenti | État | PROD |
|---|---|---|---|---|---|
| 1 | Je tape la vitre | `Glass_Hit` | 0,15 s, sec : elle va céder | **Validé**, posé | oui |
| 2 | La vitrine casse | `Glass_BreakShatter`. Même son : `Vault_Break` (absent), `HomeRun_Glass` (absent), `Throw_GlassBurst` | 0,5 à 1 s : libération | **À changer** : reprendre `Loading_GlassBreak` (111982274591381), validé au chargement. Aujourd'hui, 3 couches jouent ensemble : couper `Glass_BreakThud` et `Glass_BreakDebris` | oui (`HomeRun_Glass` : après essai) |
| 3 | L'alarme : je braque, ou on me braque | `Heist_Alarm` (absent), `TheftAlert_Siren` (posé) | motif de 2 s, 4 coups : urgence | **Refusé** (n° 5 et 6), à trouver. `TheftAlert_Siren` : jamais jugé, commence par 1,2 s de blanc | oui |
| 4 | Le vigile me repère | `Guard_Notice` | 0,25 s, une attaque : sursaut | **Absent**. Repli : `CameraRadar_Beep`. Le n° 7 n'a pas été entendu | oui |
| 5 | Je suis attrapé, par le vigile ou le policier | `Catch_Slam`, `Catch_Impact`, `Arrested_Grab` ; `HomeRun_Catch` (posé) | 0,05 à 0,2 s, puis du vide : c'est fini | **Validé** pour le policier (n° 10, 9113534108). À étendre aux trois autres | oui (policier : après essai) |
| 6 | Ouverture : l'index défile | Pas dans `Assets/Sounds` : `Roll0` à `Roll8` du film V29 | 0,07 s par cran : ça monte | **Validés** (tics I26), mais **DEV seulement** : voir partie 2 | non, PROD joue les anciens |
| 7 | Ouverture : l'objet se révèle | Pas dans `Assets/Sounds` : `Prize` du film V29 | 0,7 s, un accord : waouh. Un cran plus haut par rareté | **À trouver** | oui, avec le son du kit |
| 8 | Je ramène l'objet chez moi (aussi « YOU STOLE IT! ») | `Heist_Escape` | 0,8 s, motif chaud : ouf | **À changer** : le son posé n'est au plus fort qu'à 2,2 s | oui |
| 9 | J'encaisse sur ma plaque | `Cash_Pad` (repli `Cash_Collect`) | 0,3 s : le kaching | Style **validé**, fichier **sans licence**, à remplacer. Il monte déjà d'un cran par plaque (L-794) | oui |
| 10 | Je clique, je change d'onglet, un tic compte | `UI_Click`, `UI_Click_Classic` ; absents : `Tab_Switch`, `Wheel_Tick`, `Duel_Tick` | 0,04 s : net | **Validé** : 15675032796. Déjà posé sur `UI_Tuto_Check`, `Train_Tick`, `Unbox_OddsTick` ; à mettre sur les autres | oui (`Duel_Tick` : après essai) |
| 11 | J'achète, j'améliore, je réussis un test du verrou | `Shop_Buy`, `Unlock`, `UI_Success` | 0,2 à 0,3 s : c'est à moi | **À changer** : `Shop_Buy` a 0,5 s de blanc, `Unlock` et `UI_Success` sont trop aigus | oui |
| 12 | Je prends une récompense, une zone s'ouvre, l'hoverboard se débloque | Absents : `Reward_Claim`, `Tier_Up`, `Gift_Unlock`, `Tuto_Reward`, `Duel_Win`, `NightQuest_Win`. Posé : `Index_Reward` | 0,3 à 0,5 s, cordes pincées : cadeau | **Refusé** (n° 16, 22 et 23), à trouver | oui pour `Reward_Claim`, `Tier_Up`, `Gift_Unlock`, `Index_Reward` ; les autres après essai |
| 13 | C'est refusé, pas assez d'argent, sac plein, verrou raté | `UI_Deny` ; absents : `UI_Error_InventoryFull` (repli `UI_Deny`), `Duel_Lose`, `NightQuest_Lose` | 0,1 à 0,2 s : non, sans punir | **Validé** (n° 19, 15675055424), à poser | oui (les deux derniers : après essai) |
| 14 | J'entre dans une zone | `Zone_Enter` | 1 à 1,5 s : nouveau lieu | **Validé** (n° 18), posé | oui |
| 15 | Je pose l'objet sur le présentoir | `Place_Release` | 0,1 s, choc doux | **À changer** : le choc arrive environ 1 s trop tard. Régler la région de lecture peut suffire | oui |
| 16 | Je verrouille ma boutique | `Shop_Lock` | 0,2 s, un seul clac : protégé | **Absent**. Pas la clé du n° 23, refusée | oui |
| 17 | La nuit va tomber | `Night_Warning` | 0,5 à 1 s, une note grave : rentre | **Absent**. Le n° 46 n'a pas été jugé | oui |
| 18 | Home run : je vole | `HomeRun_Flight`, en boucle | le temps du vol, le code l'arrête | **Choisi** par Clément (tournoiement), pas publié | après essai |
| 19 | Police : la cage se ferme | `Police_Cage` | 0,4 s, lourd | **Absent**. Le n° 9 : aucune réponse notée | après essai |
| 20 | Un gros choc : le corps s'écrase, un météore tombe ou s'ouvre, le volcan explose, la caisse disco touche le sol | `HomeRun_Wall`, `HomeRun_Crash`, `Meteor_Impact`, `Meteor_Break`, `Volcano_Erupt`, `Event_CrateLand` | 0,3 s, dessin animé | **Absent**. Chute de corps refusée (n° 15). Les autres : pas jugés | `Event_CrateLand` oui ; les autres après essai |
| 21 | Le duel commence | `Duel_Start` | 0,5 s : face à face | **Absent**, pas jugé | après essai |
| 22 | Ça s'éteint : alarme en panne, boule disco | `Alarm_Broken`, `Event_DiscoEnd` | 0,5 à 0,8 s, ça descend | **Absent**. Le n° 38 n'a pas été jugé | disco oui, alarme après essai |

Pour les lignes 1 à 22, sauf la 6 et la 7 : **aucun code à écrire**, il suffit de poser ou de changer le son.

**Attention au n° 13** : ce fichier est aussi `Unbox_UpgradePop`, la joie de l'ancienne ouverture. Un même son ne doit pas dire « non » et « bravo » si cette ouverture sert encore de repli.

## 2. Ce qui demande du code à Cantin

| Quoi | Pourquoi | Où |
|---|---|---|
| **Les tics validés de l'ouverture (6) en PROD** | Le module refuse tout autre jeu que le DEV, et l'interrupteur est éteint en PROD. L'allumer ne suffit pas | `ShelfOpen/V29/Audio61.luau:4` ; `Features.luau:4684` (`UnboxAudio61`) |
| **La révélation (7)** | Les identifiants sont écrits dans le code, pas dans `Assets/Sounds` | `ShelfOpen/V29/Sons.luau` (`Prize`) ; en DEV, une valeur par rareté dans `SAS61AudioDev` |
| Le verrou se referme sur un voleur, sans écran de duel (PROD actuelle) | Aucun son cherché. Reprendre le 3 | `LockTrapController.luau` |
| « GET IT BACK » : on m'a volé, je peux racheter | Aucun son cherché. Reprendre le 3 ou rester muet, au choix de Clément | `TheftScreensController.luau` |
| Le fourgon blindé arrive | Son contrôleur ne joue que l'explosion. Le camion a klaxon et freins. Le film commun a un choc et une alarme : à vérifier en jeu pour le fourgon | `ArmoredVanController.luau:596` ; `Truck/Scene.luau:451` |
| Le serrurier de l'antivol | Pas encore branché (L-1046) | — |

## 3. Ce qui reste muet exprès

### Décidé par Clément
- **Toutes les armes.** Aujourd'hui elles sonnent encore. À mettre à volume 0, sans supprimer l'objet : `HitWindow_Impact`, `HitWindowHeavy_Impact`, `SwingBat_Impact`, `SwingBat_Hit`, `Batte_Coup`, `Throw_Hit`.
  - `Batte_Coup` a été posé aujourd'hui (v3108) et la batte n° 3 avait été choisie le 22/12 : **le faire confirmer**.
  - `HomeRun_Launch` (absent) est aussi un coup de batte. Laissé absent, le film garde le vrai coup : le volume 0 le coupe.
  - Ne pas créer le dossier `Weapons`.
- **Sons refusés, moment laissé muet** : ronflement (`Guard_Snore`, n° 34), pastille (`Badge_Pop`, n° 20), cri des passants (`Passerby_Shout`, n° 35), début d'événement (`Event_Start`, n° 36), coffre géant qui tombe (`Vault_Land`, n° 32).
  - **`Crowd_Shout`, dans le jeu, est le fichier refusé au n° 35** (9114015614) : à couper aussi.
  - `Vault_Land` absent n'est pas muet : le repli `SFX_TruckHit` joue.
- **Sifflotement du vigile** : `Guard_Hum_1` à `_3`, interrupteur coupé partout.
- **Billets** : `Cash_Whoosh`, `Cash_Tick`, animation coupée.

### Proposé par la recette, à confirmer d'un mot
- **Écran** : `NextPurchase_Pop`, `Index_New`, `Item_Remove`.
- **Les autres** : `Heist_ServerWin`, `Repair_Hammer`. Clément avait décrit « juste un ding » pour `Heist_ServerWin`.
- **Événements** : `Event_CloverStart`, `Event_MoneyStart`, `Event_Storm`, `Volcano_Rumble`, `Volcano_End`.
- **Home run** : `HomeRun_Star`, pas de bon son trouvé.
- **Poursuite** : `Chase_Heartbeat` et `Heist_Breath` jouent aujourd'hui sous la musique. Clément n'aime pas « les sons de derrière » : à couper s'il confirme.

### Fonctions éteintes en PROD et en DEV
`Hazard_Warn`, `Trap_Door`.

## 4. À part : les musiques d'événement manquent
La recette dit que l'image et la musique suffisent pour les événements. **Or aucune `MUS_Event_*` n'est dans la place**, et l'affichage qui les lance est allumé en PROD (`EventDisplay`). La musique de fond continue donc.
- Cinq ont un candidat mesuré, pas écouté : `Cloverfall` 1843910026, `MoneyRain` 1846443011, `SpeedStorm` 80257380636383, `Disco` 1841268474, `MeteorShower` 1842960025.
- `SaleNight` : 9047190316, pas mesuré. `ItemRain` : rien.
- `MUS_Event_Van` est dans la note du 25/12, mais je n'ai pas trouvé ce nom dans le code.

Le code sait jouer des ambiances de zone (attribut `PlayAt`) : aucun `Sound` n'est posé dans la map.

## 5. Posés, jamais jugés, on n'y touche pas
Prise de l'objet (`Heist_Grab`, `Grab_Grab`), sifflet et radio du vigile, camion (6 sons), nuit (`Night_Start`, `Night_End`, `Night_WallRise`, `Shutter_Close`), hors ligne (`Offline_Claim`), bulles du tapis, `UI_Open`, `UI_Close`, `UI_Equip`, `UI_Hover`. Ils sonnent aujourd'hui et ne bloquent pas la sortie.

## 6. Les 53 noms absents, avec leur place dans le code
Chemins depuis `src/client/Controllers/`, sauf mention. **P** = fonction allumée en PROD, **D** = DEV seulement, **–** = éteinte partout. L'interrupteur commun `MomentSounds` est allumé en PROD et en DEV.

| Noms | Où | État |
|---|---|---|
| `Heist_Alarm` | `ShatterController:1231` | P |
| `Guard_Notice` | `shared/Config/Guards:467` | P, repli `CameraRadar_Beep` |
| `Guard_Snore` | `GuardLifeController:56` | P |
| `Guard_Hum_1`, `_2`, `_3` | `shared/Config/Guards:543` | – (`GuardWhistleSound`) |
| `Reward_Claim` | `CodeController:115`, `IndexController:1292`, `QuestController:288`, `RewardsController:901`, `WheelController:722` | P, repli `Index_Reward` dans l'Index |
| `Tier_Up` | `TreadmillGoalController:910` | P |
| `Gift_Unlock` | `UnboxController:413` | P, repli `UI_Success` |
| `Tuto_Reward` | `UI/TutoReward:408` | D (`TutoRewardScreen`), repli `UI_Open` |
| `Tab_Switch` | `UI/Motion:1573` | P, repli : le clic |
| `Wheel_Tick` | `WheelController:714` | P |
| `UI_Error_InventoryFull` | `shared/InventoryFullAlert:30` | P, repli `UI_Deny` |
| `Shop_Lock` | `ShopLockController:266` | P |
| `Badge_Pop` | `shared/AlertBadge:36` | P |
| `NextPurchase_Pop` | `UnlockBannerController:760` | P |
| `Index_New` | `IndexController:3300` | P |
| `Item_Remove` | `UI/MomentCues:98` | P |
| `Heist_ServerWin` | `ServerWinController:31` | P |
| `Passerby_Shout` | `shared/Config/Passerby:116` | P |
| `Repair_Hammer` | `WindowRepairController:163` | P |
| `Night_Warning` | `HudController:768` | P |
| `Vault_Break` | `shared/Config/Shatter:362` | P |
| `Vault_Land` | `FortuneTowerController:285` | P, repli `SFX_TruckHit` |
| `Event_Start` | `EventTop/StartSound:30` | P |
| `Event_CloverStart`, `Event_MoneyStart`, `Event_Storm`, `Event_DiscoEnd` | `EventThemeController:97` et `:99` | P, lancés par l'admin |
| `Event_CrateLand` | `EventDecorController:49` | P, événement disco |
| `Volcano_Rumble`, `Volcano_Erupt`, `Meteor_Impact`, `Meteor_Break` | `EventDecor/VolcanoScene:95`, `:100`, `:86`, `:310` | D (`EventVolcano`) |
| `Volcano_End` | `EventDecorController:50` | D (`EventVolcano`) |
| `Duel_Start`, `Duel_Win`, `Duel_Lose`, `Duel_Tick` | `LockDuelController:333`, `:161`, `:203` | D (`LockDuelIntro`) |
| `Alarm_Broken`, `NightQuest_Win`, `NightQuest_Lose` | `NightQuestController:41` | D (`NightQuests`) |
| `HomeRun_Launch`, `_Flight`, `_Glass`, `_Wall`, `_Star`, `_Crash` | `shared/Cutscene/Sounds:33`, `:86`, `:104`, `:108` | D (`HomeRunScene`) |
| `Police_Cage` | `shared/Cutscene/Sounds:117` | D (`PoliceScene`) |
| `Hazard_Warn` | `StoreHazardController:64` | – (`StoreHazards`) |
| `Trap_Door` | `shared/Config/Traps:121` | – (`Traps`) |
| `Cash_Whoosh`, `Cash_Tick` | `shared/Config/UiMotion:1090` et `:1092` | – (animation coupée) |

Non comptés dans les 53 : les coups d'armes `Weapons/<Id>_Hit` et les musiques `MUS_Event_*`.
