--!nocheck
-- Banc l858 : catégorie bug ou idée de la boîte aux lettres (Features.FeedbackKind) ; faux Roblox copié du banc feedback.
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

------------------------------------------------------------------------------
-- Faux Roblox
------------------------------------------------------------------------------

-- Horloge et journaux.
local now = 1796947200 -- 11/12/2026 00:00 UTC
local warns, prints = 0, {}

local function signal()
	local s = { handlers = {} }
	function s:Connect(fn) table.insert(self.handlers, fn) return { Disconnect = function() end } end
	function s:Fire(...) for _, h in self.handlers do h(...) end end
	return s
end

-- Nœuds script/ReplicatedStorage : path « shared/Config/Feedback » → module.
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

-- Faux services.
local env -- état du scénario en cours
local function newEnv()
	env = {
		studio = false,
		flag = true,
		kindFlag = true,
		filterCalls = 0,
		filterFails = false,
		filterYield = false,
		store = {}, -- clé de jour -> valeur
		updateCalls = 0,
		updateFails = false,
		datastoreCalls = 0,
		profiles = {}, -- Player -> données
		admins = {},
		notifies = {},
		results = {},
		sendHandlers = {},
		bindToClose = {},
	}
end

local Players = { Name = "Players" }
Players.PlayerRemoving = signal()
function Players:GetPlayerByUserId(id)
	for p in env.profiles do if p.UserId == id then return p end end
	return nil
end

local function fakeRoot(name)
	return setmetatable({ Name = name }, { __index = function(self, k) return node(name .. "/" .. k) end })
end

local fakeServices = {
	Players = Players,
	ReplicatedStorage = { Shared = node("shared") },
	RunService = { IsStudio = function() return env.studio end },
	Workspace = { FindFirstChildWhichIsA = function() return nil end },
	CollectionService = { GetTagged = function() return {} end },
	TextChatService = { FindFirstChild = function() return nil end },
	TextService = {
		FilterStringAsync = function(_self, text, uid)
			env.filterCalls += 1
			if env.filterFails then error("filtre indisponible") end
			if env.filterYield then coroutine.yield("filtre") end
			return { GetNonChatStringForBroadcastAsync = function() return (string.gsub(text, "badword", "########")) end }
		end,
	},
	DataStoreService = {
		GetDataStore = function(_self, name)
			env.datastoreCalls += 1
			env.storeName = name
			return {
				UpdateAsync = function(_s, key, fn)
					env.updateCalls += 1
					if env.updateFails then error("écriture refusée") end
					local old = env.store[key]
					-- la vraie DataStore donne une copie
					local copy = old and { Entries = table.clone(old.Entries), Lost = old.Lost, Trimmed = old.Trimmed } or nil
					env.store[key] = fn(copy)
				end,
				GetAsync = function(_s, key) return env.store[key] end,
			}
		end,
	},
}

local fakeGame = { JobId = "job-1", PlaceVersion = 2216 }
function fakeGame:GetService(name) return assert(fakeServices[name], "service " .. name) end
function fakeGame:BindToClose(fn) table.insert(env.bindToClose, fn) end

local fakeNet = { Server = {}, Client = {} }
fakeNet.Server.SendFeedback = { Connect = function(_s, fn) table.insert(env.sendHandlers, fn) end }
fakeNet.Server.FeedbackResult = { Fire = function(_s, player, status, message) table.insert(env.results, { player, status, message }) end }
fakeNet.Server.Notify = { Fire = function(_s, player, message, kind) table.insert(env.notifies, { player, message, kind }) end }

local fakeOs = setmetatable({ time = function() return now end }, { __index = os })
local fakeTask = {
	delay = function() end,
	wait = function() return 0.2 end,
}

------------------------------------------------------------------------------
-- Chargement des vrais modules
------------------------------------------------------------------------------

local overrides = {}
local cache = {}
local function load(path)
	if cache[path] == nil then
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		local fn = assert(loadstring(src, "=" .. path))
		local e = setmetatable({
			script = node(path), game = fakeGame, require = nil, os = fakeOs, task = fakeTask,
			warn = function() warns += 1 end, print = function(m) table.insert(prints, m) end,
		}, { __index = getfenv(0) })
		e.require = function(n) return overrides[n.__path] or load(n.__path) end
		setfenv(fn, e)
		cache[path] = fn()
	end
	return cache[path]
end

overrides["shared/Config/Items"] = { ById = { ITM_A = { Zone = 4 }, ITM_B = { Zone = 2 } } }
overrides["shared/Config/Zones"] = { {}, {}, {}, {}, {}, {} }
overrides["shared/LiveFeatures"] = { On = function(name) if name == "FeedbackKind" then return env.kindFlag end return name == "FeedbackBox" and env.flag end }
overrides["shared/Net/Net"] = fakeNet
overrides["server/Services/DataService"] = { Get = function(p) return env.profiles[p] end }
overrides["server/Services/AdminService"] = { IsAdmin = function(p) return env.admins[p] == true end }

local Feedback = load("shared/Config/Feedback")
local uidSeed = 100
local function player(zoneItem)
	uidSeed += 1
	local p = { Name = "P" .. uidSeed, UserId = uidSeed, Parent = Players }
	env.profiles[p] = { Items = zoneItem and { { Id = zoneItem } } or {} }
	return p
end

-- Service neuf (module rechargé) sur un faux monde neuf.
local function fresh(opts)
	newEnv()
	cache["server/Services/FeedbackService"] = nil
	cache["shared/Config/Feedback"] = nil
	if opts then for k, v in opts do env[k] = v end end
	local service = load("server/Services/FeedbackService")
	service.Init()
	return service
end

local GOOD = "The shop is great but the guard is too fast!"

------------------------------------------------------------------------------
-- L-858 : catégorie
------------------------------------------------------------------------------
-- Config : préfixes exacts, Wrap / Unwrap.
check(Feedback.Kinds.bug == "[BUG] " and Feedback.Kinds.idea == "[IDEA] ", "préfixes littéraux [BUG] et [IDEA]")
check(Feedback.Wrap("bug", "abc") == "[BUG] abc" and Feedback.Wrap("idea", "abc") == "[IDEA] abc", "Wrap")
do
	local k, t = Feedback.Unwrap("[IDEA] hello there")
	check(k == "idea" and t == "hello there", "Unwrap idea")
	k, t = Feedback.Unwrap("[BUG] [IDEA] x")
	check(k == "bug" and t == "[IDEA] x", "Unwrap : seul le premier préfixe compte")
	for _, forged in { "hello there friend", "[ADMIN] hello there", "[bug] hello there", " [BUG] hello there", "[BUG]hello there", "[BUG]", "[IDEA", "" } do
		check(select(1, Feedback.Unwrap(forged)) == nil, "Unwrap refuse : " .. forged)
	end
	check(Feedback.WireMaxBytes == 1200 and Feedback.PrefixMaxBytes == #"[IDEA] " + 0, "limite Net 1200 octets, plus long préfixe 7")
end
-- Net : le plus long message préfixé passe encore (client borné à 1200 - 7 octets).
do
	local Validate = load("shared/Net/Validate")
	local Definitions = load("shared/Net/Definitions")
	local send
	for _, d in Definitions.List do if d.Name == "SendFeedback" then send = d end end
	check(Validate.check(send.Args, Feedback.Wrap("idea", string.rep("a", 1200 - 7))) == nil, "préfixe [IDEA] + 1193 octets : accepté par Net")
end
-- Features : X = false, XDev = true.
do
	local features = SOURCES["shared/Config/Features.luau"]
	check(string.find(features, "\n\tFeedbackKind = true,", 1, true) ~= nil, "Features.FeedbackKind : PROD true (alignement du 17/12 tard)")
	check(string.find(features, "\n\tFeedbackKindDev = true,", 1, true) ~= nil, "Features.FeedbackKindDev : DEV true")
end
-- Entrées rangées avec leur catégorie, puis écrites dans le DataStore.
do
	now = 1796947200
	local service = fresh()
	local a, b = player("ITM_A"), player()
	check(service.Submit(a, "[BUG] The guard walks through the wall!") == "Sent", "bug : Sent")
	check(service.Submit(b, "[IDEA] Add a bigger mailbox please") == "Sent", "idea : Sent")
	local latest = service.Latest(5)
	check(latest[2].kind == "bug" and latest[2].text == "The guard walks through the wall!", "entrée bug : kind bug, texte sans préfixe")
	check(latest[1].kind == "idea" and latest[1].text == "Add a bigger mailbox please", "entrée idea : kind idea, texte sans préfixe")
	check(latest[2].uid == a.UserId and latest[2].zone == 4, "les autres champs sont gardés")
	service.FlushLog()
	local stored = env.store["2026-12-11"].Entries
	check(#stored == 2 and stored[1].kind == "bug" and stored[2].kind == "idea", "DataStore : kind bug puis idea")
	check(env.profiles[a].Feedback.Count == 1, "compté dans la limite du jour")
	-- le préfixe compte dans la longueur : texte de 300 caractères après préfixe accepté, 301 refusé
	local c = player()
	check(service.Submit(c, "[BUG] " .. string.rep("x", 300)) == "Sent", "300 caractères après le préfixe : Sent")
	now += 30
	check(service.Submit(c, "[BUG] " .. string.rep("x", 301)) == "TooLong", "301 caractères après le préfixe : TooLong")
	check(service.Submit(c, "[BUG] short") == "TooShort", "texte court après préfixe : TooShort")
	check(service.Submit(c, "[IDEA]    ") == "Empty", "préfixe seul : Empty")
	-- commande /feedback
	local admin = player()
	env.admins[admin] = true
	prints = {}
	service.Handle(admin, "/feedback 3")
	check(string.find(prints[2], "[bug]", 1, true) ~= nil or string.find(prints[3], "[bug]", 1, true) ~= nil or string.find(prints[4], "[bug]", 1, true) ~= nil, "/feedback montre la catégorie")
end
-- Préfixes forgés ou inconnus : refus, rien filtré, rien gardé, rien compté.
do
	now = 1796947200
	local service = fresh()
	local p = player()
	for _, forged in { "The shop is great but the guard is fast", "[ADMIN] The shop is great", "[bug] The shop is great", " [BUG] The shop is great", "[BUG]The shop is great", "[IDEA The shop is great", "[BUG ] The shop is great" } do
		check(service.Submit(p, forged) == "BadKind", "forgé refusé : " .. forged)
	end
	check(env.filterCalls == 0 and service.QueueSize() == 0 and env.profiles[p].Feedback == nil, "refus : aucun filtre, aucune file, aucun compte")
	env.sendHandlers[1](p, "[ROOT] The shop is great")
	check(env.results[#env.results][2] == "BadKind" and env.results[#env.results][3] == Feedback.Messages.BadKind and env.notifies[#env.notifies][3] == "Warning", "remote : BadKind avec message")
	check(service.Submit(p, "[BUG] The shop is great") == "Sent", "puis un vrai préfixe passe tout de suite")
end
-- Limites inchangées avec la catégorie : délai, jour, filtre.
do
	now = 1796947200
	local service = fresh()
	local p = player()
	check(service.Submit(p, "[BUG] first message is fine") == "Sent", "1er : Sent")
	now += 24
	check(service.Submit(p, "[BUG] second message too soon") == "Cooldown", "24 s : Cooldown")
	for i = 1, 4 do now += 25; check(service.Submit(p, "[IDEA] message number " .. i .. " ok") == "Sent", "message " .. i + 1) end
	now += 25
	check(service.Submit(p, "[IDEA] one message too many") == "DayLimit", "6e du jour : DayLimit")
	env.filterFails = true
	local q = player()
	check(service.Submit(q, "[BUG] filter is down now ok") == "FilterFailed" and env.profiles[q].Feedback == nil, "filtre en échec : FilterFailed, rien compté")
	env.filterFails = false
	check(service.Submit(q, "[BUG] a badword in my text ok") == "Sent" and service.Latest(1)[1].text == "a ######## in my text ok", "le texte reste filtré")
end
-- Interrupteur FeedbackKind coupé : comme avant (texte brut, aucune catégorie, préfixe non lu).
do
	now = 1796947200
	local service = fresh({ kindFlag = false })
	local p = player()
	check(service.Submit(p, GOOD) == "Sent", "coupé : texte sans préfixe accepté")
	check(service.Submit(player(), "[BUG] The guard is stuck forever") == "Sent", "coupé : un préfixe n'est pas lu, il reste dans le texte")
	local latest = service.Latest(2)
	check(latest[1].kind == nil and latest[2].kind == nil and latest[1].text == "[BUG] The guard is stuck forever", "coupé : aucune clé kind")
	service.FlushLog()
	check(env.store["2026-12-11"].Entries[1].kind == nil, "coupé : DataStore sans kind")
end
-- FeedbackBox coupé : tout reste coupé même si FeedbackKind est allumé.
do
	local service = fresh({ flag = false })
	check(service.Submit(player(), "[BUG] The guard is stuck forever") == "Disabled" and #env.sendHandlers == 0, "FeedbackBox coupé : Disabled")
end

print(string.format("banc l858 : %d vérification(s), %d échec(s)", checks, fails))
