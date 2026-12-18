--!strict
-- LuckP3 (Cantin, 18/12 ; Features.LuckP3 / LuckP3Dev ; valeurs : Config/LuckP3 ; études
-- docs/claude/notes/luck-1812/SYNTHESE.md et ADDITIF.md) : la Luck déterministe des colis de rayon de magasin PNJ. Pur
-- (aucun service, aucun yield) : la même règle pour le tirage du serveur (StoreHeistService.startReveal, drawRarity par
-- OpenLuck.ShelfOdds) et pour l'affichage (Shared/ChanceDetails, Shared/ItemOdds).
-- Luck ADDITIVE, règle B (validation finale de Cantin, 18/12 nuit) :
--
--   S        = Config/LuckP3.CombineBoosts : la SOMME des ×N actifs (dose ×3, gamepass ×2, Server Luck, Luck Rush, boost
--              d'admin, méga tirage d'un admin ; lus sur un joueur par OpenLuck.P3Parts), ×1 sans aucun ; aucun plafond ;
--   x        = (S − 1) + coefficient du crochetage (par caractéristique, selon les réussites ; sans série : aucune réussite) ;
--   rareté   : ShelfBoxes.ContentWeights(colis, RarityReference × x, zone), puis les raretés SOUS le colis × x ^ -0,5 (D1) ;
--   poids    : ItemWeight (Roll, TierChances, SizeChance) à la Luck WeightReference × x ;
--   mutation : sans bonus (S = 1) : chance naturelle × coefficient ^ exposant de l'effet. Avec un bonus : total des objets
--              mutés = total naturel × x (au plus 100 %), partagé au prorata de chance naturelle × x ^ (penchant × rang) ;
--              jamais moins, pour aucun effet, que le même joueur sans bonus (garde-fou des petits bonus, sous ×1,5) ;
--   rayon    : rareté k crans au-dessus de la plus basse de la zone × Server Luck ^ (1,1 × min(k, 2)).
-- Plus aucun ×N tiré : deux joueurs aux mêmes boosts et aux mêmes réussites ont exactement les mêmes chances.
-- Interrupteur coupé : personne n'appelle ces fonctions (On() faux), le tirage publié reste tel quel.
--
--   LuckP3.On() -> boolean                              l'interrupteur, lu maintenant (Shared/LiveFeatures, sinon le fichier)
--   LuckP3.Steps() -> number                            tests d'une série complète (Shared/Lockpick.OpenSteps ; 4 sans lui)
--   LuckP3.Coefficient(kind, picks, steps?) -> number   kind = "Rarity" | "Weight" | "Mutation"
--   LuckP3.Boosts(boosts) -> number                     S : Config/LuckP3.CombineBoosts
--   LuckP3.Lucks(sum, picks, steps?) -> Lucks           { Rarity, Weight, Mutation, MutationFloor } : les trois x d'une
--                                                       ouverture pour la somme S ; MutationFloor = le coefficient des
--                                                       mutations quand un bonus est actif (S > 1), nil sinon
--   LuckP3.EventLucks(sum, minLuck?) -> Lucks           les mêmes x pour une source sans crochetage (rayon d'événement,
--                                                       pluie d'objets) : S, avec le plancher de chance du fourgon
--   LuckP3.ContentWeights(boxRarity, x, zone?) -> { [rareté]: poids }?   rareté de l'objet (poids relatifs)
--   LuckP3.WeightLuck(x) -> number                      Luck à passer à ItemWeight
--   LuckP3.EffectChances(x, floor?) -> ({ number }, number)   % de chaque effet (ordre de Mutations.Effects), % d'aucune ;
--                                                       floor = Lucks.MutationFloor (nil : joueur sans bonus)
--   LuckP3.RollEffect(rng, x, floor?) -> Mutation?      un tirage de la mutation d'effet (un seul NextNumber)
--   LuckP3.ShelfOdds(odds, list, factor) -> odds        rareté des colis mis en rayon sous Server Luck `factor`
-- Banc : tools/ironix/bancs/luckp3-banc.

local FEATURE = "LuckP3"

local Config = script.Parent:WaitForChild("Config")
local Rules = require(Config:WaitForChild("LuckP3"))
local Rarities = require(Config:WaitForChild("Rarities")) :: any
local ShelfBoxes = require(Config:WaitForChild("ShelfBoxes")) :: any
local Mutations = require(Config:WaitForChild("Mutations")) :: any

export type Lucks = { Rarity: number, Weight: number, Mutation: number, MutationFloor: number? }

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

function LuckP3.Lucks(sum: any, picks: any, steps: number?): Lucks
	-- Règle B : le premier bonus remplace la base (S = somme des ×N, ×1 sans rien) ; ce qui dépasse ×1 s'ajoute au
	-- coefficient du crochetage de chaque caractéristique.
	local extra = if finite(sum) and sum > 1 then sum - 1 else 0
	local mutation = LuckP3.Coefficient("Mutation", picks, steps)
	return {
		Rarity = LuckP3.Coefficient("Rarity", picks, steps) + extra,
		Weight = LuckP3.Coefficient("Weight", picks, steps) + extra,
		Mutation = mutation + extra,
		MutationFloor = if extra > 0 then mutation else nil,
	}
end

-- Sources SANS crochetage (validation de Cantin, 18/12 nuit : « toutes les sources de Luck s'additionnent, partout ») :
-- rayons d'événement (camion, fourgon blindé, Fortune Tower ; StoreHeistService.startOpening et reveal) et pluie d'objets
-- (StoreHeistService.DrawForZone). Même règle B, sans série de tests : le coefficient plein (celui de toutes les
-- réussites), donc Luck utile = (S − 1) + 1 = S, et ×1 sans bonus = le tirage de référence (l'ancien ×N tiré, fixé).
-- `minLuck` (fourgon : « au moins ×N de chance », Config/ArmoredVan, en unités de l'ancien ×N tiré) reste un PLANCHER,
-- jamais une source qui s'ajoute : ramené en Luck utile (minLuck ÷ RarityReference : ×2 d'avant = Luck utile 1,2), il borne
-- la Luck de rareté et de poids, la même pour les deux, et c'est elle que le compteur montre (« ×1.2 LUCK » sans bonus au
-- fourgon : la vraie Luck du tirage). Il ne touche pas les mutations (comme avant).
function LuckP3.EventLucks(sum: any, minLuck: any): Lucks
	local s = if finite(sum) and sum > 1 then sum else 1
	local rarity, weight = s, s
	if finite(minLuck) and minLuck > 0 then
		rarity = math.max(rarity, minLuck / Rules.RarityReference)
		weight = rarity
	end
	return { Rarity = rarity, Weight = weight, Mutation = s, MutationFloor = if s > 1 then 1 else nil }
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

-- Joueur sans bonus : chance naturelle × coefficient ^ exposant de l'effet.
local function freeChance(entry: any, coefficient: number): number
	local exponent = (Rules.MutationExponents :: any)[entry.Id]
	local chance = if exponent == nil then entry.Chance else entry.Chance * coefficient ^ exponent
	return if finite(chance) and chance > 0 then chance else 0
end

function LuckP3.EffectChances(x: number, floor: number?): ({ number }, number)
	local luck = if finite(x) and x > 0 then x else 1
	local effects: { any } = Mutations.Effects
	local chances: { number } = {}
	local sum = 0
	if floor == nil or not finite(floor) or floor <= 0 then
		for index, entry in effects do
			chances[index] = freeChance(entry, luck)
			sum += chances[index]
		end
	else
		-- Joueur boosté : total naturel × x (au plus 100 %), partagé au prorata de chance naturelle × x ^ (penchant × rang),
		-- rang de 0 (premier effet, le plus courant) à 1 (dernier, le plus rare) ; chaque effet au moins à sa chance du même
		-- joueur sans bonus (coefficient `floor`).
		local natural, shares, weights = 0, 0, {}
		local last = math.max(#effects - 1, 1)
		for index, entry in effects do
			local chance = if finite(entry.Chance) and entry.Chance > 0 then entry.Chance else 0
			natural += chance
			weights[index] = chance * luck ^ (Rules.MutationTilt * (index - 1) / last)
			shares += weights[index]
		end
		local total = math.min(natural * luck, 100)
		for index, entry in effects do
			local chance = if shares > 0 and finite(shares) then total * weights[index] / shares else 0
			chances[index] = math.max(if finite(chance) then chance else 0, freeChance(entry, floor))
			sum += chances[index]
		end
	end
	if sum > 100 then -- garde-fou (arrondis, plancher) : jamais plus de 100 % au total
		for index, chance in chances do
			chances[index] = chance / sum * 100
		end
		sum = 100
	end
	return chances, 100 - sum
end

function LuckP3.RollEffect(rng: Random, x: number, floor: number?): { Effect: string }?
	local chances = LuckP3.EffectChances(x, floor)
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
