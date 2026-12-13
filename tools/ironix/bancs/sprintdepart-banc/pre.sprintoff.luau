--!nocheck
-- sprintdepart (sprintoff) : ChaseResumeCalm et …Dev = true (en PROD depuis le 11/12) ; ChaseSprintRestore et …Dev = false (la source
-- est réécrite avant le chargement, quel que soit Config/ProductIds.IsDev du faux Roblox). Reprise après capture : false.
SPRINT_ON = false
SPRINT_RESUME = false
SPRINT_NAME = "sprintoff"
do
	local key = "shared/Config/Features.luau"
	local src = SOURCES[key]
	local n1, n2, n3, n4
	src, n1 = string.gsub(src, "\n\tChaseResumeCalm = %a+,", "\n\tChaseResumeCalm = true,")
	src, n2 = string.gsub(src, "\n\tChaseResumeCalmDev = %a+,", "\n\tChaseResumeCalmDev = true,")
	src, n3 = string.gsub(src, "\n\tChaseSprintRestore = %a+,", "\n\tChaseSprintRestore = false,")
	src, n4 = string.gsub(src, "\n\tChaseSprintRestoreDev = %a+,", "\n\tChaseSprintRestoreDev = false,")
	assert(n1 == 1 and n2 == 1 and n3 == 1 and n4 == 1, "interrupteurs introuvables dans Config/Features")
	SOURCES[key] = src
end
