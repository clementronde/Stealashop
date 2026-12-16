--!strict
-- Guard/ConeMatch (serveur, Cantin 06/12 : « parfois, je traverse le faisceau de sa lampe sans réaction visible. Vérifie
-- si le cône que je vois à l'écran correspond à celui que le serveur utilise, notamment quand je frôle le bord, quand je
-- traverse en sprint ou quand le vigile tourne ») : module d'aide de GuardService (sous-dossier : le Loader ne le démarre
-- pas). Interrupteur Features.GuardConeMatch (PROD) / GuardConeMatchDev (DEV et TEST), lu à chaque contrôle (Guard/Switch,
-- Config/LiveFeatures.Hot) ; valeurs : Config/Guards.ConeMatch (V0 Cantin 06/12). Vigile de ronde de jour, avec le
-- braquage sous surveillance (GuardAlert et StoreStealth). Calculs seulement : GuardService donne les poses et la vue.
--
-- Avant : à chaque contrôle (Alert.ScanInterval, 0,1 s), un seul point (le centre du HumanoidRootPart, là où le serveur
-- le reçoit) contre le cône du vigile à sa pose du serveur. Allumé, le serveur voit ce que le joueur voit :
--   1. Balayage : le trajet du joueur depuis le contrôle précédent est recoupé en sous-contrôles (un par SweepStep studs
--      parcourus et par SweepTurn degrés tournés par la lampe, SweepMax au plus), du plus récent au plus ancien ; un
--      seul dans le cône et vu suffit. Un passage de 0,1 s dans la lumière ne tombe plus entre deux contrôles.
--   2. Pose affichée : chaque sous-contrôle se mesure contre la pose (lentille, avant) que le vigile avait Lag(joueur) s
--      plus tôt : celle que l'écran de ce joueur montrait quand son personnage était au point reçu (LagBase + ping ×
--      LagPingFactor, au plus LagMax ; la mesure de Chase.ClientView). Le cône testé tourne avec celui qu'il voit.
--   3. Marge du corps : dans le cône à BodyMargin studs près (bord et bout de la portée) : la lumière qui touche l'épaule
--      ou les pieds compte, plus seulement le centre du HumanoidRootPart (Shared/GuardLightCone.Touch).
--   4. Marge de portée (Cantin 07/12, Features.GuardConeEdgeFix / GuardConeEdgeFixDev, lu à chaque contrôle) : RangeMargin
--      studs de plus au bout de la portée seulement (pas sur les côtés), au point reçu comme dans le balayage : un joueur
--      au bout de la tache dessinée n'est plus manqué pour un petit décalage de position. Coupé : comme avant.
-- La vue reste celle de GuardService (rayons du torse, du genou et de la tête, un seul libre suffit), tirée depuis la
-- lentille de la pose testée vers le corps au point du sous-contrôle.
--
-- API (key : le Model du vigile) :
--   ConeMatch.On() -> boolean
--   ConeMatch.Cfg() -> table
--   ConeMatch.Track(key, now, eye, look)            chaque image (os.clock) : pose du vigile de ronde
--   ConeMatch.PoseAt(key, t) -> (Vector3?, Vector3?)   pose à l'instant t (interpolée ; bornée à l'historique)
--   ConeMatch.Lag(player) -> number
--   ConeMatch.Test(key, player, position, now, eye, look, threeD, sees, walkSpeed?) -> Result
--       eye, look : pose actuelle (prise sans historique) ; sees(from, at) -> boolean : le corps posé en `at` est-il vu
--       depuis `from` ? walkSpeed : marche du joueur (serveur) ; un saut plus long que walkSpeed × TravelFactor × temps +
--       TravelSlack studs entre deux contrôles est une téléportation : pas de balayage
--   ConeMatch.Point(key, player, position, now, eye, look, threeD) -> (boolean, Vector3, Vector3)
--       dans le cône de la pose affichée, marge du corps comprise (sans balayage ni mémoire) ; puis la lentille et
--       l'avant de cette pose (pour le rayon de vue)
--   ConeMatch.Forget(key)
-- L-941 (Cantin 16/12, Features.GuardZoneLight) : Point et Test prennent un dernier argument facultatif `range`, la portée
-- de la lampe de ce vigile (Guard/DayAlert.Range) ; nil : Alert.Range, comme avant.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = (ReplicatedStorage :: any).Shared
local Guards = require(Shared.Config.Guards) :: any
local GuardLightCone = require(Shared.GuardLightCone) :: any
local Switch = require(script.Parent.Switch) :: any

local SWITCH = "GuardConeMatch"
local EDGE_SWITCH = "GuardConeEdgeFix" -- Cantin 07/12 : marge de portée
local GAP = 0.25 -- relevé des poses interrompu plus longtemps : historique vidé (s)

export type Result = {
	seen: boolean, -- un sous-contrôle dans le cône et vu
	inCone: boolean, -- le point reçu (dernier sous-contrôle) dans le cône
	sweptIn: boolean, -- un sous-contrôle d'avant dans le cône alors que le point reçu n'y est pas
	swept: boolean, -- vu grâce à un sous-contrôle d'avant (pas au point reçu)
	edge: number, -- écart du point reçu au bord du cône (degrés ; négatif : dedans)
	distance: number, -- du point reçu à la lentille (studs)
	at: Vector3, -- le point vu (sinon le point reçu)
	eye: Vector3, -- lentille de la pose testée pour le point reçu
	look: Vector3,
	lag: number, -- retard pris (s)
	samples: number, -- sous-contrôles faits
	from: Vector3?, -- point du contrôle précédent (nil : pas de balayage)
	reach: boolean, -- le point compté (vu, sinon le point reçu) n'est dans le cône que grâce à la marge de portée
}

type Pose = { t: number, eye: Vector3, look: Vector3 }
type Last = { position: Vector3, at: number }

local ConeMatch = {}

local histories: { [any]: { Pose } } = setmetatable({}, { __mode = "k" }) :: any
local lasts: { [any]: { [Player]: Last } } = setmetatable({}, { __mode = "k" }) :: any

local function cfg(): any
	return (Guards :: any).ConeMatch
end

-- Marge de portée en plus au bout du cône (studs) ; 0 : interrupteur coupé ou valeur absente.
local function reachOf(c: any): number
	local value = c.RangeMargin
	return if type(value) == "number" and value > 0 and Switch.On(EDGE_SWITCH) then value else 0
end

function ConeMatch.Cfg(): any
	return cfg()
end

function ConeMatch.On(): boolean
	return cfg() ~= nil and Switch.On(SWITCH)
end

function ConeMatch.Track(key: any, now: number, eye: Vector3, look: Vector3)
	local list = histories[key]
	if list == nil then
		list = {}
		histories[key] = list
	end
	local last = list[#list]
	if last ~= nil and now <= last.t then
		return
	end
	if last ~= nil and now - last.t > GAP then
		table.clear(list) -- relevé interrompu (poursuite, retour) : les poses d'avant ne servent plus
	end
	table.insert(list, { t = now, eye = eye, look = look })
	local keep = now - cfg().History
	while #list > 2 and list[2].t <= keep do
		table.remove(list, 1)
	end
end

function ConeMatch.PoseAt(key: any, t: number): (Vector3?, Vector3?)
	local list = histories[key]
	if list == nil or #list == 0 then
		return nil, nil
	end
	local first = list[1]
	if t <= first.t then
		return first.eye, first.look
	end
	for i = #list, 1, -1 do
		local pose = list[i]
		if pose.t <= t then
			local after = list[i + 1]
			if after == nil then
				return pose.eye, pose.look
			end
			local alpha = math.clamp((t - pose.t) / math.max(after.t - pose.t, 1e-6), 0, 1)
			local look = pose.look:Lerp(after.look, alpha)
			return pose.eye:Lerp(after.eye, alpha), if look.Magnitude > 1e-3 then look.Unit else pose.look
		end
	end
	return first.eye, first.look
end

function ConeMatch.Lag(player: Player): number
	local c = cfg()
	local ok, ping = pcall(function(): number
		return player:GetNetworkPing()
	end)
	local network = if ok and type(ping) == "number" and ping == ping and ping > 0 then ping * c.LagPingFactor else 0
	return math.clamp(c.LagBase + network, 0, c.LagMax)
end

function ConeMatch.Forget(key: any)
	histories[key] = nil
	lasts[key] = nil
end

local function poseOr(key: any, t: number, eye: Vector3, look: Vector3): (Vector3, Vector3)
	local pastEye, pastLook = ConeMatch.PoseAt(key, t)
	if pastEye ~= nil and pastLook ~= nil then
		return pastEye, pastLook
	end
	return eye, look
end

function ConeMatch.Point(key: any, player: Player, position: Vector3, now: number, eye: Vector3, look: Vector3, threeD: boolean, range: number?): (boolean, Vector3, Vector3)
	local shownEye, shownLook = poseOr(key, now - ConeMatch.Lag(player), eye, look)
	local inside = GuardLightCone.Touch(shownLook, position - shownEye, threeD, cfg().BodyMargin, reachOf(cfg()), range)
	return inside, shownEye, shownLook
end

function ConeMatch.Test(
	key: any,
	player: Player,
	position: Vector3,
	now: number,
	eye: Vector3,
	look: Vector3,
	threeD: boolean,
	sees: (from: Vector3, at: Vector3) -> boolean,
	walkSpeed: number?,
	range: number?
): Result
	local c = cfg()
	local lag = ConeMatch.Lag(player)
	local margin = c.BodyMargin
	local reach = reachOf(c)
	local limit = (if range ~= nil then range else Guards.Alert.Range) + math.max(margin, 0) -- au-delà : dans le cône grâce à la marge de portée seulement
	local shownEye, shownLook = poseOr(key, now - lag, eye, look)
	local inCone, edge, distance = GuardLightCone.Touch(shownLook, position - shownEye, threeD, margin, reach, range)
	local result: Result = {
		seen = false,
		inCone = inCone,
		sweptIn = false,
		swept = false,
		edge = edge,
		distance = distance,
		at = position,
		eye = shownEye,
		look = shownLook,
		lag = lag,
		samples = 1,
		from = nil,
		reach = inCone == true and reach > 0 and distance > limit,
	}
	local mine = lasts[key]
	if mine == nil then
		mine = setmetatable({}, { __mode = "k" }) :: any
		lasts[key] = mine
	end
	local last = mine[player]
	mine[player] = { position = position, at = now }
	if inCone and sees(shownEye, position) then
		result.seen = true
		return result
	end
	if last == nil then
		return result
	end
	local before: Last = last
	if now - before.at > c.MaxGap or now <= before.at then
		return result
	end
	-- Balayage : du contrôle précédent (exclu : déjà mesuré) au point reçu (déjà mesuré ci-dessus), du plus récent au
	-- plus ancien.
	local start: Vector3 = before.position
	local travel = (position - start).Magnitude
	-- Trajet plus long que ce que sa marche permet (placé par le code, réapparu, renvoyé par l'anti-triche) : ce n'est pas
	-- un trajet, le point seul compte.
	if walkSpeed ~= nil and travel > walkSpeed * c.TravelFactor * (now - before.at) + c.TravelSlack then
		return result
	end
	result.from = start
	local _, lookBefore = poseOr(key, before.at - lag, eye, look)
	local turned = math.deg(math.acos(math.clamp(lookBefore:Dot(shownLook), -1, 1)))
	local count = math.max(math.ceil(travel / math.max(c.SweepStep, 0.1)), math.ceil(turned / math.max(c.SweepTurn, 0.5)))
	count = math.clamp(count, 1, math.max(math.floor(c.SweepMax), 1))
	for i = count - 1, 1, -1 do
		local alpha = i / count
		local point = start:Lerp(position, alpha)
		local t = before.at + (now - before.at) * alpha
		local subEye, subLook = poseOr(key, t - lag, eye, look)
		result.samples += 1
		local touched, _, far = GuardLightCone.Touch(subLook, point - subEye, threeD, margin, reach, range)
		if touched then
			if not inCone then
				result.sweptIn = true
			end
			if sees(subEye, point) then
				result.seen = true
				result.swept = true
				result.at = point
				result.reach = reach > 0 and far > limit
				return result
			end
		end
	end
	return result
end

return ConeMatch
