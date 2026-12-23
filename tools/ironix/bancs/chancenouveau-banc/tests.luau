--!nocheck
-- Banc chancenouveau (voir run.sh). Faux arbre de modules repris du banc luckp3.


local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC " .. label)
	elseif VERBOSE then
		print("ok " .. label)
	end
end
---------------------------------------------------------------- faux arbre de modules
local Node = {}
local function node(name, parent, value)
	local n = setmetatable({ Name = name, kids = {}, value = value, _parent = parent }, Node)
	if parent then
		rawget(parent, "kids")[name] = n
	end
	return n
end
Node.__index = function(t, k)
	if k == "Parent" then
		return rawget(t, "_parent")
	elseif k == "WaitForChild" or k == "FindFirstChild" then
		return function(self, name)
			return rawget(self, "kids")[name]
		end
	elseif k == "IsA" then
		return function(_, class)
			return class == "ModuleScript"
		end
	end
	return rawget(t, "kids")[k]
end

local FAKES = {}
local cache = {}
local fakeRequire
local function loadNode(n)
	if cache[n] ~= nil then
		return cache[n]
	end
	local value = rawget(n, "value")
	if type(value) ~= "string" then
		cache[n] = value
		return value
	end
	local fn = assert(loadstring(value, rawget(n, "Name")))
	setfenv(fn, setmetatable({ script = n, require = fakeRequire }, { __index = function(_, k)
		return FAKES[k] or _G[k]
	end }))
	local result = fn()
	cache[n] = result
	return result
end
fakeRequire = function(n)
	assert(type(n) == "table" and getmetatable(n) == Node, "require d'autre chose qu'un module du faux arbre")
	return loadNode(n)
end

-- Shared/{Config/*, modules communs}, ProductIds remplacé (jeu PROD ou DEV).
local function tree(isDev)
	table.clear(cache)
	local shared = node("Shared", nil, nil)
	local config = node("Config", shared, nil)
	for path, source in SOURCES do
		local name = string.match(path, "^shared/Config/([%w_]+)%.luau$")
		if name then
			node(name, config, source)
		end
	end
	node("ProductIds", config, { IsDev = isDev, Pick = function(_, id) return id end, PurchasesDisabled = false })
	for _, name in { "BoxZoneTag", "ZoneBoxEverywhere", "ZoneBoxOdds", "ItemWeight", "OpenLuck", "ItemOdds", "Format", "ChanceDetails" } do
		node(name, shared, SOURCES[`shared/{name}.luau`])
	end
	return shared
end
local any = setmetatable({}, { __index = function(_, k) return k end })
local function ctor()
	return setmetatable({}, { __index = function() return function(...) return { ... } end end })
end
FAKES.Color3 = ctor()
FAKES.Enum = setmetatable({}, { __index = function() return any end })
for _, name in { "UDim2", "UDim", "Vector2", "ColorSequence", "ColorSequenceKeypoint", "NumberSequence", "NumberSequenceKeypoint", "NumberRange", "Vector3", "CFrame", "BrickColor", "Instance", "TweenInfo" } do
	FAKES[name] = ctor()
end
FAKES.game = setmetatable({ GameId = 0, PlaceId = 0 }, { __index = function() return function() return setmetatable({}, { __index = function() return function() return nil end end }) end end })
-- Attributs du Workspace (ServerLuck, LiveEventShelfLuck, LiveEventOwnShelfLuck, AdminAbuseShelfLuck) ; heure du serveur : NOW.
local ATTR = {}
NOW = 1000
FAKES.workspace = { GetAttribute = function(_, k) return ATTR[k] end, GetServerTimeNow = function() return NOW end }

local ON = VARIANTE == "on"
local isDev = false
local shared = tree(false)
local kids = rawget(shared, "kids")
for _, name in { "LuckRecal", "Lockpick", "LuckP3", "ZoneLuckScale" } do
	node(name, shared, SOURCES[`shared/{name}.luau`])
end
local cfg = rawget(kids.Config, "kids")
local Features = loadNode(cfg.Features)
local LiveFeatures = { On = function(name) return Features[name] == true or (Features[name .. "Dev"] == true and isDev) end }
node("LiveFeatures", shared, LiveFeatures)
local Rarities, Zones, Items, Mutations = loadNode(cfg.Rarities), loadNode(cfg.Zones), loadNode(cfg.Items), loadNode(cfg.Mutations)
local ShelfBoxes, ShelfOpen, Tutorial, Monetization = loadNode(cfg.ShelfBoxes), loadNode(cfg.ShelfOpen), loadNode(cfg.Tutorial), loadNode(cfg.Monetization)
local OpenLuck, LuckP3, ItemWeight = loadNode(kids.OpenLuck), loadNode(kids.LuckP3), loadNode(kids.ItemWeight)
local ItemOdds, ChanceDetails, ZoneLuckScale = loadNode(kids.ItemOdds), loadNode(kids.ChanceDetails), loadNode(kids.ZoneLuckScale)
local function near(a, b, tol)
	return type(a) == "number" and math.abs(a - b) <= (tol or 1e-9)
end
local function grab(path, pattern)
	local body = string.match(SOURCES[path], pattern)
	assert(body, `introuvable dans {path} : {pattern}`)
	return body
end
local function run(text, env, name)
	local fn = assert(loadstring(text, name))
	setfenv(fn, setmetatable(env, { __index = _G }))
	return fn()
end
local HEIST, TUTO = "server/Services/StoreHeistService.luau", "server/Services/TutorialService.luau"
local TELE, DATA, ADMIN = "server/Services/TelemetryService.luau", "server/Services/DataService.luau", "server/Services/AdminService.luau"

---------------------------------------------------------------- le serveur : horloge, profils, joueurs
local clock = { now = 1_000_000 } -- secondes, pour os.time comme pour os.clock
local fakeOs = { time = function() return clock.now end, clock = function() return clock.now end }
local profiles, joinedAt, loadedAt = {}, {}, {}
local loaded, releasing, removing = {}, {}, {}
local DataService = {
	Get = function(p) return if profiles[p] then profiles[p].Data else nil end,
	OnProfileLoaded = function(f) table.insert(loaded, f) end,
}
function DataService.NewData()
	return { Lifetime = { Heists = 0, Steals = 0, PlaySeconds = 0 }, Tutorial = { Step = 0, Done = false, Gifts = {} }, Items = {} }
end
local playSeconds = run(grab(TELE, "(local function playSeconds%(.-\nend\n)") .. "return playSeconds", { os = fakeOs, loadedAt = loadedAt }, "playSeconds")
local GetPlaySeconds = run("local TelemetryService = {}\n" .. grab(TELE, "(function TelemetryService%.GetPlaySeconds%(.-\nend\n)") .. "return TelemetryService.GetPlaySeconds", { DataService = DataService, playSeconds = playSeconds }, "GetPlaySeconds")
local runReleasing = run(grab(DATA, "(local function runReleasing%(.-\nend\n)") .. "return runReleasing", { os = fakeOs, joinedAt = joinedAt, releasingListeners = releasing }, "runReleasing")
local pendingReset = {}
table.insert(releasing, run(grab(ADMIN, "(local function onProfileReleasing%(.-\nend\n)") .. "return onProfileReleasing", { pendingSafe = {}, pendingReset = pendingReset, DataService = DataService, keepWeeklyDue = function() end, log = function() end }, "onProfileReleasing"))

local wsAttrs, wsListener = {}, nil
local workspaceFake = {
	GetAttribute = function(_, k) return wsAttrs[k] end,
	SetAttribute = function(_, k, v) wsAttrs[k] = v; if wsListener then wsListener() end end,
	GetAttributeChangedSignal = function(_, k) return { Connect = function(_, f) if k == "NewPlayerLuckTest" then wsListener = f end end } end,
}
local present = {}
local services = {
	Players = { FindFirstChild = function(_, name) return present[name] end, PlayerRemoving = { Connect = function(_, f) table.insert(removing, f) end } },
	ReplicatedStorage = { Shared = shared }, RunService = { IsStudio = function() return false end }, Workspace = workspaceFake,
}
local serviceFolder = node("Services", nil, nil)
node("DataService", serviceFolder, DataService)
node("TelemetryService", serviceFolder, { GetPlaySeconds = GetPlaySeconds })
local quiet = {}
-- Démarre le service comme un serveur du jeu (`dev` : jeu DEV).
local function boot(dev)
	table.clear(loaded); table.clear(removing); wsListener = nil
	OpenLuck.NewPlayer = nil
	isDev = dev
	local ids = table.clone(rawget(cfg.ProductIds, "value")); ids.IsDev = dev
	cache[cfg.ProductIds] = ids
	run(SOURCES["server/Services/NewPlayerLuckService.luau"], { script = node("NewPlayerLuckService", serviceFolder, nil), require = fakeRequire, os = fakeOs, game = { GetService = function(_, name) return services[name] end }, print = function() end, warn = function(text) table.insert(quiet, text) end }, "NewPlayerLuckService").Init()
end
local writes = 0
local function newPlayer(name)
	local attrs = { PaidRandomItems = "allowed" }
	local p = { Name = name, UserId = #name, attrs = attrs }
	p.GetAttribute = function(_, k) return attrs[k] end
	p.SetAttribute = function() writes += 1 end
	p.IsA = function(_, class) return class == "Player" end
	return p
end
local function join(p, data)
	profiles[p] = { Data = data, IsActive = function() return true end }
	joinedAt[p], loadedAt[p] = clock.now, clock.now
	present[p.Name] = p
	for _, f in loaded do
		f(p)
	end
	return data
end
local function leave(p)
	runReleasing(p, profiles[p])
	for _, f in removing do
		f(p)
	end
	profiles[p], joinedAt[p], loadedAt[p], present[p.Name] = nil, nil, nil, nil
end

---------------------------------------------------------------- l'ouverture : vrai début de startReveal
math.randomseed(20261223)
local random = { NextNumber = function() return math.random() end, NextInteger = function(_, a, b) return math.random(a, b) end }
local pickHits = nil -- nil : pas de crochetage (débutant)
local heistEnv = {
	Items = Items, Rarities = Rarities, ShelfBoxes = ShelfBoxes, ShelfOpen = ShelfOpen, Zones = Zones, OpenLuck = OpenLuck, Mutations = Mutations, ItemWeight = ItemWeight,
	random = random, log = function() end, warnOnce = function(_, text) error(text) end, warn = function(text) error(text) end, Shared = { FindFirstChild = function() return nil end }, Workspace = FAKES.workspace,
	drawLuck = function() return 1 end, drawLuckV2 = function() return 1 end, adminContentFor = function() return nil end,
	rollWeight = function(luck) return ItemWeight.Roll(random, luck) end, sizeMutationFor = ItemWeight.SizeMutationFor,
	StoreHeistService = {
		LuckP3 = function() return if LuckP3.On() then LuckP3 else nil end, TutorialMark = { Contents = {} },
		Pick = { On = function() return true end, Allowed = function() return pickHits ~= nil end, Wait = function(w) return { Base = w.Pick.Base, Hits = pickHits, Luck = w.Pick.Base + pickHits } end },
	},
	ShelfOpenState = { RevealIdAttribute = "x" }, revealCount = 0, reveals = {}, revealsById = {}, holds = {}, openHolds = {}, setProtected = function() end, hideTimer = function() end,
}
-- Accroches du tuto : SetLuckOverride et SetContentOverride remplissent luckOverride et contentOverride, comme dans le service.
local sessions, afterTutorial = {}, {}
run(grab(TUTO, "(local GIFT_SECOND_BOX.-\nlocal function secondBoxLuck%(.-\nend\n)") .. grab(TUTO, "\n(\tStoreHeistService%.SetContentOverride%(function.-\n\tend%)\n)") .. grab(TUTO, "\n(\tStoreHeistService%.SetLuckOverride%(function.-\n\tend%)\n)"), {
	Tutorial = Tutorial, STEP_PLACE = 4, sessions = sessions, afterTutorial = afterTutorial, DataService = DataService, log = function() end,
	auditOn = function(name) return Features[name] == true end, gifted = function(data, id) return data.Tutorial.Gifts[id] == true end,
	StoreHeistService = { SetContentOverride = function(f) heistEnv.contentOverride = f end, SetLuckOverride = function(f) heistEnv.luckOverride = f end },
}, "TutorialService (extrait)")
local reveal = string.match(SOURCES[HEIST], "\nlocal function startReveal%(.-\nend\n")
local cut = string.find(reveal, "\n\tlocal baseLuck = luck\n", 1, true)
assert(cut, "startReveal : « local baseLuck = luck » introuvable")
local chunk = { grab(HEIST, "(local function contentFor%(.-\nend\n)") }
for _, name in { "drawItem", "drawMutation", "drawItemNear", "itemRarityWeights", "drawItemRarity", "drawItemIn", "drawShelfContent" } do
	table.insert(chunk, grab(HEIST, `(local function {name}%(.-\nend\n)`))
end
table.insert(chunk, string.sub(reveal, 2, cut) .. "\treturn { Content = content, Luck = luck, Forced = luckForced, Imposed = imposed, Parts = p3Parts }\nend\nreturn startReveal")
local startReveal = run(table.concat(chunk, "\n"), heistEnv, "StoreHeistService (extrait)")
local function open(p, boxRarity, zone)
	local store = { Id = "Superette", Zone = zone or 1, Open = false }
	return startReveal(p, { Id = "s", Name = "s", Store = store }, { Rarity = boxRarity, Model = { SetAttribute = function() end } })
end

---------------------------------------------------------------- 1. valeurs
local text = SOURCES["shared/Config/NewPlayerLuck.luau"]
check(string.find(text, "Seconds = 600,", 1, true) ~= nil and string.find(text, "Factor = 2,", 1, true) ~= nil, "Config : 10 minutes, ×2")
check(LuckP3.On() == true and Tutorial.SecondBoxLuck == 10 and Tutorial.TutorialZone == 1, "terrain : Luck P3 allumée, 2e caisse du tuto ×10 en zone 1")

---------------------------------------------------------------- 2. nouveau joueur : caisse par caisse, puis 5 minutes de jeu
boot(false)
local ada = newPlayer("Ada")
local data = join(ada, DataService.NewData())
check(data.NewPlayerLuck == (if ON then true else nil), if ON then "profil neuf : marqué" else "coupé : rien d'écrit dans un profil neuf")
sessions[ada] = { step = 3, guaranteed = false }
local first = open(ada, "Common")
check(first.Imposed and first.Content.ItemId == Tutorial.GuaranteedItemId and first.Content.Mutation == nil and first.Content.Weight == 10, "1re caisse : l'objet du tuto, imposé, sans mutation, 10 kg")
sessions[ada].step = 5
data.Lifetime.Heists = 1
local second = open(ada, "Common")
check(second.Forced and second.Luck == 10, `2e caisse : chance imposée ×10, la chance cachée ne s'y ajoute pas (lue ×{second.Luck})`)
local third = open(ada, "Common")
check(not third.Forced and third.Luck == (if ON then 2 else 1), `3e caisse : ×{if ON then 2 else 1} (lue ×{third.Luck})`)
local function luckAt(seconds)
	clock.now = loadedAt[ada] + seconds
	return open(ada, "Common").Luck
end
local TWO = if ON then 2 else 1
check(luckAt(301) == TWO and luckAt(599) == TWO, "9 min 59 de jeu : encore la chance cachée")
check(luckAt(600) == 1 and luckAt(5000) == 1, "10 min de jeu : finie, pour de bon")
check(writes == 0, "aucun attribut posé sur le joueur (rien pour le client)")

---------------------------------------------------------------- 3. reconnexion, profil existant, RESET
clock.now = 2_000_000
local bob = newPlayer("Bob")
local bobData = join(bob, DataService.NewData())
clock.now += 200
leave(bob)
check(bobData.Lifetime.PlaySeconds == 200, "départ après 200 s : 200 s de jeu gardées")
clock.now += 7 * 86400
join(bob, bobData)
clock.now += 399
check(open(bob, "Common").Luck == TWO, "revenu une semaine après, à 599 s de jeu : la chance continue")
clock.now += 1
check(open(bob, "Common").Luck == 1, "600 s de jeu en deux parties : finie")
leave(bob)
join(bob, bobData)
check(open(bob, "Common").Luck == 1, "3e partie : ne revient pas")

local function deep(value)
	if type(value) ~= "table" then
		return tostring(value)
	end
	local keys, out = {}, {}
	for k in value do
		table.insert(keys, tostring(k))
	end
	table.sort(keys)
	for _, k in keys do
		table.insert(out, k .. "=" .. deep(value[k]))
	end
	return "{" .. table.concat(out, ",") .. "}"
end
for _, case in { { "3 min de jeu", 180, 0, 0 }, { "10 h de jeu", 36000, 50, 3 }, { "temps de jeu perdu, un braquage", 0, 1, 0 }, { "temps de jeu perdu, un vol", 0, 0, 1 } } do
	local old = newPlayer("Old")
	local oldData = DataService.NewData()
	oldData.Lifetime = { Heists = case[3], Steals = case[4], PlaySeconds = case[2] }
	local before = deep(oldData)
	join(old, oldData)
	check(open(old, "Common").Luck == 1 and deep(oldData) == before, `profil existant ({case[1]}) : ×1, profil pas modifié`)
	leave(old)
end

local cam = newPlayer("Cam")
local camData = join(cam, DataService.NewData())
clock.now += 120
pendingReset[cam] = true
leave(cam)
check(camData.NewPlayerLuck == nil and camData.Lifetime.Heists == 0 and camData.Lifetime.PlaySeconds == 120, "RESET : marque partie, 120 s de la partie en cours gardées")
join(cam, camData)
check(open(cam, "Common").Luck == 1, "après un RESET : la chance ne revient pas")
leave(cam)

---------------------------------------------------------------- 4. elle s'additionne, et seulement sur les rayons
local dan = newPlayer("Dan")
join(dan, DataService.NewData())
dan.attrs.PersonalLuck, dan.attrs.PersonalLuckEndsAt = 3, 5000
check(open(dan, "Common").Luck == (if ON then 5 else 3), "dose ×3 en plus : ×5, une somme (pas ×6)")
check(OpenLuck.WheelLuck(dan) == 3, "roue : la dose seule, ×3")
check(ChanceDetails.CrateLuck(ChanceDetails.PartsOf(dan)) == 3, "caisse exclusive (Robux) : la dose seule, ×3")
check(LuckP3.Boosts(OpenLuck.P3Parts(dan, true, true)) == 3, "rayon d'événement (camion, fourgon) : la dose seule, ×3")
dan.attrs.PersonalLuck = nil
local weights, plain = ChanceDetails.CrateWeights(ChanceDetails.CrateLuck(ChanceDetails.PartsOf(dan))), ChanceDetails.CrateWeights(1)
local equal = #weights > 0
for i, w in plain do
	equal = equal and weights[i] == w
end
check(equal, "caisse exclusive : chances de vente inchangées pour un nouveau joueur")
check(string.find(SOURCES["shared/ChanceDetails.luau"], "NewPlayer", 1, true) == nil, "le détail des chances ne connaît pas cette source")
pickHits = 2
local picked = open(dan, "Common")
check(picked.Luck == (if ON then 4 else 3) and picked.Content ~= nil, "avec le crochetage (2 réussites) : base + 2, tirage fait")
pickHits = nil

---------------------------------------------------------------- 5. « 1 IN N » et score montré
do
	local rare, common = 0, 0
	for _, item in Items.List do
		if item.Zone == 1 then
			local chance = ItemOdds.Chance(item.Id, nil)
			if chance then
				if item.Rarity == "Uncommon" then rare += chance elseif item.Rarity == "Common" then common += chance end
			end
		end
	end
	check(near(rare / common, 0.0311227, 1e-6), `« 1 IN N » : cote de l'objet au tirage de référence, 3,0183 % de Peu communs en zone 1, la même avec ou sans la source (lu {rare / common})`)
	check(string.find(reveal, "local chance = ItemOdds.Chance(final.ItemId, final.Mutation)", 1, true) ~= nil and string.find(reveal, "planLuck = luck", 1, true) ~= nil, "startReveal : N lu par ItemOdds, score = la chance du tirage")
	local shown = ZoneLuckScale.luck(1, open(dan, "Common").Luck, 1)
	check(near(shown, if ON then 2.3757659 else 1, 1e-6), `score montré en zone 1 : ×{if ON then "2,38" else "1"} (lu {shown})`)
end

---------------------------------------------------------------- 6. tirages comptés contre la théorie (littéraux : voir run.sh)
do
	local N = TIRAGES or 60000
	local eve = newPlayer("Eve") -- vieux compte
	local old = DataService.NewData()
	old.Lifetime.PlaySeconds = 9999
	join(eve, old)
	local function measure(p, box)
		local out = { Uncommon = 0, Mutated = 0, Heavy = 0, Rainbow = 0 }
		for _ = 1, N do
			local c = open(p, box).Content
			if c.Rarity == "Uncommon" then out.Uncommon += 1 end
			if c.Mutation and c.Mutation.Effect then
				out.Mutated += 1
				if c.Mutation.Effect == "Rainbow" then out.Rainbow += 1 end
			end
			if c.Weight >= 250 then out.Heavy += 1 end
		end
		for k, v in out do
			out[k] = 100 * v / N
		end
		return out
	end
	-- { Peu commun, mutés, 250 kg et plus, Rainbow } en %, sans et avec ×2, sans crochetage
	local PLAIN = { Common = { 0.5020, 10.8363, 5.7021, 0.1200 }, Uncommon = { 68.4061, 10.8363, 5.7021, 0.1200 } }
	local LUCKY = { Common = { 1.3275, 19.3120, 8.6419, 0.3062 }, Uncommon = { 77.9527, 19.3120, 8.6419, 0.3062 } }
	for _, box in { "Common", "Uncommon" } do
		for _, case in { { "nouveau joueur", dan, if ON then LUCKY else PLAIN }, { "vieux compte", eve, PLAIN } } do
			local m, want = measure(case[2], box), case[3][box]
			local got = { m.Uncommon, m.Mutated, m.Heavy, m.Rainbow }
			for i, label in { "Peu commun", "mutés", "250 kg et plus", "Rainbow" } do
				local sigma = 100 * math.sqrt(want[i] / 100 * (1 - want[i] / 100) / N)
				check(math.abs(got[i] - want[i]) < 4.5 * sigma, string.format("%s, colis %s, %s : %.3f %% tirés pour %.3f %% attendus (%d tirages)", case[1], box, label, got[i], want[i], N))
			end
		end
	end
	-- Coupé ou vieux compte : la même suite de tirages qu'un jeu sans cette source.
	local function sequence(p)
		math.randomseed(7)
		local list = {}
		for i = 1, 3000 do
			local r = open(p, if i % 2 == 0 then "Common" else "Uncommon")
			list[i] = `{r.Luck}/{deep(r.Content)}`
		end
		return table.concat(list, ";")
	end
	local with, new = sequence(eve), sequence(dan)
	local hook = OpenLuck.NewPlayer
	OpenLuck.NewPlayer = nil
	local without = sequence(eve)
	OpenLuck.NewPlayer = hook
	check(with == without, "vieux compte : 3 000 ouvertures identiques au jeu sans cette source")
	check((new == without) == not ON, if ON then "nouveau joueur : des ouvertures différentes" else "coupé : 3 000 ouvertures d'un profil neuf identiques au jeu sans cette source")
end

---------------------------------------------------------------- 7. essai sur un vieux compte
do
	local fay = newPlayer("Fay")
	local old = DataService.NewData()
	old.Lifetime.PlaySeconds = 9999
	join(fay, old)
	workspaceFake:SetAttribute("NewPlayerLuckTest", "Fay")
	check(open(fay, "Common").Luck == 1, "jeu PROD : NewPlayerLuckTest n'a aucun effet")
	leave(fay)
	wsAttrs.NewPlayerLuckTest = nil
	boot(true)
	join(fay, old)
	local before = deep(old)
	workspaceFake:SetAttribute("NewPlayerLuckTest", "Fay")
	check(open(fay, "Common").Luck == TWO and wsAttrs.NewPlayerLuckTest == nil and deep(old) == before, "jeu DEV : essai sur un vieux compte, profil pas touché")
	clock.now += 600
	check(open(fay, "Common").Luck == 1, "essai fini après 600 s")
	workspaceFake:SetAttribute("NewPlayerLuckTest", "Personne")
	check(#quiet == 1, "essai sur un joueur absent : un avertissement")
end

print(string.format("%d vérification(s), %d échec(s)", checks, fails))
