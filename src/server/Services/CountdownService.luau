--!strict
-- CountdownService (idée 8 du 22/12 ; Features.CelebrationCountdown / …Dev, lu au démarrage) : le compte à rebours de fête. Valeurs,
-- textes et règles des heures : Config/Countdown. Éteint : rien n'est enveloppé, lu ni écrit.
--
-- Un passage = un décompte jusqu'à une heure (« zéro »). Départ :
--   - un admin lance l'événement « Countdown » au panneau (EventService.Launch, enveloppé ici ; StartEventAll : tous les serveurs) ;
--   - ou l'heure lue à chaud (ConfigService, clé Countdown.ConfigKey) est à moins de Countdown.Seconds s ; un serveur qui démarre
--     pendant le décompte le rejoint, après zéro il ne rejoue rien.
-- Un seul décompte à la fois, et jamais deux zéros à moins de PassageGap s : deux admins qui cliquent n'en font qu'un.
--
-- Place d'événement live : prise si elle est libre (pastille et chrono existants ; STOP du panneau annule le décompte, qui ne repart
-- pas tout seul). Prise par un autre événement : il continue, le décompte passe par les annonces, et la pluie ne vient que s'il a fini avant zéro. Un rendez-vous du
-- planning ouvert pendant le décompte part à zéro et garde la place (pas de pluie).
--
-- À zéro : annonce, salves de feux (remote Fireworks, comme CelebrationService), pluie d'objets de RainSeconds s (EventService,
-- ItemRainService : elle s'arrête la nuit) et le titre Countdown.TitleId aux joueurs présents, une fois, sans argent. Le titre va
-- dans le champ TitlesGranted du profil (Config/Titles, Event : PlayerTitleService le garde au retrait des titres par un admin) ; un
-- profil pas encore chargé à zéro le reçoit dès qu'il l'est, si le joueur est resté. Montré tout de suite à qui n'en montre aucun.
--
-- API (serveur, bancs) :
--   CountdownService.ParseTimes(value) -> { number }   heures lisibles de la clé, triées, sans doublon
--   CountdownService.Refresh()                         relit la clé (yield)
--   CountdownService.GetState() -> { ZeroAt: number?, Live: boolean, Times: { number }, Owed: number }

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Announce = require(Shared.Announce)
local Countdown = require(Shared.Config.Countdown)
local ItemRain = require(Shared.Config.ItemRain)
local LiveEvents = require(Shared.Config.LiveEvents)
local Titles = require(Shared.Config.Titles)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)

local DataService = require(script.Parent.DataService)
local EventService = require(script.Parent.EventService)
local PlayerTitleService = require(script.Parent.PlayerTitleService)

type Run = {
	ZeroAt: number, -- heure du serveur
	Live: boolean, -- tient la place d'événement live
	Said: number, -- plus petit reste (s) déjà annoncé
}

local WHO = "Countdown"
local MESSAGES = Countdown.Messages

local CountdownService = {}

local run: Run? = nil
local zeros: { number } = {} -- passages joués jusqu'à zéro sur ce serveur
local times: { number } = {} -- heures lues à chaud
local stopped: { [number]: boolean } = {} -- heures annulées par un admin : ne repartent pas seules
local owed: { [Player]: boolean } = {} -- présents à zéro, titre pas encore noté
local nextDuration: number? = nil -- durée du lancement en cours (EventService.LaunchDuration)
local launch: (string, string) -> (boolean, string) = EventService.Launch
local started = false
local warned = false

local function now(): number
	return Workspace:GetServerTimeNow()
end

-- Lance un format pour `seconds` s, par le chemin de tous les événements live.
local function launchFor(eventId: string, seconds: number): (boolean, string)
	nextDuration = seconds
	local called, ok, message = pcall(launch :: any, eventId, WHO)
	nextDuration = nil
	if not called then
		warn(`[CountdownService] lancement de {eventId} : {ok}`)
		return false, tostring(ok)
	end
	return ok == true, tostring(message)
end

local function holdsEvent(): boolean
	local current = EventService.GetCurrent()
	return current ~= nil and current.Id == Countdown.EventId
end

-- Heures ------------------------------------------------------------------------------------------------------------

function CountdownService.ParseTimes(value: any): { number }
	local list: { number } = {}
	if type(value) ~= "string" and type(value) ~= "number" then
		return list
	end
	for word in string.gmatch(if type(value) == "number" then string.format("%.0f", value) else value, "[^,;%s]+") do
		local at = if string.match(word, "^%d+$") then tonumber(word) else nil
		if at ~= nil and at > 0 and at < 1e11 and table.find(list, at) == nil then
			table.insert(list, at)
		end
	end
	table.sort(list)
	return list
end

function CountdownService.Refresh()
	local ok, value = pcall(function(): any
		return game:GetService("ConfigService"):GetConfigAsync():GetValue(Countdown.ConfigKey)
	end)
	if not ok then
		if not warned then
			warned = true
			warn(`[CountdownService] ConfigService illisible, heures gardées : {value}`)
		end
		return
	end
	-- Les heures passées partent avant la coupe : une vieille liste ne cache pas les prochaines.
	local t = now()
	local kept: { number } = {}
	for _, at in CountdownService.ParseTimes(value) do
		if at > t and #kept < Countdown.MaxTimes then
			table.insert(kept, at)
		end
	end
	times = kept
end

-- Zéro d'un lancement par un admin : l'heure lue à chaud ou l'heure ronde toute proche, sinon dans Seconds s.
local function targetOf(t: number): number
	for _, at in times do
		if at > t and at - t <= Countdown.SnapWithin then
			return at
		end
	end
	local round = (math.floor(t / Countdown.SnapTo) + 1) * Countdown.SnapTo
	return if round - t <= Countdown.SnapWithin then round else t + Countdown.Seconds
end

-- Départ -------------------------------------------------------------------------------------------------------------

local function sayLeft(seconds: number, hold: number?)
	Announce.send(string.format(MESSAGES.In, Countdown.Party, LiveEvents.FormatTimer(seconds)), MESSAGES.Detail, nil, nil, nil, hold)
end

local function begin(zeroAt: number, who: string): (boolean, string)
	if run ~= nil then
		return false, MESSAGES.Running
	end
	for _, at in zeros do
		if math.abs(at - zeroAt) < Countdown.PassageGap then
			return false, MESSAGES.Done
		end
	end
	local left = zeroAt - now()
	local current: Run = { ZeroAt = zeroAt, Live = false, Said = left }
	run = current
	current.Live = launchFor(Countdown.EventId, left)
	print(`[CountdownService] décompte lancé par {who} : zéro dans {math.round(left)} s{if current.Live then "" else ", place d'événement prise"}`)
	sayLeft(left)
	return true, string.format(if current.Live then MESSAGES.Started else MESSAGES.StartedAlone, Countdown.Party, LiveEvents.FormatTimer(left))
end

-- Titre --------------------------------------------------------------------------------------------------------------

-- Note le titre dans le profil ; false tant que le profil n'est pas chargé.
local function giveTitle(player: Player): boolean
	local data: any = DataService.Get(player)
	if data == nil then
		return false
	end
	local id = Countdown.TitleId
	local list: { any } = if type(data.TitlesGranted) == "table" then table.clone(data.TitlesGranted) else {}
	if table.find(list, id) ~= nil then
		return true -- déjà gagné à un autre passage
	end
	table.insert(list, id)
	data.TitlesGranted = list
	PlayerTitleService.Republish(player)
	if Titles.Sanitize(data.Title) == "" then
		PlayerTitleService.Equip(player, id)
	end
	Net.Server.Notify:Fire(player, string.format(MESSAGES.Title, Titles.ById[id].Label), "Success")
	return true
end

local function payTitles()
	for player in owed do
		local ok, done = pcall(giveTitle :: any, player)
		if not ok then
			warn(`[CountdownService] titre de {player.Name} : {done}`)
		end
		if not ok or done then
			owed[player] = nil
		end
	end
end

-- Zéro ---------------------------------------------------------------------------------------------------------------

local function fireworks()
	for volley = 1, Countdown.Volleys do
		if volley > 1 then
			task.wait(Countdown.VolleyGap)
		end
		Net.Server.Fireworks:FireAll()
	end
end

local function zero(current: Run)
	run = nil -- avant tout le reste : un passage ne se joue qu'une fois
	table.insert(zeros, current.ZeroAt)
	local present = Players:GetPlayers()
	for _, player in present do
		owed[player] = true
	end
	print(`[CountdownService] zéro : {#present} joueur(s) présent(s)`)
	Announce.send(Countdown.Wish)
	task.spawn(fireworks)
	payTitles()
	if holdsEvent() then
		EventService.Stop(WHO) -- EventService ne l'a pas encore relevé
	end
	local ok, why = launchFor(ItemRain.EventId, Countdown.RainSeconds)
	if not ok then
		print(`[CountdownService] pas de pluie d'objets : {why}`)
	end
end

-- Tour ---------------------------------------------------------------------------------------------------------------

local function sayMarks(current: Run, left: number)
	local seconds = math.ceil(left)
	if seconds >= current.Said then
		return
	end
	local said = current.Said
	current.Said = seconds
	if seconds <= Countdown.LastSeconds then
		Net.Server.Notify:FireAll(string.format(MESSAGES.Last, seconds), "Info")
		return
	end
	for _, mark in Countdown.Marks do
		if seconds <= mark and mark < said then
			sayLeft(seconds, Countdown.MarkHold)
			return
		end
	end
end

local function step()
	if next(owed) ~= nil then
		payTitles()
	end
	local t = now()
	local current = run
	if current ~= nil then
		if t >= current.ZeroAt then
			zero(current)
		elseif current.Live and not holdsEvent() then
			run = nil -- STOP d'un admin
			stopped[current.ZeroAt] = true
			print("[CountdownService] décompte annulé")
			Net.Server.Notify:FireAll(MESSAGES.Cancelled, "Info")
		else
			sayMarks(current, current.ZeroAt - t)
		end
		return
	end
	for _, at in times do
		if t < at and at - t <= Countdown.Seconds and not stopped[at] then
			begin(at, "l'heure réglée")
			return
		end
	end
end

function CountdownService.GetState(): { ZeroAt: number?, Live: boolean, Times: { number }, Owed: number }
	local count = 0
	for _ in owed do
		count += 1
	end
	local current = run
	return { ZeroAt = if current then current.ZeroAt else nil, Live = current ~= nil and current.Live, Times = table.clone(times), Owed = count }
end

-- Démarrage ----------------------------------------------------------------------------------------------------------

-- Allumé, avec son format et son titre chargés.
local function isOn(): boolean
	return LiveFeatures.On("CelebrationCountdown") and LiveEvents.ById[Countdown.EventId] ~= nil and Titles.ById[Countdown.TitleId] ~= nil
end

function CountdownService.Init()
	if not isOn() then
		return
	end
	local baseDuration = EventService.LaunchDuration
	EventService.LaunchDuration = function(format: LiveEvents.Format): number
		return nextDuration or baseDuration(format)
	end
	local base = EventService.Launch
	EventService.Launch = function(eventId: string, who: string): (boolean, string)
		if eventId == Countdown.EventId and who ~= WHO then
			return begin(targetOf(now()), who)
		end
		return base(eventId, who)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		owed[player] = nil
	end)
end

function CountdownService.Start()
	if started or not isOn() then
		return
	end
	started = true
	launch = EventService.Launch -- avec toutes les enveloppes (ItemRainService refuse une pluie sans sol libre)
	task.spawn(function()
		while true do
			CountdownService.Refresh()
			task.wait(Countdown.RefreshSeconds)
		end
	end)
	while true do
		local ok, err = pcall(step :: any) -- :: any : l'ancien solveur croit que pcall ne renvoie qu'une valeur
		if not ok then
			warn(`[CountdownService] tour : {err}`)
		end
		task.wait(Countdown.TickInterval)
	end
end

return CountdownService
