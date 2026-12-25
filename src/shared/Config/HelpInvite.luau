--!strict
-- Conseil après une capture (vague 73, a256 ; liaison L-242 point 6, écran UI_HelpInvite de Clément) : lu par
-- Controllers/HelpInviteController (client). Après une capture par un vigile ou la police (remote CatchScene, la
-- scène finie), si le joueur n'avait pas la force (Damage) ou la vitesse (ShownSpeed) conseillées du magasin le plus
-- proche (Shared/AdvicePanel.levels : pas « vert »), la carte propose d'inviter un ami. Aucune règle de jeu.
-- Textes de Clément (L-242) ; le reste : V0 proposés, absents du doc.

local DeepFreeze = require(script.Parent.DeepFreeze)

local HelpInvite = {
	Enabled = true,
	Screen = "UI_HelpInvite",
	Card = "Card",
	Message = "Card.Message",
	InviteButton = "Card.InviteButton",
	CloseButton = "Card.CloseButton",
	-- L-242 : le début en jaune (RichText).
	StrengthText = '<font color="#FFD23A">Not strong enough?</font> Invite a friend to help you rob this store!',
	SpeedText = '<font color="#FFD23A">Not fast enough?</font> Invite a friend to help you rob this store!',
	-- V0 : les deux manquent → le conseil de force (on ne passe pas la vitrine sans elle).
	Delay = 0.3, -- V0 : s après la fin de la scène de capture (CatchSceneController) avant la carte
	MaxWait = 8, -- V0 : s au plus à attendre la fin de la scène
	Duration = 10, -- V0 : la carte s'éteint seule après ces secondes (0 = jamais)
	Cooldown = 60, -- V0 : s au moins entre deux cartes
	-- Décision de Cantin du 18/11 (B5, « la nuit devrait mettre le message quand meme ») : le conseil aussi après une
	-- arrestation de nuit (avant : false, V0).
	Night = true,

	-- Cantin 22/12 (L-977 point 7 ; Features.SpeedOfferOnCatch) : attrapé de jour dans la zone Zone, Speed affichée sous celle du
	-- panneau : l'offre ×2 Speed à la place du conseil, une fois par séance. Le gamepass à vie (19 R$), pas le ×2 de 30 min
	-- (SpeedX2) vendu au même prix : à prix égal, on ne propose que le meilleur des deux.
	SpeedOffer = {
		Zone = 2, -- la seule zone de l'offre quand Features.SpeedOfferAllZones est coupé (allumé : toutes, Cantin 24/12)
		PassKey = "DoubleSpeed", -- Config/Monetization.PassByKey
		-- Bouton facultatif de Clément dans la carte (Price.Amount = le prix), montré seulement pour l'offre. Absent : la boutique
		-- Robux de Clément s'ouvre sur l'onglet ShopTab, où est la carte ×2 Speed.
		Button = "Card.SpeedButton",
		Price = "Card.SpeedButton.Price.Amount",
		Text = '<font color="#FFD23A">Not fast enough?</font> ×2 Speed doubles your treadmill gains.', -- V0
		-- Clément 24/12 (L-977 point 7 ; Features.SpeedOfferNextTier) : le palier suivant de l'échelle Speed (×2 à ×64) ; PassKey ne
		-- sert plus que si TrainingTiers est coupé. %d = le multiplicateur du palier. Cadre facultatif Offer, à la place
		-- d'AdviceIcon et de Message ; sans lui, TierText dans Message. Prix lu chez Roblox ; Buy : pas (encore) lu. PriceBox prend
		-- la position de son attribut Place<prix affiché> (« Place199 », UDim2) s'il existe.
		Offer = "Card.SpeedOffer",
		OfferIcon = "Card.SpeedOffer.OfferIcon",
		OfferLine = "Card.SpeedOffer.OfferLine",
		Line = "Get ×%d Speed!",
		TierText = '<font color="#FFD23A">Not fast enough?</font> Get ×%d Speed!',
		AdviceIcon = "Card.Icon",
		PriceBox = "Card.SpeedButton.Price",
		PlaceAttribute = "Place",
		Buy = "Buy",
		-- L-977 point 7 (Clément 25/12 ; Features.SpeedPackOffer) : UI_SpeedShop, textes de Clément. %s : la Speed qui manque ; %d : la zone.
		PackNeed = "You need %s more Speed",
		PackTarget = "to outrun Zone %d guards",
		ZoneIcon = "UI_Icon_Zone%d", -- Decal d'Assets/Icons
		ShopTab = "Gamepasses",
		ShopScreen = "UI_RobuxShop_v2",
	},
}

export type HelpInvite = typeof(HelpInvite)

return DeepFreeze(HelpInvite)
