--!strict
-- NightQuestService (L-1043, L-1024 point 1 ; Features.NightQuests / …Dev, lu à l'Init) : la nuit, l'alarme d'une boutique tombe en
-- panne ; à l'aube, si rien de ce qu'on a volé à son propriétaire cette nuit-là ne lui manque, il gagne une nuit. Réglages, textes,
-- récompenses et attributs : Config/NightQuests.
--
-- Actif seulement rue ouverte la nuit (attribut NightStreetOpen), et jamais en serveur privé payant (PrivateServerOwnerId ≠ 0,
-- comme WeeklyLeaderboardService) : ni panne, ni nuit comptée. Inactif : rien n'est branché, posé ni écrit.
--
-- À la tombée de la nuit (NightCycleService.OnPhaseChanged) : au moins MinPlayers joueurs présents ; une boutique, deux dès
-- SecondAlarmPlayers. Celui qui attend depuis le plus longtemps (son arrivée, ou sa dernière panne) d'abord. Jamais : Refusal.
-- En panne : attribut AlarmBroken de la parcelle ; SkillTreeService arrête le verrou gratuit et le refuse jusqu'à l'aube ; ce qui
-- est acheté (verrou, bouclier) et toutes les autres défenses marchent.
-- Perdue : à l'aube, un objet pris DANS cette boutique pendant cette nuit n'a pas été repris : mis en sûreté par un voleur
-- (PvPService.OnTheftEnded, « Stolen »), dans ses bras ou au sol. Repris : revenu en route ; revolé au voleur et rapporté chez soi (même
-- uid dans le profil), même vendu ensuite ; racheté avec Revenge avant l'aube (RevengeService.OnDelivered, pour CE vol). Un objet déjà
-- parti avant la nuit ne compte pas, même ramassé au sol par un autre pendant la nuit. Les nuits déjà gagnées le restent.
-- Ne compte pas, ni gagnée ni perdue : le propriétaire est parti ; il a rangé plus de StashShare du revenu qu'il exposait (attribut
-- « Void », watchStock ; prévenu une fois) ; moins de MinPlayers joueurs à l'aube ; nuit lancée ou écourtée par
-- NightCycleService.SkipTo ailleurs qu'au DEV ou dans une place d'essai de Studio.
-- Gagnée : NightsSurvived du profil + 1, sauvegarde demandée tout de suite. Rien d'autre n'est écrit : les récompenses s'en déduisent.
-- Affichage : les écrans de Clément suivent les attributs (NightQuestController) ; tant qu'un écran n'est pas dans StarterGui, la même
-- chose part par Shared/Announce, jamais les deux.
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
local StarterGui = game:GetService("StarterGui")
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
local RevengeService = require(script.Parent.RevengeService)
local SkillTreeService = require(script.Parent.SkillTreeService)
local TutorialService = require(script.Parent.TutorialService)
local UnboxService = require(script.Parent.UnboxService)

local MESSAGES = NightQuests.Messages
local OPEN_ATTRIBUTE = "NightStreetOpen" -- NightCycleService

type Theft = { ItemId: string, ThiefId: number, At: number } -- At : os.time() du dépôt

-- Une boutique en panne, cette nuit.
type Night = {
	Plot: Model,
	Taken: { [string]: boolean }, -- uid des objets pris dans la boutique depuis la tombée de la nuit
	Carried: { [Player]: string }, -- uid que porte chaque voleur
	Stolen: { [string]: Theft }, -- par uid : pris cette nuit, mis en sûreté par un voleur, pas repris
	Stock: { [string]: number }, -- revenu de chaque objet exposé au moment de la panne, par uid
	StashedFor: number, -- s passées avec trop d'objets rangés
	Warned: boolean,
	Void: boolean, -- trop d'objets rangés, trop longtemps : la nuit ne compte plus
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

local function notify(player: Player, message: string, kind: string)
	Net.Server.Notify:Fire(player, message, kind)
end

-- Écran de Clément posé dans StarterGui : le client le montre, aucune annonce à envoyer.
local function hasScreen(screen: string, moment: string): boolean
	local gui = StarterGui:FindFirstChild(screen)
	return gui ~= nil and gui:FindFirstChild(moment) ~= nil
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
		player:SetAttribute(NightQuests.CountAttribute, NightQuests.Count(data.NightsSurvived))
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

-- Haut de la porte de `plot` : le point que montre le repère des autres joueurs.
local function spotOf(plot: Model): Vector3
	local door = plot:FindFirstChild("PlotDoor")
	if door and door:IsA("Model") then
		local frame, size = door:GetBoundingBox()
		return frame.Position + Vector3.new(0, size.Y / 2, 0)
	end
	return plot:GetPivot().Position
end

local function breakAlarm(player: Player, test: boolean): boolean
	local plot = PlotService.GetPlot(player)
	if plot == nil then
		return false
	end
	local stock: { [string]: number } = {}
	for _, item in DisplayService.GetExposed(player) do
		stock[item.Uid] = item.Income
	end
	nights[player] = { Plot = plot, Taken = {}, Carried = {}, Stolen = {}, Stock = stock, StashedFor = 0, Warned = false, Void = false, Test = test }
	chosenTonight[player.UserId] = true
	waitingSince[player] = os.clock()
	plot:SetAttribute(NightQuests.PlotAttribute, true)
	SkillTreeService.StopFreeLock(plot)
	player:SetAttribute(NightQuests.SpotAttribute, spotOf(plot))
	player:SetAttribute(NightQuests.StateAttribute, "Holding")
	print(`[NightQuestService] alarme de {player.Name} en panne{if test then " (essai)" else ""}`)
	if not hasScreen(NightQuests.Bands, "Broken") then
		announceTo(player, MESSAGES.YourAlarm, MESSAGES.YourAlarmDetail)
	end
	if not hasScreen(NightQuests.Top, "Announce") then
		Announce.send(string.format(MESSAGES.Broken, NightQuests.Possessive(player.DisplayName)), MESSAGES.BrokenDetail, nil, nil, { player })
	end
	return true
end

-- Fin de la panne de `player`, sans verdict.
local function close(player: Player)
	local night = nights[player]
	if night then
		nights[player] = nil
		night.Plot:SetAttribute(NightQuests.PlotAttribute, nil)
		player:SetAttribute(NightQuests.SpotAttribute, nil)
		player:SetAttribute(NightQuests.StateAttribute, nil)
	end
end

-- Le propriétaire a-t-il rangé lui-même plus de StashShare de ce qu'il exposait ? Un objet pris par un voleur cette nuit n'est jamais
-- « rangé », quoi qu'il devienne ; un objet remis en place, ou un autre exposé à sa place, compte.
local function isStashed(player: Player, night: Night): boolean
	local shown: { [string]: boolean } = {}
	local total, kept = 0, 0
	for _, item in DisplayService.GetExposed(player) do
		shown[item.Uid] = true
		if night.Stock[item.Uid] == nil then
			kept += item.Income
		end
	end
	for uid, income in night.Stock do
		total += income
		if shown[uid] or night.Taken[uid] then
			kept += income
		end
	end
	return total - kept > total * NightQuests.StashShare
end

local function watchStock(seconds: number)
	for player, night in nights do
		if night.Void or not isStashed(player, night) then
			continue
		end
		if not night.Warned then
			night.Warned = true
			notify(player, MESSAGES.Stashed, "Warning")
		end
		night.StashedFor += seconds
		if night.StashedFor >= NightQuests.StashSeconds then
			night.Void = true
			player:SetAttribute(NightQuests.StateAttribute, "Void")
			print(`[NightQuestService] {player.Name} a rangé ses objets : sa nuit ne compte plus`)
		end
	end
end

local function nightfall()
	chosenLastNight, chosenTonight = chosenTonight, {}
	local players = Players:GetPlayers()
	for _, player in players do
		player:SetAttribute(NightQuests.StateAttribute, nil) -- verdict de la nuit d'avant
	end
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

-- Un objet pris cette nuit n'est-il pas repris ? Chez un voleur, dans ses bras, ou tombé au sol.
local function isRobbed(player: Player, night: Night): boolean
	for uid in night.Taken do
		if night.Stolen[uid] or DisplayService.IsHeld(player, uid) or UnboxService.IsFloorHeld(player, uid) then
			return true
		end
	end
	return false
end

local function win(player: Player, data: any)
	local count = NightQuests.Count(data.NightsSurvived) + 1
	data.NightsSurvived = count
	publish(player)
	PlayerTitleService.Republish(player)
	local tier = NightQuests.TierAt(count)
	if tier and tier.Kind == "Title" and Titles.Sanitize(data.Title) == "" then
		PlayerTitleService.Equip(player, NightQuests.Title.Id) -- montré tout de suite à qui n'en montre aucun
	end
	DataService.Save(player)
	if tier and tier.Kind == "Weapon" then
		(require(script.Parent.ShopService) :: any).RefreshPlayer(player) -- attribut OwnedTools : l'arme arrive dans l'inventaire
	end
	print(`[NightQuestService] {player.Name} a tenu la nuit : {count} nuit(s) gagnée(s)`)
	if not hasScreen(NightQuests.Bands, "DawnWon") then
		announceTo(player, MESSAGES.YouWon, if tier then string.format(MESSAGES.Unlocked, tier.Name) else `Night {NightQuests.Progress(count)}`)
	end
	Announce.send(string.format(MESSAGES.Survived, player.DisplayName), MESSAGES.SurvivedDetail, nil, nil, { player })
end

local function lose(player: Player, data: any)
	print(`[NightQuestService] {player.Name} a perdu sa nuit`)
	if not hasScreen(NightQuests.Bands, "DawnLost") then
		local count = NightQuests.Count(data.NightsSurvived)
		announceTo(player, MESSAGES.YouLost, if count > 0 then string.format(MESSAGES.Keep, NightQuests.Progress(count)) else "")
	end
end

local function judge(player: Player, night: Night, forced: boolean, present: number)
	local data: any = DataService.Get(player)
	if data == nil or night.Void then
		return
	elseif forced then
		notify(player, MESSAGES.Forced, "Info")
	elseif present < NightQuests.MinPlayers and not night.Test then
		notify(player, MESSAGES.TooFew, "Info")
	elseif isRobbed(player, night) then
		lose(player, data)
		player:SetAttribute(NightQuests.StateAttribute, "Lost")
	else
		win(player, data)
		player:SetAttribute(NightQuests.StateAttribute, "Won") -- en dernier : l'écran lit le nombre de nuits à ce moment
	end
end

local function dawn()
	local forced = NightCycleService.WasNightForced() and not BaseShieldService.TestAllowed()
	local present = #Players:GetPlayers()
	for player, night in table.clone(nights) do
		close(player) -- l'alarme d'abord : une erreur plus bas ne la laisse jamais en panne
		local ok, err = pcall(judge :: any, player, night, forced, present) -- :: any : l'ancien solveur croit que pcall ne renvoie qu'une valeur
		if not ok then
			warn(`[NightQuestService] nuit de {player.Name} : {err}`)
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

local function onTheftEnded(thief: Player, victim: Player, itemId: string, result: string)
	-- Le « voleur » est lui-même en panne : ce qu'il vient de rapporter chez lui est repris, pour de bon.
	local own = nights[thief]
	local data: any = if own then DataService.Get(thief) else nil
	if own and data and result == "Stolen" then
		for uid in own.Stolen do
			if data.Items[uid] ~= nil then
				own.Stolen[uid] = nil
			end
		end
	end
	local night = nights[victim]
	local uid = if night then night.Carried[thief] else nil
	if night == nil or uid == nil then
		return
	end
	night.Carried[thief] = nil
	if result == "Stolen" and night.Taken[uid] then
		night.Stolen[uid] = { ItemId = itemId, ThiefId = thief.UserId, At = os.time() }
	end
end

-- RevengeService : `buyer` vient de recevoir sa copie de l'objet volé par `thiefId` à `stolenAt`. L'heure dit de quel vol il s'agit : la
-- copie d'un vol du jour n'efface pas celui du même objet la nuit (à 1 s près : les deux heures sont lues dans le même dépôt).
local function onRevenge(buyer: Player, itemId: string, thiefId: number, stolenAt: number)
	local night = nights[buyer]
	if night == nil then
		return
	end
	for uid, theft in night.Stolen do
		if theft.ItemId == itemId and theft.ThiefId == thiefId and math.abs(theft.At - stolenAt) <= 1 then
			night.Stolen[uid] = nil
			return
		end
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
	if night then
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
	RevengeService.OnDelivered(onRevenge)
	PlotService.OnPlotReleased(function(player: Player)
		close(player)
	end)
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
		watchStock(task.wait(NightQuests.CheckInterval))
	end
end

return NightQuestService
