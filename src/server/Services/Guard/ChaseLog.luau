--!strict
-- Guard/ChaseLog (serveur, Cantin 07/12 soir : « réserve les logs aux cas où ils aident à expliquer un problème précis,
-- par exemple si tu vois le vigile te toucher et que la capture ne se déclenche pas ») : module d'aide de GuardService
-- (sous-dossier : le Loader ne le démarre pas). Relevé TEMPORAIRE et MINIMAL de la poursuite du vigile de magasin de
-- jour (poursuite V3), en Studio et dans les jeux DEV et TEST seulement, allumé par
-- workspace:SetAttribute("ChaseLog", true) CÔTÉ SERVEUR (Shared/ChaseLogCourse.Attribute ; tapé dans la vue Client de
-- Studio, l'attribut ne quitte pas le client). Attribut absent : On() rend un booléen gardé, rien n'est calculé.
--
-- Une seule ligne par contact ou quasi-contact : quand le voleur passe à Chase.Close.LogNear (1,5) × la portée d'épaule
-- de la place que le serveur juge (le fantôme de Guard/Close, sinon la place vue du vigile), ou est attrapé :
--   [ChaseLog] <s> <joueur> <vigile> : au plus près N studs de la place jugée (portée face F, épaule S) ; CAPTURE oui
--   (règle) ou non : <raison> (hors portée de combien, mur ou étagère et son nom, autre étage) ; engagement du fantôme
--   (quand, part d'éloignement, rotation) ; point visé (DEVANT ou DERRIÈRE lui, distance, atteignable, temps du vigile
--   et du joueur) ; vitesses ; place jugée, écart au vrai vigile ; retard compensé.
-- <s> = secondes depuis le début du relevé, en heure du serveur : la même base que les lignes [ChaseLogClient] du
-- joueur (client/Controllers/ChaseLogController), qui donnent l'image affichée chez lui au même contact. Aucune ligne
-- par pas, aucun geste à suivre.
-- Relecture : workspace:SetAttribute("ChaseLogDump", true) (n'importe quelle valeur, côté serveur) réimprime d'un bloc
-- les KEEP dernières lignes gardées (le client du joueur, ses lignes [ChaseLogClient]), puis l'attribut est retiré
-- DUMP_RESET s plus tard (la même commande marche de nouveau).
-- Repères facultatifs (aucun relevé n'en dépend) : la rue devant la Supérette et le rayon A, publiés dans l'attribut
-- Course.MarkersAttribute et dessinés chez le joueur ; workspace:SetAttribute("ChaseLogHere", true) repose ceux de la rue
-- devant le premier joueur, dans le sens de son regard.
--
-- API (guard : la table Guard de GuardService) :
--   ChaseLog.On() -> boolean
--   ChaseLog.Watch(guard, player, targetRoot, judged, front, side?, detail?, params, now)   chaque pas de poursuite V3
--   ChaseLog.Capture(guard, player, how, judged, real, charge?, now)                        capture décidée
--   ChaseLog.ChaseStart(guard, player, gap, now), ChaseLog.ChaseEnd(guard, player, reason)
--   ChaseLog.Lines() -> { string }, ChaseLog.Markers() -> { Marker }                        (bancs)
--   Guard/Intercept et Guard/StopCatch (base de repli) : TurnSeen, Turn, Aim, Step, Cross, Near, Stop, Brake, Shown,
--   StopEnd restent appelables et n'écrivent plus rien.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local Chase = require(Shared.Config.Chase) :: any
local CatchReach = require(Shared.CatchReach) :: any
local Course = require(Shared.ChaseLogCourse) :: any
local LiveFeatures = require(Shared.LiveFeatures) :: any
local SafeZone = require(Shared.SafeZone) :: any

local ACTIVE_FOLDER = "ActiveGuards" -- GuardService
local KEEP = 200 -- lignes gardées pour la relecture
local QUIET = 0.3 -- un contact est fini quand le voleur est resté hors du seuil ce temps (s)
local NEAR_DEFAULT = 1.5 -- seuil sans Chase.Close.LogNear : × la portée d'épaule
local DUMP_RESET = 0.5 -- l'attribut ChaseLogDump est retiré ce temps après la relecture (s ; le client le voit passer)

-- Un contact ou quasi-contact en cours (un par vigile).
type Episode = {
	player: Player,
	lastNearAt: number, -- os.clock
	nearest: number, -- distance au plus près, trajet balayé (studs)
	nearestStamp: number, -- s du relevé
	judged: Vector3, -- place jugée au plus près
	real: Vector3, -- vrai vigile à ce moment
	thiefSpeed: number,
	front: number,
	side: number,
	within: boolean, -- à un pas au moins, dans la forme de capture
	blocked: string?, -- dans la forme, mais un mur entre eux : nom de la pièce
	level: boolean, -- même étage (CatchReach.InRange)
	engaged: boolean,
	engagedStamp: number?,
	share: number,
	omega: number,
	aimAhead: number?,
	aimDistance: number?,
	reachable: boolean?,
	tGuard: number?,
	tThief: number?,
	speed: number?,
	offset: number?,
	lag: number?,
	clear: boolean?,
}

local ChaseLog = {}

local allowed = Course.Allowed() == true
local on = false
local startAt = 0
local markers: { any } = {}
local lines: { string } = {}
local episodes: { [any]: Episode } = setmetatable({}, { __mode = "k" }) :: any
local befores: { [any]: Vector3 } = setmetatable({}, { __mode = "k" }) :: any -- écart voleur − place jugée au pas d'avant
local engagedStamps: { [any]: { at: number, stamp: number } } = setmetatable({}, { __mode = "k" }) :: any

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function stamp(): number
	return Workspace:GetServerTimeNow() - startAt
end

local function say(text: string)
	print(text)
	table.insert(lines, text)
	while #lines > KEEP do
		table.remove(lines, 1)
	end
end

local function point(v: Vector3): string
	return string.format("(%.1f, %.1f)", v.X, v.Z)
end

local function nearFactor(): number
	local close = Chase.Close
	local factor: any = if type(close) == "table" then close.LogNear else nil
	return if type(factor) == "number" and factor > 0 then factor else NEAR_DEFAULT
end

---------------------------------------------------------------- repères (facultatifs)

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

-- Repères de la rue autour de `origin` (au sol + 3 studs), `out` en travers de la rue et `along` le long ; posés au sol.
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
	print(string.format("[ChaseLog] %.3f repères (facultatifs) : %s%s", stamp(), if #parts > 0 then table.concat(parts, ", ") else "aucun", if note ~= "" then " ; " .. note else ""))
end

local function buildMarkers()
	local params = rayParams()
	local list: { any } = {}
	local note = Course.StoreName .. " introuvable (repères de la rue : workspace:SetAttribute(\"ChaseLogHere\", true))"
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

-- workspace:SetAttribute("ChaseLogHere", true) : repères de la rue devant le premier joueur, dans le sens de son regard.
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
				if marker.shelf == true then
					table.insert(list, marker) -- les repères du rayon restent
				end
			end
			publish(list, "reposés devant " .. player.Name)
			return
		end
	end
end

---------------------------------------------------------------- relevé

local function start()
	startAt = Workspace:GetServerTimeNow()
	table.clear(lines)
	Workspace:SetAttribute(Course.StartAttribute, startAt)
	local view = Chase.ClientView
	local closeCfg: any = Chase.Close
	print(string.format(
		"[ChaseLog] 0.000 relevé allumé (une ligne par contact ou quasi-contact ; relecture : workspace:SetAttribute(\"ChaseLogDump\", true) côté serveur) : ChaseCloseIntercept %s, ChaseIntercept %s, ChaseStopCatch %s ; portée de contact %s studs ; seuil du relevé %s × la portée d'épaule ; retard compensé %s s + 2 × ping (au plus %s), dont affichage %s s%s",
		if LiveFeatures.On("ChaseCloseIntercept") == true then "allumé" else "coupé",
		if LiveFeatures.On("ChaseIntercept") == true then "allumé" else "coupé",
		if LiveFeatures.On("ChaseStopCatch") == true then "allumé" else "coupé",
		tostring(view.ContactReach or "portée du vigile"), tostring(nearFactor()), tostring(view.BaseSeconds), tostring(view.MaxSeconds), tostring(view.DisplaySeconds),
		if type(closeCfg) == "table" then string.format(" ; interception : portée %s × la croisière, accélération en %s s", tostring(closeCfg.RangeFactor), tostring(closeCfg.AccelSeconds)) else ""))
	local ok, err = pcall(buildMarkers :: any)
	if not ok then
		warn(`[ChaseLog] repères : {err}`)
	end
end

local function finish()
	table.clear(episodes :: any)
	print(string.format("[ChaseLog] %.3f relevé coupé", stamp()))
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

-- workspace:SetAttribute("ChaseLogDump", <n'importe quoi>) : les lignes gardées sont réécrites d'un bloc, puis l'attribut
-- est retiré (la même valeur redéclenche). Le client fait de même pour ses lignes (ChaseLogController).
local function dump()
	local wanted = Workspace:GetAttribute(Course.DumpAttribute)
	if wanted == nil then
		return
	end
	print(string.format("[ChaseLog] --- relecture : %d ligne(s) gardée(s)%s ---", #lines, if on then "" else " (relevé coupé)"))
	for _, text in lines do
		print(text)
	end
	print("[ChaseLog] --- fin de la relecture ---")
	-- Retiré DUMP_RESET s plus tard, pas dans la même image : retiré tout de suite, l'attribut ne changeait jamais chez le
	-- client (posé puis retiré avant la réplication) et sa relecture n'avait pas lieu. Le signal repasse ici avec nil : rien.
	local function reset()
		if Workspace:GetAttribute(Course.DumpAttribute) == wanted then
			Workspace:SetAttribute(Course.DumpAttribute, nil)
		end
	end
	if not pcall(function()
		task.delay(DUMP_RESET, reset)
	end) then
		reset()
	end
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
end

function ChaseLog.On(): boolean
	return on
end

function ChaseLog.Markers(): { any }
	return markers
end

function ChaseLog.Lines(): { string }
	return lines
end

-- Distance au plus près de zéro entre deux écarts (trajet balayé d'un pas à l'autre).
local function swept(before: Vector3?, after: Vector3): number
	if before == nil then
		return after.Magnitude
	end
	local move = after - before
	local length2 = move:Dot(move)
	if length2 <= 1e-9 then
		return after.Magnitude
	end
	local t = math.clamp(-before:Dot(move) / length2, 0, 1)
	return (before + move * t).Magnitude
end

-- Écrit la ligne d'un contact fini. `how` : la règle de la capture, nil sans capture.
local function closeEpisode(guard: any, episode: Episode, how: string?)
	episodes[guard.model] = nil
	local verdict: string
	if how ~= nil then
		verdict = "CAPTURE oui (" .. how .. ")"
	elseif not episode.level then
		verdict = "CAPTURE non : autre étage (plus de 10 studs d'écart en hauteur)"
	elseif episode.within and episode.blocked ~= nil then
		verdict = "CAPTURE non : à portée, mais un mur ou un rayon entre eux (" .. tostring(episode.blocked) .. ")"
	elseif episode.within then
		verdict = "CAPTURE non : à portée, sans règle jouée (à signaler)"
	else
		local reach = if episode.nearest <= episode.side then episode.front else episode.side
		verdict = string.format("CAPTURE non : hors portée de %.2f stud(s)%s", math.max(episode.nearest - reach, 0),
			if episode.nearest <= episode.side then " (passé à l'épaule sans croisement : la portée d'épaule ne compte qu'au croisement)" else "")
	end
	local ghost = ""
	if episode.engaged then
		local since: number = if episode.engagedStamp then episode.nearestStamp - (episode.engagedStamp :: number) else 0
		ghost = string.format(" ; fantôme engagé %.2f s avant (virage reconnu)", math.max(since, 0))
		if episode.aimDistance ~= nil then
			local ahead: number = episode.aimAhead or 0
			local distance: number = episode.aimDistance or 0
			local guardTime: number = episode.tGuard or 0
			local thiefTime: number = episode.tThief or 0
			ghost ..= string.format(", point visé à %.1f studs %s lui, %s (vigile %.2f s, joueur %.2f s)", distance,
				if ahead >= 0 then "DEVANT" else "DERRIÈRE", if episode.reachable == true then "atteignable" else "pas atteignable : le joueur y passe le premier",
				guardTime, thiefTime)
		end
	elseif episode.share == episode.share and episode.clear ~= nil then
		ghost = string.format(" ; fantôme non engagé (%s)", if episode.clear == false then "un obstacle entre le vigile vu et lui"
			else string.format("il fuyait droit devant lui : part d'éloignement %.2f, rotation %.1f rad/s", episode.share, episode.omega))
	end
	local speedText: string = if episode.speed then string.format(", vigile %.1f", episode.speed :: number) else ""
	local offsetText: string = if episode.offset then string.format(", vrai vigile à %.1f studs d'elle", episode.offset :: number) else ""
	local lagText: string = if episode.lag then string.format(" ; retard compensé %.2f s", episode.lag :: number) else ""
	say(string.format("[ChaseLog] %.3f %s %s : au plus près %.2f studs de la place jugée (portée face %.1f, épaule %.1f) ; %s%s ; voleur %.1f studs/s%s ; place jugée %s%s%s",
		episode.nearestStamp, episode.player.Name, tostring(guard.model.Name), episode.nearest, episode.front, episode.side, verdict, ghost,
		episode.thiefSpeed, speedText, point(episode.judged), offsetText, lagText))
end

-- Chaque pas de poursuite V3 du vigile de magasin : `judged` = la place que les règles de capture jugent ; `front` = la
-- portée de contact ; `side` = la portée d'épaule du croisement (nil : le cercle de `front`) ; `detail` = Guard/Close.Detail.
function ChaseLog.Watch(guard: any, player: Player, targetRoot: BasePart, judged: Vector3, front: number, side: number?, detail: any, params: RaycastParams, now: number)
	if not on then
		return
	end
	local key = guard.model
	local thief = targetRoot.Position
	local offset = flat(thief - judged)
	local before: Vector3? = befores[key]
	befores[key] = offset
	local nearest = swept(before, offset)
	local shoulder = side or front
	local episode = episodes[key]
	-- Engagement du fantôme : heure du relevé gardée par engagement (Guard/Close.Detail.engagedAt, os.clock).
	if type(detail) == "table" and detail.engaged == true and type(detail.engagedAt) == "number" then
		local known = engagedStamps[key]
		if known == nil or known.at ~= detail.engagedAt then
			engagedStamps[key] = { at = detail.engagedAt, stamp = stamp() }
		end
	end
	if nearest > nearFactor() * shoulder then
		if episode ~= nil and now - episode.lastNearAt > QUIET then
			closeEpisode(guard, episode, nil)
		end
		return
	end
	if episode == nil or episode.player ~= player then
		local fresh: Episode = {
			player = player,
			lastNearAt = now,
			nearest = math.huge,
			nearestStamp = stamp(),
			judged = judged,
			real = guard.root.Position,
			thiefSpeed = 0,
			front = front,
			side = shoulder,
			within = false,
			level = true,
			engaged = false,
			share = 0 / 0,
			omega = 0,
		}
		episodes[key] = fresh
		episode = fresh
	end
	local current = episode :: Episode
	current.lastNearAt = now
	current.front, current.side = front, shoulder
	if type(detail) == "table" and detail.engaged == true then
		current.engaged = true
		local known = engagedStamps[key]
		current.engagedStamp = if known then known.stamp else current.engagedStamp
	end
	if nearest < current.nearest then
		current.nearest = nearest
		current.nearestStamp = stamp()
		current.judged = judged
		current.real = guard.root.Position
		current.thiefSpeed = flat(targetRoot.AssemblyLinearVelocity).Magnitude
		if type(detail) == "table" then
			current.share, current.omega = detail.share, detail.omega
			current.speed, current.offset, current.lag, current.clear = detail.speed, detail.offset, detail.lag, detail.clear
			if detail.engaged == true then
				current.aimAhead, current.aimDistance = detail.aimAhead, detail.aimDistance
				current.reachable, current.tGuard, current.tThief = detail.reachable, detail.tGuard, detail.tThief
			end
		else
			current.offset = flat(guard.root.Position - judged).Magnitude
		end
	end
	-- Dans la forme de capture à ce pas ? (cercle de face ; au croisement, le corps : Shared/ChaseIntercept.Touch)
	local inside = offset.Magnitude <= front
	if not inside and before ~= nil then
		if side ~= nil then
			local move = offset - before
			local length = move.Magnitude
			if length > 1e-6 then
				local unit = move / length
				local l0 = before:Dot(unit)
				local across = math.abs(before.X * unit.Z - before.Z * unit.X)
				if across <= shoulder then
					local half = front * math.sqrt(math.max(1 - (across / shoulder) ^ 2, 0))
					inside = l0 <= half and l0 + length >= -half
				end
			end
		else
			inside = nearest <= front
		end
	end
	if inside then
		current.within = true
		if not CatchReach.InRange(judged, thief, math.huge) then
			current.level = false
		elseif not CatchReach.CanTouch(judged, targetRoot, params) then
			local hit = Workspace:Raycast(judged, thief - judged, params)
			current.blocked = if hit then hit.Instance.Name else "pièce non relevée"
		else
			current.blocked = nil
		end
	end
end

-- Capture décidée (toute règle) : la ligne du contact en cours est écrite tout de suite. `judged` : distance du voleur à
-- la place jugée ; `real` : au vrai vigile ; `charge` : élan du vigile avant son freinage (Guard/StopCatch), s'il est relevé.
function ChaseLog.Capture(guard: any, player: Player, how: string, judged: number, real: number, _charge: number?, _now: number)
	if not on then
		return
	end
	local key = guard.model
	local episode = episodes[key]
	if episode == nil or episode.player ~= player then
		local root: BasePart = guard.root
		local fresh: Episode = {
			player = player,
			lastNearAt = 0,
			nearest = judged,
			nearestStamp = stamp(),
			judged = root.Position,
			real = root.Position,
			thiefSpeed = 0,
			front = 0,
			side = 0,
			within = true,
			level = true,
			engaged = false,
			share = 0 / 0,
			omega = 0,
			offset = math.abs(real - judged),
		}
		episode = fresh
	end
	closeEpisode(guard, episode :: Episode, how)
	befores[key] = nil
end

function ChaseLog.ChaseStart(guard: any, _player: Player, _gap: number, _now: number)
	episodes[guard.model] = nil
	befores[guard.model] = nil
end

-- Fin de poursuite sans capture : le contact en cours, s'il y en a un, est écrit.
function ChaseLog.ChaseEnd(guard: any, _player: Player, _reason: string)
	if not on then
		return
	end
	local episode = episodes[guard.model]
	if episode ~= nil then
		closeEpisode(guard, episode, nil)
	end
	befores[guard.model] = nil
end

-- Base de repli (Guard/Intercept, Guard/StopCatch, relevé du 07/12 après-midi) : plus aucune ligne par pas ni par geste.
function ChaseLog.TurnSeen(...: any) end
function ChaseLog.Turn(...: any) end
function ChaseLog.Aim(...: any) end
function ChaseLog.Step(...: any) end
function ChaseLog.Cross(...: any) end
function ChaseLog.Near(...: any) end
function ChaseLog.Stop(...: any) end
function ChaseLog.Brake(...: any) end
function ChaseLog.Shown(...: any) end
function ChaseLog.StopEnd(...: any) end

return ChaseLog
