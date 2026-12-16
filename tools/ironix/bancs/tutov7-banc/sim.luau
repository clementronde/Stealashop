-- Banc tutov7, simulation (L-934, L-932) : vrai TutorialService sur la mise en place du banc tutov5 (a28 jusqu'à « == A. »,
-- faux BotService d'a121, bot-extra d'a124, pre.luau du banc tutov5). V7_PASS (posé par run.sh) : "off" (tuto v5 du DEV,
-- TutorialV7 éteint : exactement comme avant) ou "on" (TutorialV7 allumé). Attentes en littéraux (géométrie du banc a28 : vitrine
-- de la Supérette au centre (65 ; 6,15 ; 30,75) ; mur de nuit à x ≈ 27, couloir au-delà ; tapis d'une parcelle (x, z) au point
-- (x − 20 ; 2,5 ; z + 30)).
--   A. remise à zéro avec d'anciens objets sous antivol (L-932) ; B. nuit pendant le premier vol (L-934 point 8) ; C. premier
--   encaissement (« +$X », point 6) ; D. fin : plus de BreakFaster (point 7) ; E. second vol la nuit ; F. sortie.

local ON = V7_PASS == "on"
local SUPERETTE = "STORE_Z1_Superette"
local GIFT_ID = "Z3_ProjecteurGalaxie"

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

print(`== TUTOV7-A. Remise à zéro avec d'anciens objets sous antivol (passe {V7_PASS})`)
do
	local plot, P = makePlot(51, -150, -60)
	local ORION = makePlayer("Orion", 951, P.spawn)
	local data = newProfile()
	-- Le profil de Clément du 16/12 : tuto remis à l'étape 1 (Done = false), le cadeau de fin (20 min d'antivol) et un objet d'une
	-- partie d'avant, rangés sous antivol dans l'inventaire, rien d'exposé.
	data.Tutorial.Step = 1
	data.Tutorial.Done = false
	data.Lifetime.Heists = 3
	data.Items["old-gift"] = { Id = GIFT_ID, Source = "NPC", At = -1000, Zone = 2, AntiTheft = true, UnlockAt = 99999999999 } -- os.time() du serveur simulé = temps du banc : -1000 = avant la session
	data.Items["old-item"] = { Id = "Z1_CanetteDeSoda", Source = "NPC", At = -1000, Zone = 1, AntiTheft = true }
	check(Tutorial.GuaranteedItemId ~= "Z1_CanetteDeSoda", "l'ancien objet n'est pas l'objet du tuto")
	PROFILES[ORION] = data
	SHIELD[ORION] = true
	assignPlot(ORION, plot)
	step(0.6)
	if ON then
		check(TutorialService.GetStep(ORION) == 1, `(L-932) allumé : reprise à l'étape 1, les anciens objets sous antivol ne comptent pas ({TutorialService.GetStep(ORION)})`)
	else
		check(TutorialService.GetStep(ORION) == 4, `(L-932) coupé : l'étape 4 comme avant ({TutorialService.GetStep(ORION)})`)
	end
	-- L'objet du tuto (rangé pendant la session) fait toujours passer à l'étape 4, allumé comme coupé.
	data.Items["tuto"] = { Id = Tutorial.GuaranteedItemId, Source = "NPC", At = os.time(), Zone = 1, AntiTheft = true }
	stow(ORION, "tuto", Tutorial.GuaranteedItemId)
	step(0.6)
	check(TutorialService.GetStep(ORION) == 4, `l'objet du tuto rangé : étape 4 ({TutorialService.GetStep(ORION)})`)
end

print(`== TUTOV7-B. Nuit pendant le premier vol (passe {V7_PASS})`)
local plot, P = makePlot(52, -150, 60)
local NOVA = makePlayer("Nova7", 952, P.spawn)
local data = newProfile()
PROFILES[NOVA] = data
SHIELD[NOVA] = true
assignPlot(NOVA, plot)
step(0.6)
check(TutorialService.GetStep(NOVA) == 1, "profil neuf : étape 1")
do
	moveTo(NOVA, Vector3.new(0, 3, 0)) -- côté zone safe du mur de nuit
	step(0.6)
	check(stateOk(NOVA, 1, nil, SUPERETTE_WINDOW), "jour : la vitrine de la Supérette " .. describe(NOVA))
	setPhase("Night")
	step(0.6)
	if ON then
		check(stateOk(NOVA, 1, "NightTrain", P.treadmill), "(8) allumé, nuit, côté safe : NightTrain, le tapis de sa boutique (plus de compte à rebours) " .. describe(NOVA))
	else
		check(stateOk(NOVA, 1, "NightClosed", nil), "(8) coupé : NightClosed, sans cible, comme avant " .. describe(NOVA))
	end
	moveTo(NOVA, Vector3.new(40, 3, 0)) -- dans le couloir, la nuit : rentrer
	step(0.6)
	check(lastStep(NOVA)[2] == "Night", "dans le couloir la nuit : Night (rentrer), allumé comme coupé " .. describe(NOVA))
	moveTo(NOVA, Vector3.new(0, 3, 0))
	setPhase("Day")
	step(0.6)
	check(stateOk(NOVA, 1, nil, SUPERETTE_WINDOW), "aube : la vitrine de nouveau " .. describe(NOVA))
end

print(`== TUTOV7-C. Premier encaissement (passe {V7_PASS})`)
local uid = "nova7-item"
do
	moveTo(NOVA, Vector3.new(65, 3, 26))
	holdTool(NOVA, true)
	fireAsClient(NOVA, "HitWindow", SUPERETTE)
	step(0.6)
	breakWindow(SUPERETTE, NOVA)
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 3, "vitrine cassée : étape 3")
	grab(NOVA, SUPERETTE, nil, Tutorial.GuaranteedItemId)
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 4, "objet sur la tête : étape 4")
	moveTo(NOVA, Vector3.new(0, 3, 0))
	carryEnd(NOVA, "Consumed", "Stowed")
	data.Items[uid] = { Id = Tutorial.GuaranteedItemId, Source = "NPC", At = os.time(), Zone = 1, AntiTheft = true }
	data.Lifetime.Heists += 1
	stow(NOVA, uid, Tutorial.GuaranteedItemId)
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 4, "rangé : toujours l'étape 4 (l'objet du tuto compte, allumé comme coupé)")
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
	check(NOVA:GetAttribute("TutorialCashGain") == nil, "avant l'encaissement : pas de gain noté")
	cashOut(NOVA, 7, "Pad")
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 6, "encaissé : étape 6")
	if ON then
		check(NOVA:GetAttribute("TutorialCashGain") == 7, `(6) allumé : le gain réel (7 $) noté pour le « +$X » ({tostring(NOVA:GetAttribute("TutorialCashGain"))})`)
	else
		check(NOVA:GetAttribute("TutorialCashGain") == nil, "(6) coupé : aucun attribut neuf")
	end
	cashOut(NOVA, 9, "Pad")
	step(0.6)
	check(NOVA:GetAttribute("TutorialCashGain") == (if ON then 7 else nil), "(6) seulement le premier encaissement (étape 5)")
end

print(`== TUTOV7-D. Fin : plus de BreakFaster (passe {V7_PASS})`)
do
	NOVA:SetAttribute("TrainingMachine", "Treadmill")
	step(5.6)
	NOVA:SetAttribute("TrainingMachine", nil)
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 7, "étape 7 avant l'achat")
	closeStore(SUPERETTE)
	rebuildWindow(SUPERETTE)
	NOVA:SetAttribute("StealthStore", nil)
	moveTo(NOVA, Vector3.new(0, 3, 0))
	table.insert(data.Tools.Owned, if Tools.ById.Plunger then "Plunger" else "Wrench")
	step(0.6)
	check(data.Tutorial.Done == true, "achat fait : tuto marqué fini")
	if ON then
		step(0.6) -- le second vol au contrôle suivant (Tutorial.Tick, 0,5 s)
		check(not hintsSent(NOVA).BreakFaster, "(7) allumé : BreakFaster jamais envoyé")
		check(stateOk(NOVA, 10, "StealAnother", SUPERETTE_WINDOW), "(7) allumé : STEAL ANOTHER ITEM tout de suite, vers la vitrine " .. describe(NOVA))
	else
		check(stateOk(NOVA, 10, "BreakFaster", nil), "(7) coupé : BreakFaster d'abord, comme avant " .. describe(NOVA))
		step(3.1)
		check(stateOk(NOVA, 10, "StealAnother", SUPERETTE_WINDOW), "(7) coupé : puis StealAnother " .. describe(NOVA))
	end
end

print(`== TUTOV7-E. Second vol la nuit (passe {V7_PASS})`)
do
	setPhase("Night")
	step(0.6)
	if ON then
		check(stateOk(NOVA, 10, "NightTrain", P.treadmill), "(8) allumé : second vol la nuit, le tapis " .. describe(NOVA))
	else
		check(stateOk(NOVA, 10, "NightClosed", nil), "(8) coupé : NightClosed comme avant " .. describe(NOVA))
	end
	setPhase("Day")
	step(0.6)
	check(stateOk(NOVA, 10, "StealAnother", SUPERETTE_WINDOW), "aube : STEAL ANOTHER ITEM de nouveau " .. describe(NOVA))
end

print("== TUTOV7-F. Sortie")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
check(not logHas("contrôle :", "WARN", "server"), "aucune erreur dans le contrôle régulier")
summary()
