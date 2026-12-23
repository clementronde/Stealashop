-- Banc hud2212 : scénarios (voir run.sh). SOURCES et PASS sont posés par run.sh. Attendus écrits à la main.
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

-- Faux Roblox minimal.
local clock = 100
local realOs = os
os = setmetatable({ clock = function() return clock end }, { __index = realOs })
local VEC = {}
VEC.__index = function(v, k)
	if k == "Magnitude" then return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z) end
	return nil
end
VEC.__sub = function(a, b) return setmetatable({ X = a.X - b.X, Y = a.Y - b.Y, Z = a.Z - b.Z }, VEC) end
Vector3 = { new = function(x, y, z) return setmetatable({ X = x, Y = y, Z = z }, VEC) end }
Vector3.zero = Vector3.new(0, 0, 0)
Vector2 = { new = function(x, y) return { X = x, Y = y } end }
local function dim(xs, xo, ys, yo) return { X = { Scale = xs, Offset = xo }, Y = { Scale = ys, Offset = yo } } end
UDim2 = { new = dim, fromOffset = function(x, y) return dim(0, x, 0, y) end, fromScale = function(x, y) return dim(x, 0, y, 0) end }
TweenInfo = { new = function(t) return { Time = t } end }
local function anything()
	return setmetatable({}, { __index = function() return function() return {} end end })
end
Color3, UDim, ColorSequence, NumberRange, NumberSequence, BrickColor = anything(), anything(), anything(), anything(), anything(), anything()
Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end })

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
Instance = { new = function(class) return new(class, nil, if class == "UIScale" then { Scale = 1 } else nil) end }
local IS = {
	GuiObject = { Frame = true, TextLabel = true, ImageLabel = true, TextButton = true },
	BasePart = { Part = true, MeshPart = true },
	LuaSourceContainer = { Script = true, LocalScript = true, ModuleScript = true },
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
function Inst:Clone()
	local copy = new(self.ClassName, self.Name)
	for k, v in self do
		if k ~= "Children" and k ~= "_parent" and k ~= "Attributes" then rawset(copy, k, v) end
	end
	for _, c in self.Children do copy:Add(c:Clone()) end
	return copy
end
function Inst:Destroy() self.Parent = nil end
function Inst:GetAttribute(n) return self.Attributes[n] end
function Inst:SetAttribute(n, v) self.Attributes[n] = v end
typeof = function(v) return if getmetatable(v) == Inst then "Instance" else type(v) end

-- Arbre script / require sur SOURCES ; `stubs` remplace des modules (contrôleurs voisins, UI).
local DEV_GAME = nil
local function world(gameId, player, stubs)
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
	local assetsUI = new("Folder", "UI")
	local assets = new("Folder", "Assets")
	assets:Add(assetsUI)
	local workspaceObj = new("Workspace", "Workspace")
	workspaceObj.GetServerTimeNow = function() return clock end
	local shared = node("shared")
	local tweens = {}
	local services = {
		ReplicatedStorage = {
			Shared = shared,
			WaitForChild = function(_, name) assert(name == "Shared", name) return shared end,
			FindFirstChild = function(_, name) return if name == "Assets" then assets elseif name == "Shared" then shared else nil end,
		},
		Players = { LocalPlayer = player },
		Workspace = workspaceObj,
		-- Tween joué d'un coup : la valeur d'arrivée tout de suite, Completed appelé.
		TweenService = {
			Create = function(_, object, info, goal)
				table.insert(tweens, { object = object, goal = goal, time = info.Time })
				local after = {}
				return {
					Completed = { Connect = function(_, fn) table.insert(after, fn) end },
					Cancel = function() end,
					Play = function()
						for k, v in goal do object[k] = v end
						for _, fn in after do fn("PlaybackState.Completed") end
					end,
				}
			end,
		},
	}
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0 }
	function fakeGame:GetService(name)
		return services[name] or setmetatable({}, { __index = function() return function() return false end end })
	end
	local cache = {}
	local function req(n)
		local path = n.__path
		if stubs[path] ~= nil then return stubs[path] end
		if cache[path] ~= nil then return cache[path] end
		local fn = assert(loadstring(assert(SOURCES[path .. ".luau"], "source absente : " .. path), "=" .. path))
		local env = setmetatable({ script = n, game = fakeGame, warn = function(m) print("warn " .. tostring(m)) end, task = { spawn = TASK_SPAWN or function() end, wait = function() end } }, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	return { req = function(path) return req(node(path)) end, assetsUI = assetsUI, workspace = workspaceObj, tweens = tweens, services = services }
end
DEV_GAME = world(0, new("Player", "P"), {}).req("shared/Config/Balance").Profiles.DevGameId

------------------------------------------------------------------------------
-- 1. Objectif du HUD. Tailles du modèle et du bandeau relevées dans la place DEV (22/12) : modèle 390 × 100 px ; bandeau
--    UI_NextPurchase large de 306 px (844 × 390), 262 px (667 × 375), 546 px (PC 1920 × 1080).
------------------------------------------------------------------------------
local function goalModel()
	local bb = new("BillboardGui", "BB_TreadmillGoal", { Enabled = false, Size = dim(0, 390, 0, 100) })
	bb:Add(new("TextLabel", "Title", { Text = "ZONE 2" }))
	bb:Add(new("Frame", "BandNext", { Visible = true }))
	bb:Add(new("Frame", "BandOpen", { Visible = false }))
	local panel = bb:Add(new("Frame", "Panel"))
	panel:Add(new("TextLabel", "Goal", { Text = "3K SPEED", Visible = false }))
	panel:Add(new("TextLabel", "Hint", { Text = "SPEED REQUIRED", Visible = true }))
	local progress = panel:Add(new("Frame", "Progress", { Visible = true }))
	progress:Add(new("Frame", "Fill", { Size = dim(0.6, 0, 1, 0) }))
	progress:Add(new("TextLabel", "Label", { Text = "9.4K / 15K" }))
	return bb
end

local function goalWorld(bannerWidth)
	local player = new("Player", "Local", { UserId = 1 })
	local playerGui = player:Add(new("PlayerGui", "PlayerGui"))
	playerGui:Add(new("ScreenGui", "UI_HUD", { Enabled = true }))
	local np = playerGui:Add(new("ScreenGui", "UI_NextPurchase", { Enabled = true }))
	local banner = np:Add(new("Frame", "Banner", { Visible = false, AbsoluteSize = Vector2.new(bannerWidth or 306, 84) }))
	local s = { chased = false, heist = false, timer = false, theft = false, zone = false, lock = false, mask = false, top = false }
	local C = "client/Controllers/"
	local w = world(DEV_GAME, player, {
		[C .. "ChaseController"] = { IsChased = function() return s.chased end },
		[C .. "HeistController"] = { InHeist = function() return s.heist end },
		[C .. "HudController"] = { IsHeistTimerShown = function() return s.timer end },
		[C .. "TheftAlertController"] = { IsShown = function() return s.theft end },
		[C .. "ZoneBannerController"] = { GetState = function() return { Shown = s.zone } end },
		[C .. "LockpickController"] = { GetState = function() return { Open = s.lock } end },
		[C .. "UI/HudMask"] = { IsActive = function() return s.mask end },
		[C .. "UI/TopSlot"] = { Busy = function() return s.top end },
	})
	w.assetsUI:Add(goalModel())
	local controller = w.req("client/Controllers/TreadmillGoalController")
	local function pass(seconds)
		clock += seconds or 0.25
		controller.Refresh()
		return playerGui:FindFirstChild("UI_HUD"):FindFirstChild("NextZoneGoal")
	end
	return { w = w, player = player, gui = playerGui, banner = banner, s = s, pass = pass, zones = w.req("shared/Config/Zones"), format = w.req("shared/Format"), controller = controller }
end
local function seen(frame) return frame ~= nil and frame.Visible == true end
local function text(frame, name) return frame:FindFirstChild(name, true).Text end
local function vis(frame, name) return frame:FindFirstChild(name, true).Visible end

do -- Hors du tapis : montré, plus petit ; sur le tapis : la taille d'avant. Trois écrans.
	for _, case in { { "téléphone 844 × 390", 306 }, { "téléphone 667 × 375", 262 }, { "PC 1920", 546 } } do
		local g = goalWorld(case[2])
		g.player.Attributes.ShownSpeed = 0
		local f = g.pass()
		check(seen(f) == ON, `{case[1]} : hors du tapis, {if ON then "montré" else "rien, comme avant"}`)
		if ON then
			local scale = f:FindFirstChild("NextZoneScale").Scale
			check(math.abs(scale * 390 - 0.7 * case[2]) < 0.01, `{case[1]} : largeur 0,7 × le bandeau (reçu {scale * 390})`)
			check(f.Position.X.Scale == 0.5 and f.Position.Y.Offset == 4, `{case[1]} : en haut au centre`)
		end
		g.player.Attributes.TrainingMachine = "Treadmill"
		f = g.pass()
		check(seen(f), `{case[1]} : sur le tapis, montré`)
		check(math.abs(f:FindFirstChild("NextZoneScale").Scale * 390 - case[2]) < 0.01, `{case[1]} : sur le tapis, largeur du bandeau (comme avant)`)
		g.player.Attributes.TrainingMachine = nil
		f = g.pass()
		check(seen(f) == ON, `{case[1]} : descendu du tapis, {if ON then "toujours là" else "caché"}`)
	end
end

do -- Rien tant que la vitesse du serveur n'est pas là, et aucune fête au chargement du profil.
	local g = goalWorld()
	check(not seen(g.pass()), "sans ShownSpeed : rien hors du tapis")
	g.player.Attributes.ShownSpeed = g.zones[4].SpeedRequired
	local f = g.pass()
	check(seen(f) == ON, "profil chargé en zone 4 : objectif selon l'interrupteur")
	if ON then check(text(f, "Title") == "ZONE 5", `profil chargé : vise la zone 5, sans « OPEN » (reçu {text(f, "Title")})`) end
end

if ON then
	-- Caché pendant ce qui occupe le joueur ou le haut de l'écran, sur le tapis aussi ; revient après.
	local lockAttribute = goalWorld().w.req("shared/Config/LockTrap").StateAttribute
	local cases = {
		{ "tuto", function(g, on) g.player.Attributes.TutorialStep = if on then 7 else 0 end },
		{ "portage", function(g, on) g.player.Attributes.Carrying = if on then "Rare" else nil end },
		{ "film d'ouverture", function(g, on) g.player.Attributes.RevealProtected = if on then true else nil end },
		{ "mini-jeu du verrou", function(g, on) g.player.Attributes[lockAttribute] = if on then "Trapped" else nil end },
		{ "masque du HUD", function(g, on) g.s.mask = on end },
		{ "poursuite", function(g, on) g.s.chased = on end },
		{ "braquage", function(g, on) g.s.heist = on end },
		{ "chrono de braquage", function(g, on) g.s.timer = on end },
		{ "alerte de vol", function(g, on) g.s.theft = on end },
		{ "bandeau de zone", function(g, on) g.s.zone = on end },
		{ "crochetage", function(g, on) g.s.lock = on end },
		{ "annonce du haut", function(g, on) g.s.top = on end },
		{ "bandeau BUY", function(g, on) g.banner.Visible = on end },
		{ "sondage", function(g, on)
			local poll = g.gui:FindFirstChild("UI_Poll") or g.gui:Add(new("ScreenGui", "UI_Poll"))
			poll.Enabled = on
		end },
		{ "fenêtre ouverte", function(g, on)
			local menu = g.gui:FindFirstChild("UI_Settings") or g.gui:Add(new("ScreenGui", "UI_Settings"))
			menu.Attributes.ScreenGroup = "Menu"
			menu.Enabled = on
		end },
	}
	for _, machine in { "aucune", "Treadmill" } do
		for _, case in cases do
			local g = goalWorld()
			g.player.Attributes.ShownSpeed = 0
			g.player.Attributes.TrainingMachine = if machine == "Treadmill" then machine else nil
			check(seen(g.pass()), `{case[1]} ({machine}) : montré avant`)
			case[2](g, true)
			check(not seen(g.pass()), `{case[1]} ({machine}) : caché pendant`)
			case[2](g, false)
			check(seen(g.pass()), `{case[1]} ({machine}) : revient après`)
		end
	end
end

do -- Zone atteinte : « ZONE 2 OPEN » 4 s, puis la zone 3. Seuils lus dans Config/Zones, comme le jeu.
	local g = goalWorld()
	local z2, z3 = g.zones[2].SpeedRequired, g.zones[3].SpeedRequired
	g.player.Attributes.TrainingMachine = "Treadmill"
	g.player.Attributes.ShownSpeed = z2 / 2
	local f = g.pass()
	check(text(f, "Title") == "ZONE 2" and f:FindFirstChild("Fill", true).Size.X.Scale == 0.5, "à la moitié : « ZONE 2 », barre à moitié")
	check(text(f, "Label") == `{g.format.short(z2 / 2)} / {g.format.short(z2)}`, "vitesse / requise de Config/Zones")
	g.player.Attributes.ShownSpeed = z2
	f = g.pass()
	if ON then
		check(text(f, "Title") == "ZONE 2 OPEN", `zone 2 atteinte : « ZONE 2 OPEN » (reçu {text(f, "Title")})`)
		check(vis(f, "BandOpen") and not vis(f, "BandNext") and not vis(f, "Hint"), "zone ouverte : BandOpen, sans « SPEED REQUIRED »")
		check(f:FindFirstChild("Fill", true).Size.X.Scale == 1, "zone ouverte : barre pleine")
		f = g.pass(3.5)
		check(text(f, "Title") == "ZONE 2 OPEN", "3,5 s plus tard : encore là")
		f = g.pass(0.75)
	end
	check(text(f, "Title") == "ZONE 3", `puis la zone suivante (reçu {text(f, "Title")})`)
	check(vis(f, "BandNext") and not vis(f, "BandOpen") and vis(f, "Hint") and text(f, "Hint") == "SPEED REQUIRED", "zone 3 : bande et texte de Clément rendus")
	check(math.abs(f:FindFirstChild("Fill", true).Size.X.Scale - z2 / z3) < 1e-9, "zone 3 : barre à vitesse / requise")
	if ON then
		-- Vitesse redescendue (renaissance) : aucune fête, puis la zone 2 se refête quand elle est reprise.
		g.player.Attributes.ShownSpeed = 0
		check(text(g.pass(), "Title") == "ZONE 2", "vitesse retombée : « ZONE 2 », rien d'ouvert annoncé")
		g.player.Attributes.ShownSpeed = z3
		check(text(g.pass(), "Title") == "ZONE 3 OPEN", "deux zones d'un coup : la plus haute seulement")
	end
end

if ON then -- Atteinte pendant une poursuite : dite à son retour, 4 s entières.
	local g = goalWorld()
	g.player.Attributes.ShownSpeed = 0
	g.pass()
	g.s.chased = true
	g.pass()
	g.player.Attributes.ShownSpeed = g.zones[2].SpeedRequired
	check(not seen(g.pass()), "poursuite : rien, même zone atteinte")
	g.pass(10)
	g.s.chased = false
	local f = g.pass()
	check(seen(f) and text(f, "Title") == "ZONE 2 OPEN", "poursuite finie : « ZONE 2 OPEN »")
	check(text(g.pass(4.25), "Title") == "ZONE 3", "puis la zone 3")
	-- Toutes les zones ouvertes : la dernière est annoncée, puis rien hors du tapis.
	g.player.Attributes.ShownSpeed = g.zones[#g.zones].SpeedRequired
	f = g.pass()
	check(seen(f) and text(f, "Title") == `ZONE {#g.zones} OPEN`, "dernière zone : annoncée")
	check(not seen(g.pass(4.25)), "tout ouvert : caché hors du tapis")
	g.player.Attributes.TrainingMachine = "Treadmill"
	f = g.pass()
	check(seen(f) and text(f, "Title") == "ALL ZONES OPEN", "tout ouvert : comme avant sur le tapis")
end

-- Extrait le vrai texte d'une source, de la ligne `from` (comprise) à la ligne `to` (exclue).
local function slice(path, from, to)
	local src = SOURCES[path]
	local a = string.find(src, from, 1, true)
	if a == nil then return nil end
	local b = assert(string.find(src, to, a + #from, true), `{path} : « {to} » introuvable`)
	return string.sub(src, a, b - 1)
end

------------------------------------------------------------------------------
-- 2. « GET $110 » : la plaque de la parcelle, invisible aux requêtes (CanQuery = false, relevé dans la place DEV).
------------------------------------------------------------------------------
do
	local w = world(DEV_GAME, new("Player", "P"), {})
	local features = w.req("shared/Config/Features")
	local V4 = w.req("shared/TutorialV4")
	local plot = w.workspace:Add(new("Model", "Plot_1"))
	local deep = plot:Add(new("Folder", "Displays"))
	local scans = 0
	local descendants = plot.GetDescendants
	plot.GetDescendants = function(self) scans += 1 return descendants(self) end
	local function pad(name, x) return deep:Add(new("Part", name, { Position = Vector3.new(x, 0, 0), CanQuery = false })) end
	local one, two = pad("CollectPad_01", 0), pad("CollectPad_02", 10)
	pad("CollectPad_Base", 10)
	w.workspace.GetPartBoundsInRadius = function() return {} end -- CanQuery = false : le moteur ne rend aucune plaque
	local text0 = slice("client/Controllers/TutorialV4Controller.luau", "local Pad = {", "local function toolInfo(")
		or slice("client/Controllers/TutorialV4Controller.luau", "local function padReady(", "local function toolInfo(")
	local make = assert(loadstring("local Workspace, TutorialV4, Features, isDev, now, myPlot = ...\n" .. text0 .. "\nreturn padReady", "=padReady"))
	local padReady = make(w.workspace, V4, features, true, function() return clock end, function() return plot end)
	local target = Vector3.new(10, 0, 0)
	local function guideFor(ready)
		return V4.Resolve({ step = 7, hint = "CollectCash", input = "Touch", v5 = true, v7 = true, marks = false, cash = 60, toolPrice = 110, have = 60, need = 110, padReady = ready })
	end
	two.Attributes = { PadCash = 0, PadRate = 30, PadAt = clock }
	one.Attributes = { PadCash = 500, PadRate = 0, PadAt = clock }
	clock += 0.5
	local ready = padReady(target)
	check(ready == (if ON then 15 else nil), `plaque visée, 30 $/s depuis 0,5 s : {if ON then "15 $" else "inconnu, comme avant"} (reçu {tostring(ready)})`)
	local g = guideFor(ready)
	check(g.Key == (if ON then "StepOnPad" else "CollectMore"), `consigne (reçu {g.Key})`)
	check(V4.Moves(g.Key) == ON, `flèche unique vers la plaque : {tostring(ON)}`)
	check(string.find(g.Text, "110", 1, true) ~= nil, "le texte reste « GET $110 »")
	if ON then
		for _ = 1, 20 do clock += 0.1 padReady(target) end
		check(scans == 1, `plaque gardée : un seul parcours de la parcelle (reçu {scans})`)
		check(padReady(Vector3.new(0, 0, 0)) == 500, "la cible change : l'autre plaque")
		two.Attributes = {}
		clock += 1
		check(padReady(target) == nil, "plaque sans PadCash : inconnu, sans erreur")
		scans = 0
		for _ = 1, 20 do clock += 0.1 padReady(Vector3.new(99, 0, 0)) end
		check(scans >= 3 and scans <= 5, `cible sans plaque : 2 parcours par seconde au plus (reçu {scans} en 2 s)`)
	end
	check(padReady(nil) == nil, "sans cible : rien")
end

------------------------------------------------------------------------------
-- 3. Serveur : le joueur resté debout sur sa plaque.
------------------------------------------------------------------------------
local function shop(step)
	local D = "server/Services/DisplayService.luau"
	local w = world(DEV_GAME, new("Player", "P"), {})
	local parts = {
		slice(D, "local function accrue(", "-- Argent de toutes les plaques"),
		slice(D, "local function cashOut(", "-- Appelle fn(...) sans laisser"),
		slice(D, "local function collectPad(", "-- Installe la boutique sauvegardée"),
		slice(D, "local function checkPads(", "local function refreshAll("),
	}
	local player = new("Player", "Owner", { UserId = 1 })
	player.Attributes.TutorialStep = step
	local plot = new("Model", "Plot_1")
	plot.Attributes.PlotIndex = 1
	local part = plot:Add(new("Part", "CollectPad_01", { on = true }))
	local character = new("Model", "Char")
	player.Character = character
	local root = character:Add(new("Part", "HumanoidRootPart", { Position = "dehors" }))
	local account = { plot = plot, income = 30, multiplier = 1, pending = {}, lastAccrue = clock, collected = 0, padSeenAt = 0, padCollectedAt = {}, padWaiting = false }
	local paid = {}
	local view = { owner = player, visuals = {} }
	local env = {
		views = { [plot] = view },
		padsOf = { [plot] = { bySlot = { [1] = { part = part } } } },
		accounts = { [player] = account },
		padSlotFor = function(_, slot) return slot end,
		pay = function(_, _, amount) table.insert(paid, { at = clock, amount = amount }) return true end,
		publish = function() end,
		Net = { Server = { CashCollect = { FireAll = function() end } } },
		reportOnce = function(_, m) error(m) end,
		rootOf = function() return root end,
		isOnPad = function(p) return p == "dessus" end,
		isNearPad = function(p) return p == "dessus" end,
		padAt = function(_, p) return if p == "dessus" then 1 else nil end,
		Features = w.req("shared/Config/Features"),
		ProductIds = w.req("shared/Config/ProductIds"),
		PLOT_INDEX_ATTRIBUTE = "PlotIndex",
		PAD_COOLDOWN = 1,
		PAD_EXIT_DELAY = 0.3,
	}
	local fn = assert(loadstring("local onPadTouched\n" .. table.concat(parts, "\n") .. "\nreturn checkPads, function(...) onPadTouched(...) end", "=dalle"))
	setfenv(fn, setmetatable(env, { __index = getfenv(0) }))
	local checkPads, touched = fn()
	local s = { paid = paid, root = root, player = player, view = view }
	function s.run(seconds)
		for _ = 1, math.round(seconds * 10) do clock += 0.1 checkPads() end
	end
	function s.total() local n = 0 for _, p in paid do n += p.amount end return n end
	function s.touch() touched(plot, 1, part, root) end
	return s
end

for _, arrival in { "sonde", "Touched" } do -- Arrivé sur la plaque vide, l'objet est posé 2 s après (30 $/s).
	local s = shop(7)
	s.root.Position = "dessus"
	if arrival == "Touched" then s.touch() end
	s.run(2)
	check(#s.paid == 0, `{arrival} : plaque vide, rien`)
	s.view.visuals[1] = { income = 30 }
	s.run(0.8)
	check(#s.paid == 0, `{arrival} : allumée depuis moins de 1 s, rien encore`)
	s.run(4.2)
	if ON then
		check(#s.paid >= 3 and #s.paid <= 5, `{arrival} : payé sur place, environ une fois par seconde (reçu {#s.paid})`)
		check(s.total() >= 110 and s.total() <= 150, `{arrival} : les 110 $ en 5 s sans bouger (reçu {s.total()})`)
		local gap = math.huge
		for i = 2, #s.paid do gap = math.min(gap, s.paid[i].at - s.paid[i - 1].at) end
		check(gap >= 1 - 1e-6, `{arrival} : au moins 1 s entre deux paiements (reçu {gap})`)
	else
		check(#s.paid == 0, `{arrival} : coupé, rien sans sortir (la cause du blocage)`)
		s.root.Position = "dehors"
		s.run(0.5)
		s.root.Position = "dessus"
		s.run(0.1)
		check(#s.paid == 1, `{arrival} : coupé, payé en revenant (reçu {#s.paid})`)
	end
end

do -- Hors du tuto : un seul ramassage par arrivée (Cantin 11/11), interrupteur allumé ou non.
	for _, step in { 0, false } do
		local s = shop(if step == false then nil else step)
		s.view.visuals[1] = { income = 30 }
		s.run(2)
		s.root.Position = "dessus"
		s.run(10)
		check(#s.paid == 1 and s.paid[1].amount >= 60 and s.paid[1].amount <= 63, `hors du tuto ({tostring(step)}) : un seul ramassage, à l'arrivée (reçu {#s.paid})`)
		s.root.Position = "dehors"
		s.run(0.5)
		s.root.Position = "dessus"
		s.run(2)
		check(#s.paid == 2, `hors du tuto ({tostring(step)}) : ramassé de nouveau en revenant (reçu {#s.paid})`)
	end
end

do -- Rien créé ni perdu : payé + reste sur la plaque = débit × temps.
	local s = shop(7)
	s.view.visuals[1] = { income = 30 }
	s.root.Position = "dessus"
	s.run(20)
	check(s.total() <= 600 and (not ON or s.total() >= 600 - 35), `20 s à 30 $/s : jamais plus de 600 $ (reçu {s.total()})`)
	if ON then
		s.player.Attributes.TutorialStep = 0
		local n = #s.paid
		s.run(5)
		check(#s.paid == n, "tuto fini : plus de paiement sur place")
	end
end

print(`banc hud2212 [{PASS}] : {checks} vérification(s), {fails} échec(s)`)
