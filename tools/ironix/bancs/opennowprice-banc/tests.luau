--!nocheck
-- Open Now prix : scénarios (voir run.sh). SOURCES est posé par run.sh.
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
local ROBUX_ON = {}
local M_DEV, F_DEV = world(DEV_GAME, features({ { "\tDevPublishedPurchases = false,", "\tDevPublishedPurchases = true," } })) -- achats ouverts dans ce faux DEV
local M_PROD = world(0, features(ROBUX_ON))
-- Interrupteurs : allumés en PROD et en DEV (alignement du 17/12 tard ; avant, PROD false : .avant-alignement).
local featSrc = SOURCES["shared/Config/Features.luau"]
check(featSrc:find("\tOpenNowPriceTag = true,", 1, true) ~= nil, "Features : OpenNowPriceTag = true (PROD)")
check(featSrc:find("\tOpenNowPriceTagDev = true,", 1, true) ~= nil, "Features : OpenNowPriceTagDev = true")
check(F_DEV.OpenNowPriceTag == true and F_DEV.OpenNowPriceTagDev == true, "Features chargé : PROD true, DEV true")

-- Le module de l'étiquette (rouge sur la base : absent).
local modSrc = SOURCES["client/Controllers/Unbox/OpenNowPrice.luau"]
check(modSrc ~= nil, "module Unbox/OpenNowPrice présent")
local OP = modSrc and loadstring(modSrc, "=OpenNowPrice")()
local function fakeLabel(text, visible) return { Text = text, Visible = visible } end
if OP then
	-- Un prix par palier, lu dans le palier que le serveur proposerait (LockedSkipTier), jamais en dur dans le client.
	local expect = { { 30, 19 }, { 60, 19 }, { 61, 39 }, { 120, 39 }, { 180, 39 } }
	for _, e in expect do
		local tier = M_DEV.LockedSkipTier(e[1])
		local label = fakeLabel("", false)
		OP.Apply(label, true, tier)
		check(tier ~= nil and label.Text == "\u{23E3} " .. e[2] and label.Visible == true, `palier à {e[1]} s : « ⏣ {e[2]} » affiché`)
	end
	-- Pas de palier (sous le minimum, achats fermés) : caché, rien d'écrit.
	local none = M_DEV.LockedSkipTier(1)
	local l1 = fakeLabel("", true)
	OP.Apply(l1, true, none)
	check(none == nil and l1.Visible == false, "sans palier : étiquette cachée")
	-- Pas chez le propriétaire / antivol fini : caché même avec un palier.
	local l2 = fakeLabel("\u{23E3} 19", true)
	OP.Apply(l2, false, M_DEV.LockedSkipTier(30))
	check(l2.Visible == false, "show faux (autre joueur, antivol fini) : caché")
	-- Élément absent : rien, sans erreur.
	check(pcall(OP.Apply, nil, true, M_DEV.LockedSkipTier(30)), "élément absent : aucune erreur, rien créé")
end

-- Branchement dans UnboxController (lu en source).
local unbox = SOURCES["client/Controllers/UnboxController.luau"]
check(unbox:find('OpenNowPrice.Apply(view.openNowPrice, tier ~= nil, tier)', 1, true) ~= nil, "UnboxController : Apply appelé avec le palier")
check(unbox:find('OpenNowPrice and view.openNowPrice and openNowPriceTagOn()', 1, true) ~= nil, "UnboxController : Apply derrière élément présent et interrupteur")
check(unbox:find('"OpenNowPriceTag"', 1, true) ~= nil, "UnboxController : lit l'interrupteur OpenNowPriceTag")
check(unbox:find('view.mine and not unlocked and LockedSkip ~= nil then LockedSkip.LockedSkipTier(remaining, localPlayer)', 1, true) ~= nil, "UnboxController : propriétaire, antivol en cours, palier de LockedSkipTier")
check(unbox:find('.Name = "OpenNowPrice"', 1, true) == nil and unbox:find("Name = OPEN_NOW_PRICE", 1, true) == nil, "UnboxController : aucun élément OpenNowPrice créé par le code")
check(unbox:find('{ "ItemName", "TimeLabel" }', 1, true) ~= nil, "UnboxController : billboard V0 inchangé (ItemName, TimeLabel)")
-- Coupé = comme avant : le seul accès au label est derrière le test de l'interrupteur.
local first = unbox:find("OpenNowPrice.Apply(", 1, true)
local gate = unbox:find("openNowPriceTagOn()", 1, true)
local gateUse = unbox:find("OpenNowPrice and view.openNowPrice and openNowPriceTagOn()", 1, true)
check(first ~= nil and gateUse ~= nil and gateUse < first, "coupé : Apply jamais atteint sans l'interrupteur")
-- Aucun achat changé : le serveur et la fenêtre d'achat ne citent pas l'interrupteur.
check(SOURCES["server/Services/MonetizationService.luau"]:find("OpenNowPriceTag", 1, true) == nil, "serveur : pas touché par OpenNowPriceTag")
check(SOURCES["shared/Config/Monetization.luau"]:find("OpenNowPriceTag", 1, true) == nil, "Monetization : pas touché par OpenNowPriceTag")
-- PROD : même palier (pas de prix inventé côté client).
local tp = M_PROD.LockedSkipTier(30)
check(tp ~= nil and tp.Price == 19, "PROD : palier 19 R$ à 30 s")

print(`banc opennowprice : {checks} vérification(s), {fails} échec(s)`)
