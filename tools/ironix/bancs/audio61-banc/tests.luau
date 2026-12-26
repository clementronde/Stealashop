--!nocheck
-- Banc audio61 (L-953 Audio61 ; Features.UnboxAudio61 / UnboxAudio61Dev). PASS, VERBOSE et SOURCES posés par run.sh, faux
-- Roblox d'a53 chargé avant (compléments repris de v29selection-banc). Vrais ShelfOpen/V29 (Rendu, PartitionArcade, Sons,
-- Audio61), V29Avant, CinemaV29Scene, Config et Shared. Configuration privée remplacée par de faux identifiants.
-- Attentes en littéraux (Raccord.md d'Audio61).

---------------------------------------------------------------- compléments du faux Roblox (repris de v29selection)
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
	table.insert(PLAYED, { t = now(), name = self.Name, volume = self.Volume, id = self.SoundId, speed = rawget(self, "PlaybackSpeed") or self.PlaybackSpeed })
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
	local clone = Methods.Clone
	Methods.Clone = function(self)
		local copy = clone(self)
		if copy ~= nil and rawget(self, "_scale") ~= nil then
			rawset(copy, "_scale", rawget(self, "_scale"))
		end
		return copy
	end
end

-- Arbre du jeu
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
for _, name in { "Rendu", "PartitionArcade", "Sons", "CadranPC", "Audio61" } do
	moduleScript(v29Folder, name, `client/Controllers/ShelfOpen/V29/{name}.luau`)
end
local avantFolder = folder(shelfOpen, "V29Avant")
for _, name in { "Rendu", "PartitionArcade" } do
	moduleScript(avantFolder, name, `client/Controllers/ShelfOpen/V29Avant/{name}.luau`)
end
SOURCES["banc/probe"] = "return game"
local clientGame = requireModule(moduleScript(folder(ReplicatedStorage, "Banc"), "Probe", "banc/probe"), "client")
-- Jeu : le DEV (10774974820, Config/GameEnv), la PROD (10774998269) pour la passe prod.
clientGame.GameId = if PASS == "prod" then 10774998269 else 10774974820
local localPlayer = make("Player", { Name = "Ouvreur", UserId = 1 }, Players)
make("PlayerGui", { Name = "PlayerGui" }, localPlayer)
local character = make("Model", { Name = "Ouvreur" }, Workspace)
local humanoid = make("Humanoid", { Name = "Humanoid" }, character)
make("Part", { Name = "HumanoidRootPart", Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(60, 3, 0) }, character)
localPlayer.Character = character
local playersService = setmetatable({ LocalPlayer = localPlayer }, { __index = Players })
local lighting = folder(ReplicatedStorage, "FauxLighting")
-- ContentProvider : préchargements notés (identifiants et instances) ; statut Success seulement pour un son déjà passé
-- au préchargement (à froid, rien n'est chargé) et absent de NOTREADY.
PRELOADS = {}
PRELOADED = {}
NOTREADY = {}
local contentProvider = {
	PreloadAsync = function(_, list)
		if PASS == "bloque" and #PRELOADS >= 1 then
			-- Passe bloque : le préchargement de la configuration ne rend jamais la main (réseau perdu), rien n'est chargé.
			table.insert(PRELOADS, { ids = {}, list = list, hung = true })
			coroutine.yield()
			return
		end
		local ids = {}
		for _, inst in list do
			table.insert(ids, inst.SoundId)
			PRELOADED[inst.SoundId] = true
		end
		table.insert(PRELOADS, { ids = ids, list = list })
	end,
	GetAssetFetchStatus = function(_, id)
		return if PRELOADED[id] and not NOTREADY[id] then "Enum.AssetFetchStatus.Success" else "Enum.AssetFetchStatus.Loading"
	end,
}
local extra = { Players = playersService, Lighting = lighting, ContentProvider = contentProvider }
local oldGetService = clientGame.GetService
clientGame.GetService = function(self, name)
	return extra[name] or oldGetService(self, name)
end
local camera = make("Camera", { Name = "Camera", ViewportSize = Vector2.new(1280, 720), CFrame = CFrame.new(0, 10, 20), FieldOfView = 70, CameraType = "Enum.CameraType.Custom", CameraSubject = humanoid }, Workspace)
Workspace.CurrentCamera = camera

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
for _, item in Items.List do
	if itemsFolder:FindFirstChild(item.Asset) == nil then
		local m = make("Model", { Name = item.Asset }, itemsFolder)
		m.PrimaryPart = make("Part", { Name = "Mesh", Size = Vector3.new(2, 3, 1), CFrame = CFrame.new(0, 1.5, 0), Color = Color3.fromRGB(200, 180, 40) }, m)
	end
end

-- Configuration privée (faux identifiants) : I26_1 à I26_9 = 9000001 à 9000009, Common à Secret = 9100001 à 9100007,
-- P29 = 9200001. Dossier rempli puis posé (comme la réplication : attributs présents à l'arrivée).
local I26 = {}
for i = 1, 9 do
	I26[i] = "rbxassetid://900000" .. i
end
local PRIZE = {
	Common = "rbxassetid://9100001",
	Uncommon = "rbxassetid://9100002",
	Rare = "rbxassetid://9100003",
	Epic = "rbxassetid://9100004",
	Legendary = "rbxassetid://9100005",
	Mythic = "rbxassetid://9100006",
	Secret = "rbxassetid://9100007",
}
local P29 = "rbxassetid://9200001"
local function placeConfig()
	local config = make("Folder", { Name = "SAS61AudioDev" })
	config:SetAttribute("P29", P29)
	for i = 1, 9 do
		config:SetAttribute("I26_" .. i, I26[i])
	end
	for rarity, id in PRIZE do
		if not (PASS == "incomplet" and rarity == "Secret") then
			config:SetAttribute(rarity, id)
		end
	end
	config.Parent = ReplicatedStorage
	return config
end
if PASS ~= "sansconfig" and PASS ~= "tardif" then
	placeConfig()
end

local REVELE = PASS == "revele" or PASS == "mutrevele"
if REVELE then
	make("Sound", { Name = "Unbox_Reveal", SoundId = "rbxassetid://9300001", Volume = 0.4, PlaybackSpeed = 0.9, TimePosition = 0.2 }, folder(folder(assets, "Sounds"), "Reveal"))
end

local FEATURES = sharedModule("Config/Features")
local Sons = requireModule(v29Folder:FindFirstChild("Sons"), "client")
local Scene = requireModule(sceneModule, "client")
advance(0.1)
local FX = folder(Workspace, "_RevealFX")
local STORE = make("Model", { Name = "STORE_Z2_NavireSud" }, Workspace)
STORE:SetAttribute("Zone", 2)
local shelfPart = make("Part", { Name = "Shelf", Size = Vector3.new(8, 1, 2), CFrame = CFrame.new(40, 2.5, -4) }, STORE)
local SHELF = buildBox("ShelfBox_01", STORE, CFrame.new(40, 3, -4))
SHELF:SetAttribute("BoxModelZone", 2)
SHELF:SetAttribute("BoxRarity", "Rare")
make("Attachment", { Name = "ShelfSlot_01" }, shelfPart)
local BASE = CFrame.lookAt(Vector3.new(40, 0, 0), Vector3.new(41, 0, 0))

local ROUTED = PASS == "on" or PASS == "prod" or PASS == "tardif" or PASS == "mutant"
local CONTACT = ROUTED or PASS == "incomplet" -- P29 indépendant du routeur (configuration incomplète : P29 quand même)

section("Interrupteurs (" .. PASS .. ")")
local ON = PASS ~= "off"
check(FEATURES.UnboxAudio61 == ON and FEATURES.UnboxAudio61Dev == ON, "UnboxAudio61 et UnboxAudio61Dev = " .. tostring(ON) .. " dans cette passe")
check(Scene.SelectionEnabled() == true, "film V29-Selection allumé (Audio61 n'agit que dedans)")

if REVELE then
	-- L-1057 : le son de révélation de Clément, un demi-ton de plus par rareté.
	section("E. Unbox_Reveal")
	local REVEAL = "rbxassetid://9300001"
	local seenPreload = 0
	for _, entry in PRELOADS do
		for _, id in entry.ids do
			if id == REVEAL then seenPreload += 1 end
		end
	end
	check(seenPreload == 1, `préchargé une fois, au chargement ({seenPreload})`)
	local function film(itemId, names)
		local ok, o = pcall(Scene.Options, {
			ItemId = itemId, Weight = 1.6, Effect = "", Plan = { Steps = { { Rarity = "Rare" } }, Odds = 10000, Luck = 2 },
			Base = BASE, Store = STORE, Exclude = {}, ShelfBox = SHELF, Folder = FX, Reduced = false,
		})
		check(ok and o ~= nil, `film de {itemId} ({tostring(o)})`)
		table.clear(PLAYED)
		if ok and o then
			for _, name in names do o.view.onCue(name, 0.7) end
			pcall(o.session.close)
		end
		return table.clone(PLAYED)
	end
	-- 0,9 × 2^(rang/12), en littéraux.
	local SPEEDS = { Common = 0.9, Uncommon = 0.95352, Rare = 1.01022, Epic = 1.07029, Legendary = 1.13393, Mythic = 1.20136, Secret = 1.27279 }
	local done = {}
	for _, item in Items.List do
		if SPEEDS[item.Rarity] and not done[item.Rarity] then
			done[item.Rarity] = item.Id
			local p = film(item.Id, { "Prize" })
			check(#p == 1 and p[1].id == REVEAL and near(p[1].volume, 0.4, 1e-9), `{item.Rarity} : Unbox_Reveal seul, au volume de Clément ({#p})`)
			check(p[1] and near(p[1].speed, SPEEDS[item.Rarity], 1e-4), `{item.Rarity} : vitesse {SPEEDS[item.Rarity]} ({p[1] and p[1].speed}) [cible du mutant]`)
		end
	end
	local any, count = nil, 0
	for _, id in done do any = id count += 1 end
	check(count == 7, `raretés essayées : {count}`)
	local rolls = film(any, { "Roll0", "Lid" })
	check(#rolls == 2 and rolls[1].id == I26[1] and rolls[2].id == Sons.Lid, "les autres repères ne changent pas")
	localPlayer:SetAttribute("SfxVolume", 0.5)
	local half = film(any, { "Prize" })
	localPlayer:SetAttribute("SfxVolume", 0)
	local mute = film(any, { "Prize" })
	localPlayer:SetAttribute("SfxVolume", 1)
	check(half[1] and near(half[1].volume, 0.2, 1e-9) and #mute == 0, "réglage SOUND EFFECTS : moitié, puis muet")
	NOTREADY[REVEAL] = true
	local cold = film(any, { "Prize" })
	NOTREADY[REVEAL] = nil
	check(#cold == 1 and cold[1].id == PRIZE[Items.ById[any].Rarity], "pas encore chargé : le son de sa rareté, comme avant")
	summary("banc audio61 " .. PASS)
	return
end

if PASS == "bloque" then
	-- L-953 (Clément 18/12, « sans blocage de l'ouverture ») : préchargement de la configuration qui ne revient jamais.
	section("D. préchargement bloqué : l'ouverture continue")
	check(Scene ~= nil and #PRELOADS == 2 and PRELOADS[2].hung == true, "module chargé alors que le préchargement de la configuration ne rend jamais la main")
	local optionsB = {
		ItemId = "Z2_Kraken", Weight = 1.6, Effect = "", Plan = { Steps = { { Rarity = "Rare" } }, Odds = 10000, Luck = 2 },
		Base = BASE, Store = STORE, Exclude = {}, ShelfBox = SHELF, Folder = FX, Reduced = false,
	}
	local okB, o = pcall(Scene.Options, optionsB)
	check(okB and o ~= nil, `Options prépare le film malgré le préchargement bloqué ({tostring(o)})`)
	if okB and o then
		table.clear(PLAYED)
		local co = coroutine.create(function()
			for _, name in { "Roll0", "Roll1", "Roll2", "Roll3", "Prize" } do
				o.view.onCue(name, 1)
			end
		end)
		local okCo = coroutine.resume(co)
		check(okCo and coroutine.status(co) == "dead", "onCue ne s'arrête jamais en attente d'un son (cinq repères joués d'un trait)")
		local kit = #PLAYED == 5
		for i, name in { "Roll0", "Roll1", "Roll2", "Roll3", "Prize" } do
			kit = kit and PLAYED[i] ~= nil and PLAYED[i].id == Sons[name] and PLAYED[i].speed == 1
		end
		check(kit, `sons pas chargés : un son du kit par repère, ni doublon ni silence ({#PLAYED} joué(s))`)
		table.clear(PLAYED)
		local t0 = now()
		local st = Scene.Start(o)
		check(st ~= nil, "film lancé")
		advance(3)
		local p29 = 0
		for _, e in PLAYED do
			if e.id == P29 then
				p29 += 1
			end
		end
		check(p29 == 0, "P29 pas chargé au contact : silence, le film continue")
		check(now() - t0 >= 3 - 1e-6, "le film avance (3 s simulées)")
		if st then
			Scene.Stop(st)
		end
	end
	summary("banc audio61 " .. PASS)
	return
end

local function has(list, id)
	for _, v in list do
		if v == id then
			return true
		end
	end
	return false
end
local function hasAllConfig(list)
	for i = 1, 9 do
		if not has(list, I26[i]) then
			return false
		end
	end
	for _, id in PRIZE do
		if not has(list, id) then
			return false
		end
	end
	return true
end

local function optionsFor(itemId, kg, over)
	local input = {
		ItemId = itemId,
		Weight = kg,
		Effect = "",
		Plan = { Steps = { { Rarity = "Rare" } }, Odds = 10000, Luck = 2 },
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
	local ok, options, why = pcall(Scene.Options, input)
	check(ok and options ~= nil, `Options({itemId}, {kg} kg) prépare un film ({tostring(if ok then why else options)})`)
	return if ok then options else nil
end
-- Joue les repères `names` (gain 1) sur onCue du film et rend ce qui a été joué.
local function cues(options, names)
	table.clear(PLAYED)
	for _, name in names do
		options.view.onCue(name, 1)
	end
	return table.clone(PLAYED)
end
local function close(options)
	if options then
		pcall(options.session.close)
	end
end

---------------------------------------------------------------- A. préchargement
section("A. préchargement")
local function listOf(i)
	return if PRELOADS[i] then PRELOADS[i].ids else {}
end
local function configSounds()
	local holder = SoundService:FindFirstChild("SAS61AudioDevSons")
	return if holder then holder:GetChildren() else {}
end
check(#PRELOADS >= 1 and #listOf(1) == 25 and has(listOf(1), Sons.Roll0) and not has(listOf(1), I26[1]), "au chargement : les 25 sons du kit")
if PASS == "tardif" then
	check(#PRELOADS == 1 and #configSounds() == 0, "sans configuration : rien d'autre")
	placeConfig()
	advance(0.1)
	check(#PRELOADS == 2 and #listOf(2) == 17 and hasAllConfig(listOf(2)) and has(listOf(2), P29), "configuration arrivée : ses 17 sons (P29 compris) préchargés tout de suite, sans attendre une ouverture")
elseif ROUTED then
	check(#PRELOADS == 2 and #listOf(2) == 17 and hasAllConfig(listOf(2)) and has(listOf(2), P29), "configuration présente : ses 17 sons (P29 compris) préchargés au chargement")
elseif PASS == "incomplet" then
	check(#PRELOADS == 2 and #listOf(2) == 1 and listOf(2)[1] == P29, "configuration incomplète (Secret absent) : P29 seul préchargé, aucun son du routeur")
else
	check(#PRELOADS == 1 and #configSounds() == 0, "rien de la configuration préchargé")
end
if CONTACT then
	local sounds = configSounds()
	local mute = #sounds == #listOf(2)
	for _, sound in sounds do
		mute = mute and sound:IsA("Sound") and sound.Volume == 0 and sound.IsPlaying ~= true and has(listOf(2), sound.SoundId)
	end
	check(mute and PRELOADS[2] and PRELOADS[2].list[1] and PRELOADS[2].list[1].Parent == SoundService:FindFirstChild("SAS61AudioDevSons"),
		"Sound préchargés : muets, jamais joués, gardés dans SoundService.SAS61AudioDevSons")
end

-- L'Index de la zone 2 (gagnant Z2_Kraken) : premier et dernier rang.
local probe = optionsFor("Z2_Kraken", 1.6)
advance(0.1)
local index = if probe then probe.result.Index else {}
close(probe)
check(#index >= 9, `Index de la zone 2 : au moins 9 objets ({#index})`)
local FIRST, LAST = index[1] and index[1].Id, index[#index] and index[#index].Id
local firstRarity = FIRST and Items.ById[FIRST].Rarity
local lastRarity = LAST and Items.ById[LAST].Rarity
local preloadsBefore = #PRELOADS
if PASS == "tardif" then
	-- Première ouverture à froid après l'arrivée de la configuration : dernier rang sous 10 kg, 5 crans, tous en I26.
	local cold = optionsFor(LAST, 1.6)
	local p = cues(cold, { "Roll0", "Roll1", "Roll2", "Roll3", "Roll4" })
	check(#p == 5 and p[1].id == I26[1] and p[5].id == I26[5], "à froid, 5 crans : roulette I26 jusqu'au bout, pas de retour au kit")
	close(cold)
end

---------------------------------------------------------------- B. routage
section("B. crans et révélation")
local ROLLS = { "Roll0", "Roll1", "Roll2", "Roll3", "Roll4", "Roll5", "Roll6", "Roll7", "Roll8" }
if ROUTED then
	-- Rang 1, 1,6 kg : 4 crans I26_1 à I26_4, puis le kit.
	local o = optionsFor(FIRST, 1.6)
	local p = cues(o, ROLLS)
	local okIds = #p == 9
	for i = 1, 4 do
		okIds = okIds and p[i].id == I26[i]
	end
	for i = 5, 9 do
		okIds = okIds and p[i].id == Sons["Roll" .. (i - 1)]
	end
	check(okIds, "rang 1 : 4 crans I26_1 à I26_4, crans suivants sur le kit [cible du mutant]")
	check(p[1] and near(p[1].volume, 0.546, 1e-9) and near(p[1].speed, 1, 1e-12), "premier cran : gain 0,7 × 0,78 = 0,546, vitesse 1")
	-- Dernier des 4 crans : WAV calé à 3/8 de la montée, +1,8 demi-ton visé : 1,125 demi-ton de plus (2^(1,125/12)).
	check(p[4] and near(p[4].speed, 1.0671, 1e-4), `quatrième cran (dernier) à +1,8 demi-ton : vitesse 1,0671 ({p[4] and p[4].speed})`)
	check(p[5] and near(p[5].speed, 1, 1e-12) and near(p[5].volume, 1, 1e-12), "cran en trop : kit, gain et vitesse d'origine")
	local prize = cues(o, { "Prize", "Lid", "Unlock" })
	check(prize[1] and prize[1].id == PRIZE[firstRarity] and near(prize[1].volume, 1, 1e-12) and near(prize[1].speed, 1, 1e-12),
		`Prize : R de la rareté gagnée ({firstRarity}), gain et vitesse d'origine`)
	check(prize[2] and prize[2].id == Sons.Lid and prize[3] and prize[3].id == Sons.Unlock, "autres repères (Lid, Unlock) : kit")
	close(o)

	-- Nouveau film : sa propre progression, de I26_1.
	o = optionsFor(LAST, 1.6)
	p = cues(o, { "Roll0", "Roll1", "Roll2", "Roll3", "Roll3", "Roll4" })
	check(#p == 6 and p[1].id == I26[1] and p[4].id == I26[4] and p[5].id == I26[5] and p[6].id == Sons.Roll4,
		"dernier rang, sous 10 kg : 5 crans (Roll3 répété = cran suivant), puis le kit ; nouveau film repart de I26_1")
	-- Cinquième cran (dernier) : WAV calé à 4/8 de la montée : 0,9 demi-ton de plus (2^(0,9/12)).
	check(p[5] and near(p[5].speed, 1.05337, 1e-4), `cinquième cran (dernier) à +1,8 demi-ton : vitesse 1,0534 ({p[5] and p[5].speed})`)
	local prizeLast = cues(o, { "Prize" })
	check(prizeLast[1] and prizeLast[1].id == PRIZE[lastRarity], `Prize du dernier rang : R de sa rareté ({lastRarity})`)
	close(o)

	o = optionsFor(LAST, 500)
	p = cues(o, ROLLS)
	local nine = #p == 9
	for i = 1, 9 do
		nine = nine and p[i].id == I26[i] and near(p[i].speed, 1, 1e-12) and near(p[i].volume, 0.546, 1e-9)
	end
	check(nine, "dernier rang, 500 kg : 9 crans I26_1 à I26_9, à la hauteur et au niveau des WAV (vitesse 1, gain 0,546)")
	close(o)

	-- Volume coupé : le cran avance quand même.
	o = optionsFor(FIRST, 1.6)
	localPlayer:SetAttribute("SfxVolume", 0)
	p = cues(o, { "Roll0" })
	localPlayer:SetAttribute("SfxVolume", 1)
	local after = cues(o, { "Roll1" })
	check(#p == 0 and after[1] and after[1].id == I26[2], "volume coupé : rien joué, mais le cran avance (cran suivant I26_2)")
	close(o)
	o = optionsFor(LAST, 500)
	localPlayer:SetAttribute("SfxVolume", 0.5)
	after = cues(o, { "Roll0" })
	localPlayer:SetAttribute("SfxVolume", 1)
	check(after[1] and after[1].id == I26[1] and near(after[1].volume, 0.273, 1e-9), "réglage SOUND EFFECTS à 0,5 appliqué au son routé (0,546 × 0,5 = 0,273)")
	close(o)

	-- Chargement relu au premier cran et à Prize (pas à la préparation du film).
	NOTREADY[I26[5]] = true
	NOTREADY[PRIZE[lastRarity]] = true
	o = optionsFor(LAST, 1.6)
	NOTREADY[I26[5]] = nil
	p = cues(o, { "Roll0", "Roll1", "Roll2", "Roll3", "Roll4" })
	check(#p == 5 and p[1].id == I26[1] and p[5].id == I26[5], "I26_5 chargé entre la préparation du film et le premier cran : roulette I26 (relu au premier cran)")
	local early = cues(o, { "Prize" })
	close(o)
	check(early[1] and early[1].id == Sons.Prize, "Prize pas encore chargé à son repère : kit")
	o = optionsFor(LAST, 1.6)
	cues(o, { "Roll0" })
	NOTREADY[PRIZE[lastRarity]] = nil
	p = cues(o, { "Prize" })
	check(p[1] and p[1].id == PRIZE[lastRarity], "Prize chargé entre le premier cran et la révélation : R de la rareté (relu à Prize)")
	close(o)

	-- Son pas chargé : repli du roulement entier, Prize indépendant ; puis Prize seul.
	NOTREADY[I26[2]] = true
	o = optionsFor(FIRST, 1.6)
	p = cues(o, { "Roll0", "Roll1", "Prize" })
	check(p[1].id == Sons.Roll0 and p[2].id == Sons.Roll1 and p[3].id == PRIZE[firstRarity], "un cran pas chargé : tout le roulement sur le kit, Prize routé quand même")
	close(o)
	NOTREADY[I26[2]] = nil
	NOTREADY[PRIZE[firstRarity]] = true
	o = optionsFor(FIRST, 1.6)
	p = cues(o, { "Roll0", "Prize" })
	check(p[1].id == I26[1] and p[2].id == Sons.Prize, "Prize pas chargé : Prize sur le kit, roulement routé")
	close(o)
	NOTREADY[PRIZE[firstRarity]] = nil

	-- Film hors V29-Selection (V29 d'avant, Qte = false) : kit.
	o = optionsFor(FIRST, 1.6, { Qte = false })
	p = cues(o, { "Roll0", "Prize" })
	check(p[1] and p[1].id == Sons.Roll0 and p[2] and p[2].id == Sons.Prize, "film hors V29-Selection : sons du kit")
	close(o)
else
	local o = optionsFor(FIRST, 1.6)
	local p = cues(o, { "Roll0", "Roll1", "Roll2", "Roll3", "Roll4", "Prize", "Lid" })
	local kit = #p == 7
	local names = { "Roll0", "Roll1", "Roll2", "Roll3", "Roll4", "Prize", "Lid" }
	for i, name in names do
		kit = kit and p[i].id == Sons[name] and near(p[i].volume, 1, 1e-12) and near(p[i].speed, 1, 1e-12)
	end
	check(kit, "sons du kit (Sons.luau), gain et vitesse d'origine, comme avant")
	close(o)
	local o2 = optionsFor(LAST, 500)
	p = cues(o2, { "Roll0", "Prize" })
	check(p[1] and p[1].id == Sons.Roll0 and p[2] and p[2].id == Sons.Prize, "500 kg : kit aussi")
	close(o2)
end

---------------------------------------------------------------- C. P29, contact du colis
section("C. P29 au contact du colis")
local function p29s(from)
	local out = {}
	for _, e in PLAYED do
		if e.id == P29 and e.t >= from - 1e-9 then
			table.insert(out, e)
		end
	end
	return out
end
-- Chute directe (sans crochetage) : film lu par Start, contact à 0,32 s.
local direct = optionsFor(FIRST, 1.6)
table.clear(PLAYED)
local t0 = now()
local st = direct and Scene.Start(direct)
advance(1.2)
local hits = p29s(t0)
if CONTACT then
	check(direct and direct.contactAt == 0.32, "chute directe : contact prévu à 0,32 s")
	check(#hits == 1 and hits[1].t - t0 >= 0.32 - 1e-9 and hits[1].t - t0 <= 0.32 + FRAME + 1e-6 and near(hits[1].volume, 1, 1e-12),
		`chute directe : P29 une seule fois, à la première image après 0,32 s ({#hits} ; {hits[1] and hits[1].t - t0})`)
else
	check(direct and direct.contactAt == nil and #hits == 0, "aucun P29 (pas de configuration utilisable ou coupé)")
end
if st then
	Scene.Stop(st)
end
advance(0.2)
-- Après un crochetage (Grounded) : la caisse est déjà posée, rien.
local handed = optionsFor(LAST, 500, { Qte = true, PickScale = 1, Crate = boxes:FindFirstChild("BOX_Z2_Uncommon") })
table.clear(PLAYED)
t0 = now()
st = handed and Scene.Start(handed)
advance(1.2)
check(handed and handed.contactAt == nil and #p29s(t0) == 0, "film après crochetage (Grounded) : aucun P29, pas de doublon")
if st then
	Scene.Stop(st)
end
advance(0.2)
-- Crochetage V29-Selection : levée 0,22 s puis chute 0,32 s, contact à 0,54 s.
table.clear(PLAYED)
t0 = now()
local okPick, pick, why = pcall(Scene.PickStart, { Base = BASE, ShelfBox = SHELF, Rarity = "Rare", Luck = 1, Zone = 2, Folder = FX, Store = STORE, Exclude = {} })
check(okPick and pick ~= nil, `crochetage V29 lancé ({tostring(if okPick then why else pick)})`)
advance(1.5)
hits = p29s(t0)
if CONTACT then
	check(#hits == 1 and hits[1].t - t0 >= 0.54 - 1e-9 and hits[1].t - t0 <= 0.54 + FRAME + 1e-6,
		`crochetage : P29 une seule fois, à la première image après 0,54 s ({#hits} ; {hits[1] and hits[1].t - t0})`)
else
	check(#hits == 0, "crochetage : aucun P29")
end
if okPick and pick then
	Scene.PickStop(pick)
end
advance(0.2)
if CONTACT then
	-- P29 pas chargé, ou volume coupé : silence pour ce geste (rien d'autre ne change).
	NOTREADY[P29] = true
	local o = optionsFor(FIRST, 1.6)
	table.clear(PLAYED)
	t0 = now()
	st = o and Scene.Start(o)
	advance(1.0)
	check(#p29s(t0) == 0, "P29 pas chargé au contact : silence")
	if st then
		Scene.Stop(st)
	end
	NOTREADY[P29] = nil
	advance(0.2)
	localPlayer:SetAttribute("SfxVolume", 0)
	o = optionsFor(FIRST, 1.6)
	table.clear(PLAYED)
	t0 = now()
	st = o and Scene.Start(o)
	advance(1.0)
	localPlayer:SetAttribute("SfxVolume", 1)
	check(#p29s(t0) == 0, "volume SOUND EFFECTS à 0 : P29 muet")
	if st then
		Scene.Stop(st)
	end
end
check(#PRELOADS == preloadsBefore, "aucun nouveau préchargement pendant les ouvertures (tout est passé à l'arrivée de la configuration)")

summary("banc audio61 " .. PASS)
