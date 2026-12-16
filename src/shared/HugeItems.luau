--!strict
-- HugeItems (Cantin, 29/11 ; objets énormes de la variante A, Config/Weight.HugeSize : Features.HugeWeightSize ou
-- HugeWeightSizeDev) : règles communes au serveur et au client, sans état. Coupé (HugeSize faux) : tout comme avant
-- (GrabDistance rend la distance à `anchor`, CeilingAbove rend nil, FitUnderCeiling ne fait rien).
--
--   HugeItems.On() -> boolean
--   HugeItems.ClosestPoint(point, cf, size) -> Vector3     point de la boîte orientée (cf, size) le plus proche de point
--   HugeItems.BoxDistance(point, cf, size) -> number       distance à ce point (0 dans la boîte)
--   HugeItems.GrabOn() -> boolean                          On(), ou Features.BigItemPrompt (Shared/BigItemPrompt, Cantin
--       11/12) : la prise à la boîte (IsLarge, GrabDistance, FollowPoint) vaut aussi sans HugeSize ; le plafond suit On()
--   HugeItems.IsLarge(size) -> boolean                     GrabOn() et un côté d'au moins Weight.GrabBoxFrom studs
--   HugeItems.GrabDistance(point, anchor, cf?, size?) -> number
--       bug 4 : distance de prise. Gros objet (IsLarge) : à sa boîte, d'où qu'on vienne ; sinon (petit objet, boîte
--       inconnue ou coupé) : à `anchor` (le pied ou le présentoir), comme avant. Jamais plus que la distance à `anchor`.
--       Cantin 16/12 (Features.HugeGrabNearFoot, Shared/BigItemPrompt.GrabPoint) : la boîte réduite à
--       Weight.GrabBoxMaxSide studs de côté autour du pied de l'objet ; coupé (ou sans BigItemPrompt) : la boîte entière.
--   HugeItems.IsItemPart(part) -> boolean                 un ancêtre Model de la pièce a l'attribut ItemUid (un objet)
--   HugeItems.CeilingFactor(height, room) -> number
--       bug 3 : réduction (≤ 1) pour qu'un objet dont le haut est à `height` studs au-dessus de son pied tienne sous
--       un plafond à `room` studs du pied, moins Weight.CeilingMargin. 1 s'il tient déjà, ou si l'une des deux
--       mesures n'est pas un nombre > 0 (ou si la place sous le plafond est nulle : on ne fait pas disparaître l'objet).
--   HugeItems.CeilingAbove(plot, origin) -> number?
--       bug 3 : hauteur (studs) du plafond direct au-dessus de `origin`, dans `plot` seulement : rayon vers le haut
--       (Weight.CeilingRayLength), qui passe à travers les pièces invisibles (Transparency ≥ 1 : Bounds, volumes),
--       les pièces d'un objet (un ancêtre Model a l'attribut ItemUid) et tout ce qui est à moins de
--       Weight.CeilingMinHeight du pied. nil : coupé, ou aucun plafond.
--   HugeItems.FollowPoint(point, model, root) -> RBXScriptConnection?
--       bug 4, client : l'Attachment de l'invite d'un gros objet suit le point de sa boîte le plus proche du perso.
--   HugeItems.FitUnderCeiling(model, pivot, plot, extra?) -> number
--       bug 3 : réduit `model` (déjà posé à `pivot`, son pied) pour que son haut reste sous ce plafond ; `extra` : marge
--       de plus (flottement d'un présentoir). Renvoie le facteur appliqué (1 = rien). Sans yield, protégé.

local Workspace = game:GetService("Workspace")

local Weight = require(script.Parent.Config.Weight)

local HugeItems = {}

local MAX_HITS = 16 -- rayons enchaînés au plus (pièces traversées)

local function finite(x: any): boolean
	return type(x) == "number" and x == x and x > -math.huge and x < math.huge
end

function HugeItems.On(): boolean
	return Weight.HugeSize == true
end

function HugeItems.ClosestPoint(point: Vector3, cf: CFrame, size: Vector3): Vector3
	local p = cf:PointToObjectSpace(point)
	local h = size / 2
	return (cf:PointToWorldSpace(Vector3.new(math.clamp(p.X, -h.X, h.X), math.clamp(p.Y, -h.Y, h.Y), math.clamp(p.Z, -h.Z, h.Z))))
end

function HugeItems.BoxDistance(point: Vector3, cf: CFrame, size: Vector3): number
	return (HugeItems.ClosestPoint(point, cf, size) - point).Magnitude
end

-- Cantin 11/12 (Features.BigItemPrompt) : Shared/BigItemPrompt, chargé protégé (absent d'un faux arbre de banc : coupé).
local BigItemPrompt: any = (function(): any
	local found = script.Parent:FindFirstChild("BigItemPrompt")
	if found == nil then
		return nil
	end
	local ok, module = pcall(require, found :: any)
	return if ok and type(module) == "table" then module else nil
end)()

function HugeItems.GrabOn(): boolean
	return HugeItems.On() or (BigItemPrompt ~= nil and BigItemPrompt.On() == true)
end

function HugeItems.IsLarge(size: Vector3?): boolean
	if not HugeItems.GrabOn() or typeof(size) ~= "Vector3" then
		return false
	end
	local s = size :: Vector3
	local side = math.max(s.X, s.Y, s.Z)
	return finite(side) and side >= Weight.GrabBoxFrom
end

function HugeItems.GrabDistance(point: Vector3, anchor: Vector3, cf: CFrame?, size: Vector3?): number
	local direct = (point - anchor).Magnitude
	if cf == nil or not HugeItems.IsLarge(size) then
		return direct
	end
	local ok, box = pcall(function(): number
		if BigItemPrompt ~= nil and BigItemPrompt.NearFootOn() == true then
			return (BigItemPrompt.GrabPoint(point, cf :: CFrame, size :: Vector3, true) - point).Magnitude
		end
		return HugeItems.BoxDistance(point, cf :: CFrame, size :: Vector3)
	end)
	if ok and finite(box) then
		return math.min(direct, box)
	end
	return direct
end

function HugeItems.CeilingFactor(height: number, room: number): number
	if not finite(height) or not finite(room) or height <= 0 or room <= 0 then
		return 1
	end
	local free = room - Weight.CeilingMargin
	if free <= 0 or height <= free then
		return 1
	end
	return free / height
end

-- La pièce appartient-elle à un objet (exposé, posé, en main : un ancêtre Model a l'attribut ItemUid) ?
local function isItemPart(part: Instance): boolean
	local node = part.Parent
	while node ~= nil and node ~= Workspace do
		if node:IsA("Model") and node:GetAttribute("ItemUid") ~= nil then
			return true
		end
		node = node.Parent
	end
	return false
end
HugeItems.IsItemPart = isItemPart

function HugeItems.CeilingAbove(plot: Instance, origin: Vector3): number?
	if not HugeItems.On() then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { plot }
	local length = Weight.CeilingRayLength
	local from = origin
	for _ = 1, MAX_HITS do
		local travelled = from.Y - origin.Y
		local left = length - travelled
		if left <= 0 then
			return nil
		end
		local result = Workspace:Raycast(from, Vector3.new(0, left, 0), params)
		if result == nil then
			return nil
		end
		local part = result.Instance
		local height = result.Position.Y - origin.Y
		local skip = height < Weight.CeilingMinHeight
			or (part:IsA("BasePart") and (part :: BasePart).Transparency >= 1)
			or isItemPart(part)
		if not skip then
			return height
		end
		-- Pièce traversée : on repart juste au-dessus de son haut (pas seulement du point touché : un rayon parti de
		-- l'intérieur d'une pièce peut la toucher encore).
		local nextY = result.Position.Y + 0.01
		if part:IsA("BasePart") then
			local okTop, top = pcall(function(): number
				local b = part :: BasePart
				local cf, s = b.CFrame, b.Size
				local half = (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2
				return cf.Position.Y + half
			end)
			if okTop and finite(top) and top + 0.01 > nextY then
				nextY = top + 0.01
			end
		end
		from = Vector3.new(origin.X, nextY, origin.Z)
	end
	return nil
end

-- Client (bug 4) : pour un gros objet (IsLarge), l'Attachment `point` (parent de l'invite) suit chaque image le point
-- de la boîte de `model` le plus proche du personnage local : l'invite se montre et s'active dès qu'on touche la boîte,
-- à portée de main au lieu d'en haut ou au centre. Cantin 16/12 (HugeGrabNearFoot, lu à la création) : le point de la
-- boîte de prise réduite autour de son pied (BigItemPrompt.GrabPoint), comme le serveur. La boîte est lue une fois
-- (objet ancré au sol). Petit objet, coupé
-- ou boîte illisible : nil, rien ne bouge. Renvoie la connexion (à couper avec l'invite).
function HugeItems.FollowPoint(point: Attachment, model: Model, root: () -> BasePart?): RBXScriptConnection?
	local ok, cf, size = pcall(model.GetBoundingBox, model)
	if not ok or typeof(cf) ~= "CFrame" or typeof(size) ~= "Vector3" or not HugeItems.IsLarge(size :: Vector3) then
		return nil
	end
	local box, extent = cf :: CFrame, size :: Vector3
	local big = BigItemPrompt
	local nearFoot = big ~= nil and big.NearFootOn() == true
	local RunService = game:GetService("RunService")
	return RunService.Heartbeat:Connect(function()
		local part = root()
		if part ~= nil and point.Parent ~= nil then
			point.WorldPosition = if nearFoot then big.GrabPoint(part.Position, box, extent, true) else HugeItems.ClosestPoint(part.Position, box, extent)
		end
	end)
end

function HugeItems.FitUnderCeiling(model: Model, pivot: CFrame, plot: Instance, extra: number?): number
	local ok, factor = pcall(function(): number
		local room = HugeItems.CeilingAbove(plot, pivot.Position)
		if room == nil then
			return 1
		end
		local boxCFrame, boxSize = model:GetBoundingBox()
		local height = boxCFrame.Position.Y + boxSize.Y / 2 - pivot.Position.Y
		local f = HugeItems.CeilingFactor(height, room - (if finite(extra) then extra :: number else 0))
		if f < 1 then
			model:ScaleTo(model:GetScale() * f)
			model:PivotTo(pivot)
		end
		return f
	end)
	return if ok and finite(factor) then factor else 1
end

return HugeItems
