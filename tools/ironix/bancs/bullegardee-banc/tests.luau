-- Banc bullegardee (audit du 13/12, P1) : bulle payée, crédits gardés à la fin de séance (Features.PaidBubbleKeep).
-- KEEP_ON (posé par run.sh) : true = interrupteur allumé, false = coupé (comme avant : le reste est perdu).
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
local tag = if KEEP_ON then "" else " [coupé : comme avant]"

-- A. Saut pendant un ×100 payé, puis saut pendant le reste rendu ------------------------------------------------------
check("A0 monte", mount())
nextCredit()
grantPaid(100)
check("A1 boost ×100 appliqué tout de suite, entrée retirée du profil", #owed() == 0 and TrainingService.BubbleMultiplier(P) == 100, owedText())
local a1 = nextCredit()
check("A2 1er crédit ×100", a1 == 800, a1)
run(0.2, 0.01)
jump()
check("A3 descendu, bonus fini", machineOf(P) == nil and TrainingService.BubbleMultiplier(P) == 1)
print(`  mesure A : après le saut, profil {owedText()}`)
if KEEP_ON then
	check("A4 2 crédits ×100 rendus au profil", owedIs(100, 2), owedText())
else
	check("A4 rien de rendu" .. tag, #owed() == 0, owedText())
end
away()
check("A5 remonte", mount())
local a6 = nextCredit()
check("A6 1er crédit au retour" .. tag, a6 == (if KEEP_ON then 800 else 8), a6)
run(0.2, 0.01)
jump()
if KEEP_ON then
	check("A7 2e saut : 1 crédit ×100 rendu", owedIs(100, 1), owedText())
else
	check("A7 rien de rendu" .. tag, #owed() == 0, owedText())
end
away()
check("A8 remonte", mount())
local a9 = take(2)
check("A9 crédits au retour" .. tag, same(a9, if KEEP_ON then { 800, 8 } else { 8, 8 }), fmt(a9))
check("A10 profil vide, plus de bonus", #owed() == 0 and TrainingService.BubbleMultiplier(P) == 1, owedText())
jump()
check("A11 saut sans bonus : rien de rendu", #owed() == 0, owedText())
away()

-- B. Mort pendant un ×50 payé -----------------------------------------------------------------------------------------
check("B0 monte", mount())
grantPaid(50)
local b1 = nextCredit()
check("B1 1er crédit ×50", b1 == 400, b1)
aliceHum.Health = 0
frame(FRAME)
check("B2 mort : séance finie", not TrainingService.IsTraining(P))
if KEEP_ON then
	check("B3 2 crédits ×50 rendus au profil", owedIs(50, 2), owedText())
else
	check("B3 rien de rendu" .. tag, #owed() == 0, owedText())
end
aliceHum.Health = 100
away()
check("B4 remonte (réapparu)", mount())
local b5 = take(3)
check("B5 crédits au retour" .. tag, same(b5, if KEEP_ON then { 400, 400, 8 } else { 8, 8, 8 }), fmt(b5))
check("B6 profil vide", #owed() == 0, owedText())
jump()
away()

-- C. Sorti du tapis par un service (renaissance, tuto…) pendant un ×20 payé ------------------------------------------
check("C0 monte", mount())
grantPaid(20)
local c1 = nextCredit()
check("C1 1er crédit ×20", c1 == 160, c1)
TrainingService.Stop(P)
check("C2 séance finie", not TrainingService.IsTraining(P))
if KEEP_ON then
	check("C3 2 crédits ×20 rendus au profil", owedIs(20, 2), owedText())
else
	check("C3 rien de rendu" .. tag, #owed() == 0, owedText())
end
away()
check("C4 remonte", mount())
local c5 = take(3)
check("C5 crédits au retour" .. tag, same(c5, if KEEP_ON then { 160, 160, 8 } else { 8, 8, 8 }), fmt(c5))
check("C6 profil vide", #owed() == 0, owedText())
jump()
away()

-- D. Bulle gratuite coupée par un saut : rien de rendu (règle du 09/12 inchangée) -------------------------------------
DRAWS = { 3 }
check("D0 monte", mount())
local bubble = nil
for _ = 1, 700 do
	local list = BubbleService.GetBubbles(P)
	if #list > 0 and NOW - (list[1].expiresAt - Bubbles.Lifetime) >= Bubbles.ClaimMinAge + 0.05 then
		bubble = list[1]
		break
	end
	frame(0.01)
end
check("D1 bulle gratuite ×3 apparue", bubble ~= nil and bubble.multiplier == 3)
local okD = BubbleService.Claim(P, if bubble then bubble.id else "?")
check("D2 prise : ×3", okD == true and TrainingService.BubbleMultiplier(P) == 3)
local d3 = nextCredit()
check("D3 1er crédit ×3", d3 == 24, d3)
jump()
check("D4 saut : rien de rendu (bulle gratuite)", #owed() == 0, owedText())
away()
check("D5 remonte", mount())
local d6 = take(2)
check("D6 crédits normaux au retour", same(d6, { 8, 8 }), fmt(d6))
jump()
away()

-- E. Boost payé fini normalement, puis saut : rien de rendu, pas de doublon --------------------------------------------
check("E0 monte", mount())
grantPaid(10)
local e1 = take(4)
check("E1 3 crédits ×10 puis normal", same(e1, { 80, 80, 80, 8 }), fmt(e1))
jump()
check("E2 saut après la fin : rien de rendu", #owed() == 0, owedText())
away()
check("E3 remonte", mount())
local e4 = take(1)
check("E4 crédit normal", same(e4, { 8 }), fmt(e4))
jump()
away()

-- F. Bulle gratuite prise pendant un ×100 payé, attente coupée (relance d aujourd hui), puis saut : au plus 3 crédits ×100 en tout ---------------------
DRAWS = { 2 }
check("F0 monte", mount())
run(2.5)
local fromF = #CREDITS
grantPaid(100)
check("F1 boost ×100 appliqué", TrainingService.BubbleMultiplier(P) == 100)
bubble = nil
for _ = 1, 700 do
	local list = BubbleService.GetBubbles(P)
	if #list > 0 and NOW - (list[1].expiresAt - Bubbles.Lifetime) >= Bubbles.ClaimMinAge + 0.05 then
		bubble = list[1]
		break
	end
	frame(0.01)
end
check("F2 bulle gratuite ×2 apparue", bubble ~= nil and bubble.multiplier == 2)
local okF = BubbleService.Claim(P, if bubble then bubble.id else "?")
check("F3 prise : la plus forte garde la place (×100, relance inchangée)", okF == true and TrainingService.BubbleMultiplier(P) == 100)
LEAVE:Fire(P) -- saut tout de suite après la prise
frame(0.001)
print(`  mesure F : après le saut, profil {owedText()}`)
if KEEP_ON then
	check("F4 seul le reste payé (1 crédit ×100) rendu, pas les 3 de la relance", owedIs(100, 1), owedText())
else
	check("F4 rien de rendu" .. tag, #owed() == 0, owedText())
end
away()
check("F5 remonte", mount())
local f6 = take(4)
check("F6 crédits au retour" .. tag, same(f6, if KEEP_ON then { 800, 8, 8, 8 } else { 8, 8, 8, 8 }), fmt(f6))
check("F7 profil vide", #owed() == 0, owedText())
local paid100 = 0
for i = fromF + 1, #CREDITS do
	if CREDITS[i].d == 800 then
		paid100 += 1
	end
end
check("F8 au plus 3 crédits ×100 par achat, toutes séances confondues" .. tag, paid100 == (if KEEP_ON then 3 else 2), paid100)
jump()
away()

-- H. Entrée rendue abîmée (Credits trop grand) : jamais plus que les crédits d'une bulle (allumé seulement) ------------
if KEEP_ON then
	DATA[P].PaidBubbleBoosts = { { Multiplier = 100, At = 1, Credits = 50 } }
	check("H0 monte", mount())
	local h1 = take(4)
	check("H1 Credits = 50 : 3 crédits ×100 au plus", same(h1, { 800, 800, 800, 8 }), fmt(h1))
	check("H2 profil vide", #owed() == 0, owedText())
	jump()
	away()
	for _, bad in { 0, -2 } do
		DATA[P].PaidBubbleBoosts = { { Multiplier = 100, At = 1, Credits = bad } }
		check(`H3 monte (Credits = {bad})`, mount())
		local h3 = take(2)
		check(`H4 Credits = {bad} : aucun crédit ×100`, same(h3, { 8, 8 }), fmt(h3))
		check(`H5 entrée retirée (Credits = {bad})`, #owed() == 0, owedText())
		jump()
		away()
	end
end

-- G. Départ du jeu pendant un ×100 payé, profil sauvegardé puis rechargé (deux fois) ------------------------------------
local function leaveGame()
	for _, fn in RELEASING do
		fn(P) -- DataService.runReleasing : avant la libération du profil
	end
	local kept = deepCopy(DATA[P])
	P.Parent = nil
	Players.PlayerRemoving:Fire(P)
	NOT_LOADED[P] = true
	frame(FRAME)
	return kept
end
local function rejoin(saved)
	local old = P
	local p = newPlayer("Alice")
	DATA[p] = saved
	releasePlot(old, plot)
	assignPlot(p, plot)
	P = p
	lastSpeed = SPEED[P] or 0
	frame(FRAME)
	return p
end
check("G0 monte", mount())
grantPaid(100)
local g1 = nextCredit()
check("G1 1er crédit ×100", g1 == 800, g1)
local saved = leaveGame()
check("G2 séance finie au départ", not TrainingService.IsTraining(P))
local savedList = if type(saved.PaidBubbleBoosts) == "table" then saved.PaidBubbleBoosts else {}
if KEEP_ON then
	check(
		"G3 profil sauvegardé : 2 crédits ×100",
		#savedList == 1 and savedList[1].Multiplier == 100 and savedList[1].Credits == 2,
		#savedList
	)
else
	check("G3 profil sauvegardé sans boost" .. tag, #savedList == 0, #savedList)
end
rejoin(saved)
away()
check("G4 revenu, remonte", mount())
local g5 = take(3)
check("G5 crédits au retour" .. tag, same(g5, if KEEP_ON then { 800, 800, 8 } else { 8, 8, 8 }), fmt(g5))
check("G6 profil vide", #owed() == 0, owedText())
local saved2 = leaveGame()
local saved2List = if type(saved2.PaidBubbleBoosts) == "table" then saved2.PaidBubbleBoosts else {}
check("G7 2e départ : rien en attente", #saved2List == 0, #saved2List)
rejoin(saved2)
away()
check("G8 revenu, remonte", mount())
local g9 = take(2)
check("G9 rien de plus (une seule fois)", same(g9, { 8, 8 }), fmt(g9))

print(`banc bullegardee : {CHECKS} vérification(s), {FAILS} échec(s)`)
