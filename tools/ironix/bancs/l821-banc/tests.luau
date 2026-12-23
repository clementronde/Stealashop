--!nocheck
-- Banc l821 (13/12, Clément 12/12 : aucune offre payante pendant le tuto ; Features.TutorialNoPaidOffers /
-- TutorialNoPaidOffersDev). Vrais BubbleService, MonetizationService, DataService, StatsService sur le faux Roblox d'a53
-- (comme bullespayantes ; BubblesPaid allumé, Ids de banc Bubble10 8010, Bubble20 8020, Bubble50 8050, Bubble100 0).
-- Passe BP_PASS (run.sh) :
--   on    TutorialNoPaidOffers (et Dev) allumés : un joueur au tuto (TutorialStep ≠ 0) ne tire ni ne voit de bulle payante ;
--   off   coupés : le tuto ne change rien (bulles payantes comme avant).
-- Chaque section dit quelle régression elle attrape.
local PASS = BP_PASS
local ON = PASS ~= "off"
moduleScript(SERVICES, "CosmeticService", "server/Services/CosmeticService.luau")
moduleScript(SERVICES, "BubbleService", "server/Services/BubbleService.luau")
advance(1000)
startServer()
local BS = serverModule("BubbleService")
local TS = serverModule("TrainingService")
local Mon = sharedModule("Config/Monetization")
local Bubbles = sharedModule("Config/Bubbles")
TS.BubbleBoost = function() return true end
TS.BubbleMultiplier = function() return 1 end
TS.GainPerSecond = function() return 7 end
local realDraw = BS.Draw

local function paidKeys(player)
	local keys, freeBig = {}, false
	for step = 0, 9999 do
		local m, key = realDraw(step / 100, player)
		if key then keys[key] = (keys[key] or 0) + 1 elseif m >= Bubbles.PaidFrom then freeBig = true end
	end
	return keys, freeBig
end
local function promptsOf(player)
	local out = {}
	for _, p in MARKET.prompts do
		if p.player == player and p.kind == "Product" then table.insert(out, p) end
	end
	return out
end

---------------------------------------------------------------- 1. le réglage suit l'interrupteur
-- Régression attrapée : TutorialNoPaidOffers pas branché sur Features ; tuto pas lu par l'attribut TutorialStep.
section(`1 réglage (passe {PASS})`)
check(Mon.TutorialNoPaidOffersAt(3) == ON, `étape 3 : {tostring(ON)}`)
check(Mon.TutorialNoPaidOffersAt(6) == ON, `étape 6 (tapis) : {tostring(ON)}`)
check(Mon.TutorialNoPaidOffersAt(0) == false, "TutorialStep 0 (fini ou pas commencé) : jamais bloqué")
check(Mon.TutorialNoPaidOffersAt(nil) == false, "TutorialStep absent : jamais bloqué")
check(Mon.TutorialNoPaidOffers(nil) == false, "pas de joueur : jamais bloqué")

---------------------------------------------------------------- 2. tirage des bulles
-- Régression attrapée : une bulle payante tirée pour un joueur au tuto (allumé) ; le tirage changé hors tuto ou coupé ;
-- une chance mal remise à l'échelle (tuto : bulles gratuites sous ×10 seulement, Cantin 13/12).
section("2 tirage")
local ada = join("Ada", newProfile8(), 81)
advance(2)
local keysFree = paidKeys(ada) -- TutorialStep absent
check(keysFree.Bubble10 ~= nil and keysFree.Bubble20 ~= nil and keysFree.Bubble50 ~= nil, "hors tuto : bulles payantes tirées")
ada:SetAttribute("TutorialStep", 6)
local keysTuto, freeBig = paidKeys(ada)
if ON then
	check(next(keysTuto) == nil, "tuto, allumé : aucune bulle payante tirée")
	check(not freeBig, "tuto, allumé : ni ×10 ni ×20 gratuits (Cantin 13/12)")
	-- Attendus calculés à la main : bulles gratuites sous ×10 de PaidChances (×2 54,7 ; ×3 22 ; ×4 11 ; ×5 6 ; ×7 3,5 ;
	-- total 97,2), roll remis à l'échelle : bornes 56,28, 78,91, 90,23, 96,40 sur 100.
	local expect = { { 0, 2 }, { 56.2, 2 }, { 56.4, 3 }, { 78.8, 3 }, { 79.0, 4 }, { 90.1, 4 }, { 90.3, 5 }, { 96.3, 5 }, { 96.5, 7 }, { 99.999, 7 } }
	-- BubbleSevenPaid (14/12 ; partout le 17/12, f0cd3ef2) : ×7 payante, donc plus tirée au tuto. Gratuites : ×2 54,7 ; ×3 22 ; ×4 11 ; ×5 6 ;
	-- total 93,7 : bornes 58,38, 81,86, 93,60 sur 100.
	if PASS == "on" then
		expect = { { 0, 2 }, { 58.3, 2 }, { 58.5, 3 }, { 81.8, 3 }, { 81.9, 4 }, { 93.5, 4 }, { 93.7, 5 }, { 99.999, 5 } }
	end
	local ok, bad = true, ""
	for _, pair in expect do
		local m, key = realDraw(pair[1], ada)
		if m ~= pair[2] or key ~= nil then ok = false bad ..= ` {pair[1]}→{m}` end
	end
	check(ok, `tuto, allumé : tirage gratuit sous ×10 exactement{bad}`)
else
	check(keysTuto.Bubble10 ~= nil and keysTuto.Bubble50 ~= nil, "tuto, coupé : bulles payantes tirées comme avant")
end
ada:SetAttribute("TutorialStep", 0)
local keysAfter = paidKeys(ada)
check(keysAfter.Bubble10 ~= nil and keysAfter.Bubble50 ~= nil, "tuto fini (étape 0) : les bulles payantes reviennent")
check(realDraw(99.999) == 50, "sans joueur : tirage payant inchangé (appel de banc)")

---------------------------------------------------------------- 3. bulle payante déjà à l'écran pendant le tuto
-- Régression attrapée : une fenêtre d'achat qui s'ouvre au clic pendant le tuto (allumé) ; plus de fenêtre quand c'est coupé.
section("3 clic pendant le tuto")
TRAINING[ada] = true
advance(0.2)
BS.Draw = function() return 50, "Bubble50" end
local before = #remotes("BubbleSpawn", function(e) return e.to == ada end)
local spawned
for _ = 1, 100 do
	advance(0.1)
	local list = remotes("BubbleSpawn", function(e) return e.to == ada end)
	if #list > before then spawned = list[#list] break end
end
check(spawned ~= nil and spawned.args[4] == 9, "bulle ×50 payante à l'écran (étape 0)")
ada:SetAttribute("TutorialStep", 6)
advance(0.5)
local ok, why = BS.Claim(ada, spawned and spawned.args[1])
if ON then
	check(ok == false and why == "NotForSale" and #promptsOf(ada) == 0, `tuto, allumé : clic refusé, aucune fenêtre d'achat ({tostring(why)}, {#promptsOf(ada)})`)
else
	check(ok == false and why == "Prompted" and #promptsOf(ada) == 1, `tuto, coupé : fenêtre d'achat comme avant ({tostring(why)}, {#promptsOf(ada)})`)
end

summary(`scénario l821 {PASS}`)
