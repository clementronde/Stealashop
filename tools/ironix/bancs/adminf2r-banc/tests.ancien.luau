-- Passe A : ancien écran UI_Admin seul (pas d'écran F2R), interrupteur allumé : le panneau d'avant, ses commandes et ses replis.
-- Passe C (coupé) : la même chose avec l'écran F2R à côté et l'interrupteur coupé (copie de src) : l'écran F2R n'est pas touché.
local NAME = if WITH_F2R then "C" else "A"
adminAttributes()
addPlayer(BOB)
local gui = OLD_SCREEN()
gui.Parent = PLAYER_GUI
local f2r = if WITH_F2R then F2R_SCREEN() else nil
if f2r then
	f2r.Parent = PLAYER_GUI
end
local f2rCount = if f2r then #f2r:GetDescendants() else 0
local hudButton = hud()
startController()
click(hudButton)

check(`{NAME} : ancien écran ouvert`, gui.Enabled == true, gui.Enabled)
if f2r then
	check(`{NAME} : écran F2R pas ouvert`, f2r.Enabled == false)
	check(`{NAME} : écran F2R pas touché (aucune copie, aucun ajout)`, #f2r:GetDescendants() == f2rCount, #f2r:GetDescendants())
	check(`{NAME} : onglets F2R sans page`, find(f2r, "GiveTab"):GetAttribute("Page") == nil)
	check(`{NAME} : onglet F2R pas branché`, not branched(find(f2r, "GiveTab")))
end
local body = find(gui, "Body")
local tabs = find(gui, "Tabs")
check(`{NAME} : page par défaut = premier onglet (TARGET)`, find(gui, "TargetSection").Visible == true and find(gui, "GiveSection").Visible == false)
check(`{NAME} : anneau de l'onglet choisi`, find(tabs, "PlayersTab.TabSelected").Visible == true)
check(`{NAME} : EnvLabel « Game: DEV »`, find(gui, "EnvLabel").Text == "Game: DEV", find(gui, "EnvLabel").Text)

-- Cible : PlayerList
local players = copies(find(gui, "PlayerList"))
check(`{NAME} : PlayerList, soi et Bob`, #players == 2, #players)
check(`{NAME} : TargetLabel « Target: You »`, find(gui, "TargetLabel").Text == "Target: You", find(gui, "TargetLabel").Text)
click(players[2])
check(`{NAME} : Bob choisi`, find(gui, "TargetLabel").Text == "Target: Bobby (@Bob)", find(gui, "TargetLabel").Text)
find(gui, "CashBox").Text = "2B"
click(find(gui, "GiveCashButton"))
check(`{NAME} : GiveCash à Bob`, last(SENT) == "GiveCash|Bob|2000000000|nil|nil", last(SENT))
click(players[1])

-- GIVE
click(find(tabs, "GiveTab"))
check(`{NAME} : onglet GIVE`, find(gui, "GiveSection").Visible == true and find(gui, "TargetSection").Visible == false)
check(`{NAME} : ForceSection de repli (comme avant)`, find(gui, "ForceSection") ~= nil)
local cards = copies(find(gui, "ChoiceList"))
check(`{NAME} : ChoiceList (EntryName)`, #cards == 2 and find(cards[1], "EntryName").Text == "Hot Dog", #cards)
local mutations = copies(find(gui, "MutationList"))
check(`{NAME} : MutationList`, #mutations == 3, #mutations)
click(mutations[3])
click(cards[2])
check(`{NAME} : GiveItem avec la mutation de la liste`, last(SENT) == "GiveItem|nil|nil|Burger|Big", last(SENT))
click(find(gui, "GamepassKindButton"))
click(copies(find(gui, "ChoiceList"))[1])
check(`{NAME} : GiveGamepass (GamepassKindButton)`, last(SENT) == "GiveGamepass|nil|nil|VIP|nil", last(SENT))
check(`{NAME} : Aura cachée (v5)`, find(gui, "AuraKindButton").Visible == false)

-- Téléport, événements, reset
click(copies(find(gui, "ZoneList"))[2])
check(`{NAME} : Teleport`, last(SENT) == "Teleport|nil|1|nil|nil", last(SENT))
local van
for _, row in copies(find(gui, "EventList")) do
	if row:GetAttribute("EntryId") == "Van" then
		van = row
	end
end
click(van)
check(`{NAME} : StartEvent`, last(SENT) == "StartEvent|nil|nil|Van|nil", last(SENT))
local reset = find(gui, "ResetProfileButton")
click(reset)
check(`{NAME} : reset, 1er clic = confirmation`, find(reset, "Label").Text == "Click again to confirm", find(reset, "Label").Text)
click(reset)
check(`{NAME} : reset, 2e clic`, last(SENT) == "ResetProfile|nil|nil|RESET|nil", last(SENT))

-- Replis d'avant, toujours construits sur l'ancien écran
for _, name in { "AdminAbuseSection", "AnnounceSection", "TargetBoostSection", "ThemesSection" } do
	check(`{NAME} : repli {name} (comme avant)`, find(gui, name) ~= nil)
end
check(`{NAME} : onglets de repli ajoutés (comme avant)`, find(tabs, "AdminAbuseTab") ~= nil and find(tabs, "AnnounceTab") ~= nil)
click(find(gui, "CloseButton"))
check(`{NAME} : CloseButton ferme`, gui.Enabled == false)
finish(NAME)
