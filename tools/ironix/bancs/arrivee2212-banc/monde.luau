-- Monde du banc arrivee2212 : le jeu autour de LoadingScreen (UI_Loading et sa vitre comme dans le DEV v2842, personnage,
-- étapes du chargement), et le lancement des vrais fichiers de src/first.
-- Morceaux : huit vrais morceaux du DEV (attributs lus le 22/12) et un neuvième ; positions à la main.
SHARDS = {
	{ "Shard_01", 1, 0, 1, 0.40, 0.40 }, { "Shard_06", 1, 0, 2, 0.55, 0.45 }, { "Shard_02", 2, 0, 1, 0.45, 0.50 }, { "Shard_03", 2, 0, 2, 0.60, 0.60 },
	{ "Shard_72", 3, 1, 2, 0.48, 0.55 }, { "Shard_43", 3, 2, 1, 0.52, 0.35 }, { "Shard_61", 3, 3, 2, 0.50, 0.65 }, { "Shard_04", 3, 0, 1, 0.20, 0.10 },
	{ "Shard_05", 3, 0, 2, 0.80, 0.20 },
}
local function buildScreen(w, opts)
	local gui = node("ScreenGui", "UI_Loading", nil, { DisplayOrder = 1000 })
	local root = node("Frame", "Root", gui, { BackgroundTransparency = 0, Visible = true })
	local hero = node("Frame", "Hero", root, { BackgroundTransparency = 1, Visible = true })
	node("ImageLabel", "Thief", hero, { ImageTransparency = 0, BackgroundTransparency = 1, Image = "rbxassetid://11" })
	node("ImageLabel", "Crack_1", node("Frame", "Cracks", root, { BackgroundTransparency = 1, Visible = true }), { ImageTransparency = 0, BackgroundTransparency = 1, Visible = false })
	node("ImageLabel", "Logo", root, { ImageTransparency = 0, BackgroundTransparency = 1 })
	node("TextLabel", "Tip", root, { Text = "TIP", TextTransparency = 0, BackgroundTransparency = 1 })
	local bar = node("Frame", "Bar", root, { BackgroundTransparency = 1 })
	node("Frame", "Fill", bar, { BackgroundTransparency = 1 })
	node("TextLabel", "Percent", bar, { Text = "0%", TextTransparency = 0, BackgroundTransparency = 1 })
	local skip = node("TextButton", "SkipButton", root, { Text = "", TextTransparency = 0, BackgroundTransparency = 0, Visible = true, Active = true, Activated = fakeSignal() })
	node("TextLabel", "Label", skip, { Text = "SKIP", TextTransparency = 0, BackgroundTransparency = 1 })
	if not opts.noShards then
		-- Même cadre que Hero : ancre et position 0,63 ; 2,4 fois la largeur de l'écran.
		local frame = node("Frame", "Shards", root, { BackgroundTransparency = 1, Visible = false, AnchorPoint = Vector2.new(0.63, 0.5), Position = UDim2.fromScale(0.63, 0.5), Size = UDim2.fromScale(2.4, 1) })
		if not opts.noImpact then frame:SetAttribute("Impact", Vector2.new(0.5085, 0.49230999)) end
		for _, s in SHARDS do
			local g = node("ImageLabel", s[1], frame, { Image = "rbxassetid://75600402112094", ImageTransparency = 0, BackgroundTransparency = 1, Visible = true, Rotation = 0, ZIndex = 1, AnchorPoint = Vector2.new(0, 0), Position = UDim2.fromScale(s[5], s[6]), Size = UDim2.fromScale(0.04, 0.1) })
			g:SetAttribute("Coup", s[2])
			g:SetAttribute("Saisi", s[3])
			g:SetAttribute("Fissure", s[4])
			node("ImageLabel", "Edge", g, { ImageTransparency = 0, BackgroundTransparency = 1, Visible = false })
		end
	end
	gui.Parent = w.ReplicatedFirst
end

-- Personnage R15 debout en `at`, tourné vers -Z ; ce qu'il porte en plus de l'avatar doit disparaître de la copie.
function buildCharacter(w, at)
	local c = node("Model", "Alice", nil, { Archivable = false })
	local cf = CFrame.new(at)
	part("HumanoidRootPart", c, cf, { Transparency = 1, Size = Vector3.new(2, 2, 1) })
	part("LowerTorso", c, cf * CFrame.new(0, -1, 0))
	local head = part("Head", c, cf * CFrame.new(0, 1.5, 0))
	part("LeftHand", c, cf * CFrame.new(-1.5, -0.5, 0))
	part("RightHand", c, cf * CFrame.new(1.5, -0.5, 0))
	node("Script", "Cheveux", head)
	node("Decal", "face", head, { Transparency = 0, LocalTransparencyModifier = 0 })
	node("BillboardGui", "BB_Name", head, { Enabled = true })
	node("Shirt", "Shirt", c)
	part("Handle", node("Accessory", "Hair", c), cf * CFrame.new(0, 2, 0))
	node("LocalScript", "Animate", c)
	part("Handle", node("Tool", "Bat", c), cf * CFrame.new(1.5, -0.5, -1))
	part("Item", node("Model", "CarriedItem", c), cf * CFrame.new(0, 4, 0))
	node("Trail", "Trail", head, { Enabled = true })
	table.insert(c._tags, "Plaque")
	local h = node("Humanoid", "Humanoid", c, { Health = 100 })
	node("Animator", "Animator", h)
	return c
end

function makeWorld(opts)
	local w = { opts = opts, binds = {}, tweens = {}, preloads = {}, streams = {}, controls = {}, mask = {}, fired = {}, done = {}, warns = {}, moments = {}, order = {} }
	W = w
	local game = node("DataModel", "game")
	w.game = game
	w.Workspace = node("Workspace", "Workspace", game, { StreamingEnabled = true })
	w.camera = node("Camera", "Camera", w.Workspace, { CameraType = "CameraType.Custom", FieldOfView = 70, CFrame = CFrame.new(0, 10, 40), Focus = CFrame.new(0, 3, 0), ViewportSize = opts.viewport or Vector2.new(844, 390) })
	rawset(w.Workspace, "CurrentCamera", w.camera)
	part("Floor", w.Workspace, CFrame.new(100, -0.5, 50 + (opts.floorShift or 0)), { Size = Vector3.new(400, 1, opts.floorDepth or 400) })
	for _, box in opts.boxes or {} do part("Box", w.Workspace, CFrame.new(box.At), { Size = box.Size, Transparency = box.Transparency or 0 }) end
	function w.Workspace.Raycast(_, origin, ray, params)
		if w.opts.rayError then error("rayon cassé") end
		return fakeCast(origin, ray, 0, params)
	end
	function w.Workspace.Spherecast(_, origin, radius, ray, params)
		if w.sphereError then error("sphère cassée") end
		return fakeCast(origin, ray, radius, params)
	end
	function w.Workspace.GetPartBoundsInBox(_, cf, size, params)
		local out = {}
		for _, inst in w.Workspace:GetDescendants() do
			if inst:IsA("BasePart") then
				local skip = false
				for _, r in params.FilterDescendantsInstances do skip = skip or inst:IsDescendantOf(r) end
				for _, axis in { "X", "Y", "Z" } do skip = skip or math.abs(inst.Position[axis] - cf.Position[axis]) >= (inst.Size[axis] + size[axis]) / 2 end
				if not skip then table.insert(out, inst) end
			end
		end
		return out
	end
	w.ReplicatedFirst = node("ReplicatedFirst", "ReplicatedFirst", game)
	function w.ReplicatedFirst.RemoveDefaultLoadingScreen() end
	w.ReplicatedStorage = node("ReplicatedStorage", "ReplicatedStorage", game)
	w.StarterGui = node("StarterGui", "StarterGui", game)
	local player = node("Player", "Alice")
	w.player = player
	rawset(player, "OnAttribute", function(k, v)
		if k == "LoadingDone" then
			table.insert(w.done, { t = NOW, v = v, camera = w.camera.CameraType, masked = #w.mask > 0 and w.mask[#w.mask].on })
		end
	end)
	w.playerGui = node("PlayerGui", "PlayerGui", player)
	local scripts = node("PlayerScripts", "PlayerScripts", player)
	w.playerModule = node("ModuleScript", "PlayerModule", scripts)
	if not opts.noHudMask then
		w.hudModule = node("ModuleScript", "HudMask", node("Folder", "UI", node("Folder", "Controllers", node("Folder", "Client", scripts))))
	end
	function player.HasAppearanceLoaded() return w.appearance == true end
	function player.RequestStreamAroundAsync(_, pos, timeout)
		table.insert(w.streams, { t = NOW, pos = pos })
		fakeTask.wait(if opts.streamStuck and #w.streams > 1 then 1000 else 0.3)
	end
	local assets = node("Folder", "Assets", w.ReplicatedStorage)
	local icons = node("Folder", "Icons", assets)
	for i = 1, opts.assets or 99 do node("Decal", "ICON_" .. i, icons, { Texture = "rbxassetid://" .. (1000 + i) }) end
	if not opts.noAnimation then
		node("Animation", "LoadingBreak", node("Folder", "Player", node("Folder", "Animations", assets)), { AnimationId = opts.animationId or "rbxassetid://129456785758237" })
	end
	local remotes = node("Folder", "Remotes", w.ReplicatedStorage)
	for _, name in { "LoadingFinished", "LoadingBreakSeen" } do
		node("RemoteEvent", name, remotes, { FireServer = function() table.insert(w.fired, { name = name, t = NOW }) end })
	end
	local shared = node("Folder", "Shared", w.ReplicatedStorage)
	local config = node("Folder", "Config", shared)
	w.featuresModule, w.idsModule = node("ModuleScript", "Features", config), node("ModuleScript", "ProductIds", config)
	if not opts.noLive then w.liveModule = node("ModuleScript", "LiveFeatures", shared) end
	if not opts.noWall then w.wallModule = node("ModuleScript", "CameraWall", shared) end
	w.services = {
		Players = { LocalPlayer = player }, ReplicatedFirst = w.ReplicatedFirst, ReplicatedStorage = w.ReplicatedStorage, StarterGui = w.StarterGui, Workspace = w.Workspace,
		ContentProvider = {
			PreloadAsync = function(_, list, callback)
				table.insert(w.preloads, { t = NOW, list = list })
				local shard = false
				for _, inst in list do shard = shard or inst.Name == "Shards" end
				w.batches = (w.batches or 0) + (if #list > 1 and not shard then 1 else 0)
				fakeTask.wait(if opts.stuckAfter and w.batches > opts.stuckAfter then 1000 else 0.5)
				if callback then
					for _, inst in list do callback(inst.Name, if opts.imageFails then "AssetFetchStatus.Failure" else "AssetFetchStatus.Success") end
				end
			end,
		},
		CollectionService = {
			GetTags = function(_, inst) return table.clone(inst._tags) end,
			RemoveTag = function(_, inst, tag) table.remove(inst._tags, table.find(inst._tags, tag)) end,
		},
		GuiService = { ReducedMotionEnabled = opts.reduced == true },
		UserInputService = { PreferredInput = "PreferredInput." .. (opts.input or "KeyboardAndMouse") }, -- 23/12 : SKIP à la manette
		RunService = {
			BindToRenderStep = function(_, name, at, fn) w.binds[name] = { at = at, fn = fn } end,
			UnbindFromRenderStep = function(_, name) assert(w.binds[name], "rien à délier")
				w.binds[name] = nil
			end,
		},
		TweenService = {
			Create = function(_, inst, info, goal)
				return { Play = function()
					table.insert(w.tweens, { inst = inst, time = info.Time, goal = goal, t = NOW })
					for k, v in goal do inst[k] = v end
				end }
			end,
		},
	}
	rawset(game, "Loaded", fakeSignal())
	function game.IsLoaded() return w.loaded == true end
	function game.GetService(_, name) return assert(w.services[name], name) end
	buildScreen(w, opts)
	return w
end

local function loadSource(key, env)
	local fn = assert(loadstring(SOURCES[key], key))
	setfenv(fn, setmetatable(env or {}, { __index = getfenv(1) }))
	return fn
end
local ENUM = setmetatable({}, { __index = function(_, a)
	return setmetatable({}, { __index = function(_, b)
		return if a == "RenderPriority" then { Value = 200 } else a .. "." .. b
	end })
end })

-- Lance le vrai LoadingScreen ; jeu chargé à 1 s, personnage et écrans à 1,2 s, profil à 1,5 s (attribut d'ArrivalService juste avant).
function launch(opts)
	resetClock()
	local w = makeWorld(opts)
	local folder = node("Folder", "First", w.ReplicatedFirst)
	local modules = {}
	for _, name in { "LoadingConfig", "LoadingFlow", "LoadingBreak" } do
		modules[node("ModuleScript", name, folder)] = "first/" .. name .. ".luau"
	end
	local cache, env = {}, nil
	local function fakeRequire(m)
		if cache[m] ~= nil then return cache[m] end
		local value
		if modules[m] then
			if opts.brokenModule and m.Name == "LoadingBreak" then error("LoadingBreak cassé") end
			value = loadSource(modules[m], env(m))()
			if m.Name == "LoadingBreak" then
				w.module = value
				value.Moment = function(name, rank) table.insert(w.moments, { name = name, rank = rank, t = NOW }) end
			end
		elseif m == w.featuresModule then
			value = { LoadingReal = opts.old ~= true }
		elseif m == w.idsModule then
			value = { IsDev = true }
		elseif m ~= nil and m == w.liveModule then
			value = { On = function(name) return (name == "LoadingBreak" and opts.off ~= true) or (name == "GamepadSupport" and opts.noPad ~= true) end }
		elseif m ~= nil and m == w.wallModule then
			value = loadSource("shared/CameraWall.luau", env(m))()
		elseif m ~= nil and m == w.hudModule then
			value = {
				Push = function(key, spec)
					if opts.maskError then error("masque cassé") end
					table.insert(w.mask, { on = true, key = key, t = NOW, kept = #spec.KeepScreens })
				end,
				Pop = function(key) table.insert(w.mask, { on = false, key = key, t = NOW }) end,
			}
		elseif m == w.playerModule then
			value = { GetControls = function()
				return { Disable = function() table.insert(w.controls, { on = false, t = NOW }) end, Enable = function() table.insert(w.controls, { on = true, t = NOW }) end }
			end }
		else
			error("require inattendu : " .. tostring(m and m.Name))
		end
		cache[m] = value
		return value
	end
	env = function(scriptObj)
		return {
			script = scriptObj, game = w.game, require = fakeRequire, Enum = ENUM, task = fakeTask,
			typeof = function(v) return if type(v) == "table" and v.__t then v.__t else type(v) end,
			Random = { new = function() return { NextInteger = function(_, a) return a end, NextNumber = function(_, a) return a end } end },
			TweenInfo = { new = function(t) return { Time = t } end },
			RaycastParams = { new = function() return {} end }, OverlapParams = { new = function() return {} end },
			os = { clock = function() return NOW end }, time = function() return NOW end,
			warn = function(...) table.insert(w.warns, table.concat({ ... }, " ")) end,
		}
	end
	fakeSchedule(1, function()
		w.loaded = true
		w.game.Loaded:Fire()
	end)
	fakeSchedule(1.2, function()
		local character = buildCharacter(w, Vector3.new(100, 3, 50))
		character.Parent = w.Workspace
		rawset(w.player, "Character", character)
		w.character = character
	end)
	if not opts.noProfile then
		fakeSchedule(1.5, function()
			if opts.seen ~= nil then w.player:SetAttribute("LoadingBreakSeen", opts.seen) end
			w.player:SetAttribute("ProfileLoaded", true)
		end)
	end
	if opts.appearance ~= false then
		fakeSchedule(opts.appearance or 1.3, function()
			if opts.serverOnly then w.player:SetAttribute("LoadingBreakAvatar", true) else w.appearance = true end
		end)
	end
	local scriptObj = node("LocalScript", "LoadingScreen", folder)
	fakeTask.spawn(loadSource("first/LoadingScreen.local.luau", env(scriptObj)))
	return w
end
