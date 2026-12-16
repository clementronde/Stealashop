--!strict
-- ClientMotionController (client ; a595, audit réseau et fps L-561 et L-563) : joue chez ce joueur les mouvements que le
-- serveur ne réplique plus image par image (Shared/ClientMotion ; même méthode que le camion de l'événement). Rien de ce
-- qui compte ne se décide ici : solidité, coups, casse et fuite restent au serveur.
--
--   - Segment (mur de nuit, rideau d'un magasin PNJ ; objet taggé ClientMotion avec MotionAt) : de MotionFrom à MotionTo
--     en MotionTime s à partir de MotionAt (heure serveur), courbe MotionEase, puis posé à MotionTo (sa place sur le
--     serveur, qui l'y a mis dès le départ). Reçu après la fin (arrivée tardive, streaming) : rien à faire, il y est déjà.
--     Un nouveau mouvement remplace celui en cours ; une durée 0 l'arrête à l'arrivée.
--   - Chemin (fourgon blindé ; PathAt, PathTime, PathPoint_<i>) : pivot sur le chemin à vitesse constante selon l'heure
--     serveur (ClientMotion.FrameOnPath, le calcul du serveur). PathStop (posé à la casse, avant ExplodedAt) : posé une
--     fois à cette place, puis plus rien (l'explosion d'ArmoredVanController prend la suite). Déjà cassé à l'arrivée :
--     rien (le serveur l'a posé à sa place).
--
-- Sans objet taggé (interrupteurs VanClientMotion, NightWallClientMotion, ShutterClientMotion coupés) : rien ne bouge
-- ici. API : aucune.
--
-- Cantin 13/12 (portail de nuit parfois vu ouvert ou entrouvert, mais renvoi au spawn si on passe ; Features.NightWallClientSync
-- / …Dev) : Model:PivotTo déplace les pièces PRÉSENTES de l'écart entre la pose demandée et le pivot local du modèle. Une
-- pièce qui arrive pendant le mouvement (streaming Opportunistic : pièces du mur rechargées, joueur téléporté à sa boutique
-- à la tombée de la nuit par NightTeleportHome ; ou position du serveur reçue après le départ) arrive à sa place serveur
-- (l'arrivée) et reçoit quand même le reste du trajet : elle finit décalée de (arrivée − pose à son arrivée), jusqu'à toute
-- la hauteur de montée (le portail flotte, on passe dessous chez soi, le serveur renvoie). Allumé, pour le mur de nuit
-- (tag NightWall, Model) : chaque pièce garde sa place dans le modèle, relevée sur le pivot du modèle (que ce client ne
-- touche plus : c'est celui du serveur), et chaque image la pose en absolu à pose × place (BulkMoveTo) : une pièce arrivée
-- en route est juste. Rideaux et fourgon : inchangés. Coupé : comme avant.
--
-- Cantin 16/12 (Play DEV : mur en l'air la nuit, posé comme la nuit au jour suivant ; chez le client, pivot à sa place
-- de jour et toutes les pièces 24 studs trop haut) : la place relevée ici sur le pivot du modèle était fausse pour toujours
-- dès qu'elle était prise quand pivot et pièces ne dataient pas de la même pose du serveur (première tombée de la nuit :
-- pièces levées reçues avant le pivot, au moment où le tag ClientMotion arrive ; pivot jamais à jour et pièces rechargées).
-- Désormais la place de chaque pièce est celle que le serveur y a posée une fois (attribut MotionOffset,
-- ClientMotion.MarkOffsets, NightCycleService.registerWall) : elle arrive avec la pièce, quel que soit l'ordre. Une pièce
-- sans cet attribut n'est pas bougée ici (elle reste à sa place serveur).

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local EXPLODED_AT_ATTRIBUTE = "ExplodedAt" -- ArmoredVanService (comme ArmoredVanController)
local NIGHT_WALL_TAG = "NightWall" -- Contract/Tags (mur de nuit, NightCycleService)

type Segment = {
	From: CFrame,
	To: CFrame,
	StartedAt: number,
	Duration: number,
	Ease: string,
}

type PathWatch = {
	Points: { Vector3 },
	Length: number,
	StartedAt: number,
	Duration: number,
	Stopped: boolean,
}

local ClientMotionController = {}

local Motion: any = nil
local segments: { [PVInstance]: Segment } = {}
local paths: { [PVInstance]: PathWatch } = {}
local watched: { [PVInstance]: { RBXScriptConnection } } = {}
-- NightWallClientSync : pièces présentes de chaque mur suivi (leur place : attribut MotionOffset posé par le serveur).
local syncOn = false
local places: { [PVInstance]: { [BasePart]: true } } = {}

-- Pose `target` à `pose` : en absolu pièce par pièce pour un mur suivi (NightWallClientSync), sinon PivotTo (comme avant).
local function place(target: PVInstance, pose: CFrame)
	local list = places[target]
	if list == nil then
		target:PivotTo(pose)
		return
	end
	local parts: { BasePart } = {}
	local frames: { CFrame } = {}
	for part in list do
		local offset = part:GetAttribute(Motion.OffsetAttribute)
		if typeof(offset) == "CFrame" then
			table.insert(parts, part)
			table.insert(frames, pose * offset)
		end
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

local function readSegment(target: PVInstance)
	local from = target:GetAttribute(Motion.FromAttribute)
	local to = target:GetAttribute(Motion.ToAttribute)
	local at = target:GetAttribute(Motion.AtAttribute)
	local duration = target:GetAttribute(Motion.TimeAttribute)
	local ease = target:GetAttribute(Motion.EaseAttribute)
	if typeof(from) ~= "CFrame" or typeof(to) ~= "CFrame" or type(at) ~= "number" or type(duration) ~= "number" then
		return
	end
	if duration <= 0 or Workspace:GetServerTimeNow() >= at + duration then
		if segments[target] then
			segments[target] = nil
			place(target, to) -- mouvement local arrêté : à sa place serveur
		end
		return
	end
	segments[target] = {
		From = from,
		To = to,
		StartedAt = at,
		Duration = duration,
		Ease = if type(ease) == "string" then ease else "Linear",
	}
end

local function readPath(target: PVInstance)
	local stop = target:GetAttribute(Motion.PathStopAttribute)
	if stop ~= nil or target:GetAttribute(EXPLODED_AT_ATTRIBUTE) ~= nil then
		local watch = paths[target]
		if watch and not watch.Stopped then
			watch.Stopped = true
			if typeof(stop) == "CFrame" then
				target:PivotTo(stop)
			end
		end
		return
	end
	if paths[target] then
		return
	end
	local count = target:GetAttribute(Motion.PathCountAttribute)
	local at = target:GetAttribute(Motion.PathAtAttribute)
	local duration = target:GetAttribute(Motion.PathTimeAttribute)
	if type(count) ~= "number" or count < 2 or type(at) ~= "number" or type(duration) ~= "number" or duration <= 0 then
		return
	end
	local points: { Vector3 } = {}
	for index = 1, count do
		local point = target:GetAttribute(`{Motion.PathPointPrefix}{index}`)
		if typeof(point) ~= "Vector3" then
			return
		end
		table.insert(points, point)
	end
	paths[target] = {
		Points = points,
		Length = Motion.PathLength(points),
		StartedAt = at,
		Duration = duration,
		Stopped = false,
	}
end

local function untrack(instance: Instance)
	local target = instance :: PVInstance
	segments[target] = nil
	paths[target] = nil
	places[target] = nil
	local list = watched[target]
	if list then
		watched[target] = nil
		for _, connection in list do
			connection:Disconnect()
		end
	end
end

local function track(instance: Instance)
	if not instance:IsA("PVInstance") or watched[instance :: PVInstance] then
		return
	end
	local target = instance :: PVInstance
	watched[target] = {
		target:GetAttributeChangedSignal(Motion.AtAttribute):Connect(function()
			readSegment(target)
		end),
		target:GetAttributeChangedSignal(Motion.PathStopAttribute):Connect(function()
			readPath(target)
		end),
		target:GetAttributeChangedSignal(EXPLODED_AT_ATTRIBUTE):Connect(function()
			readPath(target)
		end),
		target:GetAttributeChangedSignal(Motion.PathAtAttribute):Connect(function()
			readPath(target)
		end),
	}
	if syncOn and target:IsA("Model") and CollectionService:HasTag(target, NIGHT_WALL_TAG) then
		-- Pièces présentes, tenues à jour (streaming) ; leur place se lit sur elles (MotionOffset), jamais sur le pivot.
		local list: { [BasePart]: true } = {}
		places[target] = list
		for _, descendant in target:GetDescendants() do
			if descendant:IsA("BasePart") then
				list[descendant] = true
			end
		end
		table.insert(
			watched[target],
			target.DescendantAdded:Connect(function(descendant: Instance)
				if descendant:IsA("BasePart") then
					list[descendant] = true
				end
			end)
		)
		table.insert(
			watched[target],
			target.DescendantRemoving:Connect(function(descendant: Instance)
				if descendant:IsA("BasePart") then
					list[descendant] = nil
				end
			end)
		)
	end
	readSegment(target)
	readPath(target)
end

local function onFrame()
	if next(segments) == nil and next(paths) == nil then
		return
	end
	local now = Workspace:GetServerTimeNow()
	for target, segment in segments do
		place(target, Motion.PoseAt(segment, now))
		if now >= segment.StartedAt + segment.Duration then
			segments[target] = nil
		end
	end
	for target, watch in paths do
		if not watch.Stopped then
			local t = math.clamp((now - watch.StartedAt) / watch.Duration, 0, 1)
			target:PivotTo(Motion.FrameOnPath(watch.Points, t * watch.Length))
		end
	end
end

function ClientMotionController.Start()
	local module = Shared:WaitForChild("ClientMotion", 10)
	if module == nil or not module:IsA("ModuleScript") then
		warn("[ClientMotionController] Shared/ClientMotion absent : mouvements joués par le serveur seulement")
		return
	end
	Motion = require(module :: ModuleScript) :: any
	pcall(function()
		local config = Shared:WaitForChild("Config")
		local isDev = false
		pcall(function()
			isDev = (require(config:WaitForChild("ProductIds") :: any) :: any).IsDev == true
		end)
		syncOn = Motion.Enabled(require(config:WaitForChild("Features") :: any) :: any, "NightWallClientSync", isDev)
	end)
	for _, instance in CollectionService:GetTagged(Motion.Tag) do
		track(instance)
	end
	CollectionService:GetInstanceAddedSignal(Motion.Tag):Connect(track)
	CollectionService:GetInstanceRemovedSignal(Motion.Tag):Connect(untrack)
	RunService.Heartbeat:Connect(onFrame)
end

return ClientMotionController
