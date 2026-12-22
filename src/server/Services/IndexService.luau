--!strict
-- IndexService (DEV-111) : l'index des objets (Partie 2, section 3.4 ; avancé avant la MAJ 2, liaison
-- L-071 point 1). Règles communes au serveur et au client : Config/Index. Écran : IndexController.
--
-- Rôle :
--   - découverte : un objet du catalogue (Config/Items) est découvert la première fois que le joueur
--     le possède. Profil v4 (DataService, Types/Profile) : Index[ItemId] = os.time() de la
--     découverte, écrit une seule fois (une 2e copie ne change rien) et jamais retiré (objet volé,
--     remis à une renaissance : il reste découvert). Les points d'entrée d'un objet dans Items :
--       * l'objet sorti d'un colis sur place (rayon, camion, coffre) et ramené en zone safe, et l'objet
--         donné (UnboxService : stowItem et GiveItem appellent IndexService.Discover) ; vague 52 (a170) :
--         l'accroche UnboxService.OnBoxOpened (ouverture en base, retirée par a158) est retirée ;
--       * le vol à un autre joueur, au dépôt (PvPService.OnTheftEnded, résultat « Stolen ») ;
--       * filet, au chargement du profil : un objet possédé (Items : l'inventaire, les présentoirs et
--         le coffre-fort) qui manque à l'Index y est ajouté, sans message, à sa date d'obtention. La
--         migration v3 → v4 (DataService) fait déjà ce compte pour les profils existants ; le filet
--         rattrape un objet entré par un chemin qui n'appelle pas Discover.
--     Tout autre code qui ajoute un objet à Items (récompense, échange…) appelle IndexService.Discover.
--   - envoi au client : attribut Index.Attribute (« IndexDiscovered ») du Player, posé au chargement
--     puis à chaque découverte : les ItemId découverts, dans l'ordre du catalogue, séparés par des
--     virgules (Index.Encode). Rien n'est lu du client, sauf la réclamation (plus bas).
--   - récompense d'une zone complète (tous ses objets ; les Secrets n'appartiennent à aucune zone).
--     Vague 61 (a201, décision de Clément du 2026-11-15, L-192, qui remplace celle de la vague 59, L-183) :
--     UN OBJET SEULEMENT (de l'argent dès la zone 7, Cantin 22/12 : ZoneRewards[zone].Cash), Index.ZoneRewards[zone].Item, une seule fois par zone et par joueur, QUAND IL LA
--     RÉCLAME (L-127 point 2) : une arme (ToolService.Grant) ou une aura ou un trail (CosmeticService.Grant),
--     ajouté aux possédés sans être équipé ; déjà possédé : rien de plus. Ni argent, ni Vitesse, ni diamants
--     (la prime et la Vitesse d'a191 sont retirées). Les anciens bonus en pour cent (+5 % de revenus et +3 %
--     de vitesse par zone complète) n'existent plus non plus. Choix le plus sûr : rien n'est versé deux fois
--     et rien de ce qui est dans le profil n'est repris (argent ou Vitesse déjà versés par a191 : gardés).
--     Une zone déjà réclamée avant (entrée dans IndexRewards, rien dans IndexGifts) reçoit au chargement
--     suivant l'objet seulement, une fois.
--     Remote ClaimIndexReward(zone) depuis le bouton de réclamation de l'écran (la zone affichée), ou
--     ClaimIndexReward() sans zone (UnlockedBar.ClaimAllButton de la v3 : toutes les zones complètes pas
--     encore réclamées, en une demande). Le serveur revérifie tout d'après le profil (index ouvert, zone
--     complète, pas déjà réclamée). Profil : IndexRewards[« zone »] = os.time() de la réclamation et
--     IndexGifts[« zone »] = os.time() du don de l'objet, notés avant le don
--     (jamais deux fois, même pour deux demandes d'affilée : sans yield). Rien à réclamer : rien ne change
--     (l'attribut est reposé pour remettre le client d'accord). Attribut Index.ClaimedAttribute
--     (« IndexClaimed ») du Player : les zones réclamées, « 1,3 » (Index.EncodeZones), posé au chargement et
--     à chaque réclamation ; le client en tire les pastilles « ! ».
--     Notify (MESSAGES.ZoneComplete, « Info ») au moment où la zone se complète : la récompense attend
--     d'être réclamée.
-- Vague GC6 (a410, MAJ 7, Partie 2 section 3.4) : colonnes de mutations (Shared/IndexMutations). Chaque effet de
--   mutation obtenu pour un objet est noté dans le profil (IndexMutations[ItemId][Effet] = os.time()), jamais retiré :
--   à chaque Discover (même d'un objet déjà découvert : une 2e copie peut porter un autre effet) et au chargement, les
--   objets possédés (Items) sont relus. Attribut IndexMutations.Attribute (« IndexMutations ») du Player, posé au
--   chargement puis à chaque effet nouveau. Aucune récompense (V0), noté même à Features.Index = false.
-- Première rareté rapportée d'une zone (Cantin 22/12, L-995 point 4 ; Features.RarityDiscoverySpeed / …Dev, lu à chaque fois) :
--   PayRarityFind, appelé par UnboxService quand un objet venu d'un magasin de la map est rangé, pour celui qui le range, même si
--   un autre l'a pris ou porté avant lui (Cantin 22/12), et par lui seul (cadeau, admin, vol entre joueurs, camion, fourgon,
--   pluie, caisse Robux : ni prime, ni couple pris). Profil :
--   RarityFinds[« zone:rareté »] = true, une fois à vie ; absent au chargement (ou au premier rangement après l'allumage) : rempli
--   depuis l'Index, sans rien verser. Illisible : rien n'est versé. Coupé : ni lu ni écrit.
-- Features.Index à false (MAJ 2 pas ouverte) : les découvertes sont notées et l'attribut posé quand
-- même (rien n'est perdu à l'ouverture), mais ni récompense (réclamation refusée, rien donné au
-- chargement), ni message.
--
-- API (côté serveur) :
--   IndexService.Discover(player, itemId) -> boolean
--       Note l'objet comme découvert ; true s'il ne l'était pas. false : déjà découvert, ItemId inconnu
--       du catalogue ou profil pas chargé. Sans yield.
--   IndexService.PayRarityFind(player, itemId, storeZone) -> number?
--       Speed de base versée pour la première rareté de la zone, ou nil. À appeler avant Discover. Sans yield.
--   IndexService.IsDiscovered(player, itemId) -> boolean
--   IndexService.GetCompletedZones(player) -> { number }   zones complètes, dans l'ordre
--   IndexService.GetClaimableZones(player) -> { number }   zones complètes dont la récompense attend
--   IndexService.Claim(player, zone?) -> number
--       Ce que fait le remote ClaimIndexReward : réclame la récompense de `zone` (nil = toutes les zones
--       complètes pas encore réclamées) ; renvoie le nombre de récompenses versées (0 : refus). Sans yield.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Features = require(Shared.Config.Features)
local Format = require(Shared.Format)
local Index = require(Shared.Config.Index)
local Items = require(Shared.Config.Items)
local IndexMutations = require(Shared.IndexMutations)
local Net = require(Shared.Net.Net)
local ProfileTypes = require(Shared.Types.Profile)

local DataService = require(script.Parent.DataService)
local PvPService = require(script.Parent.PvPService)

type Data = ProfileTypes.Data

local IS_STUDIO = RunService:IsStudio()

-- Audit 13/12 (Features.IndexToolRefresh / IndexToolRefreshDev, jeu DEV : Config/ProductIds chargé s'il est là ; sans lui,
-- jeu PROD) : une arme donnée republie OwnedTools (ShopService.RefreshPlayer, comme RewardService). Coupé : comme avant.
local IS_DEV: boolean = (function(): boolean
	local ok, ids = pcall(function(): any
		return require(Shared.Config.ProductIds)
	end)
	return ok and type(ids) == "table" and ids.IsDev == true
end)()
local TOOL_REFRESH: boolean = (Features :: any).IndexToolRefresh == true or ((Features :: any).IndexToolRefreshDev == true and IS_DEV)

-- Messages lus par le joueur (Notify), en anglais (L-036). V0 proposé, absent du doc : %d = numéro de
-- la zone (celui des arches, « ZONE 3 »), %s = la récompense à réclamer (Index.ZoneRewardText).
local MESSAGES = {
	ZoneComplete = "Zone %d complete! Claim %s in the Index!",
}
-- Catégorie de ce Notify : une bonne nouvelle, rien n'est refusé.
local NOTIFY_KIND = "Info"
local FIND_KIND = "Success" -- prime d'une première rareté : texte vert, comme « Item secured! »
-- Résultat d'OnTheftEnded quand l'objet est déposé chez le voleur (PvPService.TheftResult).
local STOLEN = "Stolen"

local IndexService = {}

local enabled = false

local function log(message: string)
	if IS_STUDIO then
		print(`[IndexService] {message}`)
	end
end

local function notify(player: Player, message: string)
	local ok, err = pcall(function()
		Net.Server.Notify:Fire(player, message, NOTIFY_KIND)
	end)
	if not ok then
		warn(`[IndexService] Notify vers {player.Name} : {err}`)
	end
end

-- Index du profil (v4). Un Index illisible (profil abîmé) repart vide, avec un avertissement.
local function indexOf(player: Player, data: Data): { [string]: number }
	local index: any = (data :: any).Index
	if type(index) ~= "table" then
		warn(`[IndexService] {player.Name} : Index du profil illisible ({typeof(index)}), repart vide`)
		index = {}
		data.Index = index
	end
	return index
end

-- Colonnes de mutations du profil (champ du gabarit ; absent d'un vieux profil : créé). Illisible : repart vide.
local function mutationsOf(player: Player, data: Data): IndexMutations.Book
	local book: any = (data :: any).IndexMutations
	if type(book) ~= "table" then
		if book ~= nil then
			warn(`[IndexService] {player.Name} : IndexMutations du profil illisible ({typeof(book)}), repart vide`)
		end
		book = {}
		;(data :: any).IndexMutations = book
	end
	return book
end

-- Relit les objets possédés (Items) : chaque effet de mutation pas encore noté l'est, à la date d'obtention de
-- l'objet. Attribut reposé si quelque chose change (ou si `force`). Sans yield.
local function noteMutations(player: Player, data: Data, force: boolean?)
	local book = mutationsOf(player, data)
	local now = os.time()
	local added = 0
	local items: any = data.Items
	if type(items) == "table" then
		for _, entry in items do
			if type(entry) == "table" and type(entry.Id) == "string" then
				local at = entry.At
				local when = if type(at) == "number" and at == at and at > 0 then at else now
				if IndexMutations.Note(book, entry.Id, entry.Mutation, when) then
					added += 1
				end
			end
		end
	end
	if added > 0 or force then
		player:SetAttribute(IndexMutations.Attribute, IndexMutations.Encode(book))
	end
	if added > 0 then
		log(`{player.Name} : {added} mutation(s) nouvelle(s) dans l'index`)
	end
end

-- Attribut du joueur, d'après son Index.
local function publish(player: Player, index: { [string]: number })
	player:SetAttribute(Index.Attribute, Index.Encode(index))
end

local function zonesText(index: { [string]: number }): string
	local zones: { string } = {}
	for _, zone in Index.CompletedZones(index) do
		table.insert(zones, tostring(zone))
	end
	return if #zones > 0 then table.concat(zones, ", ") else "aucune"
end

-- Date de découverte d'un objet déjà possédé : sa date d'obtention si elle est lisible, sinon `now`.
local function obtainedAt(entry: any, now: number): number
	local at = if type(entry) == "table" then entry.At else nil
	if type(at) == "number" and at == at and at > 0 then
		return at
	end
	return now
end

-- Un carnet du profil (IndexRewards, IndexGifts) : la table (nil = aucune entrée encore), et false si le
-- champ est illisible (profil abîmé : on ne sait plus ce qui est versé ; repartir vide paierait deux fois).
local function bookOf(player: Player, data: Data, field: string): ({ [string]: number }?, boolean)
	local book: any = (data :: any)[field]
	if book ~= nil and type(book) ~= "table" then
		warn(`[IndexService] {player.Name} : {field} illisible ({typeof(book)}), rien n'est versé`)
		return nil, false
	end
	return book, true
end

-- Le carnet `field`, créé vide s'il manque (à n'appeler qu'après bookOf lisible).
local function ensureBook(data: Data, field: string): { [string]: number }
	local book: any = (data :: any)[field]
	if type(book) ~= "table" then
		book = {}
		;(data :: any)[field] = book
	end
	return book
end

-- Attribut IndexClaimed : les zones réclamées. Champ illisible : toutes les zones complètes comptent
-- comme réclamées (rien n'est montré à réclamer, puisque rien ne serait versé).
local function publishClaimed(player: Player, data: Data)
	local paid, readable = bookOf(player, data, "IndexRewards")
	local text: string
	if readable then
		text = Index.EncodeZones(paid or {})
	else
		local all: { [number]: boolean } = {}
		for _, zone in Index.CompletedZones(indexOf(player, data)) do
			all[zone] = true
		end
		text = Index.EncodeZones(all)
	end
	player:SetAttribute(Index.ClaimedAttribute, text)
end

-- L'objet de la récompense : arme (ToolService) ou aura et trail (CosmeticService), requis ici seulement
-- (ils ne servent qu'au don). Une erreur n'arrête pas la réclamation : avertissement, objet pas donné.
local function grantItem(player: Player, kind: string, id: string): boolean
	local ok, result = pcall(function(): any
		if kind == "Weapon" then
			local granted = (require(script.Parent.ToolService) :: any).Grant(player, id)
			if granted == true and TOOL_REFRESH then
				(require(script.Parent.ShopService) :: any).RefreshPlayer(player) -- attribut OwnedTools (inventaire, boutique d'armes)
			end
			return granted
		end
		return (require(script.Parent.CosmeticService) :: any).Grant(player, id)
	end)
	if not ok or result ~= true then
		warn(`[IndexService] {player.Name} : {kind} {id} pas donné ({if ok then tostring(result) else result})`)
		return false
	end
	return true
end

-- L'objet de la zone `zone`, noté dans IndexGifts avant le don. Sans yield.
-- L-645 (Features.AurasRemoved, relu au don) : une aura est remplacée par son prix en argent (Index.ZoneRewardCash).
local function giveGifts(player: Player, data: Data, zone: number)
	local reward = Index.ZoneReward(zone)
	if reward == nil then
		return
	end
	ensureBook(data, "IndexGifts")[tostring(zone)] = os.time()
	local cash = Index.ZoneRewardCash(zone)
	local item = reward.Item
	if item == nil then
		-- Récompense en argent (Cantin 22/12, zones 7 et plus).
		if cash == nil or DataService.AddCash(player, cash) == nil then
			warn(`[IndexService] {player.Name} : zone {zone}, {cash} $ pas versés`)
			return
		end
		log(`{player.Name} : zone {zone}, {cash} $ donnés`)
		return
	end
	if cash ~= nil then
		if cash > 0 and DataService.AddCash(player, cash) == nil then
			warn(`[IndexService] {player.Name} : zone {zone}, {cash} $ (à la place de l'aura {item.Id}) pas versés`)
			return
		end
		log(`{player.Name} : zone {zone}, {cash} $ donnés à la place de l'aura {item.Id} (auras retirées)`)
		return
	end
	grantItem(player, item.Kind, item.Id)
	log(`{player.Name} : zone {zone}, {item.Kind} {item.Id} donné`)
end

-- Zone `zone` complétée : message (la récompense attend d'être réclamée). Sans yield.
local function announce(player: Player, zone: number)
	if DataService.Get(player) == nil or not enabled then
		return
	end
	notify(player, string.format(MESSAGES.ZoneComplete, zone, Index.ZoneRewardText(zone)))
end

-- Réclamation (remote ClaimIndexReward) : la récompense de `wanted`, ou de toutes les zones complètes pas
-- encore réclamées si `wanted` est nil ; chacune notée avant le don, une seule fois. Renvoie le nombre de
-- récompenses versées. Sans yield. Rien si l'index est fermé ou le profil pas chargé.
local function claim(player: Player, wanted: number?): number
	local data = DataService.Get(player)
	if data == nil or not enabled then
		return 0
	end
	local paid, readable = bookOf(player, data, "IndexRewards")
	local gifts, giftsReadable = bookOf(player, data, "IndexGifts")
	if not readable or not giftsReadable then
		publishClaimed(player, data)
		return 0
	end
	local count = 0
	for _, zone in Index.CompletedZones(indexOf(player, data)) do
		local key = tostring(zone)
		if (wanted == nil or wanted == zone) and (paid == nil or paid[key] == nil) then
			-- Noté avant le don : jamais deux fois, même si la suite échoue.
			ensureBook(data, "IndexRewards")[key] = os.time()
			paid = data.IndexRewards
			count += 1
			if gifts == nil or gifts[key] == nil then
				giveGifts(player, data, zone)
				gifts = data.IndexGifts
			end
			log(`{player.Name} : récompense de la zone {zone} réclamée`)
		end
	end
	if count == 0 then
		log(`{player.Name} : rien à réclamer ({if wanted then `zone {wanted}` else "toutes"})`)
	end
	publishClaimed(player, data)
	return count
end

-- Chargement : une zone réclamée avant (entrée dans IndexRewards, rien dans IndexGifts) reçoit l'objet de
-- la récompense, une fois, rien d'autre.
local function catchUpGifts(player: Player, data: Data)
	local paid, readable = bookOf(player, data, "IndexRewards")
	local gifts, giftsReadable = bookOf(player, data, "IndexGifts")
	if not readable or not giftsReadable or paid == nil then
		return
	end
	for zone = 1, Index.ZoneCount do
		local key = tostring(zone)
		if paid[key] ~= nil and (gifts == nil or gifts[key] == nil) then
			giveGifts(player, data, zone)
			gifts = data.IndexGifts
		end
	end
end

local function onClaimIndexReward(player: Player, zone: number?)
	if zone ~= nil and (type(zone) ~= "number" or zone ~= math.floor(zone) or zone < 1 or zone > Index.ZoneCount) then
		return -- zone hors de l'index (Net borne déjà le type)
	end
	claim(player, zone)
end

-- Note `itemId` comme découvert ; message de zone complète `delay` s plus tard (pour un colis : à la
-- révélation). La récompense attend d'être réclamée.
local function discover(player: Player, itemId: string, delay: number?): boolean
	local data = DataService.Get(player)
	local item = Items.ById[itemId]
	if data == nil or item == nil then
		return false
	end
	noteMutations(player, data)
	local index = indexOf(player, data)
	if index[itemId] ~= nil then
		return false
	end
	index[itemId] = os.time()
	publish(player, index)
	local zone = item.Zone
	-- Le gros lot d'une zone ne la complète pas : trouvé après coup, pas de second message.
	local completed = zone ~= nil and not Index.IsJackpot(item) and Index.IsZoneComplete(index, zone)
	log(`{player.Name} : {itemId} découvert ({Index.CountAll(index)} / {Index.Total}){if completed then `, zone {zone} complète` else ""}`)
	if completed and enabled then
		local completedZone = zone :: number
		local wait = if type(delay) == "number" and delay == delay and delay > 0 then delay else 0
		if wait > 0 then
			-- Parti avant : rien de perdu, la récompense attend d'être réclamée.
			task.delay(wait, function()
				if player.Parent == Players then
					announce(player, completedZone)
				end
			end)
		else
			announce(player, completedZone)
		end
	end
	return true
end

-- Première rareté rapportée d'une zone : voir l'en-tête. Shared/LiveFeatures absent (faux arbre d'un banc) : coupé.
local function rarityFindsOn(): boolean
	local ok, on = pcall(function(): any
		return (require(Shared.LiveFeatures) :: any).On("RarityDiscoverySpeed")
	end)
	return ok and on == true
end

-- Les couples du profil ; absents : remplis une fois depuis l'Index. nil : illisibles (rien n'est versé).
local function findsOf(player: Player, data: Data): { [string]: boolean }?
	local finds: any = (data :: any).RarityFinds
	if finds == nil then
		finds = Index.FindsFromIndex(indexOf(player, data))
		;(data :: any).RarityFinds = finds
	elseif type(finds) ~= "table" then
		warn(`[IndexService] {player.Name} : RarityFinds illisible ({typeof(finds)}), rien n'est versé`)
		return nil
	end
	return finds
end

local function payRarityFind(player: Player, itemId: string, storeZone: number): number?
	local data = DataService.Get(player)
	local item = Items.ById[itemId]
	if data == nil or item == nil or not rarityFindsOn() then
		return nil
	end
	local finds = findsOf(player, data)
	local zone = Index.FindZone(item, storeZone)
	local amount = Index.RarityFinds.Speed[zone]
	local key = Index.FindKey(zone, item.Rarity)
	if finds == nil or amount == nil or finds[key] ~= nil then
		return nil
	end
	local StatsService = require(script.Parent.StatsService) :: any
	-- Le couple est noté avant le versement : une erreur en route ne paie jamais deux fois. Refus net (nil) : rendu.
	finds[key] = true
	if StatsService.AddSpeed(player, amount) == nil then
		finds[key] = nil
		return nil
	end
	log(`{player.Name} : première rareté {item.Rarity} de la zone {zone}, +{amount} de Speed`)
	-- La Speed montrée est celle du HUD (× trail), comme les packs et les récompenses.
	local ok, trail = pcall(StatsService.GetTrailMultiplier, player)
	local factor = if ok and type(trail) == "number" and trail > 0 and trail < math.huge then trail else 1
	Net.Server.Notify:Fire(player, string.format(Index.RarityFinds.Message, Format.short(amount * factor)), FIND_KIND)
	return amount
end

-- Chargement du profil : filet (objets possédés absents de l'Index), puis attribut et zones réclamées.
local function onProfileLoaded(player: Player)
	local data = DataService.Get(player)
	if data == nil then
		return
	end
	local index = indexOf(player, data)
	local now = os.time()
	local added = 0
	for _, entry in data.Items :: { [string]: any } do
		local itemId = if type(entry) == "table" then entry.Id else nil
		if type(itemId) == "string" and Items.ById[itemId] ~= nil and index[itemId] == nil then
			index[itemId] = obtainedAt(entry, now)
			added += 1
		end
	end
	if rarityFindsOn() then
		findsOf(player, data) -- avant tout cadeau de la séance : il ne prendra pas la prime d'une rareté
	end
	publish(player, index)
	noteMutations(player, data, true)
	local extra = if added > 0 then `, dont {added} objet(s) possédé(s) ajouté(s) au chargement` else ""
	log(`{player.Name} : {Index.CountAll(index)} / {Index.Total} objet(s) découvert(s){extra} ; zone(s) complète(s) : {zonesText(index)}`)
	-- Zones réclamées (pastilles du client) ; les récompenses dues attendent d'être réclamées.
	publishClaimed(player, data)
	if enabled then
		-- Au tour suivant : le don attend que les services suivent le joueur (son PlayerAdded),
		-- qui peut passer après un profil chargé sans attente.
		task.defer(function()
			local loaded = DataService.Get(player)
			if loaded ~= nil and player.Parent == Players then
				catchUpGifts(player, loaded)
			end
		end)
	end
end

local function onTheftEnded(thief: Player, _victim: Player, itemId: string, result: string, _reason: string)
	if result == STOLEN then
		discover(thief, itemId, nil)
	end
end

------------------------------------------------------------------------------
-- API
------------------------------------------------------------------------------

function IndexService.Discover(player: Player, itemId: string): boolean
	if type(itemId) ~= "string" then
		return false
	end
	return discover(player, itemId, nil)
end

function IndexService.PayRarityFind(player: Player, itemId: string, storeZone: number): number?
	return payRarityFind(player, itemId, storeZone)
end

function IndexService.IsDiscovered(player: Player, itemId: string): boolean
	local data = DataService.Get(player)
	local index: any = if data then (data :: any).Index else nil
	return type(index) == "table" and index[itemId] ~= nil
end

function IndexService.GetCompletedZones(player: Player): { number }
	local data = DataService.Get(player)
	local index: any = if data then (data :: any).Index else nil
	if type(index) ~= "table" then
		return {}
	end
	return Index.CompletedZones(index)
end

function IndexService.GetClaimableZones(player: Player): { number }
	local data = DataService.Get(player)
	if data == nil or not enabled then
		return {}
	end
	local paid, readable = bookOf(player, data, "IndexRewards")
	if not readable then
		return {}
	end
	return Index.ClaimableZones(indexOf(player, data), Index.DecodeZones(Index.EncodeZones(paid or {})))
end

function IndexService.Claim(player: Player, zone: number?): number
	return claim(player, zone)
end

function IndexService.Init()
	enabled = Features.Index == true
	Net.Server.ClaimIndexReward:Connect(onClaimIndexReward)
	if not enabled then
		print("[IndexService] Features.Index = false : découvertes notées, sans récompense ni message")
	end
	DataService.OnProfileLoaded(onProfileLoaded)
	PvPService.OnTheftEnded(onTheftEnded)
end

return IndexService
