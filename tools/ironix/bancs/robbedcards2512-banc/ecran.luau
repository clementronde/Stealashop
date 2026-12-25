---------------------------------------------------------------- robbedcards2512 : les écrans (collé après hautecran/scene.luau, qui a posé ceux d'avant)
-- NOUVEAU : l'écran « boutique braquée » de Clément, pas encore posé. Tailles supposées d'après sa note du 25/12 (haut_ecran_braquage
-- _transitions) : au téléphone, UI_LockTrap.Banner est posé à 101 px, sous les cartes ; cartes 6 px sous le bandeau.
BANDEAU = if PC then { y = 8, w = 560, h = 84 } else { y = 3, w = 300, h = 44 } -- bas : 92 ; 47
CARTES = if PC then { y = 98, h = 60 } else { y = 53, h = 42 } -- bas : 158 ; 95
VERROU_Y = if PC then 166 else 101
local V = Vector2.new
function nouvelleAlerte()
	local gui = new("ScreenGui", { Name = "UI_TheftAlert", Enabled = false, ResetOnSpawn = true, IgnoreGuiInset = true })
	local banner = new("Frame", { Name = "Banner", AnchorPoint = V(0.5, 0), Position = UDim2.new(0.5, 0, 0, BANDEAU.y), Size = UDim2.fromOffset(BANDEAU.w, BANDEAU.h), BackgroundTransparency = 1 }, gui)
	new("TextLabel", { Name = "Title", Text = "YOUR SHOP IS BEING ROBBED!", Size = UDim2.fromScale(0.7, 1) }, banner)
	local plate = new("Frame", { Name = "TimerPlate", Visible = false, Position = UDim2.fromScale(0.82, 0.2), Size = UDim2.fromScale(0.15, 0.6) }, banner)
	new("TextLabel", { Name = "Timer", Text = "00s", Size = UDim2.fromScale(1, 1) }, plate)
	return gui
end
function nouvellesCartes()
	local gui = new("ScreenGui", { Name = "UI_Wanted", Enabled = false, ResetOnSpawn = true, IgnoreGuiInset = true })
	local list = new("Frame", { Name = "List", AnchorPoint = V(0.5, 0), Position = UDim2.new(0.5, 0, 0, CARTES.y), Size = UDim2.new(1, 0, 0, CARTES.h), BackgroundTransparency = 1 }, gui)
	new("UIListLayout", { Padding = { Scale = 0, Offset = 6 } }, list)
	local card = new("Frame", { Name = "Template", Visible = false, SizeConstraint = Enum.SizeConstraint.RelativeYY, Size = UDim2.fromScale(2.4, 1), BackgroundTransparency = 1 }, list)
	card:SetAttribute("NormalSize", UDim2.fromScale(2.4, 1))
	card:SetAttribute("WideSize", UDim2.fromScale(3.1, 1))
	new("ImageLabel", { Name = "Avatar", Size = UDim2.fromScale(0.3, 0.8) }, card)
	local name = new("TextLabel", { Name = "PlayerName", Text = "PLAYER", TextScaled = true, Size = UDim2.fromScale(0.6, 0.3), Position = UDim2.fromScale(0.35, 0.1) }, card)
	new("UITextSizeConstraint", { MinTextSize = 1, MaxTextSize = 40 }, name)
	local holding = new("Frame", { Name = "Holding", Visible = false, Size = UDim2.fromScale(0.2, 0.8) }, card)
	new("ImageLabel", { Name = "ItemIcon" }, holding)
	new("ImageLabel", { Name = "Cross", Visible = false, AnchorPoint = V(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.3, 0.8) }, card)
	local more = new("Frame", { Name = "More", Visible = false, LayoutOrder = 999, SizeConstraint = Enum.SizeConstraint.RelativeYY, Size = UDim2.fromScale(1, 1) }, list)
	new("TextLabel", { Name = "Label" }, more)
	return gui
end
function verrou()
	local gui = new("ScreenGui", { Name = "UI_LockTrap", Enabled = false, ResetOnSpawn = false, IgnoreGuiInset = true })
	local banner = new("Frame", { Name = "Banner", AnchorPoint = V(0.5, 0), Position = UDim2.new(0.5, 0, 0, VERROU_Y), Size = UDim2.fromOffset(BANDEAU.w, BANDEAU.h) }, gui)
	new("TextLabel", { Name = "Message", Text = "", Size = UDim2.fromScale(0.7, 1) }, banner)
	new("TextLabel", { Name = "Timer", Text = "", Size = UDim2.fromScale(0.2, 1), Position = UDim2.fromScale(0.8, 0) }, banner)
	return gui
end
function remplace(gui) -- à la place de l'écran du même nom ; rend l'écran
	local before = PLAYER_GUI:FindFirstChild(gui.Name)
	if before then before:Destroy() end
	gui.Parent = PLAYER_GUI
	return gui
end
if NOUVEAU then
	OBJ.Theft = remplace(nouvelleAlerte()).Banner
	OBJ.Wanted = remplace(nouvellesCartes()).List
end
if VERROU ~= "V0" then remplace(verrou()) end
moduleScript(CONTROLLERS, "LockTrapController", "client/Controllers/LockTrapController.luau")
P2 = new("Player", { Name = "Bob", UserId = 55, DisplayName = "Bob" })
P2.Parent = Players
IMAGE = 1 / 30
function lance(names)
	for _, name in names do
		C[name] = requireModule(CONTROLLERS:FindFirstChild(name), "client")
		if C[name].Init then C[name].Init() end
		taskLib.spawn(C[name].Start)
	end
end
