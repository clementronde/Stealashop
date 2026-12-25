--!strict
-- CodeController (MAJ 0 ; agent a162, vague 50) : champ de code cadeau et compte à rebours de la prochaine MAJ,
-- dans UI_Settings ou UI_Rewards (le 1er trouvé ; noms proposés à Clément, tous facultatifs) :
--   CodeBox        TextBox : le code saisi (Entrée l'envoie aussi) ;
--   RedeemButton   GuiButton : envoie RedeemCode(CodeBox.Text) ;
--   CodeStatus     TextLabel : la réponse du serveur (« Code redeemed! », « Invalid code »…) ;
--   UpdateCountdown TextLabel : « NEXT UPDATE IN 2d 04h » (Config/Codes), caché quand la date est passée.
-- Sans ces éléments, rien ne se passe (la réponse arrive aussi en Notify). Aucun style n'est touché.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Codes = require(Shared:WaitForChild("Config"):WaitForChild("Codes"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))

-- L-1057 (Features.MomentSounds, UI/MomentCues) : Reward_Claim quand un code est accepté. Absent (bancs à liste de modules fixe) : comme avant.
local cues: any = (function(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("MomentCues") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local SCREENS = { "UI_Settings", "UI_Rewards" }
local REFRESH = 1 -- V0 : cadence (s) du compte à rebours

local localPlayer = Players.LocalPlayer
local net: any = nil
local bound: { [Instance]: boolean } = {}
local countdowns: { TextLabel } = {}
local statuses: { TextLabel } = {}

-- a290 (L-270) : signal de clic de Controllers/UI/Motion.Activated (relâché dans le bord du bouton écrasé par
-- Press = Squash compris, un seul clic par appui) ; sans Motion (banc), l'Activated de Roblox.
local function clicked(button: GuiButton): RBXScriptSignal
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("Motion") else nil
	if module and module:IsA("ModuleScript") then
		local ok, motion = pcall(require, module)
		if ok and type(motion) == "table" and type((motion :: any).Activated) == "function" then
			return (motion :: any).Activated(button)
		end
	end
	return button.Activated
end

local function first(gui: Instance, name: string, class: string): Instance?
	for _, found in Find.all(gui, name) do
		if found:IsA(class) then
			return found
		end
	end
	return nil
end

local function bind(gui: Instance)
	if bound[gui] then
		return
	end
	bound[gui] = true
	local box = first(gui, "CodeBox", "TextBox") :: TextBox?
	local button = first(gui, "RedeemButton", "GuiButton") :: GuiButton?
	local status = first(gui, "CodeStatus", "TextLabel") :: TextLabel?
	local countdown = first(gui, "UpdateCountdown", "TextLabel") :: TextLabel?
	if status then
		table.insert(statuses, status)
	end
	if countdown then
		table.insert(countdowns, countdown)
	end
	if box == nil then
		return
	end
	local field: TextBox = box
	local function send()
		local text = field.Text
		if text ~= "" and #text <= Codes.MaxLength and net then
			net.Client.RedeemCode:Fire(text)
		end
	end
	if button then
		clicked(button):Connect(send)
	end
	field.FocusLost:Connect(function(enter: boolean)
		if enter then
			send()
		end
	end)
end

local function refresh()
	local now = Workspace:GetServerTimeNow()
	local text = Codes.FormatCountdown(Codes.NextUpdateAt(now) - now)
	for _, label in countdowns do
		label.Visible = text ~= nil
		if text then
			label.Text = string.format(Codes.CountdownFormat, text)
		end
	end
end

local CodeController = {}


function CodeController.Start()
	net = require(Shared:WaitForChild("Net"):WaitForChild("Net") :: ModuleScript) :: any
	net.Client.CodeResult:Connect(function(status: string, message: string)
		if status == "Redeemed" and cues then
			cues.Action("Reward_Claim")
		end
		for _, label in statuses do
			label.Text = message
		end
	end)
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if table.find(SCREENS, child.Name) and child:IsA("ScreenGui") then
			bind(child)
			refresh()
		end
	end)
	for _, name in SCREENS do
		local gui = playerGui:FindFirstChild(name)
		if gui and gui:IsA("ScreenGui") then
			bind(gui)
		end
	end
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed >= REFRESH then
			elapsed = 0
			refresh()
		end
	end)
	refresh()
end

function CodeController.GetCountdownText(): string?
	local now = Workspace:GetServerTimeNow()
	return Codes.FormatCountdown(Codes.NextUpdateAt(now) - now)
end

return CodeController
