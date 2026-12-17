--!strict
-- Shared/StoreSmash/Frame (L-953, casse F27) : repère de la façade d'un magasin PNJ, celui des modules de Clément
-- (origine au sol au milieu de la façade, +Z vers la rue, Y vers le haut). Même calcul sur le serveur et le client.
--   1. attribut CFrame Config/StoreSmash.FrameAttribute du modèle, s'il est posé (réglage de Clément, magasin par magasin) ;
--   2. sinon, par le contrat : Bounds (volume du magasin) et Window (la vitrine, côté rue). L'axe horizontal de Bounds le
--      plus proche de la direction Bounds → Window donne +Z ; l'origine est au milieu de cette face de Bounds, à son bas.
-- nil : magasin sans Bounds ou sans Window lisibles (aucune casse).

local Config = require(script.Parent.Parent.Config.StoreSmash)

local Frame = {}

function Frame.Of(shop: Instance): CFrame?
	local posed = shop:GetAttribute(Config.FrameAttribute)
	if typeof(posed) == "CFrame" then
		return posed
	end
	local bounds = shop:FindFirstChild("Bounds")
	local window = shop:FindFirstChild("Window")
	if bounds == nil or not bounds:IsA("BasePart") or window == nil or not window:IsA("PVInstance") then
		return nil
	end
	local cf = bounds.CFrame
	local half = bounds.Size * 0.5
	local toWindow = window:GetPivot().Position - cf.Position
	local alongX = toWindow:Dot(cf.XVector)
	local alongZ = toWindow:Dot(cf.ZVector)
	local axis: Vector3, reach: number
	if math.abs(alongX) > math.abs(alongZ) then
		axis, reach = cf.XVector * (if alongX < 0 then -1 else 1), half.X
	else
		axis, reach = cf.ZVector * (if alongZ < 0 then -1 else 1), half.Z
	end
	local street = Vector3.new(axis.X, 0, axis.Z)
	if street.Magnitude < 1e-3 then
		return nil
	end
	street = street.Unit
	local origin = cf.Position + axis * reach - Vector3.new(0, half.Y, 0)
	-- CFrame.lookAt regarde vers −Z : on regarde à l'opposé de la rue pour que +Z pointe vers elle.
	return CFrame.lookAt(origin, origin - street)
end

-- La position `point` est-elle dans la boîte `part` (Bounds) ?
function Frame.Inside(part: BasePart, point: Vector3): boolean
	local p = part.CFrame:PointToObjectSpace(point)
	local h = part.Size * 0.5
	return math.abs(p.X) <= h.X and math.abs(p.Y) <= h.Y and math.abs(p.Z) <= h.Z
end

return Frame
