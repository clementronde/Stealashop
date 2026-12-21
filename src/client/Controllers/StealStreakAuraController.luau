--!strict
-- StealStreakAuraController (Cantin 21/12, Features.StealStreakAura / StealStreakAuraDev ; valeurs : Config/StealStreak) :
-- aura du palier de la série de vols de chaque joueur, construite chez chaque client d'après l'attribut StealStreakTier du
-- Player (posé par StealStreakService). Décor seulement : rien de gameplay, aucun remote.
--   - modèle de Clément FX_StealStreak_<palier> sous ReplicatedStorage/Assets : ses Attachments (avec leurs effets) sont
--     copiés sur la pièce du corps qui porte le nom de leur parent, sinon sur le HumanoidRootPart ;
--   - pas livré : repli provisoire, des étincelles à la couleur du palier.
-- Cachée tant que le joueur est déguisé ou invisible (elle le trahirait) et avec les effets visuels coupés dans les
-- réglages. Coupé : ne fait rien.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ConfigFolder = Shared:WaitForChild("Config")
local Config = require(ConfigFolder:WaitForChild("StealStreak"))
local Disguise = require(ConfigFolder:WaitForChild("Disguise"))
local Settings = require(ConfigFolder:WaitForChild("Settings"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))

local ROOT_PART = "HumanoidRootPart"
local ROOT_WAIT = 10 -- comme CosmeticFxController
local FX_NAME = "StealStreakFx"
local INVISIBLE_ATTRIBUTE = "InvisibleEndsAt" -- Config/Boosts (EndsAtAttribute), posé par InvisibleService
local FALLBACK_TEXTURE = "rbxasset://textures/particles/sparkles_main.dds"

local StealStreakAuraController = {}

local localPlayer = Players.LocalPlayer
local built: { [Player]: { Instance } } = {}

local function clear(player: Player)
	local made = built[player]
	if made then
		for _, instance in made do
			instance:Destroy()
		end
	end
	built[player] = nil
end

local function fallback(root: BasePart, tier: number): Instance
	local look = Config.Fallback[math.min(tier, #Config.Fallback)]
	local attachment = Instance.new("Attachment")
	attachment.Name = FX_NAME
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = FALLBACK_TEXTURE
	emitter.Color = ColorSequence.new(look.Color)
	emitter.Rate = look.Rate
	emitter.Lifetime = NumberRange.new(0.8, 1.2)
	emitter.Speed = NumberRange.new(2, 4)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Size = NumberSequence.new(0.5, 0)
	emitter.LightEmission = 1
	emitter.Parent = attachment
	attachment.Parent = root
	return attachment
end

local function refresh(player: Player)
	clear(player)
	local tier = player:GetAttribute(Config.TierAttribute)
	local character = player.Character
	local root = if character then character:FindFirstChild(ROOT_PART) else nil
	if
		type(tier) ~= "number"
		or character == nil
		or root == nil
		or not root:IsA("BasePart")
		or player:GetAttribute(Disguise.Attributes.Zone) ~= nil
		or player:GetAttribute(INVISIBLE_ATTRIBUTE) ~= nil
		or Settings.VfxReduced(localPlayer)
	then
		return
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local model = if assets then assets:FindFirstChild(Config.ModelPrefix .. tier, true) else nil
	local made: { Instance } = {}
	if model then
		for _, source in model:GetDescendants() do
			if source:IsA("Attachment") then
				local part = if source.Parent then character:FindFirstChild(source.Parent.Name) else nil
				local copy = source:Clone()
				copy.Parent = if part and part:IsA("BasePart") then part else root
				table.insert(made, copy)
			end
		end
	else
		table.insert(made, fallback(root, tier))
	end
	built[player] = made
end

local function watch(player: Player)
	for _, name in { Config.TierAttribute, Disguise.Attributes.Zone, INVISIBLE_ATTRIBUTE } do
		player:GetAttributeChangedSignal(name):Connect(function()
			refresh(player)
		end)
	end
	player.CharacterAdded:Connect(function(character: Model)
		character:WaitForChild(ROOT_PART, ROOT_WAIT)
		if player.Character == character then
			refresh(player)
		end
	end)
	refresh(player)
end

function StealStreakAuraController.Start()
	if not LiveFeatures.On("StealStreakAura") then
		return
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerRemoving:Connect(clear)
	localPlayer:GetAttributeChangedSignal(Settings.VfxAttribute):Connect(function()
		for _, player in Players:GetPlayers() do
			refresh(player)
		end
	end)
end

return StealStreakAuraController
