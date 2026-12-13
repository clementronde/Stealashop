-- Banc l851 (13/12, L-851 ; UI-016 v4) : ruban de 10 s puis pastille (icône, ×N, bulle) pour chaque boost ; interrupteur
-- Features.EventPillsV4 / EventPillsV4Dev. SOURCES et VERBOSE posés par run.sh. Attentes écrites en dur.
local checks, fails = 0, 0
local function check(label, cond, detail)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label .. (if detail ~= nil then " (" .. tostring(detail) .. ")" else ""))
	end
end

---------------------------------------------------------------- faux Roblox
local CLOCK = { t = 1000000 }
local queue = {} -- { at, fn }
local function schedule(delay, fn)
	table.insert(queue, { at = CLOCK.t + delay, fn = fn })
end
local function resume(co, ...)
	local ok, err = coroutine.resume(co, ...)
	if not ok then
		error(err, 0)
	end
end
local task = {
	spawn = function(fn, ...)
		local co = coroutine.create(fn)
		resume(co, ...)
		return co
	end,
	delay = function(delay, fn)
		schedule(delay, function()
			resume(coroutine.create(fn))
		end)
	end,
	wait = function(delay)
		local co = coroutine.running()
		schedule(delay or 0, function()
			resume(co)
		end)
		coroutine.yield()
		return delay
	end,
}
-- Fait avancer l'horloge de `seconds`, par pas de 0,1 s, en lançant ce qui est dû.
local function advance(seconds)
	local target = CLOCK.t + seconds
	while CLOCK.t < target - 1e-9 do
		CLOCK.t += 0.1
		local due = {}
		local rest = {}
		for _, item in queue do
			table.insert(if item.at <= CLOCK.t + 1e-9 then due else rest, item)
		end
		queue = rest
		for _, item in due do
			item.fn()
		end
	end
end

local function signal()
	local s = { handlers = {} }
	function s:Connect(fn)
		table.insert(self.handlers, fn)
		return { Disconnect = function() end }
	end
	function s:Fire(...)
		for _, fn in table.clone(self.handlers) do
			fn(...)
		end
	end
	return s
end

local GUI_CLASSES = { ScreenGui = true, Frame = true, TextLabel = true, TextButton = true, ImageLabel = true }
local Node = {}
Node.__index = Node
local function newNode(class)
	local n = { ClassName = class, Name = class, kids = {}, attrs = {}, signals = {}, attrSignals = {}, AttributeChanged = signal(), ChildAdded = signal() }
	n.MouseEnter, n.MouseLeave, n.Activated = signal(), signal(), signal()
	return setmetatable(n, Node)
end
local function attach(child, parent)
	if child.parentRaw then
		local list = child.parentRaw.kids
		table.remove(list, table.find(list, child))
	end
	rawset(child, "parentRaw", parent)
	if parent then
		table.insert(parent.kids, child)
		parent.ChildAdded:Fire(child)
	end
end
Node.__newindex = function(t, k, v)
	if k == "Parent" then
		attach(t, v)
	else
		rawset(t, k, v)
	end
end
local baseIndex = Node.__index
Node.__index = function(t, k)
	if k == "Parent" then
		return rawget(t, "parentRaw")
	end
	local method = Node[k]
	if method ~= nil then
		return method
	end
	for _, c in rawget(t, "kids") do
		if c.Name == k then
			return c
		end
	end
	return nil
end
function Node:IsA(class)
	return self.ClassName == class or (class == "GuiObject" and GUI_CLASSES[self.ClassName] == true and self.ClassName ~= "ScreenGui")
end
function Node:FindFirstChild(name, recursive)
	for _, c in self.kids do
		if c.Name == name then
			return c
		end
	end
	if recursive then
		for _, c in self.kids do
			local found = c:FindFirstChild(name, true)
			if found then
				return found
			end
		end
	end
	return nil
end
Node.WaitForChild = function(self, name)
	return assert(self:FindFirstChild(name), "WaitForChild " .. name)
end
function Node:FindFirstChildOfClass(class)
	for _, c in self.kids do
		if c.ClassName == class then
			return c
		end
	end
	return nil
end
function Node:GetChildren()
	return table.clone(self.kids)
end
function Node:GetDescendants()
	local list = {}
	for _, c in self.kids do
		table.insert(list, c)
		for _, d in c:GetDescendants() do
			table.insert(list, d)
		end
	end
	return list
end
function Node:IsDescendantOf(other)
	local p = self.Parent
	while p do
		if p == other then
			return true
		end
		p = p.Parent
	end
	return false
end
function Node:Destroy()
	for _, c in table.clone(self.kids) do
		c:Destroy()
	end
	attach(self, nil)
	rawset(self, "destroyed", true)
end
function Node:GetAttribute(a)
	return self.attrs[a]
end
function Node:SetAttribute(a, v)
	if self.attrs[a] == v then
		return
	end
	self.attrs[a] = v
	if self.attrSignals[a] then
		self.attrSignals[a]:Fire()
	end
	self.AttributeChanged:Fire(a)
end
function Node:GetAttributeChangedSignal(a)
	self.attrSignals[a] = self.attrSignals[a] or signal()
	return self.attrSignals[a]
end
function Node:GetPropertyChangedSignal(p)
	self.signals[p] = self.signals[p] or signal()
	return self.signals[p]
end

local function enumProxy()
	return setmetatable({}, {
		__index = function(_, group)
			return setmetatable({}, {
				__index = function(_, item)
					return "Enum." .. group .. "." .. item
				end,
			})
		end,
	})
end

local function color3(hex)
	return { hex = hex }
end

-- Un monde = un faux jeu avec ses modules chargés, son Workspace, son PlayerGui. opts : v4, v4dev, isDev, touch.
local PATHS = {
	AdminAbuse = "src/shared/Config/AdminAbuse.luau",
	LiveEvents = "src/shared/Config/LiveEvents.luau",
	DeepFreeze = "src/shared/Config/DeepFreeze.luau",
	Find = "src/shared/Contract/Find.luau",
	EventPillsController = "src/client/Controllers/EventPillsController.luau",
	EventBannerController = "src/client/Controllers/EventBannerController.luau",
}
local function newWorld(opts)
	queue = {}
	local ws = newNode("Workspace")
	ws.Name = "Workspace"
	function ws:GetServerTimeNow()
		return CLOCK.t
	end
	local players = newNode("Players")
	local me = newNode("Player")
	me.Parent = players
	me.attrs.PaidRandomItems = "allowed"
	players.LocalPlayer = me
	local playerGui = newNode("PlayerGui")
	playerGui.Name = "PlayerGui"
	playerGui.Parent = me
	local rs = newNode("Folder")
	local shared = newNode("Folder")
	shared.Name = "Shared"
	shared.Parent = rs
	local config = newNode("Folder")
	config.Name = "Config"
	config.Parent = shared
	local contract = newNode("Folder")
	contract.Name = "Contract"
	contract.Parent = shared
	for _, n in { "AdminAbuse", "LiveEvents", "DeepFreeze", "Monetization", "Features", "ProductIds", "ArmoredVan" } do
		local m = newNode("ModuleScript")
		m.Name = n
		m.Parent = config
	end
	local find = newNode("ModuleScript")
	find.Name = "Find"
	find.Parent = contract
	local input = { PreferredInput = if opts.touch then "Enum.PreferredInput.Touch" else "Enum.PreferredInput.KeyboardAndMouse" }
	local services = { Players = players, ReplicatedStorage = rs, Workspace = ws, UserInputService = input }
	local game = {}
	function game:GetService(n)
		return assert(services[n], "service inconnu " .. n)
	end
	local fakes = {
		Monetization = { ServerLuck = { Enabled = true, Attribute = "ServerLuck", EndsAtAttribute = "ServerLuckEndsAt", Banner = { Title = "SERVER LUCK %s", Effect = "Rarer boxes for everyone" } } },
		Features = { EventPillsV4 = opts.v4 == true, EventPillsV4Dev = opts.v4dev == true, ArmoredVanBanner = true },
		ProductIds = { IsDev = opts.isDev == true },
		ArmoredVan = { StateAttribute = "VanState", EndsAtAttribute = "VanEndsAt", Banner = { Soon = { Title = "ARMORED VAN", Effect = "Heist soon" } } },
	}
	local cache = {}
	local env
	local function req(m)
		if cache[m] ~= nil then
			return cache[m]
		end
		local value
		if fakes[m.Name] ~= nil then
			value = fakes[m.Name]
		else
			local fn = assert(loadstring(assert(SOURCES[PATHS[m.Name]], m.Name), "=" .. m.Name))
			setfenv(fn, setmetatable({ script = m, require = req, game = game }, { __index = env }))
			value = fn()
		end
		cache[m] = value
		return value
	end
	env = setmetatable({
		task = task,
		Enum = enumProxy(),
		Instance = { new = newNode },
		Vector2 = { new = function(x, y) return { X = x, Y = y } end },
		UDim = { new = function(s, o) return { Scale = s, Offset = o } end },
		UDim2 = {
			new = function(sx, ox, sy, oy) return { sx = sx, ox = ox, sy = sy, oy = oy } end,
			fromScale = function(sx, sy) return { sx = sx, ox = 0, sy = sy, oy = 0 } end,
			fromOffset = function(ox, oy) return { sx = 0, ox = ox, sy = 0, oy = oy } end,
		},
		Color3 = { new = function() return color3("#000000") end, fromRGB = function() return color3("rgb") end, fromHex = color3 },
		Font = { new = function(family, weight) return { family = family, weight = weight } end },
		TweenInfo = { new = function() return {} end },
		game = game,
		script = nil,
		require = req,
		warn = function() end,
	}, { __index = _G })
	local world = { ws = ws, me = me, playerGui = playerGui, input = input, req = req, config = config, shared = shared }
	local function module(name, parent)
		return req(parent:FindFirstChild(name))
	end
	-- les contrôleurs sont des ModuleScript du dossier Controllers
	local controllers = newNode("Folder")
	for _, n in { "EventPillsController", "EventBannerController" } do
		local m = newNode("ModuleScript")
		m.Name = n
		m.Parent = controllers
	end
	world.Pills = module("EventPillsController", controllers)
	world.Banner = module("EventBannerController", controllers)
	world.LiveEvents = module("LiveEvents", config)
	return world
end

local function gui(world)
	return world.playerGui:FindFirstChild("UI_EventPills")
end
local function ribbonLabels(world)
	local g = gui(world)
	local out = {}
	if g then
		for _, c in g:FindFirstChild("Ribbon").kids do
			if c:IsA("TextLabel") then
				table.insert(out, c)
			end
		end
	end
	return out
end
local function pillFrames(world)
	local g = gui(world)
	local out = {}
	if g then
		for _, c in g:FindFirstChild("Pills").kids do
			if c.Name:sub(1, 5) == "Pill_" then
				table.insert(out, c)
			end
		end
	end
	return out
end
local function abuse(world, id, factor, minutes)
	local list = world.ws:GetAttribute("AdminAbuseList")
	world.ws:SetAttribute("AdminAbuseFactor_" .. id, factor)
	world.ws:SetAttribute("AdminAbuseEndsAt_" .. id, CLOCK.t + minutes * 60)
	world.ws:SetAttribute("AdminAbuseList", if list then list .. "," .. id else id)
end
-- Écrans de Clément (faux) : bannière d'événement et bannière d'admin abuse, allumés au départ.
local function clementScreens(world)
	local out = {}
	for _, spec in { { "UI_EventBanner", { "Title", "Timer", "Effect" } }, { "UI_AdminAbuseBanner", { "Title", "Boost", "Timer", "Effect" } } } do
		local g = newNode("ScreenGui")
		g.Name = spec[1]
		g.Enabled = true
		g.Parent = world.playerGui
		local root = newNode("Frame")
		root.Name = "Root"
		root.Parent = g
		for _, name in spec[2] do
			local l = newNode("TextLabel")
			l.Name = name
			l.Text = ""
			l.Parent = root
		end
		out[spec[1]] = g
	end
	return out
end
local function textOf(g, name)
	return g:FindFirstChild(name, true).Text
end

---------------------------------------------------------------- passe allumée (PC)
do
	CLOCK.t = 1000000
	local w = newWorld({ v4dev = true, isDev = true })
	local screens = clementScreens(w)
	w.Pills.Start()
	w.Banner.Start()
	check("allumé : rien en cours = aucun ruban ni pastille", #ribbonLabels(w) == 0 and #pillFrames(w) == 0)
	check("allumé : On() vrai (EventPillsV4Dev en DEV)", w.Pills.On() == true)

	abuse(w, "Luck", 2, 6)
	local ribbons = ribbonLabels(w)
	check("1 boost : 1 ruban", #ribbons == 1, #ribbons)
	check("ruban : texte « ×2 LUCK 6 MIN »", ribbons[1] and ribbons[1].Text == "×2 LUCK 6 MIN", ribbons[1] and ribbons[1].Text)
	check("ruban : couleur #5CFF4A, sans fond", ribbons[1] and ribbons[1].TextColor3.hex == "#5CFF4A" and ribbons[1].BackgroundTransparency == 1)
	check("ruban : Montserrat Heavy", ribbons[1] and ribbons[1].FontFace.family == "rbxasset://fonts/families/Montserrat.json" and ribbons[1].FontFace.weight == "Enum.FontWeight.Heavy")
	local stroke = ribbons[1] and ribbons[1]:FindFirstChild("UIStroke") or { Color = {} }
	check("ruban : contour noir", stroke.Color.hex == "#000000" and stroke.Thickness == 3)
	check("ruban : taille 40 sur PC", ribbons[1] and ribbons[1].TextSize == 40)
	local frames = pillFrames(w)
	check("1 boost : 1 pastille en même temps que le ruban", #frames == 1)
	local pill = frames[1]
	check("pastille : la vraie icône (trèfle)", pill and pill:FindFirstChild("Icon").Image == "rbxassetid://115034674544322")
	check("pastille : ×2 toujours visible, blanc, en bas à droite", pill and pill:FindFirstChild("FactorLabel").Text == "×2" and pill:FindFirstChild("FactorLabel").TextColor3.hex == "#FFFFFF" and pill:FindFirstChild("FactorLabel").AnchorPoint.X == 1 and pill:FindFirstChild("FactorLabel").AnchorPoint.Y == 1)
	check("pastille : bulle fermée au départ", pill and pill:FindFirstChild("Bubble").Visible == false)
	check("pastille : sans fond", pill and pill.BackgroundTransparency == 1)

	advance(9)
	check("9 s : le ruban est encore là", #ribbonLabels(w) == 1)
	advance(1.6)
	check("10 s : le ruban s'est effacé", #ribbonLabels(w) == 0 and #w.Pills.GetState().Ribbons == 0)
	check("10 s : la pastille reste", #pillFrames(w) == 1)

	-- bulle au survol
	local hit = pill:FindFirstChild("Hit")
	hit.MouseEnter:Fire()
	local bubble = pill:FindFirstChild("Bubble")
	check("survol : la bulle s'ouvre au-dessus (ancrée en bas)", bubble.Visible == true and bubble.AnchorPoint.Y == 1 and bubble.Position.oy < 0 and w.Pills.GetState().Open == "Abuse_Luck")
	check("bulle : nom « LUCK » dans sa couleur", textOf(bubble, "BubbleName") == "LUCK" and bubble:FindFirstChild("BubbleName").TextColor3.hex == "#5CFF4A")
	check("bulle : ligne Line en blanc", textOf(bubble, "BubbleLine") == "×2 LUCK ON EVERY BOX!" and bubble:FindFirstChild("BubbleLine").TextColor3.hex == "#FFFFFF", textOf(bubble, "BubbleLine"))
	check("bulle : « 5:50 LEFT » (au pas de 1 s près) en jaune", (textOf(bubble, "BubbleTimer") == "5:50 LEFT" or textOf(bubble, "BubbleTimer") == "5:51 LEFT") and bubble:FindFirstChild("BubbleTimer").TextColor3.hex == "#FFD23F", textOf(bubble, "BubbleTimer"))
	advance(10)
	check("le chrono de la bulle avance", (textOf(bubble, "BubbleTimer") == "5:40 LEFT" or textOf(bubble, "BubbleTimer") == "5:41 LEFT"), textOf(bubble, "BubbleTimer"))
	hit.MouseLeave:Fire()
	check("fin du survol : bulle fermée", bubble.Visible == false and w.Pills.GetState().Open == nil)

	-- deuxième boost
	abuse(w, "Cash", 3, 10)
	check("2 boosts : 2 pastilles", #pillFrames(w) == 2, #pillFrames(w))
	check("2 boosts : un ruban pour le seul nouveau (le premier est effacé)", #ribbonLabels(w) == 1 and ribbonLabels(w)[1].Text == "×3 CASH 10 MIN", ribbonLabels(w)[1] and ribbonLabels(w)[1].Text)
	check("2 boosts : ordre de lancement, icône du billet", w.Pills.GetState().Pills[1] == "Abuse_Luck" and w.Pills.GetState().Pills[2] == "Abuse_Cash" and pillFrames(w)[2]:FindFirstChild("Icon").Image == "rbxassetid://70607106051026")
	abuse(w, "Speed", 5, 1)
	check("3 boosts : pastille sans image = signe de repli (Glyph)", #pillFrames(w) == 3 and pillFrames(w)[3]:FindFirstChild("Glyph") ~= nil and pillFrames(w)[3]:FindFirstChild("Icon") == nil)
	check("ruban d'une minute : « ×5 SPEED 1 MIN »", ribbonLabels(w)[#ribbonLabels(w)].Text == "×5 SPEED 1 MIN", ribbonLabels(w)[#ribbonLabels(w)].Text)

	-- un thème donne son nom aux boosts qu'il a lancés
	w.ws:SetAttribute("AdminAbuseTheme", "Cloverfall")
	w.ws:SetAttribute("AdminAbuseThemeEndsAt", CLOCK.t + 300)
	check("thème CLOVERFALL : nom du boost Luck dans la bulle", textOf(pillFrames(w)[1]:FindFirstChild("Bubble"), "BubbleName") == "CLOVERFALL" and textOf(pillFrames(w)[2]:FindFirstChild("Bubble"), "BubbleName") == "CASH")

	-- plus de carré violet : la bannière de Clément reste éteinte
	check("abus : UI_AdminAbuseBanner éteint", screens.UI_AdminAbuseBanner.Enabled == false)
	check("abus : UI_EventBanner éteint", screens.UI_EventBanner.Enabled == false)

	-- événement live du week-end (le vieux carré « SPEED WEEKEND »)
	w.ws:SetAttribute("LiveEventEndsAt", CLOCK.t + 48 * 3600)
	w.ws:SetAttribute("LiveEvent", "TrainingWeekend")
	check("week-end ×2 : pastille « Live_TrainingWeekend » (carré violet éteint)", table.find(w.Pills.GetState().Pills, "Live_TrainingWeekend") ~= nil and screens.UI_EventBanner.Enabled == false and w.Banner.GetState().Shown == false)
	local liveRibbon
	for _, r in ribbonLabels(w) do
		if r.Name == "Ribbon_Live_TrainingWeekend" then
			liveRibbon = r
		end
	end
	check("week-end : ruban « ×2 SPEED 48 H »", liveRibbon and liveRibbon.Text == "×2 SPEED 48 H", liveRibbon and liveRibbon.Text)
	w.ws:SetAttribute("LiveEvent", "LuckRush")
	check("LuckRush : « ×3 LUCK », nom « LUCK ×3 »", table.find(w.Pills.GetState().Pills, "Live_LuckRush") ~= nil and table.find(w.Pills.GetState().Pills, "Live_TrainingWeekend") == nil)
	w.ws:SetAttribute("LiveEvent", nil)
	w.ws:SetAttribute("LiveEventEndsAt", nil)

	-- chance du serveur
	w.ws:SetAttribute("ServerLuckEndsAt", CLOCK.t + 600)
	w.ws:SetAttribute("ServerLuck", 4)
	local luckPill
	for _, f in pillFrames(w) do
		if f.Name == "Pill_ServerLuck" then
			luckPill = f
		end
	end
	check("chance du serveur : pastille ×4", luckPill and luckPill:FindFirstChild("FactorLabel").Text == "×4" and textOf(luckPill:FindFirstChild("Bubble"), "BubbleName") == "SERVER LUCK")
	check("chance du serveur : UI_EventBanner éteint", screens.UI_EventBanner.Enabled == false)
	w.ws:SetAttribute("ServerLuck", nil)
	check("fin de la chance : pastille retirée", #pillFrames(w) == 3 and w.Pills.GetState().Pills[#w.Pills.GetState().Pills] ~= "ServerLuck")

	-- le fourgon passe encore par la bannière
	w.ws:SetAttribute("VanEndsAt", CLOCK.t + 90)
	w.ws:SetAttribute("VanState", "Soon")
	check("fourgon : la bannière de Clément le montre toujours", screens.UI_EventBanner.Enabled == true and textOf(screens.UI_EventBanner, "Title") == "ARMORED VAN" and w.Banner.GetState().Id == "ArmoredVan")

	-- fin des boosts
	advance(61)
	check("fin du boost de 1 min : pastille retirée, 2 restent", #pillFrames(w) == 2, #pillFrames(w))
	w.ws:SetAttribute("AdminAbuseList", nil)
	check("plus aucun boost : plus de pastille, écran retiré", #pillFrames(w) == 0 and gui(w) == nil)

	-- un boost relancé (autre facteur) = un nouveau ruban
	CLOCK.t += 0
	abuse(w, "Luck", 2, 6)
	advance(11)
	w.ws:SetAttribute("AdminAbuseFactor_Luck", 3)
	check("boost relancé à ×3 : nouveau ruban « ×3 LUCK »", #ribbonLabels(w) == 1 and ribbonLabels(w)[1].Text == "×3 LUCK 6 MIN", ribbonLabels(w)[1] and ribbonLabels(w)[1].Text)
	check("boost relancé : la pastille montre ×3", pillFrames(w)[1]:FindFirstChild("FactorLabel").Text == "×3")
end

---------------------------------------------------------------- téléphone
do
	CLOCK.t = 1000000
	local w = newWorld({ v4dev = true, isDev = true, touch = true })
	w.Pills.Start()
	abuse(w, "Luck", 2, 6)
	local g = gui(w)
	check("téléphone : pastilles au-dessus du bouton de saut (haut à 62 % de la hauteur)", g and g:FindFirstChild("Pills").Position.sy == 0.62 and g:FindFirstChild("Pills").Size.sy == 0.17)
	check("téléphone : ruban de 22", ribbonLabels(w)[1].TextSize == 22)
	local pill = pillFrames(w)[1]
	check("téléphone : zone de toucher = toute la pastille", pill:FindFirstChild("Hit").Size.sx == 1 and pill:FindFirstChild("Hit").Size.sy == 1)
	pill:FindFirstChild("Hit").Activated:Fire()
	check("toucher : la bulle s'ouvre", pill:FindFirstChild("Bubble").Visible == true)
	pill:FindFirstChild("Hit").Activated:Fire()
	check("deuxième toucher : elle se ferme", pill:FindFirstChild("Bubble").Visible == false)
	pill:FindFirstChild("Hit").Activated:Fire()
	advance(5.5)
	check("toucher sans suite : la bulle se referme seule", pill:FindFirstChild("Bubble").Visible == false)
end

---------------------------------------------------------------- coupé : la bannière d'aujourd'hui
for _, case in {
	{ label = "EventPillsV4 et Dev coupés", opts = { isDev = true } },
	{ label = "PROD (IsDev faux, EventPillsV4 faux)", opts = { v4dev = true, isDev = false } },
} do
	CLOCK.t = 1000000
	local w = newWorld(case.opts)
	local screens = clementScreens(w)
	w.Pills.Start()
	w.Banner.Start()
	check(case.label .. " : On() faux", w.Pills.On() == false)
	w.ws:SetAttribute("LiveEventEndsAt", CLOCK.t + 48 * 3600)
	w.ws:SetAttribute("LiveEvent", "TrainingWeekend")
	check(case.label .. " : aucun écran de pastilles", gui(w) == nil and #w.Pills.GetState().Pills == 0)
	check(case.label .. " : UI_EventBanner montre l'événement comme avant", screens.UI_EventBanner.Enabled == true and textOf(screens.UI_EventBanner, "Title") == "TRAINING WEEKEND" and w.Banner.GetState().Id == "TrainingWeekend", textOf(screens.UI_EventBanner, "Title"))
	w.ws:SetAttribute("LiveEvent", nil)
	w.ws:SetAttribute("LiveEventEndsAt", nil)
	abuse(w, "Luck", 2, 6)
	check(case.label .. " : UI_AdminAbuseBanner montre le boost comme avant", screens.UI_AdminAbuseBanner.Enabled == true and textOf(screens.UI_AdminAbuseBanner, "Boost") == "×2 LUCK" and textOf(screens.UI_AdminAbuseBanner, "Timer") == "6:00", textOf(screens.UI_AdminAbuseBanner, "Boost"))
	check(case.label .. " : toujours aucune pastille", gui(w) == nil)
end

-- EventPillsV4 allumé partout (PROD, IsDev faux) : allumé.
do
	CLOCK.t = 1000000
	local w = newWorld({ v4 = true, isDev = false })
	w.Pills.Start()
	abuse(w, "Cash", 2, 2)
	check("EventPillsV4 allumé en PROD : pastille", #pillFrames(w) == 1 and ribbonLabels(w)[1].Text == "×2 CASH 2 MIN", ribbonLabels(w)[1] and ribbonLabels(w)[1].Text)
end

-- Textes de durée (littéraux).
do
	local w = newWorld({ v4dev = true, isDev = true })
	local d = w.Pills.DurationText
	check("DurationText : 45 S, 1 MIN, 6 MIN, 90 MIN -> 1 H 30, 2 H", d(45) == "45 S" and d(60) == "1 MIN" and d(359.7) == "6 MIN" and d(5400) == "1 H 30" and d(7200) == "2 H", d(5400))
end

print(`banc l851 : {checks} vérification(s), {fails} échec(s)`)
