--!strict
-- CameraWallController (client ; liaison L-933, Clément 16/12 : « dans certains magasins, on voit à travers les murs :
-- un joueur collé au mur qui tourne la caméra voit l'extérieur »). Après la caméra de Roblox, à chaque image : un lancer
-- de sphère (Config/Camera.WallClearance) de la tête du joueur vers la caméra ; si un mur est dans la sphère, la caméra
-- est ramenée devant lui (Shared/CameraWall.Resolve), sur la même ligne, même regard. Rien d'autre ne change : ni zoom,
-- ni pièce, ni transparence, ni CanQuery ; aucune pièce de la map n'est touchée.
-- Cinématiques (CatchScene, Reveal, Cinema : caméra Scriptable) : rien. Interrupteur Features.CameraWallFix (PROD) /
-- CameraWallFixDev (DEV, TEST, LAB), lu au démarrage ; coupé : aucune liaison, la caméra reste celle de Roblox.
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

local function shakeOwnerOn(): boolean
	local ok, on = pcall(function(): boolean
		local module = Shared:FindFirstChild("LiveFeatures")
		return module ~= nil and module:IsA("ModuleScript") and (require(module :: any) :: any).On("CameraShakeOwner") == true
	end)
	return ok and on == true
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
		if resolved < distance then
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
