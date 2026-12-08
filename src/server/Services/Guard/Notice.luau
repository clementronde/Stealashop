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
-- Cantin 07/12 soir (« le vigile qui fait la ronde doit courir 2 fois plus vite quand on est repéré et doit tenir la course
-- 2 fois plus longtemps ; […] tu te fais courser jusqu'à ce que tu sortes de 2× la zone du cône, en prenant toujours en
-- compte que si tu es derrière une ligne de vue, ça coupe », puis « mets un temps de 1,5 s quand tu es caché avant qu'il
-- s'enlève du mode poursuite, pareil quand tu sors de 70 studs de portée ») : Features.GuardNoticeTrot2x (PROD) /
-- GuardNoticeTrot2xDev (DEV et TEST), avec GuardNoticeTrot, lu à chaque contrôle ; valeurs Trot2x… de Config/Guards.Notice.
--   - trot à Trot2xSpeed (Notice.Config().TrotSpeed, lu par GuardService au départ du trot) ;
--   - la cible déjà repérée reste suivie hors du cône de la lampe tant qu'elle est dans la zone de suivi (Trot2xRange
--     studs, demi-angle Trot2xAngle autour de l'avant, depuis la lentille, en 3D comme le cône) ET en ligne de vue (les
--     trois rayons de la détection, donnés par GuardService) : Notice.Follow, appelé par GuardService._AlertTick pour un
--     joueur du magasin contrôlé et pas vu dans le cône ; un joueur que le contrôle ne compte pas (sorti du magasin et
--     de son seuil, cinématique, grâce, tutoriel) n'est pas suivi, comme avant ;
--   - il ne la lâche (Lost) qu'après Trot2xLoseTime s continues sans la voir ni la suivre ; revue ou suivie avant : le
--     suivi continue sans interruption (pendant ce temps, il va vers la dernière position vue, comme avant).
-- Cantin 08/12 (Features.GuardLostSearch / GuardLostSearchDev, avec Guard/StoreRun) : la cible est lâchée (Lost) après
-- Guards.Search.LoseTime s sans la voir ni la suivre (au lieu de LoseTime ou Trot2xLoseTime) : GuardService la fait alors
-- courir au dernier endroit vu ; rec.seen dit si la cible a été vue (ou suivie) au dernier contrôle (lu par la course de
-- Features.GuardStoreCatch). Coupé : le délai d'avant, exactement.
-- Rien d'autre ne change : le repérage (Begin) demande toujours un joueur vu dans le cône ; la jauge, sa portée, son angle
-- et la poursuite au « ! » restent ceux de Guard/DayAlert et de GuardService. Coupé : exactement le code du 06/12.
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
--   Notice.Resume(rec, now)                           Cantin 08/12 (GuardLostSearch) : revu pendant la recherche, Trot tout de suite
--   Notice.Fast() -> boolean                          Features.GuardNoticeTrot2x allumé (et ses quatre valeurs présentes)
--   Notice.LoseTime() -> number                       Trot2xLoseTime allumé, sinon LoseTime ; Cantin 08/12 (Features.GuardLostSearch) :
--                                                     Guards.Search.LoseTime avant les deux
--   Notice.InZone(look, offset) -> boolean            `offset` (de la lentille au joueur) dans la zone de suivi
--   Notice.Follow(rec, look, offset, at, now, sees, ...) -> boolean
--       la cible de rec (c'est l'appelant qui dit que ce joueur est rec.target), pas vue dans le cône à ce contrôle : dans
--       la zone de suivi et sees(...) vrai → suivie en `at` ; lu par le Notice.Observe du même contrôle (même `now`)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = (ReplicatedStorage :: any).Shared
local Guards = require(Shared.Config.Guards) :: any
local Switch = require(script.Parent.Switch) :: any

local SWITCH = "GuardNoticeTrot"
local FAST_SWITCH = "GuardNoticeTrot2x" -- Cantin 07/12 soir : trot deux fois plus rapide, zone de suivi, Trot2xLoseTime
local SEARCH_SWITCH = "GuardLostSearch" -- Cantin 08/12 : perdu de vue Guards.Search.LoseTime s, il court au dernier endroit vu (Guard/StoreRun)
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
	fast: boolean, -- GuardNoticeTrot2x au dernier Observe (lu par Guard/Readable)
	followAt: Vector3?, -- GuardNoticeTrot2x : où la cible est suivie hors du cône, au contrôle followNow (Follow)
	followNow: number,
	notices: number, -- compteurs (relevé, bancs)
	trots: number,
	losts: number,
	follows: number, -- contrôles où la cible a été suivie hors du cône
	seen: boolean, -- Cantin 08/12 (Guard/StoreRun) : la cible a été vue (ou suivie) au dernier contrôle
}

local Notice = {}

local function cfg(): any
	return (Guards :: any).Notice
end

function Notice.On(): boolean
	return cfg() ~= nil and Switch.On(SWITCH)
end

-- Cantin 07/12 soir (Features.GuardNoticeTrot2x / GuardNoticeTrot2xDev, lu à chaque appel).
function Notice.Fast(): boolean
	local c = cfg()
	return c ~= nil
		and type(c.Trot2xSpeed) == "number"
		and type(c.Trot2xRange) == "number"
		and type(c.Trot2xAngle) == "number"
		and type(c.Trot2xLoseTime) == "number"
		and Switch.On(FAST_SWITCH)
end

-- Les réglages lus par GuardService : ceux de Config/Guards.Notice ; GuardNoticeTrot2x allumé, TrotSpeed et LoseTime sont
-- Trot2xSpeed et Trot2xLoseTime, le reste inchangé.
local fastView: any = setmetatable({}, {
	__index = function(_, key: any): any
		local c = cfg()
		if key == "TrotSpeed" then
			return c.Trot2xSpeed
		elseif key == "LoseTime" then
			return c.Trot2xLoseTime
		end
		return c[key]
	end,
})

function Notice.Config(): any
	return if Notice.Fast() then fastView else cfg()
end

function Notice.LoseTime(): number
	local c = cfg()
	local search = (Guards :: any).Search
	if type(search) == "table" and type(search.LoseTime) == "number" and Switch.On(SEARCH_SWITCH) then
		return search.LoseTime -- Cantin 08/12 (Features.GuardLostSearch)
	end
	return if Notice.Fast() then c.Trot2xLoseTime else c.LoseTime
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
		fast = false,
		followAt = nil,
		followNow = 0,
		notices = 0,
		trots = 0,
		losts = 0,
		follows = 0,
		seen = false,
	}
end

-- Zone de suivi (GuardNoticeTrot2x) : à Trot2xRange studs au plus de la lentille, dans le demi-angle Trot2xAngle autour de
-- son avant, en 3D comme le cône de la lampe (Guard/DayAlert.InCone, braquage sous surveillance) ; sans marge.
function Notice.InZone(look: Vector3, offset: Vector3): boolean
	local c = cfg()
	if offset.Magnitude > c.Trot2xRange then
		return false
	end
	if look.Magnitude < 1e-3 or offset.Magnitude < 1e-3 then
		return true
	end
	return look.Unit:Dot(offset.Unit) >= math.cos(math.rad(math.clamp(c.Trot2xAngle, 0, 180)))
end

function Notice.Follow(rec: Record, look: Vector3, offset: Vector3, at: Vector3, now: number, sees: (...any) -> any, ...: any): boolean
	if rec.phase == "Idle" or rec.target == nil or not Notice.Fast() or not Notice.InZone(look, offset) or sees(...) ~= true then
		return false
	end
	rec.followAt = at
	rec.followNow = now
	rec.follows += 1
	return true
end

function Notice.Observe(rec: Record, seenAt: { [Player]: Vector3 }, distanceOf: { [Player]: number }, now: number): (Event?, Vector3?)
	-- La cible tant qu'elle est vue, sinon le joueur vu le plus proche.
	local target = rec.target
	local still: Vector3? = if target ~= nil then seenAt[target] else nil
	-- GuardNoticeTrot2x : la cible pas vue dans le cône mais suivie à ce contrôle (Follow) reste la cible.
	local fast = Notice.Fast()
	rec.fast = fast
	if still == nil and fast and target ~= nil and rec.followNow == now then
		still = rec.followAt
	end
	rec.followAt = nil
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
	rec.seen = best ~= nil
	if best ~= nil then
		rec.target = best
		rec.lastSeen = if still ~= nil then still else seenAt[best]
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
	if rec.phase ~= "Idle" and now - rec.lastSeenAt >= Notice.LoseTime() then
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

-- Cantin 08/12 (Features.GuardLostSearch, Guard/StoreRun) : revu pendant la recherche : il reprend aussitôt sa course
-- (Trot), sans s'arrêter pour se tourner (pas de Notice).
function Notice.Resume(rec: Record, now: number)
	rec.phase = "Trot"
	rec.trotAt = now
	rec.holding = nil
	rec.trots += 1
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
	rec.followAt = nil
end

return Notice
