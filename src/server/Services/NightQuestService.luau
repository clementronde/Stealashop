--!strict
-- NightQuestService (L-1043, L-1024 point 1 ; Features.NightQuests / …Dev, lu à l'Init) : la nuit, l'alarme d'une boutique tombe en
-- panne ; son propriétaire tient jusqu'à l'aube sans se faire voler, il gagne une nuit. Réglages, textes, paliers et attributs :
-- Config/NightQuests.
--
-- Actif seulement rue ouverte la nuit (attribut NightStreetOpen), et jamais en serveur privé payant (PrivateServerOwnerId ≠ 0,
-- comme WeeklyLeaderboardService) : ni panne, ni nuit comptée. Inactif : rien n'est branché, posé ni écrit.
--
-- À la tombée de la nuit (NightCycleService.OnPhaseChanged) : au moins MinPlayers joueurs présents ; une boutique, deux dès
-- SecondAlarmPlayers. Celui qui attend depuis le plus longtemps (son arrivée, ou sa dernière panne) d'abord. Jamais : Refusal.
-- En panne : attribut AlarmBroken de la parcelle ; SkillTreeService arrête le verrou gratuit et le refuse jusqu'à l'aube ; ce qui
-- est acheté (verrou, bouclier) et toutes les autres défenses marchent.
-- Perdue : un voleur met en sûreté (PvPService.OnTheftEnded, « Stolen ») un objet pris DANS cette boutique pendant cette nuit. Un
-- objet déjà parti avant la nuit ne compte pas, même ramassé au sol par un autre pendant la nuit ; un objet repris en route non plus.
-- Un vol encore en route à l'aube ne compte pas : la nuit se juge à l'aube.
-- Ne compte pas, ni gagnée ni perdue : le propriétaire est parti ; moins de MinPlayers joueurs à l'aube ; nuit lancée ou écourtée
-- par NightCycleService.SkipTo ailleurs qu'au DEV ou dans une place d'essai de Studio.
-- Gagnée : NightsWon du profil + 1, sauvegarde demandée tout de suite. Rien d'autre n'est écrit : les récompenses s'en déduisent.
--
-- API :
--   NightQuestService.IsActive() -> boolean
--   NightQuestService.Refusal(player) -> string?      pourquoi sa boutique ne peut pas être choisie ce soir ; nil : elle peut
--   NightQuestService.Test(player, action) -> (boolean, string)
--       Essais, au DEV et en Studio seulement (BaseShieldService.TestAllowed), l'appelant a vérifié que `player` est admin.
--       « break » : l'alarme de sa boutique tombe en panne maintenant (la nuit tombe s'il fait jour), sans aucune règle de choix,
--       et cette nuit compte même seul ; « dawn » : l'aube maintenant, avec le vrai verdict.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Announce = require(Shared.Announce)
local NightQuests = require(Shared.Config.NightQuests)
local Titles = require(Shared.Config.Titles)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)

local BaseShieldService = require(script.Parent.BaseShieldService)
local DataService = require(script.Parent.DataService)
local DisplayService = require(script.Parent.DisplayService)
local NightCycleService = require(script.Parent.NightCycleService)
local PlayerTitleService = require(script.Parent.PlayerTitleService)
local PlotService = require(script.Parent.PlotService)
local PvPService = require(script.Parent.PvPService)
local SkillTreeService = require(script.Parent.SkillTreeService)
local TutorialService = require(script.Parent.TutorialService)

local MESSAGES = NightQuests.Messages
local OPEN_ATTRIBUTE = "NightStreetOpen" -- NightCycleService

-- Une boutique en panne, cette nuit.
type Night = {
	Plot: Model,
	Taken: { [string]: boolean }, -- uid des objets pris dans la boutique depuis la tombée de la nuit
	Carried: { [Player]: string }, -- uid que porte chaque voleur
	Lost: boolean,
	Test: boolean, -- panne demandée par Test : compte même à moins de MinPlayers
}

local NightQuestService = {}
NightQuestService.Priority = 140 -- après NightCycleService (120 : attribut NightStreetOpen) et BaseShieldService (130)

local active = false
local nights: { [Player]: Night } = {}
local chosenLastNight: { [number]: boolean } = {} -- par UserId : partir et revenir ne l'efface pas
local chosenTonight: { [number]: boolean } = {}
local waitingSince: { [Player]: number } = {} -- os.clock() de l'arrivée, puis de la dernière panne
local anchors: { [Player]: { Position: Vector3, At: number } } = {} -- dernier vrai déplacement

local function notify(player: Player, message: string)
	Net.Server.Notify:Fire(player, message, "Info")
end

-- Annonce pour `player` seul.
local function announceTo(player: Player, message: string, detail: string)
	local others = Players:GetPlayers()
	local index = table.find(others, player)
	if index then
		table.remove(others, index)
	end
	Announce.send(message, detail, nil, nil, others)
end

local function publish(player: Player)
	local data: any = DataService.Get(player)
	if data then
		player:SetAttribute(NightQuests.WonAttribute, NightQuests.Won(data.NightsWon))
	end
end

-- Qui peut être choisi --------------------------------------------------------------------------------------------------

local function isAfk(player: Player): boolean
	local anchor = anchors[player]
	return anchor ~= nil and os.clock() - anchor.At >= NightQuests.AfkSeconds
end

local function watchMoves()
	local now = os.clock()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if root and root:IsA("BasePart") then
			local anchor = anchors[player]
			if anchor == nil or (root.Position - anchor.Position).Magnitude >= NightQuests.AfkStuds then
				anchors[player] = { Position = root.Position, At = now }
			end
		end
	end
end

function NightQuestService.Refusal(player: Player): string?
	local plot = PlotService.GetPlot(player)
	if plot == nil or DataService.Get(player) == nil or DisplayService.IsHidden(player) then
		return "Loading"
	elseif TutorialService.IsActive(player) then
		return "Tutorial"
	elseif NightCycleService.IsShielded(player) or PvPService.IsBeginnerProtected(player) then
		return "Beginner"
	elseif isAfk(player) then
		return "Afk"
	elseif BaseShieldService.IsShielded(player) then
		return "Shield"
	elseif SkillTreeService.HasPaidLock(plot) then
		return "PaidLock"
	elseif next(DisplayService.GetExposed(player)) == nil then
		return "Empty"
	elseif chosenLastNight[player.UserId] then
		return "LastNight"
	end
	return nil
end

-- La nuit ------------------------------------------------------------------------------------------------------------------

local function breakAlarm(player: Player, test: boolean): boolean
	local plot = PlotService.GetPlot(player)
	if plot == nil then
		return false
	end
	nights[player] = { Plot = plot, Taken = {}, Carried = {}, Lost = false, Test = test }
	chosenTonight[player.UserId] = true
	waitingSince[player] = os.clock()
	plot:SetAttribute(NightQuests.PlotAttribute, true)
	SkillTreeService.StopFreeLock(plot)
	player:SetAttribute(NightQuests.StateAttribute, "Holding")
	print(`[NightQuestService] alarme de {player.Name} en panne{if test then " (essai)" else ""}`)
	announceTo(player, MESSAGES.YourAlarm, MESSAGES.YourAlarmDetail)
	Announce.send(string.format(MESSAGES.Broken, player.DisplayName), MESSAGES.BrokenDetail, nil, nil, { player })
	return true
end

-- Fin de la panne de `player`, sans verdict.
local function close(player: Player)
	local night = nights[player]
	if night then
		nights[player] = nil
		night.Plot:SetAttribute(NightQuests.PlotAttribute, nil)
		player:SetAttribute(NightQuests.StateAttribute, nil)
	end
end

local function nightfall()
	chosenLastNight, chosenTonight = chosenTonight, {}
	local players = Players:GetPlayers()
	if #players < NightQuests.MinPlayers then
		return
	end
	local waiting: { Player } = {}
	for _, player in players do
		local refusal = NightQuestService.Refusal(player)
		if refusal then
			print(`[NightQuestService] {player.Name} pas choisi : {refusal}`)
		else
			table.insert(waiting, player)
		end
	end
	table.sort(waiting, function(a: Player, b: Player): boolean
		local sinceA, sinceB = waitingSince[a] or math.huge, waitingSince[b] or math.huge
		return if sinceA ~= sinceB then sinceA < sinceB else a.UserId < b.UserId
	end)
	for index = 1, math.min(#waiting, if #players >= NightQuests.SecondAlarmPlayers then 2 else 1) do
		breakAlarm(waiting[index], false)
	end
end

local function win(player: Player)
	local data: any = DataService.Get(player)
	if data == nil then
		return
	end
	local won = NightQuests.Won(data.NightsWon) + 1
	data.NightsWon = won
	publish(player)
	PlayerTitleService.Republish(player)
	local tier = NightQuests.TierAt(won)
	if tier and tier.Kind == "Title" and Titles.Sanitize(data.Title) == "" then
		PlayerTitleService.Equip(player, NightQuests.Title.Id) -- montré tout de suite à qui n'en montre aucun
	end
	DataService.Save(player)
	print(`[NightQuestService] {player.Name} a tenu la nuit : {won} nuit(s) gagnée(s)`)
	announceTo(player, MESSAGES.YouHeld, if tier then string.format(MESSAGES.Unlocked, tier.Name) else string.format(MESSAGES.YouHeldDetail, won))
	Announce.send(string.format(MESSAGES.Held, player.DisplayName), MESSAGES.HeldDetail, nil, nil, { player })
end

local function dawn()
	local forced = NightCycleService.WasNightForced() and not BaseShieldService.TestAllowed()
	local present = #Players:GetPlayers()
	for player, night in table.clone(nights) do
		close(player)
		if night.Lost then
			continue -- dit au moment du vol
		elseif forced then
			notify(player, MESSAGES.Forced)
		elseif present < NightQuests.MinPlayers and not night.Test then
			notify(player, MESSAGES.TooFew)
		else
			win(player)
		end
	end
end

local function onTheftStarted(thief: Player, victim: Player)
	local night = nights[victim]
	local theft = if night then PvPService.GetTheft(thief) else nil
	if night == nil or theft == nil then
		return
	end
	night.Carried[thief] = theft.ItemUid
	-- Ramassé au sol dehors : l'objet était déjà parti, il ne compte que s'il a été pris dedans cette nuit.
	if PvPService.IsInside(thief, night.Plot) then
		night.Taken[theft.ItemUid] = true
	end
end

local function onTheftEnded(thief: Player, victim: Player, _itemId: string, result: string)
	local night = nights[victim]
	local uid = if night then night.Carried[thief] else nil
	if night == nil or uid == nil then
		return
	end
	night.Carried[thief] = nil
	if result == "Stolen" and night.Taken[uid] and not night.Lost then
		night.Lost = true
		victim:SetAttribute(NightQuests.StateAttribute, "Lost")
		print(`[NightQuestService] {victim.Name} a perdu sa nuit ({uid} volé par {thief.Name})`)
		announceTo(victim, MESSAGES.YouLost, MESSAGES.YouLostDetail)
	end
end

-- Essais --------------------------------------------------------------------------------------------------------------------

function NightQuestService.IsActive(): boolean
	return active
end

function NightQuestService.Test(player: Player, action: string): (boolean, string)
	if not BaseShieldService.TestAllowed() then
		return false, "DEV or Studio only."
	elseif not active then
		return false, "Night quests are off on this server."
	elseif action == "dawn" then
		if not NightCycleService.IsNight() then
			return false, "It's not night."
		end
		return NightCycleService.SkipTo("Day"), "Dawn!"
	elseif action ~= "break" then
		return false, "Use break or dawn."
	end
	if not NightCycleService.IsNight() then
		NightCycleService.SkipTo("Night")
	end
	local night = nights[player]
	if night and not night.Lost then
		night.Test = true
	elseif not breakAlarm(player, true) then
		return false, "You have no shop."
	end
	return true, "Your alarm is broken until dawn."
end

-- Démarrage -----------------------------------------------------------------------------------------------------------------

local function privateServer(): boolean
	local ok, owner = pcall(function(): any
		return (game :: any).PrivateServerOwnerId
	end)
	return ok and type(owner) == "number" and owner ~= 0
end

function NightQuestService.Init()
	active = LiveFeatures.On("NightQuests") and Workspace:GetAttribute(OPEN_ATTRIBUTE) == true and not privateServer()
	if not active then
		return
	end
	Workspace:SetAttribute(NightQuests.ServerAttribute, true)
	NightCycleService.OnPhaseChanged(function(phase, previous)
		if previous == "Night" then
			dawn()
		end
		if phase == "Night" then
			nightfall()
		end
	end)
	PvPService.OnTheftStarted(onTheftStarted)
	PvPService.OnTheftEnded(onTheftEnded)
	PlotService.OnPlotReleased(close)
	DataService.OnProfileLoaded(publish)
	local function arrived(player: Player)
		waitingSince[player] = waitingSince[player] or os.clock()
	end
	Players.PlayerAdded:Connect(arrived)
	for _, player in Players:GetPlayers() do
		arrived(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		close(player)
		waitingSince[player] = nil
		anchors[player] = nil
	end)
end

function NightQuestService.Start()
	while active do
		watchMoves()
		task.wait(NightQuests.AfkInterval)
	end
end

return NightQuestService
