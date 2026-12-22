-- Banc ancienprofil : les vieux profils, écrits à la main d'après les TEMPLATE de l'historique git (aucune vraie donnée).
--   v1       06/11, commit 8d31a317 : premier format (Version 1, colis sur les établis, reçus en `true`, 6 anciennes auras)
--   nov24    24/11, commit 1328df8a : v8, catalogue 2, ni Economy ni PendingGrants (celui de l'essai du 29/11, attendu.md)
--   prod2012 20/12, commit 47120c77 : la version en PROD, table 2 avec poids et catalogue 3 déjà passés
Anciens = {}

function Anciens.v1()
	return {
		Version = 1,
		Cash = 9900000, -- = prix de la FireAxe, table 1
		Stats = { Speed = 100000000, Strength = 500 }, -- = panneau de la zone 5, table 1
		Upgrades = { Treadmill = 12, Bench = 3, DisplaySlots = 3, UnboxBenches = 1 },
		Tools = { Owned = { "Fists", "Wrench", "Crowbar" }, Equipped = "Crowbar" },
		Cosmetics = { Auras = { "Spark", "Flame" }, Trails = {}, EquippedAura = "Flame" },
		Items = {
			["V1-1"] = { Id = "Z1_HotDogEnOr", Source = "NPC", At = 1794000001 }, -- retiré en v2 (→ Canette de soda), renommé en v3
			["V1-2"] = { Id = "Z4_Montre", Source = "PvP", At = 1794000002 }, -- renommé en v2 (→ Montre en or), puis en v3
			["V1-3"] = { Id = "Z6_LiasseDeBillets", Source = "NPC", At = 1794000003 }, -- retiré en v2 (→ Lingot d'or), puis en v3
			["V1-4"] = { Id = "Z1_CanetteDeSoda", Source = "NPC", At = 1794000004 },
			["V1-5"] = { Id = "Z9_ObjetInconnu", Source = "NPC", At = 1794000005 }, -- absent de tous les catalogues
		},
		Display = { ["1"] = "V1-2", ["3"] = "V1-4" },
		Vault = { ["1"] = "V1-3" },
		Boxes = { -- par numéro d'établi
			["1"] = { Tier = "Standard", Zone = 5, ItemId = "Z5_Vase", Rarity = "Rare", ReadyAt = 1794000100 },
			["2"] = { Tier = "Luxe", Zone = 1, ItemId = "Z1_CanetteDeSoda", Rarity = "Common", ReadyAt = 1794000200 },
		},
		Tutorial = { Step = 9, Done = true },
		Lifetime = { Heists = 12, Steals = 2, Defenses = 1, PlaySeconds = 3600 },
		Purchases = { ["RECU-V1"] = true },
	}
end

function Anciens.nov24()
	return {
		Version = 8,
		Cash = 9900000,
		Stats = { Speed = 100000000, Strength = 0 },
		Upgrades = { Treadmill = 12, Bench = 0, DisplaySlots = 4, UnboxBenches = 0 },
		Tools = { Owned = { "Fists", "Wrench", "Crowbar", "Hammer", "Sledgehammer", "FireAxe" }, Equipped = "FireAxe" },
		Cosmetics = { Auras = { "Shine", "Fire", "Storm", "Poison" }, Trails = {}, EquippedAura = "Poison" },
		Items = {
			["N-1"] = { Id = "Z1_CanetteDeSoda", Source = "NPC", At = 1795300001, Zone = 1, Weight = 3 },
			["N-2"] = { Id = "Z4_Bague", Source = "NPC", At = 1795400002, Zone = 4, Weight = 8 },
			["N-3"] = { Id = "Z4_LunettesDeStar", Source = "NPC", At = 1795400003, Zone = 4, Weight = 15 },
			["N-4"] = { Id = "Z3_PcGamer", Source = "PvP", At = 1795450004, Zone = 3, Weight = 22 },
			["N-5"] = { Id = "Z6_TroneEnOr", Source = "NPC", At = 1795500005, Zone = 6, Weight = 40 },
			["N-6"] = { Id = "Z6_TroneEnOr", Source = "PvP", At = 1795550006, Zone = 6, Weight = 12 },
			["N-7"] = { Id = "Z6_CleDuCoffreUltime", Source = "NPC", At = 1795600007, Zone = 6, Weight = 60 },
			["N-8"] = { Id = "Secret_ChatPorteBonheurDore", Source = "NPC", At = 1795650008, Zone = 6, Weight = 5 },
		},
		Display = { ["1"] = "N-7" },
		Vault = { ["1"] = "N-8" },
		Boxes = {},
		Tutorial = { Step = 13, Done = true, Gifts = { Tool = true, Aura = true } },
		Lifetime = { Heists = 85, Steals = 6, Defenses = 2, PlaySeconds = 72000, BestIncome = 12000 },
		Purchases = { ["RECU-A1"] = 1795200101, ["RECU-A2"] = 1795300102, ["RECU-A3"] = 1795400103 },
		Monetization = { Passes = { DoubleCash = true, DoubleSpeed = true }, StarterPack = true, OpenNowCredit = 30 },
		Boosts = { Cash = 0 },
		Index = {
			Z1_PotDeNouilles = 1795200000,
			Z1_CanetteDeSoda = 1795300001,
			Z4_Bague = 1795400002,
			Z4_LunettesDeStar = 1795400003,
			Z3_PcGamer = 1795450004,
			Z6_TroneEnOr = 1795500005,
			Z6_CleDuCoffreUltime = 1795600007,
			Secret_ChatPorteBonheurDore = 1795650008,
		},
		Offline = { LastSeenAt = 0, Income = 0, Pending = 3100 }, -- 3 100 = prix du Crowbar, table 1
		Rewards = {
			Daily = { Streak = 3, LastDay = 20784 },
			Playtime = { Day = 0, Seconds = 0, Claimed = {} },
			Weekly = { Week = 0, Days = 0, LastDay = 0, ClaimedWeek = 0 },
		},
		Rebirths = 0,
		Diamonds = 25,
		IndexMutations = {},
		ShopLayout = 1,
		WeeklyBoard = { Week = 0, BestIncome = 0, StealsAt = 0, Rewarded = {}, Pending = {} },
		ItemCatalog = 2,
		SkillTree = { Walls = 2, BoxLuck = 1 },
	}
end

-- Presque tous les champs qu'un profil de la PROD peut porter le 20/12 (Types/Profile de 47120c77).
function Anciens.prod2012()
	return {
		Version = 8,
		Cash = 123456789012,
		Stats = { Speed = 19000000000, Strength = 40 },
		Upgrades = { Treadmill = 14, Bench = 0, DisplaySlots = 7, UnboxBenches = 0 }, -- étage acheté et 2 places (31, 32)
		Tools = { Owned = { "Fists", "Plunger", "FryingPan", "Wrench", "Hammer" }, Equipped = "Hammer" },
		Cosmetics = { Auras = { "Shine", "Tornado" }, Trails = { "Dust", "Comet" }, EquippedAura = "Tornado", EquippedTrail = "Comet" },
		Items = {
			["P-1"] = { Id = "Z1_ChocolatDeDubai", Source = "NPC", At = 1797000001, Zone = 1, Weight = 7 },
			["P-2"] = { Id = "Z6_CerveauDore", Source = "NPC", At = 1797000002, Zone = 6, Weight = 1200, Mutation = { Size = "Colossal" } },
			["P-3"] = { Id = "Secret_ToilettesEnOr", Source = "PvP", At = 1797000003, Zone = 6, Weight = 33 },
			["P-4"] = { Id = "Exclusive_GoldenGramophone", Source = "NPC", At = 1797000004, Weight = 12 },
			["P-5"] = { Id = "Exclusive_GoldenRocket", Source = "NPC", At = 1797000005, Weight = 18 }, -- sorti de la caisse le 22/12
			["P-6"] = { Id = "Z4_LunettesDeStar", Source = "NPC", At = 1797000006, Zone = 4, Weight = 9 }, -- dans les deux catalogues
			["P-7"] = { Id = "Z3_ProjecteurGalaxie", Source = "NPC", At = 1797000007, Zone = 3, Weight = 11 },
		},
		Display = { ["1"] = "P-1", ["8"] = "P-7", ["21"] = "P-4", ["31"] = "P-2" },
		Vault = { ["1"] = "P-3" },
		Reserve = { "P-5", "P-6" },
		Boxes = {},
		Tutorial = { Step = 13, Done = true, Gifts = { Tool = true } },
		Lifetime = { Heists = 60, Steals = 4, Defenses = 3, PlaySeconds = 40000, BestIncome = 9000000000000000 },
		Purchases = { ["RECU-P1"] = 1797100001, ["RECU-P2"] = 1797100002 },
		PendingGrants = {},
		HeldReceipts = { ["RECU-H1"] = { ProductId = 3744012345, Key = "Crate", Code = "ABCD", First = 1797100003, Last = 1797100003, Seen = 1 } },
		Monetization = {
			Passes = { DoubleCash = true, ExtraStands = true, CashTier4 = true },
			StarterPack = true,
			OpenNowCredit = 0,
			GiftedPasses = { VIP = true },
			GiftDone = { ["CADEAU-1"] = 1797100004 },
		},
		Boosts = { Cash = 1800, PersonalLuckEndsAt = 1798003600, CashX2Until = 1798003600, SpeedX2Until = 1798003600 },
		Index = {
			Z1_ChocolatDeDubai = 1797000001,
			Z6_CerveauDore = 1797000002,
			Secret_ToilettesEnOr = 1797000003,
			Exclusive_GoldenGramophone = 1797000004,
			Exclusive_GoldenRocket = 1797000005,
			Z4_LunettesDeStar = 1797000006,
			Z3_ProjecteurGalaxie = 1797000007,
		},
		IndexMutations = { Z6_CerveauDore = { Gold = 1797000002 } },
		IndexRewards = { ["1"] = 1797000100 },
		IndexGifts = { ["1"] = 1797000101 },
		Offline = { LastSeenAt = 0, Income = 0, Pending = 777000 },
		Rewards = {
			Daily = { Streak = 3, LastDay = 20809 },
			Playtime = { Day = 20809, Seconds = 1200, Claimed = { ["5"] = 1797900000 } },
			Weekly = { Week = 2973, Days = 1, LastDay = 20809, ClaimedWeek = 2972 },
		},
		Settings = { Music = 0.25, Sfx = 0.5, Vfx = false, Click = "Pop" },
		Hotbar = { "P-6", "P-5" },
		SkillTree = { BoxLuck = 2, OfflineTime = 1, Curtain = 1 },
		PotionStock = { Speed = 2, Money = 1 }, -- potions coupées en PROD : gardées
		ZonesReached = { ["1"] = 1797000001, ["6"] = 1797000002 },
		Codes = { RELEASE = 1797000050 },
		Rebirths = 0,
		Diamonds = 140,
		Wheel = { FreeDay = 20809, Extra = 4 },
		ShopLayout = 1,
		WeeklyBoard = { Week = 2973, BestIncome = 9000000000000000, StealsAt = 3, Rewarded = { Income = 2972 }, Pending = {}, Robux = 219 },
		ItemCatalog = 3,
		Economy = 2,
		EconomyWeightV2 = true,
		DefensesRetired = false,
		Title = "OG",
		TitleOG = true,
		TitlesGranted = { "OG" },
		GroupGift = true,
		GroupGiftLuckLeft = 500,
		GiftPreview = 1797900001,
		FirstSeenAt = 1796900000,
		BestHeistZone = 6,
		FirstHeists = { Old = false, Since = 0, Heists = 0, Zones = { ["1"] = 100, ["6"] = 30000 } },
		FirstUnboxAt = 1796900100,
		LastLeaveAt = 1797950000,
		LastMoment = "None",
		LastPhase = "PostTuto",
		ShopLikes = 12,
		LikedShops = { ["99"] = true },
	}
end
