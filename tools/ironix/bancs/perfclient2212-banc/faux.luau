-- Banc perfclient2212 : faux Roblox minimal (arbre d'instances, tags, signaux, vecteurs), avec compteurs d'appels.
local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC " .. label)
	end
end
local count = { walked = 0, queries = 0, classFind = 0, decoded = 0, lucks = 0, records = 0 }
local function resetCount()
	for k in count do
		count[k] = 0
	end
end
local function load(source, name, env)
	local fn = assert(loadstring(source, name))
	setfenv(fn, setmetatable(env, { __index = _G }))
	return fn()
end

local V = {}
local function vec(x, y, z)
	return setmetatable({ X = x, Y = y, Z = z }, V)
end
V.__index = function(v, k)
	return if k == "Magnitude" then math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z) else nil
end
V.__add = function(a, b) return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V.__sub = function(a, b) return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V.__mul = function(a, k) return vec(a.X * k, a.Y * k, a.Z * k) end
V.__div = function(a, k) return vec(a.X / k, a.Y / k, a.Z / k) end
local Vector3Fake = { new = vec, zero = vec(0, 0, 0) }
-- CFrame sans rotation : le banc ne juge que les textes et les états, pas les poses.
local C = {}
C.__index = C
local function cf(x, y, z)
	return setmetatable({ Position = if type(x) == "table" then x else vec(x or 0, y or 0, z or 0) }, C)
end
C.__mul = function(a, b) return cf(a.Position + b.Position) end
function C:Inverse() return cf(self.Position * -1) end
function C:PointToObjectSpace(p) return p - self.Position end
local CFrameFake = { new = cf, Angles = function() return cf(0, 0, 0) end, fromAxisAngle = function() return cf(0, 0, 0) end, identity = cf(0, 0, 0) }

local function signal()
	local s = { list = {} }
	function s:Connect(fn)
		table.insert(self.list, fn)
		return { Disconnect = function()
			local i = table.find(s.list, fn)
			if i then table.remove(s.list, i) end
		end }
	end
	function s:Fire(...)
		for _, fn in table.clone(self.list) do fn(...) end
	end
	return s
end

local PARENT_CLASS = {
	Part = "BasePart", BasePart = "PVInstance", Model = "PVInstance", PointLight = "Light", SpotLight = "Light",
	TextLabel = "GuiObject", TextButton = "GuiButton", GuiButton = "GuiObject", Frame = "GuiObject", BillboardGui = "LayerCollector",
}
local function isA(class, wanted)
	while class do
		if class == wanted then return true end
		class = PARENT_CLASS[class]
	end
	return wanted == "Instance"
end
local tags, tagAdded, tagRemoved = {}, {}, {}
local function signalOf(map, key)
	map[key] = map[key] or signal()
	return map[key]
end
local M = {}
local meta = {}
local function new(class, name, parent, props, attributes)
	local o = setmetatable({ _p = props or {}, _a = attributes or {}, _c = {}, _s = {}, _as = {}, ClassName = class }, meta)
	o._p.Name = name
	if parent then o.Parent = parent end
	return o
end
meta.__index = function(o, k)
	if M[k] then return M[k] end
	local p = rawget(o, "_p")
	if p[k] ~= nil then return p[k] end
	if k == "DescendantAdded" or k == "AncestryChanged" or k == "ChildAdded" or k == "MouseEnter" or k == "MouseLeave" or k == "InputBegan"
		or k == "Activated" or k == "Destroying" or k == "Triggered" then
		return signalOf(rawget(o, "_s"), k)
	end
	return nil
end
meta.__newindex = function(o, k, v)
	if k == "Parent" then
		local old = o._p.Parent
		if old then table.remove(old._c, table.find(old._c, o)) end
		o._p.Parent = v
		if v then
			table.insert(v._c, o)
			local up = v
			while up do
				if up._s.DescendantAdded then
					up._s.DescendantAdded:Fire(o)
					for _, d in o:List() do up._s.DescendantAdded:Fire(d) end
				end
				up = up._p.Parent
			end
		end
		return
	end
	o._p[k] = v
end
function M:List()
	local out = {}
	local function walk(node)
		for _, child in node._c do
			table.insert(out, child)
			walk(child)
		end
	end
	walk(self)
	return out
end
function M:IsA(class) return isA(self.ClassName, class) end
function M:GetChildren() return table.clone(self._c) end
function M:GetDescendants()
	local out = self:List()
	count.walked += #out
	return out
end
function M:QueryDescendants(selector)
	count.queries += 1
	local out = {}
	for _, d in self:List() do
		for one in string.gmatch(selector, "[^,%s]+") do
			if (string.sub(one, 1, 1) == "#" and d._p.Name == string.sub(one, 2)) or d:IsA(one) then
				table.insert(out, d)
				break
			end
		end
	end
	count.walked += #out
	return out
end
function M:FindFirstChild(name, deep)
	for _, child in if deep then self:List() else self._c do
		if child._p.Name == name then return child end
	end
	return nil
end
M.WaitForChild = M.FindFirstChild
function M:FindFirstChildOfClass(class)
	count.classFind += 1
	for _, child in self._c do
		if child.ClassName == class then return child end
	end
	return nil
end
function M:FindFirstChildWhichIsA(class, deep)
	for _, child in if deep then self:List() else self._c do
		if child:IsA(class) then return child end
	end
	return nil
end
function M:FindFirstAncestorOfClass(class)
	local node = self._p.Parent
	while node and node.ClassName ~= class do node = node._p.Parent end
	return node
end
function M:IsDescendantOf(other)
	local node = self._p.Parent
	while node do
		if node == other then return true end
		node = node._p.Parent
	end
	return false
end
function M:GetAttribute(k) return self._a[k] end
function M:SetAttribute(k, v)
	self._a[k] = v
	if self._as[k] then self._as[k]:Fire() end
end
function M:GetAttributeChangedSignal(k) return signalOf(self._as, k) end
function M:GetFullName() return self._p.Name end
function M:GetPivot() return self._p.CFrame or cf(0, 0, 0) end
function M:PivotTo(c) self._p.CFrame = c end
function M:GetExtentsSize() return vec(4, 4, 4) end
function M:Clone()
	local copy = new(self.ClassName, self._p.Name, nil, table.clone(self._p), table.clone(self._a))
	copy._p.Parent = nil
	for _, child in self._c do child:Clone().Parent = copy end
	return copy
end
function M:Destroy()
	self.Parent = nil
end
local CollectionService = {
	GetTagged = function(_, tag) return table.clone(tags[tag] or {}) end,
	HasTag = function(_, o, tag) return table.find(tags[tag] or {}, o) ~= nil end,
	GetInstanceAddedSignal = function(_, tag) return signalOf(tagAdded, tag) end,
	GetInstanceRemovedSignal = function(_, tag) return signalOf(tagRemoved, tag) end,
}
local function addTag(o, tag)
	tags[tag] = tags[tag] or {}
	table.insert(tags[tag], o)
	signalOf(tagAdded, tag):Fire(o)
end
local function clearTags()
	table.clear(tags) table.clear(tagAdded) table.clear(tagRemoved)
end
-- Images irrégulières (12 à 33 ms), toujours les mêmes.
local function frames(seconds, fn)
	local seed, t = 7, 0
	while t < seconds do
		seed = (seed * 1103515245 + 12345) % 2147483648
		local dt = 0.012 + 0.021 * (seed / 2147483648)
		t += dt
		fn(t, dt)
	end
end
local function perfLite(features)
	local live = {
		On = function(n) return features[n] == true or features[n .. "Dev"] == true end,
		OnChanged = function(fn) features.listener = fn end,
	}
	return load(PERFLITE, "PerfLite", {
		script = { Parent = { WaitForChild = function() return live end } }, require = function(m) return m end, workspace = {},
	})
end
-- Faux ReplicatedStorage.Shared : `value` porte la table rendue par require ; FindFirstChild ne rend que ce qui est donné.
local function moduleOf(name, value)
	return { value = value, IsA = function(_, c) return c == "ModuleScript" end, Name = name }
end
local function folderOf(map)
	local kids = {}
	for name, value in map do
		kids[name] = if type(value) == "table" and value.folder then folderOf(value.folder) else moduleOf(name, value)
	end
	return {
		WaitForChild = function(_, n) return kids[n] or error("module absent du banc : " .. n) end,
		FindFirstChild = function(_, n) return kids[n] end,
		IsA = function() return false end,
	}
end
local function requireFake(m) return m.value end
local OFF = {}
