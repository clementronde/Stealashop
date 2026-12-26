--!nocheck
-- boutiquev38 : interrupteurs (valeurs du DEV), Ids de banc du bouclier (passe bouclier) et mutants posés dans les sources ; Net faux.
local function replace(key, from, to)
	local first, last = string.find(SOURCES[key], from, 1, true)
	assert(first, `boutiquev38 : remplacement introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, first - 1) .. to .. string.sub(SOURCES[key], last + 1)
end
local F, M = "shared/Config/Features.luau", "shared/Config/Monetization.luau"
local SHOP = "client/Controllers/RobuxShopController.luau"
local function switch(name, value)
	local cur = string.match(SOURCES[F], `\n\t{name} = (%a+),`)
	assert(cur == "true" or cur == "false", `boutiquev38 : interrupteur {name} introuvable dans Features`)
	replace(F, `\n\t{name} = {cur},`, `\n\t{name} = {tostring(value)},`)
end
for _, name in { "RobuxShop", "VIPPass", "TrainingX4", "TrainingTiers", "CashTiers", "SpeedPacks", "RobuxTierCards", "UiMatchMockups", "RobuxShopFixes1612", "RobuxShopV26Fixes1612", "LockOffersL901", "ShopLock", "VipAndX2Boosts", "RobuxCatalogL950", "RobuxPriceStrict", "RobuxPriceCenter", "LuckModelV2", "SleepGuardsBoost", "OpenNowShopHidden", "ServerOffersHidden", "ChanceDetailsView", "BaseShield" } do
	switch(name, true)
end
switch("RobuxTierCardsV86", false) -- comme le jeu : les paliers de la v38 n'en dépendent pas
switch("BaseShieldShop", BV38_PASS == "bouclier")
if BV38_PASS == "bouclier" then
	replace(M, "BaseShield1h = 3752449877, BaseShield24h = 3752449881, BaseShield72h = 3752449890", "BaseShield1h = 9101, BaseShield24h = 9102, BaseShield72h = 9103")
end

local MODELS = "RobuxShopController.Models"
local MUTANTS = {
	{ SHOP, "current.perOffer = not v26 and RobuxShopController.Models.screen(gui)", "current.perOffer = false" }, -- modèles par offre pas lus
	{ SHOP, "\t\tsetVisible(guiObject(frame, \"Icon\"), false) -- L-1008", "\t\t-- L-1008" }, -- image d'une autre offre
	{ SHOP, "\t\tsetVisible(guiObject(frame, \"BestValue\"), false)\n", "" }, -- « BEST VALUE » sur 30 min
	{ SHOP, "\t\tsetVisible(guiObject(frame, \"Title\"), false)\n", "" }, -- « DISPLAYS » sur une autre offre
	{ SHOP, "card.foreign == true or card.model ~= nil or", "card.foreign == true or" }, -- « ×2 » affiché, ×4 vendu
	{ SHOP, "\t\t\tmodel = grid:FindFirstChild(string.format(RobuxShopController.Models.TEMPLATE, RobuxShopController.Models.LADDER[ladder]))\n", "" }, -- palier ×4 hors de DealsSection
	{ SHOP, "if kind ~= \"own\" and kind ~= \"family\" and section.routes", "if section.routes" }, -- modèle de la v26 avant celui de la v38
	{ SHOP, "setText(frame, \"Effect\", if amount then `+{amount}` else offer.effect)", "" }, -- montant d'exemple
	{ SHOP, "\t{ Tab = \"Deals\", Name = \"DealsSection\" }, -- L-1008 : de même\n", "" }, -- exemples ×2 laissés à l'écran
	{ SHOP, "gui:FindFirstChild(RobuxShopController.Models.V26, true) ~= nil then", "false then", "\tcurrent.perOffer = not v26 and ", "\tcurrent.perOffer = " }, -- v26 prise pour la v38
	{ SHOP, "if icon == nil or not (icon:IsA(\"ImageLabel\") or icon:IsA(\"ImageButton\")) then", "if false then" }, -- sans Icon : image d'une autre offre
	{ SHOP, "local kind = \"own\"\n", "local kind = \"common\"\n" }, -- textes et image de Clément écrasés
	{ SHOP, "if RobuxShopController.Models.ladder(offer) == nil then\n\t\t\treturn nil", "if false then\n\t\t\treturn nil" }, -- 24/12 : offre sans carte montrée
	{ SHOP, " and RobuxShopController.Models.tab(offer) ~= nil then", " then" }, -- 24/12 : pack caché proposé par « pas assez d'argent »
}
if BV38_MUTANT > 0 then
	local m = MUTANTS[BV38_MUTANT]
	replace(m[1], m[2], m[3])
	if m[4] then
		replace(m[1], m[4], m[5])
	end
end

NET_FIRES = {}
NET_HANDLERS = {}
SOURCES["shared/Net/Net.luau"] = [==[
local Client = setmetatable({}, { __index = function(t, name)
	local remote = {
		Fire = function(_self, ...)
			table.insert(NET_FIRES, { name = name, args = table.pack(...) })
		end,
		Connect = function(_self, fn)
			NET_HANDLERS[name] = fn
			return { Disconnect = function() end }
		end,
	}
	rawset(t, name, remote)
	return remote
end })
return { Client = Client }
]==]
C950_PASS = "on"
function BV38_AVANT()
	postPrices()
	local f = folder(CONTROLLERS, "RobuxShop")
	moduleScript(f, "ChanceView", "client/Controllers/RobuxShop/ChanceView.luau")
	moduleScript(f, "TrainingTiers", "client/Controllers/RobuxShop/TrainingTiers.luau")
end
SS_TEXT_SERVICE.GetTextBoundsAsync = function(_, params)
	return Vector2.new(#params.Text * 55, 100)
end
-- Prix lus chez Roblox : exprès différents de ceux de la Config (+1000), pour voir d'où vient le prix affiché.
PRICES = {
	DoubleCash = { 2098559046, 1019 }, CashTier4 = { 2122408070, 1049 }, CashTier8 = { 2121100330, 1099 }, CashTier16 = { 2121910179, 1199 }, CashTier32 = { 2130740395, 1399 }, CashTier64 = { 2129846397, 1799 },
	DoubleSpeed = { 2101984255, 1020 }, DoubleTraining = { 2099849032, 1050 }, TrainingTier8 = { 2109367253, 1100 }, TrainingTier16 = { 2108941461, 1200 }, TrainingTier32 = { 2109745236, 1400 }, TrainingTier64 = { 2108738091, 1800 },
	VIP = { 2120434036, 1249 }, AutoCollect = { 2099027027, 1097 }, FastOpen = { 2099039016, 1098 }, ExtraStands = { 2099033063, 1349 }, DoubleLuck = { 2130518376, 1201 },
	Cash10 = { 3735788763, 1029 }, Cash30 = { 3735788830, 1069 }, Cash60 = { 3735788938, 1119 }, Cash180 = { 3735789144, 1251 }, Cash300 = { 3735789195, 1350 }, Cash720 = { 3735789566, 1699 },
	Speed10 = { 3744198037, 1021 }, Speed30 = { 3744198045, 1051 }, Speed60 = { 3744198052, 1079 }, Speed180 = { 3744198064, 1179 }, Speed480 = { 3744198070, 1398 },
	Luck3 = { 3736589743, 1078 }, SleepGuards = { 3744353548, 1080 }, CashX2 = { 3747317444, 1018 }, SpeedX2 = { 3747317525, 1017 }, Lock10 = { 3747317540, 1030 },
	BaseShield1h = { 9101, 1022 }, BaseShield24h = { 9102, 1059 }, BaseShield72h = { 9103, 1118 },
}
function postPrices()
	for _, row in PRICES do
		MARKET.info[row[1]] = { PriceInRobux = row[2] }
	end
end
