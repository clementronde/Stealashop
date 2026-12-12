-- Banc firstheist (Cantin, 12/12), partie TelemetryService : ToolBought et GetPlaySeconds. Faux Roblox minimal (celui du
-- banc a598, telem.luau) : vrais TelemetryService, Config/Telemetry, Config/Features, Config/DeepFreeze ; le reste
-- bouchonné. os.time piloté par le banc (TIME). DEV = true : ProductIds.IsDev vrai (ToolBoughtEventDev) ; false : coupé
-- (X remis à false par coupe.sh dans l'arbre testé).
-- SOURCES[...] est rempli par telem.sh avant ce fichier.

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

local TIME = 1000000
local fakeOs = setmetatable({ clock = function() return 0 end, time = function() return TIME end }, { __index = os })
local fakeTask = {
	wait = function() return coroutine.yield() end,
	spawn = function(f, ...)
		local co = coroutine.create(f)
		coroutine.resume(co, ...)
		return co
	end,
	defer = function(f, ...) f(...) end,
	delay = function() end,
}
local function fakeWarn(...) end

local function world(dev)
	local W = { custom = {}, economy = {}, profiles = {} }
	local Workspace = node("Workspace")
	local services = {
		AnalyticsService = {
			LogCustomEvent = function(_self, player, name, value, fields)
				table.insert(W.custom, { player = player, name = name, value = value, fields = fields or {} })
			end,
			LogEconomyEvent = function(_self, player, flow, currency, amount, balance, transaction, sku, fields)
				table.insert(W.economy, { player = player, amount = amount, sku = sku, fields = fields or {} })
			end,
		},
		CollectionService = { GetTagged = function() return {} end },
		Players = { GetPlayers = function() return {} end, PlayerRemoving = signal() },
		RunService = { IsStudio = function() return false end },
		Workspace = Workspace,
	}
	local game = { GetService = function(_self, name) return services[name] end }
	local RS = node("ReplicatedStorage")
	services.ReplicatedStorage = RS
	local Shared = node("Shared", RS)
	local Config = node("Config", Shared)
	local Types = node("Types", Shared)
	local NetF = node("Net", Shared)
	local Services = node("Services")
	local function src(parent, name, path)
		return node(name, parent, { _class = "ModuleScript", _source = SOURCES[path], _path = path })
	end
	local function stub(parent, name, value)
		return node(name, parent, { _class = "ModuleScript", _stub = value })
	end
	src(Config, "DeepFreeze", "shared/Config/DeepFreeze.luau")
	src(Config, "Features", "shared/Config/Features.luau")
	src(Config, "Telemetry", "shared/Config/Telemetry.luau")
	stub(Config, "ProductIds", { IsDev = dev })
	stub(Config, "Cosmetics", { ById = {} })
	stub(Config, "Items", { ById = {} })
	stub(Config, "Tools", { List = {} })
	stub(Config, "Tutorial", { FunnelSteps = {} })
	stub(Config, "Upgrades", { List = {} })
	stub(Types, "Carry", {})
	stub(Types, "Profile", {})
	stub(NetF, "Net", { OnViolation = function() end })
	W.loaded = signal()
	W.purchase = signal()
	local function on(sig)
		return function(fn) sig:Connect(fn) return function() end end
	end
	local nop = function() return function() end end
	stub(Services, "BatService", { OnHit = nop })
	stub(Services, "CarryService", { OnCarryEnded = nop, OnCarryStarted = nop })
	stub(Services, "DataService", {
		Get = function(player) return W.profiles[player] end,
		OnProfileLoaded = on(W.loaded),
		OnProfileReleasing = nop,
	})
	stub(Services, "DisplayService", { OnCashOut = nop })
	stub(Services, "GuardService", { OnCatch = nop, IsInSafeZone = function() return false end })
	stub(Services, "NightCycleService", { GetPhase = function() return "Day" end })
	stub(Services, "PvPService", { OnTheftEnded = nop })
	stub(Services, "ShopService", { OnPurchase = on(W.purchase) })
	stub(Services, "WindowService", { OnHit = nop, OnBroken = nop })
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
	W.join = function(player, data)
		W.profiles[player] = data
		W.loaded:Fire(player)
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
	return W
end

local function fieldsText(e)
	if e == nil then
		return "nil"
	end
	return `{tostring(e.fields.CustomField01)} | {tostring(e.fields.CustomField02)} | {tostring(e.fields.CustomField03)} = {tostring(e.value)}`
end

local function profile(played, rebirths, zones)
	return { Cash = 500, Items = {}, Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = played }, Rebirths = rebirths, ZonesReached = zones }
end

-- Allumé (jeu DEV) -----------------------------------------------------------------------------------------------
do
	local W = world(true)
	check(W.Features.ToolBoughtEventDev == true, "ToolBoughtEventDev allumé")
	local ada = { Name = "Ada", UserId = 1 }
	W.join(ada, profile(3600, nil, { ["1"] = 10, ["2"] = 200, ["3"] = 900 }))
	TIME += 125
	check(W.TelemetryService.GetPlaySeconds(ada) == 3725, `GetPlaySeconds = passé + session (3725 : {tostring(W.TelemetryService.GetPlaySeconds(ada))})`)
	check(W.TelemetryService.GetPlaySeconds({ Name = "X", UserId = 9 }) == nil, "GetPlaySeconds sans profil : nil")
	W.purchase:Fire(ada, "Tool", "Bat", 250, nil)
	local list = W.events("ToolBought", ada)
	local e = list[1]
	check(#list == 1 and e.value == 3725 and e.fields.CustomField01 == "Tool - Bat" and e.fields.CustomField02 == "Zone - 3" and e.fields.CustomField03 == "Rebirths - 0", `outil : temps de jeu, outil, zone la plus haute, renaissances ({fieldsText(e)})`)
	local eco = W.economy[#W.economy]
	check(eco and eco.sku == "Bat" and eco.amount == 250, "la dépense d'économie Tool garde le prix (SKU Bat)")
	W.purchase:Fire(ada, "Upgrade", "Treadmill", 100, 2)
	W.purchase:Fire(ada, "Aura", "Spark", 100, nil)
	check(#W.events("ToolBought", ada) == 1, "amélioration, aura : pas de ToolBought")
	local bob = { Name = "Bob", UserId = 2 }
	W.join(bob, profile(0, 2, nil))
	TIME += 30
	W.purchase:Fire(bob, "Tool", "Wrench", 50, nil)
	e = W.events("ToolBought", bob)[1]
	check(e and e.value == 30 and e.fields.CustomField02 == "Zone - 0" and e.fields.CustomField03 == "Rebirths - 2", `jamais entré dans le couloir : Zone - 0, 2 renaissances ({fieldsText(e)})`)
	local cy = { Name = "Cy", UserId = 3 }
	W.purchase:Fire(cy, "Tool", "Bat", 250, nil)
	check(#W.events("ToolBought", cy) == 0, "profil pas chargé : rien")
end

-- Coupé (PROD avec X = false) ---------------------------------------------------------------------------------
do
	local W = world(false)
	local ada = { Name = "Ada", UserId = 1 }
	W.join(ada, profile(100, nil, nil))
	W.purchase:Fire(ada, "Tool", "Bat", 250, nil)
	check(W.Features.ToolBoughtEvent ~= true, "ToolBoughtEvent coupé dans l'arbre testé")
	check(#W.events("ToolBought") == 0 and #W.economy == 1, "coupé : aucun ToolBought, la dépense d'économie comme avant")
end

print(`scénario firstheist-telem : {checks} vérification(s), {fails} échec(s)`)
