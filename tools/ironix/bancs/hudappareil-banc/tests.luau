--!nocheck
-- Banc hudappareil : scénarios (voir run.sh). SOURCES, POSE (script de Clément), ARBRE (relevé de Studio) et PASSE sont posés
-- par run.sh. Attendus en littéraux (note du 22/12, L-980).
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

---------------------------------------------------------------- valeurs Roblox
local KIND = {}
local function typed(kind, meta)
	meta = meta or {}
	KIND[meta] = kind
	return meta
end
typeof = function(v)
	local meta = type(v) == "table" and getmetatable(v)
	return meta and KIND[meta] or type(v)
end
local UDIM = typed("UDim", {})
UDIM.__eq = function(a, b) return a.Scale == b.Scale and a.Offset == b.Offset end
UDim = { new = function(s, o) return setmetatable({ Scale = s or 0, Offset = o or 0 }, UDIM) end }
local V2 = typed("Vector2", {})
V2.__eq = function(a, b) return a.X == b.X and a.Y == b.Y end
Vector2 = setmetatable({ new = function(x, y) return setmetatable({ X = x or 0, Y = y or 0 }, V2) end },
	{ __index = function(_, k) if k == "zero" then return Vector2.new(0, 0) elseif k == "one" then return Vector2.new(1, 1) end return nil end })
local U2 = typed("UDim2", {})
U2.__eq = function(a, b) return a.X == b.X and a.Y == b.Y end
U2.__tostring = function(u) return `\{{u.X.Scale}, {u.X.Offset}\}, \{{u.Y.Scale}, {u.Y.Offset}\}` end
UDim2 = {}
function UDim2.new(a, b, c, d) return setmetatable({ X = UDim.new(a, b), Y = UDim.new(c, d) }, U2) end
function UDim2.fromOffset(x, y) return UDim2.new(0, x, 0, y) end
function UDim2.fromScale(x, y) return UDim2.new(x, 0, y, 0) end
U2.__add = function(a, b)
	return UDim2.new(a.X.Scale + b.X.Scale, a.X.Offset + b.X.Offset, a.Y.Scale + b.Y.Scale, a.Y.Offset + b.Y.Offset)
end
local function loose(kind)
	return setmetatable({ kind = kind }, { __index = function() return function() return { kind = kind } end end })
end
Vector3, NumberRange, CFrame, Rect, Font, BrickColor = loose("Vector3"), loose("NumberRange"), loose("CFrame"), loose("Rect"), loose("Font"), loose("BrickColor")
TweenInfo = { new = function() return { kind = "TweenInfo" } end }
Color3 = setmetatable({}, { __index = function() return function() return { R = 0, G = 0, B = 0 } end end })
ColorSequenceKeypoint, NumberSequenceKeypoint = { new = function() return {} end }, { new = function() return {} end }
ColorSequence, NumberSequence = { new = function() return {} end }, { new = function() return {} end }
local ITEM = typed("EnumItem", { __tostring = function(e) return e.Full end })
Enum = setmetatable({}, { __index = function(enums, k)
	local kind = setmetatable({}, { __index = function(items, v)
		local item = setmetatable({ Name = v, Full = `Enum.{k}.{v}`, Value = 0 }, ITEM)
		rawset(items, v, item)
		return item
	end })
	rawset(enums, k, kind)
	return kind
end })

local loops = {}
task = {
	spawn = function(fn, ...)
		local co = if type(fn) == "thread" then fn else coroutine.create(fn)
		local ok, err = coroutine.resume(co, ...)
		assert(ok, err)
		if coroutine.status(co) == "suspended" then
			table.insert(loops, co)
		end
		return co
	end,
	defer = function(fn, ...) fn(...) end,
	delay = function() end,
	cancel = function() end,
	wait = function() coroutine.yield() return 0 end,
}
warnings = {}
warn = function(text) table.insert(warnings, tostring(text)) end

local function signal()
	local fns = {}
	return {
		Connect = function(_, fn)
			table.insert(fns, fn)
			return { Disconnect = function()
				local i = table.find(fns, fn)
				if i then table.remove(fns, i) end
			end, Connected = true }
		end,
		Fire = function(_, ...)
			for _, fn in table.clone(fns) do
				fn(...)
			end
		end,
	}
end

---------------------------------------------------------------- largeur des textes : mesurée dans Studio (TextService, 20 px, police du HUD)
local WIDTH20 = {
	["Night in 4m 28s"] = 147, ["Night in 7:42"] = 118, ["NIGHT FALLS IN 30s"] = 183, ["Dawn in 1:42"] = 119,
	["$999.9B"] = 75, ["999.9M"] = 67, ["+$999.9M/s"] = 105, ["+$1.2K/s"] = 75, ["$11.1B"] = 51,
}
local function textWidth(text, size)
	return (WIDTH20[text] or #text * 10.6) / 20 * size -- 10,6 px par signe à 20 px : le plus large des textes mesurés
end

---------------------------------------------------------------- faux arbre d'instances, avec de vrais signaux de propriété
local GUI = { Frame = true, TextLabel = true, TextButton = true, ImageLabel = true, ImageButton = true, ScrollingFrame = true, CanvasGroup = true, ViewportFrame = true }
local BUTTON = { TextButton = true, ImageButton = true }
local proto = {}
local mt = typed("Instance", {})
mt.__index = function(self, k)
	if k == "Parent" then return rawget(self, "__parent") end
	if proto[k] ~= nil then return proto[k] end
	local value = rawget(self, "__props")[k]
	if value ~= nil then return value end
	if k == "TextBounds" then return Vector2.new(textWidth(self.Text, self.TextSize), self.TextSize) end
	for _, kid in rawget(self, "__kids") do
		if kid.Name == k then return kid end
	end
	return nil
end
mt.__newindex = function(self, k, v)
	if k == "Parent" then
		proto.SetParent(self, v)
		return
	end
	local old = self.__props[k]
	self.__props[k] = v
	if old ~= v then
		self:GetPropertyChangedSignal(k):Fire()
		if k == "Text" or k == "TextSize" or k == "TextScaled" then
			self:GetPropertyChangedSignal("TextBounds"):Fire()
		end
	end
end
local function new(class, props, parent)
	local self = setmetatable({ ClassName = class, __props = { Name = class }, __kids = {}, __attrs = {}, __signals = {} }, mt)
	local p = self.__props
	p.AncestryChanged, p.ChildAdded, p.DescendantAdded, p.ChildRemoved, p.Destroying = signal(), signal(), signal(), signal(), signal()
	if GUI[class] then
		p.Visible, p.LayoutOrder, p.InputBegan, p.MouseEnter, p.MouseLeave = true, 0, signal(), signal(), signal()
		p.Position, p.Size, p.AnchorPoint = UDim2.new(), UDim2.new(), Vector2.new()
	end
	if BUTTON[class] then
		p.Activated, p.MouseButton1Down, p.MouseButton1Up = signal(), signal(), signal()
	end
	if class == "UIPadding" then
		p.PaddingTop, p.PaddingBottom, p.PaddingLeft, p.PaddingRight = UDim.new(), UDim.new(), UDim.new(), UDim.new()
	elseif class == "UIScale" then
		p.Scale = 1
	end
	for k, v in props or {} do p[k] = v end
	if parent then self.Parent = parent end
	return self
end
function proto:SetParent(parent)
	assert(parent == nil or not rawget(self, "__dead"), "The Parent property of " .. self.Name .. " is locked")
	local old = rawget(self, "__parent")
	if old then table.remove(old.__kids, table.find(old.__kids, self)) end
	rawset(self, "__parent", parent)
	if parent then
		table.insert(parent.__kids, self)
		parent.ChildAdded:Fire(self)
	end
	self.AncestryChanged:Fire(self, parent)
end
function proto:IsA(class)
	return self.ClassName == class or class == "Instance" or ((class == "GuiObject" or class == "GuiBase2d") and GUI[self.ClassName] == true)
		or (class == "GuiButton" and BUTTON[self.ClassName] == true) or ((class == "LayerCollector" or class == "GuiBase2d") and self.ClassName == "ScreenGui")
end
function proto:GetChildren() return table.clone(self.__kids) end
function proto:GetDescendants()
	local out = {}
	local function walk(n)
		for _, k in n.__kids do
			table.insert(out, k)
			walk(k)
		end
	end
	walk(self)
	return out
end
local function first(list, ok)
	for _, k in list do
		if ok(k) then return k end
	end
	return nil
end
function proto:FindFirstChild(name, recursive)
	-- en largeur, comme Roblox : un enfant direct passe avant un petit-enfant
	return first(self.__kids, function(k) return k.Name == name end)
		or (if recursive then first(self:GetDescendants(), function(k) return k.Name == name end) else nil)
end
function proto:WaitForChild(name) return assert(self:FindFirstChild(name), "WaitForChild " .. name) end
function proto:FindFirstChildOfClass(class) return first(self.__kids, function(k) return k.ClassName == class end) end
function proto:FindFirstChildWhichIsA(class, recursive)
	return first(if recursive then self:GetDescendants() else self.__kids, function(k) return k:IsA(class) end)
end
function proto:FindFirstAncestorWhichIsA(class)
	local p = self.Parent
	while p and not p:IsA(class) do p = p.Parent end
	return p
end
proto.FindFirstAncestorOfClass = proto.FindFirstAncestorWhichIsA
function proto:IsDescendantOf(other)
	local p = self.Parent
	while p do
		if p == other then return true end
		p = p.Parent
	end
	return false
end
function proto:GetAttribute(name) return self.__attrs[name] end
function proto:GetAttributes() return table.clone(self.__attrs) end
function proto:SetAttribute(name, value)
	self.__attrs[name] = value
	self:GetPropertyChangedSignal("@" .. name):Fire()
end
function proto:GetAttributeChangedSignal(name) return self:GetPropertyChangedSignal("@" .. name) end
function proto:GetPropertyChangedSignal(name)
	local s = self.__signals[name]
	if s == nil then
		s = signal()
		self.__signals[name] = s
	end
	return s
end
function proto:Destroy() -- comme Roblox : tout ce qu'il contient est détruit aussi, et un détruit n'a plus jamais de parent
	for _, kid in self:GetChildren() do kid:Destroy() end
	self.Parent = nil
	rawset(self, "__dead", true)
end
function proto:Clone()
	local props = {}
	for k, v in self.__props do
		if not (type(v) == "table" and v.Connect) then props[k] = v end
	end
	local copy = new(self.ClassName, props)
	for k, v in self.__attrs do copy.__attrs[k] = v end
	for _, kid in self.__kids do kid:Clone().Parent = copy end
	return copy
end
Instance = { new = function(class) return new(class) end }

---------------------------------------------------------------- l'arbre de Clément
local function value(v)
	local d = v[2]
	if v[1] == "UDim2" then return UDim2.new(d[1], d[2], d[3], d[4]) elseif v[1] == "Vector2" then return Vector2.new(d[1], d[2]) end
	return d
end
local MESURES = {}
local function starterGui()
	local root, nodes = new("StarterGui"), {}
	for i, d in ARBRE do
		local props = {}
		for k, v in d do
			if k == "Position" or k == "Size" then
				props[k] = UDim2.new(v[1], v[2], v[3], v[4])
			elseif k == "AnchorPoint" or k == "MinSize" or k == "MaxSize" then
				props[k] = Vector2.new(if v[1] < 0 then math.huge else v[1], if v[2] < 0 then math.huge else v[2])
			elseif string.sub(k, 1, 7) == "Padding" then
				props[k] = UDim.new(v[1], v[2])
			elseif k == "HorizontalAlignment" or k == "VerticalAlignment" or k == "TextXAlignment" then
				props[k] = Enum[k][v]
			elseif k ~= "abs" and k ~= "parent" and k ~= "attrs" and k ~= "ClassName" then
				props[k] = v
			end
		end
		local node = new(d.ClassName, props)
		for k, v in d.attrs or {} do node.__attrs[k] = value(v) end
		node.Parent = if d.parent == 0 then root else nodes[d.parent]
		nodes[i] = node
		if d.abs then MESURES[node] = d.abs end
	end
	return root
end

-- 24/12 (L-1025, DEV v2932) : CashRow.Content de Clément contient la liste, l'icône, l'argent et « +$/s ».
local function poserContent(starter)
	local row = starter:FindFirstChild("CashRow", true)
	local kids = row:GetChildren()
	local content = new("Frame", { Name = "Content", Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5) }, row)
	for _, kid in kids do kid.Parent = content end
end

-- Le vrai script de pose de Clément, sur ce StarterGui, essai coupé ; compteurs à `bas` px du bord : 31 (22/12) ou 5 (24/12).
local function poser(starter, bas)
	local source, n = string.gsub(POSE, "local DRY_RUN = true", "local DRY_RUN = false")
	assert(n == 1, "DRY_RUN introuvable dans la pose")
	source, n = string.gsub(source, "UDim2%.new%(0%.2, %-20, 1, %-%d+%)", `UDim2.new(0.2, -20, 1, -{bas})`)
	assert(n == 1, "PhonePosition des compteurs introuvable dans la pose")
	local storage = new("ServerStorage")
	local services = { StarterGui = starter, ServerStorage = storage,
		ChangeHistoryService = { TryBeginRecording = function() return "id" end, FinishRecording = function() end } }
	local fn = assert(loadstring(source, "=pose"))
	setfenv(fn, setmetatable({ print = function() end, warn = function(t) error("pose : " .. t) end,
		game = { PlaceId = 131580149465482, GetService = function(_, name) return assert(services[name], name) end } }, { __index = getfenv(0) }))
	return fn()
end

---------------------------------------------------------------- mise en page (règles de Roblox, vérifiées sur les mesures de Studio)
local function layout(screen, area)
	local rects = {}
	local function sizeOf(node, box, k)
		local s = node.Size
		local bx, by = box.w, box.h
		if node.SizeConstraint == "RelativeXX" then by = box.w elseif node.SizeConstraint == "RelativeYY" then bx = box.h end
		local scale = node:FindFirstChildOfClass("UIScale")
		local own = if scale then scale.Scale else 1
		local w, h = (s.X.Scale * bx + s.X.Offset * k) * own, (s.Y.Scale * by + s.Y.Offset * k) * own
		local ratio, limit = node:FindFirstChildOfClass("UIAspectRatioConstraint"), node:FindFirstChildOfClass("UISizeConstraint")
		if ratio then
			assert(ratio.AspectType == "FitWithinMaxSize", ratio.AspectType)
			if w / h > ratio.AspectRatio then w = h * ratio.AspectRatio else h = w / ratio.AspectRatio end
		end
		if limit then
			w = math.clamp(w, limit.MinSize.X * k * own, math.max(limit.MaxSize.X * k * own, limit.MinSize.X * k * own))
			h = math.clamp(h, limit.MinSize.Y * k * own, math.max(limit.MaxSize.Y * k * own, limit.MinSize.Y * k * own))
		end
		return w, h, k * own
	end
	local place
	local function inside(node, rect, k)
		local pad = node:FindFirstChildOfClass("UIPadding")
		local box = { x = rect.x, y = rect.y, w = rect.w, h = rect.h }
		if pad then
			local l, r = pad.PaddingLeft.Scale * rect.w + pad.PaddingLeft.Offset * k, pad.PaddingRight.Scale * rect.w + pad.PaddingRight.Offset * k
			local t, b = pad.PaddingTop.Scale * rect.h + pad.PaddingTop.Offset * k, pad.PaddingBottom.Scale * rect.h + pad.PaddingBottom.Offset * k
			box = { x = rect.x + l, y = rect.y + t, w = rect.w - l - r, h = rect.h - t - b }
		end
		rect.box = box
		local list = node:FindFirstChildOfClass("UIListLayout")
		if list == nil then
			for _, kid in node:GetChildren() do
				if GUI[kid.ClassName] then place(kid, box, k) end
			end
			return
		end
		local flat = list.FillDirection == "Horizontal"
		local gap = list.Padding.Scale * (if flat then box.w else box.h) + list.Padding.Offset * k
		local kids, total = {}, 0
		for i, kid in node:GetChildren() do
			if GUI[kid.ClassName] and kid.Visible then
				local w, h = sizeOf(kid, box, k)
				table.insert(kids, { node = kid, w = w, h = h, order = kid.LayoutOrder or 0, i = i })
				total += (if flat then w else h) + (if #kids > 1 then gap else 0)
			end
		end
		table.sort(kids, function(a, b) return if a.order ~= b.order then a.order < b.order else a.i < b.i end)
		local H = { Left = 0, Center = 0.5, Right = 1 }
		local V = { Top = 0, Center = 0.5, Bottom = 1 }
		local hx, vy = H[list.HorizontalAlignment.Name], V[list.VerticalAlignment.Name]
		local at = if flat then box.x + (box.w - total) * hx else box.y + (box.h - total) * vy
		for _, kid in kids do
			local x = if flat then at else box.x + (box.w - kid.w) * hx
			local y = if flat then box.y + (box.h - kid.h) * vy else at
			at += (if flat then kid.w else kid.h) + gap
			place(kid.node, box, k, { x = x, y = y })
		end
	end
	place = function(node, box, k, forced)
		local w, h, own = sizeOf(node, box, k)
		local p, a = node.Position, node.AnchorPoint
		local rect = { x = box.x + p.X.Scale * box.w + p.X.Offset * k - a.X * w, y = box.y + p.Y.Scale * box.h + p.Y.Offset * k - a.Y * h, w = w, h = h }
		if forced then rect.x, rect.y = forced.x, forced.y end
		rects[node] = rect
		inside(node, rect, own)
	end
	inside(screen, { x = area.x, y = area.y, w = area.w, h = area.h }, 1)
	return rects
end

local function textRect(label, rect)
	local box = rect.box
	local size = if label.TextScaled then math.min(box.h, box.w / textWidth(label.Text, 1)) else label.TextSize
	local w = textWidth(label.Text, size)
	local align = label.TextXAlignment.Name
	local x = if align == "Left" then box.x elseif align == "Right" then box.x + box.w - w else box.x + (box.w - w) / 2
	return { x = x, y = box.y + (box.h - size) / 2, w = w, h = size }
end

---------------------------------------------------------------- appareils (px ; bords non sûrs : encoche et barre du bas ; barre de Roblox 58 px)
local APPAREILS = {
	{ nom = "petit téléphone 667 × 375", w = 667, h = 375, gauche = 0, droite = 0, bas = 0, doigt = true, kind = "Phone" },
	{ nom = "téléphone 844 × 390", w = 844, h = 390, gauche = 47, droite = 47, bas = 21, doigt = true, kind = "Phone" },
	{ nom = "tablette 1180 × 820", w = 1180, h = 820, gauche = 0, droite = 0, bas = 20, doigt = true, kind = "Tablet" },
	{ nom = "PC 1920 × 1080", w = 1920, h = 1080, gauche = 0, droite = 0, bas = 0, doigt = false, kind = "Pc" },
	{ nom = "console 1920 × 1080", w = 1920, h = 1080, gauche = 0, droite = 0, bas = 0, doigt = false, console = true, kind = "Console" },
}
local BARRE = 58

---------------------------------------------------------------- monde : vrais HudController, HotbarController, UI/HudDevice et Shared
local VRAI_MOTION = "client/Controllers/UI/Motion.luau"
local function world(app, options)
	local BARRE = options.barre or BARRE -- 23/12 : console sans barre de Roblox
	table.clear(loops)
	table.clear(warnings)
	local starter = starterGui()
	if not options.sansContent then poserContent(starter) end
	if options.pose then poser(starter, if options.pose == true then 5 else options.pose) end
	local replicated = new("Folder", { Name = "ReplicatedStorage" })
	local shared = new("Folder", { Name = "Shared" }, replicated)
	local controllers = new("Folder", { Name = "Controllers" })
	local ui = new("Folder", { Name = "UI" }, controllers)
	for path in SOURCES do
		local root, rest = shared, string.match(path, "^shared/(.*)%.luau$")
		if rest == nil then root, rest = controllers, string.match(path, "^client/Controllers/(.*)%.luau$") end
		if path ~= VRAI_MOTION and not (options.sansModule and path == "client/Controllers/UI/HudDevice.luau") then
			local node, parts = root, string.split(rest, "/")
			for i, part in parts do
				node = node:FindFirstChild(part) or new(if i == #parts then "ModuleScript" else "Folder", { Name = part }, node)
			end
			rawset(node, "__source", path)
		end
	end
	local function fake(name, parent, api) rawset(new("ModuleScript", { Name = name }, parent), "__value", api) end
	fake("Motion", ui, setmetatable({ Roll = function(label, _, v, write) label.Text = write(v) end }, { __index = function() return function() end end }))
	local listeners = {}
	fake("InventoryController", controllers, setmetatable({
		GetInventory = function() return { Items = {} } end,
		GetTools = function() return {} end,
		GetState = function() return { Loaded = true } end,
		OnChanged = function(fn) table.insert(listeners, fn) return function() end end,
	}, { __index = function() return function() end end }))

	local player = new("Player", { Name = "Joueur", UserId = 1, CharacterAdded = signal() })
	-- Les nombres de l'image validée, ou les plus larges du format court ($999.9B, 999.9M…).
	for name, v in if options.larges then { Cash = 999.9e9, Income = 999.9e6, ShownSpeed = 999.9e6, Damage = 999.9e6 }
		else { Cash = 11.1e9, Income = 1200, ShownSpeed = 5.2e6, Damage = 1400 } do player:SetAttribute(name, v) end
	local playerGui = new("PlayerGui", { Name = "PlayerGui" }, player)
	local uis = new("UserInputService", { TouchEnabled = app.doigt == true, KeyboardEnabled = app.doigt ~= true and app.console ~= true,
		MouseEnabled = false, GamepadEnabled = false, InputBegan = signal(), InputEnded = signal(), InputChanged = signal() })
	uis.__props.GetLastInputType = function() return Enum.UserInputType.None end
	local full = { Min = Vector2.new(-app.gauche, -BARRE), Max = Vector2.new(app.w - app.gauche, app.h - BARRE), Width = app.w, Height = app.h }
	local guiService = new("GuiService")
	guiService.__props.IsTenFootInterface = function() return app.console == true end
	guiService.__props.GetInsetArea = function(_, insets) assert(insets == Enum.ScreenInsets.None) return full end
	local core = { calls = 0, enabled = true, broken = options.panne or 0 }
	starter.__props.SetCoreGuiEnabled = function(_, kind, on)
		if kind ~= Enum.CoreGuiType.PlayerList then return end
		core.calls += 1
		if core.calls <= core.broken then error("CoreGui pas prêt") end
		core.enabled = on
	end
	starter.__props.GetCoreGuiEnabled = function() return core.enabled end
	local workspace = new("Workspace", { Name = "Workspace" })
	workspace.CurrentCamera = new("Camera", { ViewportSize = Vector2.new(app.w, app.h) }, workspace)
	local now = 1000
	workspace.__props.GetServerTimeNow = function() return now end
	local function nuit(phase, seconds)
		workspace:SetAttribute("NightPhaseEndsAt", now + seconds)
		workspace:SetAttribute("NightFallsAt", now + seconds)
		workspace:SetAttribute("NightPhase", phase)
	end
	nuit("Day", 462)
	local heartbeat = signal()
	local runService = { IsStudio = function() return options.studio == true end, IsRunning = function() return false end, IsClient = function() return true end,
		IsServer = function() return false end, Heartbeat = heartbeat, RenderStepped = signal(), Stepped = signal(), PreRender = signal() }
	local generic = setmetatable({}, { __index = function() return function() return false end end })
	local services = { ReplicatedStorage = replicated, RunService = runService, Workspace = workspace, UserInputService = uis,
		Players = { LocalPlayer = player }, GuiService = guiService, StarterGui = starter, SoundService = new("SoundService"),
		-- section 7 : glissement joué d'un coup
		TweenService = { Create = function(_, object, _, goal)
			local done = signal()
			return { Completed = done, Cancel = function() end, Play = function()
				for k, v in goal do object[k] = v end
				done:Fire(Enum.PlaybackState.Completed)
			end }
		end } }
	local fakeGame = { GameId = 10774974820, PlaceId = 0, PrivateServerOwnerId = 0, CreatorId = 0 }
	function fakeGame:GetService(name) return services[name] or generic end
	local cache = {}
	local function req(n)
		if rawget(n, "__value") ~= nil then return rawget(n, "__value") end
		local path = assert(rawget(n, "__source"), "pas un module : " .. tostring(n.Name))
		if cache[path] ~= nil then return cache[path] end
		local src = SOURCES[path]
		if path == "shared/Config/Features.luau" then
			for _, name in options.coupe or {} do
				for _, key in { name, name .. "Dev" } do
					local out, count = string.gsub(src, "\n\t" .. key .. " = true,", "\n\t" .. key .. " = false,")
					assert(count == 1, key .. " introuvable")
					src = out
				end
			end
		end
		local fn = assert(loadstring(src, "=" .. path))
		setfenv(fn, setmetatable({ script = n, game = fakeGame, workspace = workspace, require = req }, { __index = getfenv(0) }))
		cache[path] = fn()
		return cache[path]
	end

	-- StarterGui est copié dans PlayerGui ; un écran neuf mesure 0 tant qu'il n'a pas été dessiné.
	local screens = {}
	local function copier(name)
		local copy = starter:FindFirstChild(name):Clone()
		copy.AbsoluteSize = Vector2.new(0, 0)
		copy.AbsolutePosition = Vector2.new(0, if copy.IgnoreGuiInset then -BARRE else 0)
		screens[name] = copy
		copy.Parent = playerGui
	end
	local function dessiner()
		for _, gui in screens do
			local top = if gui.IgnoreGuiInset then 0 else BARRE
			gui.AbsoluteSize = Vector2.new(app.w - app.gauche - app.droite, app.h - app.bas - top)
		end
	end
	local order = if options.barreDabord then { "HotbarController", "HudController" } else { "HudController", "HotbarController" }
	copier("UI_HUD")
	copier("UI_Hotbar")
	copier("UI_TreadmillAd")
	if options.dejaDessine then dessiner() end
	for _, name in order do req(controllers:FindFirstChild(name)).Start() end
	-- TreadmillAdController.placeForPc (hors tactile) : la carte passe dans F2R_RailPC, à PcPosition et PcSize.
	if not app.doigt then
		local ad = screens.UI_TreadmillAd
		local card = ad:FindFirstChild("AdCard", true)
		card.Parent = ad.F2R_RailPC
		card.Position, card.Size = card:GetAttribute("PcPosition"), card:GetAttribute("PcSize")
	end
	dessiner()
	heartbeat:Fire(0.1)

	local W = { Hud = screens.UI_HUD, Bar = screens.UI_Hotbar.Bar, Ad = screens.UI_TreadmillAd, UIS = uis, Core = core, App = app, Nuit = nuit,
		Camera = workspace.CurrentCamera, Inventaire = function() for _, fn in listeners do fn() end end }
	-- Section 7 : la barre de zone (vrai TreadmillGoalController), joueur sur le tapis ; taille du modèle v8 relevée le 23/12.
	W.PlayerGui = playerGui
	W.Recree = function() -- écran détruit puis recopié de StarterGui
		screens.UI_HUD:Destroy()
		copier("UI_HUD")
		dessiner()
		heartbeat:Fire(0.1)
		W.Hud = screens.UI_HUD
	end
	W.Tv = function() -- vrai TvPositionController, comme le Loader (Init)
		playerGui.DescendantAdded = signal()
		req(controllers:FindFirstChild("TvPositionController")).Init()
	end
	W.Arrive = function(gui) -- Roblox : DescendantAdded pour l'écran et tout ce qu'il contient
		playerGui.DescendantAdded:Fire(gui)
		for _, object in gui:GetDescendants() do playerGui.DescendantAdded:Fire(object) end
	end
	W.Motion = function() -- le vrai, à côté du faux des contrôleurs
		local module = new("ModuleScript", { Name = "VraiMotion" }, ui)
		rawset(module, "__source", VRAI_MOTION)
		return req(module)
	end
	W.Marge = function() return req(ui:FindFirstChild("HudDevice")).TvMargin() end
	W.Gui = guiService
	W.BarreDeZone = function()
		local goal = new("BillboardGui", { Name = "BB_TreadmillGoal", Size = UDim2.fromOffset(352, 107) }, new("Folder", { Name = "Assets" }, replicated))
		new("Frame", { Name = "Panel", Visible = true, Position = UDim2.new(0, 0, 0, 0), Size = UDim2.fromScale(1, 1), AnchorPoint = Vector2.new(0, 0) }, goal)
		new("TextLabel", { Name = "Current", Text = "", Visible = false, Position = UDim2.new(0, 0, 0, 0), Size = UDim2.fromScale(0, 0), AnchorPoint = Vector2.new(0, 0) }, goal:FindFirstChild("Panel"))
		player:SetAttribute("TrainingMachine", "Treadmill")
		req(controllers:FindFirstChild("TreadmillGoalController")).Refresh()
		return screens.UI_HUD:FindFirstChild("NextZoneGoal")
	end
	W.Pas = function()
		heartbeat:Fire(0.1)
		for _, co in table.clone(loops) do
			if coroutine.status(co) == "suspended" then assert(coroutine.resume(co)) end
		end
	end
	-- Rectangles en px de l'écran entier.
	W.Mesure = function()
		local all = {}
		for _, gui in screens do
			local top = if gui.IgnoreGuiInset then 0 else BARRE
			for node, rect in layout(gui, { x = app.gauche, y = top, w = gui.AbsoluteSize.X, h = gui.AbsoluteSize.Y }) do all[node] = rect end
		end
		return all
	end
	-- Toutes les valeurs de place et de taille, en texte (nom complet = valeur).
	W.Photo = function()
		local lines = {}
		local function walk(node, path)
			for _, k in { "Position", "Size", "AnchorPoint", "MinSize", "AspectRatio", "Padding", "PaddingTop", "PaddingBottom", "PaddingLeft", "PaddingRight", "TextSize", "TextScaled", "TextWrapped", "TextXAlignment", "Visible" } do
				local v = node.__props[k]
				if v ~= nil then
					local t = if typeof(v) == "Vector2" then `{v.X}, {v.Y}` elseif typeof(v) == "UDim" then `{v.Scale}, {v.Offset}` else tostring(v)
					table.insert(lines, `{path}.{k} = {t}`)
				end
			end
			for i, kid in node:GetChildren() do walk(kid, `{path}/{kid.Name}#{i}`) end
		end
		for _, name in { "UI_HUD", "UI_Hotbar", "UI_TreadmillAd" } do walk(screens[name], name) end
		return lines
	end
	return W
end

local function differences(a, b)
	local out, seen = {}, {}
	for _, line in b do seen[line] = true end
	for _, line in a do
		if not seen[line] then table.insert(out, line) end
	end
	if #a ~= #b then table.insert(out, `{#a} lignes contre {#b}`) end
	return out
end

---------------------------------------------------------------- recouvrements
-- Ce que le joueur voit en même temps, pire cas : offre ×2 Speed et carte de pub montrées, quatre bonus, DROP, et (au doigt) les commandes de Roblox : bouton de saut ; joystick au téléphone (cercles de l'image de Clément).
local function dans(node, name) return assert(node:FindFirstChild(name, true), name) end
local function elements(W, bonus)
	local hud, bar, app = W.Hud, W.Bar, W.App
	local touch = app.doigt
	local rail = hud:FindFirstChild(if touch then "RightRailTouch" else "RightRail")
	local shown = { rail.SpeedBoostButton, hud.DropButton }
	for i, pill in { "FriendBoost", "VipBoost", "CashBoost", "TrainingBoost" } do hud.BottomLeft.BottomRow[pill].Visible = i <= (bonus or 4) end
	for _, node in shown do node.Visible = true end
	local all, list = W.Mesure(), {}
	local function add(name, rect) table.insert(list, { name = name, rect = assert(rect, name) }) end
	local left = hud:FindFirstChild(if touch then "LeftRailTouch" else "LeftRail")
	for _, name in { "RobuxShopButton", "SkillTreeButton", "IndexButton" } do add(name, all[left[name]]) end
	for _, name in { "RewardsButton", "InviteButton", "SettingsButton" } do add(name, all[hud.TopLeftRow[name]]) end
	add("Display", all[rail.DisplayedButton])
	add("x2 Speed Robux", all[rail.SpeedBoostButton])
	list[#list].node = rail.SpeedBoostButton
	add("pub x2 Speed", all[W.Ad:FindFirstChild("AdCard", true)])
	add("DROP", all[hud.DropButton])
	for _, pill in { "FriendBoost", "VipBoost", "CashBoost", "TrainingBoost" } do
		if hud.BottomLeft.BottomRow[pill].Visible then add(pill, all[hud.BottomLeft.BottomRow[pill]]) end
	end
	local stats = hud.BottomLeft.StatsPanel
	add("icône force", all[stats.StrengthDamageRow.StrengthIcon])
	add("force", textRect(stats.StrengthDamageRow.Strength, all[stats.StrengthDamageRow.Strength]))
	add("icône vitesse", all[stats.SpeedRow.SpeedIcon])
	add("vitesse", textRect(stats.SpeedRow.Speed, all[stats.SpeedRow.Speed]))
	add("icône argent", all[dans(stats.CashRow, "CashIcon")])
	add("argent", textRect(dans(stats.CashRow, "Cash"), all[dans(stats.CashRow, "Cash")]))
	add("+$/s", textRect(dans(hud.BottomLeft, "Income"), all[dans(hud.BottomLeft, "Income")]))
	add("Night in", textRect(hud.NightCountdown, all[hud.NightCountdown]))
	add("lune", all[hud.NightCountdown.MoonIcon])
	for _, cell in bar:GetChildren() do
		if BUTTON[cell.ClassName] and cell.Visible then add(`case {cell.Name}`, all[cell]) end
	end
	local bottom, right = app.h - app.bas, app.w - app.droite
	if touch then
		local size = if app.kind == "Phone" then 70 else 120
		local x, y = if app.kind == "Phone" then right - 95 else right - 170, if app.kind == "Phone" then bottom - 90 else bottom - 210
		add("saut", { x = x, y = y, w = size, h = size })
		if app.kind == "Phone" then add("joystick", { x = app.gauche + 30, y = bottom - 91, w = 72, h = 72 }) end
	end
	add("boutons de Roblox", { x = app.gauche, y = 0, w = 120, h = BARRE })
	return list, all
end
local function overlaps(list, tolerance) -- 1 px au plus : arrondi au pixel
	tolerance = tolerance or 1
	local out = {}
	for i, a in list do
		for j = i + 1, #list do
			local b = list[j]
			local x = math.min(a.rect.x + a.rect.w, b.rect.x + b.rect.w) - math.max(a.rect.x, b.rect.x)
			local y = math.min(a.rect.y + a.rect.h, b.rect.y + b.rect.h) - math.max(a.rect.y, b.rect.y)
			if x > tolerance and y > tolerance then table.insert(out, string.format("%s / %s (%.1f × %.1f px)", a.name, b.name, x, y)) end
		end
	end
	return out
end
local function near(a, b) return math.abs(a - b) < 0.6 end

---------------------------------------------------------------- 1. la mise en page du banc est celle de Studio
do
	local starter = starterGui()
	local seen, off = 0, {}
	for _, screen in starter:GetChildren() do
		local abs = MESURES[screen]
		for node, rect in layout(screen, { x = 0, y = 0, w = abs[3], h = abs[4] }) do
			local m, visible, p = MESURES[node], true, node
			while p ~= screen do -- un élément caché dans une liste garde une vieille mesure
				visible = visible and p.Visible
				p = p.Parent
			end
			if visible then
				seen += 1
				if math.abs(rect.x - m[1]) > 1.6 or math.abs(rect.y - m[2]) > 1.6 or math.abs(rect.w - m[3]) > 1.6 or math.abs(rect.h - m[4]) > 1.6 then
					table.insert(off, string.format("%s %.0f,%.0f,%.0f,%.0f contre %d,%d,%d,%d", node.Parent.Name .. "." .. node.Name, rect.x, rect.y, rect.w, rect.h, m[1], m[2], m[3], m[4]))
				end
			end
		end
	end
	check(seen >= 100 and #off == 0, `mise en page : {seen} éléments à la place mesurée dans Studio ({#off} écarts : {table.concat(off, " ; ")})`)
end

---------------------------------------------------------------- 2. sans la pose, ou coupé : comme avant
for _, app in APPAREILS do
	local avant = world(app, { sansModule = true }).Photo()
	local sans = differences(world(app, {}).Photo(), avant)
	check(#sans == 0, `{app.nom}, sans la pose : HUD identique à aujourd'hui ({table.concat(sans, " ; ")})`)
	for _, bas in { 31, 5 } do
		local avantPose = world(app, { pose = bas, sansModule = true }).Photo()
		local coupe = differences(world(app, { pose = bas, coupe = { "HudPerDevice" } }).Photo(), avantPose)
		check(#coupe == 0, `{app.nom}, pose à {bas} px et interrupteur coupé : comme le code d'avant ({table.concat(coupe, " ; ")})`)
	end
end

---------------------------------------------------------------- 3. avec la pose : aucun recouvrement, et les valeurs de la note
-- 24/12 : compteurs à 31 px du bas (22/12), et à 5 px (dernière version validée) : « +$/s » à droite des bonus, DROP au-dessus.
-- Texte « +$1.2K/s » à 31 px : bord gauche, haut, hauteur, relevés avec le code du 22/12 (UIPadding), avant ce changement.
local REVENU_31 = { [667] = { 210.1, 299.5, 10.6 }, [844] = { 282.6, 293.5, 10.6 }, [1180] = { 390.7, 683.8, 20.1 } }
for _, essai in { { 31, false }, { 31, true }, { 5, false }, { 5, true }, { 31, false, true }, { 5, false, true } } do
	local bas, barreDabord, sansContent = essai[1], essai[2], essai[3]
	for _, app in APPAREILS do
		local W = world(app, { pose = bas, barreDabord = barreDabord, sansContent = sansContent })
		local list, all = elements(W)
		local found = overlaps(list)
		if DETAIL and not barreDabord and not sansContent then
			for _, e in list do print(string.format("  %s, %d px | %s : x %.0f à %.0f, y %.0f à %.0f", app.nom, bas, e.name, e.rect.x, e.rect.x + e.rect.w, e.rect.y, e.rect.y + e.rect.h)) end
		end
		local tag = `{app.nom}, {bas} px` .. (if barreDabord then " (barre branchée avant le HUD)" else "") .. (if sansContent then " (sans CashRow.Content)" else "")
		check(#found == 0, `{tag} : {#list} éléments, aucun n'en recouvre un autre ({table.concat(found, " ; ")})`)
		local hud, bar = W.Hud, W.Bar
		local night, counters = hud.NightCountdown, hud.BottomLeft
		local w, h = app.w - app.gauche - app.droite, app.h - app.bas - BARRE
		if app.doigt then
			-- point 1
			local drop = hud.DropButton
			check(counters.Position == UDim2.new(0.2, -20, 1, -bas), `{tag} : compteurs à leur PhonePosition`)
			-- point 2
			local label = dans(counters, "Income")
			local income, speed, cash = textRect(label, all[label]), all[counters.StatsPanel.SpeedRow], all[counters.StatsPanel.CashRow]
			local want = REVENU_31[app.w]
			if bas == 31 then
				check(drop.Position == UDim2.new(0.5, 40, 0.934, -35), `{tag} : DROP à sa PhonePosition`)
				check(near(income.x, want[1]) and near(income.y, want[2]) and near(income.h, want[3]), string.format("%s : « +$/s » à la place du 22/12 (%.1f, %.1f, haut de %.1f px)", tag, income.x, income.y, income.h))
				check(income.y >= speed.y - 1 and income.y + income.h <= cash.y + 1, `{tag} : « +$/s » dans la ligne de la vitesse`)
			else
				for bonus = 4, 0, -1 do
					local seen, rects = elements(W, bonus)
					local covered = overlaps(seen)
					check(#covered == 0, `{tag}, {bonus} bonus : aucun recouvrement ({table.concat(covered, " ; ")})`)
					local row = counters.BottomRow
					local last = if bonus > 0 then rects[row[({ "FriendBoost", "VipBoost", "CashBoost", "TrainingBoost" })[bonus]]] else nil
					local pill, text = rects[row], textRect(label, rects[label])
					local left = if last then last.x + last.w + 6 else pill.x
					check(near(text.x, left) and near(text.y + text.h / 2, pill.y + pill.h / 2), string.format("%s, %d bonus : « +$/s » %s, au milieu de la ligne (x %.1f)", tag, bonus, if last then "6 px à droite du dernier" else "au début de la ligne", text.x))
					check(near(text.h, want[3]), string.format("%s, %d bonus : « +$/s » de la même taille qu'à 31 px (%.1f px)", tag, bonus, text.h))
					local d = rects[drop]
					check(pill.y - d.y - d.h >= 5 and pill.y - d.y - d.h <= 8 and drop.Position.X == UDim.new(0.5, 40), string.format("%s, %d bonus : DROP juste au-dessus des bonus (%.1f px), même largeur d'écran", tag, bonus, pill.y - d.y - d.h))
				end
				list, all = elements(W)
			end
			check(all[drop].w >= 44 and all[drop].h >= 44, `{tag} : DROP d'au moins 44 px`)
			-- le « + » de l'argent (44 px au doigt) déborde de son icône : entier à l'écran, sur rien d'autre qui se touche
			local plus = all[dans(counters, "CashPlusButton")]
			check(plus.w >= 44 and plus.h >= 44 and plus.y + plus.h <= app.h + 0.5, `{tag} : bouton + de l'argent de 44 px, entier à l'écran`)
			for _, e in list do
				if string.sub(e.name, 1, 4) == "case" or e.name == "joystick" or e.name == "DROP" then
					check(#overlaps({ { name = "+", rect = plus }, e }) == 0, `{tag} : bouton + de l'argent, pas sur {e.name}`)
				end
			end
		else
			local label = dans(counters, "Income")
			check(label.Parent.Name == (if sansContent then "CashRow" else "Content") and label.Size == UDim2.new(0.25, 0, 0.4, 0) and counters:FindFirstChild("IncomeSlot", true) == nil, `{tag} : « +$/s » pas touché hors tactile`)
		end
		local cells = {}
		for _, cell in bar:GetChildren() do
			if BUTTON[cell.ClassName] and cell.Visible then table.insert(cells, all[cell]) end
		end
		table.sort(cells, function(a, b) return a.x < b.x end)
		if app.kind == "Phone" then
			-- point 3
			check(#cells == 5 and near(cells[1].w, 44) and near(cells[1].h, 44) and near(cells[5].w, 44), `{tag} : 5 cases de 44 px (vu {#cells}, {cells[1].w})`)
			check(near(cells[2].x - cells[1].x, 46) and near(cells[5].x - cells[4].x, 46), `{tag} : 2 px entre deux cases`)
			-- point 4
			local rect, text, moon = all[night], textRect(night, all[night]), all[night.MoonIcon]
			check(near(rect.w, 120) and near(rect.h, 24) and near(rect.x + rect.w, app.gauche + w - 6) and near(rect.y + rect.h, BARRE + h + 6), `{tag} : « Night in » 120 × 24 à (1, -6, 1, 6)`)
			check(night.TextSize == 13 and night.TextScaled == false and night.TextWrapped == false and near(rect.box.w, 120), `{tag} : texte de 13 px fixe, sans retour à la ligne ni marge`)
			for _, phase in { { "Day", 462, "Night in 7:42" }, { "Warning", 30, "NIGHT FALLS IN 30s" }, { "Night", 102, "Dawn in 1:42" } } do
				W.Nuit(phase[1], phase[2])
				W.Pas()
				all = W.Mesure()
				text, moon = textRect(night, all[night]), all[night.MoonIcon]
				check(night.Text == phase[3] and near(moon.w, 12) and near(moon.h, 12) and near(moon.x + 12, text.x - 3), `{tag} : « {phase[3]} », lune de 12 px juste à gauche du texte`)
				check(text.y >= 0 and text.y + text.h <= app.h + 1 and moon.y + 12 <= app.h + 1, `{tag} : « {phase[3]} » entier à l'écran`)
				check(#overlaps((elements(W))) == 0, `{tag} : « {phase[3]} » ne recouvre rien`)
			end
		else
			check(night.TextScaled == true and night.Position == UDim2.new(1, if app.console then -96 else -8, 1, if app.console then -54 else -4), `{tag} : « Night in » garde sa taille ({night.Position})`)
			check(bar.UIListLayout.Padding == UDim.new(0, 10), `{tag} : barre d'objets pas touchée`)
		end
		if app.console then
			-- L-980 : 96 px à gauche et à droite, 54 px en haut et en bas
			for _, e in list do
				local r = e.rect
				if e.name == "x2 Speed Robux" then -- le dessin (réduit par la pose), pas la zone de toucher
					local a, z = math.huge, -math.huge
					for _, kid in e.node:GetChildren() do
						if GUI[kid.ClassName] and kid.Visible then a, z = math.min(a, all[kid].x), math.max(z, all[kid].x + all[kid].w) end
					end
					check(a >= 95.4 and z <= 1824.6, string.format("%s : dessin de x2 Speed dans les marges télé (x %.0f à %.0f)", tag, a, z))
				elseif e.name ~= "boutons de Roblox" then
					check(r.x >= 95.4 and r.x + r.w <= 1824.6 and r.y >= 53.4 and r.y + r.h <= 1026.6, string.format("%s : %s dans les marges télé (x %.0f à %.0f, y %.0f à %.0f)", tag, e.name, r.x, r.x + r.w, r.y, r.y + r.h))
				end
			end
		end
	end
end

-- Les nombres les plus larges. Limite connue, signalée à Clément : sur la tablette, « $999.9B » touche la première case (1,4 px).
for _, bas in { 31, 5 } do
	for _, app in APPAREILS do
		local found = overlaps((elements(world(app, { pose = bas, larges = true }))), if app.kind == "Tablet" then 1.5 else 1)
		check(#found == 0, `{app.nom}, {bas} px, nombres les plus larges : aucun recouvrement ({table.concat(found, " ; ")})`)
	end
end

-- 24/12 : « +$/s » et DROP à 5 px sur d'autres tailles d'écran (bords non sûrs compris), nombres larges.
for _, d in { { 568, 320, 0, 0, "Phone" }, { 640, 360, 0, 0, "Phone" }, { 740, 360, 0, 0, "Phone" }, { 932, 430, 59, 21, "Phone" }, { 1024, 600, 0, 0, "Tablet" }, { 1024, 768, 0, 0, "Tablet" }, { 1366, 1024, 0, 20, "Tablet" } } do
	local app = { nom = `{d[1]} × {d[2]}`, w = d[1], h = d[2], gauche = d[3], droite = d[3], bas = d[4], doigt = true, kind = d[5] }
	for _, larges in { false, true } do
		local W = world(app, { pose = 5, larges = larges })
		local found = {}
		for _, text in overlaps((elements(W))) do
			if string.find(text, "+$/s", 1, true) or string.find(text, "DROP", 1, true) then table.insert(found, text) end
		end
		check(#found == 0, `{app.nom}, 5 px{if larges then ", nombres larges" else ""} : ni « +$/s » ni DROP ne recouvrent rien ({table.concat(found, " ; ")})`)
	end
end

-- 24/12 (L-1025) : « +$/s » saute (Displayed.PlaceMoment.IncomePop, de 1,15 à 1) avec le vrai Motion : le milieu du texte ne bouge pas.
for _, bas in { 31, 5 } do
	for i = 1, 3 do
		local W = world(APPAREILS[i], { pose = bas })
		local label = dans(W.Hud, "Income")
		label.BackgroundTransparency, label.TextYAlignment, label.AutomaticSize = 1, Enum.TextYAlignment.Center, Enum.AutomaticSize.None -- place DEV
		local function milieu()
			local all = W.Mesure()
			for node, rect in all do
				if node.ClassName ~= "ScreenGui" then node.AbsoluteSize, node.AbsolutePosition = Vector2.new(rect.w, rect.h), Vector2.new(rect.x, rect.y) end
			end
			local text = textRect(label, all[label])
			label.TextBounds = Vector2.new(text.w, text.h)
			return text.x + text.w / 2, text.y + text.h / 2, text.h
		end
		local x, y, h = milieu()
		local scale = new("UIScale", {}, label)
		local Motion = W.Motion()
		Motion.Center(label, scale)
		scale.Scale = 1.15
		local x2, y2, h2 = milieu()
		check(near(h2, 1.15 * h) and near(x, x2) and near(y, y2), string.format("%s, %d px : « +$/s » grossit depuis son centre (%.1f, %.1f contre %.1f, %.1f)", APPAREILS[i].nom, bas, x2, y2, x, y))
		scale:Destroy()
		Motion.Uncenter(label, scale)
		local x3, y3 = milieu()
		check(near(x, x3) and near(y, y3), `{APPAREILS[i].nom}, {bas} px : « +$/s » revient à sa place`)
	end
end

-- Clément monte DROP plus haut que la ligne des bonus : sa place tient. Écran détruit puis recopié : mêmes places, aucune erreur.
do
	local W = world(APPAREILS[2], { pose = 5 })
	local before = W.Photo()
	W.Recree()
	local changed = differences(W.Photo(), before)
	for _, text in warnings do
		if string.find(text, "HudDevice", 1, true) then table.insert(changed, text) end
	end
	check(#changed == 0, `écran détruit puis recopié : mêmes places, aucune erreur ({table.concat(changed, " ; ")})`)
	W.Hud.DropButton:SetAttribute("PhonePosition", UDim2.new(0.5, 40, 0.5, 0))
	W.UIS.KeyboardEnabled = true
	W.UIS.KeyboardEnabled = false
	check(W.Hud.DropButton.Position == UDim2.new(0.5, 40, 0.5, 0), "DROP posé plus haut par Clément : sa place tient")
end

-- Écran déjà dessiné, HUD branché en dernier : ni changement de taille ni barre ne viendront corriger les places ensuite.
for i = 1, 2 do
	for _, bas in { 31, 5 } do
		local W = world(APPAREILS[i], { pose = bas, dejaDessine = true, barreDabord = true })
		check(W.Hud.NightCountdown.Position == UDim2.new(1, -6, 1, 6) and #overlaps((elements(W))) == 0, `{APPAREILS[i].nom}, {bas} px, écran déjà dessiné au branchement : « Night in » à sa place, aucun recouvrement`)
	end
end

---------------------------------------------------------------- 4. le banc mord : la pose sans le code recouvre au téléphone
for i = 1, 2 do
	local found = overlaps((elements(world(APPAREILS[i], { pose = true, coupe = { "HudPerDevice" } }))))
	check(#found > 0, `{APPAREILS[i].nom} : la pose sans le code recouvre ({#found} : {found[1]})`)
end

---------------------------------------------------------------- 5. l'appareil change en route
do
	local tablette = APPAREILS[3]
	local W = world(APPAREILS[2], { pose = true })
	W.UIS.KeyboardEnabled = true
	W.Pas()
	local night, bar, income, drop = W.Hud.NightCountdown, W.Bar, dans(W.Hud, "Income"), W.Hud.DropButton
	local ok = W.Hud.BottomLeft.Position == UDim2.new(0.0198, 0, 0.9726, 0) and night.Position == UDim2.new(1, -8, 1, -4) and night.TextScaled == true
		and income.Parent.Name == "Content" and income.Size == UDim2.new(0.25, 0, 0.4, 0) and income.Position == UDim2.new(0, 0, 0, 0)
		and W.Hud:FindFirstChild("IncomeSlot", true) == nil and drop.Position == UDim2.new(0.5, 0, 1, -113) and near(night.UIPadding.PaddingTop.Scale, 0.23333) and bar.UIListLayout.Padding == UDim.new(0, 10)
	check(ok, "clavier branché sur un téléphone : toutes les places de Clément reviennent")
	local wrong = 0
	for _, cell in bar:GetChildren() do
		if BUTTON[cell.ClassName] and cell.TouchMin.MinSize ~= Vector2.new(46, 46) then wrong += 1 end
	end
	check(wrong == 0, `clavier branché : chaque case reprend 46 px au moins, copies comprises ({wrong} restées)`)
	W.UIS.KeyboardEnabled = false
	W.Pas()
	W.Inventaire()
	local again = 0
	for _, cell in bar:GetChildren() do
		if BUTTON[cell.ClassName] and cell.TouchMin.MinSize ~= Vector2.new(44, 44) then again += 1 end
	end
	check(again == 0 and night.TextSize == 13 and W.Hud.BottomLeft.Position == UDim2.new(0.2, -20, 1, -5) and income.Parent.Name == "IncomeSlot", "clavier retiré : les places du téléphone reviennent")
	check(#overlaps((elements(W))) == 0, "clavier branché puis retiré : toujours aucun recouvrement")
	-- la caméra dit 1 × 1 avant sa première image : la tablette n'est pas un téléphone pour autant
	local T = world(tablette, { pose = true })
	T.Camera.ViewportSize = Vector2.new(1, 1)
	T.Camera.ViewportSize = Vector2.new(1180, 820)
	check(T.Hud.NightCountdown.TextScaled == true and T.Bar.UIListLayout.Padding == UDim.new(0, 10), "tablette : taille d'écran connue après coup, tailles de tablette")
end

---------------------------------------------------------------- 6. liste des joueurs (point 7)
do
	local W = world(APPAREILS[4], {})
	check(W.Core.enabled == false and W.Core.calls == 1, "liste des joueurs cachée au démarrage, pose faite ou non")
	W = world(APPAREILS[4], { panne = 3 })
	check(W.Core.enabled == true, "SetCoreGuiEnabled échoue au démarrage : rien de cassé")
	for _ = 1, 3 do W.Pas() end
	check(W.Core.enabled == false and W.Core.calls == 4, `trois échecs, puis cachée au 4e essai (vu {W.Core.calls})`)
	W.Pas()
	check(W.Core.calls == 4, "cachée : plus aucun essai")
	W = world(APPAREILS[4], { coupe = { "HidePlayerList" }, pose = true })
	W.Pas()
	check(W.Core.enabled == true and W.Core.calls == 0, "HidePlayerList coupé : la liste de Roblox reste comme avant")
end

---------------------------------------------------------------- 7. barre de zone v8 (L-1016), sur le tapis : ne recouvre rien
if SOURCES["client/Controllers/TreadmillGoalController.luau"] then
	local ecrans = table.clone(APPAREILS)
	table.insert(ecrans, { nom = "PC 1366 × 768", w = 1366, h = 768, gauche = 0, droite = 0, bas = 0, doigt = false, kind = "Pc" })
	table.insert(ecrans, { nom = "PC 1280 × 720", w = 1280, h = 720, gauche = 0, droite = 0, bas = 0, doigt = false, kind = "Pc" })
	-- largeur, haut (px de l'écran entier) : 352 px × l'échelle de l'appareil ; 8 px du haut, 62 sur console
	local attendu = { Phone = { 352, 8 }, Tablet = { 422.4, 8 }, Pc = { 552.64, 8 }, Console = { 447.04, 62 } }
	for _, app in ecrans do
		local W = world(app, { pose = true, larges = true })
		local bar = W.BarreDeZone()
		local list, all = elements(W)
		local rect, want = all[bar], attendu[app.kind]
		check(bar.Visible and near(rect.w, want[1]) and near(rect.y, want[2]), string.format("%s : barre de zone de %.0f px, à %.0f px du haut", app.nom, rect.w, rect.y))
		check(rect.x >= app.gauche and rect.x + rect.w <= app.w - app.droite and rect.y + rect.h < app.h * 0.32, string.format("%s : barre entière, dans le tiers haut (bas à %.0f px)", app.nom, rect.y + rect.h))
		local found = {}
		for _, e in list do
			local x = math.min(rect.x + rect.w, e.rect.x + e.rect.w) - math.max(rect.x, e.rect.x)
			local y = math.min(rect.y + rect.h, e.rect.y + e.rect.h) - math.max(rect.y, e.rect.y)
			if x > 1 and y > 1 then table.insert(found, string.format("%s (%.0f × %.0f px)", e.name, x, y)) end
		end
		check(#found == 0, `{app.nom} : la barre de zone ne recouvre rien ({table.concat(found, " ; ")})`)
	end
end

---------------------------------------------------------------- 8. console (Cantin 23/12, L-980) : 96 px à gauche et à droite, 54 en haut et en bas
do
	local W = world(APPAREILS[5], { pose = true, barre = 0 })
	local bar = W.BarreDeZone()
	local rect = W.Mesure()[bar]
	check(near(rect.y, 54), string.format("console sans barre de Roblox : objectif de zone à 54 px du haut (%.0f)", rect.y))
	for _, studio in { true, false } do
		local W2 = world(APPAREILS[4], { pose = true, studio = studio })
		W2.Gui.ViewportDisplaySize = Enum.DisplaySize.Large
		check(near(W2.Marge().Y, if studio then 54 else 0), `grand écran, {if studio then "Studio (Device Simulator) : comme une console" else "vrai PC branché à une télé : comme un PC"}`)
	end
	for i, app in APPAREILS do
		local margin = world(app, { pose = true }).Marge()
		check(near(margin.X, if i == 5 then 96 else 0) and near(margin.Y, if i == 5 then 54 else 0), `{app.nom} : HudDevice.TvMargin ({margin.X}, {margin.Y})`)
	end
	local off = world(APPAREILS[5], { pose = true, coupe = { "GamepadSupport" } }).Marge()
	check(off.X == 0 and off.Y == 0, "GamepadSupport coupé : aucune marge")
end

---------------------------------------------------------------- 9. TvPosition de Clément (L-980), vrai TvPositionController
if SOURCES["client/Controllers/TvPositionController.luau"] then
	local REST, TV = UDim2.new(1, -20, 0.5, 16), UDim2.new(1, -100, 0.5, 16)
	local function ecran(W, nom, element, tv)
		local gui = new("ScreenGui", { Name = nom })
		local dock = new("Frame", { Name = element, Position = REST, Size = UDim2.new(0.32, 0, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5) }, gui)
		if tv ~= nil then dock:SetAttribute("TvPosition", tv) end
		return gui, dock
	end
	for i, app in APPAREILS do
		local W = world(app, { pose = true })
		local gui, dock = ecran(W, "UI_Displayed", "Dock", TV)
		gui.Parent = W.PlayerGui
		W.Tv()
		local late, lateDock = ecran(W, "UI_SkillTree", "CloseButton", TV)
		late.Parent = W.PlayerGui
		W.Arrive(late)
		check(dock.Position == (if i == 5 then TV else REST) and lateDock.Position == (if i == 5 then TV else REST), `{app.nom} : TvPosition {if i == 5 then "appliquée, écran déjà là ou arrivé après" else "ignorée"}`)
		check((dock:GetAttribute("TvPosition") == nil) == (i == 5), `{app.nom} : attribut {if i == 5 then "retiré de la copie" else "intact"}`)
	end
	do
		local W = world(APPAREILS[5], { pose = true, coupe = { "GamepadSupport" } })
		local gui, dock = ecran(W, "UI_Displayed", "Dock", TV)
		gui.Parent = W.PlayerGui
		W.Tv()
		check(dock.Position == REST, "GamepadSupport coupé, console : rien ne bouge")
	end
	do -- attribut mal formé ou absent ; copie d'un écran ; écran plus grand
		local W = world(APPAREILS[5], { pose = true })
		W.Tv()
		for _, bad in { "100", 5, Vector2.new(0, 48), true } do
			local gui, dock = ecran(W, "UI_TheftAlert", "Banner", bad)
			gui.Parent = W.PlayerGui
			check(pcall(W.Arrive, gui) and dock.Position == REST, `attribut mal formé ({typeof(bad)}) : la place de Clément`)
		end
		local plain, plainDock = ecran(W, "UI_TheftAlert", "Banner", nil)
		plain.Parent = W.PlayerGui
		W.Arrive(plain)
		check(plainDock.Position == REST, "attribut absent : la place de Clément")
		-- Les éléments que le code place déjà : la règle du code seule (HudDevice, HudMenuController).
		local hud = W.Hud
		for _, name in { "TopLeftRow", "BottomLeft", "NightCountdown", "DropButton" } do
			local object = hud:FindFirstChild(name)
			local before = object.Position
			object:SetAttribute("TvPosition", UDim2.new(0.5, 0, 0.5, 0))
			W.Arrive(hud)
			check(object.Position == before, `UI_HUD.{name} : placé par le code, TvPosition ignorée`)
		end
	end
	do -- 3840 × 2160 : le décalage double, la part de Position ne double pas ; copie d'une copie : une seule fois
		local W = world({ nom = "4K", w = 3840, h = 2160, gauche = 0, droite = 0, bas = 0, doigt = false, console = true, kind = "Console" }, { pose = true })
		W.Tv()
		local gui, dock = ecran(W, "UI_EventPills_F2R", "Pills", TV)
		gui.Parent = W.PlayerGui
		W.Arrive(gui)
		check(dock.Position == UDim2.new(1, -180, 0.5, 16), `console 4K : décalage de 80 px doublé ({tostring(dock.Position)})`)
		local copy = gui:Clone()
		copy.Parent = W.PlayerGui
		W.Arrive(copy)
		check(copy:FindFirstChild("Pills").Position == UDim2.new(1, -180, 0.5, 16), "copie de l'écran : pas décalée une seconde fois")
	end
end

print(`{checks} vérification(s), {fails} échec(s)`)
