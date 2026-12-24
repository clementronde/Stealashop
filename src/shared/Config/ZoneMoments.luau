--!strict
-- Moments et petite pluie des zones (L-1038, Clément 24/12 ; Features.ZoneCalmMoments, ZoneAmbience) : quand ils partent
-- (ZoneLifeController). Durées et distances de Clément : docs/claude/notes/2026-12-24_zones_vivantes.md, sauf celles marquées V0.
-- Ce qu'on voit (gestes, tailles, couleurs) est dans Shared/ZoneLife, son module, jamais ici. Unités : secondes, studs.

local DeepFreeze = require(script.Parent.DeepFreeze)

export type Moment = {
	Make: string, -- fonction de Shared/ZoneLife
	Model: string, -- dans ReplicatedStorage/Assets/FX/ZoneLife
	Pieces: { string }, -- pièces que la fonction attend, chacune avec son attribut Offset : il en manque une, rien ne part
	Layers: { string }?, -- la pluie : boîtes d'émission (ParticleEmitter et attributs de LayerAttributes)
}

local ZoneMoments = {
	-- Zone → ce qui y passe. Une zone validée de plus par Clément : une ligne.
	Zones = {
		[1] = { Make = "Umbrella", Model = "FX_Umbrella", Pieces = { "Red", "White", "Shaft", "Handle" } },
		[2] = {
			Make = "Crab",
			Model = "FX_Crab",
			Pieces = { "Shell", "Belly", "Eyes", "Pupils", "LegsA", "LegsB", "ArmR", "ArmL", "ClawR", "ClawL" },
		},
		[3] = {
			Make = "Sleigh",
			Model = "FX_Sleigh",
			Pieces = { "Body", "Runners", "Sack", "SantaRed", "SantaSkin", "SantaWhite", "Deer", "Nose", "Antlers", "Harness", "Legs" },
		},
		[10] = { Make = "DryGrass", Model = "FX_DryGrass", Pieces = { "Light", "Dark", "Puff" } },
		[11] = { Make = "Rain", Model = "FX_Rain", Pieces = { "Puddle", "Ripple", "Crown" }, Layers = { "Near", "Curtain", "Back" } },
	} :: { [number]: Moment },
	LayerAttributes = { "Alive", "Near", "Far", "Width", "Height" },

	StayTime = 8, -- dans la zone depuis
	GuardRange = 90, -- un vigile qui poursuit quelqu'un plus près : rien
	GapMin = 60, -- depuis la fin du dernier moment, au hasard entre les deux
	GapMax = 100,
	RainFirst = 180, -- première pluie au plus tôt, depuis l'arrivée dans le jeu (V0 : « après 3 minutes au plus tôt »)
	RainGapMin = 8 * 60, -- d'une pluie à la suivante, au hasard entre les deux
	RainGapMax = 12 * 60,
	RainMinQuality = 4, -- qualité graphique réglée à la main à 1, 2 ou 3 : pas de pluie

	PollTime = 1, -- V0 : entre deux regards quand rien ne passe (aucun travail par image)
	CheckTime = 0.25, -- V0 : entre deux regards aux conditions pendant un moment
	OriginRetry = 5, -- V0 : repère de la zone pas encore là (streaming)

	-- Commande de chat « /moment » (ZoneMomentTriggerService ; Studio et jeu DEV, admins) : attribut du Player, un nombre qui
	-- change à chaque demande ; le client joue le moment de sa zone sans attendre, ou dit ce qui l'empêche.
	TestAlias = "/moment",
	TestAttribute = "ZoneMomentTest",
	Messages = {
		Playing = "Zone %d moment: %s.",
		Refused = "Zone %d: no moment now, %s.",
	},
}

export type ZoneMoments = typeof(ZoneMoments)

return DeepFreeze(ZoneMoments)
