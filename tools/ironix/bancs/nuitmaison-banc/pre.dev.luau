--!nocheck
-- nuitmaison, scénario « dev » : Config/Features avec les deux interrupteurs remis comme avant le 11/12 (NightGuards = true,
-- NightTeleportHome = false : le fichier est depuis NightGuards = false, NightTeleportHome = true) : comme avant, rallumable
-- sans republier.
SCENARIO = "dev"
do
	local key = "shared/Config/Features.luau"
	local patched, count = string.gsub(SOURCES[key], "\tNightGuards = false,", "\tNightGuards = true,")
	assert(count == 1, "Features.NightGuards introuvable")
	patched, count = string.gsub(patched, "\tNightTeleportHome = true,", "\tNightTeleportHome = false,")
	assert(count == 1, "Features.NightTeleportHome introuvable")
	SOURCES[key] = patched
end
