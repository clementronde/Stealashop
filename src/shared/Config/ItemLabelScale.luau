--!strict
-- Étiquette des objets proportionnelle à leur taille (Cantin, 17/12 tard ; Features.ItemLabelScale / ItemLabelScaleDev) :
-- « l'UI qui est marquée, le poids, le nom, la mutation : il faut que ça suive le poids, que ça soit proportionnel. Le plus
-- petit item, c'est 10 kilos : 10 kilos, tu l'associes à la taille de l'UI actuelle. Ensuite, au fur et à mesure que l'item
-- grossit, tu adaptes cette taille avec la grosseur de l'item. »
-- Valeurs seulement ; règle dans Shared/ItemLabelScale, branchement dans ItemLabelScaleController (client).
-- Unités : kg, multiplicateurs (×1 = la taille d'aujourd'hui).

local DeepFreeze = require(script.Parent.DeepFreeze)

local ItemLabelScale = {
	-- Cantin 17/12 : poids qui garde l'étiquette d'aujourd'hui (×1).
	ReferenceKg = 10,
	-- V0 : jamais plus petite qu'aujourd'hui (objet de moins de 10 kg, objet réduit pour tenir sur son présentoir).
	MinFactor = 1,
	-- Aucun plafond (Cantin 17/12 : « pas de plafond ») ; une limite se mettrait ici (nil = aucune).
	MaxFactor = nil :: number?,
	-- Étiquettes posées par le serveur dans le modèle de l'objet (exposé, en main : BB_Item ; porté et tombé au sol : BB_Carry).
	Labels = { "BB_Item", "BB_Carry" },
	-- V0 : la distance d'affichage (MaxDistance) grandit comme l'étiquette ; sans ça, l'étiquette d'un objet de 10 000 kg (posée
	-- au-dessus d'un objet de plusieurs centaines de studs) ne se verrait jamais. Coupé : distance de Clément, telle quelle.
	ScaleMaxDistance = true,
}

export type ItemLabelScale = typeof(ItemLabelScale)

return DeepFreeze(ItemLabelScale)
