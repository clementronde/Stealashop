--!strict
-- GuardNoticeCourse (partagé, Cantin 06/12 : « prépare un parcours court dans la Supérette et des logs temporaires qui
-- permettent de retrouver aussi un passage manqué. Je ferai trois passages dans l'ordre : je frôle le bord du cône, je
-- le traverse en sprint, puis je me laisse repérer avant de me cacher derrière un rayon ») : outil de test de la
-- détection du vigile de ronde (Features.GuardConeMatch, GuardNoticeTrot), en Studio et dans les jeux DEV et TEST
-- seulement. Rien n'est posé dans la place : quand le serveur pose workspace:SetAttribute("GuardNoticeLog", true)
-- (barre de commande, côté serveur), le relevé [GuardNotice] du serveur (Guard/NoticeLog) et le parcours du client
-- (GuardNoticeCourseController : repères au sol, relevé [GuardNoticeClient]) démarrent ; attribut retiré : tout s'arrête.
-- Ce module donne aux deux la place des repères, calculée dans la Supérette (STORE_Z1_Superette) d'après le bout avant
-- du rayon A (Shelf_A_EndA), son dos (Shelf_A_Spine, sinon Shelf_A_Top) et la vitrine (Window), comme le parcours de
-- GuardNavCourseController, puis gardée dans son volume Bounds :
--   1  départ du passage 1 (frôler le bord du cône) : au fond de l'allée extérieure du rayon A ;
--   2  départ du passage 2 (traverser le cône en sprint) : à un bout de la zone de devant ; 2B : l'arrivée, à l'autre bout ;
--   3  départ du passage 3 (se laisser repérer) : devant le bout du rayon A, côté allée centrale ;
--   C  la cachette du passage 3 : derrière le rayon A, dans l'allée extérieure.
-- Cantin 07/12 (« prépare GuardNoticeLog pour un seul parcours : je passe devant SALE, puis je me cache derrière
-- BREAKFAST » ; Features.GuardStateReadable allumé) : à la place, un parcours court d'un seul passage, calculé d'après le
-- rayon B (Shelf_B_EndA, Shelf_B_Spine, sinon Shelf_B_Top) : 1, le départ, devant la tête de gondole SALE du rayon B ;
-- 2, la cachette, derrière le rayon BREAKFAST (allée de droite). Rayon B introuvable : les repères du 06/12.
-- Le numéro de passage est donné par le serveur (attribut PassAttribute du Player) : il change quand le joueur marche
-- sur un repère de départ, ou tout seul après une pause.
--
-- API :
--   GuardNoticeCourse.Attribute, StartAttribute, PassAttribute, DumpAttribute, StoreName
--   GuardNoticeCourse.Allowed() -> boolean                 Studio, ou jeu DEV et TEST (Config/ProductIds.IsDev)
--   GuardNoticeCourse.FindStore() -> Model?
--   GuardNoticeCourse.Markers(store) -> { Marker }?        nil : rayon A introuvable
--   GuardNoticeCourse.States() -> boolean                  Cantin 07/12 : parcours court « états du vigile » (GuardStateReadable)
--   GuardNoticeCourse.StartAt(markers, position, radius) -> number?   numéro du départ sous `position`

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

export type Marker = {
	key: string, -- "1", "2", "2B", "3", "C"
	text: string,
	position: Vector3, -- au sol
	color: Color3,
	start: number?, -- numéro du passage que ce repère lance
}

local GuardNoticeCourse = {}

GuardNoticeCourse.Attribute = "GuardNoticeLog" -- Workspace : true = relevé et parcours allumés
GuardNoticeCourse.StartAttribute = "GuardNoticeLogAt" -- Workspace : heure du serveur du début du relevé (posée par Guard/NoticeLog)
GuardNoticeCourse.PassAttribute = "GuardNoticePass" -- Player : numéro du passage en cours (posé par Guard/NoticeLog)
GuardNoticeCourse.DumpAttribute = "GuardNoticeDump" -- Workspace : numéro d'un passage dont les lignes gardées sont réécrites d'un bloc
GuardNoticeCourse.StoreName = "STORE_Z1_Superette"

local END_NAME = "Shelf_A_EndA"
local SPINE_NAMES = { "Shelf_A_Spine", "Shelf_A_Top" }
-- Cantin 07/12 (Features.GuardStateReadable) : parcours court « états du vigile », autour du rayon B (BREAKFAST).
local STATES_SWITCH = "GuardStateReadable"
local STATES_END_NAME = "Shelf_B_EndA"
local STATES_SPINE_NAMES = { "Shelf_B_Spine", "Shelf_B_Top" }
local BOUNDS_NAME = "Bounds"
local ASIDE = 4 -- écart des repères au bord du rayon (studs)
local INSET = 2.5 -- repères gardés à cette distance des bords du volume Bounds (studs)

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

function GuardNoticeCourse.Allowed(): boolean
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

function GuardNoticeCourse.FindStore(): Model?
	for _, inst in Workspace:GetDescendants() do
		if inst.Name == GuardNoticeCourse.StoreName and inst:IsA("Model") then
			return inst
		end
	end
	return nil
end

-- Repère d'un rayon du magasin : `at(across, along)` rend le point au sol à `along` studs le long du rayon depuis son
-- bout avant (vers le fond) et `across` studs en travers (vers l'allée centrale, côté de la vitrine), gardé dans le
-- volume Bounds ; `half` : demi-largeur du rayon. nil : bout du rayon introuvable.
local function layout(store: Model, endName: string, spineNames: { string }): (((across: number, along: number) -> Vector3)?, number)
	local endA = store:FindFirstChild(endName, true)
	if endA == nil or not endA:IsA("BasePart") then
		return nil, 0
	end
	local spine: BasePart? = nil
	for _, name in spineNames do
		local found = store:FindFirstChild(name, true)
		if found and found:IsA("BasePart") then
			spine = found
			break
		end
	end
	local window = store:FindFirstChild("Window", true)
	local origin = endA.Position
	local floorY = origin.Y - endA.Size.Y / 2
	-- a : le long du rayon, vers le fond ; c : en travers, vers l'allée centrale (côté de la vitrine).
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
	-- Demi-largeur du rayon : étendue de son bout avant en travers.
	local size = endA.Size
	local cf = endA.CFrame
	local half = (math.abs(cf.RightVector:Dot(c)) * size.X + math.abs(cf.UpVector:Dot(c)) * size.Y + math.abs(cf.LookVector:Dot(c)) * size.Z) / 2
	local bounds = store:FindFirstChild(BOUNDS_NAME, true)
	local box: BasePart? = if bounds and bounds:IsA("BasePart") then bounds else nil
	local function at(across: number, along: number): Vector3
		local p = origin + c * across + a * along
		if box then
			-- Gardé dans le magasin : le vigile ne surveille que son volume Bounds.
			local l = box.CFrame:PointToObjectSpace(p)
			local hx, hz = math.max(box.Size.X / 2 - INSET, 0), math.max(box.Size.Z / 2 - INSET, 0)
			p = box.CFrame:PointToWorldSpace(Vector3.new(math.clamp(l.X, -hx, hx), l.Y, math.clamp(l.Z, -hz, hz)))
		end
		return Vector3.new(p.X, floorY, p.Z)
	end
	return at, half
end

-- Cantin 07/12 (Features.GuardStateReadable / GuardStateReadableDev, lu à chaque appel : Shared/LiveFeatures) : le
-- parcours court « états du vigile » remplace les trois passages du 06/12.
function GuardNoticeCourse.States(): boolean
	local module = script.Parent:FindFirstChild("LiveFeatures")
	if module == nil then
		return false
	end
	local ok, live = pcall(require, module :: any)
	return ok and type(live) == "table" and (live :: any).On(STATES_SWITCH) == true
end

function GuardNoticeCourse.Markers(store: Model): { Marker }?
	local red, green = Color3.fromRGB(255, 70, 60), Color3.fromRGB(80, 220, 110)
	if GuardNoticeCourse.States() then
		-- Un seul passage, deux repères, autour du rayon B (têtes de gondole SALE devant, bandeau BREAKFAST côté allée
		-- centrale) : 1, le départ, devant la tête de gondole SALE du rayon B ; 2, la cachette, derrière le rayon
		-- BREAKFAST (de l'autre côté de son dos, dans l'allée de droite), à 12 studs de son bout avant.
		local atB, halfB = layout(store, STATES_END_NAME, STATES_SPINE_NAMES)
		if atB then
			local short: { Marker } = {
				{ key = "1", text = "1 départ : passe devant SALE", position = atB(0, -7), color = red, start = 1 },
				{ key = "2", text = "2 cache-toi ici (derrière BREAKFAST)", position = atB(-(halfB + ASIDE), 12), color = green },
			}
			return short
		end
	end
	local at, half = layout(store, END_NAME, SPINE_NAMES)
	if at == nil then
		return nil
	end
	local out = -(half + ASIDE)
	local blue, orange = Color3.fromRGB(70, 170, 255), Color3.fromRGB(255, 160, 40)
	local list: { Marker } = {
		{ key = "1", text = "1 départ : frôle le bord du cône", position = at(out, 22), color = blue, start = 1 },
		{ key = "2", text = "2 départ : sprint à travers le cône", position = at(-(half + 13), -7), color = orange, start = 2 },
		{ key = "2B", text = "2 arrivée", position = at(half + 34, -7), color = orange },
		{ key = "3", text = "3 départ : laisse-toi repérer", position = at(half + 5, -6), color = red, start = 3 },
		{ key = "C", text = "C cache-toi ici (derrière le rayon)", position = at(out, 8), color = green },
	}
	return list
end

function GuardNoticeCourse.StartAt(markers: { Marker }, position: Vector3, radius: number): number?
	for _, marker in markers do
		if marker.start ~= nil and flat(marker.position - position).Magnitude <= radius then
			return marker.start
		end
	end
	return nil
end

return GuardNoticeCourse
