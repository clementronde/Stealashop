-- Banc tapisscatter : voir run.sh.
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

-- Faux Vector3 (ce que GainPops utilise : new, -, +, Magnitude, X, Y, Z).
local V = {}
V.__index = function(v, k)
	if k == "Magnitude" then
		return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
	end
	return nil
end
V.__sub = function(a, b)
	return setmetatable({ X = a.X - b.X, Y = a.Y - b.Y, Z = a.Z - b.Z }, V)
end
V.__add = function(a, b)
	return setmetatable({ X = a.X + b.X, Y = a.Y + b.Y, Z = a.Z + b.Z }, V)
end
Vector3 = { new = function(x, y, z)
	return setmetatable({ X = x, Y = y, Z = z }, V)
end }
Vector3.zero = Vector3.new(0, 0, 0)

local GainPops = loadstring(SOURCES["shared/GainPops.luau"], "GainPops")()

-- Faux Random déterministe (LCG), même interface que Random:NextNumber. MUTE=1 : constant (mutation « tous au même endroit »).
local function rng(seed)
	local state = seed
	return { NextNumber = function(_, a, b)
		state = (state * 1103515245 + 12345) % 2147483648
		return a + (b - a) * (if MUTE then 0.5 else state / 2147483648)
	end }
end

-- config
local fx = SOURCES["shared/Config/TreadmillFX.luau"]
local popsBlock = string.match(fx, "\n\tGainPops = (%b{})")
local rhythmBlock = string.match(fx, "\n\tRhythm = (%b{})")
check(popsBlock ~= nil and rhythmBlock ~= nil, "blocs TreadmillFX.GainPops et Rhythm présents")
local S = loadstring("local Features, ProductIds = ...\nreturn " .. popsBlock, "GainPops")({}, { IsDev = false })
local R = loadstring("return " .. rhythmBlock, "Rhythm")()
check(S.RadiusMin == 2 and S.Radius == 4, "placement du 25/11 : rayon 2 à 4 studs")
check(S.HeightMin == -0.5 and S.HeightMax == 3, "placement du 25/11 : hauteur −0,5 à 3 studs")
check(S.MinSpacing == 1.8 and S.Tries == 10, "placement du 25/11 : écart 1,8, 10 essais")
check(R.BasePerSecond == 6, "cadence du 10/12 gardée (6 pops/s à ×1)")
check(R.Life == 0.75, "vie d'une apparition du rythme gardée (0,75 s)")

-- spread : simulation de l'éparpillement à la cadence du rythme
local function simulate(perSecond, seconds, seed)
	local r = rng(seed)
	local live, all = {}, {}
	local n = perSecond * seconds
	for i = 0, n - 1 do
		local t = i / perSecond
		local recent = {}
		for j = #live, 1, -1 do
			if live[j].untilAt <= t then
				table.remove(live, j)
			else
				table.insert(recent, live[j].offset)
			end
		end
		local o = GainPops.Pick(r, recent, S)
		local near = math.huge
		for _, other in recent do
			near = math.min(near, (o - other).Magnitude)
		end
		table.insert(live, { offset = o, untilAt = t + R.Life })
		table.insert(all, { o = o, near = near })
	end
	return all
end
local function measure(all, label, strictSpacing)
	local minX, maxX, minZ, maxZ, minY, maxY = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
	local seen, distinct = {}, 0
	local quad = { 0, 0, 0, 0 }
	local inside, spaced = true, 0
	for _, p in all do
		local o = p.o
		minX, maxX = math.min(minX, o.X), math.max(maxX, o.X)
		minZ, maxZ = math.min(minZ, o.Z), math.max(maxZ, o.Z)
		minY, maxY = math.min(minY, o.Y), math.max(maxY, o.Y)
		local key = string.format("%.2f|%.2f|%.2f", o.X, o.Y, o.Z)
		if not seen[key] then
			seen[key] = true
			distinct += 1
		end
		local q = (if o.X >= 0 then 1 else 2) + (if o.Z >= 0 then 0 else 2)
		quad[q] += 1
		local h = math.sqrt(o.X * o.X + o.Z * o.Z)
		inside = inside and h >= S.RadiusMin - 1e-6 and h <= S.Radius + 1e-6 and o.Y >= S.HeightMin - 1e-6 and o.Y <= S.HeightMax + 1e-6
		if p.near >= S.MinSpacing then
			spaced += 1
		end
	end
	local n = #all
	print(string.format("  mesure %s : %d pops, %d places, X %.1f à %.1f, Z %.1f à %.1f, hauteur %.1f à %.1f, côtés %d/%d/%d/%d, écart tenu %d", label, n, distinct, minX, maxX, minZ, maxZ, minY, maxY, quad[1], quad[2], quad[3], quad[4], spaced))
	check(distinct >= math.floor(0.95 * n), `{label} : pas tous au même endroit ({distinct} places pour {n} pops)`)
	check(maxX - minX >= S.Radius and maxZ - minZ >= S.Radius, `{label} : zone large (≥ {S.Radius} studs en X et en Z)`)
	check(math.min(quad[1], quad[2], quad[3], quad[4]) >= math.floor(0.1 * n), `{label} : des pops des 4 côtés du joueur`)
	check(maxY - minY >= (S.HeightMax - S.HeightMin) / 2, `{label} : hauteurs variées`)
	check(inside, `{label} : toujours dans le rayon et la plage de hauteur`)
	if strictSpacing then
		check(spaced >= math.floor(0.9 * n), `{label} : écart minimal tenu avec les pops encore visibles ({spaced}/{n})`)
	end
end
measure(simulate(R.BasePerSecond, 10, 1112), `{R.BasePerSecond}/s (×1)`, true)
measure(simulate(12, 10, 2024), "12/s (bulle ×2)", true)
measure(simulate(R.MaxPerSecond, 5, 777), `{R.MaxPerSecond}/s (plafond PC)`, false)
-- L'ancienne place (interrupteur coupé) : tous au même point au-dessus et à gauche de la tête (colonne 0).
local old = {}
for _ = 1, 6 do
	old[string.format("%.2f|%.2f", -R.Left, R.Above)] = true
end
local oldCount = 0
for _ in old do
	oldCount += 1
end
check(oldCount == 1, "coupé : l'ancienne place (Above, Left) est un seul point, d'où la demande")

-- wiring
local features = SOURCES["shared/Config/Features.luau"]
check(string.find(features, "\n\tTreadmillPopsScatter = false,", 1, true) ~= nil, "Features.TreadmillPopsScatter = false (PROD)")
check(string.find(features, "\n\tTreadmillPopsScatterDev = true,", 1, true) ~= nil, "Features.TreadmillPopsScatterDev = true (DEV)")
local hot = SOURCES["shared/Config/LiveFeatures.luau"]
check(string.find(hot, "\n\t\tTreadmillPopsScatter = true,", 1, true) ~= nil and string.find(hot, "\n\t\tTreadmillPopsScatterDev = true,", 1, true) ~= nil, "Config/LiveFeatures.Hot : rallumable sans republier")
check(string.find(features, "\n\tTreadmillRhythmDev = true,", 1, true) ~= nil and string.find(features, "\n\tTreadmillSoundCalmDev = true,", 1, true) ~= nil, "rythme et son calme inchangés (DEV allumés)")
local gc = SOURCES["client/Controllers/GainController.luau"]
local function body(src, header)
	local i = string.find(src, header, 1, true)
	if i == nil then
		return nil
	end
	local j = string.find(src, "\nend\n", i, true)
	return string.sub(src, i, j)
end
local pop = body(gc, "function GainController.RhythmPop(") or ""
local on = body(gc, "function Scatter.on(): boolean") or ""
check(string.find(on, 'pcall(LiveFeatures.On, "TreadmillPopsScatter")', 1, true) ~= nil, "interrupteur lu à chaque apparition (LiveFeatures.On)")
check(string.find(gc, "local Scatter: any = { spec = if treadmillFx and GainPops and type(treadmillFx.GainPops) == \"table\" then treadmillFx.GainPops else nil }", 1, true) ~= nil, "placement : réglages de TreadmillFX.GainPops, même si GainPops est coupé")
local ifAt = string.find(pop, "if Scatter.on() then", 1, true)
local pickAt = string.find(pop, "world = GainPops.Pick(random, livePops(), Scatter.spec)", 1, true)
local keepAt = string.find(pop, "table.insert(pops, { offset = world, untilAt = os.clock() + spec.Life })", 1, true)
check(ifAt ~= nil and pickAt ~= nil and keepAt ~= nil and ifAt < pickAt and pickAt < keepAt, "allumé : place tirée par GainPops.Pick, gardée pour l'écart des suivantes")
check(string.find(pop, "billboard.StudsOffsetWorldSpace = world", 1, true) ~= nil, "allumé : décalage du monde autour du HumanoidRootPart")
check(string.find(pop, "local base = Vector3.new(-spec.Left + lateral, spec.Above, 0)", 1, true) ~= nil and string.find(pop, "local world = Vector3.zero", 1, true) ~= nil, "coupé : place d'avant (au-dessus et à gauche, colonne), exactement")
check(string.find(pop, "logic.Pose(spec, age.Value)", 1, true) ~= nil and string.find(pop, "rhythmSound()", 1, true) ~= nil, "pop, montée, fondu et son du rythme inchangés")

print(`{checks} vérification(s), {fails} échec(s)`)
