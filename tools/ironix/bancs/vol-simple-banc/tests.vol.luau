-- Banc vol-simple (Clément 16/12, L-933 / L-931 ; T-116) : harnais du banc l806 (vrai GuardService, ronde, alerte, inspection).
-- Collé après les aides de tests.a249.luau et tests.luau d'a193. Attentes en littéraux (jamais recalculées avec Config).
--   config / configcoupe  (2) portée de repérage 35 → 25 (cône du serveur, cône dessiné, zone de suivi 70 → 50) ;
--                         (4) retard compensé avec GetNetworkPing × 1 (allumé) ou × 2 (coupé) : Guard/ClientView,
--                         Shared/ChaseIntercept (client), Guard/ConeMatch
--   vitre / vitresans / vitrecoupe  (1) casse de la vitrine : allumé, le vigile de ronde ne se tourne pas (pas de regard
--                         Guard/Inspect sur le bruit), « ? » BB_GuardSuspicious sur sa tête 1,5 s si posé, rien sinon ;
--                         coupé : il se tourne vers elle (le code d'avant), sans « ? »
local ST = A193_SCENARIO
local ON = VOL_ON == true
local BASE = if string.sub(ST, -5) == "coupe" then string.sub(ST, 1, -6) else ST
local FeaturesCfg = sharedModule("Config/Features")
local GuardsCfg = sharedModule("Config/Guards")
local ChaseCfg = sharedModule("Config/Chase")
local MARK = "BB_GuardSuspicious"

local function near(a, b, eps)
	return type(a) == "number" and math.abs(a - b) <= (eps or 1e-6)
end

local SWITCHES = { "GuardNoTurnOnGlass", "GuardSightRadiusV2", "SingleGuideArrow", "ChasePingRoundTrip" }
local devOk = true
for _, name in SWITCHES do
	devOk = devOk and FeaturesCfg[name .. "Dev"] == true
end
check(devOk, "U0 les quatre interrupteurs …Dev à true dans le fichier (GuardNoTurnOnGlass, GuardSightRadiusV2, SingleGuideArrow, ChasePingRoundTrip)")
check(Guard._GlassMark ~= nil, "U0b Guard/GlassMark chargé par GuardService (champ _GlassMark)")

---------------------------------------------------------------- (2) et (4) : réglages lus au chargement
if BASE == "config" then
	local prodOk = true
	for _, name in SWITCHES do
		prodOk = prodOk and (FeaturesCfg[name] == true) == ON
	end
	check(prodOk, "U1 PROD : les quatre " .. (if ON then "allumés par le banc" else "à false (fichier)"))

	-- (2) portée de repérage
	check(GuardsCfg.Alert.Range == (if ON then 25 else 35), "V1 Guards.Alert.Range = " .. (if ON then "25" else "35") .. " (" .. tostring(GuardsCfg.Alert.Range) .. ")")
	check(GuardsCfg.Notice.Trot2xRange == (if ON then 50 else 70), "V2 zone de suivi Notice.Trot2xRange = " .. (if ON then "50" else "70") .. " (" .. tostring(GuardsCfg.Notice.Trot2xRange) .. ")")
	check(GuardsCfg.Alert.ConeAngle == 40, "V3 angle du cône inchangé (40°)")
	local Alert = Guard._DayAlert
	check(Alert ~= nil, "V4 Guard/DayAlert chargé")
	if Alert then
		local look = Vector3.new(0, 0, -1)
		check(Alert.InCone(look, Vector3.new(0, 0, -20)) == true, "V5 joueur à 20 studs droit devant : repéré")
		check(Alert.InCone(look, Vector3.new(0, 0, -30)) == not ON, "V6 joueur à 30 studs droit devant : " .. (if ON then "pas repéré" else "repéré"))
		check(Alert.InCone(look, Vector3.new(0, 0, -34)) == not ON and Alert.InCone(look, Vector3.new(0, 0, -36)) == false,
			"V7 à 34 studs : " .. (if ON then "pas repéré" else "repéré") .. " ; à 36 : jamais")
	end
	local Cone = sharedModule("GuardLightCone")
	local length = Cone.Beam(nil, false)
	check(near(length, if ON then 25 else 35), "V8 cône dessiné chez le joueur : " .. tostring(length) .. " studs (même portée)")

	-- (4) ping aller-retour
	check(ChaseCfg.ClientView.BaseSeconds == 0.34 and ChaseCfg.ClientView.MaxSeconds == 0.6 and GuardsCfg.ConeMatch.LagBase == 0.34
		and GuardsCfg.ConeMatch.LagMax == 0.6, "P0 tampons 0,34 s, plafond 0,6 s (prémisse des attentes ci-dessous)")
	check(ChaseCfg.LagPingFactor == (if ON then 1 else 2) and GuardsCfg.ConeMatch.LagPingFactor == (if ON then 1 else 2),
		"P1 facteur du ping : " .. (if ON then "1" else "2") .. " (Chase et Guards.ConeMatch)")
	local P = thief(speedFor(40))
	local viewFolder = SERVICES:FindFirstChild("_volClientView")
	local View = if viewFolder then requireModule(viewFolder:FindFirstChild("ClientView"), SERVER_SIDE) else nil
	local Icept = sharedModule("ChaseIntercept")
	local Match = Guard._ConeMatch
	check(View ~= nil and Match ~= nil, "P2 Guard/ClientView et Guard/ConeMatch chargés")
	-- Le faux GetNetworkPing rend ici PING[P] tel quel (A193_ROUND_TRIP retiré le temps de ces contrôles ; ext36 le double sinon) :
	-- ces valeurs sont « ce que Roblox renvoie ».
	local roundTripSaved = A193_ROUND_TRIP
	A193_ROUND_TRIP = nil
	-- 50 ms : coupé 0,34 + 0,10 = 0,44 s ; allumé 0,34 + 0,05 = 0,39 s. 200 ms : coupé 0,74 → plafond 0,6 ; allumé 0,54.
	local cases = { { ping = 0.05, off = 0.44, on = 0.39 }, { ping = 0.2, off = 0.6, on = 0.54 }, { ping = 0, off = 0.34, on = 0.34 } }
	for _, case in cases do
		PING[P] = case.ping
		local want = if ON then case.on else case.off
		local label = string.format("ping %d ms", case.ping * 1000)
		if View then
			check(near(View.Lag(P), want), "P3 Guard/ClientView.Lag, " .. label .. " : " .. tostring(want) .. " s (" .. tostring(View.Lag(P)) .. ")")
		end
		check(near(Icept.Lag(case.ping), want), "P4 Shared/ChaseIntercept.Lag (client), " .. label .. " : " .. tostring(want) .. " s (" .. tostring(Icept.Lag(case.ping)) .. ")")
		if Match then
			check(near(Match.Lag(P), want), "P5 Guard/ConeMatch.Lag, " .. label .. " : " .. tostring(want) .. " s (" .. tostring(Match.Lag(P)) .. ")")
		end
	end
	PING[P] = 0
	A193_ROUND_TRIP = roundTripSaved
end

---------------------------------------------------------------- (1) casse de la vitrine, vrai GuardService
local function patrollerOf(store)
	local active = Workspace:FindFirstChild("ActiveGuards")
	local box = store:FindFirstChild("Bounds")
	for _, m in (if active then active:GetChildren() else {}) do
		local r = m:FindFirstChild("HumanoidRootPart")
		if r and m:GetAttribute("GuardPatrol") == true then
			local p = box.CFrame:Inverse() * r.Position
			if math.abs(p.X) <= box.Size.X / 2 + 0.5 and math.abs(p.Z) <= box.Size.Z / 2 + 0.5 then
				return m
			end
		end
	end
	return nil
end

if BASE == "vitre" or BASE == "vitresans" then
	local GlassOn = Guard._GlassMark and Guard._GlassMark.On()
	check(GlassOn == ON, "W0 GuardNoTurnOnGlass " .. (if ON then "allumé" else "coupé") .. " (Guard/GlassMark.On)")
	-- 17/12 (agent vigile) : magasin en zone 2 : en zone 1, sans lampe (L-941, GuardZoneLight), le vigile ne contrôle
	-- personne et la casse n'est même pas notée (W4, W5 rouges depuis L-941, sans rapport avec la casse).
	STORE_A:SetAttribute("Zone", 2)
	STORE_B:SetAttribute("Zone", 2)
	advance(3)
	local model = patrollerOf(STORE_A)
	check(model ~= nil, "W1 un vigile de ronde dans le 1er magasin")
	if model then
		local head = model:FindFirstChild("Head")
		local function inspection()
			return Guard._Inspections[model]
		end
		local rec0 = inspection()
		local noises0 = if rec0 then rec0.noises else 0
		local P = thief(speedFor(40))
		ensureOpen(P, STORE_A) -- casse la vitrine, puis 1,1 s
		local rec = inspection()
		local noises = if rec then rec.noises else 0
		local markNow = head ~= nil and head:FindFirstChild(MARK) ~= nil
		print(string.format("  mesure %s : regards sur un bruit %d → %d, « ? » sur la tête : %s", ST, noises0, noises, tostring(markNow)))
		check(STORE_A:FindFirstChild("Window"):GetAttribute("Broken") == true, "W2 vitrine cassée")
		if ON then
			check(noises == noises0 and not logHas("il se tourne vers elle (GuardInspect)"), "W3 il ne se tourne pas vers la vitrine (aucun regard Guard/Inspect sur le bruit)")
			check(logHas("il ne se retourne pas (GuardNoTurnOnGlass"), "W4 sortie : une ligne GuardNoTurnOnGlass")
			if VOL_BB then
				check(markNow, "W5 « ? » BB_GuardSuspicious posé sur sa tête")
				advance(1)
				check(head:FindFirstChild(MARK) == nil, "W6 « ? » retiré après 1,5 s (NoiseMarkTime)")
			else
				check(not markNow, "W5 BB_GuardSuspicious pas livré : rien n'est créé")
			end
			check(chaserOf(P) == nil, "W7 pas de poursuite à la casse")
		else
			check(noises == noises0 + 1 and logHas("il se tourne vers elle (GuardInspect)"), "W3 coupé : il se tourne vers la vitrine (le code d'avant)")
			check(not markNow and not logHas("GuardNoTurnOnGlass"), "W4 coupé : pas de « ? », rien de L-933")
		end
	end
end

print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))
