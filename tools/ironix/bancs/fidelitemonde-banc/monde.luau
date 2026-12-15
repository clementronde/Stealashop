--!nocheck
-- Faux Roblox minimal du banc fidelitemonde (audit copie conforme du 15/12, effets du monde) : Vector3, CFrame (avec
-- PointToWorldSpace, PointToObjectSpace, VectorToWorldSpace), Color3, instances (attributs et leurs signaux, enfants,
-- descendants, Clone, Destroy, Emit compté, écritures comptées par propriété), Model (GetPivot, PivotTo, ScaleTo),
-- RaycastParams et Workspace:Raycast (pavés droits, filtre Include, CanQuery respecté comme Roblox), Players,
-- CollectionService, RunService.Heartbeat, task.defer, et require de vrais modules du dépôt (SOURCES[chemin]).

CHECKS, FAILS = 0, 0
function check(cond, label, detail)
	CHECKS += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		FAILS += 1
		print("ÉCHEC " .. label .. (if detail ~= nil then " (" .. tostring(detail) .. ")" else ""))
	end
end
function near(a, b, eps)
	return math.abs(a - b) <= (eps or 1e-6)
end

-- Vector3 ---------------------------------------------------------------------------------------
local V = {}
local function vec(x, y, z)
	return setmetatable({ X = x, Y = y, Z = z }, V)
end
V.__index = function(v, k)
	if k == "Magnitude" then
		return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
	elseif k == "Unit" then
		local m = math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
		return vec(v.X / m, v.Y / m, v.Z / m)
	elseif k == "Dot" then
		return function(a, b)
			return a.X * b.X + a.Y * b.Y + a.Z * b.Z
		end
	elseif k == "Cross" then
		return function(a, b)
			return vec(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X)
		end
	end
	return nil
end
V.__add = function(a, b)
	return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
V.__sub = function(a, b)
	return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
V.__unm = function(a)
	return vec(-a.X, -a.Y, -a.Z)
end
V.__mul = function(a, b)
	if type(a) == "number" then
		a, b = b, a
	end
	return vec(a.X * b, a.Y * b, a.Z * b)
end
V.__div = function(a, b)
	return vec(a.X / b, a.Y / b, a.Z / b)
end
V.__eq = function(a, b)
	return a.X == b.X and a.Y == b.Y and a.Z == b.Z
end
V.__tostring = function(v)
	return string.format("(%.4f, %.4f, %.4f)", v.X, v.Y, v.Z)
end
Vector3 = {
	new = function(x, y, z)
		return vec(x or 0, y or 0, z or 0)
	end,
	zero = vec(0, 0, 0),
	xAxis = vec(1, 0, 0),
	yAxis = vec(0, 1, 0),
	zAxis = vec(0, 0, 1),
}
function nearV(a, b, eps)
	return (a - b).Magnitude <= (eps or 1e-6)
end

-- CFrame ----------------------------------------------------------------------------------------
local C = {}
local function cfr(p, rx, ry, rz)
	return setmetatable({ _p = p, _x = rx, _y = ry, _z = rz }, C)
end
local function rot(c, v)
	return c._x * v.X + c._y * v.Y + c._z * v.Z
end
local function invRot(c, v)
	return vec(c._x:Dot(v), c._y:Dot(v), c._z:Dot(v))
end
local function mul(a, b)
	return cfr(a._p + rot(a, b._p), rot(a, b._x), rot(a, b._y), rot(a, b._z))
end
local function inverse(c)
	local x, y, z = invRot(c, Vector3.xAxis), invRot(c, Vector3.yAxis), invRot(c, Vector3.zAxis)
	local inv = cfr(vec(0, 0, 0), x, y, z)
	return cfr(-rot(inv, c._p), x, y, z)
end
C.__index = function(c, k)
	if k == "Position" then
		return c._p
	elseif k == "Rotation" then
		return cfr(vec(0, 0, 0), c._x, c._y, c._z)
	elseif k == "RightVector" then
		return c._x
	elseif k == "UpVector" then
		return c._y
	elseif k == "LookVector" then
		return -c._z
	elseif k == "ToObjectSpace" then
		return function(a, b)
			return mul(inverse(a), b)
		end
	elseif k == "PointToWorldSpace" then
		return function(a, v)
			return a._p + rot(a, v)
		end
	elseif k == "PointToObjectSpace" then
		return function(a, v)
			return invRot(a, v - a._p)
		end
	elseif k == "VectorToWorldSpace" then
		return function(a, v)
			return rot(a, v)
		end
	elseif k == "Inverse" then
		return inverse
	end
	return nil
end
C.__mul = function(a, b)
	if getmetatable(b) == V then
		return a._p + rot(a, b)
	end
	return mul(a, b)
end
C.__add = function(a, b)
	return cfr(a._p + b, a._x, a._y, a._z)
end
C.__tostring = function(c)
	return "CFrame" .. tostring(c._p)
end
local function axisAngle(axis, angle)
	local u = axis.Unit
	local co, s = math.cos(angle), math.sin(angle)
	local function r(v)
		return v * co + u:Cross(v) * s + u * (u:Dot(v) * (1 - co))
	end
	return cfr(vec(0, 0, 0), r(Vector3.xAxis), r(Vector3.yAxis), r(Vector3.zAxis))
end
CFrame = {
	new = function(x, y, z)
		local p = if type(x) == "number" then vec(x, y, z) else (x or vec(0, 0, 0))
		return cfr(p, vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1))
	end,
	Angles = function(x, y, z) -- Roblox : Rx * Ry * Rz
		return mul(mul(axisAngle(Vector3.xAxis, x), axisAngle(Vector3.yAxis, y)), axisAngle(Vector3.zAxis, z))
	end,
}
CFrame.identity = CFrame.new()

-- Color3 ----------------------------------------------------------------------------------------
local K = {}
local function col(r, g, b)
	return setmetatable({ R = r, G = g, B = b }, K)
end
K.__index = {
	Lerp = function(a, b, t)
		return col(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
	end,
}
K.__eq = function(a, b)
	return a.R == b.R and a.G == b.G and a.B == b.B
end
Color3 = {
	new = function(r, g, b)
		return col(r or 0, g or 0, b or 0)
	end,
	fromRGB = function(r, g, b)
		return col(r / 255, g / 255, b / 255)
	end,
	fromHex = function(h)
		return col(tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255)
	end,
}
Random = {
	new = function()
		return {
			NextNumber = function(_, a, b)
				return a + (b - a) * math.random()
			end,
			NextInteger = function(_, a, b)
				return math.random(a, b)
			end,
		}
	end,
}
Enum = setmetatable({}, {
	__index = function(_, cat)
		return setmetatable({}, {
			__index = function(_, item)
				return "Enum." .. cat .. "." .. item
			end,
		})
	end,
})

-- task.defer, signaux ---------------------------------------------------------------------------
local DEFERRED = {}
task = {
	defer = function(f, ...)
		table.insert(DEFERRED, { f, { ... } })
	end,
}
function flush()
	while #DEFERRED > 0 do
		local item = table.remove(DEFERRED, 1)
		item[1](table.unpack(item[2]))
	end
end
function newSignal()
	local s = { _f = {} }
	function s:Connect(f)
		local entry = { f = f }
		table.insert(self._f, entry)
		return {
			Disconnect = function()
				entry.f = nil
			end,
		}
	end
	function s:Fire(...)
		for _, e in table.clone(self._f) do
			if e.f then
				e.f(...)
			end
		end
	end
	return s
end

-- Instances -------------------------------------------------------------------------------------
local CLASS_PARENTS = {
	Part = "BasePart",
	MeshPart = "BasePart",
	UnionOperation = "BasePart",
	PointLight = "Light",
	SpotLight = "Light",
	SurfaceLight = "Light",
}
local DEFAULTS = {
	Part = function()
		return {
			CFrame = CFrame.new(),
			Size = vec(1, 1, 1),
			Color = col(0.6, 0.6, 0.6),
			Transparency = 0,
			Anchored = true,
			CanCollide = true,
			CanQuery = true,
			CanTouch = true,
			CastShadow = true,
		}
	end,
	Texture = function()
		return { OffsetStudsV = 0, StudsPerTileV = 2 }
	end,
	ParticleEmitter = function()
		return { Enabled = true, Rate = 0 }
	end,
	PointLight = function()
		return { Brightness = 1, Enabled = true }
	end,
	Attachment = function()
		return { Position = vec(0, 0, 0) }
	end,
}
DEFAULTS.MeshPart = DEFAULTS.Part
DEFAULTS.UnionOperation = DEFAULTS.Part

local I = {}
local function isDescendantOf(self, other)
	local p = rawget(self, "_parent")
	while p do
		if p == other then
			return true
		end
		p = rawget(p, "_parent")
	end
	return false
end
I.IsDescendantOf = isDescendantOf
function I.IsA(self, c)
	return self.ClassName == c or CLASS_PARENTS[self.ClassName] == c or c == "Instance"
end
function I.GetChildren(self)
	return table.clone(self._children)
end
function I.GetDescendants(self)
	local out = {}
	local function walk(inst)
		for _, c in inst._children do
			table.insert(out, c)
			walk(c)
		end
	end
	walk(self)
	return out
end
function I.FindFirstChild(self, name, recursive)
	for _, c in self._children do
		if c.Name == name then
			return c
		end
	end
	if recursive then
		for _, c in self._children do
			local found = I.FindFirstChild(c, name, true)
			if found then
				return found
			end
		end
	end
	return nil
end
function I.WaitForChild(self, name)
	return assert(I.FindFirstChild(self, name), "WaitForChild " .. name)
end
function I.FindFirstChildWhichIsA(self, class)
	for _, c in self._children do
		if c:IsA(class) then
			return c
		end
	end
	return nil
end
function I.GetAttribute(self, k)
	return self._attrs[k]
end
function I.SetAttribute(self, k, v)
	if self._attrs[k] == v then
		return
	end
	self._attrs[k] = v
	local s = self._attrSignals[k]
	if s then
		s:Fire()
	end
end
function I.GetAttributeChangedSignal(self, k)
	self._attrSignals[k] = self._attrSignals[k] or newSignal()
	return self._attrSignals[k]
end
function I.GetPivot(self)
	return self._p.Pivot or self._p.CFrame or CFrame.new()
end
function I.PivotTo(self, cf)
	self._p.Pivot = cf
end
function I.ScaleTo(self, s)
	self._p.Scale = s
end
function I.Emit(self, n)
	self._emits += n
end
function I.Destroy(self)
	self.Parent = nil
	rawset(self, "_destroyed", true)
end
function I.Clone(self)
	local o = newInst(self.ClassName, self.Name)
	for k, v in self._p do
		rawset(o._p, k, v)
	end
	for k, v in self._attrs do
		o._attrs[k] = v
	end
	for _, c in self._children do
		c:Clone().Parent = o
	end
	return o
end

local TAGGED = {}
local function setParent(self, parent)
	local old = rawget(self, "_parent")
	if old == parent then
		return
	end
	if old then
		for i, c in old._children do
			if c == self then
				table.remove(old._children, i)
				break
			end
		end
	end
	rawset(self, "_parent", parent)
	if parent then
		table.insert(parent._children, self)
		local a = parent
		while a do
			local s = rawget(a, "_descAdded")
			if s then
				s:Fire(self)
			end
			a = rawget(a, "_parent")
		end
	end
end
local META = {
	__index = function(self, k)
		if k == "Parent" then
			return rawget(self, "_parent")
		end
		if k == "DescendantAdded" then
			local s = rawget(self, "_descAdded")
			if not s then
				s = newSignal()
				rawset(self, "_descAdded", s)
			end
			return s
		end
		if k == "Position" and self._p.CFrame then
			return self._p.CFrame.Position
		end
		local v = self._p[k]
		if v ~= nil then
			return v
		end
		if I[k] ~= nil then
			return I[k]
		end
		return I.FindFirstChild(self, k)
	end,
	__newindex = function(self, k, v)
		if k == "Parent" then
			return setParent(self, v)
		end
		self._writes[k] = (self._writes[k] or 0) + 1
		self._p[k] = v
	end,
}
function newInst(class, name, parent)
	local o = setmetatable({
		ClassName = class,
		Name = name,
		_children = {},
		_attrs = {},
		_attrSignals = {},
		_emits = 0,
		_writes = {},
		_p = if DEFAULTS[class] then DEFAULTS[class]() else {},
	}, META)
	if parent then
		o.Parent = parent
	end
	return o
end
-- Pose une propriété sans la compter (mise en place des scènes).
function setp(inst, k, v)
	inst._p[k] = v
end
Instance = {
	new = function(class)
		return newInst(class, class)
	end,
}

-- Workspace, Raycast ----------------------------------------------------------------------------
workspace = newInst("Workspace", "Workspace")
workspace._p.CurrentCamera = { CFrame = CFrame.new(0, 10, 0) }
RAYS = {} -- { origin, hit (pièce ou nil), queryable (pièces du filtre en CanQuery = true au moment du rayon) }
RaycastParams = {
	new = function()
		return { FilterType = Enum.RaycastFilterType.Exclude, FilterDescendantsInstances = {} }
	end,
}
-- Pièces vues comme des pavés droits (rotation des scènes : identité), comme Roblox : CanQuery = false jamais touchée.
workspace._p.Raycast = function(_, origin, direction, params)
	assert(params and params.FilterType == Enum.RaycastFilterType.Include, "banc : seul le filtre Include est simulé")
	local candidates = {}
	for _, inst in params.FilterDescendantsInstances do
		if inst:IsA("BasePart") then
			table.insert(candidates, inst)
		end
		for _, d in inst:GetDescendants() do
			if d:IsA("BasePart") then
				table.insert(candidates, d)
			end
		end
	end
	local best, bestT, queryable = nil, math.huge, 0
	for _, part in candidates do
		if part.CanQuery ~= false then
			queryable += 1
			local c, h = part.CFrame.Position, part.Size / 2
			local t0, t1 = 0, 1
			local ok = true
			for _, axis in { "X", "Y", "Z" } do
				local o, d, lo, hi = origin[axis], direction[axis], c[axis] - h[axis], c[axis] + h[axis]
				if math.abs(d) < 1e-12 then
					if o < lo or o > hi then
						ok = false
					end
				else
					local a, b = (lo - o) / d, (hi - o) / d
					if a > b then
						a, b = b, a
					end
					t0, t1 = math.max(t0, a), math.min(t1, b)
				end
			end
			if ok and t0 <= t1 and t0 < bestT then
				best, bestT = part, t0
			end
		end
	end
	table.insert(RAYS, { origin = origin, hit = best, queryable = queryable })
	if best == nil then
		return nil
	end
	return { Instance = best, Position = origin + direction * bestT }
end

-- Services --------------------------------------------------------------------------------------
local PLAYERS = {}
Players = {
	PlayerAdded = newSignal(),
	PlayerRemoving = newSignal(),
	GetPlayers = function()
		return table.clone(PLAYERS)
	end,
}
function newPlayer(userId)
	local player = newInst("Player", "Player" .. userId)
	player._p.UserId = userId
	local character = newInst("Model", "Char" .. userId, workspace)
	newInst("Part", "HumanoidRootPart", character)
	player._p.Character = character
	table.insert(PLAYERS, player)
	Players.PlayerAdded:Fire(player)
	return player
end
Players.LocalPlayer = newPlayer(1)

local ADDED, REMOVED = {}, {}
local function tagSignal(t, tag)
	t[tag] = t[tag] or newSignal()
	return t[tag]
end
CollectionService = {
	GetTagged = function(_, tag)
		local out = {}
		for inst, tags in TAGGED do
			if tags[tag] then
				table.insert(out, inst)
			end
		end
		return out
	end,
	GetInstanceAddedSignal = function(_, tag)
		return tagSignal(ADDED, tag)
	end,
	GetInstanceRemovedSignal = function(_, tag)
		return tagSignal(REMOVED, tag)
	end,
	AddTag = function(_, inst, tag)
		TAGGED[inst] = TAGGED[inst] or {}
		TAGGED[inst][tag] = true
		tagSignal(ADDED, tag):Fire(inst)
	end,
}
HEARTBEAT = newSignal()
RunService = { Heartbeat = HEARTBEAT }
UserInputService = { TouchEnabled = false, KeyboardEnabled = true }

-- ReplicatedStorage/Shared et require des vrais modules -------------------------------------------
ReplicatedStorage = newInst("ReplicatedStorage", "ReplicatedStorage")
local shared = newInst("Folder", "Shared", ReplicatedStorage)
local config = newInst("Folder", "Config", shared)
local LOADED = {}
function require(module)
	if LOADED[module] == nil then
		local fn = assert(loadstring(assert(module._source, "pas de source : " .. module.Name), module.Name))
		setfenv(fn, setmetatable({ script = module }, { __index = getfenv(1) }))
		LOADED[module] = fn()
	end
	return LOADED[module]
end
-- Module de Shared/Config (dossier "Config") ou de Shared (dossier "Shared"), source donnée.
function addModule(folder, name, source)
	local m = newInst("ModuleScript", name, if folder == "Config" then config else shared)
	m._source = source
	return m
end
local SERVICES = {
	Players = Players,
	CollectionService = CollectionService,
	RunService = RunService,
	ReplicatedStorage = ReplicatedStorage,
	Workspace = workspace,
	UserInputService = UserInputService,
}
game = {
	GetService = function(_, name)
		return assert(SERVICES[name], name)
	end,
}
function loadSource(source, name)
	local fn = assert(loadstring(source, name))
	setfenv(fn, setmetatable({}, { __index = getfenv(1) }))
	return fn()
end
-- Avance de dt secondes en n images (tâches différées vidées avant chaque image).
function tick(dt, n)
	for _ = 1, n or 1 do
		flush()
		HEARTBEAT:Fire(dt)
	end
	flush()
end
function warn(...)
	print("WARN", ...)
end
