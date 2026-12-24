--!strict
-- MomentOffer (Cantin 24/12) : le serveur vient de bloquer un joueur, et un achat le débloquerait. Il le dit au client juste après
-- son message d'avant ; MomentOfferController choisit quoi proposer et quand. Le serveur ne propose ni ne vend rien ici : un achat
-- passe par BuyItem ou la boutique Robux, comme toujours. Interrupteurs lus à chaque fois ; coupés : rien n'est envoyé, comme avant.
--   Weapon    vitrine d'un magasin pas cassée à temps, à chacun de ceux qui l'ont frappée (WindowService) ; Features.WeaponOfferOnFail
--   Displays  « All your displays are full! » (InventoryService) ; Features.DisplayOfferOnFull
--
-- API
--   MomentOffer.On(moment) -> boolean
--   MomentOffer.Send(player, moment, zone?)   serveur ; zone : celle du magasin (Weapon)

export type Moment = "Weapon" | "Displays"

local MomentOffer = {}

MomentOffer.Remote = "MomentOffer"
MomentOffer.Switches = { Weapon = "WeaponOfferOnFail", Displays = "DisplayOfferOnFull" } :: { [Moment]: string }

function MomentOffer.On(moment: Moment): boolean
	local ok, on = pcall(function(): boolean
		return (require(script.Parent.LiveFeatures) :: any).On(MomentOffer.Switches[moment])
	end)
	return ok and on == true
end

function MomentOffer.Send(player: Player, moment: Moment, zone: number?)
	pcall(function() (require(script.Parent.Friction) :: any).Blocked(player, moment, zone) end) -- L-1048 : compté, même offre coupée
	if not MomentOffer.On(moment) then
		return
	end
	local ok, err = pcall(function()
		local Net = require(script.Parent.Net.Net) :: any
		Net.Server[MomentOffer.Remote]:Fire(player, moment, zone)
	end)
	if not ok then
		warn(`[MomentOffer] {moment} pas envoyé à {player.Name} : {err}`)
	end
end

return MomentOffer
