--!nocheck
-- Banc l884 : faux GroupService (GetGroupsAsync du banc j2j7, plus PromptJoinAsync) et faux AvatarEditorService, mis
-- dans les services du faux Roblox par run.sh (avant stubs.luau). GROUP_MEMBERS[UserId] = true : membre du groupe 777.
GROUP_MEMBERS = {}
GROUP_CALLS = 0
JOIN_CALLS = {} -- { groupId } de chaque PromptJoinAsync
JOIN_RESULT = "Enum.GroupMembershipStatus.Joined"
FAVORITE_CALLS = {} -- { id, itemType, should } de chaque PromptSetFavorite
FAVORITE_ERROR = nil -- texte : PromptSetFavorite lève cette erreur
FAVORITE_LISTENERS = {}
GroupServiceStub = {
	GetGroupsAsync = function(_, userId)
		GROUP_CALLS += 1
		if GROUP_MEMBERS[userId] == true then
			return { { Id = 1, Rank = 255, Role = "Owner" }, { Id = 777, Rank = 1, Role = "Member" } }
		end
		return { { Id = 1, Rank = 1, Role = "Member" } }
	end,
	PromptJoinAsync = function(_, groupId)
		table.insert(JOIN_CALLS, groupId)
		return JOIN_RESULT
	end,
}
AvatarEditorStub = {
	PromptSetFavoriteCompleted = {
		Connect = function(_, f)
			table.insert(FAVORITE_LISTENERS, f)
			return { Disconnect = function() end }
		end,
	},
	PromptSetFavorite = function(_, id, itemType, should)
		table.insert(FAVORITE_CALLS, { id = id, itemType = itemType, should = should })
		if FAVORITE_ERROR then
			error(FAVORITE_ERROR)
		end
	end,
}
-- Réponse de la fenêtre de favori de Roblox (comme PromptSetFavoriteCompleted).
function answerFavorite(result)
	for _, f in FAVORITE_LISTENERS do
		f(result)
	end
end
