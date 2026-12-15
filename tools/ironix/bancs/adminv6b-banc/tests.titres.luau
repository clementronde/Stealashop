-- Banc adminv6b, partie T (L-856 titres de la semaine, Features.AdminTitlesTab / …Dev) : vrai AdminTitlesService sur deux faux
-- serveurs (DataStore et MemoryStore partagés), classements, PlayerTitleService, DataService et AdminService bouchés. Semaine du
-- 14/12/2025 8 h UTC = 2919 ; lundi suivant 00:00 UTC = 1765756800. Attentes en littéraux.

local notes = {}
local BOARDS = {
	Speed = { { UserId = 1001, Value = 12400, Rank = 1 } },
	WeeklyIncome = { { UserId = 1002, Value = 2500, Rank = 1 }, { UserId = 1001, Value = 10, Rank = 2 } },
	WeeklySteals = {},
}
local republished = {}
local loaded = {}
local function stubs()
	return {
		AdminService = {
			Recent = function() return {} end,
			RealEnv = function() return "DEV" end,
			Note = function(admin, cmd, args, ok, msg)
				table.insert(notes, { uid = admin.UserId, cmd = cmd, args = args, ok = ok, msg = msg })
			end,
		},
		LeaderboardService = { Rows = function(stat) return BOARDS[stat] or {} end },
		WeeklyLeaderboardService = { Rows = function(stat) return BOARDS[stat] or {} end },
		PlayerTitleService = { Republish = function(player) table.insert(republished, player.UserId) end },
		DataService = {
			GetStoreName = function() return "Profiles_DEV" end,
			GetDataSuffix = function() return "" end,
			OnProfileLoaded = function(fn) table.insert(loaded, fn) end,
			Get = function() return {} end,
		},
	}
end
local FEATURES = { AdminTitlesTab = false, AdminTitlesTabDev = true }
local A = newServer({ studio = false, jobId = "job-A", features = FEATURES, isDev = true, modules = stubs() })
local B = newServer({ studio = false, jobId = "job-B", features = FEATURES, isDev = true, modules = stubs() })
local TA = A.load("AdminTitlesService")
local TB = B.load("AdminTitlesService")
TA.Init()
TB.Init()
TA.Connect()
TB.Connect()
local ownerA = A.newPlayer("Ironix", 296770611)
local clementB = B.newPlayer("Clement", 5011925897)
local guestA = A.newPlayer("Guest", 42)
local richA = A.newPlayer("Rich", 1002) -- n° 1 de WeeklyIncome, sur le serveur A
local fastB = B.newPlayer("Fast", 1001) -- n° 1 de Speed, sur le serveur B
local KEY_1002 = "AdminWeeklyTitles_v1_DEV/1002"
local KEY_1001 = "AdminWeeklyTitles_v1_DEV/1001"

-- 1. Refus ------------------------------------------------------------------------------------------------------------------------
do
	check("T1 semaine 2919", TA.Week() == 2919, TA.Week())
	local ok, msg = TA.Award(guestA, "Richest")
	check("T2 non-admin : refusé, rien de lu ni d'écrit", ok == false and msg == "Not an admin." and DATASTORE.calls == 0 and MEMORY_CALLS == 0 and #notes == 0, msg)
	ok, msg = TA.Award(ownerA, "Owner")
	check("T3 titre qui n'est pas de la semaine : refusé", ok == false and msg == "Unknown weekly title." and MEMORY_CALLS == 0, msg)
	ok, msg = TA.Award(ownerA, "BestThief")
	check("T4 classement vide : refusé", ok == false and msg == "Nobody holds this board yet." and MEMORY_CALLS == 0, msg)
	BUDGET = 4
	ok, msg = TA.Award(ownerA, "Richest")
	check("T5 budget DataStore sous 5 : refusé, rien d'écrit", ok == false and msg == "Saves are busy: try again in a minute." and DATASTORE.writes == 0 and MEMORY_CALLS == 0, msg)
	BUDGET = 100
	FEATURES.AdminTitlesTabDev = false
	ok, msg = TA.Award(ownerA, "Richest")
	check("T6 interrupteur coupé : refusé, rien d'écrit", ok == false and msg == "This admin tab is off." and DATASTORE.writes == 0 and MEMORY_CALLS == 0, msg)
	FEATURES.AdminTitlesTabDev = true
end

-- 2. AWARD une fois par semaine, même sur deux serveurs ----------------------------------------------------------------------------
do
	local ok, msg = TA.Award(ownerA, "Richest")
	check("T7 AWARD : donné au n° 1 (1002)", ok == true and msg == "1002: weekly title RICHEST until Monday.", msg)
	local saved = DATASTORE.keys[KEY_1002]
	check("T8 DataStore à l'UserId du gagnant, semaine 2919", saved ~= nil and saved.Week == 2919 and #saved.Ids == 1 and saved.Ids[1] == "Richest")
	check("T9 clé MemoryStore de la semaine, expire lundi + 1 h", MEMORY.AdminWeeklyTitles_v1 ~= nil and MEMORY.AdminWeeklyTitles_v1["W2919_Richest"].value == 1002 and MEMORY.AdminWeeklyTitles_v1["W2919_Richest"].ends == 1765756800 + 3600)
	check("T10 gagnant présent : titre possédé tout de suite, titres remis", #TA.Owned(richA) == 1 and TA.Owned(richA)[1] == "Richest" and table.find(republished, 1002) ~= nil)
	check("T11 journal AwardTitle réussi", notes[#notes].cmd == "AwardTitle" and notes[#notes].ok == true and notes[#notes].args == "Richest → 1002")
	local writes = DATASTORE.writes
	BOARDS.WeeklyIncome = { { UserId = 1001, Value = 3000, Rank = 1 } } -- le n° 1 change entre-temps
	ok, msg = TB.Award(clementB, "Richest")
	check("T12 RICHEST déjà donné à 1002, AWARD à 1001 sur l'autre serveur : refusé, rien d'écrit", ok == false and msg == "Already awarded this week." and DATASTORE.writes == writes and DATASTORE.keys[KEY_1001] == nil, msg)
	BOARDS.WeeklyIncome = { { UserId = 1002, Value = 2500, Rank = 1 }, { UserId = 1001, Value = 10, Rank = 2 } }
	ok, msg = TA.Award(ownerA, "Richest")
	check("T13 second AWARD au même gagnant : écriture refaite, sans doublon", ok == true and #DATASTORE.keys[KEY_1002].Ids == 1 and DATASTORE.keys[KEY_1002].Week == 2919, msg)
	ok, msg = TA.Award(ownerA, "Richest", 1001)
	check("T13b le n° 1 vu par l'admin n'est plus le n° 1 : refusé", ok == false and msg == "The leader changed: check the list again.", msg)
	DATASTORE.fail = true
	ok, msg = TA.Award(ownerA, "Richest")
	check("T13c second AWARD au même gagnant, DataStore en panne : « Already », clé MemoryStore gardée", ok == false and msg == "Already awarded this week." and MEMORY.AdminWeeklyTitles_v1["W2919_Richest"] ~= nil and MEMORY.AdminWeeklyTitles_v1["W2919_Richest"].value == 1002, msg)
	DATASTORE.fail = false
	BOARDS.WeeklyIncome = { { UserId = 1001, Value = 3000, Rank = 1 } }
	ok, msg = TA.Award(ownerA, "Richest")
	check("T13d puis AWARD à un autre joueur : refusé, rien d'écrit pour 1001", ok == false and msg == "Already awarded this week." and DATASTORE.keys[KEY_1001] == nil, msg)
	BOARDS.WeeklyIncome = { { UserId = 1002, Value = 2500, Rank = 1 }, { UserId = 1001, Value = 10, Rank = 2 } }
	local rows = TA.Rows()
	check("T14 liste : 3 titres, n° 1, valeur, à qui c'est donné", #rows == 3 and rows[2].Id == "Richest" and rows[2].UserId == 1002 and rows[2].AwardedTo == 1002 and rows[1].UserId == 1001 and rows[1].AwardedTo == 0 and rows[3].UserId == 0)
	check("T15 valeurs écrites", rows[1].Value == "12.4K speed" and rows[3].Value == "", rows[1].Value)
end

-- 3. Gagnant sur un autre serveur, panne d'écriture -------------------------------------------------------------------------------
do
	DATASTORE.fail = true
	local ok, msg = TA.Award(ownerA, "Fastest")
	check("T16 DataStore en panne : refusé", ok == false and msg == "Award not saved: try again.", msg)
	check("T17 panne : clé MemoryStore retirée (on peut redonner)", MEMORY.AdminWeeklyTitles_v1["W2919_Fastest"] == nil)
	DATASTORE.fail = false
	-- Clé MemoryStore restée prise par le même gagnant (retrait raté, serveur arrêté) : le titre n'est pas bloqué jusqu'au lundi.
	MEMORY.AdminWeeklyTitles_v1["W2919_Fastest"] = { value = 1001, ends = TIME + 1000 }
	ok = TA.Award(ownerA, "Fastest")
	check("T18 clé MemoryStore déjà au même gagnant : écriture refaite, donné à 1001 (sur le serveur B)", ok == true and DATASTORE.keys[KEY_1001].Ids[1] == "Fastest")
	check("T19 le serveur B a relu la clé (message) : titre possédé là-bas", #TB.Owned(fastB) == 1 and TB.Owned(fastB)[1] == "Fastest")
	check("T20 rien sur le serveur A pour 1001", #TA.Owned(fastB) == 0)
end

-- 4. Arrivée, semaine suivante -----------------------------------------------------------------------------------------------------
do
	local late = B.newPlayer("Rich", 1002)
	for _, fn in loaded do
		fn(late)
	end
	check("T21 arrivée sur B : clé lue, RICHEST possédé", #TB.Owned(late) == 1 and TB.Owned(late)[1] == "Richest")
	TIME = 1765756800 + 10 -- lundi 00:00:10 UTC
	check("T22 lundi : plus aucun titre de la semaine", #TA.Owned(richA) == 0 and #TB.Owned(fastB) == 0)
	BOARDS.WeeklyIncome = { { UserId = 1001, Value = 99, Rank = 1 } }
	local ok = TA.Award(ownerA, "Richest")
	check("T23 nouvelle semaine : RICHEST redonné (2920) à 1001, FASTEST de 2919 oublié", ok == true and DATASTORE.keys[KEY_1001].Week == 2920 and #DATASTORE.keys[KEY_1001].Ids == 1 and DATASTORE.keys[KEY_1001].Ids[1] == "Richest")
end

-- 5. Coupé : rien n'est lu --------------------------------------------------------------------------------------------------------
do
	FEATURES.AdminTitlesTabDev = false
	local calls = DATASTORE.calls
	local someone = A.newPlayer("Other", 1003)
	TA.Load(someone)
	check("T24 coupé : clé jamais lue à l'arrivée", DATASTORE.calls == calls)
	check("T25 coupé : aucun titre de la semaine", #TB.Owned(fastB) == 0)
	FEATURES.AdminTitlesTabDev = true
end

results("T")
