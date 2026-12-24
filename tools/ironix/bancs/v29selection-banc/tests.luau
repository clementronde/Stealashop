--!nocheck
-- Banc v29selection (L-953 V29-Selection ; Features.UnboxV29Selection et UnboxV29Everywhere). PASS, VERBOSE, SOURCES et SERVER
-- posés par run.sh, faux Roblox d'a53 chargé avant (compléments repris de v29qte-banc). Vrais ShelfOpen/V29, V29Qte, V29Avant,
-- CinemaV29Scene, Config et Shared ; vraies fonctions de RevealController extraites et jouées avec des faux autour.
-- Attentes en littéraux (Raccord.md de V29-Selection ; cotes de la caisse calculées à la main).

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

-- Arbre du jeu : ReplicatedStorage.Shared (toutes les sources shared/), Controllers/ShelfOpen (CinemaV29Scene, V29, V29Qte,
-- V29Avant).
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
local v29Folder = folder(shelfOpen, "V29") -- candidat V29-Selection (Rendu, PartitionArcade), CadranPC et Sons gardés
for _, name in { "Rendu", "PartitionArcade", "Sons", "CadranPC" } do
	moduleScript(v29Folder, name, `client/Controllers/ShelfOpen/V29/{name}.luau`)
end
local qteFolder = folder(shelfOpen, "V29Qte") -- le V29-QTE d'avant (UnboxV29Selection coupé)
for _, name in { "Rendu", "PartitionArcade" } do
	moduleScript(qteFolder, name, `client/Controllers/ShelfOpen/V29Qte/{name}.luau`)
end
local avantFolder = folder(shelfOpen, "V29Avant")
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

-- Colis : pied au point `at` (bas au centre), Body 2,6 × 1,8 × 1,5 et couvercle de 0,2 : 2 studs de haut.
local function buildBox(name, parent, at)
	local box = make("Model", { Name = name, Archivable = true }, parent)
	local body = make("Part", { Name = "Body", Size = Vector3.new(2.6, 1.8, 1.5), CFrame = at * CFrame.new(0, 0.9, 0) }, box)
	local lid = make("Model", { Name = "Lid" }, box)
	lid.PrimaryPart = make("Part", { Name = "LidTop", Size = Vector3.new(2.6, 0.2, 1.5), CFrame = at * CFrame.new(0, 1.9, 0) }, lid)
	box.PrimaryPart = body
	return box
end
local Items = sharedModule("Config/Items", "client")
local assets = folder(ReplicatedStorage, "Assets")
local boxes = folder(assets, "Boxes")
for _, r in { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine" } do
	buildBox("BOX_" .. r, boxes, CFrame.new(0, 0, 0))
end
for _, r in { "Common", "Uncommon", "Rare" } do
	buildBox("BOX_Z2_" .. r, boxes, CFrame.new(0, 0, 0))
end
local itemsFolder = folder(assets, "Items")
local function itemModel(asset)
	if itemsFolder:FindFirstChild(asset) == nil then
		local m = make("Model", { Name = asset }, itemsFolder)
		m.PrimaryPart = make("Part", { Name = "Mesh", Size = Vector3.new(2, 3, 1), CFrame = CFrame.new(0, 1.5, 0), Color = Color3.fromRGB(200, 180, 40) }, m)
	end
end
for _, item in Items.List do
	itemModel(item.Asset)
end
for _, item in Items.Exclusives do
	itemModel(item.Asset)
end

local FEATURES = sharedModule("Config/Features")
local Scene = requireModule(sceneModule, "client")
local RC = SOURCES["client/Controllers/RevealController.luau"]
local FX = folder(Workspace, "_RevealFX")
-- Magasin de zone 2 : deux colis de rayon (vrais modèles posés à 3 studs du sol), leurs ShelfSlot et invites « GrabPrompt ».
local STORE = make("Model", { Name = "STORE_Z2_NavireSud" }, Workspace)
STORE:SetAttribute("Zone", 2)
local shelfPart = make("Part", { Name = "Shelf", Size = Vector3.new(8, 1, 2), CFrame = CFrame.new(40, 2.5, -4) }, STORE)
local function shelfBox(slot, rarity, x)
	local box = buildBox("ShelfBox_" .. slot, STORE, CFrame.new(x, 3, -4))
	box:SetAttribute("BoxModelZone", 2)
	box:SetAttribute("BoxRarity", rarity)
	box:SetAttribute("Slot", "ShelfSlot_" .. slot)
	box:SetAttribute("SlotId", "S" .. slot)
	local attachment = make("Attachment", { Name = "ShelfSlot_" .. slot }, shelfPart)
	local prompt = make("ProximityPrompt", { Name = "GrabPrompt" }, attachment)
	return box, prompt
end
local SHELF, PROMPT = shelfBox("01", "Rare", 40)
local SHELF2 = shelfBox("02", "Uncommon", 43)
local BASE = CFrame.lookAt(Vector3.new(40, 0, 0), Vector3.new(41, 0, 0))

section("Interrupteurs (" .. PASS .. ")")
local SEL = PASS ~= "off"
local ALL = PASS ~= "offpartout"
check(FEATURES.UnboxV29Selection == SEL and FEATURES.UnboxV29SelectionDev == SEL, "UnboxV29Selection(Dev) = " .. tostring(SEL) .. " dans cette passe")
check(FEATURES.UnboxV29Everywhere == ALL and FEATURES.UnboxV29EverywhereDev == ALL, "UnboxV29Everywhere(Dev) = " .. tostring(ALL) .. " dans cette passe")
check(Scene.SelectionEnabled() == SEL and Scene.QteEnabled() == true and Scene.EverywhereEnabled() == ALL, "CinemaV29Scene : SelectionEnabled = " .. tostring(SEL) .. ", QteEnabled, EverywhereEnabled = " .. tostring(ALL))

local function bottomOf(m)
	local cf, size = m:GetBoundingBox()
	return cf.Position.Y - size.Y / 2, cf.Position
end
local function crateIn(name)
	local root = FX:FindFirstChild("V29Scene")
	return if root then root:FindFirstChild(name or "BOX_Z2_Rare") else nil
end
local function parked(name)
	local out = {}
	for _, child in FX:GetChildren() do
		if child.Name == (name or "BOX_Z2_Rare") then
			table.insert(out, child)
		end
	end
	return out
end
local function gone(inst)
	return inst.Parent == nil or isDestroyed(inst)
end
local function lidAt(start)
	for _, e in PLAYED do
		if e.name == "Lid" and e.t >= start - 1e-9 then
			return e.t - start
		end
	end
	return nil
end

---------------------------------------------------------------- A. clone préparé à l'invite (Rendu.prime)
local Rendu = requireModule((if SEL then v29Folder else qteFolder):FindFirstChild("Rendu"), "client")
if SEL then
	section("A. clone du colis préparé à l'invite (un ticket, celui de la cible)")
	Scene.Target(SHELF, 2, FX)
	local p = parked()
	check(#p == 1 and bottomOf(p[1]) < 3 - 50, "invite du rayon : un clone du modèle de zone (BOX_Z2_Rare) préparé hors champ, sous le sol")
	local body = if p[1] then p[1]:FindFirstChild("Body") else nil
	check(body ~= nil and body.Anchored == true and body.CanCollide == false, "clone ancré, sans collision")
	Scene.Target(SHELF, 2, FX)
	check(#parked() == 1 and parked()[1] == p[1], "même cible : le même ticket, rien de recréé")
	Scene.Target(SHELF2, 2, FX)
	check(p[1] ~= nil and gone(p[1]) and #parked() == 0 and #parked("BOX_Z2_Uncommon") == 1, "changement de cible : l'ancien clone retiré, celui du nouveau colis (BOX_Z2_Uncommon) préparé")
	Scene.Target(SHELF, 2, FX)
	local first = parked()[1]
	check(#parked("BOX_Z2_Uncommon") == 0 and first ~= nil, "retour au premier colis : un seul ticket à la fois")
	advance(10.5)
	local again = parked()
	check(#again == 1 and again[1] ~= first and gone(first), "invite toujours affichée : ticket renouvelé avant ses 12 s")
	Scene.Untarget()
	advance(12.5)
	check(#parked() == 0, "invite cachée : plus de renouvellement, le clone retiré au bout de 12 s")
else
	section("A. coupé : rien de préparé")
	Scene.Target(SHELF, 2, FX)
	check(#parked() == 0 and #FX:GetChildren() == 0, "coupé : aucune copie préparée à l'invite")
end

---------------------------------------------------------------- B. Options : durée, Grounded, PickFrom, ticket une fois
section("B. résultat du film")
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
		ShelfBox = SHELF,
		Folder = FX,
		Reduced = false,
	}
	for k, v in over or {} do
		input[k] = v
	end
	if input.NoStore then
		input.Store, input.ShelfBox, input.NoStore = nil, nil, nil
	end
	local ok, options, why = pcall(Scene.Options, input)
	return if ok then options else nil, if ok then why else options
end
-- Tableau des durées (Raccord.md de V29-QTE, inchangé) : moins de 10 kg 4,00 ; 10 kg 4,75 ; 500 kg 8,60.
for _, case in { { 1.6, 4.00 }, { 10, 4.75 }, { 500, 8.60 } } do
	local options, why = optionsFor(case[1])
	local line = if options then Rendu.timeline(options.result) else nil
	check(options ~= nil and near(options.session.duration, case[2], 1e-9) and line.duration == options.session.duration and line.reveal == 2.64,
		`{case[1]} kg : film de {case[2]} s = Rendu.timeline(result), révélation à 2,64 s ({tostring(why)})`)
	if options then
		options.session.close()
	end
end
if SEL then
	local plain = optionsFor(1.6)
	check(plain ~= nil and plain.result.Grounded == false and plain.result.PickFrom ~= nil and near(plain.result.PickFrom.height, 2, 1e-6) and (plain.result.PickFrom.cf.Position - Vector3.new(40, 4, -4)).Magnitude < 1e-6,
		"sans crochetage : Grounded = false, PickFrom = le vrai colis du rayon (2 studs, centre à 4 studs)")
	if plain then
		plain.session.close()
	end
	Scene.Target(SHELF, 2, FX)
	local once = optionsFor(1.6)
	local twice = optionsFor(1.6)
	check(once ~= nil and type(once.result.Warm) == "table" and twice ~= nil and twice.result.Warm == nil, "ticket passé une seule fois (second film : aucun)")
	for _, o in { once, twice } do
		if o then
			o.session.close()
		end
	end
	advance(12.5)
	local crate = boxes:FindFirstChild("BOX_Z2_Uncommon")
	local handed = optionsFor(500, { Qte = true, PickScale = 1, Crate = crate })
	check(handed ~= nil and handed.result.Grounded == true and handed.result.PickFrom == nil and handed.result.Warm == nil, "après un crochetage sans réussite : Grounded = true, ni PickFrom ni ticket")
	if handed then
		handed.session.close()
	end
else
	local plain = optionsFor(1.6)
	check(plain ~= nil and plain.result.Grounded == nil and plain.result.PickFrom == nil and plain.result.Warm == nil, "coupé : ni Grounded, ni PickFrom, ni ticket (V29-QTE d'avant)")
	if plain then
		plain.session.close()
	end
end

---------------------------------------------------------------- C. vraies fonctions de RevealController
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
local rec = { v22Options = 0, hidden = 0, said = {} }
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
local spotClear = true
local fakeEverywhere = {
	Loose = function(id) return id == "ExclusiveCrate" end,
	Enabled = function() return true end,
	Height = function() return 2 end,
	Spot = function(point, aisle)
		return if spotClear then CFrame.lookAt(point, point + aisle) else nil
	end,
}
local fakeCollection = { HasTag = function(_, inst, tag) return tag == "NPCStore" and inst == STORE end }
local function taggedIn(_, store, slot, slotName)
	for _, inst in store:GetChildren() do
		if inst:GetAttribute("Slot") == slot or inst:GetAttribute("SlotId") == slotName then
			return inst
		end
	end
	return nil
end
local scenes, order = {}, {}
local header = table.concat({
	"local Workspace, Enum, localPlayer, CinemaV22Scene, CinemaV29Scene, Unbox, UnboxPlan, Everywhere, taggedIn, SHELF_BOX_TAG, fxFolder, sayOnce, scaleOf, HudMask, Reveal, hideLocal, showHidden, reducedMotion, typeof, scenes, order, musicDuck, stopCinema, stopTrack, stopFocus, startReturn, playSound, Chest, RevealGrow, Shelf, Ceiling, IS_STUDIO, CollectionService, STORE_TAG, SHELF_PROMPT_NAME = ...",
	"local finished, picksFinished = 0, 0",
	"",
}, "\n")
local body = extract(RC, "takeCamera") .. extract(RC, "giveCamera") .. extract(RC, "releaseOpener") .. extract(RC, "stopV29") .. extract(RC, "finish")
	.. extract(RC, "handOverPick") .. extract(RC, "beginV22") .. extract(RC, "beginV29Pick") .. extract(RC, "shelfOfPrompt")
local chunk = assert(loadstring(header .. body .. "return beginV22, finish, beginV29Pick, handOverPick, shelfOfPrompt\n", "=RevealController (extrait)"))
local nothing = function() end
local beginV22, finish, beginV29Pick, handOverPick, shelfOfPrompt = chunk(Workspace, Enum, localPlayer, fakeV22, Scene, fakeUnbox, fakePlan, fakeEverywhere,
	taggedIn, "ShelfBox",
	function() return FX end,
	function(key) rec.said[key] = true end,
	function() return nil end,
	{ Push = function(key) HUD_MASKS[key] = true end, Pop = function(key) HUD_MASKS[key] = nil end },
	{ MaskKey = "Reveal", KeepScreens = {}, Sounds = {} },
	function() rec.hidden += 1 end,
	nothing,
	function() return false end,
	typeOf, scenes, order, nothing, nothing, nothing, nothing, nothing, nothing, nil, nil, { Forget = nothing }, { SetPending = nothing }, false,
	fakeCollection, "NPCStore", "GrabPrompt")

section("C. invite du rayon → son colis (shelfOfPrompt)")
local s1, z1 = shelfOfPrompt(PROMPT)
check(s1 == SHELF and z1 == 2, "GrabPrompt du ShelfSlot_01 : le colis ShelfBox_01 du magasin, zone 2")
local other = make("ProximityPrompt", { Name = "ShelfItemPrompt" }, PROMPT.Parent)
check(shelfOfPrompt(other) == nil, "autre invite (objet sorti) : rien")
local outside = make("ProximityPrompt", { Name = "GrabPrompt" }, make("Attachment", { Name = "ShelfSlot_01" }, make("Part", { Name = "Camion" }, Workspace)))
check(shelfOfPrompt(outside) == nil, "invite hors d'un magasin NPCStore (camion, fourgon, Fortune Vault) : rien")
check(string.find(RC, "prompts.PromptShown:Connect(function(prompt: ProximityPrompt)\n\t\t\t\tlocal shelf, zone = shelfOfPrompt(prompt)\n\t\t\t\tif shelf ~= nil then\n\t\t\t\t\tpcall(CinemaV29Scene.Target, shelf, zone, fxFolder())", 1, true) ~= nil, "RevealController.Start : PromptShown → CinemaV29Scene.Target")

local count = 0
local function newScene(over)
	count += 1
	local scene = {
		id = "R" .. count,
		payload = { ShopId = "STORE_Z2_NavireSud", RevealId = "R" .. count, SlotName = "S01", Rarity = "Rare", PickLuck = 2, Pick = true },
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
	if scene.loose then
		scene.store = nil -- ouverture sans magasin (caisse, colis offerts, roue)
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
local function filmFor(id, handed, payload, over)
	local scene = newScene(over)
	scene.pick = false
	scene.handed = handed
	scene.id = id
	scene.payload = payload
	scenes[id] = scene
	local ok, err = pcall(beginV22, scene, CFrame.new(40, 3, -4), Vector3.new(1, 0, 0))
	if not ok then
		print("ERREUR beginV22 : " .. tostring(err))
	end
	return scene
end
local function rayonPayload(id, kg)
	return { ShopId = "STORE_Z2_NavireSud", RevealId = id, SlotName = "S01", Plan = { Steps = { { Rarity = "Rare" } }, Odds = 10000, Luck = 8 }, ItemId = "Z2_Kraken", Weight = kg, Mutation = "" }
end
local idle = HEARTBEAT:ConnectionCount()

---------------------------------------------------------------- D. crochetage : une seule chute dès la sélection
section("D. crochetage : départ sur le rayon, une seule chute, caisse au sol")
if SEL then
	Scene.Target(SHELF, 2, FX)
	local warmModel = parked()[1]
	local scene = startPick()
	local state = scene.v29pick
	local crate = crateIn()
	check(state ~= nil and crate ~= nil and crate == warmModel and #parked() == 0, "le crochetage prend le clone préparé à l'invite (ticket consommé)")
	local b0, c0 = bottomOf(crate)
	check(near(b0, 3, 0.06) and near(c0.X, 40, 0.06) and near(c0.Z, -4, 0.06), `sélection : la caisse part du vrai colis du rayon (pied à 3 studs, x 40, z -4 ; lus {b0}, {c0.X}, {c0.Z})`)
	advance(0.35)
	local b35 = bottomOf(crateIn())
	check(b35 > 0.5 and b35 < 3, `à 0,35 s : sortie du rayon, la descente amortie n'est pas finie (pied à {b35})`)
	advance(0.35)
	local b70, c70 = bottomOf(crateIn())
	check(near(b70, 0, 0.01) and near(c70.X, 40, 0.01) and near(c70.Z, 0, 0.01), `à 0,70 s (contact à 0,54, amortie à 0,634) : caisse au sol, au pied du film (lus {b70}, {c70.X}, {c70.Z})`)
	local highest = -math.huge
	Scene.PickLuck(state, 3.5, 1)
	for _ = 1, 15 do
		advance(1 / 15)
		highest = math.max(highest, (bottomOf(crateIn())))
	end
	Scene.PickLuck(state, 8, 4)
	for _ = 1, 15 do
		advance(1 / 15)
		highest = math.max(highest, (bottomOf(crateIn())))
	end
	check(highest < 0.01 and near(state.ratio, 1.32, 1e-9), `réussites : la caisse grandit (×1,32) et reste au sol (plus haut pied {highest})`)
	finish(scene, "banc")
	check(HEARTBEAT:ConnectionCount() == idle and FX:FindFirstChild("V29Scene") == nil, "fin : scène et pas d'image retirés")

	section("E. film après un crochetage sans réussite : aucune nouvelle chute")
	Scene.Target(SHELF, 2, FX)
	local zero = startPick()
	advance(1)
	local handed = handOverPick(zero.id)
	check(handed ~= nil and handed.pickScale == 1 and handed.pickCrate == boxes:FindFirstChild("BOX_Z2_Rare"), "passage à zéro réussite : taille 1, colis du crochetage")
	local film = filmFor(zero.id, handed, rayonPayload(zero.id, 1.6))
	check(film.v22 ~= nil and film.v22.v29 == true, "film V29 lancé après le crochetage")
	local top = -math.huge
	if crateIn() then
		top = bottomOf(crateIn())
		for _ = 1, 20 do
			advance(1 / 30)
			local c = crateIn()
			if c then
				top = math.max(top, (bottomOf(c)))
			end
		end
	end
	check(top < 0.01, `[cible du mutant] film après le crochetage (Grounded) : la caisse reste au sol, aucune seconde chute (plus haut pied {top})`)
	finish(film, "banc")
	check(HEARTBEAT:ConnectionCount() == idle, "fin du film : aucun pas d'image laissé")

	section("F. sans crochetage (tuto) : chute directe depuis le rayon, couvercle à 0,414 s")
	Scene.Target(SHELF, 2, FX)
	local warm2 = parked()[1]
	local start = now()
	local tuto = filmFor("T1", nil, rayonPayload("T1", 1.6), { direct = true, tutorial = true })
	local c = crateIn()
	check(tuto.v22 ~= nil and tuto.v22.v29 == true and near(tuto.maxT, 4 + 5, 1e-9), "tuto : film V29 de 4,00 s (plafond + 5 s)")
	check(c ~= nil and c == warm2, "tuto : le film prend le clone préparé à l'invite")
	local bt0, ct0 = bottomOf(c)
	check(near(bt0, 3, 0.06) and near(ct0.Z, -4, 0.06), `tuto, première image : la caisse part du rayon (pied {bt0}, z {ct0.Z})`)
	advance(0.2)
	local bt2 = bottomOf(crateIn())
	advance(0.25)
	local bt45 = bottomOf(crateIn())
	check(bt2 > 0.2 and bt2 < 3 and bt45 < 0.04, `tuto : chute directe de 0,32 s (pied {bt2} à 0,2 s, {bt45} à 0,45 s)`)
	advance(0.3)
	local lid = lidAt(start)
	check(lid ~= nil and lid >= 0.414 - 1e-6 and lid < 0.414 + 0.04, `couvercle entendu à 0,414 s (lu {tostring(lid)})`)
	finish(tuto, "banc")
	check(HEARTBEAT:ConnectionCount() == idle, "fin du film du tuto : aucun pas d'image laissé")
else
	local scene = startPick()
	local crate = crateIn()
	local b0, c0 = -1, Vector3.new(0, 0, 99)
	if crate then
		b0, c0 = bottomOf(crate)
	end
	check(scene.v29pick ~= nil and crate ~= nil and near(b0, 1.28, 0.06) and near(c0.Z, 0, 0.06), `coupé : crochetage V29-QTE d'avant, caisse en l'air à 1,28 stud au pied du film (lu {tostring(b0)})`)
	finish(scene, "banc")
	local start = now()
	local tuto = filmFor("T1", nil, rayonPayload("T1", 1.6), { direct = true, tutorial = true })
	advance(0.8)
	local lid = lidAt(start)
	check(tuto.v22 ~= nil and tuto.v22.v29 == true and lid ~= nil and lid >= 0.583 - 1e-6 and lid < 0.583 + 0.04, `coupé : film V29-QTE, couvercle à 0,583 s (lu {tostring(lid)})`)
	finish(tuto, "banc")
end

---------------------------------------------------------------- G. caisse exclusive
section("G. caisse exclusive (UnboxV29Everywhere)")
local Monetization = sharedModule("Config/Monetization")
local crateConfig = Monetization.Crate
check(crateConfig.Reveal.ShopId == "ExclusiveCrate", "Config/Monetization.Crate.Reveal.ShopId = « ExclusiveCrate » (caisse, colis offerts et roue)")
-- Cotes « 1 IN N » des cases, calculées à la main (30, 30, 25, 10, 4, 1 %) : 3, 3, 4, 10, 25, 100.
local expected = { Exclusive_DiscoBall = 3, Exclusive_GoldenGramophone = 3, Exclusive_GoldenRocket = 4, Exclusive_CrystalSkull = 10, Exclusive_NeonJukebox = 25, Exclusive_GoldenPlanet = 100 }
local crateCells = 6
local flags = sharedModule("Config/Features") -- DEV allumé le 24/12 (L-1008) : le banc joue ce jeu-là
if flags.ExclusiveCrateFive == true or (flags.ExclusiveCrateFiveDev == true and sharedModule("Config/ProductIds").IsDev == true) then -- L-985 (Cantin 22/12) : 60, 25, 10, 4, 1 % ; 100 / 60 = 1,67 → 2
	expected = { Exclusive_DiscoBall = 2, Exclusive_GoldenGramophone = 4, Exclusive_CrystalSkull = 10, Exclusive_NeonJukebox = 25, Exclusive_GoldenPlanet = 100 }
	crateCells = 5
end
for id, odds in expected do
	local options, why = optionsFor(10, {
		ItemId = id,
		Plan = { Steps = { { Rarity = crateConfig.Reveal.StartRarity } }, Odds = odds, Luck = 1 },
		NoStore = true,
	})
	if ALL then
		local index = if options then options.result.Index else {}
		local ordered = #index == crateCells
		for i = 2, #index do
			ordered = ordered and index[i - 1].Odds <= index[i].Odds
		end
		local mine = nil
		for _, e in index do
			if e.Id == id then
				mine = e.Odds
			end
		end
		check(options ~= nil and ordered and mine == odds, `{id} : film V29 avec l'Index des {crateCells} objets de la caisse, cote 1 IN {odds} (lu {tostring(mine)}, {tostring(why)})`)
	else
		check(options == nil and why == "objet hors tirage", `coupé : {id} hors du film V29, comme avant ({tostring(why)})`)
	end
	if options then
		options.session.close()
	end
end

---------------------------------------------------------------- H. inventaire des ouvertures (client)
section("H. inventaire : chaque ouverture chez l'ouvreur")
local function cratePayload(id, itemId, scaleZone)
	return { ShopId = "ExclusiveCrate", RevealId = id, SlotName = "", Plan = { Steps = { { Rarity = "Epic" } }, Odds = 3, Luck = 1 }, ItemId = itemId, Weight = 10, Mutation = "", ScaleZone = scaleZone }
end
local cases = {
	{ "colis de rayon (sans crochetage)", rayonPayload("I1", 1.6), {}, true },
	{ "tuto (défilement direct)", rayonPayload("I2", 1.6), { direct = true, tutorial = true }, true },
	{ "caisse exclusive (×1, ×3, ×10 : une ouverture par caisse)", cratePayload("I3", "Exclusive_DiscoBall"), { loose = true }, ALL },
	{ "colis offert (récompenses, Free Gift)", cratePayload("I4", "Z2_Kraken"), { loose = true }, true },
	{ "roue", cratePayload("I5", "Z2_Kraken", 2), { loose = true }, true },
}
for _, case in cases do
	local over = case[3]
	local scene = filmFor(case[2].RevealId, nil, case[2], over)
	local v29 = scene.v22 ~= nil and scene.v22.v29 == true
	check(v29 == case[4], `{case[1]} : {if case[4] then "film V29" else "pas le film V29 (comme avant)"} (lu {tostring(v29)})`)
	finish(scene, "banc")
end
-- Sans magasin, aucun côté dégagé pour la caméra de la v22b : le film V29 quand même (UnboxV29Everywhere), sinon rien.
spotClear = false
rec.said = {}
local blocked = newScene({ pick = false, loose = true })
blocked.payload = cratePayload(blocked.id, "Z2_Kraken")
pcall(beginV22, blocked, CFrame.new(40, 3, -4), Vector3.new(1, 0, 0))
if ALL then
	check(blocked.v22 ~= nil and blocked.v22.v29 == true and rec.said["v22:spot"] == nil, "colis offert sans côté dégagé : film V29 posé devant l'ouvreur")
else
	check(blocked.v22 == nil and rec.said["v22:spot"] == true, "coupé : colis offert sans côté dégagé, l'ouverture d'avant")
end
finish(blocked, "banc")
spotClear = true
check(HEARTBEAT:ConnectionCount() == idle and FX:FindFirstChild("V29Scene") == nil, "inventaire : toutes les scènes fermées")

---------------------------------------------------------------- I. inventaire des ouvertures (serveur, lecture du code)
section("I. inventaire : points d'entrée du serveur et exceptions")
local M, H = SERVER.MonetizationService, SERVER.StoreHeistService
local function has(text, needle)
	return text ~= nil and string.find(text, needle, 1, true) ~= nil
end
check(has(M, "local function startReveal(") and has(M, "\tlocal config = CRATE.Reveal\n\tif config.Enabled ~= true then") and has(M, "fireRevealRemote(\"RevealStarted\", player, config.ShopId, config.SlotName, itemId"),
	"MonetizationService.startReveal : RevealStarted avec ShopId = Crate.Reveal.ShopId (ouverture sans magasin)")
check(has(M, "return startReveal(player, got, itemId, config.StartRarity, crateOdds(index), nil, \"Crate\"") and has(M, "why = startReveal(player, { id }, id, CRATE.Reveal.StartRarity, crateOdds(index), nil, \"Crate\""),
	"caisse exclusive ×1 et lots (CrateEachReveal) : startReveal « Crate »")
check(has(M, "pcall(startReveal, player, { itemId }, itemId, startRarity, odds, effect, \"Gift\"") and has(M, "function MonetizationService.StartGiftReveal(") and has(M, "function MonetizationService.StartWheelReveal("),
	"colis offerts et roue : giftReveal → startReveal « Gift »")
check(has(SERVER.RewardService, "pcall(MonetizationService.StartGiftReveal, player") and has(SERVER.WheelService, "pcall(MonetizationService.StartWheelReveal, player"),
	"récompenses (RewardService) et roue (WheelService) passent par cette ouverture")
check(has(H, "local function singleBoxReveal(store: Store): boolean\n\treturn not store.Event\nend") and has(H, "\tif singleBoxReveal(slot.Store) then\n\t\tstartReveal(player, slot, box)") and has(H, "\telse\n\t\tstartOpening(player, slot, box)"),
	"colis de rayon (et tuto) : startReveal → RevealStarted ; rayon d'événement (camions, fourgon, Fortune Vault) : startOpening, sans film")
for _, name in { "ArmoredVanService", "FortuneTowerService", "TruckEventService" } do
	check(SERVER[name] ~= nil and not has(SERVER[name], "RevealStarted"), `{name} : aucun RevealStarted (ouverture sur place inchangée)`)
end

summary("banc v29selection " .. PASS)
