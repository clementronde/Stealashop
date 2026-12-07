--!strict
-- Guard/StopCatch (serveur, Cantin 07/12 : « quand je m'arrête, je veux qu'il termine sa charge. En terrain dégagé, il
-- doit arriver sur moi et m'attraper au contact visible. Aujourd'hui, il peut sembler collé à mon personnage alors que
-- je peux encore repartir […] Relève aussi sa vitesse horizontale juste avant le freinage ») : module d'aide de
-- GuardService (sous-dossier : le Loader ne le démarre pas). Interrupteur Features.ChaseStopCatch (PROD) /
-- ChaseStopCatchDev (DEV et TEST), lu à chaque appel (Guard/Switch, Config/LiveFeatures.Hot) ; valeurs et règle
-- complète : Config/Chase.StopCatch (V0 Cantin 07/12). Poursuite V3 du vigile de magasin de jour seulement
-- (GuardService._StopCatchOn).
--
-- Avant : sur un voleur arrêté, le vigile arrive sans freiner, s'arrête net à ClientView.StandOff studs, puis la capture
-- « vue » attend que sa place d'il y a tout le retard compensé (ClientView.Lag) soit à portée. Son image, elle, arrive
-- au contact chez le joueur ClientView.DisplaySeconds s + un aller après lui : le joueur le voit collé à lui pendant
-- Lag − DisplaySeconds (0,22 s + 2 × ping) et peut repartir. Allumé :
--   Touch   voleur à l'arrêt depuis StillSeconds s : capture quand la place du vigile d'il y a DisplaySeconds s est à
--           portée, sans mur entre eux (la capture arrive chez le joueur quand il voit le vigile au contact) ;
--   Direct  voleur à l'arrêt à DirectRange studs au plus : GuardService finit l'approche tout droit quand il le voit
--           (même côté d'un rayon), même si toute sa largeur ne passe pas ;
--   Charge  vitesse horizontale du vigile avant son arrêt net (la plus haute des dernières ChargeMemory s).
-- Coupé : aucun de ces effets ; avec le relevé [ChaseLog] allumé (Guard/ChaseLog), Sample tourne quand même pour écrire
-- l'arrêt, le freinage et la capture de la règle d'avant.
--
-- API (guard : la table Guard de GuardService) :
--   StopCatch.On() -> boolean
--   StopCatch.Watching() -> boolean                           relevé [ChaseLog] allumé
--   StopCatch.Sample(guard, player, targetRoot, seenAt, reach, now)   chaque pas de poursuite, avant tout arrêt net
--   StopCatch.Touch(guard, targetRoot, reach, now, params) -> boolean
--   StopCatch.Direct(guard, targetAt, now) -> boolean
--   StopCatch.Charge(guard, now) -> (number?, Vector3?, number?)   vitesse (studs/s), vecteur, âge (s) ; nil : rien de relevé
--   StopCatch.UseCharge() -> boolean                          la projection du ragdoll prend l'élan (ThrowWithCharge)
--   StopCatch.Caught(guard, player, how, now)                 capture décidée (relevé)
--   StopCatch.Info(guard) -> Info?                            relevé de l'arrêt en cours (bancs, journal)
--   StopCatch.Reset(guard)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = (ReplicatedStorage :: any).Shared
local Chase = require(Shared.Config.Chase) :: any
local CatchReach = require(Shared.CatchReach) :: any
local ClientView = require(script.Parent.ClientView) :: any
local Switch = require(script.Parent.Switch) :: any

-- Relevé temporaire [ChaseLog] : chargé s'il est là (faux arbres des bancs plus anciens : sans).
local ChaseLog: any = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).ChaseLog)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any

local SWITCH = "ChaseStopCatch"

-- Relevé d'un arrêt du voleur (du moment où le serveur le voit arrêté à la capture ou à son départ).
export type Info = {
	stopAt: number, -- os.clock : première image où sa vitesse reçue est sous StillSpeed
	gapAtStop: number, -- vigile → voleur à ce moment (studs, à plat)
	guardSpeedAtStop: number, -- vitesse horizontale du vigile à ce moment
	brakeAt: number?, -- première image où le vigile est arrêté (arrêt net)
	brakeSpeed: number?, -- sa vitesse horizontale juste avant
	brakeGap: number?, -- vigile → voleur à l'arrêt net
	shownAt: number?, -- première image où sa place d'il y a DisplaySeconds s est à portée (contact affiché chez le joueur)
	shownGap: number?,
	seenAt: number?, -- première image où sa place d'il y a tout le retard est à portée (la règle « vue »)
	caughtAt: number?,
	how: string?,
	lag: number, -- retard compensé de ce joueur (s)
}

type Rec = {
	stillSince: number?,
	chargeSpeed: number,
	charge: Vector3?,
	chargeAt: number?,
	lastSpeed: number,
	info: Info?,
	last: Info?,
}

local StopCatch = {}

local recs: { [any]: Rec } = setmetatable({}, { __mode = "k" }) :: any

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function cfg(): any
	return Chase.StopCatch
end

local function recOf(guard: any): Rec
	local key = guard.model
	local rec = recs[key]
	if rec == nil then
		local fresh: Rec = { chargeSpeed = 0, lastSpeed = 0 }
		recs[key] = fresh
		rec = fresh
	end
	return rec :: Rec
end

function StopCatch.On(): boolean
	return type(cfg()) == "table" and Switch.On(SWITCH)
end

function StopCatch.Watching(): boolean
	return type(cfg()) == "table" and ChaseLog ~= nil and ChaseLog.On() == true
end

function StopCatch.UseCharge(): boolean
	return StopCatch.On() and cfg().ThrowWithCharge == true
end

-- Place du vigile telle que le joueur la verra quand une capture décidée maintenant lui arrivera.
local function shown(guard: any, now: number): Vector3?
	local display = Chase.ClientView.DisplaySeconds
	return ClientView.Place(guard.root, now - (if type(display) == "number" and display > 0 then display else 0))
end

function StopCatch.Sample(guard: any, player: Player, targetRoot: BasePart, seenAt: Vector3, reach: number, now: number)
	local c = cfg()
	local rec = recOf(guard)
	local root: BasePart = guard.root
	local velocity = flat(root.AssemblyLinearVelocity)
	local speed = velocity.Magnitude
	if speed ~= speed then
		speed = 0
	end
	-- Élan : la plus haute vitesse des dernières ChargeMemory s.
	local at = rec.chargeAt
	if speed >= c.ChargeMinSpeed and (at == nil or now - at > c.ChargeMemory or speed >= rec.chargeSpeed) then
		rec.charge, rec.chargeSpeed, rec.chargeAt = velocity, speed, now
	end
	local limit = Chase.ClientView.StillSpeed
	local stopped = flat(targetRoot.AssemblyLinearVelocity).Magnitude < (if type(limit) == "number" and limit > 0 then limit else 0)
	local gap = flat(targetRoot.Position - root.Position).Magnitude
	local log = if StopCatch.Watching() then ChaseLog else nil
	if not stopped then
		rec.stillSince = nil
		local info = rec.info
		if info ~= nil then
			rec.info = nil
			rec.last = info
			if log then
				log.StopEnd(guard, player, info, "reparti", now)
			end
		end
	else
		if rec.stillSince == nil then
			rec.stillSince = now
			local fresh: Info = { stopAt = now, gapAtStop = gap, guardSpeedAtStop = speed, lag = ClientView.Lag(player) }
			rec.info = fresh
			if log then
				log.Stop(guard, player, fresh, now)
			end
		end
		local info = rec.info
		if info ~= nil then
			if info.brakeAt == nil and speed < c.ChargeMinSpeed and rec.lastSpeed >= c.ChargeMinSpeed then
				-- Son élan : la plus haute vitesse de la dernière seconde (la dernière image avant l'arrêt net peut être partielle).
				local fresh = rec.chargeAt ~= nil and now - (rec.chargeAt :: number) <= c.ChargeMemory
				info.brakeAt, info.brakeSpeed, info.brakeGap = now, if fresh then rec.chargeSpeed else rec.lastSpeed, gap
				if log then
					log.Brake(guard, player, info, now)
				end
			end
			if info.shownAt == nil then
				local place = shown(guard, now)
				if place ~= nil and CatchReach.InRange(place, targetRoot.Position, reach) then
					info.shownAt, info.shownGap = now, flat(targetRoot.Position - place).Magnitude
					if log then
						log.Shown(guard, player, info, now)
					end
				end
			end
			if info.seenAt == nil and CatchReach.InRange(seenAt, targetRoot.Position, reach) then
				info.seenAt = now
			end
		end
	end
	rec.lastSpeed = speed
end

function StopCatch.Touch(guard: any, targetRoot: BasePart, reach: number, now: number, params: RaycastParams): boolean
	if not StopCatch.On() then
		return false
	end
	local rec = recs[guard.model]
	local since = if rec then rec.stillSince else nil
	if since == nil or now - since < cfg().StillSeconds then
		return false
	end
	local place = shown(guard, now)
	if place == nil or not CatchReach.InRange(place, targetRoot.Position, reach) then
		return false
	end
	return (CatchReach.CanTouch(place, targetRoot, params))
end

function StopCatch.Direct(guard: any, targetAt: Vector3, now: number): boolean
	if not StopCatch.On() then
		return false
	end
	local rec = recs[guard.model]
	local since = if rec then rec.stillSince else nil
	if since == nil or now - since < cfg().StillSeconds then
		return false
	end
	return flat(targetAt - guard.root.Position).Magnitude <= cfg().DirectRange
end

function StopCatch.Charge(guard: any, now: number): (number?, Vector3?, number?)
	local rec = recs[guard.model]
	local at = if rec then rec.chargeAt else nil
	if rec == nil or at == nil or rec.charge == nil or now - at > cfg().ChargeMemory then
		return nil, nil, nil
	end
	return rec.chargeSpeed, rec.charge, now - at
end

function StopCatch.Caught(guard: any, player: Player, how: string, now: number)
	local rec = recs[guard.model]
	local info = if rec then rec.info else nil
	if rec == nil or info == nil then
		return
	end
	info.caughtAt, info.how = now, how
	rec.info = nil
	rec.last = info
	if StopCatch.Watching() then
		ChaseLog.StopEnd(guard, player, info, "attrapé", now)
	end
end

function StopCatch.Info(guard: any): Info?
	local rec = recs[guard.model]
	return if rec then rec.info or rec.last else nil
end

function StopCatch.Reset(guard: any)
	local rec = recs[guard.model]
	if rec ~= nil then
		rec.stillSince = nil
		rec.info = nil
		rec.charge, rec.chargeAt, rec.chargeSpeed, rec.lastSpeed = nil, nil, 0, 0
	end
end

return StopCatch
