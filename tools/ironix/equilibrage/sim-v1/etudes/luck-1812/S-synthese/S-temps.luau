--!nocheck
-- Étude Luck 18/12, synthèse : temps de progression entre zones (sim-v1, joueur moyen, sans boost). Lancé par run-S-temps.sh
-- (même assemblage que sim.sh, avec Shared/LuckRecal et Shared/Lockpick en plus). Seul J.Colis (le tirage d'un colis volé)
-- est remplacé en mémoire par le modèle étudié ; tout le reste est le simulateur sim-v1 et les vrais modules.
local Jeu = charge("Outil/jeu")
local Joueur = charge("Outil/joueur")
local Objectifs = charge("Outil/objectifs")
local GRAINES = OPTIONS.Graines
local REF_R, REF_W, D1_EXP, MUT_CAP = 1.66, 1.584, 0.5, 100
local DOUCE, MOY, FORTE = { [0] = 0.8, 0.85, 0.9, 0.95, 1 }, { [0] = 0.6, 0.7, 0.8, 0.9, 1 }, { [0] = 0.4, 0.55, 0.7, 0.85, 1 }
local MOY2 = {}
for k = 0, 4 do
	MOY2[k] = MOY[k] ^ 2
end
local PROPS = { P1 = { R = DOUCE, W = DOUCE, M = DOUCE }, P2 = { R = MOY, W = MOY, M = MOY }, P3 = { R = MOY, W = DOUCE, M = MOY2 }, FORTE = { R = FORTE, W = FORTE, M = FORTE } }
local STEPS = { N1 = { 0.85, 0.70, 0.50, 0.30 }, N5 = { 0.90, 0.85, 0.80, 0.70 } }

local function monde(model, skill)
	local J = Jeu.Monde({ Env = "prod" })
	local LuckRecal, Lockpick = charge("LuckRecal"), charge("Lockpick")
	assert(LuckRecal.On(), "LuckRecalLockpick attendu allumé")
	assert(math.abs(LuckRecal.DrawLuck(1, Lockpick.OpenLuck(1, 0)) - 1 / 7) < 1e-9, "recalage du crochetage non lu")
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
	if model == "PUB" then
		-- publié, joueur qui a la compétence : ×N de la table (sans boost), recalé par LuckRecal selon la série
		function J.Colis(zone, rng)
			local box = pickIn(ordered(J.ShelfBoxes.ZoneOdds[zone]), rng)
			local entries, total = J.ShelfOpen.LuckTable, 0
			for _, e in entries do
				total += e.Weight
			end
			local roll, drawn = rng:NextNumber() * total, 1
			for _, e in entries do
				drawn = e.Luck
				if roll < e.Weight then
					break
				end
				roll -= e.Weight
			end
			local base = J.OpenLuck.Combine({ Table = drawn })
			local luck = LuckRecal.DrawLuck(base, Lockpick.OpenLuck(base, hits(rng)))
			local rarity = pickIn(ordered(J.ShelfBoxes.ContentWeights(box, luck, zone)), rng)
			local mutation = J.Mutations.Roll(rng)
			return done(zone, box, rarity, luck, mutation, J.ItemWeight.Roll(rng, luck), rng)
		end
	elseif model ~= "ANC" then
		local prop = PROPS[model]
		function J.Colis(zone, rng)
			local box = pickIn(ordered(J.ShelfBoxes.ZoneOdds[zone]), rng)
			local k = hits(rng)
			local xr, xw, xm = prop.R[k], prop.W[k], math.min(prop.M[k], MUT_CAP)
			local rarity = pickIn(ordered(J.ShelfBoxes.ContentWeights(box, REF_R * xr, zone), J.Rarities.ById[box].Order, xr ^ -D1_EXP), rng)
			local u, mutation = rng:NextNumber() * 100, nil
			for i, e in J.Mutations.Effects do
				local p = e.Chance * xm ^ (0.20 + 0.05 * (i - 1))
				if u < p then
					mutation = { Effect = e.Id }
					break
				end
				u -= p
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
local CASES = {
	{ "ANC", 4, "Ancien = publie sans competence" },
	{ "PUB", 0, "Publie, competence, 0/4 toujours" }, { "PUB", "N1", "Publie, competence, hyp. niveau 1" }, { "PUB", "N5", "Publie, competence, hyp. niveau 5" },
	{ "P1", 0, "P1 Douce, sans competence (0/4)" }, { "P1", "N1", "P1 Douce, hyp. niveau 1" },
	{ "P2", 0, "P2 Moyenne, sans competence (0/4)" }, { "P2", "N1", "P2 Moyenne, hyp. niveau 1" }, { "P2", "N5", "P2 Moyenne, hyp. niveau 5" },
	{ "P3", 0, "P3 Par caracteristique, sans competence (0/4)" }, { "P3", "N1", "P3 Par caracteristique, hyp. niveau 1" },
	{ "FORTE", 0, "Forte, sans competence (0/4)" }, { "FORTE", "N1", "Forte, hyp. niveau 1" },
	{ "P2", 4, "Propositions, 4/4 toujours" },
}
print("CSV|S-temps.csv|cas;zone;premier_braquage_Q1_s;mediane_s;Q3_s;mediane_lisible;revenu_median_a_l_arrivee;objectif_s")
for _, case in CASES do
	local J = monde(case[1], case[2])
	local profils = Joueur.Profils(J)
	local runs = {}
	for seed = 1, GRAINES do
		runs[seed] = Joueur.Jouer(Jeu, J, profils.Moyen, seed, { Vitesse = "panneau", Force = "panneau" })
	end
	local cells = {}
	for z = 2, #J.Zones do
		local list, inc = {}, {}
		for _, run in runs do
			local b = run.Z[z].PremierBraquage
			if b then
				table.insert(list, b.T)
				table.insert(inc, b.Revenu)
			end
		end
		table.sort(list)
		table.sort(inc)
		local function q(t, fr)
			return t[math.clamp(math.floor(fr * (#t - 1) + 0.5) + 1, 1, #t)]
		end
		print(string.format("CSV|S-temps.csv|%s;%d;%.0f;%.0f;%.0f;%s;%.6g;%d", case[3], z, q(list, 0.25), q(list, 0.5), q(list, 0.75), duree(q(list, 0.5)), q(inc, 0.5), Objectifs.Zones[z]))
		table.insert(cells, duree(q(list, 0.5)))
	end
	print(string.format("%-48s | %s", case[3], table.concat(cells, " | ")))
end
