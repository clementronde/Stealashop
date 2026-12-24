# Brouillon pour Cantin (sans numéro ; relu et envoyé par le Chef de projet)
**Colis qui avancent sur le tapis « tri de colis » : un attribut de plus dans la fonction des nouveaux tapis.** Lu sur `origin/main` le 24/12 (`c8cafc95`).

Clément veut que les colis fassent le tour du convoyeur et reviennent en boucle. Les attributs actuels tournent ou poussent une pièce sur place : ils ne suivent pas une ligne courbe. Le modèle porte déjà tout ce qu'il faut :
- sur les colis `Parcel1` à `Parcel6` : `RunPath = 0.15` (tours par seconde) et `RunPhase` (leur place sur la ligne, 0 à 1) ;
- sur la pièce `Frame` : 37 attaches `Path01` à `Path37`, la ligne du convoyeur.

Sans ce morceau, rien ne casse : les colis tremblent sur place, comme avant.

**1. `TreadmillFxController`, juste avant `fromAttributes`**
```lua
-- RunPath (tours/s) : la pièce suit en boucle les attaches Path01, Path02… de la pièce Frame, depuis sa place RunPhase (0 à 1).
-- Elle rapetisse au bout de la ligne et regrandit au début, sans saut visible. À t = 0, elle est exactement à sa place.
local function follow(anim: Anim, model: Instance, group: Group, a: { [string]: any }): boolean
	local line: { CFrame } = {}
	local frame = model:FindFirstChild("Frame")
	while frame ~= nil do
		local point = frame:FindFirstChild(string.format("Path%02d", #line + 1))
		if point == nil or not point:IsA("Attachment") then
			break
		end
		table.insert(line, (point :: Attachment).WorldCFrame)
	end
	if #line < 2 then
		return false
	end
	local function at(v: number): CFrame
		local x = v * (#line - 1)
		local i = math.min(math.floor(x), #line - 2)
		return line[i + 1]:Lerp(line[i + 2], x - i)
	end
	local phase: number, speed: number = a.RunPhase or 0, a.RunPath
	local home = at(phase):ToObjectSpace(group.pivot)
	local sizes: { Vector3 } = {}
	for i, entry in group.parts do
		save(anim, entry.part, "Size")
		sizes[i] = entry.part.Size
	end
	local last = 1
	addStep(anim, function(_dt: number, t: number)
		local v = (phase + speed * t) % 1
		local s = math.clamp(math.min(v, 1 - v) / 0.05, 0.05, 1)
		local moved = at(v) * (home.Rotation + home.Position * s)
		for i, entry in group.parts do
			if s ~= last then
				entry.part.Size = sizes[i] * s
			end
			entry.part.CFrame = moved * (entry.rel.Rotation + entry.rel.Position * s)
		end
		last = s
	end)
	return true
end
```

**2. Dans `fromAttributes`, juste avant `motion(a, 0)`**
```lua
			if a.RunPath and follow(anim, model, group, a) then
				continue
			end
```

Rien dans `Config`, rien par tapis, pas de nouvel interrupteur : le tout reste sous `TreadmillNewModels` et suit VISUAL EFFECTS OFF.

**Vérifié hors de Studio** : à t = 0, chaque colis est exactement à sa place ; après un tour, il y revient ; jamais plus de 0,1 stud par image à 60 images/s ; deux colis ne se touchent pas (2,3 studs au plus près). Taille et place sont rendues à l'arrêt par `save`. **Pas vérifié** : analyse stricte des types, un vrai Play, un vrai téléphone.
