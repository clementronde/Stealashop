--!strict
-- Série de vols (Cantin 21/12 : « une aura pour les séries de vols qu'une personne fait sans se faire choper, sans se faire
-- taper une seule fois »). Lu par StealStreakService (serveur, Features.StealStreak) et StealStreakAuraController (client,
-- Features.StealStreakAura). Valeurs V0 proposées (21/12), à régler avec Cantin.

local DeepFreeze = require(script.Parent.DeepFreeze)

local StealStreak = {
	-- Attributs du Player, posés par le serveur seulement ; absents à 0.
	Attribute = "StealStreak", -- vols réussis d'affilée
	TierAttribute = "StealStreakTier", -- palier atteint (1 à #Tiers)
	Tiers = { 3, 5, 10 }, -- V0 (21/12) : vols d'affilée pour chaque palier

	-- Objets rapportés qui ne sont pas des vols (début du StoreId d'UnboxService.OnItemStowed) : Fortune Tower et pluie d'objets.
	-- Camion et fourgon blindé comptent comme un magasin (V0).
	NotThefts = { "Truck_Fortune_", "Truck_ItemRain", "Truck_EventAction_" }, -- L-1023 : caisses de DISCO et METEOR SHOWER
	-- Portages ratés (CarryService.OnCarryEnded) qui valent une capture : agent de sécurité et piège d'une boutique. Les coups
	-- de batte et les vigiles ont leurs propres événements.
	CaughtReasons = { Bodyguard = true, Trap = true } :: { [string]: boolean },

	-- Aura du palier N : modèle de Clément ReplicatedStorage/Assets/<ModelPrefix>N ; repli provisoire : étincelles à la
	-- couleur et au débit (particules par seconde) du palier.
	ModelPrefix = "FX_StealStreak_",
	Fallback = {
		{ Color = Color3.fromRGB(255, 214, 92), Rate = 6 },
		{ Color = Color3.fromRGB(255, 138, 48), Rate = 12 },
		{ Color = Color3.fromRGB(255, 64, 64), Rate = 20 },
	},
}

export type StealStreak = typeof(StealStreak)

return DeepFreeze(StealStreak)
