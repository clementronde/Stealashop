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

---------------------------------------------------------------- interrupteurs (partout depuis le 17/12, f0cd3ef2 : plus aucune différence entre DEV et PROD)
for _, name in { "TutorialV5", "PlaceIncomeFlyOff" } do
	check(has(F, `\t{name} = true,`) and has(F, `\t{name}Dev = true,`), `Features : {name} = true, {name}Dev = true`)
	check(Features[name] == true and Features[name .. "Dev"] == true, `Config/Features chargé : {name} allumé en PROD et au DEV`)
	check(V4.On(Features, false, name) == true and V4.On(Features, true, name) == true, `{name} : PROD et DEV allumés`)
	check(V4.On({ [name] = false, [name .. "Dev"] = true }, false, name) == false, `{name} coupé en PROD (retour arrière) : éteint`)
end
-- Bloc après ClickToPlaceDev, dans cet ordre (14/12 : plus « en fin de table », d'autres blocs viennent après ; copie .avant-ordre).
do
	local text = SOURCES[F] or ""
	local a = string.find(text, "\tClickToPlaceDev = true,", 1, true)
	local b = string.find(text, "\tTutorialV5 = true,", 1, true)
	local c = string.find(text, "\tPlaceIncomeFlyOffDev = true,", 1, true)
	check(a ~= nil and b ~= nil and c ~= nil and a < b and b < c, "Features : bloc TutorialV5 puis PlaceIncomeFlyOff après ClickToPlace")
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
check(C5.SecondStealTimeout == 300 and C5.CompleteTime == 4, "(7) second vol : 300 s au plus ; (8) message 4 s (L-938)")
check(C5.Gift.ItemId == "Z3_ProjecteurGalaxie" and C5.Gift.LockSeconds == 900, "(8) objet offert : le Galaxy Projector, 900 s (15 min, L-940)")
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
check(has(GC, "if GainController._placeIncomeFlyOff() then"), "(9) le vol du « +$X/s » coupé à la pose (allumé)")
check(has(GC, "if #arrived == 0 or INCOME_FLY == nil or isChased() then"), "(9) l'éclat de la pose reste joué (L-466)")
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

---------------------------------------------------------------- L-905, correctif du 14/12 soir (Features.TutorialV5Fix)
-- Clément au format téléphone (844 × 390) : chevrons sur le joueur, rectangle et main 58 px trop haut, rectangle de la boutique
-- trop bas, trop d'éléments à l'écran. Attentes en littéraux ; les calculs testés sont extraits des sources (pas recopiés).
local HM = "client/Controllers/UI/HudMask.luau"
local function extract(name: string, fname: string, prelude: string?, arg: any?): any
	local text = SOURCES[name] or ""
	local s = string.find(text, "local function " .. fname .. "(", 1, true)
	if s == nil then
		return nil
	end
	local e = string.find(text, "\nend\n", s, true)
	if e == nil then
		return nil
	end
	local chunk = (prelude or "") .. string.sub(text, s, e + 4) .. "\nreturn " .. fname
	local fn = loadstring(chunk, fname)
	if fn == nil then
		return nil
	end
	local ok, result = pcall(fn, arg)
	return if ok then result else nil
end
-- Interrupteur.
check(has(F, "\tTutorialV5Fix = true,") and has(F, "\tTutorialV5FixDev = true,"), "Features : TutorialV5Fix = true, TutorialV5FixDev = true")
check(Features.TutorialV5Fix == true and Features.TutorialV5FixDev == true, "Config/Features chargé : TutorialV5Fix allumé en PROD et au DEV")
check(V4.On(Features, false, "TutorialV5Fix") == true and V4.On(Features, true, "TutorialV5Fix") == true, "TutorialV5Fix : PROD et DEV allumés")
check(V4.On({ TutorialV5Fix = false, TutorialV5FixDev = true }, false, "TutorialV5Fix") == false, "TutorialV5Fix coupé en PROD (retour arrière) : éteint")
check(has(TC, "return v5On() and (Features.TutorialV5Fix == true or (Features.TutorialV5FixDev == true and isDev))"), "TutorialController : correctif = v5 et TutorialV5Fix (relu à chaque appel)")
check(has(VC, 'local fix = v5 and TutorialV4.On(Features, isDev, "TutorialV5Fix")'), "TutorialV4Controller : correctif = v5 et TutorialV5Fix (à chaque passe)")
-- Config/Tutorial.V5 (valeurs de TUT-002 v6, « plus gros, plus serrés »).
local G5, A5, M5 = C5.Ground, C5.Arrow3D, C5.Mask
check(G5 ~= nil and G5.Asset == "FX_Tuto_GroundArrows" and G5.Max == 14 and G5.Lead == 3 and G5.Spacing == 4 and G5.EndGap == 5, "(1) chevrons : FX_Tuto_GroundArrows, 14 au plus, 3 / 4 / 5 studs")
check(G5 ~= nil and near(G5.TipOffset, 1.38) and G5.WaveSpeed == 2 and near(G5.Lift, 0.05) and G5.RayUp == 6 and G5.RayDown == 20, "(1) chevrons : pointe à 1,38, vague 2/s, 0,05 au-dessus du sol, rayon 6 → 20")
check(A5 ~= nil and A5.Asset == "FX_Tuto_Arrow3D" and near(A5.Hover, 3.5) and near(A5.Bounce, 0.8) and near(A5.Period, 0.9) and A5.PointHeight == 2, "(1) flèche rouge : FX_Tuto_Arrow3D, 3,5 au-dessus, rebond 0,8 en 0,9 s")
check(M5 ~= nil and M5.Key == "Tutorial" and M5.Screen == "UI_HUD", "(4) masque Tutorial sur UI_HUD")
do
	local wantedNames = { "AdminButton", "LeftRail", "LeftRailTouch", "RightRail", "RightRailTouch" }
	local okList = M5 ~= nil and #M5.Hide == #wantedNames
	for i, name in wantedNames do
		okList = okList and M5.Hide[i] == name
	end
	check(okList, "(4) cachés : AdminButton, LeftRail, LeftRailTouch, RightRail, RightRailTouch")
end
check(C5.WholeHeight == 14, "(3) coupé : le plafond de 14 studs reste lu")

-- (1) pose des chevrons (groundLayout, groundFade de TutorialV4Controller, exécutés).
local groundLayout = extract(VC, "groundLayout")
check(type(groundLayout) == "function", "(1) groundLayout extrait de TutorialV4Controller")
if type(groundLayout) == "function" then
	local function same(list: { number }, expected: { number }): boolean
		if #list ~= #expected then
			return false
		end
		for i, v in expected do
			if not near(list[i], v) then
				return false
			end
		end
		return true
	end
	local a = groundLayout(30, G5)
	check(same(a, { 3, 7, 11, 15, 19, 23 }), `(1) cible à 30 studs : 6 chevrons, pointes à 3, 7, … 23 ({table.concat(a, ",")})`)
	local b = groundLayout(100, G5)
	check(#b == 14 and near(b[1], 3) and near(b[14], 55), `(1) cible à 100 studs : 14 au plus (3 à 55) ({#b})`)
	local c = groundLayout(7, G5)
	check(same(c, { 2 }), `(1) cible à 7 studs : 1 chevron, pointe à 2 (pas au-delà de 7 − 5) ({table.concat(c, ",")})`)
	local d = groundLayout(12, G5)
	check(same(d, { 3, 7 }), `(1) cible à 12 studs : pointes à 3 et 7 ({table.concat(d, ",")})`)
end
local groundFade = extract(VC, "groundFade")
check(type(groundFade) == "function", "(1) groundFade extrait de TutorialV4Controller")
if type(groundFade) == "function" then
	check(near(groundFade(0, 0, 6, 2), 0), "(1) vague : chevron 0 à t = 0, pleinement net (0)")
	check(near(groundFade(1, 0, 6, 2), 0.5), "(1) vague : chevron 1 à t = 0, estompé (0,5)")
	check(near(groundFade(1, 0.5, 6, 2), 0), "(1) vague : la crête atteint le chevron 1 à t = 0,5 s (vers la cible)")
	check(near(groundFade(0, 0.25, 6, 2), 0.125), "(1) vague : chevron 0 à t = 0,25 s (phase 0,5, clarté 0,75) : 0,125")
end
-- (1) branchements : modèles de Clément clonés dans la caméra, ligne d'écran et flèche sur la cible seulement sans eux.
check(has(VC, "local groundAsset = if fix then fxAsset(GROUND.Asset) else nil") and has(VC, "local arrowAsset = if fix then fxAsset(ARROW3D.Asset) else nil"), "(1) modèles lus seulement avec le correctif")
check(has(VC, "if onTarget and root and target and groundAsset == nil then"), "(1) ligne d'écran (TutorialPathV4) seulement sans FX_Tuto_GroundArrows (coupé : comme avant)")
check(has(VC, "if onTarget and arrowAsset ~= nil then") and has(VC, "targetArrowShown = onTarget and arrowAsset == nil"), "(1) flèche d'écran sur la cible remplacée par la flèche du monde ; flèche de bord gardée")
check(has(VC, "local parent = if template then worldFolder() else nil") and has(VC, "chevron.model.Parent = parent"), "(1) copies dans le dossier de la caméra (rien de répliqué)")
check(has(VC, "hit.Position + hit.Normal * GROUND.Lift - dir * GROUND.TipOffset") and has(VC, "CFrame.lookAt(at, at + dir, hit.Normal)"), "(1) chevron posé au sol (rayon), pointe vers la cible")
check(has(VC, "placeGround(clock, still)") and has(VC, "placeArrow3d(clock, still)"), "(1) posés à chaque image (animate)")
check(has(VC, "Arrow3d.GroundWanted, Arrow3d.Wanted = nil, nil -- L-905 correctif (1)") and has(VC, "hide3d()"), "(1) tout retiré quand le tuto se cache")

-- (2) rectangle et main : AbsolutePosition des deux écrans (focusTopLeft de TutorialController, exécuté).
local Vec2MT = {}
local function v2(x: number, y: number)
	return setmetatable({ X = x, Y = y }, Vec2MT)
end
Vec2MT.__add = function(p, q)
	return v2(p.X + q.X, p.Y + q.Y)
end
Vec2MT.__sub = function(p, q)
	return v2(p.X - q.X, p.Y - q.Y)
end
local focusTopLeft = extract(TC, "focusTopLeft", "local Vector2 = ...\n", { new = v2 })
check(type(focusTopLeft) == "function", "(2) focusTopLeft extrait de TutorialController")
if type(focusTopLeft) == "function" then
	-- 844 × 390, SELECT YOUR FISTS : case des poings à y 236 de la fenêtre, donc AbsolutePosition y 178 (repère sous la barre de
	-- 58 px) ; UI_TutorialFocus ignore la barre : son origine absolue est à y -58. Marge de Focus : 6 px.
	local p = focusTopLeft(v2(310, 178), 6, v2(0, -58))
	check(near(p.X, 304) and near(p.Y, 230), `(2) téléphone : rectangle à y 230 = case 236 − 6 (avant : 172) ({p.X}, {p.Y})`)
	-- PC 1366 × 710 et 1920 × 1022 : même barre de 58 px, même calcul ; un écran qui garde la barre (origine 0) ne bouge pas.
	local q = focusTopLeft(v2(640, 600), 6, v2(0, -58))
	check(near(q.Y, 652), `(2) PC : case à y 658 de la fenêtre (absolu 600) → rectangle à 652 ({q.Y})`)
	local r = focusTopLeft(v2(640, 600), 6, v2(0, 0))
	check(near(r.X, 634) and near(r.Y, 594), `(2) écran de Focus qui garde la barre : position absolue − marge ({r.X}, {r.Y})`)
	local s = focusTopLeft(v2(100, 50), 6, v2(44, -58))
	check(near(s.X, 50) and near(s.Y, 102), `(2) encoche (origine décalée à gauche de 44 px) prise en compte ({s.X}, {s.Y})`)
end
check(has(TC, "if fixOn() then\n\t\ttopLeft = focusTopLeft(button.AbsolutePosition, margin, screen.AbsolutePosition)"), "(2) placeFocus : focusTopLeft avec le correctif")
check(has(TC, "local offset = if v5On() then offsetIn(button, screen) else insetOf(button)"), "(2) coupé : l'ancien calcul reste")
check(has(TC, "if fixOn() then (parent :: GuiObject).AbsolutePosition - screen.AbsolutePosition else (parent :: GuiObject).AbsolutePosition"), "(2) parent de Focus compté depuis l'origine de l'écran (correctif)")
check(has(TC, "local center = buy.AbsolutePosition + (if fix then Vector2.zero else offsetIn(buy, screen)) + buy.AbsoluteSize / 2"), "(2) flèche Pointer : même repère que Focus (correctif)")
check(has(VC, "local origin: Vector2 = if gesture.root then gesture.root.AbsolutePosition else gesture.gui.AbsolutePosition") and has(VC, "px = guiTarget.AbsolutePosition + guiTarget.AbsoluteSize / 2 - origin"), "(2) main : centre de l'élément moins l'origine de Root (correctif)")
check(has(VC, "elseif guiTarget then\n\t\t\t\tpx = screenPoint(guiTarget, gesture.gui)"), "(2) coupé : la main comme avant (screenPoint)")

-- (3) toute la hauteur de la boutique.
check(has(TC, "if whole and not fixOn() and (size :: Vector3).Y > Tutorial.V5.WholeHeight then"), "(3) correctif : plus de plafond, la boîte englobante entière ; coupé : 14 studs")

-- (4) HUD allégé pendant le tuto.
check(has(VC, "setTutorialMask(fix and step > 0)"), "(4) masque posé pendant le tuto (étape > 0) avec le correctif seulement")
check(has(VC, "setTutorialMask(false) -- L-905 correctif (4) : le HUD rendu"), "(4) masque retiré quand tout se cache (fin du tuto, interrupteur coupé)")
check(has(VC, "pcall(hudMask.Push, spec.Key, { HideScreens = {}, HideParts = { [spec.Screen] = spec.Hide } })") and has(VC, "pcall(hudMask.Pop, spec.Key)"), "(4) masque inverse : rien d'autre n'est caché")
check(has(HM, "HideParts: { [string]: { string } }?") and has(HM, "hideParts(screen, hideSet) -- L-905"), "(4) HudMask : HideParts (éléments cachés en plus, Visible gardé et rendu)")
check(not has(VC, "AdminService") and not has(VC, "AdminController"), "(4) ADMIN caché par le masque, sans toucher au code de l'admin")

print(`banc tutov5 (pur) : {checks} vérification(s), {fails} échec(s)`)
