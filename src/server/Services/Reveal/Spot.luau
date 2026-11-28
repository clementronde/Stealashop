--!strict
-- Reveal/Spot (bug de Cantin du 28/11 ; serveur ; Features.RevealSpotOutside / RevealSpotOutsideDev, réglages
-- Config/Unbox.RevealSpot) : avant l'ouverture d'un colis offert (récompenses, roue) ou de la caisse exclusive
-- (MonetizationService.startReveal), place le perso pour que la scène se voie.
--
-- Sans magasin, le client pose le colis devant le perso (RevealController.frameOf : 4 studs devant le
-- HumanoidRootPart, puis Reveal/Unbox.place : BoxOut plus loin dans le même sens) et met le perso à côté. Réclamé dans
-- le gros cadeau du hub (pièce RewardsZone de ENV_Hub_FreeGift), tout se jouait dans son modèle : on ne voyait rien.
--
-- Règle : la « bande » devant le perso (Ahead × Width × Height, à Lift du sol) doit être hors du modèle de toute zone
-- RewardsZone et ne toucher aucune pièce qui bloque (GetPartBoundsInBox, CanCollide, persos exclus). Libre : rien ne
-- bouge. Sinon, des places sont essayées dans l'ordre :
--   1. perso dans (ou devant) le modèle d'une zone RewardsZone : hors du modèle, à Gap de son bord, devant le cadeau
--      (LookVector de son pivot), puis du côté du perso, puis derrière, à droite, à gauche ; tourné vers l'extérieur ;
--   2. ailleurs : sur place, tourné dans 8 directions (celle du perso d'abord).
-- Chaque place a un sol (rayon vers le bas, pente FloorMinNormalY au plus), reste à MaxShift du perso, et dans une zone
-- safe si le perso y était. Aucune place libre : rien ne bouge (comme avant). Déplacement : AntiCheatService.Allow,
-- puis PivotTo du personnage. Coupé : rien ne bouge.
--
-- API
--   Spot.Prepare(player) -> boolean   true si le perso a été déplacé. Sans yield.
--   Spot.Find(character) -> CFrame?   bancs : la nouvelle place du HumanoidRootPart, ou nil (rien à faire)

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Hub = require(Shared.Config.Hub)
local Unbox = require(Shared.Config.Unbox)
local LiveFeatures = require(Shared.LiveFeatures)
local SafeZone = require(Shared.SafeZone)

local FEATURE = "RevealSpotOutside"
local UP = Vector3.new(0, 1, 0)

type Volume = { cframe: CFrame, size: Vector3, pivot: CFrame }

local Spot = {}

local function settings(): any
	return (Unbox :: any).RevealSpot
end

local function flat(v: Vector3): Vector3?
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 1e-3 then f.Unit else nil
end

local function inside(volume: Volume, point: Vector3, margin: number): boolean
	local p = volume.cframe:PointToObjectSpace(point)
	local half = volume.size / 2 + Vector3.new(margin, margin, margin)
	return math.abs(p.X) <= half.X and math.abs(p.Y) <= half.Y and math.abs(p.Z) <= half.Z
end

-- Dans la map jouée : dans le Workspace, aucun ancêtre en « _ » (dossiers de travail, comme Contract/Find.inMap).
local function inMap(instance: Instance): boolean
	if not instance:IsDescendantOf(Workspace) then
		return false
	end
	local node: Instance? = instance
	while node ~= nil and node ~= Workspace do
		if string.sub(node.Name, 1, 1) == "_" then
			return false
		end
		node = node.Parent
	end
	return true
end

-- Volumes des cadeaux : le modèle de chaque pièce RewardsZone (son parent, s'il est un Model de la map), sinon la pièce.
local function giftVolumes(): { Volume }
	local list: { Volume } = {}
	for _, zone in CollectionService:GetTagged(Hub.RewardsZoneTag) do
		if inMap(zone) then
			local model = zone.Parent
			if model and model:IsA("Model") then
				local ok, cframe, size = pcall(function()
					return (model :: Model):GetBoundingBox()
				end)
				if ok and typeof(cframe) == "CFrame" and typeof(size) == "Vector3" then
					table.insert(list, { cframe = cframe, size = size, pivot = (model :: Model):GetPivot() })
				end
			end
			if zone:IsA("BasePart") then
				table.insert(list, { cframe = zone.CFrame, size = zone.Size, pivot = zone.CFrame })
			end
		end
	end
	return list
end

local function characters(): { Instance }
	local list: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(list, player.Character)
		end
	end
	return list
end

-- Sol sous `point` (cherché de FloorProbe au-dessus à FloorProbe au-dessous), ou nil.
local function floorAt(point: Vector3, exclude: { Instance }): Vector3?
	local s = settings()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	params.RespectCanCollide = true
	local hit = Workspace:Raycast(point + UP * s.FloorProbe, -UP * (s.FloorProbe * 2), params)
	if hit == nil or hit.Normal.Y < s.FloorMinNormalY then
		return nil
	end
	return hit.Position
end

-- La bande devant `feet` dans le sens `look` est-elle libre (hors des cadeaux, aucune pièce qui bloque) ?
local function free(feet: Vector3, look: Vector3, gifts: { Volume }, exclude: { Instance }): boolean
	local s = settings()
	local center = feet + look * (s.Ahead / 2) + UP * (s.Lift + s.Height / 2)
	local frame = CFrame.lookAt(center, center + look)
	local size = Vector3.new(s.Width, s.Height, s.Ahead)
	for _, gift in gifts do
		-- Coins et milieux de la bande : aucun dans un cadeau.
		for _, x in { -0.5, 0, 0.5 } do
			for _, z in { -0.5, 0, 0.5 } do
				local point = frame:PointToWorldSpace(Vector3.new(x * size.X, 0, z * size.Z))
				if inside(gift, point, 0) then
					return false
				end
			end
		end
		if inside(gift, feet + UP, 0) then
			return false
		end
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	params.RespectCanCollide = true
	params.MaxParts = 1
	local ok, parts = pcall(function()
		return Workspace:GetPartBoundsInBox(frame, size, params)
	end)
	return ok and #parts == 0
end

-- Les places à essayer, dans l'ordre : { pied visé (avant le sol), sens }.
local function candidates(feet: Vector3, look: Vector3, gifts: { Volume }): { { at: Vector3, look: Vector3 } }
	local s = settings()
	local list: { { at: Vector3, look: Vector3 } } = {}
	for _, gift in gifts do
		if inside(gift, feet + UP, s.Ahead) then
			local pivot = gift.pivot
			local center = gift.cframe.Position
			local dirs: { Vector3 } = {}
			for _, v in { pivot.LookVector, feet - center, -pivot.LookVector, pivot.RightVector, -pivot.RightVector } do
				local d = flat(v)
				if d then
					table.insert(dirs, d)
				end
			end
			for _, d in dirs do
				-- Demi-étendue du volume dans le sens d (projection de ses trois axes).
				local half = (math.abs(gift.cframe.RightVector:Dot(d)) * gift.size.X
					+ math.abs(gift.cframe.UpVector:Dot(d)) * gift.size.Y
					+ math.abs(gift.cframe.LookVector:Dot(d)) * gift.size.Z) / 2
				local at = Vector3.new(center.X, feet.Y, center.Z) + d * (half + s.Gap)
				table.insert(list, { at = at, look = d })
			end
		end
	end
	for i = 0, 7 do
		table.insert(list, { at = feet, look = CFrame.Angles(0, i * math.pi / 4, 0):VectorToWorldSpace(look) })
	end
	return list
end

function Spot.Find(character: Model): CFrame?
	local s = settings()
	if s == nil then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if root == nil or not root:IsA("BasePart") or humanoid == nil then
		return nil
	end
	local height = humanoid.HipHeight + root.Size.Y / 2
	local feet = root.Position - UP * height
	local look = flat(root.CFrame.LookVector) or Vector3.new(0, 0, -1)
	local gifts = giftVolumes()
	local exclude = characters()
	if free(feet, look, gifts, exclude) then
		return nil
	end
	local wasSafe = SafeZone.Contains(root.Position)
	for _, option in candidates(feet, look, gifts) do
		local ground = floorAt(option.at, exclude)
		if ground and (ground - feet).Magnitude <= s.MaxShift and free(ground, option.look, gifts, exclude) then
			local at = ground + UP * height
			if not wasSafe or SafeZone.Contains(at) then
				return CFrame.lookAt(at, at + option.look)
			end
		end
	end
	return nil
end

local antiCheat: any = nil
local function allow(player: Player, seconds: number)
	if antiCheat == nil then
		local module = script.Parent.Parent:FindFirstChild("AntiCheatService")
		local ok, result = pcall(function()
			return if module and module:IsA("ModuleScript") then require(module) :: any else false
		end)
		antiCheat = if ok and type(result) == "table" then result else false
	end
	if antiCheat and type(antiCheat.Allow) == "function" then
		pcall(antiCheat.Allow, player, seconds, "ouverture hors du cadeau (Reveal/Spot)")
	end
end

function Spot.Prepare(player: Player): boolean
	if not LiveFeatures.On(FEATURE) then
		return false
	end
	local character = player.Character
	if character == nil then
		return false
	end
	local ok, target = pcall(Spot.Find, character)
	if not ok then
		warn(`[Reveal/Spot] {player.Name} : place de l'ouverture non trouvée ({target})`)
		return false
	end
	if target == nil then
		return false
	end
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart
	allow(player, settings().AllowSeconds)
	local shift = math.floor((target.Position - root.Position).Magnitude + 0.5)
	local moved = pcall(function()
		root.AssemblyLinearVelocity = Vector3.zero
		-- Le pivot du personnage suit le HumanoidRootPart : même décalage, root posé sur target.
		character:PivotTo(target * root.CFrame:ToObjectSpace(character:GetPivot()))
	end)
	if moved then
		print(`[Reveal/Spot] {player.Name} : perso posé hors du cadeau pour l'ouverture ({shift} studs)`)
	end
	return moved
end

return Spot
