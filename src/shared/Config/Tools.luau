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
	-- L-1034 : arme vendue seulement quand son modèle (Asset, avec sa pièce Handle) est dans la place : voir ZoneWeapons plus bas.
	NeedsModel: boolean?,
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
-- Une arme NeedsModel n'entre dans la liste que si son modèle est dans ReplicatedStorage/Assets/Tools ; posé plus tard, elle arrive
-- seule au prochain serveur. Bearded Axe prend la place de Sail Axe (même puissance, même prix) : voir Replaced.
-- Coups et attente : les noms que Clément livrera (Contract/Animations.ZoneWeapons3) ; d'ici là Before, V0 : des coups à une main de
-- 0,4 s, la durée des armes à une main du jeu.
local function ownHits(id: string): { string }
	return { `Hit_{id}_Overhead`, `Hit_{id}_Side`, `Hit_{id}_Rising` }
end
local ZoneWeapons: { Tool } = {
	{ Id = "MochiMallet", Order = 0, DisplayName = "Mochi Mallet", Power = 280_000, Price = 250e15, TargetZones = { 7, 7 }, HitAnimation = "HitWindowHeavy", HitAnimations = ownHits("MochiMallet"), FullHits = true, Idle = "MochiMallet", Before = { Idle = "TikiClub", HitAnimations = { "Hit_Tiki_Smash", "Hit_Tiki_Swing", "Hit_Tiki_Uppercut" } }, Asset = "TOOL_MochiMallet", NeedsModel = true },
	{ Id = "GiantNigiri", Order = 0, DisplayName = "Giant Nigiri", Power = 400_000, Price = 730e15, TargetZones = { 7, 7 }, HitAnimation = "HitWindowHeavy", HitAnimations = ownHits("GiantNigiri"), FullHits = true, Idle = "GiantNigiri", Before = { Idle = "FryingPan", HitAnimations = { "Hit_Pan_Flat", "Hit_Pan_Overhead", "Hit_Pan_Backhand" } }, Asset = "TOOL_GiantNigiri", NeedsModel = true },
	{ Id = "GiantChopsticks", Order = 0, DisplayName = "Giant Chopsticks", Power = 570_000, Price = 2.1e18, TargetZones = { 7, 7 }, HitAnimation = "HitWindow", HitAnimations = ownHits("GiantChopsticks"), FullHits = true, Idle = "GiantChopsticks", Before = { Idle = "Machete", HitAnimations = { "Hit_Machete_DiagDown", "Hit_Machete_Slice", "Hit_Machete_DiagUp" } }, Asset = "TOOL_GiantChopsticks", NeedsModel = true },
	{ Id = "FishBone", Order = 22, DisplayName = "Fish Bone", Power = 800_000, Price = 6e18, TargetZones = { 8, 8 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_FishBone_Lash", "Hit_FishBone_Slap", "Hit_FishBone_Flick" }, FullHits = true, Idle = "FishBone", Before = {}, Asset = "TOOL_AreteDePoisson" },
	{ Id = "CatPaw", Order = 0, DisplayName = "Cat Paw", Power = 1_300_000, Price = 20e18, TargetZones = { 8, 8 }, HitAnimation = "HitWindowHeavy", HitAnimations = ownHits("CatPaw"), FullHits = true, Idle = "CatPaw", Before = { Idle = "FryingPan", HitAnimations = { "Hit_Pan_Flat", "Hit_Pan_Overhead", "Hit_Pan_Backhand" } }, Asset = "TOOL_CatPaw", NeedsModel = true },
	{ Id = "RopeToy", Order = 0, DisplayName = "Rope Toy", Power = 2_000_000, Price = 61e18, TargetZones = { 8, 8 }, HitAnimation = "HitWindowHeavy", HitAnimations = ownHits("RopeToy"), FullHits = true, Idle = "RopeToy", Before = { Idle = "TikiClub", HitAnimations = { "Hit_Tiki_Smash", "Hit_Tiki_Swing", "Hit_Tiki_Uppercut" } }, Asset = "TOOL_RopeToy", NeedsModel = true },
	{ Id = "SailAxe", Order = 23, DisplayName = "Sail Axe", Power = 3_200_000, Price = 200e18, TargetZones = { 9, 9 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Obsidian_Cleave", "Hit_Obsidian_Reap", "Hit_Obsidian_Rise" }, FullHits = true, Idle = "ObsidianAxe", Before = {}, Asset = "TOOL_HacheVoile" },
	{ Id = "BeardedAxe", Order = 0, DisplayName = "Bearded Axe", Power = 3.2e6, Price = 200e18, TargetZones = { 9, 9 }, HitAnimation = "HitWindowHeavy", HitAnimations = ownHits("BeardedAxe"), FullHits = true, Idle = "BeardedAxe", Before = { Idle = "ObsidianAxe", HitAnimations = { "Hit_Obsidian_Cleave", "Hit_Obsidian_Reap", "Hit_Obsidian_Rise" } }, Asset = "TOOL_BeardedAxe", NeedsModel = true },
	{ Id = "BeerTankard", Order = 0, DisplayName = "Beer Tankard", Power = 5_100_000, Price = 430e18, TargetZones = { 9, 9 }, HitAnimation = "HitWindowHeavy", HitAnimations = ownHits("BeerTankard"), FullHits = true, Idle = "BeerTankard", Before = { Idle = "Wrench", HitAnimations = { "Hit_Light_Overhead", "Hit_Light_Side", "Hit_Light_Backhand" } }, Asset = "TOOL_BeerTankard", NeedsModel = true },
	{ Id = "VikingShield", Order = 0, DisplayName = "Viking Shield", Power = 8_100_000, Price = 940e18, TargetZones = { 9, 9 }, HitAnimation = "HitWindowHeavy", HitAnimations = ownHits("VikingShield"), FullHits = true, Idle = "VikingShield", Before = { Idle = "FryingPan", HitAnimations = { "Hit_Pan_Flat", "Hit_Pan_Overhead", "Hit_Pan_Backhand" } }, Asset = "TOOL_VikingShield", NeedsModel = true },
	{ Id = "GoldKhopesh", Order = 24, DisplayName = "Gold Khopesh", Power = 12_800_000, Price = 2e21, TargetZones = { 10, 10 }, HitAnimation = "HitWindow", HitAnimations = { "Hit_Machete_DiagDown", "Hit_Khopesh_Slice", "Hit_Machete_DiagUp" }, FullHits = true, Idle = "Machete", Before = {}, Asset = "TOOL_KhopeshDOr" },
	{ Id = "MummyFist", Order = 0, DisplayName = "Mummy Fist", Power = 20_000_000, Price = 4.2e21, TargetZones = { 10, 10 }, HitAnimation = "HitWindowHeavy", HitAnimations = ownHits("MummyFist"), FullHits = true, Idle = "MummyFist", Before = { Idle = "Wrench", HitAnimations = { "Hit_Light_Overhead", "Hit_Light_Side", "Hit_Light_Backhand" } }, Asset = "TOOL_MummyFist", NeedsModel = true },
	{ Id = "JackalSceptre", Order = 0, DisplayName = "Jackal Sceptre", Power = 32_000_000, Price = 9.2e21, TargetZones = { 10, 10 }, HitAnimation = "HitWindowHeavy", HitAnimations = ownHits("JackalSceptre"), FullHits = true, Idle = "JackalSceptre", Before = { Idle = "Crowbar", HitAnimations = { "Hit_Crowbar_Overhead", "Hit_Crowbar_Thrust", "Hit_Crowbar_Side" } }, Asset = "TOOL_JackalSceptre", NeedsModel = true },
	{ Id = "MorningStar", Order = 25, DisplayName = "Morning Star", Power = 51_200_000, Price = 20e21, TargetZones = { 11, 11 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Magma_Meteor", "Hit_Magma_Sweep", "Hit_MorningStar_Erupt" }, FullHits = true, Idle = "MagmaHammer", Before = {}, Asset = "TOOL_MasseDArmes" },
	{ Id = "SwordAndShield", Order = 0, DisplayName = "Sword and Shield", Power = 81_000_000, Price = 45e21, TargetZones = { 11, 11 }, HitAnimation = "HitWindow", HitAnimations = ownHits("SwordAndShield"), FullHits = true, Idle = "SwordAndShield", Before = { Idle = "Machete", HitAnimations = { "Hit_Machete_DiagDown", "Hit_Machete_Slice", "Hit_Machete_DiagUp" } }, Asset = "TOOL_SwordAndShield", NeedsModel = true },
	{ Id = "BatteringRam", Order = 0, DisplayName = "Battering Ram", Power = 130_000_000, Price = 100e21, TargetZones = { 11, 11 }, HitAnimation = "HitWindowHeavy", HitAnimations = ownHits("BatteringRam"), FullHits = true, Idle = "BatteringRam", Before = { Idle = "Crowbar", HitAnimations = { "Hit_Crowbar_Overhead", "Hit_Crowbar_Thrust", "Hit_Crowbar_Side" } }, Asset = "TOOL_BatteringRam", NeedsModel = true },
	{ Id = "GoldTrident", Order = 26, DisplayName = "Gold Trident", Power = 204_800_000, Price = 225e21, TargetZones = { 12, 12 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_Trident_Thrust", "Hit_Trident_Stab", "Hit_Trident_Sweep" }, FullHits = true, Idle = "GoldTrident", Before = {}, Asset = "TOOL_TridentDOr" },
	{ Id = "LobsterClaw", Order = 0, DisplayName = "Lobster Claw", Power = 330_000_000, Price = 520e21, TargetZones = { 12, 12 }, HitAnimation = "HitWindowHeavy", HitAnimations = ownHits("LobsterClaw"), FullHits = true, Idle = "LobsterClaw", Before = { Idle = "TikiClub", HitAnimations = { "Hit_Tiki_Smash", "Hit_Tiki_Swing", "Hit_Tiki_Uppercut" } }, Asset = "TOOL_LobsterClaw", NeedsModel = true },
	{ Id = "Hammerhead", Order = 0, DisplayName = "Hammerhead", Power = 520_000_000, Price = 1.1e24, TargetZones = { 12, 12 }, HitAnimation = "HitWindowHeavy", HitAnimations = ownHits("Hammerhead"), FullHits = true, Idle = "Hammerhead", Before = { Idle = "StoneAxe", HitAnimations = { "Hit_StoneAxe_Chop", "Hit_StoneAxe_Side", "Hit_StoneAxe_Wild" } }, Asset = "TOOL_Hammerhead", NeedsModel = true },
}

-- Armes NeedsModel dont le modèle est dans la place. Le serveur la regarde une fois, au chargement, et l'écrit dans l'attribut de ce
-- module ; le client lit cet attribut, arrivé avec le module (comme Config/NewZoneItems) ; sans lui, il regarde sa propre place. Dans
-- le doute (dossier absent, bancs) : pas dans la place, donc pas vendue. Coupé : rien n'est lu ni écrit.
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
local function readPlace(): { string }
	local ids: { string } = {}
	local assets = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild("Tools") else nil
	for _, tool in ZoneWeapons do
		local model = if folder and tool.NeedsModel and tool.Asset then folder:FindFirstChild(tool.Asset, true) else nil
		local handle = if model then model:FindFirstChild("Handle") else nil -- sans elle, ToolService donnerait sa poignée grise
		if handle and handle:IsA("BasePart") then
			table.insert(ids, tool.Id)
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
for _, tool in ZoneWeapons do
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
	-- L-562 (Features.ToolIdle) : tenue de la batte (slot 2, attribut BatTool) et d'un petit objet de l'inventaire en main
	-- (HeldItemService ; un objet à deux mains garde HoldItem par-dessus, et toolnone dessous, comme avant).
	BatIdle = "Shoulder" :: IdleFamily,
	HeldItemIdle = "Item" :: IdleFamily,
	IdleFallback = IdleFallback,
	Replaced = Replaced, -- L-1034 : voir plus haut
}

export type Tools = typeof(Tools)

return DeepFreeze(Tools)
