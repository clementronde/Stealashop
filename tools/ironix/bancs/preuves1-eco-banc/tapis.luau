-- Banc preuves1-eco, partie tapis (lot PREUVES-1, 17/12) : T-498 « courir puis cliquer ou toucher l'écran plusieurs fois :
-- le gain par seconde ne change pas ». Vrai TrainingService sur le harnais a65 (copie a134, comme bullerythme) ;
-- Shared/LiveFeatures bouchonné sur les interrupteurs PROD de la passe (FEATURES, écrit par run.sh depuis la copie).
-- Formulas du harnais : gain du tapis = 2^niveau (niveau 3 : 8 Vitesse par seconde). Attendus en littéraux.
-- Régressions attrapées : un TrainTap qui rapporte quelque chose (TapBonus ≠ 0, ancien bug « chaque clic donne un ×2 ») ;
-- des taps qui accélèrent ou ralentissent la cadence ; le client qui renvoie TrainTap à chaque clic.
local FRAME = 1 / 20
local alice = newPlayer("Alice")
newPlot("PLOT_Shop_01", alice, Vector3.new(0, 0, 0))
TrainingService.Init()
DATA[alice].Upgrades.Treadmill = 3

CREDITS = {}
local last = 0
local function frame(dt)
	NOW += dt
	HEARTBEAT:Fire(dt)
	local v = SPEED[alice] or 0
	if v ~= last then
		table.insert(CREDITS, v - last)
		last = v
	end
end
-- Court `seconds` s (pas FRAME) avec `tapsPerSecond` TrainTap par seconde ; renvoie le nombre de taps, la Vitesse gagnée et
-- la liste des crédits versés pendant ce temps.
local function run(seconds, tapsPerSecond)
	local n = math.floor(seconds / FRAME + 0.5)
	local every = if tapsPerSecond > 0 then math.max(1, math.floor((1 / tapsPerSecond) / FRAME + 0.5)) else 0
	local taps = 0
	local from, k = SPEED[alice] or 0, #CREDITS
	for i = 1, n do
		if every > 0 and i % every == 0 then
			TAP:Fire(alice)
			taps += 1
		end
		frame(FRAME)
	end
	local list = {}
	for i = k + 1, #CREDITS do
		table.insert(list, CREDITS[i])
	end
	return taps, (SPEED[alice] or 0) - from, list
end
local function allEight(list)
	for _, c in list do
		if c ~= 8 then
			return false
		end
	end
	return #list > 0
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

check("T-498 réglage : Training.Treadmill.TapBonus = 0 (un clic au tapis ne rapporte rien)", requireModule(ReplicatedStorage.Shared.Config.Training).Treadmill.TapBonus == 0)
walk(alice, Vector3.new(5, 3, 0.5), Vector3.new(0.5, 3, 0.5))
check("T-498 Alice court sur le tapis", machineOf(alice) == "Treadmill", machineOf(alice))
run(3, 0) -- la séance est lancée
-- Le serveur verse un crédit par seconde ; une fenêtre de 10 s en contient 9 à 11 selon la phase : on juge chaque crédit (8,
-- jamais plus) et le total sur 30 s (240 ± un crédit).
local _, still, cStill = run(30, 0)
print(`  mesure T-498 : 30 s sans clic : +{still} en {#cStill} crédits`)
check("T-498 30 s de course sans clic : chaque crédit vaut 8, total 240 ± 8", allEight(cStill) and math.abs(still - 240) <= 8, `{still}, {table.concat(cStill, " ")}`)
local taps, tapped, cTap = run(30, 6)
print(`  mesure T-498 : 30 s avec {taps} clics : +{tapped} en {#cTap} crédits`)
check("T-498 30 s de course avec environ 6 clics par seconde : chaque crédit vaut toujours 8 (le gain par seconde ne change pas)", allEight(cTap) and taps >= 170, `{taps} clics, {table.concat(cTap, " ")}`)
check("T-498 30 s avec clics : total 240 ± 8, comme sans clic", math.abs(tapped - 240) <= 8 and math.abs(tapped - still) <= 8, `{tapped} contre {still}`)
local taps2, spam, cSpam = run(10, 20)
check("T-498 10 s avec 20 touches par seconde (au-delà du débit du remote) : chaque crédit vaut 8", allEight(cSpam) and taps2 >= 190, `{taps2} touches, {table.concat(cSpam, " ")}`)

-- Client (TrainingController, lu dans la source) : au tapis, TrainTap n'est pas envoyé quand le bonus de tap est nul
-- (TrainTapSkip, PROD true). Le serveur ci-dessus prouve que même envoyé, un tap ne change rien.
local ctl = SOURCES["client/Controllers/TrainingController.luau"]
local sendTap = ctl and string.match(ctl, "local function sendTap%(kind: string%)(.-)\nend\n")
check("T-498 client : sendTap sort avant TrainTap:Fire quand le tap est inutile (TrainTapSkip)", sendTap ~= nil
	and string.find(sendTap, 'if kind == "Treadmill" and tapUseless() then\n\t\treturn\n\tend', 1, true) ~= nil
	and string.find(sendTap, "TrainTap:Fire()", 1, true) > string.find(sendTap, "tapUseless()", 1, true))
check("T-498 Features.TrainTapSkip = true (vue PROD de la passe)", FEATURES.TrainTapSkip == true)

print(string.format("banc preuves1-eco tapis : %d vérification(s), %d échec(s)", CHECKS, FAILS))
print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))
