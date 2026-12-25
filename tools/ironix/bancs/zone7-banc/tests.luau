--!nocheck
-- L-771 : scénarios du banc zone7 (voir run.sh). SOURCES est posé par run.sh.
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
local function near(a, b, rel)
	return type(a) == "number" and math.abs(a - b) <= math.abs(b) * (rel or 1e-9)
end
Color3 = setmetatable({}, { __index = function() return function() return {} end end })
-- Faux types Roblox lus au chargement de quelques Config (valeurs jamais vérifiées ici).
local function ctor() return setmetatable({}, { __index = function() return function() return {} end end }) end
Vector3, Vector2, UDim, UDim2, NumberRange, ColorSequence, NumberSequence, TweenInfo, CFrame = ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor()
Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end })
local DEV_GAME = 10774974820 -- jeu DEV (Balance.Profiles.DevGameId)

-- Faux objets de la map (NextZoneService.ApplyMapEnds).
local function inst(name, parent, attrs)
	local o = { Name = name, __kids = {}, __attrs = attrs or {} }
	function o:GetAttribute(k) return self.__attrs[k] end
	function o:FindFirstChild(n) return self.__kids[n] end
	function o:IsDescendantOf(root)
		local p = rawget(self, "__parent")
		while p ~= nil do
			if p == root then return true end
			p = rawget(p, "__parent")
		end
		return false
	end
	setmetatable(o, {
		__index = function(self, k) if k == "Parent" then return rawget(self, "__parent") end return nil end,
		__newindex = function(self, k, v)
			if k == "Parent" then
				local old = rawget(self, "__parent")
				if old then old.__kids[self.Name] = nil end
				rawset(self, "__parent", v)
				if v then v.__kids[self.Name] = self end
			else
				rawset(self, k, v)
			end
		end,
	})
	if parent then o.Parent = parent end
	return o
end

-- Monde : vrais modules de src/shared (et NextZoneService) chargés dans un faux arbre ; `edit` change un texte source.
local function world(gameId, edit)
	local workspace = inst("Workspace")
	local serverStorage = inst("ServerStorage")
	local tagged = {}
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
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0 }
	function fakeGame:GetService(name)
		if name == "ReplicatedStorage" then return replicated end
		if name == "Workspace" then return workspace end
		if name == "ServerStorage" then return serverStorage end
		if name == "CollectionService" then
			return { GetTagged = function(_, tag) return tagged[tag] or {} end }
		end
		return setmetatable({}, { __index = function() return function() return false end end })
	end
	local cache = {}
	local function req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		if path == "shared/Config/Features" then
			-- L-1019 (Cantin 23/12) : Zone7Dev est allumé dans le fichier ; ce banc part de la zone éteinte puis l'allume lui-même.
			local n
			src, n = string.gsub(src, "\tZone7Dev = true,", "\tZone7Dev = false,")
			assert(n == 1, "Zone7Dev = true introuvable")
			src = string.gsub(src, "\n\t(Zone%d+Dev) = true,", "\n\t%1 = false,") -- zones 8 à 12 allumées au DEV une par une : bancs zone7dev, zones8a12
		end
		if edit then src = edit(path, src) end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({
			script = n,
			game = fakeGame,
			Instance = { new = function(class) local o = inst(class); o.ClassName = class; return o end },
		}, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	local shared = node("shared")
	local W = {
		Features = req(shared.Config.Features),
		Zones = req(shared.Config.Zones),
		Balance = req(shared.Config.Balance),
		Rarities = req(shared.Config.Rarities),
		Items = req(shared.Config.Items),
		Formulas = req(shared.Config.Formulas),
		Index = req(shared.Config.Index),
		BoxModel = req(shared.BoxModel),
		Attributes = req(shared.Contract.Attributes),
		Tags = req(shared.Contract.Tags),
		Definitions = req(shared.Net.Definitions),
		NextZone = req(node("server").Services.NextZoneService),
		workspace = workspace, serverStorage = serverStorage, tagged = tagged,
		req = req, shared = shared,
	}
	return W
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
local DEV_ON = features({ { "\tZone7Dev = false,", "\tZone7Dev = true," } })
local PROD_ON = features({ { "\tZone7 = false,", "\tZone7 = true," } })

local function argMax(W, remote, argName)
	for _, def in W.Definitions.List do
		if def.Name == remote then
			for _, arg in def.Args do
				if arg.Name == argName then return arg.Max end
			end
		end
	end
	return nil
end
local function folder(names)
	local set = {}
	for _, n in names do set[n] = { Name = n, IsA = function(_, c) return c == "Model" end } end
	return { FindFirstChild = function(_, name) return set[name] end }
end
local Z7_DRAWN = {
	Epic = { "Z7_Eventail", "Z7_BolDeRamen", "Z7_Shuriken", "Z7_ChatPorteBonheur" },
	Legendary = { "Z7_MasqueDOni", "Z7_BonsaiCerisier", "Z7_CarpeKoi", "Z7_Katana" },
	Mythic = { "Z7_ArmureDeSamourai", "Z7_TempleMiniature", "Z7_DragonJaponais" },
}
local FOX = "Z7_RenardANeufQueues"

---------------------------------------------------------------------------------------------------------------------
-- 1. Éteint (le fichier) : le jeu d'avant, 6 zones partout.
for _, case in { { "DEV", DEV_GAME }, { "PROD", 0 } } do
	local tag, W = case[1], world(case[2])
	check(string.find(SOURCES["shared/Config/Features.luau"], "\n\tZone7 = false,", 1, true) ~= nil and string.find(SOURCES["shared/Config/Features.luau"], "\n\tZone7Dev = true,", 1, true) ~= nil, "le fichier : zone 7 éteinte en PROD, allumée au DEV (Cantin 23/12, L-1019)")
	check(W.Features.Zone7 == false and W.Features.Zone7Dev == false, tag .. " : zone 7 éteinte pour ce cas")
	check(#W.Zones == 6 and W.Zones[7] == nil, tag .. " éteint : 6 zones")
	check(W.Zones[6].WindowHP == 101694915 and W.Zones[6].Theme == "Ancient Greece", tag .. " éteint : zone 6 inchangée (101 694 915 PV)")
	check(W.Zones[5].WindowHP == 8702929, tag .. " éteint : zone 5 inchangée (8 702 929 PV)")
	check(W.Rarities.ZoneOdds[7] == nil and W.Rarities.ZoneRarities[7] == nil, tag .. " éteint : pas de ZoneOdds[7]")
	local z7 = 0
	for id in W.Items.ById do if string.sub(id, 1, 3) == "Z7_" then z7 += 1 end end
	check(z7 == 0 and W.Items.ByZone[7] == nil, tag .. " éteint : aucun objet Z7_ au catalogue")
	check(#W.Items.Secrets == 1 and W.Items.Secrets[1].Id == "Secret_ToilettesEnOr", tag .. " éteint : un seul Secret (Toilettes en or)")
	check(W.Items.OtherAssets.ITM_Z7_Katana == true and W.Items.OtherAssets["ITM_" .. FOX] == true, tag .. " éteint : modèles ITM_Z7_ tolérés (ContractChecker)")
	check(#W.BoxModel.Names() == 20, tag .. " éteint : 20 noms de colis par zone")
	local m, z = W.BoxModel.Pick(folder({ "BOX_Epic", "BOX_Z7_Epic" }), 7, "Epic")
	check(m and m.Name == "BOX_Epic" and z == nil, tag .. " éteint : zone 7 → repli BOX_Epic")
	check(argMax(W, "RevealStarted", "scaleZone") == 6 and argMax(W, "RevealPick", "scaleZone") == 6 and argMax(W, "Disguise", "zone") == 6, tag .. " éteint : remotes bornés à 6")
	check(W.Index.ZoneCount == 6 and W.Index.ZoneRewards[7] == nil, tag .. " éteint : Index à 6 zones")
	check(W.Attributes.Zone.Min == 1 and W.Attributes.Zone.Max == 12, tag .. " : le contrat accepte Zone = 7 à 12 (pose avant l'allumage)")
	-- Fins du couloir : la zone 6 reste, la 7 est rangée.
	local map = inst("Map", W.workspace)
	local end6 = inst("Fin6", map, { Zone = 6 })
	local end7 = inst("Fin7", map, { Zone = 7 })
	inst("NextZoneWall", end6); inst("NextZoneWall", end7)
	W.tagged.MapEnd = { end6, end7 }
	local moved = W.NextZone.ApplyMapEnds(nil)
	check(moved == 1 and end6.Parent == map and end7.Parent == W.serverStorage:FindFirstChild("MapEndsOff"), tag .. " éteint : fin de la zone 6 gardée, fin de la zone 7 rangée")
end
do -- sans fin taguée : rien ne bouge
	local W = world(DEV_GAME)
	check(W.NextZone.ApplyMapEnds(nil) == 0 and W.serverStorage:FindFirstChild("MapEndsOff") == nil, "aucune fin taguée : rien ne bouge, aucun dossier créé")
end

---------------------------------------------------------------------------------------------------------------------
-- 2. Allumé (Zone7Dev dans le jeu DEV ; Zone7 en PROD) : 7 zones.
for _, case in { { "DEV + Zone7Dev", DEV_GAME, DEV_ON }, { "PROD + Zone7", 0, PROD_ON } } do
	local tag, W = case[1], world(case[2], case[3])
	check(#W.Zones == 7, tag .. " : 7 zones")
	local z = W.Zones[7]
	check(z ~= nil and z.Index == 7 and z.Theme == "Japan", tag .. " : zone 7 « Japan »")
	if z == nil then continue end
	check(z.Stores[1] == "Shogun's Armory" and z.Stores[2] == "Nine Tails Shrine", tag .. " : magasins affichés")
	check(z.StoreIds[1] == "ShogunsArmory" and z.StoreIds[2] == "NineTailsShrine", tag .. " : StoreIds (STORE_Z7_ShogunsArmory, STORE_Z7_NineTailsShrine)")
	-- Cantin 22/12 (note 2026-12-22_calage_zones_7_a_12.md) : 120T (avant 3,2Qa), vitrine cassable seul (avant : à deux).
	check(z.SpeedRequired == 120e12, tag .. " : Speed du panneau 120T (table 2), obtenu " .. tostring(z.SpeedRequired))
	check(z.Kit[1] == "MagmaHammer" and z.Kit[2] == "Royal" and z.AdvisedDamage == 8000000, tag .. " : kit Magma Hammer + Royal, force demandée 8M")
	check(z.WindowHP == 217573222, tag .. " : PV 217 573 222 (2 × 108 786 611, Cantin 25/12 : plus dure que la zone 6), obtenu " .. tostring(z.WindowHP))
	check(W.Zones[6].WindowHP == 101694915, tag .. " : la zone 6 garde ses PV (101 694 915)")
	check(z.AdvisedSpeed > 142.5 and z.AdvisedSpeed < 143.5, tag .. " : marche conseillée ≈ 143, obtenu " .. tostring(z.AdvisedSpeed))
	check(z.GuardSpeed > 131.0 and z.GuardSpeed < 132.2, tag .. " : vigile ≈ 131,6 (0,9 × marche + 1 à l'échelle 1), obtenu " .. tostring(z.GuardSpeed))
	-- L-873 : 569 avec la map courte (Balance.ShortCorridor, DEV et TEST), 1 050 coupé.
	local returnDistance = if W.Balance.ShortCorridor then 569 else 1050
	check(z.ReturnDistance == returnDistance, tag .. ` : distance de retour {returnDistance}`)
	check(z.AdvisedSpeed > W.Zones[6].AdvisedSpeed and z.SpeedRequired > W.Zones[6].SpeedRequired, tag .. " : plus dur que la zone 6")
	-- Raretés.
	local o = W.Rarities.ZoneOdds[7]
	check(o ~= nil and o.Epic == 38.9 and o.Legendary == 36.4 and o.Mythic == 24.235 and o.Secret == 0.465 and o.Rare == nil and o.Common == nil, tag .. " : ZoneOdds[7] = E 38,9 / L 36,4 / M 24,235 / S 0,465")
	if o then
		local sum = 0
		for _, v in o do sum += v end
		check(math.abs(sum - 100) < 1e-9, tag .. " : ZoneOdds[7] fait 100 %")
	end
	check(W.Rarities.ZoneOdds[6].Rare == 38.9 and W.Rarities.ZoneOdds[6].Secret == 0.045, tag .. " : ZoneOdds[6] inchangé")
	check(W.Rarities.FirstZone.Mythic == 6 and W.Rarities.FirstZone.Secret == 6, tag .. " : première zone du Mythique et du Secret inchangée (6)")
	-- Objets : 11 tirables aux bonnes raretés, le renard parmi les Secrets.
	local by = W.Items.ByZone[7]
	check(by ~= nil and #by.Rare == 0 and #by.Common == 0, tag .. " : aucun Commun ni Rare en zone 7")
	for rarity, ids in Z7_DRAWN do
		local list = by and by[rarity] or {}
		local same = #list == #ids
		for i, id in ids do same = same and list[i] ~= nil and list[i].Id == id and list[i].Zone == 7 and list[i].Rank == i end
		check(same, tag .. " : " .. rarity .. " de la zone 7 dans l'ordre de Clément")
	end
	local fox = W.Items.ById[FOX]
	check(fox ~= nil and fox.Rarity == "Secret" and fox.Zone == 7 and fox.Rank == 1 and fox.DisplayName == "Nine-Tailed Fox", tag .. " : renard = Secret de la zone 7 (Cantin 22/12)")
	check(#W.Items.Secrets == 1 and W.Items.Secrets[1].Id == "Secret_ToilettesEnOr", tag .. " : Secrets de toutes zones = Toilettes seules")
	check(W.Items.ById.Z7_Katana.DisplayName == "Katana" and W.Items.ById.Z7_DragonJaponais.DisplayName == "Eastern Dragon", tag .. " : noms affichés")
	check(W.Items.OtherAssets.ITM_Z7_Katana == nil and W.Items.OtherAssets["ITM_" .. FOX] == nil, tag .. " : modèles Z7 attendus (plus « autre catalogue »)")
	-- Tirage : chaque objet de la zone 7 sort, jamais un objet d'une autre zone.
	math.randomseed(771)
	local rng = { NextNumber = function() return math.random() end }
	local seen, foreign = {}, 0
	for _, rarity in { "Epic", "Legendary", "Mythic" } do
		for _ = 1, 400 do
			local item = W.Items.Pick(7, rarity, rng)
			if item == nil or item.Zone ~= 7 or item.Rarity ~= rarity then foreign += 1 else seen[item.Id] = true end
		end
	end
	local count = 0
	for _ in seen do count += 1 end
	check(count == 11 and foreign == 0, tag .. " : les 11 objets tirables sortent en zone 7 (" .. count .. ", " .. foreign .. " hors zone)")
	local wrong = 0
	for _ = 1, 400 do
		local seven, six = W.Items.Pick(7, "Secret", rng), W.Items.Pick(6, "Secret", rng)
		if seven == nil or seven.Id ~= FOX or six == nil or six.Id ~= "Secret_ToilettesEnOr" then wrong += 1 end
	end
	check(wrong == 0, tag .. " : un Secret de la zone 7 donne le renard, un Secret de la zone 6 les Toilettes")
	check(W.Items.Pick(7, "Rare", rng) == nil and W.Items.Pick(7, "Common", rng) == nil, tag .. " : aucun Rare ni Commun tiré en zone 7")
	-- Revenus (table 2 : 25^rareté × 10^(zone − 1) × 1,1^(rang − 1)), attendus écrits à la main.
	check(near(W.Formulas.ItemIncome("Z7_Eventail"), 15625e6), tag .. " : Folding Fan 1,5625e10 $/s")
	check(near(W.Formulas.ItemIncome("Z7_MasqueDOni"), 390625e6), tag .. " : Oni Mask 3,90625e11 $/s")
	check(near(W.Formulas.ItemIncome("Z7_DragonJaponais"), 1.181640625e13), tag .. " : Eastern Dragon 1,18e13 $/s")
	check(near(W.Formulas.ItemIncome(FOX), 244140625e6), tag .. " : renard 244 T $/s (Secret de la zone 7)")
	local max = 0
	for id in W.Items.ById do
		if string.sub(id, 1, 3) == "Z7_" then max = math.max(max, W.Formulas.ItemIncome(id)) end
	end
	check(max == W.Formulas.ItemIncome(FOX), tag .. " : le renard est l'objet Z7 le plus rentable")
	-- 2^53 = 9 007 199 254 740 992 : base sous la limite exacte (les mutations la passent depuis le 22/12 : 244 T × 100 ;
	-- sommes d'argent exactes au-delà par BigMoneySafe).
	check(max < 9007199254740992, tag .. " : revenu max Z7 sous 2^53")
	-- Colis, remotes, Index.
	local names = W.BoxModel.Names()
	local set = {}
	for _, n in names do set[n] = true end
	check(#names == 23 and set.BOX_Z7_Epic and set.BOX_Z7_Legendary and set.BOX_Z7_Mythic and not set.BOX_Z7_Rare, tag .. " : 23 noms de colis (BOX_Z7_Epic, _Legendary, _Mythic)")
	local m, mz = W.BoxModel.Pick(folder({ "BOX_Epic", "BOX_Z7_Epic" }), 7, "Epic")
	check(m and m.Name == "BOX_Z7_Epic" and mz == 7, tag .. " : colis de zone 7 pris s'il existe")
	m, mz = W.BoxModel.Pick(folder({ "BOX_Legendary" }), 7, "Legendary")
	check(m and m.Name == "BOX_Legendary" and mz == nil, tag .. " : sans BOX_Z7_Legendary, repli BOX_Legendary")
	m, mz = W.BoxModel.Pick(folder({ "BOX_Epic", "BOX_Z8_Epic" }), 8, "Epic")
	check(m and m.Name == "BOX_Epic" and mz == nil, tag .. " : zone 8 inconnue, repli")
	check(argMax(W, "RevealStarted", "scaleZone") == 7 and argMax(W, "RevealPick", "scaleZone") == 7 and argMax(W, "Disguise", "zone") == 7, tag .. " : remotes acceptent la zone 7")
	check(W.Index.ZoneCount == 7 and W.Index.ZoneRewards[7] ~= nil and #W.Index.ByZone[7] == 12, tag .. " : Index à 7 zones (12 objets en zone 7, prime de zone)")
	-- Vraie chance d'un objet de zone 7 (Shared/ItemOdds : colis du rayon de sa zone) : définie, entre 0 et 1.
	local okOdds, odds = pcall(function() return W.req(W.shared.ItemOdds) end)
	if okOdds then
		local total = 0
		for _, ids in Z7_DRAWN do
			for _, id in ids do
				local c = odds.Chance(id)
				check(type(c) == "number" and c > 0 and c < 1, tag .. " : ItemOdds.Chance(" .. id .. ") défini")
				total += c or 0
			end
		end
		if VERBOSE then print(`{tag} : part des 11 objets tirables de la zone 7 (sans mutation) = {total}`) end
	else
		check(false, tag .. " : Shared/ItemOdds se charge (" .. tostring(odds) .. ")")
	end
	-- Fins du couloir : la zone 7 reste, la 6 s'ouvre.
	local map = inst("Map", W.workspace)
	local end6 = inst("Fin6", map, { Zone = 6 })
	local end7 = inst("Fin7", map, { Zone = 7 })
	local work = inst("_PROTO_Fin", W.workspace)
	local endWork = inst("FinTravail", work, { Zone = 6 })
	W.tagged.MapEnd = { end6, end7, endWork }
	local moved = W.NextZone.ApplyMapEnds(nil)
	check(moved == 1 and end7.Parent == map and end6.Parent == W.serverStorage:FindFirstChild("MapEndsOff") and endWork.Parent == work, tag .. " : fin de la zone 7 gardée, fin de la zone 6 rangée, dossier de travail ignoré")
end

-- 3. Le catalogue v2 (ItemsV3 coupé) n'allume jamais la zone 7, même avec l'interrupteur.
do
	local W = world(0, features({ { "\tZone7 = false,", "\tZone7 = true," }, { "\tItemsV3 = true,", "\tItemsV3 = false," }, { "\tItemsV3Dev = true,", "\tItemsV3Dev = false," } }))
	check(#W.Zones == 6 and W.Rarities.ZoneOdds[7] == nil and W.Items.ById.Z7_Katana == nil, "catalogue v2 : zone 7 éteinte (objets v3 seulement)")
end

-- 4. Le reste du code suit le nombre de zones (source).
local cc = SOURCES["server/Services/ContractChecker.luau"]
check(string.find(cc, "spec.PerZone * ZONE_COUNT", 1, true) ~= nil and string.find(cc, "zoneOf > ZONE_COUNT and zoneOf <= zone.Max", 1, true) ~= nil, "ContractChecker : comptes par zone allumée, zone préparée non comptée")
local tel = SOURCES["server/Services/TelemetryService.luau"]
check(string.find(tel, "local MAX_ZONE = 6", 1, true) == nil and string.find(tel, "Config.Zones", 1, true) ~= nil, "TelemetryService : MAX_ZONE suit Config/Zones")
local tags = SOURCES["shared/Contract/Tags.luau"]
check(string.find(tags, '{ Tag = "MapEnd", PerZone = 1, NeedsZone = true', 1, true) ~= nil, "Contract/Tags : MapEnd (facultatif, Zone)")

print(`banc zone7 : {checks} vérification(s), {fails} échec(s)`)
