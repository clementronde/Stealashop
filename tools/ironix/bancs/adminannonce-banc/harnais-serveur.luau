-- Harnais serveur du banc adminannonce (Cantin 17/12) : copie du faux Roblox du banc adminannounce (11/12), avec un faux Net
-- qui note aussi AdminAnnouncementClear, AdminResult et le gestionnaire du remote AdminAnnounceClear, et les interrupteurs
-- AdminAnnounceNoCooldown / AdminAnnounceClear (opts.on). SOURCES, VERBOSE et MODE posés par run.sh. Plusieurs faux serveurs (chacun son Workspace, ses Players, ses modules chargés) partagent un faux
-- MessagingService (BUS, livraison immédiate, à soi aussi, données copiées comme en JSON), un faux TextService (FILTER),
-- une horloge (CLOCK : heure du serveur et os.clock). Le contrôleur client est chargé à part (TopOrder).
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

local function deepcopy(value)
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for k, v in value do
		copy[k] = deepcopy(v)
	end
	return copy
end

-- Faux Roblox minimal : nœuds nommés, enfants lus par index.
local Node = {}
Node.__index = function(t, k)
	local m = rawget(Node, k)
	if m ~= nil then
		return m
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
	local n = setmetatable({ ClassName = class, Name = name, Parent = parent, kids = {}, attrs = {} }, Node)
	if parent then
		table.insert(parent.kids, n)
	end
	return n
end
function Node:FindFirstChild(name)
	for _, k in self.kids do
		if k.Name == name then
			return k
		end
	end
	return nil
end
function Node:GetChildren()
	return table.clone(self.kids)
end
function Node:IsA(class)
	return self.ClassName == class
end
function Node:GetAttribute(a)
	return self.attrs[a]
end
function Node:SetAttribute(a, v)
	self.attrs[a] = v
end

local CLOCK = { t = 2000000, c = 100 }
local BUS = { subs = {}, published = {}, fail = false }
local FILTER = { calls = {}, fail = false, replace = nil }
local guidCount = 0
local FakeEnum = { TextFilterContext = { PublicChat = "PublicChat", PrivateChat = "PrivateChat" } }
local fakeOs = setmetatable({ clock = function()
	return CLOCK.c
end }, { __index = os })

-- Mini ordonnanceur (task.spawn / task.wait) sur CLOCK.t : runTasks(dt) avance l'heure et reprend les attentes échues.
local WAITING = {}
local TASKLIB = {
	spawn = function(fn, ...)
		local co = coroutine.create(fn)
		local ok, err = coroutine.resume(co, ...)
		if not ok then
			error(err)
		end
		return co
	end,
	wait = function(seconds)
		table.insert(WAITING, { co = coroutine.running(), at = CLOCK.t + seconds })
		return coroutine.yield()
	end,
}
local function runTasks(dt)
	CLOCK.t += dt
	for _, entry in table.clone(WAITING) do
		if entry.at <= CLOCK.t then
			table.remove(WAITING, table.find(WAITING, entry))
			local ok, err = coroutine.resume(entry.co)
			if not ok then
				error(err)
			end
		end
	end
end

local function messagingFor(server)
	local service = {}
	function service:PublishAsync(topic, data)
		if BUS.fail then
			error("publication refusée (faux)")
		end
		table.insert(BUS.published, { topic = topic, data = deepcopy(data), from = server.name })
		for _, sub in table.clone(BUS.subs) do
			if sub.topic == topic then
				sub.fn({ Data = deepcopy(data), Sent = CLOCK.t })
			end
		end
	end
	function service:SubscribeAsync(topic, fn)
		if BUS.subFail then
			error("abonnement refusé (faux)")
		end
		table.insert(BUS.subs, { topic = topic, fn = fn, server = server })
		return { Disconnect = function() end }
	end
	return service
end

local textService = {}
function textService:FilterStringAsync(text, userId, context)
	table.insert(FILTER.calls, { text = text, userId = userId, context = context })
	if FILTER.fail then
		error("filtre indisponible (faux)")
	end
	local result = {}
	function result:GetNonChatStringForBroadcastAsync()
		FILTER.calls[#FILTER.calls].broadcast = true
		if FILTER.replace then
			return (string.gsub(text, FILTER.replace, function(word)
				return string.rep("#", #word)
			end))
		end
		return text
	end
	return result
end

local IRONIX, CLEMENT, STRANGER = 296770611, 5011925897, 4242
local PATHS = {
	AdminAbuse = "src/shared/Config/AdminAbuse.luau",
	AdminAnnounce = "src/shared/Config/AdminAnnounce.luau",
	DeepFreeze = "src/shared/Config/DeepFreeze.luau",
	AdminAbuseService = "src/server/Services/AdminAbuseService.luau",
	AdminAnnounceService = "src/server/Services/AdminAnnounceService.luau",
}

local function newServer(name, opts)
	opts = opts or {}
	local server = { name = name, logs = {}, fired = {}, clears = {}, results = {}, handlers = {} }
	local Workspace = node("Workspace", "Workspace")
	function Workspace:GetServerTimeNow()
		return CLOCK.t
	end
	local Players = node("Players", "Players")
	function Players:GetPlayers()
		return table.clone(self.kids)
	end
	local RS = node("Folder", "ReplicatedStorage")
	local SharedF = node("Folder", "Shared", RS)
	local ConfigF = node("Folder", "Config", SharedF)
	for _, n in { "Admin", "AdminAbuse", "AdminAnnounce", "Features", "DeepFreeze", "ProductIds" } do
		node("ModuleScript", n, ConfigF)
	end
	local NetF = node("Folder", "Net", SharedF)
	node("ModuleScript", "Net", NetF)
	local ServicesF = node("Folder", "Services")
	for _, n in { "AdminAbuseService", "AdminAnnounceService" } do
		node("ModuleScript", n, ServicesF)
	end
	server.features = { AdminAnnounce = opts.prod == true, AdminAnnounceDev = true, AdminAbuseDev = true, AnnounceResubscribeDev = opts.resub == true,
		AdminAnnounceNoCooldown = false, AdminAnnounceNoCooldownDev = opts.on == true, AdminAnnounceClear = false, AdminAnnounceClearDev = opts.on == true }
	local fakes = {
		Admin = { UserIds = { IRONIX, CLEMENT }, StudioEveryone = true, PanelV5 = { Messages = { ScopeHere = "THIS SERVER" } } },
		Features = server.features,
		ProductIds = { IsDev = opts.dev ~= false },
		Net = { Server = {
			AdminAnnouncement = { FireAll = function(_self, text, seconds, by)
				table.insert(server.fired, { text = text, seconds = seconds, by = by })
			end },
			AdminAnnouncementClear = { FireAll = function(_self, by)
				table.insert(server.clears, by)
			end },
			AdminResult = { Fire = function(_self, player, commandId, ok, msg)
				table.insert(server.results, { player = player, id = commandId, ok = ok, msg = msg })
			end },
			AdminAnnounceClear = { Connect = function(_self, fn)
				table.insert(server.handlers, fn)
			end },
		} },
	}
	local services = {
		Workspace = Workspace,
		Players = Players,
		ReplicatedStorage = RS,
		RunService = { IsStudio = function()
			return opts.studio == true
		end },
		HttpService = { GenerateGUID = function()
			guidCount += 1
			return "guid-" .. guidCount
		end },
		MessagingService = messagingFor(server),
		TextService = textService,
	}
	local game = { JobId = "job-" .. name }
	function game:GetService(n)
		local s = services[n]
		if s == nil then
			error("service inconnu " .. tostring(n))
		end
		return s
	end
	local cache = {}
	local function req(m)
		if cache[m] ~= nil then
			return cache[m]
		end
		local value
		if fakes[m.Name] ~= nil then
			value = fakes[m.Name]
		elseif PATHS[m.Name] then
			local env = setmetatable({
				game = game,
				script = m,
				require = req,
				Enum = FakeEnum,
				os = fakeOs,
				task = TASKLIB,
				print = function(...)
					local text = table.concat({ ... }, " ")
					table.insert(server.logs, text)
					if VERBOSE then
						print(name .. " | " .. text)
					end
				end,
				warn = function(...)
					table.insert(server.logs, "warn " .. tostring((...)))
				end,
			}, { __index = _G })
			local fn = assert(loadstring(assert(SOURCES[PATHS[m.Name]], PATHS[m.Name]), "=" .. m.Name))
			setfenv(fn, env)
			value = fn()
		else
			error("module inconnu " .. tostring(m.Name))
		end
		cache[m] = value
		return value
	end
	server.cfg = req(ConfigF.AdminAnnounce)
	server.svc = req(ServicesF.AdminAnnounceService)
	function server.player(userId, playerName)
		local p = node("Player", playerName, Players)
		p.UserId = userId
		return p
	end
	return server
end

local function message(cfg, over)
	local m = {
		V = cfg.Version,
		Kind = "Announce",
		Nonce = "n-" .. tostring(CLOCK.t),
		Text = "Double cash in 5 minutes!",
		Seconds = 8,
		SentAt = CLOCK.t,
		By = IRONIX,
		ByName = "IRONIX01",
		Job = "job-X",
	}
	for k, v in over or {} do
		m[k] = v
	end
	return m
end

local function topic(cfg)
	local list = {}
	for _, p in BUS.published do
		if p.topic == cfg.Topic then
			table.insert(list, p)
		end
	end
	return list
end

