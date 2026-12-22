--!nocheck
-- Banc caisse5, partie écrans (L-985) : vrais RobuxShopController et ExclusiveShowcaseController sur le faux écran v2 et le faux
-- billboard d'a208. C5_PASS : cinq, coupee ou devjeu (…Dev seul dans le vrai jeu DEV) ; C5_CELLS : 6 (écrans d'aujourd'hui) ou 5
-- (v33 de Clément, sans Odd_6). Vendue seulement si l'écran a une case par objet : 5 et 5, ou 6 et 6.
local FIVE = C5_PASS == "cinq" or C5_PASS == "devjeu"
local SOLD = (FIVE and C5_CELLS == 5) or (not FIVE and C5_CELLS == 6)
local NAMES = if FIVE
	then { "Disco Ball", "Golden Gramophone", "Crystal Skull", "Neon Jukebox", "Golden Planet" }
	else { "Disco Ball", "Golden Gramophone", "Golden Rocket", "Crystal Skull", "Neon Jukebox", "Golden Planet" }
local X1 = if FIVE then { "60%", "25%", "10%", "4%", "1%" } else { "30%", "30%", "25%", "10%", "4%", "1%" }
local X2 = if FIVE then { "20%", "50%", "20%", "8%", "2%" } else { "10%", "10%", "50%", "20%", "8%", "2%" }

local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
local SC = addShowcase()
local function cells(root)
	for n = 1, 6 do
		local odd = root:FindFirstChild(`Odd_{n}`)
		odd.Visible = true
		make("TextLabel", { Name = "ItemName", Text = "ITEM NAME" }, odd)
		make("TextLabel", { Name = "Income", Text = "+$0/s" }, odd)
		if n > C5_CELLS then
			odd:Destroy()
		end
	end
	make("Frame", { Name = "F2R_Shadow_Odd_6" }, root:FindFirstChild("Odd_1").Parent) -- ombre de l'écran converti : pas une case
end
cells(v2El(V2, "Crate"))
cells(SC.template.Root.Odds)
P1:SetAttribute("PaidRandomItems", "allowed")
P1:SetAttribute("Income", 100)
if C5_PASS == "devjeu" then
	for id, price in { [3744400457] = 99, [3744400478] = 249, [3744400495] = 799 } do
		MARKET.info[id] = { PriceInRobux = price }
	end
end
MARKET.info[3744400517] = { PriceInRobux = 99 }
MARKET.info[3744400534] = { PriceInRobux = 249 }
MARKET.info[3744400550] = { PriceInRobux = 799 }
startClient()
advance(0.5)
click(hudButton(HUD, "RobuxShopButton"))
advance(1.2)
local shop = v2El(V2, "Crate")
local hub = showcaseBillboard() and showcaseBillboard().Root.Odds

section(`écrans à {C5_CELLS} cases ({C5_PASS})`)
check(V2.Enabled == true and shop.Visible == SOLD, `boutique ouverte, caisse {if SOLD then "montrée" else "retirée"} (Visible {tostring(shop.Visible)})`)
check((hub ~= nil) == SOLD, `billboard de la caisse du hub {if SOLD then "montré" else "absent"}`)
local SHOP_WARN, HUB_WARN = "[RobuxShop] caisse retirée de la vente", "[ExclusiveShowcase] caisse du hub retirée de la vente"
local function verify(root, where, odds, luck)
	for n = 1, C5_CELLS do
		local odd = root:FindFirstChild(`Odd_{n}`)
		check(odd.Visible == true and odd.Chance.Text == odds[n] and string.upper(odd.ItemName.Text) == string.upper(NAMES[n]), `{where}, {luck}, case {n} : {NAMES[n]} {odds[n]} (lu : {odd.ItemName.Text} {odd.Chance.Text})`)
	end
end
if SOLD and hub then
	verify(shop, "boutique", X1, "×1")
	verify(hub, "hub", X1, "×1")
end
if FIVE and SOLD then
	check(string.find(shop.Odd_2.Income.Text, "^%+%$12%.3?%d*B/s$") ~= nil, `gramophone : revenu Légendaire écrit ({shop.Odd_2.Income.Text})`)
end
-- ×2 Luck : le gamepass permanent du joueur ; les deux écrans suivent sans être rouverts.
P1:SetAttribute("PassDoubleLuck", true)
advance(2.5)
if SOLD and hub then
	verify(shop, "boutique", X2, "×2")
	verify(hub, "hub", X2, "×2")
	local before = #MARKET.prompts
	click(shop:FindFirstChild("BuyButton2", true))
	advance(1)
	check(#MARKET.prompts == before + 1 and logCount(SHOP_WARN) == 0 and logCount(HUB_WARN) == 0, "×3 caisses : une fenêtre d'achat, aucun avertissement")
else
	-- Section cachée, donc ses boutons aussi ; entrée sur PromptPart, puis boutique fermée et rouverte.
	click(V2:FindFirstChild("CloseButton", true))
	advance(1)
	for _ = 1, 2 do
		moveTo(SHOWCASE_PROMPT + Vector3.new(0, 3, 0))
		advance(1)
		moveTo(SHOWCASE_PROMPT + Vector3.new(0, 3, 40))
		advance(1)
	end
	check(V2.Enabled == false, "marcher sur la caisse du hub n'ouvre pas la boutique")
	click(hudButton(HUD, "RobuxShopButton"))
	advance(3)
	check(V2.Enabled == true and shop.Visible == false and showcaseBillboard() == nil, "boutique rouverte : le reste se vend, la caisse reste retirée")
	check(#MARKET.prompts == 0, `aucune fenêtre d'achat ({#MARKET.prompts})`)
	check(logCount(SHOP_WARN, "WARN") == 1 and logCount(HUB_WARN, "WARN") == 1, `un seul avertissement par écran ({logCount(SHOP_WARN)}, {logCount(HUB_WARN)})`)
	check(logHas(`{C5_CELLS} case(s) Odd_<n>`, "WARN") and logHas(`{#NAMES} objets`, "WARN"), `il dit {C5_CELLS} cases pour {#NAMES} objets`)
	check(logCount("[ExclusiveShowcase]", "WARN") == 1, `aucune autre ligne de la caisse du hub ({logCount("[ExclusiveShowcase]", "WARN")})`)
	-- Écran arrivé en retard au client : un compte faux n'est jamais gardé, la caisse revient seule.
	for _, root in { shop, SC.template.Root.Odds } do
		if #NAMES > C5_CELLS then
			local late = root:FindFirstChild(`Odd_{C5_CELLS}`):Clone()
			late.Name = `Odd_{#NAMES}`
			late.Parent = root
		else
			root:FindFirstChild(`Odd_{C5_CELLS}`):Destroy()
		end
	end
	advance(3)
	check(shop.Visible == true and showcaseBillboard() ~= nil, `une case par objet arrivée après coup : la caisse revient à la vente (boutique {tostring(shop.Visible)}, hub {tostring(showcaseBillboard() ~= nil)})`)
end

section("règle de compte des cases (Find.numbered)")
do
	local Find = sharedModule("Contract/Find")
	local function tree(names)
		local odds = make("Frame", { Name = "Odds" })
		for _, name in names do
			make("Frame", { Name = name }, odds)
		end
		return odds
	end
	local function read(names)
		local fits, count = Find.numbered(tree(names), "Odd_", 3)
		return `{tostring(fits)} {count}`
	end
	check(read({ "Odd_1", "Odd_2", "Odd_3", "F2R_Shadow_Odd_4", "Star" }) == "true 3", "3 cases, une ombre : juste")
	check(read({ "Odd_1", "Odd_2" }) == "false 2", "une case manque")
	check(read({ "Odd_1", "Odd_2", "Odd_3", "Odd_4" }) == "false 4", "une case en trop")
	check(read({ "Odd_1", "Odd_2", "Odd_4" }) == "false 3", "bon nombre, mais Odd_3 manque")
	check(read({ "Odd_1", "Odd_2", "Odd_3", "Odd_3" }) == "false 4", "une case en double")
end
check(not logHas("ERREUR"), "aucune erreur")
summary(`caisse5 écrans {C5_PASS} {C5_CELLS}`)
