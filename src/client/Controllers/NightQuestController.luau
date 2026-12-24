--!strict
-- NightQuestController (client ; L-1043, L-1024 point 1 ; Features.NightQuests / …Dev, lu au démarrage) : montre les quêtes de nuit et
-- les alarmes en panne avec les écrans et les modèles de Clément. Noms, textes et paliers : Config/NightQuests. Le serveur décide
-- tout (NightQuestService) ; l'état vient d'attributs répliqués, rien n'est envoyé. Tout élément est facultatif et sert dès qu'il est
-- posé ; le code ne construit aucun écran et n'écrit que ce qui suit.
--   - UI_NightQuests : allumé la nuit seulement, si les nuits comptent sur ce serveur et hors du tuto (UI/HudMask). Timer (temps avant
--     l'aube), Status (la panne de ce soir), WonLabel (nuits gagnées) ; Tier_01 à Tier_05 : NeedLabel, RewardLabel, Unlocked visible
--     quand le palier est gagné, Soon visible tant que sa récompense n'est pas livrée.
--   - Boutique en panne (attribut AlarmBroken), pour tous les joueurs : une copie de chaque modèle de Decor sur ses Attachments, sans
--     collision (Animations/Repair en boucle s'il y en a une) ; BB_LockBroken sur le bouton au sol du verrou, sinon sur celui de la
--     porte, sinon sur sa vitre, Label = temps avant l'aube. Copies locales, retirées à la fin de la panne.
--
-- API (client ; bancs) :
--   NightQuestController.Refresh()     un passage : écran, puis boutiques

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local NightQuests = require(Config:WaitForChild("NightQuests"))
local Night = require(Config:WaitForChild("Night"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local HudMask = require(script.Parent:WaitForChild("UI"):WaitForChild("HudMask"))

local PLOT_TAG = "PlayerPlot"
local OWNER_ATTRIBUTE = "OwnerUserId" -- PlotService
local PHASE_ATTRIBUTE = "NightPhase" -- NightCycleService
local DAWN_ATTRIBUTE = "NightPhaseEndsAt"
local TUTORIAL_STEP_ATTRIBUTE = "TutorialStep" -- TutorialService
local PANEL_PLACES = { "LockButton", "PlotDoor.ShutterButton", "PlotDoor.Window" }
local REFRESH = 0.5 -- s entre deux passages
local SCAN = 3 -- s entre deux recherches de ce qui manque sur une boutique en panne (streaming)

-- Copies posées sur une boutique en panne : par point d'accroche, et le panneau (clé Config.Panel).
type Shown = { ScannedAt: number, Copies: { [string]: Instance } }

local TEXTS = NightQuests.Texts

local NightQuestController = {}

local shops: { [Instance]: Shown } = {}

local function setText(root: Instance, path: string, text: string)
	local label = Find.path(root, path)
	if label and label:IsA("TextLabel") and label.Text ~= text then
		label.Text = text
	end
end

local function setVisible(root: Instance, name: string, on: boolean)
	local object = Find.path(root, name)
	if object and object:IsA("GuiObject") then
		object.Visible = on
	end
end

local function clock(): string
	local dawnAt = Workspace:GetAttribute(DAWN_ATTRIBUTE)
	local left = if type(dawnAt) == "number" then math.max(0, math.ceil(dawnAt - Workspace:GetServerTimeNow())) else 0
	return string.format("%d:%02d", left // 60, left % 60)
end

-- Écran ---------------------------------------------------------------------------------------------------------------------

local function statusText(player: Player): string
	local mine = player:GetAttribute(NightQuests.StateAttribute)
	if mine == "Lost" then
		return TEXTS.Lost
	elseif mine ~= nil then
		return TEXTS.Holding
	end
	local names: { string } = {}
	for _, plot in CollectionService:GetTagged(PLOT_TAG) do
		local ownerId = plot:GetAttribute(OWNER_ATTRIBUTE)
		local owner = if plot:GetAttribute(NightQuests.PlotAttribute) == true and type(ownerId) == "number"
			then Players:GetPlayerByUserId(ownerId)
			else nil
		if owner then
			table.insert(names, owner.DisplayName)
		end
	end
	return if #names > 0 then string.format(TEXTS.Broken, table.concat(names, ", ")) else TEXTS.None
end

local function refreshScreen()
	local player = Players.LocalPlayer
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	local gui = if playerGui then playerGui:FindFirstChild(NightQuests.Screen) else nil
	if gui == nil or not gui:IsA("ScreenGui") then
		return
	end
	local step = player:GetAttribute(TUTORIAL_STEP_ATTRIBUTE)
	local on = Workspace:GetAttribute(NightQuests.ServerAttribute) == true
		and Workspace:GetAttribute(PHASE_ATTRIBUTE) == "Night"
		and not (type(step) == "number" and step > 0)
	if on then
		local won = NightQuests.Won(player:GetAttribute(NightQuests.WonAttribute))
		setText(gui, "Timer", string.format(Night.NightCountdownText, clock()))
		setText(gui, "Status", statusText(player))
		setText(gui, "WonLabel", string.format(TEXTS.Won, won))
		for index, tier in NightQuests.Tiers do
			local row = Find.path(gui, string.format(NightQuests.TierFormat, index))
			if row then
				setText(row, "NeedLabel", string.format(if tier.Nights == 1 then TEXTS.Need else TEXTS.NeedMany, tier.Nights))
				setText(row, "RewardLabel", tier.Name)
				setVisible(row, "Unlocked", won >= tier.Nights)
				setVisible(row, "Soon", not tier.Live)
			end
		end
	end
	HudMask.SetShown(gui, on)
end

-- Boutiques en panne -----------------------------------------------------------------------------------------------------------

local function asset(name: string): Instance?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	return if assets then assets:FindFirstChild(name, true) else nil
end

local function copyOf(source: Instance): Instance
	local copy = source:Clone()
	for _, descendant in copy:GetDescendants() do
		if descendant:IsA("BaseScript") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
		end
	end
	return copy
end

local function playRepair(model: Instance)
	local animation = Find.path(model, `Animations.{NightQuests.WorkerAnimation}`)
	local animator = model:FindFirstChildWhichIsA("Animator", true)
	if animation and animation:IsA("Animation") and animator then
		local ok, track = pcall(function(): AnimationTrack
			return animator:LoadAnimation(animation)
		end)
		if ok then
			track.Looped = true
			track:Play()
		end
	end
end

local function placeModel(source: Instance, point: Attachment): Instance?
	if not source:IsA("PVInstance") then
		return nil
	end
	local copy = copyOf(source) :: PVInstance
	local base = if copy:IsA("Model") then copy.PrimaryPart else copy :: BasePart
	if base then
		base.Anchored = true
	end
	copy:PivotTo(point.WorldCFrame)
	copy.Parent = Workspace
	playRepair(copy)
	return copy
end

local function placePanel(source: Instance, plot: Instance): Instance?
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not source:IsA("BillboardGui") or playerGui == nil then
		return nil
	end
	for _, path in PANEL_PLACES do
		local place = Find.path(plot, path)
		local part = if place == nil or place:IsA("BasePart") then place else place:FindFirstChildWhichIsA("BasePart", true)
		if part then
			local copy = copyOf(source) :: BillboardGui
			copy.Adornee = part :: BasePart
			copy.Enabled = true
			copy.Parent = playerGui
			return copy
		end
	end
	return nil
end

-- Pose ce qui manque sur `plot` : un modèle, un point ou la boutique elle-même peuvent arriver après (streaming).
local function scan(plot: Instance, copies: { [string]: Instance })
	for _, decor in NightQuests.Decor do
		local source = asset(decor.Asset)
		for index = 1, if source then decor.Max else 0 do
			local name = string.format(decor.Point, index)
			local point = if not copies[name] then Find.path(plot, name) else nil
			if point and point:IsA("Attachment") then
				copies[name] = placeModel(source :: Instance, point) :: any
			end
		end
	end
	local panel = asset(NightQuests.Panel)
	if panel and not copies[NightQuests.Panel] then
		copies[NightQuests.Panel] = placePanel(panel, plot) :: any
	end
end

local function clear(plot: Instance)
	local shown = shops[plot]
	if shown then
		shops[plot] = nil
		for _, copy in shown.Copies do
			copy:Destroy()
		end
	end
end

local function refreshShops()
	local broken: { [Instance]: boolean } = {}
	for _, plot in CollectionService:GetTagged(PLOT_TAG) do
		if plot:GetAttribute(NightQuests.PlotAttribute) == true then
			broken[plot] = true
			local shown: Shown = shops[plot] or { ScannedAt = -math.huge, Copies = {} } :: Shown
			shops[plot] = shown
			if os.clock() - shown.ScannedAt >= SCAN then
				shown.ScannedAt = os.clock()
				scan(plot, shown.Copies)
			end
			local panel: Instance? = shown.Copies[NightQuests.Panel]
			if panel then
				setText(panel, "Label", clock())
			end
		end
	end
	for plot in table.clone(shops) do
		if not broken[plot] then
			clear(plot)
		end
	end
end

function NightQuestController.Refresh()
	refreshScreen()
	refreshShops()
end

function NightQuestController.Start()
	if not LiveFeatures.On("NightQuests") then
		return
	end
	while true do
		local ok, err = pcall(NightQuestController.Refresh :: any) -- :: any : l'ancien solveur croit que pcall ne renvoie qu'une valeur
		if not ok then
			warn(`[NightQuestController] {err}`)
		end
		task.wait(REFRESH)
	end
end

return NightQuestController
