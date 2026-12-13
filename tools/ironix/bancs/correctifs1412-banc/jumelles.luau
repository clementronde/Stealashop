-- Banc correctifs1412, partie « jumelles » (point 5 de la passation du 13/12) : chaque accroche temporaire de
-- DisplayService.GetIncomeMultiplier posée par les VRAIS EventService, AdminAbuseService et PotionService a sa jumelle
-- dans MonetizationService.GetTemporaryIncomeMultiplier (base des gains hors ligne, OfflineService, et des gains « en
-- minutes de revenus », GetRewardTemporary) : un effet temporaire actif multiplie les deux par le même facteur. Avant, les
-- bancs (achatsdecisions) remplaçaient ces services par des espions qui posaient eux-mêmes les deux accroches.
-- SOURCES, VERBOSE et JUMELLES_MUTATION posés par run.sh. Faux Roblox minimal repris du banc adminabuse (un seul serveur) ;
-- DisplayService et MonetizationService sont des bases simples (×3 permanent, ×1 temporaire), le reste des dépendances
-- de PotionService des bouchons. Attendus en littéraux (×2 de l'événement AdminAbuse, Cash ×3, potion Money ×2).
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

local function signal()
	return { Connect = function()
		return { Disconnect = function() end }
	end }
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
function Node:IsA(class)
	return self.ClassName == class
end

local CLOCK = { t = 1000000 } -- loin du rendez-vous du samedi de LiveEvents
local BUS = { subs = {} }
local STORE = { maps = {} }
local FAKE_ENUM = { SortDirection = { Ascending = "Ascending", Descending = "Descending" } }
local guidCount = 0

local messaging = {}
function messaging:PublishAsync(topic, data)
	for _, sub in table.clone(BUS.subs) do
		if sub.topic == topic then
			sub.fn({ Data = deepcopy(data), Sent = CLOCK.t })
		end
	end
end
function messaging:SubscribeAsync(topic, fn)
	table.insert(BUS.subs, { topic = topic, fn = fn })
	return { Disconnect = function() end }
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
	function map:GetAsync(key)
		local entry = entries[key]
		if entry == nil or CLOCK.t >= entry.expires then
			return nil
		end
		return deepcopy(entry.value)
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

local IRONIX = 296770611
local PATHS = {
	AdminAbuse = "src/shared/Config/AdminAbuse.luau",
	LiveEvents = "src/shared/Config/LiveEvents.luau",
	DeepFreeze = "src/shared/Config/DeepFreeze.luau",
	Potions = "src/shared/Config/Potions.luau",
	AdminAbuseService = "src/server/Services/AdminAbuseService.luau",
	EventService = "src/server/Services/EventService.luau",
	PotionService = "src/server/Services/PotionService.luau",
}

local PERMANENT = 3 -- base de DisplayService.GetIncomeMultiplier : un ×3 permanent (gamepass), jamais retiré

local Workspace = node("Workspace", "Workspace")
function Workspace:GetServerTimeNow()
	return CLOCK.t
end
Workspace.GetAttributeChangedSignal = function()
	return signal()
end
local Players = node("Players", "Players")
Players.PlayerAdded = signal()
Players.PlayerRemoving = signal()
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
for _, n in { "Admin", "AdminAbuse", "Features", "LiveEvents", "DeepFreeze", "ProductIds", "Potions" } do
	node("ModuleScript", n, ConfigF)
end
node("ModuleScript", "Net", node("Folder", "Net", SharedF))
node("ModuleScript", "Profile", node("Folder", "Types", SharedF))
local ServicesF = node("Folder", "Services")
for _, n in {
	"AdminAbuseService", "EventService", "PotionService", "DisplayService", "MonetizationService", "TelemetryService",
	"TrainingService", "DataService", "GuardService", "NightCycleService", "SkillTreeService", "WindowService",
} do
	node("ModuleScript", n, ServicesF)
end
local logs = {}
local fakes = {
	Admin = { UserIds = { IRONIX }, StudioEveryone = true },
	Features = { AdminAbuse = false, AdminAbuseDev = true, Potions = true },
	ProductIds = { IsDev = true },
	Net = { Server = setmetatable({}, { __index = function()
		return { Connect = function() end, Fire = function() end }
	end }) },
	Profile = {},
	DisplayService = { GetIncomeMultiplier = function()
		return PERMANENT
	end },
	MonetizationService = { GetTemporaryIncomeMultiplier = function()
		return 1
	end },
	TelemetryService = { LogEvent = function() end, LogEconomy = function() end },
	TrainingService = { GetGainMultiplier = function()
		return 1
	end },
	DataService = { Get = function()
		return nil
	end, OnProfileLoaded = function() end },
	GuardService = { IsHiddenFromNight = function()
		return false
	end },
	NightCycleService = {},
	SkillTreeService = { GetEffect = function()
		return 1
	end },
	WindowService = { GetHitDamageMultiplier = function()
		return 1
	end },
}
local services = {
	Workspace = Workspace,
	Players = Players,
	ReplicatedStorage = RS,
	RunService = { IsStudio = function()
		return false
	end, Heartbeat = signal() },
	HttpService = { GenerateGUID = function()
		guidCount += 1
		return "guid-" .. guidCount
	end },
	MessagingService = messaging,
	MemoryStoreService = memoryStore,
}
local game = { JobId = "job-jumelles" }
function game:GetService(n)
	local s = services[n]
	if s == nil then
		error("service inconnu " .. tostring(n))
	end
	return s
end
local FakeVector3 = { new = function(x, y, z)
	return { X = x, Y = y, Z = z }
end }
local FakeRandom = { new = function()
	return { NextNumber = function()
		return 0.5
	end, NextInteger = function(_, a)
		return a
	end }
end }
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
			Vector3 = FakeVector3,
			Random = FakeRandom,
			require = req,
			print = function(...)
				table.insert(logs, table.concat({ ... }, " "))
			end,
			warn = function(...)
				table.insert(logs, "warn " .. tostring((...)))
			end,
		}, { __index = _G })
		local source = SOURCES[PATHS[m.Name]]
		if JUMELLES_MUTATION ~= nil and m.Name == "EventService" then
			-- Preuve du rouge (run.sh preuve) : la jumelle d'EventService retirée, le banc doit échouer.
			source = string.gsub(source, "return baseTemporary%(player%) %* EventService%.Factor%(\"Income\"%)", "return baseTemporary(player)")
		end
		local fn = assert(loadstring(assert(source, PATHS[m.Name]), "=" .. m.Name))
		setfenv(fn, env)
		value = fn()
	else
		error("module inconnu " .. tostring(m.Name))
	end
	cache[m] = value
	return value
end

local Display = req(ServicesF.DisplayService)
local Money = req(ServicesF.MonetizationService)
local events = req(ServicesF.EventService)
local abuse = req(ServicesF.AdminAbuseService)
local potions = req(ServicesF.PotionService)
local player = node("Player", "Ada", Players)
player.UserId = IRONIX
player.CharacterAdded = signal()
local admin = player
-- Ordre des Init du jeu : priorité des services (EventService et PotionService posent leurs accroches) ; l'ordre ne change
-- pas le produit. Le joueur est là avant : PotionService le suit dès son Init (Players:GetPlayers()).
events.Init()
abuse.Init()
abuse.Connect()
potions.Init()

local function M()
	return Display.GetIncomeMultiplier(player)
end
local function T()
	return Money.GetTemporaryIncomeMultiplier(player)
end
local function near(a, b)
	return type(a) == "number" and math.abs(a - b) < 1e-9
end

------------------------------------------------------------------------------
-- Accroches lues dans le code (une jumelle par accroche de revenu, service par service)
------------------------------------------------------------------------------
-- Régression attrapée : une accroche temporaire ajoutée à DisplayService.GetIncomeMultiplier dans l'un des trois services
-- sans sa jumelle (le hors ligne et les gains en minutes garderaient le boost).
for _, name in { "EventService", "AdminAbuseService", "PotionService" } do
	local source = SOURCES[PATHS[name]]
	if JUMELLES_MUTATION ~= nil and name == "EventService" then
		source = string.gsub(source, "MonetizationService%.GetTemporaryIncomeMultiplier = function", "local _ = function")
	end
	local _, income = string.gsub(source, "DisplayService%.GetIncomeMultiplier = function", "")
	local _, temporary = string.gsub(source, "%.GetTemporaryIncomeMultiplier = function", "")
	check(`S1 {name} : autant d'accroches de GetTemporaryIncomeMultiplier que de GetIncomeMultiplier`, income == temporary, `{income} contre {temporary}`)
end

------------------------------------------------------------------------------
-- Rien d'actif : bases intactes
------------------------------------------------------------------------------
check("B0 rien d'actif : revenu ×3 (permanent), temporaire ×1", M() == 3 and T() == 1, `{M()} / {T()}`)

------------------------------------------------------------------------------
-- Chaque effet temporaire seul : le même facteur sur les deux
------------------------------------------------------------------------------
-- Régressions attrapées : un effet temporaire (événement live, admin abuse, potion Money) compté dans le revenu mais pas
-- dans la part temporaire (gains hors ligne et en minutes boostés à tort) ou l'inverse (revenus retirés à tort).
do
	local ok, msg = events.Launch("AdminAbuse", "banc")
	check("E1 événement AdminAbuse lancé (Income ×2)", ok == true and events.Factor("Income") == 2, msg)
	check("E2 événement : revenu ×6, temporaire ×2", M() == 6 and T() == 2, `{M()} / {T()}`)
	check("E3 événement : même facteur sur les deux", near(M() / 3, T() / 1), `{M() / 3} contre {T()}`)
	events.Stop("banc")
	check("E4 événement fini : bases revenues", M() == 3 and T() == 1, `{M()} / {T()}`)
end

do
	local ok, msg = abuse.Command(admin, "Cash", 3, "10")
	check("A1 admin abuse Cash ×3 lancé", ok == true and events.Factor("Income") == 3, msg)
	check("A2 admin abuse : revenu ×9, temporaire ×3", M() == 9 and T() == 3, `{M()} / {T()}`)
	check("A3 admin abuse : même facteur sur les deux", near(M() / 3, T() / 1), `{M() / 3} contre {T()}`)
end

do
	local ok = potions.AdminGive(player, "Money")
	check("P1 potion Money donnée (×2, 120 s)", ok == true, "AdminGive refusé : joueur pas suivi ?")
	check("P2 admin abuse ×3 et potion ×2 : revenu ×18, temporaire ×6", M() == 18 and T() == 6, `{M()} / {T()}`)
	local ok2, msg2 = events.Launch("AdminAbuse", "banc")
	check("P3 + événement ×2 : revenu ×36, temporaire ×12", ok2 == true and M() == 36 and T() == 12, `{M()} / {T()} ({msg2})`)
	check("P4 les trois ensemble : même facteur sur les deux", near(M() / 3, T() / 1), `{M() / 3} contre {T()}`)
	CLOCK.t += 121 -- potion finie (120 s)
	check("P5 potion finie : revenu ×18, temporaire ×6", M() == 18 and T() == 6, `{M()} / {T()}`)
end

print(string.format("banc correctifs1412 jumelles : %d vérification(s), %d échec(s)", checks, fails))
