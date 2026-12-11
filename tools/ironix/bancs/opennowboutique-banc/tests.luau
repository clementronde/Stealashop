--!nocheck
-- Open Now boutique : scénarios (voir run.sh). SOURCES est posé par run.sh.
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
-- Faux Color3 (Rarities) : valeurs factices.
Color3 = setmetatable({}, { __index = function() return function() return {} end end })
local DEV_GAME = 10774974820 -- GameId du jeu DEV (ProductIds.IsDev)
-- Faux arbre script/require sur les sources de shared ; `edit(path, src)` retouche une source avant chargement.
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
		function n:GetChildren() local l = {} for _, k in self.__kids do table.insert(l, k) end return l end
		function n:IsA(class) return class == "ModuleScript" or class == "Instance" end
		function n:GetAttribute() return nil end
		function n:GetFullName() return self.__path end
		setmetatable(n, { __index = function(self, k) return rawget(self, "__kids")[k] end })
		return n
	end
	for path in SOURCES do node((string.gsub(path, "%.luau$", ""))) end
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
	return req(node("shared").Config.Monetization), req(node("shared").Config.Features)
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

local ROBUX_ON = { { "\tRobuxShop = false,", "\tRobuxShop = true," } }
local function with(extra)
	local subs = { table.unpack(ROBUX_ON) }
	for _, e in extra do table.insert(subs, e) end
	return features(subs)
end

-- DEV : carte cachee, achat sur l objet verrouille (E) toujours propose.
local M_DEV, F_DEV = world(DEV_GAME, with({}))
check(F_DEV.OpenNowShopHiddenDev == true and F_DEV.OpenNowShopHidden == false, "Features : DEV true, PROD false")
check(M_DEV.OpenNowShopHidden() == true, "DEV : carte Open Now cachee de la boutique")
local tierDev = M_DEV.LockedSkipTier(3600)
check(tierDev ~= nil and tierDev.Id ~= 0, "DEV : Open Now sur l objet verrouille propose (palier garde)")

-- DEV, interrupteur coupe : carte montree, meme palier sur l objet.
local M_OFF = world(DEV_GAME, with({ { "OpenNowShopHiddenDev = true", "OpenNowShopHiddenDev = false" } }))
check(M_OFF.OpenNowShopHidden() == false, "DEV coupe : carte montree comme avant")
local tierOff = M_OFF.LockedSkipTier(3600)
check(tierOff ~= nil and tierDev ~= nil and tierOff.Id == tierDev.Id and tierOff.Price == tierDev.Price, "meme palier sur l objet, interrupteur allume ou coupe")

-- PROD : carte montree.
local M_PROD = world(0, with({}))
check(M_PROD.OpenNowShopHidden() == false, "PROD : carte montree")
-- PROD, interrupteur partout allume : cachee, l objet verrouille ne depend pas de lui.
local M_ALL = world(0, with({ { "\tOpenNowShopHidden = false,", "\tOpenNowShopHidden = true," }, { "\tOpenNowOnLocked = false,", "\tOpenNowOnLocked = true," } }))
check(M_ALL.OpenNowShopHidden() == true, "PROD interrupteur allume : carte cachee")
check(M_ALL.LockedSkipTier(3600) ~= nil, "PROD interrupteur allume : achat sur l objet intact")

-- Boutique : le filtre est dans offersOf, sur la seule cle OpenNow ; aucun autre chemin ne cite OpenNow cote client.
local shop = SOURCES["client/Controllers/RobuxShopController.luau"]
check(shop:find('offer.key == "OpenNow" and Monetization.OpenNowShopHidden()', 1, true) ~= nil, "RobuxShopController : offersOf filtre OpenNow derriere OpenNowShopHidden")
local unbox = SOURCES["client/Controllers/UnboxController.luau"]
check(unbox ~= nil and unbox:find("OpenNowShopHidden", 1, true) == nil, "UnboxController : n en depend pas")
check(SOURCES["server/Services/MonetizationService.luau"]:find("OpenNowShopHidden", 1, true) == nil, "serveur : recus et fenetre d achat n en dependent pas")

print(`banc opennowboutique : {checks} vérification(s), {fails} échec(s)`)
