--!nocheck
-- Banc fullguard (audit 13/12 n° 10) : interrupteurs du scénario, posés dans les sources avant le chargement, et faux
-- DisplayService (seul HasInventoryRoom, piloté par FULL_INVENTORY[player] = true : inventaire plein).
local function patch(key, from, to, name)
	local src = SOURCES[key]
	local a, n1 = string.gsub(src, from, to)
	if n1 ~= 1 then
		print("  absent de " .. key .. " : " .. name)
		return
	end
	SOURCES[key] = a
end
local function set(name, value)
	local key = "shared/Config/Features.luau"
	local current = if string.find(SOURCES[key], "\t" .. name .. " = true,", 1, true) then "true" else "false"
	patch(key, "\t" .. name .. " = " .. current .. ",", "\t" .. name .. " = " .. tostring(value) .. ",", name)
end
if FULL_MODE == "on" then
	set("UnboxFullInventoryGuard", true)
elseif FULL_MODE == "dev" then
	patch("shared/Config/ProductIds.luau", "\tIsDev = IS_DEV,\n", "\tIsDev = true,\n", "IsDev = IS_DEV")
end
FULL_INVENTORY = {}
SOURCES["stub/DisplayServiceFull"] = [==[
local D = {}
function D.HasInventoryRoom(player)
	return FULL_INVENTORY[player] ~= true
end
return D
]==]
