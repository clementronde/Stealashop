--!nocheck
-- Banc l807 (12/12, L-807) : prix Robux à la baisse, échelle ×N Cash (Features.CashTiers) et packs de Speed
-- (Features.SpeedPacks). Vrais MonetizationService, DataService, DisplayService, StatsService sur le faux Roblox d'a53.
-- Passe L807_PASS (run.sh) : « on » (les deux allumés) ou « off » (les deux coupés), mêmes Ids de banc :
-- CashTier4 9004, CashTier8 9008, CashTier16 9016 ; Speed10 8110, Speed30 8130, Speed60 8160, Speed180 8180, Speed480 0.
-- Revue pr-test-analyzer : chaque section dit quelle régression elle attrape.
local PASS = L807_PASS
local ON = PASS == "on"
-- 22/12 (Features.PassTrials) : le service demande aussi GetPassOwnershipAsync (acheté ou essai) ; ce faux Roblox n'a pas d'essai.
function MarketplaceStub.GetPassOwnershipAsync(_self, player, passId)
	local list = MARKET.owns[player.UserId]
	local owned = list ~= nil and list[passId] == true
	return { Owned = owned, Active = owned }
end
advance(1000)
startServer()
local MS = serverModule("MonetizationService")
local Mon = sharedModule("Config/Monetization")
local Formulas = sharedModule("Config/Formulas")

local function decision(entry)
	settle(entry, 10)
	local d = entry.decision
	return if type(d) == "table" or type(d) == "userdata" then d.Name else tostring(d)
end
local function savedWith(purchaseId)
	for _, data in SAVED do
		if type(data.Purchases) == "table" and data.Purchases[purchaseId] ~= nil then
			return data
		end
	end
	return nil
end
local function speedOf(player)
	return dataOf(player).Stats.Speed
end
local function ownsSet(keys)
	local set = {}
	for _, key in keys do
		set[key] = true
	end
	return function(key)
		return set[key] == true
	end
end
local function passId(key)
	return Mon.PassByKey[key].Id
end

---------------------------------------------------------------- 0. prix et réglages
-- Régressions attrapées : un prix de secours oublié (ancien prix affiché si Roblox ne répond pas) ; ×2 Speed à 10 au lieu
-- de 19 ; une marche de l'échelle Cash ou un pack absent ou au mauvais prix ; interrupteurs pas suivis par Monetization ;
-- un pack vendu coupé.
section(`0 prix (passe {PASS})`)
do
	local P = Mon.PassByKey
	check(P.DoubleSpeed.Price == 19 and P.DoubleTraining.Price == 49 and P.TrainingTier8.Price == 99 and P.TrainingTier16.Price == 199 and P.TrainingTier32.Price == 399 and P.TrainingTier64.Price == 799, "vitesse : 19, 49, 99, 199, 399, 799")
	check(P.DoubleCash.Price == 19 and P.CashTier4.Price == 49 and P.CashTier8.Price == 99 and P.CashTier16.Price == 199, "argent : 19, 49, 99, 199")
	check(P.CashTier4.Multiplier == 4 and P.CashTier8.Multiplier == 8 and P.CashTier16.Multiplier == 16 and P.DoubleCash.Multiplier == 2, "multiplicateurs ×2, ×4, ×8, ×16")
	local B = Mon.ProductByKey
	local ok = true
	for key, want in { Speed10 = { 19, 10 }, Speed30 = { 49, 30 }, Speed60 = { 79, 60 }, Speed180 = { 179, 180 }, Speed480 = { 399, 480 } } do
		local p = B[key]
		if p == nil or p.Price ~= want[1] or p.SpeedMinutes ~= want[2] or p.Tab ~= "Speed" or p.Minutes ~= nil or p.Ready ~= ON then
			ok = false
		end
	end
	check(ok, `packs de Speed : 19, 49, 79, 179, 399 R$ ; 10, 30, 60, 180, 480 min ; onglet Speed ; Ready = {tostring(ON)}`)
	check(P.CashTier4.Ready == ON and P.CashTier16.Ready == ON, `paliers Cash : Ready = {tostring(ON)}`)
	check(Mon.CashTiers.Enabled == ON and Mon.SpeedPacks.Live == ON, "interrupteurs suivis (CashTiers.Enabled, SpeedPacks.Live)")
	if ON then
		check(P.CashTier8.DisplayName == "×8 Cash" and P.CashTier8.Order == 1, "palier ×8 Cash : nom et rang de la carte ×2 Cash")
	end
end

---------------------------------------------------------------- 1. règle de l'échelle Cash (Config seule)
-- Régressions attrapées : paliers qui se multiplient (×2 × ×16 = ×32) ; coupé, un palier ×4 à ×16 possédé qui compte ; carte
-- de la boutique qui ne suit pas le plus haut palier ; IsCashTier vrai coupé.
section("1 règle de l'échelle Cash")
do
	local M = Mon.CashMultiplier
	if ON then
		check(M(ownsSet({})) == 1 and M(ownsSet({ "DoubleCash" })) == 2 and M(ownsSet({ "CashTier4" })) == 4, "aucun : ×1 ; ×2 Cash : ×2 ; ×4 seul : ×4")
		check(M(ownsSet({ "DoubleCash", "CashTier16" })) == 16 and M(ownsSet({ "DoubleCash", "CashTier4", "CashTier8" })) == 8, "le plus haut seul : ×2 + ×16 = ×16 ; ×2 + ×4 + ×8 = ×8")
		local K = Mon.CashCardKey
		check(K(ownsSet({})) == "DoubleCash" and K(ownsSet({ "DoubleCash" })) == "CashTier4" and K(ownsSet({ "CashTier8" })) == "CashTier16" and K(ownsSet({ "CashTier16" })) == "CashTier16", "carte : palier suivant le plus haut possédé, ×16 au bout")
		check(Mon.IsCashTier("CashTier8") and Mon.IsCashTier("DoubleCash") and not Mon.IsCashTier("DoubleSpeed"), "IsCashTier")
	else
		check(M(ownsSet({ "CashTier16" })) == 1 and M(ownsSet({ "DoubleCash", "CashTier16" })) == 2, "coupé : paliers ×4 à ×16 ignorés, ×2 Cash seul")
		check(Mon.CashCardKey(ownsSet({})) == nil and not Mon.IsCashTier("DoubleCash"), "coupé : pas de carte unique, IsCashTier faux")
	end
	check(Mon.SpeedPackAmount(6, 10) == 3600 and Mon.SpeedPackAmount(0 / 0, 10) == 0 and Mon.SpeedPackAmount(-5, 10) == 0, "SpeedPackAmount : gain × 60 × min ; gain illisible : 0")
end

---------------------------------------------------------------- 2. revenus en jeu
-- Régressions attrapées : le serveur multiplie encore par ×2 Cash seul (palier ignoré) ou cumule les paliers ; le boost ×2
-- argent temporaire ne se multiplie plus par-dessus (règle d'avant cassée) ; coupé, un palier possédé change les revenus.
section("2 revenus")
MARKET.owns[71] = { [passId("DoubleCash")] = true, [9016] = true }
MARKET.owns[72] = { [passId("DoubleCash")] = true }
local cleo = join("Cleo", newProfile8(), 71)
local dan = join("Dan", newProfile8(), 72)
advance(3)
check(MS.HasPass(cleo, "CashTier16") and MS.HasPass(cleo, "DoubleCash"), "Cleo : ×2 et ×16 Cash lus chez Roblox")
local mc = MS.GetIncomeMultiplier(cleo)
local md = MS.GetIncomeMultiplier(dan)
check(mc == (if ON then 16 else 2), `Cleo (×2 + ×16) : ×{mc} (attendu ×{if ON then 16 else 2})`)
check(md == 2, `Dan (×2 seul) : ×{md}, comme avant`)
MS.AddCashBoost(cleo, 60)
MS.AddCashBoost(dan, 60)
local bc, bd = MS.GetIncomeMultiplier(cleo), MS.GetIncomeMultiplier(dan)
check(bc == (if ON then 32 else 4) and bd == 4, `boost ×2 argent par-dessus : Cleo ×{bc}, Dan ×{bd}`)

---------------------------------------------------------------- 3. packs de Speed
-- Régressions attrapées : un pack donné deux fois au rappel du même reçu ; montant faux (gamepass Speed oublié, minutes
-- fausses) ; reçu accepté sans Speed ; pas sauvegardé avec son reçu ; coupé, un pack livré ; un pack à Id 0 vendu ; le
-- pack pris pour un pack d'argent (argent donné).
section("3 packs de Speed")
MARKET.owns[73] = { [passId("DoubleSpeed")] = true }
local prof = newProfile8()
prof.Upgrades.Treadmill = 3
local eve = join("Eve", prof, 73)
advance(3)
local gain = Formulas.TreadmillGain(3) * Mon.TrainingMultiplier(ownsSet({ "DoubleSpeed" }))
check(gain > Formulas.TreadmillGain(3), `gain de base avec ×2 Speed : {gain}/s`)
local speed0, cash0 = speedOf(eve), dataOf(eve).Cash
local r1 = decision(receipt(eve, 8110, "L807-S1"))
if ON then
	local want = math.floor(gain * 60 * 10)
	check(r1 == "PurchaseGranted", `reçu Speed10 : PurchaseGranted ({r1})`)
	check(speedOf(eve) == speed0 + want, `+{want} Speed (10 min de tapis) ({speedOf(eve) - speed0})`)
	check(dataOf(eve).Cash == cash0, "aucun argent donné")
	check(savedWith("L807-S1") ~= nil and savedWith("L807-S1").Stats.Speed == speed0 + want, "Speed sauvegardée avec le reçu")
	local r1b = decision(receipt(eve, 8110, "L807-S1"))
	check(r1b == "PurchaseGranted" and speedOf(eve) == speed0 + want, `même PurchaseId rappelé : un seul don ({speedOf(eve) - speed0})`)
	check(#notifies(eve, "Speed added") == 1, "joueur prévenu une fois")
	local s1 = speedOf(eve)
	local r2 = decision(receipt(eve, 8160, "L807-S2"))
	check(r2 == "PurchaseGranted" and speedOf(eve) == s1 + math.floor(gain * 60 * 60), "Speed60 : 1 h de tapis")
	local r3 = decision(receipt(eve, 0, "L807-S3"))
	check(r3 == "NotProcessedYet", "Speed480 (Id 0) : aucun reçu possible")
	advance(2)
	local attr = eve:GetAttribute(Mon.SpeedPacks.GainAttribute)
	check(attr == gain, `attribut SpeedPackGain = {tostring(attr)} (attendu {gain})`)
	dataOf(eve).Upgrades.Treadmill = 4
	advance(1.5)
	check(eve:GetAttribute(Mon.SpeedPacks.GainAttribute) == Formulas.TreadmillGain(4) * 2, "l'attribut suit le niveau du tapis")
else
	check(r1 == "NotProcessedYet" and speedOf(eve) == speed0, `coupé : reçu laissé à Roblox, rien donné ({r1})`)
	advance(2)
	check(eve:GetAttribute(Mon.SpeedPacks.GainAttribute) == nil, "coupé : aucun attribut SpeedPackGain")
end

---------------------------------------------------------------- 4. crochet MonetizationTest
-- Régressions attrapées : le pack ne se teste pas en Studio tant que le produit n'est pas créé ; coupé, le crochet en donne.
section("4 crochet MonetizationTest")
do
	local before = speedOf(eve)
	Workspace:SetAttribute("MonetizationTest", "Eve Speed30")
	flush()
	advance(1)
	if ON then
		local g = Formulas.TreadmillGain(dataOf(eve).Upgrades.Treadmill) * 2
		check(speedOf(eve) == before + math.floor(g * 60 * 30), `« Eve Speed30 » : 30 min de tapis donnés ({speedOf(eve) - before})`)
	else
		check(speedOf(eve) == before, "coupé : rien donné")
	end
end

summary(`scénario l807 {PASS}`)
