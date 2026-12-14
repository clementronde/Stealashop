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

-- Banc admin1412, parties C (ALLUME = true) et K (ALLUME = false) : faux Roblox client copié de adminv6-banc/fauxclient.luau
-- (FEATURES selon la passe, Admin/PanelV7, faux AdminLists, ctx.allowsEvent), puis les vérifications (attentes en littéraux).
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
	if k == "Parent" then
		return rawget(t, "_parent")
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
function Node:GetPropertyChangedSignal(prop)
	local node = self
	return { Connect = function(_, fn)
		rawset(node, "_changed_" .. prop, fn)
		return { Disconnect = function() end }
	end }
end
function Node:IsDescendantOf(other)
	local p = rawget(self, "_parent")
	while p do
		if p == other then
			return true
		end
		p = rawget(p, "_parent")
	end
	return false
end
local function setParent(n, parent)
	local old = rawget(n, "_parent")
	if old then
		local i = table.find(old.kids, n)
		if i then
			table.remove(old.kids, i)
		end
	end
	rawset(n, "_parent", parent)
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
		if k ~= "kids" and k ~= "attrs" and k ~= "_parent" and k ~= "_click" then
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
FEATURES = {
	AdminPanelV5 = false,
	AdminPanelV5Dev = true,
	AdminScopeRows = false,
	AdminScopeRowsDev = false,
	AdminAbusePresets = false,
	AdminAbusePresetsDev = true,
	AdminEventsTab = false,
	AdminEventsTabDev = ALLUME,
	AdminPresetsOff = false,
	AdminPresetsOffDev = ALLUME,
	AdminEventsAllServers = false,
	AdminEventsAllServersDev = ALLUME,
	AdminBoostDecors = false,
	AdminBoostDecorsDev = ALLUME,
}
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
	PanelV6 = "src/client/Controllers/Admin/PanelV6.luau",
	PanelV7 = "src/client/Controllers/Admin/PanelV7.luau",
}
for _, n in { "Admin", "AdminAbuse", "LiveEvents", "DeepFreeze", "Features", "ProductIds", "Upgrades", "Balance" } do
	node("ModuleScript", n, ConfigF)
end
node("ModuleScript", "Find", ContractF)
-- Faux AdminLists : la liste « Events » d'aujourd'hui en littéraux (Admin.Events, événements live, StopLive).
EVENT_ENTRIES = {
	{ Id = "Truck", Label = "Truck" },
	{ Id = "Van", Label = "Van" },
	{ Id = "Fortune", Label = "Fortune" },
	{ Id = "LuckRush", Label = "LUCK ×3" },
	{ Id = "StopLive", Label = "Stop live event" },
}
node("ModuleScript", "AdminLists", SharedF)
FAKES.AdminLists = { Entries = function(kind) return if kind == "Events" then EVENT_ENTRIES else {} end }
local AdminFolder = node("Folder", "Admin")
DECODE = {}
local services = {
	Players = { LocalPlayer = localPlayer },
	ReplicatedStorage = RS,
	Workspace = Workspace,
	HttpService = { JSONDecode = function(_, json) return assert(DECODE[json], json) end },
}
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
local PanelV5 = req(node("ModuleScript", "PanelV5", AdminFolder))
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
	query = function(tab, a, b, c)
		table.insert(QUERIES, { tab = tab, a = a, b = b, c = c })
	end,
}
QUERIES = {}
local function sent(i)
	local s = SENT[i]
	return if s then `{s.id}|{tostring(s.value)}|{tostring(s.text)}|{tostring(s.text2)}` else "nil"
end

-- Vérifications admin1412 (attentes en littéraux) ---------------------------------------------------------------------------------
local P = if ALLUME then "C" else "K"
local AdminAbuse = req(ConfigF.AdminAbuse)
local PanelV6 = req(node("ModuleScript", "PanelV6", AdminFolder))
local PanelV7 = req(node("ModuleScript", "PanelV7", AdminFolder))
local NOW = 1000000

-- 1. Config/AdminAbuse (L-871, AdminBoostDecors) ------------------------------------------------------------------------------
do
	local ids, fx, boosts = {}, {}, {}
	for _, theme in AdminAbuse.Themes do
		table.insert(ids, theme.Id)
		table.insert(fx, theme.Fx)
		local parts = {}
		for _, entry in theme.Boosts do
			table.insert(parts, `{entry.Boost}x{entry.Factor}`)
		end
		table.insert(boosts, `{theme.Id}={table.concat(parts, "+")}/{theme.DefaultMinutes}`)
	end
	local rules = {}
	for _, boostId in { "Luck", "Cash", "Speed", "Glass", "Trucks" } do
		local rule = AdminAbuse.BoostThemes[boostId]
		if rule then
			table.insert(rules, `{boostId}>{rule.Theme}@{rule.MinFactor}`)
		end
	end
	local speed = AdminAbuse.ById.Speed
	if ALLUME then
		check("C1 cinq décors : CLOVERFALL, MONEY RAIN, SPEED STORM, DISCO, METEOR SHOWER", table.concat(ids, ",") == "Cloverfall,MoneyRain,SpeedStorm,Disco,MeteorShower", table.concat(ids, ","))
		check("C2 modèles FX_Event_<Id> de Clément", table.concat(fx, ",") == "FX_Event_Cloverfall,FX_Event_MoneyRain,FX_Event_SpeedStorm,FX_Event_Disco,FX_Event_MeteorShower", table.concat(fx, ","))
		check("C3 boosts V0 d'EVT-002, 6 min", table.concat(boosts, ";") == "Cloverfall=Luckx2/6;MoneyRain=Cashx2/6;SpeedStorm=Speedx2/6;Disco=Speedx1.5+Cashx1.5/6;MeteorShower=Luckx1.5/6", table.concat(boosts, ";"))
		check("C4 un boost seul porte son décor : Luck, Cash, Speed à ×2", table.concat(rules, ",") == "Luck>Cloverfall@2,Cash>MoneyRain@2,Speed>SpeedStorm@2", table.concat(rules, ","))
		check("C5 pastille de Speed : la basket rouge", speed.Icon == "rbxassetid://114903617420676" and speed.Glyph == "⚡", speed.Icon)
		check("C6 BoostDecorsOn", AdminAbuse.BoostDecorsOn == true)
	else
		check("K1 coupé : CLOVERFALL seul", table.concat(ids, ",") == "Cloverfall" and table.concat(boosts, ";") == "Cloverfall=Luckx2/6", table.concat(boosts, ";"))
		check("K2 coupé : Luck seul porte son décor", table.concat(rules, ",") == "Luck>Cloverfall@2", table.concat(rules, ","))
		check("K3 coupé : Speed garde ⚡ sans image", speed.Icon == nil and speed.Glyph == "⚡")
		check("K4 coupé : préréglages d'avant gardés en config", #AdminAbuse.BoostPresets == 3)
	end
end

-- 2. Onglet unique (L-901 point 1, Admin/PanelV7) -------------------------------------------------------------------------------
local function row(parent, name)
	local template = node("Frame", "Template", node("Frame", name, parent))
	return template
end
local section = node("Frame", "BoostEventsSection", body)
node("TextButton", "ScopeThisButton", section)
node("TextButton", "ScopeAllButton", section)
local boostTemplate = row(section, "BoostRows")
for _, info in { { "TextLabel", "EntryName" }, { "TextBox", "RowFactorBox" }, { "TextBox", "RowMinutesBox" }, { "TextLabel", "StateLabel" }, { "TextButton", "LaunchButton" }, { "TextButton", "StopButton" } } do
	node(info[1], info[2], boostTemplate)
end
local eventTemplate = row(section, "EventRows")
for _, info in { { "TextLabel", "EntryName" }, { "TextLabel", "StateLabel" }, { "TextButton", "LaunchButton" }, { "TextButton", "StopButton" } } do
	node(info[1], info[2], eventTemplate)
end
node("TextButton", "StopAllBoostsButton", section)
node("TextLabel", "BoostStatus", section)
ctx.allowsEvent = function(id)
	return id ~= "Fortune" -- règles de la PROD simulées : Fortune refusé
end
localPlayer:SetAttribute("AdminAbuseOn", true)
-- État du serveur : LUCK ×2 pour 100 s, LUCK ×3 (live) pour 90 s.
Workspace:SetAttribute("AdminAbuseList", "Luck")
Workspace:SetAttribute("AdminAbuseFactor_Luck", 2)
Workspace:SetAttribute("AdminAbuseEndsAt_Luck", NOW + 100)
Workspace:SetAttribute("LiveEvent", "LuckRush")
Workspace:SetAttribute("LiveEventEndsAt", NOW + 90)

local function copiesOf(holder)
	local out = {}
	for _, kid in holder.kids do
		if kid.Name ~= "Template" then
			table.insert(out, kid)
		end
	end
	return out
end
local function byId(holder, id)
	for _, kid in copiesOf(holder) do
		if kid:GetAttribute("EntryId") == id then
			return kid
		end
	end
	return nil
end
local function last()
	return sent(#SENT)
end

local pages = PanelV7.Bind(ctx)
local boostHolder, eventHolder = section.BoostRows, section.EventRows
if not ALLUME then
	check("K5 coupé : PanelV7.On faux", PanelV7.On() == false)
	check("K6 coupé : onglet unique pas branché, onglets d'avant gardés", pages == nil and #copiesOf(boostHolder) == 0 and #copiesOf(eventHolder) == 0 and #SENT == 0)
else
	check("C7 PanelV7.On", PanelV7.On() == true)
	check("C8 pages remplacées : ABUSE, EVENTS, THEMES", type(pages) == "table" and table.concat(pages, ",") == "AdminAbuseSection,EventsSection,ThemesSection")
	local labels = {}
	for _, copy in copiesOf(boostHolder) do
		table.insert(labels, `{copy:GetAttribute("EntryId")}:{copy.EntryName.Text}`)
	end
	check("C9 lignes : 5 boosts (avec leur décor) puis DISCO et METEOR SHOWER", table.concat(labels, "|") == "Luck:LUCK · CLOVERFALL|Cash:CASH · MONEY RAIN|Speed:SPEED · SPEED STORM|Glass:WEAK GLASS|Trucks:TRUCKS|Disco:DISCO (×1.5 SPEED + ×1.5 CASH)|MeteorShower:METEOR SHOWER (×1.5 LUCK)", table.concat(labels, "|"))
	local events = {}
	for _, copy in copiesOf(eventHolder) do
		table.insert(events, `{copy:GetAttribute("EntryId")}:{copy.StateLabel.Text}:{tostring(copy.StopButton.Visible)}`)
	end
	check("C10 événements : sans StopLive ni Fortune (PROD), états et STOP des seuls événements live", table.concat(events, "|") == "Truck:ONE SHOT:false|Van:ONE SHOT:false|LuckRush:RUNNING 1:30:true", table.concat(events, "|"))
	local luck, cash, disco = byId(boostHolder, "Luck"), byId(boostHolder, "Cash"), byId(boostHolder, "Disco")
	check("C11 états : LUCK ×2 pour 1:40, CASH éteint", luck.StateLabel.Text == "×2 · 1:40 LEFT" and cash.StateLabel.Text == "OFF", luck.StateLabel.Text)
	check("C12 case × cachée sur une ligne de thème", disco.RowFactorBox.Visible == false and luck.RowFactorBox.Visible == true)
	check("C13 lignes des boosts montrées à un admin de la liste", boostHolder.Visible == true and section.BoostStatus.Text == "1 boost(s) running", section.BoostStatus.Text)

	-- Lancements (THIS SERVER par défaut).
	click(luck.LaunchButton)
	check("C14 LUCK vide : ×2, 15 min, ce serveur", last() == "AdminAbuseHere|2|Luck|15", last())
	click(section.ScopeAllButton)
	cash.RowFactorBox.Text = "3"
	cash.RowMinutesBox.Text = "3m"
	click(cash.LaunchButton)
	check("C15 CASH ×3 3m, tous les serveurs", last() == "AdminAbuse|3|Cash|3m", last())
	local before = #SENT
	cash.RowFactorBox.Text = "1"
	click(cash.LaunchButton)
	check("C16 ×1 : rien envoyé, message du serveur", #SENT == before and STATUS == "Multiplier must be ×0.1 to ×100, not ×1 (e.g. 2, 2.5, 0.5).", STATUS)
	cash.RowFactorBox.Text = "2"
	cash.RowMinutesBox.Text = "2 days"
	click(cash.LaunchButton)
	check("C17 durée illisible : rien envoyé", #SENT == before and string.sub(STATUS, 1, 17) == "Duration must be ", STATUS)
	click(disco.LaunchButton)
	check("C18 DISCO : le thème, durée par défaut, tous les serveurs", last() == "AdminAbuse|nil|Theme:Disco|nil", last())
	click(luck.StopButton)
	check("C19 STOP de LUCK", last() == "AdminAbuse|nil|Stop|Luck", last())
	before = #SENT
	click(disco.StopButton)
	check("C20 STOP de DISCO pas en cours : rien envoyé", #SENT == before and STATUS == "Not running.", STATUS)
	Workspace:SetAttribute("AdminAbuseTheme", "Disco")
	Workspace:SetAttribute("AdminAbuseThemeEndsAt", NOW + 60)
	click(disco.StopButton)
	check("C21 STOP de DISCO en cours : arrêt du thème", last() == "AdminAbuse|nil|Stop|Theme", last())
	click(byId(eventHolder, "Truck").LaunchButton)
	check("C22 camion, tous les serveurs : StartEventAll", last() == "StartEventAll|nil|Truck|nil", last())
	click(section.ScopeThisButton)
	click(byId(eventHolder, "Truck").LaunchButton)
	check("C23 camion, ce serveur : StartEvent", last() == "StartEvent|nil|Truck|nil", last())
	click(byId(eventHolder, "LuckRush").StopButton)
	check("C24 STOP de LUCK ×3, ce serveur : StopLive", last() == "StartEvent|nil|StopLive|nil", last())
	click(section.StopAllBoostsButton)
	check("C25 STOP ALL de l'admin abuse", last() == "AdminAbuse|nil|StopAll|nil", last())
end

-- 3. Préréglages (L-901 point 2, Admin/PanelV6) ---------------------------------------------------------------------------------
do
	local abuseSection = node("Frame", "AdminAbuseSection", body)
	local presetRow = node("Frame", "PresetRow", abuseSection)
	node("TextButton", "PresetButton", node("Frame", "Template", presetRow))
	local save = node("TextButton", "SavePresetButton", abuseSection)
	PanelV6.BindPresets(ctx, abuseSection, { template = nil, copies = {} })
	local made = copiesOf(presetRow)
	if ALLUME then
		check("C26 préréglages retirés : PresetRow et SAVE cachés, aucun bouton", PanelV6.PresetsRemoved() == true and PanelV6.PresetsOn() == false and presetRow.Visible == false and save.Visible == false and #made == 0)
	else
		check("K7 coupé : trois préréglages comme avant", PanelV6.PresetsRemoved() == false and PanelV6.PresetsOn() == true and presetRow.Visible == true and #made == 3, #made)
	end
end

-- 4. EVENTS sur tous les serveurs (L-901 point 3, Admin/PanelV5) ---------------------------------------------------------------
do
	local eventsSection = node("Frame", "EventsSection", body)
	node("TextButton", "ScopeThisButton", eventsSection)
	node("TextButton", "ScopeAllButton", eventsSection)
	local here = PanelV5.EventsScope(ctx)
	Workspace:SetAttribute("LiveEvent", nil)
	if ALLUME then
		check("C27 portée d'EVENTS : THIS SERVER par défaut", type(here) == "function" and here() == true)
		click(eventsSection.ScopeAllButton)
		check("C28 portée d'EVENTS : ALL SERVERS choisi", here() == false)
		PanelV5.EventClick(ctx, "Van", true)
		check("C29 EVENTS, ALL SERVERS : StartEventAll", last() == "StartEventAll|nil|Van|nil", last())
	else
		check("K8 coupé : pas de portée dans EVENTS", here == nil)
	end
	PanelV5.EventClick(ctx, "Van")
	check(P .. "30 EVENTS, ce serveur : StartEvent comme avant", last() == "StartEvent|nil|Van|nil", last())
end

print(`banc admin1412 {P} : {checks} vérification(s), {fails} échec(s)`)
