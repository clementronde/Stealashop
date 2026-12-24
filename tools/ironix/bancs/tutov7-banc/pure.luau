-- Banc tutov7, partie pure (L-934) : consignes du tuto v7 (Shared/TutorialV4), Config/Tutorial.V7, interrupteurs et branchements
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
	print(`banc tutov7 (pur) : {checks} vérification(s), {fails} échec(s)`)
	return
end
local F = "shared/Config/Features.luau"
local S = "server/Services/TutorialService.luau"
local TC = "client/Controllers/TutorialController.luau"
local VC = "client/Controllers/TutorialV4Controller.luau"

---------------------------------------------------------------- interrupteur (partout depuis le 17/12, f0cd3ef2), après TreadmillLevelRobux
check(has(F, "\tTutorialV7 = true,") and has(F, "\tTutorialV7Dev = true,"), "Features : TutorialV7 = true, TutorialV7Dev = true")
check(Features.TutorialV7 == true and Features.TutorialV7Dev == true, "Config/Features chargé : TutorialV7 allumé en PROD et au DEV")
check(V4.On(Features, false, "TutorialV7") == true and V4.On(Features, true, "TutorialV7") == true, "TutorialV7 : PROD et DEV allumés")
check(V4.On({ TutorialV7 = false, TutorialV7Dev = true }, false, "TutorialV7") == false, "TutorialV7 coupé en PROD (retour arrière) : éteint")
do
	local text = SOURCES[F] or ""
	local a = string.find(text, "\tTreadmillLevelRobuxDev = true,", 1, true)
	local b = string.find(text, "\tTutorialV7 = true,", 1, true)
	local c = string.find(text, "\tTutorialV7Dev = true,", 1, true)
	local close = string.find(text, "\n}", c or 1, true)
	check(a ~= nil and b ~= nil and c ~= nil and a < b and b < c and close ~= nil, "Features : bloc TutorialV7 après TreadmillLevelRobux")
end
check(has(S, 'return v5() and auditOn("TutorialV7")'), "TutorialService : v7 = v5 et TutorialV7 (relu à chaque appel)")
check(has(TC, "return v5On() and (Features.TutorialV7 == true or (Features.TutorialV7Dev == true and isDev))"), "TutorialController : v7 = v5 et TutorialV7 (relu à chaque appel)")
check(has(VC, 'local v7 = TutorialV4.On(Features, isDev, "TutorialV5") and TutorialV4.On(Features, isDev, "TutorialV7")'), "TutorialV4Controller : v7 = v5 et TutorialV7 (à chaque passe)")

---------------------------------------------------------------- Config/Tutorial.V7 (textes de la planche v7, écrits à la main)
local C7 = Tutorial.V7
check(C7 ~= nil, "Config/Tutorial.V7 existe")
C7 = C7 or { Texts = {}, Lockpick = {}, Order = {}, Mask = { Screens = {} }, CheckSounds = {} }
check(C7.Texts.BreakWindow == "BREAK THE WINDOW" and C7.Texts.OpenBox == "OPEN THE BOX" and C7.Texts.TakeShelf == "TAKE THE ITEM", "textes : BREAK THE WINDOW, OPEN THE BOX, TAKE THE ITEM")
check(C7.Texts.RunToShop == "RUN TO YOUR SHOP!" and C7.Texts.PlaceFloor == "PLACE IT ON THE FLOOR" and C7.Texts.Treadmill == "RUN ON THE TREADMILL", "textes : RUN TO YOUR SHOP!, PLACE IT ON THE FLOOR, RUN ON THE TREADMILL")
check(C7.Texts.WaitSeconds == "WAIT {n} SECONDS" and C7.Texts.WaitOne == "WAIT 1 SECOND" and C7.Texts.GetCash == "GET ${price}", "textes : WAIT {n} SECONDS, WAIT 1 SECOND, GET ${price}")
check(C7.BonusTime == 1 and C7.CashGainAttribute == "TutorialCashGain" and C7.AutoHoldRetry == 2, "(6) « +$X » 1 s ; (3) mise en main relancée toutes les 2 s")
check(C7.CheckSounds[1] == "UI_Tuto_Check" and C7.CheckSounds[2] == "UI_Click", "(5) tic : UI_Tuto_Check s'il est livré, sinon UI_Click")
do
	local set = {}
	for _, name in C7.Mask.Screens do
		set[name] = true
	end
	check(set.UI_HUD and set.UI_Announce and set.UI_Announcement and set.UI_ZoneBanner and set.UI_EventBanner, "(1) cachés : HUD, annonces (LEGENDARY box), bandeaux de zone et d'événement")
	check(set.UI_TreadmillAd_F2R and set.UI_TreadmillAd and set.UI_StarterPack and set.UI_Rewards and set.UI_NextPurchase, "(1) cachés : pub 2X SPEED du tapis, offres (Starter Pack, Free Gift, Unlocked)")
	check(not set.UI_Hotbar and C7.Mask.Hotbar == "UI_Hotbar", "(1) la barre d'objets à part (montrée quand une case est éclairée)")
	local kept = true
	for _, name in { "UI_Notify", "UI_Toast", "UI_TheftAlert", "UI_Tutorial", "UI_Admin", "UI_Loading", "UI_TutorialObjective", "UI_TutorialGesture", "UI_TutorialFocus", "UI_WeaponShop", "UI_Lockpick", "UI_Unbox", "UI_Chase", "UI_Escape", "UI_PlaceHint" } do
		kept = kept and not set[name]
	end
	check(kept, "(1) jamais cachés : messages du serveur, tuto, boutique d'armes, crochetage, ouverture, poursuite, pose")
end

---------------------------------------------------------------- consignes (Resolve), allumé (v7) et coupé (v5)
local function R(t: { [string]: any }): any
	t.input = t.input or "Keyboard"
	t.reach = t.reach or 8
	return V4.Resolve(t)
end
local seen: { [string]: boolean } = {}
local function R7(t: { [string]: any }): any
	t.v5 = true
	t.v7 = true
	local g = R(t)
	if g.Text ~= "" then
		seen[g.Text] = true
	end
	return g
end
local function C(t: { [string]: any }): any
	t.v5 = true
	return R(t)
end
local g
-- 1 GO TO THE MINI MART (GET CLOSER fusionné), 2 BREAK THE WINDOW (SMASH, KEEP HITTING, SELECT YOUR FISTS fusionnés).
g = R7({ step = 1, targetDistance = 40, storeName = "MINI MART", holdingTool = true })
check(g.Key == "GoToStore" and g.Text == "GO TO THE MINI MART" and g.Sub == nil and V4.Moves(g.Key), `1 : GO TO THE MINI MART, sans « · 42 m », flèche ({g.Text}, {tostring(g.Sub)})`)
g = R7({ step = 1, targetDistance = 12, storeName = "MINI MART", holdingTool = true })
check(g.Text == "GO TO THE MINI MART", `1 : hors de portée, plus de GET CLOSER TO THE GLASS ({g.Text})`)
g = R7({ step = 1, targetDistance = 5, storeName = "MINI MART", holdingTool = false })
check(g.Key == "Smash" and g.Text == "BREAK THE WINDOW" and g.Gui == "Tool", `2 : sans les poings, BREAK THE WINDOW, la case éclairée (plus de SELECT YOUR FISTS) ({g.Text}, {tostring(g.Gui)})`)
g = R7({ step = 1, targetDistance = 5, holdingTool = true })
check(g.Text == "BREAK THE WINDOW" and g.Gui == nil and g.Demo == "Cursor" and g.Sub == nil, `2 : à portée, BREAK THE WINDOW, la main (curseur), sans TAP REPEATEDLY ({tostring(g.Demo)})`)
g = R7({ step = 2, targetDistance = 5, holdingTool = true, hitAccepted = true, sinceHit = 3, input = "Touch" })
check(g.Key == "Smash" and g.Text == "BREAK THE WINDOW" and g.Demo == "Hand", `2 : après un coup, toujours BREAK THE WINDOW (plus de KEEP HITTING) ({g.Text})`)
-- 3 OPEN THE BOX, rien pendant l'ouverture sauf le crochetage, 4 TAKE THE ITEM.
g = R7({ step = 3 })
check(g.Key == "GoToBox" and g.Text == "OPEN THE BOX" and V4.Moves(g.Key), `3 : en marche, OPEN THE BOX (plus de GO TO THE BOX) ({g.Text})`)
g = R7({ step = 3, promptShown = "OpenBox", promptKey = "E", promptAction = "Open", holdReleased = true })
check(g.Key == "OpenBox" and g.Text == "OPEN THE BOX" and g.Demo == "HoldRing", `3 : à l'invite, relâché trop tôt : OPEN THE BOX (plus de KEEP HOLDING) ({g.Text})`)
g = R7({ step = 3, hint = "WaitReveal" })
check(g.Text == "" and g.Gestures == false, `3 : pendant l'ouverture, aucun texte (plus d'OPENING...) ({g.Text})`)
g = R7({ step = 3, hint = "WaitReveal", lockpick = true })
check(g.Key == "Lockpick" and g.Text == "PRESS E IN THE ZONE" and g.Gestures == false, `(8) crochetage au clavier : PRESS E IN THE ZONE ({g.Text})`)
g = R7({ step = 3, hint = "WaitReveal", lockpick = true, input = "Touch" })
check(g.Text == "TAP IN THE ZONE", `(8) crochetage au doigt : TAP IN THE ZONE ({g.Text})`)
g = R7({ step = 3, hint = "WaitReveal", lockpick = true, input = "Gamepad", lockpickKey = "X" })
check(g.Text == "PRESS X IN THE ZONE", `(8) crochetage à la manette : PRESS X IN THE ZONE ({g.Text})`)
g = R7({ step = 3, hint = "GrabItem", itemRarity = "UNCOMMON", itemName = "JELLY DOUBLE-DECKER", promptShown = "TakeShelf" })
check(g.Key == "TakeItem" and g.Text == "TAKE THE ITEM" and g.Sub == nil and g.Demo == "HoldRing", `4 : TAKE THE ITEM, sans « UNCOMMON · … » ({g.Text}, {tostring(g.Sub)})`)
-- 5 RUN TO YOUR SHOP! (RUN TO SAFETY, ITEM SECURED, GO TO YOUR SHOP fusionnés), 6 PLACE IT ON THE FLOOR (plus de sac ni de case).
g = R7({ step = 4, carrying = true })
check(g.Key == "RunToSafety" and g.Text == "RUN TO YOUR SHOP!" and V4.Moves(g.Key), `5 : objet sur la tête : RUN TO YOUR SHOP! (clé RunToSafety : sans voile) ({g.Text})`)
g = R7({ step = 4, secured = true, insideShop = false, doorDistance = 3 })
check(g.Key == "GoToShop" and g.Text == "RUN TO YOUR SHOP!" and g.Quiet == false, `5 : rangé, dehors : RUN TO YOUR SHOP! (plus d'ITEM SECURED), jamais effacé près de la porte ({g.Text})`)
g = R7({ step = 4, insideShop = true, inventoryOpen = true })
check(g.Key == "PlaceFloor" and g.Text == "PLACE IT ON THE FLOOR" and g.Gui == nil, `6 : dans sa boutique, inventaire ouvert : PLACE IT ON THE FLOOR (plus de SELECT YOUR ITEM) ({g.Text})`)
g = R7({ step = 4, insideShop = true, slotKey = "3" })
check(g.Text == "PLACE IT ON THE FLOOR" and g.Gui == nil, `6 : objet dans la barre : PLACE IT ON THE FLOOR, pas la case ({g.Text}, {tostring(g.Gui)})`)
g = R7({ step = 4, insideShop = true })
check(g.Text == "PLACE IT ON THE FLOOR" and g.Gui == nil, `6 : rien en main : PLACE IT ON THE FLOOR (plus d'OPEN YOUR INVENTORY) ({g.Text})`)
g = R7({ step = 4, insideShop = true, placing = true, aimValid = false, input = "Touch" })
check(g.Text == "PLACE IT ON THE FLOOR" and g.Demo == "Hand", `6 : pose refusée : PLACE IT ON THE FLOOR (plus de TRY THE GOLD RING), la main ({g.Text})`)
-- 7 WAIT {n} SECONDS (décompte dans la consigne, ni barre, ni « 3s »).
g = R7({ step = 5, hint = "WaitUnlock", have = 3, need = 5 })
check(g.Key == "Unlocking" and g.Text == "WAIT 3 SECONDS" and g.Sub == nil and g.Progress == nil and g.Lock == nil, `7 : WAIT 3 SECONDS, sans barre ni « 3s » ({g.Text}, {tostring(g.Sub)}, {tostring(g.Progress)})`)
g = R7({ step = 5, hint = "WaitUnlock", have = 2.2, need = 5, marks = true })
check(g.Text == "WAIT 3 SECONDS" and g.Lock == nil, `7 : 2,2 s : WAIT 3 SECONDS (arrondi au-dessus), sans cadenas ({g.Text})`)
g = R7({ step = 5, hint = "WaitUnlock", have = 1, need = 5 })
check(g.Text == "WAIT 1 SECOND", `7 : WAIT 1 SECOND au singulier ({g.Text})`)
g = R7({ step = 5, hint = "WaitUnlock", have = 0.3, need = 5 })
check(g.Text == "WAIT 1 SECOND", `7 : 0,3 s : WAIT 1 SECOND (jamais 0) ({g.Text})`)
-- 8 TAKE YOUR ITEM, 9 DISPLAY YOUR ITEM.
g = R7({ step = 5, hint = "TakeUnlocked", promptShown = "TakeFloor", promptKey = "E", promptAction = "Take" })
check(g.Key == "TakeUnlocked" and g.Text == "TAKE YOUR ITEM" and g.Demo == "Cursor", `8 : TAKE YOUR ITEM, la main ({g.Text})`)
g = R7({ step = 5, hint = "PlaceItem", slotKey = "3" })
check(g.Key == "DisplayItem" and g.Text == "DISPLAY YOUR ITEM" and g.Gui == nil, `9 : objet libre dans le sac : DISPLAY YOUR ITEM (le client le met en main ; plus de SELECT YOUR ITEM) ({g.Text})`)
g = R7({ step = 5, hint = "DisplayUnlocked", heldIncome = 12 })
check(g.Text == "DISPLAY YOUR ITEM" and g.Sub == nil and V4.Moves(g.Key), `9 : DISPLAY YOUR ITEM, sans « $X/s · DISPLAY IT TO EARN » ({tostring(g.Sub)})`)
-- 10 STEP ON THE GREEN PAD.
g = R7({ step = 5, hint = "CollectCash", padReady = 40 })
check(g.Key == "StepOnPad" and g.Text == "STEP ON THE GREEN PAD" and g.Sub == nil, `10 : STEP ON THE GREEN PAD, sans « $X READY » ni « EARNING CASH » ({tostring(g.Sub)})`)
-- 11 RUN ON THE TREADMILL (STEP ON, STAY ON, BACK ON fusionnés), la barre des secondes seulement une fois monté.
g = R7({ step = 6, have = 0, need = 5 })
check(g.Key == "StepOnTreadmill" and g.Text == "RUN ON THE TREADMILL" and g.Sub == nil and g.Progress == nil and V4.Moves(g.Key), `11 : RUN ON THE TREADMILL, sans SPEED HELPS YOU ESCAPE, pas de barre vide ({g.Text})`)
g = R7({ step = 6, have = 2, need = 5, onTreadmill = true, speed = 30 })
check(g.Key == "StayOnTreadmill" and g.Text == "RUN ON THE TREADMILL" and g.Sub == nil and near(g.Progress, 0.4), `11 : sur le tapis : même texte, barre 2/5, sans SPEED ({tostring(g.Progress)})`)
g = R7({ step = 6, have = 2, need = 5 })
check(g.Text == "RUN ON THE TREADMILL" and g.Sub == nil and near(g.Progress, 0.4), `11 : descendu : même texte (plus de BACK ON / 3 SECONDS LEFT) ({g.Text})`)
-- 12 GET $110 (« $X / $110 » et sa barre).
g = R7({ step = 7, hint = "CollectCash", cash = 60, toolPrice = 110, padReady = 0 })
check(g.Key == "CollectMore" and g.Text == "GET $110" and g.Sub == "$60 / $110" and near(g.Progress, 60 / 110) and not V4.Moves(g.Key), `12 : rien sur la plaque : GET $110, « $60 / $110 » et la barre ({g.Text}, {tostring(g.Sub)})`)
g = R7({ step = 7, hint = "CollectCash", cash = 60, toolPrice = 110, padReady = 30 })
check(g.Key == "StepOnPad" and g.Text == "GET $110" and g.Sub == "$60 / $110" and V4.Moves(g.Key), `12 : de l'argent sur la plaque : même texte, la flèche y mène ({g.Text})`)
-- 13 GO TO THE TOOL SHOP (OPEN THE SHOP fusionné), 14 BUY THE PLUNGER.
g = R7({ step = 7, cash = 120, toolPrice = 110, toolName = "PLUNGER" })
check(g.Key == "GoToToolShop" and g.Text == "GO TO THE TOOL SHOP" and V4.Moves(g.Key), `13 : GO TO THE TOOL SHOP ({g.Text})`)
g = R7({ step = 7, cash = 120, toolPrice = 110, toolName = "PLUNGER", promptShown = "Shop", promptKey = "E", promptAction = "Shop" })
check(g.Key == "OpenShop" and g.Text == "GO TO THE TOOL SHOP" and g.Demo == "Cursor", `13 : à l'invite, même texte (plus d'OPEN THE SHOP), la main ({g.Text})`)
g = R7({ step = 7, cash = 120, toolPrice = 110, toolName = "PLUNGER", shopOpen = true })
check(g.Text == "BUY THE PLUNGER" and g.Gui == "Buy", `14 : BUY THE PLUNGER, la carte ({g.Text})`)
-- L-1032 (Cantin 23/12, Features.TutoWhy) : à quoi servent la Speed et l'arme, en petite ligne. Régressions attrapées : phrase
-- hors de son moment, par-dessus « $X / $110 » ou THEN JUMP TO GET OFF, consigne, geste ou barre changés ; coupé : rien.
g = R7({ step = 6, have = 0, need = 5, why = true })
check(g.Text == "RUN ON THE TREADMILL" and g.Sub == "SPEED HELPS YOU ESCAPE" and g.Demo == R7({ step = 6, have = 0, need = 5 }).Demo, `pourquoi : avant le tapis ({tostring(g.Sub)})`)
g = R7({ step = 6, have = 2, need = 5, onTreadmill = true, speed = 30, why = true })
check(g.Text == "RUN ON THE TREADMILL" and g.Sub == "SPEED HELPS YOU ESCAPE" and near(g.Progress, 0.4), `pourquoi : sur le tapis, la barre garde sa place ({tostring(g.Sub)})`)
g = R7({ step = 6, have = 5, need = 5, onTreadmill = true, jumpHint = true, why = true })
check(g.Sub == "THEN JUMP TO GET OFF", `pourquoi : le saut passe avant ({tostring(g.Sub)})`)
g = R7({ step = 4, hint = "NightTrain", have = 0, need = 0, why = true })
check(g.Sub == nil, `pourquoi : la nuit, pas sous le tapis d'attente ({tostring(g.Sub)})`)
g = R7({ step = 7, hint = "CollectCash", cash = 60, toolPrice = 110, padReady = 0, why = true })
check(g.Sub == "$60 / $110", `pourquoi : l'argent garde sa ligne ({tostring(g.Sub)})`)
g = R7({ step = 7, cash = 120, toolPrice = 110, toolName = "PLUNGER", why = true })
check(g.Text == "GO TO THE TOOL SHOP" and g.Sub == "BREAKS WINDOWS FASTER", `pourquoi : vers la boutique ({tostring(g.Sub)})`)
g = R7({ step = 7, cash = 120, toolPrice = 110, toolName = "PLUNGER", promptShown = "Shop", promptKey = "E", promptAction = "Shop", why = true })
check(g.Sub == "BREAKS WINDOWS FASTER" and g.Demo == "Cursor", `pourquoi : à l'invite ({tostring(g.Sub)})`)
g = R7({ step = 7, cash = 120, toolPrice = 110, toolName = "PLUNGER", shopOpen = true, why = true })
check(g.Text == "BUY THE PLUNGER" and g.Sub == nil and g.Gui == "Buy", "pourquoi : écran ouvert, rien par-dessus la carte")
g = R7({ step = 6, have = 2, need = 5, onTreadmill = true, short = true, why = true })
check(g.Sub == "SPEED HELPS YOU ESCAPE", `pourquoi, tuto à 8 consignes : tapis ({tostring(g.Sub)})`)
g = R7({ step = 7, cash = 120, toolPrice = 110, toolName = "PLUNGER", why = true })
check(R7({ step = 7, cash = 120, toolPrice = 110, toolName = "PLUNGER" }).Sub == nil and R7({ step = 6, have = 2, need = 5, onTreadmill = true }).Sub == nil, "pourquoi coupé : aucune petite ligne")
check(Features.TutoWhy == false and Features.TutoWhyDev == true, "TutoWhy : DEV seul")
-- 15 STEAL ANOTHER ITEM (plus de BREAK WINDOWS FASTER ; les consignes 1 à 5 reprises).
g = R7({ step = 10, hint = "BreakFaster", targetDistance = 40 })
check(g.Key == "StealAnother" and g.Text == "STEAL ANOTHER ITEM" and g.Gui == nil, `(7) BreakFaster reçu : STEAL ANOTHER ITEM, jamais BREAK WINDOWS FASTER ({g.Text})`)
g = R7({ step = 10, hint = "StealAnother", targetDistance = 40 })
check(g.Text == "STEAL ANOTHER ITEM" and V4.Moves(g.Key), `15 : loin de la vitrine : STEAL ANOTHER ITEM ({g.Text})`)
g = R7({ step = 10, hint = "StealAnother", targetDistance = 5, holdingTool = true })
check(g.Text == "BREAK THE WINDOW", `15 : à portée : BREAK THE WINDOW (texte 2 repris) ({g.Text})`)
g = R7({ step = 10, hint = "SecondBox" })
check(g.Text == "OPEN THE BOX", `15 : colis : OPEN THE BOX (texte 3 repris) ({g.Text})`)
g = R7({ step = 10, hint = "WaitReveal" })
check(g.Text == "", "15 : ouverture : aucun texte")
g = R7({ step = 10, hint = "GrabItem" })
check(g.Text == "TAKE THE ITEM", `15 : TAKE THE ITEM (texte 4 repris) ({g.Text})`)
g = R7({ step = 10, hint = "CarryHome" })
check(g.Text == "RUN TO YOUR SHOP!", `15 : RUN TO YOUR SHOP! (texte 5 repris) ({g.Text})`)
-- 16 TUTORIAL COMPLETE! et la carte du cadeau (exception à « aucune sous-ligne »).
g = R7({ step = 10, hint = "TutorialComplete", giftName = "Orange Capybara", giftMinutes = 20 })
check(g.Text == "TUTORIAL COMPLETE!" and g.Sub == "GIFT: ORANGE CAPYBARA · UNLOCKS IN 20 MIN", `16 : TUTORIAL COMPLETE! et le cadeau ({tostring(g.Sub)})`)
-- Nuit.
g = R7({ step = 2, hint = "Night" })
check(g.Text == "RUN TO YOUR SHOP!" and g.Key == "RunToSafety", `nuit dans le couloir : RUN TO YOUR SHOP! (plus de RUN TO SAFETY!) ({g.Text})`)
g = R7({ step = 1, hint = "NightTrain" })
check(g.Key == "StepOnTreadmill" and g.Text == "RUN ON THE TREADMILL" and g.Progress == nil and V4.Moves(g.Key), `(8) nuit pendant un vol : RUN ON THE TREADMILL, sans barre (plus de STREET OPENS IN) ({g.Text})`)
-- Règle de la planche : 2 à 5 mots par consigne, en capitales.
do
	local bad = {}
	for text in seen do
		local n = 0
		for _ in string.gmatch(text, "%S+") do
			n += 1
		end
		if n < 2 or n > 5 or string.upper(text) ~= text then
			table.insert(bad, text)
		end
	end
	check(#bad == 0, `chaque consigne v7 : 2 à 5 mots, en capitales ({table.concat(bad, " | ")})`)
	check(not seen["SMASH THE WINDOW!"] and not seen["KEEP HITTING THE GLASS"] and not seen["BREAK WINDOWS FASTER"] and not seen["OPENING..."] and not seen["COLLECT MORE CASH"], "aucun ancien texte fusionné ou retiré")
end
-- Coupé : le v5 d'aujourd'hui, exactement (attentes écrites à la main).
g = C({ step = 2, targetDistance = 5, holdingTool = true, hitAccepted = true, sinceHit = 0.2 })
check(g.Text == "KEEP HITTING THE GLASS", `coupé : KEEP HITTING THE GLASS ({g.Text})`)
g = C({ step = 3, hint = "WaitReveal" })
check(g.Text == "OPENING...", `coupé : OPENING... ({g.Text})`)
g = C({ step = 4, insideShop = true })
check(g.Text == "OPEN YOUR INVENTORY", `coupé : OPEN YOUR INVENTORY ({g.Text})`)
g = C({ step = 5, hint = "WaitUnlock", have = 3, need = 5 })
check(g.Text == "WAIT FOR IT TO UNLOCK" and g.Sub == "3s" and g.Progress ~= nil, `coupé : WAIT FOR IT TO UNLOCK, « 3s » et la barre ({g.Text}, {tostring(g.Sub)})`)
g = C({ step = 7, hint = "CollectCash", cash = 60, toolPrice = 110, padReady = 0 })
check(g.Text == "COLLECT MORE CASH" and g.Sub == "$60 / $110", `coupé : COLLECT MORE CASH ({g.Text})`)
g = C({ step = 10, hint = "BreakFaster" })
check(g.Text == "BREAK WINDOWS FASTER", `coupé : BREAK WINDOWS FASTER ({g.Text})`)
g = C({ step = 6, have = 0, need = 5 })
check(g.Text == "STEP ON THE TREADMILL" and g.Sub == "SPEED HELPS YOU ESCAPE", `coupé : STEP ON THE TREADMILL ({g.Text})`)

---------------------------------------------------------------- (5) rang des consignes : coche à chaque consigne réussie
check(type(V4.V7Rank) == "function", "V7Rank existe")
if type(V4.V7Rank) == "function" then
	check(V4.V7Rank(1, nil, "GoToStore") == 101 and V4.V7Rank(1, nil, "Smash") == 102, "rangs : GO TO (101) < BREAK (102) : coche à la vitrine atteinte")
	check(V4.V7Rank(3, "WaitReveal", "Opening") == 304 and V4.V7Rank(3, "GrabItem", "TakeItem") == 305, "rangs : ouverture (304) < TAKE THE ITEM (305)")
	check(V4.V7Rank(5, "WaitUnlock", "Unlocking") == 508 and V4.V7Rank(5, "TakeUnlocked", "TakeUnlocked") == 509 and V4.V7Rank(5, "DisplayUnlocked", "DisplayItem") == 510, "rangs : WAIT (508) < TAKE YOUR ITEM (509) < DISPLAY (510)")
	check(V4.V7Rank(7, nil, "BuyTool") == 715 and V4.V7Rank(10, "StealAnother", "StealAnother") == 801 and V4.V7Rank(10, "TutorialComplete", "TutorialComplete") == 899, "rangs : BUY (715) < STEAL ANOTHER (801) < TUTORIAL COMPLETE! (899)")
	check(V4.V7Rank(3, "Night", "RunToSafety") == nil and V4.V7Rank(1, "NightTrain", "StepOnTreadmill") == nil and V4.V7Rank(1, "NightClosed", "StreetOpens") == nil, "rangs : jamais de coche la nuit")
	check(V4.V7Rank(2, nil, "Smash") == 202 and V4.V7Rank(3, nil, "GoToBox") == 303, "rangs : retour en arrière (étape 3 → 2 : 303 → 202) : pas de coche")
end

---------------------------------------------------------------- (3) objet à mettre en main
check(type(V4.PickHoldItem) == "function", "PickHoldItem existe")
if type(V4.PickHoldItem) == "function" then
	local guaranteed = Tutorial.GuaranteedItemId
	local items = {
		{ Uid = "a", ItemId = "Z3_ProjecteurGalaxie", AntiTheft = true },
		{ Uid = "b", ItemId = "Z1_CanetteDeSoda", AntiTheft = true },
		{ Uid = "c", ItemId = guaranteed, AntiTheft = true },
		{ Uid = "d", ItemId = "Z1_Free", AntiTheft = nil },
	}
	check(guaranteed ~= "Z1_CanetteDeSoda" and V4.PickHoldItem(items, true) == "c", `sous antivol : l'objet du tuto ({guaranteed}) d'abord`)
	check(V4.PickHoldItem({ items[1], items[2] }, true) == "b", "sans l'objet du tuto : le premier, jamais le cadeau de fin")
	check(V4.PickHoldItem({ items[1] }, true) == nil, "le cadeau de fin seul : rien (long antivol)")
	check(V4.PickHoldItem(items, false) == "d", "objet libre (PlaceItem) : le libre")
	check(V4.PickHoldItem(nil, true) == nil, "inventaire pas lu : rien")
end

---------------------------------------------------------------- L-932 (c) : flèche de bord jamais en bas, chevrons jamais sous les pieds
do
	-- 800 × 400, cible droit derrière la caméra, un peu au-dessus : coupé, la flèche en bas de l'écran (y 0,94).
	local x0, y0 = V4.EdgePoint(400, 100, -5, 800, 400)
	check(near(x0, 0.5) and near(y0, 0.94), `coupé : cible derrière, la flèche en bas ({tostring(x0)}, {tostring(y0)})`)
	local x1, y1, a1 = V4.EdgePoint(400, 100, -5, 800, 400, true)
	check(near(x1, 0.94) and near(y1, 0.5) and near(a1, 0), `v7 : cible derrière, sur le côté droit à mi-hauteur, pointe à droite ({tostring(x1)}, {tostring(y1)}, {tostring(a1)})`)
	local x2, y2, a2 = V4.EdgePoint(600, 100, -5, 800, 400, true)
	check(near(x2, 0.06) and near(y2, 0.5) and near(a2, 180), `v7 : derrière, à droite de l'axe : tourner à gauche ({tostring(x2)}, {tostring(a2)})`)
	local _, y3 = V4.EdgePoint(400, 900, 5, 800, 400, true)
	check(near(y3, 0.55), `v7 : devant mais sous l'écran : remontée à 0,55 au-dessus des contrôles ({tostring(y3)})`)
	local _, y4 = V4.EdgePoint(400, 900, 5, 800, 400)
	check(near(y4, 0.94), `coupé : devant sous l'écran, en bas comme avant ({tostring(y4)})`)
	check(V4.EdgePoint(400, 200, 5, 800, 400, true) == nil, "v7 : cible à l'écran : pas de flèche de bord")
end
local function extract(name: string, fname: string): any
	local text = SOURCES[name] or ""
	local s = string.find(text, "local function " .. fname .. "(", 1, true)
	if s == nil then
		return nil
	end
	local e = string.find(text, "\nend\n", s, true)
	if e == nil then
		return nil
	end
	local fn = loadstring(string.sub(text, s, e + 4) .. "\nreturn " .. fname, fname)
	if fn == nil then
		return nil
	end
	local okFn, result = pcall(fn)
	return if okFn then result else nil
end
local groundLayout = extract(VC, "groundLayout")
check(type(groundLayout) == "function", "groundLayout extrait de TutorialV4Controller")
if type(groundLayout) == "function" then
	local G5 = Tutorial.V5.Ground
	check(#groundLayout(7, G5, true) == 0, "v7 : cible à 7 studs (dernier chevron à moins de 3 studs) : aucun chevron sous les pieds")
	check(#groundLayout(7, G5) == 1, "coupé : cible à 7 studs : 1 chevron, comme avant")
	check(#groundLayout(8, G5, true) == 1 and near(groundLayout(8, G5, true)[1], 3), "v7 : cible à 8 studs : 1 chevron à 3 studs")
	check(#groundLayout(30, G5, true) == 6, "v7 : cible à 30 studs : 6 chevrons, comme avant")
end

---------------------------------------------------------------- branchements (sources)
-- (1) masque v7.
-- Cantin (18/12, Features.TutoHotbarOnSafe) : forme v7 / v7bar inchangée, remplacée par v7safe une fois la barre vue en zone safe
-- (banc tutohotbar).
check(has(VC, "local shape = if result.Gui == \"Tool\" or result.Gui == \"Item\" then \"v7bar\" else \"v7\"") and has(VC, "setTutorialMask(step > 0, if V7S.SafeBarSeen then \"v7safe\" else shape)"), "(1) masque v7 pendant le tuto, barre d'objets seulement quand une case est éclairée")
check(has(VC, "pcall(hudMask.Push, spec.Key, { HideScreens = screens })") and has(VC, "table.insert(screens, Tutorial.V7.Mask.Hotbar)"), "(1) masque inverse : les écrans de V7.Mask (et la barre), clé Tutorial")
check(has(VC, "setTutorialMask(fix and step > 0)"), "(1) coupé : le masque du correctif v5 comme avant")
check(has(VC, "V7S.Rank, V7S.HoldUntil, V7S.BonusUntil = nil, 0, 0"), "(1) fin du tuto : état v7 remis (et le masque retiré par hideAll)")
-- (3) mise en main.
check(has(VC, "pcall(api.HoldItem, uid)") and has(VC, "TutorialV4.PickHoldItem(") and has(VC, "V7S.AutoAt = clock + Tutorial.V7.AutoHoldRetry"), "(3) objet mis en main et mode pose lancé (InventoryController.HoldItem), relancé toutes les 2 s")
-- (4) décompte sans transition.
check(has(VC, 'instant = result.Key == "Unlocking" and V7S.Key == "Unlocking"') and has(VC, "wantText(shownText, shownSub, clock, instant)"), "(4) WAIT {n} SECONDS change sans fondu")
-- (5) coche et tic.
check(has(VC, "TutorialV4.V7Rank(step, hint, result.Key)") and has(VC, "V7S.HoldUntil = clock + V4.CheckTime") and has(VC, "for _, name in Tutorial.V7.CheckSounds do"), "(5) coche 0,6 s et tic à chaque consigne réussie, l'ancienne gardée")
check(has(VC, "shownText, shownSub, instant = V7S.HoldText, V7S.HoldSub, false"), "(5) la consigne suivante seulement après la coche")
-- (6) « +$X » sur la plaque.
check(has(S, "player:SetAttribute(Tutorial.V7.CashGainAttribute, amount)"), "(6) serveur : le gain réel du premier encaissement (attribut)")
check(has(VC, '"ObjectiveBonus"') and has(VC, "UDim2.fromScale((at.X - origin.X) / parent.AbsoluteSize.X"), "(6) ObjectiveBonus de Clément posé sur la plaque (Scale)")
-- L-1037 (attente changée exprès, Clément 24/12 : sa coche fait 24 px) : une seule taille en pixels, celle de CheckIcon (V7S.PlaceCheck).
do
	local pixels = 0
	for _ in string.gmatch(SOURCES[VC], "fromOffset") do pixels += 1 end
	check(pixels == 1 and has(VC, "\tcheck.Size = UDim2.fromOffset(size, size)\n"), `aucune taille ni position en pixels (fromOffset), sauf la coche de Clément ({pixels})`)
end
-- (7) BreakFaster.
check(has(S, "and not v7() then -- L-934 (7)") and has(S, "if not v7() then\n\t\t\tsend(session, session.step, \"BreakFaster\", nil)"), "(7) serveur : plus de BreakFaster avec le v7")
-- (8) nuit.
check(has(S, 'return "NightTrain", machinePoint(session.player, TREADMILL_TAG)') and has(S, "hint, target = v7Night(session, hint, target) -- L-934 (8)"), "(8) serveur : la nuit, le tapis (NightTrain)")
check(Tutorial.V4.World.NightTrain ~= nil and Tutorial.V4.World.NightTrain.Tag == "Treadmill", "(8) rectangle sur le tapis pendant NightTrain")
check(has(VC, 'local pick = stateOf("LockpickController")') and has(VC, "ctx.lockpick = pick ~= nil and pick.Open == true"), "(8) crochetage lu sur LockpickController")
-- L-932 (b), (c) et reprise.
check(has(TC, "if high.X - low.X < V7_MIN_RECT or high.Y - low.Y < V7_MIN_RECT then") and has(TC, "low = Vector2.new(math.max(minX, 0), math.max(minY, 0))"), "(b) rectangle ramené dans l'écran (v7)")
check(has(VC, "camera.ViewportSize.X, camera.ViewportSize.Y, v7)") and has(VC, "groundLayout(flat.Magnitude, GROUND, wanted.v7)"), "(c) flèche de bord et chevrons : règle v7")
check(has(S, "stored = v7Stored(session, data)"), "reprise : un ancien objet sous antivol ne fait plus sauter à l'étape 4 (v7Stored)")
-- Rien de neuf sans l'interrupteur : chaque branche v7 du serveur passe par v7().
do
	local n = 0
	for _ in string.gmatch(SOURCES[S] or "", "v7%(%)") do
		n += 1
	end
	check(n >= 6, `TutorialService : branches gardées par v7() ({n})`)
end

print(`banc tutov7 (pur) : {checks} vérification(s), {fails} échec(s)`)
