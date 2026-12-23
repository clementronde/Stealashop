-- Banc prodreset (N9, Cantin 21/12 ; Features.ProdProfileReset / …Dev) : voir run.sh.
-- VRAIS AdminService, DataService, ProfileStore, Config et Shared, sur un faux Roblox minimal (temps simulé, DataStore en mémoire
-- dont chaque appel rend la main, pannes et attentes commandées). Les autres services sont des bouchons muets.
-- SOURCES[chemin], VERBOSE et PASSE (« dev », « prod », « prodcoupe », « coupe ») : posés par run.sh. Attentes en littéraux.

local checks, fails = 0, 0
local function check(cond: any, label: string, detail: any?)
	checks += 1
	if cond then
		if VERBOSE then
			realPrint("ok    " .. label)
		end
	else
		fails += 1
		realPrint("ÉCHEC " .. label .. (if detail ~= nil then " (" .. tostring(detail) .. ")" else ""))
	end
end

-- Ordonnanceur (temps simulé) ---------------------------------------------------------------------------------------------------
local START = 1800000000 -- 15/01/2027 08:00:00 UTC
local NOW, STEP = 0, 1 / 60
local sleeping, deferred, heartbeat = {}, {}, {}
local function resume(co, ...)
	local ok, err = coroutine.resume(co, ...)
	if not ok then
		fails += 1
		realPrint("ERREUR dans une tâche : " .. tostring(err) .. "\n" .. debug.traceback(co))
	end
end
local function toThread(f)
	return if type(f) == "thread" then f else coroutine.create(f)
end
task = {
	spawn = function(f, ...)
		local co = toThread(f)
		resume(co, ...)
		return co
	end,
	defer = function(f, ...)
		local co = toThread(f)
		table.insert(deferred, { co = co, args = table.pack(...) })
		return co
	end,
	delay = function(t, f, ...)
		local co = toThread(f)
		table.insert(sleeping, { co = co, at = NOW + math.max(t or 0, STEP), args = table.pack(...) })
		return co
	end,
	wait = function(t)
		table.insert(sleeping, { co = coroutine.running(), at = NOW + math.max(t or 0, STEP), args = table.pack(t or STEP) })
		return coroutine.yield()
	end,
	cancel = function() end,
}
local function runDeferred()
	local list = deferred
	deferred = {}
	for _, s in list do
		resume(s.co, table.unpack(s.args, 1, s.args.n))
	end
end
local function stepOnce()
	NOW += STEP
	for _, f in table.clone(heartbeat) do
		task.spawn(f, STEP)
	end
	local due, keep = {}, {}
	for _, s in sleeping do
		table.insert(if s.at <= NOW + 1e-9 then due else keep, s)
	end
	sleeping = keep
	for _, s in due do
		resume(s.co, table.unpack(s.args, 1, s.args.n))
	end
	runDeferred()
end
local function runUntil(cond, limit)
	local from = NOW
	while not cond() do
		if NOW - from > limit then
			return false
		end
		stepOnce()
	end
	return true
end
local function runFor(seconds)
	local at = NOW + seconds
	runUntil(function()
		return NOW >= at
	end, seconds + 1)
end
local FAKE_OS = setmetatable({
	clock = function()
		return NOW
	end,
	time = function()
		return START + math.floor(NOW)
	end,
}, { __index = os })

-- Faux Roblox --------------------------------------------------------------------------------------------------------------------
local function deepCopy(v)
	if type(v) ~= "table" then
		return v
	end
	local out = {}
	for k, x in v do
		out[k] = deepCopy(x)
	end
	return out
end
local function signal()
	local s = { list = {} }
	function s:Connect(f)
		table.insert(self.list, f)
		return { Disconnect = function()
			local i = table.find(self.list, f)
			if i then
				table.remove(self.list, i)
			end
		end }
	end
	function s:Fire(...)
		for _, f in table.clone(self.list) do
			task.spawn(f, ...)
		end
	end
	return s
end
-- Valeur Roblox quelconque (Color3, UDim2, Enum…) : accepte tout, ne compte jamais.
local anyValue
local ANY = {}
ANY.__index = function(_, _k)
	return anyValue
end
ANY.__call = function()
	return anyValue
end
ANY.__iter = function() -- parcouru : vide (sinon __call sans fin)
	return next, {}
end
for _, op in { "__add", "__sub", "__mul", "__div", "__unm" } do
	ANY[op] = function()
		return anyValue
	end
end
anyValue = setmetatable({}, ANY)
for _, name in { "Color3", "UDim", "UDim2", "Vector2", "Vector3", "CFrame", "NumberRange", "NumberSequence", "NumberSequenceKeypoint", "ColorSequence", "ColorSequenceKeypoint", "Font", "TweenInfo", "RaycastParams", "OverlapParams", "Rect", "PhysicalProperties", "BrickColor", "DateTime" } do
	(getfenv() :: any)[name] = anyValue
end
Enum = setmetatable({}, { __index = function(_, kind)
	return setmetatable({}, { __index = function(_, item)
		return kind .. "." .. item
	end })
end })
Random = { new = function()
	return { NextNumber = function() return 0.5 end, NextInteger = function(_, a) return a end }
end }

local I = {}
local methods = {}
I.__index = function(self, k)
	if methods[k] then
		return methods[k]
	end
	local children = rawget(self, "_c")
	return children and children[k]
end
function methods.IsA(self, c)
	return self.ClassName == c or c == "Instance"
end
function methods.FindFirstChild(self, name)
	return self._c[name]
end
methods.WaitForChild = methods.FindFirstChild
function methods.GetChildren(self)
	local out = {}
	for _, x in self._c do
		table.insert(out, x)
	end
	return out
end
function methods.GetAttribute(self, k)
	return self._a[k]
end
function methods.SetAttribute(self, k, v)
	self._a[k] = v
end
function methods.GetAttributeChangedSignal()
	return signal()
end
function methods.IsDescendantOf()
	return false
end
local function node(class, name, parent)
	local o = setmetatable({ ClassName = class, Name = name, _c = {}, _a = {}, Parent = parent }, I)
	if parent then
		parent._c[name] = o
	end
	return o
end
typeof = function(v)
	return if type(v) == "table" and getmetatable(v) == I then "Instance" else type(v)
end
Instance = { new = function(class)
	return if class == "DataStoreOptions" then { SetExperimentalFeatures = function() end } else node(class, class, nil)
end }

-- DataStore en mémoire : chaque appel rend la main ; BACKUP_FAIL, READ_FAIL : panne des copies ; BACKUP_DELAY : durée d'une copie.
STORES, WRITES = {}, {}
BACKUP_FAIL, READ_FAIL, BACKUP_DELAY, READ_DELAY = false, false, 0.2, 0.1
local function isBackup(name)
	return string.sub(name, 1, 14) == "ProfileBackup_"
end
local keyInfo = { Version = "v", CreatedTime = 0, UpdatedTime = 0, GetUserIds = function() return {} end, GetMetadata = function() return {} end }
local DataStoreService = { GetDataStore = function(_, name)
	return {
		UpdateAsync = function(_, key, transform)
			task.wait(if isBackup(name) then BACKUP_DELAY else STEP)
			if isBackup(name) and BACKUP_FAIL then
				error("panne DataStore")
			end
			STORES[name] = STORES[name] or {}
			local value, userIds = transform(deepCopy(STORES[name][key]), keyInfo)
			if value == nil then
				return nil
			end
			STORES[name][key] = deepCopy(value)
			table.insert(WRITES, { store = name, key = key, value = deepCopy(value), userIds = userIds })
			return deepCopy(value), keyInfo
		end,
		GetAsync = function(_, key)
			task.wait(if isBackup(name) then READ_DELAY else 0.1)
			if isBackup(name) and READ_FAIL then
				error("panne DataStore")
			end
			return deepCopy(STORES[name] and STORES[name][key]), keyInfo
		end,
	}
end }

game = node("DataModel", "game", nil)
rawset(game, "PlaceId", 1)
rawset(game, "JobId", "job-banc")
rawset(game, "GameId", if PASSE == "dev" or PASSE == "coupe" then 10774974820 else 10774998269) -- DEV ou PROD
rawset(game, "CreatorType", "CreatorType.Group")
rawset(game, "CreatorId", 777)
CLOSE = {}
Workspace = node("Workspace", "Workspace", game)
workspace = Workspace
local Players = node("Players", "Players", game)
local LIST = {}
rawset(Players, "PlayerAdded", signal())
rawset(Players, "PlayerRemoving", signal())
rawset(Players, "GetPlayers", function()
	return table.clone(LIST)
end)
local ReplicatedStorage = node("ReplicatedStorage", "ReplicatedStorage", game)
local SERVICES: any = {
	Players = Players, ReplicatedStorage = ReplicatedStorage, Workspace = Workspace, DataStoreService = DataStoreService,
	ServerScriptService = node("ServerScriptService", "ServerScriptService", game),
	CollectionService = { GetTagged = function() return {} end },
	GroupService = { GetGroupsAsync = function() return {} end },
	MessagingService = { SubscribeAsync = function() return { Disconnect = function() end } end, PublishAsync = function() end },
	RunService = {
		IsStudio = function() return false end, IsServer = function() return true end, IsClient = function() return false end, IsRunning = function() return true end,
		Heartbeat = { Connect = function(_, f) table.insert(heartbeat, f) return { Disconnect = function() end } end },
	},
}
local guid = 0
SERVICES.HttpService = { GenerateGUID = function() guid += 1 return "guid-" .. guid end }
rawset(game, "GetService", function(_, name)
	return SERVICES[name] or anyValue
end)
rawset(game, "BindToClose", function(_, f)
	table.insert(CLOSE, f)
end)

-- Arbre des modules : src/shared entier et les 3 modules serveur testés ; le reste, bouchons muets -------------------------------------
local Server = node("Folder", "Server", game)
local function place(path)
	local parts = string.split(string.gsub(path, "%.luau$", ""), "/")
	local at = if parts[1] == "shared" then (ReplicatedStorage._c.Shared or node("Folder", "Shared", ReplicatedStorage)) else Server
	for i = 2, #parts - 1 do
		at = at._c[parts[i]] or node("Folder", parts[i], at)
	end
	local name = parts[#parts]
	if name == "init" then
		rawset(at, "ClassName", "ModuleScript")
		rawset(at, "_key", path)
	else
		local m = at._c[name] or node("ModuleScript", name, at)
		rawset(m, "ClassName", "ModuleScript")
		rawset(m, "_key", path)
	end
end
for path in SOURCES do
	place(path)
end
local quiet = setmetatable({}, { __index = function()
	return function() end
end })
local ServicesFolder = Server._c.Services
for name in string.gmatch(SOURCES["server/Services/AdminService.luau"], "require%(script%.Parent%.(%w+)%)") do
	if ServicesFolder._c[name] == nil then
		rawset(node("ModuleScript", name, ServicesFolder), "_value", quiet)
	end
end
REPLIES, HANDLERS = {}, {}
rawset(ReplicatedStorage._c.Shared._c.Net._c.Net, "_value", { Server = setmetatable({}, { __index = function(_, name)
	return {
		Connect = function(_, f) HANDLERS[name] = f end,
		Fire = function(_, player, ...)
			if name == "AdminResult" then
				table.insert(REPLIES, { player = player, args = { ... } })
			end
		end,
	}
end }) })
local cache = {}
function require(module)
	if cache[module] ~= nil then
		return cache[module]
	end
	local value = rawget(module, "_value")
	if value == nil then
		local key = rawget(module, "_key")
		local chunk = assert(loadstring("local script, os = ...\n" .. SOURCES[key], key))
		value = chunk(module, FAKE_OS)
	end
	cache[module] = value
	return value
end
print = function(...)
	if VERBOSE then
		realPrint("      >", ...)
	end
end
warn = print

-- Serveur -----------------------------------------------------------------------------------------------------------------------------
local DataService, AdminService
task.spawn(function()
	DataService = require(ServicesFolder._c.DataService)
	AdminService = require(ServicesFolder._c.AdminService)
	DataService.Init()
	AdminService.Init()
	DataService.Start()
	AdminService.Start()
	READY = true
end)
assert(runUntil(function() return READY end, 10), "serveur pas démarré")

local function join(name, id)
	local p = node("Player", name, Players)
	rawset(p, "UserId", id)
	rawset(p, "DisplayName", name)
	rawset(p, "GetRankInGroupAsync", function() return if name == "Owner" then 255 else 0 end)
	table.insert(LIST, p)
	rawset(p, "leave", function()
		if rawget(p, "Parent") ~= Players then
			return
		end
		table.remove(LIST, table.find(LIST, p))
		Players.PlayerRemoving:Fire(p)
		rawset(p, "Parent", nil)
	end)
	rawset(p, "Kick", function(_, message)
		rawset(p, "kicked", rawget(p, "kicked") or message) -- Roblox montre le premier message
		local last = rawget(p, "lastMoment")
		if last then
			rawset(p, "lastMoment", nil) -- une fois (ProfileStore renvoie encore le joueur à la fin de la session)
			last() -- ce qui arrive entre la réponse à l'admin et la fermeture du profil
		end
		p.leave()
	end)
	Players.PlayerAdded:Fire(p)
	assert(runUntil(function() return DataService.IsLoaded(p) end, 60), "profil pas chargé : " .. name)
	return p
end
local PROFILES = DataService.GetStoreName()
local function saved(id)
	return STORES[PROFILES]["Player_" .. id].Data
end
local function copies(id)
	local n, last = 0, nil
	for key in STORES["ProfileBackup_" .. id] or {} do
		n += 1
		last = if last == nil or key > last then key else last
	end
	return n, last and STORES["ProfileBackup_" .. id][last], last
end
local function run(admin, target, text, text2)
	local result = {}
	task.spawn(function()
		result.ok, result.message = AdminService.Run(admin, "ResetProfile", target, nil, text, text2)
		result.kickedAtReply = target ~= nil and rawget(target, "kicked") ~= nil
		result.done = true
	end)
	return result
end
local function finish(result)
	assert(runUntil(function() return result.done end, 60), "commande sans réponse")
	return result
end

local function seed(p)
	local d = DataService.Get(p)
	d.Cash = 5000
	d.Stats.Speed = 300
	d.Upgrades.Treadmill = 7
	d.Tools.Owned = { "Fists", "Bat", "Crowbar", "Hammer" }
	d.Tools.Equipped = "Hammer"
	d.Items = {
		apple = { Id = "Z1_Pomme", Source = "NPC", At = 1, Weight = 3 },
		disco = { Id = "Exclusive_DiscoBall", Source = "NPC", At = 2, Weight = 9 },
		skull = { Id = "Exclusive_CrystalSkull", Source = "NPC", At = 3, Weight = 4 },
		paid = { Id = "Z2_Boussole", Source = "NPC", At = 7, Weight = 8, Paid = true }, -- L-1002 : copie payée d'un objet volé
		paidGone = { Id = "Z2_Boussole", Source = "NPC", At = 8, Weight = 9, Paid = true }, -- une autre, volée après la remise à zéro
		paidOut = { Id = "Objet_Retire", Source = "NPC", At = 9, Weight = 3, Paid = true }, -- payé, objet retiré du catalogue depuis
		stolen1 = { Id = "Z1_Pomme", Source = "NPC", At = 4, Weight = 5 }, -- déposé par un voleur pendant la copie
		stolen2 = { Id = "Z1_Pomme", Source = "NPC", At = 5, Weight = 6 }, -- déposé juste avant la fermeture du profil
		carried = { Id = "Z1_Pomme", Source = "NPC", At = 6, Weight = 7 }, -- porté par un voleur, pas encore déposé
	}
	d.Display = { ["1"] = "apple", ["2"] = "disco", ["3"] = "skull", ["4"] = "stolen1", ["5"] = "stolen2", ["6"] = "carried" }
	d.Lifetime.Steals = 3
	d.WeeklyBoard = { Week = 2900, BestIncome = 40, StealsAt = 1, Rewarded = { WeeklyIncome = 2898 }, Pending = { 2899 }, Robux = 350, Failed = { { Stat = "WeeklySteals", Week = 2890, Rank = 2, Reason = "Error", At = 7 } } }
	d.Purchases = { ["p-1"] = 123 }
	d.PendingGrants = { ["p-debt"] = { ProductId = 1, Key = "Cash1", At = 5, Tries = 1 } }
	d.HeldReceipts = { ["p-held"] = { ProductId = 2, Key = "Crate1", Code = "ABC" } }
	d.PaidBubbleBoosts = { { Multiplier = 50, At = 6 } }
	d.Boosts.CashX2Until = 1900000000
	d.BaseShieldUntil = 1900000500 -- L-981 : bouclier de base payé, encore en cours
	d.BaseShieldTier = 2 -- palier 24 h
	d.BaseShieldTrial = true -- essai offert déjà donné
	d.Wheel = { FreeDay = 20000, Extra = 4 }
	d.Monetization.Passes = { VIP = true }
	d.Monetization.GiftedPasses = { Speed2 = true }
	d.Monetization.StarterPack = true
	d.Monetization.GiftInbox = { ["g-1"] = { Key = "VIP" } }
	return d
end
local function keptAll(d, where)
	check(d.Purchases["p-1"] == 123, where .. " : reçu gardé")
	check(d.PendingGrants ~= nil and d.PendingGrants["p-debt"] ~= nil and d.PendingGrants["p-debt"].Key == "Cash1", where .. " : dette d'achat gardée")
	check(d.HeldReceipts ~= nil and d.HeldReceipts["p-held"] ~= nil, where .. " : reçu retenu gardé")
	check(d.Monetization.Passes.VIP == true and d.Monetization.GiftedPasses.Speed2 == true and d.Monetization.GiftInbox["g-1"] ~= nil, where .. " : gamepasses (achetés, offerts) et cadeau en attente gardés")
	check(d.PaidBubbleBoosts ~= nil and d.PaidBubbleBoosts[1].Multiplier == 50 and d.Boosts.CashX2Until == 1900000000 and d.Wheel ~= nil and d.Wheel.Extra == 4, where .. " : bulle payée, boost payé, tours achetés gardés")
	check(d.BaseShieldUntil == 1900000500, where .. " : bouclier de base payé gardé (L-981)", d.BaseShieldUntil)
	check(d.BaseShieldTier == 2, where .. " : palier du bouclier gardé", d.BaseShieldTier)
	check(d.BaseShieldTrial == true, where .. " : essai du bouclier déjà donné, pas redonné", d.BaseShieldTrial)
	check(table.concat(d.Tools.Owned, ",") == "Fists,Crowbar,Hammer", where .. " : armes vendues en Robux et outil du pack gardés, Bat perdue", table.concat(d.Tools.Owned, ","))
	check(d.Items.disco ~= nil and d.Items.skull ~= nil and d.Items.apple == nil, where .. " : objets de la caisse exclusive gardés, le reste effacé")
end

local CANTIN = 296770611
local admin = join("Ironix", CANTIN)

------------------------------------------------------------------------------
if PASSE == "coupe" or PASSE == "prodcoupe" then
	local v = join("Vic", 42)
	seed(v)
	if PASSE == "prodcoupe" then
		-- PROD livrée : ProdProfileReset = false, la variante Dev allumée ne compte pas.
		local r = finish(run(admin, v, "RESET", "Vic"))
		check(r.ok == false and r.message == "Not allowed on the live game (PROD).", "PROD éteint : RESET refusé comme avant", r.message)
		r = finish(run(admin, v, "RESTORE", "Vic"))
		check(r.ok == false and r.message == "Not allowed on the live game (PROD).", "PROD éteint : RESTORE refusé", r.message)
		runFor(2)
		check(v.kicked == nil and DataService.Get(v).Cash == 5000, "PROD éteint : joueur là, profil intact")
	else
		local r = finish(run(admin, v, "RESTORE", "Vic"))
		check(r.ok == false and r.message == "Reset not confirmed.", "coupé : RESTORE inconnu, comme avant", r.message)
		r = finish(run(admin, v, "RESET", nil))
		check(r.ok == true and r.message == "Vic's profile will be reset", "coupé : RESET d'avant (sans nom de cible)", r.message)
		runFor(3)
		local d = saved(42)
		check(v.kicked == "An admin reset your progress. Rejoin to start fresh!", "coupé : message d'avant", v.kicked)
		check(d.Cash == 0 and d.Purchases["p-1"] == 123 and d.Monetization.Passes.VIP == true and next(d.Items) == nil, "coupé : profil neuf, Purchases et Monetization gardés")
		check(next(d.PendingGrants) == nil and d.Wheel == nil and d.ResetBackup == nil, "coupé : le reste effacé comme avant, aucun champ neuf")
		check(d.BaseShieldUntil == 1900000500, "coupé : bouclier de base payé gardé aussi (L-981)", d.BaseShieldUntil)
		check(d.BaseShieldTier == 2, "coupé : palier du bouclier gardé", d.BaseShieldTier)
		check(d.BaseShieldTrial == true, "coupé : essai du bouclier pas redonné", d.BaseShieldTrial)
		-- 22/12 : MoneyFixes2212Dev est allumé dans cette passe (jeu DEV), seul ProdProfileReset est coupé.
		check(d.WeeklyBoard.Pending[1] == 2899 and d.WeeklyBoard.Rewarded.WeeklyIncome == 2898 and d.WeeklyBoard.Failed[1].Week == 2890 and d.WeeklyBoard.BestIncome == 0, "RESET d'avant : récompenses de semaine dues gardées")
	end
	check(copies(42) == 0, "coupé : aucune copie écrite")
	local lines = STORES.AdminLog_v1
	if PASSE == "coupe" then
		runFor(40)
		check(STORES.AdminLog_v1 == nil, "coupé : DEV, aucun journal écrit")
	end
else
	-- A. Refus --------------------------------------------------------------------------------------------------------------------------
	local v = join("Vic", 42)
	seed(v)
	local owner = join("Owner", 7)
	runFor(1)
	check(AdminService.IsAdmin(owner), "A (contrôle) : le rang 255 du groupe est admin")
	local r = finish(run(owner, v, "RESET", "Vic"))
	check(r.ok == false and (r.message == "Only a listed admin can do this." or r.message == "Not allowed on the live game (PROD)."), "A admin par le seul rang : refusé", r.message)
	r = finish(run(v, v, "RESET", "Vic"))
	check(r.ok == false and r.message == "Not an admin.", "A joueur ordinaire : refusé", r.message)
	r = finish(run(admin, v, "RESET", nil))
	check(r.ok == false and r.message == "Type RESET to confirm.", "A sans le nom de la cible (ancien double clic) : refusé", r.message)
	r = finish(run(admin, v, "RESET", "Other"))
	check(r.ok == false, "A nom d'un autre joueur : refusé")
	r = finish(run(admin, v, "reset", "Vic"))
	check(r.ok == false, "A mot mal tapé : refusé")
	r = finish(run(admin, v, "RESTORE", "Vic"))
	check(r.ok == false and r.message == "No copy to restore (never reset): nothing changed.", "A RESTORE sans remise à zéro d'avant : refusé", r.message)
	runFor(2)
	check(v.kicked == nil and DataService.Get(v).Cash == 5000 and copies(42) == 0, "A après les refus : joueur là, profil intact, aucune copie")

	-- B. Copie ratée ----------------------------------------------------------------------------------------------------------------------
	BACKUP_FAIL = true
	r = finish(run(admin, v, "RESET", "Vic"))
	check(r.ok == false and r.message == "Copy failed (save error): nothing erased.", "B copie ratée : refus dit à l'admin", r.message)
	runFor(3)
	check(v.kicked == nil and DataService.Get(v) ~= nil and DataService.Get(v).Cash == 5000, "B copie ratée : pas renvoyé, rien d'effacé")
	v.leave()
	runFor(3)
	check(saved(42).Cash == 5000 and saved(42).Items.apple ~= nil and saved(42).ResetBackup == nil, "B copie ratée puis départ : sauvegarde entière")
	BACKUP_FAIL = false

	-- T. DataStore qui répond trop tard ------------------------------------------------------------------------------------------------------
	v = join("Vic", 42)
	BACKUP_DELAY = 15
	local asked = NOW
	r = finish(run(admin, v, "RESET", "Vic"))
	check(r.ok == false and r.message == "Copy failed (no answer in 10 s): nothing erased.", "T copie sans réponse : refus dit à l'admin", r.message)
	check(NOW - asked >= 10 and NOW - asked < 10.5, "T refus à 10 s", NOW - asked)
	runFor(10)
	check(v.kicked == nil and DataService.Get(v) ~= nil and DataService.Get(v).Cash == 5000, "T réponse tardive : pas de renvoi, rien d'effacé")
	check(copies(42) == 0, "T réponse tardive : aucune copie écrite")
	v.leave()
	runFor(3)
	check(saved(42).Cash == 5000 and saved(42).Items.apple ~= nil and saved(42).ResetBackup == nil, "T puis départ : sauvegarde entière")

	-- C. Départ au milieu de la copie --------------------------------------------------------------------------------------------------------
	v = join("Vic", 42)
	BACKUP_DELAY = 2
	r = run(admin, v, "RESET", "Vic")
	runFor(0.5)
	check(not r.done, "C (contrôle) : la copie est en cours")
	v.leave()
	finish(r)
	check(r.ok == false and r.message == "Vic left: nothing erased.", "C parti pendant la copie : refus", r.message)
	runFor(3)
	check(saved(42).Cash == 5000 and saved(42).Items.apple ~= nil, "C parti pendant la copie : sauvegarde entière")
	v = join("Vic", 42)
	r = finish(run(admin, v, "RESTORE", "Vic"))
	check(r.ok == false and r.message == "No copy to restore (never reset): nothing changed.", "C la copie qui n'a pas servi n'est jamais rendue (pas d'objet en double)", r.message)
	local before = copies(42)
	check(before == 1, "C (contrôle) : une copie orpheline", before)

	-- P. Achat livré pendant la copie, puis dette livrée pendant la copie ---------------------------------------------------------------------
	r = run(admin, v, "RESET", "Vic")
	runFor(0.5)
	DataService.Get(v).Purchases["p-during"] = 777 -- reçu traité pendant la copie (processSale), son don raté
	DataService.Get(v).PendingGrants["p-during"] = { ProductId = 3, Key = "Luck3", At = 9, Tries = 1 }
	finish(r)
	check(r.ok == false and r.message == "Vic: a purchase came in during the copy, nothing erased. Try again.", "P achat pendant la copie : refus", r.message)
	DataService.Get(v).PendingGrants["p-late"] = { ProductId = 1, Key = "Cash1", At = 5, Tries = 1 }
	r = run(admin, v, "RESET", "Vic")
	runFor(0.5)
	DataService.Get(v).PendingGrants["p-late"] = nil -- dette livrée pendant la copie
	finish(r)
	check(r.ok == false and r.message == "Vic: a purchase came in during the copy, nothing erased. Try again.", "P dette livrée pendant la copie : refus", r.message)
	runFor(3)
	check(v.kicked == nil and DataService.Get(v).Cash == 5000 and DataService.Get(v).ResetBackup == nil, "P après les refus : joueur là, profil intact")

	-- D. Double clic, vols pendant la copie, remise à zéro ------------------------------------------------------------------------------------
	local first = run(admin, v, "RESET", "Vic")
	local second = finish(run(admin, v, "RESET", "Vic"))
	check(second.ok == false and second.message == "Already in progress for this player.", "D double clic : le 2e refusé", second.message)
	runFor(0.5)
	local d = DataService.Get(v)
	d.Items.stolen1 = nil -- dépôt d'un voleur (PvPService.deposit) pendant la copie
	d.Display["4"] = nil
	rawset(v, "lastMoment", function()
		DataService.Get(v).Items.stolen2 = nil -- et un autre juste avant la fermeture du profil
		DataService.Get(v).Display["5"] = nil
	end)
	check(v.kicked == nil, "D rien ne se passe tant que la copie n'est pas écrite")
	local from = #WRITES
	finish(first)
	check(first.ok == true and string.find(first.message, "^Vic: profile copied %(%d+%-%d+%), resetting now$") ~= nil, "D remise à zéro acceptée", first.message)
	check(first.kickedAtReply == false, "D réponse à l'admin avant le renvoi")
	runFor(3)
	check(v.kicked == "An admin reset your progress. Rejoin to start fresh!", "D joueur renvoyé avec son message", v.kicked)
	local n, copy, key = copies(42)
	check(n == 4, "D une seule copie de plus malgré le double clic", n)
	check(copy ~= nil and copy.UserId == 42 and copy.By == 296770611 and copy.At > 1800000000 and copy.Store == PROFILES and copy.Action == "RESET", "D copie : à qui, par qui, quand, pour quoi")
	check(copy.Data.Cash == 5000 and copy.Data.Items.apple.Id == "Z1_Pomme" and copy.Data.Items.apple.Weight == 3 and copy.Data.Upgrades.Treadmill == 7 and copy.Data.Display["1"] == "apple" and copy.Data.Items.stolen1 ~= nil and copy.Data.Items.stolen2 ~= nil, "D copie : l'ancien profil entier")
	local order = {}
	for i = from + 1, #WRITES do
		if WRITES[i].store == "ProfileBackup_42" then
			table.insert(order, "copie")
			check(WRITES[i].userIds ~= nil and WRITES[i].userIds[1] == 42 and #WRITES[i].userIds == 1, "D copie : UserId du joueur posé sur la clé")
		elseif WRITES[i].key == "Player_42" and WRITES[i].value.Data.Cash == 0 then
			table.insert(order, "efface")
		end
	end
	check(table.concat(order, ",") == "copie,efface", "D copie écrite AVANT l'effacement", table.concat(order, ","))
	d = saved(42)
	check(d.Cash == 0 and d.Stats.Speed == 0 and d.Upgrades.Treadmill == 0 and next(d.Display) == nil and d.Tools.Equipped == "Fists" and d.Tutorial.Step == 0, "D profil neuf")
	keptAll(d, "D")
	check(d.Items.paid ~= nil and d.Items.paid.Weight == 8 and d.Items.paid.Paid == true and d.Items.paidGone ~= nil, "D objet ordinaire payé (Paid) gardé")
	check(d.Items.paidOut ~= nil and d.Items.paidOut.Weight == 3, "D objet payé, retiré du catalogue : gardé")
	check(d.Purchases["p-during"] == 777 and d.PendingGrants["p-during"] ~= nil, "D achat récent : reçu et don à refaire gardés")
	check(d.ResetBackup == key, "D le profil neuf sait quelle copie rendre", d.ResetBackup)
	local lost = table.clone(d.ResetBackupGone or {})
	table.sort(lost)
	check(table.concat(lost, ",") == "stolen1,stolen2", "D objets partis entre la copie et l'effacement notés", table.concat(lost, ","))
	local week = d.WeeklyBoard
	check(week.Robux == 350 and week.Week == 2900, "D rang payé de la semaine gardé (WeeklyBoard.Robux)", week.Robux)
	check(week.BestIncome == 0 and week.StealsAt == 0, "D compteurs de la semaine effacés")
	if PASSE == "dev" then
		-- 22/12 (Features.MoneyFixes2212) : récompenses dues gardées ; Rewarded aussi, sinon un classement déjà réglé serait redonné.
		check(#week.Pending == 1 and week.Pending[1] == 2899 and week.Rewarded.WeeklyIncome == 2898 and #week.Failed == 1 and week.Failed[1].Week == 2890, "D récompenses de semaine dues gardées")
	else
		check(#week.Pending == 0 and next(week.Rewarded) == nil and week.Failed == nil, "D MoneyFixes2212 coupé : reste de WeeklyBoard effacé")
	end

	-- E. Panne de lecture, puis restauration ----------------------------------------------------------------------------------------------------
	BACKUP_DELAY = 0.2
	v = join("Vic", 42)
	d = DataService.Get(v)
	check(d.Cash == 0 and d.Items.disco ~= nil, "E retour du joueur : profil neuf chargé par le vrai DataService")
	d.Cash = 60
	d.PendingGrants["p-debt"] = nil -- dette livrée depuis
	d.WeeklyBoard.Week, d.WeeklyBoard.Robux = 2901, 80 -- semaine suivante, nouveaux achats
	if PASSE == "dev" then
		d.WeeklyBoard.Rewarded.WeeklySteals = 2900 -- classement réglé depuis la copie
	end
	d.Purchases["p-after"] = 888 -- achat d'après la remise à zéro
	d.Monetization.GiftedPasses.Cash2 = true
	d.Wheel.Extra = 1 -- 3 tours joués depuis
	d.BaseShieldUntil, d.BaseShieldTier = 1900259700, 3 -- L-981 : 72 h de bouclier achetées depuis la remise à zéro
	d.Items.skull = nil -- volé depuis par un autre joueur
	d.Items.paidGone = nil -- de même
	d.Items.paidAfter = { Id = "Z2_Boussole", Source = "NPC", At = 9, Weight = 2, Paid = true } -- payé depuis
	table.insert(d.Tools.Owned, "Shovel") -- achetée en Robux depuis
	d.Items.pear = { Id = "Z1_Pomme", Source = "NPC", At = 4, Weight = 1 }
	READ_FAIL = true
	r = finish(run(admin, v, "RESTORE", "Vic"))
	check(r.ok == false and r.message == "No copy to restore (read error): nothing changed.", "E copie illisible : refus", r.message)
	READ_FAIL = false
	BACKUP_FAIL = true
	r = finish(run(admin, v, "RESTORE", "Vic"))
	check(r.ok == false and r.message == "Copy failed (save error): nothing erased.", "E profil du moment pas copié : refus", r.message)
	BACKUP_FAIL = false
	READ_DELAY = 15
	r = finish(run(admin, v, "RESTORE", "Vic"))
	check(r.ok == false and r.message == "No copy to restore (no answer in 10 s): nothing changed.", "E lecture sans réponse : refus", r.message)
	READ_DELAY = 0.1
	runFor(8)
	check(v.kicked == nil and DataService.Get(v).Cash == 60, "E après les refus : rien changé")
	select(2, copies(42)).Data.BaseShieldTrial = nil -- L-981 : copie prise avant son essai offert, donné depuis
	r = finish(run(admin, v, "RESTORE", "Vic"))
	check(r.ok == true and r.message == "Vic: restoring the last copy (" .. key .. ") now", "E restauration de la dernière copie", r.message)
	runFor(3)
	check(v.kicked == "An admin restored your progress. Rejoin to get it back!", "E message au joueur", v.kicked)
	d = saved(42)
	check(d.Cash == 5000 and d.Stats.Speed == 300 and d.Upgrades.Treadmill == 7 and d.Items.apple ~= nil and d.Display["1"] == "apple" and d.Display["2"] == "disco", "E progression d'avant rendue")
	check(d.PendingGrants["p-debt"] == nil and d.PendingGrants["p-during"] ~= nil, "E dette déjà livrée : ne revient pas (pas de double don)")
	check(d.Purchases["p-after"] == 888 and d.Purchases["p-1"] == 123 and d.Monetization.GiftedPasses.Cash2 == true, "E achats d'après la remise à zéro gardés")
	check(d.BaseShieldTier == 3, "E palier du bouclier : celui d'aujourd'hui, pas celui de la copie", d.BaseShieldTier)
	check(d.BaseShieldUntil == 1900259700, "E bouclier de base : le temps d'aujourd'hui, ni celui de la copie ni les deux ajoutés (L-981)", d.BaseShieldUntil)
	check(d.BaseShieldTrial == true, "E copie d'avant l'essai du bouclier : essai pas redonné", d.BaseShieldTrial)
	check(d.Wheel.Extra == 1, "E tours déjà joués : pas rendus", d.Wheel.Extra)
	check(d.Items.stolen1 == nil and d.Items.stolen2 == nil and d.Display["4"] == nil and d.Display["5"] == nil, "E objets volés entre la copie et l'effacement : pas de double, présentoirs vidés")
	check(d.Items.carried ~= nil and d.Display["6"] == "carried", "E objet porté par un voleur mais jamais déposé : rendu")
	check(d.ResetBackupGone == nil, "E liste des objets partis : refaite à chaque remplacement")
	local _, now = copies(42)
	check(now.Action == "RESTORE" and now.Data.Cash == 60, "E copie du profil du moment, marquée RESTORE", now.Action)
	week = d.WeeklyBoard
	check(week.Week == 2901 and week.Robux == 80 and week.BestIncome == 0 and week.StealsAt == 3 and table.concat(week.Pending, ",") == "2899,2900" and week.Rewarded.WeeklyIncome == 2898, "E Robux de la semaine en cours, semaine de la copie encore à régler", table.concat(week.Pending, ","))
	check(PASSE ~= "dev" or week.Rewarded.WeeklySteals == 2900, "E classement réglé depuis la copie : pas redonné", week.Rewarded.WeeklySteals)
	check(d.Items.paid ~= nil and d.Items.paid.Paid == true and d.Items.paidAfter ~= nil and d.Items.paidGone == nil, "E objets payés : gardés, celui payé depuis compris, celui parti depuis pas rendu")
	check(d.Items.skull == nil and d.Display["3"] == nil, "E objet exclusif parti depuis : pas de double, présentoir vidé")
	check(table.find(d.Tools.Owned, "Shovel") ~= nil and table.find(d.Tools.Owned, "Bat") ~= nil and #d.Tools.Owned == 5, "E armes d'avant et arme achetée depuis", table.concat(d.Tools.Owned, ","))
	check(d.Items.pear == nil, "E objet gagné depuis : dans la copie du moment, pas mélangé")
	v = join("Vic", 42)
	check(DataService.Get(v).Cash == 5000, "E profil rendu chargé par le vrai DataService")
	r = finish(run(admin, v, "RESTORE", "Vic"))
	runFor(3)
	check(r.ok == true and saved(42).Cash == 60 and saved(42).Items.pear ~= nil and saved(42).Items.apple == nil, "E 2e RESTORE : retour au profil d'avant la restauration (erreur de l'admin rattrapable)")

	-- F. Profil sans aucun achat ; l'admin se vise lui-même ----------------------------------------------------------------------
	local w = join("Wes", 43)
	d = DataService.Get(w)
	d.Cash = 9
	d.Tools.Owned = { "Fists", "Crowbar" }
	r = finish(run(admin, w, "RESET", "Wes"))
	runFor(3)
	check(r.ok == true and saved(43).Cash == 0 and #saved(43).Tools.Owned == 1, "F sans aucun reçu : armes effacées aussi")

	-- N. Pas remplacé au dernier moment : profil intact, et dit tel quel --------------------------------------------------------------
	local function lateFailure(name, id, change, why)
		local p = join(name, id)
		DataService.Get(p).Cash = 70
		rawset(p, "lastMoment", function()
			change(DataService.Get(p))
		end)
		local result = finish(run(admin, p, "RESET", name))
		runFor(3)
		local text = name .. " NOT changed (" .. why .. "): profile kept as it was."
		check(result.ok == true and saved(id).Cash == 70 and saved(id).ResetBackup == nil, "N " .. why .. " : profil gardé tel quel")
		local heard = REPLIES[#REPLIES]
		check(heard.player == admin and heard.args[2] == false and heard.args[3] == text, "N " .. why .. " : dit à l'admin", heard.args[3])
	end
	lateFailure("Yan", 44, function(data) data.Purchases["p-last"] = 5 end, "a purchase came in")
	lateFailure("Zoe", 45, function(data) data.Cosmetics = nil end, "error")
	DataService.Get(admin).Cash = 11
	r = finish(run(admin, nil, "RESET", "Ironix"))
	runFor(3)
	check(r.ok == true and saved(CANTIN).Cash == 0 and copies(CANTIN) == 1, "F l'admin se vise lui-même : copié puis effacé")

	-- G. Journal --------------------------------------------------------------------------------------------------------------------------------------
	runFor(40)
	if PASSE == "prod" then
		local mine = STORES.AdminLog_v1 and STORES.AdminLog_v1["User_296770611"]
		local good, refused, done, restored, failed = 0, 0, 0, 0, 0
		for _, line in if mine then mine.Entries else {} do
			if line.cmd == "ResetProfile" and line.uid == 296770611 and line.by == "Ironix" and line.t > 1800000000 then
				if string.find(line.msg, "NOT changed (", 1, true) then -- sans le nom de la cible (RtbfKeysFix)
					failed += if line.ok then 0 else 1
				elseif string.find(line.msg, ": reset done, copy %d+%-%d+$") then
					done += if line.ok and line.args == "RESET" then 1 else 0
				elseif string.find(line.msg, ": restore done, copy of the replaced profile %d+%-%d+$") then
					restored += if line.ok and line.args == "RESTORE" then 1 else 0
				elseif line.ok then good += 1 else refused += 1 end
			end
		end
		check(good == 7, "G journal PROD : 7 commandes acceptées, par qui et quand", good)
		check(done == 3 and restored == 2, "G journal PROD : 3 remises à zéro et 2 restaurations faites", done .. "/" .. restored)
		check(failed == 2, "G journal PROD : 2 profils pas remplacés, dits tels quels", failed)
		check(refused >= 8, "G journal PROD : refus et échecs aussi", refused)
	else
		check(STORES.AdminLog_v1 == nil, "G DEV : journal en mémoire seulement, comme les autres commandes")
	end
end

realPrint(`{checks} vérification(s), {fails} échec(s)`)
