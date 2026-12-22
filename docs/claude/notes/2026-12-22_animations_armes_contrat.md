# Animations de neuf armes : noms à ajouter au contrat (texte pour la liaison, sans numéro)

**Validées par Clément le 22/12, sur films tournés dans le LAB** : poêle, masse, tronçonneuse, machette, clé, massue tiki, hache de pierre, pied-de-biche, et la ventouse au repos. 66 animations : 49 noms neufs, 17 noms déjà au contrat (même nom, nouvel ID). Publiées le 22/12 (ID en fin de fichier).

## 1. `Contract/Animations.luau`, liste du joueur : 49 lignes à coller
```lua
	-- attentes par arme, en marche : haut du corps
	{ Name = "ToolIdle_FryingPan", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Sledgehammer", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Chainsaw", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Wrench", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_StoneAxe", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Crowbar", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Plunger", Loop = true, Priority = "Action", UpperBodyOnly = true },
	-- attentes par arme, à l'arrêt : corps entier
	{ Name = "ToolIdle_FryingPan_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_Sledgehammer_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_Chainsaw_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_Machete_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_Wrench_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_TikiClub_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_StoneAxe_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_Crowbar_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_Plunger_Full", Loop = true, Priority = "Action" },
	-- coups propres à la machette, à la massue tiki et à la hache de pierre
	{ Name = "Hit_Machete_DiagDown", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Machete_DiagUp", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Machete_Slice", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Tiki_Smash", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Tiki_Swing", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Tiki_Uppercut", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_StoneAxe_Chop", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_StoneAxe_Side", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_StoneAxe_Wild", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	-- coups à l'arrêt : corps entier
	{ Name = "Hit_Pan_Backhand_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Pan_Flat_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Pan_Overhead_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Sledge_Overhead_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Sledge_Rising_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Sledge_Side_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Chainsaw_Cut_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Chainsaw_Rise_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Chainsaw_Sweep_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Machete_DiagDown_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Machete_DiagUp_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Machete_Slice_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Light_Backhand_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Light_Overhead_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Light_Side_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Tiki_Smash_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Tiki_Swing_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Tiki_Uppercut_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_StoneAxe_Chop_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_StoneAxe_Side_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_StoneAxe_Wild_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Crowbar_Overhead_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Crowbar_Side_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Crowbar_Thrust_Full", Loop = false, Priority = "Action", Marker = "Impact" },
```

## 2. `Config/Tools`
| `Id` | `Idle` | `HitAnimations` |
| --- | --- | --- |
| `Plunger` | `Plunger` | inchangé |
| `FryingPan` | `FryingPan` | inchangé |
| `Wrench` | `Wrench` | inchangé |
| `Machete` | `Machete` (inchangé) | `Hit_Machete_DiagDown`, `Hit_Machete_Slice`, `Hit_Machete_DiagUp` |
| `TikiClub` | `TikiClub` (inchangé) | `Hit_Tiki_Smash`, `Hit_Tiki_Swing`, `Hit_Tiki_Uppercut` |
| `StoneAxe` | `StoneAxe` | `Hit_StoneAxe_Chop`, `Hit_StoneAxe_Side`, `Hit_StoneAxe_Wild` |
| `Crowbar` | `Crowbar` | inchangé |
| `Sledgehammer` | `Sledgehammer` | inchangé |
| `Chainsaw` | `Chainsaw` | inchangé |

## 3. Ce que le code doit faire
- **`_Full` à l'arrêt, le nom sans `_Full` en marche** : même mécanisme que `Hit_Fists_*_Full` et `Hit_Plunger_*_Full` (L-988). Si le `_Full` manque, jouer le nom sans `_Full`.
- **Marqueurs** : `Impact` à 0,133 s (masse : 0,267 s), comme avant. `SwingStart` sur tous les coups, sauf la tronçonneuse. Aucun marqueur sur les attentes.
- Durées et priorités des coups : inchangées.

## 4. Ordre de pose des ID
- Tout de suite, sans attendre le code : les noms neufs (personne ne les lit), sauf les `_Full` des familles ci-dessous ; `Hit_Pan_*`, `Hit_Chainsaw_*`, `ToolIdle_Machete` et `ToolIdle_TikiClub`.
- `Hit_Light_*`, avec les `_Full` : quand la machette lit ses propres coups.
- `Hit_Crowbar_*` et `Hit_Sledge_*`, avec les `_Full` : quand toutes les armes qui les empruntent ont les leurs. La pelle, la massue cactus et le piolet empruntent les premiers ; la pioche, la rame et le marteau de lave les seconds. Leurs coups arrivent avec les lots suivants.

## Registre des ID publiés (groupe, 22/12)

Objets dans `ReplicatedStorage/Assets/Animations/Player`, sans le préfixe `Player_`.

| Nom | ID |
| --- | --- |
| `Hit_Chainsaw_Cut` | 115531035636935 |
| `Hit_Chainsaw_Cut_Full` | 104615169030646 |
| `Hit_Chainsaw_Rise` | 78584986210050 |
| `Hit_Chainsaw_Rise_Full` | 104492659249651 |
| `Hit_Chainsaw_Sweep` | 132767596751612 |
| `Hit_Chainsaw_Sweep_Full` | 139867096042540 |
| `Hit_Crowbar_Overhead` | 123968356060489 |
| `Hit_Crowbar_Overhead_Full` | 129926408046927 |
| `Hit_Crowbar_Side` | 124120608846551 |
| `Hit_Crowbar_Side_Full` | 126541499213519 |
| `Hit_Crowbar_Thrust` | 126953871292589 |
| `Hit_Crowbar_Thrust_Full` | 118198345362844 |
| `Hit_Light_Backhand` | 113918553808986 |
| `Hit_Light_Backhand_Full` | 102428709762161 |
| `Hit_Light_Overhead` | 93909604053195 |
| `Hit_Light_Overhead_Full` | 109437406188675 |
| `Hit_Light_Side` | 77228560026916 |
| `Hit_Light_Side_Full` | 129186724023142 |
| `Hit_Machete_DiagDown` | 123197097953261 |
| `Hit_Machete_DiagDown_Full` | 110515811630306 |
| `Hit_Machete_DiagUp` | 121728828052042 |
| `Hit_Machete_DiagUp_Full` | 88241650973642 |
| `Hit_Machete_Slice` | 99576244379788 |
| `Hit_Machete_Slice_Full` | 112234904504351 |
| `Hit_Pan_Backhand` | 101777161676153 |
| `Hit_Pan_Backhand_Full` | 89988385477210 |
| `Hit_Pan_Flat` | 88214169265672 |
| `Hit_Pan_Flat_Full` | 89912248933231 |
| `Hit_Pan_Overhead` | 86901069637235 |
| `Hit_Pan_Overhead_Full` | 95860463211331 |
| `Hit_Sledge_Overhead` | 108711495332105 |
| `Hit_Sledge_Overhead_Full` | 105811814132655 |
| `Hit_Sledge_Rising` | 99680803029283 |
| `Hit_Sledge_Rising_Full` | 109940122222655 |
| `Hit_Sledge_Side` | 75628413699540 |
| `Hit_Sledge_Side_Full` | 118497877441868 |
| `Hit_StoneAxe_Chop` | 73717473130263 |
| `Hit_StoneAxe_Chop_Full` | 126239373587777 |
| `Hit_StoneAxe_Side` | 120587181738243 |
| `Hit_StoneAxe_Side_Full` | 105360508318221 |
| `Hit_StoneAxe_Wild` | 89733428965722 |
| `Hit_StoneAxe_Wild_Full` | 73032624600734 |
| `Hit_Tiki_Smash` | 109183941223592 |
| `Hit_Tiki_Smash_Full` | 114009872096159 |
| `Hit_Tiki_Swing` | 87423762492291 |
| `Hit_Tiki_Swing_Full` | 124790374407919 |
| `Hit_Tiki_Uppercut` | 93311839810771 |
| `Hit_Tiki_Uppercut_Full` | 75425676691828 |
| `ToolIdle_Chainsaw` | 117982101286749 |
| `ToolIdle_Chainsaw_Full` | 108675510518453 |
| `ToolIdle_Crowbar` | 97215743353970 |
| `ToolIdle_Crowbar_Full` | 86270275040759 |
| `ToolIdle_FryingPan` | 112357683791671 |
| `ToolIdle_FryingPan_Full` | 111941607343773 |
| `ToolIdle_Machete` | 123160699988332 |
| `ToolIdle_Machete_Full` | 112669201201035 |
| `ToolIdle_Plunger` | 80706522046501 |
| `ToolIdle_Plunger_Full` | 83692599243671 |
| `ToolIdle_Sledgehammer` | 76726534261230 |
| `ToolIdle_Sledgehammer_Full` | 87543135019290 |
| `ToolIdle_StoneAxe` | 75036137188637 |
| `ToolIdle_StoneAxe_Full` | 108153122982374 |
| `ToolIdle_TikiClub` | 135201696742923 |
| `ToolIdle_TikiClub_Full` | 102815358612975 |
| `ToolIdle_Wrench` | 124650442109046 |
| `ToolIdle_Wrench_Full` | 104005269527012 |

## Pioche et rame : noms à ajouter au contrat (texte pour la liaison, sans numéro)

**Validées par Clément le 22/12 sur film du LAB.** 16 animations : 15 noms neufs, plus `ToolIdle_ShipOar` (même nom, nouvel ID). Mêmes règles que le premier lot d'armes : `_Full` = corps entier, à l'arrêt ; sans `_Full` = haut du corps, quand le joueur bouge.

### 1. `Contract/Animations.luau`, liste du joueur
```lua
	{ Name = "ToolIdle_Pickaxe", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Pickaxe_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_ShipOar_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_Pickaxe_Dig", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Pickaxe_Side", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Pickaxe_Rip", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Pickaxe_Dig_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Pickaxe_Side_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Pickaxe_Rip_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Oar_Row", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Oar_Slap", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Oar_Push", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Oar_Row_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Oar_Slap_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Oar_Push_Full", Loop = false, Priority = "Action", Marker = "Impact" },
```
Marqueurs : `Impact` sur les 12 coups, et `SwingStart` (début du voile) juste avant.

### 2. `Config/Tools`
- `Pickaxe` : `Idle = "Pickaxe"`, `HitAnimations = { "Hit_Pickaxe_Dig", "Hit_Pickaxe_Side", "Hit_Pickaxe_Rip" }`.
- `ShipOar` : `Idle` inchangé (`ShipOar`), `HitAnimations = { "Hit_Oar_Row", "Hit_Oar_Slap", "Hit_Oar_Push" }`.
- Même durée et même instant d'`Impact` que les `Hit_Sledge_*` qu'elles jouent aujourd'hui.

### 3. Les ID
Ils viendront au registre après la publication par Clément. Rien n'est posé avant.

### ID de la pioche et de la rame

| Nom | ID |
| --- | --- |
| `Hit_Oar_Push` | 78642886221123 |
| `Hit_Oar_Push_Full` | 91530271923181 |
| `Hit_Oar_Row` | 127119822648826 |
| `Hit_Oar_Row_Full` | 136803804250098 |
| `Hit_Oar_Slap` | 93165261857987 |
| `Hit_Oar_Slap_Full` | 123307317236049 |
| `Hit_Pickaxe_Dig` | 113610532318628 |
| `Hit_Pickaxe_Dig_Full` | 125988849817371 |
| `Hit_Pickaxe_Rip` | 116941226308820 |
| `Hit_Pickaxe_Rip_Full` | 107804728302951 |
| `Hit_Pickaxe_Side` | 135054631368929 |
| `Hit_Pickaxe_Side_Full` | 70624799472848 |
| `ToolIdle_Pickaxe` | 108144762391141 |
| `ToolIdle_Pickaxe_Full` | 105022694799103 |
| `ToolIdle_ShipOar` | 107210044996038 |
| `ToolIdle_ShipOar_Full` | 115445529106424 |
