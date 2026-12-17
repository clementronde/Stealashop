--!nocheck
-- Banc t2tuto : scénarios (voir run.sh). PASS, VERBOSE et SOURCES sont posés par run.sh.
local checks, fails = 0, 0
local function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	elseif VERBOSE then
		print("ok : " .. what)
	end
end
-- on : jeu DEV, fichier tel quel ; off : TutorialDirectRollDev coupé ; prod : jeu non DEV, fichier tel quel.
local ON = PASS == "on" or PASS == "prodon" -- prodon : jeu non DEV, fichier du dépôt (allumé depuis l'alignement du 17/12 tard)
local IS_DEV = PASS ~= "prod" and PASS ~= "prodon"

-- Config/Features de la copie de la passe (DeepFreeze : identité ; hors jeu, la table du fichier).
local FEATURES = (function()
	local fn = assert(loadstring(SOURCES["shared/Config/Features.luau"], "=Features"))
	local fakeScript = { Parent = { DeepFreeze = "DeepFreeze" } }
	local env = setmetatable({
		script = fakeScript,
		require = function(x)
			assert(x == "DeepFreeze", "Features : require inattendu")
			return function(t) return t end
		end,
	}, { __index = _G })
	setfenv(fn, env)
	return fn()
end)()
check(type(FEATURES) == "table", "Config/Features lu")
check(FEATURES.TutorialDirectRoll == (PASS == "on" or PASS == "prodon"), "TutorialDirectRoll : true dans le dépôt (alignement du 17/12 tard ; avant : false, C2), false dans les passes off et prod")
check(FEATURES.TutorialDirectRollDev == (PASS ~= "off"), "TutorialDirectRollDev : " .. tostring(PASS ~= "off") .. " dans cette passe")

-- Les vraies fonctions de RevealController, extraites telles quelles.
local RC = SOURCES["client/Controllers/RevealController.luau"]
local function extract(name)
	local s = string.find(RC, "\nlocal function " .. name .. "(", 1, true)
	assert(s, "fonction " .. name .. " introuvable dans RevealController")
	local e = string.find(RC, "\nend\n", s, true)
	return string.sub(RC, s + 1, e + 4)
end
local attrLine = string.match(RC, "\n(local TUTORIAL_STEP_ATTRIBUTE = \"TutorialStep\"[^\n]*)\n")
check(attrLine ~= nil, "RevealController : attribut TutorialStep (TutorialService) lu")
local chunk = "local Config, require, isDevGame, Chest, Unbox, UnboxPlan, CinemaV22Scene = ...\n"
	.. (attrLine or "local TUTORIAL_STEP_ATTRIBUTE = nil") .. "\n"
	.. extract("directOn") .. extract("beginChest") .. extract("beginV22")
	.. "return directOn, beginChest, beginV22\n"
local calls = { v5 = 0, v22 = 0 }
local fakeConfig = { WaitForChild = function(_, name) return name end }
local fakeRequire = function(x)
	assert(x == "Features", "require inattendu : " .. tostring(x))
	return FEATURES
end
local Chest = { Enabled = function() calls.v5 += 1 return false end }
local Film = { Enabled = function() calls.v22 += 1 return false end }
local fn = assert(loadstring(chunk, "=RevealController (extrait)"))
local directOn, beginChest, beginV22 = fn(fakeConfig, fakeRequire, function() return IS_DEV end, Chest, {}, {}, Film)

local function player(step)
	return { GetAttribute = function(_, name) if name == "TutorialStep" then return step end return nil end }
end
local TUTO = player(3)

-- 1. directOn : vrai seulement pendant le tuto, interrupteur allumé, hors crochetage.
check(directOn({ Opener = TUTO }, nil) == ON, "tuto (TutorialStep 3) : ouverture directe = " .. tostring(ON))
check(directOn({ Opener = player(0) }, nil) == false, "TutorialStep 0 (tuto fini) : comme avant")
check(directOn({ Opener = player(nil) }, nil) == false, "sans TutorialStep : comme avant")
check(directOn({ Opener = player("3") }, nil) == false, "TutorialStep illisible : comme avant")
check(directOn({ Opener = TUTO, Pick = true }, nil) == false, "scène de crochetage : comme avant")
check(directOn({ Opener = TUTO }, { lucks = {} }) == false, "cinématique qui suit une série de crochetage : comme avant")
check(directOn({ Opener = nil }, nil) == false, "ouvreur inconnu : comme avant")

-- 2. Choix de l'ouverture : v22b et v5 consultés ou non (scène telle que begin la construit).
local function open(opener)
	calls.v5, calls.v22 = 0, 0
	local payload = { Opener = opener, Plan = "P" }
	local scene = { payload = payload, pick = false, handed = nil, opener = true, store = {}, direct = directOn(payload, nil) }
	beginV22(scene, nil, nil)
	beginChest(scene, nil, nil)
	return calls.v22, calls.v5
end
local v22, v5 = open(TUTO)
check(v22 == (if ON then 0 else 1), "tuto : film v22b consulté " .. (if ON then "0" else "1") .. " fois")
check(v5 == (if ON then 0 else 1), "tuto : ouverture v5 consultée " .. (if ON then "0" else "1") .. " fois")
v22, v5 = open(player(0))
check(v22 == 1 and v5 == 1, "hors tuto : film v22b et v5 consultés comme avant (1 et 1)")
v22, v5 = open(player(nil))
check(v22 == 1 and v5 == 1, "sans TutorialStep : film v22b et v5 consultés comme avant (1 et 1)")

-- 3. Branchement dans begin (texte) : lu au début de chaque scène, choix d'aujourd'hui gardé dans le même ordre.
check(string.find(RC, "\t\tdirect = directOn(payload, handed), -- L-941\n", 1, true) ~= nil, "begin : scene.direct lu au début de la scène")
check(string.find(RC, "\tbeginV22(scene, slotFrame or CFrame.new(at), aisleDir) -- L-912 : avant tout le reste ; nil : l'ouverture d'aujourd'hui\n\tif scene.v22 then\n\t\treturn\n\tend\n\tbeginChest(", 1, true) ~= nil,
	"begin : beginV22 puis beginChest, comme avant")

-- 4. RevealController → Reveal/Unbox : Direct passé à Unbox.Begin (vrai seulement en tuto, interrupteur allumé), pas de
-- montée du poids sur le colis (il n'est jamais montré).
check(string.find(RC, "\t\tDirect = scene.direct, -- L-941", 1, true) ~= nil, "beginUnbox : Direct = scene.direct passé à Unbox.Begin")
local crateAt = string.find(RC, "\tif scene.direct then\n\t\tscene.crateOn = false", 1, true)
local crateRule = string.find(RC, "\tscene.crateOn = scene.grow ~= nil and UnboxPlan ~= nil", 1, true)
local unboxCall = string.find(RC, "\t\tbeginUnbox(scene, slotFrame or CFrame.new(at), aisleDir)", 1, true)
check(crateAt and crateRule and unboxCall and crateRule < crateAt and crateAt < unboxCall,
	"begin : en tuto, crateOn coupé après sa règle et avant beginUnbox (Crate nil)")

-- 5. Reveal/Unbox : burstBoard, bloc ctx.Direct de Begin, passage Burst → Roll.
local U = SOURCES["client/Controllers/Reveal/Unbox.luau"]
local function body(text, header)
	local s = string.find(text, "\n" .. header, 1, true)
	assert(s, header .. " introuvable")
	local e = string.find(text, "\nend\n", s, true)
	return string.sub(text, s + 1, e + 4)
end
local bb = body(U, "local function burstBoard(state: State, direct: boolean)\n")
local inner = string.match(bb, "^local function burstBoard%(state: State, direct: boolean%)\n(.*)end\n$")
local asBefore = if inner then (string.gsub(inner, "\telseif climbs and not direct then\n", "\telseif climbs then\n", 1)) else nil
check(asBefore == BURST_AVANT, "burstBoard(state, false) : exactement le bloc de burst() de la base f40d9b7e (burst-avant-l941.txt)")
check(string.find(body(U, "local function burst(state: State)\n"), "\tdropBox(state)\n\tburstBoard(state, false)\n\tif state.v5 then", 1, true) ~= nil,
	"burst : colis retiré puis burstBoard(state, false), à la place de l'ancien bloc")
local codeDirect = 0
for line in string.gmatch(U, "[^\n]+") do
	if string.find(line, "ctx.Direct", 1, true) and not string.match(line, "^%s*%-%-") then
		codeDirect += 1
	end
end
check(codeDirect == 1, "Reveal/Unbox : ctx.Direct lu à un seul endroit (Begin), trouvé " .. codeDirect)
check(string.find(U, "\telseif phase == \"Burst\" then\n\t\tif state.t >= New.BurstHold and state.roll then", 1, true) ~= nil,
	"Unbox.Step : à la fin de l'éclatement (BurstHold), le défilement d'objets (Roll)")

local ds = string.find(U, "\tif ctx.Direct == true and pick == nil and resume == nil then\n", 1, true)
local de = if ds then string.find(U, "\n\tend\n\tposeBox(state, 0)\n\treturn state\nend\n", ds, true) else nil
check(ds ~= nil and de ~= nil, "Unbox.Begin : bloc ctx.Direct juste avant poseBox(state, 0), en fin de Begin")
local block = if ds and de then string.sub(U, ds, de + 5) else "\n"
local ucalls = { drop = 0, climbHit = 0, roll = 0, clear = 0 }
local CLIMBS = true
local fakePlan = {
	climbs = function() return CLIMBS end,
	startOdds = function() return 7 end,
	climbHit = function() ucalls.climbHit += 1 return 9 end,
}
local fakeStyle = { Clear = function() ucalls.clear += 1 end }
local function fakeShow(state, value) state.odds = value end
local function fakeRoll(state, value) ucalls.roll += 1 state.odds = value end
local function fakeDrop(state) if state.box then ucalls.drop += 1 end state.box = nil end
local chunk2 = "local UnboxPlan, LuckTierStyle, showOdds, rollOdds, dropBox, New = ...\n" .. bb
	.. "return burstBoard, function(ctx, state, pick, resume)\n" .. block .. "end\n"
local burstBoard, direct = assert(loadstring(chunk2, "=Unbox (extrait)"))(fakePlan, fakeStyle, fakeShow, fakeRoll, fakeDrop, { BurstHold = 0.5 })
local function fresh(luck)
	return {
		phase = "Intro", t = 0, events = {}, box = { Name = "BOX" }, index = 0, ctx = { Plan = {} },
		oddsLabel = { Visible = true }, rarityLabel = { Visible = true }, upgradeLabel = { Visible = true },
		luckShown = luck, tierStyle = if luck then {} else nil, counter = true, counterHidden = false,
		oddsScale = { Scale = 1.3 }, tickPop = 0.1, oddsPop = 1.2, oddsT = 0.2, odds = 3,
	}
end
for _, c in { { "Direct nil", nil, nil, nil }, { "Direct false", false, nil, nil }, { "Direct avec Pick", true, { Luck = 2 }, nil }, { "Direct avec Resume", true, nil, {} } } do
	local st = fresh(true)
	ucalls.drop = 0
	direct({ Direct = c[2] }, st, c[3], c[4])
	check(st.phase == "Intro" and st.t == 0 and #st.events == 0 and st.box ~= nil and st.luckShown == true
		and st.rarityLabel.Visible and st.oddsLabel.Visible and ucalls.drop == 0, c[1] .. " : Begin inchangé (Intro, colis posé, compteur montré)")
end
local st = fresh(true)
ucalls.drop, ucalls.clear, ucalls.climbHit = 0, 0, 0
direct({ Direct = true }, st, nil, nil)
check(st.phase == "Burst" and st.t == 0.5 and #st.events == 1 and st.events[1] == "Burst",
	"Direct : la scène part de la fin de l'éclatement (phase Burst, t = BurstHold 0.5, évènement Burst)")
check(st.box == nil and ucalls.drop == 1, "Direct : la copie du colis est retirée dans Begin (jamais montrée)")
check(st.rarityLabel.Visible == false and st.upgradeLabel.Visible == false and st.luckShown == false and st.tierStyle == nil
	and ucalls.clear == 1 and st.counterHidden == true and st.oddsLabel.Visible == false and st.odds == 7 and ucalls.climbHit == 0,
	"Direct : BB_UnboxOdds passe à la cote comme à l'éclatement (étiquettes du colis cachées, chance retirée, cote de départ 7)")
CLIMBS = true
st = fresh(false)
ucalls.roll = 0
direct({ Direct = true }, st, nil, nil)
check(ucalls.roll == 0 and st.oddsT == -1, "Direct sans chance montrée : le coup qui casse ne fait pas monter la cote (aucun coup)")
st = fresh(false)
ucalls.roll, ucalls.climbHit = 0, 0
burstBoard(st, false)
check(ucalls.roll == 1 and ucalls.climbHit == 1 and st.odds == 9, "burstBoard hors tuto : le coup qui casse fait monter la cote, comme avant")

print(`banc t2tuto {PASS} : {checks} vérification(s), {fails} échec(s)`)
