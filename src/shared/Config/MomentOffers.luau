--!strict
-- MomentOffers (Cantin 24/12) : l'achat proposé au moment où le joueur bloque : vitrine trop dure (Features.WeaponOfferOnFail) et
-- présentoirs pleins (Features.DisplayOfferOnFull). Lu par Controllers/MomentOfferController ; textes du bandeau : L-036 (anglais).
-- L'offre de Speed après une capture a ses réglages à part (Config/HelpInvite.SpeedOffer).

local DeepFreeze = require(script.Parent.DeepFreeze)

local MomentOffers = {
	PerItem = 1, -- V0 : fois par partie et par article proposé (une arme, un présentoir, l'étage, la carte +4 Displays)
	Delay = 1, -- V0 (s) : le message du refus (« Too slow! », « All your displays are full! ») se lit d'abord seul
	-- Bandeau « +1 présentoir » (UI_NextPurchase). V0 : le titre suit « NEW TREADMILL! » (L-1042), DisplayName reprend MoreSlots.
	DisplayTitle = "NEW DISPLAY!",
	DisplayName = "+1 DISPLAY",
	FloorName = "2ND FLOOR", -- le prochain achat est l'étage lui-même
	DisplayIcon = "UI_Icon_GP_Displays", -- Decal d'Assets/Icons, celui de la carte +4 Displays
	-- Carte +4 Displays de la boutique Robux, quand tout est acheté en argent du jeu.
	Pass = "ExtraStands", -- Config/Monetization.PassByKey
	ShopTab = "Gamepasses",
	ShopScreen = "UI_RobuxShop_v2",
}

export type MomentOffers = typeof(MomentOffers)

return DeepFreeze(MomentOffers)
