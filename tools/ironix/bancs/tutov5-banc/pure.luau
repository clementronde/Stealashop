-- Banc tutov5, partie pure (L-905) : consignes du tuto v5 (Shared/TutorialV4), Config/Tutorial.V5, interrupteurs et branchements
-- lus dans les sources. SOURCES[chemin] = texte (sans \r), VERBOSE : posés par run.sh. Attentes écrites à la main (littéraux).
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
	print(`banc tutov5 (pur) : {checks} vérification(s), {fails} échec(s)`)
	return
end
local F = "shared/Config/Features.luau"
local S = "server/Services/TutorialService.luau"
local TC = "client/Controllers/TutorialController.luau"
local VC = "client/Controllers/TutorialV4Controller.luau"
local GC = "client/Controllers/GainController.luau"
local R = "shared/TutorialV4.luau"

---------------------------------------------------------------- interrupteurs (décision C2 : éteints en PROD, allumés au DEV)
for _, name in { "TutorialV5", "PlaceIncomeFlyOff" } do
	check(has(F, `\t{name} = false,`) and has(F, `\t{name}Dev = true,`), `Features : {name} = false, {name}Dev = true`)
	check(Features[name] == false and Features[name .. "Dev"] == true, `Config/Features chargé : {name} éteint en PROD, allumé au DEV`)
	check(V4.On(Features, false, name) == false and V4.On(Features, true, name) == true, `{name} : PROD éteint, DEV allumé`)
end
-- Bloc en fin de table : après ClickToPlaceDev, juste avant la fin de la table, ou juste avant le bloc commenté d'un
-- interrupteur ajouté ensuite en fin de table (L-905, banc bandeaux ; copie d'avant : pure.luau.avant-bandeaux).
do
	local text = SOURCES[F] or ""
	local a = string.find(text, "\tClickToPlaceDev = true,", 1, true)
	local b = string.find(text, "\tTutorialV5 = false,", 1, true)
	local c = string.find(text, "\tPlaceIncomeFlyOffDev = true,\n}", 1, true) or string.find(text, "\tPlaceIncomeFlyOffDev = true,\n\t-- L-", 1, true)
	check(a ~= nil and b ~= nil and c ~= nil and a < b and b < c, "Features : bloc TutorialV5 puis PlaceIncomeFlyOff en fin de table")
end
check(has(S, 'return v4() and auditOn("TutorialV5")'), "TutorialService : v5 = v4 et TutorialV5 (relu à chaque appel)")
check(has(TC, "return v4On() and (Features.TutorialV5 == true or (Features.TutorialV5Dev == true and isDev))"), "TutorialController lit TutorialV5 à chaque appel")
check(has(VC, 'local v5 = TutorialV4.On(Features, isDev, "TutorialV5")'), "TutorialV4Controller lit TutorialV5 à chaque passe")
check(has(GC, 'pcall(LiveFeatures.On, "PlaceIncomeFlyOff")'), "GainController lit PlaceIncomeFlyOff (LiveFeatures, à chaque pose)")

---------------------------------------------------------------- Config/Tutorial.V5 (valeurs écrites à la main)
local C5 = Tutorial.V5
check(C5.Texts.RunToShop == "RUN TO YOUR SHOP!" and C5.Texts.Complete == "TUTORIAL COMPLETE!", "textes : RUN TO YOUR SHOP!, TUTORIAL COMPLETE!")
check(C5.Subs.Gift == "GIFT: {name} · UNLOCKS IN {minutes} MIN", "ligne du cadeau")
check(C5.World.GoToShop.Tag == "PlayerPlot" and C5.World.GoToShop.KeepNear == true and C5.World.GoToShop.Whole == true, "(3) GO TO YOUR SHOP : toute la boutique (PlayerPlot, Whole), gardé de près")
check(C5.World.DisplayItem.Point == true and C5.World.DisplayItem.KeepNear == true, "(5) DISPLAY YOUR ITEM : présentoir gardé de près (KeepNear)")
check(C5.World.GoToBox.Tag == "ShelfBox" and C5.World.GoToBox.KeepNear == true and C5.World.OpenBox.Tag == "ShelfBox", "(1) GO TO THE BOX et OPEN THE BOX : le colis")
check(C5.WholeHeight == 14 and math.abs(C5.WholeMargin - 0.04) < 1e-9 and math.abs(C5.ShopVeil - 0.12) < 1e-9, "(3) TUT-002 v6 : 14 studs, marge 4 %, voile 0,12")
check(C5.PointerGap == 6 and C5.PointerBob == 6 and C5.PointerPeriod == 0.5, "(6) flèche Pointer : 6 px, rebond 6 px en 0,5 s")
check(C5.SecondStealTimeout == 300 and C5.CompleteTime == 6, "(7) second vol : 300 s au plus ; (8) message 6 s")
check(C5.Gift.ItemId == "Z2_CapybaraOrange" and C5.Gift.LockSeconds == 1200, "(8) objet offert : la Capybara orange, 1 200 s (20 min)")
check(#"SecondBox" <= 32 and #"CarryHome" <= 32 and #"TutorialComplete" <= 32, "indices du v5 : 32 caractères au plus (remote TutorialStep)")

---------------------------------------------------------------- consignes (Resolve), allumé et coupé
local function ctx(t: { [string]: any }): any
	t.input = t.input or "Keyboard"
	return t
end
local function R5(t: { [string]: any }): any
	return V4.Resolve(ctx(t))
end
-- (1) étape 3 : le serveur v5 n'envoie plus SneakIn : sans indice, GO TO THE BOX ; coupé, SneakIn donne toujours GO INSIDE.
local g = R5({ step = 3, v5 = true })
check(g.Key == "GoToBox" and g.Text == "GO TO THE BOX", `(1) étape 3 sans indice : GO TO THE BOX ({g.Text})`)
g = R5({ step = 3, hint = "SneakIn" })
check(g.Key == "GoInside" and g.Text == "GO INSIDE", `(1) coupé : SneakIn → GO INSIDE comme avant ({g.Text})`)
-- (2) objet sur la tête.
g = R5({ step = 4, carrying = true, v5 = true })
check(g.Key == "RunToSafety" and g.Text == "RUN TO YOUR SHOP!" and V4.Moves(g.Key), `(2) étape 4 : RUN TO YOUR SHOP!, consigne de déplacement (flèche) ({g.Text})`)
g = R5({ step = 4, carrying = true })
check(g.Text == "RUN TO SAFETY!", `(2) coupé : RUN TO SAFETY! ({g.Text})`)
g = R5({ step = 6, carrying = true, v5 = true })
check(g.Text == "RUN TO YOUR SHOP!", "(2) nouvel objet sur la tête aux étapes 5 à 7 : RUN TO YOUR SHOP!")
g = R5({ step = 4, hint = "Night", carrying = true, v5 = true })
check(g.Text == "RUN TO SAFETY!", "(2) la nuit : RUN TO SAFETY! gardé (la nuit est la règle de NightCycleService)")
-- (7) second vol guidé, à l'étape de la fin (10).
g = R5({ step = 10, hint = "BreakFaster", v5 = true })
check(g.Text == "BREAK WINDOWS FASTER" and g.Gui == "Tool", "(7) d'abord BREAK WINDOWS FASTER, la case de l'outil")
g = R5({ step = 10, hint = "StealAnother", v5 = true })
check(g.Text == "STEAL ANOTHER ITEM" and V4.Moves(g.Key), "(7) STEAL ANOTHER ITEM, avec la flèche")
g = R5({ step = 10, hint = "SecondBox", v5 = true })
check(g.Key == "GoToBox" and g.Text == "GO TO THE BOX", `(7) SecondBox : GO TO THE BOX, jamais GO INSIDE ({g.Text})`)
g = R5({ step = 10, hint = "SecondBox", v5 = true, promptShown = "OpenBox", promptKey = "E", promptAction = "Open" })
check(g.Key == "OpenBox" and g.Text == "OPEN THE BOX" and g.Gesture == "HOLD E" and g.Demo == "HoldRing", `(7) à l'invite : OPEN THE BOX, HOLD E ({g.Text}, {tostring(g.Gesture)})`)
g = R5({ step = 10, hint = "WaitReveal", v5 = true })
check(g.Text == "OPENING..." and g.Gestures == false, "(7) ouverture : OPENING..., aucun geste")
g = R5({ step = 10, hint = "GrabItem", v5 = true, input = "Touch", promptShown = "TakeShelf", promptAction = "Steal" })
check(g.Text == "TAKE YOUR ITEM" and g.Gesture == "HOLD STEAL", `(7) objet sorti : TAKE YOUR ITEM, HOLD STEAL ({tostring(g.Gesture)})`)
g = R5({ step = 10, hint = "CarryHome", v5 = true })
check(g.Text == "RUN TO YOUR SHOP!" and g.Key == "RunToSafety", "(7) objet sur la tête : RUN TO YOUR SHOP!")
g = R5({ step = 10, hint = "WaitWindow", v5 = true })
check(g.Text == "WAIT FOR THE WINDOW" and g.Gestures == false, "(7) rien d'attaquable : WAIT FOR THE WINDOW")
-- (8) fin.
g = R5({ step = 10, hint = "TutorialComplete", v5 = true, giftName = "Orange Capybara", giftMinutes = 20 })
check(g.Text == "TUTORIAL COMPLETE!" and g.Sub == "GIFT: ORANGE CAPYBARA · UNLOCKS IN 20 MIN" and g.Gestures == false and not V4.Moves(g.Key), `(8) TUTORIAL COMPLETE! et le cadeau ({tostring(g.Sub)})`)
-- Coupé : ces indices à l'étape 10 ne donnent rien (le serveur coupé ne les envoie jamais).
for _, hint in { "SecondBox", "CarryHome", "TutorialComplete", "WaitWindow" } do
	g = R5({ step = 10, hint = hint })
	check(g.Text == "", `coupé : {hint} à l'étape 10 → rien`)
end

---------------------------------------------------------------- branchements (sources)
-- (1) et (2) serveur.
check(has(S, 'return nil, stableBox(session, store, position) or breachPoint(store), nil, nil'), "(1) serveur : après la casse, la cible va au colis, sans SneakIn")
check(has(S, "if v5() then\r\n\t\t\treturn shopTarget(player)") or has(S, "if v5() then\n\t\t\treturn shopTarget(player)"), "(2) serveur : hors du magasin, sa boutique (plus la ligne SAFE)")
-- (3) toute la boutique.
check(has(TC, "local whole = v5On() and worldSpec ~= nil and (worldSpec :: WorldSpec).Whole == true"), "(3) worldRect : règle Whole")
check(has(TC, "if whole and ok and typeof(screen) == \"Vector3\" and screen.Z <= 0 then"), "(3) un coin derrière la caméra : tout l'écran au lieu de rien")
check(has(TC, "and not whole then"), "(3) jamais caché parce qu'il remplit l'écran")
check(has(TC, "stroke.Transparency = Tutorial.V5.ShopVeil") and has(TC, "veilRestore() -- L-905 (3)"), "(3) voile 0,12 pendant GO TO YOUR SHOP, rendu ensuite")
check(has(TC, "local own: WorldSpec? = (Tutorial.V5.World :: any)[key]"), "(3, 5) règle du rectangle par consigne (V5.World) d'abord")
check(has(VC, "pcall(controller.SetGuideKey, if v5 and not hidden then result.Key else nil)") and has(TC, "function TutorialController.SetGuideKey(key: string?)"), "(3, 5) la consigne passée au rectangle (SetGuideKey)")
-- (4) décalage réel des deux écrans.
check(has(TC, "local offset = if v5On() then offsetIn(button, screen) else insetOf(button)"), "(4) bouton : décalage de son écran moins celui de Focus (coupé : insetOf)")
check(has(TC, "insets == Enum.ScreenInsets.None or insets == Enum.ScreenInsets.DeviceSafeInsets"), "(4) ScreenInsets lu (None, DeviceSafeInsets : pas de barre)")
check(has(VC, 'if other.Name == "Slot_" .. key and other:IsA("GuiObject") and shown(other) then'), "(4) la case vraiment montrée parmi celles du même nom")
-- (6) flèche vers BUY, case de l'arme achetée.
check(has(TC, "pointBuy(pointer, focus, buy, screen)") and has(TC, "v5State.buyButton = button :: GuiObject"), "(6) Pointer vers le bouton d'achat de la carte")
check(has(TC, "local image = V4.ArrowRedImage"), "(6) Pointer : la flèche rouge validée (pas de visuel neuf)")
check(has(VC, "if slot.Id == wanted then") and has(VC, "guiTarget = boughtSlot or toolSlot"), "(6) BREAK WINDOWS FASTER : la case de l'arme achetée")
-- (7) et (8) serveur.
check(has(S, "local function secondGuidance(") and has(S, 'return "SecondBox", stableBox(session, store, position) or breachPoint(store)'), "(7) second vol guidé (secondGuidance)")
check(has(S, "local function giveEndGift(") and has(S, "UnlockAt = serverNow() + spec.LockSeconds"), "(8) objet offert sous antivol (UnlockAt promis)")
check(has(S, "return math.max(baseAntiTheft(player, itemId), item.UnlockAt - now)"), "(8) la pose au sol ne raccourcit pas les 20 min")
-- (9) « +$X/s » de la pose.
check(has(GC, "if #arrived == 0 or INCOME_FLY == nil or isChased() or GainController._placeIncomeFlyOff() then"), "(9) le vol du « +$X/s » coupé à la pose (allumé)")
check(has(GC, "incomeFly(uid, income)"), "(9) coupé : le vol d'avant reste")
-- Rien de neuf sans l'interrupteur : chaque branche du v5 du serveur passe par v5().
do
	local text = SOURCES[S] or ""
	local n = 0
	for _ in string.gmatch(text, "v5%(%)") do
		n += 1
	end
	check(n >= 8, `TutorialService : branches gardées par v5() ({n})`)
end

print(`banc tutov5 (pur) : {checks} vérification(s), {fails} échec(s)`)
