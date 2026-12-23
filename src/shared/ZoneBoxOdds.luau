--!strict
-- ZoneBoxOdds (a309, 22/11, décision de Cantin) : zone et chances du colis de zone offert par les paliers de temps de
-- jeu (Config/Rewards : Kind = "ZoneBox", règles Rewards.ZoneBox), tiré par UnboxService.GiveZoneBoxItem. Pur, sans
-- yield, commun au serveur et aux bancs.
--
-- Règle obligatoire (Cantin, 22/11 : les magasins vont encore changer) : tout est lu AU MOMENT DE L'APPEL, rien n'est
-- recopié :
--   - zones existantes : Config/Zones (#Zones = la dernière zone) ;
--   - raretés de chaque zone : Rarities.ZoneRarities[zone], triées par Order ; leurs chances : Rarities.ZoneOdds[zone],
--     les mêmes tables que les rayons (StoreHeistService).
-- Une règle (Rewards.ZoneBox) ne porte que ses réglages :
--   ZoneStep    zones au-dessus de la zone de référence (0 : la même, 1 : la suivante), bornée à la dernière zone de
--               Config/Zones ; une zone sans raretés dans ZoneOdds fait descendre à la première zone en dessous qui en a ;
--   Exclude     raretés retirées avant tout (Id de Config/Rarities, par exemple Secret) ;
--   TopCount    seulement les TopCount meilleures raretés de la zone (ordre Order), avec les poids TopWeights (de la plus
--   TopWeights  basse à la plus haute) ; une zone qui en a moins prend les premiers poids (zone 2 : 60 et 30, soit
--               67 et 33 %) ;
--   TopBoost    sans TopCount : les chances des rayons, celle de la rareté la plus haute de la zone multipliée par
--               TopBoost, l'écart pris sur la rareté la plus basse (au plus toute sa chance) ; une zone à une seule
--               rareté ne change pas.
--   Zone        L-738 (Features.DailyJ2J7) : zone fixe, au lieu de la zone de référence + ZoneStep (bornée de la même façon) ;
--   Rarity      L-738 : seulement cette rareté, à 100 %, que les rayons de la zone l'aient ou non (la zone ne descend pas,
--               Exclude, TopCount et TopBoost ne jouent pas) ; l'objet est tiré par Items.Pick dans la zone ;
--   AnyZone     L-738 : avec Rarity, la zone est tirée par l'appelant (RewardService), qui passe ensuite Zone : ignoré ici.
--               Ces trois champs ne sont pas dans le type Rule (les règles typées ailleurs, Config/ArmoredVan, resteraient
--               incompatibles) : lus par fixedOf.
--
-- API :
--   ZoneBoxOdds.EventReference(rule, zone) -> number
--       Camion et fourgon : la zone de référence d'un colis lâché en zone `zone` (jamais plus haut que la zone 6, ou la sienne).
--   ZoneBoxOdds.Zone(rule, bestZone, source?) -> number?
--       La zone du colis : bestZone + ZoneStep, entre 1 et la dernière zone (voir plus haut) ; nil si aucune zone.
--   ZoneBoxOdds.Chances(rule, zone, source?) -> { Entry }
--       Les raretés possibles, de la plus basse à la plus haute, Chance en pour cent (total 100) ; vide si aucune.
--   ZoneBoxOdds.RarityZone(rarity, referenceZone, source?) -> number?
--       Cantin 12/12 (règles à rareté fixe RareBestZone, EpicBestZone) : la zone où tirer un objet de cette rareté pour un
--       joueur de cette zone de référence : la sienne (bornée à 1 et à la dernière zone) si la rareté y est tirable
--       (Rarities.ZoneOdds > 0), sinon la PREMIÈRE zone où elle l'est ; nil si aucune. Jamais une rareté plus basse. Lue par
--       le serveur (RewardService, tirage) et le client (RewardsController, texte de la case) : une seule règle.
--   ZoneBoxOdds.Draw(chances, roll) -> Entry?
--       La rareté tirée pour roll dans [0, 1) (Random:NextNumber()) ; nil si chances est vide.
--   source = { Rarities = …, Zones = … } : tables à lire à la place de Config/Rarities et Config/Zones (bancs).

local Config = script.Parent:WaitForChild("Config")
local Rarities = require(Config:WaitForChild("Rarities"))
local Zones = require(Config:WaitForChild("Zones"))

export type Rule = { -- même forme que Config/Rewards.ZoneBoxRule
	ZoneStep: number,
	Exclude: { string }?,
	TopCount: number?,
	TopWeights: { number }?,
	TopBoost: number?,
}

export type Entry = {
	Id: string, -- RarityId
	Order: number,
	Chance: number, -- pour cent
}

-- Ce que le module lit : les champs de Config/Rarities et de Config/Zones dont il se sert.
export type Source = {
	Rarities: {
		ById: { [string]: { Order: number } },
		ZoneOdds: { [number]: { [string]: number } },
		ZoneRarities: { [number]: { string } },
	}?,
	Zones: { any }?,
}

local ZoneBoxOdds = {}

local function finite(value: any): boolean
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end

-- L-738 : zone fixe et rareté fixe d'une règle (champs facultatifs Zone et Rarity de Config/Rewards.ZoneBoxRule).
local function fixedOf(rule: Rule): (number?, string?)
	local extra: any = rule
	local zone = extra.Zone
	local rarity = extra.Rarity
	return if finite(zone) then zone :: number else nil, if type(rarity) == "string" then rarity else nil
end

local function raritiesOf(source: Source?): any
	return if source and source.Rarities then source.Rarities else Rarities
end

local function zonesOf(source: Source?): { any }
	return if source and source.Zones then source.Zones else Zones :: any
end

-- La zone a-t-elle au moins une rareté avec une chance (ZoneOdds) ?
local function hasRarities(rarities: any, zone: number): boolean
	local odds = rarities.ZoneOdds[zone]
	local list = rarities.ZoneRarities[zone]
	if type(odds) ~= "table" or type(list) ~= "table" then
		return false
	end
	for _, id in list do
		local value = odds[id]
		if finite(value) and value > 0 then
			return true
		end
	end
	return false
end

function ZoneBoxOdds.Zone(rule: Rule, bestZone: number, source: Source?): number?
	local rarities = raritiesOf(source)
	local last = #zonesOf(source)
	if last < 1 then
		return nil
	end
	local fixed, only = fixedOf(rule) -- L-738 : zone fixe, rareté fixe
	local step = if fixed == nil and finite(rule.ZoneStep) then math.floor(rule.ZoneStep :: number) else 0
	local base = if fixed ~= nil then math.floor(fixed) elseif finite(bestZone) then math.floor(bestZone) else 1
	local zone = math.clamp(base + step, 1, last)
	if only ~= nil then
		return zone -- L-738 : rareté fixe, la zone ne descend pas (l'objet est cherché dans cette zone)
	end
	while zone >= 1 and not hasRarities(rarities, zone) do
		zone -= 1
	end
	return if zone >= 1 then zone else nil
end

-- Colis lâchés par le camion et le fourgon (Cantin 23/12 : « garder zone 6 pour le dernier camion ») : à partir de la zone
-- EVENT_TOP_ZONE, une règle qui vise plus haut (NextZone) reste dans la zone de l'événement, zones neuves ouvertes ou non. Rend la zone
-- de référence à donner à Zone. Zones 1 à 5, et cadeaux du joueur (paliers, roue, jour 7), qui ne l'appellent pas : inchangés.
local EVENT_TOP_ZONE = 6
function ZoneBoxOdds.EventReference(rule: Rule, zone: number): number
	if zone < EVENT_TOP_ZONE or not finite(rule.ZoneStep) then
		return zone
	end
	return zone - math.max(math.floor(rule.ZoneStep), 0)
end

function ZoneBoxOdds.RarityZone(rarity: string, referenceZone: number, source: Source?): number?
	local rarities = raritiesOf(source)
	local last = #zonesOf(source)
	local function drawable(zone: number): boolean
		local odds = rarities.ZoneOdds[zone]
		local value = if type(odds) == "table" then odds[rarity] else nil
		return finite(value) and value > 0
	end
	if last < 1 then
		return nil
	end
	local own = math.clamp(if finite(referenceZone) then math.floor(referenceZone) else 1, 1, last)
	if drawable(own) then
		return own
	end
	for zone = 1, last do
		if drawable(zone) then
			return zone
		end
	end
	return nil
end

function ZoneBoxOdds.Chances(rule: Rule, zone: number, source: Source?): { Entry }
	local rarities = raritiesOf(source)
	local _, only = fixedOf(rule)
	if only ~= nil then
		-- L-738 : une seule rareté, à 100 %.
		local def = rarities.ById[only]
		return if def then { { Id = only, Order = def.Order, Chance = 100 } } else {}
	end
	local odds = rarities.ZoneOdds[zone]
	local list = rarities.ZoneRarities[zone]
	if type(odds) ~= "table" or type(list) ~= "table" then
		return {}
	end
	local excluded: { [string]: boolean } = {}
	local exclude = rule.Exclude
	if exclude then
		for _, id in exclude do
			excluded[id] = true
		end
	end
	local kept: { Entry } = {}
	for _, id in list do
		local value = odds[id]
		local def = rarities.ById[id]
		if def and not excluded[id] and finite(value) and value > 0 then
			table.insert(kept, { Id = id, Order = def.Order, Chance = value })
		end
	end
	table.sort(kept, function(a: Entry, b: Entry): boolean
		return a.Order < b.Order
	end)
	if #kept == 0 then
		return {}
	end
	local topCount = rule.TopCount
	if finite(topCount) then
		local weights = rule.TopWeights or {}
		local count = math.min(math.floor(topCount :: number), #kept, #weights)
		local top: { Entry } = {}
		for k = 1, count do
			local entry = kept[#kept - count + k]
			local weight = weights[k]
			entry.Chance = if finite(weight) and weight > 0 then weight else 0
			table.insert(top, entry)
		end
		kept = top
	end
	local total = 0
	for _, entry in kept do
		total += entry.Chance
	end
	if total <= 0 then
		return {}
	end
	for _, entry in kept do
		entry.Chance = entry.Chance * 100 / total
	end
	local boost = rule.TopBoost
	if topCount == nil and finite(boost) and #kept >= 2 then
		local high, low = kept[#kept], kept[1]
		local gain = math.clamp(high.Chance * ((boost :: number) - 1), -high.Chance, low.Chance)
		high.Chance += gain
		low.Chance -= gain
	end
	return kept
end

function ZoneBoxOdds.Draw(chances: { Entry }, roll: number): Entry?
	local total = 0
	for _, entry in chances do
		total += math.max(entry.Chance, 0)
	end
	local left = math.clamp(roll, 0, 1) * total
	local last: Entry? = nil
	for _, entry in chances do
		if entry.Chance > 0 then
			last = entry
			if left < entry.Chance then
				return entry
			end
			left -= entry.Chance
		end
	end
	return last -- arrondi des nombres à virgule : la dernière rareté possible
end

return ZoneBoxOdds
