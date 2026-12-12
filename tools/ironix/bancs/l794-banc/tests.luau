-- Banc l794 (L-794 son des billets qui monte ; L-793 top 100). Collé après la mise en place du banc a422 (contact) :
-- P1, Display, Gain, Flash (config), cash, step, now, SOUNDS_PLAYED, check, summary.
local ON = L794_PASS == "on"
local Flash = requireModule(ReplicatedStorage.Shared.Config.CashFlash, "client")
local LB = requireModule(ReplicatedStorage.Shared.Config.Leaderboard, "client")
local ramp = Flash.PitchRamp
local pad = Vector3.new(10, 1, 5)

local function collect(slot)
	local c = P1:GetAttribute("Cash")
	local cc = P1:GetAttribute("CashCollected")
	P1:SetAttribute("Cash", c + 1000)
	P1:SetAttribute("CashCollected", cc + 1000)
	Display.Fire(1000, slot, pad)
end
local function padSounds(from)
	local list = {}
	for i = (from or 0) + 1, #SOUNDS_PLAYED do
		if SOUNDS_PLAYED[i].name == "Cash_Pad" then
			table.insert(list, SOUNDS_PLAYED[i])
		end
	end
	return list
end
local function stepOf()
	return Gain.GetPredictState().PitchStep
end

print(`\n== config ({L794_PASS})`)
check(type(ramp) == "table" and ramp.Enabled == ON, `C1 PitchRamp.Enabled = {tostring(ON)}`)
check(ramp.Step == 0.06 and ramp.MaxSteps == 8 and ramp.ResetAfter == 1.2, "C2 valeurs V0 de L-794 : 0,06 / 8 / 1,2 s")
check(LB.Rows == (if ON then 100 else 10), `C3 Config/Leaderboard.Rows = {if ON then 100 else 10} ({LB.Rows})`)
check(LB.PlainRows == 10 and LB.MaxPage == 100, "C4 PlainRows 10, page de GetSortedAsync au plus 100")

print("\n== P1. Série de 12 plaques à 0,3 s d'écart")
local s0 = #SOUNDS_PLAYED
local steps, speeds = {}, {}
for k = 1, 12 do
	collect(k)
	step(1 / 30)
	table.insert(steps, stepOf())
	table.insert(speeds, padSounds(s0)[k] and padSounds(s0)[k].sound.PlaybackSpeed or -1)
	step(0.3)
end
check(#padSounds(s0) == 12, `P1a un seul son par plaque ({#padSounds(s0)})`)
if ON then
	local okSteps = true
	for k = 1, 12 do
		okSteps = okSteps and steps[k] == math.min(k - 1, ramp.MaxSteps)
	end
	check(okSteps, `P1b cran 0,1,2...8 puis reste à 8 ({table.concat(steps, ",")})`)
	local okSpeeds = true
	for k = 1, 12 do
		local want = (1 + ramp.Step) ^ math.min(k - 1, ramp.MaxSteps)
		okSpeeds = okSpeeds and math.abs(speeds[k] - want) < 1e-9
	end
	check(okSpeeds, "P1c PlaybackSpeed = (1 + Step)^cran, sans hasard")
	check(math.abs(speeds[12] - 1.06 ^ 8) < 1e-9 and speeds[12] < 1.6 + 0.01, `P1d au plafond ≈ 1,59 ({speeds[12]})`)
else
	local zero, jit = true, true
	for k = 1, 12 do
		zero = zero and steps[k] == 0
		jit = jit and math.abs(speeds[k] - 1) <= Flash.PitchJitter + 1e-9
	end
	check(zero, "P1b PitchStep reste 0")
	check(jit, "P1c hauteur 1 ± PitchJitter, comme avant")
end

print("\n== P2. Pause plus longue que ResetAfter : retour au ton de base")
step(ramp.ResetAfter + 0.3)
s0 = #SOUNDS_PLAYED
collect(1)
step(1 / 30)
check(stepOf() == 0, `P2a cran 0 après la pause ({stepOf()})`)
local first = padSounds(s0)[1]
check(first ~= nil and (if ON then math.abs(first.sound.PlaybackSpeed - 1) < 1e-9 else math.abs(first.sound.PlaybackSpeed - 1) <= Flash.PitchJitter + 1e-9), "P2b hauteur de base")
step(0.3)
collect(2)
step(1 / 30)
check(stepOf() == (if ON then 1 else 0), `P2c plaque suivante : cran {if ON then 1 else 0} ({stepOf()})`)

print("\n== P3. Pause juste sous ResetAfter : la série continue")
step(ramp.ResetAfter - 0.1)
collect(3)
step(1 / 30)
check(stepOf() == (if ON then 2 else 0), `P3a cran {if ON then 2 else 0} ({stepOf()})`)

summary()
