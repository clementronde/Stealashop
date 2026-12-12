--!nocheck
-- Banc feedback : scénarios (voir run.sh). SOURCES et VERBOSE sont posés par run.sh.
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
overrides["shared/LiveFeatures"] = { On = function(name) return name == "FeedbackBox" and env.flag end }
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
-- 1. Valeurs et règles de la config
------------------------------------------------------------------------------
check(Feedback.MinLength == 10 and Feedback.MaxLength == 300, "bornes V0 10 à 300 caractères")
check(Feedback.PerDay == 5 and Feedback.CooldownSeconds == 25, "Cantin 12/12 : 5 par jour, 25 s entre deux")
check(Feedback.Store == "Feedback_v1" and Feedback.Tag == "FeedbackBox", "DataStore Feedback_v1, tag FeedbackBox")
check(Feedback.Normalize("  hello\r\nworld\0\1  ") == "hello\nworld", "Normalize : fin de ligne unifiée, contrôle retiré, espaces retirés")
check(Feedback.Normalize("a\n\n\n\n\nb") == "a\n\nb", "Normalize : au plus deux sauts de ligne")
check(select(1, Feedback.Check("")) == "Empty", "Check : vide")
check(select(1, Feedback.Check(string.rep("a", 9))) == "TooShort", "Check : 9 caractères trop court")
check(select(1, Feedback.Check(string.rep("a", 10))) == "Ok", "Check : 10 caractères ok")
check(select(1, Feedback.Check(string.rep("é", 300))) == "Ok", "Check : 300 caractères (600 octets) ok")
check(select(1, Feedback.Check(string.rep("a", 301))) == "TooLong", "Check : 301 caractères trop long")
check(select(1, Feedback.Check("\255\255\255\255\255\255\255\255\255\255\255\255")) == "Empty", "Check : UTF-8 invalide refusé")
check(Feedback.DayKey(now) == "2026-12-11", "DayKey : jour UTC")
check(not pcall(function() Feedback.PerDay = 99 end), "Config gelée")
check(string.find(Feedback.Message("TooShort"), "10", 1, true) ~= nil and string.find(Feedback.Message("TooLong"), "300", 1, true) ~= nil, "messages avec leur borne")

------------------------------------------------------------------------------
-- 2. Remote : forme (Net/Definitions + Validate)
------------------------------------------------------------------------------
do
	local Validate = load("shared/Net/Validate")
	local Definitions = load("shared/Net/Definitions")
	local send, result
	for _, d in Definitions.List do
		if d.Name == "SendFeedback" then send = d end
		if d.Name == "FeedbackResult" then result = d end
	end
	check(send ~= nil and send.Direction == "ClientToServer" and send.Reliable == true, "SendFeedback déclaré client -> serveur")
	check(result ~= nil and result.Direction == "ServerToClient", "FeedbackResult déclaré serveur -> client")
	check(send ~= nil and send.RatePerSecond == 1, "SendFeedback : débit 1 par seconde")
	check(send ~= nil and Validate.check(send.Args, "") ~= nil, "SendFeedback : texte vide refusé par Net")
	check(send ~= nil and Validate.check(send.Args, string.rep("a", 1200)) == nil, "SendFeedback : 1200 octets acceptés")
	check(send ~= nil and Validate.check(send.Args, string.rep("a", 1201)) ~= nil, "SendFeedback : 1201 octets refusés par Net")
	check(send ~= nil and Validate.check(send.Args, 12) ~= nil, "SendFeedback : un nombre refusé par Net")
	check(send ~= nil and Validate.check(send.Args) ~= nil, "SendFeedback : sans argument refusé par Net")
end
do
	local features = SOURCES["shared/Config/Features.luau"]
	check(string.find(features, "\n\tFeedbackBox = false,", 1, true) ~= nil, "Features.FeedbackBox : PROD false")
	check(string.find(features, "\n\tFeedbackBoxDev = true,", 1, true) ~= nil, "Features.FeedbackBoxDev : DEV true")
end

------------------------------------------------------------------------------
-- 3. Interrupteur coupé
------------------------------------------------------------------------------
do
	local service = fresh({ flag = false })
	check(#env.sendHandlers == 0, "coupé : SendFeedback pas branché")
	local p = player()
	check(service.Submit(p, GOOD) == "Disabled", "coupé : Submit = Disabled")
	check(env.filterCalls == 0 and service.QueueSize() == 0 and env.datastoreCalls == 0, "coupé : aucun filtre, aucune file, aucune DataStore")
end

------------------------------------------------------------------------------
-- 4. Texte accepté : filtré, rangé avec ses champs
------------------------------------------------------------------------------
do
	local service = fresh()
	check(#env.sendHandlers == 1, "allumé : SendFeedback branché")
	local p = player("ITM_A")
	check(service.Submit(p, "  This game has a badword in it, wow  ") == "Sent", "texte valable : Sent")
	check(env.filterCalls == 1, "le filtre est appelé une fois")
	check(service.QueueSize() == 1, "un message en file")
	check(env.datastoreCalls == 0, "rien n'est écrit tant que la file n'est pas vidée")
	local entries = service.Latest(5)
	check(entries[1].text == "This game has a ######## in it, wow", "seul le texte filtré est gardé : " .. tostring(entries[1].text))
	check(entries[1].uid == p.UserId and entries[1].v == 2216 and entries[1].zone == 4 and entries[1].job == "job-1" and entries[1].t == now, "champs uid, version, zone (4), job, date")
	check(env.profiles[p].Feedback.Day == "2026-12-11" and env.profiles[p].Feedback.Count == 1 and env.profiles[p].Feedback.At == now, "profil : jour, compte 1, date")
	-- via le remote
	local q = player()
	env.sendHandlers[1](q, GOOD)
	check(env.results[#env.results][2] == "Sent" and env.results[#env.results][3] == Feedback.Messages.Sent, "remote : FeedbackResult Sent avec le remerciement")
	check(env.notifies[#env.notifies][3] == "Success", "remote : Notify de remerciement")
end

------------------------------------------------------------------------------
-- 5. Refus : vide, court, long, sans filtre appelé
------------------------------------------------------------------------------
do
	local service = fresh()
	local p = player()
	check(service.Submit(p, "   \n\t  ") == "Empty", "espaces seuls : Empty")
	check(service.Submit(p, "short") == "TooShort", "5 caractères : TooShort")
	check(service.Submit(p, string.rep("x", 301)) == "TooLong", "301 caractères : TooLong")
	check(service.Submit(p, 42) == "Unavailable", "pas un texte : Unavailable")
	check(service.Submit({ Name = "Sans profil", UserId = 1, Parent = Players }, GOOD) == "Unavailable", "profil absent : Unavailable")
	check(env.filterCalls == 0 and service.QueueSize() == 0, "aucun refus n'appelle le filtre ni ne remplit la file")
	check(env.profiles[p].Feedback == nil, "aucun refus ne compte dans la limite du jour")
	check(service.Submit(p, string.rep("é", 300)) == "Sent", "300 caractères de 2 octets : Sent")
end

------------------------------------------------------------------------------
-- 6. Échec du filtre : refus poli, rien de compté, nouvel essai possible
------------------------------------------------------------------------------
do
	local service = fresh({ filterFails = true })
	local p = player()
	check(service.Submit(p, GOOD) == "FilterFailed", "filtre en échec : FilterFailed")
	check(service.QueueSize() == 0 and env.profiles[p].Feedback == nil, "filtre en échec : rien gardé ni compté")
	env.sendHandlers[1](p, GOOD)
	check(env.results[#env.results][2] == "FilterFailed" and env.notifies[#env.notifies][3] == "Warning", "filtre en échec : réponse polie")
	env.filterFails = false
	check(service.Submit(p, GOOD) == "Sent", "filtre revenu : Sent tout de suite")
end

------------------------------------------------------------------------------
-- 7. Délai et limite du jour
------------------------------------------------------------------------------
do
	now = 1796947200
	local service = fresh()
	local p = player()
	check(service.Submit(p, GOOD) == "Sent", "1er message : Sent")
	now += 24
	check(service.Submit(p, GOOD) == "Cooldown", "24 s plus tard : Cooldown")
	now += 1
	check(service.Submit(p, GOOD) == "Sent", "25 s plus tard : Sent (2e)")
	local p26 = player()
	check(service.Submit(p26, GOOD) == "Sent", "autre joueur, 1er message : Sent")
	now += 26
	check(service.Submit(p26, GOOD) == "Sent", "26 s plus tard : Sent (2e)")
	now += 25
	check(service.Submit(p, GOOD) == "Sent", "3e message du jour : Sent")
	now += 25
	check(service.Submit(p, GOOD) == "Sent", "4e message du jour : Sent")
	now += 25
	check(service.Submit(p, GOOD) == "Sent", "5e message du jour : Sent")
	now += 25
	check(service.Submit(p, GOOD) == "DayLimit", "6e message du jour : DayLimit")
	check(env.profiles[p].Feedback.Count == 5 and service.QueueSize() == 7, "limite : 5 comptés pour p, 7 en file au total (5 + 2 de l'autre joueur)")
	now = 1796947200 + 86400
	check(service.Submit(p, GOOD) == "Sent", "jour suivant (UTC) : Sent")
	check(env.profiles[p].Feedback.Day == "2026-12-12" and env.profiles[p].Feedback.Count == 1, "jour suivant : compte remis à 1")
	-- autre serveur : le profil dit déjà 5 aujourd'hui, ce serveur n'a rien en mémoire
	local other = player()
	env.profiles[other].Feedback = { Day = Feedback.DayKey(now), Count = 5, At = now - 3600 }
	check(service.Submit(other, GOOD) == "DayLimit", "limite du jour valable sur tous les serveurs (profil)")
	local recent = player()
	env.profiles[recent].Feedback = { Day = Feedback.DayKey(now), Count = 1, At = now - 10 }
	check(service.Submit(recent, GOOD) == "Cooldown", "délai lu dans le profil (autre serveur)")
	-- départ du joueur : plus de profil pendant le filtre
	now = 1796947200 + 3 * 86400
	local gone = player()
	env.filterYield = true
	local co = coroutine.create(function() return service.Submit(gone, GOOD) end)
	coroutine.resume(co)
	env.profiles[gone] = nil
	env.filterYield = false
	local _, result = coroutine.resume(co)
	check(result == "Unavailable", "joueur parti pendant le filtre : Unavailable, rien gardé")
end

------------------------------------------------------------------------------
-- 8. Un seul message à la fois pendant le filtre
------------------------------------------------------------------------------
do
	now = 1796947200
	local service = fresh({ filterYield = true })
	local p = player()
	local first = coroutine.create(function() return service.Submit(p, GOOD) end)
	coroutine.resume(first)
	check(coroutine.status(first) == "suspended", "premier envoi en attente du filtre")
	env.filterYield = false
	check(service.Submit(p, GOOD) == "Cooldown", "second envoi pendant le filtre refusé")
	check(env.filterCalls == 1, "un seul appel au filtre")
	local _, status = coroutine.resume(first)
	check(status == "Sent" and service.QueueSize() == 1 and env.profiles[p].Feedback.Count == 1, "le premier aboutit une seule fois")
end

------------------------------------------------------------------------------
-- 9. Écriture groupée par jour
------------------------------------------------------------------------------
do
	now = 1796947200
	local service = fresh()
	for i = 1, 3 do
		check(service.Submit(player("ITM_B"), "Message number " .. i .. " is long enough") == "Sent", "message " .. i)
	end
	now += 86400
	check(service.Submit(player(), "A message on the next day!") == "Sent", "message du lendemain")
	check(service.QueueSize() == 4, "4 messages en file")
	service.FlushLog()
	check(env.storeName == "Feedback_v1", "DataStore Feedback_v1")
	check(env.updateCalls == 2, "une UpdateAsync par jour (2) : " .. env.updateCalls)
	check(service.QueueSize() == 0, "file vidée")
	check(#env.store["2026-12-11"].Entries == 3 and #env.store["2026-12-12"].Entries == 1, "3 messages au jour 1, 1 au jour 2")
	check(env.store["2026-12-11"].Entries[1].zone == 2 and env.store["2026-12-11"].Lost == 0, "zone 2 gardée, Lost = 0")
	service.FlushLog()
	check(env.updateCalls == 2, "file vide : aucune écriture de plus")
	-- ajout au même jour : on complète la liste
	check(service.Submit(player(), "Another message the same day") == "Sent", "autre message")
	service.FlushLog()
	check(#env.store["2026-12-12"].Entries == 2, "ajouté à la clé du jour, sans écraser")
	-- lecture
	local latest = service.Latest(10)
	check(#latest == 5 and latest[1].text == "Another message the same day", "Latest : file puis DataStore, 5 messages")
	check(latest[1].t >= latest[#latest].t, "Latest : du plus récent au plus ancien")
	check(#service.Latest(2) == 2, "Latest(2) : 2 messages")
end

-- Écriture ratée : les messages restent, dans l'ordre, et partent au tour suivant.
do
	now = 1796947200
	local service = fresh()
	for i = 1, 2 do service.Submit(player(), "Message number " .. i .. " is long enough") end
	env.updateFails = true
	service.FlushLog()
	check(service.QueueSize() == 2 and env.updateCalls == 1, "écriture ratée : 2 messages gardés")
	env.updateFails = false
	service.FlushLog()
	check(service.QueueSize() == 0 and #env.store["2026-12-11"].Entries == 2, "écriture revenue : tout part")
	check(env.store["2026-12-11"].Entries[1].text == "Message number 1 is long enough", "ordre gardé")
end

-- Clé bornée à MaxPerKey.
do
	now = 1796947200
	local service = fresh()
	local old = {}
	for i = 1, Feedback.MaxPerKey do table.insert(old, { t = now, uid = 1, v = 1, zone = 1, job = "", text = "old " .. i }) end
	env.store["2026-12-11"] = { Entries = old, Lost = 0, Trimmed = 0 }
	service.Submit(player(), GOOD)
	service.FlushLog()
	check(#env.store["2026-12-11"].Entries == Feedback.MaxPerKey and env.store["2026-12-11"].Trimmed == 1, "clé bornée à 1000, 1 retiré compté")
	check(env.store["2026-12-11"].Entries[1].text == "old 2", "les plus anciens partent d'abord")
end

-- File mémoire bornée à MaxQueue.
do
	now = 1796947200
	local service = fresh()
	for _ = 1, Feedback.MaxQueue + 5 do service.Submit(player(), GOOD) end
	check(service.QueueSize() == Feedback.MaxQueue, "file bornée à MaxQueue : " .. service.QueueSize())
	service.FlushLog()
	check(env.store["2026-12-11"].Lost == 5, "5 messages perdus comptés dans Lost")
end

-- Studio : aucune écriture.
do
	now = 1796947200
	local service = fresh({ studio = true })
	service.Submit(player(), GOOD)
	service.FlushLog()
	check(env.updateCalls == 0 and env.datastoreCalls == 0 and service.QueueSize() == 1, "Studio : aucune écriture, message gardé en mémoire")
	check(#service.Latest(5) == 1, "Studio : Latest lit la mémoire")
end

-- Fermeture du serveur : la file est vidée.
do
	now = 1796947200
	local service = fresh()
	service.Submit(player(), GOOD)
	check(#env.bindToClose == 1, "BindToClose branché")
	env.bindToClose[1]()
	check(service.QueueSize() == 0 and env.updateCalls == 1, "fermeture : file écrite")
end

------------------------------------------------------------------------------
-- 10. Commande « /feedback »
------------------------------------------------------------------------------
do
	now = 1796947200
	local service = fresh()
	local admin, user = player(), player()
	env.admins[admin] = true
	for i = 1, 3 do service.Submit(player(), "Message number " .. i .. " is long enough") end
	local ok, message = service.Handle(user, "/feedback 2")
	check(ok == false and message == "Not allowed.", "non-admin refusé")
	prints = {}
	ok, message = service.Handle(admin, "/feedback 2")
	check(ok == true and #prints == 3, "admin : 2 messages dans la sortie plus l'en-tête : " .. #prints)
	check(string.find(prints[2], "Message number 3", 1, true) ~= nil, "le plus récent d'abord")
	check(#message <= 200, "réponse bornée à 200 caractères")
	prints = {}
	service.Handle(admin, "/feedback")
	check(#prints == 4, "sans nombre : 3 messages (10 par défaut) plus l'en-tête")
	prints = {}
	service.Handle(admin, "/feedback 9999")
	check(#prints == 4, "nombre trop grand borné (30 au plus)")
	local empty = fresh()
	env.admins[admin] = true
	ok, message = empty.Handle(admin, "/feedback")
	check(ok == true and message == "No feedback yet.", "aucun message : réponse claire")
end

print(string.format("banc feedback : %d vérification(s), %d échec(s)", checks, fails))
