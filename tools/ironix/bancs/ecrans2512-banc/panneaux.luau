--!nocheck
-- Banc ecrans2512, panneaux des magasins : vrais StoreInfoController, AdvicePanel, Config ; faux Roblox du banc l772. NEAR_ON :
-- StoreInfoNear. Écran 1 920 × 1 080, champ 70 : barre de PV de 440 × 61,3 px, son haut à 70,66 px du point, panneau 8 px plus haut ;
-- à 20 studs de la caméra, 78,66 px = 2,0398 studs (calculé à la main).
SOURCES["shared/Net/Net.luau"] = [[ return { Client = {} } ]]
do
	local key = "shared/Config/Features.luau"
	for name, value in { StoreInfoNear = NEAR_ON, StoreInfoNearDev = false, StoreInfoFar = true } do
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
local info = new("BillboardGui", "BB_StoreInfo", folder(folder(ReplicatedStorage, "Assets"), "UI"))
for _, name in { "StoreName", "HP", "Damage", "Speed" } do new("TextLabel", name, info).Text = name end
if Workspace:FindFirstChild("Terrain") == nil then new("Terrain", "Terrain", Workspace) end
rawget(Workspace, "_props").Terrain = Workspace:FindFirstChild("Terrain")
CAMERA = { CFrame = CFrame.new(0, 0, 0), FieldOfView = 70, ViewportSize = { X = 1920, Y = 1080 } }
rawget(Workspace, "_props").CurrentCamera = CAMERA
local Map = folder(Workspace, "Map")
local function store(name, zone, x)
	local model = new("Model", name, nil)
	-- vitre de 46 × 20,4 dans le plan z = 0, de y = 0,8 à 21,2 ; le joueur est du côté z > 0
	local window = new("Part", "Window", model)
	window.CFrame, window.Size = CFrame.new(x, 11, 0), Vector3.new(46, 20.4, 0.54)
	new("Attachment", "InfoPoint", window).CFrame = CFrame.new(0, 22, 3)
	model:SetAttribute("Zone", zone)
	model.Parent = Map
	addTag(model, "NPCStore")
	return model, window
end
local _, windowA = store("STORE_Z1_Superette", 1, 0)
store("STORE_Z3_MagasinNord", 3, 400)
local alice = new("Player", "Alice", Players)
local playerGui = new("PlayerGui", "PlayerGui", alice)
local character = new("Model", "Alice", Workspace)
local root = new("Part", "HumanoidRootPart", character)
alice.Character = character
rawget(Players, "_props").LocalPlayer = alice
CLIENT_PLAYER = alice
local need = Zones[3].AdvisedDamage
alice:SetAttribute("Damage", need * 0.7) -- entre 50 et 99 % : orange avant
alice:SetAttribute("ShownSpeed", Zones[3].SpeedRequired)
local Infos = requireModule(InfoModule, "client")
local function frames(seconds)
	for _ = 1, math.floor(seconds * 60 + 0.5) do
		advance(1 / 60)
		HEARTBEAT:Fire(1 / 60)
	end
end
local function at(x, y, z, seconds)
	root.CFrame = CFrame.new(x, y, z)
	frames(seconds or 1.5)
end
local function gui(name) return playerGui:FindFirstChild("BB_StoreInfo_" .. name) end
local function shown()
	local list = {}
	for _, g in playerGui:GetChildren() do
		if g.Enabled then table.insert(list, g.Name) end
	end
	return table.concat(list, " ")
end
local A, B = "BB_StoreInfo_STORE_Z1_Superette", "BB_StoreInfo_STORE_Z3_MagasinNord"
root.CFrame = CFrame.new(0, 3, 60)
taskLib.spawn(Infos.Start)
frames(0.5)
if not NEAR_ON then
	print("== coupé : comme avant")
	for _, name in { "STORE_Z1_Superette", "STORE_Z3_MagasinNord" } do
		local g = gui(name)
		check(g.Enabled == true and g.MaxDistance == 160 and g.Adornee ~= nil and g.Adornee.Name == "InfoPoint" and g.StudsOffset == Vector3.new(0, 0, 8) and g.AlwaysOnTop == false, `{name} : à l'InfoPoint, vu à 160 studs`)
	end
	check(gui("STORE_Z3_MagasinNord").Damage.TextColor3 == Advice.Colors.Orange, "force à 70 % : orange")
	at(0, 3, 10)
	check(shown() == A .. " " .. B and Workspace.Terrain:FindFirstChild("BB_StoreInfo_Aim") == nil, "de près : rien ne bouge")
else
	print("== de loin : rien")
	check(shown() == "", `au milieu de la rue, à 60 studs : aucun panneau ({shown()})`)
	at(0, 3, 20.5)
	check(shown() == "", "à 20,2 studs de la vitre : toujours rien")
	print("== de près")
	CAMERA.CFrame = CFrame.new(5, 6, 20.27) -- regarde vers −Z, à 20 studs de la face avant de la vitre (z = 0,27)
	at(5, 3, 15)
	check(shown() == A, `à 15 studs : le panneau de ce magasin seul ({shown()})`)
	local g = gui("STORE_Z1_Superette")
	local p = g.Adornee.Position
	check(math.abs(p.X - 5) < 1e-3 and math.abs(p.Y - 6) < 1e-3 and math.abs(p.Z - 0.27) < 1e-3, `accroché à la vitre devant le joueur, 3 studs au-dessus de lui ({p.X}, {p.Y}, {p.Z})`)
	check(math.abs(g.StudsOffset.Y - 2.0398) < 2e-3 and g.StudsOffset.X == 0 and g.StudsOffset.Z == 0, `8 px au-dessus de la barre de PV ({g.StudsOffset.Y} studs)`)
	check(g.AlwaysOnTop == true and g.MaxDistance == math.huge, "jamais coupé par la façade")
	check(g.StoreName.Text ~= "StoreName" and g.Damage.Text ~= "Damage", `textes : {g.StoreName.Text}, {g.Damage.Text}`)
	at(30, 3, 15)
	p = g.Adornee.Position
	check(math.abs(p.X - 23) < 1e-3, `au bout de la vitre : il s'arrête au bord ({p.X})`)
	windowA:SetAttribute("HiddenInsideLocal", true)
	frames(0.3)
	check(shown() == "", "vitrine cachée au joueur (dans le magasin) : rien, comme la barre")
	windowA:SetAttribute("HiddenInsideLocal", nil)
	windowA:SetAttribute("Broken", true)
	frames(0.3)
	check(shown() == "", "vitrine cassée : plus de panneau")
	windowA:SetAttribute("Broken", false)
	frames(0.3)
	check(shown() == A, "vitrine refaite : il revient")
	at(400, 3, 12)
	check(shown() == B, `devant un autre magasin : le sien seul ({shown()})`)
	g = gui("STORE_Z3_MagasinNord")
	check(g.Damage.TextColor3 == Advice.Colors.Red and g.Speed.TextColor3 == Advice.Colors.Green, "force à 70 % : rouge ; vitesse atteinte : verte")
	alice:SetAttribute("Damage", need)
	advance(0.1)
	check(g.Damage.TextColor3 == Advice.Colors.Green, "force atteinte : verte tout de suite")
	print("== tuto : le panneau d'avant guide le débutant")
	alice:SetAttribute("TutorialStep", 1)
	at(0, 3, 60)
	for _, name in { "STORE_Z1_Superette", "STORE_Z3_MagasinNord" } do
		g = gui(name)
		check(g ~= nil and g.Enabled == true and g.MaxDistance == 160 and g.Adornee ~= nil and g.Adornee.Name == "InfoPoint" and g.StudsOffset == Vector3.new(0, 0, 8), `{name} : de loin, à l'InfoPoint`)
	end
	alice:SetAttribute("Damage", need * 0.7)
	advance(0.1)
	check(gui("STORE_Z3_MagasinNord").Damage.TextColor3 == Advice.Colors.Orange, "couleurs d'avant (orange)")
	alice:SetAttribute("TutorialStep", 0)
	frames(0.5)
	check(shown() == "", "tuto fini : plus rien de loin")
	at(0, 3, 10)
	check(shown() == A, "et de près, il se montre")
	character:Destroy()
	alice.Character = nil
	frames(0.5)
	check(shown() == "", "mort, personnage absent : rien")
	check(not logHas("attempt", "WARN"), "aucune erreur")
end
summary()
