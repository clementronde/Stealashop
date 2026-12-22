-- Banc menage2212, partie « vitrine » (RobuxShopPreview). VARIANTE : boutique allumee / coupee, vitrine avec / sans.
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
layoutV2(V2)
MARKET.info[2098559046] = { PriceInRobux = 19 }
P1:SetAttribute("Income", 100)
P1:SetAttribute("PaidRandomItems", "allowed")
startClient()
local function settle()
	flush()
	advance(1.2)
end
local LIVE = string.find(VARIANTE, "allumee", 1, true) ~= nil
local AVEC = string.find(VARIANTE, "avec", 1, true) ~= nil
check(Features.RobuxShop == LIVE and Features.RobuxShopPreview == AVEC, "interrupteurs de la variante posés")
settle()
local function dump(step)
	for _, gui in { HUD, V2 } do
		for inst, props in snapshot(gui) do
			for k, v in props do
				local t = type(v)
				if t == "string" or t == "number" or t == "boolean" then
					print(`TRACE {step} | {inst:GetFullName()}.{k} = {tostring(v)}`)
				end
			end
		end
	end
	print(`TRACE {step} | fenêtres d'achat = {#MARKET.prompts}`)
end
dump("arrivee")
local button = hudButton(HUD, "RobuxShopButton")
click(button)
settle()
dump("ouverte")
local card = v2Card(V2, "DoubleCash")
local buy = card and card:FindFirstChild("BuyButton", true)
local before = #MARKET.prompts
if buy then
	click(buy)
	advance(0.2)
end
dump("clic")
local price = card and card:FindFirstChild("Price", true)
if LIVE then
	check(button.Visible == true and V2.Enabled == true, "bouton SHOP visible, boutique ouverte")
	check(#MARKET.prompts == before + 1 and MARKET.prompts[#MARKET.prompts].id == 2098559046, "clic sur ×2 Cash : la fenêtre d'achat du gamepass")
elseif AVEC then
	check(button.Visible == true and V2.Enabled == true, "achats coupés : bouton SHOP visible, vitrine ouverte")
	check(price ~= nil and price.Text == "Soon" and #MARKET.prompts == 0, `achats coupés : « Soon », aucune fenêtre ({price and price.Text}, {#MARKET.prompts})`)
else
	check(button.Visible == false and V2.Enabled == false, "achats coupés sans vitrine : plus de bouton SHOP, écran fermé")
	check(#MARKET.prompts == 0, "aucune fenêtre d'achat")
end
summary(`scénario vitrine {VARIANTE}`)
