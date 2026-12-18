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
if VARIANTE == "depot" then
	-- Le fichier tel quel (décision définitive de Cantin, 18/12) : allumé dans le jeu DEV, éteint en PROD jusqu'à son accord.
	check(string.find(SOURCES["shared/Config/Features.luau"], "\n\tLuckP3 = false,\n\tLuckP3Dev = true,\n", 1, true) ~= nil, "Features : LuckP3 = false (PROD), LuckP3Dev = true (DEV)")
	check(string.find(SOURCES["shared/Config/Features.luau"], "\n\tLockpickSeriesEvent = true,\n\tLockpickSeriesEventDev = true,\n", 1, true) ~= nil, "Features : LockpickSeriesEvent = true, …Dev = true (mesure seule)")
	check(LuckP3.On() == false and ChanceDetails.P3Lucks({}) == nil, "jeu PROD : LuckP3 coupé, la vue est le tirage publié")
	check(near(percentOf(ChanceDetails.Box(3, "Rare", { Personal = 3 }).Rarities, "Rare"), 66.80, 0.006), "jeu PROD : colis Rare zone 3 sous ×3 Luck toujours 66,80 % (publié)")
	local dev = tree(true)
	local devKids = rawget(dev, "kids")
	node("LuckRecal", dev, SOURCES["shared/LuckRecal.luau"])
	node("Lockpick", dev, SOURCES["shared/Lockpick.luau"])
	node("LuckP3", dev, SOURCES["shared/LuckP3.luau"])
	local devDetails = loadNode(devKids.ChanceDetails)
	check(loadNode(devKids.LuckP3).On() == true and devDetails.P3Lucks({}) ~= nil, "jeu DEV : LuckP3 allumé")
	check(near(percentOf(devDetails.Box(3, "Rare", { Personal = 3, Picks = 4 }).Rarities, "Rare"), 77.6995, 6e-5), "jeu DEV : colis Rare zone 3 sous ×3 Luck à 4/4 : 77,6995 % (étude)")
	print(string.format("%d vérification(s), %d échec(s)", checks, fails))
	return
end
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
check(boosts(3, 8, nil, nil) == 24 and boosts(6, 8, nil, nil) == 48, "multiplication intégrale (×3 + Server ×8 = ×24 ; ×2 × ×3 × ×8 = ×48)")
check(boosts(6, 8, 3, nil) == 144 and boosts(6, 8, 3, 2) == 288, "aucun plafond : cumul + événement ×3 = ×144 ; avec le cadeau du groupe ×2 : ×288")
check(Rules.BoostCap == nil and Rules.MutationLuckCap == nil, "Config/LuckP3 : ni plafond des boosts ni plafond de la Luck des mutations")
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
local BOOSTS_LINE = 'luck = OpenLuck.P3Boosts(p3Rule, player, if config.EventLuck then Workspace:GetAttribute("LiveEventShelfLuck") else Workspace:GetAttribute("AdminAbuseShelfLuck"))'
check(inReveal("local p3Rule: any = StoreHeistService.LuckP3()") ~= nil and inReveal(BOOSTS_LINE) ~= nil, "startReveal : chance de l'ouverture = OpenLuck.P3Boosts (même bonus d'événement que le tirage publié) quand l'interrupteur est allumé")
-- OpenLuck.P3Boosts lit les mêmes bonus que la vue (PartsOf) : joué sur un faux joueur.
do
	local attrs = { PaidRandomItems = "allowed", PersonalLuck = 3, PersonalLuckEndsAt = 5000, PassDoubleLuck = true, GiftLuck = 2, GiftLuckEndsAt = 5000 }
	local someone = { GetAttribute = function(_, k) return attrs[k] end }
	ATTR.ServerLuck = 8
	check(OpenLuck.P3Boosts(LuckP3, someone, 3) == 288 and OpenLuck.P3Boosts(LuckP3, someone, nil) == 96, "OpenLuck.P3Boosts : dose ×3 × gamepass ×2 × Server ×8 × cadeau ×2 = ×96 ; avec l'événement ×3 : ×288")
	local parts = ChanceDetails.PartsOf(someone)
	parts.Event = 3
	check(near(ChanceDetails.P3Lucks(parts).Rarity, 0.6 * 288, 1e-9), "la vue (PartsOf puis P3Lucks) lit le même total : 0,6 × 288 à 0/4")
	attrs.PaidRandomItems = "restricted"
	check(OpenLuck.P3Boosts(LuckP3, someone, 3) == 18, "compte restreint : ni gamepass ni Server Luck (dose ×3 × cadeau ×2 × événement ×3 = ×18)")
	ATTR.ServerLuck = nil
end
check(inReveal("\telseif p3Rule ~= nil and not luckForced then") ~= nil, "startReveal : tirage P3 sauf chance imposée par le tuto")
check(inReveal("local x = p3Rule.Lucks(if picked ~= nil then picked.Base else luck, if picked ~= nil then picked.Hits else 0)") ~= nil, "startReveal : Luck = coefficients(réussites de la série, 0 sans série) × base d'avant le crochetage")
check(inReveal("drawShelfContent(box.Rarity, store.Zone, luck, nil, nil, nil, nil, player, nil, { Rule = p3Rule, Rarity = x.Rarity, Mutation = x.Mutation })") ~= nil, "startReveal : rareté et mutation tirées avec les Luck de rareté et de mutation")
check(inReveal("local weight = rollWeight(p3Rule.WeightLuck(x.Weight))") ~= nil, "startReveal : poids tiré avec la Luck de poids")
check(string.find(HEIST, "odds = OpenLuck.ShelfOdds(odds, Rarities.List, serverLuck)", 1, true) ~= nil, "drawRarity : rayons par OpenLuck.ShelfOdds")
local megaAt = inReveal("pcall(StoreHeistService.AdminLuckBoost :: any, player)")
check(megaAt ~= nil and megaAt > (inReveal(BOOSTS_LINE) or math.huge), "startReveal : méga tirage multiplié après le total des boosts (comme la vue)")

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
-- Caisse exclusive (décision définitive : aucun ancien plafond ne neutralise un boost). Jusqu'à ×2,5 : les chances publiées
-- (Features.CrateLuck : 30/30/25/10/4/1 à ×1 ; 10/10/50/20/8/2 à ×2 ; 0/0/62,5/25/10/2,5 à ×2,5). Au-delà, plus de
-- saturation : la règle continue sur la rareté suivante. Attentes calculées à la main (Épique 60, Légendaire 25, Mythique
-- 10, Secret 4, Divin 1) : ×3 : Légendaire 62,5 − 7,5 ; ×8 : Mythique 60 ; ×16 ; ×24 ; ×48 ; ×100 et plus : Divin seul.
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
		return out, total
	end
	local CRATE = {
		{ 1, { 30, 30, 25, 10, 4, 1 } }, { 2, { 10, 10, 50, 20, 8, 2 } }, { 2.5, { 0, 0, 62.5, 25, 10, 2.5 } },
		{ 3, { 0, 0, 55, 30, 12, 3 } }, { 8, { 0, 0, 0, 60, 32, 8 } }, { 16, { 0, 0, 0, 20, 64, 16 } },
		{ 24, { 0, 0, 0, 0, 76, 24 } }, { 48, { 0, 0, 0, 0, 52, 48 } }, { 96, { 0, 0, 0, 0, 4, 96 } }, { 100, { 0, 0, 0, 0, 0, 100 } }, { 288, { 0, 0, 0, 0, 0, 100 } },
	}
	for _, c in CRATE do
		local got, total = crate(c[1])
		local ok = #got == 6 and near(total, 100, 1e-9)
		for i, x in c[2] do
			ok = ok and near(got[i], x, 1e-9) and got[i] >= 0
		end
		check(ok, string.format("caisse exclusive à ×%s : %s (total des poids %.9f)", tostring(c[1]), table.concat(c[2], " / "), total))
	end
	-- Propriété : la meilleure case ne baisse jamais et monte tant qu'elle n'est pas à 100 % ; les cases du bas ne remontent jamais.
	local last = crate(1)
	local okUp = true
	for _, luck in { 1.5, 2, 2.5, 3, 4, 6, 8, 12, 16, 24, 48, 96, 144 } do
		local got = crate(luck)
		okUp = okUp and (got[6] > last[6] or last[6] >= 100 - 1e-9) and got[1] <= last[1] + 1e-12 and got[1] >= 0
		last = got
	end
	check(okUp, "caisse exclusive : la meilleure case monte à chaque palier de chance (plus de saturation à ×2,5)")
	-- Chance de la caisse : les bonus du joueur multipliés (ni événement ni crochetage), comme les colis.
	check(ChanceDetails.CrateLuck({ Personal = 6, Server = 8, Event = 3, Picks = 0 }) == 48 and ChanceDetails.CrateLuck({ Personal = 3 }) == 3 and ChanceDetails.CrateLuck({}) == 1, "caisse exclusive : chance = bonus multipliés (×2 × ×3 × Server ×8 = ×48), sans événement")
	local texts = ChanceDetails.CrateTexts({ Personal = 6, Server = 8 })
	check(texts ~= nil and texts[5] == "52%" and texts[6] == "48%" and texts[1] == "0%", "caisse exclusive : cases écrites à la chance du joueur (×48 : 52 % et 48 %)")
end

---------------------------------------------------------------- 8. propriétés (décision définitive de Cantin, 18/12)
-- Aucune valeur de la formule ici : seulement ce que Cantin demande de constater. « Mieux » = dominance : pour toute rareté
-- r, la chance d'avoir r OU MIEUX ne baisse jamais, et monte vraiment pour au moins une.
print("  8. propriétés : chaque hausse de Luck améliore vraiment le tirage, probabilités valides")
local EPS = 1e-10
local LADDER = { -- les multiplicateurs vendus et leurs cumuls, par Luck croissante
	{ 1, {} }, { 2, { Personal = 2 } }, { 3, { Personal = 3 } }, { 8, { Server = 8 } }, { 16, { Personal = 2, Server = 8 } },
	{ 24, { Personal = 3, Server = 8 } }, { 48, { Personal = 6, Server = 8 } }, { 144, { Personal = 6, Server = 8, Event = 3 } },
	{ 288, { Personal = 6, Server = 8, Event = 3, Gift = 2 } }, { 2880, { Personal = 6, Server = 8, Event = 3, Gift = 2, Mega = 10 } },
}
local function valid(lines)
	local total = 0
	for _, line in lines do
		local p = line.Percent
		if type(p) ~= "number" or p ~= p or p < 0 or p > 100 + 1e-9 or p == math.huge then
			return false
		end
		total += p
	end
	return #lines > 0 and math.abs(total - 100) < 1e-9
end
-- Cumul « ordre ou mieux » d'une liste de lignes rangées par `order(id)` croissant = meilleur.
local function tails(lines, order)
	local sorted = table.clone(lines)
	table.sort(sorted, function(a, b)
		return order(a.Id) < order(b.Id)
	end)
	local out, acc = {}, 0
	for i = #sorted, 2, -1 do -- la queue qui part de la plus basse vaut toujours 100 : inutile
		acc += sorted[i].Percent
		out[sorted[i].Id] = acc
	end
	return out
end
-- `after` domine `before` : aucune queue en baisse, au moins une en hausse. Rend (jamais en baisse, hausse stricte).
local function dominates(before, after)
	local never, strict = true, false
	for id, p in before do
		local q = after[id] or 0
		if q < p - EPS then
			never = false
		elseif q > p + EPS then
			strict = true
		end
	end
	return never, strict
end
local function rarityOrder(id)
	return Rarities.ById[id].Order
end
local EFFECT_ORDER = { None = 0 }
for index, entry in Mutations.Effects do
	EFFECT_ORDER[entry.Id] = index -- du plus courant au plus rare : le plus rare rapporte le plus
	check(index == 1 or entry.IncomeMultiplier > Mutations.Effects[index - 1].IncomeMultiplier, `mutation {entry.Id} : plus rare et plus payante que la précédente (ordre de la dominance)`)
end
local SIZE_ORDER = { Normal = 0, Huge = 1, Colossal = 2, Titan = 3, Cosmic = 4 }
local function tierTails(parts)
	local tiers = ItemWeight.TierChances(LuckP3.WeightLuck(ChanceDetails.P3Lucks(parts).Weight))
	local out, acc, total = {}, 0, 0
	for index = #tiers, 1, -1 do
		acc += tiers[index]
		total += tiers[index]
		if index > 1 then
			out[index] = acc
		end
		if tiers[index] ~= tiers[index] or tiers[index] < 0 then
			total = 0 / 0
		end
	end
	return out, total
end
local function zoneBoxes(zone)
	local list = {}
	for _, r in Rarities.List do
		if (ShelfBoxes.ZoneOdds[zone][r.Id] or 0) > 0 then
			table.insert(list, r.Id)
		end
	end
	return list
end
local stats = { cases = 0, invalid = 0, luckDown = 0, luckFlat = 0, pickDown = 0, pickFlat = 0, bestFlat = 0 }
local firstBad = ""
local function note(field, label)
	stats[field] += 1
	if firstBad == "" then
		firstBad = label
	end
end
for zone = 1, 6 do
	local boxes = zoneBoxes(zone)
	local best = boxes[#boxes]
	for _, box in boxes do
		for picks = 0, 4 do
			local previous = nil
			for step, rung in LADDER do
				local parts = partsWith(rung[2], picks)
				local view = ChanceDetails.Box(zone, box, parts)
				stats.cases += 1
				if view == nil or not valid(view.Rarities) or not valid(view.Items) then
					note("invalid", `zone {zone} colis {box} ×{rung[1]} {picks}/4 : probabilités invalides`)
				end
				local now = view and tails(view.Rarities, rarityOrder) or {}
				if previous ~= nil then
					local never, strict = dominates(previous, now)
					if not never then
						note("luckDown", `zone {zone} colis {box} {picks}/4 : ×{LADDER[step - 1][1]} → ×{rung[1]} fait baisser une rareté ou mieux`)
					elseif not strict then
						note("luckFlat", `zone {zone} colis {box} {picks}/4 : ×{LADDER[step - 1][1]} → ×{rung[1]} ne change rien`)
					end
					-- Meilleur colis de la zone : sa propre rareté (la meilleure) monte vraiment (moins de déclassements).
					if box == best and not ((now[best] or 0) > (previous[best] or 0) + EPS) then
						note("bestFlat", `zone {zone}, meilleur colis {best} {picks}/4 : ×{LADDER[step - 1][1]} → ×{rung[1]} n'améliore pas la part de {best}`)
					end
				end
				previous = now
			end
		end
		-- Chaque réussite au crochetage, à boosts égaux.
		for _, rung in LADDER do
			local previous = nil
			for picks = 0, 4 do
				local now = tails(ChanceDetails.Box(zone, box, partsWith(rung[2], picks)).Rarities, rarityOrder)
				if previous ~= nil then
					local never, strict = dominates(previous, now)
					if not never then
						note("pickDown", `zone {zone} colis {box} ×{rung[1]} : la réussite {picks} fait baisser une rareté ou mieux`)
					elseif not strict then
						note("pickFlat", `zone {zone} colis {box} ×{rung[1]} : la réussite {picks} ne change rien`)
					end
				end
				previous = now
			end
		end
	end
end
check(stats.cases >= 1000, `{stats.cases} cas (zone × colis × Luck × réussites) contrôlés`)
check(stats.invalid == 0, `probabilités de rareté et d'objet valides partout (≥ 0, total 100 %, ni NaN ni infini), jusqu'à ×2 880 : {stats.invalid} défaut(s) {firstBad}`)
check(stats.luckDown == 0, `P(rareté ≥ r) ne baisse jamais quand la Luck monte : {stats.luckDown} défaut(s) {firstBad}`)
check(stats.luckFlat == 0, `chaque palier de Luck améliore vraiment chaque colis de chaque zone : {stats.luckFlat} palier(s) sans effet {firstBad}`)
check(stats.bestFlat == 0, `le meilleur colis de chaque zone profite de chaque palier de Luck : {stats.bestFlat} défaut(s) {firstBad}`)
check(stats.pickDown == 0 and stats.pickFlat == 0, `chaque réussite au crochetage améliore vraiment chaque colis : {stats.pickDown} baisse(s), {stats.pickFlat} sans effet {firstBad}`)

-- Poids et mutations (les mêmes dans toutes les zones) : par Luck, puis par réussite.
do
	local bad, flat = 0, 0
	local function compare(label, before, after)
		for name, pair in { mutations = { before.m, after.m }, tailles = { before.s, after.s }, paliers = { before.t, after.t } } do
			local never, strict = dominates(pair[1], pair[2])
			if not never then
				bad += 1
				firstBad = if firstBad == "" then `{label} : {name} en baisse` else firstBad
			elseif not strict then
				flat += 1
				firstBad = if firstBad == "" then `{label} : {name} sans effet` else firstBad
			end
		end
		-- Mutation la plus rare, poids de 250 kg et plus, objets mutés : en vraie hausse.
		if not (after.m.Rainbow > before.m.Rainbow + EPS and after.s.Huge > before.s.Huge + EPS and after.m.Shiny > before.m.Shiny + EPS) and before.m.Shiny < 100 - 1e-6 then
			flat += 1
			firstBad = if firstBad == "" then `{label} : Rainbow, 250 kg et plus ou objets mutés sans hausse` else firstBad
		end
	end
	local function snapshot(parts)
		local mutations, weights = ChanceDetails.Mutations(parts), ChanceDetails.Weights(parts)
		local t, total = tierTails(parts)
		if not valid(mutations) or not valid(weights) or math.abs(total - 100) > 1e-9 then
			bad += 1
			firstBad = if firstBad == "" then "mutations ou poids invalides" else firstBad
		end
		return { m = tails(mutations, function(id) return EFFECT_ORDER[id] end), s = tails(weights, function(id) return SIZE_ORDER[id] end), t = t }
	end
	for picks = 0, 4 do
		local previous = nil
		for step, rung in LADDER do
			local now = snapshot(partsWith(rung[2], picks))
			if previous ~= nil then
				compare(`{picks}/4, ×{LADDER[step - 1][1]} → ×{rung[1]}`, previous, now)
			end
			previous = now
		end
	end
	for _, rung in LADDER do
		local previous = nil
		for picks = 0, 4 do
			local now = snapshot(partsWith(rung[2], picks))
			if previous ~= nil then
				compare(`×{rung[1]}, réussite {picks}`, previous, now)
			end
			previous = now
		end
	end
	check(bad == 0, `poids et mutations : jamais en baisse, toujours valides (jusqu'à ×2 880) : {bad} défaut(s) {firstBad}`)
	check(flat == 0, `poids élevés et mutations avantageuses en vraie hausse à chaque palier de Luck et à chaque réussite : {flat} défaut(s) {firstBad}`)
	-- Aucun plafond ne neutralise un boost : ×144 fait mieux que ×100 (ancien garde-fou des mutations) et que ×50.
	local at = function(luck) return percentOf(ChanceDetails.Mutations({ Server = luck, Picks = 4 }), "Rainbow") end
	check(at(144) > at(100) + EPS and at(100) > at(50) + EPS and at(48) < at(50), "mutations : ×50 < ×100 < ×144 (plus de plafond de Luck)")
	check(percentOf(ChanceDetails.Mutations({ Server = 144, Picks = 4 }), "None") > 30, "mutations à ×144 : jamais systématiques (plus de 30 % d'objets sans mutation)")
end

-- Chaque achat compatible de plus = un vrai bénéfice, quel que soit ce que le joueur a déjà (gamepass ×2, dose ×3, Server
-- Luck ×2 / ×4 / ×8, avec ou sans événement ×3) : rareté de chaque colis, poids, mutations ; Server Luck : le rayon aussi.
do
	local states, bad = 0, 0
	local function partsOf(pass, dose, server, event)
		return { Personal = (if pass then 2 else 1) * (if dose then 3 else 1), Server = if server > 1 then server else nil, Event = if event then 3 else nil }
	end
	local function better(label, before, after, serverBefore, serverAfter)
		states += 1
		for picks = 0, 4, 2 do
			local a, b = partsWith(before, picks), partsWith(after, picks)
			local ok = percentOf(ChanceDetails.Mutations(b), "None") < percentOf(ChanceDetails.Mutations(a), "None") - EPS
				and percentOf(ChanceDetails.Weights(b), "Normal") < percentOf(ChanceDetails.Weights(a), "Normal") - EPS
			for zone = 1, 6 do
				for _, box in zoneBoxes(zone) do
					local never, strict = dominates(tails(ChanceDetails.Box(zone, box, a).Rarities, rarityOrder), tails(ChanceDetails.Box(zone, box, b).Rarities, rarityOrder))
					ok = ok and never and strict
				end
				if serverAfter ~= serverBefore then
					local never, strict = dominates(tails(ChanceDetails.ShelfStock(zone, serverBefore), rarityOrder), tails(ChanceDetails.ShelfStock(zone, serverAfter), rarityOrder))
					ok = ok and never and strict and valid(ChanceDetails.ShelfStock(zone, serverAfter)) and percentOf(ChanceDetails.ShelfStock(zone, serverAfter), zoneBoxes(zone)[1]) > 0
				end
			end
			if not ok then
				bad += 1
				firstBad = if firstBad == "" then `{label} à {picks}/4` else firstBad
			end
		end
	end
	for _, event in { false, true } do
		for _, server in { 1, 2, 4, 8 } do
			for _, pass in { false, true } do
				for _, dose in { false, true } do
					local here = partsOf(pass, dose, server, event)
					local name = `{if pass then "×2 " else ""}{if dose then "×3 " else ""}Server ×{server}{if event then " événement" else ""}`
					if not pass then
						better(`{name} + gamepass ×2`, here, partsOf(true, dose, server, event), server, server)
					end
					if not dose then
						better(`{name} + ×3 Luck`, here, partsOf(pass, true, server, event), server, server)
					end
					if server < 8 then
						better(`{name} + Server ×{server * 2}`, here, partsOf(pass, dose, server * 2, event), server, server * 2)
					end
				end
			end
		end
	end
	check(states == 56, `{states} achats ajoutés à un état de boosts contrôlés (56 attendus : 2 événements × (8 gamepass + 8 doses + 12 paliers de Server Luck))`)
	check(bad == 0, `chaque achat compatible de plus améliore vraiment rareté, poids, mutations (et le rayon pour la Server Luck) : {bad} défaut(s) {firstBad}`)
	-- La caisse exclusive aussi : chaque achat de plus monte la meilleure case.
	local function top(parts)
		return ChanceDetails.CratePercents(parts)[6]
	end
	check(top({ Personal = 2 }) > top({}) and top({ Personal = 3 }) > top({ Personal = 2 }) and top({ Personal = 6 }) > top({ Personal = 3 }) and top({ Server = 8 }) > top({ Server = 4 }) and top({ Server = 4 }) > top({ Server = 2 }) and top({ Personal = 6, Server = 8 }) > top({ Personal = 3, Server = 8 }) and top({ Personal = 3, Server = 8 }) > top({ Server = 8 }), "caisse exclusive : chaque achat de plus monte la meilleure case (×2, ×3, ×6, Server ×2 / ×4 / ×8, cumuls)")
end

-- Vue = serveur, EXACTEMENT : les bornes du tirage du serveur (fonctions extraites, hasard remplacé par une valeur posée
-- juste avant et juste après chaque borne) tombent sur les pourcentages cumulés de la vue. Toutes zones, tous colis.
do
	local forced = 0
	local exact = { NextNumber = function() return forced end, NextInteger = function(_, a) return a end }
	local exactFn = assert(loadstring(chunk, "StoreHeistService (extrait, bornes)"))
	setfenv(exactFn, setmetatable({
		Items = Items, Rarities = Rarities, ShelfBoxes = ShelfBoxes, ShelfOpen = ShelfOpen, Zones = Zones, OpenLuck = OpenLuck,
		random = exact, warnOnce = function() end, Mutations = Mutations, ItemWeight = ItemWeight, Workspace = FAKES.workspace,
		drawItemNear = nil,
	}, { __index = _G }))
	local _, drawExact = exactFn()
	local cases, bad = 0, 0
	for zone = 1, 6 do
		for _, box in zoneBoxes(zone) do
			for _, rung in { LADDER[1], LADDER[3], LADDER[4], LADDER[7], LADDER[8] } do
				for picks = 0, 4, 2 do
					local parts = partsWith(rung[2], picks)
					local lucks = ChanceDetails.P3Lucks(parts)
					ATTR.ServerLuck = parts.Server
					local p3 = { Rule = LuckP3, Rarity = lucks.Rarity, Mutation = lucks.Mutation }
					-- raretés : dans l'ordre de Rarities.List, comme drawItemRarity
					local view = ChanceDetails.Box(zone, box, parts).Rarities
					local acc = 0
					for _, r in Rarities.List do
						local p = percentOf(view, r.Id)
						if p > 1e-7 then
							cases += 1
							forced = (acc + p * 0.5) / 100
							local content = drawExact(box, zone, 1, nil, nil, nil, nil, player, nil, p3)
							local inside = content ~= nil and content.Rarity == r.Id
							forced = math.max(acc + 1e-9, 0) / 100
							local low = drawExact(box, zone, 1, nil, nil, nil, nil, player, nil, p3)
							forced = (acc + p - 1e-9) / 100
							local high = drawExact(box, zone, 1, nil, nil, nil, nil, player, nil, p3)
							if not (inside and low and low.Rarity == r.Id and high and high.Rarity == r.Id) then
								bad += 1
								firstBad = if firstBad == "" then `zone {zone} colis {box} ×{rung[1]} {picks}/4 rareté {r.Id}` else firstBad
							end
							acc += p
						end
					end
					-- mutations : dans l'ordre de Mutations.Effects, puis aucune (le même nombre tiré sert à la rareté : on
					-- lit donc la règle du serveur directement, LuckP3.RollEffect, avec la Server Luck de l'ouvreur)
					acc = 0
					local lines = ChanceDetails.Mutations(parts)
					for _, entry in Mutations.Effects do
						local p = percentOf(lines, entry.Id)
						cases += 1
						forced = (acc + 1e-9) / 100
						local low = LuckP3.RollEffect(exact, lucks.Mutation, OpenLuck.Bought({ Server = OpenLuck.ServerLuckFor(player) }))
						forced = (acc + p - 1e-9) / 100
						local high = LuckP3.RollEffect(exact, lucks.Mutation, OpenLuck.Bought({ Server = OpenLuck.ServerLuckFor(player) }))
						if not (low and low.Effect == entry.Id and high and high.Effect == entry.Id) then
							bad += 1
							firstBad = if firstBad == "" then `×{rung[1]} {picks}/4 mutation {entry.Id}` else firstBad
						end
						acc += p
					end
					forced = (acc + 1e-9) / 100
					if LuckP3.RollEffect(exact, lucks.Mutation, 1) ~= nil then
						bad += 1
					end
				end
			end
		end
	end
	ATTR.ServerLuck = nil
	check(cases > 2000 and bad == 0, `vue = tirage du serveur aux bornes exactes : {cases} bornes, {bad} écart(s) {firstBad}`)
	check(string.find(HEIST, "return p3.Rule.RollEffect(random, p3.Mutation, OpenLuck.Bought({ Server = OpenLuck.ServerLuckFor(opener) }))", 1, true) ~= nil and string.find(HEIST, "return p3.Rule.ContentWeights(boxRarity, p3.Rarity, zone)", 1, true) ~= nil, "serveur : rareté par LuckP3.ContentWeights et mutation par LuckP3.RollEffect (les fonctions de la vue)")
	-- Cotes : finies et positives pour tout objet tirable.
	local odd, seen = 0, 0
	for id in Items.ById do
		local chance = ItemOdds.Chance(id, { Effect = "Rainbow", Size = "Cosmic" })
		if chance ~= nil then
			seen += 1
			if not (chance > 0 and chance <= 1) then
				odd += 1
			end
		end
	end
	check(seen > 50 and odd == 0, `cote « 1 IN N » : une chance entre 0 et 1 pour chaque objet tirable, même Rainbow et Cosmic ({seen} objets)`)
end

---------------------------------------------------------------- 9. mesure du crochetage (LockpickSeries)
print("  9. mesure LockpickSeries")
do
	local DEFS = SOURCES["shared/Net/Definitions.luau"]
	local pressAt = string.find(DEFS, 'Name = "LockpickPress"', 1, true)
	local pressBlock = pressAt and string.sub(DEFS, pressAt, pressAt + 900) or ""
	check(string.find(pressBlock, '{ Name = "device", Kind = "int", Min = 1, Max = 3, Optional = true },', 1, true) ~= nil, "remote LockpickPress : appareil facultatif, entier borné de 1 à 3")
	check(loadNode(cfg.Telemetry).Events.LockpickSeries == "LockpickSeries", "Config/Telemetry.Events.LockpickSeries")
	check(string.find(SOURCES["client/Controllers/LockpickController.luau"], "net.Client.LockpickPress:Fire(current.step, pressedAt, if okDevice then device else nil)", 1, true) ~= nil, "client : l'appareil préféré part avec chaque appui")
	local PICK = SOURCES["server/Services/Reveal/OpenPick.luau"]
	check(string.find(PICK, "if device ~= nil and DEVICES[device] ~= nil then\n\t\tdevices[player] = DEVICES[device]", 1, true) ~= nil and string.find(PICK, 'return devices[player] or "Unknown"', 1, true) ~= nil, "OpenPick : appareil gardé seulement s'il est connu, sinon Unknown")
	check(string.find(HEIST, "pick.Hits = hits\n\t\t\t\tStoreHeistService.Pick.Measure(player, hits, reason, store.Zone)", 1, true) ~= nil, "série finie par ses tests : une mesure, avec ses réussites et sa fin")
	-- La mesure elle-même, jouée : corps de Pick.Measure extrait, faux TelemetryService.
	local body = string.match(HEIST, "\t\tMeasure = (function%(player: Player, hits: number, reason: string, zone: number%).-\n\t\tend),\n")
	check(body ~= nil, "StoreHeistService.Pick.Measure trouvé")
	if body then
		local sent = {}
		local live = true
		local telemetry = { LogEvent = function(who, key, fields, value) table.insert(sent, { who = who, key = key, fields = fields, value = value }) return true end }
		local fn2 = assert(loadstring("return " .. body, "Pick.Measure"))
		setfenv(fn2, setmetatable({
			okLive = true, liveFeatures = { On = function(name) return live and name == "LockpickSeriesEvent" end },
			StoreHeistService = { Pick = { Module = { Device = function() return "Touch" end } } },
			script = { Parent = { FindFirstChild = function(_, name) return if name == "TelemetryService" then "telemetry" else nil end } }, require = function(module) return if module == "telemetry" then telemetry else error("module inconnu") end,
		}, { __index = _G }))
		local measure = fn2()
		local someone = { GetAttribute = function(_, k) return if k == "Skill_BoxLuck" then 3 else nil end }
		measure(someone, 2, "Miss", 3)
		local e = sent[1]
		check(#sent == 1 and e.key == "LockpickSeries" and e.value == 2 and e.who == someone and e.fields[1] == "Level - 3" and e.fields[2] == "Device - Touch" and e.fields[3] == "End - Miss_Z3", "mesure : LockpickSeries, valeur = réussites, champs Level, Device, End_Zone")
		measure(someone, 4, "n'importe quoi", 6)
		check(#sent == 2 and sent[2].fields[3] == "End - Other_Z6" and sent[2].value == 4, "mesure : une fin inconnue est rangée dans Other (jamais un texte libre)")
		live = false
		measure(someone, 1, "Late", 1)
		check(#sent == 2, "interrupteur LockpickSeriesEvent coupé : rien d'envoyé")
	end
end

---------------------------------------------------------------- tableaux pour Cantin (TABLEAU=1)
if TABLEAU then
	local COLS = { { "Sans boost", {} }, { "×2", { Personal = 2 } }, { "×3", { Personal = 3 } }, { "×8", { Server = 8 } }, { "×48", { Personal = 6, Server = 8 } }, { "×144", { Personal = 6, Server = 8, Event = 3 } } }
	local function pct(p)
		if p <= 0 then
			return "0 %"
		end
		local text = if p >= 10 then string.format("%.1f", p) elseif p >= 0.1 then string.format("%.2f", p) elseif p >= 0.001 then string.format("%.4f", p) else string.format("%.6f", p)
		return (string.gsub(text, "%.", ",")) .. " %"
	end
	local function out(text)
		print("T|" .. text)
	end
	local function header(first)
		local names, dashes = { first }, { "---" }
		for _, c in COLS do
			table.insert(names, c[1])
			table.insert(dashes, "---")
		end
		out("| " .. table.concat(names, " | ") .. " |")
		out("| " .. table.concat(dashes, " | ") .. " |")
	end
	local function row(label, get)
		local cells = { label }
		for _, c in COLS do
			table.insert(cells, pct(get(c[2])))
		end
		out("| " .. table.concat(cells, " | ") .. " |")
	end
	local RARITY_FR = { Common = "Commun", Uncommon = "Peu commun", Rare = "Rare", Epic = "Épique", Legendary = "Légendaire", Mythic = "Mythique", Secret = "Secret", Divine = "Divin" }
	local function boxTable(zone, box, picks)
		header("Objet (rareté)")
		local base = ChanceDetails.Box(zone, box, { Picks = picks })
		for _, r in Rarities.List do
			if lineOf(base.Rarities, r.Id) then
				row(`**Toute la rareté {RARITY_FR[r.Id]}**`, function(parts)
					return percentOf(ChanceDetails.Box(zone, box, partsWith(parts, picks)).Rarities, r.Id)
				end)
				for _, line in base.Items do
					if line.Rarity == r.Id then
						row(`{Items.ById[line.Id].DisplayName} ({RARITY_FR[r.Id]})`, function(parts)
							return percentOf(ChanceDetails.Box(zone, box, partsWith(parts, picks)).Items, line.Id)
						end)
					end
				end
			end
		end
	end
	local function sideTable(picks)
		header("Mutation ou poids")
		row("Objets mutés (toute mutation)", function(parts)
			return 100 - percentOf(ChanceDetails.Mutations(partsWith(parts, picks)), "None")
		end)
		for _, entry in Mutations.Effects do
			row(entry.Id, function(parts)
				return percentOf(ChanceDetails.Mutations(partsWith(parts, picks)), entry.Id)
			end)
		end
		row("Poids de 250 kg et plus", function(parts)
			return 100 - percentOf(ChanceDetails.Weights(partsWith(parts, picks)), "Normal")
		end)
		for _, id in { "Huge", "Colossal", "Titan", "Cosmic" } do
			row(`dont {id}`, function(parts)
				return percentOf(ChanceDetails.Weights(partsWith(parts, picks)), id)
			end)
		end
	end
	for _, picks in { 4, 0 } do
		out(`SECTION zone 3, colis Peu commun, {picks}/4`)
		boxTable(3, "Uncommon", picks)
		out(`SECTION zone 3, meilleur colis (Rare), {picks}/4`)
		boxTable(3, "Rare", picks)
		out(`SECTION mutations et poids, {picks}/4`)
		sideTable(picks)
	end
	out("SECTION zone 6, meilleur colis (Secret), 4/4")
	boxTable(6, "Secret", 4)
	out("SECTION rayon zone 3 et zone 6 sous Server Luck")
	out("| Zone, rareté du colis mis en rayon | Sans | Server ×2 | Server ×4 | Server ×8 |")
	out("| --- | --- | --- | --- | --- |")
	for _, zone in { 3, 6 } do
		for _, id in zoneBoxes(zone) do
			local cells = { `Zone {zone}, {RARITY_FR[id]}` }
			for _, f in { 1, 2, 4, 8 } do
				table.insert(cells, pct(percentOf(ChanceDetails.ShelfStock(zone, f), id)))
			end
			out("| " .. table.concat(cells, " | ") .. " |")
		end
	end
	out("SECTION caisse exclusive")
	out("| Case | ×1 | ×2 | ×3 | ×8 | ×48 |")
	out("| --- | --- | --- | --- | --- | --- |")
	for index, itemId in Monetization.Crate.Items do
		local cells = { `{Items.ById[itemId].DisplayName or itemId} ({RARITY_FR[Items.ById[itemId].Rarity]})` }
		for _, parts in { {}, { Personal = 2 }, { Personal = 3 }, { Server = 8 }, { Personal = 6, Server = 8 } } do
			table.insert(cells, pct(ChanceDetails.CratePercents(parts)[index]))
		end
		out("| " .. table.concat(cells, " | ") .. " |")
	end
end

print(string.format("%d vérification(s), %d échec(s)", checks, fails))
