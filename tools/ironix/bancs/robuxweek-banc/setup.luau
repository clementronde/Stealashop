--!nocheck
-- Banc robuxweek : montage, après setup266, du VRAI WeeklyLeaderboardService (Loader.start le lance avec les autres services).
-- Faux : DataStoreService (OrderedDataStore en mémoire, injecté par run.sh via DS_FAKE), LeaderboardService (panneaux : AddBoard
-- noté dans BOARDS) et LeaderboardStatueService (Show noté dans STATUES). Comme le banc giftvan.
STORE = {} -- [nom] = { data = { [clé] = valeur }, reads = n, writes = n }
BOARDS = {}
STATUES = {}
DS_FAKE = {
	GetOrderedDataStore = function(_, name)
		STORE[name] = STORE[name] or { data = {}, reads = 0, writes = 0 }
		local s = STORE[name]
		return {
			SetAsync = function(_, key, value)
				s.writes += 1
				s.data[key] = value
			end,
			GetSortedAsync = function(_, _ascending, size)
				s.reads += 1
				local list = {}
				for k, v in s.data do
					table.insert(list, { key = k, value = v })
				end
				table.sort(list, function(a, b) return a.value > b.value end)
				while #list > size do
					table.remove(list)
				end
				return { GetCurrentPage = function() return list end }
			end,
		}
	end,
	GetRequestBudgetForRequestType = function() return 100 end,
}
SOURCES["stub/LeaderboardService"] = [==[
local S = {}
function S.AddBoard(stat, board) BOARDS[stat] = board end
function S.RecordIncome() return 0 end
return S
]==]
SOURCES["stub/LeaderboardStatueService"] = [==[
local S = {}
function S.Show(stat, userId) STATUES[stat] = userId end
return S
]==]
moduleScript(SERVICES, "LeaderboardService", "stub/LeaderboardService")
moduleScript(SERVICES, "LeaderboardStatueService", "stub/LeaderboardStatueService")
moduleScript(SERVICES, "WeeklyLeaderboardService", "server/Services/WeeklyLeaderboardService.luau")
