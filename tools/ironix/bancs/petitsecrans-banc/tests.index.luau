--!nocheck
-- L-930 : la hauteur du canevas de List suit le contenu réel, avec 6 ou 7 zones. Le faux Roblox ne met rien en page : le banc pose
-- UIListLayout.AbsoluteContentSize lui-même (une section fait 0,51777 × 0,984772 de large environ ; hauteurs en littéraux).
advance(1000)
startServer()
for zone = 1, 7 do
	make("Decal", { Name = `UI_Icon_Zone{zone}`, Texture = `rbxassetid://{9200 + zone}` }, ICONS)
end
local ada = join("Ada", newProfile())
local playerGui = ada:FindFirstChild("PlayerGui")
local gui = buildIndexF2RGui(playerGui, "UI_Index")
local list = gui.Root.Window.Body.Panel.List
local layout = make("UIListLayout", { Name = "UIListLayout", AbsoluteContentSize = Vector2.new(0, 0) }, list)
list.CanvasSize = UDim2.new(0, 0, 0, 0)
list.AutomaticCanvasSize = "Enum.AutomaticSize.Y"
list.AbsoluteWindowSize = Vector2.new(400, 300)
list.AbsoluteCanvasSize = Vector2.new(400, 300)
list.AbsolutePosition = Vector2.new(0, 0)
list.ZoneSection.Cards.AbsolutePosition = Vector2.new(0, 0)
list.ZoneSection.Cards.AbsoluteSize = Vector2.new(0, 0)
local hud = make("ScreenGui", { Name = "UI_HUD", ResetOnSpawn = false })
local rail = make("Frame", { Name = "LeftRail" }, hud)
make("TextButton", { Name = "IndexButton", Text = "" }, rail)
hud.Parent = playerGui
advance(1.5)
startClient(ada)
advance(0.5)
click(hud.LeftRail.IndexButton)
advance(0.5)

section(`canevas de l'Index ({SCENARIO})`)
check(gui.Enabled == true, "Index ouvert")
local sections, most = 0, 0
for _, child in list:GetChildren() do
	if string.match(child.Name, "^Zone_%d$") then
		sections += 1
		local cards = 0
		for _, card in child.Cards:GetChildren() do
			if string.sub(card.Name, 1, 5) == "Item_" then
				cards += 1
			end
		end
		most = math.max(most, cards)
	end
end
local ZONES = if SCENARIO == "zone7" then 7 else 6
check(sections == ZONES, `{ZONES} sections de zone (lu {sections})`)
check(most == 12, `12 cartes au plus par zone, 3 rangées de 4 (lu {most})`)
local function canvas()
	return list.CanvasSize.Y.Offset, list.AutomaticCanvasSize
end
-- 204,2 px par section : 6 sections = 1225,2 -> 1226 ; 7 sections = 1429,4 -> 1430.
local CONTENT = if ZONES == 7 then 1429.4 else 1225.2
local WANTED = if ZONES == 7 then 1430 else 1226
layout.AbsoluteContentSize = Vector2.new(400, CONTENT)
advance(0.1)
local height, auto = canvas()
if ON then
	check(height == WANTED, `canevas = {WANTED} px, la dernière zone entière (lu {height})`)
	check(auto == "Enum.AutomaticSize.None", `AutomaticCanvasSize coupé (lu {auto})`)
	layout.AbsoluteContentSize = Vector2.new(300, 919.1) -- téléphone tourné, fenêtre plus étroite
	advance(0.1)
	check(canvas() == 920, `contenu rétréci : 920 px (lu {(canvas())})`)
	layout.AbsoluteContentSize = Vector2.new(400, CONTENT)
	advance(0.1)
	click(gui.Root.Window.CloseButton)
	advance(1)
	click(hud.LeftRail.IndexButton)
	advance(0.5)
	check(canvas() == WANTED, `refermé puis rouvert : {WANTED} px (lu {(canvas())})`)
else
	check(height == 0 and auto == "Enum.AutomaticSize.Y", `coupé : CanvasSize et AutomaticCanvasSize de l'écran intacts (lu {height}, {auto})`)
end
check(not logHas("IndexController", "WARN", "client"), "aucun avertissement d'IndexController")
summary(`index {SCENARIO}`)
