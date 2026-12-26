--!nocheck
-- Banc revenge2212, partie « achat » (L-1002, voir run.sh). Vrais RevengeService, MonetizationService, DataService,
-- DisplayService, Net et Config sur le faux Roblox d'a53. Attentes en littéraux (prix de Cantin, Ids de banc 9919, 9949 et
-- 9999), jamais relues dans Config. Le vol est rejoué ici comme PvPService le dépose (la partie « vol » prouve cet appel).
local PASS = REVENGE_PASS
local ON = PASS == "on" or PASS == "devseul"
-- devseul : Revenge = false, RevengeDev = true dans le jeu DEV : vendu, avec les Ids de ProductIds.Dev. prodseul : les mêmes
-- interrupteurs en PROD, produits créés : rien.
advance(300000, 100000) -- 4e jour UTC du faux Roblox (259200 à 345599), loin de minuit
startServer()
local DS = serverModule("DataService")
local Display = serverModule("DisplayService")
local PvP = serverModule("PvPService")
local Mon = sharedModule("Config/Monetization")

local function copy(v)
	if type(v) ~= "table" then
		return v
	end
	local out = {}
	for k, x in v do
		out[k] = copy(x)
	end
	return out
end
local function text(v) -- sérialisation stable
	if type(v) ~= "table" then
		return tostring(v)
	end
	local keys = {}
	for k in v do
		table.insert(keys, tostring(k))
	end
	table.sort(keys)
	local parts = {}
	for _, k in keys do
		table.insert(parts, k .. "=" .. text(if v[k] ~= nil then v[k] else v[tonumber(k)]))
	end
	return "{" .. table.concat(parts, ",") .. "}"
end
local function rewardsOf(data) -- sans le temps de jeu, qui avance seul
	return text({ data.Rewards.Daily, data.Rewards.Weekly, data.Rewards.Playtime.Claimed })
end
local function sent(name, player)
	return remotes(name, function(e)
		return e.to == player
	end)
end
local function states(player, theftId)
	local out = {}
	for _, e in sent("RevengeState", player) do
		if e.args[1] == theftId then
			table.insert(out, e.args[2])
		end
	end
	return table.concat(out, " ")
end
local function lastState(player, theftId)
	return string.match(states(player, theftId), "(%S+)$")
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
local function said(player, message)
	local n = 0
	for _, e in sent("Notify", player) do
		if e.args[1] == message then
			n += 1
		end
	end
	return n
end
local function decision(entry)
	settle(entry, 20)
	return if entry.decision == nil then "nil" else entry.decision.Name
end
local function revenge(player)
	return DS.Get(player).Monetization.Revenge
end
local function record(player, theftId)
	local r = revenge(player)
	return r and r.Thefts[theftId]
end
local function itemsOf(player, itemId)
	local list = {}
	for uid, item in DS.Get(player).Items do
		if item.Id == itemId then
			table.insert(list, { uid = uid, item = item })
		end
	end
	return list
end
local stolenCount = 0
-- Dépôt d'un vol, comme PvPService : l'objet quitte le profil de la victime, entre dans celui du voleur, AfterSteal, puis la
-- sauvegarde de la victime. Renvoie l'id du vol proposé (nil : rien de proposé), l'envoi et l'objet du voleur.
local function steal(thief, victim, itemId, extra)
	stolenCount += 1
	local before = #sent("RevengeOffer", victim)
	extra = extra or {}
	local entry = { Id = itemId, Source = "PvP", At = 1, Zone = extra.Zone or 1, Mutation = extra.Mutation, Weight = extra.Weight, Odds = extra.Odds, AntiTheft = extra.AntiTheft }
	DS.Get(thief).Items[`s-{stolenCount}`] = entry
	if PvP.AfterSteal then
		pcall(PvP.AfterSteal, thief, victim, entry) -- PvPService protège cet appel de la même façon
	end
	DS.Save(victim)
	advance(0.3)
	local list = sent("RevengeOffer", victim)
	if #list == before then
		return nil, nil, entry
	end
	return list[#list].args[1], list[#list].args, entry
end
local function ask(player, theftId)
	fireAs(player, "RevengeBuy", theftId)
	flush()
	advance(1.1)
end
local function finished(player, id, purchased)
	MarketplaceStub.PromptProductPurchaseFinished:Fire(player.UserId, id, purchased)
	flush()
end
-- Achat entier : demande, fenêtre payée, reçu.
local function buy(player, theftId, productId, purchaseId)
	ask(player, theftId)
	finished(player, productId, true)
	return decision(receipt(player, productId, purchaseId))
end
local LIMIT = "You already bought a copy today after a steal with this player. Come back tomorrow!"

if not ON then
	section(`1 rien de proposé (passe {PASS})`)
	-- Régressions attrapées : interrupteur coupé ou produit pas créé, et pourtant une offre, une fenêtre, une écriture.
	local ann = join("Ann", newProfile8(), 7101)
	local bob = join("Bob", newProfile8(), 7102)
	advance(2)
	if PASS == "depot" then
		local F = sharedModule("Config/Features")
		check(F.Revenge == false and F.RevengeDev == true and F.StealWin == false and F.StealWinDev == true, "dépôt : Revenge et StealWin au DEV seul (Cantin 23/12), rien en PROD")
		check(Mon.Revenge.Ready == true, "dépôt : Ready = true (produits DEV créés le 23/12)")
		local PI = sharedModule("Config/ProductIds")
		for i, price in { 19, 49, 99 } do
			local offer = Mon.Revenge.Offers[i]
			check(offer.Id == ({ 3752449856, 3752449864, 3752449870 })[i] and offer.Price == price and offer.Key == `Revenge{i}` and PI.Dev[`Revenge{i}`] == ({ 3750636395, 3750636455, 3750636463 })[i], `dépôt : palier {i} à {price} R$, produits DEV et PROD créés`)
		end
		check(#Mon.Revenge.Offers == 3, "dépôt : trois paliers")
		local card = Mon.ProductByKey.Revenge
		check(card.Id == 0 and card.Ready == false and string.find(card.Effect, "Teleport", 1, true) == nil, "dépôt : l'ancien « Teleport behind your thief » est remplacé, jamais vendu")
	end
	for _, id in { "Z2_Boussole", "Z4_MontreDiamant", "Z6_PigeonEnOr" } do
		check(steal(bob, ann, id) == nil, `{id} volé : aucune offre`)
	end
	check((#sent("StealWin", bob) > 0) == (PASS == "id0"), "StealWin : suit son propre interrupteur")
	check(revenge(ann) == nil and revenge(bob) == nil, "aucune fiche dans les profils")
	ask(ann, "nimporte")
	check(prompts(ann) == 0 and #sent("RevengeState", ann) == 0, "demande : ni fenêtre ni réponse")
	if PASS == "off" then
		section("2 copie payée avant la coupure : livrée")
		local data = newProfile8()
		data.Monetization.Revenge = { Pairs = {}, Thefts = { ["T-1"] = { Thief = 7102, At = 299000, Tier = 2, Asked = 299500, Seen = 299500, Item = { Id = "Z4_MontreDiamant", Zone = 4, Weight = 12.5 } } } }
		local cy = join("Cy", data, 7103)
		advance(2)
		check(decision(receipt(cy, 9949, "OFF-1")) == "PurchaseGranted", "reçu : PurchaseGranted")
		local got = itemsOf(cy, "Z4_MontreDiamant")
		check(#got == 1 and got[1].item.Weight == 12.5, "la copie est livrée, une fois")
	else
		check(decision(receipt(ann, 9949, "X-1")) == "NotProcessedYet" and DS.Get(ann).Purchases["X-1"] == nil, "reçu d'un produit pas créé : NotProcessedYet, rien noté")
	end
	summary(`banc revenge2212 achat (passe {PASS})`)
	return
end

if PASS == "devseul" then
	section("1 RevengeDev seul, jeu DEV : vendu avec l'Id du DEV")
	local ann = join("Ann", newProfile8(), 7201)
	local bob = join("Bob", newProfile8(), 7202)
	advance(2)
	local id, args = steal(bob, ann, "Z4_MontreDiamant", { Weight = 5 })
	check(id ~= nil and args[6] == 49 and #sent("StealWin", bob) == 1, "offre à 49 R$ et StealWin")
	check(buy(ann, id, 8849, "V-1") == "PurchaseGranted" and prompts(ann, 8849) == 1 and prompts(ann) == 1, "fenêtre et reçu du produit DEV")
	check(#itemsOf(ann, "Z4_MontreDiamant") == 1, "copie livrée")
	summary(`banc revenge2212 achat (passe {PASS})`)
	return
end

---------------------------------------------------------------- 1. prix et offre
section("1 prix par rareté, contenu de l'offre")
do
	local ann = join("Ann", newProfile8(), 6101)
	local bob = join("Bob", newProfile8(), 6102)
	advance(2)
	for _, row in {
		{ "Z2_Boussole", "Common", 19 },
		{ "Z3_LampeALave", "Uncommon", 19 },
		{ "Z2_Kraken", "Rare", 19 },
		{ "Z4_MontreDiamant", "Epic", 49 },
		{ "Z5_OeufDeDragon", "Legendary", 49 },
		{ "Z6_PigeonEnOr", "Mythic", 99 },
		{ "Secret_ToilettesEnOr", "Secret", 99 },
	} do
		check(Items.ById[row[1]].Rarity == row[2], `{row[1]} est {row[2]}`)
		local id, args = steal(bob, ann, row[1])
		check(id ~= nil and args[6] == row[3], `{row[2]} : {row[3]} R$ (lu {tostring(args and args[6])})`)
	end
	check(Mon.RevengeOfferFor("Divine").Price == 99, "Divin : 99 R$")
	check(Mon.RevengeOfferFor("Inconnue") == nil, "rareté inconnue : aucune offre")
	local id, args = steal(bob, ann, "Z2_Boussole", { Mutation = { Size = "Huge", Effect = "Gold" }, Weight = 42.5 })
	check(type(id) == "string" and args[2] == 6102 and args[3] == "Bob" and args[4] == "Z2_Boussole", "offre : voleur (UserId, nom) et objet")
	check(args[7] == 42.5 and args[8] == "Gold", "offre : poids et effet")
	local win = sent("StealWin", bob)
	local last = win[#win].args
	check(last[1] == 6101 and last[2] == "Ann" and last[3] == "Z2_Boussole" and last[4] == args[5] and args[5] > 0, "StealWin au voleur : victime (UserId, nom), objet, même revenu")
	check(#sent("StealWin", ann) == 0 and #sent("RevengeOffer", bob) == 0, "chacun son message")
	leave(ann)
	leave(bob)
end

---------------------------------------------------------------- 2. copie exacte
section("2 copie exacte, une seule fois, rien d'autre")
do
	local data = newProfile8()
	data.Purchases["VIEUX"] = 5
	local ann = join("Ann", data, 6201)
	local bob = join("Bob", newProfile8(), 6202)
	advance(2)
	check(revenge(ann) == nil, "ancien profil : aucun champ Revenge au chargement")
	local id, _, theirs = steal(bob, ann, "Z4_MontreDiamant", { Zone = 4, Mutation = { Size = "Huge", Effect = "Gold" }, Weight = 237.25, Odds = 1234, AntiTheft = true })
	local thiefBefore = text(theirs)
	local annData = DS.Get(ann)
	local before = { index = text(annData.Index), life = annData.Lifetime.Steals, heists = annData.Lifetime.Heists, cash = annData.Cash, speed = annData.Stats.Speed, quests = text(annData.Quests), rewards = rewardsOf(annData) }
	check(prompts(ann) == 0, "aucune fenêtre sans demande")
	ask(ann, id)
	check(prompts(ann, 9949) == 1 and prompts(ann) == 1 and states(ann, id) == "Opened", "une fenêtre, produit à 49 R$")
	finished(ann, 9949, true)
	check(decision(receipt(ann, 9949, "C-1")) == "PurchaseGranted", "PurchaseGranted")
	local got = itemsOf(ann, "Z4_MontreDiamant")
	check(#got == 1, `une copie (lu {#got})`)
	local item = got[1].item
	check(item.Id == "Z4_MontreDiamant" and item.Zone == 4 and item.Weight == 237.25 and item.Odds == 1234, "zone, poids et cote identiques")
	check(item.Mutation ~= nil and item.Mutation.Size == "Huge" and item.Mutation.Effect == "Gold", "mutation identique (taille et effet)")
	check(item.AntiTheft == nil and item.Paid == true, "la copie achetée n'est pas sous antivol, et marquée Paid")
	check(item.Mutation ~= theirs.Mutation and text(theirs) == thiefBefore, "le voleur garde le sien, inchangé")
	local shown = false
	for _, uid in annData.Display do
		shown = shown or uid == got[1].uid
	end
	check(shown and lastState(ann, id) == "Display", "posée sur un présentoir libre, réponse Display")
	check(said(ann, "You got a copy of your Diamond Watch! It's on display in your shop.") == 1, "message de livraison")
	check(decision(receipt(ann, 9949, "C-1")) == "PurchaseGranted" and #itemsOf(ann, "Z4_MontreDiamant") == 1, "reçu rappelé : accepté, rien de plus")
	check(record(ann, id) == nil and revenge(ann).Pairs["6202"] == 3, "fiche retirée, jour noté pour Bob")
	check(decision(receipt(ann, 9949, "C-2")) == "NotProcessedYet" and #itemsOf(ann, "Z4_MontreDiamant") == 1 and annData.Purchases["C-2"] == nil, "autre reçu sans vol : rien donné, rien noté, laissé à Roblox")
	check(text(annData.Index) == before.index and annData.Lifetime.Steals == before.life and annData.Lifetime.Heists == before.heists, "ni Index, ni vol, ni braquage compté")
	check(annData.Stats.Speed == before.speed and annData.Cash == before.cash, `ni Speed, ni argent (lu {annData.Stats.Speed}, {annData.Cash})`)
	check(text(annData.Quests) == before.quests and rewardsOf(annData) == before.rewards, "ni quête, ni récompense")
	check(annData.Purchases["VIEUX"] == 5 and annData.Version == DS.NewData().Version, "le reste du profil est gardé")
	leave(ann)
	leave(bob)
end

---------------------------------------------------------------- 3. sauvegarde avant la fenêtre
section("3 la fiche est sauvegardée avant d'ouvrir la fenêtre")
do
	local ann = join("Ann", newProfile8(), 6301)
	local bob = join("Bob", newProfile8(), 6302)
	advance(2)
	local id = steal(bob, ann, "Z2_Boussole")
	SAVE_DELAY = 3
	ask(ann, id)
	check(prompts(ann) == 0 and states(ann, id) == "", "sauvegarde en cours : pas encore de fenêtre")
	advance(3)
	local kept = SAVED.Player_6301.Monetization.Revenge.Thefts[id]
	check(prompts(ann, 9919) == 1 and kept ~= nil and kept.Asked ~= nil, "fenêtre ouverte, la fiche demandée est déjà dans la sauvegarde")
	finished(ann, 9919, false)
	check(lastState(ann, id) == "Cancelled", "fermée sans achat : Cancelled")
	SAVE_DELAY = 0.2
	SAVE_FAILS = true
	ask(ann, id)
	advance(20)
	check(prompts(ann) == 1 and lastState(ann, id) == "Retry", "sauvegarde en panne : aucune fenêtre, Retry")
	SAVE_FAILS = false
	ask(ann, id)
	check(prompts(ann, 9919) == 2 and lastState(ann, id) == "Opened", "redemandée ensuite : ouverte")
	finished(ann, 9919, false)
	leave(ann)
	leave(bob)
end

---------------------------------------------------------------- 4. départ avant le reçu
section("4 départ avant le reçu, autre vol entre-temps")
do
	local ann = join("Ann", newProfile8(), 6401)
	local bob = join("Bob", newProfile8(), 6402)
	local cy = join("Cy", newProfile8(), 6403)
	advance(2)
	local first = steal(bob, ann, "Z4_MontreDiamant", { Weight = 11 })
	ask(ann, first)
	finished(ann, 9949, true)
	local second = steal(cy, ann, "Z4_GuitareNeon", { Weight = 22 }) -- même palier, plus récent
	check(second ~= nil and prompts(ann) == 1, "un second vol du même palier pendant l'achat")
	leave(ann)
	advance(2)
	ann = join("Ann", nil, 6401) -- autre session : profil relu depuis la sauvegarde
	check(decision(receipt(ann, 9949, "D-1")) == "PurchaseGranted", "reçu rappelé au retour : PurchaseGranted")
	local got = itemsOf(ann, "Z4_MontreDiamant")
	check(#got == 1 and got[1].item.Weight == 11 and #itemsOf(ann, "Z4_GuitareNeon") == 0, "l'objet vu en payant (Montre), pas le dernier volé")
	check(record(ann, second) ~= nil, "la fiche de l'autre vol est intacte")
	ask(ann, second)
	check(prompts(ann) == 0 or prompts(ann, 9949) == 0, "offre d'une autre session : plus de fenêtre")
	for _, p in { ann, bob, cy } do
		leave(p)
	end
end

---------------------------------------------------------------- 5. inventaire plein
section("5 présentoirs et inventaire pleins : livrée quand même")
do
	local data = newProfile8()
	for i = 1, 4 do
		addItem(data, `d-{i}`, "Z2_Boussole", i)
	end
	for i = 1, 30 do
		addItem(data, `i-{i}`, "Z2_Boussole")
	end
	local ann = join("Ann", data, 6501)
	local bob = join("Bob", newProfile8(), 6502)
	advance(2)
	check(Display.HasRoom(ann) == false, "plus aucune place chez Ann")
	local id = steal(bob, ann, "Z6_PigeonEnOr")
	check(buy(ann, id, 9999, "P-1") == "PurchaseGranted" and #itemsOf(ann, "Z6_PigeonEnOr") == 1, "livrée au-delà du plafond")
	check(countKeys(DS.Get(ann).Items) == 35 and lastState(ann, id) == "Inventory", "35 objets, réponse Inventory")
	check(said(ann, "You got a copy of your Golden Pigeon! It's in your inventory.") == 1, "message de l'inventaire")
	leave(ann)
	leave(bob)
end

---------------------------------------------------------------- 6. deux fenêtres, reçu en retard
section("6 une fenêtre à la fois, reçu en retard")
do
	local ann = join("Ann", newProfile8(), 6601)
	local bob = join("Bob", newProfile8(), 6602)
	local cy = join("Cy", newProfile8(), 6603)
	advance(2)
	local a = steal(bob, ann, "Z4_MontreDiamant")
	local b = steal(cy, ann, "Z4_GuitareNeon")
	local c = steal(bob, ann, "Z4_MontreDiamant", { Weight = 9 })
	fireAs(ann, "RevengeBuy", a)
	fireAs(ann, "RevengeBuy", a)
	flush()
	advance(1.1)
	check(prompts(ann) == 1, `double clic : une seule fenêtre (lu {prompts(ann)})`)
	ask(ann, b)
	check(prompts(ann) == 1 and states(ann, b) == "Busy", "seconde offre pendant la première : Busy, aucune fenêtre")
	finished(ann, 9949, false)
	check(record(ann, a).Asked == nil, "fermée sans achat : demande retirée")
	ask(ann, b)
	check(prompts(ann) == 2, "la seconde s'ouvre ensuite")
	finished(ann, 9949, true)
	check(decision(receipt(ann, 9949, "W-1")) == "PurchaseGranted" and #itemsOf(ann, "Z4_GuitareNeon") == 1 and #itemsOf(ann, "Z4_MontreDiamant") == 0, "reçu de la seconde : la Guitare vue en payant")
	-- Reçu de la première fenêtre, arrivé en retard alors qu'elle avait été dite fermée ; `c`, plus récent, n'a jamais été montré.
	check(record(ann, c) ~= nil and record(ann, c).Seen == nil, "un vol plus récent sans fenêtre")
	local late = decision(receipt(ann, 9949, "W-2"))
	local got = itemsOf(ann, "Z4_MontreDiamant")
	check(late == "PurchaseGranted" and #got == 1 and got[1].item.Weight == nil, "reçu en retard de la première : sa Montre, pas la plus récente")
	for _, p in { ann, bob, cy } do
		leave(p)
	end
end

---------------------------------------------------------------- 7. limite par paire
section("7 une copie par jour entre les deux mêmes joueurs")
do
	local ann = join("Ann", newProfile8(), 6701)
	local bob = join("Bob", newProfile8(), 6702)
	local cy = join("Cy", newProfile8(), 6703)
	advance(2)
	local one = steal(bob, ann, "Z2_Boussole")
	local two = steal(bob, ann, "Z4_MontreDiamant")
	local back = steal(ann, bob, "Z2_Kraken") -- l'autre sens, avant tout achat
	check(one ~= nil and two ~= nil and back ~= nil, "avant tout achat : tout est proposé")
	ask(ann, one)
	ask(bob, back)
	check(prompts(bob) == 0 and lastState(bob, back) == "Busy", "Ann est en train de payer : Bob attend (Busy)")
	finished(ann, 9919, true)
	check(decision(receipt(ann, 9919, "L-1")) == "PurchaseGranted", "Ann achète sa copie")
	ask(ann, two)
	check(prompts(ann) == 1 and lastState(ann, two) == "Limit" and said(ann, LIMIT) == 1, "Ann, second vol de Bob : refusé avant toute fenêtre, avec la raison")
	ask(bob, back)
	check(prompts(bob) == 0 and lastState(bob, back) == "Limit", "Bob, volé par Ann : même limite dans l'autre sens")
	check(steal(bob, ann, "Z2_Boussole") == nil and steal(ann, bob, "Z2_Boussole") == nil, "nouveaux vols du jour entre eux : plus d'offre")
	local other = steal(cy, ann, "Z2_Boussole")
	check(other ~= nil, "Cy vole Ann : proposé (autre paire)")
	leave(ann)
	advance(1)
	check(steal(cy, bob, "Z2_Boussole") ~= nil, "Cy vole Bob : proposé")
	ask(bob, back)
	check(lastState(bob, back) == "Limit" and prompts(bob) == 0, "Ann partie : la limite tient toujours pour Bob")
	leave(bob)
	bob = join("Bob", nil, 6702)
	ann = join("Ann", nil, 6701)
	advance(2)
	check(steal(ann, bob, "Z2_Boussole") == nil and steal(bob, ann, "Z2_Boussole") == nil, "départs et retours : toujours pas d'offre aujourd'hui")
	-- Une fiche déjà montrée d'un autre jour ou d'une paire déjà servie : un reçu forcé ne passe pas la limite.
	revenge(ann).Thefts["forge"] = { Thief = 6702, At = 1, Tier = 1, Seen = 5, Item = { Id = "Z2_Boussole" } }
	local n = #itemsOf(ann, "Z2_Boussole")
	check(decision(receipt(ann, 9919, "L-2")) == "NotProcessedYet" and #itemsOf(ann, "Z2_Boussole") == n, "reçu sans demande, copie du jour déjà prise : attend, rien de donné")
	leave(cy)
	advance(345600 - now() + 5, 600) -- minuit UTC passé
	check(decision(receipt(ann, 9919, "L-2")) == "PurchaseGranted" and #itemsOf(ann, "Z2_Boussole") == n + 1, "le même reçu, le lendemain : livré")
	leave(ann)
	leave(bob)
	advance(86400, 600)
	ann = join("Ann", nil, 6701)
	bob = join("Bob", nil, 6702)
	advance(2)
	local nextDay = steal(ann, bob, "Z2_Boussole")
	check(nextDay ~= nil, "jour suivant : proposé de nouveau")
	check(buy(bob, nextDay, 9919, "L-3") == "PurchaseGranted" and countKeys(revenge(bob).Pairs) == 1, "et acheté ; les jours passés ne s'accumulent pas")
	leave(ann)
	leave(bob)
end

---------------------------------------------------------------- 8. objets vendus en Robux
section("8 aucune copie d'un objet vendu en Robux")
do
	local ann = join("Ann", newProfile8(), 6801)
	local bob = join("Bob", newProfile8(), 6802)
	advance(2)
	for _, id in { "Exclusive_DiscoBall", "Exclusive_GoldenGramophone", "Exclusive_GoldenRocket", "Exclusive_CrystalSkull", "Exclusive_NeonJukebox", "Exclusive_GoldenPlanet" } do
		if Items.ById[id] ~= nil then
			check(steal(bob, ann, id) == nil, `{id} : pas d'offre`)
		end
	end
	check(Items.ById.Exclusive_DiscoBall ~= nil and Items.ById.Exclusive_GoldenRocket ~= nil, "caisse exclusive présente au catalogue")
	check(revenge(ann) == nil, "aucune fiche écrite")
	leave(ann)
	leave(bob)
end

---------------------------------------------------------------- 9. requêtes falsifiées
section("9 requêtes falsifiées, répétées, en retard")
do
	local ann = join("Ann", newProfile8(), 6901)
	local bob = join("Bob", newProfile8(), 6902)
	local cy = join("Cy", newProfile8(), 6903)
	advance(2)
	local id = steal(bob, ann, "Z2_Boussole")
	for _, bad in { "inconnu", "", 12, {}, true } do
		ask(ann, bad)
	end
	ask(ann, nil)
	check(prompts(ann) == 0 and #sent("RevengeState", ann) == 0, "ids inconnus ou d'un autre type : ignorés")
	ask(cy, id)
	ask(bob, id)
	check(prompts(cy) == 0 and prompts(bob) == 0, "id du vol d'un autre joueur : ignoré")
	check(decision(receipt(ann, 9919, "F-1")) == "NotProcessedYet" and #itemsOf(ann, "Z2_Boussole") == 0 and DS.Get(ann).Purchases["F-1"] == nil, "fenêtre ouverte par le client seul : rien de donné, rien de noté")
	advance(300)
	check(buy(ann, id, 9919, "F-2") == "PurchaseGranted", "5 min après le vol : achat possible")
	ask(ann, id)
	check(prompts(ann) == 1, "vol déjà payé : redemandé, ignoré")
	local old = steal(cy, ann, "Z2_Boussole")
	advance(601)
	ask(ann, old)
	check(prompts(ann) == 1 and lastState(ann, old) == "Expired", "10 min après le vol : Expired, aucune fenêtre")
	for _, p in { ann, bob, cy } do
		leave(p)
	end
end

---------------------------------------------------------------- 10. profils
section("10 données bornées, profils abîmés, demande oubliée")
do
	local data = newProfile8()
	data.Monetization.Revenge = { Thefts = "abîmé" }
	local ann = join("Ann", data, 7001)
	local bob = join("Bob", newProfile8(), 7002)
	local cy = join("Cy", newProfile8(), 7003)
	advance(2)
	local asked = steal(bob, ann, "Z4_MontreDiamant")
	check(asked ~= nil and record(ann, asked) ~= nil, "champ abîmé : remis en état, fiche écrite")
	ask(ann, asked)
	local ids = {}
	for _ = 1, 14 do
		table.insert(ids, (steal(cy, ann, "Z2_Boussole")))
	end
	check(#ids == 14 and countKeys(revenge(ann).Thefts) == 11, `au plus 10 fiches jamais demandées, plus la demande en cours (lu {countKeys(revenge(ann).Thefts)})`)
	check(record(ann, asked) ~= nil and record(ann, ids[14]) ~= nil and record(ann, ids[1]) == nil, "la demande en cours et les plus récents restent, les plus anciens partent")
	leave(ann) -- fenêtre laissée ouverte, jamais payée
	advance(1)
	ann = join("Ann", nil, 7001)
	advance(2)
	local again = steal(cy, ann, "Z5_OeufDeDragon")
	ask(ann, again)
	check(prompts(ann) == 0 and lastState(ann, again) == "Busy", "au retour, la demande d'avant peut encore être payée : Busy")
	advance(125)
	ask(ann, again)
	check(prompts(ann, 9949) == 1 and lastState(ann, again) == "Opened", "2 min plus tard, sans reçu : elle ne bloque plus")
	finished(ann, 9949, true)
	check(decision(receipt(ann, 9949, "O-1")) == "PurchaseGranted" and #itemsOf(ann, "Z5_OeufDeDragon") == 1, "et c'est bien le nouvel objet qui arrive")
	revenge(ann).Thefts["casse"] = { Thief = "x" }
	check(steal(bob, ann, "Z2_Boussole") ~= nil and record(ann, "casse") == nil, "fiche illisible : retirée sans gêner")
	-- Erreur de rangement après le don : l'objet reste, une seule fois.
	local id = steal(cy, bob, "Z6_PigeonEnOr")
	local real = Display.PlaceAuto
	Display.PlaceAuto = function()
		error("panne du rangement (banc)")
	end
	local d = buy(bob, id, 9999, "E-1")
	Display.PlaceAuto = real
	advance(10)
	check(d == "PurchaseGranted" and #itemsOf(bob, "Z6_PigeonEnOr") == 1 and countKeys(DS.Get(bob).PendingGrants) == 0, "rangement en erreur : objet gardé, don pas refait")
	for _, p in { ann, bob, cy } do
		leave(p)
	end
end

---------------------------------------------------------------- relecture du 22/12
local function toMidnight(seconds) -- jusqu'à `seconds` s après le prochain minuit UTC (négatif : avant)
	advance((now() // 86400 + 1) * 86400 - now() + seconds, 600)
end
-- Arrêt brutal du serveur : la session se ferme sans sauvegarde de fin, puis le joueur revient (profil relu).
local function crash(player, name, userId)
	SESSIONS[`Player_{userId}`].active = false
	leave(player)
	advance(1)
	local back = join(name, nil, userId)
	advance(2)
	return back
end
local function keepsWaiting(player, productId, purchaseId, itemId)
	return decision(receipt(player, productId, purchaseId)) == "NotProcessedYet" and #itemsOf(player, itemId) == 0 and DS.Get(player).Purchases[purchaseId] == nil
end

section("11 limite au moment du reçu : deux paliers")
for _, order in { "ancienne d'abord", "nouvelle d'abord" } do
	toMidnight(3600)
	local n = if order == "ancienne d'abord" then 7300 else 7310
	local ann = join("Ann", newProfile8(), n + 1)
	local bob = join("Bob", newProfile8(), n + 2)
	advance(2)
	local one = steal(bob, ann, "Z2_Boussole", { Weight = 1.5 })
	local two = steal(bob, ann, "Z4_MontreDiamant", { Weight = 2.5 })
	ask(ann, one)
	finished(ann, 9919, false) -- dite fermée ; un client modifié la rouvre et la paie
	ask(ann, two)
	check(prompts(ann, 9919) == 1 and prompts(ann, 9949) == 1, `{order} : une fenêtre par vol`)
	local first = if n == 7300 then { 9919, "Z2_Boussole", 1.5 } else { 9949, "Z4_MontreDiamant", 2.5 }
	local last = if n == 7300 then { 9949, "Z4_MontreDiamant", 2.5 } else { 9919, "Z2_Boussole", 1.5 }
	check(decision(receipt(ann, first[1], `M-{n}a`)) == "PurchaseGranted" and #itemsOf(ann, first[2]) == 1, `{order} : le premier reçu est livré`)
	check(keepsWaiting(ann, last[1], `M-{n}b`, last[2]), `{order} : le second, le même jour, attend chez Roblox`)
	advance(700)
	check(steal(bob, ann, "Z2_Kraken") == nil and keepsWaiting(ann, last[1], `M-{n}b`, last[2]), `{order} : il attend encore, plus d'offre entre eux`)
	toMidnight(5)
	check(decision(receipt(ann, last[1], `M-{n}b`)) == "PurchaseGranted", `{order} : livré le lendemain`)
	local got = itemsOf(ann, last[2])
	check(#got == 1 and got[1].item.Weight == last[3], `{order} : le bon objet`)
	check(decision(receipt(ann, last[1], `M-{n}b`)) == "PurchaseGranted" and #itemsOf(ann, last[2]) == 1, `{order} : une seule fois`)
	leave(ann)
	leave(bob)
end

section("12 limite au moment du reçu : les deux sens")
do
	local ann = join("Ann", newProfile8(), 7401)
	local bob = join("Bob", newProfile8(), 7402)
	advance(2)
	local a = steal(bob, ann, "Z2_Boussole")
	local b = steal(ann, bob, "Z2_Kraken")
	ask(ann, a)
	finished(ann, 9919, false)
	ask(bob, b)
	check(prompts(ann) == 1 and prompts(bob) == 1, "fausse fermeture chez Ann : la fenêtre de Bob s'ouvre")
	check(decision(receipt(ann, 9919, "S-1")) == "PurchaseGranted", "Ann a payé quand même : livrée")
	check(keepsWaiting(bob, 9919, "S-2", "Z2_Kraken"), "Bob a payé aussi : son reçu attend")
	toMidnight(5)
	check(decision(receipt(bob, 9919, "S-2")) == "PurchaseGranted" and #itemsOf(bob, "Z2_Kraken") == 1, "livré le lendemain")
	leave(ann)
	leave(bob)
end

section("13 même vol payé deux fois ; payé avant minuit")
do
	toMidnight(3600)
	local ann = join("Ann", newProfile8(), 7501)
	local bob = join("Bob", newProfile8(), 7502)
	advance(2)
	local id = steal(bob, ann, "Z4_MontreDiamant", { Weight = 7 })
	ask(ann, id)
	finished(ann, 9949, false)
	ask(ann, id)
	check(prompts(ann, 9949) == 2, "deux fenêtres pour le même vol")
	check(decision(receipt(ann, 9949, "B-1")) == "PurchaseGranted" and #itemsOf(ann, "Z4_MontreDiamant") == 1, "premier paiement : livré")
	check(decision(receipt(ann, 9949, "B-2")) == "NotProcessedYet" and #itemsOf(ann, "Z4_MontreDiamant") == 1, "second paiement : attend")
	toMidnight(5)
	check(decision(receipt(ann, 9949, "B-2")) == "PurchaseGranted" and #itemsOf(ann, "Z4_MontreDiamant") == 2 and record(ann, id) == nil, "livré le lendemain, fiche finie")
	check(decision(receipt(ann, 9949, "B-3")) == "NotProcessedYet", "un troisième, sans fenêtre : rien")
	toMidnight(-60)
	advance(86400, 600)
	local late = steal(bob, ann, "Z2_Boussole")
	ask(ann, late)
	finished(ann, 9919, true)
	toMidnight(5)
	check(decision(receipt(ann, 9919, "B-4")) == "PurchaseGranted" and steal(bob, ann, "Z2_Boussole") == nil, "payée avant minuit, livrée après : compte pour le jour de la livraison")
	leave(ann)
	leave(bob)
end

section("14 arrêt brutal avec une fenêtre ouverte")
do
	toMidnight(3600)
	local ann = join("Ann", newProfile8(), 7601)
	local bob = join("Bob", newProfile8(), 7602)
	local cy = join("Cy", newProfile8(), 7603)
	advance(2)
	local id = steal(bob, ann, "Z4_MontreDiamant", { Weight = 3 })
	SAVE_FAILS = false
	ask(ann, id)
	check(prompts(ann, 9949) == 1, "fenêtre ouverte, puis payée")
	ann = crash(ann, "Ann", 7601)
	advance(130)
	local other = steal(cy, ann, "Z2_Boussole")
	ask(ann, other)
	check(lastState(ann, other) == "Opened" and record(ann, id).Asked == nil, "2 min après le retour : la vieille demande ne bloque plus")
	finished(ann, 9919, false)
	advance(2 * 86400, 600)
	for _ = 1, 14 do
		steal(cy, ann, "Z2_Boussole")
	end
	check(record(ann, id) ~= nil, "deux jours et 14 vols plus tard : la fiche est encore là")
	check(decision(receipt(ann, 9949, "K-1")) == "PurchaseGranted", "le reçu arrive enfin : livré")
	local got = itemsOf(ann, "Z4_MontreDiamant")
	check(#got == 1 and got[1].item.Weight == 3, "sa Montre")
	for _, p in { ann, bob, cy } do
		leave(p)
	end
end

section("15 signal de fermeture jamais reçu, même serveur")
do
	local ann = join("Ann", newProfile8(), 7701)
	local bob = join("Bob", newProfile8(), 7702)
	local cy = join("Cy", newProfile8(), 7703)
	advance(2)
	local id = steal(bob, ann, "Z4_MontreDiamant")
	ask(ann, id)
	advance(300)
	local mid = steal(cy, ann, "Z2_Boussole")
	ask(ann, mid)
	check(lastState(ann, mid) == "Busy" and prompts(ann) == 1, "5 min plus tard : la fenêtre peut encore être payée, Busy")
	advance(310)
	ask(ann, mid)
	check(lastState(ann, mid) == "Opened" and prompts(ann, 9919) == 1, "10 min après la demande : elle ne bloque plus")
	check(record(ann, id) ~= nil and decision(receipt(ann, 9949, "N-1")) == "PurchaseGranted" and #itemsOf(ann, "Z4_MontreDiamant") == 1, "son reçu en retard est encore livré")
	check(decision(receipt(ann, 9919, "N-2")) == "PurchaseGranted" and #itemsOf(ann, "Z2_Boussole") == 1, "celui de la nouvelle aussi (autre voleur)")
	for _, p in { ann, bob, cy } do
		leave(p)
	end
end

section("16 achat en cours : l'offre d'un autre vol part quand même")
do
	toMidnight(3600)
	local ann = join("Ann", newProfile8(), 7801)
	local bob = join("Bob", newProfile8(), 7802)
	advance(2)
	local one = steal(bob, ann, "Z2_Boussole")
	ask(ann, one)
	local two = steal(bob, ann, "Z4_MontreDiamant")
	check(two ~= nil, "Bob vole encore pendant l'achat : proposé")
	ask(ann, two or "aucun")
	check(prompts(ann) == 1 and lastState(ann, two or "aucun") == "Busy", "sa demande attend")
	finished(ann, 9919, false)
	ask(ann, two or "aucun")
	check(prompts(ann, 9949) == 1, "première fenêtre fermée : elle s'ouvre")
	finished(ann, 9949, false)
	leave(ann)
	leave(bob)
end

section("17 fiches montrées : bornées, jamais effacées trop tôt")
do
	local ann = join("Ann", newProfile8(), 7901)
	local bob = join("Bob", newProfile8(), 7902)
	advance(2)
	steal(bob, ann, "Z2_Boussole")
	local thefts = revenge(ann).Thefts
	for i = 1, 30 do
		thefts[`vu-{i}`] = { Thief = 100 + i, At = now(), Tier = 3, Seen = now(), Windows = 1, Item = { Id = "Z6_PigeonEnOr" } }
	end
	check(steal(bob, ann, "Z2_Boussole") == nil and thefts["vu-1"] ~= nil, "30 fiches déjà montrées : plus d'offre, aucune effacée")
	advance(29 * 86400, 3600)
	check(steal(bob, ann, "Z2_Boussole") == nil and thefts["vu-1"] ~= nil and thefts["vu-30"] ~= nil, "29 jours plus tard : toujours là")
	advance(2 * 86400, 3600)
	check(steal(bob, ann, "Z2_Boussole") ~= nil and countKeys(thefts) == 1, `31 jours : parties, l'offre revient (lu {countKeys(thefts)})`)
	leave(ann)
	leave(bob)
end

section("18 sauvegarde en panne pendant le reçu, puis autre serveur")
do
	local ann = join("Ann", newProfile8(), 8001)
	local bob = join("Bob", newProfile8(), 8002)
	advance(2)
	local id = steal(bob, ann, "Z4_MontreDiamant", { Weight = 4 })
	ask(ann, id)
	finished(ann, 9949, true)
	SAVE_FAILS = true
	local pending = receipt(ann, 9949, "Q-1")
	check(decision(pending) ~= "PurchaseGranted", "pas sauvegardé : jamais PurchaseGranted")
	ann = crash(ann, "Ann", 8001)
	SAVE_FAILS = false
	check(decision(pending) == "NotProcessedYet" and #itemsOf(ann, "Z4_MontreDiamant") == 0, "serveur perdu : NotProcessedYet, la copie n'est pas dans la sauvegarde")
	check(decision(receipt(ann, 9949, "Q-1")) == "PurchaseGranted", "reçu rappelé au retour : PurchaseGranted")
	local got = itemsOf(ann, "Z4_MontreDiamant")
	check(#got == 1 and got[1].item.Weight == 4, "une seule copie")
	leave(ann)
	leave(bob)
end

section("19 don en erreur : refait par PendingGrants")
do
	local ann = join("Ann", newProfile8(), 8101)
	local bob = join("Bob", newProfile8(), 8102)
	local cy = join("Cy", newProfile8(), 8103)
	advance(2)
	local id = steal(bob, ann, "Z4_MontreDiamant", { Weight = 6 })
	local other = steal(cy, ann, "Z2_Boussole")
	ask(ann, id)
	finished(ann, 9949, true)
	local real = HttpService.GenerateGUID
	HttpService.GenerateGUID = function()
		error("panne du don (banc)")
	end
	local d = decision(receipt(ann, 9949, "G-1"))
	HttpService.GenerateGUID = real
	check(d == "PurchaseGranted" and #itemsOf(ann, "Z4_MontreDiamant") == 0 and DS.Get(ann).PendingGrants["G-1"] ~= nil, "don en erreur : reçu noté, dette gardée")
	check(record(ann, id) ~= nil and record(ann, id).Asked ~= nil, "la fiche due est gardée")
	ask(ann, other)
	check(prompts(ann) == 1 and lastState(ann, other) == "Busy", "aucune autre fenêtre tant que la dette court")
	for _ = 1, 60 do
		if countKeys(DS.Get(ann).PendingGrants) == 0 then
			break
		end
		advance(30)
	end
	local got = itemsOf(ann, "Z4_MontreDiamant")
	check(#got == 1 and got[1].item.Weight == 6 and countKeys(DS.Get(ann).PendingGrants) == 0, "refait tout seul, une fois, le bon objet")
	check(decision(receipt(ann, 9949, "G-1")) == "PurchaseGranted" and #itemsOf(ann, "Z4_MontreDiamant") == 1, "reçu rappelé : rien de plus")
	for _, p in { ann, bob, cy } do
		leave(p)
	end
end
section("20 un seul vol, fenêtres dites fermées à répétition")
do
	toMidnight(3600)
	local ann = join("Ann", newProfile8(), 8201)
	local bob = join("Bob", newProfile8(), 8202)
	advance(2)
	local id = steal(bob, ann, "Z4_MontreDiamant", { Weight = 7 })
	for i = 1, 8 do
		ask(ann, id)
		if i == 3 then
			check(prompts(ann, 9949) == 3 and lastState(ann, id) == "Opened", "trois fenêtres permises pour un vol")
		end
		finished(ann, 9949, false)
		advance(8)
	end
	check(prompts(ann) == 3 and string.find(states(ann, id), "Expired", 1, true) ~= nil and lastState(ann, id) == "Expired", `ensuite Expired, aucune fenêtre (lu {prompts(ann)})`)
	local copies = {}
	for i = 1, 8 do
		local d = decision(receipt(ann, 9949, `Z-{i}`))
		table.insert(copies, `{d == "PurchaseGranted" and "livré" or "attend"} {#itemsOf(ann, "Z4_MontreDiamant")}`)
		toMidnight(5)
		if i == 2 then
			advance(10 * 86400, 3600)
		end
	end
	check(copies[1] == "livré 1" and copies[2] == "livré 2" and copies[3] == "livré 3", `les trois fenêtres payées sont livrées, la troisième 10 jours plus tard (lu {table.concat(copies, ", ")})`)
	check(copies[4] == "attend 3" and copies[8] == "attend 3" and record(ann, id) == nil, "huit reçus : jamais plus de trois copies pour ce vol")
	leave(ann)
	leave(bob)
end
summary(`banc revenge2212 achat (passe {PASS})`)
