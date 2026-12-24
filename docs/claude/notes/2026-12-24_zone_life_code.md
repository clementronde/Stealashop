# Pour Cantin : brancher les ambiances validées (suite de L-1038, sans numéro)

**Sans ton contrôleur, rien ne bouge en jeu** : les modèles sont seulement rangés dans les Assets. Clément attend de les voir dans le DEV, c'est sa priorité.

**Le module** : `tools/clement/ZoneLife.luau`, à copier tel quel dans `src/shared`. `--!strict`, aucune connexion, aucun remote, aucune collision. Il calcule et place ; il ne décide pas quand une ambiance part et ne touche jamais à la lumière. Client seulement.
**Les modèles** : `ReplicatedStorage/Assets/FX/ZoneLife`. Lot 1 : `FX_DryGrass`, `FX_Umbrella`, `FX_Rain`. Lot 2 : `FX_Crab`, `FX_Sleigh`. Lot 3 : `FX_Rover`, `FX_Amphora`, `FX_PaperCrane`, `FX_Hamster`, `FX_Shield`, `FX_BabyDragon`, `FX_MantaRay`. **Seul le lot 1 est dans le DEV au moment où j'écris** : une scène dont le modèle manque dans le dossier attendrait (`WaitForChild`), donc vérifie `Assets.FX.ZoneLife:FindFirstChild("FX_…")` avant de la créer.

```lua
local MOMENTS = {
	[1] = { "FX_Umbrella", ZoneLife.Umbrella }, [2] = { "FX_Crab", ZoneLife.Crab }, [3] = { "FX_Sleigh", ZoneLife.Sleigh },
	[5] = { "FX_Rover", ZoneLife.Rover }, [6] = { "FX_Amphora", ZoneLife.Amphora }, [7] = { "FX_PaperCrane", ZoneLife.PaperCrane },
	[8] = { "FX_Hamster", ZoneLife.Hamster }, [9] = { "FX_Shield", ZoneLife.Shield }, [10] = { "FX_DryGrass", ZoneLife.DryGrass },
	[11] = { "FX_BabyDragon", ZoneLife.BabyDragon }, [12] = { "FX_MantaRay", ZoneLife.MantaRay },
} -- pas de zone 4 : ZoneLife.Pterodactyl existe, mais Clément ne l'a pas encore validé

local moment = MOMENTS[zone]
if not moment or not ReplicatedStorage.Assets.FX.ZoneLife:FindFirstChild(moment[1]) then return end
local origin = if zone == 10 then ZoneLife.Origin(10) else ZoneLife.Middle(zone) -- nil tant que la zone n'est pas chargée
if not origin then return end
local scene, start = moment[2](origin), os.clock() -- créée à l'entrée de la zone
local link: RBXScriptConnection
link = RunService.RenderStepped:Connect(function()
	local t = os.clock() - start
	if ChaseController.IsChased() then scene.Stop(t) end -- et les autres conditions de la note
	local running = scene.Step(t, Workspace.CurrentCamera.CFrame)
	if not running then link:Disconnect() end -- tout est déjà rangé ; la scène peut repartir de t = 0
end)
-- en quittant la zone : link:Disconnect() puis scene.Destroy()
```

- **Jouables dans le DEV aujourd'hui** : zone 1 parapluie (8,4 s), zone 2 crabe (9 s), zone 3 traîneau (8,2 s), zone 5 rover (10 s), zone 6 amphore (7,5 s), chacune dès que son modèle est posé. Zones 7 à 12 : leurs rues sont déjà dans le DEV (`Workspace.Map.Zone_7` à `Zone_12`) ; à jouer dès que le lot 3 est publié et posé.
- **Deux repères, attention en zone 11** : `Middle(zone)` pour tous les moments, bébé dragon compris ; `Origin(10)` pour `DryGrass` et `Origin(11)` pour `Rain` seulement (attributs `Z10Origine` et `Z11Origine`).
- **Quand ça part** : inchangé, `docs/claude/notes/2026-12-24_zones_vivantes.md`. Interrupteurs `ZoneCalmMoments` et `ZoneAmbience`, allumés au DEV, éteints en PROD.
- **Pour que Clément les voie vite au DEV** : une commande d'admin qui lance le moment de la zone tout de suite serait utile.
- `DryGrass(origin, true)` et `Rain(origin, true)` : réglage allégé (téléphone, qualité basse).
- **Pluie (zone 11)** : `ZoneLife.Rain(origin)`, 28 s puis le sol sèche en 9 s ; `Step` rend `false` à la fin du séchage. Son deuxième retour est la force du voile, 0 à 1 ; `ZoneLife.RainLight` en donne la recette, à faire passer par `EventThemeController`, sous les événements et la nuit.
- Autres zones : une fonction de plus dans ce module à chaque validation, même API.

**Vérifié hors Studio** : types stricts sans erreur ; publication, pose et module rejoués avec les vrais sommets, positions identiques au code validé (32 779 pour le lot 1, 15 113 pour le lot 2, 36 946 pour le lot 3). **Pas vérifié** : le vrai jeu en Play, un vrai téléphone.
