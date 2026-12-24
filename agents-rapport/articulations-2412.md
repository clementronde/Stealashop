# L-1049 : articulations `AnimationConstraint` (24/12)

**État : codé, vérification incomplète** (bancs et typecheck arrêtés à la demande du chef pendant les tests de Cantin). Base 9d57aee4.
Commits : `c8404191` (chute), `b05bc52b` (lampe), `ec27f52e` (banc), puis les conducteurs du camion. Pas d'interrupteur : un corps à `Motor6D` tombe et se relève comme avant.

## Ce que disent la doc et la place
- Roblox (page `AnimationConstraint`, 18/12) : les avatars R15 ont des `AnimationConstraint` **et** des `BallSocketConstraint`. Couper les premières suffit à rendre le corps mou. `C0`, `C1`, `Part0`, `Part1` : lecture seule. Ne jamais déplacer les `RigAttachment`.
- DEV en Edit : tous les vigiles et passants ont 15 `AnimationConstraint`, 14 rotules allumées et aucun `Motor6D` du corps (sauf le pingouin ; les 12 `Motor6D` de `Guard_Z8_MaitreChien` ne font pas partie des 15). Les rotules des épaules sont sur un Attachment `JointRotation` rangé dans le `RigAttachment`.
- Un personnage créé en mémoire par `CreateHumanoidModelFromDescriptionAsync` dans le DEV : 15 `AnimationConstraint`, 14 rotules, 0 `Motor6D`. Fort indice pour les joueurs, **pas une preuve** : voir la commande plus bas.

## Chute (`Shared/Ragdoll`)
- `AnimationConstraint` coupée comme un `Motor6D`, Root et Neck gardés. Rotule de l'avatar présente et allumée : rien n'est posé. Sinon : une rotule aux angles de `Config/GlassThrow`, sur les attaches existantes.
- Différence de rendu possible : avec les rotules de Roblox, ce sont leurs angles et leur frottement qui comptent (coude 5 à 120°, genou −120 à −5°), pas nos 50° et ±35°.
- Sert aux trois chutes de joueur : batte, capture, vitre. Aucun vigile ne passe par ce module.

## Lampe (`Guard/Flashlight`)
- La main au repos se lit sur les deux sortes ; une pièce qui a les deux garde son `Motor6D`.
- **Trouvé en route : le `HitPoint` de la lampe de `Guard_Z2`, `Z3`, `Z4` et `Z6` est à 2,45, 2,64, 3,12 et 3,52 studs de la lampe.** Jusqu'ici sans effet, car la main n'était pas lue. Avec le seul correctif demandé, le faisceau et la détection seraient partis du vide (Z6 : 2,4 studs au-dessus et 3,5 devant la racine).
- V0 : `Guards.Flashlight.LensMaxGap = 2` studs ; au-delà, le `HitPoint` compte comme absent (bout avant du `Handle`, repli déjà prévu). S'applique aussi aux rigs `Motor6D` : c'est le seul cas où leur lampe change, et aucun modèle du DEV n'y est.
- Accord du chef sur cette valeur (24/12). Une fois les quatre `HitPoint` reposés (liste ci-dessous), ils resservent tout seuls.
- Effet attendu : l'origine du faisceau bouge de 0,5 (Z7 à Z12) à 0,9 stud (Z6) à l'échelle du modèle, davantage sur un vigile agrandi, dont l'ancienne place fixe ne suivait pas la taille. La détection de jour part du même point. Calculé d'après les mesures en Edit, pas vu en jeu.

## Pour Clément : les quatre `HitPoint` à reposer
Dans `ReplicatedStorage/Assets/Guards/<modèle>/TOOL_Guard_Flashlight/Handle/HitPoint`. Places en studs dans le repère du `HumanoidRootPart` (droite, haut, avant = −Z), à la taille actuelle du modèle, mesurées en Edit le 24/12.

| Modèle | Aujourd'hui | Écart à la lampe | À mettre | Repère |
| --- | --- | --- | --- | --- |
| `Guard_Z2` | 0,17 · 0,73 · −1,23 | 2,45 | 1,88 · −1,73 · −0,75 | devant `Glass` |
| `Guard_Z3` | 0,18 · 0,79 · −1,31 | 2,64 | 2,02 · −1,86 · −0,79 | devant `Glass` |
| `Guard_Z4` | 1,75 · 2,14 · −3,09 | 3,12 | 2,58 · −1,01 · −1,47 | centre de `Flame` |
| `Guard_Z6` | 1,98 · 2,41 · −3,49 | 3,52 | 2,91 · −1,14 · −1,66 | centre de `Flame` |

- `Z7` à `Z12` : justes (0 stud d'écart). `Z1`, `Z5`, `NightGuard`, `NPC_Police`, `NPC_Bodyguard`, `NPC_DoorGuard` : pas de lampe livrée.
- **Cause** : `tools/clement/vigiles_theme_toutes_zones.luau` (vers la ligne 773) écrit `hit.WorldCFrame` avant `hit.Parent = h` ; la place dans le monde est restée comme place locale. Les quatre valeurs mesurées tombent juste avec cette explication. Mettre `hit.Parent = h` avant, sinon une relance refait l'erreur.
- Commande pour l'Edit, pas essayée :
```lua
for nom, p in { Guard_Z2 = Vector3.new(1.88, -1.73, -0.75), Guard_Z3 = Vector3.new(2.02, -1.86, -0.79), Guard_Z4 = Vector3.new(2.58, -1.01, -1.47), Guard_Z6 = Vector3.new(2.91, -1.14, -1.66) } do local m = game.ReplicatedStorage.Assets.Guards[nom] m.TOOL_Guard_Flashlight.Handle.HitPoint.WorldCFrame = m.HumanoidRootPart.CFrame * CFrame.new(p) end
```

## Conducteurs du camion (`TruckEventService`)
- Même cause : le code ne suivait que `JointInstance` et `WeldConstraint`, donc les membres des deux `TruckDriver` (15 `AnimationConstraint`) restaient ancrés et leur `Idle` ne bougeait pas.
- Il suit maintenant aussi les `AnimationConstraint` et la `RigidConstraint` des accessoires : sans elle, un chapeau resté ancré retiendrait la tête.
- **Peu visible aujourd'hui** : `TruckController` cache les conducteurs du vrai camion dès l'arrivée en roulant, et sa copie locale est tout ancrée. L'`Idle` ne se voit que sans arrivée (`ArriveDistance = 0`).

## Preuves
- Banc `articulations` (vrais `BatService`, `CatchRagdoll`, `Ragdoll`, `Flashlight`) : 137 vérifications, 0 échec ; 5 sortes de rig, deux chutes de suite, arbre du personnage comparé instance par instance avant et après.
- Même banc sur la base : 33 échecs ; les chutes `Motor6D` y sont toutes vertes, comme après.
- `mutants.sh` : 18 mutants, 18 rougis.
- Lancés directement, pas par `bancs.sh` : **aucun dossier de lancement**. Le faux Roblox n'a pas de physique des membres : « mou » veut dire plus de lien rigide et une seule rotule.
- Typecheck : 28 / 1 avant, 29 / 1 après, une erreur à moi dans `Ragdoll` (type réuni), corrigée ensuite. **Pas relancé depuis.**
- Conducteurs du camion : cas écrit (`tests.conducteurs.luau`, faux Roblox de `camion2312`, quatre conducteurs) avec 3 mutants. **Jamais lancé**, ni le nouveau `run.sh` qui l'appelle.

## Reste à lancer (feu vert du chef)
- Typecheck A/B, attendu 28 / 1 ; `run.sh`, puis `mutants.sh` (21 mutants).
- Ligne à ajouter au lanceur : `"articulations:$REPO/tools/ironix/bancs/articulations-banc/run.sh:$REPO"`.
- `F104_DELAI=1200`, `--jobs 3` : `articulations a503 a315 a518 a537 a600 ragdollcap ragdollstate l800 lampetheme l616 equipements`, puis `rondefluide t677 bugs1012 trot etats camion2312 a42 a97 a34 a425 eventloot`.

## Autres endroits de `src`
- `GuardViewController` : gère les deux, mais déplace l'attache Root chez le client, ce que Roblox déconseille.
- `LeaderboardStatueService` : gère les deux. `DuelBandes` : replie sur les attaches si `AccessoryWeld` manque.
- `ItemJoints`, `ItemIdleController`, `ItemLoopController`, `ContractChecker` : objets exposés seulement.
- Aucun autre code n'écrit `C0` ou `C1` d'un avatar.

## Savoir quelle sorte a un vrai joueur
En Play ou en jeu, barre de commande ou console serveur (F9) :
```lua
for _, p in game.Players:GetPlayers() do local n = { Motor6D = 0, AnimationConstraint = 0, BallSocketConstraint = 0 } for _, d in p.Character:GetDescendants() do if n[d.ClassName] then n[d.ClassName] += 1 end end print(p.Name, "Motor6D", n.Motor6D, "AnimationConstraint", n.AnimationConstraint, "BallSocket", n.BallSocketConstraint) end
```

## Risque
P1 : chute raide ou membres qui se détachent, sans perte pour le joueur. Aucune fiche T-. À regarder en jouant : un coup de batte dans le couloir (corps mou, relevé entier) et le cône d'un vigile en zones 2, 4 et 6.
