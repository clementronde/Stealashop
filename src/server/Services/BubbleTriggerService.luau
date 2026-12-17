--!strict
-- BubbleTriggerService (lot BULLE-1, mission « tests prioritaires » de Cantin du 17/12, section « Circonstances rares ») :
-- un déclencheur minimal pour la prochaine bulle du tapis. Un admin tape « /bubble 10 » dans le chat : SA prochaine bulle
-- est ×10 (BubbleService.ForceNext) ; apparition, prise, gains et expiration restent ceux du vrai code. « /bubble » seul
-- efface. Une cible (soi), un usage (la bulle imposée est effacée à sa sortie), effacé au départ du joueur (BubbleService).
-- Une bulle payante (×7) garde son produit et son prix : rien n'est donné au toucher, l'achat reste le vrai parcours.
--
-- Où et qui : Features.BubbleTriggerDev (jeu DEV seulement, GameEnv.IsDev, ou Studio) ; Features.BubbleTrigger est IGNORÉ
-- (aucun chemin PROD). Ni TEST, ni LAB (GameEnv.IsDev, jamais IsDevLike), ni PROD. Admin : AdminService.IsAdmin, et en
-- ligne un UserId de Config/Admin.UserIds (le rang de groupe ne suffit pas ici). Interrupteur coupé ou hors environnement :
-- aucune commande créée (Init) et la ligne est refusée si on l'appelle (Handle) ; comportement d'avant exactement.
-- L'auteur est lu dans TextSource.UserId, jamais dans le texte. Réponse par le remote Notify existant (aucun remote neuf).
--
-- API (bancs) : BubbleTriggerService.Allowed() -> boolean ; BubbleTriggerService.Handle(player, text) -> (boolean, string)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Features = require(Shared.Config.Features)
local Admin = require(Shared.Config.Admin)
local GameEnv = require(Shared.Config.GameEnv)
local Net = require(Shared.Net.Net)

local AdminService = require(script.Parent.AdminService)
local BubbleService = require(script.Parent.BubbleService)

local BubbleTriggerService = {}

local COMMAND_NAME = "BubbleTriggerCommand"
local ALIAS = "/bubble"
local MAX_REPLY = 200

-- Studio, ou le serveur du jeu DEV strict ; l'interrupteur se relit à chaque appel (interrupteur à chaud).
function BubbleTriggerService.Allowed(): boolean
	if (Features :: any).BubbleTriggerDev ~= true then
		return false
	end
	if GameEnv.IsDev == true then
		return true
	end
	-- Studio : seulement sur la place du jeu DEV ou une place pas publiée (GameId 0) ; jamais Studio ouvert sur la place PROD,
	-- TEST ou LAB (accès aux API = vraies sauvegardes).
	local gameId = GameEnv.GameId
	return RunService:IsStudio() and (gameId == nil or gameId == 0 or gameId == GameEnv.DevGameId)
end

local function isAuthorised(player: Player): boolean
	if not AdminService.IsAdmin(player) then
		return false
	end
	return RunService:IsStudio() or table.find(Admin.UserIds, player.UserId) ~= nil
end

function BubbleTriggerService.Handle(player: Player, text: string): (boolean, string)
	if not BubbleTriggerService.Allowed() or not isAuthorised(player) then
		warn(`[BubbleTriggerService] refusé : {player.Name} ({player.UserId})`)
		return false, "Not allowed."
	end
	local argument = string.match(if type(text) == "string" then string.sub(text, 1, 100) else "", "^%S+%s+(%S+)")
	if argument == nil then
		BubbleService.ForceNext(player, nil)
		return true, "Forced bubble cleared."
	end
	local multiplier = tonumber(argument)
	if multiplier == nil then
		return false, "Usage: /bubble <multiplier> (or /bubble alone to clear)."
	end
	if not BubbleService.ForceNext(player, multiplier) then
		return false, `x{argument} is not in the current bubble table (or not for sale): nothing set.`
	end
	return true, `Your next treadmill bubble will be x{argument}.`
end

local function reply(player: Player, ok: boolean, message: string)
	if player.Parent ~= Players then
		return
	end
	pcall(function()
		Net.Server.Notify:Fire(player, string.sub(message, 1, MAX_REPLY), if ok then "Info" else "Warning")
	end)
end

local function createCommand()
	local ok, err = pcall(function()
		local TextChatService = game:GetService("TextChatService")
		local old = TextChatService:FindFirstChild(COMMAND_NAME)
		if old then
			old:Destroy()
		end
		local command = Instance.new("TextChatCommand")
		command.Name = COMMAND_NAME
		command.PrimaryAlias = ALIAS
		pcall(function()
			(command :: any).AutocompleteVisible = false
		end)
		command.Triggered:Connect(function(source: TextSource, text: string)
			local player = Players:GetPlayerByUserId(source.UserId)
			if player == nil then
				return
			end
			local okRun, okResult, message = pcall(BubbleTriggerService.Handle, player, text)
			if not okRun then
				warn(`[BubbleTriggerService] erreur de la commande : {okResult}`)
				reply(player, false, "Server error.")
				return
			end
			reply(player, okResult == true, if type(message) == "string" then message else "")
		end)
		command.Parent = TextChatService
	end)
	if not ok then
		warn(`[BubbleTriggerService] commande {ALIAS} pas créée : {err}`)
	end
end

function BubbleTriggerService.Init()
	if not BubbleTriggerService.Allowed() then
		return -- coupé ou hors Studio / DEV : aucune commande, comme avant
	end
	createCommand()
end

return BubbleTriggerService
