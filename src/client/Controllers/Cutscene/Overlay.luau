--!strict
-- Cutscene/Overlay (client ; L-982) : ce qui est dans l'interface pendant une scène : les traits de vitesse, le voile blanc et la vue
-- de l'espace (un ViewportFrame devant l'image Stars). La carte WANTED du jeu passe au-dessus (DisplayOrder). Module d'aide de
-- Cutscene/Scene. Un seul écran, à détruire à la fin.
--
-- API :
--   Overlay.new(playerGui, phone) -> View
--   View.FillSpace()                            planète, nuages, petite map et étoiles, à la place donnée par Clément
--   View.World, View.Camera                     la vue de l'espace
--   View.ShowSpace(on) · View.White(opacity) · View.Destroy()
--   View.Lines(age, busy)                       age : s depuis le début du trait (nil : éteints) ; busy(x, y, w, h), en parts de
--                                               l'écran : un personnage est là, le trait ne se montre pas

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Cutscene"))
local Stage = require(Shared:WaitForChild("Cutscene"):WaitForChild("Stage"))

local LINES = Config.Lines
local ORDER = -10 -- derrière tout écran du jeu
local WORLD = { "FX_HomeRunPlanet", "FX_HomeRunClouds", "FX_HomeRunMiniMap" }

type Line = { Frame: Frame, X: number, Y: number, Width: number, Height: number }
export type Busy = (x: number, y: number, width: number, height: number) -> boolean
export type View = {
	Screen: ScreenGui,
	World: WorldModel,
	Camera: Camera,
	FillSpace: () -> (),
	ShowSpace: (on: boolean) -> (),
	White: (opacity: number) -> (),
	Lines: (age: number?, busy: Busy) -> (),
	Destroy: () -> (),
}

local Overlay = {}

local function cover(object: GuiObject, name: string, order: number, parent: Instance)
	object.Name = name
	object.Size = UDim2.fromScale(1, 1)
	object.BorderSizePixel = 0
	object.BackgroundTransparency = 1
	object.ZIndex = order
	object.Active = false
	object.Parent = parent
end

local function imageOf(source: Instance): string
	if source:IsA("ImageLabel") then
		return source.Image
	elseif source:IsA("Decal") then
		return source.Texture
	end
	return if source:IsA("StringValue") then source.Value else ""
end

function Overlay.new(playerGui: Instance, phone: boolean): View
	local screen = Instance.new("ScreenGui")
	screen.Name = "CutsceneOverlay" -- sans « UI_ » : les masques du HUD ne le cachent pas
	screen.IgnoreGuiInset = true
	screen.ResetOnSpawn = false
	screen.DisplayOrder = ORDER
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Parent = playerGui

	local stars, space = Instance.new("ImageLabel"), Instance.new("ViewportFrame")
	cover(stars, "Stars", 1, screen)
	cover(space, "Space", 2, screen)
	stars.Visible, space.Visible = false, false
	stars.BackgroundTransparency = 0
	stars.BackgroundColor3 = Color3.new(0, 0, 0)
	stars.ScaleType = Enum.ScaleType.Crop
	local world, camera = Instance.new("WorldModel"), Instance.new("Camera")
	world.Parent = space
	camera.Parent = space
	space.CurrentCamera = camera

	local group, white = Instance.new("Frame"), Instance.new("Frame")
	cover(group, "SpeedLines", 3, screen)
	cover(white, "White", 4, screen)
	white.BackgroundColor3 = Config.White
	white.Visible = false

	local random = Random.new(982) -- toujours les mêmes traits
	local lines: { Line } = {}
	local count = if phone then LINES.PhoneCount else LINES.Count
	for index = 1, count do
		local frame = Instance.new("Frame")
		local line: Line = {
			Frame = frame,
			X = random:NextNumber(),
			Y = (index - 0.5) / count,
			Width = random:NextNumber(LINES.Length[1], LINES.Length[2]),
			Height = random:NextNumber(LINES.Thick[1], LINES.Thick[2]),
		}
		frame.Name = "Line"
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Size = UDim2.fromScale(line.Width, line.Height)
		frame.Rotation = -LINES.Tilt
		frame.BorderSizePixel = 0
		frame.BackgroundColor3 = if index % LINES.NightEvery == 0 then LINES.Night else LINES.Color
		frame.BackgroundTransparency = LINES.Transparency
		frame.Visible = false
		frame.Parent = group
		table.insert(lines, line)
	end

	local View = { Screen = screen, World = world, Camera = camera }

	function View.FillSpace()
		stars.Image = imageOf(Stage.Find("Stars") :: Instance)
		for _, name in WORLD do
			local copy = (Stage.Find(name) :: Instance):Clone()
			copy.Parent = space
		end
	end

	function View.ShowSpace(on: boolean)
		stars.Visible, space.Visible = on, on
	end

	function View.White(opacity: number)
		white.BackgroundTransparency = 1 - opacity
		white.Visible = opacity > 0
	end

	function View.Lines(age: number?, busy: Busy)
		for _, line in lines do
			local shown = false
			if age then
				local x = (line.X - age * LINES.Speed) % 1.6 - 0.3 -- traverse l'écran de droite à gauche, et recommence
				line.Frame.Position = UDim2.fromScale(x, line.Y)
				shown = not busy(x, line.Y, line.Width, line.Height)
			end
			line.Frame.Visible = shown
		end
	end

	function View.Destroy()
		screen:Destroy()
	end

	return View
end

return Overlay
