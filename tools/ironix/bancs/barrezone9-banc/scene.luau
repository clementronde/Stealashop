---------------------------------------------------------------- barrezone9 : la barre de zone, version 2, dans les écrans de hautecran
-- MODEL : v9 (note de Clément du 24/12 : 320 × 58, noms neufs), v8 (relevé dans la place DEV le 24/12, lecture seule), nu (v9 sans les
-- éléments neufs). Tailles, places et couleurs en littéraux.
local V = Vector2.new
SOURCES["stub/ShatterController"] = "local S = { weak = false } function S.IsLowEnd() return S.weak end return S"
SHATTER = moduleScript(CONTROLLERS, "ShatterController", "stub/ShatterController")
C.TreadmillRhythmController = moduleScript(CONTROLLERS, "TreadmillRhythmController", "client/Controllers/TreadmillRhythmController.luau")
if SOURCES["client/Controllers/UI/ZoneGoalFx.luau"] then moduleScript(UI_FOLDER, "ZoneGoalFx", "client/Controllers/UI/ZoneGoalFx.luau") end
new("Sound", { Name = "Treadmill_BoostTick" }, SOUNDS)
new("Sound", { Name = "Train_Gain" }, SOUNDS)

local function label(name, parent, value, props)
	local object = new("TextLabel", { Name = name, Text = value or "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, parent)
	for k, v in props or {} do object[k] = v end
	new("UIStroke", { Thickness = 0.1 }, object)
	return object
end
local function row(panel) -- « 1.2K / 3K »
	local goalRow = new("Frame", { Name = "GoalRow", Size = UDim2.fromScale(0.51, 0.6), Position = UDim2.fromScale(0.45, 0.2), ZIndex = 5 }, panel)
	new("UIListLayout", {}, goalRow)
	new("UIScale", { Name = "RowScale" }, goalRow)
	label("Current", goalRow, "", { Visible = false, ZIndex = 6 })
	label("Goal", goalRow, "3K SPEED", { ZIndex = 6 })
end
ZONE_COLOR = {} -- couleur de chaque zone, 2 à 12
local function modelV9(bare)
	local model = new("BillboardGui", { Name = "BB_TreadmillGoal", Size = UDim2.fromOffset(320, 58), Enabled = false })
	model:SetAttribute("Design", "v9")
	label("Title", model, "ZONE 2", { ZIndex = 6, Size = UDim2.fromScale(0.3, 0.5), Position = UDim2.fromScale(0.25, 0.25) })
	local panel = new("Frame", { Name = "Panel", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, model)
	local progress = new("Frame", { Name = "Progress", Size = UDim2.fromScale(1, 1), ZIndex = 2 }, panel)
	local fill = new("Frame", { Name = "Fill", Size = UDim2.fromScale(0.6, 1), ZIndex = 3 }, progress)
	label("Label", progress, "", { Visible = false })
	row(panel)
	label("Hint", panel, "", { ZIndex = 5 })
	local open = new("Frame", { Name = "BandOpen", Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 7, BackgroundTransparency = 1 }, model)
	local openBar = new("Frame", { Name = "OpenBar", Size = UDim2.fromScale(1, 1), ZIndex = 7 }, open)
	label("OpenLabel", open, "UNLOCKED!", { ZIndex = 8 })
	local monuments = new("Frame", { Name = "Monuments", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 9 }, model)
	for n = 2, 12 do
		local monument = new("ImageLabel", { Name = `Zone{n}`, Visible = false, ZIndex = 9 }, monuments)
		ZONE_COLOR[n] = ColorSequence.new(`zone{n}`)
		if not bare then monument:SetAttribute("Theme", ZONE_COLOR[n]) end
	end
	if not bare then
		new("UIGradient", { Color = ColorSequence.new("bleu") }, new("ImageLabel", { Name = "Art", Size = UDim2.fromScale(1, 1), ZIndex = 3 }, fill))
		new("UIGradient", { Color = ColorSequence.new("bleu") }, new("ImageLabel", { Name = "OpenArt", Size = UDim2.fromScale(1, 1), ZIndex = 7 }, openBar))
		label("OpenFull", open, "", { Visible = false, ZIndex = 8 })
		new("Frame", { Name = "Flash", Size = UDim2.fromScale(1, 1), Visible = false, BackgroundTransparency = 1, ZIndex = 12 }, model)
		new("ImageLabel", { Name = "Star", Size = UDim2.fromOffset(14, 14), Visible = false, Image = "rbxassetid://etoile", ZIndex = 1, BackgroundTransparency = 1 }, model)
		local gain = new("Frame", { Name = "GainFly", Size = UDim2.fromScale(0.25, 0.5), Visible = false, ZIndex = 2, BackgroundTransparency = 1 }, model)
		label("Amount", gain, "+55", { ZIndex = 3, Size = UDim2.fromScale(0.6, 1) })
		new("ImageLabel", { Name = "Icon", Image = "rbxassetid://chaussure", ZIndex = 2 }, gain)
	end
	return model
end
local function modelV8()
	local model = new("BillboardGui", { Name = "BB_TreadmillGoal", Size = UDim2.fromOffset(352, 107), Enabled = false })
	label("Title", model, "ZONE 2")
	local panel = new("Frame", { Name = "Panel", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, model)
	local progress = new("Frame", { Name = "Progress", Size = UDim2.fromScale(0.6432, 0.3084) }, panel)
	new("Frame", { Name = "Fill", Size = UDim2.fromScale(0.6, 1) }, progress)
	label("Label", progress, "", { Visible = false })
	local head = new("ImageLabel", { Name = "PlayerHead", Visible = false, Position = UDim2.fromScale(0.5, 0.03) }, progress)
	head:SetAttribute("MinX", 0.1886)
	head:SetAttribute("MaxX", 0.9174)
	row(panel)
	label("Hint", panel, "SPEED REQUIRED")
	local open = new("Frame", { Name = "BandOpen", Size = UDim2.fromScale(1, 1), Visible = false }, model)
	label("OpenLabel", open, "OPEN!")
	local monuments = new("Frame", { Name = "Monuments", Size = UDim2.fromScale(1, 1) }, model)
	for n = 2, 12 do new("ImageLabel", { Name = `Zone{n}`, Visible = false }, monuments) end
	return model
end
ASSETS.UI.BB_TreadmillGoal:Destroy()
;(if MODEL == "v8" then modelV8() else modelV9(MODEL == "nu")).Parent = ASSETS.UI

-- Compteur Speed du HUD : en bas à gauche.
OBJ.Counter = el(PLAYER_GUI.UI_HUD, "Speed")

-- Le serveur : une seconde de tapis = StatsService.AddSpeed puis Refresh (Speed, puis ShownSpeed).
SERVER = { speed = 0, trail = 1 }
function publish()
	P1:SetAttribute("TrailMultiplier", if SERVER.trail > 1 then SERVER.trail else nil)
	P1:SetAttribute("Speed", SERVER.speed)
	P1:SetAttribute("ShownSpeed", SERVER.speed * SERVER.trail)
end
function credit(amount, multiplier)
	P1:SetAttribute("TreadmillMultiplier", multiplier or 1)
	SERVER.speed += amount
	publish()
end
