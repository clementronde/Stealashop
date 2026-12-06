--!strict
-- Guard/Notice (serveur, Cantin 06/12 : « dès que le vigile m'aperçoit dans sa lumière, il interrompt sa ronde, se tourne
-- vers moi et commence à me suivre au petit trot pendant que le ? se remplit. Je dois sentir tout de suite qu'il m'a
-- remarqué. S'il me garde en vue jusqu'au !, il lance la poursuite habituelle. Si je disparais derrière une étagère
-- avant ça, il va inspecter le dernier endroit où il m'a vu en contournant le meuble ») : module d'aide de GuardService
-- (sous-dossier : le Loader ne le démarre pas). Interrupteur Features.GuardNoticeTrot (PROD) / GuardNoticeTrotDev (DEV
-- et TEST), lu à chaque contrôle et à chaque pas (Guard/Switch, Config/LiveFeatures.Hot) ; valeurs : Config/Guards.Notice
-- (V0 Cantin 06/12). Vigile de ronde de jour, avec le braquage sous surveillance (GuardAlert et StoreStealth : une jauge
-- « ? » par joueur). Machine à états seulement (aucune instance touchée) : GuardService la nourrit à la cadence de la
-- détection (_AlertTick → _NoticeObserve) et fait tourner et trotter le vigile (_NoticeStep, pendant sa ronde).
--
-- Pas à pas (un enregistrement par vigile de jour ; il reste en ronde, état Patrol : la détection et les jauges sont
-- celles de _AlertTick, inchangées) :
--   Idle    la ronde (ou une inspection en cours).
--   Notice  dès le premier contrôle où un joueur du magasin est vu dans la lampe (sa jauge commence à monter) : la ronde
--           (ou l'inspection) s'interrompt, il s'arrête et se tourne vers lui, TurnSpeed degrés par seconde au plus,
--           ReactTime s au moins et jusqu'à lui faire face à FaceAngle près.
--   Trot    il le suit à TrotSpeed, lampe sur lui (il marche vers lui : le Humanoid garde son avant sur sa marche),
--           jusqu'à KeepDistance studs ; arrivé là, ou si son corps ne passe pas tout droit, il reste sur place tourné
--           vers lui. Cible : le joueur vu le plus proche, gardée tant qu'elle est vue.
--   Fin     jauge pleine : GuardService lance la poursuite habituelle (ChaseIntruder) et oublie tout (Reset) ;
--           plus personne de vu pendant LoseTime s : Lost, GuardService lance l'inspection du dernier endroit vu
--           (Guard/Inspect, à la marche, contournement par Guard/Nav) ; revu pendant l'inspection : Notice de nouveau.
--
-- API :
--   Notice.On() -> boolean
--   Notice.Config() -> table
--   Notice.New() -> Record
--   Notice.Observe(rec, seenAt, distanceOf, now) -> (Event?, Vector3?)
--       seenAt : où chaque joueur vu l'a été à ce contrôle ; "Begin" : il vient de remarquer rec.target ; "Lost" : perdu,
--       avec le dernier endroit vu
--   Notice.Ready(rec, look, toward, now) -> boolean   Notice : assez longtemps et tourné vers lui → Trot (rec.phase changé)
--   Notice.Turn(frame, toward, dt) -> CFrame?         `frame` tourné vers `toward` (à plat) d'au plus TurnSpeed × dt ;
--                                                     nil s'il y est déjà (à 1° près) ou sans direction
--   Notice.Reset(rec)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = (ReplicatedStorage :: any).Shared
local Guards = require(Shared.Config.Guards) :: any
local Switch = require(script.Parent.Switch) :: any

local SWITCH = "GuardNoticeTrot"
local ALIGNED = math.rad(1)

export type Phase = "Idle" | "Notice" | "Trot"
export type Event = "Begin" | "Lost"

export type Record = {
	phase: Phase,
	target: Player?,
	since: number, -- début du Notice (os.clock)
	trotAt: number, -- début du Trot
	lastSeen: Vector3?, -- dernière position vue de la cible
	lastSeenAt: number,
	holding: boolean?, -- Trot : sur place (true) ou en marche (false) ; nil : pas encore décidé
	notices: number, -- compteurs (relevé, bancs)
	trots: number,
	losts: number,
}

local Notice = {}

local function cfg(): any
	return (Guards :: any).Notice
end

function Notice.On(): boolean
	return cfg() ~= nil and Switch.On(SWITCH)
end

function Notice.Config(): any
	return cfg()
end

function Notice.New(): Record
	return {
		phase = "Idle",
		target = nil,
		since = 0,
		trotAt = 0,
		lastSeen = nil,
		lastSeenAt = 0,
		holding = nil,
		notices = 0,
		trots = 0,
		losts = 0,
	}
end

function Notice.Observe(rec: Record, seenAt: { [Player]: Vector3 }, distanceOf: { [Player]: number }, now: number): (Event?, Vector3?)
	-- La cible tant qu'elle est vue, sinon le joueur vu le plus proche.
	local target = rec.target
	local still: Vector3? = if target ~= nil then seenAt[target] else nil
	local best: Player? = if still ~= nil then target else nil
	if best == nil then
		local nearest = math.huge
		for player in seenAt do
			local distance = distanceOf[player] or math.huge
			if best == nil or distance < nearest then
				best, nearest = player, distance
			end
		end
	end
	if best ~= nil then
		rec.target = best
		rec.lastSeen = seenAt[best]
		rec.lastSeenAt = now
		if rec.phase == "Idle" then
			rec.phase = "Notice"
			rec.since = now
			rec.holding = nil
			rec.notices += 1
			return "Begin", rec.lastSeen
		end
		return nil, nil
	end
	if rec.phase ~= "Idle" and now - rec.lastSeenAt >= cfg().LoseTime then
		local corner = rec.lastSeen
		rec.phase = "Idle"
		rec.target = nil
		rec.lastSeen = nil
		rec.holding = nil
		rec.losts += 1
		return "Lost", corner
	end
	return nil, nil
end

-- Cap (radians) d'une direction à plat : 0 vers −Z, comme CFrame.Angles(0, cap, 0).
local function yawOf(v: Vector3): number
	return math.atan2(-v.X, -v.Z)
end

local function gap(look: Vector3, toward: Vector3): number?
	local target = Vector3.new(toward.X, 0, toward.Z)
	local current = Vector3.new(look.X, 0, look.Z)
	if target.Magnitude < 1e-3 or current.Magnitude < 1e-3 then
		return nil
	end
	return (yawOf(target) - yawOf(current) + math.pi) % (2 * math.pi) - math.pi
end

function Notice.Ready(rec: Record, look: Vector3, toward: Vector3, now: number): boolean
	if rec.phase ~= "Notice" then
		return false
	end
	local c = cfg()
	if now - rec.since < c.ReactTime then
		return false
	end
	local diff = gap(look, toward)
	if diff ~= nil and math.abs(diff) > math.rad(c.FaceAngle) then
		return false
	end
	rec.phase = "Trot"
	rec.trotAt = now
	rec.holding = nil
	rec.trots += 1
	return true
end

function Notice.Turn(frame: CFrame, toward: Vector3, dt: number): CFrame?
	local look = frame.LookVector
	local diff = gap(look, toward)
	if diff == nil or math.abs(diff) <= ALIGNED then
		return nil
	end
	local stepMax = math.rad(cfg().TurnSpeed) * math.max(dt, 0)
	local yaw = yawOf(Vector3.new(look.X, 0, look.Z)) + math.clamp(diff, -stepMax, stepMax)
	local position = frame.Position
	return CFrame.lookAt(position, position + Vector3.new(-math.sin(yaw), 0, -math.cos(yaw)))
end

function Notice.Reset(rec: Record)
	rec.phase = "Idle"
	rec.target = nil
	rec.lastSeen = nil
	rec.holding = nil
end

return Notice
