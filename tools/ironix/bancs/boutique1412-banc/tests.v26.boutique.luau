--!nocheck
---------------------------------------------------------------- boutique1412, partie boutique, passes v26 et v86 (L-890, 15/12)
-- v26 : écran de Clément (tools/clement/f2r_ui_boutique_v9_code_pret.luau, UI_RobuxShop_v2_F2R) : aucune carte Preview_*, aucune
-- UIGridLayout ; BoostsSection.Grid porte Template, Template_Cash, Template_Speed, Template_OpenNow ; CashSection : Grid,
-- GridLarge, GridWide ; SpeedSection : Grid, GridLarge ; chaque grille un Template. Chaque modèle porte l'attribut Src (son nom) :
-- la carte clonée le garde, ce qui dit de quel modèle elle vient.
-- v86 : écran d'a208 d'avant (Grid et Preview_*), plus GridLarge et GridWide de la v8 dans CashSection (cartes d'exemple aux icônes
-- des packs) : doit marcher comme avant (grille choisie par l'icône d'exemple, ×2 Cash dans Template). Attentes en littéraux.
local V26 = B1412_PASS == "v26"
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
local function card26(parent, name, withPreviewIcon)
	local frame = make("Frame", { Name = name, Visible = false, Size = UDim2.fromScale(1, 1) }, parent)
	frame:SetAttribute("Src", name)
	local icon = make("ImageLabel", { Name = "Icon", Image = "rbxassetid://1" }, frame)
	if withPreviewIcon then
		icon:SetAttribute("IconAsset", withPreviewIcon)
	end
	make("TextLabel", { Name = "ItemName", Text = "Sample" }, frame)
	make("TextButton", { Name = "GiftButton", Text = "", Visible = true }, frame) -- L-915 : Server Luck le cache
	make("TextLabel", { Name = "Gain", Text = "+$1.2K" }, frame)
	local buy = make("TextButton", { Name = "BuyButton", Text = "" }, frame)
	local content = make("Frame", { Name = "Content" }, buy)
	make("ImageLabel", { Name = "RobuxIcon" }, content)
	make("TextLabel", { Name = "Price", Text = "0" }, content)
	return frame
end
local function grid26(section, gridName, templates)
	local grid = make("Frame", { Name = gridName }, section)
	for _, name in templates do
		card26(grid, name)
	end
	return grid
end
if V26 then
	v2El(V2, "Tabs"):Destroy() -- la v26 est une seule page, sans onglets (liaison L-910, 15/12)
	local content = v2El(V2, "Content")
	for _, name in { "GamepassesSection", "BoostsSection", "CashSection" } do
		v2El(V2, name):Destroy()
	end
	grid26(make("Frame", { Name = "GamepassesSection", Size = UDim2.fromScale(1, 0) }, content), "Grid", { "Template" })
	grid26(make("Frame", { Name = "BoostsSection", Size = UDim2.fromScale(1, 0) }, content), "Grid", { "Template", "Template_Cash", "Template_Speed", "Template_OpenNow" })
	local cash = make("Frame", { Name = "CashSection", Size = UDim2.fromScale(1, 0) }, content)
	grid26(cash, "Grid", { "Template" })
	grid26(cash, "GridLarge", { "Template" })
	grid26(cash, "GridWide", { "Template" })
	local speed = make("Frame", { Name = "SpeedSection", Size = UDim2.fromScale(1, 0) }, content)
	grid26(speed, "Grid", { "Template" })
	grid26(speed, "GridLarge", { "Template" })
	V2_OFFSETS.SpeedSection = 1900
	layoutV2(V2)
else
	for _, section in { "GamepassesSection", "BoostsSection", "CashSection" } do
		v2El(V2, `{section}.Grid.Template`):SetAttribute("Src", "Template")
	end
	local cash = v2El(V2, "CashSection")
	for _, entry in { { "GridLarge", "UI_Icon_DP_Cash_4" }, { "GridWide", "UI_Icon_DP_Cash_6" } } do
		local grid = make("Frame", { Name = entry[1], Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromScale(1, 0.3) }, cash)
		card26(grid, "Template"):SetAttribute("Src", entry[1])
		local preview = card26(grid, "Preview_1")
		preview.Visible = true
		preview:FindFirstChild("Icon"):SetAttribute("IconAsset", entry[2])
	end
end
-- Les grilles en plus (L-900) viennent de UI/UiMatch : le banc ne le met pas dans son arbre de modules, on l'y pose.
moduleScript(CONTROLLERS:FindFirstChild("UI"), "UiMatch", "client/Controllers/UI/UiMatch.luau")
P1:SetAttribute("Income", 100)
P1:SetAttribute("PaidRandomItems", "allowed")
startClient()
click(hudButton(HUD, "RobuxShopButton"))
advance(0.5)
flush()
advance(1.2)
check(V2.Enabled == true, "écran v2 ouvert")
check((v2El(V2, "Tabs") == nil) == V26, `onglets : {if V26 then "absents (v26), la boutique s'ouvre" else "présents (v8.6)"}`)

local function card(key)
	return v2Card(V2, key)
end
-- « grille/modèle » d'une carte, ou « absente ».
local function where(key)
	local c = card(key)
	return if c then `{c.Parent.Name}/{c:GetAttribute("Src")}` else "absente"
end

section(`V1b GiftButton (L-915, {B1412_PASS})`)
local function giftVisible(key)
	local c = card(key)
	local g = c and c:FindFirstChild("GiftButton", true)
	return if g then tostring(g.Visible) else "absent"
end
if V26 then
	for _, key in { "ServerLuck2", "ServerLuck4", "ServerLuck8" } do
		if card(key) then
			check(giftVisible(key) == "false", `{key} : GiftButton caché ({giftVisible(key)})`)
		end
	end
	check(card("ServerLuck2") ~= nil, "ServerLuck2 : carte présente")
	-- Cantin 18/12 (Features.RobuxGift, allumé dans le dépôt ; attente d'avant, « gardé » : tests.v26.boutique.luau.avant-cadeau) :
	-- un bouton cadeau n'est montré que si son offre peut être offerte ; ici aucun produit cadeau n'est créé (Ids à 0) et
	-- les gamepasses sont en Réserve : caché partout (banc cadeau : montré sur une offre offrable).
	for _, key in { "Luck3", "Lock10", "CashX2", "VIP", "DoubleCash" } do
		check(giftVisible(key) == "false", `{key} : GiftButton caché sans cadeau possible ({giftVisible(key)})`)
	end
end

section(`V1 cartes de l'onglet Boosts ({B1412_PASS})`)
check(where("CashX2") == (if V26 then "Grid/Template_Cash" else "Grid/Template"), `×2 Cash : {where("CashX2")}`)
check(where("SpeedX2") == (if V26 then "Grid/Template_Speed" else "Grid/Template"), `×2 Speed : {where("SpeedX2")}`)
if card("OpenNow") then
	check(where("OpenNow") == (if V26 then "Grid/Template_OpenNow" else "Grid/Template"), `Open Now : {where("OpenNow")}`)
end
check(where("Luck3") == "Grid/Template" and where("ServerLuck2") == "Grid/Template" and where("Lock10") == "Grid/Template" and where("SleepGuards") == "Grid/Template", `autres boosts dans Template : {where("Luck3")}, {where("ServerLuck2")}, {where("Lock10")}, {where("SleepGuards")}`)
check(where("DoubleCash") == "Grid/Template" and where("VIP") == "Grid/Template", `gamepasses : {where("DoubleCash")}, {where("VIP")}`)

section(`V2 packs d'argent ({B1412_PASS})`)
check(where("Cash10") == "Grid/Template" and where("Cash30") == "Grid/Template" and where("Cash60") == "Grid/Template", `10 min, 30 min, 1 h : {where("Cash10")}, {where("Cash30")}, {where("Cash60")}`)
check(where("Cash180") == (if V26 then "GridLarge/Template" else "GridLarge/GridLarge"), `3 h : le modèle de sa grille ({where("Cash180")})`)
check(where("Cash300") == (if V26 then "GridLarge/Template" else "Grid/Template"), `5 h : {where("Cash300")}`)
check(where("Cash720") == (if V26 then "GridWide/Template" else "GridWide/GridWide"), `12 h : {where("Cash720")}`)

if V26 then
	section("V3 packs de vitesse (v26)")
	check(where("Speed10") == "Grid/Template" and where("Speed30") == "Grid/Template" and where("Speed60") == "Grid/Template", `10 min, 30 min, 1 h : {where("Speed10")}, {where("Speed30")}, {where("Speed60")}`)
	check(where("Speed180") == "GridLarge/Template" and where("Speed480") == "GridLarge/Template", `3 h, 8 h : {where("Speed180")}, {where("Speed480")}`)
	local grid = v2El(V2, "SpeedSection.Grid")
	check(grid ~= nil and v2El(V2, "SpeedSection").Visible == true, "section Speed montrée")
end

section(`V4 achat et textes ({B1412_PASS})`)
local function text(key, name)
	local c = card(key)
	local el = c and c:FindFirstChild(name, true)
	return if el then el.Text else "?"
end
if V26 then
	check(text("Cash10", "Gain") == "+$60K", `Cash 10 min : Gain {text("Cash10", "Gain")}`)
	check(text("Cash180", "Gain") == "+$1M", `Cash 3 h : Gain {text("Cash180", "Gain")}`)
end
check(text("CashX2", "ItemName") == "×2 Cash" and text("SpeedX2", "ItemName") == "×2 Speed", `noms : {text("CashX2", "ItemName")}, {text("SpeedX2", "ItemName")}`)
check(previewsLeft(V2) == 0, `cartes d'exemple retirées : {previewsLeft(V2)} restante(s)`)
local before = #MARKET.prompts
click(card("Cash720"):FindFirstChild("BuyButton", true))
advance(0.2)
check(#MARKET.prompts == before + 1, `clic sur la carte 12 h (grille large) : une fenêtre d'achat ({#MARKET.prompts - before})`)

summary(`boutique1412 boutique {B1412_PASS}`)
