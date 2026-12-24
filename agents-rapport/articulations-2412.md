# L-1049 : articulations `AnimationConstraint` (24/12)

**État : codé, bancs voisins et dernier typecheck à passer** (arrêtés à la demande du chef pendant les tests de Cantin). Base 9d57aee4.
Commits : `c8404191` (chute), `b05bc52b` (lampe), `ec27f52e` (banc). Pas d'interrupteur : un corps à `Motor6D` tombe et se relève comme avant.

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
- Cause probable, pour Clément : `tools/clement/vigiles_theme_toutes_zones.luau` (vers la ligne 773) écrit `WorldCFrame` avant `Parent`. Corrigé dans les quatre modèles, le `HitPoint` resservira tout seul.
- Effet attendu : l'origine du faisceau bouge de 0,5 (Z7 à Z12) à 0,9 stud (Z6) à l'échelle du modèle, davantage sur un vigile agrandi, dont l'ancienne place fixe ne suivait pas la taille. La détection de jour part du même point. Calculé d'après les mesures en Edit, pas vu en jeu.

## Preuves
- Banc `articulations` (vrais `BatService`, `CatchRagdoll`, `Ragdoll`, `Flashlight`) : 137 vérifications, 0 échec ; 5 sortes de rig, deux chutes de suite, arbre du personnage comparé instance par instance avant et après.
- Même banc sur la base : 33 échecs ; les chutes `Motor6D` y sont toutes vertes, comme après.
- `mutants.sh` : 18 mutants, 18 rougis.
- Lancés directement, pas par `bancs.sh` : **aucun dossier de lancement**. Le faux Roblox n'a pas de physique des membres : « mou » veut dire plus de lien rigide et une seule rotule.
- Typecheck : 28 / 1 avant, 29 / 1 après, une erreur à moi dans `Ragdoll` (type réuni), corrigée ensuite. **Pas relancé depuis.**

## Reste à lancer (feu vert du chef)
- Typecheck A/B, attendu 28 / 1.
- Ligne à ajouter au lanceur : `"articulations:$REPO/tools/ironix/bancs/articulations-banc/run.sh:$REPO"`.
- `F104_DELAI=1200`, `--jobs 3` : `articulations a503 a315 a518 a537 a600 ragdollcap ragdollstate l800 lampetheme l616 equipements`, puis `rondefluide t677 bugs1012 trot etats`.

## Autres endroits de `src`
- **`TruckEventService` (658 à 705, 1346), pas corrigé** : ne suit que `JointInstance` et `WeldConstraint`. `TruckDriver_01` et `_02` sont en `AnimationConstraint` : d'après le code, leurs membres restent ancrés et leur `Idle` ne bouge pas.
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
