--!strict
-- StoreHazardService (serveur) : pièges des magasins PNJ des zones 7 à 12 (Cantin, 18/12). Features.StoreHazards /
-- StoreHazardsDev, lu à chaque contrôle. Réglages, pièces attendues et calculs : Config/StoreHazards.
--
-- Qui : les joueurs entrés dans un magasin, et eux seuls (attribut StealthStore posé par StoreHeistService, braquage sous
-- surveillance). Aucun joueur dedans, magasin sans dossier `Hazards`, zone avant FirstZone : rien n'est calculé.
-- Quoi, tous les Tick s, avec la position du serveur jugée contre le piège d'il y a un aller simple (celui de son écran) :
--   Camera      vu dans le cône, sans mur entre eux, SeenTime s d'affilée : vigile alerté ;
--   Laser       trajet qui traverse un rayon allumé : vigile alerté ;
--   NoisePlate  pied posé dessus : vigile alerté ;
--   SlowPlate   pied posé dessus : marche × SlowMultiplier pendant SlowTime s.
-- Alerte = GuardService.ChaseIntruder, le chemin de la jauge pleine et de la fin du chrono : le vigile de ronde est réveillé,
-- ses plafonds et sa durée de poursuite sont inchangés. Jamais de mort, d'argent ni d'objet retiré ici.
-- Une seule peine à la fois : rien ne compte pendant l'annonce (AnnounceTime), après un déclenchement (cooldown), pendant
-- une poursuite, pendant le film d'ouverture, invisible, ou vigiles endormis. Le client lit le même état (HazardArmedAt).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config.StoreHazards)
local Net = require(Shared.Net.Net) :: any
local Switch = require(script.Parent.Guard.Switch)
local GuardService = require(script.Parent.GuardService) :: any
local InvisibleService = require(script.Parent.InvisibleService) :: any
local StatsService = require(script.Parent.StatsService)
local StoreHeistService = require(script.Parent.StoreHeistService) :: any

local Rules = Config.Rules
local STORE_ATTRIBUTE = "StealthStore" -- StoreHeistService.Stealth.Attribute
local PROTECTED_ATTRIBUTE = "RevealProtected" -- Shared/ShelfOpenState.ProtectedAttribute
local SLOW_KEY = "StoreHazard"
local IDLE_WAIT = 1 -- interrupteur coupé : relu à ce rythme (s)

type Piece = { Model: Instance, Kind: string, Number: number, Box: BasePart, Pivot: Vector3 }
type Hazards = { Store: Model, Level: Config.Level, Cameras: { Piece }, Lasers: { Piece }, Plates: { Piece } }
type Record = {
	StoreId: string,
	Hazards: Hazards?,
	ArmedAt: number, -- rien ne compte avant
	Off: boolean, -- au repos : poursuivi, film, invisible, vigiles endormis
	Last: Vector3?, -- position du contrôle précédent
	SeenAt: number?,
	LastSeen: number,
	SlowUntil: number?,
}

local StoreHazardService = {}

local records: { [Player]: Record } = {}

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = true -- Bounds, vitre cassée : ne cachent rien (comme la lampe du vigile)
rayParams.IgnoreWater = true

local function setAttribute(target: Instance, name: string, value: any)
	if target:GetAttribute(name) ~= value then
		target:SetAttribute(name, value)
	end
end

-- Les pièges posés dans ce magasin, ou nil : avant la zone 7, magasin sans plan, pas de dossier, aucune pièce complète.
local function scan(storeId: string): Hazards?
	local store: Model? = StoreHeistService.GetStoreModel(storeId)
	local zone = if store then store:GetAttribute("Zone") else nil
	if store == nil or type(zone) ~= "number" or zone < Config.FirstZone then
		return nil
	end
	local plan = Config.Stores[string.match(store.Name, "^STORE_Z%d+_(.+)$") or ""]
	local folder = if plan then store:FindFirstChild(Config.Folder, true) else nil
	if plan == nil or folder == nil then
		return nil
	end
	local found: Hazards = { Store = store, Level = Config.Levels[plan.Level], Cameras = {}, Lasers = {}, Plates = {} }
	for _, model in folder:GetChildren() do
		local family, kind, number = Rules.Family(model.Name)
		if family == nil or kind == nil or table.find(plan.Families, family) == nil then
			continue
		end
		local box = model:FindFirstChild(if family == "Camera" then "Cone" elseif family == "Laser" then "Beam" else "Pad", true)
		local head = if family == "Camera" then model:FindFirstChild("Head", true) else box
		if box == nil or not box:IsA("BasePart") or head == nil or not head:IsA("PVInstance") then
			continue
		end
		local list = if family == "Camera" then found.Cameras elseif family == "Laser" then found.Lasers else found.Plates
		table.insert(list, { Model = model, Kind = kind, Number = number, Box = box, Pivot = head:GetPivot().Position })
	end
	if #found.Cameras + #found.Lasers + #found.Plates == 0 then
		return nil
	end
	return found
end

local function lagOf(player: Player): number
	local ok, ping = pcall(player.GetNetworkPing, player)
	local oneWay = if ok and type(ping) == "number" and ping > 0 then ping / 2 else 0
	return math.min(Config.LagBase + oneWay, Config.LagMax)
end

local function clearSlow(player: Player, record: Record)
	if record.SlowUntil ~= nil then
		record.SlowUntil = nil
		StatsService.SetSpeedModifier(player, SLOW_KEY, nil)
	end
end

local function release(player: Player)
	local record = records[player]
	if record == nil then
		return
	end
	records[player] = nil
	clearSlow(player, record)
	setAttribute(player, Config.ArmedAttribute, nil)
	setAttribute(player, Config.SeenAttribute, nil)
end

local function trigger(player: Player, record: Record, hazards: Hazards, piece: Piece, now: number)
	record.SeenAt = nil
	piece.Model:SetAttribute(Config.HitAttribute, now)
	if piece.Kind == "Slow" then
		record.ArmedAt = now + Config.SlowCooldown
		record.SlowUntil = now + Config.SlowTime
		StatsService.SetSpeedModifier(player, SLOW_KEY, Config.SlowMultiplier)
		return
	end
	record.ArmedAt = now + Config.AlertCooldown
	task.spawn(function() -- ChaseIntruder peut attendre le rig de remplacement
		if GuardService.ChaseIntruder(player, hazards.Store) == true then
			Net.Server.Notify:Fire(player, Config.AlertMessage, "Warning")
		end
	end)
end

-- Une caméra voit-elle ce joueur ? Le torse seulement : à couvert derrière un rayon, la tête qui dépasse ne compte pas.
local function seenBy(hazards: Hazards, position: Vector3, foot: number, t: number): Piece?
	for _, camera in hazards.Cameras do
		local cone = Rules.ConeAt(camera.Box.CFrame, camera.Pivot, Rules.Yaw(hazards.Level, camera.Number, t))
		if Rules.InCone(cone, camera.Box.Size, position, foot, Config.EdgeMargin) then
			local ignored: { Instance } = { hazards.Store:FindFirstChild(Config.Folder, true) :: Instance }
			for _, other in Players:GetPlayers() do
				if other.Character then
					table.insert(ignored, other.Character)
				end
			end
			rayParams.FilterDescendantsInstances = ignored
			if Workspace:Raycast(camera.Pivot, position - camera.Pivot, rayParams) == nil then
				return camera
			end
		end
	end
	return nil
end

local function touched(hazards: Hazards, from: Vector3, to: Vector3, foot: number, t: number): Piece?
	for _, laser in hazards.Lasers do
		local phase, at = Rules.Laser(hazards.Level, laser.Number, t)
		if phase == "On" and at >= Config.EdgeTime and at <= hazards.Level.Laser.On - Config.EdgeTime
			and Rules.Sweep(laser.Box.CFrame, laser.Box.Size, from, to, foot - Config.BodySlack, Config.BodyUp, 0)
		then
			return laser
		end
	end
	for _, plate in hazards.Plates do
		-- Le pied au ras de la dalle, pas au-dessus en plein saut.
		if Rules.Sweep(plate.Box.CFrame, plate.Box.Size, from, to, foot + Config.BodySlack, 0, Config.PadMargin) then
			return plate
		end
	end
	return nil
end

local function stepPlayer(player: Player, now: number)
	local storeId = player:GetAttribute(STORE_ATTRIBUTE)
	local record = records[player]
	if type(storeId) ~= "string" or (record ~= nil and record.StoreId ~= storeId) then
		release(player)
		return
	end
	if record == nil then
		local entered: Record = {
			StoreId = storeId,
			Hazards = scan(storeId),
			ArmedAt = now + Config.AnnounceTime,
			Off = false,
			Last = nil,
			SeenAt = nil,
			LastSeen = 0,
			SlowUntil = nil,
		}
		records[player] = entered
		record = entered
	end
	local current = record :: Record
	local hazards = current.Hazards
	if hazards == nil then
		return
	end
	if current.SlowUntil ~= nil and now >= current.SlowUntil then
		clearSlow(player, current)
	end

	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if root == nil or not root:IsA("BasePart") or humanoid == nil or humanoid.Health <= 0
		or GuardService.IsChased(player) or GuardService.IsNightChased(player) or GuardService.IsAsleep()
		or player:GetAttribute(PROTECTED_ATTRIBUTE) == true
		or GuardService.IsHiddenFromNight(player) or InvisibleService.Hidden(player)
	then
		current.Off = true
		current.Last = nil
		current.SeenAt = nil
		setAttribute(player, Config.ArmedAttribute, Config.OffValue)
		setAttribute(player, Config.SeenAttribute, nil)
		return
	end
	if current.Off then
		current.Off = false
		current.ArmedAt = math.max(current.ArmedAt, now + Config.AnnounceTime) -- annoncés de nouveau avant de compter
	end
	setAttribute(player, Config.ArmedAttribute, current.ArmedAt)

	local position = root.Position
	local from = current.Last or position
	current.Last = position
	if now < current.ArmedAt then
		return
	end
	if (position - from).Magnitude > Config.MaxStep then
		from = position
	end
	local foot = humanoid.HipHeight + root.Size.Y / 2
	local t = now - lagOf(player)
	local piece = touched(hazards, from, position, foot, t)
	if piece == nil then
		local camera = seenBy(hazards, position, foot, t)
		if camera then
			current.LastSeen = now
			current.SeenAt = current.SeenAt or now
			if now - (current.SeenAt :: number) >= hazards.Level.Camera.SeenTime then
				piece = camera
			end
		elseif now - current.LastSeen > Config.LoseTime then
			current.SeenAt = nil
		end
	end
	if piece then
		trigger(player, current, hazards, piece, now)
		setAttribute(player, Config.ArmedAttribute, current.ArmedAt)
	end
	setAttribute(player, Config.SeenAttribute, current.SeenAt)
end

function StoreHazardService.On(): boolean
	return Switch.On("StoreHazards")
end

-- Un contrôle de tous les joueurs (Start, bancs).
function StoreHazardService.Step()
	local now = Workspace:GetServerTimeNow()
	for _, player in Players:GetPlayers() do
		stepPlayer(player, now)
	end
end

function StoreHazardService.Start()
	Players.PlayerRemoving:Connect(release)
	while true do
		if StoreHazardService.On() then
			task.wait(Config.Tick)
			local ok, err = pcall(StoreHazardService.Step :: any) -- :: any : comme Shared/Loader (ancien solveur)
			if not ok then
				warn(`[StoreHazardService] contrôle : {err}`)
			end
		else
			for player in table.clone(records) do
				release(player)
			end
			task.wait(IDLE_WAIT)
		end
	end
end

return StoreHazardService
