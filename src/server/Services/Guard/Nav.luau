--!strict
-- Guard/Nav (serveur, Cantin 06/12 : « reprends le déplacement des vigiles en DEV […] je veux que le vigile contourne
-- proprement les étagères et les murs en ronde, en inspection et en poursuite ») : module d'aide de GuardService
-- (sous-dossier : le Loader ne le démarre pas). Interrupteur Features.GuardNavV2 (PROD) / GuardNavV2Dev (DEV et TEST),
-- lu à chaque appel (Guard/Switch, Shared/LiveFeatures.Hot) ; valeurs : Config/Guards.Nav (V0 Cantin 06/12).
--
-- Allumé, GuardService s'en sert dans les trois déplacements du vigile de jour (ronde, inspection, poursuite) ; la ronde
-- de nuit (même patrolStep), la poursuite des vigiles de nuit, des conducteurs du camion et des policiers (même chaseStep)
-- et le suivi d'un chemin sans chemin (followPath : retour de nuit, Follow) passent par le même code :
--   1. Passage du corps (Clear) : avant un déplacement direct, rayons à plat à hauteur de ses genoux et de son centre, sur
--      sa largeur réelle (HalfWidth : torse et HumanoidRootPart, taille du vigile comprise, plus Margin), Lanes rayons de
--      chaque côté et un au centre, jusqu'au point réellement visé. Les rayons ignorent les personnages, les vigiles,
--      les pièces sans collision et les groupes de collision que le corps traverse (RaycastParams.CollisionGroup : le
--      rideau et la porte avec GuardThroughShutter) : « passable » = ce que son corps peut traverser. Les rayons de côté
--      s'arrêtent HalfWidth studs avant le point (un joueur collé à un rayon reste joignable de face). En plus, une boîte
--      de sa largeur balayée (Workspace:Blockcast) de ses genoux au haut de son torse (BoxTop) : les planches fines des
--      rayons passent entre les hauteurs des rayons. En poursuite, le point visé (au-delà du voleur, à côté d'un poteau)
--      sans passage est remplacé par le voleur lui-même ; caché seulement par ce que son corps traverse (rideau baissé),
--      il va tout droit sans chemin (PathfindingService voit toujours le rideau comme un mur).
--   2. Détour gardé : un chemin raté garde le tronçon déjà connu (GuardService.computePath) ; sans chemin, le vigile
--      garde son MoveTo en cours s'il passe encore, sinon il s'arrête (Hold, dans GuardService) : plus jamais tout droit
--      dans un meuble. En poursuite, revenu en vue, il ne repasse en ligne droite qu'après ClearHold s de passage dégagé
--      (Gate) : plus d'alternance chemin / ligne droite au coin d'un rayon.
--   3. Marche sur place (Track) : sur ProgressWindow s, en marche vers un point à plus d'ArriveSlack studs, il a parcouru
--      moins de ProgressShare de ce que sa WalkSpeed permettait : bloqué. Allumé : chemin recalculé depuis sa position
--      réelle (WantsRepath), la ligne droite interdite ForceTime s (Forced), RetryDelay s au moins entre deux tentatives.
--      Après un calcul raté, le suivant attend FailRetry s (jamais un calcul à chaque image).
-- Coupé : aucun de ces effets ; seul le relevé (Track, Begin, Finish) tourne, pour comparer avant et après.
--
-- Relevé (Studio, ou workspace:SetAttribute("GuardNavStats", true)) : par vigile et par épisode (poursuite, inspection,
-- tour de ronde), temps bloqué, recalculs de chemin (et ratés), demi-tours en plein détour (cap qui tourne de plus de
-- UTurnAngle° en UTurnWindow s), poussées contre un meuble (bloqué avec un obstacle à PushReach studs devant) ; une
-- ligne « [GuardNav] … » à la fin de chaque épisode ; total par genre dans l'attribut GuardNavTotal du Workspace ;
-- workspace:SetAttribute("GuardNavReset", true) remet le total à zéro.
-- Parcours de Cantin (workspace:SetAttribute("GuardNavCourse", true)) : chaque vigile publie son chemin dans ses
-- attributs NavPath (points « x,y,z;… ») et NavPathIndex (point suivi), dessinés par GuardNavCourseController.
--
-- API (guard : la table Guard de GuardService) :
--   Nav.On() -> boolean
--   Nav.Cfg() -> table
--   Nav.SetFilter(list)                   chaque image : personnages et vigiles ignorés (groupe : celui du vigile)
--   Nav.HalfWidth(guard) -> number        demi-largeur du corps (studs), mesurée une fois
--   Nav.Clear(guard, goal) -> boolean     passage du corps jusqu'à goal (à plat, côtés raccourcis)
--   Nav.Reach(guard, goal) -> boolean     le même, côtés entiers (point de chemin, lookahead)
--   Nav.Sweep(from, goal, feetY, heights, half, lanes, shrink, cast) -> boolean   calcul pur de Clear
--   Nav.Gate(guard, clear, now) -> boolean   poursuite en vue : ligne droite permise ?
--   Nav.SetDetour(guard)                  poursuite cachée : en détour
--   Nav.Aimed(guard, position?)           MoveTo donné (nil : stop)
--   Nav.Aim(guard) -> Vector3?
--   Nav.Track(guard, now)                 chaque image, après le pas du vigile
--   Nav.Forced(guard, now) -> boolean     ligne droite interdite (bloqué il y a peu)
--   Nav.WantsRepath(guard) -> boolean     un recalcul est demandé
--   Nav.PathStarted(guard), Nav.PathDone(guard, ok, now)
--   Nav.Begin(guard, kind, now), Nav.Finish(guard, kind, now)   kind : "Chase" | "Inspect" | "Patrol"
--   Nav.ShowPath(guard, waypoints?, index)
--   Nav.Totals() -> table, Nav.Current(model) -> épisode   (bancs)
--   Nav.StatsOn() -> boolean

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local Guards = require(Shared.Config.Guards) :: any
local Switch = require(script.Parent.Switch) :: any

local SWITCH = "GuardNavV2"
local IS_STUDIO = RunService:IsStudio()
local KNEE = 1.5 -- comme KNEE_HEIGHT de GuardService (studs au-dessus des pieds)

local Nav = {}

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.RespectCanCollide = true
params.IgnoreWater = true

type Episode = { kind: string, label: string, startedAt: number, stuck: number, stuckCount: number, repaths: number, fails: number, uturns: number, pushes: number, on: boolean, mixed: boolean }
type St = {
	half: number?,
	aim: Vector3?,
	detour: boolean,
	clearSince: number?,
	forceUntil: number,
	retryAt: number,
	wantPath: boolean,
	winAt: number?,
	winPos: Vector3?,
	winSpeed: number,
	stuckNow: boolean,
	headAt: number,
	head: Vector3?,
	uturnAt: number,
	main: Episode?,
	inner: Episode?,
	last: Episode?,
}

local states: { [any]: St } = setmetatable({}, { __mode = "k" }) :: any
local totals: { [string]: { count: number, time: number, stuck: number, repaths: number, fails: number, uturns: number, pushes: number } } = {}

function Nav.Cfg(): any
	return Guards.Nav
end

function Nav.On(): boolean
	return Guards.Nav ~= nil and Switch.On(SWITCH)
end

function Nav.StatsOn(): boolean
	return IS_STUDIO or Workspace:GetAttribute("GuardNavStats") == true
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function state(guard: any): St
	local key = guard.model
	local found = states[key]
	if found ~= nil then
		return found
	end
	local st: St = {
		detour = false,
		forceUntil = 0,
		retryAt = 0,
		wantPath = false,
		winSpeed = 0,
		stuckNow = false,
		headAt = 0,
		uturnAt = 0,
	}
	states[key] = st
	return st
end

function Nav.SetFilter(list: { Instance })
	params.FilterDescendantsInstances = list
end

-- Les rayons du corps heurtent ce que heurte le groupe de collision du vigile (HumanoidRootPart) : le rideau et la porte
-- traversés avec GuardThroughShutter (groupe GuardShutter) ne comptent pas.
local function useGroupOf(guard: any)
	local group = (guard.root :: BasePart).CollisionGroup
	if params.CollisionGroup ~= group then
		params.CollisionGroup = group
	end
end

-- Demi-largeur du corps : la plus grande étendue à plat (axe X du HumanoidRootPart) des pièces de Nav.BodyParts, plus
-- Margin ; au moins MinHalfWidth, au plus le rayon d'agent du chemin (sinon le chemin passerait où le corps « ne passe
-- pas »). Sans pièce : 0,75 × rayon d'agent (la règle des flancs d'avant).
function Nav.HalfWidth(guard: any): number
	local st = state(guard)
	local half = st.half
	if half ~= nil then
		return half
	end
	local c = Nav.Cfg()
	local root: BasePart = guard.root
	local agent: number = guard.agentRadius or 2
	local extent = 0
	local inv = root.CFrame:Inverse()
	for _, name in c.BodyParts do
		local part = guard.model:FindFirstChild(name, true)
		if part and part:IsA("BasePart") then
			local rel = inv * part.CFrame
			local size = part.Size
			local r = rel.RightVector
			local u = rel.UpVector
			local l = rel.LookVector
			-- demi-étendue du pavé sur l'axe X du HumanoidRootPart
			local reach = (math.abs(r.X) * size.X + math.abs(u.X) * size.Y + math.abs(l.X) * size.Z) / 2
			extent = math.max(extent, math.abs(rel.Position.X) + reach)
		end
	end
	local value = if extent > 0 then math.clamp(extent + c.Margin, c.MinHalfWidth, math.max(agent, c.MinHalfWidth)) else 0.75 * agent
	st.half = value
	return value
end

-- Calcul pur (bancs) : `cast(a, b) -> boolean` vrai si un obstacle coupe [a, b]. Rayons à plat de `from` (à ses pieds
-- `feetY` + chaque hauteur de `heights`) vers `goal` ; rayons de côté décalés de ±half × k / lanes, raccourcis de
-- `shrink` studs.
function Nav.Sweep(from: Vector3, goal: Vector3, feetY: number, heights: { number }, half: number, lanes: number, shrink: number, cast: (Vector3, Vector3) -> boolean): boolean
	local offset = flat(goal - from)
	local length = offset.Magnitude
	if length < 0.05 then
		return true
	end
	local unit = offset / length
	local across = Vector3.new(-unit.Z, 0, unit.X)
	local sideLength = math.max(length - shrink, 0)
	for _, h in heights do
		local a = Vector3.new(from.X, feetY + h, from.Z)
		if cast(a, a + offset) then
			return false
		end
		if sideLength > 0.05 then
			for k = 1, lanes do
				local d = half * k / lanes
				for _, sign in { 1, -1 } do
					local o = a + across * (d * sign)
					if cast(o, o + unit * sideLength) then
						return false
					end
				end
			end
		end
	end
	return true
end

local function cast(a: Vector3, b: Vector3): boolean
	return Workspace:Raycast(a, b - a, params) ~= nil
end

-- Passage du corps de `guard` jusqu'à `goal` (à plat), les côtés raccourcis de `shrink` studs : les rayons (genoux,
-- centre, Lanes de chaque côté), puis une boîte balayée (Workspace:Blockcast) de sa largeur, de ses genoux au haut de son
-- torse (BoxTop × hauteur de son centre) : elle voit les planches fines des rayons, entre deux hauteurs de rayons (dans
-- la Supérette : planches à 2,7 et 5,3 studs du sol, rayons à 1,5 et 4,5). Une pièce que la boîte touche déjà au départ
-- ne compte pas (règle de Blockcast) : un vigile collé à un mur peut s'en écarter.
local function bodyClear(guard: any, goal: Vector3, shrink: number): boolean
	local c = Nav.Cfg()
	local root: BasePart = guard.root
	local from = root.Position
	local feet = from.Y - guard.rootHeight
	local half = Nav.HalfWidth(guard)
	useGroupOf(guard)
	if not Nav.Sweep(from, goal, feet, { KNEE, guard.rootHeight }, half, c.Lanes, shrink, cast) then
		return false
	end
	local boxTop = c.BoxTop
	local blockcast = (Workspace :: any).Blockcast
	if type(boxTop) ~= "number" or boxTop <= 0 or blockcast == nil then
		return true
	end
	local offset = flat(goal - from)
	local length = offset.Magnitude - shrink
	local bottom, top = feet + KNEE, feet + guard.rootHeight * boxTop
	if length <= 0.05 or top <= bottom + 0.1 then
		return true
	end
	local unit = offset.Unit
	local center = Vector3.new(from.X, (bottom + top) / 2, from.Z)
	return (Workspace :: any):Blockcast(CFrame.lookAt(center, center + unit), Vector3.new(2 * half, top - bottom, 0.1), unit * length, params) == nil
end

function Nav.Clear(guard: any, goal: Vector3): boolean
	return bodyClear(guard, goal, if Nav.Cfg().ShrinkSides then Nav.HalfWidth(guard) else 0)
end

-- Le même, côtés non raccourcis : un point de chemin à atteindre tout entier (lookahead de farthestReachable).
function Nav.Reach(guard: any, goal: Vector3): boolean
	return bodyClear(guard, goal, 0)
end

function Nav.Gate(guard: any, clear: boolean, now: number): boolean
	local st = state(guard)
	if not clear then
		st.clearSince = nil
		st.detour = true
		return false
	end
	if not st.detour then
		return true
	end
	local since = st.clearSince
	if since == nil then
		st.clearSince = now
		since = now
	end
	if now - (since :: number) >= Nav.Cfg().ClearHold then
		st.detour = false
		st.clearSince = nil
		return true
	end
	return false
end

function Nav.SetDetour(guard: any)
	local st = state(guard)
	st.detour = true
	st.clearSince = nil
end

function Nav.Aimed(guard: any, position: Vector3?)
	state(guard).aim = position
end

function Nav.Aim(guard: any): Vector3?
	return state(guard).aim
end

function Nav.Forced(guard: any, now: number): boolean
	return now < state(guard).forceUntil
end

function Nav.WantsRepath(guard: any): boolean
	return state(guard).wantPath
end

local function episode(guard: any): Episode?
	local st = state(guard)
	return st.inner or st.main
end

function Nav.PathStarted(guard: any)
	local st = state(guard)
	st.wantPath = false
	local ep = episode(guard)
	if ep then
		ep.repaths += 1
	end
end

-- Fin d'un calcul. Raté et allumé : le prochain attend FailRetry s (sauf but qui bouge, voir GuardService).
function Nav.PathDone(guard: any, ok: boolean, now: number)
	if ok then
		return
	end
	local ep = episode(guard)
	if ep then
		ep.fails += 1
	end
	if Nav.On() then
		guard.nextPathAt = math.max(guard.nextPathAt or 0, now + Nav.Cfg().FailRetry)
	end
end

local MOVING_STATES = { Patrol = true, Chase = true, Follow = true, Return = true }

-- Chaque image, après le pas du vigile (GuardService.step) : marche sur place, demi-tours, poussées ; allumé, demande un
-- recalcul depuis sa position réelle.
function Nav.Track(guard: any, now: number)
	local c = Nav.Cfg()
	if c == nil then
		return
	end
	local st = state(guard)
	local root: BasePart = guard.root
	local position = root.Position
	local aim = st.aim
	local speed: number = guard.humanoid.WalkSpeed
	local moving = MOVING_STATES[guard.state] == true and aim ~= nil and speed > 1
		and flat((aim :: Vector3) - position).Magnitude > c.ArriveSlack
	local stats = Nav.StatsOn()
	-- Demi-tours (relevé) : cap au sol toutes les UTurnWindow s, en détour (chemin suivi) seulement.
	if stats and moving and guard.waypoints ~= nil and now - st.headAt >= c.UTurnWindow then
		local velocity = flat(root.AssemblyLinearVelocity)
		if velocity.Magnitude > math.max(2, 0.3 * speed) then
			local head = velocity.Unit
			local before = st.head
			if before and now - st.headAt <= 2 * c.UTurnWindow and now >= st.uturnAt
				and before:Dot(head) < math.cos(math.rad(c.UTurnAngle))
			then
				st.uturnAt = now + 3 * c.UTurnWindow
				local ep = episode(guard)
				if ep then
					ep.uturns += 1
				end
			end
			st.head = head
		else
			st.head = nil
		end
		st.headAt = now
	elseif not moving then
		st.head = nil
	end
	if not moving then
		st.winAt = nil
		st.stuckNow = false
		return
	end
	local winAt = st.winAt
	if winAt == nil or now - winAt > 3 * c.ProgressWindow then
		st.winAt, st.winPos, st.winSpeed = now, position, speed
		return
	end
	if now - winAt < c.ProgressWindow then
		st.winSpeed = math.min(st.winSpeed, speed)
		return
	end
	local elapsed = now - winAt
	local moved = flat(position - (st.winPos :: Vector3)).Magnitude
	local expected = math.min(st.winSpeed, speed) * elapsed
	st.winAt, st.winPos, st.winSpeed = now, position, speed
	if moved >= c.ProgressShare * expected then
		st.stuckNow = false
		return
	end
	-- Bloqué sur cette fenêtre.
	local ep = episode(guard)
	if ep then
		ep.stuck += elapsed
		if not st.stuckNow then
			ep.stuckCount += 1
			local toward = flat((aim :: Vector3) - position)
			if toward.Magnitude > 1e-3 then
				-- Poussée : son corps (toute sa largeur, genoux et centre) touche un obstacle à PushReach studs devant lui.
				local ahead = position + toward.Unit * (Nav.HalfWidth(guard) + c.PushReach)
				if not bodyClear(guard, ahead, 0) then
					ep.pushes += 1
				end
			end
		end
	end
	st.stuckNow = true
	if Nav.On() and now >= st.retryAt then
		st.retryAt = now + c.RetryDelay
		st.forceUntil = now + c.ForceTime
		st.wantPath = true
		guard.nextPathAt = math.min(guard.nextPathAt or now, now)
		if guard.state == "Chase" then
			st.detour = true
			st.clearSince = nil
		end
	end
end

local KIND_TEXT = { Chase = "poursuite", Inspect = "inspection", Patrol = "tour de ronde" }

function Nav.Begin(guard: any, kind: string, now: number)
	local st = state(guard)
	local ep: Episode = {
		kind = kind,
		label = guard.label,
		startedAt = now,
		stuck = 0,
		stuckCount = 0,
		repaths = 0,
		fails = 0,
		uturns = 0,
		pushes = 0,
		on = Nav.On(),
		mixed = false,
	}
	if kind == "Inspect" then
		st.inner = ep
	else
		st.main = ep
	end
	st.detour = false
	st.clearSince = nil
	st.winAt = nil
	if Workspace:GetAttribute("GuardNavReset") == true then
		Workspace:SetAttribute("GuardNavReset", nil)
		table.clear(totals)
		Workspace:SetAttribute("GuardNavTotal", nil)
	end
end

local function totalText(): string
	local parts = {}
	for _, kind in { "Chase", "Inspect", "Patrol" } do
		for _, mode in { "coupé", "allumé" } do
			local t = totals[kind .. " " .. mode]
			if t then
				table.insert(parts, string.format("%s, NavV2 %s ×%d : %.1f s, bloqué %.1f s, recalculs %d (ratés %d), demi-tours %d, poussées %d",
					KIND_TEXT[kind], mode, t.count, t.time, t.stuck, t.repaths, t.fails, t.uturns, t.pushes))
			end
		end
	end
	return table.concat(parts, " | ")
end

function Nav.Finish(guard: any, kind: string, now: number)
	local st = state(guard)
	local ep = if kind == "Inspect" then st.inner else st.main
	if ep == nil or ep.kind ~= kind then
		return
	end
	if kind == "Inspect" then
		st.inner = nil
	else
		st.main = nil
		st.last = ep
	end
	if Nav.On() ~= ep.on then
		ep.mixed = true
	end
	local key = kind .. (if ep.mixed then " changé" elseif ep.on then " allumé" else " coupé")
	local t = totals[key] or { count = 0, time = 0, stuck = 0, repaths = 0, fails = 0, uturns = 0, pushes = 0 }
	totals[key] = t
	local duration = now - ep.startedAt
	t.count += 1
	t.time += duration
	t.stuck += ep.stuck
	t.repaths += ep.repaths
	t.fails += ep.fails
	t.uturns += ep.uturns
	t.pushes += ep.pushes
	-- Tours de ronde (12 vigiles, une ligne par tour) : seulement avec GuardNavStats ou GuardNavCourse, pour ne pas noyer
	-- la sortie de Studio.
	local loud = kind ~= "Patrol" or Workspace:GetAttribute("GuardNavStats") == true or Workspace:GetAttribute("GuardNavCourse") == true
	if Nav.StatsOn() and loud then
		print(string.format("[GuardNav] %s, %s (NavV2 %s) : %.1f s, bloqué %.1f s (%d fois), recalculs %d (ratés %d), demi-tours %d, poussées %d",
			ep.label, KIND_TEXT[kind] or kind, if ep.mixed then "changé en route" elseif ep.on then "allumé" else "coupé",
			duration, ep.stuck, ep.stuckCount, ep.repaths, ep.fails, ep.uturns, ep.pushes))
	end
	if Nav.StatsOn() then
		Workspace:SetAttribute("GuardNavTotal", totalText())
	end
end

function Nav.Totals(): any
	return totals
end

-- L'épisode en cours (poursuite ou tour de ronde) du vigile de ce modèle, nil sans relevé (bancs).
function Nav.Current(model: Model): any
	local st = states[model]
	return if st then st.main or st.last else nil
end

-- Parcours de Cantin : le chemin suivi, dans les attributs du modèle (seulement avec GuardNavCourse).
function Nav.ShowPath(guard: any, waypoints: { PathWaypoint }?, index: number?)
	if Workspace:GetAttribute("GuardNavCourse") ~= true then
		return
	end
	local model: Model = guard.model
	if waypoints == nil then
		if model:GetAttribute("NavPath") ~= nil then
			model:SetAttribute("NavPath", nil)
			model:SetAttribute("NavPathIndex", nil)
		end
		return
	end
	if index == nil then
		local list = table.create(#waypoints)
		for _, w in waypoints do
			local p = w.Position
			table.insert(list, string.format("%.1f,%.1f,%.1f", p.X, p.Y, p.Z))
		end
		model:SetAttribute("NavPath", table.concat(list, ";"))
		model:SetAttribute("NavPathIndex", 1)
	elseif model:GetAttribute("NavPathIndex") ~= index then
		model:SetAttribute("NavPathIndex", index)
	end
end

return Nav
