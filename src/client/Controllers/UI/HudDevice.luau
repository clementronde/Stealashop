--!strict
-- HudDevice (client ; L-1005, Cantin 22/12 ; Features.HudPerDevice / …Dev, HidePlayerList / …Dev) : les places du HUD par
-- appareil validées par Clément (docs/claude/notes/2026-12-22_hud_par_appareil.md ; pose : tools/clement/hud_v2_pose_2026-12-22.luau).
-- Module d'aide des contrôleurs (sous-dossier UI : le Loader ne le démarre pas). HudController lui passe UI_HUD,
-- HotbarController UI_Hotbar ; valeurs dans Config/Hud.PerDevice.
--   - Rien ne bouge tant que la pose n'est pas faite : elle se reconnaît à l'attribut PhonePosition de UI_HUD.BottomLeft.
--   - Tactile (téléphone et tablette) : BottomLeft, DropButton et NightCountdown prennent leur attribut PhonePosition (et
--     PhoneAnchorPoint) ; « +$/s » (Income) remonte sur la ligne de la vitesse. Compteurs tout en bas (5 px, validé par
--     Clément le 24/12) : « +$/s » passe à droite de FriendBoost, et DROP au-dessus des bonus.
--   - Téléphone (petit côté sous SmallSide) : cases de la barre d'objets et « Night in » réduits.
--   - Console : ce que la pose met au bord de l'écran rentre dans les marges télé de L-980.
--   - PC : rien, la pose suffit.
-- Appareil changé en route (clavier branché, fenêtre redimensionnée) : les valeurs de Clément sont remises, puis celles du
-- nouvel appareil. « Tactile » = la règle de HudController et HotbarController (TouchEnabled sans clavier) : la même partout,
-- sinon les colonnes, le nombre de cases et les places ne seraient plus d'accord.
--
-- L-1053 (Clément 25/12, Features.TopAnnounceV4) : au téléphone, « Night in » laisse le coin bas droit à l'icône des événements et passe
-- au-dessus d'elle (EventTopController l'allume avec l'écran neuf de Clément) ; les deux restent à gauche du bouton de saut de Roblox,
-- lu là où il est vraiment.
--
-- API (client) :
--   HudDevice.EventCorner(on: boolean)          « Night in » à la place de Config/Hud.PerDevice.Night.Corner, ou à celle d'avant
--   HudDevice.EventCell(cell: Cell) -> Cell     place de cette icône : `cell` est la sienne sur l'écran de Clément ; au téléphone, celle
--                                               de Config/EventTop.V4.Corner. Rendue sans toucher ni le bouton de saut, ni « Night
--                                               in », avec le nombre de cases avant la barre d'outils
--   HudDevice.Bind(gui: ScreenGui)              branche UI_HUD ou UI_Hotbar et pose les places de l'appareil
--   HudDevice.Ready() -> boolean                interrupteur allumé et pose faite
--   HudDevice.Kind() -> string                  "Phone", "Tablet", "Console" ou "Pc"
--   HudDevice.TvMargin() -> Vector2             console (Features.GamepadSupport) : px à laisser au bord de l'écran entier, à gauche et
--                                               à droite (X), en haut et en bas (Y) ; ailleurs (0, 0)
--   HudDevice.HidePlayerList()                  cache la liste des joueurs de Roblox ; réessaie chaque seconde, une minute au plus

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local HudConfig = require(Shared:WaitForChild("Config"):WaitForChild("Hud"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))

local PER = HudConfig.PerDevice
local POSITION, ANCHOR = HudConfig.NightPhone.PositionAttribute, HudConfig.NightPhone.AnchorAttribute
local HUD, HOTBAR = "UI_HUD", "UI_Hotbar"
local RETRY, TRIES = 1, 60 -- HidePlayerList : s entre deux essais, essais au plus

-- Px de l'écran (AbsolutePosition). Under : ce que l'icône a sous elle (son temps) ; Cells : cases de cette taille, elle comprise ;
-- Phone : Size et la place viennent de Config, pas de l'écran de Clément.
export type Cell = { Right: number, Bottom: number, Size: number, Gap: number, Under: number, Cells: number, Phone: boolean }

local HudDevice = {}

local eventCorner = false -- L-1053
local screens: { [string]: ScreenGui } = {}
local undo: { () -> () } = {} -- remet les valeurs de Clément, de la dernière écrite à la première

local function isTouch(): boolean
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

-- Console : IsTenFootInterface, vrai seulement sur une vraie console. Dans Studio, l'écran console du Device Simulator compte aussi
-- (grand écran), pour que les marges télé s'y voient ; jamais dans le jeu publié.
local function onTv(): boolean
	if GuiService:IsTenFootInterface() then
		return true
	end
	local ok, large = pcall(function(): boolean
		return game:GetService("RunService"):IsStudio() and (GuiService :: any).ViewportDisplaySize == (Enum :: any).DisplaySize.Large
	end)
	return ok and large == true
end

function HudDevice.Kind(): string
	if isTouch() then
		local camera = Workspace.CurrentCamera
		local size = if camera then camera.ViewportSize else Vector2.new(0, 0)
		return if math.min(size.X, size.Y) < PER.SmallSide then "Phone" else "Tablet"
	end
	return if onTv() then "Console" else "Pc"
end

local function set(object: Instance, property: string, value: any)
	local before = (object :: any)[property]
	table.insert(undo, function()
		(object :: any)[property] = before
	end)
	;(object :: any)[property] = value
end

local function guiObject(gui: Instance?, path: string): GuiObject?
	local found = if gui then Find.path(gui, path) else nil
	return if found and found:IsA("GuiObject") then found else nil
end

function HudDevice.Ready(): boolean
	local counters = if LiveFeatures.On("HudPerDevice") then guiObject(screens[HUD], "BottomLeft") else nil
	return counters ~= nil and typeof(counters:GetAttribute(POSITION)) == "UDim2"
end

local function placeForTouch(object: GuiObject?)
	if object == nil then
		return
	end
	local position, anchor = object:GetAttribute(POSITION), object:GetAttribute(ANCHOR)
	if typeof(position) == "UDim2" then
		set(object, "Position", position)
	end
	if typeof(anchor) == "Vector2" then
		set(object, "AnchorPoint", anchor)
	end
end

local function fromTop(gui: ScreenGui, y: UDim): number
	return y.Scale * gui.AbsoluteSize.Y + y.Offset
end

-- « +$/s » sort de la liste de CashRow dans un cadre à lui, qui grossit donc depuis son centre (L-1025). Compteurs hauts : le
-- cadre garde sa place dans la liste, le texte est sur la ligne de la vitesse. Compteurs bas : il y couvrirait la première
-- case, le cadre va au bout des bonus (la liste de BottomRow le met à droite du dernier montré).
local function placeIncome(income: GuiObject?, bonuses: GuiObject?, lowSize: { X: number, Y: number }?)
	if income == nil then
		return
	end
	local home = income.Parent
	local slot = Instance.new("Frame")
	slot.Name = "IncomeSlot"
	slot.BackgroundTransparency = 1
	local low = bonuses ~= nil and lowSize ~= nil
	slot.Size = if lowSize and low then UDim2.fromScale(lowSize.X, lowSize.Y) else income.Size
	slot.LayoutOrder = if low then PER.IncomeOrder else income.LayoutOrder
	slot.Parent = if low then bonuses else home
	table.insert(undo, function()
		if income.Parent == slot then -- sinon l'écran a été détruit
			income.Parent = home
		end
		slot:Destroy()
	end)
	income.Parent = slot
	set(income, "Size", UDim2.fromScale(1, 1))
	set(income, "Position", UDim2.fromScale(0, if low then 0 else -PER.IncomeRaise))
end

-- Compteurs bas : DROP au-dessus de la ligne des bonus, sauf si la place de Clément est déjà plus haute.
local function raiseDrop(gui: ScreenGui, drop: GuiObject?, counters: GuiObject, lift: { Scale: number, Offset: number })
	if drop == nil then
		return
	end
	local x, bottom = drop.Position.X, counters.Position.Y
	local y = UDim.new(bottom.Scale - lift.Scale, bottom.Offset - lift.Offset)
	if fromTop(gui, drop.Position.Y) > fromTop(gui, y) then
		set(drop, "Position", UDim2.new(x.Scale, x.Offset, y.Scale, y.Offset))
	end
end

type Box = { Left: number, Top: number, Right: number, Bottom: number }
local function boxOf(object: Instance?): Box?
	if object == nil or not object:IsA("GuiObject") or object.AbsoluteSize.X <= 0 then
		return nil
	end
	local at, size = object.AbsolutePosition, object.AbsoluteSize
	return { Left = at.X, Top = at.Y, Right = at.X + size.X, Bottom = at.Y + size.Y }
end

-- Bouton de saut de Roblox (PlayerScripts : TouchGui) ; nil : pas là, ou pas encore.
local function jumpButton(): Instance?
	local player = game:GetService("Players").LocalPlayer
	local playerGui = if player then player:FindFirstChild("PlayerGui") else nil
	local touch = if playerGui then playerGui:FindFirstChild("TouchGui") else nil
	return if touch then touch:FindFirstChild("JumpButton", true) else nil
end

local function shrinkNight(night: GuiObject?)
	if night == nil or not night:IsA("TextLabel") then
		return
	end
	local label: TextLabel = night
	local small = PER.Night
	local x, y = small.OffsetX, small.OffsetY
	if eventCorner then
		local jump = boxOf(jumpButton())
		local right = screens[HUD].AbsolutePosition.X + screens[HUD].AbsoluteSize.X
		x, y = small.Corner.OffsetX, small.Corner.OffsetY
		if jump then
			x = math.min(x, jump.Left - small.Corner.JumpGap - right)
		end
	end
	local ratio, limit = label:FindFirstChildOfClass("UIAspectRatioConstraint"), label:FindFirstChildOfClass("UISizeConstraint")
	if ratio then
		set(ratio, "AspectRatio", small.Width / small.Height)
	end
	if limit then
		set(limit, "MinSize", Vector2.new(small.Width, small.Height))
	end
	local padding = label:FindFirstChildOfClass("UIPadding")
	if padding then
		for _, side in { "PaddingTop", "PaddingBottom", "PaddingLeft", "PaddingRight" } do
			set(padding, side, UDim.new(0, 0))
		end
	end
	set(label, "Size", UDim2.fromOffset(small.Width, small.Height))
	set(label, "Position", UDim2.new(1, x, 1, y))
	set(label, "TextScaled", false)
	set(label, "TextWrapped", false)
	set(label, "TextSize", small.TextSize)
	set(label, "TextXAlignment", Enum.TextXAlignment.Right)
	local band = guiObject(label, "Band")
	if band then
		set(band, "Position", UDim2.fromScale(band.Position.X.Scale, (1 - small.BandHeight) / 2))
		set(band, "Size", UDim2.fromScale(band.Size.X.Scale, small.BandHeight))
	end
	local moon = guiObject(label, "MoonIcon")
	if moon then
		local function beside(): UDim2
			return UDim2.new(1, -label.TextBounds.X - small.MoonGap, 0.5, 0)
		end
		set(moon, "AnchorPoint", Vector2.new(1, 0.5))
		set(moon, "Size", UDim2.fromOffset(small.Moon, small.Moon))
		set(moon, "Position", beside())
		local connection = label:GetPropertyChangedSignal("TextBounds"):Connect(function()
			moon.Position = beside()
		end)
		table.insert(undo, function()
			connection:Disconnect()
		end)
	end
end

local function shrinkHotbar(bar: GuiObject?)
	if bar == nil then
		return
	end
	local small = PER.Hotbar
	local limit, list = bar:FindFirstChildOfClass("UISizeConstraint"), bar:FindFirstChildOfClass("UIListLayout")
	if limit then
		set(limit, "MinSize", Vector2.new(limit.MinSize.X, small.Cell))
	end
	if list then
		set(list, "Padding", UDim.new(0, small.Gap))
	end
	-- Les cases sont des copies du Template, faites avant ou après : toutes prennent sa valeur, et la rendent.
	local function cells(value: Vector2)
		for _, cell in bar:GetChildren() do
			local touch = cell:FindFirstChildOfClass("UISizeConstraint")
			if touch and cell:IsA("GuiObject") then
				touch.MinSize = value
			end
		end
	end
	local template = bar:FindFirstChild("Template")
	local model = if template then template:FindFirstChildOfClass("UISizeConstraint") else nil
	if model then
		local before = model.MinSize
		table.insert(undo, function()
			cells(before)
		end)
		cells(Vector2.new(small.Cell, small.Cell))
	end
end

-- Cantin 23/12 (L-980) : pour ce que d'autres contrôleurs placent eux-mêmes (rangée du haut, objectif de zone, invites).
function HudDevice.TvMargin(): Vector2
	if HudDevice.Kind() ~= "Console" or not LiveFeatures.On("GamepadSupport") then
		return Vector2.zero
	end
	local full = GuiService:GetInsetArea(Enum.ScreenInsets.None)
	return Vector2.new(full.Width * PER.TvMargin, full.Height * PER.TvMargin)
end

-- Marges télé (L-980) : un élément ancré à un bord n'est jamais à moins de TvMargin de ce bord de l'écran entier.
-- Renvoie le décalage vertical fait (la barre d'objets : DROP monte avec elle).
local function insideTv(gui: ScreenGui?, object: GuiObject?): number
	if gui == nil or object == nil then
		return 0
	end
	local full = GuiService:GetInsetArea(Enum.ScreenInsets.None)
	local marginX, marginY = full.Width * PER.TvMargin, full.Height * PER.TvMargin
	local position, anchor = object.Position, object.AnchorPoint
	local x = gui.AbsolutePosition.X + position.X.Scale * gui.AbsoluteSize.X + position.X.Offset
	local y = gui.AbsolutePosition.Y + position.Y.Scale * gui.AbsoluteSize.Y + position.Y.Offset
	local dx = if anchor.X == 0
		then math.max(full.Min.X + marginX - x, 0)
		elseif anchor.X == 1 then math.min(full.Max.X - marginX - x, 0)
		else 0
	local dy = if anchor.Y == 0
		then math.max(full.Min.Y + marginY - y, 0)
		elseif anchor.Y == 1 then math.min(full.Max.Y - marginY - y, 0)
		else 0
	if dx ~= 0 or dy ~= 0 then
		set(object, "Position", position + UDim2.fromOffset(dx, dy))
	end
	return dy
end

local apply: () -> () -- plus bas

-- Ce qui change l'appareil ou la place : branché une seule fois, et seulement une fois la pose faite.
local watched: { [Instance]: boolean } = {}
local function watch(object: Instance, property: string)
	if not watched[object] then
		watched[object] = true
		object:GetPropertyChangedSignal(property):Connect(function()
			apply()
		end)
	end
end

local function watchAll()
	if not watched[UserInputService] then
		watch(UserInputService, "KeyboardEnabled")
		UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(function()
			apply()
		end)
	end
	watch(Workspace, "CurrentCamera")
	local camera = Workspace.CurrentCamera
	if camera then
		watch(camera, "ViewportSize")
	end
	for _, gui in screens do
		watch(gui, "AbsoluteSize") -- vaut 0 tant que l'écran neuf n'a pas été dessiné
	end
	local jump = if eventCorner then jumpButton() else nil
	if jump then
		watch(jump, "AbsolutePosition")
	end
end

apply = function()
	for index = #undo, 1, -1 do
		undo[index]()
	end
	table.clear(undo)
	if not HudDevice.Ready() then
		return
	end
	watchAll()
	local hud, hotbar = screens[HUD], screens[HOTBAR]
	local kind = HudDevice.Kind()
	local drop, night, bar = guiObject(hud, "DropButton"), guiObject(hud, "NightCountdown"), guiObject(hotbar, "Bar")
	if kind == "Phone" or kind == "Tablet" then
		local counters = guiObject(hud, "BottomLeft") :: GuiObject -- là : Ready
		placeForTouch(counters)
		placeForTouch(drop)
		placeForTouch(night)
		local low = hud.AbsoluteSize.Y - fromTop(hud, counters.Position.Y) < PER.LowCounters
		placeIncome(guiObject(hud, "CashRow.Income"), guiObject(hud, "BottomRow"), if low then PER.IncomeLow[kind] else nil)
		if low then
			raiseDrop(hud, drop, counters, PER.DropLift[kind])
		end
		if kind == "Phone" then
			shrinkNight(night)
			shrinkHotbar(bar)
		end
	elseif kind == "Console" then
		insideTv(hud, guiObject(hud, "TopLeftRow"))
		insideTv(hud, guiObject(hud, "BottomLeft"))
		insideTv(hud, night)
		local up = insideTv(hotbar, bar)
		if drop and up ~= 0 then
			set(drop, "Position", drop.Position + UDim2.fromOffset(0, up))
		end
	end
end

local function applySafely()
	local ok, err = pcall(apply :: any) -- une erreur ici ne doit jamais empêcher le HUD de se brancher
	if not ok then
		warn(`[HudDevice] places par appareil non posées : {err}`)
	end
end

function HudDevice.Bind(gui: ScreenGui)
	screens[gui.Name] = gui
	applySafely()
end

local seesJump = false
function HudDevice.EventCorner(on: boolean)
	if eventCorner ~= on then
		eventCorner = on
		applySafely()
	end
	local player = game:GetService("Players").LocalPlayer
	local playerGui = if on and player and not seesJump then player:FindFirstChild("PlayerGui") else nil
	if playerGui then
		seesJump = true -- Roblox pose son bouton de saut après nos écrans, et le refait parfois
		playerGui.DescendantAdded:Connect(function(object: Instance)
			if eventCorner and object.Name == "JumpButton" then
				applySafely()
			end
		end)
	end
end

-- Les cases visibles de la barre d'outils : son cadre est plus large qu'elles.
local function hotbarBox(): Box?
	local bar = guiObject(screens[HOTBAR], "Bar")
	local all: Box? = nil
	local cells: { Instance } = if bar and bar.Visible and screens[HOTBAR].Enabled then bar:GetChildren() else {}
	for _, cell in cells do
		local box = if cell:IsA("GuiObject") and cell.Visible then boxOf(cell) else nil
		if box then
			local sum: Box = all or box
			all = {
				Left = math.min(sum.Left, box.Left),
				Top = math.min(sum.Top, box.Top),
				Right = math.max(sum.Right, box.Right),
				Bottom = math.max(sum.Bottom, box.Bottom),
			}
		end
	end
	return all
end

function HudDevice.EventCell(cell: Cell): Cell
	local corner = (require(Shared:WaitForChild("Config"):WaitForChild("EventTop")) :: any).V4.Corner
	local gap: number = corner.Gap
	local hud: any = screens[HUD] -- nil : UI_HUD pas encore branché
	local phone: boolean = hud ~= nil and hud.AbsoluteSize.X > 0 and HudDevice.Kind() == "Phone"
	local out: Cell = table.clone(cell)
	out.Cells, out.Phone = math.huge, phone
	if phone then
		out.Size, out.Cells = corner.Icon, corner.Cells
		out.Under = corner.Icon * (corner.PhoneTime.Height + corner.PhoneTime.Gap)
		out.Right = hud.AbsolutePosition.X + hud.AbsoluteSize.X + corner.X + corner.Icon / 2
		out.Bottom = hud.AbsolutePosition.Y + hud.AbsoluteSize.Y + corner.Y + corner.Icon / 2
	end
	local jump = boxOf(jumpButton())
	if jump and out.Right + gap > jump.Left and out.Right - out.Size < jump.Right and out.Bottom + out.Under + gap > jump.Top and out.Bottom - out.Size - gap < jump.Bottom then
		out.Right = jump.Left - gap
	end
	local label = guiObject(hud, "NightCountdown")
	-- Téléphone, places de Clément posées : « Night in » est déjà au-dessus (EventCorner).
	local night = if label and label.Visible and not (phone and HudDevice.Ready()) then boxOf(label) else nil
	if night and out.Right > night.Left and out.Right - out.Size < night.Right and out.Bottom + out.Under + gap > night.Top and out.Bottom - out.Size < night.Bottom then
		out.Bottom = night.Top - gap - out.Under
	end
	local bar = hotbarBox()
	if bar and out.Right > bar.Right and out.Bottom + gap > bar.Top and out.Bottom - out.Size - gap < bar.Bottom then
		out.Cells = math.clamp((out.Right - bar.Right - gap + out.Gap) // (out.Size + out.Gap), corner.MinCells, out.Cells)
	end
	return out
end

function HudDevice.HidePlayerList()
	task.spawn(function()
		for _ = 1, TRIES do
			if not LiveFeatures.On("HidePlayerList") then
				return
			end
			local ok, hidden = pcall(function(): boolean
				StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
				return StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList) == false
			end)
			if ok and hidden then
				return
			end
			task.wait(RETRY)
		end
		warn("[HudDevice] la liste des joueurs de Roblox n'a pas pu être cachée")
	end)
end

return HudDevice
