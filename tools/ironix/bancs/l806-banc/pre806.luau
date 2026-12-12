-- Banc l806 (Clément 12/12, L-806) : après pre0812.luau (softPatch518 vient de pre518.luau). Le jeu du banc n'est pas DEV :
-- GuardBlindDuringUnbox (PROD) est allumé ici, sauf « calcul » et les scénarios « …coupe » (le code d'avant). Les signes V2,
-- la course qui ne reste pas collée et l'arrêt à la porte (allumés en DEV) le sont dans tous les scénarios.
local S806pre = A193_SCENARIO
L806_ON = S806pre ~= "calcul" and string.sub(S806pre, -5) ~= "coupe"
for _, name in { "GuardSignsV2", "GuardRunUnstick", "GuardStoreExitStop" } do
	softPatch518("shared/Config/Features.luau", "\t" .. name .. " = false,", "\t" .. name .. " = true,")
end
if L806_ON then
	softPatch518("shared/Config/Features.luau", "\tGuardBlindDuringUnbox = false,", "\tGuardBlindDuringUnbox = true,")
end
