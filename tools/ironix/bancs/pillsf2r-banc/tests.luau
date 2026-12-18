-- Banc pillsf2r (16/12, lot G, F-043) : pastilles, ruban et bulle CLONÉS de UI_EventPills_F2R ; le code n'écrit que textes, image,
-- visibilité et ordre (aucune écriture de Size, Position, couleur ni UIStroke sur un clone) ; repli sans écran ou écran incomplet ;
-- coupé (Features.EventPillsF2R / EventPillsF2RDev) : l'écran construit par le code, comme avant. Faux Roblox repris du banc l851.
-- SOURCES et VERBOSE posés par run.sh. Attentes écrites en dur.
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
local WRITES = {} -- { Name, propriété } : écritures sur les clones (suivis par Clone)
Node.__newindex = function(t, k, v)
	if rawget(t, "tracked") and k ~= "tracked" then
		table.insert(WRITES, { rawget(t, "Name") or "?", k })
	end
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
	if class == "GuiButton" then
		return self.ClassName == "TextButton"
	end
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
function Node:Clone()
	local skip = { kids = true, parentRaw = true, signals = true, attrSignals = true, attrs = true, AttributeChanged = true, ChildAdded = true, MouseEnter = true, MouseLeave = true, Activated = true, tracked = true }
	local c = newNode(self.ClassName)
	for k, v in self do
		if not skip[k] then
			rawset(c, k, v)
		end
	end
	for _, kid in self.kids do
		local ck = kid:Clone()
		rawset(ck, "parentRaw", c)
		table.insert(c.kids, ck)
	end
	rawset(c, "tracked", true)
	return c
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
		Features = { EventPillsV4 = opts.v4 == true, EventPillsV4Dev = opts.v4dev == true, EventPillsF2R = opts.f2r == true, EventPillsF2RDev = opts.f2rdev == true, EventPillsFix851 = opts.fix == true, EventPillsFix851Dev = opts.fixdev == true, ArmoredVanBanner = true },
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
		local legacy = g:FindFirstChild("Ribbon")
		for _, c in (if legacy and legacy.ClassName == "Frame" then legacy.kids else g.kids) do
			if c:IsA("TextLabel") and c.Name:sub(1, 7) == "Ribbon_" then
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
local function add(parent, class, name, props)
	local n = newNode(class)
	n.Name = name
	for k, v in props or {} do
		n[k] = v
	end
	n.Parent = parent
	return n
end
-- L'écran de Clément (faux, tel que le convertisseur le pose) : Enabled = false, Ribbon, Pills > Pill_Abuse_Luck (modèle),
-- Catalogue. opts.noBubble : écran incomplet.
local function f2rScreen(world, opts)
	local s = add(world.playerGui, "ScreenGui", "UI_EventPills_F2R", { Enabled = false })
	local ribbon = add(s, "TextLabel", "Ribbon", { Text = "×2 LUCK 6 MIN", TextColor3 = color3("#MAQUETTE"), Size = { sx = 1, sy = 0.18 } })
	add(ribbon, "UIStroke", "UIStroke", { Thickness = 0.0889, Color = color3("#000000") })
	local list = add(s, "Frame", "Pills", { Size = { sx = 1, sy = 1 } })
	local pill = add(list, "Frame", "Pill_Abuse_Luck", { Position = { X = { Scale = 0.970092 }, Y = { Scale = 0.89 } }, Size = { sx = 0.043246, sy = 0.10994 } })
	add(pill, "ImageLabel", "Icon", { Image = "rbxassetid://MAQUETTE" })
	local factor = add(pill, "TextLabel", "FactorLabel", { Text = "×2", TextColor3 = color3("#MAQUETTE") })
	add(factor, "UIStroke", "UIStroke", { Thickness = 0.0885 })
	add(pill, "TextButton", "Hit", { Size = { sx = 1, sy = 1 } })
	if not (opts and opts.noBubble) then
		local bubble = add(pill, "Frame", "Bubble", { Visible = true, Position = { X = { Scale = -3.7 }, Y = { Scale = -1.76 } }, Size = { sx = 4.7, sy = 1.69 } })
		add(bubble, "UIGradient", "UIGradient", { Rotation = 90 })
		add(bubble, "UIStroke", "UIStroke", { Thickness = 0.046 })
		for _, name in { "BubbleName", "BubbleLine", "BubbleTimer" } do
			add(bubble, "TextLabel", name, { Text = "MAQUETTE", TextColor3 = color3("#MAQUETTE") })
		end
	end
	local cat = add(s, "Frame", "Catalogue", { Visible = false })
	add(add(cat, "Frame", "Pill_Abuse_Cash"), "ImageLabel", "Icon", { Image = "rbxassetid://CATALOGUE" })
	return s
end
local function textOf(g, name)
	return g:FindFirstChild(name, true).Text
end
local ALLOWED = { Name = true, Parent = true, Text = true, Image = true, Visible = true, LayoutOrder = true, Enabled = true }

---------------------------------------------------------------- allumé, avec l'écran de Clément
do
	CLOCK.t = 1000000
	WRITES = {}
	local w = newWorld({ v4dev = true, f2rdev = true, isDev = true })
	local src = f2rScreen(w)
	w.Pills.Start()
	check("allumé : F2ROn() vrai (EventPillsF2RDev en DEV)", w.Pills.F2ROn ~= nil and w.Pills.F2ROn() == true)
	abuse(w, "Luck", 2, 6)
	local g = gui(w)
	check("écran : clone d'UI_EventPills_F2R, allumé, sans Catalogue", g ~= nil and g ~= src and g.Enabled == true and g:FindFirstChild("Catalogue") == nil and rawget(g, "tracked") == true)
	check("écran de Clément laissé tel quel (éteint, Catalogue gardé)", src.Enabled == false and src:FindFirstChild("Catalogue") ~= nil and src:FindFirstChild("Pills"):FindFirstChild("Pill_Abuse_Luck") ~= nil)
	local ribbons = ribbonLabels(w)
	check("ruban : 1 clone de Ribbon, texte « ×2 LUCK 6 MIN »", #ribbons == 1 and ribbons[1].Text == "×2 LUCK 6 MIN" and ribbons[1].Parent == g, #ribbons)
	check("ruban : couleur de la maquette gardée, contour de la maquette gardé", ribbons[1] and ribbons[1].TextColor3.hex == "#MAQUETTE" and ribbons[1]:FindFirstChild("UIStroke").Thickness == 0.0889)
	check("ruban : le Ribbon d'exemple n'est pas resté", g:FindFirstChild("Ribbon") == nil)
	local frames = pillFrames(w)
	check("pastille : 1 seule, l'exemple retiré", #frames == 1 and frames[1].Name == "Pill_Abuse_Luck", #frames)
	local pill = frames[1]
	check("pastille : icône du boost (image écrite)", pill and pill:FindFirstChild("Icon").Image == "rbxassetid://115034674544322" and pill:FindFirstChild("Icon").Visible ~= false)
	check("pastille : ×2 écrit, couleur et contour de la maquette", pill and pill:FindFirstChild("FactorLabel").Text == "×2" and pill:FindFirstChild("FactorLabel").TextColor3.hex == "#MAQUETTE" and pill:FindFirstChild("FactorLabel"):FindFirstChild("UIStroke").Thickness == 0.0885)
	check("pastille : taille et position de la maquette telles quelles", pill and pill.Size.sx == 0.043246 and pill.Position.X.Scale == 0.970092)
	check("pastille : bulle fermée au départ", pill and pill:FindFirstChild("Bubble").Visible == false)
	local list = g:FindFirstChild("Pills")
	check("liste : un rangement (UIListLayout) et l'ancrage bas droite, rien d'autre", list:FindFirstChild("UIListLayout") ~= nil and list:FindFirstChild("UIPadding") ~= nil)

	advance(9)
	check("9 s : le ruban est encore là", #ribbonLabels(w) == 1)
	advance(1.2)
	check("10 s : le ruban est retiré", #ribbonLabels(w) == 0 and #w.Pills.GetState().Ribbons == 0)
	check("10 s : la pastille reste", #pillFrames(w) == 1)

	local hit = pill:FindFirstChild("Hit")
	hit.MouseEnter:Fire()
	local bubble = pill:FindFirstChild("Bubble")
	check("survol : la bulle s'ouvre", bubble.Visible == true and w.Pills.GetState().Open == "Abuse_Luck")
	check("bulle : nom, ligne et chrono écrits, couleurs de la maquette", textOf(bubble, "BubbleName") == "LUCK" and textOf(bubble, "BubbleLine") == "×2 LUCK ON EVERY BOX!" and (textOf(bubble, "BubbleTimer") == "5:50 LEFT" or textOf(bubble, "BubbleTimer") == "5:51 LEFT") and bubble:FindFirstChild("BubbleName").TextColor3.hex == "#MAQUETTE", textOf(bubble, "BubbleTimer"))
	advance(10)
	check("le chrono avance", textOf(bubble, "BubbleTimer") == "5:40 LEFT" or textOf(bubble, "BubbleTimer") == "5:41 LEFT", textOf(bubble, "BubbleTimer"))
	hit.MouseLeave:Fire()
	check("fin du survol : bulle fermée", bubble.Visible == false and w.Pills.GetState().Open == nil)

	abuse(w, "Cash", 3, 10)
	check("2 boosts : 2 pastilles dans l'ordre, icône du billet", #pillFrames(w) == 2 and w.Pills.GetState().Pills[2] == "Abuse_Cash" and pillFrames(w)[2]:FindFirstChild("Icon").Image == "rbxassetid://70607106051026", #pillFrames(w))
	check("2 boosts : ordre de rangement (LayoutOrder)", pillFrames(w)[1].LayoutOrder == 1 and pillFrames(w)[2].LayoutOrder == 2)
	abuse(w, "Speed", 5, 1)
	local third = pillFrames(w)[3]
	check("boost sans image : l'icône de la maquette est masquée, pas gardée", third ~= nil and third:FindFirstChild("Icon") ~= nil and third:FindFirstChild("Icon").Visible == false)

	hit = pillFrames(w)[1]:FindFirstChild("Hit")
	hit.MouseEnter:Fire()
	advance(61)
	check("fin du boost de 1 min : pastille retirée", #pillFrames(w) == 2, #pillFrames(w))
	w.ws:SetAttribute("AdminAbuseList", nil)
	check("plus aucun boost : écran retiré", #pillFrames(w) == 0 and gui(w) == nil)

	-- preuve par cause : aucune écriture de style sur un clone
	local bad = {}
	for _, wr in WRITES do
		if not ALLOWED[wr[2]] then
			table.insert(bad, wr[1] .. "." .. wr[2])
		end
	end
	check("clones : au moins une écriture suivie (le banc voit les clones)", #WRITES > 0)
	check("clones : aucune écriture de Size, Position, couleur ni UIStroke (seulement Name, Parent, Text, Image, Visible, LayoutOrder, Enabled)", #bad == 0, table.concat(bad, ", "))
	local strokeWrites = 0
	for _, wr in WRITES do
		if wr[1] == "UIStroke" or wr[1] == "UIGradient" then
			strokeWrites += 1
		end
	end
	check("clones : aucun contour ni dégradé écrit", strokeWrites == 0)
end

---------------------------------------------------------------- téléphone : même écran, aucune taille propre
do
	CLOCK.t = 1000000
	local w = newWorld({ v4dev = true, f2rdev = true, isDev = true, touch = true })
	f2rScreen(w)
	w.Pills.Start()
	abuse(w, "Luck", 2, 6)
	local pill = pillFrames(w)[1]
	pill:FindFirstChild("Hit").Activated:Fire()
	check("toucher : la bulle s'ouvre", pill:FindFirstChild("Bubble").Visible == true)
	pill:FindFirstChild("Hit").Activated:Fire()
	check("deuxième toucher : elle se ferme", pill:FindFirstChild("Bubble").Visible == false)
	pill:FindFirstChild("Hit").Activated:Fire()
	advance(5.5)
	check("toucher sans suite : la bulle se referme seule", pill:FindFirstChild("Bubble").Visible == false)
end

---------------------------------------------------------------- repli : écran absent ou incomplet
for _, case in {
	{ label = "écran absent", screen = false },
	{ label = "écran incomplet (sans Bubble)", screen = true, noBubble = true },
} do
	CLOCK.t = 1000000
	local w = newWorld({ v4dev = true, f2rdev = true, isDev = true })
	if case.screen then
		f2rScreen(w, { noBubble = true })
	end
	w.Pills.Start()
	abuse(w, "Luck", 2, 6)
	local g = gui(w)
	check(case.label .. " : repli, l'écran construit par le code (liste Ribbon)", g ~= nil and rawget(g, "tracked") ~= true and g:FindFirstChild("Ribbon") ~= nil and g:FindFirstChild("Ribbon").ClassName == "Frame")
	check(case.label .. " : ruban et pastille du code (Glyph/Icon, ×2)", #ribbonLabels(w) == 1 and ribbonLabels(w)[1].Text == "×2 LUCK 6 MIN" and #pillFrames(w) == 1 and pillFrames(w)[1]:FindFirstChild("FactorLabel").Text == "×2")
	check(case.label .. " : couleur de l'événement du repli", ribbonLabels(w)[1] and ribbonLabels(w)[1].TextColor3.hex == "#5CFF4A")
end

---------------------------------------------------------------- coupé : exactement comme avant
for _, case in {
	{ label = "EventPillsF2R et Dev coupés", opts = { v4dev = true, isDev = true } },
	{ label = "PROD (IsDev faux, EventPillsF2R faux)", opts = { v4dev = true, f2rdev = true, isDev = false, v4 = true } },
} do
	CLOCK.t = 1000000
	local w = newWorld(case.opts)
	f2rScreen(w)
	w.Pills.Start()
	check(case.label .. " : F2ROn() faux", w.Pills.F2ROn == nil or w.Pills.F2ROn() == false)
	abuse(w, "Luck", 2, 6)
	local g = gui(w)
	check(case.label .. " : l'écran du code, comme avant (Ribbon liste, taille 40, couleur de l'événement)", g ~= nil and rawget(g, "tracked") ~= true and g:FindFirstChild("Ribbon").ClassName == "Frame" and ribbonLabels(w)[1] ~= nil and ribbonLabels(w)[1].TextSize == 40 and ribbonLabels(w)[1].TextColor3.hex == "#5CFF4A")
	check(case.label .. " : écran de Clément intact et éteint", w.playerGui:FindFirstChild("UI_EventPills_F2R").Enabled == false)
end


---------------------------------------------------------------- L-851 (18/12) : écran de Clément arrivé APRÈS le premier boost
-- En ligne, le premier boost arrive avant la copie de StarterGui dans PlayerGui : le repli était gardé toute la partie.
for _, case in {
	{ label = "fix851 allumé (Dev en DEV)", opts = { v4dev = true, f2rdev = true, isDev = true, fixdev = true }, upgrade = true },
	{ label = "fix851 allumé (PROD)", opts = { v4 = true, f2r = true, isDev = false, fix = true }, upgrade = true },
	{ label = "fix851 coupé", opts = { v4dev = true, f2rdev = true, isDev = true }, upgrade = false },
	{ label = "fix851 coupé en PROD (Dev seul allumé)", opts = { v4 = true, f2r = true, isDev = false, fixdev = true }, upgrade = false },
} do
	CLOCK.t = 1000000
	local w = newWorld(case.opts)
	w.Pills.Start()
	abuse(w, "Luck", 3, 5)
	local first = gui(w)
	check(case.label .. " : sans écran de Clément, le repli", first ~= nil and rawget(first, "tracked") ~= true)
	-- bulle du repli : largeur fixe (PC sans EventPillsV4Finish : 280 px, texte 22), hauteur automatique
	local fb = pillFrames(w)[1]
	local fbBubble = fb and fb:FindFirstChild("Bubble")
	local fbLine = fbBubble and fbBubble:FindFirstChild("BubbleLine")
	local fbName = fbBubble and fbBubble:FindFirstChild("BubbleName")
	if case.upgrade then
		check(case.label .. " : bulle du repli 280 px de large, hauteur automatique (Y)", fbBubble and fbBubble.Size.ox == 280 and fbBubble.Size.sx == 0 and fbBubble.AutomaticSize == "Enum.AutomaticSize.Y", fbBubble and fbBubble.Size.ox)
		check(case.label .. " : effet sur 3 lignes (70 px), titre sur 1 (26 px), pleine largeur, texte ajusté (10 à 22)", fbLine and fbLine.Size.sx == 1 and fbLine.Size.oy == 70 and fbName.Size.oy == 26 and fbLine.AutomaticSize == "Enum.AutomaticSize.None" and fbLine.TextScaled == true and fbLine:FindFirstChild("UITextSizeConstraint") ~= nil and fbLine:FindFirstChild("UITextSizeConstraint").MinTextSize == 10 and fbLine:FindFirstChild("UITextSizeConstraint").MaxTextSize == 22, fbLine and fbLine.Size.oy)
	else
		check(case.label .. " : bulle du repli comme avant (0 × 0, AutomaticSize XY)", fbBubble and fbBubble.Size.ox == 0 and fbBubble.AutomaticSize == "Enum.AutomaticSize.XY" and fbLine.AutomaticSize == "Enum.AutomaticSize.XY" and fbLine.TextScaled ~= true)
	end
	advance(11) -- le ruban du repli est passé
	f2rScreen(w) -- copie de StarterGui, après coup
	advance(0.3)
	local g = gui(w)
	local count = 0
	for _, c in w.playerGui.kids do
		if c.Name == "UI_EventPills" then
			count += 1
		end
	end
	if case.upgrade then
		check(case.label .. " : l'écran de Clément remplace le repli (clone), un seul écran", g ~= nil and g ~= first and rawget(g, "tracked") == true and count == 1 and first.Parent == nil, count)
		local frames = pillFrames(w)
		check(case.label .. " : la pastille est celle de Clément, ×3, bulle de la maquette", #frames == 1 and rawget(frames[1], "tracked") == true and frames[1]:FindFirstChild("FactorLabel").Text == "×3" and frames[1]:FindFirstChild("Bubble").Size.sx == 4.7, #frames)
		check(case.label .. " : pas de ruban rejoué au changement d'écran", #ribbonLabels(w) == 0 and #w.Pills.GetState().Ribbons == 0)
		local bubble = frames[1] and frames[1]:FindFirstChild("Bubble")
		frames[1]:FindFirstChild("Hit").MouseEnter:Fire()
		check(case.label .. " : survol, bulle de Clément avec « LUCK » entier", bubble and bubble.Visible == true and textOf(bubble, "BubbleName") == "LUCK")
	else
		check(case.label .. " : le repli reste, comme avant", g == first and count == 1)
	end
end

print(`banc pillsf2r : {checks} vérification(s), {fails} échec(s)`)
