
---------------------------------------------------------------- ARBITRAGES (Cantin, 18/12, après le choix de P3)
-- Collé par run-ARB.sh APRÈS harnais.luau, la tête de ref.luau et la tête de S.luau (jusqu'à « profils » : briques
-- rarD1, boxesK3, effectsP1, build2, mélanges, PROPS, pers), DANS le bloc `do` de S.luau (fermé à la fin de ce fichier).
-- Quatre combinaisons, toutes sur P3 (rareté 60→100 %, poids 80→100 %, mutations 36→100 %) :
--   P3        : cumul « tout se multiplie », plafond ×50 ; mutations P1 de l'étude B (exposants par effet).
--   P3+RD     : rendements décroissants : B ≤ 16 inchangé ; au-dessus 16 + (B − 16) × 0,5 ; plafond ×50. Appliqué au
--               cumul des boosts AVANT les coefficients du crochetage.
--   P3+MS     : mutations « P2 » de l'étude B : total = 50 % / (1 + 2,52 × L^-0,5), partage ∝ c × L^(0,6 × rang / 6).
--   P3+RD+MS  : les deux.
-- Publié : vrais modules (×N de la table, LuckRecal + Lockpick pour la série, Mutations.Roll, OpenLuck.StockOdds).
local function dr(b)
	if b <= 16 then
		return b
	end
	return math.min(16 + (b - 16) * 0.5, 50)
end
assert(dr(24) == 20 and dr(48) == 32 and dr(144) == 50 and dr(16) == 16)
local NE = #EFFECTS - 1
local CSUM = 0
for i = 2, #EFFECTS do
	CSUM += EFFECTS[i].p
end
local function effectsB2(xm)
	local T = 0.5 / (1 + (0.5 - CSUM) / CSUM * xm ^ -0.5)
	local w, sw = {}, 0
	for i = 1, NE do
		w[i] = EFFECTS[i + 1].p * xm ^ (0.6 * (i - 1) / (NE - 1))
		sw += w[i]
	end
	local out = { { id = "None", p = 1 - T, m = EFFECTS[1].m } }
	for i = 1, NE do
		out[i + 1] = { id = EFFECTS[i + 1].id, p = T * w[i] / sw, m = EFFECTS[i + 1].m }
	end
	return out
end
do
	local a, b = effectsB2(8), effectsP1(8)
	print(string.format("controle mutations a L = 8 : B-P2 mutes %.2f %% Rainbow %.3f %% (etude B : 26,4 / 0,924) ; P1 mutes %.2f %% Rainbow %.3f %% (25,1 / 0,566)",
		(1 - a[1].p) * 100, a[#a].p * 100, (1 - b[1].p) * 100, b[#b].p * 100))
	assert(a[#a].id == "Rainbow")
end

local COMBOS = {
	{ id = "P3", dr = false, ms = false },
	{ id = "P3+RD", dr = true, ms = false },
	{ id = "P3+MS", dr = false, ms = true },
	{ id = "P3+RD+MS", dr = true, ms = true },
}
local function shelfOf(pf)
	if pf.shelf ~= nil then
		return pf.shelf
	end
	return pf.server or 1
end
-- pf.shelf : Server Luck sous laquelle le rayon a été tiré (défaut : celle de l'ouverture).
local function pubParts(zone, pf)
	local dist = luckDist({ Server = pf.server, Personal = if pers(pf) > 1 then pers(pf) else nil, Event = pf.event }, "actuel")
	local effects = effectDist(pf.server)
	local boxes = zoneBoxes(zone, shelfOf(pf))
	if pf.skill == nil then
		return { { 1, build2(zone, boxes, shared(dist), effects) } }
	end
	local comps = {}
	for _, c in dist do
		local l = LuckRecal.DrawLuck(c.luck, Lockpick.OpenLuck(c.luck, pf.skill))
		table.insert(comps, { p = c.p, lr = l, lw = l })
	end
	return { { 1, build2(zone, boxes, comps, effects) } }
end
local function rawBoost(pf)
	return pers(pf) * (pf.server or 1) * (pf.event or 1)
end
local function boostC(pf, combo)
	local raw = rawBoost(pf)
	return if combo.dr then dr(raw) else math.min(raw, 50)
end
local P3 = PROPS.P3
local function newParts(zone, pf, combo)
	local B = boostC(pf, combo)
	local k = pf.skill or 0
	local xr, xw, xm = P3.R[k] * B, P3.W[k] * B, P3.M[k] * B
	local effects = if combo.ms then effectsB2(xm) else effectsP1(xm)
	return { { 1, build2(zone, boxesK3(zone, shelfOf(pf)), { { p = 1, lr = REF_R * xr, lw = REF_W * xw, xd = xr, d1 = true } }, effects) } }
end
local RB = { Rainbow = true }
local function stats(S, zone)
	local mut, rb, em = 0, 0, 0
	for _, part in S do
		mut += part[1] * effShare(part[2], nil)
		rb += part[1] * effShare(part[2], RB)
	end
	return {
		mean = meanM(S), med = quantM(S, 0.5), p99 = quantM(S, 0.99),
		top = jointM(S, TOP[zone], 0, nil), top1t = jointM(S, TOP[zone], 1000, nil), top10t = jointM(S, TOP[zone], 10000, nil),
		mut = mut, rb = rb,
	}
end

local BOOSTS = {
	{ "aucun boost", {} },
	{ "x2 permanent", { pass = true } },
	{ "x3 Luck", { dose = true } },
	{ "x3 + x2 permanent", { dose = true, pass = true } },
	{ "Server x2", { server = 2 } },
	{ "Server x4", { server = 4 } },
	{ "Server x8", { server = 8 } },
	{ "x2 permanent + Server x8", { pass = true, server = 8 } },
	{ "x3 + Server x8", { dose = true, server = 8 } },
	{ "cumul x3 + x2 perm + Server x8", { dose = true, pass = true, server = 8 } },
	{ "cumul + evenement x3", { dose = true, pass = true, server = 8, event = 3 } },
	{ "Server x8 + evenement x3 (sans achat perso)", { server = 8, event = 3 } },
	{ "x3 + x2 permanent + Server x4", { dose = true, pass = true, server = 4 } },
}
local ZS = { 1, 3, 6 }
local KS = { 0, 2, 4 }
local MODELS = { "Publie", "P3", "P3+RD", "P3+MS", "P3+RD+MS" }
local function partsOf(mi, zone, pf)
	if mi == 1 then
		return pubParts(zone, pf)
	end
	return newParts(zone, pf, COMBOS[mi - 1])
end
local REFS = {}
for _, zone in ZS do
	REFS[zone] = stats(pubParts(zone, {}), zone) -- ancien = publié sans compétence, sans boost
end
local function inv(p)
	return if p > 0 then g(1 / p) else "jamais"
end
csv("ARB-combinaisons.csv", "modele", "boost", "luck_boosts_brute", "luck_boosts_retenue", "crochetage", "zone", "revenu_moyen", "mediane", "P99", "moyen_vs_ancien", "mediane_vs_ancien", "P99_vs_ancien",
	"meilleure_rarete_pct", "meilleure_rarete_1surN", "meilleure_rarete_et_1t_1surN", "meilleure_rarete_et_10t_1surN", "mutes_pct", "rainbow_pct", "rainbow_1surN")
local R = {}
for mi, model in MODELS do
	R[mi] = {}
	for bi, bo in BOOSTS do
		R[mi][bi] = {}
		for _, k in KS do
			R[mi][bi][k] = {}
			for _, zone in ZS do
				local pf = table.clone(bo[2])
				pf.skill = k
				local st = stats(partsOf(mi, zone, pf), zone)
				R[mi][bi][k][zone] = st
				local r = REFS[zone]
				local kept = if mi == 1 then "" else g(boostC(pf, COMBOS[mi - 1]))
				csv("ARB-combinaisons.csv", model, bo[1], rawBoost(pf), kept, k .. "/4", zone, g(st.mean), g(st.med), g(st.p99), f(st.mean / r.mean, 3), f(st.med / r.med, 3), f(st.p99 / r.p99, 3),
					f(st.top * 100, 4), inv(st.top), inv(st.top1t), inv(st.top10t), f(st.mut * 100, 2), f(st.rb * 100, 3), inv(st.rb))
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
	if v < 2 then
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
	local d = 10 ^ math.max(math.floor(math.log10(n)) - 2, 0)
	n = math.floor(n / d + 0.5) * d
	local s = string.format("%d", n)
	s = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1 ")))
	s = string.gsub(s, "^ ", "")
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

print("\n### T1. Revenu moyen / median du rayon par rapport a l'ancien joueur sans boost")
head("Boosts (Luck brute)", "Zone", "Réussites", "Publié", "P3", "P3 + RD", "P3 + MS", "P3 + RD + MS")
for _, bi in { 1, 7, 9, 10, 11, 12 } do
	for _, zone in ZS do
		for _, k in KS do
			local row = { BOOSTS[bi][1] .. " (×" .. rawBoost(BOOSTS[bi][2]) .. ")", tostring(zone), k .. "/4" }
			for mi = 1, #MODELS do
				table.insert(row, mm(R[mi][bi][k][zone], zone))
			end
			md(table.unpack(row))
		end
	end
end

print("\n### T2. Zone 6 : Secret, et Secret d'une tonne et plus (une ouverture sur N)")
head("Boosts", "Réussites", "Publié", "P3", "P3 + RD", "P3 + MS", "P3 + RD + MS")
for _, bi in { 1, 3, 7, 9, 10, 11, 12 } do
	for _, k in KS do
		local row = { BOOSTS[bi][1], k .. "/4" }
		for mi = 1, #MODELS do
			local st = R[mi][bi][k][6]
			table.insert(row, oneIn(st.top) .. " · " .. oneIn(st.top1t))
		end
		md(table.unpack(row))
	end
end

print("\n### T3. Mutations : objets mutes / Rainbow (toutes zones)")
head("Boosts", "Réussites", "Publié", "P3 (= P3 + RD si différent)", "P3 + MS (= P3 + RD + MS si différent)")
for _, bi in { 1, 2, 3, 5, 6, 7, 9, 10, 11, 12 } do
	for _, k in KS do
		local function cell(mi)
			local st = R[mi][bi][k][3]
			return pct(st.mut) .. " / " .. pct(st.rb)
		end
		local a, b, c, d = cell(2), cell(3), cell(4), cell(5)
		md(BOOSTS[bi][1], k .. "/4", cell(1), if a == b then a else a .. " (RD : " .. b .. ")", if c == d then c else c .. " (RD : " .. d .. ")")
	end
end

-- Valeur de chaque achat : seul (contre aucun boost) et ajouté en dernier au cumul des deux autres (4/4).
print("\n### T4. Valeur de chaque achat, a 4/4 : revenu moyen / median multiplie par...")
head("Achat", "Zone", "", "Publié", "P3", "P3 + RD", "P3 + MS", "P3 + RD + MS")
csv("ARB-achats.csv", "modele", "achat", "zone", "crochetage", "situation", "moyen_multiplie_par", "mediane_multipliee_par")
local BUYS = {
	{ "×2 permanent (199 R$)", 2, 9 }, -- seul : profil 2 ; ajouté à : profil 9 (×3 + Server ×8) -> cumul 10
	{ "×3 Luck (79 R$)", 3, 8 },
	{ "Server ×8 (99 R$)", 7, 4 },
}
for _, buy in BUYS do
	for _, zone in ZS do
		for _, mode in { "seul", "ajouté au cumul des deux autres" } do
			local row = { buy[1], tostring(zone), mode }
			for mi = 1, #MODELS do
				for _, k in KS do
					local num = if mode == "seul" then R[mi][buy[2]][k][zone] else R[mi][10][k][zone]
					local den = if mode == "seul" then R[mi][1][k][zone] else R[mi][buy[3]][k][zone]
					csv("ARB-achats.csv", MODELS[mi], buy[1], zone, k .. "/4", mode, f(num.mean / den.mean, 3), f(num.med / den.med, 3))
					if k == 4 then
						table.insert(row, x(num.mean / den.mean) .. " / " .. x(num.med / den.med))
					end
				end
			end
			md(table.unpack(row))
		end
	end
end

---------------------------------------------------------------- rayons déjà remplis
-- Code réel : les rayons ne sont tirés qu'au démarrage et à chaque tombée de la nuit (NightCycleService ->
-- StoreHeistService.RefillAll ; drawRarity lit la Server Luck À CET INSTANT) ; un colis pris ne revient pas avant la nuit ;
-- acheter une Server Luck ne retire aucun colis. Durées lues dans Config/Night et Config/Monetization.
local Night = loadNode(cfg.Night)
local LUCK_S = 30 * 60
for _, p in Monetization.Products do
	if p.Key == "ServerLuck8" then
		LUCK_S = p.LuckMinutes * 60
	end
end
local DAY, NIGHT, SHORT = Night.DayDuration, Night.NightDuration, Night.EmptyCorridorRemaining
print(string.format("\nRayons : jour %d s, nuit %d s (couloir vide : %d s), Server Luck %d s", DAY, NIGHT, SHORT, LUCK_S))
-- Horloge : tombée de la nuit à t = 0 (rayons tirés), aube à `night`, jour jusqu'à night + DAY. Renvoie, pour un achat
-- réparti selon `buyDay` et des ouvertures selon `openNight` :
--   boostOld : temps d'ouverture sous le boost avec un rayon tiré AVANT l'achat ; boostNew : avec un rayon tiré sous le
--   boost ; after : temps d'ouverture APRÈS le boost avec un rayon encore tiré sous le boost (reste gratuit).
local function shelfTimes(night, buyDay, openNight)
	local cycle = night + DAY
	local step = 1
	local n, old, new, after = 0, 0, 0, 0
	for s = 0, cycle - 1, 5 do -- instant de l'achat dans le cycle
		if not buyDay or s >= night then
			n += 1
			for t = s, s + LUCK_S + cycle - 1, step do
				local phase = t % cycle
				if openNight or phase >= night then
					local drawn = t - phase -- dernière tombée de la nuit
					if t < s + LUCK_S then
						if drawn >= s then
							new += step
						else
							old += step
						end
					elseif drawn >= s and drawn < s + LUCK_S then
						after += step
					end
				end
			end
		end
	end
	return old / n, new / n, after / n
end
csv("ARB-rayons.csv", "hypothese", "ouvertures_sous_boost_rayon_ancien_s", "ouvertures_sous_boost_rayon_booste_s", "part_rayon_ancien_pct", "ouvertures_apres_boost_rayon_booste_s")
local HYP = {
	{ "achat a un instant quelconque, ouvertures de jour", NIGHT, false, false },
	{ "achat de jour, ouvertures de jour (central)", NIGHT, true, false },
	{ "achat de jour, ouvertures de jour, nuits ecourtees (couloir vide)", SHORT, true, false },
	{ "achat et ouvertures a tout instant, nuit comprise", NIGHT, false, true },
}
local central
for i, h in HYP do
	local old, new, after = shelfTimes(h[2], h[3], h[4])
	csv("ARB-rayons.csv", h[1], f(old, 0), f(new, 0), f(old / (old + new) * 100, 1), f(after, 0))
	print(string.format("  %s : sous boost %d s sur rayon ancien + %d s sur rayon booste (ancien = %.1f %%) ; apres le boost, %d s sur rayon booste", h[1], old, new, old / (old + new) * 100, after))
	if i == 2 then
		central = { old = old, new = new, after = after }
	end
end
-- Bénéfice de la Server Luck sur ses 30 min : hypothèse de l'étude (rayon toujours regarni sous le boost) contre le
-- rythme réel (mélange pondéré par le temps d'ouverture ; le reste gratuit après le boost est donné à part).
print("\n### T5. Server Luck seule, 4/4 : benefice pendant le boost (moyen / median contre l'ancien sans boost)")
head("Boost", "Zone", "Modèle", "Étude : rayon regarni", "Rayon d'avant l'achat (jusqu'à la nuit)", "Réel, moyenne des 30 min", "Écart sur le moyen", "Après le boost, rayon encore boosté")
csv("ARB-rayons-benefice.csv", "boost", "zone", "modele", "crochetage", "regarni_moyen", "regarni_mediane", "ancien_rayon_moyen", "ancien_rayon_mediane", "reel_moyen", "reel_mediane", "ecart_moyen_pct", "apres_boost_moyen", "apres_boost_mediane", "secret_et_1t_regarni_1surN", "secret_et_1t_reel_1surN")
local wOld = central.old / (central.old + central.new)
for _, sv in { 2, 4, 8 } do
	for _, zone in ZS do
		for _, mi in { 1, 2, 5 } do
			for _, k in KS do
				local full = partsOf(mi, zone, { server = sv, skill = k })
				local oldS = partsOf(mi, zone, { server = sv, shelf = 1, skill = k })
				local aft = partsOf(mi, zone, { shelf = sv, skill = k })
				local mix = { { 1 - wOld, full[1][2] }, { wOld, oldS[1][2] } }
				local r = REFS[zone]
				local a, b, c, d = stats(full, zone), stats(oldS, zone), stats(mix, zone), stats(aft, zone)
				csv("ARB-rayons-benefice.csv", "Server x" .. sv, zone, MODELS[mi], k .. "/4", f(a.mean / r.mean, 3), f(a.med / r.med, 3), f(b.mean / r.mean, 3), f(b.med / r.med, 3), f(c.mean / r.mean, 3), f(c.med / r.med, 3),
					f((c.mean / a.mean - 1) * 100, 1), f(d.mean / r.mean, 3), f(d.med / r.med, 3), inv(a.top1t), inv(c.top1t))
				if k == 4 and (sv == 8 or zone == 6) then
					md("Server ×" .. sv, tostring(zone), MODELS[mi], mm(a, zone), mm(b, zone), mm(c, zone), fr(string.format("%+.0f %%", (c.mean / a.mean - 1) * 100)), mm(d, zone))
				end
			end
		end
	end
end
end
