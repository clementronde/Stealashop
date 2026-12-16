-- Banc fidelitelotH : voir run.sh. SOURCES et PASS sont posés avant ce fichier.
local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC [" .. PASS .. "] " .. label)
	end
end
local function has(path, text)
	return string.find(SOURCES[path], text, 1, true) ~= nil
end
local function before(path, a, b) -- a se trouve avant b dans le fichier
	local ia = string.find(SOURCES[path], a, 1, true)
	local ib = string.find(SOURCES[path], b, 1, true)
	return ia ~= nil and ib ~= nil and ia < ib
end

---------------------------------------------------------------- faux Roblox minimal
local now = 0
local pending = {}
task = {
	delay = function(s, fn)
		table.insert(pending, { at = now + s, fn = fn })
	end,
	spawn = function(fn, ...)
		fn(...)
	end,
	wait = function() end,
}
local function advance(seconds)
	local limit = now + seconds
	while true do
		local best
		for i, p in pending do
			if p.at <= limit and (best == nil or p.at < pending[best].at) then
				best = i
			end
		end
		if best == nil then
			break
		end
		local p = table.remove(pending, best)
		now = p.at
		p.fn()
	end
	now = limit
end

Random = { new = function() return { NextNumber = function() return 0.5 end, NextInteger = function(_, a) return a end } end }
Vector3 = { new = function(x, y, z) return { X = x or 0, Y = y or 0, Z = z or 0 } end }
Vector3.zero = Vector3.new(0, 0, 0)
CFrame = { new = function(p) return { Position = p } end }
Color3 = {
	new = function(r, g, b) return { R = r, G = g, B = b } end,
	fromHex = function(hex) return { hex = hex } end,
}
ColorSequenceKeypoint = { new = function(t, v) return { Time = t, Value = v } end }
ColorSequence = { new = function(a) return { Keypoints = if a.Value ~= nil or a.hex ~= nil or a.R ~= nil then { { Time = 0, Value = a } } else a } end }
TweenInfo = { new = function() return {} end }
local enumProxy
enumProxy = setmetatable({}, { __index = function() return enumProxy end })
Enum = enumProxy

local ISA = {
	Model = { "Model", "PVInstance" },
	Part = { "Part", "BasePart", "PVInstance" },
	Attachment = { "Attachment", "PVInstance" },
	ParticleEmitter = { "ParticleEmitter" },
	PointLight = { "PointLight", "Light" },
	Sound = { "Sound" },
	ModuleScript = { "ModuleScript", "LuaSourceContainer" },
	Folder = { "Folder" },
}
local methods = {}
local mt = {}
local function newInstance(class, name)
	return setmetatable({ ClassName = class, Name = name or class, _kids = {}, _attrs = {}, _parent = false }, mt)
end
local function setParent(self, parent)
	local old = rawget(self, "_parent")
	if old then
		table.remove(old._kids, table.find(old._kids, self))
	end
	rawset(self, "_parent", parent or false)
	if parent then
		table.insert(parent._kids, self)
	end
end
mt.__index = function(self, key)
	if methods[key] then
		return methods[key]
	end
	if key == "Parent" then
		local p = rawget(self, "_parent")
		return if p then p else nil
	end
	for _, kid in rawget(self, "_kids") do
		if kid.Name == key then
			return kid
		end
	end
	return nil
end
mt.__newindex = function(self, key, value)
	if key == "Parent" then
		setParent(self, value)
	else
		rawset(self, key, value)
	end
end
function methods.IsA(self, class)
	if class == "Instance" or self.ClassName == class then
		return true
	end
	local list = ISA[self.ClassName]
	return list ~= nil and table.find(list, class) ~= nil
end
function methods.FindFirstChild(self, name, recursive)
	for _, kid in self._kids do
		if kid.Name == name then
			return kid
		end
	end
	if recursive then
		for _, kid in self._kids do
			local found = kid:FindFirstChild(name, true)
			if found then
				return found
			end
		end
	end
	return nil
end
function methods.WaitForChild(self, name)
	return self:FindFirstChild(name) or error("WaitForChild " .. name .. " absent de " .. self.Name)
end
function methods.GetChildren(self)
	return table.clone(self._kids)
end
function methods.GetDescendants(self)
	local list = {}
	local function walk(node)
		for _, kid in node._kids do
			table.insert(list, kid)
			walk(kid)
		end
	end
	walk(self)
	return list
end
function methods.IsDescendantOf(self, other)
	local node = rawget(self, "_parent")
	while node do
		if node == other then
			return true
		end
		node = rawget(node, "_parent")
	end
	return false
end
function methods.SetAttribute(self, k, v)
	self._attrs[k] = v
end
function methods.GetAttribute(self, k)
	return self._attrs[k]
end
function methods.Clone(self)
	local copy = newInstance(self.ClassName, self.Name)
	for k, v in pairs(self) do
		if k ~= "_kids" and k ~= "_parent" and k ~= "_attrs" then
			rawset(copy, k, v)
		end
	end
	for k, v in self._attrs do
		copy._attrs[k] = v
	end
	for _, kid in self._kids do
		setParent(kid:Clone(), copy)
	end
	return copy
end
function methods.Destroy(self)
	rawset(self, "Destroyed", true)
	setParent(self, nil)
end
function methods.PivotTo(self, cf)
	rawset(self, "_pivot", cf)
end
function methods.GetPivot(self)
	return rawget(self, "_pivot") or CFrame.new(Vector3.zero)
end
function methods.Emit(self, n)
	local list = rawget(self, "Emitted") or {}
	table.insert(list, n)
	rawset(self, "Emitted", list)
end
Instance = { new = function(class) return newInstance(class) end }
local function make(class, name, parent, attrs, props)
	local i = newInstance(class, name)
	for k, v in attrs or {} do
		i._attrs[k] = v
	end
	for k, v in props or {} do
		rawset(i, k, v)
	end
	if parent then
		i.Parent = parent
	end
	return i
end

local tags = {}
local function signal() return { Connect = function() return { Disconnect = function() end } end } end
local ReplicatedStorage = make("Folder", "ReplicatedStorage")
local Workspace = make("Folder", "Workspace")
make("Folder", "Terrain", Workspace)
local isDevNow = PASS == "on" or PASS == "dev"
local localPlayer = { UserId = 1 }
local services = {
	ReplicatedStorage = ReplicatedStorage,
	Workspace = Workspace,
	Players = { LocalPlayer = localPlayer, GetPlayers = function() return {} end, GetPlayerByUserId = function() return nil end },
	CollectionService = {
		GetTagged = function(_, tag) return tags[tag] or {} end,
		GetInstanceAddedSignal = signal,
	},
	RunService = { IsStudio = function() return true end, Heartbeat = signal() },
	TweenService = { Create = function() return { Play = function() end } end },
}
game = { GetService = function(_, name) return services[name] or error("service " .. name) end }
function services.RunService.IsStudio() return true end

local function module(parent, name, source, value)
	local m = make("ModuleScript", name, parent)
	rawset(m, "_source", source)
	rawset(m, "_value", value)
	return m
end
local fakeRequire
function fakeRequire(m)
	local v = rawget(m, "_value")
	if v ~= nil then
		return v
	end
	local source = rawget(m, "_source")
	assert(source, "require sans source : " .. m.Name)
	local fn = assert(loadstring(source, "=" .. m.Name))
	setfenv(fn, setmetatable({
		script = m, require = fakeRequire, task = task, game = game, Random = Random, Vector3 = Vector3, CFrame = CFrame,
		Color3 = Color3, ColorSequence = ColorSequence, ColorSequenceKeypoint = ColorSequenceKeypoint, TweenInfo = TweenInfo,
		Enum = Enum, Instance = Instance,
	}, { __index = _G }))
	local result = fn()
	rawset(m, "_value", result)
	return result
end
local Shared = make("Folder", "Shared", ReplicatedStorage)
local Config = make("Folder", "Config", Shared)
module(Config, "DeepFreeze", SOURCES["shared/Config/DeepFreeze.luau"])
module(Config, "Vfx", SOURCES["shared/Config/Vfx.luau"])
module(Config, "Rarities", SOURCES["shared/Config/Rarities.luau"])
module(Config, "Items", SOURCES["shared/Config/Items.luau"])
module(Config, "Features", SOURCES["shared/Config/Features.luau"])
module(Config, "LiveFeatures", SOURCES["shared/Config/LiveFeatures.luau"])
local productIds = { IsDev = isDevNow }
module(Config, "ProductIds", nil, productIds)
module(Config, "Settings", nil, { VfxReduced = function() return false end })
module(Config, "Mutations", nil, {})
module(Config, "Weight", nil, {})
module(Config, "Formulas", nil, { RoundIncome = function(n) return n end, ItemIncome = function() return 1 end })
module(Config, "Announce", nil, { ValueGap = 0 })
module(Shared, "LiveFeatures", SOURCES["shared/LiveFeatures.luau"])
module(Shared, "ItemOdds", nil, {})
module(Shared, "ItemWeight", nil, {})
module(Shared, "Format", nil, {})
module(Shared, "Announce", nil, { valueOn = function() return false end, itemValue = function() end })
local fired = {}
local netFolder = make("Folder", "Net", Shared)
module(netFolder, "Net", nil, {
	Server = {
		Fireworks = { FireAll = function(_, ...) table.insert(fired, table.pack(...)) end },
		ServerWin = { Fire = function() end },
	},
	Client = { Fireworks = { Connect = function() end } },
})

local Rarities = fakeRequire(Config:FindFirstChild("Rarities"))
local Items = fakeRequire(Config:FindFirstChild("Items"))
local Features = fakeRequire(Config:FindFirstChild("Features"))

local function itemOf(rarity)
	for _, item in Items.List do
		if item.Rarity == rarity then
			return item.Id
		end
	end
	error("aucun objet " .. rarity)
end

---------------------------------------------------------------- C interrupteurs
local expectX = PASS == "on"
local expectD = PASS ~= "off"
for _, name in { "TruckExplosionFx", "FireworksRarity", "EventShelfSounds" } do
	check(Features[name] == expectX, "C1 " .. name .. " = " .. tostring(expectX) .. " dans la copie testée")
	check(Features[name .. "Dev"] == expectD, "C2 " .. name .. "Dev = " .. tostring(expectD))
end

---------------------------------------------------------------- V VfxController (client)
local fx = make("Folder", "Assets", ReplicatedStorage)
local fxFolder = make("Folder", "FX", fx)
local function addEmitter(model, name, attrs)
	return make("ParticleEmitter", name, model, attrs)
end
local fireworksTemplate = make("Model", "FX_Fireworks", fxFolder, { Duration = 5 })
make("Part", "Root", fireworksTemplate)
addEmitter(fireworksTemplate, "Flash", { EmitCount = 10, RarityTint = true })
addEmitter(fireworksTemplate, "Stars", { EmitCount = 20, RarityTint = true })
addEmitter(fireworksTemplate, "Crackle", { EmitCount = 30, RarityTint = true, MinRarity = "Legendary" })
addEmitter(fireworksTemplate, "Smoke", { EmitCount = 5 })
make("PointLight", "Light", fireworksTemplate, { RarityTint = true, FadeTime = 0 })
local boomTemplate = make("Model", "FX_TruckExplosion", fxFolder, { Duration = 3 })
make("Part", "Root", boomTemplate)
addEmitter(boomTemplate, "Fire", { EmitCount = 40 })
make("Sound", "Boom", boomTemplate)
make("PointLight", "Light", boomTemplate, { FadeTime = 0.5 })
local pointA = make("Part", "FireworksPoint_N", Workspace, nil, { CFrame = CFrame.new(Vector3.new(22, 24, 67)) })
local pointB = make("Part", "FireworksPoint_S", Workspace, nil, { CFrame = CFrame.new(Vector3.new(22, 24, -67)) })
tags["FireworksPoint"] = { pointA, pointB }

local vfxModule = make("Folder", "Controllers", make("Folder", "Client"))
local VfxModule = module(vfxModule, "VfxController", SOURCES["client/Controllers/VfxController.luau"])
local okLoad, Vfx = pcall(fakeRequire, VfxModule)
check(okLoad and type(Vfx) == "table", "V0 VfxController se charge (" .. tostring(Vfx) .. ")")
Vfx = if okLoad then Vfx else {}

local function copies(name)
	local list = {}
	for _, kid in Workspace._kids do
		if kid.Name == name then
			table.insert(list, kid)
		end
	end
	return list
end
local function child(model, name)
	return model:FindFirstChild(name, true)
end
local function emitted(emitter)
	local list = rawget(emitter, "Emitted")
	return if list then list[1] else nil
end
local function firstHex(seq)
	return if seq and seq.Keypoints and seq.Keypoints[1] and seq.Keypoints[1].Value then seq.Keypoints[1].Value.hex else nil
end
local function fire(rarity)
	advance(6) -- les copies d'avant (Duration 5) sont parties : les points sont libres
	local ok, n = pcall(function() return Vfx.Fireworks(rarity) end)
	return ok and n or -1, copies("FX_Fireworks")
end

local n, list = fire("Legendary")
check(n == 2 and #list == 2, "F1 Légendaire : un tir sur chacun des 2 points")
local c = list[1]
check(c ~= nil and firstHex(child(c, "Stars").Color) == "#FFC21A", "F2 Légendaire : Stars teintée #FFC21A")
check(c ~= nil and firstHex(child(c, "Flash").Color) == "#FFC21A", "F3 Légendaire : Flash teintée #FFC21A")
check(c ~= nil and child(c, "Light").Color ~= nil and child(c, "Light").Color.hex == "#FFC21A", "F4 Légendaire : lumière teintée #FFC21A")
check(c ~= nil and child(c, "Smoke").Color == nil, "F5 émetteur sans RarityTint : couleur de Clément gardée")
check(c ~= nil and emitted(child(c, "Crackle")) == 30, "F6 Légendaire : Crackle part (MinRarity = Legendary)")
check(c ~= nil and emitted(child(c, "Smoke")) == 5, "F7 les autres émetteurs partent avec leur EmitCount")
check(fireworksTemplate:FindFirstChild("Stars").Color == nil, "F8 le modèle de Clément n'est pas modifié")

n, list = fire("Common")
c = list[1]
check(n == 2 and c ~= nil and firstHex(child(c, "Stars").Color) == "#B0B7C3", "F9 Commun : Stars teintée #B0B7C3")
check(c ~= nil and emitted(child(c, "Crackle")) == nil, "F10 Commun : Crackle ne part pas (sous MinRarity)")
check(c ~= nil and emitted(child(c, "Stars")) == 20, "F11 Commun : les autres partent")

n, list = fire("Epic")
c = list[1]
check(c ~= nil and emitted(child(c, "Crackle")) == nil, "F12 Épique : Crackle ne part pas")
n, list = fire("Mythic")
c = list[1]
check(c ~= nil and emitted(child(c, "Crackle")) == 30, "F13 Mythique : Crackle part")

n, list = fire("Secret")
c = list[1]
local keys = c and child(c, "Stars").Color and child(c, "Stars").Color.Keypoints or {}
check(#keys == 5 and keys[1].Value.hex == "#FF3B3B" and keys[5].Value.hex == "#A855F7" and keys[1].Time == 0 and keys[5].Time == 1, "F14 Secret : suite arc-en-ciel de 5 couleurs, du rouge au violet")

for _, bad in { "Bogus", "" } do
	n, list = fire(bad)
	c = list[1]
	check(n == 2 and c ~= nil and child(c, "Stars").Color == nil and emitted(child(c, "Crackle")) == 30, "F15 rareté inconnue « " .. bad .. " » : comme avant (ni teinte, Crackle part)")
end
n, list = fire(nil)
c = list[1]
check(n == 2 and c ~= nil and child(c, "Stars").Color == nil and child(c, "Light").Color == nil and emitted(child(c, "Crackle")) == 30, "F16 sans rareté : exactement comme avant")

-- Explosion (F-084)
advance(10)
local origin = Vector3.new(100, 5, 0)
local boomsBefore = #copies("FX_TruckExplosion")
local ok, played = pcall(function() return Vfx.Explosion(origin) end)
local boom = copies("FX_TruckExplosion")
if PASS == "off" or PASS == "prod" then
	check(ok and played == false and #boom == boomsBefore, "E1 interrupteur coupé : false, aucun effet posé (native gardée par l'appelant)")
else
	check(ok and played == true and #boom == boomsBefore + 1, "E1 allumé : true et FX_TruckExplosion posé")
	local b = boom[#boom]
	check(b ~= nil and emitted(child(b, "Fire")) == 40, "E2 Emit(EmitCount) de l'émetteur de Clément")
	check(b ~= nil and child(b, "Boom") == nil, "E3 le Sound de la copie est retiré : SFX_TruckExplosion reste seul")
	check(boomTemplate:FindFirstChild("Boom") ~= nil, "E4 le modèle de Clément garde son Sound")
	check(b ~= nil and b._pivot ~= nil and b._pivot.Position.X == 100, "E5 posé à BlastPoint (origin)")
	advance(4)
	check(b ~= nil and rawget(b, "Destroyed") == true, "E6 copie détruite après Duration (3 s)")
	local saved = boomTemplate
	boomTemplate.Parent = nil
	local ok2, played2 = pcall(function() return Vfx.Explosion(origin) end)
	check(ok2 and played2 == false, "E7 modèle absent : false, l'Explosion native de l'appelant sert de repli")
	boomTemplate.Parent = fxFolder
end
if PASS == "dev" then
	productIds.IsDev = false
	local okp, playedp = pcall(function() return Vfx.Explosion(origin) end)
	check(okp and playedp == false, "E8 …Dev allumé mais hors du jeu DEV : false")
	productIds.IsDev = true
end

-- Appelants : l'effet d'abord, l'Explosion native seulement s'il n'est pas parti
local T, V = "client/Controllers/TruckController.luau", "client/Controllers/ArmoredVanController.luau"
check(has(T, "and not explosionFxPlayed(origin) then") and before(T, "not explosionFxPlayed(origin)", 'Instance.new("Explosion")'), "A1 camion : native seulement si l'effet n'est pas parti (et sous ExplosionFx, FX_MAX_AGE)")
check(has(V, "if explosionFxPlayed(origin) then") and before(V, "explosionFxPlayed(origin)", 'Instance.new("Explosion")'), "A2 fourgon : native seulement si l'effet n'est pas parti")
check(before(V, "MarkerSounds.playSound(template, holder)", "explosionFxPlayed(origin)"), "A3 fourgon : le son SFX_TruckExplosion est joué avant, une fois")
check(before(T, "playAt(boom, origin, EXPLOSION_HOLDER)", "not explosionFxPlayed(origin)"), "A4 camion : le son SFX_TruckExplosion reste joué avant, une fois")
check(has(T, '.Explosion(origin) == true') and has(V, '.Explosion(origin) == true'), "A5 les deux passent par VfxController.Explosion")

---------------------------------------------------------------- S CelebrationService (serveur)
local Services = make("Folder", "Services")
local carryHandlers = {}
module(Services, "CarryService", nil, {
	OnCarryEnded = function(fn) table.insert(carryHandlers, fn) end,
	OnCarryStarted = function() end,
})
local CelebrationModule = module(Services, "CelebrationService", SOURCES["server/Services/CelebrationService.luau"])
local okC, Celebration = pcall(fakeRequire, CelebrationModule)
check(okC and type(Celebration) == "table", "S0 CelebrationService se charge (" .. tostring(Celebration) .. ")")
if okC then
	Celebration.Start()
	local ended = carryHandlers[1]
	local function send(payload)
		fired = {}
		local okE = pcall(ended, { UserId = 5 }, payload, "Consumed", "")
		return okE, fired
	end
	local legendary, common, secret = itemOf("Legendary"), itemOf("Common"), itemOf("Secret")
	-- Rareté lue par le serveur dans Config/Items : le payload ne la fournit pas, et un faux champ Rarity ne compte pas.
	local okE, sent = send({ Kind = "Item", ItemId = legendary })
	check(okE and #sent == 1, "S1 un objet ramené : un seul FireAll")
	if expectD and PASS ~= "prod" then
		check(sent[1].n == 1 and sent[1][1] == "Legendary", "S2 rareté « Legendary » dans le remote (lue dans Config/Items)")
		okE, sent = send({ Kind = "Item", ItemId = common })
		check(sent[1] and sent[1].n == 1 and sent[1][1] == "Common", "S3 objet Commun : « Common »")
		okE, sent = send({ Kind = "Item", ItemId = secret })
		check(sent[1] and sent[1][1] == "Secret", "S4 objet Secret : « Secret »")
		okE, sent = send({ Kind = "Item", ItemId = legendary, Rarity = "Common" })
		check(sent[1] and sent[1][1] == "Legendary", "S5 un champ Rarity du payload est ignoré : la rareté vient de Config/Items")
		okE, sent = send({ Kind = "Item", ItemId = "Inconnu_Zzz" })
		check(sent[1] and sent[1].n == 0, "S6 objet inconnu : remote sans argument, comme avant")
		okE, sent = send({ Kind = "Item" })
		check(sent[1] and sent[1].n == 0, "S7 payload sans ItemId : sans argument")
	else
		check(sent[1] and sent[1].n == 0, "S2 coupé : remote sans argument, comme avant")
		okE, sent = send({ Kind = "Item", ItemId = secret })
		check(sent[1] and sent[1].n == 0, "S3 coupé : toujours sans argument (Secret)")
	end
	fired = {}
	pcall(ended, { UserId = 5 }, { Kind = "Item", ItemId = legendary }, "Dropped", "")
	check(#fired == 0, "S8 un objet pas ramené : aucun feu")
end

---------------------------------------------------------------- D remote Fireworks (Net/Definitions)
local Definitions = loadstring(SOURCES["shared/Net/Definitions.luau"], "=Definitions")
setfenv(Definitions, setmetatable({ script = {} }, { __index = _G }))
local defs = Definitions()
local entry
for _, def in defs.List do
	if def.Name == "Fireworks" then
		entry = def
	end
end
local arg1 = entry and entry.Args[1]
check(entry ~= nil and entry.Direction == "ServerToClient" and entry.Reliable == true, "D1 Fireworks va du serveur aux clients : aucune valeur ne vient d'un client")
check(arg1 ~= nil and #entry.Args == 1 and arg1.Name == "rarity" and arg1.Kind == "string" and arg1.Max == 32 and arg1.Optional == true, "D2 un seul argument : rarity, chaîne de 32 au plus, facultatif (appel sans argument toujours valide)")

---------------------------------------------------------------- O ShelfOpenController (F-020)
local SO = "client/Controllers/ShelfOpenController.luau"
if true then
	check(has(SO, 'local SOUND_TICK = "UI_Click"') and has(SO, "playSound(SOUND_TICK, session.Core, Logic.tickPitch(tick, total))"), "O1 l'ancien tic (UI_Click qui monte) reste là pour l'interrupteur coupé")
	check(has(SO, 'local SOUND_ODDS_TICK = "Unbox_OddsTick"') and has(SO, "playSound(SOUND_ODDS_TICK, session.Core)"), "O2 Unbox_OddsTick joué sans argument de hauteur")
	check(not has(SO, "playSound(SOUND_ODDS_TICK, session.Core,"), "O3 aucune hauteur donnée à Unbox_OddsTick")
	check(has(SO, 'local SOUND_TIER_NOTE = "Unbox_TierNote"') and has(SO, "tierBefore > 0 and tier.index > tierBefore and eventSoundsOn()"), "O4 Unbox_TierNote seulement à un palier franchi en montée, jamais au premier affichage")
	check(has(SO, 'On("EventShelfSounds")') and before(SO, "if eventSoundsOn() then\n\t\t\t\tplaySound(SOUND_ODDS_TICK", "playSound(SOUND_TICK, session.Core, Logic.tickPitch(tick, total))"), "O5 lu à chaque tic derrière EventShelfSounds")
end

print(string.format("%d vérification(s), %d échec(s)", checks, fails))
