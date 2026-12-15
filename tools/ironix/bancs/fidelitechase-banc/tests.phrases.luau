--!nocheck
-- Phrases du vigile (audit copie conforme 15/12). Liste du prototype en littéraux (tools/clement/feel2_proto.luau:47),
-- tirage au hasard à chaque phrase, répétitions possibles (:843). Coupé : la liste d'avant, jamais deux fois d'affilée.
local LABEL = if PROTO_ON then "scénario phrases-on" else "scénario phrases-off"
local PROTO = { "STOP RIGHT THERE!", "COME HERE!", "STOP NOW!", "FREEZE!", "THIEF!", "GIVE IT BACK!" }
local BEFORE = { "STOP RIGHT THERE!", "THIEF!", "COME BACK HERE!", "FREEZE!", "GIVE IT BACK!", "STOP NOW!" }
buildFeelAssets()
local alice = newPlayer("Alice")
spawnCharacter(alice, Vector3.new(zoneMiddle(1), 3, 0))
copyScreen(alice, STARTER_CHASE)
buildScreens(alice, true, true, true)
startClient(alice)
local Controller = clientModule("ChaseFeelController")
local guard = buildGuard(alice, zoneMiddle(1) + 20)
advance(2.5)
local said = {}
local seen = 0
ON_FRAME = function()
	local n = Controller.GetState().Shouts
	if n > seen then
		seen = n
		local bb = bubbleOf(alice)
		local label = bb and bb.Bubble:FindFirstChild("ShoutLabel")
		table.insert(said, if label then label.Text else "?")
	end
end
serverFire("ChaseState", alice, true, guard)
advance(2.4 * 60)
ON_FRAME = nil
serverFire("ChaseState", alice, false)
advance(0.5)

local list = if PROTO_ON then PROTO else BEFORE
local inList, count, repeats = true, {}, 0
for i, text in said do
	count[text] = (count[text] or 0) + 1
	if not table.find(list, text) then
		inList = false
		print("phrase hors liste : " .. tostring(text))
	end
	if i > 1 and said[i - 1] == text then
		repeats += 1
	end
end
check(#said >= 50, `P1 au moins 50 phrases dites ({#said})`)
check(inList, "P2 chaque phrase vient de la liste attendue")
local distinct = 0
for _ in count do
	distinct += 1
end
check(distinct == 6, `P3 les 6 phrases sont dites ({distinct})`)
if PROTO_ON then
	check((count["COME HERE!"] or 0) > 0, `P4 « COME HERE! » dite ({count["COME HERE!"]})`)
	check(count["COME BACK HERE!"] == nil, "P5 jamais « COME BACK HERE! »")
	check(repeats > 0, `P6 répétitions possibles, comme le prototype (math.random) : {repeats} fois la même d'affilée`)
else
	check((count["COME BACK HERE!"] or 0) > 0, `P4 coupé : « COME BACK HERE! » dite, comme avant ({count["COME BACK HERE!"]})`)
	check(count["COME HERE!"] == nil, "P5 coupé : jamais « COME HERE! »")
	check(repeats == 0, `P6 coupé : jamais deux fois la même d'affilée, comme avant ({repeats})`)
end
check(not logHas("[ChaseFeel]", nil, "client"), "P7 aucune ligne ni erreur")
summary(LABEL)
