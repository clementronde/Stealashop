--!strict
-- Coups plus secs et course portée calée (a519, L-448 ; Clément, 2026-11-26, repasse animation point 12 : « oui »).
-- Lu par Shared/Anim/StrikeFeel (AnimationController, ShatterController, Reveal/Unbox), allumé par
-- Features.StrikeFeel / StrikeFeelDev. Le code ne retouche jamais l'animation de Clément : seulement le fondu au
-- lancement, la vitesse de lecture et un arrêt sur image, côté client, sur le joueur local.
-- Sources : « L-448 » : la ligne de la liaison ; « V0 » : V0 proposé (Cantin, 2026-11-27), absent du doc.

local DeepFreeze = require(script.Parent.DeepFreeze)

local AnimFeel = {
	-- Fondu (s) du lancement d'un coup : les animations du joueur au marqueur Impact, sans boucle (Contract/Animations :
	-- HitWindow, HitWindowHeavy, SwingBat, Unbox_*). L-448 : « de 0 à 0,03 s au lieu de 0,1 s » ; V0 : 0,03.
	StrikeFade = 0.03,
	-- a538 (L-505) : fondu (s) d'arrêt du coup précédent quand le coup suivant de la série est un autre (HitController,
	-- Features.HitVariants). V0 : 0,05, assez court pour 5 coups par seconde.
	VariantStopFade = 0.05,
	-- Arrêt sur impact (s) au marqueur Impact, sur la piste du coup seule (L-448 : « 40, 70 ou 100 ms selon le coup »).
	-- V0 : léger 40 ms (coups répétés vite), moyen 70 ms, lourd 100 ms (coup final ou outil lourd).
	Hitstop = {
		Default = 0.04, -- V0 : tout coup absent de la liste ci-dessous
		HitWindow = 0.04, -- V0 : léger, jusqu'à 5 coups par seconde
		HitWindowHeavy = 0.1, -- V0 : lourd (Marteau à la Disqueuse)
		-- a538 (L-505) : coups variés ; légers (poings, clé à molette, pied-de-biche) comme HitWindow, lourds et disqueuse
		-- comme HitWindowHeavy, pour garder le ressenti de chaque arme.
		Hit_Fists_Jab = 0.04,
		Hit_Fists_Hook = 0.04,
		Hit_Fists_Kick = 0.04,
		Hit_Light_Overhead = 0.04,
		Hit_Light_Side = 0.04,
		Hit_Light_Backhand = 0.04,
		Hit_Crowbar_Overhead = 0.04,
		Hit_Crowbar_Thrust = 0.04,
		Hit_Crowbar_Side = 0.04,
		Hit_Grinder_Cut = 0.1,
		Hit_Grinder_Sweep = 0.1,
		Hit_Heavy_Overhead = 0.1,
		Hit_Heavy_Side = 0.1,
		Hit_Heavy_Rising = 0.1,
		-- 02/12 (L-573, Clément) : 3 coups par arme lourde ; arrêt sur impact Marteau 40 ms, Hache 70 ms, Masse et disqueuse 100 ms.
		Hit_Hammer_Chop = 0.04,
		Hit_Hammer_Side = 0.04,
		Hit_Hammer_Backhand = 0.04,
		Hit_Sledge_Overhead = 0.1,
		Hit_Sledge_Side = 0.1,
		Hit_Sledge_Rising = 0.1,
		Hit_Axe_DiagDown = 0.07,
		Hit_Axe_DiagBack = 0.07,
		Hit_Axe_DiagUp = 0.07,
		Hit_Grinder_Rise = 0.1,
		-- 02/12 (L-584) : ventouse et poêle légères (40 ms), ancre et tronçonneuse lourdes (100 ms), V0.
		Hit_Plunger_Stick = 0.04,
		Hit_Plunger_Jab = 0.04,
		Hit_Plunger_Swat = 0.04,
		Hit_Pan_Flat = 0.04,
		Hit_Pan_Overhead = 0.04,
		Hit_Pan_Backhand = 0.04,
		Hit_Anchor_Overhead = 0.1,
		Hit_Anchor_Side = 0.1,
		Hit_Anchor_Rising = 0.1,
		Hit_Chainsaw_Cut = 0.1,
		Hit_Chainsaw_Sweep = 0.1,
		Hit_Chainsaw_Rise = 0.1,
		-- L-988 (Clément, 22/12) : coups corps entier, 40 ms. Les deux *_Finish : BodyHits.FinishStop, plus bas.
		Hit_Fists_Jab_Full = 0.04,
		Hit_Fists_Hook_Full = 0.04,
		Hit_Plunger_Stick_Full = 0.04,
		Hit_Plunger_Jab_Full = 0.04,
		Hit_Plunger_Swat_Full = 0.04,
		-- L-998 : masse, tronçonneuse, pioche et rame, lourds comme leurs coups d'avant ; les autres coups de L-998
		-- (poêle, clé, pied-de-biche, machette, massue tiki, hache de pierre) : Default, 40 ms, comme avant aussi.
		Hit_Sledge_Overhead_Full = 0.1,
		Hit_Sledge_Side_Full = 0.1,
		Hit_Sledge_Rising_Full = 0.1,
		Hit_Chainsaw_Cut_Full = 0.1,
		Hit_Chainsaw_Sweep_Full = 0.1,
		Hit_Chainsaw_Rise_Full = 0.1,
		Hit_Pickaxe_Dig = 0.1,
		Hit_Pickaxe_Side = 0.1,
		Hit_Pickaxe_Rip = 0.1,
		Hit_Pickaxe_Dig_Full = 0.1,
		Hit_Pickaxe_Side_Full = 0.1,
		Hit_Pickaxe_Rip_Full = 0.1,
		Hit_Oar_Row = 0.1,
		Hit_Oar_Slap = 0.1,
		Hit_Oar_Push = 0.1,
		Hit_Oar_Row_Full = 0.1,
		Hit_Oar_Slap_Full = 0.1,
		Hit_Oar_Push_Full = 0.1,
		-- L-1008 : les neuf dernières armes, l'arrêt du coup que chacune jouait avant.
		Hit_Shovel_Slap = 0.04,
		Hit_Shovel_Side = 0.04,
		Hit_Shovel_Scoop = 0.04,
		Hit_Shovel_Slap_Full = 0.04,
		Hit_Shovel_Side_Full = 0.04,
		Hit_Shovel_Scoop_Full = 0.04,
		Hit_Cactus_Slam = 0.04,
		Hit_Cactus_Swipe = 0.04,
		Hit_Cactus_Uppercut = 0.04,
		Hit_Cactus_Slam_Full = 0.04,
		Hit_Cactus_Swipe_Full = 0.04,
		Hit_Cactus_Uppercut_Full = 0.04,
		Hit_IcePick_Stab = 0.04,
		Hit_IcePick_Hook = 0.04,
		Hit_IcePick_Cross = 0.04,
		Hit_IcePick_Stab_Full = 0.04,
		Hit_IcePick_Hook_Full = 0.04,
		Hit_IcePick_Cross_Full = 0.04,
		Hit_Magma_Meteor = 0.1,
		Hit_Magma_Sweep = 0.1,
		Hit_Magma_Erupt = 0.1,
		Hit_Magma_Meteor_Full = 0.1,
		Hit_Magma_Sweep_Full = 0.1,
		Hit_Magma_Erupt_Full = 0.1,
		-- L-993 (23/12) : coups neufs des armes des zones 8 à 12 (V0 : ceux des armes dont elles prennent le geste).
		Hit_FishBone_Flick = 0.1,
		Hit_FishBone_Flick_Full = 0.1,
		Hit_FishBone_Lash = 0.1,
		Hit_FishBone_Lash_Full = 0.1,
		Hit_FishBone_Slap = 0.1,
		Hit_FishBone_Slap_Full = 0.1,
		Hit_MorningStar_Erupt = 0.1,
		Hit_MorningStar_Erupt_Full = 0.1,
		Hit_Trident_Stab = 0.1,
		Hit_Trident_Stab_Full = 0.1,
		Hit_Trident_Sweep = 0.1,
		Hit_Trident_Sweep_Full = 0.1,
		Hit_Trident_Thrust = 0.1,
		Hit_Trident_Thrust_Full = 0.1,
		Hit_Anchor_Overhead_Full = 0.1,
		Hit_Anchor_Rising_Full = 0.1,
		Hit_Anchor_Side_Full = 0.1,
		Hit_Axe_DiagBack_Full = 0.07,
		Hit_Axe_DiagDown_Full = 0.07,
		Hit_Axe_DiagUp_Full = 0.07,
		Hit_Grinder_Cut_Full = 0.1,
		Hit_Grinder_Rise_Full = 0.1,
		Hit_Grinder_Sweep_Full = 0.1,
		Hit_Obsidian_Cleave = 0.07,
		Hit_Obsidian_Cleave_Full = 0.07,
		Hit_Obsidian_Reap = 0.07,
		Hit_Obsidian_Reap_Full = 0.07,
		Hit_Obsidian_Rise = 0.07,
		Hit_Obsidian_Rise_Full = 0.07,
		SwingBat = 0.07, -- V0 : moyen
		Unbox_Kick = 0.07, -- V0 : moyen
		Unbox_Stomp = 0.07, -- V0 : moyen
		Unbox_Slam = 0.1, -- V0 : lourd, le coup qui casse le colis
	} :: { [string]: number },
	-- L-562 (Clément 29/11, Features.MovingKickSwap / MovingKickSwapDev) : en mouvement, un coup qui anime les jambes est
	-- remplacé par ceux de sa liste (Shared/Anim/HitVariants.forMotion).
	MovingKick = {
		MoveThreshold = 0.1, -- L-562 : Humanoid.MoveDirection.Magnitude au-dessus de laquelle le perso bouge
		Replace = {
			Hit_Fists_Kick = { "Hit_Fists_Jab", "Hit_Fists_Hook" }, -- L-562 : le seul coup qui garde ses jambes
		} :: { [string]: { string } },
	},
	-- L-988 (Clément, 22/12 ; Features.FullBodyHits / …Dev, Shared/Anim/BodyHits) : coups corps entier et joie sur la casse.
	-- « L-988 » : valeurs de sa note ; « V0 » : proposées ici.
	BodyHits = {
		-- L-988 : chaque coup corps entier et sa version haut du corps, jouée en mouvement ou quand le perso se met à marcher.
		Upper = {
			Hit_Fists_Jab_Full = "Hit_Fists_Jab",
			Hit_Fists_Hook_Full = "Hit_Fists_Hook",
			Hit_Plunger_Stick_Full = "Hit_Plunger_Stick",
			Hit_Plunger_Jab_Full = "Hit_Plunger_Jab",
			Hit_Plunger_Swat_Full = "Hit_Plunger_Swat",
			Hit_Fists_Finish = "Hit_Fists_Jab", -- V0 : le coup qui continue si le joueur part avant CheerStart
			Hit_Plunger_Finish = "Hit_Plunger_Stick", -- V0
		} :: { [string]: string },
		FinishStop = { Hit_Fists_Finish = 0.2, Hit_Plunger_Finish = 0.2 } :: { [string]: number }, -- L-988 : s, à l'Impact
		FinishRate = 0.07, -- L-988 : vitesse de la piste pendant cet arrêt (« pas figée net »)
		FinishShift = 0.067, -- s : Impact des *_Finish (0,20) moins celui du haut du corps (0,133)
		CheerStart = 0.5, -- L-988 : s ; seulement si l'image clé « CheerStart » n'est pas trouvée
		NoCheerFade = 0.1, -- L-988 : fondu d'arrêt sans joie
		CheerFade = 0.15, -- L-988 : fondu d'entrée de la joie après un coup normal, et de sortie si le joueur marche
		SwapFade = 0.05, -- V0 : fondu du corps entier vers le haut du corps (celui de VariantStopFade)
		DecideMaxWait = 1, -- V0 : marqueur CheerStart jamais venu (0,69 s d'habitude, arrêt compris) : pas de joie
		MaxSeconds = 2, -- V0 : plus rien ne bloque les coups après ce temps, animation chargée ou non
		StrikeMemory = 2, -- V0 : la casse d'un coup normal confirmée plus tard que ça ne donne plus de joie
		RunMaxRate = 2, -- L-988 : borne haute de Run à la place de MaxRate
	},
	-- Course portée (CarryRun, haut du corps) : vitesse de lecture = vitesse au sol / RunRefSpeed, bornée.
	Run = {
		Names = { "CarryRun" }, -- L-448 : les courses du joueur jouées par le code (les jambes suivent le script Animate de Roblox)
		RefSpeed = 16, -- V0 : studs/s auxquels l'animation joue à sa vitesse d'origine (marche de base de Roblox)
		MinRate = 0.5, -- V0
		MaxRate = 3, -- V0 : au-delà, les bras battent trop vite pour se lire
	},
	-- Cantin (06/12, audit L-566 ; Features.ClientMarkerSounds / ClientMarkerSoundsDev) : un son ponctuel d'un PNJ
	-- (Npc/NearSound) n'est envoyé qu'aux joueurs dont le HumanoidRootPart est à moins de ce rayon (studs) de la source.
	-- V0 : 100 (Cantin, 06/12).
	MarkerSoundRadius = 100,
}

-- L-1034 : coups des armes neuves des zones 7 à 12 (Contract/Animations.ZoneWeapons3) et leurs _Full, V0 : lourds, la hache comme les
-- haches ; les baguettes et l'épée gardent Default, comme le Khopesh.
for _, group in
	{
		{ Seconds = 0.07, Hits = { "Hit_BeardedAxe_Overhead", "Hit_BeardedAxe_Side", "Hit_BeardedAxe_Rising" } },
		{ Seconds = 0.1, Hits = {
			"Hit_MochiMallet_Overhead", "Hit_MochiMallet_Side", "Hit_MochiMallet_Rising",
			"Hit_GiantNigiri_Overhead", "Hit_GiantNigiri_Side", "Hit_GiantNigiri_Rising",
			"Hit_CatPaw_Overhead", "Hit_CatPaw_Side", "Hit_CatPaw_Rising",
			"Hit_RopeToy_Overhead", "Hit_RopeToy_Side", "Hit_RopeToy_Rising",
			"Hit_BeerTankard_Overhead", "Hit_BeerTankard_Side", "Hit_BeerTankard_Rising",
			"Hit_VikingShield_Overhead", "Hit_VikingShield_Side", "Hit_VikingShield_Rising",
			"Hit_Mummy_Punch", "Hit_Mummy_Hammerfist", "Hit_Mummy_Backfist",
			"Hit_Jackal_Smash", "Hit_Jackal_Bite", "Hit_Jackal_Sweep",
			"Hit_Ram_Ram", "Hit_Ram_Swing", "Hit_Ram_Heave",
			"Hit_Lobster_Smash", "Hit_Lobster_Pinch", "Hit_Lobster_Side",
			"Hit_Shark_Swing", "Hit_Shark_Dive", "Hit_Shark_Ram",
		} },
	}
do
	for _, hit in group.Hits do
		AnimFeel.Hitstop[hit] = group.Seconds
		AnimFeel.Hitstop[`{hit}_Full`] = group.Seconds
	end
end

export type AnimFeel = typeof(AnimFeel)

return DeepFreeze(AnimFeel)
