--!strict
-- EventTopService (L-1030, 23/12 ; Features.EventTop) : le coffre de la Fortune Tower se charge chez les clients avec sa rue
-- (ModelStreamingMode Atomic) ; sa carte en haut de l'écran, elle, est pour tout le monde. Ce service recopie donc ses attributs sur le
-- Workspace tant qu'il est fermé : VaultZone, VaultEndsAt, VaultHP, VaultMaxHP (au plus toutes les EVERY s). Lecture seule du modèle
-- (FortuneTowerService, WindowService) ; coupé, coffre ouvert, refermé ou parti : aucun attribut. VaultZone est laissé à
-- FortuneTowerService tant qu'il pose aussi VaultPosition : il annonce le coffre avant qu'il soit là (L-1053).

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local LiveFeatures = require(ReplicatedStorage.Shared.LiveFeatures)

local TAG = "FortuneVault" -- posé par FortuneTowerService
local NAMES = { "Zone", "EndsAt", "HP", "MaxHP" }
local EVERY = 0.5

local EventTopService = {}

local following = false

local function vault(): Instance?
	for _, model in CollectionService:GetTagged(TAG) do
		if model:IsDescendantOf(Workspace) and model:GetAttribute("OpenedAt") == nil and model:GetAttribute("Broken") ~= true then
			return model
		end
	end
	return nil
end

local function follow()
	if following then
		return
	end
	following = true
	task.spawn(function()
		while true do
			local model = if LiveFeatures.On("EventTop") then vault() else nil
			for _, name in NAMES do
				if name == "Zone" and Workspace:GetAttribute("VaultPosition") ~= nil then
					continue
				end
				Workspace:SetAttribute("Vault" .. name, if model then model:GetAttribute(name) else nil) -- même valeur : aucun envoi
			end
			if #CollectionService:GetTagged(TAG) == 0 then
				break
			end
			task.wait(EVERY)
		end
		following = false
	end)
end

function EventTopService.Start()
	CollectionService:GetInstanceAddedSignal(TAG):Connect(follow)
	follow()
end

return EventTopService
