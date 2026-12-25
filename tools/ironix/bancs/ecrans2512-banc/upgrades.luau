--!nocheck
-- Banc ecrans2512, liste d'Upgrades : vrai UpgradesListController, vrais SkillTreeService et Config, faux Roblox d'a32 (comme
-- l1001). SCENARIO : <ecran>-<lignes>-<passe>. Écran « ancien » : List du DEV relevée le 25/12 (canvas nul, ScrollingEnabled = false) ;
-- « neuf » : canvas fixe de 1,10 fenêtre pour 4 lignes (note du 25/12). La mise en page de Roblox est refaite ici d'après ce qui a été
-- mesuré dans la place : la Scale d'un enfant se lit sur le canvas, celle de CanvasSize sur le parent de la liste.
Vector2.zero = Vector2.zero or Vector2.new(0, 0)
local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local parts = string.split(SCENARIO, "-")
local NEUF, LIGNES, ON = parts[1] == "neuf", tonumber(parts[2]), parts[3] == "on"
for _, name in { "ShopLock", "SkillTreeV2", "DoorBreaker", "SkillOfflineTime", "SkillBoxLuck", "UpgradesList", "UpgradesListSlots", "LockPlusFive", "LockpickSkill", "DisplayGlass" } do
	setFeature(name, true)
end
for name, value in { UpgradesListDev = false, Potions = false, Screens2512 = ON, Screens2512Dev = false, Traps = LIGNES == 5, TrapsDev = false } do
	setFeature(name, value)
end
SOURCES["stub/TelemetryService"] = "return { LogEconomy = function() end, LogEvent = function() end }"
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "SkillTreeService", "server/Services/SkillTreeService.luau")
moduleScript(CONTROLLERS, "UpgradesListController", "client/Controllers/UpgradesListController.luau")
startServer()
local ada = join("Ada", victimProfile())
advance(1.2)
startClient(ada)
local List = clientModule("UpgradesListController")

local function mk(class, props, parent)
	local object = newInstance(class)
	if class ~= "ScreenGui" then
		for key, value in { Visible = true, LayoutOrder = 0, ZIndex = 1, Active = false, Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(0, 0, 0, 0) } do
			object[key] = value
		end
	end
	for key, value in props do
		object[key] = value
	end
	object.Parent = parent
	return object
end
local C = if NEUF then 1.10 else 1 -- canvas livré, en fenêtres
local function row(name, y, visible, parent)
	local frame = mk("Frame", { Name = name, Position = UDim2.new(0, 0, y / C, 0), Size = UDim2.new(1, 0, 0.25 / C, 0), Visible = visible }, parent)
	mk("TextLabel", { Name = "SkillName", Text = "" }, frame)
	mk("TextLabel", { Name = "PriceLabel", Text = "" }, mk("TextButton", { Name = "BuyButton", Text = "" }, frame))
	return frame
end
local gui = mk("ScreenGui", { Name = "UI_Upgrades", Enabled = false, ResetOnSpawn = false }, nil)
local root = mk("Frame", { Name = "Root" }, gui)
local window = mk("Frame", { Name = "Window" }, root)
mk("TextButton", { Name = "CloseButton", Text = "" }, window)
local delivered = UDim2.new(0, 0, if NEUF then 0.9075 else 0, 0) -- 1,10 × 0,825
local list = mk("ScrollingFrame", { Name = "List", Size = UDim2.new(0.976, 0, 0.825, 0), CanvasSize = delivered, CanvasPosition = Vector2.new(0, 0), ScrollingEnabled = NEUF, ScrollingDirection = Enum.ScrollingDirection.XY, AutomaticCanvasSize = Enum.AutomaticSize.None }, window)
row("Preview_Curtain", 0.03, true, list)
row("Preview_GlassThickness", 0.298, true, list)
row("Template", 0.03, false, list)
mk("Frame", { Name = "F2R_Shadow_Template", Position = UDim2.new(0, 0, 0.042 / C, 0), Size = UDim2.new(1, 0, 0.25 / C, 0), Visible = false }, list)
mk("TextLabel", { Name = "ComingSoon", Text = "", Visible = false }, list)
local tabs = mk("Frame", { Name = "Tabs" }, root)
for _, name in { "DefenseTab", "AttackTab", "MoneyTab" } do
	mk("TextButton", { Name = name, Text = "" }, tabs)
end
gui.Parent = ada.PlayerGui

local PARENT = 1000 -- px : hauteur de Window ; la fenêtre de la liste fait 825 px
local SCROLLER = list
local function canvas()
	local size = list.CanvasSize.Y
	return math.max(825, size.Scale * PARENT + size.Offset)
end
local function rows()
	local found = {}
	for _, child in list:GetChildren() do
		if string.sub(child.Name, 1, 4) == "Row_" then
			table.insert(found, child)
		end
	end
	table.sort(found, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
	return found
end
local function place(object)
	return object.Position.Y.Scale * canvas(), object.Size.Y.Scale * canvas()
end
-- Défilé au plus bas : le bas de la dernière ligne est-il dans la fenêtre ?
local function lastSeen()
	local list = rows()
	local y, height = place(list[#list])
	return y + height <= 825 + (if SCROLLER.ScrollingEnabled then canvas() - 825 else 0) + 0.01
end

section(`{SCENARIO} : onglet Defense`)
List.Open()
flush()
local all = rows()
check(#all == LIGNES, `{LIGNES} défenses ({#all})`)
for index, frame in all do
	local y, height = place(frame)
	-- places de la planche : 0,03 puis 0,268 de fenêtre par ligne, 0,25 de haut ; fenêtre de 825 px
	check(math.abs(y - (24.75 + (index - 1) * 221.1)) < 0.01 and math.abs(height - 206.25) < 0.01, `{frame.Name} : {math.floor(y * 100) / 100} px, {math.floor(height * 100) / 100} px de haut, comme sur la planche`)
	local shadow = list:FindFirstChild(`F2R_Shadow_{frame.Name}`)
	local sy = place(shadow)
	check(math.abs(sy - y - 9.9) < 0.01, `{frame.Name} : son ombre à 9,9 px dessous`)
end
if ON or (NEUF and LIGNES == 4) then
	check(lastSeen(), "la dernière défense se voit en entier, défilé au plus bas")
	check(list.ScrollingEnabled == true, "la liste défile")
	check(list.AutomaticCanvasSize == Enum.AutomaticSize.None, "pas d'AutomaticCanvasSize")
else
	check(not lastSeen(), "coupé : la dernière défense reste sous le bord (le défaut signalé)")
end
if NEUF and LIGNES == 4 or not ON then
	check(list.CanvasSize.Y.Scale == delivered.Y.Scale and list.CanvasSize.Y.Offset == 0 and list.ScrollingEnabled == NEUF, "canvas et défilement livrés par Clément intacts")
end
list.CanvasPosition = Vector2.new(0, 120)
List.SelectTab("Attack")
flush()
check(#rows() == 1 and (not ON or list.CanvasPosition.Y == 0), "onglet Attack : une ligne, liste remontée")
check(list.CanvasSize.Y.Scale == delivered.Y.Scale and list.ScrollingEnabled == NEUF, "onglet court : le canvas de Clément")
do
	local y, height = place(rows()[1])
	check(math.abs(y - 24.75) < 0.01 and math.abs(height - 206.25) < 0.01, "sa ligne à sa place, à sa taille")
end
List.SelectTab("Defense")
flush()
check(#rows() == LIGNES and lastSeen() == (ON or (NEUF and LIGNES == 4)), "retour sur Defense : pareil qu'à l'ouverture")
summary(`scénario {SCENARIO}`)
