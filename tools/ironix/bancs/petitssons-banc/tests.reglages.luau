--!nocheck
-- L-432 : liste des réglages (Rows dans une ScrollingFrame RowsScroll, comme dans la place) qui défile. Son de Clément :
-- UI_SliderTick, Volume 0,3 ici ; attendu 0,6 fois ce volume (0,18), PlaybackSpeed 1, 12 par seconde au plus.
moduleScript(SERVICES, "SettingsService", "server/Services/SettingsService.luau")
moduleScript(CONTROLLERS, "SettingsController", "client/Controllers/SettingsController.luau")
buildClickSounds()
make("Sound", { Name = "UI_SliderTick", Volume = 0.3, PlaybackSpeed = 1 }, ASSETS:FindFirstChild("Sounds"):FindFirstChild("UI"))
advance(1000)
startServer()
local ada = join("Ada", newProfile(), 1)
local playerGui = ada:FindFirstChild("PlayerGui")
local gui = buildSettingsGui(playerGui)
local window = gui.Root.Window
local scroll = make("ScrollingFrame", { Name = "RowsScroll", CanvasPosition = Vector2.new(0, 0), AbsolutePosition = Vector2.new(100, 200), AbsoluteSize = Vector2.new(300, 180) }, window)
local rows = window.Rows
rows.Parent = scroll
-- Rangées de 60 px, dans l'ordre ; une cachée ne compte pas.
local listed = {}
for _, row in rows:GetChildren() do
	if row:IsA("GuiObject") then
		table.insert(listed, row)
	end
end
listed[2].Visible = false
local function scrollTo(y)
	local index = 0
	for _, row in listed do
		if row.Visible then
			row.AbsolutePosition = Vector2.new(100, 200 + index * 60 - y)
			row.AbsoluteSize = Vector2.new(300, 60)
			index += 1
		end
	end
	scroll.CanvasPosition = Vector2.new(0, y)
end
scrollTo(0)
local hud = buildHud67(playerGui)
advance(1.5)
startClient(ada)
local function ticks()
	local list = {}
	for _, entry in PLAYED do
		if entry.name == "UI_SliderTick" then
			table.insert(list, entry)
		end
	end
	return list
end
scrollTo(100)
check(#ticks() == 0, "R1 écran fermé : aucun son")
click(hud.SocialRow.SettingsButton)
check(gui.Enabled == true and #ticks() == 0, "R2 ouverture : aucun tic")
section("défilement lent : une rangée de 60 px par quart de seconde")
scrollTo(0)
advance(1)
local from = #ticks()
for _, y in { 10, 20, 29 } do
	scrollTo(y)
	advance(0.25)
end
check(#ticks() == from, `R3 moins d'une demi-rangée : rien ({#ticks() - from})`)
for _, y in { 40, 100, 160 } do
	scrollTo(y)
	advance(0.25)
end
local got = #ticks() - from
check(got == (if ON then 3 else 0), `R4 trois rangées passées : {if ON then "3 tics" else "aucun (coupé, comme avant)"} ({got})`)
if ON then
	local last = ticks()[#ticks()]
	check(last ~= nil and math.abs(last.sound.Volume - 0.18) < 1e-6, `R5 doux : 0,18, soit 0,6 fois le Volume de Clément ({last and last.sound.Volume})`)
	check(last ~= nil and last.sound.PlaybackSpeed == 1, "R6 hauteur inchangée")
end
section("défilement rapide : 40 rangées aller et retour en une seconde")
advance(1)
from = #ticks()
for i = 1, 40 do
	scrollTo(if i % 2 == 0 then 160 else 40)
	advance(0.025)
end
got = #ticks() - from
if ON then
	check(got >= 8 and got <= 12, `R7 jamais plus de 12 par seconde ({got})`)
else
	check(got == 0, `R7 coupé : aucun ({got})`)
end
advance(1)
from = #ticks()
advance(2)
check(#ticks() == from, "R8 immobile : rien, pas de tic en retard")
click(window.CloseButton)
advance(0.5)
scrollTo(0)
check(#ticks() == from, "R9 refermé : aucun son")
summary()
