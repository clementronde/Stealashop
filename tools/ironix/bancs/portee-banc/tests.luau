-- Scénarios du banc portee (voir run.sh) : à la suite du début de zones8a12-banc/tests.luau (check, same, near, world).
local V3 = {}
V3.__index = function(self, k)
	if k == "Magnitude" then return math.sqrt(self.X ^ 2 + self.Y ^ 2 + self.Z ^ 2) end
	return nil
end
V3.__sub = function(a, b) return setmetatable({ X = a.X - b.X, Y = a.Y - b.Y, Z = a.Z - b.Z, IsV3 = true }, V3) end
Vector3 = { new = function(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0, IsV3 = true }, V3) end }
local OPEN = { "Zone7", "Zone8", "Zone9", "Zone10", "Zone11" }

-- Joueurs : dégâts et Speed des panneaux (notes du 22/12) ; la zone 6 demande deux fois sa force pour un joueur seul.
local function player(damage, speed)
	return { GetAttribute = function(_, key) return if key == "Damage" then damage elseif key == "ShownSpeed" then speed else nil end }
end
local NEW = player(1, 0) -- débutant aux poings
local LOST = player(nil, nil) -- profil pas chargé
local FULL11 = player(1.024e9, 900e15) -- Morning Star, panneau de la zone 11
local FULL8 = player(16e6, 800e12) -- Fish Bone, panneau de la zone 8
local STRONG = player(1e15, 100e6) -- très fort mais lent : sa Speed l'arrête en zone 4 (60 M), la 5 demande 19 B

local PRESENT = {}
local function reachOf(W)
	local AdvicePanel, Zones = W.shared("AdvicePanel"), W.config("Zones")
	return W.extract("shared/EventReach.luau", "local Players = game", "return EventReach", {
		game = { GetService = function() return { GetPlayers = function() return PRESENT end } end },
		script = { Parent = { WaitForChild = function(_, name) return if name == "AdvicePanel" then AdvicePanel else { WaitForChild = function() return Zones end } end } },
		require = function(module) return module end,
	})
end
-- Générateur commun : la suite des appels et de leurs résultats est gardée.
local function recorder(seed)
	local state, log = seed, {}
	return { NextInteger = function(_, low, high)
		state = (state * 48271) % 2147483647
		local value = low + state % (high - low + 1)
		table.insert(log, `{low}-{high}:{value}`)
		return value
	end }, log
end
-- `blocked` : zones sans place ce coup-ci.
local function actions(W, source, seed, blocked)
	local random, log = recorder(seed)
	local env = {
		Zones = W.config("Zones"), random = random, SPOT_TRIES = 3, Config = { CenterClearance = 8 }, warnOnce = function() end, EventReach = reachOf(W),
		ItemRainService = { FindSpotIn = function(wanted) table.insert(log, "place " .. wanted.Zone); return if blocked and blocked[wanted.Zone] then nil else "sol" end },
	}
	return W.extract(source, "local function pickPlace(", "\nend\n", env, "\nreturn pickPlace"), log
end
local function truck(W, source, seed)
	local random, log = recorder(seed)
	return W.extract(source, "local function randomZone(", "\nend\n", { TruckEvent = W.config("TruckEvent"), random = random, EventReach = reachOf(W) }, "\nreturn randomZone"), log
end
local NOW = { actions = "server/Services/EventActionsService.luau", truck = "server/Services/TruckEventService.luau" }

-- 1. Zones 7 à 12 fermées (PROD, et DEV tout éteint) : la même suite de tirages qu'avant, quels que soient les présents ------------------
for tag, W in { PROD = world({}, 0), ["DEV, zones neuves éteintes"] = world({}, DEV_GAME) } do
	local reach = reachOf(W)
	for name, present in { personne = {}, ["un débutant"] = { NEW }, ["tous niveaux"] = { NEW, STRONG, FULL11 } } do
		PRESENT = present
		local here = `{tag}, {name}`
		same(reach.Last(), nil, here .. " : aucune limite")
		local rain = W.config("ItemRain").Zones
		check(reach.Keep(rain) == rain, here .. " : pluie d'objets, la liste même de la Config")
		for _, blocked in { false, { [2] = true, [5] = true }, { true, true, true, true, true, true } } do
			local old, oldLog = actions(W, "avant", 77, blocked)
			local new, newLog = actions(W, NOW.actions, 77, blocked)
			local a, b = { Zones = {} }, { Zones = {} }
			for _ = 1, 600 do old(a); new(b) end
			check(#oldLog >= 1200 and table.concat(oldLog, "|") == table.concat(newLog, "|"), `{here} : DISCO et METEOR, {#oldLog} tirages et places identiques`)
		end
		local old, oldLog = truck(W, "avant", 5)
		local new, newLog = truck(W, NOW.truck, 5)
		local same600 = true
		for _ = 1, 600 do same600 = old() == new() and same600 end
		check(same600 and #oldLog == 600 and table.concat(oldLog, "|") == table.concat(newLog, "|"), here .. " : camion, 600 tirages identiques")
	end
end

-- 2. Zones 7 à 11 ouvertes : la plus haute zone d'un joueur présent ------------------------------------------------------------------
do
	local W = world(OPEN, 0)
	same(#W.config("Zones"), 11, "ouvert : 11 zones")
	local reach = reachOf(W)
	for _, case in {
		{ "personne", {}, 1 }, { "profil pas chargé", { LOST }, 1 }, { "un débutant", { NEW }, 1 }, { "fort mais lent", { STRONG }, 4 },
		{ "panneau de la zone 8", { FULL8 }, 8 }, { "panneau de la zone 11", { FULL11 }, 11 },
		{ "zone 8 puis débutant", { FULL8, NEW }, 8 }, { "débutant puis zone 8", { NEW, FULL8 }, 8 },
	} do
		local want = case[3]
		PRESENT = case[2]
		same(reach.Last(), want, `ouvert, {case[1]} : dernière zone`)
		local pick = actions(W, NOW.actions, 77)
		local run, seen, top = { Zones = {} }, {}, 0
		for _ = 1, 30 * want do local zone = pick(run); seen[zone] = (seen[zone] or 0) + 1; top = math.max(top, zone) end
		local even = true
		for zone = 1, want do even = even and seen[zone] == 30 end
		check(top == want and even, `ouvert, {case[1]} : DISCO et METEOR de la zone 1 à la {want}, chacune son tour (plus loin : {top})`)
		local draw = truck(W, NOW.truck, 5)
		local far = 0
		for _ = 1, 400 do far = math.max(far, draw()) end
		same(far, math.min(want, 6), `ouvert, {case[1]} : camion, zone la plus loin`)
		same(#reach.Keep(W.config("ItemRain").Zones), math.min(want, 6), `ouvert, {case[1]} : pluie d'objets, nombre de zones`)
	end
	-- Le joueur avancé s'en va : ses zones déjà tirées au sort ne servent plus.
	PRESENT = { FULL11 }
	local pick = actions(W, NOW.actions, 3)
	local run = { Zones = {} }
	pick(run)
	PRESENT = { NEW }
	local far = 0
	for _ = 1, 40 do far = math.max(far, pick(run) or 0) end
	same(far, 1, "le joueur de la zone 11 est parti : plus rien au-delà de la zone 1")
	-- Camion et autres lancés par un admin sans zone.
	local zonesFor = W.extract("server/Services/AdminService.luau", "local function eventZones(", "\nend\n", { Zones = W.config("Zones"), Shared = { FindFirstChild = function() return reach end }, require = function(m) return m end }, "\nreturn eventZones")
	same(zonesFor(), 1, "admin, camion sans zone : débutant seul, zone 1")
	PRESENT = { FULL8 }
	same(zonesFor(), 8, "admin, camion sans zone : jusqu'à la zone 8")
	check(string.find(SOURCES["server/Services/AdminService.luau"], "value or random:NextInteger(1, eventZones())", 1, true) ~= nil, "admin : la zone demandée reste libre")
end

-- 3. Fourgon : le trajet de PROD, zones neuves ouvertes ou non. x des arches et du mur : relevé du DEV (23/12) pour les zones 7 à 12 ;
-- zones 1 à 6 : places de l'exemple, le mur de la 6 à x 1196,2.
local GATES = { 24.4, 138.2, 328.2, 553.2, 753.2, 988.2, 1238.8, 1503.8, 1783.8, 2078.8, 2390.8, 2715.8 }
local AV = "server/Services/ArmoredVanService.luau"
local function route(last, walls, opened)
	local W = world({}, 0)
	local workspace = {}
	local function part(name, x, zone)
		return { Name = name, IsA = function(_, class) return class == "PVInstance" end, GetPivot = function() return { Position = Vector3.new(x, 0.2, 0) } end, GetAttribute = function() return zone end }
	end
	local gates = {}
	for zone = last, 1, -1 do table.insert(gates, part("ZoneGate_" .. zone, GATES[zone], zone)) end
	local ends = {}
	for _, x in walls do table.insert(ends, part("NextZoneWall", x)) end
	function workspace:FindFirstChild() return { GetDescendants = function() return ends end } end
	function workspace:GetAttribute(key) return if key == "OldMapEnd" and opened then Vector3.new(opened, 52, -0.3) else nil end
	local env = {
		CollectionService = { GetTagged = function() return gates end }, ZONE_GATE_TAG = "ZoneGate", ZONE_ATTRIBUTE = "Zone", OLD_END_ATTRIBUTE = "OldMapEnd", END_WALL = "NextZoneWall",
		inMap = function() return true end, groundY = function(p) return p.Y end, Workspace = workspace, ArmoredVan = W.config("ArmoredVan"),
		typeof = function(value) return if type(value) == "table" and value.IsV3 then "Vector3" else type(value) end,
	}
	local points = W.extract(AV, "local function pathPoints(", "\nend\n", env, "\nreturn pathPoints")()
	local found = W.extract(AV, "local function endWalls(", "\nend\n", env, "\nreturn endWalls")()
	local Route = W.extract("shared/VanRoute.luau", "local VanRoute = {}", "return VanRoute", {})
	local list = Route.Ends(points, found, 15.75, 16.495, env.ArmoredVan.RouteEndMargin)
	local text, length = {}, 0
	for index, p in list do
		table.insert(text, string.format("%.4f", p.X))
		if index > 1 then length += (p - list[index - 1]).Magnitude end
	end
	return table.concat(text, " "), length, list[#list].X
end
do
	same(world({}, 0).config("ArmoredVan").LastZone, 6, "fourgon : bout de la zone 6 en Config")
	same(world({}, 0).config("ArmoredVan").TravelTime, 150, "fourgon : 150 s")
	local prod, length, stop = route(6, { 1196.2 })
	near(stop, 1175.705, "PROD : il s'arrête 4 studs avant le mur de la zone 6 (1196,2 - 16,495 - 4)")
	near(length, 1135.555, "PROD : longueur du trajet")
	for last = 7, 12 do
		local open, openLength = route(last, { GATES[last + 1] or 3055.6 }, 1196.2)
		same(open, prod, `zones 7 à {last} ouvertes : mêmes points qu'en PROD`)
		same(openLength, length, `zones 7 à {last} ouvertes : même longueur en 150 s, donc même vitesse`)
	end
	local _, _, spare = route(11, { 2715.6 })
	near(spare, 1218.305, "place du mur de la zone 6 inconnue : arrêt avant l'arche de la zone 7 (1238,8 - 20,495)")
end

print(`banc portee : {checks} vérification(s), {fails} échec(s)`)
