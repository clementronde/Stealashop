--!strict
-- AdminAbuseService (Clément, validé par Cantin, 11/12, jeu public) : l'admin abuse, des boosts choisis par un admin dans
-- l'onglet ADMIN ABUSE du panneau (commande AdminAbuse d'AdminService), joués sur TOUS les serveurs du jeu à la fois.
-- Boosts, bornes, textes : Config/AdminAbuse. Derrière Features.AdminAbuse (partout) / AdminAbuseDev (jeu DEV, TEST,
-- LAB : Config/ProductIds.IsDev), lus à chaque appel (LiveFeatures : se rallume sans republier).
--
-- Qui : un admin de Config/Admin.UserIds (IRONIX01, charmentvideo) ; en Studio, tout le monde (Admin.StudioEveryone).
-- Un admin par le seul rang du groupe n'y a pas droit (les autres serveurs ne peuvent pas relire son rang).
--
-- 12/12 (Cantin : « hyper libre sur tout ») : plusieurs boosts en même temps, un par boost de Config (donc par effet).
-- Lancement (Command) : boost connu, N tapé (AdminAbuse.ParseFactor, arrondi au centième, AdminAbuse.FactorOk : de
-- MinFactor à MaxFactor, ≠ 1), durée tapée (AdminAbuse.ParseMinutes, de MinMinutes à MaxMinutes). Le même boost relancé
-- remplace celui en cours (facteur et fin ; V0 : jamais multiplié à lui-même) ; deux boosts différents jouent ensemble.
-- Le message { V, Kind = "Start", Nonce, Boost, Factor, StartsAt, EndsAt, By, ByName, Job } (heures du serveur,
-- Workspace:GetServerTimeNow, la même sur tous les serveurs) est :
--   1. appliqué tout de suite sur ce serveur ;
--   2. écrit dans le MemoryStore (SortedMap AdminAbuse.StoreName, clé StoreKeyPrefix .. Id du boost, expiration = fin +
--      StoreMargin) : un serveur qui démarre pendant les boosts lit toutes les clés (Connect) et les rejoint pour le
--      temps qui reste ; chaque serveur les relit toutes les PollSeconds s (un message perdu est rattrapé) ;
--   3. publié sur le sujet AdminAbuse.Topic (MessagingService) : les autres serveurs l'appliquent dans la seconde.
-- Arrêt : STOP ALL (StopId) = { Kind = "Stop", At } (clé StopAllKey), il arrête partout les boosts commencés avant At ;
-- arrêt d'un seul (StopOneId, Id du boost en text2) = { Kind = "Stop", Boost, At } (clé du boost). Un Start plus ancien
-- que le dernier arrêt qui le vise est ignoré (messages dans le désordre : l'ordre d'arrivée ne change rien).
-- Chaque message reçu (MessagingService ou MemoryStore) est revalidé (Validate) : version (1 ou 2 : un message du format
-- du 11/12 est compris, son Stop arrête tout ; un boost retiré, Potions, est refusé sans erreur), expéditeur de
-- Admin.UserIds, boost connu, N et durée dans les bornes, heures finies et pas dans le futur (ClockSkew), boost pas fini ;
-- refusé = une ligne dans la sortie, rien ne change. Fin à l'heure : Step (chaque seconde) retire chaque boost à EndsAt.
--
-- Effets : EventService.SetOverlay (facteurs de AdminAbuse.EffectsOf de chaque boost, multipliés à l'événement live en
-- cours). Attributs du Workspace (bannière, panneau : AdminAbuse.ReadActive) : AdminAbuseList (Ids, ordre de lancement),
-- AdminAbuseFactor_<Id>, AdminAbuseEndsAt_<Id>, et AdminAbuseShelfLuck pour le boost Luck (chance de l'ouverture,
-- StoreHeistService.startReveal). Attribut AdminAbuseOn = true sur chaque admin de UserIds quand l'interrupteur est
-- allumé (onglet du panneau). MessagingService ou MemoryStore absents ou en erreur (Studio sans accès aux API, bancs) :
-- une ligne dans la sortie, le boost joue sur ce serveur seul (réponse « THIS server only »).
--
-- L-791 (EVT-001, Features.AdminAbuseThemes / AdminAbuseThemesDev, en plus de l'admin abuse) : admin abuse À THÈME
-- (Config/AdminAbuse.Themes). Commande AdminAbuse, text = ThemePrefix .. Id (« Theme:Cloverfall »), text2 = durée tapée
-- (vide : DefaultMinutes du thème) : chaque boost du thème est lancé comme à la main (format 2), puis le thème lui-même,
-- message { V = 3, Kind = "Theme", Nonce, Theme, StartsAt, EndsAt, By, ByName, Job } (clé ThemeKey du MemoryStore, même
-- sujet). Un seul thème : le plus récent remplace l'autre (les boosts restent indépendants). Arrêt du seul thème : StopOneId
-- avec text2 = ThemeStopId, message { V = 3, Kind = "ThemeStop", At } ; STOP ALL l'arrête aussi. Les formats 1 et 2 restent
-- lus ; le format 3 n'est lu que thèmes allumés. Attributs du Workspace AdminAbuseTheme (Id) et AdminAbuseThemeEndsAt
-- (fin) : le décor (EventThemeController) et la bannière les lisent ; AdminAbuseThemesOn sur chaque admin de UserIds.
-- Jamais ClockTime, ni le mur de nuit, ni les vigiles : le serveur ne pose que ces attributs.
--
-- L-856 (panneau v5, commande AdminAbuseHere d'AdminService, Features.AdminPanelV5 vérifié par l'appelant) : Command(…, here =
-- true) lance le boost ou le thème sur CE serveur seulement : appliqué ici (Active.Local = true), jamais écrit dans le MemoryStore
-- ni publié ; réponse StartedLocal / ThemeStartedLocal (« this server chosen »). Son arrêt seul (StopOneId) reste ici aussi et
-- ne retient aucun arrêt : la version de tous les serveurs du même boost (ou thème) revient ici (relecture du MemoryStore
-- tout de suite) et s'arrête comme avant. STOP ALL arrête tout partout, comme avant. Un message reçu ne porte jamais Local (Validate ne le recopie pas).
--
-- API (serveur, bancs) :
--   AdminAbuseService.IsOn() -> boolean
--   AdminAbuseService.ThemesOn() -> boolean                     L-791
--   AdminAbuseService.Command(admin, text?, value?, text2?) -> (ok, message)   text = Id du boost, StopId ou StopOneId,
--                                                                              value = N, text2 = durée (ou Id à arrêter)
--   AdminAbuseService.Validate(data, now) -> (message?, raison?)
--   AdminAbuseService.Receive(data) -> boolean     message de MessagingService : appliqué ?
--   AdminAbuseService.Poll() -> boolean            relit le MemoryStore : quelque chose appliqué ?
--   AdminAbuseService.Step()                       fin à l'heure, interrupteur coupé, attribut des admins
--   AdminAbuseService.Connect()                    abonnement et première lecture (dans Start)
--   AdminAbuseService.GetState() -> { Active: { Active }, ById, LastStopAt, StoppedAt, Counts }   Active : ordre de lancement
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
	Local: boolean?, -- L-856 : lancé sur ce seul serveur (THIS SERVER), jamais écrit ni publié
}

local IS_STUDIO = RunService:IsStudio()
local MESSAGES = AdminAbuse.Messages

local AdminAbuseService = {}

-- L-791 : thème en cours (un seul).
export type ThemeActive = {
	Nonce: string,
	Theme: string,
	StartsAt: number,
	EndsAt: number,
	By: number,
	ByName: string,
	Local: boolean?, -- L-856 : lancé sur ce seul serveur
}

local boosts: { [string]: Active } = {} -- 12/12 : boosts en cours, par Id de boost
local theme: ThemeActive? = nil -- L-791 : thème en cours
local themeStoppedAt = -math.huge -- L-791 : dernier arrêt du seul thème reçu
local stoppedAt: { [string]: number } = {} -- 12/12 : dernier arrêt reçu de chaque boost seul (StopOneId)
local lastStopAt = -math.huge -- dernier STOP ALL reçu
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

-- L-791 : admin abuse à thème, Features.AdminAbuseThemes (partout) / AdminAbuseThemesDev (jeu DEV, TEST, LAB), lus à
-- chaque appel ; il faut aussi l'admin abuse (IsOn). Coupé : aucun message de format 3 lu, aucun thème, comme avant.
function AdminAbuseService.ThemesOn(): boolean
	if not AdminAbuseService.IsOn() then
		return false
	end
	local features = Features :: any
	if features.AdminAbuseThemes == true then
		return true
	end
	return features.AdminAbuseThemesDev == true and isDev()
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

-- Boosts en cours dans l'ordre de lancement (puis Id, pour un ordre stable).
local function ordered(): { Active }
	local list: { Active } = {}
	for _, entry in boosts do
		table.insert(list, entry)
	end
	table.sort(list, function(a: Active, b: Active): boolean
		if a.StartsAt ~= b.StartsAt then
			return a.StartsAt < b.StartsAt
		end
		return a.Boost < b.Boost
	end)
	return list
end

-- Effets (EventService) et attributs du Workspace selon les boosts en cours.
local function publishState()
	local list = ordered()
	local effects: { [string]: number } = {}
	local ids: { string } = {}
	for _, entry in list do
		local boost = AdminAbuse.ById[entry.Boost]
		if boost then
			for effect, factor in AdminAbuse.EffectsOf(boost, entry.Factor) do
				effects[effect] = (effects[effect] or 1) * factor
			end
			table.insert(ids, entry.Boost)
		end
	end
	for _, boost in AdminAbuse.Boosts do
		local entry = boosts[boost.Id]
		Workspace:SetAttribute(AdminAbuse.FactorPrefix .. boost.Id, if entry then entry.Factor else nil)
		Workspace:SetAttribute(AdminAbuse.EndsAtPrefix .. boost.Id, if entry then entry.EndsAt else nil)
	end
	Workspace:SetAttribute(AdminAbuse.ListAttribute, if #ids > 0 then table.concat(ids, ",") else nil)
	Workspace:SetAttribute(AdminAbuse.LuckAttribute, effects.ShelfLuck)
	local shownTheme = theme -- L-791 : thème en cours (décor chez les clients, bannière)
	Workspace:SetAttribute(AdminAbuse.ThemeAttribute, if shownTheme then shownTheme.Theme else nil)
	Workspace:SetAttribute(AdminAbuse.ThemeEndsAtAttribute, if shownTheme then shownTheme.EndsAt else nil)
	local service = events()
	if service and type(service.SetOverlay) == "function" then
		local ok, err = pcall(service.SetOverlay, if next(effects) ~= nil then effects else nil)
		if not ok then
			warn(`[AdminAbuseService] EventService.SetOverlay : {err}`)
		end
	end
end

local function untilText(entry: Active): string
	return `jusqu'à {os.date("!%H:%M:%S", math.floor(entry.EndsAt))} UTC`
end

------------------------------------------------------------------------------
-- Messages
------------------------------------------------------------------------------

-- L-791 : message de format 3 (thème), thèmes allumés : { V = 3, Kind = "Theme", Nonce, Theme, StartsAt, EndsAt, By,
-- ByName, Job } ou { V = 3, Kind = "ThemeStop", Nonce, At, By, ByName, Job }. Mêmes règles que les boosts.
local function validateTheme(data: any, t: number): (any, string?)
	local nonce = cleanText(data.Nonce)
	if nonce == nil then
		return nil, "nonce absent"
	end
	local by = finite(data.By)
	if by == nil or by ~= math.floor(by) or not listed(by) then
		return nil, `expéditeur pas admin ({data.By})`
	end
	local name = cleanText(data.ByName) or tostring(by)
	if data.Kind == "ThemeStop" then
		local at = finite(data.At)
		if at == nil or at > t + AdminAbuse.ClockSkew then
			return nil, "heure d'arrêt fausse"
		end
		return { V = data.V, Kind = "ThemeStop", Nonce = nonce, At = at, By = by, ByName = name }, nil
	elseif data.Kind ~= "Theme" then
		return nil, "sorte inconnue"
	end
	local def = if type(data.Theme) == "string" then AdminAbuse.ThemeById[data.Theme] else nil
	if def == nil then
		return nil, "thème inconnu"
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
	return { V = data.V, Kind = "Theme", Nonce = nonce, Theme = def.Id, StartsAt = startsAt, EndsAt = endsAt, By = by, ByName = name }, nil
end

function AdminAbuseService.Validate(data: any, t: number): (any, string?)
	if type(data) ~= "table" then
		return nil, "pas une table"
	end
	if data.V == AdminAbuse.ThemeVersion and AdminAbuseService.ThemesOn() then
		return validateTheme(data, t) -- L-791 ; thèmes coupés : « version inconnue », comme avant
	end
	if type(data.V) ~= "number" or table.find(AdminAbuse.Versions, data.V) == nil then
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
		local target: string? = nil
		if data.V >= 2 and data.Boost ~= nil then -- format 1 : un Stop arrête tout
			local boost = if type(data.Boost) == "string" then AdminAbuse.ById[data.Boost] else nil
			if boost == nil then
				return nil, "boost à arrêter inconnu"
			end
			target = boost.Id
		end
		return { V = data.V, Kind = "Stop", Nonce = nonce, Boost = target, At = at, By = by, ByName = name }, nil
	elseif data.Kind ~= "Start" then
		return nil, "sorte inconnue"
	end
	local boost = if type(data.Boost) == "string" then AdminAbuse.ById[data.Boost] else nil
	if boost == nil then
		return nil, "boost inconnu"
	end
	local factor = finite(data.Factor)
	if factor == nil or not AdminAbuse.FactorOk(factor) then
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
		V = data.V,
		Kind = "Start",
		Nonce = nonce,
		Boost = boost.Id,
		Factor = AdminAbuse.RoundFactor(factor),
		StartsAt = startsAt,
		EndsAt = endsAt,
		By = by,
		ByName = name,
	}, nil
end

-- L-791 : applique un message de thème déjà validé (Theme ou ThemeStop) ; vrai si l'état a changé. Même ordre que les
-- boosts : un thème plus ancien que le dernier STOP ALL ou le dernier arrêt du thème est ignoré ; le plus récent gagne.
local function applyTheme(message: any, source: string): boolean
	if not AdminAbuseService.ThemesOn() then
		return false
	end
	local current = theme
	if message.Kind == "ThemeStop" then
		themeStoppedAt = math.max(themeStoppedAt, message.At)
		if current == nil or current.StartsAt > message.At then
			return false
		end
		theme = nil
		counts.Applied += 1
		publishState()
		log(`fin du thème {current.Theme} : arrêté par {message.ByName} ({source})`)
		return true
	end
	if message.StartsAt <= lastStopAt or message.StartsAt <= themeStoppedAt then
		return false
	end
	if current then
		if current.Nonce == message.Nonce or current.StartsAt > message.StartsAt then
			return false
		end
		if current.StartsAt == message.StartsAt and current.Nonce > message.Nonce then
			return false
		end
	end
	counts.Applied += 1
	theme = {
		Nonce = message.Nonce,
		Theme = message.Theme,
		StartsAt = message.StartsAt,
		EndsAt = message.EndsAt,
		By = message.By,
		ByName = message.ByName,
		Local = if message.Local == true then true else nil,
	}
	publishState()
	local replaced = if current and current.Theme ~= message.Theme then ` (remplace {current.Theme})` else ""
	log(`thème {message.Theme} jusqu'à {os.date("!%H:%M:%S", math.floor(message.EndsAt))} UTC{replaced} : lancé par {message.ByName} ({source})`)
	return true
end

-- Applique un message déjà validé ; vrai si l'état a changé. L'ordre d'arrivée des messages ne change pas le résultat.
local function apply(message: any, source: string): boolean
	if not AdminAbuseService.IsOn() then
		return false
	end
	if message.Kind == "Theme" or message.Kind == "ThemeStop" then
		return applyTheme(message, source) -- L-791
	end
	if message.Kind == "Stop" then
		local target: string? = message.Boost
		if target == nil then
			lastStopAt = math.max(lastStopAt, message.At)
		else
			stoppedAt[target] = math.max(stoppedAt[target] or -math.huge, message.At)
		end
		local removed: { string } = {}
		for id, entry in boosts do
			if (target == nil or target == id) and entry.StartsAt <= message.At then
				boosts[id] = nil
				table.insert(removed, shortOf(id, entry.Factor))
			end
		end
		-- L-791 : STOP ALL arrête aussi le thème (commencé avant lui).
		local stoppedTheme = theme
		if target == nil and stoppedTheme ~= nil and stoppedTheme.StartsAt <= message.At then
			theme = nil
			table.insert(removed, `thème {stoppedTheme.Theme}`)
		end
		if #removed == 0 then
			return false
		end
		counts.Applied += 1
		publishState()
		log(`fin de {table.concat(removed, ", ")} : arrêté par {message.ByName} ({source})`)
		return true
	end
	local id: string = message.Boost
	if message.StartsAt <= lastStopAt or message.StartsAt <= (stoppedAt[id] or -math.huge) then
		return false -- plus ancien que le dernier arrêt qui le vise
	end
	local current = boosts[id]
	if current then
		if current.Nonce == message.Nonce or current.StartsAt > message.StartsAt then
			return false -- déjà en cours, ou plus ancien que celui en cours
		end
		if current.StartsAt == message.StartsAt and current.Nonce > message.Nonce then
			return false -- même seconde : le même gagnant sur tous les serveurs
		end
	end
	counts.Applied += 1
	local entry: Active = {
		Nonce = message.Nonce,
		Boost = id,
		Factor = message.Factor,
		StartsAt = message.StartsAt,
		EndsAt = message.EndsAt,
		By = message.By,
		ByName = message.ByName,
		Local = if message.Local == true then true else nil,
	}
	boosts[id] = entry
	publishState()
	local replaced = if current then ` (remplace {shortOf(id, current.Factor)})` else ""
	log(`{shortOf(id, entry.Factor)} {untilText(entry)}{replaced} : lancé par {message.ByName} ({source})`)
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

local function save(key: string, message: any, seconds: number): (boolean, string?)
	local map, err = sortedMap()
	if map == nil then
		return false, err
	end
	local ok, result = pcall(function()
		map:SetAsync(key, message, math.max(1, math.ceil(seconds)))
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

-- 12/12 : relit toutes les clés du MemoryStore (un Start ou un Stop par boost, le dernier STOP ALL, l'ancienne clé du
-- format 1) et applique chaque message valide ; vrai si quelque chose a changé.
function AdminAbuseService.Poll(): boolean
	if not AdminAbuseService.IsOn() then
		return false
	end
	local map, err = sortedMap()
	if map == nil then
		log(`relecture : {err}`)
		return false
	end
	local ok, items = pcall(function(): any
		return map:GetRangeAsync(Enum.SortDirection.Ascending, AdminAbuse.StoreRange)
	end)
	if not ok then
		log(`relecture : MemoryStore : {items}`)
		return false
	end
	if type(items) ~= "table" then
		return false
	end
	local t = now()
	local changed = false
	for _, item in items do
		local value = if type(item) == "table" then item.value else nil
		local message = if value ~= nil then AdminAbuseService.Validate(value, t) else nil
		if message ~= nil and apply(message, "MemoryStore") then
			changed = true
		end
	end
	return changed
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

-- Écrit (clé `key`) et publie `message` ; texte de la réponse selon ce qui est passé (une des deux voies suffit).
local function send(key: string, message: any, seconds: number): (boolean, string?)
	local saved, saveErr = save(key, message, seconds)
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

-- L-856 (relecture du 14/12) : relit tout de suite le MemoryStore après l'arrêt d'un boost ou d'un thème de ce serveur, pour que
-- la version de tous les serveurs, s'il y en a une, revienne ici sans attendre PollSeconds.
local function pollSoon()
	local ok, err = pcall(AdminAbuseService.Poll)
	if not ok then
		log(`relecture après un arrêt local : {err}`)
	end
end

-- Arrête tous les boosts (target nil) ou le seul `target`, partout. L-856 : un boost lancé sur ce seul serveur (Local) s'arrête
-- ici seulement : rien n'est écrit ni publié, et aucun arrêt n'est retenu (stoppedAt) : la version de tous les serveurs du
-- même boost peut revenir ici, et s'arrêter plus tard, comme avant.
local function stop(admin: Player, target: string?): (boolean, string)
	local single = if target then boosts[target] else nil
	if single ~= nil and single.Local == true then
		boosts[target :: string] = nil
		counts.Applied += 1
		publishState()
		log(`fin de {shortOf(single.Boost, single.Factor)} (ce serveur) : arrêté par {admin.Name}`)
		pollSoon()
		local label = (AdminAbuse.ById[target :: string] :: AdminAbuse.Boost).Label
		return true, string.format(MESSAGES.StoppedOneLocal, label, Admin.PanelV5.Messages.ScopeHere)
	end
	-- Jamais avant le début d'un boost visé (un lancement et un arrêt dans la même milliseconde).
	local at = now()
	for id, entry in boosts do
		if target == nil or target == id then
			at = math.max(at, entry.StartsAt)
		end
	end
	local message = {
		V = AdminAbuse.Version,
		Kind = "Stop",
		Nonce = newNonce(),
		Boost = target,
		At = at,
		By = admin.UserId,
		ByName = admin.Name,
		Job = jobId(),
	}
	apply(message, "ce serveur")
	local key = if target then AdminAbuse.StoreKeyPrefix .. target else AdminAbuse.StopAllKey
	local ok, err = send(key, message, AdminAbuse.MaxMinutes * 60 + AdminAbuse.StoreMargin)
	if target then
		local label = (AdminAbuse.ById[target] :: AdminAbuse.Boost).Label
		return true, if ok then string.format(MESSAGES.StoppedOne, label) else string.format(MESSAGES.StoppedOneLocal, label, tostring(err))
	end
	return true, if ok then MESSAGES.Stopped else string.format(MESSAGES.StoppedLocal, tostring(err))
end

-- Lance (ou remplace) le boost `boost` à `factor` (déjà arrondi, permis) pour `minutes` sur tous les serveurs : appliqué
-- ici, écrit et publié. Renvoie (une des deux voies est passée, raison, boost remplacé). L-856 : here = ce serveur seulement
-- (appliqué ici, ni écrit ni publié ; renvoie faux et la raison « this server chosen »).
local function launchBoost(admin: Player, boost: AdminAbuse.Boost, factor: number, minutes: number, here: boolean?): (boolean, string?, Active?)
	AdminAbuseService.Step() -- un boost fini mais pas encore relevé ne compte pas comme remplacé
	local current = boosts[boost.Id]
	-- Toujours après le dernier arrêt qui le viserait (un arrêt et un lancement dans la même milliseconde).
	local t = math.max(now(), lastStopAt + 0.001, (stoppedAt[boost.Id] or -math.huge) + 0.001, if current then current.StartsAt + 0.001 else -math.huge)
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
		Local = if here == true then true else nil,
	}
	apply(message, "ce serveur")
	if here == true then
		return false, Admin.PanelV5.Messages.ScopeHere, current
	end
	local ok, err = send(AdminAbuse.StoreKeyPrefix .. boost.Id, message, minutes * 60 + AdminAbuse.StoreMargin)
	return ok, err, current
end

-- L-791 : lance le thème `id` pour la durée tapée `text2` (vide : DefaultMinutes du thème) : ses boosts comme à la main
-- (format 2, chacun remplace le même boost en cours), puis le thème lui-même (format 3, clé ThemeKey), qui remplace le
-- thème en cours.
local function startTheme(admin: Player, id: string, text2: string?, here: boolean?): (boolean, string)
	if not AdminAbuseService.ThemesOn() then
		return false, MESSAGES.ThemesOff
	end
	local def = AdminAbuse.ThemeById[id]
	if def == nil then
		return false, MESSAGES.UnknownTheme
	end
	local minutes = if text2 == nil then def.DefaultMinutes else AdminAbuse.ParseMinutes(text2)
	if minutes == nil or minutes < AdminAbuse.MinMinutes or minutes > AdminAbuse.MaxMinutes then
		return false, string.format(MESSAGES.BadMinutes, AdminAbuse.MinutesText(AdminAbuse.MinMinutes), AdminAbuse.MinutesText(AdminAbuse.MaxMinutes))
	end
	local everywhere = true
	local why: string? = nil
	local shorts: { string } = {}
	for _, entry in def.Boosts do
		local boost = AdminAbuse.ById[entry.Boost]
		if boost then
			local factor = AdminAbuse.RoundFactor(entry.Factor)
			local ok, err = launchBoost(admin, boost, factor, minutes, here)
			if not ok then
				everywhere, why = false, err
			end
			table.insert(shorts, shortOf(boost.Id, factor))
		end
	end
	local current = theme
	local t = math.max(now(), lastStopAt + 0.001, themeStoppedAt + 0.001, if current then current.StartsAt + 0.001 else -math.huge)
	local message = {
		V = AdminAbuse.ThemeVersion,
		Kind = "Theme",
		Nonce = newNonce(),
		Theme = def.Id,
		StartsAt = t,
		EndsAt = t + minutes * 60,
		By = admin.UserId,
		ByName = admin.Name,
		Job = jobId(),
		Local = if here == true then true else nil,
	}
	applyTheme(message, "ce serveur")
	if here == true then
		everywhere, why = false, Admin.PanelV5.Messages.ScopeHere -- L-856 : ni écrit ni publié
	else
		local ok, err = send(AdminAbuse.ThemeKey, message, minutes * 60 + AdminAbuse.StoreMargin)
		if not ok then
			everywhere, why = false, err
		end
	end
	local boostsText = if #shorts > 0 then table.concat(shorts, " + ") else "no boost"
	local duration = AdminAbuse.MinutesText(minutes)
	if not everywhere then
		return true, string.format(MESSAGES.ThemeStartedLocal, def.DisplayName, boostsText, duration, tostring(why))
	end
	return true, string.format(MESSAGES.ThemeStarted, def.DisplayName, boostsText, duration)
end

-- L-791 : arrête le seul thème, partout (ses boosts restent jusqu'à leur fin).
local function stopTheme(admin: Player): (boolean, string)
	if not AdminAbuseService.ThemesOn() then
		return false, MESSAGES.ThemesOff
	end
	local current = theme
	if current ~= nil and current.Local == true then -- L-856 : thème de ce seul serveur, arrêté ici seulement, sans arrêt retenu
		theme = nil
		counts.Applied += 1
		publishState()
		log(`fin du thème {current.Theme} (ce serveur) : arrêté par {admin.Name}`)
		pollSoon()
		return true, string.format(MESSAGES.ThemeStoppedLocal, Admin.PanelV5.Messages.ScopeHere)
	end
	local at = math.max(now(), if current then current.StartsAt else -math.huge)
	local message = {
		V = AdminAbuse.ThemeVersion,
		Kind = "ThemeStop",
		Nonce = newNonce(),
		At = at,
		By = admin.UserId,
		ByName = admin.Name,
		Job = jobId(),
	}
	applyTheme(message, "ce serveur")
	local ok, err = send(AdminAbuse.ThemeKey, message, AdminAbuse.MaxMinutes * 60 + AdminAbuse.StoreMargin)
	return true, if ok then MESSAGES.ThemeStopped else string.format(MESSAGES.ThemeStoppedLocal, tostring(err))
end

function AdminAbuseService.Command(admin: Player, text: string?, value: number?, text2: string?, here: boolean?): (boolean, string)
	if not AdminAbuseService.IsOn() then
		return false, MESSAGES.Off
	end
	if not listed(admin.UserId) then
		return false, MESSAGES.NotListed
	end
	if here == true and (text == AdminAbuse.StopId or text == AdminAbuse.StopOneId) then
		return false, MESSAGES.UnknownBoost -- L-856 : THIS SERVER ne fait que lancer (les arrêts passent par AdminAbuse)
	end
	if text == AdminAbuse.StopId then
		return stop(admin, nil)
	end
	-- L-791 : arrêt du seul thème, lancement d'un thème.
	if text == AdminAbuse.StopOneId and text2 == AdminAbuse.ThemeStopId then
		return stopTheme(admin)
	end
	if text ~= nil and string.sub(text, 1, #AdminAbuse.ThemePrefix) == AdminAbuse.ThemePrefix then
		return startTheme(admin, string.sub(text, #AdminAbuse.ThemePrefix + 1), text2, here)
	end
	if text == AdminAbuse.StopOneId then
		local target = if text2 ~= nil then AdminAbuse.ById[text2] else nil
		if target == nil then
			return false, MESSAGES.UnknownBoost
		end
		return stop(admin, target.Id)
	end
	local boost = if text ~= nil then AdminAbuse.ById[text] else nil
	if boost == nil then
		return false, MESSAGES.UnknownBoost
	end
	local raw = finite(value)
	local factor = if raw then AdminAbuse.RoundFactor(raw) else nil
	if factor == nil or raw == nil or not AdminAbuse.FactorOk(raw) then
		return false, string.format(MESSAGES.BadFactor, AdminAbuse.FactorText(AdminAbuse.MinFactor), AdminAbuse.FactorText(AdminAbuse.MaxFactor))
	end
	local minutes = AdminAbuse.ParseMinutes(text2)
	if minutes == nil or minutes < AdminAbuse.MinMinutes or minutes > AdminAbuse.MaxMinutes then
		return false, string.format(MESSAGES.BadMinutes, AdminAbuse.MinutesText(AdminAbuse.MinMinutes), AdminAbuse.MinutesText(AdminAbuse.MaxMinutes))
	end
	local ok, err, current = launchBoost(admin, boost, factor :: number, minutes, here)
	local shown = shortOf(boost.Id, factor :: number)
	local duration = AdminAbuse.MinutesText(minutes)
	if not ok then
		return true, string.format(MESSAGES.StartedLocal, shown, duration, tostring(err))
	end
	if current then
		return true, string.format(MESSAGES.Replaced, shown, duration, shortOf(current.Boost, current.Factor))
	end
	return true, string.format(MESSAGES.Started, shown, duration)
end

------------------------------------------------------------------------------
-- Tours et démarrage
------------------------------------------------------------------------------

function AdminAbuseService.Step()
	local on = AdminAbuseService.IsOn()
	local t = now()
	local ended: { string } = {}
	for id, entry in boosts do
		if not on or t >= entry.EndsAt then
			boosts[id] = nil
			table.insert(ended, shortOf(id, entry.Factor))
		end
	end
	-- L-791 : fin du thème à l'heure, ou thèmes coupés.
	local themes = AdminAbuseService.ThemesOn()
	local current = theme
	if current ~= nil and (not themes or t >= current.EndsAt) then
		theme = nil
		table.insert(ended, `thème {current.Theme}`)
	end
	if #ended > 0 then
		publishState()
		log(`fin de {table.concat(ended, ", ")} : {if on then "temps écoulé" else "interrupteur coupé"}`)
	end
	for _, player in Players:GetPlayers() do
		local want: boolean? = if on and listed(player.UserId) then true else nil
		if player:GetAttribute(AdminAbuse.OnAttribute) ~= want then
			player:SetAttribute(AdminAbuse.OnAttribute, want)
		end
		local wantThemes: boolean? = if themes and want then true else nil -- L-791 : boutons des thèmes du panneau
		if player:GetAttribute(AdminAbuse.ThemesOnAttribute) ~= wantThemes then
			player:SetAttribute(AdminAbuse.ThemesOnAttribute, wantThemes)
		end
	end
end

function AdminAbuseService.GetState(): { Active: { Active }, ById: { [string]: Active }, LastStopAt: number, StoppedAt: { [string]: number }, Counts: { [string]: number }, Theme: ThemeActive?, ThemeStoppedAt: number }
	local list: { Active } = {}
	local byId: { [string]: Active } = {}
	for _, entry in ordered() do
		local copy = table.clone(entry)
		table.insert(list, copy)
		byId[copy.Boost] = copy
	end
	local current = theme
	return {
		Active = list,
		ById = byId,
		LastStopAt = lastStopAt,
		StoppedAt = table.clone(stoppedAt),
		Counts = table.clone(counts),
		Theme = if current then table.clone(current) else nil, -- L-791
		ThemeStoppedAt = themeStoppedAt,
	}
end

-- Abonnement au sujet et première lecture du MemoryStore (des boosts commencés avant le démarrage de ce serveur).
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
