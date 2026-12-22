-- Banc equipements, passe « soda » (22/12) : MESURE pour Cantin, tranché le soir même : le soda est refusé avec un objet volé (V8 et V10 de « on »), les prises restent permises. Un porteur d'objet de magasin court de la
-- vitrine à la zone safe ; le vigile de jour suit l'enchaînement de GuardService._LawSpeed : Guard/ChaseLaw, Guard/ChaseRamp (toutes
-- les zones et marges de Config/Chase), CloseFactor sous le panneau, borne d'arrivée. Même modèle que tools/ironix/poursuite/
-- rampe-zone2.luau : ligne droite, corps parfait, 50 ms de ping, vigile à 66 à 99 studs sorti en 1 à 3 s (relevé en DEV le 21/12, zone 2).
do
	local load = function(key) return requireModule(MODULES[key], "server") end
	local Balance, Formulas, Zones, Chase = load("shared/Config/Balance.luau"), load("shared/Config/Formulas.luau"), load("shared/Config/Zones.luau"), load("shared/Config/Chase.luau")
	local Law, Ramp = load("server/Services/Guard/ChaseLaw.luau"), load("server/Services/Guard/ChaseRamp.luau")
	local V3, CV = Chase.V3, Chase.ClientView
	local LAG = CV.BaseSeconds + 0.05 * Chase.LagPingFactor
	local REACH = CV.ContactReach or Balance.Guard.CatchDistance
	local CAP = Formulas.MaxWalkSpeed()
	-- Vitrine -> bord de la zone safe (banc l873 : 421,7 / 644,2 / 884,2 / 1168,2), moins les 24 studs déjà courus au départ.
	local ROUTE = { [3] = 398, [4] = 620, [5] = 860, [6] = 1144 }
	local STARTS = { { 66, 1 }, { 66, 2 }, { 90, 2 }, { 99, 3 } }
	check(Features.ChaseRampDev == true and Features.ChaseCloseFactorDev == true and V3.CloseFactor == 2, "Y1 rampe et rapprochement double allumés, comme en DEV")

	-- `press` : instant du soda (nil : sans). `hold` : instant et durée d'une prise (menottes, piège). Rend safe, studs restants.
	local function run(z, ratio, start, press, hold)
		local zone, route = Zones[z], ROUTE[z]
		local plain = math.min(Formulas.WalkSpeed(zone.SpeedRequired * ratio, 1) * Balance.Carry.NPCBoxSpeedMultiplier, CAP)
		local base = zone.PanelCarrySpeed
		local dt, x, g, v, state, seen = 1 / 60, 0, -start[1], 0, {}, {}
		for i = 0, 60 * 60 do
			local t = i * dt
			local walk = if press and t >= press and t < press + 5 then math.min(plain * 1.5, CAP) else plain
			if hold and t >= hold[1] and t < hold[1] + hold[2] then walk = 0 end
			x += walk * dt
			table.insert(seen, g)
			local shown = seen[math.max(1, #seen - math.floor(LAG / dt))]
			if x >= route then return true, 0, t end
			if t < start[2] then
				v = 40
			else
				if x - shown <= REACH then return false, route - x, t end
				local gap = x + walk * LAG - g
				v = Law.Speed(V3, base, walk, gap, walk)
				v = Ramp.Step(state, V3.Ramp, z, ratio, v, base, walk, v, Law.Flee(V3, walk, walk), t, gap, route - x)
				if v > walk and ratio < 1 then v = walk + V3.CloseFactor * (v - walk) end
				v = math.max(Law.Approach(V3, v, walk, gap, LAG), Chase.HoldMinSpeed)
			end
			g += v * dt
		end
		return false, route - x, 60
	end

	print("  mesure soda : sur 4 départs du vigile, fuites réussies sans soda ; avec un soda au meilleur moment ; part des moments où il sauve un porteur pris sans lui")
	local saved, total = 0, 0
	for z = 3, 6 do
		for _, ratio in { 0.1, 0.3, 0.5, 0.7, 0.85, 0.95, 1 } do
			local without, best, good, tries, where = 0, 0, 0, 0, {}
			for _, start in STARTS do
				local safe, left, at = run(z, ratio, start)
				if safe then
					without += 1; best += 1
				else
					table.insert(where, string.format("%.0f", left))
					local once = false
					for press = 0, at, 0.25 do
						tries += 1
						if (run(z, ratio, start, press)) then good += 1; once = true end
					end
					if once then best += 1 end
				end
			end
			saved += best - without; total += 4 - without
			print(string.format("  mesure zone %d, %3.0f %% du panneau : sans %d/4%s ; avec %d/4%s", z, ratio * 100, without,
				if #where > 0 then " (pris à " .. table.concat(where, ", ") .. " studs de la safe)" else "", best,
				if tries > 0 then string.format(" ; %.0f %% des moments", 100 * good / tries) else ""))
			if ratio == 1 then check(without == 4, `Y2 zone {z} : au panneau, la fuite réussit déjà sans soda`) end
		end
	end
	print(string.format("  mesure soda : %d des %d fuites perdues deviennent gagnées", saved, total))
	check(total > 0, "Y3 des porteurs sont bien pris sans soda (la mesure mesure quelque chose)")

	print("  mesure prises : porteur AU PANNEAU, pris au milieu de son trajet par un autre joueur ; fuites réussies sur 4")
	for z = 3, 6 do
		local line = {}
		for _, h in { { "piège 2 s", 2 }, { "menottes 3 s", 3 } } do
			local n, late = 0, 0
			for _, start in STARTS do
				local _, _, whole = run(z, 1, start)
				local safe, _, t = run(z, 1, start, nil, { whole / 2, h[2] })
				if safe then n += 1 else late = math.max(late, t - whole / 2) end
			end
			table.insert(line, string.format("%s : %d/4, attrapé au plus tard %.1f s après", h[1], n, late))
		end
		print(string.format("  mesure zone %d : %s", z, table.concat(line, " ; ")))
	end
	summary()
end
