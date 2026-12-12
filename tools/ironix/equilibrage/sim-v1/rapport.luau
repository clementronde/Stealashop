--!nocheck
-- sim-v1 : rapport. Lancé par sim.sh (après SOURCES, OPTIONS, le chargeur commun, Outil/jeu, Outil/joueur,
-- Outil/objectifs). MODE = temps | cadeau | arme | reperes | tout.

local Jeu = charge("Outil/jeu")
local Joueur = charge("Outil/joueur")
local Objectifs = charge("Outil/objectifs")

local GRAINES = OPTIONS.Graines
local VITESSE = OPTIONS.Vitesse
local FORCE = OPTIONS.Force

local function duree(sec)
	if sec == nil then
		return "—"
	end
	if sec < 60 then
		return string.format("%.0f s", sec)
	end
	local m = math.floor(sec / 60 + 0.5)
	if m < 60 then
		return `{m} min`
	end
	return string.format("%d h %02d", m // 60, m % 60)
end
local function quartiles(list)
	if #list == 0 then
		return nil
	end
	local t = table.clone(list)
	table.sort(t)
	local function q(f)
		return t[math.clamp(math.floor(f * (#t - 1) + 0.5) + 1, 1, #t)]
	end
	return { Min = t[1], Q1 = q(0.25), Med = q(0.5), Q3 = q(0.75), Max = t[#t], N = #t }
end
local function ligne(cells)
	print("| " .. table.concat(cells, " | ") .. " |")
end
local function money(J, v)
	return "$" .. J.Format.short(v)
end

-- Monde de la candidate (ou de l'environnement choisi).
local J = Jeu.Monde({ Env = OPTIONS.Env })
local profils, gainInfo = Joueur.Profils(J)
local P = if OPTIONS.Profil == "chanceux" then profils.Chanceux else profils.Moyen
local O = { Vitesse = VITESSE, Force = FORCE, ArmesSecondes = if OPTIONS.Achats == "armes" then 300 else nil }

local function enTete()
	print(`# sim-v1 — économie candidate V1`)
	print("")
	print(`- **Commit** : {OPTIONS.Commit}{if OPTIONS.Sale ~= "" then " (" .. OPTIONS.Sale .. ")" else ""}`)
	print(`- **Environnement** : {if J.Env == "v1" then "PROD + interrupteurs de la candidate V1 allumés en mémoire" elseif J.Env == "dev" then "jeu DEV (tous les …Dev)" else "PROD tel quel"}`)
	print(`- **Catalogue** : {if J.Rarities.CatalogV3 then "v3" else "v2"} ({#J.Items.List} objets au catalogue)`)
	if J.Env == "v1" then
		print("- **Interrupteurs allumés** (ligne `Nom = false` → `true` de Config/Features, en mémoire) :")
		for _, row in Jeu.BouquetV1 do
			print(`  - \`{row[1]}\` : {row[2]}`)
		end
		print("- **Pas allumés** (rien de ce qu'ils changent n'est simulé) : " .. table.concat(Jeu.HorsSimulation, ", "))
	end
	print(`- **Lu par les modules** : table {J.Etat.EconomyVersion}{if J.Etat.WeightIncomeV2 then " bis (poids V2)" else ""}, catalogue v3 {tostring(J.Etat.CatalogueV3)}, chance R2 {tostring(J.Etat.LuckModelV2)}, additive {tostring(J.Etat.LuckAdditive)}, renaissance permise {tostring(J.Etat.RebirthAllowed)} (non simulée)`)
	print(`- **Profil simulé** : {P.Id} — {P.Texte}. Gain du tapis ×{string.format("%.3f", P.Gain)} (TapBonus du jeu = {gainInfo.TapBonus}, bulle moyenne ×{string.format("%.2f", gainInfo.BulleMoyenne)} toutes les {gainInfo.BulleDelai} s).`)
	print(`- **Graines** : {GRAINES} parties, graines 1 à {GRAINES} ; flux séparés par usage (colis, autres hasards, cadeaux).`)
	print("- **Jalons, par zone** (relevés séparément, aucun n'est « la » définition) :")
	print("  - *panneau* : première fois que la Speed affichée atteint `SpeedRequired` de la zone ;")
	print("  - *ouverte* : le joueur a la vitesse voulue (ligne suivante) et vient d'acheter le kit le moins cher qui casse la vitrine ;")
	print("  - *(a) premier objet* : premier objet de cette zone possédé, cadeau compris (provenance notée) ;")
	print("  - *(b) premier braquage* : premier objet que le joueur a lui-même pris dans un magasin de la zone et rapporté en zone safe (aide notée : zone 6 = à deux, le partenaire au kit). C'est la définition des temps historiques (9 min… 22 h 31).")
	if VITESSE == "panneau" then
		print("- **HYPOTHÈSE DE SPEED (à signaler)** : le simulateur IMPOSE encore la Speed du panneau (`SpeedRequired`) pour ouvrir une zone et donc pour y braquer. Dans le jeu, les arches ne bloquent personne et le vigile de l'option A ne rattrape pas à la moitié du panneau : cette barrière est une hypothèse du joueur simulé, pas une règle du jeu. `VITESSE=aucune` la retire.")
	else
		print("- **Hypothèse de Speed** : aucune Speed exigée (`VITESSE=aucune`) ; la Speed ne sert qu'à la marche (trajets).")
	end
	print(`- **Force** : {if FORCE == "panneau" then "le kit du panneau (`AdvisedDamage`) ; zone 6 : le partenaire est aussi au kit" else "le minimum qui casse dans le chrono (coups entiers, régénération)"}.`)
	print("- **Pas simulés** : fourgon, camion, Fortune Tower, roue, récompenses (sauf le cadeau du mode `cadeau`), quêtes, vol entre joueurs, poursuite (rattrapé 8 % au hasard), longueur réelle des trajets, renaissance.")
	print(`- **Objectifs de design** (fichier à part, objectifs.luau ; jamais recalculés) : z2 {duree(Objectifs.Zones[2])}, z3 {duree(Objectifs.Zones[3])}, z4 {duree(Objectifs.Zones[4])}, z5 {duree(Objectifs.Zones[5])}, z6 {duree(Objectifs.Zones[6])} ; zone 6 visée {Objectifs.ZoneSixCible}.`)
	print("")
end

local function partie(Jm, seed, extra)
	local o = table.clone(O)
	for k, v in extra or {} do
		o[k] = v
	end
	return Joueur.Jouer(Jeu, Jm, P, seed, o)
end

local function toutesParties(Jm, extra)
	local runs = {}
	for seed = 1, GRAINES do
		runs[seed] = partie(Jm, seed, extra)
	end
	return runs
end

local function champ(runs, z, f)
	local list = {}
	for _, run in runs do
		local v = f(run.Z[z])
		if v ~= nil then
			table.insert(list, v)
		end
	end
	return list
end

local function tableauTemps(runs, titre)
	print(`### {titre}`)
	print("")
	ligne({ "Zone", "Panneau (méd.)", "Ouverte (méd.)", "(a) 1er objet (méd.)", "(b) 1er braquage : min", "Q1", "médiane", "Q3", "max", "Objectif" })
	ligne({ "---", "---", "---", "---", "---", "---", "---", "---", "---", "---" })
	for z = 2, #J.Zones do
		local b = quartiles(champ(runs, z, function(Z)
			return Z.PremierBraquage and Z.PremierBraquage.T
		end))
		local function med(f)
			local q = quartiles(champ(runs, z, f))
			return if q then duree(q.Med) else "—"
		end
		ligne({
			tostring(z),
			med(function(Z) return Z.Panneau end),
			med(function(Z) return Z.Ouverte end),
			med(function(Z) return Z.PremierObjet and Z.PremierObjet.T end),
			duree(b and b.Min), duree(b and b.Q1), "**" .. duree(b and b.Med) .. "**", duree(b and b.Q3), duree(b and b.Max),
			duree(Objectifs.Zones[z]),
		})
	end
	local done = #champ(runs, #J.Zones, function(Z) return Z.PremierBraquage and Z.PremierBraquage.T end)
	print("")
	print(`Parties qui atteignent la zone 6 (b) : {done} sur {#runs}. Zone 6 (b) : {(function()
		local list = champ(runs, #J.Zones, function(Z) return Z.PremierBraquage end)
		return if #list > 0 then list[1].Aide else "—"
	end)()}.`)
	print("")
end

-- Graine de référence : celle dont le temps (b) de la zone 6 est la médiane des parties.
local function graineMediane(runs)
	local list = {}
	for seed, run in runs do
		local b = run.Z[#J.Zones].PremierBraquage
		table.insert(list, { seed, if b then b.T else math.huge })
	end
	table.sort(list, function(a, b) return a[2] < b[2] end)
	return list[(#list + 1) // 2][1]
end

local baseRuns = nil
local function base()
	if baseRuns == nil then
		baseRuns = toutesParties(J, nil)
	end
	return baseRuns
end

------------------------------------------------------------------------------------------------- temps
local function modeTemps()
	print("## Temps de progression")
	print("")
	tableauTemps(base(), `{P.Id}, {GRAINES} parties`)
	local ref = graineMediane(base())
	print(`Graine de référence (médiane de la zone 6) : **{ref}**.`)
	print("")
	local run = base()[ref]
	ligne({ "Zone", "(b) à", "Speed", "Tapis", "Présentoirs", "Revenu", "Dégâts", "Argent", "Braquages" })
	ligne({ "---", "---", "---", "---", "---", "---", "---", "---", "---" })
	for z = 2, #J.Zones do
		local b = run.Z[z].PremierBraquage
		if b then
			ligne({ tostring(z), duree(b.T), J.Format.short(b.Speed), tostring(b.Tapis), tostring(b.Presentoirs), money(J, b.Revenu) .. "/s", J.Format.short(b.Degats), money(J, b.Argent), tostring(b.Braquages) })
		end
	end
	print("")
end

------------------------------------------------------------------------------------------------- cadeau
local function modeCadeau()
	local reward = J.Rewards.Daily[#J.Rewards.Daily]
	assert(reward.Kind == "Box" and reward.BoxRarity, "Rewards.Daily[J7] n'est plus un colis de rareté")
	local zoneCadeau = OPTIONS.CadeauZone
	local ref = if OPTIONS.Graine > 0 then OPTIONS.Graine else graineMediane(base())
	print(`## Caisse « {reward.BoxRarity} ou mieux » reçue en zone {zoneCadeau} (graine {ref})`)
	print("")
	print(`Cadeau : \`Rewards.Daily[{#J.Rewards.Daily}]\` (Kind = Box, BoxRarity = {reward.BoxRarity}, MinZone = {reward.MinZone}), donné comme RewardService → UnboxService.GiveBoxRarityItem, juste après le premier braquage réussi en zone {zoneCadeau} (les deux parcours sont identiques jusque-là). Zone tirée = max(meilleure zone des objets, MinZone, ShelfBoxes.FirstZone[{reward.BoxRarity}] = {J.ShelfBoxes.FirstZone[reward.BoxRarity]}).`)
	print("")
	local cad = partie(J, ref, { Cadeau = { Zone = zoneCadeau, Reward = reward }, Journal = true })
	assert(cad.Cadeau, "aucun cadeau donné (zone jamais atteinte ?)")
	local k = cad.Cadeau.Braquage
	local traceA, traceB = { [k + 1] = true }, { [k + 1] = true }
	local sans = partie(J, ref, { Journal = true, Trace = traceA })
	cad = partie(J, ref, { Cadeau = { Zone = zoneCadeau, Reward = reward }, Journal = true, Trace = traceB })
	local g = cad.Cadeau
	local it = g.Item
	print(`- **Objet reçu** : {it.Id} ({it.Rarete}, zone {it.Zone}), mutation {if it.Mutation then it.Mutation.Effect else "aucune"}, **sans poids** (GiveBoxRarityItem n'en pose pas : 10 kg de référence, ×1) : {money(J, it.Revenu)}/s.`)
	print(`- **Revenu** juste avant : {money(J, g.Avant)}/s ; juste après : **{money(J, g.Apres)}/s** (×{J.Format.short(g.Apres / math.max(g.Avant, 1))}). À {duree(g.Etat.T)} de jeu, argent en poche {money(J, g.Etat.Cash)}, Speed {J.Format.short(g.Etat.Speed)}.`)
	-- Achats rendus possibles : ce qu'il paie en 1 min et en 10 min de ce revenu (sans rien vendre), et en vendant l'objet.
	local pawn = J.Pawn.PriceFactor * it.Revenu
	local function achats(budget)
		local list = {}
		local lvl = g.Etat.Level
		local left = budget
		while lvl < J.TapisMax and J.TapisCouts[lvl + 1] <= left do
			left -= J.TapisCouts[lvl + 1]
			lvl += 1
		end
		if lvl > g.Etat.Level then
			table.insert(list, `tapis {g.Etat.Level + 1} → {lvl + 1}`)
		end
		for z = g.Etat.Zone + 1, #J.Zones do
			local Z = J.Zones[z]
			local cost = 0
			for i, tool in J.Armes do
				if tool.Id == Z.Kit[1] and not g.Etat.Tools[i] then
					cost += tool.Price
				end
			end
			local auraId = J.Cosmetics.Current(Z.Kit[2])
			for i, aura in J.Auras do
				if aura.Id == auraId and not g.Etat.Auras[i] then
					cost += aura.Price
				end
			end
			if cost <= budget then
				table.insert(list, `kit de la zone {z} ({money(J, cost)})`)
			end
		end
		return if #list > 0 then table.concat(list, ", ") else "rien de plus"
	end
	print(`- **Achats rendus possibles** (chacun seul, sur le budget indiqué ; tapis : niveaux enchaînés) : avec 1 min du nouveau revenu ({money(J, g.Apres * 60)}) : {achats(g.Apres * 60)} ; avec 10 min ({money(J, g.Apres * 600)}) : {achats(g.Apres * 600)} ; en revendant l'objet au receleur ({J.Pawn.PriceFactor} × $/s = {money(J, pawn)}) : {achats(pawn + g.Etat.Cash)}.`)
	print("")
	print("**Contrôle des tirages** : colis ordinaire n° " .. tostring(k + 1) .. " (le premier après le cadeau), mêmes nombres de base dans les deux parcours :")
	print("")
	local ta, tb = traceA[k + 1], traceB[k + 1]
	ligne({ "", "Sans caisse", "Avec caisse" })
	ligne({ "---", "---", "---" })
	ligne({ "à", duree(ta and ta.T), duree(tb and tb.T) })
	ligne({ "zone du braquage", tostring(ta and ta.Zone), tostring(tb and tb.Zone) })
	for i = 1, math.max(#(ta and ta.Tirages or {}), #(tb and tb.Tirages or {})) do
		ligne({ `tirage {i}`, string.format("%.6f", ta and ta.Tirages[i] or -1), string.format("%.6f", tb and tb.Tirages[i] or -1) })
	end
	ligne({ "objet", ta and `{ta.Item.Id} ({ta.Item.Rarete}, {string.format("%.1f", ta.Item.Kg)} kg)` or "—", tb and `{tb.Item.Id} ({tb.Item.Rarete}, {string.format("%.1f", tb.Item.Kg)} kg)` or "—" })
	print("")
	-- Divergence : premier achat différent et premier braquage dans une autre zone.
	local function premierEcart(la, lb, cle)
		for i = 1, math.max(#la, #lb) do
			local a, b = la[i], lb[i]
			if a == nil or b == nil or cle(a) ~= cle(b) then
				return i, a, b
			end
		end
		return nil
	end
	local i, a, b = premierEcart(sans.Achats, cad.Achats, function(x) return x.Name end)
	if i then
		print(`- **Divergence des achats** : achat n° {i} — sans caisse {a and (a.Name .. " à " .. duree(a.T)) or "—"} ; avec caisse {b and (b.Name .. " à " .. duree(b.T)) or "—"}.`)
	end
	local j, ja, jb = premierEcart(sans.Journal, cad.Journal, function(x) return x.Zone end)
	if j then
		print(`- **Divergence des braquages** : braquage réussi n° {j} — sans caisse zone {ja and ja.Zone or "—"} à {duree(ja and ja.T)} ; avec caisse zone {jb and jb.Zone or "—"} à {duree(jb and jb.T)}. Les deux parcours sont identiques jusqu'au cadeau ({duree(g.Etat.T)}) ; ensuite le revenu ×{J.Format.short(g.Apres / math.max(g.Avant, 1))} paie plus tôt tapis et kits, donc les braquages changent de zone plus tôt (le colis n° {k + 1} lui-même garde ses nombres).`)
	end
	print("")
	ligne({ "Zone", "(a) 1er objet sans caisse", "(a) avec caisse", "(b) 1er braquage perso sans caisse", "(b) avec caisse" })
	ligne({ "---", "---", "---", "---", "---" })
	for z = 2, #J.Zones do
		local function obj(run)
			local x = run.Z[z].PremierObjet
			return if x then `{duree(x.T)} ({x.Source})` else "—"
		end
		local function br(run)
			local x = run.Z[z].PremierBraquage
			return if x then `{duree(x.T)} ({x.Aide})` else "—"
		end
		ligne({ tostring(z), obj(sans), obj(cad), br(sans), br(cad) })
	end
	print("")
	-- Sur toutes les graines.
	local list = {}
	for seed = 1, GRAINES do
		list[seed] = partie(J, seed, { Cadeau = { Zone = zoneCadeau, Reward = reward } })
	end
	print(`Sur {GRAINES} parties (médianes) :`)
	print("")
	ligne({ "Zone", "(b) sans caisse", "(b) avec caisse", "(a) avec caisse : part venue du cadeau" })
	ligne({ "---", "---", "---", "---" })
	for z = 2, #J.Zones do
		local qa = quartiles(champ(base(), z, function(Z) return Z.PremierBraquage and Z.PremierBraquage.T end))
		local qb = quartiles(champ(list, z, function(Z) return Z.PremierBraquage and Z.PremierBraquage.T end))
		local fromGift = #champ(list, z, function(Z) return Z.PremierObjet and Z.PremierObjet.Source == "cadeau" and true or nil end)
		ligne({ tostring(z), duree(qa and qa.Med), duree(qb and qb.Med), `{fromGift} sur {GRAINES}` })
	end
	local gains = {}
	for _, run in list do
		if run.Cadeau then
			table.insert(gains, run.Cadeau.Apres / math.max(1, run.Cadeau.Avant))
		end
	end
	local q = quartiles(gains)
	print("")
	print(`Revenu après ÷ avant le cadeau : min ×{J.Format.short(q.Min)}, médiane ×{J.Format.short(q.Med)}, max ×{J.Format.short(q.Max)}.`)
	print("")
end

------------------------------------------------------------------------------------------------- arme
-- Jeux de valeurs proposés pour la Shovel (zone 3, entre Crowbar et Hammer, Clément L-579). Prix = { table 1 (PROD),
-- table 2 (a497, sans poids V2 : pris égal à la table 2 bis faute de règle), table 2 bis (V1) }.
local SHOVELS = {
	{ Nom = "A — la Crowbar sans aura", Id = "Shovel", Power = 150, Apres = "Crowbar", Zone = 3, Order = 3.1, Prix = { 5_000, 2_500_000, 2_500_000 } },
	{ Nom = "B — confort, juste après la Crowbar", Id = "Shovel", Power = 200, Apres = "Crowbar", Zone = 3, Order = 3.1, Prix = { 12_000, 9_000_000, 9_000_000 } },
	{ Nom = "C — palier vers la zone 4", Id = "Shovel", Power = 300, Apres = "Crowbar", Zone = 3, Order = 3.1, Prix = { 25_000, 30_000_000, 30_000_000 } },
}

local function modeArme()
	print("## Arme candidate de zone 3 (Shovel) contre la Crowbar")
	print("")
	local ref = if OPTIONS.Graine > 0 then OPTIONS.Graine else graineMediane(base())
	local run = base()[ref]
	-- Moment : achat du kit de la zone 3 dans la partie de référence.
	local tKit = run.Z[3].Ouverte
	local etat = nil
	local rerun = partie(J, ref, { MaxHeures = tKit / 3600 })
	etat = rerun.Etat
	local owned = {}
	for i, aura in J.Auras do
		if etat.auras[i] then
			table.insert(owned, aura.Id)
		end
	end
	local income = rerun.RevenuFinal
	print(`Partie de référence : graine {ref}. Le joueur ouvre la zone 3 à **{duree(tKit)}** (achat du kit) : revenu {money(J, income)}/s, argent {money(J, etat.cash)}, auras possédées : {if #owned > 0 then table.concat(owned, ", ") else "aucune"}.`)
	print("")
	print(`Vitrine de la zone 3 : {J.Zones[3].WindowHP} PV, régénération {J.Balance.Window.RegenPerSecond * 100} %/s, {J.Balance.Hit.MaxHitsPerSecond} coups/s, chrono {J.Balance.Window.BreakTimer} s ; kit du panneau {J.Zones[3].Kit[1]} × {J.Zones[3].Kit[2]} = {J.Zones[3].AdvisedDamage}.`)
	print("")
	-- Auras « accessibles » : possédées, et celles qu'il peut payer à ce moment avec son argent + 10 min de revenu.
	local budget = etat.cash + 600 * income
	local function aurasVues()
		local list = { { "aucune", 1, 0 } }
		for i, aura in J.Auras do
			if aura.Multiplier <= 5 then
				table.insert(list, { aura.Id .. (if etat.auras[i] then " (possédée)" elseif aura.Price <= budget then " (payable)" else " (hors de portée)"), aura.Multiplier, if etat.auras[i] then 0 else aura.Price })
			end
		end
		return list
	end
	local function casseLigne(Jm, nom, power)
		local cells = { nom .. ` ({power})` }
		for _, a in aurasVues() do
			local coups, t, marge = Jm.Casse(3, power * a[2], 1)
			table.insert(cells, if coups then `{coups} coups, {string.format("%.1f", t)} s, marge {string.format("%.1f", marge)} s` else "ne casse pas")
		end
		return cells
	end
	local head = { "Arme" }
	local sep = { "---" }
	for _, a in aurasVues() do
		table.insert(head, a[1] .. ` ×{a[2]}`)
		table.insert(sep, "---")
	end
	ligne(head)
	ligne(sep)
	local crowbar = J.Tools.ById.Crowbar
	ligne(casseLigne(J, "Crowbar", crowbar.Power))
	for _, s in SHOVELS do
		ligne(casseLigne(J, "Shovel " .. string.sub(s.Nom, 1, 1), s.Power))
	end
	print("")
	print("(« marge » = temps restant au chrono de police au coup qui casse ; coups comptés un par un, le premier à t = 0.)")
	print("")
	-- Durée moyenne d'un braquage autour de ce moment : temps de jeu de la zone 2 ÷ braquages faits en zone 2.
	local nz2 = 0
	for _, h in partie(J, ref, { Journal = true, MaxHeures = tKit / 3600 }).Journal do
		if h.Zone == 2 then
			nz2 += 1
		end
	end
	local perHeist = if nz2 > 0 then (tKit - (run.Z[2].Ouverte or 0)) / nz2 else math.huge
	ligne({ "Jeu", "Power", "Prix t1 / t2 bis", "Payée en (revenu du moment)", "Coût en braquages", "Kit z3 le moins cher choisi", "(b) z3 méd.", "(b) z4 méd.", "(b) z6 méd.", "Achat retardé (graine " .. ref .. ", s'il l'achète dès la zone 3)" })
	ligne({ "---", "---", "---", "---", "---", "---", "---", "---", "---", "---" })
	local function meds(runs)
		local out = {}
		for _, z in { 3, 4, 6 } do
			local q = quartiles(champ(runs, z, function(Z) return Z.PremierBraquage and Z.PremierBraquage.T end))
			table.insert(out, duree(q and q.Med))
		end
		return out
	end
	local mb = meds(base())
	ligne({ "Crowbar (jeu)", tostring(crowbar.Power), `{J.Format.short(J.Economy.Tables[1].ToolPrices.Crowbar)} / {J.Format.short(crowbar.Price)}`, duree(crowbar.Price / income), string.format("%.1f", crowbar.Price / income / perHeist), "Crowbar + Fire", mb[1], mb[2], mb[3], "—" })
	for _, s in SHOVELS do
		local Js = Jeu.Monde({ Env = OPTIONS.Env, Arme = s })
		local shovel = Js.Tools.ById.Shovel
		local runsKit = {}
		for seed = 1, GRAINES do
			runsKit[seed] = Joueur.Jouer(Jeu, Js, P, seed, O)
		end
		-- kit choisi en zone 3 dans la partie de référence
		local choisi = {}
		for _, a in runsKit[ref].Achats do
			if a.Zone == 2 and (a.Kind == "Arme" or a.Kind == "Aura") then
				table.insert(choisi, a.Name)
			end
		end
		local m = meds(runsKit)
		-- achat forcé dès la zone 3 : premier achat retardé par rapport à la partie sans arme
		local forced = Joueur.Jouer(Jeu, Js, P, ref, { Vitesse = VITESSE, Force = FORCE, AchatArme = "Shovel" })
		local baseRun = base()[ref] -- le jeu d'aujourd'hui, sans la Shovel, même graine
		local retard = "aucun"
		local tBuy = nil
		for _, a in forced.Achats do
			if a.Name == "Shovel" then
				tBuy = a.T
			end
		end
		if tBuy then
			-- Achats de la partie sans la Shovel faits après son achat et avant l'entrée en zone 4 : le premier qui arrive
			-- plus tard dans la partie avec la Shovel, et le plus grand retard.
			local z4 = baseRun.Z[4].Ouverte or math.huge
			local first, worst = nil, nil
			for _, a in baseRun.Achats do
				if a.T >= tBuy and a.T <= z4 and a.Name ~= "Shovel" then
					for _, b in forced.Achats do
						if b.Name == a.Name then
							local d = b.T - a.T
							if d > 1 and first == nil then
								first = { a.Name, a.T, b.T }
							end
							if worst == nil or d > worst[3] - worst[2] then
								worst = { a.Name, a.T, b.T }
							end
							break
						end
					end
				end
			end
			local function f(x)
				return if x then `{x[1]} {duree(x[2])} → {duree(x[3])} ({if x[3] >= x[2] then "+" else "−"}{duree(math.abs(x[3] - x[2]))})` else "aucun"
			end
			retard = `premier : {f(first)} ; plus grand avant la zone 4 : {f(worst)}`
		end
		local mf = meds({ forced })
		ligne({ s.Nom, tostring(shovel.Power), `{J.Format.short(s.Prix[1])} / {J.Format.short(shovel.Price)}`, duree(shovel.Price / income), string.format("%.1f", shovel.Price / income / perHeist), table.concat(choisi, " + "), m[1], m[2], m[3], retard .. (if tBuy then ` ; achetée à {duree(tBuy)} ; z6 de cette partie {mf[3]} (sans : {duree(baseRun.Z[6].PremierBraquage and baseRun.Z[6].PremierBraquage.T)})` else " (jamais payée)") })
	end
	print("")
	print(`« Coût en braquages » = temps pour gagner le prix au revenu du moment ÷ durée moyenne d'un braquage de zone 2 dans la partie de référence ({string.format("%.0f", perHeist)} s, trajets, casse, ouverture et entraînement entre deux braquages compris : {nz2} braquages réussis en zone 2 avant le kit de la zone 3).`)
	print("")
end

------------------------------------------------------------------------------------------------- reperes
local function modeReperes()
	print("## Repères de la conversion des profils (EconomyProfile) avant et après l'ajout d'une arme")
	print("")
	print("EconomyProfile prend pour repères les armes de `Economy.Tables[1].ToolPrices` de prix > 0, triées par prix de la table 1, et lit leur prix dans chaque table ; il s'arrête si une liste ne monte pas strictement. Contrôle par l'API publique `ConvertMoney(montant, 1, 2)` :")
	print("")
	local essais = { { "jeu (7 armes)", nil } }
	for _, s in SHOVELS do
		table.insert(essais, { "+ Shovel " .. string.sub(s.Nom, 1, 1), s })
	end
	table.insert(essais, { "+ Shovel t1 0 (sans prix en table 1)", { Id = "Shovel", Power = 200, Apres = "Crowbar", Zone = 3, Prix = { 0, 9_000_000, 9_000_000 } } })
	table.insert(essais, { "+ Shovel en désordre (t1 50K, t2 bis 300M > Hammer)", { Id = "Shovel", Power = 200, Apres = "Crowbar", Zone = 3, Prix = { 50_000, 300_000_000, 300_000_000 } } })
	local montants = { 100, 300, 1_000, 3_100, 5_000, 12_000, 25_000, 88_000, 1_200_000, 69_000_000, 1e9 }
	local head, sep = { "Monde" }, { "---" }
	for _, m in montants do
		table.insert(head, J.Format.short(m))
		table.insert(sep, "---")
	end
	ligne(head)
	ligne(sep)
	for _, e in essais do
		local ok, Jm = pcall(Jeu.Monde, { Env = OPTIONS.Env, Arme = e[2] })
		if not ok then
			local msg = tostring(Jm):gsub("\n.*", "")
			ligne({ e[1], "**le module s'arrête** : " .. msg })
		else
			local cells = { e[1] }
			for _, m in montants do
				table.insert(cells, J.Format.short(Jm.EconomyProfile.ConvertMoney(m, 1, 2)))
			end
			ligne(cells)
		end
	end
	print("")
	print("Repères des 6 armes payantes du jeu (table 1 → table active 2) : " .. (function()
		local o = {}
		for _, tool in J.Tools.List do
			local p1 = J.Economy.Tables[1].ToolPrices[tool.Id]
			if p1 and p1 > 0 then
				table.insert(o, `{tool.Id} {J.Format.short(p1)} → {J.Format.short(J.Economy.Tables[2].ToolPrices[tool.Id])}`)
			end
		end
		return table.concat(o, " ; ")
	end)())
	print("")
end

enTete()
local mode = OPTIONS.Mode
if mode == "temps" or mode == "tout" then
	modeTemps()
end
if mode == "cadeau" or mode == "tout" then
	modeCadeau()
end
if mode == "arme" or mode == "tout" then
	modeArme()
end
if mode == "reperes" or mode == "tout" then
	modeReperes()
end
