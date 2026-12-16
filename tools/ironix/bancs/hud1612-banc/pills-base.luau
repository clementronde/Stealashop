-- Banc hud1612 (lot G du 16/12, L-929 point 2) : bonus de BottomRow en pastilles d'événement. Faux Roblox repris du banc pastilles.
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

---------------------------------------------------------------- faux Roblox
local CLOCK = { t = 1000000 }
local queue = {} -- { at, fn }
local function schedule(delay, fn)
	table.insert(queue, { at = CLOCK.t + delay, fn = fn })
end
local function resume(co, ...)
	local ok, err = coroutine.resume(co, ...)
	if not ok then
		error(err, 0)
	end
end
local task = {
	spawn = function(fn, ...)
		local co = coroutine.create(fn)
		resume(co, ...)
		return co
	end,
	delay = function(delay, fn)
		schedule(delay, function()
			resume(coroutine.create(fn))
		end)
	end,
	wait = function(delay)
		local co = coroutine.running()
		schedule(delay or 0, function()
			resume(co)
		end)
		coroutine.yield()
		return delay
	end,
}
-- Fait avancer l'horloge de `seconds`, par pas de 0,1 s, en lançant ce qui est dû.
local function advance(seconds)
	local target = CLOCK.t + seconds
	while CLOCK.t < target - 1e-9 do
		CLOCK.t += 0.1
		local due = {}
		local rest = {}
		for _, item in queue do
			table.insert(if item.at <= CLOCK.t + 1e-9 then due else rest, item)
		end
		queue = rest
		for _, item in due do
			item.fn()
		end
	end
end

local function signal()
	local s = { handlers = {} }
	function s:Connect(fn)
		table.insert(self.handlers, fn)
		return { Disconnect = function() end }
	end
	function s:Fire(...)
		for _, fn in table.clone(self.handlers) do
			fn(...)
		end
	end
	return s
end

local GUI_CLASSES = { ScreenGui = true, Frame = true, TextLabel = true, TextButton = true, ImageLabel = true }
local Node = {}
Node.__index = Node
local function newNode(class)
	local n = { ClassName = class, Name = class, kids = {}, attrs = {}, signals = {}, attrSignals = {}, AttributeChanged = signal(), ChildAdded = signal() }
	n.MouseEnter, n.MouseLeave, n.Activated = signal(), signal(), signal()
	return setmetatable(n, Node)
end
local function attach(child, parent)
	if child.parentRaw then
		local list = child.parentRaw.kids
		table.remove(list, table.find(list, child))
	end
	rawset(child, "parentRaw", parent)
	if parent then
		table.insert(parent.kids, child)
		parent.ChildAdded:Fire(child)
	end
end
Node.__newindex = function(t, k, v)
	if k == "Parent" then
		attach(t, v)
	else
		rawset(t, k, v)
	end
end
local baseIndex = Node.__index
Node.__index = function(t, k)
	if k == "Parent" then
		return rawget(t, "parentRaw")
	end
	local method = Node[k]
	if method ~= nil then
		return method
	end
	for _, c in rawget(t, "kids") do
		if c.Name == k then
			return c
		end
	end
	return nil
end
function Node:IsA(class)
	return self.ClassName == class or (class == "GuiObject" and GUI_CLASSES[self.ClassName] == true and self.ClassName ~= "ScreenGui")
end
function Node:FindFirstChild(name, recursive)
	for _, c in self.kids do
		if c.Name == name then
			return c
		end
	end
	if recursive then
		for _, c in self.kids do
			local found = c:FindFirstChild(name, true)
			if found then
				return found
			end
		end
	end
	return nil
end
Node.WaitForChild = function(self, name)
	return assert(self:FindFirstChild(name), "WaitForChild " .. name)
end
function Node:FindFirstChildOfClass(class)
	for _, c in self.kids do
		if c.ClassName == class then
			return c
		end
	end
	return nil
end
function Node:GetChildren()
	return table.clone(self.kids)
end
function Node:GetDescendants()
	local list = {}
	for _, c in self.kids do
		table.insert(list, c)
		for _, d in c:GetDescendants() do
			table.insert(list, d)
		end
	end
	return list
end
function Node:IsDescendantOf(other)
	local p = self.Parent
	while p do
		if p == other then
			return true
		end
		p = p.Parent
	end
	return false
end
function Node:Destroy()
	for _, c in table.clone(self.kids) do
		c:Destroy()
	end
	attach(self, nil)
	rawset(self, "destroyed", true)
end
function Node:GetAttribute(a)
	return self.attrs[a]
end
function Node:SetAttribute(a, v)
	if self.attrs[a] == v then
		return
	end
	self.attrs[a] = v
	if self.attrSignals[a] then
		self.attrSignals[a]:Fire()
	end
	self.AttributeChanged:Fire(a)
end
function Node:GetAttributeChangedSignal(a)
	self.attrSignals[a] = self.attrSignals[a] or signal()
	return self.attrSignals[a]
end
function Node:GetPropertyChangedSignal(p)
	self.signals[p] = self.signals[p] or signal()
	return self.signals[p]
end

local function enumProxy()
	return setmetatable({}, {
		__index = function(_, group)
			return setmetatable({}, {
				__index = function(_, item)
					return "Enum." .. group .. "." .. item
				end,
			})
		end,
	})
end

local function color3(hex)
	return { hex = hex }
end


-- Un monde = un faux jeu. opts : v4, v4dev, boosts, boostsdev, finish, finishdev, isDev, touch, decals = { nom = texture },
-- f2r = { Pill_<Clé> = image } (écran converti UI_EventPills_F2R dans le PlayerGui).
local PATHS = {
	AdminAbuse = "src/shared/Config/AdminAbuse.luau",
	LiveEvents = "src/shared/Config/LiveEvents.luau",
	DeepFreeze = "src/shared/Config/DeepFreeze.luau",
	HudFixes1612 = "src/shared/Config/HudFixes1612.luau",
	EventPillsController = "src/client/Controllers/EventPillsController.luau",
}
BONUSES = {}
local function newWorld(opts)
	queue = {}
	local ws = newNode("Workspace")
	ws.Name = "Workspace"
	function ws:GetServerTimeNow()
		return CLOCK.t
	end
	local players = newNode("Players")
	local me = newNode("Player")
	me.Parent = players
	me.attrs.PaidRandomItems = "allowed"
	players.LocalPlayer = me
	local playerGui = newNode("PlayerGui")
	playerGui.Name = "PlayerGui"
	playerGui.Parent = me
	local rs = newNode("Folder")
	local shared = newNode("Folder")
	shared.Name = "Shared"
	shared.Parent = rs
	local config = newNode("Folder")
	config.Name = "Config"
	config.Parent = shared
	for _, n in { "AdminAbuse", "LiveEvents", "DeepFreeze", "Monetization", "Features", "ProductIds", "HudFixes1612" } do
		local m = newNode("ModuleScript")
		m.Name = n
		m.Parent = config
	end
	-- Assets : un modèle sans rapport (même nom qu'une icône, pas un Decal), puis les Decals de Clément dans Assets/Icons.
	local assets = newNode("Folder")
	assets.Name = "Assets"
	assets.Parent = rs
	local decoy = newNode("Model")
	decoy.Name = "UI_Icon_Sleep"
	decoy.Parent = assets
	local icons = newNode("Folder")
	icons.Name = "Icons"
	icons.Parent = assets
	for name, texture in opts.decals or {} do
		local d = newNode("Decal")
		d.Name = name
		d.Texture = texture
		d.Parent = icons
	end
	if opts.f2r then
		local screen = newNode("ScreenGui")
		screen.Name = "UI_EventPills_F2R"
		screen.Enabled = false
		screen.Parent = playerGui
		local catalogue = newNode("Frame")
		catalogue.Name = "Catalogue"
		catalogue.Parent = screen
		for name, image in opts.f2r do
			local pill = newNode("Frame")
			pill.Name = name
			pill.Parent = catalogue
			local icon = newNode("ImageLabel")
			icon.Name = "Icon"
			icon.Image = image
			icon.Parent = pill
		end
	end
	local input = { PreferredInput = if opts.touch then "Enum.PreferredInput.Touch" else "Enum.PreferredInput.KeyboardAndMouse" }
	local services = { Players = players, ReplicatedStorage = rs, Workspace = ws, UserInputService = input }
	local game = {}
	function game:GetService(n)
		return assert(services[n], "service inconnu " .. n)
	end
	local fakes = {
		Monetization = { ServerLuck = { Enabled = true, Attribute = "ServerLuck", EndsAtAttribute = "ServerLuckEndsAt", Banner = { Title = "SERVER LUCK %s", Effect = "Rarer boxes for everyone" } } },
		Features = {
			EventPillsV4 = opts.v4 == true,
			EventPillsV4Dev = opts.v4dev == true,
			BoostPillsAll = opts.boosts == true,
			BoostPillsAllDev = opts.boostsdev == true,
			EventPillsV4Finish = opts.finish == true,
			EventPillsV4FinishDev = opts.finishdev == true,
			HudFixes1612 = opts.fixes == true,
			HudFixes1612Dev = opts.fixesdev == true,
		},
		ProductIds = { IsDev = opts.isDev == true },
		HudMenuController = { BonusList = function() return table.clone(BONUSES) end },
	}
	local cache = {}
	local env
	local function req(m)
		if cache[m] ~= nil then
			return cache[m]
		end
		local value
		if fakes[m.Name] ~= nil then
			value = fakes[m.Name]
		else
			local fn = assert(loadstring(assert(SOURCES[PATHS[m.Name]], m.Name), "=" .. m.Name))
			setfenv(fn, setmetatable({ script = m, require = req, game = game }, { __index = env }))
			value = fn()
		end
		cache[m] = value
		return value
	end
	env = setmetatable({
		task = task,
		Enum = enumProxy(),
		Instance = { new = newNode },
		Vector2 = { new = function(x, y) return { X = x, Y = y } end },
		UDim = { new = function(s, o) return { Scale = s, Offset = o } end },
		UDim2 = {
			new = function(sx, ox, sy, oy) return { sx = sx, ox = ox, sy = sy, oy = oy } end,
			fromScale = function(sx, sy) return { sx = sx, ox = 0, sy = sy, oy = 0 } end,
			fromOffset = function(ox, oy) return { sx = 0, ox = ox, sy = 0, oy = oy } end,
		},
		Color3 = { new = function() return color3("#000000") end, fromRGB = function() return color3("rgb") end, fromHex = color3 },
		Font = { new = function(family, weight) return { family = family, weight = weight } end },
		TweenInfo = { new = function() return {} end },
		game = game,
		script = nil,
		require = req,
		warn = function() end,
	}, { __index = _G })
	local controllers = newNode("Folder")
	local m = newNode("ModuleScript")
	m.Name = "EventPillsController"
	m.Parent = controllers
	local hm = newNode("ModuleScript")
	hm.Name = "HudMenuController"
	hm.Parent = controllers
	return { ws = ws, me = me, playerGui = playerGui, Pills = req(m) }
end
