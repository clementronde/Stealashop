-- Banc vigile-vitre (Cantin 17/12 tard) : après prevol.luau (vol-simple-banc). Le jeu du banc n'est pas DEV : les …Dev du
-- fichier n'y jouent pas. « pause » et « intacte » allument GuardRoundPastGlass dans la copie des sources ; « pausecoupe » :
-- la valeur du fichier (PROD : false), rien n'est retouché.
local SVITREpre = A193_SCENARIO
if SVITREpre == "pause" or SVITREpre == "intacte" then
	softPatch518("shared/Config/Features.luau", "\tGuardRoundPastGlass = false,", "\tGuardRoundPastGlass = true,")
end
