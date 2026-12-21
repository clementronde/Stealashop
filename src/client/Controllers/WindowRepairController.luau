--!strict
-- WindowRepairController (client ; Cantin 21/12 : « la vitrine se répare tout de suite avec les ouvriers » ;
-- Features.NpcCatchWorkers / …Dev) : quand la vitrine d'un magasin PNJ est refaite parce qu'un joueur y a été attrapé
-- (StoreHeistService.StepCatchRepair pose l'heure du serveur dans l'attribut WindowRepairAt du magasin), joue devant elle
-- les ouvriers et le nuage de Clément (Controllers/StoreSmash : Nuage, Ouvriers, Cadence de la casse F27, tels quels),
-- pendant Config/StoreSmash.RepairSeconds s. Visuel local seulement, sans son : ni vitre, ni collision, ni caméra touchées.
-- Au-delà de Config/StoreSmash.HearDistance studs, ou appris trop tard (streaming) : rien. Coupé : rien n'est joué.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = (ReplicatedStorage :: any).Shared
local LiveFeatures = require(Shared.LiveFeatures) :: any
local Config = require(Shared.Config.StoreSmash) :: any
local Frame = require(Shared.StoreSmash.Frame) :: any

local STORE_TAG = "NPCStore"
local REPAIR_AT_ATTRIBUTE = "WindowRepairAt" -- StoreHeistService.CatchRepair.Attribute

local WindowRepairController = {}

local running: { [Instance]: () -> () } = {} -- [magasin] = arrêt de la réparation en cours
local watched: { [Instance]: RBXScriptConnection } = {}

local function play(store: Instance)
	local at = store:GetAttribute(REPAIR_AT_ATTRIBUTE)
	if type(at) ~= "number" or LiveFeatures.On("NpcCatchWorkers") ~= true then
		return
	end
	local frame: CFrame? = Frame.Of(store)
	local camera = Workspace.CurrentCamera
	if frame == nil or camera == nil or (camera.CFrame.Position - frame.Position).Magnitude > Config.HearDistance
		or Workspace:GetServerTimeNow() - at >= Config.RepairSeconds
	then
		return
	end
	local previous = running[store]
	if previous then
		previous()
	end
	local folder = Instance.new("Folder")
	folder.Name = `StoreSmash_Repair_{store.Name}` -- préfixe des dossiers de la casse : jamais caché par FilmEaseWalls
	folder.Parent = Workspace
	local connections: { RBXScriptConnection } = {}
	local function stop()
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		folder:Destroy()
		if running[store] == stop then
			running[store] = nil
		end
	end
	running[store] = stop
	local ok, update = pcall(function(): any
		local modules = script.Parent:FindFirstChild("StoreSmash") :: any
		-- Même cadence chez tous les joueurs (graine tirée de l'heure du serveur).
		local beats = (require(modules.Cadence) :: any)(math.floor(at * 10) % 2147483647)
		return (require(modules.Nuage) :: any)(folder, frame, require(modules.Ouvriers) :: any, false, beats)
	end)
	if not ok then
		warn(`[WindowRepair] {store.Name} : {update}`)
		stop()
		return
	end
	table.insert(connections, RunService.RenderStepped:Connect(function()
		local age = Workspace:GetServerTimeNow() - at
		if age >= Config.RepairSeconds or not pcall(update, math.max(age, 0)) then
			stop()
		end
	end))
end

local function watch(store: Instance)
	if watched[store] == nil then
		watched[store] = store:GetAttributeChangedSignal(REPAIR_AT_ATTRIBUTE):Connect(function()
			play(store)
		end)
	end
end

function WindowRepairController.Start()
	CollectionService:GetInstanceAddedSignal(STORE_TAG):Connect(watch)
	CollectionService:GetInstanceRemovedSignal(STORE_TAG):Connect(function(store: Instance)
		local connection = watched[store]
		if connection then
			connection:Disconnect()
			watched[store] = nil
		end
		local stop = running[store]
		if stop then
			stop()
		end
	end)
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		watch(store)
	end
end

return WindowRepairController
