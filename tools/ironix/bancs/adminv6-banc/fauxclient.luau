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

-- Banc adminv6 : faux Roblox client (copie de adminv5-banc/tests.client.luau, lignes 4 à 276, + IsDescendantOf, PanelV6).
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
	PanelV6 = "src/client/Controllers/Admin/PanelV6.luau",
}
for _, n in { "Admin", "AdminAbuse", "LiveEvents", "DeepFreeze", "Features", "ProductIds", "Upgrades", "Balance" } do
	node("ModuleScript", n, ConfigF)
end
node("ModuleScript", "Find", ContractF)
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
	query = function(tab, a, b, c)
		table.insert(QUERIES, { tab = tab, a = a, b = b, c = c })
	end,
}
QUERIES = {}
local function sent(i)
	local s = SENT[i]
	return if s then `{s.id}|{tostring(s.value)}|{tostring(s.text)}|{tostring(s.text2)}` else "nil"
end
