--!strict
-- Les 6 zones de magasins PNJ du couloir (Partie 1, section 4).
-- Zones[n] = zone n. Le code retrouve les magasins par le tag `NPCStore` et
-- l'attribut `Zone` (1 à 6), jamais par leur nom. L-771 : une 7e zone (Japan) avec Features.Zone7 / Zone7Dev ; partout,
-- le nombre de zones est #Zones (6 éteinte, 7 allumée). Sa rue est posée dans la map par ZoneMapService (serveur).
--
-- Rééquilibrage v2, passes 1 à 3 (Cantin, 2026-11-14 ; docs/claude/notes/equilibrage-v2-proposition.md,
-- sections « Passe 3 du 14/11 (8 s) », P2.2, P2.3 et 4.1 ; V0 proposés). Chaque zone fixe deux choses, SpeedRequired et son kit (Kit) ;
-- le reste est CALCULÉ ici, pour suivre tout seul une arme, une aura ou un plafond de coups qui change :
--   AdvisedDamage = « Strength » du panneau = P arme du kit × M aura du kit (1, 10, 300, 10K, 320K, 2M ; vague 68, a226 : avant 1, 10, 120, 1.5K, 20K, 2M)
--   AdvisedSpeed  = marche que donne SpeedRequired (Formulas.WalkSpeed : 16, 22, 28, 33.9, 40, 45.9)
--   WindowHP      = PV / dégâts × AdvisedDamage, arrondi ; les trois nombres de la règle sont dans
--                   Balance.WindowHP (SoloBreakTime, LastZoneBreakTime, LastZoneTeamSize) :
--                   PV / dégâts = temps × MaxHitsPerSecond / (1 + RegenPerSecond × temps)
--                               = 6,5 × 5 / 1,195 = 27,197 : un joueur seul au niveau du panneau casse en
--                   6,5 s, à 5 coups/s, régénération de 3 %/s comprise (27, 272, 8 159, 271 967, 8 702 929) ;
--                   dernière zone (28/11 : en 6 s au lieu de 6,5) : × 2 joueurs, 6 × 5 × 2 / 1,18 = 50,847 ×
--                   (meilleure arme × meilleure aura) = 101 694 915 : deux joueurs au panneau cassent en 6 s, un
--                   joueur seul jamais dans le chrono de 8 s (14,6 s ; 8,5 s avec la potion de force ×1,5)
--   GuardSpeed    = 0,9 × AdvisedSpeed + 1, arrondi à 0,1 (20.8, 26.2, 31.5, 37, 42.3) : au seuil du panneau,
--                   le vigile reprend 1 stud par seconde au porteur (−10 % avec un colis). Zone 1 : 13,4 gardé
--                   (zone du tuto : 0,9 × 16 − 1).
-- Vague 61 (a198, Cantin) : vitesse réelle × Balance.Stats.RealSpeedScale. AdvisedSpeed (la marche réelle que
-- donne SpeedRequired, Formulas.WalkSpeed) et GuardSpeed (marge de 1 stud/s comprise, zone 1 : 13,4 à l'échelle 1)
-- en sont multipliés ; SpeedRequired (Speed affichée) ne change pas.
-- Vague 61 (a198, Cantin : « Tu les mets à 15 PV ») : la zone 1 fixe ses PV (WindowHP = 15, V0) au lieu du calcul
-- (27) : 15 coups avec les poings de départ (Fists, 1 dégât), 3 s au plafond de 5 coups/s (3,3 s avec la
-- régénération de 3 %/s). Les autres zones gardent le calcul.

local DeepFreeze = require(script.Parent.DeepFreeze)
local Balance = require(script.Parent.Balance)
local Cosmetics = require(script.Parent.Cosmetics)
local Tools = require(script.Parent.Tools)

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

-- L-771 (12/12) : zone 7 « Japan » allumée ? Config/Rarities décide (Features.Zone7 / Zone7Dev, catalogue v3) : la zone 7
-- existe ici si et seulement si Rarities.ZoneOdds[7] existe. Chargé s'il est là (bancs à liste de modules fixe : éteinte).
-- ZoneOdds des zones ouvertes : lu aussi par les zones 8 à 12.
local ZONE_ODDS: { [number]: any } = (function(): { [number]: any }
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("Rarities")
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" and type(result.ZoneOdds) == "table" then
			return result.ZoneOdds
		end
	end
	return {}
end)()
local ZONE7: boolean = ZONE_ODDS[7] ~= nil

-- Zone 2 facile (Cantin, 14/12 : « tu réduis la difficulté de la zone 2, juste la zone 2 […] après le tuto, elle peut direct
-- aller à la zone 2 » ; Features.Zone2Easy / Zone2EasyDev, lu au chargement : pris au prochain serveur). Allumé, avec la
-- table 2 de l'économie, la zone 2 demande ce que le nouveau a en sortant du tuto, plus que la zone 1 sur chaque chiffre :
--   SpeedRequired = ZONE2_EASY_SPEED, 30 au lieu de 15K (V0 du chef code, 14/12 : ce que donne une étape Train de 5 s au
--                   niveau 1 du tapis, 6 par seconde ; le tuto de 10 s en donne 60, au-dessus). Valeur propre à
--                   l'exception : Economy.Zone1SpeedRequired (minimum du vigile de la zone 1, Config/Chase) n'est pas lue ;
--   AdvisedDamage = puissance de la ventouse (Plunger, l'arme achetée au tuto v3, Config/Tutorial.V3.ToolToBuy ; arme de
--                   la zone 1, sans multiplicateur d'aura) : 2 au lieu de 10 (Wrench × Spark) ;
--   WindowHP      = la règle commune (Balance.WindowHP) sur ces 2 dégâts : 54 au lieu de 272, cassée en 6,5 s à la ventouse ;
--   AdvisedSpeed, GuardSpeed, PanelCarrySpeed : la règle commune sur la Speed 30 (vigile de jour 15,6 à l'échelle 1 au
--                   lieu de 20,8 ; marche au panneau 16,2 au lieu de 22) : au panneau, la poursuite reste celle de toutes
--                   les zones (le vigile tient son écart), pour un joueur qui sort du tuto (30 ou 60 de Speed).
-- Kit, revenus, raretés, prix, table de l'économie (conversion des profils) et zones 1, 3 à 7 : inchangés. Le Kit reste
-- { Wrench, Spark } : Config/AuraMerge y lit l'aura de la zone 2 (puissance ×2 des armes de la zone 2). Coupé, sans la
-- ventouse (Features.WeaponsV2) ou avec la table 1 : la zone 2 d'avant, exactement.
-- L-873 (Clément 13/12, Features.ShortCorridor / ShortCorridorDev, Balance.ShortCorridor) : map courte. ReturnDistance
-- (studs jusqu'à la zone safe ; plus lu par le jeu, gardé pour les outils d'équilibrage) × le rapport, zone par zone, du
-- trajet vitrine → bord de la zone safe (x 24) mesuré dans le DEV : ancien 96,2 / 386 / 780 / 1 199 / 1 669 / 2 179, nouveau
-- 60,3 / 213,7 / 421,7 / 644,2 / 884,2 / 1 168,2 ; zone 7 (absente de la map) × le rapport du couloir, 0,5418. Coupé : avant.
local SHORT: boolean = Balance.ShortCorridor == true

local ZONE2_EASY_TOOL = "Plunger"
-- Cantin (17/12, séance de tests : « la différence entre la zone 2 et la zone 3 en termes de speed est beaucoup trop grande ;
-- augmenter la speed de la zone 2, mais on garde la force telle quelle ») : 15K, comme la table 2 (écart ×107 avec la zone 3,
-- comme entre les autres zones) ; ventouse (2) et vitrine de 54 PV gardées. Avant : 30 (sortie du tuto).
local ZONE2_EASY_SPEED = 15_000
local ZONE2_EASY: boolean = (function(): boolean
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
	local on = features.Zone2Easy == true or (features.Zone2EasyDev == true and env.IsDevLike == true)
	return on and ECO ~= nil and Tools.ById[ZONE2_EASY_TOOL] ~= nil
end)()

-- L-979 (Cantin, 22/12 : les sujets de Clément du 21/12, dont « 15 000 n'est pas un vrai verrou ») : le panneau de la zone 2 dit
-- vrai et baisse (Features.Zone2Sign / Zone2SignDev, table 2 seulement, lu au chargement : pris au prochain serveur). La
-- rampe du vigile couvre alors la zone 2 (Config/Chase.V3.Ramp, même interrupteur) : dessous, il attrape ; au panneau, une
-- fuite propre réussit. 3 000 : Cantin, 22/12 (L-995 point 1 ; agents-rapport/seuils-2212.md), à la place des 5 000 du
-- même jour et des 15K du 17/12, qu'aucune règle n'appliquait. Coupé : les lignes d'avant.
local ZONE2_SIGN_SPEED = 3_000
local function signOn(name: string): boolean
	local ok, on = pcall(function(): boolean
		local features = require(script.Parent:FindFirstChild("Features") :: any) :: any
		if features[name] == true then
			return true
		end
		local env = require(script.Parent:FindFirstChild("GameEnv") :: any) :: any
		return features[name .. "Dev"] == true and env.IsDevLike == true
	end)
	return ok and on == true
end
local ZONE2_SIGN: boolean = ECO ~= nil and signOn("Zone2Sign")
-- L-995 point 1 (Cantin, 22/12 : « tu peux baisser la zone 3 à 300 000 » ; Features.Zone3Sign / Zone3SignDev, table 2 seulement,
-- lu au chargement) : le panneau de la zone 3 à 300 000 au lieu de 1,6 M. La rampe du vigile de zone 3 garde ses réglages
-- (Config/Chase.V3.Ramp) : elle ne dépend que du rapport Speed / panneau. Coupé : 1,6 M.
local ZONE3_SIGN_SPEED = 300_000
local ZONE3_SIGN: boolean = ECO ~= nil and signOn("Zone3Sign")
-- Cantin, 22/12 au soir (Features.Zone4Sign / Zone4SignDev, table 2 seulement, lu au chargement) : le panneau de la zone 4 à
-- 60 M au lieu de 170 M, avec le Hammer à 250 M $ (Config/Economy.EARLY_PRICES) : zone 4 vers 35 min au lieu de 49 au
-- simulateur, zones 5 et 6 inchangées. Coupé : 170 M.
local ZONE4_SIGN_SPEED = 60_000_000
local ZONE4_SIGN: boolean = ECO ~= nil and signOn("Zone4Sign")

-- Clément (14/12 : « Trop de pv fenetre zone 1 mettre 5 » ; Features.Zone1WindowHP5 / Zone1WindowHP5Dev, lu au chargement :
-- pris au prochain serveur) : la vitrine de la zone 1 a ZONE1_WINDOW_HP PV au lieu des 15 de la vague 61 (5 coups aux
-- poings, 3 à la ventouse). Zones 2 à 7 inchangées, toujours au-dessus (54 ou 272 PV en zone 2). Modules absents (bancs à
-- liste de modules fixe) : coupé. Coupé : 15, comme avant.
local ZONE1_WINDOW_HP = 5
local ZONE1_HP5: boolean = (function(): boolean
	local ok, on = pcall(function(): boolean
		local features = require(script.Parent:FindFirstChild("Features") :: any) :: any
		if features.Zone1WindowHP5 == true then
			return true
		end
		local env = require(script.Parent:FindFirstChild("GameEnv") :: any) :: any
		return features.Zone1WindowHP5Dev == true and env.IsDevLike == true
	end)
	return ok and on == true
end)()

export type Zone = {
	Index: number,
	Theme: string, -- nom affiché de la zone, en anglais (catalogue 10.5, liaison L-036)
	-- Ville de la zone, écrite sur le bandeau d'entrée UI_ZoneBanner (liaison L-110, noms de Clément du
	-- 2026-11-12). nil : pas encore de ville (zone 1) ; le bandeau écrit alors Theme en capitales.
	City: string?,
	Stores: { string }, -- noms affichés des 2 magasins PNJ, en anglais comme leurs enseignes (L-036)
	-- Les mêmes magasins, dans le même ordre, sous leur nom d'asset (10.3) : le modèle de Clément
	-- s'appelle STORE_Z<n>_<Id> (« STORE_Z1_Superette »). Ce sont les noms de la colonne « Magasins
	-- PNJ » de la section 4, sans accents ni espaces, tels qu'ils sont dans la place. Ils servent
	-- seulement à retrouver le nom affiché d'un magasin (StoreInfoController, DEV-030).
	StoreIds: { string },
	-- Speed affichée du panneau (Vitesse × trail, v2) : c'est elle que les panneaux écrivent et comparent à
	-- l'attribut ShownSpeed du joueur (StatsService).
	SpeedRequired: number,
	-- Kit du panneau (v2) : Id de l'arme (Config/Tools), puis de l'aura (Config/Cosmetics ; absente = sans aura).
	Kit: { string },
	WindowHP: number, -- PV de la vitrine (calculé, voir l'en-tête)
	AdvisedDamage: number, -- dégâts par coup conseillés = arme × aura du kit (calculé)
	AdvisedSpeed: number, -- WalkSpeed que donne SpeedRequired (calculé)
	GuardSpeed: number, -- WalkSpeed du vigile de jour (calculé, sauf la zone 1)
	-- Option A (Cantin, 29/11) : marche d'un porteur exactement au panneau, objet compris (calculé). Lue seulement par la
	-- poursuite V3 du vigile de magasin de jour (GuardService._LawSpeed, Chase.V3.PanelBase) ; la V2 et les autres
	-- poursuivants gardent GuardSpeed.
	PanelCarrySpeed: number,
	ReturnDistance: number, -- studs jusqu'à la zone safe (zones ×1,25 de Clément, 2026-11-08, liaison L-071)
	BaseIncome: number, -- $/s d'un objet Commun de la zone (R zone, section 7.1) ; vague 76 : plus lu par Formulas.ItemIncome (Rarities.Income)
}

-- Ce que chaque zone fixe ; les champs calculés sont ajoutés plus bas.
type ZoneBase = {
	Index: number,
	Theme: string,
	City: string?,
	Stores: { string },
	StoreIds: { string },
	SpeedRequired: number,
	Kit: { string },
	GuardSpeed: number?, -- fixé seulement pour la zone 1, à l'échelle 1 (× RealSpeedScale plus bas)
	WindowHP: number?, -- fixé seulement pour la zone 1 (vague 61) ; sinon calculé
	Damage: number?, -- force du panneau, à la place de celle du Kit (la zone 7 seulement)
	ReturnDistance: number,
	BaseIncome: number,
	-- L-771 : Speed demandée avec la table 2 de l'économie pour une zone que Config/Economy.SpeedRequired n'a pas encore
	-- (la zone 7 : ses tables s'arrêtent à la zone 6, lues aussi par la conversion des profils). Seulement la zone 7.
	EcoSpeedRequired: number?,
}

local List: { ZoneBase } = {
	{
		Index = 1,
		Theme = "Mini Mart",
		Stores = { "Mini Mart", "Kiosk" },
		StoreIds = { "Superette", "Kiosque" },
		SpeedRequired = 0,
		Kit = { "Fists" },
		GuardSpeed = 13.4,
		WindowHP = 15, -- V0 (Cantin, vague 61) : 15 coups aux poings
		ReturnDistance = if SHORT then 47 else 75, -- L-873 : map courte, voir SHORT
		BaseIncome = 1,
	},
	{
		Index = 2,
		Theme = "Pirate Port", -- Cantin 09/12 : bandeau sans ville, comme la zone 1
		-- L-669 (Clément, 09/12) : zone 2 portée dans la vraie map, deux navires pirates (STORE_Z2_NavireNord, STORE_Z2_NavireSud).
		-- Noms affichés : V0 du code (L-669 n'en donne pas, les navires n'ont pas d'enseigne écrite).
		Stores = { "Pirate Ship", "Treasure Ship" },
		StoreIds = { "NavireNord", "NavireSud" },
		SpeedRequired = 3_000,
		Kit = { "Wrench", "Spark" },
		ReturnDistance = if SHORT then 97 else 175, -- L-873 : map courte, voir SHORT
		BaseIncome = 8,
	},
	{
		Index = 3,
		Theme = "Christmas Village", -- Cantin 09/12 : bandeau sans ville, comme la zone 1
		-- L-669 (Clément, 09/12) : zone 3 Noël portée dans la vraie map (STORE_Z3_MagasinNord, STORE_Z3_MagasinSud). Noms
		-- affichés : les enseignes de Clément (MAP-003 : SANTA'S WORKSHOP, NORTH POLE POST).
		Stores = { "Santa's Workshop", "North Pole Post" },
		StoreIds = { "MagasinNord", "MagasinSud" },
		SpeedRequired = 100_000,
		Kit = { "Crowbar", "Flame" },
		ReturnDistance = if SHORT then 162 else 300, -- L-873 : map courte, voir SHORT
		BaseIncome = 60,
	},
	{
		Index = 4,
		Theme = "Prehistoric Valley", -- Cantin 10/12 : « Préhistoire », bandeau sans ville comme les zones 1 à 3 (nom anglais : V0 du code)
		-- L-717 (Clément, 10/12) : zone 4 Préhistoire portée dans la vraie map (STORE_Z4_MammothMart, STORE_Z4_RexCo). Noms
		-- affichés : les enseignes de Clément (MAMMOTH MART, REX & CO.) ; bandeau : voir Theme.
		Stores = { "Mammoth Mart", "Rex & Co." },
		StoreIds = { "MammothMart", "RexCo" },
		SpeedRequired = 3_000_000,
		Kit = { "Hammer", "Lightning" },
		ReturnDistance = if SHORT then 242 else 450, -- L-873 : map courte, voir SHORT
		BaseIncome = 450,
	},
	{
		Index = 5,
		Theme = "Space Station", -- Cantin 10/12 : « Espace », bandeau sans ville comme les zones 1 à 3 (nom anglais : V0 du code)
		-- L-718 (Clément, 10/12) : zone 5 Espace posée dans la vraie map (STORE_Z5_UfoMart, STORE_Z5_Lab51). Noms affichés :
		-- V0 du code (enseignes en symboles, sans lettres) ; bandeau : voir Theme.
		Stores = { "UFO Mart", "Lab 51" },
		StoreIds = { "UfoMart", "Lab51" },
		SpeedRequired = 100_000_000,
		Kit = { "Sledgehammer", "Plasma" },
		ReturnDistance = if SHORT then 331 else 625, -- L-873 : map courte, voir SHORT
		BaseIncome = 3_500,
	},
	{
		Index = 6,
		Theme = "Ancient Greece", -- Cantin 10/12 : « Grèce », bandeau sans ville comme les zones 1 à 3 (nom anglais : V0 du code)
		-- L-719 (Clément, 10/12) : zone 6 Grèce antique posée dans la vraie map (STORE_Z6_Olympus, STORE_Z6_Sparte). Noms
		-- affichés : V0 du code (enseignes en symboles, sans lettres) ; bandeau : voir Theme.
		Stores = { "Olympus", "Sparta" },
		StoreIds = { "Olympus", "Sparte" },
		SpeedRequired = 3_000_000_000,
		Kit = { "AngleGrinder", "Royal" },
		ReturnDistance = if SHORT then 442 else 825, -- L-873 : map courte, voir SHORT
		BaseIncome = 25_000,
	},
}

-- L-771 (Clément, feu vert de Cantin le 12/12) : zone 7 « Japan », derrière Features.Zone7 / Zone7Dev (voir ZONE7 plus
-- haut ; éteinte : les 6 zones d'avant, exactement). Chaque nombre est une V0 qui prolonge les zones 1 à 6 :
--   Stores, StoreIds : enseignes de Clément (MAP-031), nord puis sud ; modèles STORE_Z7_ShogunsArmory (nord) et
--     STORE_Z7_NineTailsShrine (sud), sur le modèle NavireNord / NavireSud, MammothMart / RexCo… ;
--   SpeedRequired : table 1 = 100B (× 33 et × 30 en alternance : 3K, 100K, 3M, 100M, 3B, puis × 33) ; table 2 = 120T
--     (× 10 de la zone 6 ; 143 studs/s au panneau ; Cantin 22/12, note 2026-12-22_calage_zones_7_a_12.md ; avant : 3,2Qa) ;
--   Kit : la meilleure arme et la meilleure aura qui existent (Magma Hammer 200K × Royal ×20 = 4M, × 2 de la zone 6) ;
--     Magma Hammer est l'arme de la zone 7, prix et puissance inchangés (Cantin, 22/12) ;
--   Damage : 8M (Cantin, 25/12 : « censé être plus dur la zone 7 » ; V0) : entre la zone 6 (panneau 4M) et la zone 8 (16M). Au kit, 4M,
--     son panneau et ses vitrines étaient ceux de la zone 6. C'est la force du Giant Nigiri, l'arme du milieu de la zone 7 ;
--   WindowHP : cassable seul à la force du panneau, comme les zones 1 à 5 (Cantin, 22/12) : 27,197 × 8M ; au Magma Hammer (4M), à deux ;
--   GuardSpeed : la règle du vigile de jour (0,9 × marche du panneau + 1, × l'échelle réelle) ;
--   ReturnDistance : + 225 (75, 175, 300, 450, 625, 825 : + 25 d'écart à chaque zone) = 1 050 ;
--   BaseIncome : × 8 (plus lu par Formulas.ItemIncome depuis la vague 76 ; gardé pour la forme de la table).
if ZONE7 then
	table.insert(List, {
		Index = 7,
		Theme = "Japan", -- bandeau sans ville, comme les zones 1 à 6
		Stores = { "Shogun's Armory", "Nine Tails Shrine" },
		StoreIds = { "ShogunsArmory", "NineTailsShrine" },
		SpeedRequired = 100_000_000_000,
		EcoSpeedRequired = 120_000_000_000_000,
		-- Magma Hammer n'existe qu'avec Features.WeaponsV2 (Config/Tools) ; sans lui, le kit de la zone 6.
		Kit = { if Tools.ById.MagmaHammer ~= nil then "MagmaHammer" else "AngleGrinder", "Royal" },
		Damage = 8_000_000,
		ReturnDistance = if SHORT then 569 else 1_050, -- L-873 : map courte, voir SHORT
		BaseIncome = 200_000,
	})
end
-- Cantin 22/12 : zones 8 à 12, chacune ouverte si et seulement si Rarities.ZoneOdds[zone] existe (Features.Zone8 à Zone12). Speed
-- du panneau (table 2 : 800T, 6Qa, 60Qa, 900Qa, 8Qi) : note 2026-12-22_calage_zones_7_a_12.md. Magasins : plan du 21/12, nord
-- puis sud ; StoreIds : ceux de Config/StoreHazards. V0 : Theme, table 1 (SpeedRequired, BaseIncome), ReturnDistance.
-- Kit : l'arme de la zone (L-993, Config/Tools, présente sous la même condition) et l'aura Royal ; vitrine cassable seul au kit.
local LATER_ZONES: { ZoneBase } = {
	{
		Index = 8,
		Theme = "Pet Shop",
		Stores = { "Pet Palace", "Exotic Pets" },
		StoreIds = { "PetPalace", "ExoticPets" },
		SpeedRequired = 3e12,
		EcoSpeedRequired = 800e12,
		Kit = { "FishBone", "Royal" },
		ReturnDistance = if SHORT then 704 else 1_300,
		BaseIncome = 1_600_000,
	},
	{
		Index = 9,
		Theme = "Viking",
		Stores = { "Longhouse Traders", "Rune Forge" },
		StoreIds = { "LonghouseTraders", "RuneForge" },
		SpeedRequired = 100e12,
		EcoSpeedRequired = 6e15,
		-- L-1034 : Bearded Axe, à la même puissance, dès que son modèle est dans la place (Config/Tools.Replaced).
		Kit = { if Tools.ById.BeardedAxe ~= nil then "BeardedAxe" else "SailAxe", "Royal" },
		ReturnDistance = if SHORT then 853 else 1_575,
		BaseIncome = 12_800_000,
	},
	{
		Index = 10,
		Theme = "Ancient Egypt",
		Stores = { "Pharaoh's Bazaar", "Tomb Treasures" },
		StoreIds = { "PharaohsBazaar", "TombTreasures" },
		SpeedRequired = 3e15,
		EcoSpeedRequired = 60e15,
		Kit = { "GoldKhopesh", "Royal" },
		ReturnDistance = if SHORT then 1_016 else 1_875,
		BaseIncome = 102_400_000,
	},
	{
		Index = 11,
		Theme = "Knights",
		Stores = { "Royal Armory", "Dragon's Roost" },
		StoreIds = { "RoyalArmory", "DragonsRoost" },
		SpeedRequired = 100e15,
		EcoSpeedRequired = 900e15,
		Kit = { "MorningStar", "Royal" },
		ReturnDistance = if SHORT then 1_192 else 2_200,
		BaseIncome = 819_200_000,
	},
	{
		Index = 12,
		Theme = "Atlantis",
		Stores = { "Pearl Vault", "Coral Palace" },
		StoreIds = { "PearlVault", "CoralPalace" },
		SpeedRequired = 3e18,
		EcoSpeedRequired = 8e18,
		Kit = { "GoldTrident", "Royal" },
		ReturnDistance = if SHORT then 1_382 else 2_550,
		BaseIncome = 6_553_600_000,
	},
}
for _, zone in LATER_ZONES do
	if ZONE_ODDS[zone.Index] ~= nil then
		table.insert(List, zone)
	end
end
-- La zone 6 se casse à deux joueurs (Balance.WindowHP), avec ou sans zone 7 ; à partir de la zone 7, une vitrine se casse
-- seul au kit (Cantin, 22/12). Shared/AdvicePanel (force écrite sur le panneau) suit la même règle.
local TEAM_ZONE = 6

local stats = Balance.Stats
local window = Balance.Window

-- La formule de Formulas.WalkSpeed, sans trail (Formulas requiert ce module : elle est recopiée ici, et un
-- banc vérifie que les deux donnent le même nombre).
-- Vague 61 : à l'échelle 1 ; la marche réelle (AdvisedSpeed) = RealSpeedScale × walkFor.
local SPEED_SCALE = stats.RealSpeedScale
local function walkFor(shownSpeed: number): number
	return math.min(stats.MaxWalkSpeed, stats.BaseWalkSpeed + stats.WalkPerDecade * math.log10(1 + shownSpeed / stats.SpeedScale))
end

-- PV d'une vitrine par point de dégâts du panneau, pour `players` joueurs qui cassent en `seconds` s au plafond
-- de coups, régénération comprise (règle et nombres : Balance.WindowHP).
local function hpPerDamage(players: number, seconds: number): number
	return players * seconds * Balance.Hit.MaxHitsPerSecond / (1 + window.RegenPerSecond * seconds)
end
local rule = Balance.WindowHP
local SOLO_HP_PER_DAMAGE = hpPerDamage(1, rule.SoloBreakTime) -- zones 1 à 5, et 7 : 27,197
-- Zone 6 : à deux au kit du panneau (Cantin, 2026-11-14) : 50,847 (28/11). Seul avec la potion de force : 8,5 s pour 8.
-- 01/12 (Cantin, V1) : seul possible avec l'équipement de fin de jeu (Chainsaw avec la potion, Magma Hammer sans), PV inchangés.
local LAST_HP_PER_DAMAGE = hpPerDamage(rule.LastZoneTeamSize, rule.LastZoneBreakTime)
-- Vigile de jour (note 4.1) : 0,9 × marche conseillée + 1, arrondi à 0,1.
local GUARD_MARGIN = 1

-- a486 (économie « B/T », Config/Economy) : avec la table 2, la Speed demandée de chaque zone est remplacée ici, avant
-- le calcul (les lignes SpeedRequired de List plus haut restent la table 1) : 15K, 1,6M, 170M, 19B, 30T ; marche aux
-- panneaux 22, 28, 34, 40 comme avant, 49,4 en zone 6 ; les PV des vitrines ne bougent pas, les armes non plus.
if ECO ~= nil then
	for index, base in List do
		local speedRequired = ECO.SpeedRequired[index] or (if ECO.Version == 2 then base.EcoSpeedRequired else nil)
		assert(type(speedRequired) == "number", `Config/Zones : SpeedRequired de la zone {index} absent de Config/Economy`)
		base.SpeedRequired = speedRequired
	end
end
-- Zone 2 facile (voir ZONE2_EASY plus haut) : la Speed du tuto, avant le calcul de la marche et du vigile.
if ZONE2_EASY then
	List[2].SpeedRequired = ZONE2_EASY_SPEED
end
if ZONE3_SIGN then
	List[3].SpeedRequired = ZONE3_SIGN_SPEED -- L-995 (voir ZONE3_SIGN plus haut)
end
if ZONE4_SIGN then
	List[4].SpeedRequired = ZONE4_SIGN_SPEED -- voir ZONE4_SIGN plus haut
end
if ZONE2_SIGN then
	List[2].SpeedRequired = ZONE2_SIGN_SPEED -- L-979 (voir ZONE2_SIGN plus haut)
end
-- Vitrine de la zone 1 à 5 PV (voir ZONE1_HP5 plus haut).
if ZONE1_HP5 then
	List[1].WindowHP = ZONE1_WINDOW_HP
end

local Zones: { Zone } = {}
for index, base in List do
	local tool = Tools.ById[base.Kit[1]]
	assert(tool, `Config/Zones : arme inconnue {base.Kit[1]} (zone {index})`)
	local auraMultiplier = Cosmetics.NoneMultiplier
	local auraId = base.Kit[2]
	if auraId ~= nil then
		local aura = Cosmetics.ById[auraId]
		assert(aura and aura.Kind == "Aura", `Config/Zones : aura inconnue {auraId} (zone {index})`)
		auraMultiplier = aura.Multiplier
	end
	local damage = base.Damage or tool.Power * auraMultiplier
	if ZONE2_EASY and index == 2 then
		damage = Tools.ById[ZONE2_EASY_TOOL].Power -- la ventouse du tuto (voir ZONE2_EASY)
	end
	local walk = walkFor(base.SpeedRequired)
	Zones[index] = {
		Index = base.Index,
		Theme = base.Theme,
		City = base.City,
		Stores = base.Stores,
		StoreIds = base.StoreIds,
		SpeedRequired = base.SpeedRequired,
		Kit = base.Kit,
		WindowHP = base.WindowHP
			or math.round((if index == TEAM_ZONE then LAST_HP_PER_DAMAGE else SOLO_HP_PER_DAMAGE) * damage),
		AdvisedDamage = damage,
		AdvisedSpeed = walk * SPEED_SCALE,
		-- Calculée à l'échelle 1 (arrondi à 0,1 comme avant), puis × RealSpeedScale (vague 61).
		GuardSpeed = SPEED_SCALE
			* (base.GuardSpeed or math.round((Balance.Carry.NPCBoxSpeedMultiplier * walk + GUARD_MARGIN) * 10) / 10),
		-- Option A (Cantin, 29/11) : base de la poursuite V3 du vigile de magasin = marche d'un porteur au panneau, objet
		-- compris, calculée comme StatsService.Refresh (Formulas.WalkSpeed à trail 1, × Carry.NPCBoxSpeedMultiplier une
		-- fois, puis plafond Formulas.MaxWalkSpeed), dans le même ordre (même nombre au bit près), sans marge ni arrondi.
		-- Zone 1 (panneau 0) : la marche d'un porteur à Speed 0 (16 × 2 × 0,9 = 28,8). Au panneau, le vigile tient son
		-- écart ; sous le panneau, il le réduit (base − marche) ; au-dessus, il le tient (le retour de Guard/ChaseLaw).
		PanelCarrySpeed = math.min(SPEED_SCALE * walk * Balance.Carry.NPCBoxSpeedMultiplier, stats.MaxWalkSpeed * SPEED_SCALE),
		ReturnDistance = base.ReturnDistance,
		BaseIncome = base.BaseIncome,
	}
end

return DeepFreeze(Zones)
