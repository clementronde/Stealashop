# Audit réseau et fps — phase 1 (29/11/2026)

Demande de Clément : « une analyse de réseau du jeu pour chaque action et une analyse fps du jeu pour voir quelles
améliorations faire ».

**Cadre de cette phase.** Lecture seule, sans Play. Code lu sur `origin/main` au commit `6ec6e71c` (après `git fetch`).
Scène lue dans le Studio DEV, en Edit, par `execute_luau` (lecture seule). Rien n'a été changé : ni Studio, ni `src/`,
ni le dépôt. Les dossiers `_PROTO_*`, `_ECOUTE_*` et `_BENCH_*` ont seulement été comptés.

**Ce que ce document ne sait pas encore.** Les tailles réseau sont des **estimations** tirées du code (types et
longueurs des arguments). Les triangles et les draw calls ne se lisent qu'en Play (`SceneAnalysisService`). Tout
chiffre « mesuré » viendra de la phase 2 (section 4).

Skills Roblox suivis : `rbx-perf-profiling` (LibMP, MicroProfiler), `rbx-network-simulator` (ping, Stats, sondes),
`rbx-scene-analysis` (repères : environ 800 000 triangles et 600 draw calls pour tenir 60 i/s sur la plupart des
appareils ; ombres comptées à part).

Travail déjà fait sur le sujet, relu : `docs/claude/notes/perf-telephone.md` (mesures du 11/11 et du 14/11, vague 39,
passe 2 a139) et `src/shared/Config/PerfClient.luau`. Ce document ne refait pas ces mesures ; il les cite.

---

## 0. En bref

Le réseau du jeu est **sain du côté des remotes** : 81 remotes, tous déclarés dans `Net/Definitions`, chaque remote
client → serveur a une limite de débit, et un budget partagé (`Models`, 3/s, réserve 6) couvre ceux qui créent des
modèles. Aucun remote n'est envoyé à chaque image.

Le coût réseau vient d'ailleurs : de **ce que le serveur déplace lui-même à chaque image** (fourgon blindé, mur de
nuit, rideaux), de **textes réécrits par le serveur chaque seconde** (montants des plaques), de **la vitesse des
vigiles réécrite presque à chaque image**, et d'un **gros attribut envoyé à tous** (`InventoryState`).

Les fps dépendent surtout de **la scène** : 45 400 pièces dans la map, dont 20 000 dans le hub, 26 000 qui projettent
une ombre, 411 SurfaceGui sans distance max, des particules d'auras jusqu'à 1 100 vivantes par joueur, et un rayon de
streaming (1 024 studs) qui charge toute la map chez chaque joueur.

---

## 1. Le réseau, d'après le code

### 1.0 Comment lire les tailles

Estimation par appel : environ 15 octets d'en-tête, plus les arguments. Chaîne : longueur + 2. Nombre : 9. Vector3 :
13. Booléen : 1. Player ou Instance : environ 6. Un `windowId` ou un `slotId` fait 15 à 30 caractères ; un `itemUid`
(GUID) en fait 38.

Pour la réplication automatique (propriétés, attributs), compter environ 20 à 30 octets par changement de propriété
(référence de l'instance, propriété, valeur). Une pièce ancrée déplacée par le serveur envoie son `CFrame` à chaque
image où elle bouge.

Les noms « 1 joueur » et « tous » disent qui reçoit. « Tous » = `FireAllClients`, soit 6 envois.

### 1.1 Les 81 remotes

`src/shared/Net/Definitions.luau` : 51 client → serveur, 30 serveur → client, dont 2 non fiables (`WindowHP`,
`WindowHit`). Net vérifie la forme et le débit ; les règles du jeu sont dans les services.

#### Client → serveur (51)

Débit = appels acceptés par joueur et par seconde (au-delà, ignoré). « Models » = budget partagé de 3/s, réserve 6.

| Remote | Qui envoie, quand | Débit max | Taille ≈ | Remarque |
| --- | --- | --- | --- | --- |
| HitWindow | HitController, un coup toutes les 0,2 s tant qu'on frappe (vitrine, porte, camion, fourgon) | 5/s (seau, Jitter 0,5) | 40 o | Le flux client le plus régulier : 200 o/s par frappeur |
| GrabItem | Maintien sur un objet sorti au rayon : Begin, End, Cancel | 5/s | 40 o | |
| OpenShelfBox | Maintien sur un colis du rayon : Begin, End | 5/s | 40 o | Le tirage part ensuite dans RevealStarted |
| StealItem | Maintien sur un objet exposé d'un autre joueur | 5/s | 30 o | |
| StealFloorItem | Maintien sur un objet sous antivol au sol d'un autre | 5/s | 55 o | |
| GrabDropped | Maintien sur un objet tombé | 5/s | 50 o | |
| SwingBat | Clic batte | 3/s (recharge 0,8 s au serveur) | 15 o | |
| PlaceBox | Poser un objet sous antivol au sol de sa boutique | 4/s + Models | 70 o | |
| OpenBox | Reprendre un objet posé au sol | 4/s + Models | 55 o | |
| PlaceItem / PlaceItemAuto / PlaceFromReserve | Exposer un objet | 5/s, 4/s, 4/s + Models | 55 o | Chaque pose crée un modèle répliqué (1.3) |
| UnplaceItem / TakeDisplayItem | Retirer un objet exposé | 4/s + Models | 55 o | |
| EquipBest | Bouton « Equip Best » | 1/s + Models | 15 o | Un appel, jusqu'à 20 poses (rafale de modèles) |
| HoldItem | Mettre un objet en main (barre du bas) | 4/s + Models | 55 o | Crée un Tool répliqué |
| EquipTool / EquipCosmetic | Équiper une arme, une aura, un trail | 4/s + Models | 35 o | L'aura est clonée par le serveur dans le perso (1.3) |
| BuyItem | Acheter (armes, auras) | 4/s | 35 o | |
| BuySkill | Acheter un niveau de l'arbre | 4/s | 30 o | |
| TrainTap | Clic sur le tapis | 6/s | 15 o | **Ne rapporte plus rien** (Training.TapBonus = 0 depuis le 28/11) : trafic inutile |
| TrainLeave | Le joueur bouge sur le tapis | 4/s | 15 o | |
| ClaimBubble | Clic sur une bulle du tapis | 4/s | 30 o | |
| ClaimDaily / ClaimWeekly / ClaimOffline / ClaimQuest / ClaimIndexReward / ClaimPlaytime | Boutons des récompenses | 2 à 4/s | 15 à 25 o | Rares |
| SpinWheel / RedeemCode / Rebirth / Disguise / PromptExtraStands / TutorialSkip | Boutons | 1/s | 15 à 40 o | Rares |
| UsePotion / PickPotion | Boire, ramasser une potion | 4/s | 35 o | |
| PawnAsk / PawnSellHeld / PawnSellAll | Receleur | 4/s, 2/s, 2/s | 15 à 55 o | |
| DisplayedSellAsk / DisplayedSell | Vendre depuis UI_Displayed | 4/s | 55 o | |
| LockShop | Verrouiller sa boutique | 2/s | 15 o | |
| Denounce | Maintien « Call the police » (déguisé) | 4/s | 40 o | |
| SaveSettings | Réglages (le client attend 0,5 s) | 4/s | 40 o | |
| SetHotbar | Barre du bas rangée (le client regroupe 0,5 s) | 4/s | jusqu'à 250 o | |
| RevealDone | Fin de la cinématique d'ouverture | 2/s | 40 o | |
| ReportFocus | Fenêtre au premier plan ou non | 2/s | 15 o | |
| FunnelStep | Analytique | 4/s (et par minute au service) | 40 o | |
| AdminCommand | Panel admin (admins seulement) | 5/s | jusqu'à 180 o | |

**Avis.** Toutes les entrées ont une limite. Aucune n'envoie de valeur sensible (le serveur décide argent, PV,
raretés, prix). Le seul flux régulier est HitWindow (5/s), petit. Rien à corriger côté sécurité ici, sauf TrainTap,
devenu inutile.

#### Serveur → client (30)

Le serveur n'est pas limité par Net : la fréquence vient du service.

| Remote | Qui envoie, quand | Fréquence | Taille ≈ | Reçu par |
| --- | --- | --- | --- | --- |
| WindowHit (non fiable) | WindowService, chaque coup validé (vitrine, porte, camion, fourgon) | ≤ 5/s par frappeur | 60 o | Le frappeur + joueurs à moins de 100 studs (Shatter.HitBroadcastRadius) |
| WindowHP (non fiable) | WindowService, PV d'une vitre (coup ou régénération à 2 Hz) | ≤ 5 à 10/s par vitre frappée | 55 o | **Tous**, même loin |
| WindowBroken | WindowService, vitrine cassée | 1 par casse | 45 o | Tous |
| HeistTimer | WindowService, StoreHeistService : chrono police ou HEIST | 1 à 3 par braquage | 45 o | Frappeurs, intrus |
| GlassThrow | GlassThrowService, intrus projeté à travers une vitre de boutique | 3-4 par projection | 70 o | Tous |
| ChaseState | GuardService, début et fin de poursuite | 2 par poursuite | 20 o | Le poursuivi |
| CatchScene | GuardService, capture mise en scène | 1 par capture | 50 o | L'attrapé |
| TheftAlert | PvPService, TheftAlertService | 2+ par vol | 50 o | La victime |
| CameraSpotted | SkillTreeService, vitrine d'une boutique frappée | ≤ 1 par coup | 25 o | Le propriétaire |
| RevealStarted | StoreHeistService, MonetizationService : début d'une ouverture de colis | 1 par ouverture | 250 à 400 o (plan ≤ 256) | Tous (le client ignore au-delà de 300 studs) |
| RevealEnded | Fin de la cinématique | 1 par ouverture | 40 o | Tous |
| ItemSecured | UnboxService, objet ramené en zone safe | 1 | 50 o | 1 joueur |
| Fireworks | CelebrationService, objet ramené | 1 | 15 o | Tous |
| ServerWin | CelebrationService, autre joueur qui ramène (≥ Announce.ServerWin.Gap) | ≤ 1 par écart | 30 o | Tous sauf lui |
| CashCollect | DisplayService, passage sur une plaque | 1 par plaque ramassée | 35 o | Tous |
| Notify | 41 appels dans les services ; FireAll pour FortuneTower, ItemRain, TruckEvent | Événements | ≤ 230 o | 1 joueur ou tous |
| Announce | Annonces à tout le serveur | Rares | ≤ 750 o | Tous |
| BigAnnounce | Gros objet ramené sur un autre serveur | ≤ 1 par ShowGap | ≤ 900 o | Tous |
| TutorialStep | TutorialService (Tick 0,5 s, si ça change) | ≤ 2/s pendant le tuto | 60 o | 1 joueur |
| BubbleSpawn / BubbleGone | BubbleService, bulles du tapis | 1 toutes les 2-3 s par joueur au tapis | 40 o | 1 joueur |
| PotionSpawned / PotionRemoved | PotionService | Rares | 60 o | 1 joueur |
| PawnOffer / PawnSold | PawnShopService | À la demande | 70 o | 1 joueur |
| DisplayedSellPrice / DisplayedSold | PawnShopService | À la demande | 55 o | 1 joueur |
| WheelResult / CodeResult / AdminResult | Réponses | À la demande | ≤ 230 o | 1 joueur |

**Avis.** Pas de remote à chaque image. Deux FireAll pourraient viser seulement les joueurs proches : `WindowHP`
(comme WindowHit, rayon de 100 studs) et `CashCollect` (gerbe d'argent visible de près seulement). Le gain est petit.

### 1.2 Action par action

Chaque tableau donne ce qui part sur le réseau : remotes **et** réplication automatique (attributs, propriétés,
modèles créés, physique).

#### Courir sur le tapis (entraînement)

| Étape | Ce qui part | Sens, destinataires | Fréquence | Taille ≈ | Remarque |
| --- | --- | --- | --- | --- | --- |
| Monter | Rien du client (TrainingService regarde la position à chaque Heartbeat) ; attribut `TrainingMachine` du Player | Serveur → tous | 1 | 30 o | Bien : pas de remote pour monter |
| Pendant la séance | Attributs `Speed`, `ShownSpeed`, `WalkSpeed` du Player (StatsService) | Serveur → tous | 1/s (gain par seconde) | 3 × 30 o | Visibles de tous, normal (BB, classement) |
| Clics | TrainTap | Client → serveur | ≤ 6/s | 15 o | Inutile depuis TapBonus = 0 |
| Bulles | BubbleSpawn, BubbleGone, ClaimBubble | 1 joueur | 1 toutes les 2-3 s | 40 o | |
| Descendre | TrainLeave ; attribut TrainingMachine = nil | Client → serveur, puis tous | 1 | 15 o | |
| Effets | TreadmillFxController, côté client | — | — | 0 | Local |

Coût total : moins de 200 o/s par joueur. Rien à corriger, sauf TrainTap.

#### Frapper une vitre, la casser

| Étape | Ce qui part | Sens, destinataires | Fréquence | Taille ≈ | Remarque |
| --- | --- | --- | --- | --- | --- |
| Chaque coup | HitWindow | Client → serveur | 5/s | 40 o | Seau à jetons : pas de coup perdu |
| Écho du coup | WindowHit (non fiable) | Frappeur + joueurs à < 100 studs | 5/s par frappeur | 60 o | Bien ciblé |
| PV | WindowHP (non fiable) | **Tous** | ≤ 5 à 10/s par vitre | 55 o | Pourrait suivre le rayon de WindowHit |
| Premier coup | HeistTimer (police) ; témoins : attributs WitnessState, WitnessFill, WitnessRate, WitnessAt | Frappeurs ; tous | 1 ; 1 par changement d'état | 45 o ; 4 × 30 o | Bien : la jauge du témoin est une pente, pas une valeur par image |
| Témoin qui marche, police | Physique des Humanoids du serveur (1.3) | Tous | Continue | ≈ 1 à 3 Ko/s par PNJ qui bouge | À mesurer (PhysicsReceiveKbps) |
| Casse | WindowBroken (tous) ; attributs Broken, HP ; StoreHeistService : attributs du magasin (Open, EndsAt…) ; HeistTimer | Tous | 1 | ≈ 300 o | Les 40 éclats sont faits par chaque client (ShatterController) : 0 réseau |
| Creux dans le verre | `GeometryService:FragmentAsync` chez chaque client à < 100 studs | — | 5/s | 0 réseau | Coût CPU à mesurer sur téléphone (attributs CarveLastMs, CarveMaxMs de Workspace/_ShatterFX) |

Coût total : environ 0,5 à 1 Ko/s par frappeur, plus la physique des PNJ. Correct.

#### Frapper un colis et l'ouvrir

| Étape | Ce qui part | Sens, destinataires | Fréquence | Taille ≈ | Remarque |
| --- | --- | --- | --- | --- | --- |
| Maintien | OpenShelfBox Begin puis End | Client → serveur | 2 appels | 40 o | |
| Début | 5 attributs du colis (ShelfOpenState : By, At, Luck, RevealAt, State), attribut Protected du Player, attribut Ceiling du magasin | Tous | 1 | ≈ 250 o | |
| Cinématique | RevealStarted (plan de l'ouverture, tiré par le serveur) | Tous | 1 | 250 à 400 o | Bien : les coups sur le colis sont joués par chaque client d'après le plan, sans un message par coup |
| Fin | RevealDone (ouvreur), RevealEnded (tous) | | 1 + 1 | 40 o | |
| Objet | Modèle ITM cloné par le serveur (3,7 pièces en moyenne, 11 au plus), attributs (ItemId, Rarity, Income, Weight…) | Tous | 1 | ≈ 2 à 5 Ko | Création d'instances |

Coût total : quelques Ko par ouverture, une fois. Rien à corriger.

#### Prendre un objet, le porter, être poursuivi, être attrapé

| Étape | Ce qui part | Sens, destinataires | Fréquence | Taille ≈ | Remarque |
| --- | --- | --- | --- | --- | --- |
| Prise | GrabItem Begin/End ; CarryService soude le modèle au perso, crée BB_Item (BillboardGui) et un Highlight ; attribut `Carrying` du Player | Tous | 1 | ≈ 2 à 4 Ko | Le modèle suit le perso du joueur : pas de coût en plus |
| Vigile | GuardService clone un vigile (27 à 44 pièces, Humanoid, Animator, dossier Animations) ; ChaseState | Tous ; le poursuivi | 1 par poursuite | ≈ 10 à 20 Ko (à mesurer) | |
| Poursuite | Physique du vigile (serveur propriétaire) ; **WalkSpeed et vitesse des pistes réécrites presque à chaque image** | Tous | ≈ 60/s par vigile | ≈ 1 à 3 Ko/s par vigile, plus la physique | Voir 1.4, risque R4 |
| Ruée, lampe | Attributs ChaseLaw, GuardTarget du vigile | Tous | Au changement | 30 o | |
| Capture | CatchScene (attrapé) ; Notify ; animation Catch du vigile (Animator serveur) ; ragdoll (Guard/CatchRagdoll, DEV) | 1 joueur ; tous | 1 | ≈ 1 Ko | |
| Objet qui tombe ou revole | Modèle déplacé par le serveur (PivotTo à chaque image, ≤ 1,5 s) | Tous | 3,7 pièces × 60/s | ≈ 5 Ko/s pendant 1,5 s | Court |
| Arrivée en zone safe | ItemSecured (1 joueur), Fireworks (tous), ServerWin (les autres), Announce éventuelle | | 1 | ≈ 100 à 800 o | |
| Foule de PNJ | WitnessCrowdController, côté client | — | — | 0 | Local, plafonnée (MaxCrowds 2, 1 sur appareil faible) |

Coût total : la poursuite est l'action la plus chère en continu (physique du vigile + vitesse réécrite). À mesurer avec
6 joueurs et 6 poursuites (MaxActivePerServer = 6).

#### Poser un objet dans sa boutique, encaisser

| Étape | Ce qui part | Sens, destinataires | Fréquence | Taille ≈ | Remarque |
| --- | --- | --- | --- | --- | --- |
| Poser | PlaceItemAuto (ou PlaceItem, PlaceFromReserve) | Client → serveur | 1 | 55 o | |
| Modèle exposé | DisplayService clone le modèle ITM + halo de rareté (RarityHalo : lumière, particules, BillboardGui, 8 à 10 Beams du Légendaire au Secret) | Tous | 1 par objet | ≈ 3 à 8 Ko (à mesurer) | EquipBest : jusqu'à 20 d'un coup, soit 60 à 160 Ko vers chaque joueur |
| Inventaire | **Attribut `InventoryState` du Player** : tout l'inventaire en texte (≈ 90 o par objet, ≈ 5 Ko pour 55 objets) | **Tous** | À chaque changement | ≈ 5 Ko × 6 | **Seul le propriétaire le lit** (DisplayController, DisplayedController, GainController, InventoryController lisent tous `localPlayer`) |
| Revenus | **Texte des plaques (`AmountGui` SurfaceGui, TextLabel.Text) réécrit par le serveur** chaque seconde ; attribut CashRegister de la parcelle | **Tous** | 1/s par plaque qui change : jusqu'à 6 × 24 = 144/s | ≈ 4 à 5 Ko/s permanents par joueur | Voir 1.4, risque R3 |
| Encaisser | Pas de remote (DisplayService regarde la position toutes les 0,1 s) ; attributs Cash, Collected du Player ; CashCollect | Tous | 1 par plaque | 35 o + 60 o | Bien |
| Encaissement auto (gamepass) | Attributs Cash, Collected | Tous | 1/s | 60 o | |

#### Ouvrir les fenêtres d'UI, acheter

| Étape | Ce qui part | Remarque |
| --- | --- | --- |
| Ouvrir une fenêtre | Rien (UI locale, attributs déjà là) ; sauf PawnAsk, DisplayedSellAsk (une question, une réponse) | Bien |
| Acheter une arme, une aura | BuyItem, puis EquipTool ou EquipCosmetic ; le serveur clone le Tool (≈ 4 pièces) ou l'aura (3 à 47 pièces, jusqu'à 12 émetteurs) dans le perso | L'aura de chaque joueur est rendue chez tous (fps, 2.6) |
| Arbre de compétences | BuySkill ; attribut `Skill_<Id>` du Player | |
| Robux | MarketplaceService (Roblox) ; PromptExtraStands | |
| Récompenses, roue, codes | Claim*, SpinWheel, RedeemCode, réponses à 1 joueur | |
| Réglages, barre du bas | SaveSettings, SetHotbar regroupés par le client (0,5 s) | Bien |

Le réseau des fenêtres est négligeable. Leur coût est côté client (2.7).

#### La nuit

| Étape | Ce qui part | Sens, destinataires | Fréquence | Taille ≈ | Remarque |
| --- | --- | --- | --- | --- | --- |
| Phases | 3 attributs du Workspace (NightPhase, fin de phase, tombée) | Tous | 3 par cycle de 10 min | 100 o | Bien : le ciel et les lampadaires sont faits par chaque client (SkyController) |
| Mur de nuit | **NightCycleService déplace le mur par `PivotTo` à chaque Heartbeat** : 162 pièces, 3 s à la montée, 2 s à l'aube | Tous | 162 × 60 = ≈ 9 700 CFrame/s | ≈ 250 Ko/s pendant 3 s (≈ 0,7 Mo), puis 2 s | Voir R2 |
| Vigiles de nuit | 12 clones de NightGuard (30 pièces, SpotLight) ; physique de 12 Humanoids en ronde | Tous | 12 créations ; continue | ≈ 150 Ko d'un coup ; ≈ 12 à 36 Ko/s (à mesurer) | Mesuré le 11/11 en solo : DataSend 2,9 (sans la physique) |
| Témoins | Retirés (Parent = nil), puis remis à l'aube : 12 modèles de 26 à 40 pièces renvoyés | Tous | 2 par cycle | ≈ 100 à 200 Ko à l'aube | |
| Rayons | RefillAll : un magasin par image ; jusqu'à 120 colis clonés (≈ 8 pièces chacun) | Tous | 1 par nuit | ≈ 200 à 400 Ko étalés sur 12 images | Étalé : bien |
| Annonces | Notify ou Announce des gros colis (groupées) | Tous | 1 | ≤ 750 o | |

#### Le camion et les événements

| Événement | Ce qui part | Remarque |
| --- | --- | --- |
| Camion (TruckEvent, allumé en PROD) | Clone du camion (265 à 355 pièces ancrées, 17 à 20 émetteurs, 5 à 9 lumières, 2 conducteurs) ; attributs ArriveUpright, ArriveEndsAt ; **l'arrivée est jouée par une copie locale chez chaque client** (TruckController) ; coups : HitWindow, WindowHit ; conducteurs : physique | Bon modèle à copier pour le fourgon |
| **Fourgon blindé (ArmoredVan, allumé en PROD)** | Clone de 182 pièces ancrées, puis **`PivotTo` du modèle à chaque Heartbeat pendant 150 s** (ArmoredVan.TravelTime), toutes les 30 min | 182 × 60 = **≈ 11 000 CFrame/s** vers chaque joueur, ≈ 250 à 300 Ko/s, pendant 2 min 30 : **le plus gros flux du jeu** (R1) |
| Fortune Tower, pluie d'objets, potions, roue | Notify à tous ; modèles créés ; PotionSpawned à 1 joueur | Ponctuel |
| Feux d'artifice, ServerWin | 1 remote vide ou 1 Vector3 | Local ensuite |

#### Braquer un autre joueur

| Étape | Ce qui part | Remarque |
| --- | --- | --- |
| Casser la porte | HitWindow, WindowHit, WindowHP (comme une vitrine) ; CameraSpotted au propriétaire | |
| Prendre | StealItem Begin/End ; TheftAlert à la victime ; portage comme un objet PNJ | |
| Batte | SwingBat (le serveur choisit la cible) ; objet qui tombe | |
| Vitre de boutique | GlassThrow à tous (3-4 messages) ; trou fait par FragmentAsync chez chaque client | |
| Défense, pièges | ShopDefenseService (sync 1 s), TrapService (coupé en PROD) | |
| Contrôle des autres boutiques | PvPController relit les objets exposés des autres toutes les 0,2 s (client) | Mesure en attente (T-050) |

### 1.3 Ce qui se réplique tout seul

**Pièces déplacées par le serveur à chaque image (`PivotTo` dans un Heartbeat).** Chaque pièce ancrée envoie son
CFrame à chaque image.

| Qui | Pièces | Durée | Fréquence | Volume estimé par joueur |
| --- | --- | --- | --- | --- |
| Fourgon blindé (ArmoredVanService l.810) | 182 | 150 s, toutes les 30 min | 60/s | ≈ 11 000 CFrame/s, 250 à 300 Ko/s |
| Mur de nuit (NightCycleService l.512) | 162 | 3 s et 2 s par cycle | 60/s | ≈ 9 700 CFrame/s pendant 3 s |
| Rideaux des 12 magasins (StoreHeistService l.1686, l.1712) | 11 chacun | 0,4 s et 0,8 s | 60/s | ≈ 660 CFrame/s, court |
| Objet qui revole au rayon (l.1409), colis d'événement (l.1168) | 4 à 8 | ≤ 1,5 s | 60/s | Faible |

Aucun `TweenService:Create` côté serveur (TweenService n'y sert qu'à `GetValue`). Les `ScaleTo` du serveur (vigiles,
objets exposés, portage) sont faits avant la mise dans le Workspace : pas de coût réseau en plus.

**Humanoids possédés par le serveur (physique répliquée à tous).** Dans la map : 12 témoins (marchent toute la
journée), 4 vendeurs et 3 rigs (immobiles). En jeu : vigiles de poursuite (6 au plus), policiers, conducteurs, 12
vigiles de nuit, et en DEV 12 vigiles de ronde de jour (Features.GuardDayPatrolDev, coupé en PROD). Les 527 pièces non
ancrées de la map sont toutes dans ces PNJ : aucune pièce libre qui roule.

**Propriétés réécrites souvent.**

| Quoi | Où | Fréquence | Destinataires |
| --- | --- | --- | --- |
| Texte des plaques (TextLabel.Text, AmountGui.Enabled) | DisplayService.showPads, chaque seconde | ≤ 144/s | Tous |
| Humanoid.WalkSpeed du vigile + AnimationTrack:AdjustSpeed (Walk, Run…) | GuardService.distanceRuleStep → setWalkSpeed, seuil 0,05 stud/s | ≈ 60/s par vigile en poursuite | Tous |
| Attributs Speed, ShownSpeed, WalkSpeed du Player | StatsService | 1/s au tapis | Tous |
| Attribut CashRegister de la parcelle | DisplayService.publish | 1/s par parcelle | Tous |
| Attribut InventoryState (≈ 5 Ko) | InventoryService.sync, contrôle toutes les 0,5 s, écrit s'il change | À chaque changement | Tous |

**Créé ou détruit souvent.** Objets exposés avec halo (à chaque pose), vigiles (à chaque poursuite), colis (chaque
nuit), témoins (chaque nuit et chaque aube), camion (≈ 300 pièces) et fourgon (182) à chaque événement, auras clonées
dans le perso. Les éclats, foules, cinématiques, feux d'artifice et effets d'ouverture sont créés côté client : bien.

### 1.4 Les risques réseau, du plus cher au moins cher

| N° | Risque | Cause | Correction proposée | Qui |
| --- | --- | --- | --- | --- |
| R1 | Fourgon blindé : ≈ 11 000 CFrame/s pendant 150 s, en PROD | `model:PivotTo` dans un Heartbeat serveur sur 182 pièces | Faire comme le camion : le serveur pose l'heure de départ et le chemin (attributs), chaque client déplace une copie locale ; côté serveur, une seule pièce invisible (cible des coups, collision) ou le modèle posé seulement de temps en temps | Code (Cantin) |
| R2 | Mur de nuit : ≈ 9 700 CFrame/s pendant 3 s, et 2 s à l'aube ; rideaux de même (petit) | `PivotTo` dans un Heartbeat serveur | Le serveur pose le mur fermé ou ouvert d'un coup (collision), chaque client anime la montée (TweenService local, attribut d'heure) | Code (Cantin) |
| R3 | Montants des plaques : jusqu'à 144 changements de texte par seconde vers chaque joueur, en continu | DisplayService réécrit chaque `TextLabel.Text` côté serveur | Le serveur pose un attribut par plaque (montant au dernier relevé, débit $/s, heure) au changement ; chaque client calcule et écrit le texte, seulement pour les plaques proches de sa caméra | Code (Cantin) |
| R4 | Vitesse des vigiles réécrite presque à chaque image pendant une poursuite | Seuil de 0,05 stud/s sur une vitesse qui varie en continu (loi V3) ; chaque changement relance aussi AdjustSpeed des pistes, répliqué par l'Animator serveur | Arrondir la vitesse (0,5 stud/s) ou ne l'écrire qu'à 10 Hz ; AdjustSpeed seulement si la vitesse de pas change de plus de 5 % | Code (Cantin), à vérifier avec la poursuite V3 |
| R5 | InventoryState (≈ 5 Ko) envoyé aux 6 joueurs à chaque changement, alors que seul le propriétaire le lit | Attribut d'un Player, répliqué à tous | Le mettre sur un objet que seul le propriétaire reçoit (dans son PlayerGui) ou l'envoyer par un remote à 1 joueur | Code (Cantin) |
| R6 | Physique de PNJ toute la journée : 12 témoins (et 12 vigiles de ronde en DEV) | Humanoids serveur qui marchent, répliqués à tous (le rayon de streaming couvre toute la map) | Rayon de streaming plus petit (2.1) ; vigiles de ronde seulement si un joueur est dans la zone | Code (Cantin), map |
| R7 | WindowHP envoyé à tous | FireAll | Même rayon que WindowHit (100 studs) | Code (Cantin), petit |
| R8 | TrainTap envoyé jusqu'à 6/s pour rien | TapBonus = 0 | Ne plus l'envoyer (le garder dans Definitions si on le rallume) | Code (Cantin), petit |
| R9 | Rafales de création : EquipBest (20 objets avec halo), témoins à l'aube, camion | Instances créées d'un coup | Acceptable ; à mesurer sur 3G simulée (phase 2) | — |

---

## 2. Les fps, d'après la scène et le code

### 2.1 Réglages globaux

| Réglage | Valeur | Avis |
| --- | --- | --- |
| StreamingEnabled | true | Bien |
| StreamingTargetRadius | **1 024** studs | La map entière tient dans 1 000 × 600 studs (hub x ≈ −290 à +30, zone 6 x ≈ 720 à 920) : **tout est chargé chez chaque joueur**, partout. Le streaming n'allège rien. |
| StreamingMinRadius | 64 | |
| StreamingIntegrityMode | PauseOutsideLoadedArea | Bien |
| StreamOutBehavior | Opportunistic | Bien (Roblox retire au besoin) |
| ModelStreamingMode des modèles | Default 7 161, Atomic 393, Persistent 1 | |
| Model.LevelOfDetail | Automatic partout (7 555 modèles) | Aucun modèle en StreamingMesh : rien n'est remplacé par une silhouette au loin |
| Éclairage | Migré vers l'éclairage unifié (attribut RBX_LightingTechnologyUnifiedMigration ; technologie d'origine 3 = ShadowMap). `Technology` n'est pas lisible par script : à regarder dans les Propriétés | |
| GlobalShadows | true | Ombres du soleil sur toute la scène |
| Effets de Lighting | Bloom (taille 16), SunRays, ColorCorrection, Atmosphere (Haze 1,2) allumés ; DepthOfField coupé | Raisonnable ; flou d'UI (BlurEffect UiBlur) à l'ouverture des grandes fenêtres |

### 2.2 La scène par zone (Workspace/Map)

« Petites » = pièces de moins de 8 studs³. « Neon loin » = Neon de 20 studs ou plus. Lumières : total (allumées de
jour) ; aucune n'a d'ombres. Particules : émetteurs (allumés) et débit total par seconde.

| Zone | Instances | Pièces | dont Part / MeshPart / Union | MeshId uniques | Ombre portée | dont petites | Glass | Neon (loin) | Semi-transp. | Lumières | Particules | Beams | SurfaceGui | Textures / SA | Humanoids |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Hub | 24 353 | **19 999** | 19 622 / 377 / 0 | 72 | **10 425** | 7 202 | 6 | 27 (0) | 92 | 59 (31) | 89 (17) · 60/s | 0 | 68 (+7 BB) | 6 / 0 | 7 |
| Zone 1 | 4 831 | 2 820 | 1 588 / 120 / 1 112 | 62 | 2 128 | 1 764 | 156 | 14 (10) | 77 | 22 (14) | 7 (5) · 15/s | 0 | 55 | 0 / 16 | 2 |
| Zone 2 | 6 227 | 4 480 | 3 461 / 120 / 899 | 62 | 2 797 | 2 111 | 415 | 120 (10) | 290 | 34 (24) | 37 (37) · **502/s** | 0 | 47 | 0 / 16 | 2 |
| Zone 3 | 8 069 | 5 340 | 3 854 / 122 / 1 364 | 60 | 2 978 | 2 349 | 81 | **1 607** (67) | 187 | 67 (38) | 18 (18) · 45/s | 109 | 70 | 0 / 18 | 2 |
| Zone 4 | 6 306 | 4 402 | 3 394 / 104 / 904 | 52 | 3 366 | 2 784 | 259 | 181 (23) | 161 | 26 (26) | 9 (7) · 13/s | 6 | 52 | 0 / 0 | 2 |
| Zone 5 | 6 269 | 3 552 | 2 539 / 162 / 851 | 62 | 2 291 | 1 562 | 306 | 61 (10) | 75 | 32 (22) | 2 (2) · 20/s | **324** | 57 | 0 / 58 | 2 |
| Zone 6 | 4 289 | 2 832 | 2 255 / 104 / 473 | 52 | 2 216 | 1 416 | 407 | 72 (12) | 38 | 18 (10) | 14 (14) · 81/s | 0 | 60 | 64 / 0 | 2 |
| Entrée | 180 | 165 | 165 / 0 / 0 | 0 | 154 | — | 0 | 8 | 0 | 0 | 0 | 0 | 2 | 0 | 0 |
| Skyline | 2 030 | 1 824 | 1 824 / 0 / 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Map** | **62 563** | **45 414** | 38 702 / 1 109 / **5 603** | 85 | **26 355** | **≈ 19 200** | 1 630 | 2 090 (132) | 920 | 258 (165) | 176 (100) · 737/s | **439** | **411** | 70 / 108 | 19 |

Ce qui ressort :
- **Hub** : 20 000 pièces, presque toutes en Plastic (17 838). `Hub/Garden` en a 12 631 (`Decor/Back` 4 625, `Grass`
  2 012, `Terraces` 1 792…), des brins et des fleurs de 0,2 à 0,8 stud ; 3 173 ont encore CanCollide et CanQuery.
  `Hub/Walls` : 2 984 pièces, toutes avec ombre. `Hub/Ambiance` : 1 271 pièces sans ombre ni collision (bien).
  C'est là que les joueurs passent le plus de temps.
- **Zone 2 (Londres)** : la pluie (`Street_Londres/Weather`, 8 émetteurs) fait 474 particules/s à elle seule.
- **Zone 3 (Tokyo)** : 1 607 pièces Neon (dont 345 au magasin JeuxVideo, 400 à Electronique) et 96 Beams de
  guirlandes.
- **Zone 5 (Paris)** : la tour Eiffel (`Landmarks/EiffelTower`) porte 320 Beams, visibles de loin.
- **Unions** : 5 603 dans les zones, surtout les produits des rayons (≈ 400 à 800 par magasin). Une union a son propre
  maillage ; des copies collées partagent le leur, mais on ne peut pas le vérifier par script (AssetId illisible).
- **Ombres** : 26 355 pièces projettent une ombre, dont environ 19 200 petites (fleurs, produits, rebords). Elles
  coûtent dans la passe d'ombres sans rien montrer.
- **SurfaceGui** : 411, dont **398 avec MaxDistance = 0** (affichés à toute distance), 407 en PixelsPerStud (26 à 60
  pixels par stud). Chacun est rendu dans sa propre texture.
- **Lumières** : 165 allumées de jour ; la nuit, SkyController en allume 69 de plus (lampadaires NightLight), soit
  environ 234, aucune avec ombres. Raisonnable.
- **Physique** : 8 316 pièces avec collision, 17 934 avec CanQuery (rayons des vigiles, des contrôles), 3 828 avec
  CanTouch.
- **Scripts** : un seul dans la map, `Zone_3/.../Tower_S5/FX_NeonFlicker` (Script client, 18 lignes, une boucle
  toutes les 2,5 à 6 s) : conforme à l'exception FX_ et sans coût.

### 2.3 Les magasins PNJ (12, tag NPCStore)

| Magasin | Zone | Pièces | Unions | Ombre | Glass | Neon | SurfaceGui | Lumières |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| STORE_Z1_Superette | 1 | 1 040 | 556 | 814 | 43 | 5 | 21 | 6 |
| STORE_Z1_Kiosque | 1 | 1 075 | 556 | 814 | 78 | 5 | 21 | 6 |
| STORE_Z2_MagasinDeJouets | 2 | 1 046 | 393 | 718 | 110 | 25 | 18 | 8 |
| STORE_Z2_Confiserie | 2 | 1 126 | 506 | 705 | **210** | 5 | 18 | 8 |
| STORE_Z3_JeuxVideo | 3 | 1 371 | 572 | 829 | 40 | **345** | 30 | 11 |
| STORE_Z3_Electronique | 3 | **1 513** | **792** | 920 | 40 | **400** | 27 | 11 |
| STORE_Z4_Horlogerie | 4 | 1 167 | 439 | 808 | 114 | 5 | 23 | 13 |
| STORE_Z4_Bijouterie | 4 | 1 150 | 465 | 798 | 105 | 5 | 18 | 13 |
| STORE_Z5_Antiquaire | 5 | 1 135 | 373 | 684 | 73 | 44 | 22 | 8 |
| STORE_Z5_GalerieDArt | 5 | 1 181 | 478 | 691 | 83 | 5 | 21 | 8 |
| STORE_Z6_SalleDesCoffres | 6 | 1 028 | 473 | 845 | 53 | 5 | 22 | 6 |
| STORE_Z6_Banque | 6 | 558 | 0 | 292 | 40 | 8 | 2 | 4 |

Chaque magasin a aussi 40 éclats (`WindowFractured`) et un rideau de 11 pièces. Les budgets de la section 10.2 parlent
de triangles (12 000 dehors, 15 000 dedans) : à mesurer en Play (phase 2).

### 2.4 Les boutiques des joueurs (Hub/Shops)

Aujourd'hui : 6 parcelles de 414 pièces (43 MeshParts, 230 avec ombre, 9 SurfaceGui, 12 émetteurs, 9 lumières). En
grandissant, une boutique va vers le gabarit `Assets/Plots/PLOT_Shop` (ShopStageService) : **1 038 pièces, 35 lumières,
48 émetteurs, 22 SurfaceGui**. Six boutiques au maximum : environ 6 200 pièces, 210 lumières et 290 émetteurs dans le
hub, plus les objets exposés (jusqu'à 6 × 24) et leurs halos. C'est le pire cas du hub, à mesurer en phase 2.

### 2.5 Les dossiers de travail dans le Workspace (DEV)

37 200 instances hors de la map, dont 15 600 pièces, 143 lumières, 274 SurfaceGui, environ 2 950 particules/s et
11 973 Textures. Ils ne partent pas en PROD (règle du CLAUDE.md), mais ils pèsent dans chaque Play DEV et dans les
mesures. Ceux qui sont **à moins de 1 024 studs du jeu** sont chargés chez le joueur :

| Dossier | Centre (x, y, z) | Pièces | Ce qui coûte | Chargé en jeu ? |
| --- | --- | --- | --- | --- |
| _PREVIEW_UpgradeSigns | (−132, 1, 0) | 54 | 18 SurfaceGui | **Oui, dans le hub** |
| _PREVIEW_StoreReqSigns | (446, 2, 0) | 36 | 12 SurfaceGui | **Oui, dans le couloir** |
| Greybox | (446, −1, 6) | 72 | 12 SurfaceGui | **Oui, dans le couloir** |
| _PREVIEW_ShelfOpen | (65, 4, 73) | 10 | 5 émetteurs, 2 Beams, 2 lumières, 1 Highlight | **Oui, zone 1** |
| _PROTO_AURA_ECLAIR | (−150, −5, 490) | 26 | 12 émetteurs, **395 particules/s** | Oui |
| _PROTO_AURAS_6 | (−285, −148, 633) | 180 | 28 émetteurs, **797/s**, 22 Beams | Oui (sous la map) |
| _PROTO_TRAILS | (−220, −182, 584) | 86 | 21 émetteurs, **381/s** | Oui (sous la map) |
| _PROTO_ANTIVOL | (320, 602, 301) | 275 | 4 lumières | Oui (au-dessus) |
| _PROTO_STUDS | (585, 619, 579) | 3 870 | **11 973 Textures**, 93 SurfaceGui, 42 lumières | Oui depuis les zones 4 à 6 |
| _PROTO_ZONE1 | (1 764, 64, −10) | 5 165 | 47 lumières, 101 SurfaceGui | Oui depuis la zone 6 |
| _INBOX_CLEMENT | (117, 601, 110) | 14 | — | Oui |
| _PROTO_AURA_FEU | (−230, 902, 490) | 33 | 18 émetteurs | À la limite |
| _PROTO_AURAS_CLAUDE, _APERCU_AURAS_LIVREES, _PROTO_FX_OUVERTURE, _PROTO_FX_VAPEUR, _PROTO_FEUX_BENCH, _PROTO_VIDEO_MAP, _PROTO_FX_Z1_Bulles, _PROTO_MAGASINS, _PREVIEW_ALLEE_RATEE | à plus de 1 500 studs | 6 000 en tout | 1 276 particules/s pour les deux dossiers d'auras | Non (seulement serveur et Studio) |
| _ECOUTE_* (6 dossiers) | — | 0 | Sons | — |

**ServerStorage : 813 682 instances**, dont `MapBackups` 608 071, `ServerStorage/Assets` 71 302, `RBX_ANIMSAVES` 65 437,
`_RANGE_2026-11-26` 37 149, `_PROTO_GABARIT` 13 630, `Previews` 9 931. Rien n'est envoyé aux joueurs, mais tout est
copié à chaque lancement de Play (démarrage lent), pèse sur la mémoire du serveur et sur le fichier de la place. À
vérifier : que la place PROD n'en contient pas.

### 2.6 Ce qui est créé en jeu (ReplicatedStorage/Assets)

| Famille | Contenu | Coût en jeu |
| --- | --- | --- |
| Items (171 modèles ITM_) | 3,7 pièces en moyenne, 11 au plus (ITM_Z5_LaJoconde) ; 37 SurfaceAppearance | Léger ; les halos coûtent plus que l'objet |
| Halos de rareté (RarityHalo, DisplayService) | Lumière, particules, BillboardGui, 8 à 10 Beams du Légendaire au Secret | Lumière et particules coupées au loin côté client (Config/DisplayHalo) : bien |
| **Auras (Assets/FX/Auras, 14)** | FX_Aura_Demon : **571 particules/s, ≈ 1 140 vivantes** ; FX_Aura_Eclair : 395/s (≈ 200) ; FX_Aura_Chained : 154/s (≈ 300) ; FX_Aura_Feu : 130/s ; les autres 4 à 66/s ; FX_Aura_Tornado : 22 Beams, 47 pièces | Clonées par le serveur dans le perso : **chaque joueur voit les auras des 6** à plein débit. Seul le mouvement des pièces est coupé au loin (Cosmetics.PieceMotion) |
| Trails (5) | 26 à 100 particules/s | Idem |
| Vigiles (10 modèles) | 27 à 44 pièces | ScaleTo × 1,5 en DEV (GuardScale) |
| Camions (9 variantes) | 265 à 355 pièces ancrées, 17 à 20 émetteurs, 5 à 9 lumières | Un à la fois |
| Fourgon | 182 pièces ancrées | Voir R1 |
| Foule (Assets/Crowd) | 308 pièces en tout | Client, plafonnée |

### 2.7 Côté client : les boucles

**Connexions permanentes à chaque image.** Environ 50 `Heartbeat:Connect` permanents, 3 `RenderStepped` permanents
(ArmoredVanController, PlotDoorController, RevealController : tous sortent tout de suite quand il n'y a rien à faire),
et des `BindToRenderStep` seulement pendant un effet (secousses, caméra de la cinématique). La plupart attendent leur
intervalle (`elapsed >= REFRESH`) avant de travailler : bien. Chaque connexion coûte quand même un appel Luau par
image ; une seule boucle qui répartit le travail gagnerait un peu.

**Mesures du 14/11 (perf-telephone.md, PC, Studio).** Nos scripts client ≈ 0,7 ms par image dans sa boutique. Plus
gros coûts : ItemIdleController.onHeartbeat (corrigé : 0,50 → 0,09 ms par image), DisplayController.animate,
ShelfBoxController.step, MutationFxController.onHeartbeat (≈ 5 ms par seconde), HudController.update. Sur un téléphone
3 à 4 fois plus lent : environ 2,5 ms par image sur 16. **Les scripts ne sont pas le premier problème ; le rendu l'est.**

**À surveiller.**
- `Workspace.DescendantAdded` écouté par 5 controllers (AmbienceController, CosmeticController, HubController,
  OutlineController, ShelfBoxController) : à l'arrivée, chaque instance streamée (≈ 100 000) passe par 5 fonctions
  Luau. Pic au chargement, à mesurer.
- `GetDescendants` du Workspace : seulement au démarrage, ou dans CosmeticController quand on coupe les effets (une
  fois), ou bornés (PotionService, ItemRainService, côté serveur) : bien.
- `FragmentAsync` à chaque coup sur une vitre, chez chaque client à moins de 100 studs (ShatterController,
  GlassThrow/Hole) : coût à mesurer sur téléphone (attributs CarveLastMs et CarveMaxMs).
- Effets d'UI Figma (FramewispFx, UiAttrFx) : 137 éléments de UI_HUD portent des attributs Figma* ; les effets qui
  tournent en boucle (Spin, Gleam, Stroke) réécrivent des propriétés d'UI à chaque image tant que le HUD est affiché.
- Tweens en masse : pas trouvé de boucle qui crée des tweens à chaque image.

### 2.8 L'UI

StarterGui : 35 ScreenGui, 10 320 instances copiées dans le PlayerGui de chaque joueur à l'arrivée, 5 230 GuiObjects,
2 081 UIStroke, 783 UIGradient, 1 013 textes en TextScaled. Deux écrans allumés au départ. Aucun script dans l'UI.
Les plus lourds : UI_Index_v3 (1 053 GuiObjects, 482 UIStroke), UI_RobuxShop_v2 (849, 253). L'ouverture de ces
fenêtres est un pic de mise en page (TextScaled se recalcule), pas un coût continu. Le flou d'arrière-plan (BlurEffect)
est une passe plein écran : à couper sur appareil faible.

### 2.9 Ce qui coûte le plus sur un téléphone moyen (estimation, à confirmer)

1. **Le nombre de pièces à l'écran dans le hub** : 20 000 pièces de décor + 6 boutiques + objets exposés + 6 persos
   avec auras. Coût CPU de rendu (tri, culling) et mémoire, même pour des pièces minuscules.
2. **La passe d'ombres** : 10 425 pièces du hub et 26 355 dans la map projettent une ombre.
3. **Les surfaces transparentes qui se recouvrent** : particules d'auras (jusqu'à 1 140 vivantes pour une aura),
   pluie de Londres, 439 Beams, 1 630 pièces de verre, halos.
4. **La mémoire** : tout est chargé (rayon 1 024), 62 500 instances de map, 10 300 d'UI ; un téléphone de 2 à 3 Go
   peut fermer le jeu ou faire retirer des pièces par Roblox.
5. **Les 411 SurfaceGui** rendus à toute distance, dont 144 plaques réécrites chaque seconde.
6. Nos scripts (≈ 2,5 ms par image estimés) et les effets d'UI en boucle.

---

## 3. Les améliorations

Classées par gain probable, puis par effort. « Qui » : Code (Cantin), Map, VFX, UI, 3D (Clément pour Map, VFX, UI, 3D).

| Rang | Amélioration | Gain | Effort | Qui |
| --- | --- | --- | --- | --- |
| 1 | Fourgon blindé animé chez chaque client (comme le camion), serveur sans PivotTo par image (R1) | Très gros (réseau, 2 min 30 toutes les 30 min) | Moyen | Code |
| 2 | `CastShadow = false` sur les petites pièces (< 8 studs³, ≈ 19 200) et sur tout le décor qui ne pose pas d'ombre utile | Gros (GPU, passe d'ombres) | Petit (un script de rangement) | Map |
| 3 | Rayon de streaming : StreamingTargetRadius 256 à 384, MinRadius 64 à 128 ; `LevelOfDetail = StreamingMesh` sur les magasins, les bâtiments et la Skyline ; vérifier que les modèles lus par le code restent là (Atomic, Persistent pour ce qui doit toujours être chargé) | Gros (mémoire, rendu, physique répliquée) | Moyen (tests de tout le contrat) | Map + Code |
| 4 | Montants des plaques calculés par le client (R3) | Gros (réseau continu + 144 redessins de SurfaceGui par seconde) | Moyen | Code |
| 5 | Mur de nuit et rideaux animés chez chaque client (R2) | Moyen (pics de 3 s) | Petit à moyen | Code |
| 6 | Hub/Garden : fusionner brins, fleurs et talus en quelques MeshParts (Blender) ou en textures ; couper CanCollide et CanQuery des 3 173 qui les ont | Gros (CPU de rendu, mémoire, chargement) | Gros | 3D + Map |
| 7 | Auras : plafond d'environ 100 à 150 particules vivantes par aura (Demon 1 140, Chained 300, Eclair 200) ; côté client, débit des auras des autres joueurs × 0,3 au-delà de 40 studs et coupé au-delà de 100 (le client peut baisser Rate en local) | Gros dans le hub avec 6 joueurs | Petit (VFX) + petit (Code) | VFX + Code |
| 8 | `MaxDistance` sur les SurfaceGui de la map (100 à 200 studs selon la taille) ; enseignes fixes en image (Decal) plutôt qu'en texte | Moyen | Petit | Map + UI |
| 9 | Vitesse des vigiles arrondie ou écrite à 10 Hz, AdjustSpeed seulement au vrai changement (R4) | Moyen (6 poursuites) | Petit | Code |
| 10 | InventoryState au seul propriétaire (R5) | Moyen (5 Ko × 5 envois inutiles par changement) | Petit | Code |
| 11 | Pluie de Londres : 474 → 150 particules/s ; tour Eiffel : 320 Beams → Neon ou texture ; guirlandes de Tokyo (96 Beams) idem | Moyen (zones 2, 3, 5) | Petit | VFX + Map |
| 12 | Sortir les dossiers de travail proches du jeu (_PREVIEW_UpgradeSigns, _PREVIEW_StoreReqSigns, Greybox, _PREVIEW_ShelfOpen, _PROTO_AURA_ECLAIR, _PROTO_AURAS_6, _PROTO_TRAILS, _PROTO_STUDS…) vers ServerStorage ou à plus de 2 000 studs, chacun par son auteur | Moyen en DEV (mesures justes) | Petit | Leurs auteurs |
| 13 | Sauvegardes de map (608 000 instances) hors de la place : un fichier .rbxl à part | Moyen (démarrage du Play et du serveur, mémoire serveur) | Petit | Map |
| 14 | Produits des rayons en unions (≈ 5 600) : regrouper en MeshParts partagées (une par sorte de produit) | Moyen (draw calls dans le couloir) | Gros | 3D |
| 15 | Ronde de jour des vigiles (DEV) seulement si un joueur est dans la zone ; témoins figés quand personne n'est près (R6) | Moyen | Petit | Code |
| 16 | Flou d'UI coupé sur appareil faible (ShatterController.IsLowEnd existe déjà) ; effets Figma en boucle du HUD coupés sur appareil faible | Petit à moyen sur téléphone | Petit | UI + Code |
| 17 | Neon de Tokyo (1 607) : moins de pièces (une barre au lieu de segments) | Petit à moyen | Moyen | Map |
| 18 | Verre (1 630 pièces Glass) : SmoothPlastic + transparence pour les petites vitres et les vitrines lointaines | Petit à moyen | Petit | Map |
| 19 | WindowHP au rayon de WindowHit ; TrainTap retiré ; CashCollect aux joueurs proches (R7, R8) | Petit | Petit | Code |
| 20 | Une seule boucle client qui répartit le travail des ≈ 50 Heartbeat ; écoute de `Workspace.DescendantAdded` remplacée par des tags | Petit | Moyen | Code |

---

## 4. Plan de la phase 2, avec Play

À faire plus tard, **avec le jeton de Play et l'accord de Clément**. Si possible dans la place LAB
(`GameEnv.IsLab`, comme les scripts `tools/ironix/lab/` d'Ironix), sinon dans DEV avec un profil de test (ne pas
muter le profil de Cantin ni celui de Clément : GiveItem, GiveCash et Teleport changent le profil).

### 4.1 Ce qu'on mesure pour chaque action

| Mesure | Où | Outil |
| --- | --- | --- |
| Réseau : DataReceiveKbps, DataSendKbps, PhysicsReceiveKbps, PhysicsSendKbps | Client et serveur | `Stats` (propriétés) ; ping par `Stats.PerformanceStats.Ping` (client) |
| Messages reçus par remote (nombre, octets estimés) | Client | Écoute de chaque remote de `ReplicatedStorage/Remotes` |
| Instances créées et retirées | Client | `game.DescendantAdded` / `DescendantRemoving` comptés |
| Taille des attributs des Players | Client | Lecture de `GetAttributes()` |
| Fps, pire image, HeartbeatTimeMs | Client ; serveur | `RunService.Heartbeat` (dt), `Stats.HeartbeatTimeMs` |
| Rendu : draw calls, triangles (scène, ombres, UI) | Client | `Stats.SceneDrawcallCount`, `SceneTriangleCount`, `ShadowsDrawcallCount`… (si présents) ; `SceneAnalysisService:GetTriangleCompositionAsync()` |
| Mémoire par catégorie | Client et serveur | `Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.*)`, `GetTotalMemoryUsageMb()` |
| Composition de la scène, mémoire des scripts, animations, sons, fuites | Client | `SceneAnalysisService` (les 6 requêtes du skill rbx-scene-analysis) |
| Temps par sous-système (Render, Physics, Replicator, $Script) | Client | MicroProfiler par LibMP : `require("@rbx/LibMP")`, `Control:SetFrameLimit(256)`, `EnableProfiler(true)`, `EnableCapture(true)`, action, `CaptureToBufferSync()`, `Session.OpenFromBuffer(...)` ; jamais `OpenFromLiveData` dans execute_luau |
| Temps de nos fonctions | Client | ScriptProfilerService, comme le 14/11 (comparable) |
| Réseau dégradé | Client | Skill rbx-network-simulator : 4G puis 3G, ping relu, puis remis à zéro |

### 4.2 Le script de mesure (lecture seule, datamodel Client)

Il ne crée rien dans la place : il écoute les remotes et lit `Stats`, puis se débranche. Il rend la main tout de suite
et écrit ses lignes `MES,` dans la sortie (lue ensuite par `get_console_output`). Une version serveur lit les mêmes
`Stats` côté Server (HeartbeatTimeMs, PhysicsStepTimeMs, DataSendKbps, PhysicsSendKbps, mémoire).

```lua
--!nocheck
-- MESURE phase 2 (audit perf 29/11) : lecture seule, datamodel Client, pendant un Play.
-- Ne crée aucune instance. Écoute les remotes et lit Stats pendant DURATION s, puis se débranche.
local LABEL = "hub_repos" -- nom de l'action mesurée
local DURATION = 20 -- secondes
local STEP = 0.5 -- secondes entre deux relevés

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local RS = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
if not player then
	return "PAS LE CLIENT : relancer avec datamodel_type = Client"
end

local function sizeOf(v, depth)
	depth = depth or 0
	local t = typeof(v)
	if t == "string" then return #v + 2 end
	if t == "number" then return 9 end
	if t == "boolean" or t == "nil" then return 1 end
	if t == "Vector3" then return 13 end
	if t == "CFrame" then return 25 end
	if t == "Instance" then return 6 end
	if t == "table" and depth < 3 then
		local n = 2
		for k, x in v do n += sizeOf(k, depth + 1) + sizeOf(x, depth + 1) end
		return n
	end
	return 8
end

local function stat(name)
	local ok, v = pcall(function() return Stats[name] end)
	return if ok and type(v) == "number" then v else -1
end
local perf = Stats:FindFirstChild("PerformanceStats")
local function pstat(name)
	local item = perf and perf:FindFirstChild(name)
	if not item then return -1 end
	local ok, v = pcall(function() return item:GetValue() end)
	return if ok then v else -1
end

local counts, bytes, conns = {}, {}, {}
local added, removed = 0, 0
local frames, worst = 0, 0
local folder = RS:FindFirstChild("Remotes")
if folder then
	for _, r in folder:GetChildren() do
		if r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent") then
			table.insert(conns, r.OnClientEvent:Connect(function(...)
				counts[r.Name] = (counts[r.Name] or 0) + 1
				local n = 15
				for i = 1, select("#", ...) do n += sizeOf((select(i, ...))) end
				bytes[r.Name] = (bytes[r.Name] or 0) + n
			end))
		end
	end
end
table.insert(conns, game.DescendantAdded:Connect(function() added += 1 end))
table.insert(conns, game.DescendantRemoving:Connect(function() removed += 1 end))
table.insert(conns, RunService.Heartbeat:Connect(function(dt)
	frames += 1
	if dt > worst then worst = dt end
end))

task.spawn(function()
	print("MES,label,t,fps,pireMs,recvKBs,sendKBs,physRecv,physSend,pingMs,memMo,instances,prims,mobiles,dcScene,trisScene,dcOmbres,ajoutes,retires")
	local t0 = os.clock()
	while os.clock() - t0 < DURATION do
		frames, worst = 0, 0
		task.wait(STEP)
		print(string.format("MES,%s,%.1f,%.0f,%.1f,%.2f,%.2f,%.2f,%.2f,%.0f,%.0f,%d,%d,%d,%d,%d,%d,%d,%d",
			LABEL, os.clock() - t0, frames / STEP, worst * 1000,
			stat("DataReceiveKbps"), stat("DataSendKbps"), stat("PhysicsReceiveKbps"), stat("PhysicsSendKbps"),
			pstat("Ping"), Stats:GetTotalMemoryUsageMb(), stat("InstanceCount"), stat("PrimitivesCount"),
			stat("MovingPrimitivesCount"), stat("SceneDrawcallCount"), stat("SceneTriangleCount"),
			stat("ShadowsDrawcallCount"), added, removed))
	end
	for _, c in conns do c:Disconnect() end
	local list = {}
	for name, n in counts do table.insert(list, { name, n, bytes[name] }) end
	table.sort(list, function(a, b) return a[3] > b[3] end)
	for _, e in list do
		print(string.format("MES_REMOTE,%s,%s,%d,%d,%.0f", LABEL, e[1], e[2], e[3], e[3] / DURATION))
	end
	for _, tag in Enum.DeveloperMemoryTag:GetEnumItems() do
		local ok, mb = pcall(function() return Stats:GetMemoryUsageMbForTag(tag) end)
		if ok and mb > 1 then print(string.format("MES_MEM,%s,%s,%.1f", LABEL, tag.Name, mb)) end
	end
	for _, p in Players:GetPlayers() do
		local total = 0
		for k, v in p:GetAttributes() do total += #k + sizeOf(v) end
		print(string.format("MES_ATTR,%s,%s,%d", LABEL, p.Name, total))
	end
	print("MES_FIN," .. LABEL)
end)
return "mesure lancée : " .. LABEL .. ", " .. DURATION .. " s"
```

### 4.3 Comment déclencher chaque action

Toujours un Play à la fois, avec le jeton. Le perso se déplace par `character_navigation` ; le reste par les attributs
de test et le panel admin déjà dans le code. Une mesure « repos » de 20 s avant chaque action sert de base.

| Action | Déclenchement | Mesure |
| --- | --- | --- |
| Arrivée (join) | Lancer le Play, mesurer dès que `ProfileLoaded` est vrai | 30 s : instances ajoutées, mémoire, réseau reçu |
| Hub au repos | Perso dans sa boutique, puis au centre du hub ; caméra immobile | 20 s chacun, + SceneAnalysisService + MicroProfiler |
| Tapis | `character_navigation` vers le tapis de sa parcelle | 20 s |
| Vitre | Teleport zone 1 (AdminCommand `Teleport`), marcher à la vitrine, frapper (outil en main, clic) jusqu'à la casse | 20 s ; CarveMaxMs |
| Colis | Dans le magasin ouvert, maintien sur un colis jusqu'à la fin de la cinématique | 20 s |
| Porter, poursuite, capture | Prendre l'objet, sortir, courir dans la rue, se laisser attraper | 30 s |
| Poser, encaisser | Retour à la boutique, poser (PlaceItemAuto par l'UI), passer sur les plaques ; puis EquipBest | 20 s chacun |
| Fenêtres d'UI | Ouvrir puis fermer UI_Index_v3, UI_RobuxShop_v2, UI_SkillTree | Pire image à l'ouverture |
| Nuit | `workspace:SetAttribute("NightSkipTo", "Warning 5")` côté serveur, puis attendre la nuit ; puis `"Dawn"` | 30 s autour de la montée du mur, 20 s à l'aube |
| Camion | `workspace:SetAttribute("TruckSpawnNow", …)` (voir TruckEventService) | 40 s |
| Fourgon | `workspace:SetAttribute("ArmoredVanNow", …)` (voir ArmoredVanService) | 60 s pendant le trajet |
| PvP | Test > Local Server à 2 joueurs : casser la porte de l'autre, prendre, batte | 30 s |
| 6 joueurs | Test > Local Server à 4-6 joueurs : hub plein, deux poursuites en même temps | 30 s (FireAll, physique) |
| Réseau dégradé | Skill rbx-network-simulator, 4G puis 3G, sur vitre + poursuite + fourgon | 20 s chacun, puis réglages remis à zéro |
| Vrai téléphone | Test humain (liste « Tests à faire ») : fps et mémoire affichés par Roblox, dans le hub, au couloir, la nuit, pendant le fourgon | 10 min |

### 4.4 Durée

Environ **2 h 30 à 3 h de Play** avec le jeton, en deux séances : (1) arrivée, hub, tapis, vitre, colis, poursuite,
pose, UI ; (2) nuit, camion, fourgon, PvP, 6 joueurs, réseau dégradé. Plus 30 min d'analyse et l'écriture du
rapport. Le test sur vrai téléphone se fait à part, par Clément (10 min).

Ensuite, pour chaque correction de la section 3 : mesurer avant, corriger une chose, remesurer, garder seulement ce
qui gagne au-delà du bruit (règle de perf-telephone.md).
