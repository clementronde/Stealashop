--!strict
-- Cutscene/Effects (client ; L-1050 point 3, film court du home run, Features.HomeRunShort) : la fumée et les pièces de Shared/Cutscene/Plan
-- (Plan.Emitters, Plan.Smoke, Plan.Chips), créées une seule fois et réutilisées d'une scène à l'autre. Module d'aide de Cutscene/Scene.
--   - Fumée : quatre supports invisibles par genre, pris à tour de rôle ; la fumée déjà née reste où elle est.
--   - Pièces : locales, ancrées, sans collision ni ombre, hors de la vue entre deux scènes.
-- Rien n'est à poser par Clément : la planche de fumée est lue sur l'émetteur de son volcan ; sans lui, pas de volutes, le reste joue.
--
-- API :
--   Effects.Load(phone) -> { any }              tout créer, la première fois seulement ; rend ce qui se précharge
--   Effects.Emit(kind, where, count) · Effects.Show(chips, wall) · Effects.Clear()

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Cutscene"))
local EventDecor = require(Shared:WaitForChild("EventDecor"))
local Plan = require(Shared:WaitForChild("Cutscene"):WaitForChild("Plan"))

local SHORT = Config.Short
local FOLDER = "_CutsceneFx"
local AWAY = CFrame.new(0, 20000, 0) -- là en permanence : assez haut pour ne jamais se voir dans le ciel

type Kind = { Parts: { BasePart }, Colors: { Color3 }?, Shown: number }

local Effects = {}

local folder = Instance.new("Folder") -- vide tant qu'aucun film court ne peut se jouer
folder.Name = FOLDER
local holders: { [string]: { ParticleEmitter } } = {}
local turns: { [string]: number } = {}
local kinds: { [string]: Kind } = {}
local dirty = false

local function smokeTexture(): string
	local assets = EventDecor.Assets()
	local model = if assets then assets:FindFirstChild(SHORT.SmokeOf[1]) else nil
	local source = if model then model:FindFirstChild(SHORT.SmokeOf[2], true) else nil
	return if source and source:IsA("ParticleEmitter") then source.Texture else ""
end

local function block(class: string, parent: Instance): BasePart
	local part: BasePart
	if class == "WedgePart" then
		part = Instance.new("WedgePart")
	else
		local made = Instance.new("Part")
		if class == "Cylinder" then
			made.Shape = Enum.PartType.Cylinder
		end
		part = made
	end
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.CFrame = AWAY
	part.Parent = parent
	return part
end

local function sequence(keys: { { number } }): NumberSequence
	local points: { NumberSequenceKeypoint } = {}
	for _, key in keys do
		table.insert(points, NumberSequenceKeypoint.new(key[1], key[2], key[3] or 0))
	end
	return NumberSequence.new(points)
end

local function emitterOf(kind: string, look: Plan.Emitter, parent: Instance): ParticleEmitter
	local ring = look.Ring
	local holder = block("Part", parent)
	holder.Name = kind
	holder.Transparency = 1
	holder.Size = if ring then Vector3.new(2 * ring, 2 * ring, SHORT.RingThick) else Vector3.one * SHORT.HolderSize
	local emitter = Instance.new("ParticleEmitter")
	emitter.Rate = 0
	emitter.LightInfluence = 0
	emitter.EmissionDirection = Enum.NormalId.Front
	emitter.Color = ColorSequence.new(Color3.fromHex(look.Color))
	emitter.LightEmission = look.LightEmission
	emitter.Brightness = look.Brightness
	emitter.Lifetime = NumberRange.new(look.Lifetime[1], look.Lifetime[2])
	emitter.Speed = NumberRange.new(look.Speed[1], look.Speed[2])
	emitter.SpreadAngle = Vector2.new(look.SpreadAngle[1], look.SpreadAngle[2])
	emitter.Drag = look.Drag
	emitter.Acceleration = Vector3.new(0, look.Rise, 0)
	emitter.Size = sequence(look.Size)
	emitter.Transparency = sequence(look.Transparency)
	if ring then
		emitter.Shape = Enum.ParticleEmitterShape.Cylinder
		emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		emitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	end
	if look.Texture == "Smoke" then
		emitter.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		emitter.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
		emitter.Rotation = NumberRange.new(-SHORT.SmokeRotation, SHORT.SmokeRotation)
		emitter.RotSpeed = NumberRange.new(-SHORT.SmokeSpin, SHORT.SmokeSpin)
		pcall(function() -- propriété récente, comme dans son script du volcan
			(emitter :: any).FlipbookBlendFrames = true
		end)
	else
		emitter.Texture = SHORT.Air
	end
	emitter.Parent = holder
	return emitter
end

local function pieceOf(name: string, index: number): BasePart
	local kind = kinds[name]
	if index <= #kind.Parts then
		return kind.Parts[index]
	end
	local look = SHORT.Chips[name]
	local part = block(look.Class, folder)
	part.Name = name
	part.Material = if look.Material then (Enum.Material :: any)[look.Material] else Enum.Material.SmoothPlastic
	part.Transparency = look.Transparency or 0
	if kind.Colors then
		part.Color = kind.Colors[(index - 1) % #kind.Colors + 1]
	end
	table.insert(kind.Parts, part)
	return part
end

function Effects.Load(phone: boolean): { any }
	if folder.Parent == nil then
		folder.Parent = Workspace
		for kind, look in Plan.Emitters do
			holders[kind], turns[kind] = {}, 0
			for _ = 1, SHORT.Holders do
				table.insert(holders[kind], emitterOf(kind, look, folder))
			end
		end
		for name, look in SHORT.Chips do
			local colors: { Color3 }? = nil
			if look.Colors then
				local list: { Color3 } = {}
				for _, hex in look.Colors do
					table.insert(list, Color3.fromHex(hex))
				end
				colors = list
			end
			kinds[name] = { Parts = {}, Colors = colors, Shown = 0 }
			for index = 1, look.Count[if phone then 2 else 1] do
				pieceOf(name, index)
			end
		end
	end
	local assets: { any } = {}
	local smoke = smokeTexture() -- relue : son volcan peut arriver après le premier appel
	for kind, list in holders do
		if Plan.Emitters[kind].Texture == "Smoke" and list[1].Texture ~= smoke then
			for _, emitter in list do
				emitter.Texture = smoke
			end
		end
		table.insert(assets, list[1])
	end
	return assets
end

function Effects.Emit(kind: string, where: CFrame, count: number)
	local list = holders[kind]
	turns[kind] = turns[kind] % #list + 1
	local emitter = list[turns[kind]];
	(emitter.Parent :: BasePart).CFrame = where
	emitter:Emit(count)
	dirty = true
end

-- Les pièces de cette image ; `wall` : couleur du mur touché. Celles de l'image d'avant qui n'y sont plus sortent de la vue.
function Effects.Show(chips: { Plan.Chip }, wall: Color3)
	local used: { [string]: number } = {}
	for _, chip in chips do
		local index = (used[chip.Kind] or 0) + 1
		used[chip.Kind] = index
		local part = pieceOf(chip.Kind, index)
		if kinds[chip.Kind].Colors == nil then
			part.Color = wall
		end
		part.Size = chip.Size
		part.CFrame = chip.At
		dirty = true
	end
	for name, kind in kinds do
		local count = used[name] or 0
		for index = count + 1, kind.Shown do
			kind.Parts[index].CFrame = AWAY
		end
		kind.Shown = count
	end
end

-- Plus une fumée, plus une pièce.
function Effects.Clear()
	if not dirty then
		return
	end
	Effects.Show({}, Color3.new())
	for _, list in holders do
		for _, emitter in list do
			emitter:Clear()
		end
	end
	dirty = false
end

return Effects
