-- Banc tutov4, partie pure : Shared/TutorialV4 (consigne unique, gestes, bord de l'écran, zones réservées) et branchements lus
-- dans les sources. SOURCES[chemin] = texte (sans \r), VERBOSE : posés par run.sh. Attentes écrites à la main (littéraux).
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
	print(`banc tutov4 (pur) : {checks} vérification(s), {fails} échec(s)`)
	return
end
local C = Tutorial.V4
local F = "shared/Config/Features.luau"
local S = "server/Services/TutorialService.luau"
local TC = "client/Controllers/TutorialController.luau"
local GC = "client/Controllers/TutorialGuideController.luau"
local VC = "client/Controllers/TutorialV4Controller.luau"

---------------------------------------------------------------- interrupteurs (décision C2 : éteints en PROD, allumés au DEV)
-- Régressions attrapées : tuto v4 allumé en PROD ; une variante qui ne s'allume pas au DEV ; un interrupteur jamais lu.
for _, name in { "TutorialV4", "TutorialTrain5", "TutorialBatLater", "TutorialSpawnSafe" } do
	check(has(F, `\t{name} = false,`) and has(F, `\t{name}Dev = true,`), `Features : {name} = false, {name}Dev = true`)
	check(Features[name] == false and Features[name .. "Dev"] == true, `Config/Features chargé : {name} éteint en PROD, allumé au DEV`)
	check(V4.On(Features, false, name) == false and V4.On(Features, true, name) == true, `{name} : PROD éteint, DEV allumé`)
end
check(V4.On(Features, true) == true and V4.On(Features, false) == false, "On() sans nom : TutorialV4")
check(V4.On({ TutorialV4 = true }, false) == true, "TutorialV4 partout : allumé en PROD")
check(V4.On({ TutorialV4 = false, TutorialV4Dev = false }, true) == false, "DEV, Dev coupé : éteint")
check(has(S, 'return auditOn("TutorialV4")') and has(S, 'auditOn("TutorialBatLater")') and has(S, 'auditOn("TutorialTrain5")') and has(S, 'auditOn("TutorialSpawnSafe")'), "TutorialService lit les quatre interrupteurs (relus à chaque appel)")
check(has(TC, "return Features.TutorialV4 == true or (Features.TutorialV4Dev == true and isDev)"), "TutorialController lit TutorialV4 à chaque appel")
check(has(GC, 'not Logic.On(Features, isDev, "TutorialV4")') and has(GC, 'local v4 = Logic.On(Features, isDev, "TutorialV4")'), "TutorialGuideController lit TutorialV4 (SMASH! et grosse invite coupés allumé)")
check(has(VC, "return TutorialV4.On(Features, isDev)"), "TutorialV4Controller lit TutorialV4 à chaque passe")

---------------------------------------------------------------- configuration et textes (document, sections 06 à 12)
-- Régressions attrapées : un texte de plus de 6 mots ; une valeur du document changée ; Tutorial.TrainDuration touché.
check(C.FarDistance == 30 and C.AidFirst == 1.5 and C.AidSecond == 4 and C.IdleAid == 4, "30 studs, aide à 1,5 s et 4 s (section 06), 4 s d'inaction (section 14)")
check(C.TrainDuration == 5 and Tutorial.TrainDuration == 10, "tapis : 5 s en variante, 10 s gardés pour le tuto d'avant")
check(C.OutroFirst == 3 and Tutorial.MessageDuration == 8, "fin : 3 s de BREAK WINDOWS FASTER dans les 8 s du message")
check(C.StoreNames.Superette == "MINI MART" and C.StoreNames.Kiosque == "KIOSK", "enseignes : MINI MART, KIOSK")
local function words(text: string): number
	local n = 0
	for _ in string.gmatch(text, "%S+") do
		n += 1
	end
	return n
end
local longest, longKey = 0, ""
for key, text in C.Texts do
	local filled = V4.Fill(text, { store = "MINI MART", shop = "TOOL SHOP", tool = "PLUNGER", time = "1:05" })
	if words(filled) > longest then
		longest, longKey = words(filled), key
	end
	check(string.upper(filled) == filled, `texte {key} en majuscules`)
end
check(longest <= 6, `consignes : 6 mots au plus (la plus longue : {longKey}, {longest})`)
for _, key in { "FindOpenStore", "WaitWindow", "StealAgain", "BreakFaster", "StealAnother" } do
	check(type(Tutorial.Hints[key]) == "string", `indice {key} dans Tutorial.Hints (client d'avant)`)
	check(#key <= 32, `indice {key} : 32 caractères au plus (remote TutorialStep)`)
end

---------------------------------------------------------------- fonctions pures
check(V4.InputOf("Touch") == "Touch" and V4.InputOf("Gamepad") == "Gamepad" and V4.InputOf("KeyboardAndMouse") == "Keyboard" and V4.InputOf(nil) == "Keyboard", "InputOf : Touch, Gamepad, sinon clavier et souris")
check(V4.Fill("GO TO THE {store}", { store = "KIOSK" }) == "GO TO THE KIOSK" and V4.Fill("A {x} B", {}) == "A {x} B", "Fill")
check(V4.Clock(65) == "1:05" and V4.Clock(44.2) == "45s" and V4.Clock(-3) == "0s" and V4.Clock(120) == "2:00", "Clock : 1:05, 45s, 0s, 2:00")
check(V4.Gesture("HitRepeat", "Touch") == "TAP REPEATEDLY" and V4.Gesture("HitRepeat", "Keyboard") == "CLICK REPEATEDLY" and V4.Gesture("HitRepeat", "Gamepad") == "PRESS R2 REPEATEDLY", "frapper en série selon l'entrée (section 12)")
check(V4.Gesture("HitAgain", "Touch") == "TAP AGAIN" and V4.Gesture("HitAgain", "Keyboard") == "CLICK AGAIN", "aide à 4 s : TAP AGAIN, CLICK AGAIN")
check(V4.Gesture("Hold", "Keyboard", "E", "Open") == "HOLD E" and V4.Gesture("Hold", "Touch", nil, "Open") == "HOLD OPEN" and V4.Gesture("Hold", "Gamepad", "X", "Open") == "HOLD X", "maintien : HOLD E, HOLD OPEN, HOLD X")
check(V4.Gesture("Hold", "Gamepad", nil, "Open") == nil and V4.Gesture("Press", "Keyboard", "", "Shop") == nil, "touche réelle inconnue : aucun geste (jamais un bouton supposé)")
check(V4.Gesture("SelectSlot", "Keyboard", "3") == "PRESS 3" and V4.Gesture("SelectSlot", "Touch", "3") == "TAP YOUR ITEM" and V4.Gesture("SelectSlot", "Gamepad", "3") == nil, "choisir sa case : PRESS 3, TAP YOUR ITEM, rien à la manette")
check(V4.Gesture("PlaceFloor", "Touch") == "TAP THE FLOOR" and V4.Gesture("PlaceFloor", "Keyboard") == "CLICK THE FLOOR" and V4.Gesture("PlaceFloor", "Gamepad") == nil, "poser : TAP THE FLOOR, CLICK THE FLOOR")
-- Zones du joystick (bas gauche) et du saut (bas droite) : rien n'y est posé.
local x, y = V4.SafePosition(0.1, 0.9)
check(near(x, 0.1) and near(y, 0.55), "bas gauche (joystick) : remonté à 0,55")
x, y = V4.SafePosition(0.9, 0.8)
check(near(x, 0.9) and near(y, 0.55), "bas droite (saut) : remonté à 0,55")
x, y = V4.SafePosition(0.5, 0.9)
check(near(x, 0.5) and near(y, 0.9), "bas au milieu (barre) : inchangé")
x, y = V4.SafePosition(0.1, 0.3)
check(near(x, 0.1) and near(y, 0.3), "haut gauche : inchangé")
local ex, ey, angle = V4.EdgePoint(500, 300, 10, 1000, 600)
check(ex == nil and ey == nil and angle == nil, "cible à l'écran : pas d'indicateur de bord")
ex, ey, angle = V4.EdgePoint(1500, 300, 10, 1000, 600)
check(near(ex, 0.94) and near(ey, 0.5) and near(angle, 0), `à droite hors champ : bord droit (0,94 ; 0,5), 0° ({ex}, {ey}, {angle})`)
ex, ey, angle = V4.EdgePoint(500, 300, -5, 1000, 600)
check(near(ex, 0.5) and near(ey, 0.94) and near(angle, 90), `droit derrière : en bas au milieu, 90° ({ex}, {ey}, {angle})`)
ex, ey, angle = V4.EdgePoint(-500, 900, 10, 1000, 600)
check(near(ex, 0.06) and near(ey, 0.55) and angle ~= nil and math.abs(angle - 149.03624346792648) < 1e-6, `en bas à gauche : remonté hors du joystick (0,06 ; 0,55) ({ex}, {ey}, {angle})`)

---------------------------------------------------------------- consigne unique : étapes 1 et 2 (section 08 du document V2)
local function R(t: { [string]: any })
	return V4.Resolve(t :: any)
end
local g = R({ step = 1, input = "Touch", targetDistance = 42.7, storeName = "MINI MART", holdingTool = true, reach = 8 })
check(g.Key == "GoToStore" and g.Text == "GO TO THE MINI MART" and g.Sub == "MINI MART · 42 m" and g.Demo == "Steps" and not g.Corners, `loin : GO TO THE MINI MART, MINI MART · 42 m ({g.Text}, {tostring(g.Sub)})`)
g = R({ step = 1, input = "Keyboard", targetDistance = 31, storeName = "KIOSK", holdingTool = false })
check(g.Text == "GO TO THE KIOSK", "loin, le Kiosque visé : GO TO THE KIOSK")
g = R({ step = 1, input = "Keyboard", targetDistance = 20, holdingTool = false, toolKey = "1", reach = 8 })
check(g.Key == "SelectFists" and g.Gui == "Tool" and g.Gesture == "PRESS 1" and g.Demo == "Cursor", "près, poings pas en main : SELECT YOUR FISTS, case encadrée, PRESS 1")
g = R({ step = 1, input = "Touch", targetDistance = 20, holdingTool = false, toolKey = "1", reach = 8 })
check(g.Gesture == "TAP YOUR FISTS" and g.Demo == "Hand", "tactile : TAP YOUR FISTS, main")
g = R({ step = 1, input = "Gamepad", targetDistance = 20, holdingTool = false, toolKey = "1", reach = 8 })
check(g.Key == "SelectFists" and g.Gesture == nil and g.Demo == nil, "manette : pas de geste supposé")
g = R({ step = 1, input = "Touch", targetDistance = 12, holdingTool = true, reach = 8 })
check(g.Key == "GetCloser" and g.Text == "GET CLOSER TO THE GLASS" and g.Corners and g.Gesture == nil, "près, hors portée : GET CLOSER TO THE GLASS, pas de geste de frappe")
g = R({ step = 1, input = "Touch", targetDistance = 5, holdingTool = true, reach = 8 })
check(g.Key == "Smash" and g.Text == "SMASH THE WINDOW!" and g.Gesture == "TAP REPEATEDLY" and g.Demo == "Hand" and g.Corners, "à portée : SMASH THE WINDOW!, TAP REPEATEDLY, main, coins")
g = R({ step = 1, input = "Keyboard", targetDistance = 5, holdingTool = true, reach = 8 })
check(g.Gesture == "CLICK REPEATEDLY" and g.Demo == "Cursor", "souris : CLICK REPEATEDLY, curseur")
g = R({ step = 2, input = "Touch", targetDistance = 5, holdingTool = true, reach = 8 })
check(g.Key == "Smash", "étape 2 par un coup refusé (aucun accepté) : toujours SMASH THE WINDOW!")
g = R({ step = 2, input = "Touch", targetDistance = 5, holdingTool = true, reach = 8, hitAccepted = true, sinceHit = 0.5 })
check(g.Key == "KeepHitting" and g.Text == "KEEP HITTING THE GLASS" and g.Gesture == "TAP REPEATEDLY" and g.Demo == nil, "après un coup accepté : KEEP HITTING THE GLASS, sans démonstration")
g = R({ step = 2, input = "Touch", targetDistance = 5, holdingTool = true, reach = 8, hitAccepted = true, sinceHit = 2 })
check(g.Demo == "Hand" and g.Gesture == "TAP REPEATEDLY", "1,5 s sans deuxième coup : la démonstration")
g = R({ step = 2, input = "Touch", targetDistance = 5, holdingTool = true, reach = 8, hitAccepted = true, sinceHit = 5 })
check(g.Gesture == "TAP AGAIN" and g.Demo == "Hand", "4 s : TAP AGAIN")
g = R({ step = 2, input = "Touch", targetDistance = 12, holdingTool = true, reach = 8, hitAccepted = true, sinceHit = 5 })
check(g.Key == "GetCloser", "il recule : GET CLOSER reprend la priorité")
g = R({ step = 2, hint = "WindowRebuilding", input = "Touch", targetDistance = 5, holdingTool = true })
check(g.Key == "WaitWindow" and not g.Gestures, "vitrine en reconstruction : WAIT FOR THE WINDOW, aucun geste")
g = R({ step = 1, hint = "WaitWindow", input = "Touch" })
check(g.Key == "WaitWindow" and g.Text == "WAIT FOR THE WINDOW", "aucune vitrine attaquable : WAIT FOR THE WINDOW")

---------------------------------------------------------------- étape 3 (section 09)
g = R({ step = 3, hint = "SneakIn", input = "Touch", entryLeft = 6.2 })
check(g.Key == "GoInside" and g.Text == "GO INSIDE" and g.Sub == "7s LEFT" and g.Demo == "Steps", "brèche : GO INSIDE, vrai délai (7s LEFT)")
g = R({ step = 3, hint = "SneakIn", input = "Touch", entryLeft = -1 })
check(g.Key == "GoInside" and g.Sub == nil, "délai fini : pas de chiffre négatif")
g = R({ step = 3, hint = "FindOpenStore", input = "Touch" })
check(g.Text == "FIND AN OPEN STORE", "entrée fermée pour lui : FIND AN OPEN STORE")
g = R({ step = 3, hint = "GuardLight", input = "Touch", promptShown = "OpenBox", promptAction = "Open" })
check(g.Key == "OutOfLight" and g.Text == "GET OUT OF THE LIGHT" and not g.Gestures and g.Gesture == nil, "dans la lampe : GET OUT OF THE LIGHT, aucun geste d'ouverture")
g = R({ step = 3, input = "Touch" })
check(g.Key == "GoToBox" and g.Corners and g.Demo == nil, "dedans, loin du colis : GO TO THE BOX, coins")
g = R({ step = 3, input = "Touch", idle = 5 })
check(g.Demo == "Steps", "4 s sans progrès : démonstration")
g = R({ step = 3, input = "Touch", promptShown = "OpenBox", promptAction = "Open" })
check(g.Key == "OpenBox" and g.Gesture == "HOLD OPEN" and g.Demo == "HoldRing", "invite Open montrée (tactile) : OPEN THE BOX, HOLD OPEN, anneau")
g = R({ step = 3, input = "Keyboard", promptShown = "OpenBox", promptKey = "E", promptAction = "Open" })
check(g.Gesture == "HOLD E", "clavier : HOLD E (touche réelle de l'invite)")
g = R({ step = 3, input = "Touch", promptShown = "OpenBox", promptAction = "Open", holdReleased = true })
check(g.Key == "KeepHolding" and g.Text == "KEEP HOLDING UNTIL FULL", "relâché trop tôt : KEEP HOLDING UNTIL FULL")
g = R({ step = 3, hint = "WaitReveal", input = "Touch", promptShown = "OpenBox" })
check(g.Key == "Opening" and not g.Gestures and g.Gesture == nil, "ouverture engagée : OPENING..., aucun geste")
g = R({ step = 3, hint = "GrabItem", input = "Keyboard", promptShown = "TakeShelf", promptKey = "E", promptAction = "Steal", itemRarity = "UNCOMMON", itemName = "JELLY DOUBLE-DECKER" })
check(g.Key == "TakeItem" and g.Text == "TAKE YOUR ITEM" and g.Sub == "UNCOMMON · JELLY DOUBLE-DECKER" and g.Gesture == "HOLD E", "objet sorti : TAKE YOUR ITEM, rareté et nom, HOLD E")
g = R({ step = 3, hint = "GrabItem", input = "Touch", promptShown = "TakeShelf", promptAction = "Steal" })
check(g.Gesture == "HOLD STEAL", "tactile : HOLD STEAL (texte de l'invite)")

---------------------------------------------------------------- étape 4 (section 10)
g = R({ step = 4, input = "Touch", carrying = true })
check(g.Key == "RunToSafety" and g.Text == "RUN TO SAFETY!", "objet sur la tête : RUN TO SAFETY!")
g = R({ step = 4, hint = "PlaceFloorItem", input = "Touch", secured = true, insideShop = false })
check(g.Key == "ItemSecured" and g.Gui == "Item" and not g.Gestures, "rangé à la ligne SAFE : ITEM SECURED, case encadrée")
g = R({ step = 4, hint = "PlaceFloorItem", input = "Touch", insideShop = false, slotKey = "3" })
check(g.Key == "GoToShop" and g.Text == "GO TO YOUR SHOP", "hors de sa boutique : GO TO YOUR SHOP (jamais poser dehors)")
g = R({ step = 4, hint = "PlaceFloorItem", input = "Keyboard", insideShop = true, slotKey = "3" })
check(g.Key == "SelectItem" and g.Gui == "Item" and g.Gesture == "PRESS 3", "objet dans la barre : SELECT YOUR ITEM, PRESS 3")
g = R({ step = 4, hint = "PlaceFloorItem", input = "Touch", insideShop = true, slotKey = "3" })
check(g.Gesture == "TAP YOUR ITEM", "tactile : TAP YOUR ITEM")
g = R({ step = 4, hint = "PlaceFloorItem", input = "Touch", insideShop = true })
check(g.Key == "OpenInventory" and g.Gui == "Bag" and g.Gesture == "TAP THE BAG", "objet dans le sac : OPEN YOUR INVENTORY, sac encadré")
g = R({ step = 4, hint = "PlaceFloorItem", input = "Touch", insideShop = true, inventoryOpen = true })
check(g.Key == "SelectItem" and g.Sub == "THEN PLACE", "inventaire ouvert : SELECT YOUR ITEM, THEN PLACE")
g = R({ step = 4, hint = "PlaceFloorItem", input = "Touch", insideShop = true, placing = true, aimValid = true })
check(g.Key == "PlaceFloor" and g.Text == "PLACE IT ON THE FLOOR" and g.Gesture == "TAP THE FLOOR", "mode pose : PLACE IT ON THE FLOOR, TAP THE FLOOR")
g = R({ step = 4, hint = "PlaceFloorItem", input = "Touch", insideShop = true, placing = true, aimValid = false })
check(g.Key == "TryRing" and g.Text == "TRY THE GOLD RING", "pose refusée : TRY THE GOLD RING")

---------------------------------------------------------------- étape 5 (section 11)
g = R({ step = 5, hint = "WaitUnlock", input = "Touch", have = 3, need = 5 })
check(g.Key == "Unlocking" and g.Lock == 3 and g.Sub == "3s" and near(g.Progress, 0.4) and not g.Gestures, "antivol : UNLOCKING..., 3s, barre à 0,4, aucun geste")
g = R({ step = 5, hint = "TakeUnlocked", input = "Touch", promptShown = "TakeFloor", promptAction = "Take" })
check(g.Key == "TakeItem" and g.Gesture == "TAP TAKE", "déverrouillé : TAKE YOUR ITEM, TAP TAKE")
g = R({ step = 5, hint = "PlaceItem", input = "Keyboard", slotKey = "4" })
check(g.Key == "SelectItem" and g.Gui == "Item" and g.Gesture == "PRESS 4", "libre dans le sac : la case qui le remet en main (jamais la pose au sol)")
g = R({ step = 5, hint = "DisplayUnlocked", input = "Touch", heldIncome = 30.4, promptShown = "Display", promptAction = "Display" })
check(g.Key == "DisplayItem" and g.Sub == "$30/s · DISPLAY IT TO EARN" and g.Gesture == "TAP DISPLAY", "en main : DISPLAY YOUR ITEM, $30/s · DISPLAY IT TO EARN")
g = R({ step = 5, hint = "CollectCash", input = "Touch", padReady = 12.6, toolPrice = 110, cash = 5 })
check(g.Key == "StepOnPad" and g.Text == "STEP ON THE GREEN PAD" and g.Sub == "$12 READY" and g.Goal and near(g.GoalProgress, 5 / 110), "exposé : STEP ON THE GREEN PAD, $12 READY, jauge vers l'arme")
g = R({ step = 5, hint = "CollectCash", input = "Touch", padReady = 0, toolPrice = 110, cash = 0 })
check(g.Sub == "EARNING CASH", "plaque vide : EARNING CASH")
g = R({ step = 5, hint = "StealAgain", input = "Touch" })
check(g.Key == "StealAnother" and g.Text == "STEAL ANOTHER ITEM", "plus aucun objet : STEAL ANOTHER ITEM")
g = R({ step = 5, hint = "StealAgain", input = "Touch", carrying = true })
check(g.Key == "RunToSafety", "nouvel objet sur la tête : RUN TO SAFETY! d'abord")

---------------------------------------------------------------- étape 6 (section 06 du document V2 : tapis)
g = R({ step = 6, hint = "StandOnTreadmill", input = "Touch", have = 0, need = 5, toolPrice = 110, cash = 30 })
check(g.Key == "StepOnTreadmill" and g.Sub == "SPEED HELPS YOU ESCAPE" and near(g.Progress, 0) and g.Goal, "pas encore monté : STEP ON THE TREADMILL, SPEED HELPS YOU ESCAPE")
g = R({ step = 6, hint = "StandOnTreadmill", input = "Touch", have = 2, need = 5 })
check(g.Key == "BackOnTreadmill" and g.Text == "GET BACK ON THE TREADMILL" and g.Sub == "3 SECONDS LEFT" and near(g.Progress, 0.4), "descendu à 2 s sur 5 : GET BACK ON THE TREADMILL, 3 SECONDS LEFT, rien remis à zéro")
g = R({ step = 6, input = "Touch", have = 3, need = 5, onTreadmill = true, speed = 23.7 })
check(g.Key == "StayOnTreadmill" and g.Sub == "SPEED 23" and near(g.Progress, 0.6) and not g.Gestures, "dessus : STAY ON THE TREADMILL, SPEED 23")

---------------------------------------------------------------- étape 7 (sections 04 et 11)
g = R({ step = 7, hint = "CollectCash", input = "Touch", cash = 60, toolPrice = 110, padReady = 0, have = 60, need = 110 })
check(g.Key == "CollectMore" and g.Sub == "$60 / $110" and not g.Gestures and g.Goal, "plaque vide : COLLECT MORE CASH, $60 / $110")
g = R({ step = 7, hint = "CollectCash", input = "Touch", cash = 60, toolPrice = 110, padReady = 70 })
check(g.Key == "StepOnPad" and g.Sub == "$60 / $110 · $70 READY" and g.Pulse, "en poche + prêt ≥ prix : la plaque pulse, $60 / $110 · $70 READY")
g = R({ step = 7, hint = "CollectCash", input = "Touch", cash = 60, toolPrice = 110, padReady = 20 })
check(g.Key == "StepOnPad" and not g.Pulse, "pas assez même avec la plaque : pas de pulsation")
g = R({ step = 7, input = "Touch", cash = 120, toolPrice = 110, toolName = "PLUNGER" })
check(g.Key == "GoToToolShop" and g.Text == "GO TO THE TOOL SHOP" and g.Goal, "assez d'argent : GO TO THE TOOL SHOP")
g = R({ step = 7, input = "Keyboard", cash = 120, toolPrice = 110, toolName = "PLUNGER", promptShown = "Shop", promptKey = "E", promptAction = "Shop" })
check(g.Key == "OpenShop" and g.Gesture == "PRESS E", "au comptoir : OPEN THE SHOP, PRESS E (invite native)")
g = R({ step = 7, input = "Touch", cash = 120, toolPrice = 110, toolName = "PLUNGER", shopOpen = true })
check(g.Key == "BuyTool" and g.Text == "BUY THE PLUNGER" and g.Gui == "Buy", "boutique ouverte : BUY THE PLUNGER, Buy encadré")
g = R({ step = 7, hint = "WaitUnlock", input = "Touch", have = 2, need = 5, cash = 0, toolPrice = 110 })
check(g.Key == "Unlocking" and g.Goal, "étape 7 sans rien d'exposé : le guidage de l'étape 5, avec la jauge")

---------------------------------------------------------------- nuit, fin, étapes sautées
g = R({ step = 1, hint = "NightClosed", input = "Touch", nightLeft = 83 })
check(g.Key == "StreetOpens" and g.Text == "STREET OPENS IN 1:23" and not g.Gestures, "nuit, côté safe : STREET OPENS IN 1:23 (heure du serveur)")
g = R({ step = 3, hint = "Night", input = "Touch" })
check(g.Key == "RunToSafety", "alerte dans le couloir : RUN TO SAFETY!")
g = R({ step = 7, hint = "BreakFaster", input = "Touch" })
check(g.Key == "BreakFaster" and g.Text == "BREAK WINDOWS FASTER" and g.Gui == "Tool", "fin : BREAK WINDOWS FASTER, l'arme encadrée")
g = R({ step = 7, hint = "StealAnother", input = "Touch" })
check(g.Key == "StealAnother" and g.Text == "STEAL ANOTHER ITEM", "puis STEAL ANOTHER ITEM")
g = R({ step = 9, input = "Touch" })
check(g.Text == "" and not g.Gestures, "étape sautée : ligne vide")

---------------------------------------------------------------- branchements et interdits (sections 12 et 14)
-- Régressions attrapées : geste choisi par TouchEnabled (téléphone hybride) ; un remote envoyé par le client ; un script ou un
-- Highlight créé ; repli posé sur le joystick ; voile sur la barre ; une ligne PROD lue par le client.
check(has(VC, "PreferredInput") and not has(VC, "TouchEnabled") and not has(VC, "KeyboardEnabled"), "geste : UserInputService.PreferredInput, jamais TouchEnabled")
check(has(VC, "x, y = TutorialV4.SafePosition(x, y)"), "démonstration : hors des zones du joystick et du saut (SafePosition)")
check(has(VC, 'root.Position = UDim2.fromScale(0.5, 0.78)') and has(VC, 'goal.Position = UDim2.fromScale(0.98, 0.42)'), "repli : ligne au-dessus de la barre (0,5 ; 0,78), jauge à droite au milieu (0,98 ; 0,42)")
local gx, gy = V4.SafePosition(0.98, 0.42)
check(near(gx, 0.98) and near(gy, 0.42), "jauge du repli hors de la zone du saut")
check(not has(VC, "Instance.new(\"Highlight\")") and not has(VC, "Instance.new(\"Script\")") and not has(VC, "Instance.new(\"LocalScript\")"), "aucun Highlight ni script créé")
check(not has(VC, "FireServer") and not has(VC, ":Fire(") and not has(VC, "Net.Client"), "rien d'envoyé au serveur")
check(has(VC, "UIAspectRatioConstraint") and not has(VC, "fromOffset"), "repli : tailles en Scale, UIAspectRatioConstraint, aucune taille en pixels")
check(has(TC, "wantedVeil = V2.Veil and focusButton ~= nil and focusButton ~= guiOverride"), "voile seulement pour la carte d'une boutique, jamais sur la barre")
check(has(TC, "or not v2On() or v4On() then") and has(TC, "and v2On() and not v4On() and not covered()"), "v4 : ni cadre ni voile ni contour sur une cible du monde (coins à la place)")
check(has(TC, "if v2On() and not v4On() and not state.skipping"), "v4 : plus de « Done! » (coche à la place)")
check(has(GC, "updateInvite(wanted and not v4, plot)") and has(GC, "Logic.Placing(sibling(\"InventoryController\"))"), "v4 : anneau seulement en mode pose, jamais la grosse invite")
check(has(S, "WindowService.OnHit(onHitAccepted :: any)") and has(S, "player:SetAttribute(HIT_AT_ATTRIBUTE, Workspace:GetServerTimeNow())"), "coup accepté : WindowService.OnHit, attribut TutorialHitAt (tuto v4)")
check(has(S, 'tAction(player, "HitAccepted", windowId)') and has(S, 'tAction(player, "ControlTaken")'), "mesures : HitAccepted avec la vitre en variante, ControlTaken au début")
check(has("shared/Contract/UI.luau", 'Name = "UI_TutorialObjective",') and has("shared/Contract/UI.luau", 'Name = "BB_TutorialTarget",') and has("shared/Contract/UI.luau", 'Name = "UI_TutorialGesture",') and has("shared/Contract/UI.luau", 'Name = "BB_YourShop",') and has("shared/Contract/UI.luau", 'Name = "BB_TutorialLock",') and has("shared/Contract/UI.luau", 'Name = "BB_TutorialGoal",'), "Contract/UI : les six éléments du tuto v4 (L-878), facultatifs")
check(has(TC, 'chevronsAsset:IsA("Model")') and has(TC, "chevrons:PivotTo(CFrame.lookAt(at, at + flat.Unit))"), "chevrons de Clément (Model, pointe -Z) posés vers la cible, à la place du Beam")
check(has(VC, 'shownDemo.Position = UDim2.fromScale(x, y - bob)') and has(VC, "root.Active = false"), "geste : l'élément montré est posé (Root plein écran qui laisse passer les clics)")

print(`banc tutov4 (pur) : {checks} vérification(s), {fails} échec(s)`)
