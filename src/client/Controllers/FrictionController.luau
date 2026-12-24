--!strict
-- FrictionController (L-1048, 24/12 ; client) : dit au serveur (remote Friction) ce que seul le client voit, pour les mesures de
-- server/Services/Telemetry/Friction. Aucune UI touchée, aucun état de jeu, aucun texte du joueur, aucun travail par image.
--   Menu            menu de Roblox ouvert (Échap, ou son bouton) ;
--   Open            une fenêtre de Config/Telemetry.Friction.Screens s'allume ;
--   Screen_<nom>    la même, éteinte en moins de ScreenMin s ; valeur = secondes ;
--   Fps             images par seconde (Stats.FrameTime relevé toutes les FpsSample s, chargement exclu) : moyenne après FpsFirst s,
--                   puis toutes les FpsEvery s.
-- Features.FrictionMeasures (ou …Dev) lu au démarrage. Coupé, ou Config/Telemetry.Enabled à false : rien n'est branché.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Stats = game:GetService("Stats")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local Telemetry = require(Shared:WaitForChild("Config"):WaitForChild("Telemetry"))

local SETTINGS = Telemetry.Friction
local LOADING_SCREEN = "UI_Loading"

local net: any = nil

local FrictionController = {}

local function fire(kind: string, value: number?)
	pcall(function()
		net.Client.Friction:Fire(kind, value)
	end)
end

local function watchScreen(gui: Instance)
	local name = SETTINGS.Screens[gui.Name]
	if name == nil or not gui:IsA("ScreenGui") then
		return
	end
	local screen = gui :: ScreenGui
	local openedAt: number? = nil
	screen:GetPropertyChangedSignal("Enabled"):Connect(function()
		if screen.Enabled then
			openedAt = os.clock()
			fire("Open")
			return
		end
		local seconds = os.clock() - (openedAt or -math.huge)
		openedAt = nil
		if seconds < SETTINGS.ScreenMin then
			fire(`Screen_{name}`, seconds)
		end
	end)
end

local function sampleFps(playerGui: Instance)
	local total, count = 0, 0
	local due = os.clock() + SETTINGS.FpsFirst
	while true do
		task.wait(SETTINGS.FpsSample)
		local now = os.clock()
		if playerGui:FindFirstChild(LOADING_SCREEN) then
			due = now + SETTINGS.FpsFirst
			continue
		end
		local ok, frame = pcall(function(): number
			return (Stats :: any).FrameTime
		end)
		if ok and type(frame) == "number" and frame > 0 then
			total += frame
			count += 1
		end
		if now >= due and count > 0 then
			fire("Fps", math.min(count / total, 1000))
			total, count = 0, 0
			due = now + SETTINGS.FpsEvery
		end
	end
end

function FrictionController.Start()
	if not LiveFeatures.On("FrictionMeasures") or Telemetry.Enabled ~= true then
		return
	end
	net = require(Shared:WaitForChild("Net"):WaitForChild("Net") :: ModuleScript) :: any -- peut attendre les remotes du serveur
	GuiService.MenuOpened:Connect(function()
		fire("Menu")
	end)
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(watchScreen)
	for _, child in playerGui:GetChildren() do
		watchScreen(child)
	end
	sampleFps(playerGui)
end

return FrictionController
