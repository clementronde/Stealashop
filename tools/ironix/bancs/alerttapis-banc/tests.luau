--!nocheck
local checks, fails = 0, 0
local function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	end
end

-- Un monde : qui est en séance, interrupteur, journal des Stop.
local function run(mod, scenario)
	local training = { A = scenario.training }
	local stops = 0
	local deps = {
		On = function() return scenario.on end,
		IsTraining = function(v) return training[v] == true end,
		Stop = function(v) stops += 1; training[v] = nil end,
	}
	local results = {}
	for _, active in scenario.alerts do
		table.insert(results, mod.Apply("A", active, deps))
	end
	return stops, results, training.A
end

local function suite(mod)
	local out = {}
	-- alerte active, en séance, interrupteur allumé : séance finie
	local stops, res, still = run(mod, { training = true, on = true, alerts = { true } })
	out.leave = stops == 1 and res[1] == true and still == nil
	-- pas en séance : rien
	stops, res = run(mod, { training = false, on = true, alerts = { true } })
	out.notTraining = stops == 0 and res[1] == false
	-- alerte de fin : rien, la séance continue
	stops, res, still = run(mod, { training = true, on = true, alerts = { false } })
	out.endAlert = stops == 0 and res[1] == false and still == true
	-- interrupteur coupé : comme avant
	stops, res, still = run(mod, { training = true, on = false, alerts = { true } })
	out.off = stops == 0 and res[1] == false and still == true
	-- deux alertes de suite : un seul Stop
	stops, res = run(mod, { training = true, on = true, alerts = { true, true } })
	out.twice = stops == 1 and res[1] == true and res[2] == false
	return out
end

local real = suite(Real)
for _, k in { "leave", "notTraining", "endAlert", "off", "twice" } do
	check(real[k] == true, "TheftAlertLeave réel : " .. k)
end
-- mutants : chacun doit casser au moins un scénario
for name, mod in { NoTraining = MutantNoTraining, NoActive = MutantNoActive, NoSwitch = MutantNoSwitch } do
	local m = suite(mod)
	local broken = false
	for _, ok in m do
		if not ok then broken = true end
	end
	check(broken, "mutant " .. name .. " détecté (rouge)")
end

-- câblage
local pvp = SOURCES["server/Services/PvPService.luau"]
local active = 0
for _ in string.gmatch(pvp, "TheftAlert:Fire%(victim, true") do active += 1 end
check(active == 1, "PvPService : un seul envoi actif direct (dans fireActiveAlert), trouvé " .. active)
local calls = 0
for _ in string.gmatch(pvp, "\n%s+fireActiveAlert%(victim, ") do calls += 1 end
check(calls == 5, "PvPService : 5 envois actifs passent par fireActiveAlert, trouvé " .. calls)
check(string.find(pvp, 'LiveFeatures.On("TheftAlertLeavesTreadmill")', 1, true) ~= nil, "PvPService lit l'interrupteur X / XDev")
local feat = SOURCES["shared/Config/Features.luau"]
check(string.find(feat, "\n\tTheftAlertLeavesTreadmill = true,", 1, true) ~= nil, "Features : X = true")
check(string.find(feat, "\n\tTheftAlertLeavesTreadmillDev = true,", 1, true) ~= nil, "Features : XDev = true")
-- TrainingService.Stop libère : arrêt de la séance, vitesse et rotation rendues
local tr = SOURCES["server/Services/TrainingService.luau"]
local stopBody = string.match(tr, "local function stop%(player: Player, reason: string%).-\nend\n")
check(stopBody ~= nil and string.find(stopBody, "SetSpeedModifier(player, SPEED_MODIFIER, nil)", 1, true) ~= nil, "stop rend la vitesse")
check(stopBody ~= nil and string.find(stopBody, "humanoid.AutoRotate = session.autoRotate", 1, true) ~= nil, "stop rend la rotation")
check(string.find(tr, 'stop(player, "demandé par un service")', 1, true) ~= nil, "TrainingService.Stop appelle stop")

print(string.format("banc alerttapis : %d vérification(s), %d échec(s)", checks, fails))
