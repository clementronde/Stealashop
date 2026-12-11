-- Banc adminabuse (11/12) : admin abuse sur tous les serveurs. SOURCES et VERBOSE posés par run.sh.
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
local STORE = { maps = {}, fail = false }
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
	function server.active()
		return server.abuse.GetState().Active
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

-- Serveur A (DEV : AdminAbuseDev), connecté (abonné, première lecture)
local A = newServer("A")
local cfg = A.cfg
A.abuse.Connect()
local adminA = A.player(IRONIX, "IRONIX01")
local guestA = A.player(STRANGER, "Guest")

------------------------------------------------------------------------------
-- 1. Validation des messages reçus
------------------------------------------------------------------------------
do
	local V = A.abuse.Validate
	local t = CLOCK.t
	local ok = V(startMessage(cfg), t)
	check("V1 Start valide accepté", ok ~= nil and ok.Boost == "Luck" and ok.Factor == 3)
	check("V2 pas une table : refusé", V("hello", t) == nil and V(nil, t) == nil)
	check("V3 mauvaise version : refusé", V(startMessage(cfg, { V = 99 }), t) == nil)
	check("V4 sans nonce : refusé", V(startMessage(cfg, { Nonce = "" }), t) == nil and V(startMessage(cfg, { Nonce = 5 }), t) == nil)
	local bad, why = V(startMessage(cfg, { By = STRANGER }), t)
	check("V5 expéditeur pas dans Admin.UserIds : refusé", bad == nil and type(why) == "string", why)
	check("V6 expéditeur non entier ou texte : refusé", V(startMessage(cfg, { By = IRONIX + 0.5 }), t) == nil and V(startMessage(cfg, { By = "296770611" }), t) == nil)
	check("V7 charmentvideo accepté", V(startMessage(cfg, { By = CLEMENT }), t) ~= nil)
	check("V8 boost inconnu : refusé", V(startMessage(cfg, { Boost = "Godmode" }), t) == nil)
	check("V9 N sous MinFactor : refusé", V(startMessage(cfg, { Factor = 1 }), t) == nil)
	check("V10 N au-dessus du Max du boost : refusé", V(startMessage(cfg, { Factor = cfg.ById.Luck.Max + 0.1 }), t) == nil and V(startMessage(cfg, { Boost = "Cash", Factor = cfg.ById.Cash.Max + 1 }), t) == nil)
	check("V11 N NaN, infini ou texte : refusé", V(startMessage(cfg, { Factor = 0 / 0 }), t) == nil and V(startMessage(cfg, { Factor = math.huge }), t) == nil and V(startMessage(cfg, { Factor = "3" }), t) == nil)
	check("V12 durée au-delà de MaxMinutes : refusé", V(startMessage(cfg, { EndsAt = t + cfg.MaxMinutes * 60 + 60 }), t) == nil)
	check("V13 durée sous MinMinutes : refusé", V(startMessage(cfg, { EndsAt = t + 10 }), t) == nil)
	check("V14 bornes de durée acceptées (1 et 120 min)", V(startMessage(cfg, { EndsAt = t + 60 }), t) ~= nil and V(startMessage(cfg, { EndsAt = t + 120 * 60 }), t) ~= nil)
	check("V15 début dans le futur (au-delà de ClockSkew) : refusé", V(startMessage(cfg, { StartsAt = t + cfg.ClockSkew + 5, EndsAt = t + cfg.ClockSkew + 605 }), t) == nil)
	check("V16 début un peu en avance (dans ClockSkew) : accepté", V(startMessage(cfg, { StartsAt = t + 10, EndsAt = t + 610 }), t) ~= nil)
	check("V17 boost déjà fini : refusé", V(startMessage(cfg, { StartsAt = t - 700, EndsAt = t - 100 }), t) == nil)
	check("V18 serveur qui démarre en cours : accepté avec la même fin", (V(startMessage(cfg, { StartsAt = t - 300, EndsAt = t + 300 }), t) or {}).EndsAt == t + 300)
	local stop = V({ V = cfg.Version, Kind = "Stop", Nonce = "s1", At = t, By = IRONIX, ByName = "IRONIX01" }, t)
	check("V19 Stop valide accepté", stop ~= nil and stop.Kind == "Stop")
	check("V20 Stop daté du futur : refusé", V({ V = cfg.Version, Kind = "Stop", Nonce = "s1", At = t + 3600, By = IRONIX }, t) == nil)
	check("V21 sorte inconnue : refusé", V(startMessage(cfg, { Kind = "Boom" }), t) == nil)
	local named = V(startMessage(cfg, { ByName = "<b>" .. string.rep("x", 80) .. "</b>" }), t)
	check("V22 nom sans balises et coupé", named ~= nil and not string.find(named.ByName, "<", 1, true) and utf8.len(named.ByName) <= cfg.MaxTextLength, named and named.ByName)
	check("V23 champs inattendus pas recopiés", (V(startMessage(cfg, { Evil = "x" }), t) or {}).Evil == nil)
end

------------------------------------------------------------------------------
-- 2. Commande : interrupteur, admins, bornes
------------------------------------------------------------------------------
local M = cfg.Messages
do
	A.features.AdminAbuseDev = false
	local ok, msg = A.abuse.Command(adminA, "Luck", 3, "10")
	check("C1 interrupteur coupé : refusé, rien publié", ok == false and msg == M.Off and #BUS.published == 0, msg)
	A.features.AdminAbuseDev = true
	ok, msg = A.abuse.Command(guestA, "Luck", 3, "10")
	check("C2 admin hors de Admin.UserIds : refusé", ok == false and msg == M.NotListed and #BUS.published == 0, msg)
	ok, msg = A.abuse.Command(adminA, "Godmode", 3, "10")
	check("C3 boost inconnu : refusé", ok == false and msg == M.UnknownBoost, msg)
	ok = A.abuse.Command(adminA, "Luck", 1, "10")
	local ok2 = A.abuse.Command(adminA, "Luck", 11, "10")
	local ok3 = A.abuse.Command(adminA, "Luck", nil, "10")
	local ok4 = A.abuse.Command(adminA, "Cash", 6, "10")
	check("C4 N hors bornes ou absent : refusé", ok == false and ok2 == false and ok3 == false and ok4 == false)
	local results = {}
	for _, minutes in { "0", "121", "1.5", "abc", "", "-5" } do
		table.insert(results, (A.abuse.Command(adminA, "Luck", 3, minutes)))
	end
	table.insert(results, (A.abuse.Command(adminA, "Luck", 3, nil)))
	local allRefused = true
	for _, r in results do
		allRefused = allRefused and r == false
	end
	check("C5 durée hors bornes, fractionnaire ou illisible : refusé", allRefused)
	check("C6 aucun refus n'a rien publié ni posé", #BUS.published == 0 and A.active() == nil and A.attr(cfg.BoostAttribute) == nil)
end

------------------------------------------------------------------------------
-- 3. Lancement sur tous les serveurs
------------------------------------------------------------------------------
local B = newServer("B") -- démarré avant le lancement, abonné
B.abuse.Connect()
local D = newServer("D") -- abonné, mais son message va se perdre (voir 5)
D.abuse.Connect()
local t0 = CLOCK.t
do
	D.down = true -- ne reçoit rien du bus pendant ce lancement (message perdu)
	for _, sub in BUS.subs do
		if sub.server == D then
			sub.server.down = true
		end
	end
	local ok, msg = A.abuse.Command(adminA, "Luck", 2.96, "15")
	check("L1 lancé, message « all servers »", ok == true and string.find(msg, "all servers", 1, true) ~= nil, msg)
	local active = A.active()
	check("L2 N arrondi au dixième (2.96 → 3)", active ~= nil and active.Factor == 3, active and active.Factor)
	check("L3 fin = maintenant + 15 min", active ~= nil and active.EndsAt == t0 + 15 * 60)
	check("L4 attributs du Workspace posés", A.attr(cfg.BoostAttribute) == "Luck" and A.attr(cfg.FactorAttribute) == 3 and A.attr(cfg.EndsAtAttribute) == t0 + 900)
	check("L5 effet ShelfLuck ×3 (EventService.Factor et LiveEventShelfLuck)", A.events.Factor("ShelfLuck") == 3 and A.attr("LiveEventShelfLuck") == 3)
	check("L6 chance du boost seule (AdminAbuseShelfLuck) pour l'ouverture", A.attr(cfg.LuckAttribute) == 3)
	check("L7 autres effets inchangés", A.events.Factor("Income") == 1 and A.attr("LiveEventIncome") == nil)
	check("L8 un message publié sur le sujet AdminAbuse_v1", #BUS.published == 1 and BUS.published[1].topic == cfg.Topic and BUS.published[1].data.Kind == "Start")
	local entry = STORE.maps[cfg.StoreName] and STORE.maps[cfg.StoreName][cfg.StoreKey]
	check("L9 MemoryStore écrit, expiration = durée + StoreMargin", entry ~= nil and entry.value.Kind == "Start" and entry.expiration == 15 * 60 + cfg.StoreMargin, entry and entry.expiration)
	check("L10 écho du message sur le serveur d'origine ignoré (même nonce)", A.abuse.GetState().Counts.Applied == 1, A.abuse.GetState().Counts.Applied)
	local onB = B.active()
	check("L11 serveur B : même boost, même fin (MessagingService)", onB ~= nil and onB.Nonce == active.Nonce and onB.EndsAt == active.EndsAt and B.attr("LiveEventShelfLuck") == 3)
	check("L12 serveur D : message perdu, rien encore", D.active() == nil)
	local ok2, msg2 = A.abuse.Command(adminA, "Cash", 2, "5")
	check("L13 un seul à la fois : second lancement refusé", ok2 == false and string.find(msg2, "STOP ALL", 1, true) ~= nil, msg2)
	check("L14 second lancement : rien publié", #BUS.published == 1)
end

------------------------------------------------------------------------------
-- 4. Serveur qui démarre pendant le boost ; message perdu rattrapé
------------------------------------------------------------------------------
local serverC
CLOCK.t += 300
do
	local C = newServer("C")
	C.abuse.Connect()
	local onC = C.active()
	check("S1 serveur C démarré en cours : boost lu dans le MemoryStore", onC ~= nil and onC.Boost == "Luck" and onC.Factor == 3)
	check("S2 serveur C : même fin, donc le temps qui reste (10 min)", onC ~= nil and onC.EndsAt - CLOCK.t == 600, onC and onC.EndsAt - CLOCK.t)
	check("S3 serveur C : effets et bannière posés", C.attr("LiveEventShelfLuck") == 3 and C.attr(cfg.EndsAtAttribute) == t0 + 900)
	D.down = false
	check("S4 serveur D : relecture (Poll) rattrape le message perdu", D.abuse.Poll() == true and D.active() ~= nil and D.active().EndsAt == t0 + 900)
	check("S5 relecture d'un boost déjà en cours : rien ne change", D.abuse.Poll() == false)
	serverC = C
end

------------------------------------------------------------------------------
-- 5. Message falsifié ou d'un non-admin
------------------------------------------------------------------------------
do
	local before = B.active()
	local refusedBefore = B.abuse.GetState().Counts.Refused
	local applied = B.abuse.Receive(startMessage(cfg, { By = STRANGER, Boost = "Cash", Factor = 5, Nonce = "forged" }))
	check("F1 message d'un non-admin : refusé, compté, rien ne change", applied == false and B.abuse.GetState().Counts.Refused == refusedBefore + 1 and B.active().Nonce == before.Nonce)
	applied = B.abuse.Receive(startMessage(cfg, { Factor = 1000, Nonce = "huge" }))
	check("F2 message hors bornes : refusé", applied == false and B.active().Factor == 3)
	applied = B.abuse.Receive({ V = 1, Kind = "Stop", Nonce = "x", At = CLOCK.t, By = STRANGER })
	check("F3 arrêt d'un non-admin : refusé", applied == false and B.active() ~= nil)
end

------------------------------------------------------------------------------
-- 6. Fin à l'heure
------------------------------------------------------------------------------
CLOCK.t = t0 + 900 - 1
A.abuse.Step()
check("E1 une seconde avant la fin : toujours actif", A.active() ~= nil)
CLOCK.t = t0 + 900
for _, s in { A, B, D, serverC } do
	s.abuse.Step()
end
check("E2 à l'heure : fini sur tous les serveurs", A.active() == nil and B.active() == nil and D.active() == nil and serverC.active() == nil)
check("E3 attributs retirés", A.attr(cfg.BoostAttribute) == nil and A.attr(cfg.FactorAttribute) == nil and A.attr(cfg.EndsAtAttribute) == nil and A.attr(cfg.LuckAttribute) == nil)
check("E4 effets revenus à ×1", A.events.Factor("ShelfLuck") == 1 and A.attr("LiveEventShelfLuck") == nil and B.attr("LiveEventShelfLuck") == nil)
check("E5 relecture après la fin : rien ne repart", A.abuse.Poll() == false and A.active() == nil)

------------------------------------------------------------------------------
-- 7. STOP ALL, messages dans le désordre
------------------------------------------------------------------------------
CLOCK.t += 60
do
	local ok = A.abuse.Command(adminA, "Glass", 2, "30")
	check("P1 Weak glass ×2 lancé", ok == true and A.attr("LiveEventWindowHealth") == 0.5 and B.attr("LiveEventWindowHealth") == 0.5, A.attr("LiveEventWindowHealth"))
	local oldStart = deepcopy(BUS.published[#BUS.published].data)
	CLOCK.t += 30
	local okStop, msgStop = A.abuse.Command(adminA, cfg.StopId)
	check("P2 STOP ALL : réponse « all servers »", okStop == true and msgStop == M.Stopped, msgStop)
	check("P3 arrêté sur A, B, C et D", A.active() == nil and B.active() == nil and D.active() == nil and serverC.active() == nil)
	check("P4 effets retirés partout", A.attr("LiveEventWindowHealth") == nil and B.attr("LiveEventWindowHealth") == nil)
	check("P5 Stop gardé dans le MemoryStore", STORE.maps[cfg.StoreName][cfg.StoreKey].value.Kind == "Stop")
	local E = newServer("E")
	E.abuse.Connect()
	check("P6 serveur qui démarre après l'arrêt : rien", E.active() == nil)
	check("P7 vieux Start reçu après le Stop (désordre) : ignoré", B.abuse.Receive(oldStart) == false and B.active() == nil)
	local okNone, msgNone = A.abuse.Command(adminA, cfg.StopId)
	check("P8 STOP ALL sans boost : envoyé quand même, sans erreur", okNone == true and msgNone == M.Stopped)
	CLOCK.t += 5
	local ok3 = A.abuse.Command(adminA, "Trucks", 4, "1")
	check("P9 nouveau lancement après l'arrêt : accepté partout", ok3 == true and B.active() ~= nil and B.attr("LiveEventTruckDelay") == 0.25 and E.active() ~= nil)
	A.abuse.Command(adminA, cfg.StopId)
end

------------------------------------------------------------------------------
-- 8. Surcouche sur l'événement live (multipliée, pas remplacée)
------------------------------------------------------------------------------
CLOCK.t += 5
do
	local okLive = A.events.Launch("AdminAbuse", "banc")
	check("O1 événement live AdminAbuse du samedi (Income ×2) lancé", okLive == true and A.events.Factor("Income") == 2)
	A.abuse.Command(adminA, "Cash", 3, "10")
	check("O2 Cash ×3 par-dessus : Income ×6 (Factor et attribut)", A.events.Factor("Income") == 6 and A.attr("LiveEventIncome") == 6, A.events.Factor("Income"))
	check("O3 TruckDelay de l'événement live gardé", A.attr("LiveEventTruckDelay") == 0.25)
	A.abuse.Command(adminA, cfg.StopId)
	check("O4 boost arrêté : retour à l'événement live seul (×2)", A.events.Factor("Income") == 2 and A.attr("LiveEventIncome") == 2)
	A.events.Stop("banc")
	check("O5 événement live arrêté : ×1", A.events.Factor("Income") == 1 and A.attr("LiveEventIncome") == nil)
	A.events.SetOverlay({ Income = 2, Hack = 5, ShelfLuck = 0 / 0, TrainingGain = -1 })
	check("O6 SetOverlay : effets inconnus et facteurs faux ignorés", A.events.Factor("Income") == 2 and A.events.Factor("Hack") == 1 and A.events.Factor("ShelfLuck") == 1 and A.events.Factor("TrainingGain") == 1)
	A.events.SetOverlay(nil)
	check("O7 SetOverlay(nil) : plus rien", A.events.Factor("Income") == 1 and A.attr("LiveEventIncome") == nil)
end

------------------------------------------------------------------------------
-- 9. Interrupteur coupé en cours, attribut des admins
------------------------------------------------------------------------------
CLOCK.t += 5
do
	A.abuse.Command(adminA, "Speed", 2, "20")
	check("I1 Speed ×2 lancé (TrainingGain)", A.events.Factor("TrainingGain") == 2 and B.events.Factor("TrainingGain") == 2)
	B.features.AdminAbuseDev = false
	B.abuse.Step()
	check("I2 interrupteur coupé sur B : boost retiré à son tour", B.active() == nil and B.events.Factor("TrainingGain") == 1)
	check("I3 interrupteur coupé : relecture et messages ignorés", B.abuse.Poll() == false and B.abuse.Receive(STORE.maps[cfg.StoreName][cfg.StoreKey].value) == false)
	B.features.AdminAbuseDev = true
	check("I4 rallumé sans republier : la relecture le reprend", B.abuse.Poll() == true and B.events.Factor("TrainingGain") == 2)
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
-- 10. PROD (interrupteur AdminAbuse), Studio, pannes de MessagingService et du MemoryStore
------------------------------------------------------------------------------
CLOCK.t += 5
do
	local P = newServer("P", { dev = false }) -- PROD : AdminAbuseDev seul ne suffit pas
	local adminP = P.player(IRONIX, "IRONIX01")
	local ok = P.abuse.Command(adminP, "Luck", 2, "5")
	check("R1 PROD, AdminAbuse coupé : refusé", ok == false and P.abuse.IsOn() == false)
	P.features.AdminAbuse = true
	local ok2 = P.abuse.Command(adminP, "Luck", 2, "5")
	check("R2 PROD, AdminAbuse allumé : accepté", ok2 == true and P.active() ~= nil)
	P.abuse.Command(adminP, cfg.StopId)
	local N = newServer("N", { dev = false, noProductIds = true })
	check("R3 sans Config/ProductIds : traité comme la PROD (coupé)", N.abuse.IsOn() == false)
	local S = newServer("S", { studio = true })
	local someone = S.player(STRANGER, "Player1")
	local okS = S.abuse.Command(someone, "Potions", 5, "2")
	check("R4 Studio : tout le monde peut lancer (StudioEveryone)", okS == true and S.attr("LiveEventPotionDelay") == 0.2, S.attr("LiveEventPotionDelay"))
	check("R4b son message (expéditeur hors de la liste) refusé par les serveurs en ligne", B.active() == nil)
	S.abuse.Command(someone, cfg.StopId)
	for _, s in { A, B, D, serverC } do
		s.abuse.Step()
	end
	CLOCK.t += 5
	BUS.fail = true
	local okF, msgF = A.abuse.Command(adminA, "Luck", 2, "5")
	check("R5 MessagingService en panne, MemoryStore bon : « all servers » (relecture)", okF == true and string.find(msgF, "all servers", 1, true) ~= nil, msgF)
	check("R6 l'autre serveur le prend à la relecture", B.active() == nil and B.abuse.Poll() == true and B.active() ~= nil)
	A.abuse.Command(adminA, cfg.StopId)
	check("R7 arrêt par la seule relecture aussi", B.abuse.Poll() == true and B.active() == nil)
	CLOCK.t += 5
	STORE.fail = true
	local okL, msgL = A.abuse.Command(adminA, "Luck", 2, "5")
	check("R8 les deux en panne : joué sur CE serveur seul, dit", okL == true and string.find(msgL, "THIS server only", 1, true) ~= nil and A.active() ~= nil, msgL)
	check("R9 relecture en panne : sans erreur", A.abuse.Poll() == false)
	local okSL, msgSL = A.abuse.Command(adminA, cfg.StopId)
	check("R10 arrêt en panne : sur CE serveur seul, dit", okSL == true and string.find(msgSL, "THIS server only", 1, true) ~= nil and A.active() == nil, msgSL)
	BUS.fail, STORE.fail = false, false
end

------------------------------------------------------------------------------
-- 11. Config/AdminAbuse
------------------------------------------------------------------------------
do
	local ids = {}
	for _, boost in cfg.Boosts do
		table.insert(ids, boost.Id)
		check(`K1 {boost.Id} : effet connu de LiveEvents`, table.find({ "Income", "ShelfLuck", "TruckDelay", "PotionDelay", "WindowHealth", "TrainingGain" }, boost.Effect) ~= nil)
	end
	check("K2 six boosts : Luck, Cash, Speed, Glass, Trucks, Potions", table.concat(ids, ",") == "Luck,Cash,Speed,Glass,Trucks,Potions", table.concat(ids, ","))
	check("K3 préréglages ×2 ×3 ×5", table.concat(cfg.Presets, ",") == "2,3,5")
	check("K4 durée 1 à 120 min, 15 par défaut", cfg.MinMinutes == 1 and cfg.MaxMinutes == 120 and cfg.DefaultMinutes == 15)
	check("K5 StopId jamais un boost", cfg.ById[cfg.StopId] == nil)
	check("K6 textes : « ×3 LUCK », « ×2.5 »", string.format(cfg.ById.Luck.Short, cfg.FactorText(3)) == "×3 LUCK" and cfg.FactorText(2.5) == "×2.5")
	check("K7 boost inversé : Glass ×4 = PV ×0.25", cfg.EffectsOf(cfg.ById.Glass, 4).WindowHealth == 0.25)
	check("K8 Config gelée", table.isfrozen(cfg) and table.isfrozen(cfg.Boosts))
end

print(`banc adminabuse : {checks} vérification(s), {fails} échec(s)`)
