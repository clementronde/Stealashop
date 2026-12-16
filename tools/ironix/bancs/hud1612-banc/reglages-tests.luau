--!nocheck
-- Scénario hud1612 « tic des curseurs » (L-935 point 17, T-426) : vrai SettingsService et vrai SettingsController sur le faux
-- UI_Settings d'a67 (harnais du banc reglages). HUD_FIX = true (HudFixes1612 allumé) ou false (coupé, comme avant).
local ON = HUD_FIX == true
setFeature("HudFixes1612", ON)
setFeature("HudFixes1612Dev", ON)
moduleScript(SERVICES, "SettingsService", "server/Services/SettingsService.luau")
moduleScript(CONTROLLERS, "SettingsController", "client/Controllers/SettingsController.luau")
buildClickSounds()
-- Le son du tic (Assets/Sounds/UI/UI_SliderTick de Clément, Volume 0,3, PlaybackSpeed 1).
make("Sound", { Name = "UI_SliderTick", Volume = 0.3, PlaybackSpeed = 1 }, ASSETS:FindFirstChild("Sounds"):FindFirstChild("UI"))
advance(1000)
startServer()

local ada = join("Ada", newProfile(), 1)
local playerGui = ada:FindFirstChild("PlayerGui")
local gui = buildSettingsGui(playerGui)
local hud = buildHud67(playerGui)
advance(1.5)
startClient(ada)
local rows = gui.Root.Window.Rows
local music, sound = rows.MusicRow, rows.SoundRow
click(hud.SocialRow.SettingsButton)
check(gui.Enabled == true, "UI_Settings ouvert")

local function ticks()
	local list = {}
	for _, entry in PLAYED do
		if entry.name == "UI_SliderTick" then
			table.insert(list, entry)
		end
	end
	return list
end

section("glisser MUSIC (piste de 100 à 300, départ à 80 %, soit le cran 16 sur 20)")
music.Slider.Knob.InputBegan:Fire(inputObject("MouseButton1", 150)) -- 25 % : cran 5
USER_INPUT.InputChanged:Fire(inputObject("MouseMovement", 152)) -- 26 % : cran 5 encore
USER_INPUT.InputChanged:Fire(inputObject("MouseMovement", 250)) -- 75 % : cran 15
USER_INPUT.InputChanged:Fire(inputObject("MouseMovement", 900)) -- 100 % : cran 20
USER_INPUT.InputChanged:Fire(inputObject("MouseMovement", 160)) -- 30 % : cran 6
USER_INPUT.InputEnded:Fire(inputObject("MouseButton1", 160))
local list = ticks()
if ON then
	check(#list == 4, `allumé : un tic par cran franchi, aucun dans le même cran ({#list} au lieu de 4)`)
	local speeds = {}
	for _, entry in list do
		table.insert(speeds, entry.sound.PlaybackSpeed)
	end
	check(#list == 4 and near(speeds[1], 0.9 + 0.25 * 0.25) and near(speeds[2], 0.9 + 0.75 * 0.25) and near(speeds[3], 1.15) and near(speeds[4], 0.9 + 0.3 * 0.25),
		`allumé : PlaybackSpeed de 0,9 (bas) à 1,15 (haut) selon la valeur ({table.concat(speeds, ", ")})`)
	check(#list == 4 and near(list[1].volume, 0.3), "allumé : Volume de Clément gardé (0,3)")
	check(near(ada:GetAttribute("MusicVolume"), 0.3), "le volume suit toujours le curseur (30 %)")
else
	check(#list == 0, `coupé : aucun tic pendant le glissement, comme avant ({#list})`)
	check(near(ada:GetAttribute("MusicVolume"), 0.3), "coupé : le volume suit toujours le curseur (30 %)")
end

section("glisser SOUND EFFECTS au doigt, et clic sur la piste")
local before = #ticks()
local finger = inputObject("Touch", 200)
sound.Slider.Track.InputBegan:Fire(finger) -- 100 % → 50 % : cran 10
finger.Position = Vector3.new(120, 0, 0)
USER_INPUT.InputChanged:Fire(finger) -- 10 % : cran 2
USER_INPUT.InputEnded:Fire(finger)
local after = #ticks() - before
check(after == (if ON then 2 else 0), `SOUND EFFECTS : {if ON then "un tic par cran (2)" else "aucun tic (coupé)"} ({after})`)

section("immobile : pas de tic")
local still = #ticks()
advance(2)
check(#ticks() == still, "aucun tic sans mouvement")

summary("scénario hud1612-reglages")
