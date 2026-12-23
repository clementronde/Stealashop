--!nocheck
-- Banc l821tier : scénarios (voir run.sh). SOURCES est posé par run.sh.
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

-- L-821 (13/12) : aucune offre payante pendant le tuto ; le bouton ×N du tapis (TreadmillTierButtonController.OfferKey)
-- suit l'attribut TutorialStep. Régressions attrapées : bouton montré pendant le tuto (allumé) ; bouton perdu après le tuto
-- ou quand l'interrupteur est coupé ; tuto lu à l'envers (étape 0 ou absente = fini).
local _, _, Balance = world(0)
local DEV = Balance.Profiles.DevGameId
check(type(DEV) == "number" and DEV ~= 0, "GameId du jeu DEV lu dans Config/Balance")
local function withStep(step)
	local base = attrs({})
	return function(name) if name == "TutorialStep" then return step end return base(name) end
end
do
	local C = world(DEV)
	check(C.OfferKey(withStep(nil)) == "DoubleSpeed", "DEV, pas d'attribut TutorialStep : ×2 proposé")
	check(C.OfferKey(withStep(0)) == "DoubleSpeed", "DEV, TutorialStep 0 (tuto fini) : ×2 proposé")
	check(C.OfferKey(withStep(6)) == nil, "DEV, tuto étape 6 (tapis) : rien")
	check(C.OfferKey(withStep(1)) == nil, "DEV, tuto étape 1 : rien")
end
do
	local C = world(DEV, features({ { "TutorialNoPaidOffers = true", "TutorialNoPaidOffers = false" }, { "TutorialNoPaidOffersDev = true", "TutorialNoPaidOffersDev = false" } }))
	check(C.OfferKey(withStep(6)) == "DoubleSpeed", "DEV, interrupteur coupé, tuto étape 6 : ×2 proposé comme avant")
end
print(`banc l821tier : {checks} vérification(s), {fails} échec(s)`)
