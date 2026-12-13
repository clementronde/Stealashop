--!nocheck
-- nuitmaison, scénario « on » (profil V1 candidate) : Config/Features tel quel depuis le 13/12 (Features.NightGuards = false,
-- Features.NightTeleportHome = true, l'état du fichier pour le DEV comme pour la PROD) : on vérifie que le fichier dit bien cela.
SCENARIO = "on"
do
	local source = SOURCES["shared/Config/Features.luau"]
	assert(string.find(source, "\tNightGuards = false,", 1, true), "Features.NightGuards = false introuvable")
	assert(string.find(source, "\tNightTeleportHome = true,", 1, true), "Features.NightTeleportHome = true introuvable")
end
