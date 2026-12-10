--!nocheck
-- couloiroff : Features.StoreSpeedCap allumé ; CorridorSpeedScale et CorridorSpeedScaleDev coupés (PROD) : comme avant.
SCENARIO_ON = false
do
	local key = "shared/Config/Features.luau"
	local patched, count = string.gsub(SOURCES[key], "StoreSpeedCap = false", "StoreSpeedCap = true")
	assert(count == 1, "Features.StoreSpeedCap introuvable")
	patched, count = string.gsub(patched, "CorridorSpeedScaleDev = true", "CorridorSpeedScaleDev = false")
	assert(count == 1, "Features.CorridorSpeedScaleDev introuvable")
	assert(string.find(patched, "CorridorSpeedScale = false", 1, true), "Features.CorridorSpeedScale n'est pas coupé dans le fichier")
	SOURCES[key] = patched
end
