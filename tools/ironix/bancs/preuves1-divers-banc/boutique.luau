--!nocheck
-- PREUVES-1, T-858 (P0) : « Avant la création des produits, les cartes sont « Soon » ; après, plus de « Soon » » (cartes
-- ×2 Cash 30 min, ×2 Speed 30 min, Lock 10 min : Features.VipAndX2Boosts, LockOffersL901, avec RobuxTierCardsV86 et
-- ServerLuckLowPrices ; éteints en PROD et dans la candidate). Vrai RobuxShopController (écran v2 d'a208, faux Roblox d'a39,
-- comme boutique1412). Passe P1_PASS (run.sh) :
--   coupee, candidate   interrupteurs éteints (vue PROD) : aucune de ces cartes, rien à vendre ;
--   allumee             les 4 allumés, Ids des produits tels que dans Config/Monetization (0 : pas encore créés) :
--                       « Soon » à la place du prix, un clic n'ouvre aucune fenêtre d'achat ;
--   allumee-ids         les 4 allumés, Ids de banc (9201, 9202, 9203 : produits créés) : prix en Robux, plus de « Soon »,
--                       un clic ouvre une fenêtre d'achat du bon produit.
-- Attendus en littéraux : prix 19, 19 et 30 R$ (Config/Monetization, L-886 et L-901).
local ON = P1_PASS == "allumee" or P1_PASS == "allumee-ids"
local IDS = P1_PASS == "allumee-ids"
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
P1:SetAttribute("Income", 100)
P1:SetAttribute("PaidRandomItems", "allowed")
if IDS then -- produits créés chez Roblox : leur prix se lit (GetProductInfoAsync), comme en jeu
	MARKET.info[9201] = { PriceInRobux = 19 }
	MARKET.info[9202] = { PriceInRobux = 19 }
	MARKET.info[9203] = { PriceInRobux = 30 }
end
startClient()
click(hudButton(HUD, "RobuxShopButton"))
advance(0.5)
check(V2.Enabled == true, `T-858 ({P1_PASS}) écran de la boutique Robux ouvert`)
local function card(key)
	return v2Card(V2, key)
end
local function text(key, name)
	local c = card(key)
	local el = c and c:FindFirstChild(name, true)
	return if el then el.Text else "?"
end
local EXPECT = { { "CashX2", 9201, "19" }, { "SpeedX2", 9202, "19" }, { "Lock10", 9203, "30" } }
for _, e in EXPECT do
	local key, id, price = e[1], e[2], e[3]
	if not ON then
		check(card(key) == nil, `T-858 ({P1_PASS}) {key} : pas de carte, interrupteurs éteints`)
	elseif not IDS then
		check(card(key) ~= nil and text(key, "Price") == "Soon", `T-858 ({P1_PASS}) {key} : produit pas créé (Id 0), « Soon » à la place du prix (« {text(key, "Price")} »)`)
		local before = #MARKET.prompts
		local button = card(key) and card(key):FindFirstChild("BuyButton", true)
		if button then
			click(button)
			advance(0.3)
		end
		check(button ~= nil and #MARKET.prompts == before, `T-858 ({P1_PASS}) {key} : clic, aucune fenêtre d'achat ({#MARKET.prompts - before})`)
		advance(2.5)
		check(text(key, "Price") == "Soon", `T-858 ({P1_PASS}) {key} : toujours « Soon » après le clic`)
	else
		check(card(key) ~= nil and text(key, "Price") == price, `T-858 ({P1_PASS}) {key} : produit créé, prix {price} R$, plus de « Soon » (« {text(key, "Price")} »)`)
		local before = #MARKET.prompts
		local button = card(key) and card(key):FindFirstChild("BuyButton", true)
		if button then
			click(button)
			advance(0.3)
		end
		local last = MARKET.prompts[#MARKET.prompts]
		check(button ~= nil and #MARKET.prompts == before + 1 and last ~= nil and last.id == id, `T-858 ({P1_PASS}) {key} : un clic, une fenêtre d'achat du produit {id} ({#MARKET.prompts - before}, {last and tostring(last.id) or "rien"})`)
		advance(2.5)
	end
end
summary(`preuves1 boutique {P1_PASS}`)
