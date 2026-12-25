--!nocheck
-- Banc ultraperf2512 : faux Roblox pour UltraPerfController (arbre d'instances, propriétés et attributs avec leurs signaux,
-- tags, images, horloge). Chaque écriture de propriété coûte COST s à l'horloge et est comptée par image.
local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC " .. label)
	end
end

local clock, COST = 100, 0
local writes, worstFrame, queriesInFrame, worstQueries = 0, 0, 0, 0

------------------------------------------------------------------------------ images et tâches
local waiting = {} -- { at = heure, thread }
local beats = {} -- fils qui attendent l'image suivante
local deferred = {}
local function resume(thread, ...)
	local ok, err = coroutine.resume(thread, ...)
	if not ok then
		check(false, "erreur dans un fil : " .. tostring(err))
	end
end
local taskFake = {
	wait = function(s)
		table.insert(waiting, { at = clock + (s or 0), thread = coroutine.running() })
		return coroutine.yield()
	end,
	defer = function(fn, ...)
		table.insert(deferred, { fn = fn, args = { ... } })
	end,
	spawn = function(fn, ...)
		resume(coroutine.create(fn), ...)
	end,
}
local function flush()
	while #deferred > 0 do
		local item = table.remove(deferred, 1)
		resume(coroutine.create(item.fn), table.unpack(item.args))
	end
end
local function frame(dt)
	flush()
	worstFrame, worstQueries = math.max(worstFrame, writes), math.max(worstQueries, queriesInFrame)
	writes, queriesInFrame = 0, 0
	clock += dt or 1 / 60
	local due = {}
	for index = #waiting, 1, -1 do
		if waiting[index].at <= clock then
			table.insert(due, 1, table.remove(waiting, index).thread)
		end
	end
	for _, thread in due do
		resume(thread)
	end
	local now = beats
	beats = {}
	for _, thread in now do
		resume(thread, dt or 1 / 60)
	end
	flush()
	worstFrame, worstQueries = math.max(worstFrame, writes), math.max(worstQueries, queriesInFrame)
end
local function frames(n, dt)
	for _ = 1, n do
		frame(dt)
	end
end

------------------------------------------------------------------------------ instances
local connections = 0
local function signal()
	local s = { list = {} }
	function s:Connect(fn)
		connections += 1
		table.insert(self.list, fn)
		local link = {}
		function link.Disconnect()
			local at = table.find(s.list, fn)
			if at then
				connections -= 1
				table.remove(s.list, at)
			end
		end
		return link
	end
	function s:Fire(...)
		for _, fn in table.clone(self.list) do
			resume(coroutine.create(fn), ...)
		end
	end
	return s
end

local PARENT = {
	Part = "BasePart", MeshPart = "BasePart", BasePart = "PVInstance", Model = "PVInstance", Folder = "Instance", Decal = "Instance",
	PointLight = "Light", SpotLight = "Light", SurfaceLight = "Light", BloomEffect = "PostEffect", SunRaysEffect = "PostEffect",
	BlurEffect = "PostEffect", ColorCorrectionEffect = "PostEffect",
}
-- Deux NumberRange de mêmes bornes ne sont pas « égaux » ici : le contrôleur ne doit pas en dépendre.
local function range(min, max)
	return { Min = min, Max = max or min }
end
local LIFE = range(1, 2)
local DEFAULTS = {
	ParticleEmitter = { Enabled = true, Rate = 20, Lifetime = LIFE, cleared = 0 },
	Beam = { Enabled = true, LocalTransparencyModifier = 0 },
	Trail = { Enabled = true, LocalTransparencyModifier = 0 },
	PointLight = { Enabled = true, Range = 12, Brightness = 2 },
	SpotLight = { Enabled = true, Range = 25, Brightness = 3 },
	SurfaceLight = { Enabled = true, Range = 8, Brightness = 1 },
	Highlight = { Enabled = true },
	BloomEffect = { Enabled = true }, SunRaysEffect = { Enabled = true }, BlurEffect = { Enabled = true },
	ColorCorrectionEffect = { Enabled = true }, Clouds = { Enabled = true }, Smoke = { Enabled = true },
	Part = { CanCollide = false, LocalTransparencyModifier = 0, Transparency = 0 },
	MeshPart = { CanCollide = false, LocalTransparencyModifier = 0, Transparency = 0 },
	Decal = { LocalTransparencyModifier = 0 },
	BillboardGui = { Enabled = true }, SurfaceGui = { Enabled = true }, ProximityPrompt = { Enabled = true },
}
local M, meta = {}, {}
local world -- le Workspace
local tagsOf, tagSignals = {}, {}
local function up(o, name, inst)
	local node = o
	while node do
		local s = node._s[name]
		if s then
			s:Fire(inst)
		end
		node = node._p.Parent
	end
end
local function new(class, name, parent, props)
	local o = setmetatable({ _p = {}, _a = {}, _c = {}, _s = {}, ClassName = class }, meta)
	for key, value in DEFAULTS[class] or {} do
		o._p[key] = value
	end
	o._p.Name = name or class
	for key, value in props or {} do
		o._p[key] = value
	end
	if parent then
		o.Parent = parent
	end
	return o
end
local SIGNALS = { DescendantAdded = true, DescendantRemoving = true, ChildAdded = true, WindowFocused = true, WindowFocusReleased = true }
meta.__index = function(o, key)
	if M[key] then
		return M[key]
	elseif SIGNALS[key] then
		o._s[key] = o._s[key] or signal()
		return o._s[key]
	end
	return o._p[key]
end
local function below(o)
	local list = {}
	local function walk(node)
		for _, child in node._c do
			table.insert(list, child)
			walk(child)
		end
	end
	walk(o)
	return list
end
meta.__newindex = function(o, key, value)
	if key ~= "Parent" then
		if o._p[key] == value then
			return
		end
		writes += 1
		clock += COST
		o._p[key] = value
		local s = o._s["=" .. key]
		if s then
			s:Fire()
		end
		return
	end
	local old = o._p.Parent
	if old == value then
		return
	end
	if old then
		local family = below(o)
		table.insert(family, 1, o)
		for _, inst in family do
			up(old, "DescendantRemoving", inst)
		end
		table.remove(old._c, table.find(old._c, o))
	end
	o._p.Parent = value
	if value then
		table.insert(value._c, o)
		if value._s.ChildAdded then
			value._s.ChildAdded:Fire(o)
		end
		local family = below(o)
		table.insert(family, 1, o)
		for _, inst in family do
			up(value, "DescendantAdded", inst)
		end
	end
end
function M:IsA(class)
	local own = self.ClassName
	while own do
		if own == class then
			return true
		end
		own = PARENT[own]
	end
	return class == "Instance"
end
function M:GetChildren()
	return table.clone(self._c)
end
function M:GetDescendants()
	return below(self)
end
function M:FindFirstChild(name)
	for _, child in self._c do
		if child._p.Name == name then
			return child
		end
	end
	return nil
end
M.WaitForChild = M.FindFirstChild
function M:IsDescendantOf(other)
	local node = self._p.Parent
	while node do
		if node == other then
			return true
		end
		node = node._p.Parent
	end
	return false
end
function M:GetAttribute(name)
	return self._a[name]
end
function M:SetAttribute(name, value)
	local before = self._a[name]
	self._a[name] = value
	local s = self._s["@" .. name]
	if s and before ~= value then
		s:Fire()
	end
end
function M:GetAttributeChangedSignal(name)
	self._s["@" .. name] = self._s["@" .. name] or signal()
	return self._s["@" .. name]
end
function M:GetPropertyChangedSignal(name)
	self._s["=" .. name] = self._s["=" .. name] or signal()
	return self._s["=" .. name]
end
function M:Clear()
	self._p.cleared += 1
end
-- Comme Roblox : propriétés, attributs et tags copiés, sauf LocalTransparencyModifier (jamais enregistré).
function M:Clone()
	local copy = new(self.ClassName, self._p.Name)
	for key, value in self._p do
		if key ~= "Parent" and key ~= "LocalTransparencyModifier" then
			copy._p[key] = value
		end
	end
	copy._a = table.clone(self._a)
	for _, child in self._c do
		child:Clone().Parent = copy
	end
	return copy
end
local Collection = {}
local function tag(inst, name)
	tagsOf[name] = tagsOf[name] or {}
	table.insert(tagsOf[name], inst)
	if tagSignals[name] and inst:IsDescendantOf(world) then
		tagSignals[name]:Fire(inst)
	end
end
function Collection:HasTag(inst, name)
	return table.find(tagsOf[name] or {}, inst) ~= nil
end
function Collection:GetTagged(name)
	local list = {}
	for _, inst in tagsOf[name] or {} do
		if inst:IsDescendantOf(world) then
			table.insert(list, inst)
		end
	end
	return list
end
function Collection:GetInstanceAddedSignal(name)
	tagSignals[name] = tagSignals[name] or signal()
	return tagSignals[name]
end

------------------------------------------------------------------------------ un jeu neuf
local function load(source, name, env)
	local fn = assert(loadstring(source, name))
	setfenv(fn, setmetatable(env, { __index = _G }))
	return fn()
end
local game_ -- { player, lighting, controller, notes, gui, stats, input }
local function boot(switches)
	flush()
	waiting, beats, deferred, tagsOf, tagSignals = {}, {}, {}, {}, {}
	connections, writes, worstFrame, queriesInFrame, worstQueries = 0, 0, 0, 0, 0
	world = new("Workspace", "Workspace", nil, { ClientAnimatorThrottling = "Default" })
	new("Terrain", "Terrain", world)
	world.CurrentCamera = new("Camera", "Camera", world)
	local lighting = new("Lighting", "Lighting", nil, { GlobalShadows = true })
	local player = new("Player", "Ada", nil, { GameplayPaused = false })
	local gui = new("PlayerGui", "PlayerGui", player)
	local notes, stats, input = {}, { FrameTime = 1 / 60 }, new("UserInputService")
	local settings = load(SETTINGS, "=Settings", {
		script = { Parent = { DeepFreeze = "DeepFreeze", Music = "Music" } },
		require = function(what)
			return if what == "Music" then { VolumeAttribute = "MusicVolume" } else function(t)
				return t
			end
		end,
		Enum = setmetatable({}, { __index = function()
			return setmetatable({}, { __index = function(_, key)
				return key
			end })
		end }),
	})
	local modules = {
		Settings = settings,
		LiveFeatures = { On = function(name)
			return switches[name] == true
		end },
		PerfLite = { Scan = function(selector)
			queriesInFrame += 1
			local list = {}
			for _, inst in below(world) do
				for one in string.gmatch(selector, "[^,%s]+") do
					if inst:IsA(one) then
						table.insert(list, inst)
						break
					end
				end
			end
			return list
		end },
		NotifyController = { Show = function(text)
			table.insert(notes, text)
		end },
	}
	local folder = {}
	function folder.WaitForChild(_, name)
		return modules[name] or folder
	end
	local services = {
		CollectionService = Collection, Lighting = lighting, Players = { LocalPlayer = player }, ReplicatedStorage = folder,
		RunService = { Heartbeat = { Wait = function()
			table.insert(beats, coroutine.running())
			return coroutine.yield()
		end } },
		Stats = stats, UserInputService = input, Workspace = world,
	}
	local controller = load(CONTROLLER, "=UltraPerfController", {
		game = { GetService = function(_, name)
			return services[name]
		end },
		script = { Parent = folder }, task = taskFake,
		require = function(what)
			return what
		end,
		os = { clock = function()
			return clock
		end },
		NumberRange = { new = range },
		Enum = { ClientAnimatorThrottlingMode = { Enabled = "Enabled" } },
		warn = function(text)
			check(false, "warn : " .. text)
		end,
	})
	game_ = { player = player, lighting = lighting, controller = controller, notes = notes, gui = gui, stats = stats, input = input, settings = settings }
	return game_
end
local function start()
	taskFake.spawn(game_.controller.Start)
end
local function ultra(value)
	game_.player:SetAttribute("UltraPerfMode", value)
end
-- Tout l'état de la place : propriétés et attributs de chaque instance.
local function picture(roots)
	local out = {}
	for _, root in roots do
		local list = below(root)
		table.insert(list, 1, root)
		for _, inst in list do
			local copy = {}
			for key, value in inst._p do
				if key ~= "Parent" and key ~= "cleared" then
					copy[key] = value
				end
			end
			for key, value in inst._a do
				copy["@" .. key] = value
			end
			out[inst] = copy
		end
	end
	return out
end
local function same(a, b)
	local gaps = {}
	for inst, before in a do
		local after = b[inst]
		if after then
			for key, value in before do
				if after[key] ~= value then
					table.insert(gaps, `{inst.ClassName} {inst._p.Name}.{key} : {value} -> {after[key]}`)
				end
			end
			for key, value in after do
				if before[key] == nil then
					table.insert(gaps, `{inst.ClassName} {inst._p.Name}.{key} en trop : {value}`)
				end
			end
		end
	end
	return #gaps == 0, table.concat(gaps, " ; ", 1, math.min(#gaps, 4))
end
