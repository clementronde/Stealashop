--!strict
-- Guard/Close (serveur, Cantin 07/12 soir : « je veux qu'il cherche systématiquement à me couper la route dès que je
-- tourne, quelle que soit la largeur de mon virage […] Aucun type de crochet ne doit garantir l'esquive […] La capture
-- se produit au contact ») : module d'aide de GuardService (sous-dossier : le Loader ne le démarre pas). Interrupteur
-- Features.ChaseCloseIntercept (PROD) / ChaseCloseInterceptDev (DEV et TEST), lu à chaque pas ; valeurs et règle
-- complète : Config/Chase.Close (V0 Cantin 07/12 soir) ; calcul : Shared/ChaseClose (le même que l'image du vigile chez
-- le joueur poursuivi, GuardViewController). Poursuite V3 du vigile de magasin de jour seulement. Allumé, il prend la
-- place de Guard/Intercept (GuardService._InterceptOn rend ce module : même API), qui reste la base de repli.
--
-- À chaque pas de poursuite, GuardService donne la position et la course reçues du voleur et la place où ce joueur
-- voyait le vrai vigile (Guard/ClientView.Seen). Ce module rejoue, avec ces données, le « fantôme » que le client du
-- joueur a calculé un retard montant plus tôt avec les siennes (Shared/ChaseClose.Step), et rend :
--   Seen       la place que les règles de capture jugent : celle du fantôme (la place vue tant qu'il n'est pas engagé) ;
--   Pending    conditions d'engagement réunies, pas encore confirmées (ConfirmSeconds) ;
--   Active     fantôme engagé : GuardService compte le voleur « qui ne fuit plus » dans la loi de vitesse (vitesse du
--              duel), vise la place où le fantôme sera (Aim) et ne s'arrête plus net avant le contact (Charging) ;
--   Aim        la place du fantôme dans le retard compensé + AimAhead s (Shared/ChaseClose.Forecast), hors zone safe et
--              sans mur ; sinon nil (la visée d'avant) ;
--   Arrive     fantôme au contact et vrai vigile à ArriveSlack studs de lui : arrêt net (son élan est coupé ici) ;
--   StopTouch  voleur à l'arrêt : capture décidée quand le fantôme est à (retard compensé − affichage) s du contact ;
--   Held       voleur arrêté contre le corps du fantôme (retenu par son client au contact de l'image) : attrapé ;
--   SideReach  portée d'épaule du croisement, d'après le corps du vigile (GuardService._LawCross) ;
--   Publish    vitesse du duel, publiée dans l'attribut ChaseCloseSpeed du modèle (lue par le client).
-- Rien ne vient du client : positions et vitesses répliquées par Roblox, relevé tenu par Guard/ClientView.
--
-- API (guard : la table Guard de GuardService) :
--   Close.On() -> boolean ; Close.Watching() -> boolean (toujours false : pas de relevé sans l'interrupteur)
--   Close.Seen(guard, player, targetRoot, targetHumanoid, seenAt, now, params) -> (Vector3, string?)   "Confirmed" à l'engagement
--   Close.Pending(guard) -> boolean ; Close.Active(guard) -> boolean ; Close.Charging(guard) -> boolean
--   Close.Front() -> number ; Close.SideReach(guard, front) -> number ; Close.Half(guard) -> number
--   Close.Held(guard, targetRoot, judged, front) -> boolean
--   Close.Touch(before, after, front, side) -> (boolean, number)
--   Close.Aim(guard, targetAt, targetRoot, targetHumanoid, oldAim, safe, clear) -> Vector3?
--   Close.Goal(guard, targetAt, targetRoot) -> Vector3            point du test de passage du corps (GuardNavV2)
--   Close.Arrive(guard) -> boolean
--   Close.Catchup(guard) -> number                                surplus de vitesse du vrai vigile (studs/s)
--   Close.StopTouch(guard, player, targetRoot, reach, now, params) -> boolean
--   Close.Publish(guard, base, walk, closeFactor?)
--   Close.Crossed(guard, player, how, now)                        capture décidée : place du fantôme gardée pour Settle
--   Close.Settle(guard, now) -> (Vector3?, number?)               après la capture : place du fantôme à rejoindre, vitesse
--   Close.Impact(guard, now) -> (Vector3?, Vector3?)              à la capture : place et élan du fantôme (projection)
--   Close.Detail(guard) -> Detail?                                relevé du pas en cours (journal, bancs)
--   Close.Reset(guard, player?, now?)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local Balance = require(Shared.Config.Balance) :: any
local Chase = require(Shared.Config.Chase) :: any
local CatchReach = require(Shared.CatchReach) :: any
local ChaseClose = require(Shared.ChaseClose) :: any
local ClientView = require(script.Parent.ClientView) :: any

local SPEED_ATTRIBUTE = "ChaseCloseSpeed" -- même nom dans GuardViewController
local MAX_STEP = 0.1 -- pas compté au plus (s)
local KNEE = 2 -- second rayon, à cette hauteur sous le HumanoidRootPart du voleur (studs ; comme GuardViewController)
local SPEED_STEP = 0.25 -- la vitesse publiée n'est réécrite que si elle change d'autant (studs/s)
local SETTLE_SECONDS = 0.6 -- après une capture sur le fantôme, le vrai vigile rejoint sa place pendant ce temps au plus (s)
local SETTLE_SLACK = 0.5 -- et s'arrête quand il en est aussi près (studs)
local SETTLE_AHEAD = 0.4 -- cette place : celle du fantôme ce temps après le retard compensé (il est alors au contact) (s)
local IMPACT_MEMORY = 1 -- l'élan du fantôme donné à la projection est sa dernière course de ce temps au plus (s)
local IS_STUDIO = game:GetService("RunService"):IsStudio()
local OSC_EVERY = 0.25 -- Cantin 08/12 : relevé [VigieOscillation], au plus une ligne d'écart retenu par vigile dans ce temps (s)

-- Relevé du pas en cours (une table par vigile, réécrite à chaque pas).
export type Detail = {
	engaged: boolean,
	engagedAt: number?, -- os.clock de l'engagement en cours
	judged: Vector3, -- place jugée (fantôme)
	seen: Vector3, -- place vue du vrai vigile (ancre)
	offset: number, -- écart entre les deux (studs)
	aim: Vector3?, -- point d'interception visé par le fantôme
	aimAhead: number, -- ce point le long de la course du fantôme (négatif : derrière lui)
	aimDistance: number,
	reachable: boolean,
	tGuard: number,
	tThief: number,
	share: number, -- part de sa marche avec laquelle le voleur s'éloigne du fantôme
	omega: number, -- rotation de sa course (rad/s)
	speed: number, -- vitesse du duel
	lag: number, -- retard compensé de ce joueur (s)
	contact: boolean,
	clear: boolean, -- rien entre le vrai vigile vu et le voleur
}

type Rec = {
	state: any,
	at: number?,
	half: number?,
	speed: number?, -- vitesse du duel publiée
	published: number?,
	input: any?,
	lag: number,
	dir: Vector3?, -- dernière course du voleur (unitaire, à plat) : axe du corps à corps (Held)
	detail: Detail?,
	settle: { untilAt: number, place: Vector3, speed: number }?, -- après une capture : place du fantôme à rejoindre
	behind: number?, -- écart du vrai vigile à la place où il devrait être, à la dernière visée (studs)
	run: Vector3?, -- dernière course du fantôme engagé (plus d'1 stud/s)
	runAt: number?,
	oscAt: number?, -- Cantin 08/12 : dernière ligne [VigieOscillation] d'écart retenu
}

local Close = {}

local recs: { [any]: Rec } = setmetatable({}, { __mode = "k" }) :: any

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function positive(value: any): boolean
	return type(value) == "number" and value > 0 and value < math.huge
end

local function recOf(guard: any): Rec
	local key = guard.model
	local rec = recs[key]
	if rec == nil then
		local fresh: Rec = { state = ChaseClose.New(), lag = 0 }
		recs[key] = fresh
		rec = fresh
	end
	return rec :: Rec
end

function Close.On(): boolean
	return ChaseClose.On()
end

-- Pas de relevé de la poursuite d'avant par ce module : interrupteur coupé, GuardService rend Guard/Intercept.
function Close.Watching(): boolean
	return false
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

function Close.Seen(guard: any, player: Player, targetRoot: BasePart, targetHumanoid: Humanoid, seenAt: Vector3, now: number, params: RaycastParams): (Vector3, string?)
	local cfg = ChaseClose.Config()
	local rec = recOf(guard)
	local last = rec.at
	rec.at = now
	local dt = if last ~= nil then math.clamp(now - last, 0, MAX_STEP) else 0
	local velocity, walk = course(targetRoot, targetHumanoid)
	local thief = targetRoot.Position
	if velocity.Magnitude > 1e-3 then
		rec.dir = velocity.Unit
	end
	-- Part libre d'un segment à plat, à la hauteur du HumanoidRootPart du voleur et KNEE studs plus bas (rayons, meubles
	-- bas) : les mêmes deux rayons que chez le client (GuardViewController).
	local function block(from: Vector3, to: Vector3): number?
		local direction = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
		local length = direction.Magnitude
		if length < 1e-3 then
			return nil
		end
		local free: number? = nil
		for _, drop in { 0, KNEE } do
			local origin = Vector3.new(from.X, thief.Y - drop, from.Z)
			local hit = Workspace:Raycast(origin, direction, params)
			if hit then
				local share = math.clamp(Vector3.new(hit.Position.X - origin.X, 0, hit.Position.Z - origin.Z).Magnitude / length, 0, 1)
				free = if free == nil then share else math.min(free, share)
			end
		end
		return free
	end
	local heightMax = Chase.ClientView.Display.HeightMax
	local level = math.abs(seenAt.Y - thief.Y) <= (if positive(heightMax) then heightMax else math.huge)
	-- Rien entre la place vue du vrai vigile et le voleur (rayons seulement quand il est à portée d'engagement).
	local clear = level and ChaseClose.Worth(rec.state, cfg, thief, seenAt, walk) == true and block(seenAt, thief) == nil
	local lag: number = ClientView.Lag(player)
	rec.lag = lag
	local speed = rec.speed or math.max(guard.humanoid.WalkSpeed, walk)
	local input = {
		thief = thief,
		velocity = velocity,
		walk = walk,
		anchor = seenAt,
		speed = speed,
		chasing = true,
		clear = clear,
		block = block,
	}
	rec.input = input
	local state = rec.state
	local before = state.engaged
	local ghost: Vector3, engaged: boolean, event: string? = ChaseClose.Step(state, cfg, now, dt, input)
	-- Cantin 08/12 (Features.ChaseCloseSmooth) : relevé temporaire [VigieOscillation] (Studio) : engagements, lâchers et
	-- écarts brefs qui n'engagent plus.
	if IS_STUDIO and ChaseClose.SmoothOn() then
		local deviation = math.deg(state.turned - state.straight)
		if event ~= nil then
			print(string.format("[VigieOscillation] %s : fantôme %s pour %s (écart de cap %.0f°, rotation %.1f rad/s, part qui fuit %.2f, à %.1f studs)",
				guard.label, if event == "Engaged" then "ENGAGÉ" else "LÂCHÉ", player.Name, deviation, state.omega, state.share, (thief - seenAt).Magnitude))
		elseif state.heldBack == true and (rec.oscAt == nil or now - (rec.oscAt :: number) >= OSC_EVERY) then
			rec.oscAt = now
			print(string.format("[VigieOscillation] %s : écart bref de %.0f° de %s, pas d'engagement (tenu %.2f s sur %.2f)", guard.label,
				deviation, player.Name, now - (state.devSince or now), cfg.Smooth.HoldSeconds))
		end
	end
	if engaged then
		-- Dernière course du fantôme (son élan avant de s'arrêter au contact) : donnée à la projection de la capture (Impact).
		local run = Vector3.new(state.vx, 0, state.vz)
		if run.Magnitude > 1 then
			rec.run, rec.runAt = run, now
		end
	end
	-- Relevé du pas (journal [ChaseLog], bancs).
	local aim: Vector3? = nil
	local aimAhead, aimDistance = 0, 0
	if engaged then
		local point = Vector3.new(state.aimX, ghost.Y, state.aimZ)
		aim = point
		local to = flat(point - ghost)
		aimDistance = to.Magnitude
		local run = Vector3.new(state.vx, 0, state.vz)
		aimAhead = if run.Magnitude > 1 then to:Dot(run.Unit) else aimDistance
	end
	local detail = rec.detail
	local engagedAt: number? = if engaged then (if before and detail then detail.engagedAt else now) else nil
	rec.detail = {
		engaged = engaged,
		engagedAt = engagedAt,
		judged = ghost,
		seen = seenAt,
		offset = flat(ghost - seenAt).Magnitude,
		aim = aim,
		aimAhead = aimAhead,
		aimDistance = aimDistance,
		reachable = state.reachable,
		tGuard = state.tGuard,
		tThief = state.tThief,
		share = state.share,
		omega = state.omega,
		speed = speed,
		lag = lag,
		contact = state.contact,
		clear = clear,
	}
	return ghost, if event == "Engaged" then "Confirmed" else nil
end

function Close.Active(guard: any): boolean
	local rec = recs[guard.model]
	return rec ~= nil and rec.state.engaged == true and ChaseClose.On()
end

Close.Charging = Close.Active

function Close.Pending(guard: any): boolean
	local rec = recs[guard.model]
	return rec ~= nil and rec.state.engaged ~= true and rec.state.wantSince ~= nil and ChaseClose.On()
end

-- Portée de face : la portée de contact (Chase.ClientView.ContactReach), sinon la portée du vigile de jour.
function Close.Front(): number
	local reach = Chase.ClientView.ContactReach
	if type(reach) == "number" and reach > 0 then
		return reach
	end
	return Balance.Guard.CatchDistance
end

function Close.SideReach(guard: any, front: number): number
	local rec = recOf(guard)
	local half = rec.half
	if half == nil then
		half = ChaseClose.HalfWidth(guard.model)
		rec.half = half
	end
	return ChaseClose.SideReach(half :: number, front)
end

function Close.Half(guard: any): number
	Close.SideReach(guard, 0)
	return recOf(guard).half or 0
end

Close.Touch = ChaseClose.Touch

-- Fantôme engagé, voleur arrêté contre son corps (son client retient sa marche au contact de l'image, HoldSlack studs
-- avant la portée du serveur) : attrapé dans la forme du corps le long de sa dernière course (de face : la portée de
-- contact, à l'épaule : la portée d'épaule, 2 × HoldSlack plus larges), sans quoi il resterait retenu sans capture.
function Close.Held(guard: any, targetRoot: BasePart, judged: Vector3, front: number): boolean
	if not Close.Active(guard) then
		return false
	end
	local still = Chase.ClientView.StillSpeed
	if flat(targetRoot.AssemblyLinearVelocity).Magnitude >= (if positive(still) then still else 0) then
		return false
	end
	local rec = recs[guard.model]
	local dir = if rec then rec.dir else nil
	local slack = 2 * ChaseClose.Config().HoldSlack
	local side = Close.SideReach(guard, front) + slack
	if not CatchReach.InRange(judged, targetRoot.Position, side) then
		return false
	end
	local offset = flat(targetRoot.Position - judged)
	if dir == nil then
		return offset.Magnitude <= front + slack
	end
	local along = offset:Dot(dir)
	local across = (offset - dir * along).Magnitude
	return (along / (front + slack)) ^ 2 + (across / side) ^ 2 <= 1
end

-- Voleur à l'arrêt depuis StillSeconds s, fantôme engagé qui sera à portée dans moins de (retard compensé − affichage) s,
-- sans mur entre eux : la capture décidée maintenant arrive chez le joueur quand il voit le fantôme au contact (son
-- client retient sa marche depuis le même instant : Shared/ChaseClose.Committed).
function Close.StopTouch(guard: any, player: Player, targetRoot: BasePart, reach: number, now: number, params: RaycastParams): boolean
	local rec = recs[guard.model]
	if rec == nil or rec.state.engaged ~= true or not ChaseClose.On() then
		return false
	end
	local state = rec.state
	local since = state.stillSince
	local detail = rec.detail
	if since == nil or detail == nil then
		return false
	end
	local cfg = ChaseClose.Config()
	local display = Chase.ClientView.DisplaySeconds
	local lead = math.max(rec.lag - (if positive(display) then display else 0), 0)
	local eta: number = ChaseClose.Eta(state, cfg, targetRoot.Position, reach, detail.speed)
	if not ChaseClose.Committed(cfg, now - since, eta, lead) then
		return false
	end
	return (CatchReach.CanTouch(detail.judged, targetRoot, params))
end

-- La place où le fantôme sera quand la place actuelle du vrai vigile s'affichera chez le joueur (le retard compensé),
-- AimAhead s plus loin pour que son Humanoid n'« arrive » pas entre deux visées : le point que vise le vrai vigile.
-- nil hors engagement, en zone safe ou derrière un mur : la visée d'avant.
function Close.Aim(
	guard: any,
	_targetAt: Vector3,
	_targetRoot: BasePart,
	_targetHumanoid: Humanoid,
	_oldAim: () -> Vector3,
	safe: (position: Vector3) -> boolean,
	clear: (from: Vector3, to: Vector3) -> boolean
): Vector3?
	local rec = recs[guard.model]
	if rec == nil or rec.state.engaged ~= true or rec.input == nil or not ChaseClose.On() then
		return nil
	end
	local cfg = ChaseClose.Config()
	local root: BasePart = guard.root
	local from = root.Position
	-- Où il devrait être maintenant pour s'afficher sous son fantôme (le retard compensé plus loin) : son écart à cette
	-- place donne son surplus de vitesse (Catchup).
	local due: Vector3 = ChaseClose.Forecast(rec.state, cfg, rec.lag, rec.input)
	rec.behind = flat(due - from).Magnitude
	local place: Vector3 = ChaseClose.Forecast(rec.state, cfg, rec.lag + cfg.AimAhead, rec.input)
	local aim = Vector3.new(place.X, from.Y, place.Z)
	if safe(aim) or not clear(from, aim) then
		return nil
	end
	return aim
end

-- Surplus de vitesse du vrai vigile pendant que le fantôme est engagé (studs/s) : CatchupGain × son écart à la place où
-- il devrait être (relevé à la dernière visée), au plus CatchupMax × la vitesse du duel. 0 hors engagement.
function Close.Catchup(guard: any): number
	local rec = recs[guard.model]
	local behind = if rec then rec.behind else nil
	if rec == nil or behind == nil or rec.state.engaged ~= true or not ChaseClose.On() then
		return 0
	end
	local cfg = ChaseClose.Config()
	local speed = rec.speed or 0
	return math.min(cfg.CatchupGain * behind, cfg.CatchupMax * speed)
end

-- Point du test de passage du corps (GuardNavV2) : engagé, le voleur lui-même (sa position reçue) au lieu de sa position
-- estimée en ligne droite, qui tombe dehors de sa courbe.
function Close.Goal(guard: any, targetAt: Vector3, targetRoot: BasePart): Vector3
	return if Close.Active(guard) then targetRoot.Position else targetAt
end

-- Fantôme au contact du voleur et vrai vigile arrivé près de lui : il s'arrête net (élan coupé ; GuardService arrête sa
-- marche), au lieu de glisser à travers le joueur.
function Close.Arrive(guard: any): boolean
	local rec = recs[guard.model]
	local detail = if rec then rec.detail else nil
	if rec == nil or detail == nil or rec.state.engaged ~= true or rec.state.contact ~= true or not ChaseClose.On() then
		return false
	end
	local root: BasePart = guard.root
	-- La place du fantôme chez le joueur quand celle du vrai vigile s'y affichera : au contact, il n'en bouge plus.
	if flat(root.Position - detail.judged).Magnitude > ChaseClose.Config().ArriveSlack then
		return false
	end
	local velocity = root.AssemblyLinearVelocity
	root.AssemblyLinearVelocity = Vector3.new(0, velocity.Y, 0)
	return true
end

-- Vitesse du duel : celle de la loi V3 pour un voleur qui ne fuit plus (max(base, marche)), CloseFactor compris sous le
-- panneau (`closeFactor` donné). Gardée pour le fantôme rejoué ici et publiée dans l'attribut ChaseCloseSpeed du modèle
-- (le client du joueur poursuivi la lit pour son fantôme).
function Close.Publish(guard: any, base: number, walk: number, closeFactor: number?)
	local own = if positive(base) then base else 0
	local theirs = if positive(walk) then walk else 0
	local speed = math.max(own, theirs)
	if closeFactor ~= nil and positive(closeFactor) and speed > theirs then
		speed = theirs + closeFactor * (speed - theirs)
	end
	local rec = recOf(guard)
	rec.speed = speed
	local published = rec.published
	if published == nil or math.abs(published - speed) >= SPEED_STEP then
		rec.published = speed
		pcall(function()
			guard.model:SetAttribute(SPEED_ATTRIBUTE, speed)
		end)
	end
end

-- Capture décidée : si le fantôme était engagé, sa place (celle où le joueur a vu son vigile l'attraper) est gardée
-- SETTLE_SECONDS s : le vrai vigile la rejoint (Settle), pour que son image n'ait pas à revenir vers lui.
function Close.Crossed(guard: any, _player: Player, _how: string, now: number)
	local rec = recs[guard.model]
	local detail = if rec then rec.detail else nil
	if rec ~= nil and detail ~= nil and rec.input ~= nil and rec.state.engaged == true and ChaseClose.On() then
		-- La place où le fantôme finit chez le joueur : au contact du voleur retenu (une capture à l'arrêt est décidée avant
		-- que le fantôme y soit : sa place du moment serait trop loin).
		local place: Vector3 = ChaseClose.Forecast(rec.state, ChaseClose.Config(), rec.lag + SETTLE_AHEAD, rec.input)
		rec.settle = { untilAt = now + SETTLE_SECONDS, place = place, speed = detail.speed }
	end
end

-- Capture décidée sur le fantôme (Crossed, il y a SETTLE_SECONDS s au plus) : la place où le joueur a vu son vigile
-- l'attraper et l'élan qu'il lui a vu (sa dernière course, il y a IMPACT_MEMORY s au plus ; sinon nul), pour que la
-- projection de la capture parte de ce que le joueur a vu, pas du vrai vigile. nil : pas de capture sur le fantôme.
function Close.Impact(guard: any, now: number): (Vector3?, Vector3?)
	local rec = recs[guard.model]
	local settle = if rec then rec.settle else nil
	if rec == nil or settle == nil or now >= settle.untilAt then
		return nil, nil
	end
	local run, runAt = rec.run, rec.runAt
	if run ~= nil and runAt ~= nil and now - runAt <= IMPACT_MEMORY then
		return settle.place, run
	end
	return settle.place, Vector3.zero
end

-- Après une capture décidée sur le fantôme : la place où le vrai vigile doit finir (celle du fantôme) et sa vitesse, tant
-- qu'il en est à plus de SETTLE_SLACK studs et pendant SETTLE_SECONDS s ; arrivé, son élan est coupé. nil : rien à faire.
function Close.Settle(guard: any, now: number): (Vector3?, number?)
	local rec = recs[guard.model]
	local settle = if rec then rec.settle else nil
	if rec == nil or settle == nil then
		return nil, nil
	end
	local root: BasePart = guard.root
	if now >= settle.untilAt then
		rec.settle = nil
		return nil, nil
	end
	if flat(root.Position - settle.place).Magnitude <= SETTLE_SLACK then
		rec.settle = nil
		local velocity = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(0, velocity.Y, 0)
		return nil, nil
	end
	return Vector3.new(settle.place.X, root.Position.Y, settle.place.Z), settle.speed
end

function Close.Detail(guard: any): Detail?
	local rec = recs[guard.model]
	return if rec then rec.detail else nil
end

-- Nouvelle poursuite, fin de poursuite : plus de fantôme.
function Close.Reset(guard: any, _player: Player?, _now: number?)
	local rec = recs[guard.model]
	if rec == nil then
		return
	end
	rec.state = ChaseClose.New()
	rec.at = nil
	rec.input = nil
	rec.dir = nil
	rec.detail = nil
	rec.settle = nil
	rec.behind = nil
	rec.run, rec.runAt = nil, nil
	rec.speed = nil
	if rec.published ~= nil then
		rec.published = nil
		pcall(function()
			guard.model:SetAttribute(SPEED_ATTRIBUTE, nil)
		end)
	end
end

return Close
