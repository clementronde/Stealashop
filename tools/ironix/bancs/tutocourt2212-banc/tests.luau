-- Banc tutocourt2212 : scénarios (voir run.sh). SOURCES, PASS et VERBOSE posés par run.sh. Attendus écrits à la main.
local ON = PASS == "on"
local checks, fails = 0, 0
local function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	elseif VERBOSE then
		print("ok : " .. what)
	end
end
local function same(got, want, what)
	local a, b = table.concat(got, " | "), table.concat(want, " | ")
	check(a == b, `{what}{if a == b then "" else `\n   reçu    : {a}\n   attendu : {b}`}`)
end

------------------------------------------------------------------------------ faux Roblox minimal
local clock = 1000
local realOs, realTypeof = os, typeof
os = setmetatable({ clock = function() return clock end }, { __index = realOs })
local VEC = {}
local function vec(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, VEC) end
VEC.__index = function(v, k)
	if k == "Magnitude" then return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z) end
	return nil
end
VEC.__add = function(a, b) return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
VEC.__sub = function(a, b) return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
VEC.__div = function(a, n) return vec(a.X / n, a.Y / n, a.Z / n) end
VEC.__mul = function(a, n) return vec(a.X * n, a.Y * n, a.Z * n) end
VEC.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
Vector3 = { new = vec, zero = vec() }
Vector2 = { new = function(x, y) return vec(x, y) end, zero = vec() }
local function dim(xs, xo, ys, yo) return { X = { Scale = xs, Offset = xo }, Y = { Scale = ys, Offset = yo } } end
UDim2 = { new = dim, fromOffset = function(x, y) return dim(0, x, 0, y) end, fromScale = function(x, y) return dim(x, 0, y, 0) end }
local function anything()
	return setmetatable({}, { __index = function() return function() return {} end end })
end
CFrame = { new = function(p) return { Position = p, PointToObjectSpace = function(self, q) return q - self.Position end } end }
Color3, UDim, ColorSequence, NumberRange, NumberSequence, BrickColor = anything(), anything(), anything(), anything(), anything(), anything()
TweenInfo, RaycastParams, OverlapParams, ColorSequenceKeypoint, NumberSequenceKeypoint = anything(), anything(), anything(), anything(), anything()
local ITEM = { __tostring = function(e) return `Enum.{e.Type}.{e.Name}` end }
local enumCache = {}
Enum = setmetatable({}, { __index = function(_, kind)
	enumCache[kind] = enumCache[kind] or setmetatable({}, { __index = function(t, name)
		local item = setmetatable({ Type = kind, Name = name }, ITEM)
		rawset(t, name, item)
		return item
	end })
	return enumCache[kind]
end })

local Inst = {}
Inst.__index = function(t, k)
	if k == "Parent" then return rawget(t, "_parent") end
	return Inst[k]
end
function Inst.__newindex(t, k, v)
	if k == "Parent" then
		local old = rawget(t, "_parent")
		if old then
			local i = table.find(old.Children, t)
			if i then table.remove(old.Children, i) end
		end
		if v then table.insert(v.Children, t) end
		rawset(t, "_parent", v)
		return
	end
	rawset(t, k, v)
end
local function new(class, name, props)
	local o = setmetatable({ ClassName = class, Name = name or class, Children = {}, Attributes = {} }, Inst)
	for k, v in props or {} do o[k] = v end
	return o
end
Instance = { new = function(class) return new(class, nil, { Visible = true, Enabled = true, AbsoluteSize = Vector2.new(100, 100), AbsolutePosition = Vector2.new(0, 0) }) end }
local IS = {
	GuiObject = { Frame = true, TextLabel = true, ImageLabel = true, TextButton = true, ImageButton = true },
	BasePart = { Part = true, MeshPart = true },
	LayerCollector = { ScreenGui = true },
}
function Inst:Add(child) child.Parent = self return child end
function Inst:IsA(class) return self.ClassName == class or class == "Instance" or (IS[class] ~= nil and IS[class][self.ClassName] == true) end
function Inst:GetChildren() return table.clone(self.Children) end
function Inst:GetDescendants()
	local l = {}
	for _, c in self.Children do
		table.insert(l, c)
		for _, d in c:GetDescendants() do table.insert(l, d) end
	end
	return l
end
function Inst:FindFirstChild(name, recursive)
	for _, c in if recursive then self:GetDescendants() else self.Children do
		if c.Name == name then return c end
	end
	return nil
end
function Inst:FindFirstChildOfClass(class)
	for _, c in self.Children do if c.ClassName == class then return c end end
	return nil
end
function Inst:IsDescendantOf(other)
	local p = self.Parent
	while p do
		if p == other then return true end
		p = p.Parent
	end
	return false
end
function Inst:Destroy() self.Parent = nil end
function Inst:GetAttribute(n) return self.Attributes[n] end
function Inst:SetAttribute(n, v) self.Attributes[n] = v end
typeof = function(v)
	local m = getmetatable(v)
	return if m == Inst then "Instance" elseif m == VEC then "Vector3" elseif m == ITEM then "EnumItem" else realTypeof(v)
end

------------------------------------------------------------------------------ arbre script / require sur SOURCES
local function world(gameId, player, stubs, services)
	local nodes = {}
	local function node(path)
		if nodes[path] then return nodes[path] end
		local n = { __path = path, __kids = {}, Name = string.match(path, "([^/]+)$") }
		nodes[path] = n
		local parentPath = string.match(path, "^(.*)/[^/]+$")
		if parentPath then
			local p = node(parentPath)
			n.Parent = p
			p.__kids[n.Name] = n
		end
		function n:FindFirstChild(child) return self.__kids[child] end
		function n:WaitForChild(child) return assert(self.__kids[child], "WaitForChild " .. child) end
		function n:GetChildren() local l = {} for _, k in self.__kids do table.insert(l, k) end return l end
		function n:IsA(class) return class == "ModuleScript" or class == "Instance" end
		function n:GetAttribute() return nil end
		function n:GetFullName() return self.__path end
		return setmetatable(n, { __index = function(self, k) return rawget(self, "__kids")[k] end })
	end
	for path in SOURCES do node((string.gsub(path, "%.luau$", ""))) end
	for path in stubs do node(path) end
	local shared = node("shared")
	services.ReplicatedStorage = {
		Shared = shared,
		WaitForChild = function(_, name) assert(name == "Shared", name) return shared end,
		FindFirstChild = function(_, name) return if name == "Shared" then shared else nil end,
	}
	services.Players = { LocalPlayer = player }
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0 }
	function fakeGame:GetService(name)
		return services[name] or setmetatable({}, { __index = function() return function() return false end end })
	end
	local cache, warns = {}, {}
	local function req(n)
		local path = n.__path
		if stubs[path] ~= nil then return stubs[path] end
		if cache[path] ~= nil then return cache[path] end
		local fn = assert(loadstring(assert(SOURCES[path .. ".luau"], "source absente : " .. path), "=" .. path))
		local env = setmetatable({ script = n, game = fakeGame, warn = function(m) table.insert(warns, tostring(m)) end, task = { spawn = function() end, delay = function() end, defer = function() end, wait = function() end } }, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	return { req = function(path) return req(node(path)) end, warns = warns }
end
local function signal(list) return { Connect = function(_, fn) table.insert(list, fn) end } end

local DEV_GAME = world(0, new("Player", "P"), {}, {}).req("shared/Config/Balance").Profiles.DevGameId

------------------------------------------------------------------------------ le vrai TutorialV4Controller, voisins joués à la main
-- opts : input ("Touch", "KeyboardAndMouse", "Gamepad"), sub (l'écran a-t-il un SubLabel ?).
local function game1(opts)
	local player = new("Player", "Local", { UserId = 1 })
	local gui = player:Add(new("PlayerGui", "PlayerGui"))
	local character = new("Model", "Character")
	local root = character:Add(new("Part", "HumanoidRootPart", { Position = vec(0, 0, 0) }))
	player.Character = character
	local size = { Visible = true, AbsoluteSize = Vector2.new(100, 100), AbsolutePosition = Vector2.new(0, 0), Position = dim(0, 0, 0, 0), Rotation = 0, ImageTransparency = 0, BackgroundTransparency = 0 }
	local function el(class, name, props)
		local o = new(class, name, size)
		for k, v in props or {} do o[k] = v end
		return o
	end
	-- UI_TutorialObjective du DEV (relevé dans la note du 22/12) : ObjectiveLabel, CheckIcon, barre ; pas de SubLabel aujourd'hui.
	local screen = gui:Add(el("ScreenGui", "UI_TutorialObjective", { Enabled = false }))
	local base = screen:Add(el("Frame", "Root"))
	local label = base:Add(el("TextLabel", "ObjectiveLabel", { Text = "", TextTransparency = 0, RichText = false, Position = dim(0.5, 0, 0.13, 0) }))
	local sub = if opts.sub then base:Add(el("TextLabel", "SubLabel", { Text = "", TextTransparency = 0, RichText = false })) else nil
	local icon = base:Add(el("ImageLabel", "CheckIcon", { Image = "rbxassetid://1", Visible = false }))
	local progress = base:Add(el("Frame", "ProgressBar"))
	progress:Add(el("Frame", "Fill", { Size = dim(1, 0, 1, 0) }))
	local gesture = gui:Add(el("ScreenGui", "UI_TutorialGesture", { Enabled = false }))
	local groot = gesture:Add(el("Frame", "Root"))
	for _, name in { "Hand", "Cursor", "HoldRing", "Steps" } do groot:Add(el("ImageLabel", name, { Visible = false, Size = dim(0, 10, 0, 10) })) end
	local hotbar = gui:Add(el("ScreenGui", "UI_Hotbar", { Enabled = true }))
	hotbar:Add(el("Frame", "Slot_Fists"))
	local slot = hotbar:Add(el("Frame", "Slot_Item", { AbsolutePosition = Vector2.new(0, 50) }))
	local shop = gui:Add(el("ScreenGui", "UI_WeaponShop", { Enabled = false }))
	local plot = new("Model", "Plot_1", { Attributes = { OwnerUserId = 1 } })
	plot:Add(new("Part", "Bounds", { CFrame = CFrame.new(vec(500, 0, 0)), Size = vec(20, 20, 20), Position = vec(500, 0, 0) }))
	local pad = plot:Add(new("Part", "CollectPad_01", { Position = vec(505, 0, 0) }))

	local workspaceObj = new("Workspace", "Workspace")
	workspaceObj.GetServerTimeNow = function() return clock end
	workspaceObj:Add(plot)
	workspaceObj:Add(character)
	local beats, shown = {}, {}
	local ps = { PromptShown = signal(shown), PromptHidden = signal({}), PromptButtonHoldBegan = signal({}), PromptButtonHoldEnded = signal({}), PromptTriggered = signal({}) }
	local s = { tuto = { Step = 0 }, slots = { { Key = "Fists", Kind = "Tool", Id = "Fists" } }, inv = {}, guiTarget = nil, sounds = {}, lock = false }
	local C = "client/Controllers/"
	local w = world(DEV_GAME, player, {
		[C .. "TutorialController"] = {
			GetState = function() return s.tuto end,
			SetGuiTarget = function(o) s.guiTarget = o end,
			SetGuideKey = function(k) s.guideKey = k end,
		},
		[C .. "HotbarController"] = { GetState = function() return { Enabled = true, Slots = s.slots, Count = #s.slots } end },
		[C .. "InventoryController"] = { GetState = function() return s.inv end },
		[C .. "LockpickController"] = { GetState = function() return { Open = s.lock } end },
		[C .. "UI/Motion"] = { TryPlaySound = function(name) table.insert(s.sounds, name) return true end, Pop = function() end },
		["shared/LoadingGate"] = { IsDone = function() return true end },
	}, {
		Workspace = workspaceObj,
		CollectionService = { GetTagged = function(_, tag) return if tag == "PlayerPlot" then { plot } else {} end },
		GuiService = { ReducedMotionEnabled = true },
		UserInputService = { PreferredInput = Enum.PreferredInput[opts.input], InputBegan = signal({}), TouchTap = signal({}), GetStringForKeyCode = function(_, code) return code.Name end, GetConnectedGamepads = function() return {} end },
		ProximityPromptService = ps,
		RunService = { Heartbeat = signal(beats), IsStudio = function() return false end },
	})
	local controller = w.req("client/Controllers/TutorialV4Controller")
	controller.Start()
	local t = { texts = {}, ticks = {}, placed = 0, misplaced = 0, w = w, s = s, player = player, root = root, slot = slot, shop = shop, pad = pad, controller = controller }
	local lastText, lastIcon = "", false
	-- `seconds` de jeu, image par image : note chaque texte montré (nouveau) et chaque coche allumée (avec la consigne finie).
	function t.play(seconds)
		for _ = 1, math.floor(seconds / 0.1 + 0.5) do
			clock += 0.1
			local was = label.Text
			label.TextBounds = Vector2.new(10 * #was, 34)
			for _, beat in beats do beat(0.1) end
			-- L-1037 (24/12) : la coche, 24 px, à 19 px du bout du texte, centrée sur sa ligne.
			if icon.Visible and label.Text == was then
				local p, z = icon.Position, icon.Size
				t.placed += 1
				if not (p.X.Scale == 0.5 and p.X.Offset == 5 * #was + 31 and p.Y.Scale == 0.13 and p.Y.Offset == 0 and z.X.Offset == 24 and z.Y.Offset == 24 and z.X.Scale == 0) then
					t.misplaced += 1
				end
			end
			local text = if screen.Enabled and label.Visible then label.Text else ""
			if text ~= lastText then
				lastText = text
				table.insert(t.texts, text)
			end
			local lit = screen.Enabled and icon.Visible
			if lit and not lastIcon then table.insert(t.ticks, text) end
			lastIcon = lit
		end
		return t
	end
	function t.now() return lastText end
	function t.sub() return if sub and sub.Visible and sub.Text ~= "" then sub.Text else nil end
	function t.bar() return progress.Visible end
	function t.prompt(name)
		if name then
			for _, fn in shown do fn({ Name = name, Enabled = true, Parent = workspaceObj, ActionText = "Go", HoldDuration = 1, KeyboardKeyCode = Enum.KeyCode.E, GamepadKeyCode = Enum.KeyCode.ButtonX, IsDescendantOf = function() return true end }) end
		else
			for _, fn in shown do fn({ Name = "Autre", Enabled = false, Parent = workspaceObj, ActionText = "" }) end
		end
	end
	return t
end

local HOME, STREET = vec(500, 0, 0), vec(0, 0, 0)
local ITEM_SLOT = { Key = "Item", Kind = "Item", Id = "Z1_Test", AntiTheft = true }
local FISTS = { Key = "Fists", Kind = "Tool", Id = "Fists" }

-- Le parcours complet du serveur (étapes et indices de TutorialService, tuto v7, cadeau tôt). wait : s passées sur le tapis après
-- la fin de l'étape 6 avant de sauter. Rend la partie et ce qui est noté à chaque étape.
local function parcours(opts, wait)
	local t = game1(opts)
	local s, note = t.s, {}
	local function go(step, hint, target, have, need)
		s.tuto = { Step = step, Hint = hint, Target = target, Have = have, Need = need }
	end
	local function mark(name) note[name] = { text = t.now(), sub = t.sub(), key = t.controller.GetState().Key, demo = t.controller.GetState().Demo, slot = s.guiTarget == t.slot, bar = t.bar() } end
	go(1, nil, vec(60, 0, 0)) t.play(2) mark("loin")
	t.root.Position = vec(55, 0, 0) t.play(2) mark("vitre")
	t.player.Attributes.TutorialHitAt = clock
	go(2, nil, vec(60, 0, 0)) t.play(2) mark("coup")
	go(3, nil, vec(70, 0, 0)) t.play(2) mark("colis")
	t.prompt("GrabPrompt") t.play(1) mark("ouvrir")
	t.prompt(nil)
	go(3, "WaitReveal", vec(70, 0, 0)) t.play(3) mark("film")
	go(3, "GrabItem", vec(70, 0, 0)) t.prompt("ShelfItemPrompt") t.play(2) mark("objet")
	t.prompt(nil)
	t.player.Attributes.Carrying = "Common"
	go(4, nil, HOME) t.play(3) mark("fuite")
	t.player.Attributes.Carrying = nil
	s.slots = { FISTS, ITEM_SLOT }
	go(4, "PlaceFloorItem", HOME) t.play(2) mark("rentrer")
	t.root.Position = HOME t.play(0.5) mark("case0")
	t.play(1.5) mark("case")
	s.inv = { Placing = {} , AimValid = true } t.play(2) mark("sol")
	s.inv = {} s.slots = { FISTS }
	for left = 5, 1, -1 do go(5, "WaitUnlock", HOME, left, 5) t.play(1) if left == 3 then mark("antivol") end end
	go(5, "TakeUnlocked", HOME) t.prompt("UnboxPrompt") t.play(2) mark("reprendre")
	go(5, "DisplayUnlocked", HOME) t.prompt("DisplayHeldPrompt") t.play(2) mark("exposer")
	t.prompt(nil)
	go(5, "CollectCash", t.pad.Position) t.play(2) mark("dalle")
	t.player.Attributes.Cash = 3
	go(6, "TutorialGift", nil) t.play(4) mark("cadeau")
	go(6, nil, vec(520, 0, 0), 0, 5) t.play(2) mark("tapis")
	t.player.Attributes.TrainingMachine = "Treadmill"
	for n = 1, 4 do go(6, nil, vec(520, 0, 0), n, 5) t.play(1) end mark("course")
	go(7, "CollectCash", t.pad.Position, 3, 110) t.play(wait) mark("saut")
	t.player.Attributes.TrainingMachine = nil
	t.play(0.1) mark("descendu0")
	t.play(2) mark("argent")
	t.pad.Attributes = { PadCash = 5, PadRate = 0, PadAt = clock } t.play(1) mark("dalle7")
	t.player.Attributes.Cash = 110
	go(7, nil, vec(400, 0, 0), 110, 110) t.play(2) mark("comptoir")
	t.prompt("WeaponShopPrompt") t.play(2) mark("invite")
	t.prompt(nil) t.shop.Enabled = true t.play(2) mark("acheter")
	t.shop.Enabled = false t.root.Position = STREET
	go(10, "StealAnother", vec(60, 0, 0)) t.play(2) mark("vitre2loin")
	t.root.Position = vec(55, 0, 0) t.play(2) mark("vitre2")
	go(10, "SecondBox", vec(70, 0, 0)) t.play(2) mark("colis2")
	go(10, "WaitReveal", vec(70, 0, 0)) t.play(2)
	go(10, "GrabItem", vec(70, 0, 0)) t.play(2) mark("objet2")
	t.player.Attributes.Carrying = "Common"
	go(10, "CarryHome", HOME) t.play(2) mark("fuite2")
	t.player.Attributes.Carrying = nil
	go(10, "TutorialComplete", nil) t.play(4) mark("fin")
	go(0) t.play(1)
	t.note = note
	check(#t.w.warns == 0, `aucune erreur du contrôleur ({t.w.warns[1] or ""})`)
	check(t.placed > 0 and t.misplaced == 0, `coche à droite de la consigne ({t.placed} images, {t.misplaced} mal placées)`)
	return t, note
end

------------------------------------------------------------------------------ interrupteur
do
	local w = world(DEV_GAME, new("Player", "P"), {}, {})
	local features, V4 = w.req("shared/Config/Features"), w.req("shared/TutorialV4")
	if ON then
		check(V4.On(features, false, "TutorialShort"), "passe on : TutorialShort allumé dans la copie")
	else
		check(features.TutorialShort ~= true and features.TutorialShortDev ~= true, "éteint en PROD et dans le DEV")
	end
end

local GIFT = "YOU GOT A HOVERBOARD!"
------------------------------------------------------------------------------ 1. le parcours complet
if ON then
	for _, case in { { "Touch", false }, { "Touch", true }, { "KeyboardAndMouse", false }, { "Gamepad", false }, { "Gamepad", true } } do
		local input, hasSub = case[1], case[2]
		local name = `{input}, {if hasSub then "avec" else "sans"} SubLabel`
		local pad = input == "Gamepad"
		local t, n = parcours({ input = input, sub = hasSub }, 4)
		local want = { "BREAK THE WINDOW", "STEAL THE ITEM", "", "STEAL THE ITEM", "RUN TO YOUR SHOP!" }
		if pad then table.insert(want, "PRESS R1 FOR YOUR ITEM") end
		for _, text in {
			"PLACE IT ON THE FLOOR", "DISPLAY YOUR ITEM", "COLLECT YOUR CASH", if hasSub then GIFT else GIFT .. "\n+$6,250/s", "RUN ON THE TREADMILL",
			"JUMP TO GET OFF THE TREADMILL", "COLLECT YOUR CASH", "BUY THE PLUNGER",
			"BREAK THE WINDOW", "STEAL THE ITEM", "", "STEAL THE ITEM", "RUN TO YOUR SHOP!", "TUTORIAL COMPLETE!", "",
		} do table.insert(want, text) end
		local got = table.clone(t.texts)
		for i, text in got do got[i] = string.gsub(text, "<[^>]+>", "") end
		same(got, want, `{name} : les textes dans l'ordre`)
		-- Une coche par consigne finie, notée avec le texte de la consigne finie.
		local ticks = {}
		for i, text in t.ticks do ticks[i] = string.gsub(string.gsub(text, "<[^>]+>", ""), "\n.*", "") end
		same(ticks, {
			"BREAK THE WINDOW", "STEAL THE ITEM", "RUN TO YOUR SHOP!", "PLACE IT ON THE FLOOR", "DISPLAY YOUR ITEM", "COLLECT YOUR CASH",
			"JUMP TO GET OFF THE TREADMILL", "COLLECT YOUR CASH", "BUY THE PLUNGER",
			"BREAK THE WINDOW", "STEAL THE ITEM", "RUN TO YOUR SHOP!",
		}, `{name} : une coche par consigne`)
		-- Lignes secondaires : avec SubLabel seulement, et seulement à ces moments.
		-- L-1032 (Cantin 23/12, TutoWhy au DEV) : à quoi ça sert, au tapis et à la boutique (attente d'avant : tests.luau.avant-pourquoi).
		local subs = { antivol = "UNLOCKS IN 3s", tapis = "SPEED HELPS YOU ESCAPE", course = "THEN JUMP TO GET OFF", argent = "$3 / $110", dalle7 = "$3 / $110", comptoir = "BREAKS WINDOWS FASTER", invite = "BREAKS WINDOWS FASTER" }
		for moment, at in n do
			if moment ~= "cadeau" and moment ~= "fin" then
				check(at.sub == (if hasSub then subs[moment] else nil), `{name} : ligne secondaire « {moment} » (reçu {tostring(at.sub)})`)
			end
		end
		-- Le guidage n'a pas bougé : mêmes clés qu'avant (flèches, rectangle et aide sont choisis d'après elles).
		for moment, key in {
			loin = "GoToStore", vitre = "Smash", coup = "Smash", colis = "GoToBox", ouvrir = "OpenBox", film = "Opening", objet = "TakeItem",
			fuite = "RunToSafety", rentrer = "GoToShop", case = "SelectItem", sol = "PlaceFloor", antivol = "Unlocking", reprendre = "TakeUnlocked",
			exposer = "DisplayItem", dalle = "StepOnPad", tapis = "StepOnTreadmill", course = "StayOnTreadmill", saut = "JumpOff",
			argent = "CollectMore", dalle7 = "StepOnPad", comptoir = "GoToToolShop", invite = "OpenShop", acheter = "BuyTool",
			vitre2loin = "StealAnother", vitre2 = "Smash", colis2 = "GoToBox", objet2 = "TakeItem", fuite2 = "RunToSafety",
		} do
			check(n[moment].key == key, `{name} : clé « {moment} » (reçu {n[moment].key})`)
		end
		-- La main tout de suite sur la case (0,5 s après l'entrée), et la case éclairée.
		check(n.case0.slot, `{name} : la case de l'objet est la cible`)
		check(n.case0.demo == (if pad then nil elseif input == "Touch" then "Hand" else "Cursor"), `{name} : la main tout de suite sur la case (reçu {tostring(n.case0.demo)})`)
		check(n.course.bar and not n.saut.bar, `{name} : barre des 5 s pendant la course, plus après`)
	end
else
	-- Coupé : les textes d'aujourd'hui, écrits à la main (tableau de la note du 22/12), même parcours.
	for _, input in { "Touch", "Gamepad" } do
		local t, n = parcours({ input = input, sub = false }, 4)
		local got = table.clone(t.texts)
		for i, text in got do got[i] = string.gsub(text, "<[^>]+>", "") end
		same(got, {
			"GO TO THE STORE", "BREAK THE WINDOW", "OPEN THE BOX", "", "TAKE THE ITEM", "RUN TO YOUR SHOP!",
			if input == "Touch" then "TAP YOUR ITEM BELOW" else "PRESS R1 FOR YOUR ITEM", "PLACE IT ON THE FLOOR",
			"WAIT 5 SECONDS", "WAIT 4 SECONDS", "WAIT 3 SECONDS", "WAIT 2 SECONDS", "WAIT 1 SECOND", "TAKE YOUR ITEM", "DISPLAY YOUR ITEM",
			"STEP ON THE GREEN PAD", GIFT .. "\n+$6,250/s", "RUN ON THE TREADMILL", "JUMP TO GET OFF THE TREADMILL", "GET $110", "GO TO THE TOOL SHOP",
			"BUY THE PLUNGER", "STEAL ANOTHER ITEM", "BREAK THE WINDOW", "OPEN THE BOX", "", "TAKE THE ITEM", "RUN TO YOUR SHOP!",
			"TUTORIAL COMPLETE!", "",
		}, `coupé, {input} : les textes d'aujourd'hui`)
		check(n.case0.demo == nil, "coupé : la main sur la case seulement après 4 s, comme avant")
		check(n.saut.text == "JUMP TO GET OFF THE TREADMILL", "coupé : le texte du saut dès l'étape 7")
		-- Tout ce que le contrôleur montre, pour comparer à la base (run.sh trace).
		if TRACE then
			for _, moment in { "loin", "vitre", "coup", "colis", "ouvrir", "film", "objet", "fuite", "rentrer", "case0", "case", "sol", "antivol", "reprendre", "exposer", "dalle", "cadeau", "tapis", "course", "saut", "descendu0", "argent", "dalle7", "comptoir", "invite", "acheter", "vitre2loin", "vitre2", "colis2", "objet2", "fuite2", "fin" } do
				local at = n[moment]
				print(`TRACE {input} {moment} {at.text} {tostring(at.sub)} {at.key} {tostring(at.demo)} {tostring(at.slot)} {tostring(at.bar)}`)
			end
			print("TRACE coches " .. table.concat(t.ticks, " | "))
			print("TRACE sons " .. table.concat(t.s.sounds, " | "))
		end
	end
end

if ON then
	-------------------------------------------------------------------------- 2. le saut
	for _, hasSub in { false, true } do
		local t = game1({ input = "Touch", sub = hasSub })
		local name = if hasSub then "avec SubLabel" else "sans SubLabel"
		t.root.Position = HOME
		t.player.Attributes.TrainingMachine = "Treadmill"
		t.s.tuto = { Step = 6, Have = 4, Need = 5 } t.play(1)
		check(t.now() == "RUN ON THE TREADMILL" and t.sub() == (if hasSub then "THEN JUMP TO GET OFF" else nil), `{name} : la course`)
		t.s.tuto = { Step = 7, Hint = "CollectCash", Target = t.pad.Position, Have = 3, Need = 110 }
		t.player.Attributes.Cash = 3
		t.play(1.9)
		check(t.now() == "RUN ON THE TREADMILL" and t.sub() == (if hasSub then "THEN JUMP TO GET OFF" else nil), `{name} : 1,9 s après la fin, pas encore le secours (reçu {t.now()})`)
		check(#t.ticks == 0, `{name} : pas de coche tant qu'il est dessus`)
		t.play(0.5)
		check(t.now() == "JUMP TO GET OFF THE TREADMILL" and t.sub() == nil, `{name} : 2,4 s après, le secours (reçu {t.now()})`)
		t.play(10)
		check(t.now() == "JUMP TO GET OFF THE TREADMILL", `{name} : le secours reste tant qu'il est dessus`)
		t.player.Attributes.TrainingMachine = nil
		t.play(0.1)
		check(#t.ticks == 1, `{name} : descendu, la coche tout de suite`)
		t.play(1.5)
		check(t.now() == "COLLECT YOUR CASH", `{name} : puis la consigne suivante (reçu {t.now()})`)
		-- Remonté exprès à l'étape 7 : le texte du saut tout de suite, jamais « RUN ON THE TREADMILL » (déjà fait).
		t.player.Attributes.TrainingMachine = "Treadmill" t.play(0.2)
		check(t.now() == "JUMP TO GET OFF THE TREADMILL", `{name} : remonté à l'étape 7, le saut tout de suite (reçu {t.now()})`)
		t.player.Attributes.TrainingMachine = nil t.play(2)
		check(t.now() == "COLLECT YOUR CASH" and #t.w.warns == 0, `{name} : redescendu`)
	end
	do -- Saute avant 2 s : le texte de secours n'apparaît jamais.
		local t = parcours({ input = "Touch", sub = false }, 1)
		check(table.find(t.texts, "JUMP TO GET OFF THE TREADMILL") == nil, "saute 1 s après : jamais le texte de secours")
		check(#t.ticks == 12, `saute 1 s après : 12 coches aussi (reçu {#t.ticks})`)
	end

	-------------------------------------------------------------------------- 3. reprise à chaque étape (nouvelle session)
	local function resume(step, hint, setup, want, what)
		local t = game1({ input = "Touch", sub = true })
		t.root.Position = HOME
		t.s.tuto = { Step = step, Hint = hint, Target = vec(60, 0, 0) }
		t.player.Attributes.Cash = 3
		if setup then setup(t) end
		t.play(1.5)
		check(t.now() == want and #t.ticks == 0 and #t.w.warns == 0, `reprise à l'étape {step}, {what} : « {want} », sans coche (reçu {t.now()}, {#t.ticks})`)
		return t
	end
	resume(1, nil, nil, "BREAK THE WINDOW", "vitrine loin")
	resume(2, nil, nil, "BREAK THE WINDOW", "vitrine entamée")
	resume(3, nil, nil, "STEAL THE ITEM", "colis")
	resume(4, "PlaceFloorItem", function(t) t.s.slots = { FISTS, ITEM_SLOT } end, "PLACE IT ON THE FLOOR", "objet rangé, chez lui")
	resume(4, "PlaceFloorItem", function(t) t.s.slots = { FISTS } end, "PLACE IT ON THE FLOOR", "sans case à l'écran")
	resume(4, "PlaceFloorItem", function(t) t.root.Position = STREET end, "RUN TO YOUR SHOP!", "dehors")
	resume(5, "WaitUnlock", nil, "DISPLAY YOUR ITEM", "antivol, sans décompte")
	resume(5, "TakeUnlocked", nil, "DISPLAY YOUR ITEM", "objet au sol")
	resume(5, "PlaceItem", nil, "DISPLAY YOUR ITEM", "objet libre")
	resume(5, "CollectCash", nil, "COLLECT YOUR CASH", "dalle")
	resume(6, nil, nil, "RUN ON THE TREADMILL", "tapis")
	resume(7, "CollectCash", nil, "COLLECT YOUR CASH", "argent manquant")
	resume(7, nil, function(t) t.player.Attributes.Cash = 200 end, "BUY THE PLUNGER", "assez d'argent")
	resume(10, "StealAnother", nil, "BREAK THE WINDOW", "second vol")

	-------------------------------------------------------------------------- 4. textes de circonstance gardés
	resume(1, "WaitWindow", nil, "WAIT FOR THE WINDOW", "aucune vitrine")
	resume(3, "FindOpenStore", nil, "FIND AN OPEN STORE", "entrée fermée")
	resume(3, "GuardLight", nil, "GET OUT OF THE LIGHT", "sous la lampe")
	resume(3, "WaitReveal", function(t) t.s.lock = true end, "TAP IN THE ZONE", "crochetage")
	resume(5, "StealAgain", nil, "STEAL ANOTHER ITEM", "objet volé")
	resume(7, "StealAgain", nil, "STEAL ANOTHER ITEM", "objet volé")
	resume(1, "Night", nil, "RUN TO YOUR SHOP!", "la nuit dehors")
	resume(1, "NightTrain", nil, "RUN ON THE TREADMILL", "la nuit chez lui")
	do -- Un détour par une circonstance n'ajoute pas de coche.
		local t = game1({ input = "Touch", sub = false })
		t.s.tuto = { Step = 3, Target = vec(70, 0, 0) } t.play(1)
		t.s.tuto = { Step = 3, Hint = "GuardLight" } t.play(1)
		t.s.tuto = { Step = 3, Target = vec(70, 0, 0) } t.play(1)
		check(t.now() == "STEAL THE ITEM" and #t.ticks == 0, "sorti de la lampe : STEAL THE ITEM, aucune coche")
	end

	-------------------------------------------------------------------------- 5. tuto v7 coupé : TutorialShort seul ne fait rien
	do
		local w = world(DEV_GAME, new("Player", "P"), {}, {})
		local g = w.req("shared/TutorialV4").Resolve({ step = 1, input = "Touch", v5 = true, v7 = false, short = true, targetDistance = 60, storeName = "KIOSK" })
		check(g.Text == "GO TO THE KIOSK", "sans le tuto v7 : le texte d'avant")
	end
end

------------------------------------------------------------------------------ 6. son d'étape et étiquette de mesure (vrais textes des sources)
local function slice(path, from, to)
	local src = SOURCES[path]
	local a = assert(string.find(src, from, 1, true), from)
	local b = assert(string.find(src, to, a + #from, true), to)
	return string.sub(src, a, b - 1)
end
do
	local text = slice("client/Controllers/TutorialController.luau", "local function cheerStep(", "local function onStep(")
	for _, case in { { 1, nil, not ON }, { 1, "Treadmill", not ON }, { 2, nil, true }, { 3, nil, true }, { 6, "Treadmill", not ON }, { 6, nil, true }, { 7, nil, true } } do
		local played = 0
		local env = {
			cheered = {}, isDev = false, Features = { TutorialShort = ON },
			v4On = function() return true end, v7On = function() return true end,
			localPlayer = { GetAttribute = function(_, name) return if name == "TrainingMachine" then case[2] else nil end },
			uiModule = function() return { TryPlaySound = function() played += 1 return true end } end,
		}
		local fn = assert(loadstring(text .. "\nreturn cheerStep"))
		setfenv(fn, setmetatable(env, { __index = getfenv(0) }))
		fn()(case[1])
		check((played == 1) == case[3], `étape {case[1]} passée ({tostring(case[2])}) : son {if case[3] then "joué" else "muet, la consigne continue"}`)
	end
	local variantText = slice("server/Services/TutorialService.luau", "local function variant(", "local function tAction(")
	for _, case in { { true, true, true, "V4Short" }, { true, true, false, "V4" }, { true, false, true, "V4" }, { false, false, true, "V3" } } do
		local fn = assert(loadstring("local v4, v7, auditOn = ...\n" .. variantText .. "\nreturn variant()"))
		local label = fn(function() return case[1] end, function() return case[2] end, function(name) return name == "TutorialShort" and case[3] end)
		check(label == case[4], `étiquette de mesure {case[4]} (reçu {label})`)
	end
end

print(`{checks} vérification(s), {fails} échec(s)`)
