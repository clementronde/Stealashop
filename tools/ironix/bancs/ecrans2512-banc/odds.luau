--!nocheck
-- Banc ecrans2512, ODDS : vrais RobuxShopController et ChanceView, écran v2 du banc a208 (harnais d'oddsfix), version grise de la vue
-- (mêmes noms). ODDS_ON : Screens2512.
local HUD = buildHud(PLAYER_GUI)
local V2 = buildRobuxShopV2(PLAYER_GUI)
P1:SetAttribute("Income", 100)
local ROBUX_SHOP = folder(CONTROLLERS, "RobuxShop")
moduleScript(ROBUX_SHOP, "TrainingTiers", "client/Controllers/RobuxShop/TrainingTiers.luau")
moduleScript(ROBUX_SHOP, "ChanceView", "client/Controllers/RobuxShop/ChanceView.luau")
moduleScript(CONTROLLERS:FindFirstChild("UI"), "PanelFocus", "client/Controllers/UI/PanelFocus.luau")
moduleScript(CONTROLLERS, "ZoneGateController", "oddsfix/ZoneGateController")
make("TextButton", { Name = "ChancesButton", Text = "", Visible = true }, v2El(V2, "BoostsSection.Grid.Template"))
make("TextButton", { Name = "ChancesButton", Text = "", Visible = true }, v2El(V2, "Crate"))
local list = v2El(V2, "Window.List")
list.ScrollingEnabled = true
startClient()
local function view() return PLAYER_GUI:FindFirstChild("UI_ChanceDetails") end
local function odds() click(v2El(V2, "Crate"):FindFirstChild("ChancesButton")) advance(0.2) end
local function closeOdds() click(view():FindFirstChild("Close", true)) advance(0.2) end
section(`boutique derrière ODDS (passe {if ODDS_ON then "on" else "off"})`)
click(hudButton(HUD, "RobuxShopButton"))
advance(1.2)
check(V2.Enabled == true and list.ScrollingEnabled == true, "boutique ouverte, sa liste défile")
odds()
check(view() ~= nil and view().Enabled == true, "ODDS ouvert")
check(list.ScrollingEnabled == not ODDS_ON, if ODDS_ON then "la boutique ne défile plus derrière" else "coupé : elle défile encore, comme avant")
closeOdds()
check(view().Enabled == false and list.ScrollingEnabled == true, "ODDS fermé par sa croix : elle défile de nouveau")
if ODDS_ON then
	odds()
	click(v2Card(V2, "Luck3"):FindFirstChild("ChancesButton", true))
	advance(0.2)
	check(list.ScrollingEnabled == false, "les chances d'une autre offre par-dessus : toujours figée")
	closeOdds()
	check(list.ScrollingEnabled == true, "fermé : rendue")
	odds()
	view().Enabled = false
	advance(0.1)
	check(list.ScrollingEnabled == true, "ODDS éteint par un autre code : rendue quand même")
	odds()
	check(list.ScrollingEnabled == false, "rouvert : figée")
	click(v2El(V2, "CloseButton"))
	advance(1.2)
	check(V2.Enabled == false and view().Enabled == false and list.ScrollingEnabled == true, "boutique fermée avec ODDS ouvert : liste rendue pour la prochaine fois")
	click(hudButton(HUD, "RobuxShopButton"))
	advance(1.2)
	list.ScrollingEnabled = false
	odds()
	closeOdds()
	check(list.ScrollingEnabled == false, "déjà figée par ailleurs : rendue telle quelle")
	list.ScrollingEnabled = true
	odds()
	view():Destroy()
	advance(0.1)
	check(list.ScrollingEnabled == true, "écran d'ODDS refait (réapparition) : rendue")
end
summary("odds")
