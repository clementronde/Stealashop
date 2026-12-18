--!nocheck
-- Étude Luck 18/12, partie C (voir run-C.sh). Espérances exactes calculées avec les vrais modules (ShelfBoxes.ContentWeights,
-- OpenLuck.StockOdds, Rarities.ZoneOdds, Items.ByZone et DrawWeight, Formulas.ItemIncome) ; les règles proposées (D1 à D3,
-- K1 à K3) sont appliquées PAR-DESSUS la sortie de ces modules, jamais en réécrivant leur formule. Contrôle : 100 000 tirages
-- avec les vraies fonctions du serveur (drawShelfContent, drawRarity extraites de StoreHeistService).

---------------------------------------------------------------- faux arbre de modules (montage du banc chancesvraies)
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
for _, name in { "UDim2", "UDim", "Vector2", "ColorSequence", "ColorSequenceKeypoint", "NumberSequence", "NumberSequenceKeypoint", "NumberRange", "Vector3", "CFrame", "BrickColor", "Instance", "TweenInfo" } do
	FAKES[name] = ctor()
end
FAKES.game = setmetatable({ GameId = 0, PlaceId = 0 }, { __index = function() return function() return setmetatable({}, { __index = function() return function() return nil end end }) end end })
local ATTR = {}
FAKES.workspace = { GetAttribute = function(_, k) return ATTR[k] end, GetServerTimeNow = function() return 1000 end }

local STEP_TEXT = "ShelfStepUp = 0.05,"
assert(string.find(SOURCES["shared/Config/ShelfOpen.luau"], STEP_TEXT, 1, true), "ShelfStepUp = 0.05 introuvable : la base a changé")

-- Arbre PROD (IsDev faux ; DEV = PROD au 18/12) ; `step` : copie en mémoire de Config/ShelfOpen avec une autre ShelfStepUp.
local function tree(step)
	table.clear(cache)
	local shared = node("Shared", nil, nil)
	local config = node("Config", shared, nil)
	for path, source in SOURCES do
		local name = string.match(path, "^shared/Config/([%w_]+)%.luau$")
		if name then
			if name == "ShelfOpen" and step ~= nil then
				source = string.gsub(source, "ShelfStepUp = 0%.05,", "ShelfStepUp = " .. tostring(step) .. ",", 1)
			end
			node(name, config, source)
		end
	end
	node("ProductIds", config, { IsDev = false, Pick = function(_, id) return id end, PurchasesDisabled = false })
	for _, name in { "ItemWeight", "OpenLuck" } do
		node(name, shared, SOURCES[`shared/{name}.luau`])
	end
	local kids = rawget(shared, "kids")
	local cfg = rawget(kids.Config, "kids")
	return {
		ShelfBoxes = loadNode(cfg.ShelfBoxes), ShelfOpen = loadNode(cfg.ShelfOpen), Rarities = loadNode(cfg.Rarities),
		Items = loadNode(cfg.Items), Formulas = loadNode(cfg.Formulas), OpenLuck = loadNode(kids.OpenLuck),
		Zones = loadNode(cfg.Zones), Mutations = loadNode(cfg.Mutations), ItemWeight = loadNode(kids.ItemWeight),
	}
end

local M = tree(nil)
assert(M.ShelfOpen.ShelfStepUp == 0.05 and M.ShelfOpen.LuckBoost == "AboveBox", "Config inattendue")
assert(M.OpenLuck.V2 == true, "OpenLuck.V2 attendu vrai")
local LIST = M.Rarities.List
local ORDER = {}
for _, r in LIST do
	ORDER[r.Id] = r.Order
end
local ZONES = { 1, 2, 3, 4, 5, 6 }
local function zoneRarities(zone) -- raretés présentes (ZoneOdds > 0), de la plus basse à la plus haute
	local out = {}
	for _, r in LIST do
		if (M.ShelfBoxes.ZoneOdds[zone][r.Id] or 0) > 0 then
			table.insert(out, r.Id)
		end
	end
	return out
end

---------------------------------------------------------------- revenu moyen à 10 kg d'un objet de rareté r sortant en zone z
-- Items.ByZone[z][r] pondérés par DrawWeight (Items.Pick) ; Secret : Items.AllZones ; repli « zone la plus proche » de
-- drawItemNear si la zone n'a pas d'objet de cette rareté. Formulas.ItemIncome = revenu de base (poids 10 kg, sans mutation).
local incomeCache = {}
local function poolIncome(mods, zone, rarity)
	local list = mods.Items.AllZones[rarity] or ((mods.Items.ByZone[zone] or {})[rarity])
	if list == nil or #list == 0 then
		return nil
	end
	local sw, si = 0, 0
	for _, item in list do
		if item.DrawWeight > 0 then
			sw += item.DrawWeight
			si += item.DrawWeight * mods.Formulas.ItemIncome(item.Id)
		end
	end
	return if sw > 0 then si / sw else nil
end
local function incomeOf(zone, rarity)
	local key = zone .. rarity
	if incomeCache[key] == nil then
		local v = poolIncome(M, zone, rarity)
		for d = 1, 6 do
			if v then
				break
			end
			v = poolIncome(M, zone + d, rarity) or poolIncome(M, zone - d, rarity)
		end
		incomeCache[key] = v or 0
	end
	return incomeCache[key]
end

---------------------------------------------------------------- règles de contenu (déclassement)
-- x = chance relative à la référence (x = 1 : joueur 4/4 sans boost = ancien équilibrage gratuit) ; L = LREF × x est la
-- chance passée à la VRAIE ShelfBoxes.ContentWeights (montée au-dessus du colis, ShelfStepUp compris).
local LREF = 1.67 -- moyenne de l'ancienne table du ×N (ShelfOpen.LuckTable), vérifiée plus bas
do
	local s, w = 0, 0
	for _, e in M.ShelfOpen.LuckTable do
		s += e.Luck * e.Weight
		w += e.Weight
	end
	assert(math.abs(s / w - LREF) < 1e-9, "moyenne de LuckTable ≠ 1,67")
end
local RULES = {
	{ id = "D0", name = "actuelle (AboveBox seul)", g = function(_k, _x) return 1 end },
	{ id = "D1", name = "déclassements × x^-0,5", g = function(_k, x) return x ^ -0.5 end },
	{ id = "D2", name = "déclassements × x^-1", g = function(_k, x) return x ^ -1 end },
	{ id = "D3", name = "déclassements × x^(-0,5·k), k = crans sous le colis", g = function(k, x) return x ^ (-0.5 * k) end },
}
local RULE = {}
for _, r in RULES do
	RULE[r.id] = r
end

local function content(mods, box, zone, x, rule)
	local w = mods.ShelfBoxes.ContentWeights(box, LREF * x, zone)
	local b = ORDER[box]
	local out, total = {}, 0
	for id, v in w do
		local k = b - ORDER[id]
		local f = if k > 0 then rule.g(k, x) else 1
		out[id] = v * f
		total += v * f
	end
	for id, v in out do
		out[id] = v / total * 100
	end
	return out
end
local function income10(shares, zone)
	local s = 0
	for id, p in shares do
		s += p / 100 * incomeOf(zone, id)
	end
	return s
end

---------------------------------------------------------------- règles de rayon (Server Luck)
local function lowestOrder(odds)
	for _, r in LIST do
		if (odds[r.Id] or 0) > 0 then
			return r.Order
		end
	end
end
local function graded(beta, cap)
	return function(odds, f)
		local low = lowestOrder(odds)
		local out = {}
		for id, v in odds do
			local k = ORDER[id] - low
			if cap then
				k = math.min(k, cap)
			end
			out[id] = v * f ^ (beta * k)
		end
		return out
	end
end
local STOCK = {
	{ id = "K0", name = "actuelle (OpenLuck.StockOdds : prélevé sur la plus basse, jamais sous 0)", fn = function(odds, f) return M.OpenLuck.StockOdds(odds, LIST, f) end },
	{ id = "K1", name = "au-dessus de la plus basse × f (sans prélèvement), puis ramené à 100", fn = function(odds, f)
		local low = lowestOrder(odds)
		local out = {}
		for id, v in odds do
			out[id] = if ORDER[id] > low then v * f else v
		end
		return out
	end },
	{ id = "K2", name = "par cran : × f^(0,5·k), k = crans au-dessus de la plus basse (sans plafond)", fn = graded(0.5, nil) },
	{ id = "K3", name = "par cran doux : × f^(0,4·min(k,3))", fn = graded(0.4, 3) },
	{ id = "K4", name = "par cran : × f^(0,5·min(k,3))", fn = graded(0.5, 3) },
}
local STOCKID = {}
for _, s in STOCK do
	STOCKID[s.id] = s
end
local function stock(rule, zone, f)
	local w = rule.fn(M.ShelfBoxes.ZoneOdds[zone], f)
	local t = 0
	for _, v in w do
		t += v
	end
	local out = {}
	for id, v in w do
		out[id] = v / t * 100
	end
	return out
end
local function objectShares(mods, zone, stockShares, x, rule)
	local out = {}
	for box, p in stockShares do
		if p > 0 then
			for id, q in content(mods, box, zone, x, rule) do
				out[id] = (out[id] or 0) + p / 100 * q
			end
		end
	end
	return out
end

---------------------------------------------------------------- sorties
local RCOLS = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }
local function fmt(v)
	return string.format("%.4f", v or 0)
end
local function row(shares)
	local parts = {}
	for _, id in RCOLS do
		table.insert(parts, fmt(shares[id]))
	end
	return table.concat(parts, ";")
end
local function emit(file, line)
	print("@" .. file .. "|" .. line)
end
local XS = { 0.6, 0.7, 0.8, 0.9, 1, 1.5, 2, 3, 4, 6, 8, 11, 14, 33 }

-- C1 : tous les colis de toutes les zones, chaque règle, chaque x.
emit("C1_contenu_colis.csv", "regle;zone;colis;meilleur;x;L_reel;" .. table.concat(RCOLS, ";") .. ";revenu10kg;revenu_rapport_x1")
local violations = {}
for _, rule in RULES do
	for _, zone in ZONES do
		local rs = zoneRarities(zone)
		for i, box in rs do
			local ref = income10(content(M, box, zone, 1, rule), zone)
			-- Monotonie (critère de Cantin : une réussite de plus ne dégrade jamais) : revenu moyen non décroissant, part
			-- cumulée « rareté ≥ r » non décroissante pour toute rareté r (dominance stochastique d'ordre 1).
			local prevInc, prevCum = -1, nil
			for _, x in XS do
				local c = content(M, box, zone, x, rule)
				local inc = income10(c, zone)
				emit("C1_contenu_colis.csv", `{rule.id};{zone};{box};{if i == #rs then "oui" else "non"};{x};{fmt(LREF * x)};{row(c)};{fmt(inc)};{fmt(inc / ref)}`)
				local cum, acc = {}, 0
				for j = #RCOLS, 1, -1 do
					acc += c[RCOLS[j]] or 0
					cum[j] = acc
				end
				local bad = inc < prevInc - 1e-9
				if prevCum then
					for j = 1, #RCOLS do
						if cum[j] < prevCum[j] - 1e-9 then
							bad = true
						end
					end
				end
				if bad then
					table.insert(violations, `{rule.id} z{zone} {box} x{x}`)
				end
				prevInc, prevCum = inc, cum
			end
		end
	end
end
print(`monotonie du revenu moyen (à 10 kg) en x, toutes règles, tous colis : {#violations} violation(s) {table.concat(violations, ", ")}`)

-- Tableau texte : meilleur colis de chaque zone.
print("\n== Meilleur colis de chaque zone : part de la rareté du colis (et revenu relatif à x = 1) ==")
for _, zone in ZONES do
	local rs = zoneRarities(zone)
	local best = rs[#rs]
	for _, rule in RULES do
		local parts = {}
		local ref = income10(content(M, best, zone, 1, rule), zone)
		for _, x in { 0.6, 0.8, 1, 2, 3, 4, 8, 11, 33 } do
			local c = content(M, best, zone, x, rule)
			table.insert(parts, string.format("x%s %.2f%% (×%.2f)", tostring(x), c[best], income10(c, zone) / ref))
		end
		print(`z{zone} {best} {rule.id} : {table.concat(parts, "  ")}`)
	end
end

-- C2 : ShelfStepUp, effet sur tout le rayon (rayon sans Server Luck), règles D0 et D1.
emit("C2_shelfstepup.csv", "shelfstepup;regle;zone;x;" .. table.concat(RCOLS, ";") .. ";revenu10kg;revenu_rapport_x1_step005")
print("\n== ShelfStepUp : objet tiré d'un colis pris au hasard du rayon (sans Server Luck), D0 ==")
local STEPS = { 0.03, 0.05, 0.1, 0.15, 0.2, 0.3 }
local baseRef = {}
do -- référence : ShelfStepUp 0,05 (valeur actuelle), x = 1
	local mods = tree(0.05)
	for _, ruleId in { "D0", "D1" } do
		for _, zone in ZONES do
			baseRef[ruleId .. zone] = income10(objectShares(mods, zone, stock(STOCKID.K0, zone, 1), 1, RULE[ruleId]), zone)
		end
	end
end
for _, step in STEPS do
	local mods = tree(step)
	assert(mods.ShelfOpen.ShelfStepUp == step, "copie de ShelfOpen non appliquée")
	for _, ruleId in { "D0", "D1" } do
		for _, zone in ZONES do
			local st = stock(STOCKID.K0, zone, 1)
			for _, x in { 0.6, 0.8, 1, 2, 3, 6, 11, 33 } do
				local o = objectShares(mods, zone, st, x, RULE[ruleId])
				local inc = income10(o, zone)
				emit("C2_shelfstepup.csv", `{step};{ruleId};{zone};{x};{row(o)};{fmt(inc)};{fmt(inc / baseRef[ruleId .. zone])}`)
			end
		end
	end
end
M = tree(nil)
-- Résumé texte : part de la plus haute rareté de la zone (objet) selon le pas, x = 1, 3, 11.
for _, zone in ZONES do
	local rs = zoneRarities(zone)
	local top = rs[#rs]
	local parts = {}
	for _, step in STEPS do
		local mods = tree(step)
		local st = stock(STOCKID.K0, zone, 1)
		local a = objectShares(mods, zone, st, 1, RULE.D0)
		local b = objectShares(mods, zone, st, 3, RULE.D0)
		local c = objectShares(mods, zone, st, 11, RULE.D0)
		table.insert(parts, string.format("%.2f: %s %.3f/%.3f/%.3f %%  %s %.1f/%.1f/%.1f", step, top, a[top], b[top], c[top], rs[1], a[rs[1]], b[rs[1]], c[rs[1]]))
	end
	print(`z{zone} : {table.concat(parts, " | ")}`)
end
M = tree(nil)

-- C3 : rayons (rareté des colis mis en rayon) selon la Server Luck.
local FS = { 1, 1.5, 2, 4, 8 }
emit("C3_rayons.csv", "regle_rayon;zone;server_luck;" .. table.concat(RCOLS, ";"))
print("\n== Rayons : rareté des colis mis en rayon selon la Server Luck ==")
for _, s in STOCK do
	for _, zone in ZONES do
		local parts = {}
		for _, f in FS do
			local st = stock(s, zone, f)
			emit("C3_rayons.csv", `{s.id};{zone};{f};{row(st)}`)
			local cells = {}
			for _, id in zoneRarities(zone) do
				table.insert(cells, string.format("%.2f", st[id]))
			end
			table.insert(parts, `×{f} {table.concat(cells, "/")}`)
		end
		print(`{s.id} z{zone} : {table.concat(parts, "  ")}`)
	end
end

-- C4 : objet sorti d'un colis pris au hasard du rayon, Server Luck f (rayon et contenu) ; x = f (4/4, chance additive
-- de la seule Server Luck : hypothèse indicative, la base est fixée par les parties A et B).
emit("C4_objets_rayon.csv", "regle_rayon;regle_contenu;zone;server_luck;x_contenu;" .. table.concat(RCOLS, ";") .. ";revenu10kg;revenu_rapport_f1")
print("\n== Zone 6 : Mythique et Secret (objet), colis au hasard du rayon, x = f ==")
for _, s in STOCK do
	for _, ruleId in { "D0", "D1", "D3" } do
		for _, zone in ZONES do
			local ref
			local parts = {}
			for _, f in FS do
				local o = objectShares(M, zone, stock(s, zone, f), f, RULE[ruleId])
				local inc = income10(o, zone)
				ref = ref or inc
				emit("C4_objets_rayon.csv", `{s.id};{ruleId};{zone};{f};{f};{row(o)};{fmt(inc)};{fmt(inc / ref)}`)
				if zone == 6 then
					table.insert(parts, string.format("×%s M %.3f%% S %.4f%% (1 sur %d) rev ×%.2f", tostring(f), o.Mythic, o.Secret, math.floor(100 / o.Secret + 0.5), inc / ref))
				end
			end
			if zone == 6 then
				print(`{s.id}/{ruleId} : {table.concat(parts, "  ")}`)
			end
		end
	end
end

---------------------------------------------------------------- contrôle : 100 000 tirages avec les vraies fonctions du serveur
local src = SOURCES["server/Services/StoreHeistService.luau"]
local function grab(pattern)
	local body = string.match(src, pattern)
	assert(body, "introuvable dans StoreHeistService : " .. pattern)
	return body
end
local chunk = table.concat({
	grab("(local function drawRarity%(.-\nend\n)"),
	grab("(local function drawItem%(.-\nend\n)"), grab("(local function drawItemNear%(.-\nend\n)"),
	grab("(local function itemRarityWeights%(.-\nend\n)"), grab("(local function drawItemRarity%(.-\nend\n)"),
	grab("(local function drawItemIn%(.-\nend\n)"), grab("(local function drawShelfContent%(.-\nend\n)"),
}, "\n") .. "\nreturn drawRarity, drawShelfContent"
local fn = assert(loadstring(chunk, "StoreHeistService (extrait)"))
local random = { NextNumber = function() return math.random() end, NextInteger = function(_, a, b) return math.random(a, b) end }
setfenv(fn, setmetatable({
	Items = M.Items, Rarities = M.Rarities, ShelfBoxes = M.ShelfBoxes, ShelfOpen = M.ShelfOpen, Zones = M.Zones, OpenLuck = M.OpenLuck,
	random = random, warnOnce = function() end, drawMutation = function() return nil end, Mutations = M.Mutations,
	ItemWeight = M.ItemWeight, Workspace = FAKES.workspace, StoreHeistService = {},
}, { __index = _G }))
local drawRarity, drawShelfContent = fn()
math.randomseed(1812)
local N = 100000
print("\n== Contrôle : 100 000 tirages (vraies fonctions du serveur) contre l'espérance exacte (règle actuelle D0 / K0) ==")
local worst = 0
for _, case in { { 3, "Rare", 1 }, { 3, "Uncommon", 3 }, { 6, "Secret", 1 }, { 6, "Rare", 11 }, { 4, "Epic", 2 } } do
	local zone, box, x = case[1], case[2], case[3]
	local exact = content(M, box, zone, x, RULE.D0)
	local counts = {}
	for _ = 1, N do
		local c = drawShelfContent(box, zone, LREF * x)
		counts[c.Rarity] = (counts[c.Rarity] or 0) + 1
	end
	local parts = {}
	for _, id in RCOLS do
		if exact[id] or counts[id] then
			local d = (counts[id] or 0) / N * 100
			worst = math.max(worst, math.abs(d - (exact[id] or 0)))
			table.insert(parts, string.format("%s %.2f/%.2f", id, d, exact[id] or 0))
		end
	end
	print(`contenu z{zone} {box} L={LREF * x} : {table.concat(parts, "  ")}`)
end
for _, case in { { 3, 2 }, { 6, 8 }, { 2, 4 } } do
	local zone, f = case[1], case[2]
	ATTR.ServerLuck = f
	local exact = stock(STOCKID.K0, zone, f)
	local counts = {}
	for _ = 1, N do
		local r = drawRarity(zone)
		counts[r] = (counts[r] or 0) + 1
	end
	local parts = {}
	for _, id in RCOLS do
		if (exact[id] or 0) > 0 or counts[id] then
			local d = (counts[id] or 0) / N * 100
			worst = math.max(worst, math.abs(d - (exact[id] or 0)))
			table.insert(parts, string.format("%s %.2f/%.2f", id, d, exact[id] or 0))
		end
	end
	print(`rayon z{zone} Server ×{f} : {table.concat(parts, "  ")}`)
end
ATTR.ServerLuck = nil
print(string.format("plus grand écart tiré / exact : %.3f point", worst))

---------------------------------------------------------------- balayage des règles de rayon « par cran » (β, plafond de k)
-- Effet du SEUL rayon : objet tiré à x = 1 (contenu de référence), revenu à 10 kg rapporté à Server ×1 ; puis zone 6.
print("\n== Balayage rayon par cran : revenu (rayon seul, contenu x = 1) ×2/×4/×8 par zone ; plus basse à ×8 ; z6 Secret objet ×8 ==")
emit("C5_balayage_rayon.csv", "regle;zone;server_luck;plus_basse_rayon;revenu_rapport_f1_rayon_seul;mythique_objet;secret_objet")
local function scanLine(label, fnStock)
	local parts = {}
	for _, zone in ZONES do
		local ref = income10(objectShares(M, zone, fnStock(zone, 1), 1, RULE.D0), zone)
		local cells = {}
		local rs = zoneRarities(zone)
		for _, f in { 2, 4, 8 } do
			local st = fnStock(zone, f)
			local o = objectShares(M, zone, st, 1, RULE.D0)
			local r = income10(o, zone) / ref
			emit("C5_balayage_rayon.csv", `{label};{zone};{f};{fmt(st[rs[1]])};{fmt(r)};{fmt(o.Mythic)};{fmt(o.Secret)}`)
			table.insert(cells, string.format("%.2f", r))
		end
		local st8 = fnStock(zone, 8)
		table.insert(parts, string.format("z%d %s bas%.0f", zone, table.concat(cells, "/"), st8[rs[1]]))
	end
	local o6 = objectShares(M, 6, fnStock(6, 8), 1, RULE.D0)
	print(string.format("%-14s %s | z6×8 M %.2f%% S %.3f%%", label, table.concat(parts, " "), o6.Mythic, o6.Secret))
end
scanLine("K0 actuelle", function(zone, f) return stock(STOCKID.K0, zone, f) end)
for _, beta in { 0.3, 0.35, 0.4, 0.45, 0.5 } do
	for _, cap in { 2, 3, 99 } do
		local fnG = graded(beta, cap)
		scanLine(string.format("b%.2f k<=%d", beta, cap), function(zone, f)
			local w = fnG(M.ShelfBoxes.ZoneOdds[zone], f)
			local t = 0
			for _, v in w do t += v end
			local out = {}
			for id, v in w do out[id] = v / t * 100 end
			return out
		end)
	end
end

---------------------------------------------------------------- synthèse rayon + contenu (x = f), revenu à 10 kg rapporté à Server ×1
print("\n== Rayon + contenu (x = f) : revenu ×2/×4/×8 par zone, et part de l'objet de la rareté la plus basse à ×1/×2/×8 ==")
for _, s in STOCK do
	for _, ruleId in { "D0", "D1" } do
		local parts = {}
		for _, zone in ZONES do
			local rs = zoneRarities(zone)
			local o1 = objectShares(M, zone, stock(s, zone, 1), 1, RULE[ruleId])
			local ref = income10(o1, zone)
			local cells = {}
			for _, f in { 2, 4, 8 } do
				table.insert(cells, string.format("%.2f", income10(objectShares(M, zone, stock(s, zone, f), f, RULE[ruleId]), zone) / ref))
			end
			local o2 = objectShares(M, zone, stock(s, zone, 2), 2, RULE[ruleId])
			local o8 = objectShares(M, zone, stock(s, zone, 8), 8, RULE[ruleId])
			table.insert(parts, string.format("z%d %s (%s %.0f/%.0f/%.0f)", zone, table.concat(cells, "/"), string.sub(rs[1], 1, 3), o1[rs[1]], o2[rs[1]], o8[rs[1]]))
		end
		print(`{s.id}/{ruleId} : {table.concat(parts, "  ")}`)
	end
end
