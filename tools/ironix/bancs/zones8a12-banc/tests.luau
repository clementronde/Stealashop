-- Scénarios du banc zones8a12 (voir run.sh). SOURCES est posé par run.sh. Attendus écrits à la main d'après la note
-- docs/claude/notes/2026-12-22_calage_zones_7_a_12.md et le plan du 21/12, jamais recalculés avec la formule du jeu.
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
local function same(got, want, what)
	check(got == want, `{what} : attendu {want}, obtenu {got}`)
end
local function near(got, want, what, rel)
	check(type(got) == "number" and math.abs(got - want) <= math.abs(want) * (rel or 1e-9), `{what} : attendu {want}, obtenu {got}`)
end
local function ctor() return setmetatable({}, { __index = function() return function() return {} end end }) end
Color3, Vector3, Vector2, UDim, UDim2, NumberRange, ColorSequence, NumberSequence, TweenInfo, CFrame = ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor()
Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end })
local DEV_GAME = 10774974820
local TOILET = "Secret_ToilettesEnOr"

-- Monde : vrais modules de src/shared dans un faux arbre ; `flags` : interrupteurs de Config/Features passés à true (nil : le fichier tel quel).
-- L-1028 : `absent` : objets sans modèle dans la place (nil : pas de dossier Assets/Items) ; `side` : "client" (avec l'attribut Missing
-- de `attribute`) ou "edit" (Studio, jeu arrêté).
local function world(flags, gameId, without, absent, side, attribute)
	local W, nodes, cache = { assets = {} }, {}, {}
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
		function n:GetAttribute(key) return if key == "Missing" and side == "client" then attribute else nil end
		function n:SetAttribute(key, value) W.attributes = { [`{self.Name}.{key}`] = value } end
		return setmetatable(n, { __index = function(self, k) return rawget(self, "__kids")[k] end })
	end
	for path in SOURCES do if path ~= without then node((string.gsub(path, "%.luau$", ""))) end end
	for _, name in { "DataService", "PlotService" } do node("server/Services/" .. name) end
	local plots = { FindFirstChild = function(_, name) return W.assets[name] end }
	local items = if absent then { FindFirstChild = function(_, name) return if absent[string.sub(name, 5)] then nil else { Name = name } end } else nil
	local assets = { FindFirstChild = function(_, name) return if name == "Plots" then plots elseif name == "Items" and side ~= "client" then items else nil end }
	local replicated = { Shared = node("shared") }
	function replicated:FindFirstChild(c) return if c == "Assets" then assets else self[c] end
	replicated.WaitForChild = replicated.FindFirstChild
	local services = {
		ReplicatedStorage = replicated,
		RunService = { IsStudio = function() return side == "edit" end, IsRunning = function() return false end, IsServer = function() return side ~= "client" end, IsClient = function() return side == "client" end },
	}
	local game = { GameId = gameId or 0, PlaceId = 0, PrivateServerOwnerId = 0 }
	function game:GetService(name)
		return services[name] or setmetatable({}, { __index = function() return function() return false end end })
	end
	cache["server/Services/DataService"], cache["server/Services/PlotService"] = {}, {}
	function W.req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		if path == "shared/Config/Features" and flags then
			-- L-1019 (Cantin 23/12) : les zones s'allument au DEV une par une dans le fichier ; chaque cas part de tout éteint.
			local k
			src = string.gsub(src, "\n\t(Zone%d+Dev) = true,", "\n\t%1 = false,")
			for _, flag in flags do
				src, k = string.gsub(src, `\n\t{flag} = false,`, `\n\t{flag} = true,`)
				assert(k == 1, `{flag} = false introuvable`)
			end
		end
		local fn = assert(loadstring(src, "=" .. path))
		setfenv(fn, setmetatable({ script = n, game = game, workspace = { GetAttribute = function() return nil end }, require = W.req, warn = function() end }, { __index = getfenv(0) }))
		cache[path] = fn()
		return cache[path]
	end
	function W.config(name) return W.req(node("shared/Config/" .. name)) end
	function W.shared(name) return W.req(node("shared/" .. name)) end
	function W.service(name) return W.req(node("server/Services/" .. name)) end
	-- Morceau du vrai fichier `path`, de `from` à `to` compris, chargé avec `env`.
	function W.extract(path, from, to, env, tail)
		local src = SOURCES[path]
		local a = assert(string.find(src, from, 1, true), `{path} : {from} introuvable`)
		local _, b = string.find(src, to, a, true)
		local fn = assert(loadstring(string.sub(src, a, assert(b)) .. (tail or ""), "=" .. path))
		setfenv(fn, setmetatable(env, { __index = getfenv(0) }))
		return fn()
	end
	return W
end

-- Attendus par zone ----------------------------------------------------------------------------------------------------
-- Items : ItemId sans « Z<n>_ », nom, $/s de base (ordre de l'Index : 4 Épiques, 4 Légendaires, 3 Mythiques, le gros lot).
local WANT = {
	[7] = { Speed = 120e12, Walk = 143, TapisCost = 13e15, Gain = 550e6, Find = 30e9, Variant = "Japan", Trail = { "Sakura", 40, 20e15 }, Reward = 6e15, RewardText = "+$6Qa", ReqAnnounce = 9765625e6, LuckLow = 1e12, LuckHigh = 1e14, OddsLow = 5e11, OddsHigh = 5e13 },
	[8] = { Speed = 800e12, Walk = 150, TapisCost = 2.5e18, Gain = 3.2e9, Find = 200e9, Variant = "Hamster", Trail = { "Paws", 64, 3.5e18 }, Reward = 900e15, RewardText = "+$900Qa", ReqAnnounce = 97.65625e12, LuckLow = 1e14, LuckHigh = 1e16, OddsLow = 5e13, OddsHigh = 5e15,
		Stores = "PetPalace,ExoticPets", Theme = "Pet Shop", Items = {
			{ "Hamster", "Hamster", 156.25e9 }, { "Lapin", "Bunny", 171.875e9 }, { "Fennec", "Fennec Fox", 189.0625e9 }, { "Chiot", "Puppy", 207.96875e9 },
			{ "Husky", "Husky", 3.90625e12 }, { "PandaRoux", "Red Panda", 4.296875e12 }, { "Paon", "Peacock", 4.7265625e12 }, { "Cameleon", "Chameleon", 5.19921875e12 },
			{ "BebeTigreBlanc", "White Tiger Cub", 97.65625e12 }, { "BebePanda", "Baby Panda", 107.421875e12 }, { "AxolotlDore", "Golden Axolotl", 118.1640625e12 },
			{ "BebeLicorne", "Baby Unicorn", 2.44140625e15 } } },
	[9] = { Speed = 6e15, Walk = 157, TapisCost = 75e18, Gain = 18e9, Find = 1e12, Variant = "Forge", Trail = { "Runes", 100, 110e18 }, Reward = 15e18, RewardText = "+$15Qi", ReqAnnounce = 976.5625e12, LuckLow = 1e16, LuckHigh = 1e18, OddsLow = 5e15, OddsHigh = 5e17,
		Stores = "LonghouseTraders,RuneForge", Theme = "Viking", Items = {
			{ "ChopeDHydromel", "Mead Tankard", 1.5625e12 }, { "CorneABoire", "Drinking Horn", 1.71875e12 }, { "PierreRunique", "Rune Stone", 1.890625e12 }, { "BouclierRond", "Round Shield", 2.0796875e12 },
			{ "CasqueViking", "Viking Helmet", 39.0625e12 }, { "Hache", "Bearded Axe", 42.96875e12 }, { "CorbeauDOdin", "Odin's Raven", 47.265625e12 }, { "SerpentDeMer", "Sea Serpent", 51.9921875e12 },
			{ "Drakkar", "Longship", 976.5625e12 }, { "LoupGeant", "Giant Wolf", 1074.21875e12 }, { "Valkyrie", "Valkyrie Statue", 1181.640625e12 },
			{ "MarteauDeThor", "Thor's Hammer", 24.4140625e15 } } },
	[10] = { Speed = 60e15, Walk = 166, TapisCost = 850e18, Gain = 100e9, Find = 6e12, Variant = "Egypt", Trail = { "Scarabs", 160, 1.3e21 }, Reward = 150e18, RewardText = "+$150Qi", ReqAnnounce = 9.765625e15, LuckLow = 1e18, LuckHigh = 1e20, OddsLow = 5e17, OddsHigh = 5e19,
		Stores = "PharaohsBazaar,TombTreasures", Theme = "Ancient Egypt", Items = {
			{ "Ankh", "Ankh", 15.625e12 }, { "ScarabeeSacre", "Sacred Scarab", 17.1875e12 }, { "OeilDHorus", "Eye of Horus", 18.90625e12 }, { "ChatEgyptien", "Egyptian Cat", 20.796875e12 },
			{ "Cobra", "Cobra", 390.625e12 }, { "Chameau", "Camel", 429.6875e12 }, { "SceptreDuPharaon", "Pharaoh's Scepter", 472.65625e12 }, { "Momie", "Mummy", 519.921875e12 },
			{ "Sarcophage", "Sarcophagus", 9.765625e15 }, { "Sphinx", "Sphinx", 10.7421875e15 }, { "PyramideDOr", "Golden Pyramid", 11.81640625e15 },
			{ "MasqueDeToutankhamon", "Mask of Tutankhamun", 244.140625e15 } } },
	[11] = { Speed = 900e15, Walk = 175, TapisCost = 8.5e21, Gain = 600e9, Find = 40e12, Variant = "Castle", Trail = { "DragonFire", 250, 13e21 }, Reward = 1.5e21, RewardText = "+$1.5Sx", ReqAnnounce = 97.65625e15, LuckLow = 1e20, LuckHigh = 1e22, OddsLow = 5e19, OddsHigh = 5e21,
		Stores = "RoyalArmory,DragonsRoost", Theme = "Knights", Items = {
			{ "Bouclier", "Knight's Shield", 156.25e12 }, { "Epee", "Knight's Sword", 171.875e12 }, { "Grimoire", "Spellbook", 189.0625e12 }, { "Couronne", "Royal Crown", 207.96875e12 },
			{ "Armure", "Knight's Armor", 3.90625e15 }, { "ChevalEnArmure", "Armored Horse", 4.296875e15 }, { "Graal", "Holy Grail", 4.7265625e15 }, { "ChateauMiniature", "Miniature Castle", 5.19921875e15 },
			{ "Trone", "Royal Throne", 97.65625e15 }, { "Princesse", "Princess", 107.421875e15 }, { "DragonDeGlace", "Ice Dragon", 118.1640625e15 },
			{ "DragonDeFeu", "Fire Dragon", 2.44140625e18 } } },
	[12] = { Speed = 8e18, Walk = 183, TapisCost = 90e21, Gain = 4e12, Find = 200e12, Variant = "Turtle", Trail = { "Tide", 400, 140e21 }, Reward = 20e21, RewardText = "+$20Sx", ReqAnnounce = 976.5625e15, LuckLow = 1e22, LuckHigh = 1e24, OddsLow = 5e21, OddsHigh = 5e23,
		Stores = "PearlVault,CoralPalace", Theme = "Atlantis", Items = {
			{ "Corail", "Coral", 1.5625e15 }, { "CoquillageAPerle", "Pearl Shell", 1.71875e15 }, { "Meduse", "Jellyfish", 1.890625e15 }, { "Hippocampe", "Seahorse", 2.0796875e15 },
			{ "Tortue", "Sea Turtle", 39.0625e15 }, { "Scaphandre", "Diving Suit", 42.96875e15 }, { "Requin", "Shark", 47.265625e15 }, { "EpaveDeBateau", "Shipwreck", 51.9921875e15 },
			{ "SousMarin", "Submarine", 976.5625e15 }, { "Sirene", "Mermaid", 1074.21875e15 }, { "TempleEnglouti", "Sunken Temple", 1181.640625e15 },
			{ "TridentDePoseidon", "Poseidon's Trident", 610.3515625e18 } } },
}
local RARITY_OF = { "Epic", "Epic", "Epic", "Epic", "Legendary", "Legendary", "Legendary", "Legendary", "Mythic", "Mythic", "Mythic" }
local function jackpotOf(zone) return if zone == 12 then "Divine" else "Secret" end
local ORDER = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine" }

-- Bornes communes à tous les états : chaque table rangée par zone couvre exactement les zones ouvertes, et chaque fonction qui les
-- lit répond pour toutes, sans erreur.
local function bounds(W, last, tag)
	local Zones, Rarities, Items, Index, Formulas = W.config("Zones"), W.config("Rarities"), W.config("Items"), W.config("Index"), W.config("Formulas")
	local Upgrades, Cosmetics, Rewards, Lockpick = W.config("Upgrades"), W.config("Cosmetics"), W.config("Rewards"), W.config("Lockpick")
	local BoxModel, ZoneBoxOdds, ZoneLuckScale, StoreHazards = W.shared("BoxModel"), W.shared("ZoneBoxOdds"), W.shared("ZoneLuckScale"), W.config("StoreHazards")
	same(#Zones, last, tag .. " : zones ouvertes")
	same(#Rarities.ZoneOdds, last, tag .. " : chances du rayon, une ligne par zone ouverte")
	local loose = 0
	for zone in Rarities.ZoneOdds do if type(zone) ~= "number" or zone > last then loose += 1 end end
	for zone in Items.ByZone do if zone > last then loose += 1 end end
	same(loose, 0, tag .. " : rien au-delà de la dernière zone ouverte")
	same(#Index.RarityFinds.Speed, last, tag .. " : une prime de rareté par zone ouverte")
	same(#Index.ZoneRewards, last, tag .. " : une récompense d'Index par zone ouverte")
	same(#BoxModel.Names(), ({ [6] = 20, [7] = 23, [8] = 27, [9] = 30, [10] = 34, [11] = 38, [12] = 41 })[last], tag .. " : noms de colis")
	same(Upgrades.ById.Treadmill.MaxLevel, 18 + last, tag .. " : achats du tapis")
	same(#Upgrades.ById.Treadmill.Costs, 18 + last, tag .. " : un prix par achat du tapis")
	same(#Cosmetics.Trails, 15 + last, tag .. " : nombre de trails")
	local gain = 0
	for level = 0, 18 + last do
		local now = Formulas.TreadmillGain(level)
		check(now > gain, `{tag} : le tapis niveau {level + 1} rapporte plus que le précédent ({now})`)
		gain = now
	end
	same(Formulas.TreadmillGain(18), 6 * 262144, tag .. " : tapis niveau 19, inchangé")
	same(Formulas.TreadmillGain(24), 100663296, tag .. " : tapis niveau 25, inchangé")
	for zone = 1, last do
		local sum = 0
		for id, percent in Rarities.ZoneOdds[zone] do
			sum += percent
			check(#(Items.PoolFor(zone, id) or {}) > 0, `{tag} zone {zone} : des objets pour un tirage {id}`)
		end
		near(sum, 100, `{tag} zone {zone} : les chances du rayon font 100 %`)
		check(BoxModel.ByZone[zone] ~= nil, `{tag} zone {zone} : colis de la zone`)
		check(ZoneLuckScale.zone(zone) == zone and type(Lockpick.OnOpen.ZoneUnits[zone]) == "number", `{tag} zone {zone} : échelle de la Luck`)
		same(Lockpick.OnOpen.ZoneUnits[zone], W.config("ShelfOpen").ZoneDisplay.LuckBounds[zone][1], `{tag} zone {zone} : unité du crochetage = bas de la Luck montrée`)
		if zone > 1 then
			check(Zones[zone].SpeedRequired > Zones[zone - 1].SpeedRequired and Zones[zone].AdvisedSpeed > Zones[zone - 1].AdvisedSpeed, `{tag} zone {zone} : panneau au-dessus de la zone d'avant`)
		end
		-- Colis de zone : toutes les règles, pour toute meilleure zone.
		for name, rule in Rewards.ZoneBox do
			local target = ZoneBoxOdds.Zone(rule, zone)
			local total, top = 0, nil
			for _, entry in ZoneBoxOdds.Chances(rule, target or 0) do
				total += entry.Chance
				top = entry.Id
			end
			check(target ~= nil and target <= last, `{tag} zone {zone} : colis {name} dans une zone ouverte ({target})`)
			-- 23/12 : un débutant ne reçoit jamais un objet des zones du fond (LegendaryAnyZone n'est plus donnée : J7 = Dragon Egg).
			if zone <= 2 then check(target <= 3, `{tag} zone {zone} : colis {name} en zone 3 au plus ({target})`) end
			near(total, 100, `{tag} zone {zone} : colis {name} à 100 %`)
			if name == "NextZone" then check(top ~= "Divine" and top ~= "Secret", `{tag} zone {zone} : colis de la zone suivante sans gros lot ({top})`) end
		end
	end
	for _, rule in { W.config("WeeklyLeaderboard").Rewards[1].Rule, W.config("WeeklyLeaderboard").Rewards[2].Rule, W.config("ArmoredVan").Rewards[1].Rule } do
		for _, entry in ZoneBoxOdds.Chances(rule, last) do check(entry.Id ~= "Divine" and entry.Id ~= "Secret", `{tag} : prix du classement ou du fourgon sans gros lot ({entry.Id})`) end
	end
	-- 23/12 : pluie d'objets et camion seulement dans les zones 1 à 6 ; le jour 7 est un objet fixe de zone 5, jamais une zone au hasard.
	same(math.max(table.unpack(W.config("ItemRain").Zones)), 6, tag .. " : pluie d'objets, zones 1 à 6")
	same(math.max(table.unpack(W.config("TruckEvent").SpawnZones)), 6, tag .. " : camion, zones 1 à 6")
	for day, reward in Rewards.Daily do check(reward.Rule ~= "LegendaryAnyZone", `{tag} : jour {day} sans zone au hasard`) end
	same(#Items.Secrets, 1, tag .. " : un seul Secret de toutes zones")
	same(#Items.Divines, 0, tag .. " : aucun Divin de toutes zones")
end

-- Tirages contre cotes affichées (Shared/ChanceDetails, Shared/ItemOdds), comme zone7prep. Cotes du gros lot, sans mutation (× 0,858) ni
-- taille rare (× 0,95) : Secret, colis Secret 0,465 % × 62,5 / 96,5, plus 0,21 % par les colis Mythiques : 1 sur 238 ; Divin, colis
-- Divin 0,465 % × 60 / 74,5 : 1 sur 328. Écrites « 240 » et « 330 ».
local function draws(W, zone, shelf, jackpot, tag, total) -- L-1028 : jackpot nil : pas livré ; total : objets livrés
	local P3, Items, ItemOdds, ChanceDetails = W.shared("LuckP3"), W.config("Items"), W.shared("ItemOdds"), W.shared("ChanceDetails")
	check(P3.On(), tag .. " : Luck P3 allumée (tirage de référence)")
	math.randomseed(800 + zone)
	local rng = { NextNumber = function() return math.random() end }
	local function roll(weights)
		local total = 0
		for _, id in ORDER do total += weights[id] or 0 end
		local r = math.random() * total
		for _, id in ORDER do
			local w = weights[id] or 0
			if r < w then return id end
			r -= w
		end
		return ORDER[#ORDER]
	end
	local DRAWS, seen, none, weightsOf = 300000, {}, 0, {}
	for id in shelf do weightsOf[id] = P3.ContentWeights(id, 1, zone) end
	for _ = 1, DRAWS do
		local item = Items.Pick(zone, roll(weightsOf[roll(shelf)]), rng)
		if item == nil then none += 1 else seen[item.Id] = (seen[item.Id] or 0) + 1 end
	end
	same(none, 0, tag .. " : aucun tirage vide")
	local shown, sum, count = {}, 0, 0
	for _, box in ChanceDetails.Shelf(zone, { Picks = P3.Steps() }) do
		for _, line in box.Items do shown[line.Id] = (shown[line.Id] or 0) + box.BoxPercent / 100 * line.Percent / 100 end
	end
	local reference = (Items.ByZone[zone].Epic[1] or Items.ByZone[zone].Legendary[1]).Id -- zone 12 du 24/12 : pas d'Épique
	for id, p in shown do
		sum += p
		count += 1
		local n = seen[id] or 0
		check(math.abs(n - DRAWS * p) <= 4.5 * math.sqrt(DRAWS * p) + 1, `{tag} : {id} tiré {n} fois, montré {DRAWS * p}`)
		near((ItemOdds.Chance(id) or 0) / ItemOdds.Chance(reference), p / shown[reference], `{tag} : « 1 IN N » de {id} = la même chance`, 1e-6)
	end
	near(sum, 1, tag .. " : la vue des chances fait 100 %")
	same(count, total or 12, tag .. " : objets montrés")
	for id in seen do check(shown[id] ~= nil, `{tag} : {id} tiré est dans la vue des chances`) end
	if jackpot == nil then return end
	check((seen[jackpot] or 0) > 0 and (seen[TOILET] or 0) == 0, `{tag} : gros lot tiré {seen[jackpot] or 0} fois, Toilettes en or jamais`)
	same(ItemOdds.OneIn(jackpot), if zone == 12 then 330 else 240, tag .. " : cote montrée du gros lot")
end

-- 1. Éteint ---------------------------------------------------------------------------------------------------------------
local ALL = {}
for zone = 7, 12 do table.insert(ALL, `Zone{zone}`) end
local OFF_CASES = {
	{ "éteint, DEV", {}, DEV_GAME },
	{ "éteint, PROD", {}, 0 },
	{ "Zone8 à 12 sans la zone 7", { "Zone8", "Zone9", "Zone10", "Zone11", "Zone12" }, 0 },
	{ "…Dev en PROD", { "Zone7Dev", "Zone8Dev", "Zone12Dev" }, 0 },
}
for _, case in OFF_CASES do
	local tag, W = case[1], world(case[2], case[3])
	local Items, Index, ItemOdds, Rarities, Zones = W.config("Items"), W.config("Index"), W.shared("ItemOdds"), W.config("Rarities"), W.config("Zones")
	bounds(W, 6, tag)
	same(Index.Total, 73, tag .. " : objets de l'Index")
	same(ItemOdds.OneIn(TOILET), 3600, tag .. " : Toilettes en or 1 in 3,600")
	same(W.config("Formulas").ItemIncome(TOILET), 24414062500000, tag .. " : Toilettes en or 24,4 T $/s")
	same(Rarities.FirstZone.Divine, nil, tag .. " : aucune zone à Divin")
	same(Rarities.FirstZone.Secret, 6, tag .. " : le Secret commence en zone 6")
	same(Zones[6].SpeedRequired, 30e12, tag .. " : panneau de la zone 6")
	same(Zones[6].WindowHP, 101694915, tag .. " : PV de la zone 6")
	same(W.config("Announce").ValueMinIncome, 976562500000, tag .. " : seuil des annonces")
	same(W.config("Upgrades").TreadmillLevelVariants, nil, tag .. " : aucun modèle de tapis de zone")
	same(W.config("Upgrades").TreadmillLevelGains, nil, tag .. " : aucun gain de tapis de zone")
	local FINDS = { 150, 15000, 300000, 3000000, 250000000, 6000000000 }
	for zone, want in FINDS do same(Index.RarityFinds.Speed[zone], want, `{tag} : prime de la zone {zone}`) end
	-- Modèles déjà posés par Clément : tolérés, jamais au catalogue.
	for zone = 8, 12 do
		for _, item in WANT[zone].Items do
			local id = `Z{zone}_{item[1]}`
			check(Items.ById[id] == nil and Items.Resolve(id) == nil and Items.OtherAssets["ITM_" .. id] == true, `{tag} : {id} hors catalogue, modèle toléré`)
		end
	end
	-- Un objet déjà possédé d'une zone refermée reste au profil, sans alerte ; un ItemId inconnu, lui, est signalé.
	local logged = {}
	local warnUnknown = W.extract("server/Services/DataService.luau", "local function warnUnknownItems(", "\nend\n", { Catalog = Items }, "\nreturn warnUnknownItems")
	local data = { Items = { a = { Id = "Z9_Hache" }, b = { Id = "Z12_TridentDePoseidon" }, c = { Id = "Z8_Hamster" } } }
	warnUnknown(data, function(text) table.insert(logged, text) end)
	check(#logged == 0 and data.Items.a.Id == "Z9_Hache" and data.Items.b.Id == "Z12_TridentDePoseidon" and data.Items.c.Id == "Z8_Hamster", tag .. " : objets de zones refermées gardés au profil, sans alerte")
	data.Items.d = { Id = "Z9_Inconnu" }
	warnUnknown(data, function(text) table.insert(logged, text) end)
	same(#logged, 1, tag .. " : un ItemId vraiment inconnu reste signalé")
	-- Découvertes d'une zone refermée dans l'Index : pas comptées, sans erreur.
	same(Index.CountAll({ Z9_Hache = 1, Z12_TridentDePoseidon = 1 }), 0, tag .. " : Index, découvertes d'une zone refermée ignorées")
	same(next(Index.FindsFromIndex({ Z9_Hache = 1 })), nil, tag .. " : aucune prime pour une zone refermée")
	same(W.shared("Contract/Attributes").Zone.Max, 12, tag .. " : le contrat accepte Zone = 12 (pose avant l'allumage)")
end

-- 2. Zones allumées l'une après l'autre (7, puis 7-8, … 7-12), en PROD ; tout allumé aussi par les …Dev du jeu DEV ------------
-- Zone 7 : 8M de force (Cantin, 25/12), 260M ÷ 1,195 PV ; avant : 4M, comme la zone 6.
local KITS = { [7] = { "MagmaHammer", 217573222 }, [8] = { "FishBone", 435146444 }, [9] = { "SailAxe", 1740585774 }, [10] = { "GoldKhopesh", 6962343096 }, [11] = { "MorningStar", 27849372385 }, [12] = { "GoldTrident", 111397489540 } }
local STATES = {}
for last = 7, 12 do table.insert(STATES, { `zones 7 à {last}`, table.move(ALL, 1, last - 6, 1, {}), 0, last }) end
local dev = {}
for _, name in ALL do table.insert(dev, name .. "Dev") end
table.insert(STATES, { "zones 7 à 12 par …Dev", dev, DEV_GAME, 12 })
table.insert(STATES, { "zone 9 sautée", { "Zone7", "Zone8", "Zone10", "Zone11", "Zone12" }, 0, 8 })
table.insert(STATES, { "PROD, zone 7 et Zone8Dev", { "Zone7", "Zone8Dev" }, 0, 7 })
for _, state in STATES do
	local tag, W, last = state[1], world(state[2], state[3]), state[4]
	local Items, Index, Formulas, Rarities, Zones = W.config("Items"), W.config("Index"), W.config("Formulas"), W.config("Rarities"), W.config("Zones")
	local Upgrades, Cosmetics, ZoneLuckScale, StoreHazards = W.config("Upgrades"), W.config("Cosmetics"), W.shared("ZoneLuckScale"), W.config("StoreHazards")
	bounds(W, last, tag)
	same(Index.Total, 73 + 12 * (last - 6), tag .. " : objets de l'Index")
	same(W.shared("ItemOdds").OneIn(TOILET), 3600, tag .. " : Toilettes en or toujours 1 in 3,600")
	same(Zones[6].WindowHP, 101694915, tag .. " : PV de la zone 6 inchangés")
	same(Index.RarityFinds.Speed[6], 6000000000, tag .. " : prime de la zone 6 inchangée")
	near(W.config("Announce").ValueMinIncome, WANT[last].ReqAnnounce, tag .. " : seuil des annonces, Mythique de la dernière zone")
	same(Rarities.FirstZone.Divine, if last == 12 then 12 else nil, tag .. " : zone du Divin")
	for zone = 7, last do
		local want, Z, here = WANT[zone], Zones[zone], `{tag}, zone {zone}`
		same(Z.SpeedRequired, want.Speed, here .. " : Speed du panneau")
		check(math.abs(Z.AdvisedSpeed - want.Walk) < 0.6, `{here} : marche au panneau {Z.AdvisedSpeed}, note {want.Walk}`)
		local kit = KITS[zone] -- L-993 (23/12) : l'arme de chaque zone ; avant : le kit de la zone 7 partout, en attendant
		check(Z.Index == zone and Z.Kit[1] == kit[1] and Z.Kit[2] == "Royal" and Z.WindowHP == kit[2], `{here} : kit {Z.Kit[1]}, vitrine {Z.WindowHP} PV`)
		same(Upgrades.ById.Treadmill.Costs[zone + 18], want.TapisCost, `{here} : prix du tapis niveau {zone + 19}`)
		same(Formulas.UpgradeCost("Treadmill", zone + 17), want.TapisCost, `{here} : prix demandé du tapis niveau {zone + 19}`)
		same(Formulas.TreadmillGain(zone + 18), want.Gain, `{here} : gain du tapis niveau {zone + 19}`)
		same(Upgrades.TreadmillLevelVariants[zone + 19], want.Variant, `{here} : modèle du tapis`)
		same(Index.RarityFinds.Speed[zone], want.Find, here .. " : prime d'une nouvelle rareté")
		local trail = Cosmetics.Trails[15 + zone]
		check(trail.Id == want.Trail[1] and trail.Multiplier == want.Trail[2] and trail.Price == want.Trail[3] and trail.Order == 15 + zone and Cosmetics.ById[trail.Id] == trail and trail.TargetZones[1] == zone, `{here} : trail {trail.Id} × {trail.Multiplier} à {trail.Price}`)
		same(Index.ZoneRewardCash(zone), want.Reward, here .. " : argent de l'Index")
		same(Index.ZoneRewardText(zone), want.RewardText, here .. " : texte de la récompense")
		same(Index.ZoneRewardIcon(zone), "WHEEL_Cash", here .. " : icône de la récompense")
		same(Index.ZoneRewards[zone].Item, nil, here .. " : aucun trail donné")
		near(ZoneLuckScale.luck(zone, 1, 1), want.LuckLow, here .. " : bas de la Luck montrée")
		near(ZoneLuckScale.luck(zone, 40, 1), want.LuckHigh, here .. " : haut de la Luck montrée")
		near(ZoneLuckScale.odds(zone, 1), want.OddsLow, here .. " : bas de la cote montrée")
		near(ZoneLuckScale.odds(zone, 1e9), want.OddsHigh, here .. " : haut de la cote montrée")
		if want.Items == nil then continue end
		same(table.concat(Z.StoreIds, ","), want.Stores, here .. " : magasins")
		same(Z.Theme, want.Theme, here .. " : thème")
		for _, store in Z.StoreIds do check(StoreHazards.Stores[store] ~= nil, `{here} : {store} connu des pièges de magasin`) end
		same(#Index.ByZone[zone], 12, here .. " : 12 objets")
		local owned = {}
		for rank, line in want.Items do
			local item = Index.ByZone[zone][rank]
			local rarity = RARITY_OF[rank] or jackpotOf(zone)
			local id = `Z{zone}_{line[1]}`
			check(item.Id == id and item.DisplayName == line[2] and item.Rarity == rarity and item.Asset == "ITM_" .. id and not item.OutOfDraw, `{here} : objet {rank} : {item.Id} « {item.DisplayName} » {item.Rarity}`)
			near(Formulas.ItemIncome(id), line[3], `{here} : revenu de {id}`)
			check(Items.OtherAssets["ITM_" .. id] == nil and Items.Resolve(id) == item, `{here} : {id} au catalogue`)
			check(Index.IsJackpot(item) == (rank == 12), `{here} : {id} gros lot ou non`)
			if rank < 12 then
				check(not Index.IsZoneComplete(owned, zone), `{here} : zone pas complète à {rank - 1} sur 11`)
				owned[id] = 1
			end
		end
		check(Index.IsZoneComplete(owned, zone), here .. " : zone complète à 11, sans le gros lot")
		local jackpot = `Z{zone}_{want.Items[12][1]}`
		local pool = Items.PoolFor(zone, jackpotOf(zone))
		check(#pool == 1 and pool[1].Id == jackpot, here .. " : le gros lot est seul de sa rareté")
		if state[4] == zone and state[3] == 0 and #state[2] == zone - 6 then
			draws(W, zone, { Epic = 38.9, Legendary = 36.4, Mythic = 24.235, [jackpotOf(zone)] = 0.465 }, jackpot, here)
		end
	end
	-- Le Divin ne sort que de la zone 12 ; un Secret sans zone ne sort pas des zones 7 et plus.
	for zone = 1, last do
		local pool = Items.PoolFor(zone, "Divine")
		check((pool ~= nil and #pool > 0) == (zone == 12), `{tag}, zone {zone} : Divin tirable ou non`)
	end
	-- Modèle du tapis : pas livré, le dernier palier ; livré, le sien.
	local Variant = W.service("MachineVariantService")
	same(Variant.VariantFor(18 + last), "Casino", tag .. " : dernier tapis, modèle pas livré")
	local belt = { IsA = function(_, class) return class == "Attachment" end }
	local name = "PLOT_Treadmill_" .. WANT[last].Variant
	W.assets[name] = { Name = name, IsA = function(_, class) return class == "Model" end, FindFirstChild = function() return belt end }
	same(Variant.VariantFor(18 + last), WANT[last].Variant, tag .. " : dernier tapis, modèle livré")
end

-- 2 bis. Objets pas livrés (L-1028), dans deux places du DEV relevées en Edit. 23/12 : zone 9 : 10 sur 12, zone 10 : 11, zone 11 : 5,
-- zone 12 : 0. 24/12 : 10, 11, 9 et 3 (Tortue, Scaphandre, SousMarin : ni Épique ni Divin).
local LEFT = { Z9_SerpentDeMer = true, Z9_LoupGeant = true, Z10_ScarabeeSacre = true }
for _, line in WANT[11].Items do LEFT["Z11_" .. line[1]] = true end
for _, id in { "Epee", "Grimoire", "Couronne", "Graal", "ChateauMiniature" } do LEFT["Z11_" .. id] = nil end
for _, line in WANT[12].Items do LEFT["Z12_" .. line[1]] = true end
local TODAY = table.clone(LEFT)
for _, id in { "Z11_Armure", "Z11_Bouclier", "Z11_DragonDeFeu", "Z11_Trone", "Z12_Tortue", "Z12_Scaphandre", "Z12_SousMarin" } do TODAY[id] = nil end
local function odds(W, zone)
	local list = {}
	for _, id in ORDER do
		local value = W.config("Rarities").ZoneOdds[zone][id]
		if value then table.insert(list, string.format("%s %.3f", id, value)) end
	end
	return table.concat(list, ", ")
end
local FULL = "Epic 38.900, Legendary 36.400, Mythic 24.235, Secret 0.465"
local SHELF = { Epic = 38.9, Legendary = 36.4, Mythic = 24.235, Secret = 0.465 }
-- Last : dernière zone ouverte ; Odds, Counts : par zone ; Total : objets de l'Index ; Absents : liste envoyée au client ; Draws : { zone,
-- chances du rayon, gros lot, objets } ; Empty : raretés sans objet de la dernière zone.
local PLACES = {
	{ Tag = "place du 23/12", Left = LEFT, Last = 11, Total = 73 + 12 + 12 + 10 + 11 + 5, Absents = 22, Counts = { [8] = 12, [9] = 10, [10] = 11, [11] = 5 },
		Odds = { [7] = FULL, [8] = FULL, [9] = FULL, [10] = FULL, [11] = "Epic 38.900, Legendary 61.100" }, Empty = { "Mythic", "Secret", "Divine" },
		Draws = { { 9, SHELF, "Z9_MarteauDeThor", 10 }, { 10, SHELF, "Z10_MasqueDeToutankhamon", 11 }, { 11, { Epic = 38.9, Legendary = 61.1 }, nil, 5 } } },
	{ Tag = "place du 24/12", Left = TODAY, Last = 12, Total = 73 + 12 + 12 + 10 + 11 + 9 + 3, Absents = 15, Counts = { [8] = 12, [9] = 10, [10] = 11, [11] = 9, [12] = 3 },
		Odds = { [7] = FULL, [8] = FULL, [9] = FULL, [10] = FULL, [11] = FULL, [12] = "Legendary 75.300, Mythic 24.700" }, Empty = { "Epic", "Secret", "Divine" },
		Draws = { { 11, SHELF, "Z11_DragonDeFeu", 9 }, { 12, { Legendary = 75.3, Mythic = 24.7 }, nil, 3 } } },
}
for _, P in PLACES do
	local W, tag, LEFT, last = world(ALL, 0, nil, P.Left), P.Tag, P.Left, P.Last
	local Items, Index, Formulas, Rarities = W.config("Items"), W.config("Index"), W.config("Formulas"), W.config("Rarities")
	bounds(W, last, tag) -- 23/12 : zone 12 allumée, aucun objet : fermée
	for zone, want in P.Odds do same(odds(W, zone), want, `{tag} : chances du rayon de la zone {zone}`) end
	same(Index.Total, P.Total, tag .. " : objets de l'Index")
	for zone, want in P.Counts do
		same(#Index.ByZone[zone], want, `{tag}, zone {zone} : objets montrés`)
		local owned, need = {}, 0
		for rank, line in WANT[zone].Items do
			local id = `Z{zone}_{line[1]}`
			if LEFT[id] then
				check(Items.ById[id] == nil and Items.Resolve(id) == nil and Items.OtherAssets["ITM_" .. id] == true, `{tag} : {id} hors catalogue, gardé s'il est dans un profil`)
			else
				near(Formulas.ItemIncome(id), line[3], `{tag} : revenu de {id}, le même que la zone complète`)
				check(Items.OtherAssets["ITM_" .. id] == nil, `{tag} : {id} au catalogue`)
				if rank < 12 then need += 1; check(not Index.IsZoneComplete(owned, zone), `{tag}, zone {zone} : pas complète à {need - 1}`); owned[id] = 1 end
			end
		end
		check(Index.IsZoneComplete(owned, zone), `{tag}, zone {zone} : complète à {need}, sans les absents`)
	end
	for _, d in P.Draws do draws(W, d[1], d[2], d[3], `{tag}, zone {d[1]}`, d[4]) end
	for _, rarity in P.Empty do check(#(Items.PoolFor(last, rarity) or {}) == 0 and not Rarities.Allows(last, rarity), `{tag}, zone {last} : aucun {rarity}`) end
	-- Le client reçoit la même liste par l'attribut, sans regarder ses Assets.
	local sent = W.attributes["NewZoneItems.Missing"]
	check(string.find(sent, "Z9_LoupGeant", 1, true) ~= nil and select(2, string.gsub(sent, ",", "")) == P.Absents - 1, `{tag} : {P.Absents} absents envoyés au client`)
	local C = world(ALL, 0, nil, nil, "client", sent)
	same(#C.config("Items").List, #Items.List, tag .. " : même catalogue chez le client")
	for zone = 7, last do same(odds(C, zone), odds(W, zone), `{tag} : mêmes chances chez le client, zone {zone}`) end
	same(#C.config("Zones"), last, tag .. " : mêmes zones chez le client")
	same(world(ALL, 0, nil, LEFT, "edit").config("Items").ById.Z9_LoupGeant, nil, tag .. ", Edit : le contrôle voit les mêmes absents")
	local E = world(ALL, 0, nil, LEFT, "edit"); E.config("Items")
	same(E.attributes, nil, tag .. ", Edit : rien écrit dans la place")
end
do
	-- Le fichier Features tel quel (L-1028, 24/12) : zone 12 ouverte au DEV avec les objets du 24/12, fermée en PROD.
	local D, R = world(nil, DEV_GAME, nil, TODAY), world(nil, 0, nil, TODAY)
	same(#D.config("Zones"), 12, "le fichier, DEV : 12 zones")
	same(odds(D, 12), "Legendary 75.300, Mythic 24.700", "le fichier, DEV : chances de la zone 12")
	check(D.config("Items").ById.Z12_Tortue ~= nil and D.config("Items").ById.Z12_Corail == nil, "le fichier, DEV : la tortue se tire, pas le corail")
	check(R.config("Rarities").ZoneOdds[12] == nil and R.config("Zones")[12] == nil and R.config("Items").ById.Z12_Tortue == nil, "le fichier, PROD : zone 12 fermée, ses objets hors catalogue")
	check(R.config("Index").ByZone[12] == nil and R.config("Items").OtherAssets.ITM_Z12_Tortue == true, "le fichier, PROD : rien de la zone 12 dans l'Index, modèle posé toléré")
end
do
	-- Tout livré : rien ne change ; sans la livraison lisible (client sans attribut) : la zone complète.
	for tag, W in { ["tout livré"] = world(ALL, 0, nil, {}), ["client, tout livré"] = world(ALL, 0, nil, nil, "client", ""), ["client sans attribut"] = world(ALL, 0, nil, nil, "client") } do
		same(#W.config("Zones"), 12, tag .. " : 12 zones"); same(W.config("Index").Total, 145, tag .. " : tous les objets")
		for zone = 7, 11 do same(odds(W, zone), FULL, `{tag} : chances de la zone {zone}`) end
	end
	-- Un modèle posé plus tard entre tout seul au serveur suivant.
	local later = table.clone(LEFT); later.Z11_Trone = nil
	local W = world(ALL, 0, nil, later)
	same(odds(W, 11), "Epic 38.900, Legendary 36.400, Mythic 24.700", "trône livré : le Mythique revient, avec la part du Secret")
	near(W.config("Formulas").ItemIncome("Z11_Trone"), 97.65625e15, "trône livré : revenu de la note")
	later.Z12_Corail = nil
	same(#world(ALL, 0, nil, later).config("Zones"), 12, "un objet livré en zone 12 : elle s'ouvre")
	-- Zone 12 : les Épiques puis le Trident arrivent après les trois premiers objets.
	local epics = table.clone(TODAY); epics.Z12_Corail = nil
	same(odds(world(ALL, 0, nil, epics), 12), "Epic 38.900, Legendary 36.400, Mythic 24.700", "corail livré : l'Épique reprend sa part au Légendaire")
	epics.Z12_TridentDePoseidon = nil
	same(odds(world(ALL, 0, nil, epics), 12), "Epic 38.900, Legendary 36.400, Mythic 24.235, Divine 0.465", "trident livré : le Divin reprend sa part au Mythique")
	-- La rareté la plus basse absente : au-dessus. Une zone vide ferme aussi les suivantes. Éteint : les zones 1 à 6 ne regardent rien.
	local low = {}; for rank = 1, 4 do low["Z9_" .. WANT[9].Items[rank][1]] = true end
	same(odds(world(ALL, 0, nil, low), 9), "Legendary 75.300, Mythic 24.235, Secret 0.465", "aucun Épique : sa part au Légendaire")
	local empty = {}; for _, line in WANT[10].Items do empty["Z10_" .. line[1]] = true end
	bounds(world(ALL, 0, nil, empty), 9, "zone 10 vide")
	bounds(world({}, 0, nil, LEFT), 6, "PROD, objets absents")
end

-- 3. Sans Config/AuraMerge (retrait des auras absent) : la zone 7 rend toujours de l'argent, la zone 2 son aura.
local bare = world({ "Zone7" }, 0, "shared/Config/AuraMerge.luau").config("Index")
same(bare.ZoneRewardText(7), "+$6Qa", "sans AuraMerge : 6 Qa en zone 7")
same(bare.ZoneRewardIcon(7), "WHEEL_Cash", "sans AuraMerge : icône de l'argent")
same(bare.ZoneRewardText(2), "+FLAME", "sans AuraMerge : l'aura de la zone 2")
same(world({}, 0, "shared/Config/AuraMerge.luau").config("Index").ZoneRewardText(7), "", "sans AuraMerge, zone 7 éteinte : rien")

-- 4. Colis des zones 7 à 12 (L-1009) ------------------------------------------------------------------------------------------
do
	local warned = 0
	local twelve = world(ALL)
	local BoxModel = twelve.shared("BoxModel")
	local listed = {}
	for _, name in BoxModel.Names() do listed[name] = true end
	for zone = 7, 12 do
		for _, rarity in { "Epic", "Legendary", "Mythic" } do check(listed[`BOX_Z{zone}_{rarity}`], `colis BOX_Z{zone}_{rarity} au contrat`) end
	end
	for zone, wanted in { [7] = false, [8] = true, [9] = false, [10] = true, [11] = true, [12] = false } do
		same(listed[`BOX_Z{zone}_Secret`] == true, wanted, `colis BOX_Z{zone}_Secret au contrat`)
	end
	-- Une pièce dont chaque écriture de couleur est comptée.
	local painted = 0
	local function part(name)
		return setmetatable({ Name = name, IsA = function(_, class) return class == "BasePart" or class == "MeshPart" end }, {
			__newindex = function(self, key, value)
				if key == "Color" then painted += 1 end
				rawset(self, key, nil)
			end,
		})
	end
	local function box(name)
		local kids = { part("Body"), part("Tint") }
		local model = { Name = name, From = name, Kids = kids }
		function model:IsA(class) return class == "Model" end
		function model:GetDescendants() return self.Kids end
		function model:FindFirstChild(child) for _, kid in self.Kids do if kid.Name == child then return kid end end return nil end
		function model:Clone() return box(name) end
		function model:Destroy() end
		function model:GetPivot() return {} end
		function model:GetExtentsSize() return { Y = 4 } end
		return model
	end
	local function folder(names)
		local held = {}
		for _, name in names do held[name] = box(name) end
		return { IsA = function(_, class) return class == "Folder" end, FindFirstChild = function(_, name) return held[name] end }
	end
	-- Modèle livré : pris ; absent : le BOX_<Rareté> d'aujourd'hui, sans zone ni avertissement, autant de fois qu'on veut.
	local env = getfenv(BoxModel.Pick)
	rawset(env, "warn", function() warned += 1 end)
	for _, zone in { 8, 10, 11 } do
		local found, from = BoxModel.Pick(folder({ "BOX_Secret", `BOX_Z{zone}_Secret` }), zone, "Secret")
		check(found ~= nil and found.Name == `BOX_Z{zone}_Secret` and from == zone, `zone {zone} : colis Secret de la zone pris`)
		for _ = 1, 50 do found, from = BoxModel.Pick(folder({ "BOX_Secret" }), zone, "Secret") end
		check(found ~= nil and found.Name == "BOX_Secret" and from == nil, `zone {zone} : sans modèle livré, BOX_Secret`)
	end
	same(warned, 0, "colis absent : aucun avertissement")
	local closed = world({}).shared("BoxModel")
	local kept, keptZone = closed.Pick(folder({ "BOX_Secret", "BOX_Z8_Secret" }), 8, "Secret")
	check(kept ~= nil and kept.Name == "BOX_Secret" and keptZone == nil, "zone 8 éteinte : BOX_Secret, même si BOX_Z8_Secret est posé")

	-- Le Tint texturé des _Secret : aucune couleur écrite. Serveur : l'étiquette du colis de rayon (AttachBoxLabel) ne marque
	-- que l'étiquette pour l'arc-en-ciel du client.
	local carry, client, reveal = "server/Services/CarryService.luau", "client/Controllers/CarryController.luau", "client/Controllers/Reveal/Unbox.luau"
	local tagged = {}
	local attach = twelve.extract(carry, "function CarryService.AttachBoxLabel(", "\nend\n", {
		CarryService = {}, Rarities = twelve.config("Rarities"), Items = twelve.config("Items"), Mutations = {}, RAINBOW_TAG = "CarryRainbow",
		anchorOf = function(model) return model.Kids[1], setmetatable({}, { __mul = function(a) return a end }) end,
		labelPoint = function() return {} end, boxLabel = function() return { IsLabel = true } end,
		CollectionService = { AddTag = function(_, target) table.insert(tagged, target) end },
	}, "\nreturn CarryService.AttachBoxLabel")
	local shelf = box("BOX_Z8_Secret")
	check(attach(shelf, "Secret", nil, nil) ~= nil, "colis Secret de rayon : étiquette posée")
	check(#tagged == 1 and tagged[1].IsLabel == true, "colis Secret de rayon : l'arc-en-ciel marque l'étiquette, pas le colis")
	-- Client : ce que l'arc-en-ciel de CarryController suit dans l'étiquette seule : son texte de rareté, aucune pièce.
	local collect = twelve.extract(client, "local colorable = 0", "\treturn rainbow\nend\n", { TINT = "Tint", RARITY_LABEL = "Rarity" }, "\nreturn collect")
	local text = { Name = "Rarity", IsA = function(_, class) return class == "TextLabel" end }
	local seen = collect({ GetDescendants = function() return { text } end })
	check(#seen.labels == 1 and #seen.tints == 0, "arc-en-ciel du client : le texte suivi, aucune pièce Tint du colis")
	-- Ouverture : la rareté monte de Mythique à Secret, le colis devient BOX_Z8_Secret (vrais swapBox, adoptBox et swellStage).
	local quiet = function() end
	local function climb(names, climbs)
		painted = 0
		local assets = folder(names)
		local plan = { Steps = { { Rarity = "Mythic" }, { Rarity = "Secret" } } }
		local uenv = {
			UnboxPlan = { boxClimbs = function() return climbs end, swellStep = function() return 2 end, swellLuck = quiet },
			boxTemplate = function(rarity, zone) return (BoxModel.Pick(assets, zone, rarity)) end, boxZoneOf = function() return 8 end,
			copyOf = function(source) return if source then source:Clone() else nil end, New = { TapeNames = twelve.config("Unbox").New.TapeNames, Fx = {}, UpgradeShow = 1 },
			inert = quiet, scaleOf = function() return 1 end, scaleTo = quiet, extents = function() return { Y = 4 } end,
			partsOf = function(model) return model.Kids end, colorOf = function() return "couleur" end, rollLuck = quiet, rollOdds = quiet, showRarity = quiet,
			spawnFx = quiet, vfx = quiet, flash = quiet, sound = quiet, boxTop = quiet, UP = 1, CFrame = { identity = 0, new = quiet },
		}
		local adopt = twelve.extract(reveal, "local function adoptBox(", "\nend\n", uenv, "\nreturn adoptBox")
		uenv.adoptBox = adopt
		uenv.swapBox = twelve.extract(reveal, "local function swapBox(", "\nend\n", uenv, "\nreturn swapBox")
		local swell = twelve.extract(reveal, "local function swellStage(", "\nend\n", uenv, "\nreturn swellStage")
		local state = { ctx = { Plan = plan, Folder = {} }, swellCount = 1, luckShown = true, tapes = {}, created = {}, tier = "Mythic", floor = {}, grown = true }
		adopt(state, box("BOX_Z8_Mythic"), nil)
		swell(state, 1)
		return state
	end
	local state = climb({ "BOX_Secret", "BOX_Z8_Mythic", "BOX_Z8_Secret" }, true)
	check(state.tier == "Secret" and state.box.From == "BOX_Z8_Secret", "ouverture : Mythique vers Secret, le colis devient BOX_Z8_Secret")
	same(painted, 0, "ouverture : le Tint de BOX_Z8_Secret n'est pas recoloré")
	state = climb({ "BOX_Z8_Mythic" }, false)
	check(state.box.From == "BOX_Z8_Mythic" and painted == 1, "ouverture : le compteur voit bien le recoloriage d'un colis qui ne change pas de modèle")
end

print(`banc zones8a12 : {checks} vérification(s), {fails} échec(s)`)
