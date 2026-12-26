-- Banc adminv6, partie O (L-857) : le module client Admin/PanelV6 sur le faux arbre d'UI de fauxclient.luau (onglets v6 permis par
-- l'attribut du serveur, repli gris aux noms du contrat, demandes AdminPanel, réponses AdminPanelData). Attentes en littéraux.
local PanelV6 = req(node("ModuleScript", "PanelV6"))
local SHOWN = {}
ctx.showPage = function(_gui, page, on)
	SHOWN[page] = on
end
local tabs = node("Frame", "Tabs", root)
local function names(list)
	local out = {}
	for _, kid in list.kids do
		if kid.Name ~= "Template" and kid.Name ~= "UIListLayout" and kid.ClassName ~= "UIListLayout" then
			table.insert(out, kid)
		end
	end
	return out
end

-- 1. Coupé : sans l'attribut du serveur, rien ---------------------------------------------------------------------------------
do
	localPlayer:SetAttribute("AdminPanelTabs", nil)
	PanelV6.Bind(ctx)
	check("O1 sans attribut (interrupteurs coupés ou pas admin de la liste) : aucune section construite", body:FindFirstChild("LogSection") == nil)
	check("O2 sans attribut : aucune page montrée", next(SHOWN) == nil)
	check("O3 Allowed lit l'attribut", PanelV6.Allowed("Log") == false)
end

-- 2. LOG ------------------------------------------------------------------------------------------------------------------------
do
	localPlayer:SetAttribute("AdminPanelTabs", "Log")
	local tab = node("TextButton", "LogTab", tabs)
	tab:SetAttribute("Page", "LogSection")
	PanelV6.Bind(ctx)
	local section = body:FindFirstChild("LogSection")
	check("O4 LOG permis : repli gris aux noms du contrat", section ~= nil and section:FindFirstChild("FilterAll", true) ~= nil and section:FindFirstChild("FilterEvents", true) ~= nil and section:FindFirstChild("LogList", true) ~= nil and section.LogList.Template:FindFirstChild("Action") ~= nil)
	check("O5 page LOG montrée", SHOWN.LogSection == true)
	click(tab)
	check("O6 appui sur l'onglet : demande Log", #QUERIES == 1 and QUERIES[1].tab == "Log" and QUERIES[1].a == nil)
	DECODE["j1"] = { Entries = {
		{ t = 1765700000, by = "Ironix", uid = 1, cmd = "Switch", args = "ChaseOnTake=on all", ok = true, msg = "", job = "abcdef12", env = "DEV" },
		{ t = 1765699000, by = "Charment", uid = 5011925897, cmd = "AdminAbuse", target = nil, args = "value=2", ok = true, msg = "", job = "zz", env = "PROD" },
		{ t = 1765698500, by = "Charment", uid = 5011925897, cmd = "StartEventAll", args = "text=\"Truck\"", ok = true, msg = "", job = "zz", env = "DEV" },
		{ t = 1765698000, by = "Ironix", uid = 1, cmd = "ResetStat", target = "Bob", args = "text=\"Cash\"", ok = false, msg = "Refused", job = "abcdef12", env = "DEV" },
	} }
	PanelV6.Receive("Log", "j1")
	local rows = names(section.LogList)
	check("O7 une ligne par entrée", #rows == 4, #rows)
	check("O8 texte de la ligne : qui, action, cible, arguments, refus", rows[4].Who.Text == "Ironix" and rows[4].Action.Text == "ResetStat → Bob text=\"Cash\" ✗ Refused" and rows[4].Server.Text == "abcdef12 DEV", rows[4].Action.Text)
	click(section:FindFirstChild("FilterMe", true))
	rows = names(section.LogList)
	check("O9 filtre ME : mes lignes seulement (UserId 1)", #rows == 2 and section:FindFirstChild("FilterMe", true):GetAttribute("Selected") == true)
	click(section:FindFirstChild("FilterEvents", true))
	rows = names(section.LogList)
	check("O10 filtre EVENTS : Switch, AdminAbuse et StartEventAll", #rows == 3 and rows[1].Action.Text == "Switch ChaseOnTake=on all")
	click(section:FindFirstChild("FilterBans", true))
	rows = names(section.LogList)
	check("O11 filtre BANS : ResetStat", #rows == 1)
	click(section:FindFirstChild("FilterAll", true))
	check("O12 filtre ALL", #names(section.LogList) == 4)
	PanelV6.Receive("Log", "inconnu-pas-json")
	check("O13 réponse illisible : rien ne change", #names(section.LogList) == 4)
	PanelV6.Bind(ctx)
	check("O14 deuxième Bind sur le même écran : pas de deuxième section", #body:GetChildren() == 1 or (function()
		local n = 0
		for _, kid in body.kids do
			if kid.Name == "LogSection" then
				n += 1
			end
		end
		return n == 1
	end)())
	localPlayer:SetAttribute("AdminPanelTabs", nil)
	PanelV6.Bind(ctx)
	check("O15 attribut retiré : page LOG cachée", SHOWN.LogSection == false)
	localPlayer:SetAttribute("AdminPanelTabs", "Log")
end

-- 3. MAIL ------------------------------------------------------------------------------------------------------------------------
if SOURCES["src/client/Controllers/Admin/PanelV6.luau"] and string.find(SOURCES["src/client/Controllers/Admin/PanelV6.luau"], "MAIL_SECTION", 1, true) then
	table.clear(QUERIES)
	localPlayer:SetAttribute("AdminPanelTabs", "Log")
	PanelV6.Bind(ctx)
	check("O16 MAIL absent de l'attribut : pas de section", body:FindFirstChild("MailSection") == nil)
	localPlayer:SetAttribute("AdminPanelTabs", "Log,Mail")
	local tab = node("TextButton", "MailTab", tabs)
	tab:SetAttribute("Page", "MailSection")
	PanelV6.Bind(ctx)
	local section = body:FindFirstChild("MailSection")
	check("O17 MAIL permis : repli gris aux noms du contrat", section ~= nil and section:FindFirstChild("DayList", true) ~= nil and section.DayList.Template:FindFirstChild("DayButton") ~= nil and section:FindFirstChild("CountLabel", true) ~= nil and section.MailList.Template:FindFirstChild("MessageText") ~= nil)
	click(tab)
	check("O18 appui sur l'onglet : demande Mail (aujourd'hui)", #QUERIES == 1 and QUERIES[1].tab == "Mail" and QUERIES[1].a == nil)
	DECODE["m1"] = {
		Day = "2026-12-14",
		Days = { "2026-12-14", "2026-12-13", "2026-12-12" },
		Count = 3,
		Entries = {
			{ t = 1765700000, uid = 102, zone = 1, text = "Hello team" },
			{ t = 1765690000, uid = 101, zone = 2, kind = "bug", text = "The guard is too fast" },
		},
	}
	PanelV6.Receive("Mail", "m1")
	local days = names(section.DayList)
	check("O19 un bouton par jour proposé, « 14/12 », le jour choisi allumé", #days == 3 and days[1].DayButton.Text == "14/12" and days[1]:GetAttribute("Selected") == true and days[2]:GetAttribute("Selected") == false)
	local rows = names(section.MailList)
	check("O20 un message par ligne, catégorie devant le texte", #rows == 2 and rows[2].MessageText.Text == "[BUG] The guard is too fast" and rows[1].SenderName.Text == "102")
	check("O20b texte d'un joueur : RichText coupé", rows[1].MessageText.RichText == false)
	check("O21 CountLabel", section.CountLabel.Text == "3 messages · 14/12", section.CountLabel.Text)
	click(days[2].DayButton)
	check("O22 appui sur un jour : demande ce jour", QUERIES[#QUERIES].tab == "Mail" and QUERIES[#QUERIES].a == "2026-12-13")
	check("O23 DayLabel", PanelV6.DayLabel("2026-01-05") == "05/01")
end

-- 4. SWITCHES --------------------------------------------------------------------------------------------------------------------
if string.find(SOURCES["src/client/Controllers/Admin/PanelV6.luau"], "SWITCHES_SECTION", 1, true) then
	table.clear(QUERIES)
	ctx.scope = function(sectionNode, key)
		return PanelV5.Scope(ctx, sectionNode, key)
	end
	localPlayer:SetAttribute("AdminPanelTabs", "Log,Mail,Switches")
	local tab = node("TextButton", "SwitchesTab", tabs)
	tab:SetAttribute("Page", "SwitchesSection")
	PanelV6.Bind(ctx)
	local section = body:FindFirstChild("SwitchesSection")
	check("O24 SWITCHES permis : repli gris aux noms du contrat (recherche, liste, portée)", section ~= nil and section:FindFirstChild("SwitchSearchBox", true) ~= nil and section.SwitchList.Template:FindFirstChild("ToggleButton") ~= nil and section.SwitchList.Template:FindFirstChild("State") ~= nil and section:FindFirstChild("ScopeThisButton", true) ~= nil)
	click(tab)
	check("O25 appui sur l'onglet : demande la liste", #QUERIES == 1 and QUERIES[1].tab == "Switches" and QUERIES[1].a == nil)
	DECODE["s1"] = { Hours = 24, Entries = {
		{ Name = "ChaseOnTake", Value = true, Source = "File" },
		{ Name = "NightGuards", Value = false, Source = "Admin", Scope = "All", EndsAt = os.time() + 3600 * 23 + 100 },
		{ Name = "PromiseFixes", Value = true, Source = "File", Locked = true },
	} }
	PanelV6.Receive("Switches", "s1")
	local rows = names(section.SwitchList)
	check("O26 une ligne par interrupteur", #rows == 3, #rows)
	check("O27 état et bouton : ON · file, TURN OFF", rows[1].State.Text == "ON · file" and rows[1].ToggleButton.Text == "TURN OFF", rows[1].State.Text)
	check("O28 surcharge de tous les serveurs : heures qui restent", rows[2].State.Text == "OFF · admin · all servers, 24 h left" and rows[2].ToggleButton.Text == "TURN ON", rows[2].State.Text)
	check("O29 verrouillé : bouton caché", rows[3].State.Text == "ON · locked" and rows[3].ToggleButton.Visible == false)
	local search = section:FindFirstChild("SwitchSearchBox", true)
	search.Text = "night"
	rawget(search, "_changed_Text")()
	check("O30 recherche : NightGuards seul", #names(section.SwitchList) == 1)
	search.Text = ""
	rawget(search, "_changed_Text")()
	rows = names(section.SwitchList)
	table.clear(QUERIES)
	click(rows[1].ToggleButton)
	check("O31 THIS SERVER (par défaut) : part tout de suite", #QUERIES == 1 and QUERIES[1].a == "ChaseOnTake" and QUERIES[1].b == "off" and QUERIES[1].c == "here")
	click(section:FindFirstChild("ScopeAllButton", true))
	click(rows[2].ToggleButton)
	check("O32 ALL SERVERS sans ConfirmDialog : rien ne part au premier appui", #QUERIES == 1 and string.find(STATUS, "Tap again", 1, true) ~= nil, STATUS)
	click(rows[2].ToggleButton)
	check("O33 second appui : part pour tous les serveurs", #QUERIES == 2 and QUERIES[2].a == "NightGuards" and QUERIES[2].b == "on" and QUERIES[2].c == "all")
	local dialog = node("Frame", "ConfirmDialog", root)
	dialog.Visible = false
	node("TextLabel", "DialogTitle", dialog)
	node("TextLabel", "DialogText", dialog)
	local yes = node("TextButton", "DialogYesButton", dialog)
	local no = node("TextButton", "DialogNoButton", dialog)
	local scrim = node("Frame", "ConfirmScrim", root)
	scrim.Visible = false
	click(rows[1].ToggleButton)
	check("O34 ALL SERVERS avec ConfirmDialog : fenêtre ouverte, rien ne part", dialog.Visible == true and scrim.Visible == true and #QUERIES == 2 and dialog.DialogText.Text == "Turn ChaseOnTake OFF on ALL servers for 24 h?", dialog.DialogText.Text)
	click(no)
	check("O35 CANCEL : fermée, rien ne part", dialog.Visible == false and scrim.Visible == false and #QUERIES == 2)
	click(rows[1].ToggleButton)
	click(yes)
	check("O36 CONFIRM : part pour tous les serveurs, fermée", #QUERIES == 3 and QUERIES[3].c == "all" and QUERIES[3].a == "ChaseOnTake" and dialog.Visible == false)
	PanelV6.Toggle(ctx, { Name = "PromiseFixes", Value = true, Locked = true })
	check("O37 verrouillé : rien ne part", #QUERIES == 3)
end

print(`banc adminv6 O : {checks} vérification(s), {fails} échec(s)`)
