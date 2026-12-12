-- Banc l811 (L-811, Clément 12/12, fiche ANA-001) : départ du joueur, vrais TelemetryService, Telemetry/Quit,
-- Config/Telemetry, Config/Features, Config/DeepFreeze sur un faux Roblox minimal (celui du banc firstheist, telem.luau) ;
-- le reste bouchonné. os.time (TIME) et os.clock (CLOCK) pilotés par le banc. Le relevé (Quit.Tick) est appelé à la main.
-- PASS = "on" : jeu DEV (ProductIds.IsDev vrai, QuitAnalyticsDev) ; "off" : interrupteur coupé (IsDev faux, et
-- QuitAnalytics remis à false dans la source si l'arbre l'allume en PROD).
-- SOURCES[...] et PASS sont posés par run.sh avant ce fichier.

local checks, fails = 0, 0
local function check(cond: any, label: string)
	checks += 1
	if not cond then
		fails += 1
		print("ÉCHEC " .. label)
	elseif VERBOSE then
		print("ok " .. label)
	end
end

local function signal()
	local s = { fns = {} }
	function s:Connect(fn)
		table.insert(self.fns, fn)
		return { Disconnect = function() end }
	end
	function s:Fire(...)
		for _, fn in self.fns do
			fn(...)
		end
	end
	return s
end

local NodeMethods = {}
local NodeMT = {
	__index = function(t, k)
		local c = rawget(t, "_children")[k]
		if c ~= nil then
			return c
		end
		return NodeMethods[k]
	end,
}
local function node(name, parent, extra)
	local n = { Name = name, Parent = parent, _children = {}, _class = "Folder", _attrs = {} }
	if extra then
		for k, v in extra do
			n[k] = v
		end
	end
	setmetatable(n, NodeMT)
	if parent then
		rawget(parent, "_children")[name] = n
	end
	return n
end
function NodeMethods:FindFirstChild(name)
	return rawget(self, "_children")[name]
end
function NodeMethods:IsA(class)
	return rawget(self, "_class") == class
end
function NodeMethods:GetAttribute(name)
	return rawget(self, "_attrs")[name]
end

local function enumItem(name)
	return { Name = name }
end
Enum = {
	AnalyticsCustomFieldKeys = { CustomField01 = enumItem("CustomField01"), CustomField02 = enumItem("CustomField02"), CustomField03 = enumItem("CustomField03") },
	AnalyticsEconomyFlowType = { Source = enumItem("Source"), Sink = enumItem("Sink") },
	AnalyticsEconomyTransactionType = {
		GetEnumItems = function()
			return { enumItem("IAP"), enumItem("Shop"), enumItem("Gameplay"), enumItem("TimedReward"), enumItem("Onboarding") }
		end,
	},
}

local DAY = 86400
local TIME = 20000 * DAY + 3600 -- 01:00 UTC
local CLOCK = 1000
local fakeOs = setmetatable({ clock = function() return CLOCK end, time = function() return TIME end }, { __index = os })
local fakeTask = {
	wait = function() return coroutine.yield() end,
	spawn = function(f, ...)
		local co = coroutine.create(f)
		local ok, err = coroutine.resume(co, ...)
		if not ok then
			error(err)
		end
		return co
	end,
	defer = function(f, ...) f(...) end,
	delay = function() end,
}
local warnings = {}
local function fakeWarn(...)
	table.insert(warnings, table.concat({ ... }, " "))
end

local STEPS = {
	{ Index = 1, Id = "ArriveAtPlot" }, { Index = 2, Id = "HitWindow" }, { Index = 3, Id = "GrabBox" }, { Index = 4, Id = "PlaceBox" },
	{ Index = 5, Id = "DisplayItem" }, { Index = 6, Id = "Train" },
}

local function world(dev, featuresSource)
	local W = { custom = {}, economy = {}, profiles = {}, created = {}, players = {}, tutorialCalls = {} }
	local Workspace = node("Workspace")
	local PlayersSvc = { PlayerRemoving = signal(), PlayerAdded = signal() }
	function PlayersSvc:GetPlayers()
		local out = {}
		for _, p in W.players do
			table.insert(out, p)
		end
		return out
	end
	function PlayersSvc:GetPlayerByUserId(id)
		for _, p in W.players do
			if p.UserId == id then
				return p
			end
		end
		return nil
	end
	W.PlayersSvc = PlayersSvc
	W.market = { PromptProductPurchaseFinished = signal(), PromptGamePassPurchaseFinished = signal() }
	local services = {
		AnalyticsService = {
			LogCustomEvent = function(_self, player, name, value, fields)
				table.insert(W.custom, { player = player, name = name, value = value, fields = fields or {} })
			end,
			LogEconomyEvent = function(_self, player, flow, currency, amount, balance, transaction, sku, fields)
				table.insert(W.economy, { player = player, amount = amount, sku = sku })
			end,
		},
		CollectionService = { GetTagged = function() return {} end },
		Players = PlayersSvc,
		RunService = { IsStudio = function() return false end },
		Workspace = Workspace,
		MarketplaceService = W.market,
	}
	local game = {
		GetService = function(_self, name) return services[name] end,
		BindToClose = function(_self, fn) W.closeFn = fn end,
	}
	local RS = node("ReplicatedStorage")
	services.ReplicatedStorage = RS
	local Shared = node("Shared", RS)
	local Config = node("Config", Shared)
	local Types = node("Types", Shared)
	local NetF = node("Net", Shared)
	local Server = node("Server")
	local Services = node("Services", Server)
	local function src(parent, name, path, code)
		return node(name, parent, { _class = "ModuleScript", _source = code or SOURCES[path], _path = path })
	end
	local function stub(parent, name, value)
		return node(name, parent, { _class = "ModuleScript", _stub = value })
	end
	src(Config, "DeepFreeze", "shared/Config/DeepFreeze.luau")
	src(Config, "Features", "shared/Config/Features.luau", featuresSource)
	src(Config, "Telemetry", "shared/Config/Telemetry.luau")
	stub(Config, "ProductIds", { IsDev = dev })
	stub(Config, "Cosmetics", { ById = {} })
	stub(Config, "Items", { ById = { Noodles = { Rarity = "Rare", Zone = 1 }, Crown = { Rarity = "Legendary", Zone = 3, StoreId = "STORE_Z3_Bijoux" } } })
	stub(Config, "Tools", { List = {} })
	stub(Config, "Tutorial", { FunnelSteps = {}, Steps = STEPS })
	stub(Config, "Upgrades", { List = {} })
	-- $/s de FirstUnbox : Formulas.ItemIncome × Mutations.IncomeMultiplier, arrondi (comme CarryService)
	stub(Config, "Formulas", {
		ItemIncome = function(id) return if id == "Noodles" then 30 else 1000 end,
		RoundIncome = function(v) return math.floor(v + 0.5) end,
	})
	stub(Config, "Mutations", { IncomeMultiplier = function(m, _w) return if m == "Gold" then 2 else 1 end })
	stub(Types, "Carry", {})
	stub(Types, "Profile", {})
	W.funnelStep = signal()
	stub(NetF, "Net", { OnViolation = function() end, Server = { FunnelStep = W.funnelStep } })
	W.loaded = signal()
	W.releasing = signal()
	W.purchase = signal()
	W.carryStarted = signal()
	W.carryEnded = signal()
	W.catch = signal()
	W.theft = signal()
	W.cashOut = signal()
	W.hit = signal()
	W.broken = signal()
	W.stowed = signal()
	local function on(sig)
		return function(fn) sig:Connect(fn) return function() end end
	end
	local nop = function() return function() end end
	stub(Services, "BatService", { OnHit = nop })
	stub(Services, "CarryService", { OnCarryEnded = on(W.carryEnded), OnCarryStarted = on(W.carryStarted) })
	stub(Services, "DataService", {
		Get = function(player) return W.profiles[player] end,
		OnProfileLoaded = on(W.loaded),
		OnProfileReleasing = on(W.releasing),
		CreatedAt = function(player) return W.created[player] end,
	})
	stub(Services, "DisplayService", { OnCashOut = on(W.cashOut) })
	W.phase = "Day"
	stub(Services, "GuardService", { OnCatch = on(W.catch), IsInSafeZone = function() return false end })
	stub(Services, "NightCycleService", { GetPhase = function() return W.phase end })
	stub(Services, "PvPService", { OnTheftEnded = on(W.theft) })
	stub(Services, "ShopService", { OnPurchase = on(W.purchase) })
	stub(Services, "WindowService", { OnHit = on(W.hit), OnBroken = on(W.broken) })
	stub(Services, "UnboxService", { OnItemStowed = on(W.stowed) })
	W.tutorialStub = {
		OnStepChanged = function(player, step, outcome)
			table.insert(W.tutorialCalls, { player = player, step = step, outcome = outcome })
		end,
	}
	stub(Services, "TutorialService", W.tutorialStub)
	local TelemetryFolder = node("Telemetry", Services)
	local quitNode = src(TelemetryFolder, "Quit", "server/Services/Telemetry/Quit.luau")
	local ts = src(Services, "TelemetryService", "server/Services/TelemetryService.luau")
	local cache = {}
	local function req(m)
		if cache[m] ~= nil then
			return cache[m]
		end
		local value
		if rawget(m, "_stub") ~= nil then
			value = rawget(m, "_stub")
		else
			local code = rawget(m, "_source")
			assert(code, "source absente : " .. tostring(rawget(m, "_path")))
			local fn, err = loadstring("local script, game, require, task, warn, os = ... " .. code, rawget(m, "_path"))
			assert(fn, err)
			value = fn(m, game, req, fakeTask, fakeWarn, fakeOs)
		end
		cache[m] = value
		return value
	end
	W.Telemetry = req(Config.Telemetry)
	W.Features = req(Config.Features)
	W.TelemetryService = req(ts)
	W.TelemetryService.Init()
	W.Quit = req(quitNode)
	W.player = function(name, id)
		local p = { Name = name, UserId = id, _attrs = {}, CharacterAdded = signal(), Parent = PlayersSvc }
		function p:GetAttribute(k) return self._attrs[k] end
		W.players[id] = p
		W.PlayersSvc.PlayerAdded:Fire(p)
		return p
	end
	W.join = function(player, data, created)
		W.profiles[player] = data
		W.created[player] = created
		W.loaded:Fire(player)
	end
	-- Départ comme DataService puis Players : OnProfileReleasing (profil encore là), puis PlayerRemoving.
	W.leave = function(player)
		W.releasing:Fire(player)
		W.profiles[player] = nil
		W.PlayersSvc.PlayerRemoving:Fire(player)
		W.players[player.UserId] = nil
	end
	W.events = function(name, player)
		local out = {}
		for _, e in W.custom do
			if e.name == name and (player == nil or e.player == player) then
				table.insert(out, e)
			end
		end
		return out
	end
	W.last = function(name, player)
		local list = W.events(name, player)
		return list[#list]
	end
	return W
end

local function text(e)
	if e == nil then
		return "nil"
	end
	return `{tostring(e.fields.CustomField01)} | {tostring(e.fields.CustomField02)} | {tostring(e.fields.CustomField03)} = {tostring(e.value)}`
end

-- Champs et valeur attendus (nil : pas vérifié).
local function has(e, a, b, c, value)
	return e ~= nil
		and (a == nil or e.fields.CustomField01 == a)
		and (b == nil or e.fields.CustomField02 == b)
		and (c == nil or e.fields.CustomField03 == c)
		and (value == nil or e.value == value)
end

local function newProfile()
	return { Cash = 0, Items = {}, Display = {}, Index = {}, Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 } }
end

-- Profil d'avant L-811 : aucun des champs LastLeaveAt, LastMoment, LastPhase, FirstUnboxAt.
local function oldProfile()
	return {
		Cash = 9000,
		Items = { u1 = { Id = "Crown" } },
		Display = { ["1"] = "u1" },
		Index = { Crown = TIME - 40 * DAY },
		Lifetime = { Heists = 12, Steals = 1, Defenses = 0, PlaySeconds = 50000 },
	}
end

local QUIT_NAMES = { "SessionEnd", "QuitAfter", "TutorialStepTime", "FirstUnbox", "ReturnVisit", "SessionPulse" }

local function quitCount(W)
	local n = 0
	for _, name in QUIT_NAMES do
		n += #W.events(name)
	end
	return n
end

local featuresOff = string.gsub(SOURCES["shared/Config/Features.luau"], "\n\tQuitAnalytics = true,", "\n\tQuitAnalytics = false,")

if PASS == "on" then
	local W = world(true, nil)
	local Q = W.Quit
	local cfg = W.Telemetry.Quit
	check(W.Features.QuitAnalyticsDev == true, "QuitAnalyticsDev allumé dans l'arbre")
	check(type(Q) == "table" and type(Q.Leave) == "function", "Telemetry/Quit chargé par TelemetryService")
	for _, name in QUIT_NAMES do
		check(W.Telemetry.Events[name] == name, `Config/Telemetry.Events.{name}`)
	end
	check(cfg.PulseInterval == 30 and cfg.MomentWindow == 300 and cfg.IdleAfter == 60, "réglages V0 : battement 30 s, fenêtre 300 s, inactif 60 s")
	-- Limite de Roblox : 8 000 combinaisons par événement (SessionEnd : actions × phases × cohortes).
	local combos = #cfg.Actions * (14 + 3) * 6
	check(#cfg.Actions == 20 and combos < 8000, `SessionEnd : {combos} combinaisons au plus (< 8 000)`)
	check(W.tutorialStub.OnStepChanged ~= nil and #W.tutorialCalls == 0, "accroche TutorialService.OnStepChanged posée")
	check(type(W.closeFn) == "function", "BindToClose branché")

	-- Nouveau joueur : tuto, premier objet, premier braquage, départ juste après ----------------------------------
	local ada = W.player("Ada", 1)
	local adaData = newProfile()
	W.join(ada, adaData, TIME)
	check(adaData.FirstUnboxAt == 0, `profil neuf : FirstUnboxAt = 0 ({tostring(adaData.FirstUnboxAt)})`)
	check(#W.events("ReturnVisit") == 0, "profil neuf : pas de ReturnVisit")
	W.tutorialStub.OnStepChanged(ada, 1, "Start")
	check(#W.tutorialCalls == 1, "l'accroche d'avant est encore appelée")
	CLOCK += 8
	W.tutorialStub.OnStepChanged(ada, 2, "Forward")
	local e = W.last("TutorialStepTime", ada)
	check(has(e, "Step - 1_ArriveAtPlot", "Outcome - Done", nil, 8) and e.fields.CustomField03 == nil,`étape 1 finie en 8 s ({text(e)})`)
	CLOCK += 5
	W.tutorialStub.OnStepChanged(ada, 3, "Forward")
	CLOCK += 4
	W.tutorialStub.OnStepChanged(ada, 2, "Back") -- rattrapé : retour du braquage
	CLOCK += 3
	W.tutorialStub.OnStepChanged(ada, 3, "Forward")
	check(#W.events("TutorialStepTime", ada) == 2, "retour en arrière puis reprise : aucun envoi en double")
	-- Premier objet sorti d'un colis (CarryService.OnCarryStarted, NPCItem)
	CLOCK += 6
	local payload = { Kind = "NPCItem", ItemId = "Noodles", Rarity = "Rare", Zone = 1, StoreId = "STORE_Z1_Superette", Mutation = "Gold" }
	W.carryStarted:Fire(ada, payload)
	e = W.last("FirstUnbox", ada)
	check(has(e, "Rarity - Rare", "Zone - 1", "Tutorial - Yes", 60), `FirstUnbox : $/s avec mutation, rareté, zone, tuto ({text(e)})`)
	check(adaData.FirstUnboxAt == TIME, "FirstUnboxAt = heure de l'envoi")
	W.tutorialStub.OnStepChanged(ada, 4, "Forward")
	e = W.last("TutorialStepTime", ada)
	check(has(e, "Step - 3_GrabBox", "Outcome - Done", nil, 13), `étape 3 comptée depuis sa 1re entrée (13 s, retour compris) ({text(e)})`)
	W.carryEnded:Fire(ada, payload, "Dropped", "Caught")
	W.carryStarted:Fire(ada, payload)
	check(#W.events("FirstUnbox", ada) == 1, "un 2e objet : pas de 2e FirstUnbox")
	-- Battement
	W.Quit.Tick()
	check(#W.events("SessionPulse", ada) == 0, "battement : rien avant 30 s")
	CLOCK += 10 -- 36 s depuis le chargement
	W.Quit.Tick()
	e = W.last("SessionPulse", ada)
	check(has(e, "LastAction - Carry", "Phase - Tuto4", "Cohort - New", 36), `battement : durée, dernière action, phase, cohorte ({text(e)})`)
	-- Rangé à l'entrée de la zone safe : 1er braquage du profil (UnboxService a compté Heists = 1)
	adaData.Lifetime.Heists = 1
	W.carryEnded:Fire(ada, payload, "Consumed", "Secured")
	W.stowed:Fire(ada, "uidA", "Noodles", "STORE_Z1_Superette")
	W.tutorialStub.OnStepChanged(ada, 5, "Skip")
	e = W.last("TutorialStepTime", ada)
	check(has(e, "Step - 4_PlaceBox", "Outcome - Skipped"), `étape passée : Skipped ({text(e)})`)
	CLOCK += 20
	W.leave(ada)
	e = W.last("SessionEnd", ada)
	check(has(e, "LastAction - Secured", "Phase - Tuto5", "Cohort - New", 56), `SessionEnd ({text(e)})`)
	e = W.last("QuitAfter", ada)
	check(has(e, "Moment - FirstSecured", "Rarity - Rare", "Cohort - New", 20), `QuitAfter juste après le 1er braquage ({text(e)})`)
	e = W.last("TutorialStepTime", ada)
	check(has(e, "Step - 5_DisplayItem", "Outcome - Left", nil, 20), `étape en cours au départ : Left ({text(e)})`)
	check(adaData.LastLeaveAt == TIME and adaData.LastMoment == "FirstSecured" and adaData.LastPhase == "Tuto5", `profil écrit au départ ({tostring(adaData.LastLeaveAt)}, {tostring(adaData.LastMoment)}, {tostring(adaData.LastPhase)})`)
	check(#W.events("SessionEnd", ada) == 1 and #W.events("QuitAfter", ada) == 1, "un seul SessionEnd et un seul QuitAfter (OnProfileReleasing puis PlayerRemoving)")

	-- Retour le lendemain (26 h plus tard) ---------------------------------------------------------------------
	TIME += 26 * 3600
	CLOCK += 500
	local ada2 = W.player("Ada", 1)
	W.join(ada2, adaData, TIME - 26 * 3600)
	e = W.last("ReturnVisit", ada2)
	check(has(e, "LastMoment - FirstSecured", "Gap - D1", "PrevPhase - Tuto5", 26), `ReturnVisit ({text(e)})`)
	W.carryStarted:Fire(ada2, payload)
	check(#W.events("FirstUnbox") == 1, "FirstUnbox jamais renvoyé à la session suivante")
	W.carryEnded:Fire(ada2, payload, "Consumed", "Secured")
	W.TelemetryService.LogEvent(ada2, "Rebirth", { "Level - 1" }, 10)
	CLOCK += 5
	W.leave(ada2)
	e = W.last("SessionEnd", ada2)
	check(has(e, "LastAction - Rebirth", "Phase - PostTuto", "Cohort - D1", 5), `revenu le lendemain : cohorte D1, action Rebirth ({text(e)})`)

	-- Ancien profil sans les champs : chargé sans erreur, jamais de FirstUnbox ni de ReturnVisit --------------------
	local bob = W.player("Bob", 2)
	local bobData = oldProfile()
	local okJoin, errJoin = pcall(W.join, bob, bobData, TIME - 30 * DAY)
	check(okJoin, `ancien profil chargé sans erreur ({tostring(errJoin)})`)
	check(bobData.FirstUnboxAt == -1 and bobData.LastLeaveAt == nil, "ancien profil : FirstUnboxAt = -1, rien d'autre écrit au chargement")
	check(#W.events("ReturnVisit", bob) == 0, "ancien profil sans LastLeaveAt : pas de ReturnVisit")
	W.carryStarted:Fire(bob, { Kind = "NPCItem", ItemId = "Crown", Rarity = "Legendary", Zone = 3, StoreId = "STORE_Z3_Bijoux" })
	check(#W.events("FirstUnbox", bob) == 0, "ancien profil : pas de FirstUnbox")
	W.carryEnded:Fire(bob, { Kind = "NPCItem", ItemId = "Crown", Rarity = "Legendary", Zone = 3, StoreId = "STORE_Z3_Bijoux" }, "Consumed", "Secured")
	CLOCK += 400 -- moment Carry loin, aucune action depuis
	W.phase = "Night"
	W.leave(bob)
	e = W.last("SessionEnd", bob)
	check(has(e, "LastAction - Idle", "Phase - Night", "Cohort - D8+"), `inactif plus de 60 s, nuit, ancien joueur ({text(e)})`)
	check(#W.events("QuitAfter", bob) == 0, "aucun moment fort dans les 300 s : pas de QuitAfter")
	check(bobData.LastMoment == "None" and bobData.LastPhase == "Night", "profil : LastMoment None, LastPhase Night")
	W.phase = "Day"

	-- Vol subi, puis départ ; voleur ; capture ; portage au départ (Heist) ------------------------------------------
	local cy = W.player("Cy", 3)
	local dee = W.player("Dee", 4)
	W.join(cy, newProfile(), TIME)
	W.join(dee, oldProfile(), TIME - 3 * DAY)
	W.theft:Fire(cy, dee, "Crown", "Stolen", "Deposited")
	CLOCK += 42
	W.leave(dee)
	e = W.last("QuitAfter", dee)
	check(has(e, "Moment - Robbed", "Rarity - Legendary", "Cohort - D2-7", 42), `volé puis parti : QuitAfter Robbed ({text(e)})`)
	e = W.last("SessionEnd", dee)
	check(has(e, "LastAction - Robbed"), `LastAction Robbed ({text(e)})`)
	W.carryStarted:Fire(cy, { Kind = "NPCItem", ItemId = "Crown", Rarity = "Legendary", Zone = 3, StoreId = "STORE_Z3_Bijoux" })
	W.carryEnded:Fire(cy, { Kind = "NPCItem", ItemId = "Crown", Rarity = "Legendary", Zone = 3, StoreId = "STORE_Z3_Bijoux" }, "Failed", "Left") -- CarryService finit le portage au départ avant ou après : Heist gardé
	W.leave(cy)
	e = W.last("SessionEnd", cy)
	check(has(e, "LastAction - Carry", "Phase - Heist", "Cohort - New"), `parti en portant : Phase Heist ({text(e)})`)
	e = W.last("QuitAfter", cy)
	check(has(e, "Moment - FirstUnbox", "Rarity - Legendary"), `QuitAfter FirstUnbox ({text(e)})`)

	-- Actions : vitrine, plaque, boutique, tapis, objet exposé, zone, Robux, mort, capture ---------------------------
	local eve = W.player("Eve", 5)
	local eveData = oldProfile()
	W.join(eve, eveData, TIME - 3 * DAY)
	local function lastActionAfter(fn)
		fn()
		CLOCK += 1
		local list = W.events("SessionPulse", eve)
		local before = #list
		W.Quit.Tick()
		CLOCK += 30
		W.Quit.Tick()
		list = W.events("SessionPulse", eve)
		local pulse = list[#list]
		return if #list > before and pulse then pulse.fields.CustomField01 else "?"
	end
	check(lastActionAfter(function() W.hit:Fire(eve, "w", "NPC", nil, 5) end) == "LastAction - WindowHit", "WindowHit")
	check(lastActionAfter(function() W.broken:Fire({ Kind = "NPC", Breaker = eve }) end) == "LastAction - WindowBroken", "WindowBroken")
	check(lastActionAfter(function() W.cashOut:Fire(eve, 50, "Pad") end) == "LastAction - CashOut", "CashOut")
	check(lastActionAfter(function() W.funnelStep:Fire(eve, "WeaponOpen") end) == "LastAction - ShopOpen", "ShopOpen (remote FunnelStep)")
	check(lastActionAfter(function() W.purchase:Fire(eve, "Tool", "Bat", 100, nil) end) == "LastAction - Purchase", "Purchase")
	check(lastActionAfter(function() eve._attrs.TrainingMachine = "Treadmill" end) == "LastAction - Treadmill", "Treadmill (attribut TrainingMachine relevé)")
	eve._attrs.TrainingMachine = nil
	check(lastActionAfter(function() eveData.Display["2"] = "u9" end) == "LastAction - Display", "Display (objet exposé de plus, relevé)")
	check(lastActionAfter(function() W.Quit.Zone(eve, 2) end) == "LastAction - ZoneEnter", "ZoneEnter")
	check(lastActionAfter(function() W.market.PromptProductPurchaseFinished:Fire(5, 111, false) end) == "LastAction - RobuxPrompt", "RobuxPrompt")
	check(lastActionAfter(function() W.catch:Fire(eve, 2, true, false) end) == "LastAction - Caught", "Caught (nuit, sans objet)")
	local humanoid = { Died = signal() }
	local character = { FindFirstChildOfClass = function() return humanoid end }
	eve.CharacterAdded:Fire(character)
	check(lastActionAfter(function() humanoid.Died:Fire() end) == "LastAction - Died", "Died (Humanoid.Died)")
	CLOCK += 10
	W.leave(eve)
	e = W.last("QuitAfter", eve)
	check(has(e, "Moment - Died", "Rarity - None"), `QuitAfter Died ({text(e)})`)
	-- Toutes les valeurs de LastAction et de Moment envoyées sont dans les listes fermées
	local allClosed = true
	for _, ev in W.custom do
		local f1 = ev.fields.CustomField01
		if ev.name == "SessionEnd" or ev.name == "SessionPulse" then
			local action = string.match(f1 or "", "^LastAction %- (.+)$")
			if not table.find(cfg.Actions, action) then
				allClosed = false
				print("hors liste : " .. tostring(f1))
			end
		elseif ev.name == "QuitAfter" then
			local m = string.match(f1 or "", "^Moment %- (.+)$")
			if not table.find(cfg.Moments, m) then
				allClosed = false
				print("hors liste : " .. tostring(f1))
			end
		end
	end
	check(allClosed, "LastAction et Moment : listes fermées seulement")

	-- Budget : un joueur pendant 5 min = 10 battements ---------------------------------------------------------------
	local fay = W.player("Fay", 6)
	W.join(fay, oldProfile(), TIME - 9 * DAY)
	for _ = 1, 300 do
		CLOCK += 1
		W.Quit.Tick()
	end
	check(#W.events("SessionPulse", fay) == 10, `battement : 10 envois en 5 min ({#W.events("SessionPulse", fay)})`)

	-- Fermeture du serveur (BindToClose) : LastAction Shutdown -------------------------------------------------------
	W.closeFn()
	e = W.last("SessionEnd", fay)
	check(has(e, "LastAction - Shutdown"), `BindToClose : Shutdown ({text(e)})`)
	W.leave(fay)
	check(#W.events("SessionEnd", fay) == 1, "fermeture puis PlayerRemoving : un seul SessionEnd")
end

if PASS == "off" then
	local W = world(false, featuresOff)
	check(W.Features.QuitAnalytics ~= true, "QuitAnalytics coupé dans l'arbre testé")
	local ada = W.player("Ada", 1)
	local adaData = newProfile()
	W.join(ada, adaData, TIME)
	W.tutorialStub.OnStepChanged(ada, 1, "Start")
	CLOCK += 8
	W.tutorialStub.OnStepChanged(ada, 2, "Forward")
	W.carryStarted:Fire(ada, { Kind = "NPCItem", ItemId = "Noodles", Rarity = "Rare", Zone = 1, StoreId = "STORE_Z1_Superette" })
	adaData.Lifetime.Heists = 1
	W.stowed:Fire(ada, "uidA", "Noodles", "STORE_Z1_Superette")
	CLOCK += 40
	W.Quit.Tick()
	W.leave(ada)
	local bob = W.player("Bob", 2)
	local bobData = oldProfile()
	bobData.LastLeaveAt = TIME - DAY -- profil revenu d'une période allumée
	bobData.LastMoment = "Robbed"
	W.join(bob, bobData, TIME - 9 * DAY)
	W.closeFn()
	check(quitCount(W) == 0, `coupé : aucun des 6 événements envoyé ({quitCount(W)})`)
	check(adaData.FirstUnboxAt == nil and adaData.LastLeaveAt == nil and adaData.LastMoment == nil and adaData.LastPhase == nil, "coupé : rien d'écrit dans un profil neuf")
	check(bobData.FirstUnboxAt == nil and bobData.LastLeaveAt == TIME - DAY and bobData.LastMoment == "Robbed", "coupé : ancien profil inchangé")
	check(#W.tutorialCalls == 2, "coupé : l'accroche d'avant du tuto toujours appelée")
end

print(`scénario l811-{PASS} : {checks} vérification(s), {fails} échec(s)`)
