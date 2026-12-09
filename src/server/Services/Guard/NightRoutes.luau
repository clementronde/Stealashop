--!strict
-- Guard/NightRoutes (serveur, Cantin 09/12 ; Features.NightRoutes / NightRoutesDev ; valeurs : Config/Night.Route*,
-- Sweep*) : module d'aide de GuardService (sous-dossier : le Loader ne le démarre pas). Rondes nommées des vigiles de
-- nuit : « un vigile autour du premier magasin, un autour du deuxième, un posté au milieu de la route ».
--
-- Points : tag `NightPatrol` avec l'attribut Zone (comme avant) et l'attribut facultatif `Route` (texte non vide, par
-- exemple « Z1_MagasinA »). Les points d'une même route (même zone, même Route) sont triés par nom ; un vigile par route.
-- Forme de la route, attribut `Mode` de son premier point :
--   Loop      boucle 01 → 02 → … → 01 ; défaut avec au moins 3 points
--   PingPong  aller-retour ; défaut avec 2 points
--   Post      poste fixe sur son premier point ; défaut avec 1 point
-- Attributs facultatifs de chaque point :
--   Pause  secondes de pause à ce point (0 à 30) ; sinon tirée entre Night.RoutePauseMin et Night.RoutePauseMax
--   Look   cap du regard pendant la pause, en degrés, comme l'Orientation Y d'une pièce tournée vers ce côté dans
--          Studio (0 = vers −Z, 90 = vers −X) ; sans lui : le cap d'arrivée ; poste sans Look : vers le mur de nuit
--          NightWall (celui dont l'attribut Zone est la zone du poste, sinon le premier par nom), à défaut vers les
--          points de ronde de la zone suivante (ou à l'opposé de ceux de la zone d'avant).
-- Pendant la pause, il balaie de ±Night.SweepAngle degrés autour de ce cap (Night.SweepTime s par aller d'un bord à
-- l'autre) : son HumanoidRootPart tourne, donc sa lampe en main et son cône de repérage (LookVector) suivent.
-- Jamais dans un magasin : un point de route dans le volume Bounds d'un magasin PNJ (Shared/StoreZone) est ignoré
-- (avertissement). Ronde et retour à la ronde : chaque Bounds reçoit un volume (Part invisible, sans collision ni rayon,
-- dans Workspace/NightRouteVolumes) avec un PathfindingModifier « NightNoStore » ; l'agent de la ronde de ces vigiles y
-- paie Night.RouteStoreCost fois chaque stud (il passe autour), et il ne va jamais tout droit à travers un magasin.
-- La poursuite garde son propre chemin, sans ce coût (règle d'avant).
-- Zone sans aucun point Route : rien ne change (Night.GuardsPerZone vigiles sur les points partagés). Zone avec des
-- routes : les points sans Route y sont ignorés (avertissement).
--
-- API :
--   NightRoutes.On() -> boolean
--   NightRoutes.Collect(warnOnce, zoneCount) -> { [zone]: { Route } }   zones avec au moins une route
--   NightRoutes.Pause(route, index) -> number      secondes (math.huge pour un poste)
--   NightRoutes.LookAt(route, index) -> Vector3?   direction du regard à ce point (à plat, unitaire), nil : cap d'arrivée
--   NightRoutes.SweepFrame(cframe, center, elapsed, dt) -> CFrame   pose du balayage, à `elapsed` s du début de la pause
--   NightRoutes.Crosses(from, to) -> boolean        le segment passe-t-il dans un magasin PNJ ?
--   NightRoutes.Volumes() -> number                  volumes NightNoStore posés (un par Bounds de magasin)
--   NightRoutes.Costs(base) -> { [string]: number }  Costs de l'agent de ronde : `base` + NightNoStore
--   NightRoutes.LABEL                               "NightNoStore"

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local Night = require(Shared.Config.Night) :: any
local Find = require(Shared.Contract.Find) :: any
local StoreZone = require(Shared.StoreZone) :: any
local Switch = require(script.Parent.Switch) :: any

local PATROL_TAG = "NightPatrol"
local WALL_TAG = "NightWall"
local STORE_TAG = "NPCStore"
local BOUNDS = "Bounds"
local ZONE = "Zone"
local VOLUME_FOLDER = "NightRouteVolumes"
local VOLUME_NAME = "NightNoStore"
local SAMPLE = 1 -- pas du contrôle d'un segment (studs)
local TURN_RATE = math.rad(270) -- rotation la plus rapide pendant le balayage (rad/s)
local MODES = { Loop = true, PingPong = true, Post = true }

export type Route = {
	name: string,
	zone: number,
	mode: string,
	points: { Vector3 },
	pauses: { [number]: number },
	looks: { [number]: Vector3 },
	post: Vector3?, -- regard du poste (Post sans Look)
}

local NightRoutes = {}
NightRoutes.LABEL = VOLUME_NAME

local volumes: { [BasePart]: BasePart } = {} -- Bounds -> son volume

function NightRoutes.On(): boolean
	return Switch.On("NightRoutes")
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function finite(value: any): boolean
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function positionOf(instance: Instance): Vector3?
	if instance:IsA("BasePart") then
		return (instance :: BasePart).Position
	elseif instance:IsA("Attachment") then
		return (instance :: Attachment).WorldPosition
	elseif instance:IsA("PVInstance") then
		return (instance :: PVInstance):GetPivot().Position
	end
	return nil
end

-- Cap Look (degrés, Orientation Y de Studio) -> direction à plat.
local function heading(degrees: number): Vector3
	local a = math.rad(degrees)
	return Vector3.new(-math.sin(a), 0, -math.cos(a))
end

-- Centre des points NightPatrol d'une zone (tous, Route ou pas), ou nil.
local function zoneCenter(zone: number): Vector3?
	local sum, count = Vector3.zero, 0
	for _, instance in CollectionService:GetTagged(PATROL_TAG) do
		if Find.inMap(instance) and instance:GetAttribute(ZONE) == zone then
			local position = positionOf(instance)
			if position then
				sum += position
				count += 1
			end
		end
	end
	return if count > 0 then sum / count else nil
end

-- Regard d'un poste sans Look : le mur de nuit de sa zone, sinon le premier par nom ; sans mur, la zone suivante.
local function postLook(zone: number, at: Vector3): Vector3?
	local walls: { Instance } = {}
	for _, instance in CollectionService:GetTagged(WALL_TAG) do
		if instance:IsA("PVInstance") and Find.inMap(instance) then
			table.insert(walls, instance)
		end
	end
	table.sort(walls, function(a: Instance, b: Instance): boolean
		return a.Name < b.Name
	end)
	local wall: Instance? = walls[1]
	for _, instance in walls do
		if instance:GetAttribute(ZONE) == zone then
			wall = instance
			break
		end
	end
	local toward: Vector3? = nil
	if wall then
		toward = flat((wall :: PVInstance):GetPivot().Position - at)
	else
		local nextCenter = zoneCenter(zone + 1)
		local previous = zoneCenter(zone - 1)
		if nextCenter then
			toward = flat(nextCenter - at)
		elseif previous then
			toward = flat(at - previous)
		end
	end
	if toward and toward.Magnitude > 1e-3 then
		return toward.Unit
	end
	return nil
end

function NightRoutes.Collect(warnOnce: (string, string) -> (), zoneCount: number): { [number]: { Route } }
	type Entry = { name: string, position: Vector3, instance: Instance }
	local byZone: { [number]: { [string]: { Entry } } } = {}
	local loose: { [number]: number } = {} -- points sans Route, par zone
	for _, instance in CollectionService:GetTagged(PATROL_TAG) do
		if not Find.inMap(instance) then
			continue
		end
		local zone = instance:GetAttribute(ZONE)
		local position = positionOf(instance)
		if type(zone) ~= "number" or zone % 1 ~= 0 or zone < 1 or zone > zoneCount or position == nil then
			continue -- GuardService le dit déjà (patrolPoints)
		end
		local name = instance:GetAttribute("Route")
		if type(name) ~= "string" or name == "" then
			if name ~= nil then
				warnOnce(`route:{instance:GetFullName()}`, `{instance:GetFullName()} : attribut Route qui n'est pas un texte non vide, point sans route`)
			end
			loose[zone] = (loose[zone] or 0) + 1
			continue
		end
		local store = StoreZone.Contains(position :: Vector3) or StoreZone.Contains((position :: Vector3) + Vector3.new(0, 3, 0))
		if store then
			warnOnce(`routestore:{instance:GetFullName()}`, `{instance:GetFullName()} : point de la route {name} dans le magasin {store.Name} (Bounds), ignoré : les vigiles de nuit n'entrent jamais dans un magasin`)
			continue
		end
		local routes = byZone[zone] or {}
		byZone[zone] = routes
		local list = routes[name] or {}
		routes[name] = list
		table.insert(list, { name = instance.Name, position = position :: Vector3, instance = instance })
	end
	local result: { [number]: { Route } } = {}
	for zone, routes in byZone do
		local names: { string } = {}
		for name in routes do
			table.insert(names, name)
		end
		table.sort(names)
		local list: { Route } = {}
		for _, name in names do
			local entries = routes[name]
			table.sort(entries, function(a: Entry, b: Entry): boolean
				if a.name ~= b.name then
					return a.name < b.name
				end
				return a.position.X < b.position.X
			end)
			local count = #entries
			local mode: any = entries[1].instance:GetAttribute("Mode")
			if mode ~= nil and (type(mode) ~= "string" or not MODES[mode]) then
				warnOnce(`routemode:{zone}:{name}`, `route {name} (zone {zone}) : Mode = {tostring(mode)}, attendu Loop, PingPong ou Post : forme par défaut`)
				mode = nil
			end
			if mode == nil then
				mode = if count >= 3 then "Loop" elseif count == 2 then "PingPong" else "Post"
			elseif mode ~= "Post" and count == 1 then
				warnOnce(`routeone:{zone}:{name}`, `route {name} (zone {zone}) : Mode = {mode} avec un seul point, poste fixe`)
				mode = "Post"
			elseif mode == "Post" and count > 1 then
				warnOnce(`routepost:{zone}:{name}`, `route {name} (zone {zone}) : Mode = Post avec {count} points, seul le premier compte`)
				entries = { entries[1] }
			end
			local route: Route = { name = name, zone = zone, mode = mode, points = {}, pauses = {}, looks = {}, post = nil }
			for index, entry in entries do
				table.insert(route.points, entry.position)
				local pause: any = entry.instance:GetAttribute("Pause")
				if finite(pause) and pause >= 0 and pause <= 30 then
					route.pauses[index] = pause
				elseif pause ~= nil then
					warnOnce(`routepause:{entry.instance:GetFullName()}`, `{entry.instance:GetFullName()} : Pause = {tostring(pause)}, attendu un nombre de 0 à 30 (s) : pause tirée`)
				end
				local look: any = entry.instance:GetAttribute("Look")
				if finite(look) then
					route.looks[index] = heading(look)
				elseif look ~= nil then
					warnOnce(`routelook:{entry.instance:GetFullName()}`, `{entry.instance:GetFullName()} : Look = {tostring(look)}, attendu un nombre (degrés) : ignoré`)
				end
			end
			if mode == "Post" and (route.looks[1] :: Vector3?) == nil then
				route.post = postLook(zone, route.points[1])
			end
			table.insert(list, route)
		end
		if (loose[zone] or 0) > 0 then
			warnOnce(`routeloose:{zone}`, `zone {zone} : {loose[zone]} point(s) {PATROL_TAG} sans attribut Route ignoré(s) : la zone a des rondes nommées`)
		end
		if #list > 0 then
			result[zone] = list
		end
	end
	return result
end

function NightRoutes.Pause(route: Route, index: number): number
	if route.mode == "Post" then
		return math.huge
	end
	local fixed = route.pauses[index]
	if fixed ~= nil then
		return fixed
	end
	local low = if finite(Night.RoutePauseMin) then Night.RoutePauseMin else 2
	local high = if finite(Night.RoutePauseMax) then Night.RoutePauseMax else low
	if high < low then
		high = low
	end
	return low + math.random() * (high - low)
end

function NightRoutes.LookAt(route: Route, index: number): Vector3?
	return route.looks[index] or (if route.mode == "Post" then route.post else nil)
end

-- Balayage : angle = SweepAngle × sin(π × elapsed / SweepTime) autour de `center` (un aller d'un bord à l'autre en
-- SweepTime s), atteint à TURN_RATE au plus (pas de saut à l'arrivée).
function NightRoutes.SweepFrame(cframe: CFrame, center: Vector3, elapsed: number, dt: number): CFrame
	local base = flat(center)
	if base.Magnitude < 1e-3 then
		return cframe
	end
	base = base.Unit
	local amplitude = math.rad(if finite(Night.SweepAngle) then Night.SweepAngle else 45)
	local period = if finite(Night.SweepTime) and Night.SweepTime > 0 then Night.SweepTime else 1.2
	local wanted = amplitude * math.sin(math.pi * elapsed / period)
	local baseYaw = math.atan2(-base.X, -base.Z)
	local look = flat(cframe.LookVector)
	local currentYaw = if look.Magnitude > 1e-3 then math.atan2(-look.X, -look.Z) else baseYaw
	local targetYaw = baseYaw + wanted
	local delta = (targetYaw - currentYaw + math.pi) % (2 * math.pi) - math.pi
	local most = TURN_RATE * math.max(dt, 0)
	local yaw = currentYaw + math.clamp(delta, -most, most)
	local position = cframe.Position
	return CFrame.lookAt(position, position + Vector3.new(-math.sin(yaw), 0, -math.cos(yaw)))
end

function NightRoutes.Crosses(from: Vector3, to: Vector3): boolean
	local offset = to - from
	local length = flat(offset).Magnitude
	local steps = math.max(1, math.ceil(length / SAMPLE))
	for i = 0, steps do
		if StoreZone.Contains(from + offset * (i / steps)) then
			return true
		end
	end
	return false
end

function NightRoutes.Volumes(): number
	local folder = Workspace:FindFirstChild(VOLUME_FOLDER)
	if folder == nil then
		local made = Instance.new("Folder")
		made.Name = VOLUME_FOLDER
		made.Parent = Workspace
		folder = made
	end
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		if not (store:IsA("Model") and Find.inMap(store)) then
			continue
		end
		local bounds = store:FindFirstChild(BOUNDS, true)
		if bounds == nil or not bounds:IsA("BasePart") then
			continue
		end
		local box = bounds :: BasePart
		local volume: BasePart? = volumes[box]
		if volume == nil or volume.Parent ~= folder then
			local made = Instance.new("Part")
			made.Name = VOLUME_NAME
			made.Anchored = true
			made.CanCollide = false
			made.CanQuery = false
			made.CanTouch = false
			made.CastShadow = false
			made.Transparency = 1
			local modifier = Instance.new("PathfindingModifier")
			modifier.Name = VOLUME_NAME
			modifier.Label = VOLUME_NAME
			modifier.PassThrough = false
			modifier.Parent = made
			volumes[box] = made
			volume = made
		end
		local placed = volume :: BasePart
		placed.Size = box.Size
		placed.CFrame = box.CFrame
		placed.Parent = folder
	end
	local count = 0
	for box, volume in volumes do
		if not box:IsDescendantOf(Workspace) or not Find.inMap(box) then
			volume:Destroy()
			volumes[box] = nil
		else
			count += 1
		end
	end
	return count
end

function NightRoutes.Costs(base: { [string]: number }?): { [string]: number }
	local costs: { [string]: number } = {}
	if base then
		for label, cost in base do
			costs[label] = cost
		end
	end
	local cost = Night.RouteStoreCost
	costs[VOLUME_NAME] = if finite(cost) and cost > 1 then cost else 50
	return costs
end

return NightRoutes
