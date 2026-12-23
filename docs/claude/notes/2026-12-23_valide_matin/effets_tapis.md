# Brouillon pour Cantin (sans numéro ; relu et envoyé par le Chef de projet)
Tapis validés par Clément le 23/12 au matin. Brins relus par le Chef de projet.
Remplace les paragraphes « Effets » et « Pièces mobiles » de `tapis_regle_25_niveaux.md` : plus aucune ligne par tapis.

**Effets de course de tous les nouveaux tapis, avec une seule fonction.** Chaque modèle `PLOT_Treadmill_<Nom>` porte ses réglages ; le code les lit. Un tapis ajouté plus tard marchera sans toucher au code.

**Ce que contient chaque modèle**
- Un dossier `<Nom>FX` avec `RunBurst` : tout l'effet de course (émetteurs et Beams), posé éteint. Parfois aussi `Rest` : quelques particules allumées tout le temps.
- Des attributs sur les pièces qui bougent (roue, boule, sac, marteau, quilles…), directement sous le modèle.
- Si l'effet va par coups (ring, bowling, concert, forge), le rythme en secondes, `RunPeriod`, et le nombre de particules par coup, `HitEmit`.

**1. Dans `TreadmillFxController`, avant `VARIANTS`**
```lua
-- Nouveaux tapis (22/12) : un seul effet pour tous, lu sur le modèle. Son dossier <Nom>FX contient RunBurst, posé éteint ; ses
-- pièces mobiles portent des attributs, dans le repère de leur pivot. Chaque mouvement vaut 0 au départ : rien ne saute.
--   RunAxis "X", "Y" ou "Z" ; RunSpin : tours/s ; RunSwing : va-et-vient en degrés (RunOneWay : d'un seul côté) ;
--   RunStep : pas en studs (hauteur, Z) ; RunTempo : allers-retours/s ; RunPhase : décalage de 0 à 1 ;
--   RunPeriod : secondes entre deux coups ; RunDecay : le mouvement repart à chaque coup et s'amortit ;
--   RunHit : marteau, monte de RunHit degrés puis retombe au moment du coup ;
--   RunFall, RunRoll : au coup, la pièce tombe de RunFall degrés ou avance de RunRoll studs, y reste, puis revient avant le coup suivant.
-- À chaque coup, un émetteur de RunBurst lâche HitEmit particules (son Rate est à 0).
local AXES = { X = Vector3.xAxis, Y = Vector3.yAxis, Z = Vector3.zAxis }
local function motion(a: { [string]: any }, t: number): CFrame
	local u, g = t, math.min(1, t / 0.3)
	if a.RunDecay then
		u = t % a.RunPeriod
		g = math.exp(-a.RunDecay * u)
	end
	local phi, angle = 2 * math.pi * ((a.RunTempo or 0) * u + (a.RunPhase or 0)), 0
	if a.RunSpin then
		angle = 360 * a.RunSpin * t
	elseif a.RunHit then
		local v = t / a.RunPeriod % 1
		local k, q = v / 0.72, (v - 0.72) / 0.28
		angle = a.RunHit * (if v < 0.72 then k * k * (3 - 2 * k) else 1 - q * q)
	elseif a.RunFall or a.RunRoll then
		u = t % a.RunPeriod
		g = math.clamp(math.min(u / 0.15, (a.RunPeriod - u) / 0.3), 0, 1)
		angle = g * (a.RunFall or 0)
	elseif a.RunSwing then
		angle = g * a.RunSwing * (if a.RunOneWay then (1 - math.cos(phi)) / 2 else math.sin(phi))
	end
	local step = a.RunStep or Vector2.zero
	return CFrame.new(0, g * step.X * (1 - math.cos(phi)) / 2, -g * (step.Y * math.sin(phi) + (a.RunRoll or 0)))
		* CFrame.fromAxisAngle(AXES[a.RunAxis] or Vector3.xAxis, math.rad(angle))
end

local function fromAttributes(anim: Anim, model: Instance, fx: Instance)
	local burst = fx:FindFirstChild("RunBurst") :: Instance
	switchOn(anim, burst)
	local period, last = fx:GetAttribute("RunPeriod") :: number?, -1
	for _, piece in model:GetChildren() do
		local a = piece:GetAttributes() :: { [string]: any }
		local group = if a.RunAxis ~= nil or a.RunStep ~= nil then groupOf(anim, piece) else nil
		if group ~= nil then
			if a.RunHit then
				period, last = a.RunPeriod, 0 -- le premier coup tombe quand le marteau redescend, pas au départ
			end
			addStep(anim, function(_dt: number, t: number)
				local moved = group.pivot * motion(a, t)
				for _, entry in group.parts do
					entry.part.CFrame = moved * entry.rel
				end
			end)
		end
	end
	local hits: { [Instance]: number } = {}
	for _, item in burst:GetDescendants() do
		local count = item:GetAttribute("HitEmit")
		if type(count) == "number" then
			hits[item] = count
		end
	end
	if period == nil or next(hits) == nil then
		return
	end
	addStep(anim, function(_dt: number, t: number)
		local hit = math.floor(t / period)
		if hit ~= last then
			last = hit
			for item, count in hits do
				emit(item, count)
			end
		end
	end)
end
```

**2. Dans `start`, à la place du bloc `if not Settings.VfxReduced(localPlayer) then … end`**
```lua
	if not Settings.VfxReduced(localPlayer) then
		local fx: Instance?, build = nil, fromAttributes
		for _, variant in VARIANTS do
			fx = model:FindFirstChild(variant.folder)
			if fx ~= nil then
				build = variant.build
				break
			end
		end
		if fx == nil then -- nouveau tapis : le dossier qui contient RunBurst, quel que soit son nom
			for _, child in model:GetChildren() do
				if child:IsA("Folder") and child:FindFirstChild("RunBurst") ~= nil then
					fx = child
					break
				end
			end
		end
		if fx ~= nil then
			local folder = fx :: Instance
			local ok, err = pcall(function(): any
				build(anim, model, folder)
				return nil
			end)
			if not ok then
				warn(`[TreadmillFx] {folder.Name} : {err}`)
			end
		end
	end
```
Rien dans `VARIANTS`, rien dans `Config/TreadmillFX`. Les 12 tapis actuels gardent leur fonction. `stop` éteint et remet déjà tout en place.

**Coût** (particules vivantes en course, d'après `Rate` × durée de vie) :

| Tapis | En course (dont au repos) |
| --- | --- |
| Tortue | 56 |
| Chariot, Garage, Pompiers | 44 |
| OVNI | 44 (5) |
| Forge | 37 |
| Japon | 32 |
| Château, Tapis volant | 30 |
| Barque du Nil | 29 (4) + 2 Beams |
| Coffre | 28 |
| Mall céleste | 26 |
| Pizzeria | 25 |
| Ring | 13 |
| Hamster | 23 |
| Bowling | 19 |
| Tri de colis | 18 |
| Cinéma | 16 |
| Billets, Concert | 15 |

Aucune lumière, aucun script, aucun Trail. Le joueur garde son animation de course : les coups sont seulement visuels.

**VISUAL EFFECTS sur OFF** : `RunBurst` reste éteint et rien ne bouge. La petite couche `Rest` reste allumée, comme le portail de Void ; à toi de dire si tu préfères la couper aussi.

**Vérifié hors de Studio** : ton contrôleur avec ces deux morceaux, sur les 20 nouveaux tapis ci-dessus, posés tournés dans une fausse parcelle. Tout s'allume au départ, rien ne saute, les coups tombent au bon rythme, les quilles se couchent au coup et se relèvent avant le suivant, chaque pièce revient exactement à sa place à l'arrêt, OFF respecté. Types stricts : aucune faute (luau-lsp 1.71). Sans ces deux morceaux, la bande défile seule, sans erreur : les modèles peuvent arriver avant le code.
**Vu dans Studio (LAB, 22/12)** : tous sauf le mall céleste et le tapis volant ; un dernier contrôle est en file pour le concert et la nouvelle eau de la barque. **Pas vérifié** : un vrai Play, un vrai téléphone.
