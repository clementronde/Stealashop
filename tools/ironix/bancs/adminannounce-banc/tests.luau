-- Banc adminannounce (11/12, Cantin) : annonces des admins à tous les serveurs. SOURCES, VERBOSE et MAX_LITERAL_ORDER
-- posés par run.sh. Plusieurs faux serveurs (chacun son Workspace, ses Players, ses modules chargés) partagent un faux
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
	local server = { name = name, logs = {}, fired = {} }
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
	server.features = { AdminAnnounce = opts.prod == true, AdminAnnounceDev = true, AdminAbuseDev = true, AnnounceResubscribeDev = opts.resub == true }
	local fakes = {
		Admin = { UserIds = { IRONIX, CLEMENT }, StudioEveryone = true },
		Features = server.features,
		ProductIds = { IsDev = opts.dev ~= false },
		Net = { Server = { AdminAnnouncement = { FireAll = function(_self, text, seconds)
			table.insert(server.fired, { text = text, seconds = seconds })
		end } } },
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

-- Serveurs A et B (DEV : AdminAnnounceDev), abonnés.
local A = newServer("A")
local B = newServer("B")
local cfg = A.cfg
local M = cfg.Messages
A.svc.Connect()
B.svc.Connect()
local adminA = A.player(IRONIX, "IRONIX01")
local clementA = A.player(CLEMENT, "charmentvideo")
local guestA = A.player(STRANGER, "Guest")

------------------------------------------------------------------------------
-- 1. Config
------------------------------------------------------------------------------
do
	check("K1 150 caractères, 3 à 120 s (12/12), 8 par défaut", cfg.MinLength == 1 and cfg.MaxLength == 150 and cfg.MinSeconds == 3 and cfg.MaxSeconds == 120 and cfg.DefaultSeconds == 8)
	check("K2 une annonce / 10 s par admin", cfg.Cooldown == 10)
	check("K3 sujet à part de l'admin abuse", cfg.Topic ~= "" and cfg.Topic ~= "AdminAbuse_v1", cfg.Topic)
	check("K4 écran UI_Announcement", cfg.Screen == "UI_Announcement")
	check("K5 Config gelée", table.isfrozen(cfg) and table.isfrozen(cfg.Messages))
	check("K6 remote AdminAnnounce assez long (4 octets × MaxLength ≤ 600)", 4 * cfg.MaxLength <= 600)
end

------------------------------------------------------------------------------
-- 2. Nettoyage
------------------------------------------------------------------------------
do
	local C = A.svc.Clean
	check("N1 retours à la ligne et tabulations en espaces", C("Hello\nworld\t!") == "Hello world !", C("Hello\nworld\t!"))
	check("N2 balises < > retirées", C("<b>Hi</b>") == "bHi/b", C("<b>Hi</b>"))
	check("N3 espaces en trop retirés", C("   a    b   ") == "a b")
	check("N4 pas du texte ou pas de l'UTF-8 : nil", C(nil) == nil and C(5) == nil and C("\255\254") == nil)
	check("N5 accents gardés", C("Événement ×2 é") == "Événement ×2 é")
end

------------------------------------------------------------------------------
-- 3. Validation des messages reçus
------------------------------------------------------------------------------
do
	local V = A.svc.Validate
	local t = CLOCK.t
	local ok = V(message(cfg), t)
	check("V1 message valide accepté", ok ~= nil and ok.Text == "Double cash in 5 minutes!" and ok.Seconds == 8)
	check("V2 pas une table : refusé", V("hello", t) == nil and V(nil, t) == nil)
	check("V3 mauvaise version : refusé", V(message(cfg, { V = 99 }), t) == nil)
	check("V4 sorte inconnue : refusé", V(message(cfg, { Kind = "Start" }), t) == nil)
	check("V5 sans nonce : refusé", V(message(cfg, { Nonce = "" }), t) == nil and V(message(cfg, { Nonce = 5 }), t) == nil)
	local bad, why = V(message(cfg, { By = STRANGER }), t)
	check("V6 expéditeur pas dans Admin.UserIds : refusé", bad == nil and type(why) == "string", why)
	check("V7 expéditeur non entier ou texte : refusé", V(message(cfg, { By = IRONIX + 0.5 }), t) == nil and V(message(cfg, { By = "296770611" }), t) == nil)
	check("V8 charmentvideo accepté", V(message(cfg, { By = CLEMENT }), t) ~= nil)
	check("V9 texte vide ou blanc : refusé", V(message(cfg, { Text = "" }), t) == nil and V(message(cfg, { Text = "   " }), t) == nil)
	check("V10 texte de 151 caractères : refusé", V(message(cfg, { Text = string.rep("a", 151) }), t) == nil)
	check("V11 150 caractères accentués (300 octets) : accepté", V(message(cfg, { Text = string.rep("é", 150) }), t) ~= nil)
	check("V12 texte pas une chaîne : refusé", V(message(cfg, { Text = 12 }), t) == nil)
	check("V13 durée hors bornes ou non entière : refusé", V(message(cfg, { Seconds = 2 }), t) == nil and V(message(cfg, { Seconds = 121 }), t) == nil and V(message(cfg, { Seconds = 5.5 }), t) == nil and V(message(cfg, { Seconds = 0 / 0 }), t) == nil)
	check("V13b 12/12 : 31, 60 et 120 s acceptées", V(message(cfg, { Seconds = 31 }), t) ~= nil and V(message(cfg, { Seconds = 60 }), t) ~= nil and (V(message(cfg, { Seconds = 120 }), t) or {}).Seconds == 120)
	check("V14 envoi daté du futur (au-delà de ClockSkew) : refusé", V(message(cfg, { SentAt = t + cfg.ClockSkew + 5 }), t) == nil)
	check("V15 envoi un peu en avance (dans ClockSkew) : accepté", V(message(cfg, { SentAt = t + 10 }), t) ~= nil)
	check("V16 annonce déjà finie : refusée", V(message(cfg, { SentAt = t - 9, Seconds = 8 }), t) == nil)
	check("V17 heure absente : refusée", V(message(cfg, { SentAt = "now" }), t) == nil)
	local clean = V(message(cfg, { Text = "<font size='99'>Hi</font>\n!", ByName = "<b>" .. string.rep("x", 80) }), t)
	check("V18 texte et nom nettoyés", clean ~= nil and not string.find(clean.Text, "<", 1, true) and not string.find(clean.Text, "\n", 1, true) and not string.find(clean.ByName, "<", 1, true), clean and clean.Text)
	check("V19 champs inattendus pas recopiés", (V(message(cfg, { Evil = "x" }), t) or {}).Evil == nil)
end

------------------------------------------------------------------------------
-- 4. Commande : interrupteur, admins, bornes (rien filtré, rien publié, rien montré)
------------------------------------------------------------------------------
do
	A.features.AdminAnnounceDev = false
	local ok, msg = A.svc.Command(adminA, "Hello", 8)
	check("C1 interrupteur coupé : refusé", ok == false and msg == M.Off, msg)
	A.features.AdminAnnounceDev = true
	ok, msg = A.svc.Command(guestA, "Hello", 8)
	check("C2 joueur hors de Admin.UserIds : refusé", ok == false and msg == M.NotListed, msg)
	local lengthMsg = string.format(M.BadLength, cfg.MinLength, cfg.MaxLength)
	ok, msg = A.svc.Command(adminA, "", 8)
	local ok2, msg2 = A.svc.Command(adminA, "    ", 8)
	local ok3, msg3 = A.svc.Command(adminA, string.rep("a", 151), 8)
	local ok4 = A.svc.Command(adminA, nil, 8)
	check("C3 texte vide, blanc, trop long ou absent : refusé", ok == false and ok2 == false and ok3 == false and ok4 == false and msg == lengthMsg and msg2 == lengthMsg and msg3 == lengthMsg, msg3)
	local results = {}
	for _, seconds in { 2, 121, 3.5, 0 / 0, math.huge, -1 } do
		table.insert(results, tostring((A.svc.Command(adminA, "Hello", seconds))))
	end
	check("C4 durée hors bornes ou non entière : refusé", table.concat(results, ",") == "false,false,false,false,false,false", table.concat(results, ","))
	ok, msg = A.svc.Command(adminA, "Hello", 2)
	check("C5 message des bornes de durée", msg == string.format(M.BadSeconds, cfg.MinSeconds, cfg.MaxSeconds), msg)
	check("C6 aucun refus n'a appelé le filtre, publié ni montré", #FILTER.calls == 0 and #topic(cfg) == 0 and #A.fired == 0, #FILTER.calls)
	A.features.AdminAnnounceDev = false
	A.features.AdminAnnounce = true
	check("C7 interrupteur PROD seul : allumé", A.svc.IsOn())
	A.features.AdminAnnounce = false
	A.features.AdminAnnounceDev = true
end

------------------------------------------------------------------------------
-- 5. Filtre obligatoire
------------------------------------------------------------------------------
do
	FILTER.fail = true
	local ok, msg = A.svc.Command(adminA, "Hello everyone", 8)
	check("F1 filtre en erreur : refusé avec message", ok == false and msg == M.FilterFailed, msg)
	check("F2 filtre appelé avec le texte, l'admin et PublicChat", #FILTER.calls == 1 and FILTER.calls[1].text == "Hello everyone" and FILTER.calls[1].userId == IRONIX and FILTER.calls[1].context == "PublicChat")
	check("F3 filtre en erreur : rien publié, rien montré", #topic(cfg) == 0 and #A.fired == 0 and #B.fired == 0)
	FILTER.fail = false
	FILTER.replace = "badword"
	ok, msg = A.svc.Command(adminA, "Hello badword", nil)
	check("F4 filtre en erreur : la limite d'envoi n'a pas compté", ok == true, msg)
	check("F5 GetNonChatStringForBroadcastAsync appelé", FILTER.calls[#FILTER.calls].broadcast == true)
	check("F6 texte filtré envoyé (jamais l'original)", #topic(cfg) == 1 and topic(cfg)[1].data.Text == "Hello #######", #topic(cfg) > 0 and topic(cfg)[1].data.Text)
	check("F7 réponse : mots filtrés signalés", msg == string.format(M.SentFiltered, cfg.DefaultSeconds), msg)
	check("F8 durée absente : DefaultSeconds", topic(cfg)[1].data.Seconds == cfg.DefaultSeconds)
	FILTER.replace = nil
end

------------------------------------------------------------------------------
-- 6. Tous les serveurs
------------------------------------------------------------------------------
do
	local sent = topic(cfg)[1].data
	check("S1 message publié : version, sorte, expéditeur, heure", sent.V == cfg.Version and sent.Kind == "Announce" and sent.By == IRONIX and sent.ByName == "IRONIX01" and sent.SentAt == CLOCK.t and sent.Job == "job-A")
	check("S2 serveur d'envoi : montré une seule fois (son propre message revient)", #A.fired == 1 and A.fired[1].text == "Hello #######" and A.fired[1].seconds == cfg.DefaultSeconds, #A.fired)
	check("S3 autre serveur : montré à tous ses joueurs", #B.fired == 1 and B.fired[1].text == "Hello #######", #B.fired)
	local before = #B.fired
	B.svc.Receive(deepcopy(sent))
	check("S4 même message reçu deux fois : montré une fois", #B.fired == before)
	CLOCK.t += 3
	check("S5 message en retard : temps qui reste seulement", B.svc.Receive(message(cfg, { Nonce = "late", SentAt = CLOCK.t - 3, Seconds = 8 })) and B.fired[#B.fired].seconds == 5, B.fired[#B.fired].seconds)
	before = #B.fired
	check("S6 message d'un non-admin : refusé, rien montré", B.svc.Receive(message(cfg, { Nonce = "evil", By = STRANGER })) == false and #B.fired == before)
	check("S7 message mal formé : refusé, rien montré", B.svc.Receive({ V = 1, Kind = "Announce" }) == false and B.svc.Receive("x") == false and #B.fired == before)
	check("S8 refus comptés", B.svc.GetState().Counts.Refused >= 3, B.svc.GetState().Counts.Refused)
	B.features.AdminAnnounceDev = false
	check("S9 interrupteur coupé sur le serveur qui reçoit : rien montré", B.svc.Receive(message(cfg, { Nonce = "off" })) == false and #B.fired == before)
	B.features.AdminAnnounceDev = true
	-- V0 : pas de rattrapage. Un serveur qui démarre après l'envoi ne montre rien.
	local C = newServer("C")
	C.svc.Connect()
	check("S10 serveur démarré après l'envoi : rien montré (pas de rattrapage)", #C.fired == 0)
	local s = A.svc.GetState()
	check("S11 GetState : dernière annonce et compteurs", s.Last ~= nil and s.Last.Text == "Hello #######" and s.Counts.Sent == 1, s.Counts.Sent)
end

------------------------------------------------------------------------------
-- 7. Limite d'envoi (1 / 10 s par admin)
------------------------------------------------------------------------------
do
	local published = #topic(cfg)
	CLOCK.c += 2
	local ok, msg = A.svc.Command(adminA, "Second one", 5)
	check("L1 deuxième annonce 2 s après : refusée", ok == false and msg == string.format(M.Cooldown, 8), msg)
	check("L2 refus de la limite : rien filtré de plus, rien publié", #topic(cfg) == published)
	ok, msg = A.svc.Command(clementA, "From Clement", 5)
	check("L3 un autre admin n'est pas bloqué", ok == true and #topic(cfg) == published + 1, msg)
	CLOCK.c += 8
	ok, msg = A.svc.Command(adminA, "Second one", 5)
	check("L4 10 s après : acceptée", ok == true and msg == string.format(M.Sent, 5), msg)
	check("L5 la nouvelle remplace l'ancienne (envoyée tout de suite)", B.fired[#B.fired].text == "Second one")
end

------------------------------------------------------------------------------
-- 8. MessagingService en erreur : ce serveur seul
------------------------------------------------------------------------------
do
	CLOCK.c += 20
	BUS.fail = true
	local firedB = #B.fired
	local ok, msg = A.svc.Command(adminA, "Local only", 4)
	check("P1 publication ratée : montré sur ce serveur, réponse « THIS server only »", ok == true and string.find(msg, "THIS server only", 1, true) ~= nil and A.fired[#A.fired].text == "Local only", msg)
	check("P2 publication ratée : rien chez les autres", #B.fired == firedB)
	BUS.fail = false
end

------------------------------------------------------------------------------
-- 9. Attribut des admins (onglet du panneau)
------------------------------------------------------------------------------
do
	A.svc.Step()
	check("T1 admin de la liste : AdminAnnounceOn", adminA:GetAttribute(cfg.OnAttribute) == true and clementA:GetAttribute(cfg.OnAttribute) == true)
	check("T2 autre joueur : pas d'attribut", guestA:GetAttribute(cfg.OnAttribute) == nil)
	A.features.AdminAnnounceDev = false
	A.svc.Step()
	check("T3 interrupteur coupé : attribut retiré", adminA:GetAttribute(cfg.OnAttribute) == nil)
	A.features.AdminAnnounceDev = true
	A.svc.Step()
	local P = newServer("P", { dev = false })
	P.svc.Step()
	local adminP = P.player(IRONIX, "IRONIX01")
	P.svc.Step()
	check("T4 jeu PROD avec la seule variante Dev : éteint", P.svc.IsOn() == false and adminP:GetAttribute(cfg.OnAttribute) == nil)
	P.features.AdminAnnounce = true
	P.svc.Step()
	check("T5 jeu PROD, AdminAnnounce = true : allumé", P.svc.IsOn() and adminP:GetAttribute(cfg.OnAttribute) == true)
	local S = newServer("S", { studio = true })
	local guestS = S.player(STRANGER, "Guest")
	S.svc.Step()
	check("T6 Studio : tout le monde admin (Admin.StudioEveryone)", guestS:GetAttribute(cfg.OnAttribute) == true)
end

------------------------------------------------------------------------------
-- 10. Bandeau client : au-dessus de toutes les UI
------------------------------------------------------------------------------
do
	check("D1 DisplayOrder de Config au-dessus de tous les DisplayOrder écrits dans le code (" .. tostring(MAX_LITERAL_ORDER) .. ")", type(MAX_LITERAL_ORDER) == "number" and cfg.DisplayOrder > MAX_LITERAL_ORDER, cfg.DisplayOrder)
	check("D2 au-dessus de UI_Loading (1000)", cfg.DisplayOrder > 1000)
	-- Contrôleur client chargé avec un faux PlayerGui.
	local RS = node("Folder", "ReplicatedStorage")
	local SharedF = node("Folder", "Shared", RS)
	local ConfigF = node("Folder", "Config", SharedF)
	node("ModuleScript", "AdminAnnounce", ConfigF)
	node("ModuleScript", "DeepFreeze", ConfigF)
	local ContractF = node("Folder", "Contract", SharedF)
	node("ModuleScript", "Find", ContractF)
	function Node:WaitForChild(n)
		return assert(self:FindFirstChild(n), n)
	end
	local localPlayer = node("Player", "Me")
	local services = {
		Players = { LocalPlayer = localPlayer },
		ReplicatedStorage = RS,
		TweenService = {},
	}
	local game = {}
	function game:GetService(n)
		return assert(services[n], n)
	end
	local cache = {}
	local function req(m)
		if cache[m] then
			return cache[m]
		end
		local value
		if m.Name == "Find" then
			value = { path = function()
				return nil
			end }
		else
			local path = if m.Name == "AdminAnnounce" then PATHS.AdminAnnounce else PATHS.DeepFreeze
			local fn = assert(loadstring(SOURCES[path], "=" .. m.Name))
			setfenv(fn, setmetatable({ script = m, require = req }, { __index = _G }))
			value = fn()
		end
		cache[m] = value
		return value
	end
	local fn = assert(loadstring(assert(SOURCES["src/client/Controllers/AdminAnnouncementController.luau"]), "=AdminAnnouncementController"))
	setfenv(fn, setmetatable({ game = game, require = req, script = node("ModuleScript", "AdminAnnouncementController"), Enum = FakeEnum }, { __index = _G }))
	local controller = fn()
	local playerGui = node("PlayerGui", "PlayerGui")
	local function screen(n, order)
		local g = node("ScreenGui", n, playerGui)
		g.DisplayOrder = order
		return g
	end
	screen("UI_HUD", 0)
	screen("UI_Notify", 15)
	screen("UI_Drag", 100)
	local loading = screen("UI_Loading", 1000)
	check("D3 TopOrder : au-dessus des écrans du jeu", controller.TopOrder(playerGui) == cfg.DisplayOrder, controller.TopOrder(playerGui))
	-- 17/12 : Config à 10000 (au-dessus du film V29, 9900) ; l'écran « plus haut » du test passe de 1500 à 15000 (copie .avant-ordre10000).
	local tall = screen("UI_ClementTall", 15000)
	check("D4 écran de Clément réglé plus haut : passé dessus", controller.TopOrder(playerGui) == 15001, controller.TopOrder(playerGui))
	check("D5 le bandeau lui-même ne compte pas", controller.TopOrder(playerGui, tall) == cfg.DisplayOrder, controller.TopOrder(playerGui, tall))
	node("Frame", "NotAScreen", playerGui).DisplayOrder = 5000
	check("D6 seuls les ScreenGui comptent", controller.TopOrder(playerGui, tall) == cfg.DisplayOrder)
	check("D7 GetState avant toute annonce", controller.GetState().Count == 0 and controller.GetState().Shown == nil)
	local _ = loading
end

------------------------------------------------------------------------------
-- 10. Audit 13/12 (EV7, Features.AnnounceResubscribe) : abonnement raté au démarrage, relancé toutes les 60 s
------------------------------------------------------------------------------
do
	local function subsOf(server)
		local n = 0
		for _, sub in BUS.subs do
			if sub.server == server then
				n += 1
			end
		end
		return n
	end
	-- AdminAnnounceService : variante Dev allumée (jeu DEV) ou coupée
	for _, resub in { true, false } do
		local tag = if resub then "R" else "Q"
		BUS.subFail = true
		local S = newServer("S" .. tag, { resub = resub })
		S.svc.Connect()
		check(tag .. "1 abonnement raté : aucun abonnement", subsOf(S) == 0)
		runTasks(59)
		check(tag .. "2 avant 60 s : pas de nouvel essai", subsOf(S) == 0)
		runTasks(2)
		check(tag .. "3 60 s : " .. (if resub then "nouvel essai raté, toujours aucun abonnement" else "rien (interrupteur coupé : comme avant)"), subsOf(S) == 0)
		BUS.subFail = false
		runTasks(60)
		if resub then
			check(tag .. "4 l'abonnement passe : un abonnement", subsOf(S) == 1)
			runTasks(300)
			check(tag .. "5 plus d'essai ensuite : toujours un seul", subsOf(S) == 1)
			local before = #S.fired
			local sender = newServer("T", { resub = true })
			sender.svc.Connect()
			local okSend = sender.svc.Command(sender.player(IRONIX, "IRONIX01"), "Retry works", 4)
			check(tag .. "6 une annonce d'un autre serveur est reçue par le serveur rétabli", okSend == true and S.fired[#S.fired] ~= nil and S.fired[#S.fired].text == "Retry works" and #S.fired == before + 1)
		else
			check(tag .. "4 coupé : jamais d'abonnement", subsOf(S) == 0)
		end
		BUS.subFail = false
	end
	-- CrossServerAnnounce : même règle (SecuredTier.On faux, comme Features[name] ou Features[name .. "Dev"])
	local function newCross(resub)
		local server = { name = "X" .. tostring(resub) }
		local fakes = {
			SecuredCard = { Cross = { Topic = "CrossTopic" } },
			SecuredTier = { On = function(name)
				return name == "CrossServerAnnounce" or (name == "AnnounceResubscribe" and resub)
			end },
			CarryService = { OnCarryEnded = function() end },
		}
		local proxy
		proxy = function(n)
			return setmetatable({ Name = n }, { __index = function(_, key)
				if key == "WaitForChild" or key == "FindChild" then
					return function(_self, child)
						return proxy(child)
					end
				end
				return nil
			end })
		end
		local game = { JobId = "job-cross" }
		function game:GetService(n)
			if n == "MessagingService" then
				return messagingFor(server)
			end
			if n == "ReplicatedStorage" then
				return proxy("ReplicatedStorage")
			end
			return { GetPlayers = function() return {} end }
		end
		local env = setmetatable({
			game = game,
			script = { Parent = proxy("Services") },
			require = function(m)
				return fakes[m.Name] or {}
			end,
			task = TASKLIB,
			os = fakeOs,
			print = function() end,
			warn = function() end,
		}, { __index = _G })
		local fn = assert(loadstring(assert(SOURCES["src/server/Services/CrossServerAnnounce.luau"]), "=CrossServerAnnounce"))
		setfenv(fn, env)
		return fn(), server
	end
	for _, resub in { true, false } do
		local tag = if resub then "CR" else "CQ"
		BUS.subFail = true
		local cross, server = newCross(resub)
		cross.Start()
		check(tag .. "1 abonnement raté : aucun abonnement", subsOf(server) == 0)
		BUS.subFail = false
		runTasks(61)
		check(tag .. "2 " .. (if resub then "60 s après, le serveur est abonné" else "coupé : jamais abonné (comme avant)"), subsOf(server) == (if resub then 1 else 0))
		runTasks(300)
		check(tag .. "3 un seul abonnement au plus", subsOf(server) == (if resub then 1 else 0))
	end
	BUS.subFail = false
end

------------------------------------------------------------------------------
-- 11. L-895 : longueur permise à l'envoi (Features.AdminAnnounceBig / AdminAnnounceBigDev : 70 ; coupé : 150, comme avant)
------------------------------------------------------------------------------
do
	A.features.AdminAnnounce = false
	A.features.AdminAnnounceDev = true
	local bigMsg = string.format(M.BadLength, cfg.MinLength, cfg.MaxLengthBig)
	local oldMsg = string.format(M.BadLength, cfg.MinLength, cfg.MaxLength)
	check("L1 Config : MaxLengthBig = 70, MaxLength = 150", cfg.MaxLengthBig == 70 and cfg.MaxLength == 150)
	A.features.AdminAnnounceBig = false
	A.features.AdminAnnounceBigDev = false
	local _, msg = A.svc.Command(adminA, string.rep("a", 71), 8)
	check("L2 coupé : 71 signes pas refusés pour la longueur", msg ~= oldMsg and msg ~= bigMsg, msg)
	_, msg = A.svc.Command(adminA, string.rep("a", 151), 8)
	check("L3 coupé : 151 signes refusés (150)", msg == oldMsg, msg)
	check("L4 coupé : MaxLength() = 150", A.svc.MaxLength() == 150)
	A.features.AdminAnnounceBigDev = true
	_, msg = A.svc.Command(adminA, string.rep("a", 71), 8)
	check("L5 allumé (DEV) : 71 signes refusés avec la borne 70", msg == bigMsg, msg)
	_, msg = A.svc.Command(adminA, string.rep("a", 70), 8)
	check("L6 allumé : 70 signes pas refusés pour la longueur", msg ~= bigMsg and msg ~= oldMsg, msg)
	check("L7 allumé : MaxLength() = 70", A.svc.MaxLength() == 70)
	A.features.AdminAnnounceBigDev = false
	A.features.AdminAnnounceBig = nil
	A.features.AdminAnnounce = false
end

print(`banc adminannounce : {checks} vérification(s), {fails} échec(s)`)
