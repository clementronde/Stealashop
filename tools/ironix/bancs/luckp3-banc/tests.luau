--!nocheck
-- Banc luckp3 (voir run.sh). Harnais repris du banc oddsconform (faux arbre de modules, faux Workspace, faux joueur).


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
local function has(path, text)
	local source = SOURCES[path]
	return source ~= nil and string.find(source, text, 1, true) ~= nil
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

-- Shared/{Config/*, modules communs}, ProductIds remplacé (jeu PROD ou DEV).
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
	for _, name in { "BoxZoneTag", "ZoneBoxEverywhere", "ZoneBoxOdds", "ItemWeight", "OpenLuck", "ItemOdds", "Format", "ChanceDetails" } do
		node(name, shared, SOURCES[`shared/{name}.luau`])
	end
	return shared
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
-- Attributs du Workspace (ServerLuck, LiveEventShelfLuck, AdminAbuseShelfLuck) ; heure du serveur fixe.
local ATTR = {}
FAKES.workspace = { GetAttribute = function(_, k) return ATTR[k] end, GetServerTimeNow = function() return 1000 end }

local ON = VARIANTE == "on"
local shared = tree(false)
local kids = rawget(shared, "kids")
node("LuckRecal", shared, SOURCES["shared/LuckRecal.luau"])
node("Lockpick", shared, SOURCES["shared/Lockpick.luau"])

local ON = VARIANTE == "on"
local shared = tree(false)
local kids = rawget(shared, "kids")
node("LuckRecal", shared, SOURCES["shared/LuckRecal.luau"])
node("Lockpick", shared, SOURCES["shared/Lockpick.luau"])
node("LuckP3", shared, SOURCES["shared/LuckP3.luau"])
local cfg = rawget(kids.Config, "kids")
local Rarities = loadNode(cfg.Rarities)
local Zones = loadNode(cfg.Zones)
local Items = loadNode(cfg.Items)
local Features = loadNode(cfg.Features)
local Monetization = loadNode(cfg.Monetization)
local Mutations = loadNode(cfg.Mutations)
local ShelfBoxes = loadNode(cfg.ShelfBoxes)
local ShelfOpen = loadNode(cfg.ShelfOpen)
local Rules = loadNode(cfg.LuckP3)
local OpenLuck = loadNode(kids.OpenLuck)
local ItemWeight = loadNode(kids.ItemWeight)
local LuckP3 = loadNode(kids.LuckP3)
local Lockpick = loadNode(kids.Lockpick)
local ChanceDetails = loadNode(kids.ChanceDetails)
local ItemOdds = loadNode(kids.ItemOdds)

local function near(a, b, tol)
	return type(a) == "number" and type(b) == "number" and math.abs(a - b) <= (tol or 1e-9)
end
local function lineOf(lines, id)
	for _, line in lines do
		if line.Id == id then
			return line
		end
	end
	return nil
end
local function percentOf(lines, id)
	local line = lineOf(lines, id)
	return if line then line.Percent else 0
end
local TOP = { [1] = "Uncommon", [3] = "Rare", [6] = "Secret" } -- meilleure rareté des zones 1, 3 et 6

---------------------------------------------------------------- 0. le terrain
print(`  0. interrupteurs ({VARIANTE})`)
check(string.find(SOURCES["shared/Config/Features.luau"], "\n\tLuckP3 = " .. tostring(ON) .. ",\n\tLuckP3Dev = " .. tostring(ON) .. ",", 1, true) ~= nil, `Features.LuckP3 et LuckP3Dev = {tostring(ON)} dans cette variante`)
check(Features.LuckP3 == ON and Features.LuckP3Dev == ON and LuckP3.On() == ON, `LuckP3.On() = {tostring(ON)}`)
check(Lockpick.OpenSteps() == 4 and LuckP3.Steps() == 4, "série de crochetage : 4 tests")
check(ShelfOpen.ShelfStepUp == 0.05, "ShelfOpen.ShelfStepUp reste 0,05")

local HEIST = SOURCES["server/Services/StoreHeistService.luau"]
local revealBody = string.match(HEIST, "\nlocal function startReveal%(.-\nend\n") or ""
local function inReveal(text)
	return string.find(revealBody, text, 1, true)
end

if not ON then
	---------------------------------------------------------------- coupé = publié
	print("  1. coupé : rien de P3 ne s'applique")
	check(ChanceDetails.P3Lucks({}) == nil and ChanceDetails.P3Lucks({ Server = 8, Picks = 4 }) == nil, "ChanceDetails.P3Lucks rend nil")
	check(#ChanceDetails.Weights({ Server = 8 }) == 0, "ChanceDetails.Weights : aucune ligne")
	for _, zone in { 1, 2, 3, 4, 5, 6 } do
		for _, f in { 2, 4, 8 } do
			local a = OpenLuck.ShelfOdds(ShelfBoxes.ZoneOdds[zone], Rarities.List, f)
			local b = OpenLuck.StockOdds(ShelfBoxes.ZoneOdds[zone], Rarities.List, f)
			local same = true
			for _, r in Rarities.List do
				same = same and a[r.Id] == b[r.Id]
			end
			check(same, `zone {zone}, Server ×{f} : OpenLuck.ShelfOdds = OpenLuck.StockOdds (règle publiée)`)
		end
	end
	-- Rayon publié de la zone 3 sous Server ×2 (étude C, 4.1 : 0 / 97,01 / 2,99) : la plus basse est vidée, comme avant.
	local stock = ChanceDetails.ShelfStock(3, 2)
	check(near(percentOf(stock, "Common"), 0, 1e-9) and near(percentOf(stock, "Uncommon"), 97.01, 0.006) and near(percentOf(stock, "Rare"), 2.99, 0.006), "ShelfStock zone 3 Server ×2 : 0 / 97,01 / 2,99 (publié)")
	-- Meilleur colis publié : la chance n'y change aucune rareté (étude C : colis Rare de la zone 3, 66,80 % de ×1 à ×110).
	for _, parts in { {}, { Personal = 3 }, { Server = 8 }, { Personal = 6, Server = 8 } } do
		check(near(percentOf(ChanceDetails.Box(3, "Rare", parts).Rarities, "Rare"), 66.80, 0.006), `colis Rare zone 3 : 66,80 % de Rare (publié, bonus {parts.Personal or 1} / {parts.Server or 1})`)
	end
	-- Mutations publiées : seule la Server Luck (×8 : 100 % d'objets mutés ; ×3 Luck : 14,2 %).
	check(near(percentOf(ChanceDetails.Mutations({ Server = 8 }), "None"), 0, 1e-9), "mutations Server ×8 : 100 % d'objets mutés (publié)")
	check(near(percentOf(ChanceDetails.Mutations({ Personal = 3 }), "None"), 85.8, 1e-6), "mutations ×3 Luck : 85,8 % sans mutation (publié)")
	local view = ChanceDetails.ForOffer("Luck3", {}, 3)
	check(view ~= nil and view.Weights == nil and view.Mutations == nil, "vue d'achat ×3 Luck : ni poids ni mutations (publié)")
	local server = ChanceDetails.ForOffer("ServerLuck8", {}, 3)
	check(server ~= nil and server.Weights == nil and server.Mutations ~= nil, "vue d'achat Server ×8 : mutations publiées, pas de poids")
	check(inReveal("\n\telse\n\t\t-- Cantin 17/12 (Features.LuckRecalLockpick)") ~= nil and inReveal("drawShelfContent(box.Rarity, store.Zone, luck, nil, nil, nil, nil, player)") ~= nil, "startReveal : la branche publiée du tirage est toujours là")
	print(string.format("%d vérification(s), %d échec(s)", checks, fails))
	return
end

---------------------------------------------------------------- 1. valeurs et règles de Config/LuckP3
print("  1. coefficients, références, cumul des boosts")
check(Rules.RarityReference == 1.66 and Rules.WeightReference == 1.584, "références : rareté 1,66, poids 1,584")
local WANT_COEF = { Rarity = { 0.6, 0.7, 0.8, 0.9, 1 }, Weight = { 0.8, 0.85, 0.9, 0.95, 1 }, Mutation = { 0.36, 0.49, 0.64, 0.81, 1 } }
for kind, list in WANT_COEF do
	for picks = 0, 4 do
		check(near(LuckP3.Coefficient(kind, picks), list[picks + 1], 1e-12), `coefficient {kind} à {picks}/4 = {list[picks + 1]}`)
	end
end
check(near(LuckP3.Coefficient("Rarity", nil), 0.6, 1e-12) and near(LuckP3.Coefficient("Rarity", 9), 1, 1e-12) and near(LuckP3.Coefficient("Rarity", -3), 0.6, 1e-12), "réussites absentes ou hors bornes : 0/4 ou 4/4")
local function boosts(personal, server, event, gift)
	return LuckP3.Boosts({ Personal = personal, Server = server, Skill = 1, Event = event, Gift = gift })
end
check(boosts(nil, nil, nil, nil) == 1, "aucun boost : ×1")
check(boosts(2, nil, nil, nil) == 2 and boosts(3, nil, nil, nil) == 3 and boosts(nil, 8, nil, nil) == 8, "un boost seul vaut son étiquette (×2, ×3, ×8)")
check(boosts(3, 8, nil, nil) == 24 and boosts(6, 8, nil, nil) == 48, "règle M : tout se multiplie (×3 + Server ×8 = ×24 ; ×2 × ×3 × ×8 = ×48)")
check(boosts(6, 8, 3, nil) == 50 and boosts(6, 8, 3, 2) == 50, "règle M : plafond ×50 (cumul + événement ×3 = ×144 → ×50)")
local l0, l4 = LuckP3.Lucks(8, 0), LuckP3.Lucks(8, 4)
check(near(l0.Rarity, 4.8, 1e-12) and near(l0.Weight, 6.4, 1e-12) and near(l0.Mutation, 2.88, 1e-12) and l4.Rarity == 8 and l4.Weight == 8 and l4.Mutation == 8, "Luck = coefficient × boosts, par caractéristique (Server ×8 : 4,8 / 6,4 / 2,88 à 0/4 ; 8 / 8 / 8 à 4/4)")

---------------------------------------------------------------- 2. rayons sous Server Luck (K3) : S-rayons.csv
print("  2. rayons K3 (S-rayons.csv)")
local SHELF = { -- [zone][Server Luck] = { rareté = % }
	[1] = { [2] = { Common = 96.079, Uncommon = 3.921 }, [4] = { Common = 94.890, Uncommon = 5.110 }, [8] = { Common = 93.366, Uncommon = 6.634 } },
	[3] = { [2] = { Common = 26.994, Uncommon = 70.158, Rare = 2.848 }, [4] = { Common = 21.677, Uncommon = 74.340, Rare = 3.983 }, [8] = { Common = 17.108, Uncommon = 77.419, Rare = 5.473 } },
	[6] = {
		[2] = { Rare = 29.878, Epic = 36.891, Legendary = 32.410, Mythic = 0.741, Secret = 0.079 },
		[4] = { Rare = 21.830, Epic = 35.565, Legendary = 41.228, Mythic = 1.244, Secret = 0.133 },
		[8] = { Rare = 15.191, Epic = 32.656, Legendary = 49.951, Mythic = 1.989, Secret = 0.213 },
	},
}
for zone, byLuck in SHELF do
	for f, want in byLuck do
		local stock = ChanceDetails.ShelfStock(zone, f)
		local ok, why, n = true, "", 0
		for id, p in want do
			n += 1
			if not near(percentOf(stock, id), p, 6e-4) then
				ok, why = false, string.format("%s %.4f pour %.3f", id, percentOf(stock, id), p)
			end
		end
		check(ok and #stock == n, `rayon zone {zone}, Server ×{f} = étude {why}`)
	end
	local base = ChanceDetails.ShelfStock(zone, nil)
	local same = true
	for id, w in ShelfBoxes.ZoneOdds[zone] do
		same = same and (w <= 0 or near(percentOf(base, id), w, 1e-9))
	end
	check(same, `rayon zone {zone} sans Server Luck = ZoneOdds`)
end

---------------------------------------------------------------- 3. rareté : S-profils.csv, colonne meilleure_rarete_pct
print("  3. rareté de l'objet par colis (S-profils.csv)")
local PROFILES = {
	none = { parts = {}, shelf = nil },
	luck3 = { parts = { Personal = 3 }, shelf = nil },
	server8 = { parts = { Server = 8 }, shelf = 8 },
	cumul = { parts = { Personal = 6, Server = 8 }, shelf = 8 },
}
local BEST = { -- [profil][réussites][zone] = { colis = % d'objets de la meilleure rareté de la zone ; rayon = un colis au hasard }
	none = {
		[0] = { [1] = { rayon = 2.5391, Common = 0.5020, Uncommon = 68.4061 }, [3] = { rayon = 1.5625, Common = 0.0050, Uncommon = 0.5271, Rare = 60.9097 }, [6] = { rayon = 0.0291, Legendary = 0.0054, Mythic = 0.4598, Secret = 57.3522 } },
		[4] = { [1] = { rayon = 3.0183, Common = 0.8338, Uncommon = 73.6510 }, [3] = { rayon = 1.9509, Common = 0.0083, Uncommon = 0.9419, Rare = 66.7951 }, [6] = { rayon = 0.0345, Legendary = 0.0098, Mythic = 0.8417, Secret = 63.4518 } },
	},
	luck3 = {
		[0] = { [1] = { rayon = 3.8146, Common = 1.4909, Uncommon = 78.9482 }, [3] = { rayon = 2.6352, Common = 0.0149, Uncommon = 1.8016, Rare = 72.9646 }, [6] = { rayon = 0.0431, Legendary = 0.0191, Mythic = 1.6508, Secret = 69.9631 } },
		[4] = { [1] = { rayon = 4.8730, Common = 2.4604, Uncommon = 82.8810 }, [3] = { rayon = 3.5837, Common = 0.0246, Uncommon = 3.1102, Rare = 77.6995 }, [6] = { rayon = 0.0542, Legendary = 0.0335, Mythic = 2.9052, Secret = 75.0439 } },
	},
	server8 = {
		[0] = { [1] = { rayon = 9.3248, Common = 3.8794, Uncommon = 85.9630 }, [3] = { rayon = 8.3828, Common = 0.0388, Uncommon = 5.0576, Rare = 81.5062 }, [6] = { rayon = 0.2918, Legendary = 0.0550, Mythic = 4.7977, Secret = 79.1824 } },
		[4] = { [1] = { rayon = 11.7736, Common = 6.3027, Uncommon = 88.7717 }, [3] = { rayon = 11.1674, Common = 0.0630, Uncommon = 8.3985, Rare = 85.0516 }, [6] = { rayon = 0.3841, Legendary = 0.0923, Mythic = 8.0826, Secret = 83.0809 } },
	},
	cumul = {
		[0] = { [1] = { rayon = 24.4211 }, [3] = { rayon = 25.0531 }, [6] = { rayon = 0.8446 } },
		[4] = { [1] = { rayon = 33.1552 }, [3] = { rayon = 33.8605 }, [6] = { rayon = 1.1371 } },
	},
}
local function partsWith(parts, picks)
	local p = table.clone(parts)
	p.Picks = picks
	return p
end
for name, byPicks in BEST do
	local profile = PROFILES[name]
	for picks, byZone in byPicks do
		for zone, want in byZone do
			local parts = partsWith(profile.parts, picks)
			for box, p in want do
				if box ~= "rayon" then
					local got = percentOf(ChanceDetails.Box(zone, box, parts).Rarities, TOP[zone])
					check(near(got, p, 6e-5), string.format("%s %d/4 zone %d colis %s : %s %.4f %% (étude %.4f)", name, picks, zone, box, TOP[zone], got, p))
				end
			end
			local mix = 0
			for _, line in ChanceDetails.ShelfStock(zone, profile.shelf) do
				mix += line.Percent / 100 * percentOf(ChanceDetails.Box(zone, line.Id, parts).Rarities, TOP[zone])
			end
			check(near(mix, want.rayon, 6e-5), string.format("%s %d/4 zone %d, un colis au hasard du rayon : %s %.4f %% (étude %.4f)", name, picks, zone, TOP[zone], mix, want.rayon))
		end
	end
end
-- Sans la compétence (Picks absent) = 0/4, exactement ; même tirage deux fois de suite (plus de ×N).
for _, zone in { 1, 3, 6 } do
	for box in ShelfBoxes.ZoneOdds[zone] do
		local a, b, c = ChanceDetails.Box(zone, box, {}), ChanceDetails.Box(zone, box, { Picks = 0 }), ChanceDetails.Box(zone, box, {})
		local same = #a.Rarities == #b.Rarities
		for i, line in a.Rarities do
			same = same and b.Rarities[i].Id == line.Id and b.Rarities[i].Percent == line.Percent and c.Rarities[i].Percent == line.Percent
		end
		check(same, `zone {zone} colis {box} : sans compétence = 0/4, et deux calculs identiques`)
	end
end
-- Chaque réussite monte la part de la meilleure rareté (meilleur colis de la zone 3) ; aucune rareté hors de la zone.
do
	local last = -1
	for picks = 0, 4 do
		local box = ChanceDetails.Box(3, "Rare", { Picks = picks })
		local got = percentOf(box.Rarities, "Rare")
		check(got > last, `colis Rare zone 3 : {picks}/4 monte la part de Rare ({got})`)
		last = got
		check(#box.Rarities == 3, `colis Rare zone 3 à {picks}/4 : seulement les 3 raretés de la zone`)
	end
end

---------------------------------------------------------------- 4. poids : S-profils.csv, colonnes ge250kg / ge1t / ge10t
print("  4. poids (S-profils.csv)")
local Weight = loadNode(cfg.Weight)
local WEIGHTS = { -- { profil, réussites, ≥ 250 kg, ≥ 1 t, ≥ 10 t } en %
	{ "none", 0, 5.702, 2.181, 0.2486 }, { "none", 4, 6.394, 2.544, 0.3047 },
	{ "luck3", 0, 10.008, 4.622, 0.6670 }, { "luck3", 4, 11.209, 5.366, 0.8106 },
	{ "server8", 0, 16.365, 8.793, 1.5439 }, { "server8", 4, 18.245, 10.121, 1.8546 },
	{ "cumul", 0, 36.720, 24.790, 6.0036 }, { "cumul", 4, 40.036, 27.680, 6.9538 },
}
for _, w in WEIGHTS do
	local parts = partsWith(PROFILES[w[1]].parts, w[2])
	local lines = ChanceDetails.Weights(parts)
	local total = 0
	for _, line in lines do
		total += line.Percent
	end
	check(#lines == 5 and near(total, 100, 1e-9), `{w[1]} {w[2]}/4 : 5 classes de poids, somme 100 %`)
	check(near(100 - percentOf(lines, "Normal"), w[3], 6e-4), string.format("%s %d/4 : 250 kg et plus %.4f %% (étude %.3f)", w[1], w[2], 100 - percentOf(lines, "Normal"), w[3]))
	-- Les paliers du vrai tirage (ItemWeight.TierChances à la Luck de poids) : 1 t et plus, 10 t et plus.
	local tiers = ItemWeight.TierChances(LuckP3.WeightLuck(ChanceDetails.P3Lucks(parts).Weight))
	local t1, t10 = 0, 0
	for index, tier in Weight.Tiers do
		if tier.Min >= 1000 then
			t1 += tiers[index]
		end
		if tier.Min >= 10000 then
			t10 += tiers[index]
		end
	end
	check(near(t1, w[4], 6e-4), string.format("%s %d/4 : 1 t et plus %.4f %% (étude %.3f)", w[1], w[2], t1, w[4]))
	check(near(t10, w[5], 6e-5), string.format("%s %d/4 : 10 t et plus %.5f %% (étude %.4f)", w[1], w[2], t10, w[5]))
end

---------------------------------------------------------------- 5. mutations : S-mutations.csv
print("  5. mutations (S-mutations.csv)")
local EFFECT_IDS = { "None", "Shiny", "Gold", "Neon", "Diamond", "Glitch", "Hacked", "Rainbow" }
local MUT = { -- { libellé, parts, réussites, aucune, Shiny, Gold, Neon, Diamond, Glitch, Hacked, Rainbow } en %
	{ "sans boost", {}, 0, 89.164, 4.891, 2.324, 1.472, 1.049, 0.665, 0.316, 0.120 },
	{ "sans boost", {}, 1, 88.250, 5.202, 2.510, 1.615, 1.169, 0.752, 0.363, 0.140 },
	{ "sans boost", {}, 2, 87.391, 5.488, 2.683, 1.749, 1.283, 0.837, 0.409, 0.160 },
	{ "sans boost", {}, 3, 86.577, 5.752, 2.846, 1.877, 1.393, 0.919, 0.455, 0.180 },
	{ "sans boost", {}, 4, 85.800, 6.000, 3.000, 2.000, 1.500, 1.000, 0.500, 0.200 },
	{ "×2 Luck permanent", { Personal = 2 }, 4, 82.881, 6.892, 3.568, 2.462, 1.912, 1.320, 0.683, 0.283 },
	{ "×3 Luck", { Personal = 3 }, 0, 85.504, 6.093, 3.058, 2.047, 1.541, 1.031, 0.518, 0.208 },
	{ "×3 Luck", { Personal = 3 }, 4, 80.875, 7.474, 3.948, 2.781, 2.203, 1.552, 0.820, 0.346 },
	{ "Server ×2", { Server = 2 }, 4, 82.881, 6.892, 3.568, 2.462, 1.912, 1.320, 0.683, 0.283 },
	{ "Server ×4", { Server = 4 }, 0, 84.338, 6.454, 3.286, 2.231, 1.704, 1.157, 0.589, 0.240 },
	{ "Server ×8", { Server = 8 }, 0, 81.088, 7.414, 3.908, 2.747, 2.172, 1.527, 0.805, 0.339 },
	{ "Server ×8", { Server = 8 }, 4, 74.885, 9.094, 5.045, 3.732, 3.106, 2.297, 1.275, 0.566 },
	{ "×3 + Server ×8", { Personal = 3, Server = 8 }, 4, 65.645, 11.329, 6.640, 5.189, 4.562, 3.565, 2.090, 0.980 },
	{ "cumul ×48", { Personal = 6, Server = 8 }, 0, 68.746, 10.609, 6.117, 4.702, 4.067, 3.126, 1.802, 0.831 },
	{ "cumul ×48", { Personal = 6, Server = 8 }, 4, 57.942, 13.014, 7.896, 6.389, 5.815, 4.704, 2.854, 1.386 },
	{ "cumul + événement (plafond ×50)", { Personal = 6, Server = 8, Event = 3 }, 4, 57.433, 13.120, 7.977, 6.467, 5.898, 4.782, 2.907, 1.414 },
	{ "événement ×3 seul", { Event = 3 }, 4, 80.875, 7.474, 3.948, 2.781, 2.203, 1.552, 0.820, 0.346 },
}
for _, m in MUT do
	local lines = ChanceDetails.Mutations(partsWith(m[2], m[3]))
	local ok, why, total = #lines == 8, "", 0
	for index, id in EFFECT_IDS do
		local got = percentOf(lines, id)
		total += got
		if not near(got, m[3 + index], 6e-4) then
			ok, why = false, string.format("%s %.4f pour %.3f", id, got, m[3 + index])
		end
	end
	check(ok and near(total, 100, 1e-9), `mutations {m[1]} {m[3]}/4 = étude {why}`)
end

---------------------------------------------------------------- 6. le VRAI tirage du serveur = la vue
print("  6. tirage du serveur (StoreHeistService) contre la vue")
local function grab(src, pattern)
	local body = string.match(src, pattern)
	assert(body, "introuvable : " .. pattern)
	return body
end
local chunk = table.concat({
	grab(HEIST, "(local function drawRarity%(.-\nend\n)"),
	grab(HEIST, "(local function drawItem%(.-\nend\n)"), grab(HEIST, "(local function drawMutation%(.-\nend\n)"),
	grab(HEIST, "(local function drawItemNear%(.-\nend\n)"),
	grab(HEIST, "(local function itemRarityWeights%(.-\nend\n)"), grab(HEIST, "(local function drawItemRarity%(.-\nend\n)"),
	grab(HEIST, "(local function drawItemIn%(.-\nend\n)"), grab(HEIST, "(local function drawShelfContent%(.-\nend\n)"),
}, "\n") .. "\nreturn drawRarity, drawShelfContent"
local fn = assert(loadstring(chunk, "StoreHeistService (extrait)"))
math.randomseed(20261218)
local random = { NextNumber = function() return math.random() end, NextInteger = function(_, a, b) return math.random(a, b) end }
local ATTRS = { PaidRandomItems = "allowed" }
local player = { GetAttribute = function(_, k) return ATTRS[k] end, UserId = 1, Name = "Ada" }
setfenv(fn, setmetatable({
	Items = Items, Rarities = Rarities, ShelfBoxes = ShelfBoxes, ShelfOpen = ShelfOpen, Zones = Zones, OpenLuck = OpenLuck,
	random = random, warnOnce = function() end, Mutations = Mutations, ItemWeight = ItemWeight,
	Workspace = FAKES.workspace,
}, { __index = _G }))
local drawRarity, drawShelfContent = fn()
-- Composition écrite dans startReveal : base = total des boosts (les parts du serveur), Luck = coefficients × base selon
-- les réussites de la série (aucune sans série), les trois tirages par la règle P3, chance imposée du tuto exclue.
check(inReveal("local p3Rule: any = StoreHeistService.LuckP3()") ~= nil and inReveal("luck = p3Rule.Boosts({") ~= nil, "startReveal : chance de l'ouverture = LuckP3.Boosts quand l'interrupteur est allumé")
check(inReveal("Personal = OpenLuck.PersonalFactorOf(player),\n\t\t\tServer = OpenLuck.ServerLuckFor(player),\n\t\t\tSkill = OpenLuck.SkillFactorOf(player),") ~= nil and inReveal("Gift = OpenLuck.GiftFactorOf(player),\n\t\t})\n\tend") ~= nil, "startReveal : boosts lus comme la vue (PartsOf) : Personal, Server (règle du compte), Skill, Event, Gift")
check(inReveal("\telseif p3Rule ~= nil and not luckForced then") ~= nil, "startReveal : tirage P3 sauf chance imposée par le tuto")
check(inReveal("local x = p3Rule.Lucks(if picked ~= nil then picked.Base else luck, if picked ~= nil then picked.Hits else 0)") ~= nil, "startReveal : Luck = coefficients(réussites de la série, 0 sans série) × base d'avant le crochetage")
check(inReveal("drawShelfContent(box.Rarity, store.Zone, luck, nil, nil, nil, nil, player, nil, { Rule = p3Rule, Rarity = x.Rarity, Mutation = x.Mutation })") ~= nil, "startReveal : rareté et mutation tirées avec les Luck de rareté et de mutation")
check(inReveal("local weight = rollWeight(p3Rule.WeightLuck(x.Weight))") ~= nil, "startReveal : poids tiré avec la Luck de poids")
check(string.find(HEIST, "odds = OpenLuck.ShelfOdds(odds, Rarities.List, serverLuck)", 1, true) ~= nil, "drawRarity : rayons par OpenLuck.ShelfOdds")
local megaAt = inReveal("pcall(StoreHeistService.AdminLuckBoost :: any, player)")
check(megaAt ~= nil and megaAt > (inReveal("luck = p3Rule.Boosts({") or math.huge), "startReveal : méga tirage multiplié après le total des boosts (comme la vue)")

local N = 200000
local function drawCase(label, zone, box, parts, picks)
	ATTR.ServerLuck = parts.Server
	local lucks = LuckP3.Lucks(LuckP3.Boosts({ Personal = parts.Personal, Server = parts.Server, Skill = 1, Event = parts.Event, Gift = nil }), picks)
	local p3 = { Rule = LuckP3, Rarity = lucks.Rarity, Mutation = lucks.Mutation }
	local rarities, effects, heavy = {}, {}, 0
	for _ = 1, N do
		local content = drawShelfContent(box, zone, 1, nil, nil, nil, nil, player, nil, p3)
		rarities[content.Rarity] = (rarities[content.Rarity] or 0) + 1
		local effect = if content.Mutation then content.Mutation.Effect else "None"
		effects[effect] = (effects[effect] or 0) + 1
		if ItemWeight.Roll(random, LuckP3.WeightLuck(lucks.Weight)) >= 250 then
			heavy += 1
		end
	end
	local view = partsWith(parts, picks)
	local worst = 0
	for _, line in ChanceDetails.Box(zone, box, view).Rarities do
		worst = math.max(worst, math.abs(100 * (rarities[line.Id] or 0) / N - line.Percent))
	end
	check(worst < 0.45, string.format("%s : raretés tirées = vue (écart max %.3f point sur %d tirages)", label, worst, N))
	worst = 0
	for _, line in ChanceDetails.Mutations(view) do
		worst = math.max(worst, math.abs(100 * (effects[line.Id] or 0) / N - line.Percent))
	end
	check(worst < 0.45, string.format("%s : mutations tirées = vue (écart max %.3f point)", label, worst))
	local wantHeavy = 100 - percentOf(ChanceDetails.Weights(view), "Normal")
	check(math.abs(100 * heavy / N - wantHeavy) < 0.35, string.format("%s : poids tirés de 250 kg et plus %.3f %% = vue %.3f %%", label, 100 * heavy / N, wantHeavy))
	ATTR.ServerLuck = nil
end
drawCase("zone 3, colis Peu commun, sans boost, 0/4", 3, "Uncommon", {}, 0)
drawCase("zone 3, colis Rare, ×3 Luck, 4/4", 3, "Rare", { Personal = 3 }, 4)
drawCase("zone 6, colis Légendaire, Server ×8, 2/4", 6, "Legendary", { Server = 8 }, 2)
drawCase("zone 1, colis Commun, cumul ×48, 4/4", 1, "Common", { Personal = 6, Server = 8 }, 4)
-- Compte restreint : la Server Luck ne pèse pas sur lui (OpenLuck.ServerLuckFor), dans la règle des mutations non plus.
ATTRS.PaidRandomItems = "restricted"
ATTR.ServerLuck = 8
check(OpenLuck.ServerLuckFor(player) == nil and boosts(OpenLuck.PersonalFactorOf(player), OpenLuck.ServerLuckFor(player), nil, nil) == 1, "compte restreint : aucun boost payant dans le total")
ATTRS.PaidRandomItems = "allowed"
-- Rayons : drawRarity tire selon la vue (ShelfStock) sous Server ×8, zone 6.
do
	local counts = {}
	for _ = 1, N do
		local r = drawRarity(6)
		counts[r] = (counts[r] or 0) + 1
	end
	local worst = 0
	for _, line in ChanceDetails.ShelfStock(6, 8) do
		worst = math.max(worst, math.abs(100 * (counts[line.Id] or 0) / N - line.Percent))
	end
	check(worst < 0.45 and (counts.Rare or 0) > 0, string.format("rayon zone 6 Server ×8 : colis tirés = vue (écart max %.3f point), la plus basse reste en rayon", worst))
	ATTR.ServerLuck = nil
end

---------------------------------------------------------------- 7. vue d'achat, cote, caisse
print("  7. vue d'achat, cote « 1 IN N », caisse exclusive")
for _, key in { "Luck3", "ServerLuck2", "ServerLuck8", "DoubleLuck" } do
	local view = ChanceDetails.ForOffer(key, { Lockpick = true, PassBuy = 2 }, 3, 2)
	if ChanceDetails.OfferKind(key) == nil then
		check(key == "DoubleLuck" and not ChanceDetails.ConformOn(), `{key} : pas de vue seulement si OddsConform est coupé`)
		continue
	end
	local okRows = view ~= nil and view.Mutations ~= nil and view.Weights ~= nil and #view.Mutations == 8 and #view.Weights == 5
	local up = okRows
	if okRows then
		up = lineOf(view.Mutations, "Rainbow").After > lineOf(view.Mutations, "Rainbow").Now and lineOf(view.Weights, "Normal").After < lineOf(view.Weights, "Normal").Now
	end
	check(okRows and up, `vue d'achat {key} : mutations et poids, Now et After (After meilleur : Rainbow monte, poids normal baisse)`)
	if okRows then
		local sumNow, sumAfter = 0, 0
		for _, row in view.Mutations do
			sumNow += row.Now
			sumAfter += row.After
		end
		check(near(sumNow, 100, 1e-9) and near(sumAfter, 100, 1e-9), `vue d'achat {key} : mutations, somme 100 % par colonne`)
		check(view.Picks == 2 and view.PickSteps == 4, `vue d'achat {key} : résultat du crochetage choisi (2/4)`)
	end
end
-- Vue ×3 Luck à 4/4 = les littéraux de l'étude (colis Rare de la zone 3 : 66,7951 → 77,6995 % de Rare).
do
	local view = ChanceDetails.ForOffer("Luck3", { Lockpick = true }, 3, 4)
	local row = nil
	for _, box in view.Boxes do
		if box.Box == "Rare" then
			row = lineOf(box.Rarities, "Rare")
		end
	end
	check(row ~= nil and near(row.Now, 66.7951, 6e-5) and near(row.After, 77.6995, 6e-5), "vue ×3 Luck, 4/4, colis Rare zone 3 : Now 66,7951 %, After 77,6995 %")
	local shelf = ChanceDetails.ForOffer("ServerLuck8", {}, 3).Shelf
	local common = lineOf(shelf, "Common")
	check(common ~= nil and near(common.Now, 33, 1e-9) and near(common.After, 17.108, 6e-4), "vue Server ×8, rayon zone 3 : Commun 33 % → 17,108 % (jamais vidé)")
end
-- Cote : chance exacte au tirage de référence (4/4 sans boost). Snow Globe, Peu commun de la zone 3, sans mutation ni taille :
-- un colis au hasard du rayon (S-objets.csv : 13,8157 %) × poids sous 250 kg (100 − 6,394) × aucune mutation (85,8).
do
	local globe = nil
	for _, item in Items.ByZone[3].Uncommon do
		if item.DisplayName == "Snow Globe" then
			globe = item
		end
	end
	local chance = globe and ItemOdds.Chance(globe.Id, nil)
	local want = 0.138157 * (1 - 0.06394) * 0.858
	check(chance ~= nil and math.abs(chance / want - 1) < 3e-5, string.format("cote de Snow Globe sans mutation : %.6f pour %.6f", chance or -1, want))
	local rainbow = globe and ItemOdds.Chance(globe.Id, { Effect = "Rainbow" })
	check(rainbow ~= nil and math.abs(rainbow / (0.138157 * (1 - 0.06394) * 0.002) - 1) < 3e-5, "cote de Snow Globe Rainbow : chance naturelle 0,2 % à la référence")
end
-- Caisse exclusive : sa propre règle (OpenLuck.StockOdds), inchangée par P3 (Features.CrateLuck : 30/30/25/10/4/1 à ×1 ;
-- 10/10/50/20/8/2 à ×2 ; 0/0/62,5/25/10/2,5 à ×2,5 et plus).
do
	local function crate(luck)
		local w, total = ChanceDetails.CrateWeights(luck), 0
		for _, x in w do
			total += x
		end
		local out = {}
		for i, x in w do
			out[i] = 100 * x / total
		end
		return out
	end
	local function same(a, b)
		for i, x in b do
			if not near(a[i], x, 1e-9) then
				return false
			end
		end
		return #a == #b
	end
	check(same(crate(1), { 30, 30, 25, 10, 4, 1 }) and same(crate(2), { 10, 10, 50, 20, 8, 2 }) and same(crate(8), { 0, 0, 62.5, 25, 10, 2.5 }), "caisse exclusive : chances publiées (×1, ×2, ×8), la règle K3 ne s'y applique pas")
	check(string.find(SOURCES["shared/ChanceDetails.luau"], "local shifted = OpenLuck.StockOdds(byRarity, Rarities.List, luck)", 1, true) ~= nil, "ChanceDetails.CrateWeights lit OpenLuck.StockOdds (pas la règle des rayons)")
end

print(string.format("%d vérification(s), %d échec(s)", checks, fails))
