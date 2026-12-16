--!strict
-- NpcGlassController (client ; Cantin et Clément, 14/12 ; Features.NpcWindowRegen / …Dev, règles dans Shared/NpcWindowRegen,
-- réglages Config/Shatter.NpcRegen) : la vitrine des magasins PNJ « comme les boutiques des joueurs ».
--
--   - Décompte : tant qu'un magasin (tag NPCStore) porte l'attribut WindowRegenAt (heure serveur, posé à la casse par
--     StoreHeistService, retiré quand la vitrine est refaite) et que sa vitrine est cassée, une copie de BB_WindowHP de
--     Clément (ReplicatedStorage/Assets/UI, contrat 2.2) est posée sur son HealthBarPoint (sinon sur la vitrine) : `Label`
--     écrit les secondes restantes (« 7s »), `Fill` se remplit de 0 à sa largeur d'origine pendant le décompte (la vitre
--     revient). Visible à NpcRegen.ShowDistance studs. Sans BB_WindowHP : un texte V0 gris. Rien n'est écrit dans le
--     modèle de Clément.
--   - Sortie à travers la vitrine entière : 10 fois par seconde, pour chaque magasin, si je suis dans le magasin (Bounds
--     agrandi de NpcRegen.InsideMargin) et derrière le plan de sa vitrine, ses pièces perdent leur collision sur mon seul
--     client ; je garde ce droit tant que je sors (NpcWindowRegen.Pass = ShopGlassExit.LatchOut : perdu si je reviens vers
--     elle ou à ExitMargin studs devant) ; ensuite elle redevient solide pour moi. De dehors : elle reste solide, personne
--     n'entre sans la casser. Tant que j'ai le droit près de la vitrine, le magasin est revu à chaque image. Vitrine cassée :
--     rien n'est touché (WindowService l'a déjà rendue traversable). Rien n'est envoyé au serveur ; chez les autres, la
--     vitrine reste solide. Les vigiles la traversent côté serveur (Guard/ShutterPass).
--   - Vitrine refaite invisible dedans (Cantin, 16/12 ; Features.WindowRegenHiddenInside / …Dev) : tant que j'ai le droit de
--     la traverser (donc dans le magasin, ou en train d'en sortir), ses pièces (parts, decals, textures) sont rendues
--     transparentes sur mon seul client, pour que je ne croie pas être enfermé ; dès que le droit tombe (je suis sorti),
--     leur transparence d'origine revient. Coupé : rien n'est touché.
-- Interrupteur relu à chaque tour : coupé, tout ce qui a été posé ici est retiré ou rendu solide, exactement comme avant.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Contract = Shared:WaitForChild("Contract")
local Find = require(Contract:WaitForChild("Find"))
local UI = require(Contract:WaitForChild("UI"))
-- F-048 : repli signalé en DEV (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()
local ConfigFolder = Shared:WaitForChild("Config")
local Shatter = require(ConfigFolder:WaitForChild("Shatter"))
local Features = require(ConfigFolder:WaitForChild("Features")) :: any
local NpcWindowRegen = require(Shared:WaitForChild("NpcWindowRegen"))

local STORE_TAG = "NPCStore" -- contrat 2.1
local WINDOW_NAME = "Window" -- contrat 10.4
local BOUNDS_NAME = "Bounds"
local HEALTH_BAR_POINT = "HealthBarPoint" -- L-588 : point de la barre, facultatif
local BROKEN_ATTRIBUTE = "Broken" -- WindowService
local REGEN_AT_ATTRIBUTE = "WindowRegenAt" -- StoreHeistService.Regen.Attribute
local BILLBOARD_NAME = "BB_WindowHP" -- contrat 2.2
local REFRESH = 0.1 -- V0 : 10 fois par seconde, comme ShopGlassExitController

local Settings = Shatter.NpcRegen

-- Config/ProductIds chargé s'il est là (comme Shared/NpcWindowRegen) ; sans lui : PROD.
local isDev = (function(): boolean
	local module = ConfigFolder:FindFirstChild("ProductIds")
	if module == nil then
		return false
	end
	local ok, result = pcall(require, module :: any)
	return ok and type(result) == "table" and (result :: any).IsDev == true
end)()

local function hiddenInsideOn(): boolean
	return Features.WindowRegenHiddenInside == true or (Features.WindowRegenHiddenInsideDev == true and isDev)
end
local player = Players.LocalPlayer

type Countdown = { Gui: BillboardGui, Label: TextLabel?, Fill: GuiObject?, FillSize: UDim2? }
type State = { latched: boolean, peak: number, close: boolean, cut: { [BasePart]: boolean }, hidden: { [Instance]: number } }
-- Pièces du contrat d'un magasin, cherchées une fois (et de nouveau si l'une quitte le magasin : streaming).
type Refs = { Window: Instance?, Bounds: BasePart?, Point: Instance? }

local NpcGlassController = {}

local countdowns: { [Instance]: Countdown } = {}
local states: { [Instance]: State } = {}
local refs: { [Instance]: Refs } = {}

local function refsOf(store: Instance): Refs
	local entry = refs[store]
	if entry then
		local window, bounds, point = entry.Window, entry.Bounds, entry.Point
		if (window == nil or window:IsDescendantOf(store)) and (bounds == nil or bounds:IsDescendantOf(store))
			and (point == nil or point:IsDescendantOf(store)) and window ~= nil and bounds ~= nil then
			return entry
		end
	end
	local window = Find.path(store, WINDOW_NAME)
	local bounds = Find.path(store, BOUNDS_NAME)
	local point = Find.path(store, HEALTH_BAR_POINT)
	local made: Refs = {
		Window = if window and (window:IsA("BasePart") or window:IsA("Model")) then window :: Instance else nil,
		Bounds = if bounds and bounds:IsA("BasePart") then bounds :: BasePart else nil,
		Point = if point and (point:IsA("Attachment") or point:IsA("BasePart")) then point :: Instance else nil,
	}
	refs[store] = made
	return made
end

local function windowOf(store: Instance): Instance?
	return refsOf(store).Window
end

local function boxOf(window: Instance): (CFrame?, Vector3?)
	if window:IsA("BasePart") then
		return window.CFrame, window.Size
	elseif window:IsA("Model") and window:FindFirstChildWhichIsA("BasePart", true) ~= nil then
		return window:GetBoundingBox()
	end
	return nil, nil
end

-- Décompte -------------------------------------------------------------------------------------------

local function removeCountdown(store: Instance)
	local entry = countdowns[store]
	if entry then
		countdowns[store] = nil
		entry.Gui:Destroy()
	end
end

local function adorneeOf(store: Instance, window: Instance): Instance?
	local point = refsOf(store).Point
	if point then
		return point
	end
	if window:IsA("BasePart") then
		return window
	end
	local model = window :: Model
	return model.PrimaryPart or window:FindFirstChildWhichIsA("BasePart", true)
end

local function template(): BillboardGui?
	local current: Instance? = ReplicatedStorage
	for _, segment in UI.BillboardFolder do
		current = if current then current:FindFirstChild(segment) else nil
	end
	local found = if current then current:FindFirstChild(BILLBOARD_NAME) else nil
	return if found and found:IsA("BillboardGui") then found else nil
end

local function makeCountdown(store: Instance, window: Instance): Countdown?
	local adornee = adorneeOf(store, window)
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if adornee == nil or playerGui == nil then
		return nil
	end
	local base = template()
	local gui: BillboardGui
	if base then
		gui = base:Clone()
	else
		-- V0 gris, tant que BB_WindowHP n'est pas livrée.
		FallbackSignal.Report(
			"WindowHP",
			"billboard absent (ou pas un BillboardGui)",
			`ReplicatedStorage.{table.concat(UI.BillboardFolder, ".")}.{BILLBOARD_NAME}`
		)
		gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromScale(6, 2) -- studs
		gui.StudsOffset = Vector3.new(0, 7, 0)
		local label = Instance.new("TextLabel")
		label.Name = "Label"
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextScaled = true
		label.TextColor3 = Color3.fromRGB(230, 230, 230)
		label.Parent = gui
	end
	gui.Name = `{BILLBOARD_NAME}_Regen_{store.Name}`
	gui.Adornee = adornee
	gui.ResetOnSpawn = false
	gui.MaxDistance = Settings.ShowDistance
	gui.Enabled = true
	local label = Find.path(gui, "Label")
	local fill = Find.path(gui, "Fill")
	local entry: Countdown = {
		Gui = gui,
		Label = if label and label:IsA("TextLabel") then label else nil,
		Fill = if fill and fill:IsA("GuiObject") then fill else nil,
		FillSize = if fill and fill:IsA("GuiObject") then fill.Size else nil,
	}
	gui.Parent = playerGui
	return entry
end

local function stepCountdown(store: Instance, window: Instance?, enabled: boolean, now: number)
	local regenAt = store:GetAttribute(REGEN_AT_ATTRIBUTE)
	local broken = window ~= nil and window:GetAttribute(BROKEN_ATTRIBUTE) == true
	if not enabled or type(regenAt) ~= "number" or not broken or window == nil then
		removeCountdown(store)
		return
	end
	local entry = countdowns[store]
	if entry == nil or entry.Gui.Parent == nil then
		local made = makeCountdown(store, window)
		if made == nil then
			return
		end
		countdowns[store] = made
		entry = made
	end
	local label = entry.Label
	if label then
		local text = NpcWindowRegen.Text(NpcWindowRegen.Left(regenAt, now))
		if label.Text ~= text then
			label.Text = text
		end
	end
	local fill, size = entry.Fill, entry.FillSize
	if fill and size then
		fill.Size = UDim2.new(size.X.Scale * NpcWindowRegen.Progress(regenAt, now), size.X.Offset, size.Y.Scale, size.Y.Offset)
	end
end

-- Sortie à travers la vitrine ------------------------------------------------------------------------

-- Cantin (16/12) : attribut posé sur ce client seulement (non répliqué) tant que la vitrine est cachée pour moi ;
-- WindowController y cache aussi la barre de PV, comme s'il n'y avait jamais eu de vitrine.
local HIDDEN_LOCAL_ATTRIBUTE = "HiddenInsideLocal"

local function unhide(state: State, window: Instance?)
	if window ~= nil then
		window:SetAttribute(HIDDEN_LOCAL_ATTRIBUTE, nil)
	end
	local broken = window ~= nil and window:GetAttribute(BROKEN_ATTRIBUTE) == true
	for item, original in state.hidden do
		if item.Parent ~= nil and not broken then
			local target = item :: any
			target.Transparency = original
		end
	end
	table.clear(state.hidden)
end

local function hide(state: State, window: Instance)
	local function take(item: Instance)
		if (item:IsA("BasePart") or item:IsA("Decal") or item:IsA("Texture")) and state.hidden[item] == nil then
			local target = item :: any
			local original = target.Transparency :: number
			if original < 1 then
				state.hidden[item] = original
				target.Transparency = 1
			end
		end
	end
	take(window)
	for _, descendant in window:GetDescendants() do
		take(descendant)
	end
	window:SetAttribute(HIDDEN_LOCAL_ATTRIBUTE, true)
end

local function restore(state: State, window: Instance?)
	unhide(state, window)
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

local function stepExit(store: Instance, window: Instance?, root: BasePart?, enabled: boolean)
	local state = states[store]
	if state == nil then
		state = { latched = false, peak = 0, close = false, cut = {}, hidden = {} }
		states[store] = state
	end
	state.close = false
	local passable = false
	local bounds = refsOf(store).Bounds
	if enabled and root ~= nil and window ~= nil and bounds ~= nil then
		local cf, size = boxOf(window)
		if cf ~= nil and size ~= nil then
			local position = root.Position
			local outward = NpcWindowRegen.Outward(cf, size, bounds.Position, position)
			local inside = NpcWindowRegen.Inside(bounds.CFrame, bounds.Size, position, Settings.InsideMargin)
			local near = NpcWindowRegen.Inside(bounds.CFrame, bounds.Size, position, Settings.InsideMargin + NpcWindowRegen.NearMargin)
			state.latched, state.peak = NpcWindowRegen.Pass(state.latched, state.peak, inside, near, outward)
			state.close = state.latched and outward > -NpcWindowRegen.ExitMargin
		else
			state.latched = false
		end
		passable = state.latched and window:GetAttribute(BROKEN_ATTRIBUTE) ~= true
	else
		state.latched = false
	end
	if not state.latched then
		state.peak = 0
	end
	if passable and window ~= nil then
		cut(state, window)
		if hiddenInsideOn() then
			hide(state, window)
		elseif next(state.hidden) ~= nil then
			unhide(state, window)
		end
	elseif next(state.cut) ~= nil or next(state.hidden) ~= nil then
		restore(state, window)
	end
end

local function step(closeOnly: boolean)
	local enabled = NpcWindowRegen.On()
	local character = player.Character
	local found = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local root: BasePart? = if found and found:IsA("BasePart") then found else nil
	if closeOnly then
		for store, state in states do
			if state.close and store:IsDescendantOf(Workspace) then
				stepExit(store, windowOf(store), root, enabled)
			end
		end
		return
	end
	if not enabled and next(states) == nil and next(countdowns) == nil then
		return -- coupé, rien à rendre : aucun travail
	end
	local now = Workspace:GetServerTimeNow()
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		if store:IsDescendantOf(Workspace) then
			local window = windowOf(store)
			stepExit(store, window, root, enabled)
			stepCountdown(store, window, enabled, now)
		end
	end
	if not enabled then
		table.clear(states) -- tout est rendu solide (stepExit) : plus rien à suivre
	end
end

-- API (client), pour les tests dans Studio : magasins où je peux traverser la vitrine en ce moment (noms).
function NpcGlassController.GetPassable(): { string }
	local names: { string } = {}
	for store, state in states do
		if next(state.cut) ~= nil then
			table.insert(names, store.Name)
		end
	end
	return names
end

function NpcGlassController.Start()
	CollectionService:GetInstanceRemovedSignal(STORE_TAG):Connect(function(store: Instance)
		local state = states[store]
		if state then
			restore(state, windowOf(store))
			states[store] = nil
		end
		removeCountdown(store)
		refs[store] = nil
	end)
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed < REFRESH then
			step(true) -- droit acquis près de la vitrine : à chaque image
			return
		end
		elapsed = 0
		step(false)
	end)
end

return NpcGlassController
