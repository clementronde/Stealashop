--!nocheck
-- preuves1-divers, partie boutique : faux Net du client (comme boutique1412/pre.boutique.luau, sans y forcer aucun
-- interrupteur : la copie de la passe garde ses valeurs, vue PROD).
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
