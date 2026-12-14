--!nocheck
-- boutique1412, partie boutique : comme robuxbulles (faux Roblox d'a39, écran v2 d'a208), interrupteurs du lot déjà posés
-- par run.sh (passe B1412_PASS). Le décor de la boutique d'aujourd'hui est posé ici (pour ne pas dépendre d'un changement
-- ailleurs) ; un remplacement introuvable arrête la passe.
local function replace(key, from, to)
	local first, last = string.find(SOURCES[key], from, 1, true)
	assert(first, `boutique1412 : remplacement introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, first - 1) .. to .. string.sub(SOURCES[key], last + 1)
end
local F = "shared/Config/Features.luau"
local function switch(name, value)
	local cur = string.match(SOURCES[F], `\n\t{name} = (%a+),`)
	assert(cur == "true" or cur == "false", `boutique1412 : interrupteur {name} introuvable dans Features`)
	replace(F, `\n\t{name} = {cur},`, `\n\t{name} = {tostring(value)},`)
end
for _, name in { "RobuxShop", "ServerLuck", "ServerLuckStairs", "ServerLuckHideNext", "TrainingTiers", "CashTiers", "RobuxTierCards", "VIPPass" } do
	switch(name, true)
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
