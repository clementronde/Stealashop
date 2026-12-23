--!strict
-- TruckSceneController (client ; L-1029, Clément et Cantin 23/12) : chaque camion d'événement est annoncé à tous les joueurs, où
-- qu'ils soient dans la rue : la scène d'arrivée (Truck/Scene, Features.TruckCutscene / …Dev), puis la fumée et l'icône qui le
-- montrent (Truck/Guide, Features.TruckGuide / …Dev). Les deux interrupteurs sont indépendants, relus à chaque camion ; coupés :
-- rien n'est demandé, joué ni montré.
--
-- Source : les attributs du Workspace de TruckEventService (Contract/Attributes). TruckPosition et TruckZone arrivent
-- AnnounceTime s avant le camion : la rue est demandée à Roblox (RequestStreamAroundAsync, StreamTime s au plus), seulement si
-- la scène peut se jouer à ce moment-là. TruckEndsAt arrive avec le camion : apparition = TruckEndsAt − Lifetime. Le sens du
-- camion se lit sur le repère TruckSpawn de Clément : pas chargé, ou pas de sol sous la caméra = rue pas chargée, pas de scène.
-- Pas de scène, scène finie ou passée : le serveur l'apprend (remote TruckSceneDone) et lève la protection.
--
-- API (banc) : TruckSceneController.GetState() -> { Played, Last }     Last : dernière raison de ne pas la jouer, ou de sa fin

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TruckEvent = require(Shared:WaitForChild("Config"):WaitForChild("TruckEvent"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local Folder = script.Parent:WaitForChild("Truck")
local Guide = require(Folder:WaitForChild("Guide"))
local Scene = require(Folder:WaitForChild("Scene"))

local CUT = TruckEvent.Cutscene
local SPAWN_TAG = "TruckSpawn"

local TruckSceneController = {}

local Net: any = nil
local played = 0
local last: string? = nil
local ready: Vector3? = nil -- place dont la rue vient d'être demandée et reçue
local current: number? = nil -- TruckEndsAt du camion suivi

local function done(reason: string)
	last = reason
	if RunService:IsStudio() then
		print(`[TruckScene] scène du camion : {reason}`)
	end
	if Net then
		Net.Client.TruckSceneDone:Fire()
	end
end

-- Place et sens du repère de Clément posé en `position` ; nil : pas chargé chez ce joueur.
local function marker(position: Vector3): CFrame?
	for _, instance in CollectionService:GetTagged(SPAWN_TAG) do
		local frame: CFrame? = nil
		if instance:IsA("Attachment") then
			frame = (instance :: Attachment).WorldCFrame
		elseif instance:IsA("PVInstance") then
			frame = (instance :: PVInstance):GetPivot()
		end
		if frame and instance:IsDescendantOf(Workspace) and (frame.Position - position).Magnitude < 1 then
			return frame
		end
	end
	return nil
end

local function announced()
	local position = Workspace:GetAttribute("TruckPosition")
	ready = nil
	if typeof(position) ~= "Vector3" or Workspace:GetAttribute("TruckEndsAt") ~= nil then
		return
	end
	if not LiveFeatures.On("TruckCutscene") or Scene.Busy() ~= nil or (CUT.OnlyFirst and played > 0) then
		return -- il ne la verra pas : rien à charger
	end
	local from = os.clock()
	local ok = pcall(function()
		(Players.LocalPlayer :: any):RequestStreamAroundAsync(position, CUT.StreamTime)
	end)
	-- Revenu au bout de StreamTime : abandonné par Roblox, la rue n'est pas là.
	if ok and os.clock() - from < CUT.StreamTime and Workspace:GetAttribute("TruckPosition") == position then
		ready = position
	end
end

local function sceneFor(truck: Scene.Truck, frame: CFrame?, position: Vector3)
	local busy = Scene.Busy()
	if busy then
		done(busy)
	elseif CUT.OnlyFirst and played > 0 then
		done("OnlyFirst")
	elseif frame == nil or ready ~= position then
		done("Street")
	elseif Workspace:GetServerTimeNow() - truck.SpawnedAt > CUT.StartWindow then
		done("Late")
	elseif Workspace:Raycast(position + Scene.Street() * CUT.Plans[1].Eye.X + Vector3.new(0, 20, 0), Vector3.new(0, -60, 0)) == nil then
		done("Street")
	elseif Scene.Play(truck, done) then
		played += 1
	end
end

local function changed()
	local endsAt = Workspace:GetAttribute("TruckEndsAt")
	if endsAt == current then
		return
	end
	current = nil
	Scene.Stop("Gone")
	Guide.Stop()
	local position, zone = Workspace:GetAttribute("TruckPosition"), Workspace:GetAttribute("TruckZone")
	if type(endsAt) ~= "number" or typeof(position) ~= "Vector3" or type(zone) ~= "number" then
		return
	end
	current = endsAt
	local frame = marker(position)
	local truck: Scene.Truck = {
		Zone = zone,
		Spawn = frame or CFrame.new(position),
		SpawnedAt = endsAt - TruckEvent.Lifetime,
	}
	if LiveFeatures.On("TruckCutscene") then
		sceneFor(truck, frame, position)
	end
	if LiveFeatures.On("TruckGuide") then
		Guide.Start(truck)
	end
end

function TruckSceneController.GetState(): { Played: number, Last: string? }
	return { Played = played, Last = last }
end

function TruckSceneController.Start()
	Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	Workspace:GetAttributeChangedSignal("TruckPosition"):Connect(announced)
	Workspace:GetAttributeChangedSignal("TruckEndsAt"):Connect(changed)
	changed() -- un camion déjà là : le repère seul
end

return TruckSceneController
