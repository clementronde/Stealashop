-- Passe F : écran F2R de Clément (UI_Admin_F2R, SPEC du script validé) à côté de l'ancien UI_Admin, interrupteur AdminF2RDev allumé
-- (jeu DEV). Chaque commande de la maquette : clic → bon remote, cibles et listes remplies ; rien de construit dans l'écran.
adminAttributes()
addPlayer(BOB)
local old = OLD_SCREEN()
old.Parent = PLAYER_GUI
local gui = F2R_SCREEN()
gui.Parent = PLAYER_GUI
local before = {}
for _, d in gui:GetDescendants() do
	before[d] = true
end
local tabsBefore = #find(gui, "Tabs"):GetChildren()
local hudButton = hud()
startController()
click(hudButton)

check("F : écran F2R ouvert", gui.Enabled == true, gui.Enabled)
check("F : ancien UI_Admin fermé", old.Enabled == false, old.Enabled)

-- Onglets -------------------------------------------------------------------------------------------------------------------
local tabs = find(gui, "Tabs")
local pages = {
	GiveTab = "GiveSection",
	TitlesTab = "TitlesSection",
	TeleportTab = "TeleportSection",
	PollsTab = "PollsSection",
	MailTab = "MailSection",
	LogTab = "LogSection",
	StatsTab = "StatsSection",
	AbuseTab = "AdminAbuseSection",
}
for tab, page in pages do
	check(`F : {tab} → {page}`, tabs[tab]:GetAttribute("Page") == page, tabs[tab]:GetAttribute("Page"))
end
check("F : PlayersTab sans page (pas de TargetSection dans l'écran)", tabs.PlayersTab:GetAttribute("Page") == nil)
check("F : AnnounceTab sans page (pas d'AnnounceSection dans l'écran)", tabs.AnnounceTab:GetAttribute("Page") == nil)
check("F : aucun onglet ajouté", #tabs:GetChildren() == tabsBefore, #tabs:GetChildren())
local body = find(gui, "Body")
local function shown()
	local list = {}
	for _, section in body:GetChildren() do
		if section:IsA("GuiObject") and section.Visible then
			table.insert(list, section.Name)
		end
	end
	table.sort(list)
	return table.concat(list, ",")
end
check("F : page par défaut GIVE (premier onglet de haut en bas qui a sa section)", shown() == "GiveSection", shown())
click(tabs.TitlesTab)
check("F : TITLES (bouton)", shown() == "TitlesSection", shown())
check("F : TITLES demande les titres de la semaine", PANEL[#PANEL] and PANEL[#PANEL].tab == "Titles")
tap(tabs.LogTab)
check("F : LOG (onglet Frame, InputBegan)", shown() == "LogSection", shown())
check("F : LOG demandé au serveur", PANEL[#PANEL] and PANEL[#PANEL].tab == "Log", PANEL[#PANEL] and PANEL[#PANEL].tab)
tap(tabs.MailTab)
check("F : MAIL (Frame)", shown() == "MailSection", shown())
check("F : MAIL demandé au serveur", PANEL[#PANEL] and PANEL[#PANEL].tab == "Mail")
tap(tabs.PollsTab)
check("F : POLLS (Frame)", shown() == "PollsSection", shown())
check("F : POLL demandé au serveur", PANEL[#PANEL] and PANEL[#PANEL].tab == "Poll")
tap(tabs.StatsTab)
check("F : STATS (Frame) montre STATS et les niveaux", shown() == "BaseSection,StatsSection", shown())
tap(tabs.AbuseTab)
check("F : ABUSE (Frame)", shown() == "AdminAbuseSection", shown())
click(tabs.TeleportTab)
check("F : TELEPORT", shown() == "TeleportSection", shown())
click(tabs.GiveTab)
check("F : GIVE", shown() == "GiveSection", shown())

-- Bandeau --------------------------------------------------------------------------------------------------------------------
check("F : EnvChip = environnement dit par le serveur", find(gui, "EnvChip").Text == "DEV", find(gui, "EnvChip").Text)
check("F : TargetNameLabel = cible", find(gui, "TargetNameLabel").Text == "Target: You", find(gui, "TargetNameLabel").Text)
check("F : StatusLabel prêt", find(gui, "StatusLabel").Text == "Ready.", find(gui, "StatusLabel").Text)

-- GIVE -----------------------------------------------------------------------------------------------------------------------
local choiceList = find(gui, "ChoiceList")
local cards = copies(choiceList)
check("F : ITEM, une carte par objet", #cards == 2, #cards)
check("F : nom dans ItemName", cards[1] and find(cards[1], "ItemName").Text == "Hot Dog", cards[1] and find(cards[1], "ItemName").Text)
check("F : ITEM sélectionné", find(gui, "ItemKindButton.Selected").Visible == true)
local mutation = find(gui, "MutationButton")
check("F : MutationButton visible pour ITEM", mutation.Visible == true)
check("F : MutationButton « NONE »", find(mutation, "Label").Text == "MUTATION: NONE", find(mutation, "Label").Text)
click(cards[1])
check("F : appui sur une carte = GiveItem à soi", last(SENT) == "GiveItem|nil|nil|HotDog|nil", last(SENT))
click(mutation)
check("F : MutationButton → GOLD", find(mutation, "Label").Text == "MUTATION: GOLD", find(mutation, "Label").Text)
click(find(gui, "GiveButton"))
check("F : GIVE avec la mutation", last(SENT) == "GiveItem|nil|nil|HotDog|Gold", last(SENT))
click(mutation)
click(mutation)
check("F : MutationButton revient à NONE", find(mutation, "Label").Text == "MUTATION: NONE", find(mutation, "Label").Text)
find(gui, "SearchBox").Text = "burg"
cards = copies(choiceList)
check("F : SearchBox filtre", #cards == 1 and find(cards[1], "ItemName").Text == "Burger", #cards)
find(gui, "SearchBox").Text = ""
click(find(gui, "BoxKindButton"))
cards = copies(choiceList)
check("F : BOX, raretés", #cards == 1 and find(cards[1], "ItemName").Text == "Rare", #cards)
check("F : MutationButton caché hors ITEM", mutation.Visible == false)
click(cards[1])
check("F : GiveBox", last(SENT) == "GiveBox|nil|nil|Rare|nil", last(SENT))
click(find(gui, "TrailKindButton"))
click(copies(choiceList)[1])
check("F : GiveTrail", last(SENT) == "GiveTrail|nil|nil|Spark|nil", last(SENT))
click(find(gui, "PassKindButton"))
check("F : PASS sélectionné (sorte Gamepass)", find(gui, "PassKindButton.Selected").Visible == true)
click(copies(choiceList)[1])
check("F : GiveGamepass", last(SENT) == "GiveGamepass|nil|nil|VIP|nil", last(SENT))
click(find(gui, "CashKindButton"))
check("F : CASH ouvre STATS", shown() == "BaseSection,StatsSection", shown())
click(tabs.GiveTab)
click(find(gui, "MegaKindButton"))
check("F : MEGA dit qu'il n'est pas dans l'écran", string.find(find(gui, "StatusLabel").Text, "MEGA", 1, true) ~= nil, find(gui, "StatusLabel").Text)
click(find(gui, "ItemKindButton"))

-- STATS ------------------------------------------------------------------------------------------------------------------------
find(gui, "CashBox").Text = "1.5M"
click(find(gui, "GiveCashButton"))
check("F : GiveCash", last(SENT) == "GiveCash|nil|1500000|nil|nil", last(SENT))
find(gui, "SpeedBox").Text = "10K"
click(find(gui, "GiveSpeedButton"))
check("F : GiveSpeed", last(SENT) == "GiveSpeed|nil|10000|nil|nil", last(SENT))
check("F : NowLabel argent de la cible", find(gui, "CashRow.NowLabel").Text == "now $1.2M", find(gui, "CashRow.NowLabel").Text)
check("F : NowLabel vitesse de la cible", find(gui, "SpeedRow.NowLabel").Text == "now 3.4K", find(gui, "SpeedRow.NowLabel").Text)
pump()
check("F : niveau du tapis lu sur la cible", find(gui, "TreadmillLevelLabel").Text == "LV 7", find(gui, "TreadmillLevelLabel").Text)
click(find(gui, "TreadmillPlusButton"))
check("F : tapis +", last(SENT) == "SetTreadmill|nil|8|nil|nil", last(SENT))
click(find(gui, "TreadmillMinusButton"))
check("F : tapis −", last(SENT) == "SetTreadmill|nil|6|nil|nil", last(SENT))

-- TITLES -----------------------------------------------------------------------------------------------------------------------
click(find(gui, "TitleOgButton"))
check("F : titre OG choisi", find(gui, "TitleOgButton.Selected").Visible == true and find(gui, "TitleOwnerButton.Selected").Visible == false)
click(find(gui, "GiveTitleButton"))
check("F : GiveTitle OG", last(SENT) == "GiveTitle|nil|nil|OG|nil", last(SENT))
click(find(gui, "TitleTesterButton"))
click(find(gui, "GiveTitleButton"))
check("F : GiveTitle Tester", last(SENT) == "GiveTitle|nil|nil|Tester|nil", last(SENT))
click(find(gui, "RemoveTitleButton"))
check("F : RemoveTitle", last(SENT) == "GiveTitle|nil|nil|Clear|nil", last(SENT))
DECODE.titles = { Entries = { { Id = "Fastest", Label = "FASTEST", UserId = 2, Value = 12400, AwardedTo = 0 } } }
NET.Client.AdminPanelData:Fire("Titles", "titles")
local weekly = copies(find(gui, "WeeklyList"))
check("F : WeeklyList remplie", #weekly == 1 and find(weekly[1], "EntryName").Text == "FASTEST", #weekly)
click(find(weekly[1], "AwardButton"))
check("F : AWARD", PANEL[#PANEL].tab == "Titles" and PANEL[#PANEL].a == "Fastest" and PANEL[#PANEL].b == "2", PANEL[#PANEL].a)

-- TELEPORT ---------------------------------------------------------------------------------------------------------------------
local zones = copies(find(gui, "ZoneList"))
check("F : ZoneList remplie", #zones == 2 and find(zones[2], "EntryName").Text == "Zone 1", #zones)
click(zones[2])
check("F : Teleport", last(SENT) == "Teleport|nil|1|nil|nil", last(SENT))

-- POLLS ------------------------------------------------------------------------------------------------------------------------
local durations = copies(find(gui, "PollDurationList"))
check("F : durées du sondage", #durations == 3 and find(durations[2], "Label").Text ~= "30 S", #durations)
click(durations[2])
find(gui, "PollQuestionBox").Text = "Best zone?"
find(gui, "AnswerBox1").Text = "Pirates"
find(gui, "AnswerBox2").Text = "Space"
click(find(gui, "LaunchPollButton"))
local poll = POLLS[#POLLS]
check("F : LAUNCH POLL", poll and poll[1] == 60 and poll[2] == "Best zone?" and poll[3] == "Pirates" and poll[4] == "Space", poll and poll[1])

-- ABUSE ------------------------------------------------------------------------------------------------------------------------
local abuse = find(gui, "AdminAbuseSection")
local rows = copies(find(abuse, "BoostList"))
check("F : une ligne par boost", #rows == 5, #rows)
local luck = rows[1]
check("F : ligne LUCK", luck:GetAttribute("EntryId") == "Luck", luck:GetAttribute("EntryId"))
find(luck, "RowFactorBox").Text = "3"
find(luck, "RowMinutesBox").Text = "10"
click(find(abuse, "LaunchEventButton"))
check("F : LAUNCH EVENT, THIS SERVER par défaut", last(SENT) == "AdminAbuseHere|nil|3|Luck|10", last(SENT))
check("F : THIS SERVER marqué", find(abuse, "ScopeThisButton"):GetAttribute("Selected") == true)
click(find(abuse, "ScopeAllButton"))
click(find(abuse, "LaunchEventButton"))
check("F : LAUNCH EVENT, ALL SERVERS", last(SENT) == "AdminAbuse|nil|3|Luck|10", last(SENT))
local themes = copies(find(abuse, "ThemeList"))
check("F : ThemeList visible (dans ABUSE)", find(abuse, "ThemeList").Visible == true)
check("F : une ligne par thème", #themes >= 1, #themes)
check("F : nom du thème", themes[1] and find(themes[1], "EntryName").Text == "CLOVERFALL", themes[1] and find(themes[1], "EntryName").Text)
check("F : ThemeLabel = ses boosts", themes[1] and find(themes[1], "ThemeLabel").Text == "×2 LUCK", themes[1] and find(themes[1], "ThemeLabel").Text)
click(themes[1])
check("F : thème, ALL SERVERS (portée de la section)", last(SENT) == "AdminAbuse|nil|nil|Theme:Cloverfall|nil", last(SENT))
find(themes[1], "RowMinutesBox").Text = "8"
click(find(abuse, "ScopeThisButton"))
click(themes[1])
check("F : thème avec sa durée tapée, THIS SERVER", last(SENT) == "AdminAbuseHere|nil|nil|Theme:Cloverfall|8", last(SENT))
local events = copies(find(abuse, "EventList"))
local van, rush
for _, row in events do
	if row:GetAttribute("EntryId") == "Van" then
		van = row
	elseif row:GetAttribute("EntryId") == "LuckRush" then
		rush = row
	end
end
check("F : EventList remplie", van ~= nil and find(van, "EntryName").Text == "Armored van")
check("F : état d'un événement d'un coup", van and find(van, "StateLabel").Text == "ONE SHOT" and find(van, "ActionLabel").Text == "GO")
check("F : état d'un événement live", rush and find(rush, "StateLabel").Text == "OFF" and find(rush, "ActionLabel").Text == "ON")
click(van)
check("F : événement THIS SERVER", last(SENT) == "StartEvent|nil|nil|Van|nil", last(SENT))
click(find(abuse, "ScopeAllButton"))
click(van)
check("F : événement ALL SERVERS (même portée que la section)", last(SENT) == "StartEventAll|nil|nil|Van|nil", last(SENT))

-- LOG et MAIL -----------------------------------------------------------------------------------------------------------------
DECODE.log = { Entries = { { t = 1000, who = 1, name = "Admin", cmd = "GiveCash", text = "x", server = "here" } } }
NET.Client.AdminPanelData:Fire("Log", "log")
check("F : LogList remplie", #copies(find(gui, "LogList")) == 1, #copies(find(gui, "LogList")))
check("F : filtres du LOG branchés", branched(find(gui, "FilterMe")) and branched(find(gui, "FilterAll")))
DECODE.mail = { Days = { "2026-12-14", "2026-12-15" }, Day = "2026-12-15", Count = 1, Entries = { { uid = 2, t = 1000, zone = 2, text = "Love it", kind = "idea" } } }
NET.Client.AdminPanelData:Fire("Mail", "mail")
local days = copies(find(gui, "DayList"))
check("F : DayList remplie", #days == 2, #days)
check("F : MailList remplie", #copies(find(gui, "MailList")) == 1)
click(find(days[1], "DayButton"))
check("F : jour demandé", PANEL[#PANEL].tab == "Mail" and PANEL[#PANEL].a == "2026-12-14", PANEL[#PANEL].a)

-- Cible : un autre joueur n'est pas choisissable (pas de PlayerList dans l'écran) : les commandes vont à soi --------------------
check("F : cible = soi", last(SENT) ~= nil and SENT[#SENT].who == nil)

-- Rien de construit dans l'écran (seules les copies de Template, nommées Entry_N, sont neuves) --------------------------------
local built = {}
for _, d in gui:GetDescendants() do
	if not before[d] then
		local n = d
		local copy = false
		while n ~= nil and n ~= gui do
			if not before[n] and string.match(n.Name, "^Entry_%d+$") then
				copy = true
				break
			end
			n = n.Parent
		end
		if not copy then
			table.insert(built, d:GetFullName())
		end
	end
end
check("F : rien de construit dans l'écran F2R", #built == 0, table.concat(built, ", "))
for _, name in { "ForceSection", "RollSection", "AnnounceSection", "TargetBoostSection", "ThemesSection", "SwitchesSection", "RunningList", "ScopeRow" } do
	check(`F : pas de repli {name}`, find(gui, name) == nil)
end

-- Fermer ---------------------------------------------------------------------------------------------------------------------
click(find(gui, "CloseButton"))
check("F : CloseButton ferme", gui.Enabled == false)
finish("F")
