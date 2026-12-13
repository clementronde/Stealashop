--!strict
-- InventoryFullAlert (client ; L-842, demande de Clément du 12/12 ; réglages et règle : Shared/InventoryFullAlert) : l'alerte
-- « inventaire plein » au centre de l'écran. Module d'aide (sous-dossier : le Loader ne le démarre pas), appelé par
-- NotifyController quand un Notify du serveur arrive avec le genre « InventoryFull » (le serveur seul décide de l'envoyer,
-- Features.InventoryFullAlert). Rien n'est envoyé au serveur.
--
-- Écran : InventoryFullV0 dans le PlayerGui, construit ici (pas d'écran de Clément pour l'instant) : un cadre au centre
-- (tailles en Scale, UIAspectRatioConstraint), Title = « INVENTORY FULL! » en rouge, Subtitle = « Display or sell an
-- item » dessous. Police et contour : ceux des messages du jeu (UI_Toast.Stack.Template de Clément : FontFace et ses
-- UIStroke, copiés) ; sans lui, GothamBlack et un contour sombre.
-- Une alerte : rebond d'entrée (Motion.Pop, celui des messages du bas, Config/UiMotion.Toast), son Sound (FallbackSound s'il n'est pas dans
-- Assets/Sounds), Toast.Hold s à l'écran, puis effacement en Toast.FadeTime s. Un refus qui revient pendant qu'elle est à l'écran la
-- prolonge de Toast.Hold s sans rien rejouer (ni son, ni rebond) : une seule alerte par tentative, jamais en boucle.
--
-- API (client) :
--   InventoryFullAlert.Show() -> boolean     true : alerte montrée (ou prolongée) ; false : impossible (pas de PlayerGui)
--   InventoryFullAlert.GetState() -> { Shown, Alerts, Extended, Title, Subtitle, TitleColor }   pour un banc ou Studio

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Settings = require(Shared:WaitForChild("InventoryFullAlert"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local UiMotion = require(Shared:WaitForChild("Config"):WaitForChild("UiMotion"))

-- Entrée et sortie : celles des messages du bas (Config/UiMotion.Toast : 0,6 → 1 en 0,2 s, Back Out ; effacement 0,25 s).
local TOAST = UiMotion.Toast
local POP_INFO = TweenInfo.new(TOAST.Time, TOAST.Style, TOAST.Direction)

-- Ce que ce module utilise de Controllers/UI/Motion.
type MotionApi = {
	Pop: ((object: GuiObject, from: number, info: TweenInfo) -> ())?,
	TryPlaySound: ((name: string) -> boolean)?,
	PlaySound: ((name: string) -> ())?,
}

local SCREEN_NAME = "InventoryFullV0"
local TOAST_SCREEN = "UI_Toast" -- messages du bas de Clément (NotifyController), pour sa police et son contour
local TOAST_TEMPLATE = "Stack.Template"
-- V0 proposés, absents du doc :
local DISPLAY_ORDER = 16 -- au-dessus des messages du bas (15), sous l'alerte de vol (20)
local CENTER_Y = 0.45 -- centre du cadre, en part de la hauteur de l'écran
local WIDTH = 0.6 -- largeur du cadre, en part de la largeur de l'écran
local ASPECT = 4 -- largeur / hauteur du cadre
local TITLE_HEIGHT = 0.62 -- part de la hauteur du cadre
local SUBTITLE_TOP = 0.66
local SUBTITLE_HEIGHT = 0.34
local STROKE_COLOR = Color3.fromHex("#1B1B24") -- contour de la planche 10.6 (repli sans UI_Toast)
local STROKE_THICKNESS = 3

local localPlayer = Players.LocalPlayer

local InventoryFullAlert = {}

local screen: ScreenGui? = nil
local frame: Frame? = nil
local title: TextLabel? = nil
local subtitle: TextLabel? = nil
local hideAt = 0 -- os.clock() de la fin de Hold
local token = 0
local shown = false
local alerts = 0 -- alertes montrées (son et rebond)
local extended = 0 -- refus revenus pendant l'alerte (prolongée, rien de rejoué)
local fades: { Tween } = {} -- effacement en cours (annulé par une nouvelle alerte)

local motion: MotionApi? = nil
local motionLooked = false

local function motionApi(): MotionApi?
	if not motionLooked then
		motionLooked = true
		local module = script.Parent:FindFirstChild("Motion")
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module :: any)
			motion = if ok and type(result) == "table" then result :: any else nil
		end
	end
	return motion
end

-- Police et contour des messages du jeu (UI_Toast de Clément), sinon le repli.
local function style(label: TextLabel, template: TextLabel?)
	if template then
		label.FontFace = template.FontFace
		local strokes = 0
		for _, child in template:GetChildren() do
			if child:IsA("UIStroke") then
				child:Clone().Parent = label
				strokes += 1
			end
		end
		if strokes > 0 then
			return
		end
	else
		label.Font = Enum.Font.GothamBlack
	end
	local stroke = Instance.new("UIStroke")
	stroke.Color = STROKE_COLOR
	stroke.Thickness = STROKE_THICKNESS
	stroke.Parent = label
end

local function newLabel(name: string, text: string, color: Color3, top: number, height: number, parent: Frame, template: TextLabel?): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.fromScale(0.5, top)
	label.Size = UDim2.fromScale(1, height)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.TextColor3 = color
	label.Text = text
	style(label, template)
	label.Parent = parent
	return label
end

-- L'écran, construit au premier refus (et de nouveau si le PlayerGui a changé).
local function ensure(playerGui: Instance): Frame
	local current = frame
	if screen and screen.Parent == playerGui and current then
		return current
	end
	if screen then
		screen:Destroy()
	end
	local found = playerGui:FindFirstChild(TOAST_SCREEN)
	local template = if found then Find.path(found, TOAST_TEMPLATE) else nil
	local toast: TextLabel? = if template and template:IsA("TextLabel") then template :: TextLabel else nil

	local gui = Instance.new("ScreenGui")
	gui.Name = SCREEN_NAME
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true -- vrai centre de l'écran
	gui.DisplayOrder = DISPLAY_ORDER

	local box = Instance.new("Frame")
	box.Name = "Alert"
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, CENTER_Y)
	box.Size = UDim2.fromScale(WIDTH, WIDTH / ASPECT)
	box.BackgroundTransparency = 1
	box.Active = false
	box.Visible = false
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = ASPECT
	ratio.Parent = box
	box.Parent = gui

	title = newLabel("Title", Settings.Title, Settings.Color, 0, TITLE_HEIGHT, box, toast)
	subtitle = newLabel("Subtitle", Settings.Subtitle, Settings.SubtitleColor, SUBTITLE_TOP, SUBTITLE_HEIGHT, box, toast)
	gui.Parent = playerGui
	screen, frame = gui, box
	return box
end

local function setTransparency(box: Frame, value: number, info: TweenInfo?)
	for _, tween in fades do
		tween:Cancel()
	end
	table.clear(fades)
	for _, child in box:GetDescendants() do
		local goal: { [string]: number }? = nil
		if child:IsA("TextLabel") then
			goal = { TextTransparency = value }
		elseif child:IsA("UIStroke") then
			goal = { Transparency = value }
		end
		if goal then
			if info then
				local tween = TweenService:Create(child, info, goal)
				table.insert(fades, tween)
				tween:Play()
			else
				for key, v in goal do
					(child :: any)[key] = v
				end
			end
		end
	end
end

local function hideLater(box: Frame, mine: number)
	local function check()
		if token ~= mine or box.Parent == nil then
			return
		end
		local left = hideAt - os.clock()
		if left > 0 then
			task.delay(left, check)
			return
		end
		shown = false
		local fade = math.max(TOAST.FadeTime, 0)
		if fade > 0 then
			setTransparency(box, 1, TweenInfo.new(fade, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
		end
		task.delay(fade, function()
			if token == mine and not shown then
				box.Visible = false
			end
		end)
	end
	task.delay(TOAST.Hold, check)
end

function InventoryFullAlert.Show(): boolean
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return false
	end
	local now = os.clock()
	if shown and now < hideAt and frame ~= nil and frame.Parent ~= nil then
		hideAt = now + TOAST.Hold -- le même refus revenu : prolongée, rien de rejoué
		extended += 1
		return true
	end
	local box = ensure(playerGui)
	token += 1
	shown = true
	hideAt = now + TOAST.Hold
	alerts += 1
	setTransparency(box, 0, nil)
	box.Visible = true
	local api = motionApi()
	local pop = if api then api.Pop else nil
	if pop then
		pop(box, TOAST.From, POP_INFO)
	end
	local try = if api then api.TryPlaySound else nil
	if not (try and try(Settings.Sound)) then
		local play = if api then api.PlaySound else nil
		if play then
			play(Settings.FallbackSound)
		end
	end
	hideLater(box, token)
	return true
end

function InventoryFullAlert.GetState(): { Shown: boolean, Alerts: number, Extended: number, Title: string?, Subtitle: string?, TitleColor: Color3? }
	local box = frame
	local visible = shown and box ~= nil and box.Visible and box.Parent ~= nil
	return {
		Shown = visible,
		Alerts = alerts,
		Extended = extended,
		Title = if title then title.Text else nil,
		Subtitle = if subtitle then subtitle.Text else nil,
		TitleColor = if title then title.TextColor3 else nil,
	}
end

return InventoryFullAlert
