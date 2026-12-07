--!strict
-- LockpickService (L-604, Features.Lockpick / LockpickDev) : crochetage du cadenas d'un objet posé sous antivol.
-- Règle pure : Shared/Lockpick ; valeurs : Config/Lockpick ; client : LockpickController.
--
-- Le serveur décide de tout :
--   - LockpickStart(itemUid) : interrupteur allumé (lu à chaque appel, Shared/LiveFeatures) ; aucune partie en cours ;
--     Config/Lockpick.Cooldown s depuis la fin de la précédente ; l'objet est À LUI, posé au sol, son antivol court et
--     personne ne le porte (UnboxService.GetWaiting) ; il est à portée (Unbox.PromptDistance + ReachTolerance studs, à
--     la boîte de l'objet s'il en a une) ; il reste des essais sur cet objet (MaxAttempts, en mémoire, remis à zéro au
--     départ du joueur). Accepté : une partie (Shared/Lockpick.New, zone tirée ici), LockpickRound("Step", …).
--   - LockpickPress(step, pressTime) : seul l'appui de l'étape en cours compte (un autre est ignoré) ; pressTime est
--     borné à [réception − MaxLag, réception] ; dans la zone : étape suivante ("Step") ou crocheté ("Picked") ; sinon
--     "Fail". L'objet n'est plus en attente (débloqué, volé, repris) : "Fail".
--   - Une étape sans appui au-delà de sa limite : "Fail" (« Too slow! »), vu 4 fois par seconde.
--   - Crocheté : Config/Lockpick.Effect ("Unlock", décision de Clément, Cantin 05/12 : le cadenas saute, l'antivol est levé
--     tout de suite par UnboxService.SkipWait de tout le temps restant ; "None" : rien).
-- Interrupteur éteint : les remotes ne font rien, aucune partie ne commence ; une partie en cours s'arrête ("Fail").
-- L-604, suite (décision de Clément du 07/12 : le crochetage se joue pendant l'ouverture du colis, pas sur l'objet
-- posé) : avec Features.LockpickOnOpen / LockpickOnOpenDev allumé, ce service est coupé comme interrupteur éteint ; la
-- série de l'ouverture est dans Reveal/OpenPick (StoreHeistService), sur les mêmes remotes LockpickPress et LockpickRound.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config.Lockpick)
local Unbox = require(Shared.Config.Unbox)
local Lockpick = require(Shared.Lockpick)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)

type Session = Lockpick.Session

type UnboxApi = {
	GetWaiting: (player: Player) -> { [string]: number },
	GetFloorItem: (owner: Player, itemUid: string) -> any,
	SkipWait: (player: Player, itemUid: string, seconds: number) -> number?,
}
local UnboxService: UnboxApi = require(script.Parent.UnboxService) :: any

local FEATURE = "Lockpick"
local OPEN_FEATURE = "LockpickOnOpen" -- L-604, suite : allumé, ce service ne fait plus rien (voir on())
local TICK = 0.25
local REACH = Unbox.PromptDistance + Unbox.ReachTolerance

-- Textes montrés au joueur (anglais, L-036), V0.
local MESSAGES = {
	Picked = "Lock picked!",
	Miss = "Missed! The lock holds.",
	Late = "Too slow!",
	Gone = "The lock is gone.",
	NoTries = "No more tries on this lock.",
	TooFar = "Get closer to pick the lock.",
}

type Game = {
	session: Session,
	itemUid: string,
}

local games: { [Player]: Game } = {}
local endedAt: { [Player]: number } = {}
local tries: { [Player]: { [string]: number } } = {}
local random = Random.new()

local LockpickService = {}

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function rng(): number
	return random:NextNumber()
end

local function on(): boolean
	local ok, value = pcall(LiveFeatures.On, FEATURE)
	if not (ok and value == true) then
		return false
	end
	-- L-604, suite (décision de Clément du 07/12) : le crochetage se joue pendant l'ouverture du colis
	-- (Features.LockpickOnOpen, Reveal/OpenPick) ; allumé, celui de l'objet sous antivol est coupé (lu à chaque appel).
	local okOpen, open = pcall(LiveFeatures.On, OPEN_FEATURE)
	return not (okOpen and open == true)
end

local function notify(player: Player, message: string)
	pcall(function()
		Net.Server.Notify:Fire(player, message, "Warning")
	end)
end

local function send(player: Player, kind: string, session: Session?, message: string)
	pcall(function()
		if session then
			Net.Server.LockpickRound:Fire(
				player,
				kind,
				session.Step,
				session.Steps,
				math.max(session.Origin, 0),
				session.Turn,
				session.Center,
				session.Half,
				math.max(session.Deadline, 0),
				message
			)
		else
			Net.Server.LockpickRound:Fire(player, kind, 0, 0, 0, 0, 0, 0, 0, message)
		end
	end)
end

local function finish(player: Player, kind: string, message: string)
	local current = games[player]
	games[player] = nil
	endedAt[player] = now()
	send(player, kind, if current then current.session else nil, message)
end

-- Distance du personnage à l'objet posé : à sa boîte s'il en a une (gros objets), sinon à son pied.
local function distanceTo(player: Player, item: any): number
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root == nil or not root:IsA("BasePart") then
		return math.huge
	end
	local position = (root :: BasePart).Position
	local boxCFrame, boxSize = item.BoxCFrame, item.BoxSize
	if typeof(boxCFrame) == "CFrame" and typeof(boxSize) == "Vector3" then
		local localPoint = (boxCFrame :: CFrame):PointToObjectSpace(position)
		local half = (boxSize :: Vector3) / 2
		local clamped = Vector3.new(
			math.clamp(localPoint.X, -half.X, half.X),
			math.clamp(localPoint.Y, -half.Y, half.Y),
			math.clamp(localPoint.Z, -half.Z, half.Z)
		)
		return (localPoint - clamped).Magnitude
	end
	if typeof(item.Position) == "Vector3" then
		return (position - item.Position).Magnitude
	end
	return math.huge
end

local function stillWaiting(player: Player, itemUid: string): boolean
	local ok, waiting = pcall(UnboxService.GetWaiting, player)
	return ok and type(waiting) == "table" and waiting[itemUid] ~= nil
end

-- "Unlock" : tout le temps restant passé d'un coup (SkipWait borne à maintenant : « UNLOCKED! », Notify au propriétaire,
-- l'objet se reprend comme à la fin de son attente).
local function applyEffect(player: Player, itemUid: string)
	if Config.Effect == "Unlock" then
		local ok, waiting = pcall(UnboxService.GetWaiting, player)
		local unlockAt = if ok and type(waiting) == "table" then waiting[itemUid] else nil
		if type(unlockAt) == "number" then
			pcall(UnboxService.SkipWait, player, itemUid, math.max(unlockAt - now(), 0) + 1)
		end
	end
end

local function onStart(player: Player, itemUid: string)
	if not on() or games[player] ~= nil then
		return
	end
	local last = endedAt[player]
	if last ~= nil and now() - last < Config.Cooldown then
		return
	end
	if not stillWaiting(player, itemUid) then
		return
	end
	local okItem, item = pcall(UnboxService.GetFloorItem, player, itemUid)
	if not okItem or item == nil then
		return
	end
	if distanceTo(player, item) > REACH then
		notify(player, MESSAGES.TooFar)
		return
	end
	local mine = tries[player]
	if mine == nil then
		mine = {}
		tries[player] = mine
	end
	local used = mine[itemUid] or 0
	if used >= Config.MaxAttempts then
		notify(player, MESSAGES.NoTries)
		return
	end
	mine[itemUid] = used + 1
	local session = Lockpick.New(now(), rng)
	games[player] = { session = session, itemUid = itemUid }
	send(player, "Step", session, "")
end

local function onPress(player: Player, step: number, pressTime: number)
	local current = games[player]
	if current == nil then
		return
	end
	if not on() or not stillWaiting(player, current.itemUid) then
		finish(player, "Fail", MESSAGES.Gone)
		return
	end
	local verdict = Lockpick.Press(current.session, step, pressTime, now(), rng)
	if verdict == "Hit" then
		send(player, "Step", current.session, "")
	elseif verdict == "Picked" then
		applyEffect(player, current.itemUid)
		finish(player, "Picked", MESSAGES.Picked)
	elseif verdict == "Miss" then
		finish(player, "Fail", MESSAGES.Miss)
	elseif verdict == "Late" then
		finish(player, "Fail", MESSAGES.Late)
	end
	-- "Stale" et "Closed" : appui en trop, ignoré.
end

-- Bancs : la partie en cours d'un joueur (nil sans partie).
function LockpickService.GetSession(player: Player): Session?
	local current = games[player]
	return if current then current.session else nil
end

function LockpickService.Init()
	Net.Server.LockpickStart:Connect(onStart)
	Net.Server.LockpickPress:Connect(onPress)
	Players.PlayerRemoving:Connect(function(player: Player)
		games[player] = nil
		endedAt[player] = nil
		tries[player] = nil
	end)
end

function LockpickService.Start()
	task.spawn(function()
		while true do
			task.wait(TICK)
			local t = now()
			local featureOn = on()
			for player, current in games do
				if not featureOn or not stillWaiting(player, current.itemUid) then
					finish(player, "Fail", MESSAGES.Gone)
				elseif Lockpick.Expired(current.session, t) then
					finish(player, "Fail", MESSAGES.Late)
				end
			end
		end
	end)
end

return LockpickService
