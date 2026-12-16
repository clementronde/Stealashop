--!nocheck
-- vitrine1712 : interrupteurs posés dans les sources (passe V1712_PASS), Net remplacé par un faux qui note les envois (comme
-- boutique1612). ShowcaseOpensShop absent (base d'avant le lot) : rien de posé, les contrôles « on » doivent rougir.
local function replace(key, from, to)
	local first, last = string.find(SOURCES[key], from, 1, true)
	assert(first, `vitrine1712 : remplacement introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, first - 1) .. to .. string.sub(SOURCES[key], last + 1)
end
local F = "shared/Config/Features.luau"
local function switch(name, value, optional)
	local cur = string.match(SOURCES[F], `\n\t{name} = (%a+),`)
	if cur == nil and optional then
		return false
	end
	assert(cur == "true" or cur == "false", `vitrine1712 : interrupteur {name} introuvable dans Features`)
	replace(F, `\n\t{name} = {cur},`, `\n\t{name} = {tostring(value)},`)
	return true
end
for _, name in { "RobuxShop", "RobuxCrate", "ExclusiveShowcase" } do
	switch(name, true)
end
local ON = V1712_PASS ~= "off"
SWITCH_PRESENT = switch("ShowcaseOpensShop", ON, true)
switch("ShowcaseOpensShopDev", ON, true)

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
