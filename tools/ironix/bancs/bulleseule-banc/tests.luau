-- Banc bulleseule (Cantin 14/12, Features.BubbleNoneDuringBoost ; NONE_ON posé par run.sh) : jamais deux bulles à la fois,
-- aucune bulle du tapis pendant le bonus d'une bulle (payée ou gratuite). Harnais et aides repris de bullegratuite.
-- Attentes en littéraux : SpawnMin = 4 s (Random bouché), ×100 payé = 3 crédits, un par seconde.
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
local tag = if NONE_ON then "" else " [coupé : comme avant]"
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

-- A. ×100 payé juste avant l'heure de la bulle : aucune bulle tant que le bonus tourne -----------------------------------
local function anyBubbleFor(seconds)
	local seen = false
	for _ = 1, math.floor(seconds / FRAME + 0.5) do
		frame(FRAME)
		if #BubbleService.GetBubbles(P) > 0 then
			seen = true
		end
	end
	return seen
end
DRAWS = { 2, 2, 2 }
check("A0 monte", mount())
run(2.5)
grantPaid(100)
check("A1 boost ×100 appliqué", TrainingService.BubbleMultiplier(P) == 100)
local during = false
local start = NOW
while TrainingService.BubbleMultiplier(P) > 1 and NOW - start < 10 do
	frame(FRAME)
	if #BubbleService.GetBubbles(P) > 0 then
		during = true
	end
end
local boostEnd = NOW
print(`  mesure A : bonus fini {string.format("%.2f", boostEnd - start)} s après l'achat, bulle pendant le bonus : {tostring(during)}`)
check("A2 le bonus ×100 se termine (moins de 10 s)", NOW - start < 10, NOW - start)
if NONE_ON then
	check("A3 aucune bulle pendant le bonus" .. tag, during == false)
	local early = anyBubbleFor(3.8)
	check("A4 pas de bulle dans les 3,8 s après la fin du bonus" .. tag, early == false)
	local later = anyBubbleFor(1.5)
	check("A5 la bulle suivante vient ensuite (SpawnMin = 4 s)" .. tag, later == true)
else
	check("A3 une bulle apparaît pendant le bonus" .. tag, during == true)
end
jump()
away()

-- B. Bulle gratuite prise : aucune nouvelle bulle pendant son bonus ---------------------------------------------------
DRAWS = { 2, 2, 2 }
check("B0 monte", mount())
local bubble = waitBubble()
check("B1 bulle gratuite ×2 apparue", bubble ~= nil and bubble.multiplier == 2)
local ok = BubbleService.Claim(P, if bubble then bubble.id else "?")
check("B2 prise, bonus ×2 en cours", ok == true and TrainingService.BubbleMultiplier(P) == 2)
local duringB = false
local startB = NOW
while TrainingService.BubbleMultiplier(P) > 1 and NOW - startB < 10 do
	frame(FRAME)
	if #BubbleService.GetBubbles(P) > 0 then
		duringB = true
	end
end
check("B3 aucune bulle pendant le bonus gratuit", duringB == false)
jump()
away()

print(`banc bulleseule : {CHECKS} vérification(s), {FAILS} échec(s)`)
