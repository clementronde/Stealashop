---------------------------------------------------------------- banc fideliteb1, partie « camera » (chantier de fidélité, F-026)
-- Après le monde du banc a16 (vitre A « STORE_Z1_Superette » à (0, 4, 20), joueur local LOCAL à (-3, 3, 15), autre joueur
-- OTHER) : vrais WindowService (serveur), WindowController, ShatterController, UI/LockpickSkin et UI/CameraShake (client).
-- Une fausse caméra de Roblox (caméra classique : à RenderPriority.Camera, elle repart de camera.CFrame.LookVector et se
-- replace à ZOOM studs de la tête) et une fausse cinématique (CameraType Scriptable : CFrame fixe écrit à chaque image).
-- CAMERA_MODE = "on" : fichiers tels quels, hors DEV (allumé) ; "off" : CameraShakeOwner et …Dev à false, comme avant.
-- Attentes en littéraux : direction identique à 1e-9 près après une casse, aucune image différente du plan de la cinématique.
local ON = CAMERA_MODE == "on"
local A = "STORE_Z1_Superette"

local function known(inst, key, value)
	rawget(inst, "_known")[key] = true
	rawget(inst, "_props")[key] = value
end
local function lookAt(position, target)
	local look = (target - position).Unit
	local right = look:Cross(Vector3.new(0, 1, 0)).Unit
	local up = right:Cross(look)
	return CFrame.fromMatrix(position, right, up, -look)
end
local function gap(a, b)
	-- écart entre deux CFrame : position (studs) + axes (1 − produit scalaire)
	return (a.Position - b.Position).Magnitude + (1 - a.LookVector:Dot(b.LookVector)) + (1 - a.UpVector:Dot(b.UpVector))
end

local function main()
	print(`== Banc fideliteb1 caméra (CameraShakeOwner {if ON then "allumé" else "coupé"})`)
	local camera = Workspace.CurrentCamera
	known(camera, "CameraType", Enum.CameraType.Custom)
	local FOCUS = Vector3.new(-3, 4.5, 15) -- tête du joueur local
	local ZOOM = 12
	camera.CFrame = lookAt(FOCUS - Vector3.new(0, -0.25, 1).Unit * ZOOM, FOCUS)

	-- Fausse caméra classique de Roblox (Camera = 200) : garde sa direction, lue dans camera.CFrame.
	local robloxWrote = camera.CFrame
	RENDER_STEPS.FakeRobloxCamera = {
		priority = 200,
		fn = function()
			if camera.CameraType ~= Enum.CameraType.Custom then
				return
			end
			local look = camera.CFrame.LookVector
			camera.CFrame = lookAt(FOCUS - look * ZOOM, FOCUS)
			robloxWrote = camera.CFrame
		end,
	}
	-- Fausse cinématique (Scriptable) : un plan fixe, écrit à chaque image avant la caméra de Roblox.
	local SHOT = lookAt(Vector3.new(10, 8, 30), Vector3.new(0, 3, 20))
	RENDER_STEPS.FakeCinematic = {
		priority = 150,
		fn = function()
			if camera.CameraType == Enum.CameraType.Scriptable then
				camera.CFrame = SHOT
			end
		end,
	}
	-- Image rendue : ce que la caméra montre après toutes les étapes.
	local shown = {}
	RENDER_STEPS.ZZMonitor = {
		priority = 5000,
		fn = function()
			table.insert(shown, { cf = camera.CFrame, roblox = robloxWrote })
		end,
	}

	local WS = requireModule(MODULES["server/Services/WindowService.luau"], "server")
	WS.Init()
	taskLib.spawn(WS.Start)
	local WC = requireModule(MODULES["client/Controllers/WindowController.luau"], "client")
	local SC = requireModule(MODULES["client/Controllers/ShatterController.luau"], "client")
	WC.Init()
	taskLib.spawn(WC.Start)
	taskLib.spawn(SC.Start)
	step(0.5)
	check(Workspace.Map.STORE_Z1_Superette.Window:GetAttribute("WindowId") == A, "vitre A enregistrée par le serveur")

	local hitHandlers = FAKE_REMOTES.HitWindow.serverHandlers
	local OTHER = Players:FindFirstChild("Clement")
	local function breakA()
		DAMAGE[OTHER] = 100000
		for _, handler in hitHandlers do
			taskLib.spawn(handler, OTHER, A)
		end
	end

	print("\n== 1. Caméra du jeu : une casse proche secoue, puis la direction revient exactement")
	if ON then
		check(RENDER_STEPS.ShatterCameraShake ~= nil, "liaison d'avant gardée pour le coupé (ne fait rien allumé)")
	else
		check(RENDER_STEPS.ShatterCameraShake ~= nil and RENDER_STEPS.ShatterCameraShake.priority == 201, "coupé : secousse de ShatterController à Camera + 1, comme avant")
	end
	local look0 = camera.CFrame.LookVector
	table.clear(shown)
	breakA()
	step(0.15) -- secousse en cours (0,25 s)
	if ON then
		check(RENDER_STEPS.CameraShakeApply ~= nil and RENDER_STEPS.CameraShakeApply.priority == 2000, "secousse ajoutée à Last (après CameraWall et le retour)")
		check(RENDER_STEPS.CameraShakeRemove ~= nil and RENDER_STEPS.CameraShakeRemove.priority == 199, "secousse retirée à Camera − 1, avant la caméra de Roblox")
	else
		check(RENDER_STEPS.CameraShakeApply == nil and RENDER_STEPS.CameraShakeRemove == nil, "coupé : aucun calque CameraShake lié")
	end
	step(0.45)
	local shook = 0
	for _, frame in shown do
		shook = math.max(shook, 1 - frame.cf.LookVector:Dot(look0))
	end
	check(shook > 1e-6, `la casse secoue la caméra (écart max {string.format("%.2e", shook)})`)
	step(1)
	local look1 = camera.CFrame.LookVector
	local drift = math.deg(math.acos(math.clamp(look0:Dot(look1), -1, 1)))
	print(`  dérive de la direction après la casse : {string.format("%.4f", drift)}°`)
	if ON then
		check(look0:Dot(look1) > 1 - 1e-9, `direction de la caméra identique avant et après la casse (dérive {string.format("%.4f", drift)}°)`)
		check(RENDER_STEPS.CameraShakeApply == nil and RENDER_STEPS.CameraShakeRemove == nil, "secousse finie : calque délié")
	end

	print("\n== 2. Cinématique (Scriptable) : aucune secousse de la casse sur son plan")
	WS.Rebuild(A)
	step(0.3)
	camera.CameraType = Enum.CameraType.Scriptable
	step(0.1)
	table.clear(shown)
	breakA()
	step(0.6)
	local worst = 0
	for _, frame in shown do
		worst = math.max(worst, gap(frame.cf, SHOT))
	end
	print(`  écart max au plan de la cinématique : {string.format("%.2e", worst)}`)
	if ON then
		check(worst < 1e-6, "aucune image différente du plan de la cinématique pendant la casse")
	end

	print("\n== 3. Crochetage pendant l'ouverture : sa secousse, voulue, passe ; le plan revient exact")
	local LockpickSkin = requireModule(MODULES["client/Controllers/UI/LockpickSkin.luau"], "client")
	WS.Rebuild(A)
	step(0.3)
	table.clear(shown)
	LockpickSkin.Shake()
	step(0.1)
	local during = 0
	for _, frame in shown do
		during = math.max(during, gap(frame.cf, SHOT))
	end
	check(during > 1e-6, `secousse du crochetage visible sur la cinématique (écart {string.format("%.2e", during)})`)
	if ON then
		check(RENDER_STEPS.LockpickSkinShake == nil, "plus de copie LockpickSkinShake : calque unique")
	else
		check(RENDER_STEPS.LockpickSkinShake ~= nil and RENDER_STEPS.LockpickSkinShake.priority == 2000, "coupé : copie de LockpickSkin à Last, comme avant")
	end
	step(0.6)
	table.clear(shown)
	step(0.1)
	local after = 0
	for _, frame in shown do
		after = math.max(after, gap(frame.cf, SHOT))
	end
	check(after < 1e-6, "secousse finie : le plan de la cinématique est exact")

	print("\n== 4. CAMERA SHAKE sur OFF : la casse ne secoue pas")
	camera.CameraType = Enum.CameraType.Custom
	step(0.2)
	LOCAL:SetAttribute("CamShake", false)
	WS.Rebuild(A)
	step(0.3)
	table.clear(shown)
	breakA()
	step(0.6)
	local moved = 0
	for _, frame in shown do
		moved = math.max(moved, gap(frame.cf, frame.roblox))
	end
	check(moved < 1e-6, "réglage CAMERA SHAKE coupé : image = caméra de Roblox")
	LOCAL:SetAttribute("CamShake", nil)

	if ON then
		print("\n== 5. Module : portée du réglage (V0 d'aujourd'hui, décision 5 de Cantin attendue) et appelants")
		local CameraShake = requireModule(MODULES["client/Controllers/UI/CameraShake.luau"], "client")
		check(CameraShake.Scope.Shatter == true and CameraShake.Scope.Lockpick == true, "casse et crochetage lisent CAMERA SHAKE")
		check(CameraShake.Scope.GlassThrow == false and CameraShake.Scope.ShopBuild == false, "verre lancé et construction ne le lisent pas (portée d'aujourd'hui)")
		local glass = SOURCES["client/Controllers/GlassThrowController.luau"]
		local build = SOURCES["client/Controllers/ShopBuildController.luau"]
		local wall = SOURCES["client/Controllers/CameraWallController.luau"]
		check(string.find(glass, 'owner.Add("GlassThrow"', 1, true) ~= nil, "GlassThrowController passe par CameraShake.Add")
		check(string.find(build, 'owner.Add("ShopBuild"', 1, true) ~= nil and string.find(build, "Replace = true", 1, true) ~= nil, "ShopBuildController passe par CameraShake.Add (une seule secousse à la fois)")
		check(string.find(wall, "if shakeOwnerOn() then Enum.RenderPriority.Camera.Value + 2 else Enum.RenderPriority.Camera.Value + 1", 1, true) ~= nil, "CameraWall à Camera + 2 allumé, Camera + 1 coupé")
	end
	summary()
end

local ok, err = pcall(main)
if not ok then
	FAILS += 1
	print("  ÉCHEC erreur : " .. tostring(err))
	summary()
end
