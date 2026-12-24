# Pour Cantin : brancher les ambiances validées (suite de L-1038, sans numéro)

**Sans ton contrôleur, rien ne bouge en jeu** : les modèles sont seulement rangés dans les Assets. Clément attend de les voir dans le DEV, c'est sa priorité.

**Le module** : `tools/clement/ZoneLife.luau`, à copier tel quel dans `src/shared`. `--!strict`, aucune connexion, aucun remote, aucune collision. Il calcule et place ; il ne décide pas quand une ambiance part et ne touche jamais à la lumière. Client seulement.
**Les modèles** : `ReplicatedStorage/Assets/FX/ZoneLife`. Lot 1 : `FX_DryGrass`, `FX_Umbrella`, `FX_Rain`. Lot 2 : `FX_Crab`, `FX_Sleigh`.

```lua
local MOMENTS = { [1] = ZoneLife.Umbrella, [2] = ZoneLife.Crab, [3] = ZoneLife.Sleigh, [10] = ZoneLife.DryGrass }

local origin = ZoneLife.Origin(zone) -- nil tant que la zone n'est pas chargée
if not origin then return end
local scene, start = MOMENTS[zone](origin), os.clock() -- créée à l'entrée de la zone
local link: RBXScriptConnection
link = RunService.RenderStepped:Connect(function()
	local t = os.clock() - start
	if ChaseController.IsChased() then scene.Stop(t) end -- et les autres conditions de la note
	local running = scene.Step(t, Workspace.CurrentCamera.CFrame)
	if not running then link:Disconnect() end -- tout est déjà rangé ; la scène peut repartir de t = 0
end)
-- en quittant la zone : link:Disconnect() puis scene.Destroy()
```

- **Jouables dans le DEV** : zone 1 parapluie (8,4 s), zone 2 crabe (9 s), zone 3 traîneau (8,2 s), zone 10 boule d'herbes, zone 11 pluie. `Origin` lit `Z10Origine` et `Z11Origine` : vérifie qu'ils existent dans la place, sinon dis-le nous.
- **Quand ça part** : inchangé, `docs/claude/notes/2026-12-24_zones_vivantes.md`. Interrupteurs `ZoneCalmMoments` et `ZoneAmbience`, allumés au DEV, éteints en PROD.
- **Pour que Clément les voie vite au DEV** : une commande d'admin qui lance le moment de la zone tout de suite serait utile.
- `DryGrass(origin, true)` et `Rain(origin, true)` : réglage allégé (téléphone, qualité basse).
- **Pluie (zone 11)** : `ZoneLife.Rain(origin)`, 28 s puis le sol sèche en 9 s ; `Step` rend `false` à la fin du séchage. Son deuxième retour est la force du voile, 0 à 1 ; `ZoneLife.RainLight` en donne la recette, à faire passer par `EventThemeController`, sous les événements et la nuit.
- Autres zones : une fonction de plus dans ce module à chaque validation, même API.

**Vérifié hors Studio** : types stricts sans erreur ; publication, pose et module rejoués avec les vrais sommets, positions identiques au code validé (32 779 pour le lot 1, 15 113 pour le lot 2). **Pas vérifié** : le vrai jeu en Play, un vrai téléphone.
