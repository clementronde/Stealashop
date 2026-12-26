--!nocheck
-- Banc robbedcards2512, partie « serveur » : ce que voit Ada, braquée, avec le nouvel écran de Clément (TimerPlate). Vrais PvPService,
-- WantedService, TheftAlertService, BatService, TheftAlertController, WantedController, LockTrapController. Mêmes gestes que le
-- scénario « affichage » de braquee2512, qui garde l'écran d'avant. Tailles des écrans posées à la main (ce faux Roblox ne calcule pas).
local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
for _, name in { "WantedList", "ShopGlassExitThrough", "ShopInsideBackWall", "NoIntactDoorEject", "TheftAlertV4", "WantedFade", "RobbedOneDisplay" } do
	setFeature(name, true)
end
SOURCES["stub/TelemetryService"] = "local T = {} function T.LogEconomy() end function T.LogEvent() end return T"
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "WantedService", "server/Services/WantedService.luau")
local pvp = folder(SERVICES, "PvP")
for _, name in { "ShopAttack", "RobRules" } do moduleScript(pvp, name, `server/Services/PvP/{name}.luau`) end
moduleScript(CONTROLLERS:FindFirstChild("UI"), "HudMask", "client/Controllers/UI/HudMask.luau")
moduleScript(CONTROLLERS, "WantedController", "client/Controllers/WantedController.luau")
moduleScript(CONTROLLERS, "LockTrapController", "client/Controllers/LockTrapController.luau")
function Methods.GetUserThumbnailAsync(_self, userId) return `rbxthumb://{userId}` end
function Methods.FindFirstAncestorWhichIsA(self, class)
	local node = self.Parent
	while node and not node:IsA(class) do node = node.Parent end
	return node
end

startServer()
local ada = join("Ada", victimProfile())
local bob, cy, dan, eve = join("Bob", newProfile()), join("Cy", newProfile()), join("Dan", newProfile()), join("Eve", newProfile())
local ALL = { bob, cy, dan, eve }
advance(1)
CLIENT_PLAYER, Players.LocalPlayer = ada, ada
local plot = shopOf(ada)
local S = refsOfShop(plot)
local street, far = S.outside + S.front * 20, S.outside + S.front * 60
local alertGui = make("ScreenGui", { Name = "UI_TheftAlert", Enabled = false })
do
	local banner = make("Frame", { Name = "Banner", Visible = true, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 3), AbsolutePosition = Vector2.new(272, 3), AbsoluteSize = Vector2.new(300, 44) }, alertGui)
	make("TextLabel", { Name = "Title", Text = "YOUR SHOP IS BEING ROBBED!" }, banner)
	make("TextLabel", { Name = "Timer", Text = "" }, make("Frame", { Name = "TimerPlate", Visible = false }, banner))
	alertGui.AbsolutePosition, alertGui.AbsoluteSize = Vector2.new(0, 0), Vector2.new(844, 390)
	alertGui.Parent = ada.PlayerGui
end
local gui = make("ScreenGui", { Name = "UI_Wanted", Enabled = false })
do
	local list = make("Frame", { Name = "List", Visible = true, Position = UDim2.new(0.5, 0, 0, 53), AbsoluteSize = Vector2.new(0, 0) }, gui)
	local template = make("Frame", { Name = "Template", Visible = false }, list)
	make("ImageLabel", { Name = "Avatar", Image = "" }, template)
	make("TextLabel", { Name = "PlayerName", Text = "PLAYER" }, template)
	make("Frame", { Name = "Holding", Visible = false }, template)
	make("ImageLabel", { Name = "Cross", Visible = false }, template)
	gui.AbsolutePosition, gui.AbsoluteSize = Vector2.new(0, 0), Vector2.new(844, 390)
	gui.Parent = ada.PlayerGui
end
local lock = clientModule("LockTrapController")
local Alert, Wanted = clientModule("TheftAlertController"), clientModule("WantedController")
taskLib.spawn(Alert.Start)
taskLib.spawn(Wanted.Start)
taskLib.spawn(lock.Start)
flush()

local function row(player) return gui:FindFirstChild("Wanted_" .. player.UserId, true) end
local function crossed(player)
	local r = row(player)
	local cross = if r then r:FindFirstChild("Cross", true) else nil
	return cross ~= nil and cross.Visible
end
local function shown() -- noms des cartes à l'écran, dans l'ordre des joueurs
	local list = {}
	if gui.Enabled then
		for _, player in ALL do
			local r = row(player)
			if r and r.Visible and not r:FindFirstChildOfClass("CanvasGroup") then table.insert(list, player.Name .. (if crossed(player) then "x" else "")) end
		end
	end
	return table.concat(list, " ")
end
local seen = { alone = 0, cross = {} }
ON_FRAME = function()
	seen.alone += if gui.Enabled and not alertGui.Enabled then 1 else 0
	for _, player in ALL do if crossed(player) then seen.cross[player] = true end end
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
local function is(want, label)
	local got = shown()
	check(got == want, `{label} : « {want} » (vu : « {got} »)`)
end
for _, player in ALL do moveTo(player, street) end
moveTo(ada, S.center + Vector3.new(12, 0, 0))

section("un, puis quatre voleurs")
check(breakDoor(bob, plot, 300), "Bob casse la porte d'Ada, il est encore devant")
advance(0.6)
check(alertGui.Enabled, "l'alerte est là")
is("Bob", "le casseur à la porte a déjà sa carte")
moveTo(bob, S.center)
advance(1)
is("Bob", "entré : toujours une seule carte")
check(gui.List.Position.Y.Offset == 53, `6 px sous le bandeau ({gui.List.Position.Y.Offset})`)
moveTo(cy, S.center + Vector3.new(4, 0, 0))
advance(0.4)
is("Bob Cy", "deux voleurs")
moveTo(dan, S.center + Vector3.new(-4, 0, 0))
moveTo(eve, S.center + Vector3.new(-8, 0, 0))
advance(0.5)
is("Bob Cy Dan Eve", "quatre voleurs, une carte chacun")

section("décompte")
ada:SetAttribute("LockTrapEndsAt", Workspace:GetServerTimeNow() + 12)
ada:SetAttribute("LockTrapState", "Hunt")
advance(0.3)
local plate = alertGui.Banner.TimerPlate
check(plate.Visible and plate.Timer.Text == "12s", `« 12s » dans la plaque ({plate.Timer.Text})`)
check(lock.GetState().Text == nil, "pas de ligne du verrou")
advance(3)
check(plate.Timer.Text == "9s", `trois secondes plus tard : {plate.Timer.Text}`)
ada:SetAttribute("LockTrapState", nil)
advance(0.3)
check(not plate.Visible, "fini : plaque éteinte")

section("sorti avec l'objet, sorti sans rien")
check(grab(bob, 1), "Bob vole un objet")
advance(0.3)
check(row(bob).Holding.Visible, "sa carte montre qu'il le porte")
moveTo(bob, street)
advance(0.8)
is("Cy Dan Eve", "Bob court avec l'objet : sa carte est partie")
check(not seen.cross[bob] and Alert.IsRobbed() and alertGui.Enabled, "sans croix, et l'alerte continue")
moveTo(eve, street)
advance(0.8)
is("Cy Dan", "Eve sortie sans rien")
check(not seen.cross[eve], "sans croix")

section("frappés à la batte")
moveTo(dan, S.center + S.front * 10)
advance(0.2)
check(strike(dan), "Ada frappe Dan")
advance(0.9)
is("Cy Danx", "sa carte est barrée, à côté de celle de Cy")
advance(1.5)
is("Cy", "puis elle part")
moveTo(bob, far)
CarryService.Fail(bob, "Bat")
advance(1)
is("Cy", "l'objet de Bob est revenu : rien ne change pour Cy")
moveTo(ada, S.center + Vector3.new(12, 0, 0))
moveTo(cy, S.center + S.front * -6)
advance(1)
check(strike(cy), "Ada frappe Cy, le dernier")
local frames, moved = 0, 0
local plain = ON_FRAME
ON_FRAME = function()
	plain()
	if gui.Enabled and crossed(cy) then frames += 1 end
	if gui.Enabled and gui.List.Position.Y.Offset ~= 53 then moved += 1 end
end
advance(3)
check(frames > 24 and moved == 0, `l'alerte est finie, sa carte barrée se lit à la même place ({frames} images, {moved} ailleurs)`)
check(alertGui.Enabled == false and gui.Enabled == false and #Wanted.GetState() == 0, "puis plus rien : REVENGE peut prendre la place")

section("le casseur s'en va sans entrer ; un autre entre et repart")
advance(4)
seen.alone, seen.cross = 0, {}
check(breakDoor(eve, plot, 300), "Eve recasse la porte")
advance(0.6)
is("Eve", "devant la porte : sa carte")
moveTo(eve, far)
advance(1)
is("Eve", "partie tout de suite : son alerte et sa carte restent (Cantin 26/12, RobberyAlertFirst)")
check(alertGui.Enabled, "l'alerte aussi")
advance(8)
is("", "8 s après le début : plus de carte")
check(#Wanted.GetState() == 0 and not alertGui.Enabled, "ni d'alerte")
moveTo(eve, S.center)
advance(1)
moveTo(eve, street)
advance(10)
check(seen.cross[eve] == nil and #Wanted.GetState() == 0, "jamais de croix")
check(seen.alone == 0, `jamais une carte sans le bandeau ({seen.alone} image(s))`)
section("frappée, puis revenue une minute plus tard et sortie seule")
moveTo(eve, S.center + S.front * 10)
advance(0.5)
check(strike(eve), "frappée")
advance(64)
seen.cross = {}
check(breakDoor(eve, plot, 300), "elle recasse")
moveTo(eve, S.center)
advance(1)
moveTo(eve, street)
advance(1)
check(not seen.cross[eve], "l'ancien coup ne compte plus")
check(not logHas("WantedController", "WARN") and not logHas("TheftAlertController", "WARN") and not logHas("LockTrapController", "WARN"), "aucune erreur")
summary("scénario serveur")
