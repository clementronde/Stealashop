--!strict
-- NightQuest/Marker (client ; L-1043) : le repère UI_AlarmTop.Marker de Clément vers chaque boutique en panne d'un autre joueur, une
-- copie par boutique. Au-dessus de la porte ; hors champ, au bord de l'écran, du côté où tourner, avec ArrowSide. Caché près de la
-- boutique ou dedans (Config/NightQuests.Marker). Même calcul que Truck/Guide. Rien par image sans repère montré.
--
-- API :
--   Marker.Set(marker, targets)   marker : l'élément de Clément (modèle, laissé caché) ; targets : [joueur en panne] = point de sa
--                                 boutique ; vide : tout est retiré
--   Marker.Place(point, size, right) -> (x, y, côté)   règle pure (banc) ; côté : 0 au-dessus de la porte, −1 à gauche, 1 à droite

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local NightQuests = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("NightQuests"))
local Show = require(script.Parent:WaitForChild("Show"))

local SETTINGS = NightQuests.Marker

type Entry = { Copy: GuiObject, Spot: Vector3, ArrowX: UDim? }

local Marker = {}

local entries: { [Player]: Entry } = {}
local connection: RBXScriptConnection? = nil

function Marker.Place(point: Vector3, size: Vector2, right: number): (number, number, number)
	local edge = SETTINGS.Edge
	if point.Z > 0 and point.X >= 0 and point.X <= size.X then
		return math.clamp(point.X, edge, math.max(edge, size.X - edge)), math.clamp(point.Y, edge, math.max(edge, size.Y - edge)), 0
	end
	local side = if right >= 0 then 1 else -1
	return if side > 0 then size.X - edge else edge, size.Y * SETTINGS.SideHeight, side
end

-- Distance (studs) entre `position` et la boutique de `owner` : son volume Bounds s'il est chargé (0 dedans), sinon le point `spot`.
local function distanceTo(owner: Player, position: Vector3, spot: Vector3): number
	for _, plot in CollectionService:GetTagged("PlayerPlot") do
		local bounds = if plot:GetAttribute("OwnerUserId") == owner.UserId then plot:FindFirstChild("Bounds", true) else nil
		if bounds and bounds:IsA("BasePart") then
			local p, half = bounds.CFrame:PointToObjectSpace(position), bounds.Size / 2
			return Vector3.new(math.max(math.abs(p.X) - half.X, 0), math.max(math.abs(p.Y) - half.Y, 0), math.max(math.abs(p.Z) - half.Z, 0)).Magnitude
		end
	end
	return (position - spot).Magnitude
end

local function step()
	local camera = Workspace.CurrentCamera
	local character = Players.LocalPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local beside = 0 -- repères déjà au bord : l'un sous l'autre
	for owner, entry in entries do
		local copy = entry.Copy
		local distance = if root and root:IsA("BasePart") then distanceTo(owner, (root :: BasePart).Position, entry.Spot) else 0
		copy.Visible = camera ~= nil and distance > SETTINGS.HideStuds
		if camera and copy.Visible then
			local right = camera.CFrame.RightVector:Dot(entry.Spot - camera.CFrame.Position)
			local x, y, side = Marker.Place(camera:WorldToViewportPoint(entry.Spot), camera.ViewportSize, right)
			if side ~= 0 then
				y += beside * copy.AbsoluteSize.Y
				beside += 1
			end
			copy.Position = UDim2.fromOffset(x, y)
			Show.Text(copy, "DistanceLabel", string.format("%d m", math.round(distance)))
			local arrow = Show.Part(copy, "ArrowSide")
			local rest = entry.ArrowX
			if arrow and rest then
				arrow.Visible = side ~= 0
				arrow.Rotation = if side < 0 then 180 else 0
				local y2 = arrow.Position.Y
				arrow.Position = if side < 0 then UDim2.new(1 - rest.Scale, -rest.Offset, y2.Scale, y2.Offset) else UDim2.new(rest.Scale, rest.Offset, y2.Scale, y2.Offset)
			end
		end
	end
end

function Marker.Set(marker: GuiObject?, targets: { [Player]: Vector3 })
	if marker then
		marker.Visible = false
	end
	for owner, entry in entries do
		if marker == nil or not targets[owner] or entry.Copy.Parent ~= marker.Parent then
			entry.Copy:Destroy()
			entries[owner] = nil
		end
	end
	if marker then
		for owner, spot in targets do
			local entry: Entry? = entries[owner]
			if entry then
				entry.Spot = spot
			else
				local copy = marker:Clone()
				copy.Name = `Marker_{owner.UserId}`
				Show.Text(copy, "OwnerLabel", string.upper(owner.DisplayName))
				local arrow = Show.Part(copy, "ArrowSide")
				entries[owner] = { Copy = copy, Spot = spot, ArrowX = if arrow then arrow.Position.X else nil }
				copy.Parent = marker.Parent
			end
		end
	end
	if next(entries) == nil then
		if connection then
			connection:Disconnect()
			connection = nil
		end
	elseif connection == nil then
		connection = RunService.RenderStepped:Connect(step)
		step()
	end
end

return Marker
