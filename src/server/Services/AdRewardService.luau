--!strict
-- AdRewardService (L-911, Clément le 15/12 : « un bouton carré avec la possibilité de regarder une pub pour avoir 30 secondes
-- de vitesse ×2 sur le tapis ; ce bouton n'est disponible que sur le tapis ») : pub récompensée du tapis, côté serveur.
-- Interrupteur : Features.TreadmillAd (TreadmillAdDev dans le jeu DEV), lu au démarrage (Monetization.TreadmillAd.Live).
-- Réglages : Config/Monetization.TreadmillAd. Écran : TreadmillAdController (client, UI_TreadmillAd_F2R de Clément).
-- Doc Roblox : production/promotion/rewarded-video-ads, AdService.
--
-- Déroulé :
--   1. le client (sur son tapis, pub disponible d'après AdService:GetAdAvailabilityNowAsync) envoie TreadmillAdRequest,
--      sans argument ;
--   2. ici, refus (réponse TreadmillAdResult au seul joueur, rien d'autre) : « Off » (coupé, produit à 0, achats coupés du
--      jeu TEST), « NotOnTreadmill » (pas en séance sur son tapis : TrainingService.IsTraining, qui n'accepte que le
--      propriétaire de la parcelle), « Active » (boost de la pub en cours), « Busy » (une pub déjà en cours pour lui),
--      « Cooldown » (demande acceptée il y a moins de Cooldown s) ; sinon AdService:CreateAdRewardFromDevProductId(Id) puis
--      AdService:ShowRewardedVideoAdAsync(player, récompense) (yield pendant la pub), dans un pcall : la réponse est le nom de
--      l'Enum.ShowAdResult (« ShowCompleted », « AdNotReady »…), « Error » sur une erreur ;
--   3. pub vue en entier : Roblox envoie un reçu du produit (ProductPurchaseChannel.AdReward) à MarketplaceService
--      .ProcessReceipt, tenu par MonetizationService : même chemin idempotent qu'un achat (PurchaseId noté dans le profil avec
--      le don, sauvegarde attendue avant PurchaseGranted, don raté dans PendingGrants) : une seule récompense par reçu. Le don
--      appelle AdRewardService.Grant. Un reçu de ce produit acheté en Robux (fenêtre ouverte hors du jeu) donne la même chose.
--   4. Grant : ×Multiplier sur les gains du tapis pendant Seconds s exactes (os.clock), en mémoire seulement ; un reçu pendant
--      un boost ajoute Seconds à sa fin. Attribut Attribute du Player = heure serveur de fin (Timer de la carte), retiré à la
--      fin. Le ×2 passe par l'accroche TrainingService.GetGainMultiplier (comme le produit ×2 Speed, L-886) : il ne vaut que
--      sur le tapis, bulles du tapis comprises (TrainingService.GainPerSecond).
--      Cantin (15/12) : « il y a un compteur de 30 secondes, ça lui fait x2 sur le tapis. S'il rentre ou il sort, il y a
--      encore 30 secondes, le compteur il continue » : le reçu donne toujours le boost, même si le joueur a quitté le tapis
--      pendant la pub ; le compteur part de la remise et continue sur le tapis comme en dehors ; seule la DEMANDE de pub
--      (et la carte, côté client) exige d'être sur son tapis.
-- Coupé (ou Id à 0) : ni accroche, ni remote écouté, ni produit vendu (MonetizationService ne l'enregistre pas) : comme avant.
-- La pub n'est jamais obligatoire : rien dans le jeu ne l'attend.
--
-- API (côté serveur) :
--   AdRewardService.Live() -> boolean            vendu sur ce serveur (Live, Id ≠ 0, achats pas coupés)
--   AdRewardService.Factor(player) -> number     Multiplier pendant le boost, 1 sinon (sans yield)
--   AdRewardService.Grant(player) -> (boolean, string)   don d'un reçu (sans yield) ; false : rien donné
--   AdRewardService.Request(player) -> string    la demande du remote (yield pendant la pub) ; rend la réponse envoyée
--   AdRewardService.EndsAt(player) -> number?    heure serveur de fin du boost en cours, nil sans

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Monetization = require(Shared.Config.Monetization)
local Net = require(Shared.Net.Net)
local TrainingService = require(script.Parent.TrainingService)

local AD = Monetization.TreadmillAd

type Boost = {
	untilAt: number, -- os.clock() de fin
	endsAt: number, -- heure serveur de fin (attribut)
}

local AdRewardService = {}
-- Après TrainingService (100) et MonetizationService (150) : son accroche s'ajoute à la leur.
AdRewardService.Priority = 160

local boosts: { [Player]: Boost } = {}
local asking: { [Player]: boolean } = {}
local lastAsk: { [Player]: number } = {}
local said = false

local function finite(value: any): number
	return if type(value) == "number" and value == value and value > -math.huge and value < math.huge then value else 0
end

local function reply(player: Player, result: string): string
	pcall(function()
		(Net.Server :: any).TreadmillAdResult:Fire(player, result)
	end)
	return result
end

function AdRewardService.Live(): boolean
	return AD.Live == true and finite(AD.Id) > 0 and not Monetization.PurchasesDisabled
end

function AdRewardService.Factor(player: Player): number
	local boost = boosts[player]
	if boost and os.clock() < boost.untilAt then
		return finite(AD.Multiplier)
	end
	return 1
end

function AdRewardService.EndsAt(player: Player): number?
	local boost = boosts[player]
	return if boost and os.clock() < boost.untilAt then boost.endsAt else nil
end

function AdRewardService.Grant(player: Player): (boolean, string)
	local seconds = finite(AD.Seconds)
	if seconds <= 0 or finite(AD.Multiplier) < 1 then
		return false, "Monetization.TreadmillAd mal réglé (Seconds > 0, Multiplier ≥ 1)"
	end
	if player.Parent ~= Players then
		return false, "joueur absent"
	end
	local clock = os.clock()
	local current = boosts[player]
	local left = if current and current.untilAt > clock then current.untilAt - clock else 0
	local boost: Boost = { untilAt = clock + left + seconds, endsAt = Workspace:GetServerTimeNow() + left + seconds }
	boosts[player] = boost
	player:SetAttribute(AD.Attribute, boost.endsAt)
	pcall(function()
		(Net.Server :: any).Notify:Fire(player, string.format(AD.Text, math.floor(left + seconds + 0.5)), "Success")
	end)
	task.delay(left + seconds, function()
		if boosts[player] == boost then
			boosts[player] = nil
			if player.Parent == Players then
				player:SetAttribute(AD.Attribute, nil)
			end
		end
	end)
	return true, `×{AD.Multiplier} tapis {math.floor(left + seconds + 0.5)} s{if left > 0 then " (boost en cours prolongé)" else ""}`
end

function AdRewardService.Request(player: Player): string
	if not AdRewardService.Live() then
		return reply(player, "Off")
	end
	if asking[player] then
		return reply(player, "Busy")
	end
	if AdRewardService.Factor(player) > 1 then
		return reply(player, "Active")
	end
	if not TrainingService.IsTraining(player) then
		return reply(player, "NotOnTreadmill")
	end
	local clock = os.clock()
	if clock - (lastAsk[player] or -math.huge) < finite(AD.Cooldown) then
		return reply(player, "Cooldown")
	end
	lastAsk[player] = clock
	asking[player] = true
	local ok, result = pcall(function(): any
		local ads: any = game:GetService("AdService")
		local reward = ads:CreateAdRewardFromDevProductId(AD.Id)
		return ads:ShowRewardedVideoAdAsync(player, reward)
	end)
	asking[player] = nil
	if player.Parent ~= Players then
		return "Gone"
	end
	if not ok then
		warn(`[AdRewardService] pub du tapis : {result}`)
		return reply(player, "Error")
	end
	local name = if typeof(result) == "EnumItem" then (result :: any).Name else tostring(result)
	return reply(player, string.match(name, "([%w_]+)$") or "Error")
end

function AdRewardService.Init()
	Players.PlayerRemoving:Connect(function(player: Player)
		boosts[player] = nil
		asking[player] = nil
		lastAsk[player] = nil
	end)
	if not AdRewardService.Live() then
		if AD.Live == true and not said then
			said = true
			print("[AdRewardService] pub du tapis allumée mais produit AdSpeedX2 pas créé dans ce jeu (Id 0) ou achats coupés : rien de proposé")
		end
		return
	end
	local baseGain = TrainingService.GetGainMultiplier
	TrainingService.GetGainMultiplier = function(player: Player, kind: any): number
		return baseGain(player, kind) * AdRewardService.Factor(player)
	end
	local ok, err = pcall(function()
		(Net.Server :: any).TreadmillAdRequest:Connect(function(player: Player)
			AdRewardService.Request(player)
		end)
	end)
	if not ok then
		warn(`[AdRewardService] Net.Server.TreadmillAdRequest : {err}`)
	end
	print(`[AdRewardService] pub du tapis branchée : ×{AD.Multiplier} pendant {AD.Seconds} s (produit {AD.Id})`)
end

return AdRewardService
