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

export type AnimFeel = typeof(AnimFeel)

return DeepFreeze(AnimFeel)
