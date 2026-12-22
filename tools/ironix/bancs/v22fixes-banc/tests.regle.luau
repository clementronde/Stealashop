-- Banc v22fixes, parties « règle » et « serveur » (L-932 et L-935 point 1, Clément 16/12 ; Features.UnboxV22Fixes /
-- UnboxV22FixesDev ; Config/Lockpick.OnOpen.V22Fixes). Faux arbre du banc crochetage (prelude.luau) : vrais Config/Lockpick,
-- Features, Shared/Lockpick, UnboxPlan, et vrai server/Services/Reveal/OpenPick avec un faux Net et une horloge du banc.
-- V22_MODE (posé par run.sh) : « on » (jeu DEV, fichier tel quel : allumé), « prodon » (jeu hors DEV, fichier : allumé),
-- « prod » (jeu hors DEV, UnboxV22Fixes = false : éteint), « off » (jeu DEV, les deux à false : éteint). Éteint = exactement comme avant (attentes de 967e44a4).
-- Attentes en littéraux, calculées à la main :
--   A (a) zone du crochetage : tracée entière entre 30 et 60 % du tour devant l'aiguille (allumé) ; 150° à 300° (éteint) ;
--   D (d) départ de l'aiguille : 0,35 s (allumé), 0,8 s (éteint) ; durée la plus longue d'une série ;
--   E (e) test raté ou trop lent : la série continue (allumé), elle s'arrête (éteint) ;
--   H (h) plafond du serveur d'une ouverture : ≥ 38,7 s avec la v22b (allumé), celui d'avant (éteint) ;
--   S serveur (Reveal/OpenPick) : « Retry » envoyé et série continuée (allumé), « Fail » et fin (éteint).

local MODE = V22_MODE
-- 22/12 : UnboxV22Fixes vaut true partout depuis l'alignement PROD = DEV (Cantin 17/12, f0cd3ef2). « prodon » : jeu hors DEV,
-- fichier tel quel (allumé) ; « prod » : jeu hors DEV, UnboxV22Fixes remis à false (éteint) ; « off » : les deux à false.
local ON = MODE == "on" or MODE == "prodon"
LOADED["Config/ProductIds"].IsDev = MODE ~= "prod" and MODE ~= "prodon"

local Features = load("Config/Features")
local Config = load("Config/Lockpick")
local Rule = load("Lockpick")
local Plan = load("UnboxPlan")
local OPEN = Config.OnOpen
local T0 = 1000

-- rng qui rend les valeurs de `values` dans l'ordre, puis 0,5.
local function seq(values: { number }): () -> number
	local i = 0
	return function(): number
		i += 1
		return values[i] or 0.5
	end
end
-- Écart d'angle devant l'aiguille `needle`, dans le sens `dir`, jusqu'au centre `center` (0 à 360).
local function ahead(needle: number, center: number, dir: number): number
	return if dir == -1 then (needle - center) % 360 else (center - needle) % 360
end
-- Première heure, après le départ de l'aiguille et le début du test, où l'aiguille de la session est à `angle` degrés.
local function timeAt(s: any, angle: number): number
	local a = angle % 360
	if s.Dir == -1 then
		a = (360 - a) % 360
	end
	local t = s.Origin + a / 360 * s.Turn
	local start = math.max(s.StepStart, s.Origin + 1e-6)
	while t < start do
		t += s.Turn
	end
	return t
end

------------------------------------------------------------------------------------------------------------------------
-- F. Interrupteur et réglages
check(Features.UnboxV22Fixes == ON, `F1 UnboxV22Fixes = {ON} (fichier : allumé partout, Cantin 17/12 ; remis à false dans les passes prod et off)`)
if MODE == "off" then
	check(Features.UnboxV22FixesDev == false, "F2 passe coupée : UnboxV22FixesDev = false dans la copie")
else
	check(Features.UnboxV22FixesDev == true, "F2 UnboxV22FixesDev : DEV allumé")
end
check(Rule.FixesOn() == ON, `F3 Lockpick.FixesOn() = {ON} (mode {MODE})`)
local V = OPEN.V22Fixes
check(type(V) == "table" and V.AheadShare[1] == 0.3 and V.AheadShare[2] == 0.6 and V.LeadIn == 0.35 and V.KeepGoing == false,
	"F4 Config/Lockpick.OnOpen.V22Fixes : 30 à 60 %, départ 0,35 s, série arrêtée au premier raté (Cantin 17/12)")
check(V.Grades == nil and V.GradeTexts == nil and Rule.Grade == nil, "F5 A0 : aucune classe PERFECT / GOOD (F-005, après Clément)")
check(V.FilmSeconds == 24.7 and V.SoundSeconds == 6 and V.CapMargin == 8, "F6 plafond : film 24,7 s + sons 6 s + marge 8 s")
-- Réglages d'avant inchangés (coupé = comme avant).
check(OPEN.LeadIn == 0.8 and OPEN.MinAheadDegrees == 150 and OPEN.MaxAheadDegrees == 300 and OPEN.MaxTurns == 1 and OPEN.GraceDegrees == 3
	and OPEN.HitReact == "Jump", "F7 réglages d'avant inchangés (0,8 s, 150° à 300°, 1 tour, grâce 6°, Jump)")
local S = Rule.OpenSettings()
check(S.KeepGoing ~= true and (S.AheadShare ~= nil) == ON, "F8 OpenSettings() suit l'interrupteur (KeepGoing coupé, Cantin 17/12)")
check(Rule.OpenSettings(nil, false).KeepGoing == nil and Rule.OpenSettings(nil, false).AheadShare == nil and Rule.OpenSettings(nil, false).LeadIn == 0.8,
	"F9 OpenSettings(nil, false) : réglages d'avant, sans rien de V22Fixes")

------------------------------------------------------------------------------------------------------------------------
-- A. (a) Zone du crochetage (centre ; demi-zone tracée 23°, 21°, 19°, 17° aux tests 1 à 4)
-- Test 1 : aiguille à 0°, horaire. Allumé : centre de 108 + 23 = 131° (tirage 0) à 216 − 23 = 193° (tirage 1).
local lo = Rule.New(T0, seq({ 0 }), S)
local hi = Rule.New(T0, seq({ 1 }), S)
local mid = Rule.New(T0, seq({ 0.5 }), S)
if ON then
	check(near(lo.Center, 131, 1e-6) and near(hi.Center, 193, 1e-6) and near(mid.Center, 162, 1e-6),
		`A1 test 1 : centre de 131° à 193° (lus {lo.Center}, {hi.Center}, {mid.Center})`)
else
	check(near(lo.Center, 150, 1e-6) and near(hi.Center, 300, 1e-6) and near(mid.Center, 225, 1e-6),
		`A1 test 1 (éteint) : centre de 150° à 300°, comme avant (lus {lo.Center}, {hi.Center}, {mid.Center})`)
end
-- Tests 2 à 4 : après une réussite, aiguille dans l'autre sens ; zone tracée entière dans [108°, 216°] devant elle.
local worstLow, worstHigh, steps = 360, 0, 0
for _, r in { 0, 0.1, 0.37, 0.5, 0.81, 1 } do
	local s = Rule.New(T0, seq({ 0.5, r, r, r }), S)
	for step = 1, 3 do
		local t = timeAt(s, s.Center)
		local verdict = Rule.Press(s, step, t, t, seq({ r }), S)
		if verdict ~= "Hit" then
			break
		end
		local needle = Rule.AngleAt(s.Origin, s.Turn, t, s.Dir)
		local a = ahead(needle, s.Center, s.Dir)
		worstLow = math.min(worstLow, a - s.Half)
		worstHigh = math.max(worstHigh, a + s.Half)
		steps += 1
	end
end
if ON then
	check(steps == 18 and worstLow >= 108 - 1e-6 and worstHigh <= 216 + 1e-6,
		`A2 tests 2 à 4 : zone tracée entre {worstLow}° et {worstHigh}° devant l'aiguille (attendu dans 108° à 216°, 18 tests)`)
else
	check(steps == 18 and worstLow < 150 and worstHigh > 216, `A2 tests 2 à 4 (éteint) : zone de 150° à 300° devant l'aiguille, comme avant ({worstLow}° à {worstHigh}°)`)
end
-- Le tirage 1 au test 4 (demi-zone 17°) : bord loin à 216° exactement.
do
	local s = Rule.New(T0, seq({ 0.5, 0.5, 0.5, 1 }), S)
	for step = 1, 3 do
		local t = timeAt(s, s.Center)
		Rule.Press(s, step, t, t, seq({ if step == 3 then 1 else 0.5 }), S)
	end
	local needle = Rule.AngleAt(s.Origin, s.Turn, s.StepStart, s.Dir)
	local a = ahead(needle, s.Center, s.Dir)
	if ON then
		check(s.Step == 4 and near(s.Half, 17, 1e-9) and near(a, 199, 1e-6), `A3 test 4, tirage 1 : centre à 199° devant (lu {a}°)`)
	else
		check(s.Step == 4 and near(a, 300, 1e-6), `A3 test 4, tirage 1 (éteint) : 300° devant, comme avant (lu {a}°)`)
	end
end

------------------------------------------------------------------------------------------------------------------------
-- D. (d) Départ de l'aiguille et durée la plus longue d'une série
check(near(lo.Origin - T0, if ON then 0.35 else 0.8, 1e-9), `D1 aiguille partie {lo.Origin - T0} s après le 1er test (attendu {if ON then 0.35 else 0.8})`)
-- LeadIn + 1 tour de chaque test + MaxLag : (1,6 + 1,3 + 1,05 + 0,85) + 4 × 0,3 = 6 s.
check(near(Rule.OpenMaxSeconds(), if ON then 8.86 else 9.31, 1e-9), `D2 série la plus longue : {Rule.OpenMaxSeconds()} s (attendu {if ON then 8.86 else 9.31} ; tours 2,43 + 1,98 + 1,6 + 1,3 s, Cantin 17/12)`)

------------------------------------------------------------------------------------------------------------------------
-- E. (e) Test raté ou trop lent
-- Cantin 17/12 : KeepGoing coupé dans Config (un raté finit la série). Le mécanisme reste testé allumé (SE, copie avec
-- KeepGoing = true) ; E10 vérifie la règle de Config.
local SE = table.clone(S)
if ON then SE.KeepGoing = true end
do
	local s = Rule.New(T0, seq({ 0.5, 0.5, 0.5, 0.5 }), SE)
	-- Appui à 90° du centre (hors de la zone et de la grâce).
	local t = timeAt(s, s.Center + 90)
	local v = Rule.Press(s, 1, t, t, seq({ 0.5 }), SE)
	if ON then
		check(v == "Missed" and s.Step == 2 and s.Done == false and s.Hits == 0, `E1 raté au test 1 : « Missed », test 2, série continuée (lu {v}, test {s.Step})`)
		check(s.Dir == -1 and near(s.StepStart, t, 1e-9), "E2 test 2 posé à la réception, aiguille dans l'autre sens")
		local t2 = timeAt(s, s.Center)
		check(Rule.Press(s, 2, t2, t2, seq({ 0.5 }), SE) == "Hit" and s.Hits == 1 and s.Step == 3, "E3 réussite au test 2 : une réussite, test 3")
		-- Trop tard au test 3 (après la limite).
		local late = s.Deadline + 0.05
		check(Rule.Press(s, 3, late, late, seq({ 0.5 }), SE) == "Slow" and s.Step == 4 and not s.Done, "E4 trop tard au test 3 : « Slow », test 4")
		local t4 = timeAt(s, s.Center)
		check(Rule.Press(s, 4, t4, t4, seq({ 0.5 }), SE) == "Picked" and s.Done and s.Hits == 2, "E5 réussite au dernier test : série finie (« Picked »), 2 réussites gardées")
		check(Rule.Press(s, 4, t4, t4, seq({ 0.5 }), SE) == "Closed", "E6 appui après la fin : ignoré")
		-- Raté au dernier test : la série finit.
		local z = Rule.New(T0, seq({}), SE)
		for step = 1, 3 do
			local tt = timeAt(z, z.Center + 90)
			Rule.Press(z, step, tt, tt, seq({}), SE)
		end
		local tz = timeAt(z, z.Center + 90)
		check(z.Step == 4 and Rule.Press(z, 4, tz, tz, seq({}), SE) == "Miss" and z.Done and z.Hits == 0, "E7 4 ratés : le 4e finit la série (« Miss »), aucune réussite")
		-- Aucun appui : Skip pose le test suivant, sauf au dernier.
		local k = Rule.New(T0, seq({}), SE)
		local after = k.Deadline + 0.4
		check(Rule.Expired(k, after, SE) and Rule.Skip(k, after, seq({}), SE) == true and k.Step == 2 and not k.Done and near(k.StepStart, after, 1e-9),
			"E8 aucun appui au test 1 : test 2 posé (Skip)")
		for step = 2, 3 do
			local late2 = k.Deadline + 0.4
			Rule.Skip(k, late2, seq({}), SE)
		end
		check(k.Step == 4 and Rule.Skip(k, k.Deadline + 0.4, seq({}), SE) == false and k.Done, "E9 aucun appui au dernier test : série finie")
	else
		check(v == "Miss" and s.Done == true and s.Step == 1, `E1 raté au test 1 (éteint) : « Miss », série arrêtée, comme avant (lu {v})`)
		local k = Rule.New(T0, seq({}), SE)
		local late = k.Deadline + 0.05
		check(Rule.Press(k, 1, late, late, seq({}), SE) == "Late" and k.Done, "E2 trop tard (éteint) : « Late », série arrêtée")
		local j = Rule.New(T0, seq({}), SE)
		check(Rule.Skip(j, j.Deadline + 0.4, seq({}), SE) == false and j.Done, "E3 Skip sans KeepGoing : la série finit (comme Expired d'avant)")
	end
end
do
	local s = Rule.New(T0, seq({ 0.5, 0.5, 0.5, 0.5 }), S)
	local t = timeAt(s, s.Center + 90)
	local v = Rule.Press(s, 1, t, t, seq({ 0.5 }), S)
	check(v == "Miss" and s.Done == true and s.Step == 1, `E10 réglage de Config (Cantin 17/12) : raté au test 1, « Miss », série arrêtée (lu {v})`)
end

------------------------------------------------------------------------------------------------------------------------
-- H. (h) Plafond du serveur d'une ouverture (Shared/UnboxPlan.serverMaxSeconds). Avant (relevés sur 967e44a4, run.sh) :
-- H_SMALL (Common, Small), H_LARGE (Common, Large), H_SECRET (Secret, Large) ; avec la v22b (allumée dans le DEV) : au moins
-- 24,7 + 6 + 8 = 38,7 s, un plafond d'avant plus long restant tel quel (Secret, Large).
local small, large, secret = Plan.serverMaxSeconds("Common", "Small", nil), Plan.serverMaxSeconds("Common", "Large", nil), Plan.serverMaxSeconds("Secret", "Large", nil)
if ON then
	check(near(small, 38.7, 1e-6) and near(large, 38.7, 1e-6) and near(secret, H_SECRET, 1e-6), `H1 v22b allumée : plafond 38,7 s, ou celui d'avant s'il est plus long (lus {small}, {large}, {secret})`)
else
	check(near(small, H_SMALL, 1e-6) and near(large, H_LARGE, 1e-6) and near(secret, H_SECRET, 1e-6), `H1 éteint : plafonds d'avant (lus {small}, {large}, {secret})`)
end
-- Film le plus long de la démo v22b : « Grosse », 739 images à 30 par seconde (montage : fin = hud + 10, relevé à la main).
check(V.FilmSeconds >= 739 / 30, "H2 FilmSeconds couvre le film « Grosse » (24,63 s)")

------------------------------------------------------------------------------------------------------------------------
-- S. Serveur : vrai Reveal/OpenPick (faux Net, horloge du banc)
do
	local NOW = T0
	local sent: { { any } } = {}
	local pressHandler: any = nil
	LOADED["Net/Net"] = {
		Server = {
			LockpickRound = { Fire = function(_self: any, player: any, ...: any)
				table.insert(sent, { player, ... })
			end },
			LockpickPress = { Connect = function(_self: any, fn: any)
				pressHandler = fn
			end },
		},
	}
	LOADED["LiveFeaturesStub"] = { On = function(name: string): boolean
		return name == "LockpickOnOpen"
	end }
	node("Net", NetFolder, "Net/Net")
	node("LiveFeatures", Shared, "LiveFeaturesStub")
	node("OpenPick", Shared, "OpenPick")
	game = { GetService = function(_self: any, name: string): any
		if name == "ReplicatedStorage" then
			return { Shared = Shared }
		elseif name == "Workspace" then
			return { GetServerTimeNow = function(): number
				return NOW
			end }
		end
		error("service " .. name)
	end }
		Random = { new = function(): any
		return { NextNumber = function(): number
			return 0.5
		end }
	end }
	local OpenPick = load("OpenPick")
	OpenPick.Init()
	local player = { Name = "Alice" }
	local done: { any } = {}
	check(OpenPick.Start(player, { Done = function(hits: number, reason: string)
		table.insert(done, { hits, reason })
	end }) == true and #sent == 1 and sent[1][2] == "Step", "S1 série lancée : 1er test envoyé")
	local s = OpenPick.GetSession(player)
	NOW = timeAt(s, s.Center + 90)
	pressHandler(player, 1, NOW)
	local last = sent[#sent]
	if ON and OPEN.V22Fixes.KeepGoing == true then
		check(last[2] == "Retry" and last[3] == 2 and last[10] == "Missed!" and #done == 0, `S2 raté au test 1 : « Retry », test 2, « Missed! », série continuée (lu {last[2]}, {last[10]})`)
		-- Aucun appui au test 2 : OpenPick.Step pose le test 3 (« Too slow! »).
		NOW = OpenPick.GetSession(player).Deadline + 0.5
		OpenPick.Step()
		last = sent[#sent]
		check(last[2] == "Retry" and last[3] == 3 and last[10] == "Too slow!" and #done == 0, `S3 aucun appui au test 2 : « Retry » test 3, « Too slow! » (lu {last[2]}, {last[3]})`)
		local s3 = OpenPick.GetSession(player)
		NOW = timeAt(s3, s3.Center)
		pressHandler(player, 3, NOW)
		last = sent[#sent]
		check(last[2] == "Step" and last[3] == 4 and OpenPick.Hits(player) == 1, "S4 réussite au test 3 : « Step » test 4, une réussite")
		local s4 = OpenPick.GetSession(player)
		NOW = timeAt(s4, s4.Center + 90)
		pressHandler(player, 4, NOW)
		last = sent[#sent]
		check(last[2] == "Fail" and #done == 1 and done[1][1] == 1 and done[1][2] == "Miss", `S5 raté au dernier test : « Fail », série finie avec 1 réussite (lu {done[1] and done[1][2]})`)
		check(string.find(last[10], "Missed!", 1, true) == 1 and string.find(last[10], "kept", 1, true) ~= nil, `S6 texte de fin : « {last[10]} » (le gain gardé)`)
	else
		check(last[2] == "Fail" and #done == 1 and done[1][1] == 0 and done[1][2] == "Miss", `S2 raté au test 1 (éteint, ou KeepGoing coupé : Cantin 17/12) : « Fail », série finie (lu {last[2]})`)
		check(OpenPick.GetSession(player) == nil, "S3 plus de série pour lui")
	end
end

print(`banc v22fixes {MODE} : {checks} vérification(s), {fails} échec(s)`)
