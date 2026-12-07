--!strict
-- Guard/Intercept (serveur, Cantin 07/12 : « quand je fais demi-tour, je veux qu'il vienne à ma rencontre […] il doit
-- réagir dès que mon changement de direction est confirmé, avancer vers l'endroit où nos trajectoires vont se croiser et
-- m'attraper au passage ») : module d'aide de GuardService (sous-dossier : le Loader ne le démarre pas). Interrupteur
-- Features.ChaseIntercept (PROD) / ChaseInterceptDev (DEV et TEST), lu à chaque pas ; valeurs et règle complète :
-- Config/Chase.Intercept (V0 Cantin 07/12) ; calcul : Shared/ChaseIntercept (le même que l'image du vigile chez le
-- joueur poursuivi, GuardViewController). Poursuite V3 du vigile de magasin de jour seulement (GuardService._InterceptOn).
--
-- À chaque pas de poursuite, GuardService donne la position et la course reçues du voleur et la place où ce joueur
-- voyait le vigile (Guard/ClientView.Seen). Ce module tient l'état de l'interception par vigile et rend :
--   Seen      la place que les règles de capture jugent : la place vue + le pas de côté vers la course du voleur ;
--   Pending   il revient, demi-tour pas encore confirmé (ConfirmSeconds) : GuardService garde le point visé et la
--             vitesse du vigile tels quels ;
--   Active    interception en cours (demi-tour confirmé, croisement pas encore fini) : GuardService compte alors le
--             voleur « qui revient » dans la loi de vitesse et vise le point de rendez-vous (Aim) ;
--   SideReach la portée d'épaule du croisement, d'après le corps du vigile (GuardService._LawCross) ;
--   Held      le voleur arrêté contre le corps du vigile (retenu par son client au contact de l'image) est attrapé ;
--   Aim       le point de rendez-vous du vrai vigile, devant lui, hors zone safe et sans mur.
-- Relevé [ChaseLog] (Guard/ChaseLog, attribut ChaseLog du Workspace) : demi-tour vu, confirmé, point visé, croisement.
-- Interrupteur coupé et relevé allumé (Watching) : Seen et Aim tournent pour écrire ce que fait la poursuite d'avant,
-- sans rien changer (place jugée, vitesse et visée intactes).
--
-- API (guard : la table Guard de GuardService) :
--   Intercept.On() -> boolean
--   Intercept.Watching() -> boolean                                         relevé [ChaseLog] allumé
--   Intercept.Seen(guard, player, targetRoot, targetHumanoid, seenAt, now, params) -> (Vector3, string?)
--   Intercept.Pending(guard) -> boolean
--   Intercept.Active(guard) -> boolean
--   Intercept.Front() -> number                                             portée de face (portée de contact)
--   Intercept.SideReach(guard, front) -> number
--   Intercept.Half(guard) -> number                                         demi-largeur mesurée du vigile (relevé)
--   Intercept.Held(guard, targetRoot, judged, front) -> boolean
--   Intercept.Touch(before, after, front, side) -> (boolean, number)        Shared/ChaseIntercept.Touch
--   Intercept.Aim(guard, targetAt, targetRoot, targetHumanoid, oldAim, safe, clear) -> Vector3?   nil : la visée d'avant
--   Intercept.Crossed(guard, player, how, now)                              capture décidée pendant l'interception (relevé)
--   Intercept.Info(guard) -> Info?                                          relevé de l'interception en cours (bancs, journal)
--   Intercept.Reset(guard, player?, now?)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local Balance = require(Shared.Config.Balance) :: any
local Chase = require(Shared.Config.Chase) :: any
local CatchReach = require(Shared.CatchReach) :: any
local ChaseIntercept = require(Shared.ChaseIntercept) :: any

-- Relevé temporaire [ChaseLog] : chargé s'il est là (faux arbres des bancs plus anciens : sans).
local ChaseLog: any = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).ChaseLog)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any

local MAX_STEP = 0.1 -- pas compté au plus (s) : image longue ou reprise de poursuite

-- Relevé d'une interception (une par demi-tour confirmé).
export type Info = {
	seenAt: number, -- os.clock : première image où le voleur revenait
	confirmedAt: number,
	angle: number, -- à la confirmation (degrés)
	speed: number, -- course du voleur à la confirmation
	distance: number, -- voleur → vigile vu, à la confirmation
	miss: number, -- écart de côté de sa course à la place vue, à la confirmation
	estimateAhead: number?, -- position estimée du voleur le long de l'avant du vrai vigile (négatif : derrière lui)
	oldAimAhead: number?, -- point visé d'avant (sans interception), le long de l'avant du vigile
	aimAhead: number?, -- point de rendez-vous, le long de l'avant du vigile
	aimDistance: number?, -- du vigile au point de rendez-vous
	aim: Vector3?,
	nearest: number, -- distance au plus près entre le voleur et la place jugée (avec pas de côté)
	nearestSeen: number, -- la même sans pas de côté
	stepMax: number, -- plus grand pas de côté fait
	caught: boolean,
	how: string?,
}

type Rec = {
	state: any,
	at: number?,
	half: number?,
	dir: Vector3?, -- dernière course du voleur pendant qu'il revenait (unitaire, à plat) : axe du corps à corps (Held)
	front: Vector3?, -- avant du vigile quand le voleur s'est mis à revenir (à plat)
	info: Info?,
	last: Info?, -- la dernière interception finie (bancs)
}

local Intercept = {}

local recs: { [any]: Rec } = setmetatable({}, { __mode = "k" }) :: any

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function recOf(guard: any): Rec
	local key = guard.model
	local rec = recs[key]
	if rec == nil then
		local fresh: Rec = { state = ChaseIntercept.New() }
		recs[key] = fresh
		rec = fresh
	end
	return rec :: Rec
end

function Intercept.On(): boolean
	return ChaseIntercept.On()
end

-- Relevé [ChaseLog] allumé : interrupteur coupé, GuardService appelle quand même Seen et Aim, qui écrivent le demi-tour,
-- le point visé et le croisement de la poursuite d'avant sans rien changer (place jugée, vitesse et visée intactes).
function Intercept.Watching(): boolean
	return type(ChaseIntercept.Config()) == "table" and ChaseLog ~= nil and ChaseLog.On() == true
end

-- Course reçue du voleur, à plat, bornée à la marche que le serveur lui donne (une poussée ne compte pas).
local function course(targetRoot: BasePart, targetHumanoid: Humanoid): (Vector3, number)
	local velocity = flat(targetRoot.AssemblyLinearVelocity)
	local speed = velocity.Magnitude
	local walk = targetHumanoid.WalkSpeed
	if speed ~= speed or walk ~= walk or walk <= 0 then
		return Vector3.zero, 0
	end
	return if speed > walk then velocity * (walk / speed) else velocity, walk
end

local function logOn(): any
	return if ChaseLog ~= nil and ChaseLog.On() then ChaseLog else nil
end

function Intercept.Seen(guard: any, player: Player, targetRoot: BasePart, targetHumanoid: Humanoid, seenAt: Vector3, now: number, params: RaycastParams): (Vector3, string?)
	local cfg = ChaseIntercept.Config()
	local rec = recOf(guard)
	local last = rec.at
	rec.at = now
	local dt = if last ~= nil then math.clamp(now - last, 0, MAX_STEP) else 0
	local velocity, walk = course(targetRoot, targetHumanoid)
	local thief = targetRoot.Position
	local block = function(from: Vector3, to: Vector3): number?
		local direction = to - from
		local length = direction.Magnitude
		if length < 1e-3 then
			return nil
		end
		local hit = Workspace:Raycast(from, direction, params)
		return if hit then math.clamp((hit.Position - from).Magnitude / length, 0, 1) else nil
	end
	local on = ChaseIntercept.On()
	local offset: Vector3, event: string? = ChaseIntercept.Step(rec.state, cfg, now, dt, thief, velocity, walk, seenAt, block)
	if not on then
		offset = Vector3.zero -- coupé : le relevé seulement, la place jugée ne bouge pas
	end
	local ghost = seenAt + offset
	local state = rec.state
	if state.comingSince ~= nil and velocity.Magnitude > 1e-3 then
		rec.dir = velocity.Unit
	end
	if event == "Seen" then
		-- L'avant du vigile au moment où le voleur se met à revenir (sa course s'il court, sinon l'avant de son
		-- HumanoidRootPart) : gardé pour toute l'interception (« devant lui », « derrière lui »).
		local root: BasePart = guard.root
		local moving = flat(root.AssemblyLinearVelocity)
		rec.front = if moving.Magnitude > 1 then moving.Unit else flat(root.CFrame.LookVector)
	end
	local log = logOn()
	if log then
		log.Near(guard, player, flat(seenAt - thief).Magnitude, state.angle, velocity.Magnitude, state.active == true, now)
	end
	if event == "Confirmed" then
		local info: Info = {
			seenAt = state.seenAt,
			confirmedAt = now,
			angle = state.angle,
			speed = velocity.Magnitude,
			distance = flat(seenAt - thief).Magnitude,
			miss = (ChaseIntercept.Miss(thief, velocity, seenAt)),
			nearest = math.huge,
			nearestSeen = math.huge,
			stepMax = 0,
			caught = false,
		}
		rec.info = info
		if log then
			log.Turn(guard, player, info, cfg, now)
		end
	elseif event == "Seen" and log then
		log.TurnSeen(guard, player, state.angle, velocity.Magnitude, flat(seenAt - thief).Magnitude, now)
	end
	local info = rec.info
	if info ~= nil then
		info.nearest = math.min(info.nearest, flat(thief - ghost).Magnitude)
		info.nearestSeen = math.min(info.nearestSeen, flat(thief - seenAt).Magnitude)
		info.stepMax = math.max(info.stepMax, offset.Magnitude)
		if log then
			log.Step(guard, player, thief, velocity, seenAt, ghost, now)
		end
		if event == "Released" then
			rec.info = nil
			rec.last = info
			if log then
				log.Cross(guard, player, info, Intercept.SideReach(guard, Intercept.Front()), now)
			end
		end
	end
	return ghost, if on then event else nil
end

-- Portée de face du croisement : la portée de contact (Chase.ClientView.ContactReach), sinon la portée du vigile de jour.
function Intercept.Front(): number
	local reach = Chase.ClientView.ContactReach
	if type(reach) == "number" and reach > 0 then
		return reach
	end
	return Balance.Guard.CatchDistance
end

function Intercept.Active(guard: any): boolean
	local rec = recs[guard.model]
	return rec ~= nil and rec.state.active == true and ChaseIntercept.On()
end

-- Le voleur revient vers le vigile, interception pas encore confirmée (au plus ConfirmSeconds s) : GuardService garde
-- alors le point visé et la vitesse du vigile tels quels (ni retournement vers la position estimée, ni retombée à la
-- base), le temps de savoir si c'est un demi-tour.
function Intercept.Pending(guard: any): boolean
	local rec = recs[guard.model]
	return rec ~= nil and rec.state.active ~= true and rec.state.comingSince ~= nil and ChaseIntercept.On()
end

-- Pendant une interception, le voleur est-il arrêté contre le corps du vigile ? Son client retient sa marche au contact de
-- l'image (Chase.V3.ContactHold : de face à ContactHold.Reach ; à l'épaule à la portée d'épaule + HoldSlack). Arrêté dans
-- la forme du corps le long de sa dernière course (de face : `front`, inchangée ; à l'épaule : la portée d'épaule + 2 ×
-- HoldSlack), il est attrapé : sans cela il resterait retenu sans capture. `judged` : la place jugée (place vue + pas de
-- côté). Hors interception, voleur qui avance ou coupé : false.
function Intercept.Held(guard: any, targetRoot: BasePart, judged: Vector3, front: number): boolean
	if not Intercept.Active(guard) then
		return false
	end
	local still = Chase.ClientView.StillSpeed
	if flat(targetRoot.AssemblyLinearVelocity).Magnitude >= (if type(still) == "number" and still > 0 then still else 0) then
		return false
	end
	local rec = recs[guard.model]
	local dir = if rec then rec.dir else nil
	if dir == nil then
		return false
	end
	local side = Intercept.SideReach(guard, front) + 2 * ChaseIntercept.Config().HoldSlack
	if not CatchReach.InRange(judged, targetRoot.Position, side) then
		return false
	end
	local offset = flat(targetRoot.Position - judged)
	local along = offset:Dot(dir)
	local across = (offset - dir * along).Magnitude
	return (along / front) ^ 2 + (across / side) ^ 2 <= 1
end

function Intercept.SideReach(guard: any, front: number): number
	local rec = recOf(guard)
	local half = rec.half
	if half == nil then
		half = ChaseIntercept.HalfWidth(guard.model, ChaseIntercept.Config())
		rec.half = half
	end
	return ChaseIntercept.SideReach(ChaseIntercept.Config(), half :: number, front)
end

-- Demi-largeur mesurée du vigile, bras compris (relevé).
function Intercept.Half(guard: any): number
	Intercept.SideReach(guard, 0)
	return recOf(guard).half or 0
end

Intercept.Touch = ChaseIntercept.Touch

-- Point de rendez-vous du vrai vigile pendant l'interception : devant lui (son avant quand le voleur s'est mis à
-- revenir, gardé pour toute l'interception), hors zone safe, sans mur sur le trajet (`clear`) ; sinon nil (la visée
-- d'avant). `oldAim` : la visée d'avant, calculée une fois par interception pour le relevé.
function Intercept.Aim(
	guard: any,
	targetAt: Vector3,
	targetRoot: BasePart,
	targetHumanoid: Humanoid,
	oldAim: () -> Vector3,
	safe: (position: Vector3) -> boolean,
	clear: (from: Vector3, to: Vector3) -> boolean
): Vector3?
	local rec = recs[guard.model]
	if rec == nil or rec.state.active ~= true then
		return nil
	end
	local root: BasePart = guard.root
	local from = root.Position
	local forward = rec.front or flat(root.CFrame.LookVector)
	local velocity = course(targetRoot, targetHumanoid)
	local aim: Vector3 = ChaseIntercept.Aim(ChaseIntercept.Config(), from, forward, guard.humanoid.WalkSpeed, targetAt, velocity)
	local info = rec.info
	if info ~= nil and info.aim == nil then
		local unit = if forward.Magnitude > 1e-3 then forward.Unit else Vector3.zero
		info.aim = aim
		info.estimateAhead = flat(targetAt - from):Dot(unit)
		local before = oldAim()
		info.oldAimAhead = flat(before - from):Dot(unit)
		info.aimAhead = flat(aim - from):Dot(unit)
		info.aimDistance = flat(aim - from).Magnitude
		local log = logOn()
		if log then
			log.Aim(guard, info, targetAt, before, aim)
		end
	end
	if not ChaseIntercept.On() or safe(aim) or not clear(from, aim) then
		return nil -- coupé (relevé seul), zone safe ou mur : la visée d'avant
	end
	return aim
end

-- Capture décidée pendant l'interception : le relevé de ce croisement est fermé (`how` = la règle) et écrit.
function Intercept.Crossed(guard: any, player: Player, how: string, now: number)
	local rec = recs[guard.model]
	local info = if rec then rec.info else nil
	if rec == nil or info == nil then
		return
	end
	info.caught = true
	info.how = how
	rec.info = nil
	rec.last = info
	local log = logOn()
	if log then
		log.Cross(guard, player, info, Intercept.SideReach(guard, Intercept.Front()), now)
	end
end

function Intercept.Info(guard: any): Info?
	local rec = recs[guard.model]
	return if rec then rec.info or rec.last else nil
end

-- Nouvelle poursuite, fin de poursuite : plus d'interception ni de pas de côté. `player` : son relevé en cours est fermé.
function Intercept.Reset(guard: any, player: Player?, now: number?)
	local rec = recs[guard.model]
	if rec == nil then
		return
	end
	local info = rec.info
	if info ~= nil then
		rec.last = info
		local log = logOn()
		if log and player and now then
			log.Cross(guard, player, info, Intercept.SideReach(guard, Intercept.Front()), now)
		end
	end
	rec.info = nil
	rec.at = nil
	rec.dir = nil
	rec.front = nil
	rec.state = ChaseIntercept.New()
end

return Intercept
