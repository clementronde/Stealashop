--!strict
-- ChaseLogCourse (partagé, Cantin 07/12 soir : parcours court « en pleine rue » et « près d'un rayon » pour rejouer la
-- poursuite à courte distance du vigile de magasin) : outil de test TEMPORAIRE et FACULTATIF (Features.
-- ChaseCloseIntercept, ChaseIntercept, ChaseStopCatch), en Studio et dans les jeux DEV et TEST seulement. Rien n'est posé
-- dans la place : quand le serveur pose workspace:SetAttribute("ChaseLog", true) (barre de commande, VUE SERVEUR), le
-- relevé minimal [ChaseLog] du serveur (Guard/ChaseLog : une ligne par contact ou quasi-contact) et celui du client
-- (ChaseLogController : repères au sol, une ligne [ChaseLogClient] par contact de l'image) démarrent ; attribut retiré :
-- tout s'arrête. Aucun relevé ne dépend des repères ni de l'ordre des gestes.
--
-- Les repères sont calculés par le serveur (Guard/ChaseLog : rayons pour trouver le milieu de la rue et le sol) et
-- publiés dans l'attribut MarkersAttribute du Workspace ; le client les dessine tels quels :
--   RUE et RUE 2   dans la rue devant la Supérette (STORE_Z1_Superette), au milieu, RUE près de la vitrine et RUE 2
--                  LaneLength studs plus loin en s'éloignant de la zone safe : terrain dégagé ;
--   RAYON et RAYON B   dans la Supérette, de part et d'autre du rayon A.
-- Les six gestes à faire quand le vigile est sur le joueur, dans la rue puis autour du rayon (Gestures) : demi-tour
-- droit sur lui ; demi-tour décalé vers son épaule ; cercle serré autour de lui ; grande courbe ; changements de côté
-- répétés ; arrêt net.
-- workspace:SetAttribute("ChaseLogHere", true) repose les repères de la rue devant le premier joueur, dans le sens de son
-- regard (pour choisir soi-même un endroit dégagé).
--
-- API :
--   ChaseLogCourse.Attribute, StartAttribute, DumpAttribute, MarkersAttribute, HereAttribute, StoreName
--   ChaseLogCourse.Gestures                                  texte de chaque geste (1 à 6)
--   ChaseLogCourse.Allowed() -> boolean                      Studio, ou jeu DEV et TEST (Config/ProductIds.IsDev)
--   ChaseLogCourse.Street(origin, outward, along, floorY, far?) -> { Marker }   repères RUE et RUE 2 (calcul pur)
--   ChaseLogCourse.Shelf(store) -> { Marker }                repères RAYON et RAYON B (rayon A de la Supérette), vide sans lui
--   ChaseLogCourse.Encode(markers) -> string, ChaseLogCourse.Decode(text) -> { Marker }

local RunService = game:GetService("RunService")

export type Marker = {
	key: string, -- "RUE", "RUE 2", "RAYON", "RAYON B"
	gesture: number, -- 0 (gardé pour le format publié)
	text: string,
	position: Vector3, -- au sol
	color: Color3,
	shelf: boolean?, -- repère du rayon (gardé par ChaseLogHere)
}

local ChaseLogCourse = {}

ChaseLogCourse.Attribute = "ChaseLog" -- Workspace : true = relevé et repères allumés
ChaseLogCourse.StartAttribute = "ChaseLogAt" -- Workspace : heure du serveur du début du relevé (posée par Guard/ChaseLog)
ChaseLogCourse.DumpAttribute = "ChaseLogDump" -- Workspace : n'importe quelle valeur = les lignes gardées sont réécrites d'un bloc
ChaseLogCourse.MarkersAttribute = "ChaseLogMarkers" -- Workspace : repères publiés par le serveur (Encode)
ChaseLogCourse.HereAttribute = "ChaseLogHere" -- Workspace : true = repères de la rue reposés devant le premier joueur
ChaseLogCourse.StoreName = "STORE_Z1_Superette"

ChaseLogCourse.Gestures = {
	[1] = "demi-tour droit sur lui",
	[2] = "demi-tour décalé vers son épaule",
	[3] = "cercle serré autour de lui",
	[4] = "grande courbe",
	[5] = "changements de côté répétés",
	[6] = "arrêt net",
} :: { [number]: string }

local END_NAME = "Shelf_A_EndA"
local SPINE_NAMES = { "Shelf_A_Spine", "Shelf_A_Top" }
local NEAR = 15 -- repère RUE : à cette distance du point de départ, le long de la rue (studs)
local LANE = 60 -- repère RUE 2 : aussi loin du repère RUE (studs), si la rue est libre
local SHELF_GAP = 2.5 -- repères du rayon : à cette distance de la face du rayon (studs)
local SHELF_ALONG = 10 -- et à cette distance du bout avant du rayon (studs)

local BLUE = Color3.fromRGB(70, 170, 255)
local PURPLE = Color3.fromRGB(190, 120, 255)

local STREET_TEXT = "RUE : demi-tour, épaule, cercle, courbe, côtés, arrêt"
local SHELF_TEXT = "RAYON : les mêmes gestes autour du rayon"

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

-- Repères RUE et RUE 2 : `origin` au milieu de la rue devant la vitrine, `along` le long de la rue (en s'éloignant de la
-- zone safe), `outward` en travers ; `far` : longueur libre le long de la rue.
function ChaseLogCourse.Street(origin: Vector3, _outward: Vector3, along: Vector3, floorY: number, far: number?): { Marker }
	local a = if flat(along).Magnitude > 1e-3 then flat(along).Unit else Vector3.new(1, 0, 0)
	local last = math.clamp(far or (NEAR + LANE), NEAR + 20, NEAR + LANE)
	local function at(alongStuds: number): Vector3
		local p = origin + a * alongStuds
		return Vector3.new(p.X, floorY, p.Z)
	end
	return {
		{ key = "RUE", gesture = 0, text = STREET_TEXT, position = at(NEAR), color = BLUE },
		{ key = "RUE 2", gesture = 0, text = "RUE 2 : terrain dégagé jusqu'ici", position = at(last), color = BLUE },
	}
end

-- Repères RAYON et RAYON B : de part et d'autre du rayon A de la Supérette (Shelf_A_EndA, Shelf_A_Spine), comme les
-- repères de Shared/GuardNoticeCourse ; RAYON côté allée centrale (côté de la vitrine), RAYON B côté allée extérieure.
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
		{ key = "RAYON", gesture = 0, text = SHELF_TEXT, position = at(half + SHELF_GAP, SHELF_ALONG), color = PURPLE, shelf = true },
		{ key = "RAYON B", gesture = 0, text = "RAYON B : l'autre côté du rayon", position = at(-(half + SHELF_GAP), SHELF_ALONG), color = PURPLE, shelf = true },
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

return ChaseLogCourse
