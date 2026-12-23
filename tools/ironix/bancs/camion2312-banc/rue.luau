--!nocheck
-- La rue (repères TruckSpawn lus dans le DEV le 23/12), le camion avec ses portes, l'écran de Clément, le joueur et sa caméra.
local function spawnAt(zone, x, lookZ)
	local p = Vector3.new(x, 0, 0)
	local mark = make("Part", { Name = "TruckSpawn_Repere", Anchored = true, CanCollide = false, CanQuery = false, Size = Vector3.new(1, 1, 1), CFrame = CFrame.lookAt(p, p + Vector3.new(0.866025, 0, lookZ)) }, MAP)
	mark:SetAttribute("Zone", zone)
	addTag(mark, "TruckSpawn")
	return mark
end
SPAWNS = { [1] = spawnAt(1, 89.9, 0.5), [2] = spawnAt(2, 235.2, -0.5), [3] = spawnAt(3, 425.7, -0.5), [4] = spawnAt(4, 643.2, -0.5) }

-- Portes arrière (Piece_21 : les deux vantaux et une charnière chacun), à l'arrière (+Z) de la caisse ; gyrophare ; caisses.
for index, name in { "RearDoor_L", "RearDoor_R" } do
	local side = if index == 1 then -1 else 1
	local piece = make("Model", { Name = "Piece_2" .. index }, TRUCK_ASSET:FindFirstChild("Pieces"))
	make("Part", { Name = name, Anchored = true, Size = Vector3.new(6, 14, 0.4), CFrame = CFrame.new(side * 3.1, 8, 17.2) }, piece)
	make("Part", { Name = "Bolt", Anchored = true, Size = Vector3.new(0.5, 0.5, 0.5), CFrame = CFrame.new(side * 1, 8, 17.5) }, piece)
end
make("Part", { Name = "Beacon", Anchored = true, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(0, 15, -12) }, TRUCK_ASSET:FindFirstChild("Pieces"))
for _, name in { "BOX_Rare", "BOX_Epic", "BOX_Legendary" } do
	local box = make("Model", { Name = name }, ASSETS)
	box.PrimaryPart = make("Part", { Name = "Body", Anchored = false, Size = Vector3.new(2, 1, 1.5), CFrame = CFrame.new(0, 500, 0) }, box)
	addTag(box, "Colis")
end
local soundsFolder = folder(ASSETS, "Sounds")
for _, name in { "SFX_TruckHit", "SFX_TruckAlarm", "SFX_TruckArrive", "SFX_TruckBrake" } do
	make("Sound", { Name = name, PlaybackSpeed = 1, Looped = false }, soundsFolder)
end
Workspace.Terrain = make("Part", { Name = "Terrain", CanQuery = false, CFrame = CFrame.new(0, -900, 0) }, Workspace)

-- Camera : pas une pièce, ses enfants ne sont pas dans la rue.
CAMERA = make("Camera", { Name = "Camera", CameraType = "Enum.CameraType.Custom", FieldOfView = 70, ViewportSize = Vector2.new(844, 390) }, Workspace)
Workspace.CurrentCamera = CAMERA

-- L'écran de Clément, comme sa pose (tools/clement/ui_camion_scene_pose_2026-12-23.luau) : tout éteint.
function buildScreen(playerGui)
	local gui = make("ScreenGui", { Name = "UI_TruckGuide", Enabled = false })
	for k, v in { ScalePhone = 1, ScaleLarge = 1.2, ScaleFull = 1.6 } do gui:SetAttribute(k, v) end
	local scene = make("Frame", { Name = "Scene", Visible = false }, gui)
	make("TextButton", { Name = "SkipHit" }, scene)
	make("TextLabel", { Name = "SkipLabel", Text = "TAP TO SKIP" }, scene)
	local function block(name, parent, visible)
		local box = make("Frame", { Name = name, Visible = visible }, parent)
		make("UIScale", { Name = "DeviceScale", Scale = 1 }, box)
		local pop = make("Frame", { Name = "Pop" }, box)
		make("UIScale", { Name = "PopScale", Scale = 1 }, pop)
		return pop, box
	end
	local banner = block("Banner", scene, false)
	make("Frame", { Name = "FaceIncoming", Visible = true }, banner)
	make("Frame", { Name = "FaceCrash", Visible = false }, banner)
	make("TextLabel", { Name = "EventTitle", Text = "TRUCK INCOMING!" }, banner)
	make("TextLabel", { Name = "EventText", Text = "ZONE 3" }, banner)
	local prompt = block("Prompt", scene, false)
	make("TextLabel", { Name = "CratesText", Text = "CRATES INSIDE!" }, prompt)
	make("TextLabel", { Name = "HitText", Text = "HIT THE TRUCK!", Visible = false }, prompt)
	local bat = make("Frame", { Name = "Bat", Visible = false }, scene)
	make("UIScale", { Name = "DeviceScale", Scale = 1 }, bat)
	make("Frame", { Name = "Swing", Rotation = 0 }, bat)
	local marker = block("Marker", gui, false)
	make("ImageLabel", { Name = "EventIcon" }, marker)
	make("TextLabel", { Name = "ZoneLabel", Text = "ZONE 3" }, marker)
	make("TextLabel", { Name = "DistanceLabel", Text = "357 m" }, marker)
	make("ImageLabel", { Name = "ArrowDown", Rotation = 90, Position = UDim2.new(0.5, 0, 0, 88) }, marker)
	make("ImageLabel", { Name = "ArrowSide", Visible = false, Position = UDim2.new(0.5, 48, 0, 24) }, marker)
	gui.Parent = playerGui
	return gui
end

if not LONG then Workspace:SetAttribute("LiveEventTruckDelay", 1000) end -- aucun camion tiré au sort pendant les cas
startServer()
ALICE, BOB = newPlayer("Alice"), newPlayer("Bob")
-- Caméra du joueur : 29 studs derrière lui, 10,5 au-dessus du HumanoidRootPart, tournée vers `look`.
function placePlayer(position, look)
	if ALICE.Character then
		ALICE.Character:Destroy()
	end
	local character = spawnCharacter(ALICE, position, look)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local eye = position - look * 29 + Vector3.new(0, 10.5, 0)
	CAMERA.CFrame = CFrame.lookAt(eye, eye + look * 79 + Vector3.new(0, 5, 0))
	CAMERA.CameraType = "Enum.CameraType.Custom"
	CAMERA.CameraSubject = humanoid
	CAMERA.FieldOfView = 70
	return character, humanoid
end
FRAME = 1 / 60
local gui = ALICE:FindFirstChildOfClass("PlayerGui")
HUD = make("ScreenGui", { Name = "UI_HUD", Enabled = true }, gui)
WINDOW = make("ScreenGui", { Name = "UI_Shop", Enabled = false }, gui)
WINDOW:SetAttribute("ScreenGroup", "Main")
if SCREEN ~= false then
	SCREEN = buildScreen(gui)
end
ALICE:SetAttribute("LoadingDone", true)
placePlayer(Vector3.new(0, 3, 0), Vector3.new(1, 0, 0))
spawnCharacter(BOB, Vector3.new(-30, 3, 10), Vector3.new(0, 0, -1))
startClient(ALICE)
Scene = requireModule(CONTROLLERS.Truck.Scene, "client")
Shots = requireModule(CONTROLLERS.Truck.Shots, "client")
Guide = requireModule(CONTROLLERS.Truck.Guide, "client")
Smoke = requireModule(CONTROLLERS.Truck.Smoke, "client")
HudMask = requireModule(CONTROLLERS.UI.HudMask, "client")
Controller = clientModule("TruckSceneController")
Safe = requireModule(SERVICES.Truck.SceneSafe, SERVER_SIDE)
TruckConfig = sharedModule("Config/TruckEvent")

function call(zone) -- commande admin : un camion en zone `zone`
	Workspace:SetAttribute("TruckSpawnNow", zone)
	flush()
end
function find(name) return Workspace:FindFirstChild(name, true) end
function ui(path)
	local at = SCREEN
	for part in string.gmatch(path, "[^%.]+") do at = at and at:FindFirstChild(part, true) end
	return at
end
-- Age du camion en scène (s depuis sa pose).
function age()
	local truck = currentTruck()
	return if truck then Workspace:GetServerTimeNow() - truck:GetAttribute("SpawnedAt") else nil
end
-- Appelle un camion et avance jusqu'à `at` s après sa pose.
function playTo(zone, at)
	call(zone)
	advance(1.2)
	assert(currentTruck(), "pas de camion")
	advance(at - age())
end
-- Tout ce qui empêche de dire « le joueur a retrouvé son jeu » ; "" si tout est rendu.
function leftovers()
	local out = {}
	local function want(ok, what) if not ok then table.insert(out, what) end end
	want(not Scene.IsPlaying(), "scène")
	want(CAMERA.CameraType == "Enum.CameraType.Custom", "caméra " .. tostring(CAMERA.CameraType))
	local humanoid = ALICE.Character and ALICE.Character:FindFirstChildOfClass("Humanoid")
	want(CAMERA.CameraSubject == humanoid, "sujet")
	want(CAMERA.FieldOfView == 70, "champ " .. tostring(CAMERA.FieldOfView))
	want(CAMERA:GetAttribute("UnboxFovBase") == nil, "champ de base")
	want(HUD.Enabled == true and not HudMask.IsActive(), "HUD")
	want(next(BINDS) == nil, "marche ou image encore branchée")
	want(find("Body") == nil or not find("Body"):IsDescendantOf(CAMERA) or find("BOX_Rare") == nil, "caisses")
	for _, name in { "BOX_Rare", "BOX_Epic", "BOX_Legendary" } do want(CAMERA:FindFirstChild(name) == nil, name) end
	if SCREEN then
		for _, path in { "Scene", "Scene.Banner", "Scene.Prompt", "Scene.Bat" } do want(ui(path).Visible == false, path) end
	end
	return table.concat(out, ", ")
end
-- Remet tout à zéro entre deux cas.
function reset()
	Workspace:SetAttribute("TruckSpawnNow", "Leave")
	flush()
	table.clear(BUSY)
	for _, name in { "Carrying", "StealthStore", "RevealProtected", "TutorialStep", "BatStun", "GuardStunned" } do ALICE:SetAttribute(name, nil) end
	ALICE:SetAttribute("LoadingDone", true)
	WINDOW.Enabled, MENU.MenuIsOpen, INPUT.Focused, STREAM_TIME, STREAM_ERROR, RENDER = false, false, nil, 0.4, nil, true
	HudMask.Pop("Autre")
	placePlayer(Vector3.new(0, 3, 0), Vector3.new(1, 0, 0))
	advance(9)
	clearLog()
	table.clear(SERVER_CALLS)
	table.clear(STREAMS)
	table.clear(SOUNDS)
end
function close(a, b, eps) return (a - b).Magnitude <= (eps or 1e-3) end
