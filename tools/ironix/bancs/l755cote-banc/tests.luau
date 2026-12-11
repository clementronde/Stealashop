-- Banc l755 (11/12, L-755 point 1) : compteur « 1 IN N » du défilement d'objets derrière Features.UnboxOddsCountUp /
-- UnboxOddsCountUpDev. SOURCES[chemin] = texte (sans \r), VERBOSE : posés par run.sh. En-tête repris du banc l725.

local checks, fails = 0, 0

local function check(cond: any, label: string)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label)
	end
end

local function src(name: string): string
	local s = SOURCES[name]
	assert(type(s) == "string", "source absente : " .. name)
	return s
end

local function has(name: string, needle: string): boolean
	return string.find(src(name), needle, 1, true) ~= nil
end

local function body(name: string, header: string): string
	local s = src(name)
	local a = string.find(s, header, 1, true)
	assert(a ~= nil, header .. " absent de " .. name)
	local b = string.find(s, "\nend\n", a, true)
	assert(b ~= nil, "fin de " .. header .. " introuvable dans " .. name)
	return string.sub(s, a :: number, (b :: number) + 4)
end

-- Faux types de Roblox pour charger les Config (repris du banc l725).
local VM = {}
local function v(x: number, y: number, z: number): any
	return setmetatable({ X = x, Y = y, Z = z }, VM)
end
VM.__index = function(a, k)
	if k == "Magnitude" then
		return math.sqrt(a.X * a.X + a.Y * a.Y + a.Z * a.Z)
	end
	return nil
end
VM.__add = function(a, b)
	return v(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
VM.__sub = function(a, b)
	return v(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
VM.__unm = function(a)
	return v(-a.X, -a.Y, -a.Z)
end
VM.__mul = function(a, b)
	if type(a) == "number" then
		return v(a * b.X, a * b.Y, a * b.Z)
	elseif type(b) == "number" then
		return v(a.X * b, a.Y * b, a.Z * b)
	end
	return v(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
Vector3 = { new = v, zero = v(0, 0, 0) }
local CM = {}
local function cf(p: any): any
	return setmetatable({ Position = p }, CM)
end
CM.__add = function(a, b)
	return cf(a.Position + b)
end
CFrame = { new = cf }
local function color(...: any): any
	return { ... }
end
Color3 = { fromHex = color, new = color, fromRGB = color }

------------------------------------------------------------------------------
-- Vrais modules de Config (faux script.Parent)
------------------------------------------------------------------------------

local DEEP = (assert(loadstring(src("shared/Config/DeepFreeze.luau"), "DeepFreeze")) :: any)()
local loaded: { [string]: any } = { DeepFreeze = DEEP }

local function config(name: string): any
	local chunk = assert(loadstring("local script, require = ...\n" .. src("shared/Config/" .. name .. ".luau"), name)) :: any
	local parent = {}
	setmetatable(parent, {
		__index = function(_, key)
			if key == "FindFirstChild" then
				return function(): any
					return nil
				end
			end
			return key
		end,
	})
	return chunk({ Parent = parent }, function(x: any): any
		if loaded[x] == nil then
			loaded[x] = config(x)
		end
		return loaded[x]
	end)
end

local function get(name: string): any
	if loaded[name] == nil then
		loaded[name] = config(name)
	end
	return loaded[name]
end

local Rarities = get("Rarities")
local Features = get("Features")
local Live = get("LiveFeatures")
local RevealCfg = get("Reveal")
local UnboxCfg = get("Unbox")
-- Formulas.UnboxOdds seule (le reste de Formulas charge toute l'économie), comme le banc roll.
local Formulas = (assert(loadstring("local Formulas = {}\n" .. body("shared/Config/Formulas.luau", "function Formulas.UnboxOdds(")
	.. "return Formulas\n", "Formulas.UnboxOdds")) :: any)()

local U = "client/Controllers/Reveal/Unbox.luau"
local PLAN = "shared/UnboxPlan.luau"

local function override(base: any, key: string, value: any): any
	return setmetatable({}, { __index = function(_, k)
		if k == key then
			return value
		end
		return base[k]
	end })
end

local function loadPlan(features: any, isDev: boolean): any
	local mods = { Unbox = UnboxCfg, Rarities = Rarities, Reveal = RevealCfg, Formulas = Formulas, Features = features, ProductIds = { IsDev = isDev } }
	local Config = { WaitForChild = function(_, n: string): string
		return n
	end }
	local parent = { WaitForChild = function(): any
		return Config
	end, FindFirstChild = function(): any
		return nil
	end }
	local chunk = assert(loadstring("local script, require = ...\n" .. src(PLAN), "UnboxPlan")) :: any
	return chunk({ Parent = parent }, function(x: any): any
		local m = mods[x]
		if m == nil then
			error("module absent : " .. tostring(x))
		end
		return m
	end)
end

------------------------------------------------------------------------------
-- 1. Interrupteur et réglages
------------------------------------------------------------------------------

check(Features.UnboxOddsCountUp == false and Features.UnboxOddsCountUpDev == true, "F1 UnboxOddsCountUp : PROD coupé, DEV allumé")
check(Live.Hot.UnboxOddsCountUp == true and Live.Hot.UnboxOddsCountUpDev == true, "F2 LiveFeatures.Hot : lu à chaque ouverture")
check(type(UnboxCfg.RollOdds.CountUp) == "table" and UnboxCfg.RollOdds.CountUp.Ease == 2, "F3 Config/Unbox.RollOdds.CountUp.Ease = 2 (V0)")
check(has("shared/Config/Unbox.luau", "V0 proposé (Cantin, 11/12)"), "F4 V0 commentée dans Config/Unbox")

local Off = loadPlan(Features, false) -- jeu PROD
local On = loadPlan(Features, true) -- jeu DEV
local ProdOn = loadPlan(override(Features, "UnboxOddsCountUp", true), false) -- PROD, rallumé à chaud
local DevOff = loadPlan(override(Features, "UnboxOddsCountUpDev", false), true)
check(Off.oddsCountUp() == false and On.oddsCountUp() == true and ProdOn.oddsCountUp() == true and DevOff.oddsCountUp() == false,
	"P1 oddsCountUp : PROD coupé, DEV allumé, rallumable partout")

------------------------------------------------------------------------------
-- 2. Échelle du compteur : les nombres que la carte écrit, tous écrits différemment
------------------------------------------------------------------------------

local ladderOk, textsOk, stepsOk = true, true, true
local seenText: { [string]: boolean } = {}
local value = 2 -- 1 IN 1 n'existe pas (11/12)
local count = 0
while value <= 2e13 do
	count += 1
	ladderOk = ladderOk and On.oddsShown(value) == value and On.countFloor(value) == value
	local text = On.countText(value)
	textsOk = textsOk and not seenText[text] and text == On.oddsText(value)
	seenText[text] = true
	local nextValue = On.countNext(value)
	stepsOk = stepsOk and nextValue > value and On.countPrev(nextValue) == value
	value = nextValue
end
check(ladderOk, `E1 échelle ({count} crans jusqu'à 2e13) : chaque cran est un nombre que la carte écrit tel quel`)
check(textsOk, "E2 deux crans ne s'écrivent jamais pareil ; même texte que UnboxPlan.oddsText")
check(stepsOk and On.countPrev(1) == 2 and On.countPrev(2) == 2 and On.countNext(1) == 3 and On.countNext(99) == 100 and On.countNext(990) == 1000 and On.countPrev(1000) == 990,
	"E3 cran suivant et cran d'avant (99 → 100, 990 → 1 000, 1 000 → 990, rien sous 2 : « 1 IN 1 » n'existe pas)")
check(On.countText(1100) == "1 IN 1.1K" and On.countText(60000) == "1 IN 60K" and On.countText(1500000) == "1 IN 1.5M",
	"E4 format du jeu pour les grandes valeurs (1.1K, 60K, 1.5M)")
local floorOk = true
for _, x in { 2, 2.6, 37.9, 99.99, 100, 104, 999.9, 1049, 1e6 + 3, 123456789 } do
	local f = On.countFloor(x)
	floorOk = floorOk and f <= x and On.countNext(f) > x and On.oddsShown(f) == f
end
check(floorOk and On.countFloor(0.5) == 2 and On.countFloor(1) == 2 and On.oddsText(1) == "1 IN 2" and On.oddsText(0.3) == "1 IN 2" and On.countText(1) == "1 IN 2", "E5 arrondi vers le bas sur l'échelle (au moins 2, plancher 1 IN 2)")

------------------------------------------------------------------------------
-- 3. Compteur simulé image par image sur de vrais plans de défilement
------------------------------------------------------------------------------

-- Nombre de crans de l'échelle entre 1 et `target` compris.
local function crans(target: number): number
	local n, x = 1, 2
	while x < target do
		x = On.countNext(x)
		n += 1
	end
	return n
end

local seedState = 12345
local function rand(): number
	seedState = (seedState * 1103515245 + 12345) % 2147483648
	return seedState / 2147483648
end

local scenarios = 0
local endOk, monoOk, distinctOk, anchorOk, finalTextOk, itemTextOk, aboveOk = true, true, true, true, true, true, true
local smallOk = true
local minTwoOk = true
local firstBad: string? = nil
for case = 1, 400 do
	local feint = case % 3 == 0
	local after = 2 + (case % 2)
	local window = 0.3 + rand() * 6
	local roll = On.roll(window, feint, after)
	local times = roll.Times
	local n = #times
	local won = math.exp(math.log(2) + rand() * (math.log(1e12) - math.log(2)))
	if case % 10 == 1 then
		won = 2 + math.floor(rand() * 6) -- colis très courants : peu de crans
	end
	local start = math.max(1, won * rand() ^ 3) -- peut être < 2 : le plancher le relève
	local anchors = On.countAnchors(times, start, won)
	local target = On.oddsShown(won)
	scenarios += 1
	endOk = endOk and #anchors == n and anchors[n] == target
	finalTextOk = finalTextOk and On.countText(anchors[n]) == On.oddsText(won)
	local enough = crans(target) >= n
	for i = 2, n do
		if anchors[i] < anchors[i - 1] then
			monoOk = false
		end
		if enough and anchors[i] <= anchors[i - 1] then
			distinctOk = false
			firstBad = firstBad or `cas {case} : objets {i - 1} et {i} à {anchors[i]} (cible {target}, {n} objets)`
		end
		aboveOk = aboveOk and anchors[i - 1] <= target
		minTwoOk = minTwoOk and anchors[i - 1] >= 2 and anchors[i] >= 2
	end
	if not enough then
		smallOk = smallOk and anchors[n] == target and (n < 2 or anchors[n - 1] < target or target == 2)
	end
	-- Image par image (60 i/s, avec à-coups), comme stepRoll : texte écrit seulement quand le nombre monte.
	local t, shown, lastText = 0, 0, nil
	local item = 0
	local maxDuring: { number } = {}
	local atAppear: { number } = {}
	while t <= roll.Window + 0.5 do
		while item < n and t >= times[item + 1] - 1e-9 do
			item += 1
		end
		if item >= 1 then
			local v = On.countAt(times, anchors, t)
			if v < shown then
				monoOk = false
				firstBad = firstBad or `cas {case} : baisse à t = {t} ({shown} → {v})`
			end
			minTwoOk = minTwoOk and v >= 2 and On.countText(v) ~= "1 IN 1"
			shown = math.max(shown, v)
			lastText = On.countText(shown)
			if atAppear[item] == nil then
				atAppear[item] = v
			end
			maxDuring[item] = math.max(maxDuring[item] or 0, v)
		end
		t += (1 / 60) * (if rand() < 0.1 then 3 else 1)
	end
	for i = 1, n do
		local exact = On.countAt(times, anchors, times[i])
		anchorOk = anchorOk and exact == anchors[i]
		if i < n then
			local justBefore = On.countAt(times, anchors, times[i + 1] - 1e-6)
			anchorOk = anchorOk and justBefore >= anchors[i] and (justBefore < anchors[i + 1] or anchors[i + 1] == anchors[i])
		end
	end
	if enough then
		for i = 2, n do
			if atAppear[i] and maxDuring[i - 1] and atAppear[i] <= maxDuring[i - 1] then
				distinctOk = false
				firstBad = firstBad or `cas {case} : l'objet {i} apparaît sur la cote de l'objet {i - 1}`
			end
		end
	end
	itemTextOk = itemTextOk and lastText == On.oddsText(won)
end
check(minTwoOk, "C0 plancher : aucune cote du compteur (ancres, image par image, texte) sous 2, jamais « 1 IN 1 »")
check(endOk, `C1 la dernière cote = celle de la carte (oddsShown de la cote gagnée), {scenarios} défilements`)
check(finalTextOk and itemTextOk, "C2 le compteur finit exactement sur le texte de la carte (« 1 IN N » de l'objet gagné)")
check(monoOk, "C3 jamais une baisse, d'une image à l'autre ni d'un objet au suivant" .. (if firstBad and not monoOk then " : " .. firstBad else ""))
check(distinctOk, "C4 deux objets à la suite ne montrent jamais la même cote (quand l'échelle a assez de crans)"
	.. (if firstBad and not distinctOk then " : " .. firstBad else ""))
check(anchorOk, "C5 à l'apparition de chaque objet, sa cote ; juste avant le suivant, encore sous la sienne")
check(aboveOk, "C6 jamais au-dessus de la cote gagnée (même la feinte)")
check(smallOk, "C7 colis très courant (peu de crans) : aucune baisse, l'objet gagné sur un cran à lui")

-- Continu : sur un grand écart, le nombre change à presque chaque image ; la montée ralentit à la fin.
do
	local roll = On.roll(4, false, 2)
	local times = roll.Times
	local anchors = On.countAnchors(times, 3, 4.5e6)
	local changes, frames = 0, 0
	local prev = -1
	local t = times[1]
	while t < times[#times] do
		local v = On.countAt(times, anchors, t)
		if v ~= prev then
			changes += 1
		end
		prev = v
		frames += 1
		t += 1 / 60
	end
	check(changes >= frames * 0.5, `C8 continu : le nombre change à {changes} images sur {frames} (3 → 4,5M)`)
	local first, last = times[1], times[#times]
	local mid = (first + last) / 2
	local l0 = math.log(On.countAt(times, anchors, first))
	local l1 = math.log(On.countAt(times, anchors, mid))
	local l2 = math.log(On.countAt(times, anchors, last))
	check(l1 - l0 > l2 - l1, "C9 la montée ralentit à la fin (plus de chiffres gagnés dans la 1re moitié du temps)")
	local mono = true
	for i = 2, #anchors do
		mono = mono and anchors[i] > anchors[i - 1]
	end
	check(mono and anchors[#anchors] == On.oddsShown(4.5e6) and On.countText(anchors[#anchors]) == "1 IN 4.5M",
		"C10 strictement croissant de l'objet le plus courant à « 1 IN 4.5M »")
end

-- Le cas vu par Clément : plusieurs objets « 1 IN 3 » de suite.
do
	local roll = On.roll(3, false, 2)
	local anchors = On.countAnchors(roll.Times, 3, 40)
	local ok = true
	for i = 2, #anchors do
		ok = ok and anchors[i] > anchors[i - 1]
	end
	check(ok and anchors[1] >= 1 and anchors[#anchors] == 40, `C11 de « 1 IN 3 » à « 1 IN 40 » : {#anchors} cotes toutes différentes`)
end

------------------------------------------------------------------------------
-- 4. Reveal/Unbox : branchement
------------------------------------------------------------------------------

local setup = body(U, "local function setupRoll(")
check(string.find(setup, "if UnboxPlan.oddsCountUp() then", 1, true) ~= nil
	and string.find(setup, "state.rollCount = UnboxPlan.countAnchors(roll.Times, start, won)", 1, true) ~= nil
	and string.find(setup, "roll.Kinds[index] ~= \"Feint\"", 1, true) ~= nil,
	"U1 setupRoll : compteur sous l'interrupteur, de l'objet le plus courant (sans la feinte) à la cote de la carte")
local showOdds = body(U, "local function showRollOdds(")
check(string.find(showOdds, "if value == nil or state.rollCount ~= nil then", 1, true) ~= nil
	and string.find(showOdds, "text.Text = UnboxPlan.oddsText(value)", 1, true) ~= nil,
	"U2 showRollOdds : la cote de chaque objet seulement sans compteur (coupé : comme avant)")
local stepR = body(U, "local function stepRoll(")
check(string.find(stepR, "local value = UnboxPlan.countAt(roll.Times, anchors, state.t)", 1, true) ~= nil
	and string.find(stepR, "if value > state.rollCountShown then", 1, true) ~= nil
	and string.find(stepR, "text.Text = UnboxPlan.countText(value)", 1, true) ~= nil,
	"U3 stepRoll : compteur à chaque image, texte seulement quand il monte")
local a = string.find(stepR, "showRollItem(state, state.rollIndex + 1)", 1, true)
local b = string.find(stepR, "local anchors = state.rollCount", 1, true)
check(a ~= nil and b ~= nil and b > a, "U4 stepRoll : le compteur après la pose des objets de l'image")
check(has(U, "\t\trollCount = nil,\n\t\trollCountShown = 0,"), "U5 état initial : sans compteur")
check(string.find(body(U, "local function showRollItem("), "local model = state.rollModels[index]", 1, true) ~= nil,
	"U6 les objets gardent leur image (copies du défilement inchangées)")

print(`banc l755 : {checks} vérification(s), {fails} échec(s)`)
