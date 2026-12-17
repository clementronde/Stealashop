--!nocheck
-- Banc panneaux1612 : scénarios (voir run.sh). PASS, VERBOSE et SOURCES sont posés par run.sh.
local checks, fails = 0, 0
local function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	elseif VERBOSE then
		print("ok : " .. what)
	end
end
-- Passes (run.sh) : on = fichier tel quel (jeu DEV) ; off = SignsFix1612Dev et BannerRemoteBuyDev coupés ; nobuy =
-- BannerRemoteBuyDev coupé seul ; noaction = UnlockBannerActionDev coupé seul ; prod = fichier tel quel, jeu non DEV.
-- noalways = UnlockBannerAlwaysDev coupé seul (Cantin 17/12, L-935 points 30-31) : le reste comme « on ».
-- nobest = BannerBestPickDev coupé seul (Cantin 17/12) : la prochaine non possédée, comme avant ; le reste comme « on ».
-- noturns = BannerTakeTurnsDev coupé seul (Cantin 17/12 tard) : l'arme d'abord, toujours, comme avant ; le reste comme « on ».
local VISUAL = PASS == "on" or PASS == "nobuy" or PASS == "noaction" or PASS == "noalways" or PASS == "nobest" or PASS == "noturns" -- SignsFix1612
local REMOTE = PASS == "on" or PASS == "noalways" or PASS == "nobest" or PASS == "noturns" -- BannerRemoteBuy + UnlockBannerAction : achat serveur loin du comptoir
local BANNER = PASS == "on" or PASS == "off" or PASS == "nobuy" or PASS == "noalways" or PASS == "nobest" or PASS == "noturns" -- UnlockBannerAction : le bandeau descend
local DIRECT = PASS == "on" or PASS == "noalways" or PASS == "nobest" or PASS == "noturns" -- BannerRemoteBuy côté client
local BEST = PASS ~= "prod" and PASS ~= "nobest" -- BannerBestPick : la meilleure que l'argent paie (jeu DEV)
local ALWAYS = BANNER and PASS ~= "noalways" -- UnlockBannerAlways : un article payable revient tant qu'il l'est
local TURNS = BANNER and PASS ~= "noturns" -- BannerTakeTurns (Cantin 17/12 tard) : arme et trail payables chacun son tour
local ON = VISUAL -- partie visuelle (Next Zone)

------------------------------------------------------------------------------
-- Faux Roblox
------------------------------------------------------------------------------
local function anything()
	return setmetatable({}, { __index = function() return function() return {} end end })
end
Color3, UDim, TweenInfo = anything(), anything(), anything()
local function enumProxy(name)
	return setmetatable({ Name = name }, { __index = function(t, k) local v = enumProxy(k) rawset(t, k, v) return v end })
end
Enum = enumProxy("Enum")
Vector2 = setmetatable({ new = function(x, y) return { X = x, Y = y } end }, { __index = anything() })
local V3 = {}
V3.__index = function(v, k)
	if k == "Magnitude" then return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z) end
	return nil
end
V3.__sub = function(a, b) return setmetatable({ X = a.X - b.X, Y = a.Y - b.Y, Z = a.Z - b.Z }, V3) end
V3.__add = function(a, b) return setmetatable({ X = a.X + b.X, Y = a.Y + b.Y, Z = a.Z + b.Z }, V3) end
Vector3 = setmetatable({ new = function(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V3) end }, { __index = anything() })
local function udim2(xs, xo, ys, yo) return { X = { Scale = xs, Offset = xo }, Y = { Scale = ys, Offset = yo } } end
UDim2 = setmetatable({
	new = function(a, b, c, d)
		if type(a) == "table" then return { X = a, Y = b } end -- UDim2.new(UDim, UDim)
		return udim2(a, b, c, d)
	end,
	fromOffset = function(x, y) return udim2(0, x, 0, y) end,
	fromScale = function(x, y) return udim2(x, 0, y, 0) end,
}, { __index = anything() })
UDim = setmetatable({ new = function(s, o) return { Scale = s, Offset = o } end }, { __index = anything() })

local function signal()
	local s = { handlers = {} }
	function s:Connect(fn)
		local entry = { fn = fn, on = true }
		table.insert(self.handlers, entry)
		return { Disconnect = function() entry.on = false end, Connected = true }
	end
	function s:Fire(...)
		for _, e in table.clone(self.handlers) do if e.on then e.fn(...) end end
	end
	return s
end

local Inst = {}
Inst.__index = function(t, k)
	if k == "Parent" then return rawget(t, "_parent") end
	return Inst[k]
end
local function new(class, name, props)
	local o = setmetatable({ ClassName = class, Name = name, Children = {}, Attributes = {}, Signals = {} }, Inst)
	for k, v in props or {} do o[k] = v end
	return o
end
function Inst.__newindex(t, k, v)
	if k == "Parent" then
		local old = rawget(t, "_parent")
		if old then local i = table.find(old.Children, t) if i then table.remove(old.Children, i) end end
		if v then table.insert(v.Children, t) end
		rawset(t, "_parent", v)
		return
	end
	rawset(t, k, v)
end
local IS = {
	GuiButton = { TextButton = true, ImageButton = true },
	GuiObject = { Frame = true, TextLabel = true, TextButton = true, ImageButton = true, ImageLabel = true },
	BasePart = { Part = true },
	LuaSourceContainer = { Script = true },
}
function Inst:IsA(class)
	return self.ClassName == class or class == "Instance" or (IS[class] ~= nil and IS[class][self.ClassName] == true)
end
function Inst:Add(child) child.Parent = self return child end
function Inst:FindFirstChild(name, recursive)
	for _, c in self.Children do if c.Name == name then return c end end
	if recursive then
		for _, c in self.Children do local f = c:FindFirstChild(name, true) if f then return f end end
	end
	return nil
end
function Inst:FindFirstChildOfClass(class)
	for _, c in self.Children do if c.ClassName == class then return c end end
	return nil
end
function Inst:GetChildren() return table.clone(self.Children) end
function Inst:GetDescendants()
	local l = {}
	for _, c in self.Children do table.insert(l, c) for _, d in c:GetDescendants() do table.insert(l, d) end end
	return l
end
function Inst:IsDescendantOf(root)
	local p = self.Parent
	while p do if p == root then return true end p = p.Parent end
	return false
end
function Inst:Clone()
	local copy = new(self.ClassName, self.Name)
	for k, v in self do
		if k ~= "Children" and k ~= "_parent" and k ~= "Attributes" and k ~= "Signals" then rawset(copy, k, v) end
	end
	for _, c in self.Children do copy:Add(c:Clone()) end
	return copy
end
function Inst:Destroy() self.Parent = nil end
function Inst:GetAttribute(n) return self.Attributes[n] end
function Inst:SetAttribute(n, v)
	self.Attributes[n] = v
	local s = self.Signals[n]
	if s then s:Fire() end
end
function Inst:GetAttributeChangedSignal(n)
	self.Signals[n] = self.Signals[n] or signal()
	return self.Signals[n]
end
function Inst:GetPropertyChangedSignal() return signal() end
Inst.AncestryChanged = nil

typeof = function(v) return if getmetatable(v) == Inst then "Instance" else type(v) end
Instance = { new = function(class) return new(class, class, if class == "UIScale" then { Scale = 1 } else nil) end }

-- Horloge et tâches maîtrisées par le banc.
local clock = 1000
local delays = {}
local function runDelays()
	local progress = true
	while progress do
		progress = false
		for i, d in delays do
			if d.at <= clock then
				table.remove(delays, i)
				d.fn()
				progress = true
				break
			end
		end
	end
end
local loops = {}
local fakeTask = {
	spawn = function(fn, ...) local co = coroutine.create(fn) table.insert(loops, co) coroutine.resume(co, ...) end,
	wait = function() return coroutine.yield() end,
	delay = function(t, fn) table.insert(delays, { at = clock + t, fn = fn }) end,
	defer = function(fn, ...) fn(...) end,
}
local fakeOs = setmetatable({ clock = function() return clock end }, { __index = os })
local function advance(seconds)
	clock += seconds
	runDelays()
end
local function tick()
	for _, co in loops do if coroutine.status(co) == "suspended" then coroutine.resume(co) end end
end

local TweenService = {
	Create = function(_, obj, _info, goal)
		local completed = signal()
		return {
			Play = function() for k, v in goal do obj[k] = v end completed:Fire(PLAYBACK_DONE) end,
			Cancel = function() end,
			Completed = completed,
		}
	end,
}
PLAYBACK_DONE = "Completed"
Enum.PlaybackState = { Completed = PLAYBACK_DONE }

------------------------------------------------------------------------------
-- Monde : vrais modules de src, faux services ; `opts.stubs[chemin]` remplace un module.
------------------------------------------------------------------------------
local DEV_GAME
local function world(opts)
	local fakeGame = { GameId = opts.gameId or 0, PlaceId = 0, PrivateServerOwnerId = 0, JobId = "" }
	local nodes = {}
	local function node(path)
		if nodes[path] then return nodes[path] end
		local n = { __path = path, __kids = {} }
		n.Name = string.match(path, "([^/]+)$") or path
		nodes[path] = n
		local parentPath = string.match(path, "^(.*)/[^/]+$")
		if parentPath then
			local p = node(parentPath)
			n.Parent = p
			p.__kids[n.Name] = n
		end
		function n:FindFirstChild(child) return self.__kids[child] end
		function n:WaitForChild(child) return assert(self.__kids[child], "WaitForChild " .. child) end
		function n:GetChildren() local l = {} for _, k in self.__kids do table.insert(l, k) end return l end
		function n:IsA(class) return class == "ModuleScript" or class == "Instance" end
		function n:GetAttribute() return nil end
		function n:GetFullName() return self.__path end
		setmetatable(n, { __index = function(self, k) return rawget(self, "__kids")[k] end })
		return n
	end
	for path in SOURCES do node((string.gsub(path, "%.luau$", ""))) end
	for path in opts.stubs or {} do node(path) end
	local shared = node("shared")
	local assets = new("Folder", "Assets")
	local assetsUI = assets:Add(new("Folder", "UI"))
	local rs = {
		Shared = shared,
		WaitForChild = function(_, name) assert(name == "Shared", name) return shared end,
		FindFirstChild = function(_, name) return if name == "Assets" then assets elseif name == "Shared" then shared else nil end,
	}
	local workspaceObj = new("Workspace", "Workspace")
	workspaceObj.GetServerTimeNow = function() return 1000 end
	local services = {
		ReplicatedStorage = rs,
		Players = { LocalPlayer = opts.player },
		Workspace = workspaceObj,
		TweenService = TweenService,
		RunService = { IsStudio = function() return false end, IsServer = function() return true end, IsClient = function() return false end, Heartbeat = signal() },
		CollectionService = { GetTagged = function(_, tag) return (opts.tagged or {})[tag] or {} end },
	}
	for k, v in opts.services or {} do services[k] = v end
	function fakeGame:GetService(name)
		return services[name] or setmetatable({}, { __index = function() return function() return false end end })
	end
	local warns = {}
	local cache = {}
	local function req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		if opts.stubs and opts.stubs[path] then cache[path] = opts.stubs[path] return cache[path] end
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		if opts.edit then src = opts.edit(path, src) end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({ script = n, game = fakeGame, warn = function(m) table.insert(warns, tostring(m)) end, task = fakeTask, os = fakeOs, print = function() end }, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	return {
		req = function(path) return req(node(path)) end,
		warns = warns,
		workspace = workspaceObj,
		assetsUI = assetsUI,
	}
end

-- GameId du jeu DEV (Config/Balance), lu une fois.
do
	local w = world({ gameId = 0 })
	DEV_GAME = w.req("shared/Config/Balance").Profiles.DevGameId
	check(type(DEV_GAME) == "number" and DEV_GAME ~= 0, "GameId du jeu DEV lu dans Config/Balance")
end
local GAME = if PASS == "prod" then 0 else DEV_GAME

------------------------------------------------------------------------------
-- 1. Serveur : ShopService, achat d'un bandeau loin du comptoir
------------------------------------------------------------------------------
local function shopWorld(state)
	local player = new("Player", "Voleur", { UserId = 7 })
	local data = { Cash = state.cash, Upgrades = {}, Tools = { Owned = table.clone(state.tools) } }
	local notes, granted, spent = {}, {}, {}
	local cosmetics = table.clone(state.cosmetics or {})
	local buy = signal()
	local net = { Server = {
		BuyItem = buy,
		EquipTool = signal(),
		Notify = { Fire = function(_, _p, message, kind) table.insert(notes, { message = message, kind = kind }) end },
	} }
	local stubs = {
		["shared/Net/Net"] = net,
		["server/Services/DataService"] = {
			Get = function() return data end,
			SpendCash = function(_, amount) if data.Cash >= amount then data.Cash -= amount table.insert(spent, amount) return true end return false end,
			AddCash = function(_, amount) data.Cash += amount end,
			OnProfileLoaded = function() end,
		},
		["server/Services/ToolService"] = {
			Owns = function(_, id) return table.find(data.Tools.Owned, id) ~= nil end,
			Grant = function(_, id) table.insert(data.Tools.Owned, id) table.insert(granted, id) return true end,
			GetEquippedId = function() return "Fists" end,
			Equip = function() end,
		},
		["server/Services/PlotService"] = { GetPlot = function() return nil end },
		["server/Services/UnboxService"] = { Refresh = function() end },
		["server/Services/CosmeticService"] = {
			Owns = function(_, id) return cosmetics[id] == true end,
			Grant = function(_, id) cosmetics[id] = true table.insert(granted, id) return true end,
		},
		["server/Services/GuardService"] = { IsChased = function(p) return p == player and state.chased == true end },
		["server/Services/CarryService"] = { IsCarrying = function(p) return p == player and state.carrying == true end },
	}
	-- Personnage vivant à l'origine (sauf noCharacter) ; comptoirs d'armes et de trails à 200 studs (3 avec near).
	if not state.noCharacter then
		local character = new("Model", "Voleur")
		character:Add(new("Humanoid", "Humanoid", { Health = if state.dead then 0 else 100 }))
		character:Add(new("Part", "HumanoidRootPart", { Position = Vector3.new(0, 0, 0) }))
		player.Character = character
	end
	if state.tutorialStep then player.Attributes.TutorialStep = state.tutorialStep end
	local tagged = {}
	local w = world({ gameId = GAME, stubs = stubs, tagged = tagged, player = player, edit = state.edit })
	for _, tag in { "WeaponShop", "AuraShop" } do
		local counter = w.workspace:Add(new("Part", tag, { Position = Vector3.new(if state.near then 3 else 200, 0, 0) }))
		tagged[tag] = { counter }
	end
	local shop = w.req("server/Services/ShopService")
	shop.Init()
	return {
		buy = function(id) buy:Fire(player, id) end,
		data = data, notes = notes, granted = granted, spent = spent, cosmetics = cosmetics, player = player, warns = w.warns,
		req = w.req,
	}
end

local RICH = 1e12
local FAR = "Go to the Weapon Shop to buy tools."
local function lastNote(s) local n = s.notes[#s.notes] return if n then n.message else "" end

do
	-- 1a. Prochaine arme (Plunger, Order 2 : Fists est gratuite et possédée), personnage vivant à 200 studs du comptoir.
	local s = shopWorld({ cash = RICH, tools = { "Fists" } })
	s.buy("Plunger")
	if REMOTE then
		check(s.granted[1] == "Plunger", `achat à distance : Plunger donné à 200 studs du comptoir (reçu {tostring(s.granted[1])})`)
		check(#s.spent == 1 and s.spent[1] > 0 and s.data.Cash == RICH - s.spent[1], "achat à distance : son prix retiré une fois")
		check(table.find(s.data.Tools.Owned, "Plunger") ~= nil, "achat à distance : Plunger possédé")
	else
		check(#s.granted == 0 and #s.spent == 0 and s.data.Cash == RICH, `{PASS} : rien donné, rien débité loin du comptoir`)
		check(lastNote(s) == FAR, `{PASS} : « Go to the Weapon Shop » (reçu « {lastNote(s)} »)`)
	end
	-- 1b. Arme suivante d'après (Frying Pan) alors que Plunger n'est pas possédée : refusée loin du comptoir ; avec
	-- BannerBestPick (Cantin 17/12), toute arme non possédée s'achète à distance.
	local s2 = shopWorld({ cash = RICH, tools = { "Fists" } })
	s2.buy("FryingPan")
	if REMOTE and BEST then
		check(s2.granted[1] == "FryingPan" and #s2.spent == 1 and s2.data.Cash == RICH - s2.spent[1], "meilleure arme : FryingPan (pas la prochaine) achetée à distance, payée une fois")
	else
		check(#s2.granted == 0 and #s2.spent == 0 and lastNote(s2) == FAR, "FryingPan (pas la prochaine) : refusée loin du comptoir")
	end
	-- 1k. Cantin 17/12 (BannerBestPick) : une arme lointaine d'un coup (Ice Pick, rang 15, 33 G$ en table 2 ; RICH =
	-- 1 000 G$), avec seulement les poings.
	local s8 = shopWorld({ cash = RICH, tools = { "Fists" } })
	s8.buy("IcePick")
	if REMOTE and BEST then
		check(s8.granted[1] == "IcePick" and #s8.spent == 1 and s8.spent[1] >= 33e9 and s8.data.Cash == RICH - s8.spent[1], `meilleure arme : IcePick achetée à distance d'un coup (payé {tostring(s8.spent[1])})`)
		check(#s8.granted == 1 and table.find(s8.data.Tools.Owned, "Plunger") == nil, "meilleure arme : aucune arme intermédiaire donnée")
	else
		check(#s8.granted == 0 and #s8.spent == 0, `{PASS} : IcePick refusée loin du comptoir`)
	end
	-- Pas assez d'argent pour elle : rien donné, rien débité (le serveur décide).
	local s9 = shopWorld({ cash = 1_000, tools = { "Fists" } })
	s9.buy("IcePick")
	check(#s9.granted == 0 and s9.data.Cash == 1_000, "1 000 $ : IcePick jamais donnée")
	-- 1c. Plunger possédée : la prochaine devient FryingPan.
	local s3 = shopWorld({ cash = RICH, tools = { "Fists", "Plunger" } })
	s3.buy("FryingPan")
	check((REMOTE and s3.granted[1] == "FryingPan") or (not REMOTE and #s3.granted == 0), "FryingPan après Plunger : achetée à distance seulement allumé")
	-- 1d. Arme déjà possédée : « already own », rien débité.
	local s4 = shopWorld({ cash = RICH, tools = { "Fists", "Plunger" } })
	s4.buy("Plunger")
	check(#s4.spent == 0 and lastNote(s4) == "You already own the Plunger.", "Plunger possédée : refus « already own », rien débité")
	-- 1e. Pas assez d'argent : rien donné.
	local s5 = shopWorld({ cash = 1, tools = { "Fists" } })
	s5.buy("Plunger")
	check(#s5.granted == 0 and s5.data.Cash == 1, "1 $ : Plunger pas donnée")
	if REMOTE then
		check(string.find(lastNote(s5), "Not enough cash", 1, true) ~= nil, `achat à distance, 1 $ : « Not enough cash » (reçu « {lastNote(s5)} »)`)
	end
	-- 1f. Au comptoir : comme avant, toute arme non possédée (toutes les passes).
	local s6 = shopWorld({ cash = RICH, tools = { "Fists" }, near = true })
	s6.buy("FryingPan")
	check(s6.granted[1] == "FryingPan", "au comptoir : FryingPan achetée (règle d'avant)")
	local s6b = shopWorld({ cash = RICH, tools = { "Fists" }, near = true, chased = true, tutorialStep = 5 })
	s6b.buy("FryingPan")
	check(s6b.granted[1] == "FryingPan", "au comptoir, poursuivi et dans le tuto : la règle du comptoir ne change pas")
	-- 1g. Cas refusés à distance, toutes passes (décision de Cantin, 16/12) : poursuite, portage, tuto, sans personnage.
	for _, case in {
		{ label = "en poursuite", state = { chased = true } },
		{ label = "en portage", state = { carrying = true } },
		{ label = "TutorialStep = 5", state = { tutorialStep = 5 } },
		{ label = "sans personnage", state = { noCharacter = true } },
		{ label = "personnage mort", state = { dead = true } },
	} do
		local st = case.state
		st.cash, st.tools = RICH, { "Fists" }
		local sc = shopWorld(st)
		sc.buy("Plunger")
		check(#sc.granted == 0 and #sc.spent == 0 and sc.data.Cash == RICH, `{case.label} : Plunger refusée loin du comptoir, rien débité`)
		check(lastNote(sc) == FAR, `{case.label} : « Go to the Weapon Shop » (reçu « {lastNote(sc)} »)`)
	end
	-- 1h. TutorialStep = 0 (tuto fini) : accepté à distance.
	local s7 = shopWorld({ cash = RICH, tools = { "Fists" }, tutorialStep = 0 })
	s7.buy("Plunger")
	check((REMOTE and s7.granted[1] == "Plunger") or (not REMOTE and #s7.granted == 0), "TutorialStep = 0 : comme sans tuto")
end

do
	-- 1i. Prochain trail non possédé (Sweat, Order 1 des 21 trails du jeu DEV ; Dust, Order 1 des 5 d'avant), à 200 studs.
	local s = shopWorld({ cash = RICH, tools = { "Fists" } })
	local Cos = s.req("shared/Config/Cosmetics")
	local first = if Cos.Trails21 then "Sweat" else "Dust"
	local second = if Cos.Trails21 then "Confetti" else "Wind"
	check(Cos.ById[first] ~= nil and Cos.ById[first].Kind == "Trail", `{first} : un trail de Config/Cosmetics`)
	s.buy(first)
	if REMOTE then
		check(s.cosmetics[first] == true and #s.spent == 1 and s.data.Cash == RICH - s.spent[1], `achat à distance : {first} donné et payé`)
	else
		check(s.cosmetics[first] == nil and #s.spent == 0, `{PASS} : {first} refusé loin du comptoir`)
	end
	local s2 = shopWorld({ cash = RICH, tools = { "Fists" } })
	s2.buy(second)
	if REMOTE and BEST then
		check(s2.cosmetics[second] == true and #s2.spent == 1, `meilleur trail : {second} (pas le prochain) acheté à distance`)
	else
		check(s2.cosmetics[second] == nil and #s2.spent == 0, `{second} (pas le prochain) : refusé loin du comptoir`)
	end
	local s2b = shopWorld({ cash = RICH, tools = { "Fists" }, carrying = true })
	s2b.buy(first)
	check(s2b.cosmetics[first] == nil and #s2b.spent == 0, `en portage : {first} refusé loin du comptoir`)
	-- Une aura : jamais loin du comptoir.
	local s3 = shopWorld({ cash = RICH, tools = { "Fists" } })
	s3.buy("Spark")
	check(s3.cosmetics.Spark == nil and #s3.spent == 0, "aura Spark : jamais achetée loin du comptoir")
	-- 1j. Trail retiré ou gratuit en tête de liste : jamais « le prochain », refusé à distance.
	if Cos.Trails21 then
		local retired = shopWorld({ cash = RICH, tools = { "Fists" }, edit = function(path, src)
			if path ~= "shared/Config/Cosmetics" then return src end
			local out, n = string.gsub(src, '{ Id = "Sweat", Kind = "Trail", Order = 1,', '{ Id = "Sweat", Kind = "Trail", Retired = true, Order = 1,')
			assert(n == 1, "ligne Sweat introuvable")
			return out
		end })
		retired.buy("Sweat")
		check(retired.cosmetics.Sweat == nil and #retired.spent == 0, "Sweat retiré en tête : refusé loin du comptoir")
		local free = shopWorld({ cash = RICH, tools = { "Fists" }, edit = function(path, src)
			if path ~= "shared/Config/Cosmetics" then return src end
			local out, n = string.gsub(src, "\n(\t+)cosmetic%.Price = price\n", "\n%1cosmetic.Price = if cosmetic.Id == \"Sweat\" then 0 else price\n")
			assert(n == 1, "ligne cosmetic.Price = price introuvable (" .. n .. ")")
			return out
		end })
		check(free.req("shared/Config/Cosmetics").ById.Sweat.Price == 0, "banc : Sweat mis à 0 $")
		free.buy("Sweat")
		check(free.cosmetics.Sweat == nil and #free.spent == 0, "Sweat gratuit en tête : refusé loin du comptoir")
	end
end

------------------------------------------------------------------------------
-- 2. Client : bandeau Unlock (UnlockBannerController)
------------------------------------------------------------------------------
local function bannerWorld(state)
	local player = new("Player", "Local", { UserId = 1 })
	local playerGui = player:Add(new("PlayerGui", "PlayerGui"))
	for k, v in state.attributes do player.Attributes[k] = v end
	local gui = new("ScreenGui", "UI_NextPurchase")
	gui.AncestryChanged = signal()
	local banner = gui:Add(new("Frame", "Banner", { Visible = false, Position = udim2(0.5, 0, 0.01, 0) }))
	for _, n in { "Title", "ItemName", "Price" } do banner:Add(new("TextLabel", n, { Text = "x", Position = udim2(0, 0, 0, 0), TextBounds = Vector2.new(10, 10) })) end
	banner:Add(new("Frame", "PriceIcon", { Position = udim2(0, 0, 0, 0) }))
	for _, k in { "StyleTrail", "StyleWeapon", "StyleUpgrade", "StyleZone" } do banner:Add(new("Frame", k)) end
	local tile = banner:Add(new("Frame", "IconTile"))
	tile:Add(new("ImageLabel", "Icon", { Image = "rbxassetid://1" }))
	local buyButton = banner:Add(new("TextButton", "BuyButton"))
	local pill = buyButton:Add(new("ImageButton", "Pill")) -- le vert validé, posé DANS BuyButton (écran v7.4)
	local close = banner:Add(new("TextButton", "CloseButton"))
	local cross = close:Add(new("ImageButton", "Cross"))
	banner:Add(new("TextButton", "GoButton"))
	gui.Parent = playerGui

	local fired, opened, notified, pops, successes = {}, {}, {}, 0, 0
	local motionSignals = {}
	local motion = {
		Activated = function(button)
			motionSignals[button] = motionSignals[button] or signal()
			return motionSignals[button]
		end,
		Pop = function() pops += 1 end,
		Success = function() successes += 1 end,
	}
	local function shopStub(field)
		return { OpenOn = function(id) table.insert(opened, field .. ":" .. id) return true end }
	end
	local stubs = {
		["client/Controllers/UI/Motion"] = motion,
		["shared/Net/Net"] = { Client = {
			BuyItem = { Fire = function(_, id, extra) table.insert(fired, { id = id, extra = extra }) end },
			EquipCosmetic = { Fire = function(_, id) table.insert(fired, { id = id, equip = true }) end }, -- Cantin 16/12
		} },
		["client/Controllers/WeaponShopController"] = shopStub("Weapon"),
		["client/Controllers/AuraShopController"] = shopStub("Trail"),
		["client/Controllers/NotifyController"] = { Show = function(m) table.insert(notified, m) end },
		["client/Controllers/ChaseController"] = { IsChased = function() return false end },
	}
	local w = world({ gameId = GAME, stubs = stubs, player = player })
	local controller = w.req("client/Controllers/UnlockBannerController")
	controller.Start()
	local function click(button)
		local s = motionSignals[button]
		if s then s:Fire() end
	end
	return {
		player = player, banner = banner, buyButton = buyButton, pill = pill, close = close, cross = cross,
		fired = fired, opened = opened, notified = notified, click = click, w = w,
		pops = function() return pops end, successes = function() return successes end,
		bound = function(button) return motionSignals[button] ~= nil end,
	}
end

local function toolsCsv(list) return table.concat(list, ",") end

-- 150 $ (Cantin 17/12, BannerBestPick ; prix de la table 2 de Config/Economy, active ici) : paie Plunger (110 $) mais
-- pas Frying Pan (190 $) : Plunger est aussi la meilleure arme payable. Trails : Sweat (40 $, rang 1) et Dust (100 $,
-- rang 2) payables, Confetti (270 $) non : le meilleur est Dust. Avant : RICH (copie tests.luau.avant-bestpick).
local CASH_BANNER = 150
local NEW_BANNER = { attributes = { Cash = CASH_BANNER, OwnedTools = "Fists", OwnedCosmetics = "", TreadmillLevel = 0 } }
if not BANNER then
	-- PROD ou noaction : UnlockBannerAction coupé, aucun bandeau (rien ne change ici).
	local b = bannerWorld(NEW_BANNER)
	tick()
	b.click(b.pill)
	b.click(b.buyButton)
	check(b.banner.Visible == false and #b.fired == 0 and #b.opened == 0, `{PASS} : aucun bandeau, aucun achat`)
else
do
	-- 2a. Arme : le bandeau descend ; clic sur Pill (le vert dans BuyButton).
	local b = bannerWorld(NEW_BANNER)
	tick()
	check(b.banner.Visible == true and b.banner.Attributes.Kind == "Weapon" and b.banner.Attributes.ItemId == "Plunger", "bandeau Unlock : Plunger montré (Kind Weapon)")
	advance(1)
	b.click(b.pill)
	if DIRECT then
		check(#b.fired == 1 and b.fired[1].id == "Plunger" and b.fired[1].extra == nil, "achat à distance : clic sur Pill → BuyItem(« Plunger ») seul, aucun prix")
		check(#b.opened == 0, "achat à distance : la boutique n'est pas ouverte")
		check(b.banner.Visible == true, "achat à distance : le bandeau attend la réponse du serveur")
		b.click(b.buyButton) -- double clic : Pill puis BuyButton
		check(#b.fired == 1, "double clic Pill + BuyButton : un seul achat envoyé")
		b.player:SetAttribute("OwnedTools", "Fists,Plunger") -- le serveur a donné l'arme (ShopService.publish)
		check(b.pops() == 1 and b.successes() == 1, "achat confirmé → saut de l'icône et succès sur BUY")
		check(b.banner:FindFirstChild("Price").Visible == false, "achat confirmé : prix caché")
		advance(2)
		check(b.banner.Visible == false, "achat confirmé : le bandeau remonte")
		b.click(b.pill)
		check(#b.fired == 1, "un clic après l'achat ne renvoie rien")
	elseif VISUAL then
		-- nobuy : Pill branché, BUY comme avant (boutique ouverte sur l'objet).
		check(#b.fired == 0 and b.opened[1] == "Weapon:Plunger", "nobuy : clic sur Pill → boutique d'armes ouverte sur Plunger, aucun achat")
	else
		check(#b.fired == 0 and #b.opened == 0, "coupé : clic sur Pill sans effet (comme avant)")
		b.click(b.buyButton)
		check(#b.fired == 0 and b.opened[1] == "Weapon:Plunger", "coupé : BUY ouvre la boutique d'armes sur Plunger (comme avant)")
	end
end

do
	-- 2b. Arme : BUY sans réponse du serveur : le bandeau remonte après BUY_WAIT, sans succès.
	local b = bannerWorld(NEW_BANNER)
	tick()
	advance(1)
	b.click(b.buyButton)
	if DIRECT then
		check(#b.fired == 1 and b.fired[1].id == "Plunger", "achat à distance : clic sur BuyButton → BuyItem(« Plunger »)")
		b.click(b.pill)
		check(#b.fired == 1, "double clic BuyButton + Pill : un seul achat envoyé")
		advance(6)
		check(b.banner.Visible == false and b.successes() == 0, "sans réponse, le bandeau remonte sans succès")
	else
		check(#b.fired == 0 and b.opened[1] == "Weapon:Plunger", `{PASS} : BuyButton ouvre la boutique (comme avant)`)
	end
end

do
	-- 2c. Trail : toutes les armes possédées, le prochain trail est montré puis acheté.
	local w = world({ gameId = GAME, player = new("Player", "x") })
	local Tools = w.req("shared/Config/Tools")
	local Cos = w.req("shared/Config/Cosmetics")
	local all = {}
	for _, t in Tools.List do table.insert(all, t.Id) end
	local first = if Cos.Trails21 then "Sweat" else "Dust"
	-- 150 $ (BannerBestPick) : le meilleur trail payable est Dust (rang 2), sinon le premier. Avant : RICH.
	if BEST then first = "Dust" end
	local b = bannerWorld({ attributes = { Cash = CASH_BANNER, OwnedTools = toolsCsv(all), OwnedCosmetics = "", TreadmillLevel = 0 } })
	tick()
	check(b.banner.Attributes.Kind == "Trail" and b.banner.Attributes.ItemId == first, `bandeau : trail {first} montré (reçu {tostring(b.banner.Attributes.ItemId)})`)
	advance(1)
	b.click(b.buyButton)
	if DIRECT then
		check(#b.fired == 1 and b.fired[1].id == first and #b.opened == 0, `achat à distance : trail → BuyItem(« {first} »), boutique pas ouverte`)
		b.player:SetAttribute("OwnedCosmetics", first)
		check(b.successes() == 1, "trail confirmé par OwnedCosmetics")
		check(#b.fired == 2 and b.fired[2].equip == true and b.fired[2].id == first, `trail acheté par le bandeau : EquipCosmetic(« {first} ») tout de suite (Cantin 16/12)`)
	else
		check(#b.fired == 0 and b.opened[1] == "Trail:" .. first, `{PASS} : BUY ouvre la boutique de trails (comme avant)`)
	end
end

do
	-- 2f. Cantin 17/12 (BannerBestPick ; table 2) : 1 000 $ et les poings : la meilleure arme payable (Wrench, 400 $ ;
	-- Machete 2 700 $), pas la prochaine (Plunger) ; BUY l'achète d'un coup. Toutes les armes possédées : le meilleur trail
	-- payable (Foam 720 $ ; Ink 1 900 $).
	local b = bannerWorld({ attributes = { Cash = 1_000, OwnedTools = "Fists", OwnedCosmetics = "", TreadmillLevel = 0 } })
	tick()
	local want = if BEST then "Wrench" else "Plunger"
	check(b.banner.Visible == true and b.banner.Attributes.ItemId == want, `2f : 1 000 $ → {want} montré (reçu {tostring(b.banner.Attributes.ItemId)})`)
	advance(1)
	b.click(b.buyButton)
	if DIRECT then
		check(#b.fired == 1 and b.fired[1].id == want, `2f : BUY → BuyItem(« {want} ») seul (reçu {tostring(b.fired[1] and b.fired[1].id)})`)
	end
	local w = world({ gameId = GAME, player = new("Player", "x") })
	local Tools = w.req("shared/Config/Tools")
	local Cos = w.req("shared/Config/Cosmetics")
	local all = {}
	for _, t in Tools.List do table.insert(all, t.Id) end
	local bt = bannerWorld({ attributes = { Cash = 1_000, OwnedTools = toolsCsv(all), OwnedCosmetics = "", TreadmillLevel = 0 } })
	tick()
	local wantTrail = if not BEST then (if Cos.Trails21 then "Sweat" else "Dust") elseif Cos.Trails21 then "Foam" else "Dust"
	check(bt.banner.Attributes.Kind == "Trail" and bt.banner.Attributes.ItemId == wantTrail, `2f : 1 000 $, toutes les armes → trail {wantTrail} (reçu {tostring(bt.banner.Attributes.ItemId)})`)
	-- 2g. Cantin 17/12 : la meilleure arme (Magma Hammer) et le meilleur trail déjà possédés, 1 000 $ : rien n'est proposé
	-- (Plunger ou Sweat seraient moins bons) ; coupé (nobest) : la suivante non possédée, comme avant.
	local topTrail = if Cos.Trails21 then "BlackHole" else "Hyperspace"
	local bg = bannerWorld({ attributes = { Cash = 1_000, OwnedTools = "Fists,MagmaHammer", OwnedCosmetics = topTrail, TreadmillLevel = 0 } })
	tick()
	if BEST then
		check(bg.banner.Visible == false, `2g : meilleure arme et meilleur trail possédés → aucun bandeau (reçu {tostring(bg.banner.Visible and bg.banner.Attributes.ItemId)})`)
	else
		check(bg.banner.Visible == true and bg.banner.Attributes.ItemId == "Plunger", `2g {PASS} : Plunger proposée, comme avant (reçu {tostring(bg.banner.Attributes.ItemId)})`)
	end
end

do
	-- 2d. La croix posée dans CloseButton ferme (SignsFix1612 seulement).
	local b = bannerWorld(NEW_BANNER)
	tick()
	advance(1)
	b.click(b.cross)
	check(b.banner.Visible == not VISUAL, if VISUAL then "la croix intérieure ferme" else "coupé : la croix intérieure sans effet")
	check(#b.fired == 0, "croix : aucun achat")
end

do
	-- 2e. Cantin 17/12, L-935 points 30-31 : fermé par la croix ou expiré, le meilleur article payable revient 30 s plus tard
	-- (UnlockBannerAlways) ; coupé : une fois par article et par séance, le trail passe ensuite, puis plus rien (le bug).
	local b = bannerWorld(NEW_BANNER)
	local Cos = b.w.req("shared/Config/Cosmetics")
	local trail = if BEST then "Dust" elseif Cos.Trails21 then "Sweat" else "Dust" -- 150 $ : voir CASH_BANNER
	local function shownId() return if b.banner.Visible then b.banner.Attributes.ItemId else nil end
	tick()
	check(shownId() == "Plunger", `2e : Plunger montré d'abord (reçu {tostring(shownId())})`)
	advance(1)
	b.click(b.close)
	check(shownId() == nil, "2e : la croix ferme")
	advance(29)
	tick()
	check(shownId() == nil, "2e : 29 s après la croix, rien (30 s entre deux bandeaux)")
	advance(2)
	tick()
	if ALWAYS and TURNS then
		-- Cantin 17/12 tard (BannerTakeTurns) : arme puis trail chacun son tour (avant : Plunger ; copie tests.luau.avant-tour).
		check(shownId() == trail, `2e : 31 s après la croix, chacun son tour : le trail {trail} (reçu {tostring(shownId())})`)
	elseif ALWAYS then
		check(shownId() == "Plunger", `2e : 31 s après la croix, Plunger revient (le meilleur seulement ; reçu {tostring(shownId())})`)
	else
		check(shownId() == trail, `2e {PASS} : 31 s après la croix, le trail {trail} (comme avant ; reçu {tostring(shownId())})`)
	end
	advance(8)
	check(shownId() == nil, "2e : expiré après 7 s, le bandeau remonte")
	advance(31)
	tick()
	if ALWAYS then
		check(shownId() == "Plunger", `2e : expiré puis 31 s, Plunger revient (reçu {tostring(shownId())})`)
	else
		check(shownId() == nil, `2e {PASS} : tout est « vu », plus aucun bandeau malgré l'argent (comme avant ; reçu {tostring(shownId())})`)
	end
	advance(8)
	advance(40)
	tick()
	local again = if not ALWAYS then nil elseif TURNS then trail else "Plunger" -- chacun son tour : de nouveau le trail
	check(shownId() == again, `2e : encore 48 s plus tard, {tostring(again)} (reçu {tostring(shownId())})`)
	-- En portage : rien ; le portage fini, il revient (allumé).
	advance(8)
	b.player:SetAttribute("Carrying", "Rare")
	advance(40)
	tick()
	check(shownId() == nil, "2e : en portage, aucun bandeau")
	b.player:SetAttribute("Carrying", nil)
	tick()
	check(shownId() == (if ALWAYS then "Plunger" else nil), `2e : portage fini, {if ALWAYS then "Plunger revient" else "rien"} (reçu {tostring(shownId())})`)
	-- Plus assez d'argent : plus rien, même allumé.
	advance(8)
	b.player:SetAttribute("Cash", 1)
	advance(40)
	tick()
	check(shownId() == nil, "2e : 1 $, aucun bandeau")
	-- L'argent revient : allumé, Plunger revient.
	b.player:SetAttribute("Cash", CASH_BANNER) -- avant : RICH (BannerBestPick montrerait la meilleure arme payable)
	tick()
	local back = if not ALWAYS then nil elseif TURNS then trail else "Plunger" -- chacun son tour : après Plunger, le trail
	check(shownId() == back, `2e : l'argent revient, {tostring(back)} (reçu {tostring(shownId())})`)
end
end

------------------------------------------------------------------------------
-- 3. Client : Next Zone (TreadmillGoalController), panneau v7.4 validé (L-891)
------------------------------------------------------------------------------
local function goalModel(withLabel)
	local bb = new("BillboardGui", "BB_TreadmillGoal", { Enabled = false, Size = udim2(0, 176, 0, 74) })
	bb:Add(new("TextLabel", "Title", { Text = "ZONE 2" }))
	bb:Add(new("Frame", "BandNext", { Visible = true }))
	bb:Add(new("Frame", "BandOpen", { Visible = false }))
	local panel = bb:Add(new("Frame", "Panel"))
	panel:Add(new("TextLabel", "Goal", { Text = "3K SPEED", Visible = false }))
	panel:Add(new("TextLabel", "Hint", { Text = "SPEED REQUIRED", Visible = true }))
	local progress = panel:Add(new("Frame", "Progress", { Visible = true }))
	progress:Add(new("Frame", "Fill", { Size = udim2(0.6, 0, 1, 0) }))
	if withLabel then progress:Add(new("TextLabel", "Label", { Text = "9.4K / 15K" })) end
	return bb
end

local function goalWorld(opts)
	local player = new("Player", "Local", { UserId = 1 })
	local playerGui = player:Add(new("PlayerGui", "PlayerGui"))
	local board = new("Part", "Board", { Size = { X = 4, Y = 2, Z = 1 }, CFrame = { RightVector = { Y = 0 }, UpVector = { Y = 1 }, LookVector = { Y = 0 } } })
	if opts.hud then
		playerGui:Add(new("ScreenGui", "UI_HUD"))
		local np = playerGui:Add(new("ScreenGui", "UI_NextPurchase"))
		np:Add(new("Frame", "Banner", { Visible = false, AbsoluteSize = Vector2.new(opts.bannerWidth or 272, 76) }))
		player.Attributes.TrainingMachine = "Treadmill"
	end
	local w = world({ gameId = GAME, player = player, stubs = { ["client/Controllers/UpgradeController"] = { GetTreadmillBoard = function() return board end } } })
	w.assetsUI:Add(goalModel(opts.withLabel ~= false))
	-- Billboard au-dessus du panneau (NextZoneTreadmillOnly coupé) sauf opts.hud.
	if not opts.hud then
		local Features = w.req("shared/Config/Features")
		-- la table est gelée : un faux module qui la recopie sans NextZoneTreadmillOnlyDev
		local copy = {}
		for k, v in Features do copy[k] = v end
		copy.NextZoneTreadmillOnlyDev = false
		copy.NextZoneTreadmillOnly = false
		w = world({ gameId = GAME, player = player, stubs = { ["client/Controllers/UpgradeController"] = { GetTreadmillBoard = function() return board end }, ["shared/Config/Features"] = copy } })
		w.assetsUI:Add(goalModel(opts.withLabel ~= false))
	end
	local controller = w.req("client/Controllers/TreadmillGoalController")
	local function at(speed)
		player.Attributes.ShownSpeed = speed
		controller.Refresh()
		return if opts.hud then playerGui:FindFirstChild("UI_HUD"):FindFirstChild("NextZoneGoal") else playerGui:FindFirstChild("BB_TreadmillGoal")
	end
	return at, w
end
local function textOf(root, name) local l = root:FindFirstChild(name, true) return if l then l.Text else nil end
local function labelOf(root) local p = root:FindFirstChild("Progress", true) local l = p and p:FindFirstChild("Label") return if l then l.Text else nil end

do
	-- 3a. Billboard (comme en PROD aujourd'hui) avec le panneau v7.4.
	-- Vitesses des zones (Config/Zones) : zone 2 à 15K partout (table 2 ; DEV aussi depuis Cantin 17/12, avant 30) ; zone 3 1,6M.
	local DEV = PASS ~= "prod"
	local at = goalWorld({ hud = false })
	local g = at(2700)
	check(g ~= nil and g.Enabled == true, "Next Zone : billboard posé")
	local fill = g:FindFirstChild("Fill", true).Size.X.Scale
	local wantFill = 0.18 -- Cantin 17/12 : zone 2 à 15K aussi dans le DEV (avant 0,0016875)
	check(math.abs(fill - wantFill) < 1e-9, `2 700 : barre à {wantFill} (reçu {fill})`)
	if ON then
		check(labelOf(g) == "2.7K / 15K", `allumé, 2 700 (zone 2 à 15K) : « 2.7K / 15K » (reçu « {tostring(labelOf(g))} »)`)
		check(textOf(g, "Title") == "ZONE 2", `allumé, 2 700 : « ZONE 2 » (reçu « {tostring(textOf(g, "Title"))} »)`)
		check(textOf(g, "Hint") == "SPEED REQUIRED" and g:FindFirstChild("Hint", true).Visible == true, "allumé : « SPEED REQUIRED » de Clément visible")
		g = at(9400)
		check(labelOf(g) == "9.4K / 15K", `allumé, 9 400 : « 9.4K / 15K » (suit la vitesse ; reçu « {tostring(labelOf(g))} »)`)
		g = at(20)
		check(labelOf(g) == "20 / 15K" and textOf(g, "Title") == "ZONE 2", `allumé, 20 : « ZONE 2 », « 20 / 15K » (reçu « {tostring(textOf(g, "Title"))} », « {tostring(labelOf(g))} »)`)
		g = at(1600000)
		check(labelOf(g) == "1.6M / 170M" and textOf(g, "Title") == "ZONE 4", `allumé, 1,6M : « ZONE 4 », « 1.6M / 170M » (reçu « {tostring(textOf(g, "Title"))} », « {tostring(labelOf(g))} »)`)
		g = at(1e30)
		check(textOf(g, "Title") == "ALL ZONES OPEN" and textOf(g, "Hint") == "SOON", "allumé, tout ouvert : « ALL ZONES OPEN », « SOON »")
		check(g:FindFirstChild("Progress", true).Visible == false, "allumé, tout ouvert : barre cachée")
		g = at(2700)
		check(textOf(g, "Hint") == "SPEED REQUIRED", "allumé : retour sous une zone, « SPEED REQUIRED » remis")
	else
		check(labelOf(g) == "9.4K / 15K", "coupé : Progress.Label jamais écrit (chiffres d'exemple, comme avant)")
		check(textOf(g, "Title") == "NEXT ZONE", "coupé : Title « NEXT ZONE » (comme avant)")
		check(g:FindFirstChild("Hint", true).Visible == false, "coupé : Hint caché (comme avant)")
	end
	-- 3b. Ancien modèle (sans Progress.Label) : comme avant, même allumé.
	local at2 = goalWorld({ hud = false, withLabel = false })
	local g2 = at2(2700)
	check(textOf(g2, "Title") == "NEXT ZONE" and g2:FindFirstChild("Hint", true).Visible == false, "modèle sans Progress.Label : « NEXT ZONE », Hint caché (comme avant)")
end

do
	-- 3c. HUD (NextZoneTreadmillOnly, jeu DEV) : même largeur que le bandeau UI_NextPurchase.Banner.
	local at = goalWorld({ hud = true, bannerWidth = 272 })
	local frame = at(2700)
	if PASS == "prod" then
		check(frame == nil, "PROD : pas de cadre sur le HUD (NextZoneTreadmillOnly coupé)")
	else
		check(frame ~= nil and frame.Visible == true, "HUD : cadre NextZoneGoal montré sur le tapis")
		local scale = frame and frame:FindFirstChild("NextZoneScale")
		if ON then
			check(scale ~= nil and math.abs(scale.Scale - 272 / 176) < 1e-6, `allumé : UIScale = 272 / 176 (reçu {tostring(scale and scale.Scale)})`)
			check(labelOf(frame) == "2.7K / 15K", "allumé : HUD « 2.7K / 15K »")
		else
			check(scale == nil, "coupé : pas d'échelle (taille du modèle, comme avant)")
			check(labelOf(frame) == "9.4K / 15K", "coupé : HUD Progress.Label pas écrit (comme avant)")
		end
		check(frame.Size.X.Offset == 176 and frame.Size.Y.Offset == 74, "cadre : taille en pixels du modèle (176 × 74)")
	end
end

print(`banc panneaux1612 [{PASS}] : {checks} vérification(s), {fails} échec(s)`)
