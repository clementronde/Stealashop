--!nocheck
-- Banc v29qte (L-953 suite QTE ; Features.UnboxV29Qte / UnboxV29QteDev). PASS, VERBOSE et SOURCES posés par run.sh, faux
-- Roblox d'a53 chargé avant (compléments repris de l953film-banc). Vrais ShelfOpen/V29 (Rendu, PartitionArcade, CadranPC du
-- candidat), ShelfOpen/V29Avant, ShelfOpen/CinemaV29Scene, Config et Shared ; vraies fonctions de RevealController et de LockpickController
-- extraites et jouées avec des faux autour. Attentes en littéraux (Raccord.md de V29-QTE ; CadranPC calculé à la main).
local ON = PASS == "on"

---------------------------------------------------------------- compléments du faux Roblox
local V2MT = { __type = "Vector2" }
local function v2(x, y)
	return setmetatable({ X = x or 0, Y = y or 0 }, V2MT)
end
V2MT.__index = function(v, k)
	if k == "Magnitude" then
		return math.sqrt(v.X * v.X + v.Y * v.Y)
	end
	return nil
end
V2MT.__add = function(a, b) return v2(a.X + b.X, a.Y + b.Y) end
V2MT.__sub = function(a, b) return v2(a.X - b.X, a.Y - b.Y) end
V2MT.__mul = function(a, b)
	if type(a) == "number" then return v2(a * b.X, a * b.Y) end
	if type(b) == "number" then return v2(a.X * b, a.Y * b) end
	return v2(a.X * b.X, a.Y * b.Y)
end
V2MT.__div = function(a, b) return v2(a.X / b, a.Y / b) end
Vector2.new = v2
Vector2.zero = v2(0, 0)
NumberSequenceKeypoint = NumberSequenceKeypoint or { new = function(t, v, e) return { Time = t, Value = v, Envelope = e } end }
do
	-- CFrame:VectorToWorldSpace (rotation seule), absent du faux d'a53.
	local mt = getmetatable(CFrame.new(0, 0, 0))
	local index = mt.__index
	mt.__index = function(c, k)
		if k == "VectorToWorldSpace" then
			return function(self, v)
				return self * v - self.Position
			end
		end
		return index(c, k)
	end
end
PLAYED = {}
Methods.Play = function(self)
	table.insert(PLAYED, { t = now(), name = self.Name, volume = self.Volume, id = self.SoundId, parent = self.Parent and self.Parent.Name })
	self.IsPlaying = true
end
Methods.Stop = function(self) self.IsPlaying = false end
Methods.GetScale = function(self) return rawget(self, "_scale") or 1 end
Methods.ScaleTo = function(self, s)
	local old = rawget(self, "_scale") or 1
	local f = s / old
	local pivot = Methods.GetPivot(self)
	for _, d in self:GetDescendants() do
		if d:IsA("BasePart") then
			local offset = pivot:ToObjectSpace(d.CFrame)
			d.Size = d.Size * f
			d.CFrame = pivot * (CFrame.new(offset.Position * f) * offset.Rotation)
		end
	end
	rawset(self, "_scale", s)
end
do
	-- Une copie garde l'échelle de son gabarit (Model:GetScale), comme Roblox.
	local clone = Methods.Clone
	Methods.Clone = function(self)
		local copy = clone(self)
		if copy ~= nil and rawget(self, "_scale") ~= nil then
			rawset(copy, "_scale", rawget(self, "_scale"))
		end
		return copy
	end
end

-- Arbre du jeu : ReplicatedStorage.Shared (toutes les sources shared/), Controllers/ShelfOpen (CinemaV29Scene, V29).
local sharedRoot = folder(ReplicatedStorage, "Shared")
local dirs = { [""] = sharedRoot }
local function dirFor(path)
	if dirs[path] then
		return dirs[path]
	end
	local parentPath, name = string.match(path, "^(.-)/?([^/]+)$")
	local f = folder(dirFor(parentPath), name)
	dirs[path] = f
	return f
end
for key in SOURCES do
	local rest = string.match(key, "^shared/(.+)%.luau$")
	if rest then
		local dir, name = string.match(rest, "^(.-)/?([^/]+)$")
		moduleScript(dirFor(dir), name, key)
	end
end
function sharedModule(path, side)
	local current = sharedRoot
	for segment in string.gmatch(path, "[^/]+") do
		current = current:FindFirstChild(segment)
	end
	return requireModule(current, side or "client")
end
local controllers = folder(folder(folder(StarterPlayer, "StarterPlayerScripts"), "Client"), "Controllers")
local shelfOpen = folder(controllers, "ShelfOpen")
local sceneModule = moduleScript(shelfOpen, "CinemaV29Scene", "client/Controllers/ShelfOpen/CinemaV29Scene.luau")
local v29Folder = folder(shelfOpen, "V29")
for _, name in { "Rendu", "PartitionArcade", "Sons", "CadranPC" } do
	moduleScript(v29Folder, name, `client/Controllers/ShelfOpen/V29/{name}.luau`)
end
-- L-953 V29-Selection (18/12) : le candidat V29-QTE (Rendu, PartitionArcade) gardé dans V29Qte, UnboxV29Selection coupé
-- par run.sh dans chaque copie ; CadranPC et Sons restent dans V29.
local qteFolder = folder(shelfOpen, "V29Qte")
for _, name in { "Rendu", "PartitionArcade" } do
	moduleScript(qteFolder, name, `client/Controllers/ShelfOpen/V29Qte/{name}.luau`)
end
local avantFolder = folder(shelfOpen, "V29Avant") -- le film d'avant (UnboxV29Qte coupé)
for _, name in { "Rendu", "PartitionArcade" } do
	moduleScript(avantFolder, name, `client/Controllers/ShelfOpen/V29Avant/{name}.luau`)
end
SOURCES["banc/probe"] = "return game"
local clientGame = requireModule(moduleScript(folder(ReplicatedStorage, "Banc"), "Probe", "banc/probe"), "client")
local localPlayer = make("Player", { Name = "Ouvreur", UserId = 1 }, Players)
local playerGui = make("PlayerGui", { Name = "PlayerGui" }, localPlayer)
local character = make("Model", { Name = "Ouvreur" }, Workspace)
local humanoid = make("Humanoid", { Name = "Humanoid" }, character)
make("Part", { Name = "HumanoidRootPart", Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(60, 3, 0) }, character)
localPlayer.Character = character
local playersService = setmetatable({ LocalPlayer = localPlayer }, { __index = Players })
local lighting = folder(ReplicatedStorage, "FauxLighting")
local extra = { Players = playersService, Lighting = lighting }
local oldGetService = clientGame.GetService
clientGame.GetService = function(self, name)
	return extra[name] or oldGetService(self, name)
end
local CAMERA_HOME = CFrame.new(0, 10, 20)
local camera = make("Camera", { Name = "Camera", ViewportSize = Vector2.new(1280, 720), CFrame = CAMERA_HOME, FieldOfView = 70, CameraType = "Enum.CameraType.Custom", CameraSubject = humanoid }, Workspace)
Workspace.CurrentCamera = camera

-- Assets : colis BOX_<Rareté> et BOX_Z2_<Rareté> (Body, Lid), un modèle par objet du catalogue (2 × 3 × 1 studs).
local Items = sharedModule("Config/Items", "client")
local assets = folder(ReplicatedStorage, "Assets")
local boxes = folder(assets, "Boxes")
local function makeBox(name)
	local box = make("Model", { Name = name }, boxes)
	local body = make("Part", { Name = "Body", Size = Vector3.new(2.6, 1.8, 1.5), CFrame = CFrame.new(0, 0.9, 0) }, box)
	local lid = make("Model", { Name = "Lid" }, box)
	lid.PrimaryPart = make("Part", { Name = "LidTop", Size = Vector3.new(2.6, 0.2, 1.5), CFrame = CFrame.new(0, 1.9, 0) }, lid)
	box.PrimaryPart = body
	return box
end
for _, r in { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" } do
	makeBox("BOX_" .. r)
end
for _, r in { "Common", "Uncommon", "Rare" } do
	makeBox("BOX_Z2_" .. r)
end
local itemsFolder = folder(assets, "Items")
for _, item in Items.List do
	if itemsFolder:FindFirstChild(item.Asset) == nil then
		local m = make("Model", { Name = item.Asset }, itemsFolder)
		m.PrimaryPart = make("Part", { Name = "Mesh", Size = Vector3.new(2, 3, 1), CFrame = CFrame.new(0, 1.5, 0), Color = Color3.fromRGB(200, 180, 40) }, m)
	end
end

local FEATURES = sharedModule("Config/Features")
local Scene = requireModule(sceneModule, "client")
local RC = SOURCES["client/Controllers/RevealController.luau"]
local LC = SOURCES["client/Controllers/LockpickController.luau"]
local FX = folder(Workspace, "_RevealFX")
local STORE = make("Model", { Name = "STORE_Z2_NavireSud" }, Workspace)
STORE:SetAttribute("Zone", 2)
local SHELF_BOX = make("Part", { Name = "ShelfBox", Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(40, 3, -4) }, STORE)
SHELF_BOX:SetAttribute("BoxModelZone", 2)
local BASE = CFrame.lookAt(Vector3.new(40, 0, 0), Vector3.new(41, 0, 0))

section("Interrupteur (" .. PASS .. ")")
check(FEATURES.UnboxV29Qte == ON, "UnboxV29Qte = " .. tostring(ON) .. " dans cette passe (allumé aussi en PROD le 18/12 ; la passe off le coupe)")
check(FEATURES.UnboxV29QteDev == ON, "UnboxV29QteDev = " .. tostring(ON) .. " dans cette passe")
check(Scene.QteEnabled() == ON, "CinemaV29Scene.QteEnabled() = " .. tostring(ON) .. " (jeu DEV, UnboxV29 allumé)")

local function screens(name)
	local n = 0
	for _, child in playerGui:GetChildren() do
		if child.Name == name then
			n += 1
		end
	end
	return n
end
local function texts()
	local out = {}
	for _, gui in playerGui:GetChildren() do
		if gui.Name == "OuvertureV29" then
			for _, d in gui:GetDescendants() do
				if d:IsA("TextLabel") and d.Text ~= "" then
					out[d.Text] = true
				end
			end
		end
	end
	return out
end
local function crateIn()
	local root = FX:FindFirstChild("V29Scene")
	return if root then root:FindFirstChild("BOX_Z2_Rare") else nil
end
local function nothingLeft(tag, idle)
	check(screens("OuvertureV29") == 0 and screens("OuvertureV29Fond") == 0 and FX:FindFirstChild("V29Scene") == nil, tag .. " : écran et scène du crochetage ou du film retirés")
	check(HEARTBEAT:ConnectionCount() == idle, tag .. " : aucun pas d'image laissé branché")
end

---------------------------------------------------------------- A. durées du film (Rendu.timeline), PickScale
section("A. durées du film et PickScale")
local function optionsFor(kg, over)
	local input = {
		ItemId = "Z2_Kraken",
		Weight = kg,
		Effect = "",
		Plan = { Steps = { { Rarity = "Rare" } }, Odds = 10000, Luck = 2 },
		Scale = nil,
		Base = BASE,
		Store = STORE,
		Exclude = {},
		ShelfBox = SHELF_BOX,
		Folder = FX,
		Reduced = false,
	}
	for k, v in over or {} do
		input[k] = v
	end
	local ok, options, why = pcall(Scene.Options, input)
	return if ok then options else nil, if ok then why else options
end
if ON then
	-- Tableau de Raccord.md (« Durée du film, hors QTE ») : moins de 10 kg 4,00 ; 10 kg 4,75 ; plus de 10 à 100 kg 6,05 ;
	-- plus de 100 à moins de 10 000 kg 8,60 ; 10 000 kg et plus 14,40.
	for _, case in { { 1.6, 4.00 }, { 9.9, 4.00 }, { 10, 4.75 }, { 50, 6.05 }, { 100, 6.05 }, { 500, 8.60 }, { 9999, 8.60 }, { 10000, 14.40 } } do
		local options, why = optionsFor(case[1])
		check(options ~= nil and options.qte == true and near(options.session.duration, case[2], 1e-9) and near(options.maxSeconds, case[2] + 5, 1e-9),
			`{case[1]} kg : film V29-QTE de {case[2]} s (lu {options and options.session.duration}, {tostring(why)}), plafond client + 5 s`)
		if options then
			options.session.close()
		end
	end
	local options = optionsFor(1.6)
	check(options ~= nil and options.result.PickScale == 1, "sans crochetage (tuto, colis offerts) : PickScale = 1")
	local Rendu = requireModule(qteFolder:FindFirstChild("Rendu"), "client")
	if options then
		local line = Rendu.timeline(options.result)
		check(line.duration == options.session.duration and line.reveal == 2.64, "durée du film = Rendu.timeline(result).duration ; révélation à 2,64 s")
		check(line.sample(0).lift == 1.28 and line.sample(0.32).lift == 0, "le colis part de 1,28 stud en l'air et rejoint le plancher à 0,32 s")
		options.session.close()
	end
	local crate = boxes:FindFirstChild("BOX_Z2_Uncommon")
	local handedOptions = optionsFor(500, { Qte = true, PickScale = 1.32, Crate = crate })
	check(handedOptions ~= nil and handedOptions.result.PickScale == 1.32 and handedOptions.result.ShelfBox == crate, "après le crochetage : PickScale et colis du crochetage repris par le film")
	if handedOptions then
		handedOptions.session.close()
	end
else
	local options = optionsFor(1.6)
	check(options ~= nil and options.qte == false and near(options.session.duration, 2.85, 1e-9), `coupé : le film V29 d'avant (Kraken 1,6 kg : 2,85 s ; lu {options and options.session.duration})`)
	check(options ~= nil and options.result.PickScale == nil, "coupé : aucun PickScale transmis")
	if options then
		options.session.close()
	end
end

---------------------------------------------------------------- B. vraies fonctions de RevealController
local function extract(text, name)
	local s = string.find(text, "\nlocal function " .. name .. "(", 1, true)
	assert(s, "fonction " .. name .. " introuvable")
	local e = string.find(text, "\nend\n", s, true)
	return string.sub(text, s + 1, e + 4)
end
local function typeOf(v)
	local mt = getmetatable(v)
	if type(v) == "table" and type(mt) == "table" and mt.__type then
		return mt.__type
	end
	return type(v)
end
HUD_MASKS = {}
local rec = { v22Options = 0, hidden = 0, shown = 0, said = {} }
local fakeV22 = {
	MaxSeconds = 60,
	Enabled = function() return true end,
	Options = function(input)
		rec.v22Options += 1
		return { base = input.Base }, nil
	end,
	Start = function() return { fini = false, v22b = true } end,
	Stop = function(state) state.fini = true end,
}
local fakeUnbox = { Place = function() return Vector3.new(40, 0, 0), Vector3.new(1, 0, 0) end }
local fakePlan = { parse = function(plan) return plan end }
local scenes, order = {}, {}
local header = table.concat({
	"local Workspace, Enum, localPlayer, CinemaV22Scene, CinemaV29Scene, Unbox, UnboxPlan, Everywhere, taggedIn, SHELF_BOX_TAG, fxFolder, sayOnce, scaleOf, HudMask, Reveal, hideLocal, showHidden, reducedMotion, typeof, scenes, order, musicDuck, stopCinema, stopTrack, stopFocus, startReturn, playSound, Chest, RevealGrow, Shelf, Ceiling, IS_STUDIO = ...",
	"local finished, picksFinished = 0, 0",
	"",
}, "\n")
local body = extract(RC, "takeCamera") .. extract(RC, "giveCamera") .. extract(RC, "releaseOpener") .. extract(RC, "stopV29") .. extract(RC, "finish")
	.. extract(RC, "handOverPick") .. extract(RC, "beginV22") .. extract(RC, "beginV29Pick")
local chunk = assert(loadstring(header .. body .. "return beginV22, finish, beginV29Pick, handOverPick\n", "=RevealController (extrait)"))
local nothing = function() end
local beginV22, finish, beginV29Pick, handOverPick = chunk(Workspace, Enum, localPlayer, fakeV22, Scene, fakeUnbox, fakePlan, nil,
	function() return SHELF_BOX end, "ShelfBox",
	function() return FX end,
	function(key) rec.said[key] = true end,
	function() return nil end,
	{ Push = function(key) HUD_MASKS[key] = true end, Pop = function(key) HUD_MASKS[key] = nil end },
	{ MaskKey = "Reveal", KeepScreens = {}, Sounds = {} },
	function(scene, root) rec.hidden += 1 end,
	function() rec.shown += 1 end,
	function() return false end,
	typeOf, scenes, order, nothing, nothing, nothing, nothing, nothing, nothing, nil, nil, { Forget = nothing }, { SetPending = nothing }, false)

local count = 0
local function newScene(over)
	count += 1
	local scene = {
		id = "R" .. count,
		payload = { ShopId = "STORE_Z2_NavireSud", RevealId = "R" .. count, SlotName = "ShelfSlot_01", Rarity = "Rare", PickLuck = 2, Pick = true },
		store = STORE,
		slot = "ShelfSlot_01",
		opener = true,
		pick = true,
		handed = nil,
		direct = false,
		tutorial = false,
		v29pick = nil,
		connections = {},
		hidden = {},
		created = {},
		cameraTaken = false,
		masked = false,
		t = 0,
		maxT = 0,
	}
	for k, v in over or {} do
		scene[k] = v
	end
	scenes[scene.id] = scene
	table.insert(order, scene.id)
	return scene
end
local function startPick()
	local scene = newScene()
	local ok, err = pcall(beginV29Pick, scene, CFrame.new(40, 3, -4), Vector3.new(1, 0, 0))
	if not ok then
		print("ERREUR beginV29Pick : " .. tostring(err))
	end
	return scene
end
local function filmAfter(id, handed, kg)
	local scene = newScene({ pick = false, handed = handed })
	scene.id = id
	scene.payload = { ShopId = "STORE_Z2_NavireSud", RevealId = id, SlotName = "ShelfSlot_01", Plan = { Steps = { { Rarity = "Rare" } }, Odds = 10000, Luck = 8 }, ItemId = "Z2_Kraken", Weight = kg, Mutation = "" }
	scenes[id] = scene
	local ok, err = pcall(beginV22, scene, CFrame.new(40, 3, -4), Vector3.new(1, 0, 0))
	if not ok then
		print("ERREUR beginV22 : " .. tostring(err))
	end
	return scene
end

local idle = HEARTBEAT:ConnectionCount()
if not ON then
	section("B. coupé : crochetage de Reveal/Unbox, comme avant")
	local scene = startPick()
	check(scene.v29pick == nil and scene.cameraTaken == false and screens("OuvertureV29") == 0 and HUD_MASKS.Reveal == nil, "coupé : aucun crochetage V29 (scène de Reveal/Unbox), caméra et HUD non pris")
	check(HEARTBEAT:ConnectionCount() == idle, "coupé : aucun pas d'image branché")
	finish(scene, "banc")
else
	section("B. crochetage V29 de l'ouvreur")
	local scene = startPick()
	local state = scene.v29pick
	check(state ~= nil and scene.stage == "V29Pick" and scene.cameraTaken == true and HUD_MASKS.Reveal == true, "crochetage V29 commencé : caméra et HUD pris par la scène")
	check(rec.hidden == 2, "perso et colis du rayon cachés en local, comme pendant le film (lu " .. rec.hidden .. ")")
	check(screens("OuvertureV29") == 1 and screens("OuvertureV29Fond") == 0 and texts()["×2 LUCK"] == true, "un écran de crochetage, sans fond, cumul « ×2 LUCK » (luck de base)")
	check(camera.CameraType == "Enum.CameraType.Scriptable" and camera.FieldOfView == 44, "caméra du crochetage de Clément (champ de vision 44)")
	check(crateIn() ~= nil and near(crateIn():GetScale(), 1, 1e-9), "colis de la zone (BOX_Z2_Rare) en l'air, taille 1")
	-- Série la plus longue 8,86 s (v22fixes, D2) + filet serveur 2 s + roue 1,4 s : la scène ne finit pas avant le serveur.
	check(scene.maxT >= 8.86 + 2 + 1.4, "plafond client de la scène au-delà de la série la plus longue, du filet et de la roue (lu " .. tostring(scene.maxT) .. ")")
	local Pick = Scene
	-- Réussite 1 : +8 % en 0,24 s, cumul affiché.
	Pick.PickLuck(state, 3.5, 1)
	advance(0.12)
	local mid = state.ratio
	advance(0.3)
	check(mid > 1 and mid < 1.08 and near(state.ratio, 1.08, 1e-9) and texts()["×3.5 LUCK"] == true, `réussite 1 : colis ×1,08 au bout de 0,24 s (à mi-chemin {mid}), « ×3.5 LUCK »`)
	-- Paire plus ancienne ou répétée : ignorée (jamais déduite du numéro du test).
	Pick.PickLuck(state, 2, 0)
	advance(0.3)
	check(state.hits == 1 and near(state.ratio, 1.08, 1e-9) and texts()["×3.5 LUCK"] == true, "paire plus ancienne (0 réussite) ignorée")
	-- Raté : rien n'arrive du serveur, rien ne bouge.
	advance(1)
	check(near(state.ratio, 1.08, 1e-9) and texts()["×3.5 LUCK"] == true, "raté : cumul et taille inchangés")
	Pick.PickLuck(state, 5, 2)
	advance(0.3)
	Pick.PickLuck(state, 6.5, 3)
	advance(0.3)
	Pick.PickLuck(state, 8, 4)
	advance(0.3)
	check(near(state.ratio, 1.32, 1e-9) and texts()["×8 LUCK"] == true and near(crateIn():GetScale(), 1.32, 1e-9), "4 réussites : colis ×1,32 (+32 %), « ×8 LUCK »")
	Pick.PickLuck(state, 9.5, 5)
	advance(0.3)
	check(near(state.ratio, 1.32, 1e-9), "5e réussite : la taille reste plafonnée à +32 %")
	local before = crateIn():GetPivot()

	section("C. sortie du crochetage : le film dans la même image")
	local handed = handOverPick(scene.id)
	check(handed ~= nil and near(handed.pickScale, 1.32, 1e-9) and handed.pickBase ~= nil and cfClose(handed.pickBase, BASE, 1e-6) and handed.pickCrate == boxes:FindFirstChild("BOX_Z2_Rare"), "passage : taille 1,32, pied et colis du crochetage rendus au film")
	check(state.fini == true and screens("OuvertureV29") == 0 and FX:FindFirstChild("V29Scene") == nil and scenes[scene.id] == nil, "crochetage fermé avant le film (écran, colis, scène)")
	check(camera.CameraType == "Enum.CameraType.Scriptable" and HUD_MASKS.Reveal == true, "caméra et HUD toujours pris : aucun retour au jeu entre les deux")
	local film = filmAfter(scene.id, handed, 500)
	check(film.v22 ~= nil and film.v22.v29 == true and rec.v22Options == 0, "film V29 lancé (la v22b jamais consultée : réussites jamais rejouées)")
	check(screens("OuvertureV29") == 1 and screens("OuvertureV29Fond") == 1, "première image du film posée dans la même image : un seul écran (celui du film) et son fond")
	local crate = crateIn()
	check(crate ~= nil and near(crate:GetScale(), 1.32, 1e-6) and cfClose(crate:GetPivot(), before, 1e-6), "le film part du colis du crochetage, à sa taille (×1,32) et à sa place en l'air")
	check(near(film.maxT, 8.60 + 5, 1e-9), "500 kg : plafond client = 8,60 s + 5 s (lu " .. tostring(film.maxT) .. ")")
	advance(0.4)
	local fell = crateIn()
	check(fell ~= nil and fell:GetPivot().Position.Y < before.Position.Y - 1, "à 0,4 s : le colis est tombé au sol")
	finish(film, "nouvelle cinématique")
	check(camera.CameraType == "Enum.CameraType.Custom" and camera.CameraSubject == humanoid and HUD_MASKS.Reveal == nil, "fin du film : caméra et HUD rendus")
	nothingLeft("fin du film", idle)

	section("D. sans crochetage (tuto) et annulations")
	local tuto = filmAfter("T1", nil, 1.6)
	local tutoCrate = crateIn()
	check(tuto.v22 ~= nil and tuto.v22.v29 == true and tutoCrate ~= nil and near(tutoCrate:GetScale(), 1, 1e-6) and near(tuto.maxT, 4 + 5, 1e-9), "sans crochetage : film V29-QTE de 4,00 s, colis à la taille 1 (PickScale = 1)")
	finish(tuto, "banc")
	nothingLeft("fin du film du tuto", idle)
	-- Mort pendant le crochetage.
	local dead = startPick()
	check(dead.v29pick ~= nil and screens("OuvertureV29") == 1, "nouveau crochetage V29")
	finish(dead, "mort")
	check(dead.v29pick.fini == true and camera.CameraType == "Enum.CameraType.Custom" and camera.CameraSubject == humanoid and HUD_MASKS.Reveal == nil and cfClose(camera.CFrame, CAMERA_HOME, 1e-6) and camera.FieldOfView == 70, "mort pendant le crochetage : session fermée, caméra (place, champ de vision) et HUD rendus")
	nothingLeft("mort pendant le crochetage", idle)
	check(Scene.PickStop(dead.v29pick) == 1, "fermeture répétée : sans effet")
	-- Caméra du joueur changée pendant le crochetage : la session se ferme d'elle-même.
	local moved = startPick()
	local other = make("Camera", { Name = "Autre", ViewportSize = Vector2.new(1280, 720), CFrame = CAMERA_HOME, FieldOfView = 70, CameraType = "Enum.CameraType.Custom" }, Workspace)
	Workspace.CurrentCamera = other
	advance(0.1)
	check(moved.v29pick.fini == true and screens("OuvertureV29") == 0, "caméra changée : crochetage fermé, écran retiré")
	Workspace.CurrentCamera = camera
	finish(moved, "banc")
	nothingLeft("caméra changée", idle)
	-- RevealController.step finit la scène d'un crochetage fermé tout seul ; RevealPick nourrit le crochetage V29.
	check(string.find(RC, "\t\tif scene.v29pick and scene.v29pick.fini then\n\t\t\tfinish(scene, \"crochetage V29 arrêté\")", 1, true) ~= nil, "RevealController.step : scène finie quand le crochetage V29 s'est fermé seul")
	check(string.find(RC, "\t\tif scene.pick and scene.v29pick and CinemaV29Scene then\n\t\t\tpcall(CinemaV29Scene.PickLuck, scene.v29pick, value, count)", 1, true) ~= nil, "RevealController.Pick : chaque RevealPick (réussites du serveur) va au crochetage V29")
	check(string.find(RC, "\tbeginV29Pick(scene, slotFrame or CFrame.new(at), aisleDir)", 1, true) ~= nil and string.find(RC, "\tif scene.v29pick then\n\t\treturn\n\tend\n\tbeginV22(scene, slotFrame or CFrame.new(at), aisleDir)", 1, true) ~= nil, "RevealController.begin : crochetage V29 d'abord, sinon la suite d'aujourd'hui")
	-- Spectateur : jamais.
	local spect = newScene({ opener = false })
	pcall(beginV29Pick, spect, CFrame.new(40, 3, -4), Vector3.new(1, 0, 0))
	check(spect.v29pick == nil and screens("OuvertureV29") == 0, "spectateur : la scène de crochetage d'aujourd'hui")
	finish(spect, "banc")
end

---------------------------------------------------------------- E. CadranPC dans LockpickController
section("E. roue au clavier (CadranPC)")
local Signal = {}
Signal.__index = Signal
local function signal()
	return setmetatable({ fns = {} }, Signal)
end
function Signal:Connect(fn)
	local fns = self.fns
	fns[fn] = true
	return { Disconnect = function() fns[fn] = nil end }
end
function Signal:Fire()
	for fn in self.fns do
		fn()
	end
end
local KM, TOUCH = "Enum.PreferredInput.KeyboardAndMouse", "Enum.PreferredInput.Touch"
local uis = { PreferredInput = KM, TouchEnabled = false, KeyboardEnabled = true, signals = {} }
function uis:GetPropertyChangedSignal(name)
	self.signals[name] = self.signals[name] or signal()
	return self.signals[name]
end
local function offset(x, y)
	return { kind = "offset", X = x, Y = y }
end
local function node(name, class, size, position, parent)
	local n = { Name = name, ClassName = class, Size = size, Position = position, Parent = parent, children = {} }
	function n:IsA(c)
		return c == self.ClassName or c == "GuiObject"
	end
	function n:FindFirstChild(child)
		return self.children[child]
	end
	parent.children[name] = n
	return n
end
local function newScreen(fallback)
	local s = { Name = "UI_Lockpick", ClassName = "ScreenGui", AbsoluteSize = { X = 1280, Y = 720 }, children = {}, attrs = { CodeFallback = fallback or nil }, signals = {}, Enabled = false, Parent = playerGui }
	function s:IsA(c)
		return c == "ScreenGui"
	end
	function s:FindFirstChild(child)
		return self.children[child]
	end
	function s:GetAttribute(k)
		return self.attrs[k]
	end
	function s:GetPropertyChangedSignal(name)
		self.signals[name] = self.signals[name] or signal()
		return self.signals[name]
	end
	local DIAL_SIZE, DIAL_POS = { kind = "scale", v = 0.34 }, { kind = "scale", v = "droite-bas" }
	node("Dial", "Frame", DIAL_SIZE, DIAL_POS, s)
	for _, name in { "StepLabel", "StepLabelShadow", "ResultLabel", "ResultLabelShadow" } do
		node(name, "TextLabel", { kind = "scale", v = name }, { kind = "scale", v = name }, s)
	end
	local button = node("PressButton", "ImageButton", { kind = "scale", v = "bouton" }, { kind = "scale", v = "bouton" }, s)
	local constraint = { Name = "ValidatedSize", ClassName = "UISizeConstraint", MinSize = { X = 142, Y = 44 }, Parent = button }
	function constraint:IsA(c)
		return c == "UISizeConstraint"
	end
	button.children.ValidatedSize = constraint
	s.original = { size = DIAL_SIZE, position = DIAL_POS, button = button.Size }
	return s
end
local cadranSource = SOURCES["client/Controllers/ShelfOpen/V29/CadranPC.luau"]
local cadranFn = assert(loadstring(cadranSource, "=V29/CadranPC"))
setfenv(cadranFn, setmetatable({
	game = { GetService = function(_, name) assert(name == "UserInputService", name) return uis end },
	UDim2 = { fromOffset = offset },
	Vector2 = { new = function(x, y) return { X = x, Y = y } end },
	Enum = { PreferredInput = { KeyboardAndMouse = KM, Touch = TOUCH, Gamepad = "Enum.PreferredInput.Gamepad" } },
}, { __index = getfenv(1) }))
local CadranPC = cadranFn()
check(type(CadranPC) == "function", "CadranPC de Clément chargé (une fonction)")
local LiveFeatures = sharedModule("LiveFeatures")
local current = { screen = nil }
local openFlag = true
local lockHeader = table.concat({
	"local CadranPC, LiveFeatures, resolveView, openFeatureOn, Enum = ...",
	"local open, view, round, renderConnection, promptsWereEnabled, cadranRestore = false, nil, nil, nil, nil, nil",
	"local CODE_FALLBACK_ATTRIBUTE, PRESS_TEXT_TOUCH, PRESS_TEXT_KEYS, ACTION = \"CodeFallback\", \"TAP!\", \"PRESS E\", \"LockpickPress\"",
	"local UserInputService = { TouchEnabled = false, KeyboardEnabled = true }",
	"local Skin = nil",
	"local function skinOn() return false end",
	"local function ensureRender() end",
	"local function layoutFallback() end",
	"local function spare() end",
	"local function press() end",
	"local function promptService() return nil end",
	"local function restoreArt() end",
	"local Find = { path = function() return nil end }",
	"local Motion = { Activated = function() return { Connect = function() return { Disconnect = function() end } end } end }",
	"local ContextActionService = { BindActionAtPriority = function() end, UnbindAction = function() end }",
	"",
}, "\n")
local lockChunk = assert(loadstring(lockHeader .. extract(LC, "qteOn") .. extract(LC, "close") .. extract(LC, "openView")
	.. "return close, openView, function() return cadranRestore, open end\n", "=LockpickController (extrait)"))
local fakeEnum = { ContextActionPriority = { High = { Value = 2000 } }, UserInputState = { Begin = "Begin" }, KeyCode = { E = "E", ButtonX = "ButtonX" }, ContextActionResult = { Sink = "Sink" } }
local closeView, openView, peek = lockChunk(CadranPC, LiveFeatures, function()
	local s = current.screen
	return { screen = s, needle = {}, zone = {}, button = s.children.PressButton, stepLabel = nil, resultLabel = nil, connections = {} }
end, function() return openFlag end, fakeEnum)
local function geometry(s)
	local dial, button = s.children.Dial, s.children.PressButton
	return dial.Size, dial.Position, button.Size, button.children.ValidatedSize.MinSize
end

local screenA = newScreen(false)
current.screen = screenA
openView()
local dialSize, dialPos, buttonSize, minSize = geometry(screenA)
if ON then
	-- 1280 × 720 : cadran round(clamp(720 × 0,245 ; 104 ; min(320 ; 1280 × 0,27))) = 176 px ; bouton round(176 × 0,80) = 141
	-- × round(141 × 44 / 142) = 44 ; x = floor(min(1280 × 0,84 ; 1280 − 32 − 0,60 × 341)) = 1043 ; y = floor(720 × 0,53) = 381.
	check(dialSize.kind == "offset" and dialSize.X == 176 and dialSize.Y == 176 and dialPos.X == 1043 and dialPos.Y == 381, `clavier : roue de 176 px à droite (x 1043, y 381) ; lus {dialSize.X}, {dialPos.X}, {dialPos.Y}`)
	check(buttonSize.kind == "offset" and buttonSize.X == 141 and buttonSize.Y == 44 and minSize.X == 141 and minSize.Y == 44, "clavier : PRESS E de 141 × 44 px (minimum du bouton suivi)")
	uis.PreferredInput = TOUCH
	uis.signals.PreferredInput:Fire()
	dialSize, dialPos, buttonSize, minSize = geometry(screenA)
	check(dialSize == screenA.original.size and dialPos == screenA.original.position and buttonSize == screenA.original.button and minSize.X == 142 and minSize.Y == 44, "passage au tactile : géométrie de Clément rendue (minimum tactile intact)")
	uis.PreferredInput = KM
	uis.signals.PreferredInput:Fire()
	dialSize = geometry(screenA)
	check(dialSize.kind == "offset" and dialSize.X == 176, "retour au clavier : roue de 176 px")
	openView()
	check(peek() ~= nil, "roue déjà ouverte (test suivant de la série) : CadranPC posé une seule fois")
	closeView()
	dialSize, dialPos, buttonSize, minSize = geometry(screenA)
	local restore, isOpen = peek()
	check(restore == nil and isOpen == false and dialSize == screenA.original.size and dialPos == screenA.original.position and buttonSize == screenA.original.button and minSize.X == 142, "fermeture : géométrie de Clément rendue, plus rien de posé")
	local n = 0
	for _ in uis.signals.PreferredInput.fns do
		n += 1
	end
	check(n == 0, "fermeture : CadranPC ne suit plus le mode d'entrée")
	-- Version grise du code (attribut CodeFallback) : jamais.
	local grey = newScreen(true)
	current.screen = grey
	openView()
	check(geometry(grey) == grey.original.size, "version grise du code : CadranPC jamais posé")
	closeView()
	-- Crochetage de l'antivol (LockpickOnOpen coupé) : jamais.
	openFlag = false
	local antivol = newScreen(false)
	current.screen = antivol
	openView()
	check(geometry(antivol) == antivol.original.size, "crochetage de l'antivol : roue inchangée")
	closeView()
	openFlag = true
else
	check(dialSize == screenA.original.size and dialPos == screenA.original.position and peek() == nil, "coupé : roue de Clément inchangée au clavier")
	closeView()
end

summary("banc v29qte " .. PASS)
