--!strict
-- NightQuest/Show (client ; L-1043) : lire et écrire les écrans de l'alarme en panne de Clément (UI_AlarmBands, UI_AlarmTop), leur
-- entrée et leur sortie. Contenu et mouvements : sa note docs/claude/notes/2026-12-24_alarme_et_batbat_code.md. Un élément absent :
-- rien. Le code n'écrit que ce qui est nommé ici. Module d'aide de NightQuestController.
--
-- API :
--   Show.Screen(name) -> ScreenGui?            écran du joueur local
--   Show.Part(root, path) -> GuiObject?
--   Show.Text(root, name, text)                `name` et son jumeau noir `nameShadow`
--   Show.Visible(root, name, on)               `name` et son jumeau
--   Show.Reward(root, night)                   image Night_<n> de Reward ; aucune si cette récompense n'est pas livrée. Rend son mot
--   Show.Nights(root, count)                   cases Cell_1 à Cell_5 : Won dans les nuits gagnées
--   Show.Clock() -> string                     temps avant l'aube, « 3:12 »
--   Show.Enter(object) / Show.Fade(object)     entrée depuis le centre (Pop.PopScale) ; sortie en fondu, yield, transparences rendues

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local NightQuests = require(Shared:WaitForChild("Config"):WaitForChild("NightQuests"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Motion = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Motion")) :: any

local DAWN_ATTRIBUTE = "NightPhaseEndsAt" -- NightCycleService
local POP = NightQuests.Pop

local Show = {}

function Show.Screen(name: string): ScreenGui?
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gui = if playerGui then playerGui:FindFirstChild(name) else nil
	return if gui and gui:IsA("ScreenGui") then gui else nil
end

function Show.Part(root: Instance?, path: string): GuiObject?
	local found = if root then Find.path(root, path) else nil
	return if found and found:IsA("GuiObject") then found else nil
end

function Show.Text(root: Instance, name: string, text: string)
	for _, path in { name, name .. "Shadow" } do
		local label = Show.Part(root, path)
		if label and label:IsA("TextLabel") and label.Text ~= text then
			label.Text = text
		end
	end
end

function Show.Visible(root: Instance, name: string, on: boolean)
	for _, path in { name, name .. "Shadow" } do
		local object = Show.Part(root, path)
		if object then
			object.Visible = on
		end
	end
end

function Show.Reward(root: Instance, night: number): string?
	local reward = Show.Part(root, "Reward")
	local live = NightQuests.TierAt(night) ~= nil
	local word: string? = nil
	for index = 1, #NightQuests.Tiers do
		local image = Show.Part(reward, `Night_{index}`)
		if image then
			image.Visible = live and index == night
			local value = image:GetAttribute("RewardWord")
			if live and index == night and type(value) == "string" then
				word = value
			end
		end
	end
	return word
end

function Show.Nights(root: Instance, count: number)
	local nights = Show.Part(root, "Nights")
	for index = 1, #NightQuests.Tiers do
		local cell = Show.Part(nights, `Cell_{index}`)
		if cell then
			Show.Visible(cell, "Won", index <= count)
		end
	end
end

function Show.Clock(): string
	local dawnAt = Workspace:GetAttribute(DAWN_ATTRIBUTE)
	local left = if type(dawnAt) == "number" then math.max(0, math.ceil(dawnAt - Workspace:GetServerTimeNow())) else 0
	return string.format("%d:%02d", left // 60, left % 60)
end

function Show.Enter(object: GuiObject)
	local scale = Find.path(object, "Pop.PopScale")
	if scale == nil or not scale:IsA("UIScale") then
		return
	elseif Motion.IsReduced() then
		scale.Scale = 1
		return
	end
	scale.Scale = 0
	TweenService:Create(scale, TweenInfo.new(POP.InTime, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = POP.Peak }):Play()
	task.delay(POP.InTime, function()
		TweenService:Create(scale, TweenInfo.new(POP.SettleTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end)
end

type Shade = { Object: any, Property: string, Shown: number }

function Show.Fade(object: GuiObject)
	local shades: { Shade } = {}
	local function add(target: any, property: string)
		if target[property] < 1 then
			table.insert(shades, { Object = target, Property = property, Shown = target[property] })
		end
	end
	local all: { Instance } = object:GetDescendants()
	table.insert(all, object)
	for _, target in all do
		if target:IsA("GuiObject") then
			add(target, "BackgroundTransparency")
		end
		if target:IsA("TextLabel") then
			add(target, "TextTransparency")
			add(target, "TextStrokeTransparency")
		elseif target:IsA("ImageLabel") or target:IsA("ViewportFrame") then
			add(target, "ImageTransparency")
		elseif target:IsA("UIStroke") then
			add(target, "Transparency")
		end
	end
	local from = os.clock()
	local alpha = 0
	while alpha < 1 and object.Parent ~= nil do
		task.wait()
		alpha = math.min((os.clock() - from) / POP.FadeTime, 1)
		for _, shade in shades do
			shade.Object[shade.Property] = shade.Shown + (1 - shade.Shown) * alpha
		end
	end
	object.Visible = false
	for _, shade in shades do
		shade.Object[shade.Property] = shade.Shown
	end
end

return Show
