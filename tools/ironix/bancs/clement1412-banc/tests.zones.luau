--!nocheck
-- Banc clement1412, partie « zones » : vrais modules de src/shared dans un faux arbre (comme zone2easy) ; SOURCES est posé
-- par run.sh. (2) Features.Zone1WindowHP5 / Zone1WindowHP5Dev : vitrine de la zone 1 à 5 PV au lieu de 15. (3) Règle
-- Shared/FreeGiftAutoOpen (Due, OtherWindow) de la page Free Gift ouverte seule. Attentes en littéraux.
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
local function ctor() return setmetatable({}, { __index = function() return function() return {} end end }) end
Color3, Vector3, Vector2, UDim, UDim2, NumberRange, ColorSequence, NumberSequence, TweenInfo, CFrame =
	ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor()
Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end })
local PROD_GAME = 0
local DEV_GAME = 10774974820 -- jeu DEV (Balance.Profiles.DevGameId, comme le banc zone2easy)
local TEST_GAME = 10778712931 -- jeu TEST (CLAUDE.md)

local function world(gameId, subs)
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
	local replicated = { Shared = node("shared") }
	function replicated:WaitForChild(c) return assert(self[c], c) end
	function replicated:FindFirstChild() return nil end
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0 }
	function fakeGame:GetService(name)
		if name == "ReplicatedStorage" then return replicated end
		return setmetatable({}, { __index = function() return function() return false end end })
	end
	local cache = {}
	local function req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		if path == "shared/Config/Features" and subs then
			for _, p in subs do
				local out, count = string.gsub(src, p[1], p[2])
				assert(count == 1, p[1] .. " introuvable")
				src = out
			end
		end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({ script = n, game = fakeGame }, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	local shared = node("shared")
	return {
		Features = req(shared.Config.Features),
		Zones = req(shared.Config.Zones),
		Format = req(shared.Format),
		Rewards = req(shared.Config.Rewards),
		Auto = req(shared.FreeGiftAutoOpen),
	}
end

---------------------------------------------------------------- (2) vitrine de la zone 1
-- Zone1WindowHP5 et Zone2Easy sont allumés partout depuis le 17/12 (f0cd3ef2, 17/12, Cantin : plus aucune différence entre DEV et PROD).
local PROD_CUT = { { "\n\tZone1WindowHP5 = true,", "\n\tZone1WindowHP5 = false," } }
local DEV_OFF = { PROD_CUT[1], { "\n\tZone1WindowHP5Dev = true,", "\n\tZone1WindowHP5Dev = false," } }
local BOTH_CUT = { PROD_CUT[1], { "\n\tZone2Easy = true,", "\n\tZone2Easy = false," } }
-- PV relevés au 14/12 (main 5f4de7f7) : zone 1 = 15 (vague 61) ; zone 2 = 272 sans Zone2Easy, 54 avec
-- (partout depuis le 17/12) ; zones 3 à 6 = 8159, 271967, 8702929, 101694915.
local HP_REST = { 8159, 271967, 8702929, 101694915 }
local function zonesAre(W, z1, z2, tag)
	local Z = W.Zones
	check(Z[1].WindowHP == z1, `{tag} : zone 1 à {z1} PV (vu {Z[1].WindowHP})`)
	check(W.Format.hp(Z[1].WindowHP) == tostring(z1), `{tag} : barre « {z1} » (vu « {W.Format.hp(Z[1].WindowHP)} »)`)
	check(Z[2].WindowHP == z2, `{tag} : zone 2 à {z2} PV (vu {Z[2].WindowHP})`)
	for i, hp in HP_REST do
		check(Z[i + 2].WindowHP == hp, `{tag} : zone {i + 2} à {hp} PV (vu {Z[i + 2].WindowHP})`)
	end
	-- Le reste de la zone 1 ne bouge pas : Speed 0, Strength 1 (poings), kit Fists.
	check(Z[1].SpeedRequired == 0 and Z[1].AdvisedDamage == 1 and Z[1].Kit[1] == "Fists", `{tag} : zone 1 Speed 0, Strength 1, Fists`)
	local up = true
	for z = 2, #Z do
		up = up and Z[z].WindowHP > Z[z - 1].WindowHP
	end
	check(up, `{tag} : PV strictement croissants de zone en zone`)
end

do
	local W = world(PROD_GAME)
	check(W.Features.Zone1WindowHP5 == true and W.Features.Zone1WindowHP5Dev == true, "fichier : Zone1WindowHP5 = true, Zone1WindowHP5Dev = true")
	zonesAre(W, 5, 54, "PROD (fichier), allumé")
end
zonesAre(world(DEV_GAME), 5, 54, "DEV (fichier), allumé")
zonesAre(world(TEST_GAME), 5, 54, "TEST (fichier), allumé")
zonesAre(world(DEV_GAME, DEV_OFF), 15, 54, "DEV, Zone1WindowHP5Dev coupé")
zonesAre(world(PROD_GAME, PROD_CUT), 15, 54, "PROD, Zone1WindowHP5 coupé")
zonesAre(world(PROD_GAME, BOTH_CUT), 15, 272, "PROD, Zone1WindowHP5 et Zone2Easy coupés")

---------------------------------------------------------------- (3) règle de la page Free Gift ouverte seule
do
	local W = world(PROD_GAME)
	local F, Auto = W.Features, W.Auto
	-- Cantin 18/12 : les offres qui s'ouvrent seules sortent de la Réserve (Features.luau, bloc FreeGiftAutoOpen).
	check(F.FreeGiftAutoOpen == true and F.FreeGiftAutoOpenDev == true, "fichier : FreeGiftAutoOpen = true, FreeGiftAutoOpenDev = true")
	check(W.Rewards.GroupGift.AutoOpenSeconds == 600, "Rewards.GroupGift.AutoOpenSeconds = 600 (10 min)")
	local function state(over)
		local s = { On = true, Done = false, GiftOn = true, Claimed = false, PlayedSeconds = 600, AfterSeconds = 600,
			TutorialStep = 0, RewardsOpen = false, OtherWindow = false, Masked = false }
		for k, v in over or {} do s[k] = v end
		return s
	end
	check(Auto.Due(state()) == true, "Due : 10 min pile, tout libre : ouvre")
	check(Auto.Due(state({ PlayedSeconds = 599 })) == false, "Due : 9 min 59 : pas encore")
	check(Auto.Due(state({ PlayedSeconds = 3600 })) == true, "Due : 1 h, jamais ouverte : ouvre")
	check(Auto.Due(state({ On = false })) == false, "Due : coupé : jamais")
	check(Auto.Due(state({ Done = true })) == false, "Due : déjà ouverte dans la séance : jamais")
	check(Auto.Due(state({ GiftOn = false })) == false, "Due : pas de cadeau du groupe : jamais")
	check(Auto.Due(state({ Claimed = true })) == false, "Due : cadeau pris : jamais")
	local unknown = state(); unknown.Claimed = nil
	check(Auto.Due(unknown) == false, "Due : état du cadeau pas encore connu : attend")
	check(Auto.Due(state({ TutorialStep = 3 })) == false, "Due : tuto en cours (étape 3) : attend")
	local noTuto = state(); noTuto.TutorialStep = nil
	check(Auto.Due(noTuto) == true, "Due : pas d'attribut de tuto : ouvre")
	check(Auto.Due(state({ RewardsOpen = true })) == false, "Due : UI_Rewards déjà ouvert : attend")
	check(Auto.Due(state({ OtherWindow = true })) == false, "Due : autre fenêtre allumée : attend")
	check(Auto.Due(state({ Masked = true })) == false, "Due : masque du HUD (ouverture de colis) : attend")

	-- OtherWindow sur un faux PlayerGui.
	local function gui(name, enabled, group)
		local g = { Name = name, Enabled = enabled, __attr = { ScreenGroup = group } }
		function g:IsA(class) return class == "ScreenGui" end
		function g:GetAttribute(k) return self.__attr[k] end
		return g
	end
	local function folder(children)
		local f = {}
		function f:GetChildren() return children end
		return f
	end
	local rewards = gui("UI_Rewards", true, "Menu")
	local hud = gui("UI_HUD", true, nil)
	local shop = gui("UI_RobuxShop_v2", false, "Menu")
	check(Auto.OtherWindow(folder({ rewards, hud, shop }), rewards) == false, "OtherWindow : HUD sans groupe et boutique éteinte : aucune")
	shop.Enabled = true
	check(Auto.OtherWindow(folder({ rewards, hud, shop }), rewards) == true, "OtherWindow : boutique « Menu » allumée : oui")
	check(Auto.OtherWindow(folder({ rewards, hud }), rewards) == false, "OtherWindow : UI_Rewards lui-même ne compte pas")
	check(Auto.OtherWindow(folder({ gui("UI_Toast", true, "") }), nil) == false, "OtherWindow : groupe vide : non")
	check(Auto.OtherWindow(nil, nil) == false, "OtherWindow : pas de PlayerGui : non")
end

print(`banc clement1412 zones : {checks} vérification(s), {fails} échec(s)`)
