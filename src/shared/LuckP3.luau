--!strict
-- LuckP3 (Cantin, 18/12 ; Features.LuckP3 / LuckP3Dev, éteints ; valeurs : Config/LuckP3 ; étude
-- docs/claude/notes/luck-1812/SYNTHESE.md) : la Luck déterministe des colis de rayon de magasin PNJ. Pur (aucun service,
-- aucun yield) : la même règle pour le tirage du serveur (StoreHeistService.startReveal, drawRarity par
-- OpenLuck.ShelfOdds) et pour l'affichage (Shared/ChanceDetails, Shared/ItemOdds).
--
--   boosts   = Config/LuckP3.CombineBoosts (dose ×3, gamepass ×2, Server Luck, événement, cadeau du groupe : multipliés
--              entièrement, aucun plafond ; lus sur un joueur par OpenLuck.P3Boosts), puis le méga
--              tirage d'un admin multiplié par-dessus par l'appelant ;
--   x        = coefficient du crochetage (par caractéristique, selon les réussites ; sans série : aucune réussite) × boosts ;
--   rareté   : ShelfBoxes.ContentWeights(colis, RarityReference × x, zone), puis les raretés SOUS le colis × x ^ -0,5 (D1) ;
--   poids    : ItemWeight (Roll, TierChances, SizeChance) à la Luck WeightReference × x ;
--   mutation : Config/LuckP3.ServerMutationRule pour chaque effet, le reste = aucune ;
--   rayon    : rareté k crans au-dessus de la plus basse de la zone × Server Luck ^ (0,4 × min(k, 3)) (K3).
-- Plus aucun ×N tiré : deux joueurs aux mêmes boosts et aux mêmes réussites ont exactement les mêmes chances.
-- Interrupteur coupé : personne n'appelle ces fonctions (On() faux), le tirage publié reste tel quel.
--
--   LuckP3.On() -> boolean                              l'interrupteur, lu maintenant (Shared/LiveFeatures, sinon le fichier)
--   LuckP3.Steps() -> number                            tests d'une série complète (Shared/Lockpick.OpenSteps ; 4 sans lui)
--   LuckP3.Coefficient(kind, picks, steps?) -> number   kind = "Rarity" | "Weight" | "Mutation"
--   LuckP3.Boosts(boosts) -> number                     Config/LuckP3.CombineBoosts
--   LuckP3.Lucks(boost, picks, steps?) -> Lucks         { Rarity, Weight, Mutation } : les trois x d'une ouverture
--   LuckP3.ContentWeights(boxRarity, x, zone?) -> { [rareté]: poids }?   rareté de l'objet (poids relatifs)
--   LuckP3.WeightLuck(x) -> number                      Luck à passer à ItemWeight
--   LuckP3.EffectChances(x, server?) -> ({ number }, number)   % de chaque effet (ordre de Mutations.Effects), % d'aucune
--   LuckP3.RollEffect(rng, x, server?) -> Mutation?     un tirage de la mutation d'effet (un seul NextNumber)
--   LuckP3.ShelfOdds(odds, list, factor) -> odds        rareté des colis mis en rayon sous Server Luck `factor`
-- Banc : tools/ironix/bancs/luckp3-banc.

local FEATURE = "LuckP3"

local Config = script.Parent:WaitForChild("Config")
local Rules = require(Config:WaitForChild("LuckP3"))
local Rarities = require(Config:WaitForChild("Rarities")) :: any
local ShelfBoxes = require(Config:WaitForChild("ShelfBoxes")) :: any
local Mutations = require(Config:WaitForChild("Mutations")) :: any

export type Lucks = { Rarity: number, Weight: number, Mutation: number }

local LuckP3 = {}

local function finite(value: any): boolean
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

-- Module voisin de Shared (absent du faux arbre d'un banc : nil).
local function sibling(name: string): any
	local ok, result = pcall(function(): any
		local module = script.Parent:FindFirstChild(name)
		return if module ~= nil then (require(module :: any) :: any) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end

local function fileOn(): boolean
	local ok, on = pcall(function(): boolean
		local features = require(Config:WaitForChild("Features")) :: any
		if features[FEATURE] == true then
			return true
		end
		if features[FEATURE .. "Dev"] ~= true then
			return false
		end
		return (require(Config:WaitForChild("ProductIds")) :: any).IsDev == true
	end)
	return ok and on == true
end

function LuckP3.On(): boolean
	local live = sibling("LiveFeatures")
	if live ~= nil and type(live.On) == "function" then
		local ok, on = pcall(live.On, FEATURE)
		return ok and on == true
	end
	return fileOn()
end

function LuckP3.Steps(): number
	local rule = sibling("Lockpick")
	local ok, steps = pcall(function(): any
		return rule.OpenSteps()
	end)
	return if ok and finite(steps) and steps >= 1 then steps else 4
end

function LuckP3.Coefficient(kind: string, picks: any, steps: number?): number
	local list: { number }? = (Rules.Coefficients :: any)[kind]
	if list == nil or #list == 0 then
		return 1
	end
	local total = if steps ~= nil and finite(steps) and steps >= 1 then steps else LuckP3.Steps()
	local done = if finite(picks) then math.clamp(picks, 0, total) else 0
	-- Position dans la table : 0 réussite = la première valeur, toutes = la dernière ; entre deux valeurs : interpolé.
	local at = 1 + done / total * (#list - 1)
	local low = math.floor(at + 1e-9)
	local high = math.min(low + 1, #list)
	return list[low] + (list[high] - list[low]) * math.max(at - low, 0)
end

function LuckP3.Boosts(boosts: Rules.Boosts): number
	local total = Rules.CombineBoosts(boosts)
	return if finite(total) and total > 0 then total else 1
end

function LuckP3.Lucks(boost: any, picks: any, steps: number?): Lucks
	local b = if finite(boost) and boost > 0 then boost else 1
	return {
		Rarity = LuckP3.Coefficient("Rarity", picks, steps) * b,
		Weight = LuckP3.Coefficient("Weight", picks, steps) * b,
		Mutation = LuckP3.Coefficient("Mutation", picks, steps) * b,
	}
end

function LuckP3.ContentWeights(boxRarity: string, x: number, zone: number?): { [string]: number }?
	local luck = if finite(x) and x > 0 then x else 1
	local weights: { [string]: number }? = ShelfBoxes.ContentWeights(boxRarity, Rules.RarityReference * luck, zone, true)
	local box = Rarities.ById[boxRarity]
	if weights == nil or box == nil or zone == nil then
		return weights -- D1 : rayons de magasin seulement (zone donnée), comme ShelfOpen.ShelfStepUp
	end
	local downgrade = luck ^ -Rules.DowngradeExponent
	for _, rarity in Rarities.List do
		local weight = weights[rarity.Id]
		if weight ~= nil and rarity.Order < box.Order then
			weights[rarity.Id] = weight * downgrade
		end
	end
	return weights
end

function LuckP3.WeightLuck(x: number): number
	return Rules.WeightReference * (if finite(x) and x > 0 then x else 1)
end

function LuckP3.EffectChances(x: number, server: number?): ({ number }, number)
	local luck = if finite(x) and x > 0 then x else 1
	local serverLuck = if server ~= nil and finite(server) and server > 1 then server else 1
	local chances: { number } = {}
	local sum = 0
	for index, entry in Mutations.Effects do
		local chance = Rules.ServerMutationRule(entry.Id, entry.Chance, luck, serverLuck)
		chances[index] = if finite(chance) and chance > 0 then chance else 0
		sum += chances[index]
	end
	if sum > 100 then -- garde-fou : jamais plus de 100 % au total
		for index, chance in chances do
			chances[index] = chance / sum * 100
		end
		sum = 100
	end
	return chances, 100 - sum
end

function LuckP3.RollEffect(rng: Random, x: number, server: number?): { Effect: string }?
	local chances = LuckP3.EffectChances(x, server)
	local roll = rng:NextNumber() * 100
	for index, entry in Mutations.Effects do
		if roll < chances[index] then
			return { Effect = entry.Id }
		end
		roll -= chances[index]
	end
	return nil
end

function LuckP3.ShelfOdds(odds: { [string]: number }, list: { any }, factor: any): { [string]: number }
	local out: { [string]: number } = table.clone(odds)
	if not finite(factor) or factor <= 1 then
		return out
	end
	local lowest: number? = nil
	for index, rarity in list do
		local weight = odds[rarity.Id]
		if weight ~= nil and weight > 0 then
			lowest = lowest or index
			out[rarity.Id] = weight * factor ^ (Rules.ShelfExponent * math.min(index - (lowest :: number), Rules.ShelfMaxSteps))
		end
	end
	return out
end

return table.freeze(LuckP3)
