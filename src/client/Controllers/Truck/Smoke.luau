--!strict
-- Truck/Smoke (client ; L-1029) : la fumée orange de l'accident, réglages de Clément (camion_scene_A_LAB.luau, dans
-- Config/TruckEvent.Cutscene.Smoke). Une pièce invisible et un ParticleEmitter, locaux : visibles même quand la rue du camion
-- n'est pas chargée. Une seule fumée, gardée par la scène, le repère ou les deux ; 40 particules au plus (Rate × LifeMax).
--
-- API : Smoke.Hold(key, frame) · Smoke.Release(key)     frame : place et sens du repère TruckSpawn

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local SPEC = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("TruckEvent")).Cutscene.Smoke

local Smoke = {}

local holds: { [string]: boolean } = {}
local part: Part? = nil
local emitter: ParticleEmitter? = nil

local function color(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function build(frame: CFrame)
	local base = Instance.new("Part")
	base.Name = "TruckSmoke"
	base.Transparency = 1
	base.Size = Vector3.new(4, 1, 4)
	base.Anchored = true
	base.CanCollide = false
	base.CanQuery = false
	base.CanTouch = false
	local look = Vector3.new(frame.LookVector.X, 0, frame.LookVector.Z)
	base.CFrame = CFrame.new(frame.Position + look * SPEC.Forward + Vector3.new(0, SPEC.Height, 0))
	local smoke = Instance.new("ParticleEmitter")
	smoke.Texture = SPEC.Texture
	smoke.Color = ColorSequence.new(color(SPEC.From), color(SPEC.To)) -- orange : jamais confondue avec le volcan
	smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, SPEC.SizeFrom), NumberSequenceKeypoint.new(1, SPEC.SizeTo) })
	smoke.Transparency =
		NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.7, 0.45), NumberSequenceKeypoint.new(1, 1) })
	smoke.Lifetime = NumberRange.new(SPEC.LifeMin, SPEC.LifeMax)
	smoke.Rate = SPEC.Rate
	smoke.Speed = NumberRange.new(SPEC.SpeedMin, SPEC.SpeedMax)
	smoke.SpreadAngle = Vector2.new(SPEC.Spread, SPEC.Spread)
	smoke.Rotation = NumberRange.new(0, 360)
	smoke.RotSpeed = NumberRange.new(-SPEC.SpinMax, SPEC.SpinMax)
	smoke.LightInfluence = SPEC.LightInfluence
	smoke.EmissionDirection = Enum.NormalId.Top
	smoke.Parent = base
	base.Parent = Workspace
	part, emitter = base, smoke
end

function Smoke.Hold(key: string, frame: CFrame)
	if next(holds) == nil then
		build(frame)
	end
	holds[key] = true
end

-- Plus personne ne la garde : elle s'arrête, ses dernières volutes s'effacent, puis la pièce part.
function Smoke.Release(key: string)
	if holds[key] == nil then
		return
	end
	holds[key] = nil
	local base, smoke = part, emitter
	if next(holds) ~= nil or base == nil or smoke == nil then
		return
	end
	part, emitter = nil, nil
	smoke.Enabled = false
	task.delay(SPEC.LifeMax, function()
		base:Destroy()
	end)
end

return Smoke
