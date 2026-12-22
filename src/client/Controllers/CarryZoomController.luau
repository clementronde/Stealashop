--!strict
-- CarryZoomController (client ; Cantin 21/12) : objet porté (CarryService) ou tenu en main (HeldItemService), tous deux
-- taggés CarriedItem dans le personnage. Plus il est grand, plus le joueur peut dézoomer, et la caméra recule un peu
-- toute seule ; au dépôt, retour en douceur à sa distance. Passe par Player.CameraMin/MaxZoomDistance, que la caméra de
-- Roblox lit (souris, pincement, manette). Calcul : Shared/CarryZoom ; valeurs : Config/Camera.Carry. Rien pendant le
-- tuto (TutorialStep > 0) ni une ouverture ou cinématique (caméra hors Custom, masque du HUD « Reveal »). Pur confort
-- visuel, aucune règle de jeu. Interrupteur Features.CarryZoom (PROD) / CarryZoomDev ; coupé : rien n'est touché.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")

local CarryZoomController = {}

local CARRIED_TAG = "CarriedItem" -- CarryService CARRIED_ITEM_TAG (Contract/Tags.CodeTags)
local TUTORIAL_STEP_ATTRIBUTE = "TutorialStep" -- TutorialService (> 0 : tuto en cours)
local CARRIER_ATTRIBUTE = "CarrierUserId" -- Shared/CarryVisualFind.CarrierAttribute
local SIZE_EVERY = 0.2 -- s entre deux mesures de l'objet

local function featureOn(): boolean
	local ok, on = pcall(function(): boolean
		local Features = require(Config:WaitForChild("Features")) :: any
		if Features.CarryZoom == true then
			return true
		end
		if Features.CarryZoomDev ~= true then
			return false
		end
		local ProductIds = require(Config:WaitForChild("ProductIds")) :: any
		return ProductIds.IsDev == true
	end)
	return ok and on == true
end

function CarryZoomController.Start()
	if not featureOn() then
		return
	end
	local player = Players.LocalPlayer
	local CarryZoom = require(Shared:WaitForChild("CarryZoom")) :: any
	local settings = (require(Config:WaitForChild("Camera")) :: any).Carry
	local maskKey = (require(Config:WaitForChild("Reveal")) :: any).MaskKey
	local hudMask: any = nil
	pcall(function()
		hudMask = require(script.Parent:WaitForChild("UI"):WaitForChild("HudMask")) :: any
	end)

	local zoomed = false -- le joueur a touché à son zoom depuis le dernier pas
	UserInputService.InputChanged:Connect(function(input: InputObject, processed: boolean)
		if not processed and input.UserInputType == Enum.UserInputType.MouseWheel then
			zoomed = true
		end
	end)
	UserInputService.TouchPinch:Connect(function(_positions, _scale, _velocity, _state, processed: boolean)
		if not processed then
			zoomed = true
		end
	end)
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		local key = input.KeyCode
		if not processed and (key == Enum.KeyCode.I or key == Enum.KeyCode.O or key == Enum.KeyCode.ButtonR3) then
			zoomed = true
		end
	end)

	local function carriedSize(): number
		local character = player.Character
		local size = 0
		if character then
			for _, model in CollectionService:GetTagged(CARRIED_TAG) do
				-- tenu en main : dans le personnage ; porté : hors de lui depuis CarryVisualOutside (18/12), au nom de son porteur
				-- (attribut CarrierUserId, Shared/CarryVisualFind)
				local mine = model:IsDescendantOf(character) or model:GetAttribute(CARRIER_ATTRIBUTE) == player.UserId
				if model:IsA("Model") and mine then
					local extents = model:GetExtentsSize()
					size = math.max(size, extents.X, extents.Y, extents.Z)
				end
			end
		end
		return size
	end

	local function suspended(camera: Camera): boolean
		local step = player:GetAttribute(TUTORIAL_STEP_ATTRIBUTE)
		if type(step) == "number" and step > 0 then
			return true
		end
		if camera.CameraType ~= Enum.CameraType.Custom then
			return true
		end
		return hudMask ~= nil and hudMask.IsActive(maskKey) == true
	end

	-- Min et Max dans l'ordre qui ne croise jamais les deux bornes.
	local function write(min: number, max: number)
		if max >= player.CameraMinZoomDistance then
			player.CameraMaxZoomDistance = max
			player.CameraMinZoomDistance = min
		else
			player.CameraMinZoomDistance = min
			player.CameraMaxZoomDistance = max
		end
	end

	local wall: any = nil
	do
		local module = script.Parent:FindFirstChild("CameraWallController")
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(function(): any
				return require(module :: any) :: any
			end)
			wall = if ok and type(result) == "table" and type(result.WantedDistance) == "function" then result :: any else nil
		end
	end
	local function wallDistance(): number?
		return if wall then (wall :: any).WantedDistance() else nil
	end

	local session: any = nil
	local size, since = 0, SIZE_EVERY
	RunService.RenderStepped:Connect(function(dt: number)
		local userZoomed = zoomed
		zoomed = false
		since += dt
		if since >= SIZE_EVERY then
			since = 0
			size = carriedSize()
		end
		local camera = Workspace.CurrentCamera
		if camera == nil or (session == nil and size < settings.FromSize) then
			return
		end
		if suspended(camera) then
			if session then
				write(session.BaseMin, session.BaseMax) -- la séance reprend après
			end
			return
		end
		local nextSession, min, max = CarryZoom.Step(settings, session, {
			Dt = dt,
			Size = size,
			-- celle que le joueur a réglée, pas celle qu'un mur vient de raccourcir
			Distance = wallDistance() or (camera.CFrame.Position - camera.Focus.Position).Magnitude,
			UserZoomed = userZoomed,
			BaseMin = player.CameraMinZoomDistance,
			BaseMax = player.CameraMaxZoomDistance,
		})
		session = nextSession
		if min and max then
			write(min, max)
		end
	end)
end

return CarryZoomController
