--!strict
-- ClientMotion (a595, audit réseau et fps L-561 et L-563) : un mouvement joué par chaque client au lieu d'être répliqué
-- image par image. Même méthode que le camion de l'événement (TruckEventService / TruckController) : le serveur pose
-- l'heure et le chemin, chaque client anime ; ce qui compte (solidité, coups, casse) reste au serveur.
--
-- Deux formes, sur l'objet qui bouge (Model ou BasePart), qui reçoit le tag ClientMotion (posé par le code,
-- Contract/Tags.CodeTags) ; ClientMotionController (client) les joue :
--   - Segment (mur de nuit, rideau d'un magasin) : attributs MotionFrom et MotionTo (pivots, CFrame), MotionAt (heure
--     serveur du départ), MotionTime (s) et MotionEase (« Linear », « QuadIn », « QuadOut »). Le serveur pose les
--     attributs PUIS met l'objet tout de suite à l'arrivée (une seule réplication de ses pièces, au lieu d'une par
--     image) : il est donc solide ou ouvert, côté serveur, dès le départ du mouvement. Une durée 0 : saut immédiat
--     (arrête aussi un mouvement que les clients jouaient encore).
--   - Chemin (fourgon blindé) : attributs PathAt (heure serveur du départ), PathTime (s), PathCount et PathPoint_<i>
--     (Vector3, au sol), et PathStop (CFrame, pivot où il s'est arrêté, posé à la casse). Le pivot suit FrameOnPath
--     (même calcul que ArmoredVanService), l'avant (−Z) dans le sens du trajet, à vitesse constante.
--
-- API (serveur et client) :
--   ClientMotion.Start(target, from, to, duration, ease) -> Segment   (serveur) pose le segment et saute à l'arrivée
--   ClientMotion.PoseAt(segment, serverNow) -> CFrame                 pose vue à cette heure serveur
--   ClientMotion.Eased(alpha, ease) -> number
--   ClientMotion.PathLength(points) -> number
--   ClientMotion.FrameOnPath(points, distance) -> CFrame
--   ClientMotion.Enabled(features, name, isDev) -> boolean            Features[name], ou Features[name .. "Dev"] en DEV
--   ClientMotion.MarkOffsets(model)                                   (serveur) place de chaque pièce (MotionOffset)

local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

export type Ease = string -- "Linear" | "QuadIn" | "QuadOut"

export type Segment = {
	From: CFrame,
	To: CFrame,
	StartedAt: number, -- heure serveur
	Duration: number,
	Ease: Ease,
}

local ClientMotion = {}

ClientMotion.Tag = "ClientMotion"
ClientMotion.FromAttribute = "MotionFrom"
ClientMotion.ToAttribute = "MotionTo"
ClientMotion.AtAttribute = "MotionAt"
ClientMotion.TimeAttribute = "MotionTime"
ClientMotion.EaseAttribute = "MotionEase"
ClientMotion.PathAtAttribute = "PathAt"
ClientMotion.PathTimeAttribute = "PathTime"
ClientMotion.PathCountAttribute = "PathCount"
ClientMotion.PathPointPrefix = "PathPoint_"
ClientMotion.PathStopAttribute = "PathStop"
ClientMotion.OffsetAttribute = "MotionOffset" -- Cantin 16/12 (NightWallClientSync) : sur chaque pièce, voir MarkOffsets

function ClientMotion.Enabled(features: any, name: string, isDev: boolean): boolean
	return features[name] == true or (features[name .. "Dev"] == true and isDev)
end

function ClientMotion.Eased(alpha: number, ease: Ease): number
	local a = math.clamp(alpha, 0, 1)
	if ease == "QuadIn" then
		return TweenService:GetValue(a, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	elseif ease == "QuadOut" then
		return TweenService:GetValue(a, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	end
	return a
end

function ClientMotion.PoseAt(segment: Segment, serverNow: number): CFrame
	if segment.Duration <= 0 then
		return segment.To
	end
	local alpha = (serverNow - segment.StartedAt) / segment.Duration
	if alpha >= 1 then
		return segment.To
	end
	return segment.From:Lerp(segment.To, ClientMotion.Eased(alpha, segment.Ease))
end

-- Serveur : pose le segment sur `target` (attributs, tag) puis le met à l'arrivée.
function ClientMotion.Start(target: PVInstance, from: CFrame, to: CFrame, duration: number, ease: Ease): Segment
	local segment: Segment = {
		From = from,
		To = to,
		StartedAt = Workspace:GetServerTimeNow(),
		Duration = math.max(duration, 0),
		Ease = ease,
	}
	target:SetAttribute(ClientMotion.FromAttribute, from)
	target:SetAttribute(ClientMotion.ToAttribute, to)
	target:SetAttribute(ClientMotion.TimeAttribute, segment.Duration)
	target:SetAttribute(ClientMotion.EaseAttribute, ease)
	target:SetAttribute(ClientMotion.AtAttribute, segment.StartedAt) -- en dernier : le client relit tout à ce signal
	if not CollectionService:HasTag(target, ClientMotion.Tag) then
		CollectionService:AddTag(target, ClientMotion.Tag)
	end
	target:PivotTo(to)
	return segment
end

-- Serveur, une fois, objet encore à sa place (Cantin 16/12, NightWallClientSync) : pose sur chaque pièce de `target`
-- (attribut MotionOffset) sa place dans le modèle, relevée sur le pivot du serveur. Elle ne change plus (le modèle bouge
-- d'un bloc) et arrive chez le client avec la pièce : le client ne la déduit plus du pivot et des positions qu'il a reçus,
-- qui peuvent dater de deux poses différentes (ordre de réplication, streaming).
function ClientMotion.MarkOffsets(target: Model)
	local pivot = target:GetPivot()
	for _, descendant in target:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant:SetAttribute(ClientMotion.OffsetAttribute, pivot:ToObjectSpace(descendant.CFrame))
		end
	end
end

function ClientMotion.PathLength(points: { Vector3 }): number
	local length = 0
	for i = 2, #points do
		length += (points[i] - points[i - 1]).Magnitude
	end
	return length
end

-- Pivot à la distance `distance` du début du chemin, avant (−Z) dans le sens du trajet (même calcul que
-- ArmoredVanService.frameAt).
function ClientMotion.FrameOnPath(points: { Vector3 }, distance: number): CFrame
	local left = math.max(distance, 0)
	for i = 2, #points do
		local a, b = points[i - 1], points[i]
		local segment = (b - a).Magnitude
		if left <= segment or i == #points then
			local t = if segment > 0 then math.clamp(left / segment, 0, 1) else 0
			local position = a:Lerp(b, t)
			local ahead = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
			if ahead.Magnitude < 1e-3 then
				return CFrame.new(position)
			end
			return CFrame.lookAt(position, position + ahead.Unit)
		end
		left -= segment
	end
	return CFrame.new(points[1])
end

return ClientMotion
