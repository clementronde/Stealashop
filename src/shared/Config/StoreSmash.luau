--!strict
-- Casse des magasins PNJ par l'objet ouvert puis porté (L-953, Clément 17/12, chantier F27 ; Features.StoreSmash /
-- StoreSmashDev). Lu par StoreSmashService (serveur), StoreSmashController (client) et Shared/StoreSmash.
-- Les durées, courbes et effets du rendu sont dans les modules de Clément (Controllers/StoreSmash), jamais ici.

local DeepFreeze = require(script.Parent.DeepFreeze)

local StoreSmash = {
	-- Clément (README F27) : « Après cinq secondes restaurer la façade » (les ouvriers travaillent pendant ce temps).
	RepairSeconds = 5,
	-- Réparations montrées en même temps par un client (WindowRepairController, Features.WindowRepairWorkers), les plus
	-- proches de la caméra : au tactile, puis ailleurs. V0 (Cantin 22/12, demande ; à l'aube, tout le couloir se répare d'un coup).
	RepairMaxScenesTouch = 2,
	RepairMaxScenes = 4,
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
	-- Son du chantier de Clément (F27-R2, Controllers/StoreSmash/Son) : spatialisé, portée des émetteurs 3D (RollOffMaxDistance)
	-- en studs ; créé pour chaque session chez tous les clients (V0, à régler par Clément).
	HearDistance = 150,
	-- Colis et étagères jamais cassés (Cantin 18/12 ; Features.SmashKeepShelves, Shared/StoreSmash/Shelves) : tout le dossier
	-- ShelfBoxes du magasin (colis, objets posés) et chaque pièce du présentoir d'un ShelfSlot : pièce dont le centre est à
	-- KeepRadius studs au plus du ShelfSlot à l'horizontale, entre KeepBelow studs sous lui et KeepAbove au-dessus, et dont
	-- le plus grand côté fait KeepMaxSize studs au plus (jamais le sol, les murs ni une coque). V0 techniques mesurées dans
	-- la place DEV (18/12) : présentoirs de 5,3 studs au plus, pièces à 2,8 studs du ShelfSlot au plus, de 2,2 sous lui
	-- à 2,9 au-dessus ; deux ShelfSlot d'un magasin à 15 studs au moins.
	KeepRadius = 4,
	KeepBelow = 5,
	KeepAbove = 4,
	KeepMaxSize = 8,
}

export type StoreSmash = typeof(StoreSmash)

return DeepFreeze(StoreSmash)
