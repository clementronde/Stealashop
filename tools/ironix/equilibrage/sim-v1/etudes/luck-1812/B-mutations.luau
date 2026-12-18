--!nocheck
-- Étude Luck 18/12, partie B (mutations). Lancé par B-mutations.sh (SOURCES, N, OUTDIR fournis).
-- Vrais modules : Config/* (Mutations, Weight, Rarities, ShelfBoxes, ShelfOpen, Items, Formulas, Monetization…),
-- Shared/ItemWeight, LuckRecal, Lockpick, OpenLuck ; extraits de StoreHeistService : drawLuck, drawLuckV2,
-- drawShelfContent (rareté + objet). Les formules de mutation P1, P2, P3 sont les PROPOSITIONS étudiées (pas dans le code).
-- Lecture seule : rien n'est écrit dans src/.

local function csv(name, ...)
	local parts = table.pack(...)
	for i = 1, parts.n do
		local v = parts[i]
		if type(v) == "number" then
			parts[i] = string.format("%.6g", v)
		else
			parts[i] = tostring(v)
		end
	end
	print("CSV|" .. name .. "|" .. table.concat(parts, ";", 1, parts.n))
end

---------------------------------------------------------------- faux arbre de modules (comme le banc chancesvraies)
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
	assert(type(n) == "table" and getmetatable(n) == Node, "require hors du faux arbre")
	return loadNode(n)
end
local shared = node("Shared", nil, nil)
local config = node("Config", shared, nil)
for path, source in SOURCES do
	local name = string.match(path, "^shared/Config/([%w_]+)%.luau$")
	if name then
		node(name, config, source)
	end
end
-- Jeu PROD (IsDev faux) : DEV et PROD ont les mêmes réglages depuis le 17/12.
node("ProductIds", config, { IsDev = false, Pick = function(_, id) return id end, PurchasesDisabled = false })
for _, name in { "ItemWeight", "LuckRecal", "Lockpick", "OpenLuck" } do
	node(name, shared, SOURCES[`shared/{name}.luau`])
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
local ATTR = {}
FAKES.workspace = { GetAttribute = function(_, k) return ATTR[k] end, GetServerTimeNow = function() return 1000 end }

local kids = rawget(shared, "kids")
local cfg = rawget(kids.Config, "kids")
local Mutations = loadNode(cfg.Mutations)
local Weight = loadNode(cfg.Weight)
local Rarities = loadNode(cfg.Rarities)
local ShelfBoxes = loadNode(cfg.ShelfBoxes)
local ShelfOpen = loadNode(cfg.ShelfOpen)
local Items = loadNode(cfg.Items)
local Formulas = loadNode(cfg.Formulas)
local Monetization = loadNode(cfg.Monetization)
local Features = loadNode(cfg.Features)
local ItemWeight = loadNode(kids.ItemWeight)
local OpenLuck = loadNode(kids.OpenLuck)
local LuckRecal = loadNode(kids.LuckRecal)

print(string.format("Config : LuckModelV2 %s, LuckAdditive %s, WeightTail %s, WeightIncomeV2 %s, LuckRecal %s, ShelfStepUp %s, Weight.Tail %s, IncomeExponent %s",
	tostring(OpenLuck.V2), tostring(OpenLuck.Additive), tostring(Features.WeightTail), tostring(Features.WeightIncomeV2),
	tostring(LuckRecal.On()), tostring(ShelfOpen.ShelfStepUp), tostring(Weight.Tail), tostring(Weight.IncomeExponent)))
assert(OpenLuck.V2 and OpenLuck.Additive and Weight.Tail and Weight.IncomeExponent == 1, "Config inattendue : refaire l'étude")

---------------------------------------------------------------- extraits du serveur
local random = { NextNumber = function() return math.random() end, NextInteger = function(_, a, b) return math.random(a, b) end }
local src = SOURCES["server/Services/StoreHeistService.luau"]
local function grab(pattern)
	return (assert(string.match(src, pattern), "introuvable : " .. pattern))
end
local chunk = table.concat({
	grab("(local function drawLuck%(.-\nend\n)"),
	grab("(local lastTableLuck = 1\ndo\n.-\nend\n)"),
	grab("(local function drawLuckV2%(.-\nend\n)"),
	grab("(local function drawItem%(.-\nend\n)"), grab("(local function drawItemNear%(.-\nend\n)"),
	grab("(local function itemRarityWeights%(.-\nend\n)"), grab("(local function drawItemRarity%(.-\nend\n)"),
	grab("(local function drawItemIn%(.-\nend\n)"), grab("(local function drawShelfContent%(.-\nend\n)"),
}, "\n") .. "\nreturn drawLuck, drawLuckV2, drawShelfContent"
local fn = assert(loadstring(chunk, "StoreHeistService (extrait)"))
setfenv(fn, setmetatable({
	Items = Items, Rarities = Rarities, ShelfBoxes = ShelfBoxes, ShelfOpen = ShelfOpen, Zones = loadNode(cfg.Zones),
	OpenLuck = OpenLuck, random = random, warnOnce = function() end, drawMutation = function() return nil end,
	Mutations = Mutations, ItemWeight = ItemWeight, StoreHeistService = { VehicleZoneRarity = function() return false end },
}, { __index = _G }))
local drawLuck, drawLuckV2, drawShelfContent = fn()

---------------------------------------------------------------- 1. inventaire (valeurs lues dans Config/Mutations)
local EFF = {}
local C = {}
local CSUM = 0
for i, e in Mutations.Effects do
	EFF[i] = e
	C[i] = e.Chance
	CSUM += e.Chance
end
local NE = #EFF
print(string.format("\n1. Mutations d'effet : %d, chance totale naturelle %.2f %%", NE, CSUM))
csv("B-inventaire", "famille", "id", "chance_pct", "revenu_x", "echelle", "tiree_par")
for _, e in Mutations.Effects do
	csv("B-inventaire", "Effet", e.Id, e.Chance, e.IncomeMultiplier, e.Scale, "Mutations.Roll (sortie du colis)")
	print(string.format("   %-8s %5.2f %%  ×%-4g  1 sur %.0f", e.Id, e.Chance, e.IncomeMultiplier, 100 / e.Chance))
end
for _, s in Mutations.Sizes do
	local how = if s.Id == "Tiny" or s.Id == "Big" then "plus tirée (vieux profils seulement)" else "étiquette du poids (ItemWeight.SizeMutationFor)"
	csv("B-inventaire", "Taille", s.Id, s.Chance, s.IncomeMultiplier, s.Scale, how)
end
print(string.format("   Tailles par le poids : Huge ≥ %g kg, Colossal ≥ %g, Titan ≥ %g, Cosmic ≥ %g (revenu = poids, pas de ×)",
	Weight.HugeFrom, Weight.ColossalFrom, Weight.TitanFrom, Weight.CosmicFrom))

-- Règle publiée : Mutations.Roll(rng, Server Luck) (vrai module), 400 000 tirages par facteur.
print("\n   Règle publiée (Mutations.Roll × Server Luck de l'ouvreur seule), 400 000 tirages :")
csv("B-publie-serveur", "server_luck", "aucune", "Shiny", "Gold", "Neon", "Diamond", "Glitch", "Hacked", "Rainbow", "total")
for _, s in { 1, 2, 4, 8 } do
	local count, none = {}, 0
	local M = 400000
	for _ = 1, M do
		local m = Mutations.Roll(random, if s > 1 then s else nil)
		if m == nil then
			none += 1
		else
			count[m.Effect] = (count[m.Effect] or 0) + 1
		end
	end
	local row = { s, none / M * 100 }
	for _, e in EFF do
		table.insert(row, (count[e.Id] or 0) / M * 100)
	end
	table.insert(row, 100 - none / M * 100)
	csv("B-publie-serveur", table.unpack(row))
	print(string.format("   Server ×%d : mutation %.2f %% (Rainbow %.3f %%, Hacked %.3f %%)", s, row[#row], row[9], row[8]))
end

-- Tailles par le poids, ancienne référence (×N tiré, moyenne exacte sur LuckTable) et chance ×1 / ×8 / ×42.
local LT, LTW = {}, 0
for _, e in ShelfOpen.LuckTable do
	table.insert(LT, e)
	LTW += e.Weight
end
local function sizeChanceRef(id, mult) -- moyenne exacte sur le ×N de la table, chance = ×N × mult
	local s = 0
	for _, e in LT do
		s += e.Weight / LTW * ItemWeight.SizeChance(id, e.Luck * mult)
	end
	return s
end
csv("B-tailles-poids", "luck", "mode", "Huge", "Colossal", "Titan", "Cosmic")
for _, L in { 0.6, 1, 2, 3, 8, 14, 42, 200 } do
	csv("B-tailles-poids", L, "deterministe", ItemWeight.SizeChance("Huge", L), ItemWeight.SizeChance("Colossal", L), ItemWeight.SizeChance("Titan", L), ItemWeight.SizeChance("Cosmic", L))
	csv("B-tailles-poids", L, "xN_ancien_x_L", sizeChanceRef("Huge", L), sizeChanceRef("Colossal", L), sizeChanceRef("Titan", L), sizeChanceRef("Cosmic", L))
end
print(string.format("   Référence ancienne (×N tiré, sans boost) : Huge %.3f %%, Colossal %.4f %%, Titan %.5f %%, Cosmic %.5f %%",
	sizeChanceRef("Huge", 1), sizeChanceRef("Colossal", 1), sizeChanceRef("Titan", 1), sizeChanceRef("Cosmic", 1)))

---------------------------------------------------------------- 2. formules proposées (chances exactes)
-- Chaque formule rend { p1..p7 } en pour cent (effets dans l'ordre de Config/Mutations), « aucune » = le reste.
-- L = Luck réelle déterministe ; L = 1 : référence (4/4 sans boost) = la table naturelle, exactement.
local Q = {} -- Q[j] = part (0-1) des effets d'indice ≥ j, table naturelle
for j = NE, 1, -1 do
	Q[j] = (Q[j + 1] or 0) + C[j] / 100
end
local FORMULAS = {
	{
		Id = "P0", Name = "Règle publiée étendue (chaque effet × L, pris sur « aucune »)",
		Probs = function(L)
			local out, total = {}, 0
			for i = 1, NE do
				out[i] = C[i] * L
				total += out[i]
			end
			if total > 100 then
				for i = 1, NE do
					out[i] = out[i] / total * 100
				end
			end
			return out
		end,
	},
	{
		Id = "P1", Name = "Exposants par effet : chance × L^e, e = 0,20 (Shiny) à 0,50 (Rainbow)",
		Probs = function(L)
			local out, total = {}, 0
			for i = 1, NE do
				out[i] = C[i] * L ^ (0.20 + 0.05 * (i - 1))
				total += out[i]
			end
			if total > 100 then
				for i = 1, NE do
					out[i] = out[i] / total * 100
				end
			end
			return out
		end,
	},
	{
		Id = "P2", Name = "Total plafonné (logistique, 50 % au plus, pente 0,5) + glissement vers le rare (L^0,6 au Rainbow)",
		Probs = function(L)
			local TMAX, BETA, DELTA = 50, 0.5, 0.6
			local T = TMAX / (1 + (TMAX - CSUM) / CSUM * L ^ -BETA)
			local w, sw = {}, 0
			for i = 1, NE do
				w[i] = C[i] * L ^ (DELTA * (i - 1) / (NE - 1))
				sw += w[i]
			end
			local out = {}
			for i = 1, NE do
				out[i] = T * w[i] / sw
			end
			return out
		end,
	},
	{
		Id = "P3", Name = "Meilleur de n tirages, n = L^0,33 (n fractionnaire)",
		Probs = function(L)
			local n = L ^ 0.33
			local atLeast = {}
			for j = 1, NE do
				atLeast[j] = 1 - (1 - Q[j]) ^ n
			end
			local out = {}
			for j = 1, NE do
				out[j] = (atLeast[j] - (atLeast[j + 1] or 0)) * 100
			end
			return out
		end,
	},
}
local function stats(p)
	local total, em, atLeastDiamond = 0, 0, 0
	for i = 1, NE do
		total += p[i]
		em += p[i] / 100 * EFF[i].IncomeMultiplier
		if i >= 4 then
			atLeastDiamond += p[i]
		end
	end
	em += (100 - total) / 100
	return total, em, atLeastDiamond
end

print("\n2. Formules : % de mutation par catégorie selon la Luck réelle (exact)")
csv("B-mutations-par-luck", "formule", "L", "aucune", "Shiny", "Gold", "Neon", "Diamond", "Glitch", "Hacked", "Rainbow", "total", "diamant_ou_mieux", "esperance_multiplicateur",
	"P_diamant+_5_ouvertures", "P_diamant+_10", "P_diamant+_20", "P_rainbow_20")
local GRID = { 0.4, 0.55, 0.6, 0.7, 0.8, 0.9, 1, 1.5, 2, 3, 4, 6, 8, 10, 14, 20, 28, 42, 84, 100, 200 }
for _, f in FORMULAS do
	for _, L in GRID do
		local p = f.Probs(L)
		local total, em, d = stats(p)
		local row = { f.Id, L, 100 - total }
		for i = 1, NE do
			table.insert(row, p[i])
		end
		for _, v in { total, d, em, (1 - (1 - d / 100) ^ 5) * 100, (1 - (1 - d / 100) ^ 10) * 100, (1 - (1 - d / 100) ^ 20) * 100, (1 - (1 - p[NE] / 100) ^ 20) * 100 } do
			table.insert(row, v)
		end
		csv("B-mutations-par-luck", table.unpack(row))
	end
end
for _, f in FORMULAS do
	print("   " .. f.Id .. " : " .. f.Name)
	for _, L in { 0.6, 1, 2, 3, 8, 14, 42, 200 } do
		local p = f.Probs(L)
		local total, em, d = stats(p)
		print(string.format("     L=%-5g mutation %6.2f %%  Diamond+ %6.3f %%  Rainbow %6.3f %%  E[×] %.3f", L, total, d, p[NE], em))
	end
end

-- Contrôles : L = 1 donne la table naturelle ; dominance stochastique (P(effet ≥ j) jamais en baisse quand L monte) ;
-- espérance jamais en baisse ; plafond du total jusqu'à L = 1000.
print("\n   Contrôles (grille fine L = 0,3 à 1000, 400 points) :")
for _, f in FORMULAS do
	local p1 = f.Probs(1)
	local same = true
	for i = 1, NE do
		if math.abs(p1[i] - C[i]) > 1e-9 then
			same = false
		end
	end
	local okDom, okEm, worst = true, true, nil
	local prevAt, prevEm = nil, nil
	local maxTotal, at200 = 0, 0
	for k = 0, 400 do
		local L = 0.3 * (1000 / 0.3) ^ (k / 400)
		local p = f.Probs(L)
		local at = {}
		local acc = 0
		for j = NE, 1, -1 do
			acc += p[j]
			at[j] = acc
		end
		local total, em = stats(p)
		maxTotal = math.max(maxTotal, total)
		if prevAt then
			for j = 1, NE do
				if at[j] < prevAt[j] - 1e-9 then
					okDom = false
					worst = worst or string.format("L=%.3g effet %s", L, EFF[j].Id)
				end
			end
			if em < prevEm - 1e-12 then
				okEm = false
			end
		end
		prevAt, prevEm = at, em
	end
	at200 = stats(f.Probs(200))
	print(string.format("     %s : L=1 = table naturelle %s ; dominance %s%s ; espérance croissante %s ; total à L=200 %.1f %%, à L=1000 %.1f %%",
		f.Id, if same then "OUI" else "NON", if okDom then "OUI" else "NON", if worst then " (" .. worst .. ")" else "", if okEm then "OUI" else "NON", at200, maxTotal))
	csv("B-controles", f.Id, if same then "L1_naturelle" else "L1_differente", if okDom then "dominance_ok" else "dominance_KO", if okEm then "esperance_ok" else "esperance_KO", at200, maxTotal)
end

---------------------------------------------------------------- 3. crochetage : progression par variante (exact)
print("\n3. Crochetage (Luck réelle = coefficient × boosts) : % de mutation et Diamond+")
csv("B-crochetage", "variante", "reussites", "coef", "boosts", "formule", "total", "diamant_ou_mieux", "rainbow", "esperance_multiplicateur")
local VARIANTS = {
	Douce = { 0.80, 0.85, 0.90, 0.95, 1.00 },
	Moyenne = { 0.60, 0.70, 0.80, 0.90, 1.00 },
	Forte = { 0.40, 0.55, 0.70, 0.85, 1.00 },
	-- Piste « progression par caractéristique » : coefficient Moyenne au carré pour les seules mutations.
	MoyenneCarre = { 0.36, 0.49, 0.64, 0.81, 1.00 },
}
for _, vname in { "Douce", "Moyenne", "Forte", "MoyenneCarre" } do
	for k, coef in VARIANTS[vname] do
		for _, b in { 1, 14 } do
			for _, f in FORMULAS do
				local p = f.Probs(coef * b)
				local total, em, d = stats(p)
				csv("B-crochetage", vname, k - 1, coef, b, f.Id, total, d, p[NE], em)
			end
		end
	end
end
for _, f in FORMULAS do
	local line = {}
	for _, coef in VARIANTS.Moyenne do
		table.insert(line, string.format("%.2f", (stats(f.Probs(coef)))))
	end
	print(string.format("   %s, Moyenne 0/4→4/4, sans boost : %s %%", f.Id, table.concat(line, " → ")))
	line = {}
	for _, coef in VARIANTS.MoyenneCarre do
		table.insert(line, string.format("%.2f", (stats(f.Probs(coef)))))
	end
	print(string.format("   %s, Moyenne² 0/4→4/4, sans boost : %s %%", f.Id, table.concat(line, " → ")))
end

---------------------------------------------------------------- 4. simulation jointe rareté × poids × mutation
-- Rareté + objet : drawShelfContent (vrai serveur) ; poids : ItemWeight.Roll (vrai) ; revenu : Formulas.ItemIncome ×
-- Mutations.IncomeMultiplier (vrais). Colis : rareté tirée dans ShelfBoxes.ZoneOdds[zone] (rayon sans Server Luck sur le stock,
-- pour isoler l'ouverture).
--   « Ancien » : le ×N tiré (LuckTable) sert à la rareté ET au poids (corrélés), mutation naturelle.
--   « Publié » : drawLuckV2 réel (table du ×N déformée par les boosts, bonus additifs, événement), mutation Mutations.Roll(Server).
--   « Proposition » (P1, P2, P3) : provisoire pour la rareté et le poids, en attendant la table déterministe des parties
--     A et C : on garde les MARGES de l'ancienne référence en tirant un ×N INDÉPENDANT pour la rareté et un autre pour le
--     poids (corrélation supprimée, comme avec une table déterministe), × Luck réelle L ; mutation par la formule à L.
local function pickEntry(odds)
	local total = 0
	for _, r in Rarities.List do
		total += odds[r.Id] or 0
	end
	local roll = math.random() * total
	local last
	for _, r in Rarities.List do
		local w = odds[r.Id] or 0
		if w > 0 then
			last = r.Id
			if roll < w then
				return r.Id
			end
			roll -= w
		end
	end
	return last
end
local function drawN()
	local roll = math.random() * LTW
	for _, e in LT do
		if roll < e.Weight then
			return e.Luck
		end
		roll -= e.Weight
	end
	return LT[#LT].Luck
end
-- Espérance EXACTE du facteur de revenu du poids (kg / 10, Weight.IncomeExponent = 1) pour une chance donnée : chances
-- des paliers par ItemWeight.TierChances (vrai), moyenne dans un palier log-uniforme (b − a) / ln(b / a) ; palier
-- « 10 000 kg et plus » (Weight.Tail, Pareto α = TailAlpha) : α / (α − 1) × 10 000. Sert à des moyennes sans le bruit de la
-- queue de Pareto (variance infinie : la moyenne tirée de 100 000 objets varie de ± 25 %).
local tierMean = {}
for t, tier in Weight.Tiers do
	local m
	if tier.Max <= tier.Min and Weight.Tail and tier.Min >= Weight.Max then
		m = Weight.TailAlpha / (Weight.TailAlpha - 1) * Weight.Max
	elseif tier.Max <= tier.Min then
		m = tier.Min
	else
		m = (tier.Max - tier.Min) / math.log(tier.Max / tier.Min)
	end
	tierMean[t] = (m / Weight.Reference) ^ Weight.IncomeExponent
end
local wfCache = {}
local function weightFactor(luck)
	local v = wfCache[luck]
	if v == nil then
		v = 0
		for t, c in ItemWeight.TierChances(luck) do
			v += c / 100 * tierMean[t]
		end
		wfCache[luck] = v
	end
	return v
end
local function weightFactorN(L) -- ×N indépendant × L
	local v = 0
	for _, e in LT do
		v += e.Weight / LTW * weightFactor(e.Luck * L)
	end
	return v
end
local EM_NAT = select(2, (function()
	local p = {}
	for i = 1, NE do
		p[i] = C[i]
	end
	return stats(p)
end)())
local incomeCache = {}
local function baseIncome(itemId)
	local v = incomeCache[itemId]
	if v == nil then
		v = Formulas.ItemIncome(itemId)
		incomeCache[itemId] = v
	end
	return v
end
local function sampler(probs)
	local cum, acc = {}, 0
	for i = 1, NE do
		acc += probs[i] / 100
		cum[i] = acc
	end
	return function()
		local u = math.random()
		for i = 1, NE do
			if u < cum[i] then
				return i
			end
		end
		return 0
	end
end
local function pct(sorted, q)
	local idx = math.clamp(math.floor(q * #sorted + 0.5), 1, #sorted)
	return sorted[idx]
end
local MONEY = Monetization.DoubleLuck
local PLAYER_ATTR = {}
local player = { GetAttribute = function(_, k) return PLAYER_ATTR[k] end, UserId = 1, Name = "Ada" }
local PROFILES = {
	-- L = Luck réelle de la proposition ; pub = boosts du chemin publié (sans crochetage : = ancien sans boost)
	{ Id = "sans_crochetage_ou_0sur4", L = 0.6, pub = nil },
	{ Id = "4sur4_reference", L = 1, pub = {} },
	{ Id = "x2_permanent", L = 2, pub = { Pass = true } },
	{ Id = "x3_temporaire", L = 3, pub = { Personal = 3 } },
	{ Id = "server_x8", L = 8, pub = { Server = 8 } },
	{ Id = "cumul_x2x3_server8", L = 14, pub = { Pass = true, Personal = 3, Server = 8 } },
	{ Id = "cumul_plus_evenement_x3", L = 42, pub = { Pass = true, Personal = 3, Server = 8, Event = 3 } },
	{ Id = "stress_x200", L = 200, pub = nil },
}
local function setPublished(pub)
	table.clear(PLAYER_ATTR)
	table.clear(ATTR)
	PLAYER_ATTR.PaidRandomItems = "allowed"
	if pub.Pass then
		PLAYER_ATTR[MONEY.Attribute] = true
	end
	if pub.Personal then
		PLAYER_ATTR[ShelfOpen.LuckV2.PersonalAttribute] = pub.Personal
		PLAYER_ATTR[ShelfOpen.LuckV2.PersonalEndsAtAttribute] = 5000
	end
	if pub.Server then
		ATTR.ServerLuck = pub.Server
	end
	if pub.Event then
		ATTR.LiveEventShelfLuck = pub.Event
	end
end
local TOP = { [1] = "Uncommon", [2] = "Rare", [3] = "Rare", [4] = "Epic", [5] = "Legendary", [6] = "Mythic" }

print(string.format("\n4. Simulation jointe, %d tirages par zone et par profil (rareté, objet, poids réels)", N))
csv("B-revenus", "zone", "profil", "L", "mode", "moyenne", "mediane", "P10", "P75", "P90", "P99", "P99_9", "max", "part_mutation_pct", "rapport_moyenne_vs_ancien", "moyenne_exacte_poids", "rapport_moyenne_exacte_vs_ancien")
csv("B-jackpots", "zone", "profil", "L", "mode", "P_haute_rarete_zone", "P_poids_2500kg+", "P_poids_50000kg+", "P_effet_hacked+", "P_haute_x_2500kg_x_hacked+", "P_rainbow_x_50000kg", "part_moyenne_top1pct")

local function summarize(zone, prof, L, mode, values, mutated, refMean, exact, refExact)
	table.sort(values)
	local s = 0
	for _, v in values do
		s += v
	end
	local mean = s / #values
	local top = 0
	local cut = math.floor(#values * 0.99)
	for i = cut + 1, #values do
		top += values[i]
	end
	csv("B-revenus", zone, prof, L, mode, mean, pct(values, 0.5), pct(values, 0.1), pct(values, 0.75), pct(values, 0.9), pct(values, 0.99), pct(values, 0.999), values[#values],
		mutated / #values * 100, if refMean then mean / refMean else 1, exact, if refExact then exact / refExact else 1)
	return mean, top / s
end

for zone = 1, 6 do
	local zoneOdds = ShelfBoxes.ZoneOdds[zone]
	local topRarity = TOP[zone]
	-- Ancienne référence (mêmes tirages pour chaque profil de L = 1 : sans boost).
	local refVals, refMut, refMean, refExact = {}, 0, nil, 0
	do
		local nTop, nW2500 = 0, 0
		for i = 1, N do
			local box = pickEntry(zoneOdds)
			local x = drawN()
			local content = drawShelfContent(box, zone, x, nil, nil, nil, nil, nil)
			local kg = ItemWeight.Roll(random, x)
			local m = Mutations.Roll(random)
			if m then
				refMut += 1
			end
			refVals[i] = baseIncome(content.ItemId) * Mutations.IncomeMultiplier(m, kg)
			refExact += baseIncome(content.ItemId) * weightFactor(x) * EM_NAT / N
			if content.Rarity == topRarity then
				nTop += 1
			end
			if kg >= 2500 then
				nW2500 += 1
			end
		end
		local share
		refMean, share = summarize(zone, "4sur4_reference", 1, "ancien", refVals, refMut, nil, refExact, nil)
		local pH = (C[6] + C[7]) / 100
		local pTitan = sizeChanceRef("Titan", 1) + sizeChanceRef("Cosmic", 1)
		csv("B-jackpots", zone, "4sur4_reference", 1, "ancien", nTop / N, nW2500 / N, pTitan / 100, pH, nTop / N * nW2500 / N * pH, C[7] / 100 * pTitan / 100, share)
	end
	for _, prof in PROFILES do
		local L = prof.L
		-- Proposition : marges de l'ancienne référence, ×N indépendants pour rareté et poids, × L.
		local base, kgs = table.create(N), table.create(N)
		local nTop = 0
		for i = 1, N do
			local box = pickEntry(zoneOdds)
			local content = drawShelfContent(box, zone, drawN() * L, nil, nil, nil, nil, nil)
			local kg = ItemWeight.Roll(random, drawN() * L)
			base[i] = baseIncome(content.ItemId)
			kgs[i] = kg
			if content.Rarity == topRarity then
				nTop += 1
			end
		end
		local meanBase = 0
		for i = 1, N do
			meanBase += base[i] / N
		end
		local wfL = weightFactorN(L)
		local nW2500 = 0
		for i = 1, N do
			if kgs[i] >= 2500 then
				nW2500 += 1
			end
		end
		local pTitan = sizeChanceRef("Titan", L) + sizeChanceRef("Cosmic", L)
		for _, f in FORMULAS do
			if f.Id ~= "P0" then
				local probs = f.Probs(L)
				local draw = sampler(probs)
				local vals, mut = table.create(N), 0
				for i = 1, N do
					local e = draw()
					local mult = 1
					if e > 0 then
						mut += 1
						mult = EFF[e].IncomeMultiplier
					end
					vals[i] = base[i] * Mutations.IncomeMultiplier(nil, kgs[i]) * mult
				end
				local _, share = summarize(zone, prof.Id, L, f.Id, vals, mut, refMean, meanBase * wfL * select(2, stats(probs)), refExact)
				local pH = (probs[6] + probs[7]) / 100
				csv("B-jackpots", zone, prof.Id, L, f.Id, nTop / N, nW2500 / N, pTitan / 100, pH, nTop / N * nW2500 / N * pH, probs[7] / 100 * pTitan / 100, share)
			end
		end
		-- Publié : drawLuckV2 réel, même luck pour rareté et poids, mutation × Server Luck seule.
		if prof.pub then
			setPublished(prof.pub)
			local vals, mut = table.create(N), 0
			local nTopP, nW, pubExact = 0, 0, 0
			local emPub = 0
			for i = 1, N do
				local box = pickEntry(zoneOdds)
				drawLuck()
				local luck = drawLuckV2(player, true, ATTR.LiveEventShelfLuck)
				local content = drawShelfContent(box, zone, luck, nil, nil, nil, nil, player)
				local kg = ItemWeight.Roll(random, luck)
				local s = OpenLuck.Bought({ Server = OpenLuck.ServerLuckFor(player) })
				local m = Mutations.Roll(random, if s > 1 then s else nil)
				if m then
					mut += 1
				end
				vals[i] = baseIncome(content.ItemId) * Mutations.IncomeMultiplier(m, kg)
				pubExact += baseIncome(content.ItemId) * weightFactor(luck) / N
				if content.Rarity == topRarity then
					nTopP += 1
				end
				if kg >= 2500 then
					nW += 1
				end
			end
			local sl = prof.pub.Server or 1
			do -- espérance exacte du multiplicateur d'effet de la règle publiée (Server Luck seule)
				local p = {}
				for i = 1, NE do
					p[i] = C[i] * sl
				end
				local tot = CSUM * sl
				if tot > 100 then
					for i = 1, NE do
						p[i] = p[i] / tot * 100
					end
				end
				emPub = select(2, stats(p))
			end
			local _, share = summarize(zone, prof.Id, L, "publie", vals, mut, refMean, pubExact * emPub, refExact)
			local pH = math.min(1, ((C[6] + C[7]) * sl) / math.max(100, CSUM * sl))
			csv("B-jackpots", zone, prof.Id, L, "publie", nTopP / N, nW / N, -1, pH, nTopP / N * nW / N * pH, -1, share)
		end
	end
	print(string.format("   zone %d faite (ancien : revenu moyen %.4g $/s)", zone, refMean))
end
print("\nfin")
