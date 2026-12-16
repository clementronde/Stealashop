--!strict
-- ChaseIntercept (partagé, Cantin 07/12 : « quand je fais demi-tour, je veux qu'il vienne à ma rencontre […] si je reviens
-- légèrement sur sa gauche, je veux le voir faire les quelques pas de côté qui me ferment le passage […] un crochet assez
-- large pour le contourner doit rester une vraie esquive ») : le calcul de l'interception d'un voleur qui revient vers
-- son vigile en poursuite V3. Interrupteur Features.ChaseIntercept (PROD) / ChaseInterceptDev (DEV et TEST), lu à chaque
-- appel (Shared/LiveFeatures) ; valeurs et règle complète : Config/Chase.Intercept (V0 Cantin 07/12).
--
-- Le même calcul des deux côtés, pour que le joueur voie ce que le serveur juge :
--   - serveur (Guard/Intercept, GuardService) : avec la position et la course REÇUES du voleur et la place où ce joueur
--     voyait le vigile (Guard/ClientView.Seen) ; le pas de côté déplace la place jugée par les règles de capture ;
--   - client du joueur poursuivi (GuardViewController) : avec sa position et sa course à lui, et l'image du vigile ;
--     le pas de côté déplace l'image (affichage seulement : rien n'est envoyé au serveur, qui décide seul).
-- Calculs seulement (vecteurs à plat) ; seul HalfWidth lit un modèle.
--
-- API :
--   ChaseIntercept.On() -> boolean
--   ChaseIntercept.Config() -> table?
--   ChaseIntercept.New() -> State
--   ChaseIntercept.Coming(cfg, thief, velocity, walk, guard) -> (boolean, number, number)
--       le voleur revient-il vers le vigile ? puis l'angle (degrés) entre sa course et la droite voleur → vigile, et sa
--       vitesse à plat
--   ChaseIntercept.Step(state, cfg, now, dt, thief, velocity, walk, guard, block?) -> (Vector3, string?)
--       un pas : état de l'interception et pas de côté (écart à ajouter à la place du vigile, à plat). Événement :
--       "Seen" (il revient), "Confirmed" (interception), "Released" (finie) ou nil. `block(from, to) -> number?` : part
--       du segment libre avant un mur (nil : libre).
--   ChaseIntercept.Miss(thief, velocity, guard) -> (number, number)
--       écart de côté entre la course du voleur et `guard`, et distance le long de sa course jusqu'à son travers
--   ChaseIntercept.Touch(before, after, front, side) -> (boolean, number)
--       contact au croisement : `before` et `after` = écart voleur − vigile au pas d'avant et à celui-ci ; portée `front`
--       le long du mouvement relatif et `side` en travers (ellipse) ; rend aussi la distance au plus près
--   ChaseIntercept.Aim(cfg, guard, forward, speed, estimate, velocity) -> Vector3
--       point de rendez-vous du vrai vigile, borné (jamais derrière lui, jamais plus loin que ce qu'il atteint)
--   ChaseIntercept.SideReach(cfg, half, front) -> number     portée d'épaule pour un vigile de demi-largeur `half`
--   ChaseIntercept.HalfWidth(model, cfg) -> number           demi-largeur du vigile, bras compris
-- Voleur à l'arrêt (Features.ChaseStopCatch, Config/Chase.StopCatch ; serveur : Guard/StopCatch) :
--   ChaseIntercept.StopOn() -> boolean
--   ChaseIntercept.Lag(ping) -> number                       retard compensé (s), le calcul de Guard/ClientView.Lag
--   ChaseIntercept.Committed(stillFor, distance, reach, closing, ping) -> boolean
--       chez le joueur à l'arrêt : sa capture est-elle déjà jouée (image du vigile bientôt à portée) ?

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = (ReplicatedStorage :: any).Shared
local Chase = require(Shared.Config.Chase) :: any
local LiveFeatures = require(Shared.LiveFeatures) :: any

local SWITCH = "ChaseIntercept"
local STOP_SWITCH = "ChaseStopCatch"

export type State = {
	comingSince: number?, -- depuis quand il revient vers le vigile (nil : il ne revient pas)
	awaySince: number?, -- interception en cours : depuis quand il ne revient plus
	active: boolean,
	startedAt: number, -- confirmation (0 hors interception)
	seenAt: number, -- première image où il revenait (0 hors interception)
	offX: number, -- pas de côté (studs, à plat)
	offZ: number,
	angle: number, -- relevé : dernier angle entre sa course et la droite vers le vigile (degrés)
	miss: number, -- relevé : dernier écart de côté de sa course à la place du vigile, sans pas de côté (studs)
	along: number, -- relevé : distance le long de sa course jusqu'au travers du vigile (négatif : passé)
}

local ChaseIntercept = {}

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function positive(value: any): boolean
	return type(value) == "number" and value > 0 and value < math.huge
end

function ChaseIntercept.Config(): any
	return Chase.Intercept
end

function ChaseIntercept.On(): boolean
	return type(Chase.Intercept) == "table" and LiveFeatures.On(SWITCH) == true
end

function ChaseIntercept.New(): State
	return { active = false, startedAt = 0, seenAt = 0, offX = 0, offZ = 0, angle = 180, miss = 0, along = 0 }
end

-- Cantin 07/12 (Features.ChaseStopCatch, Config/Chase.StopCatch) : la capture d'un voleur à l'arrêt au contact affiché.
function ChaseIntercept.StopOn(): boolean
	return type(Chase.StopCatch) == "table" and LiveFeatures.On(STOP_SWITCH) == true
end

-- Retard compensé (s) pour un ping `ping` (GetNetworkPing, s ; × Chase.LagPingFactor : 2, ou 1 avec Features.ChasePingRoundTrip,
-- T-116) : le calcul de Guard/ClientView.Lag.
function ChaseIntercept.Lag(ping: number): number
	local cfg = Chase.ClientView
	local base = if positive(cfg.BaseSeconds) then cfg.BaseSeconds else 0
	local network = if positive(ping) and positive(Chase.LagPingFactor) then ping * Chase.LagPingFactor else 0
	return math.min(base + network, if positive(cfg.MaxSeconds) then cfg.MaxSeconds else math.huge)
end

-- Client du joueur poursuivi, à l'arrêt depuis `stillFor` s, image du vigile à `distance` studs qui approche à `closing`
-- studs/s : sa capture est-elle déjà jouée ? Le serveur la décide (Guard/StopCatch.Touch) sur ce qu'il reçoit, c'est-à-dire
-- l'état du joueur Lag − DisplaySeconds s avant que l'image arrive à `reach` studs de lui : dès ce moment, le client
-- retient sa marche (GuardViewController), pour que repartir au dernier instant ne se voie pas « attrapé de loin ».
function ChaseIntercept.Committed(stillFor: number, distance: number, reach: number, closing: number, ping: number): boolean
	local cfg = Chase.StopCatch
	if type(cfg) ~= "table" or stillFor < cfg.StillSeconds or not positive(closing) then
		return false
	end
	local display = Chase.ClientView.DisplaySeconds
	local lead = math.max(ChaseIntercept.Lag(ping) - (if positive(display) then display else 0), 0)
	return distance - reach <= closing * lead
end

function ChaseIntercept.Coming(cfg: any, thief: Vector3, velocity: Vector3, walk: number, guard: Vector3): (boolean, number, number)
	local v = flat(velocity)
	local speed = v.Magnitude
	local toward = flat(guard - thief)
	local distance = toward.Magnitude
	if speed ~= speed or speed < 1e-3 or distance < 1e-3 then
		return false, 180, if speed == speed then speed else 0
	end
	local angle = math.deg(math.acos(math.clamp(v:Dot(toward) / (speed * distance), -1, 1)))
	local still = Chase.ClientView.StillSpeed
	local least = math.max(if positive(still) then still else 0, cfg.MinSpeedShare * (if positive(walk) then walk else 0))
	return speed >= least and angle <= cfg.TurnAngle, angle, speed
end

function ChaseIntercept.Miss(thief: Vector3, velocity: Vector3, guard: Vector3): (number, number)
	local v = flat(velocity)
	local speed = v.Magnitude
	local rel = flat(guard - thief)
	if speed ~= speed or speed < 1e-3 then
		return rel.Magnitude, 0
	end
	local along = rel:Dot(v) / speed
	return (rel - v * (along / speed)).Magnitude, along
end

function ChaseIntercept.Step(
	state: State,
	cfg: any,
	now: number,
	dt: number,
	thief: Vector3,
	velocity: Vector3,
	walk: number,
	guard: Vector3,
	block: ((from: Vector3, to: Vector3) -> number?)?
): (Vector3, string?)
	local coming, angle, speed = ChaseIntercept.Coming(cfg, thief, velocity, walk, guard)
	state.angle = angle
	local event: string? = nil
	if coming then
		state.awaySince = nil
		if state.comingSince == nil then
			state.comingSince = now
			if not state.active then
				state.seenAt = now
				event = "Seen"
			end
		end
		if not state.active and now - (state.comingSince :: number) >= cfg.ConfirmSeconds then
			state.active = true
			state.startedAt = now
			event = "Confirmed"
		end
	elseif state.active then
		local since = state.awaySince
		if since == nil then
			state.awaySince = now
			since = now
		end
		if now - (since :: number) >= cfg.ReleaseSeconds then
			state.active = false
			state.comingSince = nil
			state.awaySince = nil
			state.startedAt = 0
			state.seenAt = 0
			event = "Released"
		end
	else
		state.comingSince = nil
	end
	-- Pas de côté visé : de la place du vigile vers la course du voleur, de l'écart de côté, SideStepMax au plus.
	local tx, tz = 0, 0
	local hold = false -- le pas de côté ne bouge plus (voleur au contact, arrêté ou déjà passé)
	if state.active then
		local v = flat(velocity)
		local rel = flat(guard - thief)
		local here = Vector3.new(guard.X + state.offX, thief.Y, guard.Z + state.offZ)
		if speed < 1e-3 or flat(here - thief).Magnitude <= cfg.FreezeGap then
			hold = true
		else
			local along = rel:Dot(v) / speed
			local side = rel - v * (along / speed) -- de sa course vers le vigile
			local miss = side.Magnitude
			state.miss = miss
			state.along = along
			if along <= 0 then
				hold = true -- il est passé : le pas de côté reste où il est jusqu'à la fin de l'interception
			elseif miss > 1e-3 then
				local reach = math.min(miss, cfg.SideStepMax)
				tx, tz = -side.X / miss * reach, -side.Z / miss * reach
				if block ~= nil then
					local from = Vector3.new(guard.X, guard.Y, guard.Z)
					local free = block(from, Vector3.new(guard.X + tx, guard.Y, guard.Z + tz))
					if free ~= nil then
						local kept = math.max(free * reach - cfg.WallMargin, 0)
						tx, tz = tx / reach * kept, tz / reach * kept
					end
				end
			end
		end
	end
	if not hold then
		local dx, dz = tx - state.offX, tz - state.offZ
		local gap = math.sqrt(dx * dx + dz * dz)
		local step = cfg.SideSpeed * math.max(dt, 0)
		if gap <= step or gap < 1e-6 then
			state.offX, state.offZ = tx, tz
		else
			state.offX += dx / gap * step
			state.offZ += dz / gap * step
		end
	end
	return Vector3.new(state.offX, 0, state.offZ), event
end

function ChaseIntercept.Touch(before: Vector3, after: Vector3, front: number, side: number): (boolean, number)
	local bx, bz = before.X, before.Z
	local mx, mz = after.X - bx, after.Z - bz
	local length = math.sqrt(mx * mx + mz * mz)
	local reachSide = math.max(side, front)
	if length < 1e-6 then
		-- Aucun mouvement relatif : le relevé seul, à la portée de face.
		local distance = math.sqrt(after.X * after.X + after.Z * after.Z)
		return distance <= front, distance
	end
	local ux, uz = mx / length, mz / length
	local l0 = bx * ux + bz * uz -- le long du mouvement relatif
	local l1 = l0 + length
	local across = math.abs(bx * uz - bz * ux) -- en travers : constant sur le segment
	local nearest = if l0 <= 0 and l1 >= 0 then across else math.sqrt(across * across + math.min(math.abs(l0), math.abs(l1)) ^ 2)
	if across > reachSide then
		return false, nearest
	end
	local half = front * math.sqrt(math.max(1 - (across / reachSide) ^ 2, 0))
	return l0 <= half and l1 >= -half, nearest
end

function ChaseIntercept.Aim(cfg: any, guard: Vector3, forward: Vector3, speed: number, estimate: Vector3, velocity: Vector3): Vector3
	local v = flat(velocity)
	local offset = flat(estimate - guard)
	local vv = v:Dot(v)
	local meet: Vector3? = nil
	if vv > 1e-6 and positive(speed) then
		-- Rendez-vous : le plus petit t > 0 tel que |offset + v·t| = speed·t.
		local a = vv - speed * speed
		local b = 2 * offset:Dot(v)
		local c = offset:Dot(offset)
		local t: number? = nil
		if math.abs(a) < 1e-6 then
			t = if b < 0 then -c / b else nil
		else
			local d = b * b - 4 * a * c
			if d >= 0 then
				local root = math.sqrt(d)
				local t1, t2 = (-b - root) / (2 * a), (-b + root) / (2 * a)
				local low, high = math.min(t1, t2), math.max(t1, t2)
				t = if low > 0 then low elseif high > 0 then high else nil
			end
		end
		if t ~= nil and t == t then
			meet = offset + v * math.min(t, cfg.AimMaxSeconds)
		else
			-- Pas de rendez-vous (voleur plus rapide, ou déjà passé) : vers le point de sa course le plus près du vigile,
			-- de ce que le vigile parcourt avant qu'il y soit.
			local tca = math.max(-offset:Dot(v) / vv, 0)
			local nearest = offset + v * tca
			local far = nearest.Magnitude
			meet = if far > 1e-6 then nearest * (math.min(far, speed * tca) / far) else Vector3.zero
		end
	end
	if meet == nil then
		return guard
	end
	-- Jamais derrière lui : la part en arrière est retirée (il reste le pas de côté, ou rien : il reste sur place).
	local f = flat(forward)
	if f.Magnitude > 1e-3 then
		local unit = f.Unit
		local ahead = (meet :: Vector3):Dot(unit)
		if ahead < 0 then
			meet = (meet :: Vector3) - unit * ahead
		end
	end
	return Vector3.new(guard.X + (meet :: Vector3).X, guard.Y, guard.Z + (meet :: Vector3).Z)
end

function ChaseIntercept.SideReach(cfg: any, half: number, front: number): number
	local most = if positive(cfg.SideReachMax) then math.max(cfg.SideReachMax, front) else math.huge
	return math.clamp(half + cfg.ThiefHalfWidth, front, most)
end

-- Demi-largeur du vigile, bras compris : torse ÷ 2 + un bras (tailles des pièces, quelle que soit la pose) ; sans ces
-- pièces : GuardHalfWidth × l'échelle du modèle.
function ChaseIntercept.HalfWidth(model: Instance, cfg: any): number
	local function part(names: { string }): BasePart?
		for _, name in names do
			local found = model:FindFirstChild(name, true)
			if found and found:IsA("BasePart") then
				return found
			end
		end
		return nil
	end
	local torso = part({ "UpperTorso", "Torso" })
	local arm = part({ "RightUpperArm", "LeftUpperArm", "Right Arm", "Left Arm" })
	if torso and arm then
		return torso.Size.X / 2 + arm.Size.X
	end
	local ok, scale = pcall(function(): number
		return (model :: any):GetScale()
	end)
	return cfg.GuardHalfWidth * (if ok and positive(scale) then scale else 1)
end

return ChaseIntercept
