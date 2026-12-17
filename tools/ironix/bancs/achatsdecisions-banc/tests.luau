--!nocheck
-- Banc achatsdecisions (13/12, décisions de Cantin n° 3, 4, 13 ; docs/claude/notes/2026-12-13_decisions-cantin.md) : vrais
-- MonetizationService, RewardService, DisplayService, TrainingService, WheelService, Prize/Grant (serveur) et RewardsController
-- (client) sur le faux Roblox d'a53 (comme achats1312), faux PolicyService d'a584 (Ada, Bea… permises). Le jeu du banc n'est
-- pas DEV : seules les valeurs PROD des interrupteurs comptent (les variantes …Dev restent true et ne doivent rien allumer).
-- Passe AD_PASS (run.sh) : « on », « off », « preuve » (boutique allumée) ; « coupee-on », « coupee-off », « coupee-preuve »
-- (boutique coupée). « preuve » : interrupteurs coupés, attentes de « on » : doit échouer.
-- Ventes coupées dans toutes les passes : CashTiers, VIPPass, TrainingTiers à false (run.sh).
-- Attendus en littéraux (1 800 s, 3 600 s, 5 400 s ; 100 $/s, ×2 Cash, ×2 boost, ×10 événement ; 60 000 $, 24 000 $…),
-- jamais recalculés par le code testé. Revue pr-test-analyzer : chaque section dit la régression qu'elle attrape.
local PASS = AD_PASS
local SHOP = AD_SHOP
local FIXED = PASS == "on" or PASS == "preuve" or PASS == "coupee-on" or PASS == "coupee-preuve"
advance(1000)
startServer()
days(10)
local MS = serverModule("MonetizationService")
local Mon = sharedModule("Config/Monetization")
local Display = serverModule("DisplayService")
local Training = serverModule("TrainingService")
local Format = sharedModule("Format")

local function decision(entry)
	settle(entry, 10)
	local d = entry.decision
	return if type(d) == "table" or type(d) == "userdata" then d.Name else tostring(d)
end
local function near(value, want, tolerance)
	return type(value) == "number" and math.abs(value - want) <= (tolerance or 2)
end
local function pendingOf(player)
	local pending = dataOf(player).PendingGrants
	local n = 0
	if type(pending) == "table" then
		for _ in pending do
			n += 1
		end
	end
	return n
end
local function retryWindow()
	advance(65, 0.5) -- au moins un passage des dons à refaire (toutes les 60 s)
end
local function passId(key)
	return Mon.PassByKey[key].Id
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
local function ratio(a, b)
	return Training.GetGainMultiplier(a, "Treadmill") / Training.GetGainMultiplier(b, "Treadmill")
end

---------------------------------------------------------------- 0. réglages
-- Régressions attrapées : une variante …Dev qui allume la PROD ; un interrupteur pas suivi ; une vente rallumée par la
-- décision n° 13 (elle ne doit changer que l'effet) ; la boutique pas dans l'état voulu (le banc ne vérifierait rien).
section(`0 réglages (passe {PASS})`)
if PASS ~= "preuve" and PASS ~= "coupee-preuve" then
	local on = FIXED
	local audit = MS.Audit
	check(audit ~= nil and audit.on("Luck3Stack") == on and audit.on("RewardIncomeNoTemp") == on and audit.on("PaidEffectKept") == on,
		`les trois interrupteurs lus {tostring(on)} (variantes …Dev ignorées hors DEV)`)
end
check(MS.IsEnabled() == SHOP, `boutique Robux {if SHOP then "allumée" else "coupée"}`)
do
	local P = Mon.PassByKey
	check(P.CashTier16.Ready == false and P.VIP.Ready == false and P.TrainingTier64.Ready == false and P.CashTier16.Id ~= 0 and P.VIP.Id ~= 0 and P.TrainingTier64.Id ~= 0,
		"ventes coupées : ×16 Cash, VIP, ×64 Speed créés mais pas vendus (Ready = false)")
	check(Mon.CashCardKey(ownsSet({})) == nil and not Mon.IsCashTier("CashTier16") and not Mon.IsTrainingTier("TrainingTier64"),
		"ventes coupées : pas de carte unique, paliers pas en vente")
	check(P.CashTier16.Multiplier == 16 and P.DoubleCash.Multiplier == 2 and P.TrainingTier64.Multiplier == 64 and P.DoubleSpeed.Multiplier == 2 and P.DoubleTraining.Multiplier == 4,
		"multiplicateurs : ×2 et ×16 Cash, ×2 Speed, ×4 Training (TrainingX4), ×64 Speed")
	check(Mon.VIP.IncomeBonus == 0.15 and Mon.VIP.SpeedBonus == 0.15 and Mon.CashBoost.Multiplier == 2 and sharedModule("Config/Rewards").MinCashPerMinute == 50 and Mon.CashPacks.MinPerMinute == 50,
		"VIP +15 % revenus et tapis (L-886, VipAndX2Boosts allumé partout depuis le 17/12 ; avant : +10 %, .avant-alignement), boost ×2 argent, 50 $ par minute au moins")
end

---------------------------------------------------------------- P. effet payé gardé, vente coupée (décision n° 13)
-- Régressions attrapées : couper CashTiers, VIPPass, TrainingTiers ou RobuxShop qui retire un gamepass payé (I3) ; un palier
-- qui se multiplie au lieu du plus haut seul ; ×2 Cash ou ×4 Training seuls changés ; la VIP qui compte sans le gamepass ;
-- l'effet gardé seulement dans l'API morte MonetizationService.GetIncomeMultiplier et pas dans la vraie chaîne
-- (DisplayService.GetGlobalMultiplier, TrainingService.GetGainMultiplier, attributs Pass<Key> du HUD, titre VIP) ; boutique
-- coupée qui revend quelque chose.
MARKET.owns[71] = { [passId("DoubleCash")] = true, [passId("CashTier16")] = true, [passId("VIP")] = true, [passId("DoubleSpeed")] = true, [passId("TrainingTier64")] = true }
MARKET.owns[72] = { [passId("DoubleCash")] = true, [passId("DoubleTraining")] = true }
local kim = join("Kim", newProfile8(), 71)
local lou = join("Lou", newProfile8(), 72)
local max = join("Max", newProfile8(), 73)
advance(4)

section("P1 règle de Config (CashMultiplier, TrainingMultiplier)")
if FIXED then
	check(Mon.CashMultiplier(ownsSet({ "DoubleCash", "CashTier16" })) == 16 and Mon.CashMultiplier(ownsSet({ "CashTier8" })) == 8, "×16 possédé : ×16 (le plus haut seul), ×8 seul : ×8")
	check(Mon.TrainingMultiplier(ownsSet({ "DoubleSpeed", "TrainingTier64" })) == 64 and Mon.TrainingMultiplier(ownsSet({ "TrainingTier16", "TrainingTier8" })) == 16, "×64 Speed possédé : ×64 ; ×8 et ×16 : ×16")
else
	check(Mon.CashMultiplier(ownsSet({ "DoubleCash", "CashTier16" })) == 2 and Mon.CashMultiplier(ownsSet({ "CashTier8" })) == 1, "coupé, comme avant : paliers ignorés, ×2 Cash seul (défaut I3)")
	check(Mon.TrainingMultiplier(ownsSet({ "DoubleSpeed", "TrainingTier64" })) == 2 and Mon.TrainingMultiplier(ownsSet({ "TrainingTier16" })) == 1, "coupé, comme avant : paliers Speed ignorés (défaut I3)")
end
-- Dans les deux passes : ×2 Cash seul, ×4 Training et ×2 Speed comme avant (le plus fort des deux, TrainingX4).
check(Mon.CashMultiplier(ownsSet({ "DoubleCash" })) == 2 and Mon.CashMultiplier(ownsSet({})) == 1, "×2 Cash seul : ×2 ; rien : ×1")
check(Mon.TrainingMultiplier(ownsSet({ "DoubleTraining", "DoubleSpeed" })) == 4 and Mon.TrainingMultiplier(ownsSet({ "DoubleSpeed" })) == 2, "×4 Training et ×2 Speed : ×4 ; ×2 Speed seul : ×2")

section("P2 revenus en jeu (DisplayService.GetGlobalMultiplier)")
local gk, gl, gm = Display.GetGlobalMultiplier(kim), Display.GetGlobalMultiplier(lou), Display.GetGlobalMultiplier(max)
if FIXED then
	check(near(gk, 18.4, 1e-9), `Kim (×2 + ×16 Cash, VIP) : (1 + 15 %) × 16 = ×18.4 ({gk})`)
	check(gl == 2 and gm == 1, `Lou (×2 Cash) : ×2 ({gl}) ; Max (rien) : ×1 ({gm})`)
elseif SHOP then
	check(gk == 2 and gl == 2 and gm == 1, `coupé, comme avant : Kim ×2 seulement ({gk}, ×16 et VIP perdus : défaut I3), Lou ×2, Max ×1`)
else
	check(gk == 1 and gl == 1 and gm == 1, `coupé, boutique coupée, comme avant : aucun gamepass (Kim ×{gk}, Lou ×{gl})`)
end

section("P3 gains du tapis (TrainingService.GetGainMultiplier)")
local rk, rl = ratio(kim, max), ratio(lou, max)
if FIXED then
	check(near(rk, 73.6, 1e-9) and rl == 4, `Kim (×2 Speed, ×64 Speed, VIP +15 %) : ×{rk} (attendu ×73.6) ; Lou (×4 Training) : ×{rl}`)
elseif SHOP then
	check(rk == 2 and rl == 4, `coupé, comme avant : Kim ×{rk} (×64 perdu : défaut I3), Lou ×{rl}`)
else
	check(rk == 1 and rl == 1, `coupé, boutique coupée, comme avant : aucun gamepass (Kim ×{rk}, Lou ×{rl})`)
end

section("P4 HUD, titre VIP")
local shown = FIXED or SHOP
check((kim:GetAttribute("PassCashTier16") == true) == shown and (kim:GetAttribute("PassVIP") == true) == shown and (lou:GetAttribute("PassDoubleCash") == true) == shown,
	`attributs Pass<Key> du HUD {if shown then "posés" else "absents (comme avant)"}`)
check(MS.HasPass(kim, "TrainingTier64") == shown and MS.HasPass(max, "VIP") == false, `possession lue : {tostring(shown)} ; Max sans gamepass : non`)
local Titles = sharedModule("Config/Titles")
check((Titles.ById.VIP ~= nil) == FIXED and Mon.VIP.Live == FIXED, `titre VIP {if FIXED then "gardé" else "retiré (VIPPass coupé, comme avant)"} ; VIP.Live = {tostring(Mon.VIP.Live)}`)

section("P5 rien n'est vendu boutique coupée")
if not SHOP then
	local cash0 = dataOf(kim).Cash
	check(decision(receipt(kim, Mon.ProductByKey.Cash10.Id, "AD-P5")) == "NotProcessedYet" and dataOf(kim).Cash == cash0, "reçu Cash10 boutique coupée : NotProcessedYet, rien donné (gardé par Roblox)")
	check(MS.AdminGrantPass(kim, "VIP") == false, "don de gamepass de l'admin refusé boutique coupée, comme avant")
	summary(`scénario achatsdecisions {PASS}`)
	return
end

---------------------------------------------------------------- L. ×3 Luck racheté pendant une dose (décision n° 3)
-- Régressions attrapées : rachat qui repart de 30 min (reste payé perdu, I4) ; facteur cumulé (×9) ; reçu rejoué qui rajoute
-- 30 min ; erreur après la fin du profil écrite, don refait qui ajoute 2 × 30 min pour un achat ; profil et attributs en
-- désaccord (dose perdue au retour).
local L3 = Mon.ProductByKey.Luck3.Id
local ada = join("Ada", newProfile8(), 81)
advance(6)
section("L1 1er achat : 30 min")
check(L3 ~= 0 and Mon.ProductByKey.Luck3.Ready == true, "×3 Luck en vente (Id, Ready)")
local t0 = serverTime()
check(decision(receipt(ada, L3, "AD-L1")) == "PurchaseGranted", "reçu Luck3 : PurchaseGranted")
check(near(ada:GetAttribute("PersonalLuckEndsAt"), t0 + 1800) and ada:GetAttribute("PersonalLuck") == 3, "×3 jusqu'à 1 800 s")

section("L2 rachat 10 min plus tard (20 min restantes)")
advance(600, 1)
check(decision(receipt(ada, L3, "AD-L2")) == "PurchaseGranted", "2e reçu : PurchaseGranted")
local e2 = ada:GetAttribute("PersonalLuckEndsAt")
if FIXED then
	check(near(e2, t0 + 3600), `fin = 20 min restantes + 30 min : 3 600 s après le 1er achat ({tostring(e2 and e2 - t0)})`)
else
	check(near(e2, t0 + 2400), `coupé, comme avant : repart à 30 min, 2 400 s après le 1er achat ({tostring(e2 and e2 - t0)} ; défaut I4)`)
end
check(ada:GetAttribute("PersonalLuck") == 3, "facteur ×3, pas ×9")
check(dataOf(ada).Boosts.PersonalLuckEndsAt == e2, "profil = attribut (fin gardée au retour)")

section("L3 reçu rejoué : rien de plus")
check(decision(receipt(ada, L3, "AD-L2")) == "PurchaseGranted" and ada:GetAttribute("PersonalLuckEndsAt") == e2, "AD-L2 rejoué : fin inchangée")

section("L4 erreur pendant le don, don refait : 30 min une seule fois")
advance(300, 1) -- 900 s après le 1er achat
local realSet = Methods.SetAttribute
Methods.SetAttribute = function(self, name, value)
	if self == ada and name == "PersonalLuckEndsAt" then
		error("attribut en panne (banc)")
	end
	return realSet(self, name, value)
end
local r3 = decision(receipt(ada, L3, "AD-L3"))
Methods.SetAttribute = realSet
check(r3 == "PurchaseGranted" and pendingOf(ada) == 1, `reçu noté, don à refaire gardé (PendingGrants : {pendingOf(ada)})`)
retryWindow()
check(pendingOf(ada) == 0, `don refait (PendingGrants : {pendingOf(ada)})`)
local e3 = ada:GetAttribute("PersonalLuckEndsAt")
if FIXED then
	check(near(e3, t0 + 5400), `fin = 3 600 + 1 800 s : 30 min ajoutées une seule fois ({tostring(e3 and e3 - t0)})`)
else
	check(type(e3) == "number" and e3 >= t0 + 2700 and e3 <= t0 + 2775, `coupé, comme avant : la fin repart du nouvel essai, + 30 min ({tostring(e3 and e3 - t0)})`)
end
check(dataOf(ada).Boosts.PersonalLuckEndsAt == e3, "profil = attribut après le don refait")

---------------------------------------------------------------- R. gains en « minutes de revenus » (décision n° 4)
-- Régressions attrapées : boost ×2, ×2 du samedi ou admin abuse comptés dans un gain en minutes (E3) ; un permanent (×2 Cash)
-- retiré avec eux ; l'écran (attribut, ligne des récompenses) qui montre un autre montant que celui versé ; la part
-- temporaire lue avant les accroches (EventService l'enveloppe au démarrage) ; le minimum de 50 $ par minute perdu.
local INCOME = {}
local baseIncome = Display.GetIncome
Display.GetIncome = function(player)
	return INCOME[player] or baseIncome(player)
end
-- Événement live ou admin abuse : enveloppé comme EventService.Init (revenu en jeu et part temporaire), après la boutique.
local EVENT = 1
local baseMultiplier = Display.GetIncomeMultiplier
Display.GetIncomeMultiplier = function(player)
	return baseMultiplier(player) * EVENT
end
local baseTemporary = MS.GetTemporaryIncomeMultiplier
MS.GetTemporaryIncomeMultiplier = function(player)
	return baseTemporary(player) * EVENT
end

MARKET.owns[82] = { [passId("DoubleCash")] = true }
MARKET.owns[83] = { [passId("DoubleCash")] = true }
local bea = join("Bea", newProfile8(), 82)
local cal = join("Cal", newProfile8(), 83)
local dan = join("Dan", newProfile8(), 84)
advance(4)
buildUi(bea)
startClient(bea)
INCOME[bea], INCOME[cal] = 100, 100
MS.AddCashBoost(bea, 3600)
EVENT = 10
advance(2)
bea:SetAttribute("Income", 4000) -- ce que DisplayService poserait avec de vrais objets exposés (GetIncome est remplacé)
advance(1.5)

section("R0 revenu de Bea : 100 $/s, ×2 Cash, boost ×2, événement ×10")
local hud = Display.GetIncome(bea) * Display.GetGlobalMultiplier(bea)
check(hud == 4000, `revenu du HUD : 4 000 $/s ({hud})`)
check(MS.GetTemporaryIncomeMultiplier(bea) == 20, `part temporaire : ×20 ({MS.GetTemporaryIncomeMultiplier(bea)})`)
if FIXED then
	check(bea:GetAttribute("RewardIncome") == 200, `attribut RewardIncome = 200 $/s (sans boost ni événement, ×2 Cash gardé) ({tostring(bea:GetAttribute("RewardIncome"))})`)
else
	check(bea:GetAttribute("RewardIncome") == nil, "coupé, comme avant : aucun attribut RewardIncome")
end

section("R1 jour 1 : 5 min de revenus")
local want1 = if FIXED then 60000 else 1200000
check(bea:GetAttribute("RewardDayCash1") == want1, `somme affichée du jour 1 : {want1} ({tostring(bea:GetAttribute("RewardDayCash1"))})`)
local cash = dataOf(bea).Cash
claimDaily(bea)
check(dataOf(bea).Cash == cash + want1, `jour 1 réclamé : +{want1} $ ({dataOf(bea).Cash - cash}){if FIXED then "" else " (défaut E3 : ×20)"}`)

section("R2 palier de 5 min (2 min de revenus) : écran et versement")
click(UI.button) -- écran des récompenses ouvert, onglet du temps de jeu : les lignes se repeignent
click(UI.playTab)
advance(0.6)
local row = rowOf(5)
local rowText = if row then (if row.frame:FindFirstChild("RewardDesc") then row.frame:FindFirstChild("RewardDesc").Text else "") .. " | " .. row.name.Text else "?"
local want2 = if FIXED then 24000 else 480000
-- L-904 (RewardCashSpeed allumé partout depuis le 17/12) : la ligne dit « 2 min cash » ; la somme est vérifiée au versement, juste dessous.
check(string.find(rowText, "2 min cash", 1, true) ~= nil and string.find(rowText, "$", 1, true) == nil, `ligne du palier : « {rowText} » dit « 2 min cash », sans somme`)
addPlay(bea, 300)
cash = dataOf(bea).Cash
claimPlay(bea, 5)
check(dataOf(bea).Cash == cash + want2, `palier réclamé : +{want2} $ ({dataOf(bea).Cash - cash})`)

section("R3 pack d'argent Robux Cash10")
cash = dataOf(bea).Cash
local want3 = if FIXED then 120000 else 2400000
check(decision(receipt(bea, Mon.ProductByKey.Cash10.Id, "AD-C10")) == "PurchaseGranted", "reçu Cash10 : PurchaseGranted")
check(dataOf(bea).Cash == cash + want3, `pack Cash10 : +{want3} $ ({dataOf(bea).Cash - cash})`)
check(#notifies(bea, "+" .. Format.money(want3) .. " added to your cash!") == 1, `message « +{Format.money(want3)} added to your cash! »`)

section("G roue et quêtes (Prize/Grant.CashAmount)")
if AD_GRANT then
	local Grant = requireModule(SERVICES:FindFirstChild("Prize"):FindFirstChild("Grant"), "server")
	local wantQ = if FIXED then 120000 else 2400000
	check(Grant.CashAmount(bea, 10) == wantQ, `10 min de revenus (lots de la roue et des quêtes) : {wantQ} ({Grant.CashAmount(bea, 10)})`)
	-- Relecture du 14/12 : l'objectif « gagner X » des quêtes (QuestService.goalFor, withTemporary = true) garde les temporaires,
	-- comme sa progression : 2 400 000 interrupteur allumé ou coupé.
	check(Grant.CashAmount(bea, 10, true) == 2400000, `objectif « gagner X » des quêtes, temporaires compris : 2400000 ({Grant.CashAmount(bea, 10, true)})`)
	check(WheelService.AddSpins(bea, 1), "un tour de roue en plus")
	wheelTest("force 8")
	cash = dataOf(bea).Cash
	spin(bea)
	local wantW = if FIXED then 720000 else 14400000
	check(dataOf(bea).Cash == cash + wantW, `roue, 60 MIN CASH : +{wantW} $ ({dataOf(bea).Cash - cash})`)
elseif AD_ATTENTE_GRANT then
	print("  G EN ATTENTE : Prize/Grant.CashAmount ne lit pas encore MonetizationService.GetRewardTemporary (fichier d'un autre lot ; patch agents/fix-1312/achats-decisions-prize-grant.patch)")
else
	check(false, "Prize/Grant.CashAmount lit MonetizationService.GetRewardTemporary (roue et quêtes sans temporaires)")
end

section("R4 permanents gardés, minimum gardé")
EVENT = 1
advance(1.5)
-- Cal : ×2 Cash, sans boost ni événement : 200 $/s dans les deux passes.
check(Display.GetIncome(cal) * Display.GetGlobalMultiplier(cal) == 200 and MS.GetTemporaryIncomeMultiplier(cal) == 1, "Cal : 200 $/s, aucun temporaire")
check(cal:GetAttribute("RewardDayCash1") == 60000, `Cal, jour 1 : 60 000 $ (×2 Cash compté) ({tostring(cal:GetAttribute("RewardDayCash1"))})`)
cash = dataOf(cal).Cash
claimDaily(cal)
check(dataOf(cal).Cash == cash + 60000, `Cal, jour 1 réclamé : +60 000 $ ({dataOf(cal).Cash - cash})`)
cash = dataOf(cal).Cash
check(decision(receipt(cal, Mon.ProductByKey.Cash10.Id, "AD-C10-cal")) == "PurchaseGranted" and dataOf(cal).Cash == cash + 120000, `Cal, Cash10 : +120 000 $ ({dataOf(cal).Cash - cash})`)
-- Dan : aucun revenu, boost en cours : le minimum de 50 $ par minute.
MS.AddCashBoost(dan, 600)
advance(1.5)
cash = dataOf(dan).Cash
claimDaily(dan)
check(dataOf(dan).Cash == cash + 250, `Dan (revenu nul, boost) : jour 1 au minimum, +250 $ ({dataOf(dan).Cash - cash})`)
if FIXED then
	check(dan:GetAttribute("RewardIncome") == 0, `Dan : attribut RewardIncome = 0 ({tostring(dan:GetAttribute("RewardIncome"))})`)
end

summary(`scénario achatsdecisions {PASS}`)
