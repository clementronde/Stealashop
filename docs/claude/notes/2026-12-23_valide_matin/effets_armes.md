# Brouillon pour Cantin (sans numéro ; relu et envoyé par le Chef de projet)
Remplace la version du 22/12. Glace et cactus validés par Clément ; disqueuse réussie dans Studio le 23/12, **son oui est attendu avant l'envoi** ; la lave suivra (modèle ajouté plus tard, sans rien changer au code). Lu sur `origin/main` le 23/12 (`ShatterController`, `HitController`).

**Un effet de coup propre à chaque arme, avec une seule fonction.** À l'impact sur une vitre, la matière de l'arme jaillit de son bout. Rien ne change dans ce que le jeu joue déjà (creux, bouts de verre, paillettes, éclair, son, secousse).

Rien ne s'ajoute aux armes elles-mêmes, et rien ne joue au repos.

**Ce que Clément pose** : un modèle par arme dans `ReplicatedStorage/Assets/FX`, nommé `FX_Hit_<ToolId>`, sans script, tout éteint. Dedans, une pièce invisible `Root` (PrimaryPart) et des ParticleEmitters. Attributs :
- modèle : `Contact` (Vector3, l'endroit de l'arme qui touche la vitre, dans le repère de sa `Handle` ; le `HitPoint` actuel est plus bas que le vrai contact) et `Duration` ;
- émetteurs : `EmitCount`, `EmitCountLow` (téléphone, petit appareil, autres joueurs, clics très rapides), parfois `Delay`, et `OnGlass` pour ce qui est collé à la vitre ;
- `Swing` (Attachment, lave seulement) : à accrocher à la `Handle`, à `Contact`, allumé pendant le geste ;
- `Ground` (pièce invisible, disqueuse seulement) : la zone où les étincelles rebondissent, à descendre sur le sol ;
- `Glow` (PointLight sans ombre, disqueuse seulement) : `Peak`, `Time`, `Flicker`.

Une arme sans modèle ne joue rien de plus. Une arme ajoutée plus tard marchera sans toucher au code.

| Arme | Effet | Outil | Particules | Version légère | Durée | Lumière | Ce qu'on voit |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Magma Hammer | `FX_Hit_MagmaHammer` | `TOOL_MarteauDeLave` | 35 + 5 gouttes pendant le geste | 16 | 1,20 s | non | la lave gicle, coule sur la vitre puis noircit ; croûte noire, braises, fumée courte |
| Angle Grinder | `FX_Hit_AngleGrinder` | `TOOL_Disqueuse` | 39 | 17 | 0,65 s | oui | point blanc, gerbe d'étincelles d'un seul côté, petit rebond au sol |
| Ice Pick | `FX_Hit_IcePick` | `TOOL_Piolet` | 22 | 12 | 0,48 s | non | pics et morceaux de glace bleue |
| Cactus Club | `FX_Hit_CactusClub` | `TOOL_MassueCactus` | 22 | 11 | 0,48 s | non | piquants en éventail et bouts de cactus |

**1. Dans `ShatterController`, avant `playHitFx`**
```lua
-- Effet propre à l'arme (23/12) : un modèle Assets/FX/FX_Hit_<ToolId> par arme, sans script. Arme sans modèle : rien de plus.
-- Attributs lus : Contact (modèle : l'endroit de l'arme qui touche, dans le repère de sa Handle) ; EmitCount, EmitCountLow, Delay
-- (émetteurs) ; Peak, Time, Flicker (lumière) ; OnGlass (émetteur collé à la vitre, effacé quand elle casse).
local WEAPON_FULL_EVERY = 0.35 -- clics plus rapprochés : version légère, sans lumière (jamais plus de 3 éclairs par seconde)
local weaponFx: { [Player]: any } = {} -- une copie par joueur, refaite quand il change d'arme

local function dropWeaponFx(hitter: Player)
	local entry = weaponFx[hitter]
	weaponFx[hitter] = nil
	for _, piece: any in if entry then { entry.Fx, entry.Swing } else {} do
		piece:Destroy()
	end
end
Players.PlayerRemoving:Connect(dropWeaponFx)

local function weaponFxOf(hitter: Player?): (any, BasePart?)
	local character = hitter and hitter.Character
	local tool = character and character:FindFirstChildWhichIsA("Tool")
	local handle = tool and tool:FindFirstChild("Handle")
	if not (hitter and tool and handle and handle:IsA("BasePart")) then
		return nil, nil
	end
	local entry = weaponFx[hitter]
	if entry == nil or entry.Tool ~= tool then
		dropWeaponFx(hitter)
		local folder = folderAt({ "Assets", "FX" })
		local source = folder and folder:FindFirstChild("FX_Hit_" .. tostring(tool:GetAttribute("ToolId")))
		local fx: any = source and source:Clone()
		local swing: any = fx and fx.PrimaryPart:FindFirstChild("Swing")
		if fx then
			fx.Parent = getFxFolder()
			if swing then
				swing.Parent = handle
				swing.Position = fx:GetAttribute("Contact")
			end
		end
		entry = { Tool = tool, Fx = fx, Swing = swing, Full = 0, Window = "" }
		weaponFx[hitter] = entry
	end
	return entry, handle
end

-- Pendant le geste de son propre joueur : allumé au début du coup, coupé à l'impact (marteau de lave seulement).
local function weaponSwing(on: boolean)
	local entry = weaponFxOf(player)
	for _, emitter: any in if entry and entry.Swing then entry.Swing:GetChildren() else {} do
		emitter.Enabled = on and not ShatterController.IsLowEnd()
	end
end

-- À l'impact. `windowId`, `origin`, `outward`, `groundY`, `low` : ceux de playHitFx.
local function weaponHit(hitter: Player?, windowId: string, origin: Vector3, outward: Vector3, groundY: number, low: boolean)
	local entry, handle = weaponFxOf(hitter)
	local fx = entry and entry.Fx
	if fx == nil or handle == nil or Settings.VfxReduced(player) then
		return
	end
	local contact = handle.CFrame * (fx:GetAttribute("Contact") :: Vector3)
	if (contact - origin).Magnitude > 6 then
		contact = origin -- pose d'un autre joueur en retard
	end
	local point = contact - outward * (contact - origin):Dot(outward) -- ramené devant la vitre
	fx:PivotTo(CFrame.lookAt(point, point - outward)) -- X à droite du joueur, Y en haut, Z vers lui
	local ground = fx:FindFirstChild("Ground") -- zone où les étincelles rebondissent (disqueuse seulement)
	if ground then
		ground.CFrame += Vector3.new(0, groundY + 0.02 - ground.Position.Y, 0)
	end
	local now = os.clock()
	local few = low or hitter ~= player or carveLight() or now - entry.Full < WEAPON_FULL_EVERY
	if not few then
		entry.Full = now
	end
	entry.Window = windowId
	for _, item: any in fx:GetDescendants() do
		local count = item:GetAttribute(if few then "EmitCountLow" else "EmitCount")
		if count then
			local delay = item:GetAttribute("Delay")
			if delay then
				task.delay(delay, item.Emit, item, count)
			else
				item:Emit(count)
			end
		elseif item:IsA("PointLight") and not few then
			item.Brightness, item.Enabled = item:GetAttribute("Peak"), true
			local style = if item:GetAttribute("Flicker") then Enum.EasingStyle.Bounce else Enum.EasingStyle.Quad
			TweenService:Create(item, TweenInfo.new(item:GetAttribute("Time"), style), { Brightness = 0 }):Play()
		end
	end
end

-- La vitre casse : ce qui était collé dessus (coulées de lave) part avec elle.
local function weaponBreak(windowId: string)
	for _, entry in weaponFx do
		for _, item: any in if entry.Fx and entry.Window == windowId then entry.Fx:GetDescendants() else {} do
			if item:GetAttribute("OnGlass") then
				item:Clear()
			end
		end
	end
end
```

**2. Cinq accroches, dans le même fichier**
- `playHitFx(windowId, point, hitter: Player?)` : un paramètre de plus, et en dernière ligne `safe(weaponHit, hitter, windowId, origin, outward, groundY, low)`.
- `playPending` : passer `player` à `playHitFx`, et `safe(weaponSwing, false)` juste après `pending.Played = true` (coup joué, interrompu ou attrapé : les gouttes s'arrêtent).
- `LocalHit` : `if track then safe(weaponSwing, true) end` juste après `pendings[windowId] = pending`.
- `onHit` : passer `hitter` à `playHitFx`, pour voir l'effet des autres joueurs.
- au début de `breakBurst` : `safe(weaponBreak, windowId)`, sinon la lave collée resterait en l'air après la casse.

L'instant est celui du creux : marqueur `Impact`, 0,3 s au plus, ou le clic suivant. Les gouttes de lave partent au début du coup et pas à `SwingStart`, trop proche d'`Impact`.

**3. À savoir**
- Coût au pire, en tapant 5 fois par seconde : environ 90 particules vivantes pour la lave et 45 pour la disqueuse sur PC, 55 et 30 sur téléphone. Une seule lumière, sans ombre, 0,3 s, pour sa propre disqueuse ; aucune sur téléphone ni pour les coups des autres.
- Copies faites par le client seulement, une par joueur, refaites quand il change d'arme (règle de L-566).
- VISUAL EFFECTS sur OFF : rien.
- Derrière un interrupteur, par exemple `WeaponHitFx` / `WeaponHitFxDev`.
- Précharger une fois les images (Decals `FX_Hit…` de `Assets/FX`), sinon le premier coup peut être vide.
- Le même appel peut servir pour le camion (`TruckController.LocalHit`), si tu veux.
- Ordre : les images publiées, puis les modèles posés dans le DEV, puis ton code ; dans un autre ordre, rien ne casse.

Essayé hors de Studio (faux Roblox) : son coup, le coup d'un autre, clics rapides, téléphone, changement d'arme, arme reprise cinq fois, casse de la vitre, départ d'un joueur, mains vides, pose en retard, effets coupés ; aucune copie oubliée ; aucune erreur de type en `--!strict`.
