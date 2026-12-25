--!nocheck
-- Banc panneaudoux2512 : voir run.sh. Attentes à la main : 0,20 s Quad Out, fondu de 0,18 s, images de 1/60 s.
-- Compléments du faux Roblox : Vector2, tailles et transparences.
do
	local V2 = { __div = function(a, b) return Vector2.new(a.X / b, a.Y / b) end }
	Vector2 = { new = function(x, y) return setmetatable({ X = x, Y = y }, V2) end }
	UDim2 = { new = function(xs, xo, ys, yo) return { X = { Scale = xs, Offset = xo }, Y = { Scale = ys, Offset = yo } } end }
end
PROPS.BillboardGui.Size, PROPS.BillboardGui.SizeOffset = UDim2.new(0, 0, 0, 0), Vector2.new(0, 0)
for class, extra in { Frame = {}, TextLabel = { TextTransparency = 0, TextStrokeTransparency = 1, BackgroundTransparency = 1 }, ImageLabel = { ImageTransparency = 0, BackgroundTransparency = 1 } } do
	PROPS[class].BackgroundTransparency = 0
	for key, value in extra do PROPS[class][key] = value end
end
SOURCES["shared/Net/Net.luau"] = [[ return { Client = {} } ]]
do
	local key = "shared/Config/Features.luau"
	for name, value in { StoreInfoNear = true, StoreInfoNearDev = false, StoreInfoFar = true } do
		local text, n = string.gsub(SOURCES[key], "\n\t" .. name .. " = %a+,", "\n\t" .. name .. " = " .. tostring(value) .. ",")
		assert(n == 1, name)
		SOURCES[key] = text
	end
end
PROPS.TextLabel.TextColor3 = Color3.new(1, 1, 1)
local Shared = folder(ReplicatedStorage, "Shared")
do
	local keys = {}
	for key in SOURCES do
		if string.sub(key, 1, 7) == "shared/" then table.insert(keys, key) end
	end
	table.sort(keys)
	for _, key in keys do
		local bits = string.split(string.sub(key, 8), "/")
		local parent = Shared
		for i = 1, #bits - 1 do parent = parent:FindFirstChild(bits[i]) or folder(parent, bits[i]) end
		moduleScript(parent, string.gsub(bits[#bits], "%.luau$", ""), key)
	end
end
local Controllers = folder(folder(StarterPlayerScripts, "Client"), "Controllers")
local InfoModule = moduleScript(Controllers, "StoreInfoController", "client/Controllers/StoreInfoController.luau")
local Zones = requireModule(Shared.Config.Zones, "client")
local Advice = requireModule(Shared.AdvicePanel, "client")
local function new(class, name, parent)
	local inst = InstanceAPI.new(class)
	inst.Name = name
	if parent then inst.Parent = parent end
	return inst
end
for key, value in { StudsOffset = Vector3.new(0, 0, 8), Adornee = NONE, ResetOnSpawn = true, MaxDistance = 80, Enabled = true, AlwaysOnTop = false } do
	PROPS.BillboardGui[key] = value
end
PROPS.Attachment.Position = Vector3.new(0, 0, 0)
-- Modèle de Clément : 6 × 1,4 studs, son bas au point (SizeOffset 0,5), un fond, une icône, un contour.
local info = new("BillboardGui", "BB_StoreInfo", folder(folder(ReplicatedStorage, "Assets"), "UI"))
info.Size, info.SizeOffset = UDim2.new(6, 40, 1.4, 20), Vector2.new(0, 0.5)
if MODE == "doux" then
	info:SetAttribute("ValuesOnly", true)
end
local card = new("Frame", "Card", info)
card.BackgroundTransparency = 0.2
for _, name in { "StoreName", "HP", "Damage", "Speed" } do new("TextLabel", name, card).Text = name end
new("ImageLabel", "Icon", card).ImageTransparency = 0
if Workspace:FindFirstChild("Terrain") == nil then new("Terrain", "Terrain", Workspace) end
rawget(Workspace, "_props").Terrain = Workspace:FindFirstChild("Terrain")
CAMERA = { CFrame = CFrame.new(0, 6, 40), FieldOfView = 70, ViewportSize = { X = 1920, Y = 1080 } }
rawget(Workspace, "_props").CurrentCamera = CAMERA
local Map = folder(Workspace, "Map")
local function store(name, zone, x)
	local model = new("Model", name, nil)
	local window = new("Part", "Window", model)
	window.CFrame, window.Size = CFrame.new(x, 11, 0), Vector3.new(46, 20.4, 0.54)
	new("Attachment", "InfoPoint", window).CFrame = CFrame.new(0, 22, 3)
	model:SetAttribute("Zone", zone)
	model.Parent = Map
	addTag(model, "NPCStore")
	return model, window
end
local storeA, windowA = store("STORE_Z1_Superette", 1, 0)
local storeB = store("STORE_Z3_MagasinNord", 3, 60) -- 14 studs entre les deux vitres
local alice = new("Player", "Alice", Players)
local playerGui = new("PlayerGui", "PlayerGui", alice)
local character = new("Model", "Alice", Workspace)
local root = new("Part", "HumanoidRootPart", character)
alice.Character = character
rawget(Players, "_props").LocalPlayer = alice
CLIENT_PLAYER = alice
local Infos = requireModule(InfoModule, "client")
local function frame()
	advance(1 / 60)
	HEARTBEAT:Fire(1 / 60)
end
local function frames(seconds)
	for _ = 1, math.floor(seconds * 60 + 0.5) do frame() end
end
local function gui(name) return playerGui:FindFirstChild("BB_StoreInfo_" .. name) end
local A, B = nil, nil
local function jusqua(test) -- images jusqu'à `test`, 1 s au plus
	for n = 1, 60 do
		frame()
		if test() then return n end
	end
	return nil
end
local function near(a, b, eps) return math.abs(a - b) <= (eps or 1e-6) end
local function sized(g, s) -- taille du modèle × s, sans que son centre bouge (0,5 × la hauteur du modèle au-dessus du point)
	local size = g.Size
	return near(size.X.Scale, 6 * s) and near(size.X.Offset, 40 * s) and near(size.Y.Scale, 1.4 * s) and near(size.Y.Offset, 20 * s) and near(g.SizeOffset.Y * size.Y.Scale, 0.7)
end
local function opacity(g, a) -- fond à 0,2 et icône à 0 de transparence dans le modèle
	return near(g.Card.BackgroundTransparency, 1 - 0.8 * a) and near(g.Card.Icon.ImageTransparency, 1 - a) and near(g.Card.Damage.TextTransparency, 1 - a)
end
local function points()
	local n = 0
	for _, child in Workspace.Terrain:GetChildren() do n += if child.Name == "BB_StoreInfo_Aim" then 1 else 0 end
	return n
end
root.CFrame = CFrame.new(0, 3, 60)
taskLib.spawn(Infos.Start)
frames(0.5)
A, B = gui("STORE_Z1_Superette"), gui("STORE_Z3_MagasinNord")
local strength, speed = Advice.strengthText(Zones[3]), Advice.speedText(Zones[3])
check(string.sub(strength, 1, 9) == "Strength " and string.sub(speed, 1, 6) == "Speed ", `textes d'aujourd'hui : {strength}, {speed}`)

if MODE == "ancien" then
	print("== sans l'attribut : exactement comme avant")
	check(B.Card.Damage.Text == strength and B.Card.Speed.Text == speed, `textes entiers ({B.Card.Damage.Text}, {B.Card.Speed.Text})`)
	root.CFrame = CFrame.new(0, 3, 10)
	check(jusqua(function() return A.Enabled end) ~= nil and sized(A, 1), "il se montre d'un coup, à sa taille")
	frames(0.1)
	check(sized(A, 1) and opacity(A, 1) and points() == 1, "ni taille, ni transparence touchées, un seul point d'accroche")
	root.CFrame = CFrame.new(60, 3, 10)
	check(jusqua(function() return B.Enabled end) ~= nil and A.Enabled == false and sized(B, 1), "l'autre magasin : le premier retiré dans la même image")
	root.CFrame = CFrame.new(60, 3, 60)
	check(jusqua(function() return not B.Enabled end) ~= nil and opacity(B, 1), "de loin : retiré d'un coup")
	check(not logHas("attempt", "WARN"), "aucune erreur")
	summary()
	return
end

print("== le nombre seul")
check("Strength " .. B.Card.Damage.Text == strength and "Speed " .. B.Card.Speed.Text == speed, `« {B.Card.Damage.Text} », « {B.Card.Speed.Text} »`)
check(B.Card.StoreName.Text ~= "StoreName" and B.Card.HP.Text ~= "HP", "nom et PV écrits comme avant")
print("== il grossit depuis son centre en 0,20 s (12 images), Quad Out")
root.CFrame = CFrame.new(0, 3, 10)
check(jusqua(function() return A.Enabled end) ~= nil and sized(A, 1 - (11 / 12) ^ 2), `première image : 16 % ({A.Size.Y.Scale / 1.4})`)
for _ = 1, 5 do frame() end
check(sized(A, 0.75), `à 0,10 s : 75 % ({A.Size.Y.Scale / 1.4})`)
for _ = 1, 6 do frame() end
check(sized(A, 1) and near(A.SizeOffset.Y, 0.5) and opacity(A, 1), `à 0,20 s : le modèle exact ({A.Size.Y.Scale / 1.4})`)
print("== de loin : fondu de 0,18 s")
root.CFrame = CFrame.new(0, 3, 60)
check(jusqua(function() return A.Card.BackgroundTransparency > 0.2 + 1e-9 end) ~= nil and A.Enabled, "il commence à s'effacer")
for _ = 1, 4 do frame() end -- 5 images : 0,0833 s sur 0,18
check(A.Enabled and near(A.Card.Icon.ImageTransparency, 0.462963, 1e-4) and near(A.Card.BackgroundTransparency, 0.570370, 1e-4) and sized(A, 1), `à 0,083 s : 46 % effacé, même taille ({A.Card.Icon.ImageTransparency})`)
for _ = 1, 6 do frame() end
check(A.Enabled == false and opacity(A, 1), "à 0,18 s : retiré, transparences du modèle remises")
print("== un magasin en remplace un autre")
root.CFrame = CFrame.new(0, 3, 10)
frames(0.6)
check(A.Enabled and not B.Enabled and sized(A, 1), "devant le premier")
root.CFrame = CFrame.new(60, 3, 10)
check(jusqua(function() return B.Enabled end) ~= nil and A.Enabled, "le nouveau entre pendant que l'ancien sort")
local before = A.Adornee.Position
for _ = 1, 5 do frame() end
check(A.Enabled and A.Adornee ~= B.Adornee and near((A.Adornee.Position - before).Magnitude, 0, 1e-3) and near(B.Adornee.Position.X, 60, 1e-3), `chacun à sa place ({A.Adornee.Position.X}, {B.Adornee.Position.X})`)
frames(0.3)
check(B.Enabled and not A.Enabled and sized(B, 1) and opacity(B, 1) and opacity(A, 1), "puis le nouveau seul, entier")
print("== vitrine cassée, tuto, magasin parti pendant la sortie")
root.CFrame = CFrame.new(0, 3, 10)
frames(0.6)
windowA:SetAttribute("Broken", true)
frame()
check(A.Enabled and A.Card.Icon.ImageTransparency > 0, "cassée : il s'efface tout de suite")
windowA:SetAttribute("Broken", false)
frame()
frame()
check(A.Enabled and sized(A, 1), "refaite pendant sa sortie : il revient sans repartir de zéro")
frames(0.4)
check(opacity(A, 1), "et redevient entier")
windowA:SetAttribute("Broken", true)
frames(0.4)
check(A.Enabled == false and opacity(A, 1), "cassée pour de bon : plus de panneau")
windowA:SetAttribute("Broken", false)
frames(0.6)
root.CFrame = CFrame.new(60, 3, 10)
jusqua(function() return B.Enabled end)
alice:SetAttribute("TutorialStep", 1)
advance(0.1)
A, B = gui("STORE_Z1_Superette"), gui("STORE_Z3_MagasinNord")
frames(0.4)
check(A.Enabled and B.Enabled and sized(A, 1) and sized(B, 1) and opacity(A, 1) and A.Adornee.Name == "InfoPoint" and points() == 0, `tuto : les panneaux de loin d'avant, entiers, aucun point qui traîne ({points()})`)
check("Strength " .. B.Card.Damage.Text == strength, "avec le nombre seul")
alice:SetAttribute("TutorialStep", 0)
root.CFrame = CFrame.new(0, 3, 10)
frames(0.6)
A = gui("STORE_Z1_Superette")
check(A.Enabled and sized(A, 1), "tuto fini : de près de nouveau")
root.CFrame = CFrame.new(60, 3, 10)
jusqua(function() return gui("STORE_Z3_MagasinNord").Enabled end)
storeA:Destroy()
frames(0.5)
check(points() <= 1, `magasin parti pendant sa sortie : son point part avec lui ({points()})`)
check(not logHas("attempt", "WARN"), "aucune erreur")
summary()
