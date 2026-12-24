--!strict
-- ZoneMomentTriggerService (L-1038, Clément 24/12 : « lancer le moment de cette zone », pour vérifier ses ambiances) : un admin tape
-- « /moment » dans le chat, l'ambiance de la zone où il se trouve part tout de suite, chez lui seulement. Même motif que /bubble
-- (BubbleTriggerService) : ici, seulement qui a le droit ; l'attribut Config/ZoneMoments.TestAttribute du Player change, son client
-- (ZoneLifeController) joue le moment ou dit ce qui l'empêche. Aucun remote neuf, rien d'autre ne change sur le serveur.
--
-- Où et qui : le jeu DEV, ou Studio sur la place du DEV ou une place pas publiée ; jamais TEST, LAB ni PROD. Admin
-- (AdminService.IsAdmin) et, en ligne, un UserId de Config/Admin.UserIds. Ailleurs, ou les deux interrupteurs de L-1038 coupés :
-- aucune commande créée, et Handle refuse.
--
-- API (bancs) : ZoneMomentTriggerService.Allowed() -> boolean ; ZoneMomentTriggerService.Handle(player) -> boolean

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Admin = require(Shared.Config.Admin)
local GameEnv = require(Shared.Config.GameEnv)
local ZoneMoments = require(Shared.Config.ZoneMoments)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)

local AdminService = require(script.Parent.AdminService)

local ZoneMomentTriggerService = {}

local COMMAND_NAME = "ZoneMomentCommand"

function ZoneMomentTriggerService.Allowed(): boolean
	if not LiveFeatures.On("ZoneCalmMoments") and not LiveFeatures.On("ZoneAmbience") then
		return false
	end
	local gameId = GameEnv.GameId
	return GameEnv.IsDev == true or (RunService:IsStudio() and (gameId == nil or gameId == 0 or gameId == GameEnv.DevGameId))
end

function ZoneMomentTriggerService.Handle(player: Player): boolean
	local listed = RunService:IsStudio() or table.find(Admin.UserIds, player.UserId) ~= nil
	if not ZoneMomentTriggerService.Allowed() or not listed or not AdminService.IsAdmin(player) then
		warn(`[ZoneMomentTriggerService] refusé : {player.Name} ({player.UserId})`)
		return false
	end
	local last = player:GetAttribute(ZoneMoments.TestAttribute)
	player:SetAttribute(ZoneMoments.TestAttribute, if type(last) == "number" then last + 1 else 1)
	return true
end

function ZoneMomentTriggerService.Init()
	if not ZoneMomentTriggerService.Allowed() then
		return
	end
	local ok, err = pcall(function()
		local command = Instance.new("TextChatCommand")
		command.Name = COMMAND_NAME
		command.PrimaryAlias = ZoneMoments.TestAlias
		command.AutocompleteVisible = false
		command.Triggered:Connect(function(source: TextSource)
			local player = Players:GetPlayerByUserId(source.UserId)
			if player ~= nil and not ZoneMomentTriggerService.Handle(player) then
				Net.Server.Notify:Fire(player, "Not allowed.", "Warning")
			end
		end)
		command.Parent = game:GetService("TextChatService")
	end)
	if not ok then
		warn(`[ZoneMomentTriggerService] commande {ZoneMoments.TestAlias} pas créée : {err}`)
	end
end

return ZoneMomentTriggerService
