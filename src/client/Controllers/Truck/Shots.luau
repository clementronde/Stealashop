--!strict
-- Truck/Shots (client ; L-1029) : la caméra de la mise en scène A du camion, de Clément. Calcul seul : ni caméra, ni service.
-- C'est cameraAt de tools/clement/video/camion_scene_A_LAB.luau, mêmes instants, places, champs et courbes (Config/TruckEvent
-- .Cutscene), étendue à un joueur tourné n'importe où ; tourné vers le fond de la rue, le résultat est le sien au nombre près.
--   Départ   la caméra du joueur recule (Recoil) et tourne autour de lui de l'angle réel entre son regard et la direction du
--            camion, par le plus court ; demi-tour : Turn.Time s et Turn.Rise studs de plus haut, comme lui ; déjà dans l'axe :
--            Recoil.Time s et rien ; entre les deux, en proportion de l'angle (V0).
--   Course   jusqu'au premier plan, d'un trait à moins de Course studs du même côté ; sinon la moitié devant le joueur, un saut
--            quand elle va le plus vite, et l'autre moitié dans la rue du camion, toujours droit devant à l'écran.
--   Retour   le même en marche arrière, avec le même saut ; elle finit dans le sens du regard du joueur, toujours par la rue
--            (V0 pour un joueur tourné sur le côté ou vers le hub).
-- L-1050 point 16 : la même caméra pour un autre événement, avec ses plans à lui (Setup.Cut, même forme que TruckEvent.Cutscene :
-- Recoil, Depth, Plans, ReturnTime, Course, ReturnRise, Turn, Shake).
-- L-1029 (26/12), fourgon blindé : l'événement roule ; `carry` déplace les plans avec lui, sans rien changer d'autre à la caméra.
--
-- API :
--   Shots.New({ Impact, Spawn, Street, Side, Eye, Look, Fov, Root, Cut? }) -> View
--       Spawn : place du repère ; Street : sens de la rue (unité, à plat) ; Side : +1 ou −1, côté d'où vient le camion ;
--       Eye, Look, Fov : caméra du joueur au départ ; Root : place du joueur ; Cut : sinon ceux du camion
--   Shots.At(view, t, shift?, carry?) -> (œil, point regardé, champ)     shift : déplacement du joueur depuis le départ (retour) ;
--       carry : celui de l'événement
--   Shots.End(view) -> number                                     fin de la scène, s
--   Shots.Side(spawnLook, street) -> number
--   Shots.Shake(view, t) -> Vector3                               décalage de la secousse de l'impact (droite, haut, 0)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TruckEvent = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("TruckEvent"))
local TRUCK_CUT = TruckEvent.Cutscene

local UP = Vector3.new(0, 1, 0)
local FAR_LOOK = 60 -- LAB : point regardé pendant les courses, à cette distance

type Plan = { T: number, Eye: Vector3, At: Vector3, Fov: number }
export type Setup = {
	Impact: number,
	Spawn: Vector3,
	Street: Vector3,
	Side: number,
	Eye: Vector3,
	Look: Vector3,
	Fov: number,
	Root: Vector3,
	Cut: any?,
}
export type View = {
	Cut: any,
	Impact: number,
	Street: Vector3,
	Root: Vector3,
	Player: Plan,
	Recoil: Plan,
	Plans: { Plan },
	Turn: number, -- angle du regard du joueur vers la course
	TurnTime: number,
	Rise: number,
	Forward: Vector3, -- sens de la course
	Mirror: number, -- 0, ou un demi-tour si le joueur est plus loin que le camion
	Direct: boolean, -- sans saut
	Facing: number, -- angle du regard du joueur vers le fond de la rue
	Back: Vector3, -- côté de la rue par où la caméra revient
}

local Shots = {}

local function soft(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

local function softer(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * u * (u * (6 * u - 15) + 10)
end

local function mix(a: Plan, b: Plan, u: number): (Vector3, Vector3, number)
	return a.Eye:Lerp(b.Eye, u), a.At:Lerp(b.At, u), a.Fov + (b.Fov - a.Fov) * u
end

local function turned(v: Vector3, angle: number): Vector3
	local c, s = math.cos(angle), math.sin(angle)
	return Vector3.new(v.X * c + v.Z * s, v.Y, v.Z * c - v.X * s)
end

-- Angle qui amène `from` sur `to`, à plat, par le plus court (turned(from, angle) = to).
local function between(from: Vector3, to: Vector3): number
	return math.atan2(to.X * from.Z - to.Z * from.X, to.X * from.X + to.Z * from.Z)
end

local function flat(v: Vector3, fallback: Vector3): Vector3
	local out = Vector3.new(v.X, 0, v.Z)
	return if out.Magnitude > 1e-3 then out.Unit else fallback
end

function Shots.Side(spawnLook: Vector3, street: Vector3): number
	return if spawnLook:Dot(street:Cross(UP)) >= 0 then 1 else -1
end

function Shots.New(setup: Setup): View
	local CUT = setup.Cut or TRUCK_CUT
	local street = setup.Street
	local across = street:Cross(UP) * setup.Side
	local function place(p: { X: number, Y: number, Z: number }): Vector3
		return setup.Spawn + street * p.X + UP * p.Y + across * p.Z
	end
	local plans: { Plan } = {}
	for _, plan in CUT.Plans do
		table.insert(plans, {
			T = plan.At or setup.Impact + (plan.After :: number),
			Eye = place(plan.Eye),
			At = place(plan.Look),
			Fov = plan.Fov,
		})
	end
	local facing = flat(setup.Look, street)
	local at = setup.Eye + setup.Look * CUT.Depth
	local player: Plan = { T = 0, Eye = setup.Eye, At = at, Fov = setup.Fov }
	local recoil: Plan = {
		T = CUT.Recoil.Time,
		Eye = setup.Eye - facing * CUT.Recoil.Back + UP * CUT.Recoil.Up,
		At = at + UP * CUT.Recoil.LookUp,
		Fov = setup.Fov,
	}
	local far = (plans[1].Eye - recoil.Eye):Dot(street)
	local ahead = far > 0
	local forward = if ahead then street else -street
	local turn = between(facing, forward)
	local share = math.abs(turn) / math.pi
	return {
		Cut = CUT,
		Impact = setup.Impact,
		Street = street,
		Root = setup.Root,
		Player = player,
		Recoil = recoil,
		Plans = plans,
		Turn = turn,
		TurnTime = CUT.Recoil.Time + (CUT.Turn.Time - CUT.Recoil.Time) * share,
		Rise = CUT.Turn.Rise * share,
		Forward = forward,
		Mirror = if ahead then 0 else math.pi,
		Direct = ahead and far <= CUT.Course,
		Facing = between(facing, street),
		Back = if facing:Dot(street) >= 0 then street else -street,
	}
end

function Shots.End(view: View): number
	return view.Plans[#view.Plans].T + view.Cut.ReturnTime
end

-- Un plan, déplacé avec l'événement s'il roule.
local function carried(plan: Plan, carry: Vector3?): Plan
	return if carry then { T = plan.T, Eye = plan.Eye + carry, At = plan.At + carry, Fov = plan.Fov } else plan
end

local function outward(view: View, t: number, carry: Vector3?): (Vector3, Vector3, number)
	local CUT = view.Cut
	local first = carried(view.Plans[1], carry)
	local k = soft(t / view.TurnTime)
	local eye, at, fov = mix(view.Player, view.Recoil, k)
	local lift = UP * (view.Rise * math.sin(math.pi * k))
	eye = view.Root + turned(eye - view.Root, view.Turn * k) + lift
	at = view.Root + turned(at - view.Root, view.Turn * k) + lift
	if t <= view.TurnTime then
		return eye, at, fov
	end
	local u = softer((t - view.TurnTime) / (first.T - view.TurnTime))
	if view.Direct then
		return mix({ T = 0, Eye = eye, At = at, Fov = fov }, first, u)
	end
	local aim = (first.At - first.Eye).Unit
	if u < 0.5 then
		local look = (at - eye).Unit:Lerp(turned(aim, view.Mirror), soft(u * 2)).Unit
		eye += view.Forward * (CUT.Course * u)
		return eye, eye + look * FAR_LOOK, fov + (first.Fov - fov) * u
	end
	eye = first.Eye - view.Street * (CUT.Course * (1 - u))
	return eye, eye + aim * (first.At - first.Eye).Magnitude, first.Fov
end

local function homeward(view: View, t: number, shift: Vector3, carry: Vector3?): (Vector3, Vector3, number)
	local CUT = view.Cut
	local last = carried(view.Plans[#view.Plans], carry)
	local u = softer((t - last.T) / CUT.ReturnTime)
	local home = view.Player
	local eye, look = home.Eye + shift, (home.At - home.Eye).Unit
	local down = turned(look, view.Facing) -- le même regard, dans l'axe de la rue
	if view.Direct then
		local from = last.Eye:Lerp(eye, u)
		local aim = last.At:Lerp(eye + down * CUT.Depth, u) - from
		return from, from + turned(aim, -view.Facing * soft(u)), last.Fov + (home.Fov - last.Fov) * u
	end
	if u < 0.5 then
		local from = last.Eye - view.Street * (CUT.Course * u) + UP * (CUT.ReturnRise * u)
		local aim = (last.At - last.Eye).Unit:Lerp(down, soft(u * 2)).Unit
		return from, from + aim * FAR_LOOK, last.Fov + (home.Fov - last.Fov) * u * 2
	end
	local back = eye + view.Back * (CUT.Course * (1 - u))
	return back, back + look * CUT.Depth, home.Fov
end

function Shots.At(view: View, t: number, shift: Vector3?, carry: Vector3?): (Vector3, Vector3, number)
	local plans = view.Plans
	if t <= plans[1].T then
		return outward(view, t, carry)
	end
	for i = 1, #plans - 1 do
		if t <= plans[i + 1].T then
			return mix(carried(plans[i], carry), carried(plans[i + 1], carry), soft((t - plans[i].T) / (plans[i + 1].T - plans[i].T)))
		end
	end
	return homeward(view, t, shift or Vector3.new(0, 0, 0), carry)
end

function Shots.Shake(view: View, t: number): Vector3
	local after = t - view.Impact
	if after < 0 then
		return Vector3.new(0, 0, 0)
	end
	local shake = view.Cut.Shake
	local size = shake.Size * math.exp(-after / shake.Decay)
	return Vector3.new(math.sin(after * shake.Rate) * size, math.cos(after * shake.Rate) * size, 0)
end

return Shots
