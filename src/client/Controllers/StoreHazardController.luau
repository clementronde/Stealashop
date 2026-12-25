--!strict
-- StoreHazardController (client) : montre les pièges des magasins PNJ des zones 7 à 12 (Cantin, 18/12). Interrupteur
-- Features.StoreHazards / StoreHazardsDev, relu tous les ShowCheck s ; réglages et calculs : Config/StoreHazards, les mêmes que
-- StoreHazardService, sur la même horloge (heure serveur). Rien n'est décidé ni envoyé ici.
--
-- Pour les magasins à moins de ShowDistance studs : la caméra tourne (`Head`, `Cone`), le rayon s'annonce en battant puis
-- s'allume (`Beam`), et les sons facultatifs de Clément jouent (`WarnSound` à l'annonce, `HitSound` au déclenchement).
-- Sans WarnSound dans la pièce : Hazard_Warn d'Assets/Sounds, sur le rayon (L-1057, Features.MomentSounds).
-- Seules la pose de Head et Cone et la transparence de Cone et Beam changent, chez ce joueur ; tout est remis au repos (cône
-- et rayons invisibles, tête droite) quand il s'éloigne, quand l'interrupteur est coupé, ou quand ses pièges ne comptent pas
-- (attribut HazardArmedAt du serveur) : ce qui est visible est ce qui est dangereux.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("StoreHazards"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find")) :: any
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures")) :: any

-- L-1057 (Shared/MomentSounds, Features.MomentSounds) : Hazard_Warn à l'annonce d'un rayon. Absent : rien.
local moments: any = (function(): any
	local module = Shared:FindFirstChild("MomentSounds")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local Rules = Config.Rules
local Look = Config.Look
local STORE_TAG = "NPCStore"
local STORE_ATTRIBUTE = "StealthStore" -- StoreHeistService : le magasin où ce joueur est entré
local HIDDEN = 1

type Piece = {
	Model: Instance,
	Family: string,
	Number: number,
	Head: PVInstance?,
	HeadRest: CFrame,
	Box: BasePart,
	BoxRest: CFrame,
	Phase: string,
	HitAt: any,
}
type Shown = { Level: Config.Level, Pieces: { Piece }, Folder: Instance, Count: number }

local StoreHazardController = {}

local player = Players.LocalPlayer
local shown: { [Model]: Shown } = {}
local connection: RBXScriptConnection? = nil

local function playSound(piece: Piece, name: string)
	local sound = piece.Model:FindFirstChild(name, true)
	if sound and sound:IsA("Sound") then
		sound:Play()
	elseif moments and name == "WarnSound" then
		moments.Play("Hazard_Warn", piece.Box)
	end
end

local function rest(piece: Piece)
	if piece.Family == "Camera" then
		(piece.Head :: PVInstance):PivotTo(piece.HeadRest)
		piece.Box.CFrame = piece.BoxRest
	end
	if piece.Family ~= "Plate" then
		piece.Box.Transparency = HIDDEN
	end
	piece.Phase = "Off"
end

local function collect(store: Model): Shown?
	local zone = store:GetAttribute("Zone")
	local plan = Config.Stores[string.match(store.Name, "^STORE_Z%d+_(.+)$") or ""]
	local folder = if plan and type(zone) == "number" and zone >= Config.FirstZone then store:FindFirstChild(Config.Folder, true) else nil
	if plan == nil or folder == nil then
		return nil
	end
	local pieces: { Piece } = {}
	for _, model in folder:GetChildren() do
		local family, _, number = Rules.Family(model.Name)
		if family == nil or table.find(plan.Families, family) == nil then
			continue
		end
		local box = model:FindFirstChild(if family == "Camera" then "Cone" elseif family == "Laser" then "Beam" else "Pad", true)
		local head = if family == "Camera" then model:FindFirstChild("Head", true) else nil
		if box == nil or not box:IsA("BasePart") or (family == "Camera" and (head == nil or not head:IsA("PVInstance"))) then
			continue
		end
		local pivoted = head :: PVInstance?
		local piece: Piece = {
			Model = model,
			Family = family,
			Number = number,
			Head = pivoted,
			HeadRest = if pivoted then pivoted:GetPivot() else CFrame.identity,
			Box = box,
			BoxRest = box.CFrame,
			Phase = "Off",
			HitAt = model:GetAttribute(Config.HitAttribute),
		}
		table.insert(pieces, piece)
	end
	return if #pieces > 0
		then { Level = Config.Levels[plan.Level], Pieces = pieces, Folder = folder, Count = #folder:GetChildren() }
		else nil
end

-- Ses pièges comptent-ils (ou vont-ils compter dans moins de AnnounceTime s) ? Dehors : montrés, il les observe avant d'entrer.
local function isLive(store: Model, now: number): boolean
	if player:GetAttribute(STORE_ATTRIBUTE) ~= store.Name then
		return true
	end
	local armedAt = player:GetAttribute(Config.ArmedAttribute)
	-- nil : il vient d'entrer, le serveur ne l'a pas encore écrit.
	return type(armedAt) ~= "number" or (armedAt ~= Config.OffValue and armedAt - now <= Config.AnnounceTime)
end

local function drawCamera(piece: Piece, level: Config.Level, now: number, live: boolean)
	if not live then
		piece.Box.Transparency = HIDDEN
		return
	end
	local head = piece.Head :: PVInstance
	local pivot = piece.HeadRest.Position
	local yaw = Rules.Yaw(level, piece.Number, now)
	head:PivotTo(Rules.ConeAt(piece.HeadRest, pivot, yaw))
	piece.Box.CFrame = Rules.ConeAt(piece.BoxRest, pivot, yaw)
	local seenAt = player:GetAttribute(Config.SeenAttribute)
	local fill = if type(seenAt) == "number" then math.clamp((now - seenAt) / level.Camera.SeenTime, 0, 1) else 0
	piece.Box.Transparency = Look.ConeIdle + (Look.ConeSeen - Look.ConeIdle) * fill
end

local function drawLaser(piece: Piece, level: Config.Level, now: number, live: boolean)
	local phase, at = "Off", 0
	if live then
		phase, at = Rules.Laser(level, piece.Number, now)
	end
	if phase == "Warn" then
		local wave = (1 - math.cos(2 * math.pi * Look.BeamWarnRate * at)) / 2
		piece.Box.Transparency = Look.BeamWarn[1] + (Look.BeamWarn[2] - Look.BeamWarn[1]) * wave
	elseif phase ~= piece.Phase then
		piece.Box.Transparency = if phase == "On" then Look.BeamOn else HIDDEN
	end
	if phase == "Warn" and piece.Phase ~= "Warn" then
		playSound(piece, "WarnSound")
	end
	piece.Phase = phase
end

function StoreHazardController.Draw()
	local now = Workspace:GetServerTimeNow()
	for store, entry in shown do
		local live = isLive(store, now)
		for _, piece in entry.Pieces do
			if piece.Family == "Camera" then
				drawCamera(piece, entry.Level, now, live)
			elseif piece.Family == "Laser" then
				drawLaser(piece, entry.Level, now, live)
			end
			local hitAt = piece.Model:GetAttribute(Config.HitAttribute)
			if hitAt ~= piece.HitAt then
				piece.HitAt = hitAt
				playSound(piece, "HitSound")
			end
		end
	end
end

local function hide(store: Model)
	local entry = shown[store]
	shown[store] = nil
	for _, piece in entry.Pieces do
		rest(piece)
	end
end

-- Distance du joueur au volume Bounds du magasin (0 dedans) ; sans l'un ou l'autre : infini.
local function distanceTo(store: Model): number
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local bounds = store:FindFirstChild("Bounds", true)
	if root == nil or not root:IsA("BasePart") or bounds == nil or not bounds:IsA("BasePart") then
		return math.huge
	end
	local p, half = bounds.CFrame:PointToObjectSpace(root.Position), bounds.Size / 2
	return Vector3.new(math.max(math.abs(p.X) - half.X, 0), 0, math.max(math.abs(p.Z) - half.Z, 0)).Magnitude
end

-- Quels magasins montrer ; le travail par image n'existe que s'il y en a un.
function StoreHazardController.Refresh()
	local on = LiveFeatures.On("StoreHazards") == true
	for store, entry in table.clone(shown) do
		if not on or not store:IsDescendantOf(Workspace) or distanceTo(store) > Config.ShowDistance
			or #entry.Folder:GetChildren() ~= entry.Count -- une pièce arrivée ou repartie (streaming) : relevé refait
		then
			hide(store)
		end
	end
	if on then
		for _, store in CollectionService:GetTagged(STORE_TAG) do
			local zone = store:GetAttribute("Zone")
			if store:IsA("Model") and type(zone) == "number" and zone >= Config.FirstZone and shown[store] == nil
				and Find.inMap(store) and distanceTo(store) <= Config.ShowDistance
			then
				local entry = collect(store)
				if entry then
					shown[store] = entry
				end
			end
		end
	end
	local some = next(shown) ~= nil
	if some and not connection then
		connection = RunService.PreRender:Connect(StoreHazardController.Draw)
	elseif not some and connection then
		connection:Disconnect()
		connection = nil
	end
end

function StoreHazardController.Start()
	while true do
		StoreHazardController.Refresh()
		task.wait(Config.ShowCheck)
	end
end

return StoreHazardController
