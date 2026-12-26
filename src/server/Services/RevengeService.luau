--!strict
-- RevengeService (L-1002, Cantin 22/12) : après un vol réussi entre deux joueurs, la victime peut acheter en Robux une copie
-- exacte de l'objet volé (mutation, poids et cote compris) ; le voleur garde le sien. Interrupteur Features.Revenge /
-- RevengeDev (Monetization.RevengeOn ; valeur fixée au démarrage du serveur) ; prix, produits et réglages :
-- Config/Monetization.Revenge. Écrans UI_Revenge et UI_StealWin : lot des écrans (remotes de Net/Definitions).
--
-- Vol (PvPService.AfterSteal, même exécution que le transfert, avant les sauvegardes du vol) : si une copie peut se vendre
-- (interrupteur, boutique, achats permis, produit du palier créé, objet pas vendu en Robux, pas déjà une copie achetée
-- aujourd'hui entre ces deux joueurs), une fiche entre dans le profil de la victime (Monetization.Revenge.Thefts, copie de
-- l'objet et palier de prix) et RevengeOffer part. Sinon : rien, ni remote ni écriture.
--
-- Demande (remote RevengeBuy(theftId), seul argument) : vol reçu par ce joueur sur ce serveur il y a moins d'OfferSeconds,
-- palier toujours vendu, aucune autre demande en cours chez lui, aucune copie achetée ou en cours d'achat aujourd'hui entre
-- ces deux joueurs, dans un sens ou dans l'autre, moins de MaxWindows fenêtres déjà ouvertes pour ce vol. Refus : message, aucune fenêtre d'achat (jamais un paiement accepté puis
-- refusé). Accepté : fiche marquée Asked et Seen, profil sauvegardé avec elle (attente SaveWait au plus), puis fenêtre d'achat.
--
-- Reçu : il ne porte que le produit (le palier), jamais le vol. Une seule fiche est Asked à la fois : c'est l'objet que le
-- joueur a vu en payant. Elle est sauvegardée avant la fenêtre avec Seen et Windows (nombre de fenêtres ouvertes pour ce vol) :
-- départ, autre serveur, arrêt brutal, même réponse. Un autre vol entre-temps ajoute une fiche sans toucher à celle-là. Le don
-- est d'un seul tenant avec le PurchaseId (chemin commun de MonetizationService) : objet ajouté, fiche retirée (gardée s'il
-- reste d'autres fenêtres de ce vol : chacune a pu être payée), jour noté ; puis présentoir libre, sinon inventaire, plein
-- compris. Rien d'autre n'est donné : ni découverte d'Index, ni quête, ni vol compté, ni Speed de rareté.
-- Deux fenêtres : la seconde demande attend la fin de la première (« Busy »). Fenêtre fermée sans achat, ou demande sans suite
-- (plus bas) : Asked retiré, Seen gardé. Un reçu qui arrive sans fiche Asked livre la dernière fenêtre ouverte (Seen).
--
-- Limite « une par jour (UTC) entre les deux mêmes joueurs » : Pairs du profil de l'acheteur, plus la mémoire du serveur
-- (l'autre sens, même acheteur parti), plus le profil de l'autre joueur s'il est là. Vérifiée au vol, à la demande et au reçu :
-- un client modifié peut se faire ouvrir une 2e fenêtre (faux signal de fermeture, fenêtre rouverte par lui) et payer deux
-- fois ; le 2e reçu attend alors chez Roblox (NotProcessedYet, fiche gardée) et se livre un autre jour. Le jour compté est
-- celui de la livraison.
-- Limite connue, d'un serveur à l'autre : Ann ouvre puis ferme une fenêtre, Bob achète, Ann paie la sienne (client modifié, ou
-- reçu en retard) sur un serveur où Bob n'est pas : rien n'y dit que Bob a acheté, sa copie est livrée. De même si les deux
-- paient en même temps, chacun sur son serveur. Coût : au plus 2 copies par paire et par jour au lieu d'une (Pairs du profil
-- borne chaque acheteur à une), chacune payée au prix normal. Pas de registre partagé pour cela.
--
-- Demande sans suite (ni reçu ni signal de fermeture) : libérée OfferSeconds s après la demande sur le même serveur,
-- StaleSeconds s après le chargement du profil si elle vient d'une séance précédente.
-- Fiche déjà montrée (Seen) : gardée SHOWN_DAYS jours, MAX_SHOWN au plus ; au plafond, plus d'offre, jamais une fiche peut-être
-- payée effacée. Un reçu ne dit pas quand il a été payé : un client modifié peut donc encore payer une de ces fiches après les
-- 10 minutes (au prix normal, limite du jour comprise). Choix : garder le reçu payé ; un vol donne au plus MaxWindows
-- copies, une par jour. Aucun reçu n'est refusé pour l'âge de sa fiche tant qu'elle est là.
-- Limite connue (V0) : un reçu en retard (ou un don refait, PendingGrants) qui passe pendant qu'une nouvelle fenêtre du même
-- palier est ouverte livre l'objet de cette fenêtre ; le reçu suivant livre l'autre. Jamais une copie de moins que de paiements.

--
-- API (serveur) :
--   RevengeService.OnDelivered(listener)   L-1043 : listener(acheteur, itemId, UserId du voleur, os.time() du vol) après chaque copie
--                                          livrée par un reçu. Sans yield ; une erreur ne touche jamais au don. Pour NightQuestService.

local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Items = require(Shared.Config.Items)
local Monetization = require(Shared.Config.Monetization)
local Mutations = require(Shared.Config.Mutations)
local Formulas = require(Shared.Config.Formulas)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)
local TheftScreens = require(Shared.TheftScreens)

local DataService = require(script.Parent.DataService)
local DisplayService = require(script.Parent.DisplayService)
local MonetizationService = require(script.Parent.MonetizationService)
local PvPService = require(script.Parent.PvPService)

type Offer = Monetization.RevengeOffer
-- theftId = vol demandé ; bought : sa copie est livrée (définitif pour la journée), sinon son achat est en cours.
type Reservation = { day: number, theftId: string, bought: boolean }

local REVENGE = Monetization.Revenge
local MESSAGES = REVENGE.Messages
local DAY = 86400
local SAVE_POLL = 0.1 -- s
local SHOWN_DAYS = 30 -- V0 : durée de garde d'une fiche dont une fenêtre d'achat a été ouverte (reçu en retard)
local MAX_SHOWN = 30 -- V0 : nombre de ces fiches par profil

local RevengeService = {}
RevengeService.Priority = 170 -- après MonetizationService (150)

local offers: { [Player]: { [string]: number } } = {} -- [id du vol] = os.clock() du vol : copies encore demandables
local asking: { [Player]: { id: string, at: number } } = {} -- demande en cours, faite sur ce serveur : vol, os.clock()
local opened: { [Player]: string } = {} -- dernier vol dont la fenêtre d'achat est vraiment partie
local loadedAt: { [Player]: number } = {} -- os.clock() du chargement du profil
local reserved: { [string]: Reservation } = {} -- [paire de joueurs] : copie achetée ou en cours d'achat
local deliveredListeners: { (Player, string, number, number) -> () } = {}

------------------------------------------------------------------------------
-- Outils
------------------------------------------------------------------------------

local function today(): number
	return os.time() // DAY
end

local function send(name: string, player: Player, ...: any)
	if player.Parent ~= Players then
		return
	end
	local ok, err = pcall(function(...: any)
		(Net.Server :: any)[name]:Fire(player, ...)
	end, ...)
	if not ok then
		warn(`[RevengeService] {name} : {err}`)
	end
end

-- Suite de l'offre pour l'écran, et son message.
local function answer(player: Player, theftId: string, state: string, message: string?)
	send("RevengeState", player, theftId, state)
	if message ~= nil then
		send("Notify", player, message, "Info")
	end
end

local function pairKey(a: number, b: number): string
	return `{math.min(a, b)}_{math.max(a, b)}`
end

local function reserve(key: string, theftId: string, bought: boolean)
	local now = today()
	for other, entry in reserved do
		if entry.day < now then
			reserved[other] = nil
		end
	end
	reserved[key] = { day = now, theftId = theftId, bought = bought }
end

-- Monetization.Revenge du profil, ou nil (absente ou illisible). `create` : créée ou remise en état.
local function revengeOf(data: any, create: boolean): any
	local monetization = if type(data) == "table" then data.Monetization else nil
	if type(monetization) ~= "table" then
		return nil
	end
	local revenge = monetization.Revenge
	if type(revenge) ~= "table" or type(revenge.Thefts) ~= "table" or type(revenge.Pairs) ~= "table" then
		if not create then
			return nil
		end
		revenge = { Thefts = {}, Pairs = {} }
		monetization.Revenge = revenge
	end
	return revenge
end

-- Fenêtres d'achat déjà ouvertes pour ce vol, moins les copies livrées.
local function windowsOf(theft: any): number
	return if type(theft.Windows) == "number" then theft.Windows else 0
end

local function readable(theft: any): boolean
	return type(theft) == "table"
		and type(theft.Thief) == "number"
		and type(theft.At) == "number"
		and REVENGE.Offers[theft.Tier] ~= nil
		and type(theft.Item) == "table"
		and type(theft.Item.Id) == "string"
end

-- Fiche que le reçu du palier `offer` livre : celle qui est Asked, sinon la dernière fenêtre ouverte (Seen) dont la paire n'a
-- pas déjà sa copie du jour ; nil : aucune.
local function pick(data: any, offer: Offer): (string?, any)
	local revenge = revengeOf(data, false)
	if revenge == nil then
		return nil, nil
	end
	local day = today()
	local bestId: string? = nil
	local best: any = nil
	for id, theft in revenge.Thefts :: { [string]: any } do
		if not readable(theft) or theft.Tier ~= offer.Index then
			continue
		end
		if theft.Asked ~= nil then
			return id, theft
		end
		if theft.Seen ~= nil and revenge.Pairs[tostring(theft.Thief)] ~= day and (best == nil or theft.Seen > best.Seen) then
			bestId, best = id, theft
		end
	end
	return bestId, best
end

local function isAsking(player: Player, theftId: string): boolean
	local mine = asking[player]
	return mine ~= nil and mine.id == theftId
end

-- Retire la demande de cette fiche (fenêtre fermée, pas ouverte, ou sans suite) et libère la paire. Seen reste : un reçu en
-- retard est encore livré.
local function unask(player: Player, theftId: string, theft: any)
	theft.Asked = nil
	if isAsking(player, theftId) then
		asking[player] = nil
	end
	local key = pairKey(player.UserId, theft.Thief)
	local entry = reserved[key]
	if entry ~= nil and entry.theftId == theftId and not entry.bought then
		reserved[key] = nil
	end
end

-- Fiche dont l'achat est en cours chez ce joueur, ou nil. Une demande sans suite est libérée ici (voir l'en-tête).
local function askedOf(player: Player, data: any): (string?, any)
	local revenge = revengeOf(data, false)
	if revenge == nil then
		return nil, nil
	end
	for id, theft in revenge.Thefts :: { [string]: any } do
		if not readable(theft) or theft.Asked == nil then
			continue
		end
		local mine = asking[player]
		local here = mine ~= nil and mine.id == id
		local since = if here then mine.at else loadedAt[player]
		if since == nil or os.clock() - since < (if here then REVENGE.OfferSeconds else REVENGE.StaleSeconds) then
			return id, theft
		end
		unask(player, id, theft)
	end
	return nil, nil
end

-- Copie du jour déjà achetée (« Limit ») ou en cours d'achat (« Busy ») par `buyer`, d'un objet volé par `thiefId`.
local function boughtBy(buyer: Player?, thiefId: number): string?
	local data = if buyer then DataService.Get(buyer) else nil
	local revenge = revengeOf(data, false)
	if buyer == nil or revenge == nil then
		return nil
	end
	if revenge.Pairs[tostring(thiefId)] == today() then
		return "Limit"
	end
	local _, theft = askedOf(buyer, data)
	return if theft ~= nil and theft.Thief == thiefId then "Busy" else nil
end

-- Le même état pour la paire entière, dans les deux sens ; nil : copie du jour libre. `owed` : vol que le reçu doit livrer ; sa
-- propre livraison notée par ce serveur ne compte pas (fiche encore due : le don n'a jamais été sauvegardé).
local function pairState(player: Player, otherId: number, owed: string?): string?
	local mine = boughtBy(player, otherId)
	local theirs = boughtBy(Players:GetPlayerByUserId(otherId), player.UserId)
	local entry = reserved[pairKey(player.UserId, otherId)]
	local here = if entry == nil or entry.day ~= today() or entry.theftId == owed then nil elseif entry.bought then "Limit" else "Busy"
	if mine == "Limit" or theirs == "Limit" or here == "Limit" then
		return "Limit"
	end
	return mine or theirs or here
end

------------------------------------------------------------------------------
-- Vol
------------------------------------------------------------------------------

-- Place pour une fiche de plus ; false : aucune (MAX_SHOWN). Jamais montrées : les trop vieilles partent, puis les plus
-- anciennes au-delà de MaxThefts. Montrées (Seen) : gardées SHOWN_DAYS jours, un reçu peut encore arriver. Achat en cours :
-- toujours gardée.
local function makeRoom(thefts: { [string]: any }): boolean
	local now = os.time()
	type Dated = { id: string, at: number }
	local fresh: { Dated } = {}
	local shown = 0
	for id, theft in thefts do
		if not readable(theft) then
			thefts[id] = nil
		elseif theft.Asked ~= nil then
			shown += 1
		elseif type(theft.Seen) == "number" then
			if now - theft.Seen > SHOWN_DAYS * DAY then
				thefts[id] = nil
			else
				shown += 1
			end
		elseif now - theft.At > REVENGE.OfferSeconds then
			thefts[id] = nil
		else
			table.insert(fresh, { id = id, at = theft.At })
		end
	end
	table.sort(fresh, function(a: Dated, b: Dated): boolean
		return a.at < b.at
	end)
	for index = 1, #fresh + 1 - REVENGE.MaxThefts do
		thefts[fresh[index].id] = nil
	end
	return shown < MAX_SHOWN
end

-- PvPService.AfterSteal : sans yield. `entry` = l'objet dans le profil du voleur.
local function onSteal(thief: Player, victim: Player, entry: any)
	local def = Items.ById[entry.Id]
	if def == nil then
		return
	end
	local income = Formulas.RoundIncome(Formulas.ItemIncome(entry.Id) * Mutations.IncomeMultiplier(entry.Mutation, entry.Weight))
	if LiveFeatures.On("StealWin") then
		send("StealWin", thief, victim.UserId, victim.DisplayName, entry.Id, income)
	end
	local offer = Monetization.RevengeOfferFor(def.Rarity)
	if offer == nil or not MonetizationService.IsEnabled() then
		TheftScreens.SendClosedOffer(thief, victim, entry, income) -- 23/12 : au DEV, l'écran se voit, achat fermé
		return
	end
	-- Aucune copie d'un objet vendu en Robux (décision de Cantin) : les objets de la caisse exclusive, retirés compris.
	if (def :: any).Exclusive == true or table.find(Monetization.Crate.Items, entry.Id) ~= nil then
		return
	end
	-- « Busy » (un achat en cours entre eux) n'arrête pas l'offre : il peut finir sans achat, la demande le reverra.
	if pairState(victim, thief.UserId) == "Limit" then
		return
	end
	local revenge = revengeOf(DataService.Get(victim), true)
	if revenge == nil then
		return
	end
	if not makeRoom(revenge.Thefts) then
		return
	end
	local theftId = HttpService:GenerateGUID(false)
	revenge.Thefts[theftId] = {
		Thief = thief.UserId,
		At = os.time(),
		Tier = offer.Index,
		Item = {
			Id = entry.Id,
			Zone = entry.Zone,
			Mutation = Mutations.Sanitize(entry.Mutation), -- une table neuve : rien de partagé avec le voleur
			Weight = entry.Weight,
			Odds = entry.Odds,
		},
	}
	offers[victim] = offers[victim] or {}
	offers[victim][theftId] = os.clock()
	local effect = if entry.Mutation then entry.Mutation.Effect else nil
	send("RevengeOffer", victim, theftId, thief.UserId, thief.DisplayName, entry.Id, income, offer.Price, entry.Weight, effect)
end

------------------------------------------------------------------------------
-- Demande
------------------------------------------------------------------------------

-- Fiche encore demandable de ce joueur, et son palier vendu maintenant ; nil : plus rien à vendre pour elle.
local function sellable(player: Player, theftId: string): (any, Offer?)
	local revenge = revengeOf(DataService.Get(player), false)
	local theft = if revenge then revenge.Thefts[theftId] else nil
	if not readable(theft) or not MonetizationService.IsEnabled() then
		return nil, nil
	end
	local def = Items.ById[theft.Item.Id]
	local offer = if def then Monetization.RevengeOfferFor(def.Rarity) else nil
	if offer == nil or offer.Index ~= theft.Tier then
		return nil, nil
	end
	return theft, offer
end

-- Remote RevengeBuy. Rien de donné ici : le reçu le fait.
local function onBuy(player: Player, theftId: any)
	local mine = offers[player]
	local since = if mine and type(theftId) == "string" then mine[theftId] else nil
	if since == nil then
		return -- pas un vol proposé à ce joueur sur ce serveur (ou copie déjà livrée)
	end
	local theft, offer = sellable(player, theftId)
	if theft == nil or offer == nil or os.clock() - since > REVENGE.OfferSeconds or windowsOf(theft) >= REVENGE.MaxWindows then
		if not isAsking(player, theftId) then
			mine[theftId] = nil
		end
		answer(player, theftId, "Expired", MESSAGES.Expired)
		return
	end
	if Monetization.TutorialNoPaidOffers(player) then -- L-821 : aucune fenêtre d'achat pendant le tuto ; l'offre reste ouverte
		answer(player, theftId, "Retry", MESSAGES.Retry)
		return
	end
	if askedOf(player, DataService.Get(player)) ~= nil then
		answer(player, theftId, "Busy", MESSAGES.Busy)
		return
	end
	local taken = pairState(player, theft.Thief)
	if taken ~= nil then
		answer(player, theftId, taken, if taken == "Limit" then MESSAGES.Limit else MESSAGES.Busy)
		return
	end

	-- La demande d'abord, sauvegardée avec Seen et Windows ; la fenêtre d'achat ensuite : le reçu saura quel vol livrer, même
	-- après un arrêt brutal et la demande libérée.
	local asked = os.time()
	local seenBefore, windowsBefore = theft.Seen, theft.Windows
	theft.Asked, theft.Seen, theft.Windows = asked, asked, windowsOf(theft) + 1
	asking[player] = { id = theftId, at = os.clock() }
	opened[player] = nil
	reserve(pairKey(player.UserId, theft.Thief), theftId, false)
	local function notOpened()
		theft.Seen, theft.Windows = seenBefore, windowsBefore
		unask(player, theftId, theft)
		answer(player, theftId, "Retry", MESSAGES.Retry)
	end
	local function isSaved(last: any): boolean
		local id = pick(last, offer)
		return id == theftId and last.Monetization.Revenge.Thefts[theftId].Asked == asked
	end
	DataService.Save(player)
	local deadline = os.clock() + REVENGE.SaveWait
	local saved = DataService.SavedState(player, isSaved)
	while saved == false and os.clock() < deadline do
		task.wait(SAVE_POLL)
		saved = DataService.SavedState(player, isSaved)
	end
	-- Après le yield : la même fiche, toujours demandée et toujours vendue, chez un joueur toujours là.
	local current, currentOffer = sellable(player, theftId)
	if player.Parent ~= Players or saved ~= true or current ~= theft or currentOffer ~= offer or not isAsking(player, theftId) then
		notOpened()
		return
	end
	opened[player] = theftId
	local ok, err = pcall(function()
		local testBuy = MonetizationService.TestBuy -- achat d'essai dans Studio, place du DEV ; absent : bouchon d'un banc
		if testBuy == nil or not testBuy.prompt(player, offer.Id, false) then
			MarketplaceService:PromptProductPurchase(player, offer.Id)
		end
	end)
	if not ok then
		warn(`[RevengeService] fenêtre d'achat {offer.Key} : {err}`)
		notOpened()
		return
	end
	answer(player, theftId, "Opened")
end

-- PromptProductPurchaseFinished : fenêtre fermée sans achat, la demande est retirée ; achat : elle reste jusqu'au reçu.
local function onPromptFinished(userId: number, productId: number, purchased: boolean)
	local player = Players:GetPlayerByUserId(userId)
	local mine = if player then asking[player] else nil
	if player == nil or mine == nil or purchased or opened[player] ~= mine.id then
		return
	end
	local theftId = mine.id
	local revenge = revengeOf(DataService.Get(player), false)
	local theft = if revenge then revenge.Thefts[theftId] else nil
	if readable(theft) and REVENGE.Offers[theft.Tier].Id == productId then
		unask(player, theftId, theft)
		answer(player, theftId, "Cancelled")
	end
end

------------------------------------------------------------------------------
-- Reçu (MonetizationService.Revenge : chemin idempotent commun)
------------------------------------------------------------------------------

-- Raison de ne pas livrer maintenant (reçu laissé à Roblox, rappelé plus tard), ou nil. Jamais « inventaire plein ».
local function problem(player: Player, data: any, offer: Offer): string?
	if type(data.Items) ~= "table" then
		return "Items illisible"
	end
	local theftId, theft = pick(data, offer)
	if theft == nil then
		return "aucun vol à livrer pour ce palier (ou copie du jour déjà achetée avec ce joueur)"
	end
	-- Fiche Asked comprise : une 2e fenêtre a pu être payée le même jour entre ces deux joueurs. Le reçu attend, fiche gardée.
	if pairState(player, theft.Thief, theftId) == "Limit" then
		return "copie du jour déjà achetée entre ces deux joueurs"
	end
	if Items.ById[theft.Item.Id] == nil then
		return `objet {theft.Item.Id} absent du catalogue`
	end
	return nil
end

-- D'un seul tenant, sans yield ; `problem` a été vérifié dans la même exécution.
local function grant(player: Player, data: any, offer: Offer): string
	local theftId, theft = pick(data, offer)
	assert(theftId ~= nil, "aucun vol à livrer")
	local revenge = revengeOf(data, false)
	local kept = theft.Item
	local uid = HttpService:GenerateGUID(false)
	data.Items[uid] = {
		Id = kept.Id,
		Source = "NPC", -- comme un objet de la caisse achetée
		At = os.time(),
		Zone = kept.Zone,
		Mutation = Mutations.Sanitize(kept.Mutation),
		Weight = kept.Weight,
		Odds = kept.Odds,
		Paid = true, -- acheté en Robux : à garder par la remise à zéro du profil (AdminService) ; perdu si l'objet est volé
	}
	local left = windowsOf(theft) - 1
	if left > 0 then
		theft.Asked, theft.Windows = nil, left
	else
		revenge.Thefts[theftId] = nil
	end
	local now = today()
	for other, bought in revenge.Pairs :: { [string]: any } do
		if bought ~= now then
			revenge.Pairs[other] = nil
		end
	end
	revenge.Pairs[tostring(theft.Thief)] = now
	reserve(pairKey(player.UserId, theft.Thief), theftId, true)
	if isAsking(player, theftId) then
		asking[player] = nil
	end
	if offers[player] then
		offers[player][theftId] = nil
	end
	-- L'objet est donné : une erreur de rangement ou d'affichage ne refait jamais le don.
	local slot: number? = nil
	local ok, err = pcall(function()
		slot = DisplayService.PlaceAuto(player, uid)
		if slot == nil then
			MonetizationService.Revenge.refresh(player)
		end
	end)
	if not ok then
		warn(`[RevengeService] rangement de la copie {kept.Id} : {err} (objet gardé dans l'inventaire)`)
	end
	for _, listener in deliveredListeners do
		task.spawn(listener, player, kept.Id, theft.Thief, theft.At)
	end
	local text = if slot then MESSAGES.Display else MESSAGES.Inventory
	answer(player, theftId, if slot then "Display" else "Inventory", string.format(text, Items.ById[kept.Id].DisplayName))
	return `copie de {kept.Id}, {if slot then `présentoir {slot}` else "inventaire"}`
end

------------------------------------------------------------------------------
-- Démarrage
------------------------------------------------------------------------------

function RevengeService.OnDelivered(listener: (buyer: Player, itemId: string, thiefId: number, stolenAt: number) -> ())
	table.insert(deliveredListeners, listener)
end

function RevengeService.Init()
	-- Toujours posés : un reçu payé est livré même interrupteur coupé (sans produit créé, il n'en arrive aucun).
	MonetizationService.Revenge.problem = problem
	MonetizationService.Revenge.grant = grant
	PvPService.AfterSteal = onSteal
	local ok, err = pcall(function()
		(Net.Server :: any).RevengeBuy:Connect(onBuy)
	end)
	if not ok then
		warn(`[RevengeService] Net.Server.RevengeBuy : {err}`)
	end
	MarketplaceService.PromptProductPurchaseFinished:Connect(onPromptFinished)
	DataService.OnProfileLoaded(function(player: Player)
		loadedAt[player] = os.clock()
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		-- `reserved` reste : un achat en cours chez un joueur parti compte encore pour la journée.
		offers[player] = nil
		asking[player] = nil
		opened[player] = nil
		loadedAt[player] = nil
	end)
end

return RevengeService
