--!nocheck
---------------------------------------------------------------- hud1612-bulle : bulles payantes à la couleur de leur icône
-- Vrai BubbleController ; le serveur est simulé par les écoutes du faux Net (BubbleSpawn(id, N, durée, prix)).
local ON = VARIANTE == "on"
do -- GuiService absent du faux Roblox d'a39 : ajouté pour ce contrôleur (comme robuxbulles)
	local base = games.client
	local guiService = { ReducedMotionEnabled = false }
	games.client = {
		GetService = function(_self, name)
			if name == "GuiService" then
				return guiService
			end
			return base:GetService(name)
		end,
		IsLoaded = function()
			return true
		end,
		Loaded = base.Loaded,
	}
end

-- Modèle de Clément : Button > Fill, MultiplierLabel (contour noir), liseré jaune (Ring), PricePill.
local YELLOW = Color3.fromHex("FFD34D")
local ui = folder(ASSETS, "UI")
local MODEL = make("BillboardGui", { Name = "BB_TrainBubblePaid" }, ui)
do
	local button = make("TextButton", { Name = "Button", Text = "" }, MODEL)
	make("UIGradient", { Name = "Fill", Rotation = 90 }, button)
	make("UIStroke", { Name = "Ring", Color = YELLOW, Thickness = 4 }, button)
	-- Contour extérieur du vrai modèle (relevé dans le DEV v2641, 17/12) : RimOuter > RimOuterStroke #8A4B00.
	local rim = make("Frame", { Name = "RimOuter" }, button)
	make("UIStroke", { Name = "RimOuterStroke", Color = Color3.fromHex("8A4B00"), Thickness = 2 }, rim)
	local label = make("TextLabel", { Name = "MultiplierLabel", Text = "x10" }, button)
	make("UIStroke", { Name = "LabelStroke", Color = Color3.fromHex("000000"), Thickness = 2 }, label)
	local pill = make("Frame", { Name = "PricePill" }, button)
	make("UIStroke", { Name = "PillStroke", Color = Color3.fromHex("FFC107"), Thickness = 2 }, pill)
	make("TextLabel", { Name = "PriceLabel", Text = "99" }, pill)
end
local FREE = make("BillboardGui", { Name = "BB_TrainBubble" }, ui)
do
	local button = make("TextButton", { Name = "Button", Text = "" }, FREE)
	make("UIStroke", { Name = "Ring", Color = YELLOW, Thickness = 4 }, button)
	make("TextLabel", { Name = "MultiplierLabel", Text = "x2" }, button)
end

startClient()
moduleScript(CONTROLLERS, "BubbleController", "client/Controllers/BubbleController.luau")
local Bubble = clientModule("BubbleController")
Bubble.Start()
flush()
check(type(NET_HANDLERS.BubbleSpawn) == "function", "BubbleController écoute BubbleSpawn")

local function spawn(id, n, price)
	local before = {}
	for _, gui in PLAYER_GUI:GetChildren() do
		before[gui] = true
	end
	NET_HANDLERS.BubbleSpawn(id, n, 30, price)
	flush()
	for _, gui in PLAYER_GUI:GetChildren() do
		if not before[gui] and gui:IsA("BillboardGui") then
			return gui
		end
	end
	return nil
end
local function strokes(gui)
	local list = {}
	for _, d in gui:GetDescendants() do
		if d:IsA("UIStroke") then
			list[d.Name] = d
		end
	end
	return list
end

section("T1 bulle payante, modèle de Clément")
local paid = spawn("B10", 10, 19)
check(paid ~= nil, "bulle payante posée")
local s = strokes(paid)
if ON then
	check(s.Ring.Enabled == false, "allumé : le liseré jaune (Ring) est éteint")
	check(s.PillStroke.Enabled == false, "allumé : le liseré jaune-orangé de la pastille de prix est éteint aussi (teinte 0,12)")
	check(s.LabelStroke.Enabled ~= false, "allumé : le contour noir du ×N reste")
	check(s.RimOuterStroke.Enabled == false, "allumé : le contour extérieur #8A4B00 (« rouge », L-935 point 29) est éteint")
else
	check(s.Ring.Enabled ~= false and s.PillStroke.Enabled ~= false and s.LabelStroke.Enabled ~= false, "coupé : tous les contours restent, comme avant")
end

section("T2 bulle gratuite et modèle intacts")
local free = spawn("F2", 2, nil)
check(free ~= nil and free.Name == "BB_TrainBubble" and strokes(free).Ring.Enabled ~= false, "bulle gratuite : son contour reste, dans tous les cas")
check(strokes(MODEL).Ring.Enabled ~= false and strokes(MODEL).PillStroke.Enabled ~= false and strokes(MODEL).RimOuterStroke.Enabled ~= false, "le modèle de Clément n'est jamais touché")

section("T3 repli (modèle absent)")
MODEL.Parent = nil
local fb = spawn("R20", 20, 29)
check(fb ~= nil, "repli posé")
local yellow, blackOk = 0, true
for _, d in fb:GetDescendants() do
	if d:IsA("UIStroke") then
		local h = d.Color:ToHSV()
		if d.Enabled ~= false and h >= 0.1 and h <= 0.17 then
			yellow += 1
		end
	end
end
if ON then
	check(yellow == 0, `allumé : aucun liseré jaune actif sur le repli doré ({yellow})`)
else
	check(yellow >= 1, `coupé : le repli garde son liseré doré, comme avant ({yellow})`)
end

summary(`hud1612-bulle {VARIANTE}`)
