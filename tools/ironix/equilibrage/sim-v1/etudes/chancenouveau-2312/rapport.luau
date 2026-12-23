--!nocheck
-- Rapport de l'étude (voir lance.sh). Temps de JEU depuis la toute première arrivée : le simulateur commence quand l'objet du tuto
-- est exposé, Decalage s après l'arrivée. Colis 1 du tuto : imposé, avant le départ du simulateur. Premier colis volé ensuite : la
-- « 2e caisse », chance imposée ×10 (Tutorial.SecondBoxLuck). Les suivants : débutant sans crochetage (0 réussite), avec ou sans ×2.
local Jeu, Joueur = charge("Outil/jeu"), charge("Outil/joueur")
local LuckP3, ST = charge("LuckP3"), charge("Config/SkillTree")
local FACTOR = charge("Config/NewPlayerLuck").Factor
local J = Jeu.Monde({ Env = "prod" })
local G = OPTIONS.Graines
local arbre = {}
for _, sk in ST.List do
	if (sk.Coded or 0) > 0 and sk.HiddenHere ~= true and sk.RequiresRebirth == nil and #sk.Prices > 0 then
		table.insert(arbre, { Id = sk.Id, Prices = sk.Prices, OpensWhen = sk.OpensWhen })
	end
end
local function pick(weights, rng)
	local total, last = 0, nil
	for _, r in J.Rarities.List do
		total += weights[r.Id] or 0
	end
	local roll = rng:NextNumber() * total
	for _, r in J.Rarities.List do
		local w = weights[r.Id] or 0
		if w > 0 then
			last = r.Id
			if roll < w then
				return last
			end
			roll -= w
		end
	end
	return last
end
local SECOND = charge("Config/Tutorial").SecondBoxLuck
local cas -- { Limite = s de jeu, Decalage = s, Ouverts = { heures } }
function J.Colis(zone, rng, _, t)
	local at = t + cas.Decalage
	table.insert(cas.Ouverts, at)
	local box = pick(J.ShelfBoxes.ZoneOdds[zone], rng)
	local rarity, mutation, kg
	if #cas.Ouverts == 1 and zone == 1 then
		rarity = pick(J.ShelfBoxes.ContentWeights(box, SECOND, zone), rng)
		local item = J.Items.Pick(zone, rarity, rng)
		mutation, kg = J.Mutations.Roll(rng), J.ItemWeight.Roll(rng, SECOND)
		return { Id = item.Id, Rarete = rarity, Ordre = J.Rarities.ById[rarity].Order, Zone = item.Zone or zone, Caisse = box, Kg = kg, Mutation = mutation, Revenu = J.IncomeOf(item.Id, mutation, kg) }
	end
	local x = LuckP3.Lucks(if at < cas.Limite then FACTOR else 1, 0, 4)
	rarity = pick(LuckP3.ContentWeights(box, x.Rarity, zone), rng)
	local item = J.Items.Pick(zone, rarity, rng)
	mutation = LuckP3.RollEffect(rng, x.Mutation, x.MutationFloor)
	kg = J.ItemWeight.Roll(rng, LuckP3.WeightLuck(x.Weight))
	return { Id = item.Id, Rarete = rarity, Ordre = J.Rarities.ById[rarity].Order, Zone = item.Zone or zone, Caisse = box, Kg = kg, Mutation = mutation, Revenu = J.IncomeOf(item.Id, mutation, kg) }
end
local function q(list, f)
	table.sort(list)
	return if #list == 0 then 0 else list[math.clamp(math.floor(f * (#list - 1) + 0.5) + 1, 1, #list)]
end
local function mean(list)
	local s = 0
	for _, v in list do
		s += v
	end
	return s / math.max(#list, 1)
end
local MARKS = { 300, 900, 2100 }
local function play(profil, guide, decalage, limite)
	local runs = {}
	for seed = 1, G do
		cas = { Limite = limite, Decalage = decalage, Ouverts = {} }
		local o = { MaxHeures = 0.75, Heure = (seed * 0.6180339887 % 1) * (J.Night.DayDuration + J.Night.NightDuration), Vitesse = "panneau", Force = "panneau", Timeline = {}, TimelineMax = 2700, NextMark = 1, Arbre = arbre, ArbreSecondes = 300, Tuto = true, TutoSpec = { Mode = "jeu" }, Guide = guide, CadeauFin = { Id = "Z3_Hoverboard", T = 180 }, ArmesSecondes = 300 }
		-- relevé toutes les 60 s à partir de 60 - decalage % 60, pour tomber juste aux minutes de jeu
		o.NextMark = 60 - decalage % 60
		local out = Joueur.Jouer(Jeu, J, profil, seed, o)
		local at = {}
		for _, s in o.Timeline do
			at[math.floor(s.T + decalage + 0.5)] = s
		end
		runs[seed] = { At = at, Ouverts = cas.Ouverts, Z = out.Z }
	end
	return runs
end
local function zoneAt(run, z, decalage)
	local b = run.Z[z].PremierBraquage
	return if b then b.T + decalage else 2700 + decalage
end
local profils = Joueur.Profils(J)
print(`{G} parties par ligne, mêmes graines avec et sans ; argent = gagné depuis le début (dépensé + en poche)`)
for _, who in { { "débutant", profils.Debutant }, { "moyen", profils.Moyen } } do
	for _, guide in { true, false } do
		for _, decalage in { 60, 120, 180 } do
			local base = play(who[2], guide, decalage, 0)
			print(`\n## {who[1]}, {if guide then "suit la barre" else "ne la suit pas"}, objet du tuto exposé à {decalage // 60} min de jeu`)
			for _, limite in { 300, 600, 900, 1800 } do
				local runs = play(who[2], guide, decalage, limite)
				local open, useful, none, cells = {}, {}, 0, {}
				for seed, run in runs do
					local n, u = 0, 0
					for i, t in run.Ouverts do
						if t < limite then
							n += 1
							if i > 1 then
								u += 1
							end
						end
					end
					table.insert(open, n)
					table.insert(useful, u)
					if u == 0 then
						none += 1
					end
				end
				for _, m in MARKS do
					local a, b, ia, ib = {}, {}, {}, {}
					for seed, run in runs do
						local s0, s1 = base[seed].At[m], run.At[m]
						if s0 and s1 then
							table.insert(a, s0.Cash + s0.Spent)
							table.insert(b, s1.Cash + s1.Spent)
							table.insert(ia, s0.Income)
							table.insert(ib, s1.Income)
						end
					end
					table.insert(cells, string.format("%d min : argent méd. %s -> %s, revenu méd. %s -> %s $/s", m // 60, J.Format.short(q(a, 0.5)), J.Format.short(q(b, 0.5)), J.Format.short(q(ia, 0.5)), J.Format.short(q(ib, 0.5))))
				end
				for _, z in { 2, 3 } do
					local a, b, faster = {}, {}, 0
					for seed, run in runs do
						local t0, t1 = zoneAt(base[seed], z, decalage), zoneAt(run, z, decalage)
						table.insert(a, t0)
						table.insert(b, t1)
						if math.abs(t1 - t0) > 5 then
							faster += 1
						end
					end
					table.insert(cells, string.format("zone %d méd. %.1f -> %.1f min, moy. %.2f -> %.2f (change dans %d %% des parties)", z, q(a, 0.5) / 60, q(b, 0.5) / 60, mean(a) / 60, mean(b) / 60, math.floor(100 * faster / G + 0.5)))
				end
				print(string.format("×%d pendant %d min : colis ouverts %.1f après l'objet du tuto, dont %.1f à la chance cachée (aucun dans %d %% des parties)", FACTOR, limite // 60, mean(open), mean(useful), math.floor(100 * none / G + 0.5)))
				for _, c in cells do
					print("   " .. c)
				end
			end
		end
	end
end
