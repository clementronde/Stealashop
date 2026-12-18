--!nocheck
-- nuitnettoie, scénario « noteleport » : nettoyage allumé, NightTeleportHome coupé (un porteur reste dans le couloir).
SCENARIO = "noteleport"
do
	local key = "shared/Config/Features.luau"
	local patched, count = string.gsub(SOURCES[key], "\tNightTeleportHome = true,", "\tNightTeleportHome = false,")
	assert(count == 1, "Features.NightTeleportHome introuvable")
	SOURCES[key] = patched
end
