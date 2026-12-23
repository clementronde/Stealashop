--!strict
-- Marges télé (L-980) : sur console, les éléments qui portent l'attribut TvPosition prennent cette place.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local HudDevice = require(script.Parent.UI.HudDevice) :: any

local TvPositionController = { Priority = -1000 } -- avant les contrôleurs qui retiennent la place de repos (UnlockBanner…)

local function place(object: Instance)
	local tv = object:GetAttribute("TvPosition")
	if typeof(tv) ~= "UDim2" or not object:IsA("GuiObject") then
		return
	end
	-- TvPosition est donnée pour 1920 x 1080 : ses px suivent la hauteur de l'écran (4K : le double).
	local k = GuiService:GetInsetArea(Enum.ScreenInsets.None).Height / 1080
	object.Position = UDim2.new(tv.X.Scale, tv.X.Offset * k, tv.Y.Scale, tv.Y.Offset * k)
end

function TvPositionController.Init()
	if HudDevice.TvMargin().Y == 0 then
		return -- ni téléphone ni PC
	end
	local gui = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")
	local function screen(child: Instance)
		for _, object in child:GetDescendants() do
			place(object)
		end
	end
	gui.ChildAdded:Connect(screen) -- un écran recréé au respawn revient à sa place d'origine
	for _, child in gui:GetChildren() do
		screen(child)
	end
end

return TvPositionController
