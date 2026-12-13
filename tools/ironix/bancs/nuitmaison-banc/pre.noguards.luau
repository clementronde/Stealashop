--!nocheck
-- nuitmaison, scénario « noguards » : Features.NightGuards coupé (état du fichier), NightTeleportHome coupé (retouché ici :
-- le fichier le garde allumé depuis le 13/12).
SCENARIO = "noguards"
do
	local key = "shared/Config/Features.luau"
	local source = SOURCES[key]
	assert(string.find(source, "\tNightGuards = false,", 1, true), "Features.NightGuards = false introuvable")
	local patched, count = string.gsub(source, "\tNightTeleportHome = true,", "\tNightTeleportHome = false,")
	assert(count == 1, "Features.NightTeleportHome introuvable")
	SOURCES[key] = patched
end
