--!nocheck
-- Banc tutonight (Cantin 14/12 ; Features.TutorialNightRescue) : vrais NightCycleService, CarryService, PlotService,
-- StoreHeistService, AntiCheatService (strict), DisplayService et UnboxService (rangement) sur le harnais du banc
-- nuitmaison (zone safe : x de −425 à 25 ; couloir : x > 25). L'étape du tuto est l'attribut TutorialStep du Player
-- (posé ici à la main : TutorialService n'est pas chargé). La marque serveur du premier objet du tuto
-- (StoreHeistService.IsTutorialPayload, posée par l'accroche du tuto à l'ouverture) est simulée : les payloads « tuto » du
-- banc sont déclarés marqués par un espion ; le vrai IsTutorialPayload d'un payload fait à la main (même ItemId) est faux.
-- Attentes en littéraux : 30 objets pour un inventaire plein, textes des messages.
--   Ada   tuto (3), porte l'objet du tuto (marqué) dans le couloir ;
--   Bob   tuto (3), ouverture en cours qui a tiré l'objet du tuto (HasTutorialReveal et FinishReveal espionnés ; FinishReveal
--         pose l'objet marqué sur sa tête comme la vraie fin d'ouverture) ;
--   Cara  tuto (2), ouverture en cours sans objet du tuto tiré ;
--   Dan   tuto (3), inventaire plein (30), porte l'objet du tuto (marqué) ;
--   Eve   hors tuto (TutorialStep 0), porte un objet marqué ;
--   Finn  tuto (3), porte le même ItemId tiré normalement (non marqué : pas le premier objet du tuto) ;
--   Ivy   tuto (3), porte l'objet du tuto (marqué), mais son rangement échoue (StowRescued forcé à false, sans rien
--         consommer) : objet perdu comme avant, message d'avant, jamais « your item is safe ».
-- Cas C (relecture du chef) : une capture simulée pendant la téléportation (PlotService.TeleportHome espionné : Fail
-- « Caught » de ce que le joueur porte encore) ne trouve plus rien à prendre : l'objet est rangé AVANT la téléportation,
-- pendant que le joueur est encore dans le couloir.
-- on  : Ada, Bob, Dan rapatriés chez eux avec l'objet, rangé une fois (profil + 1, braquage + 1, ItemSecured 1, Dan au-delà
--       du plafond) ; Cara : ouverture annulée, rien de rangé ; Eve et Finn : objet perdu (« NightClosed ») comme avant ;
--       seconde nuit : Ada de nouveau porteuse → perdu (une seule fois).
-- off : tout le monde comme avant (nuitmaison) : objets perdus « NightClosed », ouvertures annulées, aucun FinishReveal.

local ON = SCENARIO == "on"
local PLAIN_ITEM = "Z1_ChocolatDeDubai"

makeShop(3, CFrame.new(-300, 0, 100))
makeShop(4, CFrame.new(-100, 0, -100))
makeShop(5, CFrame.new(-200, 0, -100))
moduleScript(SERVICES, "UnboxService", "server/Services/UnboxService.luau")

startServer()
setStrict(true)
local Features = sharedModule("Config/Features")
local Items = sharedModule("Config/Items")
local Unbox = serverModule("UnboxService")
local TUTO_ITEM = Items.TutorialItemId

section(`T0 Réglages ({SCENARIO})`)
check(TN_SWITCH_FOUND == true, "T0a Features.TutorialNightRescue présent dans le fichier (une ligne ; true en PROD depuis l'alignement du 17/12 tard)")
check((Features.TutorialNightRescue == true) == ON, `T0b Features.TutorialNightRescue = {Features.TutorialNightRescue}`)
check(Features.NightTeleportHome == true, "T0c Features.NightTeleportHome = true (fichier)")
check(Features.CarryNeverLost == false, "T0d Features.CarryNeverLost = false (forcé par le banc)")
check(type(TUTO_ITEM) == "string" and Items.ById[TUTO_ITEM] ~= nil, `T0e objet du tuto du catalogue actif : {TUTO_ITEM}`)
check(Items.ById[PLAIN_ITEM] ~= nil and PLAIN_ITEM ~= TUTO_ITEM, `T0f {PLAIN_ITEM} est un autre objet`)
-- Coupé : le banc passe aussi sur un arbre d'avant (API absentes), preuve du « comme avant ».
local API = type(Unbox.StowRescued) == "function" and type(Heist.FinishReveal) == "function" and type(Heist.HasTutorialReveal) == "function" and type(Heist.IsTutorialPayload) == "function"
if ON then
	check(API, "T0g UnboxService.StowRescued, StoreHeistService.FinishReveal, HasTutorialReveal, IsTutorialPayload existent")
end

local function count(t)
	local n = 0
	for _ in t do
		n += 1
	end
	return n
end
local function profile()
	local data = newProfile()
	data.Lifetime.Heists = 0
	return data
end
local adaData, bobData, caraData, danData, eveData, finnData = profile(), profile(), profile(), profile(), profile(), profile()
for i = 1, 30 do
	addItem(danData, `full-{i}`, PLAIN_ITEM)
end
local ada = join("Ada", adaData)
local bob = join("Bob", bobData)
local cara = join("Cara", caraData)
local dan = join("Dan", danData)
local eve = join("Eve", eveData)
local finn = join("Finn", finnData)
local ivyData = profile()
local ivy = join("Ivy", ivyData)
advance(1)
check(Plot.GetPlot(finn) == nil and Plot.GetPlot(dan) ~= nil, "T0i Finn sans boutique, Dan avec")
check(Display.HasInventoryRoom(dan) == false, "T0j Dan : inventaire plein (30)")
ada:SetAttribute("TutorialStep", 3)
bob:SetAttribute("TutorialStep", 3)
cara:SetAttribute("TutorialStep", 2)
dan:SetAttribute("TutorialStep", 3)
eve:SetAttribute("TutorialStep", 0)
finn:SetAttribute("TutorialStep", 3)
ivy:SetAttribute("TutorialStep", 3)

place(ada, Vector3.new(150, 3, 0))
place(bob, Vector3.new(65, 3, 45)) -- dans le magasin PNJ STORE_A
place(cara, Vector3.new(65, 3, -45)) -- dans STORE_B
place(dan, Vector3.new(120, 3, -5))
place(eve, Vector3.new(180, 3, 8))
place(finn, Vector3.new(200, 3, -8))
place(ivy, Vector3.new(220, 3, 5))
settle()

local function payloadOf(itemId, tag)
	local def = Items.ById[itemId]
	return { Kind = "NPCItem", ItemId = itemId, Rarity = def.Rarity, Zone = 1, StoreId = `BancTutoNuit_{tag}`, SlotId = `BancTutoNuit_{tag}`, Luck = 1 }
end
local adaPayload = payloadOf(TUTO_ITEM, "Ada")
local bobPayload = payloadOf(TUTO_ITEM, "Bob")
local danPayload = payloadOf(TUTO_ITEM, "Dan")
local evePayload = payloadOf(TUTO_ITEM, "Eve")
local finnPayload = payloadOf(TUTO_ITEM, "Finn")
local ivyPayload = payloadOf(TUTO_ITEM, "Ivy")
check(Carry.StartCarry(ada, adaPayload) == true, "T0k Ada porte l'objet du tuto")
check(Carry.StartCarry(dan, danPayload) == true, "T0l Dan porte l'objet du tuto")
check(Carry.StartCarry(eve, evePayload) == true, "T0m Eve porte l'objet du tuto")
check(Carry.StartCarry(finn, finnPayload) == true, "T0n Finn porte le même objet, tiré normalement")
check(Carry.StartCarry(ivy, ivyPayload) == true, "T0q Ivy porte l'objet du tuto")

-- Vraies fonctions d'abord : un payload fait à la main n'est pas marqué, même avec l'ItemId du tuto ; sans ouverture,
-- rien. Puis espions (même table que celle que lit NightCycleService) : Bob a une ouverture qui a tiré l'objet du tuto,
-- Cara une ouverture sans lui.
local calls = { cancel = {}, finish = {} }
local realCancel, realFinish, realReveal, realMark = Heist.CancelReveal, Heist.FinishReveal, Heist.HasTutorialReveal, Heist.IsTutorialPayload
if API then
	check(realMark(adaPayload) == false and realMark(finnPayload) == false, "T0o vrai IsTutorialPayload : payload fait à la main (ItemId du tuto) non marqué")
	check(realReveal(ada) == false and realFinish(ada, "banc") == false, "T0p vrais HasTutorialReveal / FinishReveal sans ouverture : false, false")
end
realMark = realMark or function() return false end
realReveal = realReveal or function() return false end
realFinish = realFinish or function() return false end
local marked = { [adaPayload] = true, [bobPayload] = true, [danPayload] = true, [evePayload] = true, [ivyPayload] = true }
Heist.IsTutorialPayload = function(payload)
	return marked[payload] == true or realMark(payload)
end
local revealOpen = { [bob] = true, [cara] = false }
Heist.HasTutorialReveal = function(player)
	local open = revealOpen[player]
	if open == nil then
		return realReveal(player)
	end
	return open
end
Heist.FinishReveal = function(player, why)
	table.insert(calls.finish, { player = player, why = why })
	if revealOpen[player] == true then
		revealOpen[player] = nil
		return Carry.StartCarry(player, bobPayload) -- fin d'ouverture : l'objet tiré sur sa tête (finishReveal)
	end
	return realFinish(player, why)
end
Heist.CancelReveal = function(player, why)
	table.insert(calls.cancel, { player = player, why = why })
	revealOpen[player] = nil
	return realCancel(player, why)
end
local function called(list, player)
	local n = 0
	for _, c in list do
		if c.player == player then
			n += 1
		end
	end
	return n
end

local ended = {}
Carry.OnCarryEnded(function(player, p, result, reason)
	table.insert(ended, { player = player, payload = p, result = result, reason = reason })
end)
local function endsOf(player)
	local out = {}
	for _, e in ended do
		if e.player == player then
			table.insert(out, e)
		end
	end
	return out
end
local function secured(player)
	return #remotes("ItemSecured", function(e)
		return e.to == player
	end)
end
local function notified(player, text)
	return #remotes("Notify", function(e)
		return e.to == player and e.args[1] == text
	end) > 0
end
local function insideBox(cframe, size, position)
	local p = cframe:PointToObjectSpace(position)
	return math.abs(p.X) <= size.X / 2 and math.abs(p.Y) <= size.Y / 2 and math.abs(p.Z) <= size.Z / 2
end
local function inOwnShop(player)
	local plot = Plot.GetPlot(player)
	local bounds = plot and plot:FindFirstChild("Bounds")
	local root = rootOf(player)
	return bounds ~= nil and root ~= nil and insideBox(bounds.CFrame, bounds.Size, root.Position)
end
local function tutoItems(data)
	local n = 0
	for _, entry in data.Items do
		if entry.Id == TUTO_ITEM then
			n += 1
		end
	end
	return n
end

local before = {}
for _, p in { ada, bob, cara, dan, eve, finn, ivy } do
	before[p] = count((DataService.Get(p) :: any).Items)
end
local RESCUED = "Night has fallen: your item is safe at your shop!"
local HOME = "Night has fallen: back to your shop!"

-- Cas C : rangement espionné (position au moment de l'appel ; Ivy : échec forcé, rien de consommé) et capture simulée
-- pendant la téléportation (ce que le joueur porte encore à ce moment-là est perdu, « Caught »).
local stowAt = {}
local realStow = Unbox.StowRescued
if realStow then
	Unbox.StowRescued = function(player)
		local root = rootOf(player)
		stowAt[player] = if root then root.Position else nil
		if player == ivy then
			return false
		end
		return realStow(player)
	end
end
local caughtDuringWait = {}
local realTeleportHome = Plot.TeleportHome
Plot.TeleportHome = function(player, canMove)
	if Carry.IsCarrying(player) and Carry.Fail(player, "Caught") then
		table.insert(caughtDuringWait, player.Name)
	end
	return realTeleportHome(player, canMove)
end

Night.SkipTo("Night", 60)
advance(4)
Plot.TeleportHome = realTeleportHome

section(`T1 Tombée de la nuit ({SCENARIO})`)
check(Night.IsNight(), "T1a c'est la nuit")
check(strikes(ada) + strikes(bob) + strikes(cara) + strikes(dan) + strikes(eve) + strikes(finn) == 0 and detections() == 0, `T1b aucune détection de l'anti-triche (journal {detections()})`)
for _, p in { ada, bob, cara, dan, eve } do
	check(inOwnShop(p), `T1c {p.Name} téléporté dans sa boutique`)
end
check(logCount("StowRescued", "WARN") == 0, "T1d aucun avertissement du rangement de secours")

if ON then
	section("T2 Porteuse rattrapée (Ada) : rapatriée avec l'objet, rangé une fois")
	local e = endsOf(ada)
	check(#e == 1 and e[1].result == "Consumed" and e[1].payload == adaPayload, `T2a un seul fin de portage : Consumed, même objet (lu {#e}, {e[1] and e[1].result})`)
	check(count(adaData.Items) == before[ada] + 1 and tutoItems(adaData) == 1, `T2b profil d'Ada : + 1 objet, un seul {TUTO_ITEM} ({before[ada]} → {count(adaData.Items)})`)
	local entry
	for _, it in adaData.Items do
		if it.Id == TUTO_ITEM then
			entry = it
		end
	end
	check(entry ~= nil and entry.AntiTheft == true and entry.Mutation == nil, "T2c rangé sous antivol, sans mutation (transaction normale)")
	check(adaData.Lifetime.Heists == 1, `T2d braquage compté une fois (lu {adaData.Lifetime.Heists})`)
	check(secured(ada) == 1, `T2e ItemSecured envoyé une fois (lu {secured(ada)})`)
	check(notified(ada, RESCUED) and not notified(ada, HOME), "T2f message de rapatriement, pas celui de l'objet perdu")
	check(not Carry.IsCarrying(ada), "T2g Ada ne porte plus rien")

	section("T3 Ouverture en cours avec l'objet du tuto attribué (Bob) : finie, puis rapatrié avec lui")
	check(called(calls.finish, bob) == 1 and called(calls.cancel, bob) == 0, `T3a FinishReveal une fois, pas de CancelReveal (lu {called(calls.finish, bob)}, {called(calls.cancel, bob)})`)
	local eb = endsOf(bob)
	check(#eb == 1 and eb[1].result == "Consumed" and eb[1].payload == bobPayload, `T3b fin du portage : Consumed, même objet (lu {#eb})`)
	check(count(bobData.Items) == before[bob] + 1 and tutoItems(bobData) == 1, "T3c profil de Bob : + 1, un seul objet du tuto")
	check(secured(bob) == 1 and notified(bob, RESCUED), "T3d ItemSecured une fois, message de rapatriement")

	section("T4 Ouverture sans objet attribué (Cara) : annulée, rien de consommé ni rangé")
	check(called(calls.cancel, cara) == 1 and called(calls.finish, cara) == 0, "T4a CancelReveal, pas de FinishReveal")
	check(count(caraData.Items) == before[cara] and secured(cara) == 0, "T4b aucun objet rangé")
	check(notified(cara, HOME), "T4c message d'avant")

	section("T5 Sac plein (Dan) : place garantie, rangé au-delà du plafond, une seule fois")
	local ed = endsOf(dan)
	check(#ed == 1 and ed[1].result == "Consumed" and ed[1].payload == danPayload, `T5a fin du portage : Consumed (lu {#ed}, {ed[1] and ed[1].result}, {ed[1] and ed[1].reason})`)
	check(count(danData.Items) == 31 and tutoItems(danData) == 1, `T5b profil de Dan : 31 objets, un seul objet du tuto (lu {count(danData.Items)})`)
	check(Display.HasInventoryRoom(dan) == false, "T5c le plafond bloque toujours les prises suivantes")
	check(secured(dan) == 1, "T5d ItemSecured une fois")

	section("T9 Cas C : rangé avant la téléportation, capture pendant l'attente sans effet")
	for _, p in { ada, bob, dan } do
		local at = stowAt[p]
		check(at ~= nil and Night.IsInCorridor(at), `T9a {p.Name} : rangé encore côté couloir, avant la téléportation ({at})`)
	end
	check(#caughtDuringWait == 0, `T9b aucune capture possible pendant l'attente de la téléportation (lu {table.concat(caughtDuringWait, ", ")})`)
	check(stowAt[ivy] ~= nil, "T9c Ivy : rangement tenté")
	local ei = endsOf(ivy)
	check(#ei == 1 and ei[1].result == "Failed" and ei[1].reason == "NightClosed", `T9d Ivy, rangement raté : objet perdu comme avant, NightClosed (lu {ei[1] and ei[1].reason})`)
	check(not notified(ivy, RESCUED) and notified(ivy, HOME), "T9e Ivy : jamais « your item is safe », le message d'avant")
	check(count(ivyData.Items) == before[ivy], "T9f Ivy : rien de rangé")
else
	section("T2 Coupé : porteurs du tuto comme avant (objet perdu, NightClosed)")
	for _, pair in { { ada, adaPayload, adaData }, { dan, danPayload, danData } } do
		local p, payload, data = pair[1], pair[2], pair[3]
		local e = endsOf(p)
		check(#e == 1 and e[1].result == "Failed" and e[1].reason == "NightClosed" and e[1].payload == payload, `T2a {p.Name} : Failed, NightClosed (lu {#e}, {e[1] and e[1].result}, {e[1] and e[1].reason})`)
		check(count(data.Items) == before[p] and secured(p) == 0, `T2b {p.Name} : aucun objet rangé`)
		check(notified(p, HOME) and not notified(p, RESCUED), `T2c {p.Name} : message d'avant`)
	end
	section("T3 Coupé : ouvertures annulées comme avant, jamais finies")
	check(#calls.finish == 0, `T3a aucun FinishReveal (lu {#calls.finish})`)
	check(called(calls.cancel, bob) == 1 and called(calls.cancel, cara) == 1, "T3b CancelReveal pour Bob et Cara")
	check(not Carry.IsCarrying(bob) and count(bobData.Items) == before[bob], "T3c Bob ne porte rien, rien de rangé")
	check(next(stowAt) == nil, "T3d coupé : aucun rangement de secours tenté")
	local ei = endsOf(ivy)
	check(#ei == 1 and ei[1].reason == "NightClosed" and notified(ivy, HOME), "T3e Ivy : perdu, NightClosed, message d'avant")
end

section(`T6 Hors tuto (Eve) et objet ordinaire (Finn) : comme avant ({SCENARIO})`)
local ee = endsOf(eve)
check(#ee == 1 and ee[1].result == "Failed" and ee[1].reason == "NightClosed", `T6a Eve (TutorialStep 0) : objet du tuto perdu, NightClosed (lu {ee[1] and ee[1].reason})`)
check(count(eveData.Items) == before[eve] and secured(eve) == 0, "T6b Eve : rien de rangé")
local ef = endsOf(finn)
check(#ef == 1 and ef[1].result == "Failed" and ef[1].reason == "NightClosed", `T6c Finn (objet ordinaire) : perdu, NightClosed (lu {ef[1] and ef[1].reason})`)
check(count(finnData.Items) == before[finn] and secured(finn) == 0, "T6d Finn : rien de rangé")
check(called(calls.cancel, ada) == 1 and called(calls.cancel, eve) == 1 and called(calls.cancel, finn) == 1, "T6e CancelReveal appelé pour les porteurs sans ouverture (comme avant)")

section(`T7 Seconde nuit : Ada porte de nouveau l'objet du tuto ({SCENARIO})`)
Night.SkipTo("Day", 60)
advance(1)
place(ada, Vector3.new(150, 3, 0))
settle()
local again = payloadOf(TUTO_ITEM, "Ada2")
marked[again] = true
check(Carry.StartCarry(ada, again) == true, "T7a Ada porte un autre objet du tuto")
local itemsBefore2 = count(adaData.Items)
local secured2 = secured(ada)
Night.SkipTo("Night", 60)
advance(4)
local e2 = endsOf(ada)
local last = e2[#e2]
check(last ~= nil and last.payload == again and last.result == "Failed" and last.reason == "NightClosed", `T7b une seule fois : le second objet est perdu, NightClosed (lu {last and last.result}, {last and last.reason})`)
check(count(adaData.Items) == itemsBefore2 and secured(ada) == secured2, "T7c rien de rangé la seconde fois")
check(strikes(ada) == 0 and detections() == 0, "T7d toujours aucune détection")

section(`T8 Aucune duplication ({SCENARIO})`)
local total = 0
for _, data in { adaData, bobData, caraData, danData, eveData, finnData, ivyData } do
	total += tutoItems(data)
end
local carried = 0
for _, p in { ada, bob, cara, dan, eve, finn, ivy } do
	local pl = Carry.GetPayload(p)
	if pl and pl.ItemId == TUTO_ITEM then
		carried += 1
	end
end
local expected = if ON then 3 else 0
check(total == expected and carried == 0, `T8a objets du tuto dans les profils : {expected} attendu(s), lu {total} ; encore portés : {carried}`)

summary(`scénario tutonight {SCENARIO}`)
