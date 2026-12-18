--!nocheck
-- Étude Luck 18/12, partie A : distribution de RÉFÉRENCE (×N aléatoire, sans boost, sans crochetage), Luck déterministe
-- équivalente, corrélation rareté-poids, valeur réelle des boosts. Voir run.sh (harnais.luau est collé avant ce fichier).
-- Tout vient des vrais modules : OpenLuck (LuckTable, Bought, Combine, StockOdds), ShelfOpen.LuckTable,
-- ShelfBoxes.ContentWeights / ZoneOdds, Items (DrawWeight), ItemWeight (TierChances, IncomeFactor, Roll), Config/Weight
-- (paliers, queue de Pareto), Mutations (Effects, Roll, IncomeMultiplier), Formulas.ItemIncome, ChanceDetails (contrôle).
-- Méthode : espérances et quantiles EXACTS (somme sur les 7 lignes du ×N, les raretés, les objets, les effets et les 13
-- paliers de poids ; dans un palier : loi log-uniforme, dernier palier : Pareto, comme ItemWeight.drawIn ; l'arrondi du
-- poids au dixième de kilo est négligé). Contrôle par 300 000 tirages des vraies fonctions du serveur à la fin.

local shared = tree(false)
local kids = rawget(shared, "kids")
local cfg = rawget(kids.Config, "kids")
local Items, Rarities, ShelfBoxes, ShelfOpen = loadNode(cfg.Items), loadNode(cfg.Rarities), loadNode(cfg.ShelfBoxes), loadNode(cfg.ShelfOpen)
local Weight, Formulas, Mutations, Monetization = loadNode(cfg.Weight), loadNode(cfg.Formulas), loadNode(cfg.Mutations), loadNode(cfg.Monetization)
local OpenLuck, ItemWeight, ChanceDetails, ItemOdds = loadNode(kids.OpenLuck), loadNode(kids.ItemWeight), loadNode(kids.ChanceDetails), loadNode(kids.ItemOdds)
local LuckRecal, Lockpick = loadNode(kids.LuckRecal), loadNode(kids.Lockpick)
assert(OpenLuck.V2 == true and OpenLuck.Additive == true, "modèle attendu : V2 + additif")
assert(Weight.Tail == true, "queue de Pareto attendue")
assert(ShelfOpen.Reveal.TableLuck == true)

local ZONES = { 1, 2, 3, 4, 5, 6 }
local RAR = Rarities.List
local function f(x, d)
	return string.format("%." .. (d or 4) .. "f", x)
end
local function g(x)
	return string.format("%.6g", x)
end

---------------------------------------------------------------- 1. distributions de luck
-- parts = { Server, Personal, Event, Gift } ; mode "actuel" (drawLuckV2 : table du ×N modifiée par la chance achetée) ou
-- "simple" (table de base, la chance achetée ne compte qu'une fois).
local function luckDist(parts, mode)
	parts = parts or {}
	local bought = OpenLuck.Bought({ Server = parts.Server, Skill = 1, Personal = parts.Personal })
	local entries = ShelfOpen.LuckTable
	if mode ~= "simple" and bought > 1 then
		entries = OpenLuck.LuckTable(ShelfOpen.LuckTable, bought)
	end
	local total = 0
	for _, e in entries do
		total += math.max(e.Weight, 0)
	end
	local out = {}
	for _, e in entries do
		local w = math.max(e.Weight, 0)
		if w > 0 then
			local luck = OpenLuck.Combine({ Table = math.max(e.Luck, 1), Event = parts.Event, Server = parts.Server, Skill = 1, Personal = parts.Personal, Gift = parts.Gift })
			table.insert(out, { p = w / total, n = e.Luck, luck = luck })
		end
	end
	return out, bought
end
local function meanLuck(dist)
	local m = 0
	for _, c in dist do
		m += c.p * c.luck
	end
	return m
end
local REF = luckDist({})
local MEAN_N = meanLuck(REF)

---------------------------------------------------------------- 2. briques exactes
local function rarProbs(zone, box, luck)
	local weights = ShelfBoxes.ContentWeights(box, luck, zone)
	local total, out = 0, {}
	for _, r in RAR do
		total += weights[r.Id] or 0
	end
	for _, r in RAR do
		out[r.Id] = (weights[r.Id] or 0) / total
	end
	return out
end
-- Objets tirables d'une zone, à plat : { id, name, rarity, order, share (dans sa rareté), base ($/s à 10 kg) }.
local function zoneItems(zone)
	local list = {}
	for _, r in RAR do
		if (ShelfBoxes.ZoneOdds[zone][r.Id] or 0) > 0 then
			local pool = Items.AllZones[r.Id] or (Items.ByZone[zone] and Items.ByZone[zone][r.Id]) or {}
			assert(#pool > 0, `zone {zone} : aucune {r.Id}`)
			local tw = 0
			for _, it in pool do
				tw += it.DrawWeight
			end
			for _, it in pool do
				table.insert(list, { id = it.Id, name = it.DisplayName, rarity = r.Id, order = r.Order, share = it.DrawWeight / tw, base = Formulas.ItemIncome(it.Id), rank = it.Rank })
			end
		end
	end
	return list
end
local function zoneBoxes(zone, serverLuck)
	local odds = ShelfBoxes.ZoneOdds[zone]
	if serverLuck and serverLuck > 1 then
		odds = OpenLuck.StockOdds(odds, RAR, serverLuck)
	end
	local total, out = 0, {}
	for _, r in RAR do
		total += odds[r.Id] or 0
	end
	for _, r in RAR do
		if (ShelfBoxes.ZoneOdds[zone][r.Id] or 0) > 0 then
			table.insert(out, { id = r.Id, order = r.Order, q = (odds[r.Id] or 0) / total })
		end
	end
	return out
end
local TIERS = Weight.Tiers
local NT = #TIERS
local ALPHA, WMAX, WREF, IEXP = Weight.TailAlpha, Weight.Max, Weight.Reference, Weight.IncomeExponent
local function isTail(t)
	return t.Max <= t.Min and t.Min >= WMAX
end
-- Part du palier t dont le poids est ≥ w.
local function tierAbove(t, w)
	if isTail(t) then
		return if w <= WMAX then 1 else (WMAX / w) ^ ALPHA
	end
	if w <= t.Min then
		return 1
	elseif w >= t.Max then
		return 0
	end
	return math.log(t.Max / w) / math.log(t.Max / t.Min)
end
-- E[(poids / Reference) ^ IncomeExponent] dans le palier t (contrôlé plus bas contre ItemWeight.IncomeFactor).
local function tierIncome(t)
	local p = IEXP
	if isTail(t) then
		assert(ALPHA > p)
		return ALPHA / (ALPHA - p) * (WMAX / WREF) ^ p
	end
	return (t.Max ^ p - t.Min ^ p) / (p * math.log(t.Max / t.Min)) / WREF ^ p
end
local function tierKg(t)
	if isTail(t) then
		return ALPHA / (ALPHA - 1) * WMAX
	end
	return (t.Max - t.Min) / math.log(t.Max / t.Min)
end
local TIER_INCOME, TIER_KG = {}, {}
for i, t in TIERS do
	TIER_INCOME[i], TIER_KG[i] = tierIncome(t), tierKg(t)
end
assert(math.abs(ItemWeight.IncomeFactor(100) - (100 / WREF) ^ IEXP) < 1e-9)
local tcCache = {}
local function tierChances(luck)
	local hit = tcCache[luck]
	if not hit then
		hit = ItemWeight.TierChances(luck)
		for i = 1, NT do
			hit[i] /= 100
		end
		tcCache[luck] = hit
	end
	return hit
end
-- Effets : chance réelle lue en balayant le tirage de Mutations.Roll (un seul NextNumber) sur une grille régulière.
local function effectDist(serverLuck)
	local counts, n = {}, 200000
	local u = 0
	local rng = { NextNumber = function() return u end }
	for i = 1, n do
		u = (i - 0.5) / n
		local m = Mutations.Roll(rng, serverLuck)
		local id = if m then m.Effect else "None"
		counts[id] = (counts[id] or 0) + 1
	end
	local out = { { id = "None", p = (counts.None or 0) / n, m = Mutations.IncomeMultiplier(nil, WREF) } }
	for _, e in Mutations.Effects do
		table.insert(out, { id = e.Id, p = (counts[e.Id] or 0) / n, m = Mutations.IncomeMultiplier({ Effect = e.Id }, WREF) })
	end
	return out
end
local EFFECTS = effectDist(nil)
local function effectMean(list)
	local m = 0
	for _, e in list do
		m += e.p * e.m
	end
	return m
end

---------------------------------------------------------------- 3. scénario -> matrice A[objet][palier]
-- comps = { { p, lr (luck de la rareté), lw (luck du poids) } } ; boxes = { { id, q } } ; renvoie A et les objets.
local function build(zone, boxes, comps, items)
	items = items or zoneItems(zone)
	local A = {}
	for i = 1, #items do
		A[i] = table.create(NT, 0)
	end
	for _, c in comps do
		local tc = tierChances(c.lw)
		local pItem = table.create(#items, 0)
		for _, b in boxes do
			if b.q > 0 then
				local pr = rarProbs(zone, b.id, c.lr)
				for i, it in items do
					pItem[i] += b.q * pr[it.rarity] * it.share
				end
			end
		end
		for i = 1, #items do
			local row, pi = A[i], c.p * pItem[i]
			for t = 1, NT do
				row[t] += pi * tc[t]
			end
		end
	end
	return { A = A, items = items, effects = EFFECTS }
end
local function withEffects(s, effects)
	s.effects = effects
	return s
end
local function shared(dist)
	local comps = {}
	for _, c in dist do
		table.insert(comps, { p = c.p, lr = c.luck, lw = c.luck })
	end
	return comps
end
local function indep(dist) -- ×N tiré deux fois, à part pour la rareté et pour le poids (mêmes marges, sans corrélation)
	local comps = {}
	for _, a in dist do
		for _, b in dist do
			table.insert(comps, { p = a.p * b.p, lr = a.luck, lw = b.luck })
		end
	end
	return comps
end
local function fixed(lr, lw)
	return { { p = 1, lr = lr, lw = lw or lr } }
end
local function mean(s)
	local m = 0
	for i, it in s.items do
		local row = s.A[i]
		local w = 0
		for t = 1, NT do
			w += row[t] * TIER_INCOME[t]
		end
		m += w * it.base
	end
	return m * effectMean(s.effects)
end
-- P(revenu ≥ x)
local function above(s, x)
	local total = 0
	for i, it in s.items do
		local row = s.A[i]
		for _, e in s.effects do
			if e.p > 0 then
				local w = WREF * (x / (it.base * e.m)) ^ (1 / IEXP)
				local sum = 0
				for t = 1, NT do
					if row[t] > 0 then
						sum += row[t] * tierAbove(TIERS[t], w)
					end
				end
				total += e.p * sum
			end
		end
	end
	return total
end
local function quantile(s, q)
	local lo, hi = math.log(1e-6), math.log(1e30)
	for _ = 1, 70 do
		local mid = (lo + hi) / 2
		if 1 - above(s, math.exp(mid)) < q then
			lo = mid
		else
			hi = mid
		end
	end
	return math.exp((lo + hi) / 2)
end
-- P(rareté d'ordre ≥ minOrder ET poids ≥ kg ET effet dans effectSet (nil : tous))
local function joint(s, minOrder, kg, effectSet)
	local pe = 1
	if effectSet then
		pe = 0
		for _, e in s.effects do
			if effectSet[e.id] then
				pe += e.p
			end
		end
	end
	local total = 0
	for i, it in s.items do
		if it.order >= minOrder then
			for t = 1, NT do
				total += s.A[i][t] * tierAbove(TIERS[t], kg)
			end
		end
	end
	return total * pe
end
local function rarityShare(s, order)
	local total = 0
	for i, it in s.items do
		if it.order == order then
			for t = 1, NT do
				total += s.A[i][t]
			end
		end
	end
	return total
end
-- Poids seul (ne dépend ni de la zone ni du colis)
local function weightStats(dist)
	local tiers = table.create(NT, 0)
	for _, c in dist do
		local tc = tierChances(c.luck)
		for t = 1, NT do
			tiers[t] += c.p * tc[t]
		end
	end
	local kg = 0
	for t = 1, NT do
		kg += tiers[t] * TIER_KG[t]
	end
	local function ge(w)
		local sum = 0
		for t = 1, NT do
			sum += tiers[t] * tierAbove(TIERS[t], w)
		end
		return sum
	end
	local function q(p)
		local lo, hi = math.log(Weight.Min), math.log(1e9)
		for _ = 1, 60 do
			local mid = (lo + hi) / 2
			if 1 - ge(math.exp(mid)) < p then
				lo = mid
			else
				hi = mid
			end
		end
		return math.exp(lo)
	end
	return { tiers = tiers, kg = kg, ge = ge, q = q }
end
local function solve(fn, target, lo, hi)
	lo, hi = lo or 0.2, hi or 60
	local a, b = fn(lo), fn(hi)
	if math.abs(b - a) <= 1e-9 * math.abs(target) or (a - target) * (b - target) > 0 then
		return nil -- le critère ne dépend pas de la luck (meilleur colis de la zone), ou cible hors de portée
	end
	local up = fn(hi) > fn(lo)
	for _ = 1, 60 do
		local mid = math.sqrt(lo * hi)
		if (fn(mid) < target) == up then
			lo = mid
		else
			hi = mid
		end
	end
	return math.sqrt(lo * hi)
end
local function fx(x)
	return if x then f(x, 3) else "aucune"
end

---------------------------------------------------------------- 4. sorties
print(string.format("Luck moyenne de la table (sans boost) : x%.4f", MEAN_N))
csv("A-table-xN.csv", "profil", "achete", "mode", "xN", "proba_pct", "luck_ouverture")

-- 4.1 Poids : référence, par ×N, et luck fixe
local W_REF = weightStats(REF)
do
	local file = "A-ref-poids.csv"
	local head = { "palier_kg", "exposant", "ref_xN_aleatoire_pct" }
	local cols = { 1, 1.5, 2, 3, 5, 8, 10, MEAN_N }
	for _, l in cols do
		table.insert(head, "L_fixe_" .. g(l) .. "_pct")
	end
	csv(file, table.unpack(head))
	local stats = {}
	for i, l in cols do
		stats[i] = weightStats({ { p = 1, luck = l } })
	end
	for t, tier in TIERS do
		local row = { if isTail(tier) then ">=" .. tier.Min else tier.Min .. "-" .. tier.Max, f(tier.LuckExponent or 0, 4), f(W_REF.tiers[t] * 100, 5) }
		for i in cols do
			table.insert(row, f(stats[i].tiers[t] * 100, 5))
		end
		csv(file, table.unpack(row))
	end
	for _, w in { 20, 50, 100, 250, 1000, 2500, 10000, 50000, 100000 } do
		local row = { "cumul >= " .. w .. " kg", "", f(W_REF.ge(w) * 100, 5) }
		for i in cols do
			table.insert(row, f(stats[i].ge(w) * 100, 5))
		end
		csv(file, table.unpack(row))
	end
	local row = { "poids moyen (kg)", "", f(W_REF.kg, 2) }
	for i in cols do
		table.insert(row, f(stats[i].kg, 2))
	end
	csv(file, table.unpack(row))
	for _, p in { 0.10, 0.50, 0.75, 0.90, 0.99, 0.999 } do
		local r2 = { "quantile " .. p * 100 .. " % (kg)", "", f(W_REF.q(p), 2) }
		for i in cols do
			table.insert(r2, f(stats[i].q(p), 2))
		end
		csv(file, table.unpack(r2))
	end
	local tailShare = W_REF.tiers[NT] * TIER_KG[NT] / W_REF.kg
	print(string.format("Poids de référence : moyen %.1f kg ; >=250 %.3f %% ; >=1t %.3f %% ; >=10t %.4f %% ; part du poids moyen venant du palier >=10t : %.1f %%", W_REF.kg, W_REF.ge(250) * 100, W_REF.ge(1000) * 100, W_REF.ge(10000) * 100, tailShare * 100))
	-- Luck fixe équivalente, poids seul
	local file2 = "A-luck-equivalente-poids.csv"
	csv(file2, "critere", "valeur_reference", "luck_fixe_equivalente")
	local function eq(label, fn, fmt)
		local target = fn(W_REF)
		local l = solve(function(x) return fn(weightStats({ { p = 1, luck = x } })) end, target, 1, 10)
		csv(file2, label, fmt(target), fx(l))
		print(string.format("   poids, %-28s ref %s -> L fixe x%s", label, fmt(target), fx(l)))
	end
	local pct = function(x) return f(x * 100, 4) .. " %" end
	eq("poids moyen", function(s) return s.kg end, function(x) return f(x, 1) .. " kg" end)
	for _, w in { 50, 100, 250, 1000, 2500, 10000 } do
		eq("P(poids >= " .. w .. " kg)", function(s) return s.ge(w) end, pct)
	end
	eq("quantile 90 %", function(s) return s.q(0.9) end, function(x) return f(x, 1) .. " kg" end)
	eq("quantile 99 %", function(s) return s.q(0.99) end, function(x) return f(x, 1) .. " kg" end)
end

-- 4.2 Mutations d'effet
do
	local file = "A-ref-mutations.csv"
	csv(file, "effet", "multiplicateur_revenu", "reference_pct", "server_x2_pct", "server_x4_pct", "server_x8_pct")
	local by = { effectDist(2), effectDist(4), effectDist(8) }
	for i, e in EFFECTS do
		csv(file, e.id, e.m, f(e.p * 100, 3), f(by[1][i].p * 100, 3), f(by[2][i].p * 100, 3), f(by[3][i].p * 100, 3))
	end
	csv(file, "multiplicateur moyen", "", f(effectMean(EFFECTS), 4), f(effectMean(by[1]), 4), f(effectMean(by[2]), 4), f(effectMean(by[3]), 4))
	print(string.format("Mutations : %.2f %% d'objets avec effet sans boost ; multiplicateur moyen x%.4f (Server x2 x%.4f, x4 x%.4f, x8 x%.4f)", (1 - EFFECTS[1].p) * 100, effectMean(EFFECTS), effectMean(by[1]), effectMean(by[2]), effectMean(by[3])))
end

-- 4.3 Par zone et par colis : rareté, objets, revenus, extrêmes, luck équivalente
local QS = { 0.10, 0.25, 0.50, 0.75, 0.90, 0.99, 0.999 }
csv("A-ref-rarete.csv", "zone", "colis", "part_du_rayon_pct", "rarete_objet", "ref_xN_aleatoire_pct", "L_fixe_1_pct", "L_fixe_moy_pct", "L_fixe_2_pct", "controle_ChanceDetails_pct")
csv("A-ref-objets.csv", "zone", "colis", "objet", "nom", "rarete", "rang", "revenu_10kg", "part_dans_rarete_pct", "ref_pct", "L_fixe_1_pct", "L_fixe_moy_pct", "cote_reelle_1_sur")
local revHead = { "zone", "colis", "scenario", "revenu_moyen", "P10", "P25", "mediane", "P75", "P90", "P99", "P99_9", "part_moyenne_venant_de_10t_et_plus_pct" }
csv("A-ref-revenus.csv", table.unpack(revHead))
csv("A-ref-extremes.csv", "zone", "colis", "evenement", "ref_xN_partage_pct", "xN_independants_pct", "rapport_ref_sur_independant", "L_fixe_1_pct", "L_fixe_moy_pct", "un_sur_ref")
csv("A-luck-equivalente.csv", "zone", "colis", "critere", "valeur_reference", "luck_fixe_equivalente")
csv("A-luck-fixe-ecarts.csv", "zone", "colis", "luck_fixe", "revenu_moyen_vs_ref", "mediane_vs_ref", "P90_vs_ref", "P99_vs_ref", "rarete_au_dessus_du_colis_vs_ref", "meilleure_rarete_zone_et_1t_vs_ref")
local maxGap = 0
local function tailShareOf(s)
	local m, tail = 0, 0
	for i, it in s.items do
		for t = 1, NT do
			local v = s.A[i][t] * TIER_INCOME[t] * it.base
			m += v
			if t == NT then
				tail += v
			end
		end
	end
	return tail / m
end
local function revRow(zone, box, label, s)
	local row = { zone, box, label, g(mean(s)) }
	for _, q in QS do
		table.insert(row, g(quantile(s, q)))
	end
	table.insert(row, f(tailShareOf(s) * 100, 1))
	csv("A-ref-revenus.csv", table.unpack(row))
end
local SUMMARY = {}
for _, zone in ZONES do
	local items = zoneItems(zone)
	local boxes = zoneBoxes(zone)
	local top = 0
	for _, b in boxes do
		top = math.max(top, b.order)
	end
	local cases = {}
	for _, b in boxes do
		table.insert(cases, { label = b.id, boxes = { { id = b.id, order = b.order, q = 1 } }, order = b.order, share = b.q })
	end
	table.insert(cases, { label = "Rayon (colis au hasard)", boxes = boxes, order = nil, share = 1 })
	for _, case in cases do
		local ref = build(zone, case.boxes, shared(REF), items)
		local ind = build(zone, case.boxes, indep(REF), items)
		local l1 = build(zone, case.boxes, fixed(1), items)
		local lm = build(zone, case.boxes, fixed(MEAN_N), items)
		local l2 = build(zone, case.boxes, fixed(2), items)
		-- rareté
		local shown = if case.order then ChanceDetails.Box(zone, case.label, {}) else nil
		for _, r in RAR do
			if (ShelfBoxes.ZoneOdds[zone][r.Id] or 0) > 0 then
				local control = ""
				if shown then
					for _, line in shown.Rarities do
						if line.Id == r.Id then
							control = f(line.Percent, 4)
							maxGap = math.max(maxGap, math.abs(line.Percent - rarityShare(ref, r.Order) * 100))
						end
					end
				end
				csv("A-ref-rarete.csv", zone, case.label, f(case.share * 100, 3), r.Id, f(rarityShare(ref, r.Order) * 100, 4), f(rarityShare(l1, r.Order) * 100, 4), f(rarityShare(lm, r.Order) * 100, 4), f(rarityShare(l2, r.Order) * 100, 4), control)
			end
		end
		-- objets
		for i, it in items do
			local function p(s)
				local sum = 0
				for t = 1, NT do
					sum += s.A[i][t]
				end
				return sum
			end
			local oneIn = ""
			if not case.order then
				local okOdds, chance = pcall(ItemOdds.Chance, it.id, nil)
				-- ItemOdds.Chance(objet, sans mutation) = P(cet objet, sans effet, sans taille Huge+) : la cote « 1 IN N » réelle
				oneIn = if okOdds and chance then g(1 / chance) else ""
			end
			csv("A-ref-objets.csv", zone, case.label, it.id, it.name, it.rarity, it.rank or "", g(it.base), f(it.share * 100, 2), f(p(ref) * 100, 5), f(p(l1) * 100, 5), f(p(lm) * 100, 5), oneIn)
		end
		-- revenus
		revRow(zone, case.label, "REFERENCE (xN aleatoire partage)", ref)
		revRow(zone, case.label, "xN independants (rarete / poids)", ind)
		revRow(zone, case.label, "Luck fixe x1", l1)
		revRow(zone, case.label, "Luck fixe x" .. f(MEAN_N, 2), lm)
		revRow(zone, case.label, "Luck fixe x2", l2)
		-- Deux valeurs : une pour la rareté (x1,66), une pour le poids (x1,584), les équivalents mesurés en 4.1 et 4.3
		local two = build(zone, case.boxes, fixed(1.66, 1.584), items)
		revRow(zone, case.label, "Luck fixe rarete x1.66 / poids x1.584", two)
		revRow(zone, case.label, "Luck fixe x1.6", build(zone, case.boxes, fixed(1.6), items))
		revRow(zone, case.label, "Luck fixe x1.7", build(zone, case.boxes, fixed(1.7), items))
		if not case.order then
			print(string.format("  Z%d rayon, deux valeurs (rareté x1,66 / poids x1,584) vs réf : moyen %.3f, médiane %.3f, P90 %.3f, P99 %.3f, meilleure rareté %.3f, meilleure rareté et >=1t %.3f, et >=10t %.3f", zone, mean(two) / mean(ref), quantile(two, 0.5) / quantile(ref, 0.5), quantile(two, 0.9) / quantile(ref, 0.9), quantile(two, 0.99) / quantile(ref, 0.99), joint(two, top, 0, nil) / joint(ref, top, 0, nil), joint(two, top, 1000, nil) / joint(ref, top, 1000, nil), joint(two, top, 10000, nil) / joint(ref, top, 10000, nil)))
		end
		-- extrêmes
		local RARE_FX = { Glitch = true, Hacked = true, Rainbow = true }
		local ANY_FX = {}
		for _, e in Mutations.Effects do
			ANY_FX[e.Id] = true
		end
		local events = {
			{ "meilleure rarete de la zone", top, 0, nil },
			{ "meilleure rarete ET >= 250 kg", top, 250, nil },
			{ "meilleure rarete ET >= 1 t", top, 1000, nil },
			{ "meilleure rarete ET >= 10 t", top, 10000, nil },
			{ "meilleure rarete ET effet (tous)", top, 0, ANY_FX },
			{ "meilleure rarete ET >= 1 t ET effet (tous)", top, 1000, ANY_FX },
			{ "meilleure rarete ET >= 10 t ET Glitch/Hacked/Rainbow", top, 10000, RARE_FX },
			{ "toutes raretes ET >= 10 t ET Rainbow", 1, 10000, { Rainbow = true } },
		}
		if case.order and case.order < top then
			table.insert(events, 1, { "rarete au-dessus du colis", case.order + 1, 0, nil })
			table.insert(events, 2, { "rarete au-dessus du colis ET >= 250 kg", case.order + 1, 250, nil })
			table.insert(events, 3, { "rarete au-dessus du colis ET >= 1 t", case.order + 1, 1000, nil })
			table.insert(events, 4, { "rarete au-dessus du colis ET >= 10 t", case.order + 1, 10000, nil })
		end
		for _, ev in events do
			local a, b = joint(ref, ev[2], ev[3], ev[4]), joint(ind, ev[2], ev[3], ev[4])
			csv("A-ref-extremes.csv", zone, case.label, ev[1], g(a * 100), g(b * 100), if b > 0 then f(a / b, 3) else "", g(joint(l1, ev[2], ev[3], ev[4]) * 100), g(joint(lm, ev[2], ev[3], ev[4]) * 100), if a > 0 then g(1 / a) else "")
		end
		-- luck fixe équivalente
		local function det(l)
			return build(zone, case.boxes, fixed(l), items)
		end
		local function eq(label, fn, fmt)
			local target = fn(ref)
			local l = solve(function(x) return fn(det(x)) end, target, 0.5, 20)
			csv("A-luck-equivalente.csv", zone, case.label, label, fmt(target), fx(l))
			return l
		end
		local money = function(x) return g(x) end
		local pct = function(x) return g(x * 100) .. " %" end
		local eqMean = eq("revenu moyen", mean, money)
		local eqMed = eq("revenu median", function(s) return quantile(s, 0.5) end, money)
		local eqP90 = eq("revenu P90", function(s) return quantile(s, 0.9) end, money)
		local eqP99 = eq("revenu P99", function(s) return quantile(s, 0.99) end, money)
		local eqUp, eqUpT
		local upOrder = if case.order and case.order < top then case.order + 1 elseif not case.order then top else nil
		if upOrder then
			local name = if case.order then "P(rarete au-dessus du colis)" else "P(meilleure rarete de la zone)"
			eqUp = eq(name, function(s) return joint(s, upOrder, 0, nil) end, pct)
			eqUpT = eq(name .. " ET >= 1 t", function(s) return joint(s, upOrder, 1000, nil) end, pct)
		end
		-- revenu « à 10 kg » : valeur de la rareté seule
		local eqRar = eq("revenu moyen a 10 kg (rarete seule)", function(s)
			local m = 0
			for i, it in s.items do
				for t = 1, NT do
					m += s.A[i][t] * it.base
				end
			end
			return m
		end, money)
		table.insert(SUMMARY, { zone = zone, box = case.label, share = case.share, mean = eqMean, med = eqMed, p90 = eqP90, p99 = eqP99, up = eqUp, upT = eqUpT, rar = eqRar, ref = ref, ind = ind, l1 = l1, lm = lm })
		-- écarts d'une luck fixe candidate
		local refMean, refMed, refP90, refP99 = mean(ref), quantile(ref, 0.5), quantile(ref, 0.9), quantile(ref, 0.99)
		for _, l in { 1, 1.25, 1.5, 1.6, MEAN_N, 1.75, 2, 2.5, 3 } do
			local s = det(l)
			local up = if upOrder then f(joint(s, upOrder, 0, nil) / joint(ref, upOrder, 0, nil), 3) else ""
			csv("A-luck-fixe-ecarts.csv", zone, case.label, f(l, 3), f(mean(s) / refMean, 3), f(quantile(s, 0.5) / refMed, 3), f(quantile(s, 0.9) / refP90, 3), f(quantile(s, 0.99) / refP99, 3), up, f(joint(s, top, 1000, nil) / joint(ref, top, 1000, nil), 3))
		end
	end
end
print(string.format("Contrôle 1 : écart max rareté (mon calcul / ChanceDetails.Box), tous colis de toutes zones : %.2e point", maxGap))
print("")
print("Luck fixe équivalente par zone et colis (revenu moyen | médian | P90 | P99 | rareté au-dessus | rareté au-dessus et >=1t | revenu à 10 kg) ; corrélation = revenu moyen réf / xN indépendants")
for _, s in SUMMARY do
	print(string.format("  Z%d %-24s moy x%s | med x%s | P90 x%s | P99 x%s | rar x%s | rar+1t x%s | 10kg x%s | corr. revenu moyen x%.3f | L1/ref %.3f | Lmoy/ref %.3f", s.zone, s.box, fx(s.mean), fx(s.med), fx(s.p90), fx(s.p99), fx(s.up), fx(s.upT), fx(s.rar), mean(s.ref) / mean(s.ind), mean(s.l1) / mean(s.ref), mean(s.lm) / mean(s.ref)))
end

---------------------------------------------------------------- 5. boosts : règles actuelles et valeur réelle
local PROFILES = {
	{ "Aucun boost", {} },
	{ "x2 Luck permanent (gamepass 199 R$)", { Personal = 2 } },
	{ "x3 Luck 30 min (79 R$)", { Personal = 3 } },
	{ "x3 Luck + x2 permanent (x6 personnel)", { Personal = 6 } },
	{ "Server Luck x2 (19 R$)", { Server = 2 } },
	{ "Server Luck x4 (49 R$)", { Server = 4 } },
	{ "Server Luck x8 (99 R$)", { Server = 8 } },
	{ "x2 permanent + Server x2", { Personal = 2, Server = 2 } },
	{ "x2 permanent + Server x8", { Personal = 2, Server = 8 } },
	{ "x3 Luck + Server x8", { Personal = 3, Server = 8 } },
	{ "x3 + x2 permanent + Server x8", { Personal = 6, Server = 8 } },
	{ "Evenement LUCK x3 seul", { Event = 3 } },
	{ "x2 permanent + evenement x3", { Personal = 2, Event = 3 } },
	{ "x3 + x2 permanent + Server x8 + evenement x3", { Personal = 6, Server = 8, Event = 3 } },
	{ "Cadeau du groupe x2 seul (anciens beneficiaires)", { Gift = 2 } },
	{ "Cadeau du groupe x2 + x3 Luck", { Gift = 2, Personal = 3 } },
}
csv("A-boosts.csv", "profil", "chance_achetee", "mode", "luck_moyenne", "luck_moyenne_vs_sans_boost", "P_xN_8_ou_10_pct", "zone", "colis_rayon_revenu_moyen", "revenu_moyen_vs_ref", "mediane_vs_ref", "P90_vs_ref", "P99_vs_ref", "meilleure_rarete_zone_pct", "vs_ref", "poids_moyen_kg", "P_10t_pct", "effet_mutation_pct")
local refShelf = {}
for _, zone in ZONES do
	local s = build(zone, zoneBoxes(zone), shared(REF))
	local top = 0
	for _, b in zoneBoxes(zone) do
		top = math.max(top, b.order)
	end
	refShelf[zone] = { mean = mean(s), med = quantile(s, 0.5), p90 = quantile(s, 0.9), p99 = quantile(s, 0.99), top = joint(s, top, 0, nil), order = top }
end
print("")
print("Boosts (luck moyenne actuelle / comptée une seule fois ; revenu moyen du rayon de la zone 3 rapporté à la référence)")
for _, profile in PROFILES do
	local label, parts = profile[1], profile[2]
	for _, mode in { "actuel", "simple" } do
		local dist, bought = luckDist(parts, mode)
		local high = 0
		for _, c in dist do
			csv("A-table-xN.csv", label, g(bought), mode, c.n, f(c.p * 100, 3), g(c.luck))
			if c.n >= 8 then
				high += c.p
			end
		end
		local ws = weightStats(dist)
		local effects = effectDist(OpenLuck.Bought({ Server = parts.Server }))
		for _, zone in ZONES do
			local s = withEffects(build(zone, zoneBoxes(zone, parts.Server), shared(dist)), effects)
			local r = refShelf[zone]
			local m, top = mean(s), joint(s, r.order, 0, nil)
			csv("A-boosts.csv", label, g(bought), mode, f(meanLuck(dist), 3), f(meanLuck(dist) / MEAN_N, 3), f(high * 100, 2), zone, g(m), f(m / r.mean, 3), f(quantile(s, 0.5) / r.med, 3), f(quantile(s, 0.9) / r.p90, 3), f(quantile(s, 0.99) / r.p99, 3), f(top * 100, 4), f(top / r.top, 3), f(ws.kg, 1), f(ws.ge(10000) * 100, 4), f((1 - effects[1].p) * 100, 2))
			if zone == 3 then
				print(string.format("  %-48s %-6s achetee x%-4s luck moy x%7.3f (x%6.3f vs sans boost) ; Z3 rayon revenu moyen x%8.2f, mediane x%6.2f, P99 x%7.2f ; poids moyen %7.1f kg", label, mode, g(bought), meanLuck(dist), meanLuck(dist) / MEAN_N, m / r.mean, quantile(s, 0.5) / r.med, quantile(s, 0.99) / r.p99, ws.kg))
			end
		end
	end
end
-- Mêmes profils, colis seul (sans l'effet du rayon ni des mutations) : valeur « contenu » pure d'un boost personnel
csv("A-boosts-colis.csv", "profil", "mode", "zone", "colis", "revenu_moyen_vs_ref", "mediane_vs_ref", "rarete_au_dessus_pct", "rarete_au_dessus_vs_ref")
for _, profile in PROFILES do
	for _, mode in { "actuel", "simple" } do
		local dist = luckDist(profile[2], mode)
		for _, zone in ZONES do
			local boxes = zoneBoxes(zone)
			local top = 0
			for _, b in boxes do
				top = math.max(top, b.order)
			end
			for _, b in boxes do
				local one = { { id = b.id, order = b.order, q = 1 } }
				local s, r = build(zone, one, shared(dist)), build(zone, one, shared(REF))
				local up, upRef = "", ""
				if b.order < top then
					up = f(joint(s, b.order + 1, 0, nil) * 100, 4)
					upRef = f(joint(s, b.order + 1, 0, nil) / joint(r, b.order + 1, 0, nil), 3)
				end
				csv("A-boosts-colis.csv", profile[1], mode, zone, b.id, f(mean(s) / mean(r), 3), f(quantile(s, 0.5) / quantile(r, 0.5), 3), up, upRef)
			end
		end
	end
end
-- Caisse exclusive, rayons : ce que chaque chance change (vrais modules)
do
	csv("A-boosts-caisse-rayon.csv", "sujet", "chance", "detail", "pct")
	for _, luck in { 1, 2, 3, 4, 6, 8, 11, 14 } do
		local weights = ChanceDetails.CrateWeights(luck)
		local total = 0
		for _, w in weights do
			total += w
		end
		for i, item in Monetization.Crate.Items do
			csv("A-boosts-caisse-rayon.csv", "caisse exclusive", luck, tostring(item.ItemId or item.Id or item), f(weights[i] / total * 100, 3))
		end
	end
	for _, zone in ZONES do
		for _, s in { 1, 2, 4, 8 } do
			for _, b in zoneBoxes(zone, s) do
				csv("A-boosts-caisse-rayon.csv", "rayon zone " .. zone, s, b.id, f(b.q * 100, 3))
			end
		end
	end
end
-- Crochetage : 4/4 = la référence (recalage) ; van : chance minimale
do
	local worst = 0
	for _, c in REF do
		local okLuck, final = pcall(Lockpick.OpenLuck, c.luck, 4)
		if okLuck then
			worst = math.max(worst, math.abs(LuckRecal.DrawLuck(c.luck, final) - c.luck))
		end
	end
	print(string.format("\nCrochetage 4/4 : écart max entre la luck du tirage recalée et la base, sur les 7 lignes du xN : %.2e (0 = identique à la référence)", worst))
	local van = 0
	local okVan, ArmoredVan = pcall(loadNode, cfg.ArmoredVan)
	local minLuck = if okVan and ArmoredVan.V2 and ArmoredVan.V2.Softer then ArmoredVan.V2.Softer.MinLuck else nil
	if minLuck then
		for _, c in REF do
			van += c.p * math.max(c.luck, minLuck)
		end
		print(string.format("Fourgon blindé : chance minimale x%s (Softer) -> luck moyenne sans boost x%.3f", tostring(minLuck), van))
	end
end

---------------------------------------------------------------- 6. contrôle par tirages (vraies fonctions du serveur)
do
	local src = SOURCES["server/Services/StoreHeistService.luau"]
	local function grab(pattern)
		return (assert(string.match(src, pattern), "introuvable : " .. pattern))
	end
	local chunk = table.concat({
		grab("(local function drawLuck%(.-\nend\n)"), grab("(local lastTableLuck = 1\ndo\n.-\nend\n)"), grab("(local function drawLuckV2%(.-\nend\n)"),
		grab("(local function drawItem%(.-\nend\n)"), grab("(local function drawItemNear%(.-\nend\n)"),
		grab("(local function itemRarityWeights%(.-\nend\n)"), grab("(local function drawItemRarity%(.-\nend\n)"),
		grab("(local function drawItemIn%(.-\nend\n)"), grab("(local function drawShelfContent%(.-\nend\n)"),
	}, "\n") .. "\nreturn drawLuck, drawLuckV2, drawShelfContent"
	local fn = assert(loadstring(chunk, "StoreHeistService (extrait)"))
	local random = { NextNumber = function() return math.random() end, NextInteger = function(_, a, b) return math.random(a, b) end }
	setfenv(fn, setmetatable({
		Items = Items, Rarities = Rarities, ShelfBoxes = ShelfBoxes, ShelfOpen = ShelfOpen, Zones = loadNode(cfg.Zones), OpenLuck = OpenLuck, random = random,
		warnOnce = function() end, drawMutation = function() return Mutations.Roll(random) end, Mutations = Mutations, ItemWeight = ItemWeight,
		StoreHeistService = { VehicleZoneRarity = function() return true end },
	}, { __index = _G }))
	local drawLuck, drawLuckV2, drawShelfContent = fn()
	local player = { GetAttribute = function(_, k) return if k == "PaidRandomItems" then "allowed" else nil end, UserId = 1, Name = "Ada" }
	math.randomseed(1812)
	csv("A-controle-tirages.csv", "cas", "mesure", "exact", "tire_300000")
	local function control(zone, box)
		local N = 300000
		local exact = build(zone, { { id = box, order = Rarities.ById[box].Order, q = 1 } }, shared(REF))
		local top = 0
		for _, b in zoneBoxes(zone) do
			top = math.max(top, b.order)
		end
		local incomes = table.create(N)
		local sum, nTop, nTop1t, n250, n10t, nFx = 0, 0, 0, 0, 0, 0
		for i = 1, N do
			drawLuck()
			local luck = drawLuckV2(player, true, nil)
			local content = drawShelfContent(box, zone, luck, nil, nil, nil, nil, player)
			local kg = ItemWeight.Roll(random, luck)
			local income = Formulas.ItemIncome(content.ItemId) * Mutations.IncomeMultiplier(content.Mutation, kg)
			incomes[i] = income
			sum += income
			local isTop = Rarities.ById[content.Rarity].Order >= top
			nTop += if isTop then 1 else 0
			nTop1t += if isTop and kg >= 1000 then 1 else 0
			n250 += if kg >= 250 then 1 else 0
			n10t += if kg >= 10000 then 1 else 0
			nFx += if content.Mutation then 1 else 0
		end
		table.sort(incomes)
		local case = "zone " .. zone .. ", colis " .. box
		local function line(label, a, b)
			csv("A-controle-tirages.csv", case, label, g(a), g(b))
			print(string.format("   %-22s %-34s exact %-12s tiré %-12s", case, label, g(a), g(b)))
		end
		line("revenu moyen (queue lourde : bruit)", mean(exact), sum / N)
		for _, q in { 0.1, 0.5, 0.75, 0.9, 0.99 } do
			line("quantile " .. q * 100 .. " %", quantile(exact, q), incomes[math.ceil(q * N)])
		end
		line("meilleure rareté de la zone (%)", joint(exact, top, 0, nil) * 100, nTop / N * 100)
		line("meilleure rareté ET >= 1 t (%)", joint(exact, top, 1000, nil) * 100, nTop1t / N * 100)
		line(">= 250 kg (%)", W_REF.ge(250) * 100, n250 / N * 100)
		line(">= 10 t (%)", W_REF.ge(10000) * 100, n10t / N * 100)
		line("objet avec effet (%)", (1 - EFFECTS[1].p) * 100, nFx / N * 100)
	end
	print("\nContrôle 2 : 300 000 tirages des vraies fonctions du serveur (drawLuck, drawLuckV2, drawShelfContent, ItemWeight.Roll, Mutations.Roll)")
	control(3, "Uncommon")
	control(6, "Legendary")
	control(1, "Common")
end
