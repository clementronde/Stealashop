--!strict
-- VipChatTagController (L-804, client ; Features.VIPPass / VIPPassDev, Config/Monetization.VIP) : tag « [VIP] » devant le
-- nom des porteurs du gamepass VIP dans le chat (TextChatService.OnIncomingMessage), en or (Monetization.VIP.ChatTagColor,
-- celui du titre VIP). Porteur = attribut PassVIP du Player, posé par le serveur seul (MonetizationService) ; affichage
-- seulement, rien n'est envoyé au serveur.
-- Le jeu n'a aucun autre préfixe de chat aujourd'hui : ce module est le seul à poser OnIncomingMessage (un 2e devrait passer
-- par PrefixFor plutôt que de le remplacer). Ancien chat (LegacyChatService) ou offre VIP coupée : rien n'est branché.
--
-- API :
--   VipChatTagController.PrefixFor(player, prefix) -> string?   préfixe avec le tag, ou nil (pas VIP, coupé, aucun joueur)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Monetization = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Monetization"))

local PASS_ATTRIBUTE = "PassVIP" -- Pass<Clé> de MonetizationService

local VipChatTagController = {}

function VipChatTagController.PrefixFor(player: Player?, prefix: string): string?
	local vip = Monetization.VIP
	if not vip.Live or player == nil or player:GetAttribute(PASS_ATTRIBUTE) ~= true then
		return nil
	end
	return string.format('<font color="%s">%s</font> %s', vip.ChatTagColor, vip.ChatTag, prefix)
end

-- Branche le préfixe sur le nouveau chat (TextChatService) ; l'ancien chat : rien.
local function bind()
	local TextChatService = game:GetService("TextChatService")
	if TextChatService.ChatVersion ~= Enum.ChatVersion.TextChatService then
		return
	end
	local chat: any = TextChatService
	chat.OnIncomingMessage = function(message: TextChatMessage): TextChatMessageProperties?
		local source = message.TextSource
		local player = if source then Players:GetPlayerByUserId(source.UserId) else nil
		local prefix = VipChatTagController.PrefixFor(player, message.PrefixText)
		if prefix == nil then
			return nil
		end
		local properties = Instance.new("TextChatMessageProperties")
		properties.PrefixText = prefix
		return properties
	end
end

function VipChatTagController.Start()
	if not Monetization.VIP.Live then
		return
	end
	local ok, err = pcall(bind :: any) -- :: any : sans lui, l'ancien solveur croit que pcall ne renvoie qu'une valeur
	if not ok then
		warn(`[VipChatTag] tag [VIP] du chat pas branché : {err}`)
	end
end

return VipChatTagController
