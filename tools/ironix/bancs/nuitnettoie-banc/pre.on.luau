--!nocheck
-- nuitnettoie, scénario « on » : Config/Features tel quel (NightClearsCorridor = true, NightTeleportHome = true).
SCENARIO = "on"
do
	local source = SOURCES["shared/Config/Features.luau"]
	assert(string.find(source, "\tNightClearsCorridor = true,", 1, true), "Features.NightClearsCorridor = true introuvable")
	assert(string.find(source, "\tNightTeleportHome = true,", 1, true), "Features.NightTeleportHome = true introuvable")
end
