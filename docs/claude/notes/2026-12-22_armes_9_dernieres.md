**Validé par Clément et publié le 22/12 (66 animations, au nom du groupe).** Rien n'est posé : les noms d'abord au contrat.

# Pelle, massue cactus, piolet et marteau de lave : leurs propres animations


## 1. `Contract/Animations.luau`, liste du joueur : 32 lignes
```lua
	{ Name = "ToolIdle_Shovel", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Shovel_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_CactusClub", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_CactusClub_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_IcePick", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_IcePick_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_MagmaHammer", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_MagmaHammer_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_Shovel_Slap", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Shovel_Side", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Shovel_Scoop", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Shovel_Slap_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Shovel_Side_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Shovel_Scoop_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Cactus_Slam", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Cactus_Swipe", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Cactus_Uppercut", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Cactus_Slam_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Cactus_Swipe_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Cactus_Uppercut_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_IcePick_Stab", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_IcePick_Hook", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_IcePick_Cross", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_IcePick_Stab_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_IcePick_Hook_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_IcePick_Cross_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Magma_Meteor", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Magma_Sweep", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Magma_Erupt", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Magma_Meteor_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Magma_Sweep_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Magma_Erupt_Full", Loop = false, Priority = "Action", Marker = "Impact" },
```

## 2. `Config/Tools`

| `Id` | `Idle` | `HitAnimations` | `HitAnimation` | `Impact` |
| --- | --- | --- | --- | --- |
| `Shovel` | `Shovel` | `Hit_Shovel_Slap`, `Hit_Shovel_Side`, `Hit_Shovel_Scoop` | `HitWindowHeavy` (avant : `HitWindow`) | 0,267 s |
| `CactusClub` | `CactusClub` | `Hit_Cactus_Slam`, `Hit_Cactus_Swipe`, `Hit_Cactus_Uppercut` | `HitWindowHeavy` (avant : `HitWindow`) | 0,267 s |
| `IcePick` | `IcePick` | `Hit_IcePick_Stab`, `Hit_IcePick_Hook`, `Hit_IcePick_Cross` | `HitWindow` (inchangé) | 0,133 s |
| `MagmaHammer` | `MagmaHammer` | `Hit_Magma_Meteor`, `Hit_Magma_Sweep`, `Hit_Magma_Erupt` | `HitWindowHeavy` (inchangé) | 0,267 s |

Pour les quatre : `FullHits = true` et `Before` avec les valeurs d'aujourd'hui, comme les onze armes de L-998. La pelle et le cactus passent à deux mains (0,60 s) : `Before` doit donc aussi garder leur ancien `HitAnimation`, ce que le type actuel ne prévoit pas (`Idle` et `HitAnimations` seulement).

## 3. Prise de la pelle, du cactus et du piolet (`Tool.Grip`)
- `TOOL_MassueCactus` : la même que `TOOL_Pioche`, `CFrame.new(0,0,0, -1,0,0, 0,0.642787635,-0.766044438, 0,-0.766044438,-0.642787635)`.
- `TOOL_Pelle` : `CFrame.Angles(0, math.rad(-90), 0) *` celle-là, pour frapper du plat.
- `TOOL_Piolet` : `CFrame.Angles(0, math.rad(-90), 0) *` sa prise d'aujourd'hui, pour que la pointe se plante vers l'avant (aujourd'hui elle tape du flanc).
- Marteau de lave : prise inchangée.
- C'est nous qui posons la prise, dans le même passage que les ID. Tant que `Config/Tools` lit encore les anciens coups, la pelle, le cactus et le piolet seraient tenus de travers : **le code d'abord, puis prise et ID ensemble**.

## 4. Marqueurs
`Impact` et `SwingStart` sur chaque coup. Aucun sur les attentes.

Sons : une ligne `Impact` par nouveau coup et par version `_Full` dans `Shared/Anim/MarkerSounds` ; sinon ces coups sont muets.

---

# Meuleuse, marteau, ancre, hache d'incendie et hache d'obsidienne : leurs propres animations


## 1. `Contract/Animations.luau`, liste du joueur : 25 lignes
```lua
	{ Name = "ToolIdle_Anchor", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Anchor_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_AngleGrinder", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_AngleGrinder_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_FireAxe", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_FireAxe_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_Hammer", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Hammer_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_ObsidianAxe", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_ObsidianAxe_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_Anchor_Overhead_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Anchor_Rising_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Anchor_Side_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Axe_DiagBack_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Axe_DiagDown_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Axe_DiagUp_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Grinder_Cut_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Grinder_Rise_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Grinder_Sweep_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Obsidian_Cleave", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Obsidian_Cleave_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Obsidian_Reap", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Obsidian_Reap_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Obsidian_Rise", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Obsidian_Rise_Full", Loop = false, Priority = "Action", Marker = "Impact" },
```
`Hit_Grinder_Cut` et `Hit_Grinder_Sweep` existent sans `UpperBodyOnly`. Nos nouvelles versions n'animent que le haut du corps : ajouter `UpperBodyOnly = true`, le corps entier passe dans leurs `_Full`.

## 2. `Config/Tools`

| `Id` | `Idle` | `HitAnimations` | `Impact` | Durée |
| --- | --- | --- | --- | --- |
| `AngleGrinder` | `AngleGrinder` | inchangé : `Hit_Grinder_Cut`, `Hit_Grinder_Sweep`, `Hit_Grinder_Rise` | 0,133 s (inchangé) | 0,40 s |
| `Hammer` | `Hammer` | inchangé (coups validés) | inchangé | inchangée |
| `Anchor` | `Anchor` | inchangé : `Hit_Anchor_Overhead`, `Hit_Anchor_Side`, `Hit_Anchor_Rising` | 0,267 s | 0,60 s |
| `FireAxe` | `FireAxe` | inchangé : `Hit_Axe_DiagDown`, `Hit_Axe_DiagBack`, `Hit_Axe_DiagUp` | 0,167 s (inchangé) | 0,40 s |
| `ObsidianAxe` | `ObsidianAxe` | `Hit_Obsidian_Cleave`, `Hit_Obsidian_Reap`, `Hit_Obsidian_Rise` | 0,167 s | 0,40 s |

- `FullHits = true` pour la meuleuse, l'ancre et les deux haches, avec `Before` aux valeurs d'aujourd'hui, comme les armes de L-998.
- **Marteau : `Before = { Idle = "Shoulder" }`, mais pas de `FullHits`**, ses coups n'ont pas de version `_Full`. `ToolIdle.fullFor` ne regarde que `Before` : son attente corps entier sera donc lue.
- `Shared/Anim/MarkerSounds` : une ligne `Impact` pour chaque nouveau coup (`Hit_Grinder_*_Full`, `Hit_Anchor_*_Full`, `Hit_Axe_*_Full`, `Hit_Obsidian_*` et `_Full`), son `HitWindowHeavy_Impact` comme aujourd'hui.
- `HitAnimation` (le repli) : inchangé pour les cinq.

## 3. Ordre de pose
- `Hit_Axe_*` sert aujourd'hui aux deux haches. Nous posons ses nouveaux ID **seulement quand `ObsidianAxe` lit `Hit_Obsidian_*`** ; notre script les garde en attente.
- Le reste se pose dès que les noms sont au contrat.

## 4. Prise et marqueurs
- `Tool.Grip` : aucun changement pour ces cinq armes.
- `Impact` sur chaque coup. `SwingStart` sur chaque coup de l'ancre et des haches. La meuleuse n'en a pas, comme la tronçonneuse. Aucun marqueur sur les attentes.
