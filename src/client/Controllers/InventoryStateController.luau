--!strict
-- InventoryStateController (client, 02/12 ; audit fps L-561 point 6, L-563 point 6 ; Features.OwnerInventoryState) :
-- l'état de l'inventaire (texte de Shared/InventoryState), reçu du serveur par le remote InventoryStateText envoyé à ce
-- seul joueur, est reposé en attribut InventoryState sur le LocalPlayer, chez lui seulement (un attribut posé par le
-- client ne part pas au serveur). InventoryController, HotbarController, DisplayedController, GainController,
-- DisplayController, PawnShopController et RailAlertController le lisent là, comme l'attribut que le serveur posait
-- avant, sans changement. Interrupteur coupé : le serveur n'envoie rien et pose l'attribut lui-même, comme avant.
-- Le remote est écouté dès Init (Priority basse : avant les écrans) ; ce qui arrive avant attend dans la file du
-- RemoteEvent.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local InventoryState = require(Shared:WaitForChild("InventoryState"))
local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any

local InventoryStateController = {}

InventoryStateController.Priority = 10

function InventoryStateController.Init()
	local localPlayer = Players.LocalPlayer
	local ok, err = pcall(function()
		Net.Client.InventoryStateText:Connect(function(text: string)
			if type(text) == "string" then
				localPlayer:SetAttribute(InventoryState.Attribute, text)
			end
		end)
	end)
	if not ok then
		warn(`[InventoryStateController] remote InventoryStateText pas écouté : {err}`)
		return
	end
	-- 13/12 (Features.InventoryStateResend) : une fois à l'écoute, demande l'état courant au cas où le premier envoi
	-- serait arrivé avant ; le serveur ignore la demande interrupteur coupé.
	pcall(function()
		Net.Client.InventoryStateAsk:Fire()
	end)
end

return InventoryStateController
