-- Banc adminabuse (11/12 ; 12/12 : plusieurs boosts, facteur et durée tapés) : admin abuse sur tous les serveurs.
-- SOURCES et VERBOSE posés par run.sh. Les attendus sont écrits en dur (jamais recalculés avec la formule du jeu).
-- Plusieurs faux serveurs (chacun son Workspace, ses Players, ses modules chargés) partagent un faux MessagingService
-- (BUS, livraison immédiate, à soi aussi, données copiées comme en JSON), un faux MemoryStore (STORE, expiration) et une
-- horloge (CLOCK, heure du serveur).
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
function Node:GetAttribute(a)
	return self.attrs[a]
end
function Node:SetAttribute(a, v)
	self.attrs[a] = v
end

local CLOCK = { t = 1000000 } -- lundi 12/01/1970 13:46 UTC : loin du rendez-vous du samedi de LiveEvents
local BUS = { subs = {}, published = {}, drop = false, fail = false }
local STORE = { maps = {}, fail = false, ranges = 0 }
local FAKE_ENUM = { SortDirection = { Ascending = "Ascending", Descending = "Descending" } } -- faux Enum (relecture du MemoryStore), posé dans l'environnement des modules chargés
local guidCount = 0

local function messagingFor(server)
	local service = {}
	function service:PublishAsync(topic, data)
		if BUS.fail then
			error("publication refusée (faux)")
		end
		table.insert(BUS.published, { topic = topic, data = deepcopy(data), from = server.name })
		if BUS.drop then
			return
		end
		for _, sub in table.clone(BUS.subs) do
			if sub.topic == topic and not sub.server.down then
				sub.fn({ Data = deepcopy(data), Sent = CLOCK.t })
			end
		end
	end
	function service:SubscribeAsync(topic, fn)
		table.insert(BUS.subs, { topic = topic, fn = fn, server = server })
		return { Disconnect = function() end }
	end
	return service
end

local memoryStore = {}
function memoryStore:GetSortedMap(name)
	if STORE.fail then
		error("MemoryStore indisponible (faux)")
	end
	STORE.maps[name] = STORE.maps[name] or {}
	local entries = STORE.maps[name]
	local map = {}
	function map:SetAsync(key, value, expiration)
		entries[key] = { value = deepcopy(value), expires = CLOCK.t + expiration, expiration = expiration }
		return true
	end
	function map:GetAsync(key)
		local entry = entries[key]
		if entry == nil or CLOCK.t >= entry.expires then
			return nil
		end
		return deepcopy(entry.value)
	end
	-- 12/12 : lecture de toutes les clés (MemorySortedMap:GetRangeAsync, ordre des clés), sans les expirées.
	function map:GetRangeAsync(direction, count)
		STORE.ranges += 1
		local keys = {}
		for key, entry in entries do
			if CLOCK.t < entry.expires then
				table.insert(keys, key)
			end
		end
		table.sort(keys)
		local items = {}
		for i, key in keys do
			if i > count then
				break
			end
			table.insert(items, { key = key, value = deepcopy(entries[key].value) })
		end
		return items
	end
	return map
end

local IRONIX, CLEMENT, STRANGER = 296770611, 5011925897, 4242
local PATHS = {
	AdminAbuse = "src/shared/Config/AdminAbuse.luau",
	LiveEvents = "src/shared/Config/LiveEvents.luau",
	DeepFreeze = "src/shared/Config/DeepFreeze.luau",
	AdminAbuseService = "src/server/Services/AdminAbuseService.luau",
	EventService = "src/server/Services/EventService.luau",
}

local function newServer(name, opts)
	opts = opts or {}
	local server = { name = name, logs = {}, telemetry = {} }
	local Workspace = node("Workspace", "Workspace")
	function Workspace:GetServerTimeNow()
		return CLOCK.t
	end
	local Players = node("Players", "Players")
	function Players:GetPlayers()
		local list = {}
		for _, k in self.kids do
			table.insert(list, k)
		end
		return list
	end
	local RS = node("Folder", "ReplicatedStorage")
	local SharedF = node("Folder", "Shared", RS)
	local ConfigF = node("Folder", "Config", SharedF)
	for _, n in { "Admin", "AdminAbuse", "Features", "LiveEvents", "DeepFreeze" } do
		node("ModuleScript", n, ConfigF)
	end
	if not opts.noProductIds then
		node("ModuleScript", "ProductIds", ConfigF)
	end
	local ServicesF = node("Folder", "Services")
	for _, n in { "AdminAbuseService", "EventService", "DisplayService", "MonetizationService", "TelemetryService", "TrainingService" } do
		node("ModuleScript", n, ServicesF)
	end
	server.features = { AdminAbuse = opts.prod == true, AdminAbuseDev = true }
	local fakes = {
		Admin = { UserIds = { IRONIX, CLEMENT }, StudioEveryone = true },
		Features = server.features,
		ProductIds = { IsDev = opts.dev ~= false },
		DisplayService = { GetIncomeMultiplier = function()
			return 1
		end },
		MonetizationService = { GetTemporaryIncomeMultiplier = function()
			return 1
		end },
		TelemetryService = { LogEvent = function(...)
			table.insert(server.telemetry, { ... })
		end },
		TrainingService = { GetGainMultiplier = function()
			return 1
		end },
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
		MemoryStoreService = memoryStore,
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
				Enum = FAKE_ENUM,
				require = req,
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
	server.Workspace, server.Players = Workspace, Players
	server.cfg = req(ConfigF.AdminAbuse)
	server.abuse = req(ServicesF.AdminAbuseService)
	server.events = req(ServicesF.EventService)
	server.events.Init()
	server.abuse.Init()
	function server.player(userId, playerName)
		local p = node("Player", playerName, Players)
		p.UserId = userId
		return p
	end
	function server.attr(key)
		return Workspace:GetAttribute(key)
	end
	function server.active() -- liste des boosts en cours (ordre de lancement)
		return server.abuse.GetState().Active
	end
	function server.boost(id)
		return server.abuse.GetState().ById[id]
	end
	function server.ids()
		local ids = {}
		for _, entry in server.active() do
			table.insert(ids, entry.Boost)
		end
		return table.concat(ids, ",")
	end
	return server
end


local function startMessage(cfg, over)
	local m = {
		V = cfg.Version,
		Kind = "Start",
		Nonce = "n-" .. tostring(CLOCK.t),
		Boost = "Luck",
		Factor = 3,
		StartsAt = CLOCK.t,
		EndsAt = CLOCK.t + 600,
		By = IRONIX,
		ByName = "IRONIX01",
	}
	for k, v in over or {} do
		m[k] = v
	end
	return m
end

local function near(a, b)
	return type(a) == "number" and math.abs(a - b) < 1e-9
end

local function has(text, part)
	return type(text) == "string" and string.find(text, part, 1, true) ~= nil
end

-- Serveur A (DEV : AdminAbuseDev), connecté (abonné, première lecture)
local A = newServer("A")
local cfg = A.cfg
A.abuse.Connect()
local adminA = A.player(IRONIX, "IRONIX01")
local guestA = A.player(STRANGER, "Guest")
local M = cfg.Messages
local STORE_MAP = function()
	return STORE.maps[cfg.StoreName] or {}
end

------------------------------------------------------------------------------
-- 0. Config/AdminAbuse et formats tapés (12/12)
------------------------------------------------------------------------------
do
	local ids = {}
	local effects = {}
	local unique = true
	for _, boost in cfg.Boosts do
		table.insert(ids, boost.Id)
		check(`K1 {boost.Id} : effet connu de LiveEvents`, table.find({ "Income", "ShelfLuck", "TruckDelay", "PotionDelay", "WindowHealth", "TrainingGain" }, boost.Effect) ~= nil)
		check(`K1b {boost.Id} : plus de Max par boost`, boost.Max == nil)
		unique = unique and effects[boost.Effect] == nil
		effects[boost.Effect] = true
	end
	check("K2 cinq boosts : Luck, Cash, Speed, Glass, Trucks (Potions retiré)", table.concat(ids, ",") == "Luck,Cash,Speed,Glass,Trucks" and cfg.ById.Potions == nil, table.concat(ids, ","))
	check("K2b un seul boost par effet", unique)
	check("K3 raccourcis ×2 ×3 ×5", table.concat(cfg.Presets, ",") == "2,3,5")
	check("K4 garde-fou : facteur de 0.1 à 100", cfg.MinFactor == 0.1 and cfg.MaxFactor == 100)
	check("K4b durée de 1 s (1/60 min) à 1440 min, 15 par défaut", near(cfg.MinMinutes, 1 / 60) and cfg.MaxMinutes == 1440 and cfg.DefaultMinutes == 15)
	check("K5 StopId et StopOneId jamais un boost", cfg.StopId == "StopAll" and cfg.StopOneId == "Stop" and cfg.ById.StopAll == nil and cfg.ById.Stop == nil)
	check("K5b format 2, formats 1 et 2 compris, même sujet", cfg.Version == 2 and table.concat(cfg.Versions, ",") == "1,2" and cfg.Topic == "AdminAbuse_v1")
	local FT = cfg.FactorText
	check("K6 textes : ×3, ×2.5, ×0.25, ×0.5, ×100", FT(3) == "×3" and FT(2.5) == "×2.5" and FT(0.25) == "×0.25" and FT(0.5) == "×0.5" and FT(100) == "×100", FT(0.25))
	check("K6b « ×3 LUCK »", string.format(cfg.ById.Luck.Short, FT(3)) == "×3 LUCK")
	local PF = cfg.ParseFactor
	check("K7 facteur tapé : 3, ×2,5, x0.5, « 10 », .5", PF("3") == 3 and PF("×2,5") == 2.5 and PF("x0.5") == 0.5 and PF(" 10 ") == 10 and PF(".5") == 0.5 and PF(4) == 4)
	check("K7b facteur illisible : nil", PF("abc") == nil and PF("2..5") == nil and PF("-2") == nil and PF("") == nil and PF(nil) == nil and PF("1e5") == nil)
	local PM = cfg.ParseMinutes
	check("K8 durée tapée : 15, 2.5, 2,5, 90m, 2h, 1h30, 1h 30min, 24h", PM("15") == 15 and PM("2.5") == 2.5 and PM("2,5") == 2.5 and PM("90m") == 90 and PM("2h") == 120 and PM("1h30") == 90 and PM("1h 30min") == 90 and PM("24h") == 1440)
	check("K8b durée en secondes : 45s = 0.75 min, 30 s = 0.5 min, 1s, 1m30 = 1,5 min, 1h30 = 90", near(PM("45s"), 0.75) and near(PM("30 s"), 0.5) and near(PM("1s"), 1 / 60) and near(PM("1m30"), 1.5) and PM("1h30") == 90 and PM("90") == 90, PM("45s"))
	check("K8c durée illisible : nil", PM("abc") == nil and PM("-5") == nil and PM("") == nil and PM("1e5") == nil and PM("5x") == nil and PM(nil) == nil)
	local MT = cfg.MinutesText
	check("K9 textes de durée : 30 s, 15 min, 2.5 min, 1 h 30, 24 h", MT(0.5) == "30 s" and MT(15) == "15 min" and MT(2.5) == "2.5 min" and MT(90) == "1 h 30" and MT(1440) == "24 h", MT(90))
	local OK = cfg.FactorOk
	check("K10 facteurs permis : 0.1, 0.5, 2, 100", OK(0.1) and OK(0.5) and OK(2) and OK(100))
	check("K10b facteurs refusés : 1, 1.004 (×1 arrondi), 0.09, 100.01, 0, NaN, infini", not OK(1) and not OK(1.004) and not OK(0.09) and not OK(100.01) and not OK(0) and not OK(0 / 0) and not OK(math.huge) and not OK(nil))
	check("K11 boost inversé : Glass ×4 = PV ×0.25, Trucks ×0.5 = délai ×2", cfg.EffectsOf(cfg.ById.Glass, 4).WindowHealth == 0.25 and cfg.EffectsOf(cfg.ById.Trucks, 0.5).TruckDelay == 2)
	check("K12 Config gelée", table.isfrozen(cfg) and table.isfrozen(cfg.Boosts) and table.isfrozen(cfg.Versions))
end

------------------------------------------------------------------------------
-- 1. Validation des messages reçus
------------------------------------------------------------------------------
do
	local V = A.abuse.Validate
	local t = CLOCK.t
	local ok = V(startMessage(cfg), t)
	check("V1 Start valide accepté", ok ~= nil and ok.Boost == "Luck" and ok.Factor == 3)
	check("V2 pas une table : refusé", V("hello", t) == nil and V(nil, t) == nil)
	check("V3 version inconnue : refusé", V(startMessage(cfg, { V = 99 }), t) == nil and V(startMessage(cfg, { V = "2" }), t) == nil and V(startMessage(cfg, { V = 3 }), t) == nil)
	local old = V(startMessage(cfg, { V = 1, Boost = "Cash", Factor = 2 }), t)
	check("V3b Start du format 1 (11/12) compris", old ~= nil and old.Boost == "Cash" and old.Factor == 2)
	check("V4 sans nonce : refusé", V(startMessage(cfg, { Nonce = "" }), t) == nil and V(startMessage(cfg, { Nonce = 5 }), t) == nil)
	local bad, why = V(startMessage(cfg, { By = STRANGER }), t)
	check("V5 expéditeur pas dans Admin.UserIds : refusé", bad == nil and type(why) == "string", why)
	check("V6 expéditeur non entier ou texte : refusé", V(startMessage(cfg, { By = IRONIX + 0.5 }), t) == nil and V(startMessage(cfg, { By = "296770611" }), t) == nil)
	check("V7 charmentvideo accepté", V(startMessage(cfg, { By = CLEMENT }), t) ~= nil)
	check("V8 boost inconnu : refusé", V(startMessage(cfg, { Boost = "Godmode" }), t) == nil)
	local potions, whyPotions = V(startMessage(cfg, { V = 1, Boost = "Potions" }), t)
	check("V8b Potions (retiré) d'un message du format 1 : refusé sans erreur", potions == nil and type(whyPotions) == "string")
	check("V9 ×1, ×0, ×-2 : refusé", V(startMessage(cfg, { Factor = 1 }), t) == nil and V(startMessage(cfg, { Factor = 0 }), t) == nil and V(startMessage(cfg, { Factor = -2 }), t) == nil)
	check("V10 ×0.5, ×0.1 et ×100 acceptés", (V(startMessage(cfg, { Factor = 0.5 }), t) or {}).Factor == 0.5 and V(startMessage(cfg, { Factor = 0.1 }), t) ~= nil and (V(startMessage(cfg, { Boost = "Cash", Factor = 100 }), t) or {}).Factor == 100)
	check("V11 ×101, ×0.09, NaN, infini ou texte : refusé", V(startMessage(cfg, { Factor = 101 }), t) == nil and V(startMessage(cfg, { Factor = 0.09 }), t) == nil and V(startMessage(cfg, { Factor = 0 / 0 }), t) == nil and V(startMessage(cfg, { Factor = math.huge }), t) == nil and V(startMessage(cfg, { Factor = "3" }), t) == nil)
	check("V11b ×1.004 (×1 une fois arrondi) : refusé", V(startMessage(cfg, { Factor = 1.004 }), t) == nil)
	check("V11c facteur gardé au centième (2.964 → 2.96)", (V(startMessage(cfg, { Factor = 2.964 }), t) or {}).Factor == 2.96)
	check("V12 durée au-delà de 24 h : refusé", V(startMessage(cfg, { EndsAt = t + 1440 * 60 + 60 }), t) == nil)
	check("V13 durée sous 1 s : refusé, 10 s accepté", V(startMessage(cfg, { EndsAt = t }), t) == nil and V(startMessage(cfg, { EndsAt = t + 10 }), t) ~= nil)
	check("V14 bornes de durée acceptées (1 s et 24 h)", V(startMessage(cfg, { EndsAt = t + 1 }), t) ~= nil and V(startMessage(cfg, { EndsAt = t + 86400 }), t) ~= nil)
	check("V15 début dans le futur (au-delà de ClockSkew) : refusé", V(startMessage(cfg, { StartsAt = t + cfg.ClockSkew + 5, EndsAt = t + cfg.ClockSkew + 605 }), t) == nil)
	check("V16 début un peu en avance (dans ClockSkew) : accepté", V(startMessage(cfg, { StartsAt = t + 10, EndsAt = t + 610 }), t) ~= nil)
	check("V17 boost déjà fini : refusé", V(startMessage(cfg, { StartsAt = t - 700, EndsAt = t - 100 }), t) == nil)
	check("V18 serveur qui démarre en cours : accepté avec la même fin", (V(startMessage(cfg, { StartsAt = t - 300, EndsAt = t + 300 }), t) or {}).EndsAt == t + 300)
	local stop = V({ V = cfg.Version, Kind = "Stop", Nonce = "s1", At = t, By = IRONIX, ByName = "IRONIX01" }, t)
	check("V19 STOP ALL valide accepté (sans boost visé)", stop ~= nil and stop.Kind == "Stop" and stop.Boost == nil)
	local one = V({ V = cfg.Version, Kind = "Stop", Nonce = "s2", Boost = "Cash", At = t, By = IRONIX }, t)
	check("V19b arrêt d'un seul boost accepté", one ~= nil and one.Boost == "Cash")
	check("V19c arrêt d'un boost inconnu : refusé", V({ V = cfg.Version, Kind = "Stop", Nonce = "s3", Boost = "Godmode", At = t, By = IRONIX }, t) == nil and V({ V = cfg.Version, Kind = "Stop", Nonce = "s3", Boost = 5, At = t, By = IRONIX }, t) == nil)
	local oldStop = V({ V = 1, Kind = "Stop", Nonce = "s4", Boost = "Cash", At = t, By = IRONIX }, t)
	check("V19d Stop du format 1 : arrête tout (champ Boost ignoré)", oldStop ~= nil and oldStop.Boost == nil)
	check("V20 Stop daté du futur : refusé", V({ V = cfg.Version, Kind = "Stop", Nonce = "s1", At = t + 3600, By = IRONIX }, t) == nil)
	check("V21 sorte inconnue : refusé", V(startMessage(cfg, { Kind = "Boom" }), t) == nil)
	local named = V(startMessage(cfg, { ByName = "<b>" .. string.rep("x", 80) .. "</b>" }), t)
	check("V22 nom sans balises et coupé", named ~= nil and not string.find(named.ByName, "<", 1, true) and utf8.len(named.ByName) <= cfg.MaxTextLength, named and named.ByName)
	check("V23 champs inattendus pas recopiés", (V(startMessage(cfg, { Evil = "x" }), t) or {}).Evil == nil)
end

------------------------------------------------------------------------------
-- 2. Commande : interrupteur, admins, bornes
------------------------------------------------------------------------------
do
	A.features.AdminAbuseDev = false
	local ok, msg = A.abuse.Command(adminA, "Luck", 3, "10")
	check("C1 interrupteur coupé : refusé, rien publié", ok == false and msg == M.Off and #BUS.published == 0, msg)
	A.features.AdminAbuseDev = true
	ok, msg = A.abuse.Command(guestA, "Luck", 3, "10")
	check("C2 admin hors de Admin.UserIds : refusé", ok == false and msg == M.NotListed and #BUS.published == 0, msg)
	ok, msg = A.abuse.Command(adminA, "Godmode", 3, "10")
	local okP, msgP = A.abuse.Command(adminA, "Potions", 3, "10")
	check("C3 boost inconnu ou retiré (Potions) : refusé", ok == false and msg == M.UnknownBoost and okP == false and msgP == M.UnknownBoost, msgP)
	local results = {}
	for _, factor in { 1, 0, 101, 0.05, 1.004, 0 / 0, math.huge } do
		table.insert(results, tostring((A.abuse.Command(adminA, "Luck", factor, "10"))))
	end
	table.insert(results, tostring((A.abuse.Command(adminA, "Luck", nil, "10"))))
	check("C4 facteur ×1, ×0, ×101, ×0.05, ×1.004, NaN, infini, absent : refusé", table.concat(results, ",") == "false,false,false,false,false,false,false,false", table.concat(results, ","))
	ok, msg = A.abuse.Command(adminA, "Luck", 101, "10")
	check("C4b message des bornes du facteur", msg == "Multiplier must be ×0.1 to ×100, not ×1 (e.g. 2, 2.5, 0.5).", msg)
	results = {}
	for _, minutes in { "0", "0.01", "1441", "25h", "abc", "", "-5", "1e5", "10x" } do
		table.insert(results, tostring((A.abuse.Command(adminA, "Luck", 3, minutes))))
	end
	table.insert(results, tostring((A.abuse.Command(adminA, "Luck", 3, nil))))
	check("C5 durée hors bornes ou illisible : refusé", table.concat(results, ",") == "false,false,false,false,false,false,false,false,false,false", table.concat(results, ","))
	ok, msg = A.abuse.Command(adminA, "Luck", 3, "abc")
	check("C5b message des bornes de durée", msg == "Duration must be 1 s to 24 h (e.g. 15, 90m, 2h, 1h30, 45s).", msg)
	local okS, msgS = A.abuse.Command(adminA, cfg.StopOneId, nil, "Godmode")
	local okS2 = A.abuse.Command(adminA, cfg.StopOneId, nil, nil)
	check("C5c arrêt d'un boost inconnu ou absent : refusé", okS == false and msgS == M.UnknownBoost and okS2 == false)
	check("C6 aucun refus n'a rien publié ni posé", #BUS.published == 0 and #A.active() == 0 and A.attr(cfg.ListAttribute) == nil)
end

------------------------------------------------------------------------------
-- 3. Lancement sur tous les serveurs ; deux boosts d'effets différents ; même effet relancé
------------------------------------------------------------------------------
local B = newServer("B") -- démarré avant le lancement, abonné
B.abuse.Connect()
local D = newServer("D") -- abonné, mais ses messages vont se perdre (voir 4)
D.abuse.Connect()
local t0 = CLOCK.t
local firstLuck
do
	for _, sub in BUS.subs do
		if sub.server == D then
			sub.server.down = true -- ne reçoit rien du bus (messages perdus)
		end
	end
	local ok, msg = A.abuse.Command(adminA, "Luck", 2.964, "15")
	check("L1 lancé, message « all servers », sans « replaces »", ok == true and has(msg, "all servers") and not has(msg, "replaces") and has(msg, "15 min"), msg)
	local luck = A.boost("Luck")
	check("L2 N gardé au centième (2.964 → 2.96)", luck ~= nil and luck.Factor == 2.96, luck and luck.Factor)
	check("L3 fin = maintenant + 15 min", luck ~= nil and luck.EndsAt == t0 + 900)
	check("L4 attributs du Workspace posés (liste, facteur, fin)", A.attr(cfg.ListAttribute) == "Luck" and A.attr("AdminAbuseFactor_Luck") == 2.96 and A.attr("AdminAbuseEndsAt_Luck") == t0 + 900)
	check("L5 effet ShelfLuck ×2.96 (EventService.Factor et LiveEventShelfLuck)", A.events.Factor("ShelfLuck") == 2.96 and A.attr("LiveEventShelfLuck") == 2.96)
	check("L6 chance du boost seule (AdminAbuseShelfLuck) pour l'ouverture", A.attr(cfg.LuckAttribute) == 2.96)
	check("L7 autres effets inchangés", A.events.Factor("Income") == 1 and A.attr("LiveEventIncome") == nil)
	check("L8 un message publié (format 2) sur le sujet AdminAbuse_v1", #BUS.published == 1 and BUS.published[1].topic == "AdminAbuse_v1" and BUS.published[1].data.Kind == "Start" and BUS.published[1].data.V == 2)
	local entry = STORE_MAP()["Boost_Luck"]
	check("L9 MemoryStore : clé Boost_Luck, expiration = durée + StoreMargin", entry ~= nil and entry.value.Kind == "Start" and entry.expiration == 900 + 120, entry and entry.expiration)
	check("L10 écho du message sur le serveur d'origine ignoré (même nonce)", A.abuse.GetState().Counts.Applied == 1, A.abuse.GetState().Counts.Applied)
	local onB = B.boost("Luck")
	check("L11 serveur B : même boost, même fin (MessagingService)", onB ~= nil and onB.Nonce == luck.Nonce and onB.EndsAt == luck.EndsAt and B.attr("LiveEventShelfLuck") == 2.96)
	check("L12 serveur D : message perdu, rien encore", #D.active() == 0)
	firstLuck = deepcopy(BUS.published[1].data)

	CLOCK.t = t0 + 1
	local ok2, msg2 = A.abuse.Command(adminA, "Cash", 2, "10")
	check("M1 deuxième boost (Cash ×2) pendant Luck : accepté, sans « replaces »", ok2 == true and has(msg2, "all servers") and not has(msg2, "replaces"), msg2)
	check("M2 A : les deux en même temps, dans l'ordre de lancement", A.ids() == "Luck,Cash" and A.attr(cfg.ListAttribute) == "Luck,Cash", A.ids())
	check("M3 A : Income ×2 et ShelfLuck ×2.96 ensemble", A.events.Factor("Income") == 2 and A.attr("LiveEventIncome") == 2 and A.attr("LiveEventShelfLuck") == 2.96 and A.attr(cfg.LuckAttribute) == 2.96)
	check("M4 B : les deux aussi", B.ids() == "Luck,Cash" and B.attr("LiveEventIncome") == 2 and B.attr("LiveEventShelfLuck") == 2.96 and B.attr("AdminAbuseEndsAt_Cash") == t0 + 601)
	check("M5 MemoryStore : une clé par boost", STORE_MAP()["Boost_Luck"] ~= nil and STORE_MAP()["Boost_Cash"] ~= nil and STORE_MAP()["Boost_Cash"].expiration == 600 + 120)

	CLOCK.t = t0 + 60
	local ok3, msg3 = A.abuse.Command(adminA, "Luck", 5, "20")
	check("R1 même effet relancé : accepté, « replaces ×2.96 LUCK »", ok3 == true and has(msg3, "replaces ×2.96 LUCK") and has(msg3, "×5 LUCK"), msg3)
	local relaunched = A.boost("Luck")
	check("R2 la nouvelle valeur remplace (×5, pas ×14.8) et la nouvelle fin aussi", relaunched ~= nil and relaunched.Factor == 5 and relaunched.EndsAt == t0 + 1260 and A.events.Factor("ShelfLuck") == 5 and A.attr(cfg.LuckAttribute) == 5, relaunched and relaunched.Factor)
	check("R3 Cash pas touché", A.boost("Cash") ~= nil and A.boost("Cash").Factor == 2 and A.boost("Cash").EndsAt == t0 + 601 and A.attr("LiveEventIncome") == 2)
	check("R4 B : Luck ×5 aussi ; ordre de lancement Cash puis Luck", B.boost("Luck") ~= nil and B.boost("Luck").Factor == 5 and B.ids() == "Cash,Luck" and B.attr(cfg.ListAttribute) == "Cash,Luck", B.ids())
	local relaunchEntry = STORE_MAP()["Boost_Luck"]
	check("R5 MemoryStore : Boost_Luck = le nouveau (×5, 20 min + marge)", relaunchEntry.value.Factor == 5 and relaunchEntry.expiration == 1200 + 120)
	check("R6 l'ancien Luck reçu en retard (désordre) : ignoré", B.abuse.Receive(firstLuck) == false and B.boost("Luck").Factor == 5)
end

------------------------------------------------------------------------------
-- 4. Serveur qui démarre pendant les boosts ; messages perdus rattrapés (liste de 2)
------------------------------------------------------------------------------
local serverC
CLOCK.t = t0 + 300
do
	local before = STORE.ranges
	local C = newServer("C")
	C.abuse.Connect()
	check("S1 serveur C démarré en cours : les 2 boosts lus dans le MemoryStore", C.ids() == "Cash,Luck", C.ids())
	check("S2 serveur C : mêmes facteurs et mêmes fins (le temps qui reste)", C.boost("Luck").Factor == 5 and C.boost("Luck").EndsAt == t0 + 1260 and C.boost("Cash").Factor == 2 and C.boost("Cash").EndsAt == t0 + 601)
	check("S3 serveur C : effets et attributs posés", C.attr("LiveEventShelfLuck") == 5 and C.attr("LiveEventIncome") == 2 and C.attr(cfg.ListAttribute) == "Cash,Luck")
	check("S4 lecture par GetRangeAsync (toutes les clés)", STORE.ranges > before)
	for _, sub in BUS.subs do
		if sub.server == D then
			sub.server.down = false
		end
	end
	check("S5 serveur D : la relecture (Poll) rattrape les 2 boosts perdus", D.abuse.Poll() == true and D.ids() == "Cash,Luck" and D.boost("Luck").Factor == 5)
	check("S6 relecture sans nouveauté : rien ne change", D.abuse.Poll() == false)
	serverC = C
end

------------------------------------------------------------------------------
-- 5. Message falsifié ou d'un non-admin
------------------------------------------------------------------------------
do
	local refusedBefore = B.abuse.GetState().Counts.Refused
	local applied = B.abuse.Receive(startMessage(cfg, { By = STRANGER, Boost = "Cash", Factor = 5, Nonce = "forged" }))
	check("F1 message d'un non-admin : refusé, compté, rien ne change", applied == false and B.abuse.GetState().Counts.Refused == refusedBefore + 1 and B.boost("Cash").Factor == 2)
	applied = B.abuse.Receive(startMessage(cfg, { Factor = 1000, Nonce = "huge" }))
	check("F2 message hors bornes : refusé", applied == false and B.boost("Luck").Factor == 5)
	applied = B.abuse.Receive({ V = 2, Kind = "Stop", Nonce = "x", At = CLOCK.t, By = STRANGER })
	check("F3 arrêt d'un non-admin : refusé", applied == false and #B.active() == 2)
end

------------------------------------------------------------------------------
-- 6. Arrêt d'un seul boost
------------------------------------------------------------------------------
local E
CLOCK.t = t0 + 310
do
	local oldCash = nil
	for _, published in BUS.published do
		if published.data.Kind == "Start" and published.data.Boost == "Cash" then
			oldCash = deepcopy(published.data)
		end
	end
	local ok, msg = A.abuse.Command(adminA, cfg.StopOneId, nil, "Cash")
	check("O1 STOP d'un seul boost : réponse « Cash stopped on all servers »", ok == true and msg == "Cash stopped on all servers", msg)
	local all = true
	for _, s in { A, B, D, serverC } do
		all = all and s.boost("Cash") == nil and s.boost("Luck") ~= nil and s.boost("Luck").Factor == 5
	end
	check("O2 Cash arrêté sur A, B, C, D ; Luck continue partout", all)
	check("O3 effets : Income ×1, ShelfLuck ×5 gardé, liste « Luck »", A.attr("LiveEventIncome") == nil and A.events.Factor("Income") == 1 and A.attr("LiveEventShelfLuck") == 5 and A.attr(cfg.ListAttribute) == "Luck" and A.attr("AdminAbuseFactor_Cash") == nil and A.attr("AdminAbuseEndsAt_Cash") == nil)
	local stopEntry = STORE_MAP()["Boost_Cash"]
	check("O4 MemoryStore : Boost_Cash = l'arrêt de Cash", stopEntry ~= nil and stopEntry.value.Kind == "Stop" and stopEntry.value.Boost == "Cash")
	E = newServer("E")
	E.abuse.Connect()
	check("O5 serveur qui démarre après : Luck seul", E.ids() == "Luck", E.ids())
	check("O6 vieux Start de Cash reçu après l'arrêt (désordre) : ignoré", oldCash ~= nil and B.abuse.Receive(oldCash) == false and B.boost("Cash") == nil)
	local okNone = A.abuse.Command(adminA, cfg.StopOneId, nil, "Speed")
	check("O7 arrêt d'un boost qui ne tourne pas : sans erreur, rien ne change", okNone == true and A.ids() == "Luck")
	CLOCK.t = t0 + 315
	local okAgain, msgAgain = A.abuse.Command(adminA, "Cash", 3, "10")
	check("O8 Cash relancé après son arrêt : accepté partout", okAgain == true and not has(msgAgain, "replaces") and B.boost("Cash") ~= nil and B.boost("Cash").Factor == 3 and E.boost("Cash") ~= nil and E.attr("LiveEventIncome") == 3, msgAgain)
end

------------------------------------------------------------------------------
-- 7. Facteurs ×0.5 et ×100, durées tapées, quatre boosts à la fois
------------------------------------------------------------------------------
local tSpeed = t0 + 320
CLOCK.t = tSpeed
do
	local ok, msg = A.abuse.Command(adminA, "Speed", 0.5, "2.5")
	check("X1 Speed ×0.5 pendant 2,5 min : accepté (il ralentit)", ok == true and has(msg, "×0.5 SPEED") and has(msg, "2.5 min") and A.events.Factor("TrainingGain") == 0.5 and B.events.Factor("TrainingGain") == 0.5, msg)
	check("X1b fin = maintenant + 150 s", A.boost("Speed").EndsAt == tSpeed + 150)
	local ok2, msg2 = A.abuse.Command(adminA, "Trucks", 100, "1h30")
	check("X2 Trucks ×100 pendant 1h30 : accepté, délai ×0.01", ok2 == true and has(msg2, "×100 TRUCKS") and has(msg2, "1 h 30") and A.attr("LiveEventTruckDelay") == 0.01 and B.attr("LiveEventTruckDelay") == 0.01, msg2)
	check("X2b fin = maintenant + 5 400 s", A.boost("Trucks").EndsAt == tSpeed + 5400)
	check("X3 quatre boosts à la fois, partout", A.ids() == "Luck,Cash,Speed,Trucks" and serverC.ids() == "Luck,Cash,Speed,Trucks" and E.ids() == "Luck,Cash,Speed,Trucks", A.ids())
	local ok3 = A.abuse.Command(adminA, "Glass", 0.1, "45s")
	check("X4 Glass ×0.1 pendant 45 s : PV ×10, fin + 45 s", ok3 == true and A.attr("LiveEventWindowHealth") == 10 and near(A.boost("Glass").EndsAt, tSpeed + 45), A.attr("LiveEventWindowHealth"))
	A.abuse.Command(adminA, cfg.StopOneId, nil, "Glass")
end

------------------------------------------------------------------------------
-- 8. Fin à l'heure (un boost après l'autre)
------------------------------------------------------------------------------
CLOCK.t = tSpeed + 149
A.abuse.Step()
check("E1 une seconde avant la fin de Speed : toujours actif", A.boost("Speed") ~= nil)
CLOCK.t = tSpeed + 150
for _, s in { A, B, D, serverC, E } do
	s.abuse.Step()
end
check("E2 à l'heure : Speed fini sur tous les serveurs, les autres continuent", A.boost("Speed") == nil and B.boost("Speed") == nil and serverC.boost("Speed") == nil and E.boost("Speed") == nil and A.ids() == "Luck,Cash,Trucks", A.ids())
check("E3 attributs et effet de Speed retirés", A.attr("AdminAbuseFactor_Speed") == nil and A.attr("AdminAbuseEndsAt_Speed") == nil and A.events.Factor("TrainingGain") == 1 and A.attr("LiveEventTrainingGain") == nil)
check("E4 relecture après la fin : Speed ne repart pas", A.abuse.Poll() == false and A.boost("Speed") == nil)

------------------------------------------------------------------------------
-- 9. STOP ALL, messages dans le désordre
------------------------------------------------------------------------------
CLOCK.t = tSpeed + 160
do
	local oldLuck = nil
	for _, published in BUS.published do
		if published.data.Kind == "Start" and published.data.Boost == "Luck" then
			oldLuck = deepcopy(published.data)
		end
	end
	local okStop, msgStop = A.abuse.Command(adminA, cfg.StopId)
	check("P1 STOP ALL : réponse « all servers »", okStop == true and msgStop == M.Stopped, msgStop)
	local none = true
	for _, s in { A, B, D, serverC, E } do
		none = none and #s.active() == 0
	end
	check("P2 tout arrêté sur A, B, C, D, E", none)
	check("P3 effets et attributs retirés partout", A.attr("LiveEventShelfLuck") == nil and A.attr("LiveEventIncome") == nil and A.attr("LiveEventTruckDelay") == nil and A.attr(cfg.ListAttribute) == nil and A.attr(cfg.LuckAttribute) == nil and B.attr("LiveEventTruckDelay") == nil)
	local stopAll = STORE_MAP()["StopAll"]
	check("P4 MemoryStore : clé StopAll, expiration = 24 h + marge", stopAll ~= nil and stopAll.value.Kind == "Stop" and stopAll.value.Boost == nil and stopAll.expiration == 1440 * 60 + 120)
	local F = newServer("F")
	F.abuse.Connect()
	check("P5 serveur qui démarre après l'arrêt : rien (les Start gardés sont plus anciens)", #F.active() == 0)
	check("P6 vieux Start reçu après STOP ALL (désordre) : ignoré", oldLuck ~= nil and B.abuse.Receive(oldLuck) == false and #B.active() == 0)
	local okNone, msgNone = A.abuse.Command(adminA, cfg.StopId)
	check("P7 STOP ALL sans boost : envoyé quand même, sans erreur", okNone == true and msgNone == M.Stopped)
	CLOCK.t += 5
	local ok3 = A.abuse.Command(adminA, "Trucks", 4, "1")
	local G = newServer("G")
	G.abuse.Connect()
	check("P8 nouveau lancement après l'arrêt : accepté partout, et lu par un serveur neuf", ok3 == true and B.attr("LiveEventTruckDelay") == 0.25 and F.boost("Trucks") ~= nil and G.boost("Trucks") ~= nil)
	A.abuse.Command(adminA, cfg.StopId)
end

------------------------------------------------------------------------------
-- 10. Messages du format 1 (11/12) encore en vol
------------------------------------------------------------------------------
CLOCK.t += 5
do
	local start1 = { V = 1, Kind = "Start", Nonce = "v1-start", Boost = "Cash", Factor = 3, StartsAt = CLOCK.t, EndsAt = CLOCK.t + 600, By = IRONIX, ByName = "IRONIX01", Job = "old" }
	check("W1 Start du format 1 : compris et appliqué", B.abuse.Receive(start1) == true and B.boost("Cash") ~= nil and B.attr("LiveEventIncome") == 3)
	local refused = B.abuse.GetState().Counts.Refused
	local potions = { V = 1, Kind = "Start", Nonce = "v1-potions", Boost = "Potions", Factor = 3, StartsAt = CLOCK.t, EndsAt = CLOCK.t + 600, By = IRONIX, ByName = "IRONIX01" }
	local okCall, applied = pcall(B.abuse.Receive, potions)
	check("W2 Start Potions du format 1 : refusé sans erreur", okCall and applied == false and B.abuse.GetState().Counts.Refused == refused + 1)
	CLOCK.t += 1
	check("W3 Stop du format 1 : arrête tout", B.abuse.Receive({ V = 1, Kind = "Stop", Nonce = "v1-stop", At = CLOCK.t, By = IRONIX, ByName = "IRONIX01" }) == true and #B.active() == 0)
	CLOCK.t += 1
	local map = STORE.maps[cfg.StoreName]
	map[cfg.StoreKey] = { value = { V = 1, Kind = "Start", Nonce = "v1-store", Boost = "Speed", Factor = 2, StartsAt = CLOCK.t, EndsAt = CLOCK.t + 600, By = IRONIX, ByName = "IRONIX01" }, expires = CLOCK.t + 720, expiration = 720 }
	local H = newServer("H")
	H.abuse.Connect()
	check("W4 ancienne clé « Active » du format 1 relue par un serveur neuf", H.boost("Speed") ~= nil and H.attr("LiveEventTrainingGain") == 2)
	map[cfg.StoreKey] = nil
	H.abuse.Command(H.player(IRONIX, "IRONIX01"), cfg.StopId)
end

------------------------------------------------------------------------------
-- 11. Surcouche sur l'événement live (multipliée, pas remplacée)
------------------------------------------------------------------------------
CLOCK.t += 5
do
	local okLive = A.events.Launch("AdminAbuse", "banc")
	check("Q1 événement live AdminAbuse du samedi (Income ×2, TruckDelay ×0.25) lancé", okLive == true and A.events.Factor("Income") == 2)
	A.abuse.Command(adminA, "Cash", 3, "10")
	A.abuse.Command(adminA, "Luck", 2, "10")
	check("Q2 Cash ×3 par-dessus : Income ×6 (Factor et attribut)", A.events.Factor("Income") == 6 and A.attr("LiveEventIncome") == 6, A.events.Factor("Income"))
	check("Q3 Luck ×2 en même temps, TruckDelay de l'événement gardé", A.attr("LiveEventShelfLuck") == 2 and A.attr("LiveEventTruckDelay") == 0.25)
	A.abuse.Command(adminA, "Trucks", 2, "10")
	check("Q4 Trucks ×2 : délai ×0.25 × ×0.5 = ×0.125", A.attr("LiveEventTruckDelay") == 0.125, A.attr("LiveEventTruckDelay"))
	A.abuse.Command(adminA, cfg.StopId)
	check("Q5 boosts arrêtés : retour à l'événement live seul", A.events.Factor("Income") == 2 and A.attr("LiveEventIncome") == 2 and A.attr("LiveEventTruckDelay") == 0.25 and A.attr("LiveEventShelfLuck") == nil)
	A.events.Stop("banc")
	check("Q6 événement live arrêté : ×1", A.events.Factor("Income") == 1 and A.attr("LiveEventIncome") == nil)
	A.events.SetOverlay({ Income = 2, Hack = 5, ShelfLuck = 0 / 0, TrainingGain = -1 })
	check("Q7 SetOverlay : effets inconnus et facteurs faux ignorés", A.events.Factor("Income") == 2 and A.events.Factor("Hack") == 1 and A.events.Factor("ShelfLuck") == 1 and A.events.Factor("TrainingGain") == 1)
	A.events.SetOverlay(nil)
	check("Q8 SetOverlay(nil) : plus rien", A.events.Factor("Income") == 1 and A.attr("LiveEventIncome") == nil)
end

------------------------------------------------------------------------------
-- 12. Interrupteur coupé en cours, attribut des admins
------------------------------------------------------------------------------
CLOCK.t += 5
do
	A.abuse.Command(adminA, "Speed", 2, "20")
	CLOCK.t += 1
	A.abuse.Command(adminA, "Luck", 3, "20")
	check("I1 Speed ×2 et Luck ×3 lancés", A.events.Factor("TrainingGain") == 2 and B.events.Factor("TrainingGain") == 2 and B.attr("LiveEventShelfLuck") == 3)
	B.features.AdminAbuseDev = false
	B.abuse.Step()
	check("I2 interrupteur coupé sur B : tous les boosts retirés à son tour", #B.active() == 0 and B.events.Factor("TrainingGain") == 1 and B.attr("LiveEventShelfLuck") == nil)
	check("I3 interrupteur coupé : relecture et messages ignorés", B.abuse.Poll() == false and B.abuse.Receive(STORE_MAP()["Boost_Speed"].value) == false)
	B.features.AdminAbuseDev = true
	check("I4 rallumé sans republier : la relecture reprend les 2", B.abuse.Poll() == true and B.ids() == "Speed,Luck" and B.events.Factor("TrainingGain") == 2, B.ids())
	A.abuse.Step()
	check("I5 AdminAbuseOn posé sur l'admin de la liste seulement", adminA:GetAttribute(cfg.OnAttribute) == true and guestA:GetAttribute(cfg.OnAttribute) == nil)
	A.features.AdminAbuseDev = false
	A.abuse.Step()
	check("I6 interrupteur coupé : AdminAbuseOn retiré", adminA:GetAttribute(cfg.OnAttribute) == nil)
	A.features.AdminAbuseDev = true
	A.abuse.Step()
	A.abuse.Command(adminA, cfg.StopId)
end

------------------------------------------------------------------------------
-- 13. PROD (interrupteur AdminAbuse), Studio, pannes de MessagingService et du MemoryStore
------------------------------------------------------------------------------
CLOCK.t += 5
do
	local P = newServer("P", { dev = false }) -- PROD : AdminAbuseDev seul ne suffit pas
	local adminP = P.player(IRONIX, "IRONIX01")
	local ok = P.abuse.Command(adminP, "Luck", 2, "5")
	check("R1 PROD, AdminAbuse coupé : refusé", ok == false and P.abuse.IsOn() == false)
	P.features.AdminAbuse = true
	local ok2 = P.abuse.Command(adminP, "Luck", 2, "5")
	check("R2 PROD, AdminAbuse allumé : accepté", ok2 == true and P.boost("Luck") ~= nil)
	P.abuse.Command(adminP, cfg.StopId)
	local N = newServer("N", { dev = false, noProductIds = true })
	check("R3 sans Config/ProductIds : traité comme la PROD (coupé)", N.abuse.IsOn() == false)
	CLOCK.t += 1
	local S = newServer("S", { studio = true })
	local someone = S.player(STRANGER, "Player1")
	local okS = S.abuse.Command(someone, "Trucks", 5, "2")
	check("R4 Studio : tout le monde peut lancer (StudioEveryone)", okS == true and S.attr("LiveEventTruckDelay") == 0.2, S.attr("LiveEventTruckDelay"))
	check("R4b son message (expéditeur hors de la liste) refusé par les serveurs en ligne", #B.active() == 0)
	S.abuse.Command(someone, cfg.StopId)
	for _, s in { A, B, D, serverC } do
		s.abuse.Step()
	end
	CLOCK.t += 5
	BUS.fail = true
	local okF, msgF = A.abuse.Command(adminA, "Luck", 2, "5")
	check("R5 MessagingService en panne, MemoryStore bon : « all servers » (relecture)", okF == true and has(msgF, "all servers"), msgF)
	check("R6 l'autre serveur le prend à la relecture", #B.active() == 0 and B.abuse.Poll() == true and B.boost("Luck") ~= nil)
	CLOCK.t += 1
	local okOne, msgOne = A.abuse.Command(adminA, cfg.StopOneId, nil, "Luck")
	check("R7 arrêt d'un seul par la seule relecture aussi", okOne == true and msgOne == "Luck stopped on all servers" and B.abuse.Poll() == true and #B.active() == 0, msgOne)
	CLOCK.t += 5
	STORE.fail = true
	local okL, msgL = A.abuse.Command(adminA, "Luck", 2, "5")
	check("R8 les deux en panne : joué sur CE serveur seul, dit", okL == true and has(msgL, "THIS server only") and A.boost("Luck") ~= nil, msgL)
	check("R9 relecture en panne : sans erreur", A.abuse.Poll() == false)
	local okOneL, msgOneL = A.abuse.Command(adminA, cfg.StopOneId, nil, "Luck")
	check("R9b arrêt d'un seul en panne : sur CE serveur seul, dit", okOneL == true and has(msgOneL, "THIS server only") and A.boost("Luck") == nil, msgOneL)
	A.abuse.Command(adminA, "Cash", 2, "5")
	local okSL, msgSL = A.abuse.Command(adminA, cfg.StopId)
	check("R10 STOP ALL en panne : sur CE serveur seul, dit", okSL == true and has(msgSL, "THIS server only") and #A.active() == 0, msgSL)
	BUS.fail, STORE.fail = false, false
end

print(`banc adminabuse : {checks} vérification(s), {fails} échec(s)`)
