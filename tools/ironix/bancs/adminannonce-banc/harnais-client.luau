-- Banc fileannonces (Cantin 17/12, Features.TopAnnounceQueue / TopAnnounceQueueDev) : une seule file pour le haut de l'écran.
-- SOURCES, VERBOSE et MODE posés par run.sh. MODE = "on" (vrai Features, jeu DEV), "prod" (vrai Features, IsDev faux) ou
-- "coupe" (Features où TopAnnounceQueueDev est remis à false, jeu DEV). Attentes écrites en dur.
-- Vrais modules : Controllers/UI/TopSlot, AnnounceController, EventPillsController, AdminAnnouncementController,
-- ZoneBannerController, Config/Features, DeepFreeze, Announce, LiveEvents, AdminAbuse, AdminAnnounce, Contract/Find.
-- Faux : ProductIds, Monetization, Icons, Zones, UiMotion, AdvicePanel, Format, ZoneGateController, UI/Motion (sortie de
-- 0,2 s, puis son « after »). Faux Roblox : arbre d'instances, signaux, planificateur de task, horloge par pas de 0,1 s.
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
local function near(a, b, tol)
	return type(a) == "number" and math.abs(a - b) <= (tol or 0.15)
end

---------------------------------------------------------------- faux Roblox
local CLOCK = { t = 0 }
local queue = {}
local function schedule(delay, fn)
	table.insert(queue, { at = CLOCK.t + (delay or 0), fn = fn })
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
	defer = function(fn, ...)
		local args = table.pack(...)
		schedule(0, function()
			resume(coroutine.create(fn), table.unpack(args, 1, args.n))
		end)
	end,
	delay = function(delay, fn, ...)
		local args = table.pack(...)
		schedule(delay, function()
			resume(coroutine.create(fn), table.unpack(args, 1, args.n))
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

local function signal()
	local s = { handlers = {} }
	function s:Connect(fn)
		local h = { fn = fn }
		table.insert(self.handlers, h)
		return {
			Disconnect = function()
				local at = table.find(s.handlers, h)
				if at then
					table.remove(s.handlers, at)
				end
			end,
		}
	end
	function s:Fire(...)
		for _, h in table.clone(self.handlers) do
			if table.find(self.handlers, h) then
				h.fn(...)
			end
		end
	end
	return s
end

local HEARTBEAT = signal()
local OBSERVE = nil -- fonction appelée à la fin de chaque pas
local function advance(seconds)
	local target = CLOCK.t + seconds
	while CLOCK.t < target - 1e-9 do
		CLOCK.t += 0.1
		local due, rest = {}, {}
		for _, item in queue do
			table.insert(if item.at <= CLOCK.t + 1e-9 then due else rest, item)
		end
		queue = rest
		for _, item in due do
			item.fn()
		end
		HEARTBEAT:Fire(0.1)
		if OBSERVE then
			OBSERVE()
		end
	end
end

local GUI_CLASSES = { ScreenGui = true, Frame = true, TextLabel = true, TextButton = true, ImageLabel = true }
local Node = {}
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
	return self.ClassName == class or (class == "GuiObject" and GUI_CLASSES[self.ClassName] == true and self.ClassName ~= "ScreenGui") or (class == "GuiButton" and self.ClassName == "TextButton")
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
function Node:WaitForChild(name)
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
function Node:Clone()
	local copy = newNode(self.ClassName)
	for k, v in self do
		if k ~= "kids" and k ~= "parentRaw" and k ~= "attrs" and k ~= "signals" and k ~= "attrSignals" and k ~= "AttributeChanged" and k ~= "ChildAdded" and k ~= "MouseEnter" and k ~= "MouseLeave" and k ~= "Activated" and k ~= "destroyed" then
			rawset(copy, k, v)
		end
	end
	for _, c in self.kids do
		c:Clone().Parent = copy
	end
	return copy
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

---------------------------------------------------------------- monde
local PATHS = {
	TopSlot = "src/client/Controllers/UI/TopSlot.luau",
	AnnounceController = "src/client/Controllers/AnnounceController.luau",
	EventPillsController = "src/client/Controllers/EventPillsController.luau",
	AdminAnnouncementController = "src/client/Controllers/AdminAnnouncementController.luau",
	ZoneBannerController = "src/client/Controllers/ZoneBannerController.luau",
	Features = "src/shared/Config/Features.luau",
	DeepFreeze = "src/shared/Config/DeepFreeze.luau",
	Announce = "src/shared/Config/Announce.luau",
	LiveEvents = "src/shared/Config/LiveEvents.luau",
	AdminAbuse = "src/shared/Config/AdminAbuse.luau",
	AdminAnnounce = "src/shared/Config/AdminAnnounce.luau",
	Find = "src/shared/Contract/Find.luau",
}

local function folder(name, parent)
	local f = newNode("Folder")
	f.Name = name
	f.Parent = parent
	return f
end
local function moduleNode(name, parent)
	local m = newNode("ModuleScript")
	m.Name = name
	m.Parent = parent
	return m
end
local function label(name, parent, text)
	local l = newNode("TextLabel")
	l.Name = name
	l.Text = text or ""
	l.TextTransparency = 0
	l.TextStrokeTransparency = 1
	l.BackgroundTransparency = 1
	l.Parent = parent
	return l
end

local function newWorld(isDev)
	queue = {}
	HEARTBEAT = signal()
	OBSERVE = nil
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
	local shared = folder("Shared", rs)
	local config = folder("Config", shared)
	local contract = folder("Contract", shared)
	for _, n in { "Features", "DeepFreeze", "Announce", "LiveEvents", "AdminAbuse", "AdminAnnounce", "ProductIds", "Monetization", "Zones", "UiMotion" } do
		moduleNode(n, config)
	end
	moduleNode("Find", contract)
	moduleNode("Icons", contract)
	moduleNode("AdvicePanel", shared)
	moduleNode("Format", shared)
	local controllers = folder("Controllers", nil)
	for _, n in { "AnnounceController", "EventPillsController", "AdminAnnouncementController", "ZoneBannerController", "ZoneGateController" } do
		moduleNode(n, controllers)
	end
	local ui = folder("UI", controllers)
	moduleNode("TopSlot", ui)
	moduleNode("Motion", ui)

	-- Écran UI_Announce de Clément (faux) : Banner > Message.
	local announce = newNode("ScreenGui")
	announce.Name = "UI_Announce"
	announce.Enabled = false
	announce.DisplayOrder = 5
	announce.Parent = playerGui
	local banner = newNode("Frame")
	banner.Name = "Banner"
	banner.Visible = true
	banner.Parent = announce
	label("Message", banner)
	-- Écran UI_ZoneBanner de Clément (faux).
	local zoneGui = newNode("ScreenGui")
	zoneGui.Name = "UI_ZoneBanner"
	zoneGui.Enabled = false
	zoneGui.DisplayOrder = 5
	zoneGui.Parent = playerGui
	local zoneBanner = newNode("Frame")
	zoneBanner.Name = "Banner"
	zoneBanner.BackgroundTransparency = 0.2
	zoneBanner.Parent = zoneGui
	label("ZoneName", zoneBanner)
	local advice = newNode("Frame")
	advice.Name = "Advice"
	advice.Parent = zoneGui
	label("Speed", advice)
	label("Damage", advice)
	label("Difficulty", zoneGui)

	local motionLog = {}
	local zoneState = { zone = 0, cb = nil }
	local services = {
		Players = players,
		ReplicatedStorage = rs,
		Workspace = ws,
		UserInputService = { PreferredInput = "Enum.PreferredInput.KeyboardAndMouse" },
		TweenService = {
			Create = function(_, object, _, props)
				return {
					Play = function()
						for k, v in props do
							object[k] = v
						end
					end,
					Cancel = function() end,
					Completed = signal(),
				}
			end,
		},
		RunService = { IsStudio = function() return false end, Heartbeat = { Connect = function(_, fn) return HEARTBEAT:Connect(fn) end } },
	}
	local game = {}
	function game:GetService(n)
		return assert(services[n], "service inconnu " .. n)
	end
	local fakes = {
		ProductIds = { IsDev = isDev },
		Monetization = { ServerLuck = { Enabled = true, Attribute = "ServerLuck", EndsAtAttribute = "ServerLuckEndsAt", Banner = { Title = "SERVER LUCK %s", Effect = "Rarer boxes for everyone" } } },
		Icons = { Prefix = "ICON_", get = function() return nil end },
		Zones = { [1] = { City = "LONDON", Theme = "Mini Mart", SpeedRequired = 10 }, [2] = { City = "TOKYO", Theme = "Toys", SpeedRequired = 40 } },
		UiMotion = { ZoneBanner = { Screen = "UI_ZoneBanner", FadeIn = 0.35, Hold = 3, FadeOut = 0.6 } },
		AdvicePanel = {
			DamageAttribute = "Damage",
			SpeedAttribute = "WalkSpeed",
			Colors = { Green = "vert", Orange = "orange", Red = "rouge" },
			levels = function() return "Green", "Green" end,
			strengthText = function() return "Strength 1" end,
		},
		Format = { short = function(n) return tostring(n) end },
		ZoneGateController = {
			OnZoneChanged = function(fn) zoneState.cb = fn end,
			GetZone = function() return zoneState.zone end,
		},
		-- Sortie de Clément : 0,2 s, puis l'écran s'éteint et « after » est appelé.
		Motion = {
			Open = function(gui)
				gui.Enabled = true
				table.insert(motionLog, "Open")
			end,
			Close = function(gui, after)
				table.insert(motionLog, "Close")
				task.delay(0.2, function()
					gui.Enabled = false
					if after then
						after()
					end
				end)
			end,
		},
	}
	local cache = {}
	local env
	local function req(m)
		assert(m ~= nil, "require de nil")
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
		Color3 = { new = function() return {} end, fromRGB = function() return {} end, fromHex = function(h) return { hex = h } end },
		Font = { new = function(family, weight) return { family = family, weight = weight } end },
		TweenInfo = { new = function() return {} end },
		workspace = ws,
		game = game,
		require = req,
		warn = function(...)
			local m = table.concat({ ... }, " ")
			if m:find("TopSlot", 1, true) then
				print("ERREUR " .. m)
				fails += 1
			end
		end,
		print = function() end,
	}, { __index = _G })
	local w = { ws = ws, me = me, playerGui = playerGui, announce = announce, zoneGui = zoneGui, zone = zoneState, motionLog = motionLog }
	w.TopSlot = req(ui:FindFirstChild("TopSlot"))
	w.Announce = req(controllers:FindFirstChild("AnnounceController"))
	w.Pills = req(controllers:FindFirstChild("EventPillsController"))
	w.Admin = req(controllers:FindFirstChild("AdminAnnouncementController"))
	w.Zone = req(controllers:FindFirstChild("ZoneBannerController"))
	w.Pills.Start()
	w.Zone.Start()
	return w
end

-- Ce qui est dans l'emplacement du haut en ce moment : { { kind, text } }.
local function inSlot(w)
	local out = {}
	if w.announce.Enabled == true then
		table.insert(out, { "Announce", w.announce.Banner.Message.Text })
	end
	local pills = w.playerGui:FindFirstChild("UI_EventPills")
	if pills then
		for _, d in pills:GetDescendants() do
			if d.Name:sub(1, 7) == "Ribbon_" then
				table.insert(out, { "Ribbon", d.Text })
			end
		end
	end
	local chat = w.playerGui:FindFirstChild("UI_AnnounceChat")
	if chat then
		for _, d in chat:GetDescendants() do
			if d.Name:sub(1, 5) == "Line_" then
				table.insert(out, { "Admin", d:FindFirstChild("MessageLabel", true).Text })
			end
		end
	end
	if w.zoneGui.Enabled == true then
		table.insert(out, { "Zone", w.zoneGui:FindFirstChild("ZoneName", true).Text })
	end
	return out
end

-- Suit l'emplacement : nombre maximal à la fois, et chaque apparition (texte, début, fin).
local function watch(w)
	local log = { max = 0, shows = {} }
	local open = {}
	OBSERVE = function()
		local now = inSlot(w)
		log.max = math.max(log.max, #now)
		local seen = {}
		for _, item in now do
			local key = item[1] .. "|" .. item[2]
			seen[key] = true
			if open[key] == nil then
				local show = { kind = item[1], text = item[2], from = CLOCK.t }
				open[key] = show
				table.insert(log.shows, show)
			end
		end
		for key, show in open do
			if not seen[key] then
				show.to = CLOCK.t
				open[key] = nil
			end
		end
	end
	OBSERVE()
	return log
end
local function texts(log)
	local out = {}
	for _, show in log.shows do
		table.insert(out, show.text)
	end
	return table.concat(out, " / ")
end
local function luck(w, factor, minutes)
	w.ws:SetAttribute("ServerLuckEndsAt", CLOCK.t + minutes * 60)
	w.ws:SetAttribute("ServerLuck", factor)
end

