--!nocheck
-- boutiquev26 : interrupteurs posés dans les sources (passe BV26_PASS), Net remplacé par un faux qui note les envois (comme
-- boutique1612). RobuxShopV26Fixes1612 absent (base d'avant le correctif) : rien de posé, les contrôles « on » doivent rougir.
-- Les bancs prennent les valeurs X (pas XDev : ProductIds.IsDev faux) : chaque interrupteur allumé dans le DEV est posé à true.
local function replace(key, from, to)
	local first, last = string.find(SOURCES[key], from, 1, true)
	assert(first, `boutiquev26 : remplacement introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, first - 1) .. to .. string.sub(SOURCES[key], last + 1)
end
local F = "shared/Config/Features.luau"
local function switch(name, value, optional)
	local cur = string.match(SOURCES[F], `\n\t{name} = (%a+),`)
	if cur == nil and optional then
		return false
	end
	assert(cur == "true" or cur == "false", `boutiquev26 : interrupteur {name} introuvable dans Features`)
	replace(F, `\n\t{name} = {cur},`, `\n\t{name} = {tostring(value)},`)
	return true
end
-- État du DEV au 16/12 (valeurs X ou XDev à true dans Features) pour la boutique.
for _, name in { "RobuxShop", "VIPPass", "TrainingTiers", "CashTiers", "RobuxTierCards", "RobuxTierCardsV86", "UiMatchMockups", "RobuxShopFixes1612", "LockOffersL901", "SleepGuardsBoost", "ShopLock", "VipAndX2Boosts" } do
	switch(name, true)
end
local ON = BV26_PASS ~= "off"
-- L-950 (Cantin 17/12) : ×32 et ×64 Cash en vente, ×64 devient le dernier palier de l'échelle Cash.
LAST_CASH = if BV26_PASS == "avant950" then "CashTier16" else "CashTier64"
if BV26_PASS == "avant950" then
	switch("RobuxCatalogL950", false)
	switch("RobuxCatalogL950Dev", false)
end
FIX_PRESENT = switch("RobuxShopV26Fixes1612", ON, true)
switch("RobuxShopV26Fixes1612Dev", ON, true)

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
