--!nocheck
-- Banc l1001 (22/12) : UpgradesListController sur une copie de l'écran UI_Upgrades du DEV (List sans layout, lignes d'exemple,
-- AttackPreview et MoneyPreview), vrais SkillTreeService et Config, faux Roblox d'a32. SCENARIO : « on », « sans », « off ».
-- Attentes écrites à la main (ids et chemins de la ligne L-1001 de la liaison, textes de la planche, prix lus dans
-- Config/Economy) ; aucune formule du code. Les couleurs sont des marques (« BLEU », « VIOLET », « ORANGE ») : seule la copie
-- de l'une à l'autre est jugée.
-- Régressions attrapées : une ligne au cadenas ou à l'ancienne icône ; lignes d'ATTACK ou de MONEY restées bleues, ou à la
-- couleur d'un autre onglet ; couleur écrite en dur ; erreur quand un exemple manque ; « BEST » encore montré ; prix avec
-- « $ » ; nom hors planche ; texte de Luck Pick trop long ; coupé : le moindre texte, prix ou couleur changé.

local FEATURES = "shared/Config/Features.luau"
local function featureValue(name)
	return string.match(SOURCES[FEATURES], "\n%s+" .. name .. " = (%a+),")
end
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local ON = SCENARIO ~= "off"
local SANS = SCENARIO == "sans"
-- BEST : les valeurs du FICHIER, non reposées par le banc (c'est ce qui est jugé).
local BEST_FILE, BEST_DEV_FILE = featureValue("UpgradesBestTag"), featureValue("UpgradesBestTagDev")
local LOOK_FILE, LOOK_DEV_FILE = featureValue("UpgradesBoardLook"), featureValue("UpgradesBoardLookDev")
local CONTRACT = SOURCES["shared/Contract/UI.luau"]
for _, name in { "ShopLock", "SkillTreeV2", "DoorBreaker", "SkillOfflineTime", "SkillBoxLuck", "UpgradesList", "UpgradesListSlots", "LockPlusFive", "LockpickSkill" } do
	setFeature(name, true)
end
setFeature("UpgradesListDev", false)
setFeature("Potions", false)
setFeature("UpgradesBestTag", BEST_FILE == "true")
setFeature("UpgradesBestTagDev", BEST_DEV_FILE == "true")
setFeature("UpgradesBoardLook", ON)
setFeature("UpgradesBoardLookDev", false)

SOURCES["stub/TelemetryService"] = [==[
local TelemetryService = {}
function TelemetryService.LogEconomy() end
function TelemetryService.LogEvent() end
return TelemetryService
]==]
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "SkillTreeService", "server/Services/SkillTreeService.luau")
moduleScript(CONTROLLERS, "UpgradesListController", "client/Controllers/UpgradesListController.luau")

startServer()
local SkillTree = sharedModule("Config/SkillTree")
local ada = join("Ada", victimProfile())
advance(1.2)
startClient(ada)
local List = clientModule("UpgradesListController")

------------------------------------------------------------------------------
-- Copie de l'écran du DEV
------------------------------------------------------------------------------
local function mk(class, props, parent)
	local object = newInstance(class)
	if class ~= "ScreenGui" and class ~= "UIGradient" then
		local defaults = { Visible = true, LayoutOrder = 0, ZIndex = 1, Active = false, Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(0, 0, 0, 0) }
		for key, value in defaults do
			object[key] = value
		end
	end
	for key, value in props do
		object[key] = value
	end
	object.Parent = parent
	return object
end
local VALUE_RICH = '60s<font color="#ffe45c"> </font>→<font color="#ffe45c"> </font><font color="#9aff09">90s</font>'
local function rich(now, nextValue)
	return now .. '<font color="#ffe45c"> </font>→<font color="#ffe45c"> </font><font color="#9aff09">' .. nextValue .. "</font>"
end
local function row(name, y, color, visible, parent)
	local frame = mk("Frame", { Name = name, Position = UDim2.new(0, 0, y, 0), Size = UDim2.new(1, 0, 0.232, 0), Visible = visible }, parent)
	if color then
		mk("UIGradient", { Name = "UIGradient", Color = color, Rotation = 90 }, frame)
	end
	local tile = mk("Frame", { Name = "IconTile" }, frame)
	mk("ImageLabel", { Name = "Icon", Image = "rbxassetid://1" }, tile)
	mk("TextLabel", { Name = "SkillName", Text = "LOCK TIME" }, frame)
	mk("TextLabel", { Name = "LevelLabel", Text = "LV 1/4" }, frame)
	mk("TextLabel", { Name = "ValueLabel", Text = VALUE_RICH, RichText = true }, frame)
	local buy = mk("TextButton", { Name = "BuyButton", Text = "" }, frame)
	mk("TextLabel", { Name = "F2R_Shadow_PriceLabel", Text = "1.8M" }, buy)
	mk("TextLabel", { Name = "PriceLabel", Text = "1.8M" }, buy)
	local locked = mk("Frame", { Name = "LockedBadge", Visible = false }, frame)
	mk("TextLabel", { Name = "LockedLabel", Text = "" }, locked)
	return frame
end
local gui = mk("ScreenGui", { Name = "UI_Upgrades", Enabled = false, ResetOnSpawn = false }, nil)
local root = mk("Frame", { Name = "Root" }, gui)
local window = mk("Frame", { Name = "Window" }, root)
mk("TextButton", { Name = "CloseButton", Text = "" }, window)
local list = mk("ScrollingFrame", { Name = "List" }, window)
row("Preview_Curtain", 0, "BLEU", true, list)
row("Preview_GlassThickness", 0.256, "BLEU", true, list)
local template = row("Template", 0, "BLEU", false, list)
-- « BEST » encore visible dans le Template : le code ne doit jamais le laisser à l'écran.
mk("TextLabel", { Name = "BestTag", Text = "BEST", Visible = true }, template)
mk("Frame", { Name = "BestOutline", Visible = true }, template)
mk("TextLabel", { Name = "ComingSoon", Text = "MORE UPGRADES COMING SOON", Visible = false }, list)
local attack = mk("Frame", { Name = "AttackPreview", Visible = false }, list)
row("Preview_DoorBreaker", 0, if SANS then nil else "VIOLET", true, attack) -- « sans » : exemple sans UIGradient
if not SANS then -- « sans » : pas de MoneyPreview du tout
	local money = mk("Frame", { Name = "MoneyPreview", Visible = false }, list)
	row("Preview_BoxLuck", 0, "ORANGE", true, money)
end
local tabs = mk("Frame", { Name = "Tabs" }, root)
for _, name in { "DefenseTab", "AttackTab", "MoneyTab" } do
	mk("TextButton", { Name = name, Text = "" }, tabs)
end
gui.Parent = ada.PlayerGui

local function setCash(v)
	DataService.Get(ada).Cash = v
	ada:SetAttribute("Cash", v)
	flush()
end
local function setLevel(id, v)
	ada:SetAttribute("Skill_" .. id, v)
	flush()
end
local function rowOf(id)
	return list:FindFirstChild("Row_" .. id)
end
local function textOf(id, name)
	local r = rowOf(id)
	local o = r and r:FindFirstChild(name, true)
	return o and o.Text
end
local function iconOf(id)
	local r = rowOf(id)
	return r and r:FindFirstChild("IconTile"):FindFirstChild("Icon").Image
end
local function colorOf(id)
	local r = rowOf(id)
	local g = r and r:FindFirstChild("UIGradient")
	return g and g.Color
end
local function show(tab)
	List.SelectTab(tab)
	flush()
end
local TABS = {
	Defense = { "GlassThickness", "GlassRegen", "Curtain" },
	Attack = { "DoorBreaker" },
	Money = { "BoxLuck", "OfflineTime" },
}

section(`fichier et contrat (passe {SCENARIO})`)
check(BEST_FILE == "false" and BEST_DEV_FILE == "false", `UpgradesBestTag et Dev à false dans Features ({BEST_FILE}, {BEST_DEV_FILE})`)
check(LOOK_FILE == "true" and LOOK_DEV_FILE == "true", `UpgradesBoardLook et Dev à true dans Features ({LOOK_FILE}, {LOOK_DEV_FILE})`)
for _, name in { "Window.List.Template.BestTag\"", "Window.List.Template.BestTag.BestLabel\"", "Window.List.Template.BestOutline\"" } do
	check(not string.find(CONTRACT, name, 1, true), `contrat sans {name}`)
end

section("icônes de chaque ligne")
setCash(0)
List.Open()
flush()
check(List.GetState().Open and not List.GetState().Fallback, "écran de Clément branché")
local ICONS = {
	DoorBreaker = "rbxassetid://113262613203600",
	GlassThickness = "rbxassetid://76731488222083",
	GlassRegen = "rbxassetid://120997592155023",
	Curtain = "rbxassetid://135651071720087",
	BoxLuck = "rbxassetid://136054647571033",
	OfflineTime = "rbxassetid://87205372288170",
}
for tab, ids in TABS do
	show(tab)
	for _, id in ids do
		check(iconOf(id) == ICONS[id], `{id} : icône {ICONS[id]} (trouvé {iconOf(id)})`)
	end
end

section("couleur des lignes des trois onglets")
local COLORS
if not ON then
	COLORS = { Defense = "BLEU", Attack = "BLEU", Money = "BLEU" }
elseif SANS then
	COLORS = { Defense = "BLEU", Attack = "BLEU", Money = "BLEU" }
else
	COLORS = { Defense = "BLEU", Attack = "VIOLET", Money = "ORANGE" }
end
for _, tab in { "Attack", "Money", "Defense", "Attack" } do
	show(tab)
	for _, id in TABS[tab] do
		check(colorOf(id) == COLORS[tab], `{tab}, {id} : {COLORS[tab]} (trouvé {colorOf(id)})`)
	end
end
check(template:FindFirstChild("UIGradient").Color == "BLEU", "Template de Clément intouché")
if not SANS then
	check(attack:FindFirstChild("Preview_DoorBreaker"):FindFirstChild("UIGradient").Color == "VIOLET", "exemple de Clément intouché")
end

section("aucun BEST, dans aucun état")
for _, cash in { 0, 2000, 1e18 } do
	for tab, ids in TABS do
		show(tab)
		setCash(cash)
		for _, id in ids do
			local r = rowOf(id)
			check(r:FindFirstChild("BestTag").Visible == false and r:FindFirstChild("BestOutline").Visible == false, `{tab}, {id}, {cash} $ : ni BEST ni contour`)
		end
	end
end
show("Money")
check(list:FindFirstChild("ComingSoon").Visible == true, "Money (2 lignes) : « coming soon » toujours montré")

section("noms, valeurs et prix au niveau 0")
setCash(1e18)
-- Prix du niveau 1 lus dans Config/Economy (table 2 : voir SkillPrices), écrits à la main ici.
local AT0 = {
	GlassThickness = { "DOOR HP", "Reinforced Door", "30 HP", "32 HP", "@GlassThickness" },
	GlassRegen = { "DOOR REPAIR", "Door Repair", "3%/s", "4%/s", "@GlassRegen" },
	DoorBreaker = { "DOOR BREAKER", "Door Breaker", "1 dmg", "1.2 dmg", "@DoorBreaker" },
	BoxLuck = { "LUCK PICK", "Luck Pick", "Locked", if ON then "Open" else "Unlocked", "@BoxLuck" },
}
local PRICES = { GlassThickness = "1.9K", GlassRegen = "2.6K", DoorBreaker = "1.9K", BoxLuck = "6K" }
for tab, ids in TABS do
	show(tab)
	for _, id in ids do
		local want = AT0[id]
		if want then
			local name = want[if ON then 1 else 2]
			check(textOf(id, "SkillName") == name, `{id} : nom « {name} » (trouvé « {textOf(id, "SkillName")} »)`)
			check(textOf(id, "ValueLabel") == rich(want[3], want[4]), `{id} : « {want[3]} → {want[4]} » (trouvé « {textOf(id, "ValueLabel")} »)`)
			local price = if ON then PRICES[id] else "$" .. PRICES[id]
			check(textOf(id, "PriceLabel") == price, `{id} : prix « {price} » (trouvé « {textOf(id, "PriceLabel")} »)`)
			check(textOf(id, "F2R_Shadow_PriceLabel") == price, `{id} : ombre du prix « {price} »`)
		end
	end
end
show("Money")
check(textOf("OfflineTime", "SkillName") == (if ON then "OFFLINE TIME" else "Offline Time"), `Offline Time : nom (trouvé « {textOf("OfflineTime", "SkillName")} »)`)

section("ligne fermée : le motif reprend le nom de la planche")
show("Defense")
local reason = if ON then "OPENS AFTER DOOR HP LV 1" else "OPENS AFTER REINFORCED DOOR LV 1"
check(textOf("Curtain", "LockedLabel") == reason, `Lock fermé : « {reason} » (trouvé « {textOf("Curtain", "LockedLabel")} »)`)
check(textOf("Curtain", "SkillName") == (if ON then "LOCK TIME" else "Lock"), `Lock : nom (trouvé « {textOf("Curtain", "SkillName")} »)`)

section("Luck Pick à chaque niveau")
local PICK = if ON
	then { { "Locked", "Open" }, { "Open", "Big zone" }, { "Big zone", "Bigger" }, { "Bigger", "Huge" }, { "Huge", "Max zone" } }
	else { { "Locked", "Unlocked" }, { "Unlocked", "Bigger zone" }, { "Bigger zone", "Even bigger zone" }, { "Even bigger zone", "Huge zone" }, { "Huge zone", "Max zone" } }
show("Money")
for level = 0, 4 do
	setLevel("BoxLuck", level)
	local want = rich(PICK[level + 1][1], PICK[level + 1][2])
	check(textOf("BoxLuck", "ValueLabel") == want, `niveau {level} : « {PICK[level + 1][1]} → {PICK[level + 1][2]} » (trouvé « {textOf("BoxLuck", "ValueLabel")} »)`)
end
setLevel("BoxLuck", 5)
check(textOf("BoxLuck", "ValueLabel") == "Max zone", `niveau 5 : « Max zone » (trouvé « {textOf("BoxLuck", "ValueLabel")} »)`)
check(SkillTree.ById.BoxLuck.Labels[3] == "Even bigger zone" and SkillTree.ById.GlassThickness.DisplayName == "Reinforced Door" and SkillTree.ById.Curtain.DisplayName == "Lock", "noms et textes partagés inchangés (autres écrans)")

section("achat inchangé")
setLevel("BoxLuck", 0)
show("Defense")
advance(1.5)
local before = ada:GetAttribute("Skill_GlassThickness") or 0
rowOf("GlassThickness"):FindFirstChild("BuyButton").Activated:Fire()
flush()
advance(0.3)
check((ada:GetAttribute("Skill_GlassThickness") or 0) == before + 1, "BuyButton achète Reinforced Door")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
summary(`scénario {SCENARIO}`)
