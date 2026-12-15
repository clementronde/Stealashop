--!nocheck
---------------------------------------------------------------- l914 : bulles payantes à la couleur de leur icône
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

-- Modèle de Clément relevé dans Studio DEV le 15/12 : Button > Shine (ShineFill), Fill, Ring, MultiplierLabel, PricePill.
local BLUE_TOP = Color3.fromHex("BFF0FF")
local BLUE_BOTTOM = Color3.fromHex("1E8FE8")
local ui = folder(ASSETS, "UI")
local MODEL = make("BillboardGui", { Name = "BB_TrainBubblePaid" }, ui)
do
	local button = make("TextButton", { Name = "Button", Text = "" }, MODEL)
	local shine = make("Frame", { Name = "Shine", Visible = false }, button)
	make("UIGradient", { Name = "ShineFill", Rotation = 45, Color = ColorSequence.new(Color3.fromHex("FFF4B0"), Color3.fromHex("F5A300")) }, shine)
	make("UIGradient", { Name = "Fill", Rotation = 90, Color = ColorSequence.new(BLUE_TOP, BLUE_BOTTOM) }, button)
	make("TextLabel", { Name = "MultiplierLabel", Text = "x10" }, button)
	local pill = make("Frame", { Name = "PricePill" }, button)
	make("TextLabel", { Name = "PriceLabel", Text = "99" }, pill)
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
local function rgb(c)
	return { math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255) }
end
local function near(c, r, g, b)
	local v = rgb(c)
	return math.abs(v[1] - r) <= 1 and math.abs(v[2] - g) <= 1 and math.abs(v[3] - b) <= 1
end
local function keys(gradient)
	return gradient.Color.Keypoints
end
local function isBlue(fill)
	local k = keys(fill)
	return #k == 2 and k[1].Value == BLUE_TOP and k[2].Value == BLUE_BOTTOM
end
local function parts(gui)
	local button = gui:FindFirstChild("Button", true)
	return button:FindFirstChild("Fill"), button:FindFirstChild("Shine"), button:FindFirstChild("ShineFill", true)
end

section("T1 ×10 et ×20 : couleur unie de l'icône, immobile")
local g10 = spawn("B10", 10, 19)
local g20 = spawn("B20", 20, 29)
check(g10 ~= nil and g20 ~= nil, "bulles ×10 et ×20 posées")
local fill10, shine10, shineFill10 = parts(g10)
local fill20, shine20 = parts(g20)
if ON then
	-- A855F7 éclairci de 20 % vers le blanc en haut (185, 119, 249), assombri de 30 % en bas (118, 60, 173).
	local k = keys(fill10)
	check(#k == 2 and near(k[1].Value, 185, 119, 249) and near(k[2].Value, 118, 60, 173), `×10 violet ({tostring(k[1].Value)} → {tostring(k[2].Value)})`)
	-- FF3B5C : (255, 98, 125) en haut, (179, 41, 64) en bas.
	local k20 = keys(fill20)
	check(#k20 == 2 and near(k20[1].Value, 255, 98, 125) and near(k20[2].Value, 179, 41, 64), `×20 rouge ({tostring(k20[1].Value)} → {tostring(k20[2].Value)})`)
	check(shine10.Visible == false and shine20.Visible == false, "Shine caché sur ×10 et ×20")
else
	check(isBlue(fill10) and isBlue(fill20), "coupé : fond bleu comme avant")
	check(shine10.Visible == true and shine20.Visible == true, "coupé : Shine visible dès ×10, comme avant")
end
local rot10, rotShine10 = fill10.Rotation, shineFill10.Rotation
advance(1)
if ON then
	check(fill10.Rotation == 90 and rot10 == 90, `×10 immobile (Fill à 90° : {fill10.Rotation})`)
else
	check(math.abs(((shineFill10.Rotation - rotShine10) % 360) - 80) < 2, `coupé : l'éclat tourne de 80° par seconde (+{(shineFill10.Rotation - rotShine10) % 360})`)
end

section("T2 ×50 et ×100 : arc-en-ciel qui tourne en 4 s")
local g50 = spawn("B50", 50, 49)
local g100 = spawn("B100", 100, 79)
local fill50, shine50 = parts(g50)
local fill100, shine100 = parts(g100)
if ON then
	local k50 = keys(fill50)
	check(#k50 == 5 and near(k50[1].Value, 255, 59, 59) and k50[3].Time == 0.5 and near(k50[3].Value, 59, 225, 90) and near(k50[5].Value, 168, 85, 247),
		`×50 : 5 couleurs FF3B3B … 3BE15A à 0,5 … A855F7 ({#k50})`)
	local k100 = keys(fill100)
	check(#k100 == 10 and k100[6].Time == 0.56 and near(k100[6].Value, 255, 59, 59) and near(k100[10].Value, 168, 85, 247),
		`×100 : 10 couleurs, l'arc-en-ciel deux fois ({#k100})`)
	check(fill50.Rotation == 45 and fill100.Rotation == 45, `départ à 45° ({fill50.Rotation}, {fill100.Rotation})`)
	check(shine50.Visible == false and shine100.Visible == false, "Shine caché sur ×50 et ×100")
	advance(1)
	check(math.abs(fill50.Rotation - 135) < 2 and math.abs(fill100.Rotation - 135) < 2, `un quart de tour en 1 s ({fill50.Rotation}, {fill100.Rotation})`)
	advance(3)
	check(math.abs(fill50.Rotation - 45) < 2, `un tour complet en 4 s ({fill50.Rotation})`)
else
	check(isBlue(fill50) and isBlue(fill100) and shine50.Visible == true, "coupé : fond bleu et Shine, comme avant")
end

section("T3 ×7 payante, bulle gratuite et modèle intacts")
local g7 = spawn("B7", 7, 2)
local fill7, shine7 = parts(g7)
check(isBlue(fill7) and shine7.Visible == false, "×7 (pas dans la table) : comme avant")
local free = spawn("F3", 3, nil)
check(free ~= nil and free.Name == "BB_TrainBubble", "bulle gratuite : son modèle, comme avant")
local mFill, mShine = parts(MODEL)
check(isBlue(mFill) and mShine.Visible == false and mFill.Rotation == 90, "modèle de Clément jamais touché")

section("T4 repli (modèle absent)")
MODEL.Parent = nil
local gf = spawn("R20", 20, 29)
local fb = gf and gf:FindFirstChild("Button", true)
local grad = nil
for _, child in fb:GetChildren() do
	if child:IsA("UIGradient") then
		grad = child
	end
end
check(grad ~= nil, "repli posé avec son dégradé")
if ON then
	check(near(keys(grad)[1].Value, 255, 98, 125), `repli ×20 teinté rouge ({tostring(keys(grad)[1].Value)})`)
else
	check(near(keys(grad)[1].Value, 255, 244, 176), `coupé : repli doré comme avant ({tostring(keys(grad)[1].Value)})`)
end

summary(`l914 {VARIANTE}`)
