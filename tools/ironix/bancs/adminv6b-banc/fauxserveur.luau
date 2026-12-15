-- Banc adminv6b (L-856 : POLLS, titres de la semaine, GIVE TITLE pour toujours) : faux Roblox serveur, copie de celui du banc
-- adminv6 avec en plus TextService (FILTER : "ok", "error"), DataStore à clés (DATASTORE.keys, UpdateAsync, budget BUDGET),
-- MemoryStore GetAsync / UpdateAsync, Shared/Format, Config/Titles, Config/WeeklyLeaderboard et Balance bouché.
-- D'origine : banc adminv6 : faux Roblox serveur (plusieurs serveurs possibles). SOURCES et VERBOSE posés par run.sh. Chaque serveur a son
-- arbre, ses joueurs et ses modules chargés ; tous partagent une horloge (CLOCK : os.clock, TIME : os.time), un faux
-- MessagingService (BUS : livraison immédiate à chaque abonné, à soi aussi, données copiées), un faux MemoryStore (MEMORY :
-- clé → valeur et fin) et un faux DataStore (DATASTORE.days : clé de jour → valeur ; DATASTORE.calls). Les vrais modules
-- (src) sont chargés par loadstring ; les autres sont bouchés par le test (champ _value du nœud).
local checks, fails = 0, 0
function check(label, cond, detail)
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
function results(name)
	print(`banc adminv6b {name} : {checks} vérification(s), {fails} échec(s)`)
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

CLOCK = 1000
TIME = 1765700000 -- 14/12/2025 vers 8 h UTC
BUS = {}
MEMORY = {}
MEMORY_CALLS = 0
DATASTORE = { days = {}, keys = {}, calls = 0, writes = 0, fail = false }
BUDGET = 100
FILTER = "ok"
FILTER_CALLS = 0
WARNS = {}
TIMERS = {}

function advance(seconds)
	local target = CLOCK + seconds
	while true do
		local nextIndex, nextAt = nil, math.huge
		for i, timer in TIMERS do
			if timer.at < nextAt then
				nextIndex, nextAt = i, timer.at
			end
		end
		if nextIndex == nil or nextAt > target then
			break
		end
		local timer = table.remove(TIMERS, nextIndex)
		TIME += nextAt - CLOCK
		CLOCK = nextAt
		timer.fn()
	end
	TIME += target - CLOCK
	CLOCK = target
end

local Node = {}
Node.__index = function(t, k)
	local m = rawget(Node, k)
	if m ~= nil then
		return m
	end
	for _, c in rawget(t, "kids") do
		if c.Name == k then
			return c
		end
	end
	return nil
end
function node(class, name, parent)
	local n = setmetatable({ ClassName = class, Name = name, kids = {}, attrs = {} }, Node)
	if parent then
		rawset(n, "Parent", parent)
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
function Node:IsA(class)
	return self.ClassName == class or (class == "ModuleScript" and self.ClassName == "ModuleScript")
end
function Node:GetAttribute(a)
	return self.attrs[a]
end
function Node:SetAttribute(a, v)
	self.attrs[a] = v
end
function Node:GetChildren()
	return table.clone(self.kids)
end

local function signal()
	local s = { fired = {}, handlers = {} }
	function s:Fire(...)
		table.insert(self.fired, table.pack(...))
	end
	function s:Connect(fn)
		table.insert(self.handlers, fn)
		return { Disconnect = function() end }
	end
	return s
end

-- Un serveur. env : { studio, jobId, features (table), isDev, modules = { [nom de Services] = valeur bouchée } }.
function newServer(env)
	local srv = { players = {}, env = env }
	local RS = node("Folder", "ReplicatedStorage")
	local SharedF = node("Folder", "Shared", RS)
	local ConfigF = node("Folder", "Config", SharedF)
	local NetF = node("Folder", "Net", SharedF)
	local services = node("Folder", "Services")
	srv.services = services
	for _, name in { "Admin", "DeepFreeze", "AdminAbuse", "LiveFeatures", "Feedback", "Titles", "WeeklyLeaderboard" } do
		node("ModuleScript", name, ConfigF)._key = `src/shared/Config/{name}.luau`
	end
	node("ModuleScript", "Balance", ConfigF)._value = { Profiles = { StoreName = "Profiles_PROD" } }
	node("ModuleScript", "Format", SharedF)._key = "src/shared/Format.luau"
	node("ModuleScript", "Features", ConfigF)._value = env.features
	node("ModuleScript", "ProductIds", ConfigF)._value = { IsDev = env.isDev == true }
	-- Shared/LiveFeatures bouché : surcharges d'admin notées (règle d'admin = UserIds de Config/Admin en littéraux), valeur et source.
	local live = { overrides = {}, calls = {} }
	function live.SetAdmin(who, name, value)
		table.insert(live.calls, { who = who, name = name, value = value })
		if not (env.studio or who.UserId == 296770611 or who.UserId == 5011925897) then
			return false, "Not allowed."
		end
		live.overrides[name] = value
		return true, "ok"
	end
	function live.Get(name)
		if live.overrides[name] ~= nil then
			return live.overrides[name]
		end
		return env.features[name]
	end
	function live.On(name)
		return env.features[name] == true or (env.features[name .. "Dev"] == true and env.isDev == true)
	end
	function live.Source(name)
		return if live.overrides[name] ~= nil then "Admin" else "File"
	end
	srv.live = live
	node("ModuleScript", "LiveFeatures", SharedF)._value = live
	local net = { Server = { AdminResult = signal(), AdminPanelData = signal(), AdminPanel = signal(), Notify = signal(),
		AdminPoll = signal(), PollVote = signal(), PollState = signal(), EquipTitle = signal() } }
	function net.Server.PollState:FireAll(...)
		table.insert(self.fired, table.pack("all", ...))
	end
	srv.net = net
	node("ModuleScript", "Net", NetF)._value = net
	for name, value in env.modules or {} do
		node("ModuleScript", name, services)._value = value
	end
	for _, name in { "AdminPanelService", "AdminSwitchesService", "AdminAbuseService", "AdminPollService", "AdminTitlesService", "PlayerTitleService" } do
		if services:FindFirstChild(name) == nil then
			node("ModuleScript", name, services)._key = `src/server/Services/{name}.luau`
		end
	end
	local Players = { LocalPlayer = nil }
	Players.PlayerAdded = signal()
	Players.PlayerRemoving = signal()
	function Players:GetPlayers()
		return table.clone(srv.players)
	end
	function Players:GetPlayerByUserId(id)
		for _, p in srv.players do
			if p.UserId == id then
				return p
			end
		end
		return nil
	end
	srv.Players = Players
	local subs = {}
	srv.subs = subs
	local game = { JobId = env.jobId or "job-1", CreatorType = "User", CreatorId = 1 }
	local Workspace = node("Workspace", "Workspace")
	function Workspace:GetServerTimeNow()
		return TIME
	end
	srv.Workspace = Workspace
	local gameServices = {
		Players = Players,
		Workspace = Workspace,
		ReplicatedStorage = RS,
		RunService = { IsStudio = function() return env.studio == true end },
		HttpService = {
			JSONEncode = function(_, value)
				local key = `json#{#PAYLOADS + 1}`
				table.insert(PAYLOADS, deepcopy(value))
				PAYLOAD_BY[key] = PAYLOADS[#PAYLOADS]
				return key
			end,
			GenerateGUID = function()
				NONCE = (NONCE or 0) + 1
				return `guid-{NONCE}`
			end,
		},
		TextService = {
			FilterStringAsync = function(_, text, userId, _context)
				FILTER_CALLS += 1
				if FILTER == "error" then
					error("filtre en panne")
				end
				return {
					GetNonChatStringForBroadcastAsync = function()
						return (string.gsub(text, "badword", "#######"))
					end,
				}
			end,
		},
		DataStoreService = {
			GetRequestBudgetForRequestType = function(_, _kind)
				return BUDGET
			end,
			GetDataStore = function(_, name)
				return {
					GetAsync = function(_, key)
						DATASTORE.calls += 1
						if DATASTORE.fail then
							error("datastore en panne")
						end
						local found = DATASTORE.days[name .. "/" .. key]
						if found == nil then
							found = DATASTORE.keys[name .. "/" .. key]
						end
						return deepcopy(found)
					end,
					UpdateAsync = function(_, key, fn)
						DATASTORE.calls += 1
						if DATASTORE.fail then
							error("datastore en panne")
						end
						local value = fn(deepcopy(DATASTORE.keys[name .. "/" .. key]))
						if value ~= nil then
							DATASTORE.writes += 1
							DATASTORE.keys[name .. "/" .. key] = deepcopy(value)
						end
						return deepcopy(value)
					end,
				}
			end,
		},
		MessagingService = {
			PublishAsync = function(_, topic, data)
				if BUS_DOWN then
					error("messaging en panne")
				end
				for _, entry in BUS do
					if entry.topic == topic then
						entry.fn({ Data = deepcopy(data) })
					end
				end
			end,
			SubscribeAsync = function(_, topic, fn)
				table.insert(BUS, { topic = topic, fn = fn, srv = srv })
				return { Disconnect = function() end }
			end,
		},
		MemoryStoreService = {
			GetSortedMap = function(_, mapName)
				MEMORY[mapName] = MEMORY[mapName] or {}
				local map = MEMORY[mapName]
				return {
					SetAsync = function(_, key, value, seconds)
						MEMORY_CALLS += 1
						map[key] = { value = deepcopy(value), ends = TIME + seconds }
					end,
					RemoveAsync = function(_, key)
						MEMORY_CALLS += 1
						map[key] = nil
					end,
					GetAsync = function(_, key)
						MEMORY_CALLS += 1
						local item = map[key]
						return if item ~= nil and item.ends > TIME then deepcopy(item.value) else nil
					end,
					UpdateAsync = function(_, key, fn, seconds)
						MEMORY_CALLS += 1
						if MEMORY_DOWN then
							error("memorystore en panne")
						end
						local item = map[key]
						local old = if item ~= nil and item.ends > TIME then deepcopy(item.value) else nil
						local value = fn(old)
						if value == nil then
							return nil
						end
						map[key] = { value = deepcopy(value), ends = TIME + seconds }
						return deepcopy(value)
					end,
					GetRangeAsync = function(_, _direction, count)
						MEMORY_CALLS += 1
						local keys = {}
						for key, item in map do
							if item.ends > TIME then
								table.insert(keys, key)
							end
						end
						table.sort(keys)
						local out = {}
						for i, key in keys do
							if i > count then
								break
							end
							table.insert(out, { key = key, value = deepcopy(map[key].value) })
						end
						return out
					end,
				}
			end,
		},
	}
	function game:GetService(name)
		return assert(gameServices[name], name)
	end
	srv.game = game
	local fakeOs = { clock = function() return CLOCK end, time = function() return TIME end, date = os.date }
	local fakeTask = {
		spawn = function(fn, ...)
			local co = coroutine.create(fn)
			local ok, err = coroutine.resume(co, ...)
			if not ok then
				error(err)
			end
		end,
		defer = function(fn, ...)
			fn(...)
		end,
		delay = function(seconds, fn, ...)
			local args = table.pack(...)
			table.insert(TIMERS, { at = CLOCK + seconds, fn = function() fn(table.unpack(args, 1, args.n)) end })
		end,
		wait = function() end,
	}
	local cache = {}
	local function req(m)
		if cache[m] ~= nil then
			return cache[m]
		end
		local value = rawget(m, "_value")
		if value == nil then
			local key = assert(rawget(m, "_key"), "module sans source : " .. tostring(m.Name))
			local fn = assert(loadstring(assert(SOURCES[key], key), "=" .. m.Name))
			setfenv(fn, setmetatable({
				game = game,
				script = m,
				require = req,
				os = fakeOs,
				task = fakeTask,
				warn = function(msg) table.insert(WARNS, tostring(msg)) end,
				print = function() end,
				Enum = {
					SortDirection = { Ascending = "Ascending" },
					DataStoreRequestType = { GetAsync = "GetAsync", UpdateAsync = "UpdateAsync", SetIncrementSortedAsync = "Set" },
					TextFilterContext = { PublicChat = "PublicChat" },
					CreatorType = { Group = "Group", User = "User" },
				},
				utf8 = utf8,
			}, { __index = getfenv(1) }))
			value = fn()
		end
		cache[m] = value
		return value
	end
	srv.require = req
	function srv.load(name)
		local m = services:FindFirstChild(name) or node("ModuleScript", name, services)
		if rawget(m, "_value") == nil then
			m._key = `src/server/Services/{name}.luau`
		end
		return req(m)
	end
	function srv.config(name)
		return req(ConfigF:FindFirstChild(name))
	end
	function srv.newPlayer(name, userId)
		local p = node("Player", name)
		p.UserId = userId
		rawset(p, "Parent", Players)
		table.insert(srv.players, p)
		return p
	end
	return srv
end
PAYLOADS = {}
PAYLOAD_BY = {}
