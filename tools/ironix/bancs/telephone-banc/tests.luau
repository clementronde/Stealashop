--!nocheck
-- Banc telephone (Cantin 17/12 tard : « sur le téléphone, dès qu'on clique sur un item dans la barre du bas, la barre passe de
-- 7 items à 5 pour aucune raison ») : vrai Controllers/HotbarController (et vrais Shared : HotbarLayout, InventoryState,
-- Config, LiveFeatures, Contract/Find…) dans un faux arbre d'instances (harnais du banc alertclic). InventoryController et
-- UI/Motion sont des faux (pas testés ici). SOURCES est posé par run.sh. Attentes en littéraux : Bar de Clément porte
-- SlotCount = 6 et TouchSlotCount = 4 (relevé de la place DEV du 17/12), plus InventoryButton = 7 ou 5 cases montrées.
-- Symptôme : l'appareil passe de « PC » à « téléphone » (TouchEnabled / KeyboardEnabled) après le premier dessin de la barre ;
-- la barre garde 6 cases jusqu'au prochain changement d'inventaire (le clic sur un objet), puis tombe à 4.
-- Mondes PROD, DEV, TEST, DEV avec HotbarPhoneFixDev coupé, PROD avec HotbarPhoneFix allumé : allumé, la barre suit
-- l'appareil au tour suivant de sa boucle (0,25 s) sans clic ; coupé, exactement comme avant (6 jusqu'au clic).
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

local PROD_GAME = 0
local DEV_GAME = 10774974820
local TEST_GAME = 10778712931

---------------------------------------------------------------- valeurs Roblox (assez pour les modules lus)
local function loose(kind)
	return setmetatable({ kind = kind }, { __index = function() return function() return { kind = kind } end end })
end
Vector3, UDim, NumberRange, CFrame, Rect, Font = loose("Vector3"), loose("UDim"), loose("NumberRange"), loose("CFrame"), loose("Rect"), loose("Font")
TweenInfo = { new = function() return { kind = "TweenInfo" } end }
Vector2 = setmetatable({ new = function(x, y) return { X = x or 0, Y = y or 0 } end }, { __index = function() return function() return { X = 0, Y = 0 } end end })
Color3 = setmetatable({ new = function(r, g, b) return { R = r or 0, G = g or 0, B = b or 0 } end },
	{ __index = function() return function() return { R = 0, G = 0, B = 0 } end end })
UDim2 = setmetatable({}, { __index = function() return function() return { kind = "UDim2" } end end })
ColorSequenceKeypoint = { new = function(t, c) return { t = t, c = c } end }
NumberSequenceKeypoint = { new = function(t, v) return { t = t, v = v } end }
ColorSequence = { new = function(a) return { kind = "ColorSequence", keys = a } end }
NumberSequence = { new = function(a) return { kind = "NumberSequence", keys = a } end }
Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end })

-- task : spawn dans une coroutine ; wait la suspend (la boucle de la barre est relancée à la main : un « tour » de 0,25 s).
local loops = {}
task = {
	spawn = function(fn, ...)
		local co = coroutine.create(fn)
		local ok, err = coroutine.resume(co, ...)
		if coroutine.status(co) == "suspended" then
			table.insert(loops, co)
		end
		return co
	end,
	defer = function(fn, ...) fn(...) end,
	delay = function() end,
	wait = function() coroutine.yield() return 0 end,
}

local function signal()
	local fns = {}
	return {
		Connect = function(_, fn)
			table.insert(fns, fn)
			return { Disconnect = function() end, Connected = true }
		end,
		Fire = function(_, ...)
			for _, fn in table.clone(fns) do
				fn(...)
			end
		end,
	}
end

---------------------------------------------------------------- faux arbre d'instances
local GUI = { Frame = true, TextLabel = true, TextButton = true, ImageLabel = true, ImageButton = true, ScrollingFrame = true, CanvasGroup = true }
local BUTTON = { TextButton = true, ImageButton = true }
local proto = {}
local mt = { __index = function(self, k)
	if k == "Parent" then
		return rawget(self, "__parent")
	end
	if proto[k] ~= nil then
		return proto[k]
	end
	for _, kid in rawget(self, "__kids") do
		if kid.Name == k then
			return kid
		end
	end
	return nil
end, __newindex = function(self, k, v)
	if k == "Parent" then
		proto.SetParent(self, v)
	else
		rawset(self, k, v)
	end
end }
local function new(class, props, parent)
	local self = setmetatable({ ClassName = class, Name = class, __kids = {}, __attrs = {}, __attrSignals = {} }, mt)
	self.AncestryChanged = signal()
	self.ChildAdded = signal()
	if GUI[class] then
		self.Visible = true
		self.InputBegan = signal()
		self.AbsoluteSize = { X = 50, Y = 50 }
		self.AbsolutePosition = { X = 0, Y = 0 }
	end
	if BUTTON[class] then
		self.Activated = signal()
		self.MouseButton1Down = signal()
	end
	if class == "ScreenGui" then
		self.Enabled = true
	end
	for k, v in props or {} do
		self[k] = v
	end
	if parent then
		self.Parent = parent
	end
	return self
end
function proto:SetParent(parent)
	local old = rawget(self, "__parent")
	if old then
		for i, kid in old.__kids do
			if kid == self then
				table.remove(old.__kids, i)
				break
			end
		end
	end
	rawset(self, "__parent", parent)
	if parent then
		table.insert(parent.__kids, self)
		parent.ChildAdded:Fire(self)
	end
	self.AncestryChanged:Fire(self, parent)
end
function proto:IsA(class)
	return self.ClassName == class or class == "Instance" or (class == "GuiObject" and GUI[self.ClassName] == true)
		or (class == "GuiButton" and BUTTON[self.ClassName] == true)
		or (class == "LuaSourceContainer" and self.ClassName == "ModuleScript")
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
function proto:FindFirstChild(name, recursive)
	for _, k in (if recursive then self:GetDescendants() else self.__kids) do
		if k.Name == name then
			return k
		end
	end
	return nil
end
function proto:WaitForChild(name) return assert(self:FindFirstChild(name), "WaitForChild " .. name) end
function proto:FindFirstChildOfClass(class)
	for _, k in self.__kids do
		if k.ClassName == class then
			return k
		end
	end
	return nil
end
function proto:FindFirstChildWhichIsA(class, recursive)
	for _, k in (if recursive then self:GetDescendants() else self.__kids) do
		if k:IsA(class) then
			return k
		end
	end
	return nil
end
function proto:FindFirstAncestorOfClass(class)
	local p = self.Parent
	while p do
		if p.ClassName == class then
			return p
		end
		p = p.Parent
	end
	return nil
end
function proto:FindFirstAncestorWhichIsA(class)
	local p = self.Parent
	while p do
		if p:IsA(class) then
			return p
		end
		p = p.Parent
	end
	return nil
end
function proto:IsDescendantOf(other)
	local p = self.Parent
	while p do
		if p == other then
			return true
		end
		p = p.Parent
	end
	return false
end
function proto:GetAttribute(name) return self.__attrs[name] end
function proto:GetAttributes() return table.clone(self.__attrs) end
function proto:SetAttribute(name, value)
	self.__attrs[name] = value
	local s = self.__attrSignals[name]
	if s then
		s:Fire()
	end
end
function proto:GetAttributeChangedSignal(name)
	local s = self.__attrSignals[name]
	if s == nil then
		s = signal()
		self.__attrSignals[name] = s
	end
	return s
end
function proto:GetPropertyChangedSignal() return signal() end
function proto:Destroy() self.Parent = nil end
function proto:Clone()
	local copy = new(self.ClassName)
	for k, v in self do
		if type(k) == "string" and string.sub(k, 1, 2) ~= "__" and type(v) ~= "table" then
			rawset(copy, k, v)
		end
	end
	for k, v in self.__attrs do
		copy.__attrs[k] = v
	end
	for _, kid in self.__kids do
		kid:Clone().Parent = copy
	end
	return copy
end
Instance = { new = function(class) return new(class) end }

---------------------------------------------------------------- faux InventoryController (seulement ce que la barre lit)
local function fakeInventory()
	local listeners = {}
	local api = {}
	function api.GetInventory() return { Items = {} } end
	function api.GetTools() return { Breaking = nil, Bat = nil, Held = nil } end
	function api.GetState() return { Loaded = true } end
	function api.OnChanged(fn)
		table.insert(listeners, fn)
		return function() end
	end
	function api.SetSlotKeys() end
	function api.SetCardDrag() end
	function api.ToggleBreakingTool() end
	function api.ToggleBat() end
	function api.PlaceItem() end
	function api.HoldItem() end
	function api.Changed() -- un changement d'inventaire : le clic sur un objet (l'objet arrive en main)
		for _, fn in listeners do
			fn()
		end
	end
	return api
end

---------------------------------------------------------------- monde : vrais modules dans le faux arbre
local function world(gameId, subs, startPhone)
	local replicated = new("Folder", { Name = "ReplicatedStorage" })
	local shared = new("Folder", { Name = "Shared" }, replicated)
	local controllers = new("Folder", { Name = "Controllers" })
	local ui = new("Folder", { Name = "UI" }, controllers)
	local function place(path)
		local root, rest
		if string.sub(path, 1, 7) == "shared/" then
			root, rest = shared, string.sub(path, 8)
		elseif string.sub(path, 1, 19) == "client/Controllers/" then
			root, rest = controllers, string.sub(path, 20)
		else
			return
		end
		rest = string.gsub(rest, "%.luau$", "")
		local node = root
		local parts = string.split(rest, "/")
		for i, part in parts do
			local found = node:FindFirstChild(part)
			if found == nil then
				found = new(if i == #parts then "ModuleScript" else "Folder", { Name = part }, node)
			end
			node = found
		end
		node.__source = path
	end
	for path in SOURCES do
		place(path)
	end
	-- Faux : InventoryController (API de la barre) et UI/Motion (animations, sans effet ici).
	local inventory = fakeInventory()
	new("ModuleScript", { Name = "InventoryController", __value = inventory }, controllers)
	new("ModuleScript", { Name = "Motion", __value = setmetatable({}, { __index = function() return function() end end }) }, ui)

	-- Joueur, PlayerGui et l'écran UI_Hotbar de Clément (Bar : SlotCount 6, TouchSlotCount 4, Template, InventoryButton).
	local player = new("Player", { Name = "Joueur", UserId = 1 })
	player.CharacterAdded = signal()
	local playerGui = new("PlayerGui", { Name = "PlayerGui" }, player)
	local gui = new("ScreenGui", { Name = "UI_Hotbar" }, playerGui)
	local bar = new("Frame", { Name = "Bar" }, gui)
	bar:SetAttribute("SlotCount", 6)
	bar:SetAttribute("TouchSlotCount", 4)
	new("UIListLayout", { Name = "UIListLayout" }, bar)
	new("TextButton", { Name = "Template", Visible = false }, bar)
	new("TextButton", { Name = "InventoryButton", LayoutOrder = 1000 }, bar)
	local players = { LocalPlayer = player }

	local uis = { TouchEnabled = startPhone, KeyboardEnabled = not startPhone, MouseEnabled = not startPhone, GamepadEnabled = false,
		InputBegan = signal(), InputEnded = signal(), InputChanged = signal() }
	function uis:GetPropertyChangedSignal() return signal() end
	function uis:GetLastInputType() return "UserInputType.None" end
	local runService = { IsStudio = function() return false end, IsRunning = function() return false end,
		IsClient = function() return true end, IsServer = function() return false end,
		Heartbeat = signal(), RenderStepped = signal(), Stepped = signal() }
	local workspace = new("Folder", { Name = "Workspace" })
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0, CreatorId = 0 }
	local generic = setmetatable({}, { __index = function() return function() return false end end })
	function fakeGame:GetService(name)
		if name == "ReplicatedStorage" then return replicated end
		if name == "RunService" then return runService end
		if name == "Workspace" then return workspace end
		if name == "UserInputService" then return uis end
		if name == "Players" then return players end
		return generic
	end
	local cache = {}
	local function req(n)
		if rawget(n, "__value") ~= nil then
			return n.__value
		end
		local path = assert(n.__source, "pas un module : " .. tostring(n.Name))
		if cache[path] ~= nil then return cache[path] end
		local src = assert(SOURCES[path], "source absente : " .. path)
		if path == "shared/Config/Features.luau" and subs then
			for _, p in subs do
				local out, count = string.gsub(src, p[1], p[2])
				assert(count == 1, p[1] .. " introuvable")
				src = out
			end
		end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({ script = n, game = fakeGame, workspace = workspace, task = task }, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	table.clear(loops)
	local hotbar = req(controllers.HotbarController)
	hotbar.Start()
	local myLoops = table.clone(loops)
	return {
		Features = req(shared.Config.Features),
		LiveFeatures = req(shared.LiveFeatures),
		Hotbar = hotbar,
		Inventory = inventory,
		UIS = uis,
		Bar = bar,
		-- Un tour de la boucle de la barre (TICK = 0,25 s).
		Tick = function()
			for _, co in myLoops do
				if coroutine.status(co) == "suspended" then
					local ok, err = coroutine.resume(co)
					assert(ok, err)
				end
			end
		end,
		Loops = #myLoops,
	}
end

-- Cases montrées dans Bar : copies visibles du Template (Slot_…) plus InventoryButton.
local function shown(bar)
	local n = 0
	for _, kid in bar:GetChildren() do
		if kid:IsA("GuiButton") and kid.Visible and (string.sub(kid.Name, 1, 5) == "Slot_" or kid.Name == "InventoryButton") then
			n += 1
		end
	end
	return n
end

---------------------------------------------------------------- fichier : interrupteur
local function sub(name, from, to)
	return { "\n\t" .. name .. " = " .. from .. ",", "\n\t" .. name .. " = " .. to .. "," }
end
do
	local W0 = world(PROD_GAME, nil, false)
	check(W0.Features.HotbarPhoneFix == true and W0.Features.HotbarPhoneFixDev == true, "fichier : HotbarPhoneFix = true (alignement du 17/12 tard ; avant : false), HotbarPhoneFixDev = true")
	check(W0.Loops >= 1, "la barre a sa boucle de 0,25 s (vu " .. W0.Loops .. ")")
end

---------------------------------------------------------------- mondes
local MONDES = {
	-- Alignement du 17/12 tard (copie d'avant : .avant-alignement) : HotbarPhoneFix = true dans le dépôt ; la PROD du fichier est allumée,
	-- les mondes coupés remettent eux-mêmes l'interrupteur à false, et …Dev seul n'allume que le jeu DEV.
	{ tag = "PROD (fichier)", game = PROD_GAME, subs = nil, on = true },
	{ tag = "PROD, HotbarPhoneFix coupé (…Dev seul)", game = PROD_GAME, subs = { sub("HotbarPhoneFix", "true", "false") }, on = false },
	{ tag = "DEV, HotbarPhoneFix coupé (…Dev seul)", game = DEV_GAME, subs = { sub("HotbarPhoneFix", "true", "false") }, on = true },
	{ tag = "DEV (fichier)", game = DEV_GAME, subs = nil, on = true },
	{ tag = "TEST (fichier)", game = TEST_GAME, subs = nil, on = true },
	{ tag = "DEV, HotbarPhoneFix et HotbarPhoneFixDev coupés", game = DEV_GAME, subs = { sub("HotbarPhoneFix", "true", "false"), sub("HotbarPhoneFixDev", "true", "false") }, on = false },
	{ tag = "PROD, HotbarPhoneFix allumé seul (…Dev coupé)", game = PROD_GAME, subs = { sub("HotbarPhoneFixDev", "true", "false") }, on = true },
}
for _, M in MONDES do
	local tag = M.tag .. (if M.on then ", allumé" else ", coupé")

	-- 1. Téléphone dès le départ : 4 cases + le sac = 5, avant comme après (rien ne change).
	local P = world(M.game, M.subs, true)
	check(P.Hotbar.GetState().Count == 4 and shown(P.Bar) == 5, `{tag} : téléphone dès le départ → 4 cases + sac = 5 (vu {P.Hotbar.GetState().Count} / {shown(P.Bar)})`)
	P.Tick()
	check(P.Hotbar.GetState().Count == 4 and shown(P.Bar) == 5, `{tag} : téléphone, un tour de boucle → toujours 5`)

	-- 2. PC : 6 cases + sac = 7, stables.
	local C = world(M.game, M.subs, false)
	check(C.Hotbar.GetState().Count == 6 and shown(C.Bar) == 7, `{tag} : PC → 6 cases + sac = 7 (vu {shown(C.Bar)})`)
	C.Tick()
	C.Tick()
	check(shown(C.Bar) == 7 and C.Hotbar.GetState().Phone == false, `{tag} : PC, deux tours de boucle → toujours 7`)

	-- 3. Le symptôme : premier dessin en « PC » (7), puis l'appareil se dit tactile sans clavier.
	local W = world(M.game, M.subs, false)
	check(shown(W.Bar) == 7, `{tag} : premier dessin avant que l'appareil soit connu → 7`)
	W.UIS.TouchEnabled = true
	W.UIS.KeyboardEnabled = false
	W.Tick()
	if M.on then
		check(W.Hotbar.GetState().Phone == true and W.Hotbar.GetState().Count == 4 and shown(W.Bar) == 5,
			`{tag} : appareil devenu téléphone, un tour de boucle (sans clic) → 5 tout de suite (vu {shown(W.Bar)})`)
	else
		check(W.Hotbar.GetState().Phone == false and shown(W.Bar) == 7,
			`{tag} : appareil devenu téléphone, un tour de boucle (sans clic) → 7 gardé, comme avant (vu {shown(W.Bar)})`)
	end
	-- Le clic sur un objet (changement d'inventaire) : 5 dans les deux cas, et plus aucun changement ensuite.
	W.Inventory.Changed()
	check(shown(W.Bar) == 5 and W.Hotbar.GetState().Count == 4, `{tag} : clic sur un objet → 5 (vu {shown(W.Bar)})`)
	W.Inventory.Changed()
	W.Tick()
	check(shown(W.Bar) == 5, `{tag} : clics et tours suivants → 5 stable (vu {shown(W.Bar)})`)

	-- 4. Retour au clavier (tablette à clavier branché) : allumé, 7 au tour suivant ; coupé, au prochain changement.
	W.UIS.TouchEnabled = true
	W.UIS.KeyboardEnabled = true
	W.Tick()
	check(shown(W.Bar) == (if M.on then 7 else 5), `{tag} : clavier branché, un tour → {if M.on then 7 else 5} (vu {shown(W.Bar)})`)
	W.Inventory.Changed()
	check(shown(W.Bar) == 7, `{tag} : clavier branché, changement d'inventaire → 7 (vu {shown(W.Bar)})`)
end

print(`{checks} vérification(s), {fails} échec(s)`)
