--!nocheck
-- sim-v1 : lecture du jeu. Charge les VRAIS modules de src/shared (Config/*, ItemWeight, OpenLuck, EconomyProfile)
-- avec le chargeur commun (tools/ironix/commun/charge.luau) et n'en recopie aucune valeur. Deux changements possibles,
-- faits en mémoire sur le texte des sources (jamais sur le disque) avant le chargement :
--   * les interrupteurs de la candidate V1 (Config/Features : `Nom = false,` → `Nom = true,`, une ligne chacun) ;
--   * une arme ajoutée au catalogue (une ligne dans Config/Tools.List, son prix dans les ToolPrices des tables de
--     Config/Economy), pour essayer une arme candidate comme le jeu la verrait.
-- Jeu.Monde(options) renvoie un « monde » J : les modules chargés et les petites fonctions du jeu dont le simulateur a
-- besoin (tirage d'un colis comme StoreHeistService, cadeau comme UnboxService.GiveBoxRarityItem, casse de vitrine
-- comme WindowService). Chaque appel recharge tout à neuf (oublieModules).

local Jeu = {}

local ORIGINAL = table.clone(SOURCES)

-- Remplace `ancien` par `nouveau` (texte brut) ; `attendu` occurrences exactement, sinon erreur.
local function remplace(texte, ancien, nouveau, attendu, quoi)
	local morceaux, debut, n = {}, 1, 0
	while true do
		local i, j = string.find(texte, ancien, debut, true)
		if i == nil then
			break
		end
		table.insert(morceaux, string.sub(texte, debut, i - 1))
		table.insert(morceaux, if type(nouveau) == "function" then nouveau(n + 1) else nouveau)
		debut = j + 1
		n += 1
	end
	table.insert(morceaux, string.sub(texte, debut))
	assert(n == attendu, `{quoi} : {n} occurrence(s) de « {ancien} », {attendu} attendue(s)`)
	return table.concat(morceaux)
end

-- Interrupteurs de la candidate V1 (Cantin, 29/11 : EconomyBT et ItemsV3), plus ceux que le DEV allume avec eux et qui
-- changent un nombre de l'économie simulée (dossier du rééquilibrage, 0.2 et D4). Le reste (poursuite, visuels,
-- fourgon, colis de zone) n'entre pas dans ce que le simulateur compte : listé à part, non allumé.
Jeu.BouquetV1 = {
	{ "EconomyBT", "décision de Cantin du 29/11 (V1)" },
	{ "ItemsV3", "décision de Cantin du 29/11 (V1)" },
	{ "WeightIncomeV2", "joué en DEV depuis le 27/11 ; change le revenu (×kg/10) et les prix (table 2 bis)" },
	{ "LuckModelV2", "joué en DEV depuis le 27/11 ; chance R2 (sans effet sans chance achetée)" },
	{ "LuckAdditive", "joué en DEV depuis le 27/11 ; bonus additionnés (sans effet sans chance achetée)" },
}
Jeu.HorsSimulation = { "ZoneBoxEverywhere", "ArmoredVanV2", "SkillOfflineTime", "SkillBoxLuck", "ServerLuck", "TrainingX4", "WeightTail", "HugeWeightSize", "UnboxHitLuck", "ZoneLuckScale", "BoxZoneTag", "ChaseV3" }

-- Une arme candidate : { Id, Power, Apres = Id de l'arme qu'elle suit dans la liste, Prix = { t1, t2, t2bis } }.
local function ajouteArme(sources, arme)
	local tools = sources["Config/Tools"]
	local motif = `\t\{ Id = "{arme.Apres}", `
	local i = string.find(tools, motif, 1, true)
	assert(i, `Config/Tools : arme {arme.Apres} introuvable`)
	local fin = string.find(tools, "\n", i, true)
	local ligne = `\t\{ Id = "{arme.Id}", Order = {arme.Order or 99}, DisplayName = "{arme.Id}", Power = {arme.Power}, Price = {arme.Prix[1]}, TargetZones = \{ {arme.Zone}, {arme.Zone} \}, HitAnimation = "HitWindow", HitAnimations = \{\}, Asset = nil \}, -- sim-v1 : arme candidate, en mémoire seulement\n`
	sources["Config/Tools"] = string.sub(tools, 1, fin) .. ligne .. string.sub(tools, fin + 1)
	-- Config/Economy : TABLE_1, TABLE_2, puis les prix du poids V2 (table 2 bis), dans cet ordre dans le fichier.
	sources["Config/Economy"] = remplace(sources["Config/Economy"], "ToolPrices = { Fists = 0,", function(k)
		return `ToolPrices = \{ Fists = 0, {arme.Id} = {arme.Prix[k]},`
	end, 3, "Config/Economy")
end

local function patchFeatures(sources, noms)
	local texte = sources["Config/Features"]
	for _, nom in noms do
		-- Déjà allumé dans le jeu (la candidate est entrée en PROD) : rien à changer ; sinon on l'allume.
		if string.find(texte, `\n\t{nom} = true,`, 1, true) == nil then
			texte = remplace(texte, `\n\t{nom} = false,`, `\n\t{nom} = true,`, 1, "Config/Features")
		end
	end
	sources["Config/Features"] = texte
end

-- Générateur reproductible (même suite que tools/ironix/equilibrage/simulateur_bt), au format de Random de Roblox.
function Jeu.Graine(seed)
	local state = (math.floor(seed) * 7919) % 2147483646 + 1
	local r = { Tirages = nil }
	function r.NextNumber(self, a, b)
		state = (state * 48271) % 2147483647
		local x = state / 2147483647
		if self.Tirages then
			table.insert(self.Tirages, x)
		end
		if a ~= nil then
			return a + (b - a) * x
		end
		return x
	end
	function r.NextInteger(self, a, b)
		return a + math.floor(self:NextNumber() * (b - a + 1))
	end
	return r
end

-- options : { Env = "v1" | "dev" | "prod", Arme = arme candidate ou nil }
function Jeu.Monde(options)
	options = options or {}
	-- Ce fichier tourne dans l'environnement que lui donne charge() : SOURCES et game sont ceux du fichier assemblé,
	-- changés sur place (table globale de getfenv(0)).
	local G = getfenv(0)
	table.clear(SOURCES)
	for k, v in ORIGINAL do
		SOURCES[k] = v
	end
	oublieModules()
	G.game = nil
	local env = options.Env or "v1"
	if env == "dev" then
		local GameEnv = charge("Config/GameEnv")
		G.game = { GameId = GameEnv.DevGameId }
		oublieModules()
	elseif env == "v1" then
		local noms = {}
		for _, row in Jeu.BouquetV1 do
			table.insert(noms, row[1])
		end
		patchFeatures(SOURCES, noms)
	end
	if options.Arme then
		ajouteArme(SOURCES, options.Arme)
	end

	local J = { Env = env, Arme = options.Arme }
	for _, nom in { "Features", "GameEnv", "Economy", "Balance", "Zones", "Tools", "Cosmetics", "Upgrades", "ShopGrowth", "Training", "Bubbles", "Night", "Offline", "Pawn", "Rarities", "ShelfBoxes", "ShelfOpen", "Items", "Mutations", "Formulas", "Rewards", "Weight" } do
		J[nom] = charge("Config/" .. nom)
	end
	J.ItemWeight = charge("ItemWeight")
	J.OpenLuck = charge("OpenLuck")
	J.EconomyProfile = charge("EconomyProfile")
	J.Format = charge("Format")
	local B = J.Balance

	-- État des interrupteurs vus par les modules (ce qui compte, pas la ligne du fichier).
	J.Etat = {
		EconomyVersion = J.Economy.Version,
		WeightIncomeV2 = J.Economy.WeightIncomeV2,
		CatalogueV3 = J.Rarities.CatalogV3,
		LuckModelV2 = J.OpenLuck.V2,
		LuckAdditive = J.OpenLuck.Additive,
		RebirthAllowed = J.Economy.RebirthAllowed,
	}

	-- Prix et listes, tels que les modules les donnent (table active appliquée par-dessus).
	J.TapisCouts = J.Upgrades.ById.Treadmill.Costs -- prix du niveau enregistré l+1 (index l+1)
	J.TapisMax = J.Upgrades.ById.Treadmill.MaxLevel
	local d = J.Upgrades.ById.DisplaySlots.Costs
	-- Présentoirs : 4 au départ, 4 au rez-de-chaussée (DisplaySlots 1 à 4), puis l'étage (ShopGrowth.Floor2.Cost) et
	-- ses 8 places (Floor2.Costs) ; même lecture que le simulateur d'a497/a513.
	J.Presentoirs = { d[1], d[2], d[3], d[4], J.ShopGrowth.Floor2.Cost }
	for _, c in J.ShopGrowth.Floor2.Costs do
		table.insert(J.Presentoirs, c)
	end
	J.Armes = J.Tools.List
	J.Auras = J.Cosmetics.Auras
	J.Trails = J.Cosmetics.Trails
	J.ColisParNuit = {}
	for z, zone in J.Zones do
		J.ColisParNuit[z] = #zone.Stores * B.Heist.ShelfSlots
	end

	function J.Gain(level)
		return J.Formulas.TreadmillGain(level)
	end
	function J.Marche(shown)
		return J.Formulas.WalkSpeed(shown, 1)
	end

	-- Casse d'une vitrine PNJ de la zone, comme WindowService : un coup toutes les 1/MaxHitsPerSecond s (le premier à
	-- t = 0 lance le chrono de police), régénération continue RegenPerSecond × PV max par seconde entre deux coups,
	-- PV max à nouveau si le chrono (BreakTimer) passe. `degats` = dégâts d'un coup de toute l'équipe réunie par coup
	-- (n joueurs = n coups au même instant). Renvoie le nombre de coups (de l'équipe), l'instant du dernier, la marge.
	function J.Casse(zone, degats, joueurs)
		joueurs = joueurs or 1
		local Z = J.Zones[zone]
		local hp, max = Z.WindowHP, Z.WindowHP
		local dt = 1 / B.Hit.MaxHitsPerSecond
		local regen = B.Window.RegenPerSecond * max * dt
		local t, coups = 0, 0
		while t < B.Window.BreakTimer - 1e-9 do
			if coups > 0 then
				hp = math.min(max, hp + regen)
			end
			for _ = 1, joueurs do
				hp -= degats
				coups += 1
				if hp <= 0 then
					return coups, t, B.Window.BreakTimer - t
				end
			end
			t += dt
		end
		return nil, nil, nil
	end

	-- Chance d'une ouverture (StoreHeistService.drawLuck / drawLuckV2) : spec = { Personal, Server, Skill } (achetée).
	local function luckOf(rng, spec)
		spec = spec or {}
		local O = J.OpenLuck
		local bought = O.Bought({ Server = spec.Server, Skill = spec.Skill, Personal = spec.Personal })
		local entries = J.ShelfOpen.LuckTable
		if O.V2 and bought > 1 then
			entries = O.LuckTable(J.ShelfOpen.LuckTable, bought)
		end
		local total = 0
		for _, e in entries do
			total += math.max(e.Weight, 0)
		end
		local roll, drawn = rng:NextNumber() * total, 1
		for _, e in entries do
			local w = math.max(e.Weight, 0)
			if w > 0 then
				drawn = math.max(e.Luck, 1)
				if roll < w then
					break
				end
				roll -= w
			end
		end
		if O.V2 then
			return O.Combine({ Table = drawn, Server = spec.Server, Skill = spec.Skill, Personal = spec.Personal }), spec.Server
		end
		return O.Combine({ Table = drawn, Server = spec.Server, Skill = spec.Skill }), spec.Server
	end

	local function pickIn(list, rng)
		local total = 0
		for _, row in list do
			total += row[2]
		end
		local roll, last = rng:NextNumber() * total, nil
		for _, row in list do
			if row[2] > 0 then
				last = row[1]
				if roll < row[2] then
					return row[1]
				end
				roll -= row[2]
			end
		end
		return last
	end
	local function ordered(weights)
		local list = {}
		for _, rarity in J.Rarities.List do
			local w = weights[rarity.Id]
			if w and w > 0 then
				table.insert(list, { rarity.Id, w })
			end
		end
		return list
	end
	local function incomeOf(itemId, mutation, kg)
		return J.Formulas.RoundIncome(J.Formulas.ItemIncome(itemId) * J.Mutations.IncomeMultiplier(mutation, kg))
	end
	J.IncomeOf = incomeOf

	-- Un colis ordinaire volé sur un rayon de la zone (StoreHeistService : drawRarity à la mise en rayon, chance à
	-- l'ouverture, rareté de l'objet, objet, mutation, poids). Tous les tirages viennent de `rng`.
	function J.Colis(zone, rng, spec)
		local odds = J.ShelfBoxes.ZoneOdds[zone]
		local server = J.OpenLuck.Bought({ Server = (spec or {}).Server })
		if J.OpenLuck.V2 and server > 1 then
			odds = J.OpenLuck.StockOdds(odds, J.Rarities.List, server)
		end
		local box = pickIn(ordered(odds), rng)
		local luck = luckOf(rng, spec)
		local rarity = pickIn(ordered(J.ShelfBoxes.ContentWeights(box, luck, zone)), rng)
		local item = J.Items.Pick(zone, rarity, rng)
		assert(item, `aucun objet {rarity} en zone {zone}`)
		local mutation = if J.OpenLuck.V2 and server > 1 then J.Mutations.Roll(rng, server) else J.Mutations.Roll(rng)
		local kg = J.ItemWeight.Roll(rng, luck)
		return { Id = item.Id, Rarete = rarity, Ordre = J.Rarities.ById[rarity].Order, Zone = item.Zone or zone, Caisse = box, Chance = luck, Kg = kg, Mutation = mutation, Revenu = incomeOf(item.Id, mutation, kg) }
	end

	-- Cadeau « colis de rareté » (RewardService.give, Kind = Box avec BoxRarity → UnboxService.GiveBoxRarityItem) :
	-- zone = max(meilleure zone des objets, MinZone, ShelfBoxes.FirstZone[rareté]) ; rareté tirée dans
	-- ContentWeights(caisse, 1, zone) au-dessus du plancher ; objet ; mutation ; AUCUN poids posé (l'objet a le poids
	-- de référence, ItemWeight.Effective(nil) : ×1).
	function J.Cadeau(reward, bestZone, rng)
		local boxRarity = reward.BoxRarity
		local zone = math.max(bestZone, reward.MinZone or 1, J.ShelfBoxes.FirstZone[boxRarity])
		local floor = J.Rarities.ById[boxRarity].Order
		local weights = J.ShelfBoxes.ContentWeights(boxRarity, 1, zone)
		for _, rarity in J.Rarities.List do
			if rarity.Order < floor then
				weights[rarity.Id] = nil
			end
		end
		local rarity = pickIn(ordered(weights), rng) or boxRarity
		local item = J.Items.Pick(zone, rarity, rng) or J.Items.Pick(zone, boxRarity, rng)
		local mutation = J.Mutations.Roll(rng)
		return { Id = item.Id, Rarete = item.Rarity, Ordre = J.Rarities.ById[item.Rarity].Order, Zone = item.Zone or zone, Caisse = boxRarity, Chance = 1, Kg = nil, Mutation = mutation, Revenu = incomeOf(item.Id, mutation, nil), ZoneTiree = zone }
	end

	return J
end

return Jeu
