--!nocheck
-- couloir : Features.CorridorSpeedScale et Features.StoreSpeedCap allumés (sources réécrites avant le chargement), quel
-- que soit le jeu (DEV ou non) dans le faux Roblox.
SCENARIO_ON = true
do
	local key = "shared/Config/Features.luau"
	local patched, count = string.gsub(SOURCES[key], "StoreSpeedCap = false", "StoreSpeedCap = true")
	assert(count == 1, "Features.StoreSpeedCap introuvable")
	patched, count = string.gsub(patched, "CorridorSpeedScale = false", "CorridorSpeedScale = true")
	assert(count == 1, "Features.CorridorSpeedScale introuvable")
	SOURCES[key] = patched
end
