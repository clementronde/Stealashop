--!nocheck
-- Banc cadeau (Cantin 18/12, Features.RobuxGift ; voir run.sh). Vrais GiftService, MonetizationService, DataService,
-- DisplayService, Net (remote GiftPrompt) et Config/Monetization sur le faux Roblox d'a53 ; fausse DataStore des cadeaux
-- (pre.luau). Attentes en littéraux (Ids de banc, prix, textes, montants écrits à la main), jamais recalculées depuis Config.
-- Chaque section dit quelle régression elle attrape.
-- Ids de banc des produits cadeau : ×2 Cash 9701, ×4 Cash 9704, Auto Collect 9705, Quick / Long Lock 9706, ×8 Speed 9708,
-- +4 Displays 9734, VIP 9749, 10 min de Cash 9710, 30 min de Cash 9730, ×2 Cash 30 min 9719. Produit normal « 10 Minutes of Cash » : celui du dépôt (lu, jamais attendu).
local PASS = CADEAU_PASS
-- « sanspass » : comme « on », avec Features.RobuxGiftPasses coupé (aucun gamepass proposé ; un cadeau de gamepass déjà payé
-- reste livré). RES = gamepasses proposés (réglage du dépôt depuis la décision de Cantin du 18/12).
local RES = PASS ~= "sanspass"
-- « paliers » : comme « on », avec la Réserve des cartes à paliers allumée (Features.RobuxGiftTiers : échelles ×N Cash et
-- ×N Speed offrables). « on » = réglage du dépôt : paliers pas proposés, VIP, Auto Collect, Long Lock et +4 Displays offrables.
local TIERS = PASS == "paliers"
local ON = PASS == "on" or PASS == "sanspass" or PASS == "memoire" or PASS == "sansacces" or TIERS -- interrupteur allumé, produits créés, achats permis
local IDS = ON or PASS == "off" -- produits cadeau créés (un cadeau payé est livré)
local G = { DoubleCash = 9701, CashTier4 = 9704, AutoCollect = 9705, Cash10 = 9710, Cash30 = 9730, CashX2 = 9719 }

advance(1000)
startServer()
local MS = serverModule("MonetizationService")
local DS = serverModule("DataService")
local Mon = sharedModule("Config/Monetization")

local function decision(entry)
	settle(entry, 15)
	local d = entry.decision
	return if type(d) == "table" or type(d) == "userdata" then d.Name else tostring(d)
end
local function prompts(player, id)
	local n = 0
	for _, e in MARKET.prompts do
		if e.player == player and e.kind == "Product" and (id == nil or e.id == id) then
			n += 1
		end
	end
	return n
end
-- Textes « en clair » reçus par `player` (remote Announce : 4e argument ; Notify : 1er).
local function count(player, text)
	local n = 0
	for _, e in remotes("Announce", function(e) return e.to == player end) do
		if e.args[4] == text then
			n += 1
		end
	end
	for _, e in remotes("Notify", function(e) return e.to == player end) do
		if e.args[1] == text then
			n += 1
		end
	end
	return n
end
local function ask(buyer, key, userId)
	fireAs(buyer, "GiftPrompt", key, userId)
	flush()
	advance(1.1)
end
local function finished(buyer, id, purchased)
	MarketplaceStub.PromptProductPurchaseFinished:Fire(buyer.UserId, id, purchased)
	flush()
end
local function cash(player)
	return DS.Get(player).Cash
end
local function mon(player)
	return DS.Get(player).Monetization
end
local function savedMon(userId)
	local data = SAVED[`Player_{userId}`]
	return (data and data.Monetization) or {}
end
local function calls(kind)
	local n = 0
	for _, call in DSS.calls do
		if kind == nil or call.kind == kind then
			n += 1
		end
	end
	return n
end
local function size(t)
	local n = 0
	for _ in t or {} do
		n += 1
	end
	return n
end
local passId = function(key)
	return Mon.PassByKey[key].Id
end

---------------------------------------------------------------- 0. réglages
-- Régressions attrapées : prix du cadeau différent du prix de l'offre ; offre interdite devenue offrable (boost du serveur,
-- caisse, chance) ; Id posé dans le dépôt avant la création des produits ; interrupteur pas suivi ; « déjà possédé » qui
-- oublie l'échelle.
section(`0 réglages (passe {PASS})`)
do
	local gifts = Mon.Gifts
	check(Mon.GiftsOn() == (PASS ~= "off"), `GiftsOn() = {tostring(PASS ~= "off")}`)
	check(#gifts.Offers == 30, `30 offres (16 gamepasses, 14 produits) ({#gifts.Offers})`)
	check(Mon.GiftPassesOn() == RES, `GiftPassesOn() = {tostring(RES)}`)
	check(Mon.GiftTiersOn() == TIERS, `GiftTiersOn() = {tostring(TIERS)}`)
	for _, key in { "DoubleCash", "CashTier4", "CashTier8", "CashTier16", "CashTier32", "CashTier64", "DoubleSpeed", "DoubleTraining", "TrainingTier8", "TrainingTier16", "TrainingTier32", "TrainingTier64" } do
		check(gifts.ByKey[key].Ladder == true, `{key} : palier d'une échelle`)
	end
	for _, key in { "VIP", "AutoCollect", "FastOpen", "ExtraStands", "Cash10", "Speed10", "CashX2", "SpeedX2", "Lock10" } do
		check(gifts.ByKey[key].Ladder == false, `{key} : pas un palier`)
	end
	local passes = {
		{ "DoubleCash", "Pass", 19, "×2 Cash" },
		{ "CashTier4", "Pass", 49, "×4 Cash" },
		{ "CashTier64", "Pass", 799, "×64 Cash" },
		{ "VIP", "Pass", 249, "VIP" },
		{ "AutoCollect", "Pass", 99, "Auto Collect" },
		{ "ExtraStands", "Pass", 349, "+4 Displays" },
		{ "TrainingTier64", "Pass", 799, "×64 Speed" },
	}
	local expected = {
		{ "Cash10", "Product", 29, "10 Minutes of Cash" },
		{ "Cash720", "Product", 699, "12 Hours of Cash" },
		{ "Speed10", "Product", 19, "10 Minutes of Speed" },
		{ "Speed480", "Product", 399, "8 Hours of Speed" },
		{ "CashX2", "Product", 19, "×2 Cash" },
		{ "SpeedX2", "Product", 19, "×2 Speed" },
		{ "Lock10", "Product", 30, "Lock 10 min" },
	}
	-- Les offres de gamepass existent toujours (reçus et livraison d'un cadeau déjà payé) ; RobuxGiftPasses ne décide que de
	-- la proposition (GiftOfferFor, demande).
	for _, row in passes do
		table.insert(expected, row)
	end
	for _, key in { "DoubleCash", "DoubleTraining", "DoubleSpeed", "VIP", "AutoCollect", "FastOpen", "ExtraStands", "TrainingTier8", "TrainingTier64", "CashTier4", "CashTier64" } do
		check(gifts.ByKey[key] ~= nil, `{key} : offre de gamepass connue`)
	end
	for _, key in { "AutoCollect", "FastOpen", "ExtraStands", "VIP" } do
		check((Mon.GiftOfferFor(key) ~= nil) == (ON and RES), `{key} : GiftOfferFor {if ON and RES then "proposé" else "nil"}`)
	end
	for _, key in { "DoubleCash", "CashTier4", "TrainingTier8" } do
		check((Mon.GiftOfferFor(key) ~= nil) == (ON and RES and TIERS), `{key} (palier) : GiftOfferFor {if ON and RES and TIERS then "proposé" else "nil"}`)
	end
	for _, row in expected do
		local offer = gifts.ByKey[row[1]]
		check(offer ~= nil and offer.Kind == row[2] and offer.Price == row[3] and offer.DisplayName == row[4] and offer.GiftKey == "Gift" .. row[1],
			`{row[1]} : {row[2]}, {row[3]} R$, « {row[4]} » ({tostring(offer and offer.Price)}, {tostring(offer and offer.DisplayName)})`)
		check(offer ~= nil and offer.Product.Key == "Gift" .. row[1] and offer.Product.DisplayName == "Gift: " .. row[4] and offer.Product.Ready == true and offer.Product.Id == offer.Id,
			`{row[1]} : produit cadeau « Gift: {row[4]} »`)
	end
	for _, key in { "ServerLuck2", "ServerLuck4", "ServerLuck8", "ServerCash2", "ServerCash8", "ServerSpeed2", "ServerSpeed8", "Crate", "Crate1", "Luck3", "DoubleLuck", "OpenNow", "StarterPack", "SleepGuards", "Invisible", "HydraulicGloves" } do
		check(gifts.ByKey[key] == nil, `{key} : pas offrable`)
	end
	local ids = `{gifts.ByKey.Cash10.Id},{gifts.ByKey.Cash30.Id},{gifts.ByKey.CashX2.Id}`
	check(ids == (if IDS then "9710,9730,9719" else "0,0,0"), `Ids de la passe : {ids}`)
	local passIds = `{gifts.ByKey.DoubleCash.Id},{gifts.ByKey.CashTier4.Id},{gifts.ByKey.AutoCollect.Id},{gifts.ByKey.FastOpen.Id},{gifts.ByKey.TrainingTier8.Id},{gifts.ByKey.ExtraStands.Id},{gifts.ByKey.VIP.Id}`
	check(passIds == (if IDS then "9701,9704,9705,9706,9708,9734,9749" else "0,0,0,0,0,0,0"), `Ids des gamepasses offerts : {passIds}`)
	check(gifts.ByKey.Cash720.Id == 0 and gifts.ByKey.Lock10.Id == 0, "offre sans produit créé : Id 0")
	check((Mon.GiftOfferFor("Cash10") ~= nil) == ON, `GiftOfferFor(Cash10) {if ON then "proposé" else "nil"}`)
	check(Mon.GiftOfferFor("CashTier64") == nil and Mon.GiftOfferFor("Cash720") == nil and Mon.GiftOfferFor("ServerCash2") == nil and Mon.GiftOfferFor("DoubleLuck") == nil and Mon.GiftOfferFor("nimporte") == nil, "GiftOfferFor : nil sans produit créé, pour une offre interdite, pour une clé inconnue")
	local function covered(key, owned)
		return Mon.GiftCovered(key, function(k)
			return owned[k] == true
		end)
	end
	check(covered("DoubleCash", {}) == false and covered("DoubleCash", { DoubleCash = true }) == true, "déjà possédé : la clé elle-même")
	check(covered("DoubleCash", { CashTier8 = true }) == true and covered("CashTier8", { DoubleCash = true }) == false, "échelle Cash : un palier plus haut couvre, un plus bas non")
	check(covered("DoubleSpeed", { TrainingTier16 = true }) == true and covered("TrainingTier16", { DoubleSpeed = true }) == false, "échelle Speed : de même")
	check(covered("AutoCollect", { CashTier64 = true, VIP = true }) == false, "hors échelle : seulement la clé elle-même")
	check(Mon.Gifts.Messages.Received == "%s gifted you %s!", "texte du destinataire : « <Nom> gifted you <offre>! »")
end

if not IDS then
	---------------------------------------------------------------- id0 / test : rien n'est vendable ni lu
	-- Régressions attrapées : fenêtre d'achat ouverte sans produit créé ; DataStore ouverte ou lue pour rien (coût à chaque
	-- arrivée) ; écriture de profil d'une fonction qui ne vend rien ; reçu accepté sur le jeu TEST.
	section("1 sans produit créé")
	local ann = join("Ann", newProfile8(), 6101)
	local bob = join("Bob", newProfile8(), 6102)
	advance(3)
	ask(ann, "Cash10", 6102)
	ask(ann, "CashX2", 6102)
	check(prompts(ann) == 0, "aucune fenêtre d'achat")
	check(mon(ann).GiftIntents == nil, "aucune intention écrite dans le profil")
	advance(700)
	check(#DSS.names == 0 and calls() == 0, `aucune DataStore ouverte ni lue ({#DSS.names}, {calls()})`)
	check(mon(bob).GiftInbox == nil and mon(bob).GiftDone == nil, "aucune écriture dans le profil du destinataire")
	local d = decision(receipt(ann, 9710, "Z-1"))
	check(d == "NotProcessedYet" and DS.Get(ann).Purchases["Z-1"] == nil, `reçu d'un produit inconnu de ce jeu : NotProcessedYet, rien noté ({d})`)
	check(Mon.PurchasesDisabled == (PASS == "test"), `PurchasesDisabled = {tostring(PASS == "test")}`)
	summary(`banc cadeau (passe {PASS})`)
	return
end

local ann = join("Ann", newProfile8(), 6101)
local bob = join("Bob", newProfile8(), 6102)
MARKET.owns[6103] = { [passId("DoubleCash")] = true }
MARKET.owns[6104] = { [passId("CashTier8")] = true }
local cy = join("Cy", newProfile8(), 6103)
local dee = join("Dee", newProfile8(), 6104)
advance(4)

if not ON then
	---------------------------------------------------------------- off : interrupteur coupé, produits créés
	-- Régressions attrapées : fenêtre d'achat ouverte interrupteur coupé ; à l'inverse, cadeau déjà payé perdu parce que
	-- l'interrupteur a été coupé entre l'achat et le reçu, ou entre le reçu et le retour du destinataire.
	section("1 coupé : aucune fenêtre, cadeaux payés livrés")
	ask(ann, "Cash10", 6102)
	check(prompts(ann) == 0 and mon(ann).GiftIntents == nil, "demande ignorée : ni fenêtre ni intention")
	-- Intention d'avant la coupure (écrite à la main, comme laissée par un serveur allumé) : le reçu est livré.
	mon(ann).GiftIntents = { GiftCash10 = { To = 6102, Name = "Bob", At = 5 } }
	local c0 = cash(bob)
	local d = decision(receipt(ann, 9710, "O-1"))
	advance(2)
	check(d == "PurchaseGranted", `reçu payé avant la coupure : PurchaseGranted ({d})`)
	check(cash(bob) - c0 == 500, `Bob reçoit 10 min à 50 $/min = 500 $ ({cash(bob) - c0})`)
	check(mon(bob).GiftDone["O-1"] ~= nil and #queueOf(6102) == 0, "noté reçu, DataStore vidée")
	-- Cadeau gardé par un autre serveur pour Eve (CADEAU_QUEUE du run.sh) : donné à son arrivée.
	local eve = join("Eve", newProfile8(), 6105)
	local e0 = cash(eve)
	advance(12)
	check(cash(eve) - e0 == 1500, `Eve reçoit à son arrivée 30 min = 1 500 $ ({cash(eve) - e0})`)
	check(count(eve, "Zed gifted you 30 Minutes of Cash!") == 1, "message du destinataire")
	check(MS.HasPass(eve, "CashTier4") == true and MS.GetIncomeMultiplier(eve) == 4, `Eve reçoit aussi le gamepass ×4 Cash gardé pour elle ({MS.GetIncomeMultiplier(eve)})`)
	advance(700)
	check(cash(eve) - e0 == 1500 and #queueOf(6105) == 0, "une seule fois, DataStore vidée")
	summary(`banc cadeau (passe {PASS})`)
	return
end

if PASS == "memoire" or PASS == "sansacces" then
	---------------------------------------------------------------- profils pas sauvegardés
	-- Régressions attrapées : cadeau acheté dans un Play de Studio jamais livré (« on hold ») ; à l'inverse, vrai serveur dont la
	-- DataStore est en panne qui accepte des Robux avec un cadeau gardé seulement en mémoire.
	section(if PASS == "memoire" then "1 Studio sans accès aux sauvegardes" else "1 vrai serveur sans accès aux sauvegardes")
	DSS.fail = true
	ask(ann, "Cash10", 6102)
	check(prompts(ann, 9710) == 1, "fenêtre d'achat ouverte")
	finished(ann, 9710, true)
	local b0 = cash(bob)
	local d = decision(receipt(ann, 9710, "M-1"))
	advance(5)
	if PASS == "memoire" then
		check(d == "PurchaseGranted" and cash(bob) - b0 == 500, `Bob reçoit 500 $ ({d}, {cash(bob) - b0})`)
		check(count(bob, "Ann gifted you 10 Minutes of Cash!") == 1, "Bob est prévenu")
		check(#DSS.names == 0 and calls() == 0, `aucune vraie DataStore ouverte ({#DSS.names}, {calls()})`)
		local again = decision(receipt(ann, 9710, "M-1"))
		advance(400)
		check(again == "PurchaseGranted" and cash(bob) - b0 == 500, `même reçu rappelé : rien de plus ({cash(bob) - b0})`)
	else
		check(d == "NotProcessedYet" and cash(bob) == b0, `rien donné, reçu laissé à Roblox ({d}, {cash(bob) - b0})`)
		check(DS.Get(ann).Purchases["M-1"] == nil, "rien noté chez l'acheteuse")
		check(calls() > 0, "la vraie DataStore a été essayée")
	end
	summary(`banc cadeau (passe {PASS})`)
	return
end

---------------------------------------------------------------- 1. produit offert à un joueur présent
-- Régressions attrapées : effet donné à l'acheteur au lieu du destinataire ; donné deux fois (reçu rappelé) ; Robux acceptés
-- avant que le cadeau soit gardé ; intention pas retirée (le cadeau suivant part au même joueur) ; messages absents.
section("1 produit offert (présent)")
do
	-- L-972 : TOP ROBUX WEEK compte le cadeau à l'acheteuse, une fois par reçu (vraie MonetizationService.WeeklyRobux enveloppée).
	local weekly = {}
	local realWeekly = MS.WeeklyRobux
	MS.WeeklyRobux = function(player, source)
		table.insert(weekly, { player = player, source = source })
		return realWeekly(player, source)
	end
	ask(ann, "Cash10", 6102)
	check(prompts(ann, 9710) == 1 and prompts(ann) == 1, `une fenêtre d'achat du produit cadeau 9710 pour Ann ({prompts(ann, 9710)})`)
	check(prompts(bob) == 0, "aucune fenêtre chez le destinataire")
	local intent = (mon(ann).GiftIntents or {}).GiftCash10
	check(intent ~= nil and intent.To == 6102, "intention notée dans le profil de l'acheteur (GiftCash10 → 6102)")
	advance(1)
	check((savedMon(6101).GiftIntents or {}).GiftCash10 ~= nil, "intention sauvegardée avant le reçu")
	local a0, b0 = cash(ann), cash(bob)
	finished(ann, 9710, true)
	local d = decision(receipt(ann, 9710, "G-1"))
	advance(2)
	check(d == "PurchaseGranted", `reçu : PurchaseGranted ({d})`)
	check(cash(bob) - b0 == 500, `Bob reçoit 10 min à 50 $/min = 500 $ ({cash(bob) - b0})`)
	check(cash(ann) == a0, `Ann ne reçoit rien ({cash(ann) - a0})`)
	check(DS.Get(ann).Purchases["G-1"] ~= nil and (SAVED.Player_6101.Purchases or {})["G-1"] ~= nil, "PurchaseId noté et sauvegardé chez l'acheteur")
	check(mon(ann).GiftIntents.GiftCash10 == nil, "intention retirée")
	local sent = (mon(ann).GiftSent or {})["G-1"]
	check(sent ~= nil and sent.To == 6102 and sent.Key == "Cash10", "reçu lié à son destinataire (GiftSent)")
	check(mon(bob).GiftDone["G-1"] ~= nil and size(mon(bob).GiftInbox) == 0, "destinataire : noté donné (GiftDone), plus rien en attente")
	check((savedMon(6102).GiftDone or {})["G-1"] ~= nil, "GiftDone sauvegardé chez le destinataire")
	check(#queueOf(6102) == 0, `DataStore des cadeaux vidée après la sauvegarde ({#queueOf(6102)})`)
	check(count(bob, "Ann gifted you 10 Minutes of Cash!") == 1, "destinataire : « Ann gifted you 10 Minutes of Cash! » une fois")
	check(count(cy, "Ann gifted 10 Minutes of Cash to Bob!") == 1, "annonce au serveur une fois")
	check(count(ann, "Your gift 10 Minutes of Cash is on its way to Bob!") == 1, "acheteur prévenu une fois")
	-- Même reçu rappelé : rien de plus, nulle part.
	local d2 = decision(receipt(ann, 9710, "G-1"))
	advance(400)
	check(d2 == "PurchaseGranted" and cash(bob) - b0 == 500 and cash(ann) == a0, `même reçu rappelé : rien de plus ({d2}, {cash(bob) - b0})`)
	check(count(bob, "Ann gifted you 10 Minutes of Cash!") == 1 and #queueOf(6102) == 0, "ni message ni cadeau en double")
	check(#weekly == 1 and weekly[1].player == ann, `classement de la semaine : une seule fois, pour l'acheteuse ({#weekly})`)
	check(#weekly == 1 and weekly[1].source.product == nil and weekly[1].source.Price == 29, `au prix de l'offre, 29 R$ ({#weekly == 1 and weekly[1].source.Price})`)
	MS.WeeklyRobux = realWeekly
	-- La DataStore ramène le même cadeau (écriture rejouée après la réception) : jamais redonné, puis retiré.
	DSS.data.GiftInbox.Player_6102 = { { Id = "G-1", Key = "Cash10", From = 6101, FromName = "Ann", At = 1 } }
	advance(400)
	check(cash(bob) - b0 == 500, `cadeau revenu dans la DataStore : pas redonné ({cash(bob) - b0})`)
	check(#queueOf(6102) == 0, "et retiré de la DataStore")
	-- Achat ordinaire du même pack par Ann : pour elle, pas pour Bob.
	local a1, b1 = cash(ann), cash(bob)
	local dn = decision(receipt(ann, Mon.ProductByKey.Cash10.Id, "N-1"))
	advance(1)
	check(dn == "PurchaseGranted" and cash(ann) - a1 == 500 and cash(bob) == b1, `achat ordinaire : 500 $ pour l'acheteuse, rien pour Bob ({cash(ann) - a1}, {cash(bob) - b1})`)
end

---------------------------------------------------------------- 2. gamepass offert : pour toujours, vu par toutes les lectures
-- Régressions attrapées : gamepass offert perdu quand Roblox répond « pas possédé » (à l'arrivée ou au retour) ; effet absent
-- (accroche des revenus, attribut du client, cache) ; donné à l'acheteur ; redonné ; pas sauvegardé.
section("2 gamepass offert")
if not (RES and TIERS) then
	-- RobuxGiftPasses coupé (aucun gamepass) ou RobuxGiftTiers coupé (aucun palier d'échelle) : demande ignorée (ni fenêtre,
	-- ni intention).
	local promptsBefore = prompts(ann)
	for _, key in (if RES then { "DoubleCash", "CashTier4", "TrainingTier8", "DoubleSpeed", "DoubleTraining", "CashTier64" } else { "DoubleCash", "AutoCollect", "VIP" }) do
		ask(ann, key, 6102)
	end
	check(prompts(ann) == promptsBefore and prompts(ann, 9701) == 0 and prompts(ann, 9704) == 0 and prompts(ann, 9708) == 0, `{if RES then "palier d'une échelle" else "gamepass"} : aucune fenêtre d'achat ({prompts(ann) - promptsBefore})`)
	check(mon(ann).GiftIntents == nil or next(mon(ann).GiftIntents) == nil, "aucune intention")
	local d = decision(receipt(ann, 9701, "R-1"))
	check(d == "NotProcessedYet" and DS.Get(ann).Purchases["R-1"] == nil and MS.HasPass(bob, "DoubleCash") == false, `reçu d'un produit cadeau de gamepass sans demande : rien noté, rien donné ({d})`)
	-- Retour arrière (interrupteur recoupé après une vente) : un cadeau de gamepass déjà payé reste reçu et livré.
	-- Intention d'avant la coupure (écrite à la main) : le reçu est accepté et Bob reçoit ×2 Cash.
	mon(ann).GiftIntents = { GiftDoubleCash = { To = 6102, Name = "Bob", At = 5 } }
	local d2 = decision(receipt(ann, 9701, "R-2"))
	advance(2)
	check(d2 == "PurchaseGranted" and MS.HasPass(bob, "DoubleCash") == true and MS.GetIncomeMultiplier(bob) == 2, `gamepass payé avant la coupure : livré ({d2}, ×{MS.GetIncomeMultiplier(bob)})`)
	-- Cadeau de gamepass gardé dans la DataStore par un autre serveur (CADEAU_QUEUE du run.sh) : livré à l'arrivée.
	local eve = join("Eve", newProfile8(), 6105)
	advance(12)
	check(MS.HasPass(eve, "CashTier4") == true and eve:GetAttribute("PassCashTier4") == true and MS.GetIncomeMultiplier(eve) == 4, `gamepass gardé dans la DataStore : livré à l'arrivée (×{MS.GetIncomeMultiplier(eve)})`)
	check(#queueOf(6105) == 0 and size(mon(eve).GiftInbox) == 0, "DataStore vidée, rien resté en attente")
else
	check(MS.HasPass(bob, "DoubleCash") == false and bob:GetAttribute("PassDoubleCash") == nil, "départ : Bob n'a pas ×2 Cash")
	check(MS.GetIncomeMultiplier(bob) == 1, `départ : revenus ×1 ({MS.GetIncomeMultiplier(bob)})`)
	ask(ann, "DoubleCash", 6102)
	check(prompts(ann, 9701) == 1, "fenêtre d'achat du produit cadeau 9701")
	finished(ann, 9701, true)
	local d = decision(receipt(ann, 9701, "G-2"))
	advance(2)
	check(d == "PurchaseGranted", `reçu : PurchaseGranted ({d})`)
	check(MS.HasPass(bob, "DoubleCash") == true, "HasPass(Bob, DoubleCash)")
	check(bob:GetAttribute("PassDoubleCash") == true, "attribut PassDoubleCash du destinataire (boutique : « Owned »)")
	check(MS.GetIncomeMultiplier(bob) == 2, `accroche des revenus : ×2 ({MS.GetIncomeMultiplier(bob)})`)
	check(mon(bob).GiftedPasses.DoubleCash == true and (savedMon(6102).GiftedPasses or {}).DoubleCash == true, "GiftedPasses écrit et sauvegardé dans SON profil")
	check(MS.HasPass(ann, "DoubleCash") == false and MS.GetIncomeMultiplier(ann) == 1 and mon(ann).GiftedPasses == nil, "l'acheteuse n'a rien reçu")
	check(count(bob, "Ann gifted you ×2 Cash!") == 1 and count(dee, "Ann gifted ×2 Cash to Bob!") == 1, "message et annonce")
	local d2 = decision(receipt(ann, 9701, "G-2"))
	check(d2 == "PurchaseGranted" and count(bob, "Ann gifted you ×2 Cash!") == 1, "même reçu rappelé : rien de plus")
	-- Roblox répète « pas possédé » (il ne connaît pas ce cadeau) : départ, retour, nouvelle réponse.
	leave(bob)
	check((savedMon(6102).GiftedPasses or {}).DoubleCash == true, "gardé dans la sauvegarde de départ")
	bob = join("Bob", nil, 6102)
	check(MS.HasPass(bob, "DoubleCash") == true, "retour, avant la réponse de Roblox : possédé")
	advance(5)
	local asked = false
	for _, call in MARKET.ownsCalls do
		if call.userId == 6102 and call.passId == passId("DoubleCash") and call.ok and call.t > 1004 then
			asked = true
		end
	end
	check(asked, "Roblox a répondu « pas possédé » au retour")
	check(MS.HasPass(bob, "DoubleCash") == true and bob:GetAttribute("PassDoubleCash") == true and MS.GetIncomeMultiplier(bob) == 2, `après la réponse de Roblox : toujours possédé, ×2 ({MS.GetIncomeMultiplier(bob)})`)
	check(count(bob, "Ann gifted you ×2 Cash!") == 0, "pas de nouveau message au retour (joueur neuf du banc : compteur à 0)")
end

---------------------------------------------------------------- 3. refus avant la fenêtre d'achat
-- Régressions attrapées : cadeau payé pour rien (destinataire qui a déjà le gamepass, ou un palier plus haut) ; cadeau à
-- soi-même ; offre interdite (boost du serveur, caisse, chance) ; client menteur (clé inconnue, joueur absent, types faux).
section("3 refus")
do
	local before = prompts(ann)
	if RES and TIERS then
		ask(ann, "DoubleCash", 6103)
		check(prompts(ann) == before and count(ann, "Cy already owns ×2 Cash.") == 1, "Cy possède déjà ×2 Cash (Roblox) : refus et message")
		ask(ann, "DoubleCash", 6102)
		check(prompts(ann) == before and count(ann, "Bob already owns ×2 Cash.") == 1, "Bob l'a déjà reçu en cadeau : refus")
		ask(ann, "CashTier4", 6104)
		check(prompts(ann) == before and count(ann, "Dee already owns ×8 Cash.") == 1 and count(ann, "Dee already owns ×4 Cash.") == 0, "Dee possède ×8 Cash : ×4 refusé, le message nomme ce qu'elle possède (×8 Cash)")
		ask(ann, "DoubleCash", 6101)
		check(prompts(ann) == before and count(ann, "You can't gift yourself.") == 1, "soi-même (gamepass) : refus")
	end
	local selfBefore = count(ann, "You can't gift yourself.")
	ask(ann, "Cash10", 6101)
	check(prompts(ann) == before and count(ann, "You can't gift yourself.") == selfBefore + 1, "soi-même : refus")
	for _, key in { "ServerCash2", "ServerSpeed8", "ServerLuck2", "Crate1", "Crate", "Luck3", "DoubleLuck", "OpenNow", "StarterPack", "GiftCash10", "nimporte", "CashTier64", "Cash720" } do
		ask(ann, key, 6102)
	end
	check(prompts(ann) == before, `offres interdites, inconnues ou pas créées : aucune fenêtre ({prompts(ann) - before})`)
	ask(ann, "Cash10", 999999)
	check(prompts(ann) == before and count(ann, "This player left the server.") == 1, "destinataire absent du serveur : refus")
	-- Types faux : arrêtés par Net (forme des arguments), aucune erreur, aucune fenêtre.
	fireAs(ann, "GiftPrompt", 9710, 6102)
	flush()
	advance(1.1)
	fireAs(ann, "GiftPrompt", "Cash10", "6102")
	flush()
	advance(1.1)
	fireAs(ann, "GiftPrompt", "Cash10", 6102.5)
	flush()
	advance(1.1)
	fireAs(ann, "GiftPrompt", "Cash10", -3)
	flush()
	advance(1.1)
	fireAs(ann, "GiftPrompt", "Cash10")
	flush()
	advance(1.1)
	check(prompts(ann) == before, "arguments mal formés : aucune fenêtre")
	check(mon(ann).GiftIntents == nil or next(mon(ann).GiftIntents) == nil, "aucune intention laissée par un refus")
	-- Reçu d'un produit cadeau sans intention (jamais demandé au serveur) : rien donné, rien noté.
	local c0, a0 = cash(cy), cash(ann)
	local heldBefore = count(ann, "Your gift is on hold. It will be delivered shortly.")
	local d = decision(receipt(ann, 9730, "G-X"))
	advance(2)
	check(d == "NotProcessedYet", `reçu sans destinataire connu : NotProcessedYet ({d})`)
	check(DS.Get(ann).Purchases["G-X"] == nil and cash(cy) == c0 and cash(ann) == a0 and #queueOf(6103) == 0, "rien noté, rien donné à personne")
	check(count(ann, "Your gift is on hold. It will be delivered shortly.") == heldBefore + 1, "acheteur prévenu")
end

---------------------------------------------------------------- 4. une fenêtre à la fois, fenêtre fermée sans achat
-- Régressions attrapées : deux fenêtres (deux intentions : un reçu au mauvais joueur) ; intention gardée après un abandon ;
-- acheteur bloqué après un abandon ; deux acheteurs payant le même gamepass pour le même joueur.
section("4 fenêtres")
do
	local before = prompts(ann)
	ask(ann, "Cash30", 6103)
	check(prompts(ann, 9730) == 1 and prompts(ann) == before + 1, "fenêtre ouverte (30 min de Cash pour Cy)")
	ask(ann, "CashX2", 6104)
	check(prompts(ann) == before + 1 and count(ann, "A gift purchase is already open.") == 1, "2e demande pendant la fenêtre : refus")
	check(mon(ann).GiftIntents.GiftCashX2 == nil and mon(ann).GiftIntents.GiftCash30.To == 6103, "une seule intention, la première")
	finished(ann, 9730, false)
	check(mon(ann).GiftIntents.GiftCash30 == nil, "fenêtre fermée sans achat : intention retirée")
	ask(ann, "CashX2", 6104)
	check(prompts(ann, 9719) == 1, "nouvelle demande acceptée après l'abandon")
	finished(ann, 9719, true)
	local d = decision(receipt(ann, 9719, "G-4"))
	advance(2)
	check(d == "PurchaseGranted", `×2 Cash 30 min offert à Dee : PurchaseGranted ({d})`)
	local untilAt = dee:GetAttribute("CashX2Until")
	-- Horloge du banc (now()) : os.time() du faux Roblox ; le reçu a été traité il y a 2 à 4 s.
	check(type(untilAt) == "number" and untilAt - now() >= 1795 and untilAt - now() <= 1800, `Dee : ×2 Cash pendant 30 min ({tostring(untilAt and untilAt - now())} s)`)
	check(ann:GetAttribute("CashX2Until") == nil, "pas l'acheteuse")
	if RES then
		-- Deux acheteurs, même gamepass, même destinataire : le second est refusé tant que la fenêtre du premier est ouverte.
		ask(ann, "AutoCollect", 6103)
		check(prompts(ann, 9705) == 1, "Ann : fenêtre Auto Collect pour Cy")
		ask(dee, "AutoCollect", 6103)
		check(prompts(dee) == 0 and count(dee, "Cy already owns Auto Collect.") == 1, "Dee : refusée (cadeau déjà en cours pour Cy)")
		finished(ann, 9705, false)
		ask(dee, "AutoCollect", 6103)
		check(prompts(dee, 9705) == 1, "Dee : acceptée après l'abandon d'Ann")
		finished(dee, 9705, false)
		-- Ann paie ; pendant l'écriture de son cadeau (yield de la DataStore, cadeau pas encore dans le profil de Cy), Dee
		-- demande le même gamepass pour Cy : refusée (sinon ses Robux seraient perdus).
		ask(ann, "AutoCollect", 6103)
		finished(ann, 9705, true)
		local deeBefore, ownedBefore = prompts(dee), count(dee, "Cy already owns Auto Collect.")
		local paid = receipt(ann, 9705, "G-F")
		check(not paid.done and (mon(cy).GiftInbox or {})["G-F"] == nil and MS.HasPass(cy, "AutoCollect") == false, "reçu d'Ann en cours d'écriture : Cy n'a encore rien")
		fireAs(dee, "GiftPrompt", "AutoCollect", 6103)
		flush()
		check(prompts(dee) == deeBefore and count(dee, "Cy already owns Auto Collect.") == ownedBefore + 1, "Dee pendant l'écriture : refusée, « already owns »")
		check(decision(paid) == "PurchaseGranted", "reçu d'Ann accepté")
		advance(2)
		check(MS.HasPass(cy, "AutoCollect") == true and serverModule("DisplayService").HasAutoCollect(cy) == true, "Cy a reçu Auto Collect")
		ask(dee, "AutoCollect", 6103)
		check(prompts(dee) == deeBefore, "Dee après la réception : toujours refusée (possédé)")
		-- Même gamepass déjà gardé pour Bob dans la DataStore (payé sur un autre serveur, pas encore relu ici) : refusé.
		DSS.data.GiftInbox.Player_6102 = { { Id = "W-1", Key = "FastOpen", From = 7000, FromName = "Zed", At = 2 } }
		local annBefore = prompts(ann)
		ask(ann, "FastOpen", 6102)
		check(prompts(ann) == annBefore and count(ann, "Bob already owns Quick Lock.") + count(ann, "Bob already owns Long Lock.") == 1, "cadeau du même gamepass en attente dans la DataStore : refus avant la fenêtre")
		advance(320)
		check(MS.HasPass(bob, "FastOpen") == true and #queueOf(6102) == 0, "puis Bob le reçoit à la relecture")
		-- Deux acheteurs au même instant (les deux demandes partent avant toute réponse de la DataStore) : une seule fenêtre.
		advance(1.1)
		local annP, deeP, deeOwned = prompts(ann, 9734), prompts(dee, 9734), count(dee, "Cy already owns +4 Displays.")
		fireAs(ann, "GiftPrompt", "ExtraStands", 6103)
		fireAs(dee, "GiftPrompt", "ExtraStands", 6103)
		check(prompts(ann, 9734) == annP and prompts(dee, 9734) == deeP, "les deux demandes attendent la DataStore : aucune fenêtre encore")
		advance(1.1)
		check(prompts(ann, 9734) + prompts(dee, 9734) == annP + deeP + 1, `même gamepass, même destinataire, même instant : une seule fenêtre ({prompts(ann, 9734) - annP} + {prompts(dee, 9734) - deeP})`)
		check(prompts(ann, 9734) == annP + 1 and count(dee, "Cy already owns +4 Displays.") == deeOwned + 1, "la première (Ann) a la fenêtre, Dee lit « already owns »")
		finished(ann, 9734, false)
		-- DataStore illisible : aucune fenêtre pour un gamepass (on ne sait pas si le même cadeau attend déjà).
		DSS.fail = true
		local notNow = count(ann, "Cy can't receive +4 Displays right now.")
		fireAs(ann, "GiftPrompt", "ExtraStands", 6103)
		flush()
		advance(5)
		check(prompts(ann, 9734) == annP + 1 and count(ann, "Cy can't receive +4 Displays right now.") == notNow + 1, "DataStore en panne : aucune fenêtre pour un gamepass, acheteur prévenu avec le nom du joueur")
		DSS.fail = false
		-- Écriture du cadeau ratée : le gamepass n'est plus « en route », une nouvelle demande est acceptée.
		ask(ann, "ExtraStands", 6103)
		check(prompts(ann, 9734) == annP + 2, "DataStore revenue : fenêtre ouverte")
		finished(ann, 9734, true)
		DSS.fail = true
		local failed = decision(receipt(ann, 9734, "G-W"))
		DSS.fail = false
		check(failed == "NotProcessedYet" and DS.Get(ann).Purchases["G-W"] == nil, `écriture ratée : NotProcessedYet, rien noté ({failed})`)
		ask(dee, "ExtraStands", 6103)
		check(prompts(dee, 9734) == deeP + 1, "après l'échec d'écriture : nouvelle demande acceptée (plus rien en route)")
		finished(dee, 9734, false)
		local again = decision(receipt(ann, 9734, "G-W"))
		advance(2)
		check(again == "PurchaseGranted" and MS.HasPass(cy, "ExtraStands") == true, `reçu d'Ann rappelé : Cy reçoit +4 Displays ({again})`)
	end
	-- Fenêtre jamais fermée (signal perdu) : oubliée après 120 s.
	ask(ann, "Cash30", 6103)
	ask(ann, "Cash10", 6103)
	check(prompts(ann, 9710) == 1, "fenêtre sans réponse : demande suivante refusée")
	advance(125)
	ask(ann, "Cash10", 6103)
	check(prompts(ann, 9710) == 2, "après 120 s sans réponse : demande acceptée")
	finished(ann, 9710, false)
end

---------------------------------------------------------------- 5. destinataire parti pendant l'achat, puis revenu
-- Régressions attrapées : cadeau perdu quand le destinataire quitte avant le reçu ; Robux refusés pour toujours ; cadeau
-- donné deux fois au retour (arrivée + relecture) ; DataStore jamais vidée.
section("5 destinataire parti puis revenu")
do
	ask(ann, "Cash30", 6103)
	finished(ann, 9730, true)
	leave(cy)
	local savedCash = SAVED.Player_6103.Cash
	local d = decision(receipt(ann, 9730, "G-5"))
	advance(2)
	check(d == "PurchaseGranted", `destinataire parti : PurchaseGranted ({d})`)
	local queue = queueOf(6103)
	check(#queue == 1 and queue[1].Id == "G-5" and queue[1].Key == "Cash30" and queue[1].From == 6101 and queue[1].FromName == "Ann", "cadeau gardé dans la DataStore, clé du destinataire")
	check(SAVED.Player_6103.Cash == savedCash, "profil du destinataire absent : pas touché")
	check(count(ann, "Your gift 30 Minutes of Cash is on its way to Cy!") == 1, "acheteuse prévenue")
	advance(700)
	check(#queueOf(6103) == 1, "toujours gardé tant qu'il n'est pas revenu")
	cy = join("Cy", nil, 6103)
	local c0 = cash(cy)
	advance(12)
	check(cash(cy) - c0 == 1500, `au retour : 30 min à 50 $/min = 1 500 $ ({cash(cy) - c0})`)
	check(count(cy, "Ann gifted you 30 Minutes of Cash!") == 1, "message au retour")
	check(mon(cy).GiftDone["G-5"] ~= nil and #queueOf(6103) == 0, "noté donné, DataStore vidée")
	advance(700)
	check(cash(cy) - c0 == 1500, `relectures suivantes : une seule fois ({cash(cy) - c0})`)
	leave(cy)
	cy = join("Cy", nil, 6103)
	local c1 = cash(cy)
	advance(400)
	check(cash(cy) == c1, "nouveau retour : rien de plus")
	local d2 = decision(receipt(ann, 9730, "G-5"))
	advance(400)
	check(d2 == "PurchaseGranted" and cash(cy) == c1 and #queueOf(6103) == 0, "reçu rappelé après coup : rien de plus")
	if RES and TIERS then
		-- Gamepass offert à un joueur parti : possédé à son retour, pour toujours.
		ask(ann, "CashTier4", 6103)
		finished(ann, 9704, true)
		leave(cy)
		local d3 = decision(receipt(ann, 9704, "G-6"))
		check(d3 == "PurchaseGranted" and #queueOf(6103) == 1, `gamepass, destinataire parti : gardé ({d3})`)
		cy = join("Cy", nil, 6103)
		advance(12)
		check(MS.HasPass(cy, "CashTier4") == true and cy:GetAttribute("PassCashTier4") == true and MS.GetIncomeMultiplier(cy) == 4, `au retour : ×4 Cash possédé, revenus ×4 ({MS.GetIncomeMultiplier(cy)})`)
		check(#queueOf(6103) == 0 and (savedMon(6103).GiftedPasses or {}).CashTier4 == true, "DataStore vidée, GiftedPasses sauvegardé")
	end
end

---------------------------------------------------------------- 6. DataStore en panne : rien accepté, rien perdu
-- Régressions attrapées : Robux acceptés alors que le cadeau n'est gardé nulle part ; reçu lié à un autre destinataire au
-- rappel (intention consommée puis perdue) ; cadeau donné deux fois une fois la panne finie.
section("6 DataStore en panne")
do
	ask(ann, "Cash10", 6104)
	finished(ann, 9710, true)
	DSS.fail = true
	local d0 = cash(dee)
	local d = decision(receipt(ann, 9710, "G-7"))
	check(d == "NotProcessedYet", `écriture impossible : NotProcessedYet ({d})`)
	check(DS.Get(ann).Purchases["G-7"] == nil and cash(dee) == d0, "rien noté chez l'acheteuse, rien donné")
	check((mon(ann).GiftSent or {})["G-7"] ~= nil and mon(ann).GiftSent["G-7"].To == 6104, "reçu lié à Dee malgré la panne")
	-- Entre-temps Ann offre la même offre à Bob : le reçu en panne reste pour Dee.
	DSS.fail = false
	ask(ann, "Cash10", 6102)
	finished(ann, 9710, true)
	local b0 = cash(bob)
	local dBob = decision(receipt(ann, 9710, "G-8"))
	advance(2)
	check(dBob == "PurchaseGranted" and cash(bob) - b0 == 500 and cash(dee) == d0, `nouveau cadeau pour Bob : 500 $ à Bob seul ({cash(bob) - b0}, {cash(dee) - d0})`)
	local dRetry = decision(receipt(ann, 9710, "G-7"))
	advance(2)
	check(dRetry == "PurchaseGranted" and cash(dee) - d0 == 500 and cash(bob) - b0 == 500, `reçu rappelé après la panne : 500 $ à Dee, une fois ({dRetry}, {cash(dee) - d0})`)
	-- Lecture en panne à l'arrivée d'un cadeau : il reste gardé, donné quand la DataStore répond.
	ask(ann, "Cash10", 6102)
	finished(ann, 9710, true)
	leave(bob)
	local dGone = decision(receipt(ann, 9710, "G-9"))
	check(dGone == "PurchaseGranted" and #queueOf(6102) == 1, "Bob parti : cadeau gardé")
	DSS.fail = true
	bob = join("Bob", nil, 6102)
	local b1 = cash(bob)
	advance(20)
	check(cash(bob) == b1 and #queueOf(6102) == 1, "lecture en panne : rien donné, rien perdu")
	DSS.fail = false
	advance(320)
	check(cash(bob) - b1 == 500 and #queueOf(6102) == 0, `DataStore revenue : 500 $, une fois ({cash(bob) - b1})`)
end

---------------------------------------------------------------- 7. don en erreur chez le destinataire : gardé, refait une fois
-- Régressions attrapées : cadeau payé perdu quand le don lève une erreur ; cadeau retiré de la DataStore avant d'être dans le
-- profil ; don refait deux fois.
section("7 don en erreur")
do
	local DispS = serverModule("DisplayService")
	ask(ann, "Cash10", 6104)
	finished(ann, 9710, true)
	local d0 = cash(dee)
	local realAdd = DS.AddCash
	DS.AddCash = function()
		return nil
	end
	local d = decision(receipt(ann, 9710, "G-10"))
	advance(2)
	DS.AddCash = realAdd
	check(d == "PurchaseGranted", `don en erreur chez le destinataire : reçu accepté, le cadeau est gardé ({d})`)
	local inbox = mon(dee).GiftInbox or {}
	-- 1 essai, ou 2 si une relecture périodique tombe pendant la panne (selon l'instant du banc) ; jamais au plafond de 5.
	check(inbox["G-10"] ~= nil and (inbox["G-10"].Tries == 1 or inbox["G-10"].Tries == 2) and (mon(dee).GiftDone or {})["G-10"] == nil, `gardé dans GiftInbox du profil ({tostring(inbox["G-10"] and inbox["G-10"].Tries)} essai(s)), pas noté donné`)
	check(cash(dee) == d0, "rien versé")
	check((savedMon(6104).GiftInbox or {})["G-10"] ~= nil and #queueOf(6104) == 0, "sauvegardé dans le profil, puis retiré de la DataStore")
	advance(320)
	check(cash(dee) - d0 == 500 and (mon(dee).GiftDone or {})["G-10"] ~= nil and size(mon(dee).GiftInbox) == 0, `refait à la relecture suivante : 500 $ ({cash(dee) - d0})`)
	advance(700)
	check(cash(dee) - d0 == 500, `une seule fois ({cash(dee) - d0})`)
	local _ = DispS
end

---------------------------------------------------------------- 8. effets d'un gamepass offert, lecteur par lecteur
-- Régressions attrapées : gamepass offert « possédé » sur la carte mais sans effet dans un des services qui le lisent (bonus
-- et gains du VIP, encaissement automatique, présentoirs en plus, échelle Speed, Quick / Long Lock).
section("8 effets des gamepasses offerts")
if RES then
	local DispS = serverModule("DisplayService")
	local TS = serverModule("TrainingService")
	local fay = join("Fay", newProfile8(), 6106)
	advance(4)
	local n = 0
	local function give(key, id)
		n += 1
		ask(ann, key, 6106)
		check(prompts(ann, id) >= 1, `{key} : fenêtre d'achat du produit cadeau {id}`)
		finished(ann, id, true)
		local d = decision(receipt(ann, id, `E-{n}`))
		advance(2)
		check(d == "PurchaseGranted" and MS.HasPass(fay, key) == true and fay:GetAttribute("Pass" .. key) == true, `{key} offert à Fay : possédé, attribut Pass{key} ({d})`)
	end
	local function near(a, b)
		return type(a) == "number" and math.abs(a - b) < 1e-6
	end
	local bonus0, gain0 = DispS.GetIncomeBonus(fay), TS.GetGainMultiplier(fay, "Treadmill")
	check(DispS.HasAutoCollect(fay) == false and DispS.GetExtraSlots(fay) == 0 and near(gain0, 1), `départ : ni Auto Collect, ni présentoir en plus, gains du tapis ×1 ({tostring(gain0)})`)
	give("AutoCollect", 9705)
	check(DispS.HasAutoCollect(fay) == true, "Auto Collect : DisplayService.HasAutoCollect")
	give("ExtraStands", 9734)
	check(DispS.GetExtraSlots(fay) == 4, `+4 Displays : DisplayService.GetExtraSlots = 4 ({DispS.GetExtraSlots(fay)})`)
	-- Passe « paliers » : ×8 Speed offert d'abord (gains ×8, puis 8 × 1,15 = 9,2 avec le VIP) ; sinon ×1 puis ×1,15.
	local withVip = 1.15
	if TIERS then
		give("TrainingTier8", 9708)
		check(near(TS.GetGainMultiplier(fay, "Treadmill"), 8), `×8 Speed : gains du tapis ×8 ({TS.GetGainMultiplier(fay, "Treadmill")})`)
		withVip = 9.2
	end
	give("VIP", 9749)
	check(near(DispS.GetIncomeBonus(fay) - bonus0, 0.15), `VIP : +15 % de revenus ({DispS.GetIncomeBonus(fay) - bonus0})`)
	check(near(TS.GetGainMultiplier(fay, "Treadmill"), withVip), `VIP : gains du tapis ×1,15 (attendu {withVip} ; {TS.GetGainMultiplier(fay, "Treadmill")})`)
	give("FastOpen", 9706)
	-- Quick / Long Lock : SkillTreeService et UnboxService lisent MonetizationService.HasPass(player, "FastOpen") (vérifié ci-dessus).
	check(DispS.HasAutoCollect(ann) == false and DispS.GetExtraSlots(ann) == 0 and near(TS.GetGainMultiplier(ann, "Treadmill"), 1), "l'acheteuse n'a aucun de ces effets")
	-- Départ, retour, « pas possédé » de Roblox : tous gardés.
	leave(fay)
	fay = join("Fay", nil, 6106)
	advance(6)
	check(DispS.HasAutoCollect(fay) == true and DispS.GetExtraSlots(fay) == 4 and near(TS.GetGainMultiplier(fay, "Treadmill"), withVip) and MS.HasPass(fay, "VIP") and MS.HasPass(fay, "FastOpen"), "au retour, après la réponse de Roblox : tous les effets gardés")
end

-- Régression attrapée : même reçu appelé deux fois pendant l'écriture : cadeau ou Robux de la semaine comptés deux fois.
section("9 deux appels du même reçu en même temps")
do
	local weekly = {}
	local realWeekly = MS.WeeklyRobux
	MS.WeeklyRobux = function(player, source)
		table.insert(weekly, { player = player, source = source })
		return realWeekly(player, source)
	end
	-- Roblox rappelle le même reçu pendant l'écriture de la DataStore : un seul don, un seul compte au classement.
	ask(ann, "Cash10", 6103)
	finished(ann, 9710, true)
	local c1 = cash(cy)
	local first, second = receipt(ann, 9710, "G-1B"), receipt(ann, 9710, "G-1B")
	check(not first.done and not second.done, "les deux appels attendent l'écriture en même temps")
	local dFirst, dSecond = decision(first), decision(second)
	advance(2)
	check(dFirst == "PurchaseGranted" and dSecond == "PurchaseGranted", `deux appels du même reçu : acceptés ({dFirst}, {dSecond})`)
	check(cash(cy) - c1 == 500, `Cy reçoit 500 $ une seule fois ({cash(cy) - c1})`)
	check(#weekly == 1 and weekly[1].player == ann, `classement : un seul compte ({#weekly})`)
	MS.WeeklyRobux = realWeekly
end

summary(`banc cadeau (passe {PASS})`)
