--!strict
-- CameraZoomController (client ; Cantin 11/12 : « Pouvoir dézoomer plus que ce que l'on peut normalement dans le jeu »).
-- Pose Player.CameraMaxZoomDistance = Config/Camera.MaxZoomDistance au démarrage et à chaque réapparition. Posé côté
-- client (propriété du Player, que le script de caméra de Roblox lit chez lui ; le serveur n'a rien à décider : pur
-- confort visuel, aucune règle de jeu). Interrupteur Features.CameraZoomOut (PROD) / CameraZoomOutDev (DEV et TEST) ;
-- coupé : rien n'est touché (valeur de StarterPlayer). Les cinématiques (CatchScene, Reveal) passent la caméra en
-- Scriptable et la rendent : elles ne touchent ni au zoom minimal ni au maximal, la valeur reste donc celle de la Config.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")

local CameraZoomController = {}

local function featureOn(): boolean
	local ok, on = pcall(function(): boolean
		local Features = require(Config:WaitForChild("Features")) :: any
		if Features.CameraZoomOut == true then
			return true
		end
		if Features.CameraZoomOutDev ~= true then
			return false
		end
		local ProductIds = require(Config:WaitForChild("ProductIds")) :: any
		return ProductIds.IsDev == true
	end)
	return ok and on == true
end

function CameraZoomController.Start()
	if not featureOn() then
		return
	end
	local player = Players.LocalPlayer
	local Camera = require(Config:WaitForChild("Camera")) :: any
	local function apply()
		player.CameraMaxZoomDistance = Camera.MaxZoomDistance
	end
	apply()
	player.CharacterAdded:Connect(apply)
end

return CameraZoomController
