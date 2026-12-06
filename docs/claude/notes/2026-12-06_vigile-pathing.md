# Les déplacements des vigiles de « Steal a Shop » : le code au 06/12/2026

Fiche pour une IA extérieure qui doit proposer une meilleure navigation des vigiles. Elle ne voit pas le code : tout ce qui suit a été **lu dans le code** de la branche `main` (commit `5fb5328c`), sauf ce qui est marqué **[supposé]** (déduction non vérifiée en jeu) ou **[proposition]**. Les chemins partent de `src/`. Les numéros de ligne sont approximatifs (`GuardService.luau` fait 6 018 lignes).

Demande de Cantin (chef du projet), 06/12 : « revoit le pathing des vigiles en disant le code actuel pour l'autre IA ».

Ce qui n'est pas le déplacement (le jeu, le magasin, la détection, la jauge « ? », la capture, les plafonds, les contraintes générales) est décrit dans la fiche de la veille, `docs/claude/notes/2026-12-05_vigile-fonctionnement.md`. Elle n'est pas répétée ici. Depuis cette fiche, quatre choses sont arrivées dans `main` : la lampe torche en main (`GuardFlashlight`), la poursuite à chaque prise d'objet (`ChaseOnTake`), l'inspection du dernier endroit aperçu (`GuardInspect`) et la ronde fluide (`GuardPatrolSmooth`). Elles sont décrites ici.

---

## 0. L'essentiel en 12 lignes

1. Tous les vigiles sont des `Humanoid` R15 pilotés par `Humanoid:MoveTo(point)`, physique possédée par le serveur (`SetNetworkOwner(nil)`).
2. Une seule boucle : `RunService.Heartbeat` → `update(guard)` pour chaque vigile (jour, nuit, conducteur, policier).
3. Règle de base partout : **tout droit si quelques rayons passent**, sinon **PathfindingService**, et en attendant le chemin, souvent tout droit quand même.
4. Un objet `Path` par vigile, créé à l'apparition, agent à la taille du vigile (rayon 2 à 2,5, hauteur ≥ 5), saut permis, escalade interdite, points tous les 4 studs, présentoirs `Promo_*` interdits.
5. Le chemin est calculé dans une tâche à part (`ComputeAsync`), un seul calcul à la fois par vigile, résultat jeté si l'état a changé.
6. Pilotage (choix du point à donner à `MoveTo`) : toutes les 0,1 s ; en poursuite toutes les 0,05 s. Vitesse de poursuite : recalculée à chaque image.
7. Recalcul du chemin : toutes les 1 s (ronde, retour de nuit, inspection), toutes les 0,3 s au plus (poursuite cachée, retour de jour, objet au sol).
8. Aucun usage de `Path.Blocked`, ni de `MoveToFinished`, ni de `PathfindingLink`. Aucune téléportation de déblocage.
9. En poursuite, la ligne de vue (2 rayons vers le joueur) décide de tout : en vue, droit sur un point visé ; caché, chemin vers la position du joueur. Le vigile sait toujours où est le joueur.
10. Vitesses : marche 10 studs/s (ronde, retour) ; poursuite de 20 à plusieurs centaines de studs/s, posée par une loi (`ChaseLaw`) à partir de la marche du voleur.
11. Déblocage : seulement « pas bougé d'1 stud en 2 s » hors poursuite (point suivant, porte, ou disparition en fondu). **En poursuite, rien** : un vigile coincé le reste.
12. Presque tout le comportement fin (ronde fluide, inspection, poursuite V3, traversée du rideau…) est allumé en DEV et **éteint en PROD**.

---

## 1. Vue d'ensemble

### 1.1 Les quatre genres de poursuivants

Tous passent par le même code (`GuardService.luau`, type `Guard`, champ `kind`).

| Genre | `kind` | Qui le crée | Où il bouge | Combien |
| --- | --- | --- | --- | --- |
| **Vigile de jour** (magasin PNJ) | `Day` | `spawnGuard` (l. 4346) ; vigile de ronde posé par `_DayPatrolTick` (l. 4551) | dans son magasin (ronde), puis dans le couloir (poursuite) | 1 de ronde par magasin (12) en DEV ; en PROD, sorti du `GuardSpawn` à la prise d'un objet ; au plus 3 en poursuite par magasin, 6 sur le serveur |
| **Vigile de nuit** | `Night` | `StartNightPatrol` (l. 5458), lancé par `NightCycleService` | dans le couloir, entre des points tagués `NightPatrol` | 2 par zone (12), seulement la nuit (2 min) |
| **Conducteur du camion** | `Driver` | `StartDriverChase` (l. 5361), appelé par `TruckEventService` | du camion vers le porteur du colis du camion | 1 par porteur |
| **Policier** | `Driver` avec `Label` | `StartDriverChase`, appelé par `WitnessService` (témoin qui appelle la police) | vers le joueur qui a frappé la vitrine | 1 par joueur fautif |
| **Vigile du tuto** | `Day` | c'est le vigile de jour normal du magasin de la zone du tuto | comme le jour | — |

Le **vigile du tuto** n'est pas un genre à part. `TutorialService` remplace la fonction `GuardService.GetSpeedOverride` : pour un joueur en tuto, dans la zone du tuto, elle rend `Tutorial.GuardSpeed` = 12 (× 2 = 24 studs/s réels). Effet sur le déplacement : ce vigile ne suit pas la loi de poursuite (`followsDistanceRule` faux), il court à vitesse fixe et **vise un point d'interception** devant le joueur (voir 3.2). La lampe l'ignore (`Alert.IgnoreTutorial = true`).

### 1.2 Les états

`type GuardState` (l. 389) : `Patrol`, `Wait`, `Chase`, `Catch`, `Tired`, `Return`, `Follow`, `Fade`. Il n'y a pas d'état « inspection » ni « alerte » à part : l'inspection et la jauge vivent **dans** l'état `Patrol`.

| État | Ce que fait le corps | Fonction de pas |
| --- | --- | --- |
| `Patrol` | ronde à 10 studs/s ; sous-phases d'inspection `Go` / `Look` (DEV) | `patrolStep` (l. 3722), `_InspectStep` (l. 5751) |
| `Wait` | arrêté, WalkSpeed 0, 1 s (jour) ou 0,5 s (nuit, conducteur) | dans `update` (l. 4172) |
| `Chase` | poursuite | `chaseStep` (l. 3409) |
| `Catch` | animation de capture, petit rattrapage du joueur qui glisse | dans `update` (l. 4200) |
| `Tired` | arrêté, animation essoufflée 1,5 à 4 s | dans `update` |
| `Return` | marche à 10 studs/s vers la réserve, la porte, ou (nuit) le point de ronde le plus proche | `dayReturnStep` (l. 4056), `nightReturnStep` (l. 3919) |
| `Follow` | court vers un objet tombé au sol et l'attend à 3 studs | `followStep` (l. 3648) |
| `Fade` | disparaît en fondu 0,6 s sur place | `fadeStep` |

### 1.3 Transitions

```
Vigile de jour, DEV (ronde allumée) :
  [posé au GuardSpawn] → Patrol ──(jauge pleine, porteur vu, prise d'objet)──→ Wait 1 s → Chase
  Patrol ↺ inspection (Go → Look → Patrol) quand un joueur aperçu est perdu derrière un rayon
  Chase ──capture──→ Catch ──→ Return (ou Follow si l'objet est au sol et lié)
  Chase ──zone safe / plus d'objet / joueur parti──→ Tired → Return
  Return ──arrivé au GuardSpawn──→ Patrol (_ResumePatrol)   (sinon Fade)
  Return / Tired ──un objet lié est repris, ou SingleChaser──→ Wait → Chase (demi-tour)
  Chase ──objet tombé (coup de batte)──→ Follow ──objet repris──→ Wait → Chase

Vigile de jour, PROD : pas de Patrol. Il apparaît au GuardSpawn en Wait à la prise, puis comme au-dessus ;
  arrivé à la réserve : Fade.

Vigile de nuit : Patrol (aller-retour) ──repère──→ Wait 0,5 s → Chase → Catch / Tired → Return
  (vers le point de ronde le plus proche) → Patrol. Il ne disparaît qu'à l'aube.

Conducteur, policier : Wait 0,5 s → Chase → Catch ou abandon → Fade sur place
  (le policier passe d'abord par Tired).
```

Déclencheurs de départ en poursuite (vigile de jour) : `onCarryStarted` (prise d'un objet sur le rayon), `ChaseIntruder` (jauge « ? » pleine, fin du chrono pour un intrus), objet lié repris, `ChaseOnTake` (DEV : toute prise, vue ou pas, après une grâce de 1,5 s). Détail des règles : fiche du 05/12, sections 4 et 5.

---

## 2. Les briques communes du déplacement

### 2.1 Le corps et la physique

- Modèle cloné, scripts retirés, pièces désancrées, groupe de collision `Guards` (qui ne se heurte pas lui-même : deux vigiles se traversent).
- `root:SetNetworkOwner(nil)` à l'apparition (l. 4402, 4751, 4882) : **le serveur simule le corps**.
- États du Humanoid coupés (`DISABLED_STATES`, l. 645) : nage, escalade, assis, chute, ragdoll, relevé, PlatformStanding.
- `Humanoid.AutoRotate` n'est pas touché (vrai par défaut) : le vigile **se tourne vers sa marche**. Pendant certaines pauses, le code écrit directement `root.CFrame` pour le tourner (voir 2.7).
- Taille (DEV, `GuardScale`) : `Model:ScaleTo(1.5)` (`Config/Guards.Scale.Size`). Vigiles de nuit aussi (`Scale.Night = true`). Conducteur et policier : taille du modèle.
- Joueurs : avec `Chase.ClientView.Enabled = true` (Config, donc aussi en PROD), les vigiles **traversent les joueurs** (groupe « Guards » sans collision avec « Players », `Guard/ClientView.Active`). Les témoins ne heurtent pas non plus les vigiles (`Npc/NpcAvoid`, groupe `Witness.Avoid.Group`).
- Rideau et porte des magasins : voir 2.8.

### 2.2 L'agent du PathfindingService

`agentFor(model)` (l. 1184), appelé une fois à l'apparition :

```lua
AgentRadius = math.max(2, ceil10(math.max(size.X, size.Z) / 2)),  -- boîte du modèle, accessoires compris
AgentHeight = math.max(5, ceil10(size.Y)),
AgentCanJump = true,
AgentCanClimb = false,
WaypointSpacing = 4,
Costs = { GuardAvoid = math.huge }  -- si Chase.PathAvoid.Enabled (vrai, Config)
```

- Avec `GuardScale` (DEV), le rayon est plafonné à `Guards.Scale.AgentRadiusMax` = 2,5 (`Guard/Scale.Agent`) : la boîte, bras compris, rendait les allées trop étroites. La hauteur, elle, suit l'échelle (≈ 7,5 studs à 1,5 × un R15 de 5) **[supposé : dépend du modèle]**.
- `PathfindingService:CreatePath(agent)` est appelé **une fois par vigile** (l. 4444, 4792, 4928). Le même `Path` sert pour tout le reste de sa vie.
- **Coûts** (`Guard/PathAvoid.luau`, `Config/Chase.PathAvoid`, `Enabled = true`, donc aussi en PROD) : au démarrage, chaque pièce d'un magasin PNJ dont le nom (ou celui d'un parent) commence par `Promo_` reçoit un `PathfindingModifier` (Label `GuardAvoid`), plus un volume invisible de son empreinte, du bas jusqu'à 4 studs au-dessus (`Headroom`), dans `Workspace/PathAvoidVolumes`. Coût `math.huge` : le chemin n'y passe jamais. Aucun autre coût, aucune autre étiquette.
- Pas de `PathfindingLink`, pas de `PathfindingModifier` ailleurs dans le projet.

### 2.3 Le calcul de chemin

`computePath(guard, goal)` (l. 1305) :

```lua
guard.computing = true
guard.pathGoal = goal
local token = guard.pathToken
local start = guard.root.Position
task.spawn(function()
    pcall(function() guard.path:ComputeAsync(start, goal) end)
    guard.computing = false
    if not guard.alive or guard.pathToken ~= token then return end   -- périmé : jeté
    if succès then
        guard.waypoints = guard.path:GetWaypoints()
        guard.waypointIndex = firstWaypoint(waypoints, guard.root.Position)
        guard.pathFailures = 0
    else
        guard.waypoints = nil
        guard.pathFailures += 1
    end
end)
```

- `pathToken` augmente à chaque changement d'état (`setState`, l. 1486), de point de ronde, de but de retour, et au début/fin d'une inspection. Un calcul en cours n'est **pas annulé** : il finit, puis son résultat est jeté.
- `firstWaypoint` (l. 1281) : le vigile a avancé pendant le calcul ; il reprend au point du début du chemin le plus proche de lui, ou au suivant s'il l'a déjà dépassé (jamais le point 1, qui est le départ).
- `pathFailures` ne sert qu'au retour de jour (bascule vers la porte). En ronde et en poursuite, un échec n'a **aucune conséquence** à part « pas de chemin ».

### 2.4 Suivre un chemin

`followPath(guard, goal, lookahead?)` (l. 1383) :

```lua
if guard.waypoints == nil then
    moveTo(guard, goal)          -- pas de chemin : TOUT DROIT vers le but
    return
end
-- saute les points à moins de 2 studs (WAYPOINT_REACHED), à plat
-- lookahead : vise le plus loin des 7 points suivants joignable tout droit (farthestReachable)
-- au bout du chemin : moveTo(goal)
-- point de saut : humanoid.Jump = true (avec garde-fous, plus bas)
moveTo(guard, waypoint.Position)
```

- **Lookahead** (`farthestReachable`, l. 1335) : seulement en poursuite derrière un obstacle, et en ronde fluide (DEV). Il teste jusqu'à `Chase.PathLookahead` − 1 = 7 points suivants. Pour chacun : rayon au centre, rayon aux genoux, deux rayons de flanc à 0,75 × le rayon d'agent (et deux de plus aux genoux si `PathAvoid` est allumé), plus un test de zone safe tous les 4 studs. Il s'arrête au premier point de saut ou au premier point plus haut/bas que les pieds de 1,5 stud. Coût : jusqu'à 7 × 6 rayons par pas de pilotage.
- **Sauts** : `AgentCanJump = true`. Au point de saut, en poursuite (`Chase.PathJumpLead` = 0,3 s, plafonné à `PathJumpLeadMax` = 1,5 stud), il saute quand l'obstacle aux genoux est à moins de `WalkSpeed × 0,3` (max 1,5) + 1 stud devant. `PathAvoid.BeforeJump` règle `JumpHeight` à la marche à monter + 2 studs (`JumpMargin`), au moins 3 (`JumpMin`), au plus le saut du rig ; et refuse tout saut à moins de 3 studs (`JumpNear`) d'un présentoir `Promo_`.
- Retour de jour : sa propre boucle (`walkHome`, l. 3969), sans lookahead, et **sans chemin il s'arrête** (il ne fonce pas dans le mur).

### 2.5 `moveTo` et `stop`

`moveTo(guard, position)` (l. 1264) :
1. `NpcAvoid.GuardAim` (Config `Witness.Avoid.Enabled = true`, aussi en PROD) : en `Patrol`, `Return` et `Follow` seulement (jamais en poursuite), si un PNJ (témoin, autre vigile) vient en face à moins de 8 studs (`Detect`) et à moins de 3 studs (`Gap`) de sa ligne, il vise un point 3 studs devant lui décalé sur **sa droite** ; l'écart finit quand l'autre est 1,5 stud derrière.
2. Si le point est en zone safe (tag `SafeZone`, `Shared/SafeZone.Contains`) : `stop` au lieu d'avancer. Le vigile ne met jamais le pied en zone safe.
3. Sinon `humanoid:MoveTo(position)`.

`stop(guard)` (l. 1258) = `humanoid:MoveTo(guard.root.Position)` : il vise sa propre place. Sur un vigile rapide, il glisse encore sur son élan puis revient au point **[supposé, confirmé par un commentaire du code, l. 4122 : « il glissait encore de 4 à 5 studs sur son élan, puis revenait au point du MoveTo »]**. Deux endroits coupent l'élan à la main (`AssemblyLinearVelocity` mise à zéro à l'horizontale) : la cinématique d'ouverture (l. 4124) et `Guard/ClientView` (arrêt avant la capture).

`Humanoid.MoveTo` abandonne seul au bout de 8 s : le code redonne le même point au moins toutes les 2 s en poursuite en vue (`AIM_REFRESH`) ; ailleurs, il redonne le point à chaque pas de pilotage.

### 2.6 Vitesses (WalkSpeed)

Toute écriture passe par `setWalkSpeed` (l. 1465), qui recale aussi la vitesse de lecture de `Walk`/`Run`/`Sprint` (avec `GuardGaitThrottle` en DEV : seulement si l'écart dépasse 5 %).

| Situation | WalkSpeed | Source |
| --- | --- | --- |
| Ronde de jour | 10 | `Guards.DayPatrol.Speed` |
| Ronde de nuit, retour de nuit | 10 | `Night.PatrolSpeed` |
| Retour de jour | 10 | `RETURN_WALK_SPEED` (constante, l. 593) |
| Inspection | 10 (celle de la ronde) | — |
| `Wait` d'un vigile de ronde réveillé | 0 | `_WakePatroller` |
| Poursuite, vigile de magasin, DEV (V3) | loi `ChaseLaw` à chaque image (voir 3.3) | `_LawSpeed` (l. 2178) |
| Poursuite, vigile de magasin, PROD (V2) | « retour doux » à chaque image | `springSpeed`, `approachCap` (l. 2009, 2067) |
| Poursuite, tuto | fixe : 12 × 2 = 24 | `Tutorial.GuardSpeed` |
| Poursuite, vigile de nuit | V3 : marche du voleur + 8 ; V2 : ruée puis marche + rapprochement | `closingSpeed`, `Night.ChaseSpeed` (80 × 2) en repli |
| Conducteur | ruée, puis marche du voleur × (1 + 0,04/s), au plus × 2 | `Chase.DriverGrowthPerSecond`, `DriverMaxFactor` |
| Policier | V3 comme la nuit ; sinon fixe : `Zones[z].GuardSpeed` × 1 | `WitnessService.policeSpeed`, `Witness.Police.SpeedFactor` |
| `Follow` | `guard.speed` = `Zones[z].GuardSpeed` (ou la vitesse du tuto) | `chaseSpeed` (l. 4266) |
| `Catch` (rattrapage) | 16 × 2 = 32 pendant 0,4 s au plus | `Chase.ClientView.SettleSpeed`, `SettleSeconds` |

Échelle : toutes les vitesses de poursuite sont « réelles » = × 2 (`Balance.Stats.RealSpeedScale`). La marche d'un joueur va de 32 (début) à 140 studs/s (plafond `MaxWalkSpeed` 70 × 2). Un porteur d'objet PNJ marche à 0,9 × (`Balance.Carry.NPCBoxSpeedMultiplier`). `Zones[z].GuardSpeed` = 0,9 × marche conseillée + 1, × 2 (zone 1 : 13,4 × 2) ; `Zones[z].PanelCarrySpeed` = marche au panneau × 0,9 × 2 (`Config/Zones.luau`, l. 211 à 231). En DEV, la table d'économie (`Config/Economy`) remplace les `SpeedRequired` ; les nombres exacts par zone ne sont donc pas recopiés ici.

**Ordre de grandeur important** : en poursuite V3, le plafond est `max(base, 3,5 × marche du voleur)` (`ReturnSurplusFactor` 2,5). Un voleur à 140 studs/s peut donc avoir un vigile à plusieurs centaines de studs/s pendant un rattrapage **[supposé : plafond théorique, pas mesuré]**. Le code mentionne des vigiles mesurés à 114 studs/s (commentaire de `farthestReachable`, l. 1330).

### 2.7 Rotation

- En marche : `AutoRotate` du Humanoid (il fait face à sa direction).
- Ronde d'avant (PROD si la ronde était allumée ; DEV sans `GuardPatrolSmooth`) : à la pause, un `MoveTo` d'un petit pas de 0,6 stud vers la vitrine (`DayPatrol.LookPoint`, `LookStep`) pour qu'`AutoRotate` le tourne. Pivot brusque (jusqu'à 165° d'un coup, selon l'en-tête de `PatrolSmooth`).
- Ronde fluide (DEV) : `root.CFrame` réécrit à chaque image, au plus 240°/s (`PatrolSmooth.TurnSpeed`), vers la vitrine, puis, les 0,7 dernières secondes de la pause (`ResumeTurn`), vers le point suivant.
- Inspection, phase `Look` (DEV) : `root.CFrame = CFrame.new(pos) * CFrame.Angles(0, yaw, 0)` à chaque image ; `yaw` oscille de ± 50° autour de la direction du coin (`Inspect.SweepAngle`), une oscillation complète en 3 s (`LookTime`). Bruit de la vitrine : tourné droit vers elle 1,5 s.
- **Lien avec la détection** : le cône de la lampe suit le `LookVector` du `HumanoidRootPart` (`DayAlert.InCone(guard.root.CFrame.LookVector, …)`). Toute rotation du corps fait donc tourner la détection. L'origine est la lentille de la lampe en main si elle existe (`DayAlert.Eye`, Attachment du faisceau, DEV), sinon la racine.

### 2.8 Portes, vitrines, rideaux

- Le **rideau** (`Shutter`) et la **porte** (`Door`) sont des pièces solides de la map. La **vitrine** (`Window`) est solide tant qu'elle n'est pas cassée ; cassée, le passage s'ouvre.
- `GuardThroughShutter` (DEV, `Guard/ShutterPass.luau`) : les pièces de `Shutter` et `Door` passent dans le groupe `GuardShutter`, qui ne heurte pas `Guards`. **Seule la collision change** : les rayons de vue et le PathfindingService voient toujours le rideau baissé comme un mur (en-tête du module : « PathfindingService le contourne toujours »). Revu toutes les 2 s.
- Le rideau « local » du voleur (fermé pour lui seul) n'existe que chez son client : il ne gêne pas les vigiles du serveur.
- Retour de jour : `Balance.Guard.ReturnEnd = "Reserve"`. Il vise son `GuardSpawn` à travers le magasin. Si le chemin échoue (rideau baissé, vitrine reconstruite) ou s'il est bloqué 2 s, il bascule vers un point devant la porte (`doorSpots`, l. 2425) : centre de `Door` (sinon de `Window`) + (2 studs + rayon d'agent) vers la rue, posé au sol par un rayon vers le bas de 20 studs. Arrivé à 1,5 stud : fondu.
- Le rideau attend qu'aucun vigile ne soit dans `Bounds` avant de tomber (sauf le vigile de ronde, attribut `GuardPatrol`).

### 2.9 Fréquences des boucles

| Quoi | Cadence | Où |
| --- | --- | --- |
| `step` → `update` de chaque vigile | chaque `Heartbeat` (≈ 60 Hz) | l. 4241, 5996 |
| Filtre des rayons (`refreshRayFilter` : liste des personnages + dossier des vigiles) | chaque image, s'il y a au moins un vigile | l. 1216 |
| `_DayPatrolTick` (pose d'un vigile de ronde manquant) | toutes les 2 s | `DayPatrol.CheckInterval` |
| Jauge et détection du vigile de jour (`_AlertTick`) | toutes les 0,1 s, en ronde | `Alert.ScanInterval` |
| Repérage du vigile de nuit (`scan`) | toutes les 0,1 s, en ronde et en retour | `STEER_INTERVAL` |
| Pilotage ronde, retour, Follow, inspection | 0,1 s | `STEER_INTERVAL` (l. 574) |
| Pilotage poursuite (ligne de vue) | 0,05 s | `CHASE_STEER_INTERVAL` (l. 576) |
| Nouveau point visé en vue | 0,1 s (ou tout de suite s'il est atteint) | `CHASE_REAIM_INTERVAL` |
| Vitesse de poursuite (loi), tests de capture | chaque image | `chaseStep` (avant le test de cadence) |
| Rotation de pause (ronde fluide), balayage d'inspection | chaque image | `patrolStep`, `_InspectStep` |
| Passage rideau/porte (`ShutterPass.Sync`) | 2 s | `Guard/ShutterPass` |

Chaque `update` est dans un `pcall` : une erreur fait disparaître le vigile (`despawn(guard, "erreur")`).

---

## 3. Chaque déplacement en détail

### 3.1 La ronde de jour (DEV ; éteinte en PROD)

**Pose** : `_DayPatrolTick` (l. 4551), toutes les 2 s, pour chaque magasin tagué `NPCStore` avec un `GuardSpawn` et **aucun** vigile de jour en jeu (sauf en fondu) : `spawnGuard(nil, store, …)` le pose sur le `GuardSpawn`, puis `_ResumePatrol` (l. 4010) calcule ses points et lance `startPatrol`.

**Points** (`DayPatrol.Points`, `Guard/DayPatrol.luau`) : calculés **une fois** par vigile.
- Points posés par Clément (`GuardPatrol_01` à `_20`, Attachment ou pièce) s'ils existent, dans l'ordre des numéros. Aucun n'est posé aujourd'hui **[supposé : le code a un repli complet, et la fiche du 05/12 parle des 10 points calculés]**.
- Sinon : le `GuardSpawn`, puis un point devant chaque `ShelfSlot_01` à `_10` : 3,5 studs (`ShelfOffset`) vers le centre de `Bounds`, à 2 studs (`BoundsInset`) des bords de `Bounds`, au moins `max(3, 3 × échelle + 1)` studs l'un de l'autre (4,5 + 1 = 5,5 à l'échelle 1,5).
- Point dans un meuble (test `GetPartBoundsInBox` d'un pavé de 2 × 0,75 × rayon d'agent de côté, de 1 stud au-dessus des pieds à la hauteur du centre du vigile) : essais à 8 directions (0, ±45, ±90, ±135, 180°) et 4 distances (3,5 + 0 à 3 × 1,5 studs) ; sinon le point est sauté.
- Tous à la hauteur des pieds au `GuardSpawn` (un magasin = un étage).
- Ordre : par angle autour du centre de `Bounds`, en partant du `GuardSpawn`. Puis **en boucle** (1, 2, …, n, 1, …).

**Un pas de ronde** (`patrolStep`, l. 3722), à chaque image :
1. Une image de plus de 0,5 s (gel du serveur) ne compte pas comme « sans progrès ».
2. Si une inspection est en cours (`_InspectStep` rend vrai) : la ronde attend.
3. En pause : attendre ; ronde fluide : pivoter (2.7). Fin de pause : point suivant.
4. **Arrivée** : à moins de 3 × échelle studs (4,5 à 1,5) du point, à plat ; ou bloqué près du point (à moins de 4,5 + rayon d'agent).
   - Ronde fluide : il passe 2 points sur 3 sans s'arrêter (`PauseEvery = 3`), vise le suivant tout de suite.
   - Sinon : `stop`, pause tirée entre 1,5 et 3 s, `Walk` coupée.
5. **Bloqué** (pas bougé d'1 stud en 2 s, `RETURN_STUCK_TIME`) : le point est déclaré injoignable (une ligne dans la sortie) et **retiré de la ronde** s'il en reste plus de 2 ; point suivant.
6. Pilotage toutes les 0,1 s :
   - **tout droit** si 6 rayons passent : centre et genoux (1,5 stud au-dessus des pieds), et deux flancs à 0,75 × rayon d'agent, au centre et aux genoux ;
   - sinon **chemin** : ronde d'avant, recalculé toutes les **1 s** (`RETURN_PATH_INTERVAL`) même si le chemin en cours est bon, et, en attendant un chemin, `followPath` sans chemin = **tout droit vers le point** (le « crochet » décrit dans l'en-tête de `PatrolSmooth`) ; ronde fluide : un seul chemin par tronçon (refait seulement s'il n'y en a plus), le `MoveTo` en cours gardé pendant le calcul, suivi avec lookahead.

### 3.2 L'inspection (DEV, `GuardInspect`, avec `GuardAlert` et `StoreStealth`)

Module `Guard/Inspect.luau` (machine à états pure), pilotage dans `_InspectObserve` (l. 5689) et `_InspectStep` (l. 5751). Valeurs `Config/Guards.Inspect`.

- **Déclenchement** (à chaque scan de 0,1 s) : un joueur encore dans le magasin, vu avec une jauge d'au moins 0,3 (`MinFill`, soit 0,6 s de vue) mais pas pleine, puis plus vu. Sa dernière position vue devient le « coin ». Une seule chance par aperçu. Pas de nouvelle inspection pendant 8 s après la fin de la précédente (`Rest`).
- **Destination** : sur la ligne vigile → coin, 3 studs avant le coin (`StandOff`), à la hauteur des pieds du premier point de ronde. Elle est donc sur une ligne que le vigile voyait (accessible en principe).
- **Phase Go** : marche à 10 studs/s. Tout droit si centre et genoux passent (**pas de rayons de flanc ici**), sinon chemin recalculé toutes les 1 s, `followPath` sans lookahead (donc tout droit en attendant le chemin). Fin : arrivé à 1,5 stud (`ArriveDistance`), ou bloqué 2 s, ou 8 s écoulées (`MaxGoTime`) → il regarde d'où il est.
- **Phase Look** : arrêté, balayage ± 50° pendant 3 s, puis la ronde reprend **où elle en était** (même point visé).
- **Bruit de la vitrine** : quand l'attribut `Broken` de la `Window` passe à vrai, il s'arrête et se tourne vers elle 1,5 s (`NoiseLookTime`), sans marcher.
- Hors ronde (poursuite, retour, capture), tout est oublié (`_InspectReset`).

### 3.3 La poursuite (tous les genres)

#### Départ
- `startChase` (l. 2316) : état `Chase`, pilotage et chemin tout de suite, choix de la règle de vitesse (V3 « Law », V2 « Rush » puis « Hold », ou vitesse fixe), `Run` (ou `Sprint` au-dessus de 1,3 × sa course normale, `Guard/Gait`).
- Avant : `Wait` de 1 s (`Chase.StartDelay`, vigile de magasin) ou 0,5 s (`REACTION_DELAY`, nuit, conducteur, policier). Pendant la cinématique d'ouverture d'un colis (`RevealProtected`), le vigile est **figé** (élan coupé), puis repart 1 s après (`WaitAfterReveal`).

#### Un pas de poursuite (`chaseStep`, l. 3409)
À chaque image, dans cet ordre :
1. Tests d'abandon (voir « Fin » plus bas).
2. Tests de capture (fiche du 05/12, section 6). Avec `ClientView`, si une capture est « imminente » ou si le vigile est à 3 studs (2 avec `ChaseContactReach`) de là où le joueur se verra, il **s'arrête net** (`stop`, élan coupé) : pas de pilotage ce pas-là.
3. Vitesse (`distanceRuleStep`) : à chaque image.
4. Toutes les 0,05 s seulement : pilotage.
   - Vitesse du voleur lissée (`sampleVelocity`, moyenne exponentielle sur 0,3 s, bornée à sa `WalkSpeed`). En V3 (et pendant la ruée V2), elle est **mise à zéro** pour la visée : le vigile vise le voleur, pas un point devant lui.
   - **Ligne de vue** : `canSee` (l. 1246) = 2 rayons, racine → racine et genou → genou, qui ignorent tous les personnages, les vigiles, les pièces sans collision. Les deux doivent passer.
   - En vue → `chaseInSight`. Caché → `chaseBehindObstacle`.

#### En vue (`chaseInSight`, l. 3227)
- Le chemin en cours est **jeté** (`guard.waypoints = nil`) et `lastSeen` = position du joueur.
- Nouveau point visé toutes les 0,1 s (ou dès qu'il atteint le précédent à 2 studs) :
  1. `interceptPoint` (l. 3150) : point où, en ligne droite à sa `WalkSpeed`, il retrouverait le joueur qui garde sa vitesse lissée ; au plus 1,5 s devant (`INTERCEPT_MAX_TIME`) ; jamais en zone safe ; doit être visible du joueur et du vigile (centre et genoux), sinon la moitié du temps, puis le joueur lui-même. Avec la vitesse à zéro (V3), c'est la **position estimée** du joueur (`estimatedPosition` : position reçue + vitesse × retard réseau, voir `Guard/ClientView.Estimate`).
  2. V3, voleur qui avance : `_LawAim` (l. 3201) vise **au-delà** du voleur, sur la droite vigile → voleur, de 0,5 s × la part de sa vitesse qui l'éloigne (`Chase.V3.AimLeadSeconds`), sinon la moitié, le quart, puis le voleur. Raison (commentaire) : sans cela, le Humanoid « arrivait » au point entre deux visées, freinait et repartait, et n'allait jamais plus vite que le voleur.
  3. `Sidestep.Aim` (`Guard/Sidestep.luau`, `Chase.Sidestep.Enabled = true`) : rayons parallèles à sa ligne tous les 0,5 stud sur ses flancs (jusqu'à 0,75 × rayon d'agent), au centre et aux genoux ; s'ils touchent une pièce **fine** (≤ 3 studs en X et en Z), il vise d'abord un point 1,5 stud après elle, décalé de 0,5 à 4 studs vers le côté libre. Les obstacles larges (rayons de magasin, murs) **ne sont pas** contournés ici.
  4. `ClientView.StandOff` (voleur à l'arrêt) : il vise 3 studs avant lui.
- `MoveTo` redonné seulement si le point a bougé d'au moins 1 stud (`AIM_MIN_CHANGE`), ou toutes les 2 s.

#### Caché (`chaseBehindObstacle`, l. 3268)
- But = `interceptPoint` sans contrôle de visibilité depuis le vigile (en V3 : la position estimée du joueur).
- Nouveau calcul de chemin si : pas de chemin, ou bout du chemin atteint, ou le but a bougé de plus de 4 studs (`PATH_GOAL_DRIFT`) depuis le dernier calcul ; **au plus toutes les 0,3 s** (`Balance.Guard.PathRecomputeInterval`), un seul à la fois.
- En attendant le premier chemin : il court vers `lastSeen` si la ligne (rayon du centre seul) est libre ; sinon `followPath(goal)` **sans chemin = tout droit vers le joueur, à travers l'obstacle**.
- Avec un chemin : suivi avec lookahead (jusqu'à 7 points).

```lua
-- chaseBehindObstacle (l. 3279-3288), résumé
if guard.waypoints == nil and lastSeen then
    if loin de lastSeen et clearLine(from, lastSeen) then moveTo(guard, lastSeen) return end
    guard.lastSeen = nil
end
followPath(guard, goal, true)   -- sans chemin : moveTo(goal), droit dans le mur
```

#### La prédiction
- **V3 (DEV)** : aucune interception. Il vise le joueur (position estimée par le retard réseau), plus 0,5 s de sa fuite dans l'axe. Il reste derrière et « coupe les virages » parce qu'il vise un point sur la droite vigile → voleur.
- **V2 (PROD)** : pendant la ruée, le voleur lui-même ; ensuite (« Hold »), le point d'interception sur la vitesse lissée.
- **Tuto, conducteur sans règle** : point d'interception.
- **Hors de vue** : la position (estimée) actuelle du joueur. Le vigile **sait toujours** où est le joueur : il n'y a ni perte de vue, ni recherche.

#### La vitesse en poursuite V3 (`ChaseV3`, DEV)
Loi pure (`Guard/ChaseLaw.Speed`), appelée par `_LawSpeed` (l. 2178) à chaque image :
- D = max(24 studs, 0,5 s × marche du voleur) (`V3.HoldDistance`, `HoldSeconds`) ;
- retour = marche + 1,5 × (écart − D) (`ReturnGain`), surplus effacé si le voleur revient vers lui ;
- plancher = sa base s'il fuit ; au moins la marche du voleur s'il ne fuit plus (fuite = part de sa vitesse qui l'éloigne, de 0 sous 0,5 × marche à 1 au-dessus de 0,9 × marche) ;
- plafond = max(base, 3,5 × marche) ;
- base du vigile de magasin (`V3.PanelBase = true`) = `Zones[z].PanelCarrySpeed`, la marche d'un porteur exactement au panneau. Vigile de nuit et policier : marche du voleur + `closingSpeed` (8 studs/s réels à facteur 2).
- **Rampe** (`ChaseRamp`, DEV, zones 3 et 6) : sous le panneau, une fois la croisière stable, rapprochement supplémentaire de `15 × (1 − r)` studs/s monté en 1 s ; en zone 6, il vise un écart de `3,8 − 120 × (1 − r)` studs au bord de la zone safe (`Guard/ChaseRamp.luau`).
- **CloseFactor** (`ChaseCloseFactor`, DEV) : sous le panneau, la part au-dessus de la marche du voleur est × 2.
- **Approche** (`ChaseLaw.Approach`) : en arrivant sur un voleur qui fuit, au plus « vitesse de fuite + écart ÷ retard réseau », pour ne pas le dépasser avant que le serveur décide la capture.
- Jamais moins de `Chase.HoldMinSpeed` = 24.

En PROD (V2) : ruée puis poursuite à distance, « retour doux » (`springSpeed`, au plus 1,5 × la marche près, 2,5 × de loin au-delà de 40 studs), plafond de freinage d'arrivée (`approachCap`, qui mesure la distance **le long du chemin** quand il y en a un, `ApproachAlongPath`), `_KeepUp`. Détail : en-tête de `Config/Chase`.

#### Sprint, SingleChaser, PvPChaseFeel
- **Sprint** (`Chase.Sprint.Enabled = true`, Config) : seulement l'animation. `Sprint` au lieu de `Run` au-dessus de 1,3 × `guard.speed`, retour à `Run` sous 1,15 ×. Ne change pas le déplacement.
- **SingleChaser** (DEV, `_SingleChaser`, l. 5392) : un seul vigile de jour par magasin poursuit. S'il est sorti (Wait, Chase, Catch, Follow), personne d'autre ne part. S'il rentre (Tired, Return), il fait **demi-tour** (`retarget` : Wait 1 s, puis poursuite neuve). Conséquence pour la navigation : le même corps enchaîne retour → poursuite où qu'il soit.
- **PvPChaseFeel** (DEV) : ne crée **aucun** vigile. Il annonce au voleur d'une boutique de joueur un poursuivant « de ressenti » (UI, musique) via `SetFeelChaser`. Aucun déplacement de vigile.

#### Coincé en poursuite
- `StuckCatch` (`Chase.StuckCatch = true`, Config ; `stuckCatchable`, l. 3302) : ce n'est **pas un déblocage du vigile**. C'est une règle de **capture** : si le voleur n'a pas bougé d'1 stud en 0,3 s, que le vigile non plus (ou a avancé de moins de 25 % de ce que sa vitesse permettait), qu'ils sont à portée (4 studs), au même étage (3 studs), et que seul un panneau mince (≤ 0,75 stud) dont le nom commence par `Shelf` les sépare, le voleur est attrapé. Pas pour les vigiles de nuit.
- Aucun test « vigile bloqué » ne change sa route en poursuite. Aucun chemin alternatif, aucun recul, aucune téléportation.

#### Fin de poursuite
`chaseStep` appelle `giveUp` (l. 2554) si : plus de cible ou de personnage ; cible déjà attrapée par un autre (`OneCatchAtATime`) ; nuit : cible sortie du couloir (passée derrière le **mur de nuit**, règle `NightCycleService.InCorridor`) ou ignorée (bouclier débutant) ; conducteur : cible qui ne porte plus le colis du camion ; policier : délai écoulé ; intrus sans objet : 10 s (`IntruderChaseTime`) ; porteur qui ne porte plus rien ; **cible en zone safe** ; **vigile poussé en zone safe**. Jamais pour une durée ou une distance (« poursuite sans fin », Cantin 11/11).

Le **mur de nuit** (tag `NightWall`) est une pièce solide : les vigiles ne le traversent pas (commentaire l. 591) et le chemin le contourne ou échoue **[supposé : rien dans GuardService ne le traite à part]**.

### 3.4 Le retour

**Vigile de jour** (`startReturn`, `beginDayReturn`, `dayReturnStep`, `walkHome`) :
- `Tired` (1,5 à 4 s), puis marche à 10 studs/s.
- But : son `GuardSpawn` (« Reserve »), ou la porte (2.8) si le chemin échoue ou s'il reste bloqué 2 s.
- Toutes les 0,1 s : tout droit si `seesGoal` (centre, genoux, deux flancs à rayon d'agent − 0,5) ; sinon chemin recalculé **toutes les 0,3 s tant qu'il ne voit pas son but, même si le chemin est bon** ; sans chemin, il s'arrête et attend (il ne fonce pas dans le mur).
- Arrivé à 3 studs du `GuardSpawn` : ronde reprise (DEV) ou fondu (PROD). À 1,5 stud du point de porte : fondu.
- Sorties de secours, toutes en **fondu sur place** (0,6 s) : retour de plus de 20 s (`RETURN_MAX_DURATION`), 3 s sans chemin ni ligne de vue (`RETURN_NO_PATH_TIMEOUT`), bloqué devant la porte.

**Vigile de nuit** (`nightReturnStep`, l. 3919) : vers le point de ronde le plus proche (à plat), à 10 studs/s. Chemin recalculé toutes les 1 s ; sans chemin, `followPath` = tout droit. Pas de test de ligne droite préalable. Bloqué 2 s ou plus de 20 s : reprend la ronde d'où il est.

**Conducteur** : aucun retour, fondu sur place. **Policier** : `Tired`, puis fondu.

### 3.5 La ronde de nuit

`StartNightPatrol` (l. 5458) : points tagués `NightPatrol` (attribut `Zone`), triés par nom. Deux vigiles par zone : le 1er au 1er point, le 2e au milieu de la liste. Posés un par image (le serveur gelait à 12 d'un coup).

`patrolStep` (même fonction que le jour, sans les ajouts de jour) : **aller-retour** (1 → n → 1), pause de 2 s à chaque point (`Night.PatrolPause`), arrivée à 3 studs, tout droit si centre et genoux passent (pas de flancs), sinon chemin recalculé toutes les 1 s (tout droit en attendant), bloqué 2 s → point suivant (sans retrait). Pas de ronde fluide (`GuardPatrolSmooth` ne vaut que pour le jour).

Repérage (`scan`, l. 3874), toutes les 0,1 s, en ronde et en retour : 40 studs, demi-angle 45° à l'horizontale autour du `LookVector` de la racine, `canSee`, le plus proche. Les deux vigiles d'une zone se traversent (groupe `Guards`) et s'écartent l'un de l'autre (`NpcAvoid`).

### 3.6 Follow (objet tombé au sol)

`followStep` (l. 3648) : toutes les 0,1 s, vers l'endroit de la chute, à la vitesse de poursuite. Arrêt à 3 studs. Tout droit si le **rayon du centre seul** passe ; sinon chemin recalculé **toutes les 0,3 s** tant que la ligne est bouchée (but immobile), suivi sans lookahead. Fin au bout de 15 + 2 s (`Bat.DroppedLifetime` + `FOLLOW_MARGIN`), ou à la reprise de l'objet (Wait → Chase). Aucune gestion de blocage.

### 3.7 Apparition

- Vigile de jour hors ronde : sur le `GuardSpawn`, ou à 3, 6, 9… studs devant lui (`SPAWN_SPACING`, vers la vitrine) si la place est prise (`spawnSpot`, l. 4323). Aucun test de collision avec le décor.
- Conducteur : `chase.Spawn` (près du camion), tourné vers sa cible. Policier : point donné par `WitnessService`.

---

## 4. Les interrupteurs qui changent le déplacement

Lecture : `Guard/Switch.On(name)` = `Features[name]` (partout) ou `Features[name .. "Dev"]` dans les jeux DEV et TEST. Lu à chaque appel (rallumable sans republier). PROD = `X`, DEV = `XDev`.

| Interrupteur | PROD | DEV | Effet sur le déplacement |
| --- | --- | --- | --- |
| `GuardDayPatrol` | éteint | allumé | Vigile de ronde dans chaque magasin ; c'est lui qui part et il reprend sa ronde. Éteint : le vigile sort du `GuardSpawn` à la prise et disparaît au retour |
| `GuardPatrolSmooth` | éteint | allumé | Ronde sans arrêt à chaque point (pause 1 sur 3), pivot doux, un chemin par tronçon, lookahead |
| `GuardInspect` | éteint | allumé | Va voir le dernier endroit aperçu, balaie ; se tourne vers la vitrine cassée (demande `GuardAlert` et `StoreStealth`) |
| `GuardAlert` | éteint | allumé | Lampe et jauge ; la jauge pleine lance la poursuite (ne change pas la marche de la ronde) |
| `StoreStealth` | éteint | allumé | Détection « la lampe dit vrai » (cône 3D, 3 rayons) ; active l'inspection |
| `GuardFlashlight` | éteint | allumé | Lampe en main ; origine de la détection = lentille |
| `ChaseOnTake` | éteint | allumé | Toute prise d'objet fait partir le vigile (après 1,5 s de grâce) |
| `GuardScale` | éteint | allumé | Vigiles 1,5 × (jour et nuit) ; agent plafonné à 2,5 de rayon ; arrivée de ronde à 4,5 studs |
| `ChaseV3` | éteint | allumé | Poursuite V3 (une loi, visée sans interception, au-delà du voleur) ; éteint : V2 (ruée, interception) |
| `ChaseRamp` | éteint | allumé | Rampe de rapprochement sous le panneau (zones 3 et 6) |
| `ChaseCloseFactor` | éteint | allumé | Rapprochement × 2 sous le panneau |
| `ChaseContactReach` | éteint | allumé | Arrêt net plus près du joueur (StandOff 2 au lieu de 3) |
| `SingleChaser` | éteint | allumé | Un seul vigile par magasin ; demi-tour du vigile qui rentre |
| `GuardThroughShutter` | éteint | allumé | Le corps traverse rideau et porte ; le chemin et la vue, non |
| `GuardCatchRagdoll` | éteint | allumé | Après la capture, le vigile rentre au lieu de garder l'objet (`Follow`) |
| `GuardGaitThrottle` | éteint | allumé | Animation seulement (moins de recalage du pas) |
| `PvPChaseFeel` | éteint | allumé | Aucun vigile ne bouge (ressenti seulement) |
| `NightCycle` | allumé | allumé | Vigiles de nuit et mur de nuit |

Réglages de `Config` **sans** interrupteur `Features` (donc actifs aussi en PROD) qui touchent le déplacement : `Chase.PathAvoid.Enabled` (présentoirs `Promo_` interdits, sauts réglés), `Chase.Sidestep.Enabled` (poteaux fins), `Chase.ClientView.Enabled` (vigiles qui traversent les joueurs, arrêt net avant capture), `Chase.StuckCatch`, `Chase.Sprint.Enabled`, `Witness.Avoid.Enabled` (écart des PNJ en face), `Chase.PathLookahead = 8`, `Chase.ApproachAlongPath`.

---

## 5. Points faibles constatés, et contraintes

### 5.1 Points faibles (avec preuves dans le code)

**A. « Tout droit » quand il n'y a pas de chemin, y compris à travers un mur.**
`followPath` fait `moveTo(goal)` si `guard.waypoints == nil` (l. 1385). Cela arrive : avant le premier calcul (latence de `ComputeAsync`), après un échec de calcul, et au début de chaque tronçon de ronde (`nextPatrolPoint` remet `waypoints` à nil ; c'est le « crochet tout droit » que corrige `GuardPatrolSmooth`). En poursuite cachée, si `lastSeen` n'est pas en ligne directe, le vigile court droit vers le joueur, contre l'obstacle. Un chemin qui échoue (joueur perché là où l'agent ne va pas, point visé dans le décor ou en l'air pendant un saut) n'a aucune conséquence : `pathFailures` n'est lu qu'au retour de jour. Le vigile peut pousser contre un mur indéfiniment en poursuite **[supposé pour la durée : rien ne l'arrête dans le code]**.

**B. Aucun déblocage en poursuite.**
Ni recul, ni chemin de secours, ni téléportation, ni abandon. La « poursuite sans fin » (règle de Cantin) plus l'absence de test de blocage du vigile = un vigile coincé reste coincé jusqu'à ce que le voleur atteigne la zone safe. `StuckCatch` n'aide que si le voleur est coincé **aussi**, à 4 studs, derrière un panneau `Shelf*` mince.

**C. « Voir » le joueur ne veut pas dire « pouvoir passer ».**
En poursuite, la décision « tout droit » repose sur `canSee` : 2 rayons fins (centre, genoux) **vers le joueur**, sans tenir compte de la largeur du vigile (rayon d'agent 2 à 2,5). Un coin de rayon à côté de la ligne n'est pas vu ; le corps le heurte. `Sidestep` ne traite que les pièces fines (≤ 3 studs). Les commentaires du code gardent la trace de ces cas (`Shelf_A_EndA`, Supérette, Plays « fusion68 », « fusion69 »). À l'inverse, la ronde de jour et le retour testent les flancs ; l'inspection (Go) et `Follow` non (centre seul pour `Follow`).

**D. Bascule vue / chemin à chaque coin (risque de zigzag).**
À chaque pas de 0,05 s, la vue décide : en vue, le chemin est jeté (`guard.waypoints = nil`, l. 3228) ; caché, il faut un nouveau chemin (au plus toutes les 0,3 s). Au bord d'un rayon, la vue clignote ; le vigile alterne visée directe, `lastSeen`, tout droit, chemin neuf **[supposé : à mesurer en jeu ; c'est la conséquence directe du code]**. Il n'y a pas d'hystérésis (pas de délai avant de jeter un chemin valide).

**E. Recalculs inutiles, coût serveur.**
- Buts **immobiles** recalculés en boucle : retour de jour toutes les 0,3 s tant que le but n'est pas en vue (`walkHome`), `Follow` toutes les 0,3 s, retour de nuit et ronde d'avant toutes les 1 s — même quand le chemin en cours est bon.
- En poursuite cachée, un joueur rapide (32 à 140 studs/s) fait bouger le but de plus de 4 studs entre deux calculs : en pratique un calcul toutes les 0,3 s par vigile caché **[supposé]**. 6 poursuivants cachés ≈ 20 calculs/s.
- Lookahead : jusqu'à 7 points × 6 rayons + tests de zone safe, 20 fois par seconde, par vigile caché.
- Chaque image : `refreshRayFilter` reconstruit la liste des personnages ; `table.clone` des 3 listes de vigiles ; un `pcall` par vigile.
- La nuit : 12 vigiles de nuit + 12 vigiles de ronde + les poursuivants, tous à 10 Hz.

**F. Vitesses très hautes pour un Humanoid piloté à 20 Hz.**
À 100 studs/s et plus, le vigile fait 5 studs ou plus entre deux pas de pilotage, plus que `WAYPOINT_REACHED` (2) et que l'écart des points (4). Le code l'a constaté (« à 114 studs/s, le vigile dépassait le point visé entre deux pas de pilotage, revenait en arrière », l. 1330) et l'a corrigé par le lookahead **seulement en poursuite cachée**. `Follow` court à la vitesse de poursuite sans lookahead. `stop()` laisse l'élan (glisse puis revient).

**G. Le chemin ignore ce que le corps peut traverser.**
`GuardThroughShutter` : le corps passe le rideau, mais PathfindingService et les rayons le voient comme un mur. Un vigile hors du magasin dont le rideau est baissé ne « sait » pas qu'il peut entrer ; le retour bascule vers la porte. Rien ne modélise non plus la vitrine cassée comme passage (c'est la géométrie qui change).

**H. Pas d'usage des outils de Roblox prévus pour cela.**
Pas de `Path.Blocked` (chemin invalidé par un obstacle qui bouge : rideau qui tombe, joueur), pas de `MoveToFinished`, pas de `PathfindingLink`, un seul `PathfindingModifier` (présentoirs). Pas de navigation pré-calculée par magasin (graphe des allées), alors que les 12 magasins sont fixes.

**I. Ronde et inspection limitées.**
- Points de ronde calculés devant les rayons : le vigile ne passe pas forcément par les allées où l'on se cache. Un point où il bloque 2 s est **retiré pour toujours** (de sa vie de vigile).
- Inspection : une seule destination, 3 studs avant la dernière position vue, pas de suivi de la direction de fuite, pas de recherche des cachettes. Après 8 s sans arriver, il regarde « d'où il est ».
- Aucun regard indépendant de la marche : la lampe suit le corps (`AutoRotate`), donc la détection ne balaie que pendant les pauses et l'inspection.

**J. Cas non gérés.**
- Joueur sur un meuble ou un toit non joignable (escalade interdite, saut limité) : chemin raté, vigile collé dessous.
- Deux vigiles de jour dans un même magasin (PROD sans `SingleChaser`, jusqu'à 3) : ils se traversent (groupe `Guards`), aucune coordination (pas de prise en tenaille, pas de répartition des sorties).
- Apparition à 3, 6, 9 studs devant le `GuardSpawn` sans test de décor (`spawnSpot`).
- Pendant qu'un vigile de ronde poursuit, son magasin n'a plus de vigile (cœur de L-618, fiche du 05/12).
- Le vigile du tuto vise un point d'interception (règle d'avant), à la différence du jeu DEV en V3 : deux comportements de visée coexistent.

### 5.2 Contraintes pour une meilleure navigation

1. **Serveur autoritaire**, Luau `--!strict`. Positions, vitesses, chemins décidés sur le serveur. Le client n'envoie rien de décisif. La vitesse du voleur vient de sa `Humanoid.WalkSpeed` posée par le serveur.
2. **Interrupteur** : tout nouveau comportement derrière `Config/Features` (`X = false` en PROD, `XDev = true` en DEV), lu à chaque appel par `Guard/Switch.On`. Interrupteur coupé = **exactement** le déplacement d'aujourd'hui.
3. **Réglages dans `Config`** (`Config/Guards`, `Config/Chase`), jamais de nombre caché dans le code ; noms en anglais PascalCase, commentaires en français.
4. **Nouveau module** dans `server/Services/Guard/`, appelé par un champ de `GuardService` : le fichier est à la limite des 200 registres locaux. Calculs purs séparés des appels Roblox, pour les **bancs hors Studio** (comme `ChaseLaw`, `Inspect`, `PatrolSmooth`).
5. **Budget CPU** : 6 joueurs, 12 magasins, jusqu'à 12 vigiles de ronde + 12 de nuit + 6 poursuivants de jour + conducteurs et policiers. Un vigile sans joueur dans son magasin doit coûter presque rien. Préférer le pré-calcul par magasin (au démarrage) au calcul en jeu.
6. **« La lampe dit vrai »** : la détection part de la lentille (ou de la racine) et suit le `LookVector` de la racine, comme le faisceau dessiné chez le client (`GuardLightCone`). Toute nouvelle rotation (regard indépendant de la marche) doit tourner lampe et détection ensemble.
7. **Ne jamais** entrer en zone safe (`moveTo` s'arrête), ne jamais attraper à travers un mur, ne pas casser : le figeage pendant la cinématique (`RevealProtected`), le tuto (`GetSpeedOverride`), l'objet lié, les plafonds, la jauge par joueur, la capture « vue par le joueur » (`Guard/ClientView` mesure ce que le joueur a vu ; le client décale l'image du vigile, `GuardViewController`).
8. **Poursuite sans fin** et loi de vitesse V3 réglées avec soin (équilibre « panneau = fuite propre ») : une nouvelle navigation doit garder la vitesse de la loi et ne changer que le **trajet**, sauf décision de Cantin.
9. **Animations par nom** (`Walk`, `Run`, `Sprint`, `Idle`…) ; une nouvelle animation se demande à Clément, avec un repli silencieux si elle manque.
10. **Pas de script dans les modèles** ; un nom attendu dans la map (par exemple des points de navigation posés par Clément) est facultatif, avec un repli calculé.

---

## 6. Glossaire

| Mot | Sens |
| --- | --- |
| **Magasin PNJ** | Un des 12 magasins à braquer (tag `NPCStore`, 2 par zone). Contient `Bounds`, `GuardSpawn`, `Window`, `Shutter`, `Door`, `ShelfSlot_01` à `_10` |
| **Couloir** | La rue où sont les 6 zones de magasins PNJ |
| **Zone** | Une portion du couloir (1 à 6), de plus en plus dure ; attribut `Zone` |
| **Zone safe** | Le lobby avec les boutiques des joueurs (tag `SafeZone`) ; aucun vigile n'y entre, toute poursuite y finit |
| **Boutique** | La parcelle d'un joueur, où il expose ses objets |
| **Bounds** | Pièce invisible = volume intérieur d'un magasin ; « dans le magasin » = racine dans ce pavé |
| **GuardSpawn** | Attachment de la réserve du magasin : apparition et retour du vigile de jour |
| **Rayon** | Meuble d'étagères dans un magasin (pièces souvent nommées `Shelf_*`) ; `ShelfSlot_NN` = emplacement d'un colis |
| **Colis** | Caisse `BOX_<Rareté>` posée sur un rayon ; on l'ouvre sur place, un objet en sort |
| **Objet porté** | L'objet volé, sur la tête du joueur ; il ralentit de 10 % |
| **Vitrine** | `Window` : à casser pour ouvrir le magasin ; reconstruite plus tard |
| **Rideau** | `Shutter` : tombe pour fermer le magasin ; un rideau « local » ne ferme que pour un joueur |
| **Présentoir** | Table basse `Promo_*` que le chemin évite |
| **Panneau** | Speed minimale conseillée d'une zone (`SpeedRequired`) ; « sous le panneau » = joueur plus lent |
| **Marche** | `Humanoid.WalkSpeed` d'un joueur, posée par le serveur (studs/s réels, × 2) |
| **Mur de nuit** | Mur qui ferme le couloir la nuit (tag `NightWall`) |
| **Témoin** | PNJ du trottoir qui peut appeler la police |
| **Stud** | Unité de longueur Roblox ; un perso R15 fait environ 5 studs, un vigile 1,5 × en DEV |
| **Interrupteur** | Ligne de `Config/Features` : `X` (partout, donc PROD) ou `XDev` (DEV et TEST) |
| **Banc** | Test automatique joué hors de Studio |
| **V2 / V3** | Deux règles de vitesse de poursuite : V2 en PROD, V3 en DEV (`ChaseV3`) |
