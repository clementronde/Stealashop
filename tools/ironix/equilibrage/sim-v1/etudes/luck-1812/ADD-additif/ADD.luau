---------------------------------------------------------------- LUCK ADDITIVE (Cantin, 18/12 soir)
-- Collé par run-ADD.sh APRÈS harnais.luau, la tête de ref.luau et la tête de S.luau (briques rarD1, build2, effectsP1,
-- mélanges, PROPS, pers), DANS le bloc `do` de S.luau (fermé à la fin de ce fichier). Quatre modèles :
--   PROD    : vrais modules (×N de la table modifiée par la chance achetée, Combine/Bought additif entre serveur et
--             personnel, dose × gamepass, × événement ; LuckRecal + Lockpick pour la série ; Mutations.Roll(serveur) ;
--             rayons OpenLuck.StockOdds).
--   P3xMULT : P3 fusionnée (Config/LuckP3) : boosts multipliés sans plafond × coefficient du crochetage ; D1 ; mutations
--             « exposants par effet » ; rayons K3 (0,4 ; 3 crans).
--   P3+ADD  : proposition. L = (somme des ×N actifs, ou 1) + réussites. L ≤ 5 : barème du crochetage de P3 (indice L − 1) ;
--             L ≥ 5 : x = L − 4 pour la rareté, le poids et la fréquence des mutations (14,2 % × x, plafond 100 %), partage
--             des effets ∝ chance naturelle × x^(T × rang), rang de 0 (Shiny) à 1 (Rainbow). Rayons K(1,1 ; 2 crans).
--   ADD-B   : variante : crochetage compté à part (x = coefficient P3 du crochetage + somme des ×N − 1 dès qu'un bonus est actif).
local P3 = PROPS.P3
local NE = #EFFECTS - 1
local CSUM = 0
for i = 2, #EFFECTS do
	CSUM += EFFECTS[i].p
end
local TILT = 0.5
local SHELF_BETA, SHELF_CAP = 1.1, 2
local function effectsMult(xm) -- P3 fusionnée : sans plafond de Luck ; total > 100 % ramené à 100 % (Shared/LuckP3.EffectChances)
	local out, sum = {}, 0
	for i = 2, #EFFECTS do
		local e = EFFECTS[i]
		local p = e.p * xm ^ (0.20 + 0.05 * (i - 2))
		out[i] = { id = e.id, p = p, m = e.m }
		sum += p
	end
	if sum > 1 then
		for i = 2, #EFFECTS do
			out[i].p /= sum
		end
		sum = 1
	end
	out[1] = { id = "None", p = 1 - sum, m = EFFECTS[1].m }
	return out
end
local function effectsAdd(y) -- y ≥ 1
	local total = math.min(1, CSUM * y)
	local w, sw = {}, 0
	for i = 1, NE do
		w[i] = EFFECTS[i + 1].p * y ^ (TILT * (i - 1) / (NE - 1))
		sw += w[i]
	end
	local out = { { id = "None", p = 1 - total, m = EFFECTS[1].m } }
	for i = 1, NE do
		out[i + 1] = { id = EFFECTS[i + 1].id, p = total * w[i] / sw, m = EFFECTS[i + 1].m }
	end
	return out
end
local function boxesK(zone, fS, beta, cap)
	local odds = ShelfBoxes.ZoneOdds[zone]
	local total, out = 0, {}
	for _, r in RAR do
		local w = odds[r.Id] or 0
		if w > 0 then
			w *= fS ^ (beta * math.min(r.Order - LOW[zone], cap))
			table.insert(out, { id = r.Id, order = r.Order, q = w })
			total += w
		end
	end
	for _, b in out do
		b.q /= total
	end
	return out
end
local function sumN(pf) -- somme des ×N actifs, ou 1 sans rien
	local s = (if pf.pass then 2 else 0) + (if pf.dose then 3 else 0) + (pf.server or 0) + (pf.event or 0) + (pf.admin or 0)
	return if s > 0 then s else 1
end
local function luckAdd(pf)
	return sumN(pf) + (pf.skill or 0)
end
local MODELS = { "PROD", "P3xMULT", "ADD-A-strict", "ADD-B-recommande" }
-- spec : { comps = { { p, lr, lw, xd?, d1? } }, effects, boxes }
local function spec(mi, zone, pf)
	local k = pf.skill or 0
	if mi == 1 then
		local dist = luckDist({ Server = pf.server, Personal = if pers(pf) > 1 then pers(pf) else nil, Event = pf.event }, "actuel")
		local comps
		if pf.noskill then
			comps = shared(dist)
		else
			comps = {}
			for _, c in dist do
				local l = LuckRecal.DrawLuck(c.luck, Lockpick.OpenLuck(c.luck, k))
				table.insert(comps, { p = c.p, lr = l, lw = l })
			end
		end
		return { comps = comps, effects = effectDist(pf.server), boxes = zoneBoxes(zone, pf.server or 1) }
	elseif mi == 2 then
		local B = pers(pf) * (pf.server or 1) * (pf.event or 1)
		local xr, xw, xm = P3.R[k] * B, P3.W[k] * B, P3.M[k] * B
		return { comps = { { p = 1, lr = REF_R * xr, lw = REF_W * xw, xd = xr, d1 = true } }, effects = effectsMult(xm), boxes = boxesK3(zone, pf.server or 1) }
	end
	local xr, xw, effects
	local L = luckAdd(pf)
	if mi == 4 and sumN(pf) > 1 then
		local extra = sumN(pf) - 1
		xr, xw = P3.R[k] + extra, P3.W[k] + extra
		effects = effectsAdd(P3.M[k] + extra)
	elseif L <= 5 then
		xr, xw = P3.R[L - 1], P3.W[L - 1]
		effects = effectsMult(P3.M[L - 1])
	else
		xr, xw = L - 4, L - 4
		effects = effectsAdd(L - 4)
	end
	return { comps = { { p = 1, lr = REF_R * xr, lw = REF_W * xw, xd = xr, d1 = true } }, effects = effects, boxes = boxesK(zone, pf.server or 1, SHELF_BETA, SHELF_CAP), xr = xr }
end
local function partsOf(mi, zone, pf)
	local sp = spec(mi, zone, pf)
	return { { 1, build2(zone, sp.boxes, sp.comps, sp.effects) } }, sp
end
-- Rareté de l'objet d'un colis donné (part de chaque rareté), poids (part de chaque palier).
local function boxRarity(sp, zone, box)
	local out = {}
	for _, c in sp.comps do
		local pr = if c.d1 then rarD1(zone, box, c.lr, c.xd) else rarProbs(zone, box, c.lr)
		for _, r in RAR do
			out[r.Order] = (out[r.Order] or 0) + c.p * (pr[r.Id] or 0)
		end
	end
	return out
end
local function tiersOf(sp)
	local out = table.create(NT, 0)
	for _, c in sp.comps do
		local tc = tierChances(c.lw)
		for t = 1, NT do
			out[t] += c.p * tc[t]
		end
	end
	return out
end
-- a domine b (ordre croissant d'indice = meilleur) : renvoie pire (max de b − a sur les cumuls du haut), mieux (max de a − b)
local function dominance(a, b, lo, hi)
	local ca, cb, worse, better = 0, 0, 0, 0
	for i = hi, lo + 1, -1 do
		ca += a[i] or 0
		cb += b[i] or 0
		worse = math.max(worse, cb - ca)
		better = math.max(better, ca - cb)
	end
	return worse, better
end
local RB = { Rainbow = true }
local function stats(S, zone)
	local mut, rb = 0, 0
	for _, part in S do
		mut += part[1] * effShare(part[2], nil)
		rb += part[1] * effShare(part[2], RB)
	end
	return {
		mean = meanM(S), med = quantM(S, 0.5), p99 = quantM(S, 0.99),
		top = jointM(S, TOP[zone], 0, nil), top1t = jointM(S, TOP[zone], 1000, nil),
		kg250 = jointM(S, 0, 250, nil), t1 = jointM(S, 0, 1000, nil),
		mut = mut, rb = rb, effects = S[1][2].effects,
	}
end
local function inv(p)
	return if p > 0 then g(1 / p) else "jamais"
end

local BOOSTS = {
	{ "aucun", {} },
	{ "x2 permanent", { pass = true } },
	{ "x3 Luck", { dose = true } },
	{ "x2 perm + x3", { pass = true, dose = true } },
	{ "Server x2", { server = 2 } },
	{ "Server x4", { server = 4 } },
	{ "Server x8", { server = 8 } },
	{ "x2 perm + Server x8", { pass = true, server = 8 } },
	{ "x3 + Server x8", { dose = true, server = 8 } },
	{ "x2 perm + x3 + Server x8", { pass = true, dose = true, server = 8 } },
	{ "cumul + Luck Rush x3", { pass = true, dose = true, server = 8, event = 3 } },
	{ "Luck Rush x3 seul", { event = 3 } },
	{ "x2 perm + x3 + Server x2", { pass = true, dose = true, server = 2 } },
	{ "x2 perm + x3 + Server x4", { pass = true, dose = true, server = 4 } },
}
local KS = { 0, 2, 4 }
local R, REFS = {}, {}
for _, zone in ZONES do
	REFS[zone] = stats(partsOf(1, zone, { noskill = true }), zone) -- ancien = PROD sans compétence, sans boost
end
csv("ADD-profils.csv", "modele", "boost", "luck_additive_L", "crochetage", "zone", "revenu_moyen", "mediane", "P99", "moyen_vs_ancien", "mediane_vs_ancien",
	"meilleure_rarete_pct", "meilleure_rarete_et_1t_1surN", "poids_250kg_pct", "poids_1t_pct", "mutes_pct", "rainbow_pct")
csv("ADD-mutations.csv", "modele", "boost", "crochetage", "aucune_pct", "Shiny", "Gold", "Neon", "Diamond", "Glitch", "Hacked", "Rainbow", "multiplicateur_moyen_revenu")
csv("ADD-rarete.csv", "modele", "boost", "crochetage", "zone", "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret")
for mi, model in MODELS do
	R[mi] = {}
	for bi, bo in BOOSTS do
		R[mi][bi] = {}
		for _, k in KS do
			R[mi][bi][k] = {}
			for _, zone in ZONES do
				local pf = table.clone(bo[2])
				pf.skill = k
				local S = partsOf(mi, zone, pf)
				local st = stats(S, zone)
				R[mi][bi][k][zone] = st
				local r = REFS[zone]
				csv("ADD-profils.csv", model, bo[1], luckAdd(pf), k .. "/4", zone, g(st.mean), g(st.med), g(st.p99), f(st.mean / r.mean, 3), f(st.med / r.med, 3),
					f(st.top * 100, 4), inv(st.top1t), f(st.kg250 * 100, 3), f(st.t1 * 100, 4), f(st.mut * 100, 2), f(st.rb * 100, 4))
				local row = { model, bo[1], k .. "/4", zone }
				for _, rar in RAR do
					if rar.Order <= 7 then
						table.insert(row, f(rarityShare(S[1][2], rar.Order) * 100, 3))
					end
				end
				csv("ADD-rarete.csv", table.unpack(row))
				if zone == 3 then
					local e = st.effects
					local cells = { model, bo[1], k .. "/4", f(e[1].p * 100, 2) }
					for i = 2, #e do
						table.insert(cells, f(e[i].p * 100, 4))
					end
					table.insert(cells, f(effectMean(e), 4))
					csv("ADD-mutations.csv", table.unpack(cells))
				end
			end
		end
	end
	print("modele fait : " .. model)
end

---------------------------------------------------------------- tableaux (markdown)
local function fr(s)
	return (string.gsub(s, "%.", ","))
end
local function x(v)
	if v < 10 then
		return "×" .. fr(string.format("%.2f", v))
	elseif v < 100 then
		return "×" .. fr(string.format("%.1f", v))
	end
	return "×" .. string.format("%.0f", v)
end
local function pct(p)
	local v = p * 100
	if v < 0.1 then
		return fr(string.format("%.3f", v)) .. " %"
	elseif v < 10 then
		return fr(string.format("%.2f", v)) .. " %"
	end
	return fr(string.format("%.1f", v)) .. " %"
end
local function oneIn(p)
	if p <= 0 then
		return "jamais"
	end
	local n = 1 / p
	if n < 10 then
		return "1 sur " .. fr(string.format("%.1f", n))
	end
	local d = 10 ^ math.max(math.floor(math.log10(n)) - 2, 0)
	n = math.floor(n / d + 0.5) * d
	local s = string.format("%d", n)
	s = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1 ")))
	s = string.gsub(s, " $", "")
	return "1 sur " .. s
end
local function md(...)
	print("| " .. table.concat({ ... }, " | ") .. " |")
end
local function head(...)
	local cells = { ... }
	md(...)
	local sep = {}
	for i = 1, #cells do
		sep[i] = "---"
	end
	md(table.unpack(sep))
end
local function mm(st, zone)
	return x(st.mean / REFS[zone].mean) .. " / " .. x(st.med / REFS[zone].med)
end
local SHOW = { 1, 2, 3, 4 }

print("\n### T0. Luck additive L de chaque profil (somme des xN, ou 1, + reussites)")
head("Boosts", "0/4", "2/4", "4/4", "x utile 0/4 · 2/4 · 4/4 (rarete)")
for bi, bo in BOOSTS do
	local cells = { bo[1] }
	local xs = {}
	for _, k in KS do
		local pf = table.clone(bo[2])
		pf.skill = k
		table.insert(cells, "×" .. luckAdd(pf))
		local _, sp = partsOf(3, 3, pf)
		table.insert(xs, fr(string.format("%.2f", sp.xr)))
	end
	table.insert(cells, table.concat(xs, " · "))
	md(table.unpack(cells))
end

print("\n### T1. Revenu moyen / median du rayon contre l'ancien joueur gratuit (zones 1 a 6)")
head("Boosts", "Réussites", "Zone", "PROD", "P3 multiplicatif", "Additif strict (A)", "Additif recommandé (B)")
for _, bi in { 1, 2, 3, 4, 5, 6, 7, 10, 11 } do
	for _, k in KS do
		for _, zone in ZONES do
			local row = { BOOSTS[bi][1], k .. "/4", tostring(zone) }
			for mi = 1, 4 do
				table.insert(row, mm(R[mi][bi][k][zone], zone))
			end
			md(table.unpack(row))
		end
	end
end

print("\n### T2. Objets exceptionnels : meilleure rarete de la zone · meilleure rarete d'une tonne et plus (zones 3 et 6), 4/4 puis 0/4")
head("Boosts", "Réussites", "Zone", "PROD", "P3 multiplicatif", "Additif strict (A)", "Additif recommandé (B)")
for _, bi in { 1, 2, 3, 5, 6, 7, 10, 11 } do
	for _, k in { 4, 0 } do
		for _, zone in { 3, 6 } do
			local row = { BOOSTS[bi][1], k .. "/4", tostring(zone) }
			for _, mi in SHOW do
				local st = R[mi][bi][k][zone]
				table.insert(row, oneIn(st.top) .. " · " .. oneIn(st.top1t))
			end
			md(table.unpack(row))
		end
	end
end

print("\n### T3. Mutations : objets mutes / Rainbow")
head("Boosts", "Réussites", "PROD", "P3 multiplicatif", "Additif strict (A)", "Additif recommandé (B)")
for _, bi in { 1, 2, 3, 4, 5, 6, 7, 10, 11 } do
	for _, k in KS do
		local row = { BOOSTS[bi][1], k .. "/4" }
		for _, mi in SHOW do
			local st = R[mi][bi][k][3]
			table.insert(row, pct(st.mut) .. " / " .. pct(st.rb))
		end
		md(table.unpack(row))
	end
end
print("\n### T3b. Detail de chaque mutation a 4/4 (pourcentage des ouvertures)")
head("Boosts", "Modèle", "Aucune", "Shiny", "Gold", "Neon", "Diamond", "Glitch", "Hacked", "Rainbow")
for _, bi in { 1, 3, 5, 6, 7, 10, 11 } do
	for _, mi in SHOW do
		local e = R[mi][bi][4][3].effects
		local row = { BOOSTS[bi][1], MODELS[mi] }
		for i = 1, #e do
			table.insert(row, pct(e[i].p))
		end
		md(table.unpack(row))
	end
end

print("\n### T4. Poids : part des objets de 250 kg et plus / d'une tonne et plus (toutes zones)")
head("Boosts", "Réussites", "PROD", "P3 multiplicatif", "Additif strict (A)", "Additif recommandé (B)")
for _, bi in { 1, 2, 3, 5, 7, 10, 11 } do
	for _, k in KS do
		local row = { BOOSTS[bi][1], k .. "/4" }
		for _, mi in SHOW do
			local st = R[mi][bi][k][3]
			table.insert(row, pct(st.kg250) .. " / " .. pct(st.t1))
		end
		md(table.unpack(row))
	end
end

-- Valeur de chaque achat : seul (contre aucun boost) et ajouté en dernier aux autres achats.
print("\n### T5. Valeur de chaque achat : revenu moyen / median multiplie par... (0/4 · 4/4)")
head("Achat", "Situation", "Zone", "PROD", "P3 multiplicatif", "Additif strict (A)", "Additif recommandé (B)")
csv("ADD-achats.csv", "modele", "achat", "situation", "zone", "crochetage", "moyen_multiplie_par", "mediane_multipliee_par", "meilleure_rarete_multipliee_par", "mutes_multiplie_par", "rainbow_multiplie_par")
local BUYS = { -- nom, profil avec, profil sans
	{ "×2 permanent (199 R$)", "seul", 2, 1 }, { "×2 permanent (199 R$)", "ajouté à ×3 + Server ×8", 10, 9 },
	{ "×3 Luck (79 R$)", "seul", 3, 1 }, { "×3 Luck (79 R$)", "ajouté à ×2 perm + Server ×8", 10, 8 },
	{ "Server ×2 (19 R$)", "seul", 5, 1 }, { "Server ×2 (19 R$)", "ajouté à ×2 perm + ×3", 13, 4 },
	{ "Server ×4 (49 R$)", "seul", 6, 1 }, { "Server ×4 (49 R$)", "ajouté à ×2 perm + ×3", 14, 4 },
	{ "Server ×8 (99 R$)", "seul", 7, 1 }, { "Server ×8 (99 R$)", "ajouté à ×2 perm + ×3", 10, 4 },
	{ "Luck Rush ×3 (événement)", "seul", 12, 1 }, { "Luck Rush ×3 (événement)", "ajouté au cumul des trois achats", 11, 10 },
}
for _, buy in BUYS do
	for _, zone in ZONES do
		local row = { buy[1], buy[2], tostring(zone) }
		for mi = 1, 4 do
			local cell = {}
			for _, k in KS do
				local num, den = R[mi][buy[3]][k][zone], R[mi][buy[4]][k][zone]
				csv("ADD-achats.csv", MODELS[mi], buy[1], buy[2], zone, k .. "/4", f(num.mean / den.mean, 3), f(num.med / den.med, 3), f(num.top / den.top, 3), f(num.mut / den.mut, 3), f(num.rb / den.rb, 3))
				if k ~= 2 then
					table.insert(cell, x(num.mean / den.mean) .. " / " .. x(num.med / den.med))
				end
			end
			table.insert(row, table.concat(cell, " · "))
		end
		if zone == 1 or zone == 3 or zone == 6 then
			md(table.unpack(row))
		end
	end
end

---------------------------------------------------------------- un joueur ×3 a-t-il de meilleures chances, à situation identique ?
-- Toutes zones, tous les colis de la zone, 0/4 à 4/4, quatre situations de départ : rareté (dominance), poids, mutations.
print("\n### T6. x3 Luck contre sans, a situation identique : cas sans aucun gain (sur le nombre de cas)")
head("Modèle", "Rareté : colis sans aucun gain", "dont meilleur colis de la zone", "Rareté : cas en baisse", "Poids : sans gain", "Mutations : sans gain", "Plus petit gain de rareté (points de %, hors nuls)")
csv("ADD-x3.csv", "modele", "situation", "zone", "colis", "crochetage", "gain_rarete_points", "perte_rarete_points", "gain_poids_points", "gain_mutes_points", "gain_rainbow_points")
local SITS = { { "sans autre boost", {} }, { "x2 permanent", { pass = true } }, { "Server x8", { server = 8 } }, { "x2 perm + Server x8", { pass = true, server = 8 } } }
for mi = 1, 4 do
	local cases, noRar, noRarTop, down, noW, noM, minGain = 0, 0, 0, 0, 0, 0, math.huge
	for _, sit in SITS do
		for _, zone in ZONES do
			for k = 0, 4 do
				local a, b = table.clone(sit[2]), table.clone(sit[2])
				a.skill, b.skill = k, k
				b.dose = true
				local sa, sb = spec(mi, zone, a), spec(mi, zone, b)
				local ta, tb = tiersOf(sa), tiersOf(sb)
				local _, wGain = dominance(tb, ta, 0, NT)
				local mutA, mutB = effShare(sa, nil), effShare(sb, nil)
				local rbA, rbB = effShare(sa, RB), effShare(sb, RB)
				for _, box in zoneBoxes(zone) do
					local ra, rb2 = boxRarity(sa, zone, box.id), boxRarity(sb, zone, box.id)
					local worse, better = dominance(rb2, ra, 0, 8)
					cases += 1
					if better < 1e-9 then
						noRar += 1
						if box.order == TOP[zone] then
							noRarTop += 1
						end
					else
						minGain = math.min(minGain, better)
					end
					if worse > 1e-9 then
						down += 1
					end
					if wGain < 1e-9 then
						noW += 1
					end
					if mutB - mutA < 1e-9 and rbB - rbA < 1e-9 then
						noM += 1
					end
					csv("ADD-x3.csv", MODELS[mi], sit[1], zone, box.id, k .. "/4", f(better * 100, 4), f(worse * 100, 4), f(wGain * 100, 4), f((mutB - mutA) * 100, 3), f((rbB - rbA) * 100, 4))
				end
			end
		end
	end
	md(MODELS[mi], noRar .. " / " .. cases, tostring(noRarTop), tostring(down), noW .. " / " .. cases, noM .. " / " .. cases, fr(string.format("%.3f", minGain * 100)))
end

---------------------------------------------------------------- monotonie en L (proposition) : rareté, poids, mutations, toutes zones, tous colis
do
	local bad, checks, minStep = 0, 0, math.huge
	local prev = {}
	for L = 1, 60 do
		local pf = { admin = if L > 1 then L else nil, skill = 0 } -- L = somme (ou 1) + 0 réussite
		for _, zone in ZONES do
			local sp = spec(3, zone, pf)
			local t, e = tiersOf(sp), sp.effects
			local ev = {}
			for i = 1, #e do
				ev[i] = e[i].p
			end
			for _, box in zoneBoxes(zone) do
				local key = zone .. box.id
				local r = boxRarity(sp, zone, box.id)
				local sum = 0
				for _, v in r do
					assert(v >= 0 and v == v)
					sum += v
				end
				assert(math.abs(sum - 1) < 1e-9)
				if prev[key] then
					local w1, b1 = dominance(r, prev[key].r, 0, 8)
					local w2, b2 = dominance(t, prev[key].t, 0, NT)
					local w3, b3 = dominance(ev, prev[key].e, 0, #ev)
					checks += 3
					if w1 > 1e-12 or w2 > 1e-12 or w3 > 1e-12 then
						bad += 1
					end
					if b1 <= 0 or b2 <= 0 or b3 <= 0 then
						bad += 1
						print(string.format("  sans gain : L %d zone %d colis %s (rarete %.2e, poids %.2e, mutation %.2e)", L, zone, box.id, b1, b2, b3))
					end
					minStep = math.min(minStep, b1)
				end
				prev[key] = { r = r, t = t, e = ev }
			end
		end
	end
	print(string.format("\nMonotonie de A (stricte), L = 1 a 60, 6 zones, tous les colis : %d controles, %d defaut(s) ; plus petit gain de rarete d'un point de Luck : %.4f point de %%", checks, bad, minStep * 100))
end

-- Variante B : monotonie par source (somme des bonus S = 1 à 60 à réussites fixes ; réussites 0 à 4 à S fixe).
do
	local bad, checks = 0, 0
	local function snap(zone, pf)
		local sp = spec(4, zone, pf)
		local ev = {}
		for i = 1, #sp.effects do
			ev[i] = sp.effects[i].p
			assert(ev[i] >= 0)
		end
		local rs = {}
		for _, box in zoneBoxes(zone) do
			rs[box.id] = boxRarity(sp, zone, box.id)
		end
		return { t = tiersOf(sp), e = ev, r = rs }
	end
	local function cmp(a, b) -- b doit dominer a strictement
		for id, r in b.r do
			local w1, b1 = dominance(r, a.r[id], 0, 8)
			checks += 1
			if w1 > 1e-12 or b1 <= 0 then
				bad += 1
			end
		end
		local w2, b2 = dominance(b.t, a.t, 0, NT)
		local w3, b3 = dominance(b.e, a.e, 0, #b.e)
		checks += 2
		if w2 > 1e-12 or b2 <= 0 or w3 > 1e-12 or b3 <= 0 then
			bad += 1
		end
	end
	for _, zone in ZONES do
		for k = 0, 4 do
			local prev
			for S = 1, 60 do
				local cur = snap(zone, { admin = if S > 1 then S else nil, skill = k })
				if prev then
					cmp(prev, cur)
				end
				prev = cur
			end
		end
		for _, S in { 1, 2, 3, 5, 8, 13, 16, 40 } do
			local prev
			for k = 0, 4 do
				local cur = snap(zone, { admin = if S > 1 then S else nil, skill = k })
				if prev then
					cmp(prev, cur)
				end
				prev = cur
			end
		end
	end
	print(string.format("Monotonie de la variante B, par source (somme 1 a 60 ; reussites 0 a 4), 6 zones, tous les colis : %d controles, %d defaut(s)", checks, bad))
end

---------------------------------------------------------------- rayons sous Server Luck (rayon seul : contenu = ancien sans boost)
print("\n### T7. Rayons sous Server Luck : revenu moyen du rayon seul (x2 / x4 / x8) et part du colis le plus rare")
head("Zone", "PROD", "P3 fusionnée (K3 : 0,4 ; 3 crans)", "Proposé (1,1 ; 2 crans)", "Colis le plus bas, proposé", "Colis le plus rare : PROD → proposé à ×8")
csv("ADD-rayons.csv", "zone", "server_luck", "regle", "revenu_moyen_rayon_seul_vs_sans", "colis_le_plus_bas_pct", "colis_le_plus_rare_pct")
local function shelfMean(zone, boxes)
	return mean(build2(zone, boxes, shared(REF), EFFECTS))
end
for _, zone in ZONES do
	local base = shelfMean(zone, zoneBoxes(zone, 1))
	local cells = { {}, {}, {} }
	local low, top = {}, ""
	for _, fS in { 2, 4, 8 } do
		local sets = { zoneBoxes(zone, fS), boxesK3(zone, fS), boxesK(zone, fS, SHELF_BETA, SHELF_CAP) }
		for i, bx in sets do
			local ratio = shelfMean(zone, bx) / base
			table.insert(cells[i], x(ratio))
			csv("ADD-rayons.csv", zone, fS, ({ "PROD", "K3", "propose" })[i], f(ratio, 3), f(bx[1].q * 100, 2), f(bx[#bx].q * 100, 4))
		end
		table.insert(low, pct(sets[3][1].q))
		if fS == 8 then
			top = pct(sets[1][#sets[1]].q) .. " → " .. pct(sets[3][#sets[3]].q)
		end
	end
	md(tostring(zone), table.concat(cells[1], " / "), table.concat(cells[2], " / "), table.concat(cells[3], " / "), table.concat(low, " / "), top)
end

---------------------------------------------------------------- un colis, chaque objet (présentation demandée par Cantin) : zone 3
print("\n### T8. Zone 3 : rarete de l'objet par colis (A et B identiques a 4/4 et sans bonus) selon la Luck")
head("Colis", "Rareté de l'objet", "gratuit 0/4 (×1)", "gratuit 4/4 (×5)", "×3 Luck 4/4 (×7)", "Server ×8 4/4 (×12)", "cumul 4/4 (×17)", "cumul + Luck Rush 4/4 (×20)")
for _, box in zoneBoxes(3) do
	local cols = {}
	for _, pf in { { skill = 0 }, { skill = 4 }, { dose = true, skill = 4 }, { server = 8, skill = 4 }, { pass = true, dose = true, server = 8, skill = 4 }, { pass = true, dose = true, server = 8, event = 3, skill = 4 } } do
		table.insert(cols, boxRarity(spec(3, 3, pf), 3, box.id))
	end
	for _, rar in RAR do
		if (cols[1][rar.Order] or 0) > 0 then
			local row = { box.id, rar.Id }
			for _, c in cols do
				table.insert(row, pct(c[rar.Order]))
			end
			md(table.unpack(row))
		end
	end
end
---------------------------------------------------------------- réussite moyenne (hypothèses de l'étude S : niveau 1 et niveau 5), toutes zones
print("\n### T9. Revenu moyen contre l'ancien joueur gratuit selon la reussite au crochetage (sans competence · 0/4 · hyp. niveau 1 · hyp. niveau 5 · 4/4)")
head("Boosts", "Zone", "PROD", "P3 multiplicatif", "Additif strict (A)", "Additif recommandé (B)")
csv("ADD-reussite.csv", "modele", "boost", "zone", "sans_competence", "0/4", "1/4", "2/4", "3/4", "4/4", "hyp_niveau_1", "hyp_niveau_5")
for _, bi in { 1, 2, 3, 4, 5, 6, 7, 10 } do
	for _, zone in ZONES do
		local row = { BOOSTS[bi][1], tostring(zone) }
		for mi = 1, 4 do
			local m = {}
			for k = 0, 4 do
				local pf = table.clone(BOOSTS[bi][2])
				pf.skill = k
				m[k] = meanM((partsOf(mi, zone, pf))) / REFS[zone].mean
			end
			local none = m[0]
			if mi == 1 then
				local pf = table.clone(BOOSTS[bi][2])
				pf.noskill = true
				none = meanM((partsOf(mi, zone, pf))) / REFS[zone].mean
			end
			local n1, n5 = 0, 0
			for k = 0, 4 do
				n1 += KD.N1[k] * m[k]
				n5 += KD.N5[k] * m[k]
			end
			csv("ADD-reussite.csv", MODELS[mi], BOOSTS[bi][1], zone, f(none, 3), f(m[0], 3), f(m[1], 3), f(m[2], 3), f(m[3], 3), f(m[4], 3), f(n1, 3), f(n5, 3))
			table.insert(row, x(none) .. " · " .. x(m[0]) .. " · " .. x(n1) .. " · " .. x(n5) .. " · " .. x(m[4]))
		end
		if zone == 1 or zone == 3 or zone == 6 then
			md(table.unpack(row))
		end
	end
end
end
