--!strict
-- Outils de casse de la boutique d'armes (Partie 1, sections 5.2, 7.2 et 2.4).
-- On garde tous les outils achetés et on en équipe un (slot 1).
--
-- Les outils de renaissance d'a407 (Marteau-piqueur, Bélier ; Features.RebirthTools, coupé en fusion98) sont retirés
-- du code (a438, 24/11 ; L-173 de Clément : plus d'outil à la renaissance, accord de Clément et de Cantin, L-310).
--
-- `Id` est la clé utilisée dans la sauvegarde (Tools.Owned, Tools.Equipped, 9.5) et
-- dans BuyItem (9.4). `Asset` est le nom du modèle de Clément dans
-- ReplicatedStorage/Assets/Tools (convention 10.3, noms confirmés par Clément le
-- 2026-11-07, MOD-027).

local DeepFreeze = require(script.Parent.DeepFreeze)

-- a486 : table de l'économie à appliquer par-dessus les nombres de ce fichier (Config/Economy.Override : la table 2
-- quand elle est active). nil avec la table 1, ou sans le module (bancs à liste de modules fixe, comme dans
-- Config/Items) : les nombres écrits dans ce fichier, qui SONT la table 1, ne sont jamais remplacés.
local ECO: any = (function(): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("Economy")
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" and type(result.Override) == "table" and type(result.Override.Version) == "number" then
			return result.Override
		end
	end
	return nil
end)()

export type ToolId =
	"Fists"
	| "Plunger"
	| "FryingPan"
	| "Wrench"
	| "Machete"
	| "TikiClub"
	| "StoneAxe"
	| "Crowbar"
	| "Shovel"
	| "CactusClub"
	| "Pickaxe"
	| "ShipOar"
	| "Hammer"
	| "Anchor"
	| "IcePick"
	| "Sledgehammer"
	| "FireAxe"
	| "ObsidianAxe"
	| "AngleGrinder"
	| "Chainsaw"
	| "MagmaHammer"
	| "FishBone"
	| "SailAxe"
	| "GoldKhopesh"
	| "MorningStar"
	| "GoldTrident"
	| "MochiMallet"
	| "GiantNigiri"
	| "GiantChopsticks"
	| "CatPaw"
	| "RopeToy"
	| "BeardedAxe"
	| "BeerTankard"
	| "VikingShield"
	| "MummyFist"
	| "JackalSceptre"
	| "SwordAndShield"
	| "BatteringRam"
	| "LobsterClaw"
	| "Hammerhead"
	| "BatBat"

-- L-562 : famille de tenue en main (animation ToolIdle_<Famille>). ToolIdle_Low et ToolIdle_Hip (L-510) ne servent plus.
-- L-998, L-1008 : les vingt armes de Clément ont chacune la leur, avec une version corps entier (ToolIdle_<Famille>_Full).
export type IdleFamily =
	"Shoulder"
	| "ShoulderGrinder"
	| "ShoulderBar"
	| "Item"
	| "ShipOar"
	| "Machete"
	| "TikiClub"
	| "Plunger"
	| "FryingPan"
	| "Wrench"
	| "StoneAxe"
	| "Crowbar"
	| "Sledgehammer"
	| "Chainsaw"
	| "Pickaxe"
	| "Shovel"
	| "CactusClub"
	| "IcePick"
	| "MagmaHammer"
	| "Hammer"
	| "Anchor"
	| "FireAxe"
	| "ObsidianAxe"
	| "AngleGrinder"
	| "FishBone"
	| "GoldTrident"
	| "MochiMallet"
	| "GiantNigiri"
	| "GiantChopsticks"
	| "CatPaw"
	| "RopeToy"
	| "BeardedAxe"
	| "BeerTankard"
	| "VikingShield"
	| "MummyFist"
	| "JackalSceptre"
	| "SwordAndShield"
	| "BatteringRam"
	| "LobsterClaw"
	| "Hammerhead"

export type Tool = {
	Id: ToolId,
	Order: number, -- rang dans la boutique, du plus faible au plus fort
	DisplayName: string,
	Power: number, -- P outil de la formule des dégâts (7.1)
	Price: number, -- en $ du jeu, 0 = gratuit et possédé dès le départ
	TargetZones: { number }, -- { première, dernière } zone visée
	HitAnimation: "HitWindow" | "HitWindowHeavy", -- animation joueur jouée à chaque coup (2.4) ; repli des HitAnimations
	-- a538 (L-505, Clément 27/11) : série de coups de l'arme, un tiré au hasard à chaque frappe, jamais le même deux fois de
	-- suite (HitController, Features.HitVariants / HitVariantsDev ; noms dans Contract/Animations.Player, marqueur Impact).
	-- 02/12 (L-580) : les Hit_Heavy_* passent le manche dans l'avant-bras ; les armes lourdes de L-579 prennent les coups de la
	-- Masse (Pioche, Rame, Marteau de lave, à deux mains) ou de la Hache (Hache d'obsidienne).
	-- Éteint, ou coup pas encore livré : HitAnimation, comme avant. 02/12 (L-573) : Marteau, Masse, Hache et Disqueuse ont
	-- leurs propres coups ; les clics sur les vitrines gardent leur cadence (5 coups par seconde au plus).
	HitAnimations: { string },
	-- L-988 (Clément, 22/12 ; Features.FullBodyHits, Shared/Anim/BodyHits) : la série corps entier, jouée à l'arrêt à la place de
	-- HitAnimations quand toutes ses animations sont posées, et le coup qui casse la vitre, suivi de la joie. Absents : comme avant.
	HitAnimationsFull: { string }?,
	FinishAnimation: string?,
	-- L-998 (Clément, 22/12) : à l'arrêt, chaque coup de HitAnimations se joue en corps entier (`<Nom>_Full`) s'il est posé.
	-- Seulement pour une arme qui a ses propres coups : celles qui empruntent encore ceux d'une autre ne l'ont pas.
	FullHits: boolean?,
	-- L-998 : attente et coups d'avant (Features.WeaponOwnAnims coupé, ou animations pas posées). HitAnimations absent : les mêmes.
	-- L-1008 : HitAnimation, le repli d'avant de la pelle et de la massue cactus, passées à deux mains ; absent : le même.
	Before: { Idle: IdleFamily?, HitAnimation: ("HitWindow" | "HitWindowHeavy")?, HitAnimations: { string }? }?,
	-- L-562 (suite de L-510, Clément 29/11) : tenue de l'arme en main hors coups, ToolIdle_<Idle> (Contract/Animations.Player)
	-- jouée à la place de la pose toolnone de Roblox (Features.ToolIdle / ToolIdleDev). nil : toolnone, comme avant (poings ;
	-- clé à molette, outil droit au Grip par défaut, L-510). Familles fixées par L-562 : Marteau, Masse, Hache d'incendie →
	-- Shoulder ; Disqueuse → ShoulderGrinder ; Pied-de-biche → ShoulderBar. Les 12 armes de L-579 : V0 proposés par
	-- ressemblance (à voir en jeu) : massues, haches, pioche, piolet, ancre, marteau de lave → Shoulder ; tronçonneuse →
	-- ShoulderGrinder ; pelle, rame → ShoulderBar ; petites armes à une main (ventouse, poêle, machette) → Shoulder, comme
	-- la demande de Clément (« sur l'épaule plutôt que brimbalant »).
	Idle: IdleFamily?,
	Asset: string?, -- nil pour les poings
	-- 01/12 (L-578, L-579, L-581) : une des 12 armes intermédiaires de Clément ; dans la liste seulement avec
	-- Features.WeaponsV2, ou WeaponsV2Dev dans le jeu DEV et TEST (Config/GameEnv.IsDevLike).
	New: boolean?,
	-- L-1034 : arme vendue seulement quand son modèle et ses animations sont dans la place : voir ZoneWeapons plus bas.
	NeedsModel: boolean?,
	-- L-1034 (Clément, 24/12) : une pièce de l'arme ou la main gauche ne tient que par ses animations (bouclier, 2e baguette, corde, 2e
	-- boucle du bélier) : son attente joue de l'image où l'arme arrive en main à celle où elle part (AnimationController).
	HoldIdle: boolean?,
	HitsInOrder: boolean?, -- L-1034 : ses coups se suivent dans l'ordre de HitAnimations, au lieu d'être tirés au hasard
	HitStop: number?, -- L-1034, armes NeedsModel : arrêt sur image (s) à l'Impact, si ce n'est pas celui de HitAnimation (Config/AnimFeel)
}

-- Vague 68 (a226, Cantin : « de 20 000 à 2 millions d'un coup, c'est pas normal ») : marche des dégâts du panneau
-- (arme × aura du kit, Config/Zones) lissée : 1, 10, 300, 10K, 320K, 2M (×30 par zone de 2 à 5 ; la zone 6 se casse
-- à deux, soit 4M d'équipe, ×12,5). Puissances de Crowbar, Hammer, Sledgehammer et Fire Axe, et prix des kits des
-- zones 3 à 6 (pour un temps entre zones qui s'allonge d'environ ×2,5, zone 6 vers 7 h 30) : V0 proposés, réglés au
-- simulateur (RAPPORT=v2 COURT=1 bash tools/ironix/equilibrage/run.sh). Avant : 40, 300, 2 500, 20 000 de puissance ;
-- 40 K$, 1 M$, 20 M$, 250 M$, 5 B$ de prix.
local List: { Tool } = {
	{ Id = "Fists", Order = 1, DisplayName = "Fists", Power = 1, Price = 0, TargetZones = { 1, 1 }, HitAnimation = "HitWindow", HitAnimations = { "Hit_Fists_Jab", "Hit_Fists_Hook", "Hit_Fists_Kick" }, HitAnimationsFull = { "Hit_Fists_Jab_Full", "Hit_Fists_Hook_Full" }, FinishAnimation = "Hit_Fists_Finish", Asset = nil },
	{ Id = "Plunger", Order = 2, DisplayName = "Plunger", Power = 2, Price = 81, TargetZones = { 1, 1 }, HitAnimation = "HitWindow", HitAnimations = { "Hit_Plunger_Stick", "Hit_Plunger_Jab", "Hit_Plunger_Swat" }, HitAnimationsFull = { "Hit_Plunger_Stick_Full", "Hit_Plunger_Jab_Full", "Hit_Plunger_Swat_Full" }, FinishAnimation = "Hit_Plunger_Finish", Idle = "Plunger", Before = { Idle = "Shoulder" }, Asset = "TOOL_Ventouse", New = true },
	{ Id = "FryingPan", Order = 3, DisplayName = "Frying Pan", Power = 3, Price = 140, TargetZones = { 1, 1 }, HitAnimation = "HitWindow", HitAnimations = { "Hit_Pan_Flat", "Hit_Pan_Overhead", "Hit_Pan_Backhand" }, FullHits = true, Idle = "FryingPan", Before = { Idle = "Shoulder" }, Asset = "TOOL_PoeleAFrire", New = true },
	{ Id = "Wrench", Order = 4, DisplayName = "Wrench", Power = 5, Price = 300, TargetZones = { 2, 2 }, HitAnimation = "HitWindow", HitAnimations = { "Hit_Light_Overhead", "Hit_Light_Side", "Hit_Light_Backhand" }, FullHits = true, Idle = "Wrench", Before = {}, Asset = "TOOL_CleAMolette" },
	{ Id = "Machete", Order = 5, DisplayName = "Machete", Power = 11, Price = 550, TargetZones = { 2, 2 }, HitAnimation = "HitWindow", HitAnimations = { "Hit_Machete_DiagDown", "Hit_Machete_Slice", "Hit_Machete_DiagUp" }, FullHits = true, Idle = "Machete", Before = { Idle = "Machete", HitAnimations = { "Hit_Light_Overhead", "Hit_Light_Side", "Hit_Light_Backhand" } }, Asset = "TOOL_Machette", New = true },
	{ Id = "TikiClub", Order = 6, DisplayName = "Tiki Club", Power = 22, Price = 950, TargetZones = { 2, 2 }, HitAnimation = "HitWindow", HitAnimations = { "Hit_Tiki_Smash", "Hit_Tiki_Swing", "Hit_Tiki_Uppercut" }, FullHits = true, Idle = "TikiClub", Before = { Idle = "TikiClub", HitAnimations = { "Hit_Crowbar_Overhead", "Hit_Crowbar_Thrust", "Hit_Crowbar_Side" } }, Asset = "TOOL_MassueTiki", New = true },
	{ Id = "StoneAxe", Order = 7, DisplayName = "Stone Axe", Power = 47, Price = 1_700, TargetZones = { 2, 2 }, HitAnimation = "HitWindow", HitAnimations = { "Hit_StoneAxe_Chop", "Hit_StoneAxe_Side", "Hit_StoneAxe_Wild" }, FullHits = true, Idle = "StoneAxe", Before = { Idle = "Shoulder", HitAnimations = { "Hit_Crowbar_Overhead", "Hit_Crowbar_Thrust", "Hit_Crowbar_Side" } }, Asset = "TOOL_HacheDePierre", New = true },
	{ Id = "Crowbar", Order = 8, DisplayName = "Crowbar", Power = 100, Price = 3_100, TargetZones = { 3, 3 }, HitAnimation = "HitWindow", HitAnimations = { "Hit_Crowbar_Overhead", "Hit_Crowbar_Thrust", "Hit_Crowbar_Side" }, FullHits = true, Idle = "Crowbar", Before = { Idle = "ShoulderBar" }, Asset = "TOOL_PiedDeBiche" }, -- V0 proposé (Cantin, 20/11), avant : 80_000
	{ Id = "Shovel", Order = 9, DisplayName = "Shovel", Power = 180, Price = 6_000, TargetZones = { 3, 3 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Shovel_Slap", "Hit_Shovel_Side", "Hit_Shovel_Scoop" }, FullHits = true, Idle = "Shovel", Before = { Idle = "ShoulderBar", HitAnimation = "HitWindow", HitAnimations = { "Hit_Crowbar_Overhead", "Hit_Crowbar_Thrust", "Hit_Crowbar_Side" } }, Asset = "TOOL_Pelle", New = true },
	{ Id = "CactusClub", Order = 10, DisplayName = "Cactus Club", Power = 330, Price = 12_000, TargetZones = { 3, 3 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Cactus_Slam", "Hit_Cactus_Swipe", "Hit_Cactus_Uppercut" }, FullHits = true, Idle = "CactusClub", Before = { Idle = "Shoulder", HitAnimation = "HitWindow", HitAnimations = { "Hit_Crowbar_Overhead", "Hit_Crowbar_Thrust", "Hit_Crowbar_Side" } }, Asset = "TOOL_MassueCactus", New = true },
	{ Id = "Pickaxe", Order = 11, DisplayName = "Pickaxe", Power = 600, Price = 23_000, TargetZones = { 3, 3 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Pickaxe_Dig", "Hit_Pickaxe_Side", "Hit_Pickaxe_Rip" }, FullHits = true, Idle = "Pickaxe", Before = { Idle = "Shoulder", HitAnimations = { "Hit_Sledge_Overhead", "Hit_Sledge_Side", "Hit_Sledge_Rising" } }, Asset = "TOOL_Pioche", New = true },
	{ Id = "ShipOar", Order = 12, DisplayName = "Ship Oar", Power = 1_100, Price = 45_000, TargetZones = { 3, 3 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Oar_Row", "Hit_Oar_Slap", "Hit_Oar_Push" }, FullHits = true, Idle = "ShipOar", Before = { Idle = "ShipOar", HitAnimations = { "Hit_Sledge_Overhead", "Hit_Sledge_Side", "Hit_Sledge_Rising" } }, Asset = "TOOL_Rame", New = true },
	{ Id = "Hammer", Order = 13, DisplayName = "Hammer", Power = 2_000, Price = 88_000, TargetZones = { 4, 4 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Hammer_Chop", "Hit_Hammer_Side", "Hit_Hammer_Backhand" }, Idle = "Hammer", Before = { Idle = "Shoulder" }, Asset = "TOOL_Marteau" }, -- V0 proposé (Cantin, 20/11), avant : 4_000_000
	{ Id = "Anchor", Order = 14, DisplayName = "Anchor", Power = 5_400, Price = 210_000, TargetZones = { 4, 4 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Anchor_Overhead", "Hit_Anchor_Side", "Hit_Anchor_Rising" }, FullHits = true, Idle = "Anchor", Before = { Idle = "Shoulder" }, Asset = "TOOL_Ancre", New = true },
	{ Id = "IcePick", Order = 15, DisplayName = "Ice Pick", Power = 15_000, Price = 510_000, TargetZones = { 4, 4 }, HitAnimation = "HitWindow", HitAnimations = { "Hit_IcePick_Stab", "Hit_IcePick_Hook", "Hit_IcePick_Cross" }, FullHits = true, Idle = "IcePick", Before = { Idle = "Shoulder", HitAnimations = { "Hit_Crowbar_Overhead", "Hit_Crowbar_Thrust", "Hit_Crowbar_Side" } }, Asset = "TOOL_Piolet", New = true },
	{ Id = "Sledgehammer", Order = 16, DisplayName = "Sledgehammer", Power = 40_000, Price = 1_200_000, TargetZones = { 5, 5 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Sledge_Overhead", "Hit_Sledge_Side", "Hit_Sledge_Rising" }, FullHits = true, Idle = "Sledgehammer", Before = { Idle = "Shoulder" }, Asset = "TOOL_Masse" }, -- V0 proposé (Cantin, 20/11), avant : 120_000_000
	{ Id = "FireAxe", Order = 17, DisplayName = "Fire Axe", Power = 60_000, Price = 9_900_000, TargetZones = { 5, 5 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Axe_DiagDown", "Hit_Axe_DiagBack", "Hit_Axe_DiagUp" }, FullHits = true, Idle = "FireAxe", Before = { Idle = "Shoulder" }, Asset = "TOOL_HacheDIncendie" }, -- V0 proposé (Cantin, 20/11), avant : 1_000_000_000
	{ Id = "ObsidianAxe", Order = 18, DisplayName = "Obsidian Axe", Power = 77_000, Price = 26_000_000, TargetZones = { 5, 5 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Obsidian_Cleave", "Hit_Obsidian_Reap", "Hit_Obsidian_Rise" }, FullHits = true, Idle = "ObsidianAxe", Before = { Idle = "Shoulder", HitAnimations = { "Hit_Axe_DiagDown", "Hit_Axe_DiagBack", "Hit_Axe_DiagUp" } }, Asset = "TOOL_HacheObsidienne", New = true },
	{ Id = "AngleGrinder", Order = 19, DisplayName = "Angle Grinder", Power = 100_000, Price = 69_000_000, TargetZones = { 6, 6 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Grinder_Cut", "Hit_Grinder_Sweep", "Hit_Grinder_Rise" }, FullHits = true, Idle = "AngleGrinder", Before = { Idle = "ShoulderGrinder" }, Asset = "TOOL_Disqueuse" }, -- V0 proposé (Cantin, 20/11), avant : 7_000_000_000
	{ Id = "Chainsaw", Order = 20, DisplayName = "Chainsaw", Power = 140_000, Price = 250_000_000, TargetZones = { 6, 6 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Chainsaw_Cut", "Hit_Chainsaw_Sweep", "Hit_Chainsaw_Rise" }, FullHits = true, Idle = "Chainsaw", Before = { Idle = "ShoulderGrinder" }, Asset = "TOOL_Tronconneuse", New = true },
	{ Id = "MagmaHammer", Order = 21, DisplayName = "Magma Hammer", Power = 200_000, Price = 960_000_000, TargetZones = { 6, 6 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Magma_Meteor", "Hit_Magma_Sweep", "Hit_Magma_Erupt" }, FullHits = true, Idle = "MagmaHammer", Before = { Idle = "Shoulder", HitAnimations = { "Hit_Sledge_Overhead", "Hit_Sledge_Side", "Hit_Sledge_Rising" } }, Asset = "TOOL_MarteauDeLave", New = true },
}

-- 01/12 (L-578, L-579, L-581 ; Clément passe de 7 à 21 armes, liste de L-579) : 12 armes intermédiaires (New), entre les
-- armes des kits. Puissances V0 (validées pour la 1re simulation par l'autre IA, 01/12) : interpolation géométrique entre
-- les armes voisines de la liste (Crowbar 100 → Shovel 180 → Cactus Club 330 → Pickaxe 600 → Ship Oar 1 100 → Hammer
-- 2 000 : environ +80 % par palier) ; prix des trois tables sur la même position (log de la puissance), arrondis à 2
-- chiffres. Les kits des zones (Config/Zones.Kit) et donc les PV des vitrines ne changent pas. TargetZones : la zone où
-- l'arme sert (bande de puissance), pas le thème du modèle (Ship Oar, pirate, sert avant le Hammer).
-- Chainsaw (140 000) et Magma Hammer (200 000), après Angle Grinder (décision de Cantin, 01/12, ordre de Clément) : en V1,
-- la zone 6 se casse seul avec l'équipement de fin de jeu. Angle Grinder reste le kit de la zone 6 (PV inchangés) ; avec
-- Royal, la vitrine casse seul dans le chrono de 8 s dès 157 600 de puissance (105 100 avec la potion de force) : Magma
-- Hammer seul, Chainsaw avec la potion. Prix extrapolés depuis Fire Axe → Angle Grinder ; retenus par Cantin le 01/12 pour
-- l'économie V1 testée (table 2 poids V2 : 23 Qa et 90 Qa ; première casse solo simulée 4 h 18 après l'Angle Grinder avec
-- la Chainsaw et la potion, 12 h 15 avec le Magma Hammer ; docs/claude/reequilibrage-dossier.md, 1.10).
local WEAPONS_V2 = (function(): boolean
	local function optional(name: string): any
		local found, module = pcall(function(): any
			return script.Parent:FindFirstChild(name)
		end)
		if found and module ~= nil then
			local ok, result = pcall(require, module :: any)
			if ok and type(result) == "table" then
				return result
			end
		end
		return {}
	end
	local features, env = optional("Features"), optional("GameEnv")
	return features.WeaponsV2 == true or (features.WeaponsV2Dev == true and env.IsDevLike == true)
end)()
if not WEAPONS_V2 then
	for index = #List, 1, -1 do
		if List[index].New then
			table.remove(List, index)
		end
	end
	for index, tool in List do
		tool.Order = index
	end
end

-- a486 : prix pris dans la table active de l'économie (table 2 : Hammer 450K, Sledgehammer 400M, Fire Axe 36B, Angle
-- Grinder 160B ; Wrench et Crowbar gardent leur prix). Les puissances ne dépendent pas de la table.
if ECO ~= nil then
	for _, tool in List do
		local price = ECO.ToolPrices[tool.Id]
		assert(type(price) == "number", `Config/Tools : prix de {tool.Id} absent de Config/Economy`)
		tool.Price = price
	end
end

-- L-993 (Cantin 22/12, noms de Clément du 23/12) : une arme par zone de 8 à 12, présente si et seulement si sa zone est ouverte
-- (Config/Rarities.ZoneOdds, donc Features.Zone8 à Zone12, comme Config/Zones et les trails de Config/Cosmetics). Zones éteintes :
-- la liste d'avant, exactement ; une de ces armes dans un profil y reste, sans effet, jusqu'à la réouverture. Puissances et prix :
-- note 2026-12-22_calage_zones_7_a_12.md (table 2, écrits ici comme ceux des trails de zone). Coups et attentes :
-- docs/claude/notes/2026-12-23_armes_zones_8_a_12.md. `Before` vide : pas d'ancienne version. HitAnimation (repli) : V0, celui de
-- l'arme dont chacune reprend le geste ou la durée.
local ZONE_ODDS: { [number]: any } = (function(): { [number]: any }
	local ok, result = pcall(function(): any
		return (require :: any)(script.Parent:FindFirstChild("Rarities")).ZoneOdds
	end)
	return if ok and type(result) == "table" then result else {}
end)()
-- L-1034 (Clément, 24/12, accord de Cantin ; Features.ZoneWeapons3 / ZoneWeapons3Dev, lu au chargement : pris au prochain
-- serveur) : trois armes par zone de 7 à 12, 14 neuves (NeedsModel). Puissances et prix : la méthode du 01/12 (plus haut) entre les
-- armes de deux kits qui se suivent, à marches égales (×1,41 en zone 7, ×1,59 ensuite) ; après Gold Trident, la même marche.
-- L'arme du kit reste la première de sa zone : ni les vitrines ni les panneaux ne bougent.
-- Une arme NeedsModel n'entre dans la liste que livrée en entier (Clément, 24/12 : « avec son modèle et ses animations ») : son modèle
-- dans ReplicatedStorage/Assets/Tools, ses trois coups et son attente dans Assets/Animations/Player. Posée plus tard, elle arrive
-- seule au prochain serveur. Bearded Axe prend la place de Sail Axe (même puissance, même prix) : voir Replaced.
-- Modèles et attentes : les noms de Clément (L-1034, 24/12, 22 h 10). Coups : encore les nôtres pour plusieurs, il refait les attaques
-- (22 h 37). Tout ce qui dépend d'un coup s'écrit ici, sur la ligne de l'arme, et nulle part ailleurs : ses trois noms (HitAnimations),
-- son poids (HitAnimation : HitWindow, son léger et 0,04 s d'arrêt ; HitWindowHeavy, son lourd et 0,1 s) et, s'il diffère, HitStop. Le
-- contrat (Contract/Animations), les sons (Anim/MarkerSounds) et les arrêts (Config/AnimFeel) s'en déduisent. `Before` vide : pas
-- d'ancienne version, comme Fish Bone.
local ZoneWeapons: { Tool } = {
	{ Id = "MochiMallet", Order = 0, DisplayName = "Mochi Mallet", Power = 280_000, Price = 250e15, TargetZones = { 7, 7 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_MochiMallet_Overhead", "Hit_MochiMallet_Side", "Hit_MochiMallet_Rising" }, FullHits = true, Idle = "MochiMallet", Before = {}, Asset = "TOOL_MailletMochi", NeedsModel = true },
	{ Id = "GiantNigiri", Order = 0, DisplayName = "Giant Nigiri", Power = 400_000, Price = 730e15, TargetZones = { 7, 7 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_GiantNigiri_Overhead", "Hit_GiantNigiri_Side", "Hit_GiantNigiri_Rising" }, FullHits = true, Idle = "GiantNigiri", Before = {}, Asset = "TOOL_NigiriGeant", NeedsModel = true },
	{ Id = "GiantChopsticks", Order = 0, DisplayName = "Giant Chopsticks", Power = 570_000, Price = 2.1e18, TargetZones = { 7, 7 }, HitAnimation = "HitWindow", HitAnimations = { "Hit_Chopsticks_Right", "Hit_Chopsticks_Left", "Hit_Chopsticks_Both" }, FullHits = true, Idle = "GiantChopsticks", Before = {}, Asset = "TOOL_BaguettesGeantes", NeedsModel = true, HoldIdle = true, HitsInOrder = true },
	{ Id = "FishBone", Order = 22, DisplayName = "Fish Bone", Power = 800_000, Price = 6e18, TargetZones = { 8, 8 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_FishBone_Lash", "Hit_FishBone_Slap", "Hit_FishBone_Flick" }, FullHits = true, Idle = "FishBone", Before = {}, Asset = "TOOL_AreteDePoisson" },
	{ Id = "CatPaw", Order = 0, DisplayName = "Cat Paw", Power = 1_300_000, Price = 20e18, TargetZones = { 8, 8 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_CatPaw_Overhead", "Hit_CatPaw_Side", "Hit_CatPaw_Rising" }, FullHits = true, Idle = "CatPaw", Before = {}, Asset = "TOOL_PatteDeChat", NeedsModel = true },
	{ Id = "RopeToy", Order = 0, DisplayName = "Rope Toy", Power = 2_000_000, Price = 61e18, TargetZones = { 8, 8 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_RopeToy_Overhead", "Hit_RopeToy_Side", "Hit_RopeToy_Rising" }, FullHits = true, Idle = "RopeToy", Before = {}, Asset = "TOOL_CordeANoeuds", NeedsModel = true, HoldIdle = true },
	{ Id = "SailAxe", Order = 23, DisplayName = "Sail Axe", Power = 3_200_000, Price = 200e18, TargetZones = { 9, 9 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Obsidian_Cleave", "Hit_Obsidian_Reap", "Hit_Obsidian_Rise" }, FullHits = true, Idle = "ObsidianAxe", Before = {}, Asset = "TOOL_HacheVoile" },
	{ Id = "BeardedAxe", Order = 0, DisplayName = "Bearded Axe", Power = 3.2e6, Price = 200e18, TargetZones = { 9, 9 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_BeardedAxe_Overhead", "Hit_BeardedAxe_Side", "Hit_BeardedAxe_Rising" }, FullHits = true, Idle = "BeardedAxe", Before = {}, Asset = "TOOL_HacheBarbue", NeedsModel = true, HitStop = 0.07 },
	{ Id = "BeerTankard", Order = 0, DisplayName = "Beer Tankard", Power = 5_100_000, Price = 430e18, TargetZones = { 9, 9 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_BeerTankard_Overhead", "Hit_BeerTankard_Side", "Hit_BeerTankard_Rising" }, FullHits = true, Idle = "BeerTankard", Before = {}, Asset = "TOOL_ChopeViking", NeedsModel = true },
	{ Id = "VikingShield", Order = 0, DisplayName = "Viking Shield", Power = 8_100_000, Price = 940e18, TargetZones = { 9, 9 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_VikingShield_Overhead", "Hit_VikingShield_Side", "Hit_VikingShield_Rising" }, FullHits = true, Idle = "VikingShield", Before = {}, Asset = "TOOL_BouclierViking", NeedsModel = true },
	{ Id = "GoldKhopesh", Order = 24, DisplayName = "Gold Khopesh", Power = 12_800_000, Price = 2e21, TargetZones = { 10, 10 }, HitAnimation = "HitWindow", HitAnimations = { "Hit_Machete_DiagDown", "Hit_Khopesh_Slice", "Hit_Machete_DiagUp" }, FullHits = true, Idle = "Machete", Before = {}, Asset = "TOOL_KhopeshDOr" },
	{ Id = "MummyFist", Order = 0, DisplayName = "Mummy Fist", Power = 20_000_000, Price = 4.2e21, TargetZones = { 10, 10 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Mummy_Punch", "Hit_Mummy_Hammerfist", "Hit_Mummy_Backfist" }, FullHits = true, Idle = "MummyFist", Before = {}, Asset = "TOOL_PoingMomie", NeedsModel = true },
	{ Id = "JackalSceptre", Order = 0, DisplayName = "Jackal Sceptre", Power = 32_000_000, Price = 9.2e21, TargetZones = { 10, 10 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Jackal_Smash", "Hit_Jackal_Bite", "Hit_Jackal_Sweep" }, FullHits = true, Idle = "JackalSceptre", Before = {}, Asset = "TOOL_SceptreChacal", NeedsModel = true },
	{ Id = "MorningStar", Order = 25, DisplayName = "Morning Star", Power = 51_200_000, Price = 20e21, TargetZones = { 11, 11 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Magma_Meteor", "Hit_Magma_Sweep", "Hit_MorningStar_Erupt" }, FullHits = true, Idle = "MagmaHammer", Before = {}, Asset = "TOOL_MasseDArmes" },
	{ Id = "SwordAndShield", Order = 0, DisplayName = "Sword & Shield", Power = 81_000_000, Price = 45e21, TargetZones = { 11, 11 }, HitAnimation = "HitWindow", HitAnimations = { "Hit_Knight_Overhead", "Hit_Knight_Side", "Hit_Knight_Rising" }, FullHits = true, Idle = "SwordAndShield", Before = {}, Asset = "TOOL_EpeeEtBouclier", NeedsModel = true, HoldIdle = true },
	{ Id = "BatteringRam", Order = 0, DisplayName = "Battering Ram", Power = 130_000_000, Price = 100e21, TargetZones = { 11, 11 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Ram_Ram", "Hit_Ram_Swing", "Hit_Ram_Heave" }, FullHits = true, Idle = "BatteringRam", Before = {}, Asset = "TOOL_BelierDeSiege", NeedsModel = true, HoldIdle = true },
	{ Id = "GoldTrident", Order = 26, DisplayName = "Gold Trident", Power = 204_800_000, Price = 225e21, TargetZones = { 12, 12 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Trident_Thrust", "Hit_Trident_Stab", "Hit_Trident_Sweep" }, FullHits = true, Idle = "GoldTrident", Before = {}, Asset = "TOOL_TridentDOr" },
	{ Id = "LobsterClaw", Order = 0, DisplayName = "Lobster Claw", Power = 330_000_000, Price = 520e21, TargetZones = { 12, 12 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Lobster_Smash", "Hit_Lobster_Pinch", "Hit_Lobster_Side" }, FullHits = true, Idle = "LobsterClaw", Before = {}, Asset = "TOOL_PinceDeHomard", NeedsModel = true },
	{ Id = "Hammerhead", Order = 0, DisplayName = "Hammerhead", Power = 520_000_000, Price = 1.1e24, TargetZones = { 12, 12 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Shark_Swing", "Hit_Shark_Dive", "Hit_Shark_Ram" }, FullHits = true, Idle = "Hammerhead", Before = {}, Asset = "TOOL_RequinMarteau", NeedsModel = true },
}

-- Armes NeedsModel livrées en entier. Le serveur regarde la place une fois, au chargement, et l'écrit dans l'attribut de ce module ; le
-- client lit cet attribut, arrivé avec le module (comme Config/NewZoneItems) ; sans lui, il regarde sa propre place. Dans le doute
-- (dossier absent, bancs) : pas livrée, donc pas vendue. Coupé : rien n'est lu ni écrit.
local PLACED_ATTRIBUTE = "ZoneWeaponsPlaced"
local ZONE_WEAPONS_3: boolean = (function(): boolean
	local ok, on = pcall(function(): any
		local features = (require :: any)(script.Parent:FindFirstChild("Features"))
		return features.ZoneWeapons3 == true
			or (features.ZoneWeapons3Dev == true and (require :: any)(script.Parent:FindFirstChild("GameEnv")).IsDevLike == true)
	end)
	return ok and on == true
end)()
local placed: { [string]: boolean } = {}
local Waiting: { [string]: { string } } = {} -- arme pas encore livrée -> ce qui lui manque (serveur ; lu par le ContractChecker)
local function readPlace(): { string }
	local ids: { string } = {}
	local assets = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
	local models = if assets then assets:FindFirstChild("Tools") else nil
	local animations = if assets then assets:FindFirstChild("Animations") else nil
	local playerAnims = if animations then animations:FindFirstChild("Player") else nil
	for _, tool in ZoneWeapons do
		if not tool.NeedsModel then
			continue
		end
		local missing: { string } = {}
		local model = if models and tool.Asset then models:FindFirstChild(tool.Asset, true) else nil
		local handle = if model then model:FindFirstChild("Handle") else nil -- sans elle, ToolService donnerait sa poignée grise
		if handle == nil or not handle:IsA("BasePart") then
			table.insert(missing, tostring(tool.Asset))
		end
		local names = table.clone(tool.HitAnimations)
		table.insert(names, `ToolIdle_{tool.Idle}`)
		for _, name in names do
			local animation = if playerAnims then playerAnims:FindFirstChild(name) else nil
			if animation == nil or not animation:IsA("Animation") or string.match(animation.AnimationId, "%w+$") == nil then
				table.insert(missing, name)
			end
		end
		if #missing == 0 then
			table.insert(ids, tool.Id)
		else
			Waiting[tool.Id] = missing
		end
	end
	return ids
end
if ZONE_WEAPONS_3 then
	pcall(function()
		local RunService = game:GetService("RunService")
		local isServer = RunService:IsServer()
		local sent = if isServer then nil else script:GetAttribute(PLACED_ATTRIBUTE)
		local ids: { string } = if type(sent) == "string" then string.split(sent, ",") else readPlace()
		for _, id in ids do
			placed[id] = true
		end
		if isServer and (RunService:IsRunning() or not RunService:IsStudio()) then -- jamais en Edit : l'attribut resterait dans la place
			script:SetAttribute(PLACED_ATTRIBUTE, table.concat(ids, ","))
		end
	end)
end
-- Arme retirée de la vente -> celle qui la remplace sur ce serveur (vide sinon). Lu ici et par DataService.replaceWeapons, qui la
-- donne à la connexion à qui avait l'ancienne.
local Replaced: { [string]: ToolId } = {}
if placed.BeardedAxe and ZONE_ODDS[9] ~= nil then
	Replaced.SailAxe = "BeardedAxe"
end
local NewWeapons: { Tool } = {} -- les 14 armes NeedsModel, en vente ou non
for _, tool in ZoneWeapons do
	if tool.NeedsModel then
		table.insert(NewWeapons, tool)
	end
	if (tool.NeedsModel and not placed[tool.Id]) or Replaced[tool.Id] ~= nil then
		continue
	end
	if ZONE_ODDS[tool.TargetZones[1]] ~= nil then
		table.insert(List, tool)
		tool.Order = #List -- sans WeaponsV2, la liste est plus courte
	end
end

local ById: { [string]: Tool } = {}
for _, tool in List do
	ById[tool.Id] = tool
end

-- L-1043 (Clément, 24/12 ; Features.NightBatBat, avec NightQuests, lus au chargement) : l'arme de la 3e nuit gagnée. Jamais dans List :
-- ni vendue, ni proposée, ni comptée dans un ordre ou un prix ; dans ById seulement si son modèle est dans la place (coups et attente :
-- ceux d'autres armes, déjà livrés). Power ne sert pas : sa force est celle de la meilleure arme du joueur, à lire par PowerSource.
-- Qui l'a : Config/NightQuests.Has. Le client suit l'attribut écrit par le serveur, comme pour ZoneWeapons.
local NightWeapon: Tool = { Id = "BatBat", Order = 0, DisplayName = "Bat Bat", Power = 1, Price = 0, TargetZones = { 1, 1 }, HitAnimation = "HitWindow", HitAnimations = { "Hit_Crowbar_Overhead", "Hit_Crowbar_Side", "Hit_Crowbar_Thrust" }, Idle = "Shoulder", Asset = "TOOL_BatBat" }
local NIGHT_ATTRIBUTE = "NightWeaponPlaced"
pcall(function()
	local features = (require :: any)(script.Parent:FindFirstChild("Features"))
	local dev = (require :: any)(script.Parent:FindFirstChild("GameEnv")).IsDevLike == true
	local function on(name: string): boolean
		return features[name] == true or (dev and features[name .. "Dev"] == true)
	end
	if not (on("NightBatBat") and on("NightQuests")) then
		return
	end
	local RunService = game:GetService("RunService")
	local isServer = RunService:IsServer()
	local here: any = if isServer then nil else script:GetAttribute(NIGHT_ATTRIBUTE)
	if type(here) ~= "boolean" then
		local assets = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
		local models = if assets then assets:FindFirstChild("Tools") else nil
		local model = if models then models:FindFirstChild(NightWeapon.Asset :: string, true) else nil
		local handle = if model then model:FindFirstChild("Handle") else nil
		here = handle ~= nil and handle:IsA("BasePart")
	end
	if here then
		ById[NightWeapon.Id] = NightWeapon
	end
	if isServer and (RunService:IsRunning() or not RunService:IsStudio()) then -- jamais en Edit : l'attribut resterait dans la place
		script:SetAttribute(NIGHT_ATTRIBUTE, here)
	end
end)

-- L'arme dont `toolId` a la puissance : elle-même, sauf pour l'arme de nuit, qui a celle de la meilleure arme de la liste que le joueur
-- possède (`owns` ; List va de la plus faible à la plus forte). nil : Id inconnu.
local function powerSource(toolId: string, owns: (string) -> boolean): Tool?
	if toolId ~= NightWeapon.Id then
		return ById[toolId]
	end
	for index = #List, 1, -1 do
		if owns(List[index].Id) then
			return List[index]
		end
	end
	return List[1]
end

-- L-698 (Features.ToolIdleOwnPoses) : famille d'avant pour les 3 armes qui ont leur pose (interrupteur coupé, ou animation
-- pas encore posée : repli, Shared/Anim/ToolIdle). L-998 : pareil pour l'attente propre des autres armes (Before.Idle).
local IdleFallback: { [string]: IdleFamily } = { ShipOar = "ShoulderBar", Machete = "Shoulder", TikiClub = "Shoulder" }
for _, tool in List do
	local own, before = tool.Idle, tool.Before
	if own and before and before.Idle and before.Idle ~= own then
		IdleFallback[own] = before.Idle
	end
end

local Tools = {
	DefaultId = "Fists" :: ToolId, -- possédé et équipé à la création du profil (9.5)
	List = List,
	ById = ById, -- clé = Id ; indexer avec une chaîne venue du client renvoie nil si inconnue
	NightWeapon = NightWeapon, -- L-1043 : voir plus haut ; en jeu seulement si ById la connaît
	PowerSource = powerSource, -- L-1043 : voir plus haut
	-- L-562 (Features.ToolIdle) : tenue de la batte (slot 2, attribut BatTool) et d'un petit objet de l'inventaire en main
	-- (HeldItemService ; un objet à deux mains garde HoldItem par-dessus, et toolnone dessous, comme avant).
	BatIdle = "Shoulder" :: IdleFamily,
	HeldItemIdle = "Item" :: IdleFamily,
	IdleFallback = IdleFallback,
	Replaced = Replaced, -- L-1034 : voir plus haut
	Waiting = Waiting, -- L-1034 : voir plus haut
	NewWeapons = NewWeapons, -- L-1034 : lues par Contract/Animations (donc les sons) et Config/AnimFeel
}

export type Tools = typeof(Tools)

return DeepFreeze(Tools)
