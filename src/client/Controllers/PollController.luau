--!strict
-- PollController (L-856, Clément ; L-892 point 8 « OK V0 » ; maquette UI-019 v7 « Sondage chez les joueurs » ; client) : l'écran
-- UI_Poll de Clément, ouvert chez chaque joueur pendant un sondage d'admin (remote PollState, envoyé par AdminPollService ;
-- interrupteur Features.AdminPollsTab côté serveur : coupé, rien n'arrive et rien ne s'ouvre).
--
-- Noms (Contract/UI, facultatifs) : Root, QuestionLabel, quatre choix ChoiceButton1 à ChoiceButton4 (ou quatre boutons nommés
-- ChoiceButton, dans l'ordre de leur LayoutOrder) avec, dans chacun : LetterLabel, AnswerLabel, PercentLabel, BarFill (largeur =
-- part des votes), YourVoteMark (montré sur le choix du joueur) ; TimerLabel, VotesLabel, CloseButton. Un choix sans réponse est
-- caché. Un appui sur un choix envoie PollVote(Id, n) une fois (le serveur refuse un second vote) ; CloseButton ferme l'écran
-- jusqu'au sondage suivant. PollState("") : écran fermé.
-- Sans UI_Poll : rien n'est montré (aucun repli : l'écran est à Clément), une ligne dans la sortie. Lot D du 16/12
-- (Features.AdminFixes1612 / …Dev) : sans UI_Poll, l'écran posé sous le nom UI_Poll_F2R est pris (mêmes noms).
-- Touché dans l'écran : Enabled, Text des étiquettes, Visible des choix et de YourVoteMark, Size de BarFill (largeur seulement).
-- Features.ScreenFixes2212 : fermé ou fini pendant qu'un masque du HUD le cache, il ne revient pas ; son minuteur continue.
--
-- API (bancs) :
--   PollController.Apply(gui, data)        remplit l'écran d'après un état (table décodée)
--   PollController.Choices(gui) -> { GuiButton }
--   PollController.Close()                 L-974 : comme CloseButton (ButtonB, Config/Gamepad.Popups)

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))

local PollController = {}

local SCREEN = "UI_Poll"
local SCREEN_F2R = "UI_Poll_F2R" -- Lot D (Features.AdminFixes1612) : nom de pose des écrans F2R de Clément (Enabled = false)
local LETTERS = { "A", "B", "C", "D" }
local localPlayer = Players.LocalPlayer

local net: any = nil
local current: any = nil -- dernier état reçu
local closedId: string? = nil -- sondage fermé par CloseButton
local lastVoteAt = -math.huge -- un appui par seconde au plus (débit du remote) ; le vote compte quand l'état revient avec Mine
local bound: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local said = false
local ticking = false

local function timerText(data: any): string
	if data.Ended == true then
		return "ENDED"
	end
	local left = math.max(0, math.ceil((tonumber(data.EndsAt) or 0) - Workspace:GetServerTimeNow()))
	return string.format("%d:%02d", left // 60, left % 60)
end

local function setText(root: Instance, name: string, value: string)
	local found = Find.path(root, name)
	if found and (found:IsA("TextLabel") or found:IsA("TextButton")) then
		(found :: any).Text = value
	end
end

function PollController.Choices(gui: Instance): { GuiButton }
	local list: { GuiButton } = {}
	for index = 1, 4 do
		local found = Find.path(gui, `ChoiceButton{index}`)
		if found and found:IsA("GuiButton") then
			table.insert(list, found)
		end
	end
	if #list > 0 then
		return list
	end
	for _, found in Find.all(gui, "ChoiceButton") do
		if found:IsA("GuiButton") then
			table.insert(list, found)
		end
	end
	table.sort(list, function(a: GuiButton, b: GuiButton): boolean
		if a.LayoutOrder ~= b.LayoutOrder then
			return a.LayoutOrder < b.LayoutOrder
		end
		return a.AbsolutePosition.X + a.AbsolutePosition.Y * 10000 < b.AbsolutePosition.X + b.AbsolutePosition.Y * 10000
	end)
	return list
end

-- Lot D du 16/12 (L-935 point 19, Features.AdminFixes1612 / …Dev), lu à chaque appel ; sans les modules : coupé.
local function fixesOn(): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:WaitForChild("Config")
		local flags = (require :: any)(config:WaitForChild("Features"))
		if flags.AdminFixes1612 == true then
			return true
		end
		local ids = config:FindFirstChild("ProductIds")
		return flags.AdminFixes1612Dev == true and ids ~= nil and (require :: any)(ids).IsDev == true
	end)
	return ok and on == true
end

local function screen(): ScreenGui?
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local gui = if playerGui then playerGui:FindFirstChild(SCREEN) else nil
	if gui == nil and playerGui ~= nil and fixesOn() then
		gui = playerGui:FindFirstChild(SCREEN_F2R) -- Lot D : l'écran converti de Clément, avant son renommage
	end
	return if gui and gui:IsA("ScreenGui") then gui else nil
end

function PollController.Apply(gui: Instance, data: any)
	local answers: { string } = if type(data.Answers) == "table" then data.Answers else {}
	local counts: { number } = if type(data.Counts) == "table" then data.Counts else {}
	local total = if type(data.Total) == "number" then data.Total else 0
	local mine = if type(data.Mine) == "number" then data.Mine else 0
	setText(gui, "QuestionLabel", tostring(data.Question or ""))
	for index, button in PollController.Choices(gui) do
		local answer = answers[index]
		button.Visible = answer ~= nil
		if answer ~= nil then
			local share = if total > 0 then (counts[index] or 0) / total else 0
			setText(button, "LetterLabel", LETTERS[index] or "")
			setText(button, "AnswerLabel", tostring(answer))
			setText(button, "PercentLabel", `{math.floor(share * 100 + 0.5)}%`)
			local bar = Find.path(button, "BarFill")
			if bar and bar:IsA("GuiObject") then
				bar.Size = UDim2.new(share, 0, bar.Size.Y.Scale, bar.Size.Y.Offset)
			end
			local mark = Find.path(button, "YourVoteMark")
			if mark and mark:IsA("GuiObject") then
				mark.Visible = mine == index
			end
		end
	end
	setText(gui, "VotesLabel", `{total} VOTE{if total == 1 then "" else "S"}`)
	setText(gui, "TimerLabel", timerText(data))
end

-- a290 (L-270) : signal de clic de Controllers/UI/Motion.Activated, comme les autres écrans ; sans Motion (banc), l'Activated de Roblox.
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

-- Features.ScreenFixes2212 : Controllers/UI/HudMask, par qui l'écran se lit et s'écrit ; nil coupé ou sans lui (Enabled, comme avant).
local function maskApi(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("HudMask") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, api = pcall(require, module :: any)
	return if ok and type(api) == "table" and (api :: any).FixesOn ~= nil and (api :: any).FixesOn() then api else nil
end

local function isShown(gui: ScreenGui): boolean
	local api = maskApi()
	return if api then api.IsShown(gui) else gui.Enabled
end

local function setShown(gui: ScreenGui, on: boolean)
	local api = maskApi()
	if api then
		api.SetShown(gui, on)
	else
		gui.Enabled = on
	end
end

-- CloseButton (ou ButtonB, L-974) : fermé jusqu'au sondage suivant.
local function closeScreen(gui: ScreenGui)
	closedId = if current then current.Id else nil
	setShown(gui, false)
end

function PollController.Close()
	local gui = screen()
	if gui and isShown(gui) then
		closeScreen(gui)
	end
end

local function bind(gui: ScreenGui)
	if bound[gui] then
		return
	end
	bound[gui] = true
	for index, button in PollController.Choices(gui) do
		clicked(button):Connect(function()
			local state = current
			if state == nil or state.Ended == true or type(state.Id) ~= "string" or (state.Mine or 0) ~= 0 then
				return
			end
			if net == nil or net.Client.PollVote == nil or os.clock() - lastVoteAt < 1 then
				return
			end
			lastVoteAt = os.clock() -- un vote perdu (débit) se retente : le serveur refuse de toute façon un second vote
			net.Client.PollVote:Fire(state.Id, index)
		end)
	end
	local close = Find.path(gui, "CloseButton")
	if close and close:IsA("GuiButton") then
		clicked(close):Connect(function()
			closeScreen(gui)
		end)
	end
end

local function refresh()
	local gui = screen()
	if gui == nil then
		if current ~= nil and not said then
			said = true
			if RunService:IsStudio() then
				print("[PollController] UI_Poll absent : sondage pas montré (écran de Clément à poser)")
			end
		end
		return
	end
	bind(gui)
	if current == nil or current.Id == closedId then
		setShown(gui, false)
		return
	end
	PollController.Apply(gui, current)
	setShown(gui, true)
	if not ticking then
		-- Minuteur : une fois par seconde, seulement tant qu'un sondage est montré (aucun sans sondage).
		ticking = true
		task.spawn(function()
			while current ~= nil and isShown(gui) do
				task.wait(1)
				if current ~= nil then
					setText(gui, "TimerLabel", timerText(current))
				end
			end
			ticking = false
		end)
	end
end

function PollController.Start()
	local ok, result = pcall(function(): any
		local loaded = (require :: any)(Shared:WaitForChild("Net"):WaitForChild("Net"))
		return if loaded.Client.PollState ~= nil then loaded else nil
	end)
	if not ok or type(result) ~= "table" then
		return
	end
	net = result
	net.Client.PollState:Connect(function(json: string)
		if json == "" then
			current = nil
		else
			local okJson, data = pcall(function(): any
				return HttpService:JSONDecode(json)
			end)
			if not okJson or type(data) ~= "table" or type(data.Id) ~= "string" then
				return
			end
			current = data
		end
		refresh()
	end)
	-- Écran remis à la réapparition (ResetOnSpawn) : l'état en cours y est remis.
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if (child.Name == SCREEN or (child.Name == SCREEN_F2R and fixesOn())) and current ~= nil then
			refresh()
		end
	end)
end

return PollController
