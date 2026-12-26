--!strict
-- Récompenses quotidiennes et de temps de jeu (DEV-101 ; Partie 2, section 3.3 et « Proposition V0
-- d'Ironix » juste dessous ; liaison L-057). Lu par RewardService (serveur) et RewardsController (client).
--
-- Origine de chaque valeur, notée en commentaire :
--   3.3     section 3.3 de la Partie 2 (calendrier, jour manqué, minuit UTC) ;
--   V0 3.3  « Proposition V0 d'Ironix (2026-11-08) », écrite sous la section 3.3 (minimum par minute,
--           zone des colis, boost, paliers de temps de jeu) ;
--   V0      V0 proposé, absent du doc.
-- Unités : minutes pour les récompenses et les paliers (comme le doc), secondes ailleurs.
--
-- Coffre hebdomadaire (3.3, MAJ 1 ; agent a166) : Weekly ci-dessous, coupé par Features.WeeklyChest.

local DeepFreeze = require(script.Parent.DeepFreeze)

-- L-577 : modules de Config chargés s'ils sont là (bancs à liste de modules fixe, comme Config/Rebirths) ; sans eux, le
-- calendrier d'avant (comme en PROD).
local function optional(name: string): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild(name)
	end)
	if not found or module == nil then
		found, module = pcall(function(): any
			return (script.Parent :: any)[name]
		end)
	end
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return {}
end
local Features: any = optional("Features")
local ProductIds: any = optional("ProductIds")
-- L-577 (Clément, 01/12) : récompenses du jour v2 (Features.RewardsV2 partout, RewardsV2Dev dans le jeu DEV et TEST).
local REWARDS_V2: boolean = Features.RewardsV2 == true or (Features.RewardsV2Dev == true and ProductIds.IsDev == true)
-- L-738 (Clément, 10/12 au soir) : J2 colis de la zone 3, J7 objet Légendaire de n'importe quelle zone (Features.DailyJ2J7
-- partout, DailyJ2J7Dev dans le jeu DEV et TEST).
local DAILY_J2J7: boolean = Features.DailyJ2J7 == true or (Features.DailyJ2J7Dev == true and ProductIds.IsDev == true)
-- L-732 / L-741 (Cantin, 11/12) : sept paliers de temps de jeu (Features.Playtime7 partout, Playtime7Dev dans le jeu DEV et TEST).
local PLAYTIME_7: boolean = Features.Playtime7 == true or (Features.Playtime7Dev == true and ProductIds.IsDev == true)
-- L-788 (Clément, 12/12) : la case de 1 h donne un objet fixe (Features.PlaytimeFixedItem partout, PlaytimeFixedItemDev dans le
-- jeu DEV et TEST). L-792 : page du temps de jeu polie, textes (Features.PlaytimePolish / PlaytimePolishDev).
local PLAYTIME_FIXED_ITEM: boolean = Features.PlaytimeFixedItem == true or (Features.PlaytimeFixedItemDev == true and ProductIds.IsDev == true)
local PLAYTIME_POLISH: boolean = Features.PlaytimePolish == true or (Features.PlaytimePolishDev == true and ProductIds.IsDev == true)
-- L-860 (Clément 13/12, Cantin 14/12) : le CLAIM du cadeau du groupe donne l'objet fixe GroupGiftItem au lieu du ×2 LUCK
-- (Features.GroupGiftItem partout, GroupGiftItemDev dans le jeu DEV et TEST).
local GROUP_GIFT_ITEM: boolean = Features.GroupGiftItem == true or (Features.GroupGiftItemDev == true and ProductIds.IsDev == true)
-- L-904 (Clément 14/12) : J7 = Dragon Egg (Features.DailyDragonEgg partout, DailyDragonEggDev dans le jeu DEV et TEST).
local DAILY_DRAGON_EGG: boolean = Features.DailyDragonEgg == true or (Features.DailyDragonEggDev == true and ProductIds.IsDev == true)
-- L-1063 (Clément 26/12) : J2 = Ninja Sushi (Features.DailyDay2Item partout, DailyDay2ItemDev dans le jeu DEV et TEST).
local DAILY_DAY2_ITEM: boolean = (Features :: any).DailyDay2Item == true or ((Features :: any).DailyDay2ItemDev == true and ProductIds.IsDev == true)

-- Une récompense :
--   Cash   Minutes minutes de revenus (revenu par seconde du joueur au moment où il réclame, bonus
--          compris, comme le HUD), au moins MinCashPerMinute $ par minute ;
--   Box    l'objet d'un colis Tier, donné tout de suite dans l'inventaire (vague 43, Cantin du 2026-11-14 :
--          plus de colis à ouvrir en base ; UnboxService.GiveItem) : zone = la plus haute parmi les objets
--          du joueur (zone 1 sans objet), au moins MinZone ; rareté tirée avec les probabilités de ce type
--          de colis dans cette zone, seulement parmi MinRarity et au-dessus si MinRarity est donné ; objet
--          de cette rareté dans la zone, mutation et taille tirées comme à la mise en rayon ;
--          Vague 80 (a267) : avec BoxRarity au lieu de Tier, c'est un colis de RAYON de cette rareté (vague 76 :
--          les colis des rayons n'ont plus de type) : zone = la plus haute parmi les objets du joueur, au moins
--          MinZone et au moins la première zone où cette rareté existe ; rareté de l'objet tirée comme à
--          l'ouverture de ce colis sur un rayon de cette zone (ShelfBoxes.ContentWeights, chance ×1), jamais
--          sous BoxRarity (plancher, vague 81) ;
--          UnboxService.GiveBoxRarityItem ;
--   Boost  boost ×2 argent pendant Minutes minutes (MonetizationService.AddCashBoost : compté seulement
--          en jeu, un 2e boost prolonge le 1er) ;
--   ZoneBox a309 (Cantin, 22/11) : un colis de zone, ouvert TOUT DE SUITE avec la scène d'ouverture de la caisse
--          exclusive (mêmes règles : Monetization.Crate.Reveal, zone safe seulement ; ailleurs, objet donné sans scène),
--          puis l'objet est dans l'inventaire (inventaire plein : refusé, comme Box). Zone et chances : la règle
--          ZoneBox[Rule] plus bas (Shared/ZoneBoxOdds lit Config/Zones et Rarities.ZoneOdds / ZoneRarities au moment
--          du tirage, rien n'est recopié ici) ; objet par Items.Pick(zone, rareté), comme les rayons ;
--          UnboxService.GiveZoneBoxItem.
--   Tool   L-577 (Features.RewardsV2) : l'outil ToolId de Config/Tools (ToolService.Grant), équipé s'il est plus fort que
--          l'outil en main (même règle que la boutique d'armes) ; déjà possédé : ToolOwnedCash × son prix (Config/Tools,
--          table active de l'économie) en argent à la place.
--   Item   L-788 (Features.PlaytimeFixedItem) : l'objet précis ItemId de Config/Items, donné tout de suite, sans mutation ni
--          poids tirés (son revenu est celui du catalogue) ; inventaire plein : refusé, comme Box.
export type RewardKind = "Cash" | "Box" | "Boost" | "ZoneBox" | "Tool" | "Item"
export type Reward = {
	Kind: RewardKind,
	ItemId: string?, -- Item (L-788) : Id de Config/Items
	Minutes: number?, -- Cash, Boost
	Tier: string?, -- Box : Standard, Premium, Luxe
	BoxRarity: string?, -- Box (vague 80) : rareté du colis de rayon (Id de Config/Rarities) ; prime sur Tier
	MinRarity: string?, -- Box : rareté la plus basse possible (Id de Config/Rarities)
	MinZone: number?, -- Box : zone la plus basse possible
	Rule: string?, -- ZoneBox (a309) : nom de la règle dans Rewards.ZoneBox
	ToolId: string?, -- Tool (L-577) : Id de Config/Tools
}

-- a309 : règle d'un colis de zone (ZoneBox ; détail dans Shared/ZoneBoxOdds). Seuls les réglages de la règle sont ici :
-- zones, raretés de chaque zone et leurs chances se lisent dans Config/Zones et Config/Rarities, jamais recopiées.
export type ZoneBoxRule = {
	ZoneStep: number, -- zone de référence (la plus haute parmi les objets du joueur) + ZoneStep, au plus la dernière zone
	Exclude: { string }?, -- raretés jamais tirées (Id de Config/Rarities)
	TopCount: number?, -- seulement les TopCount meilleures raretés de la zone (Order), avec les poids TopWeights
	TopWeights: { number }?, -- de la plus basse à la plus haute ; une zone qui a moins de raretés prend les premiers
	TopBoost: number?, -- sans TopCount : chance de la plus haute rareté de la zone × TopBoost, l'écart pris sur la plus basse
	-- L-738 (Features.DailyJ2J7) :
	Zone: number?, -- zone fixe du colis, au lieu de la zone de référence + ZoneStep (bornée aux zones de Config/Zones)
	Rarity: string?, -- seulement cette rareté (Id de Config/Rarities), à 100 %, que les rayons de la zone l'aient ou non
	AnyZone: boolean?, -- avec Rarity : zone tirée par RewardService, chaque zone à chance égale, parmi celles qui ont un objet de cette rareté tirable (Items.ByZone)
}

-- Un palier de temps de jeu : Minutes de jeu dans la journée UTC.
export type PlaytimeTier = {
	Minutes: number,
	Reward: Reward,
}

local Rewards = {
	-- Calendrier de 7 jours (3.3), une réclamation par jour, dans l'ordre J1 à J7.
	-- a440 : avec Features.ZoneBoxEverywhere, J2 et J4 donnent le colis de zone de leur type (TierZoneBox : Zone,
	-- BestZone), ouvert tout de suite comme les paliers de temps de jeu (RewardService). J7 n'a plus de type (Cantin,
	-- 25/11) : un colis de rareté, allumé comme coupé.
	Daily = {
		{ Kind = "Cash", Minutes = 5 }, -- 3.3 : J1, 5 min de revenus
		{ Kind = "Box", Tier = "Standard" }, -- 3.3 : J2, colis Standard
		{ Kind = "Cash", Minutes = 15 }, -- 3.3 : J3, 15 min de revenus
		{ Kind = "Box", Tier = "Premium" }, -- 3.3 : J4, colis Premium
		{ Kind = "Boost", Minutes = 15 }, -- 3.3 : J5, boost ×2 argent 15 min
		{ Kind = "Cash", Minutes = 30 }, -- 3.3 : J6, 30 min de revenus
		-- 3.3 : J7, garanti Épique ou mieux ; V0 3.3 : zone 2 au moins (la zone 1 n'a que des Communs, L-033).
		-- a440 (Cantin, 25/11) : un colis Épique ou mieux, comme le coffre de la semaine (Weekly.Reward, BoxRarity :
		-- UnboxService.GiveBoxRarityItem), allumé comme coupé ; avant : colis Luxe avec MinRarity Epic.
		{ Kind = "Box", BoxRarity = "Epic", MinZone = 2 },
	} :: { Reward },

	-- L-577 (Clément, 01/12, en voyant la maquette des récompenses ; Features.RewardsV2 / RewardsV2Dev) : le calendrier v2,
	-- recopié dans Daily au chargement quand l'interrupteur est allumé (V2). Seuls J2 et J5 changent (a598, 02/12 : et J7, colis de zone NextZone) :
	--   J2 : le colis Épique, exactement comme J7 (BoxRarity Epic, zone 2 au moins) ;
	--   J5 : une grosse arme, V0 Sledgehammer (la masse de la maquette, arme de la zone 5 ; à confirmer par Clément).
	-- Proposé, pas fait : J7 en colis Légendaire (BoxRarity = "Legendary") pour qu'il reste la plus belle récompense, J2
	-- donnant maintenant la même chose.
	DailyV2 = {
		{ Kind = "Cash", Minutes = 5 },
		{ Kind = "Box", BoxRarity = "Epic", MinZone = 2 },
		{ Kind = "Cash", Minutes = 15 },
		{ Kind = "Box", Tier = "Premium" },
		{ Kind = "Tool", ToolId = "Sledgehammer" },
		{ Kind = "Cash", Minutes = 30 },
		-- a598 (Cantin, 02/12) : J7 = le colis de zone de la règle NextZone (ZoneBox, plus bas), comme le palier de 60 min :
		-- zone de référence + 1 (au plus la dernière), 3 meilleures raretés sans Secret à 60/30/10, ouvert avec la scène des
		-- colis offerts ; zone de référence = BestHeistZone avec Features.HeistZoneReference (RewardService.referenceZone).
		-- Avant : { Kind = "Box", BoxRarity = "Epic", MinZone = 2 }, comme J2.
		{ Kind = "ZoneBox", Rule = "NextZone" },
	} :: { Reward },
	V2 = REWARDS_V2, -- L-577 : calendrier v2 en service dans ce jeu (Daily = DailyV2)

	-- L-738 (Clément, réponse à L-733, validée par Cantin le 10/12 au soir : « Jour 2 mettre une boîte de zone 3, Jour 7
	-- mettre une boîte légendaire qui donne un item légendaire de n'importe quelle zone » ; Features.DailyJ2J7 /
	-- DailyJ2J7Dev) : ces jours remplacent ceux du calendrier en service (v1 ou v2) au chargement ; les autres jours ne
	-- changent pas. Les deux s'ouvrent tout de suite avec la scène des colis offerts, comme les colis de zone (ZoneBox).
	DailyJ2J7 = {
		[2] = { Kind = "ZoneBox", Rule = "Zone3" }, -- avant : colis Épique (v2) ou colis Standard (v1)
		[7] = { Kind = "ZoneBox", Rule = "LegendaryAnyZone" }, -- avant : colis de zone NextZone (v2) ou colis Épique (v1)
	} :: { [number]: Reward },
	J2J7 = DAILY_J2J7, -- L-738 : J2 et J7 de Clément en service dans ce jeu

	-- L-904 (Clément 14/12, choix final ; Features.DailyDragonEgg / DailyDragonEggDev) : le jour Day donne l'objet ItemId (Kind
	-- « Item », comme PlaytimeFixedItem), par-dessus le calendrier en service (v1, v2, J2J7). Remplace « Legendary Item
	-- $1.2M/s » et le Golden Rocket (exclusif Robux, refusé). Dragon Egg : Légendaire, zone 5, tirable.
	DailyDragonEgg = { Day = 7, ItemId = "Z5_OeufDeDragon" },
	DragonEgg = DAILY_DRAGON_EGG, -- L-904 : Dragon Egg au jour Day dans ce jeu

	-- L-1063 (choix de Clément, 26/12 ; Features.DailyDay2Item) : le jour Day donne l'objet ItemId, comme DailyDragonEgg. Ninja
	-- Sushi : Rare, zone 3, dans aucun rayon.
	DailyDay2Item = { Day = 2, ItemId = "Z3_SushiNinja" },

	-- L-904 point 1 (Features.RewardCashSpeed, lu par RewardService et RewardsController à chaque usage) : chaque récompense
	-- d'argent (Kind « Cash ») du calendrier et du temps de jeu donne aussi Minutes minutes de tapis en Vitesse (même nombre de
	-- minutes que l'argent : « 5 min cash » = « +5 min speed », règle de Clément) au gain par seconde du tapis du joueur au
	-- moment de la réclamation, le calcul des packs de Speed (L-807 : MonetizationService.SpeedPacks.gain, niveau du tapis ×
	-- gamepasses Speed, sans bulle, événement ni admin abuse ; Monetization.SpeedPackAmount). Aucune valeur de plus ici.

	-- L-577, V0 proposé : arme déjà possédée (Kind « Tool ») : cette part de son prix (Config/Tools.Price, table active de
	-- l'économie) en argent, pour que le jour ne soit jamais vide (1 = le prix entier).
	ToolOwnedCash = 1,

	-- Paliers de temps de jeu dans la journée UTC (V0 3.3), du plus court au plus long. a309 (Cantin, 22/11 ; remplace les
	-- objets des colis Standard et Premium tirés dans Rarities.BoxOdds) : 15 et 60 min donnent un colis de zone (ZoneBox).
	Playtime = {
		{ Minutes = 5, Reward = { Kind = "Cash", Minutes = 2 } }, -- V0 3.3 : 2 min de revenus (100 $ au moins)
		{ Minutes = 15, Reward = { Kind = "ZoneBox", Rule = "BestZone" } }, -- validé par Cantin, 22/11 : colis de la meilleure zone
		{ Minutes = 30, Reward = { Kind = "Boost", Minutes = 10 } }, -- V0 3.3 : boost ×2 argent 10 min
		{ Minutes = 60, Reward = { Kind = "ZoneBox", Rule = "NextZone" } }, -- validé par Cantin, 22/11 : colis rare de la zone suivante
	} :: { PlaytimeTier },

	-- L-732 / L-741 (Cantin, 11/12 ; Features.Playtime7 / Playtime7Dev) : sept paliers, recopiés dans Playtime au chargement
	-- quand l'interrupteur est allumé. Le palier est repéré par ses minutes (clé de Claimed dans le profil) : 15 et 30 min
	-- gardent leur minute, un palier déjà pris sous les 4 anciens ne se redonne pas ; 10, 20 et 45 min sont nouveaux (réclamables
	-- même si le joueur a déjà pris les anciens) ; 60 min change de gain (Légendaire de n'importe quelle zone, comme J7).
	PlaytimeV2 = {
		-- L-995 (Cantin et Clément, 22/12) : premier cadeau à 1 min (avant 5), même gain. Qui a déjà pris « 5 » le jour de
		-- la mise à jour peut prendre « 1 » une fois ce jour-là : accepté.
		{ Minutes = 1, Reward = { Kind = "Cash", Minutes = 2 } },
		{ Minutes = 10, Reward = { Kind = "Cash", Minutes = 5 } },
		{ Minutes = 15, Reward = { Kind = "ZoneBox", Rule = "BestZone" } },
		{ Minutes = 20, Reward = { Kind = "Boost", Minutes = 10 } },
		{ Minutes = 30, Reward = { Kind = "Cash", Minutes = 25 } },
		{ Minutes = 45, Reward = { Kind = "ZoneBox", Rule = "RareBestZone" } },
		{ Minutes = 60, Reward = { Kind = "ZoneBox", Rule = "EpicBestZone" } },
	} :: { PlaytimeTier },
	Playtime7 = PLAYTIME_7, -- L-732 : sept paliers en service dans ce jeu (Playtime = PlaytimeV2)

	-- L-788 point 1 (Clément, 12/12 ; Features.PlaytimeFixedItem) : le palier de Minutes minutes donne l'objet ItemId au lieu de
	-- son colis. V0 : 140M/s demandés ; l'objet du catalogue actif (v3, table 2) le plus proche est Flying Saucer (Z5, Épique,
	-- rang 1, 156 250 000 $/s ; Golden Cleats No. 10 est à égalité exacte) ; le suivant au-dessus fait 171,9M/s, au-dessous
	-- 83,2M/s.
	PlaytimeFixedItem = { Minutes = 60, ItemId = "Z5_SoucoupeVolante" },

	-- a309 (validé par Cantin, 22/11) : règles des colis de zone (Kind = "ZoneBox"), lues au moment du tirage par
	-- Shared/ZoneBoxOdds. Zone de référence = la plus haute parmi les objets du joueur (zone 1 sans objet).
	ZoneBox = {
		-- a440 (Features.ZoneBoxEverywhere) : un colis de la zone de référence, aux chances des rayons de cette zone
		-- (Rarities.ZoneOdds), sans rien changer : le « Box » du fourgon (Config/ArmoredVan.Rewards, V0 proposé par Cantin,
		-- 23/11). L'équivalent de l'ancien colis Standard (TierZoneBox, plus bas).
		Zone = { ZoneStep = 0 },
		-- 15 min : un colis de la zone de référence, aux chances des rayons de cette zone (Rarities.ZoneOdds) améliorées :
		-- chance de la rareté la plus haute de la zone × 1,5, l'écart pris sur la plus basse (zone 3 : Rare 2 → 3 %,
		-- Commun 33 → 32 %) ; zone à une seule rareté (zone 1) : rien ne change. Secret compris (zone 6), comme les rayons
		-- (validé par Cantin, 22/11).
		BestZone = { ZoneStep = 0, TopBoost = 1.5 },
		-- 60 min : un colis de la zone de référence + 1 (au plus la dernière zone de Config/Zones), tiré seulement parmi
		-- les 3 meilleures raretés de cette zone, sans Secret, à 60 / 30 / 10 % de la plus basse à la plus haute (zone 6 :
		-- Épique 60, Légendaire 30, Mythique 10). Validé par Cantin (22/11) : une zone à 2 raretés garde le rapport 60/30 (zone 2 :
		-- Commun 67, Peu commun 33). Divin exclu comme le Secret (22/12) : le gros lot de la zone 12 sortirait à 10 %.
		NextZone = { ZoneStep = 1, TopCount = 3, TopWeights = { 60, 30, 10 }, Exclude = { "Secret", "Divine" } },
		-- L-738 (Clément, 10/12, Features.DailyJ2J7) : J2, « une boîte de zone 3 » : un colis de la zone 3, quelle que soit la
		-- zone de référence du joueur, aux chances des rayons de la zone 3 (Rarities.ZoneOdds[3]), comme la règle Zone.
		Zone3 = { ZoneStep = 0, Zone = 3 },
		-- L-738 : J7, « une boîte légendaire qui donne un item légendaire de n'importe quelle zone » : toujours un Légendaire ;
		-- zone tirée au hasard, chaque zone à chance égale, parmi celles qui ont au moins un Légendaire tirable au catalogue
		-- (Items.ByZone, lu au moment du tirage) ; objet par Items.Pick dans cette zone (DrawWeight), comme les rayons.
		LegendaryAnyZone = { ZoneStep = 0, Rarity = "Legendary", AnyZone = true },
		-- Cantin 12/12 (page de Clément, L-760 ; paliers de 45 et 60 min) : un colis de la zone de référence du joueur, toujours de cette rareté
		-- (100 %). Rareté absente de cette zone : RewardService prend la première zone où elle est tirable (ZoneBoxOdds.RarityZone), jamais une rareté plus basse.
		RareBestZone = { ZoneStep = 0, Rarity = "Rare" },
		EpicBestZone = { ZoneStep = 0, Rarity = "Epic" },
	} :: { [string]: ZoneBoxRule },

	-- a440 (lot 6 du check-up a417, R13 ; décision C1 de Cantin, 24/11) : avec Features.ZoneBoxEverywhere, l'ancien type
	-- d'un colis (Standard, Premium, Luxe) devient le colis de zone de cette règle (ZoneBox plus haut) : cadeaux du jour J2
	-- et J4 (Daily), codes « Item » (CodeService), colis du camion (Config/TruckEvent.Boxes, zone de référence = celle du
	-- camion). L'échelle du fourgon (Config/ArmoredVan.Rewards, Cantin 23/11 : « Box », « Big Box », « Top 3 Box » pour
	-- « Luxe pour le top 3 »), gardée par Cantin le 25/11 : Standard = les chances des rayons, Premium = la règle de
	-- 15 min, Luxe = celle de 60 min.
	TierZoneBox = {
		Standard = "Zone",
		Premium = "BestZone",
		Luxe = "NextZone",
	} :: { [string]: string },

	-- V0 3.3 : « X min de revenus » rapporte au moins 50 $ par minute (J1 : 250 $ au moins).
	MinCashPerMinute = 50,

	-- 3.3 : remise à zéro à minuit UTC. Longueur d'un jour UTC, en secondes (os.time() // DayLength =
	-- numéro du jour UTC).
	DayLength = 86400,

	-- Jours de recul du calendrier par jour manqué. 0 (Cantin, 25/12) : on reprend où on en était ; avant, 1 (doc 3.3). Après J7,
	-- un nouveau cycle repart à J1.
	BackPerMissedDay = 0,

	-- Coffre hebdomadaire (3.3 ; agent a166, MAJ 1), coupé par Features.WeeklyChest. Semaine = du lundi
	-- 00:00 UTC au dimanche (V0 : UTC, comme le calendrier) ; son numéro = (jour UTC + MondayOffset) // 7.
	Weekly = {
		DaysNeeded = 5, -- 3.3 : 5 jours de connexion différents entre lundi et dimanche
		MondayOffset = 3, -- le jour UTC 0 (1/1/1970) était un jeudi : jour + 3 tombe sur un multiple de 7 le lundi
		-- 3.3 : « 1 colis Luxe » ; depuis le 14/11 (Cantin, vague 43) un objet tiré comme un colis Luxe
		-- (UnboxService.GiveItem). Vague 80 (a267) : plus de colis Luxe sur les rayons (vague 76) : un colis Épique
		-- de rayon, ouvert dans la meilleure zone du joueur (zone 4 au moins, la première qui a des Épiques).
		-- Vague 81 (a268) : plancher à Épique (3.3 « Épique ») : Épique ou mieux, jamais un Rare.
		Reward = { Kind = "Box", BoxRarity = "Epic" } :: Reward, -- V0 proposé (Cantin, 20/11) : un objet Épique ou mieux (poids du colis Épique au-dessus du plancher) ; avant : colis Luxe, zone 2 au moins
		-- 3.3 : « l'aura ou le trail exclusif de la semaine ». [date du lundi en UTC, « AAAA-MM-JJ »] = Id de
		-- Config/Cosmetics (aura ou trail). Vide en V0 : seulement l'objet tant que Clément n'a rien livré.
		Exclusives = {} :: { [string]: string },
		-- Studio seulement : workspace:SetAttribute(TestAttribute, true) allume le coffre (Features.WeeklyChest
		-- à false) ; RewardTest « weekly <joueur> <jours> » pose les jours comptés de la semaine.
		TestAttribute = "WeeklyChestTest",
	},

	-- V0 : cadence (s) du compte du temps de jeu et de la remise à zéro de minuit (serveur).
	Tick = 1,

	-- a286 (Clément, L-224 point 3 : « récompense quotidienne seulement après le tuto ») : tant que le tuto du joueur
	-- n'est pas fini (profil Tutorial.Done, TutorialService), ClaimDaily est refusé (Messages.TutorialFirst) et le
	-- client montre le jour bloqué (attribut DailyLocked). Le temps de jeu et le coffre ne changent pas.
	DailyAfterTutorial = true,

	-- Attributs du Player, écrits par RewardService seulement, lus par RewardsController :
	Attributes = {
		Day = "RewardDay", -- jour du calendrier d'aujourd'hui (1 à 7)
		DailyClaimed = "RewardDailyClaimed", -- true : le jour d'aujourd'hui est réclamé
		DayEndsAt = "RewardDayEndsAt", -- heure serveur (GetServerTimeNow) du prochain minuit UTC
		PlayStart = "RewardPlayStart", -- heure serveur où le temps de jeu du jour vaudrait 0 (jeu = maintenant − PlayStart)
		PlayClaimed = "RewardPlayClaimed", -- paliers réclamés aujourd'hui, en minutes : « 5,15 » (vide : aucun)
		-- Coffre hebdomadaire (a166) : absents (nil) quand le coffre est coupé.
		WeeklyDays = "RewardWeeklyDays", -- jours de connexion comptés cette semaine (0 à 7)
		WeeklyClaimed = "RewardWeeklyClaimed", -- true : le coffre de cette semaine est réclamé
		WeekEndsAt = "RewardWeekEndsAt", -- heure serveur (GetServerTimeNow) du prochain lundi 00:00 UTC
		-- a286 (L-224 point 3, DailyAfterTutorial) : true tant que le tuto n'est pas fini (récompense du jour bloquée).
		DailyLocked = "RewardDailyLocked",
		-- L-549 (Features.RewardsRealGain / RewardsRealGainDev) : préfixe, suivi du numéro d'un jour d'argent de Daily
		-- (RewardDayCash1, 3, 6) : la somme que ClaimDaily verserait maintenant pour ce jour (RewardService.cashAmount, le
		-- calcul du versement), remise à jour à chaque compte (Tick). Absents (nil) quand l'interrupteur est coupé.
		DayCash = "RewardDayCash",
		-- Cantin 12/12 : zone de référence du joueur (colis offerts, RewardService.referenceZone), pour le texte des cases de 45 et
		-- 60 min (« Rare box · Zone 2 »). Remise à jour à chaque compte (Tick).
		RefZone = "RewardRefZone",
	},

	-- a598 (Cantin, 02/12 ; Features.GiftPreview / GiftPreviewDev) : aperçu du cadeau du jour, une fois par profil, par un
	-- message Notify (UI_Toast ; pendant le tuto, un message à la fois sous la bulle), l'écran UI_Rewards restant fermé.
	-- Montré quand le premier objet est exposé (un présentoir occupé dans le profil) et que le tuto a passé son étape
	-- DisplayItem (attribut TutorialStep hors de 1 à 5), au plus tôt Delay s après l'exposition, au plus tard MaxWait s
	-- après (tuto bloqué sur l'étape). Le cadeau nommé : celui du prochain jour à réclamer POUR CE JOUEUR (même règle que
	-- ClaimDaily : jours pris, jours manqués, J7 fini → J1, calendrier v2 compris), écrit avec les textes de Texts plus bas.
	Preview = {
		Delay = 2, -- V0 : s après l'exposition (le « +$ » et l'indice du tuto passent d'abord)
		MaxWait = 45, -- V0 : s ; tuto encore sur l'étape DisplayItem après ce temps : le message part quand même
		-- V0 : « tomorrow » seulement s'il reste au moins ce nombre d'heures avant minuit UTC (l'heure où le jour suivant se
		-- réclame) ; moins : « in 3h » / « in 40 min » (le joueur peut encore être le même jour chez lui).
		TomorrowMinHours = 6,
		-- V0 proposés (2026-12-02), en anglais (L-036), au plus 65 signes environ ; %s = le cadeau (« $250 cash »,
		-- « Epic+ item », « ×2 Cash for 15 min », « Sledgehammer »…) :
		Messages = {
			Now = "Your daily gift is ready in Rewards: %s!", -- pas réclamé aujourd'hui, réclamable maintenant
			AfterTutorial = "Finish the tutorial to claim your daily gift: %s!", -- pas réclamé, tuto pas fini (DailyAfterTutorial)
			Tomorrow = "Come back tomorrow for your next gift: %s!", -- déjà réclamé aujourd'hui, minuit UTC dans TomorrowMinHours h ou plus
			Soon = "Your next daily gift comes in %s: %s!", -- déjà réclamé aujourd'hui, minuit UTC plus proche : %s = « 3h », puis le cadeau
		},
		-- Cantin 22/12 (L-977 point 4 : « Tomorrow: Zone 3 item! » ; Features.TomorrowGift) : une fois par profil (TomorrowTold),
		-- TomorrowDelay s après que le J1 est réclamable (tuto fini). Le J2 ne vient que si le J1 est pris : pas encore pris, le
		-- message commence par Claim. TomorrowSoon : minuit UTC à moins de TomorrowMinHours h. V0 sauf « Tomorrow: … ».
		TomorrowDelay = 1,
		TomorrowGift = "Tomorrow: %s!",
		TomorrowSoon = "In %s: %s!",
		Claim = "Claim your daily gift! ",
		ZoneItem = "Zone %d item", -- cadeau d'une zone fixe (ZoneBox à Zone), %d = la zone
		FreeCash = "free cash", -- notification du lendemain : un jour d'argent, sans montant (il dépend du revenu du moment)
		Hours = "%dh", -- Soon : heures entières, arrondies au-dessus
		Minutes = "%d min", -- Soon : moins d'une heure
	},

	-- Clément (11/12, validé par Cantin ; Features.GroupJoinGift / GroupJoinGiftDev) : cadeau unique pour avoir rejoint le
	-- groupe du studio (GroupGiftService). Valeurs V0 proposées (2026-12-11), absentes du doc.
	GroupGift = {
		Reward = { Kind = "ZoneBox", Rule = "BestZone" } :: Reward, -- demande : un colis de la meilleure zone (comme le palier de 15 min)
		FirstDelay = 20, -- V0 : s après le chargement du profil avant la 1re vérification (écran de chargement passé)
		RecheckSeconds = 120, -- V0 : s entre deux vérifications (un joueur qui rejoint le groupe en jeu reçoit le cadeau sans se reconnecter)
		ReadTries = 3, -- V0 : essais de GetGroupsAsync par vérification ; tous ratés : rien de décidé, essai suivant à RecheckSeconds
		RetrySeconds = 2, -- V0 : s entre deux essais
		-- V0 proposés (2026-12-11), en anglais (L-036) :
		Messages = {
			Invite = "Like the game and join the group for a free gift!", -- pas membre : une fois par session
			Thanks = "Thanks for joining the group: here's your free gift!", -- cadeau donné
		},
		-- Studio seulement : workspace:SetAttribute(TestAttribute, "member <joueur>" | "nonmember <joueur>" | "reset <joueur>")
		-- fait comme si le joueur était membre ou pas (sans lire le groupe) et vérifie tout de suite ; reset remet GroupGift à
		-- false et oublie le message de la session.
		TestAttribute = "GroupGiftTest",
		-- Cantin (12/12, Features.GroupGiftClaim / GroupGiftClaimDev, avec GroupJoinGift allumé) : le cadeau se prend par
		-- CLAIM (page GiftPage de UI_Rewards, remote ClaimGroupGift), groupe seulement (un like ne se vérifie pas), une fois
		-- par profil (champ GroupGift ; l'ancien don automatique déjà reçu compte comme pris). Le cadeau : ×Factor de chance
		-- personnelle pendant Seconds s de jeu (en ligne seulement : le reste est gardé dans le profil, GroupGiftLuckLeft),
		-- multiplié avec toutes les autres chances des ouvertures (Shared/OpenLuck, part Gift), pour ce joueur seul. Reward
		-- ci-dessus n'est alors plus donné. Textes V0 (12/12), en anglais (L-036).
		Claim = {
			Factor = 2, -- Cantin 12/12 : ×2 de chance
			Seconds = 30 * 60, -- Cantin 12/12 : 30 minutes de jeu
			GroupName = "RoundStone Studio", -- V0 : GroupName de la carte du groupe tant que Roblox n'a pas répondu (GetGroupInfoAsync)
			RewardText = "×2 LUCK · 30 MIN", -- GiftPage.RewardLabel (V0 de Cantin)
			-- Attributs du Player écrits par GroupGiftService seul (la chance elle-même : OpenLuck.GiftAttribute et
			-- OpenLuck.GiftEndsAtAttribute, « GiftLuck » et « GiftLuckEndsAt », heure serveur de fin) :
			ClaimedAttribute = "GroupGiftClaimed", -- true : cadeau pris (ou ancien don automatique reçu)
			MemberAttribute = "GroupGiftMember", -- true / false : dernière lecture du groupe par le serveur ; absent : pas encore lu
			ClaimFxSeconds = 1.5, -- GiftPage.ClaimFx (facultatif) visible ce temps après la réclamation
			Hints = { -- GiftPage.ClaimHint
				Join = "Join the group to claim your gift!",
				Ready = "Ready! Tap CLAIM.",
				Active = "×2 LUCK active: %s", -- %s = temps de jeu restant (« 29:59 »)
				Done = "Gift claimed. Thanks for joining!",
			},
			FallbackText = "FREE GIFT: ×2 LUCK · 30 MIN", -- repli du code quand GiftPage est absente (bouton gris dans UI_Rewards)
			FallbackJoinText = "JOIN THE GROUP FOR ×2 LUCK", -- repli, pas encore membre
			Messages = {
				Claimed = "×2 Luck for 30 min: thanks for joining the group!",
				NotMember = "Join the group first to claim your gift.",
				Already = "You already claimed your group gift.",
				TutorialFirst = "Finish the tutorial to claim your group gift!",
				Unreadable = "Couldn't check the group right now. Try again in a moment.",
				Unavailable = "The group gift isn't available right now.",
			},
		},
		-- L-884 (Clément 13/12 ; Features.FreeGiftSteps / FreeGiftStepsDev, lu par RewardsController) : étapes LIKE et
		-- FAVORITE de la page Free Gift, côté client seulement (rien n'en dépend sur le serveur).
		Steps = {
			CheckSeconds = 2.5, -- Clément : « CHECKING... » environ 2,5 s après « I LIKED IT », puis l'étape est faite
			CheckingText = "CHECKING...", -- LikePopup.Checking.CheckingLabel (écrit par le code), en anglais (L-036)
			SpinDegreesPerSecond = 360, -- V0 : vitesse du logo de chargement (LikePopup.Checking.Spinner)
			FavoriteWaitSeconds = 30, -- V0 : fenêtre de favori de Roblox sans réponse après ce temps : on peut la rouvrir
		},
		-- Clément 14/12 (« Apres 10 min de jeu montrer la fentre free gift » ; Features.FreeGiftAutoOpen / FreeGiftAutoOpenDev,
		-- Shared/FreeGiftAutoOpen, RewardsController) : secondes de jeu dans la séance avant que la page Free Gift s'ouvre seule.
		AutoOpenSeconds = 10 * 60,
	},
	-- L-860 (Clément 13/12, accepté par Cantin le 14/12 ; Features.GroupGiftItem / GroupGiftItemDev) : le CLAIM du cadeau du
	-- groupe donne cet objet de Config/Items (Golden Reindeer, Rare, zone 3), comme l'objet fixe du temps de jeu (Kind « Item »,
	-- L-788 : sans mutation ni poids tirés ; inventaire plein, rien de noté), au lieu du ×2 LUCK de GroupGift.Claim. Allumé, ses
	-- textes (V0, en anglais, L-036) remplacent ceux de GroupGift.Claim du même nom ; le message du don est celui de tout objet
	-- offert (Messages.Item : « Rare Item: Golden Reindeer »).
	GroupGiftItem = {
		ItemId = "Z3_RenneDore",
		RewardText = "GOLDEN REINDEER", -- GiftPage.RewardLabel
		Thanks = "Thanks for joining the group!", -- Cantin 14/12 : remerciement, juste après « Rare Item: Golden Reindeer »
		FallbackText = "FREE GIFT: GOLDEN REINDEER", -- repli gris du code (GiftPage absente)
		FallbackJoinText = "JOIN THE GROUP FOR A GOLDEN REINDEER", -- repli, pas encore membre
	},
	GroupGiftItemOn = GROUP_GIFT_ITEM, -- L-860 : objet donné au CLAIM dans ce jeu (lu par GroupGiftService)

	-- Studio seulement (RewardService) : workspace:SetAttribute(TestAttribute, …), barre de commande serveur :
	--   « days <n> »               avance l'horloge des récompenses de n jours (tout le serveur) ;
	--   « play <joueur> <secondes> » ajoute ce temps de jeu à la journée du joueur ;
	--   « reset <joueur> »         remet ses récompenses à zéro (calendrier, temps de jeu, coffre) ;
	--   « weekly <joueur> <jours> » pose les jours comptés de sa semaine (coffre allumé seulement).
	TestAttribute = "RewardTest",

	-- Messages au joueur (Notify), en anglais (L-036). V0 proposés, absents du doc.
	Messages = {
		Cash = "+%s cash!", -- %s = la somme (Format.money)
		CashSpeed = "+%s cash, +%s speed!", -- L-904 (Features.RewardCashSpeed), V0 : la somme (Format.money), puis la Vitesse (Format.short)
		Item = "%s Item: %s", -- vague 43 : %s = la rareté (« Rare »), puis le nom de l'objet, mutation comprise
		ItemsFull = "Your inventory is full: display or sell an item first.", -- vague 43 ; a412 : même phrase que InventoryService (moins de 65 signes)
		Boost = "×2 Cash for %d min!",
		Tool = "New weapon: %s!", -- L-577, V0 : %s = le nom de l'arme (Config/Tools DisplayName)
		ToolOwned = "You already have the %s: +%s cash!", -- L-577, V0 : nom de l'arme, somme (Format.money)
		AlreadyClaimed = "Already claimed today. Come back tomorrow!",
		NotYet = "Keep playing to unlock this gift.",
		TutorialFirst = "Finish the tutorial to claim your daily reward!", -- a286 : V0 du 2026-11-21 (L-224 point 3)
		Unavailable = "This gift can't be given right now. Try again later.",
		OGTitle = "New title: OG! Equip it in Inventory > Titles.", -- Features.DailyJ2OGTitle (11/12), V0 : J2 donne le titre OG
		-- Coffre hebdomadaire (a166), V0 :
		WeeklyNotYet = "Play on %d different days this week to open the chest.", -- %d = Weekly.DaysNeeded
		WeeklyAlreadyClaimed = "Weekly chest already opened. Come back on Monday!",
		WeeklyExclusive = "Weekly exclusive: %s!", -- %s = le nom de l'aura ou du trail (Config/Cosmetics)
	},

	-- a303 (21/11, demande de Cantin : dire ce qu'on gagne à chaque palier) : texte du gain de chaque ligne de palier
	-- de UI_Rewards (PlaytimePage), en anglais (L-036), écrit par RewardsController d'après Playtime ci-dessus, dans
	-- RewardDesc (élément facultatif de Clément), sinon dans RewardName (Row). V0 proposés (2026-11-21), absents du doc.
	Texts = {
		Row = "%d min: %s", -- RewardName sans RewardDesc : %d = minutes du palier, %s = le gain
		Cash = "%s cash", -- %s = la somme (Format.money) : revenu répliqué (attribut Income du Player) × minutes, au moins MinCashPerMinute
		CashMinutes = "%d min of cash", -- revenu pas encore connu du client (attribut Income absent)
		Boost = "×2 Cash for %d min", -- %d = minutes du boost
		-- Box : l'objet d'un colis d'un type (Tier), donné tout de suite (UnboxService.GiveItem). Plus aucun palier de temps
		-- de jeu n'en donne depuis a309 (22/11 : « Item up to Epic / Mythic » abandonnés) ; un type absent : BoxDefault.
		Box = {} :: { [string]: string },
		-- a309 : colis de zone (Kind = "ZoneBox"), [Rule] = texte ; validé par Cantin, 22/11. Une règle absente : BoxDefault.
		ZoneBox = {
			BestZone = "Box from your best zone",
			NextZone = "Rare box from the next zone",
			-- L-738, V0 proposés (2026-12-10) : aperçu du cadeau (Preview) et lignes de palier.
			Zone3 = "Box from zone 3",
			LegendaryAnyZone = "Legendary item from any zone",
			-- Cantin 12/12 : sans zone connue du client (attribut RefZone absent), ces deux textes ; sinon ZoneBoxIn.
			RareBestZone = "Rare box",
			EpicBestZone = "Epic box",
		} :: { [string]: string },
		-- Cantin 12/12, V0 de format : case d'une règle à rareté fixe (RareBestZone, EpicBestZone) : %s = le texte de la règle, %d = la
		-- zone réelle du tirage pour ce joueur (ZoneBoxOdds.RarityZone) : « Rare box · Zone 2 ».
		ZoneBoxIn = "%s · Zone %d",
		-- L-738 (Features.DailyJ2J7), V0 proposés (2026-12-10) : DayN.RewardName de UI_Rewards (DailyPage) d'un jour de colis
		-- de zone, [Rule] = texte court, écrit toujours (RewardsRealGain allumé ou non), comme le nom de l'arme d'un jour
		-- d'arme. Une règle absente : le texte de Clément.
		DayZoneBox = {
			Zone3 = "Zone 3 Box",
			LegendaryAnyZone = "Legendary Box",
		} :: { [string]: string },
		Item = "%s\n%s/s", -- L-788 : objet fixe (Kind « Item ») : nom, puis son revenu (Format.short) : « Flying Saucer\n156M/s »
		-- L-904 (maquettes Daily v22 et Temps de jeu v23 de Clément), en anglais (L-036) :
		CashCard = "%d min cash", -- Features.RewardCashSpeed : RewardName (Daily) ou RewardDesc (Playtime) d'une case d'argent
		SpeedCard = "+%d min speed", -- Features.RewardCashSpeed : RewardSpeed d'une case d'argent (mêmes minutes que l'argent)
		ItemLine = "%s (%s/s)", -- Features.DailyDragonEgg : objet dans l'aperçu du cadeau (Notify, une ligne) : « Dragon Egg (4.2B/s) »
		ItemValue = "%s/s", -- Features.DailyDragonEgg / RewardsCardsV23 : RewardValue d'un objet (Format.money du revenu) : « $4.3B/s »
		ReadyCard = "READY!", -- Features.RewardsCardsV23 : RewardName de la case du temps de jeu prête
		-- Cantin 16/12 (Features.RewardsReadyLabel), V0 de format : titre d'une case du temps de jeu dont l'écran ne donne qu'un texte
		-- « prête » (Preview_3 de l'écran v16 : « READY! ») ; %d = minutes du palier : « 15 MIN », comme les autres cases de Clément.
		CardLabel = "%d MIN",
		-- L-792 point 5 (Features.PlaytimePolish) : PlaytimePage.Progress.NextLabel.
		NextGift = "NEXT GIFT IN %s", -- %s = « m:ss » (temps jusqu'à la prochaine case)
		GiftReady = "GIFT READY!", -- une case est prête
		AllUnlocked = "ALL GIFTS UNLOCKED!", -- les cases sont toutes atteintes
		BoxFloor = "%s+ item",-- BoxRarity ou MinRarity : %s = la rareté plancher (Rarities DisplayName), « Epic+ item »
		BoxDefault = "Random item",
		Tool = "%s", -- L-577 : arme offerte (Kind « Tool ») : %s = son nom (Config/Tools DisplayName), « Sledgehammer »
		-- L-549 (Features.RewardsRealGain / RewardsRealGainDev), V0 proposés (2026-11-29) : DailyPage de UI_Rewards. Un jour
		-- d'argent écrit sa somme (Format.money, « $12.4K ») ; un jour de boîte garde le texte de Clément.
		DayBoost = "×2 Cash %dm",
		DayTool = "%s", -- L-577 : DayN.RewardName d'un jour d'arme : %s = son nom (« Sledgehammer ») -- DayN.RewardName d'un jour de boost : %d = minutes du boost (texte de L-549)
		Streak = "Day 7 in %d days!", -- StreakLine : %d = 7 − jours déjà pris dans ce cycle (texte de L-549)
		StreakOne = "Day 7 in 1 day!", -- StreakLine quand il ne reste qu'un jour (V0 : singulier)
		-- Icône facultative : ImageLabel RewardIcon du Template, image prise dans le Decal de ce nom sous
		-- ReplicatedStorage/Assets (Texture non vide). Montrée seulement si les deux existent, sinon RewardIcon caché.
		Icons = {
			Cash = "UI_Icon_Reward_Cash",
			Box = "UI_Icon_Reward_Box",
			ZoneBox = "UI_Icon_Reward_Box", -- a309 : même icône que Box (validé par Cantin, 22/11)
			Boost = "UI_Icon_Reward_Boost",
		} :: { [string]: string },
	},
}

-- L-577 : calendrier v2 allumé dans ce jeu : Daily = DailyV2 (même longueur, 7 jours), avant le gel.
if REWARDS_V2 then
	Rewards.Daily = Rewards.DailyV2
end
-- L-732 : sept paliers de temps de jeu (Rewards.Playtime = PlaytimeV2), avant le gel.
if PLAYTIME_7 then
	Rewards.Playtime = Rewards.PlaytimeV2
end
-- L-788 : la case de 1 h donne l'objet fixe (copie : PlaytimeV2 et l'ancien Playtime restent tels quels).
if PLAYTIME_FIXED_ITEM then
	local tiers: { PlaytimeTier } = {}
	for _, tier in Rewards.Playtime do
		if tier.Minutes == Rewards.PlaytimeFixedItem.Minutes then
			table.insert(tiers, { Minutes = tier.Minutes, Reward = ({ Kind = "Item", ItemId = Rewards.PlaytimeFixedItem.ItemId } :: any) })
		else
			table.insert(tiers, tier)
		end
	end
	Rewards.Playtime = tiers
end
-- L-860 : textes de la page du cadeau du groupe pour l'objet (les autres textes de GroupGift.Claim restent).
if GROUP_GIFT_ITEM then
	local claim = Rewards.GroupGift.Claim
	claim.RewardText = Rewards.GroupGiftItem.RewardText
	claim.FallbackText = Rewards.GroupGiftItem.FallbackText
	claim.FallbackJoinText = Rewards.GroupGiftItem.FallbackJoinText
end
-- L-792 point 3 : « Zone box » (la phrase d'avant ne tient pas dans la case de 15 min).
if PLAYTIME_POLISH then
	Rewards.Texts.ZoneBox.BestZone = "Zone box"
end
-- L-738 : J2 et J7 de Clément par-dessus le calendrier en service (copie : DailyV2 et l'ancien Daily restent tels quels).
if DAILY_J2J7 then
	local daily = table.clone(Rewards.Daily)
	for day, reward in Rewards.DailyJ2J7 do
		daily[day] = reward
	end
	Rewards.Daily = daily
end
-- L-904 : Dragon Egg au 7e jour, par-dessus tout le reste (copie : les autres tables restent telles quelles).
if DAILY_DRAGON_EGG then
	local daily = table.clone(Rewards.Daily)
	daily[Rewards.DailyDragonEgg.Day] = ({ Kind = "Item", ItemId = Rewards.DailyDragonEgg.ItemId } :: any)
	Rewards.Daily = daily
end
-- L-1063 : Ninja Sushi au 2e jour, de la même façon.
if DAILY_DAY2_ITEM then
	local daily = table.clone(Rewards.Daily)
	daily[Rewards.DailyDay2Item.Day] = ({ Kind = "Item", ItemId = Rewards.DailyDay2Item.ItemId } :: any)
	Rewards.Daily = daily
end

export type Rewards = typeof(Rewards)

return DeepFreeze(Rewards)
