--!nocheck
-- Banc vigiles2212, partie serveur (vrai GuardService, Guard/Sleep et Guard/Life ; harnais de sleepguards). Déroulé fixe :
-- ronde 25 s, vol, poursuite, capture, retour, sommeil, rachat, réveil, nuit. Chaque image note la place, la direction et la
-- vitesse de tous les vigiles et leurs attributs hors GuardLife… : l'empreinte allumée doit être celle coupée (run.sh).
local ON = VIE == "on"
local Sleep, Life = Guard._Sleep, Guard._Life
section("vigiles2212 garde " .. VIE)
check(Life ~= nil and Sleep ~= nil, "S0 Guard/Life chargé par GuardService")

local hash, frames = 5381, 0
local STATES = {} -- états GuardLife vus
local badKind, late = 0, 0
local function mark(text)
	for i = 1, #text do
		hash = (hash * 33 + string.byte(text, i)) % 4294967296
	end
end
local ANIMS = if VIE == "sans" then {} else { "GuardStrollIdle", "GuardHuh", "GuardDoze", "WhistleRun" }
local function everyGuard()
	local active = Workspace:FindFirstChild("ActiveGuards")
	return if active then active:GetChildren() else {}
end
local function frame()
	for _, m in everyGuard() do
		local anims = m:FindFirstChild("Animations") or make("Folder", { Name = "Animations" }, m)
		for _, name in ANIMS do
			if anims:FindFirstChild(name) == nil then
				make("Animation", { Name = name, AnimationId = "rbxassetid://9" }, anims)
			end
		end
	end
	advance(FRAME)
	frames += 1
	for _, m in everyGuard() do
		local root, humanoid = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChildOfClass("Humanoid")
		if root and humanoid then
			local p, l = root.Position, root.CFrame.LookVector
			mark(string.format("%s %.3f %.3f %.3f %.3f %.3f %.3f", m.Name, p.X, p.Y, p.Z, l.X, l.Z, humanoid.WalkSpeed or 0))
			local names = {}
			for name, value in m:GetAttributes() do
				if string.sub(name, 1, 9) ~= "GuardLife" then
					table.insert(names, name .. "=" .. tostring(value))
				end
			end
			table.sort(names)
			mark(table.concat(names, ";"))
		end
		local state = m:GetAttribute("GuardLife")
		if state then
			STATES[state] = (STATES[state] or 0) + 1
			if m:GetAttribute("GuardLifeStore") == nil or m:GetAttribute("GuardLifeAt") == nil then
				late += 1
			end
			if (state == "Walk" or state == "Pause" or state == "Sleep") and m:GetAttribute("GuardPatrol") ~= true then
				badKind += 1
			end
		end
	end
	mark(tostring(#CATCHES))
end
local function run(seconds)
	local t0 = now()
	while now() - t0 < seconds - 1e-6 do
		frame()
	end
end
local function patroller()
	for _, m in everyGuard() do
		if m:GetAttribute("GuardPatrol") == true then
			return m
		end
	end
	return nil
end

run(3)
local g = patroller()
check(g ~= nil, "S1 un vigile de ronde")
-- Pause : la fin annoncée est la vraie (la marche reprend à cet instant).
local ends, resumed, walkedInPause, from = nil, nil, 0, nil
local t0 = now()
while now() - t0 < 25 do -- durée fixe : même déroulé allumé et coupé
	frame()
	local state = g:GetAttribute("GuardLife")
	if state == "Pause" and resumed == nil then
		ends = ends or g:GetAttribute("GuardLifeUntil")
		from = from or g.HumanoidRootPart.Position
		walkedInPause = math.max(walkedInPause, horizontal(g.HumanoidRootPart.Position, from))
	elseif ends and resumed == nil then
		resumed = Workspace:GetServerTimeNow()
	end
end
if ON then
	check(ends ~= nil and resumed ~= nil and math.abs(resumed - ends) < 0.1, "S2 pause annoncée, finie à l'heure annoncée")
	check(walkedInPause < 1, "S3 il est bien arrêté pendant la pause (" .. fmt(walkedInPause) .. " studs)")
else
	check(ends == nil and next(STATES) == nil, "S2 aucun attribut GuardLife en ronde")
end
mark("vol")
local P, chaser = start249(speedFor(30))
check(chaser ~= nil, "S4 vol : un vigile poursuit")
local chaseSeen, wrong = false, 0
t0 = now()
while now() - t0 < 4 do
	frame()
	for _, m in everyGuard() do
		if m:GetAttribute("GuardLife") == "Chase" then
			chaseSeen = true
			if m:GetAttribute("TargetUserId") ~= P.UserId then
				wrong += 1
			end
		end
	end
end
check(chaseSeen == ON and wrong == 0, "S5 état Chase pendant la poursuite" .. (if ON then "" else " : absent"))
stop(P)
run(14)
check(#CATCHES > 0, "S6 le voleur arrêté est attrapé")
run(25)
mark("sommeil")
local sleeper = patroller()
check(sleeper ~= nil, "S7 un vigile de ronde avant le sommeil")
Sleep.Start()
run(1)
local first = sleeper:GetAttribute("GuardLifeUntil")
if ON then
	check(sleeper:GetAttribute("GuardLife") == "Sleep" and math.abs(first - Workspace:GetServerTimeNow() - 59) < 0.2, "S8 endormi, fin annoncée 60 s après l'achat")
end
run(29)
Sleep.Start()
run(1)
if ON then
	check(math.abs(sleeper:GetAttribute("GuardLifeUntil") - Workspace:GetServerTimeNow() - 59) < 0.2, "S9 rachat à 30 s : fin repoussée à 60 s de là")
end
run(58)
if ON then
	check(sleeper:GetAttribute("GuardLife") == "Sleep", "S10 dort encore 59 s après le rachat")
end
run(2)
check(sleeper:GetAttribute("GuardLife") ~= "Sleep", "S11 réveillé à la fin")
run(12)
mark("fin")

-- Unité : priorités de l'état (le harnais n'a pas la surveillance de magasin).
local function fake(state, pauseUntil)
	local model = make("Model", { Name = "Essai" }, Workspace)
	local anims = make("Folder", { Name = "Animations" }, model)
	for _, name in ANIMS do
		make("Animation", { Name = name }, anims)
	end
	return { model = model, state = state, pauseUntil = pauseUntil, kind = "Day", store = STORE_A }
end
local awake = { Blocks = function() return false end }
local asleep = { Blocks = function() return true end, Config = { EndsAtAttribute = "GuardsSleepEndsAt" } }
for _, case in {
	{ "Patrol", 99, { phase = "Notice" }, nil, awake, "Notice" },
	{ "Patrol", 99, { phase = "Trot" }, nil, awake, nil },
	{ "Patrol", 99, { phase = "Idle" }, { phase = "Look" }, awake, nil },
	{ "Patrol", 99, { phase = "Idle" }, { phase = "Idle" }, awake, "Pause" },
	{ "Patrol", 0, nil, nil, nil, "Walk" },
	{ "Patrol", 99, { phase = "Notice" }, nil, asleep, "Sleep" },
	{ "Return", 0, nil, nil, asleep, nil },
	{ "Chase", 0, nil, nil, awake, "Chase" },
	{ "Catch", 0, nil, nil, awake, nil },
} do
	local g2 = fake(case[1], case[2])
	Life.Tick(g2, 10, case[3], case[4], case[5])
	local want = if ON then case[6] else nil
	check(g2.model:GetAttribute("GuardLife") == want, `S12 {case[1]} {case[3] and case[3].phase} {case[4] and case[4].phase} : {want} ({g2.model:GetAttribute("GuardLife")})`)
end
check(badKind == 0 and late == 0, "S13 ronde, pause et sommeil seulement en ronde ; heures et magasin toujours là")
if not ON then
	check(next(STATES) == nil, "S14 aucun état posé de tout le déroulé")
end
local seen = {}
for state, n in STATES do
	table.insert(seen, state .. " " .. n)
end
table.sort(seen)
print("  mesure " .. VIE .. " : " .. frames .. " images, états " .. table.concat(seen, ", "))
print(string.format("EMPREINTE %.0f", hash))
print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))
