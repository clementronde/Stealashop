-- Banc bullegratuite (audit du 13/12, tapis P3, Features.FreeBubbleWaitsPaid ; WAIT_ON posé par run.sh).
-- WAIT_ON : true = allumé, false = coupé (comme avant).
-- Attentes en littéraux : tapis niveau 3 = 8 par seconde (Formulas.TreadmillGain du harnais : 2^3) ; ×10, ×20, ×50, ×100
-- = 3 crédits (Config/Bubbles.BoostCreditsBig, dès ×BigFrom = 10), ×3 gratuite = 2 crédits (BoostCredits).
local FRAME = 1 / 20

Enum.EasingStyle = { Back = { Name = "Back" }, Quad = { Name = "Quad" }, Linear = { Name = "Linear" } }
Enum.EasingDirection = { In = { Name = "In" }, Out = { Name = "Out" } }
Color3 = {
	fromHex = function(hex)
		return { hex = hex }
	end,
	new = function(r, g, b)
		return { r = r, g = g, b = b }
	end,
}
Random = {
	new = function()
		return {
			NextNumber = function(_, a, _b)
				return a -- intervalle des bulles : SpawnMin (4 s) à chaque fois
			end,
		}
	end,
}

local NetStub = requireModule(ReplicatedStorage.Shared.Net.Net)
NetStub.Server.BubbleSpawn = { Fire = function() end }
NetStub.Server.BubbleGone = { Fire = function() end }
NetStub.Server.ClaimBubble = newSignal()

-- Écouteurs d'OnProfileReleasing (départ : TrainingService finit la séance avant la libération du profil).
RELEASING = {}
local DataStub = requireModule(game:FindFirstChild("Services"):FindFirstChild("DataService"))
DataStub.OnProfileReleasing = function(fn)
	table.insert(RELEASING, fn)
	return function() end
end

local bubblesModule = newInst("ModuleScript", "Bubbles", ReplicatedStorage.Shared.Config)
bubblesModule._key = "shared/Config/Bubbles.luau"
local serviceModule = newInst("ModuleScript", "BubbleService", game:FindFirstChild("Services"))
serviceModule._key = "server/Services/BubbleService.luau"
local Bubbles = requireModule(bubblesModule)
local BubbleService = requireModule(serviceModule)
check(
	"K0 Config/Bubbles : BoostCredits 2, BoostCreditsBig 3, BigFrom 10",
	Bubbles.BoostCredits == 2 and Bubbles.BoostCreditsBig == 3 and Bubbles.BigFrom == 10
)

DRAWS = {}
BubbleService.Draw = function()
	if #DRAWS > 0 then
		return table.remove(DRAWS, 1)
	end
	return 2
end

local alice, _, aliceHum = newPlayer("Alice")
local plot = newPlot("PLOT_Shop_01", alice, Vector3.new(0, 0, 0))
TrainingService.Init()
BubbleService.Init()
check("K1 un écouteur de départ (TrainingService)", #RELEASING >= 1, #RELEASING)
DATA[alice].Upgrades.Treadmill = 3 -- 8 par seconde

local P = alice
CREDITS = {}
local lastSpeed = 0
local function frame(dt)
	NOW += dt
	HEARTBEAT:Fire(dt)
	local s = SPEED[P] or 0
	if s ~= lastSpeed then
		table.insert(CREDITS, { t = NOW, d = s - lastSpeed })
		lastSpeed = s
	end
end
local function run(seconds, dt)
	dt = dt or FRAME
	for _ = 1, math.floor(seconds / dt + 0.5) do
		frame(dt)
	end
end
local function nextCredit()
	local n = #CREDITS
	local guard = 0
	while #CREDITS == n and guard < 300 do
		frame(0.01)
		guard += 1
	end
	local c = CREDITS[#CREDITS]
	return if #CREDITS > n and c then c.d else 0
end
local function take(n)
	local r = {}
	for i = 1, n do
		r[i] = nextCredit()
	end
	return r
end
local function same(r, expected)
	if #r ~= #expected then
		return false
	end
	for i, v in expected do
		if r[i] ~= v then
			return false
		end
	end
	return true
end
local function fmt(r)
	local t = {}
	for i, v in r do
		t[i] = tostring(v)
	end
	return table.concat(t, ", ")
end
local function walk(p, from, to)
	local d = to - from
	for i = 0, 12 do
		if machineOf(p) ~= nil then
			break
		end
		moveTo(p, from + d * (i / 12))
		frame(FRAME)
	end
end
local function mount()
	walk(P, Vector3.new(5, 3, 0.5), Vector3.new(0.5, 3, 0.5))
	return machineOf(P) == "Treadmill"
end
local function away()
	moveTo(P, Vector3.new(10, 3, -400))
	run(1)
end
local function jump()
	LEAVE:Fire(P) -- TrainLeave : saut (TreadmillLock) ou mouvement
	frame(FRAME)
end
local function owed()
	local list = DATA[P].PaidBubbleBoosts
	return if type(list) == "table" then list else {}
end
local function owedText()
	local t = {}
	for _, e in owed() do
		table.insert(t, `×{tostring(e.Multiplier)}/{tostring(e.Credits)}`)
	end
	return `[{table.concat(t, ", ")}]`
end
local function owedIs(multiplier, credits)
	local list = owed()
	return #list == 1 and list[1].Multiplier == multiplier and list[1].Credits == credits
end
-- Comme MonetizationService.PaidBubbles.grant : l'entrée dans le profil, puis BubbleService.PaidGranted.
local function grantPaid(multiplier)
	local data = DATA[P]
	if type(data.PaidBubbleBoosts) ~= "table" then
		data.PaidBubbleBoosts = {}
	end
	table.insert(data.PaidBubbleBoosts, { Multiplier = multiplier, At = 1 })
	BubbleService.PaidGranted(P, multiplier)
end
local function deepCopy(v)
	if type(v) ~= "table" then
		return v
	end
	local c = {}
	for k, x in v do
		c[k] = deepCopy(x)
	end
	return c
end
local tag = if WAIT_ON then "" else " [coupé : comme avant]"
local function waitBubble()
	for _ = 1, 700 do
		local list = BubbleService.GetBubbles(P)
		if #list > 0 and NOW - (list[1].expiresAt - Bubbles.Lifetime) >= Bubbles.ClaimMinAge + 0.05 then
			return list[1]
		end
		frame(0.01)
	end
	return nil
end

-- A. ×100 payé, bulle gratuite ×2 prise pendant ses crédits ----------------------------------------------------------
DRAWS = { 2 }
check("A0 monte", mount())
run(2.5)
grantPaid(100)
check("A1 boost ×100 appliqué", TrainingService.BubbleMultiplier(P) == 100)
local bubble = waitBubble()
check("A2 bulle gratuite ×2 apparue", bubble ~= nil and bubble.multiplier == 2)
local ok, gain = BubbleService.Claim(P, if bubble then bubble.id else "?")
check("A3 prise (true, 0), bulle retirée", ok == true and gain == 0 and #BubbleService.GetBubbles(P) == 0, tostring(gain))
local a = take(6)
-- Tapis niveau 3 = 8/s ; ×100 = 800 ; ×2 = 16. Éteint : le ×100 est relancé (5 crédits), la bulle ×2 perdue.
-- Le 1er crédit lu peut être le 2e ou 3e du boost payé selon l'heure de prise : on compte les crédits ×100.
local n100, n2, idx2 = 0, 0, 0
for i, v in a do
	if v == 800 then
		n100 += 1
	elseif v == 16 then
		n2 += 1
		if idx2 == 0 then
			idx2 = i
		end
	end
end
print(`  mesure A : crédits {fmt(a)}`)
if WAIT_ON then
	check("A4 les crédits ×100 restants (au plus 3), jamais relancés" .. tag, n100 <= 3 and n100 >= 1, fmt(a))
	check("A5 puis 2 crédits ×2 (la bulle gratuite), puis normal" .. tag, n2 == 2 and a[#a] == 8, fmt(a))
else
	check("A4 relancé : 3 crédits ×100 après la prise" .. tag, n100 == 3, fmt(a))
	check("A5 la bulle ×2 est perdue" .. tag, n2 == 0, fmt(a))
end
jump()
away()

-- B. Bulle prise pendant le boost : tous les crédits depuis l'achat, comptés à la source ---------------------------------
DRAWS = { 2 }
check("B0 monte", mount())
run(2.5)
local from = #CREDITS
grantPaid(100)
bubble = waitBubble()
local okB = BubbleService.Claim(P, if bubble then bubble.id else "?")
check("B2 prise", okB == true)
take(8)
local total100, total2 = 0, 0
for i = from + 1, #CREDITS do
	if CREDITS[i].d == 800 then
		total100 += 1
	elseif CREDITS[i].d == 16 then
		total2 += 1
	end
end
print(`  mesure B : ×100 = {total100}, ×2 = {total2}`)
if WAIT_ON then
	check("B3 exactement 3 crédits ×100 en tout" .. tag, total100 == 3, total100)
	check("B4 exactement 2 crédits ×2 ensuite" .. tag, total2 == 2, total2)
else
	check("B3 relance : 5 crédits ×100" .. tag, total100 == 5, total100)
	check("B4 bulle ×2 perdue" .. tag, total2 == 0, total2)
end
jump()
away()

-- C. Saut pendant l'attente : la bulle gratuite est perdue, le reste payé revient (PaidBubbleKeep intact) -------------
DRAWS = { 2 }
check("C0 monte", mount())
run(2.5)
grantPaid(100)
bubble = waitBubble()
BubbleService.Claim(P, if bubble then bubble.id else "?")
jump()
if WAIT_ON then
	local list = owed()
	check("C1 reste payé rendu, aucune entrée ×2", #list == 1 and list[1].Multiplier == 100, owedText())
end
away()
check("C2 remonte", mount())
local c = take(4)
print(`  mesure C : crédits {fmt(c)}`)
if WAIT_ON then
	check("C3 aucun crédit ×2 (bulle gratuite perdue)", not table.find(c, 16), fmt(c))
end

print(`banc bullegratuite : {CHECKS} vérification(s), {FAILS} échec(s)`)
