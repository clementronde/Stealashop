--!nocheck
-- Banc nuitouverte, partie « services » : la vraie règle de nuit de chaque service, prise telle quelle dans son fichier (fonction
-- entière, du titre à son « end » de colonne 0) et exécutée dans un petit monde. Pour chaque cas : la nuit, l'alerte et le jour,
-- rue ouverte (attribut NightStreetOpen) puis coupée. Attentes en littéraux.
local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if not ok then
		fails += 1
		print("  ÉCHEC " .. label)
	elseif VERBOSE then
		print("  ok " .. label)
	end
end
local attributes = {}
local NOW = 1000
local Workspace = {
	GetAttribute = function(_, name) return attributes[name] end,
	SetAttribute = function(_, name, value) attributes[name] = value end,
	GetServerTimeNow = function() return NOW end,
}
local PHASE, LEFT = "Day", 400
local Night = {
	GetPhase = function() return PHASE end,
	GetPhaseEndsAt = function() return NOW + LEFT end,
	IsNight = function() return PHASE == "Night" end,
	IsInCorridor = function() return true end,
}
local function world(open, phase, left)
	attributes = { NightStreetOpen = if open then true else nil, NightPhase = phase, NightFallsAt = NOW + (left or 400) }
	PHASE, LEFT = phase, left or 400
end
local function S(name) return SOURCES[`server/Services/{name}Service.luau`] end
-- Fonction entière `head` de `source`.
local function fn(source, head)
	local from = string.find(source, "\n" .. head, 1, true)
	assert(from, "introuvable : " .. head)
	local _, to = string.find(source, "\nend\n", from, true)
	return string.sub(source, from + 1, to)
end
-- Texte de `a` à `b` compris.
local function between(source, a, b)
	local from = string.find(source, a, 1, true)
	assert(from, "introuvable : " .. a)
	local _, to = string.find(source, b, from, true)
	assert(to, "introuvable : " .. b)
	return string.sub(source, from, to)
end
local function run(code, env)
	local chunk, err = loadstring(code)
	assert(chunk, err)
	setfenv(chunk, setmetatable(env, { __index = getfenv(0) }))
	return chunk()
end
local function base(extra)
	local env = { Workspace = Workspace, NightCycleService = Night, Features = { NightCycle = true }, os = { clock = function() return 500 end, time = function() return 500 end }, log = function() end }
	for k, v in extra or {} do env[k] = v end
	return env
end
local OPEN = { true, false }
local function tag(open) return if open then "ouverte" else "coupée" end

for _, open in OPEN do
	-- Camion ------------------------------------------------------------------------------------------------------
	local env = base({ dayStartedAt = 0, TruckEvent = { MinDayLeft = 60, DawnDelay = 30, Messages = { LeftNight = "x" } }, chrono = { Number = 1 }, gone = 0 })
	env.endChrono = function() env.gone += 1 end
	local truck = run(fn(S("TruckEvent"), "local function daySpawnAllowed") .. fn(S("TruckEvent"), "local function onPhaseChanged") .. "\nreturn { allowed = daySpawnAllowed, phase = onPhaseChanged }", env)
	world(open, "Night", 90)
	check(truck.allowed() == open, `camion, nuit, rue {tag(open)} : apparition {truck.allowed()}`)
	world(open, "Warning", 20)
	check(truck.allowed() == open, `camion, alerte, rue {tag(open)}`)
	world(open, "Day", 400)
	check(truck.allowed() == true, `camion, plein jour, rue {tag(open)} : permis`)
	world(open, "Warning", 30) truck.phase("Warning", "Day")
	world(open, "Night", 120) truck.phase("Night", "Warning")
	check(env.gone == (if open then 0 else 2), `camion en jeu quand la nuit tombe, rue {tag(open)} : retiré {env.gone} fois`)

	-- Fourgon -----------------------------------------------------------------------------------------------------
	env = base({ dayStartedAt = 0, ArmoredVan = { DawnDelay = 20, TravelTime = 150 }, van = { Id = 1 }, gone = 0 })
	env.escape = function() env.gone += 1 end
	local van = run(fn(S("ArmoredVan"), "local function streetOpen") .. fn(S("ArmoredVan"), "local function dayAllows") .. fn(S("ArmoredVan"), "local function onPhaseChanged") .. "\nreturn { allows = dayAllows, phase = onPhaseChanged }", env)
	world(open, "Night", 90)
	check(van.allows() == open, `fourgon, nuit, rue {tag(open)}`)
	world(open, "Day", 100)
	check(van.allows() == open, `fourgon, 100 s avant l'alerte (trajet 150 s), rue {tag(open)}`)
	world(open, "Warning", 30) van.phase("Warning", "Day")
	check(env.gone == (if open then 0 else 1), `fourgon en route à l'alerte, rue {tag(open)} : échappé {env.gone} fois`)
	-- Le départ de 520 s, annoncé puis dû la nuit.
	env = base({
		dayStartedAt = 0, truckSeenAt = -1000, announcedSlot = nil, startedSlot = 460, pending = false, van = nil, SPAWN_FIX = true, IS_DEV = false, said = {}, states = {}, spawned = 0,
		SOON_MARGIN = 1, os = { clock = function() return 500 end, time = function() return 500 end },
		ArmoredVan = { DawnDelay = 20, TravelTime = 150, Period = 60, WarnBefore = 30, Messages = { Soon = "soon %d", SoonDetail = "", Delayed = "delayed", DelayedTruck = "truck" } },
		truckInPlay = function() return false end,
	})
	env.ArmoredVanService = { NextDeparture = function() return env.slot end, TruckAllowsVan = function() return true end }
	env.slot = 520
	env.announce = function(text) table.insert(env.said, text) end
	env.setState = function(state) table.insert(env.states, state or "-") end
	env.spawnVan = function() env.spawned += 1 return true end
	env.Arrival = { On = function() return false end } -- sans la scène de caméra (L-1029, banc fourgon2612)
	local step = run(fn(S("ArmoredVan"), "local function streetOpen") .. fn(S("ArmoredVan"), "local function dayAllows") .. fn(S("ArmoredVan"), "function ArmoredVanService.LeavesOnTime") .. fn(S("ArmoredVan"), "local function callVan") .. fn(S("ArmoredVan"), "local function step") .. "\nreturn step", env)
	world(open, "Night", 90)
	step()
	check((env.states[1] == "Soon") == open and (env.said[1] == "soon 20") == open, `fourgon annoncé la nuit, rue {tag(open)}`)
	env.slot = 580
	step()
	check(env.spawned == (if open then 1 else 0), `fourgon parti à son heure la nuit, rue {tag(open)} : {env.spawned}`)

	-- Fortune Tower -----------------------------------------------------------------------------------------------
	env = base({ dayStartedAt = 0, TRUCK_TAG = "t", FortuneTower = { MinPlayers = 1, MinDayLeft = 200, DawnDelay = 30, Messages = { SealedNight = "x" } }, current = { State = "Active", Number = 1 }, gone = 0,
		Players = { GetPlayers = function() return { 1 } end }, CollectionService = { GetTagged = function() return {} end } })
	env.removeVault = function() env.gone += 1 end
	local tower = run(fn(S("FortuneTower"), "local function spawnBlocker") .. fn(S("FortuneTower"), "local function onPhaseChanged") .. "\nreturn { blocker = spawnBlocker, phase = onPhaseChanged }", env)
	world(open, "Night", 90)
	check((tower.blocker() == nil) == open, `Fortune Tower, nuit, rue {tag(open)}`)
	world(open, "Warning", 30) tower.phase("Warning", "Day")
	check(env.gone == (if open then 0 else 1), `Fortune Tower en jeu à l'alerte, rue {tag(open)} : refermée {env.gone} fois`)

	-- Événements à thème, colline ---------------------------------------------------------------------------------
	env = base({ NIGHT_FALLS_ATTRIBUTE = "NightFallsAt", cleared = 0 })
	env.clearWave = function() env.cleared += 1 end
	Night.OnPhaseChanged = function(f) env.listener = f end
	run("local M = {}\n" .. between(S("EventActions"), "\tNightCycleService.OnPhaseChanged(function(phase: string)", "\n\tend)\n"), env)
	local left = run(fn(S("EventActions"), "local function dayLeft") .. "\nreturn dayLeft", env)
	world(open, "Night", 90)
	check((left() >= 45) == open, `vague d'événement la nuit, rue {tag(open)}`)
	env.listener("Night")
	check(env.cleared == (if open then 0 else 1), `vague en cours quand la nuit tombe, rue {tag(open)} : effacée {env.cleared} fois`)
	world(open, "Day", 40)
	check((left() >= 45) == open, `vague 40 s avant la nuit, rue {tag(open)}`)
	env = base({ NIGHT_FALLS_ATTRIBUTE = "NightFallsAt", finished = 0, owed = {}, nextOwedAt = 0, WHO = "x", current = nil,
		Hill = { EventId = "HillKing" }, LiveEvents = { EndsAtAttribute = "LiveEnds", IdAttribute = "LiveId" }, EventService = { Stop = function() end }, score = function() end, announceLeader = function() end })
	env.finish = function() env.finished += 1 end
	env.round = { EndsAt = NOW + 60, Bounds = { IsDescendantOf = function() return true end } }
	local hill = run(fn(S("Hill"), "local function dayLeft") .. fn(S("Hill"), "local function step") .. "\nreturn { left = dayLeft, step = step }", env)
	world(open, "Night", 90)
	check((hill.left() >= 60) == open, `colline lancée la nuit, rue {tag(open)}`)
	attributes.LiveEnds, attributes.LiveId = NOW + 60, "HillKing"
	hill.step()
	check(env.finished == (if open then 0 else 1), `manche en cours la nuit, rue {tag(open)} : arrêtée {env.finished} fois`)

	-- Pluie, potions ----------------------------------------------------------------------------------------------
	env = base({ raining = true, nextDropAt = 0, drops = 0, ItemRain = { EventId = "ItemRain", DropEvery = 1, PauseAtNight = true, MaxOnGround = 10 }, LiveEvents = { IdAttribute = "LiveId" }, countOnGround = function() return 0 end })
	env.dropOne = function() env.drops += 1 end
	local rain = run(fn(S("ItemRain"), "local function step") .. "\nreturn step", env)
	world(open, "Night", 90)
	attributes.LiveId = "ItemRain"
	rain()
	check(env.drops == (if open then 1 else 0), `pluie la nuit, rue {tag(open)} : {env.drops} objet`)
	env = base({ accumulated = 0, TICK = 0.1, now = function() return 1 end, states = { [1] = {} }, got = nil, warnOnce = error })
	env.stepPlayer = function(_, _, _, night) env.got = night end
	local potion = run(fn(S("Potion"), "local function step(") .. "\nreturn step", env)
	world(open, "Night", 90)
	potion(1)
	check(env.got == not open, `potions la nuit, rue {tag(open)} : pause {env.got}`)

	-- Passants, témoins, foule --------------------------------------------------------------------------------------
	for _, name in { "Passerby", "Witness" } do
		env = base({ last = nil, isNight = Night.IsNight })
		env.onPhase = function(f) env.listener = f end
		env.setNight = function(night) env.last = night end
		world(open, "Day", 90)
		run(between(S(name), "\t\t\tlocal function gone(): boolean", "\t\t\tif gone() then") .. " setNight(true) end", env)
		check(env.last == nil, `{name} au départ de jour, rue {tag(open)} : présents`)
		world(open, "Night", 90)
		env.listener()
		check(env.last == not open, `{name} la nuit, rue {tag(open)} : retirés {env.last}`)
		world(open, "Day", 400)
		env.listener()
		check(env.last == false, `{name} à l'aube, rue {tag(open)} : présents`)
	end
	env = base({ CROWD = { AtNight = false }, NIGHT_PHASE = "NightPhase", Players = { LocalPlayer = { GetAttribute = function() return nil end } } }) -- ULTRA PERFORMANCE éteint (Cantin 25/12)
	local crowd = run(fn(SOURCES["client/Controllers/WitnessCrowdController.luau"], "local function crowdOff") .. "\nreturn crowdOff", env)
	world(open, "Night", 90)
	check(crowd() == not open, `foule la nuit, rue {tag(open)}`)
	world(open, "Day", 90)
	check(crowd() == false, `foule le jour, rue {tag(open)}`)

	-- Déguisement, admin --------------------------------------------------------------------------------------------
	env = base({ sessions = { [1] = { humanoid = 1, endsAt = 9999, zone = 1 } }, ended = nil, bodyOf = function() return { Position = 0 }, 1 end, GuardService = { IsInSafeZone = function() return false end }, zoneAt = function() return 1 end, Disguise = { LeaveGrace = 5 } })
	env.finish = function(_, why) env.ended = why end
	local code = fn(S("Disguise"), "local function step")
	-- Seulement la décision de nuit : la suite (dénonciation) n'est pas rejouée.
	code = string.gsub(code, "\t\telse\n\t\t\tlocal position = root%.Position.-\nend\n", "\t\tend\n\tend\nend\n")
	local disguise = run(code .. "\nreturn step", env)
	world(open, "Night", 90)
	disguise()
	check(env.ended == (if open then nil else "Night"), `déguisé la nuit, rue {tag(open)} : {env.ended}`)
	env = base({ eventGuardsOn = function() return true end, fixesOn = function() return false end, realEnv = function() return "DEV" end, simulatedProd = function() return false end, vanActive = function() return false end, truckActive = function() return false end })
	local refusal = run(fn(S("Admin"), "local function vehicleRefusal") .. "\nreturn vehicleRefusal", env)
	world(open, "Night", 90)
	check((refusal("Truck") == nil) == open and (refusal("Van") == nil) == open, `admin lance un véhicule la nuit, rue {tag(open)}`)

	-- Tuto ----------------------------------------------------------------------------------------------------------
	env = base({ Late = {}, Tutorial = { Fixes = { NightSoon = 8 } }, serverNow = function() return NOW end, npcPayload = function() return nil end, machinePoint = function() return "tapis" end, TREADMILL_TAG = "x" })
	local tuto = run(fn(S("Tutorial"), "function Late.phase") .. fn(S("Tutorial"), "function Late.nightSoon") .. fn(S("Tutorial"), "local function v7Night") .. "\nreturn { soon = Late.nightSoon, v7 = v7Night }", env)
	world(open, "Warning", 5)
	check(tuto.soon() == not open, `tuto, nuit dans 5 s, rue {tag(open)}`)
	world(open, "Night", 90)
	check(tuto.soon() == not open, `tuto, nuit, rue {tag(open)}`)
	local hint, target = tuto.v7({ player = 1 }, nil, "vitrine")
	check(hint == (if open then nil else "NightTrain") and target == (if open then "vitrine" else "tapis"), `tuto, cible dans la rue la nuit, rue {tag(open)} : {hint}, {target}`)
end

-- Plus aucune lecture de la phase hors de Late.phase dans le tuto.
local _, reads = string.gsub(S("Tutorial"), "NightCycleService%.GetPhase%(%)", "")
check(reads == 1, `tuto : une seule lecture de la phase, dans Late.phase ({reads})`)

-- Écran de chargement -----------------------------------------------------------------------------------------------
do
	local config = run(SOURCES["first/LoadingConfig.luau"], {})
	local screen = SOURCES["first/LoadingScreen.local.luau"]
	for _, case in { { false, true, true, true }, { false, true, false, false }, { true, false, false, true }, { false, false, true, false } } do
		local features, ids = { NightStreetOpen = case[1], NightStreetOpenDev = case[2] }, { IsDev = case[3] }
		local folder = { WaitForChild = function() return features end, FindFirstChild = function() return ids end }
		local env = { require = function(x) return x end, tips = config.Tips, Config = config, prefix = "TIP: ", tip = { Text = "TIP: At night a wall closes the street. Rob the stores before it rises!" }, shared = { WaitForChild = function() return folder end } }
		local api = run(fn(screen, "local function readFeature") .. fn(screen, "local function replaceTip") .. between(screen, "\t\t\tif readFeature(shared, \"NightStreetOpen\") then", "\n\t\t\tend") .. "\nreturn tips", env)
		local wall, restock = false, false
		for _, text in api do
			wall = wall or string.find(text, "wall closes the street", 1, true) ~= nil
			restock = restock or text == "Every store restocks at nightfall and at dawn. Be the first one in!"
			check(#text <= 115, "astuce de 115 caractères au plus")
		end
		check((string.find(env.tip.Text, "restocks", 1, true) ~= nil) == case[4], "astuce déjà à l'écran changée tout de suite, seulement si allumé")
		check(wall == not case[4] and restock == case[4], `astuce du mur ({case[1]}, {case[2]}, DEV {case[3]}) : {if case[4] then "remplacée" else "gardée"}`)
	end
end

print(`{checks} vérification(s), {fails} échec(s)`)
