-- Banc preuves1-tuto, simulation (lot PREUVES-1, 17/12) : vrai TutorialService (et vrai TutorialController) sur la mise en place
-- du banc tutov7 (a28 jusqu'à « == A. », faux BotService d'a121, bot-extra d'a124, pre.luau du banc tutov5), sur la copie de src
-- de la passe (preuves1-commun/passe.sh, vue PROD). P1_PASS (posé par run.sh) : "coupee" (main en PROD : tuto v3) ou
-- "candidate" (chaîne du tuto v7). Attentes en littéraux (géométrie du banc a28 : vitrine de la Supérette au centre
-- (65 ; 6,15 ; 30,75) ; magasin de jouets de la zone 2 à x = 140 ; zone safe avant x = 25).
--   A. T-857 (1) : après la casse, jamais SneakIn ; T-776 (2) : TutorialStep passe de 6 à 7 à la fin du tapis ;
--   B. T-813 (1) : B arrive après le chrono de 10 s d'une casse de A : pas de « Sneak into the store! » ;
--   C. T-501 : vieux profils au tuto pas fini (objet exposé aux étapes 1 à 4 ; vol ou renaissance à l'étape 5 ou plus).

local CAND = P1_PASS == "candidate"
local SUPERETTE = "STORE_Z1_Superette"

local function hintsSent(player)
	local seen = {}
	for _, args in stepsTo(player) do
		if args[2] ~= nil then
			seen[args[2]] = true
		end
	end
	return seen
end
local function stow(player, uid, itemId)
	for _, listener in table.clone(ITEM_STOWED) do
		taskLib.spawn(listener, player, uid, itemId)
	end
end
local SHELF_N = 0
local function makeShelfBox(storeName, position)
	SHELF_N += 1
	local store = STORES[storeName]
	local holder = store:FindFirstChild("ShelfBoxes") or folder(store, "ShelfBoxes")
	local model = new("Model", { Name = string.format("ShelfBox_%02d", SHELF_N) })
	part("Body", position + Vector3.new(0, 1, 0), Vector3.new(2, 2, 2), model)
	model.WorldPivot = CFrame.new(position)
	model:SetAttribute("SlotId", `{storeName}/{string.format("%02d", SHELF_N)}`)
	model:SetAttribute("Landed", true)
	addTag(model, "ShelfBox")
	model.Parent = holder
	return model
end
local function freshStore(storeName)
	closeStore(storeName)
	rebuildWindow(storeName)
	STORES[storeName]:SetAttribute("HeistEndsAt", nil)
end

print(`== P1TUTO-A. T-857 (1) et T-776 (2) : un tuto complet jusqu'à l'étape 7 (passe {P1_PASS})`)
do
	local plot, P = makePlot(61, -150, -60)
	local NOVA = makePlayer("NovaP1", 961, P.spawn)
	local data = newProfile()
	PROFILES[NOVA] = data
	SHIELD[NOVA] = true
	assignPlot(NOVA, plot)
	local seq = {}
	NOVA:GetAttributeChangedSignal("TutorialStep"):Connect(function()
		table.insert(seq, NOVA:GetAttribute("TutorialStep"))
	end)
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 1, "profil neuf : étape 1")
	moveTo(NOVA, Vector3.new(65, 3, 26))
	holdTool(NOVA, true)
	fireAsClient(NOVA, "HitWindow", SUPERETTE)
	step(0.6)
	breakWindow(SUPERETTE, NOVA)
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 3, "T-857 (1) vitrine cassée par lui : étape 3")
	local box = makeShelfBox(SUPERETTE, Vector3.new(62, 3, 45))
	step(0.6)
	if CAND then
		check(stateOk(NOVA, 3, nil, Vector3.new(62, 3, 45)), "T-857 (1) candidate, encore dehors : aucun indice, flèche droit vers le colis (GO TO THE BOX) " .. describe(NOVA))
		check(not hintsSent(NOVA).SneakIn, "T-857 (1) candidate : SneakIn (GO INSIDE) jamais envoyé après la casse")
	else
		check(hintsSent(NOVA).SneakIn == true, "T-857 (1) coupée (tuto v3 de PROD) : SneakIn envoyé après la casse, comme avant " .. describe(NOVA))
	end
	moveTo(NOVA, Vector3.new(63, 3, 40))
	NOVA:SetAttribute("StealthStore", SUPERETTE)
	step(0.6)
	box:Destroy()
	grab(NOVA, SUPERETTE, nil, Tutorial.GuaranteedItemId)
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 4, "objet sur la tête : étape 4")
	if CAND then
		moveTo(NOVA, Vector3.new(0, 3, 0))
		carryEnd(NOVA, "Consumed", "Stowed")
		local uid = "novap1-item"
		data.Items[uid] = { Id = Tutorial.GuaranteedItemId, Source = "NPC", At = os.time(), Zone = 1, AntiTheft = true }
		data.Lifetime.Heists += 1
		stow(NOVA, uid, Tutorial.GuaranteedItemId)
		step(0.6)
		local entry = data.Items[uid]
		entry.Spot = { X = 1, Y = 0, Z = 0 }
		entry.UnlockAt = Workspace:GetServerTimeNow() - 1
		for _, listener in table.clone(ITEM_PLACED) do
			taskLib.spawn(listener, NOVA, uid, entry.Id)
		end
		step(0.6)
		entry.AntiTheft = nil
		entry.Spot = nil
		entry.UnlockAt = nil
		data.Display["1"] = uid
		step(0.6)
		cashOut(NOVA, 7, "Pad")
		step(0.6)
		check(TutorialService.GetStep(NOVA) == 6, "encaissé : étape 6 (le tapis)")
		NOVA:SetAttribute("TrainingMachine", "Treadmill")
		step(5.6)
		NOVA:SetAttribute("TrainingMachine", nil)
		step(0.6)
		check(TutorialService.GetStep(NOVA) == 7, "T-776 (2) candidate : 5 s de tapis (TutorialTrain5) puis étape 7")
		local six, direct = nil, false
		for i, v in seq do
			if v == 6 then
				six = i
			end
		end
		direct = six ~= nil and seq[six + 1] == 7
		check(direct, `T-776 (2) candidate : l'attribut TutorialStep passe de 6 directement à 7 (ce que lit GainController._onTutorialStep) ({table.concat(seq, " ")})`)
		check(not hintsSent(NOVA).SneakIn, "T-857 (1) candidate : toujours aucun SneakIn sur tout le parcours")
	end
	carryEnd(NOVA, "Consumed", "Stowed")
	NOVA:SetAttribute("StealthStore", nil)
	moveTo(NOVA, P.spawn)
	freshStore(SUPERETTE)
	step(0.6)
end

print(`== P1TUTO-B. T-813 (1) : B arrive après le chrono d'une casse de A (passe {P1_PASS})`)
do
	-- A : un joueur ordinaire (tuto fini) casse la Supérette ; chrono du magasin (HeistEndsAt) à 10 s.
	local plotA, PA = makePlot(62, -150, 60)
	local ADA = makePlayer("AdaP1", 962, PA.spawn)
	local dataA = newProfile()
	dataA.Tutorial = { Step = 0, Done = true }
	PROFILES[ADA] = dataA
	SHIELD[ADA] = false
	assignPlot(ADA, plotA)
	step(0.6)
	moveTo(ADA, Vector3.new(65, 3, 26))
	breakWindow(SUPERETTE, ADA)
	STORES[SUPERETTE]:SetAttribute("HeistEndsAt", Workspace:GetServerTimeNow() + 10)
	step(0.6)
	moveTo(ADA, Vector3.new(63, 3, 40))
	ADA:SetAttribute("StealthStore", SUPERETTE)
	-- 11 s plus tard : chrono fini, magasin encore ouvert (A dedans) ; B, compte neuf, arrive devant la vitrine cassée.
	step(11)
	local plotB, PB = makePlot(63, -150, 180)
	local BOB = makePlayer("BobP1", 963, PB.spawn)
	PROFILES[BOB] = newProfile()
	SHIELD[BOB] = true
	assignPlot(BOB, plotB)
	step(0.6)
	check(TutorialService.GetStep(BOB) == 1, "T-813 (1) B, compte neuf : étape 1")
	moveTo(BOB, Vector3.new(65, 3, 26))
	step(1.2)
	if CAND then
		check(TutorialService.GetStep(BOB) == 1 and not hintsSent(BOB).SneakIn, `T-813 (1) candidate : magasin ouvert par A, chrono fini, B pas dedans : B reste à l'étape 1, aucun « Sneak into the store! » (étape {TutorialService.GetStep(BOB)}) ` .. describe(BOB))
	else
		check(TutorialService.GetStep(BOB) == 3 and hintsSent(BOB).SneakIn == true, `T-813 (1) coupée (PROD d'aujourd'hui, TutorialStoreClosedSkip éteint) : B passe à l'étape 3 avec « Sneak into the store! », le défaut d'avant (étape {TutorialService.GetStep(BOB)}) ` .. describe(BOB))
	end
	-- Témoin : C arrive pendant le chrono (moins de 10 s) : le magasin reste sa cible (étape 3), allumé comme coupé.
	freshStore(SUPERETTE)
	ADA:SetAttribute("StealthStore", nil)
	moveTo(ADA, PA.spawn)
	local plotC, PC = makePlot(64, -150, 300)
	local CARL = makePlayer("CarlP1", 964, PC.spawn)
	PROFILES[CARL] = newProfile()
	SHIELD[CARL] = true
	assignPlot(CARL, plotC)
	step(0.6)
	moveTo(ADA, Vector3.new(65, 3, 26))
	breakWindow(SUPERETTE, ADA)
	STORES[SUPERETTE]:SetAttribute("HeistEndsAt", Workspace:GetServerTimeNow() + 10)
	step(0.6)
	moveTo(CARL, Vector3.new(65, 3, 26))
	step(1.2)
	check(TutorialService.GetStep(CARL) == 3, `T-813 (1) témoin : C arrive pendant le chrono : étape 3, le magasin ouvert reste sa cible (étape {TutorialService.GetStep(CARL)}) ` .. describe(CARL))
	if CAND then
		check(not hintsSent(CARL).SneakIn, "T-813 (1) témoin, candidate : pas de SneakIn non plus (tuto v5 : droit au colis)")
	end
	freshStore(SUPERETTE)
	moveTo(ADA, PA.spawn)
	moveTo(BOB, PB.spawn)
	moveTo(CARL, PC.spawn)
	step(0.6)
end

print(`== P1TUTO-C. T-501 : vieux profils au tuto pas fini (passe {P1_PASS})`)
do
	local NEXT_PLOT = 70
	local function resumeWith(name, userId, stepIndex, fill)
		NEXT_PLOT += 1
		local plot, P = makePlot(NEXT_PLOT, -300 - 10 * NEXT_PLOT, -150)
		local player = makePlayer(name, userId, P.spawn)
		local data = newProfile()
		data.Tutorial.Step = stepIndex
		if fill then
			fill(data)
		end
		PROFILES[player] = data
		SHIELD[player] = true
		assignPlot(player, plot)
		step(0.1)
		return player, data, P
	end
	local function arrows(player)
		local list = {}
		for _, s in stepsTo(player) do
			if s[3] ~= nil then
				table.insert(list, `{tostring(s[1])}→{tostring(s[3])}`)
			end
		end
		return list
	end
	local function closed(player, data, label)
		local sent = arrows(player)
		check(#sent == 0 and data.Tutorial.Done == true and not TutorialService.IsActive(player) and player:GetAttribute("TutorialStep") == 0, `T-501 {label} : tuto fermé (Done), aucune flèche (envoyées : {#sent} {table.concat(sent, " ; ")}, Done = {tostring(data.Tutorial.Done)}) {describe(player)}`)
	end
	-- (a) étapes 1 à 4 avec un objet déjà exposé : fermé ; puis un braquage en zone 2, objet pris et rapporté : aucune flèche.
	for _, stepIndex in { 2, 4 } do
		local player, data = resumeWith(`Old{stepIndex}`, 970 + stepIndex, stepIndex, function(d)
			d.Items["o1"] = { Id = "Z1_Donut", Source = "NPC", At = 0, Zone = 1 }
			d.Display["1"] = "o1"
			d.Lifetime.Heists = 4
		end)
		step(0.6)
		closed(player, data, `(a) étape {stepIndex}, un objet exposé`)
		if stepIndex == 4 then
			moveTo(player, Vector3.new(140, 3, 26))
			breakWindow("STORE_Z2_MagasinDeJouets", player)
			step(0.6)
			local z2Item = nil
			for id in Items.ById do
				if string.sub(id, 1, 3) == "Z2_" and (z2Item == nil or id < z2Item) then
					z2Item = id
				end
			end
			grab(player, "STORE_Z2_MagasinDeJouets", "Standard", z2Item)
			step(0.6)
			closed(player, data, "(a) étape 4, objet pris en zone 2")
			moveTo(player, Vector3.new(0, 3, 0))
			carryEnd(player, "Consumed", "Stowed")
			step(0.6)
			closed(player, data, "(a) étape 4, objet de la zone 2 rapporté en zone safe")
			freshStore("STORE_Z2_MagasinDeJouets")
		end
	end
	-- (b) étape 5 ou plus : vol entre joueurs ou renaissance → fermé (c449ae49) ; objet exposé seul → gardé (limite connue).
	local thief, dataT = resumeWith("Thief6", 981, 6, function(d)
		d.Items["t1"] = { Id = "Z1_Donut", Source = "NPC", At = 0, Zone = 1 }
		d.Display["1"] = "t1"
		d.Lifetime.Heists = 6
		d.Lifetime.Steals = 2
	end)
	step(0.6)
	closed(thief, dataT, "(b) étape 6, vols entre joueurs")
	local reborn, dataR = resumeWith("Reborn5", 982, 5, function(d)
		d.Lifetime.Heists = 6
		d.Rebirths = 1
	end)
	step(0.6)
	closed(reborn, dataR, "(b) étape 5, une renaissance, aucun vol")
	local kept, dataK = resumeWith("Kept6", 983, 6, function(d)
		d.Items["k1"] = { Id = Tutorial.GuaranteedItemId, Source = "NPC", At = 0, Zone = 1 }
		d.Display["1"] = "k1"
		d.Lifetime.Heists = 1
	end)
	step(0.6)
	check(dataK.Tutorial.Done == false and TutorialService.IsActive(kept) and TutorialService.GetStep(kept) == 6, `T-501 (b) limite : étape 6, objet du tuto exposé, ni vol ni renaissance : tuto gardé à l'étape 6 (un vrai nouveau joueur) (étape {tostring(TutorialService.GetStep(kept))}, Done = {tostring(dataK.Tutorial.Done)})`)
end

print("== P1TUTO-D. Sortie")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
check(not logHas("contrôle :", "WARN", "server"), "aucune erreur dans le contrôle régulier")
summary()
