-- Copie de fake.luau du banc a473 (faux Roblox des contours) ; compléments dans ext.luau.
-- Faux Roblox du banc a446 (contours « façon BD », OutlineController) : juste ce que lisent OutlineController,
-- Config/Outlines, ShelfBoxController et le contrat. Chaque Instance.new("Highlight") fait par un module est compté
-- (NEW_HIGHLIGHTS) : la réserve doit être fixe.
GLOBALS = getfenv(1) -- petitsmonde : les modules voient aussi les compléments de ext.luau
LOG = {}
CHECKS, FAILS = 0, 0
simTime = 0
NEW_HIGHLIGHTS = 0

function check(ok, label)
	CHECKS += 1
	if ok then
		if VERBOSE then
			print("  ok " .. label)
		end
	else
		FAILS += 1
		print("  ÉCHEC " .. label)
	end
end

---------------------------------------------------------------- signaux
local Signal = {}
Signal.__index = Signal
function newSignal()
	return setmetatable({ handlers = {} }, Signal)
end
function Signal:Connect(fn)
	local entry = { fn = fn, on = true }
	table.insert(self.handlers, entry)
	return {
		Disconnect = function()
			entry.on = false
		end,
	}
end
function Signal:Fire(...)
	for _, entry in table.clone(self.handlers) do
		if entry.on then
			entry.fn(...)
		end
	end
end

---------------------------------------------------------------- types de valeurs
local V3 = {}
V3.__index = function(v, k)
	if k == "Magnitude" then
		return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
	end
	return nil
end
V3.__sub = function(a, b)
	return Vector3.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
V3.__add = function(a, b)
	return Vector3.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
V3.__eq = function(a, b)
	return a.X == b.X and a.Y == b.Y and a.Z == b.Z
end
V3.__type = "Vector3"
Vector3 = {
	new = function(x, y, z)
		return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V3)
	end,
}
Vector3.zero = Vector3.new(0, 0, 0)

CFrame = {
	new = function(x, y, z)
		local p = if type(x) == "table" then x else Vector3.new(x, y, z)
		return { Position = p }
	end,
}

local C3 = {}
C3.__eq = function(a, b)
	return a.R == b.R and a.G == b.G and a.B == b.B
end
C3.__type = "Color3"
C3.__tostring = function(c)
	return string.format("Color3(%d,%d,%d)", c.R * 255 + 0.5, c.G * 255 + 0.5, c.B * 255 + 0.5)
end
Color3 = {
	fromRGB = function(r, g, b)
		return setmetatable({ R = r / 255, G = g / 255, B = b / 255 }, C3)
	end,
	new = function(r, g, b)
		return setmetatable({ R = r, G = g, B = b }, C3)
	end,
	fromHex = function(hex)
		local h = string.gsub(hex, "#", "")
		return setmetatable({
			R = tonumber(string.sub(h, 1, 2), 16) / 255,
			G = tonumber(string.sub(h, 3, 4), 16) / 255,
			B = tonumber(string.sub(h, 5, 6), 16) / 255,
		}, C3)
	end,
}
ColorSequence = { new = function(...)
	return { ... }
end }
ColorSequenceKeypoint = { new = function(...)
	return { ... }
end }
NumberSequence = ColorSequence
NumberSequenceKeypoint = ColorSequenceKeypoint
UDim2 = { new = function(...)
	return { ... }
end, fromScale = function(...)
	return { ... }
end, fromOffset = function(...)
	return { ... }
end }
UDim = UDim2
Vector2 = { new = function(x, y)
	return { X = x, Y = y }
end }

Enum = {
	HighlightDepthMode = { Occluded = "Occluded", AlwaysOnTop = "AlwaysOnTop" },
	RaycastFilterType = { Exclude = "Exclude", Include = "Include" },
}

RaycastParams = {
	new = function()
		local p = { FilterDescendantsInstances = {} }
		function p:AddToFilter() end
		return p
	end,
}

---------------------------------------------------------------- instances
local SUPER = {
	Instance = nil,
	Folder = "Instance",
	PVInstance = "Instance",
	Model = "PVInstance",
	WorldRoot = "Model",
	Workspace = "WorldRoot",
	BasePart = "PVInstance",
	Part = "BasePart",
	MeshPart = "BasePart",
	Camera = "PVInstance",
	Attachment = "Instance",
	Highlight = "Instance",
	LuaSourceContainer = "Instance",
	ModuleScript = "LuaSourceContainer",
	ProximityPrompt = "Instance",
	Humanoid = "Instance",
	Tool = "Model", -- a473 : un Tool est un Model chez Roblox
	Player = "Instance",
	DataModel = "Instance",
	Players = "Instance",
	ReplicatedStorage = "Instance",
	BillboardGui = "Instance",
}
local function isA(class, target)
	local c = class
	while c do
		if c == target then
			return true
		end
		c = SUPER[c]
	end
	return false
end

local DEFAULTS = {
	BasePart = { Transparency = 0, LocalTransparencyModifier = 0 },
	Highlight = {
		Enabled = true,
		OutlineTransparency = 0,
		FillTransparency = 0.5,
		DepthMode = "AlwaysOnTop",
	},
	ProximityPrompt = { Enabled = true },
}

local Methods = {}
local InstMT = {}
InstMT.__type = "Instance"
InstMT.__tostring = function(i)
	return rawget(i, "_props").Name
end
InstMT.__index = function(inst, key)
	local m = Methods[key]
	if m then
		return m
	end
	local props = rawget(inst, "_props")
	local v = props[key]
	if v ~= nil then
		return v
	end
	if key == "Parent" then
		return rawget(inst, "_parent")
	elseif key == "ClassName" then
		return rawget(inst, "_class")
	elseif key == "WorldPosition" and rawget(inst, "_class") == "Attachment" then
		local parent = rawget(inst, "_parent")
		local base = if parent and parent.Position then parent.Position else Vector3.zero
		return base + (props.Position or Vector3.zero)
	elseif key == "Position" and isA(rawget(inst, "_class"), "BasePart") then
		return Vector3.zero
	elseif key == "CFrame" then
		local p = inst.Position
		return if p then { Position = p } else nil
	elseif key == "DescendantAdded" or key == "Heartbeat" or key == "ChildAdded" then
		local s = newSignal()
		props[key] = s
		return s
	end
	for _, child in rawget(inst, "_children") do
		if child.Name == key then
			return child
		end
	end
	return nil
end

local function allDescendants(inst, out)
	for _, child in rawget(inst, "_children") do
		table.insert(out, child)
		allDescendants(child, out)
	end
	return out
end

-- a451 : dans le jeu (sous `game`) ? Comme Roblox, CollectionService ne signale un tag que pour une instance du jeu, et
-- le signale à son entrée dans le jeu (un colis cloné, taggé puis parenté par le serveur, arrive taggé chez le client).
function inGame(inst)
	local a = inst
	while a do
		if a == game then
			return true
		end
		a = rawget(a, "_parent")
	end
	return false
end
InstMT.__newindex = function(inst, key, value)
	if key == "Parent" then
		local old = rawget(inst, "_parent")
		if old == value then
			return
		end
		local wasIn = inGame(inst)
		rawset(inst, "_parent", value)
		local nowIn = inGame(inst)
		rawset(inst, "_parent", old)
		if wasIn and not nowIn and TAGS_LEAVE then
			TAGS_LEAVE(inst)
		end
		if old then
			local list = rawget(old, "_children")
			local i = table.find(list, inst)
			if i then
				table.remove(list, i)
			end
		end
		rawset(inst, "_parent", value)
		if value then
			table.insert(rawget(value, "_children"), inst)
			local added = { inst }
			allDescendants(inst, added)
			local a = value
			while a do
				local s = rawget(a, "_props").DescendantAdded
				if s then
					for _, d in added do
						s:Fire(d)
					end
				end
				a = rawget(a, "_parent")
			end
			local ca = rawget(value, "_props").ChildAdded
			if ca then
				ca:Fire(inst)
			end
		end
		if nowIn and not wasIn and TAGS_ENTER then
			TAGS_ENTER(inst)
		end
		return
	end
	rawget(inst, "_props")[key] = value
end

function newInstance(class, props)
	local p = { Name = class }
	for c, defaults in DEFAULTS do
		if isA(class, c) then
			for k, v in defaults do
				p[k] = v
			end
		end
	end
	local inst = setmetatable({ _class = class, _props = p, _children = {}, _attrs = {}, _tags = {} }, InstMT)
	if props then
		local parent = props.Parent
		for k, v in props do
			if k ~= "Parent" then
				p[k] = v
			end
		end
		if parent then
			inst.Parent = parent
		end
	end
	return inst
end

function Methods:IsA(class)
	return isA(rawget(self, "_class"), class)
end
function Methods:FindFirstChild(name, recursive)
	for _, child in rawget(self, "_children") do
		if child.Name == name then
			return child
		end
	end
	if recursive then
		for _, child in rawget(self, "_children") do
			local found = child:FindFirstChild(name, true)
			if found then
				return found
			end
		end
	end
	return nil
end
function Methods:WaitForChild(name)
	local found = self:FindFirstChild(name)
	assert(found, "WaitForChild : " .. tostring(name) .. " absent de " .. tostring(self.Name))
	return found
end
function Methods:FindFirstChildOfClass(class)
	for _, child in rawget(self, "_children") do
		if rawget(child, "_class") == class then
			return child
		end
	end
	return nil
end
function Methods:FindFirstChildWhichIsA(class, recursive)
	for _, child in rawget(self, "_children") do
		if child:IsA(class) then
			return child
		end
	end
	if recursive then
		for _, child in rawget(self, "_children") do
			local found = child:FindFirstChildWhichIsA(class, true)
			if found then
				return found
			end
		end
	end
	return nil
end
function Methods:GetChildren()
	return table.clone(rawget(self, "_children"))
end
function Methods:GetDescendants()
	return allDescendants(self, {})
end
function Methods:IsDescendantOf(other)
	local a = rawget(self, "_parent")
	while a do
		if a == other then
			return true
		end
		a = rawget(a, "_parent")
	end
	return false
end
function Methods:GetAttribute(name)
	return rawget(self, "_attrs")[name]
end
function Methods:SetAttribute(name, value)
	rawget(self, "_attrs")[name] = value
end
function Methods:Destroy()
	for _, child in self:GetChildren() do
		child:Destroy()
	end
	self.Parent = nil
	rawset(self, "_destroyed", true)
end
function Methods:GetPivot()
	local pivot = rawget(self, "_props").Pivot
	if pivot then
		return { Position = pivot }
	end
	local primary = self.PrimaryPart
	if primary then
		return { Position = primary.Position }
	end
	local part = self:FindFirstChildWhichIsA("BasePart", true)
	return { Position = if part then part.Position else Vector3.zero }
end
function Methods:GetFullName()
	local names = {}
	local a = self
	while a and a ~= game do
		table.insert(names, 1, a.Name)
		a = rawget(a, "_parent")
	end
	return table.concat(names, ".")
end

---------------------------------------------------------------- services
local tagAdded, tagRemoved, tagged = {}, {}, {}
local function tagSignal(map, tag)
	map[tag] = map[tag] or newSignal()
	return map[tag]
end
CollectionServiceStub = {
	GetInstanceAddedSignal = function(_, tag)
		return tagSignal(tagAdded, tag)
	end,
	GetInstanceRemovedSignal = function(_, tag)
		return tagSignal(tagRemoved, tag)
	end,
	GetTagged = function(_, tag)
		local out = {}
		for inst in tagged[tag] or {} do
			if inst.Parent ~= nil then
				table.insert(out, inst)
			end
		end
		return out
	end,
	HasTag = function(_, inst, tag)
		return rawget(inst, "_tags")[tag] == true
	end,
	AddTag = function(_, inst, tag)
		rawget(inst, "_tags")[tag] = true
		tagged[tag] = tagged[tag] or {}
		tagged[tag][inst] = true
		if inGame(inst) then -- a451 : comme Roblox, hors du jeu rien n'est signalé (voir TAGS_ENTER)
			tagSignal(tagAdded, tag):Fire(inst)
		end
	end,
	RemoveTag = function(_, inst, tag)
		rawget(inst, "_tags")[tag] = nil
		if tagged[tag] then
			tagged[tag][inst] = nil
		end
		if inGame(inst) then
			tagSignal(tagRemoved, tag):Fire(inst)
		end
	end,
}
-- a451 : une instance taggée (ou une de ses descendantes) qui entre dans le jeu, ou qui en sort, est signalée.
local function eachTagged(root, fn)
	local list = { root }
	allDescendants(root, list)
	for _, d in list do
		for tag in rawget(d, "_tags") do
			fn(d, tag)
		end
	end
end
function TAGS_ENTER(root)
	eachTagged(root, function(d, tag)
		tagSignal(tagAdded, tag):Fire(d)
	end)
end
function TAGS_LEAVE(root)
	eachTagged(root, function(d, tag)
		tagSignal(tagRemoved, tag):Fire(d)
	end)
end
function addTag(inst, tag)
	CollectionServiceStub:AddTag(inst, tag)
end

game = newInstance("DataModel", { Name = "game" })
Workspace = newInstance("Workspace", { Name = "Workspace", Parent = game })
ReplicatedStorage = newInstance("ReplicatedStorage", { Name = "ReplicatedStorage", Parent = game })
PlayersService = newInstance("Players", { Name = "Players", Parent = game })
LocalPlayer = newInstance("Player", { Name = "Ada", UserId = 101, Parent = PlayersService })
PlayersService.LocalPlayer = LocalPlayer
Camera = newInstance("Camera", { Name = "Camera", Parent = Workspace })
Camera.CFrame = { Position = Vector3.zero }
Workspace.CurrentCamera = Camera
Heartbeat = newSignal()
RunServiceStub = {
	Heartbeat = Heartbeat,
	IsStudio = function()
		return STUDIO == true
	end,
}
PromptShown, PromptHidden = newSignal(), newSignal()
ProximityPromptServiceStub = { PromptShown = PromptShown, PromptHidden = PromptHidden }
local SERVICES = {
	Workspace = Workspace,
	ReplicatedStorage = ReplicatedStorage,
	Players = PlayersService,
	CollectionService = CollectionServiceStub,
	RunService = RunServiceStub,
	ProximityPromptService = ProximityPromptServiceStub,
}
Methods.GetService = function(_, name)
	local s = SERVICES[name]
	assert(s, "service absent du faux Roblox : " .. tostring(name))
	return s
end
function Workspace:Raycast()
	return nil
end

---------------------------------------------------------------- task
local deferred = {}
taskLib = {
	defer = function(fn, ...)
		table.insert(deferred, { fn = fn, args = table.pack(...) })
	end,
	spawn = function(fn, ...)
		fn(...)
	end,
	delay = function(_, fn, ...)
		table.insert(deferred, { fn = fn, args = table.pack(...) })
	end,
	wait = function()
		return 0
	end,
}
function runDeferred()
	local guard = 0
	while #deferred > 0 and guard < 1000 do
		guard += 1
		local job = table.remove(deferred, 1)
		job.fn(table.unpack(job.args, 1, job.args.n))
	end
end
-- Une image : Heartbeat puis les tâches différées.
function stepFrame(dt)
	dt = dt or 0.05
	simTime += dt
	Heartbeat:Fire(dt)
	runDeferred()
end
function stepFor(seconds)
	local n = math.ceil(seconds / 0.05)
	for _ = 1, n do
		stepFrame(0.05)
	end
end

---------------------------------------------------------------- modules
local moduleSource = {}
local cache = {}
function moduleScript(parent, name, key)
	local m = newInstance("ModuleScript", { Name = name, Parent = parent })
	moduleSource[m] = key
	return m
end
local InstanceAPI = {
	new = function(class, parent)
		if class == "Highlight" then
			NEW_HIGHLIGHTS += 1
		end
		local inst = newInstance(class)
		if parent then
			inst.Parent = parent
		end
		return inst
	end,
}
local function typeofStub(v)
	local mt = getmetatable(v)
	if type(mt) == "table" and mt.__type then
		return mt.__type
	end
	return type(v)
end
typeof = typeofStub
function requireModule(m)
	if cache[m] ~= nil then
		return cache[m]
	end
	local key = moduleSource[m]
	assert(key ~= nil, "require d'un objet qui n'est pas un ModuleScript du banc : " .. tostring(m))
	if type(key) == "table" then
		cache[m] = key.value
		return key.value
	end
	local source = SOURCES[key]
	assert(source, "source absente : " .. key)
	local fn, err = loadstring(source, key)
	assert(fn, err)
	local env = setmetatable({
		game = game,
		workspace = Workspace,
		script = m,
		require = requireModule,
		task = taskLib,
		os = {
			date = os.date,
			clock = function()
				return simTime
			end,
			time = function()
				return math.floor(simTime)
			end,
		},
		Vector3 = Vector3,
		CFrame = CFrame,
		Color3 = Color3,
		Enum = Enum,
		RaycastParams = RaycastParams,
		Instance = InstanceAPI,
		typeof = typeofStub,
		warn = function(...)
			local parts = table.pack(...)
			for i = 1, parts.n do
				parts[i] = tostring(parts[i])
			end
			table.insert(LOG, { kind = "WARN", text = table.concat(parts, " ") })
		end,
		print = function(...)
			local parts = table.pack(...)
			for i = 1, parts.n do
				parts[i] = tostring(parts[i])
			end
			table.insert(LOG, { kind = "PRINT", text = table.concat(parts, " ") })
		end,
	}, { __index = GLOBALS })
	setfenv(fn, env)
	local result = fn()
	cache[m] = result
	return result
end
function logHas(text, kind)
	for _, l in LOG do
		if (kind == nil or l.kind == kind) and string.find(l.text, text, 1, true) then
			return true
		end
	end
	return false
end
function warnCount()
	local n = 0
	for _, l in LOG do
		if l.kind == "WARN" then
			n += 1
			print("    " .. l.text)
		end
	end
	return n
end

-- Monte les sources (clés « shared/Config/X.luau ») sous ReplicatedStorage/Shared et le contrôleur sous Controllers.
function mount(overrides)
	local Shared = newInstance("Folder", { Name = "Shared", Parent = ReplicatedStorage })
	local folders = { shared = Shared }
	local function folderFor(path)
		local current = Shared
		local acc = "shared"
		for segment in string.gmatch(path, "[^/]+") do
			acc ..= "/" .. segment
			if not folders[acc] then
				folders[acc] = newInstance("Folder", { Name = segment, Parent = current })
			end
			current = folders[acc]
		end
		return current
	end
	local controllers = newInstance("Folder", { Name = "Controllers" })
	for key in SOURCES do
		local dir, name = string.match(key, "^shared/(.+)/([^/]+)%.luau$")
		if dir and not (overrides and overrides[name]) then
			moduleScript(folderFor(dir), name, key)
		end
		local cname = string.match(key, "^client/Controllers/([^/]+)%.luau$")
		if cname then
			moduleScript(controllers, cname, key)
		end
	end
	for name, spec in overrides or {} do
		local parent = if spec.controller then controllers else folderFor(spec.dir)
		moduleScript(parent, name, { value = spec.value })
	end
	return Shared, controllers
end

function finish(name)
	print(string.format("%s : %d vérification(s), %d échec(s)", name, CHECKS, FAILS))
end
