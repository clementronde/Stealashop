--!strict
-- Télémétrie (DEV-054 ; Partie 1, section 14.2) : noms et réglages des envois à AnalyticsService.
-- Lu par TelemetryService (économie et événements custom) et par TutorialService (funnel
-- d'onboarding : seulement l'interrupteur Enabled ; les noms des étapes restent dans
-- Config/Tutorial.FunnelSteps). L'équipe lit ces noms dans le Creator Dashboard (Analytics) : le
-- joueur ne les voit jamais.
--
-- Noms en anglais (événements, monnaie, genres, types de transaction, SKU), sans virgule, guillemet
-- ni apostrophe : Roblox refuse un événement qui en contient (« Event field stepName is invalid »,
-- vu en Studio le 2026-11-07 pour le funnel). TelemetryService les vérifie au démarrage.
--
-- Limites de Roblox (doc « Event types » de l'Analytics, lue le 2026-11-08) : 120 + 20 × joueurs
-- requêtes par minute et par serveur (240 à 6 joueurs) ; 100 noms d'événements custom ; 3 champs
-- custom par événement, en texte, 8 000 combinaisons de valeurs ; 10 monnaies ; au-delà de 20 types
-- de transaction ou de 100 SKU, le reste est regroupé en « Other ». Rien n'est envoyé depuis Studio.

local DeepFreeze = require(script.Parent.DeepFreeze)

-- Sens d'un mouvement d'argent : nom d'un membre de Enum.AnalyticsEconomyFlowType.
export type Flow = "Source" | "Sink"

-- Un genre de gain ou de dépense. Sa clé dans Economy part aussi dans le champ custom 1 de chaque
-- envoi (« Kind - Income »).
export type EconomyKind = {
	Flow: Flow, -- Source = gain, Sink = dépense
	-- Nom d'un membre de Enum.AnalyticsEconomyTransactionType (IAP, TimedReward, Onboarding, Shop,
	-- Gameplay, ContextualPurchase), sinon un type à nous (Roblox les accepte).
	Transaction: string,
	Sku: string?, -- SKU fixe ; sans lui, celui donné à l'envoi (Id de l'outil, de l'amélioration…)
	Aggregate: boolean?, -- true : additionné par joueur, un envoi au plus toutes les FlushInterval s
}

local Economy: { [string]: EconomyKind } = {
	-- Gain codé : revenus des objets exposés, encaissés au tapis de caisse (DisplayService).
	Income = { Flow = "Source", Transaction = "Gameplay", Sku = "Income", Aggregate = true },
	-- Gain codé : gains hors ligne (DEV-102, OfflineService), versés dans l'argent au Claim (UI_Offline) : la part
	-- d'un encaissement qui en vient part ici, le reste en Income. Type V0 proposé : TimedReward.
	Offline = { Flow = "Source", Transaction = "TimedReward", Sku = "Offline", Aggregate = true },
	-- Dépenses codées : achats de ShopService (BuyItem), SKU = Id du catalogue.
	Tool = { Flow = "Sink", Transaction = "Shop" }, -- Config/Tools (« Wrench »)
	Upgrade = { Flow = "Sink", Transaction = "Shop" }, -- Config/Upgrades (« Treadmill »)
	Aura = { Flow = "Sink", Transaction = "Shop" }, -- Config/Cosmetics (« Spark »)
	Trail = { Flow = "Sink", Transaction = "Shop" }, -- Config/Cosmetics (« Dust »)
	-- Points d'accroche des gains et dépenses pas encore codés (TelemetryService.LogEconomy) :
	Fence = { Flow = "Source", Transaction = "Shop" }, -- receleur (DEV-034) ; SKU proposé : rareté de l'objet vendu
	DailyReward = { Flow = "Source", Transaction = "TimedReward" }, -- quotidien (DEV-101, RewardService) ; SKU : Day1 à Day7
	PlaytimeReward = { Flow = "Source", Transaction = "TimedReward" }, -- temps de jeu (DEV-101, RewardService) ; SKU : Playtime1 à Playtime60
	-- a273 : coffre de la semaine (a166, RewardService, source « Weekly ») ; il donne un objet aujourd'hui, ce genre ne
	-- sert que s'il donne un jour de l'argent. Type V0 proposé (Cantin, 23/11) : TimedReward, comme DailyReward.
	WeeklyReward = { Flow = "Source", Transaction = "TimedReward" },
	-- Gain codé : prime d'une zone complète de l'Index (IndexService, L-083 point 7), SKU IndexZone1 à
	-- IndexZone6. Type V0 proposé : Gameplay (gagnée en jouant, pas au temps).
	IndexReward = { Flow = "Source", Transaction = "Gameplay" },
	Code = { Flow = "Source", Transaction = "Code" }, -- code cadeau ; SKU : le code
	Robux = { Flow = "Source", Transaction = "IAP" }, -- argent acheté en Robux (MAJ 1, MonetizationService) ; SKU : clé du produit (Cash10…)
	Defense = { Flow = "Sink", Transaction = "Shop" }, -- défense de boutique (MAJ 2, DEV-110) ; SKU : Id
	-- Vague 51 (a164) : argent retiré à la renaissance (RebirthService, Features.Rebirth) ; SKU Rebirth1, Rebirth2…
	-- Cantin (07/12) : le montant est l'argent réellement retiré (tout le solde, plaques des présentoirs encaissées
	-- comprises), plus le prix du palier. Type V0 proposé : Gameplay.
	Rebirth = { Flow = "Sink", Transaction = "Gameplay" },
	-- Vague 80 (a266) : argent des récompenses des quêtes du jour (QuestService), SKU Quest_<Id>, et des lots de la roue
	-- (WheelService), SKU Wheel_<secteur>. Types V0 proposés (Cantin, 20/11) : Gameplay et TimedReward.
	QuestReward = { Flow = "Source", Transaction = "Gameplay" },
	WheelReward = { Flow = "Source", Transaction = "TimedReward" },
	-- a414 (vague GC7, Features.Analytics) : gains encore sans mesure. WeeklyReward : coffre hebdomadaire (RewardService l'envoyait
	-- déjà, genre absent : rien ne partait), SKU Week… ; TutorialGift : dons d'argent du tuto (TutorialService), SKU Tool ou
	-- Aura ; HeistBonus : prime au complice d'un braquage à deux (StoreHeistService), SKU Partner. Types V0 proposés
	-- (Cantin, 23/11). Le receleur part en Fence (PawnShopService) et les codes en Code (CodeService), genres déjà là.
	-- WeeklyReward est déjà plus haut (a273, même valeur).
	TutorialGift = { Flow = "Source", Transaction = "Onboarding" },
	HeistBonus = { Flow = "Source", Transaction = "Gameplay" },
	-- Cantin 09/12 (Features.SkillTreeV2, SkillTreeService) : remboursement unique des compétences retirées de l'arbre
	-- (Walls, Cameras), SKU = Id de la compétence. Type V0 proposé : Gameplay.
	SkillRefund = { Flow = "Source", Transaction = "Gameplay" },
}

-- Événements custom (LogCustomEvent) : clé lue par le code = nom envoyé à Roblox.
local Events: { [string]: string } = {
	TheftSuccess = "PvPTheftSuccess", -- vol entre joueurs réussi (dépôt chez le voleur)
	TheftFail = "PvPTheftFail", -- vol entre joueurs raté (l'objet revient à son présentoir)
	BatBoxKnock = "BatBoxKnockdown", -- colis PNJ que la batte fait tomber hors zone safe
	GuardCatch = "GuardCatch", -- porteur d'un colis PNJ rattrapé par un vigile, ou joueur attrapé la nuit sans colis
	RewardClaim = "RewardClaimed", -- récompense réclamée (DEV-101) : argent, colis ou boost ; champs Source, Sku, Gift
	DefenseBought = "DefenseBought", -- achat d'une défense (MAJ 2) : point d'accroche
	PotionPicked = "PotionPicked", -- potion ramassée (vague 28, PotionService) ; champ Potion (Money, Strength…)
	AdminCommand = "AdminCommand", -- commande du panel admin acceptée (vague 29, AdminService) ; champ Command
	-- Vague 41 (audit de sécurité du 14/11), TelemetryService :
	RemoteRefused = "RemoteRefused", -- demandes refusées par Net (Net.OnViolation), cumulées par joueur, remote et raison ; valeur = nombre ; champs Remote, Reason
	DuplicateItem = "DuplicateItem", -- un même uid d'objet chez deux joueurs du serveur (vu au chargement d'un profil) ; joueur = celui qui arrive ; champs Rarity, Zone
	ZoneReached = "ZoneReached", -- 1re entrée d'un profil dans une zone (1 à 6), mesure de la bêta ; valeur = temps de jeu cumulé (s) ; champ Zone
	Rebirth = "Rebirth", -- vague 51 (a164, RebirthService) : renaissance faite ; valeur = temps de jeu cumulé (s) ; champ Level
	-- Vague 51 (a167, EventService) : début et fin d'un événement live, pour chaque joueur présent ; valeur = joueurs présents ; champs Event, Source
	LiveEventStart = "LiveEventStart",
	LiveEventEnd = "LiveEventEnd",
	-- Vague 58 (a188, ItemRainService) : pluie d'objets ; champs Zone, Rarity de l'objet
	ItemRainPickup = "ItemRainPickup", -- 1re prise d'un objet tombé de la pluie ; joueur = celui qui le ramasse
	ItemRainBanked = "ItemRainBanked", -- objet de la pluie rangé en base (entrée de la zone safe) ; joueur = le porteur
	-- Vague 80 (a266) : quête du jour réclamée (QuestService ; champs Quest, Gift) et tour de roue (WheelService ; champs
	-- Sector, Gift, Spin = Free ou Extra)
	QuestClaim = "QuestClaimed",
	WheelSpin = "WheelSpin",
	-- a414 (vague GC7, Features.Analytics), TelemetryService sauf mention :
	WindowBroken = "WindowBroken", -- vitrine cassée (WindowService.OnBroken) ; joueur = le casseur ; champs Zone, Phase (magasin PNJ seulement)
	HighRarityOpened = "HighRarityOpened", -- objet de rareté haute (HighRarities) sorti d'un colis et porté ; champs Rarity, Zone, Source
	ItemSold = "ItemSold", -- vente au receleur ou depuis l'écran Display (PawnShopService) ; valeur = objets vendus ; champs Rarity (Bulk si plusieurs), Items
	LoadingTime = "LoadingTime", -- fin de l'écran de chargement (FunnelService, une fois par session) ; valeur = secondes depuis le lancement du client
	-- 29/11 (don raté, MonetizationService) : don d'un achat Robux en erreur, gardé dans PendingGrants ; valeur = essais ratés ;
	-- champs Product (clé du produit), Stage (Failed : 1er don raté ; Delivered : redonné ; Capped : plafond d'essais atteint)
	PurchasePending = "PurchasePending",
	-- 01/12 (L-583, MonetizationService) : reçu d'un objet payant au hasard gardé en attente (NotProcessedYet) ; valeur =
	-- fois où ce reçu a été refusé ; champs Product (clé du produit), Stage (PolicyUnreadable : règle du compte illisible,
	-- temporaire ; Restricted : reçu payé, restriction confirmée, trace HeldReceipts dans le profil)
	PurchaseHeld = "PurchaseHeld",
	-- a598 (Cantin, 02/12 ; Features.RetryAfterCatch / RetryAfterCatchDev, TelemetryService) : après une capture comptée en
	-- GuardCatch, le premier coup accepté sur une vitrine de magasin PNJ (une fois par capture) ; joueur = celui qui a été
	-- attrapé ; valeur = secondes entières depuis la capture ; champs Zone (de la vitrine frappée), CaughtZone (de la capture).
	RetryAfterCatch = "RetryAfterCatch",
	-- a598 (Cantin, 02/12 ; Features.HeistSecuredEvent / HeistSecuredEventDev, RewardService) : objet volé dans un magasin PNJ
	-- rangé sous antivol à l'entrée de la zone safe (ni camion, ni fourgon, ni Fortune Tower, ni pluie : StoreId « Truck_… ») ;
	-- champs Day (jours calendaires UTC depuis la première visite : 0, 1, 2… ; HeistDayCap et plus : « 14+ »), Zone (de
	-- l'objet), Gift (ClaimedThisSession : cadeau du jour réclamé dans cette session, avant ce braquage ; ClaimedEarlier :
	-- réclamé aujourd'hui dans une session d'avant ; NotClaimed).
	HeistSecured = "HeistSecured",
	-- Cantin 12/12 (Features.FirstHeistEvent / FirstHeistEventDev, RewardService) : PREMIER braquage réussi d'un profil dans
	-- une zone (même objet que HeistSecured : objet de magasin PNJ de la zone, rapporté et rangé sous antivol), une fois par
	-- profil et par zone (champ FirstHeists du profil, gardé à la renaissance) ; valeur = temps de jeu cumulé (s, comme
	-- ZoneReached) ; champs Zone (du magasin), Rebirths (renaissances faites), Origin (New : tous les braquages du profil
	-- sont suivis ; Old : profil qui avait déjà braqué avant le suivi, ce premier braquage mesuré peut ne pas être le vrai).
	FirstHeistZone = "FirstHeistZone",
	-- Cantin 18/12 (Features.LockpickSeriesEvent / …Dev, StoreHeistService.Pick.Measure) : série de crochetage de l'ouverture
	-- d'un colis de rayon finie par ses tests ; valeur = réussites (0 à 4) ; champs Level (niveau de la tuile Box Luck, lu
	-- par le serveur), Device (Touch, KeyboardMouse, Gamepad ou Unknown : annoncé par le client, borné), End (Picked, Miss
	-- ou Late, puis la zone : « Miss_Z3 »). Au plus 11 × 4 × 18 combinaisons ; sert à régler les coefficients de la Luck P3.
	LockpickSeries = "LockpickSeries",
	-- Cantin 12/12 (Features.ToolBoughtEvent / ToolBoughtEventDev, TelemetryService) : outil acheté à la boutique d'armes
	-- (ShopService.OnPurchase, genre Tool ; le prix est déjà dans la dépense d'économie Tool, SKU = Id) ; valeur = temps de
	-- jeu cumulé (s) ; champs Tool (Id), Zone (plus haute zone atteinte, ZonesReached ; 0 : jamais entré dans le couloir),
	-- Rebirths. Un outil ne s'achète qu'une fois par vie de renaissance (ShopService refuse un outil possédé).
	ToolBought = "ToolBought",
	-- Cantin 14/12 (Features.TutorialTelemetry / TutorialTelemetryDev, Services/TutorialTelemetry) : mesures du tuto. TutoAction :
	-- un jalon ou un geste (valeur 1 ; champs Action, Variant, Route). TutoDelay : un délai (valeur = secondes ; champs Action,
	-- Bucket = tranche de durée, Route). Détail et calculs dans l'en-tête du module.
	TutoAction = "TutoAction",
	TutoDelay = "TutoDelay",
	-- 11/12 (Features.PromiseFixes / PromiseFixesDev, Shared/PromiseFixes) : don d'un achat Robux réussi (MonetizationService :
	-- reçu neuf ou don à refaire), à comparer aux ventes de Roblox ; valeur = Robux (CurrencySpent du reçu, sinon le prix de
	-- Config/Monetization) ; champs Product (clé de l'offre), Price (même nombre).
	RobuxDelivered = "RobuxDelivered",
	-- 11/12 (idem, TelemetryService) : fin d'un portage d'objet sorti d'un colis de magasin PNJ (NPCItem) ; champs Reason
	-- (Secured : rangé en zone safe ; sinon la raison de CarryService : InventoryFull, Caught, Anomaly, Invalid, Died, Bat,
	-- NightClosed, Left…), Zone, Rarity.
	HeistEnded = "HeistEnded",
	-- L-811 (Clément, 12/12, fiche ANA-001 ; Features.QuitAnalytics / QuitAnalyticsDev, TelemetryService/Telemetry/Quit) :
	-- quand et pourquoi le joueur quitte. Champs en listes fermées (Quit plus bas), au format « Label - valeur ».
	-- Départ du joueur (PlayerRemoving, ou BindToClose : LastAction Shutdown) ; valeur = durée de la session (s) ; champs
	-- LastAction, Phase, Cohort.
	SessionEnd = "SessionEnd",
	-- Au départ, seulement si un moment fort a eu lieu dans les Quit.MomentWindow dernières secondes (le plus récent) ;
	-- valeur = secondes depuis ce moment ; champs Moment, Rarity (de l'objet du moment, sinon None), Cohort.
	QuitAfter = "QuitAfter",
	-- Fin d'une étape du tuto (en avant, passée, ou départ pendant l'étape), une fois par étape et par session ; valeur =
	-- secondes depuis la 1re entrée dans l'étape pendant la session ; champs Step (« <Index>_<Id> »), Outcome (Done,
	-- Skipped, Left).
	TutorialStepTime = "TutorialStepTime",
	-- Premier objet sorti d'un colis PNJ et pris (CarryService.OnCarryStarted, NPCItem), une fois par profil (champ
	-- FirstUnboxAt) ; valeur = $/s de l'objet ; champs Rarity, Zone, Tutorial (Yes, No).
	FirstUnbox = "FirstUnbox",
	-- Chargement d'un profil qui a déjà quitté depuis l'interrupteur (champ LastLeaveAt) ; valeur = heures depuis ce
	-- départ (au dixième) ; champs LastMoment, Gap (SameDay, D1, D2-7, D8+), PrevPhase.
	ReturnVisit = "ReturnVisit",
	-- Battement (fiche ANA-001, V0 : un envoi au départ peut se perdre) : toutes les Quit.PulseInterval s pour chaque
	-- joueur chargé ; valeur = durée de la session (s) ; champs LastAction, Phase, Cohort (comme SessionEnd).
	SessionPulse = "SessionPulse",
	-- L-1048 (24/12 ; Features.FrictionMeasures / FrictionMeasuresDev, TelemetryService/Telemetry/Friction, dont l'en-tête dit tout) :
	-- ce qui bloque un joueur, ce qu'il abandonne, d'où il part. Champs en listes fermées (Friction plus bas) ; Cohort : New ou Back.
	Blocked = "Blocked", -- un refus du jeu ; valeur = refus depuis l'envoi d'avant ; champs Reason, Zone, Cohort
	GaveUp = "GaveUp", -- commencé puis laissé ; valeur = secondes ; champs What, Zone, Cohort
	Lost = "Lost", -- LostAfter s sans action utile ; valeur = secondes de partie ; champs Zone, Phase, Cohort
	EscMenu = "EscMenu", -- menu de Roblox ouvert ; valeur = secondes ; champs Outcome (Left, Stayed), LastAction, Cohort
	LeaveSpot = "LeaveSpot", -- au départ ; valeur = vols subis ; champs Zone, Blocked (dernier refus récent, sinon None), Cohort
	SessionTech = "SessionTech", -- au départ ; valeur = durée de la partie (s) ; champs Fps, Ping, Cohort
	FirstSession = "FirstSession", -- première partie, chaque étape une fois ; valeur = secondes de partie ; champ Step
}

-- L-811 (fiche ANA-001) : réglages des événements du départ (TelemetryService/Telemetry/Quit). Valeurs V0 de la fiche.
local Quit = {
	-- Battement SessionPulse (s) : 2 envois par minute et par joueur, 12 à 6 joueurs sur les 240 de Roblox.
	PulseInterval = 30,
	-- QuitAfter : un moment fort plus vieux que ça au départ ne part pas (et LastMoment du profil vaut None).
	MomentWindow = 300,
	-- LastAction vaut Idle au départ quand la dernière action utile date de plus de IdleAfter s.
	IdleAfter = 60,
	-- Relevé des actions sans événement de service (tapis, objet exposé), en s.
	PollInterval = 1,
	-- Listes fermées des champs (jamais un texte libre).
	Actions = {
		"Treadmill", "WindowHit", "WindowBroken", "Unbox", "Carry", "Secured", "Display", "CashOut", "ShopOpen",
		"ShopClose", "Purchase", "RobuxPrompt", "Caught", "Died", "Robbed", "StealPvP", "ZoneEnter", "Rebirth", "Idle",
		"Shutdown",
	},
	Moments = { "FirstSecured", "Secured", "Robbed", "Caught", "Died", "FirstUnbox", "Purchase", "RobuxPrompt" },
}

-- L-1048 : réglages de TelemetryService/Telemetry/Friction. Durées demandées par Clément (24/12), sauf « V0 ».
local Friction = {
	PerMinute = 6, -- V0 : envois par joueur et par minute au plus (Roblox en donne 20 par joueur, plus 120 par serveur)
	PollInterval = 1,
	BlockedEvery = 60,
	BlockedWindow = 120, -- V0 : un refus plus vieux au départ ne compte plus (LeaveSpot)
	WindowIdle = 10, -- V0 : vitrine laissée après ce temps sans coup ; plus long que Balance.Window.BreakTimer
	TreadmillMin = 10,
	ScreenMin = 2,
	LostAfter = 30,
	MenuStay = 60,
	Minutes = { 5, 10, 20, 30 },
	-- Clé de Shared/Friction.Blocked = raison envoyée. Une autre clé est ignorée.
	Reasons = {
		Cash = "NotEnoughCash",
		Weapon = "GlassTooHard",
		Displays = "DisplaysFull",
		BagFull = "BagFull",
		Lock = "ShopLocked",
		Speed = "SpeedTooLow",
	} :: { [string]: string },
	-- Tranches, de la plus basse à la plus haute.
	Fps = {
		{ Below = 20, Name = "0-20" }, { Below = 30, Name = "20-30" }, { Below = 45, Name = "30-45" },
		{ Below = 55, Name = "45-55" }, { Below = math.huge, Name = "55+" },
	},
	Ping = { -- ms, aller et retour
		{ Below = 80, Name = "0-80" }, { Below = 150, Name = "80-150" }, { Below = 250, Name = "150-250" }, { Below = math.huge, Name = "250+" },
	},
	-- Fenêtres suivies par FrictionController : ScreenGui = nom envoyé (Screen_<nom>) ; aucun autre nom n'est accepté.
	Screens = {
		UI_WeaponShop = "Weapons", UI_AuraShop = "Trails", UI_RobuxShop = "Robux", UI_RobuxShop_v2 = "Robux",
		UI_Index = "Index", UI_Index_v2 = "Index", UI_Index_v3 = "Index", UI_Index_v4 = "Index", UI_Index_v20 = "Index", UI_Displayed = "Items",
		UI_Rebirth = "Rebirth", UI_Rewards = "Rewards", UI_SkillTree = "Skills", UI_Upgrades = "Upgrades", UI_Quests = "Quests",
		UI_Wheel = "Wheel", UI_PawnShop = "Pawn", UI_StarterPack = "StarterPack",
	} :: { [string]: string },
	-- Images par seconde, lues par le client (Stats.FrameTime) toutes les FpsSample s, moyenne envoyée au serveur après FpsFirst s
	-- puis toutes les FpsEvery s ; elle ne part chez Roblox qu'au départ (SessionTech).
	FpsSample = 2,
	FpsFirst = 15,
	FpsEvery = 60,
}

local Telemetry = {
	-- Interrupteur : false = rien n'est envoyé à AnalyticsService, ni économie, ni événement
	-- custom, ni étape du funnel (TutorialService).
	Enabled = true,
	-- La monnaie du jeu, une seule : l'argent (Cash du profil, 9.5).
	Currency = "Cash",
	-- V0 proposé, absent du doc : un gain regroupé (Aggregate) part au plus tard FlushInterval s
	-- après le premier ajout de son cumul (voir TelemetryService).
	FlushInterval = 60,
	-- V0 proposé, absent du doc (vague 41) : les demandes refusées (RemoteRefused) d'un joueur partent au
	-- plus RefusalFlushInterval s après la première de leur cumul, et à son départ.
	RefusalFlushInterval = 60,
	-- V0 proposé, absent du doc (vague 41) : intervalle (s) du relevé de la zone de chaque joueur (ZoneReached).
	ZoneCheckInterval = 0.5,
	-- a414 (vague GC7) : raretés comptées par HighRarityOpened. V0 proposé (Cantin, 23/11) : Légendaire et au-dessus.
	HighRarities = { "Legendary", "Mythic", "Secret", "Divine" },
	-- a598 (HeistSecured), V0 proposé : à partir de ce jour depuis la première visite, le champ Day vaut « <cap>+ » (au plus
	-- 15 valeurs × 6 zones × 3 cadeaux, loin des 8 000 combinaisons de Roblox).
	HeistDayCap = 14,
	Economy = Economy,
	Events = Events,
	Quit = Quit, -- L-811
	Friction = Friction, -- L-1048
}

export type Telemetry = typeof(Telemetry)

return DeepFreeze(Telemetry)
