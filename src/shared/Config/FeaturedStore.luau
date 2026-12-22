--!strict
-- Magasin vedette de l'aube (Features.FeaturedStore ; FeaturedStoreService) : à chaque lever du jour, un magasin PNJ reçoit
-- quelques colis garantis d'une rareté au-dessus du colis typique de sa zone, jusqu'à la nuit (nouveau tirage des rayons).
-- Toutes les valeurs sont des V0 du code (23/12), à décider par Cantin.

local DeepFreeze = require(script.Parent.DeepFreeze)

local FeaturedStore = {
	-- Colis relevés dans le magasin vedette, au plus (moins si le rayon n'a pas assez de colis en dessous de cette rareté).
	Boxes = 2,
	-- [zone] = ce nombre pour une zone. Zone 3 : un Rare y fait 2 % des colis et vaut 15 colis moyens.
	BoxesByZone = { [3] = 1 } :: { [number]: number },

	-- Joueurs très écartés : quand la zone médiane des présents dépasse d'au moins MedianGap zones celle du moins avancé, une
	-- aube sur deux va dans la zone médiane.
	MedianGap = 2,

	-- Annonce à tout le serveur (Shared/Announce). {store} = nom du magasin, {rarity} = rareté en couleur,
	-- {count} = colis relevés, {zone} = zone du magasin.
	OneText = "{store} has a guaranteed {rarity} box!",
	ManyText = "{store} has {count} guaranteed {rarity} boxes!",
	Detail = "Featured store · Zone {zone} · until nightfall",
	Hold = 5, -- s à l'écran, comme l'annonce de l'aube (Config/Announce.DawnBoxHold)
}

export type FeaturedStore = typeof(FeaturedStore)

return DeepFreeze(FeaturedStore)
