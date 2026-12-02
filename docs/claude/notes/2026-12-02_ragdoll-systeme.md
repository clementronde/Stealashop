# Le système de ragdoll de Steal a Shop (état du code au 02/12/2026)

Document écrit pour une IA conseillère externe qui n'a pas accès au code. Il décrit **ce que le code fait**, cite
chaque fois le fichier et les lignes (dépôt `F:\StealAShop`, commit `fc8de442`), et sépare nettement :

- **[Code]** : lu dans le code, vérifiable ;
- **[Supposé]** : déduit du fonctionnement connu de Roblox ou du code, **non mesuré en jeu** ;
- **[Vu en Play]** : relevé noté dans la liaison (`docs/Liaison-Code-Visuel.md`) par Claude ou un humain.

But demandé à la conseillère : proposer comment rendre le ragdoll **plus performant** et **plus réaliste**, dans les
contraintes du projet (section 6).

---

## 0. Le jeu en deux lignes

Jeu Roblox « Steal a … » à 6 joueurs par serveur, avec braquage : on vole un objet dans un magasin PNJ, un vigile
(PNJ serveur) poursuit le voleur ; on peut se battre à la batte ; on défend sa propre boutique. Personnages : avatars
**R15 standard** de Roblox. Code Luau `--!strict`, serveur autoritaire. Beaucoup de joueurs visés sur **téléphone**.

---

## 1. Vue d'ensemble

### 1.1 Un seul ragdoll, trois déclencheurs, uniquement sur des joueurs

Un module commun, `src/shared/Ragdoll.luau` (92 lignes), est utilisé par trois services serveur. **Seuls des
joueurs (Player.Character) passent en ragdoll.** Aucun PNJ (vigiles, témoins, passants, défenseurs de boutique,
bot joueur) n'est jamais mis en ragdoll : au contraire, ils **désactivent** l'état `Ragdoll` de leur Humanoid
[Code] :

| Service PNJ | Lignes où l'état Ragdoll est coupé |
| --- | --- |
| GuardService (vigiles) | `src/server/Services/GuardService.luau:617-625` (liste `DISABLED_STATES`, appliquée vers 4216-4223, 4557-4567, 4691-4698) |
| BotService (bot joueur) | `src/server/Services/BotService.luau:223-231` |
| ShopDefenseService | `src/server/Services/ShopDefenseService.luau:112-120` |
| PasserbyService | `src/server/Services/PasserbyService.luau:130-138` |
| WitnessService | `src/server/Services/WitnessService.luau:289-297` |

`TrainingService` (tapis de course) se contente d'arrêter la séance si l'état du Humanoid devient Ragdoll, Physics,
PlatformStanding… (`src/server/Services/TrainingService.luau:20`, `160-166`).

| # | Situation | Service qui déclenche | Qui décide | Interrupteur PROD / DEV (`src/shared/Config/Features.luau`) | État aujourd'hui |
| --- | --- | --- | --- | --- | --- |
| A | **Coup de batte « PvP libre » dans le couloir** : n'importe qui frappe n'importe qui hors zone safe ; la cible est éjectée en ragdoll | `BatService` (`src/server/Services/BatService.luau`) | Serveur (remote `SwingBat` sans argument, le serveur choisit la cible) | `BatFreePvP` = false (l. 663) / `BatFreePvPDev` = true (l. 665) | PROD : éteint. DEV : allumé |
| B | **Capture par un vigile de magasin, de jour** : le voleur est projeté en ragdoll loin du vigile, l'objet reste au sol | `GuardService` → module d'aide `src/server/Services/Guard/CatchRagdoll.luau` | Serveur (le serveur mesure la capture) | `GuardCatchRagdoll` = false (l. 702) / `GuardCatchRagdollDev` = true (l. 704) ; variante « ragdoll seul » `GuardCatchRagdollOnly` = false (l. 709) / `…Dev` = true (l. 711) | PROD : éteint. DEV : allumé |
| C | **Intrus frappé par le propriétaire dans sa boutique** : projeté en ragdoll à travers une vitre, qui se troue (L-291) | `GlassThrowService` (`src/server/Services/GlassThrowService.luau`), appelé par `PvPService` (`src/server/Services/PvPService.luau:1671-1696`) | Serveur | `ShopGlassThrow` = false (l. 265) / `ShopGlassThrowDev` = true (l. 267) | PROD : éteint. DEV : allumé |

Règle des interrupteurs (décision C2 du 24/11) : `X` vaut pour tous les jeux, `XDev` seulement dans le jeu DEV
(`Config/ProductIds.IsDev`). En PROD, n'est allumé que ce qui a passé un test humain. Les 3 ragdolls sont donc
**éteints en PROD** aujourd'hui. Ces interrupteurs sont « à chaud » : lus au moment de l'action et rallumables sans
republier via ConfigService (`src/shared/Config/LiveFeatures.luau:37-46`). Lecture : `Guard/Switch.luau:28-30`
(`Features[name] == true or (isDev and Features[name.."Dev"] == true)`), `BatService.luau:408-414` (`freePvP`),
`GlassThrowService.luau:124-126`.

Tests humains en attente dans la liaison : T-435 (batte libre), T-446 et T-457 (capture), T-288 (vitre, « pas
joué »).

### 1.2 Ce qui n'est PAS un ragdoll (poussées « knockback » sans ragdoll)

Le jeu a aussi des poussées sans ragdoll, simulées par **le client de la victime** (il garde la propriété réseau de
son personnage), utilisées quand le ragdoll est éteint ou impossible :

| Poussée | Code | Valeurs |
| --- | --- | --- |
| Coup de batte (porteur de colis, ou repli si le ragdoll échoue) | `BatService.luau:638-651` (`knockback`) | `LinearVelocity` Vector, `MaxForce = math.huge`, 40 studs/s horizontal + 20 vers le haut, 0,15 s (`Config/Bat.luau:29-31`), retirée par `Debris` |
| Coup du vigile (capture, sans ragdoll) | `GuardService.luau:2494-2523` (`knockback`) | 40 + 25 vers le haut, 0,15 s (`GuardService.luau:538-540`) |
| Éjection « poursuite V3 » à la capture | `GuardService.luau:2529-2539` (`_EjectNow`) | `Config/Chase.luau:358-363` : 40, 22 vers le haut, 0,2 s ; sous `ChaseV3` (PROD false, l. 38) / `ChaseV3Dev` (true, l. 40) ; **coupée quand le ragdoll de capture part** (`GuardService.luau:2667-2670`) |

Le client reconnaît ces poussées au nom de l'`Attachment` posé dans son `HumanoidRootPart` (`GuardKnockback`,
`BatKnockback`) et joue les animations de Clément (`Knockback`, `Knockdown`, `GetUp`, `Stunned`).

---

## 2. Mécanique exacte

### 2.1 Le module commun `src/shared/Ragdoll.luau`

API (l. 12-15) : `Ragdoll.Apply(character, root, settings, state)`, `Ragdoll.Restore(state)`,
`Ragdoll.SetOwner(character, owner?)`. `settings = { Name, UpperAngle, Twist }`.

**Apply (l. 23-62)** [Code] :
1. Parcourt `character:GetDescendants()` ; pour chaque `Motor6D` **activé** avec `Part0` et `Part1`, **sauf ceux
   nommés `Root` et `Neck`** (l. 25 ; commentaire l. 6 : « le Neck coupé tue le Humanoid ») :
   - crée `Attachment a0` dans `Part0` avec `a0.CFrame = motor.C0` (l. 33-36) ;
   - crée `Attachment a1` dans `Part1` avec `a1.CFrame = motor.C1` (l. 37-40) ;
   - crée une `BallSocketConstraint` (l. 41-50) : `LimitsEnabled = true`, `UpperAngle = settings.UpperAngle`,
     `TwistLimitsEnabled = true`, `TwistLowerAngle = -Twist`, `TwistUpperAngle = Twist`, parentée à `Part0` ;
   - `motor.Enabled = false` (l. 51) ; le Motor6D n'est ni détruit ni modifié autrement.
   - Aucun autre réglage : pas de `MaxFrictionTorque`, pas de `Restitution`, pas de `HingeConstraint`, pas de
     `NoCollisionConstraint`, **mêmes angles pour toutes les articulations** (épaule, coude, poignet, taille,
     hanche, genou, cheville).
2. Second parcours (l. 55-61) : **toute** `BasePart` du personnage **sauf `root` (le HumanoidRootPart)** passe en
   `CanCollide = true` ; l'ancienne valeur est notée dans `state.Collide`. « Toute » veut dire aussi les poignées
   d'accessoires, l'outil tenu, l'objet porté sur la tête et la boîte d'aura (voir section 5).

Sur un R15 standard : 15 Motor6D, dont 13 remplacés (Root et Neck gardés). Le `HumanoidRootPart` reste donc soudé
rigidement au `LowerTorso` (Root), et la `Head` à l'`UpperTorso` (Neck). Le personnage devient **14 assemblages**
physiques : {HRP + LowerTorso}, {UpperTorso + Head (+ accessoires de tête, objet porté)}, et 12 membres (3 par bras,
3 par jambe) [déduit du code].

**Restore (l. 64-80)** [Code] : détruit les 3 instances de chaque articulation, remet `Motor6D.Enabled = true`
(si le moteur existe encore), rend les `CanCollide` d'origine. Rien d'autre (pas de remise des vitesses, pas de
repositionnement des membres : le Motor6D réactivé « recolle » le membre d'un coup à l'image suivante [Supposé]).

**SetOwner (l. 82-90)** [Code] : `SetNetworkOwner(owner)` sur chaque `BasePart` non ancrée du personnage, dans un
`pcall`. `nil` = le serveur simule.

### 2.2 Cas A : coup de batte libre (`BatService`)

Déclenchement [Code] : `applyHit` (`BatService.luau:781-829`). `eject = freePvP() and usage ~= "Intruder" and usage
~= "Unmask" and not isInSafeZone(cible)` (l. 787). Usages concernés : `Box` (porteur d'un objet PNJ, qui le lâche
d'abord : `CarryService.Drop`, l. 797), `Free` (mains vides), `Defend` / `Thief` (porteur d'un objet volé, qui
revole chez son propriétaire, l. 819-824). Si `knockDown` échoue, repli sur la poussée simple `knockback` (l.
798-801, 811-814).

Cibles refusées pendant un ragdoll (`busyReason`, l. 441-461) : déjà au sol ou assommée par la batte, projetée à
travers une vitre (`GlassThrowService.IsThrown`), attrapée par un vigile (`GuardService.IsStunned`), objet en route
vers la main du vigile, dans le tuto. Pas d'immunité entre deux coups en PvP libre.

`knockDown` (l. 741-778) [Code], dans cet ordre, le même fil, sans attente :
1. `fallen[player] = state` (l. 756) ; `AntiCheatService.Allow(player, Bat.RagdollTime + 0.5, …)` (l. 757).
2. `Ragdoll.Apply` avec `Name = "BatRagdoll"`, `UpperAngle = GlassThrow.RagdollUpperAngle` (50),
   `Twist = GlassThrow.RagdollTwist` (35) (l. 758-762).
3. `humanoid.PlatformStand = true` (l. 763) ; `humanoid:ChangeState(Physics)` dans un `pcall` (l. 764-766).
4. `Ragdoll.SetOwner(character, nil)` : **le serveur prend la physique du personnage** (l. 767).
5. Vitesse d'éjection `ejectVelocity` (l. 689-705), puis **la même `AssemblyLinearVelocity` posée sur chaque
   BasePart non ancrée** (l. 769-773). Aucune vitesse angulaire, aucune impulsion décalée du centre.
6. `task.delay(Bat.RagdollTime, standUp(state, true))` (l. 774-776).

Formule `ejectVelocity` [Code] (`g = Workspace.Gravity`, 196,2 par défaut, l. 674-680) :
- horizontal : `speed = Bat.RagdollBackSpeed` (20) dans le sens du coup (direction à plat du frappeur vers la
  cible, l. 788-792) ; un rayon depuis le centre du HRP, longueur `speed × air + margin` (20 × 0,45 + 2 = 11
  studs) ; s'il touche, `speed = max(distance - margin, 0) / air` (l. 694-697) ;
- vertical : `up = g × air / 2` = 196,2 × 0,45 / 2 ≈ **44,1 studs/s** (temps de vol 0,45 s pour revenir à la hauteur
  de départ) ; sommet `up² / 2g` ≈ **5,0 studs** ; un rayon vers le haut jusqu'au sommet + marge ; s'il touche un
  plafond, `up = sqrt(2 g × (plafond - marge))` (l. 698-703) ;
- distance horizontale en l'air ≈ 20 × 0,45 ≈ 9 studs, puis le corps glisse ou roule.
- `rayParams` (l. 376-396) : exclut tous les personnages de joueurs, `Workspace/ActiveGuards` (vigiles) et
  `Workspace/CarryDrops` ; `RespectCanCollide = true`.

Animations côté client pendant ce ragdoll [Code] : `BatService.stun` (l. 655-670) pose l'attribut `BatStun =
"Knockback"` sur le Player pendant `Bat.StunDuration` (2 s) et met la vitesse de marche à 0 (`StatsService`).
`BatController.onStunChanged` (`src/client/Controllers/BatController.luau:262-288`) joue alors `Knockback` puis
`Stunned` (boucle) **pendant que les Motor6D sont coupés** ; ces animations n'ont donc aucun effet visible sur le
corps pendant le ragdoll [Supposé : un Motor6D désactivé n'applique pas son `Transform`]. Pas de `GetUp`.

Relevé `standUp` (l. 708-737) [Code], à `Bat.RagdollTime` = 2 s :
1. `fallen[player] = nil` ; `Ragdoll.Restore` (Motor6D rallumés, CanCollide rendus) ; `PlatformStand` rendu.
2. Si vivant, toujours là, même personnage : rayon vers le bas depuis `root + 2` sur 30 studs ; position =
   sol + `HipHeight` + `root.Size.Y / 2` + 0,2 (l. 719-722) ; sinon la position actuelle du HRP.
3. `AntiCheatService.Allow(player, 0, …)` ; **`character:PivotTo(...)` : téléportation instantanée debout, face au
   frappeur** (`Look = -direction`) (l. 726-727) ; vitesses linéaire et angulaire du HRP mises à zéro (l. 728-729) ;
   `ChangeState(GettingUp)` (l. 730-732).
4. `Ragdoll.SetOwner(character, player)` : la physique revient au client (l. 734-736).

L'étourdissement (`BatStun`, 2 s) et le relevé (2 s) sont deux `task.delay` séparés de même durée : leur ordre
n'est pas garanti [Code].

Fin anticipée [Code] : la boucle de `BatService` (toutes les 0,1 s, `step`, l. 1059-1077) relève tout de suite
(`standUp(state, false)`, sans téléportation) si le personnage a quitté le jeu, est mort, ou a changé (l.
1067-1071) ; `PlayerRemoving` fait de même (l. 1085-1096). Entrer en zone safe pendant le vol ne change rien.

### 2.3 Cas B : capture par un vigile de magasin (`Guard/CatchRagdoll`)

Demande de Clément (L-426, 25/11) : « quand on se fait attraper par un garde, qu'on se fasse un peu ragdoll assez
loin pour qu'un autre joueur puisse récupérer l'objet ». Historique : le 10/11 (L-076), Clément avait demandé « une
vraie animation de chute faite par Clément, pas de ragdoll » (`Knockdown` puis `GetUp`) ; depuis le 28/11 (L-501),
sa réponse est « Ragdoll seul » à la capture de jour.

Déclenchement [Code] : `GuardService.catch` (`GuardService.luau:2645-2809`). `throw` vaut vrai pour un vigile de
jour (`guard.kind == "Day"`), pas conducteur, interrupteur allumé, joueur non protégé par sa cinématique
d'ouverture de colis (l. 2657-2658). La nuit, le policier et le conducteur du camion n'utilisent jamais le ragdoll
(poussée simple ou arrestation animée, l. 2814-2898). Dans une tâche à part (`task.spawn`, l. 2780-2808) :
`CarryService.Fail(player, "Caught")` (l'objet tombe au sol là où était le voleur), **puis**
`CatchRagdoll.Throw(player, guard.root.Position, AntiCheatService, "GuardKnockback")` (l. 2790). Si le ragdoll
réussit, la poussée du marqueur `Impact` de l'animation `Catch` du vigile n'a plus lieu (`guard.ejected = true`,
l. 2791-2794) ; sinon, repli sur la poussée simple. L'étourdissement `Balance.Guard.CatchStunDuration` = 2,4 s
(`src/shared/Config/Balance.luau:208`) part au même moment (l. 2804), vitesse de marche à 0 (`stun`, l. 2472-2488).

`CatchRagdoll.Throw` (`Guard/CatchRagdoll.luau:174-234`) [Code] : identique au cas A sauf :
- direction = à plat, du vigile vers le voleur (l. 185-189) ; relevé face au vigile (`Look = -direction`, l. 199) ;
- `Allow(player, c.Time + 0.5)` (l. 203) ; `Ragdoll.Apply` avec `Name = "GuardRagdoll"`, mêmes angles 50 / 35
  (l. 205-209) ; `PlatformStand = true`, `ChangeState(Physics)`, `SetOwner(nil)` (l. 210-214) ;
- vitesse `CatchRagdoll.Velocity` (l. 100-117), même formule que la batte avec `Config/Guards.CatchRagdoll`
  (`src/shared/Config/Guards.luau:46-58`) : `Speed = 30`, `AirTime = 0.6`, `WallMargin = 2` → vertical
  196,2 × 0,6 / 2 ≈ **58,9 studs/s**, sommet ≈ **8,8 studs**, ≈ 18 studs en l'air ; rayon mur de 20 studs ;
  `rayParams` (l. 79-91) exclut seulement ce personnage et `ActiveGuards` (pas les autres joueurs) ;
- même vitesse posée sur toutes les pièces (l. 216-220) ;
- **signal client** : un `Attachment` nommé `GuardKnockback` posé dans le HRP (l. 221-229), avec l'attribut
  `RagdollOnly = true` si `GuardCatchRagdollOnly` est allumé ; il est retiré au relevé, **après** la remise des
  Motor6D (l. 165-169) ;
- relevé `standUp` (l. 136-170) à `Guards.CatchRagdoll.Time` = 2 s, même procédé que la batte (rayon vers le bas
  depuis `root + 2` sur 30 studs, `PivotTo` debout, vitesses à zéro, `GettingUp`, propriété rendue au joueur) ;
  le voleur reste immobilisé 0,4 s de plus (2,4 - 2).

Côté client (`src/client/Controllers/ChaseController.luau`) [Code] : `root.ChildAdded` (l. 522-535) :
- signal avec `RagdollOnly` → `onRagdollOnly` (l. 488-511) : rien pendant le ragdoll, `GetUp` quand le signal
  disparaît (Motor6D déjà remis) ;
- sans `RagdollOnly` (PROD si on allume `GuardCatchRagdoll` sans `…Only`) → `onKnockback` (l. 449-483) : joue
  `Knockdown` (tenue au sol sur le marqueur `Land` si le vigile ramasse l'objet) puis `GetUp`, **pendant** le
  ragdoll ; en plus, `GuardService` envoie la mise en scène `CatchScene` (caméra scriptée en plan large, écran
  « CAUGHT! », `src/client/Controllers/CatchSceneController.luau:1-41`).

Fin anticipée [Code] : seulement `PlayerRemoving` (l. 236-241). **Aucune boucle** ne surveille la mort ou le
changement de personnage : tout attend le `task.delay` de 2 s.

Après la capture, le vigile laisse l'objet et rentre à son poste (`GuardReturns = true`, `Guards.luau:57` ;
`GuardService.luau:4038-4049`).

[Vu en Play] (T-446, Claude, lot 3) : « ragdoll de 23 à 27 studs dehors, relevé à 2 s ». La formule donne ≈ 18
studs en l'air : les 5 à 9 studs de plus sont du glissement ou du roulé au sol.

### 2.4 Cas C : intrus projeté à travers une vitre (`GlassThrowService`, L-291)

Demande de Clément (23/11) : « que ça l'envoie à fond à travers une vitre en mode ragdoll et que ça explose une
vitre où il est passé ». Le propriétaire frappe à la batte un intrus dans sa boutique (usage `Intruder`, qui n'est
**pas** éjecté par la batte) ; `PvPService.kickOut` → `throwThrough` → `GlassThrowService.Throw`
(`PvPService.luau:1671-1718`). Le bot défenseur ne projette pas.

`Throw` (`GlassThrowService.luau:441-522`) [Code] :
1. Refus si : interrupteur éteint, frappeur = cible, cible déjà en vol, frappeur pas propriétaire, cible hors du
   volume `Bounds` de la boutique, aucune vitre qui donne dehors (l. 448-476). La vitre est choisie par
   `Shared/ShopGlass.Choose` (rayon du coup, sinon la plus proche).
2. `AntiCheatService.Allow(target, RagdollTime + 0.5)` (l. 500).
3. **Groupes de collision** (l. 501-510, `setupGroups` l. 148-174, refait à **chaque** projection) : toutes les
   pièces du personnage passent du groupe où elles sont (normalement `Players`) au groupe `GlassThrown` ; les murs
   invisibles de cette boutique (`PlotBarrier`, `Stage_j/Barriers`) passent dans `GlassThrowBarrier` (compteur
   d'usage, l. 196-213). `GlassThrown` et `GlassThrowBarrier` **copient les règles du groupe `Default`** envers
   tous les autres groupes, et `GlassThrown` touche `GlassThrown` si `Default` touche `Default` (l. 156-167).
4. `Ragdoll.Apply` (nom `GlassThrow`, 50 / 35) si `GlassThrow.Ragdoll` (l. 234-239, l. 511) ; `PlatformStand`,
   `ChangeState(Physics)`, `SetOwner(nil)` (l. 512-516).
5. **Poussée `startPush`** (l. 262-295) : `Attachment` + `LinearVelocity` dans le HRP, `RelativeTo = World`,
   `VelocityConstraintMode = Plane`, axes = sens du vol et horizontale perpendiculaire, `PlaneVelocity =
   (70, 0)`, **`MaxForce = math.huge`** ; vitesse de départ du HRP seul = horizontale 70 + verticale `vy`, avec
   `vy = clamp((hauteur du trou - hauteur du HRP + 0,5 g t1²) / t1, 4, 30)`, `t1` = temps pour atteindre le plan
   de la vitre (au moins 0,05 s). La vitesse n'est posée que sur le HRP (les membres sont tirés par les rotules).
6. Remote `GlassThrow("Throw", …)` à tous (sons, traînée `FX_ThrownTrail`, secousse de caméra victime et
   frappeur, `src/client/Controllers/GlassThrowController.luau:297-309`).
7. `step` à **chaque Heartbeat** du serveur (connexion permanente, l. 526-531 ; `step` l. 397-421) : ouvre le trou
   quand le HRP passe le plan de la vitre (remote `Hole`, trou dessiné par chaque client avec `FragmentAsync`) ;
   arrête la poussée quand le corps est sorti de `Bounds` d'au moins `ClearMargin` (3) ou après `MaxPushTime`
   (0,9 s) ; la vitesse acquise (≈ 70 studs/s) **n'est pas freinée** ensuite ; relève à `RagdollTime` (1,4 s) ; fin
   immédiate si le HRP disparaît, la vie tombe à 0 ou le personnage change.
8. Relevé `finish` (l. 349-395) : poussée retirée, `Restore`, groupes rendus, `PlatformStand` rendu ; rayon vers
   le bas (repère de la boutique) depuis `root + 2·up` sur 30 studs ; `PivotTo` debout **face au sens du vol** ;
   vitesses à zéro ; `GettingUp` ; propriété rendue ; remote `Land` → le client de la victime joue `Knockback`
   (`GlassThrowController.luau:355-365`) ; `onDone(dehors)` : si le corps est resté dedans, `PvPService` le pose
   devant la porte.

L'étourdissement de la batte (`BatStun = "Stun"`, 2 s) est posé en même temps : `Stunned` (boucle) joue dès le
coup, pendant le ragdoll, et continue 0,6 s après le relevé, mêlé à `Knockback` (question ouverte de L-291).

### 2.5 Points communs aux trois cas (résumé)

| Sujet | A Batte | B Capture | C Vitre |
| --- | --- | --- | --- |
| Construction | Shared/Ragdoll, BallSocket 50° / ±35° | idem | idem (désactivable : `GlassThrow.Ragdoll`) |
| États Humanoid | `PlatformStand = true` + `ChangeState(Physics)` ; relevé : `PlatformStand` rendu + `ChangeState(GettingUp)` | idem | idem |
| Propriétaire réseau | serveur pendant tout le ragdoll, rendu au joueur au relevé | idem | idem |
| Impulsion | vitesse uniforme posée sur toutes les pièces, une fois | idem | `LinearVelocity` à force infinie sur le HRP pendant ≤ 0,9 s |
| Durée | 2 s | 2 s | 1,4 s |
| Relevé | `PivotTo` debout, face au frappeur | face au vigile | face au sens du vol |
| Animation au relevé | aucune (Knockback/Stunned déjà joués pendant le ragdoll) | `GetUp` (ragdoll seul) ou Knockdown/GetUp joués pendant | `Knockback` |
| Collision | groupe inchangé (`Players`), toutes pièces sauf HRP `CanCollide = true` | idem | groupe `GlassThrown` (règles de `Default`) |
| Fin anticipée | boucle 0,1 s + PlayerRemoving | PlayerRemoving seulement | Heartbeat + PlayerRemoving |
| Objet porté | lâché avant (`Drop`) | lâché avant (`Fail`), sauf ramassage par le vigile | **reste soudé sur la tête** |
| Caméra | rien de spécial | rien (ragdoll seul) ou caméra scriptée `CatchScene` | secousse courte |

Caméra [Code] : aucun code ne change la `CameraSubject` pendant un ragdoll ; la caméra par défaut suit le Humanoid
(donc le HRP, soudé au bassin). Seules exceptions : la secousse de la vitre (`GlassThrow.luau:70-76`) et la scène
`CatchScene` quand « ragdoll seul » est éteint.

Contrôles du joueur [Code] : vitesse de marche mise à 0 par l'étourdissement (`StatsService.SetSpeedModifier`). Le
client n'a de toute façon plus la propriété physique de son personnage pendant le ragdoll [Supposé : ses entrées
de déplacement sont sans effet tant que le serveur simule].

---

## 3. Toutes les valeurs de réglage

| Nom | Valeur | Fichier:ligne | Rôle |
| --- | --- | --- | --- |
| `GlassThrow.RagdollUpperAngle` | 50° | `src/shared/Config/GlassThrow.luau:29` | Angle du cône de **toutes** les rotules (3 cas) |
| `GlassThrow.RagdollTwist` | 35° | `GlassThrow.luau:30` | Torsion ± de toutes les rotules (3 cas) |
| `GlassThrow.Ragdoll` | true | `GlassThrow.luau:28` | false = corps raide pendant la projection à travers la vitre |
| `GlassThrow.Speed` | 70 studs/s | `GlassThrow.luau:16` | Vitesse horizontale imposée (LinearVelocity en plan) |
| `GlassThrow.MinLift` / `MaxLift` | 4 / 30 studs/s | `GlassThrow.luau:18-19` | Bornes de la vitesse verticale de départ |
| `GlassThrow.ClearMargin` | 3 studs | `GlassThrow.luau:22` | Poussée arrêtée quand le corps est sorti de Bounds de ceci |
| `GlassThrow.MaxPushTime` | 0,9 s | `GlassThrow.luau:23` | Durée maximale de la poussée |
| `GlassThrow.RagdollTime` | 1,4 s | `GlassThrow.luau:25` | Du coup au relevé |
| `GlassThrow.HoleDuration` | 6 s | `GlassThrow.luau:55` | Trou ouvert avant réparation |
| `GlassThrow.Shake*` | 0,35 s / 0,45 stud / 1,6° (victime) ; 0,2 / 0,22 / 0,8 (frappeur) ; 22 Hz | `GlassThrow.luau:70-76` | Secousse de caméra |
| `GlassThrow.GroupThrown` / `GroupBarrier` | `GlassThrown` / `GlassThrowBarrier` | `GlassThrow.luau:86-87` | Groupes de collision du vol |
| `GlassThrow.BarrierContainers` | `PlotBarrier`, `Barriers` | `GlassThrow.luau:83` | Murs invisibles traversés |
| `GlassThrow.LandAnimation` | `Knockback` | `GlassThrow.luau:99` | Animation au relevé |
| `Bat.RagdollBackSpeed` | 20 studs/s | `src/shared/Config/Bat.luau:40` | Vitesse horizontale d'éjection |
| `Bat.RagdollAirTime` | 0,45 s | `Bat.luau:39` | Temps en l'air visé sur sol plat (donne 44,1 studs/s vers le haut) |
| `Bat.RagdollTime` | 2 s | `Bat.luau:41` | Du coup au relevé |
| `Bat.RagdollWallMargin` | 2 studs | `Bat.luau:42` | Arrêt avant mur ou plafond (rayon) |
| `Bat.StunDuration` | 2 s | `Bat.luau:22` | Étourdissement (vitesse 0, animations Knockback/Stunned) |
| `Bat.KnockbackHorizontalSpeed` / `VerticalSpeed` / `Duration` | 40 / 20 / 0,15 s | `Bat.luau:29-31` | Poussée sans ragdoll (repli) |
| `Bat.Range` / `Cooldown` | 7 studs / 0,8 s | `Bat.luau:20-21` | Portée et recharge du coup |
| `Guards.CatchRagdoll.Speed` | 30 studs/s | `src/shared/Config/Guards.luau:50` | Vitesse horizontale à la capture |
| `Guards.CatchRagdoll.AirTime` | 0,6 s | `Guards.luau:51` | Temps en l'air (58,9 studs/s vers le haut) |
| `Guards.CatchRagdoll.Time` | 2 s | `Guards.luau:53` | Du coup au relevé |
| `Guards.CatchRagdoll.WallMargin` | 2 studs | `Guards.luau:54` | Arrêt avant mur ou plafond |
| `Guards.CatchRagdoll.GuardReturns` | true | `Guards.luau:57` | Le vigile rentre après la capture |
| `Balance.Guard.CatchStunDuration` | 2,4 s | `src/shared/Config/Balance.luau:208` | Étourdissement après capture |
| `KNOCKBACK_SPEED` / `KNOCKBACK_UP` / `KNOCKBACK_DURATION` | 40 / 25 / 0,15 s | `src/server/Services/GuardService.luau:538-540` | Poussée du vigile sans ragdoll |
| `Chase.V3.Eject` | 40 / 22 / 0,2 s | `src/shared/Config/Chase.luau:358-363` | Éjection de la poursuite V3 (sans ragdoll) |
| `LAND_LIFT` | 0,2 stud | `BatService.luau:267`, `CatchRagdoll.luau:45`, `GlassThrowService.luau:69` | Hauteur au-dessus du sol au relevé |
| `LAND_RAY_DOWN` | 30 studs | `BatService.luau:268`, `CatchRagdoll.luau:46` (vitre : 30 en dur, l. 371) | Recherche du sol au relevé |
| `DEFAULT_GRAVITY` | 196,2 | `BatService.luau:270`, `CatchRagdoll.luau:44` | Si `Workspace.Gravity` illisible |
| `AntiCheat.AllowSettle` | 1,5 s | `src/shared/Config/AntiCheat.luau:78` | Marge ajoutée à chaque `Allow` |
| `AntiCheat.CheckInterval` | 0,25 s | `AntiCheat.luau:16` | Rythme du contrôle de déplacement serveur |

Noms posés (contrat entre serveur et client) : `BatRagdoll`, `GuardRagdoll`, `GlassThrow` (instances du ragdoll),
`GuardKnockback` (signal, attribut `RagdollOnly`), `BatKnockback`, attribut Player `BatStun`
(`"Knockback"`/`"Stun"`), attribut Player `GuardStunned`.

Animations (contrat `src/shared/Contract/Animations.luau:82-89`, toutes de Clément, priorité Action) : `Stunned`
(boucle), `Knockback` (marqueur `Land`), `Knockdown` (marqueur `Land`), `GetUp`, `Arrested` (marqueur `Grab`).

---

## 4. Réseau et performance

### 4.1 Ce qui part sur le réseau pour un ragdoll [Code, comptage]

À la mise en ragdoll (tout est créé côté serveur, donc répliqué à tous les clients) :
- 13 `BallSocketConstraint` + 26 `Attachment` = **39 instances créées**, puis détruites au relevé ;
- 13 changements `Motor6D.Enabled` (aller et retour) ;
- `CanCollide` de chaque BasePart du personnage hors HRP (≈ 14 pièces du corps + accessoires + outil + aura +
  objet porté), aller et retour ;
- `PlatformStand`, propriétaire réseau de chaque pièce (aller et retour) ;
- vitre : + 1 `Attachment` + 1 `LinearVelocity`, `CollisionGroup` de chaque pièce du personnage et des murs de la
  boutique (aller et retour), 4 remotes `GlassThrow` à tous (`Throw`, `Hole`, `Land`, `Repair`) ;
- capture : + 1 `Attachment` signal.

Pendant le ragdoll [Supposé] : le personnage, coupé en **14 assemblages**, est simulé par le serveur, et chaque
assemblage est répliqué séparément vers les 6 clients (au lieu d'un seul assemblage, le HRP, en marche normale).
La fréquence exacte de la réplication physique de Roblox n'a pas été mesurée ici. La victime voit son propre corps
avec le retard du réseau (ping + tampon d'interpolation), comme un objet distant.

### 4.2 Boucles et calculs [Code]

| Boucle | Où | Coût |
| --- | --- | --- |
| Heartbeat permanent du serveur | `GlassThrowService.luau:527-531` | `table.clone(throws)` + `step` par projection, chaque image, même sans projection (table vide) |
| Boucle 0,1 s | `BatService.luau:1059-1077` (dans `Start`, l. 1102-1108) | Parcourt `fallen` (et d'autres tables de la batte) |
| `task.delay` | `CatchRagdoll.luau:230-232`, `BatService.luau:774-776` | Une par ragdoll |
| `GetDescendants` | `Ragdoll.Apply` ×2, `SetOwner` ×1 au départ et ×1 au relevé, boucle des vitesses ×1, vitre : groupes ×1 et murs de la boutique | ≈ 5 à 7 parcours du personnage par ragdoll (quelques centaines d'instances) |
| Rayons | 2 au départ (mur, plafond), 1 au relevé ; la batte reconstruit `RaycastParams` (liste de tous les personnages) à chaque appel | Négligeable |
| `setupGroups` | `GlassThrowService.luau:148-174`, **à chaque projection** | Appelle `CollisionGroupSetCollidable` pour chaque groupe déclaré (une dizaine) [Supposé : modifier la table des groupes en cours de partie peut coûter plus qu'un simple changement de propriété ; non mesuré] |

### 4.3 Coût estimé

[Supposé, non mesuré] Par ragdoll : 14 assemblages et 13 rotules à limites simulés par le serveur pendant 1,4 à
2 s. Pire cas réaliste avec 6 joueurs (PvP libre, tout le monde au sol) : 84 assemblages côté serveur, plus la
réplication de 84 assemblages vers 6 clients. Côté téléphone, la physique du ragdoll n'est **pas** simulée
localement (le serveur la possède) : le coût client est l'interpolation et le rendu, plus les animations
`Knockback` / `Stunned` / `Knockdown` qui tournent pour rien sur des Motor6D coupés. Aucun profilage (MicroProfiler)
n'a été fait sur le ragdoll.

### 4.4 Risques réseau identifiés

1. **Physique côté serveur pour le personnage du joueur** : retard visible pour la victime (son corps et sa caméra
   suivent l'image reçue du serveur) ; deux transferts de propriété par ragdoll (joueur → serveur au départ,
   serveur → joueur au relevé) [Supposé : risque de saut ou de recul de position au moment du transfert, surtout
   avec du ping].
2. **Départ** : la vitesse d'éjection est posée sur le serveur dans la même image que `SetNetworkOwner(nil)`
   [Supposé : les derniers paquets de position du client, déjà en route, peuvent arriver après et donner un
   à-coup au départ].
3. **Relevé par téléportation** : `PivotTo` debout puis rendu de la propriété ; aucun fondu, aucune animation de
   transition sauf `GetUp` dans le cas « ragdoll seul ».
4. **État du Humanoid** : `ChangeState(Physics)` et `ChangeState(GettingUp)` sont appelés sur le serveur, alors
   que l'état du Humanoid d'un joueur est normalement piloté par son client [Supposé : ces deux appels n'atteignent
   peut-être pas la machine d'états du client ; seul `PlatformStand`, une propriété répliquée, l'atteint sûrement].
5. **Anti-triche** : chaque ragdoll ouvre une fenêtre `Allow` (durée + 0,5 s + 1,5 s de marge) pendant laquelle les
   déplacements de ce joueur ne sont pas contrôlés.

---

## 5. Limites et bugs connus ou probables

Chaque point : ce que le code montre, puis la conséquence. « Probable » = non vérifié en jeu.

1. **Axes des rotules probablement faux (réalisme)**. Les Attachments reprennent `C0` et `C1` des Motor6D
   (`Ragdoll.luau:35`, `39`). Sur un R15 standard, ces CFrames n'ont en général **pas de rotation** [Supposé, à
   vérifier dans Studio]. Or une `BallSocketConstraint` mesure son cône et sa torsion autour de l'**axe X** des
   Attachments, qui est alors l'axe gauche-droite du corps et non l'axe du membre. Conséquences probables : le cône
   de 50° est centré sur la mauvaise direction, la « torsion » de ±35° tourne autour de l'axe de pliage (genou,
   coude), genoux et coudes peuvent plier à l'envers ou de côté.
2. **Mêmes limites pour toutes les articulations, aucune charnière** (`Ragdoll.luau:45-49`) : un genou, un coude,
   une cheville, la taille et une épaule ont tous 50° / ±35°. Pas de `HingeConstraint`, pas de friction
   (`MaxFrictionTorque` laissé à 0) : membres « en spaghetti » qui oscillent jusqu'à l'arrêt.
3. **Corps posé sur une boîte invisible (bug probable)**. `Ragdoll.Apply` met `CanCollide = true` sur **toutes** les
   BaseParts sauf le HRP (`Ragdoll.luau:55-61`). Cela inclut la pièce d'aura `CosmeticAura` : une boîte invisible
   de **3,5 × 5,5 × 3,5 studs**, sans collision d'habitude, soudée au HRP (`src/server/Services/CosmeticService.luau:130-131`,
   `653-672`, parentée au personnage l. 756). Chez un joueur qui porte une aura, le corps couché reposerait sur
   cette boîte (bassin à environ 1,75 stud du sol, membres dans le vide). Même effet, en plus petit, pour les
   poignées d'accessoires (chapeaux, cheveux), l'outil tenu et l'objet porté sur la tête (sans collision et sans
   masse d'habitude : `src/server/Services/CarryService.luau:477-498`), y compris les gros objets.
4. **Objet porté gardé pendant la projection à travers la vitre** : l'intrus garde sur la tête ce qu'il porte d'une
   autre boutique (`BatService.luau:57` ; usage `Intruder`, l. 817-820) ; pendant le vol, cet objet devient
   collidable (point 3) et peut accrocher le cadre de la vitre.
5. **Le HRP reste soudé au bassin, et sa collision n'est pas touchée** (`Ragdoll.luau:25`, `56`). [Supposé] Si
   le HRP du rig a `CanCollide = true`, sa boîte 2 × 2 × 1 rigide au bassin touche le sol et gêne la pose couchée.
6. **Auto-collision des membres dans le cas vitre (probable)**. Batte et capture laissent le personnage dans le
   groupe `Players`, qui ne se touche pas lui-même (`src/server/Services/PlayerCollisionService.luau:39-41`) : les
   membres d'un même corps ne se heurtent pas. Mais la vitre passe tout le corps dans `GlassThrown`, qui touche
   `GlassThrown` comme `Default` touche `Default` (`GlassThrowService.luau:165-166`) : les membres qui se
   chevauchent aux épaules et aux hanches se heurtent, sans `NoCollisionConstraint` → tremblements ou membres
   éjectés [Supposé].
7. **Collision avec les autres joueurs pendant la vitre** : `GlassThrown` copie `Default`, qui touche `Players`
   (`GlassThrowService.luau:156-164`). Le corps projeté heurte et pousse les autres joueurs, ce que
   `PlayerCollisionService` interdit exprès (anti-« fling », `PlayerCollisionService.luau:2-4`).
8. **Poussée à force infinie** (`GlassThrowService.luau:290`) sur le HRP pendant jusqu'à 0,9 s : si le corps
   bute sur un présentoir avant la vitre, la contrainte pousse sans limite contre l'obstacle → membres projetés,
   pénétrations, instabilité [Supposé]. Après la poussée, les ≈ 70 studs/s ne sont pas freinés jusqu'au relevé.
   Dans ce cas, seul le HRP reçoit la vitesse : les membres sont tirés par le bassin (corps « traîné » plus que
   « projeté »).
9. **Aucune rotation au départ** : la même vitesse linéaire est posée sur toutes les pièces (`BatService.luau:769-773`,
   `CatchRagdoll.luau:216-220`), sans vitesse angulaire ni impulsion décalée : le corps part en translation, raide,
   puis s'affaisse ; il ne bascule pas sous le coup.
10. **Contrôle des murs grossier** : un seul rayon horizontal depuis le centre du HRP et un seul vertical
    (`BatService.luau:694-703`, `CatchRagdoll.luau:106-115`). La trajectoire réelle est une parabole et le corps
    fait environ 2 studs de large : un auvent, une enseigne ou un coin de mur à mi-hauteur ne sont pas vus. Pente,
    marche, bord du vide : rien de prévu. Le rayon de la capture n'exclut pas les autres joueurs
    (`CatchRagdoll.luau:79-91`).
11. **Glissement** [Vu en Play] : capture calculée à ≈ 18 studs, vue à 23-27 studs (T-446). Aucune friction ni
    amortissement réglés sur les pièces du corps ; le relevé arrive à heure fixe, que le corps soit arrêté ou non.
12. **Relevé brusque** : téléportation debout (`PivotTo`, `BatService.luau:727`, `CatchRagdoll.luau:155`,
    `GlassThrowService.luau:377`), rotation imposée (face au frappeur, au vigile, ou au sens du vol), Motor6D
    rallumés d'un coup (`Ragdoll.luau:70`). Seul le cas « capture, ragdoll seul » enchaîne `GetUp` ; la batte
    n'a aucune animation de relevé ; la vitre joue `Knockback` (une chute) au moment où l'on se relève.
13. **Animations jouées pendant que les Motor6D sont coupés** : `Knockback` puis `Stunned` (batte,
    `BatController.luau:281-288`), `Stunned` (vitre), `Knockdown` puis `GetUp` (capture sans « ragdoll seul »,
    `ChaseController.luau:449-483`). Elles ne servent à rien pendant le ragdoll et, au relevé, le corps saute
    directement dans la pose où elles en sont (L-501 : « les deux se gênent : ça bugge », Cantin).
14. **Deux minuteurs indépendants** : relevé et fin d'étourdissement sont deux `task.delay` séparés (batte : 2 s et
    2 s ; capture : 2 s et 2,4 s ; vitre : 1,4 s et 2 s). Ordre non garanti à durée égale.
15. **Capture : pas de fin anticipée sur mort ou réapparition** : `CatchRagdoll` ne surveille que `PlayerRemoving`
    (l. 236-241). Si le joueur meurt ou réapparaît, `down[player]` reste vrai jusqu'au `task.delay` de 2 s (un
    nouveau ragdoll de capture est refusé pendant ce temps, `CatchRagdoll.luau:176`).
16. **Sol introuvable au relevé** (rien sous le corps à moins de 30 studs) : relevé sur place, en l'air
    (`BatService.luau:722`, `CatchRagdoll.luau:150`). Corps sous une table : le rayon part de `root + 2` ; si un
    dessus de meuble est dans ces 2 studs, le joueur est posé dessus [Supposé].
17. **Tous les Motor6D du personnage sont pris**, pas seulement ceux du corps (`Ragdoll.luau:24-27`) : un outil
    ou un objet porté qui contiendrait un Motor6D serait aussi « ragdollé » [Supposé : pas vérifié si `TOOL_Batte`
    ou les objets en ont].
18. **Neck gardé rigide** à cause de la mort du Humanoid quand le cou est coupé (`Ragdoll.luau:6`, `25`). Les vigiles
    utilisent `humanoid.RequiresNeck = false` (`GuardService.luau:930`), pas les joueurs. La tête ne bouge donc
    jamais par rapport au torse.
19. **Zone safe** : aucun des trois cas n'interrompt le ragdoll si le corps entre en zone safe ; la règle est
    seulement vérifiée au moment du coup (`BatService.luau:787`).

---

## 6. Questions ouvertes pour l'IA conseillère, et contraintes à respecter

### 6.1 Contraintes du projet (à ne pas casser)

- **Serveur autoritaire** : le client demande, le serveur décide (qui est touché, direction, force, durée,
  argent). Aucune valeur sensible ne vient du client. Les remotes sont listés et validés
  (`src/shared/Net/Definitions.luau`). Une proposition où le client simule son propre ragdoll est possible, mais
  doit dire comment le serveur garde la main (portée, anti-triche `AntiCheatService.Allow`/`Verify`, position au
  relevé).
- **Luau `--!strict`**, code dans `src/` seulement (synchronisé vers Studio), réglages dans `src/shared/Config`.
- **Interrupteurs** : toute nouveauté derrière `Config/Features`, en paire `X` (PROD) / `XDev` (DEV). Règle C2 :
  en PROD, seul ce qui a passé un test humain est allumé ; le reste doit pouvoir se rallumer **sans republier**
  (interrupteur « à chaud », lu au moment de l'action, `Config/LiveFeatures.Hot`).
- **Animations** : toutes faites par Clément, rig **R15 standard** ; le code les charge **par nom** (jamais d'ID)
  et accroche sons et effets aux **marqueurs** (`Land`, `Impact`…) ; le code ne retouche jamais une animation.
  Une nouvelle animation (par exemple un relevé depuis le dos et depuis le ventre) = une demande à Clément dans la
  liaison, avec nom, boucle, priorité et marqueurs.
- **Aucun script dans les modèles** (personnages, objets, UI) : tout le code vit dans les services et contrôleurs.
- **6 joueurs par serveur**, beaucoup sur **téléphone** (budget CPU, mémoire et réseau serré).
- Les joueurs **se traversent** entre eux (groupe `Players`, `PlayerCollisionService`) pour bloquer le « fling »
  par un tricheur ; une solution ne doit pas rouvrir ce trou.
- Le relevé doit rester compatible avec l'anti-triche (fenêtre `Allow`), le portage d'objet (`CarryService`), et
  les règles « on ne frappe pas quelqu'un au sol » (`BatService.busyReason`).

### 6.2 Questions

1. **Propriété réseau** : vaut-il mieux laisser la victime simuler son ragdoll (client propriétaire, impulsion
   donnée par le serveur ou répliquée, contrôle de cohérence au relevé), ou garder le serveur ? Quel compromis
   entre retard vu par la victime, à-coups au transfert de propriété et risque de triche ?
2. **Construction des rotules** : comment orienter les Attachments (axe X le long du membre, axe Y = axe de
   pliage) et quelles limites par articulation pour un R15 (cou, taille, épaule, coude, poignet, hanche, genou,
   cheville) ? Charnières (`HingeConstraint`) pour genoux et coudes ? `MaxFrictionTorque` ou amortissement ?
   Faut-il prévoir le rig à l'avance (Attachments et contraintes posés dès l'apparition, désactivés, puis activés)
   pour éviter de créer 39 instances répliquées à chaque coup ?
3. **Collisions** : quelles pièces doivent toucher le monde (corps seulement ? HRP coupé ?), comment exclure
   aura, accessoires, outil et objet porté, et comment empêcher l'auto-collision sans `NoCollisionConstraint` par
   paire (ou avec) ? Comment éviter que le corps projeté à travers la vitre heurte les autres joueurs ?
4. **Impulsion réaliste** : impulsion appliquée au torse au point d'impact (`ApplyImpulseAtPosition`), vitesse
   angulaire, répartition par membre ? Comment garder une distance prévisible (exigence de jeu : assez loin pour
   qu'un autre joueur reprenne l'objet, jamais à travers un mur) ?
5. **Murs, plafonds, vide** : meilleure méthode que deux rayons (`Shapecast`/`Blockcast` le long de la parabole,
   échantillons) sans coût notable ?
6. **Relevé** : comment passer du ragdoll à l'animation sans téléportation visible (aligner le HRP sur le bassin,
   choisir `GetUp` sur le dos ou sur le ventre selon l'orientation, attendre que le corps soit arrêté, fondu entre
   la pose physique et la première image de l'animation) ? Quelles animations demander à Clément ?
7. **Animations pendant le ragdoll** : faut-il couper `Knockback`, `Stunned` et `Knockdown` dès qu'un ragdoll part
   (batte, vitre), comme pour « ragdoll seul » à la capture ?
8. **Unifier les trois cas** : un seul service de ragdoll (état, minuteur, fin anticipée sur mort, réapparition,
   départ, téléportation par un autre service) au lieu de trois copies de `standUp` ?
9. **Poussée de la vitre** : remplacer la `LinearVelocity` à force infinie par une impulsion unique, ou une force
   bornée ? Comment garantir le passage par le trou de la vitre sans pousser contre un présentoir ?
10. **Coût** : ordre de grandeur réel (serveur, réseau, téléphone) d'un ragdoll R15 de 14 assemblages pendant
    2 s, avec 6 joueurs ; ce qui vaut la peine d'être mesuré (MicroProfiler, statistiques réseau) avant de
    changer quoi que ce soit.
11. **Cou** : `RequiresNeck = false` sur les joueurs le temps du ragdoll, pour libérer la tête, est-il sûr (mort,
    réapparition, autres scripts Roblox) ?
12. **Repli sans physique** : pour les téléphones faibles, une variante où la victime voit une animation de chute
    de Clément pendant que les autres voient le ragdoll a-t-elle un sens ?

---

## 7. Fichiers à lire pour vérifier

- `src/shared/Ragdoll.luau` (tout)
- `src/server/Services/Guard/CatchRagdoll.luau` (tout)
- `src/server/Services/GlassThrowService.luau` (tout) ; `src/shared/Config/GlassThrow.luau`
- `src/server/Services/BatService.luau:115-135`, `264-270`, `376-414`, `441-461`, `638-829`, `1059-1108` ;
  `src/shared/Config/Bat.luau`
- `src/server/Services/GuardService.luau:538-543`, `617-625`, `2472-2572`, `2645-2809`, `4038-4049` ;
  `src/shared/Config/Guards.luau:46-58`
- `src/client/Controllers/ChaseController.luau:14-18`, `449-535` ; `src/client/Controllers/BatController.luau:262-288` ;
  `src/client/Controllers/GlassThrowController.luau:297-365`
- `src/shared/Config/Features.luau:38-40`, `163`, `261-267`, `659-711` ; `src/shared/Config/LiveFeatures.luau:31-50`
- `src/server/Services/PlayerCollisionService.luau:1-60` ; `src/server/Services/CosmeticService.luau:130-131`,
  `653-672`, `756` ; `src/server/Services/CarryService.luau:477-498`, `777-787`, `856`
- Liaison `docs/Liaison-Code-Visuel.md` : L-076 (l. 492), L-291 (l. 592), L-426 (l. 721), L-485 (l. 780), L-501
  (l. 796) ; tests T-288 (l. 209), T-435 (l. 353), T-446 (l. 364), T-457 (l. 375), T-497 (l. 415).
- Référence de ressenti visée (jeu « Steal an Egg ») : `docs/references/Poursuite.md:271`, `501`, `558` (« en
  l'air 0,45 à 0,5 s, puis couché », relevé 2 à 2,5 s après le coup).
