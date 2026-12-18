-- Banc tutohotbar (Cantin 18/12, Features.TutoHotbarOnSafe) : barre du bas du tuto v7 montrée en zone safe avec l objet du
-- premier braquage. SOURCES[chemin] = texte, VERBOSE, PASS ("on" ou "off") : posés par run.sh. Attentes écrites à la main.
local checks, fails = 0, 0
local function check(cond: any, label: string)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label)
	end
end
local function has(name: string, needle: string): boolean
	local text = SOURCES[name]
	return text ~= nil and string.find(text, needle, 1, true) ~= nil
end
local function near(a: number?, b: number): boolean
	return a ~= nil and math.abs(a - b) < 1e-6
end

---------------------------------------------------------------- faux Roblox minimal (Config/Tutorial et ses voisins)
local function anyCtor(kind: string)
	return setmetatable({}, {
		__index = function(_, key)
			if key == "zero" or key == "one" then
				return { kind = kind }
			end
			return function(...)
				return { kind = kind, args = { ... } }
			end
		end,
	})
end
local function vector(x, y, z)
	return { X = x or 0, Y = y or 0, Z = z or 0 }
end
Vector3 = { new = vector, zero = vector(0, 0, 0) }
Vector2 = { new = function(x, y)
	return { X = x, Y = y }
end, zero = { X = 0, Y = 0 } }
Color3 = anyCtor("Color3")
UDim2 = anyCtor("UDim2")
UDim = anyCtor("UDim")
CFrame = anyCtor("CFrame")
ColorSequence = anyCtor("ColorSequence")
NumberSequence = anyCtor("NumberSequence")
NumberRange = anyCtor("NumberRange")
ColorSequenceKeypoint = anyCtor("ColorSequenceKeypoint")
NumberSequenceKeypoint = anyCtor("NumberSequenceKeypoint")
TweenInfo = anyCtor("TweenInfo")
BrickColor = anyCtor("BrickColor")
local function enumProxy(path: string): any
	return setmetatable({}, {
		__index = function(_, key)
			return enumProxy(path .. "." .. tostring(key))
		end,
		__tostring = function()
			return path
		end,
	})
end
Enum = enumProxy("Enum")

local NodeMethods = {}
local NodeMT = {}
NodeMT.__index = function(self, key)
	local method = NodeMethods[key]
	if method then
		return method
	end
	return rawget(self, "_children")[key]
end
local function node(name: string, parent: any, className: string, source: string?): any
	local self = setmetatable({ Name = name, Parent = parent, ClassName = className, Source = source, _children = {}, _order = {} }, NodeMT)
	if parent then
		parent._children[name] = self
		table.insert(parent._order, self)
	end
	return self
end
function NodeMethods.GetChildren(self)
	return table.clone(self._order)
end
function NodeMethods.FindFirstChild(self, name: string)
	return self._children[name]
end
function NodeMethods.WaitForChild(self, name: string)
	return self._children[name] or error(`WaitForChild : {name} absent sous {self.Name}`)
end
function NodeMethods.IsA(self, className: string)
	return self.ClassName == className or className == "Instance"
end
function NodeMethods.GetAttribute()
	return nil
end

local tree = node("game", nil, "DataModel")
local replicated = node("ReplicatedStorage", tree, "ReplicatedStorage")
local sharedRoot = node("Shared", replicated, "Folder")
for path, source in SOURCES do
	if string.sub(path, 1, 7) == "shared/" then
		local parts = string.split(path, "/")
		local current = sharedRoot
		for i = 2, #parts - 1 do
			current = current:FindFirstChild(parts[i]) or node(parts[i], current, "Folder")
		end
		node(string.gsub(parts[#parts], "%.luau$", ""), current, "ModuleScript", source)
	end
end
local fakeGame = { GetService = function(_, name)
	return node(name, tree, name)
end }
local cache = {}
local function fakeRequire(m: any): any
	if type(m) ~= "table" or rawget(m, "Source") == nil then
		error("require : pas un module du faux arbre")
	end
	if cache[m] ~= nil then
		return cache[m]
	end
	local chunk = assert(loadstring("local script, require, game = ...\n" .. m.Source, m.Name))
	local result = chunk(m, fakeRequire, fakeGame)
	cache[m] = result
	return result
end

local Config = sharedRoot:FindFirstChild("Config")
local Tutorial = fakeRequire(Config:FindFirstChild("Tutorial"))
local Features = fakeRequire(Config:FindFirstChild("Features"))
local ok, V4 = pcall(fakeRequire, sharedRoot:FindFirstChild("TutorialV4"))
check(ok and type(V4) == "table", `Shared/TutorialV4 se charge ({if ok then "ok" else tostring(V4)})`)
if not ok then
	print(`banc tutohotbar ({PASS}) : {checks} vérification(s), {fails} échec(s)`)
	return
end
local F = "shared/Config/Features.luau"
local VC = "client/Controllers/TutorialV4Controller.luau"

---------------------------------------------------------------- interrupteur
if PASS == "off" then
	-- Passe coupée : run.sh a remis TutoHotbarOnSafe et TutoHotbarOnSafeDev à false dans la copie des sources.
	check(V4.On(Features, false, "TutoHotbarOnSafe") == false and V4.On(Features, true, "TutoHotbarOnSafe") == false, "coupé : TutoHotbarOnSafe éteint en PROD et au DEV")
else
	check(Features.TutoHotbarOnSafe == true and Features.TutoHotbarOnSafeDev == true, "Features : TutoHotbarOnSafe = true, TutoHotbarOnSafeDev = true")
	check(V4.On(Features, false, "TutoHotbarOnSafe") == true and V4.On(Features, true, "TutoHotbarOnSafe") == true, "TutoHotbarOnSafe : PROD et DEV allumés")
	local text = SOURCES[F] or ""
	local a = string.find(text, "\tCrateLuckDev = true,", 1, true)
	local b = string.find(text, "\tTutoHotbarOnSafe = true,", 1, true)
	local c = string.find(text, "\tTutoHotbarOnSafeDev = true,", 1, true)
	local close = string.find(text, "\n}", c or 1, true)
	local nextKey = if c then string.find(text, "\n\t%a[%w_]* = ", c + 1) else nil
	check(a ~= nil and b ~= nil and c ~= nil and a < b and b < c and close ~= nil and (nextKey == nil or nextKey > close), "Features : bloc TutoHotbarOnSafe en fin de table")
end

---------------------------------------------------------------- Config/Tutorial.V7
local C7 = Tutorial.V7
check(C7.TapItem ~= nil and C7.TapItem.Keyboard == "CLICK YOUR ITEM BELOW" and C7.TapItem.Touch == "TAP YOUR ITEM BELOW" and C7.TapItem.Gamepad == "PRESS {key} FOR YOUR ITEM", "textes : CLICK / TAP YOUR ITEM BELOW, PRESS {key} FOR YOUR ITEM")
check(C7.SafeBar ~= nil and #C7.SafeBar.HideSlots == 1 and C7.SafeBar.HideSlots[1] == "Slot_Bat", "barre en zone safe : seule la case de la batte (Slot_Bat) cachée")
do
	local hidesBar = false
	for _, name in C7.Mask.Screens do
		hidesBar = hidesBar or name == "UI_Hotbar"
	end
	check(not hidesBar and C7.Mask.Hotbar == "UI_Hotbar", "UI_Hotbar hors de la liste des écrans toujours cachés")
end
check(C7.Order.GoToShop == 6 and C7.Order.SelectItem == 6.5 and C7.Order.PlaceFloor == 7, "ordre : GO TO SHOP (6) < SELECT ITEM (6,5) < PLACE FLOOR (7)")

---------------------------------------------------------------- quand la barre est montrée (V7SafeBar)
local SB = V4.V7SafeBar
check(type(SB) == "function", "TutorialV4.V7SafeBar existe")
if type(SB) == "function" then
	check(SB(1, nil, false, false) == false and SB(2, "WaitWindow", false, false) == false and SB(3, "GrabItem", false, false) == false, "cachée avant le braquage (étapes 1 à 3)")
	check(SB(3, "GrabItem", true, false) == false, "cachée en portant l'objet à l'étape 3")
	check(SB(4, nil, true, false) == false, "cachée en courant vers la zone safe (étape 4, objet porté)")
	check(SB(4, "PlaceFloorItem", true, false) == false, "cachée tant que l'objet est porté, même indice PlaceFloorItem")
	check(SB(4, nil, false, false) == false, "cachée à l'étape 4 sans objet rangé (pas d'indice)")
	check(SB(4, "PlaceFloorItem", false, false) == true, "montrée à l'entrée en zone safe : objet rangé (étape 4, PlaceFloorItem)")
	check(SB(4, nil, true, true) == true, "reste montrée une fois vue (étape 4)")
	check(SB(5, "WaitUnlock", false, false) == true and SB(6, nil, false, false) == true and SB(7, "CollectCash", false, false) == true, "montrée aux étapes 5 à 7 (reprise : l'objet a été ramené)")
	check(SB(8, "StealAnother", true, true) == true and SB(9, nil, false, false) == true, "montrée au second vol, jusqu'à la fin")
	check(SB(0, nil, false, true) == false and SB(-1, nil, false, true) == false, "jamais hors tuto (étape 0), même déjà vue")
end

---------------------------------------------------------------- consignes (Resolve)
local function R(t: { [string]: any }): any
	t.input = t.input or "Keyboard"
	t.reach = t.reach or 8
	t.v5 = true
	t.v7 = true
	return V4.Resolve(t)
end
local base = { step = 4, hint = "PlaceFloorItem", insideShop = true, slotKey = "3" }
local function with(extra: { [string]: any }): any
	local t = table.clone(base)
	for k, v in extra do
		t[k] = v
	end
	if t.noSlot then
		t.slotKey = nil
	end
	return R(t)
end
do
	local g = with({ tapItem = true })
	check(g.Key == "SelectItem" and g.Text == "CLICK YOUR ITEM BELOW" and g.Gui == "Item", `boutique, objet rangé : CLICK YOUR ITEM BELOW, flèche sur la case de l'objet ({g.Key}, {g.Text}, {tostring(g.Gui)})`)
	g = with({ tapItem = true, input = "Touch" })
	check(g.Text == "TAP YOUR ITEM BELOW" and g.Gui == "Item", "téléphone : TAP YOUR ITEM BELOW")
	g = with({ tapItem = true, input = "Gamepad", slotKey = "R1" })
	check(g.Text == "PRESS R1 FOR YOUR ITEM" and g.Gui == "Item", `manette : PRESS R1 FOR YOUR ITEM ({g.Text})`)
	g = with({ tapItem = true, placing = true })
	check(g.Key == "PlaceFloor" and g.Text == "PLACE IT ON THE FLOOR" and g.Gui == nil, "objet en main (mode pose) : PLACE IT ON THE FLOOR, plus de flèche sur la barre")
	g = with({ tapItem = true, noSlot = true })
	check(g.Key == "PlaceFloor" and g.Text == "PLACE IT ON THE FLOOR", "case pas à l'écran : la consigne d'avant (mise en main automatique)")
	g = with({ tapItem = true, insideShop = false })
	check(g.Key == "GoToShop" and g.Text == "RUN TO YOUR SHOP!" and g.Gui == nil, "zone safe, hors de sa boutique : RUN TO YOUR SHOP!, inchangé")
	g = with({ tapItem = true, carrying = true, hint = nil })
	check(g.Key == "RunToSafety" and g.Text == "RUN TO YOUR SHOP!", "objet porté : RUN TO YOUR SHOP!, inchangé")
	g = with({ tapItem = true, step = 5 })
	check(g.Key == "SelectItem" and g.Gui == "Item", "étape 5 (objet encore sous antivol dans l'inventaire) : la même consigne")
	g = with({ tapItem = true, step = 5, hint = "WaitUnlock", have = 3 })
	check(g.Key == "Unlocking" and g.Text == "WAIT 3 SECONDS", "la suite inchangée : WAIT 3 SECONDS")
	g = with({ tapItem = true, step = 5, hint = "TakeUnlocked" })
	check(g.Key == "TakeUnlocked", "la suite inchangée : le récupérer (TakeUnlocked)")
	-- Coupé (tapItem absent) : exactement la consigne d'avant.
	g = with({})
	check(g.Key == "PlaceFloor" and g.Text == "PLACE IT ON THE FLOOR" and g.Gui == nil, "coupé : PLACE IT ON THE FLOOR, sans flèche sur la barre (comme avant)")
	g = with({ tapItem = false })
	check(g.Key == "PlaceFloor" and g.Gui == nil, "tapItem false : comme avant")
end
do
	local a = V4.V7Rank(4, "PlaceFloorItem", "GoToShop")
	local b = V4.V7Rank(4, "PlaceFloorItem", "SelectItem")
	local c = V4.V7Rank(4, "PlaceFloorItem", "PlaceFloor")
	check(a ~= nil and b ~= nil and c ~= nil and a < b and b < c, "coche dans l'ordre : boutique, puis case de l'objet, puis pose")
end

---------------------------------------------------------------- branchements (sources du contrôleur)
local function has(name: string, needle: string): boolean
	local text = SOURCES[name]
	return text ~= nil and string.find(text, needle, 1, true) ~= nil
end
check(has(VC, 'V7S.SafeBar = v7 and TutorialV4.On(Features, isDev, "TutoHotbarOnSafe")'), "contrôleur : interrupteur relu à chaque passe, seulement avec le v7")
check(has(VC, "V7S.SafeBarSeen = V7S.SafeBar and TutorialV4.V7SafeBar(step, hint, carrying, V7S.SafeBarSeen)"), "contrôleur : barre vue depuis la zone safe (coupé : jamais)")
check(has(VC, "ctx.tapItem = V7S.SafeBarSeen"), "contrôleur : consigne de la case seulement barre montrée")
check(has(VC, 'setTutorialMask(step > 0, if V7S.SafeBarSeen then "v7safe" else shape)'), "contrôleur : masque v7safe une fois la barre vue, sinon v7 / v7bar comme avant")
check(has(VC, 'local shape = if result.Gui == "Tool" or result.Gui == "Item" then "v7bar" else "v7"'), "contrôleur : forme d'avant inchangée")
check(has(VC, "HideScreens = table.clone(Tutorial.V7.Mask.Screens),") and has(VC, "HideParts = { [Tutorial.V7.Mask.Hotbar] = table.clone(Tutorial.V7.SafeBar.HideSlots) },"), "masque v7safe : mêmes écrans cachés sauf la barre, case de la batte cachée")
check(has(VC, "local tapSlot = ctx.tapItem == true and itemRank ~= nil") and has(VC, "ctx.placing ~= true and not tapSlot"), "plus de mise en main automatique de l'objet sous antivol quand sa case est à l'écran")
do
	local text = SOURCES[VC] or ""
	local targets = string.find(text, "local itemRank, itemSlot, toolRank, toolSlot, bag, slotItemId, boughtSlot = hotbarTargets(", 1, true)
	local tap = string.find(text, "local tapSlot = ", 1, true)
	local tapCtx = string.find(text, "ctx.tapItem = V7S.SafeBarSeen", 1, true)
	check(targets ~= nil and tap ~= nil and tapCtx ~= nil and tapCtx < targets and targets < tap, "ordre : ctx.tapItem, puis cases de la barre, puis mise en main")
end

print(`banc tutohotbar ({PASS}) : {checks} vérification(s), {fails} échec(s)`)
