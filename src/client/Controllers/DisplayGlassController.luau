--!strict
-- DisplayGlassController (Cantin, 21/12, réserve ; client) : ce que chacun voit et entend quand la vitre d'un objet exposé est
-- frappée ou cassée. Le serveur (DisplayGlassService) décide tout et montre l'état durable (fissures, verre caché) ; ici,
-- seulement le moment : son du coup, puis éclats et sons de la casse. Lu sur les attributs des vitres de Workspace/DisplayGlass
-- (coups restants, cassée) : aucun remote. Réglages : Config/DisplayGlass. VISUAL EFFECTS sur OFF : aucun éclat, sons gardés.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local DisplayGlass = require(Config:WaitForChild("DisplayGlass"))
local Settings = require(Config:WaitForChild("Settings"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))

local FX_FOLDER = "_DisplayGlassFX"
local SOUND_MAX_LIFETIME = 10

local player = Players.LocalPlayer
local rng = Random.new()
local watched: { [Model]: RBXScriptConnection } = {}
local fxFolder: Folder? = nil

local DisplayGlassController = {}

local function folder(): Folder
	local current = fxFolder
	if current and current.Parent ~= nil then
		return current
	end
	local made = Instance.new("Folder")
	made.Name = FX_FOLDER
	made.Parent = Workspace
	fxFolder = made
	return made
end

local function near(position: Vector3): boolean
	local camera = Workspace.CurrentCamera
	return camera ~= nil and (camera.CFrame.Position - position).Magnitude <= DisplayGlass.FxDistance
end

-- Joue le son `name` de ReplicatedStorage/Assets/Sounds (sous-dossiers permis) en `position` ; absent : rien.
local function playAt(name: string, position: Vector3, pitch: number)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local sounds = if assets then assets:FindFirstChild("Sounds") else nil
	local template = if sounds then sounds:FindFirstChild(name, true) else nil
	if template == nil or not template:IsA("Sound") then
		return
	end
	local holder = Instance.new("Attachment")
	holder.Name = `DisplayGlassSound_{name}`
	holder.Position = position
	local sound = (template :: Sound):Clone()
	sound.PlaybackSpeed *= pitch
	sound.Parent = holder
	holder.Parent = Workspace.Terrain
	sound.Ended:Once(function()
		holder:Destroy()
	end)
	task.delay(SOUND_MAX_LIFETIME, function()
		holder:Destroy()
	end)
	sound:Play()
end

-- Éclats du modèle de Clément, étirés à la vitre `box` ; sans eux, de petits cubes de la couleur du verre, sur la boule.
local function makeShards(box: BasePart): { BasePart }
	local shards: { BasePart } = {}
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local found = if assets then assets:FindFirstChild(DisplayGlass.AssetName, true) else nil
	local root = if found then found:FindFirstChild(DisplayGlass.RootName) else nil
	local group = if found then found:FindFirstChild(DisplayGlass.ShardsName) else nil
	if group and root and root:IsA("BasePart") then
		local ratio = box.Size / root.Size
		local scale = math.min(ratio.X, ratio.Y, ratio.Z)
		for _, item in group:GetDescendants() do
			if item:IsA("BasePart") then
				local shard = (item :: BasePart):Clone()
				local relative = root.CFrame:ToObjectSpace((item :: BasePart).CFrame)
				shard.Size = (item :: BasePart).Size * scale
				shard.CFrame = box.CFrame * CFrame.new(relative.Position * ratio) * relative.Rotation
				table.insert(shards, shard)
			end
		end
	end
	if #shards > 0 then
		return shards
	end
	for _ = 1, DisplayGlass.FallbackShards do
		local shard = Instance.new("Part")
		local edge = math.clamp(math.min(box.Size.X, box.Size.Y, box.Size.Z) * 0.12, 0.25, 1)
		shard.Size = Vector3.new(edge, edge, edge * 0.3)
		shard.Color = DisplayGlass.FallbackColor
		shard.Material = Enum.Material.SmoothPlastic
		shard.Transparency = 0.35
		shard.CFrame = box.CFrame * CFrame.new(rng:NextUnitVector() * box.Size * 0.45) * CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0)
		table.insert(shards, shard)
	end
	return shards
end

local function burst(box: BasePart)
	if Settings.VfxReduced(player) then
		return
	end
	for _, shard in makeShards(box) do
		shard.Anchored = false
		shard.CanCollide = false
		shard.CanQuery = false
		shard.CanTouch = false
		shard.CastShadow = false
		local out = shard.Position - box.Position
		local direction = if out.Magnitude > 0.01 then out.Unit else rng:NextUnitVector()
		shard.Parent = folder()
		shard.AssemblyLinearVelocity = direction * rng:NextNumber(DisplayGlass.ShardSpeedMin, DisplayGlass.ShardSpeedMax)
			+ Vector3.new(0, DisplayGlass.ShardUp, 0)
		shard.AssemblyAngularVelocity = rng:NextUnitVector() * 8
		local fade = TweenInfo.new(DisplayGlass.ShardFade, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, DisplayGlass.ShardLife - DisplayGlass.ShardFade)
		TweenService:Create(shard, fade, { Transparency = 1 }):Play()
		task.delay(DisplayGlass.ShardLife, function()
			shard:Destroy()
		end)
	end
end

local function unwatch(model: Model)
	local connection = watched[model]
	watched[model] = nil
	if connection then
		connection:Disconnect()
	end
end

-- Un attribut baissé = un coup (de n'importe qui) ; à 0, la casse. Une vitre déjà cassée à l'arrivée ne rejoue rien.
local function watch(instance: Instance)
	if not instance:IsA("Model") or watched[instance :: Model] then
		return
	end
	local model = instance :: Model
	local last = model:GetAttribute(DisplayGlass.HitsAttribute)
	watched[model] = model:GetAttributeChangedSignal(DisplayGlass.HitsAttribute):Connect(function()
		local hits = model:GetAttribute(DisplayGlass.HitsAttribute)
		local before = last
		last = hits
		local box = model:FindFirstChild(DisplayGlass.RootName)
		if type(hits) ~= "number" or type(before) ~= "number" or hits >= before or box == nil or not box:IsA("BasePart") then
			return
		end
		if not near(box.Position) then
			return
		end
		local max = model:GetAttribute(DisplayGlass.MaxHitsAttribute)
		local done = if type(max) == "number" and max > 0 then 1 - hits / max else 0
		playAt(DisplayGlass.HitSound, box.Position, 1 + DisplayGlass.HitPitchRise * done)
		if hits <= 0 then
			for _, name in DisplayGlass.BreakSounds do
				playAt(name, box.Position, 1)
			end
			burst(box :: BasePart)
		end
	end)
end

local function watchFolder(instance: Instance)
	if instance.Name ~= DisplayGlass.FolderName or not instance:IsA("Folder") then
		return
	end
	instance.ChildAdded:Connect(watch)
	instance.ChildRemoved:Connect(function(child: Instance)
		if child:IsA("Model") then
			unwatch(child :: Model)
		end
	end)
	for _, child in instance:GetChildren() do
		watch(child)
	end
end

function DisplayGlassController.Start()
	if not LiveFeatures.On("DisplayGlass") then
		return
	end
	-- Le dossier n'existe qu'à la première vitre posée.
	Workspace.ChildAdded:Connect(watchFolder)
	for _, child in Workspace:GetChildren() do
		watchFolder(child)
	end
end

return DisplayGlassController
