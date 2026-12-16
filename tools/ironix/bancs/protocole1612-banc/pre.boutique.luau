--!nocheck
-- protocole1612, partie boutique : sources du dépôt lues telles quelles, seuls les interrupteurs de la boutique (RobuxShop,
-- VIPPass, RobuxCrate) sont allumés et, passe « dev », le jeu est le DEV (ProductIds : IS_DEV vrai, Ids de la table Dev).
-- Net remplacé par un faux qui note les envois (comme boutique1612). Aucun contrôleur n'est modifié.
local function replace(key, from, to)
	local first, last = string.find(SOURCES[key], from, 1, true)
	assert(first, `protocole1612 : remplacement introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, first - 1) .. to .. string.sub(SOURCES[key], last + 1)
end
local F = "shared/Config/Features.luau"
for _, name in { "RobuxShop", "VIPPass", "RobuxCrate" } do
	local cur = string.match(SOURCES[F], `\n\t{name} = (%a+),`)
	assert(cur == "true" or cur == "false", `protocole1612 : interrupteur {name} introuvable dans Features`)
	replace(F, `\n\t{name} = {cur},`, `\n\t{name} = true,`)
end
if P1612_PASS == "dev" then
	replace("shared/Config/ProductIds.luau", "local IS_DEV = isDev(ENVIRONMENT, GAME_ID)", "local IS_DEV = true")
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
