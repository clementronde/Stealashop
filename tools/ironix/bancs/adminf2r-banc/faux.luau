-- Banc adminf2r : faux Roblox client, assez pour faire tourner le VRAI AdminController et ses modules Admin/* (PanelV5, PanelV6,
-- PanelV6b, PanelV7, TargetBoosts, PanelF2R) sur un faux PlayerGui. Écran F2R : construit depuis le SPEC du script de Clément
-- (tools/clement/f2r_ui_admin_pret.luau, collé avant ce fichier par run.sh : fonction SPEC_FN). Ancien écran : OLD_SCREEN() plus bas.
-- Remotes, Motion et AdminLists bouchés ; Config/Admin, AdminAbuse, AdminAnnounce, AdminTarget, LiveEvents, Titles, Features,
-- Format et Contract/Find : les vrais (SOURCES). Les commandes envoyées sont notées dans SENT (AdminCommand), PANEL (AdminPanel),
-- POLLS (AdminPoll).

local checks, fails = 0, 0
function check(label, cond, detail)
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
function finish(name)
	print(`banc adminf2r {name} : {checks} vérification(s), {fails} échec(s)`)
end

-- Signaux ---------------------------------------------------------------------------------------------------------------------
function signal()
	local s = { fns = {} }
	function s:Connect(fn)
		table.insert(s.fns, fn)
		return {
			Connected = true,
			Disconnect = function()
				local i = table.find(s.fns, fn)
				if i then
					table.remove(s.fns, i)
				end
			end,
		}
	end
	function s:Fire(...)
		for _, fn in table.clone(s.fns) do
			fn(...)
		end
	end
	return s
end

-- Instances : ClassName, Name, kids, attrs, _parent, _sig en brut ; les propriétés dans `props` (pour leurs signaux) ------------
local PARENTS = {
	TextButton = "GuiButton",
	ImageButton = "GuiButton",
	GuiButton = "GuiObject",
	TextLabel = "GuiObject",
	TextBox = "GuiObject",
	Frame = "GuiObject",
	ImageLabel = "GuiObject",
	ScrollingFrame = "GuiObject",
	CanvasGroup = "GuiObject",
	GuiObject = "GuiBase2d",
	ScreenGui = "LayerCollector",
	LayerCollector = "GuiBase2d",
	GuiBase2d = "Instance",
}
Node = {}
local RAW = { ClassName = true, Name = true, kids = true, attrs = true, _parent = true, _sig = true, props = true }
Node.__index = function(t, k)
	local m = rawget(Node, k)
	if m ~= nil then
		return m
	end
	if k == "Parent" then
		return rawget(t, "_parent")
	end
	local props = rawget(t, "props")
	if props[k] ~= nil then
		return props[k]
	end
	if k == "InputBegan" or k == "ChildAdded" then
		local sigs = rawget(t, "_sig")
		sigs[k] = sigs[k] or signal()
		return sigs[k]
	end
	for _, c in rawget(t, "kids") do
		if c.Name == k then
			return c
		end
	end
	return nil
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
		local sig = rawget(parent, "_sig").ChildAdded
		if sig then
			sig:Fire(n)
		end
	end
end
Node.__newindex = function(t, k, v)
	if k == "Parent" then
		setParent(t, v)
	elseif RAW[k] then
		rawset(t, k, v)
	else
		local props = rawget(t, "props")
		local old = props[k]
		props[k] = v
		local sig = rawget(t, "_sig")["prop:" .. k]
		if sig and old ~= v then
			sig:Fire()
		end
	end
end
function node(class, name, parent)
	local n = setmetatable({ ClassName = class, Name = name or class, kids = {}, attrs = {}, _sig = {}, props = { Visible = true, Text = "", LayoutOrder = 0 } }, Node)
	if parent then
		n.Parent = parent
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
function Node:FindFirstChildOfClass(class)
	for _, k in self.kids do
		if k.ClassName == class then
			return k
		end
	end
	return nil
end
function Node:WaitForChild(n)
	return assert(self:FindFirstChild(n), "WaitForChild " .. n)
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
function Node:GetAttributes()
	return table.clone(self.attrs)
end
function Node:SetAttribute(a, v)
	local old = self.attrs[a]
	self.attrs[a] = v
	local sig = rawget(self, "_sig")["attr:" .. a]
	if sig and old ~= v then
		sig:Fire()
	end
end
function Node:GetAttributeChangedSignal(a)
	local sigs = rawget(self, "_sig")
	sigs["attr:" .. a] = sigs["attr:" .. a] or signal()
	return sigs["attr:" .. a]
end
function Node:GetPropertyChangedSignal(p)
	local sigs = rawget(self, "_sig")
	sigs["prop:" .. p] = sigs["prop:" .. p] or signal()
	return sigs["prop:" .. p]
end
function Node:IsFocused()
	return false
end
function Node:CaptureFocus() end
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
function Node:Clone()
	local copy = setmetatable({ ClassName = self.ClassName, Name = self.Name, kids = {}, attrs = table.clone(self.attrs), _sig = {}, props = table.clone(rawget(self, "props")) }, Node)
	for _, kid in self.kids do
		local c = kid:Clone()
		c.Parent = copy
	end
	return copy
end
function Node:Destroy()
	self.Parent = nil
end
function Node:GetFullName()
	local parts = {}
	local n = self
	while n do
		table.insert(parts, 1, n.Name)
		n = rawget(n, "_parent")
	end
	return table.concat(parts, ".")
end

-- Types de Roblox (assez pour le SPEC et le code) ---------------------------------------------------------------------------
UDim2 = {
	new = function(xs, xo, ys, yo)
		return { X = { Scale = xs or 0, Offset = xo or 0 }, Y = { Scale = ys or 0, Offset = yo or 0 } }
	end,
}
UDim2.fromScale = function(x, y)
	return UDim2.new(x, 0, y, 0)
end
UDim2.fromOffset = function(x, y)
	return UDim2.new(0, x, 0, y)
end
UDim = { new = function(s, o) return { Scale = s, Offset = o } end }
Vector2 = { new = function(x, y) return { X = x, Y = y } end, zero = { X = 0, Y = 0 } }
Color3 = { fromRGB = function() return {} end, new = function() return {} end, fromHex = function() return {} end }
ColorSequence = { new = function() return {} end }
ColorSequenceKeypoint = { new = function() return {} end }
NumberSequence = { new = function() return {} end }
NumberSequenceKeypoint = { new = function() return {} end }
Font = { new = function() return {} end }
Rect = { new = function() return {} end }
NumberRange = { new = function() return {} end }
IMG = {}
FakeEnum = setmetatable({}, { __index = function(_, k)
	return setmetatable({}, { __index = function(_, v) return k .. "." .. v end })
end })
Enum = FakeEnum
FakeInstance = {
	new = function(class)
		if class == "BindableEvent" then
			local event = signal()
			return { Event = event, Fire = function(_, ...) event:Fire(...) end, Destroy = function() end }
		end
		return node(class, class)
	end,
}

-- Écran F2R depuis le SPEC du script de Clément (n = nom, c = classe, a = attributs, p = propriétés, k = enfants).
local function build(spec, parent)
	local n = node(spec.c, spec.n or spec.c)
	for k, v in spec.a or {} do
		n.attrs[k] = v
	end
	for k, v in spec.p or {} do
		rawget(n, "props")[k] = v
	end
	for _, kid in spec.k or {} do
		build(kid, n)
	end
	n.Parent = parent
	return n
end
function F2R_SCREEN(name)
	local gui = node("ScreenGui", name or "UI_Admin_F2R")
	gui.Enabled = false
	for _, spec in SPEC_FN() do
		build(spec, gui)
	end
	return gui
end

-- Ancien écran (noms de Contract/UI pour UI_Admin, onglets à attribut Page comme le DEV du 15/12), sans décor.
function OLD_SCREEN()
	local gui = node("ScreenGui", "UI_Admin")
	gui.Enabled = true
	local root = node("Frame", "Root", gui)
	local header = node("Frame", "Header", root)
	node("TextButton", "CloseButton", header)
	local bar = node("Frame", "ContextBar", header)
	local chip = node("Frame", "EnvChip", bar)
	node("TextLabel", "EnvLabel", chip)
	local context = node("Frame", "TargetContext", bar)
	node("ImageLabel", "TargetAvatar", context)
	node("TextLabel", "TargetNameLabel", context)
	node("TextLabel", "StatusLabel", root)
	local body = node("ScrollingFrame", "Body", root)
	local function list(parent, name)
		local frame = node("ScrollingFrame", name, parent)
		local t = node("TextButton", "Template", frame)
		t.Visible = false
		node("TextLabel", "EntryName", t)
		local s = node("Frame", "Selected", t)
		s.Visible = false
		return frame
	end
	local stats = node("Frame", "StatsSection", body)
	for _, row in { "Cash", "Speed" } do
		local r = node("Frame", row .. "Row", stats)
		node("TextBox", row .. "Box", r)
		node("TextButton", "Give" .. row .. "Button", r)
	end
	local base = node("Frame", "BaseSection", body)
	for _, row in { "Treadmill", "ShopLevel", "Rayons" } do
		local r = node("Frame", row .. "Row", base)
		node("TextBox", row .. "Box", r)
		node("TextButton", "Set" .. row .. "Button", r)
	end
	local give = node("Frame", "GiveSection", body)
	local kinds = node("Frame", "KindRow", give)
	for _, kind in { "Item", "Box", "Aura", "Trail", "Potion", "Gamepass" } do
		local b = node("TextButton", kind .. "KindButton", kinds)
		local s = node("Frame", "Selected", b)
		s.Visible = false
	end
	local search = node("Frame", "SearchRow", give)
	node("TextBox", "SearchBox", search)
	list(give, "ChoiceList")
	node("TextLabel", "MutationTitle", give)
	list(give, "MutationList")
	local giveRow = node("Frame", "GiveRow", give)
	node("TextButton", "GiveButton", giveRow)
	list(node("Frame", "EventsSection", body), "EventList")
	list(node("Frame", "TeleportSection", body), "ZoneList")
	local danger = node("Frame", "DangerSection", body)
	local resetRow = node("Frame", "ResetRow", danger)
	local reset = node("TextButton", "ResetProfileButton", resetRow)
	local label = node("TextLabel", "Label", reset)
	label.Text = "RESET PROFILE"
	local target = node("Frame", "TargetSection", body)
	node("TextLabel", "TargetLabel", target)
	list(target, "PlayerList")
	local tabs = node("ScrollingFrame", "Tabs", root)
	for order, info in { { "PlayersTab", "TargetSection" }, { "GiveTab", "GiveSection" }, { "StatsTab", "StatsSection" }, { "TeleportTab", "TeleportSection" }, { "EventsTab", "EventsSection" }, { "ResetTab", "DangerSection" } } do
		local tab = node("TextButton", info[1], tabs)
		tab.LayoutOrder = order
		tab:SetAttribute("Page", info[2])
		local ring = node("Frame", "TabSelected", tab)
		ring.Visible = false
	end
	return gui
end

-- Arbre du jeu --------------------------------------------------------------------------------------------------------------
Workspace = node("Workspace", "Workspace")
function Workspace:GetServerTimeNow()
	return 1000000
end
LOCAL = node("Player", "Admin")
LOCAL.UserId = 1
LOCAL.DisplayName = "Admin"
PLAYER_GUI = node("PlayerGui", "PlayerGui", LOCAL)
BOB = node("Player", "Bob")
BOB.UserId = 2
BOB.DisplayName = "Bobby"
PLAYERS = { LOCAL }
local PlayersService = node("Players", "Players")
PlayersService.LocalPlayer = LOCAL
PlayersService.PlayerAdded = signal()
PlayersService.PlayerRemoving = signal()
function PlayersService:GetPlayers()
	return table.clone(PLAYERS)
end
function PlayersService:GetUserThumbnailAsync(id)
	return "rbxthumb://" .. tostring(id)
end
function PlayersService:GetNameFromUserIdAsync(id)
	return "user" .. tostring(id)
end
function addPlayer(p)
	table.insert(PLAYERS, p)
	p.Parent = PlayersService
	PlayersService.PlayerAdded:Fire(p)
end
LOCAL.Parent = PlayersService

local RS = node("ReplicatedStorage", "ReplicatedStorage")
local SharedF = node("Folder", "Shared", RS)
local ConfigF = node("Folder", "Config", SharedF)
local ContractF = node("Folder", "Contract", SharedF)
local NetF = node("Folder", "Net", SharedF)
local ClientF = node("Folder", "Client")
local ControllersF = node("Folder", "Controllers", ClientF)
local AdminF = node("Folder", "Admin", ControllersF)
local UIF = node("Folder", "UI", ControllersF)

local function module(name, parent, path)
	if path ~= nil and SOURCES[path] == nil then
		return nil -- module absent de cet arbre (ex. PanelF2R sur la base) : comme dans le jeu
	end
	local m = node("ModuleScript", name, parent)
	rawset(m, "_src", path)
	return m
end
for _, name in { "Admin", "AdminAbuse", "AdminAnnounce", "AdminTarget", "LiveEvents", "Titles", "Features", "DeepFreeze" } do
	module(name, ConfigF, `src/shared/Config/{name}.luau`)
end
module("ProductIds", ConfigF)
module("Find", ContractF, "src/shared/Contract/Find.luau")
module("Format", SharedF, "src/shared/Format.luau")
module("AdminLists", SharedF)
module("Net", NetF)
module("Motion", UIF)
for _, name in { "PanelV5", "PanelV6", "PanelV6b", "PanelV7", "TargetBoosts", "PanelF2R" } do
	module(name, AdminF, `src/client/Controllers/Admin/{name}.luau`)
end
local ControllerModule = module("AdminController", ControllersF, "src/client/Controllers/AdminController.luau")

-- Bouchons ------------------------------------------------------------------------------------------------------------------
SENT, PANEL, POLLS, ANNOUNCES = {}, {}, {}, {}
NET = {
	Client = {
		AdminCommand = { Fire = function(_, id, who, value, text, text2)
			table.insert(SENT, { id = id, who = who, value = value, text = text, text2 = text2 })
		end },
		AdminResult = signal(),
		AdminPanel = { Fire = function(_, tab, a, b, c)
			table.insert(PANEL, { tab = tab, a = a, b = b, c = c })
		end },
		AdminPanelData = signal(),
		AdminPoll = { Fire = function(_, ...)
			table.insert(POLLS, { ... })
		end },
		PollState = signal(),
		AdminAnnounce = { Fire = function(_, ...)
			table.insert(ANNOUNCES, { ... })
		end },
	},
}
local CLICKS = setmetatable({}, { __mode = "k" })
local Motion = {}
function Motion.Activated(button)
	assert(type(button) == "table" and button.IsA and button:IsA("GuiButton"), "Motion.Activated : pas un bouton")
	CLICKS[button] = CLICKS[button] or signal()
	return CLICKS[button]
end
function Motion.Open(gui)
	gui.Enabled = true
end
function Motion.Close(gui)
	gui.Enabled = false
end
function Motion.SetCloser() end
local LISTS = {
	Items = { { Id = "HotDog", Label = "Hot Dog" }, { Id = "Burger", Label = "Burger" } },
	Boxes = { { Id = "Rare", Label = "Rare" } },
	Auras = { { Id = "Fire", Label = "Fire" } },
	Trails = { { Id = "Spark", Label = "Spark" } },
	Potions = { { Id = "Luck", Label = "Luck potion" } },
	Gamepasses = { { Id = "VIP", Label = "VIP" } },
	Mutations = { { Id = "", Label = "None" }, { Id = "Gold", Label = "Gold" }, { Id = "Big", Label = "Big" } },
	Events = { { Id = "Van", Label = "Armored van" }, { Id = "LuckRush", Label = "Luck rush" }, { Id = "StopLive", Label = "Stop live" } },
	Zones = { { Id = "0", Label = "Safe zone" }, { Id = "1", Label = "Zone 1" } },
}
local AdminLists = {
	Entries = function(kind)
		return table.clone(LISTS[kind] or {})
	end,
	Has = function()
		return true
	end,
}
PRODUCT = { IsDev = true }
FEATURE_OVERRIDES = FEATURE_OVERRIDES or {}
DECODE = {}
local HttpService = { JSONDecode = function(_, json)
	return assert(DECODE[json], json)
end }
local services = {
	Players = PlayersService,
	ReplicatedStorage = RS,
	Workspace = Workspace,
	HttpService = HttpService,
	RunService = { IsStudio = function() return false end },
}
local game = {}
function game:GetService(n)
	return assert(services[n], n)
end

-- task : spawn tout de suite ; wait dans une coroutine la met en attente jusqu'à pump().
local waiting = {}
local fakeTask = {
	spawn = function(fn, ...)
		local co = coroutine.create(fn)
		local ok, err = coroutine.resume(co, ...)
		assert(ok, err)
	end,
	wait = function()
		local co = coroutine.running()
		if co and coroutine.isyieldable() then
			table.insert(waiting, co)
			coroutine.yield()
		end
	end,
	delay = function() end,
	defer = function(fn, ...)
		fn(...)
	end,
}
function pump()
	local list = waiting
	waiting = {}
	for _, co in list do
		if coroutine.status(co) == "suspended" then
			local ok, err = coroutine.resume(co)
			assert(ok, err)
		end
	end
end

local cache = {}
local req
req = function(m)
	if cache[m] ~= nil then
		return cache[m]
	end
	local value
	if m.Name == "ProductIds" then
		value = PRODUCT
	elseif m.Name == "AdminLists" then
		value = AdminLists
	elseif m.Name == "Net" then
		value = NET
	elseif m.Name == "Motion" then
		value = Motion
	else
		local path = assert(rawget(m, "_src"), m.Name)
		local fn = assert(loadstring(assert(SOURCES[path], path), "=" .. m.Name))
		setfenv(fn, setmetatable({
			game = game,
			script = m,
			require = req,
			Instance = FakeInstance,
			Enum = FakeEnum,
			task = fakeTask,
			workspace = Workspace,
		}, { __index = getfenv(1) }))
		value = fn()
		if m.Name == "Features" then
			value = table.clone(value)
			for k, v in FEATURE_OVERRIDES do
				value[k] = v
			end
		end
	end
	cache[m] = value
	return value
end

-- Outils des tests ----------------------------------------------------------------------------------------------------------
function click(button)
	local s = CLICKS[button]
	assert(s and #s.fns > 0, "bouton pas branché : " .. (if button then button:GetFullName() else "nil"))
	s:Fire()
end
function branched(button)
	local s = CLICKS[button]
	return s ~= nil and #s.fns > 0
end
function tap(frame)
	frame.InputBegan:Fire({ UserInputType = FakeEnum.UserInputType.MouseButton1 })
end
function find(root, path)
	local current = root
	for segment in string.gmatch(path, "[^%.]+") do
		if current == nil then
			return nil
		end
		current = current:FindFirstChild(segment, true)
	end
	return current
end
function copies(holder)
	local list = {}
	for _, child in holder:GetChildren() do
		if child.Name ~= "Template" and child:IsA("GuiObject") and (child:GetAttribute("EntryId") ~= nil or child:GetAttribute("V6Copy") == true) then
			table.insert(list, child)
		end
	end
	table.sort(list, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	return list
end
function last(list)
	local s = list[#list]
	if s == nil then
		return "nil"
	end
	local who = if s.who then s.who.Name else "nil"
	return `{s.id}|{who}|{tostring(s.value)}|{tostring(s.text)}|{tostring(s.text2)}`
end
function startController()
	local controller = req(ControllerModule)
	controller.Start()
	return controller
end
function hud()
	local gui = node("ScreenGui", "UI_HUD")
	local button = node("TextButton", "AdminButton", gui)
	node("TextLabel", "AdminLabel", button)
	gui.Parent = PLAYER_GUI
	return button
end
function adminAttributes()
	LOCAL:SetAttribute("IsAdmin", true)
	LOCAL:SetAttribute("AdminAbuseOn", true)
	LOCAL:SetAttribute("AdminAbuseThemesOn", true)
	LOCAL:SetAttribute("AdminTargetOn", true)
	LOCAL:SetAttribute("AdminAnnounceOn", true)
	LOCAL:SetAttribute("AdminEnv", "DEV")
	LOCAL:SetAttribute("AdminPanelTabs", "Log,Mail,Switches,Poll,Titles")
	LOCAL:SetAttribute("Cash", 1250000)
	LOCAL:SetAttribute("Speed", 3400)
	LOCAL:SetAttribute("TreadmillLevel", 7)
end
