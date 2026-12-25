--!strict
-- MarkerSoundController (client, Cantin 06/12, audit L-566) : joue chez ce joueur les sons ponctuels des PNJ que le
-- serveur lui relaie (remote MarkerSound de Npc/NearSound, Features.ClientMarkerSounds / ClientMarkerSoundsDev ; le
-- serveur ne l'envoie qu'aux joueurs proches, et seulement allumé). Même copie que MarkerSounds.play sur le serveur
-- avant : même Sound d'Assets/Sounds, même volume, sur la même pièce (son 3D qui suit le vigile). Pièce absente chez ce
-- client (StreamingEnabled) : sur un Attachment à la position envoyée, retiré après le son. Son absent : muet.
--
-- API (client) :
--   MarkerSoundController.Play(name, position, at?) -> Sound?   bancs, barre de commande

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net"))
local MarkerSounds = require(Shared:WaitForChild("Anim"):WaitForChild("MarkerSounds"))

-- L-1057 (Features.MomentSounds) : attrapé, le joueur n'entend que Catch_Slam, pas le choc du vigile en double. Absent : comme avant.
local moments: any = (function(): any
	local module = Shared:FindFirstChild("MomentSounds")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local ANCHOR_NAME = "MarkerSound_At"
local ANCHOR_LIFETIME = 10 -- s, comme la durée de vie maximale d'un son de MarkerSounds

local CATCH_SOUND = "Catch_Impact"
local CATCH_RECENT = 0.5 -- s : le choc part au même coup que la scène de capture, juste avant ou juste après

local MarkerSoundController = {}

local lastCatch: Sound? = nil
local lastCatchAt = 0

function MarkerSoundController.Play(name: string, position: Vector3, at: Instance?): Sound?
	if at ~= nil and at:IsA("BasePart") and at:IsDescendantOf(Workspace) then
		return MarkerSounds.play(name, at)
	end
	local anchor = Instance.new("Attachment")
	anchor.Name = ANCHOR_NAME
	anchor.Parent = Workspace.Terrain
	anchor.WorldPosition = position
	local sound = MarkerSounds.play(name, anchor)
	if sound == nil then
		anchor:Destroy()
		return nil
	end
	Debris:AddItem(anchor, ANCHOR_LIFETIME)
	return sound
end

function MarkerSoundController.Start()
	Net.Client.MarkerSound:Connect(function(name: any, position: any, at: any)
		if type(name) ~= "string" or typeof(position) ~= "Vector3" then
			return
		end
		if moments and moments.Covered(name) then
			return
		end
		local sound = MarkerSoundController.Play(name, position, if typeof(at) == "Instance" then at else nil)
		if name == CATCH_SOUND then
			lastCatch, lastCatchAt = sound, os.clock()
		end
	end)
	if moments then
		-- Remote CatchScene : au seul joueur attrapé. Le choc de sa capture, s'il vient de partir, s'arrête.
		Net.Client.CatchScene:Connect(function()
			moments.Caught()
			local sound = lastCatch
			lastCatch = nil
			if sound and os.clock() - lastCatchAt < CATCH_RECENT and moments.Covered(CATCH_SOUND) then
				sound:Destroy()
			end
		end)
	end
end

return MarkerSoundController
