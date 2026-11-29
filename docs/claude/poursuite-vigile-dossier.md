# Dossier : la poursuite du vigile dans Steal a Shop (état au 29/11/2026)

Note d'analyse en lecture seule, écrite pour un conseiller externe (une autre IA) qui ne connaît ni le jeu ni le code, à la demande de Cantin (responsable du jeu), qui considère la poursuite du vigile comme **un souci majeur du jeu actuel**. Rien n'a été modifié dans le jeu pour l'écrire : ni code, ni Studio, ni Play, ni banc.

Chaque affirmation technique renvoie à `fichier:ligne`, lu dans le dépôt au commit `76408b25` (branche `main` du 29/11). Les chemins sont relatifs à la racine du dépôt (`src/server` = code du serveur, `src/client` = code du client, `src/shared` = code partagé par les deux). Quand une chose est une **déduction** ou un **calcul de ma part** (non mesuré en jeu), je l'écris.

---

## 0. Comment lire cette note

### 0.1 Sources lues

- Le code : `src/server/Services/GuardService.luau` (5 198 lignes, le cœur), les modules d'aide `src/server/Services/Guard/*.luau` (ChaseLaw, ClientView, CatchRagdoll, CatchPickUp, DayPatrol, Gait, PathAvoid, Scale, Sidestep, Switch), les réglages `src/shared/Config/Chase.luau` (607 lignes), `Guards.luau`, `Balance.luau`, `Zones.luau`, `Night.luau`, `Witness.luau`, `Features.luau`, `ChaseFeel.luau`, `HeistTension.luau`, le contrat des animations `src/shared/Contract/Animations.luau`, et les contrôleurs du client (`GuardViewController`, `ChaseController`, `ChaseFeelController`, `CatchSceneController`).
- La « liaison » `docs/Liaison-Code-Visuel.md` (le cahier d'échanges entre le codeur et l'artiste, une ligne `L-NNN` par demande, une ligne `T-NNN` par test humain à faire) et son archive `docs/Liaison-Historique.md`.
- L'historique git (273 commits dont le message parle de vigile, de poursuite, de Chase ou de Guard).
- La fiche de référence de Cantin `docs/references/Poursuite.md` (non suivie par git), qui mesure image par image la poursuite d'un autre jeu Roblox, Steal an Egg. À côté, le dossier `docs/references/Poursuite/` contient 5 vidéos que je n'ai pas lues : `Desktop 2026.11.24 - 17.42.14.03.mp4`, `Desktop 2026.11.24 - 17.43.10.05.mp4`, `Desktop 2026.11.24 - 17.45.49.06.mp4`, `Desktop 2026.11.24 - 17.46.58.07.mp4`, `WhatsApp Video 2026-11-24 at 19.38.37.mp4`, plus des images d'analyse (`analyse/`) et des extraits (`extraits/`).
- Non lu : le doc de suivi partagé (artifact claude.ai, section 0 « Le jeu aujourd'hui »). Ce qui est dit ici de l'état du jeu vient du code et de la liaison.

### 0.2 Notions Roblox utilisées (une phrase chacune)

- **Stud** : l'unité de longueur de Roblox ; un personnage standard (R15) mesure environ 5 studs de haut.
- **Serveur autoritaire** : le serveur décide de tout ce qui compte (argent, captures, vitesses) ; le client (le PC ou le téléphone du joueur) affiche et demande.
- **Remote** (RemoteEvent) : un message réseau entre serveur et client ; ici, par exemple, `ChaseState` dit au joueur qu'il est poursuivi.
- **Attribut** : une valeur nommée posée sur un objet du jeu (`model:SetAttribute("TargetUserId", 123)`), répliquée aux clients ; le code s'en sert comme d'étiquettes.
- **Humanoid** : le composant Roblox qui fait marcher un personnage ; sa propriété **WalkSpeed** est sa vitesse de marche en studs/s ; **`Humanoid:MoveTo(point)`** le fait marcher en ligne droite vers un point (sans contourner les obstacles).
- **HumanoidRootPart** : la pièce invisible au centre du personnage, qui porte sa position ; toutes les distances de capture se mesurent entre deux HumanoidRootPart.
- **PathfindingService** : le service Roblox qui calcule un chemin (liste de points, « waypoints ») autour des obstacles, pour un « agent » d'un rayon et d'une hauteur donnés.
- **Propriétaire réseau (network owner)** : la machine qui simule la physique d'un objet. Le personnage d'un joueur est simulé **par son client** ; les vigiles sont simulés **par le serveur** (`root:SetNetworkOwner(nil)`, `GuardService.luau:4133-4135`).
- **Réplication et retard** : chaque machine voit les objets des autres en retard. Le serveur reçoit la position du joueur avec un « retard montant » (réseau + tampon), et le joueur voit le vigile du serveur avec un « retard descendant ». **Ping** : le temps d'aller (ou d'aller-retour) d'un message ; `player:GetNetworkPing()` le mesure côté serveur.
- **Heartbeat** : l'événement appelé à chaque image de la simulation (environ 60 fois par seconde) ; la boucle des vigiles y est branchée (`GuardService.luau:5176`).
- **Rayon (raycast)** : un test « y a-t-il un obstacle entre ces deux points ? ».
- **Groupe de collision** : une étiquette de physique ; deux groupes peuvent être réglés pour se traverser.
- **Motor6D**, **ragdoll** : les articulations d'un personnage ; les couper donne un pantin mou (« ragdoll ») que la physique fait tomber.
- **LinearVelocity** : une contrainte qui impose une vitesse à une pièce (sert ici à projeter le joueur).
- **Marqueur d'animation** : un nom posé sur une image clé d'une animation (`Impact`, `Grab`…), auquel le code accroche un effet.

### 0.3 Notions propres au projet

- **Interrupteur** : une ligne de `src/shared/Config/Features.luau`. Règle de Cantin (décision C2, 24/11) : en PROD (le jeu public), **seul ce qui a passé un test humain est allumé** ; une nouveauté a souvent deux lignes, `X` (partout, donc PROD) et `XDev` (seulement dans le jeu DEV et le jeu TEST, `Config/ProductIds.IsDev`). Si rien ne change, **la PROD sort avec tout ce qui est `X = false` aujourd'hui**. Certains interrupteurs se rallument sans republier (ConfigService, `Features.luau:731-745`), mais ceux de la poursuite sont lus **une fois au chargement** (`src/shared/ChaseV3.luau:38` ; `src/shared/Config/Chase.luau:70-90`) : il faut un nouveau serveur.
- **Speed affichée** (la stat qu'on monte sur le tapis, multipliée par le trail) et **marche réelle** (WalkSpeed) sont deux choses : `WalkSpeed = 2 × min(70, 16 + 4 × log10(1 + Speed / 100))` (`src/shared/Config/Balance.luau:60-80`, `src/server/Services/StatsService.luau:12-31`). Le facteur `RealSpeedScale = 2` (noté **K**, `Balance.luau:67`) double toutes les vitesses réelles depuis la « vague 61 ». Un joueur neuf marche à 32 studs/s, le plafond est 140.
- **Porter un objet de magasin** ralentit de 10 % (`Balance.Carry.NPCBoxSpeedMultiplier = 0.9`, `Balance.luau:232`, appliqué par `CarryService.luau:334-340`).
- **Vague, lot, fusion, `aNNN`** : le code est écrit par des agents numérotés (`a443`, `a518`…) puis fusionné ; les commentaires du code citent ces numéros. **Banc** : un test automatique hors Studio. **Play** : une partie de test dans Roblox Studio.
- **PROD, DEV, TEST** : le jeu public, le jeu de développement et le jeu de test (TEST se comporte comme DEV pour les interrupteurs).

### 0.4 PROD et DEV : la poursuite n'est pas la même

C'est le point le plus important à garder en tête : **le joueur PROD et le joueur DEV ne jouent pas la même poursuite.** La refonte de Cantin du 24/11 (« poursuite V3 ») et tout ce qui a été ajouté depuis sont allumés en DEV et éteints en PROD, en attente de tests humains.

| Interrupteur (`Features.luau`) | PROD | DEV / TEST | Ce que ça change pour la poursuite |
| --- | --- | --- | --- |
| `ChaseV3` / `ChaseV3Dev` (38, 40) | **non** | oui | Loi de vitesse V3 (croisière, retour en une loi, capture « croisé », éjection) et image du vigile freinée chez le joueur |
| `ChaseContactReach` / `Dev` (46, 48) | **non** | oui | Capture à 3 studs au lieu de 4, écarts resserrés (`Chase.luau:596-603`) |
| `GuardScale` / `Dev` (592, 594) | **non** | oui | Vigiles 1,5 fois plus grands (`Config/Guards.luau:11-19`) |
| `GuardDayPatrol` / `Dev` (598, 600) | **non** | oui | Un vigile fait sa ronde dans chaque magasin ; c'est lui qui part au vol (sinon il apparaît au `GuardSpawn`) |
| `GuardCatchRagdoll` / `Dev` (604, 606) | **non** | oui | Attrapé dehors : ragdoll de ~20 studs, l'objet reste au sol, le vigile rentre |
| `GuardCatchRagdollOnly` / `Dev` (611, 613) | **non** | oui | Pendant ce ragdoll : ni animation `Knockdown`, ni caméra ni écran « CAUGHT! » |
| `FullSpeedStick` / `Dev` (53, 55) | **non** | oui | Sur téléphone ou manette, le stick à moitié donne la pleine vitesse (voir 10.1, défaut D6) |
| `HeistTension` / `Dev` (272, 274) | **non** | oui | Chevrons au sol jusqu'à sa boutique, vigile en rouge à travers les murs (`HL_ChaseGuard`) |
| `StealMusic` / `Dev` (279, 281) | **non** | oui | Musique `MUS_Steal` au lieu de `MUS_Chase` tant qu'on porte un objet volé |
| `StrikeFeel` / `Dev` (619, 621) | **non** | oui | Coups plus secs et `CarryRun` (course du porteur) jouée à la vitesse au sol |
| `NightCycle` (29) | oui | oui | Nuit, mur du couloir, vigiles de nuit |
| `TruckEvent` (31) | oui | oui | Camion et ses conducteurs qui poursuivent |
| `WitnessCrowd` (62) | oui | oui | Foule qui filme le voleur (décor seulement) |
| `FittingRoom` (189), `DenounceRecover` (232) | oui | oui | Déguisement, dénonciation à la police |
| `PlayerCollision` (108) | non | non | `false` = les joueurs se traversent entre eux (groupe « Players ») |
| `SafeZoneSpeed` (228) | oui | oui | Vitesse commune en zone safe |
| `Bodyguards`, `DoorGuard` (172-178) | non | **non** | Gardes de boutique des joueurs retirés de la V1, DEV compris (a515, L-488) |
| `EconomyBT` / `Dev` (412, 415) | non | oui | Autre table d'économie : change les Speed demandées par zone (voir 5.4) |

Dans la suite, « **PROD** » veut dire « le jeu tel qu'il sortirait aujourd'hui », et « **DEV** » « le jeu de développement, avec la V3 et ses suites ».

---

## 1. Le contexte de jeu

### 1.1 La boucle

Steal a Shop est un jeu Roblox de type « Steal a … » à 6 joueurs par serveur, mélangé avec du braquage. Boucle : s'entraîner sur un tapis (monte la Speed), acheter armes et auras (montent les dégâts) → casser la vitrine d'un magasin PNJ (personnage non joueur) → entrer, ouvrir sur place un colis du rayon (petite cinématique) et prendre l'objet qui en sort → **semer le vigile** jusqu'à sa zone safe (le lobby où sont les boutiques des joueurs) → exposer l'objet dans sa boutique, qui rapporte des $/s → améliorer → braquer plus loin.

### 1.2 Le couloir et ses 6 zones

Les magasins PNJ sont dans un couloir de 6 zones, de plus en plus dures. Chaque zone a 2 magasins (`Config/Zones.luau:90-157`) et une Speed conseillée affichée sur un panneau (`SpeedRequired`), dont dépend le vigile. Distance du magasin à la zone safe (`ReturnDistance`) : 75, 175, 300, 450, 625 et 825 studs pour les zones 1 à 6 (`Zones.luau:100-155`). Clément (l'artiste) prépare une refonte : zone 1 allongée de 88 à environ 132 studs, magasins ×1,5 au sol (L-543, 28/11, rien de changé dans la map aujourd'hui).

### 1.3 Le braquage, pas à pas (là où la poursuite s'insère)

Source : en-tête de `src/server/Services/StoreHeistService.luau:154-187` et `GuardService.luau:5-33`.

1. **Coups sur la vitrine.** Au premier coup, un chrono de police démarre : le « ? » des témoins (passants PNJ) se remplit en 8 s (`Config/Witness.luau:18`). Vitrine pas cassée à temps : un témoin appelle la police (section 3.5).
2. **Casse.** Le magasin s'ouvre ; un chrono « HEIST » de 10 s part (`Balance.Heist.Duration`, `Balance.luau:144`). Tout le monde peut entrer pendant ce temps.
3. **Ouverture d'un colis** sur le rayon (cinématique). Pendant la cinématique, le joueur est « protégé » (attribut `RevealProtected`) : tout vigile qui le vise est figé (`GuardService.luau:3852-3899`).
4. **Prise de l'objet** : c'est elle qui lance le vigile (section 3.1). Le joueur porte l'objet sur la tête et court 10 % moins vite.
5. **Fuite** jusqu'à la zone safe ; le vigile abandonne à l'entrée de la zone safe (section 4).
6. Attrapé : l'objet tombe au sol (dans la rue) ou revole sur son rayon (dans le magasin, ou à la 3e capture du même objet). Section 6.

Le magasin ne se rouvre (vitrine reconstruite) qu'une fois tous ses vigiles rentrés, plus 3 s (`Balance.Guard.ReopenAfterReturn`, `Balance.luau:227` ; `GuardService.StoreReadyToReopen`, `GuardService.luau:4959-4971`).

### 1.4 Le jour et la nuit

Cycle de 8 min de jour, 30 s d'alerte, 2 min de nuit (`Config/Night.luau:18-20`). La nuit, un mur (tag `NightWall`) ferme le couloir ; ceux qui sont dedans y restent, un joueur qui y entre est renvoyé chez lui (`Night.luau:38-41`). Les rayons se remplissent et des **vigiles de nuit** patrouillent (section 2.3) : ils poursuivent **toute personne dans le couloir**, avec ou sans objet (`GuardService.luau:169-200`). Attrapé la nuit : renvoyé à sa boutique.

### 1.5 Les autres poursuivants

Le même service gère quatre « genres » de poursuivants (`ruleKindOf`, `GuardService.luau:1593-1603`) :

- **Vigile de magasin** (« Store », jour) : le sujet principal.
- **Vigile de nuit** (« Night »).
- **Policier** appelé par un témoin (« Police », `WitnessService`), qui suit la même mécanique que le conducteur (`GuardService.luau:298-301`).
- **Conducteur du camion** (« Truck », événement du camion, `GuardService.luau:281-296`).

**Gardes de boutique des joueurs** : un « garde du corps » (`Bodyguards`) et un « garde de porte » (`DoorGuard`) existaient (a408), mais Cantin les a **retirés de la V1** le 27/11 (a515, L-488) : coupés partout, DEV compris (`Features.luau:172-178`) ; les niveaux achetés en DEV sont retirés des profils. Leur code reste (`ShopDefenseService`). Ils sont hors de cette note.

---

## 2. Combien de vigiles, où, quels modèles

### 2.1 Vigiles de magasin (jour)

| Règle | Valeur | Source |
| --- | --- | --- |
| Vigiles de jour par voleur | 1 (« un vigile par voleur ») | `Balance.Guard.PerThief`, `Balance.luau:201` ; contrôle `GuardService.luau:4085-4087` |
| En poursuite par magasin, au plus | 3 | `Balance.Guard.MaxPerStore`, `Balance.luau:202` ; `countChasing`, `GuardService.luau:4018-4027` |
| En jeu sur le serveur, au plus (hors fondu et hors ronde) | 6 | `Balance.Guard.MaxActivePerServer`, `Balance.luau:203` ; `countActive`, `GuardService.luau:4030-4038` |
| Au plafond du serveur | le vigile qui rentre depuis le plus longtemps s'efface pour laisser sa place ; sans vigile qui rentre, **pas de vigile du tout** | `freeSlot`, `GuardService.luau:4042-4056` ; `spawnGuard`, `4092-4095` |

**Où il apparaît.** PROD : au point `GuardSpawn` du magasin (un enfant obligatoire du modèle, placé par Clément dans l'allée du fond, L-235 a), ou à la première place libre devant lui, tous les 3 studs vers la vitrine si d'autres vigiles y sont déjà (`spawnSpot`, `GuardService.luau:4060-4077`, `SPAWN_SPACING = 3`, ligne 555). DEV (`GuardDayPatrolDev`) : **un vigile de ronde est déjà dans chaque magasin** (12 magasins = 12 vigiles de ronde, hors plafonds, `GuardService.luau:154-163`, `4277-4337`) ; c'est lui qui part au vol (`_WakePatroller`, `4234-4275`) ; un 2e voleur du même magasin fait sortir un vigile neuf du `GuardSpawn`. Points de ronde : `GuardPatrol_01` à `_10`, posés par le chef Map dans les 12 magasins (L-493), sinon des points calculés devant chaque rayon (`Guard/DayPatrol.luau:1-27`).

**Modèles.** `ReplicatedStorage/Assets/Guards/Guard_Z<zone>` (un look par zone), sinon `Guard`, sinon un rig R15 de remplacement fabriqué par le code (gilet orange) (`GuardService.luau:211-219`, `493-495`, `880-966`). Le code règle le **clone** en jeu (scripts retirés, pièces désancrées, groupe de collision « Guards », WalkSpeed imposé), jamais le modèle de Clément. Échelle : ceux de Clément vont de 1 à 1,4 fois un R15 ; en DEV, `Guard/Scale.Apply` les met tous à **1,5** (`Config/Guards.luau:14`, `src/server/Services/Guard/Scale.luau:33-67`), avec un rayon d'agent de chemin plafonné à 2,5 studs pour passer les allées de 5 studs (`Guards.luau:15-17`, `Scale.luau:69-75`).

### 2.2 Combien poursuivent le même joueur

Trois tables séparées (`GuardService.luau:721-725`) : `chasedBy` (vigile de jour), `nightChasedBy` (vigile de nuit), `driverChasedBy` (conducteur **ou** policier). Un joueur peut donc être poursuivi **en même temps** par un vigile de jour, un vigile de nuit et un policier (ou un conducteur), un de chaque. Plusieurs joueurs : chacun a les siens, dans les plafonds de 2.1 ; jusqu'à 4 policiers par magasin (un par joueur qui a frappé la vitrine, `Config/Witness.luau:302-307`).

Garde-fou : `Chase.OneCatchAtATime = true` (`Chase.luau:416-419`) : un joueur déjà immobilisé par une capture (ou attrapé la nuit et pas encore renvoyé) n'est plus poursuivi ; les autres abandonnent (`GuardService.luau:3194-3199`). Le remote `ChaseState` n'annonce qu'un seul poursuivant au joueur, dans l'ordre jour > conducteur ou policier > nuit (`refreshChaseState`, `GuardService.luau:1371-1388`).

Les vigiles sont dans un groupe de collision qui ne se touche pas lui-même : **deux vigiles se traversent** (`GuardService.luau:556-560`).

### 2.3 Vigiles de nuit

- **2 par zone** (`Night.GuardsPerZone`, `Night.luau:44`), soit 12 au plus, hors plafonds du jour (`GuardService.luau:197-198`). Lancés par `NightCycleService` à la tombée de la nuit, un par image pour ne pas geler le serveur (a229, `GuardService.luau:5121-5145`), retirés à l'aube (`StopNightPatrol`, `5092-5100`).
- **Où** : sur les points taggés `NightPatrol` de leur zone (attribut `Zone`), triés par nom ; le 1er au 1er point, le 2e au milieu de la liste ; ronde en aller-retour à 10 studs/s avec 2 s de pause (`Night.luau:47-48` ; `GuardService.luau:5102-5120`, `3477-3494`). Les 12 repères de la map sont aujourd'hui dans la « greybox » (L-014) et rendus invisibles (T-391).
- **Repérage** : un joueur dans le couloir, à 40 studs au plus, dans un cône de 45° de demi-angle devant lui, sans mur entre eux, pas protégé (bouclier débutant, potion d'invisibilité, cinématique), le plus proche (`Night.luau:45-46` ; `scan`, `GuardService.luau:3616-3639`), testé toutes les 0,1 s (`3900-3908`).
- **Modèle** : `NightGuard_Z<zone>`, sinon `NightGuard`, sinon le modèle de jour, sinon le rig de remplacement avec une lampe torche ajoutée (`GuardService.luau:193-196`, `4392-4434`). Échelle 1,5 en DEV aussi (`Guards.Scale.Night = true`, `Guards.luau:18`).

### 2.4 Policier et conducteur

- **Policier** : modèle `NPC_Police`, il arrive « du bout de la rue » (le point du circuit des témoins le plus loin de la vitrine), poursuit au plus 30 s (`Witness.Police.ChaseDuration`, `Witness.luau:301`), jusqu'à 4 par magasin (`Witness.luau:307`), et renvoie le joueur attrapé à sa base (`WitnessService.luau:1323-1350`).
- **Conducteur du camion** : copie du conducteur de Clément posée au camion, poursuit le porteur du colis du camion ; s'efface après (`GuardService.luau:281-296`, `4560-4700`).

---

## 3. Ce qui déclenche la poursuite

### 3.1 La prise d'un objet sur le rayon (cas principal)

Quand le joueur prend l'objet sorti du colis, `CarryService` démarre un « portage » (`payload.Kind = "NPCItem"`) et prévient `GuardService.onCarryStarted` (`GuardService.luau:4837-4880`). Le vigile du magasin sort **tout de suite**, quel que soit le chrono HEIST (`spawnForCarrier`, `4763-4797`), et il est **lié à cet objet** (règle a114 : il s'en occupe jusqu'à ce que l'objet revole sur son rayon ou soit rangé, `GuardService.luau:121-147`). Ouvrir un colis ne déclenche rien. Exceptions : colis du camion (`StoreId` « Truck_… », pas de vigile, `4863-4865`) ; joueur déjà poursuivi par un vigile de jour (c'est celui-là qui devient lié, `4872-4877`) ; plafonds de 2.1 atteints (pas de vigile).

Le vigile apparaît en état `Wait` (immobile), puis s'élance **1 s plus tard** (`Chase.StartDelay = 1`, `Chase.luau:410-415` ; `stateEndsAt = now + startDelay()`, `GuardService.luau:4172`). Le joueur reçoit `ChaseState(true)` dès l'apparition (`GuardService.luau:4223-4224`) : « RUN! » s'affiche donc 1 s avant que le vigile bouge.

### 3.2 La fin du chrono HEIST (intrus)

À la fin des 10 s du chrono, `StoreHeistService` appelle `GuardService.ChaseIntruder` pour chaque intrus **encore dans** le magasin (dans son volume `Bounds`), même sans objet (règle de Clément L-118, `StoreHeistService.luau:2135-2152`). Un intrus sans objet n'est poursuivi que **10 s** (`Balance.Guard.IntruderChaseTime`, `Balance.luau:213-216` ; `GuardService.luau:3213-3229`) ; s'il prend un objet entre-temps, la poursuite devient sans fin.

### 3.3 Ressortir sans objet avant la fin du chrono

Avec `Chase.ChaseOnEmptyExit = true` (`Chase.luau:371-377`, V0 de a241, L-219) : un intrus qui ressort de `Bounds` sans rien avant la fin du chrono est poursuivi tout de suite, 10 s (`StoreHeistService.luau:2186-2203`). Le casseur resté dehors (jamais entré) n'est **pas** poursuivi par le vigile (question ouverte de L-235 : « on le poursuit aussi ? »).

### 3.4 Après la cinématique d'ouverture, et les reprises

- Reprise après la cinématique : un vigile figé repart 1 s après la fin (`Chase.WaitAfterReveal`, `Chase.luau:415` ; `GuardService.luau:3885-3893`) ; un ouvreur qui n'a pas pu porter son objet retrouve son chrono, ou le vigile de fin de chrono (`StoreHeistService.luau:3088-3112`).
- Objet tombé au sol (coup de batte d'un autre joueur, ou capture) puis repris : le vigile lié fait demi-tour vers le nouveau porteur (`retarget`, `GuardService.luau:4729-4758` ; `onLinkedPickup`, `4801-4835`), avec de nouveau 1 s d'attente. Un objet ramassé au sol sans vigile lié ne lance aucun vigile (`4859`).
- Déguisement (cabine d'essayage, a411) : un joueur déguisé qui prend un objet redevient joueur et, s'il n'est toujours pas poursuivi après un court délai, un vigile du magasin sort pour lui (`DisguiseService.luau:31-37`). Le déguisement est refusé à un joueur poursuivi ou étourdi (`DisguiseService.luau:528-529`).

### 3.5 Les témoins et la police

Au premier coup sur une vitrine, le « ? » des témoins de la zone se remplit en 8 s (`Witness.FillTime`, `Witness.luau:18`) ; vitrine cassée avant : il se vide. Plein : un témoin joue `CallPolice` (4 s, `Witness.luau:25`), puis un policier par joueur ayant frappé la vitrine (au plus 4) part sur lui, **qu'il porte un objet ou non**, 30 s au plus (`WitnessService.luau:1323-1350`). Un joueur déjà en zone safe n'est pas visé (`GuardService.IsInSafeZone`, `5081-5085`). La dénonciation d'un joueur déguisé lance aussi la police (`DisguiseService.luau:19-24`).

### 3.6 La nuit

Section 2.3 : repérage dans le cône de la lampe, puis 0,5 s d'attente (`REACTION_DELAY`, `GuardService.luau:541` ; `spot`, `3642-3658`), puis poursuite.

### 3.7 Ce qui empêche ou arrête une poursuite

- **Zone safe** (tag `SafeZone`, un seul point de vérité `src/shared/SafeZone.luau`, a157 vague 49) : pas de départ si la cible y est déjà (`GuardService.luau:3912-3913`), abandon dès que sa position **reçue par le serveur** y entre (`3234-3237`), et le vigile ne vise jamais un point de la zone safe, sans marge (`moveTo`, `1129-1143`).
- **Joueur protégé** par sa cinématique d'ouverture : vigile figé (`3852-3869`), pas de nouveau vigile (`5045`).
- **Déjà attrapé** (`OneCatchAtATime`, `3194-3199`).
- **Tutoriel** : le premier braquage du tutoriel a un vigile lent, 12 studs/s à l'échelle 1 (24 réels) (`Config/Tutorial.luau:183` ; `TutorialService.luau:1665` ; `chaseSpeed`, `GuardService.luau:4003-4014`), sans aucune des règles de distance.
- **Potion d'invisibilité** : les vigiles de nuit ne repèrent plus le joueur (`IsHiddenFromNight`, `GuardService.luau:263-266`, `3606-3613`).
- **Produit Robux « Sleeping Guards 60s »** (endormir vigiles et policiers) : décrit dans `Config/Boosts.luau:59-78` (`Ready = false`, `Id = 0`) et `Config/Monetization.luau:278`, **mais rien dans GuardService ne le lit** : pas codé côté vigile.

---

## 4. La machine à états du vigile

États (`GuardState`, `GuardService.luau:356-361`) : `Wait` (vient d'apparaître, ou de repérer, ou de changer de cible), `Chase` (poursuit), `Catch` (vient d'attraper), `Tired` (essoufflé après un abandon), `Return` (rentre en marchant), `Patrol` (ronde de nuit, et de jour en DEV), `Follow` (va garder l'objet tombé au sol), `Fade` (s'efface en fondu avant de disparaître). Chaque changement passe par `setState` (`1342-1367`), qui jette le chemin en cours et remet à zéro la phase de poursuite.

```
          (vol, fin de chrono, repérage de nuit)
 Patrol ─────────────────────────────────┐
 (apparition au GuardSpawn) ──► Wait ──(1 s jour / 0,5 s nuit)──► Chase
                                  │                                │
                                  │ zone safe, plus d'objet…       ├─ capture ──► Catch ──► (objet au sol) Follow ──► (repris) Wait
                                  ▼                                │                 │            │
                               Return ◄──── Tired ◄──── abandon ───┘                 │            └─(15 s sans preneur) Tired
                                  │                                                  └─(DEV ragdoll, ou objet revolé) Return
                                  ▼
                       Fade (au GuardSpawn ou à la porte) ──► disparu   (DEV : reprend Patrol)
```

### 4.1 Les phases de la poursuite (`chasePhase`)

Choisies au départ (`startChase`, `GuardService.luau:2127-2175`) et stockées dans `guard.chasePhase` (`412`) :

| Phase | Qui | Quand | Ce que c'est |
| --- | --- | --- | --- |
| `"Law"` | vigile de magasin, de nuit, policier, **en DEV** (V3 allumée) | dès le départ | une seule loi de vitesse, sans phase (section 5.3) ; l'attribut `ChaseLaw = true` est posé sur le modèle pour le client (`2146-2154`) |
| `"Rush"` puis `"Hold"` | **PROD** : tous ; DEV : le conducteur | `Rush` jusqu'à la distance prévue, puis `Hold` | V2 : « retour doux » pour le vigile de magasin (pas de vraie ruée), vraie ruée pour nuit, police, conducteur (section 5.2) |
| `nil` | tutoriel, ou règle coupée | — | vitesse fixe `Zones[zone].GuardSpeed` (l'ancienne règle) |

### 4.2 Transitions et valeurs

- `Wait → Chase` : après `StartDelay` 1 s (jour, `Chase.luau:414`) ou `REACTION_DELAY` 0,5 s (nuit, policier, conducteur, `GuardService.luau:541`). Pendant `Wait`, aucune capture.
- `Chase → Catch` : capture (section 6). `Catch` dure la longueur de l'animation `Catch`, au plus 3 s (1 s sans animation) (`CATCH_PAUSE`, `CATCH_MAX`, `575-576` ; `catch`, `2559-2567`).
- `Catch → Follow` (PROD, objet tombé dans la rue) : il va à 3 studs de l'objet et attend (`followDrop`, `4706-4725` ; `followStep`, `3422-3453`). `Follow → Wait` si quelqu'un le reprend ; `Follow → Tired` au bout de `Bat.DroppedLifetime` 15 s + 2 s (l'objet revole sur son rayon, `Bat.luau:46`, `FOLLOW_MARGIN`, `GuardService.luau:580`).
- `Catch → Return` (DEV, `GuardCatchRagdoll` : `CatchRagdoll.GuardReturns = true`, `Guards.luau:55-57` ; `GuardService.luau:3949-3963`) : il laisse l'objet et rentre ; il reste lié et fait demi-tour si quelqu'un le reprend.
- `Chase → Tired → Return` : **abandon**. Il n'y a **plus d'abandon au temps ni à la distance** depuis le 11/11 (« poursuite sans fin », Cantin) : seulement zone safe, portage fini (rangé, mort, départ, objet tombé), joueur sans personnage, intrus sans objet au bout de 10 s, fin de la nuit ou sortie du couloir (nuit), 30 s (policier) (`giveUp`, `2363-2388` ; motifs dans `chaseStep`, `3183-3241`). `Tired` dure l'animation `Tired`, au plus 4 s (1,5 s sans elle) (`573-574`).
- **`GiveUpLead = 120` n'est plus une règle d'abandon** : il ne sert qu'à l'échelle de la jauge `GuardMeter` du HUD (vide à 120 studs, pleine à 4) (`Balance.luau:209-212` ; `HudController.luau:247`, `574`). La phrase de L-543 « `GiveUpLead = 120` à revoir » vise donc la jauge, pas la poursuite.
- `Return` (jour) : à 10 studs/s (`RETURN_WALK_SPEED`, `561`, **non multiplié par K**), vers son `GuardSpawn` à travers le magasin (`ReturnEnd = "Reserve"`, `Balance.luau:223`), ou devant la porte si le passage est fermé (`beginDayReturn`, `GuardService.luau:2307-2323`). Il s'efface en fondu de 0,6 s à l'arrivée (`ReturnFadeTime`, `Balance.luau:224`), ou sur place s'il est bloqué 3 s sans chemin ou au bout de 20 s de retour (`563-569`). DEV : arrivé, il reprend sa ronde au lieu de s'effacer (`GuardService.luau:162`).
- `Return` (nuit) : vers le point de ronde le plus proche, à 10 studs/s, puis `Patrol` (`2331-2335`, `3661-3690`).
- Le conducteur ne rentre pas : il s'efface sur place (`2326-2328`). Le policier s'essouffle puis s'efface.

---

## 5. Le déplacement

### 5.1 La mécanique de base (commune à toutes les lois)

- **Qui simule** : le serveur (`SetNetworkOwner(nil)`, `GuardService.luau:4133-4135`). États inutiles du Humanoid coupés (nage, escalade, assis, chute, ragdoll, relevé…, `610-618`, `4136-4138`).
- **Boucle** : `RunService.Heartbeat:Connect(step)` (`5176`) ; `step` (`3978-3999`) appelle `update` (`3845-3976`) pour chaque vigile, à chaque image. En poursuite, `chaseStep` (`3183-3418`) : la capture et la vitesse sont revues **à chaque image** ; le pilotage (ligne de vue, `MoveTo`) toutes les **0,05 s** (`CHASE_STEER_INTERVAL`, `544`) ; le point visé toutes les **0,1 s** (`CHASE_REAIM_INTERVAL`, `547`).
- **Mouvement** : `Humanoid:MoveTo(point)` vers un point visé (`moveTo`, `1131-1143`), redonné seulement si le point bouge d'1 stud ou au bout de 2 s (`AIM_MIN_CHANGE`, `AIM_REFRESH`, `550-551` ; `chaseInSight`, `3030-3034`). La vitesse est la WalkSpeed du Humanoid, réécrite à chaque image par la loi de vitesse (`setWalkSpeed`, `1329-1337`). Il n'y a **pas d'accélération modélisée** : le Humanoid prend sa WalkSpeed presque tout de suite et freine « à environ 700 studs/s² » (mesure citée en commentaire, `Chase.luau:381` et `1852-1853` de GuardService) ; toutes les lois de freinage du code sont des plafonds de WalkSpeed.
- **En vue** (deux rayons, au centre et aux genoux, `canSee`, `1111-1123`) : `MoveTo` droit sur le point visé (`chaseInSight`, `3001-3035`) :
  - PROD (`Rush`/`Hold`) : pendant la phase `Rush`, droit sur le voleur ; ensuite le **point d'interception** (là où, en ligne droite à sa vitesse, il retrouve le voleur qui garde sa vitesse lissée sur 0,3 s), au plus 1,5 s devant lui, jamais derrière un mur ni en zone safe (`interceptTime`, `interceptPoint`, `2896-2946` ; `INTERCEPT_MAX_TIME`, `VELOCITY_SMOOTHING`, `548-549`) ;
  - DEV (`Law`) : droit sur le voleur (vitesse visée nulle, `3365-3370`), mais **au-delà** de lui, sur la même droite, de 0,5 s de sa course (a487, `Chase.V3.AimLeadSeconds`, `Chase.luau:329-343` ; `_LawAim`, `GuardService.luau:2975-2999`). Raison (Play du 25/11) : en visant le voleur lui-même, le Humanoid « arrivait » à son point entre deux visées, freinait, repartait, et un vigile plus rapide n'attrapait jamais.
  - Dans les deux cas : contournement des poteaux fins de la rue (lampadaires) par `Guard/Sidestep` (`Chase.luau:493-506`, `GuardService.luau:3021-3024`) ; écart à droite d'un PNJ qui vient en face, sauf en poursuite (`_NpcAvoid`, `659-667`).
- **Derrière un obstacle** : chemin `PathfindingService` vers le point d'interception, recalculé dès que le but s'éloigne de 4 studs, au plus toutes les 0,3 s, calcul asynchrone (`chaseBehindObstacle`, `3042-3063` ; `computePath`, `1172-1195` ; `Balance.Guard.PathRecomputeInterval = 0.3`, `Balance.luau:204`). En attendant le premier chemin, il court au dernier endroit où il a vu le voleur. Il vise le plus loin des 8 points suivants qu'il peut joindre tout droit (coupe les coins, `farthestReachable`, `1197-1246`, `Chase.PathLookahead = 8`). Sauts : agent qui peut sauter, pas grimper (`agentFor`, `1051-1062`) ; il saute au dernier moment (`PathJumpLead`, `PathJumpLeadMax`, `Chase.luau:460-467` ; `followPath`, `1250-1297`). Les présentoirs bas `Promo_*` sont interdits au chemin (`Guard/PathAvoid`, `Chase.luau:468-492`).
- **Portes, magasin, couloir, escaliers** : il n'y a pas de traitement spécial des portes ; la sortie du magasin est trouvée par le chemin (en Play du 18/11 : 0,9 s du premier pas à la sortie, avant 3,3 à 4 s, L-238). Les magasins n'ont qu'un étage (`DayPatrol.luau:15`). Le couloir est une rue droite : dès la sortie, il voit le joueur en permanence (« 17 contrôles sur 17 par seconde », L-100). Pas d'escalier dans le parcours poursuite à ma connaissance ; la capture tolère 10 studs d'écart en hauteur (`AntiCheat.CatchVerticalReach`, `Config/AntiCheat.luau:72`).
- **Le vigile traverse les joueurs** (PROD et DEV) : groupe « Guards » sans collision avec « Players » (a416, `Guard/ClientView.luau:109-128` ; `Chase.luau:185-188`), parce qu'il doit pouvoir se tenir « devant » la copie en retard du joueur sur le serveur.

### 5.2 La loi de PROD (« V2 », vague 45, puis a249 « retour doux »)

Valeurs de `src/shared/Config/Chase.luau` (toutes « V0 proposé », sauf mention) ; code `distanceRuleStep` et voisins (`GuardService.luau:1586-2125`).

**Vigile de magasin (`SpringReturn = true`, `Chase.luau:389`)** : pas de ruée. À chaque image,
`v = marche du voleur + rapprochement + surplus(écart)`, au moins `HoldMinSpeed` = 24 studs/s (`Chase.luau:118`), plafonnée par `approachCap` (`springSpeed`, `GuardService.luau:1860-1884` ; `springSurplus`, `1831-1843`) :
- « marche du voleur » = sa WalkSpeed **donnée par le serveur** (objet compris), jamais une vitesse venue du client (`1741-1755`) ;
- **rapprochement** = `ClosingSpeedMax × (1 − r)` avec `r` = Speed effective (Speed × trail) / Speed demandée de la zone, bornée de 0 à 1 ; `ClosingSpeedMax` = 16 studs/s (`Chase.luau:117`) ; au-dessus du minimum (`r ≥ 1`), `AboveRequired = "Hold"` : rapprochement 0, « ça garde toujours la même distance » (Cantin 14/11, `Chase.luau:119`) ; zone 1 : minimum `Zone1SpeedRequired = 10` (la Speed que donne l'étape Train du tutoriel ; 60 avec la table d'économie 2) (`Chase.luau:120-125`, `588-591`) (`closingFor`, `closingSpeed`, `GuardService.luau:1711-1734`) ;
- **surplus** selon l'écart à la distance prévue (14 studs, `HoldDistance`, `Chase.luau:97`) : de loin jusqu'à 2,5 × la marche (au-delà de 40 studs, `SpringFar*`, `Chase.luau:392-403`), redescend à 1,5 × (`SpringMaxFactor`, `390`), freins de 160 puis 80 studs/s² (`SpringFarBrake`, `SpringBrake`), puis un rappel linéaire de ±8 studs/s au plus sur les 4 derniers studs (`HoldRecallGain = 2`, `HoldRecallMax = 8`, `Chase.luau:130-136`) ;
- **plafond d'arrivée** (`approachCap`, `GuardService.luau:1918-1997`) : `v ≤ marche + max(√(2·80·(d−14)⁺ + 2·5·(d−4)⁺), 3)` ; depuis la décision de Cantin du 18/11, `ApproachSlowNear = false` (`Chase.luau:109-116`) : le voleur y compte toujours pour sa marche, même s'il s'arrête, donc le vigile ne ralentit plus près d'un voleur arrêté ;
- **voleur qui ralentit** : s'il s'éloigne moins vite que sa marche − 8 studs/s, le vigile garde au moins sa marche + le rapprochement et l'attrape (`_KeepUp`, `GuardService.luau:1999-2017`).

Conséquence voulue : **au-dessus du minimum de sa zone, en ligne droite, le voleur n'est jamais attrapé** (le vigile se tient à 14 studs, qui « fondent » seulement au rythme du rapprochement). Il est attrapé s'il s'arrête, ralentit nettement, ou est sous le minimum (à 50 % du minimum : 8 studs/s de rapprochement, les 10 derniers studs en 1,25 s environ ; calcul de ma part).

**Vigile de nuit et policier** : une vraie **ruée** à 3,9 × la marche, au moins 156 studs/s (`RushWalkFactor`, `RushMinSpeed`, `Chase.luau:95-96`), freinée à 1 000 studs/s² (`RushBrake = 250 × K²`, `100`), jusqu'à 14 studs ; puis marche + rapprochement + rappel. Leur minimum vaut 2 × la Speed actuelle du voleur (`NightGuardRequiredFactor`, `PoliceRequiredFactor`, `126-127`) : `r = 1/2`, rapprochement fixe de 8 studs/s : **ils attrapent toujours**, environ 1,25 s après la fin de la ruée (en-tête `Chase.luau:22-25`, `34-40`), sauf zone safe (et 30 s pour le policier).

**Conducteur du camion** (PROD et DEV) : ruée, puis la marche du voleur × (1 + 4 %/s depuis la fin de la ruée), au plus × 2 (`DriverGrowthPerSecond`, `DriverMaxFactor`, `Chase.luau:128-129`).

### 5.3 La loi de DEV (« V3 », a443, refonte de Cantin du 24/11)

Calcul pur dans `src/server/Services/Guard/ChaseLaw.luau` (113 lignes), appelé par `_LawSpeed` (`GuardService.luau:2019-2054`) ; valeurs `Chase.V3` (`Chase.luau:284-370`). Inspirée de la mesure de Steal an Egg (section 12). À chaque image :

- `D` = distance de croisière = `max(24 studs, 0,5 s × marche du voleur)` (`HoldDistance`, `HoldSeconds`, `Chase.luau:321-322` ; `ChaseLaw.Distance`, `57-61`) ;
- `retour` = marche + 1,5 × (écart − D) (`ReturnGain`, `323`) ; le surplus s'efface si le voleur revient vers le vigile (`ChaseLaw.luau:81-85`) ;
- `plancher` = la vitesse propre du vigile (`base`) si le voleur fuit (il s'éloigne à plus de 90 % de sa marche), `max(base, marche)` s'il ne fuit plus (moins de 50 %), en continu entre les deux (`FleeLow`, `FleeHigh`, `327-328` ; `ChaseLaw.Flee`, `63-74`) ;
- `v = clamp(max(plancher, retour), 0, max(base, 3,5 × marche))` (`ReturnSurplusFactor = 2.5`, `326` ; `ChaseLaw.Speed`, `76-95`) ;
- en arrivant sur un voleur qui avance, `v ≤ vitesse d'éloignement + écart / retard compensé` (a487, `ChaseLaw.Approach`, `105-111` ; `GuardService.luau:2044-2052`), pour ne jamais passer la place où le joueur se voit avant la capture.

**`base`** : vigile de magasin = `Zones[zone].GuardSpeed`, sans autre multiplicateur (`GuardService.luau:2031`) ; vigile de nuit et policier = marche du voleur + 8 (ils attrapent toujours). Conducteur : garde la loi V2 (`_V3Kind`, `1605-1618`).

Ce que ça donne (en-tête `ChaseLaw.luau:20-27`) :
- **vigile plus lent que le voleur** (`base < marche`) : il court à la marche du voleur, calé à `D`, revient vite s'il a pris du retard, retombe à `base` s'il est trop près ; **il n'attrape jamais en ligne droite**, et il ne **décroche jamais** non plus (le retour va jusqu'à 3,5 × la marche) ;
- **vigile plus rapide** : rapprochement constant `base − marche`, sans ruée ni frein, jusqu'à la capture ;
- **voleur qui s'arrête ou ralentit** : le vigile garde au moins la marche du voleur et l'attrape en `D / marche` s au plus (0,26 à 0,75 s selon la zone d'après la fiche, section 15).

**Différence de fond avec la PROD** : en V2, ce qui compte est la Speed du voleur comparée **linéairement** à la Speed demandée (`r`) ; en V3, seule compte la **marche** (logarithme de la Speed) comparée à la vitesse fixe du vigile de la zone. Voir le tableau de 5.4.

### 5.4 Les vitesses, zone par zone (calcul de ma part, d'après la config)

`GuardSpeed` = 2 × arrondi(0,9 × marche au panneau à l'échelle 1 + 1) ; zone 1 fixée à 13,4 × 2 = 26,8 (`Zones.luau:19-21`, `98`, `218-220`). Marche « au panneau » = celle que donne la Speed demandée ; « avec objet » = × 0,9.

| Zone | Speed demandée (table 1, PROD) | Marche au panneau | Avec l'objet | `GuardSpeed` (base V3) | V3 (DEV) : joueur au panneau, objet en main | V2 (PROD) : joueur au panneau | Distance à la zone safe, et temps de course au panneau |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 0 (minimum de la règle : 10) | 32,0 | 28,8 | 26,8 | vigile plus lent : croisière à 24 studs, jamais pris en ligne droite, **même à Speed 0** | Speed ≥ 10 : tenu à 14 studs ; Speed 0 : attrapé (4,8 s en Play, L-238) | 75 studs, 2,6 s |
| 2 | 3 000 | 43,9 | 39,5 | 41,6 | vigile plus rapide de 2,1 studs/s : de `D` = 24 studs, ~11 s pour attraper | tenu à 14 studs | 175 studs, 4,4 s |
| 3 | 100 000 | 56,0 | 50,4 | 52,4 | +2,0 studs/s, `D` = 25,2, ~12 s | tenu | 300, 6,0 s |
| 4 | 3 000 000 | 67,8 | 61,0 | 63,0 (63,2 en table 2) | +2,0 studs/s, `D` = 30,5, ~15 s | tenu | 450, 7,4 s |
| 5 | 100 000 000 | 80,0 | 72,0 | 74,0 | +2,0 studs/s, `D` = 36, ~18 s | tenu | 625, 8,7 s |
| 6 | 3 000 000 000 | 91,8 | 82,6 | 84,6 (91,0 en table 2) | +2,0 studs/s, `D` = 41,3, ~20 s | tenu | 825, 10 s |

**Option A (Cantin, 29/11, branche `poursuite-option-a`)** : en V3 seulement, le vigile de magasin de jour prend pour base `Zones[zone].PanelCarrySpeed`, la marche d'un porteur exactement au panneau, objet compris (calculée comme `StatsService`, sans marge ni arrondi ; interrupteur `Chase.V3.PanelBase`, lu dans `GuardService._LawSpeed`). Table 2 (DEV) : zone 1 26,8 → 28,8 ; zone 3 52,4 → 50,348 ; zone 6 91,0 → 88,968. `GuardSpeed` ne change pas (V2, PROD, vigile de nuit, policier, témoin, tutoriel). Résultat du modèle (`docs/claude/poursuite/modele-resume.txt`) : sous le panneau l'écart baisse de base − marche (zone 3 : 1,6 studs/s à 0,5 ×, 0,26 à 0,9 ×) ; à 1 × il reste à `D` (dérive ≤ 0,05 studs/s, la WalkSpeed n'étant réécrite qu'au-delà de 0,05) ; au-dessus, il reste à `D` quel que soit le multiple ; arrêt net ou demi-tour au panneau : pris en 0,5 et 0,25 s. Le tableau et la lecture ci-dessous décrivent la base d'avant (`GuardSpeed`).

Lecture :
- En V3, pour **distancer** le vigile d'une zone, la marche avec l'objet doit dépasser `GuardSpeed` : environ 1,9 fois la Speed du panneau avec la table 1 (2,4 fois avec la table 2, `WalkPerDecade = 2,95`, `Balance.luau:276-292`). Au panneau tout juste, le vigile est un peu plus rapide mais n'a pas le temps d'attraper avant la zone safe s'il part de `D` (calcul : 11 à 20 s pour combler `D`, contre 4 à 10 s de course). Le chiffre de L-543 « 26,8 contre 32 » oublie le −10 % de l'objet : c'est 26,8 contre 28,8.
- En V2, l'écart de vitesse est « calculé » : au-dessus du minimum, le vigile garde 14 studs quelle que soit sa vitesse propre (`GuardSpeed` ne sert plus qu'au `Follow` et à la règle coupée).
- Sous le panneau, la V2 punit fort (rapprochement jusqu'à 16 studs/s, linéaire en Speed), la V3 punit peu (à 10 % de la Speed demandée, marche plus basse de 7,2 studs/s, donc rapprochement ≈ 9 studs/s ; à 50 %, ≈ 4 studs/s ; calculs de ma part). La fiche voulait un rapprochement d'environ 0,45 × la marche pour un poursuivant plus rapide (section 12) : ni V2 ni V3 ne le font.
- La longueur de la zone (L-543) ne change rien à la capture en ligne droite, dans aucune des deux lois : un voleur au-dessus du seuil n'est jamais rattrapé, un voleur sous le seuil l'est plus ou moins vite ; elle change seulement **la durée** de la poursuite.
- Vigile de nuit : sans la règle, 160 studs/s (`Night.ChaseSpeed = 80 × K`, `Night.luau:56`) ; avec elle (PROD et DEV), marche + 8 : toujours attrapé, seule la zone safe ou le mur sauvent.
- Vitesse du joueur : tapis (Speed), trail (multiplie la Speed), la potion de vitesse est retirée depuis le 14/11 (`StatsService.luau:17-21`) ; le gamepass « x2 SPEED » est permanent (DoubleSpeed, a319). Sur téléphone en PROD, le stick à moitié donne la moitié de la marche (`FullSpeedStick` éteint) : voir le défaut D6.

### 5.5 L'animation suit-elle ?

Le serveur joue `Run` au pas du vigile : vitesse de lecture = WalkSpeed / (20 × échelle), bornée de 0,6 à 3,2 (jour) ou 8 (nuit) (`GAIT_REFERENCE`, `GAIT_SPEED_MIN/MAX`, `GuardService.luau:595-602` ; `gaitSpeed`, `1305-1315` ; `Night.GaitSpeedMax`, `Night.luau:60`). Au-dessus de 1,3 × sa vitesse de zone, `Sprint` remplace `Run` (référence 30 studs/s, `Chase.Sprint`, `Chase.luau:560-575` ; `Guard/Gait`). En retour V3 à 3,5 × la marche (jusqu'à ~290 studs/s en zone 6), la borne de 3,2 est dépassée : **les pieds glissent** (déduction).

---

## 6. La capture

### 6.1 Quand le serveur décide la capture

Tout dans `chaseStep` (`GuardService.luau:3242-3326`). Portée de base : `Balance.Guard.CatchDistance = 4` studs (`Balance.luau:205`) ou `Night.CatchDistance = 4` (`Night.luau:61`), à l'horizontale, 10 studs d'écart en hauteur au plus, et « peut toucher » : ligne libre, ou ligne « en L » (voleur perché sur un meuble bas), ou voleur dont le centre est dans une pièce (il traverse un mur) (`src/shared/CatchReach.luau:1-84`).

Mesure, pour un voleur que les vigiles traversent (cas normal, PROD et DEV, a416) :
- **capture « vue »** : distance entre la position **reçue** du voleur et la place qu'avait le vigile **un retard plus tôt** (`seenAt`, relevé tenu par le serveur, `Guard/ClientView.Seen`, `ClientView.luau:257-276`), à la portée de contact, sans mur entre eux (`GuardService.luau:3254-3266`). Idée : ne déclencher que quand le joueur a **vu** le vigile le toucher. Aucune position estimée ne déclenche de capture ;
- **capture « coincé »** (`StuckCatch`, `Chase.luau:420-447`) : un voleur à portée de sa position serveur qui n'a pas bougé d'1 stud depuis 0,3 s, avec un vigile bloqué lui aussi, même étage, derrière un panneau de rayon `Shelf*` de 0,75 stud au plus, est attrapé **sans ligne de vue** (`stuckCatchable`, `GuardService.luau:3065-3151`), à condition que le joueur l'ait vu à portée (`StuckSeen`) ; jamais par le vigile de nuit ;
- **PROD seulement — « annoncée »** (a420, `Chase.ClientView.Contact`, `Chase.luau:226-249`) : la capture n'est gardée que si le joueur verra encore le vigile à 5 studs au plus quand elle lui arrivera (`ClientView.Announced`, `ClientView.luau:396-416` ; `GuardService.luau:3291-3296`) : pas de capture « au passage » d'un vigile qui traverse le joueur à grande vitesse ;
- **DEV seulement — « croisé »** (a443, Cantin 24/11 : « quand tu fais un demi-tour vers le vigile, t'es censé être attrapé ») : capture si, entre le pas d'avant et celui-ci, le voleur et le vigile vu se sont croisés à portée, quelle que soit leur vitesse (test balayé, `_LawCross`, `GuardService.luau:3153-3181`, `3283-3290`) ; la règle « annoncée » ne s'applique plus en V3 ;
- **portée** : PROD 4 studs ; DEV 3 studs (`ChaseContactReachDev`, `Chase.luau:63-90`, `596-603`) pour la capture vue, le croisement et l'arrêt imminent ; « coincé » garde 4.
- Règle de secours (si les groupes de collision manquent) : capture à 4 studs de la position **estimée** du voleur, ou à 3 studs de sa copie serveur (`LagContactReach`, `Chase.luau:160-165` ; `GuardService.luau:3267-3271`).

Avant la capture, le vigile peut s'**arrêter net** (son élan coupé) :
- `Imminent` : la capture est attendue dans 0,12 s si le voleur continue tout droit (`DisplaySeconds`, `Chase.luau:205-208` ; `ClientView.Imminent`, `ClientView.luau:278-312` ; `GuardService.luau:3331-3337`) ;
- `Brake` : il est à `StandOff` (3 studs PROD, 2 DEV) de la position estimée du voleur, ou il a dépassé un voleur arrêté (`ClientView.Brake`, `ClientView.luau:372-394` ; `GuardService.luau:3338-3343`) ;
- en V3, ni l'un ni l'autre sur un voleur qui avance encore (il « piétinait » à 4,4 à 4,7 studs, banc a443) : il garde sa vitesse jusqu'au contact (`3327-3331`).

### 6.2 Ce qui arrive au joueur

`catch` (`GuardService.luau:2559-2724`), `nightCatch` (`2728-2823`) :

| Étape | PROD (vigile de magasin) | DEV (vigile de magasin) |
| --- | --- | --- |
| Tout de suite | vitesse à 0 (modificateur `GuardStun` = 0 de `StatsService`, `stun`, `2393-2403`) ; le vigile joue `Catch` ; message « Caught! Recommended speed: X » (zone 1 : « Caught! ») (`2590-2593`, `2719-2722`) | idem |
| L'objet | rue : il **tombe au sol** à l'endroit de la capture (`CarryService.Fail`, « Caught ») ; magasin d'origine, ou **3e capture du même objet** (`ReturnToShelfAfterCatches = 3`, `Chase.luau:137-142`) : il **revole sur son rayon**, en passant d'abord par la main du vigile (animation `PickUp`, `Guard/CatchPickUp`, `Chase.luau:507-529`) | idem pour l'objet ; dehors, le vigile ne le garde pas (voir plus bas) |
| La poussée | au marqueur `Impact` de `Catch` : `LinearVelocity` de 40 studs/s à l'horizontale + 25 vers le haut, 0,15 s, à l'opposé du vigile (`knockback`, `2405-2438` ; `KNOCKBACK_*`, `531-538` ; écoute du marqueur `4208-4210`) ; client : `Knockback`, `Knockdown`, `GetUp` (`ChaseController.luau:13-17`) | **ragdoll** : le serveur prend le personnage, coupe ses Motor6D, le lance à 30 studs/s, 0,6 s en l'air (≈ 18 studs, 23 à 27 vus en Play), relevé debout 2 s après, face au vigile (`Guard/CatchRagdoll.luau:174-233`, `Guards.luau:45-58`) ; si le ragdoll rate : éjection V3 immédiate (40 + 22 vers le haut, 0,2 s, sans attendre `Impact`, `Chase.luau:356-363`, `_EjectNow`, `GuardService.luau:2440-2453`) |
| Étourdi | 2,4 s (`CatchStunDuration`, `Balance.luau:206-208`), compté du coup | idem |
| Mise en scène | remote `CatchScene` au coup : HUD coupé, `MUS_Chase` coupée, caméra en plan large de côté qui montre les deux corps (`Chase.CatchShot`, `Chase.luau:530-548`), écran « CAUGHT! » (`CatchSceneController.luau:1-30`, `HeistFeel.Catch.SceneTime = 2.2`) | **rien** : « ragdoll seul » (`GuardCatchRagdollOnlyDev`, L-501, `GuardService.luau:2573-2579`, `2666-2668`) ; `GetUp` au relevé |
| Le vigile ensuite | va garder l'objet (`Follow`) jusqu'à ce qu'on le reprenne (il repart sur le preneur) ou 15 s (l'objet revole, il rentre) | **rentre au `GuardSpawn`** en laissant l'objet (`CatchRagdoll.GuardReturns`), fait demi-tour si quelqu'un le reprend |
| Attrapé la nuit par un vigile de magasin | renvoyé à sa boutique 2 s après le coup (`DayCatchAtNightSendsHome`, `Chase.luau:549-555`) | idem |

**Vigile de nuit** : vitesse à 0 jusqu'au renvoi (8 s au plus), objet rendu (rayon ou sol), puis **arrestation** si l'animation `Arrest` existe (le joueur joue `Arrested`, pas de poussée), sinon le coup de `Catch` ; renvoi à sa boutique 0,6 s après (`Night.SendHomeDelay`, `Night.luau:67`), étourdi 2 s, « Caught by a night guard! Back to your shop. » (`GuardService.luau:2728-2823`, `527-529`). **Policier** : même capture que le jour, puis renvoi à la base 0,6 s après le coup (`2633-2658`). Message « Busted! The police caught you. » (`Witness.luau:315`).

Pertes : aucune autre que l'objet porté (pas d'argent).

### 6.3 PROD et DEV, en résumé

- PROD : capture à 4 studs « vue », annoncée à 5 studs au plus, arrêt net du vigile à 3 studs, poussée au marqueur `Impact`, chute animée, caméra de capture, vigile qui garde l'objet.
- DEV : capture à 3 studs « vue » ou « croisé », vigile qui ne freine pas sur un voleur qui avance, image du vigile freinée chez le joueur (section 7), joueur retenu au contact (7.4), ragdoll sans mise en scène, vigile qui rentre.

---

## 7. Le réseau et l'affichage

### 7.1 Le problème de fond

Le joueur simule lui-même son personnage : à son écran, il est **à sa vraie place** (en avance sur ce que sait le serveur). Le serveur reçoit cette place avec un **retard montant** (réseau + tampon de réplication de la physique, présent **même à ping 0**). Le serveur simule le vigile à sa vraie place, et le joueur le voit avec un **retard descendant**. Donc, à la capture décidée par le serveur entre « son » vigile et la copie en retard du voleur, le joueur voyait le vigile à `portée + vitesse du voleur × retard montant + vitesse du vigile × retard descendant` (`Chase.luau:166-196`). Banc a416 (retard simulé 0,25 s + 67 ms de ping) : capture vue à 12,5 studs en zone 1, 30,2 en zone 6, 44,1 au plafond de la marche — c'est la plainte « le vigile attrape de hyper loin » (Cantin, 23/11).

### 7.2 Ce que fait `Guard/ClientView` (serveur, a416, a420)

Module `src/server/Services/Guard/ClientView.luau` (426 lignes), réglages `Chase.ClientView` (`Chase.luau:197-283`), **actif en PROD et en DEV** (`ClientView.Enabled = true`, pas d'interrupteur de `Features`) :
- **retard compensé** `Lag = min(BaseSeconds + ping × 2, MaxSeconds)` = `min(0,34 + 2 × ping, 0,6)` s (`BaseSeconds = 0.34` mesuré en Studio le 24/11, `MaxSeconds = 0.6`, `LagPingFactor = 2`, `Chase.luau:154`, `199-209` ; `ClientView.Lag`, `225-233`) ;
- **position estimée** du voleur = position reçue + sa vitesse au sol (bornée à sa WalkSpeed) × `Lag`, arrêtée 1 stud avant un mur (`Estimate`, `236-255`) : c'est là que se mesurent la distance gardée et le point visé ; le vigile se tient donc là où le joueur le verra à la bonne distance, souvent **devant** la copie serveur du voleur (d'où la traversée des joueurs) ;
- **capture vue** sur le relevé du vigile un `Lag` plus tôt (`Seen`) ; **arrêt imminent**, **frein**, **annonce**, **coincé vu** (section 6.1) ; après la capture, le vigile rejoint à 32 studs/s, pendant 0,4 s, le joueur qui glisse encore sur son élan, jusqu'à `StandOff` (`Settle`, `SettleSeconds`, `SettleSpeed`, `Chase.luau:224-225` ; `ClientView.luau:314-340` ; `GuardService.luau:3937-3948`).
- Une erreur sur le retard décale seulement l'image du vigile (0,05 s d'erreur = 4 studs à 83 studs/s), pas le moment de la capture ; gonfler son ping ne fait rien gagner (`Chase.luau:194-195`).

### 7.3 L'image freinée côté client (DEV seulement, a433, a450)

`src/client/Controllers/GuardViewController.luau` (453 lignes) et le calcul pur `src/shared/GuardView.luau` (185 lignes), réglages `Chase.ClientView.Display` (`Chase.luau:250-282`), **seulement si la V3 est allumée** (`GuardViewController.luau:367`). Chez le joueur poursuivi seulement, le **corps** du vigile est décalé par rapport à son HumanoidRootPart (en modifiant le joint « Root », Motor6D ou `AnimationConstraint` selon le modèle, sans jamais toucher la vraie position) :
- en ligne droite, aucun écart ;
- l'image n'entre jamais, par son propre mouvement, à moins de `MinGap` (3 studs ; 2 en DEV avec `ChaseContactReach`) du joueur, et à moins de 8 studs (`SideRange`) elle ne passe ni devant, ni à côté, ni à travers ;
- si le vrai vigile a dépassé le joueur (arrêt net), l'image reste derrière ; elle rejoint la vraie place sans saut (`ReturnSpeed = 24`, `ReturnRate = 6`) ;
- au-delà de 80 studs, ou d'un autre étage (6 studs de haut), aucune règle.
Rien n'est envoyé au serveur. **Les autres joueurs voient le vigile à sa place répliquée**, sans freinage (`Chase.luau:266-268`).

Pourquoi c'était nécessaire : le serveur n'apprend un arrêt net qu'un retard plus tard ; pendant ce temps, à l'écran du joueur, le vigile « le traversait » de vitesse × retard − 14 studs (au-dessus d'environ 41 studs/s en Studio, d'environ 26 avec 100 ms de ping) (`Chase.luau:226-235`, `250-253`). **En PROD, ce correctif n'est pas actif** (défaut D2).

### 7.4 La retenue au contact (DEV seulement, a443)

`Chase.V3.ContactHold` (`Chase.luau:344-355`), dans `GuardViewController` (`GuardViewController.luau:31-38`, `219-228`) : dès que le joueur touche l'**image** de son vigile en poursuite V3 (3,25 studs ; 2,25 avec `ChaseContactReach`), **sa direction de marche est mise à zéro** (`Humanoid:Move(0)` après le module de contrôle) pendant 0,6 s au plus, le temps que la capture du serveur arrive ; sans capture, il repart, pas de nouvelle retenue avant 1 s. C'est un artifice d'affichage : un client qui l'enlève est attrapé quand même (au croisement), il voit seulement la capture arriver plus loin.

### 7.5 Pourquoi une capture peut encore sembler venir « de loin » ou « à travers »

- Le serveur ne décide qu'un `Lag` (0,34 à 0,6 s) après que le joueur a vu le contact : sur un arrêt net, la capture vient environ 0,65 s après l'arrêt (mesuré en Play, T-306, T-326).
- PROD : sans image freinée, le vigile dépasse à l'écran un joueur qui pile à grande vitesse (≈ 4,5 studs à 54 studs/s, T-306) ; et un demi-tour vers le vigile pendant son retour rapide pouvait encore donner une capture annoncée à 10 à 15 studs (T-306 ; corrigé en V3 par le test « croisé »).
- DEV : un vigile 1,5 fois plus grand, capture à 4 studs entre centres : 1,75 à 3,75 studs « d'air » devant le corps (`Chase.luau:212-221`) : d'où `ChaseContactReach` (3 studs).
- La zone safe se juge sur la position **reçue** : le joueur qui se voit déjà dans la zone safe peut encore être attrapé pendant `Lag` (déduction ; non signalé en test).
- Les spectateurs voient le voleur et le vigile avec le même décalage que le serveur : à une capture « vue », le vrai vigile du serveur est déjà `vitesse × Lag` plus loin que le relevé utilisé ; ils peuvent donc voir le vigile **sur ou au-delà** du voleur au moment où il tombe (déduction, non mesurée).

---

## 8. Animations, sons, effets d'UI

### 8.1 Animations des vigiles

Contrat `src/shared/Contract/Animations.luau` (la liste qui fait foi des noms) :

| Modèle | Animations | Source |
| --- | --- | --- |
| Vigile de magasin (`Guard_Z1` à `Z6`) | `Idle` (boucle, Idle), `Walk` (boucle, Movement), `Run` (boucle, Movement), `Catch` (Action, marqueur `Impact`), `Tired` (Action), `PickUp` (Action, marqueur `Grab`), `Sprint` (boucle, Movement) | `Animations.luau:94-117` |
| Vigile de nuit (`NightGuard`) | les 5 premières, plus `Arrest` (Action, marqueur `Grab`) ; pas `PickUp` ni `Sprint` | `Animations.luau:104-107` |
| Conducteur | `Idle`, `Walk`, `Run`, `Catch` (marqueur `Impact`) | `Animations.luau:142-152` |
| Policier (`NPC_Police`) | celles des vigiles (rangé dans `Assets/Guards`) | `GuardService.luau:298-301` |
| Témoin | dont `CallPolice` (boucle, Action, marqueur `Call`) | `Animations.luau:127-132` |
| Joueur | `Knockback` (marqueur `Land`), `Stunned`, `Knockdown` (marqueur `Land`), `GetUp`, `Arrested` (marqueur `Grab`), `CarryIdle`/`CarryRun` (haut du corps) | `Animations.luau:49-64` |

**Qui les joue** : le **serveur** joue celles des vigiles (il possède le vigile et son `Animator`), par `AnimPlayer` (`GuardService.luau:4153`, `4497`) ; c'est aussi le serveur qui écoute le marqueur `Impact` pour pousser le joueur, « parce que tous les joueurs doivent voir le même coup » (`GuardService.luau:63-68`). Le client joue celles du joueur (`ChaseController`). Une animation absente ne joue rien (avertissement une fois en Studio).

`Alert` (le vigile sursaute, montre la vitrine et siffle, 0,5 s, marqueur `Alert`, au premier coup sur la vitrine) est **publiée par Clément** et posée dans `Guard_Z1` à `Z6` (L-526, 28/11), mais **pas encore au contrat ni dans le code** (aucune trace dans `GuardService.luau` ni `Animations.luau`) ; test T-482 en attente du code.

### 8.2 Sons

- `Catch_Impact` au marqueur `Impact` de `Catch`, en 3D sur le vigile (`src/shared/Anim/MarkerSounds.luau:69-71`).
- Au départ de la poursuite, chez le joueur : `Heist_Grab`, puis `Chase_Whistle` 0,5 s après ; `Guard_Radio` une phrase sur deux de la bulle du vigile (`Config/ChaseFeel.luau:15-22`, `50`).
- Musique : `MUS_Chase` monte 1,8 s après le départ, jouée depuis 1,5 s de son début (`ChaseFeel.luau:25-30`) ; en DEV (`StealMusicDev`), `MUS_Steal` dès la prise, à la place des autres, jusqu'à la zone safe ou la capture (`Config/Music.luau:65-87`). Coupée net à la capture (`CatchSceneController`).
- Arrivée en zone safe avec l'objet : `Heist_Escape` (et en DEV un son de serveur, `ServerWinSound`).

### 8.3 Effets d'UI

- `UI_Chase` de Clément (« RUN! », bords rouges qui battent) allumé pendant la poursuite ; pendant le chrono, avant qu'on soit poursuivi, seul `HeistHint` (`ChaseController.luau:19-31`).
- HUD masqué pendant la poursuite sauf `UI_Chase` et le chrono `HeistTimer` ; vigile surligné en rouge (Highlight posé par le client) ; bulle `BB_GuardShout` sur sa tête, une phrase (« STOP RIGHT THERE! », « THIEF! »…) toutes les 2,4 s (`ChaseFeelController.luau:1-31` ; `ChaseFeel.luau:32-53`).
- Jauge `GuardMeter` du HUD et battements de cœur sous 10 studs (`HeartbeatDistance`, `Balance.luau:217` ; `ChaseController.luau:3-11`).
- DEV (`HeistTensionDev`) : chevrons `FX_ChaseChevron` au sol de soi jusqu'à sa boutique, une vague toutes les 1,6 s, chemin calculé par `PathfindingService` ; vigile en rouge à travers les murs (`HL_ChaseGuard`) ; flash d'arrivée en zone safe (`Config/HeistTension.luau:13-50`).
- Capture : section 6.2.

---

## 9. L'historique utile

### 9.1 Les grandes étapes (git et liaison)

| Date | Étape | Commit ou ligne |
| --- | --- | --- |
| 06/11 | Premier vigile de jour (DEV-018) : apparition, poursuite à vitesse fixe par zone, capture à 4 studs | `9c5ee583` |
| 07/11 | Vigiles de Clément branchés à leur taille (L-040, L-048), groupe de collision « Guards », cycle jour/nuit | `f43dbd24`, `54f9b15e`, `1a0cc2e1` |
| 08/11 | Coup au marqueur `Impact` (L-071), retour par un chemin et fondu (L-077), magasin rouvert après le retour | `a90f2441`, `1e157938`, `0ba1a4b7` |
| 10/11 | Clément : « le vigile suit mal, 1 à 2 s pour tourner » (L-091) ; chute `Knockdown`/`GetUp`, arrestation de nuit (L-076) | `545f92a8`, `54cfb0d7` |
| 11/11 | « Poursuite sans fin » (plus d'abandon au temps ni à la distance), point d'interception (Cantin), ambiance de poursuite (L-095) | `3100cf33`, `2882fcf7`, `572c395e` |
| 13/11 | Règles du braquage de Clément (L-118 : vigile à la fin du chrono) ; objet lié au vigile (a114) | — |
| 14/11 | **Vague 45 (a153)** : « poursuite à distance » (ruée puis distance gardée selon Speed / minimum) ; audit de capture (a146, `CatchReach`) | — |
| 15/11 | a168, a173, a174 (ruée +30 %, 3e capture = retour au rayon), a193 (compensation du ping) | — |
| 16/11 | Vague 61 (a198) : vitesses réelles × 2 ; a224 : ralentir en arrivant | — |
| 17-18/11 | **a249, a250, a252 (phase 2)** : « retour doux » au lieu de la ruée, départ 1 s après la prise, une capture à la fois, minimum de 10 en zone 1, capture « coincé », chemin qui coupe les coins, présentoirs `Promo_` évités, poteaux contournés, vigile qui ramasse l'objet ; Cantin : « enlève le ralentissement quand le vigile est très proche » (`ApproachSlowNear = false`) | L-235, L-238, L-244, L-245, L-248, L-260 ; `bbb9d94a`, `8004e3d7` |
| 23-24/11 | **a416** (« le vigile attrape de hyper loin ») : capture sur ce que voit le joueur, vigiles qui traversent les joueurs ; **a420** : arrêt net, voleur immobile, pas de capture au passage ; **a433** : image freinée côté client | L-314 point 3, L-341 point 3 ; `eac375a4`, `ac0437b2`, `befe3dff` |
| 24/11 | Cantin : « sur la poursuite, on a un énorme problème, on repart de zéro » → fiche `docs/references/Poursuite.md` → **a443 poursuite V3** (DEV seulement), demi-tour = capture | `4d0daa84`, `65cb1d54`, L-358 point 5 |
| 25/11 | a450 (image freinée avec une `AnimationConstraint`) ; **a487** : « on n'arrive pas à se faire attraper par un vigile plus rapide que nous » → visée au-delà du voleur, approche bornée | `2603f87b`, `c7e5e3d6`, L-433 point 1 |
| 25-28/11 | Demandes de Clément : ragdoll à la capture et vigile qui rentre (L-426), vigiles ×1,5 (L-437), ronde dans le magasin (L-438) → **a518** (DEV) ; ronde qui bute (L-494) → a529 ; « ragdoll seul » (L-501) → a537 ; vêtements des vigiles agrandis (L-540) | `349cff39`, `1af8c05b`, `7dc01924`, `c352f336` |
| 28/11 | Cantin : « le vigile court sur le joueur environ 1 seconde puis l'attrape, même s'il n'est pas encore tout près » → capture au contact, `ChaseContactReach` (DEV) | `08572153` |
| 28/11 | Clément : refonte des zones, zone 1 plus longue (L-543, rien de changé dans la map) | L-543 |

### 9.2 Décisions de Cantin et Clément qui fixent la poursuite (à respecter ou à rediscuter)

- Poursuite sans fin : abandon seulement en zone safe ou fin de portage (Cantin, 11/11).
- Le vigile coupe la route (Cantin, 11/11) ; puis, en V3, il reste derrière le voleur et coupe les virages, « jamais de contournement, il doit rester bien derrière lui » (Cantin, 24/11, `Chase.luau:258-260`).
- Au-dessus du minimum de la zone, en ligne droite, la distance ne bouge pas (« Hold », Cantin 14/11), mais le vigile ne lâche jamais prise (Cantin 17/11).
- Départ 1 s après la prise (Cantin 17/11) ; une capture à la fois ; zone 1 : capture possible avec un petit minimum.
- Pas de ralentissement près d'un voleur qui s'arrête (Cantin 18/11).
- Vigile de nuit et policier attrapent toujours (Cantin 14/11) ; le vigile de nuit renvoie à la base (Clément, L-245).
- Capture vue par le joueur, jamais de loin ; le vigile ne traverse pas le joueur à l'écran (Cantin, 23-24/11).
- Demi-tour vers le vigile = capture (Cantin 24/11).
- Un vigile plus rapide que soi doit attraper (Cantin 25/11).
- Ragdoll loin à la capture, l'objet reste au sol, le vigile rentre et revient si on reprend l'objet ; au 3e arrêt, l'objet retourne au magasin (Clément, 25-26/11, L-426) ; ragdoll seul (Clément 28/11, L-501).
- Vigiles 1,5 fois plus grands et en ronde dans le magasin (Clément 27/11, L-437, L-438).
- Capture seulement au contact (Cantin 28/11).
- Mécanique copiée de Steal an Egg, **jamais son look** (fiche, section 0).

### 9.3 Tests humains encore ouverts sur la poursuite

Liste « Tests à faire » de la liaison (lignes `- T-NNN`) :

| Test | Qui | Ce qu'il vérifie | État |
| --- | --- | --- | --- |
| T-003 | à deux | vigile qui change de cible quand un 2e joueur reprend l'objet | vu seul par Claude |
| T-035 | téléphone | poursuite et casse lisibles | jamais joué |
| T-074 | seul | rentrer en zone safe fait faire demi-tour au vigile ou au policier | vu dans la sortie |
| T-079 | à deux | batte sur un porteur, reprise, vigile qui poursuit le preneur | vu seul |
| T-103, T-104 | seul | capture mise en scène (« CAUGHT! », caméra), alerte et HUD pendant la poursuite | PROD |
| T-116 | seul | `GetNetworkPing` vaut-il l'aller ou l'aller-retour (`LagPingFactor`) | jamais joué : **la compensation entière repose sur ce facteur** |
| T-119, T-153 | seul | vigile de nuit et policier : capture en ~1,25 s, sensation | vu au banc |
| T-126 | à deux | vigile figé pendant la cinématique d'ouverture | vu par Claude et Cantin |
| T-137 | à deux | double capture évitée | vu seul |
| T-188 | PC, tél. | grands magasins : le vigile part du fond, la poursuite reste jouable | partiel |
| T-204 | PC | poursuite de 10 s de l'intrus sans objet | sensation |
| T-218 | PC | sensation de la poursuite PROD (retour doux, 14 studs) ; à-coup au pilastre de `ZoneGate_3` (73 → 26 studs/s) | vu par Claude (18/11) |
| T-219 | compte neuf | tutoriel, puis zone 1 à Speed 10 : pas attrapé en courant | jamais joué |
| T-289 | Cantin, DEV publié, vrai réseau | distance pendant la course, contact à la capture, vigile qui traverse le joueur, ping noté | **jamais joué avec un vrai ping** |
| T-306 | Cantin | arrêt net et demi-tour à grande vitesse | partiel (Claude) |
| T-326 | Cantin, PC puis téléphone | **poursuite V3** : distance, retour, zigzags, arrêt net, demi-tour à 3 vitesses, 100 ms de ping, échelle, nage, manette | partiel |
| T-359 | PC | vigile plus rapide attrape (a487) | mesuré par Claude, rendu pas vu |
| T-378, T-379, T-446, T-464, T-497 | Clément | vigiles ×1,5, ronde, ragdoll et reprise par un 2e joueur, ronde sur les points posés, vêtements | partiels |
| T-457 | Clément | ragdoll seul (L-501) | après le code |
| T-482 | Clément | animation `Alert` | **pas codée** |
| T-500 | Cantin | capture seulement au contact (`ChaseContactReachDev`) | « si c'est bon : peut s'allumer en PROD » |
| T-303, T-327, T-334 | Clément | tension (chevrons), bande jaune à « RUN! », musique du vol | DEV |
| T-506 | Cantin, TEST | gel du serveur de 5 à 7 s à la tombée de la nuit (12 vigiles de nuit + rayons) | risque de sortie |

Conclusion : **la V3 n'a jamais été jouée par un humain avec un vrai ping** (T-289, T-326), et c'est la condition de la décision C2 pour l'allumer en PROD.

### 9.4 Bancs qui couvrent la poursuite (noms seulement)

D'après `bash tools/ironix/bancs/lanceur/bancs.sh planifier` (377 entrées au plan, lecture seule) : a24 (vigiles), a42, a45 (retour), a114 (objet lié), a146 (portée de capture), a157 (zone safe), a168, a173, a174 (règle de distance), a193 (retard réseau), a198 (vitesses ×2), a224 (arrivée), a249, a250, f70c3 (phase 2, coincé, chemins), a252 (ramassage de l'objet), a277 (Sprint), a416, a420 (capture vue, contact), a433, a450 (image freinée), a443 (V3, dont un cas « contact »), a487 (vigile plus rapide), a518 (échelle, ronde, ragdoll), a537 (ragdoll seul), a540 (échelle automatique). Plus d'une centaine d'autres bancs chargent `GuardService` sans le viser.

---

## 10. Ce qui ne va pas

Gravité pour le joueur : **forte** (sentiment d'injustice ou de jeu cassé), **moyenne** (gêne visible), **faible** (rare ou cosmétique). « Signalé » = vu par Cantin, Clément ou en Play ; « probable » = vu dans le code, pas confirmé en jeu.

### 10.1 Défauts de jeu

| # | Défaut | Cause dans le code | PROD / DEV | Gravité | Statut |
| --- | --- | --- | --- | --- | --- |
| D1 | **Deux poursuites différentes** : la PROD sortirait avec la loi V2 (retour doux, 14 studs, rapprochement linéaire en Speed), alors que tout le travail récent et les retours de Cantin portent sur la V3 en DEV | `Features.ChaseV3 = false` (`Features.luau:38`) et une dizaine d'interrupteurs liés (0.4) | PROD | forte | signalé (liste de lancement) |
| D2 | **PROD : le vigile dépasse à l'écran un joueur qui pile** (à partir d'environ 26 à 41 studs/s selon le ping), et un demi-tour pendant son retour rapide peut donner une capture vue à 10 à 15 studs | image freinée (a433) et capture « croisé » seulement avec la V3 (`GuardViewController.luau:367` ; `GuardService.luau:3287-3296`) | PROD | forte | signalé (T-289, T-306, L-341) |
| D3 | **Capture qui arrive après le contact vu** : le serveur décide un retard (0,34 à 0,6 s) après ; sur un arrêt net, ≈ 0,65 s ; le correctif DEV retient la marche du joueur 0,6 s au contact (sensation de « colle ») | `ClientView.Lag`, `Chase.luau:204-209` ; `ContactHold`, `Chase.luau:344-355` | les deux | moyenne | signalé (Cantin 28/11 : « court sur le joueur environ 1 seconde puis l'attrape ») |
| D4 | **Capture « dans l'air »** devant un vigile 1,5 fois plus grand : 4 studs entre centres = 1,75 à 3,75 studs de vide | `CatchDistance = 4` mesuré entre HumanoidRootPart (`Balance.luau:205`) ; échelle 1,5 (`Guards.luau:14`) | DEV (PROD si `GuardScale` s'allume sans `ChaseContactReach`) | moyenne | corrigé en DEV (`ChaseContactReachDev`), T-500 |
| D5 | **La règle « au-dessus du seuil, jamais attrapé » est muette** : le joueur ne sait pas s'il est au-dessus ; en V3, le seuil réel (≈ 1,9 × la Speed du panneau) ne correspond plus au panneau | V2 : `closingFor` (`GuardService.luau:1711-1718`) ; V3 : `GuardSpeed` vs marche (`Zones.luau:219-220`) | les deux | forte | probable (calcul 5.4) |
| D6 | **Téléphone en PROD : stick pas poussé à fond = attrapé**. La marche Roblox est proportionnelle au stick ; le vigile compte le voleur à sa WalkSpeed et le juge « qui ralentit » sous sa marche − 8 studs/s | `FullSpeedStick = false` (`Features.luau:53`) ; `_KeepUp` (`GuardService.luau:2003-2017`) | PROD | forte | probable (code) ; corrigé en DEV |
| D7 | **Zone 1** : en PROD, un joueur à Speed 0 est attrapé (seuil 10), à Speed 10 jamais ; en V3, le vigile (26,8) est plus lent que n'importe quel porteur (28,8) : **personne n'est jamais attrapé en ligne droite**. Avec une zone 1 allongée (L-543), la poursuite dure plus mais ne devient ni plus facile ni plus dure | `Zone1SpeedRequired` (`Chase.luau:125`) ; `GuardSpeed = 13.4` (`Zones.luau:98`) | les deux, différemment | moyenne | signalé en partie (L-543) |
| D8 | **Sous le seuil, PROD punit trop, V3 pas assez** : rapprochement jusqu'à 16 studs/s en PROD (capture en ~1 s près du seuil bas), seulement 2 à 9 studs/s en V3 | 5.2 et 5.3 | les deux | moyenne | probable (calcul) |
| D9 | **La nuit, aucune fuite possible** sauf la zone safe ou le mur : le vigile de nuit attrape toujours en ~1,25 s après sa ruée (PROD) | `NightGuardRequiredFactor = 2` (`Chase.luau:126`) | les deux | moyenne (voulu par Cantin, à juger) | décision du 14/11 |
| D10 | **Vigile qui bute en ronde** (DEV) : « bloqué sur sa ronde » toutes les ~10 s, sortie inondée | points de ronde trop près des meubles, agent large (`DayPatrol.luau:18-21`) | DEV | moyenne | corrigé par a529 et les points de L-493, T-464 ouvert |
| D11 | **À-coups dans les chemins** : 4 freins en 0,25 s entre les rayons (T-359), 73 → 26 studs/s contre le pilastre de `ZoneGate_3` (T-218, L-248), vigile qui percutait les lampadaires (corrigé, Sidestep) | `Humanoid:MoveTo` point par point, chemin recalculé toutes les 0,3 s, visée qui change d'un pas à l'autre | les deux | faible à moyenne | signalé |
| D12 | **Pieds qui glissent** au retour rapide (jusqu'à 3,5 × la marche en V3) | borne de lecture 3,2 (`GuardService.luau:602`) | DEV surtout | faible | probable |
| D13 | **Plusieurs poursuivants qui se superposent** : vigile de jour + de nuit + policier possibles sur le même joueur, vigiles qui se traversent entre eux, `ChaseState` n'en annonce qu'un | tables séparées (`GuardService.luau:721-725`) ; groupe Guards (`556-560`) | les deux | faible à moyenne | probable |
| D14 | **Plafond du serveur** : 6 vigiles de jour en poursuite au plus ; au-delà, **un voleur n'a pas de vigile du tout** | `spawnGuard` (`GuardService.luau:4092-4095`) | les deux | faible (6 joueurs) | probable |
| D15 | **Ragdoll et animations du joueur qui se battent** (Knockdown tire sur des Motor6D coupés) | L-501 | DEV | moyenne | corrigé en DEV (a537), T-457 |
| D16 | **Le magasin reste fermé longtemps** : le vigile rentre à 10 studs/s (jusqu'à 20 s), puis 3 s ; zone 6 : jusqu'à 825 studs à remonter | `RETURN_WALK_SPEED = 10` (`GuardService.luau:561`) ; `ReopenAfterReturn` (`Balance.luau:227`) | les deux | faible à moyenne | probable |
| D17 | **Zone safe jugée en retard** : le joueur peut se voir dedans et être attrapé | `isInSafeZone(targetRoot.Position)` (`GuardService.luau:3234`) | les deux | moyenne | probable, jamais testé |
| D18 | **Pas de signal d'alerte du vigile** au premier coup (animation `Alert` livrée, pas codée) ; le vigile sort « de nulle part » en PROD (pas de ronde) | L-526 ; `GuardDayPatrol = false` | PROD | faible (lisibilité) | signalé (L-438, L-526) |
| D19 | **Le casseur resté dehors n'est jamais poursuivi par le vigile** | `ChaseOnEmptyExit` ne vise que les intrus (`Chase.luau:371-377`) | les deux | faible | question ouverte de L-235 |
| D20 | **Le produit « Sleeping Guards 60s » est en boutique mais sans effet côté vigile** | `Config/Boosts.luau:64-78` ; aucune lecture dans GuardService | les deux (prix 79 R$, `Ready = false`) | faible tant qu'il n'est pas en vente | probable |

### 10.2 Défauts de conception et de code

- **Taille et empilement.** `GuardService.luau` fait 5 198 lignes (environ 4 000 de code), cite 35 vagues de correctifs (a70 à a537), et dépasse la limite de 200 variables locales de Luau au point que les nouvelles fonctions sont rangées en champs (`GuardService._LawSpeed`, `_KeepUp`, `_LawAim`…, `GuardService.luau:626-628`, `2002`, `3075`). `Config/Chase.luau` compte **148 réglages**, presque tous « V0 proposé, absent du doc ». L'ensemble poursuite fait environ 6 600 lignes (serveur, client, config).
- **Trois lois de vitesse vivantes en même temps** : V2 « retour doux » (vigile de magasin en PROD), V2 « ruée » (nuit, police, conducteur en PROD ; conducteur en DEV), V3 (DEV), plus la vitesse fixe du tutoriel ; et deux estimations du voleur (a193, a416) selon que les groupes de collision existent.
- **Chaque problème a été corrigé par une couche de plus**, souvent pour compenser le retard réseau ou un effet de `Humanoid:MoveTo` : plafond d'arrivée, rappel, freins, `_KeepUp`, arrêt imminent, frein à `StandOff`, annonce, croisement, visée au-delà, approche bornée, retenue au contact, image freinée, réglage, capture coincée et ses quatre conditions. Les couches interagissent (exemples : `ApproachSlowNear` annule une partie d'a224 ; la V3 désactive `Imminent`, `Brake` et `Announced` sur un voleur qui avance ; le ragdoll annule l'éjection V3). Le comportement réel n'est plus lisible depuis la config.
- **Le cœur dépend de deux constantes non vérifiées** : `BaseSeconds = 0,34` (mesuré une fois en Studio, ping ≈ 0) et `LagPingFactor = 2` (T-116 jamais joué). Si `GetNetworkPing` donne déjà l'aller-retour, tout le retard compensé est doublé.
- **Le pilotage par `Humanoid:MoveTo` est indirect** : on ne peut pas imposer une vitesse exacte ni une accélération ; le code fixe un point visé et une WalkSpeed et espère que le Humanoid suit (d'où a487 : « il arrivait à son point entre deux visées »).
- **Coûts serveur (estimation, rien de mesuré)** : à chaque image, pour chaque vigile en poursuite, une estimation avec rayon, le relevé de place, plusieurs tests de capture ; toutes les 0,05 s, deux rayons de vue ; toutes les 0,1 s, le point visé (jusqu'à 6 rayons), le contournement de poteau, la visée au-delà (jusqu'à 6 rayons) ; derrière un obstacle, un calcul de chemin toutes les 0,3 s et jusqu'à 8 × 6 rayons pour couper les coins ; la liste d'exclusion des rayons est reconstruite à chaque image (`refreshRayFilter`, `GuardService.luau:1083-1101`). Ajouter en DEV 12 vigiles de ronde permanents (rayons de flanc toutes les 0,1 s, chemins) et, la nuit, 12 vigiles de nuit : jusqu'à ~30 Humanoids simulés par le serveur. T-506 mesure un gel de 5 à 7 s à la tombée de la nuit (cause partagée avec le remplissage des rayons).
- **Les interrupteurs de la poursuite ne se rallument pas à chaud** (lus au chargement) et doivent être cohérents entre eux : la V3 sans `FullSpeedStick` pénalise le téléphone ; la V3 sans image freinée n'existe pas (couplée) ; `GuardScale` sans `ChaseContactReach` donne D4.

---

## 11. Ce que j'améliorerais

Du plus simple au plus ambitieux. Pour chaque piste : effet attendu, risque, mesure. **[À arbitrer par Cantin et Clément]** marque ce qui change une sensation, un timing ou la direction artistique.

### 11.1 Sans code, ou presque

1. **Choisir une seule poursuite pour la sortie** et jouer T-326, T-359, T-500 avec un vrai ping (deux machines, partage de connexion), puis allumer en PROD le **paquet cohérent** : `ChaseV3`, `ChaseContactReach`, `FullSpeedStick`, et décider `GuardScale`, `GuardDayPatrol`, `GuardCatchRagdoll(Only)` ensemble. Effet : la PROD profite des corrections D2, D4, D6. Risque : la V3 n'a jamais été jouée avec du ping. Mesure : distance vigile-joueur vue à la capture (avec `ChaseDebug`, `Chase.luau:556-559`), délai arrêt → capture, nombre de « captures injustes » signalées par les testeurs. **[À arbitrer par Cantin]**
2. **Jouer T-116** (ping aller ou aller-retour) et mesurer `BaseSeconds` sur un vrai serveur : tout le système de capture vue en dépend. Risque nul. Mesure : écart serveur/joueur à la capture.
3. **Allumer `FullSpeedStick` avec la poursuite** quelle qu'elle soit (D6). Effet : le téléphone joue la même poursuite que le PC. Risque : faible. Mesure : taux de capture par appareil (Analytics).
4. **Rendre le seuil lisible** : afficher au départ de la poursuite (ou sur la jauge `GuardMeter`) si le joueur est « assez rapide » pour ce vigile, et après une capture la Speed qui manque (la fiche signale le bandeau « +150K » de Steal an Egg, question 8 de sa section 17 ; le message « Caught! Recommended speed » existe déjà). Effet : D5. **[À arbitrer par Cantin et Clément]** (UI).

### 11.2 Réglages et petites règles

5. **Recaler la vitesse des vigiles de magasin en V3 sur le panneau** : soit `GuardSpeed` juste **sous** la marche avec objet au panneau (le panneau devient « la vitesse qui sauve », comme en PROD), soit franchement au-dessus avec un rapprochement proportionnel à la marche (≈ 0,45 × la marche, comme le tigre de la fiche) pour un joueur nettement sous le panneau. Effet : D5, D7, D8. Risque : change la difficulté de toutes les zones. Mesure : taux de fuite réussie par zone et par rapport Speed / panneau (télémétrie à ajouter). **[À arbitrer par Cantin]**
6. **Zone 1** : décider si un joueur neuf peut être attrapé (aujourd'hui oui en PROD à Speed 0, jamais en V3). **[À arbitrer par Cantin]**
7. **Grâce de zone safe** : ne pas attraper si la position **estimée** du joueur (déjà calculée) est dans la zone safe. Effet : D17. Risque : un joueur peut gagner ≈ `vitesse × Lag` studs (5 à 50) ; à borner. Mesure : captures à moins de X studs de la ligne.
8. **Retour du vigile plus rapide** (marche × K, ou fondu dès qu'il est hors de vue) pour rouvrir le magasin plus tôt (D16). **[À arbitrer]** (rythme).
9. **Une seule mise en scène de capture** pour tous (ragdoll ou éjection, avec ou sans « CAUGHT! »), et supprimer la retenue au contact si l'éjection suffit à cacher le retard. **[À arbitrer par Clément]**
10. **Coder `Alert`** (déjà demandé, L-526) : le vigile se tourne vers la vitrine au premier coup, siffle, puis court. Effet : la menace s'annonce, comme les « 4 signaux en 0,2 s » de la fiche. Risque : faible.

### 11.3 Refontes ciblées

11. **Supprimer les lois mortes** une fois la V3 validée : le retour doux V2, la ruée (sauf si le conducteur la garde), le plafond d'arrivée, `_KeepUp`, la règle a193, `LagContactReach`, `Announced` ; passer vigile de nuit, policier et conducteur dans la même loi avec une `base` plus rapide. Effet : moins de cas, moins de bugs croisés, `Chase.luau` divisé par 2 ou 3. Risque : régressions ; les bancs a153 à a420 vérifient des règles qui disparaîtraient. Mesure : bancs a443 et a487 gardés, nouveaux bancs de la loi unique.
12. **Piloter la vitesse directement** au lieu de `Humanoid:MoveTo` : le serveur intègre lui-même la position du vigile (vitesse de la loi × direction, rayons pour les murs) et pose sa place (par `AlignPosition`/`LinearVelocity` ou CFrame), le Humanoid ne sert plus qu'aux animations (ou un `AnimationController`). Effet : vitesse exacte, plus de « il arrive à son point et freine », plus d'élan à couper (`halt`), à-coups D11 réduits, coût moindre. Risque : il faut refaire les sauts, les pentes et le contournement ; travail de plusieurs jours. Mesure : variance de la vitesse en ligne droite, nombre de freins par seconde (T-359 en a compté 4 en 0,25 s), ms serveur par vigile au MicroProfiler.
13. **Chemins préparés** : le couloir est une rue droite et les magasins n'ont qu'un étage ; un petit graphe de points par magasin (les `GuardPatrol_01..10` de L-493 et la porte) suffit pour sortir, puis de la ligne droite dehors. `PathfindingService` en secours seulement. Effet : sortie du magasin régulière, coût stable. Risque : Clément doit tenir les points à jour à chaque refonte de magasin (L-543 arrive).

### 11.4 Le plus ambitieux

14. **Simuler le vigile aussi chez le joueur poursuivi** : la loi V3 est déjà un calcul pur (`Guard/ChaseLaw.luau`) ; le client du voleur peut faire tourner la même loi sur **sa vraie position** pour afficher le vigile sans retard, pendant que le serveur reste seul juge (capture vue, avec la tolérance actuelle). On remplace l'image freinée, la retenue au contact et une partie des corrections de retard par une prédiction. Effet : le joueur voit exactement la distance qui compte ; captures au contact. Risque : divergences quand le vigile contourne un obstacle (le client n'a pas son chemin), réconciliation visible ; à réserver à la ligne droite et à faire basculer sur la place répliquée derrière un obstacle. Mesure : écart entre l'image prédite et la place serveur relevée, captures signalées « de loin ».
15. **Réécrire GuardService en modules** : apparition et plafonds, cerveau (machine à états en table), locomotion (pilotage, chemins), perception (vue, repérage de nuit), capture (règles et mise en scène), présentation (animations, remotes). Une loi, un fichier de réglages court, une sortie de diagnostic par module. Effet : on peut raisonner sur la poursuite. Risque : gros chantier avant une sortie ; à faire après la sortie ou derrière un interrupteur `ChaseV4`. Mesure : bancs actuels rejoués, temps serveur.

---

## 12. Benchmark : comment d'autres jeux font

Je n'ai pour source que la fiche de Cantin (`docs/references/Poursuite.md`, mesures image par image de 5 vidéos de **Steal an Egg**) et une note de benchmark du 15/11 (`docs/claude/notes/2026-11-15_benchmark-jeux-roblox.md`). Je n'ai rien vérifié d'autre et je n'invente rien sur les autres jeux.

### 12.1 Steal an Egg (mesuré dans la fiche)

Poursuivants : un scorpion (désert), un tigre (jungle, plus rapide), un dinosaure (zone lointaine). Unité de la fiche : une case du damier ≈ 3,4 à 4 studs.

- **Croisière** : le poursuivant court à la vitesse du joueur, calé derrière lui à **≈ 0,5 s de course** (7 cases ≈ 24 à 28 studs à 50-59 studs/s pour le scorpion ; ≈ 78 à 91 studs pour le dino derrière un joueur bien plus rapide) : la distance grandit avec la vitesse (fiche, sections 3, 20.2).
- **Retour** : une seule loi, vitesse = vitesse du joueur + 1,55 × (écart − croisière) par seconde, sans palier, jusqu'à 3,5-3,7 × la vitesse du joueur, sans dépasser (section 6). Le dino ajoute un **bond** au départ quand il est loin (section 20.3).
- **Jamais de frein ni de recul** : un joueur qui s'arrête est attrapé 0,3 à 0,45 s plus tard ; un zigzag fait perdre de l'écart **pour de bon** (le poursuivant ne recule pas), puis capture (sections 4, 5).
- **Poursuivant plus rapide** (tigre ≈ 1,45 × le joueur) : rapprochement constant, capture 0,9 s après son départ ; ensuite un bandeau « +150K » qui serait la vitesse qui manque (section 7).
- **Capture** : au contact si le joueur est arrêté ; en courant, elle part avec le poursuivant encore à 3,4 cases (scorpion), 6-7 cases (tigre), et même 21 cases (dino, sans faute visible). **Ils ne corrigent pas le retard : ils le cachent** — le poursuivant traverse le joueur sur sa lancée, le joueur est éjecté en l'air ≈ 0,5 s puis couché ≈ 2 s, l'œuf tombe au sol (« Voler ») ou part avec le tigre (sections 8, 20.4).
- **Signaux** : prise → départ en 1,1 s, avec 4 signaux en 0,2 s (bandeau, vignette rouge, flash rouge du poursuivant, alarme) ; croisière sans événement, la menace toujours à l'écran et un motif sonore régulier ; capture : tout en 0,1 s ; zone sûre : flash plein écran orange 0,25 s après la ligne et son de réussite (sections 2, 9, 12, 13). La caméra regarde vers l'arrière pendant la fuite (question 7 de la fiche : réglée par le jeu ou par le joueur, inconnu).
- Pas filmés : obstacles, plusieurs joueurs, demi-tour vers le poursuivant (section 18).

**Ce que notre V3 en a pris** : la croisière `max(24, 0,5 s × marche)`, le retour en une loi (`ReturnGain = 1,5`, plafond 3,5 ×), pas de frein sur un joueur arrêté, l'éjection à la capture. **Ce qu'elle a fait autrement** : la capture vue au contact (plus juste qu'eux sur le papier, mais elle oblige à toute la machinerie de 7.2 à 7.4) ; l'écart perdu en virage revient en partie (la fiche notait que chez eux il ne revient pas, question 2) ; le rapprochement d'un vigile plus rapide vaut `GuardSpeed − marche` (2 studs/s au panneau), loin des ≈ 0,45 × la marche du tigre.

### 12.2 Les autres jeux du genre

- **Break and Steal an Egg** (sorti le 05/09/2026, ≈ 95 K joueurs simultanés d'après la note du 15/11, ligne 32) : « s'entraîner en vitesse, casser un œuf à la pioche, prendre l'animal, **semer les gardes** », avec battes et pièges qui font lâcher l'œuf. La note ne décrit pas la mécanique des gardes : **à étudier**, c'est le concurrent le plus direct.
- **Steal a Brainrot** et les autres « Steal a … » : la note ne décrit pas de PNJ poursuivant ; rien dans le dépôt ne le documente.
- Notions générales de conception (connaissance générale, non vérifiée ici) : la « poursuite élastique » (rubber banding) des jeux de course, qui tient l'adversaire à une distance réglée, ressemble à notre croisière ; le « télégraphe » (annoncer une menace avant qu'elle frappe) correspond aux signaux de départ de Steal an Egg.

---

## 13. Questions ouvertes

### 13.1 Pour le conseiller externe

1. Faut-il garder la capture « vue au contact » (juste, mais coûteuse et fragile au retard), ou faire comme Steal an Egg (capture serveur simple, cachée par un gros mouvement) ? Y a-t-il un entre-deux plus simple que nos 7 couches ?
2. Une prédiction du vigile côté client (piste 14) est-elle raisonnable sur Roblox avec un vigile simulé par le serveur et des obstacles ? Quels pièges ?
3. Faut-il abandonner `Humanoid:MoveTo` pour un pilotage direct (piste 12) ? Quelle méthode Roblox recommanderiez-vous pour un PNJ rapide (80 à 300 studs/s) qui doit garder une distance au stud près ?
4. Quelle loi de rapprochement pour un vigile « plus rapide » : différence fixe de vitesses, part de la marche du voleur, ou temps de capture visé ?
5. Comment rendre lisible au joueur « suis-je assez rapide ? » sans casser la surprise ?
6. Comment découper GuardService (5 198 lignes) sans casser une sortie proche ?
7. Quels chiffres suivre en production (taux de fuite par zone, distance vue à la capture, ping) et comment les mesurer côté serveur sans faire confiance au client ?

### 13.2 Pour Cantin (et Clément)

1. Quelle poursuite sort en PROD : la V2 actuelle, ou la V3 après T-326, T-359 et T-500 avec un vrai ping ? Et avec quels interrupteurs en paquet (`FullSpeedStick`, `ChaseContactReach`, `GuardScale`, `GuardDayPatrol`, `GuardCatchRagdoll(Only)`) ?
2. La vitesse du panneau doit-elle **sauver** le joueur (V2) ou seulement le rendre **difficile à attraper** (V3 : vigile 2 studs/s plus rapide au panneau) ?
3. Zone 1 : un joueur neuf peut-il se faire attraper ?
4. La nuit doit-elle rester « toujours attrapé » ?
5. L'écart perdu dans un virage doit-il revenir (V3 aujourd'hui : en partie) ou jamais (Steal an Egg) ?
6. Une seule mise en scène de capture pour le jour (ragdoll seul, déjà choisi par Clément), la nuit (arrestation) et la police ?
7. Le casseur resté dehors doit-il être poursuivi (question de L-235) ?
8. Faut-il un signal d'alerte du vigile au premier coup (`Alert`, livrée) et une ronde en PROD (L-438) ?
9. Le produit « Sleeping Guards 60s » sera-t-il vendu ? Il n'a aucun effet côté vigile aujourd'hui.
10. La caméra doit-elle regarder vers l'arrière pendant la fuite, comme dans les vidéos (question 7 de la fiche) ?
11. Quand la zone 1 s'allonge (L-543), quelle durée de poursuite vise-t-on ?

---

## 14. Résumé d'une page

**Ce qu'est la poursuite aujourd'hui.** Quand un joueur prend l'objet sorti d'un colis dans un magasin PNJ, un vigile apparaît au fond du magasin (en DEV : il y faisait déjà sa ronde), attend 1 s, puis poursuit le voleur jusqu'à sa zone safe, sans jamais abandonner autrement. Le serveur simule le vigile avec un Humanoid piloté par `MoveTo`, recalcule sa vitesse à chaque image et son cap toutes les 0,05 à 0,1 s, et prend un chemin (`PathfindingService`) derrière les obstacles. Il y a **deux poursuites** : en PROD (ce qui sortirait aujourd'hui), la loi V2 tient le vigile à 14 studs d'un voleur au-dessus de la Speed demandée de la zone et le rapproche jusqu'à 16 studs/s en dessous ; en DEV, la loi V3 (refonte du 24/11, copiée de Steal an Egg) le cale à `max(24 studs, 0,5 s de course)`, le fait revenir en une seule loi et le rend plus rapide ou plus lent que le voleur selon une vitesse fixe par zone. La capture se décide sur ce que le joueur a vu (place du vigile un retard réseau plus tôt), à 4 studs (3 en DEV) ; dehors l'objet tombe au sol (PROD : le vigile le garde ; DEV : ragdoll du voleur, le vigile rentre), dans le magasin ou à la 3e capture il revole sur son rayon. La nuit, 12 vigiles de nuit attrapent toujours. Le code fait 5 198 lignes pour le service principal, 148 réglages, 35 vagues de correctifs.

**Les 5 plus gros problèmes.**
1. **PROD et DEV ne jouent pas la même poursuite**, et la V3 (avec tous les correctifs récents) n'a jamais été jouée par un humain avec un vrai ping : si rien ne change, la PROD sort avec la V2 et ses défauts connus.
2. **Le retard réseau** (0,34 à 0,6 s) : capture qui arrive après le contact vu, vigile qui dépasse à l'écran un joueur qui pile (PROD), capture vue de loin sur un demi-tour (PROD) ; le DEV le masque par 4 artifices (image freinée, retenue de la marche au contact, croisement, approche bornée) qui reposent sur deux constantes jamais vérifiées en ligne (`BaseSeconds = 0,34`, `LagPingFactor = 2`).
3. **La règle de fuite est illisible et incohérente avec le panneau** : en V2, au-dessus du seuil, jamais attrapé ; en V3, le seuil réel est ≈ 1,9 × la Speed du panneau, un vigile au panneau n'est plus rapide que de 2 studs/s, et en zone 1 personne n'est jamais attrapé ; rien ne dit au joueur où il en est.
4. **Téléphone en PROD** : stick pas poussé à fond = traité comme « il ralentit » = attrapé (`FullSpeedStick` éteint).
5. **Une complexité qui produit les bugs** : trois lois vivantes, une couche de correctif par plainte, des couches qui s'annulent entre elles, un pilotage indirect par `Humanoid:MoveTo` qui crée des à-coups et des freins, un coût serveur non mesuré (jusqu'à ~30 Humanoids en DEV la nuit, gel de 5 à 7 s à la tombée de la nuit).

**Les 3 pistes les plus prometteuses.**
1. **Décider vite et tester pour de vrai** : jouer T-116, T-326, T-359 et T-500 sur deux machines avec du ping, puis allumer en PROD un paquet cohérent (`ChaseV3`, `ChaseContactReach`, `FullSpeedStick`, et les choix sur l'échelle, la ronde et le ragdoll), en recalant la vitesse des vigiles V3 sur le panneau et en affichant au joueur s'il est assez rapide (à arbitrer par Cantin et Clément).
2. **Une seule loi, pilotée directement** : garder la loi V3 (calcul pur, déjà testée au banc) pour tous les poursuivants, supprimer les lois V2 et leurs correctifs, et remplacer `Humanoid:MoveTo` par une intégration directe de la vitesse côté serveur, avec des chemins préparés par magasin.
3. **Afficher le vigile prédit chez le joueur poursuivi** : faire tourner la même loi pure sur la vraie position du joueur pour un affichage sans retard, le serveur restant seul juge ; cela remplace l'image freinée et la retenue au contact, et rend la capture « au contact » visible telle qu'elle est.
