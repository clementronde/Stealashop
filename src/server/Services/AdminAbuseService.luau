--!strict
-- AdminAbuseService (Clément, validé par Cantin, 11/12, jeu public) : l'admin abuse, un boost choisi par un admin dans
-- l'onglet ADMIN ABUSE du panneau (commande AdminAbuse d'AdminService), joué sur TOUS les serveurs du jeu à la fois.
-- Boosts, bornes, textes : Config/AdminAbuse. Derrière Features.AdminAbuse (partout) / AdminAbuseDev (jeu DEV, TEST,
-- LAB : Config/ProductIds.IsDev), lus à chaque appel (LiveFeatures : se rallume sans republier).
--
-- Qui : un admin de Config/Admin.UserIds (IRONIX01, charmentvideo) ; en Studio, tout le monde (Admin.StudioEveryone).
-- Un admin par le seul rang du groupe n'y a pas droit (les autres serveurs ne peuvent pas relire son rang).
--
-- Lancement (Command) : boost connu, N arrondi au dixième entre AdminAbuse.MinFactor et le Max du boost, durée entière
-- de MinMinutes à MaxMinutes minutes ; refusé si un boost tourne déjà (V0 : un seul à la fois, « STOP ALL » d'abord).
-- Le message { V, Kind = "Start", Nonce, Boost, Factor, StartsAt, EndsAt, By, ByName, Job } (heures du serveur,
-- Workspace:GetServerTimeNow, la même sur tous les serveurs) est :
--   1. appliqué tout de suite sur ce serveur ;
--   2. écrit dans le MemoryStore (SortedMap AdminAbuse.StoreName, clé StoreKey, expiration = fin + StoreMargin) : un
--      serveur qui démarre pendant le boost le lit (Connect) et le rejoint pour le temps qui reste ; chaque serveur le
--      relit toutes les PollSeconds s (un message perdu est rattrapé) ;
--   3. publié sur le sujet AdminAbuse.Topic (MessagingService) : les autres serveurs l'appliquent dans la seconde.
-- Arrêt (StopId, « STOP ALL ») : un message { Kind = "Stop", At } par les trois mêmes voies ; il arrête partout le boost
-- commencé avant At, et un Start plus ancien que le dernier Stop reçu est ignoré (messages dans le désordre).
-- Chaque message reçu (MessagingService ou MemoryStore) est revalidé (Validate) : version, expéditeur de Admin.UserIds,
-- boost connu, N et durée dans les bornes, heures finies et pas dans le futur (ClockSkew), boost pas fini ; refusé =
-- une ligne dans la sortie, rien ne change. Fin à l'heure : Step (chaque seconde) retire le boost à EndsAt.
--
-- Effets : EventService.SetOverlay (facteurs de AdminAbuse.EffectsOf, multipliés à l'événement live en cours).
-- Attributs du Workspace (bannière, client) : AdminAbuseBoost, AdminAbuseFactor, AdminAbuseEndsAt, et
-- AdminAbuseShelfLuck pour le boost Luck (chance de l'ouverture, StoreHeistService.startReveal). Attribut
-- AdminAbuseOn = true sur chaque admin de UserIds quand l'interrupteur est allumé (onglet du panneau).
-- MessagingService ou MemoryStore absents ou en erreur (Studio sans accès aux API, bancs) : une ligne dans la sortie,
-- le boost joue sur ce serveur seul (réponse « THIS server only »).
--
-- API (serveur, bancs) :
--   AdminAbuseService.IsOn() -> boolean
--   AdminAbuseService.Command(admin, text?, value?, text2?) -> (ok, message)   text = Id du boost ou StopId,
--                                                                              value = N, text2 = minutes
--   AdminAbuseService.Validate(data, now) -> (message?, raison?)
--   AdminAbuseService.Receive(data) -> boolean     message de MessagingService : appliqué ?
--   AdminAbuseService.Poll() -> boolean            relit le MemoryStore : appliqué ?
--   AdminAbuseService.Step()                       fin à l'heure, interrupteur coupé, attribut des admins
--   AdminAbuseService.Connect()                    abonnement et première lecture (dans Start)
--   AdminAbuseService.GetState() -> { Active?, LastStopAt, Counts }
--   11/12, pour AdminAnnounceService : IsListed(userId), CleanName(value), Finite(value), IsDev(), NewNonce(), JobId(),
--   Publish(topic, message) -> (ok, raison?), Subscribe(topic, receive) -> (ok, raison?)

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Admin = require(Shared.Config.Admin)
local AdminAbuse = require(Shared.Config.AdminAbuse)
local Features = require(Shared.Config.Features)

export type Active = {
	Nonce: string,
	Boost: string,
	Factor: number,
	StartsAt: number,
	EndsAt: number,
	By: number,
	ByName: string,
}

local IS_STUDIO = RunService:IsStudio()
local MESSAGES = AdminAbuse.Messages

local AdminAbuseService = {}

local active: Active? = nil
local lastStopAt = -math.huge
local loopStarted = false
local counts = { Sent = 0, Received = 0, Applied = 0, Refused = 0 }

local function log(message: string)
	print(`[AdminAbuseService] {message}`)
end

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function finite(value: any): number?
	return if type(value) == "number" and value == value and value > -math.huge and value < math.huge then value else nil
end

-- Texte reçu d'un autre serveur : sans balises ni caractères de contrôle, coupé à MaxTextLength caractères ; nil si vide
-- ou pas de l'UTF-8.
local function cleanText(value: any): string?
	if type(value) ~= "string" or utf8.len(value) == nil then
		return nil
	end
	local text = string.gsub(value, "[<>&%c]", "")
	local length = utf8.len(text) or 0
	if length > AdminAbuse.MaxTextLength then
		text = string.sub(text, 1, (utf8.offset(text, AdminAbuse.MaxTextLength + 1) :: number) - 1)
	end
	return if text ~= "" then text else nil
end

-- Config/ProductIds (IsDev, variante …Dev), cherché au premier appel ; absent (bancs) : faux, comme la PROD.
local devFlag: boolean? = nil
local function isDev(): boolean
	if devFlag == nil then
		local ok, result = pcall(function(): any
			local module = Shared.Config:FindFirstChild("ProductIds")
			return if module ~= nil then (require :: any)(module) else nil
		end)
		devFlag = ok and type(result) == "table" and (result :: any).IsDev == true
	end
	return devFlag == true
end

function AdminAbuseService.IsOn(): boolean
	local features = Features :: any
	if features.AdminAbuse == true then
		return true
	end
	return features.AdminAbuseDev == true and isDev()
end

-- Admin de la liste (lancer, ou expéditeur d'un message reçu) ; en Studio, tout le monde.
local function listed(userId: any): boolean
	if IS_STUDIO and Admin.StudioEveryone then
		return true
	end
	return type(userId) == "number" and table.find(Admin.UserIds, userId) ~= nil
end

local function shortOf(boostId: string, factor: number): string
	local boost = AdminAbuse.ById[boostId]
	return if boost then string.format(boost.Short, AdminAbuse.FactorText(factor)) else boostId
end

-- EventService, cherché à la demande (absent d'un faux arbre de banc : aucun effet posé, rien d'autre).
local function events(): any
	local ok, result = pcall(function(): any
		local module = script.Parent:FindFirstChild("EventService")
		return if module ~= nil then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end

-- Effets (EventService) et attributs du Workspace selon le boost en cours.
local function publishState()
	local current = active
	local boost = if current then AdminAbuse.ById[current.Boost] else nil
	local effects = if current and boost then AdminAbuse.EffectsOf(boost, current.Factor) else nil
	Workspace:SetAttribute(AdminAbuse.BoostAttribute, if current then current.Boost else nil)
	Workspace:SetAttribute(AdminAbuse.FactorAttribute, if current then current.Factor else nil)
	Workspace:SetAttribute(AdminAbuse.EndsAtAttribute, if current then current.EndsAt else nil)
	Workspace:SetAttribute(AdminAbuse.LuckAttribute, if effects then effects.ShelfLuck else nil)
	local service = events()
	if service and type(service.SetOverlay) == "function" then
		local ok, err = pcall(service.SetOverlay, effects)
		if not ok then
			warn(`[AdminAbuseService] EventService.SetOverlay : {err}`)
		end
	end
end

local function setActive(nextActive: Active?, why: string)
	active = nextActive
	publishState()
	if nextActive then
		log(`{shortOf(nextActive.Boost, nextActive.Factor)} jusqu'à {os.date("!%H:%M:%S", math.floor(nextActive.EndsAt))} UTC : {why}`)
	else
		log(`fin : {why}`)
	end
end

------------------------------------------------------------------------------
-- Messages
------------------------------------------------------------------------------

function AdminAbuseService.Validate(data: any, t: number): (any, string?)
	if type(data) ~= "table" then
		return nil, "pas une table"
	end
	if data.V ~= AdminAbuse.Version then
		return nil, "version inconnue"
	end
	local nonce = cleanText(data.Nonce)
	if nonce == nil then
		return nil, "nonce absent"
	end
	local by = finite(data.By)
	if by == nil or by ~= math.floor(by) or not listed(by) then
		return nil, `expéditeur pas admin ({data.By})`
	end
	local name = cleanText(data.ByName) or tostring(by)
	if data.Kind == "Stop" then
		local at = finite(data.At)
		if at == nil or at > t + AdminAbuse.ClockSkew then
			return nil, "heure d'arrêt fausse"
		end
		return { V = AdminAbuse.Version, Kind = "Stop", Nonce = nonce, At = at, By = by, ByName = name }, nil
	elseif data.Kind ~= "Start" then
		return nil, "sorte inconnue"
	end
	local boost = if type(data.Boost) == "string" then AdminAbuse.ById[data.Boost] else nil
	if boost == nil then
		return nil, "boost inconnu"
	end
	local factor = finite(data.Factor)
	if factor == nil or factor < AdminAbuse.MinFactor or factor > boost.Max then
		return nil, "multiplicateur hors bornes"
	end
	local startsAt, endsAt = finite(data.StartsAt), finite(data.EndsAt)
	if startsAt == nil or endsAt == nil or startsAt > t + AdminAbuse.ClockSkew then
		return nil, "heure de début fausse"
	end
	local duration = endsAt - startsAt
	if duration < AdminAbuse.MinMinutes * 60 - 1 or duration > AdminAbuse.MaxMinutes * 60 + 1 then
		return nil, "durée hors bornes"
	end
	if endsAt <= t then
		return nil, "déjà fini"
	end
	return {
		V = AdminAbuse.Version,
		Kind = "Start",
		Nonce = nonce,
		Boost = boost.Id,
		Factor = factor,
		StartsAt = startsAt,
		EndsAt = endsAt,
		By = by,
		ByName = name,
	}, nil
end

-- Applique un message déjà validé ; vrai si l'état a changé.
local function apply(message: any, source: string): boolean
	if not AdminAbuseService.IsOn() then
		return false
	end
	if message.Kind == "Stop" then
		if message.At > lastStopAt then
			lastStopAt = message.At
		end
		local current = active
		if current and current.StartsAt <= message.At then
			counts.Applied += 1
			setActive(nil, `arrêté par {message.ByName} ({source})`)
			return true
		end
		return false
	end
	if message.StartsAt < lastStopAt then
		return false -- plus ancien que le dernier arrêt
	end
	local current = active
	if current and (current.Nonce == message.Nonce or current.StartsAt > message.StartsAt) then
		return false -- déjà en cours, ou plus ancien que celui en cours
	end
	counts.Applied += 1
	setActive({
		Nonce = message.Nonce,
		Boost = message.Boost,
		Factor = message.Factor,
		StartsAt = message.StartsAt,
		EndsAt = message.EndsAt,
		By = message.By,
		ByName = message.ByName,
	}, `lancé par {message.ByName} ({source})`)
	return true
end

function AdminAbuseService.Receive(data: any): boolean
	counts.Received += 1
	if not AdminAbuseService.IsOn() then
		return false
	end
	local message, why = AdminAbuseService.Validate(data, now())
	if message == nil then
		counts.Refused += 1
		log(`message refusé : {why}`)
		return false
	end
	return apply(message, "MessagingService")
end

------------------------------------------------------------------------------
-- MemoryStore et MessagingService
------------------------------------------------------------------------------

local function sortedMap(): (any, string?)
	local ok, result = pcall(function(): any
		return game:GetService("MemoryStoreService"):GetSortedMap(AdminAbuse.StoreName)
	end)
	if ok and result ~= nil then
		return result, nil
	end
	return nil, `MemoryStore indisponible : {result}`
end

local function save(message: any, seconds: number): (boolean, string?)
	local map, err = sortedMap()
	if map == nil then
		return false, err
	end
	local ok, result = pcall(function()
		map:SetAsync(AdminAbuse.StoreKey, message, math.max(1, math.ceil(seconds)))
	end)
	return ok, if ok then nil else `MemoryStore : {result}`
end

-- Publie `message` sur le sujet `topic` (MessagingService) : (vrai, nil) ou (faux, raison). 11/12 : aussi pour les
-- annonces des admins (AdminAnnounceService).
local function publish(topic: string, message: any): (boolean, string?)
	local ok, result = pcall(function()
		game:GetService("MessagingService"):PublishAsync(topic, message)
	end)
	return ok, if ok then nil else `MessagingService : {result}`
end

local function broadcast(message: any): (boolean, string?)
	local ok, err = publish(AdminAbuse.Topic, message)
	if ok then
		counts.Sent += 1
	end
	return ok, err
end

-- Abonnement au sujet `topic` : receive(data) pour chaque message reçu (sous pcall) ; (vrai, nil) ou (faux, raison).
local function subscribe(topic: string, receive: (any) -> ()): (boolean, string?)
	local ok, err = pcall(function()
		game:GetService("MessagingService"):SubscribeAsync(topic, function(packet: any)
			local data = if type(packet) == "table" then packet.Data else nil
			local okReceive, errReceive = pcall(receive :: any, data) -- :: any : ancien solveur (pcall à une valeur)
			if not okReceive then
				warn(`[AdminAbuseService] réception ({topic}) : {errReceive}`)
			end
		end)
	end)
	return ok, if ok then nil else tostring(err)
end

function AdminAbuseService.Poll(): boolean
	if not AdminAbuseService.IsOn() then
		return false
	end
	local map, err = sortedMap()
	if map == nil then
		log(`relecture : {err}`)
		return false
	end
	local ok, value = pcall(function(): any
		return map:GetAsync(AdminAbuse.StoreKey)
	end)
	if not ok then
		log(`relecture : MemoryStore : {value}`)
		return false
	end
	if value == nil then
		return false
	end
	local message = AdminAbuseService.Validate(value, now())
	return message ~= nil and apply(message, "MemoryStore")
end

local function jobId(): string
	local ok, id = pcall(function(): any
		return game.JobId
	end)
	return if ok and type(id) == "string" then id else ""
end

local nonceCount = 0
local function newNonce(): string
	local ok, guid = pcall(function(): any
		return HttpService:GenerateGUID(false)
	end)
	if ok and type(guid) == "string" then
		return guid
	end
	nonceCount += 1
	return `{string.sub(jobId(), 1, 20)}-{math.floor(now())}-{nonceCount}`
end

-- Écrit et publie `message` ; texte de la réponse selon ce qui est passé (une des deux voies suffit aux autres serveurs).
local function send(message: any, seconds: number): (boolean, string?)
	local saved, saveErr = save(message, seconds)
	local sent, sendErr = broadcast(message)
	if not saved then
		log(`écriture ratée : {saveErr}`)
	end
	if not sent then
		log(`envoi raté : {sendErr}`)
	end
	return saved or sent, if saved or sent then nil else `{sendErr}`
end

------------------------------------------------------------------------------
-- Commande (AdminService a déjà vérifié que l'appelant est admin)
------------------------------------------------------------------------------

local function stopAll(admin: Player): (boolean, string)
	local message = {
		V = AdminAbuse.Version,
		Kind = "Stop",
		Nonce = newNonce(),
		At = now(),
		By = admin.UserId,
		ByName = admin.Name,
		Job = jobId(),
	}
	apply(message, "ce serveur")
	local ok, err = send(message, AdminAbuse.MaxMinutes * 60 + AdminAbuse.StoreMargin)
	if ok then
		return true, MESSAGES.Stopped
	end
	return true, string.format(MESSAGES.StoppedLocal, tostring(err))
end

function AdminAbuseService.Command(admin: Player, text: string?, value: number?, text2: string?): (boolean, string)
	if not AdminAbuseService.IsOn() then
		return false, MESSAGES.Off
	end
	if not listed(admin.UserId) then
		return false, MESSAGES.NotListed
	end
	if text == AdminAbuse.StopId then
		return stopAll(admin)
	end
	local boost = if text ~= nil then AdminAbuse.ById[text] else nil
	if boost == nil then
		return false, MESSAGES.UnknownBoost
	end
	local raw = finite(value)
	local factor = if raw then math.round(raw * 10) / 10 else nil
	if factor == nil or factor < AdminAbuse.MinFactor or factor > boost.Max then
		return false, string.format(MESSAGES.BadFactor, AdminAbuse.FactorText(AdminAbuse.MinFactor), AdminAbuse.FactorText(boost.Max))
	end
	local minutes = if text2 ~= nil then finite(tonumber(text2)) else nil
	if minutes == nil or minutes ~= math.floor(minutes) or minutes < AdminAbuse.MinMinutes or minutes > AdminAbuse.MaxMinutes then
		return false, string.format(MESSAGES.BadMinutes, AdminAbuse.MinMinutes, AdminAbuse.MaxMinutes)
	end
	AdminAbuseService.Step() -- un boost fini mais pas encore relevé ne bloque pas
	local current = active
	if current then
		return false, string.format(MESSAGES.Running, `ADMIN ABUSE {shortOf(current.Boost, current.Factor)}`)
	end
	local t = now()
	local message = {
		V = AdminAbuse.Version,
		Kind = "Start",
		Nonce = newNonce(),
		Boost = boost.Id,
		Factor = factor,
		StartsAt = t,
		EndsAt = t + minutes * 60,
		By = admin.UserId,
		ByName = admin.Name,
		Job = jobId(),
	}
	apply(message, "ce serveur")
	local shown = shortOf(boost.Id, factor)
	local ok, err = send(message, minutes * 60 + AdminAbuse.StoreMargin)
	if ok then
		return true, string.format(MESSAGES.Started, shown, `{minutes} min`)
	end
	return true, string.format(MESSAGES.StartedLocal, shown, `{minutes} min`, tostring(err))
end

------------------------------------------------------------------------------
-- Tours et démarrage
------------------------------------------------------------------------------

function AdminAbuseService.Step()
	local on = AdminAbuseService.IsOn()
	local current = active
	if current and now() >= current.EndsAt then
		setActive(nil, "temps écoulé")
	elseif current and not on then
		setActive(nil, "interrupteur coupé")
	end
	for _, player in Players:GetPlayers() do
		local want: boolean? = if on and listed(player.UserId) then true else nil
		if player:GetAttribute(AdminAbuse.OnAttribute) ~= want then
			player:SetAttribute(AdminAbuse.OnAttribute, want)
		end
	end
end

function AdminAbuseService.GetState(): { Active: Active?, LastStopAt: number, Counts: { [string]: number } }
	local current = active
	return { Active = if current then table.clone(current) else nil, LastStopAt = lastStopAt, Counts = table.clone(counts) }
end

-- Abonnement au sujet et première lecture du MemoryStore (un boost commencé avant le démarrage de ce serveur).
function AdminAbuseService.Connect()
	local ok, err = subscribe(AdminAbuse.Topic, function(data: any)
		AdminAbuseService.Receive(data)
	end)
	if not ok then
		log(`abonnement à {AdminAbuse.Topic} raté : {err} (ce serveur ne reçoit que par la relecture du MemoryStore)`)
	end
	AdminAbuseService.Poll()
end

function AdminAbuseService.Init()
	publishState()
end

function AdminAbuseService.Start()
	if loopStarted then
		return
	end
	loopStarted = true
	AdminAbuseService.Connect()
	task.spawn(function()
		while true do
			task.wait(AdminAbuse.PollSeconds)
			local ok, err = pcall(AdminAbuseService.Poll)
			if not ok then
				warn(`[AdminAbuseService] relecture : {err}`)
			end
		end
	end)
	while true do
		local ok, err = pcall(AdminAbuseService.Step :: any) -- :: any : l ancien solveur croit que pcall ne renvoie qu une valeur
		if not ok then
			warn(`[AdminAbuseService] tour : {err}`)
		end
		task.wait(1)
	end
end

-- 11/12 (annonces des admins, AdminAnnounceService) : mêmes admins, même nettoyage des noms, même transport.
AdminAbuseService.IsListed = listed
AdminAbuseService.CleanName = cleanText
AdminAbuseService.Finite = finite
AdminAbuseService.IsDev = isDev
AdminAbuseService.NewNonce = newNonce
AdminAbuseService.JobId = jobId
AdminAbuseService.Publish = publish
AdminAbuseService.Subscribe = subscribe

return AdminAbuseService
