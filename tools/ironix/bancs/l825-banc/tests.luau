-- Banc l825 (13/12, Clément 12/12 ; Features.TreadmillZoneEnter). Passe PASS (run.sh) : on, onlock, off, offlock ; FLAGS = la valeur
-- des interrupteurs lue par le faux LiveFeatures. Tapis d'Alice à l'origine (bande X ±1,5, Z ±3,25, dessus à 1,2 ; UsePoint tourné
-- vers −Z : l'avant, la console, est en −Z) ; UseZone X ±5, Z −7 à 6, Y de −1 à 10 (centre à 3, hauteur 6, plus ZONE_BELOW et
-- ZONE_ABOVE). Entrées d'a454 (côtés, arrière) : montent, allumé ou non. Console, coins, retombée d'un saut, haut : montent
-- allumé seulement. Chaque montée d'Alice regarde le serveur ET le client ; Bob (sans UseZone) et Carol (Void, 15,6 × 12,6) : serveur.
-- Chaque section dit quelle régression elle attrape (attentes en littéraux, jamais la formule testée).
local FRAME = 1 / 60
local function section(title) if VERBOSE then print("-- " .. title) end end
local ZE = PASS == "on" or PASS == "onlock"
local LOCK = PASS == "onlock" or PASS == "offlock"
local TZ = requireModule(ReplicatedStorage.Shared.TrainingZone)
check(`réglage : zoneEnter() = {tostring(ZE)}, locked() = {tostring(LOCK)} (passe {PASS})`, TZ.zoneEnter() == ZE and TZ.locked() == LOCK)

local alice = newPlayer("Alice")
local bob = newPlayer("Bob")
local carol = newPlayer("Carol")
local plotA = newInst("Model", "PLOT_Shop_01", nil)
plotA._tags.PlayerPlot = true
plotA:SetAttribute("OwnerUserId", alice.UserId)
plotA.Parent = workspace
table.insert(PLOTS, plotA)
OWNER[plotA] = alice
local treadA = buildTreadmill(plotA, vec(0, 0, 0), { useZone = { size = vec(10, 6, 13), offset = vec(0, 3, -0.5) } })
local _, treadB = newPlot("PLOT_Shop_02", bob, vec(0, 0, 100))
treadB:FindFirstChild("Frame").Size = vec(6, 1, 8)
local plotC = newInst("Model", "PLOT_Shop_03", nil)
plotC._tags.PlayerPlot = true
plotC:SetAttribute("OwnerUserId", carol.UserId)
plotC.Parent = workspace
table.insert(PLOTS, plotC)
OWNER[plotC] = carol
-- Variante Void : UseZone de 15,6 × 12,6 (X ±7,8, Z 194,7 à 206,3 autour de z = 200 + 0).
local treadC = buildTreadmill(plotC, vec(0, 0, 200), { useZone = { size = vec(15.6, 6, 12.6), offset = vec(0, 3, 0) } })
TrainingService.Init()
startClient(alice)

local STAND_T = vec(0, 4.2, 0)
local function away(p)
	setMove(p, 0, 0)
	moveTo(p, vec(p.UserId * 10, 3, -400))
	step(0.6, FRAME)
end
local function walk(p, from, to)
	local d = to - from
	local length = math.sqrt(d.X * d.X + d.Y * d.Y + d.Z * d.Z)
	local n = math.max(1, math.ceil(length / (16 * FRAME)))
	for i = 0, n do
		if machineOf(p) ~= nil or (p == alice and ANIM.playing.TreadmillRun) then
			break
		end
		moveTo(p, from + d * (i / n))
		step(FRAME, FRAME)
	end
end
local function hop(p, from, at)
	moveTo(p, from)
	step(FRAME, FRAME)
	moveTo(p, at)
	step(FRAME, FRAME)
end
local function onBoth()
	return machineOf(alice) == "Treadmill" and ANIM.playing.TreadmillRun == true and rootPos(alice) == STAND_T
end
local function offBoth()
	return machineOf(alice) == nil and ANIM.playing.TreadmillRun == nil
end
local function expectEnter(label, entered) -- monte si allumé (entered = ce que l'interrupteur doit changer), sinon rien
	check(label .. (if entered then " : monte (serveur et client)" else " : ne monte pas"), if entered then onBoth() else offBoth(), `{machineOf(alice)} {rootPos(alice)}`)
end
local function descend()
	if LOCK then
		step(0.5, FRAME)
		setState(alice, "Jumping")
		step(FRAME * 3, FRAME)
	else
		setMove(alice, 0, 1)
		step(FRAME, FRAME)
		setMove(alice, 0, 0)
	end
end

---------------------------------------------------------------- 1. entrées d'a454 : inchangées, allumé ou non
-- Régression attrapée : la UseZone qui remplace une règle au lieu de s'y ajouter ; côtés ou arrière perdus.
section("1 côtés et arrière (a454)")
away(alice)
walk(alice, vec(0, 3, 7.5), vec(0, 3, 4.5))
expectEnter("1a par l'arrière, arrêté à 1,25 stud du bout", true)
away(alice)
hop(alice, vec(6.5, 3, 0.5), vec(2.5, 3, 0.5))
expectEnter("1b contre le côté +X, à 1 stud", true)
away(alice)
hop(alice, vec(-6.5, 3, 0.5), vec(-2.5, 3, 0.5))
expectEnter("1c contre le côté −X", true)

-- Coupé, cercle d'L-608 allumé : le cercle (rayon 6 autour de la bande) comme avant, rien de la UseZone.
-- Régression attrapée : l'interrupteur coupé qui change quand même la zone du cercle.
if PASS == "offlock" then
	away(alice)
	walk(alice, vec(0, 3, -9.5), vec(0, 3, -5))
	expectEnter("1d cercle : console à 5 studs du centre (dans le rayon 6)", true)
	away(alice)
	hop(alice, vec(9, 3, 0), vec(5.5, 3, 0))
	expectEnter("1e cercle : à 5,5 studs de côté, hors de la UseZone mais dans le cercle", true)
	away(alice)
	hop(alice, vec(6.5, 3, -8), vec(4.5, 3, -6))
	expectEnter("1f cercle : coin avant de la UseZone, à 7,5 studs, hors du cercle", false)
	check("aucune erreur dans la sortie", not hasLog("ERREUR"))
	print("banc l825 (tapis, entrer dans la UseZone) : " .. CHECKS .. " vérification(s), " .. FAILS .. " échec(s)")
	return
end

---------------------------------------------------------------- 2. console, coins, retombée, haut : la nouveauté
-- Régression attrapée : la console (l'avant) ou un coin refusés ; la retombée d'un saut sur la console sans effet ; la montée par
-- le haut ratée ; hors passe allumée : une de ces entrées qui monte quand même (interrupteur sans effet).
section("2 console, coins, saut, haut")
away(alice)
walk(alice, vec(0, 3, -9.5), vec(0, 3, -5))
expectEnter("2a par l'avant, sur la console (z = −5)", ZE)
away(alice)
walk(alice, vec(3, 3, -9.5), vec(3, 3, -5.5))
expectEnter("2b sur la console, décalé de 3", ZE)
away(alice)
hop(alice, vec(6.5, 3, -8), vec(4.5, 3, -6))
expectEnter("2c dans le coin avant-droit de la UseZone", ZE)
away(alice)
hop(alice, vec(-6.5, 3, 7.5), vec(-4.5, 3, 5.5))
expectEnter("2d dans le coin arrière-gauche", ZE)
away(alice)
moveTo(alice, vec(0, 14, -9.5))
step(FRAME, FRAME)
walk(alice, vec(0, 14, -9.5), vec(0, 14, -6))
walk(alice, vec(0, 14, -6), vec(0, 3, -5))
expectEnter("2e saut par-dessus la console (14 studs, hors de la boîte), retombée sur la console", ZE)
away(alice)
hop(alice, vec(0, 30, 0), vec(0, 20, 0))
walk(alice, vec(0, 20, 0), vec(0, 3, 0))
expectEnter("2f depuis le haut, pile au-dessus de la bande, jusqu'à la bande", ZE)
away(alice)
hop(alice, vec(0, 30, -5), vec(0, 20, -5))
walk(alice, vec(0, 20, -5), vec(0, 3, -5))
expectEnter("2g depuis le haut, au-dessus de la console", ZE)

---------------------------------------------------------------- 3. hors de la UseZone : rien
-- Régression attrapée : la zone trop large (au-delà de la UseZone) ; passer à côté qui monte.
section("3 hors de la UseZone")
away(alice)
hop(alice, vec(9, 3, 0), vec(5.5, 3, 0))
step(0.5, FRAME)
check("3a à 0,5 stud de la UseZone, de côté : ne monte pas", offBoth())
away(alice)
hop(alice, vec(0, 3, -10), vec(0, 3, -7.5))
step(0.5, FRAME)
check("3b à 0,5 stud devant la UseZone : ne monte pas", offBoth())
away(alice)
hop(alice, vec(0, 3, 9), vec(0, 3, 6.5))
step(0.5, FRAME)
check("3c à 0,5 stud derrière la UseZone : ne monte pas", offBoth())

---------------------------------------------------------------- 4. seul le propriétaire
-- Régression attrapée : un joueur qui monte sur le tapis d'un autre en entrant dans sa UseZone.
section("4 propriétaire seul")
away(alice)
walk(alice, vec(0, 3, 93), vec(0, 3, 96.5))
step(0.5, FRAME)
check("4a Alice entre dans la zone du tapis de Bob (par l'avant) : ne monte pas", offBoth())
away(alice)
walk(alice, vec(0, 3, 193), vec(0, 3, 196))
step(0.5, FRAME)
check("4b Alice dans la UseZone de Carol : ne monte pas", offBoth())
away(bob)
walk(bob, vec(0, 3, 93), vec(0, 3, 96.5))
check(`4c Bob (sans UseZone, zone de secours) par l'avant, sur sa console : {if ZE then "monte" else "ne monte pas"} (serveur)`, (machineOf(bob) == "Treadmill") == ZE, machineOf(bob))
away(bob)
walk(bob, vec(-20, 3, -5), vec(0, 3, -5)) -- Bob dans la UseZone d'Alice
step(0.5, FRAME)
check("4d Bob dans la UseZone d'Alice : ne monte pas", machineOf(bob) == nil, machineOf(bob))
check("4e Alice n'a pas été prise pour monter à la place de Bob", offBoth())
away(bob)

---------------------------------------------------------------- 5. variante Void (UseZone 15,6 × 12,6)
-- Régression attrapée : une zone figée sur la UseZone des tapis de base ; la UseZone de Void non lue telle quelle.
section("5 variante Void")
away(carol)
hop(carol, vec(10, 3, 200), vec(7.4, 3, 200))
check(`5a Carol à 7,4 studs du centre (sur le bord de la UseZone de Void) : {if ZE then "monte" else "ne monte pas"} (serveur)`, (machineOf(carol) == "Treadmill") == ZE, machineOf(carol))
away(carol)
hop(carol, vec(10, 3, 200), vec(8.2, 3, 200))
step(0.5, FRAME)
check("5b à 8,2 studs : hors de la UseZone de Void, ne monte pas", machineOf(carol) == nil)
away(carol)

---------------------------------------------------------------- 6. descente volontaire : blocage
-- Régression attrapée : remontée en boucle après être descendu en restant dans la UseZone (console, coin) ; blocage jamais levé.
section("6 descente volontaire")
if ZE then
	away(alice)
	walk(alice, vec(0, 3, -9.5), vec(0, 3, -5))
	expectEnter("6a monté par la console", true)
	descend()
	check("6b descendu (serveur et client)", offBoth())
	step(1.5, FRAME)
	check("6c descendu et resté dans la UseZone : ne remonte pas en boucle", offBoth())
	hop(alice, rootPos(alice), vec(4.5, 3, -6))
	step(1.5, FRAME)
	check("6d allé dans le coin de la UseZone : toujours bloqué", offBoth())
	hop(alice, rootPos(alice), vec(9, 3, 0))
	step(0.5, FRAME)
	check("6e sorti de la UseZone : débloqué, mais hors zone rien", offBoth())
	hop(alice, vec(0, 3, -9.5), vec(0, 3, -5))
	step(0.5, FRAME)
	expectEnter("6f rentré par la console : remonte", true)
	away(alice)
else
	away(alice)
	walk(alice, vec(0, 3, 7.5), vec(0, 3, 4.5))
	descend()
	step(1.5, FRAME)
	check("6a coupé : descendu par l'arrière, ne remonte pas en boucle (a454)", offBoth())
	away(alice)
end

---------------------------------------------------------------- 7. géométrie directe (Shared/TrainingZone)
-- Régression attrapée : inZone / overZone / track qui divergent entre serveur et client (même module) ; coupé : track d'a454 refait.
section("7 géométrie")
local zoneA = TZ.describe(treadA, "Treadmill")
check(`7a inZone console (0, 3, −5) : {tostring(ZE or not LOCK)}`, TZ.inZone(zoneA, vec(0, 3, -5)) == (ZE or not LOCK))
check(`7b inZone coin (4.5, 3, −6) : {tostring(ZE or not LOCK)}`, TZ.inZone(zoneA, vec(4.5, 3, -6)) == (ZE or not LOCK))
check("7c inZone hors UseZone (5.5, 3, 0) : faux", TZ.inZone(zoneA, vec(5.5, 3, 0)) == (not ZE and LOCK and false))
check(`7d overZone coin (4.5, 40, −6), à toute hauteur : {tostring(ZE or not LOCK)}`, TZ.overZone(zoneA, vec(4.5, 40, -6)) == (ZE or not LOCK))
local ap = TZ.newApproach()
TZ.track(ap, zoneA, vec(0, 3, -9))
check(`7e track d'une entrée par l'avant (0, 3, −5), première position hors zone : {tostring(ZE)}`, TZ.track(ap, zoneA, vec(0, 3, -5)) == (ZE or LOCK))
local ap2 = TZ.newApproach()
TZ.track(ap2, zoneA, vec(0, 3, 7.5))
check("7f track d'une entrée par l'arrière (0, 3, 4.5) : vrai (a454)", TZ.track(ap2, zoneA, vec(0, 3, 4.5)) == true)
local zoneBench = TZ.describe(buildBench(plotA, vec(20, 0, 0)), "Bench")
check("7g banc : track toujours vrai, interrupteur sans effet", TZ.track(TZ.newApproach(), zoneBench, vec(22, 3, 0)) == true)

check("aucune erreur dans la sortie", not hasLog("ERREUR"))
print("banc l825 (tapis, entrer dans la UseZone) : " .. CHECKS .. " vérification(s), " .. FAILS .. " échec(s)")
