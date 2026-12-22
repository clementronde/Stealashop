--!nocheck
-- Assemblé par rampe-zone2.sh. Course en ligne droite de ROUTE studs ; le vigile est à `depart` studs derrière et sort du magasin
-- à 40 studs/s pendant `sortie` s avant de suivre la loi (mesuré dans le DEV le 21/12 : départs à 66 à 99 studs, 1 à 3 s) ; écart « estimé » du serveur = écart réel + vitesse × retard compensé (Guard/ClientView) ; capture quand le
-- vigile, tel que le joueur l'a vu il y a un retard, est à ContactReach. Écarts rendus : ceux que voit le joueur. Même enchaînement que GuardService._LawSpeed : loi,
-- rampe, CloseFactor sous le panneau, borne d'arrivée. Hypothèses (pas des valeurs du jeu) : ligne droite, Humanoid parfait.
game = { GameId = 10774974820 }
if OPTIONS.Seuil > 0 and OPTIONS.Zone == 3 then
	SOURCES["Config/Zones"] = string.gsub(SOURCES["Config/Zones"], "\nif ZONE2_SIGN then\n", `\nList[3].SpeedRequired = {OPTIONS.Seuil}\nif ZONE2_SIGN then\n`)
elseif OPTIONS.Seuil > 0 then
	SOURCES["Config/Zones"] = string.gsub(SOURCES["Config/Zones"], "local ZONE2_SIGN_SPEED = [%d_]+", `local ZONE2_SIGN_SPEED = {OPTIONS.Seuil}`)
end
local Balance, Formulas, Zones, Chase = charge("Config/Balance"), charge("Config/Formulas"), charge("Config/Zones"), charge("Config/Chase")
local Law, Ramp = charge("Guard/ChaseLaw"), charge("Guard/ChaseRamp")
local ZONE = OPTIONS.Zone or 2 -- ZONE=3 : étude du 22/12 (L-995), la rampe fixe de la zone 3
local V3, CV, zone = Chase.V3, Chase.ClientView, Zones[ZONE]
local LAG, REACH = CV.BaseSeconds + (OPTIONS.Ping or 50) / 1000 * Chase.LagPingFactor, CV.ContactReach or Balance.Guard.CatchDistance -- PING, 50 ms par défaut
local ROUTE = if ZONE == 3 then 398 else 190 -- zone 3 : 421,7 studs vitrine -> safe, moins les 24 de la zone 2 ; studs, courses mesurées le 21/12 : 3,7 à 4,4 s à 45 à 55 studs/s (vitrine -> bord de la zone safe : 214)
local margin = V3.Ramp.Margin[ZONE]
if margin and (OPTIONS.Avance > 0 or OPTIONS.Pente > 0) then
	margin = { AtPanel = if OPTIONS.Avance > 0 then OPTIONS.Avance else margin.AtPanel, Slope = if OPTIONS.Pente > 0 then OPTIONS.Pente else margin.Slope, LawSlack = margin.LawSlack }
end
local RAMP = { Zones = V3.Ramp.Zones, Margin = { [ZONE] = margin }, Gain = V3.Ramp.Gain, Seconds = V3.Ramp.Seconds, LawSlack = V3.Ramp.LawSlack, SpeedSlack = V3.Ramp.SpeedSlack }
if not OPTIONS.Rampe then
	RAMP.Zones = {}
end

function walkOf(speed)
	return math.min(Formulas.WalkSpeed(speed, 1) * Balance.Carry.NPCBoxSpeedMultiplier, Formulas.MaxWalkSpeed())
end

-- rend « safe », écart vu à l'arrivée, écart vu le plus court ; ou « pris », studs qui restaient.
function fuite(speed, depart, sortie, hesite)
	local walk, base, ratio = walkOf(speed), zone.PanelCarrySpeed, speed / zone.SpeedRequired
	local dt, t, porteur, vigile, vitesse, state, histo, court = 1 / 60, 0, 0, -depart, 0, {}, {}, math.huge
	while t < 60 do
		local pv = if hesite and porteur > ROUTE / 2 and t < hesite.Fin then 0 else walk
		if hesite and porteur > ROUTE / 2 and hesite.Fin == math.huge then
			hesite.Fin = t + hesite.S
		end
		porteur += pv * dt
		table.insert(histo, vigile)
		local vu = histo[math.max(1, #histo - math.floor(LAG / dt))]
		court = math.min(court, porteur - vu)
		if porteur >= ROUTE then
			return "safe", porteur - vu, court
		end
		if t < sortie then
			vitesse = 40
			vigile += vitesse * dt
		else
			local est = porteur + pv * LAG - vigile
			if porteur - vu <= REACH then
				return "pris", ROUTE - porteur, court
			end
			local v = Law.Speed(V3, base, walk, est, pv)
			v = Ramp.Step(state, RAMP, ZONE, ratio, v, base, walk, vitesse, Law.Flee(V3, walk, pv), t, est, ROUTE - porteur)
			if v > walk and ratio < 1 then
				v = walk + V3.CloseFactor * (v - walk)
			end
			v = math.max(Law.Approach(V3, v, pv, est, LAG), Chase.HoldMinSpeed)
			vitesse = v
			vigile += v * dt
		end
		t += dt
	end
	return "pris", ROUTE - porteur, court
end

if TESTS then
	return
end
print(`Zone {ZONE} : panneau {zone.SpeedRequired}, marche avec l'objet au panneau {string.format("%.1f", walkOf(zone.SpeedRequired))}, rampe {tostring(RAMP.Zones[ZONE] == true)}, avance visée {margin and margin.AtPanel}, retard {LAG} s, capture {REACH}`)
print("S = safe et écart vu à l'arrivée ; P = pris, à n studs de la safe")
print("Speed  | vigile à 66 studs, sortie 1 s | 66, 2 s | 90, 1 s | 90, 2 s | 99, 3 s | 90, 2 s et 0,3 s d'arrêt")
for _, speed in OPTIONS.Vitesses or { 100, 420, 1000, 1500, 2000, 2500, 3000, 4000, 4500, 5000, 5500, 7500, 10000, 15000 } do
	local cells = {}
	for _, c in { { 66, 1 }, { 66, 2 }, { 90, 1 }, { 90, 2 }, { 99, 3 }, { 90, 2, 0.3 } } do
		local k, x = fuite(speed, c[1], c[2], if c[3] then { S = c[3], Fin = math.huge } else nil)
		table.insert(cells, string.format("%s %3.0f", if k == "safe" then "S" else "P", x))
	end
	print(string.format("%6d | %s", speed, table.concat(cells, " | ")))
end
