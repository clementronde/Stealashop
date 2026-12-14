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
	check(texts("CashX2") == SAMPLE, "carte ×2 Cash 30 min (produit, hors échelle) : textes v8.6 pas touchés")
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

section("B4 dernier palier possédé : MAX voilé, sans achat")
for _, key in { "DoubleSpeed", "DoubleTraining", "TrainingTier8", "TrainingTier16", "TrainingTier32", "TrainingTier64", "CashTier4", "CashTier8", "CashTier16" } do
	P1:SetAttribute("Pass" .. key, true)
end
settle()
check(card("CashTier16") ~= nil and card("TrainingTier64") ~= nil, "cartes du dernier palier")
if ON then
	check(texts("CashTier16") == "×16|Cash!|16x|16x" and texts("TrainingTier64") == "×64|Speed!|64x|64x", `MAX : {texts("CashTier16")}, {texts("TrainingTier64")}`)
	check(text("CashTier16", "Price") == "MAX" and vis("CashTier16", "BuyButton") and vis("CashTier16", "DisabledVeil"), `Cash : « {text("CashTier16", "Price")} », bouton voilé`)
	check(not vis("CashTier16", "RobuxIcon") and not vis("CashTier16", "GainFrom") and not vis("CashTier16", "GainArrow") and not vis("CashTier16", "Owned"), "MAX : Robux, GainFrom, flèche et Owned cachés")
else
	check(texts("CashTier16") == SAMPLE and not vis("CashTier16", "BuyButton") and vis("CashTier16", "Owned"), "coupé : Owned, pas de bouton, comme avant")
end
local before = #MARKET.prompts
click(card("CashTier16"):FindFirstChild("BuyButton", true))
advance(0.2)
check(#MARKET.prompts == before, "clic sur la carte MAX : aucune fenêtre d'achat")

summary(`boutique1412 boutique {B1412_PASS}`)
