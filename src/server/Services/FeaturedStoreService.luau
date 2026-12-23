--!strict
-- FeaturedStoreService (idée 1 du 22/12, pas encore choisie par Cantin ; Features.FeaturedStore / FeaturedStoreDev, valeurs :
-- Config/FeaturedStore) : à l'aube, une annonce désigne un magasin PNJ dont un ou deux colis sont garantis meilleurs jusqu'à la
-- nuit. Serveur seulement : aucun remote de plus, rien dans le profil.
--
--   Quand   : à chaque passage de la nuit au jour (NightCycleService.OnPhaseChanged), interrupteur lu à ce moment.
--   Zone    : tirée parmi celles que le joueur le moins avancé du serveur peut braquer : de la zone 1 à la dernière dont il
--             atteint les deux chiffres du panneau (Shared/AdvicePanel, les couleurs vues par le joueur). Joueurs très écartés
--             (Config MedianGap) : une aube sur deux, la zone médiane des présents, que la moitié d'entre eux au moins atteint.
--   Magasin : tiré dans cette zone ; jamais celui de l'aube d'avant, jamais un magasin en cours de braquage (ouvert, rideau en
--             attente, ouverture ou objet réservé) ou dont le remplissage est reporté (il effacerait les colis relevés).
--   Colis   : au plus Boxes (BoxesByZone) colis posés, tirés parmi ceux qui sont en dessous de la rareté garantie, remplacés par un colis de
--             cette rareté : la rareté juste au-dessus du colis typique de la zone (la médiane de Rarities.ZoneOdds). Aucun
--             colis baissé ni ajouté, aucune Luck changée : l'ouverture suit ensuite les règles de tout colis de cette rareté.
--   Rue ouverte la nuit (Cantin 23/12, NightStreetOpen) : l'aube remet aussi les magasins à neuf ; les colis relevés sont
--             posés après cette tournée (NightReset.AfterRound), jamais dans un magasin occupé qui l'attend encore.
--   Fin     : rien à défaire, le tirage de la nuit (StoreHeistService.RefillAll) remplace tous les colis.
-- Rien : serveur vide, aucun magasin possible. Le camion, le fourgon et la Fortune Tower sont des rayons d'événement, hors de la
-- liste des magasins ; la pluie d'objets tire sans rayon (DrawForZone).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Settings = require(Shared.Config.FeaturedStore)
local AnnounceConfig = require(Shared.Config.Announce)
local Rarities = require(Shared.Config.Rarities)
local Zones = require(Shared.Config.Zones)
local AdvicePanel = require(Shared.AdvicePanel)
local Announce = require(Shared.Announce)
local LiveFeatures = require(Shared.LiveFeatures)

local NightCycleService = require(script.Parent.NightCycleService)
local StoreHeistService = require(script.Parent.StoreHeistService)

local FeaturedStoreService = {}
FeaturedStoreService.Priority = 245 -- V0 : après StoreHeistService et NightCycleService

local random = Random.new()
local lastStoreId: string? = nil -- magasin vedette de l'aube d'avant
local medianTurn = true -- une aube sur deux : la zone médiane, si les joueurs sont très écartés (MedianGap)

-- Dernière zone que `player` peut braquer (1 au moins).
local function reachOf(player: Player): number
	local reach = 1
	for index = 2, #Zones do
		local damage, speed = AdvicePanel.levels(player, Zones[index])
		if damage ~= "Green" or speed ~= "Green" then
			break
		end
		reach = index
	end
	return reach
end

-- Rareté garantie dans la zone `zone` : celle juste au-dessus du colis typique (la rareté où la moitié des colis est
-- atteinte) ; nil si la zone n'a rien au-dessus.
local function guaranteedRarity(zone: number): Rarities.Rarity?
	local list = Rarities.ZoneRarities[zone]
	local odds = Rarities.ZoneOdds[zone]
	if list == nil or odds == nil then
		return nil
	end
	local total = 0
	for _, rarityId in list do
		total += odds[rarityId]
	end
	local sum = 0
	for index, rarityId in list do
		sum += odds[rarityId]
		if sum >= total / 2 then
			local above = list[index + 1]
			return if above then Rarities.ById[above] else nil
		end
	end
	return nil
end

-- Emplacements de `store` dont le colis posé est en dessous de `rarity`.
local function lowerSlots(store: any, rarity: Rarities.Rarity): { any }
	local slots: { any } = {}
	for _, slot in store.Slots do
		local box = slot.Box
		local current = if box ~= nil and box.Landed then Rarities.ById[box.Rarity] else nil
		if current ~= nil and current.Order < rarity.Order then
			table.insert(slots, slot)
		end
	end
	return slots
end

local function announce(store: any, rarity: Rarities.Rarity, count: number)
	local values: { [string]: string } = {
		store = StoreHeistService._Shelves.NameOf(store),
		rarity = rarity.DisplayNameUpper,
		count = tostring(count),
		zone = tostring(store.Zone),
	}
	local template = if count == 1 then Settings.OneText else Settings.ManyText
	local plain = string.gsub(template, "{(%a+)}", values)
	values.rarity = Announce.rarityText(rarity)
	local message = string.gsub(template, "{(%a+)}", values)
	local detail = string.gsub(Settings.Detail, "{(%a+)}", values)
	Announce.send(message, detail, AnnounceConfig.BoxIconPrefix .. rarity.Id, plain, nil, Settings.Hold)
end

local function onDawn()
	local players = Players:GetPlayers()
	if #players == 0 or not LiveFeatures.On("FeaturedStore") then
		return
	end
	local reaches: { number } = {}
	for _, player in players do
		table.insert(reaches, reachOf(player))
	end
	table.sort(reaches)
	local first, reach = 1, reaches[1]
	local median = reaches[#reaches // 2 + 1]
	medianTurn = not medianTurn
	if medianTurn and median - reach >= Settings.MedianGap then
		first, reach = median, median
	end
	local shelves = StoreHeistService._Shelves
	local byZone: { [number]: { any } } = {}
	local zones: { number } = {}
	for _, store in shelves.Stores do
		local zone: number = store.Zone
		local rarity = if zone >= first and zone <= reach then guaranteedRarity(zone) else nil
		if
			rarity ~= nil
			and store.Id ~= lastStoreId
			and not (store.Open or store.ShutterPending or store.RefillPending or store.ResetPending or shelves.IsBusy(store))
			and #lowerSlots(store, rarity) > 0
		then
			if byZone[zone] == nil then
				byZone[zone] = {}
				table.insert(zones, zone)
			end
			table.insert(byZone[zone], store)
		end
	end
	if #zones == 0 then
		return
	end
	local zone = zones[random:NextInteger(1, #zones)]
	local store = byZone[zone][random:NextInteger(1, #byZone[zone])]
	local rarity = guaranteedRarity(zone) :: Rarities.Rarity
	local slots = lowerSlots(store, rarity)
	local count = math.min(Settings.BoxesByZone[zone] or Settings.Boxes, #slots)
	for _ = 1, count do
		local slot: any = table.remove(slots, random:NextInteger(1, #slots))
		shelves.Remove(slot)
		shelves.Place(slot, rarity.Id)
	end
	lastStoreId = store.Id
	announce(store, rarity, count)
	print(`[FeaturedStoreService] aube : {store.Id} (zone {zone}), {count} colis {rarity.Id} garantis ; zones possibles : {first} à {reach}`)
end

function FeaturedStoreService.Init()
	NightCycleService.OnPhaseChanged(function(phase, previous)
		if previous == "Night" and phase ~= "Night" then
			local reset = StoreHeistService.NightReset
			if reset and reset.Active() then
				reset.AfterRound(function()
					if not NightCycleService.IsNight() then
						onDawn()
					end
				end)
			else
				onDawn()
			end
		end
	end)
end

return FeaturedStoreService
