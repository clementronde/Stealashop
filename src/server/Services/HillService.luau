--!strict
-- HillService (Cantin 21/12 ; Features.HillEvent / HillEventDev, lu au démarrage) : l'événement « Roi de la colline ».
-- Valeurs et textes : Config/Hill.
--
-- Lancement : EventService, comme la pluie d'objets (StartEvent du panel admin, ou une ligne du planning) ; ce service lit
-- l'attribut LiveEvent du Workspace. Dans Init, il enveloppe EventService.Launch pour refuser sa manche, avec la raison dite à
-- l'admin, quand elle est impossible (CanStart : zone taggée sans volume, zone en zone safe, batte libre coupée, moins de
-- MinPlayers joueurs, nuit trop proche). Une manche du planning impossible est arrêtée aussitôt, sans message.
--
-- Zone : celle de Clément (tag HillZone). Tant qu'aucune n'est posée, un carré et un drapeau provisoires du code
-- (FALLBACK_CENTER, 23/12), montrés pendant la manche seulement ; dès que le tag existe dans la map, plus jamais.
--
-- Règles (V0) :
--   - marque celui qui est SEUL dans le volume Bounds de la zone ; deux joueurs qui comptent ou plus : contesté, personne ne
--     marque. Les temps s'additionnent toute la manche ;
--   - ne compte pas (ne marque pas et ne bloque pas les autres) : mort, à terre ou étourdi par la batte, attrapé, en train
--     d'ouvrir un colis, porteur d'un objet, protégé (bouclier débutant, tuto : la batte ne peut rien contre lui), immobile
--     depuis AfkSeconds ;
--   - moins de MinPlayers joueurs sur le serveur : personne ne marque ;
--   - éjecter = le coup de batte libre du couloir (BatService), inchangé ; retour à pied, aucune pénalité ;
--   - gagne le plus long temps, s'il atteint MinScore. Égalité : le premier arrivé à ce temps. Un joueur parti ne gagne pas ;
--     revenu avant la fin sur ce serveur, il retrouve son temps ;
--   - fin : temps écoulé ou tombée de la nuit (le couloir ferme) = un gagnant ; arrêt par un admin = aucun lot.
-- Lot : Prize/Grant (chemin commun des lots : UnboxService, inventaire, index), une seule fois par manche. Inventaire plein : dû
-- jusqu'à ce qu'une place se libère, tant que le gagnant reste sur ce serveur (rien dans le profil).
--
-- Début et fin partent en télémétrie par EventService (LiveEventStart, LiveEventEnd).
--
-- Tester dans Studio (barre de commande serveur) : le panel admin, événement « KING OF THE HILL ».
--
-- API (serveur) :
--   HillService.CanStart() -> (boolean, string)     une manche peut-elle partir maintenant ? sinon la raison
--   HillService.GetScores() -> { [number]: number } temps tenus de la manche en cours, par UserId (copie ; vide hors manche)

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Hill = require(Shared.Config.Hill)
local LiveEvents = require(Shared.Config.LiveEvents)
local Find = require(Shared.Contract.Find)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)
local SafeZone = require(Shared.SafeZone)

local BatService = require(script.Parent.BatService)
local CarryService = require(script.Parent.CarryService)
local EventService = require(script.Parent.EventService)
local Grant = require(script.Parent.Prize.Grant)
local GuardService = require(script.Parent.GuardService)
local NightCycleService = require(script.Parent.NightCycleService)
local TutorialService = require(script.Parent.TutorialService)

type Score = { Seconds: number, At: number } -- At : heure du dernier gain (égalité : le plus ancien gagne)
type Anchor = { Position: Vector3, At: number }

type Round = {
	Bounds: BasePart,
	EndsAt: number, -- heure du serveur, celle d'EventService
	LastStep: number, -- os.clock()
	Scores: { [number]: Score }, -- par UserId
	Anchors: { [Player]: Anchor }, -- dernier vrai déplacement (immobile)
	Entered: { [Player]: boolean },
	Hinted: { [Player]: { [string]: number } },
	Leader: number?,
	LeaderSaidAt: number,
	LastCalled: boolean,
}

local NIGHT_FALLS_ATTRIBUTE = "NightFallsAt" -- NightCycleService
local REVEAL_ATTRIBUTE = "RevealProtected" -- Shared/ShelfOpenState
local WHO = "HillService"
-- Zone provisoire (Cantin 23/12, V0) : milieu de la rue de la zone 1, à 36 studs de la zone safe, avant le point du camion.
local FALLBACK_CENTER = Vector3.new(60, 0, 0) -- au sol
local FALLBACK_SIZE = Vector3.new(18, 12, 18)
local FALLBACK_COLOR = Color3.fromRGB(255, 210, 63) -- celle de la pastille (Config/LiveEvents.Pills.HillKing)

local HillService = {}

local round: Round? = nil
local owed: { [Player]: number } = {} -- lots gagnés pas encore entrés dans l'inventaire
local nextOwedAt = 0
local started = false
local fallback: Model? = nil -- zone provisoire du code, pendant une manche

local function notify(player: Player, message: string, kind: string)
	Net.Server.Notify:Fire(player, message, kind)
end

local function notifyAll(message: string)
	Net.Server.Notify:FireAll(message, "Info")
end

-- Zone et lancement ---------------------------------------------------------------------------------------------

local function removeFallback()
	if fallback ~= nil then
		fallback:Destroy()
		fallback = nil
	end
end

-- Pose la zone provisoire et rend son volume. Rien ne se cogne dedans, ni joueur, ni rayon. Le carré au sol est la zone qui compte.
local function placeFallback(): BasePart
	removeFallback()
	local model = Instance.new("Model")
	model.Name = "HillZoneV0"
	local function add(name: string, size: Vector3, offset: Vector3, transparency: number): BasePart
		local part = Instance.new("Part")
		part.Name = name
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Material = Enum.Material.SmoothPlastic
		part.Color = FALLBACK_COLOR
		part.Transparency = transparency
		part.Size = size
		part.CFrame = CFrame.new(FALLBACK_CENTER + offset)
		part.Parent = model
		return part
	end
	local bounds = add(Hill.BoundsName, FALLBACK_SIZE, Vector3.new(0, FALLBACK_SIZE.Y / 2, 0), 1)
	add("Pad", Vector3.new(FALLBACK_SIZE.X, 0.3, FALLBACK_SIZE.Z), Vector3.new(0, 0.15, 0), 0.4)
	add("Pole", Vector3.new(0.6, 14, 0.6), Vector3.new(0, 7, 0), 0)
	add("Flag", Vector3.new(0.2, 3.5, 5.5), Vector3.new(0, 12, 3), 0)
	model.Parent = Workspace
	fallback = model
	return bounds
end

-- Volume de la zone taggée dans la map jouée (la première par nom s'il y en a plusieurs), ou nil ; et : une zone est-elle taggée ?
local function findBounds(): (BasePart?, boolean)
	local best: Instance? = nil
	for _, zone in CollectionService:GetTagged(Hill.ZoneTag) do
		if Find.inMap(zone) and (best == nil or zone.Name < best.Name) then
			best = zone
		end
	end
	if best == nil then
		return nil, false
	end
	local part: Instance? = if best:IsA("BasePart") then best else Find.path(best, Hill.BoundsName)
	return if part ~= nil and part:IsA("BasePart") then part else nil, true
end

-- Secondes avant la tombée de la nuit (cycle coupé : jamais ; en pleine nuit : 0).
local function dayLeft(): number
	if Workspace:GetAttribute("NightStreetOpen") == true then
		return math.huge -- Cantin 23/12 : la rue reste ouverte la nuit
	end
	if NightCycleService.IsNight() then
		return 0
	end
	local fallsAt = Workspace:GetAttribute(NIGHT_FALLS_ATTRIBUTE)
	return if type(fallsAt) == "number" then fallsAt - Workspace:GetServerTimeNow() else math.huge
end

function HillService.CanStart(): (boolean, string)
	local refusals = Hill.Refusals
	local bounds, tagged = findBounds()
	if bounds == nil and tagged then
		return false, refusals.NoZone
	end
	local center = if bounds ~= nil then bounds.Position else FALLBACK_CENTER + Vector3.new(0, FALLBACK_SIZE.Y / 2, 0)
	if SafeZone.Contains(center) or not NightCycleService.IsInCorridor(center) then
		return false, refusals.BadPlace -- la batte n'éjecte personne en zone safe
	elseif not LiveFeatures.On("BatFreePvP") then
		return false, refusals.NoBat
	elseif #Players:GetPlayers() < Hill.MinPlayers then
		return false, string.format(refusals.Players, Hill.MinPlayers)
	elseif dayLeft() < Hill.MinDayLeft then
		return false, refusals.Night
	end
	return true, ""
end

-- Qui compte ------------------------------------------------------------------------------------------------------

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return nil
	end
	return root
end

local function contains(box: BasePart, position: Vector3): boolean
	local p = box.CFrame:PointToObjectSpace(position)
	return math.abs(p.X) <= box.Size.X / 2 and math.abs(p.Y) <= box.Size.Y / 2 and math.abs(p.Z) <= box.Size.Z / 2
end

local function isIdle(current: Round, player: Player, position: Vector3, now: number): boolean
	local anchor = current.Anchors[player]
	if anchor == nil or (position - anchor.Position).Magnitude >= Hill.AfkStuds then
		current.Anchors[player] = { Position = position, At = now }
		return false
	end
	return now - anchor.At >= Hill.AfkSeconds
end

-- Raison pour laquelle un joueur debout dans la zone ne compte pas (clé de Hill.Hints), ou nil.
local function blockOf(player: Player, idle: boolean): string?
	if BatService.IsStunned(player) or BatService.IsRagdolled(player) or GuardService.IsStunned(player) then
		return "Down"
	elseif player:GetAttribute(REVEAL_ATTRIBUTE) == true then
		return "Reveal"
	elseif CarryService.IsCarrying(player) then
		return "Carry"
	elseif TutorialService.IsActive(player) then
		return "Tutorial"
	elseif NightCycleService.IsShielded(player) then
		return "Shield"
	end
	return if idle then "Idle" else nil
end

local function hint(current: Round, player: Player, reason: string, now: number)
	local text = Hill.Hints[reason]
	if text == nil then
		return
	end
	local said = current.Hinted[player] or {}
	current.Hinted[player] = said
	if now - (said[reason] or -math.huge) >= Hill.HintGap then
		said[reason] = now
		notify(player, text, "Info")
	end
end

-- Classement ------------------------------------------------------------------------------------------------------

-- Meneur parmi les joueurs présents : le plus long temps, puis le premier arrivé à ce temps.
local function leaderOf(current: Round): (Player?, number)
	local best: Player? = nil
	local bestScore: Score? = nil
	for _, player in Players:GetPlayers() do
		local score = current.Scores[player.UserId]
		if score ~= nil and (bestScore == nil or score.Seconds > bestScore.Seconds or (score.Seconds == bestScore.Seconds and score.At < bestScore.At)) then
			best, bestScore = player, score
		end
	end
	return best, if bestScore then bestScore.Seconds else 0
end

local function publish(state: string?, king: Player?)
	Workspace:SetAttribute(Hill.StateAttribute, state)
	Workspace:SetAttribute(Hill.KingAttribute, if king then king.UserId else nil)
end

local function announceLeader(current: Round, now: number)
	local leader, seconds = leaderOf(current)
	if leader ~= nil and leader.UserId ~= current.Leader and seconds >= Hill.MinScore and now - current.LeaderSaidAt >= Hill.LeaderGap then
		current.Leader = leader.UserId
		current.LeaderSaidAt = now
		notifyAll(string.format(Hill.Messages.Leader, leader.DisplayName, math.floor(seconds)))
	end
	local left = current.EndsAt - Workspace:GetServerTimeNow()
	if not current.LastCalled and left <= Hill.LastCall then
		current.LastCalled = true
		if leader ~= nil then
			notifyAll(string.format(Hill.Messages.LastCall, math.ceil(left), leader.DisplayName, math.floor(seconds)))
		else
			notifyAll(string.format(Hill.Messages.LastCallNone, math.ceil(left)))
		end
	end
end

-- Le lot ------------------------------------------------------------------------------------------------------------

-- Un essai pour un lot dû. Le dû est retiré AVANT le don : une erreur en route ne le donne jamais deux fois ; seul un refus
-- net (rien n'a été donné) le remet.
local function payOne(player: Player, first: boolean)
	local count = owed[player]
	if count == nil then
		return
	end
	if count > 1 then
		owed[player] = count - 1
	else
		owed[player] = nil
	end
	local ok, given, message, _amount, reason = pcall(Grant.Give :: any, player, Hill.Prize)
	if not ok then
		warn(`[HillService] {player.Name} : erreur pendant le don ({given}) : lot pas redonné, à vérifier à la main`)
	elseif given then
		print(`[HillService] {player.Name} : lot donné ({message})`)
		notify(player, string.format(Hill.Messages.Prize, message), "Success")
	else
		owed[player] = count
		if first then
			print(`[HillService] {player.Name} : lot en attente ({reason})`)
			-- Pas InventoryFullAlert : son texte fixe ne dirait pas que l'objet gagné attend.
			notify(player, if reason == "InventoryFull" then Hill.Messages.PrizeFull else message, "Warning")
		end
	end
end

-- Manche --------------------------------------------------------------------------------------------------------------

local function begin(endsAt: number)
	local ok, why = HillService.CanStart()
	if not ok then
		print(`[HillService] manche impossible : {why}`)
		EventService.Stop(WHO)
		return
	end
	local bounds = (findBounds()) or placeFallback()
	local now = os.clock()
	round = {
		Bounds = bounds,
		EndsAt = endsAt,
		LastStep = now,
		Scores = {},
		Anchors = {},
		Entered = {},
		Hinted = {},
		Leader = nil,
		LeaderSaidAt = -math.huge,
		LastCalled = false,
	}
	publish("Empty", nil)
	local left = math.min(endsAt - Workspace:GetServerTimeNow(), dayLeft())
	notifyAll(string.format(Hill.Messages.Started, LiveEvents.FormatTimer(left)))
end

-- Fin de la manche ; `completed` faux : arrêtée par un admin, aucun lot.
local function finish(current: Round, completed: boolean)
	round = nil -- avant tout le reste : une manche ne se règle qu'une fois
	removeFallback()
	publish(nil, nil)
	for _, player in Players:GetPlayers() do
		player:SetAttribute(Hill.ScoreAttribute, nil)
	end
	local winner, seconds = leaderOf(current)
	if not completed then
		notifyAll(Hill.Messages.Cancelled)
	elseif winner == nil or seconds < Hill.MinScore then
		notifyAll(Hill.Messages.NoWinner)
	else
		print(`[HillService] gagnant : {winner.Name} ({winner.UserId}), {math.floor(seconds)} s`)
		notifyAll(string.format(Hill.Messages.Winner, winner.DisplayName, math.floor(seconds)))
		owed[winner] = (owed[winner] or 0) + 1
		payOne(winner, true)
	end
end

local function score(current: Round, now: number)
	local dt = math.min(now - current.LastStep, Hill.MaxStep)
	current.LastStep = now
	local list = Players:GetPlayers()
	local counted: { Player } = {}
	for _, player in list do
		local root = rootOf(player)
		if root == nil or not contains(current.Bounds, root.Position) then
			current.Anchors[player] = nil
			continue
		end
		if not current.Entered[player] then
			current.Entered[player] = true
			notify(player, Hill.Messages.Enter, "Info")
		end
		local block = blockOf(player, isIdle(current, player, root.Position, now))
		if block == nil then
			table.insert(counted, player)
		else
			hint(current, player, block, now)
		end
	end
	local king = if #counted == 1 and #list >= Hill.MinPlayers then counted[1] else nil
	if king ~= nil then
		local entry: Score = current.Scores[king.UserId] or { Seconds = 0, At = now } :: Score
		entry.Seconds += dt
		entry.At = now
		current.Scores[king.UserId] = entry
		king:SetAttribute(Hill.ScoreAttribute, math.floor(entry.Seconds))
	end
	publish(if king ~= nil then "Held" elseif #counted > 1 then "Contested" else "Empty", king)
end

local function step()
	local now = os.clock()
	if next(owed) ~= nil and now >= nextOwedAt then
		nextOwedAt = now + Hill.OwedRetry
		for _, player in Players:GetPlayers() do
			payOne(player, false)
		end
	end
	local endsAt = Workspace:GetAttribute(LiveEvents.EndsAtAttribute)
	local running = Workspace:GetAttribute(LiveEvents.IdAttribute) == Hill.EventId and type(endsAt) == "number"
	local current = round
	if current ~= nil then
		local over = Workspace:GetServerTimeNow() >= current.EndsAt
		if not running or endsAt ~= current.EndsAt then
			finish(current, over) -- arrêtée avant l'heure : par un admin
		elseif over then
			return -- EventService la retire à son prochain passage : plus personne ne marque
		elseif (NightCycleService.IsNight() and Workspace:GetAttribute("NightStreetOpen") ~= true) or not current.Bounds:IsDescendantOf(Workspace) then
			finish(current, true)
			EventService.Stop(WHO)
			return
		else
			score(current, now)
			announceLeader(current, now)
			return
		end
	end
	if running then
		begin(endsAt :: number)
	end
end

function HillService.GetScores(): { [number]: number }
	local out: { [number]: number } = {}
	if round ~= nil then
		for userId, entry in round.Scores do
			out[userId] = entry.Seconds
		end
	end
	return out
end

-- Démarrage --------------------------------------------------------------------------------------------------------------

-- Allumé, et le format posé dans Config/LiveEvents.
local function isOn(): boolean
	return LiveFeatures.On("HillEvent") and LiveEvents.ById[Hill.EventId] ~= nil
end

function HillService.Init()
	if not isOn() then
		return
	end
	local launch = EventService.Launch
	EventService.Launch = function(eventId: string, who: string): (boolean, string)
		if eventId == Hill.EventId then
			local ok, why = HillService.CanStart()
			if not ok then
				return false, why
			end
		end
		return launch(eventId, who)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		owed[player] = nil
		local current = round
		if current ~= nil then
			current.Anchors[player] = nil
			current.Entered[player] = nil
			current.Hinted[player] = nil
		end
	end)
end

function HillService.Start()
	if started or not isOn() then
		return
	end
	started = true
	while true do
		local ok, err = pcall(step :: any) -- :: any : l'ancien solveur croit que pcall ne renvoie qu'une valeur
		if not ok then
			warn(`[HillService] relevé : {err}`)
		end
		task.wait(Hill.TickInterval)
	end
end

return HillService
