-- Banc zonelight (L-941, 16/12) : après pre0812.luau (softPatch518 vient de pre518.luau). Le jeu du banc n'est pas DEV :
-- GuardSightRadiusV2 (portée 25, celle du DEV) est allumé ici dans toutes les passes, pour que seule la portée par zone
-- change entre elles ; GuardZoneLight (PROD) est allumé dans la copie des sources sauf « …coupe » (false,
-- le code d'avant). « prisedirect » : ChaseOnStoreExit coupé (poursuite dès la prise, sans attendre la sortie).
local SZLpre = A193_SCENARIO
ZL_ON = string.sub(SZLpre, -5) ~= "coupe"
ZONE_B = if string.sub(SZLpre, 1, 5) == "zone3" then 3 else 1 -- 2e magasin (vitrine de zone 3 trop solide pour le casseur du harnais : le 1er reste en zone 1)
softPatch518("shared/Config/Features.luau", "\tGuardSightRadiusV2 = false,", "\tGuardSightRadiusV2 = true,")
-- 1,5 s sans repérage après le film d'ouverture (Cantin 18/12, GuardGraceAfterFilm ; banc gracefilm) : coupé ici dans toutes les
-- passes, pour que seule la lampe décide si l'objet pris est vu.
softPatch518("shared/Config/Features.luau", "\tGuardGraceAfterFilm = %a+,", "\tGuardGraceAfterFilm = false,")
-- 22/12 : vaut true partout depuis PROD = DEV (Cantin 17/12, f0cd3ef2) : posé dans toutes les passes.
softPatch518("shared/Config/Features.luau", "\tGuardZoneLight = %a+,", "\tGuardZoneLight = " .. tostring(ZL_ON) .. ",")
-- ChaseOnStoreExit (PROD et DEV : true) : la copie de sortie-lot1-banc/coupe.sh le remet à false (relevé de la sortie V1) ;
-- « prise… » le rallume comme dans le jeu, « prisedirect » le coupe.
if string.sub(SZLpre, 1, 11) == "prisedirect" then
	softPatch518("shared/Config/Features.luau", "\tChaseOnStoreExit = true,", "\tChaseOnStoreExit = false,")
elseif string.sub(SZLpre, 1, 5) == "prise" then
	softPatch518("shared/Config/Features.luau", "\tChaseOnStoreExit = false,", "\tChaseOnStoreExit = true,")
end
