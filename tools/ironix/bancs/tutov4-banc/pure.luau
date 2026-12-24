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

---------------------------------------------------------------- interrupteurs (partout depuis le 17/12, f0cd3ef2 : plus aucune différence entre DEV et PROD)
-- Régressions attrapées : tuto v4 éteint en PROD ; une variante qui ne s'allume pas au DEV ; un interrupteur jamais lu.
for _, name in { "TutorialV4", "TutorialTrain5", "TutorialBatLater", "TutorialSpawnSafe" } do
	check(has(F, `\t{name} = true,`) and has(F, `\t{name}Dev = true,`), `Features : {name} = true, {name}Dev = true`)
	check(Features[name] == true and Features[name .. "Dev"] == true, `Config/Features chargé : {name} allumé en PROD et au DEV`)
	check(V4.On(Features, false, name) == true and V4.On(Features, true, name) == true, `{name} : PROD et DEV allumés`)
	check(V4.On({ [name] = false, [name .. "Dev"] = true }, false, name) == false, `{name} coupé en PROD (retour arrière) : éteint`)
end
check(V4.On(Features, true) == true and V4.On(Features, false) == true, "On() sans nom : TutorialV4")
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
-- Tranche 2 (attente changée exprès, copie : pure.luau.avant-tutov4b) : à la manette, le nom du bouton lu sur la manette
-- branchée (« glyphes à récupérer du jeu », section 12), jamais « R2 » supposé.
check(V4.Gesture("HitRepeat", "Touch") == "TAP REPEATEDLY" and V4.Gesture("HitRepeat", "Keyboard") == "CLICK REPEATEDLY" and V4.Gesture("HitRepeat", "Gamepad", "RT") == "PRESS RT REPEATEDLY", "frapper en série selon l'entrée (section 12), bouton lu sur la manette")
check(V4.Gesture("HitRepeat", "Gamepad") == nil and V4.Gesture("HitAgain", "Gamepad", "R2") == "PRESS R2 AGAIN", "manette : sans bouton lu, aucun geste ; PRESS R2 AGAIN")
check(V4.Gesture("HitAgain", "Touch") == "TAP AGAIN" and V4.Gesture("HitAgain", "Keyboard") == "CLICK AGAIN", "aide à 4 s : TAP AGAIN, CLICK AGAIN")
check(V4.Gesture("Hold", "Keyboard", "E", "Open") == "HOLD E" and V4.Gesture("Hold", "Touch", nil, "Open") == "HOLD OPEN" and V4.Gesture("Hold", "Gamepad", "X", "Open") == "HOLD X", "maintien : HOLD E, HOLD OPEN, HOLD X")
check(V4.Gesture("Hold", "Gamepad", nil, "Open") == nil and V4.Gesture("Press", "Keyboard", "", "Shop") == nil, "touche réelle inconnue : aucun geste (jamais un bouton supposé)")
check(V4.Gesture("SelectSlot", "Keyboard", "3") == "PRESS 3" and V4.Gesture("SelectSlot", "Touch", "3") == "TAP YOUR ITEM" and V4.Gesture("SelectSlot", "Gamepad", "R1") == "PRESS R1" and V4.Gesture("SelectSlot", "Gamepad") == nil, "choisir sa case : PRESS 3, TAP YOUR ITEM, manette : la case suivante (R1, Features.Gamepad), sinon rien")
check(V4.Gesture("PlaceFloor", "Gamepad", "R2") == "PRESS R2" and V4.Gesture("SelectFists", "Gamepad", "RB") == "PRESS RB", "manette : pose (Config/Gamepad.Place) et poings (case suivante)")
check(V4.Gesture("PlaceFloor", "Touch") == "TAP THE FLOOR" and V4.Gesture("PlaceFloor", "Keyboard") == "CLICK THE FLOOR" and V4.Gesture("PlaceFloor", "Gamepad") == nil, "poser : TAP THE FLOOR, CLICK THE FLOOR, manette sans bouton lu : rien")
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
-- L-883 / L-893 (attente changée exprès, copie : pure.luau.avant-l883) : les attentes d'avant décrivent le guidage AVEC ses
-- marques (Features.TutorialV4Marks allumé : coins, Steps) ; R les garde, RP (plus bas) teste le guidage sobre (éteint).
local function R(t: { [string]: any })
	if t.marks == nil then
		t.marks = true
	end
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
check(g.Key == "SelectFists" and g.Gesture == "PRESS 1" and g.Demo == nil, "manette : la touche reçue (le contrôleur y met la case suivante, R1)")
g = R({ step = 1, input = "Gamepad", targetDistance = 20, holdingTool = false, reach = 8 })
check(g.Key == "SelectFists" and g.Gesture == nil and g.Demo == nil, "manette sans Features.Gamepad (pas de touche) : pas de geste supposé")
g = R({ step = 1, input = "Gamepad", targetDistance = 5, holdingTool = true, reach = 8, hitKey = "RT" })
check(g.Key == "Smash" and g.Gesture == "PRESS RT REPEATEDLY", "manette à portée : PRESS RT REPEATEDLY (bouton lu)")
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
check(g.Sub == "STEP OUT OF THE BEAM" and g.Demo == nil, "sans point hors lumière fiable : la limite à franchir, sans flèche ni pas")
g = R({ step = 3, hint = "GuardLight", input = "Touch", shelter = true, promptShown = "OpenBox", promptAction = "Open" })
check(g.Key == "OutOfLight" and g.Gestures and g.Demo == "Steps" and g.Sub == nil and g.Gesture == nil and not g.Corners, "point hors lumière trouvé : pas vers lui, toujours aucun geste d'ouverture ni coins sur le colis")
g = R({ step = 3, input = "Touch" })
check(g.Key == "GoToBox" and g.Corners and g.Demo == nil, "dedans, loin du colis : GO TO THE BOX, coins")
-- Tranche 2 (attente changée exprès) : l'aide vient d'AidStep (niveau 1), plus d'un simple compteur par consigne.
g = R({ step = 3, input = "Touch", aid = 1 })
check(g.Demo == "Steps", "aide graduée niveau 1 : démonstration (pas vers le colis)")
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
-- L-883 (2) (attente changée exprès) : phase passive, le cadenas et ses secondes seulement (plus de ligne « 3s » ni de barre).
check(g.Key == "Unlocking" and g.Text == "WAIT FOR IT TO UNLOCK" and g.Lock == 3 and g.Sub == nil and g.Progress == nil and not g.Gestures and not g.Corners, "antivol : WAIT FOR IT TO UNLOCK, cadenas à 3 s, ni ligne ni barre ni coins, aucun geste")
g = R({ step = 5, hint = "TakeUnlocked", input = "Touch", promptShown = "TakeFloor", promptAction = "Take" })
check(g.Key == "TakeItem" and g.Gesture == "TAP TAKE", "déverrouillé : TAKE YOUR ITEM, TAP TAKE")
g = R({ step = 5, hint = "PlaceItem", input = "Keyboard", slotKey = "4" })
check(g.Key == "SelectItem" and g.Gui == "Item" and g.Gesture == "PRESS 4", "libre dans le sac : la case qui le remet en main (jamais la pose au sol)")
g = R({ step = 5, hint = "DisplayUnlocked", input = "Touch", heldIncome = 30.4, promptShown = "Display", promptAction = "Display" })
check(g.Key == "DisplayItem" and g.Sub == "$30/s · DISPLAY IT TO EARN" and g.Gesture == "TAP DISPLAY", "en main : DISPLAY YOUR ITEM, $30/s · DISPLAY IT TO EARN")
g = R({ step = 5, hint = "CollectCash", input = "Touch", padReady = 12.6, toolPrice = 110, cash = 5 })
-- L-883 (3) (attente changée exprès) : D1 sans la carte, coins sur le périmètre de la plaque.
check(g.Key == "StepOnPad" and g.Text == "STEP ON THE GREEN PAD" and g.Sub == "$12 READY" and not g.Goal and g.Perimeter, "exposé : STEP ON THE GREEN PAD (D1), $12 READY, sans carte, coins sur le périmètre")
g = R({ step = 5, hint = "CollectCash", input = "Touch", padReady = 0, toolPrice = 110, cash = 0 })
check(g.Sub == "EARNING CASH", "plaque vide : EARNING CASH")
g = R({ step = 5, hint = "StealAgain", input = "Touch" })
check(g.Key == "StealAnother" and g.Text == "STEAL ANOTHER ITEM", "plus aucun objet : STEAL ANOTHER ITEM")
g = R({ step = 5, hint = "StealAgain", input = "Touch", carrying = true })
check(g.Key == "RunToSafety", "nouvel objet sur la tête : RUN TO SAFETY! d'abord")

---------------------------------------------------------------- étape 6 (section 06 du document V2 : tapis)
g = R({ step = 6, hint = "StandOnTreadmill", input = "Touch", have = 0, need = 5, toolPrice = 110, cash = 30 })
-- L-893 (attente changée exprès) : jamais la ventouse au-dessus du tapis.
check(g.Key == "StepOnTreadmill" and g.Sub == "SPEED HELPS YOU ESCAPE" and near(g.Progress, 0) and not g.Goal, "pas encore monté : STEP ON THE TREADMILL, SPEED HELPS YOU ESCAPE, sans la carte de la ventouse")
g = R({ step = 6, hint = "StandOnTreadmill", input = "Touch", have = 2, need = 5 })
check(g.Key == "BackOnTreadmill" and g.Text == "GET BACK ON THE TREADMILL" and g.Sub == "3 SECONDS LEFT" and near(g.Progress, 0.4), "descendu à 2 s sur 5 : GET BACK ON THE TREADMILL, 3 SECONDS LEFT, rien remis à zéro")
g = R({ step = 6, input = "Touch", have = 3, need = 5, onTreadmill = true, speed = 23.7 })
check(g.Key == "StayOnTreadmill" and g.Sub == "SPEED 23" and near(g.Progress, 0.6) and not g.Gestures, "dessus : STAY ON THE TREADMILL, SPEED 23")

---------------------------------------------------------------- étape 7 (sections 04 et 11)
g = R({ step = 7, hint = "CollectCash", input = "Touch", cash = 60, toolPrice = 110, padReady = 0, have = 60, need = 110 })
check(g.Key == "CollectMore" and g.Sub == "$60 / $110" and not g.Gestures and g.Goal and near(g.GoalProgress, 60 / 110) and g.Perimeter and g.Corners, "plaque vide : COLLECT MORE CASH (D2), $60 / $110, la carte, coins gardés")
g = R({ step = 7, hint = "CollectCash", input = "Touch", cash = 60, toolPrice = 110, padReady = 70 })
check(g.Key == "StepOnPad" and g.Sub == "$60 / $110 · $70 READY" and g.Pulse and not g.Goal, "en poche + prêt ≥ prix : la plaque pulse, $60 / $110 · $70 READY, sans carte (D1)")
g = R({ step = 7, hint = "CollectCash", input = "Touch", cash = 60, toolPrice = 110, padReady = 20 })
check(g.Key == "StepOnPad" and not g.Pulse, "pas assez même avec la plaque : pas de pulsation")
g = R({ step = 7, input = "Touch", cash = 120, toolPrice = 110, toolName = "PLUNGER" })
check(g.Key == "GoToToolShop" and g.Text == "GO TO THE TOOL SHOP" and not g.Goal, "assez d'argent : GO TO THE TOOL SHOP, sans carte (L-893 : la carte seulement en D2)")
g = R({ step = 7, input = "Keyboard", cash = 120, toolPrice = 110, toolName = "PLUNGER", promptShown = "Shop", promptKey = "E", promptAction = "Shop" })
check(g.Key == "OpenShop" and g.Gesture == "PRESS E", "au comptoir : OPEN THE SHOP, PRESS E (invite native)")
g = R({ step = 7, input = "Touch", cash = 120, toolPrice = 110, toolName = "PLUNGER", shopOpen = true })
check(g.Key == "BuyTool" and g.Text == "BUY THE PLUNGER" and g.Gui == "Buy", "boutique ouverte : BUY THE PLUNGER, Buy encadré")
g = R({ step = 7, hint = "WaitUnlock", input = "Touch", have = 2, need = 5, cash = 0, toolPrice = 110 })
check(g.Key == "Unlocking" and not g.Goal, "étape 7 sans rien d'exposé : le guidage de l'étape 5, sans carte (L-893)")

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

---------------------------------------------------------------- tranche 2 : aide graduée (section 14 V2), attentes en littéraux
-- Régressions attrapées : l'aide qui vient sans être près de la cible ; une erreur isolée qui déclenche la démonstration ; deux
-- erreurs différentes comptées comme identiques ; un progrès qui ne réarme pas ; le temps qui court pendant une attente
-- imposée ; la revalidation qui ne revient pas toutes les 8 s.
check(C.MissRepeat == 2 and C.IdleRevalidate == 8 and C.AidNear == 12 and C.AidCloser == 2, "aide : deux erreurs, 8 s, 12 studs, 2 studs")
local A = V4.AidNew(100)
local lvl, rv = V4.AidStep(A, 100, "a", false, true, nil)
check(lvl == 0 and rv == false, "départ : rien")
lvl = V4.AidStep(A, 103.9, "a", false, true, nil)
check(lvl == 0, "3,9 s près de la cible : rien")
lvl = V4.AidStep(A, 104.1, "a", false, false, nil)
check(lvl == 0, "4,1 s loin de la cible : rien (près de la cible seulement)")
lvl = V4.AidStep(A, 104.2, "a", false, true, nil)
check(lvl == 1, "4,2 s près de la cible : le geste démontré")
lvl = V4.AidStep(A, 104.3, "b", false, true, nil)
check(lvl == 0, "progrès réel (signature changée) : réarmée")
lvl = V4.AidStep(A, 104.4, "b", false, false, "TooFar")
check(lvl == 0, "une erreur : rien")
lvl = V4.AidStep(A, 104.5, "b", false, false, "NoTool")
check(lvl == 0 and A.misses == 1, "deux erreurs différentes : rien")
lvl = V4.AidStep(A, 104.6, "b", false, false, "NoTool")
check(lvl == 1 and A.misses == 2, "deux erreurs identiques de suite : le geste démontré, même loin")
lvl = V4.AidStep(A, 104.7, "c", false, false, nil)
check(lvl == 0 and A.misses == 0, "progrès : erreurs oubliées")
lvl = V4.AidStep(A, 110, "c", true, true, nil)
check(lvl == 0, "attente imposée (suspendue) : rien")
lvl = V4.AidStep(A, 113, "c", false, true, nil)
check(lvl == 0, "3 s après la suspension : rien (le temps suspendu ne compte pas)")
lvl, rv = V4.AidStep(A, 118.05, "c", false, false, nil)
check(lvl == 1 and rv == true, "8 s sans progrès : revalidation, aide gardée même loin")
lvl, rv = V4.AidStep(A, 118.5, "c", false, false, nil)
check(lvl == 1 and rv == false, "revalidation une fois")
lvl, rv = V4.AidStep(A, 126.1, "c", false, false, nil)
check(rv == true and A.checks == 2, "16 s : revalidée de nouveau")
-- La consigne avec l'aide.
g = R({ step = 2, input = "Touch", targetDistance = 5, holdingTool = true, reach = 8, hitAccepted = true, sinceHit = 0.5, aid = 1 })
check(g.Key == "KeepHitting" and g.Demo == "Hand", "deux coups refusés avant 1,5 s : la main tout de suite")
g = R({ step = 4, hint = "PlaceFloorItem", input = "Keyboard", insideShop = true, inventoryOpen = true, aid = 1 })
check(g.Key == "SelectItem" and g.Demo == "Cursor", "inventaire ouvert, aide : le curseur (pas des pas)")
g = R({ step = 7, input = "Touch", cash = 120, toolPrice = 110, toolName = "PLUNGER", shopOpen = true, aid = 1 })
check(g.Key == "BuyTool" and g.Demo == nil, "boutique ouverte : pas de démonstration (Focus montre déjà Buy)")
g = R({ step = 5, hint = "WaitUnlock", input = "Touch", have = 3, need = 5, aid = 1, revalidate = true })
check(g.Demo == nil and not g.Revalidate, "attente imposée : ni aide ni revalidation")
g = R({ step = 3, input = "Touch", revalidate = true })
check(g.Revalidate and g.Pulse and g.Corners, "revalidation : la cible pulse")
g = R({ step = 1, input = "Touch", targetDistance = 42.7, storeName = "MINI MART", holdingTool = true, reach = 8, aid = 1 })
check(g.Demo == "Steps", "loin, aide : toujours des pas")

---------------------------------------------------------------- tranche 2 : point hors lumière (section 09 V2), attentes en littéraux
-- Lampe en (0 ; 0) vers +X, demi-angle 40°, portée 35 ; joueur en (10 ; 0). Cercles 3, 5 : tout éclairé (17,5° et 30° au plus) ;
-- cercle 7 : 90° → (10 ; 7) à 35° éclairé, 112,5° → (7,321216 ; 6,467157) à 41,5° dans l'ombre : le premier trouvé.
check(#C.ShelterRadii == 6 and C.ShelterRadii[1] == 3 and C.ShelterRadii[3] == 7 and C.ShelterDirections == 16, "cercles 3 à 15 studs, 16 directions")
local function litCone(px: number, pz: number): boolean
	local d = math.sqrt(px * px + pz * pz)
	return px > 0 and d <= 35 and math.deg(math.atan2(math.abs(pz), px)) <= 40
end
local sx, sz = V4.Shelter(10, 0, litCone, function(px, pz)
	return math.abs(px) <= 20 and math.abs(pz) <= 20
end)
check(sx ~= nil and math.abs(sx - 7.321216) < 1e-4 and math.abs(sz - 6.467157) < 1e-4, `point hors lumière le plus proche (7,32 ; 6,47) : ({tostring(sx)}, {tostring(sz)})`)
-- Mur au-delà de z = 4 : 112,5° (z 6,47) et 135° (5,05 ; 4,95) refusés ; 157,5° (3,53 ; 2,68) à 37,2° et 180°, 202,5° éclairés ;
-- 225° → (5,050253 ; -4,949747) à 44,4° dans l'ombre.
sx, sz = V4.Shelter(10, 0, litCone, function(px, pz)
	return pz <= 4
end)
check(sx ~= nil and math.abs(sx - 5.050253) < 1e-4 and math.abs(sz + 4.949747) < 1e-4, `mur au-delà de z = 4 : l'autre côté (5,05 ; -4,95) ({tostring(sx)}, {tostring(sz)})`)
sx, sz = V4.Shelter(10, 0, function()
	return true
end, function()
	return true
end)
check(sx == nil and sz == nil, "tout éclairé : aucun point (la limite seulement)")
sx = V4.Shelter(10, 0, function()
	return false
end, function()
	return false
end)
check(sx == nil, "rien d'atteignable : aucun point (jamais une flèche trompeuse)")

---------------------------------------------------------------- tranche 2 : branchements (vignette, cadenas, présentoir, maintien, ShopOpened)
local D = "shared/Net/Definitions.luau"
check(has(D, 'Name = "TutorialShopOpened",'), "remote TutorialShopOpened défini")
do
	local text = SOURCES[D] or ""
	local from = string.find(text, 'Name = "TutorialShopOpened",', 1, true)
	local block = if from then string.sub(text, from, from + 200) else ""
	check(string.find(block, 'Direction = "ClientToServer"', 1, true) ~= nil and string.find(block, "Args = {},", 1, true) ~= nil and string.find(block, "RatePerSecond = 1,", 1, true) ~= nil, "TutorialShopOpened : client → serveur, aucun argument, 1 par seconde")
end
check(has(S, "Net.Server.TutorialShopOpened:Connect(onShopOpened)") and has(S, "if session == nil or session.step ~= STEP_TOOL or not v4() then") and has(S, "<= Tutorial.V4.ShopOpenRange then") and has(S, 'tAction(player, "ShopOpened")'), "serveur : ShopOpened cru seulement tuto v4, étape 7, près d'un comptoir")
check(has(TC, "shopOpenedRemote:Fire()") and has(TC, "if open and not shopWasOpen and shopOpenedRemote ~= nil then"), "client : un envoi par ouverture (TutorialController, tuto v4 seulement)")
check(has(TC, 'if state.hint == "GuardLight" and targetOverride ~= nil and v4On() then targetOverride else state.target') and has(VC, "pcall(controller.SetTargetOverride, point)"), "lampe : la flèche vers le point hors lumière (SetTargetOverride), tuto v4 seulement")
-- L-883 (attente changée exprès) : LockOpenIcon de Clément, sinon une copie de LockIcon avec l'image LockOpen ; fondu puis vert.
check(has(VC, 'Find.path(billboard, "LockOpenIcon")') and has(VC, "copy.Image = V4.LockOpenImage") and has(VC, "lockOpenAt = clock") and has(VC, "TutorialV4.LockOpen(since)"), "cadenas : LockOpenIcon (ou copie de LockIcon avec LockOpen) à la fin de l'antivol")
check(has(VC, 'Find.path(gesture.gui, "FlyIcon")') and has(VC, "flyPending = not reducedMotion()") and has(VC, "local destination = itemSlot or bag"), "vignette : FlyIcon vers la case, sinon le sac, pas de vol si mouvements réduits")
-- L-883 (attente changée exprès) : anneau de midi dans le sens horaire, deux moitiés découpées et masquées.
check(has(VC, 'ring:FindFirstChild("Fill")') and has(VC, "clip.ClipsDescendants = true") and has(VC, "TutorialV4.RingRotations(p)"), "HoldRing.Fill lu (deux moitiés tournées, ou Frame)")
-- L-893 (attente changée exprès) : la marque grise seulement avec Features.TutorialV4Marks.
check(has(VC, 'updateNextSpot(if hint == "WaitUnlock" and not hidden and marks then nextSpot() else nil)'), "futur présentoir : pendant l'antivol seulement, et seulement avec les marques")
check(has(S, 'player:SetAttribute(MISS_ATTRIBUTE, miss)') and has(S, "if miss and v4() then"), "serveur : erreur de geste publiée (tuto v4 seulement)")
check(has("shared/Contract/UI.luau", '{ Path = "LockOpenIcon", Optional = true') and has("shared/Contract/UI.luau", '{ Path = "FlyIcon", Class = "ImageLabel", Optional = true') and has("shared/Contract/UI.luau", '{ Path = "HoldRing.Fill", Optional = true'), "Contract/UI : LockOpenIcon, FlyIcon, HoldRing.Fill facultatifs")

---------------------------------------------------------------- branchements et interdits (sections 12 et 14)
-- Régressions attrapées : geste choisi par TouchEnabled (téléphone hybride) ; un remote envoyé par le client ; un script ou un
-- Highlight créé ; repli posé sur le joystick ; voile sur la barre ; une ligne PROD lue par le client.
check(has(VC, "PreferredInput") and not has(VC, "TouchEnabled") and not has(VC, "KeyboardEnabled"), "geste : UserInputService.PreferredInput, jamais TouchEnabled")
check(has(VC, "Demo.X, Demo.Y = TutorialV4.SafePosition(x, y)"), "démonstration : hors des zones du joystick et du saut (SafePosition)")
check(has(VC, 'root.Position = UDim2.fromScale(0.5, 0.78)') and has(VC, 'goal.Position = UDim2.fromScale(0.98, 0.42)'), "repli : ligne au-dessus de la barre (0,5 ; 0,78), jauge à droite au milieu (0,98 ; 0,42)")
local gx, gy = V4.SafePosition(0.98, 0.42)
check(near(gx, 0.98) and near(gy, 0.42), "jauge du repli hors de la zone du saut")
check(not has(VC, "Instance.new(\"Highlight\")") and not has(VC, "Instance.new(\"Script\")") and not has(VC, "Instance.new(\"LocalScript\")"), "aucun Highlight ni script créé")
-- L-1037 (attente changée exprès, Clément 24/12 ; avant : pure.luau.avant-tutosaut, « rien d'envoyé au serveur ») : un seul envoi, la
-- descente du tapis (TrainLeave, sans argument, celle du saut), une seule fois dans le fichier ; tout autre envoi reste rouge. Quand il
-- part, et jamais interrupteur coupé : banc tutosaut.
do
	local sends, client = 0, 0
	for _ in string.gmatch(SOURCES[VC], ":Fire%(") do sends += 1 end
	for _ in string.gmatch(SOURCES[VC], "Net%.Client") do client += 1 end
	check(not has(VC, "FireServer") and sends == 1 and client == 1 and has(VC, "\tV7S.Net.Client.TrainLeave:Fire()\n"), `un seul envoi au serveur, TrainLeave ({sends}, {client})`)
end
-- L-1037 (attente changée exprès, Clément 24/12 : sa coche fait 24 px) : une seule taille en pixels, celle de CheckIcon dans
-- V7S.PlaceCheck, qui ne touche jamais le repli ; toute autre reste rouge.
do
	local pixels = 0
	for _ in string.gmatch(SOURCES[VC], "fromOffset") do pixels += 1 end
	check(has(VC, "UIAspectRatioConstraint") and pixels == 1 and has(VC, "\tcheck.Size = UDim2.fromOffset(size, size)\n") and has(VC, "bounds == nil or objective.fallback then"), `repli : tailles en Scale, UIAspectRatioConstraint, aucune taille en pixels sauf la coche de Clément ({pixels})`)
end
check(has(TC, "wantedVeil = V2.Veil and focusButton ~= nil and focusButton ~= guiOverride"), "voile seulement pour la carte d'une boutique, jamais sur la barre")
-- L-893 (attente changée exprès, décision de Cantin du 14/12 : le voile de Clément) : le cadre de V2 ne revient qu'avec le v4 sans
-- marques (voile, rectangle sobre) ; avec marques, toujours ni cadre ni voile ; jamais de contour.
check(has(TC, "or not worldFocusOn() or (v4On() and not frameAllowed) then") and has(TC, "return (v2On() and not v4On()) or v4Plain()") and has(TC, "and v2On() and not v4On() and not covered()"), "v4 : cadre de la cible du monde seulement sans marques ; jamais de contour")
check(has(TC, "if v2On() and not v4On() and not state.skipping"), "v4 : plus de « Done! » (coche à la place)")
check(has(GC, "updateInvite(wanted and not v4, plot)") and has(GC, "Logic.Placing(sibling(\"InventoryController\"))"), "v4 : anneau seulement en mode pose, jamais la grosse invite")
check(has(S, "WindowService.OnHit(onHitAccepted :: any)") and has(S, "player:SetAttribute(HIT_AT_ATTRIBUTE, Workspace:GetServerTimeNow())"), "coup accepté : WindowService.OnHit, attribut TutorialHitAt (tuto v4)")
check(has(S, 'tAction(player, "HitAccepted", windowId)') and has(S, 'tAction(player, "ControlTaken")'), "mesures : HitAccepted avec la vitre en variante, ControlTaken au début")
check(has("shared/Contract/UI.luau", 'Name = "UI_TutorialObjective",') and has("shared/Contract/UI.luau", 'Name = "BB_TutorialTarget",') and has("shared/Contract/UI.luau", 'Name = "UI_TutorialGesture",') and has("shared/Contract/UI.luau", 'Name = "BB_YourShop",') and has("shared/Contract/UI.luau", 'Name = "BB_TutorialLock",') and has("shared/Contract/UI.luau", 'Name = "BB_TutorialGoal",'), "Contract/UI : les six éléments du tuto v4 (L-878), facultatifs")
-- L-893 (attente changée exprès, Clément 13/12 au soir : les chevrons au sol « ne réapparaissent plus jamais ») : avec le v4, ni
-- flèche au sol ni chevrons ni repère en l'air.
check(not has(TC, "FX_Tutorial_Chevrons\")") and has(TC, "or root == nil or covered() or v4On() then"), "v4 : ni chevrons ni flèche au sol ni repère (TutorialController)")
check(has(VC, "object.Position = UDim2.new(Demo.X, 0, Demo.Y, depth)") and has(VC, "root.Active = false"), "geste : la main posée sur le point visé (bout du doigt), enfoncée de quelques px (Root plein écran qui laisse passer les clics)")

---------------------------------------------------------------- L-883 : mouvements du guidage v4 de Clément, attentes en littéraux
-- Régressions attrapées : une durée de la tape changée ; la main qui ne s'enfonce pas (ou de 8 px au tactile) ; l'anneau qui part
-- d'ailleurs que de midi ou à l'envers ; l'anneau à moitié plein avant l'appui ; l'ancienne et la nouvelle consigne ensemble ;
-- les chevrons dans le mauvais ordre ; une copie de chevrons qui dépasse le bord ; le cadenas qui reste.
check(C.TapRest == 0.40 and C.TapDown == 0.09 and C.TapContact == 0.14 and C.TapBack == 0.12 and C.TapDepthTouch == 5 and C.TapDepthMouse == 8 and C.TapScale == 0.94, "tape : 0,40 s, 90 ms, 140 ms, 120 ms ; 5 px (8 sur PC) ; échelle 0,94")
check(C.HoldHandFade == 0.08 and C.RingReset == 0.12 and C.LockOpenTurn == 0.18 and C.LockOpenHold == 0.35, "main effacée en 80 ms, anneau à zéro en 120 ms, cadenas : 180 ms puis 350 ms")
check(C.LockOpenImage == "rbxassetid://130618930545293", "image LockOpen : l'ID donné par Clément")
check(C.TextOut + C.TextIn >= 0.1 - 1e-9 and C.TextOut + C.TextIn <= 0.15 + 1e-9, "transition de consigne : 100 à 150 ms")
local d, sc, ct = V4.Tap(0.2, "Touch")
check(d == 0 and sc == 1 and ct == false, "tape, 0,2 s : repos")
d, sc, ct = V4.Tap(0.445, "Touch")
check(near(d, 2.5) and near(sc, 0.97) and ct == false, `tape, mi-descente : 2,5 px, échelle 0,97 ({d}, {sc})`)
d, sc, ct = V4.Tap(0.5, "Touch")
check(near(d, 5) and near(sc, 0.94) and ct == true, "tape, 0,5 s : contact, 5 px, échelle 0,94")
d, sc, ct = V4.Tap(0.5, "Keyboard")
check(near(d, 8) and ct == true, "souris : 8 px")
d, sc, ct = V4.Tap(0.69, "Touch")
check(near(d, 2.5) and near(sc, 0.97) and ct == false, `tape, mi-retour : 2,5 px ({d})`)
d, sc, ct = V4.Tap(0.95, "Touch")
check(d == 0 and sc == 1 and ct == false, "boucle de 0,75 s : 0,95 s = repos")
check(near(V4.HoldHand(0.04), 0.5) and V4.HoldHand(0.1) == 1 and V4.HoldHand(0) == 0, "main sur la caisse : effacée en 80 ms")
check(V4.RingShown(nil, nil, nil) == 0 and near(V4.RingShown(0.3), 0.3) and V4.RingShown(1.4) == 1, "anneau : vide sans appui, la progression pendant le maintien")
check(near(V4.RingShown(nil, 0.06, 0.8), 0.4) and V4.RingShown(nil, 0.2, 0.8) == 0, "relâché : retour à zéro en 120 ms")
local rr, rl = V4.RingRotations(0)
check(rr == 180 and rl == 360, "anneau vide : moitié droite masquée (180°), gauche masquée (360°)")
rr, rl = V4.RingRotations(0.25)
check(near(rr, 270) and near(rl, 360), "un quart (midi → 3 h) : droite à 270°, gauche vide")
rr, rl = V4.RingRotations(0.5)
check(near(rr, 360) and near(rl, 360), "moitié : droite pleine")
rr, rl = V4.RingRotations(0.75)
check(near(rr, 360) and near(rl, 450), "trois quarts : gauche à 450°")
rr, rl = V4.RingRotations(1)
check(near(rr, 360) and near(rl, 540), "plein : 360°, 540°")
-- L-893, déroulé v5.1 (TUT-002) : flèche rouge sur la cible, ligne au sol, écran 844 × 390, attentes en littéraux.
check(C.ArrowLift == 0.065 and C.ArrowTop == 0.236 and C.ArrowInside == 0.08 and C.ArrowArrive == 6, "flèche rouge : 6,5 % au-dessus du bord haut, dans le rectangle si le bord est plus haut que 92 px, rien à 6 studs")
check(C.PathStep == 0.118 and C.PathCount == 5 and C.PathEndGap == 0.0205 and C.PathNear == 0.1026 and C.PathFar == 0.0692 and C.PathFlat == 0.6, "ligne au sol : 46 px, 5 au plus, 8 px avant la cible, 40 → 27 px, aplatie à 60 %")
check(C.ArrowRedImage == "rbxassetid://101161860039872", "UI_Tuto_ArrowRed publiée par Clément (L-893) : son ID dans Config/Tutorial.V4.ArrowRedImage")
local tx, ty, ta = V4.TargetArrow(422, 200, 300, 844, 390)
check(near(tx, 0.5) and ty ~= nil and math.abs(ty - (200 / 390 - 0.065)) < 1e-9 and ta == 90, `cible au milieu : la flèche au-dessus du bord haut, pointe vers le bas ({tx}, {ty}, {ta})`)
tx, ty = V4.TargetArrow(422, 50, 300, 844, 390)
check(ty ~= nil and math.abs(ty - (50 / 390 + 0.08)) < 1e-9, "bord haut sous la consigne (50 px) : dans le rectangle, sous le bord")
check(V4.TargetArrow(-5, 200, 300, 844, 390) == nil and V4.TargetArrow(422, -80, -10, 844, 390) == nil, "cible hors de l'écran : pas de flèche sur elle (EdgePoint)")
local path = V4.PathMarks(422, 380, 422, 80, 390)
check(#path == 5, `ligne de 300 px : 5 marques ({#path})`)
check(path[1] and math.abs(path[1].y - 87.995) < 1e-3 and path[1].x == 422 and path[1].angle == -90, "la première à 8 px de la cible, tournée vers elle (vers le haut : -90°)")
check(path[1] and math.abs(path[1].size - 27.3351) < 0.01 and path[5] and path[5].size > path[1].size, "plus petite près de la cible (27 px), plus grande vers le joueur")
check(path[2] and math.abs(path[2].y - 134.015) < 1e-3, "une toutes les 46 px")
check(#V4.PathMarks(422, 110, 422, 80, 390) == 0 and #V4.PathMarks(422, 120, 422, 80, 390) == 1, "trop court (30 px) : aucune ; 40 px : une")
check(V4.Moves("GoToStore") and V4.Moves("RunToSafety") and V4.Moves("StepOnPad") and V4.Moves("StealAnother") and not V4.Moves("Smash") and not V4.Moves("TakeItem") and not V4.Moves("OpenBox") and not V4.Moves("CollectMore"), "ligne et flèche rouge : seulement aux consignes de déplacement (déroulé v5.1)")
local which, tr = V4.TextPhase(0.03)
check(which == "old" and near(tr, 0.5), "consigne : d'abord l'ancienne s'efface")
which, tr = V4.TextPhase(0.09)
check(which == "new" and near(tr, 0.5), "puis la nouvelle apparaît (jamais les deux)")
which, tr = V4.TextPhase(0.2)
check(which == "new" and tr == 0, "transition finie")
local lc, lo, ls = V4.LockOpen(0.09)
check(near(lc, 0.5) and near(lo, 0.5) and ls, "cadenas, 90 ms : fondu à mi-chemin")
lc, lo, ls = V4.LockOpen(0.3)
check(lc == 1 and lo == 0 and ls, "cadenas, 300 ms : le vert seul")
lc, lo, ls = V4.LockOpen(0.6)
check(not ls, "cadenas, 600 ms : parti (180 + 350 ms)")
-- Consigne : E « près », Steps repli des chevrons.
g = R({ step = 4, hint = "PlaceFloorItem", input = "Touch", insideShop = false, doorDistance = 6 })
check(g.Key == "GoToShop" and g.Quiet, "E près (6 studs du seuil) : la consigne s'efface")
g = R({ step = 4, hint = "PlaceFloorItem", input = "Touch", insideShop = false, doorDistance = 12 })
check(g.Key == "GoToShop" and not g.Quiet and g.Demo == "Steps", "E loin, avec marques : la consigne, Steps")

---------------------------------------------------------------- L-893 : un seul guidage (Features.TutorialV4Marks éteint)
-- Régressions attrapées : des coins dorés revenus ; une deuxième flèche (Steps, chevrons, repère, Pointer) ; la ventouse au-dessus
-- du tapis ; la carte ailleurs qu'à COLLECT MORE CASH ; une marque allumée en PROD ou au DEV sans demande.
check(has(F, "\tTutorialV4Marks = false,") and has(F, "\tTutorialV4MarksDev = false,"), "Features : TutorialV4Marks éteint partout (le DEV sobre)")
check(Features.TutorialV4Marks == false and Features.TutorialV4MarksDev == false, "Config/Features chargé : marques éteintes")
local function RP(t: { [string]: any })
	t.marks = false
	return V4.Resolve(t :: any)
end
g = RP({ step = 1, input = "Touch", targetDistance = 5, holdingTool = true, reach = 8 })
check(g.Key == "Smash" and not g.Corners and g.Demo == "Hand", "sobre, à portée : la main, aucun coin")
g = RP({ step = 1, input = "Touch", targetDistance = 42.7, storeName = "MINI MART", holdingTool = true, reach = 8 })
check(g.Key == "GoToStore" and g.Demo == nil and not g.Corners, "sobre, loin : ni Steps ni coins (la flèche de bord seule)")
g = RP({ step = 1, input = "Touch", targetDistance = 42.7, storeName = "MINI MART", holdingTool = true, reach = 8, aid = 1 })
check(g.Demo == nil, "sobre, aide : jamais Steps")
g = RP({ step = 3, input = "Touch", revalidate = true })
check(not g.Corners and not g.Pulse, "sobre, revalidation : rien ne pulse")
g = RP({ step = 5, hint = "WaitUnlock", input = "Touch", have = 3, need = 5 })
check(not g.Corners and g.Lock == nil and g.Sub == "3s" and near(g.Progress, 0.4) and g.Text == "WAIT FOR IT TO UNLOCK", "sobre (v5.1, image 18) : « 3s » en sous-ligne et la barre, ni cadenas ni coins")
g = RP({ step = 5, hint = "CollectCash", input = "Touch", padReady = 12, toolPrice = 110, cash = 5 })
check(g.Key == "StepOnPad" and not g.Corners and not g.Goal and g.Demo == nil, "sobre, D1 : ni coins ni carte ni Steps")
g = RP({ step = 4, hint = "PlaceFloorItem", input = "Touch", insideShop = true, placing = true, aimValid = true })
check(g.Key == "PlaceFloor" and g.Demo == "Hand", "sobre (v5.1, image 17) : la main tout de suite sur le point de pose")
g = RP({ step = 6, hint = "StandOnTreadmill", input = "Touch", have = 0, need = 5, toolPrice = 110, cash = 30 })
check(not g.Goal and not g.Corners and g.Progress == nil, "sobre, tapis : jamais la ventouse au-dessus, pas de barre vide avant de monter (image 22)")
g = RP({ step = 7, hint = "CollectCash", input = "Touch", cash = 60, toolPrice = 110, padReady = 0 })
check(g.Key == "CollectMore" and not g.Goal and not g.Corners and g.Sub == "$60 / $110" and near(g.Progress, 60 / 110), "sobre, D2 : « $60 / $110 » en sous-ligne et la barre, sans carte ni coins (v5.1, image 24)")
g = RP({ step = 7, input = "Touch", cash = 120, toolPrice = 110, toolName = "PLUNGER", shopOpen = true })
check(g.Key == "BuyTool" and not g.Goal and g.Gui == "Buy", "sobre, boutique ouverte : Buy encadré (Focus), sans la carte")
check(has(TC, "and not v4Plain() -- L-893"), "TutorialController : pas de Pointer avec le v4 sans marques")
check(has(VC, "if ex == nil and moving and far then") and has(VC, "TutorialV4.TargetArrow((box.X + box.Z) / 2, box.Y, box.W") and has(VC, "updatePath(pathEnd(root, worldObject, target))"), "v5.1 : flèche rouge sur la cible et ligne au sol aux déplacements ; la ligne jamais avec la flèche de bord")
check(has(VC, "screen.DisplayOrder = 61") and has(VC, "fx:FindFirstChild(Tutorial.ArrowAsset, true)"), "ligne au sol en UI au-dessus du voile (60), image de FX_Tutorial_Arrow")
check(has(VC, 'local useClick = contact and click ~= nil and TutorialV4.On(Features, isDev, "TutorialV4Marks")') and has(VC, "not ctx.insideShop and not hidden and marks)"), "sans marques : ni HandClick ni BB_YourShop")
check(has(VC, "pcall(tutorialApi.SetFrameAllowed, not dark)") and has(VC, 'result.Key == "RunToSafety"') and has(TC, "or (v4On() and not frameAllowed) then"), "pas de voile la nuit, pendant RUN TO SAFETY! ni sous la lampe")
check(has(TC, "return if v4Plain() then card :: GuiObject else button :: GuiObject"), "boutique d'armes : toute la carte de la ventouse éclairée (v5.1, image 27)")
check(C.World.SneakIn and C.World.SneakIn.Name == "Window" and C.World.PlaceFloorItem and C.World.StealAnother, "éclairés aussi : la brèche, la porte (ou le point de pose), la vitrine de la fin")
check(has(TC, "return v4On() and not (Features.TutorialV4Marks == true or (Features.TutorialV4MarksDev == true and isDev))"), "TutorialController lit TutorialV4Marks à chaque appel")
check(has(VC, 'local marks = TutorialV4.On(Features, isDev, "TutorialV4Marks")') and has(VC, "ctx.marks = marks"), "TutorialV4Controller lit TutorialV4Marks à chaque passe")
check(has(TC, "and v2On() and not v4On() and not covered()"), "v4 : jamais le contour FX_Tutorial_Highlight")
check(has(TC, "if v4Plain() then\r\n\t\twantedVeil = V2.Veil") or has(TC, "if v4Plain() then\n\t\t-- L-893"), "v4 sans marques : le voile de Focus à chaque étape")
check(has(TC, "local breath = if v4Plain() then 1 else"), "v4 sans marques : rectangle sobre, qui ne respire pas")
check(C.World and C.World.Step1 and C.World.Step1.Name == "Window" and C.World.Step7 and C.World.Step7.Tag == "WeaponShop", "v4 sans marques : la vitrine (étapes 1, 2) et le comptoir (étape 7) éclairés aussi")
-- Un seul prix de la ventouse : la même formule partout (client du tuto, serveur du tuto, boutique d'armes).
local WS = "client/Controllers/WeaponShopController.luau"
check(has(VC, "local price = if merge ~= nil then merge.ToolPrice(tool) else tool.Price") and has(S, "return if AuraMerge ~= nil then AuraMerge.ToolPrice(wanted) else wanted.Price"), "prix de la ventouse : AuraMerge.ToolPrice(Config/Tools) au client et au serveur du tuto")
check(has(WS, "local price: number = if merge then merge.ToolPrice(tool) else tool.Price"), "boutique d'armes : le même prix (AuraMerge.ToolPrice)")

print(`banc tutov4 (pur) : {checks} vérification(s), {fails} échec(s)`)
