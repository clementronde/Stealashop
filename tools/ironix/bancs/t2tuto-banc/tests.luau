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
local ON = PASS == "on"
local IS_DEV = PASS ~= "prod"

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
check(FEATURES.TutorialDirectRoll == false, "TutorialDirectRoll = false (PROD éteint, C2)")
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

print(`banc t2tuto {PASS} : {checks} vérification(s), {fails} échec(s)`)
