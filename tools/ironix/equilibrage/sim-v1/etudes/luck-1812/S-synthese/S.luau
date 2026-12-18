--!nocheck
-- Étude Luck 18/12, SYNTHÈSE : trois propositions simulées. Collé par run-S.sh APRÈS A-reference/harnais.luau et la tête
-- de A-reference/ref.luau (briques exactes de la partie A : vrais modules OpenLuck, ShelfBoxes.ContentWeights, ItemWeight,
-- Mutations, Formulas, LuckRecal, Lockpick ; espérances et quantiles exacts). Rien de src/ n'est modifié : les règles
-- proposées sont appliquées PAR-DESSUS la sortie des vrais modules.
--   Rareté   : ContentWeights(colis, REF_R × xr, zone), puis D1 (partie C) : raretés sous le colis × xr^-0,5.
--   Poids    : ItemWeight.TierChances(REF_W × xw).
--   Mutation : P1 (partie B) : chance naturelle × xm^e, e = 0,20 (Shiny) … 0,50 (Rainbow), xm borné à 100.
--   Rayon    : K3 (partie C) : rareté k crans au-dessus de la plus basse × f^(0,4 × min(k, 3)), f = Server Luck.
--   x = coefficient du crochetage (par caractéristique) × boosts ; x = 1 = 4/4 sans boost = ancienne référence.
--   REF_R, REF_W : Luck fixes équivalentes à l'ancien ×N aléatoire (partie A, section 3).
do
local REF_R, REF_W = 1.66, 1.584
local D1_EXP, K_BETA, K_CAP, MUT_CAP = 0.5, 0.4, 3, 100
local LUCK_CAP = 50 -- règle M : plafond de la Luck totale des boosts (au-dessus du plus gros cumul vendu, 2 × 3 × 8 = 48)
local TOP, LOW = {}, {}
for _, zone in ZONES do
	local hi, lo = 0, 99
	for _, b in zoneBoxes(zone) do
		hi, lo = math.max(hi, b.order), math.min(lo, b.order)
	end
	TOP[zone], LOW[zone] = hi, lo
end

local function rarD1(zone, box, L, xd)
	local weights = ShelfBoxes.ContentWeights(box, L, zone)
	local bo = Rarities.ById[box].Order
	local m = if xd then xd ^ -D1_EXP else 1
	local total, out = 0, {}
	for _, r in RAR do
		local w = weights[r.Id] or 0
		if r.Order < bo then
			w *= m
		end
		out[r.Id] = w
		total += w
	end
	for _, r in RAR do
		out[r.Id] /= total
	end
	return out
end
local function boxesK3(zone, fS)
	local odds = ShelfBoxes.ZoneOdds[zone]
	local total, out = 0, {}
	for _, r in RAR do
		local w = odds[r.Id] or 0
		if w > 0 then
			w *= fS ^ (K_BETA * math.min(r.Order - LOW[zone], K_CAP))
			table.insert(out, { id = r.Id, order = r.Order, q = w })
			total += w
		end
	end
	for _, b in out do
		b.q /= total
	end
	return out
end
local function effectsP1(xm)
	local L = math.min(xm, MUT_CAP)
	local out, sum = {}, 0
	for i = 2, #EFFECTS do
		local e = EFFECTS[i]
		local p = e.p * L ^ (0.20 + 0.05 * (i - 2))
		out[i] = { id = e.id, p = p, m = e.m }
		sum += p
	end
	assert(sum < 1)
	out[1] = { id = "None", p = 1 - sum, m = EFFECTS[1].m }
	return out
end
local itemsCache = {}
local function build2(zone, boxes, comps, effects)
	itemsCache[zone] = itemsCache[zone] or zoneItems(zone)
	local items = itemsCache[zone]
	local A = {}
	for i = 1, #items do
		A[i] = table.create(NT, 0)
	end
	for _, c in comps do
		local tc = tierChances(c.lw)
		local pItem = table.create(#items, 0)
		for _, b in boxes do
			if b.q > 0 then
				local pr = if c.d1 then rarD1(zone, b.id, c.lr, c.xd) else rarProbs(zone, b.id, c.lr)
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
	return { A = A, items = items, effects = effects }
end

-- Mélanges : S = { { w, s } }
local function meanM(S)
	local m = 0
	for _, part in S do
		m += part[1] * mean(part[2])
	end
	return m
end
local function aboveM(S, x)
	local a = 0
	for _, part in S do
		a += part[1] * above(part[2], x)
	end
	return a
end
local function quantM(S, q)
	local lo, hi = math.log(1e-6), math.log(1e30)
	for _ = 1, 60 do
		local mid = (lo + hi) / 2
		if 1 - aboveM(S, math.exp(mid)) < q then
			lo = mid
		else
			hi = mid
		end
	end
	return math.exp((lo + hi) / 2)
end
local function jointM(S, minOrder, kg, set)
	local a = 0
	for _, part in S do
		a += part[1] * joint(part[2], minOrder, kg, set)
	end
	return a
end
local GOOD = { Diamond = true, Glitch = true, Hacked = true, Rainbow = true }
local function effShare(s, set)
	local p = 0
	for _, e in s.effects do
		if (set and set[e.id]) or (not set and e.id ~= "None") then
			p += e.p
		end
	end
	return p
end
-- « Objet intéressant » : meilleure rareté de la zone, OU 250 kg et plus (Huge et plus), OU mutation Diamond ou mieux.
local function interesting(S, zone)
	local p = 0
	for _, part in S do
		local s = part[2]
		local a, b, c = joint(s, TOP[zone], 0, nil), joint(s, 0, 250, nil), joint(s, TOP[zone], 250, nil)
		p += part[1] * (1 - (1 - a - b + c) * (1 - effShare(s, GOOD)))
	end
	return p
end

---------------------------------------------------------------- modèles
local STEP_N1, STEP_N5 = { 0.85, 0.70, 0.50, 0.30 }, { 0.90, 0.85, 0.80, 0.70 }
local function kdist(steps)
	local out, alive = {}, 1
	for k = 0, 3 do
		out[k] = alive * (1 - steps[k + 1])
		alive *= steps[k + 1]
	end
	out[4] = alive
	return out
end
local KD = { N1 = kdist(STEP_N1), N5 = kdist(STEP_N5) }
local function ksOf(skill) -- nil / "none" : pas de compétence ; nombre : réussites ; "N1" / "N5" : hypothèses
	if skill == nil then
		return nil
	elseif type(skill) == "number" then
		return { [skill] = 1 }
	end
	return KD[skill]
end
local function pers(pf)
	return (if pf.dose then 3 else 1) * (if pf.pass then 2 else 1)
end
-- Fonctionnement actuel (ancien = sans compétence ; publié = avec compétence : recalage LuckRecal sur la série).
local function actParts(zone, pf, box)
	local dist = luckDist({ Server = pf.server, Personal = if pers(pf) > 1 then pers(pf) else nil, Event = pf.event }, "actuel")
	local effects = effectDist(pf.server)
	local boxes = if box then { { id = box, q = 1 } } else zoneBoxes(zone, pf.server)
	local ks = ksOf(pf.skill)
	if ks == nil then
		return { { 1, build2(zone, boxes, shared(dist), effects) } }
	end
	local S = {}
	for k = 0, 4 do
		if (ks[k] or 0) > 0 then
			local comps = {}
			for _, c in dist do
				local l = LuckRecal.DrawLuck(c.luck, Lockpick.OpenLuck(c.luck, k))
				table.insert(comps, { p = c.p, lr = l, lw = l })
			end
			table.insert(S, { ks[k], build2(zone, boxes, comps, effects) })
		end
	end
	return S
end
local DOUCE, MOY, FORTE = { [0] = 0.8, 0.85, 0.9, 0.95, 1 }, { [0] = 0.6, 0.7, 0.8, 0.9, 1 }, { [0] = 0.4, 0.55, 0.7, 0.85, 1 }
local MOY2 = {}
for k = 0, 4 do
	MOY2[k] = MOY[k] ^ 2
end
local PROPS = {
	P1 = { R = DOUCE, W = DOUCE, M = DOUCE },
	P2 = { R = MOY, W = MOY, M = MOY },
	P3 = { R = MOY, W = DOUCE, M = MOY2 },
	FORTE = { R = FORTE, W = FORTE, M = FORTE },
}
local function boostOf(pf, rule)
	local p, s, e = pers(pf), pf.server or 1, pf.event or 1
	if rule == "A" then -- comme aujourd'hui sans la table : personnel + serveur (quand les deux sont actifs), × événement
		return (if p > 1 and s > 1 then p + s else p * s) * e
	end
	if rule == "L" then
		return p * s * e -- L : tout se multiplie, sans plafond (pour mémoire)
	end
	return math.min(p * s * e, LUCK_CAP) -- M : tout se multiplie, plafond LUCK_CAP
end
local function propParts(zone, pf, box, prop, rule)
	local B = boostOf(pf, rule)
	local boxes = if box then { { id = box, q = 1 } } else boxesK3(zone, pf.server or 1)
	local ks = ksOf(pf.skill) or { [0] = 1 }
	local S = {}
	for k = 0, 4 do
		if (ks[k] or 0) > 0 then
			local xr, xw, xm = prop.R[k] * B, prop.W[k] * B, prop.M[k] * B
			table.insert(S, { ks[k], build2(zone, boxes, { { p = 1, lr = REF_R * xr, lw = REF_W * xw, xd = xr, d1 = true } }, effectsP1(xm)) })
		end
	end
	return S
end

---------------------------------------------------------------- profils
local BOOSTS = {
	{ "aucun boost", {} },
	{ "x2 Luck permanent", { pass = true } },
	{ "x3 Luck 30 min", { dose = true } },
	{ "x3 + x2 permanent", { dose = true, pass = true } },
	{ "Server x2", { server = 2 } },
	{ "Server x4", { server = 4 } },
	{ "Server x8", { server = 8 } },
	{ "x2 permanent + Server x8", { pass = true, server = 8 } },
	{ "x3 + Server x8", { dose = true, server = 8 } },
	{ "cumul x3 + x2 perm + Server x8", { dose = true, pass = true, server = 8 } },
	{ "cumul + evenement x3", { dose = true, pass = true, server = 8, event = 3 } },
	{ "evenement x3 seul", { event = 3 } },
}
local SKILLS = { { "sans competence", nil }, { "0/4", 0 }, { "1/4", 1 }, { "2/4", 2 }, { "3/4", 3 }, { "4/4", 4 }, { "hyp. niveau 1", "N1" }, { "hyp. niveau 5", "N5" } }
local MODELS = { { "ACT", nil }, { "P1", "M" }, { "P2", "M" }, { "P3", "M" }, { "P1", "A" }, { "P2", "A" }, { "P3", "A" }, { "FORTE", "M" }, { "P2", "L" } }

print(string.format("Hypotheses de reussite : niveau 1 %s -> P(k=0..4) = %.3f %.3f %.3f %.3f %.3f ; niveau 5 -> %.3f %.3f %.3f %.3f %.3f",
	table.concat(STEP_N1, "/"), KD.N1[0], KD.N1[1], KD.N1[2], KD.N1[3], KD.N1[4], KD.N5[0], KD.N5[1], KD.N5[2], KD.N5[3], KD.N5[4]))

local function partsFor(model, rule, zone, pf, box)
	if model == "ACT" then
		return actParts(zone, pf, box)
	end
	return propParts(zone, pf, box, PROPS[model], rule)
end
local function wanted(model, rule, boostIdx, skillName, pf)
	local both = pers(pf) > 1 and (pf.server or 1) > 1
	if rule == "L" then
		return boostIdx == 11 and (skillName == "0/4" or skillName == "4/4")
	end
	if rule == "A" and not both then
		return false -- la règle A ne diffère de M que quand personnel et serveur sont actifs ensemble
	end
	if model == "FORTE" and boostIdx > 1 then
		return false
	end
	if model ~= "ACT" and skillName == "sans competence" then
		return false -- identique à 0/4 dans les propositions
	end
	if boostIdx > 1 and not (skillName == "sans competence" or skillName == "0/4" or skillName == "4/4" or skillName == "hyp. niveau 1") then
		return false
	end
	return true
end

csv("S-profils.csv", "modele", "regle_boosts", "boost", "crochetage", "zone", "colis", "revenu_moyen", "P10", "mediane", "P75", "P90", "P99", "moyen_vs_ancien", "mediane_vs_ancien", "P90_vs_ancien", "P99_vs_ancien",
	"meilleure_rarete_pct", "ge250kg_pct", "ge1t_pct", "ge10t_pct", "mutes_pct", "diamond_ou_mieux_pct", "interessant_pct", "interessant_5_pct", "interessant_10_pct", "interessant_20_pct")
csv("S-mutations.csv", "modele", "regle_boosts", "boost", "crochetage", "aucune", "Shiny", "Gold", "Neon", "Diamond", "Glitch", "Hacked", "Rainbow", "mutes_pct", "multiplicateur_moyen")
csv("S-jackpots.csv", "modele", "regle_boosts", "boost", "crochetage", "zone", "meilleure_rarete_et_1t_1surN", "meilleure_rarete_et_10t_1surN", "rainbow_et_10t_1surN", "meilleure_rarete_2t5_hacked_ou_rainbow_1surN", "P99_9", "part_moyenne_ge10t_pct")
csv("S-objets.csv", "modele", "boost", "crochetage", "zone", "colis", "objet", "rarete", "revenu_10kg", "pct")
local refStat = {}
local function inv(p)
	return if p > 0 then g(1 / p) else "jamais"
end
local RARE = { Hacked = true, Rainbow = true }
local RB = { Rainbow = true }
for mi, md in MODELS do
	local model, rule = md[1], md[2]
	for bi, bo in BOOSTS do
		for _, sk in SKILLS do
			local pf = table.clone(bo[2])
			pf.skill = sk[2]
			if wanted(model, rule, bi, sk[1], pf) then
				for _, zone in ZONES do
					local targets = { false }
					if type(sk[2]) ~= "string" and (bi == 1 or bi == 3 or bi == 7) then
						for _, b in zoneBoxes(zone) do
							table.insert(targets, b.id)
						end
					end
					for _, box in targets do
						local S = partsFor(model, rule, zone, pf, box or nil)
						local key = zone .. "|" .. tostring(box)
						local st = { mean = meanM(S), p10 = quantM(S, 0.1), med = quantM(S, 0.5), p75 = quantM(S, 0.75), p90 = quantM(S, 0.9), p99 = quantM(S, 0.99) }
						if model == "ACT" and bi == 1 and sk[2] == nil then
							refStat[key] = st
						end
						local r = refStat[key]
						local it = interesting(S, zone)
						local mut, good = 0, 0
						for _, part in S do
							mut += part[1] * effShare(part[2], nil)
							good += part[1] * effShare(part[2], GOOD)
						end
						csv("S-profils.csv", model, rule or "actuelle", bo[1], sk[1], zone, box or "rayon", g(st.mean), g(st.p10), g(st.med), g(st.p75), g(st.p90), g(st.p99),
							f(st.mean / r.mean, 3), f(st.med / r.med, 3), f(st.p90 / r.p90, 3), f(st.p99 / r.p99, 3),
							f(jointM(S, TOP[zone], 0, nil) * 100, 4), f(jointM(S, 0, 250, nil) * 100, 3), f(jointM(S, 0, 1000, nil) * 100, 3), f(jointM(S, 0, 10000, nil) * 100, 4),
							f(mut * 100, 2), f(good * 100, 2), f(it * 100, 2), f((1 - (1 - it) ^ 5) * 100, 1), f((1 - (1 - it) ^ 10) * 100, 1), f((1 - (1 - it) ^ 20) * 100, 1))
						if not box then
							local m10 = 0
							for _, part in S do
								local s = part[2]
								local sub = 0
								for i, item in s.items do
									sub += s.A[i][NT] * TIER_INCOME[NT] * item.base
								end
								m10 += part[1] * sub * effectMean(s.effects)
							end
							csv("S-jackpots.csv", model, rule or "actuelle", bo[1], sk[1], zone, inv(jointM(S, TOP[zone], 1000, nil)), inv(jointM(S, TOP[zone], 10000, nil)), inv(jointM(S, 0, 10000, RB)),
								inv(jointM(S, TOP[zone], 2500, RARE)), g(quantM(S, 0.999)), f(m10 / st.mean * 100, 1))
						end
						-- objets : quelques profils parlants, zones 1, 3 et 6
						if (zone == 1 or zone == 3 or zone == 6) and rule ~= "A" and model ~= "FORTE" and (bi == 1 or bi == 3 or bi == 7) and type(sk[2]) ~= "string" then
							local items = S[1][2].items
							for i, item in items do
								local p = 0
								for _, part in S do
									for t = 1, NT do
										p += part[1] * part[2].A[i][t]
									end
								end
								csv("S-objets.csv", model, bo[1], sk[1], zone, box or "rayon", item.name, item.rarity, g(item.base), f(p * 100, 4))
							end
						end
					end
				end
				-- mutations (ne dépendent pas de la zone)
				local S = partsFor(model, rule, 3, pf, nil)
				local row, mut, em = {}, 0, 0
				for j = 1, #EFFECTS do
					local p = 0
					for _, part in S do
						p += part[1] * part[2].effects[j].p
					end
					row[j] = f(p * 100, 3)
					if j > 1 then
						mut += p
					end
				end
				for _, part in S do
					em += part[1] * effectMean(part[2].effects)
				end
				csv("S-mutations.csv", model, rule or "actuelle", bo[1], sk[1], row[1], row[2], row[3], row[4], row[5], row[6], row[7], row[8], f(mut * 100, 2), f(em, 4))
			end
		end
	end
	print("modele fait : " .. model .. " " .. tostring(rule))
end

-- Rayons K3 (rappel) et rareté des colis sous Server Luck : actuel contre K3
csv("S-rayons.csv", "zone", "server_luck", "regle", "colis", "pct")
for _, zone in ZONES do
	for _, fS in { 1, 2, 4, 8 } do
		for _, b in zoneBoxes(zone, fS) do
			csv("S-rayons.csv", zone, fS, "actuelle", b.id, f(b.q * 100, 3))
		end
		for _, b in boxesK3(zone, fS) do
			csv("S-rayons.csv", zone, fS, "K3", b.id, f(b.q * 100, 3))
		end
	end
end
-- Contrôle : 4/4 sans boost des propositions contre l'ancien (rayon)
for _, zone in ZONES do
	local S = propParts(zone, { skill = 4 }, nil, PROPS.P2, "M")
	local r = refStat[zone .. "|false"]
	print(string.format("controle zone %d : 4/4 sans boost / ancien : moyen x%.3f, mediane x%.3f, P90 x%.3f, P99 x%.3f", zone, meanM(S) / r.mean, quantM(S, 0.5) / r.med, quantM(S, 0.9) / r.p90, quantM(S, 0.99) / r.p99))
end
end
