--!strict
-- GiftService (Cantin 18/12 : « dans le shop, il y a le petit bouton cadeau […] pour permettre d'offrir cette chose-là à un
-- autre joueur ») : cadeaux Robux. Interrupteur Features.RobuxGift / RobuxGiftDev (Monetization.GiftsOn, lu à chaque
-- demande) ; offres, Ids, textes et réglages : Config/Monetization.Gifts ; écran : GiftController, côté client.
-- Offres offrables : les consommables de la boutique (packs de Cash et de Speed, ×2 Cash et ×2 Speed de 30 min, Lock 10 min)
-- et les gamepasses, VIP compris (Cantin 18/12 ; Features.RobuxGiftPasses / RobuxGiftPassesDev, Monetization.GiftPassesOn lu
-- à chaque demande : coupé, aucun gamepass n'est proposé, mais un cadeau de gamepass déjà payé reste reçu et livré).
-- Cartes à paliers (échelles ×N Cash et ×N Speed) : Réserve (Cantin 18/12, Features.RobuxGiftTiers / RobuxGiftTiersDev à
-- false, Monetization.GiftProposed) : pas proposées ; restent offrables VIP, Auto Collect, Long Lock et +4 Displays.
--
-- Pourquoi un produit « cadeau » par offre : Roblox ne vend ni gamepass ni produit « pour un autre », et un reçu ne porte
-- aucune note. Avec le produit normal, un reçu rappelé plus tard (acheteur parti, autre serveur) ne se distinguerait pas d'un
-- achat pour soi : l'effet irait au mauvais joueur. L'Id du produit cadeau dit à lui seul « c'est un cadeau de telle offre » ;
-- seul le destinataire vient d'une intention, écrite dans le profil sauvegardé de l'acheteur avant la fenêtre d'achat.
--
-- Demande (remote GiftPrompt(key, userId), tout est revérifié ici, rien de sensible ne vient du client) :
--   interrupteur allumé, boutique allumée, achats permis, offre offrable et créée (Id ≠ 0), destinataire présent sur ce
--   serveur, profil chargé, différent de l'acheteur, qui ne possède pas déjà le gamepass (ni un palier plus haut de la même
--   échelle, ni ce cadeau en attente dans son profil ou dans sa DataStore (lue avant la fenêtre), ni une fenêtre d'achat déjà
--   ouverte pour lui par un autre, ni ce cadeau payé sur ce serveur et pas encore donné), et à qui le don du produit
--   est possible maintenant (la même règle qu'un reçu) ; une seule fenêtre de cadeau à la fois par acheteur
--   (Gifts.OfferSeconds). Refus : message à l'acheteur, rien d'autre. Accepté : GiftIntents[clé du produit cadeau] =
--   { To, Name, At } dans Monetization du profil de l'acheteur (sauvegarde demandée), puis PromptProductPurchase.
--   Fenêtre fermée sans achat (PromptProductPurchaseFinished) : intention retirée.
--
-- Reçu d'un produit cadeau (MonetizationService.Gift.receipt, appelé par ProcessReceipt avec le profil de l'acheteur chargé) :
--   1. PurchaseId déjà dans Purchases de l'acheteur : rien de plus (sauvegarde attendue, comme tout reçu) ;
--   2. destinataire : celui déjà lié à ce PurchaseId (GiftSent), sinon l'intention de ce produit, liée au reçu et retirée dans
--      la même exécution, sans yield ; ni l'un ni l'autre (serveur arrêté avant toute sauvegarde) : NotProcessedYet, rien
--      donné, rien noté, acheteur prévenu (on ne garde pas des Robux sans savoir à qui donner) ;
--   3. le cadeau est écrit dans la DataStore des cadeaux, clé du destinataire (UpdateAsync, une entrée par PurchaseId : la
--      même écriture rejouée ne l'ajoute pas deux fois) ; écriture ratée : NotProcessedYet, rien noté ;
--   4. alors seulement le PurchaseId est noté dans Purchases de l'acheteur, et PurchaseGranted quand sa sauvegarde le contient.
--   Le cadeau est donc durable avant que les Robux soient acceptés : destinataire parti, serveur arrêté, rien n'est perdu.
--
-- Réception (destinataire présent : juste après le reçu, Gifts.FirstDelay s après le chargement de son profil, puis toutes
-- les Gifts.PollSeconds s) : la liste de la DataStore entre dans GiftInbox de son profil, sauf les PurchaseId déjà dans
-- GiftInbox ou GiftDone ; chaque cadeau de GiftInbox est donné (MonetizationService.Gift.grant) et passe dans GiftDone dans
-- la même exécution, sans yield ; les entrées ne sont retirées de la DataStore qu'une fois la sauvegarde du profil faite avec
-- elles. Jamais deux fois : un PurchaseId de GiftDone n'est plus jamais donné, même si le reçu ou la DataStore le ramènent.
-- Don impossible maintenant (même règle qu'un reçu) ou en erreur : il reste dans GiftInbox et se refait plus tard (au plus
-- Receipts.PendingMaxTries erreurs, puis gardé : à compenser à la main). Gamepass que le destinataire a acquis entre-temps :
-- donné quand même (noté dans GiftedPasses ; le cadeau est payé).
-- Messages : au destinataire « <Nom> gifted you <offre>! », annonce à tout le serveur (Shared/Announce), à l'acheteur à
-- l'acceptation du reçu.
--
-- Sans produit cadeau créé (tous les Ids à 0, jeu TEST compris) : ni DataStore ouverte, ni lecture, ni boucle, ni écriture de
-- profil. Interrupteur coupé avec des produits créés : aucune fenêtre d'achat ; reçus et cadeaux déjà payés toujours livrés.
--
-- Limite connue (V0) : si le signal de fin de fenêtre se perd, que l'acheteur a payé, que son reçu tarde plus de
-- Gifts.OfferSeconds et qu'il offre entre-temps la même offre à un autre joueur, le premier reçu va au second destinataire et
-- le second reçu attend (NotProcessedYet). Rien n'est donné deux fois ni accepté sans don.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Monetization = require(Shared.Config.Monetization)
local Net = require(Shared.Net.Net)
local Announce = require(Shared.Announce)

local DataService = require(script.Parent.DataService)
local MonetizationService = require(script.Parent.MonetizationService)
local TelemetryService = require(script.Parent.TelemetryService)

type GiftOffer = Monetization.GiftOffer
type Entry = { Id: string, Key: string, From: number, FromName: string, At: number }
type Window = { offer: GiftOffer, to: number, at: number, paid: boolean }

local GIFTS = Monetization.Gifts
-- Ce que MonetizationService donne pour le destinataire (covered, problem, grant) et attend pour le reçu (receipt).
local Gift: any = MonetizationService.Gift
local IS_STUDIO = RunService:IsStudio()
local LOOP_STEP = 5 -- s : cadence de la boucle des relectures (chaque joueur n'est relu que toutes les Gifts.PollSeconds s)

local GiftService = {}
GiftService.Priority = 160 -- après MonetizationService (150)

local windows: { [Player]: Window } = {}
-- [UserId du destinataire][clé du gamepass] = acheteur dont la fenêtre d'achat est ouverte pour ce cadeau
local reserved: { [number]: { [string]: Player } } = {}
local claiming: { [Player]: boolean } = {}
local claimAgain: { [Player]: boolean } = {}
local nextPoll: { [Player]: number } = {}
local fresh: { [Player]: boolean } = {} -- profil chargé, première relecture pas encore faite
local asking: { [Player]: boolean } = {} -- demande de cadeau en cours de vérification (lecture de la DataStore)
-- [UserId du destinataire][clé du gamepass] = nombre de cadeaux de ce gamepass payés sur ce serveur et pas encore donnés
local inFlight: { [number]: { [string]: number } } = {}
local store: any = nil
local storeTried = false

------------------------------------------------------------------------------
-- Outils
------------------------------------------------------------------------------

local function log(message: string)
	if IS_STUDIO then
		print(`[GiftService] {message}`)
	end
end

local function notify(player: Player, message: string)
	if player.Parent ~= Players then
		return
	end
	local ok, err = pcall(function()
		Net.Server.Notify:Fire(player, message, "Info")
	end)
	if not ok then
		warn(`[GiftService] Notify vers {player.Name} : {err}`)
	end
end

-- 22/12 (Features.MoneyFixes2212 / MoneyFixes2212Dev) : lu à chaque appel ; module absent d'un banc : coupé, comme avant.
local function moneyFixes(): boolean
	local ok, on = pcall(function(): any
		return (require :: any)(Shared.LiveFeatures).On("MoneyFixes2212")
	end)
	return ok and on == true
end

local function finite(value: any): number
	return if type(value) == "number" and value == value and math.abs(value) < math.huge then value else 0
end

-- Un produit cadeau au moins est créé dans ce jeu (Ids à 0 partout : rien à vendre, rien à lire, rien à écrire).
local function sold(): boolean
	for _, offer in GIFTS.Offers do
		if offer.Id ~= 0 then
			return true
		end
	end
	return false
end

-- Monetization du profil (table v3 de DataService) ; nil si le profil est absent ou abîmé.
local function monetizationOf(data: any): any
	local value = if type(data) == "table" then data.Monetization else nil
	return if type(value) == "table" then value else nil
end

-- Sous-table `name` de Monetization, créée vide si elle manque ou est abîmée.
local function tableOf(monetization: any, name: string): { [string]: any }
	if type(monetization[name]) ~= "table" then
		monetization[name] = {}
	end
	return monetization[name]
end

-- Garde au plus `max` entrées de `list` : les plus anciennes partent (date = valeur, ou son champ At), jamais `keep`.
local function prune(list: { [string]: any }, max: number, keep: string)
	type Dated = { id: string, at: number }
	local all: { Dated } = {}
	for id, value in list do
		if id ~= keep then
			table.insert(all, { id = id, at = finite(if type(value) == "table" then value.At else value) })
		end
	end
	local excess = #all + 1 - max
	if excess <= 0 then
		return
	end
	table.sort(all, function(a: Dated, b: Dated): boolean
		if a.at ~= b.at then
			return a.at < b.at
		end
		return a.id < b.id
	end)
	for index = 1, math.min(excess, #all) do
		list[all[index].id] = nil
	end
end

------------------------------------------------------------------------------
-- DataStore des cadeaux payés pas encore reçus
------------------------------------------------------------------------------

-- Studio sans accès aux services d'API (profils en mode mock, rien de sauvegardé) : cadeaux gardés en mémoire, le temps du
-- Play, pour pouvoir essayer un cadeau. Jamais sur un vrai serveur (IS_STUDIO).
local function memoryStore(): any
	local values: { [string]: any } = {}
	return {
		GetAsync = function(_self: any, key: string): any
			return values[key]
		end,
		UpdateAsync = function(_self: any, key: string, transform: (any) -> any): any
			local result = transform(values[key])
			if result ~= nil then
				values[key] = result
			end
			return result
		end,
	}
end

-- Ouverte au premier besoin, un seul essai par serveur ; nil : pas ouverte (les reçus de cadeau attendent, NotProcessedYet).
local function storeOf(): any
	if not storeTried then
		storeTried = true
		if IS_STUDIO and not DataService.IsSaving() then
			store = memoryStore()
			return store
		end
		local ok, result = pcall(function(): any
			return (game:GetService("DataStoreService") :: any):GetDataStore(GIFTS.StoreName .. DataService.GetDataSuffix())
		end)
		if ok and result ~= nil then
			store = result
		else
			warn(`[GiftService] DataStore des cadeaux pas ouverte ({tostring(result)}) : aucun cadeau accepté ni reçu sur ce serveur`)
		end
	end
	return store
end

local function keyFor(userId: number): string
	return `Player_{userId}`
end

-- Entrées lisibles d'une valeur de la DataStore (une par PurchaseId, dans l'ordre).
local function clean(value: any): { Entry }
	local list: { Entry } = {}
	local seen: { [string]: boolean } = {}
	if type(value) == "table" then
		for _, entry in value do
			if type(entry) == "table" and type(entry.Id) == "string" and entry.Id ~= "" and type(entry.Key) == "string" and not seen[entry.Id] then
				seen[entry.Id] = true
				table.insert(list, {
					Id = entry.Id,
					Key = entry.Key,
					From = finite(entry.From),
					FromName = if type(entry.FromName) == "string" then entry.FromName else "Someone",
					At = finite(entry.At),
				})
			end
		end
	end
	return list
end

-- Gifts.Attempts essais de `try` (yield), Gifts.RetryDelay s entre deux ; renvoie le dernier (ok, erreur).
local function attempts(try: () -> ()): (boolean, string?)
	local lastError: string? = nil
	for attempt = 1, math.max(1, GIFTS.Attempts) do
		if attempt > 1 then
			task.wait(GIFTS.RetryDelay)
		end
		local ok, err = pcall(try :: any) -- :: any : sinon l'ancien solveur croit que pcall ne renvoie qu'une valeur
		if ok then
			return true, nil
		end
		lastError = tostring(err)
	end
	return false, lastError
end

-- Ajoute `entry` aux cadeaux en attente de `userId`. Déjà là (même PurchaseId) : rien d'écrit, réussi. Liste pleine
-- (Gifts.QueueMax) : rien d'écrit, raté. Yield.
local function push(userId: number, entry: Entry): (boolean, string?)
	local target = storeOf()
	if target == nil then
		return false, "DataStore pas ouverte"
	end
	local full = false
	local ok, err = attempts(function()
		full = false
		target:UpdateAsync(keyFor(userId), function(old: any): any
			local list = clean(old)
			for _, other in list do
				if other.Id == entry.Id then
					return nil -- déjà gardé : aucune écriture
				end
			end
			if #list >= GIFTS.QueueMax then
				full = true
				return nil
			end
			table.insert(list, entry)
			return list
		end)
	end)
	if ok and full then
		return false, `{GIFTS.QueueMax} cadeaux déjà en attente`
	end
	return ok, err
end

-- Cadeaux en attente de `userId` (lecture seule). Yield.
local function read(userId: number): (boolean, { Entry }, string?)
	local target = storeOf()
	if target == nil then
		return false, {}, "DataStore pas ouverte"
	end
	local list: { Entry } = {}
	local ok, err = attempts(function()
		list = clean(target:GetAsync(keyFor(userId)))
	end)
	return ok, list, err
end

-- Retire les PurchaseId `ids` des cadeaux en attente de `userId`. Yield.
local function remove(userId: number, ids: { [string]: boolean }): (boolean, string?)
	local target = storeOf()
	if target == nil then
		return false, "DataStore pas ouverte"
	end
	return attempts(function()
		target:UpdateAsync(keyFor(userId), function(old: any): any
			local list = clean(old)
			local kept: { Entry } = {}
			for _, entry in list do
				if not ids[entry.Id] then
					table.insert(kept, entry)
				end
			end
			if #kept == #list then
				return nil -- rien à retirer : aucune écriture
			end
			return kept
		end)
	end)
end

------------------------------------------------------------------------------
-- Réception (destinataire)
------------------------------------------------------------------------------

-- Compte des cadeaux du gamepass `key` en route pour `userId` (voir inFlight) : +1 au reçu, -1 à l'échec de l'écriture ;
-- `delta` nil : remis à zéro (le destinataire vient de le recevoir).
local function fly(userId: number, key: string, delta: number?)
	local mine = inFlight[userId]
	if mine == nil then
		if delta == nil or delta <= 0 then
			return
		end
		mine = {}
		inFlight[userId] = mine
	end
	local count = 0
	if delta ~= nil then
		count = (mine[key] or 0) + delta
	end
	if count > 0 then
		mine[key] = count
	else
		(mine :: { [string]: any })[key] = nil
	end
	if next(mine) == nil then
		inFlight[userId] = nil
	end
end

local function announce(fromName: string, offerName: string, recipient: Player)
	local messages = GIFTS.Messages
	notify(recipient, string.format(messages.Received, fromName, offerName))
	local plain = string.format(messages.Announce, fromName, offerName, recipient.DisplayName)
	local ok, err = pcall(function()
		Announce.send(plain, nil, "", plain)
	end)
	if not ok then
		warn(`[GiftService] annonce du cadeau : {err}`)
	end
end

-- Donne les cadeaux de GiftInbox de `player` qui peuvent l'être, chacun une seule fois : le don et son passage dans
-- GiftDone dans la même exécution. Sans yield. `onLoad` : avertit aussi des cadeaux au plafond d'essais.
local function deliver(player: Player, onLoad: boolean)
	local data = DataService.Get(player)
	local monetization = monetizationOf(data)
	if data == nil or monetization == nil or player.Parent ~= Players then
		return
	end
	local inbox = monetization.GiftInbox
	if type(inbox) ~= "table" or next(inbox) == nil then
		return
	end
	local done = tableOf(monetization, "GiftDone")
	local maxTries = Monetization.Receipts.PendingMaxTries
	local ids: { string } = {}
	for id in inbox :: { [string]: any } do
		table.insert(ids, id)
	end
	table.sort(ids)
	local delivered = 0
	local function giveOne(id: string)
		local entry = inbox[id]
		if done[id] ~= nil then
			inbox[id] = nil -- déjà donné (reçu ou DataStore rejoués) : jamais deux fois
			return
		end
		local offer = if type(entry) == "table" then GIFTS.ByKey[entry.Key] else nil
		if offer == nil then
			if onLoad then
				warn(`[GiftService] {player.Name} : cadeau {id} illisible ou offre inconnue ({tostring(if type(entry) == "table" then entry.Key else entry)}), gardé : à compenser à la main`)
			end
			return
		end
		local tries = finite(entry.Tries)
		if tries >= maxTries then
			if onLoad then
				warn(`[GiftService] {player.Name} : cadeau {offer.Key} ({id}) toujours en erreur après {tries} essais, gardé dans GiftInbox : à compenser à la main`)
			end
			return
		end
		local problem = Gift.problem(player, data, offer)
		if problem then
			log(`{player.Name} : cadeau {offer.Key} ({id}) pas possible maintenant ({problem}), gardé pour plus tard`)
			return
		end
		local ok, detail = pcall(Gift.grant, player, data, offer)
		if ok then
			inbox[id] = nil
			done[id] = os.time()
			prune(done, GIFTS.DoneHistory, id)
			if offer.Kind == "Pass" then
				fly(player.UserId, offer.Key, nil) -- reçu : la possession (GiftedPasses) refuse désormais les suivants
			end
			delivered += 1
			print(`[GiftService] {player.Name} : cadeau {offer.Key} ({id}) de {tostring(entry.FromName)} ({tostring(entry.From)}) donné : {detail}`)
			announce(if type(entry.FromName) == "string" then entry.FromName else "Someone", offer.DisplayName, player)
		else
			entry.Tries = tries + 1
			warn(`[GiftService] {player.Name} : cadeau {offer.Key} ({id}) en erreur ({detail}), essai {tries + 1}/{maxTries} : gardé dans GiftInbox`)
		end
	end
	for _, id in ids do
		if moneyFixes() then
			-- 22/12 : une erreur ne touche que ce cadeau : il reste dans GiftInbox (nouvel essai au prochain passage), les autres sont
			-- donnés, sauvegardés et retirés de la DataStore.
			local ok, err = (pcall :: any)(giveOne, id)
			if not ok then
				warn(`[GiftService] {player.Name} ({player.UserId}) : cadeau {id} en erreur ({err}), nouvel essai plus tard`)
			end
		else
			giveOne(id)
		end
	end
	if delivered > 0 then
		DataService.Save(player)
	end
end

-- Lit les cadeaux en attente de `player`, les range dans son profil, les donne, puis les retire de la DataStore une fois
-- son profil sauvegardé avec eux. Appelé par claim seulement. Yield.
local function claimNow(player: Player)
	repeat
		claimAgain[player] = nil
		local ok, list, err = read(player.UserId)
		if not ok then
			warn(`[GiftService] {player.Name} : cadeaux en attente pas lus ({err}) : ils restent gardés, nouvel essai plus tard`)
			break
		end
		local data = DataService.Get(player) -- après le yield : jamais la table d'avant
		local monetization = monetizationOf(data)
		if #list == 0 or monetization == nil or player.Parent ~= Players then
			continue
		end
		local inbox = tableOf(monetization, "GiftInbox")
		local done = tableOf(monetization, "GiftDone")
		local ids: { [string]: boolean } = {}
		for _, entry in list do
			ids[entry.Id] = true
			if done[entry.Id] == nil and inbox[entry.Id] == nil then
				inbox[entry.Id] = { Key = entry.Key, From = entry.From, FromName = entry.FromName, At = entry.At, Tries = 0 }
			end
		end
		deliver(player, false)
		local saved = DataService.SaveAsync(player, function(last: any): boolean
			local lastMonetization = monetizationOf(last)
			if lastMonetization == nil then
				return false
			end
			local lastInbox, lastDone = lastMonetization.GiftInbox, lastMonetization.GiftDone
			for id in ids do
				local kept = (type(lastInbox) == "table" and lastInbox[id] ~= nil) or (type(lastDone) == "table" and lastDone[id] ~= nil)
				if not kept then
					return false
				end
			end
			return true
		end)
		if not saved then
			log(`{player.Name} : profil fermé avant la sauvegarde des cadeaux : ils restent dans la DataStore, relus au retour`)
			break
		end
		local removed, removeErr = remove(player.UserId, ids)
		if not removed then
			-- Sans gravité : relus plus tard, reconnus par leur PurchaseId (GiftInbox, GiftDone), jamais redonnés.
			warn(`[GiftService] {player.Name} : cadeaux reçus pas retirés de la DataStore ({removeErr}) : retirés à la prochaine lecture`)
		end
	until not claimAgain[player]
end

-- Un seul passage à la fois par joueur (une demande pendant un passage en relance un). 22/12 (MoneyFixes2212) : une erreur pendant
-- le passage rend quand même le témoin `claiming` (avant : plus aucun cadeau relu pour ce joueur). Rien n'est redonné : un cadeau
-- donné est déjà dans GiftDone (même exécution que le don), les autres sont relus au prochain passage. Yield.
local function claim(player: Player)
	if claiming[player] then
		claimAgain[player] = true
		return
	end
	claiming[player] = true
	if moneyFixes() then
		local ok, err = (pcall :: any)(claimNow, player)
		if not ok then
			warn(`[GiftService] {player.Name} ({player.UserId}) : livraison des cadeaux en erreur ({err}), nouvel essai plus tard`)
		end
	else
		claimNow(player)
	end
	claiming[player] = nil
	claimAgain[player] = nil
end

------------------------------------------------------------------------------
-- Demande (acheteur)
------------------------------------------------------------------------------

local function release(buyer: Player)
	local window = windows[buyer]
	windows[buyer] = nil
	if window == nil then
		return
	end
	local mine = reserved[window.to]
	if mine and mine[window.offer.Key] == buyer then
		mine[window.offer.Key] = nil
		if next(mine) == nil then
			reserved[window.to] = nil
		end
	end
end

-- La fenêtre de cadeau en cours de `buyer`, ou nil (aucune, ou trop ancienne : alors oubliée).
local function windowOf(buyer: Player): Window?
	local window = windows[buyer]
	if window ~= nil and os.clock() - window.at > GIFTS.OfferSeconds then
		release(buyer)
		return nil
	end
	return window
end

-- Le gamepass `key` attend-il déjà dans les cadeaux reçus de ce profil ?
local function inboxHas(data: any, key: string): boolean
	local monetization = monetizationOf(data)
	local inbox = if monetization then monetization.GiftInbox else nil
	if type(inbox) == "table" then
		for _, entry in inbox do
			if type(entry) == "table" and entry.Key == key then
				return true
			end
		end
	end
	return false
end

-- Le gamepass `key` est-il déjà en route pour `userId` : fenêtre d'achat ouverte par un autre acheteur, ou cadeau payé sur
-- ce serveur pas encore donné (inFlight) ?
local function onTheWay(buyer: Player, userId: number, key: string): boolean
	local flying = inFlight[userId]
	if flying and flying[key] then
		return true
	end
	local holders = reserved[userId]
	local other: Player? = if holders then holders[key] else nil
	if other ~= nil and other ~= buyer then
		return windowOf(other) ~= nil
	end
	return false
end

-- Tout ce qui se vérifie sans yield pour la demande de `buyer` (offre `offer`, destinataire `userId`). Renvoie le
-- destinataire et la table Monetization de l'acheteur, ou nil après avoir prévenu l'acheteur du refus.
local function checkPrompt(buyer: Player, offer: GiftOffer, userId: number): (Player?, any)
	local messages = GIFTS.Messages
	local recipient = Players:GetPlayerByUserId(userId)
	if recipient == nil or recipient.Parent ~= Players then
		notify(buyer, messages.Gone)
		return nil, nil
	end
	local buyerMonetization = monetizationOf(DataService.Get(buyer))
	local recipientData = DataService.Get(recipient)
	if buyerMonetization == nil or buyer.Parent ~= Players then
		return nil, nil
	end
	if recipientData == nil then
		notify(buyer, string.format(messages.NotNow, recipient.DisplayName, offer.DisplayName))
		return nil, nil
	end
	if windowOf(buyer) ~= nil then
		notify(buyer, messages.Busy)
		return nil, nil
	end
	if offer.Kind == "Pass" then
		-- « already owns » nomme ce que le destinataire possède vraiment (un palier plus haut de la même échelle).
		local coveredBy: string? = Gift.coveredBy(recipient, offer.Key)
		if coveredBy ~= nil or onTheWay(buyer, userId, offer.Key) or inboxHas(recipientData, offer.Key) then
			local owned = if coveredBy ~= nil then Monetization.PassByKey[coveredBy] else nil
			notify(buyer, string.format(messages.Owned, recipient.DisplayName, if owned then owned.DisplayName else offer.DisplayName))
			return nil, nil
		end
	end
	local problem = Gift.problem(recipient, recipientData, offer)
	if problem then
		log(`{buyer.Name} → {recipient.Name} : cadeau {offer.Key} refusé ({problem})`)
		notify(buyer, string.format(messages.NotNow, recipient.DisplayName, offer.DisplayName))
		return nil, nil
	end
	return recipient, buyerMonetization
end

-- Remote GiftPrompt. Rien de donné ici : le reçu le fait.
local function onGiftPrompt(buyer: Player, key: any, userId: any)
	if type(key) ~= "string" or type(userId) ~= "number" then
		return
	end
	if not Monetization.GiftsOn() or not MonetizationService.IsEnabled() or Monetization.PurchasesDisabled then
		return
	end
	local offer = GIFTS.ByKey[key]
	if offer == nil or offer.Id == 0 or not Monetization.GiftProposed(offer) then
		return -- offre pas offrable, pas créée ou pas proposée : le client honnête ne montre pas de bouton
	end
	local messages = GIFTS.Messages
	if userId == buyer.UserId then
		notify(buyer, messages.Self)
		return
	end
	if asking[buyer] then
		notify(buyer, messages.Busy)
		return
	end
	local firstRecipient, firstMonetization = checkPrompt(buyer, offer, userId)
	if firstRecipient == nil or firstMonetization == nil then
		return
	end
	local shown = firstRecipient.DisplayName
	if storeOf() == nil then
		notify(buyer, string.format(messages.NotNow, shown, offer.DisplayName))
		return
	end
	if offer.Kind == "Pass" then
		-- Gamepass : un cadeau du même gamepass attend peut-être encore dans la DataStore du destinataire (payé sur un autre
		-- serveur, pas encore relu ici) : lu avant d'ouvrir la fenêtre (yield), puis tout est revérifié.
		asking[buyer] = true
		local ok, list = read(userId)
		asking[buyer] = nil
		local waiting = false
		for _, entry in list do
			if entry.Key == offer.Key then
				waiting = true
			end
		end
		if not ok or waiting then
			notify(buyer, string.format(if waiting then messages.Owned else messages.NotNow, shown, offer.DisplayName))
			return
		end
	end
	-- Après le yield éventuel : jamais les tables d'avant, tout est relu (un autre acheteur a pu ouvrir sa fenêtre entre-temps).
	local recipient, buyerMonetization = checkPrompt(buyer, offer, userId)
	if recipient == nil or buyerMonetization == nil then
		return
	end
	-- Intention écrite avant la fenêtre, sans yield, et sauvegarde demandée : le reçu saura à qui donner.
	local intents = tableOf(buyerMonetization, "GiftIntents")
	local before = intents[offer.GiftKey]
	intents[offer.GiftKey] = { To = userId, Name = recipient.DisplayName, At = os.time() }
	local ok, err = pcall(function()
		MarketplaceService:PromptProductPurchase(buyer, offer.Id)
	end)
	if not ok then
		intents[offer.GiftKey] = before
		warn(`[GiftService] fenêtre d'achat du cadeau {offer.Key} pour {buyer.Name} : {err}`)
		return
	end
	-- Sauvegarde demandée à CHAQUE fenêtre ouverte, pour que l'intention survive à un arrêt du serveur avant le reçu.
	-- 3e relecture (18/12) : ne pas la sauter quand la dernière sauvegarde terminée contient déjà cette intention : une
	-- écriture lancée par un reçu peut être en cours et figer le profil d'avant ; le débit du remote (1 par seconde) et la règle
	-- d'une fenêtre à la fois bornent déjà ces écritures.
	DataService.Save(buyer)
	windows[buyer] = { offer = offer, to = userId, at = os.clock(), paid = false }
	if offer.Kind == "Pass" then
		reserved[userId] = reserved[userId] or {}
		reserved[userId][offer.Key] = buyer
	end
	log(`{buyer.Name} → {recipient.Name} : cadeau {offer.Key}, {offer.Price} R$ proposé`)
end

-- PromptProductPurchaseFinished : fenêtre fermée sans achat : intention retirée, fenêtre libérée ; achat : la fenêtre
-- reste jusqu'au reçu (au plus Gifts.OfferSeconds de plus).
local function onPromptFinished(userId: number, productId: number, purchased: boolean)
	local buyer = Players:GetPlayerByUserId(userId)
	local window = if buyer then windows[buyer] else nil
	if buyer == nil or window == nil or window.offer.Id ~= productId then
		return
	end
	if purchased then
		window.paid = true
		window.at = os.clock()
		return
	end
	local monetization = monetizationOf(DataService.Get(buyer))
	local intents = if monetization then monetization.GiftIntents else nil
	local intent = if type(intents) == "table" then intents[window.offer.GiftKey] else nil
	if type(intent) == "table" and intent.To == window.to then
		intents[window.offer.GiftKey] = nil
	end
	release(buyer)
end

------------------------------------------------------------------------------
-- Reçu d'un produit cadeau (voir l'en-tête)
------------------------------------------------------------------------------

local NOT_YET = Enum.ProductPurchaseDecision.NotProcessedYet

local function held(buyer: Player, offer: GiftOffer, stage: string)
	notify(buyer, GIFTS.Messages.OnHold)
	local ok, err = pcall(function()
		TelemetryService.LogEvent(buyer, "PurchaseHeld", { `Product - {offer.GiftKey}`, `Stage - {stage}` }, 1)
	end)
	if not ok then
		warn(`[GiftService] télémétrie PurchaseHeld : {err}`)
	end
end

local function onReceipt(buyer: Player, offer: GiftOffer, _productId: number, purchaseId: string, spent: number?): Enum.ProductPurchaseDecision
	local data: any = DataService.Get(buyer)
	local monetization = monetizationOf(data)
	local purchases = if data then data.Purchases else nil
	if monetization == nil or type(purchases) ~= "table" then
		warn(`[GiftService] {buyer.Name} : profil illisible, reçu {purchaseId} ({offer.GiftKey}) pas traité`)
		return NOT_YET
	end
	if purchases[purchaseId] == nil then
		-- Destinataire : lié à ce reçu, sinon l'intention de ce produit (liée et retirée d'un seul tenant, sans yield).
		local sent = tableOf(monetization, "GiftSent")
		local bound = sent[purchaseId]
		if type(bound) ~= "table" or type(bound.To) ~= "number" then
			local intents = monetization.GiftIntents
			local intent = if type(intents) == "table" then intents[offer.GiftKey] else nil
			if type(intent) ~= "table" or type(intent.To) ~= "number" or intent.To == buyer.UserId then
				warn(`[GiftService] {buyer.Name} ({buyer.UserId}) : reçu {purchaseId} ({offer.GiftKey}) sans destinataire connu : rien donné, rien noté, laissé à Roblox (NotProcessedYet)`)
				held(buyer, offer, "GiftNoRecipient")
				return NOT_YET
			end
			bound = { Key = offer.Key, To = intent.To, Name = tostring(intent.Name), At = os.time() }
			sent[purchaseId] = bound
			intents[offer.GiftKey] = nil
			prune(sent, GIFTS.SentHistory, purchaseId)
		end
		local window = windows[buyer]
		if window ~= nil and window.offer == offer then
			release(buyer) -- le reçu est lié à son destinataire : une autre fenêtre peut s'ouvrir
		end
		local to: number = bound.To
		local toName = tostring(bound.Name)
		-- Gamepass : en route pour ce destinataire dès maintenant (avant le yield de l'écriture), pour qu'un autre acheteur
		-- soit refusé tant qu'il n'est pas donné ; retiré si l'écriture échoue, et quand le destinataire l'a reçu (deliver).
		if offer.Kind == "Pass" then
			fly(to, offer.Key, 1)
		end
		-- Durable d'abord : le cadeau dans la DataStore du destinataire (yield), avant d'accepter les Robux.
		local pushed, pushErr = push(to, { Id = purchaseId, Key = offer.Key, From = buyer.UserId, FromName = buyer.DisplayName, At = finite(bound.At) })
		if not pushed then
			if offer.Kind == "Pass" then
				fly(to, offer.Key, -1)
			end
			warn(`[GiftService] {buyer.Name} : cadeau {offer.Key} pour {to} pas gardé ({pushErr}) : reçu {purchaseId} laissé à Roblox (NotProcessedYet)`)
			held(buyer, offer, "GiftStore")
			return NOT_YET
		end
		data = DataService.Get(buyer) -- après le yield : jamais la table d'avant
		purchases = if data then data.Purchases else nil
		if data == nil or type(purchases) ~= "table" or buyer.Parent ~= Players then
			log(`{buyer.Name} : reçu {purchaseId} ({offer.GiftKey}) : profil fermé pendant l'écriture, NotProcessedYet (cadeau gardé, reçu rappelé au retour)`)
			return NOT_YET
		end
		if purchases[purchaseId] == nil then -- relu après le yield : une fois par reçu
			MonetizationService.WeeklyRobux(buyer, offer) -- L-972 : TOP ROBUX WEEK, à l'acheteur, prix de Config/Monetization
		end
		purchases[purchaseId] = os.time()
		Gift.prunePurchases(purchases, purchaseId) -- au plus Receipts.History achats, comme un achat ordinaire
		print(`[GiftService] {buyer.Name} ({buyer.UserId}) : cadeau {offer.Key} pour {toName} ({to}) gardé, reçu {purchaseId} noté`)
		notify(buyer, string.format(GIFTS.Messages.Sent, offer.DisplayName, toName))
		local promise = MonetizationService.Promise
		if promise ~= nil and promise.On() then
			local price = if type(spent) == "number" then spent else offer.Price
			promise.Event(TelemetryService, buyer, "RobuxDelivered", { `Product - {offer.GiftKey}`, `Price - {price}` }, price)
		end
		local recipient = Players:GetPlayerByUserId(to)
		if recipient ~= nil then
			task.spawn(claim, recipient)
		end
	else
		log(`{buyer.Name} : reçu {purchaseId} ({offer.GiftKey}) déjà noté, rien de plus`)
	end
	local saved = DataService.SaveAsync(buyer, function(last: any): boolean
		local list = last.Purchases
		return type(list) == "table" and list[purchaseId] ~= nil
	end)
	if saved then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	log(`{buyer.Name} : reçu {purchaseId} pas encore sauvegardé (profil fermé) : NotProcessedYet, rappelé au retour`)
	return NOT_YET
end

------------------------------------------------------------------------------
-- Démarrage
------------------------------------------------------------------------------

function GiftService.Init()
	-- Toujours posé : un reçu de cadeau payé est traité même interrupteur coupé (sans produit créé, il n'en arrive aucun).
	Gift.receipt = onReceipt
	Players.PlayerRemoving:Connect(function(player: Player)
		release(player)
		reserved[player.UserId] = nil
		-- 3e relecture (18/12) : inFlight n'est PAS vidé au départ du destinataire : s'il revient sur ce serveur pendant
		-- l'écriture du cadeau dans sa file, la lecture faite avant la fenêtre ne le verrait pas encore ; deliver le vide.
		nextPoll[player] = nil
		fresh[player] = nil
		asking[player] = nil
	end)
	if not sold() then
		print("[GiftService] aucun produit cadeau créé (Ids à 0 dans Config/Monetization et Config/ProductIds) : rien n'est vendu, rien n'est lu")
		return
	end
	local promptOk, promptErr = pcall(function()
		(Net.Server :: any).GiftPrompt:Connect(onGiftPrompt)
	end)
	if not promptOk then
		warn(`[GiftService] Net.Server.GiftPrompt : {promptErr}`)
	end
	MarketplaceService.PromptProductPurchaseFinished:Connect(onPromptFinished)
	DataService.OnProfileLoaded(function(player: Player)
		nextPoll[player] = os.clock() + GIFTS.FirstDelay
		fresh[player] = true
	end)
	print(`[GiftService] cadeaux Robux branchés ({if Monetization.GiftsOn() then "interrupteur allumé" else "interrupteur coupé : aucune fenêtre d'achat, cadeaux payés livrés"})`)
end

function GiftService.Start()
	if not sold() then
		return
	end
	-- Relecture des cadeaux de chaque joueur présent : FirstDelay s après son profil, puis toutes les PollSeconds s.
	while true do
		task.wait(LOOP_STEP)
		local now = os.clock()
		for _, player in Players:GetPlayers() do
			local at = nextPoll[player]
			if at ~= nil and now >= at then
				local first = fresh[player] == true
				fresh[player] = nil
				nextPoll[player] = now + GIFTS.PollSeconds
				-- cadeaux déjà rangés dans le profil, pas encore donnés
				if moneyFixes() then
					local ok, err = (pcall :: any)(deliver, player, first) -- une erreur n'arrête plus la relecture de tous les joueurs
					if not ok then
						warn(`[GiftService] {player.Name} ({player.UserId}) : cadeaux du profil en erreur ({err}), nouvel essai plus tard`)
					end
				else
					deliver(player, first)
				end
				task.spawn(claim, player)
			end
		end
	end
end

return GiftService
