--!strict
-- ChaseLogCourse (partagé, Cantin 07/12 : « prépare un parcours court avec cinq gestes, dans cet ordre : demi-tour droit
-- sur lui, demi-tour légèrement décalé pour voir s'il me coupe la route, crochet large, arrêt en terrain dégagé, arrêt
-- près d'un rayon. Prépare les logs pour retrouver aussi les captures manquées ») : outil de test TEMPORAIRE de la
-- poursuite du vigile de magasin (Features.ChaseIntercept, ChaseStopCatch), en Studio et dans les jeux DEV et TEST
-- seulement. Rien n'est posé dans la place : quand le serveur pose workspace:SetAttribute("ChaseLog", true) (barre de
-- commande, côté serveur), le relevé [ChaseLog] du serveur (Guard/ChaseLog) et celui du client (ChaseLogController :
-- repères au sol, relevé [ChaseLogClient]) démarrent ; attribut retiré : tout s'arrête.
--
-- Les repères sont calculés par le serveur (Guard/ChaseLog : rayons pour trouver le milieu de la rue et le sol) et
-- publiés dans l'attribut MarkersAttribute du Workspace ; le client les dessine tels quels. Devant la Supérette
-- (STORE_Z1_Superette), dans la rue, le long du couloir en s'éloignant de la zone safe :
--   1  au bout : demi-tour droit sur lui ;          2  près de la vitrine : demi-tour légèrement décalé ;
--   3  au bout, à côté du 1 : crochet large ;       4  au milieu : arrêt net en terrain dégagé ;
--   5 et 5B  dans la Supérette, de part et d'autre du rayon A : arrêt contre le rayon (même côté que lui, ou le rayon
--            entre vous).
-- workspace:SetAttribute("ChaseLogHere", true) repose les repères 1 à 4 devant le premier joueur, dans le sens de son
-- regard (pour choisir soi-même un endroit dégagé).
-- Le numéro de geste est donné par le serveur (attribut GestureAttribute du Player) : hors poursuite, marcher sur un
-- repère choisit son geste ; en poursuite, seul le repère du geste suivant compte ; après une capture, la poursuite
-- suivante ouvre le geste suivant ; workspace:SetAttribute("ChaseLogGesture", N) le force.
--
-- API :
--   ChaseLogCourse.Attribute, StartAttribute, GestureAttribute, DumpAttribute, MarkersAttribute, HereAttribute, StoreName
--   ChaseLogCourse.Gestures                                  texte de chaque geste (1 à 5)
--   ChaseLogCourse.Allowed() -> boolean                      Studio, ou jeu DEV et TEST (Config/ProductIds.IsDev)
--   ChaseLogCourse.Street(origin, outward, along, floorY, far?) -> { Marker }   repères 1 à 4 (calcul pur)
--   ChaseLogCourse.Shelf(store) -> { Marker }                repères 5 et 5B (rayon A de la Supérette), vide sans lui
--   ChaseLogCourse.Encode(markers) -> string, ChaseLogCourse.Decode(text) -> { Marker }
--   ChaseLogCourse.Hit(markers, from, to, radius) -> Marker?  repère croisé par le trajet [from, to] (le plus proche)

local RunService = game:GetService("RunService")

export type Marker = {
	key: string, -- "1", "2", "3", "4", "5", "5B"
	gesture: number,
	text: string,
	position: Vector3, -- au sol
	color: Color3,
}

local ChaseLogCourse = {}

ChaseLogCourse.Attribute = "ChaseLog" -- Workspace : true = relevé et parcours allumés
ChaseLogCourse.StartAttribute = "ChaseLogAt" -- Workspace : heure du serveur du début du relevé (posée par Guard/ChaseLog)
ChaseLogCourse.GestureAttribute = "ChaseLogGesture" -- Player : geste en cours (posé par Guard/ChaseLog) ; Workspace : geste forcé
ChaseLogCourse.DumpAttribute = "ChaseLogDump" -- Workspace : numéro d'un geste dont les lignes gardées sont réécrites d'un bloc
ChaseLogCourse.MarkersAttribute = "ChaseLogMarkers" -- Workspace : repères publiés par le serveur (Encode)
ChaseLogCourse.HereAttribute = "ChaseLogHere" -- Workspace : true = repères 1 à 4 reposés devant le premier joueur
ChaseLogCourse.StoreName = "STORE_Z1_Superette"

ChaseLogCourse.Gestures = {
	[1] = "demi-tour droit sur lui",
	[2] = "demi-tour légèrement décalé",
	[3] = "crochet large",
	[4] = "arrêt en terrain dégagé",
	[5] = "arrêt près d'un rayon",
} :: { [number]: string }

local END_NAME = "Shelf_A_EndA"
local SPINE_NAMES = { "Shelf_A_Spine", "Shelf_A_Top" }
local NEAR = 15 -- repère 2 : à cette distance du point de départ, le long de la rue (studs)
local FAR = 120 -- repères 1 et 3 : au bout (studs)
local ASIDE = 5 -- repères 1 et 3 : de part et d'autre de l'axe (studs)
local SHELF_GAP = 2.5 -- repères 5 et 5B : à cette distance de la face du rayon (studs)
local SHELF_ALONG = 10 -- et à cette distance du bout avant du rayon (studs)

local BLUE = Color3.fromRGB(70, 170, 255)
local ORANGE = Color3.fromRGB(255, 160, 40)
local RED = Color3.fromRGB(255, 70, 60)
local GREEN = Color3.fromRGB(80, 220, 110)
local PURPLE = Color3.fromRGB(190, 120, 255)

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

function ChaseLogCourse.Allowed(): boolean
	if RunService:IsStudio() then
		return true
	end
	local config = script.Parent:FindFirstChild("Config")
	local module = if config then config:FindFirstChild("ProductIds") else nil
	if module == nil then
		return false
	end
	local ok, ids = pcall(require, module :: any)
	return ok and type(ids) == "table" and (ids :: any).IsDev == true
end

-- Repères 1 à 4 : `origin` au milieu de la rue devant la vitrine, `along` le long de la rue (en s'éloignant de la zone
-- safe), `outward` en travers ; `far` : longueur libre le long de la rue (au plus FAR).
function ChaseLogCourse.Street(origin: Vector3, outward: Vector3, along: Vector3, floorY: number, far: number?): { Marker }
	local a = if flat(along).Magnitude > 1e-3 then flat(along).Unit else Vector3.new(1, 0, 0)
	local o = if flat(outward).Magnitude > 1e-3 then flat(outward).Unit else Vector3.new(0, 0, 1)
	local last = math.clamp(far or FAR, NEAR + 30, FAR)
	local function at(alongStuds: number, across: number): Vector3
		local p = origin + a * alongStuds + o * across
		return Vector3.new(p.X, floorY, p.Z)
	end
	return {
		{ key = "1", gesture = 1, text = "1 demi-tour droit sur lui", position = at(last, -ASIDE), color = BLUE },
		{ key = "2", gesture = 2, text = "2 demi-tour décalé : passe à 4-6 studs de lui", position = at(NEAR, 0), color = ORANGE },
		{ key = "3", gesture = 3, text = "3 crochet large : contourne-le à plus de 10 studs", position = at(last, ASIDE), color = RED },
		{ key = "4", gesture = 4, text = "4 arrêt net ici (terrain dégagé)", position = at((NEAR + last) / 2, 0), color = GREEN },
	}
end

-- Repères 5 et 5B : de part et d'autre du rayon A de la Supérette (Shelf_A_EndA, Shelf_A_Spine), comme les repères de
-- Shared/GuardNoticeCourse ; 5 côté allée centrale (côté de la vitrine), 5B côté allée extérieure.
function ChaseLogCourse.Shelf(store: Instance): { Marker }
	local endA = store:FindFirstChild(END_NAME, true)
	if endA == nil or not endA:IsA("BasePart") then
		return {}
	end
	local spine: BasePart? = nil
	for _, name in SPINE_NAMES do
		local found = store:FindFirstChild(name, true)
		if found and found:IsA("BasePart") then
			spine = found
			break
		end
	end
	local window = store:FindFirstChild("Window", true)
	local origin = endA.Position
	local floorY = origin.Y - endA.Size.Y / 2
	local a = if spine then flat(spine.Position - origin) else flat(endA.CFrame.LookVector)
	a = if a.Magnitude > 1e-3 then a.Unit else Vector3.new(0, 0, 1)
	local c = Vector3.new(-a.Z, 0, a.X)
	local windowAt: Vector3? = if window and window:IsA("BasePart")
		then window.Position
		elseif window and window:IsA("Model") then window:GetPivot().Position
		else nil
	if windowAt and flat(windowAt - origin):Dot(c) < 0 then
		c = -c
	end
	local size = endA.Size
	local cf = endA.CFrame
	local half = (math.abs(cf.RightVector:Dot(c)) * size.X + math.abs(cf.UpVector:Dot(c)) * size.Y + math.abs(cf.LookVector:Dot(c)) * size.Z) / 2
	local function at(across: number, alongStuds: number): Vector3
		local p = origin + c * across + a * alongStuds
		return Vector3.new(p.X, floorY, p.Z)
	end
	return {
		{ key = "5", gesture = 5, text = "5 arrêt contre le rayon", position = at(half + SHELF_GAP, SHELF_ALONG), color = PURPLE },
		{ key = "5B", gesture = 5, text = "5B le même, de l'autre côté du rayon", position = at(-(half + SHELF_GAP), SHELF_ALONG), color = PURPLE },
	}
end

function ChaseLogCourse.Encode(markers: { Marker }): string
	local parts = table.create(#markers)
	for _, m in markers do
		local p, c = m.position, m.color
		table.insert(parts, string.format("%s|%d|%.2f,%.2f,%.2f|%d,%d,%d|%s", m.key, m.gesture, p.X, p.Y, p.Z,
			math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255), m.text))
	end
	return table.concat(parts, ";")
end

function ChaseLogCourse.Decode(text: any): { Marker }
	local list: { Marker } = {}
	if type(text) ~= "string" then
		return list
	end
	for chunk in string.gmatch(text, "[^;]+") do
		local key, gesture, x, y, z, r, g, b, label = string.match(chunk, "^([^|]+)|(%d+)|([%-%d%.]+),([%-%d%.]+),([%-%d%.]+)|(%d+),(%d+),(%d+)|(.*)$")
		if key and gesture and x and y and z and r and g and b and label then
			table.insert(list, {
				key = key,
				gesture = tonumber(gesture) :: number,
				text = label,
				position = Vector3.new(tonumber(x) :: number, tonumber(y) :: number, tonumber(z) :: number),
				color = Color3.fromRGB(tonumber(r) :: number, tonumber(g) :: number, tonumber(b) :: number),
			})
		end
	end
	return list
end

-- Le repère dont le centre est à `radius` studs au plus (à plat) du trajet [from, to] ; le plus proche s'il y en a plusieurs.
function ChaseLogCourse.Hit(markers: { Marker }, from: Vector3, to: Vector3, radius: number): Marker?
	local best: Marker? = nil
	local bestDistance = radius
	local move = flat(to - from)
	local length2 = move:Dot(move)
	for _, marker in markers do
		local rel = flat(marker.position - from)
		local t = if length2 > 1e-9 then math.clamp(rel:Dot(move) / length2, 0, 1) else 0
		local distance = (rel - move * t).Magnitude
		if distance <= bestDistance then
			best, bestDistance = marker, distance
		end
	end
	return best
end

return ChaseLogCourse
