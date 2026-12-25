-- Banc perfclient2212 : voir run.sh. Chaque vrai contrôleur est joué deux fois sur la même suite d'images : avec les
-- interrupteurs de la copie (NEW), et tout coupé (OLD, chemin d'avant).
local function same(a, b)
	local different, first = 0, nil
	for i, line in a do
		if line ~= b[i] then
			different += 1
			first = first or i
		end
	end
	return #a == #b and different == 0, different, first
end

---------------------------------------------------------------- 1. DisplayController : invites du propriétaire
local STATE = load(INVENTORY, "InventoryState", {})
local function item(uid, antiTheft)
	return { Uid = uid, ItemId = "Lampe", Income = 12, Slot = nil, AntiTheft = antiTheft, Weight = 14.5 }
end
local function displayRun(features)
	clearTags() resetCount()
	local now, beats = 0, {}
	local world = new("Workspace", "Workspace")
	world.CurrentCamera = { CFrame = cf(0, 10, 0), FieldOfView = 70, ViewportSize = { X = 800, Y = 360 } }
	local player = new("Player", "Moi", nil, { UserId = 7 }, { PlotIndex = 1 })
	local character = new("Model", "Moi", world)
	player.Character = character
	local plot = new("Model", "Plot_1", world, nil, { PlotIndex = 1, OwnerUserId = 7 })
	for i = 1, 10 do
		new("Attachment", string.format("DisplaySlot_%02d", i), plot, nil, { UnboxState = if i <= 4 then "Free" elseif i <= 8 then "Taken" else "Locked" })
	end
	addTag(plot, "PlayerPlot")
	local inventory = { DecodeCalls = 0 }
	for k, v in STATE do inventory[k] = v end
	inventory.Decode = function(text)
		count.decoded += 1
		local state = STATE.Decode(text)
		count.records += #state.Items
		return state
	end
	local function store(first)
		local items = { first }
		for i = 2, 30 do table.insert(items, item(`u{i}`, i % 7 == 0)) end
		player:SetAttribute("InventoryState", STATE.Encode({ Items = items }))
	end
	local remote = { Connect = function() end, Fire = function() end }
	local shared = folderOf({
		Format = { money = tostring }, InventoryState = inventory, PerfLite = perfLite(features),
		Config = { folder = {
			DisplayHalo = { EffectsDistance = 50, EffectsMargin = 5, EffectsInterval = 0.5, RaysOnScreenOnly = true, RainbowSteps = 0 },
			HeldItem = { PlayerAttribute = "HeldItem", ToolAttribute = "HeldUid" }, Items = { ById = {} }, Rarities = { ById = {} },
			Mutations = {}, Unbox = { PromptDistance = 8 },
		} },
		Contract = { folder = { Models = { Plot = { Tag = "PlayerPlot" } } } },
		Net = { folder = { Net = { Client = { CashCollect = remote, PlaceItem = remote, TakeDisplayItem = remote } } } },
	})
	local services = {
		CollectionService = CollectionService, Players = { LocalPlayer = player }, Workspace = world,
		ReplicatedStorage = { WaitForChild = function() return shared end, FindFirstChild = function() return shared end },
		RunService = { IsStudio = function() return false end, Heartbeat = { Connect = function(_, fn) table.insert(beats, fn) end } },
	}
	local c = load(DISPLAY, "DisplayController", {
		game = { GetService = function(_, n) return services[n] end }, require = requireFake, script = {}, CFrame = CFrameFake, Vector3 = Vector3Fake,
		Instance = { new = function(class) return new(class, class) end }, os = { clock = function() return now end },
		task = { spawn = function(fn, ...) fn(...) end },
	})
	c.Start()
	local function hold(uid)
		local old = character:FindFirstChild("Lampe")
		if old then old:Destroy() end
		if uid then new("Tool", "Lampe", character, nil, { HeldUid = uid }) end
		player:SetAttribute("HeldItem", uid)
	end
	store(item("u1", true))
	local events = {
		{ 5, function() hold("u1") end }, -- objet sous antivol : aucun présentoir proposé
		{ 20, function() store(item("u1", false)) end }, -- antivol fini, objet toujours en main
		{ 30, function() hold("u7") end }, -- autre objet, sous antivol, même inventaire
		{ 34, function() hold("u8") end },
		{ 40, function() store(item("u1", true)) end }, -- l'inventaire change, l'objet tenu non
		{ 45, function() player:SetAttribute("Carrying", "Rare") end },
		{ 48, function() player:SetAttribute("Carrying", nil) end },
		{ 52, function() hold(nil) end },
		{ 55, function() hold("absent") end },
	}
	local out, k = {}, 1
	frames(60, function(t, dt)
		now = t
		while events[k] and t >= events[k][1] do events[k][2]() k += 1 end
		for _, fn in beats do fn(dt) end
		local shown = c.GetOwnerPrompts().Display
		local line = ""
		for i = 1, 10 do line ..= if shown[i] then "1" else "0" end
		table.insert(out, line)
	end)
	return out, { decoded = count.decoded, records = count.records }
end
do
	local a, ca = displayRun(FEATURES)
	local b, cb = displayRun(OFF)
	local ok, n, first = same(a, b)
	check(ok, `invites : mêmes présentoirs proposés à chaque image ({n} différente(s), première {first})`)
	-- Attendu écrit à la main : image à 10 s, 25 s, 32 s, 42 s, 46,5 s, 53,5 s, 58 s (images de 22,5 ms en moyenne).
	local seen = {}
	local t, i = 0, 0
	local wanted = { [10] = "0000000000", [25] = "1111000000", [32] = "0000000000", [42] = "1111000000", [46.5] = "0000000000", [53.5] = "0000000000", [58] = "1111000000" }
	frames(60, function(at)
		i += 1
		for w, line in wanted do
			if not seen[w] and at >= w then
				seen[w] = true
				check(a[i] == line, `invites à {w} s : {a[i]}, attendu {line}`)
			end
		end
	end)
	check(cb.decoded >= 200, `invites, avant : l'inventaire est décodé à chaque pas ({cb.decoded})`)
	if EXPECT_ON then
		-- u1, inventaire changé, u7, u8, inventaire changé, retour de portage (gardé), objet absent : 6 décodages.
		check(ca.decoded == 6, `invites, allumé : un décodage par changement (6 attendus, {ca.decoded})`)
	else
		check(ca.decoded == cb.decoded, "invites, coupé : mêmes décodages")
	end
	print(`mesure inventaire décodé en 60 s : {cb.decoded} -> {ca.decoded} fois, objets lus {cb.records} -> {ca.records}`)
end

---------------------------------------------------------------- 2. CosmeticController : trails, recherches
local function cosmeticRun(features)
	clearTags() resetCount()
	local beats = {}
	local world = new("Workspace", "Workspace")
	world.CurrentCamera = { CFrame = cf(0, 10, 0), FieldOfView = 70, ViewportSize = { X = 800, Y = 360 } }
	for i = 1, 400 do -- décor : rien à toucher
		local wall = new("Part", `Mur{i}`, world)
		if i % 20 == 0 then new("ParticleEmitter", "Decor", wall, { Enabled = true }) end
	end
	local player = new("Player", "Moi")
	local characters, effects = {}, {}
	local function trailOn(character, root)
		for a = 1, 3 do
			local at = new("Attachment", `FX{a}`, root, nil, { CosmeticFx = "Trail" })
			for e = 1, 5 do table.insert(effects, new("ParticleEmitter", `E{e}`, at, { Enabled = e ~= 5, Rate = 10 })) end
		end
		table.insert(effects, new("Trail", "CosmeticTrail", root, { Enabled = true }))
		table.insert(effects, new("PointLight", "Lumiere", new("Attachment", "HaloPoint", root), { Enabled = true }))
	end
	for i = 1, 6 do
		local character = new("Model", `Perso{i}`, world)
		new("Humanoid", "Humanoid", character)
		local root = new("Part", "HumanoidRootPart", character, { Position = vec(i * 10, 3, 0), CFrame = cf(i * 10, 3, 0) })
		trailOn(character, root)
		table.insert(characters, { model = character, root = root })
	end
	player.Character = characters[1].model
	local lost = new("Attachment", "Orphelin", new("Part", "Socle", world), nil, { CosmeticFx = "Trail" }) -- sans porteur
	table.insert(effects, new("ParticleEmitter", "Seul", lost, { Enabled = true }))
	local vfxOff, othersOff = false, false
	local settings = {
		VfxReduced = function() return vfxOff end, Flag = function(_, k) return if k == "Others" then not othersOff else false end,
		VfxAttribute = "Vfx", Toggles = { { Key = "Others", Attribute = "Others" } }, VfxOff = { AuraFactor = 0 }, Perf = { AuraFactor = 0.5 },
	}
	local cosmetics = {
		RemoteParticleCutDistance = 60, RemoteParticleCutFactor = 0.5, RemoteParticleCheckInterval = 0.5,
		CarryAura = { Attribute = "CarryMode", DimRate = 0.3, DimLight = 0.3 }, PieceMotion = { MaxDistance = 120, MaxDistanceLow = 60 },
		TrailStop = { StopSpeed = 2, MoveSpeed = 3, Interval = 0.15 },
	}
	local shared = folderOf({ PerfLite = perfLite(features), Config = { folder = { Cosmetics = cosmetics, Settings = settings } } })
	local services = {
		CollectionService = CollectionService, Workspace = world,
		Players = { LocalPlayer = player, GetPlayers = function() return { player } end, PlayerAdded = signal() },
		ReplicatedStorage = { WaitForChild = function() return shared end, FindFirstChild = function() return shared end },
		RunService = { Heartbeat = { Connect = function(_, fn) table.insert(beats, fn) end } },
	}
	local c = load(COSMETIC, "CosmeticController", {
		game = { GetService = function(_, n) return services[n] end }, require = requireFake, script = {}, CFrame = CFrameFake, Vector3 = Vector3Fake,
	})
	c.Start()
	local startWalked = count.walked
	local events = {
		{ 6, function() vfxOff = true player:SetAttribute("Vfx", false) end },
		{ 9, function() vfxOff = false player:SetAttribute("Vfx", true) end },
		{ 11, function() othersOff = true player:SetAttribute("Others", false) end },
		{ 13, function() othersOff = false player:SetAttribute("Others", true) end },
		{ 14, function() trailOn(characters[2].model, characters[2].root) end }, -- trail changé en route
		{ 16, function() characters[3].model.Parent = nil end }, -- joueur parti
	}
	local out, k, cost = {}, 1, 0
	frames(20, function(t, dt)
		while events[k] and t >= events[k][1] do events[k][2]() k += 1 end
		for i, ch in characters do -- chacun court 2 s puis s'arrête 1 s, décalé
			if (t + i * 0.4) % 3 < 2 then ch.root.Position = ch.root.Position + vec(20 * dt, 0, 0) end
		end
		local before = count.classFind
		for _, fn in beats do fn(dt) end
		cost += count.classFind - before
		local line = table.create(#effects)
		for i, e in effects do line[i] = if e.Enabled then "1" else "0" end
		table.insert(out, table.concat(line))
	end)
	return out, { start = startWalked, walked = count.walked, classFind = cost, instances = #world:List() }
end
do
	local a, ca = cosmeticRun(FEATURES)
	local b, cb = cosmeticRun(OFF)
	local ok, n, first = same(a, b)
	check(ok, `effets : mêmes états allumés à chaque image ({n} différente(s), première {first})`)
	local states = {}
	for _, line in b do states[line] = true end
	local kinds = 0
	for _ in states do kinds += 1 end
	check(kinds >= 20, `effets : le scénario allume et éteint vraiment ({kinds} états)`)
	check(string.sub(b[1], 1, 5) == "11110", "effets : l'émetteur éteint par Clément est lu éteint")
	if EXPECT_ON then
		check(ca.start * 3 <= cb.start, `effets, démarrage : {cb.start} -> {ca.start} instances lues`)
		check(ca.classFind * 3 <= cb.classFind, `trails : recherches de Humanoid {cb.classFind} -> {ca.classFind}`)
	else
		check(ca.start == cb.start and ca.walked == cb.walked and ca.classFind == cb.classFind, "effets, coupé : mêmes lectures")
	end
	print(`mesure effets : instances lues au démarrage {cb.start} -> {ca.start} ; avec deux réglages passés sur OFF {cb.walked} -> {ca.walked} ; Humanoid cherché en 20 s {cb.classFind} -> {ca.classFind}`)
end

---------------------------------------------------------------- 3. ExclusiveShowcaseController et HubController
local HUBCFG = load(HUBCONFIG, "Hub", { script = { Parent = { DeepFreeze = function(t) return t end } }, require = function(m) return m end })
local TEXTS = { "10%", "12.5%", "15%", "20%", "25%" }
local function hubRun(features)
	clearTags() resetCount()
	local now, beats = 0, {}
	local world = new("Workspace", "Workspace")
	local camera = { CFrame = cf(0, 10, 0), FieldOfView = 70, ViewportSize = { X = 800, Y = 360 } }
	world.CurrentCamera = camera
	local map = new("Folder", "Map", world)
	for i = 1, 500 do new("Part", `Mur{i}`, map) end
	local model = new("Model", HUBCFG.Showcase.Model, map)
	new("Part", "LabelPoint", new("Folder", "Root", model))
	new("Model", "ExclusiveCrate", new("Model", "CrateDisplay", model, { CFrame = cf(0, 5, 0) }), { CFrame = cf(0, 5, 0) })
	new("Part", "PromptPart", model, { CFrame = cf(0, 3, 0), Size = vec(8, 1, 8) })
	local label = new("BillboardGui", HUBCFG.LabelBillboard, map, nil, { LabelKey = "WeaponShop" })
	local labelText = new("TextLabel", HUBCFG.LabelElement, label, { Text = "?" })
	local assets = new("Folder", "Assets")
	local gui = new("BillboardGui", HUBCFG.Showcase.Billboard, assets, { MaxDistance = 90 })
	local root = new("Frame", "Root", gui)
	new("TextLabel", "Price", new("Frame", "Content", new("Frame", "BuyButton", root)), { Text = "" })
	new("TextLabel", "Chance", new("Frame", "Odd_1", new("Frame", "Odds", root)), { Text = "" })
	local player = new("Player", "Moi", nil, nil, { PaidRandomItems = "allowed" })
	local playerGui = new("PlayerGui", "PlayerGui", player)
	local character = new("Model", "Moi", world)
	new("Humanoid", "Humanoid", character, { Health = 100 })
	local body = new("Part", "HumanoidRootPart", character, { Position = vec(300, 3, 0) })
	player.Character = character
	local luck, closed = 1, false
	local function path(from, text)
		local node = from
		for name in string.gmatch(text, "[^%.]+") do node = if node then node:FindFirstChild(name) else nil end
		return node
	end
	local monetization = {
		Crate = { Live = true, Ready = true, Odds = { 10 }, Items = {}, Packs = { { Count = HUBCFG.Showcase.PackCount, Id = 5, Price = 199 } } },
		PurchasesBlocked = function() return closed end, TutorialNoPaidOffers = function() return false end,
	}
	local prompted = 0
	local find = { path = path, inMap = function() return true end, numbered = function() return true, 1 end }
	local zoneShared = { WaitForChild = function() return { WaitForChild = function() return HUBCFG end, FindFirstChild = function() return nil end } end }
	local hubZone = load(HUBZONE, "HubZone", { script = { Parent = zoneShared }, require = function(m) return m end })
	local shared = folderOf({
		PerfLite = perfLite(features), HubZone = hubZone, Contract = { folder = { Find = find } },
		ChanceDetails = { PartsOf = function() return {} end, CrateTexts = function() count.lucks += 1 return { TEXTS[luck] } end },
		Config = { folder = { Settings = { UltraPerf = function() return false end }, Features = { ExclusiveShowcase = true }, Hub = HUBCFG, Monetization = monetization, ProductIds = {} } },
	})
	local services = {
		CollectionService = CollectionService, Workspace = world, Players = { LocalPlayer = player },
		MarketplaceService = { PromptProductPurchase = function() prompted += 1 end },
		PolicyService = { GetPolicyInfoForPlayerAsync = function() return { ArePaidRandomItemsRestricted = false } end },
		ReplicatedStorage = { WaitForChild = function() return shared end, FindFirstChild = function(_, n) return if n == "Assets" then assets else shared end },
		RunService = { IsStudio = function() return false end, Heartbeat = { Connect = function(_, fn) table.insert(beats, fn) end } },
	}
	local function start(source, name)
		load(source, name, {
			game = { GetService = function(_, n) return services[n] or error(n) end }, require = requireFake, workspace = world,
			script = { Parent = { FindFirstChild = function() return nil end } }, CFrame = CFrameFake, Vector3 = Vector3Fake, Workspace = world,
			os = { clock = function() return now end }, task = { spawn = function(fn) fn() end, defer = function(fn) fn() end }, warn = function() end,
			typeof = function(v) return type(v) end,
		}).Start()
	end
	start(HUB, "HubController")
	start(EXCLUSIVE, "ExclusiveShowcaseController")
	local startWalked = count.walked
	-- Caméra (x, studs) : près, loin (couloir), retour en courant, loin, téléportation devant la caisse, achat à pied.
	local function cameraAt(t)
		if t < 5 then return 40 elseif t < 10 then return 40 + (t - 5) * 160 elseif t < 60 then return 840
		elseif t < 64 then return 840 - (t - 60) * 200 elseif t < 70 then return 40 elseif t < 85 then return 600 else return 20 end
	end
	local events = {
		{ 2, function() luck = 2 end }, { 20, function() luck = 3 end }, { 40, function() luck = 4 end }, { 66, function() luck = 1 end },
		{ 72, function() closed = true end }, { 75, function() closed = false end }, { 80, function() luck = 5 end },
		{ 87, function() body.Position = vec(1, 3, 0) end }, { 89, function() body.Position = vec(60, 3, 0) end },
	}
	local out, late, k, luckAt = {}, 0, 1, {}
	frames(95, function(t, dt)
		now = t
		while events[k] and t >= events[k][1] do events[k][2]() k += 1 end
		local x = cameraAt(t)
		camera.CFrame = cf(x, 10, 0)
		for _, fn in beats do fn(dt) end
		table.insert(luckAt, { t = t, text = TEXTS[luck] })
		local bill = playerGui:FindFirstChild(HUBCFG.Showcase.Billboard)
		local odd = if bill then path(bill, "Root.Odds.Odd_1.Chance").Text else "-"
		local price = if bill then path(bill, "Root.BuyButton.Content.Price").Text else "-"
		local visible = math.sqrt(x * x + 25) <= 90
		if visible then
			local good = false -- la chance écrite est celle du joueur il y a 0,24 s au plus (un pas de 0,2 s et une image)
			for i = #luckAt, 1, -1 do
				if t - luckAt[i].t > 0.24 then break end
				good = good or luckAt[i].text == odd
			end
			late += if good then 0 else 1
		end
		table.insert(out, if visible then `{odd}|{price}|{prompted}|{labelText.Text}` else `loin|{prompted}|{labelText.Text}`)
	end)
	return out, { lucks = count.lucks, late = late, start = startWalked, prompted = prompted, label = labelText.Text }
end
do
	local a, ca = hubRun(FEATURES)
	local b, cb = hubRun(OFF)
	local stale = 0 -- au retour, la passe allumée peut être à jour quelques images PLUS TÔT que l'ancienne (téléportation)
	for i, line in a do
		if line ~= b[i] then stale += 1 end
	end
	check(#a == #b and stale <= 14, `caisse : mêmes textes quand elle est lisible ({stale} image(s) plus tôt qu'avant, 14 au plus)`)
	check(a[#a] == "25%|199|1|WEAPONS" and b[#b] == "25%|199|1|WEAPONS", `caisse : état final {a[#a]} / {b[#b]}`)
	check(ca.late == 0, `caisse : jamais une chance périmée à l'écran ({ca.late} image(s))`)
	check(ca.prompted == 1 and cb.prompted == 1, `caisse : une fenêtre d'achat en y marchant ({ca.prompted}, {cb.prompted})`)
	if EXPECT_ON then
		check(ca.lucks * 2 < cb.lucks, `caisse, allumé : chances recalculées {cb.lucks} -> {ca.lucks}`)
		check(ca.start * 20 <= cb.start, `hub, démarrage : instances lues {cb.start} -> {ca.start}`)
	else
		check(ca.lucks == cb.lucks and ca.start == cb.start and stale == 0, "caisse et hub, coupé : mêmes calculs, mêmes lectures, mêmes images")
	end
	print(`mesure caisse : chances recalculées en 95 s {cb.lucks} -> {ca.lucks} ; hub, instances lues au démarrage {cb.start} -> {ca.start}`)
end

---------------------------------------------------------------- 3 bis. HubController : invitation de la zone du noob (B1)
local function inviteRun(features)
	clearTags()
	local beats, opened = {}, 0
	local world = new("Workspace", "Workspace")
	local zone = new("Part", "Zone", new("Model", "ENV_Hub_InviteNoob", world), { CFrame = cf(0, 0, 0), Size = vec(7, 1, 10) })
	addTag(zone, HUBCFG.InviteZoneTag)
	local player = new("Player", "Moi")
	local character = new("Model", "Moi", world)
	new("Humanoid", "Humanoid", character, { Health = 100 })
	local root = new("Part", "HumanoidRootPart", character, { Position = vec(50, 3, 0) })
	player.Character = character
	local zoneShared = { WaitForChild = function() return { WaitForChild = function() return HUBCFG end, FindFirstChild = function() return nil end } end }
	local shared = folderOf({
		PerfLite = perfLite(features), HubZone = load(HUBZONE, "HubZone", { script = { Parent = zoneShared }, require = function(m) return m end }),
		Contract = { folder = { Find = {} } }, Config = { folder = { Settings = { UltraPerf = function() return false end }, Hub = HUBCFG } },
	})
	local invite = moduleOf("InviteController", { Prompt = function() opened += 1 end })
	local services = {
		CollectionService = CollectionService, Workspace = world, Players = { LocalPlayer = player }, ReplicatedStorage = { WaitForChild = function() return shared end },
		RunService = { IsStudio = function() return false end, Heartbeat = { Connect = function(_, fn) table.insert(beats, fn) end } },
	}
	local clock, waiting = 0, {}
	load(HUB, "HubController", {
		game = { GetService = function(_, n) return services[n] end }, require = requireFake, workspace = world, warn = function() end,
		script = { Parent = { WaitForChild = function(_, n) assert(n == "InviteController", n) return invite end } }, CFrame = CFrameFake, Vector3 = Vector3Fake,
		task = { delay = function(s, fn) table.insert(waiting, { at = clock + s, fn = fn }) end },
	}).Start()
	local function stand(x, frames) -- 1,2 s à cet endroit
		root.Position = vec(x, 3, 0)
		for _ = 1, frames or 60 do
			clock += 0.02
			for _, fn in beats do fn(0.02) end
			for i = #waiting, 1, -1 do
				if waiting[i].at <= clock then table.remove(waiting, i).fn() end
			end
		end
	end
	local out = {}
	local function cross(label) -- traverse la zone et ressort
		stand(0) stand(50)
		table.insert(out, `{label} {opened}`)
	end
	stand(50)
	cross("libre")
	player:SetAttribute("Carrying", "Rare") cross("porte")
	player:SetAttribute("Carrying", nil) cross("rendu")
	player:SetAttribute("TutorialStep", 3) cross("tuto")
	player:SetAttribute("TutorialStep", 0) cross("tuto fini")
	player:SetAttribute("Carrying", "Rare") stand(0) player:SetAttribute("Carrying", nil) stand(0)
	table.insert(out, `lâché dedans {opened}`) -- rien ne s'ouvre tout seul
	stand(50) cross("revenu")
	stand(0, 25) stand(50) table.insert(out, `en courant {opened}`) -- 0,5 s dans la zone (Cantin 25/12 : essais)
	stand(0, 30) stand(50, 5) stand(0, 30) stand(50) table.insert(out, `deux passages {opened}`) -- 0,6 s deux fois : jamais 1 s d'affilée
	return table.concat(out, ", ")
end
do
	local before = "libre 1, porte 2, rendu 3, tuto 4, tuto fini 5, lâché dedans 6, revenu 7, en courant 8, deux passages 10"
	local guarded = "libre 1, porte 1, rendu 2, tuto 2, tuto fini 3, lâché dedans 3, revenu 4, en courant 4, deux passages 4"
	local on, off = inviteRun(FEATURES), inviteRun(OFF)
	check(off == before, `invitation, coupé : à chaque entrée, comme avant ({off})`)
	check(on == (if EXPECT_ON then guarded else before), `invitation : ({on})`)
end

---------------------------------------------------------------- 3 ter. OfflineController : ×2 acheté après 60 s (audit A5)
local OFFLINECFG = load(OFFLINECONFIG, "Offline", { script = { Parent = { DeepFreeze = function(t) return t end } }, require = function(m) return m end })
-- steps : { { seconde après le clic sur ×2, "claim" | "double" | "achete" | "annule" | "autre" | "tiers" | "recu" }, … } -> secondes où
-- ClaimOffline part, fenêtres d'achat ouvertes, écran encore ouvert à la fin.
local function offlineRun(features, steps)
	local now, beat, sent, prompts = 1000, nil, {}, 0
	local player = new("Player", "Moi", nil, { UserId = 7, Character = {} }, { [OFFLINECFG.PendingAttribute] = 500 })
	local playerGui = new("PlayerGui", "PlayerGui", player)
	local gui = new("ScreenGui", "UI_Offline", playerGui, { Enabled = false })
	gui.GetPropertyChangedSignal = nil
	M.GetPropertyChangedSignal = function() return signal() end
	new("TextLabel", "Amount", gui, { Text = "" })
	local claim, double = new("TextButton", "ClaimButton", gui), new("TextButton", "DoubleButton", gui)
	local finished = signal()
	local motion = {
		Open = function(g) g.Enabled = true end, Close = function(g) g.Enabled = false end, SetCloser = function() end, PlaySound = function() end,
		ProtoFidelity = function() return false end, GetState = function() return "Closed" end, Activated = function(b) return b.Activated end,
	}
	local shared = folderOf({
		PerfLite = perfLite(features), Format = { money = tostring },
		Contract = { folder = { Find = { path = function(root, path) return root:FindFirstChild(path, true) end } } },
		Config = { folder = { Offline = OFFLINECFG, UiMotion = { ProtoFidelity = { Offline = {} } }, Monetization = { OfflineDoubleOffer = function() return { Id = 9801, Price = 49 } end } } },
		Net = { folder = { Net = { Client = { ClaimOffline = { Fire = function() table.insert(sent, now - 1010) end } } } } },
	})
	local services = {
		Players = { LocalPlayer = player }, ReplicatedStorage = { WaitForChild = function() return shared end },
		RunService = { IsStudio = function() return false end, Heartbeat = { Connect = function(_, fn) beat = fn end } },
		MarketplaceService = { PromptProductPurchaseFinished = finished, PromptProductPurchase = function(_, _, id) assert(id == 9801) prompts += 1 end },
	}
	load(OFFLINE, "OfflineController", {
		game = { GetService = function(_, n) return services[n] end }, require = requireFake, workspace = {}, warn = function() end,
		script = { Parent = { FindFirstChild = function() return nil end, WaitForChild = function() return { WaitForChild = function() return moduleOf("Motion", motion) end } end } },
		os = { clock = function() return now end }, task = { defer = function(fn) fn() end },
	}).Start()
	local actions = {
		claim = function() claim.Activated:Fire() end, double = function() double.Activated:Fire() end,
		achete = function() finished:Fire(7, 9801, true) end, annule = function() finished:Fire(7, 9801, false) end,
		autre = function() finished:Fire(7, 1234, true) end, tiers = function() finished:Fire(8, 9801, true) end,
		recu = function() player:SetAttribute(OFFLINECFG.PendingAttribute, 0) end,
	}
	local k = 1
	for i = 1, 900 do -- 450 s ; le clic sur ×2 est à 1010
		now = 1000 + i / 2
		if now == 1010 then actions.double() end
		while steps[k] and now - 1010 >= steps[k][1] do actions[steps[k][2]]() k += 1 end
		beat(0.5)
	end
	M.GetPropertyChangedSignal = nil
	return `claims [{table.concat(sent, " ")}], fenêtres {prompts}, écran {if gui.Enabled then "ouvert" else "fermé"}`
end
do
	-- { cas, gestes, attendu coupé (comme avant), attendu allumé }
	local cases = {
		{ "acheté à 70 s, CLAIM à 71 s, reçu à 75 s", { { 70, "achete" }, { 71, "claim" }, { 75, "recu" } }, "claims [71], fenêtres 1, écran fermé", "claims [], fenêtres 1, écran fermé" },
		{ "fenêtre ouverte, CLAIM à 65 s, acheté à 70 s", { { 65, "claim" }, { 70, "achete" }, { 75, "recu" } }, "claims [65], fenêtres 1, écran fermé", "claims [], fenêtres 1, écran fermé" },
		{ "annulé à 5 s, CLAIM à 6 s", { { 5, "annule" }, { 6, "claim" }, { 7, "recu" } }, "claims [6], fenêtres 1, écran fermé", "claims [6], fenêtres 1, écran fermé" },
		{ "annulé à 70 s, CLAIM à 71 s", { { 70, "annule" }, { 71, "claim" }, { 72, "recu" } }, "claims [71], fenêtres 1, écran fermé", "claims [71], fenêtres 1, écran fermé" },
		{ "annulé à 70 s, nouvel essai à 71 s, acheté", { { 70, "annule" }, { 71, "double" }, { 80, "achete" }, { 81, "claim" }, { 82, "recu" } }, "claims [], fenêtres 2, écran fermé", "claims [], fenêtres 2, écran fermé" },
		{ "acheté à 70 s, reçu jamais venu, CLAIM à 84 et 86 s", { { 70, "achete" }, { 84, "claim" }, { 86, "claim" }, { 87, "recu" } }, "claims [84], fenêtres 1, écran fermé", "claims [86], fenêtres 1, écran fermé" },
		{ "fin jamais signalée, CLAIM à 179 et 181 s", { { 179, "claim" }, { 181, "claim" }, { 182, "recu" } }, "claims [179], fenêtres 1, écran fermé", "claims [181], fenêtres 1, écran fermé" },
		{ "acheté à 200 s, CLAIM à 201 s", { { 200, "achete" }, { 201, "claim" }, { 205, "recu" } }, "claims [201], fenêtres 1, écran fermé", "claims [], fenêtres 1, écran fermé" },
		{ "autre produit et autre joueur à 190 s, CLAIM à 191 s", { { 190, "autre" }, { 190, "tiers" }, { 191, "claim" }, { 192, "recu" } }, "claims [191], fenêtres 1, écran fermé", "claims [191], fenêtres 1, écran fermé" },
		{ "acheté à 20 s, CLAIM à 21 s, reçu à 23 s", { { 20, "achete" }, { 21, "claim" }, { 23, "recu" } }, "claims [], fenêtres 1, écran fermé", "claims [], fenêtres 1, écran fermé" },
	}
	for _, case in cases do
		local off, on = offlineRun(OFF, case[2]), offlineRun(FEATURES, case[2])
		check(off == case[3], `×2 coupé, {case[1]} : {off}, attendu {case[3]}`)
		local wanted = if EXPECT_ON then case[4] else case[3]
		check(on == wanted, `×2, {case[1]} : {on}, attendu {wanted}`)
	end
end

---------------------------------------------------------------- 4. QueryDescendants absent ou en erreur : parcours d'avant
do
	local query = M.QueryDescendants
	M.QueryDescendants = function() error("méthode absente") end
	local a = cosmeticRun(FEATURES)
	local h = hubRun(FEATURES)
	M.QueryDescendants = query
	check(same(a, cosmeticRun(OFF)), "repli : sans QueryDescendants, mêmes effets")
	check(h[#h] == "25%|199|1|WEAPONS", "repli : sans QueryDescendants, caisse et étiquette trouvées")
end

---------------------------------------------------------------- 5. coût réel du décodage (vrai InventoryState, luau du banc)
do
	local items = {}
	for i = 1, 30 do table.insert(items, item(`550e8400-e29b-41d4-a716-4466554400{10 + i}`, false)) end
	local text = STATE.Encode({ Items = items })
	local t0 = os.clock()
	for _ = 1, 2000 do STATE.Decode(text) end
	print(string.format("mesure décodage de 30 objets : %.1f µs (PC, luau hors Studio)", (os.clock() - t0) / 2000 * 1e6))
end
print(`{checks} vérification(s), {fails} échec(s)`)
