--!strict
-- RevengeService (L-1002, Cantin 22/12) : après un vol réussi entre deux joueurs, la victime peut acheter en Robux une copie
-- exacte de l'objet volé (mutation, poids et cote compris) ; le voleur garde le sien. Interrupteur Features.Revenge /
-- RevengeDev (Monetization.RevengeOn, lu à chaque vol et à chaque demande) ; prix, produits et réglages :
-- Config/Monetization.Revenge. Écrans UI_Revenge et UI_StealWin : lot des écrans (remotes de Net/Definitions).
--
-- Vol (PvPService.AfterSteal, même exécution que le transfert, avant les sauvegardes du vol) : si une copie peut se vendre
-- (interrupteur, boutique, achats permis, produit du palier créé, objet pas vendu en Robux, pas déjà une copie achetée
-- aujourd'hui entre ces deux joueurs), une fiche entre dans le profil de la victime (Monetization.Revenge.Thefts, copie de
-- l'objet et palier de prix) et RevengeOffer part. Sinon : rien, ni remote ni écriture.
--
-- Demande (remote RevengeBuy(theftId), seul argument) : vol reçu par ce joueur sur ce serveur il y a moins d'OfferSeconds,
-- palier toujours vendu, aucune autre demande en cours chez lui, aucune copie achetée ou en cours d'achat aujourd'hui entre
-- ces deux joueurs, dans un sens ou dans l'autre. Refus : message, aucune fenêtre d'achat (jamais un paiement accepté puis
-- refusé). Accepté : fiche marquée Asked, profil sauvegardé avec elle (attente SaveWait au plus), puis fenêtre d'achat.
--
-- Reçu : il ne porte que le produit (le palier), jamais le vol. Une seule fiche est Asked à la fois : c'est l'objet que le
-- joueur a vu en payant, et la fiche était sauvegardée avant la fenêtre (départ, autre serveur, arrêt : même réponse). Un autre
-- vol entre-temps ajoute une fiche sans toucher à celle-là. Le don est d'un seul tenant avec le PurchaseId (chemin commun de
-- MonetizationService) : objet ajouté, fiche retirée, jour noté ; puis présentoir libre, sinon inventaire, plein compris.
-- Rien d'autre n'est donné : ni découverte d'Index, ni quête, ni vol compté, ni Speed de rareté.
-- Deux fenêtres : la seconde demande attend la fin de la première (« Busy »). Fenêtre fermée sans achat : Asked retiré, Seen
-- gardé. Un reçu qui arrive sans fiche Asked (signal de fermeture faux ou en avance) livre la dernière fenêtre ouverte (Seen),
-- si la limite du jour de cette paire est libre ; sinon il attend chez Roblox (NotProcessedYet) et se livre un autre jour.
--
-- Limite « une par jour (UTC) entre les deux mêmes joueurs » : Pairs du profil de l'acheteur, plus la mémoire du serveur
-- (l'autre sens, même acheteur parti), plus le profil de l'autre joueur s'il est là. Le jour est celui de la demande.
--
-- Demande restée Asked d'une séance précédente (fenêtre ouverte au départ, aucun reçu) : libérée StaleSeconds s après le
-- chargement du profil, sauf don à refaire (PendingGrants) de ce palier.
-- Limite connue (V0) : un reçu payé juste avant un départ et rappelé plus de StaleSeconds s après le retour, alors que le joueur
-- a rouvert entre-temps une fenêtre du même palier, livrerait les deux copies dans l'autre ordre (la
-- seconde le lendemain si c'est la même paire), jamais une de moins.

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

local DataService = require(script.Parent.DataService)
local DisplayService = require(script.Parent.DisplayService)
local MonetizationService = require(script.Parent.MonetizationService)
local PvPService = require(script.Parent.PvPService)

type Offer = Monetization.RevengeOffer
-- owner = vol dont la demande est en cours ; nil : copie achetée (définitif pour la journée).
type Reservation = { day: number, owner: string? }

local REVENGE = Monetization.Revenge
local MESSAGES = REVENGE.Messages
local DAY = 86400
local SAVE_POLL = 0.1 -- s

local RevengeService = {}
RevengeService.Priority = 170 -- après MonetizationService (150)

local offers: { [Player]: { [string]: number } } = {} -- [id du vol] = os.clock() du vol : copies encore demandables
local asking: { [Player]: string } = {} -- vol de la demande en cours, faite sur ce serveur
local loadedAt: { [Player]: number } = {} -- os.clock() du chargement du profil
local reserved: { [string]: Reservation } = {} -- [paire de joueurs] : copie achetée ou en cours d'achat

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

local function reserve(key: string, day: number, owner: string?)
	local now = today()
	for other, entry in reserved do
		if entry.day < now then
			reserved[other] = nil
		end
	end
	reserved[key] = { day = day, owner = owner }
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

-- Retire la demande de cette fiche (fenêtre fermée, pas ouverte, ou oubliée) et libère la paire.
local function unask(player: Player, theftId: string, theft: any)
	theft.Asked = nil
	if asking[player] == theftId then
		asking[player] = nil
	end
	local key = pairKey(player.UserId, theft.Thief)
	local entry = reserved[key]
	if entry ~= nil and entry.owner == theftId then
		reserved[key] = nil
	end
end

-- Fiche dont l'achat est en cours chez ce joueur, ou nil. Une demande d'une séance précédente sans reçu est libérée ici
-- (StaleSeconds, voir l'en-tête).
local function askedOf(player: Player, data: any): (string?, any)
	local revenge = revengeOf(data, false)
	if revenge == nil then
		return nil, nil
	end
	for id, theft in revenge.Thefts :: { [string]: any } do
		if not readable(theft) or theft.Asked == nil then
			continue
		end
		if asking[player] == id then
			return id, theft
		end
		local since = loadedAt[player]
		if since == nil or os.clock() - since < REVENGE.StaleSeconds then
			return id, theft
		end
		if type(data.PendingGrants) == "table" then
			for _, entry in data.PendingGrants do
				if type(entry) == "table" and entry.Key == REVENGE.Offers[theft.Tier].Key then
					return id, theft
				end
			end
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
	return if theft ~= nil and theft.Thief == thiefId and theft.Asked // DAY == today() then "Busy" else nil
end

-- Le même état pour la paire entière, dans les deux sens ; nil : copie du jour libre.
local function pairState(player: Player, otherId: number): string?
	local mine = boughtBy(player, otherId)
	local theirs = boughtBy(Players:GetPlayerByUserId(otherId), player.UserId)
	local entry = reserved[pairKey(player.UserId, otherId)]
	local here = if entry == nil or entry.day ~= today() then nil elseif entry.owner == nil then "Limit" else "Busy"
	if mine == "Limit" or theirs == "Limit" or here == "Limit" then
		return "Limit"
	end
	return mine or theirs or here
end

------------------------------------------------------------------------------
-- Vol
------------------------------------------------------------------------------

-- Place pour une fiche de plus : les vols jamais demandés et trop vieux partent, puis, à MaxThefts, les plus anciens (jamais
-- demandés d'abord). Une fiche dont l'achat est en cours ne part jamais.
local function makeRoom(thefts: { [string]: any })
	local now = os.time()
	type Dated = { id: string, seen: boolean, at: number }
	local list: { Dated } = {}
	local count = 0
	for id, theft in thefts do
		if not readable(theft) or (theft.Seen == nil and theft.Asked == nil and now - theft.At > REVENGE.OfferSeconds) then
			thefts[id] = nil
			continue
		end
		count += 1
		if theft.Asked == nil then
			table.insert(list, { id = id, seen = theft.Seen ~= nil, at = theft.At })
		end
	end
	table.sort(list, function(a: Dated, b: Dated): boolean
		if a.seen ~= b.seen then
			return b.seen
		end
		return a.at < b.at
	end)
	for index = 1, math.min(count + 1 - REVENGE.MaxThefts, #list) do
		thefts[list[index].id] = nil
	end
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
		return
	end
	-- Aucune copie d'un objet vendu en Robux (décision de Cantin) : les objets de la caisse exclusive, retirés compris.
	if (def :: any).Exclusive == true or table.find(Monetization.Crate.Items, entry.Id) ~= nil then
		return
	end
	if pairState(victim, thief.UserId) ~= nil then
		return
	end
	local revenge = revengeOf(DataService.Get(victim), true)
	if revenge == nil then
		return
	end
	makeRoom(revenge.Thefts)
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
	if theft == nil or offer == nil or os.clock() - since > REVENGE.OfferSeconds then
		if asking[player] ~= theftId then
			mine[theftId] = nil
		end
		answer(player, theftId, "Expired", MESSAGES.Expired)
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

	-- La demande d'abord, sauvegardée ; la fenêtre d'achat ensuite : le reçu saura quel vol livrer.
	local asked = os.time()
	theft.Asked = asked
	asking[player] = theftId
	reserve(pairKey(player.UserId, theft.Thief), asked // DAY, theftId)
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
	if player.Parent ~= Players or saved ~= true or current ~= theft or currentOffer ~= offer or asking[player] ~= theftId then
		unask(player, theftId, theft)
		answer(player, theftId, "Retry", MESSAGES.Retry)
		return
	end
	theft.Seen = asked
	local ok, err = pcall(function()
		MarketplaceService:PromptProductPurchase(player, offer.Id)
	end)
	if not ok then
		warn(`[RevengeService] fenêtre d'achat {offer.Key} : {err}`)
		unask(player, theftId, theft)
		answer(player, theftId, "Retry", MESSAGES.Retry)
		return
	end
	answer(player, theftId, "Opened")
end

-- PromptProductPurchaseFinished : fenêtre fermée sans achat, la demande est retirée ; achat : elle reste jusqu'au reçu.
local function onPromptFinished(userId: number, productId: number, purchased: boolean)
	local player = Players:GetPlayerByUserId(userId)
	local theftId = if player then asking[player] else nil
	if player == nil or theftId == nil or purchased then
		return
	end
	local revenge = revengeOf(DataService.Get(player), false)
	local theft = if revenge then revenge.Thefts[theftId] else nil
	if readable(theft) and theft.Seen ~= nil and REVENGE.Offers[theft.Tier].Id == productId then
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
	local _, theft = pick(data, offer)
	if theft == nil then
		return "aucun vol à livrer pour ce palier (ou copie du jour déjà achetée avec ce joueur)"
	end
	if theft.Asked == nil and pairState(player, theft.Thief) == "Limit" then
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
	}
	revenge.Thefts[theftId] = nil
	local now = today()
	local day = (theft.Asked or os.time()) // DAY
	for other, bought in revenge.Pairs :: { [string]: any } do
		if bought ~= now then
			revenge.Pairs[other] = nil
		end
	end
	if day == now then
		revenge.Pairs[tostring(theft.Thief)] = day
		reserve(pairKey(player.UserId, theft.Thief), day, nil)
	end
	if asking[player] == theftId then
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
	local text = if slot then MESSAGES.Display else MESSAGES.Inventory
	answer(player, theftId, if slot then "Display" else "Inventory", string.format(text, Items.ById[kept.Id].DisplayName))
	return `copie de {kept.Id}, {if slot then `présentoir {slot}` else "inventaire"}`
end

------------------------------------------------------------------------------
-- Démarrage
------------------------------------------------------------------------------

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
		loadedAt[player] = nil
	end)
end

return RevengeService
