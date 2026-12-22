--!nocheck
-- L-801, L-337, L-456 (2 et 3), L-607, L-489 (1), L-927, L-350 c. Attentes en littéraux (géométrie relevée dans le DEV le 22/12).
for _, name in { "ShopLock", "SkillTreeV2", "DoorBreaker", "SkillOfflineTime", "SkillBoxLuck", "UpgradesList", "UpgradesListSlots", "LockPlusFive", "LockpickSkill", "Wheel", "UpgradeSignFloorStep", "FramewispFx", "UiAttrFx", "RobuxShopRaysOwner" } do
	setFeature(name, true)
end
for _, name in { "UpgradesListDev", "Potions", "SpendFxL338", "SpendFxL338Dev", "UpgradesBestTag", "UpgradesBestTagDev" } do
	setFeature(name, false)
end
SOURCES["stub/TelemetryService"] = "return { LogEconomy = function() end, LogEvent = function() end }"
SOURCES["stub/UnboxService"] = "return {}"
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "SkillTreeService", "server/Services/SkillTreeService.luau")
startServer()
moduleScript(SERVICES, "UnboxService", "stub/UnboxService")
exposeLocals("server/Services/ArmoredVanService.luau", "ArmoredVanService", { "attachGauge" })
exposeLocals("client/Controllers/BubbleController.luau", "BubbleController", { "onSpawn" })
exposeLocals("client/Controllers/WheelController.luau", "WheelController", { "onWheelResult", "close", "spin" })
exposeLocals("client/Controllers/AdminController.luau", "AdminController", { "refreshChoices" })
local ada = join("Ada", victimProfile())
advance(1.2)
moduleScript(CONTROLLERS, "UpgradesListController", "client/Controllers/UpgradesListController.luau")
startClient(ada)
for _, name in { "BubbleController", "WheelController", "UpgradeController", "AdminController" } do
	moduleScript(CONTROLLERS, name, `client/Controllers/{name}.luau`)
end
local UI_FOLDER = CONTROLLERS:FindFirstChild("UI")
for key in SOURCES do
	local name = string.match(key, "^client/Controllers/UI/([%w_]+)%.luau$")
	if name and UI_FOLDER:FindFirstChild(name) == nil then
		moduleScript(UI_FOLDER, name, key)
	end
end
local function mk(class, props, parent)
	local object = newInstance(class)
	if class ~= "ScreenGui" and class ~= "UIGradient" and class ~= "BillboardGui" then
		for key, value in { Visible = true, LayoutOrder = 0, ZIndex = 1, Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(0, 0, 0, 0), AnchorPoint = Vector2.new(0, 0), Rotation = 0 } do
			object[key] = value
		end
	end
	for key, value in props do
		object[key] = value
	end
	object.Parent = parent
	return object
end
local ASSETS_UI = ASSETS:FindFirstChild("UI") or folder(ASSETS, "UI")

------------------------------------------------------------------------------
section(`L-801 : Upgrades, prix jamais grisé ({SCENARIO})`)
local gui = mk("ScreenGui", { Name = "UI_Upgrades", Enabled = false, ResetOnSpawn = false }, nil)
local root = mk("Frame", { Name = "Root" }, gui)
local window = mk("Frame", { Name = "Window" }, root)
mk("TextButton", { Name = "CloseButton", Text = "" }, window)
local list = mk("ScrollingFrame", { Name = "List" }, window)
local row = mk("Frame", { Name = "Template", Visible = false }, list)
mk("TextLabel", { Name = "SkillName", Text = "" }, row)
mk("TextLabel", { Name = "LevelLabel", Text = "" }, row)
mk("TextLabel", { Name = "ValueLabel", Text = "" }, row)
local buy = mk("TextButton", { Name = "BuyButton", Text = "" }, row)
mk("TextLabel", { Name = "PriceLabel", Text = "" }, buy)
mk("Frame", { Name = "Shade", Visible = false }, buy)
local locked = mk("Frame", { Name = "LockedBadge", Visible = false }, row)
mk("TextLabel", { Name = "LockedLabel", Text = "" }, locked)
local tabs = mk("Frame", { Name = "Tabs" }, root)
for _, name in { "DefenseTab", "AttackTab", "MoneyTab" } do
	mk("TextButton", { Name = name, Text = "" }, tabs)
end
gui.Parent = ada.PlayerGui
local List = clientModule("UpgradesListController")
local function setCash(v)
	DataService.Get(ada).Cash = v
	ada:SetAttribute("Cash", v)
	flush()
end
setCash(0)
List.Open()
List.SelectTab("Defense")
flush()
local glass = list:FindFirstChild("Row_GlassThickness")
local curtain = list:FindFirstChild("Row_Curtain")
local function buys()
	return #serverCalls("BuySkill")
end
local function level()
	return ada:GetAttribute("Skill_GlassThickness") or 0
end
check(glass ~= nil and curtain ~= nil, "lignes Reinforced Door et Lock montrées")
check(glass.BuyButton.Shade.Visible == not ON, `0 $ : voile sur le prix {if ON then "absent" else "posé (comme avant)"} (lu {glass.BuyButton.Shade.Visible})`)
advance(1.5)
local before = buys()
for _ = 1, 5 do -- rafale de 5 appuis en 0,25 s
	glass.BuyButton.Activated:Fire()
	advance(0.05)
end
check(buys() - before == (if ON then 1 else 0), `5 appuis en 0,25 s : {if ON then 1 else 0} demande au serveur (lu {buys() - before})`)
advance(0.3)
local refused = 0
for _, e in notifies(ada, "Not enough cash") do
	if e.args[2] == "Warning" then
		refused += 1
	end
end
check(refused == (if ON then 1 else 0), `« Not enough cash » rouge du serveur : {if ON then 1 else 0} fois (lu {refused})`)
check(level() == 0 and DataService.Get(ada).Cash == 0, "rien acheté, rien pris")
before = buys()
curtain.BuyButton.Activated:Fire()
advance(1.5)
check(buys() == before, "ligne fermée (Lock) : toujours aucune demande")
setCash(1e6)
advance(0.2)
check(glass.BuyButton.Shade.Visible == false, "assez d'argent : pas de voile")
glass.BuyButton.Activated:Fire()
advance(0.5)
check(level() == 1 and DataService.Get(ada).Cash == 998100, `assez d'argent : acheté une fois, 1 900 $ (lu niveau {level()}, {DataService.Get(ada).Cash} $)`)

------------------------------------------------------------------------------
section("L-337 : rayons de la caisse exclusive")
local CrateLoop = requireModule(UI_FOLDER:FindFirstChild("CrateLoop"), "client")
local robux = mk("ScreenGui", { Name = "UI_RobuxShop_v2", Enabled = false }, nil)
local crate = mk("Frame", { Name = "Crate", AbsoluteSize = Vector2.new(300, 372) }, robux)
local rays = mk("ImageLabel", { Name = "Rays", Rotation = 0 }, crate)
robux.Parent = ada.PlayerGui
CrateLoop.Start()
robux.Enabled = true
advance(0.2)
-- Plus grand écart entre deux images (degrés, modulo un tour) sur 9 s, soit deux fins de boucle ; −45° en 4 s = 0,1875° par image.
local function worstStep(seconds)
	local worst, last = 0, rays.Rotation
	ON_FRAME = function()
		local d = math.abs((rays.Rotation - last + 180) % 360 - 180)
		last = rays.Rotation
		worst = math.max(worst, d)
	end
	advance(seconds)
	ON_FRAME = nil
	return worst
end
local start = rays.Rotation
local worst = worstStep(9)
check(rays.Rotation ~= start, "les rayons tournent")
if ON then
	check(worst > 0.15 and worst < 0.4, `aucun saut en 9 s (plus grand écart {worst}°)`)
else
	check(worst > 40, `coupé : le saut d'avant est là toutes les 4 s ({worst}°)`)
end
robux.Enabled = false
advance(0.2)
check(rays.Rotation == 0, "écran fermé : rotation de Clément rendue")
rays:SetAttribute("FigmaSpin", true) -- l'écran du DEV : FramewispFx le tourne déjà
robux.Enabled = true
advance(0.2)
rays.Rotation = 77
advance(0.5)
check((rays.Rotation == 77) == ON, `Rays tourné par FramewispFx : CrateLoop {if ON then "n'y écrit plus" else "y écrit aussi (comme avant)"} (lu {rays.Rotation})`)
robux:Destroy()

------------------------------------------------------------------------------
section("L-456 : bulle du tapis")
local bubble = mk("BillboardGui", { Name = "BB_TrainBubble", Size = UDim2.fromOffset(150, 150) }, nil)
local button = mk("TextButton", { Name = "Button", Size = UDim2.fromScale(0.667, 0.667) }, bubble)
mk("UIGradient", { Name = "Fill", Rotation = 0 }, button) -- premier dans l'arbre
local shine = mk("Frame", { Name = "Shine" }, button)
mk("UIGradient", { Name = "ShineFill", Rotation = 0 }, shine)
mk("TextLabel", { Name = "Multiplier", Text = "" }, button)
bubble.Parent = ASSETS_UI
CAMERA.ViewportSize = Vector2.new(844, 390)
local Bubble = clientModule("BubbleController")
local function spawnBubble(id, multiplier)
	Bubble.__bench.onSpawn(id, multiplier, 30, nil)
	local found = nil
	for _, child in ada.PlayerGui:GetChildren() do
		if child.Name == "BB_TrainBubble" then
			found = child
		end
	end
	return found
end
local big = spawnBubble("b1", 20)
advance(0.5) -- 80° par seconde : 40°
local fillTurn, shineTurn = big.Button.Fill.Rotation, big.Button.Shine.ShineFill.Rotation
if ON then
	check(near(shineTurn, 40, 2) and fillTurn == 0, `×20 : le dégradé de Shine tourne, pas celui du disque (Shine {shineTurn}, Fill {fillTurn})`)
else
	check(near(fillTurn, 40, 2) and shineTurn == 0, `coupé : le premier dégradé tourne, comme avant (Shine {shineTurn}, Fill {fillTurn})`)
end
-- 11,8 % de 390 = 46 px, remontés au plancher de 48 : disque de 48 px, BillboardGui de 72 ; à 1080 : 127 px, 191 (190,5).
local PHONE, PC = 150, 150
if SCENARIO == "taille" then
	PHONE, PC = 72, 191
end
check(big.Size.X.Offset == PHONE and big.Size.Y.Offset == PHONE, `téléphone (390 px de haut) : {PHONE} px (lu {big.Size.X.Offset})`)
big:Destroy()
CAMERA.ViewportSize = Vector2.new(1920, 1080)
big = spawnBubble("b2", 20)
check(big.Size.X.Offset == PC and big.Size.Y.Offset == PC, `PC (1080 px de haut) : {PC} px (lu {big.Size.X.Offset})`)
check(bubble.Size.X.Offset == 150, "modèle de Clément intact")
big:Destroy()

------------------------------------------------------------------------------
section("L-607 : contour du prochain achat")
local Upgrade = clientModule("UpgradeController")
local shop = shopOf(ada)
local floor = shop:FindFirstChild("PlotFloor")
ada:SetAttribute("FloorStands", 12)
ada:SetAttribute("DisplaySlotsLevel", 3)
check(Upgrade.GetBuyableStand() == floor, "niveau 3 (présentoir 8 à acheter) : la pièce du présentoir, comme avant")
ada:SetAttribute("DisplaySlotsLevel", 4)
check(Upgrade.GetBuyableStand() == floor, "achat de l'étage sans StageUpgradePoint : comme avant")
local stage = make("Attachment", { Name = "StageUpgradePoint" }, floor)
check(Upgrade.GetBuyableStand() == (if ON then nil else floor), `achat de l'étage : {if ON then "plus de contour au présentoir 8, déjà occupé (celui du panneau reste)" else "coupé, comme avant"}`)
ada:SetAttribute("DisplaySlotsLevel", 3)
check(Upgrade.GetBuyableStand() == floor, "retour au niveau 3 : comme avant")
stage:Destroy()

------------------------------------------------------------------------------
section("L-489 : titre du fourgon et son ombre")
local gauge = mk("BillboardGui", { Name = "BB_VanGauge" }, nil)
local titleShadow = mk("TextLabel", { Name = "TitleShadow", Text = "" }, gauge)
mk("TextLabel", { Name = "Title", Text = "ZONE 9" }, gauge)
gauge.Parent = ASSETS_UI
local Van = requireModule(SERVICES.ArmoredVanService or moduleScript(SERVICES, "ArmoredVanService", "server/Services/ArmoredVanService.luau"), "server")
local truck = make("Model", { Name = "Van" }, Workspace)
truck.PrimaryPart = make("Part", { Name = "Body", Size = Vector3.new(8, 8, 16) }, truck)
local current = { Step = 1, Progress = 0.3 }
local refresh = Van.__bench.attachGauge(truck, current)
local shown = nil
for _, d in truck:GetDescendants() do
	if d:IsA("BillboardGui") then
		shown = d
	end
end
for step, text in { "ZONE 6", "ZONE 5" } do
	current.Step = step
	refresh()
	check(shown.Title.Text == text, `palier {step} : titre « {text} » (lu « {shown.Title.Text} »)`)
	check(shown.TitleShadow.Text == (if ON then text else ""), `palier {step} : ombre « {if ON then text else ""} » (lu « {shown.TitleShadow.Text} »)`)
end
check(titleShadow.Text == "", "gabarit de Clément intact")
shown.TitleShadow:Destroy()
refresh()
truck:Destroy()

------------------------------------------------------------------------------
section("L-927 : GIVE de l'admin")
local choice = mk("Frame", { Name = "ChoiceList" }, nil)
local card = mk("TextButton", { Name = "Template", Visible = false, Text = "" }, choice)
mk("ImageLabel", { Name = "ItemIcon", Position = UDim2.new(0.25, 0, 0.0694, 0), Size = UDim2.new(0.5, 0, 0.4722, 0) }, card)
local name = mk("TextLabel", { Name = "EntryName", Text = "ITEM", Position = UDim2.new(0.085, 0, 0.7055, 0), Size = UDim2.new(0.83, 0, 0.2386, 0), LineHeight = 1.191, TextWrapped = false }, card)
mk("UITextSizeConstraint", { Name = "UITextSizeConstraint", MinTextSize = 8, MaxTextSize = 40 }, name)
local Admin = clientModule("AdminController")
local give = { choices = { template = card, copies = {} }, kindButtons = {}, connections = {}, f2r = false, gui = nil }
Admin.__bench.refreshChoices(give)
local many, one, bad = 0, 0, 0
for _, copy in give.choices.copies do
	local label = copy.EntryName
	local limit = label:FindFirstChildOfClass("UITextSizeConstraint")
	local top, height = label.Position.Y.Scale, label.Size.Y.Scale
	local two = string.find(label.Text, "%S %S") ~= nil
	if two and ON then
		many += 1
		-- de 0,5416 (bas de l'icône) à 0,9441 (bas d'avant) ; carte de 52 px au téléphone (844 × 390) : 20,9 px, deux lignes de 8 px
		if not (near(top, 0.5416, 1e-4) and near(height, 0.4025, 1e-4) and height * 52 >= 16 and label.TextWrapped == true and label.LineHeight == 1 and limit.MinTextSize == 6) then
			bad += 1
		end
	else
		one += 1
		if two then
			many += 1
		end
		if not (near(top, 0.7055) and near(height, 0.2386) and label.TextWrapped == false and label.LineHeight == 1.191 and limit.MinTextSize == 8) then
			bad += 1
		end
	end
end
check(many > 40 and one > 5, `cartes : {many} noms de plusieurs mots, {one} inchangées`)
check(bad == 0, `{if ON then "deux lignes possibles sous l'icône pour chaque nom de plusieurs mots, noms d'un mot inchangés" else "coupé : aucune carte touchée"} ({bad} mauvaise(s))`)
check(name.Size.Y.Scale == 0.2386 and name.LineHeight == 1.191, "Template de Clément intact")

------------------------------------------------------------------------------
section("L-350 c : la part gagnante clignote")
local wheelGui = mk("ScreenGui", { Name = "UI_Wheel", Enabled = false }, nil)
local wheelRoot = mk("Frame", { Name = "Root" }, wheelGui)
mk("TextButton", { Name = "CloseButton", Text = "" }, wheelRoot)
local spinButton = mk("TextButton", { Name = "SpinButton", Text = "SPIN" }, wheelRoot)
local wheel = mk("Frame", { Name = "Wheel" }, wheelRoot)
local blinks = {}
for index = 1, 8 do
	local segment = mk("Frame", { Name = string.format("Segment_%02d", index), Rotation = 45 * (index - 1) }, wheel)
	mk("TextLabel", { Name = "Prize", Text = "" }, segment)
	local glow = mk("Frame", { Name = "WinGlow", Visible = false }, segment)
	blinks[index] = 0
	glow:GetPropertyChangedSignal("Visible"):Connect(function()
		if glow.Visible then
			blinks[index] += 1
		end
	end)
end
wheelGui.Parent = ada.PlayerGui
local WheelC = clientModule("WheelController")
WheelC.Start()
WheelC.Open()
flush()
local function others(except)
	local n = 0
	for index, value in blinks do
		if index ~= except then
			n += value
		end
	end
	return n
end
local function lit()
	local n = 0
	for index = 1, 8 do
		if wheel[string.format("Segment_%02d", index)].WinGlow.Visible then
			n += 1
		end
	end
	return n
end
check(lit() == 0, "roue ouverte : rien d'allumé")
WheelC.__bench.onWheelResult(3, "")
advance(3)
check(blinks[3] == (if ON then 3 else 0), `part 3 gagnante : {if ON then 3 else 0} clignotements (lu {blinks[3]})`)
check(others(3) == 0 and lit() == 0, "les autres parts jamais allumées, tout éteint à la fin")
WheelC.__bench.onWheelResult(5, "")
advance(0.1)
check(lit() == (if ON then 1 else 0), "part 5 : allumée juste après l'arrêt")
WheelC.__bench.close()
flush()
check(lit() == 0, "roue fermée pendant le clignotement : éteinte tout de suite")
advance(2)
check(blinks[5] == (if ON then 1 else 0) and lit() == 0, `fermée : ne se rallume pas (lu {blinks[5]})`)

------------------------------------------------------------------------------
summary(`ecrans {SCENARIO}`)
