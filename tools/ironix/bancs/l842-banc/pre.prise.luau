--!nocheck
-- Banc l842, partie « prise » (copie de carrynotlost) : faux DisplayService (seul HasInventoryRoom, piloté par FULL_INVENTORY[player] = true :
-- inventaire plein), comme le banc fullguard.
FULL_INVENTORY = {}
SOURCES["stub/DisplayServiceFull"] = [==[
local D = {}
function D.HasInventoryRoom(player)
	return FULL_INVENTORY[player] ~= true
end
return D
]==]
