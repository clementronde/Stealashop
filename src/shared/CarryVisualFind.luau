--!strict
-- CarryVisualFind (Cantin 18/12, perf phase 3, Features.CarryVisualOutside / …Dev) : où trouver le modèle porté sur la
-- tête d'un joueur (CarryService, nom CarryVisual). Allumé, CarryService le range hors du personnage, dans
-- Workspace/CarryVisuals/<UserId> (attribut CarrierUserId sur le modèle), toujours soudé à la tête : la boîte du
-- personnage reste celle d'un R15. Coupé : dans le personnage, comme avant. Find cherche aux deux endroits.
--
--   CarryVisualFind.Find(character) -> Model?     le CarryVisual porté par ce personnage, ou nil (serveur et client)
--   CarryVisualFind.SlotOf(player) -> Folder?     dossier Workspace/CarryVisuals/<UserId> s'il existe

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local CarryVisualFind = {}

CarryVisualFind.VisualName = "CarryVisual" -- CarryService VISUAL_NAME
CarryVisualFind.FolderName = "CarryVisuals"
CarryVisualFind.CarrierAttribute = "CarrierUserId"

function CarryVisualFind.SlotOf(player: Player): Instance?
	local folder = Workspace:FindFirstChild(CarryVisualFind.FolderName)
	return if folder then folder:FindFirstChild(tostring(player.UserId)) else nil
end

function CarryVisualFind.Find(character: Instance?): Model?
	if character == nil then
		return nil
	end
	local inside = character:FindFirstChild(CarryVisualFind.VisualName)
	if inside and inside:IsA("Model") then
		return inside :: Model
	end
	local player = Players:GetPlayerFromCharacter(character :: any)
	local slot = if player then CarryVisualFind.SlotOf(player) else nil
	local found = if slot then slot:FindFirstChild(CarryVisualFind.VisualName) else nil
	return if found and found:IsA("Model") then found :: Model else nil
end

return CarryVisualFind
