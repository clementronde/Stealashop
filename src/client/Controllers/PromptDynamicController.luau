--!strict
-- Invites E dynamiques (Cantin et Clément 22/12 : « que le bouton E soit dynamique comme les PV des magasins » ;
-- Features.PromptDynamic / PromptDynamicDev, lu au démarrage ; coupé : rien, les invites de Roblox comme avant).
--
-- Même comportement que la barre de PV des vitres (WindowController, L-889, Config/Shatter.OnGlass), pour toutes les
-- invites du jeu, quel que soit l'endroit qui les crée : elles passent ici, chez ce joueur, en style Custom, et ce
-- contrôleur les dessine (PromptDynamic/Look : BB_Prompt de Clément, sinon l'aspect de Roblox). Touche, maintien, portée,
-- exclusivité, Enabled et visée restent ceux du moteur ; le serveur ne change pas.
--   - Point : celui de l'objet le plus proche du joueur, rejoint en OnGlass.Smooth s. L'objet : le colis du rayon pour un
--     ShelfSlot_xx, le modèle d'un objet ou d'un colis (OBJECT_ATTRIBUTES), sinon la pièce qui porte l'invite. Attachment
--     posée exprès, ou objet de plus de MaxObjectSide studs : le point de l'invite (Shared/BigItemPrompt le fait déjà suivre).
--   - Taille et opacité : courbe OnGlass, sa distance maximale ramenée à la portée de l'invite (MaxActivationDistance) ;
--     jamais moins de MinHeightPx px de haut.
--   - Entrée et sortie : OnGlass.FadeIn et FadeOut.
--   - Gestes (L-996, Settings.Gestures) : le dessin grossit en entrant, s'écrase pendant le maintien, sursaute quand l'action
--     part. Échelle recalculée à chaque image, sans tween : un geste en remplace un autre depuis l'échelle du moment et
--     finit toujours à sa valeur. Invite sans maintien : Roblox n'annonce pas l'appui, seul le sursaut se joue.
--   - Écran : gardée à ScreenMargin px des bords. Clavier et manette : à côté de l'anneau « HOLD » du tuto
--     (UI_TutorialGesture, écran au-dessus du monde) au lieu d'être cachée dessous ; au doigt, elle reste sous l'anneau,
--     qui montre où appuyer.
--   - Invites d'un même objet (« Take », « Open Now », crochetage) : un seul point, une seule taille, leurs UIOffset gardés.
-- Une seule fonction par image, branchée seulement quand une invite est à l'écran.

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local BigItemPrompt = require(Shared:WaitForChild("BigItemPrompt"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local OnGlass = require(Config:WaitForChild("Shatter")).OnGlass
local Settings = require(Config:WaitForChild("PromptDynamic"))
local PlayerSettings = require(Config:WaitForChild("Settings"))
local Look = require(script.Parent:WaitForChild("PromptDynamic"):WaitForChild("Look"))

type Gesture = { From: number?, To: number, Time: number, Style: Enum.EasingStyle, Direction: Enum.EasingDirection }
local Gestures: { Enter: Gesture, Press: Gesture, Release: Gesture, Done: Gesture } = Settings.Gestures :: any
local ENTER_FROM = Settings.Gestures.Enter.From

local SWITCH = "PromptDynamic"
local GUI_NAME = "ProximityPrompts" -- le ScreenGui des invites de Roblox (CoreScripts/ProximityPrompt.lua), partagé
local AIM_NAME = "BB_Prompt_Aim" -- notre Attachment local de Workspace.Terrain
local SHELF_BOX_TAG = "ShelfBox" -- StoreHeistService
local SHELF_SLOT = "^ShelfSlot_"
local OBJECT_ATTRIBUTES = { "ItemId", "ItemUid", "DropId", "BoxRarity" } -- objet ou colis (DisplayService, UnboxService, BatService…)
local GESTURE_SCREENS = { "UI_TutorialGesture", "TutorialGestureV0" } -- TutorialV4Controller
local GESTURE_HANDS = { "Hand", "HandClick", "Cursor" }
local PRESS_TIME = 0.2 -- s, comme l'invite de Roblox
local RELEASE_TIME = 0.5 -- s : l'anneau revient à zéro, comme l'invite de Roblox

type Entry = {
	View: Look.View,
	Prompt: ProximityPrompt,
	Parent: Instance?,
	Group: Group,
	Closing: boolean,
	Fired: boolean, -- déclenchée, touche encore tenue : cachée comme celle de Roblox
	Holding: boolean,
	HoldTime: number,
	From: number, -- progression au relâchement
	Released: number, -- s depuis le relâchement
	Progress: number,
	Press: number,
	Fade: number,
	Scale: number, -- échelle du dessin (gestes)
	Gesture: Gesture, -- le geste en cours, ou le dernier fini
	GestureFrom: number,
	GestureAt: number, -- s depuis son départ
	Down: boolean, -- doigt ou clic posé sur l'invite
	Dirty: boolean,
	Connections: { RBXScriptConnection },
}
type Group = {
	Key: Instance,
	Object: Instance?,
	Anchor: Attachment,
	Point: Vector3?, -- point montré
	Shift: Vector2?, -- écart à l'écran (bords, anneau du tuto), px vers la droite et vers le bas
	Scale: number,
	Alpha: number,
	Rel: CFrame?, -- boîte du modèle dans le repère de son pivot
	Size: Vector3?,
	ReadIn: number,
	Entries: { Entry },
}
type Rect = { X0: number, Y0: number, X1: number, Y1: number }

local localPlayer = Players.LocalPlayer
local entries: { [ProximityPrompt]: Entry } = {}
local groups: { [Instance]: Group } = {}
local stepper: RBXScriptConnection? = nil

local PromptDynamicController = {}

-- Objet et point ------------------------------------------------------------------------------------------

local function rootPosition(): Vector3?
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root.Position else nil
end

-- Le point de l'invite pour le moteur : d'ici se mesure sa portée.
local function promptPosition(prompt: ProximityPrompt): Vector3?
	local parent = prompt.Parent
	if parent == nil then
		return nil
	elseif parent:IsA("Attachment") then
		return parent.WorldPosition
	elseif parent:IsA("BasePart") then
		return parent.Position
	elseif parent:IsA("Model") then
		local primary = parent.PrimaryPart
		return if primary then primary.Position else parent:GetPivot().Position
	end
	return nil
end

local function objectOf(prompt: ProximityPrompt): Instance?
	local parent = prompt.Parent
	if parent == nil then
		return nil
	end
	if parent:IsA("Attachment") and string.find(parent.Name, SHELF_SLOT) then
		local best: Instance? = nil
		local bestDistance = Settings.ShelfMatchDistance
		for _, box in CollectionService:GetTagged(SHELF_BOX_TAG) do
			if box:IsA("Model") and box:IsDescendantOf(Workspace) then
				local distance = (box:GetPivot().Position - parent.WorldPosition).Magnitude
				if distance <= bestDistance then
					best, bestDistance = box, distance
				end
			end
		end
		return best
	end
	local current: Instance? = parent
	while current ~= nil and current ~= Workspace do
		if current:IsA("Model") then
			for _, name in OBJECT_ATTRIBUTES do
				if current:GetAttribute(name) ~= nil then
					return current
				end
			end
		end
		current = current.Parent
	end
	return if parent:IsA("BasePart") or parent:IsA("Model") then parent else nil
end

-- Boîte de l'objet du groupe ; nil : sans objet, retiré du monde, ou trop grand pour y promener l'invite.
local function boxOf(group: Group, dt: number): (CFrame?, Vector3?)
	local object = group.Object
	if object == nil or not object:IsDescendantOf(Workspace) then
		return nil, nil
	end
	local cf: CFrame?, size: Vector3? = nil, nil
	if object:IsA("BasePart") then
		cf, size = object.CFrame, object.Size
	elseif object:IsA("Model") then
		group.ReadIn -= dt
		if group.ReadIn <= 0 then
			group.ReadIn = Settings.BoxRefresh
			local box, extent = object:GetBoundingBox()
			group.Rel, group.Size = object:GetPivot():ToObjectSpace(box), extent
		end
		local rel = group.Rel
		if rel then
			cf, size = object:GetPivot() * rel, group.Size
		end
	end
	if size == nil or math.max(size.X, size.Y, size.Z) > Settings.MaxObjectSide then
		return nil, nil
	end
	return cf, size
end

-- Taille et opacité à `distance` studs d'une invite de portée `range` : la courbe de la barre de PV (Shatter.OnGlass).
local function distanceCurve(distance: number, range: number): (number, number)
	local d = distance * OnGlass.DistFar / math.max(range, 1e-3)
	if d <= OnGlass.DistFull then
		return 1, 1
	elseif d <= OnGlass.DistMid then
		local k = (d - OnGlass.DistFull) / (OnGlass.DistMid - OnGlass.DistFull)
		return 1 + (OnGlass.ScaleMid - 1) * k, 1 + (OnGlass.AlphaMid - 1) * k
	end
	local k = math.min((d - OnGlass.DistMid) / (OnGlass.DistFar - OnGlass.DistMid), 1)
	return OnGlass.ScaleMid + (OnGlass.ScaleFar - OnGlass.ScaleMid) * k, OnGlass.AlphaMid + (OnGlass.AlphaFar - OnGlass.AlphaMid) * k
end

-- Écran ---------------------------------------------------------------------------------------------------

-- L'anneau « HOLD » du tuto et sa main, en px de la vue ; nil s'il n'est pas montré.
local function tutorialRing(inset: Vector2): Rect?
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return nil
	end
	for _, name in GESTURE_SCREENS do
		local screen = playerGui:FindFirstChild(name)
		if screen and screen:IsA("ScreenGui") and screen.Enabled then
			local ring = screen:FindFirstChild("HoldRing", true)
			if ring and ring:IsA("GuiObject") and ring.Visible then
				local from = ring.AbsolutePosition + inset
				local to = from + ring.AbsoluteSize
				local rect = { X0 = from.X, Y0 = from.Y, X1 = to.X, Y1 = to.Y }
				for _, handName in GESTURE_HANDS do
					local hand = screen:FindFirstChild(handName, true)
					if hand and hand:IsA("GuiObject") and hand.Visible then
						local a = hand.AbsolutePosition + inset
						local b = a + hand.AbsoluteSize
						rect = { X0 = math.min(rect.X0, a.X), Y0 = math.min(rect.Y0, a.Y), X1 = math.max(rect.X1, b.X), Y1 = math.max(rect.Y1, b.Y) }
					end
				end
				return rect
			end
		end
	end
	return nil
end

-- Console (L-980) : marges télé de Controllers/UI/HudDevice, relues à chaque invite montrée ; (0, 0) ailleurs ou sans lui (banc).
local tv = Vector2.new(0, 0)
local function readTv()
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("HudDevice") else nil
	if module and module:IsA("ModuleScript") then
		local ok, api = pcall(require, module)
		if ok and type(api) == "table" and type((api :: any).TvMargin) == "function" then
			tv = (api :: any).TvMargin()
		end
	end
end

-- Écart à donner au rectangle `rect` des invites du groupe : à côté de l'anneau, puis dans l'écran.
local function shiftFor(rect: Rect, ring: Rect?, view: Vector2, top: number): Vector2
	local gap = Settings.TutorialGap
	local marginX, marginY = math.max(Settings.ScreenMargin, tv.X), math.max(Settings.ScreenMargin, tv.Y - top)
	local dx, dy = 0, 0
	if ring and rect.X0 < ring.X1 + gap and rect.X1 > ring.X0 - gap and rect.Y0 < ring.Y1 + gap and rect.Y1 > ring.Y0 - gap then
		dy = ring.Y0 - gap - rect.Y1 -- au-dessus de l'anneau
		if rect.Y0 + dy < top + marginY then
			dy = ring.Y1 + gap - rect.Y0 -- pas la place : au-dessous
		end
	end
	-- Plus large que l'écran : le bord gauche (la touche) reste visible.
	dx = math.min(dx, view.X - marginX - rect.X1)
	dx = math.max(dx, marginX - rect.X0)
	dy = math.min(dy, view.Y - math.max(Settings.ScreenMargin, tv.Y) - rect.Y1)
	dy = math.max(dy, top + marginY - rect.Y0)
	return Vector2.new(dx, dy)
end

-- Groupes et invites --------------------------------------------------------------------------------------

local function leaveGroup(entry: Entry)
	local group = entry.Group
	local at = table.find(group.Entries, entry)
	if at then
		table.remove(group.Entries, at)
	end
	if #group.Entries == 0 and groups[group.Key] == group then
		groups[group.Key] = nil
		group.Anchor:Destroy()
	end
end

local function groupFor(prompt: ProximityPrompt): Group
	local object = objectOf(prompt)
	local key: Instance = object or prompt.Parent or prompt
	local existing = groups[key]
	if existing then
		return existing
	end
	local anchor = Instance.new("Attachment")
	anchor.Name = AIM_NAME
	anchor.Parent = Workspace.Terrain -- Terrain au centre du monde : Position = point du monde
	local created: Group = {
		Key = key,
		Object = object,
		Anchor = anchor,
		Point = nil,
		Shift = nil,
		Scale = 1,
		Alpha = 1,
		Rel = nil,
		Size = nil,
		ReadIn = 0,
		Entries = {},
	}
	groups[key] = created
	return created
end

local function joinGroup(entry: Entry, group: Group)
	entry.Group = group
	entry.Parent = entry.Prompt.Parent
	table.insert(group.Entries, entry)
	entry.View.Gui.Adornee = group.Anchor
end

local function release(entry: Entry)
	if entry.Down then
		entry.Down = false
		entry.Prompt:InputHoldEnd()
	end
end

local function play(entry: Entry, gesture: Gesture)
	entry.Gesture = gesture
	entry.GestureFrom = gesture.From or entry.Scale
	entry.GestureAt = 0
end

-- Fin de l'appui : seulement si l'invite est écrasée. Après une action partie, le sursaut continue (ordre des deux
-- événements sans importance).
local function unpress(entry: Entry)
	if entry.Gesture == Gestures.Press then
		play(entry, Gestures.Release)
	end
end

-- Invite cachée par le moteur ou détruite : plus d'appui possible, elle s'efface.
local function close(entry: Entry)
	if entry.Closing then
		return
	end
	entry.Closing = true
	for _, connection in entry.Connections do
		connection:Disconnect()
	end
	table.clear(entry.Connections)
	release(entry)
	if entry.Holding then
		entry.Holding = false
		entry.From, entry.Released = entry.Progress, 0
	end
	unpress(entry)
	local hit = entry.View.Hit
	if hit then
		hit:Destroy()
		entry.View.Hit = nil
		entry.View.Gui.Active = false
	end
end

local function remove(entry: Entry)
	close(entry)
	if entries[entry.Prompt] == entry then
		entries[entry.Prompt] = nil
	end
	leaveGroup(entry)
	entry.View.Gui:Destroy()
end

local function stepGroup(group: Group, dt: number, root: Vector3?, camera: Camera?, inset: Vector2)
	-- Taille et opacité du groupe : celles de son invite la plus proche ; en sortie, les dernières.
	local scale, alpha, rest = 0, 0, nil :: Vector3?
	local touch = false
	for _, entry in group.Entries do
		touch = touch or entry.View.InputType == Enum.ProximityPromptInputType.Touch
		if not entry.Closing then
			local at = promptPosition(entry.Prompt)
			if at then
				rest = rest or at
				local s, a = 1, 1
				if root then
					s, a = distanceCurve((root - at).Magnitude, entry.Prompt.MaxActivationDistance)
				end
				scale, alpha = math.max(scale, s), math.max(alpha, a)
			end
		end
	end
	if scale > 0 then
		group.Scale, group.Alpha = scale, alpha
	end
	if rest then
		local target: Vector3 = rest
		local cf, size = boxOf(group, dt)
		if cf and size and root then
			target = BigItemPrompt.ClosestPoint(root, cf, size)
		end
		local shown = group.Point
		local point = if shown then shown:Lerp(target, 1 - math.exp(-3 * dt / OnGlass.Smooth)) else target
		group.Point = point
		group.Anchor.Position = point
	end
	-- Rectangle des invites du groupe autour du point, en px (Y vers le bas).
	local rect: Rect? = nil
	local offsets: { Vector2 } = {}
	for index, entry in group.Entries do
		local view = entry.View
		local s = math.max(group.Scale, Settings.MinHeightPx / view.BaseHeight)
		Look.Layout(view, s)
		-- UIOffset est en px d'une invite de 72 px de haut (Roblox), Y vers le haut.
		local offset = entry.Prompt.UIOffset * (view.Height / 72)
		offsets[index] = offset
		local w, h = view.Width / 2, view.Height / 2
		local r = rect or { X0 = math.huge, Y0 = math.huge, X1 = -math.huge, Y1 = -math.huge }
		rect = {
			X0 = math.min(r.X0, offset.X - w),
			Y0 = math.min(r.Y0, -offset.Y - h),
			X1 = math.max(r.X1, offset.X + w),
			Y1 = math.max(r.Y1, -offset.Y + h),
		}
	end
	local wanted = Vector2.zero
	local point = group.Point
	if camera and point and rect then
		local at = camera:WorldToViewportPoint(point)
		if at.Z > 0 then
			local placed = { X0 = rect.X0 + at.X, Y0 = rect.Y0 + at.Y, X1 = rect.X1 + at.X, Y1 = rect.Y1 + at.Y }
			wanted = shiftFor(placed, if touch then nil else tutorialRing(inset), camera.ViewportSize, inset.Y)
		end
	end
	local before = group.Shift
	local shift = if before then before:Lerp(wanted, 1 - math.exp(-3 * dt / OnGlass.Smooth)) else wanted
	group.Shift = shift
	for index, entry in group.Entries do
		local view = entry.View
		view.Gui.SizeOffset = Vector2.new((offsets[index].X + shift.X) / view.Width, (offsets[index].Y - shift.Y) / view.Height)
	end
end

local function stepEntry(entry: Entry, dt: number)
	-- Lue avant d'avancer : la première image d'un geste montre sa valeur de départ (× 1,15), même à 30 images par seconde.
	local gesture = entry.Gesture
	if entry.GestureAt >= gesture.Time or PlayerSettings.UltraPerf(localPlayer) then -- ULTRA PERFORMANCE (Cantin 25/12) : sans geste
		entry.Scale = gesture.To
	else
		local k = TweenService:GetValue(entry.GestureAt / gesture.Time, gesture.Style, gesture.Direction)
		entry.Scale = entry.GestureFrom + (gesture.To - entry.GestureFrom) * k
		entry.GestureAt += dt
	end
	if entry.Holding then
		entry.HoldTime += dt
		entry.Progress = math.min(entry.HoldTime / math.max(entry.Prompt.HoldDuration, 1e-3), 1)
		entry.Press = math.min(entry.Press + dt / PRESS_TIME, 1)
	else
		entry.Released += dt
		local left = 1 - math.min(entry.Released / RELEASE_TIME, 1)
		entry.Progress = entry.From * left * left
		entry.Press = math.max(entry.Press - dt / PRESS_TIME, 0)
	end
	if entry.Closing or entry.Fired then
		entry.Fade = math.max(entry.Fade - dt / OnGlass.FadeOut, 0)
	else
		entry.Fade = math.min(entry.Fade + dt / OnGlass.FadeIn, 1)
	end
end

local function step(dt: number)
	local root = rootPosition()
	local camera = Workspace.CurrentCamera
	local inset = GuiService:GetGuiInset()
	for _, entry in table.clone(entries) do
		stepEntry(entry, dt)
		if entry.Closing and entry.Fade <= 0 then
			remove(entry)
			continue
		end
		if entry.Dirty and not entry.Closing then
			entry.Dirty = false
			Look.Refresh(entry.View)
			if entry.Prompt.Parent ~= entry.Parent and entry.Prompt.Parent ~= nil then
				leaveGroup(entry) -- invite posée sur un autre objet
				joinGroup(entry, groupFor(entry.Prompt))
			end
		end
	end
	for _, group in groups do
		stepGroup(group, dt, root, camera, inset)
		for _, entry in group.Entries do
			Look.Paint(entry.View, group.Alpha * entry.Fade, entry.Progress, entry.Press, entry.Scale)
		end
	end
	if next(entries) == nil and stepper then
		stepper:Disconnect()
		stepper = nil
	end
end

-- Modèle de Clément, s'il est posé et utilisable (Action), sinon nil : la V0.
local function template(): BillboardGui?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local ui = if assets then assets:FindFirstChild("UI") else nil
	local found = if ui then ui:FindFirstChild(Settings.Asset, true) else nil
	if found and found:IsA("BillboardGui") then
		local action = found:FindFirstChild("Action", true)
		if action and action:IsA("TextLabel") then
			return found
		end
	end
	return nil
end

local function screenGui(): ScreenGui?
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return nil
	end
	local found = playerGui:FindFirstChild(GUI_NAME)
	if found and found:IsA("ScreenGui") then
		return found
	end
	local created = Instance.new("ScreenGui") -- comme celui de Roblox, qui reprend celui-ci s'il existe
	created.Name = GUI_NAME
	created.ResetOnSpawn = false
	created.IgnoreGuiInset = true
	created.Parent = playerGui
	return created
end

local function show(prompt: ProximityPrompt, inputType: Enum.ProximityPromptInputType)
	local gui = screenGui()
	if prompt.Style ~= Enum.ProximityPromptStyle.Custom or gui == nil then
		return -- dessinée par Roblox
	end
	readTv()
	local old = entries[prompt]
	local view = Look.Build(prompt, inputType, template())
	local group = groupFor(prompt)
	local entry: Entry = {
		View = view,
		Prompt = prompt,
		Parent = prompt.Parent,
		Group = group,
		Closing = false,
		Fired = false,
		Holding = false,
		HoldTime = 0,
		From = 0,
		Released = 0,
		Progress = 0,
		Press = 0,
		Fade = 0,
		Scale = ENTER_FROM,
		Gesture = Gestures.Enter,
		GestureFrom = ENTER_FROM,
		GestureAt = 0,
		Down = false,
		Dirty = false,
		Connections = {},
	}
	joinGroup(entry, group)
	if old then
		entry.Fade = old.Fade -- montrée de nouveau pendant sa sortie, ou autre manette : sans clignoter
		entry.Scale, entry.GestureFrom = old.Scale, old.Scale -- ni regrossir : elle finit d'où elle en est
		remove(old)
	end
	entries[prompt] = entry
	local function on(signal: any, fn: (...any) -> ())
		local connection: RBXScriptConnection = signal:Connect(fn)
		table.insert(entry.Connections, connection)
	end
	on(prompt.PromptButtonHoldBegan, function()
		entry.Holding = true
		entry.HoldTime = 0
		play(entry, Gestures.Press)
	end)
	on(prompt.PromptButtonHoldEnded, function()
		entry.Holding = false
		entry.From, entry.Released = entry.Progress, 0
		unpress(entry)
	end)
	on(prompt.Triggered, function()
		entry.Fired = true
		play(entry, Gestures.Done)
	end)
	on(prompt.TriggerEnded, function()
		entry.Fired = false
	end)
	on(prompt.Changed, function()
		entry.Dirty = true
	end)
	on(prompt.AncestryChanged, function()
		entry.Dirty = true
	end)
	on(prompt.Destroying, function()
		close(entry)
	end)
	local hit = view.Hit
	if hit then
		local function press(input: InputObject): boolean
			return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
		end
		on(hit.InputBegan, function(input: InputObject)
			if press(input) and input.UserInputState ~= Enum.UserInputState.Change and not entry.Down then
				entry.Down = true
				prompt:InputHoldBegin()
			end
		end)
		on(hit.InputEnded, function(input: InputObject)
			if press(input) then
				release(entry)
			end
		end)
	end
	Look.Paint(view, 0, 0, 0, entry.Scale)
	view.Gui.Parent = gui
	if stepper == nil then
		stepper = RunService.RenderStepped:Connect(step)
	end
end

local function adopt(instance: Instance)
	if instance:IsA("ProximityPrompt") and instance.Style == Enum.ProximityPromptStyle.Default then
		instance.Style = Enum.ProximityPromptStyle.Custom -- chez ce joueur seulement
	end
end

function PromptDynamicController.Start()
	if not LiveFeatures.On(SWITCH) then
		return
	end
	ProximityPromptService.PromptShown:Connect(show)
	ProximityPromptService.PromptHidden:Connect(function(prompt: ProximityPrompt)
		local entry = entries[prompt]
		if entry then
			close(entry)
		end
	end)
	Workspace.DescendantAdded:Connect(adopt)
	-- Lot perf-client (22/12, ClientScanQuery) : recherche par le moteur ; PerfLite absent : toute la map, comme avant.
	local okScan, scanned = pcall(function(): any
		return (require((Shared :: any):FindFirstChild("PerfLite")) :: any).Scan("ProximityPrompt")
	end)
	for _, descendant in (if okScan and type(scanned) == "table" then scanned else Workspace:GetDescendants()) :: { Instance } do
		adopt(descendant)
	end
end

return PromptDynamicController
