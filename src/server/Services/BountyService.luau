--!strict
-- BountyService (idée 3 du 22/12 ; Features.ThiefBounty / ThiefBountyDev, éteints tous les deux ; valeurs : Config/Bounty) :
-- à Bounty.MinThefts vols réels d'affilée, le nom et la prime du voleur sont annoncés à tout le serveur (dès qu'un joueur présent
-- peut encore la toucher ; personne : pas d'annonce, nouvel essai au vol suivant). Celui qui le frappe
-- pendant qu'il porte un objet touche la prime ; chaque vol réussi de plus la fait monter. Serveur seulement, aucun remote neuf.
--
--   Série : celle de StealStreakService, lue par son attribut du Player (interrupteur StealStreak coupé : aucune prime). Elle
--        tombe comme avant (coup, capture, piège, mort, départ), et la prime avec elle.
--   Vol réel : la série moins les vols répétés chez une même victime dans cette série (PvPService.OnTheftEnded).
--   Payée : coup de batte ou d'équipement (BatService.OnHit) de Bounty.HitUsages, objet en main, ni l'un ni l'autre en zone safe,
--        voleur sans protection de débutant (NightCycleService.IsShielded, PvPService.IsBeginnerProtected ; protégé, sa prime ne
--        s'ouvre pas non plus). La prime est retirée avant tout versement : jamais deux fois.
--   Montant : Bounty.*Seconds de revenu du chasseur, versé par Prize/Grant ; bonus temporaires (boosts, événements) toujours exclus,
--        même Features.RewardIncomeNoTemp coupé (minutesFor).
--   Une prime par couple de joueurs et par jour UTC, dans un sens ou dans l'autre, au plus MaxPairsPerDay par joueur : champ
--        facultatif BountyDay des deux profils, écrit au versement seulement. Il suit le joueur d'un serveur à l'autre, même
--        vers un serveur dont l'horloge est encore la veille (minuit UTC). Versement refusé, rien reçu : notes retirées.
-- Coupé : aucun écouteur, rien d'écrit.
--
-- API (serveur) :
--   BountyService.Get(player) -> number?   secondes de revenu de la prime ouverte sur lui, nil sans prime

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config.Bounty)
local StreakConfig = require(Shared.Config.StealStreak)
local Announce = require(Shared.Announce)
local Format = require(Shared.Format)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)

local BatService = require(script.Parent.BatService)
local DataService = require(script.Parent.DataService)
local MonetizationService = require(script.Parent.MonetizationService)
local NightCycleService = require(script.Parent.NightCycleService)
local PvPService = require(script.Parent.PvPService)
local StealStreakService = require(script.Parent.StealStreakService)
local TelemetryService = require(script.Parent.TelemetryService)
local Grant = require(script.Parent.Prize.Grant)

local DAY = 86400

type Series = {
	Victims: { [number]: boolean }, -- UserId des joueurs volés dans cette série
	Repeats: number, -- vols répétés chez l'un d'eux
	Seconds: number?, -- prime ouverte (secondes de revenu du chasseur)
	Announced: number, -- vols réels à la dernière annonce
}
type Memory = { Day: number, Pairs: { [string]: boolean } }

local BountyService = {}
-- Avant StealStreakService (245) : à un vol, la victime est notée avant que la série monte ; à un coup, la prime est lue avant
-- que la série tombe.
BountyService.Priority = 244

local series: { [Player]: Series } = {}

local function fill(template: string, values: { [string]: string }): string
	return (string.gsub(template, "{(%a+)}", values))
end

local function seriesOf(player: Player): Series
	local current = series[player]
	if current ~= nil then
		return current
	end
	local fresh: Series = { Victims = {}, Repeats = 0, Seconds = nil, Announced = 0 }
	series[player] = fresh
	return fresh
end

-- Primes du jour de ce joueur ; table neuve (pas encore dans le profil) un autre jour, ou si le champ manque ou est abîmé. Notée
-- au jour suivant par un serveur en avance autour de minuit UTC : gardée telle quelle (comme sameDay de QuestService).
local function memoryOf(player: Player): Memory?
	local data = DataService.Get(player)
	if data == nil then
		return nil
	end
	local day = os.time() // DAY
	local saved: any = data.BountyDay
	if type(saved) == "table" and (saved.Day == day or saved.Day == day + 1) and type(saved.Pairs) == "table" then
		return saved
	end
	return { Day = day, Pairs = {} }
end

local function full(memory: Memory): boolean
	local count = 0
	for _ in memory.Pairs do
		count += 1
	end
	return count >= Config.MaxPairsPerDay
end

-- Les mémoires du chasseur et du voleur si une prime est encore possible entre eux aujourd'hui, nil sinon.
local function openPair(hunter: Player, thief: Player): (Memory?, Memory?)
	local mine, theirs = memoryOf(hunter), memoryOf(thief)
	if mine == nil or theirs == nil or full(mine) or full(theirs) then
		return nil, nil
	end
	if mine.Pairs[tostring(thief.UserId)] or theirs.Pairs[tostring(hunter.UserId)] then
		return nil, nil
	end
	return mine, theirs
end

local function protected(player: Player): boolean
	return NightCycleService.IsShielded(player) or PvPService.IsBeginnerProtected(player)
end

local function outside(player: Player): boolean
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return root ~= nil and root:IsA("BasePart") and not BatService._Gear.InSafeZone(root.Position)
end

-- Un joueur présent peut-il encore toucher une prime sur ce voleur ?
local function hasHunter(thief: Player): boolean
	for _, player in Players:GetPlayers() do
		if player ~= thief and openPair(player, thief) ~= nil then
			return true
		end
	end
	return false
end

-- Minutes de revenu à donner à Prize/Grant pour `seconds` s sans aucun bonus temporaire : Grant les retire déjà si
-- Features.RewardIncomeNoTemp est allumé (rapport 1), sinon ils sont retirés ici.
local function minutesFor(hunter: Player, seconds: number): number
	local ok, temporary = pcall(MonetizationService.GetTemporaryIncomeMultiplier, hunter)
	if not ok or type(temporary) ~= "number" or not (temporary > 0 and temporary < math.huge) then
		return seconds / 60
	end
	return seconds / 60 * MonetizationService.GetRewardTemporary(hunter) / temporary
end

local function announce(thief: Player, count: number, seconds: number)
	local message = fill(Config.AnnounceText, { thief = thief.DisplayName, count = tostring(count) })
	local everyone = Players:GetPlayers()
	for index, player in everyone do
		local detail = Config.UsedDetail
		if player == thief then
			detail = Config.ThiefDetail
		elseif openPair(player, thief) ~= nil then
			detail = fill(Config.HunterDetail, { cash = Format.money(Grant.CashAmount(player, minutesFor(player, seconds))) })
		end
		local others = table.clone(everyone)
		table.remove(others, index)
		Announce.send(message, detail, nil, nil, others)
	end
end

-- La série de `player` a changé.
local function onStreak(player: Player)
	local streak = StealStreakService.Get(player)
	if streak == 0 then
		series[player] = nil
		return
	end
	local current = seriesOf(player)
	local count = streak - current.Repeats
	if count < Config.MinThefts or protected(player) then
		return
	end
	local seconds = math.min(Config.BaseSeconds + Config.StepSeconds * (count - Config.MinThefts), Config.MaxSeconds)
	local before = current.Seconds
	current.Seconds = seconds
	if not hasHunter(player) then
		return -- personne ne peut la toucher : rien d'annoncé
	end
	if current.Announced == 0 or count >= current.Announced + Config.AnnounceEvery then
		current.Announced = count
		announce(player, count, seconds)
	elseif before ~= nil and seconds > before then
		Net.Server.Notify:Fire(player, Config.RaisedMessage, "Alert")
	end
end

local function onHit(hunter: Player, thief: Player, usage: string)
	local current = series[thief]
	series[thief] = nil -- la série tombe à tout coup reçu (StealStreakService) ; retirée ici d'abord : jamais payée deux fois
	local seconds = if current then current.Seconds else nil
	if seconds == nil or not Config.HitUsages[usage] then
		return
	end
	if protected(thief) or not outside(hunter) or not outside(thief) then
		return
	end
	local mine, theirs = openPair(hunter, thief)
	if mine == nil or theirs == nil then
		Net.Server.Notify:Fire(hunter, Config.UsedDetail, "Info")
		return
	end
	-- Notée dans les deux profils avant l'argent.
	local hunterKey, thiefKey = tostring(hunter.UserId), tostring(thief.UserId)
	mine.Pairs[thiefKey] = true
	theirs.Pairs[hunterKey] = true
	local data = DataService.Get(hunter) :: any
	data.BountyDay = mine;
	(DataService.Get(thief) :: any).BountyDay = theirs
	local cash = data.Cash
	local ok, _, amount, reason = Grant.Give(hunter, { Kind = "Cash", Minutes = minutesFor(hunter, seconds) } :: any)
	if not ok then
		if data.Cash == cash then -- rien reçu : le couple garde sa prime du jour ; sinon (erreur après l'argent), notes gardées
			mine.Pairs[thiefKey] = nil
			theirs.Pairs[hunterKey] = nil
		end
		warn(`[BountyService] prime de {hunter.Name} sur {thief.Name} refusée ({reason})`)
		return
	end
	TelemetryService.LogEconomy(hunter, "HeistBonus", amount, "Bounty")
	Net.Server.Notify:Fire(hunter, fill(Config.PaidMessage, { thief = thief.DisplayName, cash = Format.money(amount) }), "Success")
	Net.Server.Notify:Fire(thief, fill(Config.LostMessage, { hunter = hunter.DisplayName }), "Alert")
end

local function onTheftEnded(thief: Player, victim: Player, _itemId: string, result: PvPService.TheftResult)
	if result ~= "Stolen" then
		return
	end
	local current = seriesOf(thief)
	if current.Victims[victim.UserId] then
		current.Repeats += 1
	end
	current.Victims[victim.UserId] = true
end

function BountyService.Get(player: Player): number?
	local current = series[player]
	return if current then current.Seconds else nil
end

function BountyService.Init()
	if not LiveFeatures.On("ThiefBounty") then
		return
	end
	PvPService.OnTheftEnded(onTheftEnded)
	BatService.OnHit(onHit :: any)
	local function watch(player: Player)
		player:GetAttributeChangedSignal(StreakConfig.Attribute):Connect(function()
			onStreak(player)
		end)
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		series[player] = nil
	end)
end

return BountyService
