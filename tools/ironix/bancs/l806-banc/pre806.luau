-- Banc l806 (Clément 12/12, L-806) : après pre0812.luau (softPatch518 vient de pre518.luau). Le jeu du banc n'est pas DEV.
-- xtrue (13/12, 4af4d394 : GuardBlindDuringUnbox = true en PROD ; copie d avant : pre806.luau.avant-xtrue) :
--   « calcul »          les valeurs du fichier, sans retouche : PROD allumé (U1 le vérifie) ;
--   scénarios « …coupe » GuardBlindDuringUnbox (PROD) remis à false dans la copie des sources du banc (le code d'avant) ;
--   les autres          PROD allumé (valeur du fichier ; un arbre d'avant à false est allumé ici, comme avant).
-- Les signes V2, la course qui ne reste pas collée et l'arrêt à la porte (allumés en DEV) le sont dans tous les scénarios.
local S806pre = A193_SCENARIO
L806_ON = string.sub(S806pre, -5) ~= "coupe"
for _, name in { "GuardSignsV2", "GuardRunUnstick", "GuardStoreExitStop" } do
	softPatch518("shared/Config/Features.luau", "\t" .. name .. " = false,", "\t" .. name .. " = true,")
end
-- 23/12 : le magasin du banc est en zone 1, sans lampe depuis L-941 (Cantin 16/12, GuardZoneLight ; bancs zonelight et cachettejour) :
-- coupé ici, il faut un vigile qui voit pour vérifier qu'il devient aveugle.
softPatch518("shared/Config/Features.luau", "\tGuardZoneLight = true,", "\tGuardZoneLight = false,")
if S806pre ~= "calcul" then
	if L806_ON then
		softPatch518("shared/Config/Features.luau", "\tGuardBlindDuringUnbox = false,", "\tGuardBlindDuringUnbox = true,")
	else
		softPatch518("shared/Config/Features.luau", "\tGuardBlindDuringUnbox = true,", "\tGuardBlindDuringUnbox = false,")
	end
end
