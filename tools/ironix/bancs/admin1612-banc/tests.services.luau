-- Banc admin1612, partie E (relecture du lot D) : les VRAIS TruckEventService, ArmoredVanService et FortuneTowerService (textes
-- de src, chargés ici avec un faux monde : faux WindowService, faux StoreHeistService, faux Workspace ; le reste en bouchons
-- vides). Une seule ligne ajoutée par le banc à la fin de chaque texte (accès de banc à l'état du service : `__bench`), rien
-- dans src. Pour chaque Stop : état vidé, IsActive faux, RemoveTarget appelé, bannière du fourgon effacée, modèle détruit,
-- colis du camion cassé gardés, butin d'une vitrine ouverte gardé, chrono d'un camion parti gardé. MUTANT = 1 (run.sh) : un
-- Stop qui renvoie vrai sans rien retirer doit rendre ce banc rouge. Attentes en littéraux.
local checks, fails = 0, 0
local function check(label, cond, detail)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label .. (if detail ~= nil then " (" .. tostring(detail) .. ")" else ""))
	end
end

-- Bouchon vide : tout champ est un bouchon, tout appel rend nil.
local function proxy()
	return setmetatable({}, {
		__index = function(t, k)
			local v = proxy()
			rawset(t, k, v)
			return v
		end,
		__call = function()
			return nil
		end,
	})
end

-- Faux monde ---------------------------------------------------------------------------------------------------------------------
REMOVED_TARGETS = {}
SHELVES_REMOVED = {}
DESTROYED = {}
local attrs = {}
local Workspace = {
	Name = "Workspace",
	GetServerTimeNow = function()
		return 1000000
	end,
	SetAttribute = function(_, k, v)
		attrs[k] = v
	end,
	GetAttribute = function(_, k)
		return attrs[k]
	end,
	GetAttributeChangedSignal = function()
		return { Connect = function() end }
	end,
}
local WindowService = setmetatable({
	RemoveTarget = function(id)
		table.insert(REMOVED_TARGETS, id)
	end,
}, { __index = function() return function() end end })
local function model(name)
	local m = { Name = name, Parent = Workspace, attrs = {} }
	function m:Destroy()
		table.insert(DESTROYED, name)
		self.Parent = nil
	end
	function m:SetAttribute(k, v)
		self.attrs[k] = v
	end
	function m:GetAttribute(k)
		return self.attrs[k]
	end
	function m:GetPivot()
		return { LookVector = { X = 0, Y = 0, Z = -1 }, Position = { X = 0, Y = 0, Z = 0 } }
	end
	function m:GetBoundingBox()
		return { Position = { X = 0, Y = 0, Z = 0 } }, { X = 10, Y = 10, Z = 10 }
	end
	function m:IsDescendantOf(other)
		return self.Parent == other
	end
	return m
end

local DeepFreeze = assert(loadstring(FREEZE_SOURCE, "DeepFreeze"))()
local ArmoredVanConfig = (function()
	local fn = assert(loadstring(AVCFG_SOURCE, "ArmoredVan"))
	setfenv(fn, setmetatable({
		script = { Parent = { DeepFreeze = DeepFreeze } },
		require = function(m)
			return m
		end,
		Vector3 = { new = function(x, y, z) return { X = x, Y = y, Z = z } end },
		Vector2 = { new = function(x, y) return { X = x, Y = y } end },
	}, { __index = _G }))
	return fn()
end)()

local function load(source, name, serviceName, hook)
	local config = proxy()
	rawset(config, "ArmoredVan", ArmoredVanConfig)
	rawset(config, "Features", {})
	local shared = proxy()
	rawset(shared, "Config", config)
	local services = { Workspace = Workspace, ReplicatedStorage = { Shared = shared }, Players = { GetPlayers = function() return {} end } }
	local parent = proxy()
	rawset(parent, "WindowService", WindowService)
	rawset(parent, "FindFirstChild", function() return nil end)
	local text = string.gsub(source, "\nreturn " .. serviceName .. "%s*$", "\n" .. hook .. "\nreturn " .. serviceName .. "\n")
	assert(string.find(text, "__bench", 1, true), name .. " : accès de banc pas posé")
	local fn = assert(loadstring(text, name))
	setfenv(fn, setmetatable({
		game = { GetService = function(_, n) return services[n] or proxy() end },
		script = { Parent = parent },
		require = function(m)
			return m
		end,
		Random = { new = function() return proxy() end },
		task = { delay = function(_, f) f() end, wait = function() end, spawn = function() end, defer = function() end },
		print = function() end,
		warn = function() end,
	}, { __index = _G }))
	return fn()
end

local MUTANT = MUTANT == true
local function mutate(service)
	if MUTANT then
		service.Stop = function()
			return true
		end
	end
	return service
end

-- Camion ---------------------------------------------------------------------------------------------------------------------------
do
	local Truck = mutate(load(TRUCK_SOURCE, "TruckEventService", "TruckEventService",
		"TruckEventService.__bench = { set = function(t, c) current = t; chrono = c end, get = function() return current, chrono end }"))
	local truckModel = model("EventTruck_1")
	local chrono = { Number = 1 }
	Truck.__bench.set({ Number = 1, Zone = 2, Model = truckModel, WindowId = "Truck_1", State = "Active", Load = {} }, chrono)
	table.clear(REMOVED_TARGETS)
	local ok = Truck.Stop()
	local current, after = Truck.__bench.get()
	check("K1 camion en jeu : Stop vrai", ok == true)
	check("K2 camion retiré (état vidé) et sa copie détruite", current == nil and table.find(DESTROYED, "EventTruck_1") ~= nil)
	check("K3 cible de WindowService retirée (plus de coups)", REMOVED_TARGETS[1] == "Truck_1", REMOVED_TARGETS[1])
	check("K4 chrono effacé (aucune poursuite de conducteurs)", after == nil)
	-- Camion déjà cassé : ses colis (rayons d'événement, à part) restent ; seule sa copie part.
	local broken = model("EventTruck_2")
	local box = model("BOX_Rare_dropped")
	Truck.__bench.set({ Number = 2, Zone = 2, Model = broken, WindowId = "Truck_2", State = "Exploding", Load = {} }, { Number = 2 })
	table.clear(REMOVED_TARGETS)
	ok = Truck.Stop()
	current, after = Truck.__bench.get()
	check("K5 camion cassé : Stop vrai, copie retirée", ok == true and current == nil and broken.Parent == nil)
	check("K6 camion cassé : ses colis tombés restent au sol", box.Parent == Workspace and table.find(DESTROYED, "BOX_Rare_dropped") == nil)
	-- Aucun camion, mais le chrono d'un camion parti tourne encore (poursuite à venir) : rien n'est touché.
	local pending = { Number = 3 }
	Truck.__bench.set(nil, pending)
	ok = Truck.Stop()
	current, after = Truck.__bench.get()
	check("K7 aucun camion : Stop faux, chrono du camion parti gardé", ok == false and after == pending)
end

-- Fourgon --------------------------------------------------------------------------------------------------------------------------
do
	local Van = mutate(load(VAN_SOURCE, "ArmoredVanService", "ArmoredVanService",
		"ArmoredVanService.__bench = { set = function(v) van = v end, get = function() return van end }"))
	local vanModel = model("ArmoredVan_1")
	local disconnected = false
	attrs[ArmoredVanConfig.StateAttribute] = "Road"
	attrs[ArmoredVanConfig.EndsAtAttribute] = 1000100
	Van.__bench.set({ Model = vanModel, WindowId = "Van_1", Done = false, Heartbeat = { Disconnect = function() disconnected = true end } })
	check("F0 fourgon en route : IsActive vrai", Van.IsActive() == true)
	table.clear(REMOVED_TARGETS)
	local ok = Van.Stop()
	check("F1 Stop vrai", ok == true)
	check("F2 état vidé : IsActive faux", Van.__bench.get() == nil and Van.IsActive() == false)
	check("F3 cible retirée, battement coupé, modèle détruit", REMOVED_TARGETS[1] == "Van_1" and disconnected and vanModel.Parent == nil, REMOVED_TARGETS[1])
	check("F4 bannière du fourgon effacée (ArmoredVanState, ArmoredVanEndsAt)", attrs[ArmoredVanConfig.StateAttribute] == nil and attrs[ArmoredVanConfig.EndsAtAttribute] == nil)
	ok = Van.Stop()
	check("F5 plus de fourgon : Stop faux", ok == false)
end

-- Fortune Vault --------------------------------------------------------------------------------------------------------------------
do
	local Fortune = mutate(load(FORTUNE_SOURCE, "FortuneTowerService", "FortuneTowerService",
		"FortuneTowerService.__bench = { set = function(v, h) current = v; heistApi = h end, get = function() return current end }"))
	local heist = { RemoveEventShelf = function(id) table.insert(SHELVES_REMOVED, id) end }
	local open = model("FortuneVault_1")
	Fortune.__bench.set({ Number = 1, Model = open, WindowId = "Fortune_1", State = "Open" }, heist)
	table.clear(REMOVED_TARGETS)
	local ok, why = Fortune.Stop()
	check("V1 vitrine ouverte : Stop refusé (« Opened »)", ok == false and why == "Opened", why)
	check("V2 vitrine ouverte : butin gardé (rayon pas retiré), vitrine en place", #SHELVES_REMOVED == 0 and open.Parent == Workspace and Fortune.__bench.get() ~= nil)
	local closed = model("FortuneVault_2")
	Fortune.__bench.set({ Number = 2, Model = closed, WindowId = "Fortune_2", State = "Active" }, heist)
	ok, why = Fortune.Stop()
	check("V3 vitrine fermée : Stop vrai", ok == true)
	check("V4 vitrine retirée : état vidé, cible retirée, modèle détruit", Fortune.__bench.get() == nil and REMOVED_TARGETS[1] == "Fortune_2" and closed.Parent == nil, REMOVED_TARGETS[1])
	check("V5 son rayon (colis pas ouverts) retiré avec elle", SHELVES_REMOVED[1] == "Truck_Fortune_2", SHELVES_REMOVED[1])
	ok, why = Fortune.Stop()
	check("V6 plus de vitrine : Stop faux (« NoneRunning »)", ok == false and why == "NoneRunning", why)
end

print(`banc admin1612 E : {checks} vérification(s), {fails} échec(s)`)
