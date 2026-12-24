-- Banc tutoreward2212 : scénarios (voir run.sh). SOURCES, PASS et VERBOSE posés par run.sh. Attendus écrits à la main d'après
-- docs/claude/notes/2026-12-22_ecran_cadeau_tuto.md (Clément). PASS : "tot" (cadeau tôt, Hoverboard), "fin" (cadeau de la fin,
-- Galaxy Projector), "off" (TutoRewardScreen coupé).
local EARLY, OFF = string.sub(PASS, 1, 3) ~= "fin", PASS == "off"
-- 24/12 (Cantin, TutoHoverboardEnd) : passe « finhover », le Hoverboard donné à la fin.
local HOVERB = EARLY or PASS == "finhover"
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
local function eq(got, want, what)
	check(got == want, `{what} : {want}{if got == want then "" else ` (reçu : {got})`}`)
end
local function near(got, want, eps, what)
	check(type(got) == "number" and math.abs(got - want) <= eps, `{what} : {want} (reçu : {got})`)
end

------------------------------------------------------------------------------ faux Roblox
local clock = 1000
local realOs, realTypeof = os, typeof
os = setmetatable({ clock = function() return clock end }, { __index = realOs })
local VEC = {}
local function vec(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, VEC) end
VEC.__index = function(v, k) return if k == "Magnitude" then math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z) else nil end
VEC.__add = function(a, b) return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
VEC.__sub = function(a, b) return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
VEC.__div = function(a, n) return vec(a.X / n, a.Y / n, a.Z / n) end
VEC.__mul = function(a, n) return vec(a.X * n, a.Y * n, a.Z * n) end
VEC.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
Vector3 = { new = vec, zero = vec() }
Vector2 = { new = function(x, y) return vec(x, y) end, zero = vec() }
local function dim(xs, xo, ys, yo) return { X = { Scale = xs, Offset = xo }, Y = { Scale = ys, Offset = yo } } end
UDim2 = { new = dim, fromOffset = function(x, y) return dim(0, x, 0, y) end, fromScale = function(x, y) return dim(x, 0, y, 0) end }
local function anything() return setmetatable({}, { __index = function() return function() return {} end end }) end
CFrame = { new = function(p) return { Position = p, PointToObjectSpace = function(self, q) return q - self.Position end } end }
Color3, UDim, ColorSequence, NumberRange, NumberSequence, BrickColor = anything(), anything(), anything(), anything(), anything(), anything()
RaycastParams, OverlapParams, ColorSequenceKeypoint, NumberSequenceKeypoint = anything(), anything(), anything(), anything()
TweenInfo = { new = function(time, style, direction) return { Time = time or 1, Style = style, Direction = direction } end }
local ITEM = { __tostring = function(e) return `Enum.{e.Type}.{e.Name}` end }
local enumCache = {}
Enum = setmetatable({}, { __index = function(_, kind)
	enumCache[kind] = enumCache[kind] or setmetatable({}, { __index = function(t, name)
		local item = setmetatable({ Type = kind, Name = name, Value = 0 }, ITEM)
		rawset(t, name, item)
		return item
	end })
	return enumCache[kind]
end })
local function signal()
	local s = { list = {} }
	function s:Connect(fn)
		local c = { Connected = true }
		function c:Disconnect() c.Connected = false s.list[c] = nil end
		s.list[c] = fn
		return c
	end
	function s:Fire(...)
		local now = {}
		for c, fn in s.list do table.insert(now, { c, fn }) end
		for _, pair in now do if pair[1].Connected then pair[2](...) end end
	end
	return s
end
local SIGNALS = {}
for _, n in { "Activated", "MouseEnter", "MouseLeave", "MouseButton1Down", "MouseButton1Up", "InputBegan", "InputEnded", "InputChanged", "AncestryChanged", "ChildAdded", "ChildRemoved", "DescendantAdded", "DescendantRemoving", "Changed", "Destroying", "SelectionGained", "SelectionLost" } do SIGNALS[n] = true end
local IS = {
	GuiObject = { Frame = true, TextLabel = true, ImageLabel = true, TextButton = true, ImageButton = true },
	GuiButton = { TextButton = true, ImageButton = true },
	BasePart = { Part = true, MeshPart = true },
	LayerCollector = { ScreenGui = true },
}
local M = {} -- méthodes
local Inst = {}
Inst.__index = function(t, k)
	if M[k] then return M[k] end
	if SIGNALS[k] then
		local s = signal()
		rawget(t, "_sig")[k] = rawget(t, "_sig")[k] or s
		return rawget(t, "_sig")[k]
	end
	return rawget(t, "_p")[k]
end
Inst.__newindex = function(t, k, v)
	local p = rawget(t, "_p")
	local old = p[k]
	if k == "Parent" then
		if old then
			local i = table.find(old.Children, t)
			if i then table.remove(old.Children, i) end
		end
		if v then table.insert(v.Children, t) end
	end
	p[k] = v
	local s = rawget(t, "_prop")[k]
	if s and old ~= v then s:Fire() end
end
local function new(class, name, props)
	local o = setmetatable({ _p = { ClassName = class, Name = name or class, Children = {}, Attributes = {} }, _sig = {}, _prop = {} }, Inst)
	for k, v in props or {} do o[k] = v end
	return o
end
local function el(class, name, props)
	local o = new(class, name, { Visible = true, Enabled = true, Active = true, Selectable = true, Text = "", RichText = false, Image = "", TextTransparency = 0, ImageTransparency = 0, BackgroundTransparency = 0, Rotation = 0, DisplayOrder = 0, LayoutOrder = 0, Scale = 1, Value = 0, AbsoluteSize = Vector2.new(100, 100), AbsolutePosition = Vector2.new(0, 0), AnchorPoint = Vector2.new(0.5, 0.5), Position = dim(0.5, 0, 0.5, 0), Size = dim(0.1, 0, 0.1, 0) })
	for k, v in props or {} do o[k] = v end
	return o
end
Instance = { new = function(class) return el(class) end }
function M:Add(child) child.Parent = self return child end
function M:IsA(class) return self.ClassName == class or class == "Instance" or (IS[class] ~= nil and IS[class][self.ClassName] == true) end
function M:GetChildren() return table.clone(self.Children) end
function M:GetDescendants()
	local l = {}
	for _, c in self.Children do
		table.insert(l, c)
		for _, d in c:GetDescendants() do table.insert(l, d) end
	end
	return l
end
function M:FindFirstChild(name, recursive)
	for _, c in if recursive then self:GetDescendants() else self.Children do if c.Name == name then return c end end
	return nil
end
function M:WaitForChild(name) return self:FindFirstChild(name) end
function M:FindFirstChildOfClass(class)
	for _, c in self.Children do if c.ClassName == class then return c end end
	return nil
end
function M:FindFirstAncestorWhichIsA(class)
	local p = self.Parent
	while p and not p:IsA(class) do p = p.Parent end
	return p
end
function M:FindFirstAncestor(name)
	local p = self.Parent
	while p and p.Name ~= name do p = p.Parent end
	return p
end
function M:IsDescendantOf(other)
	local p = self.Parent
	while p do if p == other then return true end p = p.Parent end
	return false
end
function M:Destroy() self.Parent = nil end
function M:Clone()
	local copy = new(self.ClassName, self.Name)
	for k, v in rawget(self, "_p") do if k ~= "Children" and k ~= "Parent" and k ~= "Attributes" then copy[k] = v end end
	for k, v in self.Attributes do copy.Attributes[k] = v end
	for _, c in self.Children do c:Clone().Parent = copy end
	return copy
end
function M:GetFullName() return self.Name end
function M:GetAttribute(n) return self.Attributes[n] end
function M:SetAttribute(n, v) self.Attributes[n] = v end
function M:GetAttributeChangedSignal() return signal() end
function M:GetPropertyChangedSignal(k)
	local all = rawget(self, "_prop")
	all[k] = all[k] or signal()
	return all[k]
end
typeof = function(v)
	local m = getmetatable(v)
	return if m == Inst then "Instance" elseif m == VEC then "Vector3" elseif m == ITEM then "EnumItem" else realTypeof(v)
end

local function ease(u, style, direction)
	local function curve(x)
		if style.Name == "Quad" then return x * x end
		if style.Name == "Back" then return x * x * (2.70158 * x - 1.70158) end
		return x
	end
	if direction.Name == "In" then return curve(u) end
	return 1 - curve(1 - u)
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
	local w = { warns = {}, delayed = {} }
	local fakeTask = {
		spawn = function(fn, ...) fn(...) end,
		defer = function(fn, ...) fn(...) end,
		delay = function(s, fn, ...) table.insert(w.delayed, { at = clock + s, fn = fn, args = { ... } }) end,
		wait = function() end,
	}
	local cache = {}
	local function req(n)
		local path = n.__path
		if stubs[path] ~= nil then return stubs[path] end
		if cache[path] ~= nil then return cache[path] end
		local fn = assert(loadstring(assert(SOURCES[path .. ".luau"], "source absente : " .. path), "=" .. path))
		local env = setmetatable({ script = n, game = fakeGame, warn = function(m) table.insert(w.warns, tostring(m)) end, print = function() end, task = fakeTask }, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	w.req = function(path) return req(node(path)) end
	return w
end
local DEV_GAME = world(0, new("Player", "P"), {}, {}).req("shared/Config/Balance").Profiles.DevGameId

local HOVER, GALAXY = "Z3_Hoverboard", "Z3_ProjecteurGalaxie"
local GIFT = if HOVERB then HOVER else GALAXY

-- UI_TutoReward de Clément, version Hoverboard, d'après la note (Stage plus haut que large ici pour vérifier les repères).
local function rewardScreen(opts)
	local gui = el("ScreenGui", "UI_TutoReward", { Enabled = false })
	local stage = gui:Add(el("Frame", "Stage", { AbsoluteSize = Vector2.new(1688, 780), Size = dim(1, 0, 1, 0) }))
	local band = stage:Add(el("Frame", if opts.otherNames then "Ruban" else "Band", { Size = dim(1, 0, 0.5, 0), Position = dim(0.5, 0, 0.4, 0) }))
	band:Add(el("ImageLabel", "BandRays", { Rotation = 5 }))
	for _, name in { "FilmTop", "FilmBottom" } do
		local film = stage:Add(el("Frame", name, { AbsoluteSize = Vector2.new(1688, 40) }))
		film:Add(el("Frame", "Tiles", { Position = dim(0.2, 0, 0, 0), Attributes = { StepScale = 0.05 } }))
	end
	stage:Add(el("ImageLabel", "ObjectRays"))
	for _, name in { "ItemShadow", "Item" } do
		local object = stage:Add(el("ImageLabel", name, { Image = "studio", Rotation = -9, Position = dim(0.5, 0, 0.3, 4), Attributes = { [HOVER] = `img-{name}-hover`, ["Scale_" .. HOVER] = 1.2, [GALAXY] = `img-{name}-galaxy`, ["Scale_" .. GALAXY] = 0.8 } }))
		object:Add(el("UIScale", "UIScale", { Scale = 1.1 }))
	end
	for _, name in { "Title", "ItemName", "Gain", "BonusLabel" } do stage:Add(el("TextLabel", name, { Text = "studio " .. name })) end
	for _, name in { "Separator", "CashPill", "SpeedPill" } do stage:Add(el("Frame", name)) end
	local lock = stage:Add(el("Frame", "LockTag"))
	lock:Add(el("TextLabel", "Time", { Text = "studio Time" }))
	stage:Add(el("TextButton", if opts.otherNames then "Fermer" else "OkButton"))
	return gui
end

-- Une partie : vrais TutorialV4Controller, UI/TutoReward, UI/HudMask, UI/Motion, UI/PanelFocus et NotifyController.
local function game1(opts)
	opts = opts or {}
	local player = new("Player", "Local", { UserId = 1 })
	local gui = player:Add(new("PlayerGui", "PlayerGui"))
	local character = new("Model", "Character")
	character:Add(new("Part", "HumanoidRootPart", { Position = vec(0, 0, 0) }))
	local humanoid = character:Add(new("Humanoid", "Humanoid", { Health = 100 }))
	player.Character = character
	local screen = gui:Add(el("ScreenGui", "UI_TutorialObjective", { Enabled = false }))
	local base = screen:Add(el("Frame", "Root"))
	local label = base:Add(el("TextLabel", "ObjectiveLabel"))
	base:Add(el("TextLabel", "ObjectiveBonus", { Visible = false, TextColor3 = { ToHex = function() return "8DFF2A" end } }))
	local gesture = gui:Add(el("ScreenGui", "UI_TutorialGesture", { Enabled = false }))
	local groot = gesture:Add(el("Frame", "Root"))
	for _, name in { "Hand", "Cursor", "HoldRing", "Steps" } do groot:Add(el("ImageLabel", name, { Visible = false })) end
	local hud = gui:Add(el("ScreenGui", "UI_HUD"))
	local hotbar = gui:Add(el("ScreenGui", "UI_Hotbar"))
	local other = gui:Add(el("ScreenGui", "UI_Truck")) -- un écran que le masque du tuto laisse
	local rewards = gui:Add(el("ScreenGui", "UI_Upgrades", { Enabled = false, Attributes = { ScreenGroup = "Menu" } }))
	local escape = gui:Add(el("ScreenGui", "UI_Escape", { Enabled = false }))
	local banner = escape:Add(el("Frame", "SecuredBanner"))
	local toast = gui:Add(el("ScreenGui", "UI_Toast", { Enabled = false }))
	toast:Add(el("Frame", "Stack")):Add(el("TextLabel", "Template", { Visible = false }))
	local reward = if opts.noScreen then nil else gui:Add(rewardScreen(opts))
	if opts.tweak then opts.tweak(reward) end

	local workspaceObj = new("Workspace", "Workspace")
	workspaceObj.GetServerTimeNow = function() return clock end
	workspaceObj:Add(character)
	local beat = signal()
	local tweens = {}
	local s = { tuto = { Step = 0 }, items = {}, chased = false, sounds = {} }
	local C = "client/Controllers/"
	local prompts = { PromptShown = signal(), PromptHidden = signal(), PromptButtonHoldBegan = signal(), PromptButtonHoldEnded = signal(), PromptTriggered = signal() }
	local w = world(DEV_GAME, player, {
		[C .. "TutorialController"] = { GetState = function() return s.tuto end, SetGuiTarget = function() end, SetGuideKey = function() end },
		[C .. "InventoryController"] = { GetState = function() return {} end, GetInventory = function() return { Items = s.items } end },
		[C .. "ChaseController"] = { IsChased = function() return s.chased end },
		["shared/Net/Net"] = { Client = { Notify = signal() } },
		["shared/LoadingGate"] = { IsDone = function() return true end },
		["shared/LiveFeatures"] = { On = function() return false end, Wrap = function(t) return t end },
	}, {
		Workspace = workspaceObj,
		CollectionService = { GetTagged = function() return {} end },
		GuiService = { ReducedMotionEnabled = opts.reduced == true, GetGuiInset = function() return vec() end },
		UserInputService = { PreferredInput = Enum.PreferredInput.Touch, InputBegan = signal(), InputEnded = signal(), InputChanged = signal(), TouchTap = signal(), WindowFocusReleased = signal() },
		ProximityPromptService = prompts,
		RunService = { Heartbeat = beat, RenderStepped = beat, IsStudio = function() return false end },
		TweenService = {
			GetValue = function(_, u, style, direction) return ease(u, style, direction) end,
			Create = function(_, object, info, goals)
				local tween = { Completed = signal() }
				function tween:Play()
					local from = {}
					for k in goals do from[k] = object[k] end
					tweens[tween] = { at = clock, object = object, info = info, goals = goals, from = from }
				end
				function tween:Cancel()
					if tweens[tween] then tweens[tween] = nil tween.Completed:Fire(Enum.PlaybackState.Cancelled) end
				end
				return tween
			end,
		},
	})
	local hudMask = w.req(C .. "UI/HudMask")
	local motion = w.req(C .. "UI/Motion")
	motion.SetSoundPlayer(function(name) table.insert(s.sounds, name) return true end)
	local notify = w.req(C .. "NotifyController")
	local module = w.req(C .. "UI/TutoReward")
	local controller = w.req(C .. "TutorialV4Controller")
	controller.Start()
	notify.Start()
	local stage = if reward then reward:FindFirstChild("Stage") else nil
	local t = { w = w, s = s, gui = gui, player = player, humanoid = humanoid, reward = reward, stage = stage, module = module, hudMask = hudMask, motion = motion, notify = notify, screen = screen, label = label, hud = hud, hotbar = hotbar, other = other, menu = rewards, escape = escape, banner = banner, toast = toast, texts = {}, both = false, opens = 0 }
	local lastText, wasOpen = "", false
	function t.play(seconds)
		for _ = 1, math.floor(seconds / 0.05 + 0.5) do
			clock += 0.05
			for tween, run in table.clone(tweens) do
				if tweens[tween] ~= run then continue end
				local u = math.min((clock - run.at) / run.info.Time, 1)
				for k, goal in run.goals do
					if type(goal) == "number" and type(run.from[k]) == "number" then
						run.object[k] = run.from[k] + (goal - run.from[k]) * u
					elseif u >= 1 then
						run.object[k] = goal
					end
				end
				if u >= 1 then
					tweens[tween] = nil
					tween.Completed:Fire(Enum.PlaybackState.Completed)
				end
			end
			for i = #w.delayed, 1, -1 do
				local d = w.delayed[i]
				if clock >= d.at then
					table.remove(w.delayed, i)
					d.fn(table.unpack(d.args))
				end
			end
			beat:Fire(0.05)
			local text = if screen.Enabled and label.Visible then label.Text else ""
			if text ~= lastText then
				lastText = text
				table.insert(t.texts, text)
			end
			local open = t.shown()
			if open and not wasOpen then t.opens += 1 end
			wasOpen = open
			if open and (text ~= "" or (escape.Enabled and banner.Visible) or rewards.Enabled or #notify.GetShown() > 0) then
				t.both = true
			end
		end
		return t
	end
	function t.shown() return reward ~= nil and reward.Parent ~= nil and reward.Enabled end
	function t.text() return lastText end
	function t.find(name) return stage:FindFirstChild(name, true) end
	function t.go(step, hint, target, have, need) player.Attributes.TutorialStep = step s.tuto = { Step = step, Hint = hint, Target = target, Have = have, Need = need } end
	function t.give() table.insert(s.items, { Uid = "u", ItemId = GIFT, AntiTheft = true }) end
	-- L'indice du serveur qui montre l'écran : premier encaissement (étape 6), ou fin du tuto (étape 10).
	function t.gift()
		t.give()
		if EARLY then t.go(6, "TutorialGift") else t.go(10, "TutorialComplete") end
		return t
	end
	-- La suite du serveur : 4 s après, l'étape 6 continue, ou TutorialGift 4 s puis la fin.
	function t.after(seconds)
		if EARLY then
			t.go(6, nil, vec(50, 0, 0), 0, 5)
		else
			t.go(10, "TutorialGift")
		end
		return t.play(seconds)
	end
	function t.ok()
		local button = t.find(if opts.otherNames then "Fermer" else "OkButton")
		button.Activated:Fire({}, 1)
	end
	function t.free(what)
		check(not t.shown(), `{what} : écran fermé`)
		check(not hudMask.IsActive("TutoReward"), `{what} : masque du HUD retiré`)
		check(other.Enabled, `{what} : le reste de l'écran est revenu`)
		check(#w.warns == 0, `{what} : aucune erreur ({w.warns[1] or ""})`)
	end
	return t
end

local MESSAGE = if HOVERB then "YOU GOT A HOVERBOARD!\n<font color=\"#8DFF2A\">+$6,250/s</font>" else "YOU GOT A GALAXY PROJECTOR!\n<font color=\"#8DFF2A\">+$91,506/s</font>"
local NEXT = "RUN ON THE TREADMILL"

-- Le message d'aujourd'hui, en entier : cadeau tôt : 4 s puis le tapis ; cadeau de la fin : TUTORIAL COMPLETE! 4 s, puis lui.
local function asBefore(t, what)
	t.gift().play(4)
	if not EARLY then t.after(4) end
	local want = if EARLY then MESSAGE else "TUTORIAL COMPLETE! | " .. MESSAGE
	eq(table.concat(t.texts, " | "), want, `{what} : message d'aujourd'hui`)
	eq(t.opens, 0, `{what} : écran jamais allumé`)
	eq(t.module.GetState(), "Idle", `{what} : module au repos`)
	check(not t.hudMask.IsActive("TutoReward"), `{what} : pas de masque`)
	check(#t.w.warns == 0, `{what} : aucune erreur ({t.w.warns[1] or ""})`)
end

------------------------------------------------------------------------------ interrupteur coupé
if OFF then
	local t = game1()
	asBefore(t, "coupé")
	t.after(1)
	eq(t.text(), NEXT, "coupé : la suite du tuto")
	eq(t.find("Title").Text, "studio Title", "coupé : écran jamais touché")
	t.notify.Show("hello", "Info")
	t.play(0.2)
	eq(#t.notify.GetShown(), 1, "coupé : les messages du bas s'affichent")
	print(`{checks} vérification(s), {fails} échec(s)`)
	return
end

------------------------------------------------------------------------------ 1. contenu, d'après la note
do
	local t = game1().gift()
	t.play(1.5)
	check(t.shown(), "écran allumé")
	eq(t.find("Title").Text, if EARLY then "YOUR FIRST HEIST!" else "TUTORIAL COMPLETE!", "titre")
	eq(t.find("ItemName").Text, if HOVERB then "HOVERBOARD" else "GALAXY PROJECTOR", "nom")
	eq(t.find("Gain").Text, if HOVERB then "+$6.2K/s" else "+$91.5K/s", "gain")
	eq(t.find("Time").Text, if HOVERB then "3:00" else "15:00", "verrou")
	eq(t.find("LockTag").Visible, true, "cadenas montré")
	eq(t.find("Item").Image, if HOVERB then "img-Item-hover" else "img-Item-galaxy", "image de l'objet")
	eq(t.find("ItemShadow").Image, if HOVERB then "img-ItemShadow-hover" else "img-ItemShadow-galaxy", "image de l'ombre")
	near(t.find("Item"):FindFirstChildOfClass("UIScale").Scale, if HOVERB then 1.2 else 0.8, 1e-6, "échelle de l'objet")
	near(t.find("ItemShadow"):FindFirstChildOfClass("UIScale").Scale, if HOVERB then 1.2 else 0.8, 1e-6, "échelle de l'ombre")
	for _, name in { "Separator", "BonusLabel", "CashPill", "SpeedPill" } do eq(t.find(name).Visible, false, `{name} caché`) end
	check(not t.hud.Enabled and not t.other.Enabled and not t.hotbar.Enabled, "HUD caché tant que l'écran est ouvert")
	eq(t.text(), "", "la consigne en ligne se tait")
	eq(table.concat(t.texts, "|"), "", "jamais le message en ligne")
end

------------------------------------------------------------------------------ 2. mouvements (repère 844 × 390, écran ici deux fois plus grand)
do
	local t = game1().gift()
	repeat t.play(0.05) until t.shown()
	local band, item, ok, gain = t.find("Band"), t.find("Item"), t.find("OkButton"), t.find("Gain")
	check(band.Size.Y.Scale < 0.2, "la bande part de son milieu")
	near(band.Position.Y.Scale, 0.4, 1e-6, "la bande garde son milieu")
	check(not gain.Visible and not ok.Visible, "gain et OK pas encore là")
	t.play(0.25)
	near(band.Size.Y.Scale, 0.5, 1e-6, "bande ouverte à 0,24 s")
	t.play(0.25)
	local biggest = 0
	for _ = 1, 4 do biggest = math.max(biggest, item:FindFirstChildOfClass("UIScale").Scale) t.play(0.05) end
	check(biggest > if HOVERB then 1.2 else 0.8, "l'objet rebondit")
	check(gain.Visible and gain.Text ~= (if HOVERB then "+$6.2K/s" else "+$91.5K/s"), "le gain compte")
	t.play(0.6)
	eq(gain.Text, if HOVERB then "+$6.2K/s" else "+$91.5K/s", "gain compté en 0,55 s")
	t.play(0.55)
	check(not ok.Visible, "OK pas encore à 1,8 s")
	t.play(0.4)
	check(ok.Visible, "OK à 2 s")
	local low, high, left, right, shadow, reset = 0, 0, 0, 0, 0, false
	local film, bottom = t.find("FilmTop"):FindFirstChild("Tiles"), t.find("FilmBottom"):FindFirstChild("Tiles")
	local x0, b0 = film.Position.X.Scale, bottom.Position.X.Scale
	t.play(0.1)
	local moved, movedB = film.Position.X.Scale - x0, bottom.Position.X.Scale - b0
	if moved > 0 then moved -= 0.05 end
	if movedB < 0 then movedB += 0.05 end
	near(moved, -0.1 * 22 / 844, 1e-6, "film du haut vers la gauche, 22 px/s")
	near(movedB, 0.1 * 22 / 844, 1e-6, "film du bas vers la droite, 22 px/s")
	for _ = 1, 54 do
		t.play(0.05)
		low, high = math.min(low, item.Position.Y.Offset - 4), math.max(high, item.Position.Y.Offset - 4)
		left, right = math.min(left, item.Rotation), math.max(right, item.Rotation + 20)
		check(math.abs(film.Position.X.Scale - 0.2) <= 0.05 + 1e-9, "le film reste dans un pas")
		if math.abs(t.find("ItemShadow").Position.Y.Offset - item.Position.Y.Offset) > 1e-6 then shadow += 1 end
	end
	near(high, 14, 0.2, "flotte de 7 px au repère (14 ici) vers le bas")
	near(low, -14, 0.2, "et vers le haut, en 2,6 s")
	near(left, -12.5, 0.1, "rotation la plus basse")
	near(right, 14.5, 0.1, "rotation la plus haute (-5,5)")
	eq(shadow, 0, "l'ombre suit l'objet")
	check(t.find("BandRays").Rotation ~= 5 and t.find("ObjectRays").Rotation ~= 0, "les rayons tournent")
	t.play(8)
	t.free("mouvements finis")
	-- Tout ce que l'écran avait dans Studio est remis.
	eq(t.find("Title").Text, "studio Title", "remis : titre")
	eq(gain.Text, "studio Gain", "remis : gain")
	eq(item.Image, "studio", "remis : image")
	near(item:FindFirstChildOfClass("UIScale").Scale, 1.1, 1e-9, "remis : échelle")
	eq(item.Rotation, -9, "remis : rotation")
	eq(item.Position.Y.Offset, 4, "remis : position")
	eq(film.Position.X.Scale, 0.2, "remis : film")
	eq(band.Size.Y.Scale, 0.5, "remis : bande")
	eq(t.find("CashPill").Visible, true, "remis : pastille")
end

------------------------------------------------------------------------------ 3. fermeture par OK, puis au bout de 8 s ; suite du tuto
do
	local t = game1().gift()
	t.play(3)
	check(t.shown(), "ouvert avant OK")
	t.ok()
	t.play(0.05)
	check(not t.shown() and not t.hudMask.IsActive("TutoReward"), "OK ferme et rend le HUD")
	if not EARLY then
		t.play(0.2)
		check(t.hud.Enabled, "cadeau de la fin : le HUD revient sans attendre la fin du tuto")
	else
		t.play(0.2)
		check(not t.hud.Enabled, "cadeau tôt : le masque du tuto reste")
	end
	t.play(0.5)
	eq(table.concat(t.texts, "|"), "", "après OK, pas de message en double")
	t.after(1)
	if EARLY then eq(t.text(), NEXT, "la suite du tuto s'affiche") else eq(table.concat(t.texts, "|"), "", "pas de second message au TutorialGift") end
	eq(t.opens, 1, "une seule ouverture")
	t.free("OK")
end
do
	local t = game1().gift()
	repeat t.play(0.05) until t.shown()
	t.play(3.5).after(4.3)
	check(t.shown(), "encore là à 7,8 s")
	eq(t.text(), "", "la consigne suivante attend derrière")
	eq(t.hudMask.IsShown(t.screen), false, "la consigne, ses gestes et ses flèches sont coupés, pas seulement cachés")
	t.play(0.4)
	t.free("8 s")
	t.play(0.4)
	if EARLY then eq(t.text(), NEXT, "la consigne suivante apparaît") end
	eq(t.opens, 1, "une seule ouverture en 8 s")
	t.go(0)
	t.play(0.5)
	check(t.hud.Enabled and t.hotbar.Enabled, "fin du tuto : HUD rendu")
end

------------------------------------------------------------------------------ 4. replis : le message d'aujourd'hui
local function attribute(name, on)
	return function(gui) gui:FindFirstChild(on or "Item", true).Attributes[name] = nil end
end
asBefore(game1({ noScreen = true }), "écran absent")
asBefore(game1({ tweak = attribute(GIFT) }), "attribut de l'image absent")
asBefore(game1({ tweak = attribute(GIFT, "ItemShadow") }), "attribut de l'ombre absent")
asBefore(game1({ tweak = attribute("Scale_" .. GIFT) }), "attribut de l'échelle absent")
asBefore(game1({ tweak = function(gui) gui:FindFirstChild("Gain", true):Destroy() end }), "élément absent")
if not EARLY then
	local t = game1()
	t.go(10, "TutorialComplete")
	t.play(4)
	eq(table.concat(t.texts, "|"), "TUTORIAL COMPLETE!", "aucun objet donné : TUTORIAL COMPLETE! seul")
	eq(t.opens, 0, "aucun objet donné : pas d'écran")
end
do
	local t = game1({ otherNames = true }).gift()
	t.play(3)
	local band = t.find("Ruban")
	check(t.shown() and band.Size.Y.Scale == 0.5, "autres noms : ouvert")
	t.ok()
	t.play(0.05)
	t.free("autres noms : le seul bouton ferme")
end
do
	local t = game1({ reduced = true }).gift()
	t.play(0.5)
	check(t.shown() and t.find("OkButton").Visible and t.find("Gain").Visible, "animations réduites : tout est là d'un coup")
	eq(t.find("Item").Rotation, -9, "animations réduites : rien ne bouge")
	t.play(8.2)
	t.free("animations réduites")
end

------------------------------------------------------------------------------ 5. interruptions : HUD et contrôles toujours rendus
local cuts = {
	mort = function(t) t.humanoid.Health = 0 end,
	["réapparition"] = function(t)
		t.reward:Destroy()
		t.player.Character = nil
	end,
	["départ en braquage"] = function(t) t.player.Attributes.StealthStore = "STORE" end,
	["objet porté"] = function(t) t.player.Attributes.Carrying = "Rare" end,
	poursuite = function(t) t.s.chased = true end,
	nuit = function(t) t.go(6, "Night") end,
	["fenêtre ouverte par le joueur"] = function(t) t.menu.Enabled = true end,
	["manette, bouton B"] = function(t) t.motion.Dismiss(t.reward) end,
}
for name, cut in cuts do
	local t = game1().gift()
	t.play(1)
	check(t.shown(), `{name} : ouvert avant`)
	cut(t)
	t.play(0.2)
	t.free(name)
	eq(t.motion.HasCloser(t.reward), false, `{name} : plus un menu pour la manette`)
	if name == "fenêtre ouverte par le joueur" then check(t.menu.Enabled, "sa fenêtre se voit") end
	if name == "nuit" then t.play(0.3) eq(t.text(), "RUN TO YOUR SHOP!", "nuit : la consigne de sécurité s'affiche") end
end
do -- poursuite : l'écran caché par le masque de la poursuite ne se rallume pas à sa fin
	local t = game1().gift()
	t.play(1)
	t.hudMask.Push("Chase", { KeepScreens = {} })
	t.play(0.2)
	t.hudMask.Pop("Chase")
	t.play(0.2)
	t.free("fin de la poursuite")
end
do -- fin du tuto pendant l'affichage
	local t = game1().gift()
	t.play(1)
	t.go(0)
	t.play(1)
	check(t.shown(), "tuto fini : l'écran reste jusqu'à OK")
	t.ok()
	t.play(0.2)
	t.free("tuto fini")
	check(t.hud.Enabled and t.hotbar.Enabled, "tuto fini : HUD rendu")
end
do -- erreur en route (élément retiré) : tout est rendu
	local t = game1().gift()
	t.play(1)
	t.find("Item"):FindFirstChildOfClass("UIScale")
	t.w.req("client/Controllers/UI/Motion").IsReduced = nil
	t.find("Tiles").Parent = nil
	t.play(0.2)
	check(not t.shown() and not t.hudMask.IsActive("TutoReward") and t.other.Enabled, "erreur : écran fermé, HUD rendu")
end

------------------------------------------------------------------------------ 6. jamais deux fenêtres
do -- « NEW RARITY! » à l'écran au moment du cadeau, « Tomorrow » pendant : les deux reviennent après
	local t = game1()
	t.go(6, nil, vec(50, 0, 0), 0, 5)
	t.play(0.5)
	t.notify.Show("NEW RARITY! +4 Speed", "Success")
	t.play(0.1)
	eq(#t.notify.GetShown(), 1, "message montré avant l'écran")
	t.gift().play(1)
	check(t.shown(), "messages : écran ouvert")
	eq(#t.notify.GetShown(), 0, "messages : aucun pendant l'écran")
	t.notify.Show("Tomorrow: Zone 3 item!", "Success")
	t.play(2)
	eq(#t.notify.GetShown(), 0, "messages : le nouveau attend")
	check(not t.both, "messages : jamais ensemble")
	t.ok()
	t.play(0.2)
	eq((t.notify.GetShown()[1] or {}).Message, "NEW RARITY! +4 Speed", "messages : le premier revient")
	t.play(3.5)
	eq((t.notify.GetShown()[1] or {}).Message, "Tomorrow: Zone 3 item!", "messages : puis le second")
end
do -- bandeau de l'objet ramené (L-999), arrivé au même moment
	local t = game1().gift()
	t.play(0.2)
	t.escape.Enabled = true
	t.play(2)
	check(not t.shown() and t.escape.Enabled, "bandeau : il passe d'abord")
	eq(table.concat(t.texts, "|"), "", "bandeau : pas de message en ligne en attendant")
	t.escape.Enabled = false
	t.play(0.3)
	check(t.shown(), "bandeau fini : l'écran s'ouvre")
	check(not t.both, "bandeau : jamais ensemble")
end
do -- fenêtre du joueur ouverte, poursuite, ouverture d'un colis : il attend ; le tuto continue
	local t = game1()
	t.menu.Enabled = true
	t.gift().play(4).after(1)
	check(not t.shown() and t.menu.Enabled, "fenêtre : l'écran attend")
	if EARLY then eq(t.text(), NEXT, "fenêtre : le tuto continue") end
	t.menu.Enabled = false
	t.play(0.3)
	check(t.shown(), "fenêtre fermée : l'écran s'ouvre")
	check(not t.both, "fenêtre : jamais ensemble")
	local u = game1()
	u.hudMask.Push("Reveal", { KeepScreens = { "UI_Escape" } })
	u.gift().play(2)
	check(not u.shown(), "ouverture d'un colis : l'écran attend")
	u.hudMask.Pop("Reveal")
	u.play(0.3)
	check(u.shown(), "ouverture finie : l'écran s'ouvre")
	local v = game1()
	v.s.chased = true
	v.gift().play(61)
	v.s.chased = false
	v.play(1)
	check(not v.shown(), "place jamais libre en 60 s : abandonné")
	v.free("abandon")
end
do -- les offres du jeu voient un masque (OfferGate.Busy) et attendent
	local t = game1().gift()
	t.play(1)
	eq(t.hudMask.IsActive(), true, "offres : un masque est posé")
	eq(t.motion.HasCloser(t.reward), true, "manette : l'écran compte comme un menu, B le ferme")
end
if EARLY then -- « +$X » sur la dalle d'abord
	local t = game1()
	t.go(5, "CollectCash", vec(5, 0, 0))
	t.play(0.3)
	t.player.Attributes.TutorialCashGain = 40
	t.gift().play(0.8)
	check(not t.shown() and t.screen.Enabled, "+$X : l'écran attend sa seconde")
	t.play(0.6)
	check(t.shown(), "+$X fini : l'écran s'ouvre")
end

print(`{checks} vérification(s), {fails} échec(s)`)
