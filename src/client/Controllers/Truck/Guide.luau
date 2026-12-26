--!strict
-- Truck/Guide (client ; L-1029, Features.TruckGuide / …Dev) : retrouver le camion, tant qu'il est là. Lancé par
-- TruckSceneController ; vit sans la scène, et sans l'écran (la fumée seule).
--   - Fumée orange (Truck/Smoke) dès que le camion se renverse, visible de partout.
--   - Marker de UI_TruckGuide : la zone et la distance (1 stud = 1 m) au-dessus du camion ; hors champ, au bord de l'écran, du
--     côté où tourner, ArrowSide à la place d'ArrowDown. Caché à moins de HideNear studs et pendant la scène.
-- Coût : un calcul de place d'écran par image seulement quand l'icône est visible ; sinon un contrôle TextEvery. Rien quand il
-- n'y a pas de camion.
--
-- API : Guide.Start(truck) · Guide.Stop()     truck : { Zone, Spawn, SpawnedAt } (Truck/Scene)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local TruckEvent = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("TruckEvent"))
local Gui = require(script.Parent:WaitForChild("Gui"))
local Scene = require(script.Parent:WaitForChild("Scene"))
local Smoke = require(script.Parent:WaitForChild("Smoke"))

local CUT = TruckEvent.Cutscene
local KEY = "Guide"

local Guide = {}

local truck: Scene.Truck? = nil
local connection: RBXScriptConnection? = nil
local nextCheck = 0
local shown = false

-- Place de l'icône, en parts de l'écran, et côté de la flèche (0 : au-dessus du camion). `point` : WorldToViewportPoint.
function Guide.Place(point: Vector3, size: Vector2, right: number): (number, number, number)
	local edge = CUT.Edge
	local x, y = point.X / size.X, point.Y / size.Y
	if point.Z > 0 and x >= 0 and x <= 1 then
		return math.clamp(x, edge.X / 2, 1 - edge.X / 2), math.clamp(y, edge.Top, edge.Bottom), 0
	end
	local side = if right >= 0 then 1 else -1
	return if side > 0 then 1 - edge.X else edge.X, edge.Y, side
end

local function hide()
	if shown then
		shown = false
		local marker = Gui.Find("Marker", "GuiObject")
		if marker then
			marker.Visible = false
		end
		Gui.Want(KEY, false)
	end
end

local function step()
	local current = truck
	if current == nil then
		return
	end
	local now = os.clock()
	local due = now >= nextCheck
	if not due and not shown then
		return
	end
	local camera = Workspace.CurrentCamera
	local character = Players.LocalPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if due then
		nextCheck = now + CUT.TextEvery
		local impact = TruckEvent.ArriveDriveTime + TruckEvent.ArriveSkidTime + TruckEvent.ArriveTipTime
		if Workspace:GetServerTimeNow() >= current.SpawnedAt + impact - CUT.Smoke.Before then
			Smoke.Hold(KEY, current.Spawn)
		end
	end
	local marker = Gui.Find("Marker", "GuiObject")
	if marker == nil or camera == nil or root == nil or not root:IsA("BasePart") or Scene.IsPlaying() then
		hide()
		return
	end
	local distance = ((root :: BasePart).Position - current.Spawn.Position).Magnitude
	if distance < CUT.HideNear then
		hide()
		return
	end
	if due or not shown then
		Gui.Scale("Marker")
		local zone, far = Gui.Find("Marker.ZoneLabel", "TextLabel"), Gui.Find("Marker.DistanceLabel", "TextLabel")
		if zone then
			zone.Text = string.format("Zone %d", current.Zone)
		end
		if far then
			far.Text = string.format("%d m", math.round(distance))
		end
	end
	local top = current.Spawn.Position + Vector3.new(0, CUT.MarkerHeight, 0)
	local right = camera.CFrame.RightVector:Dot(top - camera.CFrame.Position)
	local x, y, side = Guide.Place(camera:WorldToViewportPoint(top), camera.ViewportSize, right)
	marker.Position = UDim2.fromScale(x, y)
	local down, arrow = Gui.Find("Marker.ArrowDown", "ImageLabel"), Gui.Find("Marker.ArrowSide", "ImageLabel")
	if down then
		down.Visible = side == 0
	end
	if arrow then
		arrow.Visible = side ~= 0
		if side ~= 0 then
			arrow.Rotation = if side > 0 then 0 else 180
			arrow.Position = UDim2.new(0.5, side * CUT.ArrowOffset, arrow.Position.Y.Scale, arrow.Position.Y.Offset)
		end
	end
	if not shown then
		shown = true
		marker.Visible = true
		Gui.Want(KEY, true)
	end
end

function Guide.Stop()
	truck = nil
	if connection then
		connection:Disconnect()
		connection = nil
	end
	hide()
	Smoke.Release(KEY)
end

function Guide.Start(target: Scene.Truck)
	Guide.Stop()
	truck = target
	nextCheck = 0
	connection = RunService.RenderStepped:Connect(step)
end

return Guide
