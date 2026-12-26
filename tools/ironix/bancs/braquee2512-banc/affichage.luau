--!nocheck
-- Banc braquee2512, points 1 et 5 (Clément 25/12 ; Features.RobbedOneDisplay) : ce que voit Ada, braquée. Vrais PvPService, WantedService,
-- BatService, TheftAlertController, WantedController, LockTrapController ; UI_TheftAlert et UI_Wanted simulés d'après Contract/UI.
-- SCENARIO « affichage », « affichagefondu » (le même, WantedFade allumé, comme au DEV), « affichagecoupe » (les affichages d'avant : un nom, croix à toute sortie, tout ensemble).
local ON = SCENARIO ~= "affichagecoupe"
local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
for _, name in { "WantedList", "ShopGlassExitThrough", "ShopInsideBackWall", "NoIntactDoorEject", "TheftAlertV4" } do
	setFeature(name, true)
end
setFeature("WantedFade", SCENARIO == "affichagefondu")
setFeature("RobbedOneDisplay", ON)
setFeature("RobbedOneDisplayDev", ON)
SOURCES["stub/TelemetryService"] = "local T = {} function T.LogEconomy() end function T.LogEvent() end return T"
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "WantedService", "server/Services/WantedService.luau")
local pvp = folder(SERVICES, "PvP")
for _, name in { "ShopAttack", "RobRules" } do
	moduleScript(pvp, name, `server/Services/PvP/{name}.luau`)
end
moduleScript(CONTROLLERS:FindFirstChild("UI"), "HudMask", "client/Controllers/UI/HudMask.luau")
moduleScript(CONTROLLERS, "WantedController", "client/Controllers/WantedController.luau")
moduleScript(CONTROLLERS, "LockTrapController", "client/Controllers/LockTrapController.luau")
function Methods.GetUserThumbnailAsync(_self, userId)
	return `rbxthumb://{userId}`
end

startServer()
local ada = join("Ada", victimProfile())
local bob, cy, dan, eve = join("Bob", newProfile()), join("Cy", newProfile()), join("Dan", newProfile()), join("Eve", newProfile())
advance(1)
CLIENT_PLAYER, Players.LocalPlayer = ada, ada
local plot = shopOf(ada)
local S = refsOfShop(plot)
local street = S.outside + S.front * 20
local far = S.outside + S.front * 60

local alertGui = make("ScreenGui", { Name = "UI_TheftAlert", Enabled = false })
do
	local banner = make("Frame", { Name = "Banner", Visible = true, Position = UDim2.new(0.5, 0, 0.113, 0), AbsolutePosition = Vector2.new(0, 44), AbsoluteSize = Vector2.new(500, 92) }, alertGui)
	make("TextLabel", { Name = "Title", Text = "YOUR SHOP IS BEING ROBBED!" }, banner)
	make("TextLabel", { Name = "ThiefName", Text = "PLAYER" }, banner)
	make("TextLabel", { Name = "HintLabel", Text = "..." }, make("Frame", { Name = "Hint", Visible = true }, banner))
	alertGui.Parent = ada.PlayerGui
end
local gui = make("ScreenGui", { Name = "UI_Wanted", Enabled = false })
do
	local list = make("Frame", { Name = "List", Visible = true, Position = UDim2.new(0.5, 0, 0.12, 0), AbsoluteSize = Vector2.new(0, 0) }, gui)
	local template = make("Frame", { Name = "Template", Visible = false }, list)
	make("ImageLabel", { Name = "Avatar", Image = "" }, template)
	make("TextLabel", { Name = "PlayerName", Text = "PLAYER" }, template)
	make("Frame", { Name = "Holding", Visible = false }, template)
	make("ImageLabel", { Name = "Cross", Visible = false }, template)
	gui.AbsolutePosition, gui.AbsoluteSize = Vector2.new(0, 0), Vector2.new(844, 390)
	gui.Parent = ada.PlayerGui
end
local lock = clientModule("LockTrapController")
local duel = false
lock.Covered = function() -- ce que LockDuelController pose dans son Init
	return duel
end
local Alert = clientModule("TheftAlertController")
local Wanted = clientModule("WantedController")
taskLib.spawn(Alert.Start)
taskLib.spawn(Wanted.Start)
flush()

local TITLE = "YOUR SHOP IS BEING ROBBED!"
local function names()
	return alertGui.Banner.ThiefName.Text
end
local function row(player)
	return gui:FindFirstChild("Wanted_" .. player.UserId, true)
end
local function crossed(player)
	local r = row(player)
	return r ~= nil and r.Cross.Visible
end
-- Image par image : les deux écrans ensemble, une carte barrée, une carte montrée.
local seen = { both = 0, cards = 0, cross = {} }
ON_FRAME = function()
	seen.both += if gui.Enabled and alertGui.Enabled then 1 else 0
	seen.cards += if gui.Enabled then 1 else 0
	for _, player in { bob, cy, dan, eve } do
		if crossed(player) then
			seen.cross[player] = true
		end
	end
end
local function lockLine(state)
	ada:SetAttribute("LockTrapState", state)
	ada:SetAttribute("LockTrapEndsAt", Workspace:GetServerTimeNow() + 3)
	lock.Step()
	local text = lock.GetState().Text
	ada:SetAttribute("LockTrapState", nil)
	lock.Step()
	return text
end
local function grab(thief, slot)
	standBy(thief, plot, slot)
	fireAs(thief, "StealItem", plot:GetAttribute("PlotIndex"), slot, "Begin")
	advance(sharedModule("Config/PvP").StealGrabTime + 0.1)
	fireAs(thief, "StealItem", plot:GetAttribute("PlotIndex"), slot, "End")
	flush()
	return CarryService.IsCarrying(thief)
end
local function strike(target)
	local at = rootOf(target).Position
	local bat = batOf(ada) or giveBat(ada)
	bat.Parent = ada.Character
	moveTo(ada, at + S.front * 3, S.front * -1)
	fireAs(ada, "SwingBat")
	flush()
	return target:GetAttribute("BatStun") ~= nil
end

for _, player in { bob, cy, dan, eve } do
	moveTo(player, street)
end
moveTo(ada, S.center + Vector3.new(12, 0, 0))

section("avant : la ligne du verrou")
check(string.find(lockLine("Hunt") or "", "You have 3 s", 1, true) ~= nil, "sans alerte, elle s'écrit")

section("quatre voleurs")
check(breakDoor(bob, plot, 300), "Bob casse la porte d'Ada")
moveTo(bob, S.center)
advance(1)
check(alertGui.Enabled and alertGui.Banner.Title.Text == TITLE, "l'alerte de Clément est là")
check(names() == "BOB", `un seul voleur : son nom ({names()})`)
check(#Wanted.GetState() == 1 and gui.Enabled == not ON, if ON then "WANTED ne s'affiche pas avec elle" else "coupé : WANTED aussi")
moveTo(cy, S.center + Vector3.new(4, 0, 0))
advance(0.4)
check(names() == (if ON then "CY, BOB" else "CY"), `la liste sous le titre ({names()})`)
moveTo(dan, S.center + Vector3.new(-4, 0, 0))
advance(0.4)
moveTo(eve, S.center + Vector3.new(-8, 0, 0))
advance(0.4)
check(names() == (if ON then "EVE, DAN, CY +1" else "EVE"), `trois noms, puis le nombre des autres ({names()})`)
for _, state in { "Hunt", "Escaping", "Chase" } do
	check((lockLine(state) == nil) == ON, if ON then `la ligne du verrou ({state}) ne s'ajoute pas par-dessus` else `coupé : {state} s'ajoute`)
end
check(lockLine("Trapped") ~= nil, "enfermé chez un autre : sa ligne à lui reste")

if not ON then
	section("coupé : croix à toute sortie")
	check(grab(bob, 1), "Bob vole un objet")
	moveTo(bob, street)
	advance(0.4)
	check(crossed(bob), "sorti avec l'objet : barré, comme avant")
	moveTo(eve, street)
	advance(0.4)
	check(crossed(eve), "sorti sans rien : barrée, comme avant")
	advance(2.8)
	check(row(bob) == nil and row(eve) == nil, "2,5 s plus tard : parties")
	check(seen.both > 0, "WANTED et l'alerte ensemble, comme avant")
	check(not logHas("WantedController", "WARN") and not logHas("TheftAlertController", "WARN"), "aucune erreur")
	summary(`scénario {SCENARIO}`)
	return
end

section("sorti avec l'objet, sorti sans rien")
check(grab(bob, 1), "Bob vole un objet")
advance(0.3)
check(names() == "BOB, EVE, DAN +1", `celui qui a l'objet d'abord ({names()})`)
moveTo(bob, street)
advance(0.8)
check(row(bob) == nil and not seen.cross[bob], "sa carte part sans croix")
check(Alert.IsRobbed() and names() == "BOB, EVE, DAN +1", "l'alerte continue avec lui")
moveTo(eve, street)
advance(0.8)
check(row(eve) == nil and not seen.cross[eve] and names() == "BOB, DAN, CY", `Eve sortie sans rien : sans croix, plus dans la liste ({names()})`)

section("frappés à la batte")
moveTo(dan, S.center + S.front * 10)
advance(0.2)
check(strike(dan), "Ada frappe Dan")
advance(0.6)
check(crossed(dan) and gui.Enabled == false, "barré, mais pas montré : il reste des voleurs")
check(names() == "BOB, CY", `plus dans la liste ({names()})`)
moveTo(bob, far)
CarryService.Fail(bob, "Bat")
advance(1)
check(names() == "CY", "l'objet de Bob est revenu")
moveTo(ada, S.center + Vector3.new(12, 0, 0))
moveTo(cy, S.center + S.front * -6)
advance(3)
seen.cards = 0
check(strike(cy), "Ada frappe Cy, le dernier")
advance(0.7)
check(alertGui.Enabled == false and gui.Enabled and crossed(cy), "l'alerte est finie : la carte barrée de Cy se montre")
advance(2.6)
check(row(cy) == nil and gui.Enabled == false and #Wanted.GetState() == 0, "puis part")
check(seen.cards > 24, `montrée le temps de la lire ({seen.cards} images)`)
check(lockLine("Hunt") ~= nil, "plus d'alerte : la ligne du verrou revient")
duel = true
check(lockLine("Hunt") == nil, "l'écran de duel passe toujours devant")
duel = false

section("le dernier s'en va sans avoir été frappé")
advance(4)
check(breakDoor(eve, plot, 300), "Eve recasse la porte")
seen.cards, seen.cross = 0, {}
moveTo(eve, S.center)
advance(1)
moveTo(eve, street)
advance(8) -- RobberyAlertFirst (Cantin 26/12) : l'alerte reste 8 s depuis son début, même s'il s'éloigne
check(alertGui.Enabled == false and #Wanted.GetState() == 0, "plus rien")
check(seen.cards == 0 and seen.cross[eve] == nil, `aucune carte, à aucune image ({seen.cards})`)

section("frappé, puis revenu et sorti seul")
moveTo(eve, S.center + S.front * 10)
advance(0.5)
check(strike(eve), "frappée")
advance(0.7)
check(crossed(eve), "barrée")
advance(64) -- son interdiction est finie
seen.cross = {}
check(breakDoor(eve, plot, 300), "une minute plus tard, elle recasse")
moveTo(eve, S.center)
advance(1)
moveTo(eve, street)
advance(1)
check(not seen.cross[eve], "l'ancien coup ne compte plus : pas de croix")
check(seen.both == 0, `jamais les deux écrans ensemble ({seen.both} image(s))`)
check(not logHas("WantedController", "WARN") and not logHas("TheftAlertController", "WARN") and not logHas("LockTrapController", "WARN"), "aucune erreur")
summary(`scénario {SCENARIO}`)
