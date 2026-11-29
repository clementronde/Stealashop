--!nocheck
-- Essai de la poursuite (29/11, critère de Cantin) : des porteurs identiques courent tout droit devant le vigile de
-- magasin de jour, loi V3 (Guard/ChaseLaw, Config/Chase.V3), économie active du jeu DEV (table 2, Config/Economy).
-- Lancé par modele.sh, après SOURCES, OPTIONS et tools/ironix/commun/charge.luau. Ne change rien au jeu.
--
-- Ce que le modèle reprend du jeu, tel quel :
--   * marche du porteur = StatsService.Refresh : Formulas.WalkSpeed(Speed, trail = 1) × Balance.Carry.NPCBoxSpeedMultiplier
--     (le modificateur « Carry » de CarryService, une seule fois), puis plafond Formulas.MaxWalkSpeed() ;
--   * vigile : base = celle de GuardService._LawSpeed pour un vigile de magasin : option A (29/11, Chase.V3.PanelBase
--     allumé) Zones[zone].PanelCarrySpeed, la marche d'un porteur au panneau objet compris ; sinon (arbre d'avant, ou
--     PanelBase à false) Zones[zone].GuardSpeed. Vitesse = ChaseLaw.Speed, puis ChaseLaw.Approach avec le retard
--     compensé ClientView.Lag à ping 0 (BaseSeconds), puis au moins Chase.HoldMinSpeed ; WalkSpeed réécrite à chaque
--     image si elle bouge de plus de 0,05 (distanceRuleStep) ;
--   * « marche » lue par la loi = Humanoid.WalkSpeed du porteur (elle ne change pas quand il s'arrête) ; « fuite » =
--     la part de sa vitesse qui l'éloigne du vigile (0 arrêté, − sa marche en demi-tour) ;
--   * départ : Chase.StartDelay s d'attente (état Wait), pas de temps de 1/60 s (Heartbeat) ;
--   * capture : écart ≤ Chase.ClientView.ContactReach (ChaseContactReachDev) ou Balance.Guard.CatchDistance, ou
--     croisement (écart ≤ 0, GuardService._LawCross).
-- Ce que le modèle suppose (écrit en tête du CSV) :
--   * Humanoid parfait : vitesse parcourue = vitesse demandée, sans accélération ni freinage (le jeu : presque vrai en
--     ligne droite, GuardService le dit « environ 700 studs/s² ») ; le vigile vise au-delà du voleur (AimLeadSeconds),
--     donc son MoveTo n'« arrive » jamais en ligne droite ;
--   * réseau parfait : la position estimée du voleur (ClientView.Estimate) est sa vraie place ; l'écart est celui que
--     voit le joueur ;
--   * ligne droite infinie, sans magasin à traverser : l'écart au départ (OPTIONS.Depart, 30 studs par défaut) n'est
--     écrit nulle part dans le code (il dépend de la place du vigile de ronde ou du GuardSpawn dans le magasin).
-- Courses : 0,5 ×, 1 × et 2 × la Speed du panneau, tout droit ; au panneau, « arret6 » (arrêt net à 6 s) et « demitour6 »
-- (demi-tour à 6 s, droit sur le vigile). Zone 1 (panneau 0) : en plus, Speed = Chase.Zone1SpeedRequired. Puis, par zone,
-- un balayage (sans CSV) : pente de l'écart après l'approche à 1, 2, 4, 10, 100, 10^4 et 10^8 × le panneau.

game = { GameId = 10779757060 } -- GameEnv.LabGameId : traité comme le jeu TEST (DEV) : table 2, variantes …Dev

local Features = charge("Config/Features")
local Economy = charge("Config/Economy")
local Balance = charge("Config/Balance")
local Formulas = charge("Config/Formulas")
local Zones = charge("Config/Zones")
local Chase = charge("Config/Chase")
local ChaseLaw = charge("Guard/ChaseLaw")

assert(Economy.Version == 2, "le modèle attend la table 2 (économie du jeu DEV) : Economy.Version = " .. tostring(Economy.Version))
assert(Features.ChaseV3Dev == true, "Features.ChaseV3Dev éteint : la V3 ne serait pas jouée dans le jeu DEV")

local DT = 1 / 60
local SAMPLE = 0.1
local V3 = Chase.V3
local CV = Chase.ClientView
local LAG = math.min(CV.BaseSeconds + 0 * Chase.LagPingFactor, CV.MaxSeconds) -- ping 0
local REACH = CV.ContactReach or Balance.Guard.CatchDistance
local START_DELAY = Chase.StartDelay
local HOLD_MIN = Chase.HoldMinSpeed
local CARRY = Balance.Carry.NPCBoxSpeedMultiplier
local BAND = 1 -- studs : « dans la bande de croisière » = |écart − D| ≤ BAND
local MANEUVER_AT = 6 -- s : arrêt net ou demi-tour
local OPTION_A = V3.PanelBase == true

local function walkOf(speedStat: number): number
	return math.min(Formulas.WalkSpeed(speedStat, 1) * CARRY, Formulas.MaxWalkSpeed())
end

-- La base du vigile de magasin, comme GuardService._LawSpeed.
local function baseOf(z): number
	if OPTION_A and z.PanelCarrySpeed ~= nil then
		return z.PanelCarrySpeed
	end
	return z.GuardSpeed
end

local function fmt(x: number, n: number?): string
	return string.format("%." .. tostring(n or 2) .. "f", x)
end

-- Une course : renvoie les lignes CSV, le résumé et la pente de l'écart après l'approche (studs/s).
-- maneuver : nil (tout droit), "arret" ou "demitour" (à MANEUVER_AT s).
local function run(zone: number, label: string, multiple: number, speedStat: number, maneuver: string?, duree: number?)
	local z = Zones[zone]
	local walk = walkOf(speedStat)
	local base = baseOf(z)
	local D = ChaseLaw.Distance(V3, walk)
	local xp, xg = 0, -OPTIONS.Depart
	local ws = 0 -- WalkSpeed du vigile
	local t = 0
	local rows = {}
	local nextSample = 0
	local approachEnd: number? = nil
	local gapAtApproachEnd: number? = nil
	local caught: number? = nil
	local safeAt = z.ReturnDistance / walk
	local gapAtSafe: number? = nil
	local gapAtManeuver: number? = nil
	local gapAt5: number? = nil -- écart 5 s et 10 s après la fin de l'approche
	local gapAt10: number? = nil
	local maxGuard = 0
	local cruise = {} -- {t, écart} après la fin de l'approche (et avant la manœuvre)
	local stopAt = duree or OPTIONS.Duree
	local function velocity(): number
		if maneuver ~= nil and t >= MANEUVER_AT then
			return if maneuver == "arret" then 0 else -walk
		end
		return walk
	end
	local function phaseOf(gap: number): string
		if t < START_DELAY then
			return "attente"
		elseif approachEnd == nil then
			return "approche"
		elseif maneuver ~= nil and t >= MANEUVER_AT then
			return maneuver
		elseif math.abs(gap - D) <= BAND then
			return "croisiere"
		elseif gap < D then
			return "rapprochement"
		end
		return "ecart_croissant"
	end
	local function sample(gap: number, phase: string)
		table.insert(rows, table.concat({
			zone, label, fmt(multiple, 1), string.format("%.6g", speedStat), fmt(t), fmt(gap), fmt(ws), fmt(walk),
			fmt(D), phase, if t >= safeAt then "1" else "0",
		}, ","))
	end
	while t <= stopAt + 1e-9 do
		local gap = xp - xg
		local vp = velocity()
		if gapAtSafe == nil and t >= safeAt then
			gapAtSafe = gap
		end
		if approachEnd ~= nil and gapAt5 == nil and t >= approachEnd + 5 then
			gapAt5 = gap
		end
		if approachEnd ~= nil and gapAt10 == nil and t >= approachEnd + 10 then
			gapAt10 = gap
		end
		if maneuver ~= nil and gapAtManeuver == nil and t >= MANEUVER_AT then
			gapAtManeuver = gap
		end
		if t >= START_DELAY then
			if gap <= REACH then
				caught = t
				sample(gap, "capture")
				break
			end
			if approachEnd == nil and gap <= D + BAND then
				approachEnd, gapAtApproachEnd = t, gap
			end
			local away = math.clamp(vp, -walk, walk)
			local speed = ChaseLaw.Speed(V3, base, walk, gap, away)
			local receding = if gap > 1 then away else math.min(math.abs(vp), walk)
			speed = ChaseLaw.Approach(V3, speed, receding, gap, LAG)
			speed = math.max(speed, HOLD_MIN)
			if math.abs(speed - ws) > 0.05 then
				ws = speed
			end
		end
		if approachEnd ~= nil and (maneuver == nil or t < MANEUVER_AT) then
			table.insert(cruise, { t, gap })
		end
		if t + 1e-9 >= nextSample then
			sample(gap, phaseOf(gap))
			nextSample += SAMPLE
		end
		maxGuard = math.max(maxGuard, ws)
		xp += vp * DT
		xg += ws * DT
		t += DT
	end
	-- Pente de l'écart après l'approche (moindres carrés, studs/s ; on laisse 1 s après la fin de l'approche).
	local slope: number? = nil
	if approachEnd then
		local n, sx, sy, sxx, sxy = 0, 0, 0, 0, 0
		for _, p in cruise do
			if p[1] >= approachEnd + 1 then
				n += 1
				sx += p[1]
				sy += p[2]
				sxx += p[1] * p[1]
				sxy += p[1] * p[2]
			end
		end
		if n >= 10 then
			slope = (n * sxy - sx * sy) / (n * sxx - sx * sx)
		end
	end
	local after = if maneuver ~= nil
		then string.format(" ; %s à %d s (écart %s) : %s", if maneuver == "arret" then "arrêt net" else "demi-tour", MANEUVER_AT,
			if gapAtManeuver then fmt(gapAtManeuver, 1) else "—",
			if caught and caught >= MANEUVER_AT then `pris {fmt(caught - MANEUVER_AT)} s après` else (if caught then "pris avant" else "PAS PRIS"))
		else ""
	local summary = string.format(
		"zone %d, %s (Speed %s) : porteur %s studs/s, vigile %s, D %s ; fin d'approche %s ; écart ensuite %s, à fin + 5 s %s, à fin + 10 s %s%s ; capture %s ; zone safe (%d studs) à %s s, écart %s ; vigile au plus %s studs/s",
		zone, label, string.format("%.4g", speedStat), fmt(walk), fmt(base), fmt(D, 1),
		if approachEnd then `{fmt(approachEnd)} s (écart {fmt(gapAtApproachEnd :: number, 1)})` else "jamais",
		if slope then `{fmt(slope, 3)} studs/s` else "—",
		if gapAt5 then fmt(gapAt5, 2) else (if caught then "pris" else "—"),
		if gapAt10 then fmt(gapAt10, 2) else (if caught then "pris" else "—"),
		after,
		if caught then `{fmt(caught)} s` else "non",
		z.ReturnDistance, fmt(safeAt), if gapAtSafe then fmt(gapAtSafe, 1) else (if caught and caught < safeAt then "pris avant" else "—"),
		fmt(maxGuard, 1)
	)
	return rows, summary, slope
end

print("# Modèle hors Studio de la poursuite V3 (vigile de magasin de jour, porteur d'un objet qui fuit tout droit à pleine allure).")
print("# SUPPOSITION : Humanoid parfait (vitesse parcourue = vitesse demandée, sans accélération) ; réseau parfait (position estimée = vraie place, ping 0, retard compensé " .. fmt(LAG) .. " s pour ChaseLaw.Approach).")
print(string.format("# Sources au commit %s ; économie table %d (jeu DEV/TEST/LAB) ; StartDelay %s s ; écart au départ %s studs ; capture à %s studs ; pas %s s ; une ligne toutes les %s s.",
	OPTIONS.Base, Economy.Version, fmt(START_DELAY, 1), fmt(OPTIONS.Depart, 0), fmt(REACH, 1), fmt(DT, 4), fmt(SAMPLE, 1)))
print("# Base du vigile : " .. (if OPTION_A then "option A (Chase.V3.PanelBase) = Zones[zone].PanelCarrySpeed, marche d'un porteur au panneau, objet compris" else "Zones[zone].GuardSpeed (arbre sans l'option A)") .. ".")
print("# Vitesse du porteur = " .. Balance.Stats.RealSpeedScale .. " × min(" .. Balance.Stats.MaxWalkSpeed .. ", " .. Balance.Stats.BaseWalkSpeed .. " + " .. Balance.Stats.WalkPerDecade .. " × log10(1 + Speed × trail / " .. Balance.Stats.SpeedScale .. ")) × " .. CARRY .. " (objet, une fois), plafond " .. Formulas.MaxWalkSpeed() .. " ; trail 1.")
print("# Phases : attente (StartDelay), approche (jusqu'à |écart − D| ≤ 1 stud la première fois), puis croisiere (|écart − D| ≤ 1), rapprochement (écart < D − 1), ecart_croissant (écart > D + 1), arret / demitour (après la manœuvre), capture.")
print(string.format("RESUME;configuration : Features.ChaseV3 %s, ChaseV3Dev %s, ChaseContactReach %s, ChaseContactReachDev %s ; économie table %d ; Chase.V3.PanelBase %s (base du vigile : %s) ; D = max(%s, %s s × marche), ReturnGain %s, plafond %s × marche ; capture à %s studs ; écart au départ %s studs ; StartDelay %s s ; retard compensé %s s ; sources au commit %s",
	tostring(Features.ChaseV3), tostring(Features.ChaseV3Dev), tostring(Features.ChaseContactReach), tostring(Features.ChaseContactReachDev), Economy.Version,
	tostring(V3.PanelBase), if OPTION_A then "Zones.PanelCarrySpeed" else "Zones.GuardSpeed", fmt(V3.HoldDistance, 0), fmt(V3.HoldSeconds, 1), fmt(V3.ReturnGain, 1),
	fmt(1 + V3.ReturnSurplusFactor, 1), fmt(REACH, 2), fmt(OPTIONS.Depart, 0), fmt(START_DELAY, 1), fmt(LAG, 2), OPTIONS.Base))
print("zone,course,multiple_panneau,speed_stat,t_s,ecart_studs,v_vigile_demandee,v_porteur,D_studs,phase,zone_safe_atteinte")

for word in string.gmatch(OPTIONS.Zones, "%d+") do
	local zone = tonumber(word) :: number
	local z = Zones[zone]
	assert(z, "zone inconnue " .. word)
	local panel = z.SpeedRequired
	print(string.format("RESUME;zone %d : panneau Speed %s ; marche au panneau (sans objet) %s, avec l'objet %s ; base du vigile %s (GuardSpeed %s%s) ; ReturnDistance %d",
		zone, string.format("%.4g", panel), fmt(Formulas.WalkSpeed(panel, 1)), fmt(walkOf(panel)), fmt(baseOf(z)), fmt(z.GuardSpeed),
		if z.PanelCarrySpeed then ", PanelCarrySpeed " .. fmt(z.PanelCarrySpeed, 4) else "", z.ReturnDistance))
	local courses = { { "0.5x", 0.5 }, { "0.9x", 0.9 }, { "1x", 1 }, { "1.1x", 1.1 }, { "2x", 2 }, { "arret6", 1, false, "arret" }, { "demitour6", 1, false, "demitour" } }
	if panel <= 0 then
		-- Zone 1 : panneau à 0. Les trois courses sont identiques (0,5 × 0 = 2 × 0 = 0). En plus, pour voir ce qui change
		-- au-dessus de 0 : Chase.Zone1SpeedRequired (le minimum que la V2 substitue au 0 du panneau ; la V3 ne le lit pas).
		table.insert(courses, { "Zone1SpeedRequired", Chase.Zone1SpeedRequired, true })
	end
	for _, c in courses do
		local speedStat = if c[3] then c[2] else c[2] * panel
		local rows, summary = run(zone, c[1], if c[3] then 0 else c[2], speedStat, c[4])
		for _, line in rows do
			print(line)
		end
		print("RESUME;  " .. summary)
	end
	-- Balayage : jusqu'à quel multiple du panneau l'écart tient (pente ≈ 0) ; 40 s de course, sans CSV.
	local parts = {}
	local reference = if panel > 0 then panel else Chase.Zone1SpeedRequired
	for _, m in { 1, 2, 4, 10, 100, 1e4, 1e8 } do
		local _, _, slope = run(zone, "balayage", m, m * reference, nil, 40)
		table.insert(parts, string.format("%s × → %s (marche %s)", string.format("%.4g", m), if slope then fmt(slope, 3) else "—", fmt(walkOf(m * reference))))
	end
	print(string.format("RESUME;  zone %d, balayage (pente de l'écart après l'approche, studs/s, sur 40 s ; référence Speed %s) : %s",
		zone, string.format("%.4g", reference), table.concat(parts, " ; ")))
end
