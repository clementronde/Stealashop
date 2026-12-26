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
-- L-1029 (Clément, 26/12, Features.VanCutscene / …Dev) : la même scène au départ du fourgon blindé, avec les plans et les durées du
-- camion, qui suivent le fourgon (Config/ArmoredVan.Cutscene). Attributs d'ArmoredVanService : VanPosition 1 s avant, VanSpawnedAt au
-- départ.
-- Une seule scène à la fois : celle qui arrive remplace celle en cours ; le départ d'un événement n'arrête que la sienne.
--
-- API (banc) : TruckSceneController.GetState() -> { Played, Last, Vault, Van }     Last : dernière raison de ne pas la jouer, ou de sa
--   fin ; Vault, Van : scènes du coffre, du fourgon jouées

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ArmoredVan = require(Shared:WaitForChild("Config"):WaitForChild("ArmoredVan"))
local FortuneTower = require(Shared:WaitForChild("Config"):WaitForChild("FortuneTower"))
local TruckEvent = require(Shared:WaitForChild("Config"):WaitForChild("TruckEvent"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local Folder = script.Parent:WaitForChild("Truck")
local Guide = require(Folder:WaitForChild("Guide"))
local Scene = require(Folder:WaitForChild("Scene"))

local CUT = TruckEvent.Cutscene
local SPAWN_TAG = "TruckSpawn"

-- Un autre événement que le camion : ses deux attributs du Workspace (place, 1 s avant ; heure de l'apparition).
type Show = {
	Switch: string,
	Position: string,
	SpawnedAt: string,
	StreamTime: number,
	StartWindow: number,
	Zone: number,
	Event: () -> Scene.Event,
	Ready: Vector3?, -- place dont la rue vient d'être demandée et reçue
	At: number?, -- apparition de celui qui est suivi
	Played: number,
}

local TruckSceneController = {}

local Net: any = nil
local played = 0
local last: string? = nil
local ready: Vector3? = nil -- place dont la rue vient d'être demandée et reçue
local current: number? = nil -- TruckEndsAt du camion suivi
local owner: any = nil -- à qui est la scène en cours : TruckEvent, ou un Show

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

local function showAnnounced(show: Show)
	local position = Workspace:GetAttribute(show.Position)
	show.Ready = nil
	if typeof(position) ~= "Vector3" or Workspace:GetAttribute(show.SpawnedAt) ~= nil then
		return
	end
	if not LiveFeatures.On(show.Switch) or Scene.Busy() ~= nil then
		return
	end
	if loaded(position, show.Position, show.StreamTime) then
		show.Ready = position
	end
end

-- Un événement arrive (`here`) ou s'en va : la scène en cours s'arrête, sauf si celui qui s'en va n'est pas le sien.
local function stopFor(who: any, here: boolean)
	if here or owner == who then
		Scene.Stop("Gone")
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
		owner = TruckEvent
		played += 1
	end
end

local function changed()
	local endsAt = Workspace:GetAttribute("TruckEndsAt")
	if endsAt == current then
		return
	end
	current = nil
	stopFor(TruckEvent, endsAt ~= nil)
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

-- Plans de Clément et réglages de la Config, lus au premier de chaque sorte.
local function cached(make: () -> Scene.Event): () -> Scene.Event
	local event: Scene.Event? = nil
	return function(): Scene.Event
		local found = event or make()
		event = found
		return found
	end
end

local VAULT = FortuneTower.Cutscene
local vault: Show = {
	Switch = "VaultCutscene",
	Position = "VaultPosition",
	SpawnedAt = "VaultSpawnedAt",
	StreamTime = VAULT.StreamTime,
	StartWindow = VAULT.StartWindow,
	Zone = FortuneTower.Zone,
	Event = cached(function(): Scene.Event
		local arrivee = require(Folder:WaitForChild("CoffreArrivee")) :: any
		local cut = table.clone(arrivee.CUT)
		for key, value in VAULT :: any do
			cut[key] = value
		end
		return { Cut = cut, Impact = arrivee.C.IMPACT, Tag = "FortuneVault", Side = VAULT.Side } -- tag posé par FortuneTowerService
	end),
	Ready = nil,
	At = nil,
	Played = 0,
}

local VAN = ArmoredVan.Cutscene
local van: Show = {
	Switch = "VanCutscene",
	Position = "VanPosition",
	SpawnedAt = "VanSpawnedAt",
	StreamTime = CUT.StreamTime,
	StartWindow = CUT.StartWindow,
	Zone = 1,
	Event = cached(function(): Scene.Event
		local cut = table.clone(CUT) :: any
		cut.Shake = VAN.Shake
		local impact = TruckEvent.ArriveDriveTime + TruckEvent.ArriveSkidTime + TruckEvent.ArriveTipTime -- les instants du camion
		return { Cut = cut, Impact = impact, Tag = "ArmoredVan", Side = VAN.Side, Follow = true, Texts = VAN.Texts :: any } -- tag posé par ArmoredVanService
	end),
	Ready = nil,
	At = nil,
	Played = 0,
}

local function showChanged(show: Show)
	local at = Workspace:GetAttribute(show.SpawnedAt)
	if at == show.At then
		return
	end
	show.At = nil
	stopFor(show, at ~= nil)
	local position = Workspace:GetAttribute(show.Position)
	if type(at) ~= "number" or typeof(position) ~= "Vector3" then
		return
	end
	show.At = at
	if not LiveFeatures.On(show.Switch) then
		return
	end
	local event = show.Event()
	local busy = Scene.Busy()
	if busy then
		done(busy)
	elseif Workspace:GetServerTimeNow() - at > show.StartWindow then
		done("Late")
	elseif show.Ready ~= position or not streetLoaded(position, event.Cut) then
		done("Street")
	elseif Scene.Play({ Zone = show.Zone, Spawn = CFrame.new(position), SpawnedAt = at, Event = event }, done) then
		owner = show
		show.Played += 1
	end
end

function TruckSceneController.GetState(): { Played: number, Last: string?, Vault: number, Van: number }
	return { Played = played, Last = last, Vault = vault.Played, Van = van.Played }
end

function TruckSceneController.Start()
	Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	Workspace:GetAttributeChangedSignal("TruckPosition"):Connect(announced)
	Workspace:GetAttributeChangedSignal("TruckEndsAt"):Connect(changed)
	for _, show in { vault, van } do
		Workspace:GetAttributeChangedSignal(show.Position):Connect(function()
			showAnnounced(show)
		end)
		Workspace:GetAttributeChangedSignal(show.SpawnedAt):Connect(function()
			showChanged(show)
		end)
	end
	changed() -- un camion déjà là : le repère seul
end

return TruckSceneController
