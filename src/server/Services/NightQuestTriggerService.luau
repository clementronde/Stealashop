--!strict
-- NightQuestTriggerService (L-1043, 24/12) : essayer l'alarme en panne sans attendre la nuit ni trois joueurs. Un admin tape dans le chat
-- « /alarm » (la nuit tombe si besoin, SON alarme tombe en panne jusqu'à l'aube) ou « /dawn » (l'aube tout de suite). Même motif que
-- /moment (ZoneMomentTriggerService) : ici, seulement qui a le droit ; NightQuestService.Test fait le reste et dit ce qui l'empêche.
--
-- Où et qui : là où BaseShieldService.TestAllowed le permet (jeu DEV, ou Studio sur la place du DEV ou une place pas publiée ; jamais
-- TEST, LAB ni PROD), Features.NightQuests allumé ; admin (AdminService.IsAdmin) et, en ligne, un UserId de Config/Admin.UserIds.
-- Ailleurs : aucune commande créée, et Handle refuse.
--
-- API (bancs) : NightQuestTriggerService.Handle(player, action) -> (boolean, string)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Admin = require(Shared.Config.Admin)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)

local AdminService = require(script.Parent.AdminService)
local BaseShieldService = require(script.Parent.BaseShieldService)
local NightQuestService = require(script.Parent.NightQuestService)

local NightQuestTriggerService = {}

local COMMANDS: { [string]: string } = { ["/alarm"] = "break", ["/dawn"] = "dawn" }

local function allowed(): boolean
	return BaseShieldService.TestAllowed() == true and LiveFeatures.On("NightQuests") == true
end

function NightQuestTriggerService.Handle(player: Player, action: string): (boolean, string)
	local listed = RunService:IsStudio() or table.find(Admin.UserIds, player.UserId) ~= nil
	if not allowed() or not listed or not AdminService.IsAdmin(player) then
		warn(`[NightQuestTriggerService] refusé : {player.Name} ({player.UserId})`)
		return false, "Not allowed."
	end
	return NightQuestService.Test(player, action)
end

function NightQuestTriggerService.Init()
	if not allowed() then
		return
	end
	for alias, action in COMMANDS do
		local ok, err = pcall(function()
			local command = Instance.new("TextChatCommand")
			command.Name = `NightQuest_{action}`
			command.PrimaryAlias = alias
			command.AutocompleteVisible = false
			command.Triggered:Connect(function(source: TextSource) -- l'auteur vient de TextSource, jamais du texte
				local player = Players:GetPlayerByUserId(source.UserId)
				if player ~= nil then
					local done, message = NightQuestTriggerService.Handle(player, action)
					Net.Server.Notify:Fire(player, message, if done then "Info" else "Warning")
				end
			end)
			command.Parent = game:GetService("TextChatService")
		end)
		if not ok then
			warn(`[NightQuestTriggerService] commande {alias} pas créée : {err}`)
		end
	end
end

return NightQuestTriggerService
