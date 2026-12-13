--!nocheck
-- sprintdepart (Cantin 14/12) : vrai GuardService._LawSpeed, pas à pas (1/30 s), sur un vigile de jour simulé de la zone 2
-- et un voleur qui fuit tout droit à WALK studs/s, écart de départ GAP0 (le cas du Play de Cantin : Speed 113 664, marche
-- du couloir 68,84, rapport agents/fix-1412b/bug-sprint-vigile-rapport.md). Le vigile avance de la vitesse rendue par la
-- loi (pas de Humanoid ni de pathfinding : le banc prouve la loi, pas le ressenti). SPRINT_ON, SPRINT_RESUME : pre.<nom>.luau.
-- Attentes écrites sans la loi testée : D = max(Chase.V3.HoldDistance, Chase.V3.HoldSeconds × WALK), lus dans Config ;
-- plafond d'aujourd'hui = la marche du voleur (1,3 × vitesse de zone en dessous, Chase.Resume).
-- Régressions attrapées : ruée bridée à la marche sur une poursuite neuve (le défaut) ; plafond perdu pendant une reprise
-- (bond de rattrapage du 10/12) ; coupé (PROD) qui change.
local WALK = 68.84
local GAP0 = 80
local ZONE = 2

do
	local guardFolder = folder(SERVICES, "Guard")
	for key in SOURCES do
		local name = string.match(key, "^server/Services/Guard/([%w_]+)%.luau$")
		if name then
			moduleScript(guardFolder, name, key)
		end
	end
end

startServer()
setStrict(true)
local Chase = sharedModule("Config/Chase")
local Zones = sharedModule("Config/Zones")
local Features = sharedModule("Config/Features")
local D = math.max(Chase.V3.HoldDistance, Chase.V3.HoldSeconds * WALK)
local zoneCap = math.max(1.3 * Zones[ZONE].GuardSpeed, WALK)

section(`S0 Réglages ({SPRINT_NAME})`)
check(Features.ChaseResumeCalm == true, "S0a ChaseResumeCalm allumé (comme en PROD)")
check(Features.ChaseSprintRestore == SPRINT_ON and Features.ChaseSprintRestoreDev == SPRINT_ON, `S0b ChaseSprintRestore et …Dev = {SPRINT_ON}`)
check(Chase.Resume.ZoneCapFactor == 1.3 and Chase.Resume.KeepUpWithThief == true, "S0c Chase.Resume : 1,3 et KeepUpWithThief")
check(near(zoneCap, WALK, 1e-9), `S0d voleur au-dessus de 1,3 × vitesse de zone 2 ({1.3 * Zones[ZONE].GuardSpeed}) : plafond d'aujourd'hui = sa marche`)
check(type(Guard._LawSpeed) == "function" and Guard._ChaseLaw ~= nil and Guard._ChaseResume ~= nil, "S0e GuardService._LawSpeed, Guard/ChaseLaw et Guard/ChaseResume chargés")

local adaData = newProfile()
adaData.Stats.Speed = 1e30 -- au-dessus du panneau : ni rampe ni CloseFactor
local ada = join("Ada", adaData)
advance(1)
local thief = make("Part", { Name = "VoleurBanc", Anchored = true, CanCollide = false, Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(400 + GAP0, 3, 0) }, Workspace)
local hum = { WalkSpeed = WALK }
local guardModel = make("Model", { Name = "VigileBanc" }, Workspace)
local guardRoot = make("Part", { Name = "HumanoidRootPart", Anchored = true, CanCollide = false, Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(400, 3, 0) }, guardModel)
local fake = {
	kind = "Day", zone = ZONE, state = "Chase", chasePhase = "Law", target = ada, store = STORE_A, model = guardModel,
	root = guardRoot, label = "vigile du banc", speed = Zones[ZONE].GuardSpeed, resumeCalm = if SPRINT_RESUME then true else nil,
}

local thiefX, guardX = 400 + GAP0, 400
local peak, firstSpeed, closedAt, gapAt4 = 0, nil, nil, nil
local overDuringResume = 0
local t = 0
for _ = 1, 30 * 6 do
	advance(FRAME)
	t += FRAME
	thiefX += WALK * FRAME
	thief.CFrame = CFrame.new(thiefX, 3, 0)
	thief.AssemblyLinearVelocity = Vector3.new(WALK, 0, 0)
	local speed = Guard._LawSpeed(fake, ada, thief.Position, thief, hum)
	firstSpeed = firstSpeed or speed
	peak = math.max(peak, speed)
	local gapBefore = thiefX - guardX
	if SPRINT_RESUME and gapBefore > D + 1 and speed > math.max(fake.speed, WALK, Zones[ZONE].PanelCarrySpeed) + 1e-3 then
		overDuringResume += 1
	end
	guardX += speed * FRAME
	guardRoot.CFrame = CFrame.new(guardX, 3, 0)
	guardRoot.AssemblyLinearVelocity = Vector3.new(speed, 0, 0)
	local gap = thiefX - guardX
	if closedAt == nil and gap <= D + 3 then
		closedAt = t
	end
	if gapAt4 == nil and t >= 4 then
		gapAt4 = gap
	end
end
print(`    {SPRINT_NAME} : D {D}, 1re vitesse {firstSpeed}, pic {peak}, écart ≤ D + 3 à {closedAt or "jamais"} s, écart à 4 s {gapAt4}`)

if SPRINT_RESUME then
	section("S2 Reprise (resumeCalm) : pas de bond")
	check(overDuringResume == 0, `S2a écart au-delà de D : jamais au-dessus de max(base, marche) ({overDuringResume} pas au-dessus, pic {peak})`)
	check(peak <= WALK + 1e-3, `S2b pic à la marche du voleur au plus (plafond gardé pendant la reprise, pic {peak})`)
elseif SPRINT_ON then
	section("S1 Poursuite neuve, allumé : ruée puis écart tenu")
	check(firstSpeed > WALK + 20, `S1a 1re vitesse au-dessus de la marche + 20 ({firstSpeed} > {WALK + 20})`)
	check(peak > WALK + 20, `S1b pic au-dessus de la marche + 20 ({peak})`)
	check(closedAt ~= nil and closedAt < 4, `S1c écart ramené à D + 3 ({D + 3}) avant 4 s (à {closedAt or "jamais"})`)
	check(gapAt4 ~= nil and gapAt4 >= D - 5, `S1d pas de collage : écart à 4 s {gapAt4} près de D ({D})`)
else
	section("S1 Poursuite neuve, coupé (PROD, comme aujourd'hui) : bridé à la marche")
	check(peak <= WALK + 1e-3, `S1a pic à la marche du voleur au plus ({peak})`)
	check(closedAt == nil and gapAt4 ~= nil and gapAt4 > GAP0 - 1, `S1b écart jamais réduit (à 4 s : {gapAt4})`)
end

summary(`scénario {SPRINT_NAME}`)
