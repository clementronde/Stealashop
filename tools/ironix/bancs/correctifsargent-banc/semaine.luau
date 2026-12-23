--!nocheck
-- Banc correctifs-argent, partie « semaine » (A6, A7 ; voir run.sh). VRAI WeeklyLeaderboardService (et vrai Config/WeeklyLeaderboard,
-- vrai Config/Features) sur un petit faux Roblox à PLUSIEURS serveurs : chacun son horloge (retard ou avance), ses joueurs, son
-- budget ; un seul OrderedDataStore partagé, avec délai de réponse. Attentes en littéraux, jamais recalculées depuis Config.
local ON = CA_PASS == "on"
local CHECKS, FAILS = 0, 0
local function check(cond, label)
	CHECKS += 1
	if not cond then
		FAILS += 1
		print("  ÉCHEC " .. label)
	elseif VERBOSE then
		print("  ok   " .. label)
	end
end
-- `label` : vrai avec l'interrupteur ; coupé, le défaut d'avant est attendu (`before`), pour prouver « comme avant ».
local function fixed(good, before, label)
	if ON then
		check(good, label)
	else
		check(before, "coupé, comme avant : " .. label)
	end
end
local function section(name)
	print("--- " .. name)
end

---------------------------------------------------------------- temps
-- Lundi 00:00 UTC de la semaine 2951 : (2951 × 7 − 3) × 86400 = 1 784 505 600 (lundi 20/07/2026, vérifié avec date -u).
local MIDNIGHT = 1784505600
local W = 2951 -- semaine qui commence à MIDNIGHT ; 2950 = la semaine finie
local clock = 0 -- secondes depuis MIDNIGHT (négatif : avant)
local queue = {}
local seq = 0
local function at(t, fn, owner)
	seq += 1
	table.insert(queue, { t = t, seq = seq, fn = fn, owner = owner })
end
local current = nil -- serveur dont le code tourne
local function resume(server, co, ...)
	local before = current
	current = server
	local ok, err = coroutine.resume(co, ...)
	current = before
	if not ok then
		FAILS += 1
		print("  ERREUR " .. tostring(err))
	end
end
local function advanceTo(target)
	while true do
		local best = nil
		for i, e in queue do
			if e.t <= target and (best == nil or e.t < queue[best].t or (e.t == queue[best].t and e.seq < queue[best].seq)) then
				best = i
			end
		end
		if best == nil then
			break
		end
		local e = table.remove(queue, best)
		clock = math.max(clock, e.t)
		if e.owner == nil or not e.owner.dead then
			e.fn()
		end
	end
	clock = target
end
local function sleep(seconds)
	local server, co = current, coroutine.running()
	at(clock + math.max(seconds or 0, 0.01), function()
		resume(server, co)
	end, server)
	coroutine.yield()
end

---------------------------------------------------------------- DataStore partagé
local STORE, LOGDS, LATENCY = {}, {}, 0.05
local function resetWorld(start)
	STORE, LOGDS, queue, clock, LATENCY = {}, {}, {}, start, 0.05
end
local function dataStoreService(server)
	return {
		GetOrderedDataStore = function(_, name)
			STORE[name] = STORE[name] or {}
			return {
				SetAsync = function(_, key, value)
					table.insert(LOGDS, { kind = "Set", name = name, key = key, value = value, t = clock, server = server })
					sleep(LATENCY)
					if server.failing then
						error("HTTP 503 (faux DataStore)", 0)
					end
					STORE[name][key] = value
				end,
				GetSortedAsync = function(_, _asc, size)
					table.insert(LOGDS, { kind = "Get", name = name, t = clock, server = server })
					sleep(LATENCY)
					local list = {}
					for k, v in STORE[name] do
						table.insert(list, { key = k, value = v })
					end
					table.sort(list, function(a, b)
						if a.value ~= b.value then
							return a.value > b.value
						end
						return if server.tieDown then a.key > b.key else a.key < b.key -- égalités : ordre propre à chaque lecture
					end)
					while #list > size do
						table.remove(list)
					end
					return { GetCurrentPage = function() return list end }
				end,
			}
		end,
		GetRequestBudgetForRequestType = function()
			return server.budget
		end,
	}
end
local function calls(kind, name, from, to)
	local n = 0
	for _, e in LOGDS do
		if e.kind == kind and e.name == name and e.t >= (from or -1e9) and e.t < (to or 1e9) then
			n += 1
		end
	end
	return n
end
local STEALS, INCOME = "LeaderboardWeek_Steals_W", nil
local function steals(week, player)
	return (STORE[STEALS .. week] or {})[tostring(player.UserId)]
end

---------------------------------------------------------------- serveurs
local function load(key, env)
	local fn, err = loadstring(SOURCES[key], key)
	assert(fn, err)
	setfenv(fn, setmetatable(env, { __index = getfenv(1) }))
	return fn()
end
local function signal()
	local list = {}
	return {
		Connect = function(_, fn)
			table.insert(list, fn)
			return { Disconnect = function() end }
		end,
		Fire = function(_, ...)
			for _, fn in list do
				fn(...)
			end
		end,
	}
end
-- Instance factice : `node.X` = enfant X ; FindFirstChild ; `module` = ce que rend require.
local function node(module)
	local children = {}
	local self = setmetatable({}, {
		__index = function(_, key)
			if key == "FindFirstChild" then
				return function(_, name) return children[name] end
			elseif key == "IsA" then
				return function(_, class) return class == "ModuleScript" and module ~= nil end
			end
			return children[key]
		end,
		__newindex = function(_, key, value) children[key] = value end,
	})
	return self
end
local function newServer(name, skew, owner, off)
	local server = { name = name, skew = skew or 0, budget = 100, players = {}, data = {}, owner = owner or 0, dead = false, notifies = {}, gives = {}, giveMode = "ok" }
	local results = {}
	local function mod(value)
		local n = node(true)
		results[n] = { value = value }
		return n
	end
	local function source(key, script)
		local n = script or node(true)
		results[n] = { key = key }
		return n
	end
	local taskLib = {
		wait = function(seconds)
			sleep(seconds)
			if server.closing then
				coroutine.yield() -- serveur qui ferme : sa boucle ne repasse plus, les écritures en cours finissent
			end
		end,
		spawn = function(fn, ...)
			resume(server, coroutine.create(fn), ...)
		end,
		defer = function(fn, ...)
			resume(server, coroutine.create(fn), ...)
		end,
	}
	local env
	local function require_(n)
		local r = results[n]
		assert(r, "require inconnu du banc")
		if r.value == nil then
			local e = env()
			e.script = n
			r.value = load(r.key, e)
		end
		return r.value
	end
	server.log = {}
	local function out(kind)
		return function(...)
			table.insert(server.log, kind .. " " .. tostring((...)))
		end
	end
	local rs = node()
	local shared = node()
	local config = node()
	rs.Shared = shared
	shared.Config = config
	local playersService = {
		GetPlayers = function()
			return table.clone(server.players)
		end,
		GetPlayerByUserId = function(_, id)
			for _, p in server.players do
				if p.UserId == id then
					return p
				end
			end
			return nil
		end,
	}
	local services = {
		DataStoreService = dataStoreService(server),
		Players = playersService,
		ReplicatedStorage = rs,
		RunService = { IsStudio = function() return false end },
		Workspace = {},
	}
	env = function()
		return {
			game = { GetService = function(_, key) return services[key] end, PrivateServerOwnerId = server.owner },
			require = require_,
			task = taskLib,
			os = {
				clock = function() return clock + 1000000 end,
				time = function() return math.floor(MIDNIGHT + clock + server.skew) end,
			},
			Enum = { DataStoreRequestType = { SetIncrementSortedAsync = 1, GetSortedAsync = 2 } },
			print = out("print"),
			warn = out("warn"),
		}
	end
	local function under(parent, key, path)
		local n = node(true)
		n.Parent = parent
		parent[key] = n
		return source(path, n)
	end
	under(config, "DeepFreeze", "shared/Config/DeepFreeze.luau")
	under(config, "Features", "shared/Config/Features.luau")
	under(config, "WeeklyLeaderboard", "shared/Config/WeeklyLeaderboard.luau")
	config.Balance = mod({ Profiles = { StoreName = "PROD" } })
	config.Items = mod({ ById = { Obj = { DisplayName = "Thing", Rarity = "Rare" } } })
	config.Mutations = mod({ ItemName = function(n) return n end })
	config.Rarities = mod({ ById = { Rare = { DisplayName = "Rare" } } })
	config.Zones = mod({ {}, {}, {}, {}, {}, {} })
	shared.Format = mod({ money = tostring, short = tostring })
	-- off : ce serveur-là tourne encore avec l'interrupteur coupé (publication en cours).
	shared.LiveFeatures = mod({ On = function(key) return require_(config.Features)[key] == true and not (off and key == "MoneyFixes2212") end })
	under(shared, "SilentFailFix", "shared/SilentFailFix.luau")
	shared.Net = node()
	shared.Net.Net = mod({ Server = { Notify = { Fire = function(_, player, message, kind)
		table.insert(server.notifies, { player = player, message = message, kind = kind })
	end } } })
	local folder = node()
	local loaded, releasing = {}, {}
	folder.DataService = mod({
		Get = function(player) return server.data[player] end,
		GetStoreName = function() return "PROD" end,
		GetDataSuffix = function() return "" end,
		OnProfileLoaded = function(fn) table.insert(loaded, fn) end,
		OnProfileReleasing = function(fn) table.insert(releasing, fn) end,
	})
	folder.LeaderboardService = mod({ RecordIncome = function(player) return player.income end, AddBoard = function() end })
	folder.LeaderboardStatueService = mod({ Show = function() end })
	folder.UnboxService = mod({ GiveZoneBoxItem = function(player, rule)
		table.insert(server.gives, { player = player, rule = rule, mode = server.giveMode })
		local items = server.data[player].Items
		if server.giveMode == "ok" or server.giveMode == "error-after" then
			local uid = "g" .. tostring(#server.gives)
			items[uid] = { Id = "Obj" }
			if server.giveMode == "error-after" then
				error("boom après l'objet")
			end
			return uid, nil, "Obj"
		elseif server.giveMode == "error-before" then
			error("boom avant l'objet")
		elseif server.giveMode == "error-accent" then
			error("x" .. string.rep("é", 150), 0) -- 301 octets : l'octet 200 tombe au milieu d'un « é »
		end
		return nil, server.giveMode, nil
	end })
	local script = node(true)
	script.Parent = folder
	source("server/Services/WeeklyLeaderboardService.luau", script)
	server.service = require_(script)
	function server.call(fn, ...)
		resume(server, coroutine.create(fn), ...)
	end
	function server.join(player, data)
		server.data[player] = data
		table.insert(server.players, player)
		for _, fn in loaded do
			server.call(fn, player)
		end
	end
	-- Départ : écouteurs sans attente (ils doivent rendre la main tout de suite), puis le profil est fermé et rendu.
	function server.leave(player)
		local data = server.data[player]
		for _, fn in releasing do
			local done = false
			server.call(function()
				fn(player)
				done = true
			end)
			check(done, "départ : l'écouteur ne bloque pas la fermeture du profil")
		end
		server.data[player] = nil
		table.remove(server.players, table.find(server.players, player))
		return data
	end
	server.call(server.service.Init)
	server.call(server.service.Start)
	return server
end
local function newPlayer(id, income)
	local attributes = {}
	local changed = signal()
	return {
		UserId = id,
		Name = "P" .. id,
		income = income or 0,
		SetAttribute = function(_, key, value) attributes[key] = value end,
		GetAttribute = function(_, key) return attributes[key] end,
		GetAttributeChangedSignal = function() return changed end,
		changed = changed,
	}
end
-- Profil : `total` vols en tout, dont `week` cette semaine (semaine `w` du compteur).
local function newData(total, week, w)
	return { Items = {}, Lifetime = { Steals = total }, WeeklyBoard = { Week = w or 2950, BestIncome = 0, StealsAt = total - week, Rewarded = {}, Pending = {} } }
end
local function rewards(server, player)
	local n = 0
	for _, g in server.gives do
		if g.player == player then
			n += 1
		end
	end
	return n
end
local function rewardLine(server, player, board)
	for _, e in server.notifies do
		if e.player == player and string.find(e.message, `({board})`, 1, true) then
			return e.message
		end
	end
	return ""
end

---------------------------------------------------------------- A6
section(`A6.1 dernières secondes de la semaine ({CA_PASS})`)
do
	resetWorld(-300)
	local s = newServer("A")
	local ann = newPlayer(11)
	s.join(ann, newData(100, 2))
	advanceTo(-31)
	check(steals(2950, ann) == 2, `2 vols écrits avant la fin ({tostring(steals(2950, ann))})`)
	s.data[ann].Lifetime.Steals += 3 -- à moins de 120 s de la fin
	advanceTo(-1)
	local sets = calls("Set", STEALS .. 2950)
	advanceTo(400)
	fixed(steals(2950, ann) == 5, steals(2950, ann) == 2, `semaine finie : 5 vols écrits ({tostring(steals(2950, ann))})`)
	fixed(calls("Set", STEALS .. 2950) == sets + 1, calls("Set", STEALS .. 2950) == sets, "une seule écriture en plus")
	check(s.service.ValueOf(ann, "WeeklySteals") == 0, "nouvelle semaine : repart de 0")
	s.data[ann].Lifetime.Steals += 1
	advanceTo(600)
	check(steals(2951, ann) == 1, `nouvelle semaine : 1 vol écrit ({tostring(steals(2951, ann))})`)
	fixed(steals(2950, ann) == 5, steals(2950, ann) == 2, "la semaine finie ne bouge plus")
end

section(`A6.2 deux serveurs, un seul classement final ({CA_PASS})`)
do
	resetWorld(-300)
	local a = newServer("A", 2) -- 2 s d'avance
	local b = newServer("B", -3) -- 3 s de retard
	local ann, bob = newPlayer(21), newPlayer(22)
	a.join(ann, newData(100, 8))
	b.join(bob, newData(50, 6))
	advanceTo(-20)
	b.data[bob].Lifetime.Steals += 4 -- Bob passe de 6 à 10 à 20 s de la fin : premier
	advanceTo(299)
	fixed(calls("Get", STEALS .. 2950, 0, 295) == 0, calls("Get", STEALS .. 2950, 0, 295) > 0, "aucune lecture finale avant 5 min")
	advanceTo(900)
	check(rewards(a, ann) == 1 and rewards(b, bob) == 1, `une récompense chacun ({rewards(a, ann)}, {rewards(b, bob)})`)
	fixed(string.find(rewardLine(b, bob, "Steals"), "#1!", 1, true) ~= nil, string.find(rewardLine(b, bob, "Steals"), "#2!", 1, true) ~= nil, `Bob premier ({rewardLine(b, bob, "Steals")})`)
	fixed(string.find(rewardLine(a, ann, "Steals"), "#2!", 1, true) ~= nil, string.find(rewardLine(a, ann, "Steals"), "#1!", 1, true) ~= nil, `Ann deuxième ({rewardLine(a, ann, "Steals")})`)
	-- Bob part sur l'autre serveur : rien de plus.
	local data = b.leave(bob)
	a.join(bob, data)
	advanceTo(1500)
	check(rewards(a, bob) == 0, "changement de serveur après la récompense : pas de deuxième don")
end

section(`A6.3 départ et fermeture du serveur juste après minuit ({CA_PASS})`)
do
	resetWorld(-300)
	local s = newServer("A")
	local ann, bob = newPlayer(31), newPlayer(32)
	s.join(ann, newData(100, 2))
	s.join(bob, newData(100, 3))
	advanceTo(-10)
	s.data[ann].Lifetime.Steals += 7
	s.data[bob].Lifetime.Steals += 7
	advanceTo(-0.5)
	local dataAnn = s.leave(ann) -- avant minuit : déjà bon avant
	s.closing = true
	advanceTo(0.2)
	local dataBob = s.leave(bob) -- avant même que la boucle voie minuit
	advanceTo(1.5)
	s.dead = true -- serveur fermé : plus rien ne tourne
	check(steals(2950, ann) == 9, `départ avant minuit : 9 ({tostring(steals(2950, ann))})`)
	fixed(steals(2950, bob) == 10, steals(2950, bob) == 3, `départ juste après minuit : 10 ({tostring(steals(2950, bob))})`)
	check(dataAnn.WeeklyBoard.Week == 2950 and dataBob.WeeklyBoard.Week == 2951, "profils rendus tout de suite")
	-- Ann revient ailleurs dans la semaine neuve : même valeur, jamais plus basse.
	local s2 = newServer("B")
	s2.join(ann, dataAnn)
	advanceTo(700)
	check(steals(2950, ann) == 9, "retour sur un autre serveur : 9 toujours")
	check(rewards(s2, ann) == 1, `récompense de la semaine finie, une fois ({rewards(s2, ann)})`)
end

section(`A6.4 budget DataStore épuisé, écritures en panne ({CA_PASS})`)
do
	resetWorld(-300)
	local s = newServer("A")
	local ann = newPlayer(41)
	s.join(ann, newData(100, 2))
	advanceTo(-10)
	s.data[ann].Lifetime.Steals += 1
	s.budget = 0
	advanceTo(100)
	check(calls("Set", STEALS .. 2950, 0) == 0, "budget épuisé : aucune écriture forcée")
	s.budget = 100
	advanceTo(200)
	fixed(steals(2950, ann) == 3, steals(2950, ann) == 2, `budget revenu : 3 écrits ({tostring(steals(2950, ann))})`)

	resetWorld(-300)
	local t = newServer("B")
	local bob = newPlayer(42)
	t.join(bob, newData(100, 2))
	advanceTo(-10)
	t.data[bob].Lifetime.Steals += 1
	t.failing = true
	advanceTo(290)
	local tries = calls("Set", STEALS .. 2950, 0)
	fixed(tries >= 2 and tries <= 20, tries == 0, `panne : nouveaux essais espacés ({tries})`)
	t.failing = false
	advanceTo(900)
	check(steals(2950, bob) == 2, "panne de plus de 4 min : plus rien d'écrit après, le classement final ne bouge plus")
	check(calls("Set", STEALS .. 2950, 245) == 0, "aucune écriture de la semaine finie après 245 s")
end

section(`A6.5 écriture à cheval sur minuit ({CA_PASS})`)
do
	resetWorld(-121.9)
	local s = newServer("A")
	local list = {}
	for i = 1, 4 do
		local p = newPlayer(50 + i)
		list[i] = p
		s.join(p, newData(100, 20))
	end
	advanceTo(-100)
	for _, p in list do
		check(steals(2950, p) == 20, "20 vols écrits")
	end
	-- Un tour d'écriture forcé juste avant minuit, DataStore lente (1 s) : il finit après minuit.
	advanceTo(-1.5)
	LATENCY = 1
	for _, p in list do
		s.data[p].Lifetime.Steals += 1
	end
	s.call(function()
		s.service.Step(1e12)
	end)
	advanceTo(0.1)
	for _, p in list do
		s.call(p.changed.Fire, p.changed) -- revenu changé : la semaine neuve commence pour ce joueur
	end
	advanceTo(0.3)
	for _, p in list do
		s.data[p].Lifetime.Steals += 1 -- premier vol de la semaine neuve
	end
	advanceTo(60)
	local worst = 99
	for _, p in list do
		worst = math.min(worst, steals(2950, p))
	end
	-- Jamais écrasée, même un instant : le serveur peut fermer avant de réparer.
	local lowest = 99
	for _, e in LOGDS do
		if e.kind == "Set" and e.name == STEALS .. 2950 then
			lowest = math.min(lowest, e.value)
		end
	end
	fixed(lowest == 20, lowest < 20, `aucune petite valeur envoyée à la semaine finie (plus basse : {lowest})`)
	fixed(worst == 21, worst < 20, `semaine finie jamais écrasée par la neuve (plus bas : {worst})`)
end

section(`A6.6 serveur en retard, profil déjà dans la semaine neuve ({CA_PASS})`)
do
	resetWorld(-300)
	local late = newServer("Late", -30)
	local ann = newPlayer(61)
	STORE[STEALS .. 2950] = { ["61"] = 12 }
	advanceTo(5)
	local data = newData(112, 4, 2951) -- 4 vols déjà faits cette semaine sur un serveur à l'heure
	data.WeeklyBoard.Pending = { 2950 }
	late.join(ann, data)
	advanceTo(20)
	late.data[ann].Lifetime.Steals += 1
	advanceTo(800)
	fixed(data.WeeklyBoard.Week == 2951 and late.service.ValueOf(ann, "WeeklySteals") == 5, late.service.ValueOf(ann, "WeeklySteals") < 5, `les vols de la semaine neuve restent comptés ({late.service.ValueOf(ann, "WeeklySteals")})`)
	fixed(steals(2950, ann) == 12, true, `classement fini intact ({tostring(steals(2950, ann))})`)
	check(rewards(late, ann) == 1, `une récompense ({rewards(late, ann)})`)
	-- Semaine enregistrée absurde : remise à zéro, comme avant.
	local bob = newPlayer(62)
	local odd = newData(100, 4, 9999)
	late.join(bob, odd)
	check(odd.WeeklyBoard.Week == 2951 and late.service.ValueOf(bob, "WeeklySteals") == 0, "semaine 9999 dans le profil : repart de la semaine en cours")
end

section(`A6.7 serveur privé et quotas ({CA_PASS})`)
do
	resetWorld(-300)
	local private = newServer("Prive", 0, 777) -- serveur privé payant (WeeklyNoPrivate) : rien n'y est écrit
	local ann = newPlayer(71)
	private.join(ann, newData(100, 2))
	advanceTo(-10)
	private.data[ann].Lifetime.Steals += 5
	advanceTo(400)
	local written = 0
	for _, e in LOGDS do
		written += if e.kind == "Set" then 1 else 0
	end
	check(written == 0, `serveur privé : aucune écriture ({written})`)
	resetWorld(-300)
	local p = newServer("Public")
	local bob = newPlayer(72)
	p.join(bob, newData(100, 2))
	advanceTo(400)
	local total = 0
	for _, e in LOGDS do
		if e.kind == "Set" and e.t >= 0 and string.find(e.name, "_W2950", 1, true) then
			total += 1
		end
	end
	check(total == 0, `rien de changé depuis la dernière écriture : aucune écriture finale ({total})`)
end

section(`A6.8 (R1) écriture du départ ratée, arrivée ailleurs après minuit ({CA_PASS})`)
do
	resetWorld(-300)
	local a, b = newServer("A"), newServer("B")
	local ann = newPlayer(91)
	a.join(ann, newData(100, 2))
	advanceTo(-10)
	a.data[ann].Lifetime.Steals += 7
	a.budget = 0
	local data = a.leave(ann)
	advanceTo(5)
	b.join(ann, data)
	advanceTo(900)
	fixed(steals(2950, ann) == 9, steals(2950, ann) == 2, `9 vols au profil, 9 au classement ({tostring(steals(2950, ann))})`)
	check(rewards(b, ann) == 1, "une récompense")
end

if ON then
	section("A6.9 serveur en avance de 50 s, écriture finale à 235 s")
	resetWorld(-168) -- lectures vers 200 et 320 s réelles
	local ahead, a, b = newServer("Avance", 50), newServer("A"), newServer("B")
	local ann, bob = newPlayer(101), newPlayer(102)
	ahead.join(ann, newData(100, 8))
	b.join(bob, newData(100, 6))
	advanceTo(-10)
	b.budget = 0
	b.data[bob].Lifetime.Steals += 4
	local data = b.leave(bob)
	advanceTo(234)
	a.join(bob, data)
	advanceTo(239)
	check(steals(2950, bob) == 10, `écrit avant 240 s ({tostring(steals(2950, bob))})`)
	advanceTo(900)
	check(string.find(rewardLine(ahead, ann, "Steals"), "#2!", 1, true) ~= nil, `serveur en avance : Ann 2e ({rewardLine(ahead, ann, "Steals")})`)
	check(string.find(rewardLine(a, bob, "Steals"), "#1!", 1, true) ~= nil, `serveur à l'heure : Bob 1er ({rewardLine(a, bob, "Steals")})`)

	section("A6.10 un serveur allumé, un serveur encore coupé")
	resetWorld(-300)
	local new, old = newServer("Neuf"), newServer("Ancien", 0, 0, true)
	ann, bob = newPlayer(103), newPlayer(104)
	new.join(ann, newData(100, 4))
	old.join(bob, newData(100, 6))
	advanceTo(-10)
	new.data[ann].Lifetime.Steals += 4
	new.budget = 0 -- valeur finale écrite tard : l'ancien serveur a déjà lu
	advanceTo(150)
	new.budget = 100
	advanceTo(900)
	check(steals(2950, ann) == 8, "le serveur neuf écrit sa valeur finale")
	-- Limite connue, raison de la consigne de publication : deux premiers.
	check(string.find(rewardLine(new, ann, "Steals"), "#1!", 1, true) ~= nil and string.find(rewardLine(old, bob, "Steals"), "#1!", 1, true) ~= nil, "limite : l'ancien serveur a lu trop tôt, deux premiers")
	local dataAnn, dataBob = new.leave(ann), old.leave(bob)
	old.join(ann, dataAnn)
	new.join(bob, dataBob)
	advanceTo(2000)
	check(rewards(new, ann) + rewards(old, ann) == 1 and rewards(new, bob) + rewards(old, bob) == 1, "une seule récompense chacun, même en changeant de serveur")
end

section(`A6.11 égalités ({CA_PASS})`)
do
	resetWorld(-300)
	local a, b = newServer("A"), newServer("B")
	b.tieDown = true -- la DataStore rend les égalités dans l'autre ordre
	local list = { newPlayer(203), newPlayer(201), newPlayer(202) }
	a.join(list[1], newData(100, 5))
	b.join(list[2], newData(100, 5))
	b.join(list[3], newData(100, 5))
	advanceTo(900)
	check(string.find(rewardLine(b, list[2], "Steals"), "#1!", 1, true) ~= nil and string.find(rewardLine(b, list[3], "Steals"), "#2!", 1, true) ~= nil and string.find(rewardLine(a, list[1], "Steals"), "#3!", 1, true) ~= nil, "mêmes rangs partout : le plus petit UserId d'abord")
	-- 105 joueurs à égalité, 100 places : le 105e n'a rien, et sa semaine est réglée.
	resetWorld(-300)
	STORE[STEALS .. 2950] = {}
	for i = 1, 104 do
		STORE[STEALS .. 2950][tostring(1000 + i)] = 5
	end
	local s = newServer("A")
	local last = newPlayer(1105)
	local data = newData(100, 5)
	s.join(last, data)
	advanceTo(900)
	check(rewards(s, last) == 0 and #data.WeeklyBoard.Pending == 0, `105e à égalité : rien, semaine réglée ({rewards(s, last)}, {#data.WeeklyBoard.Pending})`)
end

---------------------------------------------------------------- A7
local function rewardCase(mode)
	resetWorld(-300)
	local s = newServer("A")
	local ann = newPlayer(81)
	local data = newData(100, 5)
	s.join(ann, data)
	s.giveMode = mode
	advanceTo(700)
	return s, ann, data
end
section(`A7.1 don qui renvoie « rien donné » ({CA_PASS})`)
do
	local s, ann, data = rewardCase("NoContent")
	check(next(data.Items) == nil, "rien donné")
	fixed(data.WeeklyBoard.Rewarded.WeeklySteals == nil and table.find(data.WeeklyBoard.Pending, 2950) ~= nil, data.WeeklyBoard.Rewarded.WeeklySteals == 2950, "récompense pas notée, elle attend")
	s.giveMode = "ok"
	advanceTo(1000)
	local n = 0
	for _ in data.Items do
		n += 1
	end
	fixed(n == 1, n == 0, `donnée au passage suivant ({n})`)
	advanceTo(2000)
	n = 0
	for _ in data.Items do
		n += 1
	end
	fixed(n == 1 and #data.WeeklyBoard.Pending == 0, n == 0, `une seule fois ({n})`)
	check(ann ~= nil, "joueur présent")
end
section(`A7.2 don qui lève une erreur après l'objet ({CA_PASS})`)
do
	local s, ann, data = rewardCase("error-after")
	s.giveMode = "ok"
	advanceTo(1500)
	local back = s.leave(ann)
	local s2 = newServer("B")
	s2.join(ann, back)
	advanceTo(2500)
	local n = 0
	for _ in data.Items do
		n += 1
	end
	check(n == 1, `jamais redonné, même après un changement de serveur ({n} objet)`)
	check(rewards(s, ann) + rewards(s2, ann) == 1, "un seul essai de don")
	local told = 0
	for _, e in s.notifies do
		if e.player == ann and string.find(e.message, "Something went wrong", 1, true) then
			told += 1
		end
	end
	fixed(told == 1, told == 0, `joueur prévenu une fois ({told})`)
end
local function countOf(items)
	local n = 0
	for _ in items do
		n += 1
	end
	return n
end
section(`A7.2 bis (R4) don qui lève une erreur avant l'objet ({CA_PASS})`)
do
	local s, ann, data = rewardCase("error-before")
	check(countOf(data.Items) == 0, "rien créé")
	fixed(data.WeeklyBoard.Rewarded.WeeklySteals == nil and data.WeeklyBoard.Pending[1] == 2950, data.WeeklyBoard.Rewarded.WeeklySteals == 2950, "la semaine attend")
	advanceTo(3000) -- bien plus de 5 essais : rien d'autre n'attend, elle n'est jamais abandonnée
	fixed(data.WeeklyBoard.Pending[1] == 2950 and data.WeeklyBoard.Failed == nil and #s.gives > 10, countOf(data.Items) == 0, `toujours gardée après {#s.gives} essais`)
	s.giveMode = "ok"
	advanceTo(3300)
	fixed(countOf(data.Items) == 1, countOf(data.Items) == 0, `donnée quand l'erreur passe ({countOf(data.Items)})`)
	local back = s.leave(ann)
	local s2 = newServer("B")
	s2.join(ann, back)
	advanceTo(4500)
	fixed(countOf(data.Items) == 1 and #data.WeeklyBoard.Pending == 0, countOf(data.Items) == 0, "une seule fois, même ailleurs")
end
section(`A7.4 (R3) refus qui dure ({CA_PASS})`)
for mode, code in { Invalid = "Invalid", NoContent = "NoContent", ["error-before"] = "Error", ["error-accent"] = "Error" } do
	resetWorld(-300)
	STORE[STEALS .. 2949] = { ["93"] = 5 }
	local s = newServer("A")
	local ann = newPlayer(93)
	local data = newData(100, 5)
	data.WeeklyBoard.Pending = { 2949 }
	s.giveMode = mode
	s.join(ann, data)
	local board = data.WeeklyBoard
	advanceTo(60)
	fixed(board.Failed == nil and board.Pending[1] == 2949, true, `{mode} : pas abandonnée aux premiers essais`)
	advanceTo(1200)
	local failed = board.Failed or {}
	fixed(failed[1] ~= nil and failed[1].Week == 2949 and failed[1].Stat == "WeeklySteals" and failed[1].Rank == 1 and failed[1].Reason == code and utf8.len(failed[1].Reason) ~= nil, board.Failed == nil, `{mode} : la récompense due reste lisible dans le profil`)
	fixed(table.find(board.Pending, 2949) == nil, true, `{mode} : la semaine 2949 ne bloque plus`)
	local told = 0
	for _, e in s.notifies do
		told += if string.find(e.message, "(Steals): #1! Something went wrong", 1, true) then 1 else 0
	end
	fixed(told == #failed, told == 0, `{mode} : joueur prévenu une fois par récompense refusée ({told})`)
	s.giveMode = "ok"
	advanceTo(1500)
	fixed(countOf(data.Items) == 1, true, `{mode} : semaine 2950 pas perdue, donnée ensuite ({countOf(data.Items)})`)
	fixed(#board.Pending == 0 and #failed == 1, true, `{mode} : rien d'autre en attente, {#failed} dans Failed`)
end
section(`A7.4 bis mauvaise Config publiée : « Invalid » pour tout le monde ({CA_PASS})`)
do
	local s, ann, data = rewardCase("Invalid")
	advanceTo(5000)
	fixed(data.WeeklyBoard.Failed == nil and data.WeeklyBoard.Pending[1] == 2950, countOf(data.Items) == 0, `rien n'est perdu après {#s.gives} essais`)
	s.giveMode = "ok"
	advanceTo(5300)
	fixed(rewards(s, ann) > 1 and countOf(data.Items) == 1, countOf(data.Items) == 0, `Config corrigée : donnée ({countOf(data.Items)})`)
end
section(`A7.4 ter dix refus gardés au plus ({CA_PASS})`)
do
	resetWorld(-300)
	STORE[STEALS .. 2949] = { ["96"] = 5 }
	local s = newServer("A")
	local data = newData(100, 5)
	local board = data.WeeklyBoard
	board.Pending, board.Failed = { 2949 }, {}
	for week = 1, 10 do
		table.insert(board.Failed, { Stat = "WeeklySteals", Week = week, Rank = 1, Reason = "Invalid", At = 0 })
	end
	s.giveMode = "NoContent"
	s.join(newPlayer(96), data)
	advanceTo(1200)
	fixed(#board.Failed == 10 and board.Failed[1].Week == 2 and board.Failed[10].Week == 2949, #board.Failed == 10 and board.Failed[1].Week == 1, `10 entrées, la plus vieille partie ({#board.Failed}, première : semaine {board.Failed[1].Week})`)
end
section(`A7.5 deux joueurs refusés, deux lignes dans le journal ({CA_PASS})`)
do
	resetWorld(-300)
	local s = newServer("A")
	for _, id in { 94, 95 } do
		s.join(newPlayer(id), newData(100, 5))
	end
	s.giveMode = "NoContent"
	advanceTo(2000)
	local seen = { ["(94,"] = 0, ["(95,"] = 0 }
	for _, line in s.log do
		for id in seen do
			seen[id] += if string.find(line, id, 1, true) then 1 else 0
		end
	end
	fixed(seen["(94,"] == 1 and seen["(95,"] == 1, true, `chaque joueur nommé une fois ({seen["(94,"]}, {seen["(95,"]})`)
end
section(`A7.3 inventaire plein, comme avant ({CA_PASS})`)
do
	local s, ann, data = rewardCase("InventoryFull")
	check(data.WeeklyBoard.Rewarded.WeeklySteals == nil, "pas notée")
	advanceTo(1500)
	check(#s.notifies == 1, `prévenu une fois ({#s.notifies})`)
	s.giveMode = "ok"
	advanceTo(1800)
	check(rewards(s, ann) >= 2 and next(data.Items) ~= nil and data.WeeklyBoard.Rewarded.WeeklySteals == 2950, "donnée dès qu'il y a de la place")
end

print(`semaine {CA_PASS} : {CHECKS} vérification(s), {FAILS} échec(s)`)
