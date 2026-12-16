-- Banc tutov5, simulation (L-905) : vrai TutorialService (et vrai TutorialController) sur la mise en place du banc tutov4.
-- V5_PASS (posé par run.sh) : "off" (tuto v4 d'aujourd'hui au DEV, TutorialV5 éteint) ou "on" (TutorialV5 allumé). Attentes en
-- littéraux (géométrie du banc a28 : vitrine de la Supérette au centre (65 ; 6,15 ; 30,75), Bounds au centre (65 ; 7,65 ; 66) ;
-- arche de la zone 1 au centre (30 ; 18 ; 0) ; zone safe au centre (-90 ; 20 ; 0)).
--   A. départ et casse ; C. étape 3 (point 1) ; D. étape 4 (point 2) ; E. étapes 5 à 7 ; F. fin : second vol guidé et cadeau
--   (points 7 et 8) ; G. reprise : le cadeau attendu ; H. sortie.

local ON = V5_PASS == "on"
local SUPERETTE = "STORE_Z1_Superette"
local BREACH = Vector3.new(65, 0.9, 35.75) -- au pied de la vitre, 5 studs vers le magasin
local EXIT = Vector3.new(65, 0.9, 25.75) -- au pied de la vitre, 5 studs vers la rue
local SPOT = Vector3.new(17, 0, 24.5) -- ligne SAFE du tuto v4 (arche de la zone 1, côté safe)
local GIFT_ID = "Z3_ProjecteurGalaxie"

local function telemetryOf(player, action)
	local out = {}
	for _, e in TELEMETRY do
		if e.player == player and e.action == action then
			table.insert(out, e)
		end
	end
	return out
end
local function hintsSent(player)
	local seen = {}
	for _, args in stepsTo(player) do
		if args[2] ~= nil then
			seen[args[2]] = true
		end
	end
	return seen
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
local function giftsOf(data)
	local out = {}
	for uid, entry in data.Items do
		if entry.Id == GIFT_ID then
			table.insert(out, { uid = uid, entry = entry })
		end
	end
	return out
end
local function stow(player, uid, itemId)
	for _, listener in table.clone(ITEM_STOWED) do
		taskLib.spawn(listener, player, uid, itemId)
	end
end

print(`== TUTOV5-A. Départ et casse (passe {V5_PASS})`)
local plot, P = makePlot(41, -150, -60)
local NOVA = makePlayer("Nova", 901, P.spawn)
local data = newProfile()
PROFILES[NOVA] = data
SHIELD[NOVA] = true
assignPlot(NOVA, plot)
step(0.6)
check(TutorialService.GetStep(NOVA) == 1, "profil neuf : étape 1")
moveTo(NOVA, Vector3.new(65, 3, 26))
holdTool(NOVA, true)
fireAsClient(NOVA, "HitWindow", SUPERETTE)
step(0.6)
breakWindow(SUPERETTE, NOVA)
step(0.6)
check(TutorialService.GetStep(NOVA) == 3, "vitrine cassée par lui : étape 3")

print(`== TUTOV5-C. Étape 3, point 1 (passe {V5_PASS})`)
local box1
do
	-- Pas encore de colis sur le rayon : la brèche reste la cible ; avec un colis, le colis.
	if ON then
		check(stateOk(NOVA, 3, nil, BREACH), "(1) allumé, rayon vide : pas de SneakIn, la brèche sans indice " .. describe(NOVA))
	else
		check(stateOk(NOVA, 3, "SneakIn", BREACH), "(1) coupé : SneakIn (GO INSIDE), la brèche " .. describe(NOVA))
	end
	box1 = makeShelfBox(SUPERETTE, Vector3.new(62, 3, 45))
	step(0.6)
	if ON then
		check(stateOk(NOVA, 3, nil, Vector3.new(62, 3, 45)), "(1) allumé, encore dehors : GO TO THE BOX, flèche droit vers le colis " .. describe(NOVA))
		check(not hintsSent(NOVA).SneakIn, "(1) allumé : SneakIn jamais envoyé")
	else
		check(stateOk(NOVA, 3, "SneakIn", BREACH), "(1) coupé : toujours SneakIn tant qu'il n'est pas entré " .. describe(NOVA))
	end
	moveTo(NOVA, Vector3.new(63, 3, 40))
	NOVA:SetAttribute("StealthStore", SUPERETTE)
	step(0.6)
	check(stateOk(NOVA, 3, nil, Vector3.new(62, 3, 45)), "entré : le colis (comme avant) " .. describe(NOVA))
end

print(`== TUTOV5-D. Étape 4, point 2 (passe {V5_PASS})`)
local uid = "nova-item"
do
	box1:Destroy()
	grab(NOVA, SUPERETTE, nil, Tutorial.GuaranteedItemId)
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 4, "objet sur la tête : étape 4")
	check(stateOk(NOVA, 4, nil, EXIT), "dans le magasin : d'abord la sortie " .. describe(NOVA))
	moveTo(NOVA, Vector3.new(65, 3, 0))
	step(0.6)
	if ON then
		check(stateOk(NOVA, 4, nil, P.spawn), "(2) allumé, dans la rue : flèche vers sa boutique (son SpawnPoint) " .. describe(NOVA))
	else
		check(stateOk(NOVA, 4, nil, SPOT), "(2) coupé, dans la rue : la ligne SAFE d'abord " .. describe(NOVA))
	end
	moveTo(NOVA, Vector3.new(0, 3, 0))
	step(0.6)
	check(stateOk(NOVA, 4, nil, P.spawn), "en zone safe : sa boutique " .. describe(NOVA))
	carryEnd(NOVA, "Consumed", "Stowed")
	data.Items[uid] = { Id = Tutorial.GuaranteedItemId, Source = "NPC", At = 0, Zone = 1, AntiTheft = true }
	data.Lifetime.Heists += 1
	stow(NOVA, uid, Tutorial.GuaranteedItemId)
	step(0.6)
	check(stateOk(NOVA, 4, "PlaceFloorItem", P.spawn), "rangé : PlaceFloorItem " .. describe(NOVA))
end

print(`== TUTOV5-E. Étapes 5 à 7 (passe {V5_PASS})`)
do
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
	cashOut(NOVA, 5, "Pad")
	step(0.6)
	NOVA:SetAttribute("TrainingMachine", "Treadmill")
	step(5.6)
	NOVA:SetAttribute("TrainingMachine", nil)
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 7, "étape 7 avant l'achat")
	-- La Supérette s'est refaite (le banc remet son état) : vitrine intacte avant la fin.
	closeStore(SUPERETTE)
	rebuildWindow(SUPERETTE)
	NOVA:SetAttribute("StealthStore", nil)
	moveTo(NOVA, Vector3.new(0, 3, 0))
	table.insert(data.Tools.Owned, if Tools.ById.Plunger then "Plunger" else "Wrench")
	step(0.6)
end

print(`== TUTOV5-F. Fin, points 7 et 8 (passe {V5_PASS})`)
do
	check(data.Tutorial.Done == true, "achat fait : tuto marqué fini (une reprise ne rejoue pas la fin)")
	check(stateOk(NOVA, 10, "BreakFaster", nil), "fin : BreakFaster d'abord " .. describe(NOVA))
	step(3.1)
	check(stateOk(NOVA, 10, "StealAnother", SUPERETTE_WINDOW), "après 3 s : StealAnother, flèche vers la vitrine " .. describe(NOVA))
	if not ON then
		step(Tutorial.MessageDuration + 0.6)
		check(NOVA:GetAttribute("TutorialStep") == 0, "(7) coupé : tout est caché après 8 s, comme avant")
		check(#giftsOf(data) == 0, "(8) coupé : aucun objet offert")
		check(data.Tutorial.Gifts == nil or data.Tutorial.Gifts.EndGiftPending == nil, "(8) coupé : rien d'attendu dans le profil")
		local found = nil
		for _, e in REMOTE_LOG do
			if e.name == "TutorialStep" and e.args[2] ~= nil and ({ SecondBox = true, CarryHome = true, TutorialComplete = true })[e.args[2]] then
				found = e.args[2]
			end
		end
		check(found == nil, `coupé : aucun indice du tuto v5 envoyé ({tostring(found)})`)
		check(LUCK_OVERRIDE(NOVA, table.freeze({ Zone = 1, StoreId = SUPERETTE })) == Tutorial.SecondBoxLuck, "coupé : le 2e colis (après la fin) garde son boost ×10 (L-882)")
	else
		check(data.Tutorial.Gifts and data.Tutorial.Gifts.EndGiftPending == true, "(8) le cadeau est attendu dès la fin (reprise)")
		step(Tutorial.MessageDuration + 0.6)
		check(NOVA:GetAttribute("TutorialStep") == 10, "(7) le tuto continue après 8 s (second vol guidé)")
		check(stateOk(NOVA, 10, "StealAnother", SUPERETTE_WINDOW), "(7) STEAL ANOTHER ITEM tant que la vitrine est intacte " .. describe(NOVA))
		-- Il retourne à la Supérette et la casse de nouveau.
		moveTo(NOVA, Vector3.new(65, 3, 26))
		step(0.6)
		check(stateOk(NOVA, 10, "StealAnother", SUPERETTE_WINDOW), "(7) devant la vitrine : STEAL ANOTHER ITEM " .. describe(NOVA))
		breakWindow(SUPERETTE, NOVA)
		local box2 = makeShelfBox(SUPERETTE, Vector3.new(62, 3, 52))
		step(0.6)
		check(stateOk(NOVA, 10, "SecondBox", Vector3.new(62, 3, 52)), "(7) magasin ouvert : SecondBox, droit vers le colis (pas de GO INSIDE) " .. describe(NOVA))
		check(TutorialService.GetStep(NOVA) == 10 and data.Tutorial.Step == 10, "(7) l'étape sauvegardée ne bouge pas")
		-- Le colis ouvert : chance du 2e colis (L-882), une seule fois.
		local luck = LUCK_OVERRIDE(NOVA, table.freeze({ Zone = 1, StoreId = SUPERETTE }))
		check(luck == 10, `(7) colis du second vol : chance ×10 (TutorialSecondBoxLuck) ({tostring(luck)})`)
		check(LUCK_OVERRIDE(NOVA, table.freeze({ Zone = 1, StoreId = SUPERETTE })) == nil, "(7) un seul colis boosté par profil")
		box2:SetAttribute("ShelfOpenState", "Opening")
		box2:SetAttribute("ShelfOpenBy", NOVA.UserId)
		step(0.6)
		check(stateOk(NOVA, 10, "WaitReveal", Vector3.new(62, 3, 52)), "(7) son colis s'ouvre : WaitReveal " .. describe(NOVA))
		box2:Destroy()
		moveTo(NOVA, Vector3.new(63, 3, 50)) -- dans le magasin, près du rayon
		grab(NOVA, SUPERETTE, nil, "Z2_BusEnGelatine")
		step(0.6)
		check(stateOk(NOVA, 10, "CarryHome", EXIT), "(7) objet sur la tête, dans le magasin : CarryHome, la sortie " .. describe(NOVA))
		moveTo(NOVA, Vector3.new(65, 3, 0))
		step(0.6)
		check(stateOk(NOVA, 10, "CarryHome", P.spawn), "(7) dans la rue : CarryHome, sa boutique " .. describe(NOVA))
		check(NOVA:GetAttribute("TutorialStep") == 10, "(7) toujours en tuto (vigile sans capture, TutorialSafe)")
		moveTo(NOVA, Vector3.new(0, 3, 0))
		carryEnd(NOVA, "Consumed", "Stowed")
		data.Items["second"] = { Id = "Z2_BusEnGelatine", Source = "NPC", At = 0, Zone = 1, AntiTheft = true }
		local before = #telemetryOf(NOVA, "SecondSteal")
		stow(NOVA, "second", "Z2_BusEnGelatine")
		step(0.6)
		check(stateOk(NOVA, 10, "TutorialComplete", nil), "(8) rapporté : TutorialComplete " .. describe(NOVA))
		check(#telemetryOf(NOVA, "SecondSteal") == before + 1, "(7) mesure SecondSteal, une fois")
		local gifts = giftsOf(data)
		check(#gifts == 1, `(8) un objet offert, le Galaxy Projector ({#gifts})`)
		local gift = gifts[1] and gifts[1].entry
		local now = Workspace:GetServerTimeNow()
		check(gift ~= nil and gift.AntiTheft == true and gift.Spot == nil and gift.Source == "NPC" and gift.Zone == 3, "(8) dans l'inventaire, sous antivol, zone 3")
		check(gift ~= nil and type(gift.UnlockAt) == "number" and gift.UnlockAt - now > 899 and gift.UnlockAt - now <= 900.01, `(8) déverrouillé dans 15 min ({gift and gift.UnlockAt and string.format("%.1f", gift.UnlockAt - now)} s)`)
		check(data.Tutorial.Gifts.EndGift == true and data.Tutorial.Gifts.EndGiftPending == nil, "(8) don noté, plus attendu")
		local delay = FakeUnbox.GetAntiTheftDelay(NOVA, GIFT_ID)
		check(delay >= 899, `(8) posé au sol tout de suite : l'antivol couvre les 15 min ({string.format("%.1f", delay)} s)`)
		check(FakeUnbox.GetAntiTheftDelay(NOVA, "Z2_BusEnGelatine") < 60, "(8) un autre objet : l'antivol d'avant")
		step(Tutorial.V5.CompleteTime + 0.6)
		check(NOVA:GetAttribute("TutorialStep") == 0, "(8) puis tout est caché (étape 0)")
		stow(NOVA, "third", "Z2_BusEnGelatine")
		step(0.6)
		check(#telemetryOf(NOVA, "SecondSteal") == before + 1, "(7) après la fin : pas de deuxième SecondSteal")
		check(#giftsOf(data) == 1, "(8) jamais deux cadeaux")
	end
end

print(`== TUTOV5-G. Reprise : le cadeau attendu (passe {V5_PASS})`)
do
	local plotB, PB = makePlot(42, -150, 60)
	local VEGA = makePlayer("Vega", 902, PB.spawn)
	local d = newProfile()
	d.Tutorial.Step = 10
	d.Tutorial.Done = true
	d.Tutorial.Gifts = { EndGiftPending = true }
	d.Lifetime.Heists = 1
	PROFILES[VEGA] = d
	SHIELD[VEGA] = true
	assignPlot(VEGA, plotB)
	step(0.6)
	if ON then
		check(#giftsOf(d) == 1 and d.Tutorial.Gifts.EndGift == true, "(8) parti pendant le second vol : le cadeau à la reprise")
	else
		check(#giftsOf(d) == 0, "coupé : rien à la reprise")
	end
	check(TutorialService.GetStep(VEGA) == 0, "profil fini : pas de tuto")
	-- Le second vol pas fait à temps (V5.SecondStealTimeout) : la fin quand même.
	if ON then
		local plotC, PC = makePlot(43, -150, 180)
		local LYRA = makePlayer("Lyra", 903, PC.spawn)
		local e = newProfile()
		e.Tutorial.Step = 7
		e.Lifetime.Heists = 1
		e.Items["x"] = { Id = Tutorial.GuaranteedItemId, Source = "NPC", At = 0, Zone = 1 }
		e.Display["1"] = "x"
		table.insert(e.Tools.Owned, if Tools.ById.Plunger then "Plunger" else "Wrench")
		PROFILES[LYRA] = e
		SHIELD[LYRA] = true
		assignPlot(LYRA, plotC)
		step(0.6)
		check(stateOk(LYRA, 10, "BreakFaster", nil), "reprise à l'étape 7, arme possédée : la fin et BreakFaster " .. describe(LYRA))
		step(Tutorial.V5.SecondStealTimeout + 0.6)
		check(lastStep(LYRA)[2] == "TutorialComplete", "(7) au bout de 300 s sans second vol : TutorialComplete " .. describe(LYRA))
		check(#giftsOf(e) == 1, "(8) le cadeau quand même")
		step(Tutorial.V5.CompleteTime + 0.6)
		check(LYRA:GetAttribute("TutorialStep") == 0, "puis tout est caché")
	end
end

print("== TUTOV5-H. Sortie")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
check(not logHas("contrôle :", "WARN", "server"), "aucune erreur dans le contrôle régulier")
summary()
