-- Banc gracefilm (Cantin 18/12) : après pre0812.luau (softPatch518 vient de pre518.luau). Le jeu du banc n'est pas DEV.
-- Le vigile du 1er magasin (zone 1) doit voir : GuardZoneLight coupé (zone 1 sans lampe sinon), portée commune 25
-- (GuardSightRadiusV2). ChaseOnTake et ChaseOnStoreExit comme dans le jeu (la copie de sortie-lot1-banc/coupe.sh le remet à false).
-- « …coupe » : GuardGraceAfterFilm et GuardGraceAfterFilmDev à false (le code d'avant).
local SGFpre = A193_SCENARIO
GF_ON = string.sub(SGFpre, -5) ~= "coupe"
ZONE_B = 1
softPatch518("shared/Config/Features.luau", "\tGuardSightRadiusV2 = false,", "\tGuardSightRadiusV2 = true,")
softPatch518("shared/Config/Features.luau", "\tGuardZoneLight = true,", "\tGuardZoneLight = false,")
softPatch518("shared/Config/Features.luau", "\tChaseOnTake = false,", "\tChaseOnTake = true,")
softPatch518("shared/Config/Features.luau", "\tChaseOnStoreExit = false,", "\tChaseOnStoreExit = true,")
if not GF_ON then
	softPatch518("shared/Config/Features.luau", "\tGuardGraceAfterFilm = true,", "\tGuardGraceAfterFilm = false,")
	softPatch518("shared/Config/Features.luau", "\tGuardGraceAfterFilmDev = true,", "\tGuardGraceAfterFilmDev = false,")
end
