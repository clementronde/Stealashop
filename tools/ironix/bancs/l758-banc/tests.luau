--!nocheck
-- L-758 : scénarios (voir run.sh). SOURCES, HEIST et UNBOX sont posés par run.sh.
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
Color3 = setmetatable({}, { __index = function() return function() return {} end end })
local DEV_GAME = 10774974820

local function world(gameId, edit)
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0 }
	function fakeGame:GetService(_name)
		return setmetatable({}, { __index = function() return function() return false end end })
	end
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
		function n:IsA(class) return class == "ModuleScript" or class == "Instance" end
		function n:GetAttribute() return nil end
		setmetatable(n, { __index = function(self, k) return rawget(self, "__kids")[k] end })
		return n
	end
	for path in SOURCES do node((string.gsub(path, "%.luau$", ""))) end
	local cache = {}
	local function req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		if path == "shared/Config/Features" then
			-- L-1019 (Cantin 23/12) : Zone7Dev est allumé au DEV ; ce banc reste sur les 6 zones (la zone 7 a les siens : zone7, zones8a12).
			src = string.gsub(src, "\n\tZone7Dev = true,", "\n\tZone7Dev = false,")
		end
		if edit then src = edit(path, src) end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({ script = n, game = fakeGame }, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	return req(node("shared").BoxModel), req(node("shared").Contract.Models), req(node("shared").Config.Features)
end

local function features(subs)
	return function(path, src)
		if path == "shared/Config/Features" then
			for _, p in subs do
				local out, n = string.gsub(src, p[1], p[2])
				assert(n == 1, p[1] .. " introuvable")
				src = out
			end
		end
		return src
	end
end

-- Faux dossier d'assets : modèles par nom, cherchés comme FindFirstChild(name, true).
local function folder(names)
	local set = {}
	for _, n in names do set[n] = { Name = n, IsA = function(_, c) return c == "Model" end } end
	return { FindFirstChild = function(_, name) return set[name] end }, set
end

local DEV, DEV_MODELS, DEV_F = world(DEV_GAME)
check(DEV_F.BoxPerZone == false and DEV_F.BoxPerZoneDev == true, "Features : BoxPerZone PROD faux, Dev vrai")
check(DEV.Enabled() == true, "DEV : allumé")
local PROD = world(0)
check(PROD.Enabled() == false, "PROD : éteint")
local DEV_OFF = world(DEV_GAME, features({ { "BoxPerZoneDev = true", "BoxPerZoneDev = false" } }))
check(DEV_OFF.Enabled() == false, "DEV, interrupteur Dev coupé : éteint")
local PROD_ON = world(0, features({ { "BoxPerZone = false", "BoxPerZone = true" } }))
check(PROD_ON.Enabled() == true, "BoxPerZone allumé partout : allumé en PROD")

-- Noms : 20, uniques, au contrat (Models.Box.Expected).
local names = DEV.Names()
local seen = {}
for _, n in names do seen[n] = true end
local unique = 0
for _ in seen do unique += 1 end
check(#names == 20 and unique == 20, "20 noms uniques (" .. #names .. ")")
check(seen.BOX_Z1_Common and seen.BOX_Z4_Epic and seen.BOX_Z6_Mythic and seen.BOX_Z5_Legendary and not seen.BOX_Z1_Epic, "noms attendus de la liste de Clément")
check(DEV.NameFor(3, "Rare") == "BOX_Z3_Rare", "NameFor")
local expected = {}
for _, n in DEV_MODELS.Box.Expected do expected[n] = true end
local same = #DEV_MODELS.Box.Expected == 20
for n in seen do same = same and expected[n] == true end
check(same, "Models.Box.Expected = les 20 noms (facultatifs, orange)")

-- Pick.
local F = folder({ "BOX_Rare", "BOX_Common", "BOX_Z2_Rare" })
local m, z = DEV.Pick(F, 2, "Rare")
check(m and m.Name == "BOX_Z2_Rare" and z == 2, "modèle de zone pris s'il existe")
m, z = DEV.Pick(F, 3, "Rare")
check(m and m.Name == "BOX_Rare" and z == nil, "zone sans modèle : repli BOX_Rare")
m, z = DEV.Pick(F, 2, "Common")
check(m and m.Name == "BOX_Common" and z == nil, "rareté sans modèle de zone : repli")
m, z = DEV.Pick(F, nil, "Rare")
check(m and m.Name == "BOX_Rare" and z == nil, "zone inconnue : repli")
m, z = DEV.Pick(F, 9, "Rare")
check(m and m.Name == "BOX_Rare" and z == nil, "zone hors 1 à 6 : repli")
m, z = DEV.Pick(F, 2, "Epic")
check(m == nil and z == nil, "aucun modèle du tout : nil")
m, z = PROD.Pick(F, 2, "Rare")
check(m and m.Name == "BOX_Rare" and z == nil, "interrupteur coupé : BOX_Rare comme avant")
m, z = DEV.Pick(function(name) return F:FindFirstChild(name) end, 2, "Rare")
check(m and m.Name == "BOX_Z2_Rare" and z == 2, "source fonction : modèle de zone")

-- makeBoxModel : vraie fonction extraite de StoreHeistService.
local function fakeModel(name)
	local attrs = {}
	local model = { Name = name, Attrs = attrs }
	function model:IsA(c) return c == "Model" end
	function model:Clone() local c = fakeModel(name); c.Source = name; return c end
	function model:GetDescendants() return {} end
	function model:SetAttribute(k, v) attrs[k] = v end
	function model:GetAttribute(k) return attrs[k] end
	return model
end
local start = assert(string.find(HEIST, "local function makeBoxModel(", 1, true))
local stop = assert(string.find(HEIST, "\nlocal function setLanded", start, true))
local body = string.sub(HEIST, start, stop)
check(string.find(HEIST, "makeBoxModel(slot, rarity, boxZone or slot.Store.Zone)", 1, true) ~= nil, "placeBox passe la zone du colis (ou celle du rayon)")

local function run(enabled, available)
	local set = {}
	for _, n in available do set[n] = true end
	local env = setmetatable({
		boxTemplate = function(name) return if set[name] then fakeModel(name) else nil end,
		BOX_PREFIX = "BOX_", BOX_NAME_FORMAT = "ShelfBox_%02d",
		lookOf = function() return "Standard" end,
		makeV0Box = function() return fakeModel("V0") end,
		Enum = { ModelStreamingMode = { Atomic = "Atomic" } },
		CollectionService = { AddTag = function() end },
		CarryService = { AttachBoxLabel = function() return {} end },
		ShelfOpenState = { BoxRarityAttribute = "BoxRarity" },
		SLOT_ID_ATTRIBUTE = "SlotId", SLOT_ATTRIBUTE = "Slot", SHELF_BOX_TAG = "ShelfBox",
		warnOnce = function() end,
		Shared = { BoxModel = if enabled then DEV else PROD },
		require = function(module) return module end,
	}, { __index = getfenv(0) })
	local fn = assert(loadstring(body .. "\nreturn makeBoxModel", "=makeBoxModel"))
	setfenv(fn, env)
	return fn()
end
-- Faux Instance.new pas nécessaire : les modèles faux sont des Model.
local slot = { Number = 3, Id = "S", Name = "Slot_03" }
local box = run(true, { "BOX_Rare", "BOX_Z4_Rare" })(slot, "Rare", 4)
check(box.Source == "BOX_Z4_Rare" and box.Attrs.BoxModelZone == 4, "makeBoxModel : modèle de zone et attribut BoxModelZone = 4")
box = run(true, { "BOX_Rare" })(slot, "Rare", 4)
check(box.Source == "BOX_Rare" and box.Attrs.BoxModelZone == nil, "makeBoxModel : sans modèle de zone, repli BOX_Rare, pas d'attribut")
box = run(false, { "BOX_Rare", "BOX_Z4_Rare" })(slot, "Rare", 4)
check(box.Source == "BOX_Rare" and box.Attrs.BoxModelZone == nil, "makeBoxModel : interrupteur coupé, comme avant")
box = run(true, { "BOX_Rare", "BOX_Z4_Rare" })(slot, "Rare", nil)
check(box.Source == "BOX_Rare" and box.Attrs.BoxModelZone == nil, "makeBoxModel : zone inconnue, repli")
check(box.Name == "ShelfBox_03" and box.Attrs.BoxRarity == "Rare", "makeBoxModel : nom ShelfBox_03 et BoxRarity gardés")

-- Client : swapBox et buildBox lisent la zone du colis du rayon.
check(string.find(UNBOX, "boxTemplate(rarity, boxZoneOf(state.ctx))", 1, true) ~= nil, "Unbox : le colis qui change de rareté garde la zone")
check(string.find(UNBOX, "boxTemplate(ctx.Plan.Steps[1].Rarity, boxZoneOf(ctx))", 1, true) ~= nil, "Unbox : le colis de départ prend la zone")

print(`banc l758 : {checks} vérification(s), {fails} échec(s)`)
