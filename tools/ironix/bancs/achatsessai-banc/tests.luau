--!nocheck
-- Banc achatsessai : passes et bouchons dans run.sh. Ids du DEV en littéraux (Config/ProductIds) ; attendus écrits à la main.
local PASS = AE_PASS
local TIER64, LUCK64, STANDS = 2132330276, 2133250349, 2100029033 -- gamepasses ×64 Cash, ×64 Luck, +4 Displays
local LUCKS2, LUCKS4 = 3743231996, 3743232055 -- Server Luck ×2 et ×4
local CASH60, CRATE1, OPEN1 = 3735787436, 0, 3735788091
WEEKLY = {}
SOURCES["stub/Weekly"] = [==[
return { AddRobux = function(player, price) table.insert(WEEKLY, { player = player, price = price }) end }
]==]
moduleScript(SERVICES, "WeeklyLeaderboardService", "stub/Weekly")
if PASS == "publie" then
	PROD_SERVER = true -- RunService:IsStudio() = false
end

advance(1000)
local MS = serverModule("MonetizationService")
local CHANGED = {} -- écouteurs d'un interrupteur changé à chaud
MS.Audit.live = setmetatable({ OnChanged = function(fn) table.insert(CHANGED, fn) return function() end end }, { __index = MS.Audit.live })
startServer()
local DS = serverModule("DataService")
local Mon = sharedModule("Config/Monetization")
CRATE1 = Mon.Crate.Packs[1].Id
local WS = games.server:GetService("Workspace")

local function ask(player, id, isPass) -- le client demande (remote), comme RobuxShopController
	fireAs(player, "TestPurchase", id, isPass)
	advance(3)
end
local function data(player)
	return DS.Get(player)
end
local function sum(player) -- tout ce qu'un achat peut écrire : la trace d'un reçu, d'une dette, d'un blocage, d'un gamepass
	local d = data(player)
	return countKeys(d.Purchases) + countKeys(d.PendingGrants or {}) + countKeys(d.HeldReceipts or {})
end
local function passNote(player, key)
	local passes = data(player).Monetization.Passes
	return if passes then passes[key] else nil
end
local function delivered()
	local n = 0
	for _, player in Players:GetPlayers() do
		n += #eventsOf(player, "RobuxDelivered")
	end
	return n
end
local function cash(player)
	return data(player).Cash
end

if PASS == "on" then
	section("Studio, place du DEV : achat d'essai livré, sans fenêtre de Roblox ni trace d'un vrai achat")
	check(WS:GetAttribute("TestPurchases") == true, "le serveur annonce les achats d'essai aux clients")
	local ana = join("Ana", newProfile8(), 401)
	advance(3)
	check(MS.HasPass(ana, "CashTier64") == false, "×64 Cash pas possédé au départ")
	ask(ana, TIER64, true)
	check(MS.HasPass(ana, "CashTier64") and ana:GetAttribute("PassCashTier64") == true and #notifies(ana, "unlocked!") == 1, "×64 Cash : possédé, un seul message")
	ask(ana, TIER64, true)
	check(#notifies(ana, "unlocked!") == 1, "déjà possédé : rien de plus")
	check(passNote(ana, "CashTier64") ~= true, `gamepass jamais noté dans le profil ({tostring(passNote(ana, "CashTier64"))})`)

	local before = cash(ana)
	ask(ana, CASH60, false)
	local first = cash(ana) - before
	check(first > 0, `pack d'argent : +{first}`)
	ask(ana, CASH60, false)
	check(math.abs(cash(ana) - before - 2 * first) < 1, "racheté : donné une fois de plus, pas deux")
	advance(120, 0.5)
	check(math.abs(cash(ana) - before - 2 * first) < 1, "deux minutes plus tard : rien de plus")
	check(sum(ana) == 0, `ni reçu, ni dette, ni blocage dans le profil ({sum(ana)})`)
	check(#WEEKLY == 0 and delivered() == 0, `ni classement TOP ROBUX WEEK ({#WEEKLY}), ni vente comptée ({delivered()})`)
	check(#MARKET.prompts == 0, "aucune fenêtre de Roblox")

	section("fenêtres ouvertes par le serveur")
	check(MS.TestBuy.prompt(ana, OPEN1, false) == true and #MARKET.prompts == 0, "achat d'essai à la place de la fenêtre")
	advance(3)
	local Shop = serverModule("ShopService")
	local level = Shop.TreadmillLevel(ana)
	fireAs(ana, "PromptLevelSkip")
	advance(3)
	check(#MARKET.prompts == 0 and Shop.TreadmillLevel(ana) == level + 1, `+1 LEVEL du tapis : niveau {level} puis {Shop.TreadmillLevel(ana)}, aucune fenêtre`)

	local levelNow = Shop.TreadmillLevel(ana)
	local problem = MS.LevelSkip.problem
	MS.LevelSkip.problem = function() return "refus (banc)" end
	fireAs(ana, "PromptLevelSkip")
	advance(3)
	MS.LevelSkip.problem = problem
	check(Shop.TreadmillLevel(ana) == levelNow and MS.LevelSkip.offered[ana] == nil, "+1 LEVEL refusé à la livraison : rien donné, bouton libre")
	fireAs(ana, "PromptLevelSkip")
	advance(3)
	check(Shop.TreadmillLevel(ana) == levelNow + 1, "essai suivant, tout de suite : livré")

	section("départ juste après l'achat")
	local gil = join("Gil", newProfile8(), 405)
	advance(3)
	local gilCash = cash(gil)
	fireAs(gil, "TestPurchase", CASH60, false)
	flush()
	local gilAfter = cash(gil)
	check(gilAfter > gilCash and sum(gil) == 0, "livré, et rien de noté avant même la sauvegarde")
	leave(gil)
	advance(5)
	local kept = SAVED.Player_405
	check(kept ~= nil and kept.Cash == gilAfter and countKeys(kept.Purchases) == 0 and countKeys(kept.PendingGrants or {}) == 0, "profil sauvegardé : l'argent, aucun reçu (jamais pris pour un payeur)")

	section("refus du serveur : les mêmes par TestPurchase que par l'invite normale")
	local zoe = join("Zoe", newProfile8(), 406)
	advance(3)
	local Display = serverModule("DisplayService")
	local open = Display.ExtraStandsOpen
	Display.ExtraStandsOpen = function() return false end
	local said = #notifies(zoe)
	ask(zoe, STANDS, true)
	check(MS.HasPass(zoe, "ExtraStands") == false and #notifies(zoe) == said + 1, `+4 Displays, étage fermé : refusé, un message ({#notifies(zoe) - said})`)
	Display.ExtraStandsOpen = function() return true end
	ask(zoe, STANDS, true)
	Display.ExtraStandsOpen = open
	check(MS.HasPass(zoe, "ExtraStands"), "+4 Displays, étage ouvert : donné")
	check(Mon.ServerOfferHidden("ServerLuck2") == true, "offres de serveur retirées dans ce jeu")
	ask(zoe, LUCKS2, false)
	check(WS:GetAttribute(Mon.ServerLuck.Attribute) == nil, "Server Luck retirée : rien")

	section("le client ne décide de rien")
	local ben = join("Ben", newProfile8(), 402)
	advance(3)
	local was = cash(ben)
	for _, bad in { { 1, false }, { 1, true }, { TIER64, false }, { CASH60, true }, { 3747523541, false } } do -- inconnus, inversés, cadeau
		ask(ben, bad[1], bad[2])
	end
	check(cash(ben) == was and MS.HasPass(ben, "CashTier64") == false and sum(ben) == 0, "Id inconnu, sorte inversée ou cadeau : rien")
	local ada = join("Ada", newProfile8(), 403)
	advance(3)
	local realPolicy = MS.PaidRandomPolicy
	MS.PaidRandomPolicy = function() return "restricted" end
	local items = countKeys(data(ada).Items)
	ask(ada, LUCK64, true)
	ask(ada, CRATE1, false)
	MS.PaidRandomPolicy = realPolicy
	check(CRATE1 ~= 0 and MS.HasPass(ada, "LuckTier64") == false and countKeys(data(ada).Items) == items and sum(ada) == 0, "compte restreint : ni Luck ni caisse, aucune trace")

	section("vrais reçus et fenêtre de Roblox dans Studio : comme avant")
	check(settle(receipt(ben, CASH60, "VRAI-1"), 5) == GRANTED and cash(ben) > was and data(ben).Purchases["VRAI-1"] ~= nil and #WEEKLY == 1 and delivered() == 1, `reçu de Roblox : donné, noté, compté ({#WEEKLY}, {delivered()})`)
	local after = cash(ben)
	check(settle(receipt(ben, CASH60, "VRAI-1"), 5) == GRANTED and cash(ben) == after, "reçu rejoué : rien de plus")
	finishPassPurchase(ben, TIER64, false)
	advance(8)
	check(MS.HasPass(ben, "CashTier64") == false, "fenêtre fermée sans acheter : rien")
	finishPassPurchase(ben, TIER64, true)
	advance(8)
	check(MS.HasPass(ben, "CashTier64") and passNote(ben, "CashTier64") ~= true and #WEEKLY == 1, "fin d'achat d'un écran pas encore branché : donné pour la séance, pas compté")
	leave(ben)
	ben = join("Ben", nil, 402)
	advance(3)
	check(MS.HasPass(ben, "CashTier64") == false, "au retour : le gamepass d'essai est parti")

	section("interrupteur coupé à chaud")
	local on = MS.Audit.on
	MS.Audit.on = function(name) return name ~= "TeamTestPurchases" and on(name) end
	for _, fn in CHANGED do fn("TeamTestPurchasesDev", false) end
	local cut = cash(ben)
	ask(ben, CASH60, false)
	check(WS:GetAttribute("TestPurchases") == nil and cash(ben) == cut, "coupé : l'attribut part (fenêtre de Roblox), demande ignorée")
	MS.Audit.on = on
	for _, fn in CHANGED do fn("TeamTestPurchasesDev", true) end
	check(WS:GetAttribute("TestPurchases") == true, "rallumé : l'attribut revient")
elseif PASS == "offres" then
	section("offres de serveur en boutique : l'escalier par TestPurchase comme par l'invite")
	local ana = join("Ana", newProfile8(), 401)
	advance(3)
	local function luckNow() return WS:GetAttribute(Mon.ServerLuck.Attribute) end
	local said = #notifies(ana)
	ask(ana, LUCKS4, false)
	check(luckNow() == nil and #notifies(ana) == said + 1, `×4 sans ×2 qui tourne : refusé, un message ({tostring(luckNow())}, {#notifies(ana) - said})`)
	ask(ana, LUCKS2, false)
	check(luckNow() == 2, `×2 : donné ({tostring(luckNow())})`)
	ask(ana, LUCKS4, false)
	check(luckNow() == 4, `×4 quand ×2 tourne : donné ({tostring(luckNow())})`)
	check(#MARKET.prompts == 0 and sum(ana) == 0 and #WEEKLY == 0, "aucune fenêtre, rien de noté")
elseif PASS == "coupe" then
	section("interrupteur éteint : comme avant")
	check(WS:GetAttribute("TestPurchases") == nil, "rien d'annoncé aux clients")
	local ana = join("Ana", newProfile8(), 401)
	advance(3)
	local was = cash(ana)
	ask(ana, CASH60, false)
	ask(ana, TIER64, true)
	check(cash(ana) == was and MS.HasPass(ana, "CashTier64") == false, "demande d'essai : rien")
	check(MS.TestBuy.prompt(ana, CASH60, false) == false, "fenêtre du serveur : celle de Roblox")
	finishPassPurchase(ana, TIER64, true)
	advance(8)
	check(MS.HasPass(ana, "CashTier64"), "Studio, fin d'achat de Roblox : gamepass donné, comme le 25/12")
	check(settle(receipt(ana, CASH60, "VRAI-1"), 5) == GRANTED and cash(ana) > was, "reçu de Roblox : donné")
	fireAs(ana, "PromptLevelSkip")
	advance(3)
	check(#MARKET.prompts == 1 and MARKET.prompts[1].kind == "Product", `+1 LEVEL : fenêtre de Roblox ({#MARKET.prompts})`)
else
	section(`{PASS} : interrupteur allumé quand même, rien sans reçu de Roblox`)
	check(WS:GetAttribute("TestPurchases") == nil and MS.TestBuy.on() == false and MS.TestBuy.allowed() == false, "achats d'essai fermés")
	local eve = join("Eve", newProfile8(), 404)
	advance(3)
	local was = cash(eve)
	local cashPass = Mon.PassByKey.CashTier64
	for _, id in { TIER64, cashPass.Id } do
		ask(eve, id, true)
		finishPassPurchase(eve, id, true) -- signal forgé par un client, sans payer
		advance(12)
	end
	for _, id in { CASH60, Mon.ProductByKey.Cash60.Id } do
		ask(eve, id, false)
		taskLib.spawn(MS.TestBuy.ask, eve, id, false)
		MS.TestBuy.prompt(eve, id, false)
		advance(3)
	end
	taskLib.spawn(MS.TestBuy.run, eve, TIER64, true)
	advance(1)
	check(cash(eve) == was and MS.HasPass(eve, "CashTier64") == false and eve:GetAttribute("PassCashTier64") == nil, "ni argent ni gamepass")
	check(sum(eve) == 0 and #WEEKLY == 0, "rien d'écrit")
	if PASS == "publie" then
		check(settle(receipt(eve, CASH60, "VRAI-1"), 5) == GRANTED and cash(eve) > was, "vrai reçu : donné")
		MARKET.owns[404] = { [TIER64] = true }
		finishPassPurchase(eve, TIER64, true)
		advance(8)
		check(MS.HasPass(eve, "CashTier64"), "gamepass vraiment acheté (possédé chez Roblox) : donné")
	end
end
summary(`banc achatsessai {PASS}`)
