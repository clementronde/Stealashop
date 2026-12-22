--!strict
-- ItemWeight (vague 62, a203 ; décision de Cantin et Clément du 2026-11-15, liaison L-198) : le poids d'un objet,
-- dès 1 kg et sans plafond (plus bas), et ce qu'il change : la taille du modèle, le revenu, la mutation de taille (Huge,
-- Colossal, Titan, Cosmic) et la classe de taille de la cinématique d'ouverture. Commun au serveur et au client.
-- Valeurs : Config/Weight.
-- Toujours actif (a438 : plus de Features.SingleBoxReveal ni de mutations de taille d'avant le poids).
--
-- Contrat de la vague 62 (a202 tire, a204 montre, a203 calcule ; ne pas changer sans le dire) :
--   ItemWeight.Roll(rng, luck) -> number               poids tiré (kg), `luck` = multiplicateur de chance de la
--                                                      boîte (×1 à ×8, celui de la rareté) : il multiplie les
--                                                      chances des paliers lourds, sans rien garantir (paliers V2,
--                                                      a513 v2 : × luck ^ LuckExponent, progressif)
--   ItemWeight.ScaleFor(kg) -> number                  échelle du modèle (courbe Config/Weight.ScaleCurve ; 10 kg = ×2, a418)
--   ItemWeight.IncomeFactor(kg) -> number              multiplicateur du revenu (10 kg = ×1)
--   ItemWeight.SizeMutationFor(kg) -> string?          "Huge", "Colossal", "Titan" (Weight.TitanFrom), "Cosmic"
--                                                      (Weight.CosmicFrom) ou nil (Id de Config/Mutations)
--   ItemWeight.SizeClassFor(kg, freeHeight, modelHeight) -> "Small" | "Large" | "Colossal"
--        Colossal : palier Colossal (la caméra sort du magasin) ; Large : l'objet grandi (modelHeight, hauteur du
--        modèle à l'échelle 1, × ScaleFor) atteint freeHeight (hauteur libre sous le plafond, studs) ; Small sinon.
-- En plus :
--   ItemWeight.RollForSize(rng, luck, sizeId) -> number   poids tiré dans le palier de sizeId ("Huge" ou
--                                                      "Colossal" : Fortune Tower, tailles garanties ; avec Weight.Tail,
--                                                      aussi "Titan" et "Cosmic") ; autre : Roll
--   ItemWeight.TierChances(luck) -> { number }         chance de chaque palier de Config/Weight.Tiers, pour cent
--   ItemWeight.SizeChance(sizeId, luck) -> number      chance (pour cent) de tirer ce palier de taille
--   ItemWeight.Sanitize(value) -> number?              poids lu (profil, attribut), au moins Weight.Min, sans plafond
--                                                      (garde-fou technique Weight.TailMax) ; nil si illisible
--   ItemWeight.IsValidKg(kg) -> boolean                a527 : poids qu'un tirage peut donner (un palier de
--                                                      Config/Weight.Tiers ; avec Weight.Tail, aussi au-delà de 10 000 kg)
--   ItemWeight.MaxKg() -> number                       le plus lourd qu'un tirage peut donner (IsValidKg, AdminService)
--   ItemWeight.LegacyFor(sizeId?) -> number            poids d'un objet d'avant le poids (Config/Weight.Legacy)
--   ItemWeight.Effective(weight?, sizeId?) -> number   le poids s'il est lisible, sinon LegacyFor(sizeId)
--   ItemWeight.CappedScale(kg, cap) -> number          ScaleFor(kg), au plus cap
--   ItemWeight.CarryFactors(kg) -> (number, number)    Cantin 21/12 : parts de la vitesse et de la hauteur de saut gardées en
--                                                      portant kg (Config/Weight.CarryPhysics)
--   ItemWeight.Migrate(items) -> number                Items du profil : Weight posé là où il manque, Tiny et Big retirées (DataService)
--   ItemWeight.Format(kg) -> string                    « 3.4 kg », « 12 kg », « 1,250 kg » ; au-dessus de 10 000 kg (et
--                                                      dès Weight.ShortFormatFrom avec Weight.Tail) : « 10K kg »,
--                                                      « 1M kg », « 2.5B kg »
-- Poids sans plafond (Cantin, 28/11, rappelé le 07/12 : « les 10 000 kg, ce n'est plus un cap, c'est infini ») :
--   - lecture, partout et sans interrupteur : un poids au-delà de 10 000 kg est gardé tel quel au chargement du profil
--     (Sanitize, Migrate ; tailles Titan et Cosmic gardées), compte en entier dans le revenu et la revente
--     (IncomeFactor), porte son étiquette (SizeMutationFor) et s'écrit en K, M, B (Format). Seul plafond : le garde-fou
--     technique Weight.TailMax (un poids absurde ferait un revenu infini). La taille du modèle reste au plus
--     Weight.MaxVisualScale (celle du Colossal le plus lourd) : c'est un plafond de taille, pas de poids ;
--   - tirage, avec Weight.Tail seulement (Features.WeightTail / WeightTailDev ; a528b) : le dernier palier (10 000 kg
--     pile) devient « 10 000 kg et plus » (isTail, plus bas). Coupé : le tirage donne 10 000 kg au plus, comme avant.

local Config = script.Parent.Config
local Weight = require(Config.Weight)

export type SizeClass = "Small" | "Large" | "Colossal"

local ItemWeight = {}

local function finite(value: any): boolean
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

-- Poids lu (taille, revenu, étiquette, texte) : au moins Weight.Min, sans plafond (Cantin, 07/12) ; seul le garde-fou
-- technique Weight.TailMax reste (un nombre absurde ferait un revenu infini). Illisible : Weight.Reference.
local function cleanKg(kg: any): number
	if not finite(kg) then
		return Weight.Reference
	end
	return math.clamp(kg, Weight.Min, Weight.TailMax)
end

-- a528b (Cantin, 28/11) : avec Weight.Tail, le dernier palier de Config/Weight.Tiers (Min = Max = Weight.Max : « 10 000 kg
-- pile ») devient « 10 000 kg et plus ». Sa chance ne change pas (même Chance, même LuckExponent) ; le poids y est tiré
-- à part, sans la chance : part des poids d'au moins w kg = (Weight.Max / w) ^ Weight.TailAlpha (loi de Pareto), soit
-- w = Weight.Max / U ^ (1 / TailAlpha) avec U dans ]0, 1], au plus Weight.TailMax. Coupé : 10 000 kg pile, comme avant.
local function isTail(tier: Weight.Tier): boolean
	return Weight.Tail and tier.Max <= tier.Min and tier.Min >= Weight.Max
end

-- Part (0 à 1) des poids du palier « 10 000 kg et plus » qui pèsent au moins `kg`.
local function tailAbove(kg: number): number
	if kg <= Weight.Max then
		return 1
	end
	return (Weight.Max / kg) ^ Weight.TailAlpha -- 0 pour math.huge
end

-- Cantin 17/12 (Features.LuckRecalLockpick, Shared/LuckRecal) : une chance sous ×1 (colis de rayon après une série de
-- crochetage incomplète) retire du poids aux paliers lourds ; interrupteur coupé ou module absent : ×1, comme avant.
local function cleanLuck(luck: any): number
	if not finite(luck) or luck <= 0 then
		return 1
	end
	if luck >= 1 then
		return luck
	end
	local ok, boost = pcall(function(): any
		local module = script.Parent:FindFirstChild("LuckRecal")
		return if module ~= nil then (require(module :: any) :: any).Boost(luck) else 1
	end)
	return if ok and finite(boost) and boost > 0 then boost else 1
end

-- Arrondi vers le bas (le poids reste dans son palier) : au dixième sous 100 kg, au kilo au-delà.
local function rounded(kg: number): number
	if kg < 100 then
		return math.max(Weight.Min, math.floor(kg * 10 + 1e-6) / 10)
	end
	return math.floor(kg + 1e-6)
end

-- Chances relatives de chaque palier pour cette chance, et leur total. Paliers V2 (a513 v2, LuckExponent posé) : chance
-- × luck ^ LuckExponent (progressive) ; paliers d'avant : paliers lourds (Min >= LuckFrom) × luck.
local function weightsFor(luck: any): ({ number }, number)
	local boost = cleanLuck(luck)
	local list: { number } = {}
	local total = 0
	for index, tier in Weight.Tiers do
		local chance = math.max(tier.Chance, 0)
		local exponent = tier.LuckExponent
		if exponent ~= nil then
			chance *= boost ^ math.max(exponent, 0)
		elseif tier.Min >= Weight.LuckFrom then
			chance *= boost
		end
		list[index] = chance
		total += chance
	end
	return list, total
end

function ItemWeight.TierChances(luck: number): { number }
	local list, total = weightsFor(luck)
	local out: { number } = {}
	for index, chance in list do
		out[index] = if total > 0 then chance / total * 100 else 0
	end
	return out
end

-- Part du palier `tier` comprise entre lo et hi (kg), en échelle logarithmique (0 à 1).
local function share(tier: Weight.Tier, lo: number, hi: number): number
	if isTail(tier) then
		return math.max(tailAbove(lo) - tailAbove(hi), 0) -- a528b
	end
	if tier.Max <= tier.Min then
		return if tier.Min >= lo and (tier.Min < hi or hi >= Weight.Max) then 1 else 0
	end
	local a, b = math.max(tier.Min, lo), math.min(tier.Max, hi)
	if b <= a then
		return 0
	end
	return math.log(b / a) / math.log(tier.Max / tier.Min)
end

-- Poids tiré dans le palier `tier`, entre lo et hi (en échelle logarithmique).
local function drawIn(rng: Random, tier: Weight.Tier, lo: number, hi: number): number
	if isTail(tier) then
		-- a528b : un second tirage, sans la chance ; `above` dans ]part au-dessus de hi, part au-dessus de lo].
		local top, bottom = tailAbove(lo), tailAbove(hi)
		local above = top - (top - bottom) * rng:NextNumber()
		local kg = if above > 0 then Weight.Max / above ^ (1 / Weight.TailAlpha) else Weight.TailMax
		local a = math.max(lo, Weight.Max)
		return math.clamp(rounded(kg), a, math.max(a, math.min(hi - 1, Weight.TailMax))) -- kilos entiers, sous hi
	end
	if tier.Max <= tier.Min then
		return tier.Min
	end
	local a, b = math.max(tier.Min, lo), math.min(tier.Max, hi)
	local kg = a * (b / a) ^ rng:NextNumber()
	return math.clamp(rounded(kg), a, math.max(a, b - 0.1))
end

-- Tirage limité à [lo, hi) kg (hi = Max : 10 000 kg compris ; a528b, avec Weight.Tail : hi = math.huge, sans limite).
local function rollBetween(rng: Random, luck: any, lo: number, hi: number): number
	local list = weightsFor(luck)
	local parts: { number } = {}
	local total = 0
	for index, tier in Weight.Tiers do
		local part = list[index] * share(tier, lo, hi)
		parts[index] = part
		total += part
	end
	if total <= 0 then
		return cleanKg(lo)
	end
	local roll = rng:NextNumber() * total
	local last = 0
	for index, part in parts do
		if part > 0 then
			last = index
			if roll < part then
				return drawIn(rng, Weight.Tiers[index], lo, hi)
			end
			roll -= part
		end
	end
	return drawIn(rng, Weight.Tiers[last], lo, hi) -- arrondi des nombres à virgule : le dernier palier possible
end

function ItemWeight.Roll(rng: Random, luck: number): number
	return rollBetween(rng, luck, Weight.Min, if Weight.Tail then math.huge else Weight.Max)
end

-- Bornes du palier de la mutation de taille `sizeId` ; nil pour une autre taille. a528b, avec Weight.Tail : Colossal
-- s'arrête où Titan commence, Titan et Cosmic ont leur palier (Cosmic : sans limite).
local function sizeRange(sizeId: any): (number?, number?)
	if sizeId == "Huge" then
		return Weight.HugeFrom, Weight.ColossalFrom
	elseif sizeId == "Colossal" then
		return Weight.ColossalFrom, if Weight.Tail then Weight.TitanFrom else Weight.Max
	elseif Weight.Tail and sizeId == "Titan" then
		return Weight.TitanFrom, Weight.CosmicFrom
	elseif Weight.Tail and sizeId == "Cosmic" then
		return Weight.CosmicFrom, math.huge
	end
	return nil, nil
end

function ItemWeight.RollForSize(rng: Random, luck: number, sizeId: string?): number
	local lo, hi = sizeRange(sizeId)
	if lo == nil or hi == nil then
		return ItemWeight.Roll(rng, luck)
	end
	return rollBetween(rng, luck, lo, hi)
end

function ItemWeight.SizeChance(sizeId: string, luck: number): number
	local lo, hi = sizeRange(sizeId)
	if lo == nil or hi == nil then
		return 0
	end
	local list, total = weightsFor(luck)
	if total <= 0 then
		return 0
	end
	local sum = 0
	for index, tier in Weight.Tiers do
		sum += list[index] * share(tier, lo, hi)
	end
	return sum / total * 100
end

function ItemWeight.ScaleFor(kg: number): number
	-- a234 : courbe par points de Config/Weight (ScaleCurve) ; a528 : au plus Weight.MaxVisualScale (taille du Colossal
	-- le plus lourd, le haut de la courbe), même au-delà de 10 000 kg : un plafond de taille, pas de poids.
	return math.min(Weight.ScaleAt(cleanKg(kg)), Weight.MaxVisualScale)
end

-- Revenu et revente : le poids entier compte, sans plafond (Cantin, 07/12 ; avant : 10 000 kg au plus).
function ItemWeight.IncomeFactor(kg: number): number
	return (cleanKg(kg) / Weight.Reference) ^ Weight.IncomeExponent
end

function ItemWeight.CappedScale(kg: number, cap: number): number
	local scale = ItemWeight.ScaleFor(kg)
	return if finite(cap) and cap > 0 then math.min(scale, cap) else scale
end

function ItemWeight.SizeMutationFor(kg: number): string?
	local w = cleanKg(kg)
	if w >= Weight.CosmicFrom then
		return "Cosmic" -- a528
	elseif w >= Weight.TitanFrom then
		return "Titan" -- a528
	elseif w >= Weight.ColossalFrom then
		return "Colossal"
	elseif w >= Weight.HugeFrom then
		return "Huge"
	end
	return nil
end

function ItemWeight.SizeClassFor(kg: number, freeHeight: number, modelHeight: number): SizeClass
	local w = cleanKg(kg)
	if w >= Weight.ColossalFrom then
		return "Colossal"
	end
	if finite(freeHeight) and finite(modelHeight) and freeHeight > 0 and modelHeight > 0 then
		if modelHeight * ItemWeight.ScaleFor(w) >= freeHeight then
			return "Large"
		end
	end
	return "Small"
end

-- Poids lu dans un profil, un payload ou un attribut. Cantin (07/12 : « les 10 000 kg, ce n'est plus un cap, c'est
-- infini ») : le poids est gardé tel quel, sans plafond et sans interrupteur (avant : ramené à 10 000 kg, depuis la
-- vague 62) ; restent le minimum Weight.Min et le garde-fou technique Weight.TailMax. nil : pas un nombre fini.
function ItemWeight.Sanitize(value: any): number?
	if not finite(value) then
		return nil
	end
	return math.clamp(value, Weight.Min, Weight.TailMax)
end

-- Le plus lourd qu'un tirage peut donner : Weight.Max (10 000 kg) ; a528b, avec Weight.Tail : le garde-fou
-- Weight.TailMax.
function ItemWeight.MaxKg(): number
	return if Weight.Tail then Weight.TailMax else Weight.Max
end

-- a527 (Cantin, 28/11 : l'admin choisit le poids de son prochain colis) : vrai si `kg` est un poids qu'un tirage peut
-- donner, c'est-à-dire un nombre fini dans un palier de Config/Weight.Tiers (Min compris, Max non compris ; un palier
-- Min = Max vaut ce poids exact : 10 000 kg). Le seul contrôle du poids demandé (AdminService). a528b, avec
-- Weight.Tail : aussi tout poids au-dessus de 10 000 kg, jusqu'au garde-fou Weight.TailMax.
function ItemWeight.IsValidKg(kg: any): boolean
	if not finite(kg) or kg < Weight.Min or kg > ItemWeight.MaxKg() then
		return false
	end
	if kg > Weight.Max then
		return true -- a528b : le palier « 10 000 kg et plus »
	end
	for _, tier in Weight.Tiers do
		if tier.Max <= tier.Min then
			if kg == tier.Min then
				return true
			end
		elseif kg >= tier.Min and kg < tier.Max then
			return true
		end
	end
	return false
end

function ItemWeight.LegacyFor(sizeId: any): number
	local legacy = if type(sizeId) == "string" then Weight.Legacy[sizeId] else nil
	return if legacy then legacy else Weight.Reference
end

function ItemWeight.Effective(weight: any, sizeId: any): number
	local clean = ItemWeight.Sanitize(weight)
	return if clean then clean else ItemWeight.LegacyFor(sizeId)
end

-- Cantin 21/12 (Features.CarryWeightPhysics) : parts (0 à 1) de la vitesse et de la hauteur de saut gardées par un porteur.
-- `stolen` : objet volé à un joueur (MinStolenSpeed).
function ItemWeight.CarryFactors(kg: any, stolen: boolean?): (number, number)
	local rule = Weight.CarryPhysics
	local t = math.clamp(math.log(cleanKg(kg) / rule.FromKg) / math.log(rule.ToKg / rule.FromKg), 0, 1)
	local load = t * t * (3 - 2 * t)
	local minSpeed = if stolen then rule.MinStolenSpeed else rule.MinSpeed
	return 1 - (1 - minSpeed) * load, 1 - (1 - rule.MinJump) * load
end

-- Profil (DataService, au chargement, sans changement de version) : chaque objet sans poids lisible reçoit celui
-- de sa mutation de taille d'avant (Config/Weight.Legacy : au moins son revenu d'avant, Huge et Colossal dans
-- leur palier). Cantin (07/12) : un poids au-delà de 10 000 kg n'est plus ramené à 10 000 kg (il l'était depuis la
-- vague 62) : il est gardé tel quel, comme les tailles Titan et Cosmic (retirées ici depuis la vague 70) ; seul un
-- poids sous Weight.Min ou au-delà du garde-fou Weight.TailMax y est ramené (Sanitize). Vague 70 (a231) : une fois le
-- poids posé, la taille d'avant que le poids ne donne plus (Tiny, Big : ni lues ni écrites, Config/Mutations) est
-- retirée de la mutation (sans effet, la mutation part) ; Huge, Colossal, Titan et Cosmic restent. Idempotent. Renvoie
-- le nombre d'objets changés.
local WEIGHT_SIZES: { [string]: boolean } = { Huge = true, Colossal = true, Titan = true, Cosmic = true } -- ceux de SizeMutationFor

function ItemWeight.Migrate(items: any): number
	if type(items) ~= "table" then
		return 0
	end
	local changed = 0
	for _, entry in items do
		if type(entry) ~= "table" then
			continue
		end
		local current = entry.Weight
		local clean = ItemWeight.Sanitize(current)
		local mutation = entry.Mutation
		local touched = false
		if clean == nil then
			entry.Weight = ItemWeight.LegacyFor(if type(mutation) == "table" then mutation.Size else nil)
			touched = true
		elseif clean ~= current then
			entry.Weight = clean
			touched = true
		end
		if type(mutation) == "table" and mutation.Size ~= nil and not WEIGHT_SIZES[mutation.Size] then
			mutation.Size = nil -- après le poids, qui l'a lue
			if next(mutation) == nil then
				entry.Mutation = nil
			end
			touched = true
		end
		if touched then
			changed += 1
		end
	end
	return changed
end

-- 1250 -> « 1,250 ».
local function grouped(value: number): string
	local digits = string.format("%d", value)
	local out = ""
	local count = 0
	for index = #digits, 1, -1 do
		out = string.sub(digits, index, index) .. out
		count += 1
		if count % 3 == 0 and index > 1 then
			out = Weight.ThousandsSeparator .. out
		end
	end
	return out
end

-- Texte du poids (élément Weight des billboards et cases) : une décimale sous 100 kg si elle n'est pas nulle
-- (« 3.4 kg », « 12 kg »), le kilo entier au-delà (« 1,250 kg »), toujours arrondi vers le bas. Au-dessus de 10 000 kg
-- (Weight.Max), toujours en K, M, B (« 50K kg », « 3M kg ») ; avec Weight.Tail, dès Weight.ShortFormatFrom (10 000 kg
-- pile s'écrit alors « 10K kg » ; coupé : « 10,000 kg », comme avant).
-- a528 : Shared/Format (le format court des nombres du jeu), chargé à la demande ; nil sans lui (bancs).
local shortFormat: ((number) -> string)? = nil
local function formatShort(value: number): string?
	if shortFormat == nil then
		local ok, module = pcall(function(): any
			return require(script.Parent.Format) -- absent (bancs) : erreur rattrapée, nil plus bas
		end)
		if not ok or type(module) ~= "table" or type(module.short) ~= "function" then
			return nil
		end
		shortFormat = module.short
	end
	local short = shortFormat :: (number) -> string
	return short(value)
end

function ItemWeight.Format(kg: number): string
	local w = cleanKg(kg)
	local text: string
	local short = if w >= Weight.ShortFormatFrom and (Weight.Tail or w > Weight.Max) then formatShort(w) else nil
	if short then
		text = short -- a528 : « 1M kg »
	elseif w < 100 then
		local tenths = math.floor(w * 10 + 1e-6)
		text = if tenths % 10 == 0 then tostring(tenths // 10) else string.format("%d.%d", tenths // 10, tenths % 10)
	else
		text = grouped(math.floor(w + 1e-6))
	end
	return `{text} {Weight.Unit}`
end

return table.freeze(ItemWeight)
