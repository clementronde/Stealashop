--!strict
-- CutsceneService (L-982, Clément 24/12 ; Features.HomeRunScene / …Dev, PoliceScene / …Dev, relus à chaque coup et à chaque capture).
-- Deux scènes validées par Clément, jouées chez les joueurs qui les vivent seulement (CutsceneController) ; note :
-- docs/claude/notes/2026-12-24_cutscenes_home_run_police.md, durées et repères : Shared/Cutscene/Data et Stage, Config/Cutscene.
--   - « Home run » : le propriétaire a verrouillé et frappe à la batte le dernier intrus de sa boutique
--     (LockTrapService.LastIntruder). Une vue pour le frappeur, une pour la personne frappée.
--   - « Police » : un policier attrape un joueur, au moment où GuardService le renvoie à sa base.
--
-- Le serveur décide tout. Le coup, la capture et l'objet suivent d'abord leur chemin d'aujourd'hui, entier, dans la même image :
-- quand la scène part, l'objet volé est déjà chez son propriétaire, celui de la scène est une image. Puis, à une heure de départ
-- commune (Config.Lead s plus tard) :
--   - chacun est immobile (StatsService) jusqu'à « main rendue » (Control), et jusqu'à la fin ni frappé, ni attrapé (attribut
--     SafeAttribute, lu par GuardService ; PvPService.HitsPaused), ni volé (prises refusées dans sa boutique), et il ne frappe pas ;
--     rien n'arrive dans ses mains, client modifié compris : ni prise, d'où qu'elle vienne, ni colis ouvert (SafeAttribute, lu par
--     CarryService.StartCarry et StoreHeistService) ;
--   - à Home s, la personne est ramenée dans sa boutique par le chemin d'aujourd'hui (NightCycleService.SendHome, qui peut attendre
--     le chargement) ; la protection tient jusqu'à ce qu'elle y soit ;
--   - à la durée prévue, tout est levé, que les clients répondent ou non.
--
-- L-1050 point 3 (Clément 25/12 ; Features.HomeRunLastThief / …Dev, relu à chaque coup) : le home run part de l'endroit réel du coup
-- (Stage.Hit), dans la boutique ou dehors, et seulement pour le dernier voleur (lastThief) ; le verrou n'est plus demandé. Le coup garde
-- tout son effet (objet rendu, étourdi, interdiction) sauf la sortie de la boutique : ni projeté à travers la vitre, ni posé devant la
-- porte (accroches GlassThrowService.Throw et IsThrown) ; il reste où il est jusqu'à son retour chez lui (Home). Scène finie avant ce
-- retour, quelle qu'en soit la raison (client qui refuse, erreur, retour impossible), et lui encore dedans : la sortie retenue se fait
-- alors (Seat.Out), sinon une boutique verrouillée le garderait (LockTrapService.Holds). Pas de scène en plus :
-- frappeur ou voleur poursuivi par un vigile ; dehors, aucune place dégagée. Coupé : boutique verrouillée, devant la vitre Pane_FL.
--
-- Film court (Clément 25/12 ; Features.HomeRunShort / …Dev, avec HomeRunLastThief, relu à chaque coup) : 4,75 s, l'impact 0,17 s après
-- le clic. Plus de Lead : le message part au coup, avec les pieds des deux joueurs et le regard du frappeur, lus avant son effet, et
-- chaque client commence à la réception (Shared/Cutscene/Plan ; aucun refus faute de place). Ici t = 0 est Plan.Times.Impact s avant le
-- coup reçu ; leurs films sont en retard du réseau et du chargement : la protection couvre une première image à Config.LateMax, la
-- dernière que Scene accepte. Le clic, daté par le client du
-- frappeur, ne change que son image : rien n'en revient. Coupé : le film long, exactement.
--
-- Pas de scène, et le jeu d'aujourd'hui exactement : interrupteur coupé, modèles ou animations pas posés, nuit, tuto de l'un des deux,
-- une autre scène, un objet encore porté (son voleur serait ramené chez lui avec), boutique ou sol introuvables. Écran de duel ouvert
-- (LockDuelIntro) : le coup lui-même est refusé.
-- Effets réduits (VISUAL EFFECTS OFF, ou « Réduire les mouvements » dit par le client) : ce joueur-là ne voit pas la scène ; le coup
-- d'aujourd'hui, puis sa boutique ; la police : l'arrestation d'aujourd'hui.
--
-- Arrêts : la nuit tombe (remote CutsceneStop, retour à la boutique) ; mort ou nouveau personnage (il réapparaît chez lui) ; départ
-- (l'autre garde la sienne) ; client en erreur, sans la rue chargée ou avec une autre scène devant (remote CutsceneDone) : la suite
-- d'aujourd'hui. Le remote ne fait que lever la protection de celui qui l'envoie, jamais en donner une.
--
-- API (serveur) :
--   CutsceneService.InScene(player) -> string?     "HomeRunHitter", "HomeRunVictim", "Police", ou nil
--   CutsceneService.HomeRun(hitter, target, usage, payload) -> (() -> ())?     accroche de BatService (SceneAfterHit)
--   CutsceneService.Police(player, zone, capture) -> boolean                   accroche de GuardService (PoliceScene)
--   CutsceneService.Step()                         un passage (à chaque image)

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config.Cutscene)
local Night = require(Shared.Config.Night)
local Settings = require(Shared.Config.Settings)
local Data = require(Shared.Cutscene.Data)
local Plan = require(Shared.Cutscene.Plan)
local Stage = require(Shared.Cutscene.Stage)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)

local AntiCheatService = require(script.Parent.AntiCheatService)
local BatService = require(script.Parent.BatService)
local CarryService = require(script.Parent.CarryService)
local GlassThrowService = require(script.Parent.GlassThrowService)
local GuardService = require(script.Parent.GuardService)
local LockTrapService = require(script.Parent.LockTrapService)
local NightCycleService = require(script.Parent.NightCycleService)
local PlotService = require(script.Parent.PlotService)
local PvPService = require(script.Parent.PvPService)
local StatsService = require(script.Parent.StatsService)
local TutorialService = require(script.Parent.TutorialService)
local UnboxService = require(script.Parent.UnboxService)

type SceneName = "HomeRunHitter" | "HomeRunVictim" | "Police"

-- La place d'un joueur dans une scène.
type Seat = {
	Id: number,
	Player: Player,
	Scene: SceneName,
	Character: Model,
	StartAt: number, -- heure serveur de la première image
	ControlAt: number,
	EndAt: number,
	HomeAt: number?, -- retour à sa boutique
	HomingAt: number?, -- retour lancé
	Home: boolean, -- retour fini
	Free: boolean, -- « main rendue »
	Cut: boolean, -- arrêtée avant la fin : la suite est décidée, le client n'y change plus rien
	Out: (() -> ())?, -- HomeRunLastThief : la sortie de la boutique retenue ; il y reste jusqu'à son retour chez lui
	Capture: (() -> ())?, -- police : l'écran de capture d'aujourd'hui, si la scène n'a pas pu commencer
}

local CutsceneService = {}
CutsceneService.Priority = 145 -- après les services dont il complète les accroches (PvPService 120, LockTrap et DisplayGlass 125)

local seats: { [Player]: Seat } = {}
local count = 0
-- HomeRunLastThief : coup qui va lancer une scène ; la sortie de la boutique est retenue (Out : la faire, s'il est encore dedans).
type Held = { At: number, Out: (() -> ())? }
local held: { [Player]: Held } = {}
local HELD_MAX = 0.5 -- s : au-delà, un coup interrompu ne retient plus rien
local flying = GlassThrowService.IsThrown -- l'état réel, avant l'accroche posée dans Init

local function log(message: string)
	if RunService:IsStudio() then
		print(`[CutsceneService] {message}`)
	end
end

local function bodyOf(player: Player): Model?
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if player.Parent ~= Players or character == nil or humanoid == nil or humanoid.Health <= 0 or character:FindFirstChild("HumanoidRootPart") == nil then
		return nil
	end
	return character
end

-- Pourquoi `player` ne peut pas entrer dans une scène maintenant ; nil : il peut.
local function busy(player: Player): string?
	if bodyOf(player) == nil then
		return "pas de personnage vivant"
	elseif seats[player] ~= nil or player:GetAttribute("RevealProtected") == true or player:GetAttribute("TruckSceneSafe") == true then
		return "déjà dans une scène"
	elseif TutorialService.IsActive(player) then
		return "dans le tuto"
	end
	return nil
end

local function release(seat: Seat, why: string)
	local player = seat.Player
	if seats[player] ~= seat then
		return
	end
	seats[player] = nil
	if player.Parent == Players then
		StatsService.SetSpeedModifier(player, Config.SpeedKey, nil)
		player:SetAttribute(Config.SafeAttribute, nil)
	end
	log(`{player.Name} : fin de {seat.Scene} ({why})`)
	if seat.Out then
		seat.Out()
	end
end

-- Encore projeté par le coup : ramené dans sa boutique une fois relevé.
local function falling(player: Player): boolean
	return flying(player) or BatService.IsRagdolled(player)
end

local function goHome(seat: Seat)
	seat.HomingAt = Workspace:GetServerTimeNow()
	task.spawn(function()
		local ok, err = pcall(NightCycleService.SendHome, seat.Player) -- peut attendre (chargement) ; perd un objet porté, comme aujourd'hui
		if not ok then
			warn(`[CutsceneService] retour de {seat.Player.Name} : {err}`)
		end
		seat.Home = true
	end)
end

local function stepSeat(seat: Seat, now: number)
	local player = seat.Player
	if bodyOf(player) ~= seat.Character then
		release(seat, "mort ou nouveau personnage")
		return
	end
	local homeAt = seat.HomeAt
	if homeAt ~= nil and seat.HomingAt == nil and now >= homeAt and (not falling(player) or now >= homeAt + Config.HomeWait) then
		goHome(seat)
	end
	if not seat.Free and now >= seat.ControlAt then
		seat.Free = true
		if homeAt ~= nil and not seat.Cut then
			-- Ramené chez lui, son client pose son personnage là où la copie de la scène se trouve (Cutscene/Scene, takeOver).
			AntiCheatService.Allow(player, math.max(seat.EndAt - now, 0) + 1, "CutsceneService (main rendue)")
		end
		StatsService.SetSpeedModifier(player, Config.SpeedKey, nil)
	end
	local homingAt = seat.HomingAt
	if now >= seat.EndAt and (homeAt == nil or seat.Home or (homingAt ~= nil and now >= homingAt + Config.HomeWait)) then
		release(seat, "fini")
	end
end

function CutsceneService.Step()
	local now = Workspace:GetServerTimeNow()
	for _, seat in table.clone(seats) do
		local ok, err = pcall(stepSeat :: any, seat, now)
		if not ok then
			warn(`[CutsceneService] {seat.Player.Name} : {err}`)
			release(seat, "erreur")
		end
	end
end

-- La scène s'arrête là : libéré tout de suite, ou une fois dans sa boutique (`home`, au plus tôt `delay` s plus tard).
local function cut(seat: Seat, home: boolean, delay: number?)
	local now = Workspace:GetServerTimeNow()
	seat.Cut = true
	seat.EndAt = now
	if home then
		seat.HomeAt = now + (delay or 0)
	else
		seat.HomeAt = nil
		seat.ControlAt = now
	end
	stepSeat(seat, now)
end

local function stopAll(reason: string)
	for player, seat in table.clone(seats) do
		local ok, err = pcall(cut :: any, seat, seat.HomeAt ~= nil)
		if not ok then
			warn(`[CutsceneService] arrêt de {player.Name} : {err}`) -- repris au passage suivant
		end
		Net.Server.CutsceneStop:Fire(player, seat.Id, reason)
	end
end

-- Le client ne joue pas, ou plus, sa scène. Il ne fait que lever la sienne.
local function onDone(player: Player, id: number, reason: string)
	local seat = seats[player]
	if seat == nil or seat.Id ~= id or seat.Cut or reason == "End" then
		return -- « End » : le serveur finit à son heure
	end
	log(`{player.Name} ne joue pas ou plus {seat.Scene} : {reason}`)
	local capture = seat.Capture
	if capture ~= nil and Workspace:GetServerTimeNow() <= seat.StartAt + Config.LateMax then
		cut(seat, true, Night.SendHomeDelay)
		capture() -- la police : l'arrestation d'aujourd'hui, l'écran de capture puis le retour à la base
	else
		cut(seat, seat.HomeAt ~= nil and (reason == "Reduced" or seat.Scene == "Police" or seat.HomingAt ~= nil))
	end
end

local function stream(player: Player, position: Vector3)
	if Workspace.StreamingEnabled then
		task.spawn(function()
			pcall(function()
				player:RequestStreamAroundAsync(position, Config.StreamTime)
			end)
		end)
	end
end

local function yawOf(frame: CFrame): number
	local _, yaw = frame:ToOrientation()
	return math.deg(yaw)
end

type Times = { Control: number, Home: number?, Duration: number }

-- `short` : les heures du film court ; nil : celles du film long.
local function take(id: number, player: Player, scene: SceneName, startAt: number, capture: (() -> ())?, short: Times?): Seat
	local times: { Control: number, Home: number? } = short or Config.Scenes[scene]
	-- Film court : où il commence, au plus tôt, quand sa première image arrive à LateMax (Cutscene/Scene).
	local first = if scene == "HomeRunHitter" then Config.Short.LastStart else Plan.Times.Impact
	local made: Seat = {
		Id = id,
		Player = player,
		Scene = scene,
		Character = player.Character :: Model,
		StartAt = startAt,
		ControlAt = startAt + times.Control,
		EndAt = startAt + (if short then short.Duration + Config.LateMax - first else (Data :: any)[scene].Duration),
		HomeAt = if times.Home then startAt + times.Home else nil,
		HomingAt = nil,
		Home = false,
		Free = false,
		Cut = false,
		Capture = capture,
	}
	seats[player] = made
	StatsService.SetSpeedModifier(player, Config.SpeedKey, 0)
	player:SetAttribute(Config.SafeAttribute, true)
	return made
end

-- Home run --------------------------------------------------------------------------------------------------------

-- HomeRunLastThief : `target` est dans la boutique de `owner` ou s'enfuit avec un de ses objets, et il ne reste aucun autre voleur : ni
-- dedans (celui que le propriétaire vient de frapper ne compte plus), ni annoncé à la porte, ni en fuite avec un objet.
local function lastThief(owner: Player, target: Player): boolean
	local plot = PlotService.GetPlot(owner)
	if plot == nil or not (PvPService.IsThiefOf(target, owner) or PvPService.IsInside(target, plot)) then
		return false
	end
	local announced = PvPService.GetIntruders(owner)
	for _, player in Players:GetPlayers() do
		if player == owner or player == target then
			continue
		elseif PvPService.IsThiefOf(player, owner) or table.find(announced, player) ~= nil
			or (PvPService.IsInside(player, plot) and PvPService.GetRobCooldown(player, plot) <= 0) then
			return false
		end
	end
	return true
end

-- Film court : où sont les deux joueurs au moment du coup.
type Spot = { Struck: CFrame, Hitter: CFrame } -- leurs pieds ; -Z : le sens du coup, et le regard du frappeur

local function spotOf(from: BasePart, to: BasePart): Spot
	local hitter, struck = Stage.Feet(from), Stage.Feet(to)
	local function facing(look: Vector3): CFrame?
		local flat = Vector3.new(look.X, 0, look.Z)
		return if flat.Magnitude > 1e-3 then CFrame.lookAt(Vector3.zero, flat) else nil
	end
	local look = facing(from.CFrame.LookVector) or CFrame.identity
	local gap = Vector3.new(struck.X - hitter.X, 0, struck.Z - hitter.Z)
	local way = if gap.Magnitude > 0.5 then facing(gap) or look else look -- la règle de Plan.New
	return { Struck = way + struck, Hitter = look + hitter }
end

-- HomeRunLastThief : le repère de la scène, lu avant l'effet du coup ; nil : pas de scène. `short` : film court, et ses deux places.
local function hitPlace(hitter: Player, target: Player, usage: string, short: boolean): (CFrame?, Spot?)
	local why = busy(hitter) or busy(target)
	if why == nil and (GuardService.IsChased(hitter) or GuardService.IsChased(target)) then
		why = "poursuivi par un vigile"
	elseif why == nil and usage == "Intruder" and CarryService.IsCarrying(target) then
		why = "porte l'objet d'un autre"
	end
	local plot = PlotService.GetPlot(hitter)
	local from = if hitter.Character then hitter.Character:FindFirstChild("HumanoidRootPart") else nil
	local to = if target.Character then target.Character:FindFirstChild("HumanoidRootPart") else nil
	if why ~= nil or plot == nil or from == nil or to == nil or not from:IsA("BasePart") or not to:IsA("BasePart") then
		log(`pas de home run ({hitter.Name}, {target.Name}) : {why or "personnage ou boutique introuvables"}`)
		return nil, nil
	end
	if short then
		local spot = spotOf(from, to)
		return spot.Struck, spot
	end
	local place = Stage.Hit(to.Position, to.Position - from.Position, if PvPService.IsInside(target, plot) then plot else nil)
	if place == nil then
		log(`pas de home run ({hitter.Name}, {target.Name}) : aucune place dégagée autour du coup`)
	end
	return place, nil
end

local function startHomeRun(hitter: Player, target: Player, itemId: string?, real: CFrame?, spot: Spot?)
	local wait = held[target]
	held[target] = nil
	local why = busy(hitter) or busy(target)
	if why == nil and CarryService.IsCarrying(target) then
		why = "porte encore un objet"
	end
	local plot, home = PlotService.GetPlot(hitter), PlotService.GetPlot(target)
	local place = real or (if plot then Stage.Pane(plot) else nil)
	local back = if home then Stage.Shop(home) else nil
	local mine = if spot then spot.Hitter elseif plot then Stage.Shop(plot) else nil
	if why ~= nil or place == nil or back == nil or mine == nil then
		log(`pas de home run ({hitter.Name}, {target.Name}) : {why or "boutique ou sol introuvables"}`)
		if wait and wait.Out then
			wait.Out()
		end
		return
	end
	count += 1
	local short = if spot then Config.Short else nil
	local startAt = Workspace:GetServerTimeNow() + (if short then -Plan.Times.Impact else Config.Lead)
	stream(target, Stage.Avenue(place.Y) * Vector3.new(-15, 0, -311)) -- la rue de l'envol
	stream(target, back.Position)
	if not Settings.VfxReduced(hitter) then
		local times: Times? = if short then short.Scenes.HomeRunHitter else nil
		if short and itemId == nil then
			times = { Control = short.NoItem, Home = nil, Duration = short.NoItem } :: Times
		end
		take(count, hitter, "HomeRunHitter", startAt, nil, times)
		Net.Server.Cutscene:Fire(hitter, count, if short then short.Remote.HomeRunHitter else "HomeRunHitter", startAt, target.UserId, place.Position, yawOf(place), mine.Position, yawOf(mine), itemId)
	end
	local victim = take(count, target, "HomeRunVictim", startAt, nil, if short then short.Scenes.HomeRunVictim else nil)
	victim.Out = if wait then wait.Out else nil
	if Settings.VfxReduced(target) then
		cut(victim, true)
	else
		Net.Server.Cutscene:Fire(target, count, if short then short.Remote.HomeRunVictim else "HomeRunVictim", startAt, hitter.UserId, place.Position, yawOf(place), back.Position, yawOf(back), itemId)
	end
	log(`home run : {hitter.Name} sur {target.Name}`)
end

-- Avant l'effet du coup, quand la boutique est encore telle que le propriétaire la voit.
function CutsceneService.HomeRun(hitter: Player, target: Player, usage: string, payload: any): (() -> ())?
	local anywhere = LiveFeatures.On("HomeRunLastThief")
	if
		(usage ~= "Intruder" and usage ~= "Defend")
		or not LiveFeatures.On("HomeRunScene")
		or NightCycleService.IsNight()
		or not (if anywhere then lastThief(hitter, target) else LockTrapService.LastIntruder(hitter, target))
		or Stage.Assets("HomeRun") == nil
	then
		return nil
	end
	local place: CFrame?, spot: Spot? = nil, nil
	if anywhere then
		place, spot = hitPlace(hitter, target, usage, LiveFeatures.On("HomeRunShort"))
		if place == nil then
			return nil
		elseif not Settings.VfxReduced(target) then -- sinon, le coup d'aujourd'hui en entier pour lui
			held[target] = { At = os.clock() }
		end
	end
	local itemId = if usage == "Defend" and type(payload) == "table" then payload.ItemId else nil
	return function()
		startHomeRun(hitter, target, itemId, place, spot)
	end
end

-- Police ----------------------------------------------------------------------------------------------------------

-- La zone de la rue où est `position` : la dernière arche passée depuis la zone safe ; nil avant la première.
local function zoneAt(position: Vector3): number?
	local found: number? = nil
	for _, gate in CollectionService:GetTagged("ZoneGate") do
		local zone = gate:GetAttribute("Zone")
		if type(zone) == "number" and gate:IsA("PVInstance") and gate:IsDescendantOf(Workspace) then
			if position.X >= gate:GetPivot().Position.X and zone > (found or 0) then
				found = zone
			end
		end
	end
	return found
end

function CutsceneService.Police(player: Player, zone: number, capture: () -> ()): boolean
	if not LiveFeatures.On("PoliceScene") or NightCycleService.IsNight() or Settings.VfxReduced(player) or Stage.Assets("Police") == nil then
		return false
	end
	local plot = PlotService.GetPlot(player)
	local home = if plot then Stage.Shop(plot) else nil
	local root = if player.Character then player.Character:FindFirstChild("HumanoidRootPart") else nil
	if home == nil or root == nil or not root:IsA("BasePart") or CarryService.IsCarrying(player) or busy(player) ~= nil then
		return false
	end
	local place = Stage.Spot(Data.PoliceSpot(zoneAt(root.Position) or zone)) or Stage.Spot(Stage.Fallback())
	if place == nil then
		return false
	end
	count += 1
	local startAt = Workspace:GetServerTimeNow() + Config.Lead
	stream(player, place.Position)
	stream(player, home.Position)
	take(count, player, "Police", startAt, capture)
	Net.Server.Cutscene:Fire(player, count, "Police", startAt, 0, place.Position, yawOf(place), home.Position, yawOf(home), nil)
	log(`police : {player.Name}`)
	return true
end

-- Démarrage -------------------------------------------------------------------------------------------------------

function CutsceneService.InScene(player: Player): string?
	local current = seats[player]
	return if current then current.Scene else nil
end

function CutsceneService.Init()
	BatService.SceneAfterHit = CutsceneService.HomeRun
	GuardService.PoliceScene = CutsceneService.Police
	-- HomeRunLastThief : le voleur de la scène n'est pas projeté, et PvPService ne le sort pas de la boutique avant son retour.
	local throw = GlassThrowService.Throw
	GlassThrowService.Throw = function(hitter: Player, target: Player, plot: Model, bounds: BasePart, onDone: ((outside: boolean) -> ())?): boolean
		local wait = held[target]
		if wait == nil or os.clock() - wait.At > HELD_MAX then
			return throw(hitter, target, plot, bounds, onDone)
		end
		if not PvPService.IsInside(target, plot) then
			return false -- frappé dehors : rien à retenir, et PvPService ne dit pas qu'il a été sorti de la boutique
		end
		wait.Out = function()
			if PvPService.IsInside(target, plot) and not throw(hitter, target, plot, bounds, onDone) then
				PlotService.PutOutside(target, plot) -- plus de frappeur : devant la porte, comme PvPService sans projection
			end
		end
		return true
	end
	GlassThrowService.IsThrown = function(player: Player): boolean
		local seat = seats[player]
		return flying(player) or (seat ~= nil and seat.Out ~= nil and not seat.Home)
	end
	-- Ni frappé, ni frappeur (joueur, bot, équipement, vitre) : les accroches d'avant gardées.
	local paused = PvPService.HitsPaused
	PvPService.HitsPaused = function(player: Player): boolean
		return seats[player] ~= nil or paused(player)
	end
	-- Aucun objet pris chez lui, ni sur un présentoir ni au sol.
	local blocked = PvPService.StealBlocked
	PvPService.StealBlocked = function(player: Player, plot: Model, slot: number): (string?, string?, string?)
		local owner = PlotService.GetOwner(plot)
		if owner ~= nil and seats[owner] ~= nil then
			return "propriétaire dans une scène", "Cutscene", Config.StealRefused
		end
		return blocked(player, plot, slot)
	end
	local stealable = UnboxService.IsStealable
	UnboxService.IsStealable = function(owner: Player, itemUid: string): boolean
		return seats[owner] == nil and stealable(owner, itemUid)
	end
	Net.Server.CutsceneDone:Connect(onDone)
	NightCycleService.OnPhaseChanged(function(phase: string)
		if phase == "Night" then
			stopAll("Night")
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		held[player] = nil
		seats[player] = nil
	end)
end

function CutsceneService.Start()
	RunService.Heartbeat:Connect(CutsceneService.Step)
end

return CutsceneService
