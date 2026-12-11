--!nocheck
-- nuitmaison, scénario « on » (profil V1 candidate) : Features.NightGuards coupé, Features.NightTeleportHome allumé.
SCENARIO = "on"
do
	local key = "shared/Config/Features.luau"
	local patched, count = string.gsub(SOURCES[key], "\tNightGuards = true,", "\tNightGuards = false,")
	assert(count == 1, "Features.NightGuards introuvable")
	patched, count = string.gsub(patched, "\tNightTeleportHome = false,", "\tNightTeleportHome = true,")
	assert(count == 1, "Features.NightTeleportHome introuvable")
	SOURCES[key] = patched
end
