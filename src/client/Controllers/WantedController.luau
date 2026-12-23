--!strict
-- WantedController (client ; Cantin 21/12, lancé le 22/12 ; Features.WantedList / WantedListDev) : remplit l'écran « WANTED » de
-- Clément, PlayerGui/UI_Wanted, avec les intrus présents dans la boutique du joueur local. Le serveur décide tout (WantedService,
-- remote Wanted) ; ce contrôleur n'envoie rien.
--   - Une copie de List.Template par intrus : Avatar (vignette Roblox du joueur), PlayerName (son nom affiché), Holding montré
--     s'il porte un objet volé ici, avec l'icône de cet objet (ItemIcon) et son revenu (ItemRate, le même que
--     l'alerte de vol : le revenu de base du catalogue), Cross cachée.
--   - Holding montré : l'affiche prend la taille et les places larges de Clément (attributs WideSize et WidePosition), sinon
--     NormalSize et NormalPosition.
--   - Toutes les affiches ne tiennent pas dans List : celles des porteurs d'abord, puis l'ordre d'arrivée ; les autres sont
--     comptées par List.More (« +2 »).
--   - Intrus sorti : Cross montrée d'un coup de tampon (Motion.Pop), la ligne part CROSS_TIME s après. Revenu avant : la croix
--     s'enlève et la ligne reste.
--   - Écran allumé seulement s'il reste une ligne. Un film d'ouverture le masque comme le reste du HUD (UI/HudMask, qui cache
--     tout écran hors de sa liste) ; il revient à la fin avec les intrus du moment.
--   - Sans l'écran : rien, aucun repli. Écran arrivé plus tard ou recopié (ResetOnSpawn) : rempli aussitôt.
--   - Pendant l'alerte de vol (UI_TheftAlert, 23/12), List descend sous son bandeau, qui restait en partie caché ; si elle devait
--     passer le milieu de l'écran, elle attend la fin de l'alerte. Revu toutes les PLACE_TICK s, seulement avec un intrus.
-- Le code n'écrit que Enabled, la hauteur de List, les copies, leur LayoutOrder et ces éléments. UI_TheftAlert n'est pas touché
-- (TheftAlertController). Interrupteur coupé : rien n'est branché.
--
-- API (client ; banc, barre de commande) :
--   WantedController.GetState() -> { { UserId: number, Name: string, Holding: boolean, Crossed: boolean } }   ordre d'arrivée

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Format = require(Shared:WaitForChild("Format"))
local Formulas = require(Shared:WaitForChild("Config"):WaitForChild("Formulas"))
local Icons = require(Shared:WaitForChild("Contract"):WaitForChild("Icons"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local HudMask = require(script.Parent:WaitForChild("UI"):WaitForChild("HudMask"))
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))

local SCREEN_NAME = "UI_Wanted"
local CROSS_TIME = 2.5 -- s, V0 : croix rouge visible avant que la ligne parte
local STAMP_FROM = 1.8 -- V0 : la croix arrive 1,8 fois trop grande et se pose, comme un tampon
local STAMP_INFO = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In) -- V0

local ALERT_SCREEN = "UI_TheftAlert"
local ALERT_BANNER = "Banner"
local ALERT_GAP = 6 -- px, V0 : entre le bandeau de l'alerte et les affiches (l'écart entre deux affiches de Clément)
local PLACE_TICK = 0.1 -- s

type Entry = {
	UserId: number,
	Name: string,
	Holding: boolean,
	ItemId: string?, -- objet qu'il porte, gardé après sa sortie (croix)
	Crossed: boolean,
	Order: number,
	Visit: number, -- change à chaque retour : une sortie annulée ne retire pas la ligne
	Row: GuiObject?,
}

local WantedController = {}

local localPlayer = Players.LocalPlayer
local entries: { [number]: Entry } = {}
local counter = 0
local screen: ScreenGui? = nil
local avatars: { [number]: string } = {} -- vignettes déjà reçues
local homes: { [GuiObject]: UDim2? } = setmetatable({}, { __mode = "k" }) :: any -- place de List posée par Clément
local waiting = false -- pas de place sous l'alerte de vol : les affiches attendent
local placing = false

local function setVisible(row: Instance, name: string, on: boolean): GuiObject?
	local object = Find.path(row, name)
	if object and object:IsA("GuiObject") then
		object.Visible = on
		return object
	end
	return nil
end

local function setAvatar(row: Instance, userId: number)
	local image = Find.path(row, "Avatar")
	if image == nil or not image:IsA("ImageLabel") then
		return
	end
	local known = avatars[userId]
	if known then
		image.Image = known
		return
	end
	task.spawn(function()
		local ok, url = pcall(function(): string
			return (Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150))
		end)
		if ok and type(url) == "string" and url ~= "" then
			avatars[userId] = url
			image.Image = url
		end
	end)
end

-- « $X/s » de l'objet, comme l'alerte de vol (TheftAlertController) ; nil s'il est inconnu.
local function rateOf(itemId: string): string?
	local ok, income = pcall(function(): number
		return Formulas.RoundIncome(Formulas.ItemIncome(itemId))
	end)
	return if ok then `{Format.money(income)}/s` else nil
end

-- L'objet porté, et l'affiche large ou normale de Clément.
local function paintHolding(row: GuiObject, entry: Entry)
	setVisible(row, "Holding", entry.Holding)
	local holding = Find.path(row, "Holding")
	local itemId = entry.ItemId
	if holding and entry.Holding and itemId then
		local texture = Icons.get(itemId)
		local icon = setVisible(holding, "ItemIcon", texture ~= nil)
		if icon and icon:IsA("ImageLabel") then
			icon.Image = texture or ""
		end
		local text = rateOf(itemId)
		setVisible(holding, "RatePill", text ~= nil)
		local rate = setVisible(holding, "ItemRate", text ~= nil)
		if rate and rate:IsA("TextLabel") and text then
			rate.Text = text
		end
	end
	local shape = if entry.Holding then "Wide" else "Normal"
	local size = row:GetAttribute(`{shape}Size`)
	if typeof(size) == "UDim2" then
		row.Size = size
	end
	for _, child in row:GetChildren() do
		local place = child:GetAttribute(`{shape}Position`)
		if child:IsA("GuiObject") and typeof(place) == "UDim2" then
			child.Position = place
		end
	end
end

-- Affiches qui tiennent dans List, « +N » pour les autres (List.More). Leur largeur est en part de la hauteur de List.
local function fit()
	local gui = screen
	local list = if gui then Find.path(gui, "List") else nil
	if list == nil or not list:IsA("GuiObject") then
		return
	end
	local rows: { Entry } = {}
	for _, entry in entries do
		if entry.Row then
			table.insert(rows, entry)
		end
	end
	table.sort(rows, function(a: Entry, b: Entry): boolean
		if a.Holding ~= b.Holding then
			return a.Holding
		end
		return a.Order < b.Order
	end)
	local more = Find.path(list, "More")
	local layout = list:FindFirstChildOfClass("UIListLayout")
	local gap = if layout then layout.Padding.Offset else 0
	local room, height = list.AbsoluteSize.X, list.AbsoluteSize.Y
	local function widthOf(object: GuiObject): number
		return object.Size.X.Scale * height + gap
	end
	local total = 0
	for _, entry in rows do
		total += widthOf(entry.Row :: GuiObject)
	end
	local known = more ~= nil and more:IsA("GuiObject") and room > 0 and height > 0 -- écran pas encore mesuré : toutes
	local overflow = known and total - gap > room
	local left = if overflow then room - widthOf(more :: GuiObject) else math.huge
	local hidden = 0
	for _, entry in rows do
		local row = entry.Row :: GuiObject
		left -= widthOf(row)
		row.Visible = left + gap >= 0 and hidden == 0
		if not row.Visible then
			hidden += 1
		end
	end
	if more and more:IsA("GuiObject") then
		more.Visible = hidden > 0
		local label = Find.path(more, "Label")
		if label and label:IsA("TextLabel") then
			label.Text = `+{hidden}`
		end
	end
end

-- Met la ligne de `entry` à jour, créée au besoin dans l'écran branché.
local function paint(entry: Entry)
	local gui = screen
	local template = if gui then Find.path(gui, "List.Template") else nil
	if template == nil or not template:IsA("GuiObject") then
		return
	end
	local row = entry.Row
	if row == nil then
		local copy = template:Clone()
		copy.Name = `Wanted_{entry.UserId}`
		copy.LayoutOrder = entry.Order
		local label = Find.path(copy, "PlayerName")
		if label and label:IsA("TextLabel") then
			label.Text = entry.Name
		end
		setAvatar(copy, entry.UserId)
		copy.Visible = true
		copy.Parent = template.Parent
		entry.Row = copy
		row = copy
	end
	paintHolding(row :: GuiObject, entry)
	setVisible(row :: GuiObject, "Cross", entry.Crossed)
end

-- Bas du bandeau de l'alerte de vol à l'écran (px), taille au repos ; nil : pas d'alerte ; -1 : il s'ouvre ou se ferme.
local function alertBottom(): number?
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local gui = if playerGui then playerGui:FindFirstChild(ALERT_SCREEN) else nil
	local banner = if gui then Find.path(gui, ALERT_BANNER) else nil
	if gui == nil or not gui:IsA("ScreenGui") or not gui.Enabled or banner == nil or not banner:IsA("GuiObject") or not banner.Visible then
		return nil
	end
	local scale = banner:FindFirstChildOfClass("UIScale") -- UI/Motion, le temps de son entrée
	local factor = if scale then scale.Scale else 1
	return if factor < 0.5 then -1 else banner.AbsolutePosition.Y + banner.AbsoluteSize.Y / factor
end

-- Place de List : celle de Clément, ou sous l'alerte de vol ; met `waiting` si elle passerait le milieu de l'écran.
local function place()
	local gui = screen
	local list = if gui then Find.path(gui, "List") else nil
	if gui == nil or list == nil or not list:IsA("GuiObject") then
		return
	end
	local home = homes[list] or list.Position
	homes[list] = home
	local bottom = alertBottom()
	if bottom == nil then
		waiting = false
		list.Position = home
	elseif bottom >= 0 then
		local height = gui.AbsoluteSize.Y
		local y = math.max(home.Y.Scale * height + home.Y.Offset, bottom - gui.AbsolutePosition.Y + ALERT_GAP)
		waiting = y + list.AbsoluteSize.Y > height / 2
		list.Position = UDim2.new(home.X.Scale, home.X.Offset, 0, y)
	end
end

local function refreshScreen()
	local gui = screen
	if gui == nil then
		return
	end
	place()
	HudMask.SetShown(gui, next(entries) ~= nil and not waiting)
	fit()
	if next(entries) ~= nil and not placing then
		placing = true
		task.spawn(function()
			while next(entries) ~= nil do
				task.wait(PLACE_TICK)
				local shown = screen
				place()
				if shown and shown == screen then
					HudMask.SetShown(shown, next(entries) ~= nil and not waiting)
				end
			end
			placing = false
		end)
	end
end

-- Branche l'écran `gui` (premier, ou copie neuve) : modèle caché, lignes refaites.
local function bind(gui: Instance)
	if gui.Name ~= SCREEN_NAME or not gui:IsA("ScreenGui") or gui == screen then
		return
	end
	screen = gui
	setVisible(gui, "List.Template", false)
	for _, entry in entries do
		entry.Row = nil
		paint(entry)
	end
	refreshScreen()
	local list = Find.path(gui, "List")
	if list and list:IsA("GuiObject") then
		list:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit) -- écran allumé et mesuré, ou tourné
	end
end

local function remove(entry: Entry)
	entries[entry.UserId] = nil
	local row = entry.Row
	if row then
		row:Destroy()
	end
	refreshScreen()
end

local function onWanted(userId: number, name: string, inside: boolean, holding: boolean, itemId: string?)
	local found: Entry? = entries[userId]
	if inside then
		local current: Entry
		if found then
			current = found
		else
			counter += 1
			current = { UserId = userId, Name = name, Holding = holding, Crossed = false, Order = counter, Visit = 0 } :: Entry
			entries[userId] = current
		end
		if current.Crossed then
			current.Crossed = false
			current.Visit += 1
		end
		current.Holding = holding
		current.ItemId = itemId
		paint(current)
		refreshScreen()
		return
	end
	if found == nil or found.Crossed then
		return
	end
	local entry: Entry = found
	entry.Crossed = true
	entry.Holding = holding
	if itemId then -- déposé ou parti : le serveur ne sait plus lequel, celui d'avant reste
		entry.ItemId = itemId
	end
	paint(entry)
	fit()
	local cross = if entry.Row then Find.path(entry.Row, "Cross") else nil
	if cross and cross:IsA("GuiObject") then
		Motion.Pop(cross, STAMP_FROM, STAMP_INFO)
	end
	local visit = entry.Visit
	task.delay(CROSS_TIME, function()
		if entries[userId] == entry and entry.Crossed and entry.Visit == visit then
			remove(entry)
		end
	end)
end

function WantedController.GetState(): { { UserId: number, Name: string, Holding: boolean, Crossed: boolean } }
	local list: { Entry } = {}
	for _, entry in entries do
		table.insert(list, entry)
	end
	table.sort(list, function(a: Entry, b: Entry): boolean
		return a.Order < b.Order
	end)
	local out = {}
	for _, entry in list do
		table.insert(out, { UserId = entry.UserId, Name = entry.Name, Holding = entry.Holding, Crossed = entry.Crossed })
	end
	return out
end

function WantedController.Start()
	if not LiveFeatures.On("WantedList") then
		return
	end
	local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	Net.Client.Wanted:Connect(onWanted)
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(bind)
	local present = playerGui:FindFirstChild(SCREEN_NAME)
	if present then
		bind(present)
	end
end

return WantedController
