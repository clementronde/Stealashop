local checks, fails = 0, 0
local function check(ok: boolean, what: string)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	end
end

local function read(rel: string): string
	return SOURCES[rel] or ""
end

-- pop
for _, m in { 2, 3, 4, 5, 7, 9.99 } do
	check(BubbleSounds.PopName(m, BIG_FROM, "Bubble_Pop", "Bubble_PopBig") == "Bubble_Pop", "×" .. m .. " : Bubble_Pop")
end
for _, m in { 10, 20 } do
	check(BubbleSounds.PopName(m, BIG_FROM, "Bubble_Pop", "Bubble_PopBig") == "Bubble_PopBig", "×" .. m .. " : Bubble_PopBig")
end
for i = 0, 100 do
	local j = BubbleSounds.Jitter(i / 100, 0.04)
	check(j >= 0.96 - 1e-9 and j <= 1.04 + 1e-9, "hauteur dans ±4 % (" .. j .. ")")
end
check(BubbleSounds.Jitter(-5, 0.04) >= 0.96 - 1e-9 and BubbleSounds.Jitter(9, 0.04) <= 1.04 + 1e-9, "roll hors 0..1 borné")
check(BubbleSounds.Jitter(0.5, 0.04) == 1, "milieu = hauteur de Clément")

-- tick : au plus 12 par seconde, sur toute fenêtre glissante d'une seconde
for _, rate in { 2, 4, 12, 20, 40, 100 } do
	local t = BubbleSounds.newTicker(12)
	local ticks: { number } = {}
	local pops = rate * 10
	for i = 0, pops - 1 do
		local now = 5 + i / rate
		if t:Allow(now) then
			table.insert(ticks, now)
		end
	end
	check(#ticks > 0 and ticks[1] == 5, rate .. " pops/s : le premier pop sonne")
	local worst = 0
	for i = 1, #ticks do
		local n = 0
		for j = i, #ticks do
			if ticks[j] - ticks[i] < 1 - 1e-5 then -- tolérance de Ticker.Allow (1e-6) et des flottants
				n += 1
			end
		end
		worst = math.max(worst, n)
	end
	check(worst <= 12, rate .. " pops/s : " .. worst .. " tics au plus par seconde")
	if rate <= 12 then
		check(#ticks == pops, rate .. " pops/s : un tic par pop sous le plafond (" .. #ticks .. "/" .. pops .. ")")
	else
		check(#ticks >= 9 * 10, rate .. " pops/s : le plafond reste proche de 12/s (" .. #ticks .. " en 10 s)")
	end
end
local t2 = BubbleSounds.newTicker(12)
check(t2:Allow(0) and not t2:Allow(0.05) and t2:Allow(0.09), "écart d'un 12e de seconde")
t2:Reset()
check(t2:Allow(0.1), "Reset")

-- wiring
local bubbles = read("shared/Config/Bubbles.luau")
check(bubbles:find('Pop = "Bubble_Pop"', 1, true) ~= nil, "Config/Bubbles.Sounds.Pop")
check(bubbles:find('PopBig = "Bubble_PopBig"', 1, true) ~= nil, "Config/Bubbles.Sounds.PopBig")
check(bubbles:find('Tick = "Treadmill_BoostTick"', 1, true) ~= nil, "Config/Bubbles.Sounds.Tick")
check(bubbles:find("TickMaxPerSecond = 12", 1, true) ~= nil, "plafond 12/s")
local features = read("shared/Config/Features.luau")
for _, name in { "BubbleSounds", "TrapSlipSound" } do
	check(features:find("\n\t" .. name .. " = false,", 1, true) ~= nil, name .. " coupé en PROD")
	check(features:find("\n\t" .. name .. "Dev = true,", 1, true) ~= nil, name .. "Dev allumé en DEV")
end
check(read("shared/Config/Traps.luau"):find("SoundOnVictim = true", 1, true) ~= nil, "BananaPeel : SoundOnVictim")
local bubbleCtl = read("client/Controllers/BubbleController.luau")
check(bubbleCtl:find('LiveFeatures.On("BubbleSounds")', 1, true) ~= nil, "BubbleController lit l'interrupteur")
check(bubbleCtl:find("MarkerSounds.find(SPEC.Sound)", 1, true) ~= nil, "repli d'avant gardé")
local rhythm = read("client/Controllers/TreadmillRhythmController.luau")
check(rhythm:find('pcall(live.On, "BubbleSounds")', 1, true) ~= nil, "rythme lit l'interrupteur")
check(rhythm:find("tick%.Volume") == nil, "tic : aucun Volume réécrit")
local trap = read("client/Controllers/TrapController.luau")
check(trap:find('LiveFeatures.On("TrapSlipSound")', 1, true) ~= nil, "TrapController lit l'interrupteur")
check(trap:find("not victimSound(trap)", 1, true) ~= nil, "son du piège coupé quand il est sur la victime")
check(trap:find("%.Volume%s*=") == nil and bubbleCtl:find("%.Volume%s*=") == nil, "aucun Volume réécrit")

print(("banc sonsbulles : %d vérification(s), %d échec(s)"):format(checks, fails))
if fails > 0 then
	error("échecs")
end
