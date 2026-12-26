-- Faux Roblox minimal du banc nomjoueur : instances, signaux immédiats, attributs, horloge avancée à la main.

NOW = 0
LIVE_LINKS = 0 -- connexions ouvertes
local waiting = {} -- { at, thread, ready }

local function resume(thread, ...)
	local ok, err = coroutine.resume(thread, ...)
	if not ok then
		error(debug.traceback(thread, tostring(err)), 0)
	end
end

local function pump()
	local again = true
	while again do
		again = false
		for i, entry in waiting do
			local done, value = entry.ready()
			if done or NOW >= entry.at then
				table.remove(waiting, i)
				resume(entry.thread, value)
				again = true
				break
			end
		end
	end
end

function advance(seconds)
	settle()
	NOW += seconds
	pump()
	settle()
end

task = {
	spawn = function(f, ...)
		local thread = if type(f) == "thread" then f else coroutine.create(f)
		resume(thread, ...)
		return thread
	end,
	wait = function(seconds)
		table.insert(waiting, { at = NOW + (seconds or 0.03), thread = coroutine.running(), ready = function() return false end })
		return coroutine.yield()
	end,
}
local deferred = {}
task.defer = function(f, ...)
	table.insert(deferred, { f, ... })
end
function settle() -- fin de l'image : les tâches remises partent
	while #deferred > 0 do
		task.spawn(table.unpack(table.remove(deferred, 1)))
	end
end

local function newSignal()
	local links = {}
	local signal = {}
	function signal:Connect(f)
		local link = { on = true }
		function link:Disconnect()
			if link.on then
				link.on = false
				LIVE_LINKS -= 1
				table.remove(links, table.find(links, link))
			end
		end
		link.f = f
		LIVE_LINKS += 1
		table.insert(links, link)
		return link
	end
	function signal:Fire(...)
		for _, link in table.clone(links) do
			if link.on then
				task.spawn(link.f, ...)
			end
		end
	end
	return signal
end

local PARENTS = {
	Part = "BasePart", MeshPart = "BasePart", BasePart = "PVInstance", Model = "PVInstance", PVInstance = "Instance",
	TextLabel = "GuiObject", Frame = "GuiObject", GuiObject = "GuiBase", BillboardGui = "LayerCollector", ScreenGui = "LayerCollector",
	LayerCollector = "GuiBase", GuiBase = "Instance", Folder = "Instance", ModuleScript = "Instance", Humanoid = "Instance",
	Player = "Instance", PlayerGui = "Instance", UIGradient = "Instance", Accessory = "Instance",
}
local DEFAULTS = {
	Humanoid = function() return { DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer } end,
	Part = function() return { LocalTransparencyModifier = 0, CastShadow = true } end,
	BillboardGui = function() return { Enabled = true } end,
	TextLabel = function() return { Text = "", Visible = true } end,
}
DEFAULTS.MeshPart = DEFAULTS.Part

local function enum(name)
	return setmetatable({}, { __index = function(self, key)
		local item = { Name = key, EnumType = name }
		rawset(self, key, item)
		return item
	end })
end
Enum = setmetatable({}, { __index = function(self, key)
	local made = enum(key)
	rawset(self, key, made)
	return made
end })
Color3 = { fromRGB = function(...) return { ... } end }
NumberSequence = { new = function(value) return { Keypoints = { { Value = value } } } end }

local methods = {}
local signals = { ChildAdded = true, ChildRemoved = true, DescendantAdded = true, AncestryChanged = true, CharacterAdded = true, PlayerAdded = true, PlayerRemoving = true, Heartbeat = true }
local data = setmetatable({}, { __mode = "k" })

local function eventOf(d, key)
	d.events[key] = d.events[key] or newSignal()
	return d.events[key]
end

local meta = {}
function meta.__index(self, key)
	local d = data[self]
	if methods[key] then
		return methods[key]
	elseif signals[key] then
		return eventOf(d, key)
	elseif key == "Parent" then
		return d.parent
	elseif key == "ClassName" then
		return d.class
	end
	local value = d.props[key]
	if value ~= nil then
		return value
	end
	return methods.FindFirstChild(self, key) -- script.Parent.DeepFreeze
end

local function setParent(self, parent)
	local d = data[self]
	local before = d.parent
	if before == parent then
		return
	end
	if before then
		local list = data[before].children
		table.remove(list, table.find(list, self))
	end
	d.parent = parent
	if parent then
		table.insert(data[parent].children, self)
	end
	if before then
		eventOf(data[before], "ChildRemoved"):Fire(self)
	end
	if parent and d.parent == parent then
		eventOf(data[parent], "ChildAdded"):Fire(self)
		local added = methods.GetDescendants(self)
		table.insert(added, 1, self)
		local up = parent
		while up do
			for _, inst in added do
				eventOf(data[up], "DescendantAdded"):Fire(inst)
			end
			up = data[up].parent
		end
	end
	eventOf(d, "AncestryChanged"):Fire(self, parent)
	for _, inst in methods.GetDescendants(self) do
		eventOf(data[inst], "AncestryChanged"):Fire(self, parent)
	end
end

function meta.__newindex(self, key, value)
	local d = data[self]
	assert(not d.destroyed or value == nil, "instance détruite : " .. tostring(key))
	if key == "Parent" then
		setParent(self, value)
		return
	end
	if d.props[key] == value then
		return
	end
	d.props[key] = value
	if d.events["prop:" .. key] then
		d.events["prop:" .. key]:Fire()
	end
end
meta.__tostring = function(self) return data[self].props.Name end

local function make(class, name, parent)
	assert(PARENTS[class], "classe inconnue du faux Roblox : " .. class)
	local self = setmetatable({}, meta)
	data[self] = { class = class, props = if DEFAULTS[class] then DEFAULTS[class]() else {}, children = {}, attributes = {}, events = {} }
	data[self].props.Name = name or class
	if parent then
		setParent(self, parent)
	end
	return self
end
new = make
Instance = { new = function(class) return make(class) end }

function silently(inst, key, value) -- valeur du serveur remise sans signal (retour de streaming)
	data[inst].props[key] = value
end

function methods.IsA(self, class)
	local current = data[self].class
	while current do
		if current == class then
			return true
		end
		current = PARENTS[current]
	end
	return class == "Instance"
end
function methods.GetChildren(self)
	return table.clone(data[self].children)
end
function methods.GetDescendants(self)
	local list = {}
	for _, child in data[self].children do
		table.insert(list, child)
		for _, below in methods.GetDescendants(child) do
			table.insert(list, below)
		end
	end
	return list
end
function methods.FindFirstChild(self, name, deep)
	for _, child in if deep then methods.GetDescendants(self) else data[self].children do
		if data[child].props.Name == name then
			return child
		end
	end
	return nil
end
function methods.FindFirstChildOfClass(self, class)
	for _, child in data[self].children do
		if data[child].class == class then
			return child
		end
	end
	return nil
end
function methods.WaitForChild(self, name, timeout)
	local found = methods.FindFirstChild(self, name)
	if found then
		return found
	end
	assert(timeout, "WaitForChild sans fin : " .. name)
	table.insert(waiting, { at = NOW + timeout, thread = coroutine.running(), ready = function()
		local child = methods.FindFirstChild(self, name)
		return child ~= nil, child
	end })
	return coroutine.yield()
end
function methods.IsDescendantOf(self, other)
	local up = data[self].parent
	while up do
		if up == other then
			return true
		end
		up = data[up].parent
	end
	return false
end
function methods.Clone(self)
	local d = data[self]
	local copy = make(d.class)
	data[copy].props = table.clone(d.props)
	data[copy].attributes = table.clone(d.attributes)
	for _, child in d.children do
		setParent(methods.Clone(child), copy)
	end
	return copy
end
function methods.Destroy(self)
	setParent(self, nil)
	for _, child in methods.GetChildren(self) do
		methods.Destroy(child)
	end
	data[self].destroyed = true
end
function methods.GetAttribute(self, name)
	return data[self].attributes[name]
end
function methods.SetAttribute(self, name, value)
	if data[self].attributes[name] ~= value then
		data[self].attributes[name] = value
		eventOf(data[self], "attr:" .. name):Fire()
	end
end
function methods.GetAttributeChangedSignal(self, name)
	return eventOf(data[self], "attr:" .. name)
end
function methods.GetPropertyChangedSignal(self, name)
	return eventOf(data[self], "prop:" .. name)
end
function methods.GetFullName(self)
	return data[self].props.Name
end

-- Services et modules -------------------------------------------------------------------------------------------------
local services = {
	Players = make("Folder", "Players"),
	ReplicatedStorage = make("Folder", "ReplicatedStorage"),
	Workspace = make("Folder", "Workspace"),
	RunService = make("Folder", "RunService"),
	CollectionService = { GetTagged = function() return {} end, GetInstanceAddedSignal = function() return newSignal() end },
}
methods.GetPlayers = function(self) return methods.GetChildren(self) end
methods.IsStudio = function() return false end
methods.GetServerTimeNow = function() return NOW end
game = { GetService = function(_, name) return assert(services[name], "service absent : " .. name) end }

local loaded = {}
local function module(parent, name, path, value)
	local inst = make("ModuleScript", name, parent)
	loaded[inst] = { path = path, value = value }
	return inst
end
function patchSource(path, from, to)
	local first, last = string.find(SOURCES[path], from, 1, true)
	assert(first, "mutant sans prise : " .. from)
	assert(not string.find(SOURCES[path], from, last + 1, true), "mutant ambigu : " .. from)
	SOURCES[path] = string.sub(SOURCES[path], 1, first - 1) .. to .. string.sub(SOURCES[path], last + 1)
end
function require(inst)
	local entry = assert(loaded[inst], "module inconnu : " .. tostring(inst))
	if entry.value == nil then
		local chunk = assert(loadstring(assert(SOURCES[entry.path], entry.path), entry.path))
		setfenv(chunk, setmetatable({ script = inst }, { __index = getfenv(0) }))
		entry.value = chunk()
	end
	return entry.value
end

local shared = make("Folder", "Shared", services.ReplicatedStorage)
local config = make("Folder", "Config", shared)
local contract = make("Folder", "Contract", shared)
local controllers = make("Folder", "Controllers")
local ui = make("Folder", "UI", controllers)
local cutscene = make("Folder", "Cutscene", controllers)
FLAGS = { PlayerTitles = true }
MASKED = false
module(shared, "LiveFeatures", nil, { On = function(name) return FLAGS[name] == true end })
module(config, "DeepFreeze", "shared/Config/DeepFreeze")
module(config, "Titles", "shared/Config/Titles")
module(config, "Disguise", "shared/Config/Disguise")
module(config, "Features", nil, { UnboxHideOthers = true, FittingRoom = true })
module(config, "ProductIds", nil, { IsDev = false })
module(config, "Reveal", nil, { MaskKey = "Unbox", HideOthers = { GuardFolder = "ActiveGuards", ConeFolder = "GuardLightCones", CrowdFolder = "WitnessCrowd", WitnessTag = "WitnessNpc", NpcRadius = 40, ShowOnSigns = {} } })
module(config, "Boosts", nil, { List = { { Key = "Invisible", Live = true, EndsAtAttribute = "InvisibleEndsAt" } } })
module(config, "HeldItem", nil, { PlayerAttribute = "HeldItem" })
module(contract, "Find", "shared/Contract/Find")
module(contract, "UI", nil, { BillboardFolder = { "Assets", "UI" } })
module(ui, "HudMask", nil, { IsActive = function() return MASKED end })
module(ui, "LocalHide", "client/Controllers/UI/LocalHide")
CONTROLLER = module(controllers, "PlayerTitleController", "client/Controllers/PlayerTitleController")
HIDE_OTHERS = module(controllers, "HideOthersController", "client/Controllers/HideOthersController")
INVISIBLE = module(controllers, "InvisibleController", "client/Controllers/InvisibleController")
HIDE = module(cutscene, "Hide", "client/Controllers/Cutscene/Hide")

-- BB_PlayerTag, valeurs relevées dans la place DEV le 26/12.
FONT = "Montserrat Heavy"
function buildTag()
	local assets = make("Folder", "Assets", services.ReplicatedStorage)
	local folder = make("Folder", "UI", assets)
	local tag = make("BillboardGui", "BB_PlayerTag", folder)
	tag.Size, tag.MaxDistance = "6, 1.7", 90
	local frame = make("Frame", "Tag", tag)
	for _, name in { "NameLabel", "TitleLabel" } do
		local label = make("TextLabel", name, frame)
		label.FontFace, label.Text = FONT, "PlayerName"
	end
	local styles = make("Folder", "TitleStyles", tag)
	make("Folder", "OG", styles):SetAttribute("Label", "OG")
	return assets
end
