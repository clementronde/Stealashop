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

-- gate : sur chaque fenêtre, deux tics sont toujours à 0,3 s d'écart ou plus ; le premier gain sonne ; il y a des tics
for _, rate in { 2, 6, 12, 40, 100 } do
	local last: number? = nil
	local ticks: { number } = {}
	for i = 0, rate * 10 - 1 do
		local now = 5 + i / rate
		if SoundCalm.Allow(last, now, 0.3) then
			last = now
			table.insert(ticks, now)
		end
	end
	check(#ticks > 0 and ticks[1] == 5, rate .. " gains/s : le premier sonne")
	local minGap = math.huge
	for i = 2, #ticks do
		minGap = math.min(minGap, ticks[i] - ticks[i - 1])
	end
	check(minGap >= 0.3 - 1e-6, rate .. " gains/s : tics à 0,3 s ou plus (" .. minGap .. ")")
	check(#ticks <= math.ceil(10 / 0.3) + 1, rate .. " gains/s : au plus ~3,3 tics par seconde (" .. #ticks .. ")")
	if rate >= 12 then
		check(#ticks < rate * 10, rate .. " gains/s : des gains restent muets")
	end
end
check(SoundCalm.Allow(nil, 0, 0.3), "premier tic : toujours")
check(not SoundCalm.Allow(10, 10.29, 0.3), "0,29 s après : muet")
check(SoundCalm.Allow(10, 10.3, 0.3), "0,3 s après : sonne")
check(SoundCalm.Allow(0.1, 0.1 + 0.3, 0.3), "0,3 s en flottants : sonne")

-- config
local fx = read("shared/Config/TreadmillFX.luau")
local function calmOf(marker: string): string
	local from = fx:find(marker, 1, true)
	if not from then
		return ""
	end
	return fx:match("Calm = (%b{})", from) or ""
end
for _, marker in { "GainPops = {", "Rhythm = {" } do
	local calm = calmOf(marker)
	check(calm:find("MaxVoices = 1", 1, true) ~= nil, marker .. " Calm : MaxVoices = 1")
	check(calm:find("MinGap = 0.3", 1, true) ~= nil, marker .. " Calm : MinGap = 0.3")
	check(calm:find("PitchJitter = 0 ", 1, true) ~= nil, marker .. " Calm : PitchJitter = 0")
end
check(fx:find("VolumeScale = 0.6", 1, true) ~= nil, "VolumeScale 0,6 gardé")
check(select(2, fx:gsub("VolumeScale = 0%.6", "")) == 2, "VolumeScale 0,6 aux deux usages")
check(fx:find("MaxVoices = 3", 1, true) ~= nil and fx:find("PitchJitter = 0.06", 1, true) ~= nil, "réglages d'avant intacts")
check(fx:find('Sound = "Train_Gain"', 1, true) ~= nil and fx:find('Name = "Train_Gain"', 1, true) ~= nil, "Train_Gain aux deux usages")

-- wiring
local feat = read("shared/Config/Features.luau")
check(feat:find("\n\tTreadmillSoundCalm = false,", 1, true) ~= nil, "PROD : TreadmillSoundCalm = false")
check(feat:find("\n\tTreadmillSoundCalmDev = true,", 1, true) ~= nil, "DEV : TreadmillSoundCalmDev = true")
local live = read("shared/Config/LiveFeatures.luau")
check(live:find("TreadmillSoundCalm = true,", 1, true) ~= nil and live:find("TreadmillSoundCalmDev = true,", 1, true) ~= nil, "interrupteur à chaud (Hot)")

local gc = read("client/Controllers/GainController.luau")
check(gc:find('pcall(LiveFeatures.On, "TreadmillSoundCalm")', 1, true) ~= nil, "GainController lit l'interrupteur par LiveFeatures.On")
local calmBody = gc:match("local function calmSound%(.-\nend\n") or ""
check(calmBody ~= "", "calmSound trouvée")
check(select(2, calmBody:gsub(":Clone%(%)", "")) == 1, "calmSound : un seul Clone (créé une fois, jamais par tic)")
check(calmBody:find("calmState.sounds[name]", 1, true) ~= nil, "calmSound : le Sound est gardé et relancé")
check(calmBody:find("sound:Play()", 1, true) ~= nil and calmBody:find("sound:Stop()", 1, true) ~= nil, "calmSound : relance (Stop puis Play)")
check(calmBody:find("SoundCalm.Allow(calmState.at, now, calm.MinGap)", 1, true) ~= nil, "calmSound : MinGap par Shared/TreadmillSoundCalm")
check(gc:find("calmSound(spec.Sound, spec, template)", 1, true) ~= nil, "GainPops passe par calmSound")
check(gc:find("calmSound(spec.Name,", 1, true) ~= nil, "Rhythm.Sound passe par calmSound")

print(string.format("banc tapissoncalme : %d vérification(s), %d échec(s)", checks, fails))
