--!strict
-- ShopGlassExitController (client ; Cantin, 11/12, Features.ShopGlassExitThrough / …Dev, règle dans Shared/ShopGlassExit) :
-- la vitre revenue de la boutique d'un AUTRE joueur se traverse en sortant.
--
-- 10 fois par seconde, pour chaque boutique (tag PlayerPlot) qui n'est pas la mienne : si je suis dedans (Shared/ShopInside
-- et derrière le plan de la vitre de PlotDoor/Window), la porte intacte et pas de grille du verrou pour moi (boutique
-- verrouillée, ou moi interdit de la voler), les pièces de la porte qui bloquent perdent leur collision sur mon seul
-- client ; une fois sorti (ShopGlassExit.Latch), elles la retrouvent (et de dehors, je ne passe plus). Porte cassée :
-- rien n'est touché (le serveur l'a déjà rendue traversable et la remettra à la reconstruction). Ma boutique : rien ici
-- (PlotDoorController me laisse passer ma porte). Interrupteur relu à chaque tour : éteint, tout redevient solide.
-- Rien n'est envoyé au serveur ; chez les autres joueurs, la vitre reste solide.
-- L-823 (Features.ShopLockNoReentry / …Dev, ShopGlassExit.NoReentry) : le droit ne vaut que dans le sens de la sortie
-- (ShopGlassExit.LatchOut) ; une boutique verrouillée ou interdite le retire (verrou fini, le joueur resté devant ne rentre
-- pas) ; tant que j'ai le droit près de la vitre, la boutique est revue à chaque image (le retour vers la vitre se voit
-- avant que je la repasse). Coupé : Latch, 10 fois par seconde, comme avant.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopGlassExit = require(Shared:WaitForChild("ShopGlassExit"))
local ShopInside = require(Shared:WaitForChild("ShopInside"))

local PLOT_TAG = "PlayerPlot" -- contrat 2.1
local OWNER_ATTRIBUTE = "OwnerUserId" -- PlotService
local BOUNDS_NAME = "Bounds"
local DOOR_NAME = "PlotDoor"
local WINDOW_NAME = "Window"
local BROKEN_ATTRIBUTE = "Broken" -- posé par WindowService sur la vitrine (PlotDoor/Window)
local REFRESH = 0.1 -- V0 proposé (Cantin, 11/12) : 10 fois par seconde, comme la sortie du serveur

local player = Players.LocalPlayer

-- peak, close : L-823 (ShopGlassExit.LatchOut) ; close = droit acquis à moins de ExitMargin studs de la vitre.
type State = { latched: boolean, cut: { [BasePart]: boolean }, peak: number, close: boolean }

local ShopGlassExitController = {}

local states: { [Instance]: State } = {}

local function windowOf(plot: Instance): Instance?
	local door = plot:FindFirstChild(DOOR_NAME, true)
	local window = if door then door:FindFirstChild(WINDOW_NAME, true) else nil
	return window or plot:FindFirstChild(WINDOW_NAME, true)
end

local function boxOf(window: Instance): (CFrame?, Vector3?)
	if window:IsA("BasePart") then
		return window.CFrame, window.Size
	elseif window:IsA("Model") and window:FindFirstChildWhichIsA("BasePart", true) ~= nil then
		return window:GetBoundingBox()
	end
	return nil, nil
end

-- Remet solides les pièces que j'ai rendues traversables (sauf porte cassée : le serveur les a déjà coupées et les
-- remettra lui-même à la reconstruction).
local function restore(state: State, window: Instance?)
	local broken = window ~= nil and window:GetAttribute(BROKEN_ATTRIBUTE) == true
	for part in state.cut do
		if part.Parent ~= nil and not broken then
			part.CanCollide = true
		end
	end
	table.clear(state.cut)
end

local function cut(state: State, window: Instance)
	local function take(part: Instance)
		if part:IsA("BasePart") and part.CanCollide and not state.cut[part] then
			state.cut[part] = true
			part.CanCollide = false
		end
	end
	take(window)
	for _, descendant in window:GetDescendants() do
		take(descendant)
	end
end

local function stepPlot(plot: Instance, root: BasePart?, enabled: boolean, now: number)
	local state = states[plot]
	if state == nil then
		state = { latched = false, cut = {}, peak = 0, close = false }
		states[plot] = state
	end
	local window = windowOf(plot)
	local bounds = plot:FindFirstChild(BOUNDS_NAME, true)
	local mine = plot:GetAttribute(OWNER_ATTRIBUTE) == player.UserId
	local passable = false
	local noReentry = ShopGlassExit.NoReentry()
	state.close = false
	if enabled and not mine and root ~= nil and window ~= nil and bounds ~= nil and bounds:IsA("BasePart") then
		local cf, size = boxOf(window)
		if cf ~= nil and size ~= nil then
			local position = root.Position
			local outward = ShopGlassExit.Outward(cf, size, bounds.Position, position)
			local inside = ShopInside.Contains(plot, bounds, position)
			local near = ShopInside.Contains(plot, bounds, position, ShopGlassExit.NearMargin)
			if noReentry then
				state.latched, state.peak = ShopGlassExit.LatchOut(state.latched, state.peak, inside, near, outward)
				state.close = state.latched and outward > -ShopGlassExit.ExitMargin
			else
				state.latched = ShopGlassExit.Latch(state.latched, inside, near, outward)
			end
		else
			state.latched = false
		end
		local barred = ShopGlassExit.Locked(plot, now) or ShopGlassExit.Banned(player, plot, now)
		passable = state.latched and window:GetAttribute(BROKEN_ATTRIBUTE) ~= true and not barred
		if noReentry and barred then
			-- L-823 : grille tombée (verrou ou interdiction) : le droit est perdu ; dedans, le serveur me sort.
			state.latched = false
			state.close = false
		end
	else
		state.latched = false
	end
	if not state.latched then
		state.peak = 0
	end
	if passable and window ~= nil then
		cut(state, window)
	elseif next(state.cut) ~= nil then
		restore(state, window)
	end
end

-- closeOnly (L-823) : seulement les boutiques où j'ai le droit près de la vitre (state.close), à chaque image.
local function step(closeOnly: boolean?)
	local enabled = ShopGlassExit.On()
	local character = player.Character
	local found = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local root: BasePart? = if found and found:IsA("BasePart") then found else nil
	local now = Workspace:GetServerTimeNow()
	if closeOnly then
		for plot, state in states do
			if state.close and plot:IsDescendantOf(Workspace) then
				stepPlot(plot, root, enabled, now)
			end
		end
		return
	end
	for _, plot in CollectionService:GetTagged(PLOT_TAG) do
		if plot:IsDescendantOf(Workspace) then
			stepPlot(plot, root, enabled, now)
		end
	end
end

-- API (client), pour les tests dans Studio : boutiques où je peux traverser la vitre en ce moment (noms des parcelles).
function ShopGlassExitController.GetPassable(): { string }
	local names: { string } = {}
	for plot, state in states do
		if next(state.cut) ~= nil then
			table.insert(names, plot.Name)
		end
	end
	return names
end

function ShopGlassExitController.Start()
	CollectionService:GetInstanceRemovedSignal(PLOT_TAG):Connect(function(plot: Instance)
		local state = states[plot]
		if state then
			restore(state, windowOf(plot))
			states[plot] = nil
		end
	end)
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed < REFRESH then
			if ShopGlassExit.NoReentry() then
				step(true) -- L-823 : près de la vitre avec le droit, à chaque image
			end
			return
		end
		elapsed = 0
		step()
	end)
end

return ShopGlassExitController
