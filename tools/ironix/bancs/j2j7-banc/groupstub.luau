--!nocheck
-- Banc j2j7, scénarios group et groupoff (11/12) : faux GroupService, mis dans les services du faux Roblox par rewards.sh
-- (avant stubs.luau). GROUP_MEMBERS[UserId] = true (membre du groupe 777), "fail" (GetGroupsAsync en erreur), sinon pas
-- membre (membre d'un autre groupe). GROUP_CALLS compte les appels.
GROUP_MEMBERS = {}
GROUP_CALLS = 0
GroupServiceStub = {
	GetGroupsAsync = function(_, userId)
		GROUP_CALLS += 1
		local state = GROUP_MEMBERS[userId]
		if state == "fail" then
			error("HTTP 500 (faux GroupService)")
		end
		if state == true then
			return { { Id = 1, Rank = 255, Role = "Owner" }, { Id = 777, Rank = 1, Role = "Member" } }
		end
		return { { Id = 1, Rank = 1, Role = "Member" } }
	end,
}
