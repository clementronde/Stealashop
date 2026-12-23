--!strict
-- Truck/Cargo (client ; L-1029) : pendant la scène, les portes arrière du camion s'ouvrent, montrent des caisses qui cognent au
-- seuil sans sortir, puis claquent ; le gyrophare clignote. Mêmes calculs que setTruck, setCrates et setBeacon de
-- tools/clement/video/camion_scene_A_LAB.luau, valeurs dans Config/TruckEvent.Cutscene. Seulement sur la copie locale de
-- l'arrivée (TruckController.GetArrival) : le vrai camion n'est jamais touché, tout disparaît avec la copie.
--
-- API : Cargo.New(arrival) -> Cargo?     arrival : { Ghost, Final, Upright } ; nil : pas de portes sur ce modèle
--       cargo.Step(t, impact) · cargo.Destroy()

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CUT = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("TruckEvent")).Cutscene

local UP = Vector3.new(0, 1, 0)

type Door = { Rel: CFrame, Size: Vector3, Parts: { { Part: BasePart, Rel: CFrame } } }
export type Arrival = { Ghost: Model, Final: CFrame, Upright: CFrame }
export type Cargo = { Step: (t: number, impact: number) -> (), Destroy: () -> () }

local Cargo = {}

-- Copie inerte d'un modèle de caisse, à la taille de la scène ; nil si le modèle n'est pas livré.
local function crate(name: string): Model?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local source = if assets then assets:FindFirstChild(name, true) else nil
	local copy = if source and source:IsA("Model") then source:Clone() :: Model? else nil
	if copy == nil then
		return nil
	end
	local all: { Instance } = copy:GetDescendants()
	table.insert(all, copy)
	for _, instance in all do
		for _, tag in instance:GetTags() do
			CollectionService:RemoveTag(instance, tag)
		end
		if instance:IsA("LuaSourceContainer") or instance:IsA("BillboardGui") or instance:IsA("ProximityPrompt") or instance:IsA("Sound") then
			instance:Destroy()
		elseif instance:IsA("BasePart") then
			local part = instance :: BasePart
			part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
		end
	end
	local size = copy:GetExtentsSize()
	copy:ScaleTo(copy:GetScale() * CUT.CrateSize / math.max(size.X, size.Y, size.Z))
	return copy
end

function Cargo.New(arrival: Arrival): Cargo?
	local ghost, final = arrival.Ghost, arrival.Final
	local pivot = ghost:GetPivot()
	-- Caisse du camion, debout (repère de sa pose debout) : milieu et arrière.
	local pieces = ghost:FindFirstChild("Pieces", true) or ghost
	local low: Vector3, high: Vector3 = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, descendant in pieces:GetDescendants() do
		if descendant:IsA("BasePart") then
			local part = descendant :: BasePart
			local rel = arrival.Upright * pivot:ToObjectSpace(part.CFrame)
			local half = part.Size / 2
			local reach = Vector3.new(
				math.abs(rel.RightVector.X) * half.X + math.abs(rel.UpVector.X) * half.Y + math.abs(rel.LookVector.X) * half.Z,
				math.abs(rel.RightVector.Y) * half.X + math.abs(rel.UpVector.Y) * half.Y + math.abs(rel.LookVector.Y) * half.Z,
				math.abs(rel.RightVector.Z) * half.X + math.abs(rel.UpVector.Z) * half.Y + math.abs(rel.LookVector.Z) * half.Z
			)
			low, high = low:Min(rel.Position - reach) :: any, high:Max(rel.Position + reach) :: any
		end
	end
	local doors: { Door } = {}
	for _, name in CUT.Doors do
		local door = ghost:FindFirstChild(name, true)
		if door and door:IsA("BasePart") and door.Parent then
			local entry: Door = { Rel = pivot:ToObjectSpace((door :: BasePart).CFrame), Size = (door :: BasePart).Size, Parts = {} }
			for _, part in door.Parent:GetDescendants() do
				if part:IsA("BasePart") then
					table.insert(entry.Parts, { Part = part :: BasePart, Rel = pivot:ToObjectSpace((part :: BasePart).CFrame) })
				end
			end
			table.insert(doors, entry)
		end
	end
	if #doors == 0 or low.X > high.X then
		return nil
	end
	local world = final * arrival.Upright:Inverse() -- repère « camion debout » amené à la pose couchée
	local middle = (low + high) / 2
	local center = world * middle
	local look = Vector3.new(world.LookVector.X, 0, world.LookVector.Z).Unit
	local side = look:Cross(UP).Unit
	local mouth = world * Vector3.new(middle.X, low.Y + CUT.CrateMouthHeight, high.Z)

	local crates: { Model } = {}
	for _, name in CUT.Crates do
		local copy = crate(name)
		if copy then
			table.insert(crates, copy)
		end
	end
	local light: PointLight? = nil
	local beacon = ghost:FindFirstChild(CUT.Beacon.Name, true)
	if beacon and beacon:IsA("BasePart") then
		local made = Instance.new("PointLight")
		made.Color = Color3.fromRGB(CUT.Beacon.Color[1], CUT.Beacon.Color[2], CUT.Beacon.Color[3])
		made.Range = CUT.Beacon.Range
		made.Brightness = 0
		made.Parent = beacon
		light = made
	end

	local moved = false
	local function setDoors(open: number)
		if open <= 0 and not moved then
			return
		end
		moved = open > 0
		for _, door in doors do
			local frame = final * door.Rel
			local out = frame:VectorToObjectSpace(frame.Position - center)
			local s, back = math.sign(out.X), math.sign(out.Z)
			local hinge = frame * Vector3.new(s * door.Size.X / 2, 0, 0)
			local turn = CFrame.new(hinge)
				* CFrame.fromAxisAngle(frame.UpVector, math.rad(open * CUT.DoorsAngle) * s * back)
				* CFrame.new(-hinge)
			for _, entry in door.Parts do
				entry.Part.CFrame = turn * (final * entry.Rel)
			end
		end
	end
	local function setCrates(u: number)
		for i, model in crates do
			if u <= 0 then
				model.Parent = nil
				continue
			end
			local row = if i <= 2 then 0 else 1
			local hop = math.abs(math.sin(math.pi * u * (1.5 + i * 0.35))) * (1.2 - u * 0.8)
			local place = mouth + look * (3.8 - u * 1.4) + side * (if i % 2 == 0 then 2.4 else -2.4)
			model:PivotTo(
				CFrame.new(place.X, final.Position.Y + 3.3 + row * 4.3 + hop, place.Z)
					* CFrame.Angles(0.1 * hop, 0.5 * i, 0.08 * hop * (i - 2))
			)
			model.Parent = Workspace.CurrentCamera or Workspace
		end
	end

	return {
		Step = function(t: number, impact: number)
			local opens, shuts = impact + CUT.DoorsOpenAfter, impact + CUT.DoorsShutAfter
			local open = math.clamp((t - opens) / CUT.DoorsOpenTime, 0, 1) - math.clamp((t - shuts) / CUT.DoorsShutTime, 0, 1)
			setDoors(open)
			setCrates(if open > 0 then math.clamp((t - opens - CUT.CrateDelay) / CUT.CrateTime, 0, 1) else 0)
			if light then
				light.Brightness = if t % CUT.Beacon.Period < CUT.Beacon.Period / 2 then CUT.Beacon.High else CUT.Beacon.Low
			end
		end,
		Destroy = function()
			for _, model in crates do
				model:Destroy()
			end
			table.clear(crates)
			if light then
				light:Destroy()
			end
			if ghost.Parent ~= nil then
				setDoors(0)
			end
		end,
	}
end

return Cargo
