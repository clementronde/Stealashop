-- Scénarios du banc zone7prep (voir run.sh). SOURCES est posé par run.sh.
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
local function ctor() return setmetatable({}, { __index = function() return function() return {} end end }) end
Color3, Vector3, Vector2, UDim, UDim2, NumberRange, ColorSequence, NumberSequence, TweenInfo, CFrame = ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor(), ctor()
Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end })
local DEV_GAME = 10774974820
local FOX, TOILET = "Z7_RenardANeufQueues", "Secret_ToilettesEnOr"
local TRAIL_X40, TRAIL_X25 = 40, 25

-- Joueur : attributs seulement.
local function newPlayer(name)
	local p = { Name = name, attrs = {}, writes = 0 }
	function p:GetAttribute(k) return self.attrs[k] end
	function p:SetAttribute(k, v) self.attrs[k] = v; self.writes += 1 end
	return p
end

-- Monde : vrais modules de src/shared (et services demandés) dans un faux arbre ; `on` : Zone7Dev allumé.
local function world(on, gameId)
	local W = { players = {}, profiles = {}, notified = {}, heartbeat = {}, assets = {} }
	local nodes, cache = {}, {}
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
		return setmetatable(n, { __index = function(self, k) return rawget(self, "__kids")[k] end })
	end
	for path in SOURCES do node((string.gsub(path, "%.luau$", ""))) end
	for _, name in { "AntiCheatService", "DataService", "StatsService", "PlotService", "PvPService", "CosmeticService" } do node("server/Services/" .. name) end
	local plots = { FindFirstChild = function(_, name) return W.assets[name] end }
	local assets = { FindFirstChild = function(_, name) return if name == "Plots" then plots else nil end }
	local replicated = { Shared = node("shared") }
	function replicated:FindFirstChild(c) return if c == "Assets" then assets else self[c] end
	replicated.WaitForChild = replicated.FindFirstChild
	local signal = { Connect = function() end }
	local services = {
		ReplicatedStorage = replicated,
		Players = { GetPlayers = function() return W.players end, PlayerRemoving = signal, PlayerAdded = signal },
		RunService = { IsStudio = function() return false end, IsServer = function() return true end, IsClient = function() return false end,
			Heartbeat = { Connect = function(_, fn) table.insert(W.heartbeat, fn) end } },
		CollectionService = { GetTagged = function() return {} end, GetInstanceAddedSignal = function() return signal end, GetInstanceRemovedSignal = function() return signal end },
	}
	W.workspace = { GetAttribute = function() return nil end }
	local game = { GameId = gameId or DEV_GAME, PlaceId = 0, PrivateServerOwnerId = 0 }
	W.Players = services.Players
	function game:GetService(name)
		return services[name] or setmetatable({}, { __index = function() return function() return false end end })
	end
	cache["shared/Net/Net"] = { Server = { TrainTap = signal, TrainLeave = signal, ClaimIndexReward = signal, Notify = { Fire = function(_, player, text, kind) table.insert(W.notified, { player, text, kind }) end } } }
	cache["server/Services/AntiCheatService"] = { Allow = function() end }
	cache["server/Services/PlotService"] = {}
	-- Speed versée et trail du HUD (IndexService), cosmétiques donnés (récompense d'une zone de l'Index).
	W.speed, W.granted, W.loaded, W.cash = {}, {}, {}, {}
	cache["server/Services/StatsService"] = {
		AddSpeed = function(player, amount) table.insert(W.speed, { player, amount }); return amount end,
		GetTrailMultiplier = function() return 25 end,
	}
	cache["server/Services/PvPService"] = { OnTheftEnded = function() end }
	cache["server/Services/CosmeticService"] = { Grant = function(_, id) table.insert(W.granted, id); return true end }
	cache["server/Services/DataService"] = { Get = function(player) return W.profiles[player] end, IsLoaded = function() return true end, OnProfileReleasing = function() end,
		OnProfileLoaded = function(fn) table.insert(W.loaded, fn) end, AddCash = function(_, amount) table.insert(W.cash, amount); return amount end }
	function W.req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		if path == "shared/Config/Features" then
			-- L-1019 (Cantin 23/12) : Zone7Dev est allumé dans le fichier ; la passe éteinte le coupe.
			assert(string.find(src, "\tZone7Dev = true,", 1, true), "Zone7Dev = true introuvable")
			src = string.gsub(src, "\n\t(Zone%d+Dev) = true,", "\n\t%1 = false,") -- zones 8 à 12 allumées au DEV une par une ; ce banc reste sur la zone 7
			if on then
				src = string.gsub(src, "\n\tZone7Dev = false,", "\n\tZone7Dev = true,")
			end
		end
		local fn = assert(loadstring(src, "=" .. path))
		setfenv(fn, setmetatable({ script = n, game = game, workspace = W.workspace, require = W.req, warn = function() end, task = { defer = function(fn) fn() end, delay = function(_, fn) fn() end } }, { __index = getfenv(0) }))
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
		assert(string.find(src, from, a + 1, true) == nil, `{path} : {from} deux fois`)
		local _, b = string.find(src, to, a, true)
		local fn = assert(loadstring(string.sub(src, a, assert(b)) .. (tail or ""), "=" .. path))
		setfenv(fn, setmetatable(env, { __index = getfenv(0) }))
		return fn()
	end
	W.game = game
	return W
end

local function firstLast(list) return list[1], list[#list] end
local weaponsOff = {} -- prix et force en jeu de chaque arme, zone 7 éteinte

for _, on in { false, true } do
	local tag = if on then "allumé" else "éteint"
	local W = world(on)
	local Zones, Items, Index, Formulas, Upgrades = W.config("Zones"), W.config("Items"), W.config("Index"), W.config("Formulas"), W.config("Upgrades")
	local Cosmetics, Announce, Rarities = W.config("Cosmetics"), W.config("Announce"), W.config("Rarities")
	local ItemOdds, ChanceDetails, AdvicePanel = W.shared("ItemOdds"), W.shared("ChanceDetails"), W.shared("AdvicePanel")
	same(#Zones, if on then 7 else 6, tag .. " : nombre de zones")

	-- 1. Secret de zone -------------------------------------------------------------------------------------------------
	same(#Items.Secrets, 1, tag .. " : un seul Secret de toutes zones")
	same(Items.Secrets[1].Id, TOILET, tag .. " : les Toilettes en or")
	same(Formulas.ItemIncome(TOILET), 24414062500000, tag .. " : Toilettes 24,4 T $/s")
	same(Items.ByZone[6].Secret, nil, tag .. " : la zone 6 ne range pas de Secret à elle")
	same(Index.Total, if on then 84 else 72, tag .. " : objets de l'Index")
	local owned = {}
	for _, item in Index.ByZone[6] do owned[item.Id] = 1 end
	check(Index.IsZoneComplete(owned, 6), tag .. " : zone 6 complète avec tous ses objets")
	owned[Index.ByZone[6][1].Id] = nil
	check(not Index.IsZoneComplete(owned, 6), tag .. " : zone 6 pas complète s'il en manque un")
	-- Tirage contre cotes affichées : colis du rayon tiré avec les parts de la zone, contenu par la fonction du tirage
	-- (Shared/LuckP3), objet par Items.Pick ; comparé à ItemOdds (« 1 IN N ») et à ChanceDetails (vue des chances).
	local P3, live = W.shared("LuckP3"), nil
	live = P3.On()
	check(live == true, tag .. " : Luck P3 allumée (tirage de référence)")
	math.randomseed(712)
	local rng = { NextNumber = function() return math.random() end }
	local ORDER = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }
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
	-- Parts des colis du rayon : écrites ici (table des zones 6 et 7), pas lues.
	local SHELF = { [6] = { Rare = 38.9, Epic = 36.4, Legendary = 24.235, Mythic = 0.42, Secret = 0.045 }, [7] = { Epic = 38.9, Legendary = 36.4, Mythic = 24.235, Secret = 0.465 } }
	for _, zone in if on then { 6, 7 } else { 6 } do
		local shelf = SHELF[zone]
		for id, value in shelf do same(Rarities.ZoneOdds[zone][id], value, `{tag} zone {zone} : part du rayon {id}`) end
		local DRAWS = 400000
		local seen, foreign = {}, 0
		local weightsOf = {}
		for id in shelf do weightsOf[id] = P3.ContentWeights(id, 1, zone) end
		for _ = 1, DRAWS do
			local item = Items.Pick(zone, roll(weightsOf[roll(shelf)]), rng)
			if item == nil then foreign += 1 else seen[item.Id] = (seen[item.Id] or 0) + 1 end
		end
		same(foreign, 0, `{tag} zone {zone} : aucun tirage vide`)
		-- ItemOdds compte la version sans mutation : même facteur pour tous, retiré par le premier objet de la zone.
		local reference = Items.ByZone[zone][if zone == 7 then "Epic" else "Rare"][1].Id
		local shown = {}
		for _, box in ChanceDetails.Shelf(zone, { Picks = P3.Steps() }) do -- toutes les réussites au crochetage : la référence de « 1 IN N »
			for _, line in box.Items do shown[line.Id] = (shown[line.Id] or 0) + box.BoxPercent / 100 * line.Percent / 100 end
		end
		local ids, sum = {}, 0
		for id, p in shown do table.insert(ids, id); sum += p end
		check(math.abs(sum - 1) < 1e-9, `{tag} zone {zone} : la vue des chances fait 100 % ({sum})`)
		same(#ids, if zone == 7 then 12 else 12 + 1, `{tag} zone {zone} : objets montrés dans la vue des chances`)
		for id, n in seen do check(shown[id] ~= nil, `{tag} zone {zone} : {id} tiré est dans la vue des chances`) end
		for _, id in ids do
			local p, n = shown[id], seen[id] or 0
			check(math.abs(n - DRAWS * p) <= 4.5 * math.sqrt(DRAWS * p) + 1, `{tag} zone {zone} : {id} tiré {n} fois, montré {DRAWS * p}`)
			local c = ItemOdds.Chance(id)
			check(c ~= nil and math.abs(c / ItemOdds.Chance(reference) - p / shown[reference]) <= 1e-6 * p / shown[reference], `{tag} zone {zone} : « 1 IN N » de {id} = la même chance`)
		end
		check((seen[FOX] or 0) > 0 == (zone == 7), `{tag} zone {zone} : renard tiré {seen[FOX] or 0} fois`)
		check((seen[TOILET] or 0) > 0 == (zone == 6), `{tag} zone {zone} : Toilettes tirées {seen[TOILET] or 0} fois`)
	end
	print(`{tag} : Toilettes 1 in {ItemOdds.OneIn(TOILET)}{if on then `, renard 1 in {ItemOdds.OneIn(FOX)}` else ""}`)
	same(ItemOdds.OneIn(TOILET), 3600, tag .. " : Toilettes « 1 in 3,600 »")
	if on then
		same(ItemOdds.OneIn(FOX), 240, tag .. " : renard « 1 in 240 »")
		same(Formulas.ItemIncome(FOX), 244140625000000, tag .. " : renard 244 T $/s")
		same(#Index.ByZone[7], 12, tag .. " : 12 cartes dans l'onglet de la zone 7")
		same(#Index.Secrets, 1, tag .. " : le renard n'est plus dans l'onglet des Secrets")
		local eleven = {}
		for _, item in Index.ByZone[7] do if item.Id ~= FOX then eleven[item.Id] = 1 end end
		local found, total = Index.CountZone(eleven, 7)
		check(found == 11 and total == 11 and Index.IsZoneComplete(eleven, 7), tag .. ` : zone 7 complète à 11 sur 11 sans le renard ({found} / {total})`)
		eleven.Z7_Katana = nil
		check(not Index.IsZoneComplete(eleven, 7), tag .. " : zone 7 pas complète sans le Katana")
		eleven[FOX] = 1
		check(not Index.IsZoneComplete(eleven, 7), tag .. " : le renard ne remplace pas un objet manquant")
		check(Index.IsJackpot(Items.ById[FOX]) and not Index.IsJackpot(Items.ById[TOILET]) and not Index.IsJackpot(Items.ById.Z7_Katana), tag .. " : gros lot = le renard seul")
	else
		same(Items.ById[FOX], nil, tag .. " : pas de renard au catalogue")
		check(Items.OtherAssets["ITM_" .. FOX] == true and Items.OtherAssets.ITM_Z7_Eventail == true, tag .. " : modèles Z7 tolérés")
	end

	-- 2. Plus de bonus de Speed par zone braquée (Cantin, 22/12 au soir) : le record ne change ni le gain du tapis, ni les packs, ni les
	-- écrans ; aucun attribut, aucun message.
	same(Formulas.ZoneSpeedBonus, nil, tag .. " : plus de règle de bonus dans Formulas")
	local Training = W.service("TrainingService")
	Training.Init()
	local veteran = newPlayer("Veteran")
	W.players = { veteran }
	W.profiles[veteran] = { Upgrades = { Treadmill = 3 } }
	local gainOf = W.extract("server/Services/MonetizationService.luau", "function MonetizationService.SpeedPacks.gain(player: Player): number?", "\nend\n", {
		MonetizationService = { SpeedPacks = {} },
		DataService = W.service("DataService"),
		lazy = function() return Formulas end,
		Shared = { Config = {} },
		Monetization = { TrainingMultiplier = function() return 2 end },
		hasPass = function() return true end,
	}, "\nreturn MonetizationService.SpeedPacks.gain")
	local state = W.extract("client/Controllers/HudMenuController.luau", "local function bonusState(", "\nend\n", {
		BONUS = { Friend = "F", Vip = "V", Cash = "C", MultiplierText = "x%d" },
		Monetization = { TrainingMultiplier = function() return 4 end },
		hasPass = function() return true end,
		localPlayer = veteran,
	}, "\nreturn bonusState")
	veteran.attrs.TrailMultiplier = 40
	for _, record in { false, 5, 6, 7 } do
		W.profiles[veteran].BestHeistZone = record or nil
		for _, fn in W.heartbeat do fn(1 / 60) end
		same(Training.GetGainMultiplier(veteran, "Treadmill"), 1, `{tag} : tapis, record {record}`)
		same(Training.GainPerSecond(veteran), 48, `{tag} : 48 de Speed par seconde au niveau 4, record {record}`)
		same(gainOf(veteran), 96, `{tag} : base des packs de Speed (×2 Speed possédé), record {record}`)
		local _, text = state("TrainingBoost", 0)
		same(text, "x4", `{tag} : pastille du HUD avec ×4 Speed, record {record}`)
		local factor = W.extract("client/Controllers/UpgradeController.luau", "local me = Players.LocalPlayer", "\n\t\t\t\t\t\tend)", {
			Players = { LocalPlayer = veteran },
			Config = { FindFirstChild = function() return true end, WaitForChild = function() return true end },
			require = function() return { TrainingMultiplier = function() return 2 end } end,
		})
		same(factor, 80, `{tag} : facteur du panneau du tapis (trail × 40, ×2 Speed), record {record}`)
	end
	local names = {}
	for name in veteran.attrs do if name ~= "TrailMultiplier" and string.find(name, "Zone") then table.insert(names, name) end end
	same(#names, 0, tag .. " : aucun attribut de zone braquée")
	same(#W.notified, 0, tag .. " : aucun message")

	-- 2c. Speed de la première rareté rapportée (vrai IndexService). Montants en littéraux : Cantin (zones 1 à 6), V0 (zone 7).
	local IndexService = W.service("IndexService")
	IndexService.Init()
	local PRIMES = { 150, 15000, 300000, 3000000, 250000000, 6000000000, if on then 30000000000 else nil }
	same(#Index.RarityFinds.Speed, if on then 7 else 6, tag .. " : une prime par zone ouverte")
	local finder = newPlayer("Finder")
	W.profiles[finder] = { Items = {}, Index = {}, RarityFinds = {} }
	for zone, want in PRIMES do
		local first = Items.ByZone[zone][if zone == 7 then "Epic" elseif zone == 6 then "Rare" else Index.ByZone[zone][1].Rarity][1]
		same(Index.RarityFinds.Speed[zone], want, `{tag} : prime de la zone {zone}`)
		same(IndexService.PayRarityFind(finder, first.Id, zone), want, `{tag} : {first.Id} rapporté : prime versée`)
		same(IndexService.PayRarityFind(finder, first.Id, zone), nil, `{tag} : {first.Id} rapporté encore : rien`)
	end
	same(#W.speed, #PRIMES, tag .. " : une seule prime par couple")
	if on then
		same(W.notified[#W.notified][2], "NEW RARITY! +750B Speed", tag .. " : message de la zone 7 (trail × 25)")
		same(IndexService.PayRarityFind(finder, FOX, 7), 30000000000, tag .. " : renard, Secret de la zone 7")
		same(IndexService.PayRarityFind(finder, "Z7_Katana", 6), 6000000000, tag .. " : objet de zone 7 sorti d'un magasin de zone 6 : prime de la zone 6")
	end
	-- Profil d'avant la règle, Toilettes en or déjà trouvées : Secret noté dans les six zones, jamais dans la zone 7.
	local vet = newPlayer("Vet")
	W.profiles[vet] = { Items = {}, Index = { [TOILET] = 1 } }
	W.loaded[1](vet)
	for zone = 1, 6 do same(W.profiles[vet].RarityFinds[zone .. ":Secret"], true, `{tag} : vieux profil, Secret de la zone {zone} déjà compté`) end
	local keys = 0
	for _ in W.profiles[vet].RarityFinds do keys += 1 end
	same(keys, 6, tag .. " : vieux profil : aucun autre couple, rien pour la zone 7")
	same(IndexService.PayRarityFind(vet, FOX, 7), if on then 30000000000 else nil, tag .. " : vieux profil, premier renard payé")

	-- 2d. Récompense de la zone 7 de l'Index : complète et annoncée au 11e objet, renard sans second message, objet donné une fois.
	same(Index.ZoneCount, if on then 7 else 6, tag .. " : zones de l'Index")
	same(Index.ZoneRewards[7] ~= nil, on, tag .. " : récompense de la zone 7")
	local LAST = { "Weapon Wrench", "Aura Flame", "Trail Turbo", "Weapon Sledgehammer", "Aura Galaxy", "Trail Hyperspace", if on then "Cash 6000000000000000" else nil }
	for zone, want in LAST do
		local item = Index.ZoneRewards[zone].Item
		same(if item then `{item.Kind} {item.Id}` else string.format("Cash %.0f", Index.ZoneRewards[zone].Cash), want, `{tag} : récompense de la zone {zone}`)
	end
	-- Zone 7 : 6 Qa d'argent (Cantin 22/12), rien éteinte ; Void reste un trail de la boutique, à son prix.
	same(Index.ZoneRewardCash(7), if on then 6000000000000000 else nil, tag .. " : 6 Qa pour la zone 7")
	same(Index.ZoneRewardName(7), if on then "$6Qa" else "", tag .. " : nom de la récompense")
	same(Index.ZoneRewardText(7), if on then "+$6Qa" else "", tag .. " : texte de la récompense")
	same(Index.ZoneRewardIcon(7), if on then "WHEEL_Cash" else nil, tag .. " : icône de l'argent")
	same(Index.ZoneRewardText(1), "+WRENCH", tag .. " : texte de la zone 1 inchangé")
	same(Cosmetics.ById.BlackHole.Price, 4400000000000000, tag .. " : Void toujours en boutique à 4,4 Qa")
	if on then
		local fan = newPlayer("Fan")
		fan.Parent = W.Players
		W.profiles[fan] = { Items = {}, Index = {} }
		local from, n = #W.notified, 0
		for _, item in Index.ByZone[7] do
			if item.Id ~= FOX then
				n += 1
				same(IndexService.Claim(fan, 7), 0, `{tag} : zone 7 à {n - 1} sur 11 : rien à réclamer`)
				IndexService.Discover(fan, item.Id)
			end
		end
		same(n, 11, tag .. " : onze objets demandés")
		same(#W.notified - from, 1, tag .. " : un seul message de zone complète")
		same(W.notified[#W.notified][2], "Zone 7 complete! Claim +$6Qa in the Index!", tag .. " : message de zone complète")
		IndexService.Discover(fan, FOX)
		same(#W.notified - from, 1, tag .. " : renard trouvé ensuite : pas de second message")
		same(IndexService.Claim(fan, 7), 1, tag .. " : récompense réclamée")
		same(IndexService.Claim(fan, 7), 0, tag .. " : jamais deux fois")
		same(#W.granted, 0, tag .. " : aucun trail donné")
		check(#W.cash == 1 and W.cash[1] == 6000000000000000, tag .. ` : 6 Qa versés une fois (vu {table.concat(W.cash, ",")})`)
		-- Revenu sur un autre serveur, profil déjà payé : rien de plus. Réclamée sans le don noté (coupure) : versé une fois au chargement.
		W.loaded[1](fan)
		same(#W.cash, 1, tag .. " : retour en jeu, rien de plus")
		W.profiles[fan].IndexGifts = nil
		W.loaded[1](fan)
		W.loaded[1](fan)
		same(#W.cash, 2, tag .. " : don pas noté, rattrapé une seule fois")
	end
	if not on then
		local fan = newPlayer("Fan")
		fan.Parent = W.Players
		W.profiles[fan] = { Items = {}, Index = { Z7_Katana = 1 }, IndexRewards = { ["7"] = 1 } }
		W.loaded[1](fan)
		same(IndexService.Claim(fan, 7), 0, tag .. " : zone 7 éteinte, rien à réclamer")
		same(#W.cash, 0, tag .. " : zone 7 éteinte, aucun argent")
	end

	-- 3. Tapis, trail, Speed de la zone 7 ---------------------------------------------------------------------------------
	local tapis = Upgrades.ById.Treadmill
	same(tapis.MaxLevel, if on then 25 else 24, tag .. " : achats du tapis")
	same(Formulas.UpgradeCost("Treadmill", 23), 2500000000000000, tag .. " : tapis niveau 25 à 2,5 Qa, inchangé")
	same(Formulas.UpgradeCost("Treadmill", 24), if on then 13000000000000000 else nil, tag .. " : tapis niveau 26 à 13 Qa")
	same(Formulas.UpgradeCost("Treadmill", 25), nil, tag .. " : rien au-delà")
	same(Formulas.TreadmillGain(24), 100663296, tag .. " : gain du tapis niveau 25, inchangé")
	same(Formulas.TreadmillGain(25), if on then 550000000 else 100663296, tag .. " : gain du tapis niveau 26 (550 M)")
	local _, best = firstLast(Cosmetics.Trails)
	same(#Cosmetics.Trails, if on then 22 else 21, tag .. " : nombre de trails")
	same(best.Multiplier, if on then TRAIL_X40 else TRAIL_X25, tag .. " : meilleur trail")
	if on then same(best.Price, 20000000000000000, tag .. " : trail × 40 à 20 Qa") end
	same(Cosmetics.ById.BlackHole.Order, 21, tag .. " : Void reste au rang 21")
	same(Zones[6].SpeedRequired, 30000000000000, tag .. " : Speed de la zone 6 (30 T)")
	if on then
		same(Zones[7].SpeedRequired, 120000000000000, tag .. " : Speed de la zone 7 (120 T)")
		check(math.abs(Zones[7].AdvisedSpeed - 143) < 0.5, tag .. ` : marche au panneau de la zone 7 : {Zones[7].AdvisedSpeed}`)
		same(Zones[7].Kit[1], "MagmaHammer", tag .. " : arme de la zone 7")
	end
	-- 23/12 : ouvrir la zone 7 ne change ni le prix ni la force en jeu d'aucune arme (Magma Hammer payait une 2e fois l'aura Royal : 96 Qa).
	local AuraMerge = W.config("AuraMerge")
	check(AuraMerge.On() == true, tag .. " : auras retirées, leur prix est sur les armes")
	same(#W.config("Tools").List, 21, tag .. " : nombre d'armes")
	for _, tool in W.config("Tools").List do
		local price, power = AuraMerge.ToolPrice(tool), AuraMerge.ToolPower(tool)
		if on then
			local before = weaponsOff[tool.Id] or {}
			same(price, before[1], `{tag} : prix en jeu de {tool.Id}, comme zone 7 éteinte`)
			same(power, before[2], `{tag} : force en jeu de {tool.Id}, comme zone 7 éteinte`)
		else
			weaponsOff[tool.Id] = { price, power }
		end
	end
	same(AuraMerge.ToolPrice(W.config("Tools").ById.AngleGrinder), 12000000000000000, tag .. " : Angle Grinder en jeu à 12 Qa (6 + l'aura Royal)")
	same(AuraMerge.ToolPrice(W.config("Tools").ById.MagmaHammer), 90000000000000000, tag .. " : Magma Hammer en jeu à 90 Qa")
	local hammer = W.config("Tools").ById.MagmaHammer
	check(hammer.Power == 200000 and hammer.Price == 90000000000000000, tag .. ` : Magma Hammer 200K, 90 Qa ({hammer.Power}, {hammer.Price})`)
	-- Un modèle par niveau à partir de 26 ; pas livré : le dernier palier (Casino).
	local Variant = W.service("MachineVariantService")
	same(Variant.VariantFor(0), "Base", tag .. " : tapis niveau 1")
	same(Variant.VariantFor(24), "Casino", tag .. " : tapis niveau 25")
	same(Variant.VariantFor(25), "Casino", tag .. " : tapis niveau 26, modèle pas livré")
	local belt = { IsA = function(_, class) return class == "Attachment" end }
	W.assets.PLOT_Treadmill_Japan = { Name = "PLOT_Treadmill_Japan", IsA = function(_, class) return class == "Model" end, FindFirstChild = function() return belt end }
	same(Variant.VariantFor(24), "Casino", tag .. " : tapis niveau 25, modèle livré")
	same(Variant.VariantFor(25), if on then "Japan" else "Casino", tag .. " : tapis niveau 26, modèle livré")
	same(Variant.VariantFor(26), if on then "Japan" else "Casino", tag .. " : au-delà, le dernier modèle livré")

	-- 4. Vitrines ---------------------------------------------------------------------------------------------------------
	same(Zones[5].WindowHP, 8702929, tag .. " : PV zone 5")
	same(Zones[6].WindowHP, 101694915, tag .. " : PV zone 6 (à deux)")
	same(AdvicePanel.strengthText(Zones[5]), "Strength 320K", tag .. " : panneau zone 5")
	same(AdvicePanel.strengthText(Zones[6]), "Strength 4M", tag .. " : panneau zone 6 (2M à deux)")
	if on then
		-- Cantin, 25/12 (« censé être plus dur la zone 7 ») : 8M au lieu de 4M. 6,5 s × 5 coups/s × 8M ÷ (1 + 0,03 × 6,5) = 260M ÷ 1,195.
		same(Zones[7].WindowHP, 217573222, tag .. " : PV zone 7 (seul)")
		same(AdvicePanel.strengthText(Zones[7]), "Strength 8M", tag .. " : panneau zone 7, plus que la zone 6")
		local solo = newPlayer("Solo")
		solo.attrs = { Damage = 4000000, ShownSpeed = 30e12 } -- ce que demande la zone 6
		local damage6, speed6 = AdvicePanel.levels(solo, Zones[6])
		check(damage6 == "Green" and speed6 == "Green", tag .. ` : prêt pour la zone 6 ({damage6}, {speed6})`)
		local damage, speed = AdvicePanel.levels(solo, Zones[7])
		check(damage == "Orange" and speed == "Red", tag .. ` : pas pour la zone 7 ({damage}, {speed})`)
		solo.attrs = { Damage = 8000000, ShownSpeed = 120e12 }
		damage, speed = AdvicePanel.levels(solo, Zones[7])
		check(damage == "Green" and speed == "Green", tag .. ` : à la force et à la Speed du panneau, vert en zone 7 ({damage}, {speed})`)
	end

	-- 5. Annonces ---------------------------------------------------------------------------------------------------------
	same(Announce.ValueMinIncome, if on then 9765625000000 else 976562500000, tag .. " : seuil des annonces (Mythique de la dernière zone)")
end

print(`banc zone7prep : {checks} vérification(s), {fails} échec(s)`)
