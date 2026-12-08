# Inventaire des remotes client → serveur

Relevé du 29/11 (commit `529b700c`), lecture du code seule. **Complété le 08/12** (base `2fa0e75f`, revue des remotes du plan de sortie, section 6) : remotes ajoutés depuis, trous classés, correctifs derrière `Features.RemoteGuards` / `RemoteGuardsDev`, banc `remotes2`.

- **Partie 1, faite à la main** : l'audit de confiance des remotes qui touchent l'argent, les achats, les objets, les récompenses et la progression.
- **Partie 2, générée** par `node tools/ironix/inventaire-remotes.mjs` (portage Node du 08/12 de `inventaire-remotes.py`, même sortie ; Python n'est plus installé sur le PC) : la liste de tous les remotes. Le script ne réécrit que la partie entre ses deux marqueurs ; relancez-le après toute modification de `Net/Definitions.luau`.

## Partie 1 : quelle observation du serveur justifie l'effet

Question posée pour chaque remote : l'effet persistant (argent, Speed, objet, profil) repose-t-il sur un fait que le serveur observe lui-même (son horloge, son état, ses tirages, sa vérification de portée), ou sur une simple affirmation du client ? Exemple du genre de trou cherché : le ×2 du tapis payait un simple clic. Il est fermé depuis le 28/11 (`Config/Training.Treadmill.TapBonus = 0`).

Réserve commune à tous les contrôles de portée : la position du personnage vient du client, qui en a la propriété réseau. Le serveur la mesure, mais c'est le client qui la réplique. `AntiCheatService.Verify` (vitesse, vol, téléportation, contrôlés tout de suite) est appelé par les maintiens de `StoreHeistService`, `PvPService`, `BatService` et `UnboxService`, et depuis le 08/12 (interrupteur `RemoteGuards` allumé) par `PickPotion` et le receleur. Les autres contrôles de portée lisent la position sans ce verrou, mais la boucle de l'anti-triche tourne quand même (toutes les 0,25 s) : `HitWindow`, `Disguise`/`Denounce`, `ClaimBubble` (sur le tapis), `LockpickStart`, `TakeDisplayItem`, `BuyItem`.

### 08/12 : ce qui a changé depuis le 29/11

- **Remotes ajoutés** : `LockpickStart` et `LockpickPress` (L-604, crochetage ; `LockpickService` pour l'objet sous antivol, `Reveal/OpenPick` pour la série jouée pendant l'ouverture d'un colis de rayon, `Features.LockpickOnOpen`). Six arguments facultatifs ajoutés à `SaveSettings` (`perf`, `others`, `shake`, `fov`, `flash`, `hud` ; `Features.SettingsFix`).
- **Écouteurs serveur ajoutés sur des remotes existants** : `Rebirth` dans `LaunchProfileService` (lignes datées du mode « V1 candidate », lecture seule, rien ne change) ; `LockpickPress` dans `Reveal/OpenPick` (en plus de `LockpickService` ; les deux ne jouent jamais en même temps : `LockpickService` est coupé dès que `LockpickOnOpen` est allumé).
- **Ancien trou n° 3 fermé** (maintien trop court qui ne vidait pas le maintien en cours) : `PvPService` (`StealItem`, `StealFloorItem`) et `BatService` (`GrabDropped`) vident maintenant `holds[player]` au refus (commentaire « Comme a263 » dans `BatService.onGrabDropped`).
- **Ancien trou n° 4 faux pour `BuyItem`** : le contrôle de distance existe depuis le 07/11 (`25eb1cb6`). Voir « BuyItem » plus bas. Il reste vrai pour `BuySkill`, mais c'est voulu (bouton du HUD).

### Trous classés (08/12)

Classement demandé par le chef : **grave** (argent, objet, sauvegarde), **moyen** (triche de confort), **sans risque**.

**Grave : aucun trouvé.** Aucun remote ne donne de l'argent, un objet ou une écriture de profil sur la seule parole du client.

**Moyen :**

1. **Gain instantané « à portée » pris par un téléport** : `PickPotion` (potion du couloir en stock) et le receleur (`PawnAsk`, `PawnSellHeld`, `PawnSellAll` : vendre sans marcher jusqu'au stand). Le contrôle de portée lit la position que le client vient de répliquer ; la boucle de l'anti-triche ne le ramène en arrière qu'au contrôle suivant (au plus 0,25 s), après le gain. **Corrigé** derrière `RemoteGuards` (voir « Correctifs »). Les maintiens (`GrabItem`, `OpenShelfBox`, `StealItem`, `GrabDropped`, `Denounce`) n'ont pas ce trou : la portée stricte est revérifiée à la fin du maintien, après le retour en arrière.
2. **`HitWindow` : un auto-clic frappe toujours au plafond de 5 coups/s.** **Pas de parade côté serveur** : le client lisse lui-même les clics (`HitController`, un clic trop tôt est gardé et part à 0,2 s), donc un joueur honnête qui clique 7 fois par seconde envoie exactement le même flux régulier qu'un auto-clic. Toute détection de régularité frapperait d'abord les joueurs rapides. Le gain est borné au plafond qu'un joueur rapide atteint déjà, et `Config/Zones` est réglé dessus (4,42 coups/s). V0 : on laisse.
3. **Crochetage (`LockpickPress`) : un script réussit chaque test.** Le serveur tire la zone et juge l'appui, mais il envoie au client l'heure de départ de l'aiguille, sa vitesse et la zone (`LockpickRound`) : un script peut appuyer au bon moment à chaque fois. L'heure annoncée par le client est bornée à [réception − 0,3 s, réception] (`Config/Lockpick.MaxLag`), ce qui ne lui donne rien de plus qu'un bon réflexe. Gain borné au plafond voulu par Cantin (+6 de luck à l'ouverture, `Config/Lockpick.OnOpen.LuckMax`). Comme toute épreuve d'adresse, pas de parade serveur ; V0 : on laisse.
4. **`ClaimBubble`** (inchangé) : un auto-clic prend chaque bulle. **Décision de Cantin (29/11) : on laisse** (+60 % de Speed au plus par rapport au tapis AFK, rythme tiré par le serveur ; `src/server/Services/BubbleService.luau`).

**Sans risque :**

- **`BuyItem`** : distance contrôlée pour les trois sortes d'achat (`ShopService.luau`, `isNearShop` l. 265, `isOnOwnPlot` l. 289, `isNearOwnSign` l. 304). Arme : à 20 studs au plus (`SHOP_REACH`, l. 146) d'un comptoir taggé `WeaponShop` ; aura ou trail : à 20 studs d'un comptoir `AuraShop` ; amélioration : dans sa parcelle (volume `Bounds`) ou à 30 studs (`SIGN_REACH`) d'un panneau de sa parcelle. Mort ou sans personnage : refusé. Marge du réseau : l'invite s'ouvre à 10 studs et l'écran se ferme côté client au-delà de 14 studs (armes) ou 16 studs (auras), soit 4 à 6 studs de marge avant le refus du serveur ; aucune autre boutique n'a de règle différente (les rayons et le vol ajoutent `ReachPad`, vitesse × ping, parce qu'on y court ; à une boutique on s'arrête pour lire l'écran). V0 : rien à changer, couvert par le banc `remotes2` (refus loin, achat au bord de la portée, refus juste au-delà).
- **`BuySkill`** : aucune distance, **voulu** : l'arbre s'ouvre depuis le bouton `SkillTreeButton` du HUD, partout (`SkillTreeController`), et la cabine d'essayage achète aussi sa compétence (`DisguiseController`). Le serveur vérifie prix, voisin ouvert, renaissances (attribut posé par le serveur) et argent. **Pas touché** (un autre agent travaille sur l'arbre). S'il fallait un jour un lieu d'achat : un comptoir taggé (par exemple `SkillTreeStation`, à ajouter au contrat) et, dans `SkillTreeService.onBuySkill`, la même règle que `ShopService.isNearShop` (20 studs du comptoir, refus honnête par Notify « Warning », rien débité) ; le bouton du HUD devrait alors disparaître ou guider vers le comptoir.
- **`LockpickStart`** : interrupteur lu à chaque appel, une partie à la fois, pause d'une seconde, objet à lui, au sol, antivol en cours, portée (`Unbox.PromptDistance + ReachTolerance`), 3 essais par objet. L'effet (antivol levé) ne vient que d'une partie gagnée, jugée par le serveur.
- **`LockpickPress`** : seul l'appui de l'étape en cours compte (un autre ou un second est ignoré), heure bornée, jamais avant le début de l'étape ; une étape sans appui finit « Too slow! » (boucle du serveur). Débit 4/s pour au plus 4 appuis par série. Le bonus de luck est compté par le serveur (`OpenPick`), l'objet tiré après la série.
- **`SaveSettings`** (6 arguments ajoutés) : booléens et une taille de HUD vérifiée contre `Config/Settings.HudSizes` ; pris seulement interrupteur `SettingsFix` allumé ; réglages d'affichage, sans effet de jeu.
- **`Rebirth`** dans `LaunchProfileService` : lecture seule (une ligne de journal par demande, débit 1/s de Net).

### Correctifs du 08/12 (`Features.RemoteGuards` / `RemoteGuardsDev`)

Éteint en PROD (décision C2 : pas de test humain), allumé dans le jeu DEV ; interrupteur chaud (`Config/LiveFeatures.Hot`), lu à chaque appel. Éteint : exactement le comportement d'avant.

- `src/server/Services/PotionService.luau`, `remoteGuardsVerify` (l. 175) et `onPickPotion` (l. 680) : après le contrôle de portée, `AntiCheatService.Verify(player)` ; sanctionné (le joueur est déjà ramené en arrière) : refus, la potion reste par terre, rien en stock.
- `src/server/Services/PawnShopService.luau`, `remoteGuardsVerify` (l. 450) et `checked` (l. 475) : la même chose avant toute offre ou vente du receleur ; sanctionné : ignoré, objets et argent inchangés.
- Modules cherchés au moment de l'appel et protégés : sans `AntiCheatService` (faux arbres des bancs) ou en erreur, la portée seule, comme avant. Dans Studio sans `AntiCheatStrict`, `Verify` répond toujours vrai (le téléport des tests reste permis).

Banc `remotes2` (notes des bancs, `remotes2-banc/run.sh`) : `BuyItem` (refus loin, au bord de la portée accepté, juste au-delà refusé, trail, amélioration hors et dans sa parcelle, mort), `PickPotion` et receleur en passes `off` (comme avant) et `on` (refus quand `Verify` sanctionne, prise honnête acceptée). Il passe au rouge si l'on retire le contrôle de portée de `ShopService` ou l'appel à `Verify` (vérifié le 08/12 sur une copie : 10 échecs).

### Tableau des remotes sensibles

Pour chaque remote, l'effet persistant, puis l'observation du serveur qui le justifie. Verdict : **sûr** (l'effet ne dépend que du serveur), **borné** (le client affirme, mais le serveur borne le gain), **faible** (écart sans gain réel). Numéros de ligne : voir la Partie 2 (générée).

| Remote | Effet persistant | Observation du serveur qui le justifie | Verdict |
| --- | --- | --- | --- |
| `TrainTap` | aucun depuis TapBonus 0 (avant : ×1,5 sur la seconde) | gain = temps passé sur le tapis, horloge du serveur et position du personnage (`TrainingService`) | sûr |
| `TrainLeave` | fin de séance | le joueur ne fait que finir sa propre séance | sûr |
| `ClaimBubble` | Speed (gain par seconde × N) | bulle créée et gardée par le serveur, au joueur, sur le tapis, âge entre 0,4 et 6 s ; **le clic, non** | borné (moyen n° 4, Cantin laisse) |
| `ClaimDaily` | argent, colis, boost, arme | `today()` du serveur, `Rewards.Daily.LastDay` et `Streak` du profil, tuto fini (`RewardService`) | sûr |
| `ClaimPlaytime` | palier de temps de jeu | `minutes` du client sert seulement à choisir le palier (doit exister dans `Rewards.Playtime`) ; secondes comptées par `os.clock()` du serveur pendant la session, `Claimed` du profil | sûr |
| `ClaimWeekly` | coffre de la semaine | jours de connexion comptés par le serveur (`touchWeek`), semaine du serveur | sûr |
| `ClaimOffline` | argent hors ligne | `LastSeenAt` et `Income` écrits par le serveur dans le profil, plafond de l'arbre du profil (`OfflineService`) | sûr |
| `ClaimIndexReward` | récompense de zone complète | objets découverts notés par le serveur (`discover`), `zone` bornée à `Index.ZoneCount` (`IndexService`) | sûr |
| `ClaimQuest` | lot de quête | progression ajoutée seulement par des événements du serveur (`QuestService`) | sûr |
| `SpinWheel` | lot de la roue | tour gratuit (`FreeDay`) ou `Extra` du profil, règle des objets payants au hasard (`PaidRandomPolicy`), tirage du serveur (`WheelService`) | sûr |
| `RedeemCode` | lot d'un code | liste du serveur, dates du serveur, `data.Codes` (usage unique) | sûr (liste côté serveur, a274) |
| `Rebirth` | renaissance | `level` doit valoir le compte du profil + 1 ; argent, objet demandé, rien de volé ni au sol (`RebirthService`) ; `LaunchProfileService` n'écrit qu'une ligne | sûr |
| `TutorialSkip` | étape du tuto ; dons d'argent du tuto | dons une seule fois par profil (`Tutorial.Gifts`), seulement s'il manque l'argent (`TutorialService`) ; passer ne donne rien de plus | sûr |
| `BuyItem` | outil, amélioration, trail (aura : refusée avec `AurasRemoved`) | prix de `Config` (ou `AuraMerge`), `SpendCash`, **distance au comptoir ou à sa parcelle** (`ShopService`, depuis le 07/11) | sûr |
| `BuySkill` | niveau de l'arbre | prix de `SkillTree`, voisin ouvert, renaissances (attribut du serveur), `SpendCash` | sûr (pas de distance, voulu : bouton du HUD) |
| `LockShop` | verrou de boutique | compétence et recharge du serveur (`SkillTreeService`) | sûr |
| `PawnAsk`, `PawnSellHeld`, `PawnSellAll` | argent contre objets | près du receleur (`isNearStand`), **et `Verify` avec `RemoteGuards`** ; prix calculé par le serveur (`priceOfEntry`) ; objet tenu ou liste de l'offre recalculée (`PawnShopService`) | sûr (téléport : moyen n° 1, corrigé) |
| `DisplayedSellAsk`, `DisplayedSell` | argent contre un objet exposé | sans distance (a314, voulu) ; prix du serveur, objet du profil | sûr |
| `GrabItem` | objet du magasin PNJ porté | maintien chronométré par le serveur, portée stricte à la fin, anti-triche, objet sorti par le serveur (`StoreHeistService`) | sûr |
| `OpenShelfBox` | ouverture d'un colis du rayon | maintien du serveur, portée, témoins, lampe d'un vigile (L-616) ; rareté tirée par le serveur, après la série de crochetage s'il y en a une | sûr |
| `RevealDone` | fin de la cinématique | ne fait qu'avancer la fin d'une cinématique déjà tirée (bouton « passer » honnête) ; refusé tant que la série de crochetage court (`StoreHeistService`, `MonetizationService`) | sûr |
| `LockpickStart` | partie de crochetage ; antivol levé si elle est gagnée | interrupteur, objet à lui sous antivol, portée, 3 essais, pause (`LockpickService`) | sûr |
| `LockpickPress` | réussite d'un test (antivol levé, ou +1,5 de luck à l'ouverture) | zone tirée et appui jugé par le serveur ; heure annoncée bornée à 0,3 s ; étape en cours seulement | borné (moyen n° 3 : un script réussit toujours, plafond +6) |
| `StealItem`, `StealFloorItem` | objet d'un autre joueur | maintien du serveur (`PvP.StealGrabTime`), protections, portée, anti-triche ; maintien vidé au refus (`PvPService`) | sûr (ancien trou n° 3 fermé) |
| `GrabDropped` | objet tombé au sol | maintien du serveur, anti-triche, étourdi refusé, verrou du joueur attrapé (`lockedFor`) ; maintien vidé au refus (`BatService`) | sûr (ancien trou n° 3 fermé) |
| `SwingBat` | coup, objet lâché | recharge et dégâts du serveur (`BatService`) | sûr |
| `HitWindow` | vitrine cassée, puis braquage | dégâts du serveur, distance, débit régulier 5/s, une vitrine à la fois, attrapé = plus de dégâts (`NoHitWhenCaught`) | borné (moyen n° 2 : auto-clic au plafond, sans parade) |
| `PlaceBox`, `OpenBox` | colis sous antivol posé ou ouvert | uid dans l'inventaire du profil ; sol cherché par le serveur sous `point` (sa boutique, à portée) ; contenu tiré par le serveur (`UnboxService`) | sûr |
| `PlaceItem`, `PlaceItemAuto`, `PlaceFromReserve`, `UnplaceItem`, `TakeDisplayItem`, `HoldItem`, `EquipBest` | rangement de ses propres objets | uid du profil du joueur, présentoirs de sa boutique ; revenu calculé par le serveur | sûr |
| `EquipTool`, `EquipCosmetic` | outil, trail porté (aura : refusée avec `AurasRemoved`) | `ToolService.Owns` et `ownsDef` sur le profil | sûr |
| `PickPotion`, `UsePotion` | potion en stock, puis effet | potion créée par le serveur, au joueur, pas expirée, distance, **et `Verify` avec `RemoteGuards`** ; stock du profil (`PotionService`) | sûr (téléport : moyen n° 1, corrigé) |
| `PromptExtraStands` | ouvre la fenêtre du gamepass | le serveur choisit le pass, vérifie l'étage acheté et qu'il n'est pas possédé ; l'achat passe par Roblox (`MonetizationService`) | sûr |
| `Disguise`, `Denounce` | téléportation dans une zone ; police, objet récupéré | compétence, cabine de sa boutique, renaissances, recharge, jour ; maintien, distance et regard mesurés par le serveur (`DisguiseService`) | sûr |
| `AdminCommand` | tout (argent, objets, interrupteurs) | `AdminService.IsAdmin` : `Admin.UserIds` ou rang du groupe lu par le serveur. `value` est borné à 1e15 dans Definitions, mais à 1e30 avec la table 2 de l'économie (remplacé à l'exécution, en bas de `Definitions.luau`) | sûr |
| `SaveSettings`, `SetHotbar` | réglages et barre du profil | bornés par Definitions ; taille du HUD dans `Settings.HudSizes` ; sans effet de jeu | sûr |
| `ReportFocus` | aucun (choix des notifications) | ne sert qu'à `NotificationService` | sûr |
| `FunnelStep` | aucun (mesures) | `FunnelService` n'en tire que des mesures, borné par minute | sûr |

## Partie 2 : liste générée

<!-- debut genere par tools/ironix/inventaire-remotes.py : ne pas modifier a la main -->

52 remotes client → serveur dans `src/shared/Net/Definitions.luau` ; 52 ont au moins un gestionnaire dans `src/server`.
« sous … » : conditions `if` qui entourent le `Connect` (un gestionnaire branché seulement si un interrupteur est vrai au démarrage).
Net contrôle nombre, types, bornes et débit ; les règles de jeu restent dans le gestionnaire.

| Remote | Arguments (bornes de Definitions) | Débit limité | Gestionnaire (fichier:ligne) |
| --- | --- | --- | --- |
| `HitWindow` | windowId : string 1..64 | 5/s régulier (Jitter 0.5) | `src/server/Services/TutorialService.luau:2119 (onHitWindow, l. 1835)`<br>`src/server/Services/WindowService.luau:1240 (onHitWindow, l. 706)` |
| `GrabItem` | slotId : string 1..64<br>phase : string 1..8 (Begin/End/Cancel) | 5/s | `src/server/Services/StoreHeistService.luau:4920 (onGrabItem, l. 4108)` |
| `StealItem` | plotIndex : int 1..100<br>slotIndex : int 1..100<br>phase : string 1..8 (Begin/End/Cancel) | 5/s | `src/server/Services/PvPService.luau:2172 (onStealItem, l. 1614)` |
| `PlaceBox` | boxUid : string 1..64<br>point : Vector3 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/UnboxService.luau:1840 (onPlaceBox, l. 1355)` |
| `OpenBox` | boxUid : string 1..64 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/UnboxService.luau:1841 (onOpenBox, l. 1375)` |
| `PlaceItem` | itemUid : string 1..64<br>slotIndex : int 1..100 | 5/s + budget Models (3/s, réserve 6) | `src/server/Services/DisplayService.luau:3290 (onPlaceItem, l. 2481)` |
| `EquipBest` | (aucun) | 1/s + budget Models (3/s, réserve 6) | `src/server/Services/DisplayService.luau:3291 (onEquipBest, l. 3001)` |
| `PlaceItemAuto` | itemUid : string 1..64 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/InventoryService.luau:549 (onPlaceItemAuto, l. 394)` |
| `UnplaceItem` | itemUid : string 1..64 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/InventoryService.luau:550 (onUnplaceItem, l. 506)` |
| `SwingBat` | (aucun) | 3/s | `src/server/Services/BatService.luau:1104 (onSwingBat, l. 855)` |
| `GrabDropped` | dropId : string 1..64<br>phase : string 1..8 (Begin/End/Cancel) | 5/s | `src/server/Services/BatService.luau:1105 (onGrabDropped, l. 1016)` |
| `BuyItem` | catalogId : string 1..64 | 4/s | `src/server/Services/ShopService.luau:588 (onBuyItem, l. 481)` |
| `EquipCosmetic` | cosmeticId : string 1..64 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/CosmeticService.luau:488 (onEquipCosmetic, l. 437)` |
| `EquipTool` | toolId : string 1..64 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/ShopService.luau:589 (onEquipTool, l. 501)` |
| `TrainTap` | (aucun) | 6/s | `src/server/Services/TrainingService.luau:773 (onTap, l. 634)` |
| `TutorialSkip` | (aucun) | 1/s | `src/server/Services/TutorialService.luau:2120 (onSkip, l. 1955)` |
| `ClaimDaily` | (aucun) | 2/s | `src/server/Services/RewardService.luau:1144 (onClaimDaily, l. 652)` |
| `ClaimPlaytime` | minutes : int 1..1440 | 4/s | `src/server/Services/RewardService.luau:1145 (onClaimPlaytime, l. 681)` |
| `ClaimOffline` | (aucun) | 2/s | `src/server/Services/OfflineService.luau:450 (onClaimOffline, l. 306)` |
| `SaveSettings` | music : number 0..1<br>sfx : number 0..1<br>vfx : boolean<br>click : string 1..16<br>perf : boolean (facultatif)<br>others : boolean (facultatif)<br>shake : boolean (facultatif)<br>fov : boolean (facultatif)<br>flash : boolean (facultatif)<br>hud : string 1..16 (facultatif) | 4/s | `src/server/Services/SettingsService.luau:133 (onSave, l. 84)` |
| `SetHotbar` | slot1 : string 0..64 (facultatif)<br>slot2 : string 0..64 (facultatif)<br>slot3 : string 0..64 (facultatif)<br>slot4 : string 0..64 (facultatif)<br>slot5 : string 0..64 (facultatif)<br>slot6 : string 0..64 (facultatif) | 4/s | `src/server/Services/HotbarService.luau:115 (onSet, l. 87)` |
| `BuySkill` | id : string 1..32 | 4/s | `src/server/Services/SkillTreeService.luau:541 (onBuySkill, l. 252)` |
| `PickPotion` | uid : string 1..64 | 4/s | `src/server/Services/PotionService.luau:886 (onPickPotion, l. 657)` |
| `PawnAsk` | (aucun) | 4/s | `src/server/Services/PawnShopService.luau:557 (onAsk, l. 482)` |
| `PawnSellHeld` | itemUid : string 1..64 | 2/s | `src/server/Services/PawnShopService.luau:558 (onSellHeld, l. 489)` |
| `PawnSellAll` | count : int 1..200 | 2/s | `src/server/Services/PawnShopService.luau:559 (onSellAll, l. 507)` |
| `AdminCommand` | commandId : string 1..32<br>target : Player (facultatif)<br>value : number 0..1e15 (facultatif)<br>text : string 0..64 (facultatif)<br>text2 : string 0..64 (facultatif) | 5/s | `src/server/Services/AdminService.luau:887` |
| `OpenShelfBox` | slotId : string 1..64<br>phase : string 1..8 (Begin/End/Cancel) | 5/s | `src/server/Services/StoreHeistService.luau:4921 (onOpenShelfBox, l. 4006)` |
| `StealFloorItem` | plotIndex : int 1..100<br>itemUid : string 1..64<br>phase : string 1..8 (Begin/End/Cancel) | 5/s | `src/server/Services/PvPService.luau:2176 (onStealFloorItem, l. 1674) ; sous if Floor` |
| `UsePotion` | potionId : string 1..64 | 4/s | `src/server/Services/PotionService.luau:887 (onUsePotion, l. 716)` |
| `TrainLeave` | (aucun) | 4/s | `src/server/Services/TrainingService.luau:774 (onLeave, l. 646)` |
| `ClaimIndexReward` | zone : int 1..100 (facultatif) | 2/s | `src/server/Services/IndexService.luau:445 (onClaimIndexReward, l. 319)` |
| `HoldItem` | itemUid : string 1..64 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/HeldItemService.luau:511 (onHoldItem, l. 407)` |
| `PromptExtraStands` | (aucun) | 1/s | `src/server/Services/MonetizationService.luau:2380 (onPromptExtraStands, l. 587) ; sous if Monetization.ExtraStands.Gate` |
| `TakeDisplayItem` | itemUid : string 1..64 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/InventoryService.luau:551 (onTakeDisplayItem, l. 510)` |
| `RedeemCode` | code : string 1..20 | 1/s | `src/server/Services/CodeService.luau:174 (onRedeem, l. 152)` |
| `Rebirth` | level : int 1..1000 | 1/s | `src/server/Services/LaunchProfileService.luau:503`<br>`src/server/Services/RebirthService.luau:688 ; sous if not (Rebirths.Enabled or IS_STUDIO)`<br>`src/server/Services/RebirthService.luau:692` |
| `LockShop` | (aucun) | 2/s | `src/server/Services/SkillTreeService.luau:542 (onLockShop, l. 396)` |
| `ClaimWeekly` | (aucun) | 2/s | `src/server/Services/RewardService.luau:1146 (onClaimWeekly, l. 746)` |
| `RevealDone` | revealId : string 1..64 | 2/s | `src/server/Services/MonetizationService.luau:2324 (onCrateRevealDone, l. 1059)`<br>`src/server/Services/StoreHeistService.luau:4924 (onRevealDone, l. 3970)` |
| `PlaceFromReserve` | itemUid : string 1..64 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/DisplayService.luau:3292 (onPlaceFromReserve, l. 3110)` |
| `DisplayedSellAsk` | itemUid : string 1..64 | 4/s | `src/server/Services/PawnShopService.luau:561 (onDisplayedAsk, l. 406)` |
| `DisplayedSell` | itemUid : string 1..64 | 4/s | `src/server/Services/PawnShopService.luau:562 (onDisplayedSell, l. 418)` |
| `ClaimBubble` | bubbleId : string 1..64 | 4/s | `src/server/Services/BubbleService.luau:186` |
| `ClaimQuest` | slot : int 1..3 | 2/s | `src/server/Services/QuestService.luau:463 (onClaimQuest, l. 301)` |
| `SpinWheel` | (aucun) | 1/s | `src/server/Services/WheelService.luau:483 (onSpinWheel, l. 265)` |
| `ReportFocus` | focused : boolean | 2/s | `src/server/Services/NotificationService.luau:335 (onReportFocus, l. 285)` |
| `FunnelStep` | step : string 1..24<br>value : number 0..100000 (facultatif) | 4/s | `src/server/Services/FunnelService.luau:492 (onClientStep, l. 264)` |
| `Disguise` | zone : int 1..6 | 1/s | `src/server/Services/DisguiseService.luau:824 (onDisguise, l. 498)` |
| `Denounce` | storeName : string 1..64<br>phase : string 1..8 (Begin/End/Cancel) | 4/s | `src/server/Services/DisguiseService.luau:825 (onDenounce, l. 639)` |
| `LockpickStart` | itemUid : string 1..64 | 2/s | `src/server/Services/LockpickService.luau:229 (onStart, l. 164)` |
| `LockpickPress` | step : int 1..10<br>pressTime : number 0.. | 4/s | `src/server/Services/LockpickService.luau:230 (onPress, l. 199)`<br>`src/server/Services/Reveal/OpenPick.luau:191 (onPress, l. 115)` |

<!-- fin genere -->
