-- Parties P (ordinateur) et T (téléphone, PHONE = true) : le vrai AdminController ouvre la v16 ; chaque commande envoie le même
-- remote et les mêmes arguments que le panneau d'aujourd'hui (attentes en littéraux, celles du banc adminf2r).
local N = if PHONE then "T" else "P"
KIND = if PHONE then "Phone" else "Pc"
adminAttributes()
addPlayer(BOB)
pose()
local hudButton = hud()
startController()
click(hudButton)
local gui = PLAYER_GUI:FindFirstChild(if PHONE then "UI_Admin_V16_Phone" else "UI_Admin_V16")
local function ok(label, cond, detail)
	check(`{N} : {label}`, cond, detail)
end
local function is(label, got, want)
	check(`{N} : {label}`, got == want, `{tostring(got)} au lieu de {tostring(want)}`)
end
local function at(path)
	return assert(find(gui, path), path)
end
local before = {}
for _, d in gui:GetDescendants() do
	before[d] = true
end

is("écran v16 ouvert", gui.Enabled, true)
is("ancien panneau fermé", PLAYER_GUI:FindFirstChild("UI_Admin").Enabled, false)
is("écran de l'autre appareil fermé", PLAYER_GUI:FindFirstChild(if PHONE then "UI_Admin_V16" else "UI_Admin_V16_Phone").Enabled, false)
is("aucun avertissement", table.concat(WARNS, " | "), "")
is("fenêtre du groupe des menus", gui:GetAttribute("ScreenGroup"), "Menu")
is("confirmation cachée", at("ConfirmDialog").Visible, false)
is("voile caché", at("ConfirmScrim").Visible, false)
is("environnement", at("EnvChip").Text, "DEV")

-- Onglets
local target = if PHONE then "" else ",TargetSection"
is("première page", shownIn(gui), "GiveSection" .. target)
for tab, page in {
	AbuseTab = "AdminAbuseSection", AnnounceTab = "AnnounceSection", PollsTab = "PollsSection", MailTab = "MailSection",
	LogTab = "LogSection", GiveTab = "GiveSection" .. target, ResetTab = "DangerSection" .. target,
	StatsTab = if PHONE then "PlayerSubTabs,StatsSection" else "BaseSection,StatsSection,TargetSection,TeleportSection,TitlesSection",
} do
	click(at(`Tabs.{tab}`))
	is(`page de {tab}`, shownIn(gui), page)
	is(`{tab} marqué`, at(`Tabs.{tab}.Selected`).Visible, true)
end
if PHONE then
	click(at("Tabs.StatsTab"))
	for sub, page in { SubTeleportButton = "TeleportSection", SubTitlesButton = "TitlesSection", SubBaseButton = "BaseSection", SubMoneyButton = "StatsSection" } do
		click(at(sub))
		is(`sous-onglet {sub}`, shownIn(gui), `{if page < "PlayerSubTabs" then page .. ",PlayerSubTabs" else "PlayerSubTabs," .. page}`)
		is(`{sub} marqué`, at(`{sub}.Selected`).Visible, true)
	end
end
click(at("Tabs.MailTab"))
is("MAIL demandé", PANEL[#PANEL].tab, "Mail")
click(at("Tabs.LogTab"))
is("LOG demandé", PANEL[#PANEL].tab, "Log")
click(at("Tabs.PollsTab"))
is("POLL demandé", PANEL[#PANEL].tab, "Poll")

-- GIVE
click(at("Tabs.GiveTab"))
is("onglet Mega vide caché", at("MegaKindButton").Visible, false)
if PHONE then
	local row = at("GiveSection.KindRow")
	is("sortes cachées", row.Visible, false)
	is("sorte écrite sur le menu", at("KindMenuButton.Label").Text, "ITEM")
	click(at("KindMenuButton"))
	is("sortes montrées", row.Visible, true)
	click(at("KindMenuButton"))
	is("sortes recachées", row.Visible, false)
	click(at("KindMenuButton"))
end
click(copies(at("ChoiceList"))[1])
is("GiveItem", last(SENT), "GiveItem|nil|nil|HotDog|nil")
click(at("MutationButton"))
click(at("GiveButton"))
is("GiveItem avec mutation", last(SENT), "GiveItem|nil|nil|HotDog|Gold")
at("GiveSection.SearchBox").Text = "burg"
is("recherche d'un objet", #copies(at("ChoiceList")), 1)
at("GiveSection.SearchBox").Text = ""
click(at("BoxKindButton"))
if PHONE then
	is("une sorte choisie referme le volet", at("GiveSection.KindRow").Visible, false)
	is("BOX écrit sur le menu", at("KindMenuButton.Label").Text, "BOX")
end
click(copies(at("ChoiceList"))[1])
is("GiveBox", last(SENT), "GiveBox|nil|nil|Rare|nil")
click(at("TrailKindButton"))
click(copies(at("ChoiceList"))[1])
is("GiveTrail", last(SENT), "GiveTrail|nil|nil|Spark|nil")
click(at("GamepassKindButton"))
click(copies(at("ChoiceList"))[1])
is("GiveGamepass", last(SENT), "GiveGamepass|nil|nil|VIP|nil")

-- Player
at("CashBox").Text = "1.5M"
click(at("GiveCashButton"))
is("GiveCash", last(SENT), "GiveCash|nil|1500000|nil|nil")
at("SpeedBox").Text = "10K"
click(at("GiveSpeedButton"))
is("GiveSpeed", last(SENT), "GiveSpeed|nil|10000|nil|nil")
click(copies(at("ZoneList"))[2])
is("Teleport", last(SENT), "Teleport|nil|1|nil|nil")
click(at("TitleOgButton"))
click(at("GiveTitleButton"))
is("GiveTitle", last(SENT), "GiveTitle|nil|nil|OG|nil")
click(at("RemoveTitleButton"))
is("titre retiré", last(SENT), "GiveTitle|nil|nil|Clear|nil")
click(at("TreadmillPlusButton"))
is("tapis +", last(SENT), "SetTreadmill|nil|8|nil|nil")
click(at("TreadmillMinusButton"))
is("tapis −", last(SENT), "SetTreadmill|nil|6|nil|nil")

-- Events : la liste
local events = copies(at("EventList"))
is("thèmes, boosts et événements, sans « Stop live »", #events, 14)
is("premier : un thème", events[1]:GetAttribute("EntryId"), "Theme:Cloverfall")
local luck, truck, sale, disco = event(gui, "Boost:Luck"), event(gui, "Event:Truck"), event(gui, "Event:SaleNight"), event(gui, "Theme:Disco")
is("nom d'un boost", find(luck, "EntryName").Text, "LUCK")
is("icône connue", find(luck, "RowIcon").Image, "rbxassetid://115034674544322")
is("icône inconnue : vide", find(truck, "RowIcon").Image, "")
is("état d'un boost", find(luck, "StateLabel").Text, "OFF")
is("état d'un événement d'un coup", find(truck, "StateLabel").Text, "ONE SHOT")

-- Trois événements choisis, LAUNCH sur ce serveur
local from = #SENT
click(at("LaunchEventButton"))
is("rien choisi : rien ne part", sentSince(from), "")
click(luck)
click(truck)
click(disco)
is("choisir n'envoie rien", sentSince(from), "")
is("choisi : marqué", find(luck, "Selected").Visible, true)
click(sale)
click(sale)
is("second appui : plus choisi", find(sale, "Selected").Visible, false)
at("MinutesBox").Text = "10"
if PHONE then
	is("puissance écrite", at("PowerMenuButton.Label").Text, "POWER: ×2")
	click(at("PowerMenuButton"))
	is("puissance suivante", at("PowerMenuButton.Label").Text, "POWER: ×3")
	is("portée écrite", at("AdminAbuseSection.ScopeMenuButton.Label").Text, "SCOPE: THIS SERVER")
else
	click(copies(at("FactorList"))[2])
	is("×3 marqué", find(copies(at("FactorList"))[2], "Selected").Visible, true)
	is("THIS SERVER marqué", at("AdminAbuseSection.ScopeThisButton.Selected").Visible, true)
end
click(at("LaunchEventButton"))
is("ce serveur : pas de confirmation", at("ConfirmDialog").Visible, false)
click(at("LaunchEventButton"))
is("second LAUNCH pendant l'envoi : refusé", string.sub(at("StatusLabel").Text, 1, 15), "Still launching")
pumps(4)
is("trois commandes, le thème d'abord", sentSince(from), "AdminAbuseHere|nil|nil|Theme:Disco|10 / AdminAbuseHere|nil|3|Luck|10 / StartEvent|nil|nil|Truck|nil")
is("la sélection reste", find(luck, "Selected").Visible, true)
NET.Client.AdminResult:Fire("AdminAbuseHere", true, "Disco started")
NET.Client.AdminResult:Fire("AdminAbuseHere", false, "Bad boost")
NET.Client.AdminResult:Fire("StartEvent", true, "Truck sent")
is("réponses réunies, le refus reste lisible", at("StatusLabel").Text, "2 of 3 done · Bad boost")
NET.Client.AdminResult:Fire("Teleport", true, "Teleported")
is("réponse d'une autre commande : seule", at("StatusLabel").Text, "Teleported")

-- Durée vide : 15 min pour un boost, celle du thème pour un thème
at("MinutesBox").Text = ""
click(truck)
from = #SENT
click(at("LaunchEventButton"))
pumps(3)
is("durées par défaut", sentSince(from), "AdminAbuseHere|nil|nil|Theme:Disco|nil / AdminAbuseHere|nil|3|Luck|15")
at("MinutesBox").Text = "abc"
from = #SENT
click(at("LaunchEventButton"))
pumps(2)
is("durée illisible : rien ne part", sentSince(from), "")
at("MinutesBox").Text = "10"
if not PHONE then
	at("FactorBox").Text = "2.5"
	is("puissance tapée : raccourcis éteints", find(copies(at("FactorList"))[2], "Selected").Visible, false)
	click(at("LaunchEventButton"))
	pumps(3)
	is("puissance tapée", last(SENT), "AdminAbuseHere|nil|2.5|Luck|10")
	at("FactorBox").Text = "1"
	from = #SENT
	click(at("LaunchEventButton"))
	pumps(3)
	is("×1 refusé", sentSince(from), "")
	at("FactorBox").Text = ""
end

-- Tous les serveurs : confirmation, puis les événements espacés du délai du serveur (10 s)
click(truck)
click(sale)
click(disco)
click(if PHONE then at("AdminAbuseSection.ScopeMenuButton") else at("AdminAbuseSection.ScopeAllButton"))
from = #SENT
click(at("LaunchEventButton"))
is("tous les serveurs : confirmation", at("ConfirmDialog").Visible and at("ConfirmScrim").Visible, true)
is("texte de la confirmation", at("DialogText").Text, "Launch on ALL servers: LUCK, Truck, SALE NIGHT?")
is("rien avant YES", sentSince(from), "")
click(at("DialogNoButton"))
is("NO ferme", at("ConfirmDialog").Visible or at("ConfirmScrim").Visible, false)
click(at("DialogYesButton"))
is("rien après NO", sentSince(from), "")
click(at("LaunchEventButton"))
click(at("DialogYesButton"))
pumps(3)
is("YES : le premier événement part, le second attend", sentSince(from), "AdminAbuse|nil|3|Luck|10 / StartEventAll|nil|nil|Truck|nil")
CLOCK += 10
pumps(2)
is("dix secondes juste : pas encore", #SENT - from, 2)
CLOCK += 1
pumps(2)
is("puis le second", last(SENT), "StartEventAll|nil|nil|SaleNight|nil")

-- STOP pendant l'attente
CLOCK += 100
from = #SENT
click(at("LaunchEventButton"))
click(at("DialogYesButton"))
pumps(3)
click(at("StopEventButton"))
is("STOP sans rien en cours", at("StatusLabel").Text, "Launch cancelled.")
CLOCK += 100
pumps(3)
is("ce qui attendait ne part plus", sentSince(from), "AdminAbuse|nil|3|Luck|10 / StartEventAll|nil|nil|Truck|nil")

-- STOP de la sélection : seulement ce qui est en cours
Workspace:SetAttribute("AdminAbuseList", "Luck,Speed")
for _, id in { "Luck", "Speed" } do
	Workspace:SetAttribute("AdminAbuseFactor_" .. id, 3)
	Workspace:SetAttribute("AdminAbuseEndsAt_" .. id, 1000312)
end
Workspace:SetAttribute("AdminAbuseTheme", "Disco")
Workspace:SetAttribute("AdminAbuseThemeEndsAt", 1000100)
Workspace:SetAttribute("LiveEvent", "SaleNight")
Workspace:SetAttribute("LiveEventEndsAt", 1000060)
pumps(2)
is("temps d'un boost en cours", find(luck, "StateLabel").Text, "RUNNING 5:12")
is("temps d'un événement live", find(sale, "StateLabel").Text, "RUNNING 1:00")
click(if PHONE then at("AdminAbuseSection.ScopeMenuButton") else at("AdminAbuseSection.ScopeThisButton"))
from = #SENT
click(at("StopEventButton"))
pumps(4)
is("STOP : le boost et l'événement en cours, pas le camion", sentSince(from), "AdminAbuse|nil|nil|Stop|Luck / StartEvent|nil|nil|StopLive|nil")
click(at("ClearButton"))
is("CLEAR", find(luck, "Selected").Visible, false)
click(disco)
from = #SENT
click(at("StopEventButton"))
pumps(4)
is("STOP d'un thème : ses boosts en cours aussi", sentSince(from), "AdminAbuse|nil|nil|Stop|Theme / AdminAbuse|nil|nil|Stop|Speed")
click(at("SelectAllButton"))
local all = true
for _, copy in copies(at("EventList")) do
	all = all and find(copy, "Selected").Visible
end
is("SELECT ALL", all, true)
click(at("ClearButton"))

-- En cours : un STOP chacun, STOP ALL
if PHONE then
	click(at("LiveMenuButton"))
	is("volet « en cours » ouvert", at("LiveMenu").Visible, true)
end
local running = copies(at("RunningList"))
is("en cours : thème, deux boosts, événement", #running, 4)
is("en cours : nom", find(running[2], "EntryName").Text, "×3 LUCK")
is("en cours : temps", find(running[2], "StateLabel").Text, "RUNNING 5:12")
click(find(running[2], "StopButton"))
is("STOP d'un boost", last(SENT), "AdminAbuse|nil|nil|Stop|Luck")
click(find(running[4], "StopButton"))
is("STOP d'un événement live", last(SENT), "StartEvent|nil|nil|StopLive|nil")
click(at("StopAllButton"))
is("STOP ALL", last(SENT), "AdminAbuse|nil|nil|StopAll|nil")

-- Annonce : toujours confirmée
at("AnnounceBox").Text = "Hello <b>all"
at("SecondsBox").Text = "8"
click(at("SendAllButton"))
is("annonce : rien avant YES", #ANNOUNCES, 0)
is("annonce : texte montré", at("DialogText").Text, "Send this announcement for 8 s?\nHello <b>all")
is("annonce : portée montrée", at("DialogTitle").Text, "THIS SERVER")
is("annonce : balises pas interprétées", at("DialogText").RichText, false)
click(at("DialogYesButton"))
is("annonce, ce serveur", #ANNOUNCES == 1 and `{ANNOUNCES[1][1]}|{ANNOUNCES[1][2]}|{ANNOUNCES[1][3]}`, "Hello <b>all|8|true")
click(at("DialogYesButton"))
is("annonce : une seule fois", #ANNOUNCES, 1)
click(at("AnnounceSection.ScopeAllButton"))
click(at("SendAllButton"))
is("annonce : ALL SERVERS montré", at("DialogTitle").Text, "ALL SERVERS")
click(at("DialogYesButton"))
is("annonce, tous les serveurs", #ANNOUNCES == 2 and `{ANNOUNCES[2][1]}|{ANNOUNCES[2][2]}|{ANNOUNCES[2][3]}`, "Hello <b>all|8|nil")
is("portée de l'annonce à part de celle des événements", if PHONE then at("AdminAbuseSection.ScopeMenuButton.Label").Text else at("AdminAbuseSection.ScopeThisButton.Selected").Visible, if PHONE then "SCOPE: THIS SERVER" else true)
click(at("ClearAnnounceButton"))
is("annonce retirée", CLEARS, 1)

-- Sondage, courrier, journal
click(copies(at("PollDurationList"))[2])
at("PollQuestionBox").Text, at("AnswerBox1").Text, at("AnswerBox2").Text = "Best zone?", "Pirates", "Space"
click(at("LaunchPollButton"))
is("sondage", table.concat(POLLS[#POLLS], "|"), "60|Best zone?|Pirates|Space||")
click(at("EndPollButton"))
is("fin du sondage", PANEL[#PANEL].tab .. "|" .. tostring(PANEL[#PANEL].a), "Poll|end")
DECODE.mail = { Days = { "2026-12-14", "2026-12-15" }, Day = "2026-12-15", Count = 1, Entries = { { uid = 2, t = 1000, zone = 2, text = "Love it" } } }
NET.Client.AdminPanelData:Fire("Mail", "mail")
local days = copies(at("DayList"))
is("jour écrit dans DayButton.Label", find(days[1], "DayButton.Label").Text, "14/12")
is("jour pas écrit deux fois", find(days[1], "DayButton").Text, "")
is("message", find(copies(at("MailList"))[1], "MessageText").Text, "Love it")
click(find(days[1], "DayButton"))
is("autre jour demandé", PANEL[#PANEL].a, "2026-12-14")
DECODE.log = { Entries = { { t = 1000, by = "Admin", cmd = "GiveCash", ok = true, job = "a", env = "DEV" } } }
NET.Client.AdminPanelData:Fire("Log", "log")
is("journal", find(copies(at("LogList"))[1], "Action").Text, "GiveCash")

-- Joueurs : recherche, choix
if PHONE then
	click(at("PlayerMenuButton"))
	is("volet des joueurs ouvert, l'autre fermé", at("PlayerMenu").Visible and not at("LiveMenu").Visible, true)
end
local players = copies(at("PlayerList"))
is("deux joueurs", #players, 2)
is("nom affiché et pseudo", find(players[2], "EntryName").Text .. "|" .. find(players[2], "UserLabel").Text, "Bobby|@Bob")
is("tête du joueur", find(players[2], "Avatar").Image, "rbxthumb://2")
at("PlayerSearchBox").Text = "bOBb"
players = copies(at("PlayerList"))
is("recherche sur le nom affiché", #players == 1 and find(players[1], "EntryName").Text, "Bobby")
click(players[1])
at("PlayerSearchBox").Text = ""
players = copies(at("PlayerList"))
is("Bob choisi", find(players[2], "Selected").Visible and not find(players[1], "Selected").Visible, true)
if PHONE then
	is("choisir ferme le volet", at("PlayerMenu").Visible, false)
	is("cible dans l'en-tête", at("TargetChipLabel").Text, "Target: Bobby (@Bob)")
end
click(at("GiveCashButton"))
is("don à Bob", last(SENT), "GiveCash|Bob|1500000|nil|nil")

-- RESET
click(find(copies(at("ResetList"))[1], "ResetItemButton"))
at("ConfirmBox").Text = "RESET"
click(at("ConfirmButton"))
is("ResetStat de Bob", last(SENT), "ResetStat|Bob|nil|Cash|RESET")
click(at("ResetProfileButton"))
from = #SENT
click(at("ConfirmButton"))
is("profil : rien sans le mot", sentSince(from), "")
at("ConfirmBox").Text = "RESET"
click(at("ConfirmButton"))
is("ResetProfile de Bob", last(SENT), "ResetProfile|Bob|nil|RESET|Bob")

-- Rien de construit : seules les copies de Template sont neuves
local built = {}
for _, d in gui:GetDescendants() do
	local n, copy = d, before[d] == true
	while not copy and n ~= nil and n ~= gui do
		copy = string.match(n.Name, "^Entry_%d+$") ~= nil or string.match(n.Name, "^Running_%d+$") ~= nil
		n = n.Parent
	end
	if not copy then
		table.insert(built, d:GetFullName())
	end
end
is("rien de construit dans l'écran", table.concat(built, ", "), "")

-- Fermeture : le bouton, et un autre menu ou la manette (Motion.SetCloser)
at("AnnounceBox").Text = "Bye"
click(at("SendAllButton"))
click(at("CloseButton"))
is("CloseButton ferme", gui.Enabled, false)
is("la confirmation part avec", at("ConfirmDialog").Visible, false)
click(hudButton)
is("rouvert, même écran", gui.Enabled, true)
is("pas de liste en double", #copies(at("EventList")), 14)
CLOSERS[gui]()
is("fermé par SetCloser", gui.Enabled, false)
print(`banc adminv16 {N} : {CHECKS()}`)
