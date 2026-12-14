-- Banc l882, simulation : vrai TutorialService sur la mise en place du banc tutov4 (voir run.sh). L882_PASS = "off" ou "on".
-- L'accroche de chance du tuto (StoreHeistService.SetLuckOverride, LUCK_OVERRIDE de la mise en place) est appelée comme
-- StoreHeistService le fait au lancement d'une ouverture sur le rayon ; l'accroche de contenu (CONTENT_OVERRIDE) comme à la
-- sortie de l'objet. Attentes en littéraux : 1er colis ×1,5 et Z2_BusEnGelatine (Jelly Double-Decker) ; 2e colis ×10 allumé,
-- nil (chance normale) coupé ; 3e colis et joueurs hors tuto : nil.
--   A. 1er colis du tuto (étapes 1 à 3) ; B. tuto joué jusqu'au bout sans autre colis ; C. après la fin : colis de zone 2,
--   2e colis, 3e colis ; D. reprise à l'étape 5 (StealAgain) ; E. joueurs hors tuto ; F. sortie.

local ON = L882_PASS == "on"
local SUPERETTE = "STORE_Z1_Superette"
local JELLY = "Z2_BusEnGelatine"

local function drawnIn(zone, storeName)
	return table.freeze({ StoreId = storeName or SUPERETTE, SlotId = (storeName or SUPERETTE) .. "/01", Zone = zone, Rarity = "Common", ItemId = "" })
end
-- Ouverture d'un colis : l'accroche de chance, comme StoreHeistService (rien : la chance tirée normalement).
local function openLuck(player, zone)
	local ok, value = pcall(LUCK_OVERRIDE, player, drawnIn(zone or 1))
	if not ok then
		check(false, `accroche de chance en erreur : {value}`)
		return "erreur"
	end
	return value
end
local function content(player, zone)
	local ok, value = pcall(CONTENT_OVERRIDE, player, drawnIn(zone or 1))
	if not ok then
		check(false, `accroche de contenu en erreur : {value}`)
		return "erreur"
	end
	return value
end
local function secondBoxMark(d)
	return type(d.Tutorial.Gifts) == "table" and d.Tutorial.Gifts.SecondBox == true
end

print(`== L882-A. 1er colis du tuto (passe {L882_PASS})`)
local plot, P = makePlot(41, -150, -60)
local NOVA = makePlayer("Nova", 901, P.spawn)
local data = newProfile()
PROFILES[NOVA] = data
SHIELD[NOVA] = true
assignPlot(NOVA, plot)
step(0.1)
check(TutorialService.GetStep(NOVA) == 1, "profil neuf : étape 1")
check(type(LUCK_OVERRIDE) == "function" and type(CONTENT_OVERRIDE) == "function", "accroches de chance et de contenu posées par le tuto")
do
	local luck = openLuck(NOVA, 1)
	check(luck == 1.5, `étape 1, colis de zone 1 : ×1,5 comme avant ({tostring(luck)})`)
	check(openLuck(NOVA, 2) == nil, "étape 1, colis de zone 2 : chance normale")
	moveTo(NOVA, Vector3.new(65, 3, 26))
	holdTool(NOVA, true)
	fireAsClient(NOVA, "HitWindow", SUPERETTE)
	step(0.6)
	acceptHit(NOVA, SUPERETTE)
	breakWindow(SUPERETTE, NOVA)
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 3, "vitrine cassée : étape 3")
	luck = openLuck(NOVA, 1)
	check(luck == 1.5, `1er colis ouvert (étape 3) : ×1,5 comme avant ({tostring(luck)})`)
	local given = content(NOVA, 1)
	check(type(given) == "table" and given.ItemId == JELLY, `objet sorti du 1er colis : Jelly Double-Decker ({given and given.ItemId})`)
	check(openLuck(NOVA, 1) == nil, "même braquage, objet garanti déjà sorti : chance normale (pas encore le 2e colis)")
	check(not secondBoxMark(data), "le 1er colis ne consomme pas le 2e tirage")
end

print(`== L882-B. Tuto joué jusqu'au bout sans autre colis (passe {L882_PASS})`)
do
	grab(NOVA, SUPERETTE, nil, JELLY)
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 4, "objet sur la tête : étape 4")
	moveTo(NOVA, Vector3.new(0, 3, 0))
	step(0.6)
	carryEnd(NOVA, "Consumed", "Stowed")
	local uid = "nova-item"
	data.Items[uid] = { Id = JELLY, Source = "NPC", At = 0, Zone = 1, AntiTheft = true }
	data.Lifetime.Heists += 1
	for _, listener in table.clone(ITEM_STOWED) do
		taskLib.spawn(listener, NOVA, uid, JELLY)
	end
	step(0.6)
	local entry = data.Items[uid]
	entry.Spot = { X = 1, Y = 0, Z = 0 }
	entry.UnlockAt = Workspace:GetServerTimeNow() - 1
	for _, listener in table.clone(ITEM_PLACED) do
		taskLib.spawn(listener, NOVA, uid, JELLY)
	end
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 5, "posé au sol : étape 5")
	entry.AntiTheft = nil
	entry.Spot = nil
	entry.UnlockAt = nil
	data.Display["1"] = uid
	step(0.6)
	cashOut(NOVA, 5, "Pad")
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 6, "encaissé : étape 6")
	NOVA:SetAttribute("TrainingMachine", "Treadmill")
	step(10.6)
	NOVA:SetAttribute("TrainingMachine", nil)
	step(0.6)
	check(TutorialService.GetStep(NOVA) == 7, "tapis : étape 7")
	local tool = if Tools.ById.Plunger then "Plunger" else "Wrench"
	table.insert(data.Tools.Owned, tool)
	step(0.6)
	check(data.Tutorial.Done == true, "outil acheté : tuto marqué fini")
	check(not secondBoxMark(data), "aucun colis ouvert pendant le tuto : 2e tirage pas consommé")
	step(Tutorial.MessageDuration + 3.6)
	check(NOVA:GetAttribute("TutorialStep") == 0, "fin du message (STEAL ANOTHER ITEM) : étape 0")
	check(TutorialService.IsActive(NOVA) == false, "plus de tuto en cours")
end

print(`== L882-C. Après la fin : 2e et 3e colis (passe {L882_PASS})`)
do
	check(openLuck(NOVA, 2) == nil, "colis de zone 2 : chance normale")
	check(not secondBoxMark(data), "un colis hors de la zone du tuto ne consomme pas le 2e tirage")
	local luck = openLuck(NOVA, 1)
	if ON then
		check(luck == 10, `2e colis (STEAL ANOTHER ITEM) : ×10 ({tostring(luck)})`)
		check(secondBoxMark(data), "2e tirage noté dans le profil (Tutorial.Gifts.SecondBox)")
		check(logHas("2e colis du tuto, chance ×10", nil, "server"), "ligne de la sortie de Studio pour le test de Cantin")
	else
		check(luck == nil, `coupé : 2e colis à la chance normale, comme avant ({tostring(luck)})`)
		check(not secondBoxMark(data), "coupé : rien d'écrit dans le profil")
		check(data.Tutorial.Gifts == nil or next(data.Tutorial.Gifts) == nil, "coupé : Tutorial.Gifts intact")
	end
	check(content(NOVA, 1) == nil, "2e colis : objet tiré, jamais imposé")
	check(openLuck(NOVA, 1) == nil, "3e colis : chance normale")
	check(content(NOVA, 1) == nil, "3e colis : objet tiré")
end

print(`== L882-D. Reprise à l'étape 5, plus aucun objet (StealAgain) (passe {L882_PASS})`)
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
	local luck = openLuck(VEGA, 1)
	check(luck == (if ON then 10 else nil), `colis ouvert pendant le tuto, après l'objet garanti : {if ON then "×10" else "chance normale"} ({tostring(luck)})`)
	check(content(VEGA, 1) == nil, "objet tiré, pas imposé")
	check(openLuck(VEGA, 1) == nil, "colis suivant : chance normale")
	check(secondBoxMark(d) == ON, "une fois par profil")
	-- Le même profil repris plus tard (autre serveur) : le 2e tirage ne revient pas.
	leave(VEGA)
	step(0.6)
	local VEGA2 = makePlayer("Vega", 902, PB.spawn)
	PROFILES[VEGA2] = d
	SHIELD[VEGA2] = true
	assignPlot(VEGA2, plotB)
	step(0.6)
	check(TutorialService.GetStep(VEGA2) == 5, "même profil repris à l'étape 5")
	check(openLuck(VEGA2, 1) == nil, "profil déjà servi : chance normale")
end

print(`== L882-E. Joueurs hors tuto (passe {L882_PASS})`)
do
	local plotC, PC = makePlot(43, -150, 180)
	local OLD = makePlayer("Oldie", 903, PC.spawn)
	local d = newProfile()
	d.Tutorial.Step = 13
	d.Tutorial.Done = true
	d.Lifetime.Heists = 40
	PROFILES[OLD] = d
	assignPlot(OLD, plotC)
	step(0.6)
	check(TutorialService.IsActive(OLD) == false, "ancien joueur : pas de tuto")
	check(openLuck(OLD, 1) == nil, "ancien joueur, colis de zone 1 : chance normale")
	check(openLuck(OLD, 1) == nil, "ancien joueur, colis suivant : chance normale")
	check(not secondBoxMark(d), "ancien joueur : rien d'écrit dans le profil")
	local GHOST = makePlayer("Ghost", 904, PC.spawn)
	check(openLuck(GHOST, 1) == nil, "joueur sans profil chargé : chance normale")
end

print("== L882-F. Sortie")
check(not logHas("contrôle :", "WARN", "server"), "aucune erreur dans le contrôle régulier")
summary()
