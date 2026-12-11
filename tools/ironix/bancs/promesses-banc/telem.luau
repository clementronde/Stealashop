-- Banc promesses (11/12), partie TelemetryService : HeistEnded. Faux Roblox minimal repris d'a598-banc/telem.luau (vrais
-- TelemetryService, Config/Telemetry, Config/Features, Config/DeepFreeze, Shared/PromiseFixes ; le reste bouchonné).
-- SOURCES[...] est rempli par run.sh avant ce fichier.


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

-- Enum : ce que TelemetryService lit.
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

local CLOCK = 1000
local fakeOs = setmetatable({ clock = function() return CLOCK end }, { __index = os })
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
local warnings = {}
local function fakeWarn(...)
	table.insert(warnings, table.concat({ ... }, " "))
end

local function world(dev)
	local W = { custom = {} }
	local playerRemoving = signal()
	W.playerRemoving = playerRemoving
	local Workspace = node("Workspace")
	W.Workspace = Workspace
	local services = {
		AnalyticsService = {
			LogCustomEvent = function(_self, player, name, value, fields)
				table.insert(W.custom, { player = player, name = name, value = value, fields = fields or {} })
			end,
			LogEconomyEvent = function() end,
		},
		CollectionService = { GetTagged = function() return {} end },
		Players = { GetPlayers = function() return {} end, PlayerRemoving = playerRemoving },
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
	src(Shared, "PromiseFixes", "shared/PromiseFixes.luau") -- promesses : Shared/PromiseFixes (TelemetryService.Promise)
	stub(Config, "ProductIds", { IsDev = dev })
	stub(Config, "Cosmetics", { ById = {} })
	stub(Config, "Items", { ById = {} })
	stub(Config, "Tools", { List = {} })
	stub(Config, "Tutorial", { FunnelSteps = {} })
	stub(Config, "Upgrades", { List = {} })
	stub(Types, "Carry", {})
	stub(Types, "Profile", {})
	stub(NetF, "Net", { OnViolation = function() end })
	W.carryEnded = signal()
	W.catch = signal()
	W.hit = signal()
	local function on(sig)
		return function(fn) sig:Connect(fn) return function() end end
	end
	local nop = function() return function() end end
	stub(Services, "BatService", { OnHit = nop })
	stub(Services, "CarryService", { OnCarryEnded = on(W.carryEnded), OnCarryStarted = nop })
	stub(Services, "DataService", { Get = function() return nil end, OnProfileLoaded = nop, OnProfileReleasing = nop })
	stub(Services, "DisplayService", { OnCashOut = nop })
	stub(Services, "GuardService", { OnCatch = on(W.catch), IsInSafeZone = function() return false end })
	stub(Services, "NightCycleService", { GetPhase = function() return "Day" end })
	stub(Services, "PvPService", { OnTheftEnded = nop })
	stub(Services, "ShopService", { OnPurchase = nop })
	stub(Services, "WindowService", { OnHit = on(W.hit), OnBroken = nop })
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
	-- Magasins PNJ : modèle avec l'attribut Zone, sous le Workspace.
	W.store = function(zone)
		return node("STORE_Z" .. zone, Workspace, { _class = "Model", _attrs = { Zone = zone } })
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
	return `{tostring(e.fields.CustomField01)} | {tostring(e.fields.CustomField02)} | {tostring(e.fields.CustomField03)}`
end
local function reasons(W, player)
	local out = {}
	for _, e in W.events("HeistEnded", player) do
		table.insert(out, tostring(e.fields.CustomField01))
	end
	return table.concat(out, ",")
end

-- Allumé (jeu DEV : PromiseFixesDev) ------------------------------------------------------------------------------------
-- Régressions attrapées : HeistEnded absent pour une fin attendue (inventaire plein, capture) ou pour un rangement réussi ;
-- envoyé deux fois pour une même fin ; envoyé pour un objet de joueur (PvP) ; GuardCatch perdu ou doublé.
do
	local W = world(true)
	check(W.Features.PromiseFixes == false and W.Features.PromiseFixesDev == true, "PromiseFixes : coupé en PROD, allumé en DEV (fichier)")
	check(W.Telemetry.Events.HeistEnded == "HeistEnded", "nom HeistEnded dans Config/Telemetry")
	local ada = { Name = "Ada", UserId = 1 }
	W.carryEnded:Fire(ada, { Kind = "NPCItem", Zone = 2, Rarity = "Rare", StoreId = "STORE_Z2" }, "Consumed", "Consumed")
	local list = W.events("HeistEnded", ada)
	check(#list == 1 and list[1].fields.CustomField01 == "Reason - Secured" and list[1].fields.CustomField02 == "Zone - 2" and list[1].fields.CustomField03 == "Rarity - Rare" and list[1].value == 1, `objet rangé : un HeistEnded Secured, Zone, Rarity ({fieldsText(list[1])})`)
	W.carryEnded:Fire(ada, { Kind = "NPCItem", Zone = 1, Rarity = "Common", StoreId = "STORE_Z1" }, "Failed", "InventoryFull")
	W.carryEnded:Fire(ada, { Kind = "NPCItem", Zone = 3, Rarity = "Epic", StoreId = "STORE_Z3" }, "Dropped", "Caught")
	W.carryEnded:Fire(ada, { Kind = "NPCItem", Zone = 3, Rarity = "Epic", StoreId = "STORE_Z3" }, "Failed", "Anomaly")
	W.carryEnded:Fire(ada, { Kind = "NPCItem", Zone = 4, Rarity = "Rare", StoreId = "STORE_Z4" }, "Failed", "Died")
	check(reasons(W, ada) == "Reason - Secured,Reason - InventoryFull,Reason - Caught,Reason - Anomaly,Reason - Died", `une fin = un HeistEnded, raison de CarryService ({reasons(W, ada)})`)
	check(#W.events("GuardCatch", ada) == 1, "capture : GuardCatch toujours envoyé, une fois")
	W.carryEnded:Fire(ada, { Kind = "PlayerItem", Zone = 2, Rarity = "Rare", StoreId = "PLOT_1" }, "Failed", "Bat")
	W.carryEnded:Fire(ada, { Kind = "PlayerItem", Zone = 2, Rarity = "Rare", StoreId = "PLOT_1" }, "Consumed", "Deposited")
	check(#W.events("HeistEnded", ada) == 5, "objet d'un joueur (PvP) : aucun HeistEnded")
end

-- Coupé (PROD, fichier) ------------------------------------------------------------------------------------------------
do
	local W = world(false)
	local ada = { Name = "Ada", UserId = 1 }
	W.carryEnded:Fire(ada, { Kind = "NPCItem", Zone = 2, Rarity = "Rare", StoreId = "STORE_Z2" }, "Consumed", "Consumed")
	W.carryEnded:Fire(ada, { Kind = "NPCItem", Zone = 2, Rarity = "Rare", StoreId = "STORE_Z2" }, "Dropped", "Caught")
	check(#W.events("HeistEnded") == 0 and #W.events("GuardCatch", ada) == 1, "coupé : aucun HeistEnded, GuardCatch comme avant")
end

-- PROD avec PromiseFixes = true (rallumé sans republier) ---------------------------------------------------------------
do
	local key = "shared/Config/Features.luau"
	local original = SOURCES[key]
	local patched, n = string.gsub(original, "\n\tPromiseFixes = false,", "\n\tPromiseFixes = true,")
	check(n == 1, "interrupteur PromiseFixes trouvé dans Config/Features")
	SOURCES[key] = patched
	local W = world(false)
	SOURCES[key] = original
	local bob = { Name = "Bob", UserId = 2 }
	W.carryEnded:Fire(bob, { Kind = "NPCItem", Zone = 5, Rarity = "Legendary", StoreId = "STORE_Z5" }, "Failed", "NightClosed")
	check(reasons(W, bob) == "Reason - NightClosed", `PROD allumé : HeistEnded NightClosed ({reasons(W, bob)})`)
end

print(`scénario promesses-telem : {checks} vérification(s), {fails} échec(s)`)
