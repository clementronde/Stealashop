-- Banc vol-simple (L-933 / L-931 / T-116, 16/12) : après pre0812.luau (softPatch518 vient de pre518.luau). Le jeu du banc
-- n'est pas DEV : les …Dev du fichier n'y jouent pas ; chaque scénario allume ici, dans sa copie des sources, l'interrupteur
-- PROD qu'il teste. « …coupe » : les valeurs du fichier (PROD : false), rien n'est retouché.
--   config      GuardNoTurnOnGlass, GuardSightRadiusV2, SingleGuideArrow, ChasePingRoundTrip allumés
--   vitre       GuardNoTurnOnGlass allumé, BB_GuardSuspicious posé (rangevol.luau)
--   vitresans   GuardNoTurnOnGlass allumé, BB_GuardSuspicious absent
local SVOLpre = A193_SCENARIO
VOL_ON = string.sub(SVOLpre, -5) ~= "coupe"
VOL_BB = SVOLpre == "vitre" or SVOLpre == "vitrecoupe"
if VOL_ON then
	local names = if SVOLpre == "config"
		then { "GuardNoTurnOnGlass", "GuardSightRadiusV2", "SingleGuideArrow", "ChasePingRoundTrip" }
		else { "GuardNoTurnOnGlass" }
	for _, name in names do
		softPatch518("shared/Config/Features.luau", "\t" .. name .. " = false,", "\t" .. name .. " = true,")
	end
end
