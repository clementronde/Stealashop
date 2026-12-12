-- Banc fourgonannonce (Cantin, 13/12) : voir run.sh. Le vrai ArmoredVanService, Start joué pas à pas (0,5 s) sur un faux
-- monde : horloge, cycle jour/nuit qui change de phase (listeners appelés comme NightCycleService), camions, aucune
-- arche (un départ = un appel à GetTagged("ZoneGate"), noté avec son heure). Attentes en littéraux (60, 150, 20, marge 2).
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
check(AV.Messages.Delayed == "The armored van waits for daylight.", "C3 texte du départ en attente")

---------------------------------------------------------------- faux monde
local SLOT = 1800 * 1000 -- un départ à l'horaire (multiple de 30 min)
local OFF = { ArmoredVan = true }
local ON = { ArmoredVan = true, ArmoredVanSpawnFix = true }
local DEV = { ArmoredVan = true, ArmoredVanSpawnFixDev = true }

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

-- Fin du jour (alerte) E s après le départ à l'horaire ; nuit de 120 s ; jour suivant.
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
-- Symptôme : une annonce « dans N s » doit être suivie d'un départ dans la seconde qui suit ces N s.
local function promiseKept(w)
	local s = w.soon()
	if s == nil then
		return true
	end
	local n = tonumber(string.match(s.Message, "in (%d+) s!"))
	local due = s.At + (n or 0)
	for _, at in w.gates do
		if at >= due - 0.5 and at <= due + 1 then
			return true
		end
	end
	return false
end

---------------------------------------------------------------- D fin de jour : départ dû moins de 150 s avant l'alerte
-- Attentes (à la main) : départ à l'heure si la fin du jour est au moins 150 s après lui (E ≥ 150), sinon à l'aube
-- suivante + 20 s (E + 170). Annonce allumée : « dans 60 s » seulement si E ≥ 152 (150 + marge de 2 s).
do
	local broken, wrongSoon, wrongGate, offSoon, offSame, banner = {}, {}, {}, 0, 0, {}
	local count = 0
	for E = 40, 260 do
		count += 1
		local on = dayWorld(E, ON)
		local off = dayWorld(E, OFF)
		local expectedGate = if E >= 150 then 0 else E + 170
		if not promiseKept(on) then
			table.insert(broken, E)
		end
		if (on.soon() ~= nil) ~= (E >= 152) then
			table.insert(wrongSoon, E)
		end
		if not near(on.gates[1], expectedGate) or #on.gates ~= 1 then
			table.insert(wrongGate, E)
		end
		if on.soon() and on.soonState ~= "Soon" or not on.soon() and on.soonState ~= nil then
			table.insert(banner, E)
		end
		if off.soon() ~= nil and off.soon().At == -60 then
			offSoon += 1
		end
		if #off.gates == #on.gates and near(off.gates[1], on.gates[1]) and off.said(AV.Messages.Delayed) == on.said(AV.Messages.Delayed) then
			offSame += 1
		end
	end
	check(#broken == 0, `D1 allumé : aucune annonce « dans 60 s » sans départ à l'heure (fin du jour à +{table.concat(broken, ", +")} s)`)
	check(#wrongSoon == 0, `D2 allumé : annonce seulement si l'alerte est au moins 152 s après le départ (écarts : {table.concat(wrongSoon, ", ")})`)
	check(#wrongGate == 0, `D3 allumé : départ à l'heure (E ≥ 150) ou à l'aube + 20 s (écarts : {table.concat(wrongGate, ", ")})`)
	check(#banner == 0, `D4 allumé : bannière « Soon » posée avec l'annonce et seulement avec elle (écarts : {table.concat(banner, ", ")})`)
	check(offSoon == count, `D5 coupé : comme avant, l'annonce part 60 s avant chaque départ ({offSoon}/{count})`)
	check(offSame == count, `D6 coupé et allumé : mêmes départs et mêmes « waits for daylight » ({offSame}/{count})`)
	local w = dayWorld(100, ON)
	check(w.soon() == nil and w.said(AV.Messages.Delayed) and near(w.gates[1], 270), "D7 allumé, alerte 100 s après : pas d'annonce, « waits for daylight » au départ dû, départ à l'aube + 20 s")
	local o = dayWorld(100, OFF)
	check(o.soon() ~= nil and not promiseKept(o) and o.attrs.ArmoredVanState == nil, "D8 coupé (comme avant), alerte 100 s après : annonce « dans 60 s » puis rien à l'heure (le symptôme de Cantin)")
	check(w.errors() == nil and o.errors() == nil, `D9 aucune erreur dans l'horaire ({tostring(w.errors() or o.errors())})`)
end

---------------------------------------------------------------- N nuit au moment de l'annonce
-- Attentes : départ à l'heure si l'aube est au moins 20 s avant lui (N ≤ -20), sinon à N + 20. Allumé : annonce
-- seulement si N ≤ -22 (marge de 2 s).
do
	local broken, wrongSoon, wrongGate, offSoon = {}, {}, {}, 0
	local count = 0
	for N = -95, 40 do
		count += 1
		local on = nightWorld(N, ON)
		local off = nightWorld(N, OFF)
		local expectedGate = if N <= -20 then 0 else N + 20
		if not promiseKept(on) then
			table.insert(broken, N)
		end
		if (on.soon() ~= nil) ~= (N <= -22) then
			table.insert(wrongSoon, N)
		end
		if not near(on.gates[1], expectedGate) or #on.gates ~= 1 or not near(off.gates[1], expectedGate) then
			table.insert(wrongGate, N)
		end
		if off.soon() ~= nil then
			offSoon += 1
		end
	end
	check(#broken == 0, `N1 allumé : aucune annonce sans départ à l'heure (aube à {table.concat(broken, ", ")} s)`)
	check(#wrongSoon == 0, `N2 allumé : annonce seulement si l'aube est au moins 22 s avant le départ (écarts : {table.concat(wrongSoon, ", ")})`)
	check(#wrongGate == 0, `N3 coupé et allumé : départ à l'heure ou à l'aube + 20 s (écarts : {table.concat(wrongGate, ", ")})`)
	check(offSoon == count, `N4 coupé : comme avant, annonce à chaque départ ({offSoon}/{count})`)
end

---------------------------------------------------------------- A alerte de la nuit au moment de l'annonce
do
	local timeline = { { "Day", -5000, -80 }, { "Warning", -80, -50 }, { "Night", -50, 70 }, { "Day", 70, 5000 } }
	local on = world({ features = ON, timeline = timeline, startBefore = 100, runTo = 92 })
	local off = world({ features = OFF, timeline = timeline, startBefore = 100, runTo = 92 })
	check(on.soon() == nil and on.said(AV.Messages.Delayed) and near(on.gates[1], 90), "A1 allumé : alerte, pas d'annonce ; départ à l'aube + 20 s")
	check(off.soon() ~= nil and not promiseKept(off) and near(off.gates[1], 90), "A2 coupé : comme avant (annonce, départ à l'aube + 20 s)")
	-- Nuit raccourcie (couloir vide) : l'aube 25 s avant le départ, il part à l'heure ; allumé, sans annonce (prudence).
	local short = { { "Day", -5000, -70 }, { "Warning", -70, -40 }, { "Night", -40, -25 }, { "Day", -25, 5000 } }
	local s = world({ features = ON, timeline = short, startBefore = 100, runTo = 2 })
	check(s.soon() == nil and near(s.gates[1], 0), "A3 allumé, nuit raccourcie : départ à l'heure sans annonce (alerte au moment de l'annonce)")
end

---------------------------------------------------------------- T camion en jeu au moment de l'annonce
do
	local timeline = { { "Day", -5000, 5000 } }
	local on = world({ features = ON, timeline = timeline, startBefore = 100, runTo = 32, truckUntil = -30 })
	local off = world({ features = OFF, timeline = timeline, startBefore = 100, runTo = 32, truckUntil = -30 })
	check(on.soon() == nil and on.said(AV.Messages.DelayedTruck) and near(on.gates[1], 29.5), `T1 allumé : camion, pas d'annonce ; départ 60 s après le camion ({tostring(on.gates[1])})`)
	check(off.soon() ~= nil and not promiseKept(off) and near(off.gates[1], 29.5), "T2 coupé : comme avant (annonce, départ 60 s après le camion)")
end

---------------------------------------------------------------- S serveur démarré dans la minute qui précède le départ
do
	local timeline = { { "Night", -5000, -5 }, { "Day", -5, 5000 } }
	local on = world({ features = ON, timeline = timeline, startBefore = 10, runTo = 17 })
	local off = world({ features = OFF, timeline = timeline, startBefore = 10, runTo = 17 })
	check(on.soon() == nil and near(on.gates[1], 15), "S1 allumé : aube 5 s avant le départ, pas d'annonce ; départ à l'aube + 20 s")
	check(off.soon() ~= nil and not promiseKept(off), "S2 coupé : comme avant, annonce « dans 10 s » sans départ à l'heure")
end

---------------------------------------------------------------- V variante Dev (jeu DEV, TEST, LAB : Config/ProductIds.IsDev)
do
	local dev = dayWorld(100, DEV, { IsDev = true })
	local prod = dayWorld(100, DEV, nil)
	local good = dayWorld(200, DEV, { IsDev = true })
	check(dev.soon() == nil and near(dev.gates[1], 270), "V1 ArmoredVanSpawnFixDev dans le jeu DEV : allumé")
	check(prod.soon() ~= nil, "V2 ArmoredVanSpawnFixDev hors du jeu DEV : coupé (comme avant)")
	check(good.soon() ~= nil and promiseKept(good) and near(good.gates[1], 0), "V3 allumé, jour long : annonce puis départ à l'heure")
end

print(`{checks} vérification(s), {fails} échec(s)`)
