--!nocheck
---------------------------------------------------------------- boutique1612 (L-929 point 3, L-935 points 14 et 20)
-- Écran v2 d'a208 + les éléments de la v26 en cause (VipFeatured, BuyButton1 de la caisse en Frame) ; HUD d'a39 + les « + ».
-- Attentes en littéraux : Ids PROD de Config/Monetization (VIP 2120434036 ; lots de la caisse 3744400517 et 3744400534),
-- prix lus chez Roblox (faux : 249), positions du faux écran (CashSection à 1500 px, SpeedSection à 1900 px du haut de List).
-- Passes : on, off ; test (jeu TEST, PurchasesDisabled) et blocked (PurchasesBlocked : état du serveur pas reçu), allumées,
-- aucune fenêtre ; alt (allumée, HUD sans les noms exacts : PlusIcon dans CashRow et SpeedRow, un leurre dans IncomeRow).
-- Base d'avant le lot (sans l'interrupteur) : attentes « on » gardées, elles doivent rougir.
local ON = B1612_PASS ~= "off"
local BLOCKED = B1612_PASS == "test" or B1612_PASS == "blocked"
local ALT = B1612_PASS == "alt"
local TEST_TEXT = "Not available in test"
local HUD = buildHud(PLAYER_GUI)
local stats = HUD:FindFirstChild("StatsPanel")
local cashRow = make("Frame", { Name = "CashRow" }, stats)
local cashPlus = make("TextButton", { Name = if ALT then "PlusIcon" else "CashPlusButton", Text = "+" }, cashRow)
local speedRow = make("Frame", { Name = "SpeedRow" }, stats)
local speedPlus = make("TextButton", { Name = if ALT then "PlusIcon" else "SpeedPlusButton", Text = "+" }, speedRow)
local decoy = make("TextButton", { Name = "PlusIcon", Text = "+" }, make("Frame", { Name = "IncomeRow" }, stats))

local V2 = buildRobuxShopV2(PLAYER_GUI)
-- v26 : carte VIP du haut dans GamepassesSection (au-dessus de Grid), avec son nom de maquette.
local gamepasses = v2El(V2, "GamepassesSection")
local vip = make("Frame", { Name = "VipFeatured", Position = UDim2.fromScale(0, 0.3), Size = UDim2.fromScale(1, 0.05) }, gamepasses)
make("TextLabel", { Name = "ItemName", Text = "VIP PASS" }, vip)
local vipBuy = make("TextButton", { Name = "BuyButton", Text = "" }, vip)
local vipContent = make("Frame", { Name = "Content" }, vipBuy)
make("ImageLabel", { Name = "RobuxIcon" }, vipContent)
local vipPrice = make("TextLabel", { Name = "Price", Text = "0" }, vipContent)
local vipShadow = make("TextLabel", { Name = "F2R_Shadow_Price", Text = "0" }, vipContent) -- ombre de l'outil de Clément (v26)
-- v26 : l'ombre du nom de carte, sœur d'ItemName dans le Template des gamepasses.
make("TextLabel", { Name = "F2R_Shadow_ItemName", Text = "Sample" }, v2El(V2, "GamepassesSection.Grid.Template"))
-- v26 : BuyButton1 de la caisse est un Frame (relevé de Clément, L-927).
local row = v2El(V2, "Crate.BuyRow")
row:FindFirstChild("BuyButton1"):Destroy()
local frameBuy = make("Frame", { Name = "BuyButton1" }, row)
make("TextLabel", { Name = "Count", Text = "x Crates" }, frameBuy)
make("TextLabel", { Name = "OldPrice", Text = "000" }, frameBuy)
local frameContent = make("Frame", { Name = "Content" }, frameBuy)
make("ImageLabel", { Name = "RobuxIcon" }, frameContent)
make("TextLabel", { Name = "Price", Text = "0" }, frameContent)

MARKET.info[2120434036] = { PriceInRobux = 249 }
MARKET.info[3744400517] = { PriceInRobux = 99 }
MARKET.info[3744400534] = { PriceInRobux = 249 }
P1:SetAttribute("Income", 100)
P1:SetAttribute("PaidRandomItems", "allowed")
-- SpeedSection (BUY SPEED, sous BUY CASH), comme la v26 de boutique1412 : une Grid et son Template.
local speedSection = make("Frame", { Name = "SpeedSection", Size = UDim2.fromScale(1, 0) }, v2El(V2, "Content"))
local speedGrid = make("Frame", { Name = "Grid" }, speedSection)
local speedTemplate = make("Frame", { Name = "Template", Visible = false, Size = UDim2.fromScale(1, 1) }, speedGrid)
make("ImageLabel", { Name = "Icon", Image = "rbxassetid://1" }, speedTemplate)
make("TextLabel", { Name = "ItemName", Text = "Sample" }, speedTemplate)
local speedTemplateBuy = make("TextButton", { Name = "BuyButton", Text = "" }, speedTemplate)
make("TextLabel", { Name = "Price", Text = "0" }, make("Frame", { Name = "Content" }, speedTemplateBuy))
V2_OFFSETS.SpeedSection = 1900
layoutV2(V2)
startClient()

local function lastPrompt()
	local p = MARKET.prompts[#MARKET.prompts]
	return if p then `{p.kind}:{p.id}` else "aucune"
end
local function settle()
	flush()
	advance(1.2)
end

section(`P0 ouverture sans achat ({B1612_PASS})`)
check(FIX_PRESENT == true, "interrupteur RobuxShopFixes1612 présent dans Features")
click(hudButton(HUD, "RobuxShopButton"))
settle()
layoutV2(V2)
check(V2.Enabled == true, "boutique ouverte par le bouton du HUD")
check(#MARKET.prompts == 0, `aucune fenêtre d'achat sans clic ({#MARKET.prompts})`)

section(`P1 VIP du haut (L-929, L-935 point 20 ; {B1612_PASS})`)
local keys = "," .. v2Keys(V2, "GamepassesSection") .. ","
check((string.find(keys, ",VIP,", 1, true) ~= nil) == not ON, `VIP {if ON then "retiré de" else "gardé dans"} la grille : {keys}`)
check(string.find(keys, ",DoubleCash,", 1, true) ~= nil, `les autres gamepasses restent : {keys}`)
local PRICE = if BLOCKED then TEST_TEXT elseif ON then "249" else "0"
check(vipPrice.Text == PRICE, `prix de la carte du haut : {vipPrice.Text}`)
check(vipShadow.Text == PRICE, `ombre du prix de la carte du haut (F2R_Shadow_Price) : {vipShadow.Text}`)
local cashCard = v2Card(V2, "DoubleCash")
local cashShadow = cashCard and cashCard:FindFirstChild("F2R_Shadow_ItemName", true)
check(cashShadow ~= nil and cashShadow.Text == (if ON then "×2 Cash" else "Sample"), `ombre du nom de la carte ×2 Cash : {if cashShadow then cashShadow.Text else "absente"}`)
check(vip:FindFirstChild("ItemName").Text == "VIP PASS", `nom de Clément gardé : {vip:FindFirstChild("ItemName").Text}`)
local SOLD = ON and not BLOCKED -- une fenêtre d'achat attendue au clic
local before = #MARKET.prompts
click(vipBuy)
advance(0.2)
check(#MARKET.prompts == before + (if SOLD then 1 else 0), `clic sur BuyButton du haut : {#MARKET.prompts - before} fenêtre(s)`)
if SOLD then
	check(lastPrompt() == "GamePass:2120434036", `fenêtre du gamepass VIP : {lastPrompt()}`)
end
-- Fermée puis rouverte, VIP pas possédé : un clic = exactement une fenêtre (ni zéro, ni deux branchements).
click(v2El(V2, "CloseButton"))
settle()
click(hudButton(HUD, "RobuxShopButton"))
settle()
layoutV2(V2)
check(V2.Enabled == true, "boutique rouverte")
before = #MARKET.prompts
click(vipBuy)
advance(0.2)
check(#MARKET.prompts == before + (if SOLD then 1 else 0), `rouverte : clic sur BuyButton du haut : {#MARKET.prompts - before} fenêtre(s)`)
P1:SetAttribute("PassVIP", true)
settle()
check(vipBuy.Visible == not ON, `VIP possédé : BuyButton du haut {if ON then "caché" else "inchangé"} ({tostring(vipBuy.Visible)})`)
local after = #MARKET.prompts
click(vipBuy)
advance(0.2)
check(#MARKET.prompts == after, `VIP possédé : clic sans fenêtre ({#MARKET.prompts - after})`)

section(`P2 lots de la caisse (L-935 point 20 ; {B1612_PASS})`)
check(v2El(V2, "Crate").Visible == true, "caisse montrée")
before = #MARKET.prompts
click(v2El(V2, "Crate.BuyRow.BuyButton2"))
advance(0.2)
local CRATE = if BLOCKED then 0 else 1 -- caisse : bogue pur hors interrupteur, achetée aussi coupé ; jamais en TEST ni bloqué
check(#MARKET.prompts == before + CRATE and (BLOCKED or lastPrompt() == "Product:3744400534"), `lot ×3 (bouton) : {#MARKET.prompts - before} fenêtre(s), {lastPrompt()}`)
before = #MARKET.prompts
frameBuy.InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseButton1 })
flush()
advance(0.2)
check(#MARKET.prompts == before + CRATE and (BLOCKED or lastPrompt() == "Product:3744400517"), `lot ×1 (cadre, clic gauche) : {#MARKET.prompts - before} fenêtre(s), {lastPrompt()}`)
before = #MARKET.prompts
frameBuy.InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseMovement })
flush()
advance(0.2)
check(#MARKET.prompts == before, `lot ×1 (cadre) survolé : aucune fenêtre ({#MARKET.prompts - before})`)

section(`P3 boutons « + » du HUD (L-935 point 14 ; {B1612_PASS})`)
click(v2El(V2, "CloseButton"))
settle()
check(V2.Enabled == false, "boutique fermée")
local list = v2El(V2, "List")
list.CanvasPosition = Vector2.new(0, 0)
layoutV2(V2)
before = #MARKET.prompts
click(decoy)
advance(1.5)
check(V2.Enabled == false, `« + » d'une autre ligne (IncomeRow.PlusIcon) : boutique fermée ({tostring(V2.Enabled)})`)
click(cashPlus)
advance(1.5)
layoutV2(V2)
check(V2.Enabled == ON, `« + » de l'argent : boutique {if ON then "ouverte" else "fermée"} ({tostring(V2.Enabled)})`)
if ON then
	check(list.CanvasPosition.Y == 1500, `« + » de l'argent : CashSection en haut (CanvasPosition.Y = {list.CanvasPosition.Y})`)
end
click(speedPlus)
advance(1.5)
layoutV2(V2)
check(V2.Enabled == ON, `« + » de la vitesse : boutique {if ON then "ouverte" else "fermée"} ({tostring(V2.Enabled)})`)
if ON then
	check(list.CanvasPosition.Y == 1900, `« + » de la vitesse : SpeedSection en haut (CanvasPosition.Y = {list.CanvasPosition.Y})`)
end
check(#MARKET.prompts == before, `« + » : aucune fenêtre d'achat ({#MARKET.prompts - before})`)

summary(`boutique1612 {B1612_PASS}`)
