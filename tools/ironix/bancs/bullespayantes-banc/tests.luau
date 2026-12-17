--!nocheck
-- Banc bullespayantes (12/12, décision de Cantin, demande de Clément ; Features.BubblesPaid) : bulles du tapis payantes
-- dès ×10. Vrais BubbleService, MonetizationService, DataService, StatsService sur le faux Roblox d'a53 (comme promesses).
-- Passe BP_PASS (run.sh) :
--   on    BubblesPaid allumé ; Ids de banc Bubble10 = 8010, Bubble20 = 8020, Bubble50 = 8050, Bubble100 = 0 (pas créé) ;
--   id0   BubblesPaid allumé, tous les Ids à 0 (produits pas créés) ;
--   off   BubblesPaid et BubblesPaidDev coupés, Ids de banc comme « on » (seul l'interrupteur change).
-- Tapis simulé : TrainingService.IsTraining = TRAINING[joueur] (setup266) ; BubbleBoost, BubbleMultiplier et
-- GainPerSecond remplacés ici (bonus noté dans BOOSTS ; RHYTHM = false : rythme coupé, BubbleBoost refuse).
-- Revue pr-test-analyzer : chaque section dit quelle régression elle attrape.
local PASS = BP_PASS
local PAID = PASS ~= "off"
local IDS = PASS ~= "id0"
moduleScript(SERVICES, "CosmeticService", "server/Services/CosmeticService.luau")
moduleScript(SERVICES, "BubbleService", "server/Services/BubbleService.luau")
advance(1000)
startServer()
local BS = serverModule("BubbleService")
local MS = serverModule("MonetizationService")
local TS = serverModule("TrainingService")
local Mon = sharedModule("Config/Monetization")
local Bubbles = sharedModule("Config/Bubbles")

RHYTHM = true
local ACTIVE = {}
local BOOSTS = {}
TS.BubbleBoost = function(player, multiplier, credits)
	if not RHYTHM or not TRAINING[player] then
		return false
	end
	table.insert(BOOSTS, { player = player, m = multiplier, c = credits })
	ACTIVE[player] = math.max(multiplier, ACTIVE[player] or 1)
	return true
end
TS.BubbleMultiplier = function(player)
	return ACTIVE[player] or 1
end
TS.GainPerSecond = function()
	return 7
end
local realDraw = BS.Draw

local function decision(entry)
	settle(entry, 10)
	local d = entry.decision
	return if type(d) == "table" or type(d) == "userdata" then d.Name else tostring(d)
end
local function spawnsOf(player)
	return remotes("BubbleSpawn", function(e)
		return e.to == player
	end)
end
local function gonesOf(player, reason)
	return remotes("BubbleGone", function(e)
		return e.to == player and (reason == nil or e.args[2] == reason)
	end)
end
local function promptsOf(player)
	local out = {}
	for _, p in MARKET.prompts do
		if p.player == player and p.kind == "Product" then
			table.insert(out, p)
		end
	end
	return out
end
local function boostsOf(player)
	local out = {}
	for _, b in BOOSTS do
		if b.player == player then
			table.insert(out, b)
		end
	end
	return out
end
local function owed(player)
	local list = dataOf(player).PaidBubbleBoosts
	return if type(list) == "table" then #list else 0
end
local function speedOf(player)
	return dataOf(player).Stats.Speed
end
local function forceNext(multiplier, key)
	BS.Draw = function()
		return multiplier, key
	end
end
local function waitSpawn(player, seconds)
	local before = #spawnsOf(player)
	local waited = 0
	while waited < (seconds or 8) do
		advance(0.1)
		waited += 0.1
		local list = spawnsOf(player)
		if #list > before then
			return list[#list]
		end
	end
	return nil
end
local function bubbleById(player, id)
	for _, b in BS.GetBubbles(player) do
		if b.id == id then
			return b
		end
	end
	return nil
end
-- Profil sauvegardé (faux DataStore) qui contient le reçu `purchaseId`.
local function savedWith(purchaseId)
	for _, data in SAVED do
		if type(data.Purchases) == "table" and data.Purchases[purchaseId] ~= nil then
			return data
		end
	end
	return nil
end
local function near(a, b)
	return type(a) == "number" and math.abs(a - b) < 1e-9
end

---------------------------------------------------------------- 0. réglages
-- Régressions attrapées : total des chances ≠ 100 ; ×10 ou ×20 encore gratuits dans la table payante ; l'ancienne table
-- changée (coupé ≠ avant) ; prix ou clés faux ; Ids pas posés ; interrupteur pas suivi par Monetization.
section(`0 réglages (passe {PASS})`)
do
	local total, freeBig = 0, false
	local byM = {}
	for _, c in Bubbles.PaidChances do
		total += c.Percent
		byM[c.Multiplier] = c
		if c.Multiplier >= Bubbles.PaidFrom and c.ProductKey == nil then
			freeBig = true
		end
	end
	check(near(total, 100), `PaidChances : total 100 ({total})`)
	check(not freeBig, "PaidChances : aucune bulle gratuite à partir de ×PaidFrom")
	check(byM[2] and near(byM[2].Percent, 54.7) and byM[2].ProductKey == nil, `×2 gratuite à 54,7 % ({byM[2] and byM[2].Percent})`)
	check(byM[10] and byM[10].Percent == 2 and byM[10].ProductKey == "Bubble10" and byM[20] and byM[20].Percent == 0.5 and byM[20].ProductKey == "Bubble20", "×10 (2 %) et ×20 (0,5 %) payantes")
	check(byM[50] and byM[50].Percent == 0.2 and byM[100] and byM[100].Percent == 0.1, "×50 (0,2 %) et ×100 (0,1 %) payantes")
	local old, oldTotal = {}, 0
	for _, c in Bubbles.Chances do
		old[c.Multiplier] = c.Percent
		oldTotal += c.Percent
	end
	check(#Bubbles.Chances == 7 and old[2] == 55 and old[10] == 2 and old[20] == 0.5 and near(oldTotal, 100), "Chances (coupé) : la table d'avant, intacte")
	local prices = {}
	for _, o in Mon.BubblesPaid.Offers do
		prices[o.Key] = o.Price
	end
	check(prices.Bubble10 == 3 and prices.Bubble20 == 5 and prices.Bubble50 == 9 and prices.Bubble100 == 19, "prix 3, 5, 9, 19 (Cantin, 12/12 soir)")
	check(Mon.BubblesPaid.Live == PAID, `Monetization.BubblesPaid.Live = {tostring(Mon.BubblesPaid.Live)} (attendu {tostring(PAID)})`)
	local by = Mon.BubblesPaid.ByKey
	if IDS then
		check(by.Bubble10.Id == 8010 and by.Bubble20.Id == 8020 and by.Bubble50.Id == 8050 and by.Bubble100.Id == 0, "Ids de banc posés (Bubble100 pas créé)")
	else
		check(by.Bubble10.Id == 0 and by.Bubble20.Id == 0 and by.Bubble50.Id == 0 and by.Bubble100.Id == 0, "tous les Ids à 0")
	end
end

---------------------------------------------------------------- 1. tirage
-- Régressions attrapées : coupé, un tirage différent d'avant (un seul roll qui change) ; allumé, une ×10 gratuite, une
-- bulle dont le produit n'existe pas (Id 0) tirée, une chance mal remise à l'échelle.
section("1 tirage")
do
	local maxM, freeBig, keys, notSold = 0, false, {}, false
	for step = 0, 9999 do
		local roll = step / 100
		local m, key = realDraw(roll)
		maxM = math.max(maxM, m)
		if m >= Bubbles.PaidFrom and key == nil then
			freeBig = true
		end
		if key then
			keys[key] = (keys[key] or 0) + 1
			local offer = Mon.BubblesPaid.ByKey[key]
			if offer == nil or offer.Id == 0 then
				notSold = true
			end
		end
	end
	if not PAID then
		local expect = { { 0, 2 }, { 54.99, 2 }, { 55, 3 }, { 76.99, 3 }, { 77, 4 }, { 93.99, 5 }, { 97.49, 7 }, { 97.5, 10 }, { 99.49, 10 }, { 99.5, 20 }, { 99.999, 20 } }
		local ok, bad = true, ""
		for _, pair in expect do
			local m, key = realDraw(pair[1])
			if m ~= pair[2] or key ~= nil then
				ok = false
				bad ..= ` {pair[1]}→{m}`
			end
		end
		check(ok, `coupé : tirage d'avant, exactement (×10 et ×20 gratuits){bad}`)
		check(next(keys) == nil, "coupé : aucune bulle payante tirée")
	elseif IDS then
		check(not freeBig, "allumé : aucune bulle gratuite à partir de ×10")
		check(not notSold, "allumé : aucune bulle dont le produit n'est pas créé")
		check(keys.Bubble10 ~= nil and keys.Bubble20 ~= nil and keys.Bubble50 ~= nil and keys.Bubble100 == nil, "allumé : ×10, ×20, ×50 tirées, jamais ×100 (Id 0)")
		-- 0,2 % sur 99,9 % en vente : ≈ 20 rolls sur 10 000.
		check((keys.Bubble50 or 0) >= 18 and (keys.Bubble50 or 0) <= 22, `allumé : ×50 ≈ 0,2 % remis à l'échelle ({keys.Bubble50} sur 10 000)`)
		local m, key = realDraw(99.999)
		check(m == 50 and key == "Bubble50", `allumé : le haut du tirage est la dernière bulle en vente (×{m})`)
	else
		-- Alignement du 17/12 tard : BubbleSevenPaid allumé partout, la ×7 est payante elle aussi ; tous les Ids à 0, la plus
		-- haute bulle gratuite est ×5 (avant : ×7 gratuite, .avant-alignement).
		check(maxM == 5 and next(keys) == nil, `Ids à 0 : jamais au-delà de ×5, aucune bulle payante (max ×{maxM})`)
	end
end

---------------------------------------------------------------- 2. bulle payante prise sans achat
-- Régressions attrapées : un boost, de la Vitesse ou un boost en attente sans reçu ; la bulle retirée au clic ; aucune
-- fenêtre d'achat, ou celle d'un autre produit ; des fenêtres en rafale ; une bulle payante qui apparaît coupé ou sans
-- produit ; la bulle payante sans son prix.
section("2 bulle payante sans achat")
local ada = join("Ada", newProfile8(), 81)
advance(2)
TRAINING[ada] = true
advance(0.2)
forceNext(50, "Bubble50")
local e50 = waitSpawn(ada)
if PAID and IDS then
	check(e50 ~= nil and e50.args[2] == 50 and e50.args[4] == 9, `bulle ×50 envoyée avec son prix 9 ({e50 and e50.args[2]}, {e50 and tostring(e50.args[4])})`)
	local id = e50 and e50.args[1]
	local speed0 = speedOf(ada)
	advance(0.5)
	local ok, why = BS.Claim(ada, id)
	check(ok == false and why == "Prompted", `clic : fenêtre d'achat, rien donné ({tostring(ok)}, {tostring(why)})`)
	local p = promptsOf(ada)
	check(#p == 1 and p[1].id == 8050, `fenêtre du produit Bubble50 (8050) ({#p}, {p[1] and p[1].id})`)
	check(#boostsOf(ada) == 0 and owed(ada) == 0 and speedOf(ada) == speed0, "sans reçu : ni boost, ni attente, ni Vitesse")
	check(bubbleById(ada, id) ~= nil and #gonesOf(ada) == 0, "la bulle reste à l'écran")
	advance(0.2)
	fireAs(ada, "ClaimBubble", id)
	flush()
	check(#promptsOf(ada) == 1, "2e clic tout de suite : pas de 2e fenêtre (PaidPromptGap)")
	advance(1.6)
	fireAs(ada, "ClaimBubble", id)
	flush()
	check(#promptsOf(ada) == 2, "clic après PaidPromptGap : une 2e fenêtre")
	advance(Bubbles.Lifetime + 0.5)
	check(#gonesOf(ada, "Expired") == 1 and #boostsOf(ada) == 0 and owed(ada) == 0 and speedOf(ada) == speed0, "expirée sans achat : rien donné")
	local okU, whyU = BS.Claim(ada, "B99999")
	check(okU == false and whyU == "Unknown", "bulle inventée : refusée")
	forceNext(100, "Bubble100")
	check(waitSpawn(ada) == nil, "×100 (Id 0) forcée : jamais envoyée")
else
	check(e50 == nil, `bulle payante forcée : jamais envoyée ({if PAID then "Ids à 0" else "coupé"})`)
	check(#promptsOf(ada) == 0, "aucune fenêtre d'achat")
end
-- Bulle ×10 tirée : payante allumé, gratuite coupé (comme avant).
forceNext(10, if PAID then "Bubble10" else nil)
local e10 = waitSpawn(ada)
if PAID and IDS then
	check(e10 ~= nil and e10.args[4] == 3, "×10 payante : prix 3")
elseif PAID then
	check(e10 == nil, "Ids à 0 : ×10 payante jamais envoyée")
else
	check(e10 ~= nil and e10.args[4] == nil, "coupé : ×10 envoyée sans prix (gratuite)")
	advance(0.5)
	local ok, gain = BS.Claim(ada, e10 and e10.args[1])
	local b = boostsOf(ada)
	check(ok == true and gain == 0 and #b == 1 and b[1].m == 10 and b[1].c == Bubbles.BoostCreditsBig, "coupé : ×10 gratuite, bonus ×10 sur BoostCreditsBig crédits, comme avant")
	check(#promptsOf(ada) == 0, "coupé : aucune fenêtre d'achat")
	ACTIVE[ada] = nil
end
-- Bulle gratuite ×3 : toujours gratuite.
forceNext(3, nil)
local e3 = waitSpawn(ada, 15) -- la ×10 encore à l'écran (MaxAtOnce = 1) doit d'abord expirer
advance(0.5)
local n3 = #boostsOf(ada)
local ok3, why3 = BS.Claim(ada, e3 and e3.args[1])
local b3 = boostsOf(ada)
check(e3 ~= nil and e3.args[4] == nil and ok3 == true and #b3 == n3 + 1 and b3[#b3].m == 3 and b3[#b3].c == Bubbles.BoostCredits, `×3 : gratuite, bonus ×3 sur BoostCredits crédits ({e3 and e3.args[2]}, {tostring(ok3)}, {tostring(why3)}, {#b3 - n3})`)
ACTIVE[ada] = nil
BS.Draw = function()
	return 2, nil
end

---------------------------------------------------------------- 3. achat
-- Régressions attrapées : reçu accepté sans boost ; boost donné deux fois au rappel du même reçu ; multiplicateur ou
-- crédits faux (autre règle que les gratuites) ; boost payé qui écrase un bonus en cours ; bulle payée qui reste à
-- l'écran ; boost pas sauvegardé avec le reçu.
section("3 achat")
if IDS then
	local r1
	local idShown
	if PAID then
		forceNext(20, "Bubble20")
		local e20 = waitSpawn(ada)
		idShown = e20 and e20.args[1]
		advance(0.5)
		BS.Claim(ada, idShown)
		BS.Draw = function()
			return 2, nil
		end
	end
	local before = #boostsOf(ada)
	r1 = decision(receipt(ada, 8020, "BP-R1"))
	local b = boostsOf(ada)
	check(r1 == "PurchaseGranted", `reçu Bubble20 : PurchaseGranted ({r1})`)
	check(#b == before + 1 and b[#b].m == 20 and b[#b].c == Bubbles.BoostCreditsBig, `boost ×20 sur BoostCreditsBig crédits, une fois ({#b - before})`)
	check(owed(ada) == 0, "appliqué tout de suite (sur le tapis, aucun bonus en cours)")
	if PAID then
		local gone = gonesOf(ada, "Claimed")
		check(#gone >= 1 and gone[#gone].args[1] == idShown and bubbleById(ada, idShown) == nil, "la bulle ×20 payée part (Claimed)")
	end
	check(#notifies(ada, "×20 Speed bubble") == 1, "joueur prévenu")
	local saved = savedWith("BP-R1")
	check(saved ~= nil, "reçu sauvegardé")
	local r1b = decision(receipt(ada, 8020, "BP-R1"))
	check(r1b == "PurchaseGranted" and #boostsOf(ada) == before + 1 and owed(ada) == 0, "reçu BP-R1 rappelé : rien de plus")
	-- 2e achat pendant le bonus ×20 : attend, puis ×10 (jamais écrasé ni perdu).
	local r2 = decision(receipt(ada, 8010, "BP-R2"))
	check(r2 == "PurchaseGranted" and owed(ada) == 1 and #boostsOf(ada) == before + 1, "achat ×10 pendant le bonus ×20 : en attente")
	local s2 = savedWith("BP-R2")
	check(s2 ~= nil and type(s2.PaidBubbleBoosts) == "table" and #s2.PaidBubbleBoosts == 1 and s2.PaidBubbleBoosts[1].Multiplier == 10, "boost en attente sauvegardé avec son reçu")
	ACTIVE[ada] = nil
	advance(0.2)
	local b2 = boostsOf(ada)
	check(#b2 == before + 2 and b2[#b2].m == 10 and b2[#b2].c == Bubbles.BoostCreditsBig and owed(ada) == 0, "bonus fini : ×10 appliqué ensuite")
	ACTIVE[ada] = nil
else
	local r = decision(receipt(ada, 8020, "BP-R1"))
	check(r == "NotProcessedYet" and owed(ada) == 0, `Ids à 0 : produit pas vendu ici, reçu refusé ({r})`)
end

---------------------------------------------------------------- 4. joueur parti du tapis
-- Régressions attrapées : boost perdu (ou appliqué hors du tapis) quand le joueur est descendu, a quitté le jeu ou que
-- la bulle a disparu ; boost appliqué deux fois au retour.
section("4 joueur parti du tapis")
if IDS then
	TRAINING[ada] = false
	advance(0.2)
	local before = #boostsOf(ada)
	local r3 = decision(receipt(ada, 8050, "BP-R3"))
	check(r3 == "PurchaseGranted" and owed(ada) == 1 and #boostsOf(ada) == before, "descendu : reçu accepté, boost gardé, pas appliqué")
	check(#notifies(ada, "saved") >= 1, "joueur prévenu (gardé pour la prochaine séance)")
	advance(5)
	check(owed(ada) == 1 and #boostsOf(ada) == before, "toujours gardé 5 s plus tard")
	TRAINING[ada] = true
	advance(0.2)
	local b = boostsOf(ada)
	check(#b == before + 1 and b[#b].m == 50 and owed(ada) == 0, "remonté sur le tapis : ×50 appliqué une fois")
	ACTIVE[ada] = nil
	-- Parti du jeu avec un boost en attente : retrouvé au retour.
	TRAINING[ada] = false
	local r4 = decision(receipt(ada, 8010, "BP-R4"))
	check(r4 == "PurchaseGranted" and owed(ada) == 1, "reçu BP-R4 hors du tapis : en attente")
	leave(ada)
	advance(1)
	local ada2 = join("Ada", nil, 81)
	advance(2)
	check(owed(ada2) == 1, "retour au jeu : le boost payé est toujours là")
	TRAINING[ada2] = true
	advance(0.2)
	local b4 = boostsOf(ada2)
	check(#b4 == 1 and b4[1].m == 10 and owed(ada2) == 0, "appliqué à la 1re seconde de tapis")
	ACTIVE[ada2] = nil
	ada = ada2
end

---------------------------------------------------------------- 5. rythme coupé
-- Régressions attrapées : boost payé perdu quand le rythme du tapis est coupé ; gain faux ; gain sans annonce.
section("5 rythme coupé : gain d'un coup")
if IDS then
	RHYTHM = false
	TRAINING[ada] = true
	local speed0 = speedOf(ada)
	local r5 = decision(receipt(ada, 8010, "BP-R5"))
	advance(0.2)
	local g = gonesOf(ada, "Claimed")
	local last = g[#g]
	check(r5 == "PurchaseGranted" and speedOf(ada) == speed0 + 70 and owed(ada) == 0, `×10 : +70 Speed (7 × 10) d'un coup ({speedOf(ada) - speed0})`)
	check(last ~= nil and string.sub(last.args[1], 1, 1) == "P" and last.args[3] == 70, "annoncé au client (BubbleGone Claimed, gain 70)")
	RHYTHM = true
end

---------------------------------------------------------------- 6. crochet de test Studio
-- Régressions attrapées : le crochet MonetizationTest ne connaît pas les bulles payantes (recette de Play impossible tant
-- que les produits ne sont pas créés) ; il marche interrupteur coupé.
section("6 crochet MonetizationTest")
do
	TRAINING[ada] = true
	ACTIVE[ada] = nil
	local before = #boostsOf(ada)
	Workspace:SetAttribute("MonetizationTest", "Ada Bubble100")
	flush()
	advance(1)
	local b = boostsOf(ada)
	if PAID then
		check(#b == before + 1 and b[#b].m == 100 and b[#b].c == Bubbles.BoostCreditsBig, "« Ada Bubble100 » (Id 0) : boost ×100 donné par le chemin du reçu")
	else
		check(#b == before and owed(ada) == 0, "coupé : le crochet ne donne rien")
	end
end

summary(`scénario bullespayantes {PASS}`)
