--!nocheck
-- boutique1612 : interrupteurs posés dans les sources (passe B1612_PASS), Net remplacé par un faux qui note les envois (comme
-- boutique1412). RobuxShopFixes1612 absent (base d'avant le lot) : rien de posé, les contrôles « on » doivent rougir.
local function replace(key, from, to)
	local first, last = string.find(SOURCES[key], from, 1, true)
	assert(first, `boutique1612 : remplacement introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, first - 1) .. to .. string.sub(SOURCES[key], last + 1)
end
local F = "shared/Config/Features.luau"
local function switch(name, value, optional)
	local cur = string.match(SOURCES[F], `\n\t{name} = (%a+),`)
	if cur == nil and optional then
		return false
	end
	assert(cur == "true" or cur == "false", `boutique1612 : interrupteur {name} introuvable dans Features`)
	replace(F, `\n\t{name} = {cur},`, `\n\t{name} = {tostring(value)},`)
	return true
end
for _, name in { "RobuxShop", "VIPPass", "RobuxCrate" } do
	switch(name, true)
end
local ON = B1612_PASS ~= "off"
FIX_PRESENT = switch("RobuxShopFixes1612", ON, true)
switch("RobuxShopFixes1612Dev", ON, true)
-- Passe test : jeu TEST (Config/ProductIds.PurchasesDisabled vrai, tous les Ids à 0). Passe blocked : achats fermés sur ce
-- client seulement (ProductIds.PurchasesBlocked : état du serveur pas reçu), PurchasesDisabled faux.
local P = "shared/Config/ProductIds.luau"
if B1612_PASS == "test" then
	replace(P, "local PURCHASES_OFF = IS_TEST or PURCHASES_CUT", "local PURCHASES_OFF = true")
elseif B1612_PASS == "blocked" then
	replace(P, "function ProductIds.PurchasesBlocked(): (boolean, string?)\n", "function ProductIds.PurchasesBlocked(): (boolean, string?)\n\tdo return true, \"Pending\" end\n")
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
