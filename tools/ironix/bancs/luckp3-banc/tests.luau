--!nocheck
-- Banc luckp3 (voir run.sh). Harnais repris du banc oddsconform (faux arbre de modules, faux Workspace, faux joueur).


local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC " .. label)
	elseif VERBOSE then
		print("ok " .. label)
	end
end
-- Fréquence mesurée sur N tirages : sautée quand TIRAGES est posé (mutants.sh, passage rapide), le reste est vérifié pareil.
local function frequence(ok, label)
	if TIRAGES == nil then
		check(ok, label)
	end
end
local function has(path, text)
	local source = SOURCES[path]
	return source ~= nil and string.find(source, text, 1, true) ~= nil
end

---------------------------------------------------------------- faux arbre de modules
local Node = {}
local function node(name, parent, value)
	local n = setmetatable({ Name = name, kids = {}, value = value, _parent = parent }, Node)
	if parent then
		rawget(parent, "kids")[name] = n
	end
	return n
end
Node.__index = function(t, k)
	if k == "Parent" then
		return rawget(t, "_parent")
	elseif k == "WaitForChild" or k == "FindFirstChild" then
		return function(self, name)
			return rawget(self, "kids")[name]
		end
	elseif k == "IsA" then
		return function(_, class)
			return class == "ModuleScript"
		end
	end
	return rawget(t, "kids")[k]
end

local FAKES = {}
local cache = {}
local fakeRequire
local function loadNode(n)
	if cache[n] ~= nil then
		return cache[n]
	end
	local value = rawget(n, "value")
	if type(value) ~= "string" then
		cache[n] = value
		return value
	end
	local fn = assert(loadstring(value, rawget(n, "Name")))
	setfenv(fn, setmetatable({ script = n, require = fakeRequire }, { __index = function(_, k)
		return FAKES[k] or _G[k]
	end }))
	local result = fn()
	cache[n] = result
	return result
end
fakeRequire = function(n)
	assert(type(n) == "table" and getmetatable(n) == Node, "require d'autre chose qu'un module du faux arbre")
	return loadNode(n)
end

-- Shared/{Config/*, modules communs}, ProductIds remplacé (jeu PROD ou DEV).
local function tree(isDev)
	table.clear(cache)
	local shared = node("Shared", nil, nil)
	local config = node("Config", shared, nil)
	for path, source in SOURCES do
		local name = string.match(path, "^shared/Config/([%w_]+)%.luau$")
		if name then
			node(name, config, source)
		end
	end
	node("ProductIds", config, { IsDev = isDev, Pick = function(_, id) return id end, PurchasesDisabled = false })
	for _, name in { "BoxZoneTag", "ZoneBoxEverywhere", "ZoneBoxOdds", "ItemWeight", "OpenLuck", "ItemOdds", "Format", "ChanceDetails" } do
		node(name, shared, SOURCES[`shared/{name}.luau`])
	end
	return shared
end
local any = setmetatable({}, { __index = function(_, k) return k end })
local function ctor()
	return setmetatable({}, { __index = function() return function(...) return { ... } end end })
end
FAKES.Color3 = ctor()
FAKES.Enum = setmetatable({}, { __index = function() return any end })
for _, name in { "UDim2", "UDim", "Vector2", "ColorSequence", "ColorSequenceKeypoint", "NumberSequence", "NumberSequenceKeypoint", "NumberRange", "Vector3", "CFrame", "BrickColor", "Instance", "TweenInfo" } do
	FAKES[name] = ctor()
end
FAKES.game = setmetatable({ GameId = 0, PlaceId = 0 }, { __index = function() return function() return setmetatable({}, { __index = function() return function() return nil end end }) end end })
-- Attributs du Workspace (ServerLuck, LiveEventShelfLuck, LiveEventOwnShelfLuck, AdminAbuseShelfLuck) ; heure du serveur : NOW.
local ATTR = {}
NOW = 1000
FAKES.workspace = { GetAttribute = function(_, k) return ATTR[k] end, GetServerTimeNow = function() return NOW end }

local ON = VARIANTE == "on"
local shared = tree(false)
local kids = rawget(shared, "kids")
node("LuckRecal", shared, SOURCES["shared/LuckRecal.luau"])
node("Lockpick", shared, SOURCES["shared/Lockpick.luau"])
node("LuckP3", shared, SOURCES["shared/LuckP3.luau"])
local cfg = rawget(kids.Config, "kids")
local Rarities = loadNode(cfg.Rarities)
local Zones = loadNode(cfg.Zones)
local Items = loadNode(cfg.Items)
local Features = loadNode(cfg.Features)
local Monetization = loadNode(cfg.Monetization)
local Mutations = loadNode(cfg.Mutations)
local ShelfBoxes = loadNode(cfg.ShelfBoxes)
local ShelfOpen = loadNode(cfg.ShelfOpen)
local Rules = loadNode(cfg.LuckP3)
local LiveEvents = loadNode(cfg.LiveEvents)
local Rewards = loadNode(cfg.Rewards)
local OpenLuck = loadNode(kids.OpenLuck)
local ItemWeight = loadNode(kids.ItemWeight)
local LuckP3 = loadNode(kids.LuckP3)
local Lockpick = loadNode(kids.Lockpick)
local ChanceDetails = loadNode(kids.ChanceDetails)
local ItemOdds = loadNode(kids.ItemOdds)

local function near(a, b, tol)
	return type(a) == "number" and type(b) == "number" and math.abs(a - b) <= (tol or 1e-9)
end
local function lineOf(lines, id)
	for _, line in lines do
		if line.Id == id then
			return line
		end
	end
	return nil
end
local function percentOf(lines, id)
	local line = lineOf(lines, id)
	return if line then line.Percent else 0
end
-- Texte de la carte du gamepass ×2 Luck (Monetization.Passes).
local function passEffect(money)
	for _, pass in money.Passes do
		if pass.Key == "DoubleLuck" then
			return pass.Effect
		end
	end
	return ""
end
local function partsWith(parts, picks)
	local p = table.clone(parts)
	p.Picks = picks
	return p
end

---------------------------------------------------------------- 0. le terrain
print(`  0. interrupteurs ({VARIANTE})`)
if VARIANTE == "depot" then
	-- Le fichier tel quel (validation finale de Cantin, 18/12) : allumé dans le jeu DEV, éteint en PROD jusqu'à son accord.
	check(string.find(SOURCES["shared/Config/Features.luau"], "\tLuckP3 = true,\n\tLuckP3Dev = true,\n", 1, true) ~= nil, "Features : LuckP3 = true (PROD, Cantin 18/12 soir), LuckP3Dev = true (DEV)")
	check(string.find(SOURCES["shared/Config/Features.luau"], "\n\tLockpickSeriesEvent = true,\n\tLockpickSeriesEventDev = true,\n", 1, true) ~= nil, "Features : LockpickSeriesEvent = true, …Dev = true (mesure seule)")
	check(LuckP3.On() == true and ChanceDetails.P3Lucks({}) ~= nil and ChanceDetails.P3Sum({}) ~= nil, "jeu PROD : LuckP3 allumé (Cantin 18/12 soir), la vue est le tirage additif")
	check(percentOf(ChanceDetails.Box(3, "Rare", { Personal = 3, Dose = 3 }).Rarities, "Rare") > percentOf(ChanceDetails.Box(3, "Rare", {}).Rarities, "Rare"), "jeu PROD : colis Rare zone 3, ×3 Luck donne plus de Rare que sans (Luck additive)")
	check(Lockpick.OpenBonus(1) == 1 and Lockpick.OpenBonus(4) == 4, `jeu PROD : crochetage +1 par réussite (Luck additive ; lu {Lockpick.OpenBonus(1)} / {Lockpick.OpenBonus(4)})`)
	check(Monetization.LuckP3Texts == true and passEffect(Monetization) ~= "×2 luck on every box, forever", `jeu PROD : textes des offres exacts (Luck additive ; lu « {passEffect(Monetization)} »)`)
	local dev = tree(true)
	local devKids = rawget(dev, "kids")
	node("LuckRecal", dev, SOURCES["shared/LuckRecal.luau"])
	node("Lockpick", dev, SOURCES["shared/Lockpick.luau"])
	node("LuckP3", dev, SOURCES["shared/LuckP3.luau"])
	local devDetails = loadNode(devKids.ChanceDetails)
	check(loadNode(devKids.LuckP3).On() == true and devDetails.P3Lucks({}) ~= nil, "jeu DEV : LuckP3 allumé")
	check(near(percentOf(devDetails.Box(3, "Rare", { Dose = 3, Picks = 4 }).Rarities, "Rare"), 77.6995, 6e-5), "jeu DEV : colis Rare zone 3 sous ×3 Luck à 4/4 : 77,6995 % (étude)")
	check(devDetails.P3Sum({ Dose = 3, Pass = 2, Server = 8 }) == 13, "jeu DEV : ×2 + ×3 + Server ×8 = ×13")
	local devMoney = loadNode(rawget(devKids.Config, "kids").Monetization)
	check(devMoney.LuckP3Texts == true and string.find(passEffect(devMoney), "shelf boxes", 1, true) ~= nil and string.find(passEffect(devMoney), "adds up", 1, true) ~= nil, "jeu DEV : texte du gamepass ×2 Luck exact (shelf boxes, adds up)")
	check(loadNode(devKids.Lockpick).OpenBonus(4) == 4, "jeu DEV : crochetage +1 par réussite")
	print(string.format("%d vérification(s), %d échec(s)", checks, fails))
	return
end
check(string.find(SOURCES["shared/Config/Features.luau"], "\n\tLuckP3 = " .. tostring(ON) .. ",\n\tLuckP3Dev = " .. tostring(ON) .. ",", 1, true) ~= nil, `Features.LuckP3 et LuckP3Dev = {tostring(ON)} dans cette variante`)
check(Features.LuckP3 == ON and Features.LuckP3Dev == ON and LuckP3.On() == ON, `LuckP3.On() = {tostring(ON)}`)
check(Lockpick.OpenSteps() == 4 and LuckP3.Steps() == 4, "série de crochetage : 4 tests")
check(ShelfOpen.ShelfStepUp == 0.05, "ShelfOpen.ShelfStepUp reste 0,05")
check(OpenLuck.V2 == true and ShelfOpen.Reveal.EventLuck == true, "terrain : modèle de chance V2 et Luck Rush comptés (comme le jeu)")

local HEIST = SOURCES["server/Services/StoreHeistService.luau"]
local revealBody = string.match(HEIST, "\nlocal function startReveal%(.-\nend\n") or ""
local function inReveal(text)
	return string.find(revealBody, text, 1, true)
end
-- Faux joueur : attributs posés par le banc.
local function playerWith(attrs)
	return { GetAttribute = function(_, k) return attrs[k] end, UserId = 1, Name = "Ada" }
end
local function grab(src, pattern)
	local body = string.match(src, pattern)
	assert(body, "introuvable : " .. pattern)
	return body
end
-- onClaimLoaded de GroupGiftService, joué sur un faux profil : rend (profil, attributs posés, chance relancée ?).
local function giftLoad(data, itemOn, p3On)
	local GIFT = SOURCES["server/Services/GroupGiftService.luau"]
	local chunk = table.concat({
		grab(GIFT, "(local function setAttribute%(.-\nend\n)"), grab(GIFT, "(local function publishLuck%(.-\nend\n)"),
		grab(GIFT, "(local function luckLeftOf%(.-\nend\n)"), grab(GIFT, "(local function startLuck%(.-\nend\n)"),
		grab(GIFT, "(local function onClaimLoaded%(.-\nend\n)"),
	}, "\n") .. "\nreturn onClaimLoaded"
	local fn = assert(loadstring(chunk, "GroupGiftService (extrait)"))
	local Players = {}
	local set, lucks = {}, {}
	local someone = { Parent = Players, GetAttribute = function(_, k) return set[k] end, SetAttribute = function(_, k, v) set[k] = v end }
	setfenv(fn, setmetatable({
		Players = Players, OpenLuck = OpenLuck, CLAIM = Rewards.GroupGift.Claim, lucks = lucks, sessions = {},
		now = function() return 1000 end, DataService = { Get = function() return data end },
		Rewards = { GroupGiftItemOn = itemOn }, LiveFeatures = { On = function(name) return name == "LuckP3" and p3On end },
		publishClaimed = function() end, watchMember = function() end, task = { spawn = function() end },
	}, { __index = _G }))
	fn()(someone)
	return set, lucks[someone]
end

if not ON then
	---------------------------------------------------------------- coupé = publié
	print("  1. coupé : rien de P3 ne s'applique")
	check(ChanceDetails.P3Lucks({}) == nil and ChanceDetails.P3Lucks({ Server = 8, Picks = 4 }) == nil and ChanceDetails.P3Sum({ Dose = 3 }) == nil, "ChanceDetails.P3Lucks et P3Sum rendent nil")
	check(#ChanceDetails.Weights({ Server = 8 }) == 0, "ChanceDetails.Weights : aucune ligne")
	for _, zone in { 1, 2, 3, 4, 5, 6 } do
		for _, f in { 2, 4, 8 } do
			local a = OpenLuck.ShelfOdds(ShelfBoxes.ZoneOdds[zone], Rarities.List, f)
			local b = OpenLuck.StockOdds(ShelfBoxes.ZoneOdds[zone], Rarities.List, f)
			local same = true
			for _, r in Rarities.List do
				same = same and a[r.Id] == b[r.Id]
			end
			check(same, `zone {zone}, Server ×{f} : OpenLuck.ShelfOdds = OpenLuck.StockOdds (règle publiée)`)
		end
	end
	-- Rayon publié de la zone 3 sous Server ×2 (étude C, 4.1 : 0 / 97,01 / 2,99) : la plus basse est vidée, comme avant.
	local stock = ChanceDetails.ShelfStock(3, 2)
	check(near(percentOf(stock, "Common"), 0, 1e-9) and near(percentOf(stock, "Uncommon"), 97.01, 0.006) and near(percentOf(stock, "Rare"), 2.99, 0.006), "ShelfStock zone 3 Server ×2 : 0 / 97,01 / 2,99 (publié)")
	-- Meilleur colis publié : la chance n'y change aucune rareté (étude C : colis Rare de la zone 3, 66,80 % de ×1 à ×110).
	for _, parts in { {}, { Personal = 3 }, { Server = 8 }, { Personal = 6, Server = 8 }, { Personal = 6, Server = 8, Dose = 3, Pass = 2, Admin = 2 } } do
		check(near(percentOf(ChanceDetails.Box(3, "Rare", parts).Rarities, "Rare"), 66.80, 0.006), `colis Rare zone 3 : 66,80 % de Rare (publié, bonus {parts.Personal or 1} / {parts.Server or 1})`)
	end
	-- Mutations publiées : seule la Server Luck (×8 : 100 % d'objets mutés ; ×3 Luck : 14,2 %).
	check(near(percentOf(ChanceDetails.Mutations({ Server = 8 }), "None"), 0, 1e-9), "mutations Server ×8 : 100 % d'objets mutés (publié)")
	check(near(percentOf(ChanceDetails.Mutations({ Personal = 3, Dose = 3 }), "None"), 85.8, 1e-6), "mutations ×3 Luck : 85,8 % sans mutation (publié)")
	local view = ChanceDetails.ForOffer("Luck3", {}, 3)
	check(view ~= nil and view.Weights == nil and view.Mutations == nil and view.Sums == nil, "vue d'achat ×3 Luck : ni poids, ni mutations, ni somme (publié)")
	local server = ChanceDetails.ForOffer("ServerLuck8", {}, 3)
	check(server ~= nil and server.Weights == nil and server.Mutations ~= nil, "vue d'achat Server ×8 : mutations publiées, pas de poids")
	check(inReveal("\n\telse\n\t\t-- Cantin 17/12 (Features.LuckRecalLockpick)") ~= nil and inReveal("drawShelfContent(box.Rarity, store.Zone, luck, nil, nil, nil, nil, player)") ~= nil, "startReveal : la branche publiée du tirage est toujours là")
	check(inReveal("\t\t\t\tluck *= boost") ~= nil, "startReveal : méga tirage multiplié quand P3 est coupé (publié)")
	check(ChanceDetails.EventBox("Legendary", { Dose = 3 }) == nil and ChanceDetails.Rain(3, 8) == nil, "coupé : aucune vue P3 des rayons d'événement ni de la pluie d'objets (tirage publié, ×N tiré)")
	check(string.find(HEIST, "\t\tluck = drawLuckV2(player, true, Workspace:GetAttribute(\"LiveEventShelfLuck\"))", 1, true) ~= nil and string.find(HEIST, "\t\tlocal luck = drawLuck()\n\t\tlocal content = drawShelfContent(boxRarity, zone, luck)", 1, true) ~= nil, "coupé : les branches publiées de startOpening et de DrawForZone sont toujours là")
	-- Publié : dose × gamepass (×6), additionné à la Server Luck ; le crochetage vaut +1,5 ; PartsOf ne pose ni Dose ni Admin.
	do
		local someone = playerWith({ PaidRandomItems = "allowed", PersonalLuck = 3, PersonalLuckEndsAt = 5000, PassDoubleLuck = true })
		ATTR.ServerLuck = 8
		check(OpenLuck.PersonalFactorOf(someone) == 6 and OpenLuck.WheelLuck(someone) == 14, "publié : dose × gamepass = ×6 ; roue : Bought = ×14 (6 + 8)")
		local parts = ChanceDetails.PartsOf(someone)
		check(parts.Dose == nil and parts.Admin == nil and parts.Personal == 6, "publié : PartsOf sans Dose ni Admin")
		ATTR.LiveEventShelfLuck = 6
		ATTR.AdminAbuseShelfLuck = 2
		check(ChanceDetails.PartsOf(someone).Event == 6, "publié : PartsOf.Event = LiveEventShelfLuck (événement × admin)")
		ATTR.LiveEventShelfLuck, ATTR.AdminAbuseShelfLuck, ATTR.ServerLuck = nil, nil, nil
	end
	check(Lockpick.OpenBonus(1) == 1.5 and Lockpick.OpenBonus(4) == 6 and Lockpick.OpenLuck(13, 4) == 19 and Lockpick.OpenText(4) == "+6 LUCK MAX!", "publié : crochetage +1,5 par réussite, +6 au plus")
	-- Cadeau du groupe : coupé, le reste d'un ancien ×2 repart comme avant (publié).
	do
		local data = { GroupGift = true, GroupGiftLuckLeft = 900 }
		local set, running = giftLoad(data, true, false)
		check(set.GiftLuck == 2 and set.GiftLuckEndsAt == 1900 and running == 1900 and data.GroupGiftLuckLeft == 900, "publié : le reste du ×2 du cadeau du groupe repart à la connexion (inchangé tant que LuckP3 est coupé)")
	end
	check(Monetization.LuckP3Texts == false and Monetization.ProductByKey.Luck3.Effect == "Better items for 30 min" and passEffect(Monetization) == "×2 luck on every box, forever" and LiveEvents.ById.LuckRush.Effect == "×3 luck on every shelf box", "publié : textes des offres et de Luck Rush inchangés")
	print(string.format("%d vérification(s), %d échec(s)", checks, fails))
	return
end

---------------------------------------------------------------- 1. valeurs et règle de cumul (validation finale de Cantin)
print("  1. coefficients, références, somme des ×N")
check(Rules.RarityReference == 1.66 and Rules.WeightReference == 1.584, "références : rareté 1,66, poids 1,584")
local WANT_COEF = { Rarity = { 0.6, 0.7, 0.8, 0.9, 1 }, Weight = { 0.8, 0.85, 0.9, 0.95, 1 }, Mutation = { 0.36, 0.49, 0.64, 0.81, 1 } }
for kind, list in WANT_COEF do
	for picks = 0, 4 do
		check(near(LuckP3.Coefficient(kind, picks), list[picks + 1], 1e-12), `coefficient {kind} à {picks}/4 = {list[picks + 1]}`)
	end
end
check(near(LuckP3.Coefficient("Rarity", nil), 0.6, 1e-12) and near(LuckP3.Coefficient("Rarity", 9), 1, 1e-12) and near(LuckP3.Coefficient("Rarity", -3), 0.6, 1e-12), "réussites absentes ou hors bornes : 0/4 ou 4/4")
local function sum(parts)
	return LuckP3.Boosts(parts)
end
-- Les exemples de Cantin, mot pour mot (DECISION-CANTIN-ADDITIF.md) : ×2 + ×3 = ×5 ; + Server ×8 = ×13 ; + Luck Rush = ×16 ;
-- à 4/4 : ×20 au compteur ; annonce admin ×2 sur un joueur à ×13 = ×15 ; ×1 sans rien ; un bonus seul = son étiquette.
check(sum({}) == 1, "aucun bonus : ×1")
check(sum({ Pass = 2 }) == 2 and sum({ Dose = 3 }) == 3 and sum({ Server = 8 }) == 8 and sum({ Event = 3 }) == 3 and sum({ Admin = 2 }) == 2 and sum({ Mega = 10 }) == 10, "un bonus seul vaut son étiquette (×2, ×3, ×8, Luck Rush ×3, admin ×2, méga ×10) : la base ne s'y ajoute pas")
check(sum({ Pass = 2, Dose = 3 }) == 5, "gamepass ×2 + Luck ×3 = ×5")
check(sum({ Pass = 2, Dose = 3, Server = 8 }) == 13, "avec Server Luck ×8 = ×13")
check(sum({ Pass = 2, Dose = 3, Server = 8, Event = 3 }) == 16, "avec Luck Rush ×3 = ×16")
check(Lockpick.OpenLuck(sum({ Pass = 2, Dose = 3, Server = 8, Event = 3 }), 4) == 20, "avec un crochetage à 4/4 = ×20 au compteur (+1 par réussite)")
check(sum({ Pass = 2, Dose = 3, Server = 8, Admin = 2 }) == 15, "annonce admin ×2 sur un joueur à ×13 = ×15 (additif)")
check(sum({ Pass = 2, Dose = 3, Server = 8, Event = 3, Admin = 2, Mega = 1000 }) == 1018 and sum({ Server = 8, Admin = 100, Mega = 1000 }) == 1108, "aucun plafond global : ×1 018 et ×1 108 avec les boosts d'admin, tous additifs")
check(sum({ Dose = 1, Pass = 1, Server = 1, Event = 0.5, Admin = "x", Mega = 0 / 0 }) == 1 and sum({ Dose = 3, Server = math.huge }) == 3, "un ×N illisible, ≤ ×1, NaN ou infini n'est pas un bonus")
check(sum({ Dose = 3, Pass = 2, Server = 8, Personal = 6, Skill = 1.5, Gift = 2 }) == 13, "ni Personal (dose × gamepass), ni tuile Box Luck, ni cadeau du groupe dans la somme")
check(Rules.BoostCap == nil and Rules.MutationLuckCap == nil and Rules.ServerMutationRule == nil, "Config/LuckP3 : ni plafond des boosts, ni plafond des mutations, ni ancienne règle multiplicative")
do
	local l0, l2, l4 = LuckP3.Lucks(8, 0), LuckP3.Lucks(8, 2), LuckP3.Lucks(8, 4)
	check(near(l0.Rarity, 7.6, 1e-12) and near(l0.Weight, 7.8, 1e-12) and near(l0.Mutation, 7.36, 1e-12) and near(l0.MutationFloor, 0.36, 1e-12), "Server ×8 à 0/4 : Luck utile 7,6 / 7,8 / 7,36 (7 + coefficient)")
	check(near(l2.Rarity, 7.8, 1e-12) and near(l2.Weight, 7.9, 1e-12) and near(l2.Mutation, 7.64, 1e-12), "Server ×8 à 2/4 : 7,8 / 7,9 / 7,64")
	check(l4.Rarity == 8 and l4.Weight == 8 and l4.Mutation == 8 and l4.MutationFloor == 1, "Server ×8 à 4/4 : 8 / 8 / 8 (un achat ×N seul à 4/4 = N fois la référence)")
	local f0, f4 = LuckP3.Lucks(1, 0), LuckP3.Lucks(1, 4)
	check(near(f0.Rarity, 0.6, 1e-12) and near(f0.Weight, 0.8, 1e-12) and near(f0.Mutation, 0.36, 1e-12) and f0.MutationFloor == nil and f4.Rarity == 1 and f4.Weight == 1 and f4.Mutation == 1 and f4.MutationFloor == nil, "sans bonus : les coefficients seuls (0,6 / 0,8 / 0,36 à 0/4 ; 1 / 1 / 1 à 4/4)")
	local t = LuckP3.Lucks(20 - 4, 4)
	check(t.Rarity == 16 and LuckP3.Lucks(16, 0).Rarity == 15.6, "tout + Luck Rush : Luck utile 16 à 4/4, 15,6 à 0/4 (étude 4.1)")
end

---------------------------------------------------------------- 2. rayons sous Server Luck : ADD-rayons.csv
print("  2. rayons (ADD-rayons.csv, règle 1,1 et 2 crans)")
check(Rules.ShelfExponent == 1.1 and Rules.ShelfMaxSteps == 2, "Config/LuckP3 : exposant 1,1, 2 crans")
local function zoneBoxes(zone)
	local list = {}
	for _, r in Rarities.List do
		if (ShelfBoxes.ZoneOdds[zone][r.Id] or 0) > 0 then
			table.insert(list, r.Id)
		end
	end
	return list
end
local shelfSeen = 0
for _, row in DATA_RAYONS do
	local zone, f, low, top = row[1], row[2], row[3], row[4]
	local boxes = zoneBoxes(zone)
	local stock = ChanceDetails.ShelfStock(zone, f)
	local gotLow, gotTop = percentOf(stock, boxes[1]), percentOf(stock, boxes[#boxes])
	shelfSeen += 1
	check(near(gotLow, low, 6e-3) and near(gotTop, top, 6e-5) and gotLow > 0, string.format("rayon zone %d, Server ×%d : colis le plus bas %.3f %% (étude %.2f), le plus rare %.4f %% (étude %.4f)", zone, f, gotLow, low, gotTop, top))
end
check(shelfSeen == 18, `{shelfSeen} rayons de l'étude contrôlés (6 zones × Server ×2, ×4, ×8)`)
-- Server ×2 : le colis le plus rare de chaque zone au moins aussi fréquent que sous la règle publiée (littéraux « PROD » du CSV).
for _, row in DATA_RAYONS_PROD do
	if row[2] == 2 then
		local boxes = zoneBoxes(row[1])
		local got = percentOf(ChanceDetails.ShelfStock(row[1], 2), boxes[#boxes])
		check(got >= row[4], string.format("rayon zone %d, Server ×2 : colis le plus rare %.4f %% ≥ règle publiée %.4f %%", row[1], got, row[4]))
	end
end
for zone = 1, 6 do
	local base = ChanceDetails.ShelfStock(zone, nil)
	local same = true
	for id, w in ShelfBoxes.ZoneOdds[zone] do
		same = same and (w <= 0 or near(percentOf(base, id), w, 1e-9))
	end
	check(same, `rayon zone {zone} sans Server Luck = ZoneOdds`)
end

---------------------------------------------------------------- 3. rareté, poids, mutations : ADD-rarete.csv, ADD-profils.csv, ADD-mutations.csv
print("  3. rareté d'un colis au hasard du rayon (ADD-rarete.csv), poids et mutés (ADD-profils.csv)")
local BOOSTS = {
	["aucun"] = {}, ["x2 permanent"] = { Pass = 2 }, ["x3 Luck"] = { Dose = 3 }, ["x2 perm + x3"] = { Pass = 2, Dose = 3 },
	["Server x2"] = { Server = 2 }, ["Server x4"] = { Server = 4 }, ["Server x8"] = { Server = 8 },
	["x2 perm + Server x8"] = { Pass = 2, Server = 8 }, ["x3 + Server x8"] = { Dose = 3, Server = 8 },
	["x2 perm + x3 + Server x8"] = { Pass = 2, Dose = 3, Server = 8 }, ["cumul + Luck Rush x3"] = { Pass = 2, Dose = 3, Server = 8, Event = 3 },
	["Luck Rush x3 seul"] = { Event = 3 }, ["x2 perm + x3 + Server x2"] = { Pass = 2, Dose = 3, Server = 2 }, ["x2 perm + x3 + Server x4"] = { Pass = 2, Dose = 3, Server = 4 },
}
local RARITY_COLUMNS = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }
-- Un colis au hasard du rayon (regarni sous la Server Luck du profil) : part de chaque rareté d'objet.
local function mixOf(zone, parts)
	local out = {}
	for _, line in ChanceDetails.ShelfStock(zone, parts.Server) do
		for _, r in ChanceDetails.Box(zone, line.Id, parts).Rarities do
			out[r.Id] = (out[r.Id] or 0) + line.Percent / 100 * r.Percent
		end
	end
	return out
end
do
	local rows, bad, first = 0, 0, ""
	for _, row in DATA_RARETE do
		local parts = BOOSTS[row[1]]
		assert(parts, "boost inconnu du banc : " .. row[1])
		local mix = mixOf(row[3], partsWith(parts, row[2]))
		rows += 1
		for index, id in RARITY_COLUMNS do
			if not near(mix[id] or 0, row[3 + index], 6e-4) then
				bad += 1
				first = if first == "" then string.format("%s %d/4 zone %d %s : %.4f pour %.3f", row[1], row[2], row[3], id, mix[id] or 0, row[3 + index]) else first
			end
		end
	end
	check(rows == 252, `{rows} profils de rareté de l'étude (14 cumuls × 0/4, 2/4, 4/4 × 6 zones)`)
	check(bad == 0, `rareté de l'objet d'un colis au hasard du rayon = étude, 7 raretés par profil : {bad} écart(s) {first}`)
end
local Weight = loadNode(cfg.Weight)
local function weightTails(parts)
	local tiers = ItemWeight.TierChances(LuckP3.WeightLuck(ChanceDetails.P3Lucks(parts).Weight))
	local t1, total = 0, 0
	for index, tier in Weight.Tiers do
		total += tiers[index]
		if tier.Min >= 1000 then
			t1 += tiers[index]
		end
	end
	return t1, total, tiers
end
do
	local rows, bad, first = 0, 0, ""
	local function miss(label)
		bad += 1
		first = if first == "" then label else first
	end
	for _, row in DATA_PROFILS do
		local base = BOOSTS[row[1]]
		local picks, zone = row[3], row[4]
		local parts = partsWith(base, picks)
		rows += 1
		local label = string.format("%s %d/4 zone %d", row[1], picks, zone)
		-- compteur : somme des ×N + 1 par réussite
		if Lockpick.OpenLuck(ChanceDetails.P3Sum(parts), picks) ~= row[2] then
			miss(label .. " : compteur")
		end
		-- meilleure rareté de la zone (la plus haute qui sort), un colis au hasard du rayon
		local mix, top = mixOf(zone, parts), 0
		for _, r in Rarities.List do
			if (mix[r.Id] or 0) > 0 then
				top = mix[r.Id]
			end
		end
		if not near(top, row[5], 6e-5) then
			miss(string.format("%s : meilleure rareté %.5f pour %.4f", label, top, row[5]))
		end
		local weights = ChanceDetails.Weights(parts)
		local t1, total = weightTails(parts)
		if not (near(100 - percentOf(weights, "Normal"), row[6], 6e-4) and near(t1, row[7], 6e-5) and near(total, 100, 1e-9)) then
			miss(string.format("%s : poids %.4f / %.5f pour %.3f / %.4f", label, 100 - percentOf(weights, "Normal"), t1, row[6], row[7]))
		end
		local mutations = ChanceDetails.Mutations(parts)
		if not (near(100 - percentOf(mutations, "None"), row[8], 6e-3) and near(percentOf(mutations, "Rainbow"), row[9], 6e-5)) then
			miss(string.format("%s : mutés %.3f, Rainbow %.5f pour %.2f / %.4f", label, 100 - percentOf(mutations, "None"), percentOf(mutations, "Rainbow"), row[8], row[9]))
		end
	end
	check(rows == 252, `{rows} profils de l'étude (ADD-profils.csv)`)
	check(bad == 0, `compteur, meilleure rareté, poids (250 kg et plus, 1 t et plus), objets mutés et Rainbow = étude : {bad} écart(s) {first}`)
end

print("  4. mutations (ADD-mutations.csv) ; Server Luck à 4/4 : 28,4 / 56,8 / 100 %")
local EFFECT_IDS = { "None", "Shiny", "Gold", "Neon", "Diamond", "Glitch", "Hacked", "Rainbow" }
do
	local rows = 0
	for _, m in DATA_MUTATIONS do
		local lines = ChanceDetails.Mutations(partsWith(BOOSTS[m[1]], m[2]))
		local ok, why, total = #lines == 8, "", 0
		for index, id in EFFECT_IDS do
			local got = percentOf(lines, id)
			total += got
			if not near(got, m[2 + index], if id == "None" then 6e-3 else 6e-5) then
				ok, why = false, string.format("%s %.5f pour %.4f", id, got, m[2 + index])
			end
		end
		rows += 1
		check(ok and near(total, 100, 1e-9), `mutations {m[1]} {m[2]}/4 = étude {why}`)
	end
	check(rows == 42, `{rows} lignes de mutations de l'étude`)
	-- Décision de Cantin, en clair : objets mutés à 4/4 sous Server ×2 / ×4 / ×8 sans autre bonus (les fréquences d'avant).
	local function muted(parts)
		return 100 - percentOf(ChanceDetails.Mutations(parts), "None")
	end
	check(near(muted({ Server = 2, Picks = 4 }), 28.4, 1e-9) and near(muted({ Server = 4, Picks = 4 }), 56.8, 1e-9) and near(muted({ Server = 8, Picks = 4 }), 100, 1e-9), "Server Luck à 4/4 : 28,4 %, 56,8 % et 100 % d'objets mutés")
	check(near(muted({ Dose = 3, Picks = 4 }), 42.6, 1e-9) and near(muted({ Pass = 2, Picks = 4 }), 28.4, 1e-9) and near(muted({ Pass = 2, Dose = 3, Picks = 4 }), 71, 1e-9), "achats personnels à 4/4 : ×2 28,4 %, ×3 42,6 %, ×2 + ×3 71,0 % (validé par Cantin)")
	-- À 100 %, la Luck en plus améliore encore la QUALITÉ : Rainbow monte, Shiny baisse, total toujours 100.
	local function line(parts, id)
		return percentOf(ChanceDetails.Mutations(parts), id)
	end
	local a, b, c = { Server = 8, Picks = 4 }, { Pass = 2, Dose = 3, Server = 8, Picks = 4 }, { Pass = 2, Dose = 3, Server = 8, Event = 3, Picks = 4 }
	check(muted(a) == 100 and muted(b) == 100 and muted(c) == 100 and line(b, "Rainbow") > line(a, "Rainbow") and line(c, "Rainbow") > line(b, "Rainbow") and line(b, "Shiny") < line(a, "Shiny") and line(c, "Hacked") > line(b, "Hacked"), "à 100 % d'objets mutés, chaque bonus de plus améliore la qualité (Rainbow et Hacked montent, Shiny baisse)")
	check(line({ Server = 8, Picks = 4 }, "Rainbow") > line({ Server = 8, Picks = 0 }, "Rainbow") and line({ Server = 8, Picks = 3 }, "Rainbow") > line({ Server = 8, Picks = 2 }, "Rainbow"), "à 100 % d'objets mutés, chaque réussite au crochetage garde un intérêt (Rainbow monte)")
end

---------------------------------------------------------------- 5. les 420 situations : ×3 Luck contre sans, à situation identique
print("  5. les 420 situations de l'étude (ADD-x3.csv) : ×3 Luck contre sans, vrai code")
local EPS = 1e-10
do
	local SITS = { ["sans autre boost"] = {}, ["x2 permanent"] = { Pass = 2 }, ["Server x8"] = { Server = 8 }, ["x2 perm + Server x8"] = { Pass = 2, Server = 8 } }
	local rows, bad, flat, first = 0, 0, 0, ""
	local seen = {}
	local function tailsGain(listA, listB, n) -- cumuls depuis le haut : plus grande hausse et plus grande baisse de B contre A
		local ca, cb, better, worse = 0, 0, 0, 0
		for i = n, 1, -1 do
			ca += listA[i]
			cb += listB[i]
			better = math.max(better, cb - ca)
			worse = math.max(worse, ca - cb)
		end
		return better, worse
	end
	for _, row in DATA_X3 do
		local base = SITS[row[1]]
		assert(base, "situation inconnue du banc : " .. row[1])
		local zone, box, picks = row[2], row[3], row[4]
		local a = partsWith(base, picks)
		local b = table.clone(a)
		b.Dose = 3
		rows += 1
		seen[`{row[1]}|{zone}|{box}|{picks}`] = true
		local ra, rb = ChanceDetails.Box(zone, box, a).Rarities, ChanceDetails.Box(zone, box, b).Rarities
		local la, lb = {}, {}
		for index, r in Rarities.List do
			la[index], lb[index] = percentOf(ra, r.Id), percentOf(rb, r.Id)
		end
		local rGain, rLoss = tailsGain(la, lb, #Rarities.List)
		local _, _, ta = weightTails(a)
		local _, _, tb = weightTails(b)
		local wGain, wLoss = tailsGain(ta, tb, #ta)
		local ma, mb = ChanceDetails.Mutations(a), ChanceDetails.Mutations(b)
		local mGain = percentOf(ma, "None") - percentOf(mb, "None")
		local rbGain = percentOf(mb, "Rainbow") - percentOf(ma, "Rainbow")
		local label = string.format("%s zone %d colis %s %d/4", row[1], zone, box, picks)
		if not (near(rGain, row[5], 6e-5) and near(rLoss, row[6], 6e-5) and near(wGain, row[7], 6e-5) and near(mGain, row[8], 6e-4) and near(rbGain, row[9], 6e-5)) then
			bad += 1
			first = if first == "" then string.format("%s : %.4f / %.4f / %.4f / %.3f / %.4f pour %.4f / %.4f / %.4f / %.3f / %.4f", label, rGain, rLoss, wGain, mGain, rbGain, row[5], row[6], row[7], row[8], row[9]) else first
		end
		-- La demande de Cantin, sans aucun nombre de l'étude : rareté, poids et mutations en VRAIE hausse, rien en baisse.
		local mutationUp = (mGain > EPS or percentOf(ma, "None") <= EPS) and rbGain > EPS and mGain >= -EPS
		if not (rGain > 1e-6 and rLoss <= EPS and wGain > 1e-6 and wLoss <= EPS and mutationUp) then
			flat += 1
			first = if first == "" then label .. " : pas de vraie hausse" else first
		end
	end
	local distinct = 0
	for _ in seen do
		distinct += 1
	end
	check(rows == 420 and distinct == 420, `{distinct} situations distinctes (4 situations de départ × 21 colis des 6 zones × 0/4 à 4/4)`)
	check(bad == 0, `420 situations : gain de rareté, de poids, d'objets mutés et de Rainbow du ×3 Luck = étude : {bad} écart(s) {first}`)
	check(flat == 0, `420 situations : un joueur ×3 Luck a de meilleures chances que le même sans (rareté, poids, mutations en vraie hausse, aucune baisse) : {flat} défaut(s) {first}`)
end

---------------------------------------------------------------- 6. le VRAI tirage du serveur = la vue
print("  6. tirage du serveur (StoreHeistService) contre la vue")
local chunk = table.concat({
	grab(HEIST, "(local function drawRarity%(.-\nend\n)"),
	grab(HEIST, "(local function drawItem%(.-\nend\n)"), grab(HEIST, "(local function drawMutation%(.-\nend\n)"),
	grab(HEIST, "(local function drawItemNear%(.-\nend\n)"),
	grab(HEIST, "(local function itemRarityWeights%(.-\nend\n)"), grab(HEIST, "(local function drawItemRarity%(.-\nend\n)"),
	grab(HEIST, "(local function drawItemIn%(.-\nend\n)"), grab(HEIST, "(local function drawShelfContent%(.-\nend\n)"),
}, "\n") .. "\nreturn drawRarity, drawShelfContent"
local fn = assert(loadstring(chunk, "StoreHeistService (extrait)"))
math.randomseed(20261218)
local random = { NextNumber = function() return math.random() end, NextInteger = function(_, a, b) return math.random(a, b) end }
local ATTRS = { PaidRandomItems = "allowed" }
local player = playerWith(ATTRS)
setfenv(fn, setmetatable({
	Items = Items, Rarities = Rarities, ShelfBoxes = ShelfBoxes, ShelfOpen = ShelfOpen, Zones = Zones, OpenLuck = OpenLuck,
	random = random, warnOnce = function() end, Mutations = Mutations, ItemWeight = ItemWeight,
	Workspace = FAKES.workspace,
}, { __index = _G }))
local drawRarity, drawShelfContent = fn()
-- Composition écrite dans startReveal.
check(inReveal("local p3Rule: any = StoreHeistService.LuckP3()") ~= nil and inReveal("\t\tp3Parts = OpenLuck.P3Parts(player)\n\t\tluck = p3Rule.Boosts(p3Parts)") ~= nil, "startReveal : chance de l'ouverture = somme des ×N lus par OpenLuck.P3Parts quand l'interrupteur est allumé")
check(inReveal("\telseif p3Rule ~= nil and not luckForced then") ~= nil, "startReveal : tirage P3 sauf chance imposée par le tuto")
check(inReveal("local x = p3Rule.Lucks(if picked ~= nil then picked.Base else luck, if picked ~= nil then picked.Hits else 0)") ~= nil, "startReveal : Luck = (somme d'avant le crochetage − 1) + coefficients(réussites de la série, 0 sans série)")
check(inReveal("drawShelfContent(box.Rarity, store.Zone, luck, nil, nil, nil, nil, player, nil, { Rule = p3Rule, Rarity = x.Rarity, Mutation = x.Mutation, MutationFloor = x.MutationFloor })") ~= nil, "startReveal : rareté et mutation tirées avec les Luck de rareté et de mutation (et le plancher des mutations)")
check(inReveal("local weight = rollWeight(p3Rule.WeightLuck(x.Weight))") ~= nil, "startReveal : poids tiré avec la Luck de poids")
check(string.find(HEIST, "odds = OpenLuck.ShelfOdds(odds, Rarities.List, serverLuck)", 1, true) ~= nil, "drawRarity : rayons par OpenLuck.ShelfOdds")
-- Méga tirage d'un admin : additif (un ×N de plus dans la somme), posé après la lecture des bonus, jamais multiplié sous P3.
do
	local megaAt = inReveal("pcall(StoreHeistService.AdminLuckBoost :: any, player)")
	local addAt = inReveal("\t\t\tif p3Parts ~= nil then\n\t\t\t\t-- Luck P3 additive (Cantin : « tous les boosts administrateurs additifs ») : un ×N de plus dans la somme.\n\t\t\t\tp3Parts.Mega = boost\n\t\t\t\tluck = p3Rule.Boosts(p3Parts)\n\t\t\telse\n\t\t\t\tluck *= boost\n\t\t\tend")
	check(megaAt ~= nil and addAt ~= nil and addAt > megaAt and megaAt > (inReveal("p3Parts = OpenLuck.P3Parts(player)") or math.huge), "startReveal : méga tirage d'un admin ajouté à la somme (additif), multiplié seulement quand P3 est coupé")
	check(ChanceDetails.P3Sum({ Dose = 3, Server = 8, Mega = 10 }) == 21 and ChanceDetails.P3Sum({ Mega = 10 }) == 10, "vue : méga tirage ×10 additif (×3 + ×8 + ×10 = ×21 ; seul : ×10)")
end
-- La série de crochetage part de la somme et le tirage reprend cette base : un bonus qui finit ou change PENDANT la série ne
-- change plus cette ouverture (lue une fois, avant l'attente).
do
	local readAt, waitAt, drawAt = inReveal("p3Parts = OpenLuck.P3Parts(player)"), inReveal("picked = StoreHeistService.Pick.Wait(waiting)"), inReveal("local x = p3Rule.Lucks(if picked ~= nil then picked.Base")
	check(readAt ~= nil and waitAt ~= nil and drawAt ~= nil and readAt < waitAt and waitAt < drawAt and inReveal("Pick = { Id = waitingId, Base = luck, Luck = luck },") ~= nil, "startReveal : somme lue une fois avant la série ; le tirage d'après la série prend cette base (Server Luck changée pendant l'ouverture : sans effet sur elle)")
	local after = string.sub(revealBody, waitAt)
	check(string.find(after, "P3Parts", 1, true) == nil and string.find(after, "ServerLuckFor", 1, true) == nil and string.find(after, "GetAttribute(\"ServerLuck\")", 1, true) == nil, "startReveal : aucun bonus relu après la série")
end

-- OpenLuck.P3Parts lit les mêmes bonus que la vue (PartsOf) : joué sur un faux joueur.
local function sumOf(someone)
	return LuckP3.Boosts(OpenLuck.P3Parts(someone))
end
local function viewSumOf(someone)
	return ChanceDetails.P3Sum(ChanceDetails.PartsOf(someone))
end
do
	local attrs = { PaidRandomItems = "allowed", PersonalLuck = 3, PersonalLuckEndsAt = 5000, PassDoubleLuck = true, GiftLuck = 2, GiftLuckEndsAt = 5000, Skill_BoxLuck = 5 }
	local someone = playerWith(attrs)
	ATTR.ServerLuck = 8
	check(sumOf(someone) == 13 and viewSumOf(someone) == 13, "tirage et vue : dose ×3 + gamepass ×2 + Server ×8 = ×13 (un ancien cadeau du groupe ×2 en cours et la tuile au niveau 5 n'y ajoutent rien)")
	ATTR.LiveEventOwnShelfLuck, ATTR.LiveEventShelfLuck = 3, 3
	check(sumOf(someone) == 16 and viewSumOf(someone) == 16, "avec Luck Rush ×3 : ×16")
	ATTR.AdminAbuseShelfLuck, ATTR.LiveEventShelfLuck = 2, 6 -- EventService publie événement × admin dans LiveEventShelfLuck
	check(sumOf(someone) == 18 and viewSumOf(someone) == 18, "Luck Rush ×3 et boost d'admin ×2 ensemble : +3 +2 (×18), jamais ×6")
	ATTR.LiveEventOwnShelfLuck, ATTR.LiveEventShelfLuck = nil, 2
	check(sumOf(someone) == 15 and viewSumOf(someone) == 15, "boost d'admin ×2 seul sur un joueur à ×13 : ×15")
	attrs.AdminMegaLuck = 100
	local parts = ChanceDetails.PartsOf(someone)
	check(parts.Mega == 100 and ChanceDetails.P3Sum(parts) == 115 and near(ChanceDetails.P3Lucks(parts).Rarity, 114.6, 1e-9), "vue : méga tirage ×100 posé sur le joueur : ×115, Luck utile 114,6 à 0/4")
	attrs.AdminMegaLuck = nil
	ATTR.AdminAbuseShelfLuck, ATTR.LiveEventShelfLuck = nil, nil
	attrs.PaidRandomItems = "restricted"
	check(sumOf(someone) == 3 and viewSumOf(someone) == 3, "compte restreint : ni gamepass ni Server Luck (la dose seule : ×3)")
	ATTR.ServerLuck = nil
	check(OpenLuck.OwnShelfLuckAttribute == LiveEvents.OwnShelfLuckAttribute and string.find(SOURCES["server/Services/EventService.luau"], "local ownLuck = (if running then running.Format.Effects.ShelfLuck else nil) or 1\n\tWorkspace:SetAttribute(LiveEvents.OwnShelfLuckAttribute, if ownLuck ~= 1 then ownLuck else nil)", 1, true) ~= nil, "EventService publie la chance de l'événement seul (sans la surcouche de l'admin) sous le nom lu par OpenLuck.P3Event")
	check(LiveEvents.ById.LuckRush.Effects.ShelfLuck == 3, "Luck Rush : ×3")
end

local N = TIRAGES or 200000
local function drawCase(label, zone, box, parts, picks)
	ATTR.ServerLuck = parts.Server
	local lucks = LuckP3.Lucks(LuckP3.Boosts(parts), picks)
	local p3 = { Rule = LuckP3, Rarity = lucks.Rarity, Mutation = lucks.Mutation, MutationFloor = lucks.MutationFloor }
	local rarities, effects, heavy = {}, {}, 0
	for _ = 1, N do
		local content = drawShelfContent(box, zone, 1, nil, nil, nil, nil, player, nil, p3)
		rarities[content.Rarity] = (rarities[content.Rarity] or 0) + 1
		local effect = if content.Mutation then content.Mutation.Effect else "None"
		effects[effect] = (effects[effect] or 0) + 1
		if ItemWeight.Roll(random, LuckP3.WeightLuck(lucks.Weight)) >= 250 then
			heavy += 1
		end
	end
	local view = partsWith(parts, picks)
	local worst = 0
	for _, line in ChanceDetails.Box(zone, box, view).Rarities do
		worst = math.max(worst, math.abs(100 * (rarities[line.Id] or 0) / N - line.Percent))
	end
	frequence(worst < 0.45, string.format("%s : raretés tirées = vue (écart max %.3f point sur %d tirages)", label, worst, N))
	worst = 0
	for _, line in ChanceDetails.Mutations(view) do
		worst = math.max(worst, math.abs(100 * (effects[line.Id] or 0) / N - line.Percent))
	end
	frequence(worst < 0.45, string.format("%s : mutations tirées = vue (écart max %.3f point)", label, worst))
	local wantHeavy = 100 - percentOf(ChanceDetails.Weights(view), "Normal")
	frequence(math.abs(100 * heavy / N - wantHeavy) < 0.35, string.format("%s : poids tirés de 250 kg et plus %.3f %% = vue %.3f %%", label, 100 * heavy / N, wantHeavy))
	ATTR.ServerLuck = nil
end
drawCase("zone 3, colis Peu commun, sans bonus, 0/4", 3, "Uncommon", {}, 0)
drawCase("zone 3, colis Rare, ×3 Luck, 4/4", 3, "Rare", { Dose = 3 }, 4)
drawCase("zone 6, colis Légendaire, Server ×8, 2/4", 6, "Legendary", { Server = 8 }, 2)
drawCase("zone 1, colis Commun, cumul ×13, 4/4", 1, "Common", { Pass = 2, Dose = 3, Server = 8 }, 4)
drawCase("zone 2, colis Commun, gamepass ×2, 0/4", 2, "Common", { Pass = 2 }, 0)
-- Rayons : drawRarity tire selon la vue (ShelfStock) sous Server ×8, zone 6 et zone 2.
for _, zone in { 6, 2 } do
	ATTR.ServerLuck = 8
	local counts = {}
	for _ = 1, N do
		local r = drawRarity(zone)
		counts[r] = (counts[r] or 0) + 1
	end
	local worst = 0
	for _, line in ChanceDetails.ShelfStock(zone, 8) do
		worst = math.max(worst, math.abs(100 * (counts[line.Id] or 0) / N - line.Percent))
	end
	frequence(worst < 0.45 and (counts[zoneBoxes(zone)[1]] or 0) > 0, string.format("rayon zone %d Server ×8 : colis tirés = vue (écart max %.3f point), la plus basse reste en rayon", zone, worst))
	ATTR.ServerLuck = nil
end

---------------------------------------------------------------- 7. sans crochetage débloqué = 0/4, exactement
print("  7. sans crochetage débloqué = 0/4 exactement ; compteur +1 par réussite")
do
	local cases, bad = 0, 0
	local function same(a, b)
		if #a ~= #b then
			return false
		end
		for i, line in a do
			if b[i].Id ~= line.Id or b[i].Percent ~= line.Percent then
				return false
			end
		end
		return true
	end
	for name, base in BOOSTS do
		local none, zero = table.clone(base), partsWith(base, 0) -- Picks absent (aucune série : pas la compétence) contre 0/4
		local ln, lz = ChanceDetails.P3Lucks(none), ChanceDetails.P3Lucks(zero)
		cases += 1
		if not (ln.Rarity == lz.Rarity and ln.Weight == lz.Weight and ln.Mutation == lz.Mutation and ln.MutationFloor == lz.MutationFloor and same(ChanceDetails.Mutations(none), ChanceDetails.Mutations(zero)) and same(ChanceDetails.Weights(none), ChanceDetails.Weights(zero))) then
			bad += 1
		end
		for zone = 1, 6 do
			for _, box in zoneBoxes(zone) do
				local a, b = ChanceDetails.Box(zone, box, none), ChanceDetails.Box(zone, box, zero)
				cases += 1
				if not (same(a.Rarities, b.Rarities) and same(a.Items, b.Items)) then
					bad += 1
				end
			end
		end
	end
	check(cases == 14 * 22 and bad == 0, `sans la compétence (aucune série) = 0/4, à l'octet : rareté et objets de chaque colis des 6 zones, poids, mutations, 14 cumuls de bonus : {cases} comparaisons, {bad} écart(s)`)
	-- Le serveur : sans série (`picked` nil), startReveal passe 0 réussite ; LuckP3.Lucks(S, 0) = LuckP3.Lucks(S, nil).
	local a, b = LuckP3.Lucks(13, 0), LuckP3.Lucks(13, nil)
	check(a.Rarity == b.Rarity and a.Weight == b.Weight and a.Mutation == b.Mutation and a.MutationFloor == b.MutationFloor, "serveur : Lucks(S, 0) = Lucks(S, aucune série)")
	check(string.find(SOURCES["server/Services/StoreHeistService.luau"], "if not imposed and not luckForced and StoreHeistService.Pick.On() and StoreHeistService.Pick.Allowed(player) then", 1, true) ~= nil, "serveur : pas de série sans la compétence (Pick.Allowed), donc `picked` nil et 0 réussite")
	-- PartsOf d'un joueur sans la tuile : pas de Lockpick, et la vue d'achat ne pose aucun Picks.
	local someone = playerWith({ PaidRandomItems = "allowed" })
	local parts = ChanceDetails.PartsOf(someone)
	local view = ChanceDetails.ForOffer("Luck3", parts, 3, 4)
	check(parts.Lockpick == nil and view.Picks == nil and view.PickSteps == nil, "vue d'achat d'un joueur sans la compétence : aucun résultat de crochetage (4/4 demandé ignoré)")
	local zero = ChanceDetails.ForOffer("Luck3", { Lockpick = true }, 3, 0)
	local okSame = #view.Boxes == #zero.Boxes
	for i, box in view.Boxes do
		for j, row in box.Rarities do
			okSame = okSame and zero.Boxes[i].Rarities[j].Now == row.Now and zero.Boxes[i].Rarities[j].After == row.After
		end
	end
	check(okSame, "vue d'achat ×3 Luck : sans la compétence = onglet 0/4, colonnes Now et After identiques")
end
-- Compteur du crochetage : +1 par réussite (4/4 = +4), mêmes tests, mêmes textes ; une config de banc n'est pas touchée.
do
	local LockConfig = loadNode(cfg.Lockpick)
	check(LockConfig.OnOpen.P3.LuckStep == 1 and LockConfig.OnOpen.P3.LuckMax == 4 and LockConfig.OnOpen.LuckStep == 1.5 and LockConfig.OnOpen.LuckMax == 6, "Config/Lockpick.OnOpen : P3 = +1 par réussite, +4 au plus ; valeurs publiées gardées (1,5 et 6)")
	check(Lockpick.OpenBonus(0) == 0 and Lockpick.OpenBonus(1) == 1 and Lockpick.OpenBonus(2) == 2 and Lockpick.OpenBonus(3) == 3 and Lockpick.OpenBonus(4) == 4 and Lockpick.OpenBonus(9) == 4, "crochetage : +1, +2, +3, +4 (plafonné à la série)")
	check(Lockpick.OpenBonus(2, LockConfig.OnOpen) == 2 and Lockpick.OpenSteps(LockConfig.OnOpen) == 4, "la config du jeu passée telle quelle (LockpickSkin) suit la même règle")
	check(Lockpick.OpenLuck(1, 4) == 5 and Lockpick.OpenLuck(1, 0) == 1 and Lockpick.OpenLuck(13, 2) == 15 and Lockpick.OpenLuck(16, 4) == 20, "compteur : ×1 → ×5 à 4/4 sans bonus ; ×13 → ×15 à 2/4 ; ×16 → ×20")
	check(Lockpick.OpenText(1) == "+1 LUCK" and Lockpick.OpenText(3) == "+3 LUCK" and Lockpick.OpenText(4) == "+4 LUCK MAX!" and Lockpick.OpenText(0) == "", "textes de la roue : « +1 LUCK » … « +4 LUCK MAX! »")
	check(Lockpick.OpenBonus(2, { LuckStep = 1.5, LuckMax = 6 }) == 3 and Lockpick.OpenSteps({ LuckStep = 2, LuckMax = 6 }) == 3, "une config donnée par un banc n'est jamais remplacée")
	check(string.find(HEIST, "local okLuck, luck = pcall(StoreHeistService.Pick.Rule.OpenLuck, pick.Base, hits)", 1, true) ~= nil, "serveur : luck finale montrée = Lockpick.OpenLuck(base, réussites)")
end

---------------------------------------------------------------- 8. expirations, changements de Server Luck, achats cumulés (états du joueur)
print("  8. expirations des boosts, changements de Server Luck, anciennes sauvegardes")
local function lucksOf(someone, picks)
	local parts = ChanceDetails.PartsOf(someone)
	parts.Picks = picks
	return ChanceDetails.P3Lucks(parts)
end
local function sameLucks(a, b)
	return a.Rarity == b.Rarity and a.Weight == b.Weight and a.Mutation == b.Mutation and a.MutationFloor == b.MutationFloor
end
do
	-- Dose ×3 de 30 min : active jusqu'à sa fin (heure du serveur), puis la chance retombe EXACTEMENT à celle du même joueur sans dose.
	local never = playerWith({ PaidRandomItems = "allowed", PassDoubleLuck = true })
	local attrs = { PaidRandomItems = "allowed", PassDoubleLuck = true, PersonalLuck = 3, PersonalLuckEndsAt = 2800 }
	local dosed = playerWith(attrs)
	ATTR.ServerLuck = 8
	NOW = 1000
	check(sumOf(dosed) == 13 and sumOf(never) == 10, "dose en cours : ×13 ; le même joueur sans dose : ×10")
	NOW = 2799.9
	check(sumOf(dosed) == 13 and viewSumOf(dosed) == 13, "une seconde avant la fin de la dose : toujours ×13")
	NOW = 2800
	check(sumOf(dosed) == 10 and viewSumOf(dosed) == 10 and sameLucks(lucksOf(dosed, 2), lucksOf(never, 2)), "à la fin de la dose (attributs encore posés) : ×10, Luck de rareté, de poids et de mutation exactement celles du joueur sans dose")
	NOW = 9999
	check(sumOf(dosed) == 10, "longtemps après : ×10")
	-- Rachat pendant la dose : la fin recule (MonetizationService), le ×N ne s'empile pas (une seule dose : +3).
	attrs.PersonalLuckEndsAt = 20000
	check(sumOf(dosed) == 13, "dose prolongée par un rachat : toujours +3 (×13), jamais +6")
	NOW = 1000
	-- Server Luck qui finit : attribut retiré → la chance retombe exactement.
	local plain = playerWith({ PaidRandomItems = "allowed" })
	check(sumOf(plain) == 8 and near(lucksOf(plain, 4).Rarity, 8, 1e-12), "Server ×8 en cours sur un joueur sans rien : ×8")
	ATTR.ServerLuck = nil
	check(sumOf(plain) == 1 and viewSumOf(plain) == 1 and sameLucks(lucksOf(plain, 4), LuckP3.Lucks(1, 4)) and lucksOf(plain, 0).MutationFloor == nil, "Server Luck finie : ×1, exactement le joueur gratuit (mutations sans bonus comprises)")
	-- File de Server Luck qui change de facteur (×8 fini, un ×2 en attente prend le relais ; puis un ×4 acheté passe devant).
	local fresh2, fresh4 = nil, nil
	ATTR.ServerLuck = 2
	fresh2 = lucksOf(dosed, 3)
	ATTR.ServerLuck = 4
	fresh4 = lucksOf(dosed, 3)
	ATTR.ServerLuck = 8
	local at8 = lucksOf(dosed, 3)
	ATTR.ServerLuck = 2
	check(sumOf(dosed) == 7 and sameLucks(lucksOf(dosed, 3), fresh2) and at8.Rarity - fresh2.Rarity == 6, "file de Server Luck : ×8 → ×2 : la somme passe de ×13 à ×7, exactement l'état d'un ×2 seul (6 de moins)")
	ATTR.ServerLuck = 4
	check(sumOf(dosed) == 9 and sameLucks(lucksOf(dosed, 3), fresh4), "file de Server Luck : ×2 → ×4 : ×9, exactement l'état d'un ×4")
	-- Entre deux ouvertures : chaque ouverture lit l'état du moment (aucune mémoire).
	ATTR.ServerLuck = 8
	local first = sumOf(dosed)
	ATTR.ServerLuck = nil
	local second = sumOf(dosed)
	ATTR.ServerLuck = 8
	check(first == 13 and second == 5 and sumOf(dosed) == 13, "entre deux ouvertures : ×13, puis ×5 sans Server Luck, puis ×13 de nouveau")
	-- Rayons : sans Server Luck, les prochains colis mis en rayon reviennent à ZoneOdds ; les deux lisent le même attribut.
	ATTR.ServerLuck = nil
	check(ChanceDetails.ServerLuckNow() == nil and near(percentOf(ChanceDetails.ShelfStock(3, ChanceDetails.ServerLuckNow()), "Common"), ShelfBoxes.ZoneOdds[3].Common, 1e-9), "Server Luck finie : rayons de nouveau à ZoneOdds")
	-- Luck Rush et boost d'admin qui finissent : attributs retirés → la somme retombe exactement.
	ATTR.LiveEventOwnShelfLuck, ATTR.AdminAbuseShelfLuck = 3, 2
	check(sumOf(plain) == 5, "Luck Rush ×3 + admin ×2 sur un joueur sans rien : ×5")
	ATTR.LiveEventOwnShelfLuck = nil
	check(sumOf(plain) == 2, "Luck Rush fini : ×2 (admin seul)")
	ATTR.AdminAbuseShelfLuck = nil
	check(sumOf(plain) == 1, "boost d'admin fini : ×1")
end
-- Anciennes sauvegardes.
do
	-- (a) profil avec un reste de l'ancien ×2 du cadeau du groupe : chargé sans erreur, reste remis à 0, aucun attribut posé.
	local data = { GroupGift = true, GroupGiftLuckLeft = 900 }
	local ok, set, running = pcall(giftLoad, data, true, true)
	check(ok and data.GroupGiftLuckLeft == 0 and set.GiftLuck == nil and set.GiftLuckEndsAt == nil and running == nil and data.GroupGift == true, "ancienne sauvegarde avec GroupGiftLuckLeft = 900 : chargée sans erreur, reste purgé, aucun attribut GiftLuck, cadeau toujours noté pris")
	-- (b) profil sans le champ, ou champ illisible : rien, sans erreur.
	for label, value in { ["sans champ"] = "absent", ["NaN"] = 0 / 0, ["négatif"] = -5, ["texte"] = "x" } do
		local old = { GroupGift = false, GroupGiftLuckLeft = if value == "absent" then nil else value }
		local okOld, setOld, runningOld = pcall(giftLoad, old, true, true)
		check(okOld and old.GroupGiftLuckLeft == 0 and setOld.GiftLuck == nil and runningOld == nil and old.GroupGift == false, `ancienne sauvegarde ({label}) : chargée sans erreur, aucune chance du cadeau`)
	end
	-- (c) même si des attributs GiftLuck traînaient sur un joueur (serveur d'avant), le tirage et la vue ne les comptent pas.
	local ghost = playerWith({ PaidRandomItems = "allowed", GiftLuck = 2, GiftLuckEndsAt = 99999 })
	check(sumOf(ghost) == 1 and viewSumOf(ghost) == 1 and lucksOf(ghost, 4).Rarity == 1 and ChanceDetails.CrateLuck(ChanceDetails.PartsOf(ghost)) == 1 and OpenLuck.WheelLuck(ghost) == 1, "aucune chance fantôme : un ancien ×2 du cadeau du groupe ne compte ni pour les colis, ni pour la caisse, ni pour la roue")
	check(string.find(SOURCES["shared/OpenLuck.luau"], "Gift", 1, true) ~= nil and string.find(grab(SOURCES["shared/OpenLuck.luau"], "(function OpenLuck%.P3Parts%(.-\nend\n)"), "Gift", 1, true) == nil, "OpenLuck.P3Parts ne lit pas le cadeau du groupe")
	-- (d) ancienne dose en cours rendue par la sauvegarde (attributs PersonalLuck reposés au chargement) : +3, additionnée.
	local oldDose = playerWith({ PaidRandomItems = "allowed", PersonalLuck = 3, PersonalLuckEndsAt = 1600, PassDoubleLuck = true })
	check(sumOf(oldDose) == 5 and near(lucksOf(oldDose, 4).Rarity, 5, 1e-12), "ancienne dose en cours + gamepass : ×5 (plus ×6), Luck utile 5 à 4/4")
	-- (e) dose d'un autre facteur gardée dans une vieille sauvegarde, ou attribut abîmé : comptée telle quelle si lisible, sinon rien.
	check(sumOf(playerWith({ PersonalLuck = "3", PersonalLuckEndsAt = 5000 })) == 1 and sumOf(playerWith({ PersonalLuck = 3 })) == 1 and sumOf(playerWith({ PersonalLuck = 0 / 0, PersonalLuckEndsAt = 5000 })) == 1 and sumOf(playerWith({})) == 1, "attributs de dose absents ou illisibles (texte, sans fin, NaN) : ×1, sans erreur")
	-- (f) le cadeau donne l'objet seul : le reste n'est purgé que là (l'ancien cadeau ×2 n'est plus donné nulle part).
	check(Rewards.GroupGiftItemOn == true, "le cadeau du groupe donne l'objet (Rewards.GroupGiftItemOn)")
	-- Relecture profonde : la purge joue aussi quand le cadeau ne donne pas l'objet (GroupGiftItem coupé), et le CLAIM ne
	-- donne alors plus de chance : jamais de Luck par le cadeau sous la Luck additive.
	local kept = { GroupGift = true, GroupGiftLuckLeft = 900 }
	local setKept, runningKept = giftLoad(kept, false, true)
	check(setKept.GiftLuck == nil and setKept.GiftLuckEndsAt == nil and runningKept == nil and kept.GroupGiftLuckLeft == 0, "GroupGiftItem coupé avec la règle allumée : le reste du ×2 est purgé aussi")
	local GIFT_SRC = SOURCES["server/Services/GroupGiftService.luau"]
	local claimAt = string.find(GIFT_SRC, "\tfresh.GroupGift = true\n\tif LiveFeatures.On(\"LuckP3\") then\n", 1, true)
	local doneAt = string.find(GIFT_SRC, "\t\t(fresh :: any).GroupGiftLuckLeft = 0\n\t\tpublishClaimed(player, fresh)\n\t\tnotify(player, CLAIM.Hints.Done, \"Success\")", 1, true)
	local startAt = string.find(GIFT_SRC, "\tstartLuck(player, CLAIM.Seconds)", 1, true)
	local returnAt = string.find(GIFT_SRC, "sans chance (Luck additive)`)\n\t\treturn\n\tend\n", 1, true)
	check(claimAt ~= nil and doneAt ~= nil and returnAt ~= nil and startAt ~= nil and claimAt < doneAt and doneAt < returnAt and returnAt < startAt and Rewards.GroupGift.Claim.Hints.Done == "Gift claimed. Thanks for joining!", "CLAIM sans objet avec la règle allumée : cadeau noté pris, aucune chance lancée, message sans « ×2 Luck »")
	-- Les achats et les autres récompenses ne sont pas touchés : la purge n'écrit que GroupGiftLuckLeft.
	local full = { GroupGift = true, GroupGiftLuckLeft = 900, Cash = 5, Items = { a = 1 }, Purchases = { p = true }, Boosts = { PersonalLuckEndsAt = 123 } }
	giftLoad(full, true, true)
	check(full.Cash == 5 and full.Items.a == 1 and full.Purchases.p == true and full.Boosts.PersonalLuckEndsAt == 123 and full.GroupGift == true, "purge : seul GroupGiftLuckLeft change dans le profil (achats, dose, objets, argent intacts)")
end

---------------------------------------------------------------- 9. vue d'achat, cote, caisse, roue, textes
print("  9. vue d'achat, cote « 1 IN N », caisse exclusive, roue, textes commerciaux")
for _, key in { "Luck3", "ServerLuck2", "ServerLuck8", "DoubleLuck" } do
	local view = ChanceDetails.ForOffer(key, { Lockpick = true, PassBuy = 2 }, 3, 2)
	if ChanceDetails.OfferKind(key) == nil then
		check(key == "DoubleLuck" and not ChanceDetails.ConformOn(), `{key} : pas de vue seulement si OddsConform est coupé`)
		continue
	end
	local okRows = view ~= nil and view.Mutations ~= nil and view.Weights ~= nil and #view.Mutations == 8 and #view.Weights == 5
	local up = okRows
	if okRows then
		up = lineOf(view.Mutations, "Rainbow").After > lineOf(view.Mutations, "Rainbow").Now and lineOf(view.Weights, "Normal").After < lineOf(view.Weights, "Normal").Now
	end
	check(okRows and up, `vue d'achat {key} : mutations et poids, Now et After (After meilleur : Rainbow monte, poids normal baisse)`)
	if okRows then
		local sumNow, sumAfter = 0, 0
		for _, row in view.Mutations do
			sumNow += row.Now
			sumAfter += row.After
		end
		check(near(sumNow, 100, 1e-9) and near(sumAfter, 100, 1e-9), `vue d'achat {key} : mutations, somme 100 % par colonne`)
		check(view.Picks == 2 and view.PickSteps == 4, `vue d'achat {key} : résultat du crochetage choisi (2/4)`)
	end
end
-- Sommes des colonnes de la vue (« Luck bonuses add up: ×N now → ×M after ») : les vraies sommes du tirage.
do
	local function sums(key, now)
		local view = ChanceDetails.ForOffer(key, now, 3, 0)
		return view.Sums.Now, view.Sums.After, view.Sums.Active
	end
	local a, b = sums("Luck3", {})
	check(a == 1 and b == 3, "vue ×3 Luck, joueur sans rien : ×1 → ×3")
	a, b = sums("Luck3", { Pass = 2, Server = 8 })
	check(a == 10 and b == 13, "vue ×3 Luck, joueur gamepass + Server ×8 : ×10 → ×13 (pas « 1x → 3x »)")
	a, b = sums("Luck3", { Dose = 3, Pass = 2 })
	check(a == 5 and b == 5, "vue ×3 Luck, dose déjà en cours : ×5 → ×5 (un rachat prolonge, n'ajoute pas)")
	a, b = sums("DoubleLuck", { Dose = 3, Pass = 1, PassNow = 1, PassBuy = 2 })
	check(a == 3 and b == 5, "vue gamepass ×2, joueur sous dose : ×3 → ×5")
	a, b = sums("DoubleLuck", { Pass = 2, PassNow = 2, PassBuy = 2 })
	check(a == 2 and b == 2, "vue gamepass ×2 déjà possédé : ×2 → ×2")
	a, b = sums("DoubleLuck", { Pass = 1, PassNow = 1, PassBuy = 1, Dose = 3 })
	check(a == 3 and b == 3, "vue gamepass ×2, compte restreint : rien ne change (×3 → ×3)")
	a, b = sums("ServerLuck8", { Dose = 3 })
	check(a == 3 and b == 11, "vue Server ×8, joueur sous dose : ×3 → ×11")
	ATTR.ServerLuck = 8
	local c
	a, b, c = sums("ServerLuck2", { Dose = 3, Server = 8 })
	check(a == 11 and b == 11 and c == 5 and ChanceDetails.ForOffer("ServerLuck2", { Server = 8 }, 3).Queue ~= "Active", "vue Server ×2 pendant un ×8 : ×11 maintenant et juste après (le ×8 tourne), ×5 quand le ×2 sera actif")
	ATTR.ServerLuck = nil
	local VIEW = SOURCES["client/Controllers/RobuxShop/ChanceView.luau"]
	check(string.find(VIEW, 'Sums = "Luck bonuses add up: ×%s now → ×%s after",', 1, true) ~= nil and string.find(VIEW, "local sums = offer.Sums", 1, true) ~= nil and string.find(VIEW, "string.format(TEXT.Sums, x(sums.Now), x(sums.After))", 1, true) ~= nil, "ChanceView : ligne « Luck bonuses add up » écrite avec les sommes de la vue")
	local SHOP = SOURCES["client/Controllers/RobuxShopController.luau"]
	check(string.find(SHOP, "local now = details.P3Sum(parts)\n\t\t\tparts.Dose = gain\n\t\t\tlocal after = details.P3Sum(parts)", 1, true) ~= nil and string.find(SHOP, 'setText(frame, "GainFrom", `{from}x`)', 1, true) ~= nil, "carte ×3 Luck : « Nx → Mx » = la vraie somme avant → après (ChanceDetails.P3Sum)")
end
-- Vue ×3 Luck à 4/4 = les littéraux de l'étude (colis Rare de la zone 3 : 66,7951 → 77,6995 % de Rare ; tableau 4.9).
do
	local view = ChanceDetails.ForOffer("Luck3", { Lockpick = true }, 3, 4)
	local row = nil
	for _, box in view.Boxes do
		if box.Box == "Rare" then
			row = lineOf(box.Rarities, "Rare")
		end
	end
	check(row ~= nil and near(row.Now, 66.7951, 6e-5) and near(row.After, 77.6995, 6e-5), "vue ×3 Luck, 4/4, colis Rare zone 3 : Now 66,7951 %, After 77,6995 %")
	local shelf = ChanceDetails.ForOffer("ServerLuck8", {}, 3).Shelf
	local common = lineOf(shelf, "Common")
	check(common ~= nil and near(common.Now, 33, 1e-9) and near(common.After, 3.81, 6e-3) and common.After > 0, "vue Server ×8, rayon zone 3 : Commun 33 % → 3,81 % (jamais vidé)")
end
-- Cote : chance exacte au tirage de référence (4/4 sans bonus). Snow Globe, Peu commun de la zone 3, sans mutation ni taille :
-- un colis au hasard du rayon (S-objets.csv : 13,8157 %) × poids sous 250 kg (100 − 6,394) × aucune mutation (85,8).
do
	local globe = nil
	for _, item in Items.ByZone[3].Uncommon do
		if item.DisplayName == "Snow Globe" then
			globe = item
		end
	end
	local chance = globe and ItemOdds.Chance(globe.Id, nil)
	local want = 0.138157 * (1 - 0.06394) * 0.858
	check(chance ~= nil and math.abs(chance / want - 1) < 3e-5, string.format("cote de Snow Globe sans mutation : %.6f pour %.6f", chance or -1, want))
	local rainbow = globe and ItemOdds.Chance(globe.Id, { Effect = "Rainbow" })
	check(rainbow ~= nil and math.abs(rainbow / (0.138157 * (1 - 0.06394) * 0.002) - 1) < 3e-5, "cote de Snow Globe Rainbow : chance naturelle 0,2 % à la référence")
end
-- Caisse exclusive : la somme des bonus du joueur (dose + gamepass + Server Luck ; ni événement, ni admin, ni crochetage).
-- Poids des cases : attentes calculées à la main (Épique 60, Légendaire 25, Mythique 10, Secret 4, Divin 1 ; 30/30/25/10/4/1 à
-- ×1 ; 10/10/50/20/8/2 à ×2 ; 0/0/62,5/25/10/2,5 à ×2,5 ; au-delà la règle continue sur la rareté suivante, sans saturation).
do
	local function crate(luck)
		local w, total = ChanceDetails.CrateWeights(luck), 0
		for _, x in w do
			total += x
		end
		local out = {}
		for i, x in w do
			out[i] = 100 * x / total
		end
		return out, total
	end
	local CRATE = {
		{ 1, { 30, 30, 25, 10, 4, 1 } }, { 2, { 10, 10, 50, 20, 8, 2 } }, { 2.5, { 0, 0, 62.5, 25, 10, 2.5 } },
		{ 3, { 0, 0, 55, 30, 12, 3 } }, { 5, { 0, 0, 25, 50, 20, 5 } }, { 8, { 0, 0, 0, 60, 32, 8 } }, { 13, { 0, 0, 0, 35, 52, 13 } }, { 16, { 0, 0, 0, 20, 64, 16 } },
		{ 24, { 0, 0, 0, 0, 76, 24 } }, { 100, { 0, 0, 0, 0, 0, 100 } },
	}
	-- L-985 (Cantin 22/12) : ExclusiveCrateFive allumé, 5 cases (60 / 25 / 10 / 4 / 1), calculées à la main par la même règle.
	local FIVE = Features.ExclusiveCrateFive == true
	if FIVE then
		CRATE = {
			{ 1, { 60, 25, 10, 4, 1 } }, { 2, { 20, 50, 20, 8, 2 } }, { 2.5, { 0, 62.5, 25, 10, 2.5 } },
			{ 3, { 0, 55, 30, 12, 3 } }, { 5, { 0, 25, 50, 20, 5 } }, { 8, { 0, 0, 60, 32, 8 } }, { 13, { 0, 0, 35, 52, 13 } }, { 16, { 0, 0, 20, 64, 16 } },
			{ 24, { 0, 0, 0, 76, 24 } }, { 100, { 0, 0, 0, 0, 100 } },
		}
	end
	local last = if FIVE then 5 else 6
	for _, c in CRATE do
		local got, total = crate(c[1])
		local ok = #got == last and near(total, 100, 1e-9)
		for i, x in c[2] do
			ok = ok and near(got[i], x, 1e-9) and got[i] >= 0
		end
		check(ok, string.format("caisse exclusive à ×%s : %s (total des poids %.9f)", tostring(c[1]), table.concat(c[2], " / "), total))
	end
	check(ChanceDetails.CrateLuck({ Dose = 3, Pass = 2, Server = 8, Event = 3, Admin = 2, Mega = 100, Picks = 4 }) == 13 and ChanceDetails.CrateLuck({ Dose = 3 }) == 3 and ChanceDetails.CrateLuck({}) == 1 and ChanceDetails.CrateLuck({ Dose = 3, Pass = 2 }) == 5, "caisse exclusive : chance = somme dose + gamepass + Server Luck (×13 ; ×5), sans événement, admin ni crochetage")
	local texts = ChanceDetails.CrateTexts({ Dose = 3, Pass = 2, Server = 8 })
	check(texts ~= nil and texts[last - 2] == "35%" and texts[last - 1] == "52%" and texts[last] == "13%" and texts[1] == "0%", "caisse exclusive : cases écrites à la chance du joueur (×13 : 35 %, 52 %, 13 %)")
	local function top(parts)
		return ChanceDetails.CratePercents(parts)[last]
	end
	check(top({ Pass = 2 }) > top({}) and top({ Dose = 3 }) > top({ Pass = 2 }) and top({ Dose = 3, Pass = 2 }) > top({ Dose = 3 }) and top({ Server = 8 }) > top({ Server = 4 }) and top({ Server = 4 }) > top({ Server = 2 }) and top({ Dose = 3, Pass = 2, Server = 8 }) > top({ Dose = 3, Server = 8 }) and top({ Dose = 3, Server = 8 }) > top({ Server = 8 }), "caisse exclusive : chaque achat de plus monte la meilleure case")
	-- Le serveur tire la caisse avec la même fonction que l'affichage.
	check(string.find(SOURCES["server/Services/MonetizationService.luau"], "luck = chance.CrateLuck(chance.PartsOf(player))\n\t\t\treturn chance.CrateWeights(luck)", 1, true) ~= nil, "MonetizationService.grantCrate : CrateLuck(PartsOf) puis CrateWeights (les fonctions de la vue)")
end
-- Roue : somme dose + gamepass + Server Luck, la même fonction chez le serveur et le client, et la même chance dans la vue.
do
	local someone = playerWith({ PaidRandomItems = "allowed", PersonalLuck = 3, PersonalLuckEndsAt = 5000, PassDoubleLuck = true })
	ATTR.ServerLuck, ATTR.LiveEventOwnShelfLuck, ATTR.AdminAbuseShelfLuck = 8, 3, 2
	check(OpenLuck.WheelLuck(someone) == 13, "roue : ×3 + ×2 + Server ×8 = ×13 (ni Luck Rush ni admin)")
	local Wheel = loadNode(cfg.Wheel)
	local want = Wheel.Percents(Wheel.LuckyWeights(13, OpenLuck.Shift))
	local got = ChanceDetails.Wheel(ChanceDetails.PartsOf(someone), 3)
	local same = #got == #want
	for index, entry in got do
		same = same and near(entry.Percent, want[index], 1e-12)
	end
	check(same, "roue : la vue (ChanceDetails.Wheel) montre les secteurs à ×13")
	ATTR.ServerLuck, ATTR.LiveEventOwnShelfLuck, ATTR.AdminAbuseShelfLuck = nil, nil, nil
	check(string.find(SOURCES["server/Services/WheelService.luau"], "local luck = OpenLuck.WheelLuck(player)", 1, true) ~= nil and string.find(SOURCES["client/Controllers/WheelController.luau"], "return OpenLuck.WheelLuck(localPlayer)", 1, true) ~= nil, "WheelService et WheelController lisent OpenLuck.WheelLuck")
end
-- Textes (variante allumée : textes exacts ; « every box » remplacé, cumul dit).
do
	local P = Monetization.ProductByKey
	check(Monetization.LuckP3Texts == true, "Monetization.LuckP3Texts allumé")
	check(passEffect(Monetization) == "×2 Luck: shelf boxes, wheel & crate, forever · adds up" and P.Luck3.Effect == "Better items for 30 min · wheel & crate too · adds up", "cartes ×2 Luck et ×3 Luck : colis de rayon, roue et caisse (ils y comptent), « adds up »")
	check(loadNode(cfg.Announce).ServerLuckDetail == "Rarer boxes, more mutations for everyone · {length}", "annonce d'achat de la Server Luck : colis plus rares et plus de mutations (comme la bannière)")
	check(LiveEvents.ById.LuckRush.Effect == "×3 luck on every shelf box · adds up with your Luck", "Luck Rush : « adds up with your Luck »")
	local AdminAbuse = loadNode(cfg.AdminAbuse)
	check(AdminAbuse.ById.Luck.Line == "%s luck on every shelf box! Luck bonuses add up.", "annonce du boost Luck d'un admin : shelf box, additif")
	local every = 0
	for _, theme in AdminAbuse.Themes do
		if string.find(theme.Line, "luck on every box", 1, true) then
			every += 1
		end
	end
	check(every == 0, "thèmes d'admin : plus aucun « luck on every box »")
	local pill = nil
	for _, entry in LiveEvents.BoostPills do
		if entry.Key == "Boost_Luck3" then
			pill = entry
		end
	end
	check(pill ~= nil and pill.Line == "Better items for you", "pastille de la dose : « Better items for you » (la dose ne change pas les colis du rayon)")
	check(Monetization.ServerLuck.Banner.Effect == "Rarer boxes, more mutations for everyone", "bannière Server Luck : colis plus rares et plus de mutations")
	check(string.find(SOURCES["server/Services/MonetizationService.luau"], '"×%s Luck for %s min: better items! Luck bonuses add up."', 1, true) ~= nil, "message d'achat de la dose : better items, additif")
end

---------------------------------------------------------------- 10. propriétés (aucune valeur de la formule)
-- « Mieux » = dominance : pour toute rareté r, la chance d'avoir r OU MIEUX ne baisse jamais, et monte vraiment pour au moins une.
print("  10. propriétés : chaque bonus et chaque réussite de plus améliore vraiment le tirage, probabilités valides")
local function valid(lines)
	local total = 0
	for _, line in lines do
		local p = line.Percent
		if type(p) ~= "number" or p ~= p or p < 0 or p > 100 + 1e-9 or p == math.huge then
			return false
		end
		total += p
	end
	return #lines > 0 and math.abs(total - 100) < 1e-9
end
local function tails(lines, order)
	local sorted = table.clone(lines)
	table.sort(sorted, function(a, b)
		return order(a.Id) < order(b.Id)
	end)
	local out, acc = {}, 0
	for i = #sorted, 2, -1 do
		acc += sorted[i].Percent
		out[sorted[i].Id] = acc
	end
	return out
end
local function dominates(before, after)
	local never, strict = true, false
	for id, p in before do
		local q = after[id] or 0
		if q < p - EPS then
			never = false
		elseif q > p + EPS then
			strict = true
		end
	end
	return never, strict
end
local function rarityOrder(id)
	return Rarities.ById[id].Order
end
local EFFECT_ORDER = { None = 0 }
for index, entry in Mutations.Effects do
	EFFECT_ORDER[entry.Id] = index
	check(index == 1 or entry.IncomeMultiplier > Mutations.Effects[index - 1].IncomeMultiplier, `mutation {entry.Id} : plus rare et plus payante que la précédente (ordre de la dominance)`)
end
local SIZE_ORDER = { Normal = 0, Huge = 1, Colossal = 2, Titan = 3, Cosmic = 4 }
-- Échelle : un ×N de plus à chaque barreau (jamais un bonus retiré), des plus petits boosts d'admin aux cumuls extrêmes.
local LADDER = {
	{ "rien", {} }, { "admin ×1,5", { Admin = 1.5 } }, { "admin ×2", { Admin = 2 } },
	{ "+ gamepass", { Admin = 2, Pass = 2 } }, { "+ dose", { Admin = 2, Pass = 2, Dose = 3 } }, { "+ Server ×2", { Admin = 2, Pass = 2, Dose = 3, Server = 2 } },
	{ "Server ×4", { Admin = 2, Pass = 2, Dose = 3, Server = 4 } }, { "Server ×8", { Admin = 2, Pass = 2, Dose = 3, Server = 8 } },
	{ "+ Luck Rush", { Admin = 2, Pass = 2, Dose = 3, Server = 8, Event = 3 } }, { "+ méga ×10", { Admin = 2, Pass = 2, Dose = 3, Server = 8, Event = 3, Mega = 10 } },
	{ "admin ×100", { Admin = 100, Pass = 2, Dose = 3, Server = 8, Event = 3, Mega = 10 } }, { "méga ×1 000", { Admin = 100, Pass = 2, Dose = 3, Server = 8, Event = 3, Mega = 1000 } },
}
local firstBad = ""
local stats = { cases = 0, invalid = 0, luckDown = 0, luckFlat = 0, pickDown = 0, pickFlat = 0, bestFlat = 0 }
local function note(field, label)
	stats[field] += 1
	if firstBad == "" then
		firstBad = label
	end
end
for zone = 1, 6 do
	local boxes = zoneBoxes(zone)
	local best = boxes[#boxes]
	for _, box in boxes do
		for picks = 0, 4 do
			local previous = nil
			for step, rung in LADDER do
				local view = ChanceDetails.Box(zone, box, partsWith(rung[2], picks))
				stats.cases += 1
				if view == nil or not valid(view.Rarities) or not valid(view.Items) then
					note("invalid", `zone {zone} colis {box} {rung[1]} {picks}/4 : probabilités invalides`)
				end
				local now = view and tails(view.Rarities, rarityOrder) or {}
				if previous ~= nil then
					local never, strict = dominates(previous, now)
					if not never then
						note("luckDown", `zone {zone} colis {box} {picks}/4 : {LADDER[step - 1][1]} → {rung[1]} fait baisser une rareté ou mieux`)
					elseif not strict then
						note("luckFlat", `zone {zone} colis {box} {picks}/4 : {LADDER[step - 1][1]} → {rung[1]} ne change rien`)
					end
					if box == best and not ((now[best] or 0) > (previous[best] or 0) + EPS) then
						note("bestFlat", `zone {zone}, meilleur colis {best} {picks}/4 : {LADDER[step - 1][1]} → {rung[1]} n'améliore pas la part de {best}`)
					end
				end
				previous = now
			end
		end
		for _, rung in LADDER do
			local previous = nil
			for picks = 0, 4 do
				local now = tails(ChanceDetails.Box(zone, box, partsWith(rung[2], picks)).Rarities, rarityOrder)
				if previous ~= nil then
					local never, strict = dominates(previous, now)
					if not never then
						note("pickDown", `zone {zone} colis {box} {rung[1]} : la réussite {picks} fait baisser une rareté ou mieux`)
					elseif not strict then
						note("pickFlat", `zone {zone} colis {box} {rung[1]} : la réussite {picks} ne change rien`)
					end
				end
				previous = now
			end
		end
	end
end
check(stats.cases == 1260, `{stats.cases} cas (zone × colis × bonus × réussites) contrôlés`)
check(stats.invalid == 0, `probabilités de rareté et d'objet valides partout (≥ 0, total 100 %, ni NaN ni infini), jusqu'à ×1 116 : {stats.invalid} défaut(s) {firstBad}`)
check(stats.luckDown == 0, `P(rareté ≥ r) ne baisse jamais quand un bonus s'ajoute : {stats.luckDown} défaut(s) {firstBad}`)
check(stats.luckFlat == 0, `chaque bonus de plus améliore vraiment chaque colis de chaque zone : {stats.luckFlat} barreau(x) sans effet {firstBad}`)
check(stats.bestFlat == 0, `le meilleur colis de chaque zone profite de chaque bonus : {stats.bestFlat} défaut(s) {firstBad}`)
check(stats.pickDown == 0 and stats.pickFlat == 0, `chaque réussite au crochetage améliore vraiment chaque colis, quel que soit le cumul : {stats.pickDown} baisse(s), {stats.pickFlat} sans effet {firstBad}`)

-- Poids et mutations (les mêmes dans toutes les zones) : par bonus ajouté, puis par réussite.
do
	local bad, flat = 0, 0
	local function tierTails(parts)
		local _, total, tiers = weightTails(parts)
		local out, acc = {}, 0
		for index = #tiers, 2, -1 do
			acc += tiers[index]
			out[index] = acc
			if tiers[index] ~= tiers[index] or tiers[index] < 0 then
				total = 0 / 0
			end
		end
		return out, total
	end
	local function snapshot(parts)
		local mutations, weights = ChanceDetails.Mutations(parts), ChanceDetails.Weights(parts)
		local t, total = tierTails(parts)
		if not valid(mutations) or not valid(weights) or not (math.abs(total - 100) < 1e-9) then
			bad += 1
			firstBad = if firstBad == "" then "mutations ou poids invalides" else firstBad
		end
		return { m = tails(mutations, function(id) return EFFECT_ORDER[id] end), s = tails(weights, function(id) return SIZE_ORDER[id] end), t = t, raw = mutations }
	end
	local function compare(label, before, after)
		for name, pair in { mutations = { before.m, after.m }, tailles = { before.s, after.s }, paliers = { before.t, after.t } } do
			local never, strict = dominates(pair[1], pair[2])
			if not never then
				bad += 1
				firstBad = if firstBad == "" then `{label} : {name} en baisse` else firstBad
			elseif not strict then
				flat += 1
				firstBad = if firstBad == "" then `{label} : {name} sans effet` else firstBad
			end
		end
		-- Mutation la plus rare et poids de 250 kg et plus en vraie hausse ; objets mutés en vraie hausse tant qu'ils ne sont pas à 100 %.
		if not (after.m.Rainbow > before.m.Rainbow + EPS and after.s.Huge > before.s.Huge + EPS and (after.m.Shiny > before.m.Shiny + EPS or before.m.Shiny >= 100 - 1e-9)) then
			flat += 1
			firstBad = if firstBad == "" then `{label} : Rainbow, 250 kg et plus ou objets mutés sans hausse` else firstBad
		end
	end
	for picks = 0, 4 do
		local previous = nil
		for step, rung in LADDER do
			local now = snapshot(partsWith(rung[2], picks))
			if previous ~= nil then
				compare(`{picks}/4, {LADDER[step - 1][1]} → {rung[1]}`, previous, now)
			end
			previous = now
		end
		-- Chaque effet d'un joueur boosté, même par le plus petit bonus, au moins à sa chance du même joueur sans bonus.
		local free = snapshot({ Picks = picks }).raw
		for _, rung in LADDER do
			for _, line in snapshot(partsWith(rung[2], picks)).raw do
				if line.Id ~= "None" and line.Percent < percentOf(free, line.Id) - EPS and percentOf(snapshot(partsWith(rung[2], picks)).raw, "None") > EPS then
					bad += 1
					firstBad = if firstBad == "" then `{picks}/4 {rung[1]} : {line.Id} sous le joueur sans bonus` else firstBad
				end
			end
		end
	end
	for _, rung in LADDER do
		local previous = nil
		for picks = 0, 4 do
			local now = snapshot(partsWith(rung[2], picks))
			if previous ~= nil then
				compare(`{rung[1]}, réussite {picks}`, previous, now)
			end
			previous = now
		end
	end
	-- Très petits boosts d'admin (saisie libre, sous ×1,5) : rareté et poids en vraie hausse ; mutations jamais sous celles
	-- du même joueur sans bonus (garde-fou : aucun effet ne baisse), valides.
	for _, tiny in { 1.01, 1.05, 1.1, 1.2, 1.3, 1.4 } do
		for picks = 0, 4 do
			local free, boosted = snapshot({ Picks = picks }), snapshot({ Admin = tiny, Picks = picks })
			local neverM = dominates(free.m, boosted.m)
			local neverS, strictS = dominates(free.s, boosted.s)
			local okEach = true
			for _, line in boosted.raw do
				okEach = okEach and (line.Id == "None" or line.Percent >= percentOf(free.raw, line.Id) - EPS)
			end
			if not (neverM and neverS and strictS and okEach) then
				bad += 1
				firstBad = if firstBad == "" then `admin ×{tiny} à {picks}/4 : mutations sous le joueur sans bonus, ou poids sans hausse` else firstBad
			end
		end
	end
	check(bad == 0, `poids et mutations : jamais en baisse, toujours valides (jusqu'à ×1 116) : {bad} défaut(s) {firstBad}`)
	check(flat == 0, `poids élevés et mutations avantageuses en vraie hausse à chaque bonus et à chaque réussite : {flat} défaut(s) {firstBad}`)
	-- Aucun plafond ne neutralise un bonus : la qualité des mutations et les poids montent encore de ×50 à ×100, ×144, ×1 000.
	local function rainbow(luck) return percentOf(ChanceDetails.Mutations({ Admin = luck, Picks = 4 }), "Rainbow") end
	local function heavy(luck) return 100 - percentOf(ChanceDetails.Weights({ Admin = luck, Picks = 4 }), "Normal") end
	local function rare(luck) return percentOf(ChanceDetails.Box(6, "Secret", { Admin = luck, Picks = 4 }).Rarities, "Secret") end
	check(rainbow(100) > rainbow(50) + EPS and rainbow(144) > rainbow(100) + EPS and rainbow(1000) > rainbow(144) + EPS and heavy(100) > heavy(50) + EPS and heavy(1000) > heavy(144) + EPS and rare(100) > rare(50) + EPS and rare(1000) > rare(144) + EPS, "aucun plafond global : ×50 < ×100 < ×144 < ×1 000 pour la rareté, le poids et la qualité des mutations")
end

-- Achats cumulés : chaque achat compatible de plus = un vrai gain, quel que soit ce que le joueur a déjà (gamepass ×2, dose
-- ×3, Server Luck ×2 / ×4 / ×8, avec ou sans Luck Rush) : rareté de chaque colis, poids, mutations ; Server Luck : le rayon aussi.
do
	local states, bad = 0, 0
	local function partsOf(pass, dose, server, event)
		return { Pass = if pass then 2 else nil, Dose = if dose then 3 else nil, Server = if server > 1 then server else nil, Event = if event then 3 else nil }
	end
	local function better(label, before, after, serverBefore, serverAfter, gain)
		states += 1
		-- la somme monte exactement de ce que l'achat ajoute (ou de sa valeur moins 1 quand c'est le premier bonus)
		local sa, sb = ChanceDetails.P3Sum(before), ChanceDetails.P3Sum(after)
		local ok = sb - sa == (if sa == 1 then gain - 1 else gain)
		for picks = 0, 4, 2 do
			local a, b = partsWith(before, picks), partsWith(after, picks)
			local muted = percentOf(ChanceDetails.Mutations(a), "None")
			ok = ok and (percentOf(ChanceDetails.Mutations(b), "None") < muted - EPS or muted <= EPS)
				and percentOf(ChanceDetails.Mutations(b), "Rainbow") > percentOf(ChanceDetails.Mutations(a), "Rainbow") + EPS
				and percentOf(ChanceDetails.Weights(b), "Normal") < percentOf(ChanceDetails.Weights(a), "Normal") - EPS
			for zone = 1, 6 do
				for _, box in zoneBoxes(zone) do
					local never, strict = dominates(tails(ChanceDetails.Box(zone, box, a).Rarities, rarityOrder), tails(ChanceDetails.Box(zone, box, b).Rarities, rarityOrder))
					ok = ok and never and strict
				end
				if serverAfter ~= serverBefore then
					local never, strict = dominates(tails(ChanceDetails.ShelfStock(zone, serverBefore), rarityOrder), tails(ChanceDetails.ShelfStock(zone, serverAfter), rarityOrder))
					ok = ok and never and strict and valid(ChanceDetails.ShelfStock(zone, serverAfter)) and percentOf(ChanceDetails.ShelfStock(zone, serverAfter), zoneBoxes(zone)[1]) > 0
				end
			end
		end
		if not ok then
			bad += 1
			firstBad = if firstBad == "" then label else firstBad
		end
	end
	for _, event in { false, true } do
		for _, server in { 1, 2, 4, 8 } do
			for _, pass in { false, true } do
				for _, dose in { false, true } do
					local here = partsOf(pass, dose, server, event)
					local name = `{if pass then "×2 " else ""}{if dose then "×3 " else ""}Server ×{server}{if event then " Luck Rush" else ""}`
					if not pass then
						better(`{name} + gamepass ×2`, here, partsOf(true, dose, server, event), server, server, 2)
					end
					if not dose then
						better(`{name} + ×3 Luck`, here, partsOf(pass, true, server, event), server, server, 3)
					end
					if server < 8 then
						better(`{name} + Server ×{server * 2}`, here, partsOf(pass, dose, server * 2, event), server, server * 2, if server == 1 then 2 else server)
					end
				end
			end
		end
	end
	check(states == 56, `{states} achats ajoutés à un état de bonus contrôlés (56 attendus : 2 × (8 gamepass + 8 doses + 12 paliers de Server Luck))`)
	check(bad == 0, `achats cumulés : chaque achat de plus ajoute exactement son ×N à la somme et améliore vraiment rareté, poids, mutations (et le rayon pour la Server Luck) : {bad} défaut(s) {firstBad}`)
end

-- Vue = serveur, EXACTEMENT : les bornes du tirage du serveur (fonctions extraites, hasard remplacé par une valeur posée
-- juste avant et juste après chaque borne) tombent sur les pourcentages cumulés de la vue. Toutes zones, tous colis.
do
	local forced = 0
	local exact = { NextNumber = function() return forced end, NextInteger = function(_, a) return a end }
	local exactFn = assert(loadstring(chunk, "StoreHeistService (extrait, bornes)"))
	setfenv(exactFn, setmetatable({
		Items = Items, Rarities = Rarities, ShelfBoxes = ShelfBoxes, ShelfOpen = ShelfOpen, Zones = Zones, OpenLuck = OpenLuck,
		random = exact, warnOnce = function() end, Mutations = Mutations, ItemWeight = ItemWeight, Workspace = FAKES.workspace,
		drawItemNear = nil,
	}, { __index = _G }))
	local _, drawExact = exactFn()
	local cases, bad = 0, 0
	for zone = 1, 6 do
		for _, box in zoneBoxes(zone) do
			for _, rung in { LADDER[1], LADDER[2], LADDER[4], LADDER[5], LADDER[8], LADDER[9] } do
				for picks = 0, 4, 2 do
					local parts = partsWith(rung[2], picks)
					local lucks = ChanceDetails.P3Lucks(parts)
					ATTR.ServerLuck = parts.Server
					local p3 = { Rule = LuckP3, Rarity = lucks.Rarity, Mutation = lucks.Mutation, MutationFloor = lucks.MutationFloor }
					local view = ChanceDetails.Box(zone, box, parts).Rarities
					local acc = 0
					for _, r in Rarities.List do
						local p = percentOf(view, r.Id)
						if p > 1e-7 then
							cases += 1
							forced = (acc + p * 0.5) / 100
							local content = drawExact(box, zone, 1, nil, nil, nil, nil, player, nil, p3)
							local inside = content ~= nil and content.Rarity == r.Id
							forced = math.max(acc + 1e-9, 0) / 100
							local low = drawExact(box, zone, 1, nil, nil, nil, nil, player, nil, p3)
							forced = (acc + p - 1e-9) / 100
							local high = drawExact(box, zone, 1, nil, nil, nil, nil, player, nil, p3)
							if not (inside and low and low.Rarity == r.Id and high and high.Rarity == r.Id) then
								bad += 1
								firstBad = if firstBad == "" then `zone {zone} colis {box} {rung[1]} {picks}/4 rareté {r.Id}` else firstBad
							end
							acc += p
						end
					end
					acc = 0
					local lines = ChanceDetails.Mutations(parts)
					for _, entry in Mutations.Effects do
						local p = percentOf(lines, entry.Id)
						cases += 1
						forced = (acc + 1e-9) / 100
						local low = LuckP3.RollEffect(exact, lucks.Mutation, lucks.MutationFloor)
						forced = (acc + p - 1e-9) / 100
						local high = LuckP3.RollEffect(exact, lucks.Mutation, lucks.MutationFloor)
						if not (low and low.Effect == entry.Id and high and high.Effect == entry.Id) then
							bad += 1
							firstBad = if firstBad == "" then `{rung[1]} {picks}/4 mutation {entry.Id}` else firstBad
						end
						acc += p
					end
					forced = (acc + 1e-9) / 100
					if acc < 100 - 1e-6 and LuckP3.RollEffect(exact, lucks.Mutation, lucks.MutationFloor) ~= nil then
						bad += 1
					end
				end
			end
		end
	end
	ATTR.ServerLuck = nil
	check(cases > 2000 and bad == 0, `vue = tirage du serveur aux bornes exactes : {cases} bornes, {bad} écart(s) {firstBad}`)
	check(string.find(HEIST, "return Mutations.WithEvent(random, p3.Rule.RollEffect(random, p3.Mutation, p3.MutationFloor))", 1, true) ~= nil and string.find(HEIST, "return p3.Rule.ContentWeights(boxRarity, p3.Rarity, zone)", 1, true) ~= nil, "serveur : rareté par LuckP3.ContentWeights et mutation par LuckP3.RollEffect (les fonctions de la vue)")
	local odd, seen = 0, 0
	for id in Items.ById do
		local chance = ItemOdds.Chance(id, { Effect = "Rainbow", Size = "Cosmic" })
		if chance ~= nil then
			seen += 1
			if not (chance > 0 and chance <= 1) then
				odd += 1
			end
		end
	end
	check(seen > 50 and odd == 0, `cote « 1 IN N » : une chance entre 0 et 1 pour chaque objet tirable, même Rainbow et Cosmic ({seen} objets)`)
end

---------------------------------------------------------------- 12. rayons d'événement (camion, fourgon, Fortune Tower) et pluie d'objets
-- Cantin 18/12 nuit : « toutes les sources de Luck s'additionnent, partout ». Pas de crochetage sur ces sources : coefficient
-- plein, Luck utile = somme des ×N. Attentes : calculées À LA MAIN depuis Config/ShelfOpen.BoxRarityOdds (colis Légendaire :
-- Légendaire 56, Mythique 9, Secret 2 ; la caisse est un minimum ; au-dessus × 1,66 × Luck utile), et, pour les mutations
-- et le poids, les lignes 4/4 de l'étude (même Luck utile).
print("  12. rayons d'événement et pluie d'objets : mêmes sommes, plus de ×N tiré")
do
	check(Rules.RarityReference == 1.66 and loadNode(cfg.ShelfOpen).BoxRarityOdds.Legendary.Legendary == 56 and ShelfOpen.BoxRarityOdds.Legendary.Mythic == 9 and ShelfOpen.BoxRarityOdds.Legendary.Secret == 2 and ShelfOpen.LuckBoost == "AboveBox", "terrain : colis Légendaire 56 / 9 / 2, chance au-dessus de la caisse")
	local e1, e13, van, van3 = LuckP3.EventLucks(1), LuckP3.EventLucks(13), LuckP3.EventLucks(1, 2), LuckP3.EventLucks(3, 2)
	check(e1.Rarity == 1 and e1.Weight == 1 and e1.Mutation == 1 and e1.MutationFloor == nil, "source sans crochetage, sans bonus : Luck utile 1 / 1 / 1 (le tirage de référence)")
	check(e13.Rarity == 13 and e13.Weight == 13 and e13.Mutation == 13 and e13.MutationFloor == 1, "source sans crochetage, ×2 + ×3 + Server ×8 : Luck utile 13 / 13 / 13")
	check(near(van.Rarity * 1.66, 2, 1e-12) and van.Weight == van.Rarity and near(van.Rarity, 1.2048, 6e-5) and van.Mutation == 1 and van.MutationFloor == nil, "fourgon (chance minimale ×2 d'avant) sans bonus : chance de la table de rareté = 2 exactement, Luck utile 1,2048 pour la rareté et le poids ; mutations sans bonus")
	check(van3.Rarity == 3 and van3.Weight == 3 and van3.Mutation == 3, "fourgon avec ×3 Luck : le plancher ne s'ajoute pas (Luck utile 3, pas 5)")
	check(LuckP3.EventLucks(0 / 0).Rarity == 1 and LuckP3.EventLucks(0.2).Rarity == 1 and LuckP3.EventLucks(5, 0 / 0).Rarity == 5 and LuckP3.EventLucks(5, math.huge).Rarity == 5 and LuckP3.EventLucks(5, -3).Weight == 5, "somme ou plancher illisibles : ×1, plancher ignoré")
	-- Rareté de l'objet d'un colis Légendaire de rayon d'événement (à la main : 56 / (56 + (9 + 2) × 1,66 × x) …).
	local EVENT = { -- { libellé, parts, plancher, Légendaire, Mythique, Secret, somme montrée }
		{ "camion, sans bonus", {}, nil, 75.4107, 20.1185, 4.4708, 1 },
		{ "camion, ×2 + ×3 + Server ×8", { Pass = 2, Dose = 3, Server = 8 }, nil, 19.0879, 66.2008, 14.7113, 13 },
		{ "fourgon (×2 au moins), sans bonus", {}, 2, 71.7949, 23.0769, 5.1282, 2 / 1.66 },
		{ "fourgon (×2 au moins), ×3 Luck", { Dose = 3 }, 2, 50.5506, 40.4586, 8.9908, 3 },
	}
	for _, e in EVENT do
		local view = ChanceDetails.EventBox("Legendary", e[2], e[3])
		local total = 0
		for _, line in view.Rarities do
			total += line.Percent
		end
		check(#view.Rarities == 3 and near(percentOf(view.Rarities, "Legendary"), e[4], 6e-5) and near(percentOf(view.Rarities, "Mythic"), e[5], 6e-5) and near(percentOf(view.Rarities, "Secret"), e[6], 6e-5) and near(total, 100, 1e-9) and near(view.Sum, e[7], 1e-12), string.format("%s : Légendaire %.4f / Mythique %.4f / Secret %.4f %% (à la main %.4f / %.4f / %.4f), « ×%s LUCK »", e[1], percentOf(view.Rarities, "Legendary"), percentOf(view.Rarities, "Mythic"), percentOf(view.Rarities, "Secret"), e[4], e[5], e[6], tostring(e[7])))
	end
	-- Mutations et poids d'un rayon d'événement = les lignes 4/4 de l'étude (même Luck utile, littéraux de donnees.luau).
	local rows = 0
	for _, m in DATA_MUTATIONS do
		if m[2] == 4 then
			local lines = ChanceDetails.EventBox("Legendary", BOOSTS[m[1]]).Mutations
			local ok = #lines == 8
			for index, id in EFFECT_IDS do
				ok = ok and near(percentOf(lines, id), m[2 + index], if id == "None" then 6e-3 else 6e-5)
			end
			rows += 1
			check(ok, `rayon d'événement, {m[1]} : mutations = ligne 4/4 de l'étude`)
		end
	end
	local seenWeights = 0
	for _, row in DATA_PROFILS do
		if row[3] == 4 and row[4] == 1 then
			local weights = ChanceDetails.EventBox("Legendary", BOOSTS[row[1]]).Weights
			seenWeights += 1
			check(near(100 - percentOf(weights, "Normal"), row[6], 6e-4), `rayon d'événement, {row[1]} : 250 kg et plus = ligne 4/4 de l'étude ({row[6]} %)`)
		end
	end
	check(rows == 14 and seenWeights == 14, `{rows} lignes de mutations et {seenWeights} de poids de l'étude relues pour les rayons d'événement`)
	check(near(100 - percentOf(ChanceDetails.EventBox("Legendary", { Server = 2 }).Mutations, "None"), 28.4, 1e-9) and near(100 - percentOf(ChanceDetails.EventBox("Legendary", { Server = 8 }).Mutations, "None"), 100, 1e-9), "rayon d'événement sous Server ×2 / ×8 : 28,4 % et 100 % d'objets mutés (les fréquences d'avant, sans multiplication)")
	-- Le plancher du fourgon ne touche pas les mutations et ne s'ajoute à rien.
	check(near(percentOf(ChanceDetails.EventBox("Legendary", {}, 2).Mutations, "None"), 85.8, 1e-9) and ChanceDetails.EventBox("Legendary", { Dose = 3, Server = 8 }, 2).Sum == 11, "fourgon : mutations sans bonus à 14,2 % ; ×3 + Server ×8 = ×11 (le plancher ×2 ne s'ajoute pas)")

	-- Les mêmes sommes que les rayons de magasin : Luck Rush + admin + méga s'additionnent, jamais ×.
	local attrs = { PaidRandomItems = "allowed", PersonalLuck = 3, PersonalLuckEndsAt = 5000, PassDoubleLuck = true, GiftLuck = 2, GiftLuckEndsAt = 5000 }
	local someone = playerWith(attrs)
	ATTR.ServerLuck, ATTR.LiveEventOwnShelfLuck, ATTR.AdminAbuseShelfLuck, ATTR.LiveEventShelfLuck = 8, 3, 2, 6
	local function eventSum(who)
		return LuckP3.Boosts(OpenLuck.P3Parts(who, true, true))
	end
	check(eventSum(someone) == 18 and ChanceDetails.P3Sum(ChanceDetails.EventPartsOf(someone)) == 18, "rayon d'événement, tirage et vue : ×3 + ×2 + Server ×8 + Luck Rush ×3 + admin ×2 = ×18 (publié : (6 + 8) × 6 = ×84 fois le ×N tiré)")
	attrs.AdminMegaLuck = 10
	check(ChanceDetails.P3Sum(ChanceDetails.EventPartsOf(someone)) == 28 and ChanceDetails.EventBox("Legendary", ChanceDetails.EventPartsOf(someone)).Sum == 28, "rayon d'événement : méga tirage ×10 additif (×28)")
	attrs.AdminMegaLuck = nil
	-- Luck Rush compté sur ces rayons même si Reveal.EventLuck était coupé (comme le tirage publié de ces rayons).
	local reveal = ShelfOpen.Reveal
	check(select(1, OpenLuck.P3Event(true)) == 3 and select(2, OpenLuck.P3Event(true)) == 2, "OpenLuck.P3Event(toujours) : Luck Rush ×3 seul et admin ×2 à part")
	ATTR.ServerLuck, ATTR.LiveEventOwnShelfLuck, ATTR.AdminAbuseShelfLuck, ATTR.LiveEventShelfLuck = nil, nil, nil, nil
	check(eventSum(someone) == 5 and eventSum(playerWith({})) == 1, "bonus finis : la somme retombe (×5 ; ×1 sans rien)")
	check(reveal ~= nil, "Config/ShelfOpen.Reveal lu")

	-- Composition écrite dans le serveur (startOpening, reveal, DrawForZone).
	local opening = string.match(HEIST, "\nlocal function startOpening%(.-\nend\n") or ""
	local function inOpening(text)
		return string.find(opening, text, 1, true)
	end
	check(inOpening("local p3Rule: any = if store.Event then StoreHeistService.LuckP3() else nil") ~= nil and inOpening("\t\tp3Parts = OpenLuck.P3Parts(player, true, true)\n\t\tluck = p3Rule.Boosts(p3Parts)") ~= nil, "startOpening : rayon d'événement, chance = somme des ×N (OpenLuck.P3Parts, Luck Rush toujours compté)")
	check(inOpening("\t\t\t\tp3Parts.Mega = boost\n\t\t\t\tp3Sum = p3Rule.Boosts(p3Parts)") ~= nil and inOpening("\t\t\telse\n\t\t\t\tluck *= boost\n\t\t\tend") ~= nil, "startOpening : méga tirage ajouté à la somme ; multiplié seulement quand P3 est coupé")
	local sumAt, floorAt = inOpening("local p3Sum = luck"), inOpening("\tif p3Parts ~= nil then\n")
	check(inOpening("\t\tluck = p3Rule.EventLucks(p3Sum, minLuck).Rarity\n\telseif minLuck and minLuck > luck and minLuck < math.huge then\n\t\tluck = minLuck\n\tend") ~= nil and inOpening("\t\t\t\tluck = p3Rule.EventLucks(p3Sum, minLuck).Rarity\n\t\t\telse") ~= nil, "startOpening : « ×N LUCK » montré = la vraie Luck utile (EventLucks : somme, ou plancher du fourgon en Luck utile) ; plancher publié seulement quand P3 est coupé")
	check(sumAt ~= nil and floorAt ~= nil and sumAt < floorAt and inOpening("opening.P3 = { Rule = p3Rule, Sum = p3Sum, Min = if minLuck and minLuck < math.huge then minLuck else nil }") ~= nil, "startOpening : somme gardée AVANT le plancher du fourgon, passée au tirage avec le plancher à part")
	local revealFn = string.match(HEIST, "\nlocal function reveal%(.-\nend\n") or ""
	check(string.find(revealFn, "local x = held.Rule.EventLucks(math.min(held.Sum, math.max(luck, 1)), held.Min)", 1, true) ~= nil and string.find(revealFn, "p3 = { Rule = held.Rule, Rarity = x.Rarity, Mutation = x.Mutation, MutationFloor = x.MutationFloor, WeightLuck = held.Rule.WeightLuck(x.Weight) }", 1, true) ~= nil and string.find(revealFn, "store.ExactRarity, p3)", 1, true) ~= nil and string.find(revealFn, "StoreHeistService.BoxWeight.Fill(final, if p3 ~= nil then p3.WeightLuck else luck)", 1, true) ~= nil, "reveal : rareté, mutation et poids du rayon d'événement par LuckP3.EventLucks (la fonction de la vue)")

	-- VRAI tirage : drawShelfContent (extrait) comme reveal l'appelle sur un rayon d'événement, contre la vue.
	local function eventCase(label, zone, box, parts, minLuck)
		local held = { Rule = LuckP3, Sum = LuckP3.Boosts(parts), Min = minLuck }
		local x = held.Rule.EventLucks(math.min(held.Sum, math.max(held.Sum, 1)), held.Min)
		local p3 = { Rule = held.Rule, Rarity = x.Rarity, Mutation = x.Mutation, MutationFloor = x.MutationFloor, WeightLuck = held.Rule.WeightLuck(x.Weight) }
		local rarities, effects, heavy = {}, {}, 0
		for _ = 1, N do
			local content = drawShelfContent(box, zone, held.Sum, nil, true, nil, nil, player, nil, p3)
			rarities[content.Rarity] = (rarities[content.Rarity] or 0) + 1
			local effect = if content.Mutation then content.Mutation.Effect else "None"
			effects[effect] = (effects[effect] or 0) + 1
			if ItemWeight.Roll(random, p3.WeightLuck) >= 250 then
				heavy += 1
			end
		end
		local view = ChanceDetails.EventBox(box, parts, minLuck)
		local worst = 0
		for _, line in view.Rarities do
			worst = math.max(worst, math.abs(100 * (rarities[line.Id] or 0) / N - line.Percent))
		end
		for id, count in rarities do
			if lineOf(view.Rarities, id) == nil then
				worst = math.max(worst, 100 * count / N)
			end
		end
		frequence(worst < 0.45, string.format("%s : raretés tirées = vue (écart max %.3f point sur %d tirages), jamais sous la caisse", label, worst, N))
		worst = 0
		for _, line in view.Mutations do
			worst = math.max(worst, math.abs(100 * (effects[line.Id] or 0) / N - line.Percent))
		end
		frequence(worst < 0.45, string.format("%s : mutations tirées = vue (écart max %.3f point)", label, worst))
		local wantHeavy = 100 - percentOf(view.Weights, "Normal")
		frequence(math.abs(100 * heavy / N - wantHeavy) < 0.35, string.format("%s : poids de 250 kg et plus %.3f %% = vue %.3f %%", label, 100 * heavy / N, wantHeavy))
	end
	-- Fourgon : le compteur ne montre plus « ×2 » à deux joueurs aux tirages différents. Sans bonus : ×1,2 (sa vraie Luck) ;
	-- avec ×2 Luck : ×2, et un tirage vraiment meilleur que le joueur sans bonus.
	do
		local free, two = ChanceDetails.EventBox("Legendary", {}, 2), ChanceDetails.EventBox("Legendary", { Pass = 2 }, 2)
		check(near(free.Sum, 1.2048, 6e-5) and two.Sum == 2 and percentOf(two.Rarities, "Secret") > percentOf(free.Rarities, "Secret") + 1 and percentOf(two.Weights, "Normal") < percentOf(free.Weights, "Normal") - 0.5, "fourgon : sans bonus « ×1.2 LUCK », ×2 Luck « ×2 LUCK », et le tirage du second est vraiment meilleur")
		-- deux ouvertures qui montrent la même Luck ont le même tirage de rareté et de poids (plancher atteint par un boost d'admin)
		local same = ChanceDetails.EventBox("Legendary", { Admin = 2 / 1.66 }, nil)
		local okSame = near(same.Sum, free.Sum, 1e-12)
		for _, line in free.Rarities do
			okSame = okSame and near(percentOf(same.Rarities, line.Id), line.Percent, 1e-9)
		end
		for _, line in free.Weights do
			okSame = okSame and near(percentOf(same.Weights, line.Id), line.Percent, 1e-9)
		end
		check(okSame, "fourgon : même « ×N LUCK » montré = même tirage de rareté et de poids")
	end
	-- Fortune Tower (tailles imposées, EventShelfOptions.SizeOdds) : le poids est tiré dans le palier de la taille à la Luck
	-- de poids 1,584 × Luck utile (et non à la somme brute). Vrai drawShelfContent, ItemWeight.RollForSize espionné, puis
	-- kilo médian contre un tirage direct de ItemWeight.RollForSize(1,584 × S) dans le même palier.
	do
		local FortuneTower = loadNode(cfg.FortuneTower)
		local sizeOdds = FortuneTower.SizeOdds
		check(type(sizeOdds) == "table" and next(sizeOdds) ~= nil, "Config/FortuneTower.SizeOdds lu")
		local seenLuck = {}
		local spy = setmetatable({ RollForSize = function(rng, luck, size)
			seenLuck[luck] = (seenLuck[luck] or 0) + 1
			return ItemWeight.RollForSize(rng, luck, size)
		end }, { __index = ItemWeight })
		local towerFn = assert(loadstring(chunk, "StoreHeistService (Fortune Tower)"))
		setfenv(towerFn, setmetatable({
			Items = Items, Rarities = Rarities, ShelfBoxes = ShelfBoxes, ShelfOpen = ShelfOpen, Zones = Zones, OpenLuck = OpenLuck,
			random = random, warnOnce = function() end, Mutations = Mutations, ItemWeight = spy, Workspace = FAKES.workspace,
		}, { __index = _G }))
		local _, drawTower = towerFn()
		local function median(list)
			table.sort(list)
			return list[math.ceil(#list / 2)]
		end
		for _, sum in { 1, 13 } do
			table.clear(seenLuck)
			local x = LuckP3.EventLucks(sum, nil)
			local p3 = { Rule = LuckP3, Rarity = x.Rarity, Mutation = x.Mutation, MutationFloor = x.MutationFloor, WeightLuck = LuckP3.WeightLuck(x.Weight) }
			local bySize = {}
			for _ = 1, TIRAGES or 60000 do
				local content = drawTower("Legendary", 6, sum, nil, true, sizeOdds, nil, player, nil, p3)
				local size = if content.Mutation and content.Mutation.Size then content.Mutation.Size else "Normal"
				bySize[size] = bySize[size] or {}
				table.insert(bySize[size], content.Weight)
			end
			local kinds, only = 0, nil
			for luck in seenLuck do
				kinds += 1
				only = luck
			end
			check(kinds == 1 and near(only, 1.584 * sum, 1e-9), string.format("Fortune Tower ×%d : ItemWeight.RollForSize reçoit la Luck de poids %.3f (1,584 × %d), jamais la somme brute (reçu %s)", sum, 1.584 * sum, sum, tostring(only)))
			local best, count = nil, 0
			for size, list in bySize do
				if #list > count then
					best, count = size, #list
				end
			end
			local direct = {}
			for index = 1, count do
				direct[index] = ItemWeight.RollForSize(random, 1.584 * sum, if best == "Normal" then nil else best)
			end
			local got, want = median(bySize[best]), median(direct)
			frequence(count > 5000 and math.abs(got / want - 1) < 0.06, string.format("Fortune Tower ×%d, taille %s : kilo médian tiré %.1f = ItemWeight.RollForSize(1,584 × %d) %.1f (%d objets)", sum, best, got, sum, want, count))
		end
	end
	eventCase("camion zone 6, colis Légendaire, sans bonus", 6, "Legendary", {}, nil)
	eventCase("fourgon zone 6, colis Légendaire, ×3 Luck, plancher ×2", 6, "Legendary", { Dose = 3 }, 2)
	eventCase("camion zone 6, colis Épique, cumul + Luck Rush + admin ×2 (×18)", 6, "Epic", { Pass = 2, Dose = 3, Server = 8, Event = 3, Admin = 2 }, nil)

	-- Propriétés : chaque ×N de plus améliore vraiment le colis d'événement (rareté ou mieux, mutations, poids), toutes caisses.
	local bad, flat, cases, firstEvent = 0, 0, 0, ""
	local STEPS = { {}, { Admin = 1.5 }, { Admin = 2 }, { Admin = 2, Pass = 2 }, { Admin = 2, Pass = 2, Dose = 3 }, { Admin = 2, Pass = 2, Dose = 3, Server = 8 }, { Admin = 2, Pass = 2, Dose = 3, Server = 8, Event = 3 }, { Admin = 2, Pass = 2, Dose = 3, Server = 8, Event = 3, Mega = 1000 } }
	for _, r in Rarities.List do
		if ShelfOpen.BoxRarityOdds[r.Id] ~= nil and r.Id ~= "Divine" then
			for _, minLuck in { false, 2 } do
				local previous = nil
				for step, parts in STEPS do
					local view = ChanceDetails.EventBox(r.Id, parts, minLuck or nil)
					cases += 1
					if not (valid(view.Rarities) and valid(view.Mutations) and valid(view.Weights)) then
						bad += 1
						firstEvent = if firstEvent == "" then `colis {r.Id} barreau {step} : probabilités invalides` else firstEvent
					end
					for _, line in view.Rarities do
						if Rarities.ById[line.Id].Order < r.Order then
							bad += 1
						end
					end
					local now = { r = tails(view.Rarities, rarityOrder), m = tails(view.Mutations, function(id) return EFFECT_ORDER[id] end), s = tails(view.Weights, function(id) return SIZE_ORDER[id] end) }
					if previous ~= nil then
						local okAll = true
						for _, key in { "r", "m", "s" } do
							local never, strict = dominates(previous[key], now[key])
							-- sous le plancher du fourgon, un petit bonus ne dépasse pas encore la chance minimale : rareté et poids égaux, jamais en baisse
							local underFloor = minLuck and key ~= "m" and 1.66 * ChanceDetails.P3Sum(parts) <= minLuck + 1e-9
							if not never then
								bad += 1
								firstEvent = if firstEvent == "" then `colis {r.Id} barreau {step} : {key} en baisse` else firstEvent
							elseif not strict and not underFloor and next(previous[key]) ~= nil then
								okAll = false
							end
						end
						if not okAll then
							flat += 1
							firstEvent = if firstEvent == "" then `colis {r.Id} barreau {step}{if minLuck then " (fourgon)" else ""} : sans effet` else firstEvent
						end
					end
					previous = now
				end
			end
		end
	end
	check(cases >= 100 and bad == 0, `rayons d'événement : {cases} cas valides, jamais sous la rareté de la caisse, jamais en baisse : {bad} défaut(s) {firstEvent}`)
	check(flat == 0, `rayons d'événement : chaque ×N de plus (admin ×1,5, ×2, gamepass, dose, Server ×8, Luck Rush, méga) améliore vraiment rareté, mutations et poids : {flat} défaut(s) {firstEvent}`)

	-- Pluie d'objets : VRAI DrawForZone (extrait), contre la vue. Rareté et poids à la référence, mutations à la Server Luck.
	local rainFn = assert(loadstring(string.sub(chunk, 1, #chunk - #"return drawRarity, drawShelfContent") .. "\n" .. grab(HEIST, "(function StoreHeistService%.DrawForZone%(.-\nend\n)") .. "\nreturn StoreHeistService.DrawForZone", "StoreHeistService (pluie)"))
	local filled = {}
	setfenv(rainFn, setmetatable({
		Items = Items, Rarities = Rarities, ShelfBoxes = ShelfBoxes, ShelfOpen = ShelfOpen, Zones = Zones, OpenLuck = OpenLuck,
		random = random, warnOnce = function() end, Mutations = Mutations, ItemWeight = ItemWeight, Workspace = FAKES.workspace,
		drawLuck = function() error("×N tiré sous P3") end,
		StoreHeistService = { LuckP3 = function() return LuckP3 end, BoxWeight = { Fill = function(content, luck) filled[luck] = (filled[luck] or 0) + 1 end } },
	}, { __index = _G }))
	local drawForZone = rainFn()
	for _, server in { false, 8 } do
		ATTR.ServerLuck = server or nil
		table.clear(filled)
		local rarities, effects, lucks = {}, {}, {}
		for _ = 1, N do
			local content, luck = drawForZone(3)
			rarities[content.Rarity] = (rarities[content.Rarity] or 0) + 1
			local effect = if content.Mutation then content.Mutation.Effect else "None"
			effects[effect] = (effects[effect] or 0) + 1
			lucks[luck] = true
		end
		local view = ChanceDetails.Rain(3, server or nil)
		local mix = {}
		for _, line in view.Boxes do
			for _, r in ChanceDetails.Box(3, line.Id, { Picks = 4 }).Rarities do
				mix[r.Id] = (mix[r.Id] or 0) + line.Percent / 100 * r.Percent
			end
		end
		local worst = 0
		for id, p in mix do
			worst = math.max(worst, math.abs(100 * (rarities[id] or 0) / N - p))
		end
		local label = if server then "pluie d'objets zone 3 sous Server ×8" else "pluie d'objets zone 3 sans Server Luck"
		frequence(worst < 0.45, string.format("%s : raretés tirées = vue (écart max %.3f point)", label, worst))
		worst = 0
		for _, line in view.Mutations do
			worst = math.max(worst, math.abs(100 * (effects[line.Id] or 0) / N - line.Percent))
		end
		frequence(worst < 0.45, string.format("%s : mutations tirées = vue (écart max %.3f point)", label, worst))
		local onlyReference, count = true, 0
		for luck in filled do
			count += 1
			onlyReference = onlyReference and luck == LuckP3.WeightLuck(1)
		end
		check(near(100 - percentOf(view.Weights, "Normal"), 6.394, 6e-4), `{label} : vue, 250 kg et plus = la référence gratuite de l'étude (6,394 %), sans Server Luck dessus`)
		check(count == 1 and onlyReference and view.Sum == (server or 1) and lucks[server or 1] == true and next(lucks, next(lucks)) == nil, `{label} : poids tiré à la référence, chance rendue = la somme (×{server or 1}), aucun ×N tiré`)
		if not server then
			-- Sans Server Luck : exactement le joueur gratuit à 4/4 de l'étude (ADD-rarete.csv, « aucun », zone 3).
			local okStudy = false
			for _, row in DATA_RARETE do
				if row[1] == "aucun" and row[2] == 4 and row[3] == 3 then
					okStudy = near(mix.Common or 0, row[4], 6e-4) and near(mix.Uncommon or 0, row[5], 6e-4) and near(mix.Rare or 0, row[6], 6e-4)
				end
			end
			check(okStudy and near(percentOf(view.Mutations, "None"), 85.8, 1e-9), "pluie d'objets sans Server Luck : la référence gratuite de l'étude (rareté zone 3, 14,2 % de mutés)")
		else
			check(near(percentOf(view.Mutations, "None"), 0, 1e-9) and near(percentOf(view.Mutations, "Rainbow"), 3.0293, 6e-5), "pluie d'objets sous Server ×8 : 100 % de mutés, Rainbow 3,0293 % (ligne Server ×8 de l'étude)")
		end
	end
	ATTR.ServerLuck = nil
	check(near(100 - percentOf(ChanceDetails.Rain(3, 2).Mutations, "None"), 28.4, 1e-9) and near(100 - percentOf(ChanceDetails.Rain(3, 4).Mutations, "None"), 56.8, 1e-9), "pluie d'objets sous Server ×2 / ×4 : 28,4 % et 56,8 % de mutés")
end

---------------------------------------------------------------- 11. mesure du crochetage (LockpickSeries)
print("  11. mesure LockpickSeries")
do
	local DEFS = SOURCES["shared/Net/Definitions.luau"]
	local pressAt = string.find(DEFS, 'Name = "LockpickPress"', 1, true)
	local pressBlock = pressAt and string.sub(DEFS, pressAt, pressAt + 900) or ""
	check(string.find(pressBlock, '{ Name = "device", Kind = "int", Min = 1, Max = 3, Optional = true },', 1, true) ~= nil, "remote LockpickPress : appareil facultatif, entier borné de 1 à 3")
	check(loadNode(cfg.Telemetry).Events.LockpickSeries == "LockpickSeries", "Config/Telemetry.Events.LockpickSeries")
	check(string.find(SOURCES["client/Controllers/LockpickController.luau"], "net.Client.LockpickPress:Fire(current.step, pressedAt, if okDevice then device else nil)", 1, true) ~= nil, "client : l'appareil préféré part avec chaque appui")
	local PICK = SOURCES["server/Services/Reveal/OpenPick.luau"]
	check(string.find(PICK, "if device ~= nil and DEVICES[device] ~= nil then\n\t\tdevices[player] = DEVICES[device]", 1, true) ~= nil and string.find(PICK, 'return devices[player] or "Unknown"', 1, true) ~= nil, "OpenPick : appareil gardé seulement s'il est connu, sinon Unknown")
	check(string.find(HEIST, "pick.Hits = hits\n\t\t\t\tStoreHeistService.Pick.Measure(player, hits, reason, store.Zone)", 1, true) ~= nil, "série finie par ses tests : une mesure, avec ses réussites et sa fin")
	-- La mesure elle-même, jouée : corps de Pick.Measure extrait, faux TelemetryService.
	local body = string.match(HEIST, "\t\tMeasure = (function%(player: Player, hits: number, reason: string, zone: number%).-\n\t\tend),\n")
	check(body ~= nil, "StoreHeistService.Pick.Measure trouvé")
	if body then
		local sent = {}
		local live = true
		local telemetry = { LogEvent = function(who, key, fields, value) table.insert(sent, { who = who, key = key, fields = fields, value = value }) return true end }
		local fn2 = assert(loadstring("return " .. body, "Pick.Measure"))
		setfenv(fn2, setmetatable({
			okLive = true, liveFeatures = { On = function(name) return live and name == "LockpickSeriesEvent" end },
			StoreHeistService = { Pick = { Module = { Device = function() return "Touch" end } } },
			script = { Parent = { FindFirstChild = function(_, name) return if name == "TelemetryService" then "telemetry" else nil end } }, require = function(module) return if module == "telemetry" then telemetry else error("module inconnu") end,
		}, { __index = _G }))
		local measure = fn2()
		local someone = { GetAttribute = function(_, k) return if k == "Skill_BoxLuck" then 3 else nil end }
		measure(someone, 2, "Miss", 3)
		local e = sent[1]
		check(#sent == 1 and e.key == "LockpickSeries" and e.value == 2 and e.who == someone and e.fields[1] == "Level - 3" and e.fields[2] == "Device - Touch" and e.fields[3] == "End - Miss_Z3", "mesure : LockpickSeries, valeur = réussites, champs Level, Device, End_Zone")
		measure(someone, 4, "n'importe quoi", 6)
		check(#sent == 2 and sent[2].fields[3] == "End - Other_Z6" and sent[2].value == 4, "mesure : une fin inconnue est rangée dans Other (jamais un texte libre)")
		live = false
		measure(someone, 1, "Late", 1)
		check(#sent == 2, "interrupteur LockpickSeriesEvent coupé : rien d'envoyé")
	end
end

print(string.format("%d vérification(s), %d échec(s)", checks, fails))
