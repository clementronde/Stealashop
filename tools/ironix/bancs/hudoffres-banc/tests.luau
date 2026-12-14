--!nocheck
-- Banc hudoffres : scénarios (voir run.sh). SOURCES est posé par run.sh.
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

local function anything()
	local t = {}
	return setmetatable(t, { __index = function(_, k) return anything() end })
end
Color3, Vector2, Vector3, UDim2, UDim, Enum = anything(), anything(), anything(), anything(), anything(), anything()
Color3 = setmetatable({}, { __index = function() return function() return {} end end })
Vector2, Vector3, UDim2, UDim = Color3, Color3, Color3, Color3

local function signal()
	return { Connect = function() return { Disconnect = function() end } end }
end

-- Faux élément d'UI : enfants par nom, FindFirstChild récursif.
local function fake(name, classes, kids)
	local e = { Name = name, Visible = true, Text = "", Activated = signal(), __kids = kids or {} }
	function e:IsA(c) return classes[c] == true or c == "Instance" end
	function e:GetAttribute() return nil end
	function e:GetDescendants()
		local list = {}
		local function walk(x) for _, k in x.__kids do table.insert(list, k) walk(k) end end
		walk(self)
		return list
	end
	function e:FindFirstChild(child, recursive)
		for _, k in self.__kids do
			if k.Name == child then return k end
		end
		if recursive then
			for _, k in self.__kids do
				local f = k:FindFirstChild(child, true)
				if f then return f end
			end
		end
		return nil
	end
	function e:GetPropertyChangedSignal() return signal() end
	return e
end

local function world(gameId, edit)
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0 }
	SOURCES["client/Controllers/RobuxShopController.luau"] = "local S = ... return S"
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
	node("client/Controllers/ZoneGateController")
	local shared = node("shared")
	local state = { zone = 0, attrs = {}, bought = nil, created = {}, unavailable = nil }
	-- Faux HUD : SpeedBoostButton (Label, LabelShadow, Price.Amount), SleepButton, InvisibleButton.
	local label = fake("Label", { TextLabel = true })
	local shadow = fake("LabelShadow", { TextLabel = true })
	local amount = fake("Amount", { TextLabel = true })
	local speed = fake("SpeedBoostButton", { GuiButton = true, GuiObject = true }, { label, shadow, fake("Price", { Frame = true }, { amount }) })
	local sleep = fake("SleepButton", { GuiButton = true, GuiObject = true })
	local invisible = fake("InvisibleButton", { GuiButton = true, GuiObject = true })
	local gui = fake("UI_HUD", { ScreenGui = true }, { speed, sleep, invisible })
	local playerGui = { ChildAdded = signal() }
	function playerGui:FindFirstChild(name) return if name == "UI_HUD" then gui else nil end
	local player = { UserId = 1 }
	function player:GetAttribute(n) return state.attrs[n] end
	function player:GetAttributeChangedSignal() return signal() end
	function player:WaitForChild() return playerGui end
	function player:FindFirstChildOfClass() return playerGui end
	-- Plot et tapis du joueur (ancre du billboard quand il existe).
	local plot = { GetAttribute = function(_, n) return if n == "OwnerUserId" then 1 else nil end }
	local usePoint = { IsA = function(_, c) return c == "Attachment" end }
	local machine = { IsDescendantOf = function() return true end, FindFirstChild = function(_, n) return if n == "UsePoint" then usePoint else nil end }
	local services = {
		ReplicatedStorage = { WaitForChild = function(_, name) assert(name == "Shared", name) return shared end },
		Players = { LocalPlayer = player },
		RunService = { Heartbeat = signal(), IsStudio = function() return false end },
		Workspace = { GetServerTimeNow = function() return 1000 end, GetAttribute = function() return nil end },
		CollectionService = { GetTagged = function(_, tag) return if tag == "PlayerPlot" then { plot } elseif tag == "Treadmill" then { machine } else {} end },
	}
	function fakeGame:GetService(name)
		return services[name] or setmetatable({}, { __index = function() return function() return false end end })
	end
	local fakeInstance = { new = function(class)
		table.insert(state.created, class)
		local t = { ClassName = class, Activated = signal(), __kids = {} }
		function t:FindFirstChild() return nil end
		function t:IsA() return false end
		function t:SetAttribute() end
		function t:Destroy() end
		return t
	end }
	local cache = {}
	local function req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		local src
		if path == "client/Controllers/ZoneGateController" then
			src = "return { GetZone = function() return ZONE() end }"
		elseif path == "client/Controllers/RobuxShopController" then
			src = "return { TiersApi = function() return { price = function() return 19 end, buy = function(k) BOUGHT(k) end, unavailable = function() return UNAVAILABLE() end } end }"
		else
			src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		end
		if edit then src = edit(path, src) end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({
			script = n, game = fakeGame, Instance = fakeInstance,
			ZONE = function() return state.zone end,
			BOUGHT = function(k) state.bought = k end,
			UNAVAILABLE = function() return state.unavailable end,
			task = { spawn = function(f) pcall(f) end, wait = function() error("fin") end },
		}, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	local hud = req(node("client/Controllers/HudMenuController"))
	local tier = req(node("client/Controllers/TreadmillTierButtonController"))
	hud.Start()
	return { hud = hud, tier = tier, speed = speed, sleep = sleep, invisible = invisible, label = label, shadow = shadow, amount = amount, state = state, mon = req(shared.Config.Monetization), balance = req(shared.Config.Balance), tiers = req(shared.Config.Monetization).TrainingTiers }
end

local function edits(opts)
	return function(path, src)
		if path == "shared/Config/Features" then
			local function sub(p, r)
				local out, n = string.gsub(src, p, r)
				assert(n == 1, p .. " introuvable")
				src = out
			end
			-- DEV publié : achats coupés (Features.DevPublishedPurchases, Id 0) ; le banc suppose les achats ouverts.
			sub("\n\tDevPublishedPurchases = %a+,", "\n\tDevPublishedPurchases = true,")
			sub("\n\tOffersUnderDisplay = %a+,", "\n\tOffersUnderDisplay = " .. tostring(opts.on) .. ",")
			sub("\n\tOffersUnderDisplayDev = %a+,", "\n\tOffersUnderDisplayDev = " .. tostring(opts.on) .. ",")
			if opts.noTier then
				sub("\n\tTreadmillTierButton = %a+,", "\n\tTreadmillTierButton = false,")
				sub("\n\tTreadmillTierButtonDev = %a+,", "\n\tTreadmillTierButtonDev = false,")
			end
		end
		return src
	end
end

-- Un monde du jeu DEV (échelle Speed allumée) : joueur connu de Roblox pour tous les paliers, sans pass.
local function newWorld(opts)
	local probe = world(0)
	local w = world(probe.balance.Profiles.DevGameId, edits(opts))
	for _, step in w.tiers.Ladder do w.state.attrs["PassKnown" .. step.Key] = true end
	return w
end

local function runTierLoop(w) -- une passe du billboard
	w.tier.Start()
end

do
	local w = newWorld({ on = true })
	check(w.tiers.Enabled == true, "DEV : échelle Speed allumée (précondition)")
	check(w.tier.OffersUnderDisplay() == true, "interrupteur allumé lu par TreadmillTierButtonController")
	-- Hors du tapis : aucun bouton de gamepass, nulle part
	for _, zone in { 0, 1, 3 } do
		w.state.zone = zone; w.hud.Refresh()
		check(w.speed.Visible == false, "allumé, hors du tapis, zone " .. zone .. " : SpeedBoostButton caché")
	end
	-- Sur le tapis : ×2 sous Display
	w.state.zone = 0
	w.state.attrs.TrainingMachine = "Treadmill"; w.hud.Refresh()
	check(w.speed.Visible == true, "allumé, sur le tapis : SpeedBoostButton montré")
	check(w.label.Text == "×2 SPEED" and w.shadow.Text == "×2 SPEED", "textes « ×2 SPEED »")
	check(w.amount.Text == "19", "prix lu chez Roblox (19) écrit dans Price.Amount")
	-- Billboard : jamais créé
	runTierLoop(w)
	local made = false
	for _, c in w.state.created do if c == "BillboardGui" then made = true end end
	check(made == false, "allumé, sur le tapis : aucun BillboardGui créé sous le panneau")
	-- Achat : le palier proposé
	w.hud.Refresh()
	w.state.bought = nil
	-- le clic passe par Motion, absent du banc : on appelle l'achat du contrôleur comme le clic
	w.tier.BuyOffer("DoubleSpeed")
	check(w.state.bought == "DoubleSpeed", "achat du palier proposé (DoubleSpeed)")
	w.state.bought = nil
	w.tier.BuyOffer(w.tiers.Ladder[2].Key)
	check(w.state.bought == nil, "achat refusé pour un palier qui n'est pas l'offre")
	-- Palier suivant une fois ×2 possédé
	w.state.attrs["Pass" .. w.tiers.Ladder[1].Key] = true; w.hud.Refresh()
	check(w.speed.Visible == true and w.label.Text == "×4 SPEED", "×2 possédé : l'offre devient ×4 SPEED")
	-- Retour hors du tapis
	w.state.attrs.TrainingMachine = nil; w.hud.Refresh()
	check(w.speed.Visible == false, "quitte le tapis : caché")
	-- Tuto : aucune offre
	w.state.attrs.TrainingMachine = "Treadmill"; w.state.attrs.TutorialStep = 3; w.hud.Refresh()
	check(w.speed.Visible == false, "tuto en cours : aucune offre (TutorialNoPaidOffers)")
	w.state.attrs.TutorialStep = 0; w.hud.Refresh()
	check(w.speed.Visible == true, "tuto fini : l'offre revient")
	-- Achats fermés
	w.state.unavailable = "Soon"; w.hud.Refresh()
	check(w.speed.Visible == false, "achats fermés : pas d'offre")
	w.state.unavailable = nil
	-- ×64 possédé : plus rien
	for _, step in w.tiers.Ladder do w.state.attrs["Pass" .. step.Key] = true end
	w.hud.Refresh()
	check(w.speed.Visible == false, "dernier palier possédé : plus d'offre")
end

do -- zZz et Invisible : règle du couloir, indépendante de l'offre du tapis
	local w = newWorld({ on = true })
	w.state.zone = 0; w.hud.Refresh()
	check(w.sleep.Visible == false and w.speed.Visible == false, "allumé, zone safe : ni zZz ni ×N")
	w.state.zone = 2; w.hud.Refresh()
	check(w.speed.Visible == false, "allumé, couloir : pas de ×N SPEED")
end

do -- Coupé : comme avant (billboard, bouton partout)
	local w = newWorld({ on = false })
	w.state.zone = 0; w.hud.Refresh()
	local before = w.speed.Visible
	check(before == true, "coupé, hors du tapis : SpeedBoostButton montré comme avant")
	w.state.attrs.TrainingMachine = "Treadmill"; w.hud.Refresh()
	check(w.speed.Visible == true and w.label.Text == "", "coupé, sur le tapis : bouton inchangé (textes de Clément)")
	runTierLoop(w)
	local made = false
	for _, c in w.state.created do if c == "BillboardGui" then made = true end end
	check(made == true, "coupé, sur le tapis : le billboard est créé comme avant")
end

do -- Échelle ou bouton de palier coupé : le gamepass seul, sur le tapis seulement
	local w = newWorld({ on = true, noTier = true })
	w.state.zone = 0; w.hud.Refresh()
	check(w.speed.Visible == false, "allumé, bouton du palier coupé, hors tapis : caché")
	w.state.attrs.TrainingMachine = "Treadmill"; w.hud.Refresh()
	check(w.speed.Visible == true, "allumé, bouton du palier coupé, sur le tapis : le pass seul")
end

print(string.format("banc hudoffres : %d vérification(s), %d échec(s)", checks, fails))
