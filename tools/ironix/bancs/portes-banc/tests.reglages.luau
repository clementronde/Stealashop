-- Banc portes, partie « reglages » (Cantin 21/12, Features.SettingsOthersRemoved) : harnais du banc reglages.
local ON = PO_PASS ~= "off"
setFeature("SettingsFix", true)
moduleScript(SERVICES, "SettingsService", "server/Services/SettingsService.luau")
moduleScript(CONTROLLERS, "SettingsController", "client/Controllers/SettingsController.luau")
buildClickSounds()
advance(1000)
startServer()
local Settings = sharedModule("Config/Settings")
local data = newProfile()
data.Settings = { Music = 0.5, Sfx = 1, Vfx = true, Click = "Classic", Others = false } -- ancienne valeur : OFF
local ada = join("Ada", data, 1)
local playerGui = ada:FindFirstChild("PlayerGui")
local gui = buildSettingsGui(playerGui)
local rows = addExtraRows(gui)
local hud = buildHud67(playerGui)
advance(1.5)
startClient(ada)

section("rangée OTHERS' TRAILS (" .. PO_PASS .. ")")
check(not logHas("[Loader Client]", "WARN"), "SettingsController démarré sans erreur")
click(hud.SocialRow.SettingsButton)
check(gui.Enabled == true, "écran ouvert")
check((rows.OthersFxRow.Visible ~= false) == not ON, `rangée {if ON then "cachée" else "montrée"}`)
check(Settings.Flag(ada, "Others") == ON, `ancienne valeur OFF {if ON then "ignorée (trails montrés)" else "suivie"}`)
click(rows.PerfRow.Toggle)
check(ada:GetAttribute("PerfMode") == true, "PERFORMANCE MODE marche toujours")

summary("scénario reglages")
