-- Passe F : écran F2R de Clément (UI_Admin_F2R, SPEC du script validé : v10 depuis le 15/12, L-918) à côté de l'ancien UI_Admin,
-- interrupteur AdminF2RDev allumé (jeu DEV). Chaque commande de la maquette : clic → bon remote, cibles et listes remplies ; rien
-- de construit dans l'écran. v10 (L-918) : PLAYERS (cible choisie utilisée par les commandes), ANNOUNCE, RESET avec confirmation,
-- STOP, MEGA dans GIVE, sondage en cours, onglet choisi visible (Selected). Copie d'avant : tests.f2r.luau.avant-l918 (v9).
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
	PlayersTab = "TargetSection",
	GiveTab = "GiveSection",
	TitlesTab = "TitlesSection",
	TeleportTab = "TeleportSection",
	AnnounceTab = "AnnounceSection",
	PollsTab = "PollsSection",
	MailTab = "MailSection",
	LogTab = "LogSection",
	StatsTab = "StatsSection",
	AbuseTab = "AdminAbuseSection",
	ResetTab = "DangerSection",
}
local count = 0
for tab, page in pages do
	count += 1
	check(`F : {tab} → {page}`, tabs[tab]:GetAttribute("Page") == page, tabs[tab]:GetAttribute("Page"))
end
local tabButtons = 0
for _, child in tabs:GetChildren() do
	if child:IsA("TextButton") and string.match(child.Name, "Tab$") then
		tabButtons += 1
	end
end
check("F : 11 onglets, tous en TextButton", count == 11 and tabButtons == 11, tabButtons)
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
-- Onglet choisi : son Selected seul visible.
local function lit()
	local list = {}
	for _, tab in tabs:GetChildren() do
		local selected = tab:FindFirstChild("Selected")
		if selected and selected.Visible then
			table.insert(list, tab.Name)
		end
	end
	table.sort(list)
	return table.concat(list, ",")
end
check("F : page par défaut PLAYERS (premier onglet de haut en bas)", shown() == "TargetSection", shown())
check("F : PLAYERS marqué (Selected)", lit() == "PlayersTab", lit())
click(tabs.TitlesTab)
check("F : TITLES", shown() == "TitlesSection", shown())
check("F : TITLES marqué, PLAYERS plus", lit() == "TitlesTab", lit())
check("F : TITLES demande les titres de la semaine", PANEL[#PANEL] and PANEL[#PANEL].tab == "Titles")
click(tabs.LogTab)
check("F : LOG", shown() == "LogSection", shown())
check("F : LOG marqué", lit() == "LogTab", lit())
check("F : LOG demandé au serveur", PANEL[#PANEL] and PANEL[#PANEL].tab == "Log", PANEL[#PANEL] and PANEL[#PANEL].tab)
click(tabs.MailTab)
check("F : MAIL", shown() == "MailSection", shown())
check("F : MAIL demandé au serveur", PANEL[#PANEL] and PANEL[#PANEL].tab == "Mail")
click(tabs.PollsTab)
check("F : POLLS", shown() == "PollsSection", shown())
check("F : POLL demandé au serveur", PANEL[#PANEL] and PANEL[#PANEL].tab == "Poll")
click(tabs.StatsTab)
check("F : STATS montre STATS et les niveaux", shown() == "BaseSection,StatsSection", shown())
check("F : STATS marqué", lit() == "StatsTab", lit())
click(tabs.AbuseTab)
check("F : ABUSE", shown() == "AdminAbuseSection", shown())
click(tabs.AnnounceTab)
check("F : ANNOUNCE", shown() == "AnnounceSection", shown())
click(tabs.ResetTab)
check("F : RESET", shown() == "DangerSection", shown())
check("F : RESET marqué", lit() == "ResetTab", lit())
click(tabs.TeleportTab)
check("F : TELEPORT", shown() == "TeleportSection", shown())
click(tabs.GiveTab)
check("F : GIVE", shown() == "GiveSection", shown())
check("F : GIVE marqué", lit() == "GiveTab", lit())

-- Bandeau --------------------------------------------------------------------------------------------------------------------
check("F : EnvChip = environnement dit par le serveur", find(gui, "EnvChip").Text == "DEV", find(gui, "EnvChip").Text)
check("F : TargetNameLabel = cible", find(gui, "TargetNameLabel").Text == "Target: You", find(gui, "TargetNameLabel").Text)
check("F : StatusLabel prêt", find(gui, "StatusLabel").Text == "Ready.", find(gui, "StatusLabel").Text)

-- GIVE -----------------------------------------------------------------------------------------------------------------------
local choiceList = find(gui, "ChoiceList")
local cards = copies(choiceList)
check("F : ITEM, une carte par objet", #cards == 2, #cards)
check("F : nom dans EntryName", cards[1] and find(cards[1], "EntryName").Text == "Hot Dog", cards[1] and find(cards[1], "EntryName").Text)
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
check("F : SearchBox filtre", #cards == 1 and find(cards[1], "EntryName").Text == "Burger", #cards)
find(gui, "SearchBox").Text = ""
click(find(gui, "BoxKindButton"))
cards = copies(choiceList)
check("F : BOX, raretés", #cards == 1 and find(cards[1], "EntryName").Text == "Rare", #cards)
check("F : MutationButton caché hors ITEM", mutation.Visible == false)
click(cards[1])
check("F : GiveBox", last(SENT) == "GiveBox|nil|nil|Rare|nil", last(SENT))
click(find(gui, "TrailKindButton"))
click(copies(choiceList)[1])
check("F : GiveTrail", last(SENT) == "GiveTrail|nil|nil|Spark|nil", last(SENT))
click(find(gui, "GamepassKindButton"))
check("F : PASS sélectionné (GamepassKindButton)", find(gui, "GamepassKindButton.Selected").Visible == true)
click(copies(choiceList)[1])
check("F : GiveGamepass", last(SENT) == "GiveGamepass|nil|nil|VIP|nil", last(SENT))
click(find(gui, "CashKindButton"))
check("F : CASH ouvre STATS", shown() == "BaseSection,StatsSection", shown())
click(tabs.GiveTab)

-- MEGA (GiveSection.TargetBoostSection) ------------------------------------------------------------------------------------------
local megaSection = find(gui, "TargetBoostSection")
check("F : section MEGA cachée au départ", megaSection.Visible == false)
check("F : MegaKindButton montré (AdminTargetOn)", find(gui, "MegaKindButton").Visible == true)
click(find(gui, "MegaKindButton"))
check("F : MEGA montre la section", megaSection.Visible == true)
check("F : MEGA sélectionné, PASS plus", find(gui, "MegaKindButton.Selected").Visible == true and find(gui, "GamepassKindButton.Selected").Visible == false)
check("F : plus de message « not in this screen »", string.find(find(gui, "StatusLabel").Text, "not in this screen", 1, true) == nil, find(gui, "StatusLabel").Text)
find(gui, "MegaLuckBox").Text = "250"
click(find(gui, "MegaLuckButton"))
check("F : MEGA LUCK", last(SENT) == "MegaLuck|nil|250|nil|nil", last(SENT))
find(gui, "MegaLockBox").Text = "10"
click(find(gui, "MegaLockButton"))
check("F : MEGA LOCK", last(SENT) == "MegaLock|nil|nil|10|nil", last(SENT))
click(find(gui, "MegaForceButton"))
check("F : MEGA FORCE (durée par défaut)", last(SENT) == "MegaForce|nil|nil|nil|nil", last(SENT))
local before3 = #SENT
click(find(gui, "ClearBoostsButton"))
check("F : CLEAR BOOSTS (trois commandes)", #SENT == before3 + 3 and last(SENT) == "MegaForce|nil|nil|Clear|nil" and SENT[#SENT - 2].id == "MegaLuck", last(SENT))
pump()
check("F : BoostStatus de la cible", find(gui, "BoostStatus").Text == 'NO BOOST ON<font color="#FFFFFF"> Admin</font>', find(gui, "BoostStatus").Text)
click(find(gui, "ItemKindButton"))
check("F : ITEM cache la section MEGA", megaSection.Visible == false)
check("F : ITEM sélectionné, MEGA plus", find(gui, "ItemKindButton.Selected").Visible == true and find(gui, "MegaKindButton.Selected").Visible == false)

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
local live = find(gui, "PollLive")
check("F : PollLive caché sans sondage", live.Visible == false)
DECODE.pollOn = { Id = "p1", Question = "Best zone?", Answers = { "Pirates", "Space" }, Counts = { 3, 1 }, Total = 4, EndsAt = 1000042 }
NET.Client.PollState:Fire("pollOn")
check("F : sondage en cours, PollLive montré", live.Visible == true)
local results = copies(find(gui, "PollResultList"))
check("F : une ligne par réponse", #results == 2 and find(results[1], "EntryName").Text == "Pirates", #results)
check("F : part des votes", results[1] and find(results[1], "PercentLabel").Text == "75% · 3", results[1] and find(results[1], "PercentLabel").Text)
check("F : PollStatus", find(gui, "PollStatus").Text == 'RUNNING<font color="#FFFFFF"> · 4 votes · 0:42 left</font>', find(gui, "PollStatus").Text)
click(find(gui, "EndPollButton"))
check("F : END POLL", PANEL[#PANEL].tab == "Poll" and PANEL[#PANEL].a == "end", PANEL[#PANEL].a)
DECODE.pollEnd = { Id = "p1", Question = "Best zone?", Answers = { "Pirates", "Space" }, Counts = { 3, 1 }, Total = 4, EndsAt = 1000042, Ended = true }
NET.Client.PollState:Fire("pollEnd")
-- Lot D du 16/12 (L-935 point 19, AdminFixes1612Dev allumé dans le jeu DEV) : le sondage fini reste montré (résultat, « new poll in
-- X s ») et END NOW est caché ; coupé (admin1612-banc/coupe.sh) : PollLive caché, comme avant (copie : tests.f2r.luau.avant-admin1612).
local FIXES1612 = string.find(SOURCES["src/shared/Config/Features.luau"], "\tAdminFixes1612Dev = true,", 1, true) ~= nil -- passe coupée : false
if FIXES1612 then
	check("F : sondage fini, PollLive montré avec le résultat, END NOW caché (lot D)", live.Visible == true and find(gui, "EndPollButton").Visible == false)
else
	check("F : sondage fini, PollLive caché (formulaire)", live.Visible == false)
end

-- ANNOUNCE ---------------------------------------------------------------------------------------------------------------------
local announce = find(gui, "AnnounceSection")
find(announce, "AnnounceBox").Text = "Hello all"
check("F : AnnounceCount", string.match(find(announce, "AnnounceCount").Text, "^9 / %d+$") ~= nil, find(announce, "AnnounceCount").Text)
find(announce, "SecondsBox").Text = "8"
click(find(announce, "SendAllButton"))
local sent = ANNOUNCES[#ANNOUNCES]
check("F : annonce THIS SERVER par défaut", sent and sent[1] == "Hello all" and sent[2] == 8 and sent[3] == true, sent and sent[3])
click(find(announce, "ScopeAllButton"))
check("F : ALL SERVERS marqué", find(announce, "ScopeAllButton.Selected").Visible == true and find(announce, "ScopeThisButton.Selected").Visible == false)
click(find(announce, "SendAllButton"))
sent = ANNOUNCES[#ANNOUNCES]
check("F : annonce ALL SERVERS", #ANNOUNCES == 2 and sent[1] == "Hello all" and sent[2] == 8 and sent[3] == nil, #ANNOUNCES)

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
-- Lot D (L-929 point 1) : la ligne lancée revient vide ; on la remplit de nouveau pour ALL SERVERS.
if FIXES1612 then
	check("F : ligne vidée après LAUNCH (lot D)", find(luck, "RowFactorBox").Text == "" and find(luck, "RowMinutesBox").Text == "")
end
find(luck, "RowFactorBox").Text = "3"
find(luck, "RowMinutesBox").Text = "10"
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

-- STOP (en tête d'ABUSE) : boosts en cours lus dans le Workspace, un STOP chacun, STOP ALL ---------------------------------------
Workspace:SetAttribute("AdminAbuseList", "Luck")
Workspace:SetAttribute("AdminAbuseFactor_Luck", 3)
Workspace:SetAttribute("AdminAbuseEndsAt_Luck", 1000312)
pump()
local running = copies(find(abuse, "RunningList"))
check("F : un rang par boost en cours", #running == 1, #running)
check("F : nom du boost en cours", running[1] and find(running[1], "EntryName").Text == "×3 LUCK", running[1] and find(running[1], "EntryName").Text)
check("F : temps du boost en cours (StateLabel)", running[1] and find(running[1], "StateLabel").Text == "RUNNING 5:12", running[1] and find(running[1], "StateLabel").Text)
check("F : AbuseStatus", string.find(find(abuse, "AbuseStatus").Text, "Running", 1, true) ~= nil, find(abuse, "AbuseStatus").Text)
click(find(running[1], "StopButton"))
check("F : STOP d'un boost", last(SENT) == "AdminAbuse|nil|nil|Stop|Luck", last(SENT))
click(find(abuse, "StopAllButton"))
check("F : STOP ALL", last(SENT) == "AdminAbuse|nil|nil|StopAll|nil", last(SENT))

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

-- N9 (Cantin 21/12, ProdProfileResetDev) : le nom de la cible part avec RESET ; coupé : adminf2r-banc.avant-n9 par prodreset-banc/coupe.sh.
-- RESET : une ligne par poste, confirmation en tapant RESET ; RESET WHOLE PROFILE ouvre la même confirmation ---------------------
local confirm = find(gui, "ResetConfirm")
check("F : ResetConfirm caché", confirm.Visible == false)
local resets = copies(find(gui, "ResetList"))
check("F : une ligne par poste (sans le profil entier, qui a son bouton)", #resets == 5 and find(resets[1], "EntryName").Text == "CASH", #resets)
click(find(resets[1], "ResetItemButton"))
check("F : RESET d'un poste ouvre la confirmation", confirm.Visible == true)
check("F : texte de la confirmation", find(confirm, "ConfirmText").Text == 'Reset CASH of Admin?\nType <font color="#FF6B86">RESET</font> to confirm.', find(confirm, "ConfirmText").Text)
local sentBefore = #SENT
click(find(confirm, "ConfirmButton"))
check("F : rien ne part sans RESET tapé", #SENT == sentBefore and confirm.Visible == true, #SENT)
find(confirm, "ConfirmBox").Text = "RESET"
click(find(confirm, "ConfirmButton"))
check("F : ResetStat confirmé", last(SENT) == "ResetStat|nil|nil|Cash|RESET" and confirm.Visible == false, last(SENT))
click(find(gui, "ResetProfileButton"))
check("F : RESET WHOLE PROFILE ouvre la confirmation", confirm.Visible == true and find(confirm, "ConfirmText").Text == 'Reset WHOLE PROFILE of Admin?\nType <font color="#FF6B86">RESET</font> to confirm.\nBought cash, speed and treadmill levels are lost too.\nRESTORE = bring back the last copy', find(confirm, "ConfirmText").Text)
click(find(confirm, "CancelButton"))
check("F : CANCEL ferme, rien ne part", confirm.Visible == false and last(SENT) == "ResetStat|nil|nil|Cash|RESET", last(SENT))
click(find(gui, "ResetProfileButton"))
find(confirm, "ConfirmBox").Text = "RESET"
click(find(confirm, "ConfirmButton"))
check("F : ResetProfile confirmé", last(SENT) == "ResetProfile|nil|nil|RESET|Admin", last(SENT))

-- Cible : soi jusqu'ici ---------------------------------------------------------------------------------------------------------
check("F : cible = soi", last(SENT) ~= nil and SENT[#SENT].who == nil)

-- PLAYERS : le joueur choisi est la cible des commandes ---------------------------------------------------------------------------
click(tabs.PlayersTab)
local players = copies(find(gui, "PlayerList"))
check("F : PlayerList remplie (soi et Bob)", #players == 2 and find(players[1], "EntryName").Text == "Admin (you)" and find(players[2], "EntryName").Text == "Bob", #players)
check("F : soi choisi au départ", find(players[1], "Selected").Visible == true and find(players[2], "Selected").Visible == false)
click(players[2])
players = copies(find(gui, "PlayerList"))
check("F : Bob choisi (Selected)", find(players[2], "Selected").Visible == true and find(players[1], "Selected").Visible == false)
check("F : TargetLabel = Bob", find(gui, "TargetLabel").Text == 'TARGET :<font color="#FFFFFF"> Bob</font>', find(gui, "TargetLabel").Text)
BOB:SetAttribute("AdminMegaLuck", 250)
BOB:SetAttribute("AdminMegaLockEndsAt", 1000045)
pump()
check("F : BoostStatus de Bob (L-918)", find(gui, "BoostStatus").Text == 'ACTIVE ON<font color="#FFFFFF"> Bob\nLUCK ×250 · LOCK 0:45 · FORCE off</font>', find(gui, "BoostStatus").Text)
BOB.Name = "A<b>&c"
pump()
check("F : nom échappé dans le RichText (BoostStatus)", find(gui, "BoostStatus").Text == 'ACTIVE ON<font color="#FFFFFF"> A&lt;b&gt;&amp;c\nLUCK ×250 · LOCK 0:45 · FORCE off</font>', find(gui, "BoostStatus").Text)
BOB.Name = "Bob"
BOB:SetAttribute("AdminMegaLuck", nil)
BOB:SetAttribute("AdminMegaLockEndsAt", nil)
check("F : en-tête = Bob", find(gui, "TargetNameLabel").Text == "Target: Bobby (@Bob)", find(gui, "TargetNameLabel").Text)
find(gui, "CashBox").Text = "100"
click(find(gui, "GiveCashButton"))
check("F : GiveCash à Bob", last(SENT) == "GiveCash|Bob|100|nil|nil", last(SENT))
click(find(gui, "MegaLuckButton"))
check("F : MEGA LUCK à Bob", last(SENT) == "MegaLuck|Bob|250|nil|nil", last(SENT))
click(find(gui, "TitleOgButton"))
click(find(gui, "GiveTitleButton"))
check("F : titre à Bob", last(SENT) == "GiveTitle|Bob|nil|OG|nil", last(SENT))
click(copies(find(gui, "ZoneList"))[2])
check("F : téléport de Bob", last(SENT) == "Teleport|Bob|1|nil|nil", last(SENT))
click(find(resets[1], "ResetItemButton"))
check("F : confirmation au nom de Bob", find(confirm, "ConfirmText").Text == 'Reset CASH of Bob?\nType <font color="#FF6B86">RESET</font> to confirm.', find(confirm, "ConfirmText").Text)
find(confirm, "ConfirmBox").Text = "RESET"
click(find(confirm, "ConfirmButton"))
check("F : ResetStat de Bob", last(SENT) == "ResetStat|Bob|nil|Cash|RESET", last(SENT))

-- Rien de construit dans l'écran (seules les copies de Template, nommées Entry_N ou Running_N, sont neuves) ----------------------
-- Exception (Cantin 17/12, brief « annonces admin » : repli permis pour cet outil d'admin seulement, signalé par FallbackSignal) :
-- ClearAnnounceButton, copie de SendAllButton tant que Clément ne l'a pas posé (Features.AdminAnnounceClearDev).
local built = {}
for _, d in gui:GetDescendants() do
	if not before[d] then
		local n = d
		local copy = false
		while n ~= nil and n ~= gui do
			if not before[n] and (string.match(n.Name, "^Entry_%d+$") or string.match(n.Name, "^Running_%d+$") or n.Name == "ClearAnnounceButton") then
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
for _, name in { "ForceSection", "RollSection", "ThemesSection", "SwitchesSection", "ScopeRow", "TitleList", "WeeklyTitlesSection" } do
	check(`F : pas de repli {name}`, find(gui, name) == nil)
end

-- Fermer ---------------------------------------------------------------------------------------------------------------------
click(find(gui, "CloseButton"))
check("F : CloseButton ferme", gui.Enabled == false)
finish("F")
