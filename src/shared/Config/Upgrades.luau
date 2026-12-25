--!strict
-- Améliorations de base achetées sur sa parcelle (Partie 1, sections 7.5 et 7.1).
-- Coût du niveau n = C0 × g^n, où n = niveau déjà possédé (0 pour le premier
-- achat, qui coûte donc C0) : calcul dans Formulas.UpgradeCost.
-- `Id` est la clé de la sauvegarde (Upgrades, 9.5) et de BuyItem (9.4).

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

-- L-086 (2026-11-08) : plus d'établis d'ouverture, les colis s'ouvrent sur les présentoirs.
-- L'amélioration « Workbenches » (UnboxBenches) n'est plus vendue ; son niveau reste dans le profil
-- (Upgrades.UnboxBenches, Types/Profile), sans effet.
-- Rééquilibrage v2 (Cantin, 2026-11-14) : plus de banc. L'amélioration « Weight Bench » (Bench) n'est plus
-- vendue ; son niveau reste dans le profil (Upgrades.Bench), sans effet, comme UnboxBenches.
export type UpgradeId = "Treadmill" | "DisplaySlots"

export type Upgrade = {
	Id: UpgradeId,
	DisplayName: string,
	EffectPerLevel: number,
	MaxLevel: number,
	BaseCost: number, -- C0, prix du 1er niveau
	Growth: number, -- g
	-- Vague 76 (Cantin, 20/11 : prix remis à l'échelle des nouveaux revenus) : Costs[n + 1] = prix du niveau n, à la place
	-- de C0 × g^n quand la liste est là (Formulas.UpgradeCost) ; #Costs = MaxLevel.
	Costs: { number }?,
}

local List: { Upgrade } = {
	-- Tapis (v2 ; note equilibrage-v2-proposition.md, 4.2). Niveau AFFICHÉ = niveau enregistré + 1 : le joueur
	-- commence au niveau 1 (+1 Vitesse par seconde, Cantin) et 19 achats mènent au niveau 20.
	-- Gain = 2^(niveau affiché − 1) par seconde (Cantin ; Formulas.TreadmillGain, Config/Training) : EffectPerLevel
	-- ne sert plus au tapis (0). Prix du passage du niveau affiché L au suivant = 150 × 3,8^(L − 1) (V0 proposés,
	-- réglés au simulateur pour la zone 6 en 7 h 30).
	-- Vague 76 : Costs, V0 proposé (Cantin, 20/11), avant : 150 × 3,8^n (150, 570, 2 166, 8 231, 31 277, 118 853,
	-- 451 640, 1,72 M, 6,52 M, 24,8 M, 94,2 M, 358 M, 1,36 B, 5,17 B, 19,6 B, 74,6 B, 284 B, 1,08 T, 4,09 T) : chaque
	-- niveau × le facteur des revenus de la zone où le joueur moyen l'achète (simulateur), sans jamais baisser.
	{
		Id = "Treadmill",
		DisplayName = "Treadmill",
		EffectPerLevel = 0,
		MaxLevel = 19,
		BaseCost = 150,
		Growth = 3.8,
		Costs = { 150, 570, 2_200, 2_800, 3_600, 4_600, 15_000, 46_000, 140_000, 430_000, 1_300_000, 3_700_000, 14_000_000, 51_000_000, 190_000_000, 700_000_000, 2_600_000_000, 9_600_000_000, 35_000_000_000 },
	},
	-- +1 présentoir, de 4 à 20 (Balance.Display)
	-- Vague 76 : Costs, V0 proposé (Cantin, 20/11), avant : 500 × 2,5^n (500, 1 250, 3 125, 7 813, 19 531, 48 828,
	-- 122 070, 305 176, 762 939, 1,91 M, 4,77 M, 11,9 M, 29,8 M, 74,5 M, 186 M, 466 M), même règle que le tapis.
	{
		Id = "DisplaySlots",
		DisplayName = "Display Stands",
		EffectPerLevel = 1,
		MaxLevel = 16,
		BaseCost = 500,
		Growth = 2.5,
		Costs = { 500, 1_300, 1_600, 2_100, 2_800, 3_600, 4_800, 9_800, 20_000, 42_000, 72_000, 120_000, 300_000, 750_000, 1_800_000, 4_300_000 },
	},
}

-- Module de Config lu s'il est là (bancs à liste de modules fixe : table vide).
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

-- Cantin 22/12 (note 2026-12-22_calage_zones_7_a_12.md, 1.1) : zone 7 allumée (Config/Rarities.ZoneOdds[7]) avec la table 2,
-- un 25e achat : niveau affiché 26, 13 Qa. Éteinte : les niveaux et prix de la table, exactement.
local ZONE7: boolean = ECO ~= nil and type(optional("Rarities").ZoneOdds) == "table" and optional("Rarities").ZoneOdds[7] ~= nil
-- [zone − 6] : un niveau de plus par zone ouverte ; zones 8 à 12 (même note) : 2,5Qi, 75Qi, 850Qi, 8,5Sx, 90Sx.
local ZONE_TREADMILL_COSTS: { number } = { 13_000_000_000_000_000, 2.5e18, 75e18, 850e18, 8.5e21, 90e21 }

-- a486 : niveaux et prix pris dans la table active de l'économie (Config/Economy). Table 2 : tapis à 24 achats (25
-- niveaux affichés, gain × 2 par niveau, 6 crédits par seconde au niveau 1), prix par zone avec un grand saut à l'entrée
-- de chaque zone (niveaux 9, 13 et 17), niveaux 19 à 25 au prix d'une absence complète ; présentoirs refaits.
if ECO ~= nil then
	for _, upgrade in List do
		if upgrade.Id == "Treadmill" then
			assert(type(ECO.TreadmillMaxLevel) == "number" and type(ECO.TreadmillCosts) == "table", "Config/Upgrades : tapis absent de Config/Economy")
			upgrade.MaxLevel = ECO.TreadmillMaxLevel
			upgrade.Costs = ECO.TreadmillCosts
			if ZONE7 then
				local costs: { number } = table.clone(ECO.TreadmillCosts)
				table.move(ZONE_TREADMILL_COSTS, 1, #optional("Rarities").ZoneOdds - 6, #costs + 1, costs)
				upgrade.Costs = costs
				upgrade.MaxLevel = #costs
			end
		elseif upgrade.Id == "DisplaySlots" then
			assert(type(ECO.DisplaySlotCosts) == "table", "Config/Upgrades : présentoirs absents de Config/Economy")
			upgrade.Costs = ECO.DisplaySlotCosts
		end
	end
end

local ById: { [string]: Upgrade } = {}
for _, upgrade in List do
	assert(upgrade.Costs == nil or #upgrade.Costs == upgrade.MaxLevel, `Config.Upgrades : {upgrade.Id}, Costs doit avoir MaxLevel prix`)
	ById[upgrade.Id] = upgrade
end

-- Gain de Speed par seconde des tapis des zones 7 à 12 ([niveau affiché], lu par Formulas.TreadmillGain à la place du × 2 par
-- niveau). Cantin, 22/12 au soir : plus de bonus × 3 par zone braquée, la Speed vient des tapis et des trails ; ces gains portent
-- donc aussi l'ancien × 3 (environ × 6 par niveau). V0 réglées au simulateur (sim-v1/etudes/tapis-2212) pour garder les heures
-- d'arrivée de la note 2026-12-22_calage_zones_7_a_12.md.
local ZONE_TREADMILL_GAINS: { number } = { 550e6, 3.2e9, 18e9, 100e9, 600e9, 4e12 } -- [zone − 6]
local TreadmillLevelGains: { [number]: number }? = if ZONE7 then {} else nil
if TreadmillLevelGains ~= nil then
	for zone = 7, #optional("Rarities").ZoneOdds do
		TreadmillLevelGains[zone + 19] = ZONE_TREADMILL_GAINS[zone - 6]
	end
end

-- Modèle du tapis de la parcelle selon le niveau de l'amélioration Treadmill (liaison L-082, L-093 point 3
-- et L-097 point 2 ; MachineVariantService). « Base » = le tapis posé par Clément dans la parcelle ; les
-- autres sont des copies de ReplicatedStorage/Assets/Plots/PLOT_Treadmill_<Variante>.
-- Ordre validé par Clément (L-097, 2026-11-11). Pour un nouveau tapis (Jungle, Pirate, Samurai…),
-- l'ajouter à la fin : il arrive TreadmillTierEvery niveaux après le précédent (au-delà de MaxLevel 20,
-- il faut monter MaxLevel ou baisser le pas).
-- Palier du niveau AFFICHÉ n (v2 : niveau enregistré + 1) = TreadmillVariants[floor(n / TreadmillTierEvery) + 1],
-- le dernier au-delà. Un palier toutes les 2 améliorations : Base au niveau 1, Silver aux niveaux 2 et 3…
-- Void au niveau 20, le dernier (note v2, 4.2).
-- a486 : avec la table 2 de l'économie (25 niveaux), les niveaux 21 à 25 gardent Void (MachineVariantService borne
-- l'indice à la liste).
local TreadmillTierEvery = 2
local TreadmillVariants: { string } = {
	"Base",
	"Silver",
	"Gold",
	"CashRegister",
	"Police",
	"LaserVault",
	"Ice",
	"Toxic",
	"Candy",
	"Fire",
	"Void",
}

-- L-539 (Clément, 28/11) : tapis Casino, à la fin (V0 de la liaison), derrière Features.TreadmillCasino (partout) ou
-- TreadmillCasinoDev (jeu DEV et TEST, ProductIds.IsDev) ; coupé : les 11 tapis ci-dessus, exactement. Modules lus s'ils
-- sont là (bancs à liste de modules fixe : coupé), comme Config/TreadmillFX. Au palier suivant Void : avec la table 1
-- (MaxLevel 19, niveau affiché 20 au plus), jamais atteint ; avec la table 2 (MaxLevel 24), niveaux affichés 22 à 25.
local Features: any = optional("Features")
local ProductIds: any = optional("ProductIds")
local TreadmillCasino = Features.TreadmillCasino == true
	or (Features.TreadmillCasinoDev == true and ProductIds.IsDev == true)
if TreadmillCasino then
	table.insert(TreadmillVariants, "Casino")
end

-- Cantin 22/12 : à partir du niveau affiché 26, un modèle de tapis par niveau : [niveau affiché] = variante
-- (PLOT_Treadmill_<Variante>) ; pas encore livrée, ou niveau sans modèle : la dernière livrée avant lui, sinon le dernier
-- palier ci-dessus (MachineVariantService). Noms de Clément (L-1016, 23/12). nil zone 7 éteinte ; zones 8 à 12 : une fois ouvertes.
local TreadmillLevelVariants: { [number]: string }? = if ZONE7 then { [26] = "Japan" } else nil
if TreadmillLevelVariants ~= nil then
	for index, variant in { "Hamster", "Forge", "Egypt", "Castle", "Turtle" } do
		if optional("Rarities").ZoneOdds[index + 7] ~= nil then
			TreadmillLevelVariants[index + 26] = variant
		end
	end
end

-- L-1016 (Clément, 23/12, notes/2026-12-23_valide_matin/tapis_regle_25_niveaux.md) : ses tapis de 1 à 25, [niveau affiché] =
-- variante, dans les niveaux où le tapis d'avant ne changeait pas (les paliers ci-dessus gardent leur premier niveau). Pas encore
-- posé : le tapis du niveau d'avant. Features.TreadmillNewModels / …Dev, lu par l'appelant.
local TreadmillNewVariants: { [number]: string } = {
	[3] = "Supermarket",
	[5] = "Ring",
	[7] = "Pizzeria",
	[9] = "Bowling",
	[11] = "Garage",
	[13] = "Sorting",
	[15] = "FireTruck",
	[17] = "Cinema",
	[19] = "Concert",
	[21] = "UFO",
	[23] = "MoneyPress",
	[24] = "Vault",
	[25] = "SkyMall",
}

-- L-1050 point 17 (Clément 25/12 : « les nouveaux viennent après le dernier tapis de la PROD, pour que ceux qui l'ont déjà en aient
-- d'autres à acheter » ; Features.TreadmillNewLast / …Dev, lu au chargement) : le dernier palier de la PROD commence au niveau 22
-- (Casino ; 20, Void, sans lui). Jusque-là, les tapis de la PROD, un tous les deux niveaux ; les nouveaux ensuite : 23, 24, 25, puis ceux
-- des zones (26 à 31). Les dix autres attendent des niveaux de plus (prix et gains : Cantin). Coupé : la table ci-dessus.
if Features.TreadmillNewLast == true or (Features.TreadmillNewLastDev == true and ProductIds.IsDev == true) then
	local lastOld = (#TreadmillVariants - 1) * TreadmillTierEvery
	for level = 1, lastOld do
		TreadmillNewVariants[level] = nil
	end
end

-- Le tapis du niveau affiché `shown` (seule règle : MachineVariantService et l'image d'UnlockBannerController). On descend depuis
-- `shown` : le premier niveau qui a son propre modèle livré (`delivered`), sinon le palier dès son premier niveau.
local function TreadmillVariantFor(shown: number, newModels: boolean, delivered: (variant: string) -> boolean): string
	local every, last = math.max(1, TreadmillTierEvery), #TreadmillVariants
	local tier = math.clamp(shown // every + 1, 1, last)
	local levels: { [number]: string } = TreadmillLevelVariants or {}
	for level = shown, (tier - 1) * every, -1 do
		local own = levels[level] or (if newModels then TreadmillNewVariants[level] else nil)
		if own ~= nil and delivered(own) then
			return own
		end
	end
	return TreadmillVariants[tier]
end

local Upgrades = {
	List = List,
	ById = ById,
	TreadmillTierEvery = TreadmillTierEvery,
	TreadmillVariants = TreadmillVariants,
	TreadmillLevelVariants = TreadmillLevelVariants,
	TreadmillNewVariants = TreadmillNewVariants,
	TreadmillVariantFor = TreadmillVariantFor,
	TreadmillLevelGains = TreadmillLevelGains,
}

export type Upgrades = typeof(Upgrades)

return DeepFreeze(Upgrades)
