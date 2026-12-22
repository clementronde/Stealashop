-- Partie « tuto » de debut2212 (L-977 point 1) : vrai TutorialService, mise en place du banc tutogift. PASSE : "on" ou "off"
-- (TutorialGiftEarly). Attentes en littéraux.
local ON = PASSE == "on"
local GIFT = if ON then "Z3_Hoverboard" else "Z3_ProjecteurGalaxie"
local LOCK = if ON then 180 else 900
local POSE = true -- le faux UnboxService accepte la pose (joueur dans sa boutique)
local POSES = {}
FakeUnbox.PlaceLocked = function(player, uid)
	table.insert(POSES, uid)
	local entry = PROFILES[player].Items[uid]
	if not POSE or entry == nil or entry.Spot ~= nil then
		return false
	end
	entry.Spot = { X = 9, Y = 0, Z = 0 }
	return true
end
local function gifts(data)
	local n, last = 0, nil
	for _, entry in data.Items do
		if entry.Id == GIFT then n += 1 last = entry end
	end
	return n, last
end
local function sent(player, hint)
	local n = 0
	for _, args in stepsTo(player) do
		if args[2] == hint then n += 1 end
	end
	return n
end
local plotN = 60
-- Joueur à l'étape 5, l'objet du tuto exposé : prêt à encaisser.
local function ready(name, userId, prepare, atStep)
	plotN += 1
	local plot, P = makePlot(plotN, -150, plotN * 120)
	local player = makePlayer(name, userId, P.spawn)
	local data = newProfile()
	data.Tutorial.Step = atStep or 5
	data.Lifetime.Heists = 1
	data.Items.x = { Id = Tutorial.GuaranteedItemId, Source = "NPC", At = 0, Zone = 1 }
	data.Display["1"] = "x"
	if prepare then prepare(data) end
	PROFILES[player] = data
	SHIELD[player] = true
	assignPlot(player, plot)
	step(0.6)
	return player, data, plot, P
end

print(`== A. premier encaissement ({PASSE})`)
do
	local p, data = ready("Ana", 1001)
	check(p:GetAttribute("TutorialStep") == 5 and gifts(data) == 0, "A1 étape 5 : pas encore de cadeau")
	cashOut(p, 40, "Pad")
	step(0.6)
	local n, item = gifts(data)
	check(p:GetAttribute("TutorialStep") == 6, "A2 encaissé : étape 6 (tapis)")
	if ON then
		check(n == 1 and data.Tutorial.Gifts.EndGift == true and data.Tutorial.Gifts.EndGiftPending == nil, "A3 cadeau donné tout de suite, noté une fois")
		check(item and item.AntiTheft == true and math.abs(item.UnlockAt - Workspace:GetServerTimeNow() - 180) <= 1.5, "A4 sous antivol pour 180 s")
		check(item and item.Zone == 2, "A5 zone de l'objet : 2")
		check(item and item.Spot ~= nil and #POSES == 1, "A6 posé tout seul au sol, en un essai")
		check(sent(p, "TutorialGift") >= 1 and p:GetAttribute("TutorialHint") == "TutorialGift", "A7 message du cadeau")
		check(data.Tutorial.Done ~= true, "A8 le tuto continue")
		step(4.6)
		check(p:GetAttribute("TutorialHint") ~= "TutorialGift" and p:GetAttribute("TutorialStep") == 6, "A9 après 4 s : la consigne du tapis revient")
	else
		check(n == 0 and #POSES == 0 and sent(p, "TutorialGift") == 0, "A3 coupé : aucun cadeau, aucune pose, aucun message")
		step(4.6)
	end
	-- la suite : l'arme déjà achetée, la fin par le jeu, le second vol pas fait à temps
	table.insert(data.Tools.Owned, "Plunger")
	data.Tutorial.Step = 7
	leave(p)
	local plot, P = makePlot(plotN + 100, -150, plotN * 120 + 30000)
	p = makePlayer("Ana", 1001, P.spawn)
	PROFILES[p] = data
	SHIELD[p] = true
	assignPlot(p, plot)
	step(0.6)
	check(data.Tutorial.Done == true and p:GetAttribute("TutorialStep") == 10, "A10 reprise, arme achetée : fin par le jeu, second vol guidé")
	check((data.Tutorial.Gifts.EndGiftPending == true) == not ON, "A11 cadeau encore attendu seulement s'il n'est pas donné")
	step(306)
	n = gifts(data)
	check(n == 1, `A12 un seul cadeau à la fin (vu {n})`)
	step(6)
	check(p:GetAttribute("TutorialStep") == 0, "A13 tuto fini")
	check(sent(p, "TutorialComplete") >= 1 and (sent(p, "TutorialGift") >= 1) == not ON, "A14 TUTORIAL COMPLETE!, sans répéter le message du cadeau")
end

if ON then
	print("== B. inventaire plein, puis de la place")
	do
		local plein = true
		FakeDisplay.HasInventoryRoom = function() return not plein end
		local p, data = ready("Ben", 1002)
		cashOut(p, 40, "Pad")
		step(5)
		check(gifts(data) == 0 and p:GetAttribute("TutorialStep") == 6 and sent(p, "TutorialGift") == 0, "B1 plein : pas de cadeau, pas de message, le tuto avance")
		plein = false
		step(3)
		check(gifts(data) == 1 and sent(p, "TutorialGift") >= 1, "B2 de la place : cadeau donné et annoncé")
		FakeDisplay.HasInventoryRoom = nil
	end

	print("== C. hors de sa boutique au moment du don, puis déconnexion")
	do
		POSE = false
		POSES = {}
		local p, data = ready("Cleo", 1003)
		cashOut(p, 40, "Pad")
		step(7)
		local _, item = gifts(data)
		check(item and item.Spot == nil and #POSES >= 3, "C1 pas dans sa boutique : dans l'inventaire, essais répétés")
		POSE = true
		step(3)
		check(item and item.Spot ~= nil, "C2 rentré : posé")
		leave(p)
		local plot, P = makePlot(plotN + 200, -150, 60000)
		p = makePlayer("Cleo", 1003, P.spawn)
		PROFILES[p] = data
		assignPlot(p, plot)
		step(3)
		check(gifts(data) == 1 and sent(p, "TutorialGift") == 0, "C3 reprise du tuto : ni second cadeau ni second message")
	end

	print("== D. le cadeau verrouillé n'arrête pas le tuto (objet du tuto volé ou perdu)")
	do
		local p, data = ready("Dan", 1004)
		cashOut(p, 40, "Pad")
		step(5)
		data.Tutorial.Step = 7
		data.Items.x = nil
		data.Display = {}
		data.Cash = 0
		leave(p)
		local plot, P = makePlot(plotN + 300, -150, 90000)
		p = makePlayer("Dan", 1004, P.spawn)
		PROFILES[p] = data
		assignPlot(p, plot)
		step(1)
		check(p:GetAttribute("TutorialStep") == 7 and p:GetAttribute("TutorialHint") == "StealAgain", `D1 plus rien à exposer : revoler, sans attendre le cadeau ({tostring(p:GetAttribute("TutorialHint"))})`)
		data.Items.zzz = { Id = "Z1_HotDog", Source = "NPC", At = 0, Zone = 1, AntiTheft = true, UnlockAt = Workspace:GetServerTimeNow() - 1, Spot = { X = 1, Y = 0, Z = 0 } }
		step(1)
		check(p:GetAttribute("TutorialHint") == "TakeUnlocked", `D3 un autre objet au sol, prêt : le prendre, pas attendre le cadeau ({tostring(p:GetAttribute("TutorialHint"))})`)
		data.Items.zzz = nil
		step(1)
		check(p:GetAttribute("TutorialHint") == "StealAgain", "D4 parti : revoler")
		step(182)
		check(p:GetAttribute("TutorialHint") == "TakeUnlocked", `D2 cadeau déverrouillé : le prendre et l'exposer ({tostring(p:GetAttribute("TutorialHint"))})`)
	end

	print("== E. anciens profils")
	do
		local p, data = ready("Eve", 1005, function(d)
			d.Tutorial.Done = true
			d.Tutorial.Gifts = { EndGift = true }
			d.Items.g = { Id = "Z3_ProjecteurGalaxie", Source = "NPC", At = 0, Zone = 3, AntiTheft = true, UnlockAt = Workspace:GetServerTimeNow() + 600 }
		end, 10)
		step(5)
		check(gifts(data) == 0 and data.Items.g ~= nil and data.Items.g.AntiTheft == true, "E1 ancien Galaxy Projector verrouillé : gardé, pas de second don")
		local reste = FakeUnbox.GetAntiTheftDelay(p, "Z3_ProjecteurGalaxie")
		check(reste >= 590 and reste <= 600, `E1b posé à la main, il garde son heure promise (environ 595 s, vu {reste})`)
		local q, dq = ready("Fay", 1006, function(d)
			d.Tutorial.Done = true
			d.Tutorial.Gifts = { EndGiftPending = true }
		end, 10)
		step(3)
		check(gifts(dq) == 1 and dq.Tutorial.Gifts.EndGiftPending == nil, "E2 parti pendant le second vol avant la mise à jour : le cadeau à la reprise")
		local _, cadeau = gifts(dq)
		check(cadeau and cadeau.Spot == nil and cadeau.AntiTheft == true, "E2b tuto fini, boutique sans protection : jamais posé tout seul (il serait volable)")
		local r, dr = ready("Gus", 1007, function(d) d.Tutorial.Done = true end, 10)
		step(3)
		check(gifts(dr) == 0, "E3 tuto déjà fini sans cadeau attendu : rien, comme avant")
		local s, ds = ready("Hal", 1008, function(d) d.Tutorial.Step = 6 end, 6)
		step(3)
		check(gifts(ds) == 1, "E4 en plein tuto après le premier encaissement (profil d'avant) : cadeau donné à la reprise")
	end

	print("== F. nuit")
	do
		local p, data, _, P = ready("Ivy", 1009)
		setPhase("Night")
		cashOut(p, 40, "Pad")
		step(0.6)
		check(gifts(data) == 1 and sent(p, "TutorialGift") >= 1, "F1 encaissé la nuit : cadeau et message quand même")
		setPhase("Day")
	end
end
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
check(not logHas("contrôle :", "WARN", "server"), "aucune erreur dans le contrôle régulier")
summary()
