--!strict
-- PasserbyService (liaison L-585, L-587, L-589 ; Clément, 01/12) : les passants du marché, qui poussent un caddie sur les
-- trottoirs d'une zone (zone 1 pour l'instant). Valeurs : Config/Passerby (toutes V0 proposées le 02/12).
-- Interrupteurs : Features.Passersby (partout) ou PassersbyDev (jeu DEV et TEST, Config/ProductIds.IsDev), lus au
-- démarrage du serveur. Coupés : rien n'est créé, rien n'est écouté.
--
-- Assets de Clément (ReplicatedStorage/Assets/Passersby, jamais modifiés) :
--   Models/NPC_Passerby_Z<n>_<NN> : rig R15, Humanoid avec Animator, HumanoidRootPart non ancré, dossier Animations
--       (Contract/Animations.Passerby : Idle, Walk, Look, Flee) ;
--   Props/ENV_Z<n>_Caddie : pièces soudées à CartRoot (PrimaryPart), sans collision ni masse ; CartRoot porte
--       l'Attachment CartAnchor, la place du HumanoidRootPart du passant.
-- Le code en fait des copies, rangées dans Workspace/<Passerby.ActiveFolder> (créé ici, hors de la map et des dossiers
-- de Clément). Aucun script, aucun tag, aucun attribut posé : tout se joue ici, serveur autoritaire.
--
-- Règle :
--   1. Mise en place (Start) : pour chaque zone de Passerby.Zones, Count copies des modèles NPC_Passerby_Z<n>_<NN> (à
--      tour de rôle), chacune avec une copie de son caddie, soudée comme le dit L-585 :
--      caddie:PivotTo(hrp.CFrame * CartAnchor.WorldCFrame:ToObjectSpace(caddie:GetPivot())), WeldConstraint entre
--      CartRoot et le HumanoidRootPart, pièces désancrées (et, sur la copie, sans collision ni masse). Le caddie est
--      rangé dans le modèle du passant (il part et revient avec lui).
--   2. Balade : sur le circuit des témoins de la zone (Attachments WitnessPath_NN du WitnessPaths le plus proche
--      au-dessus d'un magasin PNJ de la zone, comme WitnessService et WitnessCrowdController), en boucle, Walk à
--      Passerby.WalkSpeed. Départs répartis sur la longueur du circuit, sens alternés (1er dans l'ordre des points,
--      2e à l'envers…), décalés de LaneOffset studs sur leur droite. Parfois une pause (Idle) sur un point. Bloqué
--      StuckTime s : il vise le point suivant.
--   3. Coup validé sur la vitrine d'un magasin PNJ (WindowService.OnHit) à HearDistance studs ou moins : il s'arrête,
--      se tourne vers la vitrine avec son caddie (TurnTime s) et joue Look ; LookTime s après le dernier coup, il
--      reprend sa balade.
--   4. Vitrine cassée (WindowService.OnBroken) à FleeHearDistance studs ou moins : il s'enfuit avec son caddie sur le
--      circuit, dans le sens qui l'éloigne de la vitrine (Flee, sinon Walk accélérée), à FleeSpeed, jusqu'à
--      FleeDistance studs de la vitrine ou FleeMaxTime s, puis reprend sa balade dans ce sens. Les coups ne
--      l'arrêtent pas pendant sa fuite.
--   4b. Passant pirate (ZoneSpec.Shout, Features.PasserbyShoutOnBreak) : à la casse il ne fuit pas, il s'arrête, se tourne
--      vers la vitrine et crie (Shout, avec son son au marqueur) ShoutTime s, puis reprend sa balade ; Shout absente :
--      il s'enfuit comme avant.
--   2b. Balade variée (Clément, 16/12, L-935 point 21 ; Features.CrowdVariety, CrowdVarietyDev dans le jeu DEV et TEST ;
--      Config/Passerby.Variety) : chaque passant a son allure (facteur tiré à sa création) et chaque tronçon la sienne
--      (Walk jouée plus ou moins vite), à chaque point atteint un demi-tour parfois, des arrêts plus fréquents et plus
--      longs (aux points et, de temps en temps, au milieu d'un tronçon), et un léger zigzag de côté entre deux points.
--      Coupé : la balade d'avant, au pas près.
--   2c. Vie des passants (L-1008 point 2, Cantin 22/12 ; Features.PasserbyLife2212, Config/Passerby.Life) : virages arrondis (une
--      courbe par coin et par sens, calculée une fois au démarrage ; quelque chose de solide dessus : coin sec), vitesse et vitesse d'animation du modèle (attributs
--      WalkSpeed et WalkAnimSpeed, facultatifs), et à chaque arrêt une des animations Pause_* du modèle : Pause_Window tourné
--      vers la vitrine la plus proche, Pause_Wave tourné vers un joueur proche (sinon jamais tirée), pièce Phone visible
--      pendant Pause_Phone. Un coup, une casse ou la nuit coupent le geste. Aucune Pause_* : Idle.
--   5. Nuit (comme les témoins, L-117 point 2) : retiré du jeu (Parent = nil) à la tombée de la nuit, remis où il était
--      à l'aube (NightCycleService.OnPhaseChanged / IsNight ; absent : présent la nuit).
--   6. Collisions (comme les témoins) : ses pièces et celles de son caddie passent dans le groupe Witness.Avoid.Group
--      (Npc/NpcAvoid.Collide) : aucun choc avec un témoin ou un vigile ; avec Features.WitnessGhost (WitnessGhostDev en
--      DEV), aucun avec les joueurs non plus.
--   Assets absents (pas livrés), caddie sans CartRoot ou CartAnchor, circuit absent : une ligne dans la sortie en Studio,
--   et rien pour cette zone. Une erreur sur un passant ne touche que lui (une ligne, une fois).
--
-- API (serveur, pour un test ou l'admin) :
--   PasserbyService.IsEnabled() -> boolean
--   PasserbyService.GetState() -> { State }   un état par passant créé (copie)

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Passerby = require(Shared.Config.Passerby)
local Features = require(Shared.Config.Features)
local Animations = require(Shared.Contract.Animations)
local Find = require(Shared.Contract.Find)
local AnimPlayer = require(Shared.Anim.AnimPlayer)

local WindowService = require(script.Parent.WindowService)

-- Config/ProductIds s'il est là (comme TrapService) ; sans lui, IsDev faux (PROD).
local ProductIds: { IsDev: boolean? } = (function(): any
	local module = Shared.Config:FindFirstChild("ProductIds")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return {}
end)()

-- Npc/NpcAvoid (groupe de collision des témoins) ; absent : les collisions de Roblox.
local NpcAvoid = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Npc.NpcAvoid)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any

-- Shared/Anim/MarkerSounds (sons des marqueurs) ; absent : pas de son.
local MarkerSounds: any = (function(): any
	local ok, result = pcall(function(): any
		return require(Shared.Anim.MarkerSounds)
	end)
	return if ok and type(result) == "table" then result else nil
end)()

-- N3 (Cantin 21/12, Features.NpcFarPace) : cadence en balade loin de tout joueur. Absent (faux arbres) : comme avant.
local FarPace = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Npc.FarPace)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any

-- Cantin 22/12 (Features.NpcFarFreeze) : figé en balade à plus de 300 studs de tout joueur. Absent (faux arbres) : comme avant.
local FarFreeze = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).Npc.FarFreeze)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any

type AnimPlayerT = AnimPlayer.AnimPlayer

export type Mode = "Walk" | "Pause" | "Look" | "Flee" | "Shout"

export type State = {
	Model: Model,
	Zone: number,
	Mode: Mode,
	Hidden: boolean, -- la nuit
	Cart: Model?,
	Step: number, -- +1 : dans l'ordre des points du circuit ; −1 : à l'envers
}

-- Un virage arrondi : à `cut` studs du coin, il suit `points` (le dernier est sur le tronçon suivant).
type Curve = { cut: number, points: { Vector3 } }

type Npc = {
	model: Model,
	humanoid: Humanoid,
	root: BasePart,
	cart: Model?,
	anims: AnimPlayerT,
	label: string,
	zone: number,
	path: { Vector3 }, -- le circuit (points au sol)
	lanes: { [number]: { Vector3 } }, -- [pas] = le circuit décalé sur sa droite dans ce sens (LaneOffset)
	pathIndex: number, -- le point visé
	pathStep: number, -- +1 ou −1
	mode: Mode,
	moving: string?, -- l'allure en cours ("Walk" ou "Flee") ; nil : arrêté
	movingAnim: string?, -- l'animation qui la joue ("Walk" ou "Flee" ; Walk accélérée si Flee manque)
	nextMoveAt: number,
	progressPos: Vector3,
	progressAt: number,
	pauseUntil: number,
	lookUntil: number,
	speedFactor: number, -- balade variée : son allure propre (Variety.PersonalityJitter), tirée à sa création
	walkSpeed: number, -- la vitesse de sa balade (baseSpeed ; variée par tronçon avec Features.CrowdVariety)
	life: boolean, -- Features.PasserbyLife2212 à son dernier pas
	ownSpeed: number, -- attributs WalkSpeed et WalkAnimSpeed de son modèle, bornés ; absents : Config/Passerby
	ownAnimSpeed: number,
	curves: { [number]: { Curve | false } }, -- [pas][indice du point] = le virage à ce point ; false : coin sec ou tout droit
	curve: Curve?, -- le virage en cours…
	curveAt: number, -- … et le point visé
	gestures: { string }, -- les Pause_* de son modèle
	gesture: string?, -- celle qui joue
	phone: BasePart?,
	windows: { Vector3 }, -- les vitrines des magasins PNJ de sa zone
	wander: number, -- balade variée : écart de côté courant, en studs (zigzag)
	varied: boolean, -- la balade variée a tourné à son dernier pas (pour la rendre d'un coup quand on la coupe)
	shout: boolean, -- sa zone crie à la casse (ZoneSpec.Shout, L-705) : le pirate
	shoutUntil: number,
	fleeFrom: Vector3, -- la vitrine cassée
	fleeUntil: number,
	turning: boolean,
	turnAt: number,
	turnFrom: number,
	turnBy: number,
	hiddenParent: Instance?, -- la nuit : où le remettre à l'aube
	steppedAt: number, -- os.clock de son dernier pas (Npc/FarPace)
	frozen: any, -- Npc/FarFreeze ; nil : pas figé
	farSince: number,
}

local STORE_TAG = "NPCStore"
local ZONE_ATTRIBUTE = "Zone"
local WINDOW = "Window"
local PATHS_NAME = "WitnessPaths"
local PATH_POINT_PATTERN = "^WitnessPath_(%d+)$"
local ANIM_LABEL = "Passant"
local WELD_NAME = "PasserbyCartWeld"
local ShoutMarker = "Shout"
local SPEED_ATTRIBUTE = "WalkSpeed" -- facultatifs, sur le modèle (L-1008)
local ANIM_SPEED_ATTRIBUTE = "WalkAnimSpeed"

-- États du Humanoid inutiles à un passant (comme les témoins) : il ne tombe pas quand on le bouscule.
local DISABLED_STATES = {
	Enum.HumanoidStateType.Swimming,
	Enum.HumanoidStateType.Climbing,
	Enum.HumanoidStateType.Seated,
	Enum.HumanoidStateType.FallingDown,
	Enum.HumanoidStateType.Ragdoll,
	Enum.HumanoidStateType.GettingUp,
	Enum.HumanoidStateType.PlatformStanding,
}

local IS_STUDIO = RunService:IsStudio()

local PasserbyService = {}
PasserbyService.Priority = 140 -- V0 : après WitnessService et WindowService (100) et NightCycleService (120)

local npcs: { Npc } = {}
local warned: { [string]: boolean } = {}
local rng = Random.new()
local nextStepAt = 0
local activeFolder: Folder? = nil
local lifeOn = false -- PasserbyService.IsLifeOn(), relu une fois par pas pour tous

local function log(message: string)
	if IS_STUDIO then
		print(`[PasserbyService] {message}`)
	end
end

local function warnOnce(key: string, message: string)
	if warned[key] then
		return
	end
	warned[key] = true
	warn(`[PasserbyService] {message}`)
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function gait(speed: number, animSpeed: number): number
	if not (animSpeed > 0) then
		return 1
	end
	return math.clamp(speed / animSpeed, Passerby.WalkAnimMin, Passerby.WalkAnimMax)
end

-- Clément (16/12, L-935 point 21) : balade variée. Features.CrowdVariety, ou CrowdVarietyDev dans le jeu DEV et TEST.
-- Lu à chaque pas : coupé, la balade d'avant.
function PasserbyService.IsVarietyOn(): boolean
	local features: any = Features
	return features.CrowdVariety == true or (features.CrowdVarietyDev == true and ProductIds.IsDev == true)
end

function PasserbyService.IsEnabled(): boolean
	local features: any = Features
	return features.Passersby == true or (features.PassersbyDev == true and ProductIds.IsDev == true)
end

-- L-1008 point 2 (Cantin 22/12) : Features.PasserbyLife2212, ou PasserbyLife2212Dev dans le jeu DEV et TEST.
function PasserbyService.IsLifeOn(): boolean
	local features: any = Features
	return features.PasserbyLife2212 == true or (features.PasserbyLife2212Dev == true and ProductIds.IsDev == true)
end

-- Une zone de Passerby.Zones sans Feature suit Passersby seul ; avec Feature (L-705 : PassersbyZ2), il faut aussi
-- cet interrupteur ou sa variante Dev (jeu DEV et TEST).
function PasserbyService.IsZoneEnabled(spec: Passerby.ZoneSpec): boolean
	local name = spec.Feature
	if name == nil then
		return true
	end
	local features: any = Features
	return features[name] == true or (features[name .. "Dev"] == true and ProductIds.IsDev == true)
end

-- Décision de Cantin (11/12) : à la casse, le passant pirate (zone avec Shout) crie au lieu de fuir. Features.
-- PasserbyShoutOnBreak, ou PasserbyShoutOnBreakDev dans le jeu DEV et TEST. Coupé : il s'enfuit comme avant.
function PasserbyService.IsShoutOnBreak(): boolean
	local features: any = Features
	return features.PasserbyShoutOnBreak == true or (features.PasserbyShoutOnBreakDev == true and ProductIds.IsDev == true)
end

-- Circuit ----------------------------------------------------------------------------------------

-- Les points du circuit WitnessPaths le plus proche au-dessus de `inst`, dans l'ordre des numéros (comme
-- WitnessService.pathOf et WitnessCrowdController.circuitOf).
local function circuitAbove(inst: Instance): { Vector3 }
	local parent = inst.Parent
	local paths: Instance? = nil
	while parent and parent ~= Workspace and paths == nil do
		paths = parent:FindFirstChild(PATHS_NAME)
		parent = parent.Parent
	end
	type Point = { number: number, position: Vector3 }
	local points: { Point } = {}
	if paths then
		for _, descendant in paths:GetDescendants() do
			local digits = string.match(descendant.Name, PATH_POINT_PATTERN)
			local number = if digits then tonumber(digits) else nil
			if number and descendant:IsA("Attachment") then
				table.insert(points, { number = number, position = (descendant :: Attachment).WorldPosition })
			end
		end
	end
	table.sort(points, function(a: Point, b: Point): boolean
		return a.number < b.number
	end)
	local list: { Vector3 } = {}
	for _, point in points do
		table.insert(list, point.position)
	end
	return list
end

-- Le circuit de la zone : celui du premier magasin PNJ de la zone (dans la map jouée) qui en a un.
local function circuitOf(zone: number): { Vector3 }
	for _, inst in CollectionService:GetTagged(STORE_TAG) do
		if inst:IsA("Model") and inst:GetAttribute(ZONE_ATTRIBUTE) == zone and Find.inMap(inst) then
			local path = circuitAbove(inst)
			if #path >= 2 then
				return path
			end
		end
	end
	return {}
end

local function wrap(index: number, count: number): number
	return (index - 1) % count + 1
end

-- Le circuit décalé de `offset` studs sur la droite du sens `step` (bissectrice des deux segments voisins).
local function laneOf(path: { Vector3 }, step: number, offset: number): { Vector3 }
	if offset == 0 then
		return path
	end
	local count = #path
	local lane: { Vector3 } = {}
	for index, point in path do
		local before = flat(point - path[wrap(index - step, count)])
		local after = flat(path[wrap(index + step, count)] - point)
		local tangent = (if before.Magnitude > 1e-6 then before.Unit else Vector3.zero)
			+ (if after.Magnitude > 1e-6 then after.Unit else Vector3.zero)
		if tangent.Magnitude < 1e-6 then
			tangent = if after.Magnitude > 1e-6 then after else Vector3.new(0, 0, -1)
		end
		tangent = tangent.Unit
		lane[index] = point + Vector3.new(-tangent.Z, 0, tangent.X) * offset -- sa droite (RightVector)
	end
	return lane
end

local function pointsOf(n: Npc): { Vector3 }
	local lane = n.lanes[n.pathStep]
	if lane == nil then
		lane = laneOf(n.path, n.pathStep, Passerby.LaneOffset)
		n.lanes[n.pathStep] = lane
	end
	return lane
end

-- Rien de fixe et de solide autour des points d'un virage (murs, vitres, panneaux). Au moindre doute : non, le coin reste sec.
local function isClear(corner: Vector3, points: { Vector3 }): boolean
	local ok, clear = pcall(function(): boolean
		local rays = RaycastParams.new()
		rays.RespectCanCollide = true
		local ground: number? = nil
		for _ = 1, 8 do
			local hit = Workspace:Raycast(corner + Vector3.new(0, 3, 0), Vector3.new(0, -12, 0), rays)
			if hit == nil then
				return false
			elseif hit.Instance.Anchored then
				ground = hit.Position.Y
				break
			end
			rays:AddToFilter(hit.Instance) -- un témoin ou un joueur sur le coin
		end
		if ground == nil then
			return false
		end
		local overlap = OverlapParams.new()
		overlap.RespectCanCollide = true
		local size = Vector3.new(Passerby.Life.TurnClear, 4, Passerby.Life.TurnClear)
		for _, point in points do
			local center = CFrame.new(Vector3.new(point.X, ground + 2.6, point.Z)) -- de 0,6 à 4,6 studs du sol
			for _, part in Workspace:GetPartBoundsInBox(center, size, overlap) do
				if part.Anchored then
					return false
				end
			end
		end
		return true
	end)
	return ok and clear
end

-- Les virages arrondis d'un circuit dans le sens `step` : une courbe de Bézier dont le coin est le point de contrôle.
local function curvesOf(points: { Vector3 }, step: number): { Curve | false }
	local life = Passerby.Life
	local straight, back = math.cos(math.rad(life.TurnAngleMin)), math.cos(math.rad(life.TurnAngleMax))
	local count = #points
	local curves: { Curve | false } = {}
	for index, corner in points do
		curves[index] = false
		local before = flat(corner - points[wrap(index - step, count)])
		local after = flat(points[wrap(index + step, count)] - corner)
		local cut = math.min(life.TurnCut, 0.4 * before.Magnitude, 0.4 * after.Magnitude)
		if cut <= Passerby.PointReached then
			continue -- tronçon trop court
		end
		local along, away = before.Unit, after.Unit
		local cos = along.X * away.X + along.Z * away.Z
		if cos >= straight or cos <= back then
			continue
		end
		local list: { Vector3 } = {}
		for k = 1, life.TurnPoints do
			local t = k / life.TurnPoints
			list[k] = corner - along * (cut * (1 - t) * (1 - t)) + away * (cut * t * t)
		end
		if isClear(corner, { corner - along * cut, table.unpack(list) }) then
			curves[index] = { cut = cut, points = list }
		end
	end
	return curves
end

local function nextIndex(n: Npc): number
	return wrap(n.pathIndex + n.pathStep, #n.path)
end

-- Le point à `distance` studs (à plat) du début du circuit, le long de la boucle, et le segment où il est (du point k
-- au suivant).
local function alongCircuit(path: { Vector3 }, distance: number): (Vector3, number)
	local count = #path
	local left = distance
	for k = 1, count do
		local a, b = path[k], path[wrap(k + 1, count)]
		local length = flat(b - a).Magnitude
		if left <= length and length > 1e-6 then
			return a + (b - a) * (left / length), k
		end
		left -= length
	end
	return path[1], 1
end

local function circuitLength(path: { Vector3 }): number
	local total = 0
	for k = 1, #path do
		total += flat(path[wrap(k + 1, #path)] - path[k]).Magnitude
	end
	return total
end

-- Marche ----------------------------------------------------------------------------------------

local function baseSpeed(n: Npc): number
	return if lifeOn then n.ownSpeed else Passerby.WalkSpeed
end

local function walkAnimSpeed(n: Npc): number
	return if lifeOn then n.ownAnimSpeed else Passerby.WalkAnimSpeed
end

local function stopMoving(n: Npc)
	n.humanoid:MoveTo(n.root.Position)
	n.moving = nil
	local anim = n.movingAnim
	if anim then
		n.movingAnim = nil
		n.anims:Stop(anim)
	end
end

-- Il marche (anim "Walk") ou court (anim "Flee", sinon Walk accélérée) vers `goal`.
local function moveTo(n: Npc, goal: Vector3, now: number, anim: string)
	local fleeing = anim == "Flee"
	local speed = if fleeing then Passerby.FleeSpeed else n.walkSpeed
	n.nextMoveAt = now + Passerby.MoveRefresh
	n.humanoid.WalkSpeed = speed
	n.humanoid:MoveTo(goal)
	if n.moving == anim then
		if n.varied and not fleeing and n.movingAnim == "Walk" then
			n.anims:Play("Walk", nil, nil, gait(speed, walkAnimSpeed(n))) -- déjà jouée (boucle) : seule la vitesse change
		end
		return
	end
	local previous = n.movingAnim
	if previous then
		n.anims:Stop(previous)
	end
	n.moving = anim
	if fleeing and n.anims:Play("Flee", nil, nil, gait(speed, Passerby.FleeAnimSpeed)) then
		n.movingAnim = "Flee"
	elseif fleeing then
		n.anims:Play("Walk", nil, nil, Passerby.WalkAnimMax) -- Flee pas livrée : la marche, accélérée
		n.movingAnim = "Walk"
	else
		n.anims:Play("Walk", nil, nil, gait(speed, walkAnimSpeed(n)))
		n.movingAnim = "Walk"
	end
end

local function resetProgress(n: Npc, now: number)
	n.progressPos = n.root.Position
	n.progressAt = now
	n.nextMoveAt = now
end

-- Npc/FarFreeze : réveillé avant toute autre chose, il repart d'où il était.
local function wake(n: Npc, now: number)
	if n.frozen ~= nil and FarFreeze.Thaw(n) then
		resetProgress(n, now)
	end
end

-- Balade variée, à un point atteint (`reached` : son indice) : parfois demi-tour (il repart par le tronçon qu'il vient de
-- faire), puis l'allure du tronçon.
local function varyLeg(n: Npc, reached: number)
	local variety = Passerby.Variety
	if rng:NextNumber() < variety.TurnBackChance then
		n.pathStep = -n.pathStep
		n.pathIndex = wrap(reached + n.pathStep, #n.path)
	end
	local leg = 1 + rng:NextNumber(-variety.LegJitter, variety.LegJitter)
	n.walkSpeed = baseSpeed(n) * n.speedFactor * leg
end

-- Balade variée : le but, décalé sur la droite du tronçon (zigzag) ; pas de décalage tout près du point (arrivée droite).
local function wanderGoal(n: Npc, goal: Vector3): Vector3
	local variety = Passerby.Variety
	n.wander = math.clamp(n.wander + rng:NextNumber(-variety.WanderStep, variety.WanderStep), -variety.WanderMax, variety.WanderMax)
	if flat(goal - n.root.Position).Magnitude < 3 * Passerby.PointReached then
		return goal
	end
	local along = flat(goal - n.path[wrap(n.pathIndex - n.pathStep, #n.path)])
	if along.Magnitude < 1e-3 then
		return goal
	end
	return goal + Vector3.new(-along.Z, 0, along.X) / along.Magnitude * n.wander -- sa droite, comme laneOf
end

-- Le cap (radians) d'une direction à plat, celui de CFrame.Angles(0, cap, 0).
local function yawOf(v: Vector3): number
	return math.atan2(-v.X, -v.Z)
end

local function turnToward(n: Npc, target: Vector3, now: number)
	local to = flat(target - n.root.Position)
	if to.Magnitude < 1e-3 then
		return
	end
	local from = yawOf(n.root.CFrame.LookVector)
	local by = (yawOf(to) - from + math.pi) % (2 * math.pi) - math.pi
	n.turning = true
	n.turnAt = now
	n.turnFrom = from
	n.turnBy = by
end

-- Gestes à l'arrêt (Passerby.Life) --------------------------------------------------------------

local function showPhone(n: Npc, shown: boolean)
	local phone = n.phone
	if phone then
		phone.Transparency = if shown then 0 else 1
	end
end

-- Coupe le geste en cours (fin de l'arrêt, coup, casse, nuit).
local function stopGesture(n: Npc)
	local gesture = n.gesture
	if gesture == nil then
		return
	end
	n.gesture = nil
	n.turning = false
	n.anims:Stop(gesture)
	if gesture == Passerby.Life.PhonePause then
		showPhone(n, false)
	end
end

-- La position de `list` la plus proche de lui (à plat), à `within` studs au plus ; sinon nil.
local function nearestTo(n: Npc, list: { Vector3 }, within: number): Vector3?
	local position = n.root.Position
	local found: Vector3? = nil
	local best = within
	for _, at in list do
		local distance = flat(at - position).Magnitude
		if distance <= best then
			found, best = at, distance
		end
	end
	return found
end

-- Une fois par arrêt : tire un geste parmi ceux de son modèle qui ont leur cible, s'il y en a.
local function startGesture(n: Npc, now: number)
	local life = Passerby.Life
	local possible: { string } = {}
	local targets: { [string]: Vector3 } = {}
	for _, name in n.gestures do
		if name == life.WindowPause or name == life.WavePause then
			local target = if name == life.WindowPause
				then nearestTo(n, n.windows, math.huge)
				else nearestTo(n, if FarPace then FarPace.Positions() else {}, life.WaveDistance)
			if target == nil then
				continue
			end
			targets[name] = target
		end
		table.insert(possible, name)
	end
	if #possible == 0 then
		return
	end
	local gesture = possible[rng:NextInteger(1, #possible)]
	if n.anims:Play(gesture) == nil then
		return
	end
	n.gesture = gesture
	n.pauseUntil = math.max(n.pauseUntil, now + life.GestureMin)
	if gesture == life.PhonePause then
		showPhone(n, true)
	end
	local target = targets[gesture]
	if target then
		turnToward(n, target, now)
	end
end

-- Il s'arrête `seconds` s : Idle (toujours en dessous), et un geste s'il en a.
local function startPause(n: Npc, now: number, seconds: number)
	n.mode = "Pause"
	n.pauseUntil = now + seconds
	stopMoving(n)
	if lifeOn and #n.gestures > 0 then
		startGesture(n, now)
	end
	n.progressAt = n.pauseUntil
end

-- PasserbyLife2212 vient de changer : ni geste ni virage en cours, et l'allure du bon côté.
local function applyLife(n: Npc)
	n.life = lifeOn
	n.curve = nil
	n.walkSpeed = baseSpeed(n)
	stopGesture(n)
	if lifeOn then
		showPhone(n, false)
	end
end

-- Un pas de balade (Walk, Pause) ou de fuite (Flee) sur le circuit.
local function walkStep(n: Npc, now: number)
	local count = #n.path
	if count < 2 then
		return
	end
	if n.life ~= lifeOn then
		applyLife(n)
	end
	local varied = PasserbyService.IsVarietyOn()
	if not varied and n.varied then
		n.walkSpeed = baseSpeed(n) -- coupé en route : la balade d'avant
		n.wander = 0
	end
	n.varied = varied
	local fleeing = n.mode == "Flee"
	if fleeing then
		local away = flat(n.root.Position - n.fleeFrom).Magnitude
		if away >= Passerby.FleeDistance or now >= n.fleeUntil then
			n.mode = "Walk" -- il reprend sa balade, dans ce sens
			fleeing = false
			n.nextMoveAt = now
		end
	elseif n.mode == "Pause" then
		if now < n.pauseUntil then
			return
		end
		stopGesture(n)
		n.mode = "Walk"
		resetProgress(n, now)
	end
	local points = pointsOf(n)
	local position = n.root.Position
	local goal = points[n.pathIndex]
	local curve = n.curve
	local ahead = if lifeOn and not fleeing and curve == nil then n.curves[n.pathStep][n.pathIndex] or nil else nil
	if curve then
		goal = curve.points[n.curveAt]
		if flat(goal - position).Magnitude <= Passerby.Life.TurnReached then
			n.curveAt += 1
			if n.curveAt > #curve.points then
				curve = nil -- fin du virage : le tronçon suivant, comme en quittant un point
				n.curve = nil
				goal = points[n.pathIndex]
			else
				goal = curve.points[n.curveAt]
			end
			n.nextMoveAt = now
		end
	elseif flat(goal - position).Magnitude <= (if ahead then ahead.cut else Passerby.PointReached) then
		local reached, sense = n.pathIndex, n.pathStep
		n.pathIndex = nextIndex(n)
		if varied and not fleeing then
			varyLeg(n, reached)
			points = pointsOf(n)
		end
		goal = points[n.pathIndex]
		if ahead and n.pathStep == sense then -- pas de demi-tour : il prend le virage
			curve = ahead
			n.curve = ahead
			n.curveAt = 1
			goal = ahead.points[1]
		end
		n.nextMoveAt = now
		local pause = if varied then Passerby.Variety else Passerby
		if not fleeing and rng:NextNumber() < pause.PauseChance then
			startPause(n, now, rng:NextNumber(pause.PauseMin, pause.PauseMax))
			return
		end
	end
	if flat(position - n.progressPos).Magnitude >= 1 then
		n.progressPos = position
		n.progressAt = now
	elseif now - n.progressAt >= Passerby.StuckTime then
		if curve then
			curve = nil -- bloqué dans un virage : tout droit vers le point suivant, déjà visé
			n.curve = nil
		else
			n.pathIndex = nextIndex(n) -- bloqué : le point suivant
		end
		goal = points[n.pathIndex]
		n.progressPos = position
		n.progressAt = now
		n.nextMoveAt = now
	end
	if now >= n.nextMoveAt or n.moving == nil then
		if varied and not fleeing and curve == nil then
			if n.moving ~= nil and rng:NextNumber() < Passerby.Variety.MidStopChance then
				startPause(n, now, rng:NextNumber(Passerby.Variety.PauseMin, Passerby.Variety.PauseMax)) -- au milieu du tronçon
				return
			end
			goal = wanderGoal(n, goal)
		end
		if curve and n.curveAt > 1 and n.moving == "Walk" then
			n.nextMoveAt = now + Passerby.MoveRefresh
			n.humanoid:MoveTo(goal) -- dans le virage : même allure, même animation
			return
		end
		moveTo(n, goal, now, if fleeing then "Flee" else "Walk")
	end
end

-- Regard et fuite -------------------------------------------------------------------------------

-- Le centre de la vitrine du magasin (son pivot), sinon le pivot du magasin.
local function windowPosition(store: Model): Vector3
	local window = Find.path(store, WINDOW)
	if window and window:IsA("PVInstance") then
		return (window :: PVInstance):GetPivot().Position
	end
	return store:GetPivot().Position
end

local function stopLook(n: Npc)
	n.anims:Stop("Look")
	n.turning = false
end

local function startLook(n: Npc, window: Vector3, now: number)
	wake(n, now)
	if n.mode == "Flee" or n.mode == "Shout" then
		return -- il s'enfuit ou il crie : un coup ne le dérange pas
	end
	stopGesture(n)
	if n.mode ~= "Look" then
		stopMoving(n)
		n.mode = "Look"
		n.anims:Play("Look")
	end
	n.lookUntil = now + Passerby.LookTime
	turnToward(n, window, now)
end

local function stopShout(n: Npc)
	n.anims:Stop("Shout")
	n.turning = false
end

local function startFlee(n: Npc, window: Vector3, now: number)
	wake(n, now)
	stopGesture(n)
	n.curve = nil
	if n.mode == "Look" then
		stopLook(n)
	elseif n.mode == "Shout" then
		stopShout(n)
	end
	n.turning = false
	local count = #n.path
	n.mode = "Flee"
	n.fleeFrom = window
	n.fleeUntil = now + Passerby.FleeMaxTime
	if count >= 2 then
		-- Le point du circuit le plus proche de lui, puis le sens dont le point suivant l'éloigne le plus de la vitrine.
		local position = n.root.Position
		local nearest, best = 1, math.huge
		for index, point in n.path do
			local distance = flat(point - position).Magnitude
			if distance < best then
				nearest, best = index, distance
			end
		end
		local ahead = flat(n.path[wrap(nearest + 1, count)] - window).Magnitude
		local back = flat(n.path[wrap(nearest - 1, count)] - window).Magnitude
		n.pathStep = if ahead >= back then 1 else -1
		n.pathIndex = nearest
		if flat(n.path[nearest] - window).Magnitude < flat(position - window).Magnitude then
			n.pathIndex = nextIndex(n) -- ce point le ramènerait vers la vitrine
		end
	end
	resetProgress(n, now)
	moveTo(n, pointsOf(n)[n.pathIndex] or n.root.Position, now, "Flee")
	log(`{n.label} s'enfuit avec son caddie`)
end

-- Vitrine cassée, passant pirate : il s'arrête, se tourne vers la vitrine et crie (Shout) ShoutTime s, puis reprend sa
-- balade. Animation Shout absente : il s'enfuit comme avant (startFlee). Chaque casse relance la durée.
local function startShout(n: Npc, window: Vector3, now: number)
	wake(n, now)
	if n.mode == "Flee" then
		return
	end
	if n.mode == "Shout" then
		n.shoutUntil = now + Passerby.ShoutTime
		return
	end
	stopGesture(n)
	local wasLook = n.mode == "Look"
	if wasLook then
		stopLook(n)
	end
	stopMoving(n)
	if n.anims:Play("Shout") == nil then
		startFlee(n, window, now) -- Shout pas livrée : rien de nouveau, la fuite d'avant
		return
	end
	n.mode = "Shout"
	n.shoutUntil = now + Passerby.ShoutTime
	turnToward(n, window, now)
	log(`{n.label} crie vers la vitrine cassée`)
end

-- Boucle -----------------------------------------------------------------------------------------

local function update(n: Npc, now: number)
	if n.mode == "Shout" then
		if now >= n.shoutUntil then
			stopShout(n)
			n.mode = "Walk"
			resetProgress(n, now)
		end
		return
	end
	if n.mode == "Look" then
		if now >= n.lookUntil then
			stopLook(n)
			n.mode = "Walk"
			resetProgress(n, now)
		end
		return
	end
	walkStep(n, now)
end

local function remove(n: Npc, reason: string)
	local index = table.find(npcs, n)
	if index then
		table.remove(npcs, index)
	end
	pcall(function()
		n.anims:Destroy()
	end)
	log(`{n.label} retiré ({reason})`)
end

-- À chaque image : la rotation vers la vitrine (le caddie suit, soudé).
local function turnStep(n: Npc, now: number)
	local time = math.max(Passerby.TurnTime, 1e-3)
	local alpha = math.clamp((now - n.turnAt) / time, 0, 1)
	local yaw = n.turnFrom + n.turnBy * alpha
	n.root.CFrame = CFrame.new(n.root.Position) * CFrame.Angles(0, yaw, 0)
	if alpha >= 1 then
		n.turning = false
	end
end

local function step()
	local now = os.clock()
	for _, n in npcs do
		if n.turning and n.hiddenParent == nil then
			local ok, err = pcall(turnStep :: any, n, now)
			if not ok then
				n.turning = false
				warnOnce(`turn:{n.label}`, `{n.label} : {err}`)
			end
		end
	end
	if now < nextStepAt then
		return
	end
	nextStepAt = now + Passerby.StepInterval
	lifeOn = PasserbyService.IsLifeOn()
	local far = if FarPace then FarPace.Players() else nil
	local freezeFor = if FarFreeze then FarFreeze.Players(far) else nil
	for _, n in table.clone(npcs) do
		if n.hiddenParent then
			continue -- la nuit
		end
		if not n.root:IsDescendantOf(Workspace) or n.humanoid.Health <= 0 then
			remove(n, "sorti du jeu")
			continue
		end
		if FarFreeze and FarFreeze.Hold(n, n.mode == "Walk" and n.moving == "Walk" and not n.turning, freezeFor, now) then
			continue
		end
		wake(n, now)
		if far and n.mode == "Walk" and n.moving ~= nil
			and FarPace.Skip(n.steppedAt, n.root.Position, if n.curve then n.curve.points[n.curveAt] else pointsOf(n)[n.pathIndex], now, far)
		then
			continue
		end
		n.steppedAt = now
		local ok, err = pcall(update :: any, n, now)
		if not ok then
			warnOnce(`update:{n.label}`, `{n.label} : {err}`)
		end
	end
end

-- Nuit : retirés du jeu, remis à leur place à l'aube (comme les témoins).
local function setNight(night: boolean)
	local now = os.clock()
	local changed = 0
	for _, n in npcs do
		if night and n.hiddenParent == nil and n.model.Parent ~= nil then
			wake(n, now)
			if n.mode == "Look" then
				stopLook(n)
			elseif n.mode == "Shout" then
				stopShout(n)
			end
			stopGesture(n)
			n.turning = false
			stopMoving(n)
			n.mode = "Walk"
			n.hiddenParent = n.model.Parent
			n.model.Parent = nil
			changed += 1
		elseif not night and n.hiddenParent then
			n.model.Parent = n.hiddenParent
			n.hiddenParent = nil
			n.mode = "Walk"
			resetProgress(n, now)
			pcall(function()
				n.root:SetNetworkOwner(nil)
			end)
			changed += 1
		end
	end
	if changed > 0 then
		log(if night then `nuit : {changed} passant(s) retirés` else `jour : {changed} passant(s) remis`)
	end
end

-- Mise en place ----------------------------------------------------------------------------------

local function getActiveFolder(): Folder
	local folder = activeFolder
	if folder == nil or folder.Parent ~= Workspace then
		local created = Instance.new("Folder")
		created.Name = Passerby.ActiveFolder
		created.Parent = Workspace
		activeFolder = created
		return created
	end
	return folder
end

-- Les modèles de passant de la zone (NPC_Passerby_Z<n>_<NN>, avec Humanoid et HumanoidRootPart), par nom.
local function templatesOf(models: Instance, zone: number): { Model }
	local prefix = `{Passerby.ModelPrefix}{zone}_`
	local list: { Model } = {}
	for _, child in models:GetChildren() do
		if child:IsA("Model") and string.sub(child.Name, 1, #prefix) == prefix
			and child:FindFirstChildOfClass("Humanoid") ~= nil and child:FindFirstChild("HumanoidRootPart") ~= nil
		then
			table.insert(list, child)
		end
	end
	table.sort(list, function(a: Model, b: Model): boolean
		return a.Name < b.Name
	end)
	return list
end

-- La CartRoot et le CartAnchor d'un caddie, ou nil.
local function cartParts(cart: Model): (BasePart?, Attachment?)
	local primary = cart.PrimaryPart
	local rootInst: Instance? = if primary and primary.Name == Passerby.CartRoot then primary else cart:FindFirstChild(Passerby.CartRoot, true)
	if rootInst == nil or not rootInst:IsA("BasePart") then
		return nil, nil
	end
	local anchor = rootInst:FindFirstChild(Passerby.CartAnchor, true)
	if anchor == nil or not anchor:IsA("Attachment") then
		return rootInst :: BasePart, nil
	end
	return rootInst :: BasePart, anchor :: Attachment
end

-- Un attribut de vitesse du modèle (studs/s), ramené entre OwnSpeedMin et OwnSpeedMax ; absent ou pas un nombre : `default`.
local function ownSpeedOf(model: Model, attribute: string, default: number): number
	local value = model:GetAttribute(attribute)
	if type(value) ~= "number" or value ~= value then
		return default
	end
	return math.clamp(value, Passerby.Life.OwnSpeedMin, Passerby.Life.OwnSpeedMax)
end

-- Les animations Pause_* livrées dans le modèle, par nom.
local function gesturesOf(model: Model): { string }
	local list: { string } = {}
	local folder = AnimPlayer.modelFolder(model)
	if folder == nil then
		return list
	end
	local prefix = Passerby.Life.PausePrefix
	for _, child in folder:GetChildren() do
		if string.sub(child.Name, 1, #prefix) == prefix and AnimPlayer.findAnimation(folder, child.Name) ~= nil then
			table.insert(list, child.Name)
		end
	end
	table.sort(list)
	return list
end

-- Une copie de `template` debout sur `at` (au sol), tournée vers `heading`, avec une copie de `cartTemplate` soudée.
local function spawnOne(template: Model, cartTemplate: Model?, at: Vector3, heading: Vector3, label: string): (Model?, Model?)
	local copy = template:Clone() :: Model? -- nil si Clément a coupé Archivable
	if copy == nil then
		return nil, nil
	end
	local model = copy :: Model
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local rootInst = model:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or rootInst == nil or not rootInst:IsA("BasePart") then
		model:Destroy()
		return nil, nil
	end
	local root = rootInst :: BasePart
	-- 03/12 (Cantin : « enlever le nom au-dessus des PNJ avec un caddie ») : le Humanoid n'affiche plus le nom du modèle.
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			(descendant :: BasePart).Anchored = false
		end
	end
	local height = humanoid.HipHeight + root.Size.Y / 2
	local center = at + Vector3.new(0, height, 0)
	local facing = if flat(heading).Magnitude > 1e-6 then flat(heading).Unit else Vector3.new(0, 0, -1)
	local rootCFrame = CFrame.lookAt(center, center + facing)
	model:PivotTo(rootCFrame * root.CFrame:ToObjectSpace(model:GetPivot()))

	-- Le caddie (L-585) : placé devant les hanches, soudé au HumanoidRootPart, désancré, sans collision ni masse.
	-- Sans caddie (cartTemplate nil, L-705 : passant pirate de la zone 2) : rien à souder, les deux mains sont libres.
	local cart: Model? = nil
	if cartTemplate ~= nil then
		local cartCopy = cartTemplate:Clone() :: Model?
		if cartCopy == nil then
			model:Destroy()
			return nil, nil
		end
		local made = cartCopy :: Model
		local cartRoot, anchor = cartParts(made)
		if cartRoot == nil or anchor == nil then
			made:Destroy()
			model:Destroy()
			return nil, nil
		end
		made:PivotTo(root.CFrame * anchor.WorldCFrame:ToObjectSpace(made:GetPivot()))
		for _, descendant in made:GetDescendants() do
			if descendant:IsA("BasePart") then
				local part = descendant :: BasePart
				part.Anchored = false
				part.CanCollide = false
				part.Massless = true
			end
		end
		local weld = Instance.new("WeldConstraint")
		weld.Name = WELD_NAME
		weld.Part0 = cartRoot
		weld.Part1 = root
		weld.Parent = cartRoot
		made.Parent = model
		cart = made
	end

	for _, state in DISABLED_STATES do
		humanoid:SetStateEnabled(state, false)
	end
	if humanoid:FindFirstChildOfClass("Animator") == nil then
		local created = Instance.new("Animator")
		created.Parent = humanoid
	end
	model.Parent = getActiveFolder()
	pcall(function()
		root:SetNetworkOwner(nil)
	end)
	if NpcAvoid then
		NpcAvoid.Collide(model) -- groupe des témoins : ni témoin, ni vigile, ni joueur (WitnessGhost) ; le caddie aussi
	end
	log(`{label} créé`)
	return model, cart
end

local function spawnZone(spec: Passerby.ZoneSpec, models: Instance, props: Instance?)
	local zone = spec.Zone
	local count = math.max(math.floor(spec.Count), 0)
	if count == 0 then
		return
	end
	local templates = templatesOf(models, zone)
	if #templates == 0 then
		log(`zone {zone} : aucun modèle {Passerby.ModelPrefix}{zone}_NN dans Assets/{Passerby.Folder}/{Passerby.ModelsFolder} : pas de passant`)
		return
	end
	-- Sans caddie (spec.Cart nil, L-705) : ni dossier Props, ni caddie à trouver.
	local cartTemplate: Model? = nil
	local cartName = spec.Cart
	if cartName ~= nil then
		local cartInst = if props then props:FindFirstChild(cartName) else nil
		if cartInst == nil or not cartInst:IsA("Model") then
			log(`zone {zone} : caddie {cartName} absent de Assets/{Passerby.Folder}/{Passerby.PropsFolder} : pas de passant`)
			return
		end
		local cartRoot, anchor = cartParts(cartInst :: Model)
		if cartRoot == nil or anchor == nil then
			log(`zone {zone} : {cartName} sans {Passerby.CartRoot} ou sans son Attachment {Passerby.CartAnchor} : pas de passant`)
			return
		end
		cartTemplate = cartInst :: Model
	end
	local path = circuitOf(zone)
	if #path < 2 then
		log(`zone {zone} : aucun circuit {PATHS_NAME} (WitnessPath_NN) au-dessus d'un magasin PNJ de la zone : pas de passant`)
		return
	end
	local length = circuitLength(path)
	local curves: { [number]: { Curve | false } } = {}
	for _, sense in { 1, -1 } do
		curves[sense] = curvesOf(laneOf(path, sense, Passerby.LaneOffset), sense)
	end
	local windows: { Vector3 } = {}
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		if store:IsA("Model") and store:GetAttribute(ZONE_ATTRIBUTE) == zone and Find.inMap(store) then
			table.insert(windows, windowPosition(store))
		end
	end
	local made = 0
	for k = 1, count do
		local template = templates[wrap(k, #templates)]
		local stepSign = if k % 2 == 1 then 1 else -1
		local label = `{template.Name} n°{k}`
		local ok, err = pcall((function(): ()
			local at, segment = alongCircuit(path, length * (k - 1) / count)
			local nextPoint = if stepSign > 0 then wrap(segment + 1, #path) else segment
			local heading = path[nextPoint] - at
			local model, cart = spawnOne(template, cartTemplate, at, heading, label)
			if model == nil then
				log(`{label} : copie incomplète (Humanoid, HumanoidRootPart, CartRoot ou CartAnchor) : ignoré`)
				return
			end
			local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
			local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
			local animator = humanoid:FindFirstChildOfClass("Animator") :: Animator
			local phone = model:FindFirstChild(Passerby.Life.Phone, true)
			local now = os.clock()
			local n: Npc = {
				model = model,
				humanoid = humanoid,
				root = root,
				cart = cart,
				anims = AnimPlayer.new(animator, AnimPlayer.modelFolder(model), Animations.Passerby, ANIM_LABEL),
				label = label,
				zone = zone,
				path = path,
				lanes = {},
				pathIndex = nextPoint,
				pathStep = stepSign,
				mode = "Walk",
				moving = nil,
				movingAnim = nil,
				nextMoveAt = now,
				progressPos = root.Position,
				progressAt = now,
				pauseUntil = 0,
				lookUntil = 0,
				speedFactor = 1 + rng:NextNumber(-Passerby.Variety.PersonalityJitter, Passerby.Variety.PersonalityJitter),
				walkSpeed = Passerby.WalkSpeed,
				life = false, -- applyLife à son premier pas
				ownSpeed = ownSpeedOf(model, SPEED_ATTRIBUTE, Passerby.WalkSpeed),
				ownAnimSpeed = ownSpeedOf(model, ANIM_SPEED_ATTRIBUTE, Passerby.WalkAnimSpeed),
				curves = curves,
				curve = nil,
				curveAt = 1,
				gestures = gesturesOf(model),
				gesture = nil,
				phone = if phone and phone:IsA("BasePart") then phone else nil,
				windows = windows,
				wander = 0,
				varied = false,
				shout = spec.Shout == true,
				shoutUntil = 0,
				fleeFrom = root.Position,
				fleeUntil = 0,
				turning = false,
				turnAt = 0,
				turnFrom = 0,
				turnBy = 0,
				hiddenParent = nil,
				steppedAt = 0,
				frozen = nil,
				farSince = 0,
			}
			n.anims:Play("Idle")
			if n.shout then
				-- Marqueur Shout (images 8 et 28) : un son posé sur le passant ; MarkerSounds.find, absent = muet.
				n.anims:OnMarker("Shout", ShoutMarker, function()
					local sound = if MarkerSounds then MarkerSounds.find(Passerby.ShoutSound) else nil
					if sound then
						MarkerSounds.playSound(sound, n.root)
					end
				end)
			end
			table.insert(npcs, n)
			made += 1
		end) :: any)
		if not ok then
			warnOnce(`spawn:{label}`, `{label} : pas créé : {err}`)
		end
	end
	log(`zone {zone} : {made} passant(s){if cartTemplate then " avec caddie" else " sans caddie"} sur un circuit de {#path} points`)
end

-- API --------------------------------------------------------------------------------------------

function PasserbyService.GetState(): { State }
	local list: { State } = {}
	for _, n in npcs do
		table.insert(list, {
			Model = n.model,
			Zone = n.zone,
			Mode = n.mode,
			Hidden = n.hiddenParent ~= nil,
			Cart = n.cart,
			Step = n.pathStep,
		})
	end
	return list
end

function PasserbyService.Start()
	if not PasserbyService.IsEnabled() then
		log("coupé (Features.Passersby, PassersbyDev) : aucun passant")
		return
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild(Passerby.Folder) else nil
	local models = if folder then folder:FindFirstChild(Passerby.ModelsFolder) else nil
	local props = if folder then folder:FindFirstChild(Passerby.PropsFolder) else nil
	if models == nil then
		log(`ReplicatedStorage/Assets/{Passerby.Folder}/{Passerby.ModelsFolder} absent : aucun passant`)
		return
	end
	for _, spec in Passerby.Zones do
		if not PasserbyService.IsZoneEnabled(spec) then
			continue
		end
		local ok, err = pcall(spawnZone :: any, spec, models :: Instance, props :: Instance)
		if not ok then
			warnOnce(`zone:{spec.Zone}`, `zone {spec.Zone} : {err}`)
		end
	end
	if #npcs == 0 then
		return
	end

	WindowService.OnHit(function(_player: Player, _windowId: string, kind: WindowService.WindowKind, model: Model, _damage: number)
		if kind ~= "NPC" then
			return
		end
		local window = windowPosition(model)
		local now = os.clock()
		for _, n in npcs do
			if n.hiddenParent == nil and flat(n.root.Position - window).Magnitude <= Passerby.HearDistance then
				local ok, err = pcall(startLook :: any, n, window, now)
				if not ok then
					warnOnce(`look:{n.label}`, `{n.label} : {err}`)
				end
			end
		end
	end)
	WindowService.OnBroken(function(info: WindowService.BreakInfo)
		if info.Kind ~= "NPC" then
			return
		end
		local window = windowPosition(info.Model)
		local now = os.clock()
		local shoutOn = PasserbyService.IsShoutOnBreak()
		for _, n in npcs do
			if n.hiddenParent == nil and n.shout and shoutOn and flat(n.root.Position - window).Magnitude <= Passerby.ShoutHearDistance then
				local ok, err = pcall(startShout :: any, n, window, now)
				if not ok then
					warnOnce(`shout:{n.label}`, `{n.label} : {err}`)
				end
			elseif n.hiddenParent == nil and not (n.shout and shoutOn) and flat(n.root.Position - window).Magnitude <= Passerby.FleeHearDistance then
				local ok, err = pcall(startFlee :: any, n, window, now)
				if not ok then
					warnOnce(`flee:{n.label}`, `{n.label} : {err}`)
				end
			end
		end
	end)
	-- Nuit : NightCycleService, s'il existe (require protégé, comme WitnessService).
	local okNight, night = pcall(function(): any
		return require(script.Parent:FindFirstChild("NightCycleService") :: any) :: any
	end)
	if okNight and type(night) == "table" then
		local api: any = night
		local onPhase: any = api.OnPhaseChanged
		local isNight: any = api.IsNight
		if onPhase ~= nil and isNight ~= nil then
			-- Cantin 23/12 (NightStreetOpen) : rue ouverte la nuit, ils restent.
			local function gone(): boolean
				return (isNight :: any)() == true and Workspace:GetAttribute("NightStreetOpen") ~= true
			end
			(onPhase :: any)(function()
				setNight(gone())
			end)
			if gone() then
				setNight(true)
			end
		end
	else
		log("NightCycleService indisponible : passants présents la nuit")
	end
	RunService.Heartbeat:Connect(step)
end

return PasserbyService
