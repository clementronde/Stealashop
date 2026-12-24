--!strict
-- ZoneLife : les ambiances de zone validées par Clément le 24/12 (L-1038).
--   DryGrass  la boule d'herbes sèches, zone 10 (8,4 s)
--   Umbrella  le parapluie emporté par le vent, zone 1 (8,4 s)
--   Crab      le crabe sort du sable, trotte, claque des pinces et se renterre, zone 2 (9 s)
--   Sleigh    le traîneau et deux rennes au galop passent au-dessus de la rue, zone 3 (8,2 s)
--   Rain      la petite pluie calme, zone 11 (28 s, puis le sol sèche en 9 s)
--
-- Module à reprendre tel quel dans src/shared. Il calcule et place, rien de plus : il ne décide pas quand une ambiance part
-- (règle : docs/claude/notes/2026-12-24_zones_vivantes.md) et ne touche jamais à la lumière. Client seulement.
-- Aucune connexion, aucun remote, aucune collision. Tout est calculé à partir du temps t ; rien n'est créé pendant que ça tourne.
-- Les gestes, tailles et couleurs sont validés : ne pas les changer ici.
--
-- Modèles : ReplicatedStorage/Assets/FX/ZoneLife (FX_DryGrass, FX_Umbrella, FX_Crab, FX_Sleigh, FX_Rain), posés par Clément.
--
-- API (client) :
--   ZoneLife.Origin(zone) -> Vector3?          repère au sol de la zone 1, 2, 3, 10 ou 11 ; nil si elle n'est pas encore là
--   ZoneLife.DryGrass(origin, light?) -> Scene  light : réglage allégé (téléphone, qualité basse)
--   ZoneLife.Umbrella(origin) -> Scene ; ZoneLife.Crab(origin) -> Scene ; ZoneLife.Sleigh(origin) -> Scene
--   ZoneLife.Rain(origin, light?) -> Scene
--   Scene.Step(t, camera) -> (boolean, number)  à chaque image, t en secondes depuis le départ. false : fini, tout est rangé.
--                                               Le nombre est la force du voile de pluie, 0 à 1, pour RainLight ; 0 pour les objets.
--   Scene.Stop(t)     fin propre avant l'heure : l'objet rapetisse en 0,5 s, la pluie s'arrête en 1,5 s et le sol sèche
--   Scene.Hide()      range tout, tout de suite ; la scène peut repartir de t = 0
--   Scene.Destroy()   en quittant la zone
--   ZoneLife.RainLight  recette du voile de pluie, à donner au système des thèmes (EventThemeController)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

export type Scene = {
	Duration: number,
	Step: (t: number, camera: CFrame) -> (boolean, number),
	Stop: (t: number) -> (),
	Hide: () -> (),
	Destroy: () -> (),
}

type Piece = { Part: BasePart, Size: Vector3, Offset: CFrame, Scale: number }
type Street = { X0: number, X1: number, Half: number, Y: number }
type Layer = { Box: BasePart, Emitter: ParticleEmitter, Near: number, Far: number, Width: number, Height: number, Rate: number, Size: Vector3?, Seen: number }
type Crown = { Part: BasePart, Turn: CFrame, Height: number, Cycle: number, At: Vector3?, Seen: boolean }
type Puddle = { Part: BasePart, Size: Vector3, At: CFrame, Turn: CFrame }
type Bounce = { From: number, To: number, Height: number }

local ZoneLife = {}

local V3, CF, ANGLES = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, floor, max, min, abs, sqrt, pi = math.sin, math.cos, math.floor, math.max, math.min, math.abs, math.sqrt, math.pi
local AWAY = CF(0, -400, 0) -- rangement des pièces au repos

local NOISE: { number } = {}
do
	local random = Random.new(41)
	for i = 1, 1024 do
		NOISE[i] = random:NextNumber()
	end
end

local function noise(n: number): number
	return NOISE[n % 1024 + 1]
end

local function smooth(a: number, b: number, x: number): number
	local u = min(max((x - a) / (b - a), 0), 1)
	return u * u * (3 - 2 * u)
end

-- 1 tant que rien n'est arrêté (stopAt infini), puis 0 en `duration` secondes
local function fadeAfter(stopAt: number, duration: number, t: number): number
	return if t <= stopAt then 1 else 1 - smooth(0, duration, t - stopAt)
end

local function model(name: string): Instance
	return ReplicatedStorage:WaitForChild("Assets"):WaitForChild("FX"):WaitForChild("ZoneLife"):WaitForChild(name)
end

local function folder(name: string): Folder
	local result = Instance.new("Folder")
	result.Name = "ZoneLife_" .. name
	result.Parent = Workspace
	return result
end

-- Une pièce posée par Clément. Offset : sa place dans l'objet, et son sens dans le fichier publié.
local function piece(source: Instance, name: string, parent: Instance): Piece
	local part = (source:WaitForChild(name) :: BasePart):Clone()
	part.CFrame = AWAY
	part.Parent = parent
	return { Part = part, Size = part.Size, Offset = part:GetAttribute("Offset") :: CFrame, Scale = 1 }
end

local function block(name: string, size: Vector3, color: Color3, transparency: number, parent: Instance): BasePart
	local part = Instance.new("Part")
	part.Name, part.Size, part.Color, part.Transparency = name, size, color, transparency
	part.Material, part.TopSurface, part.BottomSurface = Enum.Material.SmoothPlastic, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.CFrame, part.Parent = AWAY, parent
	return part
end

local function place(p: Piece, at: CFrame, scale: number, parts: { BasePart }, frames: { CFrame })
	table.insert(parts, p.Part)
	if scale < 0.02 then
		table.insert(frames, AWAY)
		return
	end
	table.insert(frames, at * CF(p.Offset.Position * scale) * p.Offset.Rotation)
	if p.Scale ~= scale then
		p.Part.Size, p.Scale = p.Size * scale, scale
	end
end

local function hideParts(parent: Instance)
	for _, child in parent:GetChildren() do
		if child:IsA("BasePart") then
			child.CFrame = AWAY
		end
	end
end

-- Objet qui passe : même enrobage pour l'herbe, le parapluie, le crabe et le traîneau. pose reçoit fade : 1, puis 0 en 0,5 s après Stop.
local function passing(parent: Folder, duration: number, pose: (t: number, fade: number, parts: { BasePart }, frames: { CFrame }) -> ()): Scene
	local stopAt = math.huge
	local parts: { BasePart }, frames: { CFrame } = {}, {}
	local function hide()
		stopAt = math.huge
		hideParts(parent)
	end
	return {
		Duration = duration,
		Step = function(t: number, _camera: CFrame): (boolean, number)
			local fade = fadeAfter(stopAt, 0.5, t)
			if t >= duration or t >= stopAt + 0.5 then
				hide()
				return false, 0
			end
			table.clear(parts)
			table.clear(frames)
			pose(t, fade, parts, frames)
			Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
			return true, 0
		end,
		Stop = function(t: number)
			stopAt = min(stopAt, t)
		end,
		Hide = hide,
		Destroy = function()
			parent:Destroy()
		end,
	}
end

-- ==== Zone 10 : la boule d'herbes sèches. Rafale, presque arrêtée, rafale ; elle roule sans glisser et rebondit.
local GRASS_TIME, GRASS_LENGTH, GRASS_RADIUS = 8.4, 95, 1.95
local PATH = { { 0, 0, 15 }, { 2.7, 37, 13 }, { 4.6, 47, 1.2 }, { 5.5, 48.2, 1.5 }, { 8.4, 95, 18 } } -- temps, distance, vitesse
local BOUNCES: { Bounce } = {}
for _, series in { { From = 0, Heights = { 0.9, 1.9, 1.3, 0.8, 0.45, 0.2 } }, { From = 5.7, Heights = { 0.5, 1.5, 2.4, 1.6, 1.9, 0.9 } } } do
	local from = series.From
	for _, height in series.Heights do
		local to = from + sqrt(8 * height / 55)
		table.insert(BOUNCES, { From = from, To = to, Height = height })
		from = to
	end
end

local function travelled(t: number): number
	for i = 1, #PATH - 1 do
		local a, b = PATH[i], PATH[i + 1]
		if t <= b[1] or i == #PATH - 1 then
			local d = b[1] - a[1]
			local u = min(max((t - a[1]) / d, 0), 1)
			local u2, u3 = u * u, u * u * u
			return (2 * u3 - 3 * u2 + 1) * a[2] + (u3 - 2 * u2 + u) * d * a[3] + (3 * u2 - 2 * u3) * b[2] + (u3 - u2) * d * b[3]
		end
	end
	return 0
end

function ZoneLife.DryGrass(origin: Vector3, light: boolean?): Scene
	local source, parent = model("FX_DryGrass"), folder("DryGrass")
	local ball = { piece(source, "Light", parent), piece(source, "Dark", parent) }
	local grains: { BasePart }, puffs: { Piece }, streaks: { BasePart } = {}, {}, {}
	for i = 1, if light then 9 else 18 do
		local c = 0.2 + 0.035 * (i % 6)
		grains[i] = block("Sand", V3(c, c, c), if i % 3 == 0 then Color3.fromRGB(255, 232, 176) else Color3.fromRGB(196, 142, 76), 0, parent)
	end
	for i = 1, if light then 3 else 6 do
		puffs[i] = piece(source, "Puff", parent)
		puffs[i].Part.Color = if i % 2 == 0 then Color3.fromRGB(255, 234, 184) else Color3.fromRGB(232, 192, 124)
	end
	for i = 1, if light then 5 else 10 do
		streaks[i] = block("Gust", V3(0.06, 0.05, 1.3 + 0.2 * (i % 6)), Color3.fromRGB(247, 220, 160), 0.15, parent)
	end

	local start, dir = origin + V3(60, 0, -44), V3(0.38, 0, 0.925).Unit
	local side = V3(-dir.Z, 0, dir.X)
	local function ground(d: number): Vector3
		return start + dir * d + side * (5 * sin(pi * d / GRASS_LENGTH))
	end

	return passing(parent, GRASS_TIME, function(t, fade, parts, frames)
		local s = travelled(t)
		local hop = 0
		for _, b in BOUNCES do
			if t >= b.From and t < b.To then
				local u = (t - b.From) / (b.To - b.From)
				hop = 4 * b.Height * u * (1 - u)
			end
		end
		local sway = 0.16 * sin((t - 4.4) * 4.2) * smooth(4.2, 4.7, t) * (1 - smooth(5.2, 5.6, t)) -- à l'arrêt, elle hésite dans le vent
		local center = ground(s) + V3(0, GRASS_RADIUS + hop + 0.1 * abs(sin(s / GRASS_RADIUS * 1.5)), 0)
		local turn = CFrame.fromAxisAngle(V3(dir.Z, 0, -dir.X), s / GRASS_RADIUS + sway) * ANGLES(0.4, 0.3 * sin(t * 0.7), 0.9)
		local scale = smooth(0, 0.5, t) * (1 - smooth(GRASS_TIME - 0.5, GRASS_TIME, t)) * fade
		for _, p in ball do
			place(p, CF(center) * turn, scale, parts, frames)
		end

		-- sable soulevé à chaque choc : des grains qui sautent, des bouffées à facettes derrière elle
		local hit: number?, height = nil, 0
		for _, b in BOUNCES do
			if b.From <= t and b.Height >= 0.8 and t - b.From < 0.8 and b.From > 0.2 then
				hit, height = b.From, b.Height
			end
		end
		for i, grain in grains do
			local at = AWAY
			if hit then
				local a, k = t - hit, i + floor(hit * 10) * 7
				local vy = (4 + 5 * noise(k)) * min(1.2, 0.6 + height * 0.25)
				local y = vy * a - 14 * a * a
				if y > -0.15 then
					at = CF(ground(travelled(hit)) + dir * ((noise(k + 3) * 8 - 5) * a) + side * ((noise(k + 5) - 0.5) * 12 * a) + V3(0, y, 0)) * ANGLES(a * 7 + i, a * 5, 0)
				end
			end
			table.insert(parts, grain)
			table.insert(frames, at)
		end
		for i, puff in puffs do
			local at = AWAY
			if hit then
				local a = t - hit - 0.03 * i
				local u = a / (0.5 + 0.05 * i)
				if a > 0 and u < 1 then
					local k = i * 7 + floor(hit * 10)
					local e = (0.35 + 0.75 * sin(pi * min(1, u * 1.15 + 0.12))) * (0.8 + 0.25 * height) * (0.7 + 0.5 * noise(k))
					puff.Part.Size = V3(e * 1.35, e * 0.8, e * 1.2)
					at = CF(ground(travelled(hit) - 0.5 - 3.2 * u * noise(k + 1)) + side * ((i - 2.5) * (0.5 + 0.9 * u)) + V3(0, 0.1 + 0.5 * u * noise(k + 2), 0)) * ANGLES(0, k, 0.3) * puff.Offset.Rotation
				end
			end
			table.insert(parts, puff.Part)
			table.insert(frames, at)
		end

		-- sable poussé par la rafale : des traits bas qui filent, seulement quand le vent souffle
		local wind = (smooth(0.1, 0.5, t) * (1 - smooth(2, 2.7, t)) + smooth(5.1, 5.5, t) * (1 - smooth(7.6, 8.2, t))) * fade
		for i, streak in streaks do
			local period = 0.9 + 0.5 * noise(i * 11)
			local cycle = floor(t / period + noise(i * 5))
			local u = t / period + noise(i * 5) - cycle
			local k = i * 13 + cycle * 29
			local lift = sin(pi * u) * wind
			local at = AWAY
			if lift >= 0.08 then
				local d = s + (noise(k) - 0.6) * 26 + u * period * 13
				local o = ground(d) + side * ((noise(k + 1) - 0.5) * 18) + V3(0, -0.12 + lift * (0.3 + 0.5 * noise(k + 2)), 0)
				at = CFrame.lookAt(o, o + dir + V3(0, 0.05 * cos(pi * u), 0))
			end
			table.insert(parts, streak)
			table.insert(frames, at)
		end
	end)
end

-- ==== Zone 1 : le parapluie roule au bord de la chaussée, rebondit, puis une rafale l'emporte au-dessus des toits.
local UMBRELLA_TIME = 8.4
local UMBRELLA_HOPS = { { 0.7, 0.62, 1.6 }, { 1.32, 0.42, 0.7 }, { 3, 0.7, 2.1 }, { 3.7, 0.48, 0.9 } } -- départ, durée, hauteur

function ZoneLife.Umbrella(origin: Vector3): Scene
	local source, parent = model("FX_Umbrella"), folder("Umbrella")
	local pieces: { Piece } = {}
	for i, name in { "Red", "White", "Shaft", "Handle" } do
		pieces[i] = piece(source, name, parent)
	end
	return passing(parent, UMBRELLA_TIME, function(t, fade, parts, frames)
		local s = 27 * (t / 5.4 + 0.045 * sin(t * 2.3)) -- distance roulée : le vent pousse par à-coups doux
		local flight = smooth(5, UMBRELLA_TIME, t)
		local rise = max(0, t - 5)
		local hop = 0
		for _, b in UMBRELLA_HOPS do
			local u = (t - b[1]) / b[2]
			if u > 0 and u < 1 then
				hop = 4 * b[3] * u * (1 - u)
			end
		end
		local dir = V3(-0.985, 0, 0.17 + 0.1 * sin(t * 1.1))
		local p = origin + V3(62 - min(s, 27) - 13 * flight, 3.6 + hop + 3.4 * rise ^ 2, -45 + 3 * sin(t * 0.55) + 24 * flight)
		local lean = 1.13 * (1 - flight) + 0.18 * sin(t * 3.1) * (0.4 + 0.6 * flight) -- couché au sol, il se redresse en montant
		local spin = 1.5 * s / 4.2 * (1 - 0.6 * flight)
		local at = CFrame.lookAt(p, p + dir) * ANGLES(-lean, 0, 0.12 * sin(t * 2.2)) * ANGLES(0, spin, 0)
		local scale = 1.3 * smooth(0, 0.4, t) * (1 - smooth(8, UMBRELLA_TIME, t)) * fade
		for _, q in pieces do
			place(q, at, scale, parts, frames)
		end
	end)
end

-- ==== Zone 2 : le crabe sort du sable, trotte de côté, claque deux fois des pinces, repart et se renterre.
local CRAB_TIME, CRAB_SCALE, CRAB_Z = 9, 1.45, -34 -- sable dégagé, à 34 studs du milieu de la rue
local CRAB_WALKS = { { 0, 9, 10, 1.1, 3.3 }, { 9, -7, 8, 5.6, 7.6 } } -- départ, distance, nombre de pas, début, fin
local CRAB_BODY = { "Shell", "Belly", "Eyes", "Pupils" }

function ZoneLife.Crab(origin: Vector3): Scene
	local source, parent = model("FX_Crab"), folder("Crab")
	local body: { Piece } = {}
	for i, name in CRAB_BODY do
		body[i] = piece(source, name, parent)
	end
	local legs = { piece(source, "LegsA", parent), piece(source, "LegsB", parent) }
	local arms = { piece(source, "ArmR", parent), piece(source, "ArmL", parent) }
	local claws = { piece(source, "ClawR", parent), piece(source, "ClawL", parent) }
	local sand: { BasePart } = {}
	for i = 1, 12 do
		local c = 0.22 + 0.05 * (i % 4)
		sand[i] = block("Sand", V3(c, c, c), if i % 2 == 0 then Color3.fromRGB(250, 222, 150) else Color3.fromRGB(206, 162, 92), 0, parent)
	end

	return passing(parent, CRAB_TIME, function(t, fade, parts, frames)
		local out = smooth(0.15, 1, t) * (1 - smooth(7.9, 8.8, t))
		local threat = smooth(3.6, 4, t) * (1 - smooth(5.1, 5.5, t))
		-- la marche : trois pattes posées, immobiles sur le sable, pendant que les trois autres avancent. Le pas suit la distance : rien ne glisse
		local x, sway = 0, 0
		local down, lift = { 0, 0 }, { 0, 0 }
		for _, walk in CRAB_WALKS do
			local from, length, steps, t0, t1 = walk[1], walk[2], walk[3], walk[4], walk[5]
			if t >= t0 then
				local f = steps * smooth(t0, t1, t)
				local k = min(floor(f), steps - 1)
				local v = f - k
				local function foothold(i: number): number -- où se pose le groupe qui avance au pas i
					return if i < 0 then 0 else min(i + 1.5, steps) * length / steps
				end
				local moving = k % 2 + 1
				local still = 3 - moving
				down[still], lift[still] = from + foothold(k - 1), 0
				if t < t1 then
					down[moving], lift[moving] = from + foothold(k - 2) + (foothold(k) - foothold(k - 2)) * smooth(0, 1, v), sin(pi * v)
				else -- le dernier groupe se range sous le corps
					local tidy = smooth(t1, t1 + 0.22, t)
					down[moving], lift[moving] = from + length, 0
					down[still] += (from + length - down[still]) * tidy
					lift[still] = sin(pi * tidy)
				end
				x = from + length * smooth(t0, t1, t)
				sway = smooth(t0, t0 + 0.2, t) * (1 - smooth(t1 - 0.2, t1, t)) * sin(pi * f)
			end
		end
		local snap = 0
		for _, at in { 4.05, 4.6 } do
			snap = max(snap, 1 - min(1, abs(t - at) / 0.11))
		end

		local base = CF(origin + V3(54 + x, -3.9 * (1 - out), CRAB_Z))
		local scale = if t > 0.1 and t < 8.85 then CRAB_SCALE * fade else 0
		local function put(p: Piece, joint: CFrame)
			place(p, base * CF(joint.Position * scale) * joint.Rotation, scale, parts, frames)
		end
		for i, p in legs do
			put(p, CF((down[i] - x) / CRAB_SCALE, 0.24 * lift[i], 0))
		end
		local chest = CF(0, 0.05 * abs(sway), 0) * ANGLES(0, 0.18 * sin(t * 0.7), 0.05 * sway) -- seul le corps se balance
		for _, p in body do
			put(p, chest)
		end
		local open = 0.18 + 0.5 * threat * (1 - snap) + 0.1 * sin(t * 2.4)
		for i, side in { 1, -1 } do
			local arm = chest * CF(1.15 * side, 0.8, 0.5) * ANGLES(-0.25 - 0.85 * threat, (0.12 + 0.3 * threat) * side, 0)
			put(arms[i], arm)
			put(claws[i], arm * CF(0.9 * side, 0.62, 1.22) * ANGLES(-open, 0, 0))
		end

		-- le sable qu'il pousse en sortant, puis en rentrant
		local a = if t < 4 then t - 0.2 else t - 7.95
		for i, grain in sand do
			local u = a / 0.75 - 0.04 * i
			local at = AWAY
			if u > 0 and u < 1 and fade > 0.5 then
				local w, d = i * 2.4, 1.9 + 1.7 * u
				at = CF(base.X + d * 1.3 * cos(w), origin.Y + 5.2 * u * (1 - u) * (0.5 + 0.12 * (i % 5)) - 0.05, origin.Z + CRAB_Z + d * sin(w)) * ANGLES(u * 4, i, 0)
			end
			table.insert(parts, grain)
			table.insert(frames, at)
		end
	end)
end

-- ==== Zone 3 : le traîneau passe entre les toits, deux rennes au galop.
local SLEIGH_TIME = 8.2
local SLEIGH_FROM, SLEIGH_PULL, SLEIGH_TO = V3(112, 82, 4), V3(0, -30, 0), V3(-112, 78, -30)

function ZoneLife.Sleigh(origin: Vector3): Scene
	local source, parent = model("FX_Sleigh"), folder("Sleigh")
	local sleigh: { Piece } = {}
	for i, name in { "Body", "Runners", "Sack", "SantaRed", "SantaSkin", "SantaWhite" } do
		sleigh[i] = piece(source, name, parent)
	end
	local herd: { { Body: { Piece }, Front: Piece, Back: Piece } } = {}
	for i = 1, 2 do
		local body: { Piece } = {}
		for j, name in { "Deer", "Nose", "Antlers", "Harness" } do
			body[j] = piece(source, name, parent)
		end
		herd[i] = { Body = body, Front = piece(source, "Legs", parent), Back = piece(source, "Legs", parent) }
	end

	return passing(parent, SLEIGH_TIME, function(t, fade, parts, frames)
		local u = t / SLEIGH_TIME
		local v = 1 - u
		local p = SLEIGH_FROM * (v * v) + SLEIGH_PULL * (2 * u * v) + SLEIGH_TO * (u * u)
		local d = (SLEIGH_PULL - SLEIGH_FROM) * (2 * v) + (SLEIGH_TO - SLEIGH_PULL) * (2 * u)
		local dir = V3(d.X, d.Y * 0.3, d.Z).Unit
		local base = CFrame.lookAt(origin + p, origin + p - dir) * ANGLES(0, 0, 0.1 * sin(t * 1.3)) * CF(0, 0.25 * sin(t * 2.1), 0)
		local scale = 1.9 * smooth(0, 0.5, t) * (1 - smooth(7.7, SLEIGH_TIME, t)) * fade
		local function put(q: Piece, joint: CFrame)
			place(q, base * CF(joint.Position * scale) * joint.Rotation, scale, parts, frames)
		end
		for _, q in sleigh do
			place(q, base, scale, parts, frames)
		end
		for i, deer in herd do
			local g = t * 9.5 + i * 1.1
			local at = CF(if i == 1 then 1.35 else -1.35, 0.35 + 0.35 * sin(g), 8) * ANGLES(0.09 * cos(g), 0, 0)
			for _, q in deer.Body do
				put(q, at)
			end
			put(deer.Front, at * CF(0, 1.65, 0.6) * ANGLES(-0.75 * sin(g + 0.7), 0, 0))
			put(deer.Back, at * CF(0, 1.65, -1.3) * ANGLES(0.75 * sin(g), 0, 0))
		end
	end)
end

-- ==== Zone 11 : la petite pluie calme. Trois boîtes d'émission placées devant la caméra ; le moteur fait tomber les gouttes.
local RAIN_TIME, RAIN_FADE, DRY_TIME = 28, 3, 9
local RAIN_LEAN = 0.07 -- 4 degrés : une petite pluie presque droite
local PUDDLES = { { 74, 20, 10, 1 }, { 92, -24, 80, 1.25 }, { 120, 12, -20, 1.2 }, { 131, -15, 30, 0.8 }, { 150, 30, 5, 1.3 }, { 188, -28, 60, 1.2 }, { 214, 20, -35, 1 }, { 246, -20, 15, 1.2 } } -- x, z, angle, échelle

-- force = 1 : ce que Clément a validé. L'éclairage de la scène devient, pour une force q :
--   Atmosphere : Color et Decay glissent de 85 % x q vers ces couleurs ; Density + DensityAdd x q ; Haze + HazeAdd x q
--   Lighting   : Brightness x (1 - BrightnessCut x q) ; OutdoorAmbient glisse de 70 % x q vers cette couleur
--   ColorCorrection : Tint, Saturation, Contrast x q. Le fond du ciel ne change pas.
ZoneLife.RainLight = {
	AtmosphereColor = Color3.fromRGB(196, 206, 220),
	AtmosphereDecay = Color3.fromRGB(150, 164, 186),
	AtmosphereBlend = 0.85,
	DensityAdd = 0.05,
	HazeAdd = 0.9,
	BrightnessCut = 0.2,
	OutdoorAmbient = Color3.fromRGB(160, 168, 182),
	OutdoorBlend = 0.7,
	Tint = Color3.fromRGB(238, 243, 250),
	Saturation = -0.08,
	Contrast = 0.02,
}

local function limit(o: number, d: number, low: number, high: number): number
	if d > 1e-3 then
		return (high - o) / d
	elseif d < -1e-3 then
		return (low - o) / d
	end
	return 1e4
end

-- Une boîte s'arrête toujours à 47 studs du milieu de la rue : rien ne naît devant une vitrine regardée de près, ni dans un magasin.
local function rainBox(camera: CFrame, street: Street, layer: Layer): (CFrame?, Vector3)
	local look = camera.LookVector
	local n = sqrt(look.X * look.X + look.Z * look.Z)
	if n < 1e-3 or camera.X < street.X0 - layer.Near or camera.X > street.X1 + layer.Near or abs(camera.Z) > street.Half then
		return nil, Vector3.zero
	end
	local lx, lz = look.X / n, look.Z / n
	local b = min(layer.Far, limit(camera.X, lx, street.X0, street.X1), limit(camera.Z, lz, -street.Half, street.Half))
	local a = max(layer.Near, if lx > 0 then (street.X0 - camera.X) / lx elseif lx < 0 then (street.X1 - camera.X) / lx else layer.Near)
	if b - a < 3 then
		return nil, Vector3.zero
	end
	local middle = (a + b) / 2
	local mx, mz = camera.X + lx * middle, camera.Z + lz * middle
	local rx, rz = -lz, lx -- la droite de la caméra, à plat
	local left = min(layer.Width / 2, limit(mx, -rx, street.X0, street.X1), limit(mz, -rz, -street.Half, street.Half))
	local right = min(layer.Width / 2, limit(mx, rx, street.X0, street.X1), limit(mz, rz, -street.Half, street.Half))
	if left + right < 3 then
		return nil, Vector3.zero
	end
	local e = (right - left) / 2
	local at = CF(mx + rx * e, street.Y + layer.Height / 2 + 0.5, mz + rz * e) * ANGLES(RAIN_LEAN, 0, 0) * CFrame.lookAt(V3(0, 0, 0), V3(lx, 0, lz))
	return at, V3(left + right, layer.Height, b - a)
end

function ZoneLife.Rain(origin: Vector3, light: boolean?): Scene
	local source, parent = model("FX_Rain"), folder("Rain")
	local street: Street = { X0 = origin.X + 34, X1 = origin.X + 288, Half = 47, Y = origin.Y }

	local layers: { Layer } = {}
	for i, name in { "Near", "Curtain", "Back" } do
		local box = (source:WaitForChild(name) :: BasePart):Clone()
		local emitter = box:FindFirstChildOfClass("ParticleEmitter") :: ParticleEmitter
		emitter.Rate, emitter.Enabled = 0, true
		box.CFrame, box.Parent = AWAY, parent
		local alive = (box:GetAttribute("Alive") :: number) * (if light then 0.45 else 1)
		layers[i] = {
			Box = box,
			Emitter = emitter,
			Near = box:GetAttribute("Near") :: number,
			Far = box:GetAttribute("Far") :: number,
			Width = box:GetAttribute("Width") :: number,
			Height = box:GetAttribute("Height") :: number,
			Rate = alive / emitter.Lifetime.Max, -- particules vivantes = débit x durée
			Size = nil,
			Seen = -1,
		}
	end

	-- pierre mouillée : plus sombre, sans aucun reflet ; seules les flaques reflètent le ciel
	local wetGround = block("WetGround", V3(street.X1 - street.X0, 0.04, 100), Color3.fromRGB(44, 50, 64), 1, parent)
	local puddles: { Puddle }, ripples: { Piece }, crowns: { Crown } = {}, {}, {}
	for i, q in PUDDLES do
		if light and i > 5 then
			break
		end
		local p = piece(source, "Puddle", parent)
		p.Part.Transparency = 1
		puddles[i] = { Part = p.Part, Size = p.Size * V3(q[4], 1, q[4]), At = CF(origin + V3(q[1], 0.1, q[2])) * ANGLES(0, math.rad(q[3]), 0), Turn = p.Offset.Rotation }
	end
	for i = 1, if light then 3 else 5 do
		ripples[i] = piece(source, "Ripple", parent)
	end
	for i = 1, if light then 6 else 12 do
		local p = piece(source, "Crown", parent)
		p.Part.Size = p.Size * (0.55 + 0.07 * (i % 5))
		crowns[i] = { Part = p.Part, Turn = p.Offset.Rotation, Height = p.Part.Size.Y, Cycle = -1, At = nil, Seen = false }
	end

	-- hauteur touchée par la pluie : lue une fois par case de 4 studs, puis gardée
	local heights: { [number]: number } = {}
	local rayParams = RaycastParams.new()
	rayParams.FilterType, rayParams.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { Workspace:FindFirstChild("Map") or Workspace }
	local function heightAt(x: number, z: number): number
		local key = floor(x / 4) * 4096 + floor(z / 4)
		local known = heights[key]
		if known then
			return known
		end
		local y = origin.Y
		local from, ray = V3(x, origin.Y + 36, z), V3(0, -40, 0)
		for _ = 1, 6 do
			local hit = Workspace:Raycast(from, ray, rayParams)
			if not hit then
				break
			end
			if (hit.Instance :: BasePart).Transparency < 0.9 then
				y = max(hit.Position.Y, origin.Y)
				break
			end
			from, ray = hit.Position - V3(0, 0.05, 0), V3(0, -(hit.Position.Y - origin.Y + 3), 0)
		end
		heights[key] = y
		return y
	end

	local parts: { BasePart }, frames: { CFrame } = {}, {}
	local stopAt, last, wetSeen = math.huge, -1, -1

	local function setWet(wet: number)
		if abs(wet - wetSeen) < 0.01 then
			return
		end
		wetSeen = wet
		wetGround.Transparency = 1 - 0.2 * wet
		local k = 0.2 + 0.8 * wet
		for _, p in puddles do
			p.Part.Size = V3(p.Size.X * k, p.Size.Y, p.Size.Z * k)
			p.Part.Transparency = 1 - 0.72 * min(1, wet * 1.6)
		end
	end

	local function hide()
		stopAt, last, wetSeen = math.huge, -1, -1
		for _, layer in layers do
			layer.Emitter.Rate, layer.Seen = 0, 0
		end
		for _, crown in crowns do
			crown.Seen = false
		end
		hideParts(parent)
	end

	return {
		Duration = RAIN_TIME + DRY_TIME,
		Step = function(t: number, camera: CFrame): (boolean, number)
			if t >= min(RAIN_TIME + DRY_TIME, stopAt + 12) then
				hide()
				return false, 0
			end
			local force = smooth(0, RAIN_FADE, t) * (1 - smooth(RAIN_TIME - RAIN_FADE, RAIN_TIME, t)) * fadeAfter(stopAt, 1.5, t)
			local wet = smooth(0, 6, t) * (1 - smooth(RAIN_TIME - RAIN_FADE, RAIN_TIME + DRY_TIME, t)) * fadeAfter(stopAt, 12, t)

			for _, layer in layers do
				local at, size = rainBox(camera, street, layer)
				local rate = 0
				if at then
					layer.Box.CFrame = at
					if not layer.Size or (layer.Size - size).Magnitude > 1 then
						layer.Box.Size, layer.Size = size, size
					end
					rate = layer.Rate * force * min(1, size.X * size.Z / (layer.Width * (layer.Far - layer.Near)) * 1.3)
				end
				if abs(rate - layer.Seen) > 0.03 * layer.Rate or (rate == 0 and layer.Seen ~= 0) then
					layer.Emitter.Rate, layer.Seen = rate, rate
				end
			end

			-- impacts : une petite coupe d'eau très brève, là où la pluie touche vraiment (sol, caisse, muret)
			table.clear(parts)
			table.clear(frames)
			local look = camera.LookVector
			local n = sqrt(look.X * look.X + look.Z * look.Z) + 1e-4
			local lx, lz = look.X / n, look.Z / n
			for i, crown in crowns do
				local b = t / (0.3 + 0.16 * noise(i * 3)) + noise(i * 7)
				local cycle = floor(b)
				local u = (b - cycle) / 0.55
				local seen = false
				if u < 1 and (i * 0.618034) % 1 < force then
					if crown.Cycle ~= cycle then
						crown.Cycle = cycle
						local k = i * 17 + cycle * 31
						local d = 9 + 30 * noise(k)
						local e = (noise(k + 9) - 0.5) * (d * 1.5)
						local x, z = camera.X + lx * d - lz * e, camera.Z + lz * d + lx * e
						crown.At = if x > street.X0 and x < street.X1 and abs(z) < street.Half then V3(x, heightAt(x, z), z) else nil
					end
					if crown.At then
						seen = true
						table.insert(parts, crown.Part)
						table.insert(frames, CF(crown.At + V3(0, crown.Height * (sin(pi * min(1, 0.25 + u * 0.75)) - 0.52), 0)) * crown.Turn)
					end
				end
				if crown.Seen and not seen then
					table.insert(parts, crown.Part)
					table.insert(frames, AWAY)
				end
				crown.Seen = seen
			end
			if #parts > 0 then
				Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
			end

			if t - last > 0.05 or t < last then -- sol mouillé et ronds dans les flaques : 20 fois par seconde suffisent
				if last < 0 then
					wetGround.CFrame = CF((street.X0 + street.X1) / 2, origin.Y + 0.05, 0)
					for _, p in puddles do
						p.Part.CFrame = p.At * p.Turn
					end
				end
				last = t
				setWet(wet)
				for i, ripple in ripples do
					local b = t / (0.8 + 0.4 * noise(i * 3)) + noise(i)
					local cycle = floor(b)
					local u, k = b - cycle, i * 19 + cycle * 7
					local puddle = puddles[(i - 1) % #puddles + 1]
					local d = 0.3 + 1.6 * u
					ripple.Part.Size = V3(d, 0.03, d)
					ripple.Part.Transparency = if (i * 0.618034) % 1 < force then 0.1 + 0.9 * u * u else 1
					ripple.Part.CFrame = puddle.At * CF((noise(k) - 0.5) * puddle.Size.X * 0.45, 0.03, (noise(k + 1) - 0.5) * puddle.Size.Z * 0.35) * ripple.Offset.Rotation
				end
			end
			return true, max(force, wet * 0.8)
		end,
		Stop = function(t: number)
			stopAt = min(stopAt, t)
		end,
		Hide = hide,
		Destroy = function()
			parent:Destroy()
		end,
	}
end

-- ==== Repère au sol d'une zone. Zones 10 et 11 : attribut posé par Clément. Zones 1, 2 et 3 : milieu des deux magasins, dans l'axe de la rue.
function ZoneLife.Origin(zone: number): Vector3?
	local map = Workspace:FindFirstChild("Map")
	local target = map and map:FindFirstChild("Zone_" .. zone)
	if not target then
		return nil
	end
	if zone == 10 or zone == 11 then
		local at = target:GetAttribute(if zone == 10 then "Z10Origine" else "Z11Origine")
		return if typeof(at) == "Vector3" then at + V3(0, if zone == 10 then 0.12 else 0.11, 0) else nil
	end
	local count, x, y = 0, 0, 0
	for _, child in target:GetDescendants() do
		if child.Name == "Bounds" and child:IsA("BasePart") then
			count, x, y = count + 1, x + child.Position.X, y + child.Position.Y - 7.47
		end
	end
	return if count == 2 then V3(x / 2, y / 2, 0) else nil
end

return ZoneLife
