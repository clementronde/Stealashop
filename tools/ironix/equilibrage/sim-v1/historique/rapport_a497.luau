--!nocheck
-- a497 (26/11) : rapport court pour la note des gains par zone. Lancer : bash bt497.sh <racine>
--   MODE=parts : parts de rareté des objets par zone (moyenne sur la table de chance) ;
--   MODE=temps : temps par zone, revenu moyen par zone, Speed et force par zone, achats de la partie médiane.
local BT = charge("Outil/economie_bt")
local Sim = charge("Outil/simulateur_bt")
local Rarities, ShelfBoxes, ShelfOpen, Items = Config.Rarities, Config.ShelfBoxes, Config.ShelfOpen, Config.Items

local function duree(seconds)
	if seconds == nil then
		return "—"
	end
	if seconds < 60 then
		return string.format("%.0f s", seconds)
	end
	local minutes = math.floor(seconds / 60 + 0.5)
	if minutes < 60 then
		return `{minutes} min`
	end
	return string.format("%d h %02d", minutes // 60, minutes % 60)
end
local function mediane(list)
	if #list == 0 then
		return nil
	end
	local sorted = table.clone(list)
	table.sort(sorted)
	return sorted[(#sorted + 1) // 2], sorted[1], sorted[#sorted]
end
local function ligne(cells)
	print("| " .. table.concat(cells, " | ") .. " |")
end

-- Parts des raretés d'OBJET d'une zone pour des chances de colis données (moyenne sur ShelfOpen.LuckTable).
local function parts(zone, boxOdds)
	local share, luckTotal, boxTotal = {}, 0, 0
	for _, entry in ShelfOpen.LuckTable do
		luckTotal += entry.Weight
	end
	for _, percent in boxOdds do
		boxTotal += percent
	end
	for _, entry in ShelfOpen.LuckTable do
		for boxRarity, percent in boxOdds do
			local weights = ShelfBoxes.ContentWeights(boxRarity, entry.Luck, zone)
			local total = 0
			for _, w in weights do
				total += w
			end
			for id, w in weights do
				share[id] = (share[id] or 0) + entry.Weight / luckTotal * percent / boxTotal * w / total
			end
		end
	end
	return share
end
Sim.PartsA497 = parts

if OPTIONS.Mode == "catalogue" then
	for _, item in Items.List do
		print(`CAT|{item.Id}|{item.DisplayName}|{item.Zone or "-"}|{item.Rarity}|{item.Rank}|{string.format("%.0f", Config.Formulas and 0 or 0)}|{string.format("%.6g", Sim.ItemIncome({ Income = BT.Income }, item))}`)
	end
	return
end
if OPTIONS.Mode == "parts" then
	local candidats = CANDIDATS or {}
	for zone = 1, 6 do
		local list = { { Nom = "jeu", Odds = Rarities.ZoneOdds[zone] } }
		for _, c in candidats[zone] or {} do
			table.insert(list, { Nom = c.Nom, Odds = c.Odds })
		end
		for _, c in list do
			local share = parts(zone, c.Odds)
			local cells = {}
			for _, rarity in Rarities.List do
				if share[rarity.Id] and share[rarity.Id] > 0 then
					table.insert(cells, `{rarity.Id} {string.format("%.3f", 100 * share[rarity.Id])}`)
				end
			end
			print(`zone {zone} [{c.Nom}] colis ` .. (function()
				local o = {}
				for _, rarity in Rarities.List do
					if c.Odds[rarity.Id] then
						table.insert(o, `{rarity.Id} {c.Odds[rarity.Id]}`)
					end
				end
				return table.concat(o, ", ")
			end)() .. " -> objets : " .. table.concat(cells, ", "))
		end
	end
	-- Objet moyen d'un braquage par zone (sans mutation ni poids) et meilleur objet.
	for zone = 1, 6 do
		local share = parts(zone, Rarities.ZoneOdds[zone])
		local mean = 0
		for rarityId, part in share do
			local pool = Items.AllZones[rarityId] or Items.ByZone[zone][rarityId]
			local total, weighted = 0, 0
			for _, item in pool do
				total += item.DrawWeight
				weighted += item.DrawWeight * Sim.ItemIncome({ Income = BT.Income }, item)
			end
			if total > 0 then
				mean += part * weighted / total
			end
		end
		local best = Sim.BestOf({ Income = BT.Income }, zone)
		print(`zone {zone} : objet moyen {Format.short(mean)} $/s, meilleur {Format.short(best)} $/s`)
	end
	return
end

local robotGain = Sim.GainOf(1, 1)
local SESSION = { Length = 2700, PerDay = 2, Cap = Config.Offline.MaxHours }
local P = {}
P.Moyen = { Id = "Joueur moyen", Gain = Sim.GainOf(0.6, 0.5), Flanerie = 1.25, Mode = "Draw", Panneau = true, Part = 0.5, Caught = 0.08, Trip = 1.2, HeistShare = 0.25, BoundShare = 0.4, Session = SESSION }
P.MoyenContinu = { Id = "Joueur moyen sans hors ligne", Gain = Sim.GainOf(0.6, 0.5), Flanerie = 1.25, Mode = "Draw", Panneau = true, Part = 0.5, Caught = 0.08, Trip = 1.2, HeistShare = 0.25, BoundShare = 0.4 }
P.Passif = { Id = "Joueur passif", Gain = 1, Flanerie = 1.25, Mode = "Draw", Panneau = true, Part = 0.5, Caught = 0.08, Trip = 1.2, HeistShare = 0.25, BoundShare = 0.4, Session = SESSION }
P.RobotBest = { Id = "Robot chanceux", Gain = robotGain, Flanerie = 1, Mode = "Best", Panneau = false, Part = 1, HeistShare = 0, BoundShare = 0 }
P.RobotNormal = { Id = "Robot sans chance", Gain = robotGain, Flanerie = 1, Mode = "Draw", Panneau = false, Part = 1, HeistShare = 0.3, BoundShare = 0.9 }

-- a497 : prix des armes et auras. Kit de chaque zone (Zones.Kit) : { zone du kit, arme, aura } ; prix d'origine
-- (minutes du revenu de référence, valeurs_bt) × KitK[zone]. Les objets entre deux kits gardent leur place (en
-- logarithme) entre leurs voisins, comme dans la passe 4.
local KITS = { { 2, "Wrench", "Shine" }, { 3, "Crowbar", "Fire" }, { 4, "Hammer", "Poison" }, { 5, "Sledgehammer", "Tornado" }, { 6, "AngleGrinder", "Chained" } }
local BETWEEN = { { "FireAxe", "Sledgehammer", "AngleGrinder" }, { "Storm", "Fire", "Poison" }, { "Angel", "Tornado", "Chained" }, { "Demon", "Tornado", "Chained" } }
local ORIGIN = {}
for _, list in { BT.Tools, BT.Auras } do
	for _, row in list do
		ORIGIN[row[1]] = { row[2], row[3] }
	end
end
local OLDREF = { 5, 30, 1.5e3, 350e3, 35e6, 1.5e9 }
local OLDPRICE = {}
for id, o in ORIGIN do
	OLDPRICE[id] = BT.Round2(OLDREF[o[1]] * o[2] * 60)
end
local OLDABS = {}
for index, row in BT.TreadmillCosts do
	if row[1] == "abs" then
		OLDABS[index] = row[2]
	end
end
ORIGT, ORIGTR = {}, {}
for index, row in BT.TreadmillCosts do
	ORIGT[index] = { row[1], row[2] }
end
for _, row in BT.Trails do
	ORIGTR[row[1]] = { row[2], row[3] }
end
-- Applique un jeu de réglages : R (Reference 1 à 6), KitK[2..6], AbsT (facteur des niveaux 19 à 25 en plus de R5).
function A497_Applique(R, KitK, AbsT)
	for zone = 1, 6 do
		BT.Reference[zone] = R[zone]
	end
	local prices = {}
	for _, kit in KITS do
		for k = 2, 3 do
			local o = ORIGIN[kit[k]]
			prices[kit[k]] = BT.Round2(R[o[1]] * o[2] * 60 * KitK[kit[1]])
		end
	end
	for _, b in BETWEEN do
		local pos = math.log(OLDPRICE[b[1]] / OLDPRICE[b[2]]) / math.log(OLDPRICE[b[3]] / OLDPRICE[b[2]])
		prices[b[1]] = BT.Round2(prices[b[2]] * (prices[b[3]] / prices[b[2]]) ^ pos)
	end
	for _, list in { BT.Tools, BT.Auras } do
		for _, row in list do
			row[2], row[3], row[4] = "prix", prices[row[1]], nil
		end
	end
	for index, base in OLDABS do
		BT.TreadmillCosts[index][2] = BT.Round2(base * R[5] / OLDREF[5] * (AbsT or 1) * (TK and TK[5] or 1))
	end
	-- TK[k] : facteur des achats de vitesse payés en zone k (niveaux du tapis et trail de la zone k).
	if TK then
		for index, o in ORIGT do
			if o[1] ~= "abs" then
				BT.TreadmillCosts[index] = { "abs", BT.Round2(R[o[1]] * o[2] * 60 * TK[o[1]]), 0 }
			end
		end
		for _, row in BT.Trails do
			local o = ORIGTR[row[1]]
			row[2], row[3] = "prix", BT.Round2(R[o[1]] * o[2] * 60 * TK[o[1]])
		end
	end
	return prices
end

local seeds = OPTIONS.Graines
if A497 then
	TK = A497.TK
	A497_Applique(A497.R, A497.KitK, A497.AbsT)
end
local eco = BT.Construire()
if A513_ECO then eco = A513_ECO(eco) end -- a513 : prix de Config/Economy (table 2 ou table 2 du poids V2)
local function jouer(profil)
	local runs = {}
	for seed = 1, (if profil.Mode == "Best" then 1 else seeds) do
		table.insert(runs, Sim.Jouer(eco, profil, seed, 3000 * 3600))
	end
	return runs
end
local function champ(runs, f)
	local list = {}
	for _, run in runs do
		local v = f(run)
		if v ~= nil then
			table.insert(list, v)
		end
	end
	return list
end

-- Mesures du joueur moyen : temps d'entrée, revenu moyen par zone, Speed et force par zone (médianes).
local function mesure(runs)
	local m = { Entree = {}, Revenu = {}, Speed = {}, Force = {} }
	for zone = 1, 6 do
		m.Entree[zone] = mediane(champ(runs, function(run)
			return run.Entrees[zone] and run.Entrees[zone].T
		end))
		m.Revenu[zone] = mediane(champ(runs, function(run)
			local z = run.Zones[zone]
			return if z and z.Duree > 0 then z.Gagne / z.Duree else nil
		end))
		m.Speed[zone] = mediane(champ(runs, function(run)
			return run.SpeedAt[zone]
		end))
		m.Force[zone] = mediane(champ(runs, function(run)
			return run.ForceAt[zone]
		end))
	end
	return m
end

if OPTIONS.Mode == "mold" then
	local m = mesure(jouer(P.Moyen))
	print("MOLD = { " .. table.concat((function()
		local t = {}
		for zone = 1, 5 do
			t[zone] = string.format("%.6g", m.Revenu[zone])
		end
		return t
	end)(), ", ") .. " }")
	return
end

-- Dépenses médianes du joueur moyen par zone où il les paie : vitesse (tapis, trail) et force (arme, aura).
local function depenses(runs)
	local S, F = {}, {}
	for zone = 1, 6 do
		S[zone] = mediane(champ(runs, function(run)
			local total = 0
			for _, a in run.Achats do
				if a.Zone == zone and (a.Kind == "Tapis" or a.Kind == "Trail") then
					total += a.Price
				end
			end
			return total
		end))
		F[zone] = mediane(champ(runs, function(run)
			local total = 0
			for _, a in run.Achats do
				if a.Zone == zone and (a.Kind == "Arme" or a.Kind == "Aura") then
					total += a.Price
				end
			end
			return total
		end))
	end
	return S, F
end
A497_Depenses = depenses

if OPTIONS.Mode == "cale3" then
	-- Force = vitesse en argent : le kit de la zone k + 1 coûte ce que le joueur moyen dépense en vitesse (tapis, trail)
	-- pendant la zone k (zones 3 à 6 ; le kit de la zone 2 reste celui du tuto, payé par ses dons). TK[k] : la durée de
	-- la zone k suit la cible (CIBLES).
	local R = table.clone(A497.R)
	local KitK = table.clone(A497.KitK)
	TK = table.clone(A497.TK or { 1, 1, 1, 1, 1 })
	local T = CIBLES
	for pass = 1, (OPTIONS.Passes or 10) do
		local prices = A497_Applique(R, KitK, 1)
		eco = BT.Construire()
		local runs = jouer(P.Moyen)
		local m = mesure(runs)
		local S = depenses(runs)
		local parts = {}
		for zone = 2, 6 do
			table.insert(parts, `z{zone} {duree(m.Entree[zone])} (v {duree(m.Speed[zone])} f {duree(m.Force[zone])})`)
		end
		print(`passe {pass} : ` .. table.concat(parts, ", "))
		local function fmt(t, n)
			local o = {}
			for z = 1, n do
				o[z] = string.format("%.4g", t[z])
			end
			return "{ " .. table.concat(o, ", ") .. " }"
		end
		local kitP = {}
		for _, kit in KITS do
			kitP[kit[1]] = prices[kit[2]] + prices[kit[3]]
		end
		print(`   vitesse payée par zone {fmt(S, 5)} ; kits 2 à 6 : {Format.short(kitP[2])}, {Format.short(kitP[3])}, {Format.short(kitP[4])}, {Format.short(kitP[5])}, {Format.short(kitP[6])}`)
		print(`   A497 = \{ R = {fmt(R, 6)}, KitK = {fmt(KitK, 6)}, TK = {fmt(TK, 5)} \}`)
		local entry = { [1] = 0 }
		for zone = 2, 6 do
			entry[zone] = m.Entree[zone]
		end
		for k = 1, 5 do
			if entry[k + 1] and entry[k] then
				local D, Dstar = entry[k + 1] - entry[k], T[k + 1] - (T[k] or 0)
				if D > 0 then
					TK[k] *= math.clamp(Dstar / D, 0.5, 2) ^ (TKEXP or 1)
				end
			end
			if k >= 2 and S[k] and S[k] > 0 then
				KitK[k + 1] *= math.clamp(S[k] / kitP[k + 1], 0.33, 3) ^ (FORCEEXP or 0.7)
			end
		end
	end
	return
end

if OPTIONS.Mode == "cale2" then
	-- R : point fixe des revenus (comme « cale ») ; TK[k] : durée de la zone k = celle de la cible (CIBLES, entrées des
	-- zones 2 à 6) ; KitK[k + 1] : la force de la zone k + 1 arrive avec sa Speed (gains depuis l'entrée en zone k).
	local R = table.clone(A497.R)
	local KitK = table.clone(A497.KitK)
	TK = table.clone(A497.TK or { 1, 1, 1, 1, 1 })
	local T = CIBLES -- { [2] = s, ..., [6] = s }
	for pass = 1, (OPTIONS.Passes or 10) do
		A497_Applique(R, KitK, 1)
		eco = BT.Construire()
		local m = mesure(jouer(P.Moyen))
		local parts = {}
		for zone = 2, 6 do
			table.insert(parts, `z{zone} {duree(m.Entree[zone])} (v {duree(m.Speed[zone])} f {duree(m.Force[zone])})`)
		end
		print(`passe {pass} : ` .. table.concat(parts, ", "))
		local function fmt(t, n)
			local o = {}
			for z = 1, n do
				o[z] = string.format("%.4g", t[z])
			end
			return "{ " .. table.concat(o, ", ") .. " }"
		end
		print(`   A497 = \{ R = {fmt(R, 6)}, KitK = {fmt(KitK, 6)}, TK = {fmt(TK, 5)} \}`)
		if not FIGE then
			for zone = 1, 5 do
				if m.Revenu[zone] then
					R[zone] = math.sqrt(R[zone] * OLDREF[zone] * m.Revenu[zone] / MOLD[zone])
				end
			end
			R[6] = OLDREF[6] * R[5] / OLDREF[5]
		end
		local entry = { [1] = 0 }
		local target = { [1] = 0 }
		for zone = 2, 6 do
			entry[zone] = m.Entree[zone]
			target[zone] = T[zone]
		end
		for k = 1, 5 do
			local D, Dstar = entry[k + 1] - (if k == 1 then 0 else entry[k]), target[k + 1] - target[k]
			if D and D > 0 and not (k == 1 and TK1FIXE) then
				TK[k] *= math.clamp(Dstar / D, 0.5, 2) ^ (TKEXP or 1)
			end
			local start = if k == 1 then 0 else entry[k]
			local sp, fo = m.Speed[k + 1], m.Force[k + 1]
			if sp and fo and fo - start > 0 and sp - start > 0 and not (k == 1 and KIT2FIXE) then
				KitK[k + 1] *= math.clamp((sp - start) / (fo - start), 0.5, 2) ^ (FORCEEXP or 1)
			end
		end
	end
	return
end

if OPTIONS.Mode == "cale" then
	-- Point fixe : R[z] = ancienne référence × (revenu mesuré / revenu mesuré de la passe 4) ; KitK pour que la force
	-- arrive avec la Speed ; AbsT pour la zone 6 en CIBLE heures.
	local R = table.clone(A497 and A497.R or OLDREF)
	local KitK = table.clone(A497 and A497.KitK or { 1, 1, 1, 1, 1, 1 })
	local AbsT = A497 and A497.AbsT or 1
	local cible = (CIBLE or 20.2) * 3600
	local forceOn = FORCE ~= false
	for pass = 1, (OPTIONS.Passes or 10) do
		A497_Applique(R, KitK, AbsT)
		eco = BT.Construire()
		local m = mesure(jouer(P.Moyen))
		local parts = {}
		for zone = 2, 6 do
			table.insert(parts, `z{zone} {duree(m.Entree[zone])} (v {duree(m.Speed[zone])} f {duree(m.Force[zone])})`)
		end
		print(`passe {pass} : ` .. table.concat(parts, ", "))
		print(`   R = \{ {table.concat((function()
			local t = {}
			for z = 1, 6 do
				t[z] = string.format("%.4g", R[z])
			end
			return t
		end)(), ", ")} \}, KitK = \{ {table.concat((function()
			local t = {}
			for z = 1, 6 do
				t[z] = string.format("%.3g", KitK[z])
			end
			return t
		end)(), ", ")} \}, AbsT = {string.format("%.3g", AbsT)}`)
		for zone = 1, 5 do
			if m.Revenu[zone] then
				R[zone] = math.sqrt(R[zone] * OLDREF[zone] * m.Revenu[zone] / MOLD[zone])
			end
		end
		R[6] = OLDREF[6] * R[5] / OLDREF[5]
		if forceOn then
			for zone = 2, 6 do
				if m.Speed[zone] and m.Force[zone] and m.Force[zone] > 0 then
					local ratio = math.clamp(m.Speed[zone] / m.Force[zone], 0.6, 2.5)
					KitK[zone] *= ratio ^ (FORCEEXP or 1.5)
				end
			end
		end
		if m.Entree[6] then
			AbsT *= math.clamp(cible / m.Entree[6], 0.7, 1.4) ^ (ABSEXP or 1.2)
		end
	end
	return
end

if OPTIONS.Mode == "prix" then
	local function l(name, list)
		local o = {}
		for i, v in list do
			o[i] = Format.short(v)
		end
		print(name .. " : " .. table.concat(o, ", "))
	end
	l("Tapis (niveaux 2 à 25)", eco.TreadCost)
	l("Présentoirs (5e à 8e, étage, 8 places)", eco.StandCost)
	for _, kind in { "Tools", "Auras", "Trails" } do
		local o = {}
		for _, e in eco[kind] do
			table.insert(o, `{e.Id} {Format.short(e.Price)}`)
		end
		print(kind .. " : " .. table.concat(o, ", "))
	end
	local o = {}
	for z = 1, 6 do
		o[z] = `z{z} {Format.short(BT.Reference[z])}`
	end
	print("Référence : " .. table.concat(o, ", "))
	return
end
if TUTO then
	P.MoyenTuto = table.clone(P.Moyen)
	P.MoyenTuto.Id, P.MoyenTuto.Tuto = `Joueur moyen avec le Ramen du tuto ({TUTO} $/s)`, TUTO
end
local profils = if OPTIONS.Court then { P.Moyen } else { P.Moyen, P.MoyenTuto, P.MoyenContinu, P.Passif, P.RobotBest, P.RobotNormal }
if A513_PROFILS then for _, extra in A513_PROFILS(P) do table.insert(profils, extra) end end -- a513
for _, profil in profils do
	local runs = jouer(profil)
	local cells = { profil.Id }
	for zone = 2, 6 do
		local m, lo, hi = mediane(champ(runs, function(run)
			return run.Entrees[zone] and run.Entrees[zone].T
		end))
		table.insert(cells, if #runs > 1 then `{duree(m)} ({duree(lo)} à {duree(hi)})` else duree(m))
	end
	local jours = mediane(champ(runs, function(run)
		return run.Entrees[6] and run.Entrees[6].Jours
	end))
	print("TEMPS " .. table.concat(cells, " | ") .. (if profil.Session and jours then string.format(" | %.1f j", jours) else ""))
	-- sim-v1 (01/12) : seul ajout à l'archive d'a513 v2 : la dispersion (min, Q1, médiane, Q3, max) de chaque zone.
	if #runs > 1 then
		local d = {}
		for zone = 2, 6 do
			local list = champ(runs, function(run)
				return run.Entrees[zone] and run.Entrees[zone].T
			end)
			table.sort(list)
			local function q(f)
				return list[math.clamp(math.floor(f * (#list - 1) + 0.5) + 1, 1, #list)]
			end
			table.insert(d, `z{zone} {duree(list[1])} / {duree(q(0.25))} / {duree(q(0.5))} / {duree(q(0.75))} / {duree(list[#list])}`)
		end
		print("DISPERSION " .. profil.Id .. " (min / Q1 / médiane / Q3 / max) | " .. table.concat(d, " | "))
	end
	if profil == P.Moyen or profil == P.RobotNormal or profil == P.RobotBest then
		for zone = 1, 6 do
			local speed = mediane(champ(runs, function(run)
				return run.SpeedAt[zone]
			end))
			local force = mediane(champ(runs, function(run)
				return run.ForceAt[zone]
			end))
			local entree = mediane(champ(runs, function(run)
				return run.Entrees[zone] and run.Entrees[zone].T
			end))
			local revenu = mediane(champ(runs, function(run)
				local z = run.Zones[zone]
				return if z and z.Duree > 0 then z.Gagne / z.Duree else nil
			end))
			local revEntree = mediane(champ(runs, function(run)
				return run.Entrees[zone] and run.Entrees[zone].Revenu
			end))
			local argent = mediane(champ(runs, function(run)
				return run.Entrees[zone] and run.Entrees[zone].Argent
			end))
			print(`  {profil.Id} zone {zone} : vitesse {duree(speed)}, force {duree(force)}, entrée {duree(entree)}, revenu moyen dans la zone {Format.short(revenu or 0)}/s, revenu à l'entrée {Format.short(revEntree or 0)}/s, argent à l'entrée {Format.short(argent or 0)}`)
		end
	end
	if profil == P.Moyen then
		local over, total = 0, 0
		for _, run in runs do
			for _, a in run.Absences do
				if a.Next ~= nil and a.Level + 2 >= 9 then
					total += 1
					if a.Income * 5 * 3600 * Config.Offline.Rate > a.Next then
						over += 1
					end
				end
			end
		end
		print(`  HORS LIGNE : absences de 5 h (payées à {Config.Offline.Rate * 100} %) qui paient plus que le niveau suivant du tapis : {over} sur {total} ({string.format("%.0f", 100 * over / math.max(total, 1))} %)`)
	end
	if profil == P.Moyen and OPTIONS.Achats then
		local sorted = table.clone(runs)
		table.sort(sorted, function(a, b)
			return a.Fin < b.Fin
		end)
		local run = sorted[(#sorted + 1) // 2]
		local out = {}
		for _, achat in run.Achats do
			table.insert(out, `{achat.Name} {Format.short(achat.Price)} à {duree(achat.T)}`)
		end
		print("  ACHATS " .. table.concat(out, " ; "))
		for zone = 1, 6 do
			local e = run.Entrees[zone]
			if e then
				print(`  médiane zone {zone} : {duree(e.T)}, Speed {Format.short(e.Speed)}, tapis {e.Tapis}, présentoirs {e.Presentoirs}, revenu {Format.short(e.Revenu)}/s, argent {Format.short(e.Argent)}, braquages {e.Braquages}`)
			end
		end
	end
end
