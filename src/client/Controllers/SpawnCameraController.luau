--!strict
-- SpawnCameraController (client ; L-956, Clément 17/12 : « à la première arrivée du joueur, la caméra regarde vers le départ
-- du couloir et la zone 1, dos à la zone sûre »). Au début du tuto, le serveur fait apparaître le nouveau du côté sûr de
-- l'arche de la zone 1, tourné vers la vitrine visée (Features.TutorialSpawnSafe, TutorialService), mais la caméra de Roblox
-- garde la direction qu'elle avait au point d'arrivée : « GO TO THE MINI MART » s'affichait face à la zone sûre.
-- TutorialService pose alors l'attribut TutorialSpawnLook (Vector3, direction du regard) sur le personnage ; ici, la
-- première fois de la session qu'il arrive, la caméra est tournée une fois vers cette direction, à l'horizontale, en gardant
-- son inclinaison et sa distance. Le script de caméra de Roblox repart de la direction de Camera.CFrame à chaque image :
-- les commandes restent au joueur juste après. Rien d'autre ne change (point d'apparition, caméra ensuite, réapparitions).
-- Pur confort visuel, aucune règle de jeu. Interrupteur Features.TutorialSpawnCamera (PROD) / TutorialSpawnCameraDev (DEV,
-- TEST, LAB) ; coupé : rien n'est touché.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")

local SpawnCameraController = {}

local LOOK_ATTRIBUTE = "TutorialSpawnLook" -- posé par TutorialService
local SUBJECT_TIMEOUT = 5 -- s d'attente du sujet de la caméra (le personnage) avant de renoncer

local function featureOn(): boolean
	local ok, on = pcall(function(): boolean
		local Features = require(Config:WaitForChild("Features")) :: any
		if Features.TutorialSpawnCamera == true then
			return true
		end
		if Features.TutorialSpawnCameraDev ~= true then
			return false
		end
		local ProductIds = require(Config:WaitForChild("ProductIds")) :: any
		return ProductIds.IsDev == true
	end)
	return ok and on == true
end

-- Direction de la caméra : celle du regard à l'horizontale, avec l'inclinaison verticale actuelle (y de la direction
-- actuelle). nil si le regard n'a pas de composante horizontale.
function SpawnCameraController.Aim(current: Vector3, look: Vector3): Vector3?
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 1e-3 then
		return nil
	end
	local y = math.clamp(current.Unit.Y, -0.95, 0.95)
	return flat.Unit * math.sqrt(1 - y * y) + Vector3.new(0, y, 0)
end

local function turn(look: Vector3)
	local camera = Workspace.CurrentCamera
	if camera == nil or camera.CameraType ~= Enum.CameraType.Custom then
		return -- une cinématique a la main : on ne la dérange pas
	end
	local focus = camera.Focus.Position
	local offset = camera.CFrame.Position - focus
	local distance = offset.Magnitude
	local aim = SpawnCameraController.Aim(camera.CFrame.LookVector, look)
	if aim == nil or distance < 1e-3 then
		return
	end
	camera.CFrame = CFrame.lookAt(focus - aim * distance, focus)
end

function SpawnCameraController.Start()
	if not featureOn() then
		return
	end
	local player = Players.LocalPlayer
	local done = false
	local function watch(character: Model)
		local function apply()
			local look = character:GetAttribute(LOOK_ATTRIBUTE)
			if done or typeof(look) ~= "Vector3" or player.Character ~= character then
				return
			end
			done = true
			task.spawn(function()
				-- La caméra doit suivre ce personnage (sinon Roblox la replace derrière lui juste après).
				local deadline = os.clock() + SUBJECT_TIMEOUT
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				while os.clock() < deadline do
					local camera = Workspace.CurrentCamera
					humanoid = humanoid or character:FindFirstChildOfClass("Humanoid")
					if
						camera
						and humanoid
						and camera.CameraSubject == humanoid
						and camera.CameraType == Enum.CameraType.Custom
					then
						break
					end
					task.wait()
				end
				RunService.RenderStepped:Wait()
				if player.Character == character then
					turn(look :: Vector3)
				end
			end)
		end
		local connection: RBXScriptConnection? = nil
		connection = character:GetAttributeChangedSignal(LOOK_ATTRIBUTE):Connect(function()
			apply()
			if done and connection then
				connection:Disconnect()
			end
		end)
		apply()
		if done and connection then
			connection:Disconnect()
		end
	end
	player.CharacterAdded:Connect(function(character: Model)
		if not done then
			watch(character)
		end
	end)
	if player.Character then
		watch(player.Character)
	end
end

return SpawnCameraController
