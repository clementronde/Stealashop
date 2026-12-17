--!nocheck
-- Banc luckrecal (voir run.sh). Sources fournies par run.sh : SOURCES[chemin relatif à src] = texte.
-- Faux arbre de modules : vrais Config, vrais Shared/LuckRecal, Lockpick, ItemWeight ; ProductIds remplacé (PROD ou DEV).
-- Toutes les attentes sont des littéraux calculés à part (Python, tables de Config du 17/12 : ShelfOpen.LuckTable,
-- BoxRarityOdds, ShelfStepUp 0,05, Weight.TiersV2 et pas d'exposant 1/9, Lockpick.OnOpen + 1,5 / + 6).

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
local function near(got, want, rel)
	return type(got) == "number" and got == got and math.abs(got - want) <= math.abs(want) * rel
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
local function tree(isDev)
	table.clear(cache)
	local shared = node("Shared", nil, nil)
	local config = node("Config", shared, nil)
	for path, source in SOURCES do
		local name = string.match(path, "^shared/Config/([%w_]+)%.luau$")
		if name then
			node(name, config, source)
		end
	end
	node("ProductIds", config, { IsDev = isDev, Pick = function(_, id) return id end, PurchasesDisabled = false })
	node("GameEnv", config, { IsDev = isDev, IsDevLike = isDev, IsTest = false })
	for _, name in { "ItemWeight", "LuckRecal", "Lockpick" } do
		node(name, shared, SOURCES[`shared/{name}.luau`])
	end
	local kids = rawget(shared, "kids")
	local cfg = rawget(kids.Config, "kids")
	return {
		LuckRecal = loadNode(kids.LuckRecal),
		Lockpick = loadNode(kids.Lockpick),
		ItemWeight = loadNode(kids.ItemWeight),
		ShelfBoxes = loadNode(cfg.ShelfBoxes),
		ShelfOpen = loadNode(cfg.ShelfOpen),
		Weight = loadNode(cfg.Weight),
		Rarities = loadNode(cfg.Rarities),
		LockpickConfig = loadNode(cfg.Lockpick),
	}
end
local any = setmetatable({}, { __index = function(_, k) return k end })
local function ctor()
	return setmetatable({}, { __index = function() return function(...) return { ... } end end })
end
FAKES.Color3 = ctor()
FAKES.Enum = setmetatable({}, { __index = function() return any end })
for _, name in { "UDim2", "UDim", "Vector2", "ColorSequence", "ColorSequenceKeypoint", "NumberSequence", "NumberSequenceKeypoint", "NumberRange", "Vector3", "CFrame", "BrickColor", "Instance", "TweenInfo" } do
	FAKES[name] = ctor()
end
FAKES.game = setmetatable({ GameId = 0, PlaceId = 0 }, { __index = function() return function() return setmetatable({}, { __index = function() return function() return nil end end }) end end })
FAKES.workspace = { GetAttribute = function() return nil end, GetServerTimeNow = function() return 1000 end }

-- Faux Random (ItemWeight.Roll ne lit que NextNumber) : suite fixe.
math.randomseed(1712)
local rng = { NextNumber = function() return math.random() end }

local RARITY_ORDER = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }
local THRESHOLDS = { 250, 1000, 10000 }

-- Part (%) des poids d'au moins chaque seuil à la chance `luck` : vrai ItemWeight.TierChances sur les vrais paliers.
local function weightShares(m, luck)
	local chances = m.ItemWeight.TierChances(luck)
	local out = { 0, 0, 0 }
	for index, tier in m.Weight.Tiers do
		for t, from in THRESHOLDS do
			if tier.Min >= from then
				out[t] += chances[index]
			end
		end
	end
	return out
end
-- Part (%) de chaque rareté de l'objet : vraie règle du tirage (ShelfBoxes.ContentWeights), ramenée à 100.
local function rarityShares(m, box, zone, luck)
	local weights = assert(m.ShelfBoxes.ContentWeights(box, luck, zone), "pas de table pour " .. box)
	local total = 0
	for _, w in weights do
		total += w
	end
	local out = {}
	for _, id in RARITY_ORDER do
		if weights[id] ~= nil then
			table.insert(out, weights[id] / total * 100)
		end
	end
	return out
end
-- Moyenne sur la table du ×N (joueur ordinaire : rien d'acheté, la table telle quelle) de f(chance du tirage), la chance du
-- tirage étant celle que le jeu passe au tirage après `hits` réussites (nil : pas de série, la base).
local function average(m, hits, f)
	local total, out = 0, nil
	for _, entry in m.ShelfOpen.LuckTable do
		total += entry.Weight
	end
	for _, entry in m.ShelfOpen.LuckTable do
		local base = entry.Luck
		local luck = base
		if hits ~= nil then
			luck = m.LuckRecal.DrawLuck(base, m.Lockpick.OpenLuck(base, hits))
		end
		local shares = f(luck)
		out = out or table.create(#shares, 0)
		for i, share in shares do
			out[i] += share * entry.Weight / total
		end
	end
	return out
end
local function compare(label, got, want, rel)
	for i, expected in want do
		check(near(got[i], expected, rel), `{label} [{i}] : {got[i]} attendu {expected} à ±{rel * 100} %`)
	end
end

---------------------------------------------------------------- 1. interrupteur et branchement
print("  1. interrupteur et branchement du serveur")
local FEATURES = SOURCES["shared/Config/Features.luau"]
check(string.find(FEATURES, "\n\tLuckRecalLockpick = true,", 1, true) ~= nil, "Features.LuckRecalLockpick = true (allumé aussi pour la PROD, 17/12 nuit, plus de différence DEV / PROD)")
check(string.find(FEATURES, "\n\tLuckRecalLockpickDev = true,", 1, true) ~= nil, "Features.LuckRecalLockpickDev = true (jeu DEV)")
local reveal = string.match(SOURCES["server/Services/StoreHeistService.luau"] or "", "\nlocal function startReveal%(.-\nend\n") or ""
local function at(text)
	return string.find(reveal, text, 1, true)
end
local finalAt = at("luck = picked.Luck")
local elseAt = at("\n\telse\n\t\t-- Cantin 17/12 (Features.LuckRecalLockpick)")
local recalAt = at('local recal: any = if picked ~= nil then Shared:FindFirstChild("LuckRecal") else nil')
local drawLuckAt = at("\n\t\tlocal luck: number = if recal ~= nil then (require(recal) :: any).DrawLuck(picked.Base, luck) else luck\n")
local contentAt = at("drawShelfContent(box.Rarity, store.Zone, luck, nil, nil, nil, nil, player)")
local weightAt = at("local weight = rollWeight(luck)")
local blockEnd = elseAt and string.find(reveal, "\n\tend\n", elseAt, true)
check(finalAt ~= nil and recalAt ~= nil and recalAt > finalAt, "startReveal : le recalage n'est lu qu'après une série de crochetage (picked), une fois la chance finale connue")
check(recalAt ~= nil and drawLuckAt ~= nil and drawLuckAt > recalAt, "startReveal : chance du tirage = LuckRecal.DrawLuck(base de la série, chance finale), sinon la chance")
check(drawLuckAt ~= nil and contentAt ~= nil and contentAt > drawLuckAt, "startReveal : la rareté de l'objet est tirée avec la chance du tirage")
check(contentAt ~= nil and weightAt ~= nil and weightAt > contentAt, "startReveal : le poids est tiré avec la même chance du tirage")
check(elseAt ~= nil and blockEnd ~= nil and weightAt ~= nil and elseAt < (recalAt or 0) and weightAt < blockEnd, "startReveal : la chance du tirage ne vit que dans le bloc des deux tirages")
local openingAt = at("local opening: Opening = { ByUserId = player.UserId, Luck = luck, OpenAt = openAt, Cinematic = true }")
check(openingAt ~= nil and blockEnd ~= nil and openingAt > blockEnd, "startReveal : la chance affichée et gardée (Opening.Luck) reste la chance finale")

---------------------------------------------------------------- 2. allumé (jeu DEV)
local dev = tree(true)
print("  2. allumé : la règle (base × finale ÷ maximale)")
check(dev.LuckRecal.On() == true, "LuckRecal.On() vrai dans le jeu DEV")
check(dev.LockpickConfig.OnOpen.LuckStep == 1.5 and dev.LockpickConfig.OnOpen.LuckMax == 6 and dev.LockpickConfig.OnOpen.CombineMode ~= "Multiply", "crochetage inchangé : + 1,5 par réussite, + 6 au plus, additionné (sinon : refaire les attentes)")
check(dev.Lockpick.OpenLuck(1, 4) == 7 and dev.Lockpick.OpenLuck(1, 1) == 2.5 and dev.Lockpick.OpenLuck(35, 4) == 41, "Lockpick.OpenLuck inchangé : ×1 → ×2,5 → ×7 ; ×35 → ×41")
local RULE = { -- { base, chance finale, chance du tirage attendue }
	{ 1, 7, 1 }, { 1, 5.5, 0.785714286 }, { 1, 4, 0.571428571 }, { 1, 2.5, 0.357142857 }, { 1, 1, 0.142857143 },
	{ 10, 16, 10 }, { 10, 10, 6.25 }, { 3, 9, 3 }, { 3, 6, 2 },
	{ 5, 11, 5 }, -- perso ×3 + serveur ×2 (×5), table à ×1
	{ 35, 41, 35 }, { 35, 38, 32.4390244 }, -- gros payeur : 4 réussites = sa chance d'avant le crochetage
	{ 110, 116, 110 },
}
for _, case in RULE do
	local got = dev.LuckRecal.DrawLuck(case[1], case[2])
	check(near(got, case[3], 1e-8), `DrawLuck(base ×{case[1]}, finale ×{case[2]}) = {got}, attendu ×{case[3]}`)
end
check(dev.LuckRecal.DrawLuck(1, 9) == 1, "DrawLuck : une chance finale au-dessus du maximum du crochetage ne dépasse pas la base")
check(dev.LuckRecal.DrawLuck(0 / 0, 7) == 7 and dev.LuckRecal.DrawLuck(-1, 7) == 7, "DrawLuck : base illisible → la chance finale, rien de cassé")
check(dev.LuckRecal.Boost(0.5) == 0.5 and dev.LuckRecal.Boost(3) == 3 and dev.LuckRecal.Boost(1) == 1, "Boost allumé : ×0,5 gardé, ×3 et ×1 inchangés")
check(dev.LuckRecal.Boost(0) == 1 and dev.LuckRecal.Boost(-2) == 1 and dev.LuckRecal.Boost(0 / 0) == 1 and dev.LuckRecal.Boost(math.huge) == 1 and dev.LuckRecal.Boost(nil) == 1, "Boost : 0, négatif, NaN, infini, nil → ×1")

print("  3. allumé : joueur ordinaire, 4 réussites sur 4 = avant le crochetage (±5 % relatifs)")
-- Avant le crochetage (code actuel sans série : la table du ×N seule), calcul à part.
local BEFORE_WEIGHT = { 6.26639, 2.52066, 0.31153 } -- % ≥ 250 kg, ≥ 1 000 kg, ≥ 10 000 kg
local BEFORE_COMMON_Z4 = { 99.157258, 0.834329, 0.008343, 0.000070 } -- caisse Commune, zone 4 : Commun, Peu commun, Rare, Épique
local BEFORE_RARE_Z6 = { 98.695534, 1.289796, 0.014562, 0.000107 } -- caisse Rare, zone 6 : Rare, Épique, Légendaire, Mythique
check(dev.Weight.Tiers == dev.Weight.TiersV2 and dev.Weight.Tail == true, "poids : paliers V2 et palier « 10 000 kg et plus » (sinon : refaire les attentes)")
compare("sans série (référence, code actuel), poids ≥ 250 kg / 1 t / 10 t", average(dev, nil, function(l) return weightShares(dev, l) end), BEFORE_WEIGHT, 0.001)
compare("4/4, poids ≥ 250 kg / 1 t / 10 t", average(dev, 4, function(l) return weightShares(dev, l) end), BEFORE_WEIGHT, 0.05)
compare("4/4, raretés d'une caisse Commune en zone 4", average(dev, 4, function(l) return rarityShares(dev, "Common", 4, l) end), BEFORE_COMMON_Z4, 0.05)
compare("4/4, raretés d'une caisse Rare en zone 6", average(dev, 4, function(l) return rarityShares(dev, "Rare", 6, l) end), BEFORE_RARE_Z6, 0.05)
-- Recoupé par tirages : vrai ItemWeight.Roll, 400 000 tirages, chance du tirage après 4 réussites sur 4.
do
	local entries, total = dev.ShelfOpen.LuckTable, 0
	for _, entry in entries do
		total += entry.Weight
	end
	local N = 400000
	local counts = { 0, 0, 0 }
	for _ = 1, N do
		local roll, base = math.random() * total, 1
		for _, entry in entries do
			base = entry.Luck
			if roll < entry.Weight then
				break
			end
			roll -= entry.Weight
		end
		local kg = dev.ItemWeight.Roll(rng, dev.LuckRecal.DrawLuck(base, dev.Lockpick.OpenLuck(base, 4)))
		for t, from in THRESHOLDS do
			if kg >= from then
				counts[t] += 1
			end
		end
	end
	local TOLERANCE = { 0.05, 0.05, 0.12 } -- 10 t : environ 1 250 objets sur 400 000, bruit du tirage
	for t, from in THRESHOLDS do
		local got = counts[t] / N * 100
		check(near(got, BEFORE_WEIGHT[t], TOLERANCE[t]), `4/4, {N} tirages de ItemWeight.Roll : ≥ {from} kg {got} %, attendu {BEFORE_WEIGHT[t]} % à ±{TOLERANCE[t] * 100} %`)
	end
end

print("  4. allumé : 0 à 3 réussites, sous la référence, chaque réussite monte")
local PARTIAL_WEIGHT = { -- [réussites] = % ≥ 250 kg, ≥ 1 000 kg, ≥ 10 000 kg
	[0] = { 2.89707, 0.92666, 0.09112 },
	[1] = { 4.02205, 1.40719, 0.14939 },
	[2] = { 4.88527, 1.81506, 0.20513 },
	[3] = { 5.61767, 2.18197, 0.25906 },
}
local PARTIAL_COMMON_Z4 = { -- [réussites] = % Commun, Peu commun, Rare
	[0] = { 99.767176, 0.230500, 0.002305 },
	[1] = { 99.613848, 0.382297, 0.003823 },
	[2] = { 99.461088, 0.533532, 0.005335 },
	[3] = { 99.308893, 0.684208, 0.006842 },
}
local previous = nil
for hits = 0, 4 do
	local weights = average(dev, hits, function(l) return weightShares(dev, l) end)
	if PARTIAL_WEIGHT[hits] then
		compare(`{hits}/4, poids`, weights, PARTIAL_WEIGHT[hits], 0.005)
		compare(`{hits}/4, raretés d'une caisse Commune en zone 4`, average(dev, hits, function(l) return rarityShares(dev, "Common", 4, l) end), PARTIAL_COMMON_Z4[hits], 0.005)
	end
	if previous then
		check(weights[1] > previous[1] and weights[2] > previous[2] and weights[3] > previous[3], `{hits} réussite(s) donne plus de gros objets que {hits - 1}`)
	end
	previous = weights
end

print("  5. allumé : hors série de crochetage, rien ne change")
compare("chance ×1, poids (littéraux des paliers V2)", weightShares(dev, 1), { 5.05, 1.85, 0.2 }, 1e-9)
compare("chance ×7 sans série (camion, roue…) : comme aujourd'hui", weightShares(dev, 7), { 13.62166, 6.92624, 1.13117 }, 0.0001)

---------------------------------------------------------------- 6. coupé (jeu PROD)
-- 17/12 nuit : X allumé pour la PROD ; la passe coupée coupe X sur sa copie des sources (jeu PROD, X = false).
SOURCES["shared/Config/Features.luau"] = (string.gsub(FEATURES, "\n\tLuckRecalLockpick = true,[^\n]*", "\n\tLuckRecalLockpick = false,"))
local prod = tree(false)
print("  6. coupé (jeu PROD) : comme aujourd'hui")
check(prod.LuckRecal.On() == false, "LuckRecal.On() faux dans le jeu PROD")
check(prod.LuckRecal.DrawLuck(1, 7) == 7 and prod.LuckRecal.DrawLuck(1, 1) == 1 and prod.LuckRecal.DrawLuck(35, 38) == 38, "coupé : DrawLuck rend la chance finale")
check(prod.LuckRecal.Boost(0.5) == 1 and prod.LuckRecal.Boost(3) == 3, "coupé : Boost traite ×0,5 comme ×1")
compare("coupé, chance ×0,3 = ×1 pour le poids", weightShares(prod, 0.3), { 5.05, 1.85, 0.2 }, 1e-9)
compare("coupé, chance ×0,3 = ×1 pour la rareté (caisse Commune, zone 4)", rarityShares(prod, "Common", 4, 0.3), rarityShares(prod, "Common", 4, 1), 1e-12)
-- Aujourd'hui, joueur ordinaire, 4 réussites (base + 6), calcul à part.
compare("coupé, 4/4, poids ≥ 250 kg / 1 t / 10 t (valeurs d'aujourd'hui)", average(prod, 4, function(l) return weightShares(prod, l) end), { 14.20959, 7.32555, 1.21930 }, 0.001)
compare("coupé, 4/4, raretés d'une caisse Commune en zone 4 (valeurs d'aujourd'hui)", average(prod, 4, function(l) return rarityShares(prod, "Common", 4, l) end), { 96.228037, 3.734308, 0.037343 }, 0.001)

print(`{checks} vérification(s), {fails} échec(s)`)
