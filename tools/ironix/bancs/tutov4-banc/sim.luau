-- Banc tutov4, simulation : vrai TutorialService (et vrai TutorialController) sur la mise en place du banc tutov3.
-- V4_PASS (posé par run.sh) : "off" (fichier tel quel : les quatre interrupteurs éteints, jeu du banc pas DEV) ou "on"
-- (TutorialV4, TutorialTrain5, TutorialBatLater et TutorialSpawnSafe à true). Attentes en littéraux (géométrie du banc a28 :
-- vitrine de la Supérette au centre (65 ; 6,15 ; 30,75), 18 × 10,5 × 0,3, Bounds au centre (65 ; 7,65 ; 66) ; arche de la zone 1
-- au centre (30 ; 18 ; 0), 2 × 36 × 69 ; zone safe au centre (-90 ; 20 ; 0), 230 × 40 × 240).
--   A. départ : point d'apparition, ControlTaken, cible stable, magasin attaquable, WaitWindow ;
--   B. vitrine : coup tenté, coup accepté (TutorialHitAt), casse personnelle ;
--   C. étape 3 : brèche, entrée fermée (FindOpenStore), colis stable, lampe ;
--   D. étape 4 : sortie du magasin, ligne SAFE, rangement ;
--   E. étapes 5 à 7 : antivol (have / need), exposition, tapis (5 ou 10 s), achat ;
--   F. fin : BreakFaster puis StealAnother, batte, SecondSteal ;
--   G. reprise sans objet (StealAgain) ; H. jamais d'indice v4 éteint ; I. sortie.

local ShelfOpenState = requireModule(SharedFolder.ShelfOpenState, "server")
local ON = V4_PASS == "on"

local SUPERETTE = "STORE_Z1_Superette"
local KIOSQUE = "STORE_Z1_Kiosque"
local BREACH = Vector3.new(65, 0.9, 35.75) -- au pied de la vitre, 5 studs vers le magasin
local EXIT = Vector3.new(65, 0.9, 25.75) -- au pied de la vitre, 5 studs vers la rue
local SPOT = Vector3.new(17, 0, 24.5) -- arche de la zone 1 : 13 studs côté safe, décalé vers la Supérette (bord à 10 studs)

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

print(`== TUTOV4-A. Départ (passe {V4_PASS})`)
local plot, P = makePlot(41, -150, -60)
local NOVA = makePlayer("Nova", 901, P.spawn)
local data = newProfile()
PROFILES[NOVA] = data
SHIELD[NOVA] = true
assignPlot(NOVA, plot)
step(0.1)
do
	check(TutorialService.GetStep(NOVA) == 1, "profil neuf : étape 1")
	local taken = telemetryOf(NOVA, "ControlTaken")
	check(#taken == 1 and TELEMETRY[1] ~= nil and taken[1] == (function()
		for _, e in TELEMETRY do
			if e.player == NOVA then
				return e
			end
		end
		return nil
	end)(), "mesures : ControlTaken, une fois, le premier appel pour ce joueur")
	check(taken[1] ~= nil and taken[1].variant == (if ON then "V4" else "V3"), `variante {if ON then "V4" else "V3"}`)
	local point, look = FakePlot.GetSpawnOverride(NOVA)
	if ON then
		check(sameVec(point, SPOT), `apparition : côté sûr de l'arche, vers la Supérette ({tostring(point)})`)
		check(look ~= nil and math.abs(look.X - 48) < 0.01 and math.abs(look.Z - 6.25) < 0.01 and look.Y == 0, `tourné vers la vitrine ({tostring(look)})`)
		step(0.6)
		check((HELD_TOOL[NOVA] or 0) >= 1, "poings mis en main après l'apparition (ToolService.HoldTool)")
	else
		check(point == nil and look == nil, "éteint : apparition dans sa boutique, comme avant")
		step(0.6)
		check(HELD_TOOL[NOVA] == nil, "éteint : rien n'est mis en main")
	end
	check(stateOk(NOVA, 1, nil, SUPERETTE_WINDOW), "étape 1 : flèche vers la vitrine de la Supérette " .. describe(NOVA))
	-- La Supérette cassée et fermée (pas ouverte) : plus attaquable.
	BROKEN[SUPERETTE] = true
	step(0.6)
	if ON then
		check(stateOk(NOVA, 1, nil, KIOSQUE_WINDOW), "Supérette cassée et fermée : le Kiosque visé " .. describe(NOVA))
	else
		check(stateOk(NOVA, 1, nil, SUPERETTE_WINDOW), "éteint : toujours la Supérette " .. describe(NOVA))
	end
	BROKEN[KIOSQUE] = true
	step(0.6)
	if ON then
		check(stateOk(NOVA, 1, "WaitWindow", nil), "aucune vitrine attaquable : WaitWindow, sans flèche " .. describe(NOVA))
	else
		check(stateOk(NOVA, 1, nil, SUPERETTE_WINDOW), "éteint : flèche vers la Supérette " .. describe(NOVA))
	end
	BROKEN[SUPERETTE] = nil
	step(0.6)
	if ON then
		check(stateOk(NOVA, 1, nil, SUPERETTE_WINDOW), "la Supérette reconstruite, le Kiosque encore cassé : la Supérette " .. describe(NOVA))
	end
	BROKEN[KIOSQUE] = nil
	step(0.6)
	if ON then
		check(stateOk(NOVA, 1, nil, SUPERETTE_WINDOW), "les deux intactes : la Supérette reste visée (cible stable) " .. describe(NOVA))
	end
	-- Ce banc joue la Supérette : on la revise (choix du joueur, son premier coup).
end

print(`== TUTOV4-B. Vitrine (passe {V4_PASS})`)
do
	moveTo(NOVA, Vector3.new(65, 3, 26))
	holdTool(NOVA, true)
	fireAsClient(NOVA, "HitWindow", SUPERETTE)
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 2, "premier coup plausible : étape 2 (transition inchangée)")
	check(#telemetryOf(NOVA, "HitTried") == 1, "mesures : HitTried")
	check(NOVA:GetAttribute("TutorialHitAt") == nil, "pas encore de coup accepté : pas d'attribut TutorialHitAt")
	acceptHit(NOVA, SUPERETTE)
	step(0.1)
	local accepted = telemetryOf(NOVA, "HitAccepted")
	check(#accepted == 1 and accepted[1].variant == SUPERETTE, "mesures : HitAccepted, la vitre en variante")
	if ON then
		check(type(NOVA:GetAttribute("TutorialHitAt")) == "number", "coup accepté : attribut TutorialHitAt (heure du serveur)")
		check(stateOk(NOVA, 2, nil, SUPERETTE_WINDOW), "étape 2 : la Supérette, la vitre du coup " .. describe(NOVA))
	else
		check(NOVA:GetAttribute("TutorialHitAt") == nil, "éteint : jamais d'attribut TutorialHitAt")
	end
	-- Coup refusé (outil pas en main) : compté comme tenté.
	holdTool(NOVA, false)
	fireAsClient(NOVA, "HitWindow", SUPERETTE)
	step(0.6)
	check(#telemetryOf(NOVA, "HitTried") == 2 and #telemetryOf(NOVA, "HitAccepted") == 1, "coup sans outil : tenté, pas accepté")
	-- Tranche 2 (aide graduée) : l'erreur de geste publiée au client, tuto v4 seulement.
	if ON then
		check(NOVA:GetAttribute("TutorialMiss") == "NoTool" and type(NOVA:GetAttribute("TutorialMissAt")) == "number", `coup refusé sans outil : TutorialMiss = NoTool ({tostring(NOVA:GetAttribute("TutorialMiss"))})`)
	else
		check(NOVA:GetAttribute("TutorialMiss") == nil and NOVA:GetAttribute("TutorialMissAt") == nil, "éteint : jamais d'attribut TutorialMiss")
	end
	holdTool(NOVA, true)
	breakWindow(SUPERETTE, NOVA)
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 3, "vitrine cassée par lui : étape 3")
	check(#telemetryOf(NOVA, "OwnBreak") == 1 and #telemetryOf(NOVA, "AssistedEntry") == 0, "mesures : casse personnelle (OwnBreak)")
end

print(`== TUTOV4-C. Étape 3 (passe {V4_PASS})`)
local box1, box2
do
	if ON then
		check(stateOk(NOVA, 3, "SneakIn", BREACH), "pas encore entré : SneakIn, repère au-delà du seuil " .. describe(NOVA))
	else
		local last = lastStep(NOVA)
		check(last and last[1] == 3 and sameVec(last[3], SUPERETTE_WINDOW), "éteint : flèche vers la vitre " .. describe(NOVA))
	end
	-- Entrée fermée pour lui (chrono fini, StoreNoLateEntry) : un autre magasin de la zone 1 attaquable.
	STORES[SUPERETTE]:SetAttribute("HeistEndsAt", Workspace:GetServerTimeNow() - 1)
	step(0.6)
	if ON then
		check(stateOk(NOVA, 3, "FindOpenStore", KIOSQUE_WINDOW), "entrée fermée : FindOpenStore vers le Kiosque intact " .. describe(NOVA))
		BROKEN[KIOSQUE] = true
		step(0.6)
		check(stateOk(NOVA, 3, "WaitWindow", nil), "Kiosque aussi fermé : WaitWindow, jamais une entrée condamnée " .. describe(NOVA))
		BROKEN[KIOSQUE] = nil
	else
		check(not hintsSent(NOVA).FindOpenStore, "éteint : jamais FindOpenStore")
	end
	STORES[SUPERETTE]:SetAttribute("HeistEndsAt", nil)
	-- Tranche 2 : boutique ouverte annoncée hors de l'étape 7 : ignorée.
	-- (pas d'un contrôle entier : la phase des contrôles du service ne change pas pour la suite du banc)
	fireAsClient(NOVA, "TutorialShopOpened")
	step(Tutorial.Tick)
	check(#telemetryOf(NOVA, "ShopOpened") == 0, "TutorialShopOpened à l'étape 3 : ignoré")
	box1 = makeShelfBox(SUPERETTE, Vector3.new(62, 3, 45))
	box2 = makeShelfBox(SUPERETTE, Vector3.new(62, 3, 52))
	moveTo(NOVA, Vector3.new(63, 3, 40))
	NOVA:SetAttribute("StealthStore", SUPERETTE)
	step(0.6)
	check(stateOk(NOVA, 3, nil, Vector3.new(62, 3, 45)), "entré : le colis le plus proche " .. describe(NOVA))
	moveTo(NOVA, Vector3.new(62, 3, 51))
	step(0.6)
	if ON then
		check(stateOk(NOVA, 3, nil, Vector3.new(62, 3, 45)), "il passe près d'un autre colis : la cible reste la même " .. describe(NOVA))
	else
		check(stateOk(NOVA, 3, nil, Vector3.new(62, 3, 52)), "éteint : la cible suit le colis le plus proche " .. describe(NOVA))
	end
	LIT[NOVA] = true
	step(0.6)
	local last = lastStep(NOVA)
	if ON then
		check(stateOk(NOVA, 3, "GuardLight", nil), "dans la lampe : GuardLight, aucune flèche vers le colis " .. describe(NOVA))
	else
		check(last and last[2] == "GuardLight" and last[3] ~= nil, "éteint : GuardLight avec la flèche vers le colis " .. describe(NOVA))
	end
	LIT[NOVA] = false
	step(Tutorial.V3.LightHintHold + 0.6)
end

print(`== TUTOV4-D. Étape 4 (passe {V4_PASS})`)
local uid = "nova-item"
do
	box1:Destroy()
	box2:Destroy()
	grab(NOVA, SUPERETTE, nil, "Z1_Donut")
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 4, "objet sur la tête : étape 4")
	local last = lastStep(NOVA)
	if ON then
		check(stateOk(NOVA, 4, nil, EXIT), "dans le magasin : d'abord la sortie " .. describe(NOVA))
		moveTo(NOVA, Vector3.new(65, 3, 0))
		step(0.6)
		check(stateOk(NOVA, 4, nil, SPOT), "dans la rue : la ligne SAFE " .. describe(NOVA))
		moveTo(NOVA, Vector3.new(0, 3, 0))
		step(0.6)
		check(stateOk(NOVA, 4, nil, P.spawn), "en zone safe : sa boutique (son SpawnPoint) " .. describe(NOVA))
	else
		check(stateOk(NOVA, 4, nil, P.spawn), "éteint : sa boutique, sans détour par la sortie " .. describe(NOVA))
		moveTo(NOVA, Vector3.new(0, 3, 0))
		step(0.6)
	end
	-- Rangé à la ligne SAFE (comme UnboxService) : sous antivol dans l'inventaire.
	carryEnd(NOVA, "Consumed", "Stowed")
	local itemId = Tutorial.GuaranteedItemId
	data.Items[uid] = { Id = itemId, Source = "NPC", At = 0, Zone = 1, AntiTheft = true }
	data.Lifetime.Heists += 1
	for _, listener in table.clone(ITEM_STOWED) do
		taskLib.spawn(listener, NOVA, uid, itemId)
	end
	step(0.6)
	check(#telemetryOf(NOVA, "SafeReached") == 1, "mesures : SafeReturn")
	check(stateOk(NOVA, 4, "PlaceFloorItem", P.spawn), "rangé : PlaceFloorItem, flèche vers sa boutique " .. describe(NOVA))
	-- Point d'apparition : un objet sécurisé, plus d'apparition au départ.
	local point = FakePlot.GetSpawnOverride(NOVA)
	check(point == nil, "objet sécurisé : apparition chez lui")
end

print(`== TUTOV4-E. Étapes 5 à 7 (passe {V4_PASS})`)
do
	local entry = data.Items[uid]
	entry.Spot = { X = 1, Y = 0, Z = 0 }
	entry.UnlockAt = Workspace:GetServerTimeNow() + 5
	for _, listener in table.clone(ITEM_PLACED) do
		taskLib.spawn(listener, NOVA, uid, entry.Id)
	end
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 5, "posé au sol : étape 5")
	check(#telemetryOf(NOVA, "Placed") == 1 and #telemetryOf(NOVA, "Delay:SafeToPlace") == 1, "mesures : Placed et le délai SafeToPlace")
	local last = lastStep(NOVA)
	if ON then
		check(last[2] == "WaitUnlock" and last[4] == 5 and last[5] == 5, `antivol : WaitUnlock, have = 5 s restantes, need = 5 ({tostring(last[4])}, {tostring(last[5])})`)
		step(2.6)
		last = lastStep(NOVA)
		check(last[2] == "WaitUnlock" and last[4] == 2 and last[5] == 5, `2,6 s plus tard : 2 s restantes ({tostring(last[4])})`)
	else
		check(last[2] == "WaitUnlock" and last[4] == nil, "éteint : aucune progression à l'antivol " .. describe(NOVA))
	end
	entry.UnlockAt = Workspace:GetServerTimeNow() - 1
	step(0.6)
	check(lastStep(NOVA)[2] == "TakeUnlocked", "antivol fini : TakeUnlocked " .. describe(NOVA))
	entry.AntiTheft = nil
	entry.Spot = nil
	entry.UnlockAt = nil
	data.Display["1"] = uid
	step(0.6)
	check(lastStep(NOVA)[2] == "CollectCash", "exposé : CollectCash " .. describe(NOVA))
	check(#telemetryOf(NOVA, "Displayed") == 1 and #telemetryOf(NOVA, "Delay:UnlockToDisplay") == 1, "mesures : Displayed et le délai UnlockToDisplay")
	cashOut(NOVA, 5, "Pad")
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 6 and #telemetryOf(NOVA, "Collected") == 1, "encaissé : étape 6, mesure CashOut")
	NOVA:SetAttribute("TrainingMachine", "Treadmill")
	step(5.6)
	if ON then
		check(TutorialService.GetStep(NOVA) == 7, "tapis : 5 s cumulées suffisent (TutorialTrain5)")
	else
		check(TutorialService.GetStep(NOVA) == 6, "éteint : 5 s ne suffisent pas (10 s)")
		step(5)
		check(TutorialService.GetStep(NOVA) == 7, "éteint : 10 s cumulées")
	end
	NOVA:SetAttribute("TrainingMachine", nil)
	step(0.6)
	local on = telemetryOf(NOVA, "TreadmillEnter")
	check(#on == 1 and on[1].variant == (if ON then "V4-5s" else "V3-10s") and #telemetryOf(NOVA, "TreadmillLeave") == 1 and #telemetryOf(NOVA, "Delay:TreadmillTime") == 1, `mesures du tapis : montée, descente, temps ({on[1] and on[1].variant})`)
	-- Tranche 2 (mesure ShopOpened, section 15 V2) : étape 7, cru seulement près d'un comptoir de la map, tuto v4 allumé.
	check(TutorialService.GetStep(NOVA) == 7, "étape 7 avant l'achat")
	-- Envois espacés de 3 contrôles (le remote passe 1 appel par seconde au plus).
	moveTo(NOVA, Vector3.new(0, 3, 0))
	fireAsClient(NOVA, "TutorialShopOpened")
	step(3 * Tutorial.Tick)
	check(#telemetryOf(NOVA, "ShopOpened") == 0, "boutique annoncée loin de tout comptoir (45 studs) : ignorée")
	moveTo(NOVA, Vector3.new(500, 3, 505))
	fireAsClient(NOVA, "TutorialShopOpened")
	step(3 * Tutorial.Tick)
	check(#telemetryOf(NOVA, "ShopOpened") == 0, "près du comptoir de l'inbox (hors map) : ignorée")
	moveTo(NOVA, Vector3.new(-20, 3, -30))
	fireAsClient(NOVA, "TutorialShopOpened")
	step(3 * Tutorial.Tick)
	check(#telemetryOf(NOVA, "ShopOpened") == (if ON then 1 else 0), `à 10 studs du comptoir : {if ON then "ShopOpened mesuré" else "éteint : ignoré"}`)
	fireAsClient(NOVA, "TutorialShopOpened")
	fireAsClient(NOVA, "TutorialShopOpened")
	step(3 * Tutorial.Tick)
	check(#telemetryOf(NOVA, "ShopOpened") == (if ON then 2 else 0), `deux envois de suite : un seul passe (1 par seconde) ({#telemetryOf(NOVA, "ShopOpened")})`)
	moveTo(NOVA, Vector3.new(0, 3, 0))
	local tool = if Tools.ById.Plunger then "Plunger" else "Wrench"
	table.insert(data.Tools.Owned, tool)
	step(0.6)
	check(#telemetryOf(NOVA, "Bought") == 1 and #telemetryOf(NOVA, "Delay:TrainToBuy") == 1, "achat : mesure Bought et délai TrainToBuy")
end

print(`== TUTOV4-F. Fin (passe {V4_PASS})`)
do
	check(data.Tutorial.Done == true, "achat fait : tuto marqué fini")
	local last = lastStep(NOVA)
	if ON then
		check(last[2] == "BreakFaster" and last[3] == nil, "fin : BreakFaster d'abord " .. describe(NOVA))
		check(NOVA:GetAttribute("TutorialOutro") == nil, "la batte n'arrive pas avec le message (TutorialBatLater)")
		step(3.1)
		check(stateOk(NOVA, lastStep(NOVA)[1], "StealAnother", SUPERETTE_WINDOW), "après 3 s : StealAnother, flèche vers une vitrine attaquable " .. describe(NOVA))
	else
		check(last[2] == "ProtectShop" or last[2] == "BatOutro", "éteint : le message de fin d'avant " .. describe(NOVA))
	end
	step(Tutorial.MessageDuration + 0.6)
	check(NOVA:GetAttribute("TutorialStep") == 0, "puis tout est caché (étape 0)")
	check(NOVA:GetAttribute("TutorialBatTip") == (if ON then true else nil), `explication de la batte à son premier équipement : {tostring(NOVA:GetAttribute("TutorialBatTip"))}`)
	check(NOVA:GetAttribute("TutorialHitAt") == nil, "attribut TutorialHitAt retiré à la fin")
	check(NOVA:GetAttribute("TutorialMiss") == nil and NOVA:GetAttribute("TutorialMissAt") == nil, "attributs TutorialMiss retirés à la fin")
	for _, listener in table.clone(ITEM_STOWED) do
		taskLib.spawn(listener, NOVA, "second", "Z1_Donut")
	end
	step(0.1)
	check(#telemetryOf(NOVA, "SecondSteal") == 1, "second objet rapporté après le tuto : SecondSteal")
	for _, listener in table.clone(ITEM_STOWED) do
		taskLib.spawn(listener, NOVA, "third", "Z1_Donut")
	end
	step(0.1)
	check(#telemetryOf(NOVA, "SecondSteal") == 1, "une seule fois")
end

print(`== TUTOV4-G. Reprise sans objet (passe {V4_PASS})`)
do
	local plotB, PB = makePlot(42, -150, 60)
	local VEGA = makePlayer("Vega", 902, PB.spawn)
	local d = newProfile()
	d.Tutorial.Step = 5
	d.Lifetime.Heists = 1
	PROFILES[VEGA] = d
	SHIELD[VEGA] = true
	assignPlot(VEGA, plotB)
	step(0.6)
	check(TutorialService.GetStep(VEGA) == 5, "reprise à l'étape 5")
	if ON then
		check(stateOk(VEGA, 5, "StealAgain", SUPERETTE_WINDOW), "plus aucun objet : StealAgain vers une vitrine " .. describe(VEGA))
	else
		check(lastStep(VEGA)[2] == nil, "éteint : la bulle de l'étape 5 " .. describe(VEGA))
	end
	check(#telemetryOf(VEGA, "ControlTaken") == 0, "reprise : pas de ControlTaken (pas un nouveau joueur)")
	check(FakePlot.GetSpawnOverride(VEGA) == nil, "étape 5 : apparition chez lui")
end

print(`== TUTOV4-H. Rien de neuf éteint (passe {V4_PASS})`)
do
	if not ON then
		local v4hints = { FindOpenStore = true, WaitWindow = true, StealAgain = true, BreakFaster = true, StealAnother = true }
		local found = nil
		for _, e in REMOTE_LOG do
			if e.name == "TutorialStep" and e.args[2] ~= nil and v4hints[e.args[2]] then
				found = e.args[2]
			end
		end
		check(found == nil, `éteint : aucun indice du tuto v4 envoyé ({tostring(found)})`)
	else
		check(true, "allumé : (contrôle de la passe off)")
	end
end

print("== TUTOV4-I. Sortie")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
check(not logHas("contrôle :", "WARN", "server"), "aucune erreur dans le contrôle régulier")
summary()
