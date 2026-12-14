--!nocheck
-- Banc clement1412, partie « sol » : faux DisplayService (HasInventoryRoom toujours vrai : la règle CarryNeverLost ne gêne
-- pas les ramassages du banc), comme carrynotlost.
SOURCES["stub/DisplayServiceRoom"] = [==[
local D = {}
function D.HasInventoryRoom(_player)
	return true
end
return D
]==]
