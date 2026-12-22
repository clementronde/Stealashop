--!nocheck
-- sim-v1 : le joueur simulé. Même comportement que le « joueur moyen » des simulateurs d'a497 et a513 v2
-- (tools/ironix/equilibrage/simulateur_bt.luau, Sim.Jouer ; archivé dans historique/), mais tous les nombres du jeu
-- viennent du monde J (jeu.luau) : prix, gains du tapis, marche, PV, colis, poids, mutations, hors ligne, receleur.
--
-- Boucle (inchangée depuis a479) : il achète ce qui raccourcit son arrivée dans la zone suivante (niveau du tapis ou
-- trail), un présentoir s'il se rembourse en StandPayback s, puis, dès qu'il a la vitesse voulue, le kit le moins cher
-- qui casse la vitrine suivante ; le jour, il braque (un colis par braquage) tant que ses présentoirs ne sont pas pleins
-- d'objets de sa zone ou quand l'argent manque ; sinon, et toute la nuit, il court sur le tapis. Deux sessions de 45 min
-- par jour ; chaque absence paie le hors ligne du jeu (Offline.Rate, Offline.MaxHours).
--
-- Flux aléatoires séparés, tous tirés de la graine (demande de Cantin, 01/12) :
--   Colis[n]  : le n-ième colis ordinaire volé (rareté du colis, chance ×N, rareté de l'objet, objet, mutation, poids) ;
--   Autre[n]  : le reste du n-ième braquage (rattrapé ou non) ;
--   Cadeau[k] : le k-ième cadeau (caisse).
-- Ouvrir un cadeau ne décale donc aucun tirage de colis : le n-ième colis a les mêmes nombres de base dans les deux
-- parcours ; ce qui change ensuite (zone, chance) vient des décisions du joueur.

local Joueur = {}

-- Hypothèses de comportement et de durée (pas des valeurs du jeu) : celles d'a479/a497/a513.
Joueur.Hypotheses = {
	InStore = 3, -- s pour entrer dans le magasin et atteindre le rayon
	Deposit = 6, -- s pour poser l'objet dans sa boutique
	PlotDistance = 60, -- studs entre l'arche de la zone safe et sa boutique
	CaughtLoss = 10, -- s perdues quand on est rattrapé
	OpenBase = 5.2, -- s d'ouverture d'un colis Commun (mesure a287)
	OpenPerRarity = 1.95, -- s de plus par rareté
	StandPayback = 1800, -- s : un présentoir s'achète s'il se rembourse en ce temps
}

-- Profils. Gain du tapis = (1 + TapBonus du jeu × part du temps où il tape) × (1 + bulles prises × valeur moyenne d'une
-- bulle / délai moyen entre deux bulles), avec Config/Training et Config/Bubbles.
function Joueur.Profils(J)
	local mean, total = 0, 0
	for _, entry in J.Bubbles.Chances do
		mean += entry.Multiplier * entry.Percent
		total += entry.Percent
	end
	mean /= total
	local every = (J.Bubbles.SpawnMin + J.Bubbles.SpawnMax) / 2
	local function gainOf(taps, bubbles)
		return (1 + J.Training.Treadmill.TapBonus * taps) * (1 + bubbles * mean / every)
	end
	local session = { Length = 2700, PerDay = 2, Cap = J.Offline.MaxHours }
	return {
		Moyen = {
			Id = "Joueur moyen",
			Texte = "tape 60 % du temps, prend la moitié des bulles ; 25 % de flânerie ; obtient la moitié des colis de sa zone à chaque nuit ; rattrapé 8 fois sur 100 ; trajets ×1,2 ; braque 25 % du temps de jour (40 % quand l'argent manque) ; 2 sessions de 45 min par jour, hors ligne payé entre elles ; aucune chance achetée, aucun gamepass",
			Gain = gainOf(0.6, 0.5), Flanerie = 1.25, Part = 0.5, Caught = 0.08, Trip = 1.2, HeistShare = 0.25, BoundShare = 0.4, Session = session,
		},
		Chanceux = {
			Id = "Joueur moyen avec ×3 Luck, serveur ×2 et arbre ×1,5 en permanence",
			Texte = "le joueur moyen, avec chance achetée permanente",
			Gain = gainOf(0.6, 0.5), Flanerie = 1.25, Part = 0.5, Caught = 0.08, Trip = 1.2, HeistShare = 0.25, BoundShare = 0.4, Session = session,
			Chance = { Personal = 3, Server = 2, Skill = 1.5 },
		},
		-- Le débutant du 12/12 (études v2 et v3) : trajets ×2,27, rattrapé 1 fois sur 4, flânerie 1,5 au lieu de 1,25.
		-- Le reste est celui du joueur moyen. Valeurs de l'étude, pas mesurées en production (note, « Limites actuelles »).
		Debutant = {
			Id = "Débutant",
			Texte = "le joueur moyen, mais trajets ×2,27, rattrapé 25 fois sur 100 et 50 % de flânerie (1,5)",
			Gain = gainOf(0.6, 0.5), Flanerie = 1.5, Part = 0.5, Caught = 0.25, Trip = 2.27, HeistShare = 0.25, BoundShare = 0.4, Session = session,
		},
	}, { BulleMoyenne = mean, BulleDelai = every, TapBonus = J.Training.Treadmill.TapBonus }
end

local function flux(Jeu, seed, base, n)
	return Jeu.Graine(seed * 2000003 + base + n)
end

-- Dégâts minimaux (par coup, équipe comprise) qui cassent la vitrine de la zone dans le chrono (J.Casse).
local minCache = {}
function Joueur.DegatsChrono(J, zone)
	local key = `{tostring(J)}/{zone}`
	if minCache[key] then
		return minCache[key]
	end
	local lo, hi = 0, J.Zones[zone].WindowHP
	for _ = 1, 60 do
		local mid = (lo + hi) / 2
		if J.Casse(zone, mid, 1) then
			hi = mid
		else
			lo = mid
		end
	end
	minCache[key] = hi
	return hi
end

-- o = { Vitesse = "panneau" | "aucune", Force = "panneau" | "chrono", Cadeau = { Zone, Reward } ?,
--       AchatArme = Id ?, MaxHeures = 3000 }
function Joueur.Jouer(Jeu, J, p, seed, o)
	o = o or {}
	local H = Joueur.Hypotheses
	local zoneCount = #J.Zones
	local cycleLength = J.Night.DayDuration + J.Night.NightDuration
	local lever = o.Heure or 0 -- s déjà écoulées du cycle jour / nuit quand la partie commence (étude du 22/12)
	local maxSeconds = (o.MaxHeures or 3000) * 3600
	local s = { t = 0, away = 0, cash = 0, speed = 0, level = 0, tools = { [1] = true }, auras = {}, trail = 0, standLevel = 0, stands = {}, zone = 1, boxes = 0, cycle = -1, heistTime = 0, trainTime = 0, session = 0, spent = 0, n = 0, gifts = 0 }
	local out = { Z = {}, Achats = {}, Braquages = 0, Rattrape = 0, Cadeau = nil, Graine = seed, Journal = {}, Events = {}, Heists = {}, RefIncome = 0, Tree = {}, Vus = {}, Bonus = {} }
	local function event(kind)
		table.insert(out.Events, { T = s.t, Kind = kind })
	end
	for z = 1, zoneCount do
		out.Z[z] = { Duree = 0, Gagne = 0 }
	end

	local function slots()
		return J.Balance.Display.StartSlots + math.min(s.standLevel, 4) + math.max(0, s.standLevel - 5)
	end
	local function income()
		local total = 0
		for _, stand in s.stands do
			total += stand.Income
		end
		return total
	end
	local function trailOf(i)
		return if i > 0 then J.Trails[i].Multiplier else 1
	end
	local function shown()
		return J.Formulas.ShownSpeed(s.speed, trailOf(s.trail))
	end
	local function rate()
		return J.Gain(s.level) * p.Gain
	end
	local function damage()
		local power, mult = 0, 1
		for i, tool in J.Armes do
			if s.tools[i] then
				power = math.max(power, tool.Power)
			end
		end
		for i, aura in J.Auras do
			if s.auras[i] then
				mult = math.max(mult, aura.Multiplier)
			end
		end
		return J.Formulas.HitDamage(power, mult)
	end
	local function team(zone)
		return zone == zoneCount and J.Balance.WindowHP.LastZoneTeamSize > 1
	end
	-- Force voulue pour la zone : « panneau » = AdvisedDamage (le kit ; zone 6 : le partenaire est au kit aussi) ;
	-- « chrono » = le minimum qui casse dans BreakTimer (zone 6 : le partenaire apporte AdvisedDamage).
	local function damageNeeded(zone)
		local Z = J.Zones[zone]
		if o.Force == "chrono" then
			local need = Joueur.DegatsChrono(J, zone)
			return if team(zone) then need - Z.AdvisedDamage else need
		end
		return Z.AdvisedDamage
	end
	local function kit(zone)
		local need = damageNeeded(zone)
		local bestCost, bestTool, bestAura = math.huge, nil, nil
		for ti, tool in J.Armes do
			for ai = 0, #J.Auras do
				local mult = if ai > 0 then J.Auras[ai].Multiplier else 1
				if tool.Power * mult >= need * 0.999 then
					local cost = (if s.tools[ti] then 0 else tool.Price) + (if ai == 0 or s.auras[ai] then 0 else J.Auras[ai].Price)
					if cost < bestCost then
						bestCost, bestTool, bestAura = cost, ti, ai
					end
				end
			end
		end
		return bestCost, bestTool, bestAura
	end
	local function speedNeeded(zone)
		return if o.Vitesse == "aucune" then 0 else J.Zones[zone].SpeedRequired
	end

	local function advance(seconds, training)
		local real = seconds * p.Flanerie
		local stat = out.Z[s.zone]
		stat.Duree += real
		stat.Gagne += income() * real
		s.cash += income() * real
		if training then
			s.speed += rate() * seconds
			s.trainTime += real
		else
			s.heistTime += real
		end
		s.t += real
		if o.Timeline then
			while s.t >= (o.NextMark or 60) and (o.NextMark or 60) <= (o.TimelineMax or 3600) do
				local m = o.NextMark or 60
				table.insert(o.Timeline, { T = m, Income = income(), Cash = s.cash, Speed = shown(), Level = s.level + 1, Trail = s.trail, Zone = s.zone, Stands = #s.stands, Slots = slots(), Heists = out.Braquages, Spent = s.spent, Tools = table.clone(s.tools) })
				o.NextMark = m + 60
			end
		end
		if p.Session then
			s.session += real
			if s.session >= p.Session.Length then
				s.session -= p.Session.Length
				local absence = 86400 / p.Session.PerDay - p.Session.Length
				s.cash += J.Offline.Rate * math.min(absence, p.Session.Cap * 3600) * income()
				s.away += absence
			end
		end
	end

	local function buy(kind, name, cost)
		s.cash -= cost
		s.spent += cost
		table.insert(out.Achats, { Kind = kind, Name = name, T = s.t, Price = cost, Zone = s.zone, Income = income() })
		if kind == "Trail" then
			for i, tr in J.Trails do
				if tr.Id == name and tr.Multiplier >= 1.25 * trailOf(s.trail) then
					event("Trail")
				end
			end
		elseif kind == "Tapis" or kind == "Presentoir" or kind == "Arme" or kind == "Arbre" then
			event(kind)
		end
	end

	local function note(z, field, value)
		if out.Z[z][field] == nil then
			out.Z[z][field] = value
		end
	end

	local function plan(target)
		local need = speedNeeded(target)
		local kitReal = kit(target)
		local I = income()
		local m = trailOf(s.trail)
		local r = rate() * (1 - 0.8 * p.HeistShare) / p.Flanerie
		local rBound = rate() * (1 - 0.8 * p.BoundShare) / p.Flanerie
		local function ready(speed, r2, m2)
			return math.max(0, need / m2 - speed) / r2
		end
		local bestT = ready(s.speed, r, m)
		local choice = nil
		local function try(kind, index, cost, r2, m2)
			local wait = if s.cash >= cost then 0 elseif I > 0 then (cost - s.cash) / I else math.huge
			if wait == math.huge then
				return
			end
			local T = wait + ready(s.speed + rBound * wait, r2, m2)
			if T < bestT * 0.98 then
				bestT, choice = T, { Kind = kind, Index = index, Price = cost }
			end
		end
		if s.level < J.TapisMax then
			try("Tapis", s.level + 1, J.TapisCouts[s.level + 1], r * J.Training.Treadmill.GainGrowth, m)
		end
		if s.trail < #J.Trails then
			local nextTrail = J.Trails[s.trail + 1]
			try("Trail", s.trail + 1, nextTrail.Price, r, nextTrail.Multiplier)
		end
		return need, kitReal, choice
	end

	local placeRaw
	local function place(item)
		local before = income()
		local free = #s.stands < slots()
		placeRaw(item)
		local after = income()
		table.insert(out.Heists, { T = s.t, Zone = item.Zone, HeistZone = s.zone, Before = before, After = after, Free = free, Revenu = item.Revenu })
		if after > 0 and after >= 1.25 * out.RefIncome and after > out.RefIncome then
			event(if out.RefIncome == 0 then "PremierObjet" else "Revenu")
			out.RefIncome = after
		end
	end
	function placeRaw(item)
		local entry = { Income = item.Revenu, Zone = item.Zone, Source = item.Source, Id = item.Id }
		if #s.stands < slots() then
			table.insert(s.stands, entry)
			return
		end
		local worst, wi = math.huge, 0
		for i, stand in s.stands do
			if stand.Income < worst then
				worst, wi = stand.Income, i
			end
		end
		if item.Revenu > worst then
			s.stands[wi] = entry
			s.cash += J.Pawn.PriceFactor * worst
		else
			s.cash += J.Pawn.PriceFactor * item.Revenu
		end
	end

	local function bestZoneOwned()
		local best = 1
		for _, stand in s.stands do
			best = math.max(best, stand.Zone)
		end
		return best
	end

	local function tripSeconds(zone, order)
		local Z = J.Zones[zone]
		local walk = J.Marche(shown())
		local hit = damage() + (if team(zone) then Z.AdvisedDamage else 0)
		local _, last = J.Casse(zone, hit, 1)
		local breakTime = last or J.Balance.Window.BreakTimer
		local open = H.OpenBase + H.OpenPerRarity * (order - 1)
		local carry = J.Balance.Carry.NPCBoxSpeedMultiplier
		return (Z.ReturnDistance + H.PlotDistance) / walk + breakTime + H.InStore + open + Z.ReturnDistance / (carry * walk) + H.PlotDistance / walk + H.Deposit
	end

	local function giveGift()
		s.gifts += 1
		local rng = flux(Jeu, seed, 1900000, s.gifts)
		local before = income()
		local item = J.Cadeau(o.Cadeau.Reward, bestZoneOwned(), rng)
		item.Source = "cadeau"
		local snapshot = { T = s.t, Cash = s.cash, Level = s.level, Trail = s.trail, Zone = s.zone, Tools = table.clone(s.tools), Auras = table.clone(s.auras), StandLevel = s.standLevel, Speed = shown() }
		place(item)
		note(item.Zone, "PremierObjet", { T = s.t, Source = "cadeau", Id = item.Id })
		out.Cadeau = { Item = item, Avant = before, Apres = income(), Etat = snapshot, Braquage = s.n }
	end

	local function heist(zone)
		s.n += 1
		local colis = flux(Jeu, seed, 0, s.n)
		local autre = flux(Jeu, seed, 1000000, s.n)
		if o.Trace and o.Trace[s.n] then
			colis.Tirages = {}
		end
		local item = J.Colis(zone, colis, p.Chance)
		item.Source = "braquage"
		if colis.Tirages then
			o.Trace[s.n] = { Tirages = colis.Tirages, Zone = zone, Item = item, T = s.t }
		end
		local trip = tripSeconds(zone, item.Ordre) * (p.Trip or 1)
		s.boxes -= 1
		if autre:NextNumber() < (p.Caught or 0) then
			out.Rattrape += 1
			advance(trip * 0.7 + H.CaughtLoss, false)
			return
		end
		advance(trip, false)
		out.Braquages += 1
		if o.Journal then
			table.insert(out.Journal, { N = s.n, T = s.t, Zone = zone, Id = item.Id, Revenu = item.Revenu })
		end
		place(item)
		-- L-995 point 4 (Cantin 22/12, Features.RarityDiscoverySpeed) : o.Decouverte[zone] = Speed donnée à la première rareté
		-- rapportée de la zone (celle de l'objet, au plus celle du magasin), une fois par couple. (Avant : au premier vol de chaque objet.)
		local pageZone = math.min(item.Zone or zone, zone)
		local couple = `{pageZone}:{item.Rarete}`
		if o.Decouverte and not out.Vus[couple] then
			out.Vus[couple] = true
			local bonus = o.Decouverte[pageZone] or 0
			s.speed += bonus
			table.insert(out.Bonus, { T = s.t, Zone = pageZone, Speed = bonus })
		end
		note(item.Zone, "PremierObjet", { T = s.t, Source = "braquage", Id = item.Id })
		if out.Z[zone].PremierBraquage == nil then
			out.Z[zone].PremierBraquage = { T = s.t, Jours = (s.t + s.away) / 86400, Aide = if team(zone) then `à {J.Balance.WindowHP.LastZoneTeamSize} (partenaire au kit)` else "seul", Speed = shown(), Tapis = s.level + 1, Presentoirs = slots(), Revenu = income(), Degats = damage(), Argent = s.cash, Braquages = out.Braquages }
			if o.Cadeau and zone == o.Cadeau.Zone and out.Cadeau == nil then
				giveGift()
			end
		end
	end

	-- Étude du 12/12 : l'objet du tuto (meilleur Peu commun de la zone 1, chance ×1,5) exposé à t = 0.
	-- Étude v4 (12/12, L-810) : o.TutoSpec = { Mode = "tire" | "jeu", Id = ItemId ?, Kg = kg ? }. « tire » (défaut, études
	-- v2 et v3) tire une mutation et un poids ; « jeu » fait comme StoreHeistService (contenu imposé du tuto : ni mutation,
	-- ni poids tiré, ShelfOpen.Reveal.TutorialWeight kg, ou Kg si donné). Id remplace l'objet du tuto.
	if o.Tuto then
		local spec = o.TutoSpec or {}
		local rng = flux(Jeu, seed, 2900000, 1)
		local id = if spec.Id ~= nil and spec.Id ~= "" then spec.Id else J.Items.TutorialItemId
		assert(J.Items.ById[id], `objet du tuto inconnu : {id}`)
		local mutation, kg = nil, nil
		if spec.Mode == "jeu" then
			kg = if spec.Kg ~= nil and spec.Kg > 0 then spec.Kg else J.ShelfOpen.Reveal.TutorialWeight
		else
			mutation = J.Mutations.Roll(rng)
			kg = J.ItemWeight.Roll(rng, J.Tutorial and J.Tutorial.ShelfLuck or 1.5)
		end
		local item = { Id = id, Zone = J.Items.ById[id].Zone or 1, Revenu = J.IncomeOf(id, mutation, kg), Source = "tuto" }
		placeRaw(item)
		out.RefIncome = income()
		out.TutoRevenu = item.Revenu
	end
	-- Étude du 22/12 (L-977) : o.CadeauFin = { Id = ItemId, T = s } : le cadeau de fin de tuto, déverrouillé puis exposé T s après
	-- l'objet du tuto (sans mutation ni poids, comme TutorialService.giveEndGift).
	local cadeauFin = o.CadeauFin
	if cadeauFin then
		assert(J.Items.ById[cadeauFin.Id], `cadeau de fin inconnu : {cadeauFin.Id}`)
	end

	while s.t < maxSeconds and out.Z[zoneCount].PremierBraquage == nil do
		for z = 2, zoneCount do
			if out.Z[z].Panneau == nil and shown() >= J.Zones[z].SpeedRequired then
				out.Z[z].Panneau = s.t
			end
		end
		if cadeauFin and s.t >= cadeauFin.T then
			placeRaw({ Id = cadeauFin.Id, Zone = J.Items.ById[cadeauFin.Id].Zone or 1, Revenu = J.IncomeOf(cadeauFin.Id, nil, nil), Source = "tuto" })
			out.CadeauFin = s.t
			cadeauFin = nil
			if income() >= 1.25 * out.RefIncome then
				event("Revenu")
				out.RefIncome = income()
			end
		end
		local cycle = (s.t + lever) // cycleLength
		if cycle ~= s.cycle then
			s.cycle = cycle
			s.boxes = math.floor(J.ColisParNuit[s.zone] * p.Part + 0.5)
		end
		local isDay = (s.t + lever) % cycleLength < J.Night.DayDuration
		local target = if s.zone < zoneCount then s.zone + 1 else nil

		local need, kitCost, choice = 0, 0, nil
		local bought = true
		while bought do
			bought = false
			if o.AchatArme then
				for ti, tool in J.Armes do
					if tool.Id == o.AchatArme and not s.tools[ti] and s.zone >= tool.TargetZones[1] and s.cash >= tool.Price then
						buy("Arme", tool.Id, tool.Price)
						s.tools[ti] = true
						bought = true
					end
				end
			end
			if target == nil then
				break
			end
			need, kitCost, choice = plan(target)
			if choice ~= nil and s.cash >= choice.Price then
				if choice.Kind == "Tapis" then
					buy("Tapis", `Tapis {choice.Index + 1}`, choice.Price)
					s.level = choice.Index
				else
					buy("Trail", J.Trails[choice.Index].Id, choice.Price)
					s.trail = choice.Index
				end
				bought = true
			elseif shown() >= need and s.cash >= kitCost then
				local _, ti, ai = kit(target)
				if not s.tools[ti] then
					buy("Arme", J.Armes[ti].Id, J.Armes[ti].Price)
					s.tools[ti] = true
				end
				if ai > 0 and not s.auras[ai] then
					buy("Aura", J.Auras[ai].Id, J.Auras[ai].Price)
					s.auras[ai] = true
				end
				s.zone = target
				out.Z[target].Ouverte = s.t
				s.heistTime, s.trainTime = 0, 0
				target = if s.zone < zoneCount then s.zone + 1 else nil
				bought = target ~= nil
			else
				local standCost = J.Presentoirs[s.standLevel + 1]
				if standCost ~= nil and #s.stands >= slots() and s.cash >= standCost then
					local value = income() / math.max(1, #s.stands)
					local cost = if s.standLevel == 4 then standCost + (J.Presentoirs[6] or 0) else standCost
					if cost <= H.StandPayback * value and (choice == nil or standCost <= 0.25 * choice.Price or s.cash - standCost >= choice.Price) then
						buy("Presentoir", `Présentoir {s.standLevel + 1}`, standCost)
						s.standLevel += 1
						bought = true
					end
				end
			end
		end

		-- Arbre (étude du 12/12) : un niveau s'achète dès qu'il coûte au plus o.ArbreSecondes s de revenu et que l'argent est là.
		if o.Arbre then
			local again = true
			while again do
				again = false
				local I = income()
				for _, sk in o.Arbre do
					local lv = out.Tree[sk.Id] or 0
					local price = sk.Prices[lv + 1]
					local open = sk.OpensWhen == nil or (out.Tree[sk.OpensWhen.Id] or 0) >= sk.OpensWhen.Level
					if price and open and price <= (o.ArbreSecondes or 300) * I and s.cash >= price then
						buy("Arbre", `{sk.Id} {lv + 1}`, price)
						out.Tree[sk.Id] = lv + 1
						if out.PremiereCompetence == nil then
							out.PremiereCompetence = s.t
						end
						again = true
					end
				end
			end
		end

		-- Étude v3 (12/12) : armes intermédiaires (déjà dans le jeu) achetées comme l arbre : la moins chère qui frappe plus fort,
		-- utilisable dans la zone, dès qu elle coûte au plus o.ArmesSecondes s de revenu. Progrès significatif si la force
		-- monte d au moins 50 % (la vitrine casse deux fois plus vite environ).
		if o.ArmesSecondes then
			local again = true
			while again do
				again = false
				local I = income()
				local cur = 0
				for i, tool in J.Armes do
					if s.tools[i] then cur = math.max(cur, tool.Power) end
				end
				local best, bi = math.huge, nil
				for i, tool in J.Armes do
					if not s.tools[i] and tool.Power > cur and (tool.TargetZones[1] or 1) <= s.zone and tool.Price < best then
						best, bi = tool.Price, i
					end
				end
				if bi and best <= o.ArmesSecondes * I and s.cash >= best then
					s.cash -= best
					s.spent += best
					table.insert(out.Achats, { Kind = "ArmeInter", Name = J.Armes[bi].Id, T = s.t, Price = best, Zone = s.zone, Income = I })
					if J.Armes[bi].Power >= 1.5 * cur then event("Arme") end
					s.tools[bi] = true
					again = true
				end
			end
		end

		local wantHeist = false
		if isDay and s.boxes > 0 then
			-- Étude v4 (12/12, L-810) : o.Guide = joueur guidé par l'objectif « Speed de la zone 2 » à l'écran ; en zone 1
			-- (le tuto), il ne braque plus pour remplir ses présentoirs libres, seulement à la part de temps du profil. Guidé ou
			-- avec TUTO=jeu, il ne braque pas non plus pour remplacer l'objet du tuto (souvent son meilleur objet), même s'il
			-- vient d'une zone plus basse (sans quoi un objet du tuto fort retardait la zone 3, à tort).
			if #s.stands < slots() and not (o.Guide and s.zone == 1) then
				wantHeist = true
			else
				for _, stand in s.stands do
					if stand.Zone < s.zone and not (stand.Source == "tuto" and (o.Guide or (o.TutoSpec and o.TutoSpec.Mode == "jeu"))) then
						wantHeist = true
						break
					end
				end
			end
			if not wantHeist and target ~= nil then
				if shown() >= need then
					wantHeist = true
				else
					local bound = choice ~= nil and s.cash < choice.Price
					local share = if bound then p.BoundShare else p.HeistShare
					wantHeist = s.heistTime < share * (s.heistTime + s.trainTime)
				end
			end
		end
		if target == nil then
			wantHeist = true
			if not isDay or s.boxes <= 0 then
				advance(math.max(1, cycleLength - (s.t + lever) % cycleLength), true)
				continue
			end
		end

		if wantHeist then
			heist(s.zone)
		else
			local I = income()
			local seconds = math.clamp(s.t / 20, 15, 600)
			if target ~= nil then
				local left = (need / trailOf(s.trail) - s.speed) / rate()
				if left > 0 then
					seconds = math.min(seconds, left)
				end
				if I > 0 then
					local goal = if choice ~= nil then choice.Price elseif shown() >= need then kitCost else nil
					if goal ~= nil and goal > s.cash then
						seconds = math.min(seconds, (goal - s.cash) / I)
					end
				end
			end
			local inCycle = (s.t + lever) % cycleLength
			local boundary = if inCycle < J.Night.DayDuration then J.Night.DayDuration - inCycle else cycleLength - inCycle
			seconds = math.max(1, math.min(seconds, boundary / p.Flanerie))
			advance(seconds, true)
		end
	end
	out.Fin = s.t
	out.Etat = s
	out.RevenuFinal = income()
	return out
end

return Joueur
