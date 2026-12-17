--!strict
-- Casse des magasins PNJ par l'objet ouvert puis porté (L-953, Clément 17/12, chantier F27 ; Features.StoreSmash /
-- StoreSmashDev). Lu par StoreSmashService (serveur), StoreSmashController (client) et Shared/StoreSmash.
-- Les durées, courbes et effets du rendu sont dans les modules de Clément (Controllers/StoreSmash), jamais ici.

local DeepFreeze = require(script.Parent.DeepFreeze)

local StoreSmash = {
	-- Clément (README F27) : « Après cinq secondes restaurer la façade » (les ouvriers travaillent pendant ce temps).
	RepairSeconds = 5,
	-- Décor hors du modèle du magasin qui casse avec lui (coque, flancs, panneaux…) : tag posé par Clément sur la pièce ou
	-- le modèle, avec l'attribut DecorStoreAttribute = StoreId du magasin (le nom de son modèle). Facultatif.
	DecorTag = "StoreSmashDecor",
	DecorStoreAttribute = "StoreId",
	-- Repère de la façade (origine au sol au milieu de la façade, +Z vers la rue) : attribut CFrame facultatif du modèle
	-- du magasin ; absent : déduit de Bounds et de Window (Shared/StoreSmash/Frame).
	FrameAttribute = "SmashFrame",
	-- Balayage du serveur (V0 techniques, pas des valeurs de jeu) : une comparaison toutes les SweepInterval s ; entre deux poses, des poses intermédiaires espacées
	-- d'au plus la moitié du plus petit côté du volume, SweepMaxSteps au plus ; au-delà de TeleportDistance studs entre
	-- deux images, c'est une téléportation : rien n'est balayé entre les deux.
	SweepInterval = 0.1,
	SweepMaxSteps = 8,
	TeleportDistance = 30,
	-- Le son du chantier de Clément n'est pas spatialisé : il ne joue que chez l'ouvreur et chez les clients dont la
	-- caméra est à HearDistance studs au plus du magasin au début de la session (V0, à régler par Clément).
	HearDistance = 150,
}

export type StoreSmash = typeof(StoreSmash)

return DeepFreeze(StoreSmash)
