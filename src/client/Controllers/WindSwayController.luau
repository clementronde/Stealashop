--!strict
-- WindSwayController (client ; liaison L-322 point (b), contrat de Clément accepté le 25/11 ; repris de la branche
-- agents/a464, commit 98986e43, jamais fusionnée) : les arbres, buissons et fleurs du hub balancent au vent. Visuel
-- seulement, chez chaque joueur : rien n'est envoyé au serveur, ni collision ni Anchored ne changent, aucun Tween.
--
-- Contrat : un Model taggé WindSway, attribut SwayAngle (degrés), parties mobiles Sway_* (Model au pivot en bas au
-- centre, ou une pièce : pivot au centre de sa face du bas) ; le reste (Base, Stem, Trunk) ne bouge pas. Une partie dont
-- une pièce n'est pas ancrée, ou a CanCollide, CanTouch ou CanQuery, reste fixe.
-- Relevé de la place DEV du 22/12 (Edit) : 389 modèles, 793 parties Sway_*, 6 067 pièces, toutes conformes, toutes dans
-- Map/Hub/Garden/Decor. Tout animer coûterait trop cher : d'où les plafonds plus bas.
--
-- Mouvement (réglages de GardenVFX.lua, livré par Clément comme référence) : chaque partie penche autour de son pivot dans
-- le sens du vent (Workspace.GlobalWind s'il souffle), avec un petit balancement en travers ; une crête de vent passe sur la
-- pelouse. La pose est calculée depuis l'heure et la pose de repos, jamais ajoutée image après image : aucune dérive.
-- L'amplitude tombe à zéro au bord de la portée : aucun saut quand un modèle entre ou sort du lot.
--
-- Coût : une seule boucle (Heartbeat).
--   - toutes les REFRESH s : les modèles à MAX_DISTANCE studs au plus de la caméra, pas derrière elle, les plus proches
--     d'abord, tant que le total des pièces tient dans MAX_PARTS ; les autres reprennent leur pose de repos, une fois ;
--   - STEP_RATE poses par seconde au plus, toutes les pièces dans un seul Workspace:BulkMoveTo ; loin du hub, rien.
-- Coupé (tout revient au repos) : petit appareil (PreferredInput tactile : téléphone, tablette) ; appareil faible, effets
-- visuels coupés ou qualité graphique réglée bas (ShatterController.IsLowEnd). Après une coupure, REST_AFTER_LOW s sans
-- faiblesse avant de repartir, pour ne pas clignoter autour du seuil.
--
-- Mesure en jeu : étiquette « WindSway » du MicroProfiler, et GetStats().
-- Interrupteur : Features.WindSway / WindSwayDev, lu au démarrage ; coupé, ce contrôleur ne fait rien.
--
-- API (client) : WindSwayController.GetStats() -> { Tracked, Animated, Parts, Running, AvgMs }

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures")) :: any

local SWITCH = "WindSway"
local TAG = "WindSway" -- Contract/Tags
local ANGLE_ATTRIBUTE = "SwayAngle" -- degrés, posé par Clément
local PIECE_PREFIX = "Sway_"

-- Coût (V0, à régler sur appareil).
local MAX_DISTANCE = 60 -- studs caméra-modèle
local MAX_PARTS = 400 -- pièces déplacées au plus par pose
local STEP_RATE = 30 -- poses par seconde
local REFRESH = 0.5 -- secondes entre deux choix des modèles
local BEHIND = 8 -- studs derrière la caméra à partir desquels un modèle n'est plus animé
local REST_AFTER_LOW = 20 -- secondes
-- Mouvement (GardenVFX.lua).
local DEFAULT_ANGLE = 3 -- degrés, sans SwayAngle
local MAX_ANGLE = 15 -- V0 : degrés, SwayAngle plus grand (faute de frappe) ramené ici
local MAX_TILT = math.rad(6) -- inclinaison la plus forte, rafale comprise
local CROSS = 0.3 -- part du balancement en travers
local WAVE_LENGTH = 48 -- studs entre deux crêtes de vent
local PIECE_PHASE = 0.55 -- radians de décalage entre deux parties d'un modèle
local OMEGA = 2 * math.pi / 3 -- un aller-retour en 3 s
local OMEGA_CROSS = OMEGA * 1.37
local GUST_BASE, GUST_RANGE, GUST_SPEED = 0.8, 0.5, 0.11
local DEFAULT_WIND = Vector3.new(1, 0, 0.3)
local MIN_GLOBAL_WIND = 0.1 -- studs/s à plat
local FADE_DISTANCE = 15 -- V0 : studs avant le bord de la portée où l'amplitude baisse
local FADE_STEP = 0.05 -- V0 : part d'amplitude gagnée ou perdue par pose

type Piece = {
	Parts: { BasePart },
	Rest: { CFrame }, -- pose de chaque pièce dans le repère du pivot
	Pivot: CFrame,
	Axis: Vector3, -- axe (repère du pivot) qui penche la partie dans le sens du vent
	Cross: Vector3, -- axe (repère du pivot) qui la penche en travers
	Phase: number,
}

type Record = {
	Model: Model,
	Pieces: { Piece },
	Position: Vector3,
	Angle: number, -- radians
	PartCount: number,
	Distance: number,
	Target: number, -- 0 à 1 : amplitude voulue selon la distance
	Fade: number, -- 0 à 1 : amplitude du moment
	Chosen: boolean,
}

export type Stats = { Tracked: number, Animated: number, Parts: number, Running: boolean, AvgMs: number }

local WindSwayController = {}

local records: { [Instance]: Record } = {}
local active: { Record } = {}
local parts: { BasePart } = {}
local poses: { CFrame } = {}
local wind = DEFAULT_WIND.Unit
local started = false
local paused = false
local lowUntil = 0 -- os.clock()
local sinceRefresh, sinceStep = math.huge, 0
local lastParts, spent, steps = 0, 0, 0
local shatter: any = nil

-- Relevé ---------------------------------------------------------------------------------------------

local function movable(part: BasePart): boolean
	return part.Anchored and not part.CanCollide and not part.CanTouch and not part.CanQuery
end

local function pieceOf(child: Instance): Piece?
	local list: { BasePart } = {}
	local pivot: CFrame
	if child:IsA("BasePart") then
		local part = child :: BasePart
		list[1] = part
		pivot = part.CFrame * CFrame.new(0, -part.Size.Y / 2, 0)
	elseif child:IsA("Model") then
		pivot = (child :: Model):GetPivot()
		for _, descendant in child:GetDescendants() do
			if descendant:IsA("BasePart") then
				table.insert(list, descendant)
			end
		end
	else
		return nil
	end
	local rest: { CFrame } = {}
	for index, part in list do
		if not movable(part) then
			return nil
		end
		rest[index] = pivot:ToObjectSpace(part.CFrame)
	end
	if #list == 0 then
		return nil
	end
	return { Parts = list, Rest = rest, Pivot = pivot, Axis = Vector3.zero, Cross = Vector3.zero, Phase = 0 }
end

-- Axes et décalages de chaque partie pour le sens du vent du moment.
local function aim(record: Record)
	local along = Vector3.new(wind.Z, 0, -wind.X) -- haut × vent : pencher vers le vent
	local crest = -2 * math.pi * record.Position:Dot(wind) / WAVE_LENGTH
	for index, piece in record.Pieces do
		piece.Axis = piece.Pivot:VectorToObjectSpace(along)
		piece.Cross = piece.Pivot:VectorToObjectSpace(wind)
		piece.Phase = crest + index * PIECE_PHASE
	end
end

local function track(instance: Instance)
	if records[instance] ~= nil or not instance:IsA("Model") or not instance:IsDescendantOf(Workspace) then
		return
	end
	local pieces: { Piece } = {}
	local count = 0
	for _, child in instance:GetChildren() do
		if string.sub(child.Name, 1, #PIECE_PREFIX) == PIECE_PREFIX then
			local piece = pieceOf(child)
			if piece then
				table.insert(pieces, piece)
				count += #piece.Parts
			end
		end
	end
	if count == 0 then
		return
	end
	local angle = instance:GetAttribute(ANGLE_ATTRIBUTE)
	if type(angle) ~= "number" or angle ~= angle then
		angle = DEFAULT_ANGLE
	end
	local record: Record = {
		Model = instance :: Model,
		Pieces = pieces,
		Position = (instance :: Model):GetPivot().Position,
		Angle = math.rad(math.clamp(angle :: number, 0, MAX_ANGLE)),
		PartCount = count,
		Distance = math.huge,
		Target = 0,
		Fade = 0,
		Chosen = false,
	}
	aim(record)
	records[instance] = record
end

-- Poses ------------------------------------------------------------------------------------------------

local function flush(count: number)
	if count > 0 then
		Workspace:BulkMoveTo(parts, poses, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- Ajoute les poses de `record` à la liste du BulkMoveTo ; time nil : la pose de repos.
local function pose(record: Record, time: number?, gust: number, count: number): number
	local amplitude = record.Angle * gust * record.Fade
	for _, piece in record.Pieces do
		local frame = piece.Pivot
		if time ~= nil and amplitude > 0 then
			local lean = piece.Axis * (amplitude * math.sin(OMEGA * time + piece.Phase))
				+ piece.Cross * (amplitude * CROSS * math.sin(OMEGA_CROSS * time + piece.Phase * 1.7))
			local tilt = lean.Magnitude
			if tilt > 1e-5 then
				frame *= CFrame.fromAxisAngle(lean / tilt, math.min(tilt, MAX_TILT))
			end
		end
		local rest = piece.Rest
		for index, part in piece.Parts do
			count += 1
			parts[count] = part
			poses[count] = frame * rest[index]
		end
	end
	return count
end

local function rest(list: { Record })
	table.clear(parts)
	table.clear(poses)
	local count = 0
	for _, record in list do
		record.Fade = 0
		if record.Model:IsDescendantOf(Workspace) then
			count = pose(record, nil, 0, count)
		end
	end
	flush(count)
end

local function untrack(instance: Instance)
	local record = records[instance]
	if record == nil then
		return
	end
	records[instance] = nil
	local index = table.find(active, record)
	if index then
		table.remove(active, index)
		rest({ record }) -- tag retiré d'un modèle resté là : il reprend sa pose ; parti : rien
	end
end

-- Choix ------------------------------------------------------------------------------------------------

local function choose(camera: Camera): { Record }
	local from, look = camera.CFrame.Position, camera.CFrame.LookVector
	local near: { Record } = {}
	for _, record in records do
		local offset = record.Position - from
		local distance = offset.Magnitude
		if distance <= MAX_DISTANCE and offset:Dot(look) >= -BEHIND then
			record.Distance = distance
			table.insert(near, record)
		end
	end
	table.sort(near, function(a: Record, b: Record): boolean
		return a.Distance < b.Distance
	end)
	local chosen: { Record } = {}
	local total = 0
	local reach = MAX_DISTANCE
	for _, record in near do
		if total + record.PartCount > MAX_PARTS then
			reach = record.Distance -- le premier refusé borne la portée
			break
		end
		total += record.PartCount
		table.insert(chosen, record)
	end
	for _, record in chosen do
		record.Target = math.clamp((reach - record.Distance) / FADE_DISTANCE, 0, 1)
	end
	return chosen
end

local function windNow(): Vector3
	local global = Workspace.GlobalWind
	local flat = Vector3.new(global.X, 0, global.Z)
	return if flat.Magnitude > MIN_GLOBAL_WIND then flat.Unit else DEFAULT_WIND.Unit
end

local function smallDevice(): boolean
	local ok, touch = pcall(function(): boolean
		return UserInputService.PreferredInput == Enum.PreferredInput.Touch
	end)
	return ok and touch
end

local function lowEnd(): boolean
	if shatter == nil then
		return false
	end
	local ok, low = pcall(shatter.IsLowEnd)
	return ok and low == true
end

local function refresh()
	local now = os.clock()
	if lowEnd() then
		lowUntil = now + REST_AFTER_LOW
	end
	paused = now < lowUntil or smallDevice()
	local camera = Workspace.CurrentCamera
	local chosen: { Record } = if paused or camera == nil then {} else choose(camera)
	local direction = windNow()
	if not direction:FuzzyEq(wind, 1e-3) then
		wind = direction
		for _, record in records do
			aim(record)
		end
	end
	for _, record in chosen do
		record.Chosen = true
	end
	local leaving: { Record } = {}
	for _, record in active do
		if not record.Chosen then
			table.insert(leaving, record)
		end
	end
	for _, record in chosen do
		record.Chosen = false
	end
	active = chosen
	if #leaving > 0 then
		rest(leaving)
	end
end

local function step()
	table.clear(parts)
	table.clear(poses)
	local time = os.clock()
	local gust = GUST_BASE + GUST_RANGE * math.clamp(math.noise(time * GUST_SPEED, 3.7) + 0.5, 0, 1)
	local count = 0
	for _, record in active do
		record.Fade += math.clamp(record.Target - record.Fade, -FADE_STEP, FADE_STEP)
		count = pose(record, time, gust, count)
	end
	flush(count)
	lastParts = count
end

local function onHeartbeat(deltaTime: number)
	sinceRefresh += deltaTime
	sinceStep += deltaTime
	local due = #active > 0 and sinceStep >= 1 / STEP_RATE - 1e-3
	if sinceRefresh < REFRESH and not due then
		return
	end
	debug.profilebegin("WindSway")
	local begin = os.clock()
	if sinceRefresh >= REFRESH then
		sinceRefresh = 0
		refresh()
	end
	if due then
		sinceStep = 0
		step()
		steps += 1
	end
	spent += os.clock() - begin
	debug.profileend()
end

function WindSwayController.GetStats(): Stats
	local tracked = 0
	for _ in records do
		tracked += 1
	end
	return {
		Tracked = tracked,
		Animated = #active,
		Parts = if #active > 0 then lastParts else 0,
		Running = started and not paused,
		AvgMs = if steps > 0 then spent / steps * 1000 else 0, -- par pose, choix compris
	}
end

function WindSwayController.Start()
	if started or LiveFeatures.On(SWITCH) ~= true then
		return
	end
	started = true
	local module = script.Parent:FindFirstChild("ShatterController")
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		if ok and type(result) == "table" and type((result :: any).IsLowEnd) == "function" then
			shatter = result
		end
	end
	CollectionService:GetInstanceAddedSignal(TAG):Connect(function(instance: Instance)
		task.defer(track, instance) -- modèles Atomic : les enfants arrivent avec eux ; defer par prudence
	end)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(untrack)
	for _, instance in CollectionService:GetTagged(TAG) do
		track(instance)
	end
	RunService.Heartbeat:Connect(onHeartbeat)
end

return WindSwayController
