-- Parties PA (ordinateur) et TA (téléphone), ANCIEN = true : écrans d'avant les pièces du 25/12 au soir (place-v3024.txt) : ni Mega, ni
-- titres de la semaine, ni portée de l'annonce, ni recherche sur ordinateur, ni @pseudo. Tout marche comme avant, sans erreur.
local N = if PHONE then "TA" else "PA"
KIND = if PHONE then "Phone" else "Pc"
MEGA_PANEL = function() return F2R_SCREEN("UI_Admin") end -- le panneau en service au DEV : la v10
adminAttributes()
addPlayer(BOB)
pose()
if not PHONE then
	find(PLAYER_GUI, "UI_Admin_V16.PlayerSubTabs").Parent = nil
end
local hudButton = hud()
startController()
click(hudButton)
local gui = PLAYER_GUI:FindFirstChild(if PHONE then "UI_Admin_V16_Phone" else "UI_Admin_V16")
local function is(label, got, want)
	check(`{N} : {label}`, got == want, `{tostring(got)} au lieu de {tostring(want)}`)
end
local function at(path)
	return assert(find(gui, path), path)
end
is("écran v16 ouvert", gui.Enabled, true)
is("aucun avertissement", table.concat(WARNS, " | "), "")
for _, path in { "TargetBoostSection", "WeeklyList", "AnnounceSection.ScopeThisButton", "NameClip" } do
	is(`relevé d'avant : pas de {path}`, find(gui, path), nil)
end
click(at("Tabs.StatsTab"))
is("page Player", shownIn(gui), if PHONE then "PlayerSubTabs,StatsSection" else "BaseSection,StatsSection,TargetSection,TeleportSection,TitlesSection")
if PHONE then
	click(at("PlayerMenuButton"))
	is("volet des joueurs", at("PlayerMenu").Visible, true)
end
local players = copies(at("PlayerList"))
is("soi", find(players[1], "EntryName").Text, if PHONE then "Admin" else "Admin (you)")
click(players[2])
is("cible choisie", at("GiveButton.Label").Text, "Give to Bobby")

-- Annonce : à tous, confirmée, texte du bouton intact
at("AnnounceBox").Text, at("SecondsBox").Text = "Hello", "8"
is("bouton intact", at("SendAllButton.Label").Text, "Send to all servers")
click(at("SendAllButton"))
is("confirmation", `{at("DialogTitle").Text} / {at("DialogText").Text}`, "ALL SERVERS / Send to ALL servers for 8 s?\nHello")
click(at("DialogYesButton"))
is("à tous les serveurs", #ANNOUNCES == 1 and `{ANNOUNCES[1][1]}|{ANNOUNCES[1][2]}|{ANNOUNCES[1][3]}`, "Hello|8|nil")

-- MEGA : le panneau d'avant (v10), sur sa page Mega, même cible ; fermer et rouvrir rend la v16
click(at("Tabs.GiveTab"))
click(at("MegaKindButton"))
local old = PLAYER_GUI:FindFirstChild("UI_Admin")
is("MEGA : v16 fermée, panneau d'avant ouvert", old.Enabled and not gui.Enabled, true)
rawget(PLAYER_GUI, "_sig").ChildAdded:Fire(old) -- Roblox annonce la copie neuve après coup
is("MEGA : encore ouvert après l'annonce tardive de l'écran", old.Enabled, true)
is("MEGA : page des boosts d'un joueur", shownIn(old) == "GiveSection" and find(old, "TargetBoostSection").Visible, true)
find(old, "MegaLuckBox").Text = "250"
click(find(old, "MegaLuckButton"))
is("MEGA LUCK à Bob", last(SENT), "MegaLuck|Bob|250|nil|nil")
click(find(old, "Tabs.TitlesTab"))
is("titres de la semaine là aussi", find(old, "WeeklyList") ~= nil and find(old, "TitlesSection").Visible, true)
click(find(old, "CloseButton"))
click(hudButton)
local again = PLAYER_GUI:FindFirstChild(gui.Name)
is("rouvert : la v16", again.Enabled and not old.Enabled, true)
is("copie neuve, pas de liste en double", again ~= gui and #copies(find(again, "EventList")), 17)
is("même cible", find(again, "GiveButton.Label").Text, "Give to Bobby")
print(`banc adminv16 {N} : {CHECKS()}`)
