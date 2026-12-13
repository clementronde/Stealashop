-- Banc adminv5, partie B (L-856) : portée THIS SERVER de l'admin abuse et des annonces. SOURCES et VERBOSE posés par run.sh.
-- Plusieurs faux serveurs (chacun son Workspace, ses Players, ses modules chargés) partagent un faux MessagingService (BUS,
-- livraison immédiate, à soi aussi), un faux MemoryStore (STORE) et une horloge (CLOCK). Vrais Config/Admin, Config/AdminAbuse,
-- Config/AdminAnnounce, AdminAbuseService, AdminAnnounceService, EventService. Attentes en littéraux.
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
function Node:IsA(c)
	return self.ClassName == c
end

local CLOCK = { t = 1000000 }
local BUS = { subs = {}, published = {} }
local STORE = { maps = {} }
local FAKE_ENUM = { SortDirection = { Ascending = "Ascending" }, TextFilterContext = { PublicChat = "PublicChat" } }
local guidCount = 0
local FAKE_OS = setmetatable({ clock = function()
	return CLOCK.t
end }, { __index = os })

local function messagingFor(server)
	local service = {}
	function service:PublishAsync(topic, data)
		table.insert(BUS.published, { topic = topic, data = deepcopy(data), from = server.name })
		for _, sub in table.clone(BUS.subs) do
			if sub.topic == topic then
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
	STORE.maps[name] = STORE.maps[name] or {}
	local entries = STORE.maps[name]
	local map = {}
	function map:SetAsync(key, value, expiration)
		entries[key] = { value = deepcopy(value), expires = CLOCK.t + expiration }
		return true
	end
	function map:GetRangeAsync(_direction, count)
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

local textService = {}
function textService:FilterStringAsync(text)
	return { GetNonChatStringForBroadcastAsync = function()
		return text
	end }
end

local IRONIX, STRANGER = 296770611, 4242
local PATHS = {
	Admin = "src/shared/Config/Admin.luau",
	AdminAbuse = "src/shared/Config/AdminAbuse.luau",
	AdminAnnounce = "src/shared/Config/AdminAnnounce.luau",
	LiveEvents = "src/shared/Config/LiveEvents.luau",
	DeepFreeze = "src/shared/Config/DeepFreeze.luau",
	AdminAbuseService = "src/server/Services/AdminAbuseService.luau",
	AdminAnnounceService = "src/server/Services/AdminAnnounceService.luau",
	EventService = "src/server/Services/EventService.luau",
	Titles = "src/shared/Config/Titles.luau",
	PlayerTitleService = "src/server/Services/PlayerTitleService.luau",
}

local function newServer(name)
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
	for _, n in { "Admin", "AdminAbuse", "AdminAnnounce", "Features", "LiveEvents", "DeepFreeze", "ProductIds" } do
		node("ModuleScript", n, ConfigF)
	end
	local NetF = node("Folder", "Net", SharedF)
	node("ModuleScript", "Net", NetF)
	local ServicesF = node("Folder", "Services")
	for _, n in { "AdminAbuseService", "AdminAnnounceService", "EventService", "DisplayService", "MonetizationService", "TelemetryService", "TrainingService" } do
		node("ModuleScript", n, ServicesF)
	end
	server.features = { AdminAbuse = false, AdminAbuseDev = true, AdminAbuseThemes = false, AdminAbuseThemesDev = true, AdminAnnounce = false, AdminAnnounceDev = true }
	local fakes = {
		Features = server.features,
		ProductIds = { IsDev = true },
		DisplayService = { GetIncomeMultiplier = function() return 1 end },
		MonetizationService = { GetTemporaryIncomeMultiplier = function() return 1 end },
		TelemetryService = { LogEvent = function() end },
		TrainingService = { GetGainMultiplier = function() return 1 end },
		Net = { Server = { AdminAnnouncement = { FireAll = function(_self, text, seconds, by, byName)
			table.insert(server.fired, { text = text, seconds = seconds, by = by, byName = byName })
		end } } },
	}
	local services = {
		Workspace = Workspace,
		Players = Players,
		ReplicatedStorage = RS,
		RunService = { IsStudio = function() return false end },
		HttpService = { GenerateGUID = function()
			guidCount += 1
			return "guid-" .. guidCount
		end },
		MessagingService = messagingFor(server),
		MemoryStoreService = memoryStore,
		TextService = textService,
	}
	local game = { JobId = "job-" .. name }
	function game:GetService(n)
		return assert(services[n], "service inconnu " .. tostring(n))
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
				os = FAKE_OS, -- délai entre deux annonces (os.clock) : l'horloge du banc
				require = req,
				print = function(...)
					table.insert(server.logs, table.concat({ ... }, " "))
					if VERBOSE then
						print(name .. " | " .. table.concat({ ... }, " "))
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
	server.Workspace = Workspace
	server.abuseCfg = req(ConfigF.AdminAbuse)
	server.admin = req(ConfigF.Admin)
	server.abuse = req(ServicesF.AdminAbuseService)
	server.events = req(ServicesF.EventService)
	server.announce = req(ServicesF.AdminAnnounceService)
	server.events.Init()
	server.abuse.Init()
	server.abuse.Connect()
	server.announce.Connect()
	function server.player(userId, playerName)
		local p = node("Player", playerName, Players)
		p.UserId = userId
		return p
	end
	function server.ids()
		local ids = {}
		for _, entry in server.abuse.GetState().Active do
			table.insert(ids, entry.Boost .. (if entry.Local then "*" else ""))
		end
		return table.concat(ids, ",")
	end
	return server
end

local function published(topic)
	local n = 0
	for _, p in BUS.published do
		if p.topic == topic then
			n += 1
		end
	end
	return n
end
local function storeKeys(cfg)
	local keys = {}
	for key in STORE.maps[cfg.StoreName] or {} do
		table.insert(keys, key)
	end
	table.sort(keys)
	return table.concat(keys, ",")
end
local function has(text, part)
	return type(text) == "string" and string.find(text, part, 1, true) ~= nil
end

local A = newServer("A")
local Bsrv = newServer("B")
local cfg = A.abuseCfg
local adminA = A.player(IRONIX, "IRONIX01")
local guestA = A.player(STRANGER, "Guest")
local topic = cfg.Topic

-- 1. Deux boosts lancés en THIS SERVER --------------------------------------------------------------------------------------------
do
	local ok1, msg1 = A.abuse.Command(adminA, "Luck", 2, "6", true)
	CLOCK.t += 1
	local ok2, msg2 = A.abuse.Command(adminA, "Cash", 3, "10", true)
	check("S1 deux boosts acceptés sur ce serveur", ok1 == true and ok2 == true, tostring(msg1) .. " / " .. tostring(msg2))
	check("S2 réponse : THIS server only (this server chosen)", has(msg1, "THIS server only") and has(msg1, "this server chosen"), msg1)
	check("S3 serveur A : les deux boosts en cours, marqués Local", A.ids() == "Luck*,Cash*", A.ids())
	check("S4 rien publié sur le sujet de l'admin abuse", published(topic) == 0, published(topic))
	check("S5 rien écrit dans le MemoryStore", storeKeys(cfg) == "", storeKeys(cfg))
	Bsrv.abuse.Poll()
	check("S6 serveur B : aucun boost (même après relecture du MemoryStore)", Bsrv.ids() == "", Bsrv.ids())
	local C = newServer("C")
	check("S7 serveur qui démarre après : aucun boost", C.ids() == "", C.ids())
	check("S8 serveur A : effets posés (chance ×2 sur ce serveur)", A.Workspace:GetAttribute(cfg.LuckAttribute) == 2, A.Workspace:GetAttribute(cfg.LuckAttribute))
	check("S9 serveur B : aucun effet", Bsrv.Workspace:GetAttribute(cfg.LuckAttribute) == nil)
	-- Arrêt d'un boost de ce serveur : ici seulement.
	local okStop, msgStop = A.abuse.Command(adminA, cfg.StopOneId, nil, "Luck", nil)
	check("S10 arrêt d'un boost de ce serveur : ici seulement, rien publié", okStop == true and A.ids() == "Cash*" and published(topic) == 0 and storeKeys(cfg) == "", tostring(msgStop) .. " " .. A.ids())
end

-- 2. Arguments hors bornes et non-admin, en THIS SERVER --------------------------------------------------------------------------
do
	local before = A.ids()
	local ok, msg = A.abuse.Command(adminA, "Speed", 0, "6", true)
	check("H1 multiplicateur 0 refusé", ok == false and A.ids() == before, msg)
	ok, msg = A.abuse.Command(adminA, "Speed", 1000, "6", true)
	check("H2 multiplicateur 1000 refusé", ok == false and A.ids() == before, msg)
	ok, msg = A.abuse.Command(adminA, "Speed", 1, "6", true)
	check("H3 multiplicateur ×1 refusé", ok == false and A.ids() == before, msg)
	ok, msg = A.abuse.Command(adminA, "Speed", 2, "0", true)
	check("H4 durée 0 refusée", ok == false and A.ids() == before, msg)
	ok, msg = A.abuse.Command(adminA, "Speed", 2, "48h", true)
	check("H5 durée 48 h refusée", ok == false and A.ids() == before, msg)
	ok, msg = A.abuse.Command(adminA, "Nope", 2, "6", true)
	check("H6 boost inconnu refusé", ok == false and A.ids() == before, msg)
	ok, msg = A.abuse.Command(guestA, "Speed", 2, "6", true)
	check("H7 joueur hors de Admin.UserIds refusé", ok == false and A.ids() == before, msg)
	ok, msg = A.abuse.Command(adminA, cfg.StopId, nil, nil, true)
	local ok2 = A.abuse.Command(adminA, cfg.StopOneId, nil, "Cash", true)
	check("H8b THIS SERVER ne fait que lancer : arrêts refusés", ok == false and ok2 == false and A.ids() == before, msg)
	check("H8 toujours rien publié", published(topic) == 0)
end

-- 3. ALL SERVERS reste comme avant ------------------------------------------------------------------------------------------------
do
	CLOCK.t += 1
	local ok = A.abuse.Command(adminA, "Speed", 2, "6")
	check("G1 ALL SERVERS : publié et écrit", ok == true and published(topic) == 1 and has(storeKeys(cfg), "Boost_Speed"))
	check("G2 ALL SERVERS : reçu par B", Bsrv.ids() == "Speed", Bsrv.ids())
	check("G3 A : le boost de tous les serveurs n'est pas Local", has(A.ids(), "Speed") and not has(A.ids(), "Speed*"), A.ids())
end

-- 4. Thème en THIS SERVER ---------------------------------------------------------------------------------------------------------
do
	local before = published(topic)
	local theme = cfg.Themes[1]
	local ok, msg = A.abuse.Command(adminA, cfg.ThemePrefix .. theme.Id, nil, nil, true)
	check("T1 thème sur ce serveur : accepté, rien publié", ok == true and published(topic) == before and has(msg, "this server chosen"), msg)
	check("T2 thème posé sur A seulement", A.Workspace:GetAttribute(cfg.ThemeAttribute) == theme.Id and Bsrv.Workspace:GetAttribute(cfg.ThemeAttribute) == nil)
	local okStop = A.abuse.Command(adminA, cfg.StopOneId, nil, cfg.ThemeStopId)
	check("T3 arrêt (STOP de la liste) du thème de ce serveur : ici seulement, rien publié", okStop == true and published(topic) == before and A.Workspace:GetAttribute(cfg.ThemeAttribute) == nil)
end

-- 5. Annonce THIS SERVER, et auteur envoyé aux clients --------------------------------------------------------------------------
do
	local before = published(A.announce and "AdminAnnounce_v1")
	local ok, msg = A.announce.Command(adminA, "Hello here", 8, true)
	check("N1 annonce de ce serveur : acceptée", ok == true and has(msg, "THIS server only") and has(msg, "this server chosen"), msg)
	check("N2 annonce de ce serveur : rien publié", published("AdminAnnounce_v1") == before)
	check("N3 montrée sur A avec l'auteur (UserId et nom)", #A.fired == 1 and A.fired[1].text == "Hello here" and A.fired[1].by == IRONIX and A.fired[1].byName == "IRONIX01")
	check("N4 pas montrée sur B", #Bsrv.fired == 0)
	CLOCK.t += 20
	ok = A.announce.Command(adminA, "Hello all", 8)
	check("N5 annonce de tous les serveurs : publiée et montrée sur B avec l'auteur", ok == true and published("AdminAnnounce_v1") == before + 1 and #Bsrv.fired == 1 and Bsrv.fired[1].by == IRONIX and Bsrv.fired[1].byName == "IRONIX01")
	ok = A.announce.Command(guestA, "Hi", 8, true)
	check("N6 joueur hors de Admin.UserIds : refusé", ok == false)
	CLOCK.t += 20
	ok = A.announce.Command(adminA, string.rep("a", 151), 8, true)
	check("N7 151 signes refusés", ok == false)
	ok = A.announce.Command(adminA, string.rep("a", 150), 8, true)
	check("N8 150 signes acceptés", ok == true)
end

-- 6. THIS SERVER : arrêter ici un boost local ne bloque pas la version de tous les serveurs ---------------------------------------
do
	CLOCK.t += 100
	local D = newServer("D")
	local E = newServer("E")
	local adminD = D.player(IRONIX, "IRONIX01")
	local ok = D.abuse.Command(adminD, "Glass", 3, "30")
	check("V1 ×3 WEAK GLASS sur tous les serveurs : D et E l'ont", ok == true and has(D.ids(), "Glass") and has(E.ids(), "Glass"))
	CLOCK.t += 1
	D.abuse.Command(adminD, "Glass", 5, "10", true)
	local entry = D.abuse.GetState().ById.Glass
	check("V2 ×5 en THIS SERVER sur D : remplace ici seulement", entry ~= nil and entry.Local == true and entry.Factor == 5 and E.abuse.GetState().ById.Glass.Factor == 3)
	CLOCK.t += 1
	D.abuse.Command(adminD, cfg.StopOneId, nil, "Glass")
	entry = D.abuse.GetState().ById.Glass
	check("V3 STOP du boost de ce serveur : la version de tous les serveurs revient sur D (×3)", entry ~= nil and entry.Local == nil and entry.Factor == 3, if entry then entry.Factor else "aucun")
	check("V4 E garde ×3", E.abuse.GetState().ById.Glass ~= nil and E.abuse.GetState().ById.Glass.Factor == 3)
	CLOCK.t += 1
	D.abuse.Command(adminD, cfg.StopOneId, nil, "Glass")
	check("V5 puis STOP de tous les serveurs : arrêté sur D et sur E", D.abuse.GetState().ById.Glass == nil and E.abuse.GetState().ById.Glass == nil)
	D.abuse.Poll()
	check("V6 et il ne revient pas à la relecture", D.abuse.GetState().ById.Glass == nil)
end

-- 7. RESET « Titles » : PlayerTitleService.AdminClearGranted (vrai service, faux DataService) ----------------------------------
do
	local Players = node("Players", "Players")
	function Players:GetPlayers()
		return table.clone(self.kids)
	end
	Players.PlayerAdded = { Connect = function() end }
	Players.PlayerRemoving = { Connect = function() end }
	local RS = node("Folder", "ReplicatedStorage")
	local SharedF = node("Folder", "Shared", RS)
	local ConfigF = node("Folder", "Config", SharedF)
	for _, n in { "Admin", "Titles", "Features", "DeepFreeze" } do
		node("ModuleScript", n, ConfigF)
	end
	node("ModuleScript", "Net", node("Folder", "Net", SharedF))
	node("ModuleScript", "LiveFeatures", SharedF)
	local ServicesF = node("Folder", "Services")
	node("ModuleScript", "DataService", ServicesF)
	local svc = node("ModuleScript", "PlayerTitleService", ServicesF)
	local DATA = {}
	local fakes = {
		Features = {},
		Net = { Server = { EquipTitle = { Connect = function() end } } },
		LiveFeatures = { On = function() return true end },
		DataService = {
			Get = function(p) return DATA[p] end,
			OnProfileLoaded = function() end,
		},
	}
	local services = { Players = Players, ReplicatedStorage = RS, RunService = { IsStudio = function() return false end } }
	local game = { CreatorType = "User" }
	function game:GetService(n)
		return assert(services[n], n)
	end
	local cache = {}
	local function req(m)
		if cache[m] ~= nil then
			return cache[m]
		end
		local value = fakes[m.Name]
		if value == nil then
			local fn = assert(loadstring(assert(SOURCES[PATHS[m.Name]], m.Name), "=" .. m.Name))
			setfenv(fn, setmetatable({ game = game, script = m, require = req, Enum = { CreatorType = { Group = "Group" } }, print = function() end, warn = function() end }, { __index = getfenv(1) }))
			value = fn()
		end
		cache[m] = value
		return value
	end
	local titles = req(svc)
	titles.Init()
	local function newPlayer(id, name)
		local p = node("Player", name, Players)
		p.UserId = id
		DATA[p] = { Title = "" }
		titles.Refresh(p)
		return p
	end
	local guest = newPlayer(STRANGER, "Guest")
	titles.AdminGrant(guest, "Owner")
	check("E1 OWNER donné à un joueur qui ne l'a pas : montré", DATA[guest].Title == "Owner" and guest:GetAttribute("PlayerTitle") == "Owner")
	local ok = titles.AdminClearGranted(guest)
	check("E2 RESET titres : le titre donné n'est plus sauvegardé ni montré", ok == true and DATA[guest].Title == "" and guest:GetAttribute("PlayerTitle") == nil, DATA[guest].Title)
	local owner = newPlayer(IRONIX, "IRONIX01")
	titles.AdminGrant(owner, "Tester")
	titles.Equip(owner, "Owner")
	titles.AdminClearGranted(owner)
	check("E3 titre gagné choisi par le joueur : gardé et montré", DATA[owner].Title == "Owner" and owner:GetAttribute("PlayerTitle") == "Owner", DATA[owner].Title)
	check("E4 le titre donné (TESTER) n'est plus possédé", not has(owner:GetAttribute("TitlesOwned"), "Tester"), owner:GetAttribute("TitlesOwned"))
	titles.AdminGrant(owner, "Owner")
	titles.AdminClearGranted(owner)
	check("E5 titre donné qu'il possède aussi par lui-même : gardé", DATA[owner].Title == "Owner")
end

print(`banc adminv5 B : {checks} vérification(s), {fails} échec(s)`)
