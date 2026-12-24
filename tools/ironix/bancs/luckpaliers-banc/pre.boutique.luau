--!nocheck
-- luckpaliers, partie boutique : interrupteurs de la v38 allumés (ceux de boutiquev38 ; LuckLadder reste celui du fichier : allumé dans
-- le jeu DEV, éteint en PROD), Ids à 0 (passe zero), Net faux, prix de Roblox différents de ceux de la Config.
local F, IDS = "shared/Config/Features.luau", "shared/Config/ProductIds.luau"
for _, name in { "RobuxShop", "RobuxCrate", "VIPPass", "TrainingX4", "TrainingTiers", "CashTiers", "SpeedPacks", "RobuxTierCards", "UiMatchMockups", "RobuxShopFixes1612", "RobuxShopV26Fixes1612", "RobuxCatalogL950", "RobuxPriceStrict", "RobuxPriceCenter", "LuckModelV2", "ChanceDetailsView", "ChanceDropScreen", "PassTrials" } do
	local n
	SOURCES[F], n = string.gsub(SOURCES[F], `\n\t{name} = %a+,`, `\n\t{name} = true,`, 1)
	assert(n == 1, `luckpaliers : interrupteur {name} introuvable`)
end
LUCK_KEYS = { "DoubleLuck", "LuckTier4", "LuckTier8", "LuckTier16", "LuckTier32", "LuckTier64" }
LUCK_IDS = { 2130140397, 2129664133, 2132982867, 2133316304, 2133000655, 2133250349 }
if LP_PASS == "zero" then
	for i, key in LUCK_KEYS do
		local n
		SOURCES[IDS], n = string.gsub(SOURCES[IDS], `\n\t{key} = {LUCK_IDS[i]},`, `\n\t{key} = 0,`, 1)
		assert(n == 1, `luckpaliers : Id DEV de {key} introuvable`)
	end
end
NET_FIRES = {}
SOURCES["shared/Net/Net.luau"] = [==[
local Client = setmetatable({}, { __index = function(t, name)
	local remote = {
		Fire = function(_self, ...)
			table.insert(NET_FIRES, { name = name, args = table.pack(...) })
		end,
		Connect = function()
			return { Disconnect = function() end }
		end,
	}
	rawset(t, name, remote)
	return remote
end })
return { Client = Client }
]==]
SS_TEXT_SERVICE.GetTextBoundsAsync = function(_, params)
	return Vector2.new(#params.Text * 55, 100)
end
C950_PASS = "on"
function LP_AVANT() -- avant startClient
	local f = folder(CONTROLLERS, "RobuxShop")
	moduleScript(f, "ChanceView", "client/Controllers/RobuxShop/ChanceView.luau")
	moduleScript(f, "TrainingTiers", "client/Controllers/RobuxShop/TrainingTiers.luau")
	for i, id in LUCK_IDS do
		MARKET.info[id] = { PriceInRobux = 1000 + i } -- 1001 à 1006 : jamais un prix de la Config
	end
	MARKET.info[2130518376] = { PriceInRobux = 1201 } -- ×2 Luck en PROD
	for _, id in { 2099561059, 2120464113, 2120398049, 2121195842, 2130284387, 2132330276 } do -- Cash, DEV
		MARKET.info[id] = { PriceInRobux = 2000 }
	end
end
