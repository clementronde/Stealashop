-- Banc vigileretour (Cantin 18/12) : après pre0812.luau (softPatch518 vient de pre518.luau). Le jeu du banc n'est pas DEV.
-- ChaseOnTake, ChaseOnStoreExit et SingleChaser comme dans le jeu (la copie de sortie-lot1-banc/coupe.sh les remet à false).
-- « …coupe » : GuardSafeReturnFade et GuardSafeReturnFadeDev à false (le code d'avant).
local SVRpre = A193_SCENARIO
VR_ON = string.sub(SVRpre, -5) ~= "coupe"
ZONE_B = 1
softPatch518("shared/Config/Features.luau", "\tChaseOnTake = false,", "\tChaseOnTake = true,")
softPatch518("shared/Config/Features.luau", "\tChaseOnStoreExit = false,", "\tChaseOnStoreExit = true,")
softPatch518("shared/Config/Features.luau", "\tSingleChaser = false,", "\tSingleChaser = true,")
if not VR_ON then
	softPatch518("shared/Config/Features.luau", "\tGuardSafeReturnFade = true,", "\tGuardSafeReturnFade = false,")
	softPatch518("shared/Config/Features.luau", "\tGuardSafeReturnFadeDev = true,", "\tGuardSafeReturnFadeDev = false,")
end
