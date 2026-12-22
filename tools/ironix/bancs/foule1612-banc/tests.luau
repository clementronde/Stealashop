-- Banc foule1612 : passants (L-935 point 21, Clément 16/12 : « les passants sont trop linéaires »). PART posé par run.sh ;
-- harnais du banc a590 (faux Roblox), vrai PasserbyService, Config (Passerby, Features, Witness), Contract.
--   on   : jeu DEV, CrowdVarietyDev allumé : allures variées (humanoïde et vitesse de lecture de Walk), demi-tours,
--          arrêts plus longs et plus fréquents (aussi au milieu d'un tronçon), léger zigzag borné ; Look et Flee comme avant ; que des animations
--          du contrat ; aucun avertissement
--   prodon : jeu PROD, fichier réel (allumé partout, Cantin 17/12) : même chose que on
--   cut  : jeu DEV, CrowdVariety et …Dev coupés : la balade d'avant (WalkSpeed partout, buts exactement sur le circuit,
--          arrêts ≤ PauseMax, aucun demi-tour)
--   off  : jeu PROD (IsDev faux), CrowdVariety coupé : même chose que cut
-- Aléatoire : un générateur congruentiel à graine fixe remplace le faux Random du harnais (suite reproductible).

local PassCfg = requireConfig("Passerby")
local V = PassCfg.Variety

local seed = 12345
FakeRandom.new = function()
	return {
		NextNumber = function(_, a, b)
			seed = (seed * 1103515245 + 12345) % 2147483648
			local r = seed / 2147483648
			if a == nil then
				return r
			end
			return a + r * (b - a)
		end,
		NextInteger = function(_, a, _b)
			return a
		end,
	}
end

local PATH1 = {
	vec3(0, 0, 0), vec3(20, 0, 0), vec3(40, 0, 0), vec3(60, 0, 0), vec3(80, 0, 0),
	vec3(80, 0, 20), vec3(60, 0, 20), vec3(40, 0, 20), vec3(20, 0, 20), vec3(0, 0, 20),
}
local PATH2 = {}
for i, p in PATH1 do
	PATH2[i] = vec3(p.X + 500, 0, p.Z)
end

local Map = node("Folder", "Map", Workspace)
local Zone1 = node("Folder", "Zone_1", Map)
local storeA = newStore("STORE_Z1_A", node("Folder", "Stores", Zone1), 1, vec3(5, 4, -15))
newPaths(Zone1, PATH1)
local Zone2 = node("Folder", "Zone_2", Map)
local storeB = newStore("STORE_Z2_A", node("Folder", "Stores", Zone2), 2, vec3(505, 4, -15))
newPaths(Zone2, PATH2)
local Assets = node("Folder", "Assets", ReplicatedStorage)
local folder = node("Folder", "Passersby", Assets)
local models = node("Folder", "Models", folder)
newPasserbyTemplate(models, "NPC_Passerby_Z1_01")
newPasserbyTemplate(models, "NPC_Passerby_Z2_01", { "Idle", "Walk", "Look", "Flee", "Shout" })
newCartTemplate(node("Folder", "Props", folder), "ENV_Z1_Caddie")

local service = loadService()
local states = service.GetState()
local varied = PART == "on" or PART == "prodon"
check("la zone 1 et la zone 2 ont leurs passants", #states == PassCfg.Zones[1].Count + PassCfg.Zones[2].Count, #states)
local on = service.IsVarietyOn ~= nil and service.IsVarietyOn()
check("IsVarietyOn suit le jeu et l'interrupteur", on == varied, tostring(on))

-- Une simulation de 900 s, un relevé tous les 0,1 s.
local PATHS = { [1] = PATH1, [2] = PATH2 }
local records = {}
for _, s in states do
	track(s.Model)
	records[s.Model] = {
		zone = s.Zone,
		speeds = {}, -- vitesses de marche de l'humanoïde en Walk
		gaits = {}, -- vitesses de lecture de Walk
		midStops = 0, -- arrêts (Pause) commencés à plus de 3 × PointReached de tout point du circuit
		step = s.Step,
		flips = 0,
		pauseStart = nil,
		pauses = {},
		maxOff = 0,
		maxGoalOff = 0, -- écart (à plat) du but de MoveTo au circuit
	}
end
local function distinct(list)
	local seen, count = {}, 0
	for _, v in list do
		local key = math.floor(v * 1000 + 0.5)
		if not seen[key] then
			seen[key] = true
			count += 1
		end
	end
	return count
end
for _ = 1, 9000 do
	advance(0.1)
	local now = NOW
	for _, s in service.GetState() do
		local r = records[s.Model]
		local root = rootOf(s.Model)
		local path = PATHS[r.zone]
		if s.Mode == "Walk" and playing(s.Model, "Walk") then
			table.insert(r.speeds, s.Model.Humanoid.WalkSpeed)
			table.insert(r.gaits, ANIM_PLAYERS[s.Model].speeds["Walk"])
		end
		if s.Step ~= r.step then
			r.flips += 1
			r.step = s.Step
		end
		if s.Mode == "Pause" then
			if r.pauseStart == nil then
				local near = false
				for _, point in path do
					if flatDistance(root.Position, point) < 3 * PassCfg.PointReached then
						near = true
					end
				end
				if not near then
					r.midStops += 1
				end
			end
			r.pauseStart = r.pauseStart or now
		elseif r.pauseStart then
			table.insert(r.pauses, now - r.pauseStart)
			r.pauseStart = nil
		end
		r.maxOff = math.max(r.maxOff, distanceToLoop(path, root.Position))
		local goal = rawget(s.Model.Humanoid, "_goal")
		if goal ~= nil and s.Mode == "Walk" then
			r.maxGoalOff = math.max(r.maxGoalOff, distanceToLoop(path, goal))
		end
	end
end

local allSpeeds, allGaits, flips, midStops, longPauses, pauseCount, maxOff, maxGoalOff, maxPause = {}, {}, 0, 0, 0, 0, 0, 0, 0
for _, r in records do
	for _, v in r.speeds do
		table.insert(allSpeeds, v)
	end
	for _, v in r.gaits do
		table.insert(allGaits, v)
	end
	flips += r.flips
	maxOff = math.max(maxOff, r.maxOff)
	maxGoalOff = math.max(maxGoalOff, r.maxGoalOff)
	midStops += r.midStops
	for _, d in r.pauses do
		pauseCount += 1
		maxPause = math.max(maxPause, d)
		if d > PassCfg.PauseMax + 1 then
			longPauses += 1
		end
	end
end
local minSpeed = PassCfg.WalkSpeed * (1 - V.PersonalityJitter) * (1 - V.LegJitter) - 1e-6
local maxSpeed = PassCfg.WalkSpeed * (1 + V.PersonalityJitter) * (1 + V.LegJitter) + 1e-6
local lo, hi = math.huge, 0
for _, v in allSpeeds do
	lo, hi = math.min(lo, v), math.max(hi, v)
end

check("on/cut : les passants marchent (relevés de Walk)", #allSpeeds > 5000, #allSpeeds)
if varied then
	check("on : au moins 12 allures de marche différentes", distinct(allSpeeds) >= 12, distinct(allSpeeds))
	check("on : toutes dans [WalkSpeed × (1 − P) × (1 − L), WalkSpeed × (1 + P) × (1 + L)]", lo >= minSpeed and hi <= maxSpeed, `{lo} {hi}`)
	check("on : Walk jouée à des vitesses de lecture différentes (au moins 12)", distinct(allGaits) >= 12, distinct(allGaits))
	check("on : la vitesse de lecture suit la marche (gait = vitesse / WalkAnimSpeed, bornée)", (function()
		for i, v in allGaits do
			local want = math.clamp(allSpeeds[i] / PassCfg.WalkAnimSpeed, PassCfg.WalkAnimMin, PassCfg.WalkAnimMax)
			if math.abs(v - want) > 1e-6 then
				return false
			end
		end
		return true
	end)())
	check("on : des demi-tours (le sens du circuit change)", flips >= 6, flips)
	check("on : des arrêts au milieu d'un tronçon", midStops >= 5, midStops)
	check("on : des arrêts longs (plus que l'ancien PauseMax)", longPauses >= 3, longPauses)
	check("on : arrêts jamais plus longs que Variety.PauseMax", maxPause <= V.PauseMax + 0.5, maxPause)
	check("on : plus d'arrêts que d'ordinaire (> 60 sur 6 passants et 900 s)", pauseCount > 60, pauseCount)
	check("on : zigzag : des buts de MoveTo jusqu'à ≥ 0,3 stud de côté du circuit", maxGoalOff >= 0.3, maxGoalOff)
	check("on : zigzag borné par WanderMax (buts)", maxGoalOff <= V.WanderMax + 1e-6, maxGoalOff)
	check("on : jamais loin du circuit (coins coupés : PointReached, plus WanderMax)", maxOff <= PassCfg.PointReached + V.WanderMax + 0.1, maxOff)
else
	check("cut/off : toujours WalkSpeed", lo == PassCfg.WalkSpeed and hi == PassCfg.WalkSpeed, `{lo} {hi}`)
	check("cut/off : Walk à vitesse de lecture constante", distinct(allGaits) == 1, distinct(allGaits))
	check("cut/off : aucun demi-tour", flips == 0, flips)
	check("cut/off : aucun arrêt au milieu d'un tronçon", midStops == 0, midStops)
	check("cut/off : arrêts jamais plus longs que PauseMax", maxPause <= PassCfg.PauseMax + 0.5, maxPause)
	check("cut/off : tous les buts de MoveTo exactement sur le circuit", maxGoalOff < 1e-6, maxGoalOff)
	check("cut/off : coins coupés au plus de PointReached", maxOff <= PassCfg.PointReached + 0.1, maxOff)
end

-- Braquage : Look et Flee comme avant (allure de fuite = FleeSpeed), puis la balade reprend.
local m1 = states[1].Model
local zone = records[m1].zone
local store = if zone == 1 then storeA else storeB
local shopPos = store.Window.Position
rootOf(m1).CFrame = CFrame.lookAt(vec3(shopPos.X + 5, 3.192, 0), vec3(shopPos.X + 15, 3.192, 0))
m1.Humanoid._goal = nil
advance(0.3)
HIT({ Name = "Ada" }, store.Name, "NPC", store, 1)
local mode1 = (function()
	for _, s in service.GetState() do
		if s.Model == m1 then
			return s.Mode
		end
	end
end)()
check("coup : le passant proche regarde (Look)", mode1 == "Look" and playing(m1, "Look"), mode1)
advance(PassCfg.LookTime + 1)
rootOf(m1).CFrame = CFrame.lookAt(vec3(shopPos.X + 5, 3.192, 0), vec3(shopPos.X + 15, 3.192, 0))
m1.Humanoid._goal = nil
advance(0.3)
BROKEN({ WindowId = store.Name, Kind = "NPC", Model = store, Breaker = { Name = "Ada" }, ImpactPoint = shopPos })
advance(0.5)
local ok1 = (function()
	for _, s in service.GetState() do
		if s.Model == m1 then
			return s.Mode == "Shout" or (s.Mode == "Flee" and m1.Humanoid.WalkSpeed == PassCfg.FleeSpeed)
		end
	end
	return false
end)()
check("casse : il crie (pirate) ou s'enfuit à FleeSpeed (jamais à l'allure variée)", ok1)

-- Que des animations du contrat.
local contract = { Idle = true, Walk = true, Look = true, Flee = true, Shout = true }
local bad = {}
for _, a in ANIMS do
	if not contract[a.name] then
		bad[a.name] = true
	end
end
check("animations jouées : seulement Idle, Walk, Look, Flee, Shout", next(bad) == nil, next(bad))
check("aucun avertissement ni erreur", #warnings() == 0, warnings()[1])

print(`banc foule1612 {PART} : {CHECKS} vérification(s), {FAILS} échec(s)`)
