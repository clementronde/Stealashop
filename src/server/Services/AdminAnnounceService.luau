--!strict
-- AdminAnnounceService (Cantin, 11/12, jeu public) : les annonces des admins, section ANNOUNCE du panneau admin (commande
-- Announce d'AdminService, remote AdminAnnounce), montrées à tous les joueurs de TOUS les serveurs du jeu, en haut de
-- l'écran, au-dessus de toutes les UI (AdminAnnouncementController). Bornes, textes : Config/AdminAnnounce. Derrière
-- Features.AdminAnnounce (partout) / AdminAnnounceDev (jeu DEV, TEST, LAB : Config/ProductIds.IsDev), lus à chaque appel.
--
-- Qui : un admin de Config/Admin.UserIds (en Studio, tout le monde), comme l'admin abuse (AdminAbuseService.IsListed).
--
-- Envoi (Command) : message nettoyé (Clean : caractères de contrôle en espaces, balises < > retirées) de MinLength à
-- MaxLength caractères ; durée entière de MinSeconds à MaxSeconds s (DefaultSeconds si absente) ; une annonce au plus
-- toutes les Cooldown s par admin (sur ce serveur ; un envoi refusé par le filtre ne compte pas). Le texte passe
-- OBLIGATOIREMENT par le filtre de Roblox (TextService:FilterStringAsync(texte, admin, PublicChat) puis
-- GetNonChatStringForBroadcastAsync) ; filtre en erreur = refus, rien n'est envoyé. Le message
-- { V, Kind = "Announce", Nonce, Text (filtré), Seconds, SentAt, By, ByName, Job } (SentAt : Workspace:GetServerTimeNow,
-- la même heure sur tous les serveurs) est :
--   1. montré tout de suite sur ce serveur ;
--   2. publié sur le sujet AdminAnnounce.Topic (transport d'AdminAbuseService.Publish) : les autres serveurs le montrent
--      dans la seconde. MessagingService en erreur : montré sur ce serveur seul (réponse « THIS server only »).
-- V0 : PAS de rattrapage (pas de MemoryStore) : un serveur qui démarre après l'envoi ne montre pas l'annonce, un joueur
-- qui arrive pendant qu'elle est affichée non plus.
-- Réception (Receive) : chaque message est revalidé (Validate) : version, sorte, expéditeur de Admin.UserIds, texte et
-- durée dans les bornes, heure pas dans le futur (ClockSkew) et annonce pas déjà finie ; refusé = une ligne dans la
-- sortie, rien n'est montré. Le texte reçu n'est pas refiltré (déjà filtré par le serveur qui l'envoie). Un même Nonce
-- n'est montré qu'une fois (son propre message revient par l'abonnement).
-- Montrer : remote AdminAnnouncement(text, seconds, by, byName) à tous les joueurs du serveur (seconds = temps qui reste ; L-856 :
-- by et byName = l'admin qui écrit, pour la ligne de chat d'UI_AnnounceChat). L-856 (panneau v5) : Command(…, here = true) montre
-- l'annonce sur CE serveur seulement, sans la publier.
-- Attribut AdminAnnounceOn = true sur chaque admin de UserIds quand l'interrupteur est allumé (onglet du panneau).
--
-- API (serveur, bancs) :
--   AdminAnnounceService.IsOn() -> boolean
--   AdminAnnounceService.Clean(value) -> string?
--   AdminAnnounceService.Command(admin, text?, seconds?, here?) -> (ok, message)
--   AdminAnnounceService.Validate(data, now) -> (message?, raison?)
--   AdminAnnounceService.Receive(data) -> boolean      message de MessagingService : montré ?
--   AdminAnnounceService.Step()                        attribut des admins, nonces oubliés
--   AdminAnnounceService.Connect()                     abonnement (dans Start)
--   AdminAnnounceService.GetState() -> { Last?, Counts }

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Admin = require(Shared.Config.Admin)
local AdminAnnounce = require(Shared.Config.AdminAnnounce)
local Features = require(Shared.Config.Features)
local Net = require(Shared.Net.Net)

local AdminAbuseService = require(script.Parent.AdminAbuseService)

export type Shown = { Nonce: string, Text: string, Seconds: number, By: number, ByName: string }

local MESSAGES = AdminAnnounce.Messages

local AdminAnnounceService = {}

local lastSentAt: { [number]: number } = {} -- UserId → os.clock() du dernier envoi
local sending: { [number]: boolean } = {} -- UserId → filtre en cours
local seen: { [string]: number } = {} -- Nonce → heure du serveur où l'oublier
local last: Shown? = nil
local loopStarted = false
local counts = { Sent = 0, Received = 0, Shown = 0, Refused = 0, FilterFailed = 0 }

local function log(message: string)
	print(`[AdminAnnounceService] {message}`)
end

local function now(): number
	return Workspace:GetServerTimeNow()
end

function AdminAnnounceService.IsOn(): boolean
	local features = Features :: any
	if features.AdminAnnounce == true then
		return true
	end
	return features.AdminAnnounceDev == true and AdminAbuseService.IsDev()
end

-- Message nettoyé : caractères de contrôle (retours à la ligne compris) en espaces, balises < > retirées, espaces en
-- trop retirés. nil si ce n'est pas une chaîne UTF-8. Pas coupé : les bornes se vérifient à part.
function AdminAnnounceService.Clean(value: any): string?
	if type(value) ~= "string" or utf8.len(value) == nil then
		return nil
	end
	local text = (string.gsub(value, "%c", " "))
	text = (string.gsub(text, "[<>]", ""))
	text = (string.gsub(text, "%s+", " "))
	return string.match(text, "^%s*(.-)%s*$") or ""
end

-- L-895 (Clément ; Features.AdminAnnounceBig / AdminAnnounceBigDev) : longueur permise à l'ENVOI = MaxLengthBig (70) allumé,
-- MaxLength (150) coupé. Un message reçu d'un autre serveur garde la borne MaxLength (il a pu être envoyé coupé).
function AdminAnnounceService.MaxLength(): number
	local features = Features :: any
	if features.AdminAnnounceBig == true or (features.AdminAnnounceBigDev == true and AdminAbuseService.IsDev()) then
		return AdminAnnounce.MaxLengthBig
	end
	return AdminAnnounce.MaxLength
end

local function lengthOk(text: string): boolean
	local length = utf8.len(text) or 0
	return length >= AdminAnnounce.MinLength and length <= AdminAnnounce.MaxLength
end

local function secondsOk(seconds: number?): boolean
	return seconds ~= nil and seconds == math.floor(seconds) and seconds >= AdminAnnounce.MinSeconds and seconds <= AdminAnnounce.MaxSeconds
end

------------------------------------------------------------------------------
-- Messages
------------------------------------------------------------------------------

function AdminAnnounceService.Validate(data: any, t: number): (any, string?)
	if type(data) ~= "table" then
		return nil, "pas une table"
	end
	if data.V ~= AdminAnnounce.Version then
		return nil, "version inconnue"
	end
	if data.Kind ~= "Announce" then
		return nil, "sorte inconnue"
	end
	local nonce = AdminAbuseService.CleanName(data.Nonce)
	if nonce == nil then
		return nil, "nonce absent"
	end
	local by = AdminAbuseService.Finite(data.By)
	if by == nil or by ~= math.floor(by) or not AdminAbuseService.IsListed(by) then
		return nil, `expéditeur pas admin ({data.By})`
	end
	local text = AdminAnnounceService.Clean(data.Text)
	if text == nil or not lengthOk(text) then
		return nil, "texte hors bornes"
	end
	local seconds = AdminAbuseService.Finite(data.Seconds)
	if not secondsOk(seconds) then
		return nil, "durée hors bornes"
	end
	local sentAt = AdminAbuseService.Finite(data.SentAt)
	if sentAt == nil or sentAt > t + AdminAnnounce.ClockSkew then
		return nil, "heure d'envoi fausse"
	end
	if sentAt + (seconds :: number) <= t then
		return nil, "déjà fini"
	end
	return {
		V = AdminAnnounce.Version,
		Kind = "Announce",
		Nonce = nonce,
		Text = text,
		Seconds = seconds,
		SentAt = sentAt,
		By = by,
		ByName = AdminAbuseService.CleanName(data.ByName) or tostring(by),
	}, nil
end

-- Montre un message déjà validé à tous les joueurs de ce serveur, pour le temps qui reste ; vrai si montré.
local function show(message: any, source: string): boolean
	if not AdminAnnounceService.IsOn() or seen[message.Nonce] ~= nil then
		return false
	end
	local t = now()
	seen[message.Nonce] = message.SentAt + message.Seconds + AdminAnnounce.ClockSkew
	local remaining = math.min(message.Seconds, message.SentAt + message.Seconds - t)
	if remaining <= 0 then
		return false
	end
	Net.Server.AdminAnnouncement:FireAll(message.Text, remaining, message.By, message.ByName) -- L-856 : auteur (ligne de chat)
	counts.Shown += 1
	last = { Nonce = message.Nonce, Text = message.Text, Seconds = remaining, By = message.By, ByName = message.ByName }
	log(`annonce de {message.ByName} ({source}), {math.ceil(remaining)} s : {message.Text}`)
	return true
end

function AdminAnnounceService.Receive(data: any): boolean
	counts.Received += 1
	if not AdminAnnounceService.IsOn() then
		return false
	end
	local message, why = AdminAnnounceService.Validate(data, now())
	if message == nil then
		counts.Refused += 1
		log(`message refusé : {why}`)
		return false
	end
	return show(message, "MessagingService")
end

------------------------------------------------------------------------------
-- Commande (AdminService a déjà vérifié que l'appelant est admin)
------------------------------------------------------------------------------

-- Filtre de Roblox, obligatoire : le texte filtré pour tous, ou nil (erreur du filtre).
local function filter(text: string, userId: number): string?
	local ok, result = pcall(function(): any
		local service = game:GetService("TextService") :: TextService
		local filtered = service:FilterStringAsync(text, userId, Enum.TextFilterContext.PublicChat)
		return filtered:GetNonChatStringForBroadcastAsync()
	end)
	if not ok then
		log(`filtre en erreur : {result}`)
		return nil
	end
	return if type(result) == "string" then result else nil
end

function AdminAnnounceService.Command(admin: Player, text: string?, seconds: number?, here: boolean?): (boolean, string)
	if not AdminAnnounceService.IsOn() then
		return false, MESSAGES.Off
	end
	local userId = admin.UserId
	if not AdminAbuseService.IsListed(userId) then
		return false, MESSAGES.NotListed
	end
	local clean = AdminAnnounceService.Clean(text)
	local maxLength = AdminAnnounceService.MaxLength()
	if clean == nil or not lengthOk(clean) or (utf8.len(clean) or 0) > maxLength then
		return false, string.format(MESSAGES.BadLength, AdminAnnounce.MinLength, maxLength)
	end
	local duration = if seconds == nil then AdminAnnounce.DefaultSeconds else AdminAbuseService.Finite(seconds)
	if not secondsOk(duration) then
		return false, string.format(MESSAGES.BadSeconds, AdminAnnounce.MinSeconds, AdminAnnounce.MaxSeconds)
	end
	local previous = lastSentAt[userId]
	if previous ~= nil and os.clock() - previous < AdminAnnounce.Cooldown then
		return false, string.format(MESSAGES.Cooldown, math.max(1, math.ceil(AdminAnnounce.Cooldown - (os.clock() - previous))))
	end
	if sending[userId] then
		return false, MESSAGES.Busy
	end
	sending[userId] = true
	local filtered = filter(clean, userId)
	sending[userId] = nil
	local shown = if filtered ~= nil then AdminAnnounceService.Clean(filtered) else nil
	if shown == nil or not lengthOk(shown :: string) then
		counts.FilterFailed += 1
		return false, MESSAGES.FilterFailed
	end
	lastSentAt[userId] = os.clock()
	local message = {
		V = AdminAnnounce.Version,
		Kind = "Announce",
		Nonce = AdminAbuseService.NewNonce(),
		Text = shown,
		Seconds = duration :: number,
		SentAt = now(),
		By = userId,
		ByName = admin.Name,
		Job = AdminAbuseService.JobId(),
	}
	show(message, "ce serveur")
	if here == true then -- L-856 : THIS SERVER (AdminService ne le passe qu'interrupteur AdminPanelV5 allumé) : rien n'est publié
		return true, string.format(MESSAGES.SentLocal, Admin.PanelV5.Messages.ScopeHere)
	end
	local ok, err = AdminAbuseService.Publish(AdminAnnounce.Topic, message)
	if not ok then
		log(`envoi raté : {err}`)
		return true, string.format(MESSAGES.SentLocal, tostring(err))
	end
	counts.Sent += 1
	return true, string.format(if shown ~= clean then MESSAGES.SentFiltered else MESSAGES.Sent, message.Seconds)
end

------------------------------------------------------------------------------
-- Tours et démarrage
------------------------------------------------------------------------------

function AdminAnnounceService.Step()
	local on = AdminAnnounceService.IsOn()
	for _, player in Players:GetPlayers() do
		local want: boolean? = if on and AdminAbuseService.IsListed(player.UserId) then true else nil
		if player:GetAttribute(AdminAnnounce.OnAttribute) ~= want then
			player:SetAttribute(AdminAnnounce.OnAttribute, want)
		end
	end
	local t = now()
	for nonce, forgetAt in seen do
		if t > forgetAt then
			seen[nonce] = nil
		end
	end
end

function AdminAnnounceService.GetState(): { Last: Shown?, Counts: { [string]: number } }
	local current = last
	return { Last = if current then table.clone(current) else nil, Counts = table.clone(counts) }
end

-- Audit 13/12 (Features.AnnounceResubscribe / AnnounceResubscribeDev) : abonnement raté au démarrage = relancé toutes les
-- RESUBSCRIBE_SECONDS s jusqu'à ce qu'il passe (avant : plus aucune annonce reçue jusqu'à la fermeture du serveur).
local RESUBSCRIBE_SECONDS = 60
local function resubscribeOn(): boolean
	local features = Features :: any
	return features.AnnounceResubscribe == true or (features.AnnounceResubscribeDev == true and AdminAbuseService.IsDev())
end

function AdminAnnounceService.Connect()
	local function subscribe(): boolean
		local ok, err = AdminAbuseService.Subscribe(AdminAnnounce.Topic, function(data: any)
			AdminAnnounceService.Receive(data)
		end)
		if not ok then
			log(`abonnement à {AdminAnnounce.Topic} raté : {err} (annonces des autres serveurs pas reçues)`)
		end
		return ok
	end
	if subscribe() or not resubscribeOn() then
		return
	end
	task.spawn(function()
		repeat
			task.wait(RESUBSCRIBE_SECONDS)
		until subscribe()
		log(`abonnement à {AdminAnnounce.Topic} rétabli`)
	end)
end

function AdminAnnounceService.Start()
	if loopStarted then
		return
	end
	loopStarted = true
	AdminAnnounceService.Connect()
	while true do
		local ok, err = pcall(AdminAnnounceService.Step :: any) -- :: any : l ancien solveur croit que pcall ne renvoie qu une valeur
		if not ok then
			warn(`[AdminAnnounceService] tour : {err}`)
		end
		task.wait(1)
	end
end

return AdminAnnounceService
