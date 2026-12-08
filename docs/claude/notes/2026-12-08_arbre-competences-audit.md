# Arbre de compétences : audit du 08/12 et proposition d'arbre révisé (V0)

Demande de Cantin (08/12) : « on voit un +0% de partout », caméras à revoir (la notification de vol existe déjà de base), deux « offline time » au lieu d'un, « les walls, ça n'existe plus », « il faut revoir pratiquement tout ».

Sources lues : `src/shared/Config/SkillTree.luau`, `SkillTreeService.luau`, `SkillTreeController.luau` (+ `SkillTree/Fx`, `Nav`), `Contract/UI.luau`, les services touchés (WindowService, PvPService, ShopWallsService, ShopDefenseService, TrapService, PotionService, OfflineService/`Config/Offline`, `Shared/OpenLuck`, DisguiseService), `Config/Features`, `Config/Economy`, section 0 du doc partagé (rev 544). **Rien n'a été vérifié dans Studio** : un Play de Cantin était en cours sur le DEV, on n'y a pas touché. Les numéros de ligne sont ceux de la branche de ce travail.

Prix : PROD = table 1 (`Config/Economy` TABLE_1, les nombres de `Config/SkillTree`) ; DEV = table 2 « poids V2 » (`EconomyBTDev` et `WeightIncomeV2Dev` allumés, `WEIGHT_V2_PRICES.SkillPrices`).

## 0. Ce qui prend de l'argent pour rien

**Walls, niveaux 2 à 4** (`SkillTree.luau:149`, `Coded = 4` sans interrupteur : achetable partout). Seul effet en jeu : `PlotVisuals.Walls` (ligne 498) montre `Stage_3/Walls` du gabarit de boutique dès **Walls 1**, à partir du niveau 3 de la boutique (ShopWallsService). Les attributs `ShowFromWalls` / `HideFromWalls`, qui feraient changer quelque chose aux niveaux 2 à 4, ne sont posés sur aucune pièce d'après le code et les scripts de Clément du dépôt (seul `Stage_2/Murets_Sides` a `HideFromWalls = 1`). Depuis L-163 (14/11), Walls ne touche plus à la porte.
- Scénario : un joueur achète Walls 1, puis 2, 3, 4. Après le niveau 1, rien ne change. En PROD (pièges éteints), il paie 8 300 + 120 000 + 1 600 000 $ pour rien ; en DEV, Walls 2 ouvre la tuile Traps, mais Walls 3 et 4 (18 M + 79 B) ne font rien.
- Si `Stage_3/Walls` n'est plus dans le gabarit actuel de la boutique (la boutique a été refaite depuis), **Walls 1 ne fait rien non plus**. À vérifier dans Studio (dossier `ServerStorage/Assets/.../PLOT_Shop/Stage_3/Walls`).

À vérifier, pas prouvé : **Potion Luck et Potion Time**. Les potions apparaissent seulement sur des pièces nommées `Street` du couloir (PotionService). Si les zones refaites (zone 1 « marché »…) n'ont plus de `Street`, aucune potion n'apparaît et ces deux nœuds ne servent à rien.

## 1. Cause du « +0% » et correctif

- Clément a ajouté le 24/11 un TextLabel `Info.Gain` dans chaque tuile (`tools/clement/ui_arbre_gain_tuiles.luau:60`, texte d'exemple `"+0%"`, L-412). Le code ne l'a jamais écrit (L-412 et sa relance L-531 étaient encore « À faire ») : le texte d'exemple reste affiché sur toutes les tuiles.
- Correctif, derrière `Features.SkillTreeBonusText` (PROD, false) / `SkillTreeBonusTextDev` (true) :
  - `Config/SkillTree.luau` : `BonusKind` sur chaque compétence, et `Bonus[n]` calculé à la fin du fichier, du niveau 0 au niveau max, avec `Effects[n]` (la valeur que le serveur applique, `SkillTreeService.GetEffect`) et les bases de Config (`Balance.Window.RegenPerSecond`, `Lock.BaseDuration`).
  - `SkillTreeController.luau` : `gain = Info.Gain` (ligne 695), écrit dans `refreshTile` (ligne 373) avec `Bonus[niveau]` quand l'interrupteur est allumé (ligne 288). Éteint : le texte de Clément n'est pas touché.
- Choix au niveau 0 : « +0 » dans l'unité du nœud (« +0 hits », « +0 min ») : c'est ce que Cantin a dit (« le +0% pour un niveau 0, c'est normal »). Exceptions : « ×1 luck » pour un facteur (la chance s'affiche partout en « ×N LUCK ») et « off » pour un effet qui n'est pas un nombre.
- Textes : Reinforced Door « +8 hits » à « +40 hits » ; Door Repair « +1%/s » à « +5%/s » ; Lock « +15s », « +30s » ; Potion Luck « +25% potions » à « +100% potions » ; Potion Time « +25% time », « +50% time » ; Box Luck « ×1.1 luck » à « ×1.5 luck » ; Traps « +1 trap » à « +4 traps » ; Offline Time « +30 min » ; Cameras, Guards, Door Guard, Fitting Room, Walls : leur `Labels[n]` (« hit alert », « speed 20 », « push/4s », « 60s disguise », « wall 1/4 »).

## 2. Audit, nœud par nœud

Colonnes : ce que la tuile affiche (nom, `Labels`, phrase) ; ce que fait le code ; s'il double autre chose ; le bonus écrit dans `Info.Gain` (nouveau) ; verdict.

### Branche « porte » (centre)

| Nœud (tuile) | Affiche | Effet réel (code) | Existe encore ? Doublon ? | Bonus (Gain) | Verdict |
| --- | --- | --- | --- | --- | --- |
| GlassThickness « Reinforced Door » (`Tile_Glass`), 5 niv. ; PROD 1,9K / 9,6K / 88K / 630K / 6M ; DEV 2,6K / 140K / 7,7M / 6,1B / 9T | « 40 hits » → « 80 hits » ; « Your shop door takes more hits before it breaks. » | Coups de la porte = `PvP.DoorHits` (40) + `Effects[n]` (+8 par niveau) : `SkillTreeService.luau:449`, `WindowService.luau:390`. Looks `Look_0` à `Look_5` de Clément (ShopWallsService) | Oui. Pas de doublon | « +8 hits » … « +40 hits » | **Garder** |
| Curtain « Lock » (`Tile_Curtain`), 2 niv., Rebirth 1, après Reinforced Door 1 ; PROD 2,6K / 27K ; DEV 3,5K / 1,8M | « 30s » → « 60s » ; « Lock your shop door… Recharges in 120s. » | Verrou de la porte : 30 s offertes sans achat, puis `Effects[n]` (45, 60 s), recharge 120 s : `SkillTreeService.luau:396-429` | Oui (bouton de verrou, ShopLockController) | « +15s », « +30s » | **Garder** ; corriger le nom de tuile (« Curtain » dans Config, « Lock » à l'écran : `Tile_Curtain` peut garder son nom) |

### Branche « réparation et hors ligne »

| Nœud (tuile) | Affiche | Effet réel (code) | Existe encore ? Doublon ? | Bonus (Gain) | Verdict |
| --- | --- | --- | --- | --- | --- |
| GlassRegen « Door Repair » (`Tile_GlassRegen`), 5 niv. ; PROD 2,6K / 15K / 100K / 630K / 5M ; DEV 3,5K / 1,1M / 11M / 6,1B / 5T | « 3%/s » → « 8%/s » ; « Your door repairs itself faster once nobody has hit it for 3s. » | Réparation `Effects[n]` (4 à 8 %) au lieu de `Balance.Window.RegenPerSecond` (3 %) : `SkillTreeService.luau:453`, `WindowService.luau:403` | Oui. Pas de doublon | « +1%/s » … « +5%/s » | **Garder** |
| OfflineTime1 « Offline Time » (`Tile_OfflineTime1`, facultative), 1 niv., après Door Repair 1 ; PROD 250K ; DEV 98M | « 2h max » → « 2h30 max » (DEV) | +`Offline.SkillBonusHours` (0,5 h) au plafond hors ligne : `Config/Offline.luau:57-69`, OfflineService. Achetable avec `SkillOfflineTime(Dev)` | Oui. **Doublon : OfflineTime2 fait exactement la même chose**, sur une autre tuile | « +30 min » | **Fusionner** avec OfflineTime2 |
| OfflineTime2 « Offline Time 2 » (`Tile_OfflineTime2`, facultative), 1 niv., après OfflineTime1 ; PROD 2,5M ; DEV 200T | « 2h30 max » → « 3h max » | Idem, +0,5 h | Doublon d'OfflineTime1 (c'est la remarque de Cantin : « améliorer le offline time se fait à deux endroits ») | « +30 min » | **Fusionner** : un seul nœud « Offline Time » à 2 niveaux |

### Branche « murs et pièges »

| Nœud (tuile) | Affiche | Effet réel (code) | Existe encore ? Doublon ? | Bonus (Gain) | Verdict |
| --- | --- | --- | --- | --- | --- |
| Walls (`Tile_ShopLevel`, nom proposé `Tile_Walls`), 4 niv. ; PROD 1,3K / 8,3K / 120K / 1,6M ; DEV 1,7K / 60K / 18M / 79B | « wall 1/4 » … « wall 4/4 » ; « Builds walls around your shop… Looks only. » | Décor seul : `Stage_3/Walls` montré dès Walls 1 (`SkillTree.luau:498`, ShopWallsService) ; niveaux 2 à 4 sans effet (voir section 0). Sert aussi de porte d'entrée à Traps (Walls 2) | Selon Cantin, n'existe plus. Achetable sans interrupteur | « wall n/4 » | **Retirer** (rembourser, voir section 4) ; si `Stage_3/Walls` existe encore, le montrer toujours (retirer `PlotVisuals.Walls`) |
| Traps (`Tile_Next1`), 4 niv., Rebirth 4, après Walls 2 ; PROD 27K / 180K / 1,1M / 9,9M ; DEV 1,8M / 56M / 31B / 43T | « 0 traps » → « 4 traps » ; « Sets traps in your shop that stop thieves. » | `Effects[n]` pièges posés sur `TrapSlot_01..0n` (TrapService) ; `Traps` éteint en PROD, `TrapsDev` allumé | Oui en DEV. Pas de doublon. Dépend de Walls, retiré | « +1 trap » … « +4 traps » | **Corriger** : nouveau parent (proposé : Reinforced Door 2, à fixer par Cantin) |

### Branche « sécurité »

| Nœud (tuile) | Affiche | Effet réel (code) | Existe encore ? Doublon ? | Bonus (Gain) | Verdict |
| --- | --- | --- | --- | --- | --- |
| Cameras (`Tile_Cameras`), 3 niv. ; PROD 980 / 5,3K / 100K ; DEV 1,3K / 9,3K / 11M | « hit alert », « 30s x-ray », « 30s radar » | N1 : Notify « Your cameras spotted X hitting your shop door! » au 1er coup (`SkillTreeService.luau:364`) ; N2 : voleur surligné 30 s (CameraSpotted, CameraAlertController) ; N3 : rouge vif et radar (`CameraRadar(Dev)`). Tuile entière avec `Cameras(Dev)` (PROD : « Soon ») ; montre aussi le décor `Stage_5/Cameras`, `Security`, `Alarm` (`SkillTree.luau:493-495`) | **Double la base** : quand la porte casse, la victime reçoit déjà l'alarme (`PvPService.luau:2049`) et l'alerte d'intrusion (bannière « X IS STEALING YOUR SHOP! », sirène, flèche, surbrillance : `PvPService.luau:955-1015`). N1 ne gagne que quelques secondes (40 coups à 5 par seconde) ; N2 répète la surbrillance | « hit alert », « 30s x-ray », « 30s radar » | **Retirer** (V0) ; garder le décor de caméras toujours visible (retirer les 3 lignes de `PlotVisuals`) |
| Bodyguards « Guards » (`Tile_Guards`), 5 niv. ; PROD 3,8K … 160M | « speed 20 » … « speed 52 » | Agent dans la boutique (ShopDefenseService) ; `Bodyguards` et `BodyguardsDev` éteints : « Soon » partout depuis a515 (27/11, L-488 : retiré de la V1) | Codé, jamais achetable | « speed n » | **Retirer de l'arbre** (cacher la tuile) tant qu'il est hors V1 |
| DoorGuard « Door Guard » (`Tile_DoorGuard`), 1 niv., Rebirth 3, après Guards 1 ; PROD 530K | « push/4s » | Garde à la porte (ShopDefenseService) ; `DoorGuard(Dev)` éteints : « Soon » partout | Retiré (L-366, L-488) mais la tuile reste | « push/4s » | **Retirer de l'arbre** |

### Branche « chance »

| Nœud (tuile) | Affiche | Effet réel (code) | Existe encore ? Doublon ? | Bonus (Gain) | Verdict |
| --- | --- | --- | --- | --- | --- |
| PotionLuck (`Tile_PotionLuck`), 3 niv. ; PROD 1,7K / 12K / 150K ; DEV 2,3K / 480K / 34M | « +25% potions » … « +100% potions » | Délai entre deux potions × `Effects[n]` (0,8 ; 0,65 ; 0,5) : `PotionService.luau:546` | Oui (potions Money, Invisibility, Strength ; la potion Speed est retirée depuis le 14/11, la Strength quitte la roue le 07/12). Voir section 0 (`Street`) | « +25% potions » … | **Garder**, vérifier que les potions apparaissent dans la map actuelle |
| PotionTime (`Tile_PotionTime`), 2 niv., Rebirth 2 ; PROD 3,8K / 49K ; DEV 5,6K / 4,6M | « ×1 » → « ×1.5 » | Durée d'un effet × `Effects[n]` (`PotionService.luau:237`) | Oui | « +25% time », « +50% time » | **Garder** (même réserve) |
| BoxLuck « Box Luck » (`Tile_BoxLuck`, facultative), 5 niv., après Potion Luck 1 ; PROD 6K … 35M ; DEV 22K / 4,6M / 940M / 1,6T / 150T | « ×1 » → « ×1.5 » | Chance de chaque colis ouvert × `Effects[n]` (`Shared/OpenLuck.luau:203-216`, StoreHeistService) ; `SkillBoxLuck(Dev)` | Oui (DEV). Pas de doublon ; s'ajoute à la luck du serveur | « ×1.1 luck » … « ×1.5 luck » | **Garder** |

### Seule

| Nœud (tuile) | Affiche | Effet réel (code) | Existe encore ? Doublon ? | Bonus (Gain) | Verdict |
| --- | --- | --- | --- | --- | --- |
| FittingRoom « Fitting Room » (`Tile_FittingRoom`, facultative), 1 niv. ; PROD 50K ; DEV 4,6M | « 60s disguise » | Cabine d'essayage débloquée (DisguiseService, `Config/Disguise`) ; `FittingRoom` allumé partout ; tuile cachée dans le jeu TEST | Oui. Achetable aussi par l'écran de la cabine (même remote BuySkill, pas un doublon d'effet) | « 60s disguise » | **Garder** |

### Tuiles sans compétence

| Tuile | État | Verdict |
| --- | --- | --- |
| `RootTile` « UPGRADES » | Centre, rien à acheter | Garder |
| `Tile_Next2` « ??? » | Jamais ouverte (`SkillTree.NeverTile`) | Retirer (promesse vide), à demander à Clément |
| `Tile_Next4` | Ancien coffre-fort (`Removed.Safe`), cachée par le code | Retirer de l'écran |

**Bilan** : 14 nœuds. Garder 7 (Reinforced Door, Lock, Door Repair, Potion Luck, Potion Time, Box Luck, Fitting Room), corriger 1 (Traps : nouveau parent), fusionner 2 en 1 (OfflineTime1 + OfflineTime2), retirer 4 (Walls, Cameras, Guards, Door Guard).

## 3. Arbre révisé proposé (V0)

Prix repris de Config ; rien de nouveau n'est chiffré sauf ce qui est marqué « à fixer par Cantin ».

| Nœud | Niveaux | Effet | S'ouvre après | Prix PROD (table 1) | Prix DEV (table 2 poids V2) |
| --- | --- | --- | --- | --- | --- |
| Reinforced Door | 5 | +8 coups par niveau (40 → 80) | — (centre) | 1,9K / 9,6K / 88K / 630K / 6M | 2,6K / 140K / 7,7M / 6,1B / 9T |
| Lock | 2 | verrou 30 s offert, +15 s par niveau | Reinforced Door 1, Rebirth 1 | 2,6K / 27K | 3,5K / 1,8M |
| Door Repair | 5 | +1 %/s par niveau (3 → 8 %/s) | — (centre) | 2,6K / 15K / 100K / 630K / 5M | 3,5K / 1,1M / 11M / 6,1B / 5T |
| Offline Time (fusion) | 2 | +30 min par niveau | Door Repair 1 | 250K / 2,5M (prix des deux anciens nœuds) | 98M / 200T |
| Traps (DEV) | 4 | +1 piège par niveau | **Reinforced Door 2 (à fixer par Cantin)**, Rebirth 4 | 27K / 180K / 1,1M / 9,9M | 1,8M / 56M / 31B / 43T |
| Potion Luck | 3 | potions +25 %, +54 %, +100 % | — (centre) | 1,7K / 12K / 150K | 2,3K / 480K / 34M |
| Potion Time | 2 | potions +25 %, +50 % de durée | Potion Luck 1, Rebirth 2 | 3,8K / 49K | 5,6K / 4,6M |
| Box Luck (DEV) | 5 | ×1,1 à ×1,5 sur la chance des colis | Potion Luck 1 | 6K / 50K / 450K / 4M / 35M | 22K / 4,6M / 940M / 1,6T / 150T |
| Fitting Room | 1 | cabine d'essayage | — (centre) | 50K | 4,6M |

Nœuds retirés : Walls, Cameras, Guards, Door Guard. Place libérée au centre : 3 tuiles (Walls, Cameras, Guards) ; **à fixer par Cantin** : les laisser vides (arbre plus court) ou y mettre de nouveaux nœuds (aucun proposé ici, pour ne pas inventer).

Ce que le code devra changer (après décision, pas fait ici) : `Config/SkillTree` (List, `Removed`, nouvel Id `OfflineTime` et migration), `Config/Offline.CapHours` (lire le niveau du nœud fusionné), `Config/Economy.SkillPrices` (3 tables), `PlotVisuals` (Cameras, Security, Alarm, Walls toujours visibles), Contract/UI (tuiles), RailAlertController et les bancs qui listent les tuiles (a84, a85, a183, a411, a481…).

## 4. Profils qui ont déjà acheté un nœud retiré ou fusionné

Aujourd'hui, un Id de `SkillTree.Removed` est effacé au chargement **sans remboursement** (`SkillTreeService.luau:207`, cas du coffre-fort). Proposition :

- **Fusion OfflineTime1 + OfflineTime2 → OfflineTime** : migration au chargement, sans perte : niveau = OfflineTime1 (0 ou 1) + OfflineTime2 (0 ou 1). Le plafond hors ligne ne bouge pas. Rien à rembourser.
- **Walls, Cameras** (seuls nœuds retirés qu'on a pu acheter ; Guards et Door Guard n'ont jamais été achetables) : remboursement en argent du jeu, une seule fois, au chargement : somme des `Prices[1..niveau]` de la table active du profil (PROD : table 1, DEV : table 2), puis l'Id est effacé ; une ligne de télémétrie et un Notify « Refund: $X for removed upgrades ». Idempotent : le remboursement et l'effacement se font dans la même écriture du profil, l'Id disparu ne rembourse plus.
- **Traps** : un joueur qui a déjà Traps garde ses niveaux (une tuile achetée ne se referme jamais, règle existante).
- Avec `pr-test-analyzer` au moment de coder (argent et sauvegardes).

## 5. Tuiles à demander, retirer ou renommer chez Clément

- **Retirer** de `UI_SkillTree.Tree` : `Tile_ShopLevel` (Walls), `Tile_Cameras`, `Tile_Guards`, `Tile_DoorGuard`, `Tile_Next4`, `Tile_Next2` (si Cantin l'accepte), `Tile_OfflineTime2`.
- **Renommer** : `Tile_OfflineTime1` → `Tile_OfflineTime` (tuile du nœud fusionné ; le code accepterait l'ancien nom pendant le renommage, comme `OldTiles`).
- **Vérifier** : que chaque tuile gardée a bien son `Info.Gain` (dont `Tile_BoxLuck`, `Tile_FittingRoom`, `Tile_OfflineTime1`, livrées après le 24/11) ; le décor `Stage_3/Walls` et `Stage_5/Cameras`, `Security`, `Alarm` du gabarit de boutique (toujours là ? à montrer toujours ?).
- **Replacer** la tuile Traps à côté de Reinforced Door (si Cantin choisit ce parent).

## 6. Trois décisions pour Cantin

1. **Retirer Walls et Cameras et rembourser leurs acheteurs** en argent du jeu (somme des prix payés), ou seulement retirer (règle actuelle, sans remboursement).
2. **Fusionner les deux Offline Time** en un nœud à 2 niveaux (+30 min chacun, mêmes prix), avec report automatique des achats.
3. **Nouveau parent de Traps** (proposé : Reinforced Door 2) et ce qu'on fait des 3 places libérées au centre (vides, ou nouveaux nœuds à définir).
