--!nocheck
---------------------------------------------------------------- offres984, partie serveur (L-984, Clément 22/12)
-- Suite du préambule de catalogue950 (pre.serveur.luau). Régressions attrapées : un client modifié qui obtient la fenêtre
-- d'achat d'une offre retirée ; un reçu payé (ou en attente) pas livré ; une tranche gardée d'un serveur à l'autre perdue ; un
-- boost payé sans effet ; interrupteur coupé différent d'avant.
local HIDE = O984_PASS == "retire"
BANC_FEATURES = {}
local LUCK = { [2] = 3743231933, [4] = 3743231953, [8] = 3743231976 }
local ALL = { ServerLuck2 = LUCK[2], ServerLuck4 = LUCK[4], ServerLuck8 = LUCK[8], ServerCash2 = 9612, ServerCash4 = 9614, ServerCash8 = 9618, ServerSpeed2 = 9622, ServerSpeed4 = 9624, ServerSpeed8 = 9628 }
local function opened(player)
	local out = {}
	for key, id in ALL do
		if prompts(player, id) > 0 then
			table.insert(out, key)
		end
	end
	table.sort(out)
	return table.concat(out, " ")
end
local ann = join("Ann", newProfile8(), 301)
local bob = join("Eli", newProfile8(), 302)
advance(3)

section(`S1 règle ({O984_PASS})`)
do
	for key in ALL do
		check(Mon.ServerOfferHidden(key) == HIDE and Mon.ProductByKey[key].Ready == true, `{key} : retirée = {tostring(HIDE)}, Ready gardé (reçu livrable)`)
	end
	for _, key in { "Luck3", "CashX2", "SpeedX2", "Lock10", "OpenNow", "StarterPack", "DoubleLuck", "DoubleCash", "Crate1", "Inconnue" } do
		check(Mon.ServerOfferHidden(key) == false, `{key} : jamais retirée`)
	end
end

section(`S2 demandes d'achat ({O984_PASS})`)
for key in ALL do
	ask(ann, key)
end
check(opened(ann) == (if HIDE then "" else "ServerCash2 ServerLuck2 ServerSpeed2"), `rien en cours : fenêtres « {opened(ann)} »`)

section(`S3 reçus payés ({O984_PASS})`)
for _, row in { { LUCK[2], "L" }, { 9612, "C" }, { 9622, "S" } } do
	local d = settle(receipt(bob, row[1], "O984-" .. row[2]))
	check(d == GRANTED, `reçu {row[1]} : {decisionName(d)}`)
end
check(attr("ServerLuck") == 2 and near(left("ServerLuckEndsAt"), 1800, 8), `Server Luck ×2, encore {math.floor(left("ServerLuckEndsAt"))} s`)
check(attr("ServerCash") == 2 and near(income(ann), 2), `Server Cash ×2 : revenus d'Ann ×{income(ann)}`)
check(attr("ServerSpeed") == 2 and near(tread(ann), 2), `Server Speed ×2 : tapis d'Ann ×{tread(ann)}`)
check(near(OpenLuck.ServerLuckFor(ann), 2), `chance du serveur d'Ann ×{tostring(OpenLuck.ServerLuckFor(ann))}`)
-- Le palier tourne : un ×4 demandé par un client modifié reste refusé.
for key in ALL do
	ask(bob, key)
end
check(opened(bob) == (if HIDE then "" else "ServerCash2 ServerCash4 ServerLuck2 ServerLuck4 ServerSpeed2 ServerSpeed4"), `×2 en cours : fenêtres « {opened(bob)} »`)

section(`S4 tranches gardées d'un serveur arrêté ({O984_PASS})`)
local cat = join("Cat", newProfile8(), 351)
advance(3)
check(attr("ServerLuck") == 4 and attr("ServerLuckBy") == "Cat" and near(left("ServerLuckEndsAt"), 900, 8), `Server Luck reprise : ×{tostring(attr("ServerLuck"))}, encore {math.floor(left("ServerLuckEndsAt"))} s (×4, 900 s)`)
check(attr("ServerCash") == 8 and near(left("ServerCashEndsAt"), 1200, 8), `Server Cash repris : ×{tostring(attr("ServerCash"))}, encore {math.floor(left("ServerCashEndsAt"))} s (×8, 1200 s)`)
advance(910, 0.5)
check(attr("ServerLuck") == 2, `après le ×4 : le ×2 en attente reprend (×{tostring(attr("ServerLuck"))})`)
advance(3000, 0.5)
check(attr("ServerLuck") == nil and attr("ServerCash") == nil and attr("ServerSpeed") == nil and near(income(ann), 1), "tout fini : plus aucun boost")

section(`S5 bascule à chaud ({O984_PASS})`)
local dan = join("Dan", newProfile8(), 303)
advance(3)
BANC_FEATURES = { ServerOffersHidden = true }
ask(dan, "ServerLuck2")
check(opened(dan) == "", "retirée à chaud : aucune fenêtre")
BANC_FEATURES = { ServerOffersHidden = false }
ask(dan, "ServerLuck2")
check(opened(dan) == "ServerLuck2", "remise à chaud : la fenêtre s'ouvre")
summary(`offres984 serveur {O984_PASS}`)
