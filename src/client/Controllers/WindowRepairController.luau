--!strict
-- WindowRepairController (client) : les ouvriers et le nuage de Clément (Controllers/StoreSmash : Nuage, Ouvriers, Cadence de
-- la casse F27, tels quels) devant une vitre qui se répare, pendant Config/StoreSmash.RepairSeconds s. Chez ce joueur seulement :
-- ni vitre, ni collision, ni caméra touchées ; tout est retiré à la fin.
--   - L-1057 (Features.MomentSounds) : Repair_Hammer à chaque coup de marteau et de hache de Cadence, sur l'ouvrier qui frappe
--     (coupé avec la scène). Son absent, ou coupé : sans son, comme avant.
--   - Cantin 21/12 (Features.NpcCatchWorkers) : vitrine d'un magasin PNJ refaite parce qu'un joueur y a été attrapé.
--   - Cantin 22/12 (« à chaque réparation de vitrine, les ouvriers » ; Features.WindowRepairWorkers) : toute vitrine, et la
--     porte des boutiques des joueurs. WindowService publie l'heure serveur du DÉBUT dans l'attribut WindowRepairAt du magasin
--     ou de la parcelle : réparation prévue, RepairSeconds s avant que la vitre revienne (les ouvriers finissent quand elle
--     revient) ; réparation immédiate (capture, verrou, aube), à cet instant ; retiré à la casse : arrêt net.
--     Vitres `Pane_*` des boutiques, étage compris : trou annoncé par le remote GlassThrow (« Hole »), réparé
--     GlassThrow.HoleDuration s après ; une scène par façade, refaite pour le dernier trou.
--     Rien au-delà de Config/StoreSmash.HearDistance studs, ni pendant sa propre ouverture d'un colis (film de Clément), ni
--     devant un magasin où les ouvriers de la casse F27 travaillent déjà ; RepairMaxScenes scènes au plus (RepairMaxScenesTouch
--     au tactile), les plus proches. Coupé : la capture seule, comme avant.
--   - L-1050 point 4 (Clément 25/12 ; Features.RepairWhenEmpty) : pas d'ouvriers pour une vitre trouée tant que la boutique est
--     ouverte au vol (attribut StealOpen : porte cassée, ou voleurs encore dedans). La porte : l'heure du serveur (WindowService).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local LiveFeatures = require(Shared.LiveFeatures) :: any
local Config = require(Shared.Config.StoreSmash) :: any
local Frame = require(Shared.StoreSmash.Frame) :: any

-- L-1057 (Shared/MomentSounds, Features.MomentSounds) : Repair_Hammer. Absent : rien.
local moments: any = (function(): any
	local module = Shared:FindFirstChild("MomentSounds")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local STORE_TAG = "NPCStore"
local PLOT_TAG = "PlayerPlot"
local REPAIR_AT_ATTRIBUTE = "WindowRepairAt" -- WindowService.Workers.Attribute, StoreHeistService.CatchRepair.Attribute
local STEAL_OPEN_ATTRIBUTE = "StealOpen" -- PvPService
local PROTECTED_ATTRIBUTE = "RevealProtected" -- Shared/ShelfOpenState.ProtectedAttribute : ma cinématique d'ouverture tourne
local FOLDER_PREFIX = "StoreSmash_Repair_" -- « StoreSmash_ » : dossiers de la casse, jamais cachés par FilmEaseWalls
local SMASH_PREFIX = "StoreSmash_"
local SMASH_CREW = "CharpentierBabord" -- groupe créé par Ouvriers : les ouvriers de la casse F27 sont là
local CREWS = { [1] = SMASH_CREW, [-1] = "CharpentierTribord" } -- groupe de l'ouvrier de chaque côté (StoreSmash/Ouvriers)
local BLOWS = { hammer = true, axe = true } -- V0 : outils qui frappent ; perceuse et scie sans son
local BLOW_LATE = 0.15 -- s : coup déjà passé (joueur arrivé en cours, image longue) : pas de son
local SMASH_NEAR = 60 -- studs autour de la façade (deux magasins face à face : 129)
local RECHECK = 0.25 -- s entre deux contrôles (film, casse F27) d'une scène en cours

local WindowRepairController = {}

type Scene = { Stop: () -> (), Position: Vector3 }
local running: { [string]: Scene } = {} -- [façade] = réparation en cours
local watched: { [Instance]: RBXScriptConnection } = {}
local paneEnds: { [string]: number } = {} -- [façade] = os.clock() de la réparation du dernier trou

local function allRepairs(): boolean
	return LiveFeatures.On("WindowRepairWorkers") == true
end

-- Repère d'une façade de boutique (comme Shared/StoreSmash/Frame : origine au sol au milieu de la face de Bounds la plus
-- proche de `point`, +Z vers la rue) et nom de cette face.
local function plotFrame(plot: Instance, point: Vector3): (CFrame?, string)
	local bounds = plot:FindFirstChild("Bounds", true)
	if bounds == nil or not bounds:IsA("BasePart") then
		return nil, ""
	end
	local cf, half = bounds.CFrame, bounds.Size / 2
	local p = cf:PointToObjectSpace(point)
	local axis: Vector3, reach: number, face: string
	if math.abs(p.X) - half.X > math.abs(p.Z) - half.Z then
		axis, reach, face = cf.XVector * (if p.X < 0 then -1 else 1), half.X, if p.X < 0 then "L" else "R"
	else
		axis, reach, face = cf.ZVector * (if p.Z < 0 then -1 else 1), half.Z, if p.Z < 0 then "F" else "B"
	end
	local origin = cf.Position + axis * reach - Vector3.new(0, half.Y, 0)
	return CFrame.lookAt(origin, origin - axis), face
end

-- Façade de la vitrine (magasin PNJ) ou de la porte (boutique) : repère et clé.
local function facadeOf(model: Instance): (CFrame?, string)
	if not CollectionService:HasTag(model, PLOT_TAG) then
		return Frame.Of(model), model.Name
	end
	local door = model:FindFirstChild("PlotDoor", true)
	local window = if door then door:FindFirstChild("Window", true) else nil
	if window == nil or not window:IsA("PVInstance") then
		return nil, model.Name
	end
	local frame, face = plotFrame(model, window:GetPivot().Position)
	return frame, `{model.Name}_{face}`
end

local function smashCrewAt(position: Vector3): boolean
	for _, child in Workspace:GetChildren() do
		if string.sub(child.Name, 1, #SMASH_PREFIX) == SMASH_PREFIX and string.sub(child.Name, 1, #FOLDER_PREFIX) ~= FOLDER_PREFIX then
			local crew = child:FindFirstChild(SMASH_CREW)
			local part = if crew then crew:FindFirstChildWhichIsA("BasePart") else nil
			if part and (part.Position - position).Magnitude <= SMASH_NEAR then
				return true
			end
		end
	end
	return false
end

-- Règles de WindowRepairWorkers à respecter tant que la scène joue.
local function blocked(position: Vector3): boolean
	return Players.LocalPlayer:GetAttribute(PROTECTED_ATTRIBUTE) == true or smashCrewAt(position)
end

-- Une place pour une scène à `distance` studs : la plus lointaine cède si elle est plus loin.
local function makeRoom(camera: Vector3, distance: number): boolean
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local max = if touch then Config.RepairMaxScenesTouch else Config.RepairMaxScenes
	local count, far = 0, distance
	local giveUp: (() -> ())? = nil
	for _, scene in running do
		count += 1
		local d = (scene.Position - camera).Magnitude
		if d > far then
			far, giveUp = d, scene.Stop
		end
	end
	if count < max then
		return true
	end
	if giveUp then
		giveUp()
		return true
	end
	return false
end

-- L-1057 : fait sonner les coups de `beats` (StoreSmash/Cadence) sur leur ouvrier ; rend ce qui joue ceux arrivés à `age`.
local function hammering(folder: Folder, beats: any): (age: number) -> ()
	type Blow = { At: number, Crew: string }
	local blows: { Blow } = {}
	for _, row in beats do
		if BLOWS[row.tool] then
			for _, at in row.hits do
				table.insert(blows, { At = at, Crew = CREWS[row.dir] })
			end
		end
	end
	table.sort(blows, function(a: Blow, b: Blow): boolean
		return a.At < b.At
	end)
	local nextBlow = 1
	return function(age: number)
		while nextBlow <= #blows and age >= blows[nextBlow].At do
			local blow = blows[nextBlow]
			nextBlow += 1
			local crew = if age - blow.At <= BLOW_LATE then folder:FindFirstChild(blow.Crew) else nil
			local worker = if crew then crew:FindFirstChild("Visage") else nil
			if worker then
				moments.Play("Repair_Hammer", worker)
			end
		end
	end
end

-- Joue la réparation de la façade `key`, commencée à l'heure serveur `at`.
local function play(key: string, frame: CFrame?, at: number, seed: number)
	local camera = Workspace.CurrentCamera
	if frame == nil or camera == nil or Workspace:GetServerTimeNow() - at >= Config.RepairSeconds then
		return
	end
	local distance = (camera.CFrame.Position - frame.Position).Magnitude
	if distance > Config.HearDistance then
		return
	end
	local previous = running[key]
	if previous then
		previous.Stop()
	end
	local all = allRepairs()
	if all and (blocked(frame.Position) or not makeRoom(camera.CFrame.Position, distance)) then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_PREFIX .. key
	folder.Parent = Workspace
	local connections: { RBXScriptConnection } = {}
	local scene: Scene
	local function stop()
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		folder:Destroy()
		if running[key] == scene then
			running[key] = nil
		end
	end
	scene = { Stop = stop, Position = frame.Position }
	running[key] = scene
	local hammer: ((number) -> ())? = nil
	local ok, update = pcall(function(): any
		local modules = script.Parent:FindFirstChild("StoreSmash") :: any
		local beats = (require(modules.Cadence) :: any)(seed) -- même graine chez tous les joueurs
		if moments then
			hammer = hammering(folder, beats)
		end
		return (require(modules.Nuage) :: any)(folder, frame, require(modules.Ouvriers) :: any, false, beats)
	end)
	if not ok then
		warn(`[WindowRepair] {key} : {update}`)
		stop()
		return
	end
	local checkedAt = os.clock()
	table.insert(connections, RunService.RenderStepped:Connect(function()
		local age = Workspace:GetServerTimeNow() - at
		if all and os.clock() - checkedAt >= RECHECK then
			checkedAt = os.clock()
			if blocked(frame.Position) then
				stop()
				return
			end
		end
		if age >= Config.RepairSeconds or not pcall(update, math.max(age, 0)) then
			stop()
		elseif hammer then
			hammer(age)
		end
	end))
end

-- Textures du nuage préparées avant la première scène (Nuage sans dossier : comme Navire au début d'une casse).
local function prepare()
	pcall(function()
		(require((script.Parent :: any).StoreSmash.Nuage) :: any)(nil)
	end)
end

local function onRepairAt(model: Instance)
	local all = allRepairs()
	local at = model:GetAttribute(REPAIR_AT_ATTRIBUTE)
	if type(at) ~= "number" then
		if all then
			local _, key = facadeOf(model)
			local scene = running[key]
			if scene then
				scene.Stop() -- recassée pendant la réparation
			end
		end
		return
	end
	if not all and (LiveFeatures.On("NpcCatchWorkers") ~= true or CollectionService:HasTag(model, PLOT_TAG)) then
		return
	end
	local function start()
		if model:GetAttribute(REPAIR_AT_ATTRIBUTE) == at and model:IsDescendantOf(Workspace) then
			local frame, key = facadeOf(model)
			play(key, frame, at, math.floor(at * 10) % 2147483647)
		end
	end
	local wait = at - Workspace:GetServerTimeNow()
	if wait > 0 and all then
		prepare()
		task.delay(wait, start)
	else
		start()
	end
end

local function watch(model: Instance)
	if watched[model] then
		return
	end
	watched[model] = model:GetAttributeChangedSignal(REPAIR_AT_ATTRIBUTE):Connect(function()
		onRepairAt(model)
	end)
	if allRepairs() and model:GetAttribute(REPAIR_AT_ATTRIBUTE) ~= nil then
		onRepairAt(model) -- arrivé (ou rapproché) avant la réparation
	end
end

local function unwatch(model: Instance)
	local connection = watched[model]
	if connection then
		connection:Disconnect()
		watched[model] = nil
	end
	for key, scene in table.clone(running) do
		if key == model.Name or string.sub(key, 1, #model.Name + 1) == model.Name .. "_" then
			scene.Stop()
		end
	end
end

-- Trou dans une vitre d'une boutique : ouvriers pour qu'ils finissent quand il se répare (remote « Repair »).
local function onGlassThrow(kind: string, pane: Instance?, point: Vector3?)
	if kind ~= "Hole" or pane == nil or not pane:IsA("BasePart") or typeof(point) ~= "Vector3" or not allRepairs() then
		return
	end
	local plot: Instance? = pane.Parent
	while plot ~= nil and not CollectionService:HasTag(plot, PLOT_TAG) do
		plot = plot.Parent
	end
	if plot == nil then
		return
	end
	local shop: Instance = plot
	local frame, face = plotFrame(shop, pane.Position)
	local key = `{shop.Name}_{face}`
	local duration = (require(Shared.Config.GlassThrow) :: any).HoleDuration
	local ends = os.clock() + duration
	paneEnds[key] = ends
	local scene = running[key]
	if scene then
		scene.Stop()
	end
	prepare()
	task.delay(math.max(duration - Config.RepairSeconds, 0), function()
		if paneEnds[key] ~= ends then
			return -- un trou plus récent sur cette façade
		end
		paneEnds[key] = nil
		if LiveFeatures.On("RepairWhenEmpty") and shop:GetAttribute(STEAL_OPEN_ATTRIBUTE) == true then
			return
		end
		if running[key] == nil then
			local seed = math.floor(math.abs(point.X * 7 + point.Y * 31 + point.Z * 113) * 100) % 2147483647 -- point du serveur
			play(key, frame, Workspace:GetServerTimeNow() + (ends - os.clock()) - Config.RepairSeconds, seed)
		end
	end)
end

function WindowRepairController.Start()
	for _, tag in { STORE_TAG, PLOT_TAG } do
		CollectionService:GetInstanceAddedSignal(tag):Connect(watch)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(unwatch)
		for _, model in CollectionService:GetTagged(tag) do
			watch(model)
		end
	end
	local Net = require(Shared.Net.Net) :: any
	Net.Client.GlassThrow:Connect(onGlassThrow)
end

return WindowRepairController
