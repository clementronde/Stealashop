--!nocheck
-- Luck additive (règle B validée par Cantin le 18/12 nuit) : simulation légère de la progression des joueurs payants.
-- Lancé par run-PROG.sh (assemblage de sim.sh, plus LuckRecal et Lockpick ; joueur.luau reçoit deux retouches EN MÉMOIRE :
-- J.Colis reçoit le temps de jeu s.t, et la partie peut continuer après la zone 6 jusqu'à la fin de l'arbre).
-- Seul J.Colis (le tirage d'un colis volé) est remplacé : tout le reste est le simulateur sim-v1 et les vrais modules.
--   PROD  : vrais modules publiés (OpenLuck.Combine/Bought/LuckTable/StockOdds, LuckRecal + Lockpick, Mutations.Roll(serveur)),
--           comme le modèle PUB de S-temps.luau, avec dose × gamepass, serveur additif, Luck Rush multiplicatif.
--   ADD-B : règle B (ADDITIF.md, section 3) : S = somme des ×N actifs (1 sans rien), k réussites ; x = c(k) + (S − 1) ;
--           rareté ContentWeights(colis, 1,66 x) + D1 (x^-0,5 sous le colis) ; poids ItemWeight.Roll(1,584 x) ;
--           mutations : sans bonus P3 (naturel × c_M^(0,20 + 0,05 rang)), avec bonus total 14,2 % × x (≤ 100 %),
--           partage ∝ naturel × x^(0,5 rang/(n−1)) ; rayons : × Server^(1,1 × min(crans, 2)).
local Jeu = charge("Outil/jeu")
local Joueur = charge("Outil/joueur")
local ST = charge("Config/SkillTree")
local GRAINES = OPTIONS.Graines
local REF_R, REF_W, D1_EXP, TILT, SHELF_BETA, SHELF_CAP = 1.66, 1.584, 0.5, 0.5, 1.1, 2
local C = { R = { [0] = 0.6, 0.7, 0.8, 0.9, 1 }, W = { [0] = 0.8, 0.85, 0.9, 0.95, 1 }, M = { [0] = 0.36, 0.49, 0.64, 0.81, 1 } }
local STEPS = { N1 = { 0.85, 0.70, 0.50, 0.30 } } -- hypothèse « niveau 1 » des études S et ADD (réussite moyenne)
local SESSION_30 = 1800

local arbreList = {}
for _, sk in ST.List do
	if (sk.Coded or 0) > 0 and sk.HiddenHere ~= true and sk.RequiresRebirth == nil and #sk.Prices > 0 then
		local prices = {}
		for i = 1, sk.Coded do
			prices[i] = sk.Prices[i]
		end
		table.insert(arbreList, { Id = sk.Id, Prices = prices, OpensWhen = sk.OpensWhen })
	end
end
local ARBRE_NIVEAUX = 0
for _, sk in arbreList do
	ARBRE_NIVEAUX += #sk.Prices
end

-- Profil de boosts : { pass, dose, event, server = fonction(t, zone, firstT) -> ×N ou nil }
local function serverOf(pf, t, zone, first)
	local sv = pf.server
	if sv == nil then
		return nil
	elseif type(sv) == "number" then
		return sv
	end
	-- fenêtre de 30 min de jeu à la première ouverture d'un colis de chaque zone listée
	if sv.zones[zone] and first[zone] and t - first[zone] < SESSION_30 then
		return sv.n
	end
	return nil
end

local function monde(model, skill, pf)
	local J = Jeu.Monde({ Env = "prod" })
	local LuckRecal, Lockpick = charge("LuckRecal"), charge("Lockpick")
	assert(LuckRecal.On(), "LuckRecalLockpick attendu allumé")
	local EFF = J.Mutations.Effects
	local NE = #EFF
	local CSUM = 0
	for _, e in EFF do
		CSUM += e.Chance / 100
	end
	local LOW = {}
	for z, odds in J.ShelfBoxes.ZoneOdds do
		local lo = 99
		for _, r in J.Rarities.List do
			if (odds[r.Id] or 0) > 0 then
				lo = math.min(lo, r.Order)
			end
		end
		LOW[z] = lo
	end
	local function hits(rng)
		if type(skill) == "number" then
			return skill
		end
		local k = 0
		for _, p in STEPS[skill] do
			if rng:NextNumber() >= p then
				break
			end
			k += 1
		end
		return k
	end
	local function pickIn(list, rng)
		local total = 0
		for _, row in list do
			total += row[2]
		end
		local roll, last = rng:NextNumber() * total, nil
		for _, row in list do
			if row[2] > 0 then
				last = row[1]
				if roll < row[2] then
					return row[1]
				end
				roll -= row[2]
			end
		end
		return last
	end
	local function ordered(weights, boxOrder, mult)
		local list = {}
		for _, rarity in J.Rarities.List do
			local w = weights[rarity.Id]
			if w and w > 0 then
				table.insert(list, { rarity.Id, if boxOrder and rarity.Order < boxOrder then w * mult else w })
			end
		end
		return list
	end
	local function done(zone, box, rarity, luck, mutation, kg, rng)
		local item = J.Items.Pick(zone, rarity, rng)
		return { Id = item.Id, Rarete = rarity, Ordre = J.Rarities.ById[rarity].Order, Zone = item.Zone or zone, Caisse = box, Chance = luck, Kg = kg, Mutation = mutation, Revenu = J.IncomeOf(item.Id, mutation, kg) }
	end
	local first = {}
	local stats = { colis = 0, server = 0 }
	J.Stats = stats
	if model == "PROD" then
		local personal = (if pf.dose then 3 else 1) * (if pf.pass then 2 else 1)
		function J.Colis(zone, rng, _, t)
			first[zone] = first[zone] or t
			local server = serverOf(pf, t, zone, first)
			stats.colis += 1
			if server then
				stats.server += 1
			end
			local odds = J.ShelfBoxes.ZoneOdds[zone]
			if server and server > 1 then
				odds = J.OpenLuck.StockOdds(odds, J.Rarities.List, server)
			end
			local box = pickIn(ordered(odds), rng)
			local parts = { Server = server, Skill = 1, Personal = if personal > 1 then personal else nil }
			local bought = J.OpenLuck.Bought(parts)
			local entries = J.ShelfOpen.LuckTable
			if bought > 1 then
				entries = J.OpenLuck.LuckTable(J.ShelfOpen.LuckTable, bought)
			end
			local total = 0
			for _, e in entries do
				total += math.max(e.Weight, 0)
			end
			local roll, drawn = rng:NextNumber() * total, 1
			for _, e in entries do
				local w = math.max(e.Weight, 0)
				if w > 0 then
					drawn = math.max(e.Luck, 1)
					if roll < w then
						break
					end
					roll -= w
				end
			end
			local base = J.OpenLuck.Combine({ Table = drawn, Event = pf.event, Server = server, Skill = 1, Personal = parts.Personal })
			local luck = if skill == "sans" then base else LuckRecal.DrawLuck(base, Lockpick.OpenLuck(base, hits(rng)))
			local rarity = pickIn(ordered(J.ShelfBoxes.ContentWeights(box, luck, zone)), rng)
			local mutation = if server and server > 1 then J.Mutations.Roll(rng, server) else J.Mutations.Roll(rng)
			return done(zone, box, rarity, luck, mutation, J.ItemWeight.Roll(rng, luck), rng)
		end
	else
		function J.Colis(zone, rng, _, t)
			first[zone] = first[zone] or t
			local server = serverOf(pf, t, zone, first)
			stats.colis += 1
			if server then
				stats.server += 1
			end
			local S = (if pf.pass then 2 else 0) + (if pf.dose then 3 else 0) + (server or 0) + (pf.event or 0)
			local extra = math.max(S - 1, 0)
			-- rayons
			local odds, list = J.ShelfBoxes.ZoneOdds[zone], {}
			for _, r in J.Rarities.List do
				local w = odds[r.Id] or 0
				if w > 0 then
					if server and server > 1 then
						w *= server ^ (SHELF_BETA * math.min(r.Order - LOW[zone], SHELF_CAP))
					end
					table.insert(list, { r.Id, w })
				end
			end
			local box = pickIn(list, rng)
			local k = if skill == "sans" then 0 else hits(rng)
			local xr, xw, xm = C.R[k] + extra, C.W[k] + extra, C.M[k] + extra
			local rarity = pickIn(ordered(J.ShelfBoxes.ContentWeights(box, REF_R * xr, zone), J.Rarities.ById[box].Order, xr ^ -D1_EXP), rng)
			local u, mutation = rng:NextNumber(), nil
			if extra == 0 then
				for i, e in EFF do
					local p = e.Chance / 100 * xm ^ (0.20 + 0.05 * (i - 1))
					if u < p then
						mutation = { Effect = e.Id }
						break
					end
					u -= p
				end
			else
				local tot = math.min(1, CSUM * xm)
				local w, sw = {}, 0
				for i, e in EFF do
					w[i] = e.Chance * xm ^ (TILT * (i - 1) / (NE - 1))
					sw += w[i]
				end
				for i, e in EFF do
					local p = tot * w[i] / sw
					if u < p then
						mutation = { Effect = e.Id }
						break
					end
					u -= p
				end
			end
			return done(zone, box, rarity, REF_R * xr, mutation, J.ItemWeight.Roll(rng, REF_W * xw), rng)
		end
	end
	return J
end

local function duree(sec)
	if sec == nil then
		return "-"
	end
	local m = math.floor(sec / 60 + 0.5)
	if m < 60 then
		return m .. " min"
	end
	return string.format("%d h %02d", m // 60, m % 60)
end
local function q(t, fr)
	if #t == 0 then
		return nil
	end
	table.sort(t)
	return t[math.clamp(math.floor(fr * (#t - 1) + 0.5) + 1, 1, #t)]
end

local Z46 = { zones = { [4] = true, [5] = true, [6] = true }, n = 8 }
local Z2 = { zones = { [2] = true }, n = 8 }
local CASES = {
	{ "Gratuit sans competence", "sans", {} },
	{ "Gratuit 0/4", 0, {} },
	{ "Gratuit reussite moyenne", "N1", {} },
	{ "Gratuit 4/4", 4, {} },
	{ "Gamepass x2", "N1", { pass = true } },
	{ "x3 Luck en continu", "N1", { dose = true } },
	{ "Server x8 30 min en zone 2", "N1", { server = Z2 } },
	{ "Server x8 30 min a l'arrivee en zones 4, 5, 6", "N1", { server = Z46 } },
	{ "Server x8 en continu (rachete)", "N1", { server = 8 } },
	{ "Tout-achat : x2 + x3 + Server x8 en continu", "N1", { pass = true, dose = true, server = 8 } },
	{ "Tout-achat + Luck Rush x3 en continu", "N1", { pass = true, dose = true, server = 8, event = 3 } },
}
local MAX_APRES = 400 * 3600 -- s de jeu au-delà de la zone 6 pour finir l'arbre

print(string.format("Arbre : %d compétences, %d niveaux achetables (Coded), règle d'achat : prix ≤ 300 s de revenu.", #arbreList, ARBRE_NIVEAUX))
print("CSV|PROGRESSION-PAYANTS.csv|modele;cas;zone;mediane_arrivee_s;Q1_s;Q3_s;duree_zone_mediane_s;revenu_median_a_l_arrivee;part_colis_sous_server")
print("CSV|PROGRESSION-PAYANTS-arbre.csv|modele;cas;zone6_mediane_s;arbre_fini_mediane_s;arbre_fini_Q1_s;arbre_fini_Q3_s;parties_arbre_fini;parties;revenu_median_fin")
for _, case in CASES do
	for _, model in { "PROD", "ADD-B" } do
		local runs, worlds = {}, {}
		local profils
		for seed = 1, GRAINES do
			local J = monde(model, case[2], case[3])
			profils = profils or Joueur.Profils(J)
			local suite = function(out, st)
				local n = 0
				for _, lv in out.Tree do
					n += lv
				end
				if n >= ARBRE_NIVEAUX then
					if out.ArbreFini == nil then
						out.ArbreFini = st.t
					end
					return false
				end
				return true
			end
			local o = { Vitesse = "panneau", Force = "panneau", Arbre = arbreList, ArbreSecondes = 300, Suite = suite, SuiteMax = MAX_APRES, MaxHeures = 3000 }
			runs[seed] = Joueur.Jouer(Jeu, J, profils.Moyen, seed, o)
			runs[seed].ColisStats = J.Stats
		end
		local cells, cellsDur = {}, {}
		local prevMed = 0
		for z = 2, 6 do
			local list, inc, dur = {}, {}, {}
			for _, run in runs do
				local b = run.Z[z].PremierBraquage
				local a = run.Z[z - 1].PremierBraquage
				if b then
					table.insert(list, b.T)
					table.insert(inc, b.Revenu)
					table.insert(dur, b.T - (if z == 2 then 0 else (a and a.T or 0)))
				end
			end
			local med = q(table.clone(list), 0.5)
			local sv = 0
			for _, run in runs do
				sv += run.ColisStats.server / math.max(1, run.ColisStats.colis)
			end
			print(string.format("CSV|PROGRESSION-PAYANTS.csv|%s;%s;%d;%.0f;%.0f;%.0f;%.0f;%.6g;%.3f", model, case[1], z, med or -1, q(table.clone(list), 0.25) or -1, q(table.clone(list), 0.75) or -1, q(dur, 0.5) or -1, q(inc, 0.5) or 0, sv / #runs))
			table.insert(cells, duree(med))
			table.insert(cellsDur, duree(q(dur, 0.5)))
			prevMed = med or prevMed
		end
		local fin, z6, incEnd, nFin = {}, {}, {}, 0
		for _, run in runs do
			table.insert(z6, run.Z[6].PremierBraquage and run.Z[6].PremierBraquage.T or math.huge)
			table.insert(incEnd, run.RevenuFinal)
			if run.ArbreFini then
				nFin += 1
				table.insert(fin, run.ArbreFini)
			else
				table.insert(fin, math.huge)
			end
		end
		local fm = q(table.clone(fin), 0.5)
		print(string.format("CSV|PROGRESSION-PAYANTS-arbre.csv|%s;%s;%.0f;%.0f;%.0f;%.0f;%d;%d;%.6g", model, case[1], q(z6, 0.5), if fm == math.huge then -1 else fm, q(table.clone(fin), 0.25) == math.huge and -1 or q(table.clone(fin), 0.25), q(table.clone(fin), 0.75) == math.huge and -1 or q(table.clone(fin), 0.75), nFin, #runs, q(incEnd, 0.5)))
		print(string.format("%-6s %-46s | arrivée z2..z6 : %s | durée de zone : %s | arbre fini : %s (%d/%d)", model, case[1], table.concat(cells, " | "), table.concat(cellsDur, " | "), if fm == math.huge then "> limite" else duree(fm), nFin, #runs))
	end
end
