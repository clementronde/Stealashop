--!nocheck
-- Banc caisse5, partie écrans (L-985) : vrais RobuxShopController et ExclusiveShowcaseController sur le faux écran v2 et le faux
-- billboard d'a208. C5_PASS : cinq ou coupee ; C5_CELLS : 6 (écrans d'aujourd'hui) ou 5 (v33 de Clément, sans Odd_6).
local FIVE = C5_PASS == "cinq"
local NAMES = if FIVE
	then { "Disco Ball", "Golden Gramophone", "Crystal Skull", "Neon Jukebox", "Golden Planet" }
	else { "Disco Ball", "Golden Gramophone", "Golden Rocket", "Crystal Skull", "Neon Jukebox", "Golden Planet" }
local X1 = if FIVE then { "60%", "25%", "10%", "4%", "1%" } else { "30%", "30%", "25%", "10%", "4%", "1%" }
local X2 = if FIVE then { "20%", "50%", "20%", "8%", "2%" } else { "10%", "10%", "50%", "20%", "8%", "2%" }
local SAMPLE = "?%" -- texte de la maquette, jamais une chance écrite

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
end
cells(v2El(V2, "Crate"))
cells(SC.template.Root.Odds)
P1:SetAttribute("PaidRandomItems", "allowed")
P1:SetAttribute("Income", 100)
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
check(V2.Enabled == true and shop.Visible == true, "boutique ouverte, caisse montrée")
check(hub ~= nil, "billboard de la caisse du hub montré")
local function verify(root, where, odds, luck)
	for n = 1, C5_CELLS do
		local odd = root:FindFirstChild(`Odd_{n}`)
		if n <= #NAMES then
			check(odd.Visible == true and odd.Chance.Text == odds[n] and string.upper(odd.ItemName.Text) == string.upper(NAMES[n]), `{where}, {luck}, case {n} : {NAMES[n]} {odds[n]} (lu : {odd.ItemName.Text} {odd.Chance.Text})`)
		else
			check(odd.Visible == false and odd.Chance.Text == SAMPLE, `{where}, {luck} : case {n} en trop cachée, aucune chance écrite (Visible {tostring(odd.Visible)}, « {odd.Chance.Text} »)`)
		end
	end
end
verify(shop, "boutique", X1, "×1")
verify(hub, "hub", X1, "×1")
if FIVE then
	check(string.find(shop.Odd_2.Income.Text, "^%+%$12%.3?%d*B/s$") ~= nil, `gramophone : revenu Légendaire écrit ({shop.Odd_2.Income.Text})`)
end
-- ×2 Luck : le gamepass permanent du joueur ; les deux écrans suivent sans être rouverts.
P1:SetAttribute("PassDoubleLuck", true)
advance(2.5)
verify(shop, "boutique", X2, "×2")
verify(hub, "hub", X2, "×2")
check(not logHas("ERREUR"), "aucune erreur")
summary(`caisse5 écrans {C5_PASS} {C5_CELLS}`)
