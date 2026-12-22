--!strict
-- HillController (client ; Cantin 21/12 ; Features.HillEvent / HillEventDev, lu au démarrage) : remplit l'écran facultatif de
-- Clément, PlayerGui/UI_Hill, pendant l'événement « Roi de la colline ». Le serveur décide tout (HillService) ; l'état vient
-- des attributs répliqués de Config/Hill, rien n'est envoyé. La bannière et la pastille de l'événement restent celles des
-- événements live (EventBannerController, EventPillsController), les messages passent par Notify.
--   - Timer : temps restant ; Status : qui tient la colline, ou contesté ;
--   - une copie de List.Template par joueur qui a marqué, le plus long temps en haut : Rank, PlayerName, Score, Avatar ;
--     Crown montré sur celui qui marque en ce moment, You sur la ligne du joueur local.
--   - Écran allumé pendant l'événement seulement (UI/HudMask : un film d'ouverture le masque comme le reste du HUD).
-- Sans l'écran : rien, aucun repli. Le code n'écrit que Enabled, les textes ci-dessus, les copies, leur LayoutOrder et la
-- visibilité de Crown et You.
--
-- API (client ; banc) :
--   HillController.Ranking() -> { Player }    joueurs qui ont marqué, dans l'ordre de l'écran

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Hill = require(Shared:WaitForChild("Config"):WaitForChild("Hill"))
local LiveEvents = require(Shared:WaitForChild("Config"):WaitForChild("LiveEvents"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local HudMask = require(script.Parent:WaitForChild("UI"):WaitForChild("HudMask"))

local REFRESH = 0.5 -- s entre deux passages

local HillController = {}

local screen: ScreenGui? = nil
local shown: boolean? = nil -- nil : écran neuf, état pas encore écrit
local rows: { [Player]: GuiObject } = {}

local function setText(root: Instance, name: string, text: string)
	local label = Find.path(root, name)
	if label ~= nil and label:IsA("TextLabel") then
		label.Text = text
	end
end

local function setVisible(root: Instance, name: string, on: boolean)
	local object = Find.path(root, name)
	if object ~= nil and object:IsA("GuiObject") then
		object.Visible = on
	end
end

local function clearRows()
	for player, row in rows do
		row:Destroy()
		rows[player] = nil
	end
end

local function scoreOf(player: Player): number
	local value = player:GetAttribute(Hill.ScoreAttribute)
	return if type(value) == "number" then value else 0
end

function HillController.Ranking(): { Player }
	local list: { Player } = {}
	for _, player in Players:GetPlayers() do
		if scoreOf(player) > 0 then
			table.insert(list, player)
		end
	end
	table.sort(list, function(a: Player, b: Player): boolean
		local sa, sb = scoreOf(a), scoreOf(b)
		return if sa ~= sb then sa > sb else a.UserId < b.UserId
	end)
	return list
end

local function setAvatar(row: Instance, userId: number)
	local image = Find.path(row, "Avatar")
	if image == nil or not image:IsA("ImageLabel") then
		return
	end
	task.spawn(function()
		local ok, url = pcall(function(): string
			return (Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150))
		end)
		if ok and type(url) == "string" and url ~= "" then
			image.Image = url
		end
	end)
end

local function rowOf(template: GuiObject, player: Player): GuiObject
	local known = rows[player]
	if known then
		return known
	end
	local copy = template:Clone()
	copy.Name = `Hill_{player.UserId}`
	setText(copy, "PlayerName", player.DisplayName)
	setVisible(copy, "You", player == Players.LocalPlayer)
	setAvatar(copy, player.UserId)
	copy.Visible = true
	copy.Parent = template.Parent
	rows[player] = copy
	return copy
end

local function paint(gui: ScreenGui)
	local endsAt = Workspace:GetAttribute(LiveEvents.EndsAtAttribute)
	setText(gui, "Timer", LiveEvents.FormatTimer(if type(endsAt) == "number" then endsAt - Workspace:GetServerTimeNow() else 0))
	local kingId = Workspace:GetAttribute(Hill.KingAttribute)
	local king: Player? = nil
	local kingName: string? = nil
	local present: { [Player]: boolean } = {}
	for _, player in Players:GetPlayers() do
		present[player] = true
		if player.UserId == kingId then
			king = player
			kingName = player.DisplayName
		end
	end
	local state = Workspace:GetAttribute(Hill.StateAttribute)
	local status = if type(state) == "string" then Hill.StatusTexts[state] else nil
	if state == "Held" and status then
		status = if kingName then string.format(status, kingName) else nil -- celui qui marque vient de partir
	end
	setText(gui, "Status", status or "")
	for player, row in rows do
		if not present[player] then
			row:Destroy()
			rows[player] = nil
		end
	end
	local template = Find.path(gui, "List.Template")
	if template == nil or not template:IsA("GuiObject") then
		return
	end
	for rank, player in HillController.Ranking() do
		local row = rowOf(template, player)
		row.LayoutOrder = rank
		setText(row, "Rank", tostring(rank))
		setText(row, "Score", string.format(Hill.ScoreText, scoreOf(player)))
		setVisible(row, "Crown", player == king)
	end
end

local function refresh()
	-- HillState n'existe que pendant une manche.
	local running = Workspace:GetAttribute(Hill.StateAttribute) ~= nil
	local gui = screen
	if gui == nil then
		return
	end
	if running then
		paint(gui)
	elseif shown then
		clearRows()
	end
	if running ~= shown then
		shown = running
		HudMask.SetShown(gui, running)
	end
end

-- Branche l'écran `gui` (premier, ou copie neuve : ResetOnSpawn) : modèle caché, lignes refaites.
local function bind(gui: Instance)
	if gui.Name ~= Hill.Screen or not gui:IsA("ScreenGui") or gui == screen then
		return
	end
	clearRows()
	screen = gui
	shown = nil
	setVisible(gui, "List.Template", false)
	refresh()
end

function HillController.Start()
	if not LiveFeatures.On("HillEvent") then
		return
	end
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(bind)
	local present = playerGui:FindFirstChild(Hill.Screen)
	if present ~= nil then
		bind(present)
	end
	while true do
		local ok, err = pcall(refresh :: any) -- :: any : l'ancien solveur croit que pcall ne renvoie qu'une valeur
		if not ok then
			warn(`[HillController] {err}`)
		end
		task.wait(REFRESH)
	end
end

return HillController
