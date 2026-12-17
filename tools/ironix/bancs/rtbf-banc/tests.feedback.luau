--!nocheck
-- Banc rtbf, partie F : vrai FeedbackService sur un faux Roblox (même modèle que le banc feedback). La clé du jour de
-- Feedback_v1 est partagée par tous les joueurs : allumé, aucune entrée écrite n'y porte d'uid ; coupé, comme avant.
local checks, fails = 0, 0
local function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	elseif VERBOSE then
		print("ok : " .. what)
	end
end

local now = 1796947200 -- 11/12/2026 00:00 UTC
local nodes = {}
local function node(path)
	if nodes[path] then return nodes[path] end
	local n = { __path = path, Name = string.match(path, "([^/]+)$") }
	nodes[path] = n
	setmetatable(n, { __index = function(self, key)
		if key == "Parent" then
			local p = string.match(path, "^(.*)/[^/]+$")
			return if p then node(p) else nil
		end
		return node(path .. "/" .. tostring(key))
	end })
	function n.FindFirstChild(_self, key) return node(path .. "/" .. key) end
	return n
end

local env
local function signal()
	return { Connect = function() return { Disconnect = function() end } end }
end
local Players = { Name = "Players", PlayerRemoving = signal() }
local fakeServices = {
	Players = Players,
	ReplicatedStorage = { Shared = node("shared") },
	RunService = { IsStudio = function() return false end },
	Workspace = { FindFirstChildWhichIsA = function() return nil end },
	CollectionService = { GetTagged = function() return {} end },
	TextChatService = { FindFirstChild = function() return nil end },
	TextService = {
		FilterStringAsync = function(_self, text)
			return { GetNonChatStringForBroadcastAsync = function() return text end }
		end,
	},
	DataStoreService = {
		GetDataStore = function(_self, name)
			env.storeName = name
			return {
				UpdateAsync = function(_s, key, fn)
					env.updateCalls += 1
					local old = env.store[key]
					local copy = old and { Entries = table.clone(old.Entries), Lost = old.Lost, Trimmed = old.Trimmed } or nil
					local value, userIds = fn(copy)
					env.store[key] = value
					env.userIds[key] = userIds
				end,
				GetAsync = function(_s, key) return env.store[key] end,
			}
		end,
	},
}
local fakeGame = { JobId = "job-1", PlaceVersion = 2216 }
function fakeGame:GetService(name) return assert(fakeServices[name], "service " .. name) end
function fakeGame:BindToClose() end
local fakeNet = { Server = {
	SendFeedback = { Connect = function() end },
	FeedbackResult = { Fire = function() end },
	Notify = { Fire = function() end },
} }
local fakeOs = setmetatable({ time = function() return now end }, { __index = os })
local fakeTask = { delay = function() end, wait = function() return 0.2 end }

local overrides = {}
local cache = {}
local function load(path)
	if cache[path] == nil then
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		local fn = assert(loadstring(src, "=" .. path))
		local e = setmetatable({
			script = node(path), game = fakeGame, require = nil, os = fakeOs, task = fakeTask,
			warn = function() end, print = function() end,
		}, { __index = getfenv(0) })
		e.require = function(n) return overrides[n.__path] or load(n.__path) end
		setfenv(fn, e)
		cache[path] = fn()
	end
	return cache[path]
end
overrides["shared/Config/Items"] = { ById = { ITM_A = { Zone = 4 } } }
overrides["shared/Config/Zones"] = { {}, {}, {}, {}, {}, {} }
overrides["shared/LiveFeatures"] = { On = function(name)
	if name == "FeedbackBox" then return true end
	if name == "RtbfKeysFix" then return env.rtbf end
	return false
end }
overrides["shared/Net/Net"] = fakeNet
overrides["server/Services/DataService"] = { Get = function(p) return env.profiles[p] end }
overrides["server/Services/AdminService"] = { IsAdmin = function() return true end }

local function fresh(rtbf)
	env = { rtbf = rtbf, store = {}, userIds = {}, updateCalls = 0, profiles = {} }
	cache["server/Services/FeedbackService"] = nil
	local service = load("server/Services/FeedbackService")
	service.Init()
	return service
end
local function player(uid)
	local p = { Name = "P" .. uid, UserId = uid, Parent = Players }
	env.profiles[p] = { Items = { { Id = "ITM_A" } } }
	return p
end

-- Interrupteur dans Features : allumé en PROD et en DEV (alignement du 17/12 tard ; avant, PROD false : .avant-alignement).
do
	local features = SOURCES["shared/Config/Features.luau"]
	check(string.find(features, "\n\tRtbfKeysFix = true,", 1, true) ~= nil, "Features.RtbfKeysFix : PROD true")
	check(string.find(features, "\n\tRtbfKeysFixDev = true,", 1, true) ~= nil, "Features.RtbfKeysFixDev : DEV true")
end

-- Deux joueurs le même jour, puis un troisième le lendemain.
local function scenario(service)
	check(service.Submit(player(501), "First player says the guard is too fast") == "Sent", "joueur 501 : Sent")
	check(service.Submit(player(502), "Second player found a bug in zone four") == "Sent", "joueur 502 : Sent")
	now += 86400
	check(service.Submit(player(503), "Third player, next day, loves the shop") == "Sent", "joueur 503 : Sent")
	now -= 86400
	service.FlushLog()
end

-- 1. Allumé ------------------------------------------------------------------------------------------------------------------
do
	local service = fresh(true)
	service.Submit(player(500), "Message kept in memory before flush")
	local inMemory = service.Latest(1)[1]
	check(inMemory ~= nil and inMemory.uid == 500, "allumé : la file en mémoire garde l'uid (« /feedback » de ce serveur)")
	service.FlushLog()
	scenario(service)
	check(env.storeName == "Feedback_v1" and env.updateCalls == 3, "allumé : Feedback_v1, une écriture par jour et par vidage (3)")
	local day1, day2 = env.store["2026-12-11"], env.store["2026-12-12"]
	check(day1 ~= nil and #day1.Entries == 3 and day2 ~= nil and #day2.Entries == 1, "allumé : 3 messages le 11, 1 le 12")
	local withUid = 0
	for _, value in env.store do
		for _, e in value.Entries do
			if e.uid ~= nil then withUid += 1 end
			for _, field in { "text", "job", "kind" } do
				if type(e[field]) == "string" and string.find(e[field], "50%d") then withUid += 1 end
			end
		end
	end
	check(withUid == 0, "allumé : aucune entrée écrite ne porte d'UserId (" .. withUid .. ")")
	local e = day1 and day1.Entries[2]
	check(e ~= nil and e.text == "First player says the guard is too fast" and e.zone == 4 and e.v == 2216 and e.job == "job-1" and e.t == now,
		"allumé : texte, zone, version, job et date gardés (MAIL lit toujours)")
	check(env.userIds["2026-12-11"] == nil, "allumé : aucun UserIds posé sur la clé partagée")
	local latest = service.Latest(10)
	check(#latest == 3 and latest[1].text == "Second player found a bug in zone four", "allumé : Latest relit la clé du jour (3 messages)")
	local printed = {}
	cache["server/Services/FeedbackService"] = nil
	local quiet = load("server/Services/FeedbackService")
	getfenv(quiet.Handle).print = function(m) table.insert(printed, m) end
	quiet.Handle({ Name = "Admin", UserId = 1 }, "/feedback 1")
	check(printed[2] ~= nil and string.find(printed[2], "uid=anonymous", 1, true) ~= nil, "allumé : « /feedback » écrit uid=anonymous pour une entrée sans uid (" .. tostring(printed[2]) .. ")")
end

-- 2. Coupé : comme avant -----------------------------------------------------------------------------------------------------
do
	local service = fresh(false)
	scenario(service)
	local day1 = env.store["2026-12-11"]
	check(day1 ~= nil and #day1.Entries == 2 and day1.Entries[1].uid == 501 and day1.Entries[2].uid == 502, "coupé : uid écrit, comme avant")
end

print(string.format("banc rtbf F : %d vérification(s), %d échec(s)", checks, fails))
