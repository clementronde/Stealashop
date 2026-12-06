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

local ANCHOR_NAME = "MarkerSound_At"
local ANCHOR_LIFETIME = 10 -- s, comme la durée de vie maximale d'un son de MarkerSounds

local MarkerSoundController = {}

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
		MarkerSoundController.Play(name, position, if typeof(at) == "Instance" then at else nil)
	end)
end

return MarkerSoundController
