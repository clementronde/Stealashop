--!nocheck
-- Banc l953film (L-953, lot D ; Features.UnboxV29 / UnboxV29Dev). PASS, VERBOSE et SOURCES posés par run.sh, faux Roblox
-- d'a53 chargé avant. Vrais ShelfOpen/V29/Rendu, PartitionArcade, Sons, ShelfOpen/CinemaV29Scene, Config et Shared ; vraies
-- takeCamera, giveCamera, releaseOpener, finish et beginV22 de RevealController, extraites et jouées avec des faux autour
-- (film v22b, Reveal/Unbox, UnboxPlan.parse, HudMask). Attentes en littéraux :
--   durées et repères sonores : tableau de Branchement.md (Kraken 500 kg : révélation 2,64 s, fin 8,60 s, 18 repères ;
--   Kraken 10 000 kg : fin 14,40 s, 24 repères) ; échelles de portage : ses prises (×8 à 500 kg, ×106,667 à 10 000 kg : gros objets 1,5 fois plus petits, Cantin 21/12, ec4c1021) ;
--   gains de la partition (Unlock 0,56) ; identifiant du son Unlock (Sons.luau).
-- L-953 suite : passe tutocoupe = film V29 allumé, UnboxV29TutorialDev coupé (le tuto garde son ancienne ouverture).
local ON = PASS == "on" or PASS == "tutocoupe"
local TUTO = PASS == "on"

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
local v29Modules = {}
for _, name in { "Rendu", "PartitionArcade", "Sons" } do
	v29Modules[name] = moduleScript(v29Folder, name, `client/Controllers/ShelfOpen/V29/{name}.luau`)
end
-- L-953 suite QTE (UnboxV29Qte / UnboxV29QteDev) : V29 porte le candidat V29-QTE (CadranPC compris) ; le film d'avant (lot D)
-- est dans V29Avant, joué quand UnboxV29Qte est coupé. Preuves propres au candidat : v29qte-banc. Arbre d'avant : rien.
if SOURCES["client/Controllers/ShelfOpen/V29Avant/Rendu.luau"] then
	moduleScript(v29Folder, "CadranPC", "client/Controllers/ShelfOpen/V29/CadranPC.luau")
	local avantFolder = folder(shelfOpen, "V29Avant")
	for _, name in { "Rendu", "PartitionArcade" } do
		moduleScript(avantFolder, name, `client/Controllers/ShelfOpen/V29Avant/{name}.luau`)
	end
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

section("Interrupteur (" .. PASS .. ")")
check(FEATURES.UnboxV29 == false, "UnboxV29 = false (coupé par la passe)")
check(FEATURES.UnboxV29Dev == (PASS ~= "off"), "UnboxV29Dev = " .. tostring(PASS ~= "off") .. " dans cette passe")
check(type(Scene) == "table" and Scene.Enabled() == ON, "CinemaV29Scene.Enabled() = " .. tostring(ON))
check(FEATURES.UnboxV29Tutorial == false, "UnboxV29Tutorial = false (coupé par la passe)")
check(FEATURES.UnboxV29TutorialDev == (PASS ~= "tutocoupe"), "UnboxV29TutorialDev = " .. tostring(PASS ~= "tutocoupe") .. " dans cette passe")
check(Scene.TutorialEnabled() == TUTO, "CinemaV29Scene.TutorialEnabled() = " .. tostring(TUTO) .. " (lu avec UnboxV29)")

---------------------------------------------------------------- vraies fonctions de RevealController, faux autour
local function extract(text, name)
	local s = string.find(text, "\nlocal function " .. name .. "(", 1, true)
	assert(s, "fonction " .. name .. " introuvable")
	local e = string.find(text, "\nend\n", s, true)
	return string.sub(text, s + 1, e + 4)
end
-- L-953 suite : vraie tutorialFilmOn de RevealController (qui joue le film V29 dans le tuto).
do
	local tutorialFilmOn = assert(loadstring("local CinemaV29Scene, localPlayer, TUTORIAL_STEP_ATTRIBUTE = ...\n" .. extract(RC, "tutorialFilmOn") .. "return tutorialFilmOn\n", "=RevealController (tutorialFilmOn)"))(Scene, localPlayer, "TutorialStep")
	local other = make("Player", { Name = "Autre", UserId = 2 })
	other:SetAttribute("TutorialStep", 3)
	localPlayer:SetAttribute("TutorialStep", 3)
	check(tutorialFilmOn({ Opener = localPlayer }, nil) == TUTO, "ouvreur dont le tuto est en cours (TutorialStep 3) : film V29 du tuto = " .. tostring(TUTO))
	check(tutorialFilmOn({ Opener = other }, nil) == false, "spectateur d'une ouverture du tuto (autre ouvreur) : jamais, il garde l'ouverture d'aujourd'hui")
	check(tutorialFilmOn({ Opener = localPlayer, Pick = true }, nil) == false, "scène de crochetage du tuto : jamais")
	check(tutorialFilmOn({ Opener = localPlayer }, { lucks = { [0] = 1 } }) == false, "cinématique qui suit un crochetage : jamais (comme aujourd'hui)")
	localPlayer:SetAttribute("TutorialStep", 0)
	check(tutorialFilmOn({ Opener = localPlayer }, nil) == false, "tuto fini (TutorialStep 0) : jamais")
	localPlayer:SetAttribute("TutorialStep", nil)
	check(tutorialFilmOn({ Opener = localPlayer }, nil) == false, "sans tuto (attribut absent) : jamais")
	check(string.find(RC, "\t\ttutorial = tutorialFilmOn(payload, handed), -- L-953 suite\n", 1, true) ~= nil, "RevealController.begin : scene.tutorial = tutorialFilmOn(payload, handed)")
end
local function typeOf(v)
	local mt = getmetatable(v)
	if type(v) == "table" and type(mt) == "table" and mt.__type then
		return mt.__type
	end
	return type(v)
end
HUD_MASKS = {}
local rec
local V22_ON = FEATURES.UnboxCinemaV22 == true or FEATURES.UnboxCinemaV22Dev == true and PASS ~= "prod"
local fakeV22 = {
	MaxSeconds = 60,
	Enabled = function() return V22_ON end,
	Options = function(input)
		rec.v22Options += 1
		return { base = input.Base }, nil
	end,
	Start = function()
		rec.v22Started += 1
		return { fini = false, v22b = true }
	end,
	Stop = function(state)
		if state.fini or state.arrete then
			return -- comme le vrai CinemaV22Scene.Stop : une lecture déjà finie n'est pas touchée
		end
		rec.v22Stopped += 1
		state.fini = true
	end,
}
local STORE = make("Model", { Name = "STORE_Z2_NavireSud" }, Workspace)
local SHELF_BOX = make("Part", { Name = "ShelfBox", Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(40, 3, -4) }, STORE)
SHELF_BOX:SetAttribute("BoxModelZone", 2)
local FX = folder(Workspace, "_RevealFX")
local fakeUnbox = { Place = function() return Vector3.new(40, 0, 0), Vector3.new(1, 0, 0) end }
local fakePlan = { parse = function(plan) return plan end }
-- L-953 suite : faux Reveal/Everywhere (ouvertures sans magasin : caisse exclusive, colis offerts). Coupé par défaut.
EVERY = { on = false, clear = true, spots = 0 }
local LOOSE_BASE = CFrame.lookAt(Vector3.new(40, 0, 0), Vector3.new(40, 0, 1))
local fakeEverywhere = {
	Loose = function(shopId) return shopId == "ExclusiveCrate" end,
	Enabled = function() return EVERY.on end,
	Height = function() return 3 end,
	Spot = function()
		EVERY.spots += 1
		return if EVERY.clear then LOOSE_BASE else nil
	end,
}
local scenes, order = {}, {}
local header = table.concat({
	"local Workspace, Enum, localPlayer, CinemaV22Scene, CinemaV29Scene, Unbox, UnboxPlan, Everywhere, taggedIn, SHELF_BOX_TAG, fxFolder, sayOnce, scaleOf, HudMask, Reveal, hideLocal, showHidden, reducedMotion, typeof, scenes, order, musicDuck, stopCinema, stopTrack, stopFocus, startReturn, playSound, Chest, RevealGrow, Shelf, Ceiling, IS_STUDIO = ...",
	"local finished, picksFinished = 0, 0",
	"",
}, "\n")
local body = extract(RC, "takeCamera") .. extract(RC, "giveCamera") .. extract(RC, "releaseOpener") .. extract(RC, "stopV29") .. extract(RC, "finish") .. extract(RC, "beginV22")
local chunk = assert(loadstring(header .. body .. "return beginV22, finish\n", "=RevealController (extrait)"))
local nothing = function() end
local beginV22, finish = chunk(Workspace, Enum, localPlayer, fakeV22, Scene, fakeUnbox, fakePlan, fakeEverywhere,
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

local sceneCount = 0
local function open(case)
	rec = { v22Options = 0, v22Started = 0, v22Stopped = 0, said = {}, hidden = 0, shown = 0 }
	sceneCount += 1
	local scene = {
		id = "R" .. sceneCount,
		payload = { ShopId = case.shopId or "STORE_Z2_NavireSud", RevealId = (case.prefix or "R") .. sceneCount, Plan = case.plan, ItemId = case.item, Weight = case.kg, Mutation = case.effect },
		store = if case.loose then nil else STORE,
		slot = "ShelfSlot_01",
		opener = case.opener ~= false,
		pick = case.pick == true,
		handed = nil,
		direct = case.direct == true,
		tutorial = case.tutorial == true, -- L-953 suite
		connections = {},
		hidden = {},
		created = {},
		cameraTaken = false,
		masked = false,
		t = 0,
	}
	scenes[scene.id] = scene
	table.insert(order, scene.id)
	local ok, err = pcall(beginV22, scene, CFrame.new(40, 3, -4), Vector3.new(1, 0, 0))
	if not ok then
		print("ERREUR beginV22 : " .. tostring(err))
	end
	return scene, ok
end
local function screen()
	return playerGui:FindFirstChild("OuvertureV29")
end
local function texts()
	local out = {}
	local gui = screen()
	if gui then
		for _, d in gui:GetDescendants() do
			if d:IsA("TextLabel") and d.Text ~= "" then
				out[d.Text] = true
			end
		end
	end
	return out
end
-- Rien du film ne reste : écran, scène, sons, effets de caméra ; caméra du joueur à sa place.
local function clean(tag)
	local fxLeft = 0
	for _, d in camera:GetChildren() do
		fxLeft += 1
	end
	check(screen() == nil and FX:FindFirstChild("V29Scene") == nil and FX:FindFirstChild("V29Sons") == nil and fxLeft == 0, tag .. " : écran, scène, sons et effets de caméra du film retirés")
	check(cfClose(camera.CFrame, CAMERA_HOME, 1e-6) and camera.FieldOfView == 70, tag .. " : caméra à sa place d'avant, champ de vision 70")
end
local function given(tag)
	check(camera.CameraType == "Enum.CameraType.Custom" and camera.CameraSubject == humanoid, tag .. " : caméra rendue au joueur (Custom, sujet = son Humanoid)")
	check(HUD_MASKS.Reveal == nil, tag .. " : HUD rendu (masque retiré)")
end

local KRAKEN = Items.ById.Z2_Kraken
check(KRAKEN ~= nil and KRAKEN.Zone == 2, "catalogue : Z2_Kraken, zone 2 (objet des prises de Clément)")
local function planOf(odds)
	return { Steps = { { Rarity = "Rare" } }, Odds = odds, Luck = 2 }
end
local CASE_500 = { item = "Z2_Kraken", kg = 500, plan = planOf(10000), effect = "" }
local CASE_10000 = { item = "Z2_Kraken", kg = 10000, plan = planOf(32000), effect = "Gold" }

if not ON then
	section("Coupé : la v22b, comme avant")
	local connections = HEARTBEAT:ConnectionCount()
	local scene, ok = open(CASE_500)
	if V22_ON then
		check(ok and rec.v22Options == 1 and rec.v22Started == 1 and scene.v22 ~= nil and scene.v22.v22b == true and scene.v22.v29 == nil, "colis de rayon : film v22b (Options et Start une fois), V29 jamais joué")
		check(scene.maxT == 60 and scene.stage == "V22", "plafond du client de la v22b (60 s)")
		finish(scene, "banc")
		check(rec.v22Stopped == 1, "fin : arrêt du film v22b (CinemaV22Scene.Stop)")
	else
		check(ok and rec.v22Options == 0 and rec.v22Started == 0 and scene.v22 == nil, "v22b éteinte dans ce jeu : aucun film, l'ouverture d'aujourd'hui")
	end
	local n = 0
	for key in rec.said do
		if string.sub(key, 1, 4) == "v29:" then
			n += 1
		end
	end
	check(n == 0 and screen() == nil and FX:FindFirstChild("V29Scene") == nil and #PLAYED == 0 and HEARTBEAT:ConnectionCount() == connections, "V29 jamais consulté : aucun message, écran, scène, son ni pas d'image")
	summary("banc l953film " .. PASS)
	return
end

---------------------------------------------------------------- A. result construit depuis le résultat du serveur
section("A. result depuis RevealStarted")
local function optionsFor(case, over)
	local input = {
		ItemId = case.item,
		Weight = case.kg,
		Effect = case.effect,
		Plan = case.plan,
		Scale = nil,
		Base = CFrame.lookAt(Vector3.new(40, 0, 0), Vector3.new(41, 0, 0)),
		Store = STORE,
		Exclude = {},
		ShelfBox = SHELF_BOX,
		Folder = FX,
		Reduced = false,
	}
	for k, v in over or {} do
		input[k] = v
	end
	return Scene.Options(input)
end
local o500, why500 = optionsFor(CASE_500)
check(o500 ~= nil, "Kraken 500 kg : film V29 possible (" .. tostring(why500) .. ")")
local r = o500.result
check(r.ItemId == "Z2_Kraken" and r.Weight == 500 and r.Zone == 2, "ItemId, Weight et Zone du serveur")
check(r.Odds == 10000 and r.Plan.Odds == 10000 and r.Plan.Luck == 2, "cote finale et plan du serveur (1 sur 10 000, luck 2)")
do
	-- Index attendu, compté à part : objets de la zone 2 en tirage.
	local want = 0
	for _, item in Items.List do
		if item.Zone == 2 and item.DrawWeight > 0 and not item.Exclusive and not item.OutOfDraw and not item.TutorialOnly then
			want += 1
		end
	end
	local sorted, winners, foreign = true, 0, 0
	for i, entry in r.Index do
		local def = Items.ById[entry.Id]
		if def == nil or def.Zone ~= 2 or def.Exclusive or def.OutOfDraw or def.TutorialOnly then
			foreign += 1
		end
		if entry.Id == "Z2_Kraken" then
			winners += 1
		end
		local before = r.Index[i - 1]
		if before and (before.Odds > entry.Odds or (before.Odds == entry.Odds and before.Id >= entry.Id)) then
			sorted = false
		end
	end
	check(#r.Index == want and want >= 9 and foreign == 0, `Index : les {want} objets de la zone 2 en tirage, aucun autre ({#r.Index})`)
	check(sorted, "Index trié par cote croissante puis identifiant")
	check(winners == 1, "gagnant présent une seule fois dans l'Index")
	local first = r.Index[1]
	check(first.Model == itemsFolder:FindFirstChild(Items.ById[first.Id].Asset) and first.DisplayName == Items.ById[first.Id].DisplayName and first.Rarity == Items.ById[first.Id].Rarity, "entrée de l'Index : modèle, nom et rareté du catalogue")
end
check(r.ShelfBox == boxes:FindFirstChild("BOX_Z2_Rare"), "colis : modèle de la zone du colis du rayon (BOX_Z2_Rare, attribut BoxModelZone = 2)")
check(cfClose(r.Base, CFrame.lookAt(Vector3.new(40, 0, 0), Vector3.new(41, 0, 0)), 1e-6) and r.Store == STORE, "Base et Store de l'ouverture")
check(near(r.ScaleAt(500), 8, 1e-6), string.format("ScaleAt(Weight) à 500 kg = ×8, la taille portée (%.4f)", r.ScaleAt(500)))
check(r.Mutation ~= nil and r.Mutation.Size == "Huge" and r.Mutation.Effect == nil, "Mutation : taille du poids (Huge à 500 kg), aucun effet")
check(o500.view.formatOdds(1234) == "1 in 1,234" and o500.view.formatWeight(500) == "500 kg", "formateurs du jeu : « 1 in 1,234 », « 500 kg »")
check(o500.view.cuts == nil and o500.view.observe == nil and type(o500.view.onCue) == "function", "vue : cuts vide, pas d'observe, sons par onCue")
check(near(o500.session.duration, 8.60, 1e-6) and near(o500.session.reveal, 2.64, 1e-6) and near(o500.maxSeconds, 13.60, 1e-6), "film de 500 kg : révélation 2,64 s, fin 8,60 s, plafond du client 13,60 s")
local o10k = optionsFor(CASE_10000)
check(o10k ~= nil and near(o10k.result.ScaleAt(10000), 106.66667, 1e-4), "ScaleAt(Weight) à 10 000 kg = ×106,667, la taille portée")
check(o10k ~= nil and o10k.result.Mutation.Size == "Colossal" and o10k.result.Mutation.Effect == "Gold" and o10k.result.Odds == 32000, "10 000 kg Gold : Mutation { Colossal, Gold }, cote du serveur 32 000")
check(o10k ~= nil and near(o10k.session.duration, 14.40, 1e-6), "film de 10 000 kg : fin 14,40 s")
do
	-- L-953 suite (Cantin 17/12 tard : mutation visible pendant le film) : le modèle du gagnant fourni au film.
	local template = itemsFolder:FindFirstChild(KRAKEN.Asset)
	local function winnerOf(options)
		for _, entry in options.result.Index do
			if entry.Id == "Z2_Kraken" then
				return entry
			end
		end
		return nil
	end
	local gold, plain = winnerOf(o10k), winnerOf(o500)
	check(plain ~= nil and plain.Model == template and gold ~= nil and gold.Model == template, "avec ou sans mutation d'effet : l'Index donne le gabarit (la silhouette du défilement en est tirée aussi)")
	check(near(o10k.result.ScaleAt(10000), 106.66667, 1e-4) and o10k.result.Mutation.Size == "Colossal", "mutation de taille : elle ne passe que par ScaleAt (×106,667, pas doublée)")
	check(template:GetAttribute("MutationEffect") == nil and template:GetAttribute("MutationSize") == nil and not template:HasTag("RevealItem"), "le gabarit d'Assets/Items n'est jamais marqué")
	local others = 0
	for _, entry in o10k.result.Index do
		if entry.Id ~= "Z2_Kraken" and (entry.Model:HasTag("RevealItem") or entry.Model:GetAttribute("MutationEffect") ~= nil) then
			others += 1
		end
	end
	check(others == 0, "les autres objets de l'Index (silhouettes) ne portent aucun effet")
	-- Lecture directe du film : rien de marqué pendant le défilement (silhouette du gagnant comprise), l'objet gagnant à la
	-- révélation (2,64 s), plus rien après la fermeture. Mutation inconnue du catalogue : jamais rien.
	local function marked()
		local list = {}
		for _, d in Workspace:GetDescendants() do
			if d:HasTag("RevealItem") or d:GetAttribute("MutationEffect") ~= nil then
				table.insert(list, d)
			end
		end
		return list
	end
	o10k.session.step(0)
	o10k.session.step(2.5)
	local rolling = FX:FindFirstChild("V29Scene") and FX.V29Scene:FindFirstChild(KRAKEN.Asset)
	check(rolling ~= nil and #marked() == 0, "Gold, 2,5 s (dernier cran du défilement : silhouette noire du gagnant dans la scène) : rien n'est marqué")
	o10k.session.step(2.7)
	local list = marked()
	local shown = list[1]
	check(#list == 1 and shown ~= rolling and shown.Name == KRAKEN.Asset and shown.Parent == FX.V29Scene, "Gold, 2,7 s (révélé) : un seul objet marqué, l'objet gagnant de la scène du film (pas la silhouette)")
	check(shown ~= nil and shown:GetAttribute("MutationEffect") == "Gold" and shown:HasTag("RevealItem") and shown:GetAttribute("MutationSize") == nil, "Gold : attribut MutationEffect = Gold et tag RevealItem (ce que MutationFxController habille), aucune marque de taille")
	o10k.session.step(6)
	check(#marked() == 1 and marked()[1] == shown, "Gold, 6 s : toujours le même objet, marqué une seule fois")
	o10k.session.close()
	check(#marked() == 0 and screen() == nil, "film fermé : aucun objet marqué ne reste dans le jeu")
	local unknown = optionsFor({ item = "Z2_Kraken", kg = 500, plan = planOf(10000), effect = "PasUneMutation" })
	check(unknown ~= nil and unknown.result.Mutation.Effect == nil, "mutation d'effet inconnue du catalogue : écartée (Mutations.Sanitize)")
	unknown.session.step(0)
	unknown.session.step(4)
	check(#marked() == 0, "mutation inconnue, objet révélé : rien n'est marqué")
	unknown.session.close()
	o500.session.close()
end
do
	-- Taille par rareté (Config/DisplaySize, allumée partout) : objet Rare de 3 studs (modèles du banc, médiane 3), minimum 4 studs
	-- → ×4/3, au-dessus de la taille du poids à 1 kg (×0,93).
	check(near(o500.result.ScaleAt(1), 1.3333333, 1e-6), string.format("ScaleAt(1 kg) = ×1,3333 : jamais sous la taille par rareté, comme porté (%.6f)", o500.result.ScaleAt(1)))
	local s0 = o500.result.ScaleAt(0)
	check(s0 > 0 and s0 < math.huge and near(s0, o500.result.ScaleAt(1), 1e-9), "ScaleAt(0) : fini et positif (la taille du poids minimal)")
	local zoned = optionsFor(CASE_500, { Scale = { Zone = 2, Bought = 1 } })
	check(zoned ~= nil and type(zoned.view.formatOdds(1234)) == "string" and string.sub(zoned.view.formatOdds(1234), 1, 5) == "1 in ", "avec l'échelle de zone : cote formatée « 1 in … »")
end

---------------------------------------------------------------- B. ressources manquantes : la v22b
section("B. film impossible (Options nil : la v22b)")
local function refused(tag, case, over, prepare, restore)
	if prepare then
		prepare()
	end
	local options, why = optionsFor(case, over)
	if restore then
		restore()
	end
	check(options == nil and type(why) == "string", tag .. " : nil (" .. tostring(why) .. ")")
end
do
	local model = itemsFolder:FindFirstChild(KRAKEN.Asset)
	refused("modèle du gagnant absent", CASE_500, nil, function() model.Parent = nil end, function() model.Parent = itemsFolder end)
	local sons = v29Modules.Sons
	refused("Sons.luau absent", CASE_500, nil, function() sons.Parent = nil end, function() sons.Parent = v29Folder end)
	local lid = boxes:FindFirstChild("BOX_Z2_Rare"):FindFirstChild("Lid")
	refused("colis sans couvercle (Lid)", CASE_500, nil, function() lid.Parent = nil end, function() lid.Parent = boxes:FindFirstChild("BOX_Z2_Rare") end)
	refused("plan sans cote", { item = "Z2_Kraken", kg = 500, plan = { Steps = { { Rarity = "Rare" } } }, effect = "" })
	refused("poids nul", { item = "Z2_Kraken", kg = 0, plan = planOf(10000), effect = "" })
	refused("objet inconnu", { item = "Z9_Rien", kg = 500, plan = planOf(10000), effect = "" })
	local exclusive = Items.Exclusives[1]
	check(exclusive ~= nil, "catalogue : un objet exclusif")
	if exclusive then
		refused("objet exclusif (hors de l'Index)", { item = exclusive.Id, kg = 500, plan = planOf(10000), effect = "" })
	end
	refused("caméra absente", CASE_500, nil, function() Workspace.CurrentCamera = nil end, function() Workspace.CurrentCamera = camera end)
	check(optionsFor(CASE_500) ~= nil, "tout remis : film de nouveau possible")
end

---------------------------------------------------------------- C. lecture complète, par l'hôte
section("C. lecture par RevealController (500 kg)")
local seen
ON_FRAME = function()
	if seen == nil or screen() == nil then
		return
	end
	seen.frames += 1
	local root = FX:FindFirstChild("V29Scene")
	for _, d in if root then root:GetChildren() else {} do
		if d:HasTag("RevealItem") and seen.dressed[d] == nil then
			seen.dressed[d] = { effect = d:GetAttribute("MutationEffect"), name = d.Name, at = now() - seen.t0 }
			seen.dressedCount += 1
		end
	end
	if camera.CameraType == "Enum.CameraType.Scriptable" then
		seen.scripted += 1
	end
	for text in texts() do
		seen.texts[text] = true
		seen.last = texts()
	end
end
local function watch()
	seen = { frames = 0, scripted = 0, texts = {}, last = {}, dressed = {}, dressedCount = 0, t0 = now() }
	table.clear(PLAYED)
end
local idle = HEARTBEAT:ConnectionCount()
watch()
local scene, ok = open(CASE_500)
check(ok and scene.v22 ~= nil and scene.v22.v29 == true and rec.v22Options == 0 and rec.v22Started == 0, "colis de rayon, interrupteur allumé : film V29, la v22b ni consultée ni lancée")
check(scene.stage == "V22" and near(scene.maxT, 13.60, 1e-6), "plafond du client : durée du film + 5 s (13,60 s)")
check(scene.cameraTaken == true and HUD_MASKS.Reveal == true and rec.hidden == 2, "caméra prise, HUD masqué, colis du rayon et perso cachés (comme la v22b)")
check(screen() ~= nil and FX:FindFirstChild("V29Scene") ~= nil and #PLAYED == 0, "première image posée tout de suite (écran OuvertureV29, scène V29Scene), aucun son avant 0,015 s")
check(HEARTBEAT:ConnectionCount() == idle + 1, "un seul pas par image branché")
advance(8.4)
check(scene.v22.fini == false and seen.frames > 200 and seen.scripted == seen.frames, "à 8,4 s : film en cours, caméra tenue par le film à chaque image")
check(seen.last["500 kg"] == true and seen.last["1 IN 10,000"] == true and seen.last[KRAKEN.DisplayName] == true, "fin du film : poids « 500 kg », cote « 1 IN 10,000 », nom du catalogue")
check(seen.texts["0 kg"] == true and seen.texts["10 kg"] == true and seen.texts["100 kg"] == true, "le poids monte par paliers (0, 10, 100 kg vus)")
do
	local n, rarityLine = 0, false
	for text in seen.last do
		n += 1
		if string.find(text, string.upper(KRAKEN.Rarity), 1, true) and string.find(text, "HUGE", 1, true) then
			rarityLine = true
		end
	end
	check(rarityLine, "fin du film : ligne de rareté avec la mutation de taille (HUGE)")
end
advance(0.4)
check(scene.v22.fini == true and scene.v22.erreur == nil and scene.v22.arrete == false, "à 8,8 s : film fini de lui-même, sans erreur")
check(#PLAYED == 18, `18 repères sonores joués ({#PLAYED})`)
check(seen.dressedCount == 0, "500 kg sans mutation d'effet : aucun objet marqué pour un effet pendant tout le film")
check(PLAYED[1] ~= nil and PLAYED[1].name == "Unlock" and near(PLAYED[1].volume, 0.56, 1e-9) and PLAYED[1].id == "rbxassetid://108337978585787" and PLAYED[1].t < 0.1, "premier repère : Unlock, gain 0,56, son du groupe (108337978585787)")
check(PLAYED[18] ~= nil and PLAYED[18].name == "Final500" and near(PLAYED[18].volume, 0.72, 1e-9), "dernier repère : Final500, gain 0,72")
check(PLAYED[12] ~= nil and PLAYED[12].name == "Prize" and near(PLAYED[12].volume, 0.7, 1e-9), "douzième repère : Prize, gain 0,7")
clean("fin du film")
check(HEARTBEAT:ConnectionCount() == idle, "pas d'image débranché")
-- L'hôte voit state.fini (RevealController.step → v22Land → finish) : ici finish, la vraie.
finish(scene, "film fini")
given("fin du film")
check(scenes[scene.id] == nil and rec.v22Stopped == 0 and rec.shown == 1, "scène retirée, pièces cachées rendues, film v22b jamais touché")
check(string.find(RC, "\t\tif scene.v22 and (scene.v22.fini or scene.t >= scene.maxT) then\n\t\t\tv22Land(scene) -- L-912 : film v22b fini, ou plafond du client\n\t\t\tcontinue\n\t\tend\n", 1, true) ~= nil,
	"RevealController.step : film fini (state.fini) ou plafond → v22Land (RevealDone, finish)")
check(string.find(RC, "\tstopV29(scene) -- L-953\n\tif scene.v22 and CinemaV22Scene then\n\t\tpcall(CinemaV22Scene.Stop, scene.v22)", 1, true) ~= nil, "RevealController.finish : arrêt du film V29 (stopV29), puis de la v22b")

section("C. lecture complète (10 000 kg, Gold, réglage SOUND EFFECTS à 0,5)")
localPlayer:SetAttribute("SfxVolume", 0.5)
watch()
scene = open(CASE_10000)
check(scene.v22 ~= nil and scene.v22.v29 == true and near(scene.maxT, 19.40, 1e-6), "film V29, plafond du client 19,40 s")
advance(14.2)
check(scene.v22.fini == false and seen.last["10K kg"] == true and seen.last["1 IN 32,000"] == true, "à 14,2 s : poids « 10K kg » (format du jeu, ItemWeight.Format), cote « 1 IN 32,000 »")
do
	local gold = false
	for text in seen.last do
		if string.find(text, "GOLD", 1, true) and string.find(text, "COLOSSAL", 1, true) then
			gold = true
		end
	end
	check(gold, "fin du film : mutation du serveur écrite (COLOSSAL et GOLD)")
end
advance(0.4)
check(scene.v22.fini == true and scene.v22.erreur == nil, "à 14,6 s : film fini")
check(#PLAYED == 24, `24 repères sonores joués ({#PLAYED})`)
do
	-- Mutation visible : l'objet que le film montre (sa copie du gagnant) porte ce que MutationFxController habille.
	local one = next(seen.dressed)
	local info = one and seen.dressed[one]
	check(seen.dressedCount == 1 and info ~= nil and info.effect == "Gold" and info.name == KRAKEN.Asset, `Gold : l'objet montré par le film porte le tag RevealItem et MutationEffect = Gold ({seen.dressedCount} objet)`)
	check(info ~= nil and info.at >= 2.64 and info.at < 2.64 + 0.05, `Gold : marqué dans la scène à la révélation (2,64 s), jamais pendant le défilement (lu {info and info.at})`)
	local left = 0
	for _, d in Workspace:GetDescendants() do
		if d:HasTag("RevealItem") then
			left += 1
		end
	end
	check(left == 0, "fin du film : plus aucun objet marqué dans le jeu")
end
check(PLAYED[1] ~= nil and near(PLAYED[1].volume, 0.28, 1e-9) and PLAYED[24] ~= nil and PLAYED[24].name == "Final10000" and near(PLAYED[24].volume, 0.4725, 1e-9), "réglage du joueur appliqué : Unlock 0,28, Final10000 0,4725")
clean("fin du film de 10 000 kg")
finish(scene, "film fini")
given("fin du film de 10 000 kg")
localPlayer:SetAttribute("SfxVolume", 0)
watch()
scene = open(CASE_500)
advance(3)
check(#PLAYED == 0 and FX:FindFirstChild("V29Sons") == nil and scene.v22.fini == false, "réglage SOUND EFFECTS à 0 : aucun son, le film joue")
finish(scene, "banc")
localPlayer:SetAttribute("SfxVolume", nil)

---------------------------------------------------------------- D. interruptions
section("D. interruptions : mort, départ, nouvelle ouverture, plafond")
local function interrupted(tag, at, how)
	watch()
	local s = open(CASE_10000)
	advance(at)
	check(s.v22 ~= nil and s.v22.fini == false and screen() ~= nil and camera.CameraType == "Enum.CameraType.Scriptable", tag .. " : film en cours à " .. at .. " s")
	how(s)
	check(s.v22.fini == true and s.v22.arrete == true, tag .. " : lecture fermée tout de suite")
	clean(tag)
	given(tag)
	check(scenes[s.id] == nil and HEARTBEAT:ConnectionCount() == idle, tag .. " : scène retirée, pas d'image débranché")
	local played = #PLAYED
	advance(1)
	check(#PLAYED == played and screen() == nil, tag .. " : plus rien ne joue après")
	return s
end
interrupted("mort avant la révélation", 1, function() humanoid.Died:Fire() end)
interrupted("mort pendant la montée du poids", 6, function() humanoid.Died:Fire() end)
interrupted("personnage retiré (départ, réapparition)", 4, function() localPlayer.CharacterRemoving:Fire(character) end)
local last = interrupted("plafond du client (finish)", 9, function(s) finish(s, "plafond") end)
pcall(Scene.Stop, last.v22)
pcall(Scene.Stop, last.v22)
clean("arrêt répété (idempotent)")
do
	-- Nouvelle ouverture pendant un film : RevealController.begin finit l'ancienne scène, puis lance la nouvelle.
	check(string.find(RC, "\t\t\tif other and other.opener then\n\t\t\t\tfinish(other, \"nouvelle cinématique\")\n\t\t\tend\n", 1, true) ~= nil, "RevealController.begin : une nouvelle ouverture finit la scène d'avant de l'ouvreur")
	watch()
	local first = open(CASE_10000)
	advance(5)
	finish(first, "nouvelle cinématique")
	check(first.v22.fini == true, "nouvelle ouverture : ancien film fermé")
	clean("nouvelle ouverture, entre les deux films")
	table.clear(PLAYED)
	local second = open(CASE_500)
	check(second.v22 ~= nil and second.v22.v29 == true and second.v22.fini == false and screen() ~= nil, "nouvelle ouverture : second film lancé")
	advance(9)
	check(second.v22.fini == true and #PLAYED == 18, "second film joué en entier (18 repères, aucun de l'ancien film)")
	clean("après le second film")
	finish(second, "film fini")
	given("après le second film")
end
do
	-- Erreur dans la vue pendant le film : caméra rendue, lecture finie avec son erreur (l'hôte finit la scène).
	local options = optionsFor(CASE_500)
	options.view.formatWeight = function() error("boum") end
	camera.CameraType = "Enum.CameraType.Custom"
	local state = Scene.Start(options)
	advance(3)
	check(state.fini == true and type(state.erreur) == "string" and string.find(state.erreur, "boum", 1, true) ~= nil, "erreur de la vue pendant le film : lecture finie, erreur gardée")
	clean("erreur de la vue")
	check(HEARTBEAT:ConnectionCount() == idle, "erreur de la vue : pas d'image débranché")
	-- Caméra du joueur remplacée pendant le film : le film se ferme.
	state = Scene.Start(optionsFor(CASE_500))
	advance(1)
	local other = make("Camera", { Name = "Autre", ViewportSize = Vector2.new(1280, 720), CFrame = CFrame.new(5, 5, 5), FieldOfView = 70 }, Workspace)
	Workspace.CurrentCamera = other
	advance(0.1)
	Workspace.CurrentCamera = camera
	other.Parent = nil
	check(state.fini == true and state.erreur == nil, "caméra remplacée pendant le film : lecture fermée")
	clean("caméra remplacée")
end

---------------------------------------------------------------- E. choix de l'hôte
section("E. choix de l'hôte : V29, sinon v22b, exceptions comme la v22b")
do
	local model = itemsFolder:FindFirstChild(KRAKEN.Asset)
	model.Parent = nil
	local s = open(CASE_500)
	model.Parent = itemsFolder
	local said = false
	for key in rec.said do
		if string.sub(key, 1, 4) == "v29:" then
			said = true
		end
	end
	check(s.v22 ~= nil and s.v22.v22b == true and rec.v22Options == 1 and rec.v22Started == 1 and said, "ressource manquante (modèle du gagnant) : la v22b avec le même résultat, raison notée")
	check(s.maxT == 60 and screen() == nil, "ressource manquante : plafond de la v22b, rien du film V29 posé")
	finish(s, "banc")
	check(rec.v22Stopped == 1, "ressource manquante : la fin arrête le film v22b")
	given("ressource manquante, après la fin")
	s = open({ item = "Z2_Kraken", kg = 500, plan = planOf(10000), effect = "", loose = true })
	check(s.v22 == nil and rec.v22Options == 0 and screen() == nil, "sans magasin, magasin non chargé (ShopId du magasin) : ni V29 ni v22b")
	finish(s, "banc")
	s = open({ item = "Z2_Kraken", kg = 500, plan = planOf(10000), effect = "", loose = true, shopId = "ExclusiveCrate", prefix = "Crate" })
	check(s.v22 == nil and rec.v22Options == 0 and screen() == nil and EVERY.spots == 0, "caisse exclusive, film partout coupé (UnboxCinemaEverywhere) : ni V29 ni v22b, comme avant")
	finish(s, "banc")
	-- L-953 suite (Cantin 17/12 tard : « la V29 doit être jouée partout ») : partout où la v22b joue.
	EVERY.on = true
	for _, case in {
		{ name = "caisse exclusive (RevealId Crate<n>)", prefix = "Crate" },
		{ name = "colis offert : récompenses, roue, colis offerts (RevealId Gift<n>)", prefix = "Gift" },
	} do
		EVERY.spots = 0
		s = open({ item = "Z2_Kraken", kg = 500, plan = planOf(10000), effect = "", loose = true, shopId = "ExclusiveCrate", prefix = case.prefix })
		check(s.v22 ~= nil and s.v22.v29 == true and rec.v22Options == 0 and rec.v22Started == 0, case.name .. " : film V29, la v22b ni consultée ni lancée")
		check(EVERY.spots == 1 and near(s.maxT, 13.60, 1e-6) and s.cameraTaken == true and HUD_MASKS.Reveal == true and rec.hidden == 1, case.name .. " : posé par Everywhere.Spot (comme la v22b), plafond 13,60 s, caméra prise, HUD masqué, perso caché")
		local root = FX:FindFirstChild("V29Scene")
		local crate = root and root:FindFirstChild("BOX_Rare")
		check(crate ~= nil and near(crate:GetPivot().Position.X, 40, 3) and near(crate:GetPivot().Position.Z, 0, 3), case.name .. " : sans colis de rayon, le colis BOX_<Rareté> du film, posé à la base choisie")
		advance(8.8)
		check(s.v22.fini == true and s.v22.erreur == nil, case.name .. " : film joué jusqu'au bout sans magasin (aucun meuble à cacher)")
		clean(case.name)
		finish(s, "film fini")
		given(case.name)
	end
	do
		local exclusive = nil
		for _, item in Items.List do
			if item.Exclusive and exclusive == nil then
				exclusive = item
			end
		end
		if exclusive then
			s = open({ item = exclusive.Id, kg = 500, plan = planOf(10000), effect = "", loose = true, shopId = "ExclusiveCrate", prefix = "Crate" })
			check(s.v22 ~= nil and s.v22.v22b == true and rec.v22Options == 1 and rec.said["v29:objet hors tirage"] == true and screen() == nil, "objet exclusif de la caisse (hors de l'Index d'une zone) : film V29 impossible, la v22b décide comme avant")
			finish(s, "banc")
		else
			check(true, "catalogue sans objet exclusif : cas sans objet")
		end
	end
	EVERY.clear = false
	s = open({ item = "Z2_Kraken", kg = 500, plan = planOf(10000), effect = "", loose = true, shopId = "ExclusiveCrate", prefix = "Gift" })
	check(s.v22 == nil and rec.v22Options == 0 and screen() == nil, "sans magasin, aucun côté dégagé (Everywhere.Spot nil) : aucun film, l'ouverture d'aujourd'hui (comme la v22b)")
	finish(s, "banc")
	EVERY.clear = true
	s = open({ item = "Z2_Kraken", kg = 500, plan = planOf(10000), effect = "", loose = true, shopId = "Truck_Z2_1", prefix = "Truck" })
	check(s.v22 == nil and rec.v22Options == 0 and screen() == nil, "rayon d'événement sans magasin (camion, fourgon, Fortune Vault) : aucun film")
	finish(s, "banc")
	s = open({ item = "Z2_Kraken", kg = 500, plan = planOf(10000), effect = "", loose = true, shopId = "ExclusiveCrate", prefix = "Crate", direct = true })
	check(s.v22 == nil and screen() == nil, "ouverture du tuto sans magasin : aucun film")
	finish(s, "banc")
	EVERY.on = false
	for _, case in {
		{ name = "ouverture du tuto (TutorialDirectRoll)", direct = true },
		{ name = "scène de crochetage", pick = true },
		{ name = "spectateur", opener = false },
	} do
		s = open({ item = "Z2_Kraken", kg = 500, plan = planOf(10000), effect = "", direct = case.direct, pick = case.pick, opener = case.opener })
		check(s.v22 == nil and rec.v22Options == 0 and screen() == nil and HEARTBEAT:ConnectionCount() == idle, case.name .. " : aucun film (comme la v22b)")
		finish(s, "banc")
	end
	s = open({ item = "Z2_Kraken", kg = 500, plan = nil, effect = "" })
	check(s.v22 == nil and screen() == nil, "sans plan (ancienne cinématique) : aucun film")
	finish(s, "banc")
end
---------------------------------------------------------------- F. tuto (L-953 suite, UnboxV29Tutorial)
section("F. tuto : le film V29 à la place de l'ancienne ouverture du tuto")
do
	local TUTO_ITEM = Items.ById[Items.TutorialItemId]
	check(TUTO_ITEM ~= nil and TUTO_ITEM.Id == "Z2_BusEnGelatine" and TUTO_ITEM.Zone == 1, "catalogue : objet du tuto Z2_BusEnGelatine, zone 1 (catalogue v3)")
	local CASE_TUTO = { item = TUTO_ITEM.Id, kg = 10, plan = planOf(250), effect = nil } -- poids du tuto : ShelfOpen.Reveal.TutorialWeight (10 kg)
	local tOpt, tWhy = optionsFor(CASE_TUTO)
	check(tOpt ~= nil, "objet du tuto, 10 kg : film V29 possible (" .. tostring(tWhy) .. ")")
	if tOpt then
		local winners = 0
		for _, entry in tOpt.result.Index do
			if entry.Id == TUTO_ITEM.Id then
				winners += 1
			end
		end
		check(tOpt.result.ItemId == TUTO_ITEM.Id and tOpt.result.Weight == 10 and tOpt.result.Odds == 250 and winners == 1, "résultat du serveur : objet du tuto, 10 kg, cote du plan (1 sur 250), une fois dans l'Index")
	end

	-- Lecture par RevealController : ouverture du tuto avec le défilement direct (TutorialDirectRoll) et le film du tuto.
	watch()
	local s = open({ item = TUTO_ITEM.Id, kg = 10, plan = planOf(250), direct = true, tutorial = true })
	check(s.v22 ~= nil and s.v22.v29 == true and rec.v22Options == 0 and rec.v22Started == 0, "ouverture du tuto (défilement direct allumé) : film V29, ni v22b ni défilement direct")
	check(s.stage == "V22" and s.cameraTaken == true and HUD_MASKS.Reveal == true and rec.hidden == 2, "tuto : caméra prise, HUD masqué, colis du rayon et perso cachés (comme les autres films)")
	advance(15)
	check(s.v22.fini == true and s.v22.erreur == nil and s.v22.arrete == false, "tuto : film joué jusqu'au bout, sans erreur")
	check(seen.texts["10 kg"] == true and seen.texts[TUTO_ITEM.DisplayName] == true and seen.texts["1 IN 250"] == true, "tuto : poids « 10 kg », nom de l'objet du tuto et cote « 1 IN 250 » montrés par le film")
	clean("tuto")
	finish(s, "film fini")
	given("tuto, après la fin")
	check(scenes[s.id] == nil, "tuto : scène retirée (RevealDone part comme pour les autres films)")

	-- Film impossible pendant le tuto : l'ancienne ouverture du tuto.
	local model = itemsFolder:FindFirstChild(TUTO_ITEM.Asset)
	model.Parent = nil
	s = open({ item = TUTO_ITEM.Id, kg = 10, plan = planOf(250), direct = true, tutorial = true })
	check(s.v22 == nil and rec.v22Options == 0 and screen() == nil and s.cameraTaken ~= true, "film du tuto impossible (modèle absent), défilement direct allumé : ni film ni v22b, le défilement direct comme avant")
	finish(s, "banc")
	s = open({ item = TUTO_ITEM.Id, kg = 10, plan = planOf(250), direct = false, tutorial = true })
	check(s.v22 ~= nil and s.v22.v22b == true and rec.v22Options == 1, "film du tuto impossible, défilement direct coupé : la v22b consultée, comme avant")
	finish(s, "banc")
	model.Parent = itemsFolder

	-- Film du tuto coupé (tutorialFilmOn faux) : l'ancienne ouverture du tuto.
	s = open({ item = TUTO_ITEM.Id, kg = 10, plan = planOf(250), direct = true, tutorial = false })
	check(s.v22 == nil and rec.v22Options == 0 and screen() == nil, "tuto, film du tuto coupé : le défilement direct, comme avant")
	finish(s, "banc")

	-- Exceptions gardées pendant le tuto.
	s = open({ item = "Z2_Kraken", kg = 500, plan = planOf(10000), effect = "", loose = true, shopId = "Truck_Z2_1", prefix = "Truck", direct = true, tutorial = true })
	check(s.v22 == nil and rec.v22Options == 0 and screen() == nil, "tuto, rayon d'événement (camion, fourgon, Fortune Vault) : aucun film, comme avant")
	finish(s, "banc")
	s = open({ item = TUTO_ITEM.Id, kg = 10, plan = planOf(250), direct = true, tutorial = true, pick = true })
	check(s.v22 == nil and screen() == nil, "tuto, scène de crochetage : aucun film, comme avant")
	finish(s, "banc")
	s = open({ item = TUTO_ITEM.Id, kg = 10, plan = planOf(250), direct = true, tutorial = true, opener = false })
	check(s.v22 == nil and screen() == nil, "tuto, spectateur : aucun film (le défilement direct), comme avant")
	finish(s, "banc")
	check(HEARTBEAT:ConnectionCount() == idle, "tuto : aucun pas d'image laissé branché")
end
check(string.find(RC, "\tbeginV22(scene, slotFrame or CFrame.new(at), aisleDir) -- L-912 : avant tout le reste ; nil : l'ouverture d'aujourd'hui\n\tif scene.v22 then\n\t\treturn\n\tend\n\tbeginChest(", 1, true) ~= nil,
	"RevealController.begin : un seul film (V29 ou v22b), sinon la suite d'aujourd'hui")
check(string.find(RC, "\tif not scene.cameraTaken or scene.v22 then\n\t\treturn -- L-912 : le film v22b mène lui-même la caméra\n", 1, true) ~= nil, "RevealController.updateCamera : pendant un film, lui seul écrit la caméra")

summary("banc l953film " .. PASS)
