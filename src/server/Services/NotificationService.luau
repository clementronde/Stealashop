--!strict
-- NotificationService (MAJ 7, vague GC6, a410) : notifications Roblox hors du jeu (Experience Notifications).
-- Réglages, textes à créer dans le Creator Hub et limites de Roblox : Config/Notifications. Client (consentement,
-- fenêtre au premier plan) : NotificationController. Coupé par Features.ExperienceNotifications.
--
-- Trois moments (V0, Cantin 23/11) ; un moment dont MessageId est vide est coupé :
--   - OfflineFull : au départ du joueur, si sa boutique rapporte (Offline.Income du profil > 0), planifié à
--     départ + Offline.MaxHours h (gains hors ligne au plafond) ; {amount} = ce qui attendra (Format.money) ;
--   - SaturdayEvent : au départ, planifié LeadSeconds avant le prochain rendez-vous de LiveEvents.Weekly ;
--     {event} = nom du format (« ADMIN ABUSE ») ;
--   - ShopStolen : tout de suite, quand un objet est volé dans la boutique d'un joueur dont la fenêtre du jeu n'est
--     pas au premier plan (remote ReportFocus du client), au plus une fois par StolenCooldown s ; {item} = son nom.
-- Cantin 22/12 (L-977 points 4 et 5) :
--   - GiftUnlocked, DailyReady (Features.ReturnNotifications) : au départ, l'objet offert à la fin du tuto encore verrouillé :
--     à son UnlockAt ; tuto fini : le cadeau du jour suivant (RewardService.NextGiftText). Roblox ne livre qu'une notification
--     par jour et par joueur : NotificationService.Plan choisit (objet, puis cadeau du jour, puis gains hors ligne). MessageId
--     vides : ni planifiés ni envoyés, et les autres moments partent exactement comme avant ;
--   - demande d'accord au cadeau de fin de tuto (Features.NotificationAskAtGift) : attribut Notifications.AskAttribute du
--     Player ; NotificationAsked du profil noté quand la fenêtre va être montrée : jamais deux fois. Coupé : ni attribut ni note.
-- Le retour du joueur (PlayerAdded, n'importe quel serveur) retire ses notifications planifiées.
--
-- File partagée (MemoryStoreService, carte triée MapName) : clé « <moment>:<userId> », valeur { u, m, p } (UserId,
-- moment, paramètres), sortKey = heure d'envoi. Chaque serveur relit toutes les PollInterval s les lignes dues ;
-- une ligne est prise par UpdateAsync (champ c = JobId, sortée hors de la plage, expire après ClaimSeconds) :
-- un seul serveur l'envoie. Une erreur de MemoryStore ou de HTTP n'arrête rien : avertissement, notification perdue.
--
-- Sécurité : NotificationPrompted() ne fait que noter la demande de ce joueur ; ReportFocus(focused) ne fait que choisir si
-- le vol d'un objet de ce joueur lui est signalé hors du jeu ; aucune valeur venue du client n'entre dans un envoi. La clé d'API vit dans les secrets du
-- jeu (HttpService:GetSecret), jamais dans le code.
--
-- API (côté serveur) :
--   NotificationService.Send(userId, momentId, parameters) -> boolean   envoi immédiat (Studio : écrit si StudioDryRun)
--   NotificationService.Schedule(userId, momentId, at, parameters) -> boolean   planifié (Unix), remplace le précédent
--   NotificationService.Cancel(userId)                                  retire les moments planifiés du joueur
--   NotificationService.Plan(now, giftAt, offlineAt) -> (dailyAt, offlineAt?)   heures d'envoi le jour du départ (sans effet)

local HttpService = game:GetService("HttpService")
local MemoryStoreService = game:GetService("MemoryStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Features = require(Shared.Config.Features)
local Items = require(Shared.Config.Items)
local LiveEvents = require(Shared.Config.LiveEvents)
local Notifications = require(Shared.Config.Notifications)
local Offline = require(Shared.Config.Offline)
local Format = require(Shared.Format)
local Net = require(Shared.Net.Net)

local DataService = require(script.Parent.DataService)
local PvPService = require(script.Parent.PvPService)

local IS_STUDIO = RunService:IsStudio()
local STOLEN = "Stolen" -- PvPService.TheftResult : objet déposé chez le voleur
local SCHEDULED = { "OfflineFull", "SaturdayEvent" } -- moments planifiés au départ, retirés au retour
local RETURN_MOMENTS = { "GiftUnlocked", "DailyReady" } -- 22/12 : les mêmes, s'ils sont branchés
local DAY = 86400
local MAX_EXPIRATION = 45 * 24 * 3600 -- MemoryStore : 45 jours au plus

type Parameters = { [string]: string }

local NotificationService = {}

local enabled = false
local map: any = nil -- MemoryStoreSortedMap
local secret: any = nil -- Secret, lu une fois
local unfocused: { [Player]: boolean } = {}
local lastStolen: { [number]: number } = {} -- [UserId] = os.clock() du dernier envoi ShopStolen
local warned: { [string]: boolean } = {}

local function log(message: string)
	if IS_STUDIO then
		print(`[NotificationService] {message}`)
	end
end

local function warnOnce(key: string, message: string)
	if not warned[key] then
		warned[key] = true
		warn(`[NotificationService] {message}`)
	end
end

-- Le moment, s'il est branché (MessageId posé) ; en Studio avec StudioDryRun, un moment sans MessageId est
-- quand même joué (écrit dans la sortie) pour pouvoir le tester.
local function momentOf(id: string): Notifications.Moment?
	local moment = Notifications.Moments[id]
	if moment == nil then
		return nil
	end
	if moment.MessageId == "" and not (IS_STUDIO and Notifications.StudioDryRun) then
		return nil
	end
	return moment
end

local function getSecret(): any
	if secret ~= nil then
		return secret
	end
	local ok, result = pcall(function(): any
		return HttpService:GetSecret(Notifications.SecretName)
	end)
	if not ok then
		warnOnce("secret", `secret « {Notifications.SecretName} » introuvable (Creator Hub > Secrets) : rien n'est envoyé ({result})`)
		return nil
	end
	secret = result
	return secret
end

local function send(userId: number, momentId: string, parameters: Parameters): boolean
	local moment = momentOf(momentId)
	if moment == nil or not enabled then
		return false
	end
	if IS_STUDIO and Notifications.StudioDryRun then
		local list: { string } = {}
		for key, value in parameters do
			table.insert(list, `{key}={value}`)
		end
		table.sort(list)
		print(`[NotificationService] (Studio, pas envoyé) {momentId} → {userId} : {table.concat(list, ", ")}`)
		return true
	end
	local key = getSecret()
	if key == nil then
		return false
	end
	local params: { [string]: any } = {}
	for name, value in parameters do
		params[name] = { stringValue = value }
	end
	local body = HttpService:JSONEncode({
		source = { universe = `universes/{game.GameId}` },
		payload = {
			type = "MOMENT",
			messageId = moment.MessageId,
			parameters = params,
			joinExperience = { launchData = `notification:{momentId}` },
			analyticsData = { category = momentId },
		},
	})
	local ok, response = pcall(function(): any
		return HttpService:RequestAsync({
			Url = string.format(Notifications.Url, userId),
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json", ["x-api-key"] = key } :: any,
			Body = body,
		})
	end)
	if not ok then
		warnOnce(`http:{momentId}`, `{momentId} vers {userId} : {response}`)
		return false
	end
	if not response.Success then
		warnOnce(`status:{momentId}:{response.StatusCode}`, `{momentId} vers {userId} : HTTP {response.StatusCode} {string.sub(tostring(response.Body), 1, 200)}`)
		return false
	end
	log(`{momentId} envoyé à {userId}`)
	return true
end

local function keyOf(momentId: string, userId: number): string
	return `{momentId}:{userId}`
end

local function schedule(userId: number, momentId: string, at: number, parameters: Parameters): boolean
	if not enabled or map == nil or momentOf(momentId) == nil then
		return false
	end
	local now = os.time()
	local expiration = math.clamp(math.ceil(at - now) + Notifications.ClaimSeconds * 2, 60, MAX_EXPIRATION)
	local ok, err = pcall(function()
		map:SetAsync(keyOf(momentId, userId), { u = userId, m = momentId, p = parameters }, expiration, math.floor(at))
	end)
	if not ok then
		warnOnce(`set:{momentId}`, `planification de {momentId} : {err}`)
		return false
	end
	log(`{momentId} planifié pour {userId} dans {math.floor(at - now)} s`)
	return true
end

local function switchOn(name: string): boolean
	local module = Shared:FindFirstChild("LiveFeatures")
	local ok, live = pcall(function(): any
		return (require :: any)(module)
	end)
	return ok and type(live) == "table" and live.On(name) == true
end

local function cancel(userId: number)
	if map == nil then
		return
	end
	local list = table.clone(SCHEDULED)
	for _, momentId in RETURN_MOMENTS do
		if momentOf(momentId) ~= nil then -- interrupteur coupé entre-temps : une ligne déjà planifiée est retirée quand même
			table.insert(list, momentId)
		end
	end
	for _, momentId in list do
		local ok, err = pcall(function()
			map:RemoveAsync(keyOf(momentId, userId))
		end)
		if not ok then
			warnOnce("remove", `retrait des notifications de {userId} : {err}`)
		end
	end
end

-- Prend la ligne `key` pour ce serveur ; renvoie sa valeur, ou nil si un autre serveur l'a déjà prise.
local function claim(key: string, now: number): any
	local taken: any = nil
	local ok, err = pcall(function()
		map:UpdateAsync(key, function(old: any, _sortKey: any): (any, any)
			if type(old) ~= "table" or old.c ~= nil then
				return nil, nil
			end
			local copy = table.clone(old)
			copy.c = game.JobId
			taken = copy
			return copy, now + MAX_EXPIRATION
		end, Notifications.ClaimSeconds)
	end)
	if not ok then
		warnOnce("claim", `prise d'une notification : {err}`)
		return nil
	end
	return taken
end

local function poll()
	local now = os.time()
	local ok, entries = pcall(function(): any
		return map:GetRangeAsync(Enum.SortDirection.Ascending, Notifications.PollBatch, nil, { sortKey = now + 1 })
	end)
	if not ok then
		warnOnce("range", `lecture de la file : {entries}`)
		return
	end
	for _, entry in entries :: { any } do
		local value = claim(entry.key, now)
		if value == nil then
			continue
		end
		local userId = tonumber(value.u)
		local parameters = if type(value.p) == "table" then value.p else {}
		if userId ~= nil and type(value.m) == "string" and Players:GetPlayerByUserId(userId) == nil then
			send(userId, value.m, parameters)
		end
	end
end

-- 22/12 : heures d'envoi au départ, une par jour. giftAt : l'objet offert se déverrouille (nil : rien) ; offlineAt : gains hors
-- ligne au plafond (nil : rien). Le cadeau du jour part un jour après la notification d'avant, dans le jour UTC suivant (au-delà,
-- le calendrier reculerait) ; sans place pour les deux, les gains hors ligne cèdent. Sans effet.
local function plan(now: number, giftAt: number?, offlineAt: number?): (number, number?)
	local latest = (now // DAY + 2) * DAY - Notifications.DayMargin
	if giftAt ~= nil then
		return math.min(giftAt + DAY + Notifications.DayGap, latest), nil
	end
	if offlineAt ~= nil then
		local after = offlineAt + DAY + Notifications.DayGap
		if after <= latest then
			return after, offlineAt
		end
	end
	return math.min(now + DAY, latest), nil
end

-- L'objet offert à la fin du tuto (Config/Tutorial.V5.Gift), encore verrouillé : son nom et son heure, sinon nil.
local function lockedGift(data: any, now: number): (string?, number?)
	local gifts = if type(data.Tutorial) == "table" then data.Tutorial.Gifts else nil
	if type(gifts) ~= "table" or gifts.EndGift ~= true or type(data.Items) ~= "table" then
		return nil, nil
	end
	local ok, giftId = pcall(function(): any
		return (require :: any)(Shared.Config:FindFirstChild("Tutorial")).V5.Gift.ItemId
	end)
	local def = if ok and type(giftId) == "string" then Items.ById[giftId] else nil
	if def == nil then
		return nil, nil
	end
	for _, item in data.Items do
		if item.Id == giftId and type(item.UnlockAt) == "number" and item.UnlockAt > now then
			return def.DisplayName, math.ceil(item.UnlockAt)
		end
	end
	return nil, nil
end

-- Le cadeau du jour suivant de ce joueur (RewardService), nil : tuto pas fini ou service absent.
local function nextDailyGift(player: Player): string?
	local ok, text = pcall(function(): any
		return (require :: any)(script.Parent:FindFirstChild("RewardService")).NextGiftText(player)
	end)
	return if ok and type(text) == "string" then text else nil
end

-- Départ du joueur : moments planifiés d'après son profil (encore lisible pendant la libération).
local function onProfileReleasing(player: Player)
	if not enabled then
		return
	end
	local data = DataService.Get(player)
	local userId = player.UserId
	local now = os.time()
	local income = 0
	local offline: any = if data then (data :: any).Offline else nil
	if type(offline) == "table" and type(offline.Income) == "number" and offline.Income == offline.Income then
		income = math.max(0, offline.Income)
	end
	-- a481 : plafond du joueur (nœuds OfflineTime de son arbre, Config/Offline.CapHours), 4 h sans eux.
	local seconds = Offline.CapHours(if data then (data :: any).SkillTree else nil) * 3600
	local amount = income * seconds * Offline.Rate
	local nextEvent = LiveEvents.NextWeeklyStart(now)
	local eventName: string? = nil
	local rule = LiveEvents.Weekly[1]
	local format = if rule then LiveEvents.ById[rule.Event] else nil
	if format then
		eventName = format.DisplayName
	end
	local offlineAt: number? = if amount >= 1 then now + seconds else nil
	local giftName: string?, giftAt: number? = nil, nil
	local daily: string?, dailyAt: number? = nil, nil
	if data and switchOn("ReturnNotifications") then
		if momentOf("GiftUnlocked") ~= nil then
			giftName, giftAt = lockedGift(data, now)
		end
		if momentOf("DailyReady") ~= nil then
			daily = nextDailyGift(player)
		end
		if daily ~= nil then
			dailyAt, offlineAt = plan(now, giftAt, offlineAt)
		elseif giftAt ~= nil then
			offlineAt = nil -- la notification du jour est prise par l'objet
		end
	end
	task.spawn(function()
		if giftName ~= nil and giftAt ~= nil then
			schedule(userId, "GiftUnlocked", giftAt, { item = giftName })
		end
		if daily ~= nil and dailyAt ~= nil then
			schedule(userId, "DailyReady", dailyAt, { gift = daily })
		end
		if offlineAt ~= nil then
			schedule(userId, "OfflineFull", offlineAt, { amount = Format.money(amount) })
		end
		if nextEvent ~= nil and eventName ~= nil and nextEvent - Notifications.LeadSeconds > now then
			schedule(userId, "SaturdayEvent", nextEvent - Notifications.LeadSeconds, { event = eventName })
		end
	end)
end

local function onTheftEnded(_thief: Player, victim: Player, itemId: string, result: string, _reason: string)
	if not enabled or result ~= STOLEN or not unfocused[victim] then
		return
	end
	local userId = victim.UserId
	local last = lastStolen[userId]
	if last ~= nil and os.clock() - last < Notifications.StolenCooldown then
		return
	end
	local item = Items.ById[itemId]
	if item == nil or momentOf("ShopStolen") == nil then
		return
	end
	lastStolen[userId] = os.clock()
	task.spawn(send, userId, "ShopStolen", { item = item.DisplayName })
end

local function onReportFocus(player: Player, focused: boolean)
	if type(focused) ~= "boolean" then
		return
	end
	if focused then
		unfocused[player] = nil
	else
		unfocused[player] = true
	end
end

-- Studio : workspace:SetAttribute(TestAttribute, "<moment> <joueur>") envoie le moment tout de suite.
local function onTestAttribute()
	local text = Workspace:GetAttribute(Notifications.TestAttribute)
	if type(text) ~= "string" or text == "" then
		return
	end
	local momentId, who = string.match(text, "^(%S+)%s+(%S+)$")
	local target: Player? = nil
	for _, player in Players:GetPlayers() do
		if player.Name == who or tostring(player.UserId) == who then
			target = player
		end
	end
	if momentId == nil or target == nil then
		warn(`[NotificationService] {Notifications.TestAttribute} = « {text} » : « <moment> <joueur> » attendu`)
		return
	end
	local parameters: Parameters = { amount = "$1.2M", event = "ADMIN ABUSE", item = "Soda Can", gift = "Zone 3 item" }
	send((target :: Player).UserId, momentId, parameters)
end

-- 22/12 (Features.NotificationAskAtGift) : quand demander l'accord. Tuto pas fini : AskSoon (le client réserve son tour) ; tuto fini
-- et refermé (attribut TutorialStep à 0 ou absent, cadeau de fin donné) : AskNow ; tuto déjà fini à l'arrivée : AskNow après
-- AskReturning s. Un contrôle par seconde, arrêté dès que la demande est due. NotificationAsked est noté juste avant que le client
-- montre la fenêtre (remote NotificationPrompted) : parti avant, ou fenêtre refusée d'avance par Roblox, redemandé à la séance suivante.
local function askLoop(player: Player)
	local data: any = DataService.Get(player)
	if data == nil or data.NotificationAsked ~= nil or not switchOn("NotificationAskAtGift") then
		return
	end
	local function done(): boolean
		local step = player:GetAttribute("TutorialStep")
		return type(data.Tutorial) == "table" and data.Tutorial.Done == true and (step == nil or step == 0)
	end
	if done() then
		task.wait(Notifications.AskReturning)
	else
		player:SetAttribute(Notifications.AskAttribute, Notifications.AskSoon)
	end
	while player.Parent ~= nil and DataService.Get(player) == data do
		if done() then
			player:SetAttribute(Notifications.AskAttribute, Notifications.AskNow)
			return
		end
		task.wait(1)
	end
end

local function onPrompted(player: Player)
	local data: any = DataService.Get(player)
	if data ~= nil and data.NotificationAsked == nil and player:GetAttribute(Notifications.AskAttribute) == Notifications.AskNow then
		data.NotificationAsked = os.time()
	end
end

------------------------------------------------------------------------------
-- API
------------------------------------------------------------------------------

NotificationService.Plan = plan

function NotificationService.Send(userId: number, momentId: string, parameters: Parameters): boolean
	return send(userId, momentId, parameters)
end

function NotificationService.Schedule(userId: number, momentId: string, at: number, parameters: Parameters): boolean
	return schedule(userId, momentId, at, parameters)
end

function NotificationService.Cancel(userId: number)
	cancel(userId)
end

function NotificationService.Init()
	enabled = Features.ExperienceNotifications == true
	Net.Server.ReportFocus:Connect(onReportFocus)
	if not enabled then
		print("[NotificationService] Features.ExperienceNotifications = false : aucune notification")
		return
	end
	local ok, result = pcall(function(): any
		return MemoryStoreService:GetSortedMap(Notifications.MapName)
	end)
	if ok then
		map = result
	else
		warn(`[NotificationService] MemoryStore indisponible ({result}) : seuls les envois immédiats partent`)
	end
	DataService.OnProfileReleasing(onProfileReleasing)
	pcall(function() -- faux Net d'un banc
		(Net.Server :: any).NotificationPrompted:Connect(onPrompted)
	end)
	pcall(DataService.OnProfileLoaded :: any, function(player: Player) -- pcall : faux DataService d'un banc
		task.spawn(askLoop, player)
	end)
	PvPService.OnTheftEnded(onTheftEnded)
	Players.PlayerAdded:Connect(function(player: Player)
		local userId = player.UserId
		task.spawn(cancel, userId)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		unfocused[player] = nil
	end)
	if IS_STUDIO then
		Workspace:GetAttributeChangedSignal(Notifications.TestAttribute):Connect(onTestAttribute)
	end
end

function NotificationService.Start()
	if not enabled or map == nil then
		return
	end
	for _, player in Players:GetPlayers() do
		task.spawn(cancel, player.UserId)
	end
	task.spawn(function()
		while true do
			task.wait(Notifications.PollInterval)
			local ok, err = pcall(poll :: any) -- :: any : sans lui, l'ancien solveur croit que pcall ne renvoie qu'une valeur
			if not ok then
				warnOnce("poll", `relecture de la file : {err}`)
			end
		end
	end)
end

return NotificationService
