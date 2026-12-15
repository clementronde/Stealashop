-- Banc adminv6b, partie A (L-856) : vrai AdminPanelService, onglets Poll et Titles (vrais AdminPollService et AdminTitlesService ;
-- AdminService, classements, DataService bouchés). Attentes en littéraux.

local FEATURES = { AdminPanelV5 = false, AdminPanelV5Dev = true, AdminPollsTab = false, AdminPollsTabDev = true, AdminTitlesTab = false, AdminTitlesTabDev = true }
local srv = newServer({ studio = false, jobId = "job-panel", features = FEATURES, isDev = true, modules = {
	AdminService = { Recent = function() return {} end, RealEnv = function() return "DEV" end, Note = function() end },
	LeaderboardService = { Rows = function() return { { UserId = 1001, Value = 5, Rank = 1 } } end },
	WeeklyLeaderboardService = { Rows = function() return {} end },
	PlayerTitleService = { Republish = function() end },
	DataService = { GetStoreName = function() return "Profiles_DEV" end, GetDataSuffix = function() return "" end, OnProfileLoaded = function() end, Get = function() return {} end },
} })
local Panel = srv.load("AdminPanelService")
Panel.Init()
local Polls = srv.load("AdminPollService")
Polls.Init()
local owner = srv.newPlayer("Ironix", 296770611)
local guest = srv.newPlayer("Guest", 42)
local net = srv.net.Server
local function lastPayload()
	local f = net.AdminPanelData.fired[#net.AdminPanelData.fired]
	return if f then PAYLOAD_BY[f[3]] else nil
end

do
	check("A1 attribut de l'admin : Poll et Titles", Panel.TabsFor(owner) == "Poll,Titles", Panel.TabsFor(owner))
	check("A2 non-admin : aucun onglet", Panel.TabsFor(guest) == nil)
	local ok, msg = Panel.Request(guest, "Titles", "Fastest")
	check("A3 non-admin : AWARD refusé, rien de lu ni d'écrit", ok == false and msg == "Not an admin." and DATASTORE.calls == 0 and MEMORY_CALLS == 0)
	ok, msg = Panel.Request(guest, "Poll", "end")
	check("A4 non-admin : END NOW refusé", ok == false and msg == "Not an admin.")
	ok = Panel.Request(owner, "Poll")
	check("A5 Poll sans sondage : Id vide", ok == true and lastPayload().Id == "")
	advance(2)
	Polls.Launch(owner, 30, "Q?", { "a", "b", "", "" })
	ok = Panel.Request(owner, "Poll", "end")
	check("A6 Poll « end » : sondage fini, état renvoyé", ok == true and lastPayload().Ended == true and Polls.State().Ended == true)
	advance(2)
	ok = Panel.Request(owner, "Titles", "Fastest")
	local p = lastPayload()
	check("A7 Titles « Fastest » : donné, liste à jour", ok == true and #p.Entries == 3 and p.Entries[1].AwardedTo == 1001 and p.Week == 2919)
	advance(2)
	ok, msg = Panel.Request(owner, "Titles", "Fastest", "999")
	local r = net.AdminResult.fired[#net.AdminResult.fired]
	check("A7c b (UserId vu) différent du n° 1 (1001) : refusé", ok == false and r[2] == "PanelTitles" and r[3] == false and r[4] == "The leader changed: check the list again.", r[4])
	FEATURES.AdminPollsTabDev = false
	FEATURES.AdminTitlesTabDev = false
	advance(2)
	ok, msg = Panel.Request(owner, "Titles", "Richest")
	check("A8 coupé : Titles refusé", ok == false and msg == "This admin tab is off.")
	advance(2)
	ok, msg = Panel.Request(owner, "Poll")
	check("A9 coupé : Poll refusé", ok == false and msg == "This admin tab is off.")
	check("A10 coupé : plus dans l'attribut", Panel.TabsFor(owner) == nil)
end

results("A")
