--!nocheck
-- L-404 : UI_Displayed ouvert, la barre du bas (UI_Hotbar) est cachée comme sous toute autre fenêtre.
local FocusModule = moduleScript(UI_FOLDER, "PanelFocus", "client/Controllers/UI/PanelFocus.luau")
for key in SOURCES do
	local name = string.match(key, "^client/Controllers/UI/([%w]+)%.luau$")
	if name and UI_FOLDER:FindFirstChild(name) == nil then
		moduleScript(UI_FOLDER, name, key)
	end
end
local Focus = requireModule(FocusModule, "client")
local displayed = new("ScreenGui", { Name = "UI_Displayed", Enabled = true }, PLAYER_GUI)
local inventory = new("ScreenGui", { Name = "UI_Inventory", Enabled = true }, PLAYER_GUI)
local function keeps(open, name)
	return table.find(Focus.Spec(open, {}).KeepScreens, name) ~= nil
end
check(Focus.IsPanel(displayed) == true, "B1 UI_Displayed est une fenêtre")
check(keeps({ displayed }, "UI_Hotbar") == not ON, `B2 Display ouvert : la barre du bas {if ON then "se cache" else "reste (coupé, comme avant)"}`)
check(keeps({ displayed }, "UI_Displayed"), "B3 Display reste lui-même à l'écran")
check(not keeps({ inventory }, "UI_Hotbar"), "B4 inventaire ouvert : la barre se cache, comme avant")
local kept = UiMotionC.HudHide.Keep.UI_Displayed
check((kept == nil) == ON, "B5 HudHide.Keep, lu aussi par UiMotionController : même règle")
summary()
