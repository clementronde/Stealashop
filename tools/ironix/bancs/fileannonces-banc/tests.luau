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

-- vol : { On, Shown } : LiveFeatures.On("RobberyAlertFirst") et l'alerte de vol à l'écran (Cantin 26/12) ; nil : modules absents.
local function newWorld(isDev, vol)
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
	if vol then
		moduleNode("LiveFeatures", shared)
		moduleNode("TheftAlertController", controllers)
	end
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
		LiveFeatures = { On = function(name) return name == "RobberyAlertFirst" and vol.On end },
		TheftAlertController = { IsShown = function() return vol.Shown end, IsRobbed = function() return false end },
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

local ON = MODE == "on" or MODE == "prodon" -- prodon : PROD, file allumée (alignement du 17/12 tard)
local P = "[" .. MODE .. "] "

---------------------------------------------------------------- 1. trois achats, un ruban de boost serveur, une annonce admin
do
	CLOCK.t = 0
	local w = newWorld(MODE ~= "prod" and MODE ~= "prodon")
	check(P .. "TopSlot.On() : " .. (if ON then "allumé" else "coupé"), w.TopSlot.On() == ON)
	local log = watch(w)
	w.Announce.Push("Ann gave the whole server ×2 LUCK!", "", "", nil, 5)
	w.Announce.Push("Bob gave the whole server ×4 LUCK!", "", "", nil, 5)
	w.Announce.Push("Cid gave the whole server ×8 LUCK!", "", "", nil, 5)
	luck(w, 2, 15)
	w.Admin.Show("Admin says hello", 7)
	advance(0.1)
	if ON then
		check(P .. "à l'arrivée : une seule annonce dans l'emplacement (la première achetée)", #inSlot(w) == 1 and inSlot(w)[1][2] == "Ann gave the whole server ×2 LUCK!", #inSlot(w))
		check(P .. "les pastilles n'attendent pas : la pastille du boost est là tout de suite", w.Pills.GetState().Pills[1] == "ServerLuck", w.Pills.GetState().Pills[1])
		check(P .. "en attente : 2 achats, le ruban et l'admin, dans l'ordre", table.concat(w.TopSlot.GetState().Waiting, ",") == "Announce,Announce,Ribbon,Admin", table.concat(w.TopSlot.GetState().Waiting, ","))
		check(P .. "GetState().Queue : 2 annonces d'achat en attente", w.Announce.GetState().Queue == 2, w.Announce.GetState().Queue)
		advance(45)
		check(P .. "jamais deux à la fois dans l'emplacement du haut", log.max == 1, log.max)
		check(
			P .. "dans l'ordre d'arrivée, aucune perdue",
			texts(log) == "Ann gave the whole server ×2 LUCK! / Bob gave the whole server ×4 LUCK! / Cid gave the whole server ×8 LUCK! / ×2 LUCK 15 MIN / Admin says hello",
			texts(log)
		)
		local s = log.shows
		if #s == 5 then
			-- Achat : 5 s (ServerLuckHold) + 0,2 s de sortie ; ruban : 10 s + 0,45 s de fondu ; admin : ChatSeconds 7 + ChatFade 0,4.
			check(P .. "achat 1 : 5,2 s à l'écran (5 s + sortie)", near(s[1].to - s[1].from, 5.2), s[1].to - s[1].from)
			check(P .. "achat 2 : 5,2 s, après la sortie et le Gap de 0,4 s", near(s[2].to - s[2].from, 5.2) and near(s[2].from - s[1].to, 0.4), s[2].from - s[1].to)
			check(P .. "achat 3 : 5,2 s, après la sortie et le Gap", near(s[3].to - s[3].from, 5.2) and near(s[3].from - s[2].to, 0.4), s[3].from - s[2].to)
			check(P .. "ruban : 10,5 s (10 s + fondu), après la fin de l'achat 3 et son Gap", near(s[4].to - s[4].from, 10.5) and near(s[4].from - s[3].to, 0.4), s[4].to - s[4].from)
			check(P .. "admin : 7,4 s (7 + 0,4 de fondu), juste après le ruban", near(s[5].to - s[5].from, 7.4) and s[5].from >= s[4].to - 1e-6, s[5].to - s[5].from)
			check(P .. "tout est passé vers 34,8 s", near(s[5].to, 34.8, 0.3), s[5].to)
		else
			check(P .. "5 apparitions", false, #s)
		end
		check(P .. "file vide à la fin", not w.TopSlot.Busy() and w.TopSlot.GetState().Dropped == 0)
		check(P .. "la sortie de Clément est jouée à chaque achat (Motion.Close x3)", #table.clone(w.motionLog) == 6)
	else
		local now = inSlot(w)
		local kinds = {}
		for _, item in now do
			kinds[item[1]] = true
		end
		if MODE == "prod" then
			-- PROD d'avant : pas de ruban (EventPillsV4 éteint en PROD), l'annonce d'achat et la ligne admin en même temps.
			check(P .. "comme avant : l'achat et l'admin en même temps (2 à la fois)", #now == 2 and kinds.Announce and kinds.Admin, #now)
		else
			check(P .. "comme avant : achat, ruban et admin en même temps (3 à la fois)", #now == 3 and kinds.Announce and kinds.Ribbon and kinds.Admin, #now)
		end
		check(P .. "comme avant : GetState().Queue = 2 (file d'AnnounceController)", w.Announce.GetState().Queue == 2, w.Announce.GetState().Queue)
		advance(25)
		check(P .. "comme avant : les 3 achats passent, l'un après l'autre (Hold 5, Gap 0,4)", texts(log):find("Ann gave the whole server ×2 LUCK! / ", 1, true) ~= nil and select(2, texts(log):gsub("gave the whole server", "")) == 3, texts(log))
		check(P .. "TopSlot jamais utilisé", not w.TopSlot.Busy() and #w.TopSlot.GetState().Waiting == 0)
	end
end

---------------------------------------------------------------- 2. aucune perdue jusqu'à 30 en attente ; au-delà, la plus ancienne en attente part
do
	CLOCK.t = 0
	local w = newWorld(MODE ~= "prod" and MODE ~= "prodon")
	local log = watch(w)
	for i = 1, 31 do
		w.Announce.Push(`Buyer {i} bought it!`, "", "", nil, 1)
	end
	advance(0.1)
	if ON then
		check(P .. "31 achats : 1 montré + 30 en attente, aucune jetée", #w.TopSlot.GetState().Waiting == 30 and w.TopSlot.GetState().Dropped == 0, #w.TopSlot.GetState().Waiting)
		advance(60)
		check(P .. "31 achats : les 31 montrés, un par un, dans l'ordre", #log.shows == 31 and log.shows[1].text == "Buyer 1 bought it!" and log.shows[31].text == "Buyer 31 bought it!" and log.max == 1, #log.shows)
		local ordered = true
		for i, show in log.shows do
			ordered = ordered and show.text == `Buyer {i} bought it!`
		end
		check(P .. "31 achats : ordre exact", ordered)
	else
		advance(60)
		-- Avant : MaxQueue = 4, la plus ancienne en attente part : 1 montrée + les 4 dernières.
		check(P .. "comme avant : MaxQueue 4, 5 montrés sur 31 (1, puis 28 à 31)", #log.shows == 5 and log.shows[1].text == "Buyer 1 bought it!" and log.shows[2].text == "Buyer 28 bought it!" and log.shows[5].text == "Buyer 31 bought it!", texts(log))
	end
end
if ON then
	CLOCK.t = 0
	local w = newWorld(true)
	local log = watch(w)
	for i = 1, 32 do
		w.Announce.Push(`Buyer {i} bought it!`, "", "", nil, 1)
	end
	advance(60)
	check(P .. "32 achats : une seule jetée (la plus ancienne en attente, n° 2), 31 montrés", w.TopSlot.GetState().Dropped == 1 and #log.shows == 31 and log.shows[1].text == "Buyer 1 bought it!" and log.shows[2].text == "Buyer 3 bought it!", texts(log))
end

---------------------------------------------------------------- 3. entrée de zone
do
	-- 3a. Passage d'arche pendant une annonce.
	CLOCK.t = 0
	local w = newWorld(MODE ~= "prod" and MODE ~= "prodon")
	local log = watch(w)
	w.Announce.Push("Ann gave the whole server ×2 LUCK!", "", "", nil, 4)
	advance(1)
	w.zone.zone = 1
	w.zone.cb(1, 0)
	advance(0.1)
	if ON then
		check(P .. "zone pendant une annonce : pas affichée", w.zoneGui.Enabled == false and w.Zone.GetState().Shown == false)
		advance(8)
		check(P .. "zone pendant une annonce : ni pendant ni après", log.max == 1 and #log.shows == 1, texts(log))
		-- Emplacement libre : la zone s'affiche.
		w.zone.zone = 2
		w.zone.cb(2, 1)
		advance(0.1)
		check(P .. "zone, emplacement libre : affichée", w.zoneGui.Enabled == true and w.Zone.GetState().Zone == 2)
		advance(5)
		check(P .. "zone : libère l'emplacement à la fin", w.zoneGui.Enabled == false and w.TopSlot.GetState().Held == nil)
	else
		check(P .. "comme avant : la zone s'affiche par-dessus l'annonce", w.zoneGui.Enabled == true and #inSlot(w) == 2, #inSlot(w))
	end
end
if ON then
	-- 3b. Annonce arrivée pendant l'entrée de zone : elle attend la fin de la zone, jamais plus que sa durée (3,95 s).
	CLOCK.t = 0
	local w = newWorld(true)
	local log = watch(w)
	w.zone.zone = 1
	w.zone.cb(1, 0)
	advance(1)
	w.Announce.Push("Ann gave the whole server ×2 LUCK!", "", "", nil, 5)
	advance(0.1)
	check(P .. "annonce pendant la zone : attend (zone seule à l'écran)", #inSlot(w) == 1 and inSlot(w)[1][1] == "Zone" and w.TopSlot.GetState().Held == "Zone")
	-- Nouveau passage d'arche pendant l'attente : refusé (la zone ne repart pas pour une durée complète).
	w.zone.zone = 2
	w.zone.cb(2, 1)
	advance(0.1)
	check(P .. "nouveau passage pendant l'attente : la zone ne repart pas", w.Zone.GetState().Zone == 1)
	advance(8)
	check(P .. "annonce pendant la zone : jamais deux à la fois", log.max == 1, log.max)
	local zoneShow, annShow = log.shows[1], log.shows[2]
	check(P .. "annonce pendant la zone : montrée après la fin de la zone", zoneShow and annShow and zoneShow.kind == "Zone" and annShow.kind == "Announce" and annShow.from >= zoneShow.to - 1e-6, texts(log))
	check(P .. "annonce pendant la zone : attente au plus la durée de la zone (3,95 s)", annShow and annShow.from <= 3.95 + 0.25, annShow and annShow.from)
	check(P .. "annonce pendant la zone : toujours 5,2 s à l'écran", annShow and near(annShow.to - annShow.from, 5.2), annShow and annShow.to and annShow.to - annShow.from)
end

---------------------------------------------------------------- 4. alerte de vol (Cantin 26/12, Features.RobberyAlertFirst)
if ON then
	for _, first in { true, false } do
		CLOCK.t = 0
		local vol = { On = first, Shown = false }
		local w = newWorld(true, vol)
		local log = watch(w)
		local Q = P .. (if first then "alerte de vol : " else "alerte de vol, coupé (comme avant) : ")
		w.Announce.Push("Ann gave the whole server ×2 LUCK!", "", "", nil, 5)
		w.Announce.Push("Bob gave the whole server ×4 LUCK!", "", "", nil, 5)
		w.Admin.Show("Admin says hello", 7)
		advance(2)
		vol.Shown = true -- braqué à 2 s
		advance(0.6)
		if first then
			check(Q .. "l'annonce à l'écran s'en va en 0,5 s au plus", #inSlot(w) == 0, #inSlot(w))
			advance(20)
			check(Q .. "rien ne s'affiche en 20 s d'alerte", #log.shows == 1 and #inSlot(w) == 0, texts(log))
			check(Q .. "les deux autres attendent", table.concat(w.TopSlot.GetState().Waiting, ",") == "Announce,Admin", table.concat(w.TopSlot.GetState().Waiting, ","))
			vol.Shown = false
			advance(20)
			local all = log.shows
			check(Q .. "finie : elles passent, dans l'ordre", #all == 3 and all[2].text == "Bob gave the whole server ×4 LUCK!" and all[3].text == "Admin says hello", texts(log))
			check(Q .. "l'annonce suivante a sa durée entière (5,2 s)", all[2] and all[2].to and near(all[2].to - all[2].from, 5.2), all[2] and all[2].to and all[2].to - all[2].from)
			check(Q .. "file vide à la fin", not w.TopSlot.Busy() and log.max == 1)
		else
			check(Q .. "l'annonce reste", #inSlot(w) == 1 and inSlot(w)[1][2] == "Ann gave the whole server ×2 LUCK!")
			advance(20)
			check(Q .. "les suivantes passent pendant l'alerte", #log.shows == 3, texts(log))
			check(Q .. "sa durée d'avant (5,2 s)", near(log.shows[1].to - log.shows[1].from, 5.2), log.shows[1].to - log.shows[1].from)
		end
	end
end

print(`banc fileannonces {MODE} : {checks} vérification(s), {fails} échec(s)`)
