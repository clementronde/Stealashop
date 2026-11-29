# Inventaire des remotes client → serveur

Relevé du 29/11 (commit `529b700c`), lecture du code seule : ni Play ni banc. Rien n'est corrigé ici : c'est un relevé pour le chef.

- **Partie 1, faite à la main** : l'audit de confiance des remotes qui touchent l'argent, les achats, les objets, les récompenses et la progression.
- **Partie 2, générée** par `py -I -X utf8 tools/ironix/inventaire-remotes.py` : la liste de tous les remotes. Le script ne réécrit que la partie entre ses deux marqueurs ; relancez-le après toute modification de `Net/Definitions.luau`.

## Partie 1 : quelle observation du serveur justifie l'effet

Question posée pour chaque remote : l'effet persistant (argent, Speed, objet, profil) repose-t-il sur un fait que le serveur observe lui-même (son horloge, son état, ses tirages, sa vérification de portée), ou sur une simple affirmation du client ? Exemple du genre de trou cherché : le ×2 du tapis payait un simple clic. Il est fermé depuis le 28/11 (`Config/Training.Treadmill.TapBonus = 0`).

Réserve commune à tous les contrôles de portée : la position du personnage vient du client, qui en a la propriété réseau. Le serveur la mesure, mais c'est le client qui la réplique. `AntiCheatService.Verify` (vitesse, vol, téléportation) n'est appelé que par les maintiens de `StoreHeistService`, `PvPService`, `BatService` et `UnboxService`. Les autres contrôles de portée lisent la position sans ce verrou, mais la boucle de l'anti-triche tourne quand même : `HitWindow`, `PickPotion`, receleur `isNearStand`, `Disguise`/`Denounce`, `ClaimBubble` (sur le tapis).

### Ce que le client peut obtenir en affirmant seul (par priorité)

1. **`ClaimBubble` : le serveur ne sait pas qu'un humain a cliqué, et chaque bulle prise donne de la Speed.** **Décision de Cantin (29/11) : on laisse** (un script ne gagne pas plus qu'un joueur attentif : +60 % au plus, bulles tirées et plafonnées par le serveur).
   - Ce que le serveur observe : il fait naître chaque bulle (une toutes les 4 à 6 s, 2 au plus, `Config/Bubbles`), vérifie qu'elle est au joueur, qu'il est sur le tapis, et qu'elle a au moins 0,4 s (`ClaimMinAge`) et au plus 6 s.
   - Le trou : le clic lui-même n'est qu'une affirmation. `BubbleSpawn` donne l'id au client, qui peut tout prendre automatiquement à 0,4 s (`src/server/Services/BubbleService.luau:131-176`).
   - Ce que ça rapporte : le multiplicateur moyen des chances est d'environ 3,05. Un auto-clic gagne donc environ +60 % de Speed par rapport au tapis AFK (lui-même autorisé), sans aucune présence.
   - C'est le même genre de trou que l'ancien ×2 au tap, mais borné par le rythme du serveur. Le serveur ne peut rien observer d'un clic (la place de la bulle à l'écran est choisie par le client) : la seule parade est sur la valeur (multiplicateurs, rythme des bulles), si Cantin juge les +60 % trop forts.
2. **`HitWindow` : un auto-clic frappe toujours au plafond.**
   - Ce que le serveur observe : il calcule les dégâts (`ToolService.GetHitDamage`), contrôle la distance (`Balance.Hit.ServerMaxDistance`) et le débit (5 coups/s réguliers).
   - Le trou : rien ne prouve un geste. Un auto-clic tient les 5 coups/s en continu, et casse donc chaque vitrine au temps minimal (`src/server/Services/WindowService.luau:589-631`).
   - C'est le propre du genre et c'est borné, mais à savoir pour l'équilibrage des zones : `Config/Zones` suppose déjà 4,42 coups/s au plafond.
3. **`StealItem`, `StealFloorItem` et `GrabDropped` : un maintien trop court ne vide pas le maintien en cours.** C'est l'écart fermé par a263 dans `StoreHeistService` (`:3605`, `:3521`), pas ici.
   - `PvPService.luau:1526`, `PvPService.luau:1580` et `BatService.luau:1018` refusent la fin sans retirer `holds[player]`.
   - Conséquence : « Begin », puis « End » trop tôt (refusé), puis un nouvel « End » passe dès que le temps est écoulé, sans nouvel appui.
   - Faible : la durée reste mesurée par l'horloge du serveur depuis « Begin », et la portée stricte est revérifiée à la fin. Mais le serveur ne voit de toute façon jamais un appui continu (« Cancel » n'est envoyé que par un client honnête) ; le maintien n'est qu'un écart de temps entre deux appels.
4. **`BuyItem` et `BuySkill` : aucune distance à la boutique.** Le serveur vérifie le prix, l'argent et les prérequis (renaissances lues dans un attribut que seul le serveur pose). L'achat se fait de n'importe où (`ShopService.luau:448-466`, `SkillTreeService.luau:252-294`). Faible : le joueur paie avec son propre argent ; c'est un confort d'UI, pas un gain.
5. ~~`RedeemCode` : codes lisibles par le client~~ **Faux, vérifié le 29/11** : la liste des codes est côté serveur depuis a274 (`src/server/Services/Code/GiftCodes.luau`) ; le client (`CodeController`) ne lit que le compte à rebours et les messages. Banc a162 (C1 à C4) : aucun code dans les sources répliquées.

**Aucun remote dont l'effet persistant repose sur ce que le client affirme, en dehors de `ClaimBubble`** : un clic suffit à payer, et seul le rythme des bulles, fixé par le serveur, le borne. Partout ailleurs, l'effet vient d'un état, d'une horloge ou d'un tirage du serveur. `HitWindow` reste à part : l'auto-clic tient le plafond du débit, sans gagner plus que lui.

### Tableau des remotes sensibles

Pour chaque remote, l'effet persistant, puis l'observation du serveur qui le justifie. Verdict : **sûr** (l'effet ne dépend que du serveur), **borné** (le client affirme, mais le serveur borne le gain), **faible** (écart sans gain réel).

| Remote | Effet persistant | Observation du serveur qui le justifie | Verdict |
| --- | --- | --- | --- |
| `TrainTap` | aucun depuis TapBonus 0 (avant : ×1,5 sur la seconde) | gain = temps passé sur le tapis, horloge du serveur et position du personnage (`TrainingService.luau:447`, `:551`) | sûr |
| `TrainLeave` | fin de séance | le joueur ne fait que finir sa propre séance | sûr |
| `ClaimBubble` | Speed (gain par seconde × N) | bulle créée et gardée par le serveur, au joueur, sur le tapis, âge entre 0,4 et 6 s ; **le clic, non** | borné (trou n° 1) |
| `ClaimDaily` | argent, colis, boost | `today()` du serveur, `Rewards.Daily.LastDay` et `Streak` du profil, tuto fini (`RewardService.luau:502`) | sûr |
| `ClaimPlaytime` | palier de temps de jeu | `minutes` du client sert seulement à choisir le palier (doit exister dans `Rewards.Playtime`) ; secondes comptées par `os.clock()` du serveur pendant la session, `Claimed` du profil (`:527`) | sûr |
| `ClaimWeekly` | coffre de la semaine | jours de connexion comptés par le serveur (`touchWeek`), semaine du serveur (`:581`) | sûr |
| `ClaimOffline` | argent hors ligne | `LastSeenAt` et `Income` écrits par le serveur dans le profil, plafond de l'arbre du profil (`OfflineService.luau:310-345`) | sûr |
| `ClaimIndexReward` | récompense de zone complète | objets découverts notés par le serveur (`discover`), `zone` bornée à `Index.ZoneCount` (`IndexService.luau:309`) | sûr |
| `ClaimQuest` | lot de quête | progression ajoutée seulement par des événements du serveur : braquage, colis, argent gagné, tapis, vol, vitrine (`QuestService.luau:239-300`, `:466-482`) | sûr |
| `SpinWheel` | lot de la roue | tour gratuit (`FreeDay`) ou `Extra` du profil, tirage du serveur (`WheelService.luau:218`) | sûr |
| `RedeemCode` | lot d'un code | liste du serveur, dates du serveur, `data.Codes` (usage unique) | sûr (liste côté serveur, a274) |
| `Rebirth` | renaissance | `level` doit valoir le compte du profil + 1 ; argent, objet demandé, rien de volé ni au sol (`RebirthService.luau:433-480`) | sûr |
| `TutorialSkip` | étape du tuto ; dons d'argent du tuto | dons une seule fois par profil (`Tutorial.Gifts`), seulement s'il manque l'argent (`TutorialService.luau:793-816`) ; passer ne donne rien de plus | sûr |
| `BuyItem` | outil, amélioration, aura ou trail | prix de `Config`, `SpendCash` | sûr (pas de distance, trou n° 4) |
| `BuySkill` | niveau de l'arbre | prix de `SkillTree`, voisin ouvert, renaissances (attribut du serveur), `SpendCash` | sûr (pas de distance) |
| `LockShop` | verrou de boutique | compétence et recharge du serveur (`SkillTreeService.luau:396`) | sûr |
| `PawnAsk`, `PawnSellHeld`, `PawnSellAll` | argent contre objets | près du receleur (`isNearStand`) ; prix calculé par le serveur (`priceOfEntry`) ; objet tenu ou liste de l'offre recalculée (`PawnShopService.luau:446-500`) | sûr |
| `DisplayedSellAsk`, `DisplayedSell` | argent contre un objet exposé | sans distance (a314, voulu) ; prix du serveur, objet du profil | sûr |
| `GrabItem` | objet du magasin PNJ porté | maintien chronométré par le serveur, portée stricte à la fin, anti-triche, objet sorti par le serveur (`StoreHeistService.luau:3554-3620`) | sûr |
| `OpenShelfBox` | ouverture d'un colis du rayon | maintien du serveur, portée, témoins ; rareté tirée par le serveur (`:3469-3550`) | sûr |
| `RevealDone` | fin de la cinématique | ne fait qu'avancer la fin d'une cinématique déjà tirée (`:3444`, `MonetizationService.luau:984`) | sûr |
| `StealItem`, `StealFloorItem` | objet d'un autre joueur | maintien du serveur (`PvP.StealGrabTime`), protections, portée, anti-triche (`PvPService.luau:1480-1590`) | sûr (maintien non vidé, trou n° 3) |
| `GrabDropped` | objet tombé au sol | maintien du serveur, anti-triche (`BatService.luau:979-1025`) | sûr (maintien non vidé) |
| `SwingBat` | coup, objet lâché | recharge et dégâts du serveur (`BatService.luau:828`) | sûr |
| `HitWindow` | vitrine cassée, puis braquage | dégâts du serveur, distance, débit régulier 5/s | borné (auto-clic au plafond, trou n° 2) |
| `PlaceBox`, `OpenBox` | colis sous antivol posé ou ouvert | uid dans l'inventaire du profil ; sol cherché par le serveur sous `point` (sa boutique, à portée) ; contenu tiré par le serveur (`UnboxService.luau:1222-1260`) | sûr |
| `PlaceItem`, `PlaceItemAuto`, `PlaceFromReserve`, `UnplaceItem`, `TakeDisplayItem`, `HoldItem`, `EquipBest` | rangement de ses propres objets | uid du profil du joueur, présentoirs de sa boutique ; revenu calculé par le serveur | sûr |
| `EquipTool`, `EquipCosmetic` | outil, aura ou trail porté | `ToolService.Owns` et `ownsDef` sur le profil (`ShopService.luau:468`, `CosmeticService.luau:903`) | sûr |
| `PickPotion`, `UsePotion` | potion en stock, puis effet | potion créée par le serveur, au joueur, pas expirée, distance (sans `Verify`) ; stock du profil (`PotionService.luau:637-700`) | sûr |
| `PromptExtraStands` | ouvre la fenêtre du gamepass | le serveur choisit le pass, vérifie l'étage acheté et qu'il n'est pas possédé ; l'achat passe par Roblox (`MonetizationService.luau:552`) | sûr |
| `Disguise`, `Denounce` | téléportation dans une zone ; police, objet récupéré | compétence, cabine de sa boutique, renaissances, recharge, jour ; maintien, distance et regard mesurés par le serveur (`DisguiseService.luau:498`, `:639`) | sûr |
| `AdminCommand` | tout (argent, objets, interrupteurs) | `AdminService.IsAdmin` : `Admin.UserIds` ou rang du groupe lu par le serveur (`AdminService.luau:198`, `:827`). `value` est borné à 1e15 dans Definitions, mais à 1e30 avec la table 2 de l'économie (remplacé à l'exécution, en bas de `Definitions.luau`) | sûr |
| `SaveSettings`, `SetHotbar` | réglages et barre du profil | bornés par Definitions ; sans effet de jeu | sûr |
| `ReportFocus` | aucun (choix des notifications) | ne sert qu'à `NotificationService` | sûr |
| `FunnelStep` | aucun (mesures) | `FunnelService` n'en tire que des mesures, borné par minute | sûr |

## Partie 2 : liste générée

<!-- debut genere par tools/ironix/inventaire-remotes.py : ne pas modifier a la main -->

50 remotes client → serveur dans `src/shared/Net/Definitions.luau` ; 50 ont au moins un gestionnaire dans `src/server`.
« sous … » : conditions `if` qui entourent le `Connect` (un gestionnaire branché seulement si un interrupteur est vrai au démarrage).
Net contrôle nombre, types, bornes et débit ; les règles de jeu restent dans le gestionnaire.

| Remote | Arguments (bornes de Definitions) | Débit limité | Gestionnaire (fichier:ligne) |
| --- | --- | --- | --- |
| `HitWindow` | windowId : string 1..64 | 5/s régulier (Jitter 0.5) | `src/server/Services/TutorialService.luau:1984 (onHitWindow, l. 1705)`<br>`src/server/Services/WindowService.luau:971 (onHitWindow, l. 561)` |
| `GrabItem` | slotId : string 1..64<br>phase : string 1..8 (Begin/End/Cancel) | 5/s | `src/server/Services/StoreHeistService.luau:4291 (onGrabItem, l. 3554)` |
| `StealItem` | plotIndex : int 1..100<br>slotIndex : int 1..100<br>phase : string 1..8 (Begin/End/Cancel) | 5/s | `src/server/Services/PvPService.luau:1991 (onStealItem, l. 1480)` |
| `PlaceBox` | boxUid : string 1..64<br>point : Vector3 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/UnboxService.luau:1669 (onPlaceBox, l. 1222)` |
| `OpenBox` | boxUid : string 1..64 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/UnboxService.luau:1670 (onOpenBox, l. 1242)` |
| `PlaceItem` | itemUid : string 1..64<br>slotIndex : int 1..100 | 5/s + budget Models (3/s, réserve 6) | `src/server/Services/DisplayService.luau:3163 (onPlaceItem, l. 2361)` |
| `EquipBest` | (aucun) | 1/s + budget Models (3/s, réserve 6) | `src/server/Services/DisplayService.luau:3164 (onEquipBest, l. 2881)` |
| `PlaceItemAuto` | itemUid : string 1..64 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/InventoryService.luau:499 (onPlaceItemAuto, l. 349)` |
| `UnplaceItem` | itemUid : string 1..64 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/InventoryService.luau:500 (onUnplaceItem, l. 461)` |
| `SwingBat` | (aucun) | 3/s | `src/server/Services/BatService.luau:1065 (onSwingBat, l. 828)` |
| `GrabDropped` | dropId : string 1..64<br>phase : string 1..8 (Begin/End/Cancel) | 5/s | `src/server/Services/BatService.luau:1066 (onGrabDropped, l. 979)` |
| `BuyItem` | catalogId : string 1..64 | 4/s | `src/server/Services/ShopService.luau:555 (onBuyItem, l. 448)` |
| `EquipCosmetic` | cosmeticId : string 1..64 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/CosmeticService.luau:932 (onEquipCosmetic, l. 903)` |
| `EquipTool` | toolId : string 1..64 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/ShopService.luau:556 (onEquipTool, l. 468)` |
| `TrainTap` | (aucun) | 6/s | `src/server/Services/TrainingService.luau:690 (onTap, l. 551)` |
| `TutorialSkip` | (aucun) | 1/s | `src/server/Services/TutorialService.luau:1985 (onSkip, l. 1825)` |
| `ClaimDaily` | (aucun) | 2/s | `src/server/Services/RewardService.luau:739 (onClaimDaily, l. 502)` |
| `ClaimPlaytime` | minutes : int 1..1440 | 4/s | `src/server/Services/RewardService.luau:740 (onClaimPlaytime, l. 527)` |
| `ClaimOffline` | (aucun) | 2/s | `src/server/Services/OfflineService.luau:450 (onClaimOffline, l. 306)` |
| `SaveSettings` | music : number 0..1<br>sfx : number 0..1<br>vfx : boolean<br>click : string 1..16 | 4/s | `src/server/Services/SettingsService.luau:79 (onSave, l. 64)` |
| `SetHotbar` | slot1 : string 0..64 (facultatif)<br>slot2 : string 0..64 (facultatif)<br>slot3 : string 0..64 (facultatif)<br>slot4 : string 0..64 (facultatif)<br>slot5 : string 0..64 (facultatif)<br>slot6 : string 0..64 (facultatif) | 4/s | `src/server/Services/HotbarService.luau:115 (onSet, l. 87)` |
| `BuySkill` | id : string 1..32 | 4/s | `src/server/Services/SkillTreeService.luau:541 (onBuySkill, l. 252)` |
| `PickPotion` | uid : string 1..64 | 4/s | `src/server/Services/PotionService.luau:862 (onPickPotion, l. 637)` |
| `PawnAsk` | (aucun) | 4/s | `src/server/Services/PawnShopService.luau:533 (onAsk, l. 458)` |
| `PawnSellHeld` | itemUid : string 1..64 | 2/s | `src/server/Services/PawnShopService.luau:534 (onSellHeld, l. 465)` |
| `PawnSellAll` | count : int 1..200 | 2/s | `src/server/Services/PawnShopService.luau:535 (onSellAll, l. 483)` |
| `AdminCommand` | commandId : string 1..32<br>target : Player (facultatif)<br>value : number 0..1e15 (facultatif)<br>text : string 0..64 (facultatif)<br>text2 : string 0..64 (facultatif) | 5/s | `src/server/Services/AdminService.luau:869` |
| `OpenShelfBox` | slotId : string 1..64<br>phase : string 1..8 (Begin/End/Cancel) | 5/s | `src/server/Services/StoreHeistService.luau:4292 (onOpenShelfBox, l. 3469)` |
| `StealFloorItem` | plotIndex : int 1..100<br>itemUid : string 1..64<br>phase : string 1..8 (Begin/End/Cancel) | 5/s | `src/server/Services/PvPService.luau:1995 (onStealFloorItem, l. 1538) ; sous if Floor` |
| `UsePotion` | potionId : string 1..64 | 4/s | `src/server/Services/PotionService.luau:863 (onUsePotion, l. 692)` |
| `TrainLeave` | (aucun) | 4/s | `src/server/Services/TrainingService.luau:691 (onLeave, l. 563)` |
| `ClaimIndexReward` | zone : int 1..100 (facultatif) | 2/s | `src/server/Services/IndexService.luau:435 (onClaimIndexReward, l. 309)` |
| `HoldItem` | itemUid : string 1..64 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/HeldItemService.luau:484 (onHoldItem, l. 379)` |
| `PromptExtraStands` | (aucun) | 1/s | `src/server/Services/MonetizationService.luau:1924 (onPromptExtraStands, l. 552) ; sous if Monetization.ExtraStands.Gate` |
| `TakeDisplayItem` | itemUid : string 1..64 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/InventoryService.luau:501 (onTakeDisplayItem, l. 465)` |
| `RedeemCode` | code : string 1..20 | 1/s | `src/server/Services/CodeService.luau:174 (onRedeem, l. 152)` |
| `Rebirth` | level : int 1..1000 | 1/s | `src/server/Services/RebirthService.luau:580 ; sous if not (Rebirths.Enabled or IS_STUDIO)`<br>`src/server/Services/RebirthService.luau:584` |
| `LockShop` | (aucun) | 2/s | `src/server/Services/SkillTreeService.luau:542 (onLockShop, l. 396)` |
| `ClaimWeekly` | (aucun) | 2/s | `src/server/Services/RewardService.luau:741 (onClaimWeekly, l. 581)` |
| `RevealDone` | revealId : string 1..64 | 2/s | `src/server/Services/MonetizationService.luau:1851 (onCrateRevealDone, l. 984)`<br>`src/server/Services/StoreHeistService.luau:4295 (onRevealDone, l. 3444)` |
| `PlaceFromReserve` | itemUid : string 1..64 | 4/s + budget Models (3/s, réserve 6) | `src/server/Services/DisplayService.luau:3165 (onPlaceFromReserve, l. 2990)` |
| `DisplayedSellAsk` | itemUid : string 1..64 | 4/s | `src/server/Services/PawnShopService.luau:537 (onDisplayedAsk, l. 405)` |
| `DisplayedSell` | itemUid : string 1..64 | 4/s | `src/server/Services/PawnShopService.luau:538 (onDisplayedSell, l. 417)` |
| `ClaimBubble` | bubbleId : string 1..64 | 4/s | `src/server/Services/BubbleService.luau:186` |
| `ClaimQuest` | slot : int 1..3 | 2/s | `src/server/Services/QuestService.luau:463 (onClaimQuest, l. 301)` |
| `SpinWheel` | (aucun) | 1/s | `src/server/Services/WheelService.luau:406 (onSpinWheel, l. 218)` |
| `ReportFocus` | focused : boolean | 2/s | `src/server/Services/NotificationService.luau:335 (onReportFocus, l. 285)` |
| `FunnelStep` | step : string 1..24<br>value : number 0..100000 (facultatif) | 4/s | `src/server/Services/FunnelService.luau:492 (onClientStep, l. 264)` |
| `Disguise` | zone : int 1..6 | 1/s | `src/server/Services/DisguiseService.luau:813 (onDisguise, l. 498)` |
| `Denounce` | storeName : string 1..64<br>phase : string 1..8 (Begin/End/Cancel) | 4/s | `src/server/Services/DisguiseService.luau:814 (onDenounce, l. 639)` |

<!-- fin genere -->
