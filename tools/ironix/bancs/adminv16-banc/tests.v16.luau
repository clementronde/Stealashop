-- Parties P (ordinateur) et T (téléphone, PHONE = true) : le vrai AdminController ouvre la v16 ; chaque commande envoie le même
-- remote et les mêmes arguments que le panneau d'aujourd'hui (attentes en littéraux, celles du banc adminf2r).
local N = if PHONE then "T" else "P"
KIND = if PHONE then "Phone" else "Pc"
cache[module("ItemWeight", SharedF)] = { Roll = function() return 7.5 end }
cache[module("Items", ConfigF)] = { ById = { HotDog = { Rarity = "Rare", Zone = 2 }, Burger = { Rarity = "Secret" } } }
cache[module("Rarities", ConfigF)] = { ById = { Rare = { DisplayName = "Rare" }, Secret = { DisplayName = "Secret" } } }
Random = { new = function() return {} end }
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
local function asked() -- demandes des titres de la semaine
	local count = 0
	for _, query in PANEL do
		count += if query.tab == "Titles" and query.a == nil then 1 else 0
	end
	return count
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
is("écran du relevé complet : aucun avertissement", table.concat(WARNS, " | "), "")
local absent = {}
for _, screen in req(ContractF.UI).Screens do
	for _, element in if screen.Name == gui.Name then screen.Elements else {} do
		local found = req(ContractF.Find).path(STARTER:FindFirstChild(gui.Name), element.Path)
		if found == nil or (element.Class ~= nil and not found:IsA(element.Class)) then
			table.insert(absent, element.Path)
		end
	end
end
is("tout le contrat de cet écran est dans le relevé, bonnes classes", table.concat(absent, ", "), "")
is("fenêtre du groupe des menus", gui:GetAttribute("ScreenGroup"), "Menu")
is("confirmation cachée", at("ConfirmDialog").Visible, false)
is("voile caché", at("ConfirmScrim").Visible, false)
is("environnement", at("EnvChip").Text, "DEV")

-- Étiquette d'exemple sans nom à elle : sa place dans le relevé
local function free(pc, phone)
	return at(if PHONE then phone else pc)
end
if not PHONE then
	is("rien de choisi", at("GiveSection.Label_10").Text, "Nothing selected")
end
is("annonce vide : aperçu vide", free("AnnounceSection.Label_7", "AnnounceSection.Label").Text, "")
is("cible sans titre", free("TitlesSection.Label_3", "TitlesSection.Label").Text, "Admin has: no title")

-- Marge du haut des listes : une part de la hauteur visible (250 px), pas de toute la hauteur défilante
local top = at("ChoiceList.UIPadding").PaddingTop
is("marge des listes en pixels", `{top.Scale} {top.Offset}`, if PHONE then "0 9" else "0 6")
at("ChoiceList").AbsoluteSize = { X = 1600, Y = 500 }
is("marge suivie quand la fenêtre change", at("ChoiceList.UIPadding").PaddingTop.Offset, if PHONE then 17 else 12)

-- Onglets
local target = if PHONE then "" else ",TargetSection"
is("première page", shownIn(gui), "ForceSection,GiveSection" .. target)
is("AbuseTab, choisi dans la pose, ne l'est plus", at("Tabs.AbuseTab.Selected").Visible, false)
is("TESTER, choisi dans la pose, ne l'est plus", at("TitleTesterButton.Selected").Visible, false)
is("aucun exemple visible à l'ouverture", samples(gui), "")
for tab, page in {
	AbuseTab = "AdminAbuseSection", AnnounceTab = "AnnounceSection", PollsTab = "PollsSection", MailTab = "MailSection",
	LogTab = "LogSection", GiveTab = "ForceSection,GiveSection" .. target, ResetTab = "DangerSection" .. target,
	StatsTab = "PlayerSubTabs,StatsSection" .. target, -- une seule section
} do
	click(at(`Tabs.{tab}`))
	is(`page de {tab}`, shownIn(gui), page)
	is(`{tab} marqué`, at(`Tabs.{tab}.Selected`).Visible, true)
	pump()
	is(`{tab} : aucun exemple visible`, samples(gui), "")
	if PHONE then
		is(`{tab} : titre de l'en-tête`, at("Header.Title").Text, string.upper(({ StatsTab = "Player", AbuseTab = "Events", MailTab = "Feedback" })[tab] or string.gsub(tab, "Tab", "")))
		local wanted = tab == "GiveTab" or tab == "StatsTab" or tab == "ResetTab"
		is(`{tab} : joueur ou « en cours » dans l'en-tête`, at("PlayerMenuButton").Visible == wanted and at("LiveMenuButton").Visible ~= wanted, true)
	end
end
-- Page Player : une section à la fois, sur les deux écrans
click(at("Tabs.StatsTab"))
for sub, page in { SubTeleportButton = "TeleportSection", SubTitlesButton = "TitlesSection", SubBaseButton = "BaseSection", SubMoneyButton = "StatsSection" } do
	click(at(sub))
	local shown = { page, "PlayerSubTabs", if PHONE then nil else "TargetSection" }
	table.sort(shown)
	is(`sous-onglet {sub} : sa section seule`, shownIn(gui), table.concat(shown, ","))
	local lit = {}
	for _, name in { "SubMoneyButton", "SubTeleportButton", "SubTitlesButton", "SubBaseButton" } do
		if at(`{name}.Selected`).Visible then
			table.insert(lit, name)
		end
	end
	is(`{sub} seul marqué`, table.concat(lit, ","), sub)
	pump()
	is(`{sub} : aucun exemple visible`, samples(gui), "")
end
click(at("SubTitlesButton"))
click(at("Tabs.GiveTab"))
is("sous-onglets cachés hors de Player", at("PlayerSubTabs").Visible or at("TitlesSection").Visible, false)
click(at("Tabs.StatsTab"))
is("retour sur Player : la même section", at("TitlesSection").Visible and not at("StatsSection").Visible, true)
click(at("SubMoneyButton"))

-- Titres de la semaine : redemandés à chaque ouverture de Titles (ordinateur) ou de PlayerMenu (téléphone)
local weekly = if PHONE then at("PlayerMenu.WeeklyPanel.WeeklyList") else at("TitlesSection.WeeklyList")
local count = asked()
local function openWeekly()
	click(at(if PHONE then "PlayerMenuButton" else "SubTitlesButton"))
end
openWeekly()
is("titres de la semaine redemandés", asked() - count, 1)
DECODE.titles = { Entries = {
	{ Id = "Fastest", Label = "FASTEST", UserId = 2, Value = "12K", AwardedTo = 0 },
	{ Id = "Richest", Label = "RICHEST", UserId = 7, Value = "$3M", AwardedTo = 7 },
	{ Id = "Thief", Label = "TOP THIEF", UserId = 0, Value = "-", AwardedTo = 0 },
} }
NET.Client.AdminPanelData:Fire("Titles", "titles")
local rows = copies(weekly)
is("trois lignes, modèle caché", #rows == 3 and find(weekly, "Template").Visible, false)
is("ligne : titre, premier, valeur, tête", `{find(rows[1], "EntryName").Text}|{find(rows[1], "HolderLabel").Text}|{find(rows[1], "ValueLabel").Text}|{find(rows[1], "Avatar").Image}`, "FASTEST|user2|12K|rbxthumb://2")
is("AWARD : montré, sauf titre déjà donné ou sans premier", `{find(rows[1], "AwardButton").Visible} {find(rows[2], "AwardButton").Visible} {find(rows[3], "AwardButton").Visible}`, "true false false")
click(find(rows[1], "AwardButton"))
is("AWARD : la commande d'aujourd'hui", `{PANEL[#PANEL].tab}|{PANEL[#PANEL].a}|{PANEL[#PANEL].b}`, "Titles|Fastest|2")
if PHONE then
	click(at("PlayerMenuButton"))
	count = asked()
	click(at("SubTitlesButton"))
	is("téléphone : Titles ne montre pas la liste, rien demandé", asked(), count)
else
	click(at("CloseButton"))
	click(hudButton)
	is("rouvert sur Titles : redemandés", asked() - count, 2)
end
click(at("SubMoneyButton"))
count = asked()
openWeekly()
is("rouvert : redemandés encore", asked() - count, 1)
if PHONE then
	click(at("PlayerMenuButton"))
	is("volet refermé : rien de plus", asked() - count, 1)
end
click(at("Tabs.MailTab"))
is("MAIL demandé", PANEL[#PANEL].tab, "Mail")
click(at("Tabs.LogTab"))
is("LOG demandé", PANEL[#PANEL].tab, "Log")
click(at("Tabs.PollsTab"))
is("POLL demandé", PANEL[#PANEL].tab, "Poll")

-- GIVE
click(at("Tabs.GiveTab"))
is("Mega montré", at("MegaKindButton").Visible, true)
is("nom de la cible sur GIVE", at("GiveButton.Label").Text, "Give to Admin")
is("nom de la cible sur GIVE TITLE", at("GiveTitleButton.Label").Text, if PHONE then "Give title" else "Give title to Admin")
is("sans mutation : le texte de l'écran", at("MutationButton.Label").Text, if PHONE then "No mutation" else "None")
if PHONE then
	local row = at("GiveSection.KindRow")
	is("sortes cachées", row.Visible, false)
	is("sorte écrite sur le menu", at("KindMenuButton.Label").Text, "Items")
	click(at("KindMenuButton"))
	is("sortes montrées", row.Visible, true)
	click(at("KindMenuButton"))
	is("sortes recachées", row.Visible, false)
	click(at("KindMenuButton"))
end
is("couleur d'un Rare", colors(copies(at("ChoiceList"))[1]), "#184678 #59a3f3>#2a7ed8")
is("couleur d'un Secret", colors(copies(at("ChoiceList"))[2]), "#701316 #e65155>#ca2227")
click(copies(at("ChoiceList"))[1])
is("une carte de GIVE choisit, rien ne part", #SENT, 0)
click(at("GiveButton"))
is("GiveItem, une seule fois", sentSince(0), "GiveItem|nil|nil|HotDog|nil")
local function choice(label, want)
	if not PHONE then
		is(label, at("GiveSection.Label_10").Text, want)
	end
end
choice("choix écrit", "Selected: Hot Dog (Rare, Zone 2)")
click(copies(at("ChoiceList"))[2])
choice("choix d'un Secret : sans zone", "Selected: Burger (Secret)")
click(copies(at("ChoiceList"))[1])
click(at("MutationButton"))
is("mutation écrite", at("MutationButton.Label").Text, "Gold")
click(at("GiveButton"))
is("GiveItem avec mutation", last(SENT), "GiveItem|nil|nil|HotDog|Gold")
local boxFrom = #SENT
click(at("ForceButton"))
is("prochain colis, poids au hasard, rien donné au passage", sentSince(boxFrom), "ForceNextUnbox|nil|7.5|HotDog|Gold")
-- Point 8 du 26/12 : un second appui annule, tant que le serveur garde le choix (attribut AdminNextBox)
LOCAL:SetAttribute("AdminNextBox", true)
NET.Client.AdminResult:Fire("ForceNextUnbox", true, "Next box: Hot Dog 7.5 kg")
is("dit comment annuler", at("StatusLabel").Text, "Next box: Hot Dog 7.5 kg · press again to cancel")
click(at("ForceButton"))
is("second appui : annulé", last(SENT), "ForceNextUnbox|nil|nil|Clear|nil")
LOCAL:SetAttribute("AdminNextBox", nil)
NET.Client.AdminResult:Fire("ForceNextUnbox", true, "Next box: normal draw")
is("annulé : la réponse seule", at("StatusLabel").Text, "Next box: normal draw")
click(at("ForceButton"))
is("troisième appui : choisi de nouveau", last(SENT), "ForceNextUnbox|nil|7.5|HotDog|Gold")
click(at("ForceButton"))
is("colis déjà ouvert (attribut parti) : choisi de nouveau, pas annulé", last(SENT), "ForceNextUnbox|nil|7.5|HotDog|Gold")
LOCAL:SetAttribute("AdminNextBox", true)
click(copies(at("ChoiceList"))[2])
click(at("ForceButton"))
is("autre objet : il remplace", last(SENT), "ForceNextUnbox|nil|7.5|Burger|Gold")
NET.Client.AdminResult:Fire("ForceNextUnbox", false, "Unknown item.")
click(at("ForceButton"))
is("refusé par le serveur : le même appui redemande", last(SENT), "ForceNextUnbox|nil|7.5|Burger|Gold")
LOCAL:SetAttribute("AdminNextBox", nil)
click(copies(at("ChoiceList"))[1])
if not PHONE then
	at("WeightBox").Text = "10K"
	click(at("ForceButton"))
	is("prochain colis, poids tapé", last(SENT), "ForceNextUnbox|nil|10000|HotDog|Gold")
end
at("GiveSection.SearchBox").Text = "burg"
is("recherche d'un objet", #copies(at("ChoiceList")), 1)
at("GiveSection.SearchBox").Text = ""
click(at("BoxKindButton"))
choice("autre sorte : rien de choisi", "Nothing selected")
if PHONE then
	is("une sorte choisie referme le volet", at("GiveSection.KindRow").Visible, false)
	is("Boxes écrit sur le menu", at("KindMenuButton.Label").Text, "Boxes")
end
is("couleur d'un colis Rare", colors(copies(at("ChoiceList"))[1]), "#184678 #59a3f3>#2a7ed8")
click(copies(at("ChoiceList"))[1])
click(at("GiveButton"))
is("GiveBox", last(SENT), "GiveBox|nil|nil|Rare|nil")
choice("choix sans rareté ni zone", "Selected: Rare")
click(at("TrailKindButton"))
is("trail : sans rareté, gris", colors(copies(at("ChoiceList"))[1]), "#343948 #858ea5>#5d6781")
click(copies(at("ChoiceList"))[1])
click(at("GiveButton"))
is("GiveTrail", last(SENT), "GiveTrail|nil|nil|Spark|nil")
click(at("GamepassKindButton"))
click(copies(at("ChoiceList"))[1])
click(at("GiveButton"))
is("GiveGamepass", last(SENT), "GiveGamepass|nil|nil|VIP|nil")

-- Player
is("argent de la cible", at("CashRow.NowLabel").Text, "Now: $1.2M")
is("vitesse de la cible", at("SpeedRow.NowLabel").Text, "Now: 3.4K")
at("CashBox").Text = "1.5M"
click(at("GiveCashButton"))
is("GiveCash", last(SENT), "GiveCash|nil|1500000|nil|nil")
at("SpeedBox").Text = "10K"
click(at("GiveSpeedButton"))
is("GiveSpeed", last(SENT), "GiveSpeed|nil|10000|nil|nil")
is("couleur de la zone safe", colors(copies(at("ZoneList"))[1]), "#343948 #858ea5>#5d6781")
is("couleur de la zone 1", colors(copies(at("ZoneList"))[2]), "#643310 #d4854c>#b55c1c")
click(copies(at("ZoneList"))[2])
is("Teleport", last(SENT), "Teleport|nil|1|nil|nil")
click(at("TitleOgButton"))
is("OG marqué, pas TESTER", at("TitleOgButton.Selected").Visible and not at("TitleTesterButton.Selected").Visible, true)
click(at("GiveTitleButton"))
is("GiveTitle", last(SENT), "GiveTitle|nil|nil|OG|nil")
click(at("RemoveTitleButton"))
is("titre retiré", last(SENT), "GiveTitle|nil|nil|Clear|nil")
click(at("TreadmillPlusButton"))
is("tapis +", last(SENT), "SetTreadmill|nil|8|nil|nil")
click(at("TreadmillMinusButton"))
is("tapis −", last(SENT), "SetTreadmill|nil|6|nil|nil")
is("niveau : le texte de l'écran, le vrai nombre", at("TreadmillLevelLabel").Text, "Level 7")

-- Events : la liste
local events = copies(at("EventList"))
is("thèmes, boosts et événements, sans « Stop live »", #events, 17)
is("premier : un thème", events[1]:GetAttribute("EntryId"), "Theme:Cloverfall")
local luck, truck, sale, disco = event(gui, "Boost:Luck"), event(gui, "Event:Truck"), event(gui, "Event:SaleNight"), event(gui, "Theme:Disco")
is("nom d'un boost", find(luck, "EntryName").Text, "LUCK")
is("icône connue", find(luck, "RowIcon").Image, "rbxassetid://115034674544322")
is("icône inconnue : vide", find(truck, "RowIcon").Image, "")
is("icône de CLOVERFALL : celle du modèle", find(events[1], "RowIcon").Image, "modele")
is("couleur de CLOVERFALL", colors(events[1]), "#1e6b2e #63de7d>#36c153")
is("couleur de DISCO", colors(disco), "#74256b #ed6ede>#d143c1")
is("couleur du boost LUCK", colors(luck), "#3c6618 #94d65a>#6db82c")
is("couleur du camion", colors(truck), "#1a4680 #5da3ff>#307ee6")
is("SALE NIGHT, pas dessiné : gris", colors(sale), "#343948 #858ea5>#5d6781")
is("le modèle garde la sienne", colors(at("EventList.Template")), "modele modele")
is("au repos : pas de texte", find(luck, "StateLabel").Text .. find(luck, "ActionLabel").Text, "")
is("« en cours » : aucun", if PHONE then at("LiveMenuButton.Label").Text else "Live: 0", "Live: 0")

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
	is("nombre choisi sur CLEAR", at("ClearButton.Label").Text, "Clear (3)")
	is("puissance écrite", at("PowerMenuButton.Label").Text, "Boost x2")
	click(at("PowerMenuButton"))
	is("puissance suivante", at("PowerMenuButton.Label").Text, "Boost x3")
	is("portée écrite", at("ScopeMenuButton.Label").Text, "To: this server")
else
	is("raccourci", find(copies(at("FactorList"))[1], "EntryName").Text, "x2")
	click(copies(at("FactorList"))[2])
	is("×3 marqué", find(copies(at("FactorList"))[2], "Selected").Visible, true)
	is("THIS SERVER marqué, l'habillage de la pose", at("ScopeThisButton.Fill_4").Visible, true)
	is("ALL SERVERS au repos", at("ScopeAllButton"):GetAttribute("Selected"), false)
end
click(at("LaunchEventButton"))
is("ce serveur : pas de confirmation", at("ConfirmDialog").Visible, false)
click(at("LaunchEventButton"))
is("second LAUNCH pendant l'envoi : refusé", string.sub(at("StatusLabel").Text, 1, 15), "Still launching")
pumps(4)
is("trois commandes, le thème d'abord", sentSince(from), "AdminAbuseHere|nil|nil|Theme:Disco|10 / AdminAbuseHere|nil|3|Luck|10 / StartEvent|nil|nil|Truck|nil")
is("envoyé : le choix est vidé", find(luck, "Selected").Visible or find(truck, "Selected").Visible or find(disco, "Selected").Visible, false)
from = #SENT
click(at("LaunchEventButton"))
pumps(2)
is("START de nouveau : rien ne repart", sentSince(from), "")
is("et le dit", at("StatusLabel").Text, "Pick one or more events first.")
NET.Client.AdminResult:Fire("AdminAbuseHere", true, "Disco started")
NET.Client.AdminResult:Fire("AdminAbuseHere", false, "Bad boost")
NET.Client.AdminResult:Fire("StartEvent", true, "Truck sent")
is("réponses réunies, le refus reste lisible", at("StatusLabel").Text, "2 of 3 done · Bad boost")
NET.Client.AdminResult:Fire("Teleport", true, "Teleported")
is("réponse d'une autre commande : seule", at("StatusLabel").Text, "Teleported")

-- Durée vide : 15 min pour un boost, celle du thème pour un thème
at("MinutesBox").Text = ""
click(luck)
click(disco)
from = #SENT
click(at("LaunchEventButton"))
pumps(3)
is("durées par défaut", sentSince(from), "AdminAbuseHere|nil|nil|Theme:Disco|nil / AdminAbuseHere|nil|3|Luck|15")
click(luck)
click(disco)
at("MinutesBox").Text = "abc"
from = #SENT
click(at("LaunchEventButton"))
pumps(2)
is("durée illisible : rien ne part", sentSince(from), "")
is("rien parti : le choix reste", find(luck, "Selected").Visible and find(disco, "Selected").Visible, true)
at("MinutesBox").Text = "10"
if not PHONE then
	at("FactorBox").Text = "2.5"
	is("puissance tapée : raccourcis éteints", find(copies(at("FactorList"))[2], "Selected").Visible, false)
	click(at("LaunchEventButton"))
	pumps(3)
	is("puissance tapée", last(SENT), "AdminAbuseHere|nil|2.5|Luck|10")
	click(luck)
	at("FactorBox").Text = "1"
	from = #SENT
	click(at("LaunchEventButton"))
	pumps(3)
	is("×1 refusé", sentSince(from), "")
	at("FactorBox").Text = ""
end

-- Tous les serveurs : confirmation, puis les événements espacés du délai du serveur (10 s)
click(at("ClearButton"))
click(luck)
click(truck)
click(sale)
click(if PHONE then at("ScopeMenuButton") else at("ScopeAllButton"))
if PHONE then
	is("portée écrite : tous", at("ScopeMenuButton.Label").Text, "To: all servers")
else
	is("ALL SERVERS prend l'habillage du choix", at("ScopeAllButton.Fill_4").Visible, true)
	is("THIS SERVER le perd", at("ScopeThisButton.Fill_4").Visible, false)
end
from = #SENT
click(at("LaunchEventButton"))
is("tous les serveurs : confirmation", at("ConfirmDialog").Visible and at("ConfirmScrim").Visible, true)
is("texte de la confirmation", at("DialogText").Text, "Launch on ALL servers: LUCK, Truck, SALE NIGHT?")
is("rien avant YES", sentSince(from), "")
click(at("DialogNoButton"))
is("NO ferme", at("ConfirmDialog").Visible or at("ConfirmScrim").Visible, false)
click(at("DialogYesButton"))
is("rien après NO", sentSince(from), "")
is("NO : le choix reste", find(luck, "Selected").Visible, true)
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
is("YES : le choix est vidé", find(luck, "Selected").Visible or find(truck, "Selected").Visible or find(sale, "Selected").Visible, false)
CLOCK += 100
click(luck)
click(truck)
click(sale)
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
is("temps d'un boost en cours", find(luck, "StateLabel").Text, "Live 5:12")
is("temps d'un événement live", find(sale, "StateLabel").Text, "Live 1:00")
is("« en cours » : quatre", if PHONE then at("LiveMenuButton.Label").Text else "Live: 4", "Live: 4")
click(if PHONE then at("ScopeMenuButton") else at("ScopeThisButton"))
from = #SENT
click(luck)
click(truck)
click(sale)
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
if not PHONE then -- le téléphone n'a pas ce bouton
	click(sale)
	click(at("SelectAllButton"))
	local all, others = 0, 0
	for _, copy in copies(at("EventList")) do
		if string.find(copy:GetAttribute("EntryId"), "^Event:") then
			others += if find(copy, "Selected").Visible then 1 else 0
		elseif find(copy, "Selected").Visible then
			all += 1
		end
	end
	is("SELECT ALL : les dix thèmes et boosts, aucun événement", `{all} {others}`, "10 0")
end
click(at("ClearButton"))
if PHONE then
	is("CLEAR sans nombre", at("ClearButton.Label").Text, "Clear")
end

-- En cours : un STOP chacun, STOP ALL
if PHONE then
	click(at("LiveMenuButton"))
	is("volet « en cours » ouvert", at("LiveMenu").Visible, true)
end
local running = copies(at("RunningList"))
is("en cours : thème, deux boosts, événement", #running, 4)
is("en cours : nom", find(running[2], "EntryName").Text, "×3 LUCK")
is("en cours : temps", find(running[2], "StateLabel").Text, "RUNNING 5:12")
is("en cours : icône de LUCK", find(running[2], "Icon").Image, "rbxassetid://115034674544322")
is("en cours : DISCO n'a pas l'icône de CLOVERFALL", find(running[1], "Icon").Image, "")
Workspace:SetAttribute("AdminAbuseTheme", "Cloverfall")
pump()
is("en cours : CLOVERFALL garde la sienne", find(copies(at("RunningList"))[1], "Icon").Image, "modele")
click(find(running[2], "StopButton"))
is("STOP d'un boost", last(SENT), "AdminAbuse|nil|nil|Stop|Luck")
click(find(running[4], "StopButton"))
is("STOP d'un événement live", last(SENT), "StartEvent|nil|nil|StopLive|nil")
from = #SENT
click(at("StopAllButton"))
pumps(3)
is("STOP ALL : boosts et thèmes, puis l'événement live", sentSince(from), "AdminAbuse|nil|nil|StopAll|nil / StartEvent|nil|nil|StopLive|nil")
WORLD = { EventTruck = true, FortuneVault = true }
Workspace:SetAttribute("ArmoredVanState", "Road")
from = #SENT
click(at("StopAllButton"))
pumps(6)
is("STOP ALL : aussi le camion, le fourgon et la Fortune Vault", sentSince(from), "AdminAbuse|nil|nil|StopAll|nil / StartEvent|nil|nil|StopTruck|nil / StartEvent|nil|nil|StopVan|nil / StartEvent|nil|nil|StopFortune|nil / StartEvent|nil|nil|StopLive|nil")
WORLD = {}
Workspace:SetAttribute("ArmoredVanState", nil)
Workspace:SetAttribute("LiveEvent", nil)
Workspace:SetAttribute("TruckPosition", true)
from = #SENT
click(at("StopAllButton"))
pumps(3)
is("STOP ALL : camion annoncé, pas encore posé", sentSince(from), "AdminAbuse|nil|nil|StopAll|nil / StartEvent|nil|nil|StopTruck|nil")
Workspace:SetAttribute("TruckPosition", nil)
from = #SENT
click(at("StopAllButton"))
pumps(3)
is("STOP ALL sans événement : les boosts seulement", sentSince(from), "AdminAbuse|nil|nil|StopAll|nil")

-- Night et Day : l'un ou l'autre ; la nuit est « Live », son STOP fait lever le jour ; cartes que le serveur refuserait, cachées
local night, day, vault = event(gui, "Event:Night"), event(gui, "Event:Day"), event(gui, "Event:Fortune")
is("DEV publié, SkipTo permis : Night et Day montrés, pas Fortune", `{night.Visible} {day.Visible} {vault.Visible} {truck.Visible}`, "true true false true")
click(night)
click(day)
is("Day choisi : Night ne l'est plus", `{find(night, "Selected").Visible} {find(day, "Selected").Visible}`, "false true")
click(night)
is("Night choisi : Day ne l'est plus", `{find(night, "Selected").Visible} {find(day, "Selected").Visible}`, "true false")
from = #SENT
click(at("LaunchEventButton"))
pumps(3)
is("Night seul part", sentSince(from), "StartEvent|nil|nil|Night|nil")
Workspace:SetAttribute("NightPhase", "Night")
Workspace:SetAttribute("NightPhaseEndsAt", 1000222)
pump()
is("la nuit est en cours, avec son temps", find(night, "StateLabel").Text, "Live 3:42")
local nights = copies(at("RunningList"))
is("la nuit dans « en cours »", `{find(nights[#nights], "EntryName").Text} {find(nights[#nights], "StateLabel").Text}`, "NIGHT RUNNING 3:42")
click(find(nights[#nights], "StopButton"))
is("son STOP : le jour", last(SENT), "StartEvent|nil|nil|Day|nil")
click(night)
from = #SENT
click(at("StopEventButton"))
pumps(3)
is("STOP de Night choisi : le jour", sentSince(from), "StartEvent|nil|nil|Day|nil")
from = #SENT
click(at("StopAllButton"))
pumps(3)
is("STOP ALL laisse la nuit", sentSince(from), "AdminAbuse|nil|nil|StopAll|nil")
click(if PHONE then at("ScopeMenuButton") else at("ScopeAllButton"))
is("tous les serveurs : ni Night, ni Day, ni Fortune ; camion et live montrés", `{night.Visible} {day.Visible} {vault.Visible} {truck.Visible} {sale.Visible} {luck.Visible}`, "false false false true true true")
click(if PHONE then at("ScopeMenuButton") else at("ScopeThisButton"))
LOCAL:SetAttribute("AdminOnlineEvents", "Truck,Van")
pump()
is("SkipTo refusé ici (TEST, LAB, PROD) : Night et Day cachés, la nuit pas « Live »", `{night.Visible} {day.Visible} {find(night, "StateLabel").Text} {#copies(at("RunningList"))}`, `false false  {#nights - 1}`)
LOCAL:SetAttribute("AdminOnlineEvents", "Truck,Van,Night,Day")
Workspace:SetAttribute("NightPhase", "Day")
pump()
is("le jour : plus « Live »", find(night, "StateLabel").Text, "")

-- Annonce : portée au choix (ce serveur d'abord), toujours confirmée
click(at("Tabs.AnnounceTab"))
local function scope()
	return `{at("AnnounceSection.ScopeThisButton.Selected").Visible} {at("AnnounceSection.ScopeAllButton.Selected").Visible} {at("SendAllButton.Label").Text}`
end
is("portée au départ : ce serveur, dite par le bouton", scope(), "true false Send to this server")
at("AnnounceBox").Text = "Hello <b>all"
at("SecondsBox").Text = "8"
local preview = free("AnnounceSection.Label_7", "AnnounceSection.Label")
is("aperçu : le texte tapé, balises pas interprétées", preview.Text .. tostring(preview.RichText), "Hello <b>allfalse")
click(at("SendAllButton"))
is("annonce : rien avant YES", #ANNOUNCES, 0)
is("ce serveur : texte montré", `{at("DialogTitle").Text} / {at("DialogText").Text}`, "THIS SERVER / Send to this server for 8 s?\nHello <b>all")
is("annonce : balises pas interprétées", at("DialogText").RichText, false)
click(at("DialogYesButton"))
is("ce serveur : l'annonce y reste", #ANNOUNCES == 1 and `{ANNOUNCES[1][1]}|{ANNOUNCES[1][2]}|{ANNOUNCES[1][3]}`, "Hello <b>all|8|true")
click(at("DialogYesButton"))
is("annonce : une seule fois", #ANNOUNCES, 1)
click(at("AnnounceSection.ScopeAllButton"))
is("tous les serveurs : choix marqué, dit par le bouton", scope(), "false true Send to all servers")
click(at("SendAllButton"))
is("tous les serveurs : rien avant YES", #ANNOUNCES, 1)
is("tous les serveurs : texte montré", `{at("DialogTitle").Text} / {at("DialogText").Text}`, "ALL SERVERS / Send to ALL servers for 8 s?\nHello <b>all")
click(at("DialogNoButton"))
is("tous les serveurs : rien après NO", #ANNOUNCES, 1)
click(at("SendAllButton"))
click(at("DialogYesButton"))
is("tous les serveurs : partie partout", #ANNOUNCES == 2 and `{ANNOUNCES[2][1]}|{ANNOUNCES[2][2]}|{ANNOUNCES[2][3]}`, "Hello <b>all|8|nil")
is("la portée des événements n'a pas bougé", if PHONE then at("ScopeMenuButton.Label").Text else at("AdminAbuseSection.ScopeThisButton"):GetAttribute("Selected"), if PHONE then "To: this server" else true)
click(at("AnnounceSection.ScopeThisButton"))
is("retour à ce serveur", scope(), "true false Send to this server")
is("compteur", string.match(at("AnnounceCount").Text, "^12 / %d+$") ~= nil, true)
click(at("ClearAnnounceButton"))
is("annonce retirée", CLEARS, 1)

-- Sondage, courrier, journal
click(copies(at("PollDurationList"))[2])
at("PollQuestionBox").Text, at("AnswerBox1").Text, at("AnswerBox2").Text = "Best zone?", "Pirates", "Space"
click(at("LaunchPollButton"))
is("sondage", table.concat(POLLS[#POLLS], "|"), "60|Best zone?|Pirates|Space||")
DECODE.poll = { Id = "p1", Answers = { "Pirates", "Space" }, Counts = { 3, 1 }, Total = 4, EndsAt = 1000042 }
NET.Client.PollState:Fire("poll")
is("sondage en cours montré", at("PollLive").Visible, true)
if PHONE then
	is("temps sur le bouton", at("EndPollButton.Label").Text, "End poll (0:42)")
else
	is("temps à côté", at("PollStatus").Text, 'RUNNING<font color="#FFFFFF"> · 4 votes · 0:42 left</font>')
	is("part des votes", find(copies(at("PollResultList"))[1], "PercentLabel").Text, "75% · 3")
end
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
DECODE.log = { Entries = { { t = 1000, by = "Admin", cmd = "GiveCash", ok = true, job = "a", env = "DEV" }, { t = 900, by = "Admin", cmd = "StartEventAll", ok = true, job = "a", env = "DEV" } } }
NET.Client.AdminPanelData:Fire("Log", "log")
click(at("FilterMe"))
is("filtre ME : l'habillage du choix", at("FilterMe.Fill_4").Visible and not at("FilterAll.Fill_4").Visible, true)
click(at("FilterEvents"))
is("filtre EVENTS : un événement lancé sur tous les serveurs aussi", `{#copies(at("LogList"))} {find(copies(at("LogList"))[1], "Action").Text}`, "1 StartEventAll")
click(at("FilterAll"))
is("journal", find(copies(at("LogList"))[1], "Action").Text, "GiveCash")

-- Joueurs : recherche, carte, choix
local players
if PHONE then
	click(at("PlayerMenuButton"))
	is("volet des joueurs ouvert, l'autre fermé", at("PlayerMenu").Visible and not at("LiveMenu").Visible, true)
	local function rect(object, x, y, w, h)
		object.AbsolutePosition, object.AbsoluteSize = Vector2.new(x, y), Vector2.new(w, h)
	end
	rect(at("PlayerMenu.Fill"), 100, 100, 200, 200)
	rect(at("PlayerMenu.WeeklyPanel"), 20, 100, 70, 200)
	rect(at("PlayerMenuButton"), 100, 50, 100, 40)
	local dim = at("PlayerMenu.Dim")
	local function touch(x, y)
		dim.InputBegan:Fire({ UserInputType = Enum.UserInputType.Touch, Position = Vector2.new(x, y) })
	end
	touch(150, 150)
	touch(150, 60)
	touch(40, 150)
	is("un appui dans le volet, sur son bouton ou sur les titres ne le ferme pas", at("PlayerMenu").Visible, true)
	touch(10, 10)
	is("un appui à côté le ferme", at("PlayerMenu").Visible, false)
	click(at("PlayerMenuButton"))
else
	click(at("Tabs.GiveTab"))
	is("ordinateur : recherche montrée avec la liste", at("TargetSection").Visible and at("TargetSection.PlayerSearchBox").Visible, true)
end
players = copies(at("PlayerList"))
is("deux joueurs", #players, 2)
is("soi : nom et pseudo", find(players[1], "NameClip.EntryName").Text .. "|" .. find(players[1], "NameClip.UserLabel").Text, "Admin|@Admin  (you)")
is("Bob : nom et pseudo", find(players[2], "NameClip.EntryName").Text .. "|" .. find(players[2], "NameClip.UserLabel").Text, "Bobby|@Bob")
is("tête du joueur", find(players[2], "Avatar").Image, "rbxthumb://2")
do -- la carte : le modèle tel quel, sauf Text, Image et Selected
	local model, changed = at("PlayerList.Template"):GetDescendants(), {}
	local copy = players[2]:GetDescendants()
	for index, object in model do
		local other = copy[index]
		for key, value in rawget(object, "props") do
			local free = key == "Text" or key == "Image" or (key == "Visible" and object.Name == "Selected")
			if not free and rawget(other, "props")[key] ~= value then
				table.insert(changed, `{object.Name}.{key}`)
			end
		end
		for key in rawget(other, "props") do
			if rawget(object, "props")[key] == nil then
				table.insert(changed, `{object.Name}.{key} ajouté`)
			end
		end
	end
	is("carte : seuls Text, Image et Selected écrits", `{#copy == #model} {table.concat(changed, ", ")}`, "true ")
end
local searchBox = at("PlayerSearchBox")
local function search(text)
	searchBox.Text = text
	local names = {}
	for _, copy in copies(at("PlayerList")) do
		table.insert(names, find(copy, "EntryName").Text)
	end
	return table.concat(names, ",")
end
is("recherche sur le nom affiché", search("bOBb"), "Bobby")
is("recherche sur le @pseudo", search("@bob"), "Bobby")
is("recherche sur le pseudo sans @", search("admin"), "Admin")
is("personne", search("zzz"), "")
is("recherche vidée : tous", search(""), "Admin,Bobby")
players = copies(at("PlayerList"))
click(players[2])
players = copies(at("PlayerList"))
is("Bob choisi", find(players[2], "Selected").Visible and not find(players[1], "Selected").Visible, true)
is("Bob sur GIVE", at("GiveButton.Label").Text, "Give to Bobby")
local title = free("TitlesSection.Label_3", "TitlesSection.Label")
is("Bob sans titre", title.Text, "Bobby has: no title")
BOB:SetAttribute("AdminGivenTitle", "OG")
pump()
is("Bob : titre donné par un admin", title.Text, "Bobby has: OG")
BOB:SetAttribute("PlayerTitle", "Tester")
pump()
is("Bob : titre porté", title.Text, "Bobby has: TESTER")
if PHONE then
	is("choisir ferme le volet", at("PlayerMenu").Visible, false)
	is("Bob dans l'en-tête", at("TargetChipLabel").Text .. at("PlayerMenuButton.Avatar").Image, "Bobbyrbxthumb://2")
end
click(at("GiveCashButton"))
is("don à Bob", last(SENT), "GiveCash|Bob|1500000|nil|nil")

-- RESET
click(find(copies(at("ResetList"))[1], "ResetItemButton"))
at("ConfirmBox").Text = "RESET"
click(at("ConfirmButton"))
is("ResetStat de Bob", last(SENT), "ResetStat|Bob|nil|Cash|RESET")
click(at("ResetProfileButton"))
is("confirmation du RESET au nom de Bob", string.find(at("ConfirmText").Text, "Reset WHOLE PROFILE of Bob?", 1, true), 1)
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
is("pas de liste en double", #copies(at("EventList")), 17)
CLOSERS[gui]()
is("fermé par SetCloser", gui.Enabled, false)

-- MEGA : ses cartes dans GIVE, pour la cible (Bob), avec les commandes d'aujourd'hui
click(hudButton)
click(at("Tabs.GiveTab"))
local mega = at("GiveSection.TargetBoostSection")
local function kinds()
	local lit = {}
	for _, button in at("GiveSection.KindRow"):GetDescendants() do
		if button:IsA("GuiButton") and find(button, "Selected").Visible then
			table.insert(lit, button.Name)
		end
	end
	return table.concat(lit, ",") .. if PHONE then "|" .. at("KindMenuButton.Label").Text else ""
end
local function menu(text)
	return if PHONE then "|" .. text else ""
end
is("Mega fermé d'abord", mega.Visible, false)
is("sorte choisie : Passes", kinds(), "GamepassKindButton" .. menu("Passes"))
if PHONE then
	click(at("KindMenuButton"))
end
click(at("MegaKindButton"))
is("MEGA : ses cartes, dans la v16", mega.Visible and gui.Enabled and not PLAYER_GUI:FindFirstChild("UI_Admin").Enabled, true)
is("MEGA : seul choisi, écrit sur le menu du téléphone", kinds(), "MegaKindButton" .. menu("Mega"))
if PHONE then
	is("MEGA : volet des sortes refermé", at("GiveSection.KindRow").Visible, false)
end
at("GiveSection.SearchBox").Text = "v"
is("MEGA reste choisi quand la liste est relue", kinds(), "MegaKindButton" .. menu("Mega"))
at("GiveSection.SearchBox").Text = ""
at("MegaLuckBox").Text = "x250"
click(at("MegaLuckButton"))
is("MEGA LUCK à Bob", last(SENT), "MegaLuck|Bob|250|nil|nil")
at("MegaLuckBox").Text = "abc"
from = #SENT
click(at("MegaLuckButton"))
is("MEGA LUCK illisible : rien ne part", sentSince(from), "")
at("MegaLockBox").Text = "10"
click(at("MegaLockButton"))
is("MEGA LOCK à Bob", last(SENT), "MegaLock|Bob|nil|10|nil")
click(at("MegaForceButton"))
is("MEGA FORCE sans durée : celle du serveur", last(SENT), "MegaForce|Bob|nil|nil|nil")
from = #SENT
click(at("ClearBoostsButton"))
is("CLEAR BOOSTS : les trois", sentSince(from), "MegaLuck|Bob|nil|Clear|nil / MegaLock|Bob|nil|Clear|nil / MegaForce|Bob|nil|Clear|nil")
pump()
is("état : aucun boost, le titre donné", at("BoostStatus").Text, 'ACTIVE ON<font color="#FFFFFF"> Bob\nLUCK off · LOCK off · FORCE off · TITLE OG</font>')
BOB:SetAttribute("AdminMegaLuck", 250)
BOB:SetAttribute("AdminMegaLockEndsAt", 1000599)
pump()
is("état : boosts de Bob", at("BoostStatus").Text, 'ACTIVE ON<font color="#FFFFFF"> Bob\nLUCK ×250 · LOCK 9:59 · FORCE off · TITLE OG</font>')
is("MEGA : aucun exemple visible", samples(gui), "")
click(at("GamepassKindButton"))
is("même sorte qu'avant : MEGA fermé, sorte réécrite", tostring(mega.Visible) .. kinds(), "falseGamepassKindButton" .. menu("Passes"))
click(at("MegaKindButton"))
click(at("ItemKindButton"))
is("autre sorte : MEGA fermé", tostring(mega.Visible) .. kinds(), "falseItemKindButton" .. menu("Items"))
click(at("MegaKindButton"))
LOCAL:SetAttribute("AdminTargetOn", false)
is("plus permis par le serveur : bouton et cartes cachés, sorte réécrite", `{at("MegaKindButton").Visible} {mega.Visible} {kinds()}`, "false false ItemKindButton" .. menu("Items"))
print(`banc adminv16 {N} : {CHECKS()}`)
