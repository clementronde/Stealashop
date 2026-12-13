--!nocheck
-- tutonight, passe « off » : TutorialNightRescue et …Dev = false (coupé : comme avant) ; CarryNeverLost et …Dev = false.
SCENARIO = "off"
do
	local key = "shared/Config/Features.luau"
	local patched = string.gsub(SOURCES[key], "\n\tTutorialNightRescue = true,", "\n\tTutorialNightRescue = false,")
	patched = string.gsub(patched, "\n\tTutorialNightRescueDev = true,", "\n\tTutorialNightRescueDev = false,")
	patched = string.gsub(patched, "\n\tCarryNeverLost = true,", "\n\tCarryNeverLost = false,")
	patched = string.gsub(patched, "\n\tCarryNeverLostDev = true,", "\n\tCarryNeverLostDev = false,")
	SOURCES[key] = patched
	TN_SWITCH_FOUND = true
end
