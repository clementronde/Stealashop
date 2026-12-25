-- Banc eventtop : faux Roblox (instances, signaux, planificateur, tweens, horloge) et chargement des vrais modules de src.
local checks, fails = 0, 0
function check(label, cond, detail)
	checks += 1
	if cond then
		if VERBOSE then print("ok    " .. label) end
	else
		fails += 1
		print("ÉCHEC " .. label .. (if detail ~= nil then " (" .. tostring(detail) .. ")" else ""))
	end
end
function same(label, got, want)
	check(label, got == want, `lu {got}, attendu {want}`)
end
function summary()
	print(`banc eventtop : {checks} vérification(s), {fails} échec(s)`)
end

local realRequire = nil
CLOCK = 1000
local queue, serial = {}, 0
local function at(time, fn)
	serial += 1
	table.insert(queue, { at = time, n = serial, fn = fn })
end
local function resume(co, ...)
	local ok, err = coroutine.resume(co, ...)
	if not ok then
		fails += 1
		print("ÉCHEC erreur dans un fil : " .. tostring(err) .. "\n" .. debug.traceback(co))
	end
end
task = {
	spawn = function(fn, ...)
		local co = if type(fn) == "thread" then fn else coroutine.create(fn)
		resume(co, ...)
		return co
	end,
	defer = function(fn, ...)
		local args = { ... }
		at(CLOCK, function() resume(coroutine.create(fn), table.unpack(args)) end)
	end,
	delay = function(time, fn, ...)
		local args = { ... }
		at(CLOCK + time, function() resume(coroutine.create(fn), table.unpack(args)) end)
	end,
	wait = function(time)
		local co = coroutine.running()
		at(CLOCK + (time or 0), function() resume(co, time) end)
		return coroutine.yield()
	end,
	cancel = function() end,
}
TWEENS = {} -- tous les tweens joués : { object, time, style, direction, goal, at }
local active = {}
local heartbeat
-- Une image = 0,05 s : tweens (en ligne droite), puis ce qui est dû dans l'ordre.
function advance(seconds)
	local target = CLOCK + seconds
	while CLOCK < target - 1e-6 do
		CLOCK = math.min(CLOCK + 0.05, target)
		for i = #active, 1, -1 do
			local tw = active[i]
			local k = math.min((CLOCK - tw.at) / math.max(tw.time, 1e-6), 1)
			for key, goal in tw.goal do
				local from = tw.from[key]
				tw.object[key] = if k >= 1 then goal elseif type(goal) == "number" then from + (goal - from) * k else from:Lerp(goal, k)
			end
			if k >= 1 then table.remove(active, i) end
		end
		repeat
			local best
			for i, item in queue do
				if item.at <= CLOCK + 1e-9 and (best == nil or item.at < queue[best].at or (item.at == queue[best].at and item.n < queue[best].n)) then best = i end
			end
			if best then table.remove(queue, best).fn() end
		until best == nil
		heartbeat:Fire(0.05)
	end
end

local function signal()
	local s = { list = {} }
	function s:Connect(fn)
		local c = { fn = fn, on = true }
		table.insert(self.list, c)
		return { Disconnect = function() c.on = false end }
	end
	function s:Fire(...)
		for _, c in table.clone(self.list) do
			if c.on then c.fn(...) end
		end
	end
	return s
end
heartbeat = signal()

local V2 = {}
V2.__index = V2
V2.__eq = function(a, b) return a.X == b.X and a.Y == b.Y end
Vector2 = { new = function(x, y) return setmetatable({ X = x or 0, Y = y or 0 }, V2) end }
local UD = {}
UD.__index = UD
UD.__eq = function(a, b) return a.Scale == b.Scale and a.Offset == b.Offset end
UDim = { new = function(s, o) return setmetatable({ Scale = s or 0, Offset = o or 0 }, UD) end }
local U2 = {}
U2.__index = U2
U2.__eq = function(a, b) return a.X == b.X and a.Y == b.Y end
U2.__tostring = function(a) return `\{{a.X.Scale}, {a.X.Offset}, {a.Y.Scale}, {a.Y.Offset}}` end
function U2:Lerp(b, k)
	local function m(x, y) return x + (y - x) * k end
	return UDim2.new(m(self.X.Scale, b.X.Scale), m(self.X.Offset, b.X.Offset), m(self.Y.Scale, b.Y.Scale), m(self.Y.Offset, b.Y.Offset))
end
UDim2 = {
	new = function(sx, ox, sy, oy)
		if type(sx) == "table" then return setmetatable({ X = sx, Y = ox }, U2) end
		return setmetatable({ X = UDim.new(sx, ox), Y = UDim.new(sy, oy) }, U2)
	end,
	fromScale = function(x, y) return UDim2.new(x, 0, y, 0) end,
	fromOffset = function(x, y) return UDim2.new(0, x, 0, y) end,
}
Enum = setmetatable({}, { __index = function(_, group) return setmetatable({}, { __index = function(_, item) return `{group}.{item}` end }) end })
Color3 = setmetatable({}, { __index = function() return function(...) return { ... } end end })
Vector3 = setmetatable({ one = 1, zero = 0 }, { __index = function() return function(x, y, z) return { X = x, Y = y, Z = z } end end })
for _, name in { "NumberRange", "NumberSequence", "ColorSequence", "ColorSequenceKeypoint", "NumberSequenceKeypoint", "CFrame", "Rect", "PhysicalProperties", "BrickColor", "Font", "TweenInfoX" } do
	getfenv()[name] = setmetatable({}, { __index = function() return function(...) return { ... } end end })
end
TweenInfo = { new = function(time, style, direction) return { Time = time, Style = style, Direction = direction } end }

local GUI = { Frame = true, TextLabel = true, TextButton = true, ImageLabel = true }
local Node = {}
local meta = {}
local REAL = {} -- propriétés de l'instance
Instance = {
	new = function(class)
		local n = setmetatable({}, meta)
		REAL[n] = { ClassName = class, Name = class, Visible = true, kids = {}, attrs = {}, sig = {}, asig = {}, AttributeChanged = signal(), ChildAdded = signal(), DescendantAdded = signal(), Activated = signal(), MouseEnter = signal(), MouseLeave = signal() }
		return n
	end,
}
meta.__index = function(self, key)
	local p = REAL[self]
	if Node[key] then return Node[key] end
	if key == "Parent" then return p.parent end
	if p[key] ~= nil then return p[key] end
	for _, kid in p.kids do
		if REAL[kid].Name == key then return kid end
	end
	if key == "LayoutOrder" then return 0 end
	return nil
end
meta.__newindex = function(self, key, value)
	local p = REAL[self]
	if key == "Parent" then
		if p.parent then
			local list = REAL[p.parent].kids
			table.remove(list, table.find(list, self))
		end
		p.parent = value
		if value then
			table.insert(REAL[value].kids, self)
			REAL[value].ChildAdded:Fire(self)
		end
		return
	end
	local before = p[key]
	p[key] = value
	if before ~= value and p.sig[key] then p.sig[key]:Fire() end
end
meta.__tostring = function(self) return REAL[self].Name end
function Node:IsA(class)
	local c = self.ClassName
	return c == class or class == "Instance" or (class == "GuiObject" and GUI[c] == true) or (class == "GuiButton" and c == "TextButton") or (class == "GuiBase2d" and (GUI[c] == true or c == "ScreenGui"))
end
function Node:FindFirstChild(name, deep)
	for _, kid in REAL[self].kids do
		if REAL[kid].Name == name then return kid end
	end
	for _, kid in if deep then REAL[self].kids else {} do
		local found = kid:FindFirstChild(name, true)
		if found then return found end
	end
	return nil
end
function Node:WaitForChild(name) return self:FindFirstChild(name) or (if realRequire then error("WaitForChild " .. name) else nil) end
function Node:FindFirstChildOfClass(class)
	for _, kid in REAL[self].kids do
		if REAL[kid].ClassName == class then return kid end
	end
	return nil
end
function Node:FindFirstAncestorWhichIsA(class)
	local p = self.Parent
	while p and not p:IsA(class) do p = p.Parent end
	return p
end
function Node:GetChildren() return table.clone(REAL[self].kids) end
function Node:GetDescendants()
	local list = {}
	for _, kid in REAL[self].kids do
		table.insert(list, kid)
		for _, d in kid:GetDescendants() do table.insert(list, d) end
	end
	return list
end
function Node:IsDescendantOf(other)
	local p = self.Parent
	while p do
		if p == other then return true end
		p = p.Parent
	end
	return false
end
function Node:Clone()
	local n = Instance.new(self.ClassName)
	for key, value in REAL[self] do
		if type(value) ~= "table" or getmetatable(value) ~= nil and REAL[value] == nil then REAL[n][key] = value end
	end
	REAL[n].parent = nil
	REAL[n].attrs = table.clone(REAL[self].attrs)
	for _, kid in REAL[self].kids do kid:Clone().Parent = n end
	return n
end
function Node:Destroy()
	for _, kid in table.clone(REAL[self].kids) do kid:Destroy() end
	self.Parent = nil
end
function Node:GetAttribute(name) return REAL[self].attrs[name] end
function Node:GetAttributes() return table.clone(REAL[self].attrs) end
function Node:SetAttribute(name, value)
	local p = REAL[self]
	if p.attrs[name] == value then return end
	p.attrs[name] = value
	if p.asig[name] then p.asig[name]:Fire() end
	p.AttributeChanged:Fire(name)
end
function Node:GetAttributeChangedSignal(name)
	local p = REAL[self]
	p.asig[name] = p.asig[name] or signal()
	return p.asig[name]
end
function Node:GetPropertyChangedSignal(name)
	local p = REAL[self]
	p.sig[name] = p.sig[name] or signal()
	return p.sig[name]
end

---------------------------------------------------------------- un monde neuf par scénario
-- opts : off (interrupteur coupé), noScreen, hudMenu (vrai HudMenuController), broken (chemin retiré de l'écran), w, h, touch, console, mutations, start(ws, me) avant l'arrivée
function newWorld(opts)
	queue, active, TWEENS, realRequire = {}, {}, {}, nil
	heartbeat = signal()
	local W = { off = opts.off == true }
	local ws, me = Instance.new("Workspace"), Instance.new("Player")
	W.ws, W.me = ws, me
	function W.now() return CLOCK end
	Node.GetServerTimeNow = function() return CLOCK end
	local touch = opts.touch == true
	W.w, W.h = opts.w or 1920, opts.h or 1080
	ws.CurrentCamera = { ViewportSize = Vector2.new(W.w, W.h) }
	local bar = if opts.console then 0 else 58
	local tagged = {}
	W.tagged, W.tagSignal = tagged, signal()
	local gui, rs, starter = Instance.new("PlayerGui"), Instance.new("Folder"), Instance.new("StarterGui")
	gui.Name = "PlayerGui"
	gui.Parent = me
	W.gui, W.starter = gui, starter
	me:SetAttribute("PaidRandomItems", "allowed")
	me:SetAttribute("Cash", 1000)
	local services = {
		Players = { LocalPlayer = me, PlayerRemoving = signal() },
		ReplicatedStorage = rs, StarterGui = starter, Workspace = ws,
		RunService = { IsStudio = function() return true end, IsServer = function() return false end, IsClient = function() return true end, Heartbeat = heartbeat, RenderStepped = heartbeat },
		TweenService = { Create = function(_, object, info, goal)
			return { Play = function()
				local tw = { object = object, time = info.Time, style = info.Style, direction = info.Direction, goal = goal, at = CLOCK, from = {} }
				for key in goal do tw.from[key] = object[key] end
				for i = #active, 1, -1 do
					if active[i].object == object then
						for key in goal do
							if active[i].goal[key] ~= nil then table.remove(active, i) break end
						end
					end
				end
				table.insert(active, tw)
				table.insert(TWEENS, tw)
			end, Cancel = function() end, Completed = signal() }
		end },
		GuiService = {
			IsTenFootInterface = function() return opts.console == true end,
			GetInsetArea = function() return { Min = Vector2.new(0, -bar), Max = Vector2.new(W.w, W.h - bar), Width = W.w, Height = W.h } end,
			GetPropertyChangedSignal = function() return signal() end, TopbarInset = { Min = Vector2.new(0, 0), Max = Vector2.new(0, 58) },
		},
		UserInputService = { TouchEnabled = touch, KeyboardEnabled = not touch, PreferredInput = "PreferredInput.KeyboardAndMouse", GetPropertyChangedSignal = function() return signal() end, LastInputTypeChanged = signal() },
		CollectionService = { GetTagged = function() return table.clone(tagged) end, GetInstanceAddedSignal = function() return W.tagSignal end },
	}
	local game = { GameId = 10774974820, PlaceId = 131580149465482, GetService = function(_, name) return services[name] or error("service " .. name) end }

	-- Arbre de scripts, d'après les chemins de SOURCES ; façades des voisins.
	local paths, fakes = {}, {}
	local client, server = Instance.new("Folder"), Instance.new("Folder")
	local function folder(parent, name)
		local f = parent:FindFirstChild(name)
		if f == nil then
			f = Instance.new("Folder")
			f.Name = name
			f.Parent = parent
		end
		return f
	end
	local function module(parent, name)
		local m = parent:FindFirstChild(name)
		if m == nil then
			m = Instance.new("ModuleScript")
			m.Name = name
			m.Parent = parent
		else
			REAL[m].ClassName = "ModuleScript"
		end
		return m
	end
	for path in SOURCES do
		if path == "client/Controllers/HudMenuController.luau" and not opts.hudMenu then continue end -- bonus permanents
		local parts = string.split(string.gsub(path, "%.luau$", ""), "/")
		local parent = if parts[1] == "shared" then folder(rs, "Shared") elseif parts[1] == "client" then client else server
		for i = 2, #parts - 1 do parent = folder(parent, parts[i]) end
		paths[module(parent, parts[#parts])] = path
	end
	local shared, controllers = rs.Shared, client.Controllers
	W.says = {} -- réponses des contrôleurs voisins
	for name, methods in { HudController = { "IsHeistTimerShown", "IsPoliceTimerShown" }, HeistController = { "InHeist" }, ChaseController = { "IsChased" }, TheftAlertController = { "IsShown" } } do
		local api = {}
		for _, method in methods do api[method] = function() return W.says[method] == true end end
		fakes[module(controllers, name)] = api
	end
	fakes[module(controllers.UI, "Motion")] = { Activated = function(button) return button.Activated end, Placed = function(_, p) return p end, Unplaced = function(_, p) return p end }
	W.features = {}
	local changed = signal()
	W.featureChanged = changed
	fakes[module(shared, "LiveFeatures")] = {
		On = function(name)
			if name == "EventTop" then return not W.off end
			if name == "EventMutations" then return opts.mutations == true end
			local f = W.require(shared.Config.Features)
			return f[name] == true or f[name .. "Dev"] == true
		end,
		OnChanged = function(fn) changed:Connect(fn) return function() end end,
	}
	W.reports = {}
	fakes[module(shared, "FallbackSignal")] = { On = function() return true end, Withdraw = function() end, Report = function(id, why) table.insert(W.reports, id .. " : " .. why) end }
	W.reveal = signal()
	fakes[module(folder(shared, "Net"), "Net")] = { Client = { RevealStarted = W.reveal } }

	local cache = {}
	local env = setmetatable({ game = game, workspace = ws, Workspace = ws, warn = function(...) table.insert(W.reports, "warn " .. tostring((...))) end, os = { clock = function() return CLOCK end, time = function() return math.floor(CLOCK) end, date = os.date }, type = type, typeof = function(v)
		return if REAL[v] then "Instance" elseif getmetatable(v) == U2 then "UDim2" elseif getmetatable(v) == V2 then "Vector2" else type(v)
	end, setmetatable = function(t, m) return setmetatable(t, if m and m.__mode then {} else m) end }, { __index = getfenv() })
	function W.require(m)
		if cache[m] ~= nil then return cache[m] end
		if fakes[m] then return fakes[m] end
		local path = paths[m]
		local source = SOURCES[path] or error("module absent " .. tostring(m))
		if path == "shared/Config/Features.luau" and not opts.display then -- L-1050 (EventDisplay) : scénario 12 seulement
			source = string.gsub(source, "(\n%s+EventDisplayD?e?v? = )true,", "%1false,")
		end
		local fn, err = loadstring(source, "=" .. path)
		if fn == nil then error(err) end
		setfenv(fn, setmetatable({ script = m, require = W.require }, { __index = env }))
		cache[m] = fn()
		return cache[m]
	end
	realRequire = W.require

	-- Écrans du joueur.
	local function screen(name, insetTop, childName, y, class)
		local s = Instance.new("ScreenGui")
		s.Name, s.Enabled = name, name ~= "UI_ZoneBanner" -- éteint au repos : allumé, il cache la rangée (L-1045)
		s.AbsoluteSize, s.AbsolutePosition = Vector2.new(W.w, W.h - insetTop), Vector2.new(0, insetTop - bar)
		local child = Instance.new(class or "Frame")
		child.Name, child.Position, child.Size = childName, y, UDim2.new(0.5, 0, 0, 40)
		child.Parent = s
		s.Parent = gui
		return s
	end
	screen("UI_HUD", bar, "HeistTimer", UDim2.new(0.5, 0, 0.094, 0), "TextLabel").HeistTimer.Visible = false
	screen("UI_ZoneBanner", bar, "Banner", UDim2.new(0.5, 0, 0, 4))
	screen("UI_Announce", bar, "Banner", UDim2.new(0.5, 0, 0, 4))
	function W.copy()
		local source = starter:FindFirstChild("UI_EventTop")
		if source == nil then return nil end
		local s = source:Clone()
		s.AbsoluteSize, s.AbsolutePosition = Vector2.new(W.w, W.h), Vector2.new(0, -bar)
		s.Parent = gui
		return s
	end
	if not opts.noScreen then
		local s = buildScreen()
		s.AbsoluteSize, s.AbsolutePosition = Vector2.new(W.w, W.h), Vector2.new(0, -bar)
		if opts.broken then
			local node = s
			for _, part in string.split(opts.broken, ".") do node = node[part] end
			node:Destroy()
		end
		s.Parent = starter
		W.copy()
	end
	function W.top() return gui:FindFirstChild("UI_EventTop") end
	function W.set(name, value) ws:SetAttribute(name, value) end
	-- Comme AdminAbuseService.publishState : tous les attributs dans la même image.
	local boosts, theme = {}, nil
	function W.publish()
		local ids = {}
		for _, id in { "Luck", "Cash", "Speed", "Glass", "Trucks" } do
			local b = boosts[id]
			ws:SetAttribute("AdminAbuseFactor_" .. id, if b then b[1] else nil)
			ws:SetAttribute("AdminAbuseEndsAt_" .. id, if b then b[2] else nil)
			if b then table.insert(ids, id) end
		end
		ws:SetAttribute("AdminAbuseList", if #ids > 0 then table.concat(ids, ",") else nil)
		ws:SetAttribute("AdminAbuseTheme", if theme then theme[1] else nil)
		ws:SetAttribute("AdminAbuseThemeEndsAt", if theme then theme[2] else nil)
	end
	function W.boost(id, factor, seconds)
		boosts[id] = if factor then { factor, CLOCK + seconds } else nil
		W.publish()
	end
	function W.theme(id, seconds) -- nil : arrêt du seul thème
		if id == nil then
			theme = nil
		else
			for _, b in ({ Disco = { { "Speed", 1.5 }, { "Cash", 1.5 } }, MeteorShower = { { "Luck", 1.5 } }, Cloverfall = { { "Luck", 2 } }, SpeedStorm = { { "Speed", 2 } } })[id] do
				boosts[b[1]] = { b[2], CLOCK + seconds }
			end
			theme = { id, CLOCK + seconds }
		end
		W.publish()
	end
	function W.expire() -- AdminAbuseService.Step
		for id, b in boosts do
			if CLOCK >= b[2] then boosts[id] = nil end
		end
		if theme and CLOCK >= theme[2] then theme = nil end
		W.publish()
	end
	function W.live(id, seconds)
		ws:SetAttribute("LiveEvent", id)
		ws:SetAttribute("LiveEventEndsAt", if id then CLOCK + seconds else nil)
	end
	if opts.start then opts.start(W) end
	W.pills, W.main = W.require(controllers.EventPillsController), W.require(controllers.EventTopController)
	W.model, W.view, W.settings = W.require(controllers.EventTop.Model), W.require(controllers.EventTop.View), W.require(shared.Config.EventTop)
	W.mask = W.require(controllers.UI.HudMask)
	W.slot = W.require(controllers.UI.TopSlot)
	W.server = W.require(server.Services.EventTopService)
	W.main.Init()
	task.spawn(W.pills.Start)
	task.spawn(W.main.Start)
	advance(opts.settle or 3)
	function W.cards() return table.concat(W.main.GetState().Cards, " ") end
	function W.card(key) return W.top().Row:FindFirstChild(key) end
	function W.panel() return W.main.GetState().Panel end
	function W.shownPanels()
		local list = {}
		for _, name in { "StartEvent", "StartBoosts2", "StartBoosts3", "StartBoosts4", "StartBoosts5", "Recap", "LastSeconds", "ListPanel" } do
			if W.top()[name].Visible then table.insert(list, name) end
		end
		return table.concat(list, " ")
	end
	return W
end
