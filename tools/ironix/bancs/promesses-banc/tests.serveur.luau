--!nocheck
-- Banc promesses (11/12), scénario serveur, passe PF_PASS : on (Features.PromiseFixes = true) ou off (le fichier = PROD).
-- Ids de banc (run.sh) : Crowbar 7001, Wind 7003, Turbo 7005 ; armes et trails en Robux allumés (CosmeticRobuxBuy).
-- Revue pr-test-analyzer : chaque section dit quelle régression elle attrape.
local ON = PF_PASS == "on"
moduleScript(SERVICES, "CosmeticService", "server/Services/CosmeticService.luau") -- vrai, comme en jeu
advance(1000)
startServer()
days(10)
local MS = serverModule("MonetizationService")
local RS = serverModule("RewardService")
local US = serverModule("UnboxService")
local DS = serverModule("DataService")
local DSP = serverModule("DisplayService")
local CS = serverModule("CosmeticService")
local Mon = sharedModule("Config/Monetization")
local Telemetry = sharedModule("Config/Telemetry")
local Fix = sharedModule("PromiseFixes")

local function decision(entry)
	settle(entry, 10)
	local d = entry.decision
	return if type(d) == "table" or type(d) == "userdata" then d.Name else tostring(d)
end
-- Reçu comme Roblox, avec CurrencySpent (le receipt() du harnais met 0).
local spentCount = 0
local function receiptSpent(player, productId, purchaseId, spent)
	spentCount += 1
	local info = { PlayerId = player.UserId, ProductId = productId, PurchaseId = purchaseId, CurrencySpent = spent, CurrencyType = "Enum.CurrencyType.Robux", PlaceIdWherePurchased = 1 }
	local entry = { t = now(), receipt = info, decision = nil, done = false }
	taskLib.spawn(function()
		entry.decision = MarketplaceStub.ProcessReceipt(info)
		entry.done = true
	end)
	return entry
end
local function count(list, id)
	local n = 0
	for _, x in list do
		if x == id then
			n += 1
		end
	end
	return n
end
local function field(e, i)
	return e and e.fields[i]
end
local function hasField(e, text)
	if e == nil then
		return false
	end
	for _, f in e.fields do
		if f == text then
			return true
		end
	end
	return false
end
local function eventsWith(player, key, text)
	local out = {}
	for _, e in eventsOf(player, key) do
		if text == nil or hasField(e, text) then
			table.insert(out, e)
		end
	end
	return out
end
-- Lignes d'avertissement du serveur qui contiennent `pattern` ; noName : aucune ne contient `name`.
local function warnsWith(pattern)
	local out = {}
	for _, line in LOG do
		if line.kind == "WARN" and string.find(line.text, pattern, 1, true) then
			table.insert(out, line.text)
		end
	end
	return out
end
local function noName(lines, name)
	for _, text in lines do
		if string.find(text, name, 1, true) then
			return false
		end
	end
	return true
end
local function anyName(lines, name)
	return #lines > 0 and not noName(lines, name)
end

section(`préparation (passe {PF_PASS})`)
check(type(Fix) == "table" and type(Fix.On) == "function" and Fix.On() == ON, `PromiseFixes.On() = {tostring(Fix and Fix.On())} (attendu {tostring(ON)})`)
check(MS.Promise == Fix and RS.Promise == Fix and US.Promise == Fix, "Shared/PromiseFixes posé sur MonetizationService, RewardService et UnboxService")
check(Telemetry.Events.RobuxDelivered == "RobuxDelivered" and Telemetry.Events.HeistEnded == "HeistEnded", "Config/Telemetry : RobuxDelivered et HeistEnded")
check(Mon.ItemRobux.ByItem.Crowbar.Id == 7001 and Mon.ItemRobux.ByItem.Turbo.Id == 7005 and Mon.ItemRobux.Live == true, "Ids de banc posés, armes et trails en Robux allumés")
local ada = join("Ada", newProfile8(), 81)
advance(2)

---------------------------------------------------------------- 1. RobuxDelivered, reçu neuf
-- Régressions attrapées : aucun événement à la livraison ; un 2e événement quand Roblox rappelle un reçu déjà donné ;
-- un prix faux (prix de Config au lieu des Robux payés) ; un événement quand c'est coupé.
section("1 achat livré : RobuxDelivered une fois, Robux payés")
local d1 = decision(receiptSpent(ada, 7001, "W1", 19))
check(d1 == "PurchaseGranted" and count(dataOf(ada).Tools.Owned, "Crowbar") == 1, `reçu W1 : Crowbar donné, PurchaseGranted ({d1})`)
local delivered = eventsOf(ada, "RobuxDelivered")
if ON then
	local e = delivered[1]
	check(#delivered == 1, `un RobuxDelivered ({#delivered})`)
	check(field(e, 1) == "Product - WeaponCrowbar" and field(e, 2) == "Price - 19" and e and e.value == 19, `champs Product et Price, valeur 19 ({field(e, 1)}, {field(e, 2)}, {e and e.value})`)
else
	check(#delivered == 0, "coupé : aucun RobuxDelivered")
end
local d1b = decision(receiptSpent(ada, 7001, "W1", 19))
check(d1b == "PurchaseGranted" and #eventsOf(ada, "RobuxDelivered") == #delivered and count(dataOf(ada).Tools.Owned, "Crowbar") == 1, "reçu W1 rappelé : PurchaseGranted, rien de plus (ni objet, ni événement)")

---------------------------------------------------------------- 2. don impossible après paiement (arme déjà possédée)
-- Régressions attrapées : le reçu accepté (PurchaseGranted) sans rien donner ; l'arme donnée deux fois ; le joueur pas
-- prévenu ; PurchaseHeld absent ou avec un autre Stage ; un RobuxDelivered pour un reçu refusé ; le nom du joueur dans
-- l'avertissement (une ligne par joueur dans l'Error Report).
section("2 arme déjà possédée, reçu neuf : refusé, prévenu, tracé")
clearLog()
local d2 = decision(receiptSpent(ada, 7001, "W2", 19))
check(d2 == "NotProcessedYet", `reçu W2 : NotProcessedYet, gardé par Roblox ({d2})`)
check(count(dataOf(ada).Tools.Owned, "Crowbar") == 1 and dataOf(ada).Purchases.W2 == nil and (dataOf(ada).PendingGrants or {}).W2 == nil, "rien en double, W2 ni noté ni gardé à refaire")
local held = eventsWith(ada, "PurchaseHeld", "Stage - CannotGrant")
local owned = notifies(ada, "You already own Crowbar")
local lines = warnsWith("WeaponCrowbar pas donné")
if ON then
	check(#held == 1 and field(held[1], 1) == "Product - WeaponCrowbar" and held[1].value == 1, `PurchaseHeld Stage CannotGrant, Product WeaponCrowbar ({#held})`)
	check(#owned == 1, `joueur prévenu : « You already own Crowbar… » ({#owned})`)
	check(#lines == 1 and noName(lines, "Ada"), `un avertissement, sans nom de joueur ({lines[1]})`)
else
	check(#held == 0 and #owned == 0, "coupé : ni PurchaseHeld ni message, comme avant")
	check(anyName(lines, "Ada"), "coupé : avertissement d'avant, avec le nom")
end
check(#eventsOf(ada, "RobuxDelivered") == #delivered, "aucun RobuxDelivered pour un reçu refusé")
local d2b = decision(receiptSpent(ada, 7001, "W2", 19))
check(d2b == "NotProcessedYet" and count(dataOf(ada).Tools.Owned, "Crowbar") == 1, "W2 rappelé : toujours NotProcessedYet, rien en double")
check(#eventsWith(ada, "PurchaseHeld", "Stage - CannotGrant") == (if ON then 2 else 0), "un PurchaseHeld par refus (deux rappels : deux)")
-- Autre objet, pas possédé : livré normalement (le refus ne touche que le cas impossible).
local d2c = decision(receiptSpent(ada, 7003, "T1", 49))
check(d2c == "PurchaseGranted" and count(dataOf(ada).Cosmetics.Trails, "Wind") == 1, "trail Wind pas possédé : livré")
check(#eventsOf(ada, "RobuxDelivered") == (if ON then 2 else 0), "un RobuxDelivered de plus pour Wind")

---------------------------------------------------------------- 3. don à refaire (PendingGrants) puis livré
-- Régressions attrapées : RobuxDelivered envoyé au 1er don raté (rien livré) ; absent quand le don à refaire passe ;
-- envoyé à chaque essai ou au reçu rejoué ; le prix de secours absent (pas de reçu au retour).
section("3 don en erreur, gardé, livré au retour : RobuxDelivered une seule fois")
local cy = join("Cy", newProfile8(), 83)
advance(2)
local realGrant = CS.Grant
CS.Grant = function()
	return false -- panne (profil, DataStore) : le trail n'est pas ajouté
end
clearLog()
local d3 = decision(receiptSpent(cy, 7005, "P1", 99))
check(d3 == "PurchaseGranted" and (dataOf(cy).PendingGrants or {}).P1 ~= nil, `reçu P1 : PurchaseGranted, dette gardée dans PendingGrants ({d3})`)
check(#eventsOf(cy, "RobuxDelivered") == 0, "rien livré : aucun RobuxDelivered")
local pendingWarns = warnsWith("don de TrailTurbo en erreur")
check(#pendingWarns == 1 and (if ON then noName(pendingWarns, "Cy") else anyName(pendingWarns, "Cy")), `avertissement du don raté {if ON then "sans" else "avec"} nom ({pendingWarns[1]})`)
leave(cy)
CS.Grant = realGrant
advance(1)
local cy2 = join("Cy", nil, 83)
advance(Mon.Receipts.PendingFirstDelay + 3)
check(count(dataOf(cy2).Cosmetics.Trails, "Turbo") == 1, "retour : trail Turbo donné")
local del3 = eventsOf(cy2, "RobuxDelivered")
if ON then
	check(#del3 == 1 and field(del3[1], 1) == "Product - TrailTurbo" and field(del3[1], 2) == "Price - 99" and del3[1].value == 99, `un RobuxDelivered, prix de Config/Monetization 99 ({#del3} ; {field(del3[1], 2)})`)
else
	check(#del3 == 0, "coupé : aucun RobuxDelivered")
end
advance(Mon.Receipts.PendingRetry + 2)
local d3b = decision(receiptSpent(cy2, 7005, "P1", 99))
check(d3b == "PurchaseGranted" and count(dataOf(cy2).Cosmetics.Trails, "Turbo") == 1 and #eventsOf(cy2, "RobuxDelivered") == #del3, "essais suivants et reçu P1 rejoué : rien de plus")

---------------------------------------------------------------- 4. récompense dont le don plante
-- Régressions attrapées : réclamation notée sans rien donner (le défaut d'avant) ; réclamation réessayée qui donne deux
-- fois ; don à moitié fait (objet rangé puis erreur) pas noté → objet redonné au nouvel essai ; événement absent ou
-- envoyé deux fois ; joueur pas prévenu.
section("4 récompense : don en erreur (DataService.AddCash lève avant de verser)")
local ann = join("Ann", newProfile8(), 85)
advance(1.5)
addPlay(ann, 280)
advance(25)
local cashMin = Rewards.MinCashPerMinute
local function claimed(p)
	return table.concat(stateOf(p).PlayClaimed, ",")
end
local realAddCash = DS.AddCash
DS.AddCash = function()
	error("DataStoreService: request failed (faux, banc promesses)", 0)
end
local cash0 = dataOf(ann).Cash
clearLog()
claimPlay(ann, 5)
DS.AddCash = realAddCash
local errEvents = eventsWith(ann, "RewardClaim", "Gift - Error")
local rewardWarns = warnsWith("erreur pendant le don")
check(dataOf(ann).Cash == cash0, "rien versé pendant la panne")
if ON then
	check(claimed(ann) == "", `palier 5 min PAS noté (« {claimed(ann)} »)`)
	check(#errEvents == 1 and field(errEvents[1], 1) == "Source - Playtime" and field(errEvents[1], 2) == "Sku - Playtime5", `RewardClaimed Gift - Error ({#errEvents})`)
	check(#notifies(ann, Fix.Messages.RewardRetry) == 1, "joueur prévenu : « your gift wasn't claimed. Try again. »")
	check(#rewardWarns == 1 and noName(rewardWarns, "Ann"), `un avertissement, sans nom de joueur ({rewardWarns[1]})`)
else
	check(claimed(ann) == "5", "coupé : noté quand même, comme avant")
	check(#errEvents == 0 and #eventsOf(ann, "RewardClaim") == 0, "coupé : aucun RewardClaimed, comme avant")
	check(anyName(rewardWarns, "Ann"), "coupé : avertissement d'avant, avec le nom")
end
claimPlay(ann, 5)
if ON then
	check(claimed(ann) == "5" and dataOf(ann).Cash == cash0 + 2 * cashMin, `nouvel essai, panne finie : versé une fois (+{dataOf(ann).Cash - cash0})`)
	check(#eventsWith(ann, "RewardClaim", "Gift - Cash") == 1, "RewardClaimed Gift - Cash une fois")
else
	check(dataOf(ann).Cash == cash0, "coupé : nouvel essai refusé (déjà noté), rien versé (le défaut d'avant)")
end
claimPlay(ann, 5)
check(dataOf(ann).Cash == (if ON then cash0 + 2 * cashMin else cash0) and #eventsWith(ann, "RewardClaim", "Gift - Error") == (if ON then 1 else 0), "3e demande : rien de plus, aucun événement de plus")

section("4b récompense : don à moitié fait (objet rangé puis erreur)")
addPlay(ann, 700)
local realZoneBox = US.GiveZoneBoxItem
US.GiveZoneBoxItem = function(...)
	local a, b, c, d = realZoneBox(...)
	error("IndexService: échec après le don (faux, banc promesses)", 0)
	return a, b, c, d
end
local items0 = countKeys(dataOf(ann).Items)
local tier15 = nil -- repéré par ses minutes : 4 paliers (Playtime) ou 7 (Playtime7, L-732 : 10 min est le 2e)
for _, tier in Rewards.Playtime do
	if tier.Minutes == 15 then
		tier15 = tier
	end
end
check(tier15 ~= nil and tier15.Reward.Kind == "ZoneBox" and tier15.Reward.Rule == "BestZone", "palier 15 min = colis de la meilleure zone")
claimPlay(ann, 15)
US.GiveZoneBoxItem = realZoneBox
check(countKeys(dataOf(ann).Items) == items0 + 1, `un objet rangé ({countKeys(dataOf(ann).Items) - items0})`)
check(claimed(ann) == "5,15", `palier 15 min noté malgré l'erreur : jamais deux fois (« {claimed(ann)} »)`)
if ON then
	check(#eventsWith(ann, "RewardClaim", "Gift - ErrorPartial") == 1 and #notifies(ann, Fix.Messages.RewardPartial) == 1, "RewardClaimed Gift - ErrorPartial, joueur prévenu")
end
claimPlay(ann, 15)
check(countKeys(dataOf(ann).Items) == items0 + 1, "nouvel essai : pas de 2e objet")

---------------------------------------------------------------- 5. rangement : contrôle d'inventaire en erreur
-- Régressions attrapées : erreur traitée comme un inventaire plein (objet perdu, le défaut d'avant) ; un avertissement
-- à chaque tour (Error Report noyé) ; objet jamais rangé après la panne ; vrai inventaire plein changé.
local function itemOfZone(z)
	for _, item in Items.List do
		if item.Zone == z and not item.TutorialOnly and not item.OutOfDraw then
			return item
		end
	end
	error(`aucun objet en zone {z}`)
end
local function carryHome(p, storeId)
	local def = itemOfZone(1)
	moveTo(p, CORRIDOR)
	advance(0.05)
	CarryService.Give(p, { Kind = "NPCItem", ItemId = def.Id, Rarity = def.Rarity, Zone = 1, StoreId = storeId, SlotId = storeId .. "/01", Weight = 10 })
	advance(0.3)
	moveTo(p, refsOfShop(shopOf(p)).center)
end
local function endsOf(p)
	local out = {}
	for _, e in CARRY_ENDS do
		if e.player == p then
			table.insert(out, e)
		end
	end
	return out
end
section("5 rangement : contrôle d'inventaire en erreur")
local dan = join("Dan", newProfile8(), 86)
advance(2)
local realRoom = DSP.HasInventoryRoom
DSP.HasInventoryRoom = function()
	error("DataStoreService: request failed (faux, banc promesses)", 0)
end
local itemsD = countKeys(dataOf(dan).Items)
clearLog()
carryHome(dan, "Store_1")
advance(3) -- plusieurs tours de stowArrivals
local roomWarns = warnsWith("contrôle d'inventaire en erreur")
if ON then
	check(CarryService.IsCarrying(dan) and #endsOf(dan) == 0, "objet gardé sur la tête (portage pas fini)")
	check(countKeys(dataOf(dan).Items) == itemsD and #notifies(dan, "inventory is full") == 0, "rien rangé, pas de faux « inventory full »")
	check(#roomWarns == 1 and noName(roomWarns, "Dan"), `un seul avertissement malgré plusieurs tours, sans nom ({#roomWarns})`)
	DSP.HasInventoryRoom = realRoom
	advance(1)
	local ends = endsOf(dan)
	check(countKeys(dataOf(dan).Items) == itemsD + 1 and #ends == 1 and ends[1].result == "Consumed", "panne finie : objet rangé au tour suivant, portage fini une fois (Consumed)")
else
	local ends = endsOf(dan)
	check(#ends == 1 and ends[1].reason == "InventoryFull" and not CarryService.IsCarrying(dan), "coupé : pris pour un inventaire plein (InventoryFull), comme avant")
	check(countKeys(dataOf(dan).Items) == itemsD and #notifies(dan, "inventory is full") == 1 and #roomWarns == 0, "coupé : objet perdu, message « inventory full », aucun avertissement (le défaut d'avant)")
	DSP.HasInventoryRoom = realRoom
end

-- Cantin 14/12 (CarryNeverLost) : allumé, l'objet rapporté est rangé au-delà du plafond, sans message ; coupé (passe off) : refus.
section("5b rangement : inventaire vraiment plein")
DSP.HasInventoryRoom = function()
	return false
end
local endsBefore = #endsOf(dan)
local itemsF = countKeys(dataOf(dan).Items)
local fullBefore = #notifies(dan, "inventory is full")
carryHome(dan, "Store_2")
advance(1)
DSP.HasInventoryRoom = realRoom
local endsF = endsOf(dan)
if ON then
	check(#endsF == endsBefore + 1 and endsF[#endsF].result == "Consumed" and not CarryService.IsCarrying(dan), "CarryNeverLost : portage fini une fois (Consumed)")
	check(countKeys(dataOf(dan).Items) == itemsF + 1 and #notifies(dan, "inventory is full") == fullBefore, "CarryNeverLost : un seul objet rangé en plus, aucun message « inventory full »")
else
	check(#endsF == endsBefore + 1 and endsF[#endsF].reason == "InventoryFull" and not CarryService.IsCarrying(dan), "coupé : portage fini « InventoryFull »")
	check(countKeys(dataOf(dan).Items) == itemsF and #notifies(dan, "inventory is full") == fullBefore + 1, "coupé : rien rangé, message « inventory full »")
end

---------------------------------------------------------------- 6. Mark, Price, table de vérité
-- Régression attrapée : un champ de don absent de l'empreinte (arme, trail, potion…) → don à moitié fait pris pour
-- « rien donné » → réclamation rejouable → don en double.
section("6 PromiseFixes.Mark : chaque genre de don change l'empreinte")
local function base()
	return { Cash = 10, Items = { a = {} }, PotionStock = { Money = 1 }, Boosts = { Cash = 5 }, Tools = { Owned = { "Fists" } }, Cosmetics = { Trails = {}, Auras = {} } }
end
local m0 = Fix.Mark(base())
check(m0 == Fix.Mark(base()) and Fix.Mark(nil) == "", "même profil : même empreinte ; nil : vide")
local changes = {
	Cash = function(d) d.Cash = 11 end,
	Items = function(d) d.Items.b = {} end,
	Potions = function(d) d.PotionStock.Money = 2 end,
	Boost = function(d) d.Boosts.Cash = 6 end,
	Tools = function(d) table.insert(d.Tools.Owned, "Crowbar") end,
	Trails = function(d) table.insert(d.Cosmetics.Trails, "Wind") end,
	Auras = function(d) table.insert(d.Cosmetics.Auras, "Fire") end,
}
for name, change in changes do
	local d = base()
	change(d)
	check(Fix.Mark(d) ~= m0, `don {name} : empreinte changée`)
end
check(Fix.Price({ product = { Price = 19 } }) == 19 and Fix.Price({ product = { Price = 5 }, pack = { Price = 99 } }) == 99 and Fix.Price({ product = { Price = 5 }, tier = { Price = 15 } }) == 15 and Fix.Price(nil) == 0, "Price : lot, palier, sinon produit ; illisible 0")

section("7 PromiseFixes.On : interrupteurs PROD et DEV")
local function onFor(prod, dev, isDev)
	local root = folder(nil, `PF_{tostring(prod)}_{tostring(dev)}_{tostring(isDev)}`)
	local config = folder(root, "Config")
	local fkey = `stub/pf/{root.Name}/Features`
	local pkey = `stub/pf/{root.Name}/ProductIds`
	SOURCES[fkey] = `return \{ PromiseFixes = {tostring(prod)}, PromiseFixesDev = {tostring(dev)} \}`
	SOURCES[pkey] = `return \{ IsDev = {tostring(isDev)} \}`
	moduleScript(config, "Features", fkey)
	moduleScript(config, "ProductIds", pkey)
	local m = moduleScript(root, "PromiseFixes", "shared/PromiseFixes.luau")
	return requireModule(m, "server")
end
check(onFor(false, false, false).On() == false and onFor(false, false, true).On() == false, "tout éteint : coupé partout")
check(onFor(false, true, false).On() == false, "PROD avec PromiseFixesDev seul (le fichier) : coupé")
check(onFor(false, true, true).On() == true, "jeu DEV avec PromiseFixesDev : allumé")
check(onFor(true, false, false).On() == true, "PromiseFixes : allumé partout")
local who = { Name = "Zed" }
check(onFor(false, false, false).Who(who) == "Zed : " and onFor(true, false, false).Who(who) == "", "Who : « Zed : » coupé, rien allumé")

summary(`scénario promesses serveur {PF_PASS}`)
