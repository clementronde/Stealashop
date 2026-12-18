--!nocheck
-- nuitnettoie, scénario « off » : NightClearsCorridor et NightClearsCorridorDev coupés : la nuit ne retire rien (comme avant).
SCENARIO = "off"
do
	local key = "shared/Config/Features.luau"
	local patched, count = string.gsub(SOURCES[key], "\tNightClearsCorridor = true,", "\tNightClearsCorridor = false,")
	assert(count == 1, "Features.NightClearsCorridor introuvable")
	patched, count = string.gsub(patched, "\tNightClearsCorridorDev = true,", "\tNightClearsCorridorDev = false,")
	assert(count == 1, "Features.NightClearsCorridorDev introuvable")
	SOURCES[key] = patched
end
