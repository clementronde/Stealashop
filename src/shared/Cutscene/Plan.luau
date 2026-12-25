--!strict
-- HomeRunPlan (Clément, 25/12) : le home run joué là où les deux joueurs SONT, dehors comme dedans. Calcul seul : ni Instance, ni réseau, ni état.
-- Le frappeur et la personne frappée ne sont jamais déplacés avant le coup. t = 0 au clic ; tout est en secondes et en studs.
--   0      la batte part (HomeRunHitter lue à partir de 2,683 : la charge de 2,7 s ne se joue plus)
--   0,167  IMPACT, puis arrêt net de 0,467 s (il est DANS les animations : ne pas en ajouter un)
--   0,634  départ ; 0,704 la caméra passe derrière le frappeur et suit le corps jusqu'à l'étincelle
--   2,834  étincelle ; 3,15 retour court sur le frappeur ; 4,75 fin (vue du frappeur)
-- Vue de l'éjecté : la même chose jusqu'à 1,866, puis les plans validés (rue, espace, retour chez lui) avancés de 2,683 s. Fin à 7,85.

local Plan = {}

Plan.AnimFrom = 2.683 -- TimePosition des animations HomeRunHitter, HomeRunThiefSeen et HomeRunVictim à t = 0
Plan.Times = { Impact = 0.167, Launch = 0.634, Cut = 0.704, Spark = 2.834, Back = 3.15, Control = 4.40, End = 4.75, Street = 1.866, VictimControl = 7.517, VictimEnd = 7.85 }
Plan.BackAnimFrom = 6.817 -- TimePosition de HomeRunHitter à t = Back : il attrape l'objet 0,2 s après, puis le lève
Plan.Reach = 4.6 -- de pieds à pieds au moment du coup : c'est le FRAPPEUR qui fait le pas, pendant l'élan

export type Hit = { Distance: number, Glass: boolean, Normal: Vector3? }
export type Cast = (origin: Vector3, direction: Vector3) -> Hit? -- premier obstacle ; direction non normée ; ni personnages, ni pièces invisibles
export type Made = {
	Kind: string, -- "Open", "Glass" ou "Wall"
	Turn: number, -- degrés entre le coup et l'envol (0 : tout droit)
	Rise: number, -- pente du ciel, en degrés
	Frame: CFrame, -- pieds de la personne frappée, -Z : le sens de l'envol
	From: Vector3, -- pieds du frappeur au clic
	To: Vector3, -- pieds du frappeur au coup
	Face: CFrame, -- son orientation
	Wall: number?, -- studs entre les pieds et la vitre ou le mur, le long de l'envol
	Pass: number?, -- s : le corps y passe
	Hole: CFrame?, -- mur : centre du trou, -Z vers la pièce
	Side: number, -- côté de la caméra du coup : 1 à droite du frappeur, -1 à gauche
	Eye: Vector3, -- caméra du coup
	Tail: Vector3, -- caméra qui le suit
	Far: Vector3?, -- mur, ou vol caché : la caméra saute de l'autre côté à Pass + 0,10
}

local TURNS = { 0, 15, -15, 30, -30, 45, -45 }
local RISES = { 24, 38, 50, 62, 74 }
local SEE = 60 -- studs : une vitre plus loin que ça ne compte pas

local function smooth(x: number, a: number, b: number): number
	local k = math.clamp((x - a) / (b - a), 0, 1)
	return k * k * (3 - 2 * k)
end

-- studs parcourus à plat depuis le départ : très vite tout de suite, sans jamais ralentir
local WAY = { { 0, 0 }, { 0.1, 7 }, { 0.25, 20 }, { 0.5, 46 }, { 0.9, 96 }, { 1.4, 170 }, { 1.9, 275 }, { 2.2, 350 }, { 3, 600 } }
function Plan.Way(t: number): number
	local y = t - Plan.Times.Launch
	if y <= 0 then
		return 0
	end
	for i = 1, #WAY - 1 do
		local a, b = WAY[i], WAY[i + 1]
		if y <= b[1] or i == #WAY - 1 then
			local before, after = WAY[math.max(i - 1, 1)], WAY[math.min(i + 2, #WAY)]
			local h = b[1] - a[1]
			local m0 = if i == 1 then 74 else (b[2] - before[2]) / (b[1] - before[1])
			local m1 = if i == #WAY - 1 then (b[2] - a[2]) / h else (after[2] - a[2]) / (after[1] - a[1])
			local k = (y - a[1]) / h
			local k2, k3 = k * k, k * k * k
			return (2 * k3 - 3 * k2 + 1) * a[2] + (k3 - 2 * k2 + k) * h * m0 + (3 * k2 - 2 * k3) * b[2] + (k3 - k2) * h * m1
		end
	end
	return 0
end

-- l'instant où il a parcouru q studs
function Plan.When(q: number): number
	local a, b = Plan.Times.Launch, Plan.Times.Launch + 3
	for _ = 1, 22 do
		local m = (a + b) / 2
		if Plan.Way(m) < q then a = m else b = m end
	end
	return a
end

-- hauteur des pieds : presque à plat jusqu'à la vitre ou au mur, puis il monte
local function height(q: number, wall: number?, rise: number): number
	local low, turnAt = 0.22, if wall then wall + 3 else 2
	local r = math.max(0, q - turnAt)
	return low * math.min(q, turnAt) + low * r + (math.tan(math.rad(rise)) - low) * (r - 9 * (1 - math.exp(-r / 9)))
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

function Plan.Feet(plan: Made, t: number): Vector3
	local q = Plan.Way(t)
	return (plan.Frame * CFrame.new(0, height(q, plan.Wall, plan.Rise), -q)).Position
end

-- Le coup le pousse de 2,2 studs, il tremble sur la batte, puis rejoint le trajet : { t, hauteur, dans le sens de l'envol }. Mesuré sur les
-- animations : comme dans Data, la racine reste à l'aplomb du bassin, l'animation ne porte pas ce déplacement. Sans lui, la batte entre dans le corps.
local PUSH = {
	{ 0.167, 0, 0 }, { 0.184, 0, 0.82 }, { 0.2, 0, 1.43 }, { 0.217, 0, 1.82 }, { 0.234, 0.04, 2.06 }, { 0.25, 0.08, 2.19 }, { 0.267, 0.09, 2.21 },
	{ 0.3, 0.09, 2.13 }, { 0.367, 0.08, 2.21 }, { 0.417, 0.07, 2.14 }, { 0.484, 0.05, 2.19 }, { 0.634, 0.03, 2.16 }, { 0.65, -0.01, 2.07 },
	{ 0.667, -0.06, 1.89 }, { 0.7, -0.17, 1.37 }, { 0.767, -0.39, 0.14 }, { 0.8, -0.51, -0.3 }, { 0.85, -0.68, -0.24 }, { 1.1, 0, 0 },
}
local function push(t: number): Vector3 -- dans le repère de plan.Frame
	for i = 1, #PUSH - 1 do
		local a, b = PUSH[i], PUSH[i + 1]
		if t >= a[1] and t < b[1] then
			local k = (t - a[1]) / (b[1] - a[1])
			return Vector3.new(0, a[2] + (b[2] - a[2]) * k, -(a[3] + (b[3] - a[3]) * k))
		end
	end
	return Vector3.zero
end

-- Pieds de la copie (sa racine), pour HomeRunThiefSeen et HomeRunVictim : elle regarde le frappeur, dos au sens de l'envol.
function Plan.Victim(plan: Made, t: number): CFrame
	return plan.Frame.Rotation * CFrame.Angles(0, math.pi, 0) + Plan.Feet(plan, t) + plan.Frame:VectorToWorldSpace(push(t))
end

function Plan.Hitter(plan: Made, t: number): CFrame
	return plan.Face + plan.From:Lerp(plan.To, smooth(t, 0, Plan.Times.Impact))
end

local function reach(cast: Cast, from: Vector3, to: Vector3): number -- part du chemin libre, 1 : tout
	local hit = cast(from, to - from)
	return if hit then math.clamp((hit.Distance - 0.7) / (to - from).Magnitude, 0.05, 1) else 1
end

function Plan.New(hitter: Vector3, victim: Vector3, look: Vector3, cast: Cast): Made
	local gap = flat(victim - hitter)
	local straight = if gap.Magnitude > 0.5 then gap.Unit else flat(look).Unit
	local chest = victim + Vector3.new(0, 3, 0)
	local kind, turn, wall = "Wall", 0, nil :: number?
	local normal = -straight
	-- 1. le sens : tout droit si c'est ouvert ou vitré ; sinon l'ouverture ou la vitre la plus proche, à 45 degrés au plus ; sinon à travers le mur
	for _, angle in TURNS do
		local way = CFrame.Angles(0, math.rad(angle), 0) * straight
		local hit = cast(chest, way * SEE)
		if hit == nil or hit.Glass then
			kind, turn, wall = if hit then "Glass" else "Open", angle, if hit then hit.Distance else nil
			break
		elseif angle == 0 then
			wall = hit.Distance
			normal = hit.Normal or normal
		end
	end
	local way = CFrame.Angles(0, math.rad(turn), 0) * straight
	local frame = CFrame.lookAt(victim, victim + way)
	-- 2. la pente : la plus basse qui ne touche plus rien après la première vitre ou le premier mur
	local rise = RISES[#RISES]
	for _, angle in RISES do
		local clear = true
		local q = if wall then wall + 4 else 1
		local last = (frame * CFrame.new(0, 3 + height(q, wall, angle), -q)).Position
		while q < 260 and clear do
			q += if q < 40 then 4 else 20
			local at = (frame * CFrame.new(0, 3 + height(q, wall, angle), -q)).Position
			clear = cast(last, at - last) == nil
			last = at
		end
		if clear then
			rise = angle
			break
		end
	end
	-- 3. les caméras : le côté le plus dégagé, rapprochée plutôt que dans un mur
	local to = victim - straight * Plan.Reach
	local face = CFrame.lookAt(Vector3.zero, straight)
	local place = face + to
	local side, eye, best = 1, Vector3.zero, -1
	local middle = (place * CFrame.new(0, 3.6, -Plan.Reach / 2)).Position
	for _, s in { 1, -1 } do
		local wanted = (place * CFrame.new(7.6 * s, 1.5, -0.4)).Position
		local free = reach(cast, middle, wanted)
		if free > best + 0.05 then
			side, eye, best = s, middle:Lerp(wanted, free), free
		end
	end
	local aim = CFrame.lookAt(Vector3.zero, way) + to
	local shoulder = to + Vector3.new(0, 4.5, 0)
	local pass: number? = nil
	if wall then
		pass = Plan.When(wall - 0.6)
	end
	-- part du vol que l'on voit d'ici (une vitre ne cache rien), de `from` à l'étincelle
	local function seen(at: Vector3, from: number): number
		local count = 0
		for i = 0, 11 do
			local t = from + (Plan.Times.Spark - from) * i / 11
			local q = Plan.Way(t)
			local body = (frame * CFrame.new(0, 3.2 + height(q, wall, rise), -q)).Position
			local start, hidden = at, false
			for _ = 1, 4 do
				local hit = cast(start, body - start)
				if hit == nil then
					break
				elseif not hit.Glass then
					hidden = true
					break
				end
				start += (body - start).Unit * (hit.Distance + 0.5)
			end
			count += if hidden then 0 else 1
		end
		return count / 12
	end
	local tail, view = shoulder, -1
		for _, spot in { Vector3.new(5.6 * side, 2.2, 10.5), Vector3.new(-5.6 * side, 2.2, 10.5), Vector3.new(2.6 * side, 5.5, 8), Vector3.new(3.2 * side, 3.2, 5.5), Vector3.new(-3.2 * side, 3.2, 5.5) } do
		local wanted = (aim * CFrame.new(spot.X, spot.Y, spot.Z)).Position
		local at = shoulder:Lerp(wanted, reach(cast, shoulder, wanted))
		local value = (if kind == "Wall" then 0 else seen(at, Plan.Times.Launch)) + 0.15 * math.min((at - shoulder).Magnitude / 11, 1)
		if value > view + 0.04 then
			tail, view = at, value
		end
	end
	local far: Vector3? = nil
	if wall and pass and (kind == "Wall" or view < 0.85) then -- on ne le verrait plus : la caméra passe de l'autre côté, avec lui
		local most = if kind == "Wall" then -1 else view - 0.15
		for _, spot in { Vector3.new(5.5 * side, 2.2, 3), Vector3.new(-5.5 * side, 2.2, 3), Vector3.new(0, 7, 4), Vector3.new(4 * side, 12, 6), Vector3.new(5 * side, 16, 16), Vector3.new(-5 * side, 28, 24), Vector3.new(6 * side, 44, 34) } do
			local at = (frame * CFrame.new(spot.X, spot.Y, -(wall + spot.Z))).Position
			local value = seen(at, pass + 0.12)
			if value > most + 0.04 then
				far, most = at, value
			end
		end
	end
	local made: Made = {
		Kind = kind, Turn = turn, Rise = rise, Frame = frame, From = hitter, To = to, Face = face, Wall = wall, Pass = pass,
		Side = side, Eye = eye, Tail = tail, Far = far,
		Hole = if kind == "Wall" and wall then CFrame.lookAt(Vector3.zero, normal) + (frame * CFrame.new(0, 3 + height(wall, wall, rise), -wall)).Position + normal * 0.06 else nil,
	}
	return made
end

local function shake(y: number, size: number, tau: number, f: number): number
	return if y <= 0 then 0 else size * math.exp(-y / tau) * math.sin(2 * math.pi * f * y)
end

-- Vue du frappeur. De l'étincelle à la fin, voir Plan.Back.
function Plan.Camera(plan: Made, t: number): (CFrame, number)
	local T = Plan.Times
	local body = Plan.Feet(plan, t) + Vector3.new(0, 3.2, 0)
	if t < T.Cut then -- encore 0,07 s de gros plan après le départ : on voit la batte traverser
		local out = smooth(t, T.Impact, T.Impact + 0.07)
		local aim = plan.To:Lerp(plan.Frame.Position, 0.62) + Vector3.new(0, 3.7, 0)
		local eye = plan.Eye:Lerp(aim, 0.14 * out) -- le coup : elle plonge d'un pas, et tremble
		local roll = CFrame.Angles(0, 0, math.rad(-7 * plan.Side) * out)
		local jolt = shake(t - T.Impact, 0.20, 0.10, 13)
		return CFrame.lookAt(eye + Vector3.new(0, jolt, 0), aim + Vector3.new(0, jolt * 1.6, 0)) * roll, 62 - 8 * out
	end
	local y = t - T.Launch
	local eye = plan.Tail
	if plan.Far and plan.Pass and t > plan.Pass + 0.1 then
		eye = plan.Far
	end
	local distance = (body - eye).Magnitude
	local jolt = shake(t - T.Cut, 0.18, 0.12, 11) + (if plan.Pass then shake(t - plan.Pass, 0.24, 0.12, 12) else 0)
	-- elle le garde au centre et serre le champ : il rapetisse, mais on le voit jusqu'au bout
	local tall = 0.30 * (13 / math.max(distance, 1)) ^ 0.44 -- sa taille à l'image
	local fov = math.clamp(math.deg(2 * math.atan(5 / (2 * distance * tall))), 10, 66)
	return CFrame.lookAt(eye + Vector3.new(0, jolt, 0), body + Vector3.new(0, jolt * 1.4 - math.min(distance * 0.03, 4), 0)), fov
end

-- Retour court : devant lui, l'objet tombe dans sa main. Sans objet à rendre : la scène finit à Back, la caméra est rendue au jeu.
function Plan.Back(plan: Made, cast: Cast): (CFrame, number)
	local place = CFrame.lookAt(Vector3.zero, plan.Face.LookVector) + plan.To
	local head = (place * CFrame.new(0, 4.4, 0)).Position
	local best, at = -1, head
	for _, spot in { Vector3.new(4.2, 3.4, 9.5), Vector3.new(-4.2, 3.4, 9.5), Vector3.new(9, 3.4, 4), Vector3.new(-9, 3.4, 4) } do
		local wanted = (place * CFrame.new(spot.X, spot.Y, spot.Z)).Position
		local free = reach(cast, head, wanted)
		if free > best + 0.05 then
			best, at = free, head:Lerp(wanted, free)
		end
	end
	-- ADAPT L-1050 : type écrit pour --!strict, même calcul
	return CFrame.lookAt(at :: Vector3, head + Vector3.new(0, 0.8, 0)), 46
	-- FIN ADAPT
end

-- Rayon permis à une pièce posée en `at` : elle rapetisse au lieu de cacher le corps qui part, et ne se colle jamais à l'objectif.
local function room(at: Vector3, eye: Vector3, body: Vector3): number
	local sight, away = body - eye, at - eye
	local long = sight.Magnitude
	local most = (away.Magnitude - 1.5) * 0.085
	local along = away:Dot(sight / long)
	if along > 0 and along < long - 1 then
		most = math.min(most, (away - sight / long * along).Magnitude - 2.8 * along / long)
	end
	return most
end

local function noise(i: number, k: number): number -- 0 à 1, toujours pareil
	local v = math.sin(i * 12.9898 + k * 78.233) * 43758.5453
	return v - math.floor(v)
end

-- Fumée : de vrais ParticleEmitter, avec deux textures déjà en ligne. "Air" : le grain doux de la ventouse (FX_Air_Doux) ;
-- "Smoke" : la planche de volutes du volcan (fumee_volcan_4x4 : Grid4x4, OneShot, FlipbookBlendFrames). Tout s'émet vers l'avant (EmissionDirection Front).
-- Size, Transparency : { moment de 0 à 1, valeur, écart }. Le reste porte le nom de la propriété Roblox. Rate 0, LightInfluence 0.
export type Emitter = {
	Texture: string, Color: string, LightEmission: number, Brightness: number, Lifetime: { number }, Speed: { number }, SpreadAngle: { number }, Drag: number, Rise: number, -- Rise : Acceleration.Y
	Size: { { number } }, Transparency: { { number } }, Ring: number?, -- Ring : rayon ; émetteur en cylindre, Shape Cylinder, ShapeStyle Surface, ShapeInOut Outward
}
local function trail(size: number): Emitter -- la traînée : l'émetteur change avec la distance, car Size vaut pour toutes ses particules
	return {
		Texture = "Smoke", Color = "FFFFFF", LightEmission = 0, Brightness = 1.12, Lifetime = { 0.8, 1.7 }, Speed = { 2, 15 }, SpreadAngle = { 16, 16 }, Drag = 4, Rise = 1.5,
		Size = { { 0, 1.3 * size, 0.5 * size }, { 0.3, 2 * size, 0.8 * size }, { 1, 2.9 * size, 1.2 * size } }, Transparency = { { 0, 0.2 }, { 0.3, 0.4 }, { 0.7, 0.75 }, { 1, 1 } },
	}
end
Plan.Emitters = {
	-- le coup : l'air chassé autour de la batte (la bouffée de la ventouse, 1,6 fois plus grande)
	Gust = { Texture = "Air", Color = "FFFFFF", LightEmission = 0, Brightness = 1, Lifetime = { 0.1, 0.17 }, Speed = { 9, 13 }, SpreadAngle = { 0, 0 }, Drag = 11.5, Rise = 0, Ring = 1.35, Size = { { 0, 0.75 }, { 0.4, 1.4 }, { 1, 1.95 } }, Transparency = { { 0, 1 }, { 0.12, 0.5 }, { 0.4, 0.66 }, { 1, 1 } } },
	-- le départ : la poussière du sol part avec lui, s'étire, puis se dissipe
	Ground = { Texture = "Smoke", Color = "FBF8F2", LightEmission = 0, Brightness = 1.12, Lifetime = { 0.55, 1.2 }, Speed = { 6, 76 }, SpreadAngle = { 38, 5 }, Drag = 5, Rise = 1.2, Size = { { 0, 1.6, 0.5 }, { 0.25, 3.8, 1.3 }, { 1, 6.2, 1.8 } }, Transparency = { { 0, 0.35 }, { 0.3, 0.3 }, { 0.7, 0.7 }, { 1, 1 } } },
	Mist = { Texture = "Air", Color = "FFFFFF", LightEmission = 0, Brightness = 1, Lifetime = { 0.35, 0.7 }, Speed = { 4, 46 }, SpreadAngle = { 48, 4 }, Drag = 6, Rise = 0.6, Size = { { 0, 1.5 }, { 0.4, 3.6 }, { 1, 5 } }, Transparency = { { 0, 1 }, { 0.15, 0.62 }, { 0.4, 0.74 }, { 1, 1 } } },
	-- le mur : du plâtre des deux côtés
	Plaster = { Texture = "Smoke", Color = "F0E6D6", LightEmission = 0, Brightness = 1.12, Lifetime = { 0.5, 1.1 }, Speed = { 4, 34 }, SpreadAngle = { 42, 42 }, Drag = 5, Rise = -1, Size = { { 0, 1.8, 0.6 }, { 0.3, 4, 1.2 }, { 1, 6, 1.6 } }, Transparency = { { 0, 0.3 }, { 0.3, 0.35 }, { 0.7, 0.72 }, { 1, 1 } } },
	Trail1 = trail(1.15), Trail2 = trail(1.45), Trail3 = trail(1.8), Trail4 = trail(2.2),
} :: { [string]: Emitter }

-- Toute la fumée de la scène, dans l'ordre du temps : à `At`, poser l'émetteur `Kind` en `Where` puis Emit(Count). À calculer une seule fois.
-- La fumée déjà née reste où elle est : 4 supports par genre, pris à tour de rôle, suffisent.
export type Puff = { At: number, Kind: string, Where: CFrame, Count: number }
function Plan.Smoke(plan: Made, phone: boolean?): { Puff }
	local list: { Puff } = {}
	local T = Plan.Times
	local function add(at: number, kind: string, where: CFrame, count: number)
		table.insert(list, { At = at, Kind = kind, Where = where, Count = if phone then math.max(1, math.floor(count * 0.5)) else count })
	end
	local contact = plan.To:Lerp(plan.Frame.Position, 0.86) + Vector3.new(0, 3.2, 0)
	local toward = (plan.Eye - contact).Unit
	add(T.Impact, "Gust", CFrame.lookAt(contact, contact + plan.Face.LookVector + toward * 0.9), 18) -- tournée à moitié vers la caméra : on lit la bouffée
	local feet = plan.Frame * CFrame.new(0, 0.8, 0)
	add(T.Impact, "Ground", feet * CFrame.Angles(math.rad(4), 0, 0), 7) -- ses pieds raclent : cette poussière dérive pendant l'arrêt net
	add(T.Launch, "Ground", feet * CFrame.Angles(math.rad(3), 0, 0), 24)
	add(T.Launch, "Mist", feet * CFrame.Angles(math.rad(2), 0, 0), 14)
	add(T.Launch + 0.03, "Mist", feet * CFrame.Angles(0, math.pi, 0), 6)
	-- la traînée : née juste après son passage, un peu sous lui, à pas irréguliers
	local i, q = 0, 2
	while true do
		local at = Plan.When(q) + 0.05
		if at > T.Spark - 0.22 then
			break
		end
		i += 1
		local n = if q < 40 then 1 elseif q < 110 then 2 elseif q < 210 then 3 else 4
		local size = ({ 1.15, 1.45, 1.8, 2.2 })[n]
		local y = height(q, plan.Wall, plan.Rise)
		local ahead = (plan.Frame * CFrame.new(0, height(q + 1, plan.Wall, plan.Rise) + 2.2, -q - 1)).Position
		local side, low = (noise(i, 7) - 0.5) * 0.9 * size, (noise(i, 8) - 0.5) * 0.7 * size
		add(at, "Trail" .. n, CFrame.lookAt((plan.Frame * CFrame.new(side, y + 2.2 + low, -q)).Position, ahead + Vector3.new(0, low, 0)), 1)
		q += (if phone then 1.9 else 1.05) * size * (0.7 + 0.6 * noise(i, 9))
	end
	if plan.Kind == "Wall" and plan.Pass and plan.Wall then
		local gate = plan.Frame * CFrame.new(0, 3 + height(plan.Wall, plan.Wall, plan.Rise), -plan.Wall)
		add(plan.Pass, "Plaster", gate * CFrame.new(0, 0, -0.6), 14)
		add(plan.Pass, "Plaster", gate * CFrame.new(0, 0, 0.6) * CFrame.Angles(0, math.pi, 0), 6)
	end
	-- ADAPT L-1050 : type écrit pour --!strict, même calcul
	table.sort(list, function(a: Puff, b: Puff) return a.At < b.At end)
	-- FIN ADAPT
	return list
end

-- Pièces dures : miettes du coup ("Speck"), carreaux du sol ("Tile"), morceaux de mur ("Brick", et "Edge" autour du trou), éclats de vitre ("Shard", WedgePart), trou dans le mur ("Hole", noir mat), étincelle au loin ("Star", WedgePart), pièces du retour ("Coin", cylindre d'axe X). Size : longueur, hauteur, largeur.
export type Chip = { Kind: string, At: CFrame, Size: Vector3 }
function Plan.Chips(plan: Made, t: number, eye: Vector3, phone: boolean?): { Chip }
	local list: { Chip } = {}
	local T = Plan.Times
	local contact = plan.To:Lerp(plan.Frame.Position, 0.86) + Vector3.new(0, 3.2, 0) -- la batte sur son ventre
	-- le coup : des miettes chassées dans le sens du coup, presque arrêtées pendant l'arrêt net, puis relâchées avec lui
	local y = t - T.Impact
	local free = t - T.Launch
	if y > 0 and free < 0.7 then
		for i = 1, if phone then 10 else 20 do
			local way = plan.Face * Vector3.new((noise(i, 20) - 0.5) * 2.4, (noise(i, 21) - 0.3) * 2.2, -1).Unit
			local far = 1.6 + (1.4 + 2.6 * noise(i, 22)) * (1 - math.exp(-y / 0.03)) + 0.9 * math.min(y, T.Launch - T.Impact)
			local at = contact + way * (far + (if free > 0 then 34 * (0.5 + noise(i, 23)) * free else 0)) - Vector3.new(0, if free > 0 then 40 * free * free else 0, 0)
			local s = (0.2 + 0.3 * noise(i, 24)) * (1 - smooth(free, 0.45, 0.7))
			if s > 0.03 and at.Y > plan.Frame.Position.Y + 0.1 then
				table.insert(list, { Kind = "Speck", At = CFrame.new(at) * CFrame.Angles(i + 3 * y, 2 * i + 4 * y, i), Size = Vector3.new(s, s * 0.7, s * 1.2) })
			end
		end
	end
	local body = Plan.Feet(plan, t) + Vector3.new(0, 3, 0)
	local function throw(kind: string, count: number, born: number, from: CFrame, speed: number, up: number, size: number, forward: number, seed: number)
		local y = t - born
		if y <= 0 or y > 1 then
			return
		end
		for i = 1, count do
			local a = 2 * math.pi * (i + noise(i, seed)) / count
			local v = (if forward ~= 0 then Vector3.new(math.cos(a) * speed * 0.7, math.sin(a) * speed * 0.45 + up, -forward * (0.4 + noise(i, seed + 1))) elseif kind == "Tile" then Vector3.new(math.cos(a) * speed * 0.6, up, -math.abs(math.sin(a)) * speed * 1.7) else Vector3.new(math.cos(a) * speed, up, math.sin(a) * speed)) * (0.6 + 0.7 * noise(i, seed + 2))
			local at = from * CFrame.new(v * y)
			local s = size * (0.6 + 0.8 * noise(i, seed + 3)) * (1 - smooth(y, 0.75, 1))
			local fall = at.Position - Vector3.new(0, 45 * y * y, 0)
			if kind ~= "Coin" then
				s = math.min(s, 1.4 * room(fall, eye, body))
			end
			if fall.Y > plan.Frame.Position.Y + 0.1 and s > 0.03 then
				table.insert(list, { Kind = kind, At = CFrame.new(fall) * CFrame.Angles(7 * y * noise(i, seed + 4) + i, 9 * y * noise(i, seed + 5), 0), Size = if kind == "Coin" then Vector3.new(0.16, s, s) elseif kind == "Shard" then Vector3.new(0.12, s, s * 1.3) else Vector3.new(s, s * 0.45, s * 0.8) })
			end
		end
	end
	throw("Tile", 14, T.Launch, plan.Frame + Vector3.new(0, 0.3, 0), 13, 27, 0.95, 0, 30)
	if plan.Kind == "Wall" and plan.Pass and plan.Wall then
		throw("Brick", if phone then 9 else 18, plan.Pass, plan.Frame * CFrame.new(0, 3 + height(plan.Wall, plan.Wall, plan.Rise), -plan.Wall), 13, 7, 1.5, 26, 40)
		if t >= plan.Pass and plan.Hole then -- la maçonnerie arrachée, tout autour du trou
			for i = 1, 16 do
				local a = 2 * math.pi * (i + 0.6 * noise(i, 60)) / 16
				local size = 0.9 + 0.9 * noise(i, 61)
				table.insert(list, { Kind = "Edge", At = plan.Hole * CFrame.new(math.cos(a) * (2.9 + 0.7 * noise(i, 62)), math.sin(a) * 3.5 + 0.2, 0) * CFrame.Angles(noise(i, 63) - 0.5, noise(i, 64) - 0.5, a + noise(i, 65)), Size = Vector3.new(size, size * 0.6, 1.3) })
			end
		end
	elseif plan.Kind == "Glass" and plan.Pass and plan.Wall then -- les morceaux partent avec lui
	-- ADAPT L-1050 : type écrit pour --!strict, même calcul
		throw("Shard", if phone then 12 else 24, plan.Pass, (plan :: any).Frame * CFrame.new(0, 5 + height(plan.Wall, plan.Wall, (plan :: any).Rise), -plan.Wall), 15, 5, 1.1, 30, 70)
	-- FIN ADAPT
	end
	-- le trou à sa forme, comme dans un dessin animé : six plaques sombres posées sur le mur (rien n'est percé pour de vrai)
	if plan.Hole and plan.Pass and t >= plan.Pass then
		for _, q in { { 0, 2.1, 1.5, 1.4 }, { 0, 0.4, 2.4, 2.3 }, { 1.9, 1.3, 2.3, 1.1, 38 }, { -1.9, 1.3, 2.3, 1.1, -38 }, { 0.95, -1.7, 1.15, 2.6, 18 }, { -0.95, -1.7, 1.15, 2.6, -18 } } do
			table.insert(list, { Kind = "Hole", At = plan.Hole * CFrame.new(q[1], q[2], 0) * CFrame.Angles(0, 0, math.rad(q[5] or 0)), Size = Vector3.new(q[3], q[4], 0.1) })
		end
	end
	-- l'étincelle, là où il disparaît : quatre longues pointes et quatre courtes, face à la caméra, à la taille de la distance
	local e = (t - T.Spark) / 0.32
	if e > 0 and e < 1 then
		local at = Plan.Feet(plan, T.Spark) + Vector3.new(0, 3.2, 0)
		local toward = CFrame.lookAt(at, eye)
		local size = (at - eye).Magnitude * 0.014 * math.min(e / 0.2, 1) * (1 - smooth(e, 0.4, 1))
		for i = 0, 7 do
			local long = size * (if i % 2 == 0 then 1 else 0.45)
			local wide = size * (if i % 2 == 0 then 0.13 else 0.09)
			for _, s in { 1, -1 } do -- deux coins dos à dos : une branche qui finit en pointe
				table.insert(list, { Kind = "Star", At = toward * CFrame.Angles(0, 0, math.rad(45 * i + 50 * e)) * CFrame.new(-s * wide / 2, long / 2, 0) * CFrame.Angles(math.pi / 2, 0, 0) * CFrame.Angles(0, 0, s * math.pi / 2), Size = Vector3.new(size * 0.05, wide, long) })
			end
		end
	end
	throw("Coin", 18, T.Back + 0.2, plan.Face + (plan.To + Vector3.new(0, 6.5, 0)), 8, 15, 0.75, 0, 50)
	return list
end

return Plan
