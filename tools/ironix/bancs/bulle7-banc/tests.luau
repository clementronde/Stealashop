--!nocheck
-- Banc bulle7 (voir run.sh). Sources fournies par run.sh : SOURCES[chemin relatif à src] = texte.
local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC " .. label)
	elseif VERBOSE then
		print("ok " .. label)
	end
end
local function near(a, b)
	return type(a) == "number" and math.abs(a - b) < 1e-9
end

---------------------------------------------------------------- faux arbre de modules
local Node = {}
local function node(name, parent, value)
	local n = setmetatable({ Name = name, kids = {}, value = value, _parent = parent }, Node)
	if parent then
		rawget(parent, "kids")[name] = n
	end
	return n
end
Node.__index = function(t, k)
	if k == "Parent" then
		return rawget(t, "_parent")
	elseif k == "WaitForChild" or k == "FindFirstChild" then
		return function(self, name)
			return rawget(self, "kids")[name]
		end
	elseif k == "IsA" then
		return function(_, class)
			return class == "ModuleScript"
		end
	end
	return rawget(t, "kids")[k]
end
local FAKES = {}
local cache = {}
local fakeRequire
local function loadNode(n)
	if cache[n] ~= nil then
		return cache[n]
	end
	local value = rawget(n, "value")
	if type(value) ~= "string" then
		cache[n] = value
		return value
	end
	local fn = assert(loadstring(value, rawget(n, "Name")))
	setfenv(fn, setmetatable({ script = n, require = fakeRequire }, { __index = function(_, k)
		return FAKES[k] or _G[k]
	end }))
	local result = fn()
	cache[n] = result
	return result
end
fakeRequire = function(n)
	assert(type(n) == "table" and getmetatable(n) == Node, "require d'autre chose qu'un module du faux arbre")
	return loadNode(n)
end
local any = setmetatable({}, { __index = function(_, k) return k end })
local function ctor()
	return setmetatable({}, { __index = function() return function(...) return { ... } end end })
end
FAKES.Color3 = ctor()
FAKES.Enum = setmetatable({}, { __index = function() return any end })
for _, name in { "UDim2", "UDim", "Vector2", "ColorSequence", "ColorSequenceKeypoint", "NumberSequence", "NumberSequenceKeypoint", "NumberRange", "Vector3", "CFrame", "BrickColor", "Instance", "TweenInfo", "Rect", "Font", "Random" } do
	FAKES[name] = ctor()
end
FAKES.game = setmetatable({ GameId = 0, PlaceId = 0 }, { __index = function() return function() return setmetatable({}, { __index = function() return function() return nil end end }) end end })

-- Config/* réels, Features avec les quatre interrupteurs posés, ProductIds remplacé (IsDev, Pick sans changement).
local function configs(isDev, flags)
	table.clear(cache)
	local shared = node("Shared", nil, nil)
	local config = node("Config", shared, nil)
	for path, source in SOURCES do
		local name = string.match(path, "^shared/Config/([%w_]+)%.luau$")
		if name and name ~= "ProductIds" then
			if name == "Features" then
				for key, value in flags do
					local replaced, count = string.gsub(source, "\n\t" .. key .. " = %a+,", "\n\t" .. key .. " = " .. tostring(value) .. ",")
					assert(count == 1, "interrupteur introuvable : " .. key)
					source = replaced
				end
			end
			node(name, config, source)
		end
	end
	node("ProductIds", config, { IsDev = isDev, Pick = function(_, id) return id end, PurchasesDisabled = false })
	local function load(name)
		return loadNode(rawget(config, "kids")[name])
	end
	return load
end

local function paidOf(Bubbles)
	local out = {}
	for _, p in Bubbles.PaidChances do
		out[p.Multiplier] = p
	end
	return out
end

-- Un jeu : on = la bulle ×7 payante et l'appui ×2 allumés ; sinon, comme avant (littéraux).
local function game(label, isDev, flags, on)
	print("  " .. label)
	local load = configs(isDev, flags)
	local Bubbles, Monetization, PvP = load("Bubbles"), load("Monetization"), load("PvP")
	local byMult = paidOf(Bubbles)
	local total, listed = 0, ""
	for _, p in Bubbles.PaidChances do
		total += p.Percent
		listed ..= tostring(p.Multiplier) .. " "
	end
	check(near(total, 100), label .. " : total des chances du tirage payant = 100 (" .. total .. ")")
	check(near(byMult[2].Percent, 54.7) and byMult[2].ProductKey == nil, label .. " : ×2 gratuite 54,7 %")
	check(near(byMult[3].Percent, 22) and byMult[3].ProductKey == nil, label .. " : ×3 gratuite 22 %")
	check(near(byMult[4].Percent, 11) and byMult[4].ProductKey == nil, label .. " : ×4 gratuite 11 %")
	check(near(byMult[5].Percent, 6) and byMult[5].ProductKey == nil, label .. " : ×5 gratuite 6 %")
	check(byMult[10].ProductKey == "Bubble10" and near(byMult[10].Percent, 2), label .. " : ×10 payante 2 %")
	check(byMult[100].ProductKey == "Bubble100" and near(byMult[100].Percent, 0.1), label .. " : ×100 payante 0,1 %")
	check(byMult[7] ~= nil and near(byMult[7].Percent, 3.5), label .. " : ×7 dans le tirage à 3,5 %")
	check(#Bubbles.Chances == 7 and near(Bubbles.Chances[5].Percent, 3.5) and Bubbles.Chances[5].Multiplier == 7, label .. " : Chances (coupé) inchangé, ×7 à 3,5 %")
	local offers = Monetization.BubblesPaid.ByKey
	if on then
		check(byMult[7].ProductKey == "Bubble7", label .. " : ×7 payante (ProductKey Bubble7)")
		check(Bubbles.PaidFrom == 7, label .. " : PaidFrom 7")
		check(#Bubbles.Paid == 5 and Bubbles.Paid[1].Multiplier == 7, label .. " : cinq bulles payantes, ×7 en tête")
		check(#Bubbles.PaidChances == 9 and listed == "2 3 4 5 7 10 20 50 100 ", label .. " : tirage 2 3 4 5 7 10 20 50 100 (" .. listed .. ")")
		check(offers.Bubble7 ~= nil and offers.Bubble7.Price == 2, label .. " : produit Bubble7 à 2 R$")
		check(offers.Bubble7 ~= nil and offers.Bubble7.Id == 3747317560, label .. " : Bubble7 Id PROD 3747317560 (produit créé le 17/12 tard ; avant : Id 0, .avant-alignement)")
		check(#Monetization.BubblesPaid.Offers == 5, label .. " : cinq offres")
		check(PvP.StealGrabTime == 2.0, label .. " : appui du vol entre joueurs 2 s")
	else
		check(byMult[7].ProductKey == nil, label .. " : ×7 gratuite")
		check(Bubbles.PaidFrom == 10, label .. " : PaidFrom 10")
		check(#Bubbles.Paid == 4 and Bubbles.Paid[1].Multiplier == 10, label .. " : quatre bulles payantes, de ×10")
		check(#Bubbles.PaidChances == 9 and listed == "2 3 4 5 7 10 20 50 100 ", label .. " : tirage 2 3 4 5 7 10 20 50 100 (" .. listed .. ")")
		check(offers.Bubble7 == nil, label .. " : pas de produit Bubble7")
		check(#Monetization.BubblesPaid.Offers == 4, label .. " : quatre offres")
		check(offers.Bubble10.Price == 3 and offers.Bubble20.Price == 5 and offers.Bubble50.Price == 9 and offers.Bubble100.Price == 19, label .. " : prix 3, 5, 9, 19")
		check(PvP.StealGrabTime == 1.0, label .. " : appui du vol entre joueurs 1 s")
	end
end

local ALL_OFF = { BubblesPaid = true, BubblesPaidDev = true, BubbleSevenPaid = false, BubbleSevenPaidDev = false, StealHoldLonger = false, StealHoldLongerDev = false }
local ALL_ON = { BubblesPaid = true, BubblesPaidDev = true, BubbleSevenPaid = true, BubbleSevenPaidDev = true, StealHoldLonger = true, StealHoldLongerDev = true }
local DEV_ONLY = { BubblesPaid = true, BubblesPaidDev = true, BubbleSevenPaid = false, BubbleSevenPaidDev = true, StealHoldLonger = false, StealHoldLongerDev = true }

print("  1. valeurs du fichier (littéraux)")
local F = SOURCES["shared/Config/Features.luau"]
for _, line in { "BubbleSevenPaid = true,", "BubbleSevenPaidDev = true,", "StealHoldLonger = false,", "StealHoldLongerDev = false," } do -- alignement du 17/12 tard : PROD allumée (avant : false, .avant-alignement)
	check(string.find(F, "\n\t" .. line, 1, true) ~= nil, "Features : " .. line)
end
check(string.find(SOURCES["shared/Config/ProductIds.luau"], "\n\tBubble7 = 3746305060,", 1, true) ~= nil, "ProductIds (DEV) : Bubble7 = 3746305060 (créé le 15/12)")

print("  2. quatre jeux")
game("PROD, interrupteurs coupés (comme avant)", false, ALL_OFF, false)
game("PROD, interrupteurs allumés", false, ALL_ON, true)
game("PROD, seulement les …Dev allumés (rien ne change)", false, DEV_ONLY, false)
game("DEV, seulement les …Dev allumés", true, DEV_ONLY, true)
game("DEV, interrupteurs coupés", true, ALL_OFF, false)

print("  3. l'appui est celui du serveur et des deux clients")
check(string.find(SOURCES["server/Services/PvPService.luau"], "elapsed + GRAB_TIME_TOLERANCE >= PvP.StealGrabTime", 1, true) ~= nil, "PvPService contrôle l'appui avec PvP.StealGrabTime")
check(string.find(SOURCES["client/Controllers/PvPController.luau"], "prompt.HoldDuration = PvP.StealGrabTime", 1, true) ~= nil, "PvPController : HoldDuration = PvP.StealGrabTime")
check(string.find(SOURCES["client/Controllers/UnboxController.luau"], "prompt.HoldDuration = PvP.StealGrabTime", 1, true) ~= nil, "UnboxController : HoldDuration = PvP.StealGrabTime")

print(`banc bulle7 : {checks} vérification(s), {fails} échec(s)`)
