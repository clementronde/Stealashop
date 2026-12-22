--!nocheck
-- Étude du 22/12 : ajoute en mémoire les zones 7 à 12 au texte des VRAIS modules de Config, puis rend un monde de sim-v1.
-- Chaque texte remplacé doit exister une seule fois dans src/ : si Config a bougé, l'étude s'arrête en le disant.
local Monde = {}

local function remplace(cle, ancien, nouveau)
	local texte = SOURCES[cle]
	local i, j = string.find(texte, ancien, 1, true)
	assert(i, `{cle} : « {ancien} » introuvable`)
	assert(string.find(texte, ancien, j + 1, true) == nil, `{cle} : « {ancien} » plusieurs fois`)
	SOURCES[cle] = string.sub(texte, 1, i - 1) .. nouveau .. string.sub(texte, j + 1)
end
Monde.Remplace = remplace

-- « Secret de zone » : le changement exact proposé pour Config/Items et Shared/ItemOdds (note, question 3).
function Monde.SecretDeZone()
	local I = "Config/Items"
	remplace(I, `local ZONE_RARITIES: \{ Rarities.RarityId } = \{ "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic" }`, `local ZONE_RARITIES: \{ Rarities.RarityId } = \{ "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine" }`)
	-- La zone 6 garde le Secret toutes zones (Toilettes en or) : aucune ligne à elle, permis.
	remplace(I, "assert(drawable == nil or #drawable > 0, `Config.Items : aucun objet {rarityId} tirable en zone {zone}`)", "assert(drawable == nil or #drawable > 0 or rarityId == \"Secret\" or rarityId == \"Divine\", `Config.Items : aucun objet {rarityId} tirable en zone {zone}`)")
	remplace(I, "	table.insert(SECRETS, JAPAN_SECRET)\n", "")
	remplace(I, "	CATALOG_V3[7] = { JAPAN_V3 }\n", "	table.insert(JAPAN_V3.Items, JAPAN_SECRET)\n	CATALOG_V3[7] = { JAPAN_V3 }\n")
	remplace(I, "	local list: { Item }? = AllZones[rarity]\n", "	local zoned = if ByZone[zone] then ByZone[zone][rarity] else nil\n	local list: { Item }? = if zoned ~= nil and #zoned > 0 then zoned else AllZones[rarity]\n")
	remplace("ItemOdds", "	local all = Items.AllZones[item.Rarity]\n	if all then", "	local all = Items.AllZones[item.Rarity]\n	if all and item.Zone == nil then")
end

local TAILLES = { [7] = 265, [8] = 280, [9] = 295, [10] = 310, [11] = 325, [12] = 340 }

-- o = { Valeurs, Derniere (7 à 12), Equipe }
function Monde.Zones(v, derniere, equipe)
	remplace("Config/Features", "\n	Zone7 = false,", "\n	Zone7 = true,")
	Monde.SecretDeZone()
	-- Raretés : la ligne de la zone 7 ; zone 12 : le Divin à la place du Secret.
	local odds, catalogue, zones = {}, {}, {}
	for z = 8, derniere do
		local lot = if z == 12 then "Divine" else "Secret"
		table.insert(odds, `	ZONE_ODDS[{z}] = \{ Epic = 38.9, Legendary = 36.4, Mythic = 24.235, {lot} = 0.465 }`)
		local objets = {}
		for i, r in { "Epic", "Epic", "Epic", "Epic", "Legendary", "Legendary", "Legendary", "Legendary", "Mythic", "Mythic", "Mythic", lot } do
			table.insert(objets, `\{ Id = "Z{z}_Objet{i}", Name = "Z{z} {i}", Rarity = "{r}" }`)
		end
		table.insert(catalogue, `	do local c: CategoryEntry = \{ Id = "Zone{z}", Name = "Zone {z}", Items = \{ {table.concat(objets, ", ")} } } CATALOG_V3[{z}] = \{ c } LAYOUT_V3[{z}] = themedZone(c, \{}) end`)
		table.insert(zones, `	table.insert(List, \{ Index = {z}, Theme = "Zone {z}", Stores = \{ "A", "B" }, StoreIds = \{ "A{z}", "B{z}" }, SpeedRequired = {v.Speed[z]}, EcoSpeedRequired = {v.Speed[z]}, Kit = \{ "{v.Arme[z][1]}", "Royal" }, ReturnDistance = 569, BaseIncome = 1 })`)
	end
	remplace("Config/Rarities", "	ZONE_ODDS[7] = { Epic = 38.9, Legendary = 36.4, Mythic = 24.235, Secret = 0.465 }", "	ZONE_ODDS[7] = { Epic = 38.9, Legendary = 36.4, Mythic = 24.235, Secret = 0.465 }\n" .. table.concat(odds, "\n"))
	remplace("Config/Items", "	LAYOUT_V3[7] = themedZone(JAPAN_V3, {})\n", "	LAYOUT_V3[7] = themedZone(JAPAN_V3, {})\n" .. table.concat(catalogue, "\n") .. "\n")
	-- Trouvé par l'étude : Config/Items ne lit que 3 caractères du préfixe, « Z10_ » est refusé au chargement.
	remplace("Config/Items", "assert(string.sub(entry.Id, 1, 3) == `Z{zone}_`,", "assert(string.sub(entry.Id, 1, #`Z{zone}_`) == `Z{zone}_`,")
	local Z = "Config/Zones"
	remplace(Z, "EcoSpeedRequired = 3_200_000_000_000_000,", `EcoSpeedRequired = {v.Speed[7]},`)
	remplace(Z, `Kit = \{ if Tools.ById.MagmaHammer ~= nil then "MagmaHammer" else "AngleGrinder", "Royal" },`, `Kit = \{ "{v.Arme[7][1]}", "Royal" },`)
	remplace(Z, "local TEAM_FROM_ZONE = 6\n", table.concat(zones, "\n") .. "\nlocal TEAM_FROM_ZONE = 6\n")
	if equipe == "solo" then
		remplace(Z, "(if index == #List or index >= TEAM_FROM_ZONE then", "(if index == TEAM_FROM_ZONE then")
	end
	-- Tapis : un niveau par zone.
	local E = "Config/Economy"
	local couts = {}
	for z = 7, derniere do
		table.insert(couts, tostring(v.Tapis[z]))
	end
	remplace(E, "	TreadmillMaxLevel = 24,", `	TreadmillMaxLevel = {24 + #couts},`)
	remplace(E, "220e12, 330e12, 500e12 },", `220e12, 330e12, 500e12, {table.concat(couts, ", ")} },`)
	remplace(E, "1.1e15, 1.65e15, 2.5e15 },", `1.1e15, 1.65e15, 2.5e15, {table.concat(couts, ", ")} },`)
	-- Trails.
	local prix, lignes = {}, {}
	for z = 7, derniere do
		table.insert(prix, `Z{z}Trail = {v.Trail[z][2]}`)
		table.insert(lignes, `	\{ Id = "Z{z}Trail", Kind = "Trail", Order = {15 + z}, DisplayName = "Z{z}", Multiplier = {v.Trail[z][1]}, Price = 1e12, TargetZones = \{ {z}, {z} }, Texture = "FX_Trail_Z{z}", Color = Color3.fromRGB(1, 1, 1) },`)
	end
	for _, ancien in { "BlackHole = 960_000_000,", "BlackHole = 880e12,", "BlackHole = 4.4e15," } do
		remplace(E, ancien, `{ancien} {table.concat(prix, ", ")},`)
	end
	SOURCES["Config/Cosmetics"] = string.gsub(SOURCES["Config/Cosmetics"], "(\t{ Id = \"BlackHole\"[^\n]*\n)", function(l) return l .. table.concat(lignes, "\n") .. "\n" end, 1)
	-- Armes : celles du jeu (prix changé) ou neuves.
	local neuves, prixNeufs, ajout = {}, {}, {}
	for z = 7, derniere do
		local id, puissance, cout = v.Arme[z][1], v.Arme[z][2], v.Arme[z][3]
		if id == "Chainsaw" then
			remplace(E, "Chainsaw = 23e15,", `Chainsaw = {cout},`)
		elseif id == "MagmaHammer" then
			remplace(E, "MagmaHammer = 90e15 }", `MagmaHammer = {cout} }`)
		else
			table.insert(neuves, `	\{ Id = "{id}" :: any, Order = {21 + #neuves + 1}, DisplayName = "{id}", Power = {puissance}, Price = 1, TargetZones = \{ {z}, {z} }, HitAnimation = "HitWindowHeavy", HitAnimations = \{}, Asset = nil },`)
			table.insert(prixNeufs, `{id} = {cout}`)
		end
	end
	if #neuves > 0 then
		SOURCES["Config/Tools"] = string.gsub(SOURCES["Config/Tools"], "(\t{ Id = \"MagmaHammer\"[^\n]*\n)", function(l) return l .. table.concat(neuves, "\n") .. "\n" end, 1)
		SOURCES[E] = string.gsub(SOURCES[E], "ToolPrices = { Fists = 0,", function(l) return `{l} {table.concat(prixNeufs, ", ")},` end)
	end
end

-- Le joueur de sim-v1 : équipe à la zone 6 seulement (ou dès la zone 6), bonus de zone braquée, relevés de fin d'étape.
function Monde.Joueur(equipe, bonus)
	local P = "Outil/joueur"
	remplace(P, "return zone == zoneCount and J.Balance.WindowHP.LastZoneTeamSize > 1", if equipe == "solo" then "return zone == 6" else "return zone >= 6")
	remplace(P, "return J.Gain(s.level) * p.Gain", `local n = 0 for z = 6, zoneCount do if out.Z[z].PremierBraquage then n += 1 end end\n		return J.Gain(s.level) * p.Gain * {bonus} ^ n`)
	remplace(P, "				out.Z[target].Ouverte = s.t\n", "				out.Z[target].Ouverte = s.t\n				out.Z[target].RevenuAvant = income()\n				out.Z[target].ArgentAvant = s.cash\n")
	-- Une zone par semaine (HEBDO) : la zone z (7 et plus) n'ouvre qu'à o.Sortie[z] s de jeu ; en attendant, le joueur
	-- continue (tapis, braquages) comme si la vitesse manquait.
	remplace(P, "			elseif shown() >= need and s.cash >= kitCost then", "			elseif shown() >= need and s.cash >= kitCost and (o.Sortie == nil or s.t >= (o.Sortie[target] or 0)) then")
	-- Trajets mesurés.
	remplace(P, "local Z = J.Zones[zone]\n		local walk = J.Marche(shown())", "local Z = { ReturnDistance = (o.Trajets and o.Trajets[zone]) or J.Zones[zone].ReturnDistance, AdvisedDamage = J.Zones[zone].AdvisedDamage }\n		local walk = J.Marche(shown())")
	if OPTIONS.Ordre == "armedabord" then
		-- L'arme de l'étape avant tout tapis ou trail, dès que la zone est ouverte.
		remplace(P, "			if choice ~= nil and s.cash >= choice.Price then", "			if target >= 7 and choice ~= nil and kitCost > 0 then\n				if s.cash >= kitCost then\n					local _, ti = kit(target)\n					buy(\"Arme\", J.Armes[ti].Id, kitCost)\n					s.tools[ti] = true\n					s.auras[#J.Auras] = true\n					bought = true\n				end\n			elseif choice ~= nil and s.cash >= choice.Price then")
	end
end

-- Colis tiré comme le jeu d'aujourd'hui (Luck P3, sans boost, `reussites` au crochetage sur 4), au lieu du ×N tiré.
function Monde.LuckP3(J, reussites)
	local P3 = charge("LuckP3")
	local lucks = P3.Lucks(1, reussites, 4)
	local poids = P3.WeightLuck(lucks.Weight)
	local function tire(weights, rng)
		local total, dernier = 0, nil
		for _, r in J.Rarities.List do
			total += math.max(weights[r.Id] or 0, 0)
		end
		local roll = rng:NextNumber() * total
		for _, r in J.Rarities.List do
			local w = math.max(weights[r.Id] or 0, 0)
			if w > 0 then
				dernier = r.Id
				if roll < w then
					return r.Id
				end
				roll -= w
			end
		end
		return dernier
	end
	function J.Colis(zone, rng, _spec)
		local box = tire(J.ShelfBoxes.ZoneOdds[zone], rng)
		local rarity = tire(P3.ContentWeights(box, lucks.Rarity, zone), rng)
		local item = J.Items.Pick(zone, rarity, rng)
		assert(item, `aucun objet {rarity} en zone {zone}`)
		local mutation = P3.RollEffect(rng, lucks.Mutation, lucks.MutationFloor)
		local kg = J.ItemWeight.Roll(rng, poids)
		return { Id = item.Id, Rarete = rarity, Ordre = J.Rarities.ById[rarity].Order, Zone = item.Zone or zone, Caisse = box, Chance = 1, Kg = kg, Mutation = mutation, Revenu = J.IncomeOf(item.Id, mutation, kg) }
	end
end

-- Trajet réel (studs) moins les 60 studs hub → boutique que le simulateur compte à part : mesures de L-873 (zones 1 à 6),
-- § 4 du plan (zones 7 à 12).
Monde.Distances = { 60, 214, 422, 644, 884, 1168, 1347, 1620, 1907, 2210, 2527, 2860 }
Monde.Tailles = TAILLES
return Monde
