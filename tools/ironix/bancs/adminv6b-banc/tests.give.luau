-- Banc adminv6b, partie G (L-856, Clément 14/12 : GIVE TITLE pour toujours ; Features.AdminTitlesTab / …Dev) : vrai
-- PlayerTitleService et vrai AdminTitlesService, DataService, AdminService et classements bouchés. Attentes en littéraux.

local function stubs(profiles)
	return {
		AdminService = { Recent = function() return {} end, RealEnv = function() return "DEV" end, Note = function() end },
		LeaderboardService = { Rows = function() return {} end },
		WeeklyLeaderboardService = { Rows = function() return {} end },
		DataService = {
			GetStoreName = function() return "Profiles_DEV" end,
			GetDataSuffix = function() return "" end,
			OnProfileLoaded = function() end,
			Get = function(player) return profiles[player] end,
		},
	}
end

local function rejoin(srv, service, player)
	for _, handler in srv.Players.PlayerRemoving.handlers do
		handler(player)
	end
	service.Refresh(player)
end

-- 1. Allumé ------------------------------------------------------------------------------------------------------------------------
do
	local profiles = {}
	local FEATURES = { PlayerTitles = true, AdminTitlesTab = false, AdminTitlesTabDev = true }
	local srv = newServer({ studio = false, jobId = "job-G", features = FEATURES, isDev = true, modules = stubs(profiles) })
	local Titles = srv.load("PlayerTitleService")
	local Weekly = srv.load("AdminTitlesService")
	Titles.Init()
	local p = srv.newPlayer("Player", 5555)
	profiles[p] = { Title = "" }
	Titles.Refresh(p)
	check("G1 aucun titre au départ", #Titles.Owned(p) == 0)
	local ok, why = Titles.AdminGrant(p, "Tester")
	check("G2 GIVE TITLE allumé : donné et sauvegardé (« Saved »)", ok == true and why == "Saved", why)
	check("G3 champ TitlesGranted du profil", type(profiles[p].TitlesGranted) == "table" and #profiles[p].TitlesGranted == 1 and profiles[p].TitlesGranted[1] == "Tester")
	check("G4 montré tout de suite", p:GetAttribute("PlayerTitle") == "Tester" and p:GetAttribute("TitlesOwned") == "Tester", p:GetAttribute("TitlesOwned"))
	Titles.AdminGrant(p, "Tester")
	check("G5 redonné : pas de doublon", #profiles[p].TitlesGranted == 1)
	ok, why = Titles.AdminGrant(p, "Richest")
	check("G6 titre de la semaine par GIVE TITLE : refusé", ok == false and why == "Unknown" and #profiles[p].TitlesGranted == 1)
	rejoin(srv, Titles, p)
	check("G7 après une reconnexion : toujours possédé et montré", table.find(Titles.Owned(p), "Tester") ~= nil and p:GetAttribute("PlayerTitle") == "Tester")
	profiles[p].TitlesGranted = { "Tester", "Nope", 12, "Richest", "Owner", "OG" }
	Titles.Republish(p)
	local owned = Titles.Owned(p)
	check("G8 champ abîmé : seuls les Id connus, pas de la semaine ni Owner, comptent", #owned == 2 and owned[1] == "Tester" and owned[2] == "OG", table.concat(owned, ","))
	Titles.AdminGrant(p, "OG")
	local raw = profiles[p].TitlesGranted
	check("G8b un GIVE TITLE garde les entrées inconnues aujourd'hui telles quelles", #raw == 5 and raw[1] == "Tester" and raw[2] == "Nope" and raw[3] == "Richest" and raw[4] == "Owner" and raw[5] == "OG", table.concat(raw, ","))
	DATASTORE.keys["AdminWeeklyTitles_v1_DEV/5555"] = { Week = 2919, Ids = { "BestThief" } }
	Weekly.Load(p)
	check("G9 titre de la semaine lu : possédé", table.find(Titles.Owned(p), "BestThief") ~= nil)
	ok = Titles.AdminGrant(p, nil)
	check("G10 REMOVE TITLE : champ vidé, plus montré", ok == true and profiles[p].TitlesGranted == nil and p:GetAttribute("PlayerTitle") == nil)
	check("G11 REMOVE TITLE : le titre de la semaine reste", #Titles.Owned(p) == 1 and Titles.Owned(p)[1] == "BestThief")
	ok, why = Titles.AdminGrant(p, "Owner")
	check("G11b Owner : donné pour la session seulement, jamais sauvegardé", ok == true and why == nil and profiles[p].TitlesGranted == nil)
	Titles.AdminGrant(p, "OG")
	Titles.AdminClearGranted(p)
	check("G12 RESET Titles : champ vidé aussi", profiles[p].TitlesGranted == nil and table.find(Titles.Owned(p), "OG") == nil)
end

-- 2. Coupé : comme avant (session seulement) ---------------------------------------------------------------------------------------
do
	local profiles = {}
	local FEATURES = { PlayerTitles = true, AdminTitlesTab = false, AdminTitlesTabDev = false }
	local srv = newServer({ studio = false, jobId = "job-H", features = FEATURES, isDev = true, modules = stubs(profiles) })
	local Titles = srv.load("PlayerTitleService")
	Titles.Init()
	local p = srv.newPlayer("Player", 6666)
	profiles[p] = { Title = "", TitlesGranted = { "OG" } }
	Titles.Refresh(p)
	check("G13 coupé : TitlesGranted jamais lu", #Titles.Owned(p) == 0)
	local ok, why = Titles.AdminGrant(p, "Tester")
	check("G14 coupé : donné pour la session (sans « Saved »), champ inchangé", ok == true and why == nil and #profiles[p].TitlesGranted == 1 and profiles[p].TitlesGranted[1] == "OG")
	rejoin(srv, Titles, p)
	check("G15 coupé : perdu à la reconnexion (comme avant)", #Titles.Owned(p) == 0)
	ok, why = Titles.AdminGrant(p, "Richest")
	check("G16 coupé : titre de la semaine inconnu", ok == false and why == "Unknown")
	Titles.AdminGrant(p, nil)
	check("G17 coupé : REMOVE TITLE ne touche pas au champ", #profiles[p].TitlesGranted == 1)
end

results("G")
