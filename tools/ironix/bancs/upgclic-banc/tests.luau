--!nocheck
-- Banc upgclic (16/12, Cantin en Play DEV : « dans upgrade, je vois juste Lock, Doorbreaker et Offline Time » ; « je clique
-- dans le vide, ça achète des trucs ») : UpgradesListController sur une copie de l'écran UI_Upgrades F2R tel qu'il est dans
-- le DEV (v2641, lu en Edit le 16/12 : Root.Window.List sans UIListLayout, lignes d'exemple Preview_* posées à la main à
-- Y = 0, 0.256 et 0.512, chacune avec son ombre F2R_Shadow_Preview_* ; Template en (0, 0) avec son ombre F2R_Shadow_Template ;
-- ValueLabel en texte riche ; BuyButton avec F2R_Shadow_PriceLabel ; ni MaxBadge ni LockedBadge ; ComingSoon en Y = 0.512).
-- SCENARIO : « on » (Features.UpgradesListSlots allumé) ou « off » (coupé : comme avant, le défaut reste).
-- Régressions attrapées (passe on) : lignes clonées toutes au même endroit (une seule visible par onglet) ; un appui sur la
-- place vide d'une ligne fermée qui tombe sur le BuyButton d'une autre ligne cachée dessous (et l'achète) ; ombres des lignes
-- d'exemple laissées à l'écran ; ligne sans son ombre ; ComingSoon posé sur une ligne ; prix de l'ombre resté à celui de la
-- maquette ; valeur « a → b » écrite en texte brut à la place du texte riche de Clément.
-- Attentes en littéraux lus dans la maquette (0.256 d'une ligne à l'autre, ombre 0.012 plus bas) ; aucune formule du code.
-- Géométrie en échelle de List (les décalages en pixels, ± 7 px de zone tactile du BuyButton, sont ignorés).

local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value, optional)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	if n == 0 and optional then
		return false
	end
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
	return true
end
local ON = SCENARIO == "on"
for _, name in { "ShopLock", "SkillTreeV2", "DoorBreaker", "SkillOfflineTime", "SkillBoxLuck", "UpgradesList", "UpgradesBestTag" } do
	setFeature(name, true)
end
setFeature("UpgradesListDev", false)
setFeature("UpgradesBestTagDev", false)
local HAS_SWITCH = setFeature("UpgradesListSlots", ON, true)
setFeature("UpgradesListSlotsDev", false, true)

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
-- Copie de l'écran du DEV (structure et positions relevées en Edit, DEV v2641)
------------------------------------------------------------------------------
local function mk(class, props, parent)
	local object = newInstance(class) -- faux Roblox d'a32 (Instance.new des modules testés)
	if class ~= "ScreenGui" then
		-- Valeurs par défaut de Roblox que le faux Roblox ne pose pas.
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
local ROW_H = 0.232
local VALUE_RICH = '60s<font color="#ffe45c"> </font>→<font color="#ffe45c"> </font><font color="#9aff09">90s</font>'
local function row(name, y, z, visible, parent)
	local frame = mk("Frame", { Name = name, Position = UDim2.new(0, 0, y, 0), Size = UDim2.new(1, 0, ROW_H, 0), ZIndex = z, Visible = visible }, parent)
	local tile = mk("Frame", { Name = "IconTile", Position = UDim2.new(0.012, 0, 0.138, 0), Size = UDim2.new(0.063, 0, 0.724, 0) }, frame)
	mk("ImageLabel", { Name = "Icon" }, tile)
	mk("TextLabel", { Name = "SkillName", Text = "LOCK TIME", Position = UDim2.new(0.087, 0, 0.172, 0), Size = UDim2.new(0.133, 0, 0.291, 0) }, frame)
	local pips = mk("Frame", { Name = "Pips", Position = UDim2.new(0.087, 0, 0.595, 0), Size = UDim2.new(0.158, 0, 0.207, 0) }, frame)
	for i = 1, 4 do
		local pip = mk("Frame", { Name = `Pip_{i}` }, pips)
		mk("Frame", { Name = "Fill", Visible = i == 1 }, pip)
	end
	mk("TextLabel", { Name = "LevelLabel", Text = "LV 1/4", Position = UDim2.new(0.258, 0, 0.552, 0), Size = UDim2.new(0.075, 0, 0.291, 0) }, frame)
	mk("TextLabel", { Name = "ValueLabel", Text = VALUE_RICH, RichText = true, Position = UDim2.new(0.485, 0, 0.259, 0), Size = UDim2.new(0.219, 0, 0.531, 0) }, frame)
	local buy = mk("TextButton", { Name = "BuyButton", Text = "", Position = UDim2.new(0.774432, 0, 0.12069, -7), Size = UDim2.new(0.213521, 0, 0.758621, 14), ZIndex = 7 }, frame)
	mk("TextLabel", { Name = "F2R_Shadow_PriceLabel", Text = "1.8M" }, buy)
	mk("TextLabel", { Name = "PriceLabel", Text = "1.8M" }, buy)
	return frame
end
local function buildDevScreen()
	local gui = mk("ScreenGui", { Name = "UI_Upgrades", Enabled = false, ResetOnSpawn = false }, nil)
	local root = mk("Frame", { Name = "Root" }, gui)
	local window = mk("Frame", { Name = "Window" }, root)
	mk("TextButton", { Name = "CloseButton", Text = "" }, window)
	local list = mk("ScrollingFrame", { Name = "List", ScrollingEnabled = false }, window)
	local ys = { Curtain = 0, GlassThickness = 0.256, GlassRegen = 0.512 }
	for index, id in { "Curtain", "GlassThickness", "GlassRegen" } do
		mk("Frame", { Name = `F2R_Shadow_Preview_{id}`, Position = UDim2.new(0, 0, ys[id] + 0.012, 0), Size = UDim2.new(1, 0, ROW_H, 0), ZIndex = index * 2 - 1, Visible = true }, list)
		row(`Preview_{id}`, ys[id], index * 2, true, list)
	end
	mk("Frame", { Name = "F2R_Shadow_Template", Position = UDim2.new(0, 0, 0.012, 0), Size = UDim2.new(1, 0, ROW_H, 0), ZIndex = 7, Visible = false }, list)
	local template = row("Template", 0, 8, false, list)
	mk("TextLabel", { Name = "BestTag", Text = "BEST", Visible = false }, template)
	mk("TextLabel", { Name = "ComingSoon", Text = "MORE UPGRADES COMING SOON", Position = UDim2.new(0, 0, 0.512, 0), Size = UDim2.new(1, 0, ROW_H, 0), ZIndex = 9, Visible = false }, list)
	local attack = mk("Frame", { Name = "AttackPreview", Visible = false, Size = UDim2.new(1, 0, 1, 0), ZIndex = 10 }, list)
	row("Preview_DoorBreaker", 0, 2, true, attack)
	local tabs = mk("Frame", { Name = "Tabs" }, root)
	for _, name in { "DefenseTab", "AttackTab", "MoneyTab" } do
		local tab = mk("TextButton", { Name = name, Text = "" }, tabs)
		mk("Frame", { Name = "Selected", Visible = false }, tab)
		mk("Frame", { Name = "TabAlert", Visible = false }, tab)
	end
	gui.Parent = ada.PlayerGui
	return gui, list
end

local gui, list = buildDevScreen()

------------------------------------------------------------------------------
-- Aides (géométrie en échelle de List)
------------------------------------------------------------------------------
local function setCash(v) -- l'argent du serveur (DataService) et l'attribut lu par le client
	DataService.Get(ada).Cash = v
	ada:SetAttribute("Cash", v)
	flush()
end
local function near(a, b)
	return math.abs(a - b) < 1e-4
end
-- Lignes clonées par le code (Row_<Id>), dans l'ordre des enfants de List (ordre de dessin à ZIndex égal).
local function rows()
	local out = {}
	for _, child in list:GetChildren() do
		if string.sub(child.Name, 1, 4) == "Row_" and child.Visible then
			table.insert(out, child)
		end
	end
	return out
end
local function rectOf(frame)
	return frame.Position.X.Scale, frame.Position.Y.Scale, frame.Size.X.Scale, frame.Size.Y.Scale
end
local function buttonRect(frame)
	local b = frame:FindFirstChild("BuyButton")
	local fx, fy, fw, fh = rectOf(frame)
	return fx + b.Position.X.Scale * fw, fy + b.Position.Y.Scale * fh, b.Size.X.Scale * fw, b.Size.Y.Scale * fh
end
local function inside(px, py, x, y, w, h)
	return px > x and px < x + w and py > y and py < y + h
end
local function overlap(a, b)
	local ax, ay, aw, ah = rectOf(a)
	local bx, by, bw, bh = rectOf(b)
	return ax < bx + bw - 1e-4 and bx < ax + aw - 1e-4 and ay < by + bh - 1e-4 and by < ay + ah - 1e-4
end
-- Le bouton qui reçoit un appui en (px, py) : le dernier BuyButton visible dessiné sous le point (un Frame non Active,
-- comme les lignes de Clément, laisse passer l'appui vers le bouton d'en dessous).
local function hit(px, py)
	local found = nil
	for _, frame in rows() do
		local b = frame:FindFirstChild("BuyButton")
		if b and b.Visible and inside(px, py, buttonRect(frame)) then
			found = frame
		end
	end
	return found
end
local function levels()
	local out = {}
	for _, id in { "GlassThickness", "GlassRegen", "Curtain", "DoorBreaker", "BoxLuck", "OfflineTime" } do
		out[id] = ada:GetAttribute("Skill_" .. id) or 0
	end
	return out
end
local function sameLevels(a, b)
	for id, v in a do
		if b[id] ~= v then
			return false, id
		end
	end
	return true, nil
end

section(`écran du DEV (passe {SCENARIO}{if HAS_SWITCH then "" else ", interrupteur absent : base"})`)
setCash(1e18)
advance(1.5) -- comme l801 : avant le premier achat
List.Open()
flush()
check((ada:GetAttribute("Skill_GlassThickness") or 0) == 0, "Reinforced Door au niveau 0 (profil de départ)")
local st = List.GetState()
check(st.Open and not st.Fallback, "liste ouverte sur l'écran de Clément (pas le repli gris)")
check(st.Tab == "Defense", "onglet Defense au départ")
local defense = rows()
check(#defense == 3, `Defense : 3 lignes clonées (trouvé {#defense})`)

if ON then
	section("tuiles : une ligne par place de la maquette, aucune cachée sous une autre")
	local want = { 0, 0.256, 0.512 }
	for index, frame in defense do
		local y = frame.Position.Y.Scale
		check(near(y, want[index]), `{frame.Name} : Y = {want[index]} comme la ligne {index} de la maquette (trouvé {y})`)
	end
	local overlaps = 0
	for i = 1, #defense do
		for j = i + 1, #defense do
			if overlap(defense[i], defense[j]) then
				overlaps += 1
			end
		end
	end
	check(overlaps == 0, `Defense : aucune ligne posée sur une autre (trouvé {overlaps} recouvrement(s))`)

	section("clic dans le vide : la place du bouton d'une ligne fermée n'achète rien")
	local curtain = list:FindFirstChild("Row_Curtain")
	check(curtain ~= nil and List.GetState().Rows.Curtain == "Locked", "Lock fermé (Reinforced Door au niveau 0)")
	check(curtain ~= nil and curtain:FindFirstChild("BuyButton").Visible == false, "Lock fermé : son BuyButton est caché")
	if curtain then
		local x, y, w, h = buttonRect(curtain)
		local target = hit(x + w / 2, y + h / 2)
		check(target == nil, `appui à la place du bouton de Lock : aucun bouton dessous (trouvé {if target then target.Name else "aucun"})`)
		local before = levels()
		if target then
			target:FindFirstChild("BuyButton").Activated:Fire()
			advance(0.5)
			flush()
		end
		local same, changed = sameLevels(before, levels())
		check(same, `appui dans le vide : aucun achat (acheté : {tostring(changed)})`)
	end
	-- Chaque bouton visible achète sa propre ligne, une fois.
	local door = list:FindFirstChild("Row_GlassThickness")
	if door then
		local x, y, w, h = buttonRect(door)
		local target = hit(x + w / 2, y + h / 2)
		check(target == door, `appui au milieu du bouton de Reinforced Door : c'est son bouton (trouvé {if target then target.Name else "aucun"})`)
		local before = levels()
		door:FindFirstChild("BuyButton").Activated:Fire()
		advance(0.5)
		flush()
		local after = levels()
		check(after.GlassThickness == before.GlassThickness + 1, `BuyButton de Reinforced Door : +1 niveau ({before.GlassThickness} → {after.GlassThickness})`)
		local others = 0
		for id, v in after do
			if id ~= "GlassThickness" and v ~= before[id] then
				others += 1
			end
		end
		check(others == 0, "aucune autre amélioration achetée")
	end

	section("ombres F2R : celles des exemples cachées, une par ligne clonée")
	local previewShadows = 0
	for _, child in list:GetChildren() do
		if string.sub(child.Name, 1, 19) == "F2R_Shadow_Preview_" and child.Visible then
			previewShadows += 1
		end
	end
	check(previewShadows == 0, `ombres des lignes d'exemple cachées (trouvé {previewShadows} visible(s))`)
	local function shadowsOk(frames)
		local bad = 0
		for _, frame in frames do
			local shadow = list:FindFirstChild("F2R_Shadow_" .. frame.Name)
			if shadow == nil or not shadow.Visible or not near(shadow.Position.Y.Scale, frame.Position.Y.Scale + 0.012) then
				bad += 1
			end
		end
		return bad
	end
	check(shadowsOk(rows()) == 0, `Defense : chaque ligne a son ombre 0.012 plus bas (manquantes ou mal placées : {shadowsOk(rows())})`)

	section("textes : ombre du prix et valeur en texte riche de la maquette")
	setCash(1e18)
	door = list:FindFirstChild("Row_GlassThickness")
	local buy = door and door:FindFirstChild("BuyButton")
	local price = buy and buy:FindFirstChild("PriceLabel")
	local shadowPrice = buy and buy:FindFirstChild("F2R_Shadow_PriceLabel")
	check(price ~= nil and shadowPrice ~= nil and price.Text ~= "1.8M" and shadowPrice.Text == price.Text, `ombre du prix = prix (« {shadowPrice and shadowPrice.Text} » / « {price and price.Text} »)`)
	local level = ada:GetAttribute("Skill_GlassThickness") or 0
	local labels = SkillTree.ById.GlassThickness.Labels
	local value = door and door:FindFirstChild("ValueLabel")
	local wantValue = labels[level] .. '<font color="#ffe45c"> </font>→<font color="#ffe45c"> </font><font color="#9aff09">' .. labels[level + 1] .. "</font>"
	check(value ~= nil and value.Text == wantValue, `ValueLabel au format de la maquette (« {value and value.Text} »)`)

	section("ComingSoon : juste après les lignes, sur aucune")
	local soon = list:FindFirstChild("ComingSoon")
	check(soon.Visible, "Defense (3 lignes) : ComingSoon montré")
	check(near(soon.Position.Y.Scale, 0.768), `Defense : ComingSoon à la 4e place (Y = 0.768, trouvé {soon.Position.Y.Scale})`)
	local covered = 0
	for _, frame in rows() do
		if overlap(soon, frame) then
			covered += 1
		end
	end
	check(covered == 0, `ComingSoon ne recouvre aucune ligne (trouvé {covered})`)

	section("onglets : Attack et Money (et pas d'achat par un bouton d'un autre onglet)")
	local oldRegen = list:FindFirstChild("Row_GlassRegen")
	local oldButton = oldRegen and oldRegen:FindFirstChild("BuyButton")
	check(List.SelectTab("Attack"), "onglet Attack")
	flush()
	if oldButton then
		advance(0.5)
		local before = levels()
		oldButton.Activated:Fire() -- bouton de la ligne détruite de l'onglet Defense
		advance(0.5)
		flush()
		local same, changed = sameLevels(before, levels())
		check(same, `bouton d'une ligne de l'onglet quitté : aucun achat (acheté : {tostring(changed)})`)
	end
	local attack = rows()
	check(#attack == 1 and attack[1].Name == "Row_DoorBreaker", `Attack : la seule ligne Door Breaker (trouvé {#attack})`)
	check(attack[1] and near(attack[1].Position.Y.Scale, 0), "Door Breaker à la 1re place")
	check(near(soon.Position.Y.Scale, 0.256), `Attack : ComingSoon à la 2e place (trouvé {soon.Position.Y.Scale})`)
	check(shadowsOk(attack) == 0, "Attack : la ligne a son ombre")
	local shadowClones = 0
	for _, child in list:GetChildren() do
		if string.sub(child.Name, 1, 15) == "F2R_Shadow_Row_" then
			shadowClones += 1
		end
	end
	check(shadowClones == 1, `Attack : une seule ombre de ligne (celles de Defense détruites ; trouvé {shadowClones})`)
	check(List.SelectTab("Money"), "onglet Money")
	flush()
	local money = rows()
	check(#money == 2, `Money : 2 lignes (trouvé {#money})`)
	local ys = {}
	for _, frame in money do
		table.insert(ys, frame.Position.Y.Scale)
	end
	table.sort(ys)
	check(#ys == 2 and near(ys[1], 0) and near(ys[2], 0.256), `Money : places 1 et 2 (trouvé {table.concat(ys, ", ")})`)

	section("liste fermée : aucun achat")
	local offline = list:FindFirstChild("Row_OfflineTime")
	local offlineButton = offline and offline:FindFirstChild("BuyButton")
	List.Close()
	flush()
	if offlineButton then
		advance(0.5)
		local before = levels()
		offlineButton.Activated:Fire()
		advance(0.5)
		flush()
		local same, changed = sameLevels(before, levels())
		check(same, `liste fermée : un appui resté en file n'achète rien (acheté : {tostring(changed)})`)
	else
		check(false, "ligne Offline Time introuvable")
	end
else
	section("coupé : comme avant (lignes posées par le Template, ombres et textes intouchés)")
	local same = 0
	for _, frame in defense do
		if near(frame.Position.Y.Scale, 0) then
			same += 1
		end
	end
	check(same == 3, `les 3 lignes à la place du Template, comme avant (trouvé {same})`)
	local previewShadows = 0
	for _, child in list:GetChildren() do
		if string.sub(child.Name, 1, 19) == "F2R_Shadow_Preview_" and child.Visible then
			previewShadows += 1
		end
	end
	check(previewShadows == 3, `ombres des exemples intouchées (trouvé {previewShadows})`)
	local door = list:FindFirstChild("Row_GlassThickness")
	local value = door and door:FindFirstChild("ValueLabel")
	check(value ~= nil and string.find(value.Text, "<font", 1, true) == nil, "ValueLabel en texte brut, comme avant")
	check(list:FindFirstChild("F2R_Shadow_Row_GlassThickness") == nil, "aucune ombre clonée")
end
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
summary(`scénario {SCENARIO}`)
