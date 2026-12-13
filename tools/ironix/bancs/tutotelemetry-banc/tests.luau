-- Banc tutotelemetry : MODULE (source du module) et EVENTS_SRC (Config/Telemetry) sont posés par run.sh avant ce fichier.
local checks, fails = 0, 0
local function check(label, cond)
	checks += 1
	if not cond then
		fails += 1
		print("ÉCHEC " .. label)
	elseif VERBOSE then
		print("ok " .. label)
	end
end

local function load(src, name, env)
	local fn, err = loadstring("local script, game, require, task, warn, os = ... " .. src, name)
	if not fn then
		error(name .. " : " .. tostring(err))
	end
	return fn
end
local Module = load(MODULE, "TutorialTelemetry")(nil, nil, function() error("require inattendu") end, nil, function() end, os)

-- Les deux noms d'événements sont au contrat de Config/Telemetry (le fichier se lit comme du texte : pas de faux Roblox).
check("Events.TutoAction déclaré", string.find(EVENTS_SRC, 'TutoAction = "TutoAction"', 1, true) ~= nil)
check("Events.TutoDelay déclaré", string.find(EVENTS_SRC, 'TutoDelay = "TutoDelay"', 1, true) ~= nil)

local W -- monde du scénario
local function newWorld(on)
	W = { on = on, now = 100, sent = {}, step = {}, failLog = false }
	local deps = {
		On = function() return W.on end,
		LogEvent = function(player, key, fields, value)
			if W.failLog then error("LogEvent en erreur") end
			table.insert(W.sent, { player = player, key = key, a = fields[1], b = fields[2], c = fields[3], value = value })
			return true
		end,
		Attr = function(player, name) return W.step[player] end,
		Clock = function() return W.now end,
	}
	Module._SetDeps(deps)
end
local function player(name, step)
	local p = { Name = name }
	W.step[p] = step
	return p
end
local function adv(s) W.now += s end
local function last() return W.sent[#W.sent] end

-- 1. Action simple : champs et valeur
newWorld(true)
local p = player("P1", 3)
Module.Action(p, "Placed", "Bar")
check("1 : un envoi pour Placed", #W.sent == 2) -- TutoAction + TutoDelay PlacedFromStart
check("1 : TutoAction", W.sent[1].key == "TutoAction" and W.sent[1].value == 1)
check("1 : champ Action", W.sent[1].a == "Action - Placed")
check("1 : champ Variant", W.sent[1].b == "Variant - Bar")
check("1 : champ Route Own", W.sent[1].c == "Route - Own")
check("1 : joueur transmis", W.sent[1].player == p)
check("1 : délai depuis la prise de contrôle (0 s, tranche 0-1s)", W.sent[2].key == "TutoDelay" and W.sent[2].a == "Action - PlacedFromStart" and W.sent[2].b == "Bucket - 0-1s" and W.sent[2].value == 0)

-- 2. Sans variante : None ; action inconnue acceptée ; caractères retirés ; trop long coupé
newWorld(true)
p = player("P2", 1)
Module.Action(p, "Autre", nil)
check("2 : Variant None", W.sent[1].b == "Variant - None")
Module.Action(p, "Mon Action, \"x\"")
check("2 : caractères interdits retirés", W.sent[2].a == "Action - MonActionx")
Module.Action(p, string.rep("a", 40))
check("2 : action coupée à 32", W.sent[3].a == "Action - " .. string.rep("a", 32))
Module.Action(p, "Z", string.rep("v", 40))
check("2 : variante coupée à 24", W.sent[4].b == "Variant - " .. string.rep("v", 24))
local n = #W.sent
Module.Action(p, "")
Module.Action(p, ",,,")
Module.Action(p, nil :: any)
Module.Action(nil :: any, "Placed")
Module.Delay(p, "X", -1)
Module.Delay(p, "X", 0 / 0)
Module.Delay(p, "X", 5000)
Module.Delay(p, "X", "3" :: any)
Module.Delay(p, nil :: any, 3)
check("2 : entrées invalides ignorées sans erreur", #W.sent == n)

-- 3. Joueur hors tuto : rien ; fin récente : accepté 15 min ; au-delà : rien
newWorld(true)
p = player("P3", 0)
Module.Action(p, "Bought")
check("3 : hors tuto (TutorialStep 0, jamais vu) : rien", #W.sent == 0)
W.step[p] = 5
Module.Action(p, "Displayed")
check("3 : en tuto : envoyé", W.sent[1] ~= nil and W.sent[1].c == "Route - Own")
adv(10)
W.step[p] = 0
Module.Action(p, "Bought")
local bought
for _, e in W.sent do if e.key == "TutoAction" and e.a == "Action - Bought" then bought = e end end
check("3 : Bought après la fin : Route - Post", bought ~= nil and bought.c == "Route - Post")
adv(901)
n = #W.sent
Module.Action(p, "Collected")
check("3 : après 15 min : rien", #W.sent == n)

-- 4. Variante de vitre jamais envoyée ; SecondHit Fast
newWorld(true)
p = player("P4", 2)
Module.Action(p, "HitTried", "Glass_42")
check("4 : HitTried sans variante envoyée", W.sent[1].b == "Variant - None")
adv(1)
Module.Action(p, "HitAccepted", "Glass_42")
local hit1 = W.sent[2]
check("4 : HitAccepted sans Id de vitre", hit1.a == "Action - HitAccepted" and hit1.b == "Variant - None")
check("4 : HitAccepted FromStart 1 s tranche 1-3s", W.sent[3].a == "Action - HitAcceptedFromStart" and W.sent[3].b == "Bucket - 1-3s" and W.sent[3].value == 1)
adv(2.5)
Module.Action(p, "HitAccepted", "Glass_42")
local second = {}
for _, e in W.sent do if e.a == "Action - SecondHit" then table.insert(second, e) end end
check("4 : SecondHit une fois", #second == 2) -- TutoAction + TutoDelay
check("4 : SecondHit Fast (même vitre, 2,5 s)", second[1].key == "TutoAction" and second[1].b == "Variant - Fast")
check("4 : SecondHit délai 2,5 s tranche 1-3s", second[2].key == "TutoDelay" and second[2].value == 2.5 and second[2].b == "Bucket - 1-3s")
adv(1)
Module.Action(p, "HitAccepted", "Glass_42")
local count = 0
for _, e in W.sent do if e.a == "Action - SecondHit" then count += 1 end end
check("4 : pas de 3e SecondHit", count == 2)
for _, e in W.sent do check("4 : aucun Id de vitre envoyé", not (string.find(e.a or "", "Glass") or string.find(e.b or "", "Glass") or string.find(e.c or "", "Glass"))) end

-- 5. SecondHit Slow, OtherGlass, Unknown
newWorld(true)
p = player("P5", 2)
Module.Action(p, "HitAccepted", "G1")
adv(3.5)
Module.Action(p, "HitAccepted", "G1")
check("5 : Slow (même vitre, 3,5 s)", W.sent[3].b == "Variant - Slow")
newWorld(true)
p = player("P5b", 2)
Module.Action(p, "HitAccepted", "G1")
adv(1)
Module.Action(p, "HitAccepted", "G2")
check("5 : OtherGlass", W.sent[3].b == "Variant - OtherGlass")
newWorld(true)
p = player("P5c", 2)
Module.Action(p, "HitAccepted")
adv(1)
Module.Action(p, "HitAccepted")
check("5 : Unknown sans vitre", W.sent[3].b == "Variant - Unknown")
newWorld(true)
p = player("P5d", 2)
Module.Action(p, "HitAccepted", "G1")
adv(3)
Module.Action(p, "HitAccepted", "G1")
check("5 : exactement 3 s = Fast", W.sent[3].b == "Variant - Fast")

-- 6. SecondSteal : In5min / Late, une seule fois, via ControlTaken
newWorld(true)
p = player("P6", 4)
Module.Action(p, "ControlTaken")
adv(299)
Module.Action(p, "SecondSteal")
local steal = {}
for _, e in W.sent do if e.a == "Action - SecondSteal" then table.insert(steal, e) end end
check("6 : SecondSteal In5min (299 s)", steal[1].key == "TutoAction" and steal[1].b == "Variant - In5min")
check("6 : délai 299 s tranche 120-300s", steal[2].key == "TutoDelay" and steal[2].value == 299 and steal[2].b == "Bucket - 120-300s")
n = #W.sent
Module.Action(p, "SecondSteal")
check("6 : une seule fois", #W.sent == n)
newWorld(true)
p = player("P6b", 4)
Module.Action(p, "ControlTaken")
adv(301)
Module.Action(p, "SecondSteal")
local lateAction
for _, e in W.sent do if e.a == "Action - SecondSteal" and e.key == "TutoAction" then lateAction = e end end
check("6 : Late (301 s)", lateAction.b == "Variant - Late")
check("6 : délai 301 s tranche 300s+", last().b == "Bucket - 300s+" and last().value == 301)

-- 7. Route Assisted, Skipped
newWorld(true)
p = player("P7", 2)
Module.Action(p, "AssistedEntry")
check("7 : AssistedEntry porte déjà Route Assisted", W.sent[1].c == "Route - Assisted")
Module.Action(p, "Skip")
check("7 : Skip après Assisted reste Assisted", last().a == "Action - Skip" and last().c == "Route - Assisted")
newWorld(true)
p = player("P7b", 2)
Module.Action(p, "Skip")
Module.Action(p, "Resume")
check("7 : Skip : Route Skipped", W.sent[1].c == "Route - Skipped")
check("7 : Resume suivi à part (Action - Resume)", last().a == "Action - Resume")

-- 8. Tranches de Delay explicite
newWorld(true)
p = player("P8", 2)
local cases = { { 0.4, "0-1s" }, { 1, "1-3s" }, { 2.9, "1-3s" }, { 3, "3-10s" }, { 9.99, "3-10s" }, { 10, "10-30s" }, { 30, "30-60s" }, { 60, "60-120s" }, { 120, "120-300s" }, { 300, "300s+" }, { 3600, "300s+" } }
for i, c in cases do
	adv(1)
	Module.Delay(p, "Test" .. i, c[1])
	check("8 : tranche de " .. c[1] .. " s", last().key == "TutoDelay" and last().b == "Bucket - " .. c[2] and last().a == "Action - Test" .. i)
end
adv(1)
Module.Delay(p, "Arr", 2.345)
check("8 : valeur arrondie au dixième", last().value == 2.3)

-- 9. Délais depuis la prise de contrôle : une fois par jalon
newWorld(true)
p = player("P9", 2)
Module.Action(p, "ControlTaken")
adv(12)
Module.Action(p, "OwnBreak")
adv(20)
Module.Action(p, "SafeReached")
adv(5)
Module.Action(p, "SafeReached")
local froms = {}
for _, e in W.sent do if e.key == "TutoDelay" then froms[e.a] = e end end
check("9 : OwnBreakFromStart 12 s tranche 10-30s", froms["Action - OwnBreakFromStart"].value == 12 and froms["Action - OwnBreakFromStart"].b == "Bucket - 10-30s")
check("9 : SafeReachedFromStart 32 s tranche 30-60s", froms["Action - SafeReachedFromStart"].value == 32 and froms["Action - SafeReachedFromStart"].b == "Bucket - 30-60s")
local safeDelays = 0
for _, e in W.sent do if e.a == "Action - SafeReachedFromStart" then safeDelays += 1 end end
check("9 : un seul délai par jalon", safeDelays == 1)
check("9 : ControlTaken seul, pas de délai", froms["Action - ControlTakenFromStart"] == nil)

-- 10. Limites
newWorld(true)
p = player("P10", 2)
for i = 1, 20 do adv(1) Module.Action(p, "Spam") end
local spam = 0
for _, e in W.sent do if e.a == "Action - Spam" then spam += 1 end end
check("10 : 6 envois par action au plus", spam == 6)
newWorld(true)
p = player("P10b", 2)
Module.Action(p, "Rapide")
Module.Action(p, "Rapide")
check("10 : pas deux fois la même action à moins de 0,25 s", #W.sent == 1)
adv(0.3)
Module.Action(p, "Rapide")
check("10 : puis permis", #W.sent == 2)
newWorld(true)
p = player("P10c", 2)
for i = 1, 100 do adv(1) Module.Action(p, "A" .. i) end
check("10 : 60 envois par joueur au plus", #W.sent == 60)
newWorld(true)
for i = 1, 20 do
	local q = player("Q" .. i, 2)
	for j = 1, 5 do Module.Action(q, "B" .. j) end -- 100 appels en 0 s
end
check("10 : 50 envois par minute pour le serveur", #W.sent == 50)
adv(61)
local q2 = player("Qlate", 2)
Module.Action(q2, "Apres")
check("10 : la fenêtre se vide après 60 s", #W.sent == 51)

-- 11. LogEvent en erreur : aucune erreur chez l'appelant
newWorld(true)
p = player("P11", 2)
W.failLog = true
local ok1 = pcall(Module.Action, p, "Placed")
local ok2 = pcall(Module.Delay, p, "X", 3)
check("11 : aucune erreur levée (Action, Delay)", ok1 and ok2)

-- 12. Coupé : rien ; rallumé à chaud
newWorld(false)
p = player("P12", 2)
Module.Action(p, "Placed")
Module.Action(p, "SecondSteal")
Module.Delay(p, "X", 3)
check("12 : coupé : rien envoyé", #W.sent == 0)
W.on = true
Module.Action(p, "Placed")
check("12 : rallumé sans republier : envoyé", #W.sent == 2)
W.on = false
n = #W.sent
adv(1)
Module.Action(p, "Collected")
check("12 : recoupé : plus rien", #W.sent == n)

-- 12b. Vrais interrupteurs (dépendances par défaut sur un faux Roblox) : PROD / DEV
local function realModule(features, isDev)
	local logged = {}
	local mods = {
		F = features,
		P = { IsDev = isDev },
		T = { LogEvent = function(pl, key, fields, value) table.insert(logged, key) return true end },
	}
	local fakeGame = { GetService = function() return { Shared = { Config = { Features = "F", ProductIds = "P" } } } end }
	local fakeScript = { Parent = { TelemetryService = "T" } }
	local m = load(MODULE, "TutorialTelemetryReal")(fakeScript, fakeGame, function(k) return mods[k] end, nil, function() end, os)
	local pl = { GetAttribute = function() return 2 end }
	m.Action(pl, "Placed")
	return #logged
end
check("12b : PROD, tout coupé : rien", realModule({ TutorialTelemetry = false, TutorialTelemetryDev = true }, false) == 0)
check("12b : DEV, TutorialTelemetryDev : envoyé (Placed + délai)", realModule({ TutorialTelemetry = false, TutorialTelemetryDev = true }, true) == 2)
check("12b : DEV, Dev coupé : rien", realModule({ TutorialTelemetry = false, TutorialTelemetryDev = false }, true) == 0)
check("12b : PROD, TutorialTelemetry allumé : envoyé", realModule({ TutorialTelemetry = true, TutorialTelemetryDev = false }, false) == 2)

-- 13. Sans dépendances utilisables (pas de Roblox) : ni erreur ni envoi
Module._SetDeps(nil)
local ok = pcall(Module.Action, { Name = "X" }, "Placed")
check("13 : sans services : aucune erreur", ok)

print(string.format("scénario tutotelemetry : %d vérification(s), %d échec(s)", checks, fails))
