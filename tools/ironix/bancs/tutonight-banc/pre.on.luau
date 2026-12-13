--!nocheck
-- tutonight, passe « on » : Features.TutorialNightRescue = true (le banc tourne hors du jeu DEV : …Dev ne compte pas) ;
-- CarryNeverLost et …Dev = false (la place garantie du rapatriement se voit seule). Un arbre sans l'interrupteur rougit.
SCENARIO = "on"
do
	local key = "shared/Config/Features.luau"
	local patched, count = string.gsub(SOURCES[key], "\n\tTutorialNightRescue = false,", "\n\tTutorialNightRescue = true,")
	TN_SWITCH_FOUND = count == 1
	patched = string.gsub(patched, "\n\tCarryNeverLost = true,", "\n\tCarryNeverLost = false,")
	patched = string.gsub(patched, "\n\tCarryNeverLostDev = true,", "\n\tCarryNeverLostDev = false,")
	SOURCES[key] = patched
end
