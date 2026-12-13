--!strict
-- TutorialV4Controller (client, Cantin 14/12 : « tu fais tout ce qu'il te dit » ; document de l'autre IA,
-- docs/claude/notes/2026-12-14_tuto-retour-autre-ia.md ; Features.TutorialV4, TutorialV4Dev dans le jeu DEV, relu à chaque
-- passe). Coupé : rien n'est créé, ce qui existe est caché ; TutorialController et TutorialGuideController font le tuto
-- d'avant. Allumé : UNE consigne à l'écran, calculée depuis l'état réel par Shared/TutorialV4.Resolve :
--   - état du serveur : TutorialController.GetState (étape, indice, cible, progression, objet de la cible du monde) et les
--     attributs du Player (TutorialHitAt : dernier coup accepté ; Cash, ShownSpeed, TrainingMachine, Carrying, TutorialBatTip) ;
--   - ce que voit le client : distance à la vitre visée, outil de casse en main (attribut ToolId), invite native montrée
--     (ProximityPromptService : son nom, sa vraie touche, son texte, maintien relâché trop tôt), barre du bas
--     (HotbarController : case de l'objet, des poings), inventaire (ouvert, mode pose, pose valide), sa boutique (Bounds de
--     sa parcelle), boutique d'armes ouverte (UI_WeaponShop), nuit (NightPhase, NightPhaseEndsAt du Workspace) ;
--   - l'entrée : UserInputService.PreferredInput (Touch, Gamepad, sinon clavier et souris), relue à chaque passe.
-- Affichage (écrans et billboards de Clément s'ils sont livrés, Contract/UI, tous facultatifs ; sinon un repli gris fait ici,
-- tailles en Scale, jamais sur les zones du joystick et du saut) :
--   - UI_TutorialObjective (tools/clement/tut002_guidage.luau, éteint par défaut : allumé ici) : Root.ObjectiveLabel (la
--     consigne), SubLabel (ligne secondaire, facultative), CheckIcon (coche brève à chaque étape passée, remplace « Done! »),
--     EdgeArrow (cible hors du champ, placé au bord et tourné ici), ProgressBar.Fill (tapis, antivol) ;
--   - BB_TutorialGoal (Assets/UI) : jauge vers l'arme (Card, ToolIcon, AmountLabel en RichText « $65 / $110 », ProgressBar.Fill,
--     NextLabel « NEXT • PLUNGER »), au-dessus de la cible (plaque, tapis, comptoir), sinon au-dessus du joueur ; sans lui, le
--     repli gris montre la jauge dans son écran (Goal, GoalBar) ;
--   - UI_TutorialGesture (éteint par défaut, laisse passer les clics) : Root plein écran avec Hand (tactile), Cursor (souris),
--     HoldRing (maintien), Steps (marcher) ; l'élément montré est posé sur l'élément d'écran visé ou au milieu de l'écran, et
--     rebondit (immobile si les mouvements sont réduits) ;
--   - BB_TutorialTarget (Assets/UI) : quatre coins dorés autour de la cible du monde (vitre, colis, objet, présentoir, plaque,
--     tapis) ; BB_TutorialLock (Assets/UI, sans repli : le temps est déjà sur l'objet, BB_AntiTheft) : cadenas et secondes ;
--     BB_YourShop (Assets/UI) : enseigne locale au-dessus de la porte de sa boutique, étapes 4 à 7, hors de sa boutique ;
--   - Focus d'UI_TutorialFocus sur la case de la barre (poings, objet) ou le sac : TutorialController.SetGuiTarget ;
--   - sons (Assets/Sounds, par Controllers/UI/Motion) : UI_Tuto_Hit (coup accepté), UI_Tuto_Unlock (antivol fini), UI_Tuto_Coin
--     (encaissement) ; absents : rien (les sons du jeu restent). UI_Tuto_Check : TutorialController (étape passée).
-- Rien n'est envoyé au serveur ; aucun script, aucun Highlight ; les copies vivent dans le PlayerGui ou la caméra.
--
-- API (client) :
--   TutorialV4Controller.GetState() -> { On, Key, Text, Sub, Gesture, Demo, Gui, Corners, Input, Edge, Goal, Fallback }

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ConfigFolder = Shared:WaitForChild("Config")
local Tutorial = require(ConfigFolder:WaitForChild("Tutorial"))
local Features = require(ConfigFolder:WaitForChild("Features")) :: any
local Balance = require(ConfigFolder:WaitForChild("Balance"))
local Items = require(ConfigFolder:WaitForChild("Items")) :: any
local Rarities = require(ConfigFolder:WaitForChild("Rarities")) :: any
local Tools = require(ConfigFolder:WaitForChild("Tools")) :: any
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local TutorialV4 = require(Shared:WaitForChild("TutorialV4"))

local isDev = (function(): boolean
	local module = ConfigFolder:FindFirstChild("ProductIds")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return (result :: any).IsDev == true
		end
	end
	return false
end)()

-- L-645 : prix de l'arme compensé quand les auras sont retirées (comme TutorialService.toolPrice). Absent : Config/Tools.
local AuraMerge: any = (function(): any
	local module = ConfigFolder:FindFirstChild("AuraMerge")
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local LoadingGate: any = (function(): any
	local module = Shared:FindFirstChild("LoadingGate")
	if module == nil then
		return nil
	end
	local ok, gate = pcall(require, module :: any)
	return if ok then gate else nil
end)()

local V4 = Tutorial.V4
local localPlayer = Players.LocalPlayer

-- Noms lus (contrat 2.1, 2.2 et 10.4 ; Contract/UI pour les écrans du tuto v4).
local OBJECTIVE_SCREEN = "UI_TutorialObjective"
local GESTURE_SCREEN = "UI_TutorialGesture"
local TARGET_BB = "BB_TutorialTarget"
local LOCK_BB = "BB_TutorialLock"
local SHOP_BB = "BB_YourShop"
local GOAL_BB = "BB_TutorialGoal"
local CASH_GREEN = "#8DFF2A" -- maquette TUT-002 de Clément : le montant en poche en vert
local STORE_TAG = "NPCStore"
local PLOT_TAG = "PlayerPlot"
local WINDOW = "Window"
local BOUNDS = "Bounds"
local PLOT_DOOR = "PlotDoor"
local SPAWN_POINT = "SpawnPoint"
local HOTBAR_SCREEN = "UI_Hotbar"
local BAG_BUTTON = "InventoryButton"
local SHOP_SCREEN = "UI_WeaponShop"
local TOOL_ID_ATTRIBUTE = "ToolId"
local BAT_ATTRIBUTE = "BatTool"
local HELD_INCOME_ATTRIBUTE = "HeldIncome"
local HIT_AT_ATTRIBUTE = "TutorialHitAt"
local BAT_TIP_ATTRIBUTE = "TutorialBatTip"
local FALLBACK_OBJECTIVE = "TutorialObjectiveV0"
local FALLBACK_GESTURE = "TutorialGestureV0"
local FOLDER_NAME = "TutorialV4"
local REFRESH = 0.1 -- s entre deux calculs de la consigne
local SAME_POINT = 1 -- studs : la cible est cette vitre (le serveur vise son centre)
local NEAR_STORE = 15 -- studs : magasin de la brèche visée (étape 3)
local CORNER_MARGIN = 1.5 -- studs autour de la cible
local POINT_BOX = Vector3.new(4, 4, 4) -- cible sans objet (présentoir)
local BAT_TIP_TIME = 6 -- s
local GOLD = Color3.fromRGB(255, 197, 46) -- l'or de la flèche V0 (#FFC52E)
local GREY = Color3.fromRGB(50, 50, 50)

local TutorialV4Controller = {}

------------------------------------------------------------------------------
-- Lecture
------------------------------------------------------------------------------

local function on(): boolean
	return TutorialV4.On(Features, isDev)
end

local siblings: { [string]: any } = {}
local function sibling(name: string): any
	local cached = siblings[name]
	if cached ~= nil then
		return if cached == false then nil else cached
	end
	local module = script.Parent:FindFirstChild(name)
	local api: any = nil
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module :: any)
		api = if ok and type(result) == "table" then result else nil
	end
	siblings[name] = if api ~= nil then api else false
	return api
end

local function stateOf(name: string): any
	local api = sibling(name)
	if api == nil or type(api.GetState) ~= "function" then
		return nil
	end
	local ok, result = pcall(api.GetState)
	return if ok and type(result) == "table" then result else nil
end

local function playerGui(): Instance?
	return localPlayer:FindFirstChildOfClass("PlayerGui")
end

local function rootPart(): BasePart?
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root :: BasePart else nil
end

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function inputNow(): any
	local ok, preferred = pcall(function(): any
		return (UserInputService :: any).PreferredInput
	end)
	local name = if ok and typeof(preferred) == "EnumItem" then (preferred :: EnumItem).Name else nil
	return TutorialV4.InputOf(name)
end

local function reducedMotion(): boolean
	local ok, value = pcall(function(): any
		return (GuiService :: any).ReducedMotionEnabled
	end)
	return ok and value == true
end

local function boxOf(object: Instance): (CFrame?, Vector3?)
	if object:IsA("Model") then
		local ok, cf, size = pcall(function(): (CFrame, Vector3)
			return (object :: Model):GetBoundingBox()
		end)
		if ok then
			return cf, size
		end
	elseif object:IsA("BasePart") then
		return (object :: BasePart).CFrame, (object :: BasePart).Size
	end
	return nil, nil
end

local function distanceToBox(cf: CFrame, size: Vector3, point: Vector3): number
	local p = cf:PointToObjectSpace(point)
	local half = size / 2
	local clamped = Vector3.new(math.clamp(p.X, -half.X, half.X), math.clamp(p.Y, -half.Y, half.Y), math.clamp(p.Z, -half.Z, half.Z))
	return (p - clamped).Magnitude
end

local function windowOf(store: Instance): Instance?
	local window = Find.path(store, WINDOW)
	return if window and (window:IsA("BasePart") or window:IsA("Model")) then window else nil
end

local function centerOf(object: Instance): Vector3?
	if object:IsA("BasePart") then
		return (object :: BasePart).Position
	elseif object:IsA("Model") then
		return (object :: Model):GetPivot().Position
	end
	return nil
end

-- La vitre dont le centre est le point visé (étapes 1 et 2), et son magasin.
local function windowAt(target: Vector3): (Instance?, Instance?)
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		local window = windowOf(store)
		local center = if window then centerOf(window) else nil
		if window and center and (center - target).Magnitude <= SAME_POINT then
			return window, store
		end
	end
	return nil, nil
end

-- Le magasin dont la vitre est près du point visé (brèche de l'étape 3).
local function storeNear(target: Vector3): Instance?
	local best: Instance? = nil
	local bestDistance = NEAR_STORE
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		local window = windowOf(store)
		local cf: CFrame?, size: Vector3? = nil, nil
		if window then
			cf, size = boxOf(window)
		end
		if cf and size then
			local distance = distanceToBox(cf, size, target)
			if distance <= bestDistance then
				best, bestDistance = store, distance
			end
		end
	end
	return best
end

local function storeName(store: Instance?): string?
	if store == nil then
		return nil
	end
	local id = string.match(store.Name, "^STORE_Z%d+_([%w]+)")
	return if id then V4.StoreNames[id] or string.upper(id) else nil
end

local function holdingTool(): boolean
	local character = localPlayer.Character
	if character == nil then
		return false
	end
	for _, child in character:GetChildren() do
		if child:IsA("Tool") and child:GetAttribute(TOOL_ID_ATTRIBUTE) ~= nil then
			return true
		end
	end
	return false
end

local function heldTool(attribute: string): Tool?
	local character = localPlayer.Character
	if character == nil then
		return nil
	end
	for _, child in character:GetChildren() do
		if child:IsA("Tool") and child:GetAttribute(attribute) ~= nil then
			return child :: Tool
		end
	end
	return nil
end

local myPlotCache: Instance? = nil
local function myPlot(): Instance?
	local plot = myPlotCache
	if plot and plot.Parent ~= nil and plot:GetAttribute("OwnerUserId") == localPlayer.UserId then
		return plot
	end
	myPlotCache = nil
	for _, candidate in CollectionService:GetTagged(PLOT_TAG) do
		if candidate:GetAttribute("OwnerUserId") == localPlayer.UserId then
			myPlotCache = candidate
			return candidate
		end
	end
	return nil
end

local function insideShop(): boolean
	local plot = myPlot()
	local root = rootPart()
	local bounds = if plot then plot:FindFirstChild(BOUNDS) or Find.path(plot, BOUNDS) else nil
	if root == nil or bounds == nil or not bounds:IsA("BasePart") then
		return false
	end
	local box = bounds :: BasePart
	return distanceToBox(box.CFrame, box.Size, root.Position) <= 0
end

-- Invite native montrée et ses gestes (ProximityPromptService).
local shownPrompt: ProximityPrompt? = nil
local holdBegan: number? = nil
local releasedAt = -math.huge

local function promptKind(prompt: ProximityPrompt?): string?
	return if prompt then V4.Prompts[prompt.Name] else nil
end

local function promptKey(prompt: ProximityPrompt, input: string): string?
	if input == "Gamepad" then
		return (string.gsub(prompt.GamepadKeyCode.Name, "^Button", ""))
	elseif input == "Keyboard" then
		local ok, text = pcall(function(): string
			return UserInputService:GetStringForKeyCode(prompt.KeyboardKeyCode)
		end)
		return if ok and type(text) == "string" and text ~= "" then string.upper(text) else prompt.KeyboardKeyCode.Name
	end
	return nil
end

-- Barre du bas : (rang de la case de l'objet du tuto, son élément), (rang des poings, son élément), le sac.
local function hotbarTargets(antiTheft: boolean): (number?, GuiObject?, number?, GuiObject?, GuiObject?)
	local hotbar = stateOf("HotbarController")
	local gui = playerGui()
	local screen = if gui then gui:FindFirstChild(HOTBAR_SCREEN) else nil
	local function element(key: string?): GuiObject?
		local found = if screen and key then screen:FindFirstChild("Slot_" .. key, true) else nil
		return if found and found:IsA("GuiObject") then found :: GuiObject else nil
	end
	local bag = if screen then screen:FindFirstChild(BAG_BUTTON, true) else nil
	local bagObject = if bag and bag:IsA("GuiObject") then bag :: GuiObject else nil
	if type(hotbar) ~= "table" or hotbar.Enabled ~= true or type(hotbar.Slots) ~= "table" then
		return nil, nil, nil, nil, bagObject
	end
	local count = if type(hotbar.Count) == "number" then hotbar.Count else 0
	local itemRank, itemKey, toolRank, toolKey = nil, nil, nil, nil
	for index, slot in hotbar.Slots do
		if index > count or type(slot) ~= "table" then
			break
		end
		if itemRank == nil and slot.Kind == "Item" and (slot.AntiTheft == true) == antiTheft then
			itemRank, itemKey = index, slot.Key
		elseif toolRank == nil and slot.Kind == "Tool" then
			toolRank, toolKey = index, slot.Key
		end
	end
	return itemRank, element(itemKey), toolRank, element(toolKey), bagObject
end

-- Argent prêt sur la plaque visée (attributs PadCash, PadRate, PadAt de DisplayService), nil sans plaque lue.
local function padReady(target: Vector3?): number?
	if target == nil then
		return nil
	end
	local ok, parts = pcall(function(): { BasePart }
		return Workspace:GetPartBoundsInRadius(target, 3)
	end)
	if not ok or type(parts) ~= "table" then
		return nil
	end
	for _, part in parts do
		local cash = part:GetAttribute("PadCash")
		if type(cash) == "number" then
			local rate = part:GetAttribute("PadRate")
			local at = part:GetAttribute("PadAt")
			local extra = if type(rate) == "number" and type(at) == "number" then rate * math.max(0, now() - at) else 0
			return cash + extra
		end
	end
	return nil
end

local function toolInfo(): (number?, string?)
	local id = if Tutorial.V3On() then Tutorial.V3.ToolToBuy else Tutorial.ToolToBuy
	local tool = Tools.ById[id]
	if tool == nil then
		return nil, nil
	end
	local merge: any = AuraMerge
	local price = if merge ~= nil then merge.ToolPrice(tool) else tool.Price
	return price, string.upper(tool.DisplayName)
end

-- Objet sorti visé (étape 3, GrabItem) : (rareté, nom), en majuscules.
local function shelfItemInfo(object: Instance?): (string?, string?)
	local id = if object then object:GetAttribute("ItemId") else nil
	local def = if type(id) == "string" then Items.ById[id] else nil
	if def == nil then
		return nil, nil
	end
	local rarity = Rarities.ById[def.Rarity]
	return string.upper(if rarity and rarity.DisplayName then rarity.DisplayName else tostring(def.Rarity)), string.upper(def.DisplayName)
end

------------------------------------------------------------------------------
-- Affichage : repli gris (noms du contrat, tailles en Scale)
------------------------------------------------------------------------------

type Objective = {
	gui: ScreenGui,
	label: TextLabel?,
	sub: TextLabel?,
	check: GuiObject?,
	edge: GuiObject?,
	progress: GuiObject?,
	fill: GuiObject?,
	goal: GuiObject?,
	amount: TextLabel?,
	goalFill: GuiObject?,
	nextLabel: TextLabel?,
	fallback: boolean,
}

local function textLabel(name: string, parent: Instance, position: UDim2, size: UDim2, bold: boolean): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = position
	label.Size = size
	label.BackgroundTransparency = 1
	label.Font = if bold then Enum.Font.GothamBlack else Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.3
	label.Text = ""
	label.Parent = parent
	return label
end

local function bar(name: string, parent: Instance, position: UDim2, size: UDim2): (Frame, Frame)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = position
	frame.Size = size
	frame.BackgroundColor3 = GREY
	frame.BorderSizePixel = 0
	frame.Parent = parent
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = GOLD
	fill.BorderSizePixel = 0
	fill.Parent = frame
	return frame, fill
end

-- Repli d'UI_TutorialObjective : ligne centrée au-dessus de la barre du bas (section 12), jauge de l'arme à droite au milieu
-- (rien d'important en haut, jamais sur le bouton de saut).
local function makeObjective(gui: Instance): Objective
	local screen = Instance.new("ScreenGui")
	screen.Name = FALLBACK_OBJECTIVE
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 6
	screen.Enabled = false
	local root = Instance.new("Frame")
	root.Name = "Root"
	root.AnchorPoint = Vector2.new(0.5, 1)
	root.Position = UDim2.fromScale(0.5, 0.78)
	root.Size = UDim2.fromScale(0.5, 0.1)
	root.BackgroundTransparency = 1
	root.Parent = screen
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 7
	ratio.Parent = root
	local label = textLabel("ObjectiveLabel", root, UDim2.fromScale(0.5, 0), UDim2.fromScale(1, 0.62), true)
	local sub = textLabel("SubLabel", root, UDim2.fromScale(0.5, 0.64), UDim2.fromScale(0.8, 0.28), false)
	local check = Instance.new("Frame")
	check.Name = "CheckIcon"
	check.AnchorPoint = Vector2.new(1, 0)
	check.Position = UDim2.fromScale(0.02, 0.1)
	check.Size = UDim2.fromScale(0.07, 0.45)
	check.BackgroundColor3 = Color3.fromRGB(80, 220, 100)
	check.BorderSizePixel = 0
	check.Visible = false
	check.Parent = root
	local checkRatio = Instance.new("UIAspectRatioConstraint")
	checkRatio.Parent = check
	local progress, fill = bar("ProgressBar", root, UDim2.fromScale(0.5, 0.95), UDim2.fromScale(0.5, 0.06))
	progress.Visible = false
	local edge = Instance.new("TextLabel")
	edge.Name = "EdgeArrow"
	edge.AnchorPoint = Vector2.new(0.5, 0.5)
	edge.Size = UDim2.fromScale(0.05, 0.05)
	edge.BackgroundTransparency = 1
	edge.Font = Enum.Font.GothamBlack
	edge.TextScaled = true
	edge.TextColor3 = GOLD
	edge.TextStrokeTransparency = 0.2
	edge.Text = ">"
	edge.Visible = false
	edge.Parent = screen
	local edgeRatio = Instance.new("UIAspectRatioConstraint")
	edgeRatio.Parent = edge
	local goal = Instance.new("Frame")
	goal.Name = "Goal"
	goal.AnchorPoint = Vector2.new(1, 0.5)
	goal.Position = UDim2.fromScale(0.98, 0.42)
	goal.Size = UDim2.fromScale(0.18, 0.12)
	goal.BackgroundColor3 = GREY
	goal.BackgroundTransparency = 0.25
	goal.BorderSizePixel = 0
	goal.Visible = false
	goal.Parent = screen
	local goalRatio = Instance.new("UIAspectRatioConstraint")
	goalRatio.AspectRatio = 2.4
	goalRatio.Parent = goal
	local icon = Instance.new("Frame")
	icon.Name = "ToolIcon"
	icon.Position = UDim2.fromScale(0.04, 0.12)
	icon.Size = UDim2.fromScale(0.26, 0.5)
	icon.BackgroundColor3 = Color3.fromRGB(120, 120, 120)
	icon.BorderSizePixel = 0
	icon.Parent = goal
	local amount = textLabel("AmountLabel", goal, UDim2.fromScale(0.64, 0.08), UDim2.fromScale(0.64, 0.4), true)
	local _, goalFill = bar("GoalBar", goal, UDim2.fromScale(0.5, 0.66), UDim2.fromScale(0.9, 0.08))
	local nextLabel = textLabel("NextLabel", goal, UDim2.fromScale(0.5, 0.76), UDim2.fromScale(0.9, 0.2), false)
	screen.Parent = gui
	return {
		gui = screen,
		label = label,
		sub = sub,
		check = check,
		edge = edge,
		progress = progress,
		fill = fill,
		goal = goal,
		amount = amount,
		goalFill = goalFill,
		nextLabel = nextLabel,
		fallback = true,
	}
end

local function asLabel(inst: Instance?): TextLabel?
	return if inst and inst:IsA("TextLabel") then inst :: TextLabel else nil
end
local function asGui(inst: Instance?): GuiObject?
	return if inst and inst:IsA("GuiObject") then inst :: GuiObject else nil
end
-- Remplissage d'une barre : seule la taille X (Scale) change.
local function setFillOf(fill: GuiObject?, ratio: number?)
	if fill and ratio then
		local size = UDim2.new(math.clamp(ratio, 0, 1), 0, fill.Size.Y.Scale, fill.Size.Y.Offset)
		if fill.Size ~= size then
			fill.Size = size
		end
	end
end

local clementObjective: Objective? = nil
local fallbackObjective: Objective? = nil
local function resolveObjective(needed: boolean): Objective?
	local gui = playerGui()
	if gui == nil then
		return nil
	end
	local screen = gui:FindFirstChild(OBJECTIVE_SCREEN)
	if screen and screen:IsA("ScreenGui") and Find.path(screen, "ObjectiveLabel") ~= nil then
		local cached = clementObjective
		if cached == nil or cached.gui ~= screen then
			cached = {
				gui = screen :: ScreenGui,
				label = asLabel(Find.path(screen, "ObjectiveLabel")),
				sub = asLabel(Find.path(screen, "SubLabel")),
				check = asGui(Find.path(screen, "CheckIcon")),
				edge = asGui(Find.path(screen, "EdgeArrow")),
				progress = asGui(Find.path(screen, "ProgressBar")),
				fill = asGui(Find.path(screen, "ProgressBar.Fill")),
				goal = asGui(Find.path(screen, "Goal")),
				amount = asLabel(Find.path(screen, "Goal.AmountLabel")),
				goalFill = asGui(Find.path(screen, "Goal.GoalBar.Fill")),
				nextLabel = asLabel(Find.path(screen, "Goal.NextLabel")),
				fallback = false,
			}
			clementObjective = cached
		end
		if fallbackObjective then
			fallbackObjective.gui:Destroy()
			fallbackObjective = nil
		end
		return cached
	end
	clementObjective = nil
	if fallbackObjective and fallbackObjective.gui.Parent == nil then
		fallbackObjective = nil
	end
	if fallbackObjective == nil and needed then
		fallbackObjective = makeObjective(gui)
	end
	return fallbackObjective
end

type Gesture = { gui: ScreenGui, root: GuiObject?, demos: { [string]: GuiObject }, fallback: boolean }

local DEMO_NAMES = { "Hand", "Cursor", "HoldRing", "Steps" }
local DEMO_TEXT = { Hand = "TAP", Cursor = "CLICK", HoldRing = "HOLD", Steps = "WALK" } :: { [string]: string }

local function makeGesture(gui: Instance): Gesture
	local screen = Instance.new("ScreenGui")
	screen.Name = FALLBACK_GESTURE
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 6
	screen.Enabled = false
	local root = Instance.new("Frame")
	root.Name = "Root"
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundTransparency = 1
	root.Active = false -- laisse passer les clics
	root.Parent = screen
	local demos: { [string]: GuiObject } = {}
	for _, name in DEMO_NAMES do
		local label = Instance.new("TextLabel")
		label.Name = name
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Size = UDim2.fromScale(0.08, 0.14)
		label.Active = false
		local ratio = Instance.new("UIAspectRatioConstraint")
		ratio.Parent = label
		label.BackgroundColor3 = GREY
		label.BackgroundTransparency = 0.2
		label.BorderSizePixel = 0
		label.Font = Enum.Font.GothamBlack
		label.TextScaled = true
		label.TextColor3 = Color3.new(1, 1, 1)
		label.Text = DEMO_TEXT[name]
		label.Visible = false
		label.Parent = root
		demos[name] = label
	end
	screen.Parent = gui
	return { gui = screen, root = root, demos = demos, fallback = true }
end

local clementGesture: Gesture? = nil
local fallbackGesture: Gesture? = nil
local function resolveGesture(needed: boolean): Gesture?
	local gui = playerGui()
	if gui == nil then
		return nil
	end
	local screen = gui:FindFirstChild(GESTURE_SCREEN)
	if screen and screen:IsA("ScreenGui") then
		local cached = clementGesture
		if cached == nil or cached.gui ~= screen then
			local demos: { [string]: GuiObject } = {}
			for _, name in DEMO_NAMES do
				local found = asGui(Find.path(screen, name))
				if found then
					demos[name] = found
				end
			end
			cached = { gui = screen :: ScreenGui, root = asGui(Find.path(screen, "Root")), demos = demos, fallback = false }
			clementGesture = cached
		end
		if fallbackGesture then
			fallbackGesture.gui:Destroy()
			fallbackGesture = nil
		end
		return cached
	end
	clementGesture = nil
	if fallbackGesture and fallbackGesture.gui.Parent == nil then
		fallbackGesture = nil
	end
	if fallbackGesture == nil and needed then
		fallbackGesture = makeGesture(gui)
	end
	return fallbackGesture
end

------------------------------------------------------------------------------
-- Billboards du monde : coins de la cible, cadenas, enseigne de sa boutique
------------------------------------------------------------------------------

local folder: Folder? = nil
local function worldFolder(): Folder?
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return nil
	end
	local current = folder
	if current == nil or current.Parent ~= camera then
		if current then
			current:Destroy()
		end
		local made = Instance.new("Folder")
		made.Name = FOLDER_NAME
		made.Parent = camera
		folder = made
		current = made
	end
	return current
end

local function anchorPart(name: string): BasePart?
	local parent = worldFolder()
	if parent == nil then
		return nil
	end
	local found = parent:FindFirstChild(name)
	if found and found:IsA("BasePart") then
		return found :: BasePart
	end
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	part.Parent = parent
	return part
end

local function assetBillboard(name: string): BillboardGui?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local ui = if assets then assets:FindFirstChild("UI") else nil
	local template = if ui then ui:FindFirstChild(name, true) else nil
	if template and template:IsA("BillboardGui") then
		return template:Clone() :: BillboardGui
	end
	return nil
end

-- Repli de BB_TutorialTarget : quatre coins dorés (deux barres chacun), aux noms du contrat.
local function makeCorners(): BillboardGui
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "TutorialTargetV0"
	for _, name in { "CornerTL", "CornerTR", "CornerBL", "CornerBR" } do
		local corner = Instance.new("Frame")
		corner.Name = name
		local right = string.sub(name, -1) == "R"
		local bottom = string.sub(name, -2, -2) == "B"
		corner.AnchorPoint = Vector2.new(if right then 1 else 0, if bottom then 1 else 0)
		corner.Position = UDim2.fromScale(if right then 1 else 0, if bottom then 1 else 0)
		corner.Size = UDim2.fromScale(0.22, 0.22)
		corner.BackgroundTransparency = 1
		corner.Parent = billboard
		for _, horizontal in { true, false } do
			local stroke = Instance.new("Frame")
			stroke.BackgroundColor3 = GOLD
			stroke.BorderSizePixel = 0
			stroke.AnchorPoint = corner.AnchorPoint
			stroke.Position = UDim2.fromScale(if right then 1 else 0, if bottom then 1 else 0)
			stroke.Size = if horizontal then UDim2.fromScale(1, 0.16) else UDim2.fromScale(0.16, 1)
			stroke.Parent = corner
		end
	end
	return billboard
end

local corners: BillboardGui? = nil
local cornersFallback = false
local cornersShown = false
local function hideCorners()
	if corners and corners.Enabled then
		corners.Enabled = false
	end
	cornersShown = false
end

local function showCorners(object: Instance?, point: Vector3, pulse: boolean)
	local anchor = anchorPart("TargetAnchor")
	if anchor == nil then
		return
	end
	local cf: CFrame?, size: Vector3? = nil, nil
	if object then
		cf, size = boxOf(object)
	end
	if cf == nil or size == nil then
		cf, size = CFrame.new(point + Vector3.new(0, POINT_BOX.Y / 2, 0)), POINT_BOX
	end
	local box = size :: Vector3
	anchor.CFrame = CFrame.new((cf :: CFrame).Position)
	local existing = corners
	local billboard: BillboardGui
	if existing == nil or existing.Parent == nil then
		local made = assetBillboard(TARGET_BB)
		cornersFallback = made == nil
		billboard = if made then made else makeCorners()
		billboard.AlwaysOnTop = true
		billboard.ResetOnSpawn = false
		billboard.Parent = playerGui()
		corners = billboard
	else
		billboard = existing
	end
	local breathe = if pulse and not reducedMotion() then 1 + 0.08 * math.sin(os.clock() * 2 * math.pi / 0.8) else 1
	local width = (math.max(box.X, box.Z) + CORNER_MARGIN * 2) * breathe
	local height = (box.Y + CORNER_MARGIN * 2) * breathe
	billboard.Size = UDim2.fromScale(width, height)
	if billboard.Adornee ~= anchor then
		billboard.Adornee = anchor
	end
	if not billboard.Enabled then
		billboard.Enabled = true
	end
	cornersShown = true
end

local lock: BillboardGui? = nil
local function updateLock(object: Instance?, seconds: number?)
	if object == nil or seconds == nil then
		if lock and lock.Enabled then
			lock.Enabled = false
		end
		return
	end
	local existing = lock
	local billboard: BillboardGui
	if existing == nil or existing.Parent == nil then
		local made = assetBillboard(LOCK_BB) -- sans repli : le temps est déjà sur l'objet (BB_AntiTheft)
		if made == nil then
			return
		end
		billboard = made
		billboard.ResetOnSpawn = false
		billboard.Parent = playerGui()
		lock = billboard
	else
		billboard = existing
	end
	local anchor = anchorPart("LockAnchor")
	local cf, size = boxOf(object)
	if anchor == nil or cf == nil or size == nil then
		return
	end
	anchor.CFrame = CFrame.new(cf.Position + Vector3.new(0, size.Y / 2 + 2, 0))
	billboard.Adornee = anchor
	local timer = asLabel(Find.path(billboard, "TimerLabel"))
	if timer then
		local text = `{math.ceil(seconds)}s`
		if timer.Text ~= text then
			timer.Text = text
		end
	end
	billboard.Enabled = true
end

-- Jauge vers l'arme sur BB_TutorialGoal de Clément (Assets/UI) ; false s'il n'est pas livré (le repli montre la sienne).
local goalBoard: BillboardGui? = nil
local function updateGoalBoard(wanted: boolean, at: Vector3?, cash: number, price: number, progress: number?, toolName: string): boolean
	local existing = goalBoard
	local board: BillboardGui
	if existing == nil or existing.Parent == nil then
		if not wanted then
			return false
		end
		local made = assetBillboard(GOAL_BB)
		if made == nil then
			return false
		end
		board = made
		board.AlwaysOnTop = true
		board.ResetOnSpawn = false
		board.Parent = playerGui()
		goalBoard = board
	else
		board = existing
	end
	local anchor = anchorPart("GoalAnchor")
	if not wanted or at == nil or anchor == nil then
		if board.Enabled then
			board.Enabled = false
		end
		return true
	end
	anchor.CFrame = CFrame.new(at)
	board.Adornee = anchor
	local amount = asLabel(Find.path(board, "AmountLabel"))
	if amount then
		local text = `<font color="{CASH_GREEN}">${math.floor(cash)}</font> / ${math.floor(price)}`
		if amount.Text ~= text then
			amount.Text = text
		end
	end
	local fill = asGui(Find.path(board, "ProgressBar.Fill"))
	setFillOf(fill, progress)
	local nextLabel = asLabel(Find.path(board, "NextLabel"))
	if nextLabel then
		local text = TutorialV4.Fill(V4.Subs.Next, { tool = toolName })
		if nextLabel.Text ~= text then
			nextLabel.Text = text
		end
	end
	if not board.Enabled then
		board.Enabled = true
	end
	return true
end

local shopSign: BillboardGui? = nil
local function updateShopSign(wanted: boolean)
	local plot = if wanted then myPlot() else nil
	local door = if plot then plot:FindFirstChild(PLOT_DOOR, true) else nil
	local anchorObject = door or (if plot then Find.path(plot, SPAWN_POINT) else nil) or plot
	if anchorObject == nil then
		if shopSign and shopSign.Enabled then
			shopSign.Enabled = false
		end
		return
	end
	local current = shopSign
	if current == nil or current.Parent == nil then
		local sign: BillboardGui
		local made = assetBillboard(SHOP_BB)
		if made then
			sign = made
		else
			sign = Instance.new("BillboardGui")
			sign.Name = "YourShopV0"
			sign.Size = UDim2.fromScale(10, 2.5)
			sign.StudsOffsetWorldSpace = Vector3.new(0, 9, 0)
			local fallbackTitle = textLabel("Title", sign, UDim2.fromScale(0.5, 0), UDim2.fromScale(1, 1), true)
			fallbackTitle.TextColor3 = GOLD
		end
		sign.AlwaysOnTop = true
		sign.ResetOnSpawn = false
		local title = asLabel(Find.path(sign, "Title"))
		if title and title.Text == "" then
			title.Text = "YOUR SHOP"
		end
		sign.Parent = playerGui()
		shopSign = sign
		current = sign
	end
	local sign = current :: BillboardGui
	local anchor = anchorPart("ShopAnchor")
	local position = centerOf(anchorObject :: Instance)
		or (if (anchorObject :: Instance):IsA("Attachment") then ((anchorObject :: Instance) :: any).WorldPosition else nil)
	if anchor == nil or position == nil then
		return
	end
	anchor.CFrame = CFrame.new(position)
	sign.Adornee = anchor
	sign.Enabled = true
end

------------------------------------------------------------------------------
-- Boucle
------------------------------------------------------------------------------

local lastGuide: TutorialV4.Guide? = nil
local lastInput: string = "Keyboard"
local edgeShown = false
local fallbackShown = false
local idleKey = ""
local idleSince = os.clock()
local checkUntil = 0
local lastStep = 0
local lastHint: string? = nil
local wasCarrying = false
local securedUntil = 0
local lastHitAt: any = nil
local batTipUntil = 0
local batTipDone = false

local function setText(label: TextLabel?, text: string?)
	if label == nil then
		return
	end
	local value = text or ""
	if label.Text ~= value then
		label.Text = value
	end
	local visible = value ~= ""
	if label.Visible ~= visible then
		label.Visible = visible
	end
end

local function setVisible(object: GuiObject?, visible: boolean)
	if object and object.Visible ~= visible then
		object.Visible = visible
	end
end

local function setFill(fill: GuiObject?, ratio: number?)
	setFillOf(fill, ratio)
end

-- Son d'Assets/Sounds par Controllers/UI/Motion (absent : rien, les sons du jeu restent).
local motionApi: any = nil
local function playSound(name: string)
	if motionApi == nil then
		motionApi = false
		local folderUi = script.Parent:FindFirstChild("UI")
		local module = if folderUi then folderUi:FindFirstChild("Motion") else nil
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module :: any)
			motionApi = if ok and type(result) == "table" then result else false
		end
	end
	local api = motionApi
	if api and type(api.TryPlaySound) == "function" then
		pcall(api.TryPlaySound, name)
	end
end

local function hideAll()
	local objective = clementObjective or fallbackObjective
	if objective and objective.gui.Enabled then
		objective.gui.Enabled = false
	end
	local gesture = clementGesture or fallbackGesture
	if gesture and gesture.gui.Enabled then
		gesture.gui.Enabled = false
	end
	hideCorners()
	updateLock(nil, nil)
	updateShopSign(false)
	updateGoalBoard(false, nil, 0, 0, nil, "")
	local tutorial = sibling("TutorialController")
	if tutorial and type(tutorial.SetGuiTarget) == "function" then
		pcall(tutorial.SetGuiTarget, nil)
	end
	lastGuide = nil
	edgeShown = false
	fallbackShown = false
end

local function covered(): boolean
	return LoadingGate ~= nil and not LoadingGate.IsDone(localPlayer)
end

local function refresh()
	if not on() then
		if lastGuide ~= nil or (clementObjective or fallbackObjective) ~= nil then
			hideAll()
		end
		return
	end
	local tutorial = stateOf("TutorialController") or {}
	local step = if type(tutorial.Step) == "number" then tutorial.Step else 0
	local hint = if type(tutorial.Hint) == "string" then tutorial.Hint else nil
	local target = if typeof(tutorial.Target) == "Vector3" then tutorial.Target else nil
	local clock = os.clock()

	-- Explication de la batte à son premier équipement après le tuto (TutorialBatLater), une fois par session.
	if step <= 0 then
		if not batTipDone and localPlayer:GetAttribute(BAT_TIP_ATTRIBUTE) == true and heldTool(BAT_ATTRIBUTE) ~= nil then
			batTipDone = true
			batTipUntil = clock + BAT_TIP_TIME
		end
		if clock >= batTipUntil or covered() then
			hideAll()
			return
		end
	end

	local input = inputNow()
	lastInput = input
	local root = rootPart()
	local carrying = localPlayer:GetAttribute("Carrying") ~= nil

	-- Étape passée (ou fin du tuto) : la coche ; rangement à la ligne SAFE : « ITEM SECURED ».
	if step > lastStep and lastStep > 0 then
		checkUntil = clock + V4.CheckTime
	elseif hint ~= lastHint and (hint == "BreakFaster" or hint == "BatOutro" or hint == "ProtectShop") then
		checkUntil = clock + V4.CheckTime
	end
	if wasCarrying and not carrying and hint == "PlaceFloorItem" then
		securedUntil = clock + V4.SecuredTime
	end
	if lastHint == "WaitUnlock" and hint == "TakeUnlocked" then
		playSound("UI_Tuto_Unlock")
	end
	if lastStep == 5 and step == 6 then
		playSound("UI_Tuto_Coin")
	end
	lastStep, lastHint, wasCarrying = step, hint, carrying

	local hitAt = localPlayer:GetAttribute(HIT_AT_ATTRIBUTE)
	if hitAt ~= lastHitAt then
		if type(hitAt) == "number" then
			playSound("UI_Tuto_Hit") -- coup accepté par le serveur
		end
		lastHitAt = hitAt
	end

	-- Contexte de TutorialV4.Resolve.
	local ctx: TutorialV4.Context = ({ step = step, hint = hint, input = input } :: any) :: TutorialV4.Context
	ctx.reach = Balance.Hit.Range
	ctx.holdingTool = holdingTool()
	ctx.carrying = carrying
	ctx.have = if type(tutorial.Have) == "number" then tutorial.Have else nil
	ctx.need = if type(tutorial.Need) == "number" then tutorial.Need else nil
	ctx.idle = clock - idleSince
	local worldObject: Instance? = if typeof(tutorial.WorldObject) == "Instance" then tutorial.WorldObject else nil
	if step == 1 or step == 2 then
		local window, store = nil, nil
		if target then
			window, store = windowAt(target)
		end
		ctx.storeName = storeName(store)
		local cf: CFrame?, size: Vector3? = nil, nil
		if window then
			cf, size = boxOf(window)
		end
		if root and cf and size then
			ctx.targetDistance = distanceToBox(cf, size, root.Position)
		elseif root and target then
			ctx.targetDistance = (root.Position - target).Magnitude
		end
		worldObject = window
		if type(hitAt) == "number" then
			ctx.hitAccepted = true
			ctx.sinceHit = now() - hitAt
		end
	elseif step == 3 and target and hint == "SneakIn" then
		local store = storeNear(target)
		local endsAt = if store then store:GetAttribute("HeistEndsAt") else nil
		if type(endsAt) == "number" then
			ctx.entryLeft = endsAt - now()
		end
	end
	local prompt = shownPrompt
	if prompt and prompt.Parent ~= nil and prompt.Enabled then
		ctx.promptShown = promptKind(prompt)
		ctx.promptKey = promptKey(prompt, input)
		ctx.promptAction = prompt.ActionText
	end
	ctx.holdReleased = clock - releasedAt < V4.ReleasedTime
	if hint == "GrabItem" then
		ctx.itemRarity, ctx.itemName = shelfItemInfo(worldObject)
	end
	ctx.secured = clock < securedUntil
	ctx.insideShop = insideShop()
	local inventory = stateOf("InventoryController")
	if inventory then
		ctx.inventoryOpen = inventory.Open == true
		ctx.placing = inventory.Placing ~= nil
		ctx.aimValid = if inventory.Placing ~= nil and type(inventory.AimValid) == "boolean" then inventory.AimValid else nil
	end
	local itemRank, itemSlot, toolRank, toolSlot, bag = hotbarTargets(hint == "PlaceFloorItem")
	ctx.slotKey = if itemRank and input ~= "Gamepad" then tostring(itemRank) else nil
	ctx.toolKey = if toolRank then tostring(toolRank) else nil
	if itemRank and input == "Gamepad" then
		ctx.slotKey = nil
	end
	local held = heldTool(HELD_INCOME_ATTRIBUTE)
	local income = if held then held:GetAttribute(HELD_INCOME_ATTRIBUTE) else nil
	ctx.heldIncome = if type(income) == "number" then income else nil
	if hint == "CollectCash" then
		ctx.padReady = padReady(target)
	end
	ctx.onTreadmill = localPlayer:GetAttribute("TrainingMachine") == "Treadmill"
	local speed = localPlayer:GetAttribute("ShownSpeed")
	ctx.speed = if type(speed) == "number" then speed else nil
	local cash = localPlayer:GetAttribute("Cash")
	ctx.cash = if type(cash) == "number" then cash else nil
	ctx.toolPrice, ctx.toolName = toolInfo()
	local gui = playerGui()
	local shopScreen = if gui then gui:FindFirstChild(SHOP_SCREEN) else nil
	ctx.shopOpen = shopScreen ~= nil and shopScreen:IsA("ScreenGui") and (shopScreen :: ScreenGui).Enabled
	if Workspace:GetAttribute("NightPhase") == "Night" then
		local endsAt = Workspace:GetAttribute("NightPhaseEndsAt")
		ctx.nightLeft = if type(endsAt) == "number" then endsAt - now() else nil
	end

	local result = TutorialV4.Resolve(ctx)
	if step <= 0 and clock < batTipUntil then
		result = TutorialV4.Resolve(({ step = 0, input = input } :: any) :: TutorialV4.Context)
		result.Key = "BatTip"
		result.Text = V4.Texts.BatTip
		result.Sub = V4.Subs.BatTip
	end
	-- Aide graduée (section 14) : le temps sans progrès se compte par consigne ; une consigne neuve repart de zéro.
	if result.Key ~= idleKey then
		idleKey = result.Key
		idleSince = clock
	end
	lastGuide = result

	-- Ligne d'objectif.
	local hidden = covered() or result.Text == ""
	local objective = resolveObjective(not hidden)
	if objective then
		if objective.gui.Enabled ~= not hidden then
			objective.gui.Enabled = not hidden
		end
		setText(objective.label, result.Text)
		setText(objective.sub, result.Sub)
		setVisible(objective.check, clock < checkUntil)
		setVisible(objective.progress, result.Progress ~= nil)
		setFill(objective.fill, result.Progress)
		-- Jauge vers l'arme : BB_TutorialGoal de Clément au-dessus de la cible (sinon du joueur), sinon celle du repli.
		local goalAt = if target then target + Vector3.new(0, 4, 0) elseif root then root.Position + Vector3.new(0, 4, 0) else nil
		local onBoard = updateGoalBoard(result.Goal and not hidden, goalAt, ctx.cash or 0, ctx.toolPrice or 0, result.GoalProgress, ctx.toolName or "")
		setVisible(objective.goal, result.Goal and not onBoard)
		if result.Goal and not onBoard then
			setText(objective.amount, `${math.floor(ctx.cash or 0)} / ${math.floor(ctx.toolPrice or 0)}`)
			setFill(objective.goalFill, result.GoalProgress)
			setText(objective.nextLabel, TutorialV4.Fill(V4.Subs.Next, { tool = ctx.toolName or "" }))
		end
		-- Indicateur de bord : la cible hors du champ (pas sur un élément d'écran, pas pendant une attente imposée).
		local edge = objective.edge
		local camera = Workspace.CurrentCamera
		local ex, ey, angle = nil, nil, nil
		if target and camera and result.Gestures and result.Gui == nil then
			local projected = camera:WorldToViewportPoint(target)
			ex, ey, angle = TutorialV4.EdgePoint(projected.X, projected.Y, projected.Z, camera.ViewportSize.X, camera.ViewportSize.Y)
		end
		edgeShown = ex ~= nil
		if edge then
			setVisible(edge, edgeShown)
			if ex and ey and angle then
				edge.Position = UDim2.fromScale(ex, ey)
				edge.Rotation = angle
			end
		end
		fallbackShown = objective.fallback and not hidden
	end

	-- Élément d'écran visé (Focus de TutorialController) : poings, objet de la barre, sac.
	local guiTarget: GuiObject? = nil
	if result.Gui == "Tool" then
		guiTarget = toolSlot
	elseif result.Gui == "Item" then
		guiTarget = itemSlot
	elseif result.Gui == "Bag" then
		guiTarget = bag
	end
	local controller = sibling("TutorialController")
	if controller and type(controller.SetGuiTarget) == "function" then
		pcall(controller.SetGuiTarget, guiTarget)
	end

	-- Démonstration du geste : sur l'élément d'écran visé, sinon au milieu de l'écran, hors des zones du joystick et du saut.
	local demo = if result.Gestures and not hidden then result.Demo else nil
	local gesture = resolveGesture(demo ~= nil)
	if gesture then
		if gesture.gui.Enabled ~= (demo ~= nil) then
			gesture.gui.Enabled = demo ~= nil
		end
		for name, object in gesture.demos do
			setVisible(object, name == demo)
		end
		local shownDemo = if demo then gesture.demos[demo] else nil
		if shownDemo and demo then
			local camera = Workspace.CurrentCamera
			local viewport = if camera then camera.ViewportSize else Vector2.new(1, 1)
			local x, y = 0.5, 0.55
			if guiTarget and viewport.X > 0 and viewport.Y > 0 then
				local center = guiTarget.AbsolutePosition + guiTarget.AbsoluteSize / 2
				x, y = center.X / viewport.X, (center.Y - guiTarget.AbsoluteSize.Y) / viewport.Y
			end
			x, y = TutorialV4.SafePosition(x, y)
			local bob = if reducedMotion() then 0 else 0.015 * math.abs(math.sin(clock * math.pi / 0.6))
			shownDemo.Position = UDim2.fromScale(x, y - bob)
		end
	end

	-- Coins dorés sur la cible du monde ; cadenas de l'antivol ; enseigne de sa boutique.
	if result.Corners and target and not hidden then
		showCorners(worldObject, target, result.Pulse)
	else
		hideCorners()
	end
	updateLock(if result.Lock ~= nil then worldObject else nil, result.Lock)
	updateShopSign(step >= 4 and step <= 7 and not ctx.insideShop and not hidden)
end

function TutorialV4Controller.GetState(): { [string]: any }
	local guide = lastGuide
	return {
		On = on(),
		Key = if guide then guide.Key else nil,
		Text = if guide then guide.Text else nil,
		Sub = if guide then guide.Sub else nil,
		Gesture = if guide then guide.Gesture else nil,
		Demo = if guide then guide.Demo else nil,
		Gui = if guide then guide.Gui else nil,
		Corners = cornersShown,
		CornersFallback = cornersShown and cornersFallback,
		Input = lastInput,
		Edge = edgeShown,
		Goal = if guide then guide.Goal else false,
		Fallback = fallbackShown,
	}
end

function TutorialV4Controller.Start()
	if not Tutorial.Enabled then
		return
	end
	ProximityPromptService.PromptShown:Connect(function(prompt: ProximityPrompt)
		shownPrompt = prompt
	end)
	ProximityPromptService.PromptHidden:Connect(function(prompt: ProximityPrompt)
		if shownPrompt == prompt then
			shownPrompt = nil
		end
	end)
	-- Maintien du colis relâché trop tôt : « KEEP HOLDING UNTIL FULL » (section 07).
	ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt: ProximityPrompt)
		if promptKind(prompt) == "OpenBox" then
			holdBegan = os.clock()
		end
	end)
	ProximityPromptService.PromptButtonHoldEnded:Connect(function(prompt: ProximityPrompt)
		local began = holdBegan
		holdBegan = nil
		if began and promptKind(prompt) == "OpenBox" and os.clock() - began < prompt.HoldDuration - 0.05 then
			releasedAt = os.clock()
		end
	end)
	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt)
		if promptKind(prompt) == "OpenBox" then
			holdBegan = nil
		end
	end)
	local elapsed = REFRESH
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed >= REFRESH then
			elapsed = 0
			local ok, err = pcall(refresh :: any)
			if not ok then
				warn(`[TutorialV4Controller] {err}`)
			end
		end
	end)
end

return TutorialV4Controller
