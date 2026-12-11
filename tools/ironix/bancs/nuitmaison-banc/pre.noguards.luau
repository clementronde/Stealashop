--!nocheck
-- nuitmaison, scénario « noguards » : Features.NightGuards coupé, NightTeleportHome coupé (fichier).
SCENARIO = "noguards"
do
	local key = "shared/Config/Features.luau"
	local patched, count = string.gsub(SOURCES[key], "\tNightGuards = true,", "\tNightGuards = false,")
	assert(count == 1, "Features.NightGuards introuvable")
	SOURCES[key] = patched
end
