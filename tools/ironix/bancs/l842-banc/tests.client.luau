--!nocheck
-- Banc l842, partie « client » (L-842) : vrais NotifyController, Controllers/UI/Motion et Controllers/UI/InventoryFullAlert
-- sur le faux Roblox du banc a60 (temps simulé, tweens qui avancent). Le client n'a pas d'interrupteur : il montre l'alerte
-- quand le serveur envoie le genre « InventoryFull » (interrupteur allumé), sinon rien ne change.
--   1. « InventoryFull » : alerte au centre, « INVENTORY FULL! » rouge (E8413C) et « Display or sell an item », police et
--      contour de UI_Toast, son UI_Error_InventoryFull, aucun message du bas, aucun UI_Deny ;
--   2. le même refus qui revient pendant l'alerte : prolongée, ni son ni nouvelle alerte ; part après Toast.Hold s ;
--   3. nouvelle tentative après la fin : une nouvelle alerte ; sans UI_Error_InventoryFull dans Assets/Sounds : UI_Deny ;
--   4. « Warning » (interrupteur coupé côté serveur) : le message du bas et UI_Deny, comme avant, aucune alerte.
-- Attentes en littéraux.
local Motion = requireModule(MOTION_MODULE, "client")
local AVAILABLE = { UI_Deny = true, UI_Error_InventoryFull = true }
local played = {}
Motion.SetSoundPlayer(function(name)
	table.insert(played, name)
	return AVAILABLE[name] == true
end)
-- UI_Toast de Clément : Stack.Template (TextLabel caché) avec sa police et son contour.
local toastGui = new("ScreenGui", { Name = "UI_Toast", Enabled = true }, PLAYER_GUI)
local stack = new("Frame", { Name = "Stack", Size = UDim2.fromScale(0.5, 0.3) }, toastGui)
local template = new("TextLabel", { Name = "Template", Visible = false, Text = "", FontFace = Font.fromEnum("Enum.Font.FredokaOne") }, stack)
new("UIStroke", { Name = "TemplateStroke", Thickness = 2.5, Color = Color3.fromHex("1B1B24") }, template)

ALERT_MODULE = moduleScript(UI_FOLDER, "InventoryFullAlert", "client/Controllers/UI/InventoryFullAlert.luau")
local NOTIFY_MODULE = moduleScript(CONTROLLERS, "NotifyController", "client/Controllers/NotifyController.luau")
local Notify = requireModule(NOTIFY_MODULE, "client")
local Alert = requireModule(ALERT_MODULE, "client")
local MSG = "Your inventory is full: display or sell an item first."
local HOLD = 2.4 -- Config/UiMotion.Toast.Hold
local FADE = 0.25 -- Config/UiMotion.Toast.FadeTime

local function count(list, name, from)
	local n = 0
	for i = (from or 0) + 1, #list do
		if list[i] == name then
			n += 1
		end
	end
	return n
end
local function toasts()
	local n = 0
	for _, child in stack:GetChildren() do
		if child ~= template then
			n += 1
		end
	end
	return n
end

print("\n== 1. Refus « InventoryFull »")
local s0 = #played
Notify.Show(MSG, "InventoryFull")
step(0.1)
local state = Alert.GetState()
local screen = PLAYER_GUI:FindFirstChild("InventoryFullV0")
local box = screen and screen:FindFirstChild("Alert")
local title = box and box:FindFirstChild("Title")
local subtitle = box and box:FindFirstChild("Subtitle")
check(state.Shown == true and state.Alerts == 1, `1a alerte montrée, une (Alerts = {state.Alerts})`)
check(title ~= nil and title.Text == "INVENTORY FULL!", "1b titre « INVENTORY FULL! »")
check(subtitle ~= nil and subtitle.Text == "Display or sell an item", "1c dessous « Display or sell an item »")
local red = title and title.TextColor3
check(red ~= nil and math.round(red.R * 255) == 232 and math.round(red.G * 255) == 65 and math.round(red.B * 255) == 60, "1d titre rouge E8413C (232, 65, 60)")
check(box ~= nil and box.AnchorPoint == Vector2.new(0.5, 0.5) and box.Position == UDim2.fromScale(0.5, 0.45), "1e cadre au centre de l'écran")
check(box ~= nil and box:FindFirstChildOfClass("UIAspectRatioConstraint") ~= nil, "1f tailles en Scale avec UIAspectRatioConstraint")
check(title ~= nil and title.FontFace == template.FontFace, "1g police de UI_Toast")
local stroke = title and title:FindFirstChildOfClass("UIStroke")
check(stroke ~= nil and stroke.Thickness == 2.5, "1h contour de UI_Toast copié")
check(screen ~= nil and screen.DisplayOrder == 16 and screen.ResetOnSpawn == false, "1i écran au-dessus des messages du bas (16), gardé à la réapparition")
check(count(played, "UI_Error_InventoryFull", s0) == 1 and count(played, "UI_Deny", s0) == 0, `1j son UI_Error_InventoryFull, une fois, sans UI_Deny ({table.concat(played, ",", s0 + 1)})`)
check(toasts() == 0 and #Notify.GetShown() == 0, "1k aucun message du bas")

print("\n== 2. Le même refus revient pendant l'alerte")
step(1)
local s1 = #played
Notify.Show(MSG, "InventoryFull")
step(0.1)
state = Alert.GetState()
check(state.Alerts == 1 and state.Extended == 1, `2a prolongée, pas rejouée (Alerts = {state.Alerts}, Extended = {state.Extended})`)
check(#played == s1, "2b aucun son de plus")
step(HOLD - 0.3)
check(Alert.GetState().Shown == true, "2c toujours là juste avant la fin du délai relancé")
step(0.3 + FADE + 0.2)
check(Alert.GetState().Shown == false and box.Visible == false, "2d partie après Toast.Hold puis l'effacement")
step(5)
check(#played == s1 and Alert.GetState().Alerts == 1, "2e jamais en boucle : rien ne revient seul (5 s)")

print("\n== 3. Nouvelle tentative, son de Clément absent")
AVAILABLE.UI_Error_InventoryFull = nil
local s2 = #played
Notify.Show(MSG, "InventoryFull")
step(0.1)
state = Alert.GetState()
check(state.Shown == true and state.Alerts == 2, `3a nouvelle alerte (Alerts = {state.Alerts})`)
check(title.TextTransparency == 0 and stroke.Transparency == 0, "3b texte et contour de nouveau opaques")
check(count(played, "UI_Deny", s2) == 1, `3c repli : UI_Deny ({table.concat(played, ",", s2 + 1)})`)
check(toasts() == 0, "3d toujours aucun message du bas")
step(HOLD + FADE + 0.5)

print("\n== 4. Refus « Warning » (interrupteur coupé côté serveur) : comme avant")
local s3 = #played
local alertsBefore = Alert.GetState().Alerts
Notify.Show(MSG, "Warning")
step(0.1)
check(toasts() == 1 and #Notify.GetShown() == 1, `4a message du bas, comme avant (copies {toasts()}, GetShown {#Notify.GetShown()})`)
check(count(played, "UI_Deny", s3) == 1, "4b UI_Deny, comme avant")
check(Alert.GetState().Alerts == alertsBefore and Alert.GetState().Shown == false, "4c aucune alerte au centre")
summary()
