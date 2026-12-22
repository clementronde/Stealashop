--!nocheck
---------------------------------------------------------------- boutiquev26 (Cantin et Clément, 16/12 tard)
-- Écran v2 d'a208 dont GamepassesSection et BoostsSection sont refaites comme la v26 du DEV (voir run.sh). Attentes en littéraux :
-- Ids PROD de Config/Monetization (DoubleCash 2098559046), prix lu chez Roblox (faux : 19), textes de Clément (« MAX », « 1x »).
-- Passes : on (RobuxShopV26Fixes1612 allumé), off (coupé, comme avant). Base d'avant : attentes « on » gardées, elles rougissent.
local ON = BV26_PASS ~= "off"
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
local content = v2El(V2, "Content")
for _, name in { "GamepassesSection", "BoostsSection" } do
	v2El(V2, name):Destroy()
end
-- Texte de la v26 : l'ombre noire F2R_Shadow_<Nom> d'abord (sœur, même texte, même visibilité), puis le texte.
local function text26(parent, name, value, visible)
	make("TextLabel", { Name = "F2R_Shadow_" .. name, Text = value, Visible = visible ~= false }, parent)
	return make("TextLabel", { Name = name, Text = value, Visible = visible ~= false }, parent)
end
local function buy26(card, price)
	local buy = make("TextButton", { Name = "BuyButton", Text = "" }, card)
	local inner = make("Frame", { Name = "Content" }, buy)
	make("Frame", { Name = "RobuxIcon" }, inner)
	text26(inner, "Price", price)
	return buy
end
-- Modèle enveloppé par boutique_v26_layouts.luau : cadre invisible { Shadow, Card }.
local function wrapper(grid, name)
	local outer = make("Frame", { Name = name, Visible = false, Size = UDim2.fromScale(0.5, 0.5) }, grid)
	make("Frame", { Name = "Shadow" }, outer)
	local card = make("Frame", { Name = "Card", Size = UDim2.fromScale(1, 1) }, outer)
	make("ImageLabel", { Name = "Icon", Image = "rbxassetid://1" }, card)
	return card
end
-- GamepassesSection : VipFeatured, puis Grid (UIListLayout) avec un Template sans Owned ni TitleMult (maquette : AUTO COLLECT).
local gamepasses = make("Frame", { Name = "GamepassesSection", Size = UDim2.fromScale(1, 0) }, content)
local vip = make("Frame", { Name = "VipFeatured" }, gamepasses)
text26(vip, "ItemName", "VIP!")
buy26(vip, "249")
local gpGrid = make("Frame", { Name = "Grid" }, gamepasses)
make("UIListLayout", { Name = "UIListLayout" }, gpGrid)
local gpCard = wrapper(gpGrid, "Template")
text26(gpCard, "ItemName", "AUTO COLLECT")
text26(gpCard, "Effect", "CASH COLLECTS ITSELF, ANYWHERE")
buy26(gpCard, "99")
make("TextButton", { Name = "GiftButton", Text = "" }, gpCard)
-- BoostsSection : Grid (UIGridLayout) avec Template (maquette : Server Luck!), Template_Cash, Template_Speed, Template_OpenNow.
local boosts = make("Frame", { Name = "BoostsSection", Size = UDim2.fromScale(1, 0) }, content)
local bGrid = make("Frame", { Name = "Grid" }, boosts)
bGrid:SetAttribute("Columns", 1)
make("UIGridLayout", { Name = "UIGridLayout" }, bGrid)
local function boostCard(name, title, word)
	local card = wrapper(bGrid, name)
	text26(card, "TitleMult", "DOUBLE")
	text26(card, "ItemName", word)
	text26(card, "GainFrom", "1x")
	text26(card, "Gain", "2x")
	text26(card, "Effect", "30 MINUTES")
	buy26(card, "149")
	make("ImageLabel", { Name = "GainArrow" }, card)
	return card
end
boostCard("Template", "DOUBLE", "Server Luck!")
boostCard("Template_Cash", "DOUBLE", "Cash!")
boostCard("Template_Speed", "DOUBLE", "Speed!")
local openNow = wrapper(bGrid, "Template_OpenNow")
text26(openNow, "ItemName", "Open Now!")
text26(openNow, "Gain", "INSTANT")
buy26(openNow, "19")
-- Les grilles en plus (L-900) et le choix des modèles de la v26 viennent de UI/UiMatch : posé dans l'arbre de modules.
moduleScript(CONTROLLERS:FindFirstChild("UI"), "UiMatch", "client/Controllers/UI/UiMatch.luau")
layoutV2(V2)

MARKET.info[2098559046] = { PriceInRobux = 19 }
P1:SetAttribute("Income", 100)
P1:SetAttribute("PaidRandomItems", "allowed")
startClient()

local function settle()
	flush()
	advance(1.2)
end
-- Élément `name` (premier trouvé) de la carte d'une offre, ou nil.
local function el(key, name)
	local c = v2Card(V2, key)
	return c and c:FindFirstChild(name, true)
end
local function vis(key, name)
	local e = el(key, name)
	return if e then tostring(e.Visible) else "absent"
end
local function txt(key, name)
	local e = el(key, name)
	return if e then e.Text else "absent"
end

section(`S0 ouverture ({BV26_PASS})`)
check(FIX_PRESENT == true, "interrupteur RobuxShopV26Fixes1612 présent dans Features")
click(hudButton(HUD, "RobuxShopButton"))
settle()
check(V2.Enabled == true, "boutique ouverte par le bouton du HUD")
check(#MARKET.prompts == 0, `aucune fenêtre d'achat sans clic ({#MARKET.prompts})`)
check(v2Card(V2, "Lock10") ~= nil and v2Card(V2, "SleepGuards") ~= nil, "cartes Lock 10 min et Sleeping Guards présentes")
check(v2Card(V2, "Lock10") and v2Card(V2, "Lock10").Parent == bGrid, "Lock 10 min dans BoostsSection.Grid")
check(v2Card(V2, "CashX2") ~= nil, "carte ×2 Cash (boost, Template_Cash) présente")

section(`S1 textes cachés et leurs ombres : « x1 » de Lock 10 min et Sleeping Guards ({BV26_PASS})`)
for _, key in { "Lock10", "SleepGuards" } do
	check(txt(key, "ItemName") ~= "Server Luck!", `{key} : nom écrit ({txt(key, "ItemName")})`)
	for _, name in { "GainFrom", "Gain", "TitleMult" } do
		check(vis(key, name) == "false", `{key} : {name} caché ({vis(key, name)})`)
		local shadow = `F2R_Shadow_{name}`
		check(vis(key, shadow) == (if ON then "false" else "true"), `{key} : {shadow} {if ON then "caché avec son texte" else "laissé visible (comme avant)"} ({vis(key, shadow)}, « {txt(key, shadow)} »)`)
	end
end
-- Carte ×2 Cash (Template_Cash) : « DOUBLE Cash! 1x → 2x » de Clément, textes et ombres visibles (aucune régression).
for _, name in { "TitleMult", "GainFrom", "Gain" } do
	check(vis("CashX2", name) == "true" and vis("CashX2", `F2R_Shadow_{name}`) == "true", `×2 Cash : {name} et son ombre visibles ({vis("CashX2", name)}, {vis("CashX2", `F2R_Shadow_{name}`)})`)
end
check(txt("CashX2", "GainFrom") == "1x" and txt("CashX2", "F2R_Shadow_GainFrom") == "1x", `×2 Cash : GainFrom « {txt("CashX2", "GainFrom")} », ombre « {txt("CashX2", "F2R_Shadow_GainFrom")} »`)

section(`S2 gamepass pas possédé : prix et achat ({BV26_PASS})`)
check(v2Card(V2, "DoubleCash") ~= nil and v2Card(V2, "DoubleCash").Parent == gpGrid, "carte ×2 Cash (gamepass) dans GamepassesSection.Grid")
check(vis("DoubleCash", "BuyButton") == "true" and txt("DoubleCash", "Price") == "19", `×2 Cash : bouton {vis("DoubleCash", "BuyButton")}, prix « {txt("DoubleCash", "Price")} »`)
local before = #MARKET.prompts
click(el("DoubleCash", "BuyButton"))
advance(0.2)
local last = MARKET.prompts[#MARKET.prompts]
check(#MARKET.prompts == before + 1 and last and last.id == 2098559046, `clic : une fenêtre du gamepass ×2 Cash ({#MARKET.prompts - before}, {if last then last.id else "aucune"})`)

section(`S3 derniers paliers possédés : {LAST_CASH} et ×64 Speed ({BV26_PASS})`)
for _, key in { "DoubleCash", "CashTier4", "CashTier8", "CashTier16", if LAST_CASH == "CashTier64" then "CashTier32" else "CashTier16", LAST_CASH, "DoubleSpeed", "DoubleTraining", "TrainingTier8", "TrainingTier16", "TrainingTier32", "TrainingTier64", "AutoCollect", "FastOpen" } do
	P1:SetAttribute("Pass" .. key, true)
end
settle()
settle()
for _, key in { LAST_CASH, "TrainingTier64" } do
	local c = v2Card(V2, key)
	check(c ~= nil and c.Parent == gpGrid, `{key} : carte dans GamepassesSection.Grid`)
	check(vis(key, "BuyButton") == (if ON then "true" else "false"), `{key} : BuyButton {if ON then "montré (MAX)" else "caché (comme avant)"} ({vis(key, "BuyButton")})`)
	if ON then
		check(txt(key, "Price") == "MAX", `{key} : Price « {txt(key, "Price")} »`)
		check(txt(key, "F2R_Shadow_Price") == "MAX", `{key} : ombre du prix « {txt(key, "F2R_Shadow_Price")} »`)
		check(vis(key, "RobuxIcon") == "false", `{key} : RobuxIcon caché ({vis(key, "RobuxIcon")})`)
	end
	before = #MARKET.prompts
	click(el(key, "BuyButton"))
	advance(0.2)
	check(#MARKET.prompts == before, `{key} : clic sur MAX sans fenêtre ({#MARKET.prompts - before})`)
end
check(v2Card(V2, "CashTier8") == nil and v2Card(V2, "DoubleCash") == nil and (LAST_CASH == "CashTier16" or v2Card(V2, "CashTier16") == nil and v2Card(V2, "CashTier32") == nil), `une seule carte de l'échelle Cash ({LAST_CASH})`)
-- Auto Collect possédé : la v26 n'a pas d'état « possédé » (ni Owned) : bouton caché, comme avant (demande à Clément).
check(vis("AutoCollect", "BuyButton") == "false", `Auto Collect possédé : BuyButton caché ({vis("AutoCollect", "BuyButton")})`)
check(txt("AutoCollect", "Price") ~= "MAX", `Auto Collect possédé : pas de « MAX » inventé ({txt("AutoCollect", "Price")})`)
-- Fermée puis rouverte : l'état MAX tient (cartes refaites).
click(v2El(V2, "CloseButton"))
settle()
click(hudButton(HUD, "RobuxShopButton"))
settle()
check(vis(LAST_CASH, "BuyButton") == (if ON then "true" else "false") and (not ON or txt(LAST_CASH, "Price") == "MAX"), `rouverte : {LAST_CASH} {vis(LAST_CASH, "BuyButton")}, « {txt(LAST_CASH, "Price")} »`)
check(#MARKET.prompts == before, `aucune fenêtre d'achat sans clic ({#MARKET.prompts - before})`)

summary(`boutiquev26 {BV26_PASS}`)
