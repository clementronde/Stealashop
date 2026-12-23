--!strict
-- Dessin d'une invite E dynamique (PromptDynamicController). Modèle BB_Prompt de Clément s'il est posé (Contract/UI), sinon
-- V0 qui reprend l'aspect des invites de Roblox (CoreScripts/ProximityPrompt.lua : 72 px de haut, touche à gauche, texte
-- et objet, anneau du maintien). Mêmes noms d'éléments dans les deux, ceux de Clément (L-425, tools/clement/uifx) :
--   Action (TextLabel) = ActionText ; Object = ObjectText ; Key = la touche du clavier ; KeyIcon (ImageLabel) = bouton de
--   manette, doigt ou touche spéciale ; HoldFill = maintien, largeur de 0 à 1 (HoldBar, son cadre, caché sans maintien).
-- Modèle de Clément : sa taille en px (Offset) est celle au contact ; son contenu est en Scale.
--
--   Look.Build(prompt, inputType, template?) -> View
--   Look.Refresh(view)                       textes, touche (l'invite a changé)
--   Look.Layout(view, scale)                 taille du billboard ; pose view.Width et view.Height (px)
--   Look.Paint(view, alpha, progress, press, scale) opacité (0 à 1), maintien (0 à 1), appui (0 à 1), échelle des gestes
-- Les gestes (L-996) grossissent Stage, le cadre plein billboard qui tient tout le dessin, depuis son centre : la taille du
-- billboard et la zone à toucher (Hit, hors de Stage) ne bougent pas.

local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Settings = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("PromptDynamic"))

type Fade = { Object: Instance, Property: string, Value: number, HoldHide: boolean }
type Own = { -- V0 seulement
	Card: Frame,
	Box: Frame, -- la touche et l'anneau : grandit pendant l'appui au doigt
	Cap: ImageLabel,
	Left: ImageLabel,
	LeftGradient: UIGradient,
	Right: ImageLabel,
	RightGradient: UIGradient,
}
export type View = {
	Prompt: ProximityPrompt,
	Gui: BillboardGui,
	InputType: Enum.ProximityPromptInputType,
	Action: TextLabel,
	Object: TextLabel?,
	Key: TextLabel?,
	KeyIcon: ImageLabel?,
	HoldFill: GuiObject?,
	Hit: TextButton?, -- doigt, ou ClickablePrompt
	Own: Own?,
	Zoom: UIScale, -- échelle des gestes
	BaseWidth: number,
	BaseHeight: number,
	KeySize: number,
	Width: number,
	Height: number,
	Fades: { Fade },
	Alpha: number, -- dernières valeurs peintes
	Press: number,
	Progress: number,
}

local Look = {}

local OWN_HEIGHT = 72 -- px, comme l'invite de Roblox
local TEXT_RIGHT = 24
local ACTION_SIZE, OBJECT_SIZE = 19, 14
local FONT = Enum.Font.GothamMedium
local BACKGROUND = Color3.new(0.07, 0.07, 0.07)
local WHITE = Color3.new(1, 1, 1)
local GREY = Color3.new(0.7, 0.7, 0.7)
local CONTROLS = "rbxasset://textures/ui/Controls/"

local KEY_IMAGES: { [Enum.KeyCode]: string } = {
	[Enum.KeyCode.Backspace] = CONTROLS .. "backspace.png",
	[Enum.KeyCode.Return] = CONTROLS .. "return.png",
	[Enum.KeyCode.LeftShift] = CONTROLS .. "shift.png",
	[Enum.KeyCode.RightShift] = CONTROLS .. "shift.png",
	[Enum.KeyCode.Tab] = CONTROLS .. "tab.png",
	[Enum.KeyCode.Space] = CONTROLS .. "spacebar.png",
}

local FADE_PROPS = {
	{ "GuiObject", "BackgroundTransparency" },
	{ "TextLabel", "TextTransparency" },
	{ "TextLabel", "TextStrokeTransparency" },
	{ "ImageLabel", "ImageTransparency" },
	{ "UIStroke", "Transparency" },
}

local function image(name: string, id: string, width: number, height: number, parent: Instance): ImageLabel
	local label = Instance.new("ImageLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(width / OWN_HEIGHT, height / OWN_HEIGHT)
	label.Image = id
	label.Parent = parent
	return label
end

local function text(name: string, color: Color3, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Font = FONT
	label.TextColor3 = color
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = ""
	label.Parent = parent
	return label
end

-- Moitié de l'anneau du maintien (comme Roblox) : l'image coupée en deux, chaque moitié découverte par un dégradé tourné.
local function half(parent: Instance, left: boolean): (ImageLabel, UIGradient)
	local clip = Instance.new("Frame")
	clip.Name = if left then "RingLeft" else "RingRight"
	clip.BackgroundTransparency = 1
	clip.ClipsDescendants = true
	clip.Size = UDim2.fromScale(0.5, 1)
	clip.Position = UDim2.fromScale(if left then 0 else 0.5, 0)
	clip.Parent = parent
	local ring = Instance.new("ImageLabel")
	ring.Name = "Ring"
	ring.BackgroundTransparency = 1
	ring.Size = UDim2.fromScale(2, 1)
	ring.Position = UDim2.fromScale(if left then 0 else -1, 0)
	ring.Image = CONTROLS .. "RadialFill.png"
	ring.Visible = false
	ring.Parent = clip
	local gradient = Instance.new("UIGradient")
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.51, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Rotation = if left then 180 else 0
	gradient.Parent = ring
	return ring, gradient
end

local function buildOwn(): (BillboardGui, Own)
	local gui = Instance.new("BillboardGui")
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Size = UDim2.fromOffset(OWN_HEIGHT, OWN_HEIGHT)
	local card = Instance.new("Frame")
	card.Name = "Card"
	card.BackgroundColor3 = BACKGROUND
	card.BackgroundTransparency = 0.2
	card.BorderSizePixel = 0
	card.Size = UDim2.fromScale(1, 1)
	card.Parent = gui
	Instance.new("UICorner").Parent = card
	local slot = Instance.new("Frame") -- le carré de gauche
	slot.Name = "KeySlot"
	slot.BackgroundTransparency = 1
	slot.Size = UDim2.fromScale(1, 1)
	slot.SizeConstraint = Enum.SizeConstraint.RelativeYY
	slot.Parent = card
	local box = Instance.new("Frame")
	box.Name = "KeyBox"
	box.BackgroundTransparency = 1
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.Size = UDim2.fromScale(1, 1)
	box.Parent = slot
	local round = Instance.new("Frame")
	round.Name = "Round"
	round.BackgroundColor3 = WHITE
	round.BackgroundTransparency = 0.5
	round.BorderSizePixel = 0
	round.AnchorPoint = Vector2.new(0.5, 0.5)
	round.Position = UDim2.fromScale(0.5, 0.5)
	round.Size = UDim2.fromScale(48 / OWN_HEIGHT, 48 / OWN_HEIGHT)
	round.Parent = box
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = round
	local cap = image("KeyCap", CONTROLS .. "key_single.png", 28, 30, box)
	image("KeyIcon", "", 24, 24, box)
	local key = text("Key", WHITE, box)
	key.AutoLocalize = false
	key.Size = UDim2.fromScale(1, 1)
	key.Position = UDim2.fromScale(0, -1 / OWN_HEIGHT)
	key.TextXAlignment = Enum.TextXAlignment.Center
	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.BackgroundTransparency = 1
	bar.AnchorPoint = Vector2.new(0.5, 0.5)
	bar.Position = UDim2.fromScale(0.5, 0.5)
	bar.Size = UDim2.fromScale(58 / OWN_HEIGHT, 58 / OWN_HEIGHT)
	bar.Parent = box
	local left, leftGradient = half(bar, true)
	local right, rightGradient = half(bar, false)
	text("Action", WHITE, card)
	text("Object", GREY, card)
	return gui,
		{
			Card = card,
			Box = box,
			Cap = cap,
			Left = left,
			LeftGradient = leftGradient,
			Right = right,
			RightGradient = rightGradient,
		}
end

local function find(root: Instance, name: string, class: string): any
	local found = root:FindFirstChild(name, true)
	return if found and found:IsA(class) then found else nil
end

local function shownText(label: TextLabel?, value: string, prompt: ProximityPrompt)
	if label then
		label.AutoLocalize = prompt.AutoLocalize
		label.RootLocalizationTable = prompt.RootLocalizationTable
		label.Text = value
		label.Visible = value ~= ""
	end
end

-- La touche à montrer : (texte, image, largeur et hauteur de l'image dans la V0, taille du texte dans la V0).
local function glyph(view: View): (string, string, number, number, number)
	local prompt = view.Prompt
	if view.InputType == Enum.ProximityPromptInputType.Touch then
		return "", CONTROLS .. "TouchTapIcon.png", 25, 31, 14
	elseif view.InputType == Enum.ProximityPromptInputType.Gamepad then
		local ok, id = pcall(function(): string
			return UserInputService:GetImageForKeyCode(prompt.GamepadKeyCode)
		end)
		if ok and type(id) == "string" and id ~= "" then
			return "", id, 24, 24, 14
		end
		return (string.gsub(prompt.GamepadKeyCode.Name, "^Button", "")), "", 24, 24, 14
	end
	local id = KEY_IMAGES[prompt.KeyboardKeyCode]
	if id then
		return "", id, 36, 36, 14
	end
	local ok, value = pcall(function(): string
		return UserInputService:GetStringForKeyCode(prompt.KeyboardKeyCode)
	end)
	local shown = if ok and type(value) == "string" and value ~= "" then value else prompt.KeyboardKeyCode.Name
	return shown, "", 24, 24, if #shown > 2 then 10 else 14
end

function Look.Refresh(view: View)
	local prompt = view.Prompt
	shownText(view.Action, prompt.ActionText, prompt)
	shownText(view.Object, prompt.ObjectText, prompt)
	local letter, id, width, height, size = glyph(view)
	view.KeySize = size
	local key, icon = view.Key, view.KeyIcon
	if key then
		key.Text = letter
		key.Visible = letter ~= ""
	end
	if icon then
		icon.Image = id
		icon.Visible = id ~= ""
	end
	local own = view.Own
	if own then
		own.Cap.Visible = view.InputType == Enum.ProximityPromptInputType.Keyboard
		if icon then
			icon.Size = UDim2.fromScale(width / OWN_HEIGHT, height / OWN_HEIGHT)
		end
	end
	local fill = view.HoldFill
	if fill then
		local holder = fill.Parent
		local shown: Instance = if holder and holder.Name == "HoldBar" then holder else fill
		if shown:IsA("GuiObject") then
			shown.Visible = prompt.HoldDuration > 0
		end
	end
end

function Look.Build(prompt: ProximityPrompt, inputType: Enum.ProximityPromptInputType, template: BillboardGui?): View
	local gui: BillboardGui, own: Own? = nil :: any, nil
	if template then
		gui = template:Clone()
	else
		gui, own = buildOwn()
	end
	gui.Name = "Prompt"
	gui.Enabled = true
	gui.AlwaysOnTop = true
	gui.MaxDistance = math.huge
	gui.StudsOffset = Vector3.zero
	gui.StudsOffsetWorldSpace = Vector3.zero
	gui.ClipsDescendants = false -- le sursaut dépasse un instant du billboard
	local stage = Instance.new("Frame")
	stage.Name = "Stage"
	stage.BackgroundTransparency = 1
	stage.AnchorPoint = Vector2.new(0.5, 0.5)
	stage.Position = UDim2.fromScale(0.5, 0.5)
	stage.Size = UDim2.fromScale(1, 1)
	for _, child in gui:GetChildren() do
		child.Parent = stage
	end
	local zoom = Instance.new("UIScale")
	zoom.Parent = stage
	stage.Parent = gui
	local size = gui.Size
	local view: View = {
		Prompt = prompt,
		Gui = gui,
		InputType = inputType,
		Action = find(gui, "Action", "TextLabel"),
		Object = find(gui, "Object", "TextLabel"),
		Key = find(gui, "Key", "TextLabel"),
		KeyIcon = find(gui, "KeyIcon", "ImageLabel"),
		HoldFill = find(gui, "HoldFill", "GuiObject"),
		Hit = nil,
		Own = own,
		Zoom = zoom,
		BaseWidth = if size.X.Offset > 0 then size.X.Offset else 240,
		BaseHeight = if size.Y.Offset > 0 then size.Y.Offset else OWN_HEIGHT,
		KeySize = 14,
		Width = 0,
		Height = 0,
		Fades = {},
		Alpha = -1,
		Press = -1,
		Progress = -1,
	}
	for _, object in gui:GetDescendants() do
		-- Pendant l'appui, l'invite de Roblox ne garde que la touche et l'anneau (V0 seulement).
		local holdHide = own ~= nil and (object == own.Card or object == view.Action or object == view.Object)
		for _, rule in FADE_PROPS do
			if object:IsA(rule[1]) then
				table.insert(view.Fades, { Object = object, Property = rule[2], Value = (object :: any)[rule[2]], HoldHide = holdHide })
			end
		end
	end
	if inputType == Enum.ProximityPromptInputType.Touch or prompt.ClickablePrompt then
		local hit = Instance.new("TextButton")
		hit.Name = "Hit"
		hit.Text = ""
		hit.BackgroundTransparency = 1
		hit.Size = UDim2.fromScale(1, 1)
		hit.Selectable = false
		hit.ZIndex = 100
		hit.Parent = gui
		gui.Active = true
		view.Hit = hit
	end
	Look.Refresh(view)
	return view
end

function Look.Layout(view: View, scale: number)
	local height = view.BaseHeight * scale
	local width = view.BaseWidth * scale
	local own = view.Own
	if own then
		if view.Zoom.Scale ~= 1 then
			view.Zoom.Scale = 1 -- TextBounds lu au repos, dans la même image (Paint remet l'échelle) : la largeur ne suit pas le geste
		end
		-- Texte à côté de la touche ; largeur d'après le texte montré (traduction comprise).
		local action, object = view.Action, view.Object :: TextLabel
		local both = object.Text ~= ""
		local actionSize = math.max(ACTION_SIZE * scale, Settings.MinTextPx)
		local objectSize = math.max(OBJECT_SIZE * scale, Settings.MinTextPx)
		if view.Height ~= height then
			action.TextSize = actionSize
			object.TextSize = objectSize
			action.Size = UDim2.new(1, -height, 0.4, 0)
			object.Size = UDim2.new(1, -height, 0.4, 0)
			action.AnchorPoint = Vector2.new(0, 0.5)
			object.AnchorPoint = Vector2.new(0, 0.5)
		end
		local actionAt = UDim2.new(0, height, 0.5 + (if both then 9 / OWN_HEIGHT else 0), 0)
		if action.Position ~= actionAt then
			action.Position = actionAt
			object.Position = UDim2.new(0, height, 0.5 - 10 / OWN_HEIGHT, 0)
		end
		width = height
		if both or action.Text ~= "" then
			local label = math.max(if action.Text ~= "" then action.TextBounds.X else 0, if both then object.TextBounds.X else 0)
			width += label + (if both then TEXT_RIGHT - 9 else TEXT_RIGHT) * scale
		end
	end
	if view.Width ~= width or view.Height ~= height then
		view.Width, view.Height = width, height
		view.Gui.Size = UDim2.fromOffset(width, height)
	end
end

function Look.Paint(view: View, alpha: number, progress: number, press: number, scale: number)
	if view.Zoom.Scale ~= scale then
		view.Zoom.Scale = scale
	end
	if math.abs(alpha - view.Alpha) > 0.005 or (press ~= view.Press and view.Own ~= nil) or (alpha ~= view.Alpha and (alpha == 0 or alpha == 1)) then
		view.Alpha = alpha
		for _, fade in view.Fades do
			local part = if fade.HoldHide then alpha * (1 - press) else alpha;
			(fade.Object :: any)[fade.Property] = 1 - (1 - fade.Value) * part
		end
	end
	local own = view.Own
	if own then
		-- Au doigt, la touche grandit pour que l'anneau dépasse du doigt ; ailleurs elle s'écrase avec le reste (L-996).
		local grow = 1 + (if view.InputType == Enum.ProximityPromptInputType.Touch then 0.6 else 0) * press
		if view.Press ~= press then
			own.Box.Size = UDim2.fromScale(grow, grow)
		end
		local key = view.Key
		if key then
			local size = view.KeySize * view.Height / OWN_HEIGHT * grow
			if math.abs(key.TextSize - size) > 0.05 then
				key.TextSize = size
			end
		end
	end
	view.Press = press
	if view.Progress ~= progress then
		view.Progress = progress
		if own then
			local angle = progress * 360
			own.Right.Visible = progress > 0.01
			own.RightGradient.Rotation = math.clamp(angle, 0, 180)
			own.Left.Visible = progress > 0.5
			own.LeftGradient.Rotation = math.clamp(angle, 180, 360)
		end
		local fill = view.HoldFill
		if fill then
			fill.Size = UDim2.new(progress, 0, fill.Size.Y.Scale, fill.Size.Y.Offset)
		end
	end
end

return Look
