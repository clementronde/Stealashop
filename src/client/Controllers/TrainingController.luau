--!strict
-- TrainingController (DEV-012, client) : le tapis côté joueur (Partie 1, sections 5.1 et 9.4).
-- Rééquilibrage v2 (Cantin, 2026-11-14) : plus de banc. Le tag Bench n'est plus lu ici non plus (ni montée,
-- ni BenchLift, ni TrainTap de répétition).
--
-- Rôle :
--   - montée instantanée (a115, Cantin 2026-11-13 : 1 à 2 s de décalage avant) : à chaque image, le
--     client regarde si son HumanoidRootPart entre dans la zone d'une machine de SA parcelle (a180 : sur
--     la bande, arrivé par un de ses grands côtés, jamais par un bout ; a310 : arriver contre un grand côté
--     suffit, Training.Treadmill.SideEntryMargin ; a454 : l'arrière aussi, Training.Treadmill.EntryEdges :
--     TrainingZone.track ; mêmes
--     calculs que le serveur : Shared/TrainingZone, même blocage « pas de remontée en boucle »). Si oui,
--     sans attendre le serveur, il se place lui-même sur le UsePoint (le client possède la physique de
--     son perso), se fige (WalkSpeed 0 et AutoRotate coupé, en local) et joue l'animation. Le serveur,
--     qui voit la même position, confirme en posant l'attribut TrainingMachine du Player (le même
--     placement, la même vitesse 0) ; sans confirmation au bout de PREDICT_TIMEOUT s (refus, profil pas
--     chargé…), le client annule : animation arrêtée, vitesse et rotation rendues, machine bloquée
--     comme au serveur. Le serveur reste seul à créditer les gains (rien n'est crédité avant sa
--     confirmation) ;
--   - au tapis, le joueur descend dès qu'il bouge (touche de déplacement ou joystick :
--     Humanoid.MoveDirection) : le client envoie TrainLeave, rend sa vitesse et arrête TreadmillRun tout
--     de suite. Une entrée de déplacement tenue depuis la montée (il arrivait en marchant) ne compte
--     pas : il faut la relâcher, puis bouger. ;
--   - L-608 (Clément, 03/12 ; Features.TreadmillLock / TreadmillLockDev, TrainingZone.locked) : allumé, la zone est
--     un cercle autour du tapis (Shared/TrainingZone) et bouger (flèches, ZQSD/WASD, joystick) ne fait plus descendre :
--     le joueur reste figé sur la bande (WalkSpeed 0, sans rotation). Seul un saut (espace, bouton de saut du
--     téléphone, A de la manette : état Jumping du Humanoid) le fait descendre, comme un mouvement avant : TrainLeave,
--     vitesse rendue (il peut se diriger en l'air), TreadmillRun arrêté. Un saut commencé avant la montée ou dans les
--     Training.Treadmill.LockJumpSettle s qui la suivent ne compte pas ;
--   - Cantin (24/12 ; Features.TreadmillMoveExit / TreadmillMoveExitDev, TrainingZone.moveExit), à la place du point d'avant :
--     bouger (joystick, clavier, manette) OU sauter fait descendre tout de suite, et le client pose le joueur à côté du tapis,
--     hors de toute la zone de montée (stepAside : TrainingZone.exitPoint, Training.Treadmill.MoveExit), du côté où il pousse si
--     la place y est libre, sinon du côté libre le plus proche (45° par 45°) ; il continue ensuite dans la direction tenue. Le
--     passage dure MoveExit.Time s, image par image : pas de téléportation, la caméra suit. Aucune place libre : il descend sur
--     place. Un déplacement tenu depuis la montée compte une fois relâché puis repris, ou au bout de MoveExit.HeldTime s. Pas de
--     remontée tant qu'il pousse toujours du même côté (Block.push) ; en remontant, TrainTap le dit au serveur, qui bloque ce
--     tapis jusque-là. Descente demandée par un autre écran (tuto) : même pas de côté, à la fin de séance du serveur (attribut
--     TreadmillLeaves). Fin de séance décidée par le serveur seul : rien ne change ;
--   - a200 : tapis remplacé par sa variante pendant la séance (amélioration) : la séance continue sur le
--     nouveau, comme au serveur (followSwap) ;
--   - TreadmillRun est rejoué s'il s'arrête pendant la séance (boucle garantie, même si une autre
--     animation l'a coupé) ;
--   - au tapis (TrainingMachine = "Treadmill"), un tap sur l'écran, un clic gauche ou la gâchette
--     droite de la manette envoie TrainTap (bonus du tapis). Les taps qui tombent sur l'UI
--     (gameProcessed) ne comptent pas ;
--   - n'envoie jamais plus de 6 TrainTap au tapis sur WINDOW secondes (Config.Training) : au-delà, le
--     serveur les ignorerait ;
--   - joue TreadmillRun par AnimationController s'il est là (rien sinon, sans erreur ;
--     AnimationController le joue aussi d'après l'attribut).
-- Aucune UI et aucun gain ici, le serveur décide : ni le tapis ni le banc n'ont d'invite, on y monte en
-- entrant dans leur zone (L-071, L-093 ; TrainingService).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

type AnimationApi = {
	PlayPlayer: (name: string) -> AnimationTrack?,
	StopPlayer: (name: string) -> (),
	OnMarker: (animName: string, markerName: string, callback: () -> ()) -> () -> (),
}

type Limiter = {
	limit: number,
	times: { number }, -- heures (os.clock) des derniers taps envoyés
	cursor: number, -- case du plus ancien
}

-- Machine vue par le client : son modèle taggé, sa zone (Shared/TrainingZone) et sa parcelle.
type Machine = { model: Instance, zone: any, plot: Instance? }
-- Machine bloquée (pas de remontée en boucle) ; armed : le cœur de la machine a été quitté depuis.
-- push (Cantin, 24/12) : direction poussée en descendant, tant qu'elle n'a été ni lâchée ni retournée.
type Block = { machine: Machine, armed: boolean, push: Vector3? }
-- Cantin (24/12) : pas de côté en cours (stepAside) ; last : dernière place écrite.
type Slide = { root: BasePart, from: Vector3, to: Vector3, startedAt: number, last: Vector3 }
-- Vitesse d'avant la mise en place (rendue, avec la rotation, si le client descend ou annule lui-même).
type Frozen = { humanoid: Humanoid, walkSpeed: number }

-- V0 proposé, absent du doc : fenêtre (s) de la limite côté client, un peu plus longue que la
-- seconde du serveur pour que les écarts du réseau ne fassent pas dépasser la limite à l'arrivée.
local WINDOW = 1.1
-- Montée prédite (a115). V0 proposés, absents du doc :
-- attente (s) de la confirmation du serveur (aller-retour du réseau, avec de la marge) avant d'annuler ;
local PREDICT_TIMEOUT = 1.5
-- après une descente du tapis (TrainLeave), une confirmation de séance qui arrive encore dans ce délai
-- (s) vient d'une montée croisée sur le réseau : TrainLeave est renvoyé ;
local RESEND_WINDOW = 1.5
-- en dessous de cette norme, Humanoid.MoveDirection compte pour « ne bouge pas ».
local MOVE_EPSILON = 0.05
-- a200 : écart (studs) au-dessous duquel le joueur n'est pas replacé sur le tapis remplacé (comme le serveur).
local SWAP_REPLACE_EPSILON = 0.05

local TREADMILL_TAG = "Treadmill"
local PLOT_TAG = "PlayerPlot"
local OWNER_ATTRIBUTE = "OwnerUserId"
local LEAVES_ATTRIBUTE = "TreadmillLeaves" -- TrainingService : séances finies par TrainLeave

-- Cantin (24/12, TreadmillMoveExit). Côtés essayés pour descendre, en degrés depuis celui où le joueur pousse, du plus proche
-- au plus loin.
local EXIT_TURNS = { 0, 45, -45, 90, -90, 135, -135, 180 }
-- V0 (studs) : place d'un corps debout (épaules sans les bras), à partir de BODY_LOW au-dessus du sol (en dessous, on enjambe) ;
-- corps balayé du tapis à cette place ; sol cherché de FLOOR_UP au-dessus du tapis (plus haut, c'est un meuble) à FLOOR_DOWN en
-- dessous (le sol du hub est à 0,86) ; pente la plus raide où l'on tient (Normal.Y) ; au-delà de SLIDE_LOST d'écart, le jeu a
-- déplacé le joueur : le pas s'arrête.
local BODY_SIZE = Vector3.new(1.9, 4.5, 1.9)
local BODY_LOW = 0.3
local SWEEP_SIZE = Vector3.new(1.9, 3, 1.9)
local FLOOR_UP = 0.1
local FLOOR_DOWN = 4
local FLOOR_FLAT = 0.7
local SLIDE_LOST = 15

local TrainingController = {}

local localPlayer = Players.LocalPlayer
local net: any = nil
local TrainingZone: any = nil
local animation: AnimationApi? = nil
local machine: string? = nil -- machine jouée ici : "Treadmill" ou nil
local limiters: { [string]: Limiter } = {}

local serverMachine: string? = nil -- attribut TrainingMachine (posé par le serveur)
local current: Machine? = nil -- machine où le joueur est (prédite ou confirmée)
local pendingAt: number? = nil -- montée prédite, pas encore confirmée par le serveur (heure)
local leftAt: number? = nil -- descendu du tapis ici, fin de séance du serveur pas encore reçue
local crossedLeaveAt: number? = nil -- descendu avant la confirmation d'une montée prédite (heure)
local block: Block? = nil
local frozen: Frozen? = nil
local moveReleased = false -- au tapis : l'entrée de déplacement a été relâchée depuis la montée
local known: { [Instance]: Machine | false } = {} -- machines taggées (false : sans UsePoint)
-- a180 : arrivée sur la bande d'un tapis (TrainingZone.track, comme au serveur), créé au Start.
local approach: any = nil
local sideEntryOnly = true -- Config.Training.Treadmill.SideEntryOnly, lu au Start
local treadmillConfig: any = nil -- Config.Training.Treadmill, lu au Start (TapBonus : 02/12, Features.TrainTapSkip)
-- L-608 : heure de la montée (prédite, ou mise en place par le serveur seul) et du dernier saut (état Jumping du
-- Humanoid suivi), et le Humanoid suivi.
local mountedAt = -math.huge
local jumpedAt = -math.huge
local jumpHumanoid: Humanoid? = nil
local jumpConnection: RBXScriptConnection? = nil
-- Cantin (24/12, TreadmillMoveExit) : pas de côté en cours, dernier TreadmillLeaves vu.
local slide: Slide? = nil
local seenLeaves: any = nil

local function newLimiter(limit: number): Limiter
	return { limit = limit, times = table.create(limit, -math.huge), cursor = 1 }
end

-- true (et le tap est compté) si le tap respecte la limite.
local function allow(limiter: Limiter, now: number): boolean
	local cursor = limiter.cursor
	if now - limiter.times[cursor] < WINDOW then
		return false
	end
	limiter.times[cursor] = now
	limiter.cursor = cursor % limiter.limit + 1
	return true
end

local function loadAnimationController(): AnimationApi?
	local folder = script.Parent
	local module = if folder then folder:FindFirstChild("AnimationController") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module)
	if ok and type(result) == "table" then
		return result :: any
	end
	return nil
end

-- 02/12 (audit fps L-561 point 8 ; Features.TrainTapSkip, ou TrainTapSkipDev dans le jeu DEV et TEST), relu à chaque
-- tap : allumé, TrainTap n'est pas envoyé tant que Training.Treadmill.TapBonus vaut 0 (le serveur n'en tire que ce
-- bonus : TrainingService.onTap ne fait que noter l'heure du tap). Coupé : envoyé comme avant.
local function tapUseless(): boolean
	local settings = treadmillConfig
	if settings == nil or settings.TapBonus ~= 0 then
		return false
	end
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	local config = if shared then shared:FindFirstChild("Config") else nil
	if config == nil then
		return false
	end
	local featuresModule = config:FindFirstChild("Features")
	if featuresModule == nil or not featuresModule:IsA("ModuleScript") then
		return false
	end
	local ok, features = pcall(require, featuresModule :: any)
	if not ok or type(features) ~= "table" then
		return false
	end
	if (features :: any).TrainTapSkip == true then
		return true
	end
	if (features :: any).TrainTapSkipDev ~= true then
		return false
	end
	local idsModule = config:FindFirstChild("ProductIds")
	if idsModule == nil or not idsModule:IsA("ModuleScript") then
		return false
	end
	local okIds, ids = pcall(require, idsModule :: any)
	return okIds and type(ids) == "table" and (ids :: any).IsDev == true
end

local function sendTap(kind: string)
	local limiter = limiters[kind]
	if limiter == nil or not allow(limiter, os.clock()) then
		return
	end
	if kind == "Treadmill" and tapUseless() then
		return
	end
	net.Client.TrainTap:Fire()
end

-- Machine jouée ici : rien après une descente locale, sinon celle du serveur, sinon celle prédite.
local function effectiveMachine(): string?
	if leftAt then
		return nil
	end
	if serverMachine then
		return serverMachine
	end
	local m = current
	if pendingAt and m then
		return m.zone.kind
	end
	return nil
end

-- Animation du tapis quand la machine jouée change.
local function refresh()
	local new = effectiveMachine()
	if new == machine then
		return
	end
	local previous = machine
	machine = new
	local anim = animation
	if anim == nil then
		return
	end
	if previous == "Treadmill" then
		anim.StopPlayer("TreadmillRun")
	end
	if new == "Treadmill" then
		anim.PlayPlayer("TreadmillRun")
	end
end

-- Corps du joueur local : Humanoid vivant et HumanoidRootPart, sinon nil.
local function body(): (Humanoid?, BasePart?)
	local character = localPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid == nil or humanoid.Health <= 0 then
		return nil, nil
	end
	return humanoid, humanoid.RootPart
end

local function isMoving(humanoid: Humanoid): boolean
	return humanoid.MoveDirection.Magnitude > MOVE_EPSILON
end

-- L-608 : suit les sauts du Humanoid du joueur (un seul à la fois, changé à chaque nouveau perso).
local function watchJumps(humanoid: Humanoid)
	if jumpHumanoid == humanoid then
		return
	end
	local old = jumpConnection
	if old then
		old:Disconnect()
	end
	jumpHumanoid = humanoid
	jumpedAt = -math.huge
	jumpConnection = humanoid.StateChanged:Connect(function(_old: Enum.HumanoidStateType, new: Enum.HumanoidStateType)
		if new == Enum.HumanoidStateType.Jumping then
			jumpedAt = os.clock()
		end
	end)
end

-- L-608 : délai après la montée pendant lequel un saut ne fait pas descendre (Config.Training).
local function jumpSettle(): number
	local settings = treadmillConfig
	local value = if settings then settings.LockJumpSettle else nil
	return if type(value) == "number" and value >= 0 then value else 0.25
end

-- Fige le joueur en local (le serveur fera de même) en gardant de quoi le rendre.
local function freeze(humanoid: Humanoid)
	if frozen == nil then
		frozen = { humanoid = humanoid, walkSpeed = humanoid.WalkSpeed }
	end
	humanoid.WalkSpeed = 0
	humanoid.AutoRotate = false
end

-- Rend la vitesse et la rotation d'avant (descente ou annulation décidée ici ; une fin de séance du
-- serveur, elle, les rend par la réplication).
local function unfreeze()
	local saved = frozen
	frozen = nil
	if saved and saved.humanoid.Parent ~= nil then
		saved.humanoid.WalkSpeed = saved.walkSpeed
		-- Rien d'autre dans le jeu ne coupe AutoRotate : il revient à true (valeur de Roblox).
		saved.humanoid.AutoRotate = true
	end
end

local function blockCurrent()
	local m = current
	if m then
		block = { machine = m, armed = false }
	end
end

-- Parcelle (tag PlayerPlot) parmi les ancêtres de la machine.
local function findPlot(model: Instance): Instance?
	local node = model.Parent
	while node ~= nil and node ~= workspace do
		if CollectionService:HasTag(node, PLOT_TAG) then
			return node
		end
		node = node.Parent
	end
	return nil
end

-- La machine `model` (zone calculée une fois, comme au serveur), ou nil.
local function machineOf(model: Instance, kind: string): Machine?
	local entry = known[model]
	if entry == false then
		return nil
	end
	if type(entry) == "table" then
		return entry
	end
	do
		if not model:IsDescendantOf(workspace) then
			return nil
		end
		local zone = TrainingZone.describe(model, kind)
		if zone == nil then
			known[model] = false
			return nil
		end
		local made: Machine = { model = model, zone = zone, plot = findPlot(model) }
		known[model] = made
		return made
	end
end

-- Machine de SA parcelle dont la zone contient `position` (celle au UsePoint le plus proche), ou nil.
local function ownMachineAt(position: Vector3): Machine?
	local best: Machine? = nil
	local bestDistance = math.huge
	for _, tag in { TREADMILL_TAG } do
		for _, model in CollectionService:GetTagged(tag) do
			local m = machineOf(model, tag)
			local plot = if m then m.plot else nil
			if m and plot and plot:GetAttribute(OWNER_ATTRIBUTE) == localPlayer.UserId and TrainingZone.inZone(m.zone, position) then
				local distance = (m.zone.usePoint.WorldPosition - position).Magnitude
				if distance < bestDistance then
					best, bestDistance = m, distance
				end
			end
		end
	end
	return best
end

-- Machine encore bloquée à `position` (même règle que TrainingService.blockedMachine), ou nil.
local function blockedMachine(position: Vector3, humanoid: Humanoid): Machine?
	local b = block
	if b == nil then
		return nil
	end
	local m = b.machine
	local push = b.push
	if push and m.model.Parent ~= nil then
		-- Cantin (24/12) : descendu en poussant de ce côté : bloquée tant qu'il n'a ni lâché ni fait demi-tour.
		if isMoving(humanoid) and humanoid.MoveDirection:Dot(push) > 0 then
			return m
		end
		b.push = nil
		b.armed = false
	end
	if m.model.Parent == nil or not TrainingZone.overZone(m.zone, position) then
		block = nil
		return nil
	end
	if not TrainingZone.inCore(m.zone, position) then
		b.armed = true
	elseif b.armed then
		block = nil
		return nil
	end
	return m
end

-- Montée prédite : en place, figé, animation tout de suite ; le serveur confirmera.
local function predict(m: Machine, humanoid: Humanoid, root: BasePart)
	current = m
	pendingAt = os.clock()
	mountedAt = pendingAt :: number
	if TrainingZone.moveExit() then
		crossedLeaveAt = nil
		net.Client.TrainTap:Fire() -- il remonte vraiment : le serveur débloque son tapis (TrainingService.onTap)
	end
	freeze(humanoid)
	local character = localPlayer.Character
	if character then
		character:PivotTo(TrainingZone.standingCFrame(m.zone.usePoint, humanoid, root))
	end
	root.AssemblyLinearVelocity = Vector3.zero
	moveReleased = not isMoving(humanoid)
	refresh()
end

-- a200 (Cantin, 2026-11-15) : le tapis où l'on est (prédit ou confirmé) vient d'être remplacé par sa variante
-- (MachineVariantService, à l'amélioration) : on passe sur le nouveau, de la même parcelle, sans rien couper,
-- comme le serveur (TrainingService.adopt) : suivi a180 repris (TrainingZone.adopt), animation et vitesse
-- gardées, replacé seulement si le UsePoint a bougé.
local function followSwap(m: Machine?, humanoid: Humanoid, root: BasePart)
	if m == nil then
		return
	end
	local here = current
	if here and here ~= m and here.plot == m.plot and not here.model:IsDescendantOf(workspace) then
		current = m
		TrainingZone.adopt(approach, m.zone)
		local target = TrainingZone.standingCFrame(m.zone.usePoint, humanoid, root)
		local character = localPlayer.Character
		if character and (target.Position - root.Position).Magnitude > SWAP_REPLACE_EPSILON then
			character:PivotTo(target)
		end
	end
end

-- Cantin (24/12) : place libre où poser le HumanoidRootPart à côté du tapis `m`, du côté où il pousse (sans déplacement : la
-- droite du tapis), sinon du côté libre le plus proche ; nil : aucune. Libre : un sol plat sous lui, rien de solide sur le trajet
-- (son tapis à part) ni à l'arrivée, ni la zone d'un autre tapis, ni la boutique d'une autre parcelle.
local function exitSpot(m: Machine, humanoid: Humanoid, root: BasePart): Vector3?
	local character = localPlayer.Character :: Model
	local from = root.Position
	local point = m.zone.usePoint.WorldCFrame
	local push = if isMoving(humanoid) then humanoid.MoveDirection else point.RightVector
	local first = (push * Vector3.new(1, 0, 1)).Unit
	local cast = RaycastParams.new()
	cast.FilterDescendantsInstances = { character, m.model }
	cast.RespectCanCollide = true
	cast.CollisionGroup = root.CollisionGroup
	local overlap = OverlapParams.new()
	overlap.FilterDescendantsInstances = { character }
	overlap.RespectCanCollide = true
	overlap.CollisionGroup = root.CollisionGroup

	local function reserved(spot: Vector3): boolean
		for _, model in CollectionService:GetTagged(TREADMILL_TAG) do
			local other = machineOf(model, TREADMILL_TAG)
			if other and other ~= m and TrainingZone.overZone(other.zone, spot) then
				return true
			end
		end
		for _, plot in CollectionService:GetTagged(PLOT_TAG) do
			local bounds = if plot ~= m.plot and plot:IsDescendantOf(workspace) then plot:FindFirstChild("Bounds") else nil
			if bounds and bounds:IsA("BasePart") then
				local p = bounds.CFrame:PointToObjectSpace(spot)
				if math.abs(p.X) <= bounds.Size.X / 2 and math.abs(p.Z) <= bounds.Size.Z / 2 then
					return true
				end
			end
		end
		return false
	end

	for _, degrees in EXIT_TURNS do
		local at = TrainingZone.exitPoint(m.zone, from, CFrame.Angles(0, math.rad(degrees), 0):VectorToWorldSpace(first))
		local top = Vector3.new(at.X, point.Position.Y + FLOOR_UP, at.Z)
		local floor = workspace:Raycast(top, Vector3.new(0, -FLOOR_UP - FLOOR_DOWN, 0), cast)
		if floor and floor.Normal.Y >= FLOOR_FLAT and floor.Material ~= Enum.Material.Water then
			local spot = floor.Position + Vector3.new(0, TrainingZone.standHeight(humanoid, root), 0)
			local body = CFrame.new(floor.Position + Vector3.new(0, BODY_LOW + BODY_SIZE.Y / 2, 0)) * point.Rotation
			if
				#workspace:GetPartBoundsInBox(body, BODY_SIZE, overlap) == 0
				and workspace:Blockcast(CFrame.new(from + Vector3.new(0, 0.5, 0)) * point.Rotation, SWEEP_SIZE, spot - from, cast) == nil
				and not reserved(spot)
			then
				return spot
			end
		end
	end
	return nil
end

-- Cantin (24/12) : le joueur quitte le tapis `m` de lui-même : ce tapis se bloque tant qu'il pousse du même côté, et le pas de
-- côté commence (advanceSlide). Interrupteur coupé : rien.
local function stepAside(m: Machine?)
	local humanoid, root = body()
	if m == nil or humanoid == nil or root == nil or not TrainingZone.moveExit() then
		return
	end
	block = { machine = m, armed = false, push = if isMoving(humanoid) then humanoid.MoveDirection.Unit else nil }
	local spot = exitSpot(m, humanoid, root)
	if spot then
		slide = { root = root, from = root.Position, to = spot, startedAt = os.clock(), last = root.Position }
	end
end

-- Pas de côté : une image de plus, du tapis au sol, en gardant son orientation ; à la fin, il marche dans la direction tenue.
local function advanceSlide(now: number, humanoid: Humanoid, root: BasePart)
	local s = slide
	local character = localPlayer.Character
	if s == nil then
		return
	end
	if character == nil or s.root ~= root or (root.Position - s.last).Magnitude > SLIDE_LOST then
		slide = nil
		return
	end
	local settings = treadmillConfig.MoveExit
	local t = math.min((now - s.startedAt) / settings.Time, 1)
	local at = s.from:Lerp(s.to, t) + Vector3.new(0, 4 * settings.Hop * t * (1 - t), 0)
	character:PivotTo(CFrame.lookAt(at, at + root.CFrame.LookVector * Vector3.new(1, 0, 1)))
	s.last = at
	if t < 1 then
		root.AssemblyLinearVelocity = (s.to - s.from) * Vector3.new(1, 0, 1) / settings.Time
	else
		slide = nil
		root.AssemblyLinearVelocity = humanoid.MoveDirection * humanoid.WalkSpeed
	end
end

-- Descente du tapis décidée ici (le joueur bouge) : le serveur est prévenu, tout est rendu tout de suite.
local function leaveTreadmill(now: number)
	if serverMachine ~= nil then
		leftAt = now -- jusqu'à la fin de séance du serveur
	else
		crossedLeaveAt = now -- montée prédite pas encore vue du serveur : elle peut encore arriver
	end
	pendingAt = nil
	blockCurrent()
	local left = current
	current = nil
	unfreeze()
	refresh()
	-- En dernier : tout l'état local est déjà à jour quand la fin de séance du serveur revient.
	net.Client.TrainLeave:Fire()
	stepAside(left)
end

local function onHeartbeat()
	local now = os.clock()
	local humanoid, root = body()
	-- Montée prédite sans réponse : refusée (ou perdue), on annule et on bloque comme le serveur.
	local since = pendingAt
	if since and serverMachine == nil and (humanoid == nil or now - since > PREDICT_TIMEOUT) then
		pendingAt = nil
		blockCurrent()
		current = nil
		unfreeze()
		refresh()
	end
	if humanoid == nil or root == nil then
		approach.lastPosition = nil
		approach.zone = nil
		slide = nil
		return
	end
	advanceSlide(now, humanoid, root)
	-- a180 : suivi à chaque image, même au tapis (comme le serveur) ; un tapis n'accueille que sur sa
	-- bande, entré par un de ses grands côtés.
	local position = root.Position
	local m = ownMachineAt(position)
	followSwap(m, humanoid, root)
	if not TrainingZone.track(approach, if m then m.zone else nil, position) and sideEntryOnly then
		m = nil
	end
	watchJumps(humanoid)
	local kind = machine
	if kind == "Treadmill" and TrainingZone.moveExit() then
		-- Cantin (24/12) : un saut après la montée, ou un déplacement repris (ou tenu HeldTime s) depuis la montée.
		local moving = isMoving(humanoid)
		if not moving then
			moveReleased = true
		end
		if
			jumpedAt > mountedAt + jumpSettle()
			or (moving and (moveReleased or now - mountedAt >= treadmillConfig.MoveExit.HeldTime))
		then
			leaveTreadmill(now)
			return
		end
		local anim = animation
		if anim then
			anim.PlayPlayer("TreadmillRun")
		end
		return
	elseif kind == "Treadmill" and TrainingZone.locked() then
		-- L-608 : bouger ne fait rien (figé sur la bande) ; un saut après la montée fait descendre.
		if jumpedAt > mountedAt + jumpSettle() then
			leaveTreadmill(now)
			return
		end
		local anim = animation
		if anim then
			anim.PlayPlayer("TreadmillRun")
		end
		return
	elseif kind == "Treadmill" then
		if not isMoving(humanoid) then
			moveReleased = true
		elseif moveReleased then
			leaveTreadmill(now)
			return
		end
		-- Boucle garantie : TreadmillRun rejoué s'il s'est arrêté (rien s'il joue déjà).
		local anim = animation
		if anim then
			anim.PlayPlayer("TreadmillRun")
		end
		return
	elseif kind ~= nil or leftAt ~= nil or serverMachine ~= nil then
		if TrainingZone.moveExit() then
			blockedMachine(position, humanoid) -- le joystick lâché en attendant le serveur compte
		end
		return
	end
	if humanoid.SeatPart ~= nil then
		return
	end
	local blockedOne = blockedMachine(position, humanoid)
	if m and m ~= blockedOne then
		predict(m, humanoid, root)
	end
end

local function onMachineChanged()
	local value = localPlayer:GetAttribute("TrainingMachine")
	local new: string? = if value == "Treadmill" then value else nil
	if new == serverMachine then
		return
	end
	serverMachine = new
	local now = os.clock()
	if new ~= nil then
		pendingAt = nil
		local humanoid, root = body()
		if current == nil and root then
			current = ownMachineAt(root.Position)
		end
		local crossed = crossedLeaveAt
		crossedLeaveAt = nil
		if new == "Treadmill" and crossed and now - crossed <= RESEND_WINDOW then
			-- Montée croisée avec une descente : il a déjà bougé, on redescend.
			leftAt = now
			net.Client.TrainLeave:Fire()
		elseif humanoid and frozen == nil then
			-- Mis en place par le serveur seul (variante du tapis…) : de quoi rendre la vitesse ensuite.
			mountedAt = now -- L-608 : un saut d'avant cette mise en place ne compte pas
			local base = localPlayer:GetAttribute("WalkSpeed")
			frozen = {
				humanoid = humanoid,
				walkSpeed = if humanoid.WalkSpeed > 0 then humanoid.WalkSpeed elseif type(base) == "number" then base else 16,
			}
			moveReleased = not isMoving(humanoid)
		end
	else
		-- Fin de séance du serveur : il rend lui-même vitesse et rotation (répliquées).
		local leaves = localPlayer:GetAttribute(LEAVES_ATTRIBUTE)
		if leftAt == nil then
			blockCurrent()
			if leaves ~= seenLeaves then
				stepAside(current) -- descente demandée par un autre écran (tuto) : la même
			end
		end
		seenLeaves = leaves
		leftAt = nil
		current = nil
		frozen = nil
	end
	refresh()
end

local function isTap(input: InputObject): boolean
	local inputType = input.UserInputType
	return inputType == Enum.UserInputType.MouseButton1
		or inputType == Enum.UserInputType.Touch
		or input.KeyCode == Enum.KeyCode.ButtonR2
end

local function onInputBegan(input: InputObject, gameProcessed: boolean)
	local kind = machine
	if gameProcessed or kind ~= "Treadmill" or not isTap(input) then
		return
	end
	sendTap(kind)
end

-- Nouveau personnage : plus rien de prédit ni de figé (le serveur finit la séance de l'ancien).
local function onCharacterAdded()
	pendingAt = nil
	current = nil
	frozen = nil
	block = nil
	slide = nil
	if approach then
		approach.lastPosition = nil
		approach.zone = nil
	end
	refresh()
end

function TrainingController.Start()
	local shared = ReplicatedStorage:WaitForChild("Shared")
	local training = require(shared:WaitForChild("Config"):WaitForChild("Training") :: ModuleScript) :: any
	TrainingZone = require(shared:WaitForChild("TrainingZone") :: ModuleScript) :: any
	approach = TrainingZone.newApproach()
	sideEntryOnly = training.Treadmill.SideEntryOnly ~= false
	limiters.Treadmill = newLimiter(training.Treadmill.MaxTapsPerSecond)
	treadmillConfig = training.Treadmill
	-- Peut attendre que le serveur ait créé les remotes.
	net = require(shared:WaitForChild("Net"):WaitForChild("Net") :: ModuleScript) :: any
	animation = loadAnimationController()

	-- Machines retirées (variante du tapis remplacée…) : leur zone est oubliée.
	for _, tag in { TREADMILL_TAG } do
		CollectionService:GetInstanceRemovedSignal(tag):Connect(function(model: Instance)
			known[model] = nil
		end)
	end
	localPlayer:GetAttributeChangedSignal("TrainingMachine"):Connect(onMachineChanged)
	localPlayer.CharacterAdded:Connect(onCharacterAdded)
	onMachineChanged()
	UserInputService.InputBegan:Connect(onInputBegan)
	RunService.Heartbeat:Connect(onHeartbeat)
end

return TrainingController
