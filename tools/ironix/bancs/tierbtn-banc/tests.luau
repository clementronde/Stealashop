--!nocheck
-- Banc tierbtn : scénarios (voir run.sh). SOURCES est posé par run.sh.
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

-- Faux types Roblox lus au chargement (couleurs, tailles) : valeurs factices.
local function anything()
	return setmetatable({}, { __index = function() return function() return {} end end })
end
Color3, Vector2, Vector3, UDim2, UDim, Enum = anything(), anything(), anything(), anything(), anything(), anything()

-- Faux arbre script/require sur les sources ; `edit(path, src)` retouche une source avant chargement.
local function world(gameId, edit)
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0 }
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
	local shared = node("shared")
	local services = {
		ReplicatedStorage = { WaitForChild = function(_, name) assert(name == "Shared", name) return shared end, FindFirstChild = function(_, name) return if name == "Shared" then shared else nil end },
		Players = { LocalPlayer = { UserId = 1, GetAttribute = function() return nil end } },
	}
	function fakeGame:GetService(name)
		return services[name] or setmetatable({}, { __index = function() return function() return false end end })
	end
	local cache = {}
	local function req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		if edit then src = edit(path, src) end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({ script = n, game = fakeGame }, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	return req(node("client/Controllers/TreadmillTierButtonController")), req(shared.Config.Monetization), req(shared.Config.Balance)
end

-- Retouche des lignes « Clé = valeur » de Config/Features (chacune doit être trouvée une fois).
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

local LADDER = { "DoubleSpeed", "DoubleTraining", "TrainingTier8", "TrainingTier16", "TrainingTier32", "TrainingTier64" }

-- Attributs du joueur : sur le tapis (ou `machine`), passes possédés, possession connue de tout (sauf `unknown`).
local function attrs(owned, machine, unknown)
	local set = { TrainingMachine = if machine == nil then "Treadmill" else machine }
	for _, key in LADDER do
		if key ~= unknown then set["PassKnown" .. key] = true end
	end
	for _, key in owned do set["Pass" .. key] = true end
	return function(name) return set[name] end
end

local _, _, Balance = world(0)
local DEV = Balance.Profiles.DevGameId
check(type(DEV) == "number" and DEV ~= 0, "GameId du jeu DEV lu dans Config/Balance")

-- 1. Jeu DEV, interrupteurs du dépôt (TreadmillTierButtonDev, TrainingTiersDev allumés).
do
	local C, M = world(DEV)
	check(M.TrainingTiers.Enabled == true, "DEV : échelle Speed allumée")
	local cases = {
		{ {}, "DoubleSpeed", "aucun palier : ×2" },
		{ { "DoubleSpeed" }, "DoubleTraining", "×2 possédé : ×4" },
		{ { "DoubleTraining" }, "TrainingTier8", "×4 seul : ×8" },
		{ { "DoubleSpeed", "DoubleTraining" }, "TrainingTier8", "×2 et ×4 : ×8" },
		{ { "TrainingTier8" }, "TrainingTier16", "×8 : ×16" },
		{ { "TrainingTier16" }, "TrainingTier32", "×16 : ×32" },
		{ { "TrainingTier32" }, "TrainingTier64", "×32 : ×64" },
		{ { "DoubleSpeed", "TrainingTier16" }, "TrainingTier32", "×2 et ×16 : ×32 (au-dessus du plus haut)" },
		{ { "TrainingTier64" }, nil, "×64 : plus de bouton" },
		{ { "DoubleSpeed", "TrainingTier64" }, nil, "×2 et ×64 : plus de bouton" },
		{ LADDER, nil, "tous : plus de bouton" },
	}
	for _, case in cases do
		local got = C.OfferKey(attrs(case[1]))
		check(got == case[2], `DEV, sur le tapis, {case[3]} (reçu {tostring(got)})`)
	end
	check(C.OfferKey(attrs({}, false)) == nil, "DEV : hors du tapis (pas de TrainingMachine) : rien")
	check(C.OfferKey(attrs({}, "Bench")) == nil, "DEV : autre machine que le tapis : rien")
	check(C.OfferKey(attrs({ "DoubleSpeed" }, false)) == nil, "DEV : ×2 possédé, hors du tapis : rien")
	for _, key in LADDER do
		check(C.OfferKey(attrs({}, nil, key)) == nil, `DEV : possession de {key} pas encore connue : rien`)
	end
	-- Chaque palier proposé est un gamepass créé, prêt, à son multiplicateur.
	for index, step in M.TrainingTiers.Ladder do
		local pass = M.PassByKey[step.Key]
		check(pass ~= nil and pass.Id > 0 and pass.Ready == true and pass.Multiplier == 2 ^ index, `DEV : {step.Key} créé, prêt, ×{2 ^ index}`)
	end
end

-- 2. Jeu DEV, TreadmillTierButtonDev coupé : rien.
do
	local C = world(DEV, features({ { "TreadmillTierButtonDev = true", "TreadmillTierButtonDev = false" } }))
	check(C.OfferKey(attrs({})) == nil, "DEV, interrupteur coupé : rien")
	check(C.OfferKey(attrs({ "TrainingTier8" })) == nil, "DEV, interrupteur coupé, ×8 possédé : rien")
end

-- 3. Jeu DEV, échelle coupée (TrainingTiersDev) : rien.
do
	local C = world(DEV, features({ { "TrainingTiersDev = true", "TrainingTiersDev = false" } }))
	check(C.OfferKey(attrs({})) == nil, "DEV, échelle Speed coupée : rien")
end

-- 4. PROD (GameId hors DEV), interrupteurs du dépôt : rien.
do
	local C = world(424242)
	check(C.OfferKey(attrs({})) == nil, "PROD, dépôt : rien (TreadmillTierButton éteint)")
end

-- 5. PROD, TreadmillTierButton et TrainingTiers allumés : comme le DEV.
do
	local C = world(424242, features({ { "TreadmillTierButton = false", "TreadmillTierButton = true" }, { "TrainingTiers = false", "TrainingTiers = true" } }))
	check(C.OfferKey(attrs({})) == "DoubleSpeed", "PROD allumé : aucun palier : ×2")
	check(C.OfferKey(attrs({ "TrainingTier32" })) == "TrainingTier64", "PROD allumé : ×32 : ×64")
	check(C.OfferKey(attrs({ "TrainingTier64" })) == nil, "PROD allumé : ×64 : rien")
end

-- 6. PROD, bouton allumé mais échelle coupée : rien.
do
	local C = world(424242, features({ { "TreadmillTierButton = false", "TreadmillTierButton = true" } }))
	check(C.OfferKey(attrs({})) == nil, "PROD, bouton allumé, échelle coupée : rien")
end

-- 7. API voisines : prix et achat par la vue des paliers ; Board du panneau du tapis.
do
	local shop = SOURCES["client/Controllers/RobuxShopController.luau"]
	check(string.find(shop, "function RobuxShopController.TiersApi%(%): TiersApi%?\n\treturn if started then TIERS_API else nil") ~= nil, "RobuxShopController.TiersApi rend TIERS_API (buyTier, prix lu chez Roblox)")
	local tiersAt = string.find(shop, "local TIERS_API: TiersApi = {", 1, true)
	local apiAt = string.find(shop, "function RobuxShopController.TiersApi", 1, true)
	check(tiersAt ~= nil and apiAt ~= nil and tiersAt < apiAt, "TIERS_API défini avant RobuxShopController.TiersApi")
	local upgrade = SOURCES["client/Controllers/UpgradeController.luau"]
	check(string.find(upgrade, "function UpgradeController.GetTreadmillBoard(): BasePart?", 1, true) ~= nil, "UpgradeController.GetTreadmillBoard présent")
	check(string.find(upgrade, "local entry = byId.Treadmill", 1, true) ~= nil and string.find(upgrade, "entry.owner == localPlayer", 1, true) ~= nil, "GetTreadmillBoard : panneau du tapis du joueur local seulement")
	local controller = SOURCES["client/Controllers/TreadmillTierButtonController.luau"]
	check(string.find(controller, "api.buy(key)", 1, true) ~= nil and string.find(controller, "PromptGamePassPurchase(", 1, true) == nil, "achat par la boutique (api.buy), aucune fenêtre ouverte en direct")
	check(string.find(controller, "api.unavailable() ~= nil", 1, true) ~= nil, "jeu TEST, vitrine ou achats fermés : pas de bouton")
end

print(`banc tierbtn : {checks} vérification(s), {fails} échec(s)`)
