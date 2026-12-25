--!nocheck
-- shopshield : interrupteurs, Ids de banc et mutants posés dans les sources ; Net faux (comme boutiquev26) ; TextService faux qui
-- rend les largeurs mesurées dans Studio le 23/12 (GetTextBoundsAsync, Montserrat Heavy, taille 100).
local function replace(key, from, to)
	local first, last = string.find(SOURCES[key], from, 1, true)
	assert(first, `shopshield : remplacement introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, first - 1) .. to .. string.sub(SOURCES[key], last + 1)
end
local F, M = "shared/Config/Features.luau", "shared/Config/Monetization.luau"
local SHOP = "client/Controllers/RobuxShopController.luau"
local function switch(name, value)
	local cur = string.match(SOURCES[F], `\n\t{name} = (%a+),`)
	assert(cur == "true" or cur == "false", `shopshield : interrupteur {name} introuvable dans Features`)
	replace(F, `\n\t{name} = {cur},`, `\n\t{name} = {tostring(value)},`)
end
for _, name in { "RobuxShop", "VIPPass", "TrainingTiers", "CashTiers", "RobuxTierCards", "RobuxTierCardsV86", "UiMatchMockups", "RobuxShopFixes1612", "RobuxShopV26Fixes1612", "LockOffersL901", "ShopLock", "VipAndX2Boosts", "RobuxCatalogL950", "RobuxPriceStrict", "BaseShield" } do
	switch(name, true)
end
-- Cantin, 26/12 : le bouclier se vend au DEV, avec les trois Ids de Roblox. PROD : trois Ids à 0 tant que les produits n'y sont pas
-- créés, sinon trois Ids différents. Contrôlé sur les sources, avant les Ids de banc.
local PROD_IDS = assert(string.match(SOURCES[M], "BaseShield1h = %d+, BaseShield24h = %d+, BaseShield72h = %d+"), "shopshield : Ids PROD introuvables")
local function trio(text, pattern)
	local a, b, c = string.match(text, pattern)
	return if a == nil then "absents" elseif a == "0" and b == "0" and c == "0" then "zero" elseif a ~= b and b ~= c and a ~= c and #a >= 9 and #b >= 9 and #c >= 9 then "crees" else "melange"
end
SS_REPO = {
	shop = string.match(SOURCES[F], "\n\tBaseShieldShop = (%a+),"),
	shopDev = string.match(SOURCES[F], "\n\tBaseShieldShopDev = (%a+),"),
	prod = trio(PROD_IDS, "1h = (%d+), BaseShield24h = (%d+), BaseShield72h = (%d+)"),
	dev = trio((string.gsub(SOURCES["shared/Config/ProductIds.luau"], "\r", "")), "\n\tBaseShield1h = (%d+),\n\tBaseShield24h = (%d+),\n\tBaseShield72h = (%d+),\n"),
}
switch("BaseShieldShop", SS_PASS ~= "eteint")
switch("BaseShieldShopDev", SS_PASS ~= "eteint")
switch("RobuxPriceCenter", SS_PASS ~= "coupe")
switch("RobuxPriceCenterDev", SS_PASS ~= "coupe")
local BANC_IDS = if SS_PASS ~= "id0" then "BaseShield1h = 9101, BaseShield24h = 9102, BaseShield72h = 9103" else "BaseShield1h = 0, BaseShield24h = 0, BaseShield72h = 0"
if BANC_IDS ~= PROD_IDS then
	replace(M, PROD_IDS, BANC_IDS)
end

local MUTANTS = {
	{ SHOP, "if section.routes and section.routes[offer.key] then", "if true then" }, -- durée sans modèle : vendue sur une autre carte
	{ SHOP, "local model = grid:FindFirstChild(string.format(RobuxShopController.Models.TEMPLATE, offer.key))\n", "local model = grid:FindFirstChild(\"Template_BaseShield1h\")\n" }, -- toutes « 1 HOUR »
	{ M, "if product.ShieldSeconds ~= nil and product.Id == 0 then", "if false then" }, -- produit pas créé montré
	{ SHOP, "local left = (1 - total * k) / 2", "local left = icon.position.X.Scale" }, -- icône pas recentrée
	{ SHOP, "local k = math.min(1, (1 - 2 * fit.MARGIN) / total)", "local k = 1" }, -- jamais réduit
	{ SHOP, "\t\t\t\t\tfit.refresh(card)\n", "\n" }, -- largeur reçue, cartes pas replacées
	{ SHOP, "\tMARGIN = 0.076,", "\tMARGIN = 0.05," }, -- moins de 6 px sur le petit écran
	{ SHOP, "local lead = parts.over * iconWidth", "local lead = 0" }, -- contour de l'icône oublié
	{ SHOP, "parts.waiting = false\n\t\t\t\tfit.refresh(card)\n", "\n" }, -- carte pas encore mise en page : jamais placée
	{ SHOP, "string.match(text, \"^%d+$\") ~= nil and icon.object.Visible", "true" }, -- « MAX » et « Buy » déplacés
	{ SHOP, "\tcurrent.state = v2State()\n\tfitContent(current)", "\tcurrent.state = v2State()" }, -- section hors du défilement
	{ SHOP, "if RobuxShopController.Models.tab(offer) == current and", "if (offer.tab == current or RobuxShopController.Models.tab(offer) == current) and" }, -- aussi dans Boosts
}
if SS_MUTANT > 0 then
	replace(table.unpack(MUTANTS[SS_MUTANT]))
end

NET_FIRES = {}
SOURCES["shared/Net/Net.luau"] = [==[
local Client = setmetatable({}, { __index = function(t, name)
	local remote = {
		Fire = function(_self, ...)
			table.insert(NET_FIRES, { name = name, args = table.pack(...) })
		end,
		Connect = function(_self, fn)
			return { Disconnect = function() end }
		end,
	}
	rawset(t, name, remote)
	return remote
end })
return { Client = Client }
]==]

SS_WIDTHS = { ["19"] = 89, ["29"] = 105, ["30"] = 108, ["49"] = 114, ["59"] = 106, ["69"] = 110, ["79"] = 108, ["99"] = 110, ["119"] = 124, ["149"] = 148, ["179"] = 143, ["199"] = 144, ["249"] = 164, ["299"] = 160, ["349"] = 165, ["399"] = 160, ["499"] = 169, ["699"] = 164, ["799"] = 163, ["899"] = 166, ["999"] = 164, ["1299"] = 195,
	MAX = 220, Buy = 180 } -- ces deux-là : leurres (V0), jamais mesurés par le code
SS_MEASURES = {}
SS_TEXT_SERVICE.GetTextBoundsAsync = function(_, params)
	assert(params.Size == 100 and params.Font ~= nil and params.Width >= 1000, "mesure : taille 100, police du prix, une ligne")
	local width = SS_WIDTHS[params.Text]
	SS_MEASURES[params.Text] = (SS_MEASURES[params.Text] or 0) + 1
	taskLib.wait(0.1) -- la vraie rend la main
	if width == nil then
		error("largeur pas relevée : " .. params.Text)
	end
	return Vector2.new(width, 100)
end
