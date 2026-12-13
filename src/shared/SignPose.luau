--!strict
-- SignPose (client ; liaison L-082 et L-108 point 5, L-772) : règle de pose commune des panneaux plantés de
-- Clément, UpgradeSign (UpgradeController) et StoreReqSign (StoreReqSignController).
--
-- Le bas de la boîte du panneau va au point (Attachment), la face de Board (SurfaceGui Face = Front,
-- donc son LookVector) tournée comme le LookVector du point, mis à l'horizontale. Pour tourner un
-- panneau, Clément tourne son point. Sans LookVector utilisable (point vertical), `fallbackLook`, puis
-- −Z. Aucune taille ni couleur changée.
--
-- L-772 (12/12) : pose à plat. Si le point (ReqSignPoint) porte l'attribut `Flat = true` (et que
-- Features.StoreReqSignFlat est allumé), le panneau est couché au sol : la face de Board vers le haut, le haut du
-- texte vers la vitre (le lecteur est sur la chaussée, du côté du LookVector du point), la face du dessus de Board
-- à `topY` (le sol + 0,05, trouvé par le contrôleur). Le LookVector du point garde le même sens que debout : il
-- pointe vers la rue, la vitre est derrière lui.
--
-- API :
--   SignPose.flat(vector) -> Vector3?          vecteur mis à l'horizontale et normé, nil s'il est vertical
--   SignPose.place(sign, board, target, fallbackLook?)   pose `sign` (PivotTo) sur `target`
--   SignPose.placeFlat(sign, board, target, topY, fallbackLook?)   pose `sign` couché, face du dessus de `board` à topY
--   SignPose.isFlatPoint(point) -> boolean     le point porte Flat = true
--   SignPose.flatEnabled() -> boolean          StoreReqSigns et StoreReqSignFlat allumés (PROD, ou DEV avec les …Dev)
--   SignPose.storeIsFlat(store) -> boolean     ce magasin a un ReqSignPoint Flat et la pose à plat est allumée

local SignPose = {}

SignPose.POINT_NAME = "ReqSignPoint"
SignPose.FLAT_ATTRIBUTE = "Flat"

function SignPose.flat(vector: Vector3): Vector3?
	local horizontal = Vector3.new(vector.X, 0, vector.Z)
	return if horizontal.Magnitude > 1e-3 then horizontal.Unit else nil
end

local flat = SignPose.flat

function SignPose.place(sign: Model, board: BasePart?, target: Attachment, fallbackLook: Vector3?)
	local pivot = sign:GetPivot()
	local boxCFrame, boxSize = sign:GetBoundingBox()
	local bottom = boxCFrame.Position - Vector3.new(0, boxSize.Y / 2, 0)
	local boardLook = if board then flat(board.CFrame.LookVector) else nil
	local front = boardLook or flat(pivot.LookVector) or Vector3.new(0, 0, -1)
	local from = CFrame.lookAt(bottom, bottom + front)
	local world = target.WorldCFrame
	local fallback = if fallbackLook then flat(fallbackLook) else nil
	local out = flat(world.LookVector) or fallback or Vector3.new(0, 0, -1)
	local to = CFrame.lookAt(world.Position, world.Position + out)
	sign:PivotTo(to * from:Inverse() * pivot)
end

-- Couché : face de Board vers +Y, haut du texte (UpVector de Board) vers la vitre (−out), face du dessus à topY.
function SignPose.placeFlat(sign: Model, board: BasePart?, target: Attachment, topY: number, fallbackLook: Vector3?)
	local pivot = sign:GetPivot()
	local reference = if board then board.CFrame else pivot
	local thickness = if board then board.Size.Z else 0 -- la face Front d'un SurfaceGui est la face −Z de la pièce
	local world = target.WorldCFrame
	local fallback = if fallbackLook then flat(fallbackLook) else nil
	local out = flat(world.LookVector) or fallback or Vector3.new(0, 0, -1)
	local up = -out
	local back = Vector3.new(0, -1, 0)
	local right = up:Cross(back)
	local center = Vector3.new(world.Position.X, topY - thickness / 2, world.Position.Z)
	local to = CFrame.fromMatrix(center, right, up, back)
	sign:PivotTo(to * reference:Inverse() * pivot)
end

function SignPose.isFlatPoint(point: Instance?): boolean
	return point ~= nil and point:GetAttribute(SignPose.FLAT_ATTRIBUTE) == true
end

-- Interrupteur de Config/Features, comme les contrôleurs : `name`, ou `nameDev` dans le jeu DEV (ProductIds.IsDev).
local function switchOn(name: string): boolean
	local ok, on = pcall(function(): boolean
		local config = script.Parent:WaitForChild("Config")
		local features: any = require(config:WaitForChild("Features"))
		if features[name] == true then
			return true
		elseif features[`{name}Dev`] ~= true then
			return false
		end
		local ids: any = require(config:WaitForChild("ProductIds"))
		return ids.IsDev == true
	end)
	return ok and on == true
end

function SignPose.flatEnabled(): boolean
	return switchOn("StoreReqSigns") and switchOn("StoreReqSignFlat")
end

-- Cantin 14/12 (Features.StoreReqSignGround) : panneau debout posé sur le sol sous le point, pas à la hauteur du point.
function SignPose.groundEnabled(): boolean
	return switchOn("StoreReqSignGround")
end

function SignPose.storeIsFlat(store: Instance): boolean
	local point = store:FindFirstChild(SignPose.POINT_NAME, true)
	return point ~= nil and point:IsA("Attachment") and SignPose.isFlatPoint(point) and SignPose.flatEnabled()
end

return SignPose
