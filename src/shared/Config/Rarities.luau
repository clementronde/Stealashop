--!strict
-- Raretés, attente d'ouverture et probabilités par type de colis (Partie 1, sections 7.3, 5.6, 5.7 et 2.4).
-- L'Id est la valeur stockée dans la sauvegarde (Boxes[..].Rarity, 9.5), par exemple "Epic".
-- Divine (8e rareté, au-dessus de Secret) : décidée par Clément (doc section 15, 2026-11-08 et
-- 2026-11-12 ; liaison L-106 point 1), couleur #FFE9A8. Ses autres valeurs sont des V0 proposés,
-- absents du doc (table 7.3). Comme le Secret, elle est tirée toutes zones confondues
-- (Items.AllZones). Tant que le catalogue n'a aucun objet Divine, sa chance de tirage reste à 0
-- (BoxOdds, plus bas).

local DeepFreeze = require(script.Parent.DeepFreeze)

-- a486 : table de l'économie à appliquer par-dessus les nombres de ce fichier (Config/Economy.Override : la table 2
-- quand elle est active). nil avec la table 1, ou sans le module (bancs à liste de modules fixe, comme dans
-- Config/Items) : les nombres écrits dans ce fichier, qui SONT la table 1, ne sont jamais remplacés.
local ECO: any = (function(): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("Economy")
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" and type(result.Override) == "table" and type(result.Override.Version) == "number" then
			return result.Override
		end
	end
	return nil
end)()

-- a497 : catalogue d'objets actif, même règle que Config/Items (qui vérifie qu'ils s'accordent) : v3 avec Features.ItemsV3
-- (partout) ou Features.ItemsV3Dev dans le jeu DEV (ProductIds.IsDev) ; sans ces modules (bancs) : v2. Les raretés des
-- zones 1 et 2 suivent le catalogue (ZONE_ODDS_V3, plus bas).
local function optional(name: string): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild(name)
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return {}
end
local FEATURES: any = optional("Features")
local PRODUCT_IDS: any = optional("ProductIds")
local CATALOG_V3: boolean = FEATURES.ItemsV3 == true or (FEATURES.ItemsV3Dev == true and PRODUCT_IDS.IsDev == true)
-- L-771 (12/12) : zone 7 « Japan », avec le catalogue v3 seulement (ses objets n'existent qu'en v3) : Features.Zone7
-- (partout) ou Zone7Dev dans le jeu DEV (ProductIds.IsDev). Seule source de la décision : Config/Zones et Config/Items
-- ajoutent la zone 7 si et seulement si ZoneOdds[7] existe (aucun champ de plus dans ce module). Sans ces modules
-- (bancs) : éteinte.
local ZONE7: boolean = CATALOG_V3 and (FEATURES.Zone7 == true or (FEATURES.Zone7Dev == true and PRODUCT_IDS.IsDev == true))

export type RarityId = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary" | "Mythic" | "Secret" | "Divine"

-- Halo de rareté autour d'un colis porté ou d'un objet exposé (5.6)
export type Halo = "None" | "Light" | "Clear" | "Rays" | "Rainbow" | "Divine"

export type Rarity = {
	Id: RarityId,
	Order: number, -- 1 = Commun … 7 = Secret, 8 = Divine, pour comparer deux raretés
	DisplayName: string,
	DisplayNameUpper: string, -- string.upper ne met pas les lettres accentuées en majuscules
	ColorName: string, -- couleur écrite dans le doc (7.3)
	Color: Color3, -- planche de style de Clément (doc 10.6, MOD-002), validée à deux le 2026-11-06 (liaison L-018)
	Rainbow: boolean, -- couleur animée arc-en-ciel (Secret)
	RainbowColors: { Color3 }?, -- suite de couleurs de l'arc-en-ciel animé (Secret, doc 10.6)
	Income: number, -- vague 76 : $/s de base de la rareté (Formulas.ItemIncome), avant zone, rang, mutation et poids
	OpenDelay: number, -- attente d'ouverture d'un colis PNJ, en secondes
	Halo: Halo,
	FullReveal: boolean, -- storyboard complet (Rare et plus), sinon version courte de 2 s (5.7)
	Confetti: boolean, -- confettis plein écran (Épique et plus)
	Announce: boolean, -- annonce à tout le serveur et animation Celebrate (Légendaire et plus)
	SlowMotion: boolean, -- ralenti et musique unique (Secret, Divine) ; l'arc-en-ciel, c'est Rainbow
}

local List: { Rarity } = {
	{
		Id = "Common",
		Order = 1,
		DisplayName = "Common",
		DisplayNameUpper = "COMMON",
		ColorName = "Gris",
		Color = Color3.fromHex("#B0B7C3"),
		Rainbow = false,
		Income = 1, -- V0 (Cantin et Clément, 19/11)
		OpenDelay = 10,
		Halo = "None",
		FullReveal = false,
		Confetti = false,
		Announce = false,
		SlowMotion = false,
	},
	{
		Id = "Uncommon",
		Order = 2,
		DisplayName = "Uncommon",
		DisplayNameUpper = "UNCOMMON",
		ColorName = "Vert",
		Color = Color3.fromHex("#2FE08F"), -- vert menthe : ne disparaît pas sur l'herbe
		Rainbow = false,
		Income = 8, -- V0 (Cantin et Clément, 19/11)
		OpenDelay = 20,
		Halo = "Light",
		FullReveal = false,
		Confetti = false,
		Announce = false,
		SlowMotion = false,
	},
	{
		Id = "Rare",
		Order = 3,
		DisplayName = "Rare",
		DisplayNameUpper = "RARE",
		ColorName = "Bleu",
		Color = Color3.fromHex("#2F9BFF"),
		Rainbow = false,
		Income = 60, -- V0 (Cantin et Clément, 19/11)
		OpenDelay = 45,
		Halo = "Clear",
		FullReveal = true,
		Confetti = false,
		Announce = false,
		SlowMotion = false,
	},
	{
		Id = "Epic",
		Order = 4,
		DisplayName = "Epic",
		DisplayNameUpper = "EPIC",
		ColorName = "Violet",
		Color = Color3.fromHex("#A855F7"),
		Rainbow = false,
		Income = 450, -- V0 (Cantin et Clément, 19/11)
		OpenDelay = 90,
		Halo = "Clear",
		FullReveal = true,
		Confetti = true,
		Announce = false,
		SlowMotion = false,
	},
	{
		Id = "Legendary",
		Order = 5,
		DisplayName = "Legendary",
		DisplayNameUpper = "LEGENDARY",
		ColorName = "Or",
		Color = Color3.fromHex("#FFC21A"),
		Rainbow = false,
		Income = 3_500, -- V0 (Cantin et Clément, 19/11)
		OpenDelay = 3 * 60,
		Halo = "Rays",
		FullReveal = true,
		Confetti = true,
		Announce = true,
		SlowMotion = false,
	},
	{
		Id = "Mythic",
		Order = 6,
		DisplayName = "Mythic",
		DisplayNameUpper = "MYTHIC",
		ColorName = "Rouge",
		Color = Color3.fromHex("#FF3B5C"),
		Rainbow = false,
		Income = 25_000, -- V0 (Cantin et Clément, 19/11)
		OpenDelay = 8 * 60,
		Halo = "Rays",
		FullReveal = true,
		Confetti = true,
		Announce = true,
		SlowMotion = false,
	},
	{
		Id = "Secret",
		Order = 7,
		DisplayName = "Secret",
		DisplayNameUpper = "SECRET",
		ColorName = "Arc-en-ciel animé",
		Color = Color3.fromHex("#FF3B3B"), -- première couleur de l'arc-en-ciel, pour un affichage fixe
		Rainbow = true,
		RainbowColors = {
			Color3.fromHex("#FF3B3B"),
			Color3.fromHex("#FFC21A"),
			Color3.fromHex("#3BE15A"),
			Color3.fromHex("#2F9BFF"),
			Color3.fromHex("#A855F7"),
		},
		Income = 150_000, -- V0 (Cantin et Clément, 19/11)
		OpenDelay = 15 * 60,
		Halo = "Rainbow",
		FullReveal = true,
		Confetti = true,
		Announce = true,
		SlowMotion = true,
	},
	{
		-- L-106 point 1 : Id, couleur et place au-dessus de Secret. Le reste : V0 proposé, absent du doc.
		Id = "Divine",
		Order = 8,
		DisplayName = "Divine",
		DisplayNameUpper = "DIVINE",
		ColorName = "Or pâle",
		Color = Color3.fromHex("#FFE9A8"), -- L-106 : couleur choisie par Clément
		Rainbow = false, -- couleur fixe
		Income = 750_000, -- V0 proposé : ×5 du Secret, comme avant (aucun objet Divine encore)
		OpenDelay = 30 * 60, -- V0 : 30 min, le double du Secret (la suite double presque à chaque palier)
		Halo = "Divine", -- V0 : rayons plus nombreux et plus lumineux que ceux du Secret, or pâle
		FullReveal = true,
		Confetti = true,
		Announce = true,
		SlowMotion = true, -- V0 : même ralenti que le Secret ; son Unbox_Reveal_Divine s'il est livré
	},
}

-- a486 : $/s de base de chaque rareté pris dans la table active de l'économie (table 2 : échelle × 60, Secret à 50B).
if ECO ~= nil then
	for _, rarity in List do
		local income = ECO.Income[rarity.Id]
		assert(type(income) == "number", `Config/Rarities : Income de {rarity.Id} absent de Config/Economy`)
		rarity.Income = income
	end
end

-- a497 : règle de zone du revenu de la table active (Config/Economy.IncomeRule ; voir IncomeRules plus bas).
export type ZoneRule = { ZoneFactor: number, NoZone: number, ExclusiveZone: number }
local INCOME_ZONE_RULE: ZoneRule? = nil
if ECO ~= nil and type(ECO.IncomeRule) == "table" then
	local rule = ECO.IncomeRule
	assert(type(rule.ZoneFactor) == "number" and rule.ZoneFactor > 0, "Config/Rarities : IncomeRule.ZoneFactor illisible")
	assert(type(rule.NoZone) == "number" and type(rule.ExclusiveZone) == "number", "Config/Rarities : IncomeRule.NoZone ou ExclusiveZone illisible")
	INCOME_ZONE_RULE = { ZoneFactor = rule.ZoneFactor, NoZone = rule.NoZone, ExclusiveZone = rule.ExclusiveZone }
end

local ById: { [string]: Rarity } = {}
for _, rarity in List do
	ById[rarity.Id] = rarity
end

-- Probabilités de tirage par type de colis, en pour cent (chaque colonne fait 100).
-- BoxOdds[BoxTier][RarityId] = pourcentage.
-- Vague 76 (Cantin et Clément, 19/11) : les rayons des magasins n'ont plus de types de colis (rareté du colis tirée
-- dans Rarities.ZoneOdds). Cette table ne sert plus qu'aux colis qui gardent un type : camion, tour de la fortune,
-- colis offerts (récompenses, codes ; UnboxService.GiveItem), aux mêmes chances qu'avant (V0), limitées aux raretés
-- de la zone par ShelfBoxes.OddsFor.
-- a440 : avec Features.ZoneBoxEverywhere, plus aucun de ces colis n'a de type (colis de zone, Shared/ZoneBoxEverywhere) :
-- seule la Config/FortuneTower.RarityOdds la lit encore au chargement, sans s'en servir ; à supprimer avec l'interrupteur.
-- Divine : 0 partout tant que le catalogue n'a aucun objet Divine (Items.AllZones.Divine vide).
-- V0 proposé, absent du doc, à poser quand Clément livre les premiers objets Divine : Luxe = 0,02 %
-- (1 colis Luxe sur 5 000, le dixième du Secret), pris sur Rare (40 → 39,98) ; Standard et Premium 0.
-- Une chance > 0 sans objet ne casserait rien (repli de StoreHeistService et de TruckEventService :
-- la rareté tirable la plus proche en dessous, donc un Secret), mais elle augmenterait en silence la
-- chance du Secret au-delà de la table 7.3 : d'où le 0.
local BoxOdds: { [string]: { [string]: number } } = {
	Standard = { Common = 70, Uncommon = 22, Rare = 7, Epic = 1, Legendary = 0, Mythic = 0, Secret = 0, Divine = 0 },
	Premium = { Common = 35, Uncommon = 35, Rare = 20, Epic = 8, Legendary = 1.8, Mythic = 0.2, Secret = 0, Divine = 0 },
	Luxe = { Common = 0, Uncommon = 25, Rare = 40, Epic = 25, Legendary = 8, Mythic = 1.8, Secret = 0.2, Divine = 0 },
}

-- ZoneOdds[zone][RarityId] = pourcentage (chaque zone fait 100) : rareté du colis d'un emplacement du rayon
-- (StoreHeistService, via ShelfBoxes). Une rareté absente (ou à 0) n'existe pas dans la zone : ni colis, ni objet
-- (ZoneRarities ; Config/Items le vérifie).
-- Raretés de chaque zone : décision de Cantin et Clément (19/11). Pourcentages des COLIS : V0 proposé (Cantin, 20/11 :
-- « Viser l'objet »), calculés pour que la VRAIE part de chaque rareté d'OBJET (colis × contenu limité à la zone et
-- réduit par cran, ShelfOpen.ShelfStepUp, × chance moyenne de LuckTable ; Shared/ItemOdds) suive les repères : la
-- plus basse ≈ la moitié (zone 2 : Peu commun de 1 à 3 %, le reste Commun), celle qui apparaît dans la zone de 1 à
-- 3 %, Mythique de la zone 6 ≈ 0,5 %, Secret de 0,02 à 0,05 % (vérifié par le banc a262).
-- Zone 1 (zone du tuto) : le premier colis du tuto garde son objet Rare garanti (Pot de nouilles, TutorialOnly),
-- imposé à la sortie par l'accroche StoreHeistService.SetContentOverride, que pose TutorialService.
export type ZoneOdds = { [number]: { [string]: number } }

local ZONE_ODDS: ZoneOdds = {
	[1] = { Common = 100 },
	[2] = { Common = 98.4, Uncommon = 1.6 }, -- V0 proposé (Cantin, 20/11), avant : C 97, U 3
	[3] = { Common = 33, Uncommon = 65, Rare = 2 }, -- V0 proposé (Cantin, 20/11), avant : C 62, U 35, R 3
	[4] = { Common = 38.5, Uncommon = 37.5, Rare = 21.2, Epic = 2.8 }, -- V0 proposé (Cantin, 20/11), avant : C 55, U 30, R 12, E 3
	[5] = { Uncommon = 38.7, Rare = 37.5, Epic = 21, Legendary = 2.8 }, -- V0 proposé (Cantin, 20/11), avant : U 55, R 30, E 12, L 3
	[6] = { Rare = 38.9, Epic = 36.4, Legendary = 24.235, Mythic = 0.42, Secret = 0.045 }, -- V0 proposé (Cantin, 20/11), avant : R 55, E 30, L 14,47, M 0,5, S 0,03
}

-- a497 (Cantin, 26/11 ; note a497-note-gains-zone, section 2) : avec le catalogue v3 (Config/Items, LAYOUT_V3 : des
-- Peu communs en zone 1, un Rare en zone 2), les colis des zones 1 et 2 visent : zone 1, 97 % d'objets Communs et 3 % de
-- Peu communs ; zone 2, 80 % de Communs, 19 % de Peu communs et 1 % de Rares (avant : 100 % de Communs, puis 98 / 2).
-- Les zones 3 à 6 ne changent pas. Catalogue v2 : la table plus haut, telle quelle.
if CATALOG_V3 then
	ZONE_ODDS[1] = { Common = 97, Uncommon = 3 }
	-- L-648 puis Cantin 09/12 : la zone 2 (port pirate) garde exactement les chances de l'ancienne zone 2, sans Épique
	-- (la V0 du 08/12, Rare 1,1 et Épique 0,1 pour le Kraken, est abandonnée ; le Kraken passe Rare, Config/Items).
	ZONE_ODDS[2] = { Common = 74, Uncommon = 24.8, Rare = 1.2 }
end
-- L-771 (12/12), V0 : zone 7 « Japan » = la ligne de la zone 6 décalée d'un cran de rareté, comme la zone 5 l'est de la
-- zone 4 (Épique, Légendaire et Mythique prennent les 38,9 / 36,4 / 24,235 % de Rare, Épique et Légendaire en zone 6) ;
-- le Secret, nouveau haut de la zone, prend les 0,465 % du haut de la zone 6 (Mythique 0,42 + Secret 0,045). Pas de Rare :
-- les 12 objets de Clément sont 4 Épiques, 4 Légendaires, 3 Mythiques et le gros lot, Secret (Config/Items). Revenu moyen
-- d'un colis ≈ × 100 de la zone 6, comme d'une zone à la suivante avant (× 100 à × 250).
-- L-1028 (Clément 23/12) : zones 7 à 12, objets pas encore livrés (Config/NewZoneItems). Une rareté sans aucun objet livré donne sa
-- part à celle du dessous (la plus basse : à celle du dessus). nil : aucun objet livré, la zone reste fermée. Tout est livré, ou
-- module absent (bancs) : `odds` tel quel.
local NEW_ZONE_ITEMS: any = optional("NewZoneItems")
local function delivered(zone: number, odds: { [string]: number }): { [string]: number }?
	local category = if NEW_ZONE_ITEMS.Zones then NEW_ZONE_ITEMS.Zones[zone] else nil
	if category == nil then
		return odds
	end
	local has: { [string]: boolean } = {}
	for _, entry in category.Items do
		if not NEW_ZONE_ITEMS.Missing[entry.Id] then
			has[entry.Rarity] = true
		end
	end
	local carried = 0
	local lowest: string? = nil
	for index = #List, 1, -1 do
		local id = List[index].Id
		local value = odds[id]
		if value == nil then
			continue
		elseif has[id] then
			if carried > 0 then
				odds[id] = value + carried
				carried = 0
			end
			lowest = id
		else
			carried += value
			odds[id] = nil
		end
	end
	if lowest == nil then
		return nil
	end
	odds[lowest] += carried
	return odds
end
if ZONE7 then
	ZONE_ODDS[7] = delivered(7, { Epic = 38.9, Legendary = 36.4, Mythic = 24.235, Secret = 0.465 }) :: any
end
-- Cantin 22/12 (note 2026-12-22_calage_zones_7_a_12.md) : zones 8 à 12 (Features.Zone8 à Zone12, et …Dev), la même ligne que
-- la zone 7 ; en zone 12, le gros lot est le premier Divin, à la place du Secret. Une zone n'existe que si la précédente existe
-- (ZoneOdds sans trou) : on s'arrête à la première éteinte.
for zone = 8, 12 do
	local name = `Zone{zone}`
	local on = FEATURES[name] == true or (FEATURES[name .. "Dev"] == true and PRODUCT_IDS.IsDev == true)
	if ZONE_ODDS[zone - 1] == nil or not on then
		break
	end
	ZONE_ODDS[zone] = delivered(zone, { Epic = 38.9, Legendary = 36.4, Mythic = 24.235, [if zone == 12 then "Divine" else "Secret"] = 0.465 }) :: any
end

-- [zone] = raretés de la zone, de la plus basse à la plus haute (List) ; [zone][RarityId] = true.
local ZONE_RARITIES: { [number]: { string } } = {}
local ALLOWED: { [number]: { [string]: boolean } } = {}
-- [RarityId] = première zone où la rareté existe (revenu, Formulas.ItemIncome) ; absente : aucune zone.
local FIRST_ZONE: { [string]: number } = {}
for zone, odds in ZONE_ODDS do
	local list: { string } = {}
	local set: { [string]: boolean } = {}
	for _, rarity in List do
		local value = odds[rarity.Id]
		if type(value) == "number" and value > 0 then
			table.insert(list, rarity.Id)
			set[rarity.Id] = true
			local first = FIRST_ZONE[rarity.Id]
			if first == nil or zone < first then
				FIRST_ZONE[rarity.Id] = zone
			end
		end
	end
	ZONE_RARITIES[zone] = list
	ALLOWED[zone] = set
end
-- L-648 (Cantin, 08/12) : l'Épique de la zone 2 (v3) ne déplace pas la zone de référence de l'Épique (4, celle d'avant) :
-- revenus de la table 1 (Formulas, FirstZone), zone des dons à rareté minimale (UnboxService.GiveItem,
-- GiveBoxRarityItem) et revenus de tous les autres objets inchangés.
if CATALOG_V3 and (FIRST_ZONE.Epic or 4) < 4 then
	FIRST_ZONE.Epic = 4
end

-- Temps de prise d'un colis du rayon (et de l'objet qui en sort) selon la rareté du colis, en secondes : les 0,3, 0,6
-- et 1 s des anciens Standard, Premium et Luxe (vague 76, V0 proposé, a262). Lu par StoreHeistService et HeistController.
local GRAB_TIMES: { [string]: number } = {
	Common = 0.3,
	Uncommon = 0.3,
	Rare = 0.6,
	Epic = 0.6,
	Legendary = 1,
	Mythic = 1,
	Secret = 1,
	Divine = 1,
}
local DEFAULT_GRAB_TIME = 0.3 -- V0 : rareté inconnue

local Rarities = {
	List = List, -- dans l'ordre, de Commun à Divine
	ById = ById,
	BoxOdds = BoxOdds,
	-- Vague 76 : rareté des colis du rayon par zone (voir ZONE_ODDS plus haut) et ce qui s'en déduit.
	ZoneOdds = ZONE_ODDS,
	ZoneRarities = ZONE_RARITIES, -- [zone] = raretés de la zone, de la plus basse à la plus haute
	ZoneAllowed = ALLOWED, -- [zone][RarityId] = true
	FirstZone = FIRST_ZONE, -- [RarityId] = première zone où elle existe
	-- La rareté `rarityId` existe-t-elle dans la zone `zone` (colis et objets) ?
	Allows = function(zone: number, rarityId: string): boolean
		local allowed = ALLOWED[zone]
		return allowed ~= nil and allowed[rarityId] == true
	end,
	GrabTimes = GRAB_TIMES,
	-- Temps de prise d'un colis de rareté `rarityId` (DEFAULT_GRAB_TIME si inconnue).
	GrabTime = function(rarityId: string?): number
		local value = if rarityId then GRAB_TIMES[rarityId] else nil
		return if type(value) == "number" then value else DEFAULT_GRAB_TIME
	end,
	-- Vague 76 (Cantin et Clément, 19/11) : revenu d'un objet (Formulas.ItemIncome) = Income de sa rareté
	-- × (1 + ZoneStep × zones au-dessus de la première zone où la rareté existe, FirstZone)
	-- × (1 + RankStep) ^ (rang dans sa zone et sa rareté − 1, ordre de l'index : Items.Item.Rank).
	-- a497 (Cantin, 26/11) : avec une table de l'économie qui a sa règle de zone (Config/Economy.IncomeRule : la table
	-- 2), ZoneRule remplace ZoneStep : Income de sa rareté (25^rareté) × ZoneFactor^(zone de l'objet − 1) × (1 + RankStep)
	-- ^ (rang − 1) ; un Secret ou un Divin compte en zone NoZone, un objet de la caisse exclusive en zone ExclusiveZone.
	-- nil avec la table 1 (ZoneStep, comme avant).
	IncomeRules = {
		ZoneStep = 0.25, -- V0 (Cantin et Clément, 19/11) : +25 % par zone, ajoutés (pas composés)
		RankStep = 0.1, -- V0 (Cantin et Clément, 19/11) : +10 % par rang, composés
		ZoneRule = INCOME_ZONE_RULE,
	},
	CatalogV3 = CATALOG_V3, -- a497 : catalogue v3 actif (les raretés des zones 1 et 2 le suivent ; Config/Items le vérifie)
}

export type Rarities = typeof(Rarities)

return DeepFreeze(Rarities)
