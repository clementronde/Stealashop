--!nocheck
-- ease : Features.CorridorSpeedScale, StoreSpeedCap et StoreSpeedEase allumés (sources réécrites avant le chargement).
SCENARIO_ON = true
do
	local key = "shared/Config/Features.luau"
	for _, name in { "StoreSpeedCap", "StoreSpeedEase", "CorridorSpeedScale" } do
		local patched, count = string.gsub(SOURCES[key], name .. " = false", name .. " = true")
		assert(count == 1, "Features." .. name .. " introuvable")
		SOURCES[key] = patched
	end
end
