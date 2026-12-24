--!nocheck
---------------------------------------------------------------- protocole1612, partie boutique (L-943, fiche L-943 de Contract/UI)
-- Vrai RobuxShopController (écran v2 d'a208, faux Roblox d'a39). Les trois actions de l'Exclusive Crate visent les trois
-- produits, dans l'ordre Buy x1, x3, x10, une fenêtre par appui, avant et après fermeture puis réouverture de la boutique ;
-- aucune fenêtre sans appui ; aucun achat finalisé (aucun reçu traité). Attentes en littéraux :
--   prod   Ids de Config/Monetization (PROD) : 3744400517, 3744400534, 3744400550 ;
--   dev    Ids de Config/ProductIds (table Dev, jeu DEV) : 3744400457, 3744400478, 3744400495 ;
--   frames comme prod, mais les trois BuyButton sont des Frame (pose actuelle du DEV, L-943) : le code les achète quand même
--          (clic gauche ou toucher, par InputBegan) et un survol n'ouvre rien.
-- Prix lus chez Roblox (faux) : 99, 249, 799.
local PASS = P1612_PASS
local IDS = if PASS == "dev" then { 3744400457, 3744400478, 3744400495 } else { 3744400517, 3744400534, 3744400550 }
local PRICES = { 99, 249, 799 }
for i = 1, 3 do
	MARKET.info[IDS[i]] = { PriceInRobux = PRICES[i] }
end
P1:SetAttribute("PaidRandomItems", "allowed")

local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
local row = v2El(V2, "Crate.BuyRow")
local buttons = {}
for i = 1, 3 do
	buttons[i] = row:FindFirstChild(`BuyButton{i}`)
end
if PASS == "frames" then
	for i = 1, 3 do
		buttons[i]:Destroy()
		local frame = make("Frame", { Name = `BuyButton{i}` }, row)
		make("TextLabel", { Name = "Count", Text = "x Crates" }, frame)
		make("TextLabel", { Name = "OldPrice", Text = "000" }, frame)
		local content = make("Frame", { Name = "Content" }, frame)
		make("ImageLabel", { Name = "RobuxIcon" }, content)
		make("TextLabel", { Name = "Price", Text = "0" }, content)
		buttons[i] = frame
	end
end
-- 24/12 (c7319b20, L-985, L-1008) : caisse à cinq objets au jeu DEV (ExclusiveCrateFiveDev), vendue seulement par un écran à cinq cases,
-- celui de la boutique v38 (UI_RobuxShop_v2_F2R de la place, relevé le 24/12 : Odd_1 à Odd_5, trois BuyButton). Sur l'écran d'avant, à six
-- cases, elle est retirée de la vente : banc caisse5. Passes prod et frames : six objets, six cases.
if PASS == "dev" then
	v2El(V2, "Crate"):FindFirstChild("Odd_6", true):Destroy()
end
layoutV2(V2)
startClient()

local function settle()
	flush()
	advance(1.2)
end
local function press(i)
	local b = buttons[i]
	if b:IsA("GuiButton") then
		click(b)
	else
		b.InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseButton1 })
		flush()
	end
	advance(0.2)
end
local function prompt(k)
	local p = MARKET.prompts[k]
	return if p then `{p.kind}:{p.id}` else "aucune"
end
local function open()
	click(hudButton(HUD, "RobuxShopButton"))
	settle()
	layoutV2(V2)
end

section(`ouverture ({PASS})`)
open()
check(V2.Enabled == true, "boutique ouverte par le bouton du HUD")
check(v2El(V2, "Crate").Visible == true, "Exclusive Crate montrée")
check(#MARKET.prompts == 0, `aucune fenêtre d'achat sans appui ({#MARKET.prompts})`)
for i = 1, 3 do
	local price = buttons[i]:FindFirstChild("Price", true)
	check(price ~= nil and price.Text == tostring(PRICES[i]), `BuyButton{i} : prix « {if price then price.Text else "absent"} », attendu {PRICES[i]}`)
end

section(`trois appuis, trois produits ({PASS})`)
for i = 1, 3 do
	local before = #MARKET.prompts
	press(i)
	check(#MARKET.prompts == before + 1, `BuyButton{i} : {#MARKET.prompts - before} fenêtre(s), attendu 1`)
	check(prompt(#MARKET.prompts) == `Product:{IDS[i]}`, `BuyButton{i} : {prompt(#MARKET.prompts)}, attendu Product:{IDS[i]}`)
end

section(`fermée puis rouverte ({PASS})`)
click(v2El(V2, "CloseButton"))
settle()
check(V2.Enabled == false, "boutique fermée")
open()
check(V2.Enabled == true, "boutique rouverte")
for _, i in { 3, 1, 2 } do
	local before = #MARKET.prompts
	press(i)
	check(#MARKET.prompts == before + 1, `rouverte, BuyButton{i} : {#MARKET.prompts - before} fenêtre(s), attendu 1 (aucun double branchement)`)
	check(prompt(#MARKET.prompts) == `Product:{IDS[i]}`, `rouverte, BuyButton{i} : {prompt(#MARKET.prompts)}, attendu Product:{IDS[i]}`)
end
-- Deuxième cycle complet : toujours une seule fenêtre par appui.
click(v2El(V2, "CloseButton"))
settle()
open()
local before = #MARKET.prompts
press(2)
check(#MARKET.prompts == before + 1 and prompt(#MARKET.prompts) == `Product:{IDS[2]}`, `2e réouverture, BuyButton2 : {#MARKET.prompts - before} fenêtre(s), {prompt(#MARKET.prompts)}`)

if PASS == "frames" then
	section("survol d'un cadre (frames)")
	before = #MARKET.prompts
	buttons[1].InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseMovement })
	flush()
	advance(0.2)
	check(#MARKET.prompts == before, `survol de BuyButton1 (Frame) : aucune fenêtre ({#MARKET.prompts - before})`)
end

section(`aucun vrai achat ({PASS})`)
local ids = {}
for _, p in MARKET.prompts do
	table.insert(ids, tostring(p.id))
end
check(#MARKET.prompts == 7, `7 fenêtres en tout ({#MARKET.prompts}) : {table.concat(ids, ",")}`)
check(#MARKET.receipts == 0, `aucun reçu traité (aucun achat finalisé) : {#MARKET.receipts}`)

summary(`protocole1612 boutique {PASS}`)
