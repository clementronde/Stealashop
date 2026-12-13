-- Banc evdecisions, partie fourgon (décision n° 11 de Cantin, 13/12 ; Features.AdminEventCleanup / AdminEventCleanupDev) :
-- le départ du fourgon blindé qui doit attendre annonçait « The armored van waits for daylight. », même de jour (départ
-- dû moins de 150 s avant l'alerte, ou juste après l'aube). Allumé : « The armored van comes back after the night. » quand
-- il ne partira qu'après la nuit, « The armored van leaves in a few seconds. » juste après l'aube. Départs inchangés.
-- Faux monde copié du banc fourgonannonce (tools/ironix/bancs/fourgonannonce-banc/tests.luau, lignes 1 à 205, 13/12) :
-- le vrai ArmoredVanService, Start joué pas à pas, cycle jour/nuit qui change de phase, camions, départs notés (appel à
-- GetTagged("ZoneGate")). Attentes en littéraux (TravelTime 150, DawnDelay 20, textes).
local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC " .. label)
	end
end
local function load(source, name, env)
	local fn = assert(loadstring(source, name))
	setfenv(fn, setmetatable(env or {}, { __index = _G }))
	return fn()
end
local function signal()
	return { Connect = function()
		return { Disconnect = function() end }
	end }
end
local identity = function(m)
	return m
end
local function stub()
	return setmetatable({}, { __index = function()
		return function() end
	end })
end

local DeepFreeze = load(FREEZE_SOURCE, "DeepFreeze")
local AV = load(AVCFG_SOURCE, "ArmoredVan", {
	script = { Parent = { DeepFreeze = DeepFreeze } },
	require = identity,
	Vector3 = { new = function(x, y, z)
		return { X = x, Y = y, Z = z }
	end },
	Vector2 = { new = function(x, y)
		return { X = x, Y = y }
	end },
})

---------------------------------------------------------------- C valeurs supposées par les attentes
local SOON_PREFIX = "The armored van drives through the corridor in "
check(string.format(AV.Messages.Soon, 60) == SOON_PREFIX .. "60 s!", "C1 texte de l'annonce « dans 60 s »")
check(AV.WarnBefore == 60 and AV.TravelTime == 150 and AV.DawnDelay == 20 and AV.TruckGap == 60, "C2 valeurs des attentes : WarnBefore 60, TravelTime 150, DawnDelay 20, TruckGap 60")
check(AV.Messages.Delayed == "The armored van waits for daylight.", "C3 texte du départ en attente (coupé)")
local AFTER_NIGHT = "The armored van comes back after the night."
local DAWN = "The armored van leaves in a few seconds."
local DAYLIGHT = "The armored van waits for daylight."
local TRUCK = "The armored van waits for the truck to leave."
check(AV.Messages.AfterNight == AFTER_NIGHT and AV.Messages.DelayedDawn == DAWN and AV.Messages.DelayedTruck == TRUCK, "C4 textes AfterNight, DelayedDawn, DelayedTruck")

---------------------------------------------------------------- faux monde
local SLOT = 1800 * 1000 -- un départ à l'horaire (multiple de 30 min)
-- Interrupteurs : comme la PROD (ArmoredVanSpawnFix coupé) ; *_FIX : avec l'annonce corrigée (comme le DEV).
local OFF = { ArmoredVan = true }
local ON = { ArmoredVan = true, AdminEventCleanup = true }
local OFF_FIX = { ArmoredVan = true, ArmoredVanSpawnFix = true }
local ON_FIX = { ArmoredVan = true, ArmoredVanSpawnFix = true, AdminEventCleanup = true }
local DEV = { ArmoredVan = true, AdminEventCleanupDev = true }

-- opts : features, productIds?, timeline = { { phase, de, à } } (s par rapport au départ), startBefore, runTo,
-- truckUntil? (un camion en jeu jusqu'à cette heure).
local function world(opts)
	local w = { clock = 0, base = SLOT - opts.startBefore, attrs = {}, gates = {}, announces = {}, warns = {}, listeners = {}, soonState = nil }
	local function rel()
		return w.base + w.clock - SLOT
	end
	local function entry()
		local t = rel()
		for _, e in opts.timeline do
			if e[2] <= t and t < e[3] then
				return e
			end
		end
		error("faux cycle : pas de phase à " .. t)
	end
	w.phase = entry()[1]
	local truck = { IsDescendantOf = function()
		return true
	end }
	local fakeOs = setmetatable({
		time = function()
			return math.floor(w.base + w.clock)
		end,
		clock = function()
			return w.clock
		end,
	}, { __index = os })
	local Workspace = {
		GetServerTimeNow = function()
			return w.base + w.clock
		end,
		SetAttribute = function(_, k, v)
			w.attrs[k] = v
		end,
		GetAttribute = function(_, k)
			return w.attrs[k]
		end,
		GetAttributeChangedSignal = function()
			return signal()
		end,
		FindFirstChild = function() end,
	}
	local services = {
		CollectionService = {
			GetTagged = function(_, tag)
				if tag == "EventTruck" then
					return if opts.truckUntil and rel() < opts.truckUntil then { truck } else {}
				elseif tag == "ZoneGate" then
					table.insert(w.gates, rel()) -- un départ (spawnVan cherche son trajet)
				end
				return {}
			end,
			AddTag = function() end,
		},
		Players = { GetPlayers = function()
			return {}
		end, GetPlayerByUserId = function() end },
		ReplicatedStorage = {
			Shared = {
				Config = { ArmoredVan = AV, Features = opts.features, ProductIds = opts.productIds, Items = { ById = {} }, Mutations = {}, Rarities = { ById = {} }, Zones = {} },
				Announce = { send = function(message)
					table.insert(w.announces, { Message = message, At = rel() })
					if string.sub(message, 1, #SOON_PREFIX) == SOON_PREFIX then
						w.soonState = "pending" -- lu après le pas : état de la bannière posé juste après l'annonce
					end
				end },
				Format = stub(),
				Net = { Net = stub() },
			},
			FindFirstChild = function() end,
		},
		RunService = { IsStudio = function()
			return false
		end, Heartbeat = signal() },
		ServerStorage = { FindFirstChild = function() end },
		Workspace = Workspace,
	}
	local night = {
		GetPhase = function()
			return entry()[1]
		end,
		GetPhaseEndsAt = function()
			return SLOT + entry()[3]
		end,
		OnPhaseChanged = function(listener)
			table.insert(w.listeners, listener)
		end,
	}
	local S = load(AV_SOURCE, "ArmoredVanService", {
		game = { GetService = function(_, n)
			return services[n] or stub()
		end },
		script = { Parent = { DataService = stub(), NightCycleService = night, ToolService = stub(), UnboxService = stub(), WindowService = stub(), FindFirstChild = function() end } },
		require = identity,
		os = fakeOs,
		task = {
			wait = function(dt)
				w.clock += dt
				coroutine.yield()
			end,
			delay = function() end,
		},
		print = function() end,
		warn = function(message)
			table.insert(w.warns, tostring(message))
		end,
	})
	S.Init()
	local co = coroutine.create(S.Start)
	assert(coroutine.resume(co))
	while rel() < opts.runTo do
		local e = entry()
		if e[1] ~= w.phase then
			local previous = w.phase
			w.phase = e[1]
			for _, listener in w.listeners do
				listener(e[1], previous)
			end
		end
		local ok, err = coroutine.resume(co)
		assert(ok, err)
		if w.soonState == "pending" then
			w.soonState = w.attrs.ArmoredVanState or "nil"
		end
	end
	function w.soon()
		for _, a in w.announces do
			if string.sub(a.Message, 1, #SOON_PREFIX) == SOON_PREFIX then
				return a
			end
		end
		return nil
	end
	function w.said(message)
		for _, a in w.announces do
			if a.Message == message then
				return true
			end
		end
		return false
	end
	function w.errors()
		for _, m in w.warns do
			if string.find(m, "tick", 1, true) then
				return m
			end
		end
		return nil
	end
	return w
end

-- Fin du jour (alerte) E s après le départ à l'horaire ; nuit de 120 s ; jour suivant (comme fourgonannonce).
local function dayWorld(E, features, productIds)
	return world({
		features = features,
		productIds = productIds,
		timeline = { { "Day", -5000, E }, { "Warning", E, E + 30 }, { "Night", E + 30, E + 150 }, { "Day", E + 150, E + 5000 } },
		startBefore = 100,
		runTo = math.max(2, E + 172),
	})
end
-- Aube N s après le départ à l'horaire (négatif : avant) ; le serveur démarre de nuit, 100 s avant le départ.
local function nightWorld(N, features)
	return world({
		features = features,
		timeline = { { "Night", -5000, N }, { "Day", N, N + 450 }, { "Warning", N + 450, N + 480 }, { "Night", N + 480, N + 5000 } },
		startBefore = 100,
		runTo = math.max(2, N + 22),
	})
end
local function near(a, b)
	return a ~= nil and b ~= nil and math.abs(a - b) <= 0.5
end
-- Textes d'attente annoncés (dans l'ordre), séparés par « | » ; "" si aucun.
local WAITS = { [DAYLIGHT] = true, [AFTER_NIGHT] = true, [DAWN] = true, [TRUCK] = true }
local function waits(w)
	local list = {}
	for _, a in w.announces do
		if WAITS[a.Message] then
			table.insert(list, a.Message)
		end
	end
	return table.concat(list, " | ")
end
local function gatesText(w)
	local list = {}
	for _, at in w.gates do
		table.insert(list, tostring(at))
	end
	return table.concat(list, ",")
end

---------------------------------------------------------------- D fin de jour : départ dû moins de 150 s avant l'alerte
-- Attentes (à la main) : E < 150 : il attend, de jour, et part à l'aube suivante + 20 s (E + 170) ; coupé : « waits for
-- daylight » (le défaut : il fait jour) ; allumé : « comes back after the night ». E ≥ 150 : départ à l'heure, aucun texte.
do
	local wrongOn, wrongOff, wrongGate, wrongFix = {}, {}, {}, {}
	for E = 40, 260 do
		local on, off = dayWorld(E, ON), dayWorld(E, OFF)
		local expectOn = if E < 150 then AFTER_NIGHT else ""
		local expectOff = if E < 150 then DAYLIGHT else ""
		local expectedGate = if E >= 150 then 0 else E + 170
		if waits(on) ~= expectOn then
			table.insert(wrongOn, E)
		end
		if waits(off) ~= expectOff then
			table.insert(wrongOff, E)
		end
		if #on.gates ~= 1 or #off.gates ~= 1 or not near(on.gates[1], expectedGate) or not near(off.gates[1], expectedGate) then
			table.insert(wrongGate, E)
		end
		if E % 20 == 0 then
			local fix = dayWorld(E, ON_FIX)
			if waits(fix) ~= expectOn or not near(fix.gates[1], expectedGate) then
				table.insert(wrongFix, E)
			end
		end
	end
	check(#wrongOn == 0, `D1 allumé : « comes back after the night » pour un départ dû moins de 150 s avant l'alerte, rien sinon (écarts : {table.concat(wrongOn, ", ")})`)
	check(#wrongOff == 0, `D2 coupé : « waits for daylight » en plein jour, comme avant (écarts : {table.concat(wrongOff, ", ")})`)
	check(#wrongGate == 0, `D3 coupé et allumé : mêmes départs, à l'heure (E ≥ 150) ou à l'aube + 20 s (écarts : {table.concat(wrongGate, ", ")})`)
	check(#wrongFix == 0, `D4 allumé avec ArmoredVanSpawnFix : mêmes textes et départs (écarts : {table.concat(wrongFix, ", ")})`)
	local w = dayWorld(100, ON)
	check(w.phase ~= nil and waits(w) == AFTER_NIGHT and near(w.gates[1], 270), `D5 allumé, alerte 100 s après le départ dû : « comes back after the night », départ à l'aube + 20 s ({waits(w)} ; {gatesText(w)})`)
	check(w.errors() == nil, `D6 aucune erreur dans l'horaire ({tostring(w.errors())})`)
end

---------------------------------------------------------------- N nuit, puis aube juste avant ou après le départ dû
-- Attentes : N ≤ -20 : à l'heure, aucun texte. -20 < N ≤ 0 : il fait jour depuis moins de 20 s, départ à N + 20 :
-- allumé « leaves in a few seconds ». N > 0 : nuit au départ dû, départ à N + 20 : allumé « comes back after the night ».
-- Coupé : « waits for daylight » dans les deux cas, comme avant.
do
	local wrongOn, wrongOff, wrongGate = {}, {}, {}
	for N = -95, 40 do
		local on, off = nightWorld(N, ON), nightWorld(N, OFF)
		local expectOn = if N <= -20 then "" elseif N <= 0 then DAWN else AFTER_NIGHT
		local expectOff = if N <= -20 then "" else DAYLIGHT
		local expectedGate = if N <= -20 then 0 else N + 20
		if waits(on) ~= expectOn then
			table.insert(wrongOn, N)
		end
		if waits(off) ~= expectOff then
			table.insert(wrongOff, N)
		end
		if #on.gates ~= 1 or not near(on.gates[1], expectedGate) or not near(off.gates[1], expectedGate) then
			table.insert(wrongGate, N)
		end
	end
	check(#wrongOn == 0, `N1 allumé : « leaves in a few seconds » juste après l'aube, « comes back after the night » de nuit (écarts : {table.concat(wrongOn, ", ")})`)
	check(#wrongOff == 0, `N2 coupé : « waits for daylight », comme avant (écarts : {table.concat(wrongOff, ", ")})`)
	check(#wrongGate == 0, `N3 coupé et allumé : départ à l'heure ou à l'aube + 20 s (écarts : {table.concat(wrongGate, ", ")})`)
end

---------------------------------------------------------------- A alerte de la nuit au moment du départ dû
do
	local timeline = { { "Day", -5000, -80 }, { "Warning", -80, -50 }, { "Night", -50, 70 }, { "Day", 70, 5000 } }
	local on = world({ features = ON, timeline = timeline, startBefore = 100, runTo = 92 })
	local off = world({ features = OFF, timeline = timeline, startBefore = 100, runTo = 92 })
	check(waits(on) == AFTER_NIGHT and near(on.gates[1], 90), `A1 allumé, nuit au départ dû : « comes back after the night », départ à l'aube + 20 s ({waits(on)})`)
	check(waits(off) == DAYLIGHT and near(off.gates[1], 90), `A2 coupé : « waits for daylight », même départ ({waits(off)})`)
	local warning = { { "Day", -5000, -10 }, { "Warning", -10, 20 }, { "Night", 20, 140 }, { "Day", 140, 5000 } }
	local w = world({ features = ON, timeline = warning, startBefore = 100, runTo = 162 })
	check(waits(w) == AFTER_NIGHT and near(w.gates[1], 160), `A3 allumé, alerte au départ dû : « comes back after the night » ({waits(w)} ; {gatesText(w)})`)
end

---------------------------------------------------------------- T camion en jeu au départ dû : texte du camion inchangé
do
	local timeline = { { "Day", -5000, 5000 } }
	local on = world({ features = ON, timeline = timeline, startBefore = 100, runTo = 32, truckUntil = -30 })
	local off = world({ features = OFF, timeline = timeline, startBefore = 100, runTo = 32, truckUntil = -30 })
	check(waits(on) == TRUCK and waits(off) == TRUCK and near(on.gates[1], 29.5) and near(off.gates[1], 29.5), `T1 camion : « waits for the truck to leave », coupé et allumé, départ 60 s après le camion ({waits(on)})`)
end

---------------------------------------------------------------- S serveur démarré dans la minute qui précède le départ
do
	local timeline = { { "Night", -5000, -5 }, { "Day", -5, 5000 } }
	local on = world({ features = ON, timeline = timeline, startBefore = 10, runTo = 17 })
	check(waits(on) == DAWN and near(on.gates[1], 15), `S1 allumé, aube 5 s avant le départ dû : « leaves in a few seconds », départ 15 s après ({waits(on)} ; {gatesText(on)})`)
end

---------------------------------------------------------------- V variante Dev (jeu DEV, TEST, LAB : Config/ProductIds.IsDev)
do
	local dev = dayWorld(100, DEV, { IsDev = true })
	local prod = dayWorld(100, DEV, nil)
	check(waits(dev) == AFTER_NIGHT, `V1 AdminEventCleanupDev dans le jeu DEV : allumé ({waits(dev)})`)
	check(waits(prod) == DAYLIGHT, `V2 AdminEventCleanupDev hors du jeu DEV : coupé, comme avant ({waits(prod)})`)
end

print(`partie fourgon : {checks} vérification(s), {fails} échec(s)`)
