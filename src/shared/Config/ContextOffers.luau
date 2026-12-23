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
		{ Key = "DoorSmash", Feature = "ContextDoorSmash", Price = 19, Uses = 1, DisplayName = "One-Hit Door", Effect = "Break this shop's door in 1 hit" },
		-- L-905 : devant la vitrine d'un magasin PNJ. Une vitrine par achat. Prix : à fixer par Cantin.
		{ Key = "WindowSmash", Feature = "ContextWindowSmash", Price = 0, Uses = 1, DisplayName = "One-Hit Window", Effect = "Break this store's window in 1 hit" },
		-- L-905 : dans une boutique ouverte au vol. Prix et nombre de prises par achat : à fixer par Cantin.
		{ Key = "QuickGrab", Feature = "ContextQuickGrab", Price = 0, Uses = 0, DisplayName = "Quick Grab", Effect = "Steal from players without holding" },
	} :: { Offer },
	Interval = 1, -- s entre deux relevés (offre proposée, verrou payé restant)
	-- Limites de jeu, V0 conseillées à Cantin (A19 à A22, 23/12), pas encore tranchées. 0 = sans limite.
	Limits = {
		OneLock = 1, -- A19 : Lock 30 min pas proposé tant que sa boutique est déjà verrouillée
		DoorShopCooldown = 600, -- A20 : s entre deux portes d'un coup sur la même boutique, tous voleurs confondus
		WindowZonesAbove = 1, -- A21 : vitrine d'un coup, zones au plus au-dessus de la meilleure zone déjà braquée
		NoQuickGrabAfterSmash = 1, -- A22 : Quick Grab sans effet dans une boutique ouverte par une porte d'un coup
	},
	-- V0 : part des PV en dessous de laquelle une porte ou une vitrine est « presque cassée » : ni proposée, ni payée. 0 = jamais.
	MinTargetHP = 0.5,
	-- Sur le Player : clé de l'offre de cet endroit (absent : aucune), lue par la carte UI_ContextOffer. Paid<Key> absent :
	-- à acheter ; présent : déjà payée, le clic vise cette cible sans rien acheter.
	Attribute = "ContextOffer",
	-- Sur le Player, %s = Key : utilisations payées dont il peut se servir (absent : aucune, ou son tuto est en cours).
	UsesAttribute = "Paid%s",
	-- Sur la parcelle : true = sa porte a été ouverte par une porte d'un coup (A22), jusqu'à la casse suivante.
	SmashedAttribute = "OneHitDoor",
	Messages = {
		DoorSmash = "One-Hit Door ready: hit that shop door once!",
		WindowSmash = "One-Hit Window ready: hit that store window once!",
		QuickGrab = "Quick Grab ready: just tap to steal!",
	},
}

-- Quick Grab sert-il dans la boutique `plot` (A22) ? Même règle au serveur (ContextOfferService) et chez le client (HoldTime).
function ContextOffers.QuickGrabHere(plot: Instance): boolean
	return ContextOffers.Limits.NoQuickGrabAfterSmash == 0 or plot:GetAttribute(ContextOffers.SmashedAttribute) ~= true
end

-- Client (PvPController, UnboxController) : maintien de l'invite de vol dans `plot` : 0 avec une prise Quick Grab, sinon `normal`.
function ContextOffers.HoldTime(player: Player, plot: Instance?, normal: number): number
	local uses = player:GetAttribute(string.format(ContextOffers.UsesAttribute, "QuickGrab"))
	return if type(uses) == "number" and uses > 0 and plot ~= nil and ContextOffers.QuickGrabHere(plot) then 0 else normal
end

return DeepFreeze(ContextOffers)
