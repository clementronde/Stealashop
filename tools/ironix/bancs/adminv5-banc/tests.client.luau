-- Banc adminv5, partie D (L-856) : le module client Admin/PanelV5 sur un faux arbre d'UI (lignes de l'admin abuse, portée, niveaux
-- de base, clic d'un événement, RESET par poste). Vrais Admin/PanelV5, Contract/Find, Config/Admin, Config/AdminAbuse,
-- Config/LiveEvents, DeepFreeze ; Features, ProductIds, Upgrades et Balance faux (valeurs écrites ici). Attentes en littéraux.
local checks, fails = 0, 0
local function check(label, cond, detail)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label .. (if detail ~= nil then " (" .. tostring(detail) .. ")" else ""))
	end
end

-- Faux Roblox -----------------------------------------------------------------------------------------------------------------
local PARENTS = {
	TextButton = "GuiButton",
	ImageButton = "GuiButton",
	GuiButton = "GuiObject",
	TextLabel = "GuiObject",
	TextBox = "GuiObject",
	Frame = "GuiObject",
	ImageLabel = "GuiObject",
	ScrollingFrame = "GuiObject",
	GuiObject = "Instance",
}
local Node = {}
Node.__index = function(t, k)
	local m = rawget(Node, k)
	if m ~= nil then
		return m
	end
	local kids = rawget(t, "kids")
	if kids then
		for _, c in kids do
			if c.Name == k then
				return c
			end
		end
	end
	return nil
end
local function node(class, name, parent)
	local n = setmetatable({ ClassName = class, Name = name, kids = {}, attrs = {}, Visible = true, Text = "", LayoutOrder = 0 }, Node)
	if parent then
		n.Parent = parent -- __newindex (plus bas) : rangé dans parent.kids
	end
	return n
end
function Node:IsA(c)
	local k = self.ClassName
	while k do
		if k == c then
			return true
		end
		k = PARENTS[k]
	end
	return c == "Instance"
end
function Node:FindFirstChild(name, recursive)
	for _, k in self.kids do
		if k.Name == name then
			return k
		end
	end
	if recursive then
		for _, k in self.kids do
			local found = k:FindFirstChild(name, true)
			if found then
				return found
			end
		end
	end
	return nil
end
function Node:FindFirstChildWhichIsA(class, recursive)
	for _, k in self.kids do
		if k:IsA(class) then
			return k
		end
	end
	if recursive then
		for _, k in self.kids do
			local found = k:FindFirstChildWhichIsA(class, true)
			if found then
				return found
			end
		end
	end
	return nil
end
function Node:GetChildren()
	return table.clone(self.kids)
end
function Node:GetDescendants()
	local list = {}
	for _, k in self.kids do
		table.insert(list, k)
		for _, d in k:GetDescendants() do
			table.insert(list, d)
		end
	end
	return list
end
function Node:GetAttribute(a)
	return self.attrs[a]
end
function Node:SetAttribute(a, v)
	self.attrs[a] = v
end
function Node:GetAttributeChangedSignal()
	return { Connect = function() return { Disconnect = function() end } end }
end
function Node:IsFocused()
	return false
end
local function setParent(n, parent)
	local old = rawget(n, "Parent")
	if old then
		local i = table.find(old.kids, n)
		if i then
			table.remove(old.kids, i)
		end
	end
	rawset(n, "Parent", parent)
	if parent then
		table.insert(parent.kids, n)
	end
end
Node.__newindex = function(t, k, v)
	if k == "Parent" then
		setParent(t, v)
	else
		rawset(t, k, v)
	end
end
function Node:Clone()
	local copy = setmetatable({ kids = {}, attrs = table.clone(self.attrs) }, Node)
	for k, v in self do
		if k ~= "kids" and k ~= "attrs" and k ~= "Parent" and k ~= "_click" then
			rawset(copy, k, v)
		end
	end
	for _, kid in self.kids do
		local c = kid:Clone()
		c.Parent = copy
	end
	return copy
end
function Node:Destroy()
	self.Parent = nil
end
function click(button)
	assert(rawget(button, "_click"), "bouton pas branché : " .. tostring(button.Name))()
end

UDim2 = { new = function() return {} end, fromScale = function() return {} end, fromOffset = function() return {} end }
UDim = { new = function() return {} end }
Vector2 = { new = function() return {} end }
Color3 = { fromRGB = function() return {} end, new = function() return {} end }
local Instance = { new = function(class) return node(class, class) end }
local FakeEnum = setmetatable({}, { __index = function(_, k)
	return setmetatable({}, { __index = function(_, v) return k .. "." .. v end })
end })

-- Arbre des modules -----------------------------------------------------------------------------------------------------------
local Workspace = node("Workspace", "Workspace")
function Workspace:GetServerTimeNow()
	return 1000000
end
local localPlayer = node("Player", "Me")
localPlayer.UserId = 1
local RS = node("Folder", "ReplicatedStorage")
local SharedF = node("Folder", "Shared", RS)
local ConfigF = node("Folder", "Config", SharedF)
local ContractF = node("Folder", "Contract", SharedF)
function Node:WaitForChild(n)
	return assert(self:FindFirstChild(n), n)
end
FEATURES = { AdminPanelV5 = false, AdminPanelV5Dev = true }
PRODUCT = { IsDev = true }
local FAKES = {
	Features = FEATURES,
	ProductIds = PRODUCT,
	Upgrades = { ById = { Treadmill = { MaxLevel = 19 }, DisplaySlots = { MaxLevel = 16 } } },
	Balance = { Display = { StartSlots = 4 } },
}
local PATHS = {
	Admin = "src/shared/Config/Admin.luau",
	AdminAbuse = "src/shared/Config/AdminAbuse.luau",
	LiveEvents = "src/shared/Config/LiveEvents.luau",
	DeepFreeze = "src/shared/Config/DeepFreeze.luau",
	Find = "src/shared/Contract/Find.luau",
	PanelV5 = "src/client/Controllers/Admin/PanelV5.luau",
}
for _, n in { "Admin", "AdminAbuse", "LiveEvents", "DeepFreeze", "Features", "ProductIds", "Upgrades", "Balance" } do
	node("ModuleScript", n, ConfigF)
end
node("ModuleScript", "Find", ContractF)
local services = { Players = { LocalPlayer = localPlayer }, ReplicatedStorage = RS, Workspace = Workspace }
local game = {}
function game:GetService(n)
	return assert(services[n], n)
end
local fakeTask = {
	spawn = function(fn, ...)
		local co = coroutine.create(fn)
		coroutine.resume(co, ...)
	end,
	wait = function() end,
}
local cache = {}
local function req(m)
	if cache[m] ~= nil then
		return cache[m]
	end
	local value = FAKES[m.Name]
	if value == nil then
		local fn = assert(loadstring(assert(SOURCES[PATHS[m.Name]], m.Name), "=" .. m.Name))
		setfenv(fn, setmetatable({ game = game, script = m, require = req, Instance = Instance, Enum = FakeEnum, task = fakeTask }, { __index = getfenv(1) }))
		value = fn()
	end
	cache[m] = value
	return value
end
local PanelV5 = req(node("ModuleScript", "PanelV5"))
local Admin = req(ConfigF.Admin)

-- Contexte d'AdminController, bouché : les commandes envoyées sont notées.
SENT = {}
STATUS = ""
local gui = node("ScreenGui", "UI_Admin")
local root = node("Frame", "Root", gui)
local body = node("ScrollingFrame", "Body", root)
local CHOSEN = localPlayer
local ctx = {
	gui = gui,
	send = function(id, value, text, text2)
		table.insert(SENT, { id = id, value = value, text = text, text2 = text2 })
	end,
	setStatus = function(text)
		STATUS = text
	end,
	reportOnce = function() end,
	copyOr = function(_gui, _path, _class, newClass, name)
		local made = node(newClass, name)
		return made
	end,
	setButtonText = function(button, text)
		button.Text = text
	end,
	buildTab = function() end,
	showPage = function() end,
	activated = function(button)
		return { Connect = function(_, fn)
			rawset(button, "_click", fn)
			return { Disconnect = function() end }
		end }
	end,
	connect = function() end,
	chosen = function()
		return CHOSEN
	end,
	alive = function()
		return false
	end,
	isOpen = function()
		return false
	end,
}
local function sent(i)
	local s = SENT[i]
	return if s then `{s.id}|{tostring(s.value)}|{tostring(s.text)}|{tostring(s.text2)}` else "nil"
end

-- 0. Interrupteur ------------------------------------------------------------------------------------------------------------
check("O1 AdminPanelV5Dev dans le jeu DEV : allumé", PanelV5.On() == true)
PRODUCT.IsDev = false
check("O2 AdminPanelV5Dev hors du jeu DEV : coupé", PanelV5.On() == false)
FEATURES.AdminPanelV5 = true
check("O3 AdminPanelV5 : allumé partout", PanelV5.On() == true)
FEATURES.AdminPanelV5 = false
PRODUCT.IsDev = true

-- 1. ABUSE en lignes --------------------------------------------------------------------------------------------------------
do
	local section = node("Frame", "AdminAbuseSection", body)
	local list = node("Frame", "BoostList", section)
	local template = node("TextButton", "Template", list)
	node("TextLabel", "EntryName", template)
	PanelV5.PrepareRows(ctx, template)
	check("L1 Template sans cases : RowFactorBox et RowMinutesBox ajoutées", template:FindFirstChild("RowFactorBox") ~= nil and template:FindFirstChild("RowMinutesBox") ~= nil)
	local copies = {}
	for _, id in { "Luck", "Cash", "Speed", "Glass" } do
		local copy = template:Clone()
		copy:SetAttribute("EntryId", id)
		copy.Parent = list
		table.insert(copies, copy)
	end
	local boosts = { template = template, copies = copies }
	local function fillRow(i, factor, minutes)
		copies[i].RowFactorBox.Text = factor
		copies[i].RowMinutesBox.Text = minutes
	end
	fillRow(1, "2", "6")
	fillRow(2, "", "10") -- pas de × : ligne éteinte
	fillRow(3, " x3 ", "")
	PanelV5.Launch(ctx, boosts, true)
	check("L2 THIS SERVER : une commande AdminAbuseHere par ligne remplie, dans l'ordre", #SENT == 2 and sent(1) == "AdminAbuseHere|2|Luck|6" and sent(2) == "AdminAbuseHere|3|Speed|15", sent(1) .. " ; " .. sent(2))
	table.clear(SENT)
	PanelV5.Launch(ctx, boosts, false)
	check("L3 ALL SERVERS : AdminAbuse", #SENT == 2 and sent(1) == "AdminAbuse|2|Luck|6" and sent(2) == "AdminAbuse|3|Speed|15", sent(1))
	table.clear(SENT)
	fillRow(4, "1", "6")
	PanelV5.Launch(ctx, boosts, true)
	check("L4 une ligne remplie fausse (×1) : rien ne part", #SENT == 0 and string.find(STATUS, "Glass", 1, true) ~= nil, STATUS)
	fillRow(4, "2", "99h")
	PanelV5.Launch(ctx, boosts, true)
	check("L5 durée hors bornes : rien ne part", #SENT == 0, STATUS)
	for i = 1, 4 do
		fillRow(i, "", "")
	end
	PanelV5.Launch(ctx, boosts, true)
	check("L6 aucune ligne remplie : rien ne part", #SENT == 0 and STATUS == "Fill a line first (type a multiplier).", STATUS)
	-- Portée : THIS SERVER par défaut, ALL SERVERS d'un appui.
	local here = PanelV5.Scope(ctx, section, "AdminAbuseSection")
	check("L7 portée par défaut : THIS SERVER", here() == true)
	local allButton = section:FindFirstChild("ScopeAllButton", true)
	check("L8 sans boutons de portée : repli construit", allButton ~= nil and section:FindFirstChild("ScopeThisButton", true) ~= nil)
	click(allButton)
	check("L9 ALL SERVERS choisi", here() == false and allButton:GetAttribute("Selected") == true)
	click(section:FindFirstChild("ScopeThisButton", true))
	check("L10 THIS SERVER rechoisi", here() == true)
end

-- 2. Niveaux de base ---------------------------------------------------------------------------------------------------------
do
	local who = node("Player", "Target")
	local function level(row, bought, treadmill)
		who:SetAttribute("DisplaySlotsLevel", bought)
		who:SetAttribute("TreadmillLevel", treadmill)
		local l, min, max = PanelV5.Level(row, who)
		return `{tostring(l)}/{min}/{max}`
	end
	check("B1 machine niveau 7 : 0 à 19", level("Treadmill", 0, 7) == "7/0/19", level("Treadmill", 0, 7))
	check("B2 0 présentoir acheté : boutique 1, rayons 1 (sur 5)", level("ShopLevel", 0, 0) == "1/1/5" and level("Rayons", 0, 0) == "1/1/5")
	check("B3 1 présentoir acheté : boutique 2, rayons 1", level("ShopLevel", 1, 0) == "2/1/5" and level("Rayons", 1, 0) == "1/1/5")
	check("B4 4 présentoirs achetés : boutique 2, rayons 2", level("ShopLevel", 4, 0) == "2/1/5" and level("Rayons", 4, 0) == "2/1/5")
	check("B5 16 présentoirs achetés : boutique 5, rayons 5", level("ShopLevel", 16, 0) == "5/1/5" and level("Rayons", 16, 0) == "5/1/5")
	who:SetAttribute("TreadmillLevel", nil)
	check("B6 niveau pas encore posé : inconnu", (PanelV5.Level("Treadmill", who)) == nil)
	-- − et + : la cible du panneau.
	local base = node("Frame", "BaseSection", body)
	local row = node("Frame", "TreadmillRow", base)
	node("TextBox", "TreadmillBox", row)
	local minus = node("TextButton", "TreadmillMinusButton", row)
	local plus = node("TextButton", "TreadmillPlusButton", row)
	CHOSEN = who
	who:SetAttribute("TreadmillLevel", 19)
	PanelV5.BindBase(ctx)
	table.clear(SENT)
	click(plus)
	check("B7 + au niveau 19 (max) : rien ne part", #SENT == 0 and STATUS == "Level must be 0 to 19.", STATUS)
	click(minus)
	check("B8 − au niveau 19 : SetTreadmill 18", #SENT == 1 and sent(1) == "SetTreadmill|18|nil|nil", sent(1))
	who:SetAttribute("TreadmillLevel", 0)
	click(minus)
	check("B9 − au niveau 0 : rien ne part", #SENT == 1)
	CHOSEN = localPlayer
end

-- 3. Un appui sur un événement ---------------------------------------------------------------------------------------------
do
	table.clear(SENT)
	Workspace:SetAttribute("LiveEvent", "LuckRush")
	PanelV5.EventClick(ctx, "LuckRush")
	check("E1 événement live en cours : STOP (StartEvent StopLive)", sent(1) == "StartEvent|nil|StopLive|nil", sent(1))
	PanelV5.EventClick(ctx, "ItemRain")
	check("E2 un autre : lancé", sent(2) == "StartEvent|nil|ItemRain|nil", sent(2))
	Workspace:SetAttribute("LiveEvent", nil)
	PanelV5.EventClick(ctx, "Truck")
	check("E3 camion : lancé", sent(3) == "StartEvent|nil|Truck|nil", sent(3))
end

-- 4. RESET par poste, confirmé en tapant RESET -------------------------------------------------------------------------------
do
	table.clear(SENT)
	local danger = node("Frame", "DangerSection", body)
	local list = node("Frame", "ResetList", danger)
	local template = node("Frame", "Template", list)
	node("TextLabel", "EntryName", template)
	node("TextButton", "ResetItemButton", template)
	local confirm = node("Frame", "ResetConfirm", root)
	node("TextLabel", "ConfirmText", confirm)
	local box = node("TextBox", "ConfirmBox", confirm)
	local yes = node("TextButton", "ConfirmButton", confirm)
	local no = node("TextButton", "CancelButton", confirm)
	CHOSEN = node("Player", "Victim")
	PanelV5.BindReset(ctx)
	local rows = {}
	for _, kid in list.kids do
		if kid.Name ~= "Template" then
			rows[kid.EntryName.Text] = kid
		end
	end
	check("R1 une ligne par poste (6)", rows.CASH ~= nil and rows.SPEED ~= nil and rows["BASE LEVELS"] ~= nil and rows["GIVEN TITLES"] ~= nil and rows["TARGET BOOSTS"] ~= nil and rows["WHOLE PROFILE"] ~= nil)
	check("R2 confirmation cachée au départ", confirm.Visible == false)
	click(rows.CASH.ResetItemButton)
	check("R3 RESET d'une ligne : confirmation ouverte, rien envoyé", confirm.Visible == true and #SENT == 0 and string.find(confirm.ConfirmText.Text, "Victim", 1, true) ~= nil, confirm.ConfirmText.Text)
	box.Text = "reset"
	click(yes)
	check("R4 mot faux : rien envoyé", #SENT == 0 and STATUS == "Type RESET to confirm.", STATUS)
	box.Text = "RESET"
	click(yes)
	check("R5 RESET tapé : ResetStat du seul poste choisi", #SENT == 1 and sent(1) == "ResetStat|nil|Cash|RESET" and confirm.Visible == false, sent(1))
	click(rows.SPEED.ResetItemButton)
	click(no)
	check("R6 CANCEL : fermé, rien envoyé", #SENT == 1 and confirm.Visible == false)
	click(rows["WHOLE PROFILE"].ResetItemButton)
	check("R7 la case est vidée à chaque ouverture", box.Text == "")
	box.Text = "RESET"
	click(yes)
	check("R8 WHOLE PROFILE : ResetProfile", sent(2) == "ResetProfile|nil|RESET|nil", sent(2))
	click(rows.CASH.ResetItemButton)
	CHOSEN = node("Player", "Someone")
	box.Text = "RESET"
	click(yes)
	check("R9 cible changée pendant la fenêtre : rien envoyé, fenêtre fermée", #SENT == 2 and confirm.Visible == false and STATUS == "Target changed: reset cancelled.", STATUS)
end

print(`banc adminv5 D : {checks} vérification(s), {fails} échec(s)`)
