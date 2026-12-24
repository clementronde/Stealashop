--!nocheck
-- Banc argentmanque, client : passes « ferme » (jeu TEST, Config/ProductIds.PurchasesDisabled) et « bloque » (achats fermés sur ce
-- client, ProductIds.PurchasesBlocked) posées dans les sources ; Net faux qui note les envois et garde les écouteurs ; faux
-- ChaseController (AM_CHASED).
local function replace(key, from, to)
	local first, last = string.find(SOURCES[key], from, 1, true)
	assert(first, `argentmanque : remplacement introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, first - 1) .. to .. string.sub(SOURCES[key], last + 1)
end
local P = "shared/Config/ProductIds.luau"
if AM_PASS == "ferme" then
	replace(P, "local PURCHASES_OFF = IS_TEST or PURCHASES_CUT", "local PURCHASES_OFF = true")
elseif AM_PASS == "bloque" then
	replace(P, "function ProductIds.PurchasesBlocked(): (boolean, string?)\n", "function ProductIds.PurchasesBlocked(): (boolean, string?)\n\tdo return true, \"Pending\" end\n")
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
AM_CHASED = false
SOURCES["fake/ChaseController.luau"] = [==[
return { IsChased = function() return AM_CHASED == true end, IsClose = function() return false end }
]==]
