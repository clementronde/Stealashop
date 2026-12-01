--!strict
-- ChanceDetails (01/12, Cantin : « Détails des chances » avant la vente des boosts) : les VRAIES probabilités, en
-- pour cent, calculées à partir des mêmes tables que les tirages du serveur. Pur (aucun service, aucun yield) : commun au
-- serveur et au client, qui lit les mêmes Config. Rien n'est tiré ici et rien ne change le jeu : c'est la source des
-- nombres à afficher dans la vue d'achat (situation actuelle → après l'achat envisagé → pendant le boost).
-- Les grands nombres de la mise en scène (« ×N LUCK », « 1 IN N » à l'échelle de la zone, Shared/ZoneLuckScale) n'y
-- entrent pas.
--
-- Colis de rayon de magasin PNJ (StoreHeistService.startReveal, drawLuckV2, drawShelfContent) :
--   chance appliquée = OpenLuck.Combine({ Table = ×N tiré, Event, Server, Skill, Personal (modèle V2) }) ; ×N tiré dans
--   ShelfOpen.LuckTable (×1 seul si ShelfOpen.Reveal.TableLuck est coupé), et, en V2 avec une luck achetée > ×1, dans
--   OpenLuck.LuckTable(table, achetée) (×8 et ×10 multipliés, pris sur ×1) ; événement compté seulement si
--   ShelfOpen.Reveal.EventLuck. Rareté de l'objet : ShelfBoxes.ContentWeights(caisse, chance, zone). Objet : par
--   DrawWeight dans sa rareté (Items.Pick), dans la zone, sinon la zone la plus proche qui en a (drawItemNear).
--   Probabilité d'un objet « toutes versions » : tailles et mutations d'effet confondues.
-- Roue (WheelService) : secteurs de Wheel.LuckyWeights(chance, OpenLuck.Shift), chance = OpenLuck.Bought({ Server,
--   Personal }) en V2 (×1 sinon) ; un secteur ZoneBox donne un colis de zone (Rewards.ZoneBox[Rule], zone par
--   ZoneBoxOdds.Zone(règle, meilleure zone), raretés par ZoneBoxOdds.Chances, objet par Items.Pick) : contenu à chances
--   fixes, la luck n'y joue pas. Chances par objet final sur un tour complet = P(secteur) × P(rareté) × part de l'objet.
--
-- API (toutes les probabilités en pour cent, 0 à 100) :
--   ChanceDetails.Parts : { Server: number?, Skill: number?, Personal: number?, Event: number? }   bonus du joueur
--   ChanceDetails.Box(zone, boxRarity, parts) -> { Rarities: { Line }, Items: { Line } }?
--        Line = { Id: string, Rarity: string?, Percent: number } ; triés du plus rare au plus commun, puis par Id
--   ChanceDetails.Shelf(zone, parts) -> { { Box: string, BoxPercent: number, Rarities: { Line }, Items: { Line } } }
--        chaque caisse que la zone met en rayon (ShelfBoxes.ZoneOdds[zone]) avec sa part de rayon DE BASE (sans bonus ; la
--        part réelle des prochains colis mis en rayon : ShelfStock)
--   ChanceDetails.ShelfStock(zone, serverLuck?) -> { Line }   01/12 (L-583, Cantin : les rayons gardent la Server Luck) :
--        probabilité que le PROCHAIN colis mis en rayon dans cette zone soit de chaque rareté, avec les règles de
--        StoreHeistService.drawRarity (ShelfBoxes.ZoneOdds, OpenLuck.StockOdds avec la chance du serveur en V2) ;
--        serverLuck = facteur de Server Luck (nil : aucun). Les colis déjà en rayon gardent leur rareté. Stock commun du
--        serveur : le même pour tous les joueurs (comptes restreints compris).
--   ChanceDetails.ServerLuckNow() -> number?                  le facteur de Server Luck en cours (attribut du Workspace)
--   ChanceDetails.ServerLuckAfter(factor) -> number           celui qui tournera juste après l'achat d'un facteur : la file
--        de MonetizationService fait tourner le plus fort (un ×2 acheté pendant un ×8 attend la fin du ×8)
--   ChanceDetails.ServerLuckQueue(factor) -> "Active" | "Next" | "Queued"   01/12 (L-583) : où irait ce facteur acheté
--        maintenant : Active (aucun bonus, ou au moins aussi fort que celui qui tourne : il tourne ou le prolonge), Next
--        (il prendra le relais : aucune tranche en attente au moins aussi forte, la plus ancienne passant d'abord à
--        égalité), Queued (sinon). Lit ServerLuck et ServerLuckQueuedMax du Workspace (MonetizationService). Les chances
--        « quand il sera actif » : le facteur lui-même.
--   ChanceDetails.Wheel(parts, bestZone) -> { { Index: number, Label: string, Percent: number, Items: { Line }? } }
--        Items : pour un secteur colis, P(objet) sur un tour complet (déjà multipliée par la chance du secteur)
--   ChanceDetails.ItemPercent(zone, boxRarity, itemId, parts) -> number?   un objet d'une caisse, toutes versions
--   ChanceDetails.PartsOf(player) -> Parts   01/12 (L-583) : les bonus qui pèsent VRAIMENT sur ce joueur, comme le serveur
--        les lit (Server : OpenLuck.ServerLuckFor, rien pour un compte restreint ou inconnu ; Skill ; Personal ; Event :
--        LiveEventShelfLuck) ; pour « après l'achat », le facteur envisagé se pose ensuite dans Parts.

local Shared = script.Parent
local Config = Shared:WaitForChild("Config")
local Items = require(Config:WaitForChild("Items")) :: any
local Rarities = require(Config:WaitForChild("Rarities")) :: any
local ShelfOpen = require(Config:WaitForChild("ShelfOpen")) :: any
local ShelfBoxes = require(Config:WaitForChild("ShelfBoxes")) :: any
local Zones = require(Config:WaitForChild("Zones")) :: any
local Wheel = require(Config:WaitForChild("Wheel")) :: any
local Rewards = require(Config:WaitForChild("Rewards")) :: any
local Monetization = require(Config:WaitForChild("Monetization")) :: any
local OpenLuck = require(Shared:WaitForChild("OpenLuck")) :: any
local ZoneBoxOdds = require(Shared:WaitForChild("ZoneBoxOdds")) :: any

local ChanceDetails = {}

export type Parts = { Server: number?, Skill: number?, Personal: number?, Event: number? }
export type Line = { Id: string, Rarity: string?, Percent: number }

local function orderOf(rarityId: string): number
	local info = Rarities.ById[rarityId]
	return if info then info.Order else 0
end

local function sortLines(lines: { Line })
	table.sort(lines, function(a: Line, b: Line): boolean
		local ra, rb = orderOf(a.Rarity or a.Id), orderOf(b.Rarity or b.Id)
		if ra ~= rb then
			return ra > rb
		end
		return a.Id < b.Id
	end)
end

-- Objets d'une rareté pour une zone, comme Items.Pick, sinon la zone la plus proche qui en a (drawItemNear).
local function poolOf(zone: number, rarityId: string): { any }?
	local function at(z: number): { any }?
		local list = Items.AllZones[rarityId]
		if list ~= nil and Rarities.FirstZone[rarityId] ~= nil and not Rarities.Allows(z, rarityId) then
			return nil
		end
		if list == nil then
			local byRarity = Items.ByZone[z]
			list = if byRarity then byRarity[rarityId] else nil
		end
		return if list ~= nil and #list > 0 then list else nil
	end
	local found = at(zone)
	if found then
		return found
	end
	for distance = 1, #Zones do
		for _, other in { zone + distance, zone - distance } do
			if Zones[other] ~= nil then
				local list = at(other)
				if list then
					return list
				end
			end
		end
	end
	return nil
end

-- Ajoute à `items` (Id → %) les objets d'une rareté tirée avec la probabilité `percent`, au prorata de DrawWeight.
local function spread(items: { [string]: Line }, zone: number, rarityId: string, percent: number)
	local pool = poolOf(zone, rarityId)
	if pool == nil or percent <= 0 then
		return
	end
	local total = 0
	for _, item in pool do
		if not item.TutorialOnly then
			total += math.max(item.DrawWeight or 0, 0)
		end
	end
	if total <= 0 then
		return
	end
	for _, item in pool do
		local weight = if item.TutorialOnly then 0 else math.max(item.DrawWeight or 0, 0)
		if weight > 0 then
			local line = items[item.Id]
			if line == nil then
				line = { Id = item.Id, Rarity = item.Rarity, Percent = 0 }
				items[item.Id] = line
			end
			line.Percent += percent * weight / total
		end
	end
end

-- Les ×N possibles et leur probabilité (somme 1), et la chance appliquée pour chacun : comme drawLuckV2 (V2) ou
-- startReveal (avant V2).
local function luckOutcomes(parts: Parts): { { p: number, luck: number } }
	local reveal = ShelfOpen.Reveal or {}
	local event = if reveal.EventLuck then parts.Event else nil
	local entries: { any } = if reveal.TableLuck then ShelfOpen.LuckTable else { { Luck = 1, Weight = 1 } }
	if OpenLuck.V2 and reveal.TableLuck then
		local bought = OpenLuck.Bought({ Server = parts.Server, Skill = parts.Skill, Personal = parts.Personal })
		if type(bought) == "number" and bought > 1 then
			entries = OpenLuck.LuckTable(ShelfOpen.LuckTable, bought)
		end
	end
	local total = 0
	for _, entry in entries do
		total += math.max(entry.Weight, 0)
	end
	local out = {}
	if total <= 0 then
		return out
	end
	for _, entry in entries do
		local weight = math.max(entry.Weight, 0)
		if weight > 0 then
			local combineParts: any = { Table = math.max(entry.Luck, 1), Event = event, Server = parts.Server, Skill = parts.Skill }
			if OpenLuck.V2 then
				combineParts.Personal = parts.Personal
			end
			table.insert(out, { p = weight / total, luck = OpenLuck.Combine(combineParts) })
		end
	end
	return out
end

function ChanceDetails.Box(zone: number, boxRarity: string, parts: Parts?): { Rarities: { Line }, Items: { Line } }?
	if Zones[zone] == nil or Rarities.ById[boxRarity] == nil then
		return nil
	end
	local p: Parts = parts or ({} :: Parts)
	local rarities: { [string]: number } = {}
	for _, outcome in luckOutcomes(p) do
		local weights = ShelfBoxes.ContentWeights(boxRarity, outcome.luck, zone)
		if weights then
			local total = 0
			for _, weight in weights do
				total += math.max(weight, 0)
			end
			if total > 0 then
				for rarityId, weight in weights do
					if weight > 0 then
						rarities[rarityId] = (rarities[rarityId] or 0) + 100 * outcome.p * weight / total
					end
				end
			end
		end
	end
	local rarityLines: { Line } = {}
	local items: { [string]: Line } = {}
	for rarityId, percent in rarities do
		table.insert(rarityLines, { Id = rarityId, Rarity = rarityId, Percent = percent })
		spread(items, zone, rarityId, percent)
	end
	local itemLines: { Line } = {}
	for _, line in items do
		table.insert(itemLines, line)
	end
	sortLines(rarityLines)
	sortLines(itemLines)
	return { Rarities = rarityLines, Items = itemLines }
end

function ChanceDetails.PartsOf(player: Player): Parts
	return {
		Server = OpenLuck.ServerLuckFor(player),
		Skill = OpenLuck.SkillFactorOf(player),
		Personal = OpenLuck.PersonalFactorOf(player),
		Event = (workspace :: any):GetAttribute("LiveEventShelfLuck"),
	}
end

function ChanceDetails.ItemPercent(zone: number, boxRarity: string, itemId: string, parts: Parts?): number?
	local box = ChanceDetails.Box(zone, boxRarity, parts)
	if box == nil then
		return nil
	end
	for _, line in box.Items do
		if line.Id == itemId then
			return line.Percent
		end
	end
	return 0
end

function ChanceDetails.Shelf(zone: number, parts: Parts?): { any }
	local out = {}
	local odds = ShelfBoxes.ZoneOdds[zone]
	if odds == nil then
		return out
	end
	local total = 0
	for _, weight in odds do
		total += math.max(weight, 0)
	end
	for boxRarity, weight in odds do
		if weight > 0 and total > 0 then
			local box = ChanceDetails.Box(zone, boxRarity, parts)
			if box then
				table.insert(out, { Box = boxRarity, BoxPercent = 100 * weight / total, Rarities = box.Rarities, Items = box.Items })
			end
		end
	end
	table.sort(out, function(a: any, b: any): boolean
		return orderOf(a.Box) > orderOf(b.Box)
	end)
	return out
end

function ChanceDetails.ShelfStock(zone: number, serverLuck: number?): { Line }
	local out: { Line } = {}
	local base = ShelfBoxes.ZoneOdds[zone]
	if base == nil then
		return out
	end
	local odds = base
	-- Comme StoreHeistService.drawRarity.
	local multiplier = if OpenLuck.V2 then OpenLuck.Bought({ Server = serverLuck }) else 1
	if type(multiplier) == "number" and multiplier > 1 then
		odds = OpenLuck.StockOdds(odds, Rarities.List, multiplier)
	end
	local total = 0
	for _, rarity in Rarities.List do
		total += math.max(odds[rarity.Id] or 0, 0)
	end
	if total <= 0 then
		return out
	end
	for _, rarity in Rarities.List do
		-- Les raretés que la zone met en rayon sans bonus, même tombées à 0 % (maintenant et après l'achat : mêmes lignes).
		local weight = math.max(odds[rarity.Id] or 0, 0)
		if weight > 0 or (base[rarity.Id] or 0) > 0 then
			table.insert(out, { Id = rarity.Id, Rarity = rarity.Id, Percent = 100 * weight / total })
		end
	end
	sortLines(out)
	return out
end

function ChanceDetails.ServerLuckNow(): number?
	local value = (workspace :: any):GetAttribute("ServerLuck")
	return if type(value) == "number" and value == value and value > 1 then value else nil
end

function ChanceDetails.ServerLuckAfter(factor: number): number
	return math.max(ChanceDetails.ServerLuckNow() or 1, factor)
end

function ChanceDetails.ServerLuckQueue(factor: number): string
	local now = ChanceDetails.ServerLuckNow()
	if now == nil or factor >= now then
		return "Active"
	end
	local queued = (workspace :: any):GetAttribute(Monetization.ServerLuck.QueuedMaxAttribute)
	local waiting = if type(queued) == "number" and queued == queued then queued else 0
	return if waiting < factor then "Next" else "Queued"
end

function ChanceDetails.Wheel(parts: Parts?, bestZone: number): { any }
	local p: Parts = parts or ({} :: Parts)
	local luck = 1
	if OpenLuck.V2 then
		local value = OpenLuck.Bought({ Server = p.Server, Personal = p.Personal })
		luck = if type(value) == "number" and value >= 1 then value else 1
	end
	local percents = Wheel.Percents(Wheel.LuckyWeights(luck, OpenLuck.Shift))
	local out = {}
	for index, sector in Wheel.Sectors do
		local percent = percents[index] or 0
		local entry: any = { Index = index, Label = sector.Label, Percent = percent }
		local prize = sector.Prize
		if type(prize) == "table" and prize.Kind == "ZoneBox" then
			local rule = Rewards.ZoneBox[prize.Rule or ""]
			local zone = if rule then ZoneBoxOdds.Zone(rule, bestZone) else nil
			if rule and zone then
				local items: { [string]: Line } = {}
				for _, chance in ZoneBoxOdds.Chances(rule, zone) do
					spread(items, zone, chance.Id, percent * chance.Chance / 100)
				end
				local lines: { Line } = {}
				for _, line in items do
					table.insert(lines, line)
				end
				sortLines(lines)
				entry.Zone = zone
				entry.Items = lines
			end
		end
		table.insert(out, entry)
	end
	return out
end

return ChanceDetails
