---------------------------------------------------------------- scenes2412 : le monde
-- SCENARIO, SHOP (boutique du frappeur, 1 à 6), VIEW (« Hitter », « Victim », « Police » ou « Other » : le seul client) : voir run.sh.
-- Vrais services : BatService, PvPService, LockTrapService, GlassThrowService, CarryService, DisplayService, PlotService, WindowService,
-- SkillTreeService, StatsService, GuardService, NightCycleService, CutsceneService ; vrais modules clients : CutsceneController,
-- Controllers/Cutscene, UI/HudMask, UI/LocalHide, UI/HudDevice, GlassThrow/Hole. Bouchons : tuto, objets au sol, rayons, télémétrie.

local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value, optional)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1 or (optional and n == 0), `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local function both(name, value)
	setFeature(name, value)
	setFeature(name .. "Dev", value, true)
end
function mutate(file, from, to)
	local text = SOURCES[file]
	local a, b = string.find(text, from, 1, true)
	assert(a, `mutant : ligne introuvable dans {file} : {from}`)
	SOURCES[file] = string.sub(text, 1, a - 1) .. to .. string.sub(text, b + 1)
end

both("HomeRunScene", SWITCHES ~= "off")
both("PoliceScene", SWITCHES ~= "off")
local COURT = string.sub(SCENARIO, 1, 5) == "court" -- film court (banc homerun2512)
local REEL = string.gsub(SCENARIO, "^court", "reel")
both("HomeRunLastThief", string.sub(REEL, 1, 4) == "reel") -- L-1050 point 3 ; les autres : verrou, devant la vitre Pane_FL
both("HomeRunShort", COURT and SCENARIO ~= "courttrace")
both("RepairWhenEmpty", false)
local LOCKED_IN = string.find(REEL, "^reelverrou") ~= nil or string.find(REEL, "^reelmenteur") ~= nil
both("StealFirstCome", string.find(SCENARIO, "^reelattente") ~= nil) -- L-1051
for _, name in { "ShopLock", "LockTrapGame", "LockDuelIntro", "ShopGlassThrow", "NightCycle", "NightStreetOpen", "BatFreePvP", "SafeZoneBat", "SafeHitInPlace",
	"LockBrokenDoor", "LockNoCooldown", "LockNoGap", "ShopGlassExitThrough", "ShopGlassRebuildWithInside", "LockExitNoReentry" } do
	setFeature(name, true)
	setFeature(name .. "Dev", true, true)
end
for _, name in { "OwnerWindowExit", "LockChase", "LongLockFactor", "LockPlusFive", "ShopLockFloorButton", "LockShopServerRange", "ShopInsideBackWall", "BeginnerRobShield",
	"BatServerRewind", "NightQuests", "ThiefHitByAnyone" } do
	setFeature(name, false)
	setFeature(name .. "Dev", false, true)
end
if LOCKED_IN then
	both("ShopInsideBackWall", true) -- comme au DEV et en PROD : le verrou garde aussi un joueur interdit (PvPService.ejectStep)
end

SOURCES["stub/TelemetryService"] = "return { LogEconomy = function() end, LogEvent = function() end }"
SOURCES["stub/MonetizationService"] = "return { HasPass = function() return false end }"
SOURCES["stub/TutorialService"] = "return { IsActive = function(player) return TUTO[player] == true end }"
SOURCES["stub/UnboxService"] = "return { IsStealable = function() return true end }"
SOURCES["stub/StoreHeistService"] = "return { ResetAll = function() return 0 end, RefillAll = function() return 0 end }"
TUTO = {}
for _, name in { "TelemetryService", "MonetizationService", "TutorialService", "UnboxService", "StoreHeistService" } do
	moduleScript(SERVICES, name, `stub/{name}`)
end
SERVICES:FindFirstChild("NightCycleService"):Destroy()
for _, name in { "NightCycleService", "GuardService", "SkillTreeService", "GlassThrowService", "LockTrapService" } do
	moduleScript(SERVICES, name, `server/Services/{name}.luau`)
end
if SWITCHES ~= "without" then
	moduleScript(SERVICES, "CutsceneService", "server/Services/CutsceneService.luau")
end
local CLIENT = "client/Controllers/"
local UI = CONTROLLERS:FindFirstChild("UI")
for _, name in { "HudMask", "LocalHide", "HudDevice" } do
	moduleScript(UI, name, `{CLIENT}UI/{name}.luau`)
end
moduleScript(folder(CONTROLLERS, "GlassThrow"), "Hole", CLIENT .. "GlassThrow/Hole.luau")
moduleScript(CONTROLLERS, "CutsceneController", CLIENT .. "CutsceneController.luau")
local sceneFolder = folder(CONTROLLERS, "Cutscene")
for _, name in { "Scene", "Cast", "Hide", "Overlay", "Effects" } do
	if SOURCES[`{CLIENT}Cutscene/{name}.luau`] then -- Effects : absent du code d'avant le film court (courttrace)
		moduleScript(sceneFolder, name, `{CLIENT}Cutscene/{name}.luau`)
	end
end
for _, key in { CLIENT .. "Cutscene/Scene.luau", CLIENT .. "UI/HudDevice.luau" } do
	withServices(key)
end

-- Faux Roblox complété (comme duel2412) : groupes de collision de GlassThrowService ; images de rendu du client.
SOURCES["stub/Aide"] = 'return { Physics = game:GetService("PhysicsService"), Run = game:GetService("RunService") }'
local aide = moduleScript(folder(ServerScriptService, "BancAide"), "Services", "stub/Aide")
local fake = requireModule(aide, "server")
fake.Physics.GetRegisteredCollisionGroups = function()
	local list = {}
	for name in COLLISION_GROUPS do
		table.insert(list, { name = name })
	end
	return list
end
fake.Physics.CollisionGroupsAreCollidable = function(_, a, b)
	return COLLIDABLE[a .. "|" .. b] ~= false
end
bindRender(requireModule(aide, "client").Run)

---------------------------------------------------------------- la carte
SAFE_ZONE.Size = Vector3.new(324, 170, 640) -- le lobby finit à X = 24
SAFE_ZONE.CFrame = CFrame.new(-138, 75, 0)
STREET = {} -- un morceau de rue par zone
local GATES = { 30, 138, 328, 533, 753, 988, 1240, 1500, 1780, 2070, 2380, 2700 } -- 1 à 6 : relevé DEV du 24/12
for zone, x in GATES do
	local width = (GATES[zone + 1] or 3100) - x
	STREET[zone] = make("Part", { Name = `Street_{zone}`, Anchored = true, Size = Vector3.new(width, 1, 120), CFrame = CFrame.new(x + width / 2, -0.5, 0) }, MAP)
	local gate = make("Part", { Name = `Gate_{zone}`, Anchored = true, CanCollide = false, CanQuery = false, Size = Vector3.new(1, 20, 60), CFrame = CFrame.new(x, 10, 0) }, MAP)
	gate:SetAttribute("Zone", zone)
	addTag(gate, "ZoneGate")
end
HUB:FindFirstChild("HubFloor").Size = Vector3.new(330, 1, 640)
HUB:FindFirstChild("HubFloor").CFrame = CFrame.new(-135, -0.5, 0)
NOOB = make("Model", { Name = "ENV_Hub_InviteNoob" }, HUB)
make("Part", { Name = "Body", Anchored = true, CFrame = CFrame.new(14, 3, 38), Size = Vector3.new(2, 5, 1) }, NOOB)
-- La vitre Pane_FL et le SpawnPoint des six boutiques, à leur place dans la parcelle (relevé DEV du 24/12).
for _, shop in SHOPS do
	shop.model.PlotFloor.SpawnPoint.CFrame = CFrame.new(0, 0.15, -27)
	local frame = make("Model", { Name = "Frame" }, make("Model", { Name = "Stage_1" }, shop.model))
	make("Part", { Name = "Pane_FL", Anchored = true, CanCollide = false, CanQuery = false, Transparency = 0.65, Size = Vector3.new(20.7, 20.6, 0.3), CFrame = shop.S.origin * CFrame.new(-20.35, 11.7, -39.55) }, frame)
	make("Part", { Name = "Pane_FR", Anchored = true, CanCollide = false, CanQuery = false, Transparency = 0.65, Size = Vector3.new(20.7, 20.6, 0.3), CFrame = shop.S.origin * CFrame.new(20.35, 11.7, -39.55) }, frame)
end

---------------------------------------------------------------- ce que Clément pose
local function model(name, parent, size)
	local made = make("Model", { Name = name }, parent)
	made.PrimaryPart = make("Part", { Name = "Core", Anchored = true, Size = size or Vector3.new(4, 4, 4) }, made)
	return made
end
CUTSCENES = folder(ASSETS, "Cutscenes")
model("FX_HomeRunPlanet", CUTSCENES)
model("FX_HomeRunClouds", CUTSCENES)
model("FX_HomeRunMiniMap", CUTSCENES)
local sign = make("Model", { Name = "FX_HomeRunSign" }, CUTSCENES)
model("Post", sign)
model("Board", sign)
local cage = model("FX_CatchCage", CUTSCENES, Vector3.new(7, 9, 7))
local door = model("Door", cage, Vector3.new(6, 8, 0.3))
door.PrimaryPart.CFrame = CFrame.new(-3, 0, -3.5)
local images = folder(CUTSCENES, "Images")
make("ImageLabel", { Name = "Stars", Image = "rbxassetid://11" }, images)
make("Decal", { Name = "FaceScared", Texture = "rbxassetid://12" }, images)
make("Decal", { Name = "FaceSad", Texture = "rbxassetid://13" }, images)
PLAYER_ANIMS = folder(folder(ASSETS, "Animations"), "Player")
for name, length in { HomeRunHitter = 8.72, HomeRunThiefSeen = 5.7, HomeRunVictim = 5.82, HomeRunSpace = 2.5, HomeRunCrash = 2.8, PoliceCaught = 4.75, PoliceHome = 3.3, PoliceCatchScene = 4.75 } do
	TRACK_LENGTH[name] = length
	if name ~= "PoliceCatchScene" then
		make("Animation", { Name = name, AnimationId = "rbxassetid://9" }, PLAYER_ANIMS)
	end
end
TRACK_LENGTH.Catch = 0.5
local bat = make("Tool", { Name = "TOOL_Batte", Grip = CFrame.new(0, -1, 0) }, folder(ASSETS, "Tools"))
make("Part", { Name = "Handle", Size = Vector3.new(0.3, 1, 0.3) }, bat)
make("Part", { Name = "Body", Size = Vector3.new(0.5, 3, 0.5) }, bat)
local items = folder(ASSETS, "Items")
ITEM = sharedModule("Config/Items").ByZone[1].Common[1] -- un objet du catalogue du jour
make("Part", { Name = "Can", Anchored = true, Size = Vector3.new(1, 2, 1), CFrame = CFrame.new(5, 1, 5) }, make("Model", { Name = ITEM.Asset, WorldPivot = CFrame.new(5, 0, 5) }, items))

local function body(parent, at, scale)
	local names = { "Head", "UpperTorso", "LowerTorso", "RightUpperArm", "RightHand", "LeftHand", "RightFoot", "LeftFoot" }
	for _, name in names do
		local part = parent:FindFirstChild(name) or make("Part", { Name = name, Size = Vector3.new(1, 1, 1), CanCollide = false, CFrame = at }, parent)
		if name == "Head" then
			make("Decal", { Name = "face", Texture = "rbxassetid://1" }, part)
		elseif name == "RightHand" then
			make("Attachment", { Name = "RightGripAttachment", CFrame = CFrame.new(0, -0.15, 0) }, part)
		end
	end
	make("Motor6D", { Name = "RightShoulder", Part0 = parent.UpperTorso, Part1 = parent.RightUpperArm }, parent.RightUpperArm)
	make("Animator", { Name = "Animator" }, parent:FindFirstChildOfClass("Humanoid"))
end
local spawnBase = spawnCharacter
function spawnCharacter(player, position, look)
	local character = spawnBase(player, position, look)
	body(character, character.HumanoidRootPart.CFrame)
	local hat = make("Accessory", { Name = "Hat" }, character)
	make("Part", { Name = "Handle", Size = Vector3.new(1, 1, 1), CanCollide = false }, hat)
	make("ParticleEmitter", { Name = "Aura", Transparency = NumberSequence.new(0) }, character.UpperTorso)
	make("BillboardGui", { Name = "BB_Name", Enabled = true }, character.Head)
	character.Humanoid.DisplayDistanceType = "Enum.HumanoidDisplayDistanceType.Viewer"
	return character
end
POLICE = make("Model", { Name = "NPC_Police" })
do
	local root = make("Part", { Name = "HumanoidRootPart", Anchored = true, Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(0, 3, 0) }, POLICE)
	make("Humanoid", { Name = "Humanoid", HipHeight = 2 }, POLICE)
	body(POLICE, root.CFrame)
	POLICE.PrimaryPart = root
	local anims = folder(POLICE, "Animations")
	for _, name in { "Idle", "Walk", "Run", "Tired", "Catch", "PoliceCatchScene" } do
		make("Animation", { Name = name, AnimationId = "rbxassetid://7" }, anims)
	end
	POLICE.Parent = folder(ASSETS, "Guards")
end

---------------------------------------------------------------- déplacements simulés : vigiles (MoveTo)
BEFORE_FRAME = function(dt)
	local active = Workspace:FindFirstChild("ActiveGuards")
	for _, guard in if active then active:GetChildren() else {} do
		local humanoid, root = guard:FindFirstChildOfClass("Humanoid"), guard:FindFirstChild("HumanoidRootPart")
		local target = if humanoid then rawget(humanoid, "_moveTarget") else nil
		if target and root then
			local d = Vector3.new(target.X - root.Position.X, 0, target.Z - root.Position.Z)
			local len = (humanoid.WalkSpeed or 0) * dt
			if d.Magnitude > 1e-3 and len > 0 then
				local at = root.Position + (if d.Magnitude <= len then d else d.Unit * len)
				guard:PivotTo(CFrame.lookAt(at, at + d.Unit))
			end
		end
	end
end
HEARTBEAT:Connect(renderStep)

---------------------------------------------------------------- écrans du joueur local
local function screens(player)
	local gui = player:FindFirstChild("PlayerGui")
	for _, name in { "UI_HUD", "UI_Hotbar", "UI_Notify", "UI_Wanted", "UI_TheftAlert" } do
		make("Frame", { Name = "Body" }, make("ScreenGui", { Name = name, Enabled = name ~= "UI_TheftAlert" }, gui))
	end
	player:SetAttribute("LoadingDone", true)
end
