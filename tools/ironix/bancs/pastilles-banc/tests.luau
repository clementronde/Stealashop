-- Banc pastilles (14/12, L-875 et fin de L-851) : chaque boost acheté qui dure (Sleeping Guards, ×3 Luck, ×2 Luck du cadeau,
-- ×2 Cash et ×2 Speed de 30 min) a sa pastille tant qu'il dure, retirée à la fin, prolongée par un rachat ; coupé
-- (Features.BoostPillsAll / …Dev) : aucune. Fin de L-851 (Features.EventPillsV4Finish / …Dev) : icônes de Clément et tailles
-- du téléphone sur PC ; coupé : comme avant. SOURCES et VERBOSE posés par run.sh. Attentes écrites en dur.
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


-- Un monde = un faux jeu. opts : v4, v4dev, boosts, boostsdev, finish, finishdev, isDev, touch, decals = { nom = texture },
-- f2r = { Pill_<Clé> = image } (écran converti UI_EventPills_F2R dans le PlayerGui).
local PATHS = {
	AdminAbuse = "src/shared/Config/AdminAbuse.luau",
	LiveEvents = "src/shared/Config/LiveEvents.luau",
	DeepFreeze = "src/shared/Config/DeepFreeze.luau",
	EventPillsController = "src/client/Controllers/EventPillsController.luau",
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
	for _, n in { "AdminAbuse", "LiveEvents", "DeepFreeze", "Monetization", "Features", "ProductIds" } do
		local m = newNode("ModuleScript")
		m.Name = n
		m.Parent = config
	end
	-- Assets : un modèle sans rapport (même nom qu'une icône, pas un Decal), puis les Decals de Clément dans Assets/Icons.
	local assets = newNode("Folder")
	assets.Name = "Assets"
	assets.Parent = rs
	local decoy = newNode("Model")
	decoy.Name = "UI_Icon_Sleep"
	decoy.Parent = assets
	local icons = newNode("Folder")
	icons.Name = "Icons"
	icons.Parent = assets
	for name, texture in opts.decals or {} do
		local d = newNode("Decal")
		d.Name = name
		d.Texture = texture
		d.Parent = icons
	end
	if opts.f2r then
		local screen = newNode("ScreenGui")
		screen.Name = "UI_EventPills_F2R"
		screen.Enabled = false
		screen.Parent = playerGui
		local catalogue = newNode("Frame")
		catalogue.Name = "Catalogue"
		catalogue.Parent = screen
		for name, image in opts.f2r do
			local pill = newNode("Frame")
			pill.Name = name
			pill.Parent = catalogue
			local icon = newNode("ImageLabel")
			icon.Name = "Icon"
			icon.Image = image
			icon.Parent = pill
		end
	end
	local input = { PreferredInput = if opts.touch then "Enum.PreferredInput.Touch" else "Enum.PreferredInput.KeyboardAndMouse" }
	local services = { Players = players, ReplicatedStorage = rs, Workspace = ws, UserInputService = input }
	local game = {}
	function game:GetService(n)
		return assert(services[n], "service inconnu " .. n)
	end
	local fakes = {
		Monetization = { ServerLuck = { Enabled = true, Attribute = "ServerLuck", EndsAtAttribute = "ServerLuckEndsAt", Banner = { Title = "SERVER LUCK %s", Effect = "Rarer boxes for everyone" } } },
		Features = {
			EventPillsV4 = opts.v4 == true,
			EventPillsV4Dev = opts.v4dev == true,
			BoostPillsAll = opts.boosts == true,
			BoostPillsAllDev = opts.boostsdev == true,
			EventPillsV4Finish = opts.finish == true,
			EventPillsV4FinishDev = opts.finishdev == true,
		},
		ProductIds = { IsDev = opts.isDev == true },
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
	local controllers = newNode("Folder")
	local m = newNode("ModuleScript")
	m.Name = "EventPillsController"
	m.Parent = controllers
	return { ws = ws, me = me, playerGui = playerGui, Pills = req(m) }
end

local function gui(world)
	return world.playerGui:FindFirstChild("UI_EventPills")
end
local function ribbonTexts(world)
	local g = gui(world)
	local out = {}
	if g then
		for _, c in g:FindFirstChild("Ribbon").kids do
			if c:IsA("TextLabel") then
				table.insert(out, c.Text)
			end
		end
	end
	return out
end
local function hasRibbon(world, text)
	return table.find(ribbonTexts(world), text) ~= nil
end
local function pill(world, key)
	local g = gui(world)
	return if g then g:FindFirstChild("Pills"):FindFirstChild("Pill_" .. key) else nil
end
local function pillKeys(world)
	return table.concat(world.Pills.GetState().Pills, ",")
end
local function bubbleText(p, name)
	return p:FindFirstChild("Bubble"):FindFirstChild(name).Text
end
local function iconOf(p)
	local icon = p and p:FindFirstChild("Icon")
	return if icon then icon.Image else nil
end
local function abuse(world, id, factor, minutes)
	local list = world.ws:GetAttribute("AdminAbuseList")
	world.ws:SetAttribute("AdminAbuseFactor_" .. id, factor)
	world.ws:SetAttribute("AdminAbuseEndsAt_" .. id, CLOCK.t + minutes * 60)
	world.ws:SetAttribute("AdminAbuseList", if list then list .. "," .. id else id)
end

local SLEEP_DECAL = "rbxassetid://9100000001"
local SPEED_DECAL = "rbxassetid://9100000002"
local CLOVER = "rbxassetid://115034674544322"
local CASH = "rbxassetid://70607106051026"
local BASKET = "rbxassetid://114903617420676"

---------------------------------------------------------------- L-875 allumé (DEV), pastilles d'événements éteintes
do
	CLOCK.t = 1000000
	local w = newWorld({ boostsdev = true, isDev = true, decals = { UI_Icon_Sleep = SLEEP_DECAL } })
	w.Pills.Start()
	check("boosts : BoostsOn() vrai en DEV, On() faux", w.Pills.BoostsOn() == true and w.Pills.On() == false)
	check("boosts : rien en cours = aucun écran", gui(w) == nil)

	-- Sleeping Guards (Workspace, 60 s)
	w.ws:SetAttribute("GuardsSleepEndsAt", CLOCK.t + 60)
	local p = pill(w, "Boost_SleepGuards")
	check("Sleeping Guards : pastille", p ~= nil and pillKeys(w) == "Boost_SleepGuards", pillKeys(w))
	check("Sleeping Guards : ruban « GUARDS ASLEEP 1 MIN »", hasRibbon(w, "GUARDS ASLEEP 1 MIN"), table.concat(ribbonTexts(w), "|"))
	check("Sleeping Guards : icône de Clément UI_Icon_Sleep (Decal, pas le modèle du même nom)", iconOf(p) == SLEEP_DECAL, iconOf(p))
	check("Sleeping Guards : pas de ×N", p and p:FindFirstChild("FactorLabel") == nil)
	check("Sleeping Guards : bulle « GUARDS ASLEEP » / « GUARDS AND POLICE WON'T CHASE YOU » / « 1:00 LEFT »", p and bubbleText(p, "BubbleName") == "GUARDS ASLEEP" and bubbleText(p, "BubbleLine") == "GUARDS AND POLICE WON'T CHASE YOU" and bubbleText(p, "BubbleTimer") == "1:00 LEFT", p and bubbleText(p, "BubbleLine"))
	check("Sleeping Guards : couleur #5B4BE0", p and p:FindFirstChild("Bubble"):FindFirstChild("BubbleName").TextColor3.hex == "#5B4BE0")
	advance(30)
	check("Sleeping Guards : 30 s plus tard la pastille est là, « 0:30 LEFT » (au pas de 1 s près)", pill(w, "Boost_SleepGuards") ~= nil and (bubbleText(pill(w, "Boost_SleepGuards"), "BubbleTimer") == "0:30 LEFT" or bubbleText(pill(w, "Boost_SleepGuards"), "BubbleTimer") == "0:31 LEFT"), pill(w, "Boost_SleepGuards") and bubbleText(pill(w, "Boost_SleepGuards"), "BubbleTimer"))
	check("Sleeping Guards : le ruban s'est effacé après 10 s", #ribbonTexts(w) == 0)
	w.ws:SetAttribute("GuardsSleepEndsAt", CLOCK.t + 60) -- rachat : 60 s d'ici
	check("Sleeping Guards rachetés : nouveau ruban, une seule pastille, « 1:00 LEFT »", hasRibbon(w, "GUARDS ASLEEP 1 MIN") and pillKeys(w) == "Boost_SleepGuards" and bubbleText(pill(w, "Boost_SleepGuards"), "BubbleTimer") == "1:00 LEFT")
	advance(45)
	check("Sleeping Guards : 75 s après le premier achat, toujours là (prolongé)", pill(w, "Boost_SleepGuards") ~= nil)
	advance(16)
	check("Sleeping Guards : fin, pastille retirée et écran retiré", pill(w, "Boost_SleepGuards") == nil and gui(w) == nil)

	-- ×3 Luck (joueur, 30 min, une 2e dose s'ajoute)
	w.me:SetAttribute("PersonalLuckEndsAt", CLOCK.t + 1800)
	w.me:SetAttribute("PersonalLuck", 3)
	p = pill(w, "Boost_Luck3")
	check("×3 Luck : pastille, trèfle, ×3", p ~= nil and iconOf(p) == CLOVER and p:FindFirstChild("FactorLabel").Text == "×3", iconOf(p))
	check("×3 Luck : ruban « ×3 LUCK 30 MIN »", hasRibbon(w, "×3 LUCK 30 MIN"), table.concat(ribbonTexts(w), "|"))
	check("×3 Luck : bulle « ×3 LUCK » / « RARER BOXES FOR YOU » / « 30:00 LEFT »", bubbleText(p, "BubbleName") == "×3 LUCK" and bubbleText(p, "BubbleLine") == "RARER BOXES FOR YOU" and bubbleText(p, "BubbleTimer") == "30:00 LEFT", bubbleText(p, "BubbleName"))
	advance(600)
	w.me:SetAttribute("PersonalLuckEndsAt", CLOCK.t + 1200 + 1800) -- 2e dose : +30 min
	check("×3 Luck, 2e dose : ruban « ×3 LUCK 50 MIN », « 50:00 LEFT »", hasRibbon(w, "×3 LUCK 50 MIN") and bubbleText(pill(w, "Boost_Luck3"), "BubbleTimer") == "50:00 LEFT", table.concat(ribbonTexts(w), "|"))
	advance(1800)
	check("×3 Luck : 40 min après l'achat, encore là", pill(w, "Boost_Luck3") ~= nil)
	advance(1201)
	check("×3 Luck : fin, retirée", pill(w, "Boost_Luck3") == nil and gui(w) == nil)
	w.me:SetAttribute("PersonalLuckEndsAt", CLOCK.t + 600)
	w.me:SetAttribute("PersonalLuck", nil)
	check("×3 Luck sans facteur : rien", gui(w) == nil)
	w.me:SetAttribute("PersonalLuckEndsAt", nil)

	-- ×2 Luck du cadeau du groupe
	w.me:SetAttribute("GiftLuck", 2)
	w.me:SetAttribute("GiftLuckEndsAt", CLOCK.t + 1800)
	p = pill(w, "Boost_GiftLuck")
	check("cadeau : pastille « ×2 LUCK (GIFT) », trèfle, ×2", p ~= nil and bubbleText(p, "BubbleName") == "×2 LUCK (GIFT)" and iconOf(p) == CLOVER and p:FindFirstChild("FactorLabel").Text == "×2", p and bubbleText(p, "BubbleName"))
	check("cadeau : ruban « ×2 LUCK 30 MIN »", hasRibbon(w, "×2 LUCK 30 MIN"))
	advance(1801)
	check("cadeau : fin, retirée", pill(w, "Boost_GiftLuck") == nil)

	-- ×2 Cash (os.time, joueur seul)
	w.me:SetAttribute("CashX2Until", CLOCK.t + 1800)
	p = pill(w, "Boost_CashX2")
	check("×2 Cash : pastille, billet, ×2, « ×2 CASH »", p ~= nil and iconOf(p) == CASH and p:FindFirstChild("FactorLabel").Text == "×2" and bubbleText(p, "BubbleName") == "×2 CASH", iconOf(p))
	check("×2 Cash : ruban « ×2 CASH 30 MIN »", hasRibbon(w, "×2 CASH 30 MIN"))
	advance(900)
	w.me:SetAttribute("CashX2Until", CLOCK.t + 900 + 1800) -- relancé : +30 min
	check("×2 Cash relancé : ruban « ×2 CASH 45 MIN », même pastille", hasRibbon(w, "×2 CASH 45 MIN") and pillKeys(w) == "Boost_CashX2", table.concat(ribbonTexts(w), "|"))
	advance(1800)
	check("×2 Cash : 45 min après l'achat, encore là", pill(w, "Boost_CashX2") ~= nil)
	advance(901)
	check("×2 Cash : fin, retirée", pill(w, "Boost_CashX2") == nil and gui(w) == nil)
	w.me:SetAttribute("CashX2Until", CLOCK.t - 5)
	check("×2 Cash dont l'heure est passée : rien", gui(w) == nil)

	-- ×2 Speed (sans Decal UI_Icon_SpeedBoost : la basket de Clément)
	w.me:SetAttribute("SpeedX2Until", CLOCK.t + 1800)
	p = pill(w, "Boost_SpeedX2")
	check("×2 Speed : pastille, basket UI_Icon_SpeedBoost, ×2, « ×2 SPEED »", p ~= nil and iconOf(p) == BASKET and p:FindFirstChild("FactorLabel").Text == "×2" and bubbleText(p, "BubbleName") == "×2 SPEED", iconOf(p))
	check("×2 Speed : ruban « ×2 SPEED 30 MIN »", hasRibbon(w, "×2 SPEED 30 MIN"))

	-- plusieurs boosts côte à côte ; les événements restent hors des pastilles (EventPillsV4 éteint)
	w.ws:SetAttribute("GuardsSleepEndsAt", CLOCK.t + 60)
	w.me:SetAttribute("CashX2Until", CLOCK.t + 600)
	abuse(w, "Luck", 2, 6)
	check("3 boosts : 3 pastilles dans l'ordre de la liste, pas d'admin abuse", pillKeys(w) == "Boost_SleepGuards,Boost_CashX2,Boost_SpeedX2", pillKeys(w))
	advance(1801)
	check("tout fini : plus rien", gui(w) == nil and pillKeys(w) == "")
end

-- Sans Decal UI_Icon_Sleep : le signe de repli zZz.
do
	CLOCK.t = 1000000
	local w = newWorld({ boosts = true })
	w.Pills.Start()
	w.ws:SetAttribute("GuardsSleepEndsAt", CLOCK.t + 60)
	local p = pill(w, "Boost_SleepGuards")
	check("BoostPillsAll allumé partout (PROD) : pastille", p ~= nil)
	check("sans icône livrée : signe « zZz »", p and p:FindFirstChild("Icon") == nil and p:FindFirstChild("Glyph").Text == "zZz")
end

-- Decal UI_Icon_SpeedBoost (L-871, Clément 14/12 : la basket rouge, plus UI_Icon_Event_Speed) livré : il passe devant l'image de secours.
do
	CLOCK.t = 1000000
	local w = newWorld({ boostsdev = true, isDev = true, decals = { UI_Icon_SpeedBoost = SPEED_DECAL } })
	w.Pills.Start()
	w.me:SetAttribute("SpeedX2Until", CLOCK.t + 1800)
	check("×2 Speed : Decal UI_Icon_SpeedBoost de Clément", iconOf(pill(w, "Boost_SpeedX2")) == SPEED_DECAL, iconOf(pill(w, "Boost_SpeedX2")))
end

---------------------------------------------------------------- coupé : aucune pastille de boost
for _, case in {
	{ label = "BoostPillsAll et Dev coupés", opts = { isDev = true } },
	{ label = "PROD (IsDev faux, BoostPillsAll faux)", opts = { boostsdev = true, isDev = false } },
	{ label = "pastilles d'événements seules (BoostPillsAll coupé)", opts = { v4dev = true, isDev = true }, events = true },
} do
	CLOCK.t = 1000000
	local w = newWorld(case.opts)
	w.Pills.Start()
	check(case.label .. " : BoostsOn() faux", w.Pills.BoostsOn() == false)
	w.ws:SetAttribute("GuardsSleepEndsAt", CLOCK.t + 60)
	w.me:SetAttribute("PersonalLuck", 3)
	w.me:SetAttribute("PersonalLuckEndsAt", CLOCK.t + 1800)
	w.me:SetAttribute("GiftLuck", 2)
	w.me:SetAttribute("GiftLuckEndsAt", CLOCK.t + 1800)
	w.me:SetAttribute("CashX2Until", CLOCK.t + 1800)
	w.me:SetAttribute("SpeedX2Until", CLOCK.t + 1800)
	if case.events then
		abuse(w, "Luck", 2, 6)
		check(case.label .. " : seule la pastille d'admin abuse, aucun boost acheté", pillKeys(w) == "Abuse_Luck", pillKeys(w))
	else
		check(case.label .. " : aucun écran", gui(w) == nil and pillKeys(w) == "")
	end
end

---------------------------------------------------------------- les deux allumés : événements puis boosts achetés
do
	CLOCK.t = 1000000
	local w = newWorld({ v4dev = true, boostsdev = true, isDev = true })
	w.Pills.Start()
	w.me:SetAttribute("CashX2Until", CLOCK.t + 1800)
	abuse(w, "Cash", 3, 10)
	check("les deux : admin abuse puis boost acheté", pillKeys(w) == "Abuse_Cash,Boost_CashX2", pillKeys(w))
	check("les deux : un ruban par boost", hasRibbon(w, "×2 CASH 30 MIN") and hasRibbon(w, "×3 CASH 10 MIN"), table.concat(ribbonTexts(w), "|"))
end

---------------------------------------------------------------- fin de L-851 (EventPillsV4Finish)
do
	CLOCK.t = 1000000
	local w = newWorld({ v4dev = true, finishdev = true, isDev = true, decals = { UI_Icon_SpeedBoost = SPEED_DECAL }, f2r = { Pill_Abuse_Glass = "rbxassetid://9200000001", Pill_Live_ItemRain = "" } })
	w.Pills.Start()
	abuse(w, "Speed", 2, 5)
	abuse(w, "Glass", 2, 5)
	abuse(w, "Trucks", 2, 5)
	check("fin L-851 : SPEED = Decal UI_Icon_SpeedBoost", iconOf(pill(w, "Abuse_Speed")) == SPEED_DECAL, iconOf(pill(w, "Abuse_Speed")))
	check("fin L-851 : WEAK GLASS = Icon de Pill_Abuse_Glass (écran converti)", iconOf(pill(w, "Abuse_Glass")) == "rbxassetid://9200000001", iconOf(pill(w, "Abuse_Glass")))
	check("fin L-851 : TRUCKS sans icône livrée = signe d'avant 🚚", pill(w, "Abuse_Trucks"):FindFirstChild("Icon") == nil and pill(w, "Abuse_Trucks"):FindFirstChild("Glyph").Text == "🚚")
	check("fin L-851 : PC aux tailles du téléphone (pastilles 6,2 % de haut, ruban 22)", gui(w):FindFirstChild("Pills").Size.sy == 0.062 and gui(w):FindFirstChild("Ribbon"):FindFirstChild("Ribbon_Abuse_Speed").TextSize == 22)
	check("fin L-851 : bulle en 16 sur PC", pill(w, "Abuse_Speed"):FindFirstChild("Bubble"):FindFirstChild("BubbleName").TextSize == 16)
	w.ws:SetAttribute("LiveEventEndsAt", CLOCK.t + 600)
	w.ws:SetAttribute("LiveEvent", "ItemRain")
	check("fin L-851 : ITEM RAIN, image vide dans l'écran converti = signe d'avant 🎁", pill(w, "Live_ItemRain") and pill(w, "Live_ItemRain"):FindFirstChild("Glyph").Text == "🎁")
	w.ws:SetAttribute("LiveEvent", "TrainingWeekend")
	check("fin L-851 : week-end SPEED = la même icône que SPEED", iconOf(pill(w, "Live_TrainingWeekend")) == SPEED_DECAL)
end
do
	CLOCK.t = 1000000
	local w = newWorld({ v4dev = true, finishdev = true, isDev = true })
	w.Pills.Start()
	abuse(w, "Speed", 2, 5)
	check("fin L-851 sans Decal : SPEED = la basket UI_Icon_SpeedBoost (L-871)", iconOf(pill(w, "Abuse_Speed")) == BASKET, iconOf(pill(w, "Abuse_Speed")))
end
for _, case in {
	{ label = "EventPillsV4Finish coupé", opts = { v4dev = true, isDev = true, decals = { UI_Icon_SpeedBoost = SPEED_DECAL } } },
	{ label = "PROD (FinishDev allumé, IsDev faux, V4 allumé)", opts = { v4 = true, finishdev = true, isDev = false, decals = { UI_Icon_SpeedBoost = SPEED_DECAL } } },
} do
	CLOCK.t = 1000000
	local w = newWorld(case.opts)
	w.Pills.Start()
	abuse(w, "Speed", 2, 5)
	local p = pill(w, "Abuse_Speed")
	check(case.label .. " : SPEED garde son signe ⚡ (comme avant)", p and p:FindFirstChild("Icon") == nil and p:FindFirstChild("Glyph").Text == "⚡")
	check(case.label .. " : PC comme avant (pastilles 11 %, ruban 40, bulle 22)", gui(w):FindFirstChild("Pills").Size.sy == 0.11 and gui(w):FindFirstChild("Ribbon"):FindFirstChild("Ribbon_Abuse_Speed").TextSize == 40 and p:FindFirstChild("Bubble"):FindFirstChild("BubbleName").TextSize == 22)
end

print(`banc pastilles : {checks} vérification(s), {fails} échec(s)`)
