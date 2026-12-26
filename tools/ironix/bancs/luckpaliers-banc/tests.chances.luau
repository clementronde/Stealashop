--!nocheck
---------------------------------------------------------------- luckpaliers, partie chances (L-1035)
-- Vrais Config, OpenLuck, LuckP3, ChanceDetails, SecuredTier, et le VRAI tirage du serveur (fonctions extraites de StoreHeistService,
-- MonetizationService et WheelService) sur un joueur qui a les attributs Pass<Clé>. Attentes : attentes.luau (calcul à part) et
-- littéraux. PASSE : dev, prod (le fichier tel quel dans chaque jeu), coupe (interrupteur coupé partout, jeu DEV), sansgarde (coupé, et
-- PaidEffectKept coupé). Hasard régulier : N valeurs également espacées, donc des fréquences exactes à 1 / N près.
local DEV_GAME, PROD_GAME = 10774974820, 10774998269
local ON = PASSE == "dev"
local N = 2000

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
local function near(a, b, tol)
	return type(a) == "number" and type(b) == "number" and math.abs(a - b) <= (tol or 1e-7)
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
		return function(self, name) return rawget(self, "kids")[name] end
	elseif k == "IsA" then
		return function(_, class) return class == "ModuleScript" end
	end
	return rawget(t, "kids")[k]
end
local FAKES, cache = {}, {}
local fakeRequire
local function loadNode(n)
	if cache[n] ~= nil then
		return cache[n]
	end
	local fn = assert(loadstring(rawget(n, "value"), rawget(n, "Name")))
	setfenv(fn, setmetatable({ script = n, require = fakeRequire }, { __index = function(_, k)
		return if FAKES[k] ~= nil then FAKES[k] else _G[k]
	end }))
	cache[n] = fn()
	return cache[n]
end
fakeRequire = function(n)
	assert(type(n) == "table" and getmetatable(n) == Node, "require d'autre chose qu'un module du faux arbre")
	return loadNode(n)
end
local any = setmetatable({}, { __index = function(_, k) return k end })
local function ctor()
	return setmetatable({}, { __index = function() return function(...) return { ... } end end })
end
for _, name in { "Color3", "UDim2", "UDim", "Vector2", "ColorSequence", "ColorSequenceKeypoint", "NumberSequence", "NumberSequenceKeypoint", "NumberRange", "Vector3", "CFrame", "BrickColor", "Instance", "TweenInfo" } do
	FAKES[name] = ctor()
end
FAKES.Enum = setmetatable({}, { __index = function() return any end })
local ATTR = {} -- attributs du Workspace
FAKES.workspace = { GetAttribute = function(_, k) return ATTR[k] end, GetServerTimeNow = function() return 1000 end }

local shared = node("Shared", nil, nil)
local config = node("Config", shared, nil)
for path, source in SOURCES do
	local name = string.match(path, "^shared/Config/([%w_]+)%.luau$")
	if name then
		node(name, config, source)
	elseif string.match(path, "^shared/[%w_]+%.luau$") then
		node(string.match(path, "^shared/([%w_]+)%.luau$"), shared, source)
	end
end
FAKES.game = {
	GameId = if PASSE == "prod" then PROD_GAME else DEV_GAME,
	GetService = function(_, name)
		if name == "RunService" then
			return { IsStudio = function() return true end } -- DEV en Studio : les Ids du DEV, sans la coupure du DEV publié
		elseif name == "ReplicatedStorage" then
			return { WaitForChild = function() return shared end }
		end
		return FAKES.workspace
	end,
}
local function M(name)
	return loadNode(rawget(shared, "kids")[name])
end
local function C(name)
	return loadNode(rawget(config, "kids")[name])
end
local Monetization, Rarities, Items, ShelfBoxes, Wheel = C("Monetization"), C("Rarities"), C("Items"), C("ShelfBoxes"), C("Wheel")
local OpenLuck, LuckP3, ChanceDetails, SecuredTier, UnboxPlan = M("OpenLuck"), M("LuckP3"), M("ChanceDetails"), M("SecuredTier"), M("UnboxPlan")

local KEYS = { "DoubleLuck", "LuckTier4", "LuckTier8", "LuckTier16", "LuckTier32", "LuckTier64" }
local FACTORS = { 2, 4, 8, 16, 32, 64 }
local TIER_WANT = if ON or PASSE == "coupe" or PASSE == "prod" then FACTORS else { 2, 1, 1, 1, 1, 1 } -- sansgarde : la ×2 seule compte
local function player(keys, more)
	local attrs = { PaidRandomItems = "allowed" }
	for _, key in keys do
		attrs["Pass" .. key] = true
	end
	for k, v in more or {} do
		attrs[k] = v
	end
	return { GetAttribute = function(_, k) return attrs[k] end, UserId = 1, Name = "Ada", attrs = attrs }
end
local function upTo(index)
	return table.move(KEYS, 1, index, 1, {})
end
local DOSE = { PersonalLuck = 3, PersonalLuckEndsAt = 5000 }

---------------------------------------------------------------- 1. offres
print(`  1. offres ({PASSE})`)
do
	local prices = { if ON then 19 else 199, 49, 99, 199, 399, 799 }
	local devIds = { 2130140397, 2129664133, 2132982867, 2133316304, 2133000655, 2133250349 }
	local prodIds = { 2130518376, 2133560765, 0, 2133463897, 2133022232, 2133415659 } -- échelle éteinte ; créés hors vente le 26/12
	for i, key in KEYS do
		local pass = Monetization.PassByKey[key]
		check(pass ~= nil and pass.Price == prices[i] and pass.LuckFactor == FACTORS[i] and pass.DisplayName == `×{FACTORS[i]} Luck`, `{key} : ×{FACTORS[i]} Luck à {prices[i]} R$ (lu {pass and pass.DisplayName}, {pass and pass.Price})`)
		check(pass.Id == (if PASSE == "prod" then prodIds else devIds)[i], `{key} : Id {pass.Id}, attendu {(if PASSE == "prod" then prodIds else devIds)[i]}`)
		check(pass.Ready == (i == 1 or ON), `{key} : {if pass.Ready then "en vente" else "pas en vente"}`)
		-- Le plus haut palier remplace les autres, seuls les boosts s'ajoutent : jamais « ×2 et ×4 s'additionnent ».
		local effect = `×{FACTORS[i]} Luck: shelf boxes, wheel & crate, forever · {if not ON then "adds up" elseif i == 1 then "adds up with boosts" else "replaces lower passes, adds up with boosts"}`
		check(pass.Effect == effect, `{key} : « {pass.Effect} »`)
		check(Monetization.GiftOfferFor(key) == nil and Monetization.Gifts.ByKey[key] == nil, `{key} : pas de cadeau`)
		check(Monetization.IsLuckTier(key) == ON and Monetization.IsLuckPass(key), `{key} : palier de la carte {if ON then "allumé" else "coupé"}, gamepass de Luck toujours`)
	end
	check(Monetization.IsLuckPass("DoubleCash") == false and Monetization.IsLuckPass("Luck3") == false, "×2 Cash et la dose ×3 ne sont pas des gamepasses de Luck")
	check(Monetization.Gifts.ByKey.CashTier4 ~= nil and Monetization.GiftOfferFor("CashTier4") == nil, "échelle Cash : pas offrable non plus")
	-- Une carte, celle du palier suivant ; au bout, la dernière.
	local function card(owned)
		return Monetization.LuckCardKey(function(key) return table.find(owned, key) ~= nil end)
	end
	local seen = {}
	for i = 0, 6 do
		table.insert(seen, tostring(card(upTo(i))))
	end
	local want = if ON then "DoubleLuck LuckTier4 LuckTier8 LuckTier16 LuckTier32 LuckTier64 LuckTier64" else "nil nil nil nil nil nil nil"
	check(table.concat(seen, " ") == want, `carte de 0 à 6 paliers : {table.concat(seen, " ")}`)
	check(card({ "LuckTier16" }) == (if ON then "LuckTier32" else nil), "×16 acheté seul : carte ×32, jamais un palier plus bas")
end

---------------------------------------------------------------- 2. Luck comptée
print("  2. Luck comptée, partout où le gamepass compte")
local rare = nil -- un objet assez rare pour un coup de chance (« LUCKY! »)
for _, item in Items.List do
	if item.Rarity == "Secret" and not item.TutorialOnly then
		rare = item.Id
	end
end
check(SecuredTier.LuckyFor(player({}), rare, { Effect = "Rainbow" }) == true, "ITEM SECURED : sans gamepass, un objet très rare est un coup de chance")
for i, key in KEYS do
	local want = TIER_WANT[i]
	local all = player(upTo(i))
	local wantAll = math.max(table.unpack(TIER_WANT, 1, i))
	check(OpenLuck.PassFactorOf(player({ key })) == want, `{key} seul : ×{want} (lu ×{OpenLuck.PassFactorOf(player({ key }))})`)
	check(OpenLuck.PassFactorOf(all) == wantAll, `paliers jusqu'à {key} : ×{wantAll}, le plus haut seul (lu ×{OpenLuck.PassFactorOf(all)})`)
	check(LuckP3.Boosts(OpenLuck.P3Parts(all)) == wantAll, `{key}, colis de rayon et crochetage : somme ×{wantAll}`)
	check(LuckP3.Boosts(OpenLuck.P3Parts(all, true, true)) == wantAll, `{key}, rayon d'événement : somme ×{wantAll}`)
	check(OpenLuck.WheelLuck(all) == wantAll, `{key}, roue : ×{wantAll}`)
	check(ChanceDetails.CrateLuck(ChanceDetails.PartsOf(all)) == wantAll, `{key}, caisse exclusive : ×{wantAll}, sans limite`)
	check(wantAll == 1 or SecuredTier.LuckyFor(all, rare, { Effect = "Rainbow" }) == false, `{key}, ITEM SECURED : plus de « LUCKY! » avec de la Luck achetée`)
	ATTR.ServerLuck = 8
	local full = player(upTo(i), DOSE)
	check(LuckP3.Boosts(OpenLuck.P3Parts(full)) == wantAll + 11, `{key} + dose ×3 + Server ×8 : ×{wantAll + 11}, additionnés (lu ×{LuckP3.Boosts(OpenLuck.P3Parts(full))})`)
	ATTR.ServerLuck = nil
	for _, policy in { "restricted", "inconnue" } do
		local blocked = player(upTo(i), { PaidRandomItems = if policy == "restricted" then policy else nil })
		blocked.attrs.PaidRandomItems = if policy == "restricted" then policy else nil
		check(OpenLuck.PassFactorOf(blocked) == 1 and ChanceDetails.CrateLuck(ChanceDetails.PartsOf(blocked)) == 1, `{key}, règle du compte {policy} : ×1`)
	end
end
-- Compteur « ×N LUCK » de l'ouverture : la vraie Luck du serveur seule ; l'échelle envoyée par RevealController n'y change rien.
for _, luck in { 2, 4, 64, 67 } do
	local shownA = UnboxPlan.pickLuckShown(luck, { Zone = 3, Bought = 1 })
	check(shownA == UnboxPlan.pickLuckShown(luck, { Zone = 3, Bought = 192 }) and shownA > UnboxPlan.pickLuckShown(luck - 1, { Zone = 3, Bought = 1 }), `compteur : ×{luck} du serveur, et rien d'autre, monte le nombre montré`)
end

---------------------------------------------------------------- vrai tirage du serveur
local function grab(path, pattern)
	return (assert(string.match(SOURCES[path], pattern), `introuvable : {pattern}`))
end
local roll = 0 -- prochain tirage régulier ; ensuite, un hasard ordinaire
local random = {
	NextNumber = function()
		local value = roll
		roll = nil
		return value or math.random()
	end,
	NextInteger = function(_, a, b) return math.random(a, b) end,
}
local HEIST = "server/Services/StoreHeistService.luau"
local shelfChunk = {}
for _, name in { "drawItem", "drawMutation", "drawItemNear", "itemRarityWeights", "drawItemRarity", "drawItemIn", "drawShelfContent" } do
	table.insert(shelfChunk, grab(HEIST, `(local function {name}%(.-\nend\n)`))
end
local drawShelf = setfenv(assert(loadstring(table.concat(shelfChunk, "\n") .. "\nreturn drawShelfContent")), setmetatable({
	Items = Items, Rarities = Rarities, ShelfBoxes = ShelfBoxes, ShelfOpen = C("ShelfOpen"), Zones = C("Zones"), OpenLuck = OpenLuck, random = random,
	warnOnce = function(_, text) error(text) end, Mutations = C("Mutations"), ItemWeight = M("ItemWeight"), Workspace = FAKES.workspace,
}, { __index = _G }))()
local body = grab(HEIST, "\nlocal function startReveal%(.-\nend\n")
for _, text in { "p3Parts = OpenLuck.P3Parts(player)\n\t\tluck = p3Rule.Boosts(p3Parts)", "local x = p3Rule.Lucks(if picked ~= nil then picked.Base else luck, if picked ~= nil then picked.Hits else 0)" } do
	check(string.find(body, text, 1, true) ~= nil, "startReveal enchaîne ces fonctions comme le banc")
end
-- Rareté de l'objet sur N ouvertures d'un colis `box` de la zone `zone` par `who`, comme startReveal.
local function draws(who, zone, box, picks, event)
	local rule, counts = LuckP3, {}
	local sum = rule.Boosts(OpenLuck.P3Parts(who, if event then true else nil, if event then true else nil))
	local x = if event then rule.EventLucks(sum) else rule.Lucks(sum, picks)
	for i = 1, N do
		roll = (i - 0.5) / N
		local content = drawShelf(box, zone, sum, nil, if event then true else nil, nil, nil, who, nil, { Rule = rule, Rarity = x.Rarity, Mutation = x.Mutation, MutationFloor = x.MutationFloor })
		counts[content.Rarity] = (counts[content.Rarity] or 0) + 1
	end
	return counts
end
local function same(want, got, tol)
	local worst, extra = 0, 0
	for id, value in want do
		worst = math.max(worst, math.abs((got[id] or 0) - value))
	end
	for id, value in got do
		extra += if want[id] == nil then value else 0
	end
	return worst <= tol and extra == 0, worst
end
local function drawn(counts)
	local out = {}
	for id, count in counts do
		out[id] = 100 * count / N
	end
	return out
end
local function percents(lines, field)
	local out = {}
	for _, line in lines do
		out[line.Id] = line[field or "Percent"]
	end
	return out
end
local STEP = 100 / N + 1e-9 -- une ouverture

local function boxOf(view, box)
	for _, entry in view.Boxes do
		if entry.Box == box then
			return entry.Rarities
		end
	end
	return {}
end
local function sumWant(index, extra) -- somme attendue pour les paliers 1 à index
	local pass = if index == 0 then 1 else math.max(table.unpack(TIER_WANT, 1, index))
	return if extra == nil then pass elseif pass > 1 then pass + extra else extra
end

print("  3. colis de rayon : tiré = montré = calcul à part, à chaque palier")
for _, case in WANT_SHELF do
	if Rarities.ZoneOdds[case.zone] == nil then
		continue -- zone 7 : DEV seul
	end
	for i = 0, 6 do
		local who = player(upTo(i), { Skill_BoxLuck = if case.picks > 0 then 5 else nil })
		local want = case.sums[sumWant(i)]
		local ok, worst = same(want, drawn(draws(who, case.zone, case.box, case.picks)), STEP)
		check(ok, `zone {case.zone}, colis {case.box}, {case.picks}/4, {i} palier(s) : tiré = calcul (écart {worst})`)
		-- Vue ODDS de la carte montrée : sans le palier suivant, puis avec ; au bout (×64) : sans lui, puis avec.
		if ON then
			local at = math.min(i + 1, 6)
			local parts = ChanceDetails.PartsOf(who)
			check((parts.Lockpick == true) == (case.picks > 0), "crochetage du joueur lu par la vue")
			local view = ChanceDetails.ForOffer(KEYS[at], parts, case.zone, case.picks)
			local before, after = sumWant(at - 1), sumWant(at)
			check(view.Sums.Now == before and view.Sums.After == after, `carte ×{FACTORS[at]} : Luck ×{before} → ×{after} (lu ×{view.Sums.Now} → ×{view.Sums.After})`)
			local rows = boxOf(view, case.box)
			check(same(case.sums[before], percents(rows, "Now"), 1e-7) and same(case.sums[after], percents(rows, "After"), 1e-7), `zone {case.zone}, colis {case.box}, {case.picks}/4, carte ×{FACTORS[at]} : chances sans / avec = calcul`)
		end
	end
	local rich = player(KEYS, { PersonalLuck = 3, PersonalLuckEndsAt = 5000, Skill_BoxLuck = if case.picks > 0 then 5 else nil })
	check(same(case.sums[sumWant(6, 3)], drawn(draws(rich, case.zone, case.box, case.picks)), STEP), `zone {case.zone}, colis {case.box} : tous les paliers + dose ×3 : ×{sumWant(6, 3)}`)
	local restricted = player(KEYS, { PaidRandomItems = "restricted" })
	check(same(case.sums[1], drawn(draws(restricted, case.zone, case.box, case.picks)), STEP), `zone {case.zone}, colis {case.box} : compte restreint, chances gratuites`)
end
if ON then
	-- Paliers achetés dans le désordre et dose en cours : la vue suit la possession, pas l'ordre.
	local odd = player({ "LuckTier16" }, DOSE)
	local view = ChanceDetails.ForOffer("LuckTier32", ChanceDetails.PartsOf(odd), 3, 0)
	check(view.Sums.Now == 19 and view.Sums.After == 35, `×16 seul et dose ×3, carte ×32 : ×19 → ×35 (lu ×{view.Sums.Now} → ×{view.Sums.After})`)
	local top = ChanceDetails.ForOffer("LuckTier64", ChanceDetails.PartsOf(player({ "LuckTier64" })), 3, 0)
	check(top.Sums.Now == 1 and top.Sums.After == 64, `×64 acheté seul, MAX : sans lui ×1 (lu ×{top.Sums.Now} → ×{top.Sums.After})`)
	local blocked = ChanceDetails.ForOffer("LuckTier4", ChanceDetails.PartsOf(player({ "DoubleLuck" }, { PaidRandomItems = "restricted" })), 3, 0)
	check(blocked.Sums.Now == 1 and blocked.Sums.After == 1, "compte restreint : la vue ne promet rien")
end

print("  4. rayon d'événement (camion, fourgon)")
for i = 0, 6 do
	local who = player(upTo(i))
	local want = WANT_EVENT[sumWant(i)]
	check(same(want, drawn(draws(who, 6, "Mythic", nil, true)), STEP), `colis Mythique, {i} palier(s) : tiré = calcul`)
	local view = ChanceDetails.EventBox("Mythic", ChanceDetails.EventPartsOf(who))
	check(view.Sum == sumWant(i) and same(want, percents(view.Rarities), 1e-7), `colis Mythique, {i} palier(s) : « ×{view.Sum} LUCK », chances = calcul`)
end

print("  5. caisse exclusive payante")
local MONEY = "server/Services/MonetizationService.luau"
local CRATE = Monetization.Crate
local FIVE = #CRATE.Items == 5
check(FIVE == (PASSE ~= "prod"), `caisse à {#CRATE.Items} objets`)
local crateRandom = { NextNumber = random.NextNumber }
local bag, at = {}, 0
local grant = setfenv(assert(loadstring(grab(MONEY, "(local function drawCrate%(.-\nend\n)") .. grab(MONEY, "(local function grantCrate%(.-\nend\n)") .. "\nreturn grantCrate")), setmetatable({
	CRATE = CRATE, crateRandom = { NextNumber = function()
		at += 1
		return (at - 0.5) / N
	end }, finite = function(v) return if type(v) == "number" and v == v then v else 0 end, CRATE_WEIGHT_LUCK = 1, Items = Items, os = { time = function() return 1 end },
	script = { Parent = { FindFirstChild = function() return nil end } }, Shared = shared, warn = function(text) error(text) end,
	lazy = function(name) return if name == "ChanceDetails" then ChanceDetails else nil end,
	newItemUid = function(items) return tostring(at) .. "-" .. tostring(#items) .. "-" .. tostring(math.random()) end,
	refreshInventory = function() end, startCrateReveal = function() end, notifyCrateItems = function() end, crateRevealOf = {}, task = { defer = function() end },
}, { __index = _G }))()
-- Six objets : la case 60 % est partagée en deux Épiques.
local function crateWant(sum)
	local want = WANT_CRATE[sum]
	return if FIVE then want else { want[1] / 2, want[1] / 2, want[2], want[3], want[4], want[5] }
end
local TEXTS = if FIVE then {
	[1] = "60% 25% 10% 4% 1%", [2] = "20% 50% 20% 8% 2%", [4] = "0% 40% 40% 16% 4%", [5] = "0% 25% 50% 20% 5%", [8] = "0% 0% 60% 32% 8%", [16] = "0% 0% 20% 64% 16%",
	[32] = "0% 0% 0% 68% 32%", [64] = "0% 0% 0% 36% 64%", [67] = "0% 0% 0% 33% 67%",
} else {
	[1] = "30% 30% 25% 10% 4% 1%", [2] = "10% 10% 50% 20% 8% 2%", [4] = "0% 0% 40% 40% 16% 4%", [8] = "0% 0% 0% 60% 32% 8%", [16] = "0% 0% 0% 20% 64% 16%",
	[32] = "0% 0% 0% 0% 68% 32%", [64] = "0% 0% 0% 0% 36% 64%", [67] = "0% 0% 0% 0% 33% 67%",
}
local function crateCase(label, who, sum)
	bag, at = { Items = {} }, 0
	grant(who, bag, { Count = N })
	local counts = {}
	for _, entry in bag.Items do
		counts[entry.Id] = (counts[entry.Id] or 0) + 1
	end
	local want, okDraw, okView = crateWant(sum), true, true
	local parts = ChanceDetails.PartsOf(who)
	local view = ChanceDetails.ForOffer("Crate3", parts, 1)
	local rows = percents(view.Boxes[1].Items, "Now")
	for index, id in CRATE.Items do
		okDraw = okDraw and near(100 * (counts[id] or 0) / N, want[index], STEP)
		okView = okView and near(rows[id], want[index], 1e-7)
	end
	check(okDraw, `{label} : {N} caisses tirées = {table.concat(want, " / ")}`)
	check(okView and #view.Boxes[1].Items == #CRATE.Items, `{label} : vue ODDS, les {#CRATE.Items} objets aux mêmes chances`)
	check(view.Factor == sum, `{label} : la vue dit la Luck du tirage, ×{sum} (lu ×{view.Factor})`)
	local texts = table.concat(ChanceDetails.CrateTexts(parts) or {}, " ")
	check(texts == TEXTS[sum], `{label} : cases « {texts} »`)
end
for i = 0, 6 do
	crateCase(`{i} palier(s)`, player(upTo(i)), sumWant(i))
end
crateCase("tous les paliers + dose ×3", player(KEYS, DOSE), sumWant(6, 3))
crateCase("compte restreint", player(KEYS, { PaidRandomItems = "restricted" }), 1)

print("  6. roue")
local wheelRng = { NextNumber = random.NextNumber }
local drawLucky = setfenv(assert(loadstring(grab("server/Services/WheelService.luau", "(local function drawLucky%(.-\nend\n)") .. "\nreturn drawLucky")), setmetatable({ OpenLuck = OpenLuck, Wheel = Wheel, rng = wheelRng }, { __index = _G }))()
local CLIENT = "client/Controllers/WheelController.luau"
for i = 0, 6 do
	local who = player(upTo(i))
	local want, counts = WANT_WHEEL[sumWant(i)], {}
	local ok = true
	if sumWant(i) > 1 then
		for n = 1, N do
			roll = (n - 0.5) / N
			local index = drawLucky(who) or 0 -- nil : tirage sans Luck
			counts[index] = (counts[index] or 0) + 1
		end
		for index, value in want do
			ok = ok and near(100 * (counts[index] or 0) / N, value, STEP)
		end
		check(ok, `{i} palier(s) : {N} tours = calcul`)
	end
	local shown = setfenv(assert(loadstring(grab(CLIENT, "(local function boughtLuck%(.-\nend\n)") .. grab(CLIENT, "(local function chances%(.-\nend\n)") .. "\nreturn chances")), setmetatable({ OpenLuck = OpenLuck, Wheel = Wheel, localPlayer = who }, { __index = _G }))()()
	ok = true
	for index, value in want do
		ok = ok and near(shown[index], value, 0.1)
	end
	check(ok, `{i} palier(s) : chances écrites sur la roue = calcul, à 0,1 près ({table.concat(shown, " / ")})`)
end
print(`{checks} vérification(s), {fails} échec(s)`)
