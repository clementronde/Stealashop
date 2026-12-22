--!strict
-- CameraWallController (client ; liaison L-933, Clément 16/12 : « dans certains magasins, on voit à travers les murs :
-- un joueur collé au mur qui tourne la caméra voit l'extérieur »). Après la caméra de Roblox, à chaque image : un lancer
-- de sphère (Config/Camera.WallClearance) de la tête du joueur vers la caméra ; si un mur est dans la sphère, la caméra
-- est ramenée devant lui (Shared/CameraWall.Resolve), sur la même ligne, même regard. Rien d'autre ne change : ni zoom,
-- ni pièce, ni transparence, ni CanQuery ; aucune pièce de la map n'est touchée.
-- Cinématiques (CatchScene, Reveal, Cinema : caméra Scriptable) : rien. Interrupteur Features.CameraWallFix (PROD) /
-- CameraWallFixDev (DEV, TEST, LAB), lu au démarrage ; coupé : aucune liaison, la caméra reste celle de Roblox.
-- Cantin 17/12 tard (« dans les nouvelles zones, le dézoom permet de voir en dehors du magasin ; il faut que ce soit
-- comme le Mini Mart ») : les murs et plafonds visibles des magasins des zones 2, 4, 5 et 6 n'ont pas de collision et
-- leur coque solide est invisible, la sphère ne s'y arrête pas. Interrupteur Features.CameraStoreWalls (PROD) /
-- CameraStoreWallsDev, lu au démarrage, avec CameraWallFix allumé : quand la tête du joueur est dans le volume Bounds
-- d'un magasin PNJ, la caméra reste aussi dans ce volume (Shared/CameraWall.BoxExit), sauf par la vitrine. Coupé : rien.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")

local CameraWallController = {}

local BIND_NAME = "CameraWallFix"

local function featureOn(): boolean
	local ok, on = pcall(function(): boolean
		local Features = require(Config:WaitForChild("Features")) :: any
		if Features.CameraWallFix == true then
			return true
		end
		if Features.CameraWallFixDev ~= true then
			return false
		end
		local ProductIds = require(Config:WaitForChild("ProductIds")) :: any
		return ProductIds.IsDev == true
	end)
	return ok and on == true
end

local function storeWallsOn(): boolean
	local ok, on = pcall(function(): boolean
		local Features = require(Config:WaitForChild("Features")) :: any
		if Features.CameraStoreWalls == true then
			return true
		end
		if Features.CameraStoreWallsDev ~= true then
			return false
		end
		local ProductIds = require(Config:WaitForChild("ProductIds")) :: any
		return ProductIds.IsDev == true
	end)
	return ok and on == true
end

local STORE_TAG = "NPCStore" -- contrat 2.1
local BOUNDS_NAME = "Bounds" -- volume intérieur du magasin (10.4)
local WINDOW_NAME = "Window" -- vitrine (10.4)

-- Le volume d'un magasin dans le repère de son Bounds (Shared/CameraWall.Box) ; vitrine : le rectangle des coins de
-- Window sur la face de Bounds la plus proche (HoleSide 0 sans vitrine).
local function boxOf(bounds: BasePart, window: Instance?): any
	local half = bounds.Size / 2
	local box = { HX = half.X, HY = half.Y, HZ = half.Z, HoleSide = 0, HoleX1 = 0, HoleX2 = 0, HoleY1 = 0, HoleY2 = 0 }
	if window ~= nil and window:IsA("BasePart") then
		local w = window :: BasePart
		local x1: number, x2: number, y1: number, y2: number, z: number = math.huge, -math.huge, math.huge, -math.huge, 0
		for _, corner in { Vector3.new(-1, -1, -1), Vector3.new(-1, -1, 1), Vector3.new(-1, 1, -1), Vector3.new(-1, 1, 1),
			Vector3.new(1, -1, -1), Vector3.new(1, -1, 1), Vector3.new(1, 1, -1), Vector3.new(1, 1, 1) } do
			local p = bounds.CFrame:PointToObjectSpace(w.CFrame:PointToWorldSpace(w.Size / 2 * corner))
			x1 = math.min(x1, p.X)
			x2 = math.max(x2, p.X)
			y1 = math.min(y1, p.Y)
			y2 = math.max(y2, p.Y)
			z += p.Z / 8
		end
		if math.abs(z) > half.Z / 2 then
			box.HoleSide = if z > 0 then 1 else -1
			box.HoleX1 = x1
			box.HoleX2 = x2
			box.HoleY1 = y1
			box.HoleY2 = y2
		end
	end
	return box
end

local function shakeOwnerOn(): boolean
	local ok, on = pcall(function(): boolean
		local module = Shared:FindFirstChild("LiveFeatures")
		return module ~= nil and module:IsA("ModuleScript") and (require(module :: any) :: any).On("CameraShakeOwner") == true
	end)
	return ok and on == true
end

-- Distance voulue par la caméra de Roblox avant qu'un mur ne la rapproche, à cette image ; nil : rien ne la gêne (23/12 :
-- CarryZoomController garderait sinon la distance raccourcie et la rendrait au dépôt de l'objet).
local wantedDistance: number? = nil

function CameraWallController.WantedDistance(): number?
	return wantedDistance
end

function CameraWallController.Start()
	if not featureOn() then
		return
	end
	local CameraWall = require(Shared:WaitForChild("CameraWall")) :: any
	local Camera = require(Config:WaitForChild("Camera")) :: any
	local radius: number = Camera.WallClearance
	local minDistance: number = Camera.WallMinDistance
	local maxChecks: number = Camera.WallMaxChecks
	local ignoreTransparency: number = Camera.WallIgnoreTransparency
	local player = Players.LocalPlayer

	-- Magasins PNJ connus du client (streaming : ajoutés et retirés au fil des signaux) et leur volume, calculé une
	-- fois par Bounds quand sa vitrine est là.
	local stores: { [Instance]: boolean } = {}
	local boxes: { [Instance]: any } = setmetatable({}, { __mode = "k" }) :: any
	if storeWallsOn() then
		for _, store in CollectionService:GetTagged(STORE_TAG) do
			stores[store] = true
		end
		CollectionService:GetInstanceAddedSignal(STORE_TAG):Connect(function(store: Instance)
			stores[store] = true
		end)
		CollectionService:GetInstanceRemovedSignal(STORE_TAG):Connect(function(store: Instance)
			stores[store] = nil
		end)
	end
	-- Distance maximale de la caméra dans le magasin où se trouve `origin`, ou nil (hors magasin, ou par la vitrine).
	local function storeLimit(origin: Vector3, direction: Vector3): number?
		for store in stores do
			local bounds = store:FindFirstChild(BOUNDS_NAME)
			if bounds ~= nil and bounds:IsA("BasePart") then
				local box = boxes[bounds]
				if box == nil then
					local window = store:FindFirstChild(WINDOW_NAME)
					box = boxOf(bounds, window)
					if window ~= nil then
						boxes[bounds] = box
					end
				end
				local o = bounds.CFrame:PointToObjectSpace(origin)
				if math.abs(o.X) <= box.HX and math.abs(o.Y) <= box.HY and math.abs(o.Z) <= box.HZ then
					local d = bounds.CFrame:VectorToObjectSpace(direction)
					return CameraWall.BoxExit(box, o.X, o.Y, o.Z, d.X, d.Y, d.Z, radius)
				end
			end
		end
		return nil
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.IgnoreWater = true
	params.RespectCanCollide = true -- comme Poppercam : ce qu'on traverse à pied ne cache pas

	-- Une pièce cache la vue si elle est assez opaque et n'appartient pas à un personnage (joueur, vigile, passant).
	local function hides(instance: Instance): boolean
		if instance:IsA("BasePart") and (instance :: BasePart).Transparency >= ignoreTransparency then
			return false
		end
		local model = instance:FindFirstAncestorOfClass("Model")
		while model ~= nil do
			if model:FindFirstChildOfClass("Humanoid") ~= nil then
				return false
			end
			model = model:FindFirstAncestorOfClass("Model")
		end
		return true
	end

	local function step()
		wantedDistance = nil
		local camera = Workspace.CurrentCamera
		if camera == nil or camera.CameraType ~= Enum.CameraType.Custom then
			return
		end
		local origin = camera.Focus.Position
		local offset = camera.CFrame.Position - origin
		local distance = offset.Magnitude
		if distance <= minDistance then
			return
		end
		local direction = offset / distance
		local character = player.Character
		local base: { Instance } = if character then { character } else {}
		local function cast(ignored: { Instance }): any
			local filter = table.clone(base)
			for _, instance in ignored do
				table.insert(filter, instance)
			end
			params.FilterDescendantsInstances = filter
			local result = Workspace:Spherecast(origin, radius, direction * distance, params)
			if result == nil then
				return nil
			end
			return { Instance = result.Instance, Distance = result.Distance }
		end
		local resolved: number = CameraWall.Resolve(distance, minDistance, maxChecks, cast, hides)
		if next(stores) ~= nil then
			local limit = storeLimit(origin, direction)
			if limit ~= nil and limit < resolved then
				resolved = math.max(limit, minDistance)
			end
		end
		if resolved < distance then
			wantedDistance = distance
			local rotation = camera.CFrame - camera.CFrame.Position
			camera.CFrame = CFrame.new(origin + direction * resolved) * rotation
		end
	end

	-- Juste après la caméra de Roblox (RenderPriority.Camera), avant le rendu. Chantier de fidélité (16/12, F-026 / CAM-08 ;
	-- Features.CameraShakeOwner / …Dev, lu au démarrage) : priorité à part, Camera + 2, après le retour de l'ouverture
	-- (RevealController, Camera + 1) ; la secousse (UI/CameraShake) passe après, à Last. Coupé : Camera + 1, comme avant.
	local priority = if shakeOwnerOn() then Enum.RenderPriority.Camera.Value + 2 else Enum.RenderPriority.Camera.Value + 1
	RunService:BindToRenderStep(BIND_NAME, priority, function()
		local ok, err = pcall(step :: any)
		if not ok then
			RunService:UnbindFromRenderStep(BIND_NAME) -- une erreur : la caméra de Roblox reprend seule
			warn(`[CameraWallController] coupé : {err}`)
		end
	end)
end

return CameraWallController
