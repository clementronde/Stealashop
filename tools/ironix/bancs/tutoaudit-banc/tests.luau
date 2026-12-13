-- Banc tutoaudit (audit 13/12, T2 et T5). AUDIT_ON : interrupteurs TutorialStep7Guide et TutorialStoreClosedSkip allumés ?
-- Le faux DisplayService.GetCollectTarget du harnais a28 rend toujours la plaque 1 : ici, la règle du vrai
-- (plaque d'un objet exposé, sinon nil). Faux IsOpen : OPEN_STORES ; HeistEndsAt posé sur le modèle du magasin.
FakeDisplay.GetCollectTarget = function(player)
	local data = PROFILES[player]
	if data == nil or next(data.Display) == nil then
		return nil
	end
	local plot = FakePlot.GetPlot(player)
	local pad = plot and plot:FindFirstChild("CollectPad_01", true)
	return pad and pad.Position
end
FakeHeist.Stealth = { On = function() return true end, Attribute = "StealthStore" }
FakeHeist.NoLateEntry = function() return true end

local NEXT = 60
local function fresh(name, userId, stepIndex, fill)
	NEXT += 1
	local plot, P = makePlot(NEXT, -400 - 70 * NEXT, -150)
	local player = makePlayer(name, userId, P.spawn)
	local data = newProfile()
	data.Tutorial.Step = stepIndex
	if fill then
		fill(data)
	end
	PROFILES[player] = data
	SHIELD[player] = true
	assignPlot(player, plot)
	step(0.6)
	return player, data, P
end
local function skip(player)
	step(1.1)
	fireAsClient(player, "TutorialSkip")
	step(0.6)
end
local function floorItem(data)
	data.Lifetime.Heists = 1
	data.Items["jelly"] = { Id = Tutorial.GuaranteedItemId, Source = "NPC", At = 0, Zone = 1, AntiTheft = true, UnlockAt = Workspace:GetServerTimeNow() + 5, Spot = { X = 1, Y = 0, Z = 0 } }
end

print(`== T0. configuration : V3On={tostring(Tutorial.V3On())} AUDIT_ON={tostring(AUDIT_ON)}`)
check(Tutorial.V3On() and not Tutorial.BotShopOn(), "configuration PROD du tuto (v3, sans bot)")

print("== T2. Passer à 5 avec l'objet du tuto resté au sol, puis étape 7 sans argent ni rien d'exposé")
do
	local p, d = fresh("T2a", 6201, 5, floorItem)
	skip(p) -- 5 → 6
	skip(p) -- 6 → 7
	step(8) -- antivol fini
	local last = lastStep(p)
	print("   étape 7 : " .. describe(p))
	check(TutorialService.GetStep(p) == 7 and d.Cash == 0 and next(d.Display) == nil, "T2 : étape 7, 0 $, rien d'exposé")
	if AUDIT_ON then
		check(last[1] == 7 and last[2] == "TakeUnlocked" and last[3] ~= nil, "T2 allumé : indice TakeUnlocked avec une flèche vers l'objet au sol")
	else
		check(last[1] == 7 and last[2] == "CollectCash" and last[3] == nil, "T2 coupé : comme avant, CollectCash sans flèche")
	end
end
do
	-- Objet exposé mais 0 $ : l'étape 7 garde CollectCash vers la plaque, interrupteur allumé ou non.
	local p, d, P = fresh("T2b", 6202, 7, function(data)
		data.Lifetime.Heists = 1
		data.Items["jelly"] = { Id = Tutorial.GuaranteedItemId, Source = "NPC", At = 0, Zone = 1 }
		data.Display["1"] = "jelly"
	end)
	check(stateOk(p, 7, "CollectCash", P.cashPad), "T2 : objet exposé, 0 $ : CollectCash vers la plaque dans les deux cas " .. describe(p))
end
do
	-- Objet rangé en inventaire (pas au sol, pas exposé) : PlaceItem avec la flèche vers un présentoir libre.
	local p, d, P = fresh("T2c", 6203, 7, function(data)
		data.Lifetime.Heists = 1
		data.Items["jelly"] = { Id = Tutorial.GuaranteedItemId, Source = "NPC", At = 0, Zone = 1 }
	end)
	local last = lastStep(p)
	print("   inventaire : " .. describe(p))
	if AUDIT_ON then
		check(last[1] == 7 and last[2] == "PlaceItem" and last[3] ~= nil, "T2 allumé : objet en inventaire : PlaceItem avec flèche")
	else
		check(last[1] == 7 and last[2] == "CollectCash" and last[3] == nil, "T2 coupé : objet en inventaire : CollectCash sans flèche (comme avant)")
	end
end

print("== T5. Magasin de la zone 1 ouvert par un autre, chrono fini")
local STORE = "STORE_Z1_Superette"
local function nearStore(name, userId)
	local p, d = fresh(name, userId, 0)
	moveTo(p, Vector3.new(65, 3, -15)) -- 46 studs de la vitre de la Supérette
	return p, d
end
do
	OPEN_STORES[STORE] = true
	STORES[STORE]:SetAttribute("HeistEndsAt", Workspace:GetServerTimeNow() - 5) -- chrono fini depuis 5 s
	local p = nearStore("T5a", 6205)
	step(0.6)
	print("   chrono fini, dehors : " .. describe(p))
	if AUDIT_ON then
		check(TutorialService.GetStep(p) == 1 and stateOk(p, 1, nil, SUPERETTE_WINDOW), "T5 allumé : magasin fermé pour lui ignoré, il reste à l'étape 1")
	else
		check(stateOk(p, 3, "SneakIn", SUPERETTE_WINDOW), "T5 coupé : étape 3 « Sneak into the store! » comme avant")
	end
	-- Même magasin, joueur dedans (attribut StealthStore) : toujours une cible.
	local q = nearStore("T5b", 6206)
	q:SetAttribute("StealthStore", STORE)
	step(0.6)
	check(TutorialService.GetStep(q) == 3, "T5 : joueur déjà dans le magasin (StealthStore) : étape 3 dans les deux cas " .. describe(q))
	-- Chrono en cours : toujours une cible.
	STORES[STORE]:SetAttribute("HeistEndsAt", Workspace:GetServerTimeNow() + 8)
	local r = nearStore("T5c", 6207)
	step(0.6)
	check(TutorialService.GetStep(r) == 3, "T5 : chrono en cours : étape 3 dans les deux cas " .. describe(r))
	STORES[STORE]:SetAttribute("HeistEndsAt", nil)
	OPEN_STORES[STORE] = nil
	step(0.6)
end

print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))
