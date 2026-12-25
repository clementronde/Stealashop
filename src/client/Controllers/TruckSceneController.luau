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
-- L-1050 point 16 (Features.VaultCutscene / …Dev) : la même scène pour le coffre de la Fortune Tower, avec les plans de Clément
-- (Truck/CoffreArrivee.CUT, complétés par Config/FortuneTower.Cutscene). Attributs de FortuneTowerService : VaultPosition 1 s avant
-- (rue demandée), VaultSpawnedAt quand il est là. Le coffre lui-même tombe sans la scène : FortuneTowerController. Son repère n'est
-- pas demandé (le coffre peut avoir une place calculée) : la scène s'arrête d'elle-même s'il n'est pas arrivé à TruckBy.
--
-- API (banc) : TruckSceneController.GetState() -> { Played, Last, Vault }     Last : dernière raison de ne pas la jouer, ou de sa
--   fin ; Vault : scènes du coffre jouées

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FortuneTower = require(Shared:WaitForChild("Config"):WaitForChild("FortuneTower"))
local TruckEvent = require(Shared:WaitForChild("Config"):WaitForChild("TruckEvent"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local Folder = script.Parent:WaitForChild("Truck")
local Guide = require(Folder:WaitForChild("Guide"))
local Scene = require(Folder:WaitForChild("Scene"))

local CUT = TruckEvent.Cutscene
local SPAWN_TAG = "TruckSpawn"
local VAULT = FortuneTower.Cutscene
local VAULT_TAG = "FortuneVault" -- posé par FortuneTowerService

local TruckSceneController = {}

local Net: any = nil
local played = 0
local last: string? = nil
local ready: Vector3? = nil -- place dont la rue vient d'être demandée et reçue
local current: number? = nil -- TruckEndsAt du camion suivi
local vaultPlayed = 0
local vaultReady: Vector3? = nil -- comme `ready`, pour le coffre
local vaultAt: number? = nil -- VaultSpawnedAt du coffre suivi

local function done(reason: string)
	last = reason
	if RunService:IsStudio() then
		print(`[TruckScene] scène : {reason}`)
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

-- Demande la rue autour de `position`, annoncée par l'attribut `name`. Vrai : reçue à temps, et toujours annoncée.
local function loaded(position: Vector3, name: string, streamTime: number): boolean
	local from = os.clock()
	local ok = pcall(function()
		(Players.LocalPlayer :: any):RequestStreamAroundAsync(position, streamTime)
	end)
	-- Revenu au bout de StreamTime : abandonné par Roblox, la rue n'est pas là.
	return ok and os.clock() - from < streamTime and Workspace:GetAttribute(name) == position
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
	if loaded(position, "TruckPosition", CUT.StreamTime) then
		ready = position
	end
end

local function vaultAnnounced()
	local position = Workspace:GetAttribute("VaultPosition")
	vaultReady = nil
	if typeof(position) ~= "Vector3" or Workspace:GetAttribute("VaultSpawnedAt") ~= nil then
		return
	end
	if not LiveFeatures.On("VaultCutscene") or Scene.Busy() ~= nil then
		return
	end
	if loaded(position, "VaultPosition", VAULT.StreamTime) then
		vaultReady = position
	end
end

-- Un sol sous la première caméra : la rue est là.
local function streetLoaded(position: Vector3, cut: any): boolean
	return Workspace:Raycast(position + Scene.Street() * cut.Plans[1].Eye.X + Vector3.new(0, 20, 0), Vector3.new(0, -60, 0)) ~= nil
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
	elseif not streetLoaded(position, CUT) then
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

-- Plans de Clément et réglages de Config/FortuneTower, lus au premier coffre.
local vaultEvent: Scene.Event? = nil
local function eventOfVault(): Scene.Event
	if vaultEvent then
		return vaultEvent
	end
	local arrivee = require(Folder:WaitForChild("CoffreArrivee")) :: any
	local cut = table.clone(arrivee.CUT)
	for key, value in VAULT :: any do
		cut[key] = value
	end
	local event: Scene.Event = { Cut = cut, Impact = arrivee.C.IMPACT, Tag = VAULT_TAG, Side = VAULT.Side }
	vaultEvent = event
	return event
end

local function vaultChanged()
	local at = Workspace:GetAttribute("VaultSpawnedAt")
	if at == vaultAt then
		return
	end
	vaultAt = nil
	Scene.Stop("Gone")
	local position = Workspace:GetAttribute("VaultPosition")
	if type(at) ~= "number" or typeof(position) ~= "Vector3" then
		return
	end
	vaultAt = at
	if not LiveFeatures.On("VaultCutscene") then
		return
	end
	local event = eventOfVault()
	local busy = Scene.Busy()
	if busy then
		done(busy)
	elseif Workspace:GetServerTimeNow() - at > VAULT.StartWindow then
		done("Late")
	elseif vaultReady ~= position or not streetLoaded(position, event.Cut) then
		done("Street")
	elseif Scene.Play({ Zone = FortuneTower.Zone, Spawn = CFrame.new(position), SpawnedAt = at, Event = event }, done) then
		vaultPlayed += 1
	end
end

function TruckSceneController.GetState(): { Played: number, Last: string?, Vault: number }
	return { Played = played, Last = last, Vault = vaultPlayed }
end

function TruckSceneController.Start()
	Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	Workspace:GetAttributeChangedSignal("TruckPosition"):Connect(announced)
	Workspace:GetAttributeChangedSignal("TruckEndsAt"):Connect(changed)
	Workspace:GetAttributeChangedSignal("VaultPosition"):Connect(vaultAnnounced)
	Workspace:GetAttributeChangedSignal("VaultSpawnedAt"):Connect(vaultChanged)
	changed() -- un camion déjà là : le repère seul
end

return TruckSceneController
