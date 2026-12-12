--!strict
-- TreadmillGoalController (client ; L-770 partie 3 a, UI-013, Clément, validé par Cantin le 12/12 : « sur le tapis, la vitesse
-- à atteindre pour la zone suivante »). Interrupteur Features.TreadmillGoalBoard / TreadmillGoalBoardDev.
--
-- Copie le billboard modèle BB_TreadmillGoal de Clément (ReplicatedStorage/Assets/UI) sous PlayerGui, posé sur le Board du
-- panneau UpgradeSign du tapis de la boutique du joueur local (UpgradeController.GetTreadmillBoard), juste au-dessus ; le
-- bouton « ×N SPEED » de TreadmillTierButtonController est dessous. Taille et visuel : ceux du modèle, rien n'est changé.
-- Modèle absent : rien n'apparaît, un seul warn, pas de repli.
--
-- Noms écrits (anglais, aucune valeur dans l'UI de Clément) :
--   Title          « NEXT ZONE » ; toutes les zones ouvertes : « ALL ZONES OPEN »
--   Panel.Goal     « 3K SPEED » (Format.short de Zones[n].SpeedRequired, table 2 de Config/Economy comprise : Config/Zones
--                  la remplace déjà) ; toutes ouvertes : « NEW ZONE »
--   Panel.Progress.Fill.Size  X = ShownSpeed / SpeedRequired, entre 0 et 1 ; Panel.Progress caché si tout est ouvert
--   Panel.Hint     toutes ouvertes seulement : compte à rebours de Workspace.NextZoneUnix (NextZoneCountdown) ou « SOON »
--   BandNext / BandOpen (variante A, facultatifs) : un seul visible
-- Zone suivante = première zone dont SpeedRequired dépasse l'attribut ShownSpeed du joueur (StatsService).
--
-- API :
--   TreadmillGoalController.Goal(speeds, shown) -> { open: boolean, speed: number?, ratio: number }
--       speeds = SpeedRequired de chaque zone dans l'ordre ; open = aucune zone au-dessus de `shown`.
--   TreadmillGoalController.Refresh()   un passage de mise à jour (bancs)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Features = require(Config:WaitForChild("Features")) :: any
local ProductIds = require(Config:WaitForChild("ProductIds")) :: any
local Zones = require(Config:WaitForChild("Zones")) :: any
local NextZone = require(Config:WaitForChild("NextZone")) :: any
local Format = require(Shared:WaitForChild("Format")) :: any
local Countdown = require(Shared:WaitForChild("NextZoneCountdown")) :: any
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find")) :: any

local ASSET_NAME = "BB_TreadmillGoal"
local SHOWN_SPEED = "ShownSpeed"
local GAP = 0.3 -- studs entre le haut du Board et le bas du billboard
local MAX_DISTANCE = 80
local REFRESH = 0.25
local TEXT = { Next = "NEXT ZONE", AllOpen = "ALL ZONES OPEN", NewZone = "NEW ZONE", Speed = "%s SPEED", Soon = "SOON" }

local TreadmillGoalController = {}

local localPlayer = Players.LocalPlayer
local gui: BillboardGui? = nil
local upgradeApi: any = nil
local warnedMissing = false

local function switchOn(): boolean
	return Features.TreadmillGoalBoard == true or (Features.TreadmillGoalBoardDev == true and ProductIds.IsDev == true)
end

function TreadmillGoalController.Goal(speeds: { number }, shown: number): { open: boolean, speed: number?, ratio: number }
	for _, required in speeds do
		if required > shown then
			return { open = false, speed = required, ratio = math.clamp(shown / required, 0, 1) }
		end
	end
	return { open = true, speed = nil, ratio = 1 }
end

local function zoneSpeeds(): { number }
	local list = {}
	for _, zone in Zones do
		table.insert(list, zone.SpeedRequired)
	end
	return list
end

local function sibling(name: string, field: string): any
	local module = script.Parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" and type((result :: any)[field]) == "function" then result else nil
end

local function board(): BasePart?
	upgradeApi = upgradeApi or sibling("UpgradeController", "GetTreadmillBoard")
	if upgradeApi == nil then
		return nil
	end
	local ok, found = pcall(upgradeApi.GetTreadmillBoard)
	local candidate: any = if ok then found else nil
	if typeof(candidate) == "Instance" and (candidate :: Instance):IsA("BasePart") then
		return candidate :: BasePart
	end
	return nil
end

local function ensureGui(): BillboardGui?
	local current = gui
	if current and current.Parent then
		return current
	end
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local asset = if assets then assets:FindFirstChild(ASSET_NAME, true) else nil
	if playerGui == nil or asset == nil or not asset:IsA("BillboardGui") then
		if playerGui and not warnedMissing then
			warnedMissing = true
			warn(`[TreadmillGoal] {ASSET_NAME} absent de ReplicatedStorage/Assets/UI : rien n'est affiché`)
		end
		return nil
	end
	local made = (asset :: BillboardGui):Clone()
	for _, descendant in made:GetDescendants() do
		if descendant:IsA("LuaSourceContainer") then
			descendant:Destroy() -- jamais de script dans l'UI ; par sûreté sur la copie
		end
	end
	made.ResetOnSpawn = false
	made.AlwaysOnTop = true
	made.MaxDistance = MAX_DISTANCE
	made.SizeOffset = Vector2.new(0, 0.5) -- le bas du billboard au point : au-dessus du panneau
	made.Enabled = false
	made.Parent = playerGui
	gui = made
	return made
end

local function setText(root: Instance, path: string, text: string)
	local label = Find.path(root, path)
	if label and label:IsA("TextLabel") and label.Text ~= text then
		label.Text = text
	end
end

local function setVisible(root: Instance, path: string, visible: boolean)
	local item = Find.path(root, path)
	if item and item:IsA("GuiObject") and item.Visible ~= visible then
		item.Visible = visible
	end
end

local function hide()
	local current = gui
	if current and current.Enabled then
		current.Enabled = false
	end
end

local function refresh()
	if not switchOn() then
		hide()
		return
	end
	local adornee = board()
	if adornee == nil then
		hide()
		return
	end
	local current = ensureGui()
	if current == nil then
		return
	end
	local shown = localPlayer:GetAttribute(SHOWN_SPEED)
	local goal = TreadmillGoalController.Goal(zoneSpeeds(), if type(shown) == "number" and shown == shown then shown else 0)
	setText(current, "Title", if goal.open then TEXT.AllOpen else TEXT.Next)
	setVisible(current, "BandNext", not goal.open)
	setVisible(current, "BandOpen", goal.open)
	setVisible(current, "Panel.Progress", not goal.open)
	setVisible(current, "Panel.Hint", goal.open)
	if goal.open then
		setText(current, "Panel.Goal", TEXT.NewZone)
		local unix = Workspace:GetAttribute(NextZone.UnixAttribute)
		local result = Countdown.Compute(if type(unix) == "number" then unix else 0, Workspace:GetServerTimeNow(), NextZone.DaySeconds)
		setText(current, "Panel.Hint", if result.soon then TEXT.Soon else (result.countdown or TEXT.Soon))
	else
		setText(current, "Panel.Goal", string.format(TEXT.Speed, Format.short(goal.speed :: number)))
		local fill = Find.path(current, "Panel.Progress.Fill")
		if fill and fill:IsA("GuiObject") then
			local size = UDim2.new(goal.ratio, 0, fill.Size.Y.Scale, fill.Size.Y.Offset)
			if fill.Size ~= size then
				fill.Size = size
			end
		end
	end
	local halfY = (math.abs(adornee.CFrame.RightVector.Y) * adornee.Size.X + math.abs(adornee.CFrame.UpVector.Y) * adornee.Size.Y + math.abs(adornee.CFrame.LookVector.Y) * adornee.Size.Z) / 2
	local offset = Vector3.new(0, halfY + GAP, 0)
	if current.Adornee ~= adornee then
		current.Adornee = adornee
	end
	if current.StudsOffsetWorldSpace ~= offset then
		current.StudsOffsetWorldSpace = offset
	end
	if not current.Enabled then
		current.Enabled = true
	end
end

-- Un passage de mise à jour (bancs).
TreadmillGoalController.Refresh = refresh

function TreadmillGoalController.Start()
	task.spawn(function()
		while true do
			local ok, err = pcall(refresh :: any)
			if not ok then
				warn(`[TreadmillGoal] {err}`)
				task.wait(5)
			end
			task.wait(REFRESH)
		end
	end)
end

return TreadmillGoalController
