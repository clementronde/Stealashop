--!strict
-- NextZoneController (client ; L-721, Clément et Cantin, 10/12) : écrit le compte à rebours de la prochaine zone sur le mur
-- de fin de la zone 6 (NextZoneWall > SG_NextZone > Title et Countdown, posés par Clément, cherchés par leur nom dans
-- Workspace/Map). La date vient de NextZoneService (attribut NextZoneUnix du Workspace) ; l'heure, de workspace:GetServerTimeNow().
-- Mise à jour chaque seconde. Date par défaut = prochaine MAJ (11/12). Date 0 (clé -1) ou passée : Title « NEW ZONE » et Countdown « SOON » (Cantin, 10/12 :
-- « NEW ZONE SOON » pour l'instant). Avec une date, Title reprend le texte de Clément. Mur ou étiquette absent : rien,
-- sans erreur. Interrupteur : Features.NextZoneCountdown / NextZoneCountdownDev ; coupé, aucun texte n'est touché.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Features = require(Shared:WaitForChild("Config"):WaitForChild("Features")) :: any
local ProductIds = require(Shared:WaitForChild("Config"):WaitForChild("ProductIds")) :: any
local Settings = require(Shared:WaitForChild("Config"):WaitForChild("NextZone")) :: any
local Countdown = require(Shared:WaitForChild("NextZoneCountdown"))

local NextZoneController = {}
NextZoneController.Priority = 900

local titleLabel: TextLabel? = nil
local countdownLabel: TextLabel? = nil
local titleOriginal: string? = nil
local lastSearch = -math.huge
local warned = false

local function enabled(): boolean
	return Features.NextZoneCountdown == true or (Features.NextZoneCountdownDev == true and ProductIds.IsDev == true)
end

local function find(root: Instance, name: string): TextLabel?
	local found = root:FindFirstChild(name, true)
	if found ~= nil and found:IsA("TextLabel") then
		return found
	end
	return nil
end

-- Cherche le mur et ses deux étiquettes (relâche : le streaming peut les amener tard).
local function locate()
	if titleLabel ~= nil and titleLabel.Parent ~= nil and countdownLabel ~= nil and countdownLabel.Parent ~= nil then
		return
	end
	local now = os.clock()
	if now - lastSearch < Settings.SearchSeconds then
		return
	end
	lastSearch = now
	titleLabel, countdownLabel, titleOriginal = nil, nil, nil
	local map = Workspace:FindFirstChild("Map")
	local wall = if map ~= nil then map:FindFirstChild(Settings.WallName, true) else nil
	local gui = if wall ~= nil then wall:FindFirstChild(Settings.GuiName, true) else nil
	if gui == nil then
		return
	end
	local title = find(gui, Settings.TitleName)
	local count = find(gui, Settings.CountdownName)
	if title == nil or count == nil then
		if not warned then
			warned = true
			warn(`[NextZoneController] {Settings.GuiName} sans {Settings.TitleName} ou {Settings.CountdownName} : rien n'est écrit`)
		end
		return
	end
	titleLabel, countdownLabel, titleOriginal = title, count, title.Text
end

function NextZoneController.Tick()
	if not enabled() then
		return
	end
	locate()
	local title, count = titleLabel, countdownLabel
	if title == nil or count == nil then
		return
	end
	local unix = Workspace:GetAttribute(Settings.UnixAttribute)
	local result = Countdown.Compute(if type(unix) == "number" then unix else 0, Workspace:GetServerTimeNow(), Settings.DaySeconds)
	if result.soon then
		title.Text = Settings.SoonTitle
		count.Text = Settings.SoonCountdown
	else
		title.Text = titleOriginal or title.Text
		count.Text = result.countdown or count.Text
	end
end

function NextZoneController.Start()
	task.spawn(function()
		while true do
			local ok, err = pcall(NextZoneController.Tick)
			if not ok then
				warn(`[NextZoneController] {err}`)
				task.wait(10)
			end
			task.wait(1)
		end
	end)
end

return NextZoneController
