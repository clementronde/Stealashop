--!strict
-- GearController (client ; Cantin 21/12, Features.Gear / GearDev ; Config/Gear). Coupé : Start ne fait rien.
-- Panneau gris V0 fait par le code, en attendant un écran de Clément : un bouton « GEAR » et une ligne par équipement
-- (prix, prêt, ou secondes de recharge). Une ligne : BuyGear s'il n'est pas possédé ; sinon met l'outil en main ou le range
-- (Hand), ou s'en sert tout de suite (effet sur soi). Outil en main : toucher l'écran envoie UseGear (Tool.Activated).
-- Le client n'envoie qu'un Id et n'affiche que les attributs posés par GearService ; le serveur revérifie tout.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Format = require(Shared:WaitForChild("Format")) :: any
local Gear = require(Shared:WaitForChild("Config"):WaitForChild("Gear")) :: any
local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any

local REFRESH = 0.25 -- s
local ROW_HEIGHT = 44 -- px : taille minimale d'un bouton au doigt
local GREY = Color3.fromRGB(60, 60, 60)
local READY = Color3.fromRGB(70, 110, 70)

local GearController = {}

local player = Players.LocalPlayer

local function toolIn(container: Instance?, id: string): Tool?
	if container ~= nil then
		for _, child in container:GetChildren() do
			if child:IsA("Tool") and child:GetAttribute(Gear.ToolAttribute) == id then
				return child :: Tool
			end
		end
	end
	return nil
end

local function owns(id: string): boolean
	local list = player:GetAttribute(Gear.OwnedAttribute)
	return type(list) == "string" and table.find(string.split(list, ","), id) ~= nil
end

local function waitOf(id: string): number
	local ready = player:GetAttribute(string.format(Gear.ReadyAttribute, id))
	return if type(ready) == "number" then math.max(ready - Workspace:GetServerTimeNow(), 0) else 0
end

local function press(gear: any)
	if not owns(gear.Id) then
		Net.Client.BuyGear:Fire(gear.Id)
	elseif not gear.Hand then
		Net.Client.UseGear:Fire(gear.Id)
	else
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid == nil then
			return
		elseif toolIn(character, gear.Id) ~= nil then
			humanoid:UnequipTools()
		else
			local tool = toolIn(player:FindFirstChildOfClass("Backpack"), gear.Id)
			if tool ~= nil then
				humanoid:EquipTool(tool)
			end
		end
	end
end

local function button(text: string, size: UDim2, parent: Instance): TextButton
	local made = Instance.new("TextButton")
	made.Size = size
	made.BackgroundColor3 = GREY
	made.TextColor3 = Color3.new(1, 1, 1)
	made.TextScaled = true
	made.Font = Enum.Font.GothamBold
	made.Text = text
	made.Parent = parent
	return made
end

-- Outil en main : chaque appui sur l'écran le sert (branché une seule fois par outil).
local wired: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local function watchCharacter(character: Model)
	local function onChild(child: Instance)
		local id = if child:IsA("Tool") then child:GetAttribute(Gear.ToolAttribute) else nil
		if type(id) == "string" and not wired[child] then
			wired[child] = true;
			(child :: Tool).Activated:Connect(function()
				Net.Client.UseGear:Fire(id)
			end)
		end
	end
	character.ChildAdded:Connect(onChild)
	for _, child in character:GetChildren() do
		onChild(child)
	end
end

function GearController.Start()
	if not Gear.On() then
		return
	end
	local screen = Instance.new("ScreenGui")
	screen.Name = "GearV0"
	screen.ResetOnSpawn = false
	local toggle = button("GEAR", UDim2.fromOffset(88, ROW_HEIGHT), screen)
	toggle.AnchorPoint = Vector2.new(1, 0.5)
	toggle.Position = UDim2.fromScale(0.99, 0.3)
	local list = Instance.new("Frame")
	list.AnchorPoint = Vector2.new(1, 0)
	list.Position = UDim2.new(0.99, 0, 0.3, ROW_HEIGHT / 2 + 4)
	list.Size = UDim2.fromOffset(200, 0)
	list.AutomaticSize = Enum.AutomaticSize.Y
	list.BackgroundTransparency = 1
	list.Visible = false
	list.Parent = screen
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
	local rows: { [string]: TextButton } = {}
	for index, gear in Gear.List do
		local row = button(gear.DisplayName, UDim2.new(1, 0, 0, ROW_HEIGHT), list)
		row.LayoutOrder = index
		row.Activated:Connect(function()
			press(gear)
		end)
		rows[gear.Id] = row
	end
	toggle.Activated:Connect(function()
		list.Visible = not list.Visible
	end)
	screen.Parent = player:WaitForChild("PlayerGui")

	if player.Character then
		watchCharacter(player.Character)
	end
	player.CharacterAdded:Connect(watchCharacter)

	while true do
		-- Rien pendant le tuto (TutorialService : TutorialStep > 0), ni avant le chargement du profil.
		local step = player:GetAttribute("TutorialStep")
		screen.Enabled = player:GetAttribute(Gear.OwnedAttribute) ~= nil and not (type(step) == "number" and step > 0)
		if screen.Enabled and list.Visible then
			for _, gear in Gear.List do
				local row = rows[gear.Id]
				local owned, left = owns(gear.Id), waitOf(gear.Id)
				local state = if not owned
					then Format.money(gear.Price)
					elseif left > 0 then `{math.ceil(left)}s`
					elseif gear.Hand and toolIn(player.Character, gear.Id) ~= nil then "In hand"
					else "Ready"
				row.Text = `{gear.DisplayName} - {state}`
				row.BackgroundColor3 = if owned and left <= 0 then READY else GREY
			end
		end
		task.wait(REFRESH)
	end
end

return GearController
