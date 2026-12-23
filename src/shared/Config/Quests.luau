--!strict
-- Quêtes quotidiennes (DEV-132, UI-130 ; vague 80, a266). Lu par QuestService (serveur : tirage, compte, don) et
-- QuestController (client : écran UI_Quests, bouton du HUD). Coupées par Features.Quests.
--
-- Toutes les valeurs sont des V0 proposés (Cantin, 20/11), absentes du doc, sauf « 3 quêtes par jour » et « remise à
-- zéro à minuit UTC » (consigne de la vague 80, comme Config/Rewards).
--
-- Règle : chaque jour UTC, PerDay quêtes différentes sont tirées (poids Weight) pour chaque joueur, à son premier
-- passage du jour (chargement du profil, ou minuit UTC en jeu). Le serveur compte seul la progression, à partir des
-- événements du jeu (aucun remote ne fait avancer une quête) ; le joueur réclame une quête finie (remote ClaimQuest),
-- le serveur donne la récompense (lot de Config/Wheel.Prize). Une quête pas réclamée à minuit UTC est perdue.
--
-- Événements comptés (QuestService) :
--   Heist        objet volé en magasin rapporté sous antivol en zone safe (UnboxService.OnItemStowed) ;
--   OpenBox      objet sorti d'un colis de magasin ou du camion et pris en main (CarryService.OnCarryStarted, objet
--                NPCItem vu pour la première fois ; pas la pluie d'objets) ;
--   EarnCash     argent gagné, toutes sources sauf les lots des quêtes et de la roue (DataService.OnCashChanged) ;
--                l'objectif est fixé au tirage : GoalMinutes minutes de revenus du joueur à ce moment-là (au moins
--                Rewards.MinCashPerMinute $ par minute), comme les récompenses « X min de revenus » ;
--   Treadmill    secondes passées sur un tapis (TrainingService.IsTraining, compté chaque seconde) ;
--   StealPlayer  objet volé à un autre joueur ou à un bot et déposé chez soi (PvPService.OnTheftEnded « Stolen »,
--                BotService.OnTheft « Stolen ») ;
--   BreakWindow  vitrine de magasin PNJ cassée par le joueur (WindowService.OnBroken, Kind NPC, Breaker).
--
-- Quêtes élargies (23/12, idée 2 ; Features.QuestsPlus / QuestsPlusDev) : 3 quêtes tirées parmi List et PlusList, jamais deux
-- du même genre (GenreOf), jamais une quête impossible ici et maintenant (champs « Conditions » de Quest) ; les 3 réclamées
-- donnent Bonus, une fois par jour. « Meilleure zone » : la plus haute zone braquée dont le joueur a la Speed et les dégâts
-- (seul), figée au tirage. Événements en plus :
--   BestZone, NewStore, CleanHeist   objet de magasin PNJ de la map rapporté par son premier porteur (pris à un autre joueur, il
--                ne compte pas) : de la meilleure zone, ou au-dessus ; d'un magasin pas encore compté ce jour ; sans être
--                attrapé (une capture remet la quête à 0, et l'objet porté à ce moment-là ne compte plus) ;
--   RareItem     objet sorti d'un colis (comme OpenBox), de rareté Rarity ou mieux ;
--   Collect      argent ramassé sur un présentoir (DisplayService.OnCashOut, « Pad » ou « Auto »), une fois par CollectSeconds ;
--   HitPlayer    coup de batte sur un joueur (BatService.OnHit, jamais le coup léger de la zone safe) ;
--   TeamBreak    vitrine PNJ cassée à plusieurs : chacun l'a frappée dans les TeamSeconds dernières secondes ;
--   BreakBest    vitrine PNJ cassée dans la meilleure zone, ou au-dessus ;
--   HitTruck     coup sur le camion d'événement (tag EventTruck).
-- StealPlayer, HitPlayer, TeamBreak : comptés une fois par autre joueur et par jour ; encore à 0 et devenues impossibles
-- (serveur vidé), elles sont remplacées (SwapSeconds).

local DeepFreeze = require(script.Parent.DeepFreeze)
local Wheel = require(script.Parent.Wheel)

-- QuestsPlus : minutes de revenus du bonus des 3 quêtes réclamées. V0 : 5 (conseil, 23/12, à confirmer par Cantin) ; 10 marche aussi.
local BONUS_MINUTES = 5

export type Event =
	"Heist" | "OpenBox" | "EarnCash" | "Treadmill" | "StealPlayer" | "BreakWindow"
	| "BestZone" | "NewStore" | "CleanHeist" | "RareItem" | "Collect" | "HitPlayer" | "TeamBreak" | "BreakBest" | "HitTruck"

export type Quest = {
	Id: string, -- clé gardée dans le profil (jamais changer celle d'une quête en jeu)
	Event: Event,
	Goal: number?, -- objectif fixe (nombre, ou secondes pour Treadmill)
	GoalMinutes: number?, -- EarnCash : objectif en minutes de revenus, fixé au tirage
	Text: string, -- texte de QuestName (anglais) ; %s = l'objectif écrit (« 3 », « $12.5K », « 3:00 »)
	Reward: Wheel.Prize,
	RewardText: string, -- texte de RewardLabel (anglais)
	Weight: number, -- poids du tirage du jour
	Icon: string?, -- Decal ICON_<Icon> livré par Clément (Contract/Icons) ; absent : l'icône du Template reste
	Rarity: string?, -- RareItem : rareté la plus basse qui compte
	-- Conditions du tirage (QuestsPlus seulement) ; absente : toujours faisable.
	Feature: string?, -- interrupteur de Config/Features sans lequel la quête n'avance pas
	MinZone: number?, -- meilleure zone du joueur (voir l'en-tête), au moins
	Stores: number?, -- magasins PNJ de la map jusqu'à sa meilleure zone, au moins
	Others: number?, -- autres joueurs du serveur qu'elle peut viser, au moins (ni dans le tuto, ni protégés débutant)
	OthersShop: boolean?, -- ceux-ci ont aussi un objet exposé, à voler (la boutique du bot suffit)
	OwnShop: boolean?, -- le joueur a un objet exposé et pas l'encaissement automatique
}

local Quests = {
	-- Consigne de la vague 80 : 3 quêtes par jour.
	PerDay = 3,

	-- V0 proposé (Cantin, 20/11) : 6 quêtes, objectifs pensés pour 10 à 20 min de jeu chacune.
	List = {
		{
			Id = "Heist",
			Event = "Heist",
			Goal = 3, -- V0 proposé (Cantin, 20/11)
			Text = "Rob %s stores", -- V0 proposé (Cantin, 20/11)
			Reward = { Kind = "Cash", Minutes = 10 }, -- V0 proposé (Cantin, 20/11)
			RewardText = "10 min cash",
			Weight = 3, -- V0 proposé (Cantin, 20/11)
			Icon = "QUEST_Heist",
		},
		{
			Id = "OpenBoxes",
			Event = "OpenBox",
			Goal = 3, -- V0 proposé (Cantin, 20/11)
			Text = "Open %s boxes",
			Reward = { Kind = "Box", Rank = 2 }, -- V0 proposé (Cantin, 20/11) : 2e rareté de la zone
			RewardText = "Rare box",
			Weight = 3, -- V0 proposé (Cantin, 20/11)
			Icon = "QUEST_OpenBoxes",
		},
		{
			Id = "EarnCash",
			Event = "EarnCash",
			GoalMinutes = 15, -- V0 proposé (Cantin, 20/11) : 15 min de revenus
			Text = "Earn %s",
			Reward = { Kind = "Boost", Minutes = 10 }, -- V0 proposé (Cantin, 20/11)
			RewardText = "×2 Cash for 10 min",
			Weight = 3, -- V0 proposé (Cantin, 20/11)
			Icon = "QUEST_EarnCash",
		},
		{
			Id = "Treadmill",
			Event = "Treadmill",
			Goal = 180, -- V0 proposé (Cantin, 20/11) : 3 min de tapis
			Text = "Run %s on the treadmill",
			Reward = { Kind = "Cash", Minutes = 5 }, -- V0 proposé (Cantin, 20/11)
			RewardText = "5 min cash",
			Weight = 2, -- V0 proposé (Cantin, 20/11)
			Icon = "QUEST_Treadmill",
		},
		{
			Id = "StealPlayer",
			Event = "StealPlayer",
			Goal = 1, -- V0 proposé (Cantin, 20/11)
			Text = "Steal an item from a player", -- a412 : Goal = 1 (sinon remettre « Steal %s items… »)
			Reward = { Kind = "Box", Rank = "Top" }, -- V0 proposé (Cantin, 20/11) : plus haute rareté de la zone
			RewardText = "Best box",
			Weight = 1, -- V0 proposé (Cantin, 20/11)
			Icon = "QUEST_StealPlayer",
			Others = 1,
			OthersShop = true,
		},
		{
			Id = "BreakWindow",
			Event = "BreakWindow",
			Goal = 3, -- V0 proposé (Cantin, 20/11)
			Text = "Break %s store windows",
			Reward = { Kind = "Potion", Potion = "Money", Count = 1 }, -- V0 proposé (Cantin, 20/11)
			RewardText = "Money potion",
			Weight = 2, -- V0 proposé (Cantin, 20/11)
			Icon = "QUEST_BreakWindow",
		},
	} :: { Quest },
	-- 23/12 (QuestsPlus) : les quêtes en plus. Lots : ceux de List seulement. Objectifs et poids : V0. Objectif en nombre : 5
	-- au plus (un ancien serveur le montre sur une quête de List, voir QuestService).
	PlusList = {
		{
			Id = "BestZone",
			Event = "BestZone",
			Goal = 2,
			Text = "Rob %s stores in your best zone",
			Reward = { Kind = "Cash", Minutes = 10 },
			RewardText = "10 min cash",
			Weight = 2,
			MinZone = 2,
		},
		{
			Id = "NewStore",
			Event = "NewStore",
			Goal = 3,
			Text = "Rob %s different stores",
			Reward = { Kind = "Box", Rank = 2 },
			RewardText = "Rare box",
			Weight = 2,
			Stores = 3,
		},
		{
			Id = "CleanHeist",
			Event = "CleanHeist",
			Goal = 2,
			Text = "Rob %s stores without getting caught",
			Reward = { Kind = "Boost", Minutes = 10 },
			RewardText = "×2 Cash for 10 min",
			Weight = 2,
		},
		{
			Id = "RareItem",
			Event = "RareItem",
			Goal = 2,
			Text = "Find %s Uncommon or better items",
			Reward = { Kind = "Box", Rank = 2 },
			RewardText = "Rare box",
			Weight = 2,
			Rarity = "Uncommon",
			MinZone = 3, -- 67 % des colis de la zone 3 (26 % en zone 2, 3 % en zone 1)
		},
		{
			Id = "Collect",
			Event = "Collect",
			Goal = 5,
			Text = "Collect your shop cash %s times",
			Reward = { Kind = "Cash", Minutes = 5 },
			RewardText = "5 min cash",
			Weight = 2,
			OwnShop = true,
		},
		{
			Id = "TreadmillLong",
			Event = "Treadmill",
			Goal = 300,
			Text = "Run %s on the treadmill",
			Reward = { Kind = "Cash", Minutes = 10 },
			RewardText = "10 min cash",
			Weight = 1,
		},
		{
			Id = "HitPlayer",
			Event = "HitPlayer",
			Goal = 2,
			Text = "Hit %s different players with your bat",
			Reward = { Kind = "Cash", Minutes = 10 },
			RewardText = "10 min cash",
			Weight = 2,
			Feature = "BatFreePvP",
			Others = 2,
		},
		{
			Id = "TeamBreak",
			Event = "TeamBreak",
			Goal = 1,
			Text = "Break a store window with another player",
			Reward = { Kind = "Boost", Minutes = 10 },
			RewardText = "×2 Cash for 10 min",
			Weight = 2,
			Others = 1,
		},
		{
			Id = "BreakBest",
			Event = "BreakBest",
			Goal = 2,
			Text = "Break %s windows in your best zone",
			Reward = { Kind = "Potion", Potion = "Money", Count = 1 },
			RewardText = "Money potion",
			Weight = 2,
			MinZone = 2,
		},
		{
			Id = "HitTruck",
			Event = "HitTruck",
			Goal = 1, -- un joueur fort casse un camion de petite zone en un coup
			Text = "Hit the event truck",
			Reward = { Kind = "Cash", Minutes = 5 },
			RewardText = "5 min cash",
			Weight = 1,
			Feature = "TruckEvent",
		},
	} :: { Quest },
	-- Genre de chaque événement : jamais deux quêtes du même genre le même jour. « Player » : toutes celles qui demandent
	-- un autre joueur (une au plus par jour).
	GenreOf = {
		Heist = "Heist",
		BestZone = "Heist",
		NewStore = "Heist",
		CleanHeist = "Heist",
		OpenBox = "Box",
		RareItem = "Box",
		EarnCash = "Cash",
		Collect = "Cash",
		Treadmill = "Treadmill",
		StealPlayer = "Player",
		HitPlayer = "Player",
		TeamBreak = "Player",
		BreakWindow = "Window",
		BreakBest = "Window",
		HitTruck = "Truck",
	} :: { [string]: string },
	-- Lot en plus quand les 3 quêtes du jour sont réclamées. De l'argent : un inventaire plein ne le bloque pas.
	Bonus = { Kind = "Cash", Minutes = BONUS_MINUTES } :: Wheel.Prize,
	TeamSeconds = 60, -- V0
	CollectSeconds = 60, -- V0 : Collect, au moins ce temps (s) entre deux ramassages comptés
	SwapSeconds = 180, -- V0 : au moins ce temps (s) entre deux contrôles des quêtes « Player » devenues impossibles
	-- Quête par Id (rempli plus bas depuis List et PlusList).
	ById = {} :: { [string]: Quest },

	-- Longueur d'un jour UTC (comme Config/Rewards.DayLength).
	DayLength = 86400,
	-- V0 proposé (Cantin, 20/11) : cadence (s) du compte du tapis, de minuit UTC et des attributs.
	Tick = 1,

	-- Attributs du Player, écrits par QuestService seulement, lus par QuestController. <i> = 1 à PerDay.
	Attributes = {
		Id = "Quest%d", -- Id de la quête de la place i
		Progress = "Quest%dProgress", -- progression (entière, bornée à Goal)
		Goal = "Quest%dGoal", -- objectif
		Claimed = "Quest%dClaimed", -- true : réclamée
		EndsAt = "QuestsEndsAt", -- heure serveur (GetServerTimeNow) du prochain minuit UTC
	},

	-- Studio seulement (QuestService), barre de commande serveur :
	--   workspace:SetAttribute("QuestTest", "days <n>")                 avance l'horloge des quêtes de n jours
	--   workspace:SetAttribute("QuestTest", "add <joueur> <Event> <n>") ajoute n à cet événement
	--   workspace:SetAttribute("QuestTest", "done <joueur>")            finit ses 3 quêtes
	--   workspace:SetAttribute("QuestTest", "reroll <joueur>")          retire ses quêtes du jour
	TestAttribute = "QuestTest",

	-- Textes et messages, en anglais (L-036). V0 proposés (Cantin, 20/11).
	Messages = {
		Complete = "Quest complete! Claim your reward.",
		NotDone = "Finish this quest first!",
		Claimed = "Quest reward already claimed.",
		ProgressFormat = "%s/%s",
		ClaimText = "CLAIM",
		ClaimedText = "DONE",
		Timer = "New quests in %s", -- %s = « 12:34:56 »
		Bonus = "All quests done! %s", -- QuestsPlus ; %s = le message du lot (« +$12K cash! »)
	},
}

-- L-738 (Clément « Potion retiré du v1 », Cantin 10/12 ; Features.Potions) : potions retirées de ce serveur (Config/Potions.On
-- = false ; module absent d'un faux arbre de banc : rien ne change). Une récompense « potion Money » ne pourrait plus être
-- donnée (la quête resterait à réclamer) : elle devient le même effet en boost, ×2 argent pendant la durée de la potion
-- (Potions.Duration / 60 minutes, MonetizationService.AddCashBoost, comme la quête EarnCash), donné tout de suite. Aucune
-- autre potion n'est une récompense de quête.
do
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("Potions")
	end)
	local ok, Potions: any = false, nil
	if found and module ~= nil then
		ok, Potions = pcall(require, module :: any)
	end
	if ok and type(Potions) == "table" and Potions.On == false then
		for _, list in { Quests.List, Quests.PlusList } do
			for _, quest in list do
				local reward = quest.Reward
				local potion = if reward.Kind == "Potion" then Potions.ById[reward.Potion or ""] else nil
				if potion ~= nil and potion.Id == "Money" then
					local minutes: number = potion.Duration / 60
					quest.Reward = { Kind = "Boost", Minutes = minutes }
					quest.RewardText = `×2 Cash for {minutes} min` -- même écriture que EarnCash (le boost est toujours ×2)
				end
			end
		end
	end
end

for _, list in { Quests.List, Quests.PlusList } do
	for _, quest in list do
		Quests.ById[quest.Id] = quest
	end
end

export type Quests = typeof(Quests)

return DeepFreeze(Quests)
