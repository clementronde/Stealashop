--!strict
-- Guard/ChaseLog (serveur, Cantin 07/12 : « prépare un parcours court avec cinq gestes […] Prépare les logs pour retrouver
-- aussi les captures manquées. Pour les demi-tours, relève surtout quand le serveur reconnaît mon changement de
-- direction, quel point le vigile vise alors et à quelle distance nous nous croisons. Pour les arrêts, relève le
-- freinage, le premier contact apparent et la décision du serveur ») : module d'aide de GuardService (sous-dossier : le
-- Loader ne le démarre pas). Relevé TEMPORAIRE de la poursuite du vigile de magasin de jour (poursuite V3), en Studio et
-- dans les jeux DEV et TEST seulement, allumé par workspace:SetAttribute("ChaseLog", true) côté serveur
-- (Shared/ChaseLogCourse.Attribute). Attribut absent : On() rend un booléen gardé (suivi par un signal), Guard/Intercept
-- et Guard/StopCatch ne calculent rien de plus. Allumé avec les interrupteurs coupés (Features.ChaseIntercept,
-- ChaseStopCatch), il écrit la poursuite d'avant sans rien y changer (comparaison off / on).
--
-- Lignes : « [ChaseLog] <s> G<geste> <joueur> <vigile> … », <s> = secondes depuis le début du relevé (heure du serveur :
-- la même base que [ChaseLogClient]). Distances en studs entre centres des HumanoidRootPart, à plat.
--   demi-tour   « >>> il revient » (première image où sa course reçue pointe vers le vigile vu) ; « >>> DEMI-TOUR
--               reconnu » (confirmé) : délai, écart de côté entre sa course et le vigile vu ; « point visé » : position
--               estimée du voleur et visée d'avant, DEVANT ou DERRIÈRE le vrai vigile, puis le rendez-vous ; « pas » : une
--               ligne par pas pendant l'interception ; « >>> CROISEMENT » : distance au plus près (avec et sans pas de
--               côté), portées de face et d'épaule, capture oui ou non et pourquoi ; « >>> PASSAGE » : passé près du
--               vigile sans demi-tour reconnu (angle, vitesse) ;
--   arrêt       « >>> ARRÊT vu » ; « >>> FREINAGE » (arrêt net du vigile, vitesse horizontale juste avant) ; « >>> CONTACT
--               AFFICHÉ » (le joueur voit le vigile à portée) ; « >>> CAPTURE » (règle, délais) ou « >>> FIN DE L'ARRÊT » ;
--   poursuite   départ, fin, « >>> CAPTURE décidée » (toute règle).
-- Gestes : numéro posé en attribut du Player (Course.GestureAttribute). Hors poursuite, marcher sur un repère choisit son
-- geste ; en poursuite, seul le repère du geste suivant compte ; après une capture, la poursuite suivante ouvre le
-- geste suivant ; workspace:SetAttribute("ChaseLogGesture", N) le force. À chaque changement, une ligne de résumé.
-- Relecture : workspace:SetAttribute("ChaseLogDump", N) réécrit d'un bloc les lignes gardées du geste N.
-- Repères : calculés ici (rayons : milieu de la rue devant la Supérette, sens qui s'éloigne de la zone safe, sol) et
-- publiés dans l'attribut Course.MarkersAttribute ; workspace:SetAttribute("ChaseLogHere", true) repose les repères 1 à 4
-- devant le premier joueur, dans le sens de son regard.
--
-- API (guard : la table Guard de GuardService) :
--   ChaseLog.On() -> boolean
--   Guard/Intercept : TurnSeen, Turn, Aim, Step, Cross, Near
--   Guard/StopCatch : Stop, Brake, Shown, StopEnd
--   GuardService    : ChaseStart(guard, player, gap, now), ChaseEnd(guard, player, reason),
--                     Capture(guard, player, how, judged, real, charge?, now)
--   ChaseLog.Markers() -> { Marker }, ChaseLog.GestureOf(player) -> number      (bancs)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local Chase = require(Shared.Config.Chase) :: any
local Course = require(Shared.ChaseLogCourse) :: any
local LiveFeatures = require(Shared.LiveFeatures) :: any
local SafeZone = require(Shared.SafeZone) :: any
-- Guard/ClientView (relevé des places du vigile) : chargé s'il est là.
local ClientView: any = (function(): any
	local ok, result = pcall(function(): any
		return require((script.Parent :: any).ClientView)
	end)
	return if ok and type(result) == "table" then result else nil
end)() :: any

local ACTIVE_FOLDER = "ActiveGuards" -- GuardService
local TARGET_ATTRIBUTE = "TargetUserId" -- GuardService
local RADIUS = 4 -- un repère est croisé à cette distance de son centre (studs)
local STORE_MAX = 6000 -- lignes gardées pour la relecture d'un geste, au plus
local NEAR = 15 -- « PASSAGE » : passé à moins de ceci du vigile vu sans demi-tour reconnu (studs)
local LAST_GESTURE = 5

type Pass = { nearest: number, seen: number, caught: boolean }
type Gesture = {
	number: number,
	startedAt: number, -- s du relevé
	closed: boolean, -- une capture a eu lieu dans ce geste
	turns: number,
	passes: { Pass },
	stops: number,
	missed: number, -- passages près du vigile sans demi-tour reconnu
	captures: { string },
	chases: number,
}
type NearTrack = { min: number, angle: number, speed: number, covered: boolean }

local ChaseLog = {}

local allowed = Course.Allowed() == true
local on = false
local startAt = 0
local markers: { any } = {}
local gestures: { [Player]: Gesture } = {}
local lastPlace: { [Player]: Vector3 } = {}
local nears: { [any]: NearTrack } = setmetatable({}, { __mode = "k" }) :: any
local turning: { [any]: boolean } = setmetatable({}, { __mode = "k" }) :: any -- par modèle de vigile : interception en cours
local stored: { [number]: { string } } = {}
local storedCount = 0
local beat: RBXScriptConnection? = nil
local forced: any = nil

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function stamp(): number
	return Workspace:GetServerTimeNow() - startAt
end

local function say(gesture: number, text: string)
	print(text)
	if storedCount < STORE_MAX then
		local list = stored[gesture]
		if list == nil then
			list = {}
			stored[gesture] = list
		end
		table.insert(list, text)
		storedCount += 1
	end
end

local function point(v: Vector3): string
	return string.format("(%.1f, %.1f)", v.X, v.Z)
end

local function side(ahead: number): string
	return if ahead >= 0 then "DEVANT" else "DERRIÈRE"
end

local function newGesture(number: number): Gesture
	return { number = number, startedAt = stamp(), closed = false, turns = 0, passes = {}, stops = 0, missed = 0, captures = {}, chases = 0 }
end

local function gestureOf(player: Player): Gesture
	local gesture = gestures[player]
	if gesture == nil then
		gesture = newGesture(0)
		gestures[player] = gesture
		pcall(function()
			player:SetAttribute(Course.GestureAttribute, 0)
		end)
	end
	return gesture
end

-- Texte d'un geste du parcours (Shared/ChaseLogCourse.Gestures), « hors parcours » sinon.
local function gestureName(number: number): string
	local name: any = Course.Gestures[number]
	return if type(name) == "string" then name else "hors parcours"
end

local function head(player: Player, guard: any): string
	return string.format("[ChaseLog] %.3f G%d %s %s", stamp(), gestureOf(player).number, player.Name, if guard then tostring(guard.model.Name) else "-")
end

local function summary(player: Player, gesture: Gesture)
	if gesture.turns == 0 and #gesture.passes == 0 and gesture.stops == 0 and #gesture.captures == 0 and gesture.chases == 0 and gesture.missed == 0 then
		return
	end
	local passes = {}
	for _, pass in gesture.passes do
		table.insert(passes, string.format("%.2f studs (%.2f sans pas de côté)%s", pass.nearest, pass.seen, if pass.caught then ", attrapé" else ", PAS attrapé"))
	end
	say(gesture.number, string.format(
		"[ChaseLog] %.3f résumé G%d %s (%s) : durée %.1f s ; poursuites %d ; demi-tours reconnus %d ; croisements %d%s ; passages sans demi-tour reconnu %d ; arrêts %d ; captures %d%s",
		stamp(), gesture.number, player.Name, gestureName(gesture.number), stamp() - gesture.startedAt, gesture.chases,
		gesture.turns, #gesture.passes, if #passes > 0 then " : " .. table.concat(passes, " ; ") else "", gesture.missed, gesture.stops,
		#gesture.captures, if #gesture.captures > 0 then " (" .. table.concat(gesture.captures, ", ") .. ")" else ""))
end

local function setGesture(player: Player, number: number, why: string): Gesture
	local old = gestures[player]
	if old then
		summary(player, old)
	end
	local gesture = newGesture(number)
	gestures[player] = gesture
	pcall(function()
		player:SetAttribute(Course.GestureAttribute, number)
	end)
	say(number, string.format("[ChaseLog] %.3f %s : geste %d (%s) : %s", stamp(), player.Name, number, why, gestureName(number)))
	return gesture
end

---------------------------------------------------------------- repères

local function rayParams(): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true
	params.IgnoreWater = true
	local ignored: { Instance } = {}
	local folder = Workspace:FindFirstChild(ACTIVE_FOLDER)
	if folder then
		table.insert(ignored, folder)
	end
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character then
			table.insert(ignored, character)
		end
	end
	params.FilterDescendantsInstances = ignored
	return params
end

-- Longueur libre depuis `from` le long de `direction` (unitaire), au plus `most` studs.
local function free(from: Vector3, direction: Vector3, most: number, params: RaycastParams): number
	local hit = Workspace:Raycast(from, direction * most, params)
	return if hit then (hit.Position - from).Magnitude else most
end

-- Hauteur du sol sous `p` (rayon vers le bas depuis 10 studs plus haut), sinon `fallback`.
local function groundY(p: Vector3, fallback: number, params: RaycastParams): number
	local hit = Workspace:Raycast(p + Vector3.new(0, 10, 0), Vector3.new(0, -40, 0), params)
	return if hit then hit.Position.Y else fallback
end

-- Repères 1 à 4 autour de `origin` (au sol + 3 studs), `out` en travers de la rue et `along` le long ; chacun posé au sol.
local function street(origin: Vector3, out: Vector3, along: Vector3, floorY: number, far: number, params: RaycastParams): { any }
	local list: { any } = Course.Street(origin, out, along, floorY, far)
	for _, marker in list do
		local p: Vector3 = marker.position
		marker.position = Vector3.new(p.X, groundY(Vector3.new(p.X, floorY + 3, p.Z), floorY, params), p.Z)
	end
	return list
end

local function findStore(): Instance?
	for _, inst in Workspace:GetDescendants() do
		if inst.Name == Course.StoreName and inst:IsA("Model") then
			return inst
		end
	end
	return nil
end

-- Repères de la rue devant la Supérette : milieu de la rue (rayon vers la façade d'en face), sens qui s'éloigne de la
-- zone safe (à défaut : le plus long trajet libre), longueur libre.
local function storeStreet(store: Model, params: RaycastParams): ({ any }, string)
	local window = store:FindFirstChild("Window", true)
	local windowAt: Vector3? = if window and window:IsA("BasePart")
		then window.Position
		elseif window and window:IsA("Model") then window:GetPivot().Position
		else nil
	if windowAt == nil then
		return {}, "vitrine introuvable"
	end
	local out = flat(windowAt - store:GetPivot().Position)
	if out.Magnitude < 1e-3 then
		return {}, "sens de la rue introuvable"
	end
	out = out.Unit
	local floorY = groundY(windowAt + out * 6, windowAt.Y - 4, params)
	local base = Vector3.new(windowAt.X, floorY + 3, windowAt.Z) + out * 6
	local width = free(base, out, 120, params)
	local center = base + out * math.clamp(width / 2, 6, 40)
	local a = Vector3.new(-out.Z, 0, out.X)
	local safePlus, safeMinus = SafeZone.Distance(center + a * 80), SafeZone.Distance(center - a * 80)
	local freePlus, freeMinus = free(center, a, 160, params), free(center, -a, 160, params)
	local plus: boolean
	if math.abs(safePlus - safeMinus) > 10 and safePlus < math.huge and safeMinus < math.huge then
		plus = safePlus > safeMinus
	else
		plus = freePlus >= freeMinus
	end
	local along = if plus then a else -a
	local far = (if plus then freePlus else freeMinus) - 8
	return street(center, out, along, floorY, far, params),
		string.format("rue large de %.0f studs devant la vitrine, %.0f studs libres le long de la rue", width + 6, far + 8)
end

local function publish(list: { any }, note: string)
	markers = list
	Workspace:SetAttribute(Course.MarkersAttribute, Course.Encode(list))
	local parts = {}
	for _, marker in list do
		table.insert(parts, string.format("%s %s", marker.key, point(marker.position)))
	end
	print(string.format("[ChaseLog] %.3f repères : %s%s", stamp(), if #parts > 0 then table.concat(parts, ", ") else "aucun", if note ~= "" then " ; " .. note else ""))
end

local function buildMarkers()
	local params = rayParams()
	local list: { any } = {}
	local note = Course.StoreName .. " introuvable (repères 1 à 4 : workspace:SetAttribute(\"ChaseLogHere\", true))"
	local store = findStore()
	if store and store:IsA("Model") then
		local found, text = storeStreet(store, params)
		list, note = found, text
		for _, marker in Course.Shelf(store) do
			table.insert(list, marker)
		end
	end
	publish(list, note)
end

-- workspace:SetAttribute("ChaseLogHere", true) : repères 1 à 4 devant le premier joueur, dans le sens de son regard.
local function buildHere()
	if not on or Workspace:GetAttribute(Course.HereAttribute) ~= true then
		return
	end
	Workspace:SetAttribute(Course.HereAttribute, nil)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if root and root:IsA("BasePart") then
			local params = rayParams()
			local look = flat(root.CFrame.LookVector)
			local along = if look.Magnitude > 1e-3 then look.Unit else Vector3.new(0, 0, -1)
			local out = Vector3.new(-along.Z, 0, along.X)
			local floorY = groundY(root.Position, root.Position.Y - 3, params)
			local origin = Vector3.new(root.Position.X, floorY + 3, root.Position.Z)
			local list = street(origin, out, along, floorY, free(origin, along, 160, params) - 8, params)
			for _, marker in markers do
				if marker.gesture == LAST_GESTURE then
					table.insert(list, marker) -- les repères du rayon restent
				end
			end
			publish(list, "reposés devant " .. player.Name)
			return
		end
	end
end

---------------------------------------------------------------- gestes

local function chased(player: Player): boolean
	local folder = Workspace:FindFirstChild(ACTIVE_FOLDER)
	if folder then
		for _, model in folder:GetChildren() do
			if model:GetAttribute(TARGET_ATTRIBUTE) == player.UserId then
				return true
			end
		end
	end
	return false
end

-- Chaque image : repère croisé par chaque joueur (trajet depuis l'image d'avant), geste forcé.
local function step()
	local wanted = Workspace:GetAttribute(Course.GestureAttribute)
	if wanted ~= forced then
		forced = wanted
		if type(wanted) == "number" then
			for _, player in Players:GetPlayers() do
				setGesture(player, wanted, "forcé")
			end
		end
	end
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if root == nil or not root:IsA("BasePart") then
			lastPlace[player] = nil
			continue
		end
		local position = root.Position
		local before = lastPlace[player] or position
		lastPlace[player] = position
		if flat(position - before).Magnitude > 40 then
			continue -- téléporté (placé par le code, réapparu) : pas un trajet
		end
		local marker = Course.Hit(markers, before, position, RADIUS)
		if marker ~= nil then
			local gesture = gestureOf(player)
			if marker.gesture ~= gesture.number and (marker.gesture == gesture.number + 1 or not chased(player)) then
				setGesture(player, marker.gesture, "repère " .. marker.key)
			end
		end
	end
end

local function start()
	startAt = Workspace:GetServerTimeNow()
	table.clear(gestures)
	table.clear(lastPlace)
	table.clear(stored)
	storedCount = 0
	forced = Workspace:GetAttribute(Course.GestureAttribute)
	Workspace:SetAttribute(Course.StartAttribute, startAt)
	local icfg, scfg, view = Chase.Intercept, Chase.StopCatch, Chase.ClientView
	print(string.format(
		"[ChaseLog] 0.000 début du relevé : ChaseIntercept %s (revient à %s° au plus de la droite vers le vigile, confirmé en %s s, pas de côté %s studs à %s studs/s) ; ChaseStopCatch %s (à l'arrêt depuis %s s, approche directe à %s studs) ; portée de contact %s studs ; retard compensé %s s + 2 × ping (au plus %s), dont affichage %s s",
		if LiveFeatures.On("ChaseIntercept") == true then "allumé" else "coupé",
		tostring(icfg and icfg.TurnAngle), tostring(icfg and icfg.ConfirmSeconds), tostring(icfg and icfg.SideStepMax), tostring(icfg and icfg.SideSpeed),
		if LiveFeatures.On("ChaseStopCatch") == true then "allumé" else "coupé",
		tostring(scfg and scfg.StillSeconds), tostring(scfg and scfg.DirectRange),
		tostring(view.ContactReach or "portée du vigile"), tostring(view.BaseSeconds), tostring(view.MaxSeconds), tostring(view.DisplaySeconds)))
	local ok, err = pcall(buildMarkers :: any)
	if not ok then
		warn(`[ChaseLog] repères : {err}`)
	end
	if beat == nil then
		beat = RunService.Heartbeat:Connect(function()
			local stepped, failure = pcall(step :: any)
			if not stepped then
				warn(`[ChaseLog] {failure}`)
			end
		end)
	end
end

local function finish()
	if beat then
		beat:Disconnect()
		beat = nil
	end
	for player, gesture in gestures do
		summary(player, gesture)
		pcall(function()
			player:SetAttribute(Course.GestureAttribute, nil)
		end)
	end
	table.clear(gestures)
	print(string.format("[ChaseLog] %.3f fin du relevé", stamp()))
	Workspace:SetAttribute(Course.StartAttribute, nil)
	Workspace:SetAttribute(Course.MarkersAttribute, nil)
	markers = {}
end

local function refresh()
	local wanted = allowed and Workspace:GetAttribute(Course.Attribute) == true
	if wanted == on then
		return
	end
	on = wanted
	if wanted then
		start()
	else
		finish()
	end
end

-- workspace:SetAttribute("ChaseLogDump", N) : les lignes gardées du geste N sont réécrites d'un bloc (nil puis N pour
-- recommencer). Le client fait de même (ChaseLogController).
local function dump()
	local wanted = Workspace:GetAttribute(Course.DumpAttribute)
	if type(wanted) ~= "number" then
		return
	end
	local list: { string } = stored[wanted] or {}
	print(string.format("[ChaseLog] --- relecture du geste %d : %d ligne(s) ---", wanted, #list))
	for _, text in list do
		print(text)
	end
	print(string.format("[ChaseLog] --- fin de la relecture du geste %d ---", wanted))
end

if allowed then
	local ok = pcall(function()
		Workspace:GetAttributeChangedSignal(Course.Attribute):Connect(refresh)
		Workspace:GetAttributeChangedSignal(Course.DumpAttribute):Connect(dump)
		Workspace:GetAttributeChangedSignal(Course.HereAttribute):Connect(function()
			local built, err = pcall(buildHere :: any)
			if not built then
				warn(`[ChaseLog] repères : {err}`)
			end
		end)
	end)
	if ok then
		refresh()
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		gestures[player] = nil
		lastPlace[player] = nil
	end)
end

function ChaseLog.On(): boolean
	return on
end

function ChaseLog.Markers(): { any }
	return markers
end

function ChaseLog.GestureOf(player: Player): number
	return gestureOf(player).number
end

---------------------------------------------------------------- demi-tour (Guard/Intercept)

function ChaseLog.TurnSeen(guard: any, player: Player, angle: number, speed: number, distance: number, _now: number)
	if not on then
		return
	end
	say(gestureOf(player).number, string.format("%s >>> il revient vers le vigile : course reçue à %.1f studs/s, à %.0f° de la droite vers lui, vigile vu à %.1f studs (vrai vigile à %.1f)",
		head(player, guard), speed, angle, distance, flat(guard.root.Position - (player.Character :: any).HumanoidRootPart.Position).Magnitude))
end

function ChaseLog.Turn(guard: any, player: Player, info: any, cfg: any, _now: number)
	if not on then
		return
	end
	local gesture = gestureOf(player)
	gesture.turns += 1
	turning[guard.model] = true
	say(gesture.number, string.format("%s >>> DEMI-TOUR reconnu %.3f s après (confirmé en %s s) : course à %.1f studs/s, %.0f° ; vigile vu à %.1f studs ; écart de côté entre sa course et le vigile vu %.2f studs (pas de côté : %s studs au plus à %s studs/s)%s",
		head(player, guard), info.confirmedAt - info.seenAt, tostring(cfg.ConfirmSeconds), info.speed, info.angle, info.distance, info.miss,
		tostring(cfg.SideStepMax), tostring(cfg.SideSpeed), if LiveFeatures.On("ChaseIntercept") == true then "" else " ; ChaseIntercept coupé : relevé seul"))
end

function ChaseLog.Aim(guard: any, info: any, estimate: Vector3, before: Vector3, aim: Vector3)
	local player: Player? = guard.target
	if not on or player == nil then
		return
	end
	local interceptOn = LiveFeatures.On("ChaseIntercept") == true
	-- Locales annotées : le nouveau solveur perd le type des autres arguments de string.format devant un « any or 0 ».
	local estimateAhead: number = info.estimateAhead or 0
	local oldAimAhead: number = info.oldAimAhead or 0
	local aimAhead: number = info.aimAhead or 0
	local aimDistance: number = info.aimDistance or 0
	say(gestureOf(player).number, string.format("%s point visé : position estimée du voleur %s à %.1f studs %s le vigile ; visée d'avant %s à %.1f studs %s lui ; rendez-vous %s à %.1f studs %s lui (%.1f studs de lui)%s",
		head(player, guard), point(estimate), math.abs(estimateAhead), side(estimateAhead),
		point(before), math.abs(oldAimAhead), side(oldAimAhead),
		point(aim), math.abs(aimAhead), side(aimAhead), aimDistance,
		if interceptOn then "" else " ; ChaseIntercept coupé : il garde la visée d'avant"))
end

function ChaseLog.Step(guard: any, player: Player, thief: Vector3, velocity: Vector3, seenAt: Vector3, judged: Vector3, _now: number)
	if not on then
		return
	end
	local target: any = guard.humanoid
	say(gestureOf(player).number, string.format("%s pas : voleur %s course (%.0f, %.0f) ; vigile vu %s, jugé %s ; écart %.2f (vu %.2f) ; vrai vigile %s à %.0f studs/s",
		head(player, guard), point(thief), velocity.X, velocity.Z, point(seenAt), point(judged), flat(thief - judged).Magnitude, flat(thief - seenAt).Magnitude,
		point(guard.root.Position), target.WalkSpeed))
end

function ChaseLog.Cross(guard: any, player: Player, info: any, sideReach: number, _now: number)
	if not on then
		return
	end
	local gesture = gestureOf(player)
	-- Locales annotées (voir ChaseLog.Aim).
	local nearest: number = info.nearest
	local nearestSeen: number = info.nearestSeen
	local stepMax: number = info.stepMax
	local caught: boolean = info.caught == true
	turning[guard.model] = nil
	table.insert(gesture.passes, { nearest = nearest, seen = nearestSeen, caught = caught })
	local interceptOn = LiveFeatures.On("ChaseIntercept") == true
	local front: any = Chase.ClientView.ContactReach
	local frontText: string = if type(front) == "number" then string.format("%.1f", front :: number) else "portée du vigile"
	local verdict: string
	if caught then
		verdict = "oui (" .. tostring(info.how) .. ")"
	elseif not interceptOn then
		verdict = string.format("non : passé à %.2f studs du vigile vu, portée de contact %s (ChaseIntercept coupé : ni pas de côté ni portée d'épaule)", nearestSeen, frontText)
	elseif nearest > sideReach then
		verdict = string.format("non : hors portée, passé à %.2f studs de la place jugée (épaule %.1f, après un pas de côté de %.1f studs)", nearest, sideReach, stepMax)
	else
		verdict = "non : à portée mais pas attrapé (mur entre eux, autre étage, ou retenu trop loin de côté)"
	end
	say(gesture.number, string.format("%s >>> CROISEMENT : au plus près %.2f studs de la place jugée, %.2f du vigile vu (pas de côté fait %.1f studs) ; portées : face %s, épaule %.1f ; CAPTURE %s",
		head(player, guard), nearest, nearestSeen, stepMax, frontText, sideReach, verdict))
end

-- Chaque pas de poursuite (Guard/Intercept) : passage près du vigile vu sans interception (angle ou vitesse hors seuils).
function ChaseLog.Near(guard: any, player: Player, distance: number, angle: number, speed: number, active: boolean, _now: number)
	if not on then
		return
	end
	local track = nears[guard.model]
	if distance > NEAR then
		if track ~= nil then
			nears[guard.model] = nil
			if not track.covered then
				local gesture = gestureOf(player)
				gesture.missed += 1
				local icfg = Chase.Intercept
				say(gesture.number, string.format("%s >>> PASSAGE à %.2f studs du vigile vu SANS demi-tour reconnu : au plus près, sa course à %.1f studs/s faisait %.0f° avec la droite vers lui (seuil %s°)",
					head(player, guard), track.min, track.speed, track.angle, tostring(icfg and icfg.TurnAngle)))
			end
		end
		return
	end
	if track == nil then
		local fresh: NearTrack = { min = distance, angle = angle, speed = speed, covered = active }
		nears[guard.model] = fresh
		track = fresh
	end
	local current = track :: NearTrack
	if active then
		current.covered = true
	end
	if distance < current.min then
		current.min, current.angle, current.speed = distance, angle, speed
	end
end

---------------------------------------------------------------- arrêt (Guard/StopCatch)

function ChaseLog.Stop(guard: any, player: Player, info: any, _now: number)
	if not on then
		return
	end
	local gesture = gestureOf(player)
	gesture.stops += 1
	-- Pendant une interception, l'arrêt est le plus souvent celui de la retenue de sa marche par son client, au contact de
	-- l'image du vigile (Chase.V3.ContactHold), pas un arrêt voulu.
	local switchText: string = if LiveFeatures.On("ChaseStopCatch") == true then "" else " ; ChaseStopCatch coupé : relevé seul"
	local turnText: string = if turning[guard.model] == true then " ; pendant une interception (arrêt sans doute dû à la retenue de sa marche au contact, chez lui)" else ""
	say(gesture.number, string.format("%s >>> ARRÊT vu par le serveur : vigile à %.1f studs, à %.1f studs/s ; retard compensé %.2f s%s%s",
		head(player, guard), info.gapAtStop, info.guardSpeedAtStop, info.lag, switchText, turnText))
end

function ChaseLog.Brake(guard: any, player: Player, info: any, _now: number)
	if not on then
		return
	end
	-- Locales annotées (voir ChaseLog.Aim).
	local brakeGap: number = info.brakeGap or -1
	local brakeAfter: number = (info.brakeAt or info.stopAt) - info.stopAt
	local brakeSpeed: number = info.brakeSpeed or 0
	say(gestureOf(player).number, string.format("%s >>> FREINAGE : vigile arrêté net à %.2f studs du voleur, %.3f s après l'arrêt vu ; vitesse horizontale juste avant %.1f studs/s",
		head(player, guard), brakeGap, brakeAfter, brakeSpeed))
end

function ChaseLog.Shown(guard: any, player: Player, info: any, _now: number)
	if not on then
		return
	end
	-- Locales annotées (voir ChaseLog.Aim).
	local shownGap: number = info.shownGap or -1
	local shownAfter: number = (info.shownAt or info.stopAt) - info.stopAt
	say(gestureOf(player).number, string.format("%s >>> CONTACT AFFICHÉ chez le joueur (prévu) : place du vigile d'il y a %s s à %.2f studs, %.3f s après l'arrêt vu",
		head(player, guard), tostring(Chase.ClientView.DisplaySeconds), shownGap, shownAfter))
end

function ChaseLog.StopEnd(guard: any, player: Player, info: any, reason: string, now: number)
	if not on then
		return
	end
	local gesture = gestureOf(player)
	if info.caughtAt ~= nil then
		local sinceShown = if info.shownAt then string.format("%.3f s après le contact affiché", info.caughtAt - info.shownAt) else "avant tout contact affiché"
		local old = if info.how == "à l'arrêt"
			then string.format(" ; la règle « vue » aurait attendu jusqu'à %.2f s après le contact affiché", info.lag - Chase.ClientView.DisplaySeconds)
			else " ; règle d'avant (elle attend que la place du vigile d'il y a tout le retard compensé soit à portée)"
		say(gesture.number, string.format("%s >>> CAPTURE à l'arrêt : oui (%s), %.3f s après l'arrêt vu, %s%s ; élan avant le freinage %s",
			head(player, guard), tostring(info.how), info.caughtAt - info.stopAt, sinceShown, old,
			if info.brakeSpeed then string.format("%.1f studs/s", info.brakeSpeed) else "non relevé (vigile encore en course)"))
	else
		say(gesture.number, string.format("%s >>> FIN DE L'ARRÊT sans capture : %s après %.3f s ; freinage %s ; contact affiché %s",
			head(player, guard), reason, now - info.stopAt,
			if info.brakeAt then string.format("à %.2f studs", info.brakeGap or -1) else "non",
			if info.shownAt then string.format("oui (%.3f s après l'arrêt vu)", info.shownAt - info.stopAt) else "non"))
	end
end

---------------------------------------------------------------- poursuite (GuardService)

function ChaseLog.ChaseStart(guard: any, player: Player, gap: number, _now: number)
	if not on then
		return
	end
	local gesture = gestureOf(player)
	if gesture.closed and gesture.number >= 1 and gesture.number < LAST_GESTURE then
		gesture = setGesture(player, gesture.number + 1, "suite, après une capture")
	end
	gesture.chases += 1
	say(gesture.number, string.format("%s >>> POURSUITE : départ, vigile à %.1f studs", head(player, guard), gap))
end

function ChaseLog.ChaseEnd(guard: any, player: Player, reason: string)
	if not on then
		return
	end
	say(gestureOf(player).number, string.format("%s >>> FIN de la poursuite sans capture (%s)", head(player, guard), reason))
end

-- `judged` : distance du voleur à la place jugée (place du vigile d'il y a tout le retard compensé, plus le pas de côté) ;
-- `real` : au vrai vigile. Ce que le joueur verra quand la capture lui arrivera : voleur à l'arrêt, la place du vigile
-- d'il y a ClientView.DisplaySeconds s (Guard/ClientView.Place), lue ici ; voleur en course, son client freine l'image
-- du vigile et retient sa marche au contact : la distance affichée est celle de sa ligne [ChaseLogClient] « CAPTURE reçue ».
function ChaseLog.Capture(guard: any, player: Player, how: string, judged: number, real: number, charge: number?, now: number)
	if not on then
		return
	end
	local gesture = gestureOf(player)
	gesture.closed = true
	table.insert(gesture.captures, how)
	local shownText = "distance affichée chez lui : non relevée"
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local display: any = Chase.ClientView.DisplaySeconds
	local still: any = Chase.ClientView.StillSpeed
	local stillSpeed: number = if type(still) == "number" then still :: number else 0
	-- Fonction lue dans une locale et appelée par un cast : le nouveau solveur refuse l'appel d'un champ testé « ~= nil ».
	local readPlace: any = if ClientView ~= nil then ClientView.Place else nil
	if root and root:IsA("BasePart") then
		local speed: number = flat(root.AssemblyLinearVelocity).Magnitude
		if speed >= stillSpeed then
			shownText = string.format("voleur en course à %.1f studs/s : distance affichée chez lui dans [ChaseLogClient] « CAPTURE reçue »", speed)
		elseif readPlace and type(display) == "number" then
			local place: any = (readPlace :: any)(guard.root, now - (display :: number))
			if typeof(place) == "Vector3" then
				local shown: number = flat(root.Position - (place :: Vector3)).Magnitude
				shownText = string.format("voleur à l'arrêt, à %.2f studs du vigile qu'il verra quand elle lui arrivera", shown)
			end
		end
	end
	local chargeText: string = if charge then string.format("%.1f studs/s", charge :: number) else "non relevé"
	say(gesture.number, string.format("%s >>> CAPTURE décidée (%s) : voleur à %.2f studs de la place jugée (vigile d'il y a tout le retard compensé, pas de côté compris), à %.2f studs du vrai vigile ; %s ; élan du vigile %s",
		head(player, guard), how, judged, real, shownText, chargeText))
end

return ChaseLog
