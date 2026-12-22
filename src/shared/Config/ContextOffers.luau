--!strict
-- Offres Robux proposées selon l'endroit (L-817, L-905 ; accords de principe de Cantin du 14/12, gardées en Réserve). Lu par
-- Config/Monetization (produits), ContextOfferService (règles, profil) et le futur écran UI_ContextOffer de Clément.
--
-- Hors vente partout : aucun produit créé (Ids à 0 dans Config/Monetization et Config/ProductIds), interrupteurs éteints.
--   Features.ContextOffers / …Dev      l'effet de ce qui est payé, et la proposition ; éteint : les reçus restent à Roblox ;
--   Feature de chaque ligne / …Dev     la vente de cette offre seule ; éteint : ce qui est payé est livré et sert quand même.
-- Une offre à Price 0 ou à Uses 0 (« à fixer par Cantin ») n'est jamais proposée, même allumée et créée.

local DeepFreeze = require(script.Parent.DeepFreeze)

export type Offer = {
	Key: string, -- clé du produit (Config/ProductIds), du compteur dans le profil et de l'attribut du Player
	Feature: string, -- interrupteur de sa vente (Config/Features)
	Price: number, -- Robux ; 0 = à fixer par Cantin : pas proposée
	Uses: number?, -- utilisations par achat ; 0 = à fixer par Cantin : pas proposée. nil : verrou (LockMinutes)
	LockMinutes: number?, -- minutes de verrou de sa boutique, par le chemin de Lock 10 min (SkillTreeService.LockFor)
	DisplayName: string,
	Effect: string,
}

local ContextOffers = {
	Offers = {
		-- L-817 : dans sa boutique.
		{ Key = "ShopLock30", Feature = "ContextShopLock30", Price = 19, LockMinutes = 30, DisplayName = "Lock 30 min", Effect = "Your shop locked for 30 min" },
		-- L-817 : devant la porte d'une autre boutique. Une porte par achat.
		{ Key = "DoorSmash", Feature = "ContextDoorSmash", Price = 19, Uses = 1, DisplayName = "One-Hit Door", Effect = "Your next shop door breaks in 1 hit" },
		-- L-905 : devant la vitrine d'un magasin PNJ. Une vitrine par achat. Prix : à fixer par Cantin.
		{ Key = "WindowSmash", Feature = "ContextWindowSmash", Price = 0, Uses = 1, DisplayName = "One-Hit Window", Effect = "Your next store window breaks in 1 hit" },
		-- L-905 : dans une boutique ouverte au vol. Prix et nombre de prises par achat : à fixer par Cantin.
		{ Key = "QuickGrab", Feature = "ContextQuickGrab", Price = 0, Uses = 0, DisplayName = "Quick Grab", Effect = "Steal from players without holding" },
	} :: { Offer },
	Interval = 1, -- s entre deux relevés (offre proposée, verrou payé restant)
	-- Sur le Player : clé de l'offre proposée à cet endroit (absent : aucune), lue par la carte UI_ContextOffer.
	Attribute = "ContextOffer",
	-- Sur le Player, %s = Key : utilisations payées qui lui restent (absent : aucune).
	UsesAttribute = "Paid%s",
	Messages = {
		DoorSmash = "One-Hit Door ready: the next shop door you hit breaks!",
		WindowSmash = "One-Hit Window ready: the next store window you hit breaks!",
		QuickGrab = "Quick Grab ready: just tap to steal!",
	},
}

return DeepFreeze(ContextOffers)
