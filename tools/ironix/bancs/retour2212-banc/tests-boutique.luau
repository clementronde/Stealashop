--!nocheck
-- Banc retour2212, scénario boutique : le vrai RobuxShopController pendant un essai gratuit (attributs du serveur posés à la
-- main : Pass<Clé> et PassTrial<Clé>). Attentes en littéraux : ×2 Speed 2101984255, ×2 Cash lu dans Config/Monetization.
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
P1:SetAttribute("Income", 100)
P1:SetAttribute("PaidRandomItems", "allowed")
layoutV2(V2)
startClient()
local function settle()
	flush()
	advance(1.2)
	layoutV2(V2)
end
click(hudButton(HUD, "RobuxShopButton"))
settle()
local function keys()
	return "," .. v2Keys(V2, "GamepassesSection") .. ","
end
local function has(key)
	return string.find(keys(), "," .. key .. ",", 1, true) ~= nil
end
local function buyable(key)
	local card = v2Card(V2, key)
	local before = #MARKET.prompts
	if card == nil then
		return false
	end
	local button = card:FindFirstChild("BuyButton")
	if button.Visible then
		click(button)
		advance(0.5)
	end
	local last = MARKET.prompts[#MARKET.prompts]
	return #MARKET.prompts == before + 1 and last.kind == "GamePass" and last.id
end
for _, case in { { key = "DoubleSpeed", next = "Speed4", id = 2101984255 }, { key = "DoubleCash" } } do
	local key = case.key
	section(`{key} en essai`)
	check(has(key), `rien : carte {key} ({keys()})`)
	local others = keys()
	P1:SetAttribute("PassTrial" .. key, true)
	P1:SetAttribute("Pass" .. key, true)
	settle()
	check(keys() == others, `en essai : mêmes cartes et mêmes paliers ({keys()})`)
	local owned = v2Card(V2, key) and v2Card(V2, key):FindFirstChild("Owned")
	check(owned ~= nil and owned.Visible == false, "en essai : pas « Owned »")
	local id = buyable(key)
	check(type(id) == "number" and (case.id == nil or id == case.id), `en essai : achetable ({tostring(id)})`)
	advance(5)
	P1:SetAttribute("PassTrial" .. key, nil) -- acheté : seul PassTrial change
	settle()
	check(keys() ~= others or v2Card(V2, key):FindFirstChild("Owned").Visible, `acheté : palier suivant ou « Owned » ({keys()})`)
	check(buyable(key) == false, "acheté : plus d'achat")
end
summary("scénario retour2212-boutique")
