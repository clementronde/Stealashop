---------------------------------------------------------------- hautecran : les écrans du haut, relevés dans la place DEV le 24/12
-- (v2970, lecture seule en Edit) ; places et tailles en littéraux. SIZE : pc (1920 × 1080), tel (844 × 390). OLD : écran d'avant.
SCREEN_SIZE = if SIZE == "pc" then Vector2.new(1920, 1080) else Vector2.new(844, 390)
Workspace.CurrentCamera.ViewportSize = SCREEN_SIZE
local PC = SIZE == "pc"
for _, name in { "RarityFx", "HudMask", "Appear", "OfferGate", "TopSlot", "TopSpace" } do
	if UI_FOLDER:FindFirstChild(name) == nil and SOURCES[`client/Controllers/UI/{name}.luau`] then
		moduleScript(UI_FOLDER, name, `client/Controllers/UI/{name}.luau`)
	end
end
-- L'appareil (vrai HudDevice : banc hudappareil) : pose de Clément faite.
SOURCES["stub/HudDevice"] = `return \{ Ready = function() return true end, Kind = function() return "{if PC then "Pc" else "Phone"}" end, TvMargin = function() return \{ X = 0, Y = 0 } end, Bind = function() end, HidePlayerList = function() end }`
moduleScript(UI_FOLDER, "HudDevice", "stub/HudDevice")
SOURCES["stub/ZoneGateController"] = [==[
local G = { zone = 0, list = {} }
function G.GetZone() return G.zone end
function G.OnZoneChanged(fn) table.insert(G.list, fn) end
return G
]==]
SOURCES["stub/ChaseController"] = SOURCES["client/Controllers/ChaseController.luau"] -- le vrai, à la place de la façade d'a60
moduleScript(CONTROLLERS, "ZoneGateController", "stub/ZoneGateController")
moduleScript(folder(CONTROLLERS, "Escape"), "SecuredBanner", "client/Controllers/Escape/SecuredBanner.luau")
moduleScript(CONTROLLERS, "VfxController", "fake/VfxController.luau")
local TOP = folder(CONTROLLERS, "EventTop")
for _, name in { "Model", "Under", "View" } do moduleScript(TOP, name, `client/Controllers/EventTop/{name}.luau`) end
C = {}
for _, name in { "ChaseFeelController", "UnlockBannerController", "AnnounceController", "AdminAnnouncementController", "ZoneBannerController", "EventTopController", "TreadmillGoalController", "WantedController", "TheftAlertController", "EventBannerController" } do
	C[name] = moduleScript(CONTROLLERS, name, `client/Controllers/{name}.luau`)
end
NetServer = requireModule(ReplicatedStorage.Shared.Net.Net, "server")
local Items = requireModule(ReplicatedStorage.Shared.Config.Items, "client")
ITEM = Items.List[1]
new("Decal", { Name = "ICON_" .. ITEM.Id, Texture = "rbxassetid://ic" }, ICONS_FOLDER)

local V = Vector2.new
local function limits(object, ratio, low, high)
	if ratio then new("UIAspectRatioConstraint", { AspectRatio = ratio }, object) end
	if high then new("UISizeConstraint", { MinSize = low, MaxSize = high }, object) end
	return object
end
local function screenOf(name, enabled, inset)
	return new("ScreenGui", { Name = name, Enabled = enabled == true, ResetOnSpawn = false, IgnoreGuiInset = inset ~= false }, PLAYER_GUI)
end
local function top(name, parent, position, size, props) -- cadre ancré en haut au milieu
	local all = { Name = name, AnchorPoint = V(0.5, 0), Position = position, Size = size }
	for k, v in props or {} do all[k] = v end
	return new("Frame", all, parent)
end
local function text(name, parent, value)
	local label = new("TextLabel", { Name = name, Text = value or "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, parent)
	new("UIStroke", { Thickness = 0.1 }, label)
	return label
end
OBJ = {}

-- UI_Chase (v2969)
do
	local gui = screenOf("UI_Chase")
	local vignette = top("Vignette", gui, UDim2.new(0.5, 0, 0, 0), UDim2.new(1, 240, 0.3, 0))
	new("Frame", { Name = "Edge", Size = UDim2.new(1, 0, 0.035, 2) }, vignette)
	local edges = new("Frame", { Name = "ScreenEdges", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, gui)
	for _, side in { "Left", "Right", "Bottom" } do new("Frame", { Name = side, Size = UDim2.fromScale(0.14, 1) }, edges) end
	local run = limits(top("RunBanner", gui, UDim2.new(0.5, 0, 0, 3), UDim2.fromScale(0.26, 0.4), { BackgroundTransparency = 1 }), 2.857142925262451, V(264, 92.4), V(420, 147))
	local band = new("Frame", { Name = "Band", Size = UDim2.fromScale(0.858, 0.738) }, run)
	new("UIStroke", { Thickness = 0.02 }, band)
	new("ImageLabel", { Name = "Guard", Size = UDim2.fromScale(0.3, 0.9), BackgroundTransparency = 1 }, run)
	text("RunLabel", run, "RUN!")
	OBJ.Run = run
end
-- UI_ZoneBanner : v2970, ou l'écran d'avant (OLD : ni emblème, ni attribut)
do
	local gui = screenOf("UI_ZoneBanner")
	local banner = if OLD
		then top("Banner", gui, UDim2.new(0.5, 0, 0, 62), UDim2.fromOffset(if PC then 780 else 479, if PC then 226 else 139), { BackgroundTransparency = 1 })
		else limits(top("Banner", gui, UDim2.new(0.5, 0, 0.003, 5), UDim2.new(1, -312, 0.5, 0), { BackgroundTransparency = 1 }), 4.653061389923096, V(240, 0), V(740, 200))
	local band = new("Frame", { Name = "Band", Size = UDim2.fromScale(0.857, 0.551) }, banner)
	if not OLD then
		local body = new("Frame", { Name = "Body", Size = UDim2.fromScale(0.985, 0.889) }, band)
		new("UIGradient", { Color = ColorSequence.new("PIRATE") }, body)
		new("UIStroke", { Thickness = 0.03 }, body)
		new("ImageLabel", { Name = "ZoneIcon", Visible = false, Image = "rbxassetid://127998993868295", BackgroundTransparency = 1, Size = UDim2.fromScale(0.2, 0.9) }, banner)
		for zone = 1, 12 do
			banner:SetAttribute(`Icon_Zone{zone}`, `rbxassetid://emblem{zone}`)
			banner:SetAttribute(`Back_Zone{zone}`, ColorSequence.new(`couleur{zone}`))
		end
	end
	text("ZoneName", banner, "PIRATE PORT")
	local advice = new("Frame", { Name = "Advice", Size = UDim2.fromScale(0.831, 0.337), BackgroundTransparency = 1 }, banner)
	text("Speed", advice, "Speed 3K")
	text("Damage", advice, "Strength 2")
	text("Difficulty", banner, "Easy")
	OBJ.Zone = banner
end
-- UI_AnnounceChat : Root sous la barre de Roblox, une ligne de 345 × 32
do
	local gui = screenOf("UI_AnnounceChat", false, false)
	local root = top("Root", gui, UDim2.new(0.5, 0, 0.114, 59), UDim2.fromOffset(380, 32), { BackgroundTransparency = 1 })
	local line = new("Frame", { Name = "Line", Visible = true, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, root)
	new("ImageLabel", { Name = "Avatar" }, line)
	text("AuthorLabel", line, "x")
	text("MessageLabel", line, "x")
	OBJ.Admin = root
end
-- UI_Announce
do
	local gui = screenOf("UI_Announce", false, false)
	local banner = limits(top("Banner", gui, UDim2.new(0.5, 0, 0, 4), UDim2.fromScale(0.8, 0.12), { BackgroundTransparency = 1 }), 20, V(460, 32), V(1100, 80))
	text("Message", banner)
	text("Detail", banner)
	new("ImageLabel", { Name = "Icon", Image = "" }, banner)
	OBJ.Announce = banner
	local big = new("Frame", { Name = "BigAnnounce", Visible = false, Position = UDim2.new(0.155, 0, 0, 8), Size = UDim2.fromOffset(112, 86) }, gui)
	new("ImageLabel", { Name = "RarityBack" }, big)
	for _, name in { "Message", "Detail", "ItemName", "Income", "Weight", "Rarity" } do text(name, big) end
	OBJ.Big = big
end
-- UI_TheftAlert, UI_Escape.SecuredBanner, UI_NextPurchase.Banner
do
	local gui = screenOf("UI_TheftAlert")
	local banner = limits(top("Banner", gui, UDim2.new(0.5, 0, 0.01, 0), UDim2.fromScale(0.365, 0.261), { BackgroundTransparency = 1 }), 3.5483899116516113, V(0, 0), V(486.6, 137.1))
	text("ThiefName", banner)
	text("ItemName", banner)
	new("ImageLabel", { Name = "Arrow", Size = UDim2.fromOffset(20, 20) }, banner)
	OBJ.Theft = banner
	local escape = makeEscape()
	escape.IgnoreGuiInset = true
	new("Frame", { Name = "Veil", Visible = true }, escape)
	new("Frame", { Name = "Card", Visible = true }, escape)
	new("Frame", { Name = "SecuredFx", Visible = false }, escape)
	local secured = limits(top("SecuredBanner", escape, UDim2.new(0.5, 0, 0.038, 0), UDim2.fromScale(0.322, 0.185), { Visible = false }), 3.777777671813965, V(272, 72), V(490, 130))
	text("ItemName", secured)
	text("Rarity", secured)
	text("Income", secured)
	OBJ.Secured = secured
	local offer = screenOf("UI_NextPurchase", true)
	local card = top("Banner", offer, UDim2.fromOffset(if PC then 960 else 422, if PC then 20 else 25), UDim2.fromOffset(if PC then 609 else 351, if PC then 166 else 96), { Visible = false })
	for _, name in { "Title", "ItemName", "Price" } do text(name, card) end
	new("ImageLabel", { Name = "PriceIcon" }, card)
	new("ImageLabel", { Name = "Icon", Image = "" }, card)
	new("TextButton", { Name = "BuyButton" }, card)
	new("TextButton", { Name = "CloseButton" }, card)
	OBJ.Offer = card
end
-- UI_HUD (HeistTimer) et BB_TreadmillGoal (barre vers la zone suivante, à sa taille du modèle)
do
	local hud = makeHud()
	hud.IgnoreGuiInset = false
	local timer = hud.HeistTimer
	timer.Position, timer.Size = UDim2.new(0.5, 0, 0.094, 0), UDim2.fromOffset(if PC then 171 else 90, if PC then 80 else 42)
	OBJ.Timer = timer
	local model = new("BillboardGui", { Name = "BB_TreadmillGoal", Size = UDim2.fromOffset(352, 107), Enabled = false }, ASSETS.UI)
	text("Title", model, "ZONE 2")
	local panel = new("Frame", { Name = "Panel", Size = UDim2.fromScale(1, 1) }, model)
	text("Goal", panel, "3K SPEED")
	text("Hint", panel, "SPEED REQUIRED")
	local progress = new("Frame", { Name = "Progress", Size = UDim2.fromScale(0.9, 0.2) }, panel)
	new("Frame", { Name = "Fill", Size = UDim2.fromScale(0.5, 1) }, progress)
end
-- UI_Wanted
do
	local gui = screenOf("UI_Wanted")
	local list = limits(top("List", gui, UDim2.new(0.5, 0, 0, 62), UDim2.fromScale(1, 0.221), { BackgroundTransparency = 1 }), nil, V(0, 86), V(1e9, 129))
	new("UIListLayout", { Padding = { Scale = 0, Offset = 6 } }, list)
	local card = new("Frame", { Name = "Template", Visible = true, BackgroundTransparency = 1, SizeConstraint = Enum.SizeConstraint.RelativeYY, Size = UDim2.fromScale(0.848837197, 1) }, list)
	card:SetAttribute("NormalSize", UDim2.fromScale(0.848837197, 1))
	card:SetAttribute("WideSize", UDim2.fromScale(1.72093022, 1))
	new("ImageLabel", { Name = "Avatar" }, card)
	text("PlayerName", card, "PLAYER")
	new("Frame", { Name = "Holding", Visible = false }, card)
	new("ImageLabel", { Name = "Cross", Visible = false, AnchorPoint = V(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }, card)
	local more = new("Frame", { Name = "More", Visible = false, LayoutOrder = 999, SizeConstraint = Enum.SizeConstraint.RelativeYY, Size = UDim2.fromScale(0.419, 0.349) }, list)
	text("Label", more)
	OBJ.Wanted = list
end
-- UI_EventBanner (fourgon : la place du dessin validé, tout en haut)
do
	local gui = screenOf("UI_EventBanner")
	local banner = top("Banner", gui, UDim2.new(0.5, 0, 0, 5), UDim2.fromOffset(if PC then 640 else 420, if PC then 130 else 90))
	for _, name in { "Title", "Effect", "Timer" } do text(name, banner) end
	OBJ.Van = banner
end
-- UI_EventTop : l'écran relevé pour le banc eventtop
do
	Instance = InstanceAPI
	ECRAN()
	local gui = buildScreen()
	gui.IgnoreGuiInset = true
	gui:Clone().Parent = StarterGuiStub
	gui.Parent = PLAYER_GUI
	OBJ.Row = gui.Row
	EVENT_TOP = gui
end
