--!nocheck
-- Étude du 22/12, zones 7 à 12 : rapport (voir lance.sh).
local Valeurs = charge("Outil/valeurs")
local Monde = charge("Outil/monde")
local V = Valeurs[OPTIONS.Valeurs]
local MODE = OPTIONS.Mode

local function duree(s)
	if s == nil then return "—" end
	local m = math.floor(s / 60 + 0.5)
	return if m < 60 then `{m} min` else string.format("%d h %02d", m // 60, m % 60)
end
local function pct(list, f)
	if #list == 0 then return nil end
	local t = table.clone(list)
	table.sort(t)
	return t[math.clamp(math.floor(f * (#t - 1) + 0.5) + 1, 1, #t)]
end
local function ligne(...)
	print("| " .. table.concat({ ... }, " | ") .. " |")
end
local function tirets(n)
	ligne(table.unpack(table.create(n, "---")))
end

if MODE == "secret" then
	-- Avant : le jeu tel qu'il est codé, zone 7 allumée. Après : le changement de Monde.SecretDeZone.
	local copie = table.clone(SOURCES)
	local Graine = charge("Outil/jeu").Graine
	for _, apres in { false, true } do
		for k, t in copie do SOURCES[k] = t end
		Monde.Remplace("Config/Features", "\n	Zone7 = false,", "\n	Zone7 = true,")
		if apres then Monde.SecretDeZone() end
		oublieModules()
		local Items, F, Odds, R = charge("Config/Items"), charge("Config/Formulas"), charge("ItemOdds"), charge("Config/Rarities")
		local Index = charge("Config/Index")
		print(`## Secret de zone : {if apres then "APRÈS le changement" else "AVANT (code d'aujourd'hui, Zone7 allumée)"}`)
		for _, zone in { 5, 6, 7 } do
			local n, vus = 100000, {}
			local rng = Graine(zone)
			for _ = 1, n do
				local item = Items.Pick(zone, "Secret", rng)
				local id = if item then item.Id else "aucun"
				vus[id] = (vus[id] or 0) + 1
			end
			local l = {}
			for id, k in vus do table.insert(l, `{id} {string.format("%.1f", 100 * k / n)} %`) end
			table.sort(l)
			print(`Items.Pick({zone}, "Secret") sur {n} tirages : {table.concat(l, ", ")}`)
		end
		for _, secret in Items.List do
			if secret.Rarity == "Secret" then
				print(`{secret.Id} : zone {tostring(secret.Zone)}, revenu {F.ItemIncome(secret.Id) / 1e12} T $/s, cote {Odds.Chance(secret.Id) and Odds.Format(Odds.OneIn(secret.Id)) or "aucune"}`)
			end
		end
		-- Somme des chances de tous les objets d'une zone, sans mutation ni taille, rapportée à celle d'un seul objet sans zone.
		for _, zone in { 6, 7 } do
			local somme = 0
			for _, item in Items.List do
				local z = item.Zone or R.FirstZone[item.Rarity]
				if z == zone then somme += Odds.Chance(item.Id) or 0 end
			end
			print(`Somme des cotes affichées en zone {zone} (sans mutation, sans taille) : {string.format("%.5f", somme)}`)
		end
		print(`Index : zone 7 = {#Index.ByZone[7]} objets, Secrets à part = {#Index.Secrets}, total {Index.Total}`)
		print(`Zones 1 à 6 : {(function() local n = 0 for z = 1, 6 do n += #Index.ByZone[z] end return n end)()} objets`)
		print("")
	end
	return
end

if MODE == "limites" then
	local derniere = 12
	Monde.Zones(V, derniere, OPTIONS.Equipe)
	local J = charge("Outil/jeu").Monde({ Env = "prod" })
	local LB = charge("Config/Leaderboard")
	local F, B = J.Format, J.Balance
	local plafond = B.Stats.MaxWalkSpeed * B.Stats.RealSpeedScale
	ligne("Zone", "Speed", "marche (studs/s)", "marche échelle 1", "porteur", "vigile", "PV vitrine", "dégâts kit", "casse seul au kit", "Speed relue du classement")
	tirets(10)
	for z = 6, derniere do
		local Z = J.Zones[z]
		local _, t = J.Casse(z, Z.AdvisedDamage, 1)
		local s = Z.SpeedRequired
		ligne(tostring(z), F.short(s), string.format("%.1f", Z.AdvisedSpeed), string.format("%.1f", Z.AdvisedSpeed / B.Stats.RealSpeedScale), string.format("%.1f", Z.PanelCarrySpeed), string.format("%.1f", Z.GuardSpeed), F.hp(Z.WindowHP), F.short(Z.AdvisedDamage), if t then string.format("%.1f s", t) else "jamais (8 s)", `{F.short(LB.Decode("Speed", LB.Encode("Speed", s)))} (code {string.format("%.4g", LB.Encode("Speed", s))})`)
	end
	print(`Plafond de marche {plafond} studs/s, atteint à Speed {F.short(B.Stats.SpeedScale * (10 ^ ((B.Stats.MaxWalkSpeed - B.Stats.BaseWalkSpeed) / B.Stats.WalkPerDecade) - 1))}`)
	print(`2^53 = {F.short(2 ^ 53)} ; codage des classements : plus grand code pour 1e36 = {string.format("%.4g", LB.Encode("Speed", 1e36))}, 2^53 = {string.format("%.4g", 2 ^ 53)}`)
	-- Pas de l'arrondi du double : plus petit gain qui bouge encore le total.
	for _, x in { 30e12, 15e18, 1e21, 1e24, 1e27 } do
		local pas = 2 ^ (math.floor(math.log(x, 2)) - 52)
		print(`à {F.short(x)}, le double compte de {string.format("%.4g", pas)} en {string.format("%.4g", pas)} ({string.format("%.1e", pas / x)} du total)`)
	end
	for _, x in { 999e12, 1.2e15, 130e15, 1.4e18, 15e18, 7.1e21, 48e21, 1.5e24, 9.9e27, 1e30, 1e33, 9e35, 1.1e36 } do
		print(`Format : {string.format("%.4g", x)} -> {F.money(x)}`)
	end
	-- Revenu le plus fort possible : gros lot de la zone 12, meilleure mutation, 10 000 kg.
	for _, z in { 7, 9, 12 } do
		local l = {}
		for _, r in { "Epic", "Legendary", "Mythic", if z == 12 then "Divine" else "Secret" } do
			local item = J.Items.ByZone[z][r][1]
			local base, max = J.Formulas.ItemIncome(item.Id), 0
			for _, e in J.Mutations.Effects do
				max = math.max(max, J.IncomeOf(item.Id, { Effect = e.Id }, 10000))
			end
			table.insert(l, `{r} {F.income(base)} (10 000 kg et meilleure mutation : {F.income(max)})`)
		end
		print(`zone {z} : {table.concat(l, " ; ")}`)
	end
	return
end

local derniere = if OPTIONS.Valeurs == "code" then 7 else OPTIONS.Derniere
if MODE == "revenu" then
	-- Zone 7 hors de portée : le joueur reste en zone 6, on relève son revenu heure par heure.
	V = table.clone(Valeurs.plan)
	V.Speed = table.clone(V.Speed)
	V.Speed[7] = 1e30
	derniere = 7
end
if OPTIONS.Valeurs == "code" then
	V = { Speed = { [7] = 3.2e15 }, Tapis = {}, Trail = {}, Arme = { [7] = { "MagmaHammer", 200e3, 90e15 } } }
	Monde.Remplace("Config/Features", "\n	Zone7 = false,", "\n	Zone7 = true,")
else
	Monde.Zones(V, derniere, OPTIONS.Equipe)
end
Monde.Joueur(if OPTIONS.Valeurs == "code" then "duo" else OPTIONS.Equipe, if OPTIONS.Valeurs == "code" then 1 else OPTIONS.Bonus)
local Jeu = charge("Outil/jeu")
local Joueur = charge("Outil/joueur")
local J = Jeu.Monde({ Env = "prod" })
if OPTIONS.Luck == "p3" then
	Monde.LuckP3(J, OPTIONS.Reussites)
end
local profils = Joueur.Profils(J)
local P = if OPTIONS.Profil == "debutant" then profils.Debutant else profils.Moyen
local F = J.Format
local trajets = nil
if OPTIONS.Trajets ~= "jeu" then
	trajets = {}
	for z = (if OPTIONS.Trajets == "toutes" then 1 else 7), 12 do
		trajets[z] = Monde.Distances[z]
	end
end

local G = OPTIONS.Graines

if MODE == "revenu" then
	-- Revenu au 1er braquage de la zone 6, puis 1, 3, 6 et 10 h plus tard ; argent gagné en 3 h.
	local series, t6 = {}, {}
	local marques = { 0, 1, 2, 3, 4, 6, 10 }
	for _, m in marques do series[m] = {} end
	local sans, seize = {}, {}
	for seed = 1, G do
		local tl = {}
		local out = Joueur.Jouer(Jeu, J, P, seed, { Vitesse = "panneau", Force = "panneau", Trajets = trajets, Timeline = tl, TimelineMax = 80 * 3600, MaxHeures = 60 })
		local b = out.Z[6].PremierBraquage
		if b then
			table.insert(t6, b.T)
			for _, m in marques do
				local x = tl[math.ceil((b.T + m * 3600) / 60)]
				if x then table.insert(series[m], x.Income) end
			end
		end
	end
	print(`## Revenu en zone 6 ({#t6} parties sur {G}, {P.Id}, luck {OPTIONS.Luck}, {OPTIONS.Reussites}/4 ; zone 7 mise hors de portée)`)
	print(`1er braquage de la zone 6 : médiane {duree(pct(t6, 0.5))} (P10 {duree(pct(t6, 0.1))}, P90 {duree(pct(t6, 0.9))})`)
	ligne("Moment", "P10", "Q1", "médiane", "Q3", "P90", "parties ≥ 3 T $/s")
	tirets(7)
	for _, m in marques do
		local l, n = series[m], 0
		for _, x in l do if x >= 3e12 then n += 1 end end
		ligne(`+ {m} h`, F.short(pct(l, 0.1)), F.short(pct(l, 0.25)), F.short(pct(l, 0.5)), F.short(pct(l, 0.75)), F.short(pct(l, 0.9)), `{math.floor(100 * n / #l + 0.5)} %`)
	end
	return
end

local SIGN = { Tapis = true, Presentoir = true, Arme = true, Trail = true, Revenu = true, PremierObjet = true, Zone = true }
local runs = {}
for seed = 1, G do
	local sortie = nil
	if OPTIONS.Hebdo > 0 then
		-- Zone 7 à 30 h de jeu cumulées, puis une zone toutes les HEBDO h de jeu.
		sortie = {}
		for z = 7, 12 do sortie[z] = (30 + (z - 7) * OPTIONS.Hebdo) * 3600 end
	end
	runs[seed] = Joueur.Jouer(Jeu, J, P, seed, { Vitesse = "panneau", Force = "panneau", Trajets = trajets, Sortie = sortie, MaxHeures = 400 })
end
print(`## Valeurs « {OPTIONS.Valeurs} », {P.Id}, {G} parties, luck {OPTIONS.Luck} ({OPTIONS.Reussites}/4), trajets {OPTIONS.Trajets}, bonus ×{OPTIONS.Bonus}, vitrines 7+ {OPTIONS.Equipe}, ordre {OPTIONS.Ordre}, hebdo {OPTIONS.Hebdo}`)
ligne("Zone", "Speed", "panneau (méd.)", "1er braquage (méd.)", "P10", "P90", "étape (méd.)", "marche au panneau", "revenu à l'entrée (méd.)", "Q1 – Q3", "gains de l'étape (méd.)", "prix tapis + trail + arme / gains", "plus long creux de l'étape (méd.)", "P90 du creux")
tirets(14)
local creuxTotal = {}
for z = if MODE == "calage" then derniere else 2, derniere do
	local pan, bra, eta, rev, gai, creux, attente = {}, {}, {}, {}, {}, {}, {}
	for seed, out in runs do
		local Z, prev = out.Z[z], out.Z[z - 1]
		if Z.Panneau then table.insert(pan, Z.Panneau) end
		if Z.PremierBraquage then
			local t0 = if prev.PremierBraquage then prev.PremierBraquage.T else 0
			table.insert(bra, Z.PremierBraquage.T)
			table.insert(eta, Z.PremierBraquage.T - t0)
			table.insert(rev, Z.RevenuAvant)
			table.insert(gai, prev.Gagne)
			local ev = { t0, Z.PremierBraquage.T }
			for _, e in out.Events do
				if SIGN[e.Kind] and e.T > t0 and e.T < Z.PremierBraquage.T then table.insert(ev, e.T) end
			end
			table.sort(ev)
			local g = 0
			for i = 2, #ev do g = math.max(g, ev[i] - ev[i - 1]) end
			table.insert(creux, g)
			if z >= 7 then creuxTotal[seed] = math.max(creuxTotal[seed] or 0, g) end
		end
	end
	if MODE == "calage" and z == derniere then
		print(`CALAGE {z} {pct(bra, 0.5) or -1} {pct(gai, 0.5) or -1} {pct(eta, 0.5) or -1} {pct(creux, 0.5) or -1} {pct(rev, 0.5) or -1}`)
		return
	end
	local cout = if z >= 7 and V.Tapis[z] then V.Tapis[z] + V.Trail[z][2] + V.Arme[z][3] else nil
	ligne(tostring(z), F.short(J.Zones[z].SpeedRequired), duree(pct(pan, 0.5)), `**{duree(pct(bra, 0.5))}** ({#bra})`, duree(pct(bra, 0.1)), duree(pct(bra, 0.9)), duree(pct(eta, 0.5)), string.format("%.0f", J.Zones[z].AdvisedSpeed), F.income(pct(rev, 0.5) or 0), `{F.short(pct(rev, 0.25) or 0)} – {F.short(pct(rev, 0.75) or 0)}`, F.short(pct(gai, 0.5) or 0), if cout then string.format("%.0f %%", 100 * cout / (pct(gai, 0.5) or 1)) else "—", duree(pct(creux, 0.5)), duree(pct(creux, 0.9)))
end
local ct = {}
for _, g in creuxTotal do table.insert(ct, g) end
if #ct > 0 then
	print(`Plus long creux de la zone 6 à la zone {derniere}, par partie : médiane {duree(pct(ct, 0.5))}, P90 {duree(pct(ct, 0.9))}, max {duree(pct(ct, 1))}`)
end
if OPTIONS.Detail > 0 then
	-- Achats des zones 7 et plus : moment médian après l'entrée dans la zone d'avant, zone par zone.
	local ordre, vus = {}, {}
	for _, out in runs do
		for _, a in out.Achats do
			if a.Zone >= 6 then
				if vus[a.Name] == nil then
					vus[a.Name] = { Zone = a.Zone, T = {}, Prix = a.Price, S = {} }
					table.insert(ordre, a.Name)
				end
				table.insert(vus[a.Name].T, a.T - (out.Z[a.Zone].Ouverte or 0))
				table.insert(vus[a.Name].S, a.Price / math.max(a.Income, 1))
			end
		end
	end
	table.sort(ordre, function(a, b) return vus[a].Prix < vus[b].Prix end)
	ligne("Achat", "prix", "zone", "parties", "après l'entrée (méd.)", "prix en temps de revenu (méd.)")
	tirets(6)
	for _, n in ordre do
		local x = vus[n]
		ligne(n, F.short(x.Prix), tostring(x.Zone), tostring(#x.T), duree(pct(x.T, 0.5)), duree(pct(x.S, 0.5)))
	end
end
