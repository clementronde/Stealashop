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
--   - L-1045 (Clément 24/12, Features.WantedFade, lu quand l'écran arrive) : la croix posée, l'affiche reste FADE_CROSS_TIME s, puis
--     descend d'un quart de sa hauteur en devenant transparente (LEAVE_TIME s) ; sa place reste prise jusque-là, puis les autres
--     glissent et celles du « +N » grossissent depuis leur milieu (GLIDE_TIME s). Pour glisser, les affiches sont placées ici, au
--     même endroit que le UIListLayout de Clément, retiré de la copie du joueur. Revenu pendant la sortie : une affiche normale.
--   - L-1045 (Features.TopBannerOrder, UI/TopSpace) : les affiches attendent la fin de l'entrée de zone, à la même place, et se
--     tiennent sous la rangée des événements (sur PC, elle descend plus bas que la place de Clément).
--   - L-1050 points 1 et 5 (Clément 25/12, Features.RobbedOneDisplay, relu à chaque fois) : croix seulement pour un voleur frappé à
--     la batte pendant qu'il est dedans (attribut BatStun de BatService, le même que le son du coup) ; sorti sans coup, avec ou
--     sans objet, son affiche part sans croix. Tant que l'alerte de vol est là, aucune affiche : ses noms suffisent
--     (TheftAlertController) ; après elle, une affiche barrée se montre tout de suite, les autres ALERT_REST s plus tard.
-- Le code n'écrit que Enabled, la hauteur de List, les copies, leur LayoutOrder et ces éléments. UI_TheftAlert n'est pas touché
-- (TheftAlertController). Interrupteur coupé : rien n'est branché.
--
-- API (client ; banc, barre de commande) :
--   WantedController.GetState() -> { { UserId: number, Name: string, Holding: boolean, Crossed: boolean } }   ordre d'arrivée

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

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
-- L-1045 (WantedFade) : durées proposées par Clément, à régler en jeu ; courbes V0.
local FADE_CROSS_TIME = 1.2
local LEAVE_TIME = 0.35
local LEAVE_DROP = 0.25 -- part de la hauteur de l'affiche
local LEAVE_INFO = TweenInfo.new(LEAVE_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local GLIDE_TIME = 0.25
local GLIDE_INFO = TweenInfo.new(GLIDE_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local ALERT_SCREEN = "UI_TheftAlert"
local ALERT_BANNER = "Banner"
local ALERT_GAP = 6 -- px, V0 : entre le bandeau de l'alerte et les affiches (l'écart entre deux affiches de Clément)
local PLACE_TICK = 0.1 -- s
-- L-1050 (RobbedOneDisplay)
local STUN_ATTRIBUTE = "BatStun" -- BatService, posé à chaque coup de batte réussi
local ALERT_REST = 0.5 -- s, V0 : le temps que le serveur annonce la sortie du dernier voleur, un peu après la fin de l'alerte

type Entry = {
	UserId: number,
	Name: string,
	Holding: boolean,
	ItemId: string?, -- objet qu'il porte, gardé après sa sortie (croix)
	Crossed: boolean,
	Order: number,
	Visit: number, -- change à chaque retour : une sortie annulée ne retire pas la ligne
	Row: GuiObject?, -- son affiche ; pendant sa sortie (WantedFade), le cadre qui garde sa place
	Leaving: boolean?,
	Hit: boolean?, -- frappé à la batte pendant qu'il est dedans
	HitLink: RBXScriptConnection?,
}

local WantedController = {}

local localPlayer = Players.LocalPlayer
local entries: { [number]: Entry } = {}
local counter = 0
local screen: ScreenGui? = nil
local avatars: { [number]: string } = {} -- vignettes déjà reçues
local homes: { [GuiObject]: UDim2? } = setmetatable({}, { __mode = "k" }) :: any -- place de List posée par Clément
local waiting = false -- pas de place sous l'alerte de vol : les affiches attendent
local alertAt = -math.huge -- RobbedOneDisplay : os.clock() où l'alerte de vol était là, ou allait arriver
local placing = false
local fading = false -- WantedFade, pour l'écran branché
local spacing = 0 -- px entre deux affiches (UIListLayout de Clément)
local goals: { [GuiObject]: UDim2? } = setmetatable({}, { __mode = "k" }) :: any -- WantedFade : place de chaque affiche montrée
local glides: { [GuiObject]: Tween? } = setmetatable({}, { __mode = "k" }) :: any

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

-- WantedFade : `object` à sa place, `x` px à droite du milieu de List. glide : déjà là, il y glisse ; sinon il grossit sur place.
local function put(object: GuiObject, x: number, glide: boolean)
	local goal, before = UDim2.new(0.5, x, 0.5, 0), goals[object]
	if before == goal then
		return -- déjà là, ou en train d'y glisser
	end
	goals[object] = goal
	local running = glides[object]
	glides[object] = nil
	if running then
		running:Cancel()
	end
	if glide and before and not Motion.IsReduced() then
		local tween = TweenService:Create(object, GLIDE_INFO, { Position = goal })
		glides[object] = tween
		tween:Play()
		return
	end
	object.Position = goal
	if glide and before == nil then
		Motion.Pop(object, 0, GLIDE_INFO)
	end
end

-- WantedFade : les affiches montrées côte à côte au milieu de List, puis « +N ».
local function arrange(rows: { Entry }, more: Instance?, widthOf: (GuiObject) -> number, glide: boolean)
	local list: { GuiObject } = {}
	table.sort(rows, function(a: Entry, b: Entry): boolean
		return a.Order < b.Order
	end)
	for _, entry in rows do
		table.insert(list, entry.Row :: GuiObject)
	end
	if more and more:IsA("GuiObject") then
		more.AnchorPoint = Vector2.new(0.5, 0.5)
		table.insert(list, more)
	end
	local total = 0
	for _, object in list do
		total += if object.Visible then widthOf(object) else 0
	end
	local x = -(total - spacing) / 2
	for _, object in list do
		if object.Visible then
			local width = widthOf(object)
			put(object, x + (width - spacing) / 2, glide)
			x += width
		else
			goals[object] = nil
		end
	end
end

-- Affiches qui tiennent dans List, « +N » pour les autres (List.More). Leur largeur est en part de la hauteur de List.
-- glide (WantedFade) : une place vient de se libérer.
local function fit(glide: boolean?)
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
	local gap = if layout then layout.Padding.Offset else spacing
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
	if fading then
		arrange(rows, more, widthOf, glide == true)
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
		if fading then
			copy.AnchorPoint = Vector2.new(0.5, 0.5)
		end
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

local function oneDisplay(): boolean
	return LiveFeatures.On("RobbedOneDisplay")
end

-- RobbedOneDisplay : l'alerte de vol est là (`bottom` : son bandeau, pas encore refermé), ou vient de partir.
local function alertCovers(bottom: number?): boolean
	local module = script.Parent:FindFirstChild("TheftAlertController")
	local ok, on = pcall(function(): any
		return (require(module :: any) :: any).IsShown()
	end)
	if bottom ~= nil or (ok and on == true) then
		alertAt = os.clock()
		return true
	end
	for _, entry in entries do
		if entry.Crossed then
			return false
		end
	end
	return os.clock() - alertAt < ALERT_REST
end

-- L-1045 (UI/TopSpace ; coupé ou absent d'un banc : faux, nil) : l'entrée de zone est à l'écran, à la même place ; px de l'écran
-- entier sous la rangée des événements (attribut posé par EventTop/Under), plus haute que la place de Clément sur PC.
local function above(): (boolean, number?)
	local ok, zone, row = pcall(function(): (boolean, any)
		local space = require((script.Parent :: any).UI:FindFirstChild("TopSpace")) :: any
		return space.Banner() == "Zone", if space.OrderOn() then localPlayer:GetAttribute("EventTopBottom") else nil
	end)
	return ok and zone, if ok and type(row) == "number" then row else nil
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
	if oneDisplay() and alertCovers(bottom) then
		waiting = true
	elseif bottom == nil then
		local zone, row = above()
		waiting = zone
		local lower = row and gui.IgnoreGuiInset and row > home.Y.Scale * gui.AbsoluteSize.Y + home.Y.Offset
		list.Position = if lower then UDim2.new(home.X.Scale, home.X.Offset, 0, row) else home
	elseif bottom >= 0 then
		local height = gui.AbsoluteSize.Y
		local y = math.max(home.Y.Scale * height + home.Y.Offset, bottom - gui.AbsolutePosition.Y + ALERT_GAP)
		waiting = y + list.AbsoluteSize.Y > height / 2
		list.Position = UDim2.new(home.X.Scale, home.X.Offset, 0, y)
	end
end

local function placeAndShow()
	local gui = screen
	if gui then
		place()
		HudMask.SetShown(gui, next(entries) ~= nil and not waiting)
	end
end

local function refreshScreen(glide: boolean?)
	if screen == nil then
		return
	end
	placeAndShow()
	fit(glide)
	if next(entries) ~= nil and not placing then
		placing = true
		task.spawn(function()
			while next(entries) ~= nil do
				task.wait(PLACE_TICK)
				placeAndShow()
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
	local list = Find.path(gui, "List")
	fading = LiveFeatures.On("WantedFade")
	local layout = if fading and list then list:FindFirstChildOfClass("UIListLayout") else nil
	if layout then
		spacing = layout.Padding.Offset
		layout:Destroy()
	end
	for _, entry in entries do
		entry.Row = nil
		paint(entry)
	end
	refreshScreen()
	if list and list:IsA("GuiObject") then
		list:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			fit() -- écran allumé et mesuré, ou tourné
		end)
	end
end

local function remove(entry: Entry)
	entries[entry.UserId] = nil
	if entry.HitLink then
		entry.HitLink:Disconnect()
	end
	local row = entry.Row
	if row then
		row:Destroy()
	end
	refreshScreen(true)
end

-- WantedFade : l'affiche barrée descend en devenant transparente, dans un CanvasGroup plus grand qu'elle (il coupe ce qui dépasse) ;
-- un cadre vide de sa taille garde sa place jusqu'à remove. Comptée dans « +N » : rien à montrer.
local function fadeAway(entry: Entry)
	local row = entry.Row
	entry.Leaving = true
	if row == nil or not row.Visible or row.Size.X.Scale <= 0 then
		return
	end
	local holder = Instance.new("Frame")
	holder.Name, holder.LayoutOrder, holder.ZIndex = row.Name, row.LayoutOrder, row.ZIndex
	holder.BackgroundTransparency = 1
	holder.AnchorPoint, holder.Position = row.AnchorPoint, row.Position
	holder.Size, holder.SizeConstraint = row.Size, row.SizeConstraint
	local wide = row.Size.X.Scale -- en part de la hauteur de List, comme `fit`
	local group = Instance.new("CanvasGroup")
	group.BackgroundTransparency = 1
	group.AnchorPoint, group.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	group.Size = UDim2.fromScale((wide + 1) / wide, 2) -- une demi-hauteur de chaque côté
	group.Parent = holder
	holder.Parent = row.Parent
	local goal, running = goals[row], glides[row]
	if running then
		running:Cancel()
	end
	goals[row], glides[row] = nil, nil
	row.SizeConstraint = Enum.SizeConstraint.RelativeXY
	row.Position, row.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(wide / (wide + 1), 0.5)
	row.Parent = group
	entry.Row = holder
	goals[holder] = goal
	if running and goal then -- elle glissait encore : la place finit son chemin
		local tween = TweenService:Create(holder, GLIDE_INFO, { Position = goal })
		glides[holder] = tween
		tween:Play()
	end
	TweenService:Create(group, LEAVE_INFO, { GroupTransparency = 1 }):Play()
	TweenService:Create(row, LEAVE_INFO, { Position = UDim2.fromScale(0.5, 0.5 + LEAVE_DROP / 2) }):Play()
end

-- RobbedOneDisplay : retient le coup de batte reçu par `entry`.
local function watchHit(entry: Entry)
	local player = Players:GetPlayerByUserId(entry.UserId)
	if player then
		entry.HitLink = player:GetAttributeChangedSignal(STUN_ATTRIBUTE):Connect(function()
			if player:GetAttribute(STUN_ATTRIBUTE) ~= nil then
				entry.Hit = true
			end
		end)
	end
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
			watchHit(current)
			alertAt = os.clock() -- l'alerte arrive en même temps que lui, parfois juste après : pas d'affiche avant elle
		end
		if current.Crossed or current.Leaving then
			current.Crossed = false
			current.Hit = nil
			current.Visit += 1
			if current.Leaving then -- revenu pendant la sortie : une affiche neuve, à la même place
				current.Leaving = false
				if current.Row then
					current.Row:Destroy()
					current.Row = nil
				end
			end
		end
		current.Holding = holding
		current.ItemId = itemId
		paint(current)
		refreshScreen()
		return
	end
	if found == nil or found.Crossed or found.Leaving then
		return
	end
	local entry: Entry = found
	if oneDisplay() and not entry.Hit then
		if not fading or Motion.IsReduced() then
			remove(entry)
			return
		end
		fadeAway(entry)
		local before = entry.Visit
		task.delay(LEAVE_TIME, function()
			if entries[userId] == entry and entry.Visit == before then
				remove(entry)
			end
		end)
		return
	end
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
	local function still(): boolean
		return entries[userId] == entry and entry.Crossed and entry.Visit == visit
	end
	if fading and not Motion.IsReduced() then
		task.delay(FADE_CROSS_TIME, function()
			if still() then
				fadeAway(entry)
			end
		end)
		task.delay(FADE_CROSS_TIME + LEAVE_TIME, function()
			if still() then
				remove(entry)
			end
		end)
		return
	end
	task.delay(CROSS_TIME, function()
		if still() then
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
