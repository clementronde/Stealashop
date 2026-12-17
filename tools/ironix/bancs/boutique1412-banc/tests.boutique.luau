--!nocheck
---------------------------------------------------------------- boutique1412, partie boutique (L-890 v8.6, L-886, L-901)
-- Vrai RobuxShopController, écran v2 d'a208 dont les Templates reçoivent les éléments de la carte v8.6 (TitleMult, Title,
-- GainFrom, GainArrow, Gain, DisabledVeil ; RobuxIcon et Price existent déjà). Passe B1412_PASS : on (RobuxTierCardsV86,
-- VipAndX2Boosts, LockOffersL901 allumés) ou off (coupés : textes d'exemple laissés, cartes d'avant). Attentes en littéraux.
local ON = B1412_PASS == "on"
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
for _, section in { "GamepassesSection", "BoostsSection" } do
	local template = v2El(V2, `{section}.Grid.Template`)
	make("TextLabel", { Name = "TitleMult", Text = "sample" }, template)
	make("TextLabel", { Name = "Title", Text = "sample" }, template)
	make("TextLabel", { Name = "GainFrom", Text = "sample" }, template)
	make("ImageLabel", { Name = "GainArrow" }, template)
	make("TextLabel", { Name = "Gain", Text = "sample" }, template)
	make("Frame", { Name = "DisabledVeil", Visible = false }, template)
end
-- 15/12 : les cartes de packs (Cash, Speed) portent le gros texte d'exemple « Gain » de la maquette (« +$1.2K »).
make("TextLabel", { Name = "Gain", Text = "+$1.2K" }, v2El(V2, "CashSection.Grid.Template"))
P1:SetAttribute("Income", 100)
P1:SetAttribute("PaidRandomItems", "allowed")
startClient()
-- Motion.Pop noté (le pop du passage au palier suivant), sans animation.
local POPS = {}
local Motion = requireModule(CONTROLLERS:FindFirstChild("UI"):FindFirstChild("Motion"), "client")
Motion.Pop = function(object, from, info)
	table.insert(POPS, { name = object.Name, from = from, time = info and info.Time })
end
click(hudButton(HUD, "RobuxShopButton"))
advance(0.5)
check(V2.Enabled == true, "écran v2 ouvert")

local function card(key)
	return v2Card(V2, key)
end
local function text(key, name)
	local c = card(key)
	local el = c and c:FindFirstChild(name, true)
	return if el then el.Text else "?"
end
local function vis(key, name)
	local c = card(key)
	local el = c and c:FindFirstChild(name, true)
	return el ~= nil and el.Visible == true
end
local function settle()
	flush()
	advance(1.2)
end
-- « TitleMult|Title|GainFrom|Gain » de la carte `key`.
local function texts(key)
	return `{text(key, "TitleMult")}|{text(key, "Title")}|{text(key, "GainFrom")}|{text(key, "Gain")}`
end
local SAMPLE = "sample|sample|sample|sample"

section(`B1 rien de possédé (passe {B1412_PASS})`)
check(card("DoubleCash") ~= nil and card("DoubleSpeed") ~= nil and card("ServerLuck2") ~= nil, "cartes ×2 Cash, ×2 Speed et ×2 Server Luck")
check(texts("DoubleCash") == (if ON then "DOUBLE|Cash!|1x|2x" else SAMPLE), `Cash : {texts("DoubleCash")}`)
check(texts("DoubleSpeed") == (if ON then "DOUBLE|Speed!|1x|2x" else SAMPLE), `Speed : {texts("DoubleSpeed")}`)
check(texts("ServerLuck2") == (if ON then "DOUBLE|Server Luck!|1x|2x" else SAMPLE), `Server Luck : {texts("ServerLuck2")}`)
check(vis("DoubleCash", "GainFrom") and vis("DoubleCash", "GainArrow") and vis("DoubleCash", "RobuxIcon") and not vis("DoubleCash", "DisabledVeil"), "pas au dernier palier : GainFrom, flèche, Robux visibles, pas de voile")
check(#POPS == 0, `aucun pop à l'ouverture ({#POPS})`)
-- L-886 et L-901 : nouvelles cartes de l'onglet Boosts, VIP et Long Lock.
check((card("CashX2") ~= nil) == ON and (card("SpeedX2") ~= nil) == ON and (card("Lock10") ~= nil) == ON, `cartes ×2 Cash 30 min, ×2 Speed 30 min, Lock 10 min : {if ON then "montrées" else "absentes"}`)
if ON then
	check(text("CashX2", "ItemName") == "×2 Cash" and text("SpeedX2", "ItemName") == "×2 Speed" and text("Lock10", "ItemName") == "Lock 10 min", `noms : {text("CashX2", "ItemName")}, {text("SpeedX2", "ItemName")}, {text("Lock10", "ItemName")}`)
	-- 15/12 : plus de texte d'exemple (« DOUBLE Luck! 1x → 2x ») sur les cartes hors échelle.
	check(texts("CashX2") == "DOUBLE|Cash!|1x|2x" and texts("SpeedX2") == "DOUBLE|Speed!|1x|2x", `×2 Cash et ×2 Speed 30 min : {texts("CashX2")}, {texts("SpeedX2")}`)
	check(vis("CashX2", "GainFrom") and vis("CashX2", "GainArrow") and vis("CashX2", "Gain") and vis("CashX2", "TitleMult"), "×2 Cash 30 min : GainFrom, flèche, Gain, TitleMult visibles")
	check(text("Lock10", "Title") == "Lock 10 min" and not vis("Lock10", "TitleMult") and not vis("Lock10", "GainFrom") and not vis("Lock10", "GainArrow") and not vis("Lock10", "Gain"), `Lock 10 min : nom seul ({text("Lock10", "Title")})`)
	check(texts("Luck3") == "×3|Luck!|1x|3x" and vis("Luck3", "Gain"), `×3 Luck : {texts("Luck3")}`)
	check(text("SleepGuards", "Title") == "Sleeping Guards 60s" and not vis("SleepGuards", "TitleMult") and not vis("SleepGuards", "Gain") and not vis("SleepGuards", "GainArrow"), `Sleeping Guards : {text("SleepGuards", "Title")}`)
	-- Packs : Gain = le montant (revenu 100 $/s : 10 min = $60K), Effect = la durée seule.
	check(text("Cash10", "Gain") == "+$60K" and string.lower(text("Cash10", "Effect")) == "10 min of income", `Cash 10 min : {text("Cash10", "Gain")} / {text("Cash10", "Effect")}`)
	check(text("Cash60", "Gain") == "+$360K" and string.lower(text("Cash60", "Effect")) == "1 hour of income", `Cash 1 h : {text("Cash60", "Gain")} / {text("Cash60", "Effect")}`)
	-- Pack de Speed : Gain caché tant que le serveur n'a pas posé SpeedPackGain, puis « +600K Speed » (1000 par seconde, 10 min).
	check(card("Speed10") ~= nil and not vis("Speed10", "Gain"), "Speed 10 min sans gain reçu : Gain caché")
	P1:SetAttribute("SpeedPackGain", 1000)
	settle()
	check(text("Speed10", "Gain") == "+600K Speed" and vis("Speed10", "Gain") and string.lower(text("Speed10", "Effect")) == "10 min of treadmill", `Speed 10 min : {text("Speed10", "Gain")} / {text("Speed10", "Effect")}`)
	P1:SetAttribute("SpeedPackGain", nil)
	settle()
end
check(text("FastOpen", "ItemName") == (if ON then "Long Lock" else "Quick Lock"), `FastOpen : {text("FastOpen", "ItemName")}`)
local vipEffect = if ON then "+15% INCOME, +15% SPEED, VIP TITLE, CHAT TAG" else "+10% INCOME, VIP TITLE, CHAT TAG, +10S LOCK"
check(text("VIP", "Effect") == vipEffect, `VIP : {text("VIP", "Effect")}`)

section("B2 ×2 Cash possédé : la carte passe à ×4, pop")
P1:SetAttribute("PassDoubleCash", true)
settle()
check(card("CashTier4") ~= nil and card("DoubleCash") == nil, "carte Cash : ×4")
check(texts("CashTier4") == (if ON then "×4|Cash!|2x|4x" else SAMPLE), `Cash : {texts("CashTier4")}`)
local cashPops = 0
for _, pop in POPS do
	if pop.name == "Offer_CashTier4" and pop.from == 1.06 and pop.time == 0.2 then
		cashPops += 1
	end
end
check(cashPops == (if ON then 1 else 0) and #POPS == (if ON then 1 else 0), `pop 1,06 → 1 en 0,2 s de la carte Cash : {cashPops} ({#POPS} en tout)`)

section("B3 un ×2 tourne sur le serveur : la carte Server Luck passe à ×4")
Workspace:SetAttribute("ServerLuck", 2)
settle()
check(card("ServerLuck4") ~= nil, "carte Server Luck : ×4")
check(texts("ServerLuck4") == (if ON then "×4|Server Luck!|2x|4x" else SAMPLE), `Server Luck : {texts("ServerLuck4")}`)
Workspace:SetAttribute("ServerLuck", 8)
settle()
check(card("ServerLuck8") ~= nil, "×8 en cours : carte ×8 (se rachète pour prolonger)")
if ON then
	check(text("ServerLuck8", "Gain") == "8x" and not vis("ServerLuck8", "GainFrom") and not vis("ServerLuck8", "GainArrow"), "×8 en cours : pas de « 8x → 8x »")
	check(not vis("ServerLuck8", "DisabledVeil") and text("ServerLuck8", "Price") ~= "MAX" and vis("ServerLuck8", "BuyButton"), "×8 en cours : achetable, ni voile ni MAX")
end
Workspace:SetAttribute("ServerLuck", nil)
settle()

-- Alignement du 17/12 tard : RobuxCatalogL950 allumé partout, l'échelle Cash continue à ×32 et ×64 ; le dernier palier
-- est ×64 (attentes d'avant, dernier palier ×16 : tests.boutique.luau.avant-alignement).
section("B4 dernier palier possédé : MAX voilé, sans achat")
for _, key in { "DoubleSpeed", "DoubleTraining", "TrainingTier8", "TrainingTier16", "TrainingTier32", "TrainingTier64", "CashTier4", "CashTier8", "CashTier16", "CashTier32", "CashTier64" } do
	P1:SetAttribute("Pass" .. key, true)
end
settle()
check(card("CashTier64") ~= nil and card("TrainingTier64") ~= nil, "cartes du dernier palier")
if ON then
	check(texts("CashTier64") == "×64|Cash!|64x|64x" and texts("TrainingTier64") == "×64|Speed!|64x|64x", `MAX : {texts("CashTier64")}, {texts("TrainingTier64")}`)
	check(text("CashTier64", "Price") == "MAX" and vis("CashTier64", "BuyButton") and vis("CashTier64", "DisabledVeil"), `Cash : « {text("CashTier64", "Price")} », bouton voilé`)
	check(not vis("CashTier64", "RobuxIcon") and not vis("CashTier64", "GainFrom") and not vis("CashTier64", "GainArrow") and not vis("CashTier64", "Owned"), "MAX : Robux, GainFrom, flèche et Owned cachés")
else
	check(texts("CashTier64") == SAMPLE and not vis("CashTier64", "BuyButton") and vis("CashTier64", "Owned"), "coupé : Owned, pas de bouton, comme avant")
end
local before = #MARKET.prompts
click(card("CashTier64"):FindFirstChild("BuyButton", true))
advance(0.2)
check(#MARKET.prompts == before, "clic sur la carte MAX : aucune fenêtre d'achat")

summary(`boutique1412 boutique {B1412_PASS}`)
