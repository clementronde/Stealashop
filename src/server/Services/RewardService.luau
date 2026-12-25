--!strict
-- RewardService (DEV-101 ; Partie 2, section 3.3 et « Proposition V0 d'Ironix » juste dessous ; liaison
-- L-057) : récompenses quotidiennes (calendrier de 7 jours) et de temps de jeu, réclamées dans l'écran
-- UI_Rewards de Clément (RewardsController). Valeurs dans Config/Rewards.
--
-- Serveur autoritaire : l'heure est celle du serveur (os.time(), jour UTC = os.time() // 86400, remise à
-- zéro à minuit UTC), le temps de jeu est compté ici, la récompense et son montant sont décidés ici. Le
-- client ne fait que demander : ClaimDaily() et ClaimPlaytime(minutes) (forme et débit contrôlés par Net).
--
-- Calendrier (profil v8, Rewards.Daily : Streak = dernier jour réclamé, LastDay = jour UTC de cette
-- réclamation) : une réclamation par jour UTC. Le jour à réclamer aujourd'hui :
--   - rien de réclamé, ou cycle fini (J7 réclamé un jour d'avant) : J1 ;
--   - réclamé hier : le jour suivant ;
--   - n jours manqués entre-temps : on recule de n × BackPerMissedDay jours, jamais avant J1. 0 (Cantin, 25/12) :
--     aucun recul. Ex. : J4 réclamé lundi, rien mardi, retour mercredi → J5 ;
--   - déjà réclamé aujourd'hui (ou un LastDay dans le futur, horloge qui recule) : rien jusqu'à minuit UTC.
-- Temps de jeu (Rewards.Playtime : Day, Seconds, Claimed) : chaque seconde de présence (profil chargé)
-- compte pour la journée UTC en cours ; à minuit UTC, Seconds et Claimed repartent à zéro (V0 3.3 :
-- « dans la journée », pas par session : se reconnecter ne refait pas les paliers). Un palier se réclame
-- une fois par jour, quand Seconds atteint ses minutes. Le temps passé AFK compte aussi (V0).
--
-- Récompenses (Config/Rewards) :
--   Cash   minutes × 60 × revenu par seconde au moment de la réclamation (DisplayService.GetIncome ×
--          GetGlobalMultiplier : bonus compris, comme le HUD et les packs d'argent), au moins
--          MinCashPerMinute $ par minute ; DataService.AddCash ;
--          L-904 (Features.RewardCashSpeed / RewardCashSpeedDev) : en plus, autant de minutes de tapis en Vitesse (speedAmount :
--          calcul des packs de Speed, MonetizationService.SpeedPacks.gain × 60 × minutes),
--          StatsService.AddSpeed, dans la même exécution ; Notify Messages.CashSpeed. Coupé : l'argent seul, comme avant ;
--   Item   L-788 / L-904 (Features.DailyDragonEgg : J7 Dragon Egg) : giveFixedItem, l'objet précis ItemId ;
--   Box    UnboxService.GiveItem (vague 43, Cantin du 2026-11-14 : un objet au lieu d'un colis à ouvrir) :
--          l'objet tiré comme le contenu de ce colis (même tirage que GiveBox) entre tout de suite dans
--          l'inventaire ; zone = la plus haute parmi les objets du joueur (zone 1 sans objet), au moins
--          MinZone ; Notify « Rare Item: <nom> » ; inventaire d'objets plein (DisplayService.HasInventoryRoom) :
--          rien n'est donné ni noté, la récompense reste à réclamer (Notify ItemsFull). Ce service ne retire
--          ni ne convertit aucun colis déjà dans un profil (DataService, convertBoxes, le fait au chargement,
--          sans condition) ; vague 80 (a267) : avec BoxRarity, UnboxService.GiveBoxRarityItem (colis de rayon
--          de cette rareté, vague 76), mêmes règles ;
--   Boost  MonetizationService.AddCashBoost (×2 argent, compté seulement en jeu, un 2e prolonge le 1er ;
--          marche aussi boutique Robux coupée) ;
--   ZoneBox a309 (Cantin, 22/11 ; paliers de 15 et 60 min) : UnboxService.GiveZoneBoxItem, colis de zone selon la
--          règle Rewards.ZoneBox[Rule] depuis la zone de référence (bestZone, plus bas), objet dans l'inventaire
--          (inventaire plein : refusé, rien de noté, Notify ItemsFull) ; puis, après la note, la scène d'ouverture de la
--          caisse exclusive (MonetizationService.StartGiftReveal, zone safe seulement). Scène lancée : pas de message
--          pour l'objet montré ; sinon le message « <Rareté> Item: <nom> » tout de suite.
--          L-738 (Features.DailyJ2J7) : une règle à zone fixe (Zone : J2 Zone3) ou à rareté fixe (Rarity) ; avec AnyZone
--          (J7 LegendaryAnyZone), la zone est tirée ici (anyZone : chaque zone à chance égale parmi celles qui ont un
--          objet de cette rareté tirable), puis passée en zone fixe. La zone de référence ne sert qu'à l'étiquette de zone ;
--   Tool   L-577 (Features.RewardsV2 / RewardsV2Dev, Config/Rewards.DailyV2 : J5) : ToolService.Grant(ToolId), équipé s'il
--          est plus fort que l'outil en main (règle de la boutique d'armes), puis ShopService.RefreshPlayer (OwnedTools) ;
--          déjà possédé : Rewards.ToolOwnedCash × son prix (Config/Tools, table active) en argent (DataService.AddCash) ;
--          Notify Messages.Tool ou ToolOwned. ToolService et ShopService requis au don seulement (bancs) ;
--   a440 (Features.ZoneBoxEverywhere, Shared/ZoneBoxEverywhere) : un Box avec Tier (J2, J4) passe par ZoneBox, règle
--          Rewards.TierZoneBox[Tier] (zoneBoxOf) ; coupé, comme avant. J7 (BoxRarity) n'est jamais converti.
-- Idempotence : la vérification, le don et la note de la réclamation (Streak et LastDay, ou
-- Claimed[minutes]) se font dans la même exécution, sans yield : un double clic trouve la réclamation
-- déjà notée. ProfileStore n'ouvre un profil que sur un seul serveur à la fois (verrou de session) : un
-- 2e serveur ne lit le profil qu'après la fin de session du 1er, réclamation comprise. Un don qui lève
-- une erreur est noté quand même (avertissement dans la sortie) : jamais deux fois le même don.
--
-- Coffre hebdomadaire (agent a166, MAJ 1 ; 3.3), coupé par Features.WeeklyChest (en Studio, l'attribut
-- WeeklyChestTest = true du Workspace l'allume) ; coupé, rien ne change : aucun jour compté, aucun attribut,
-- ClaimWeekly ignoré. Allumé : chaque jour UTC où le joueur est présent (profil chargé) compte une fois pour
-- la semaine (lundi 00:00 UTC à dimanche, Config/Rewards.Weekly ; Rewards.Weekly du profil, facultatif) ;
-- une autre semaine remet le compte à zéro. À Weekly.DaysNeeded jours (5), ClaimWeekly() donne une fois par
-- semaine l'objet Weekly.Reward (vague 80 : comme un colis Épique de rayon, refusé sans rien noter si l'inventaire est plein) puis
-- l'aura ou le trail exclusif de la semaine (Weekly.Exclusives[date du lundi], vide en V0 : rien) ;
-- télémétrie : RewardClaim, Source Weekly, Sku Week<numéro>.
--
-- Télémétrie (Partie 1, 14.2) : chaque gain d'argent part en économie (TelemetryService.LogEconomy,
-- genres DailyReward et PlaytimeReward, SKU Day1 à Day7, Playtime1 à Playtime60) ; chaque réclamation,
-- argent, colis ou boost, part en événement RewardClaimed (champs Source, Sku, Gift).
--
-- Attributs du Player (Config/Rewards.Attributes, lus par RewardsController ; le serveur ne les lit
-- jamais) : RewardDay (1 à 7), RewardDailyClaimed, RewardDayEndsAt (heure serveur du prochain minuit
-- UTC), RewardPlayStart (heure serveur où le temps de jeu du jour vaudrait 0 : le client compte
-- GetServerTimeNow() − RewardPlayStart), RewardPlayClaimed (« 5,15 ») ; coffre allumé seulement :
-- RewardWeeklyDays, RewardWeeklyClaimed, RewardWeekEndsAt (prochain lundi 00:00 UTC). Remis à jour à chaque réclamation
-- et chaque seconde s'ils changent.
-- a286 (L-224 point 3, Rewards.DailyAfterTutorial) : RewardDailyLocked = true tant que le tuto n'est pas fini (profil
-- Tutorial.Done) ; ClaimDaily est alors refusé (Notify Messages.TutorialFirst), rien n'est versé.
-- L-549 (Features.RewardsRealGain / RewardsRealGainDev) : RewardDayCash<N> pour chaque jour d'argent N du calendrier =
-- cashAmount (la fonction du versement) au revenu du compte en cours ; le client l'écrit tel quel dans DayN.RewardName.
-- Le versement ne change pas : ClaimDaily recalcule cashAmount à la réclamation (même somme, sauf si le revenu a bougé
-- depuis le dernier compte, au plus Rewards.Tick s avant). Coupé : aucun de ces attributs.
--
-- a598 (Cantin, 02/12), trois interrupteurs (X partout, XDev dans le jeu DEV ; coupés : rien d'écrit ni d'envoyé) :
--   Features.GiftPreview : aperçu du cadeau du jour, une fois par profil (champ GiftPreview). Au chargement, un profil qui
--     a déjà exposé (présentoir occupé, tuto fini ou passé l'étape DisplayItem) est noté 0, jamais montré. Sinon, à chaque
--     compte (Tick) : dès qu'un présentoir est occupé, le message part au plus tôt Rewards.Preview.Delay s après, quand le
--     tuto a passé l'étape DisplayItem (attribut TutorialStep hors de 1 à DisplayItem), au plus tard MaxWait s après. Texte
--     (previewMessage) : cadeau du prochain jour à réclamer pour ce joueur (dailyStatus, aujourd'hui, ou demain s'il est
--     déjà pris), « Now » / « AfterTutorial » (DailyAfterTutorial) / « Tomorrow » / « Soon » (minuit UTC proche) ;
--   Features.HeistSecuredEvent : événement HeistSecured (TelemetryService.LogEvent) à chaque objet de magasin PNJ rangé
--     (UnboxService.OnItemStowed, StoreId sans « Truck_ »), champs Day (jours UTC depuis FirstSeenAt, posé au 1er
--     chargement), Zone (de l'objet), Gift (ClaimedThisSession, ClaimedEarlier, NotClaimed) ;
--   Features.HeistZoneReference : zone de référence des colis offerts (Box, ZoneBox : J2, J4, J7, paliers 15 et 60 min,
--     coffre) = BestHeistZone du profil (record noté par UnboxService ; 0 : zone 1), initialisé une fois au chargement
--     d'un profil sans le champ (initHeistZone : objets AntiTheft, sinon ZonesReached, sinon 0) ; coupé : bestZone.
-- Cantin 12/12 (Features.FirstHeistEvent / FirstHeistEventDev ; coupé : rien d'écrit ni d'envoyé) : événement FirstHeistZone au
--   premier objet de magasin PNJ rangé de chaque zone, une fois par profil (champ FirstHeists) ; valeur = temps de jeu
--   cumulé (TelemetryService.GetPlaySeconds) ; champs Zone, Rebirths, Origin (New, Old). Règles, exclusions, reconnexion,
--   renaissance et anciens profils : section « premier braquage réussi par zone » plus bas.
--
-- Cantin 22/12 (Features.TomorrowGift / …Dev) : « Tomorrow: Zone 3 item! », une fois par profil (TomorrowTold), dès que le J1 est
--   réclamable (checkTomorrow ; textes : Rewards.Preview). Coupé : rien d'écrit ni d'envoyé.
--
-- API (côté serveur) :
--   RewardService.NextGiftText(player) -> string?
--       22/12 : le cadeau du prochain jour UTC pour ce joueur, pour la notification DailyReady ; nil : tuto pas fini.
--   RewardService.GetDay() -> number
--       Jour UTC du serveur (os.time() // 86400, plus le décalage du test Studio).
--   RewardService.GetState(player) -> State?
--       { Day, DailyClaimed, PlaySeconds, PlayClaimed = { minutes… }, WeeklyOn, WeeklyDays, WeeklyClaimed } ;
--       nil si le profil n'est pas chargé.
--       Pour les bancs d'essai et la barre de commande.
--   RewardService.Grant(player, reward, source, sku, mark) -> boolean
--       11/12 : une récompense donnée comme une réclamation (claim), pour GroupGiftService (cadeau du groupe).
-- 11/12 (Features.DailyJ2OGTitle) : J2 du calendrier donne en plus le titre OG (TitleOG du profil), noté avec le jour ;
--   PlayerTitleService.Republish remet les titres possédés tout de suite.
--
-- Tester dans Studio (barre de commande serveur ; hors de Studio, l'attribut n'est pas écouté) :
--   workspace:SetAttribute("RewardTest", "days 1")            avance l'horloge des récompenses d'un jour
--                                                             (tout le serveur ; « days 2 » : un jour manqué)
--   workspace:SetAttribute("RewardTest", "play <joueur> 900") ajoute 15 min de jeu à sa journée
--   workspace:SetAttribute("RewardTest", "reset <joueur>")    remet ses récompenses à zéro
--   workspace:SetAttribute("RewardTest", "weekly <joueur> 4") pose 4 jours comptés cette semaine (coffre allumé)
--   workspace:SetAttribute("WeeklyChestTest", true)           allume le coffre hebdomadaire

local HttpService = game:GetService("HttpService") -- L-788 : Id de l'objet fixe
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Cosmetics = require(Shared.Config.Cosmetics)
local Features = require(Shared.Config.Features)
local Formulas = require(Shared.Config.Formulas) -- L-788 : revenu de l'objet fixe
local Items = require(Shared.Config.Items)
local Mutations = require(Shared.Config.Mutations)
local ProductIds = require(Shared.Config.ProductIds) -- L-549 : IsDev (Features.RewardsRealGainDev)
local Rarities = require(Shared.Config.Rarities)
local Rewards = require(Shared.Config.Rewards)
local Telemetry = require(Shared.Config.Telemetry) -- a598 : HeistDayCap
local Tutorial = require(Shared.Config.Tutorial) -- a598 : numéro de l'étape DisplayItem
local Zones = require(Shared.Config.Zones)
local ZoneBoxOdds = require(Shared.ZoneBoxOdds)
local Format = require(Shared.Format)
local Net = require(Shared.Net.Net)
local ProfileTypes = require(Shared.Types.Profile)

local DataService = require(script.Parent.DataService)
local DisplayService = require(script.Parent.DisplayService)
local MonetizationService = require(script.Parent.MonetizationService)
local TelemetryService = require(script.Parent.TelemetryService)
local UnboxService = require(script.Parent.UnboxService)

-- a440 (Features.ZoneBoxEverywhere) : chargé s'il est là ; absent (faux arbres des bancs plus anciens) : coupé.
local ZoneBoxEverywhere: any = (function(): any
	local ok, result = pcall(function(): any
		return require(Shared.ZoneBoxEverywhere)
	end)
	return if ok and type(result) == "table" then result else nil
end)()

type Data = ProfileTypes.Data
type RewardsData = ProfileTypes.Rewards
type Reward = Rewards.Reward
type WeeklyData = ProfileTypes.WeeklyRewards
type Source = "Daily" | "Playtime" | "Weekly" | "Group" -- Group : GroupGiftService (RewardService.Grant)

export type State = {
	Day: number, -- jour du calendrier d'aujourd'hui (1 à 7)
	DailyClaimed: boolean,
	DailyLocked: boolean, -- a286 : tuto pas fini, le jour ne se réclame pas (Rewards.DailyAfterTutorial)
	PlaySeconds: number,
	PlayClaimed: { number }, -- minutes des paliers réclamés aujourd'hui, dans l'ordre de Config/Rewards
	WeeklyOn: boolean, -- coffre hebdomadaire allumé
	WeeklyDays: number, -- jours comptés cette semaine (0 si coupé)
	WeeklyClaimed: boolean,
}

-- Ce que ce service garde d'un joueur présent.
type Session = {
	lastClock: number, -- os.clock() du dernier compte du temps de jeu
	preview: boolean?, -- a598 : aperçu du cadeau à montrer dans cette session (GiftPreview absent du profil)
	displayAt: number?, -- a598 : os.clock() où un présentoir occupé a été vu (aperçu en attente)
	tomorrow: boolean?, -- 22/12 : « Tomorrow: … » à montrer (TomorrowTold absent du profil)
	tomorrowAt: number?, -- 22/12 : os.clock() où le J1 a été vu réclamable
	dailyClaimed: boolean?, -- a598 : cadeau du jour réclamé dans cette session (HeistSecured, champ Gift)
}

local DAY = Rewards.DayLength
local ATTRIBUTES = Rewards.Attributes
local WEEKLY = Rewards.Weekly
local MESSAGES = Rewards.Messages
local IS_STUDIO = RunService:IsStudio()
-- V0 proposé, absent du doc : écart (s) au-delà duquel RewardDayEndsAt et RewardPlayStart sont réécrits
-- (ils dérivent d'une fraction de seconde à chaque compte, sans que le client ait besoin de le savoir).
local DRIFT = 1.5
local PREVIEW = Rewards.Preview -- a598
-- a598 : numéro de l'étape DisplayItem du tuto (Config/Tutorial.Steps ; 5).
local DISPLAY_STEP: number = (function(): number
	for _, step in Tutorial.Steps do
		if step.Id == "DisplayItem" then
			return step.Index
		end
	end
	return 5
end)()
local TUTORIAL_STEP_ATTRIBUTE = "TutorialStep" -- a598 : posé par TutorialService (étape envoyée, 0 à la fin)

local RewardService = {}
-- Après MonetizationService (150), dont il appelle AddCashBoost, et TelemetryService (210) : rien ne
-- dépend de l'ordre (appels en jeu seulement), V0.
RewardService.Priority = 220
-- 11/12 (Features.PromiseFixes ; sur la table du module) : Shared/PromiseFixes s'il est là ; absent (bancs à liste de
-- modules fixe) : coupé, le code d'avant.
RewardService.Promise = (function(): any
	local ok, result = pcall(function(): any
		return require(Shared.PromiseFixes)
	end)
	return if ok and type(result) == "table" then result else nil
end)()

local sessions: { [Player]: Session } = {}
local clockOffset = 0 -- secondes ajoutées à os.time() (test Studio « days »)
local warned: { [string]: boolean } = {}

------------------------------------------------------------------------------
-- Outils
------------------------------------------------------------------------------

local function log(message: string)
	if IS_STUDIO then
		print(`[RewardService] {message}`)
	end
end

local function warnOnce(key: string, message: string)
	if not warned[key] then
		warned[key] = true
		warn(`[RewardService] {message}`)
	end
end

local function notify(player: Player, message: string, kind: string)
	local ok, err = pcall(function()
		Net.Server.Notify:Fire(player, message, kind)
	end)
	if not ok then
		warn(`[RewardService] Notify vers {player.Name} : {err}`)
	end
end

local function now(): number
	return os.time() + clockOffset
end

local function today(): number
	return now() // DAY
end

local function finite(value: any): number
	return if type(value) == "number" and value == value and math.abs(value) < math.huge then value else 0
end

-- Tables v8 du profil ; nil (avertissement une fois) si elles sont abîmées (la migration v8 les répare).
local function rewardsOf(player: Player, data: Data?): RewardsData?
	local rewards = if data then (data :: any).Rewards else nil
	if type(rewards) ~= "table" or type(rewards.Daily) ~= "table" or type(rewards.Playtime) ~= "table" or type(rewards.Playtime.Claimed) ~= "table" then
		if data ~= nil then
			warnOnce(`rewards:{player.UserId}`, `{player.Name} : Rewards illisible dans le profil, récompenses coupées pour lui`)
		end
		return nil
	end
	return rewards
end

-- Jour du calendrier à réclamer le jour UTC `day` (1 à 7), et s'il est déjà réclamé (voir l'en-tête).
local function dailyStatus(daily: ProfileTypes.DailyRewards, day: number): (number, boolean)
	local count = #Rewards.Daily
	local streak = math.clamp(math.floor(finite(daily.Streak)), 0, count)
	local last = math.floor(finite(daily.LastDay))
	if streak >= 1 and last > 0 and last >= day then
		return streak, true
	end
	local base = 0
	if last > 0 and streak < count then
		local missed = math.max(0, day - last - 1)
		base = math.max(0, streak - missed * Rewards.BackPerMissedDay)
	end
	return base + 1, false
end

-- 22/12 (Features.MoneyFixes2212 / MoneyFixes2212Dev) : lu à chaque appel ; module absent d'un banc : coupé, comme avant.
local function moneyFixes(): boolean
	local ok, on = pcall(function(): any
		return (require :: any)(Shared.LiveFeatures).On("MoneyFixes2212")
	end)
	return ok and on == true
end

-- Un autre jour UTC : le temps de jeu et ses paliers repartent à zéro. true si c'est fait. 22/12 (MoneyFixes2212) : pas si le
-- profil est déjà au lendemain (horloge de ce serveur en retard) ; plus loin que demain : profil abîmé, remis à zéro.
local function rollover(playtime: ProfileTypes.PlaytimeRewards, day: number): boolean
	local stored: any = playtime.Day
	if stored == day or (type(stored) == "number" and stored > day and stored <= day + 1 and moneyFixes()) then
		return false
	end
	playtime.Day = day
	playtime.Seconds = 0
	playtime.Claimed = {}
	return true
end

-- Compte le temps de jeu écoulé depuis le dernier compte (jour UTC en cours). Sans yield.
local function accrue(player: Player)
	local session = sessions[player]
	local rewards = rewardsOf(player, DataService.Get(player))
	if session == nil or rewards == nil then
		return
	end
	local clock = os.clock()
	local elapsed = math.max(0, clock - session.lastClock)
	session.lastClock = clock
	local playtime = rewards.Playtime
	rollover(playtime, today())
	playtime.Seconds = finite(playtime.Seconds) + elapsed
end

local function claimedList(playtime: ProfileTypes.PlaytimeRewards): { number }
	local list: { number } = {}
	for _, tier in Rewards.Playtime do
		if playtime.Claimed[tostring(tier.Minutes)] ~= nil then
			table.insert(list, tier.Minutes)
		end
	end
	return list
end

-- Coffre hebdomadaire allumé : Features.WeeklyChest, ou en Studio l'attribut de test du Workspace.
local function weeklyOn(): boolean
	return Features.WeeklyChest or (IS_STUDIO and Workspace:GetAttribute(WEEKLY.TestAttribute) == true)
end

local function weekOf(day: number): number
	return (day + WEEKLY.MondayOffset) // 7
end

-- Rewards.Weekly du profil, créé ou réparé s'il manque ou s'il est abîmé (champ facultatif).
local function weeklyOf(rewards: RewardsData): WeeklyData
	local weekly: any = (rewards :: any).Weekly
	if type(weekly) ~= "table" then
		weekly = {}
		rewards.Weekly = weekly
	end
	for _, field in { "Week", "Days", "LastDay", "ClaimedWeek" } do
		weekly[field] = math.floor(finite(weekly[field]))
	end
	return weekly :: WeeklyData
end

-- Compte le jour UTC `day` pour sa semaine (une fois par jour ; une autre semaine repart de zéro). Renvoie
-- (semaine, jours comptés, réclamé cette semaine). Sans yield.
local function touchWeek(rewards: RewardsData, day: number): (number, number, boolean)
	local weekly = weeklyOf(rewards)
	local week = weekOf(day)
	if weekly.Week ~= week then
		weekly.Week = week
		weekly.Days = 0
		weekly.LastDay = 0
	end
	if day > weekly.LastDay then -- horloge qui recule : rien de compté deux fois
		weekly.Days = math.min(weekly.Days + 1, 7)
		weekly.LastDay = day
	end
	return week, weekly.Days, weekly.ClaimedWeek == week
end

local function setAttribute(player: Player, name: string, value: any)
	if player.Parent == Players and player:GetAttribute(name) ~= value then
		player:SetAttribute(name, value)
	end
end

-- Heure serveur, réécrite seulement si elle s'écarte de plus de DRIFT s de celle déjà posée.
local function setTime(player: Player, name: string, value: number)
	local current = player:GetAttribute(name)
	if type(current) ~= "number" or math.abs(current - value) > DRIFT then
		setAttribute(player, name, value)
	end
end

-- a286 (L-224 point 3, Rewards.DailyAfterTutorial) : récompense du jour bloquée tant que le tuto n'est pas fini. Profil
-- sans tuto (ancien format) : pas bloqué.
local function dailyLocked(data: Data?): boolean
	if Rewards.DailyAfterTutorial ~= true or data == nil then
		return false
	end
	local tutorial = data.Tutorial
	return type(tutorial) == "table" and tutorial.Done ~= true
end

-- « X min de revenus » (V0 3.3) : revenu actuel bonus compris, au moins MinCashPerMinute $ par minute.
-- Décision n° 4 de Cantin (13/12, Features.RewardIncomeNoTemp) : sans les multiplicateurs temporaires (boost ×2 argent,
-- événement live, admin abuse : MonetizationService.GetRewardTemporary, 1 coupé), comme le hors ligne ; publish (L-549) suit.
local function cashAmount(player: Player, minutes: number): number
	local income = finite(DisplayService.GetIncome(player)) * finite(DisplayService.GetGlobalMultiplier(player)) / MonetizationService.GetRewardTemporary(player)
	return math.floor(math.max(math.max(income, 0) * 60 * minutes, Rewards.MinCashPerMinute * minutes))
end

-- L-549 (Features.RewardsRealGain / RewardsRealGainDev) : vrai gain des jours d'argent dans UI_Rewards (attributs
-- RewardDayCash<N>, publish).
local function realGainOn(): boolean
	return Features.RewardsRealGain == true or (Features.RewardsRealGainDev == true and ProductIds.IsDev == true)
end

-- Cantin 12/12 : définie plus bas (zone de référence des colis offerts), lue par publish.
local referenceZone: (Data) -> number

-- Remet les attributs du joueur d'accord avec son profil.
local function publish(player: Player)
	local rewards = rewardsOf(player, DataService.Get(player))
	if rewards == nil then
		return
	end
	local day = today()
	rollover(rewards.Playtime, day)
	local calendarDay, claimed = dailyStatus(rewards.Daily, day)
	local serverNow = Workspace:GetServerTimeNow()
	setAttribute(player, ATTRIBUTES.Day, calendarDay)
	setAttribute(player, ATTRIBUTES.DailyClaimed, claimed)
	setAttribute(player, ATTRIBUTES.DailyLocked, if dailyLocked(DataService.Get(player)) then true else nil) -- a286
	-- L-549 : la somme de chaque jour d'argent par cashAmount, le calcul même du versement (give), au revenu de ce compte ;
	-- coupé : aucun attribut.
	local realGain = realGainOn()
	for index, reward in Rewards.Daily do
		if reward.Kind == "Cash" then
			setAttribute(player, ATTRIBUTES.DayCash .. index, if realGain then cashAmount(player, reward.Minutes or 0) else nil)
		end
	end
	setTime(player, ATTRIBUTES.DayEndsAt, serverNow + (DAY - now() % DAY))
	setTime(player, ATTRIBUTES.PlayStart, serverNow - finite(rewards.Playtime.Seconds))
	local list: { string } = {}
	for _, minutes in claimedList(rewards.Playtime) do
		table.insert(list, tostring(minutes))
	end
	setAttribute(player, ATTRIBUTES.PlayClaimed, table.concat(list, ","))
	-- Cantin 12/12 : zone de référence, pour que la case des paliers de 45 et 60 min écrive la zone réelle du tirage.
	local profile = DataService.Get(player)
	setAttribute(player, ATTRIBUTES.RefZone, if profile then referenceZone(profile) else nil)
	if weeklyOn() then
		local week, weekDays, weekClaimed = touchWeek(rewards, day)
		setAttribute(player, ATTRIBUTES.WeeklyDays, weekDays)
		setAttribute(player, ATTRIBUTES.WeeklyClaimed, weekClaimed)
		setTime(player, ATTRIBUTES.WeekEndsAt, serverNow + ((week + 1) * 7 - WEEKLY.MondayOffset) * DAY - now())
	else
		setAttribute(player, ATTRIBUTES.WeeklyDays, nil)
		setAttribute(player, ATTRIBUTES.WeeklyClaimed, nil)
		setAttribute(player, ATTRIBUTES.WeekEndsAt, nil)
	end
end

-- Zone des colis offerts : la plus haute parmi les objets du joueur (zone du catalogue, sinon celle de
-- l'objet : le Secret), zone 1 sans objet (V0 3.3).
local function bestZone(data: Data): number
	local best = 1
	local items = (data :: any).Items
	if type(items) ~= "table" then
		return best
	end
	for _, entry in items do
		local def = if type(entry) == "table" then Items.ById[entry.Id] else nil
		if def then
			local zone = def.Zone or entry.Zone
			if type(zone) == "number" and Zones[zone] ~= nil and zone > best then
				best = zone
			end
		end
	end
	return best
end

-- a598 : interrupteurs (X partout, XDev dans le jeu DEV), lus à chaque usage (Shared/LiveFeatures peut les changer).
local function switchOn(name: string): boolean
	local features: any = Features
	return features[name] == true or (features[name .. "Dev"] == true and ProductIds.IsDev == true)
end

-- a598 (Features.HeistZoneReference) : zone de référence des colis offerts = BestHeistZone du profil (record des
-- braquages, UnboxService ; 0 = aucun : zone 1), bornée aux zones de Config/Zones. Coupé, ou profil sans le champ (d'avant
-- a598, transition à choisir par Cantin) : bestZone, la plus haute zone des objets possédés, comme avant.
function referenceZone(data: Data): number
	local best = (data :: any).BestHeistZone
	if type(best) ~= "number" or best ~= best or not switchOn("HeistZoneReference") then
		return bestZone(data)
	end
	local zone = math.max(1, math.floor(best))
	while zone > 1 and Zones[zone] == nil do
		zone -= 1
	end
	return zone
end

------------------------------------------------------------------------------
-- Réclamations
------------------------------------------------------------------------------

-- a309 : l'ouverture d'un colis de zone offert, lancée après la note de la réclamation (claim).
-- 01/12 (Cantin : « les colis [offerts], ça soit exactement comme dans la zone où est le colis » ; Features.GiftStoreReveal,
-- ou GiftStoreRevealDev dans le jeu DEV) : l'ouverture du colis de zone offert montre « ×N LUCK » et « 1 IN N » à l'échelle
-- de la zone de son tirage (Shared/ZoneLuckScale), comme un colis de rayon de cette zone ; luck de départ ×1 (contenu à
-- chances fixes, Shared/ZoneBoxOdds), comme le colis de la roue (WheelService.giftShow). Coupé, ou échelle coupée : nil.
local function giftShow(zone: number?): any
	if not (Features.GiftStoreReveal == true or (Features.GiftStoreRevealDev == true and ProductIds.IsDev == true)) then
		return nil
	end
	local scaleZone: number? = nil
	local module = Shared:FindFirstChild("ZoneLuckScale")
	if module and zone ~= nil then
		local ok, value = pcall(function(): any
			local ZoneLuckScale = require(module :: any) :: any
			return if ZoneLuckScale.on() then ZoneLuckScale.zone(zone) else nil
		end)
		scaleZone = if ok and type(value) == "number" then value else nil
	end
	return { Luck = 1, ScaleZone = scaleZone }
end

type Reveal = { itemId: string, startRarity: string, chance: number, effect: string?, tagZone: number?, zone: number?, weight: number? } -- a517 : tagZone ; 01/12 : zone du tirage ; 06/12 (Features.WeightAllBoxes) : poids tiré, nil coupé

-- L-577 : un module voisin (ToolService, ShopService) ou de Config (Tools), requis au premier don d'arme seulement (les
-- bancs de ce service n'en ont pas besoin) ; nil s'il manque ou lève une erreur.
local function lazy(parent: Instance, name: string): any
	local module = parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

-- L-577 (Kind « Tool », Features.RewardsV2) : l'arme `toolId`, équipée si elle est plus forte que l'outil en main (règle de
-- la boutique d'armes, ShopService) ; déjà possédée : Rewards.ToolOwnedCash × son prix en argent. Même retour que give.
local function giveTool(player: Player, toolId: string): (boolean, string, number, Reveal?)
	local Tools = lazy(Shared.Config, "Tools")
	local ToolService = lazy(script.Parent, "ToolService")
	local tool = if Tools then Tools.ById[toolId] else nil
	if tool == nil or ToolService == nil then
		warnOnce(`tool:{toolId}`, `arme {toolId} absente de Config/Tools (ou ToolService introuvable) : récompense refusée`)
		return false, MESSAGES.Unavailable, 0, nil
	end
	-- L-645 (Features.AurasRemoved, Config/AuraMerge lu s'il est là) : prix et puissance de l'arme en jeu, compensés quand
	-- les auras sont retirées ; sinon ceux de Config/Tools, comme avant.
	local AuraMerge = lazy(Shared.Config, "AuraMerge")
	local function priceOf(def: any): number
		return if AuraMerge then AuraMerge.ToolPrice(def) else def.Price
	end
	local function powerOf(def: any): number
		return if AuraMerge then AuraMerge.ToolPower(def) else def.Power
	end
	if ToolService.Owns(player, toolId) then
		local amount = math.floor(math.max(finite(priceOf(tool)) * finite(Rewards.ToolOwnedCash), 0))
		if amount > 0 and DataService.AddCash(player, amount) == nil then
			return false, MESSAGES.Unavailable, 0, nil
		end
		return true, string.format(MESSAGES.ToolOwned, tool.DisplayName, Format.money(amount)), amount, nil
	end
	if not ToolService.Grant(player, toolId) then
		return false, MESSAGES.Unavailable, 0, nil
	end
	local equippedId = ToolService.GetEquippedId(player)
	local equipped: any = if equippedId
		then Tools.PowerSource(equippedId, function(id: string): boolean -- L-1043 : l'arme de nuit vaut la meilleure possédée
			return ToolService.Owns(player, id)
		end)
		else nil
	local equippedPower: number = if equipped ~= nil then finite(powerOf(equipped)) else -math.huge
	if finite(powerOf(tool)) > equippedPower then
		ToolService.Equip(player, toolId)
	end
	local ShopService = lazy(script.Parent, "ShopService")
	if ShopService then
		ShopService.RefreshPlayer(player) -- attribut OwnedTools (boutique d'armes)
	end
	return true, string.format(MESSAGES.Tool, tool.DisplayName), 0, nil
end

-- L-738 (Features.DailyJ2J7, règle AnyZone : J7 LegendaryAnyZone) : une zone de Config/Zones tirée au hasard, chaque zone
-- à chance égale, parmi celles qui ont au moins un objet de rareté `rarity` tirable (Items.ByZone, DrawWeight > 0), lues
-- maintenant ; nil si aucune.
local zoneRandom = Random.new()
local function anyZone(rarity: string): number?
	local candidates: { number } = {}
	for zone = 1, #Zones do
		local byRarity = Items.ByZone[zone]
		local list = if byRarity then byRarity[rarity] else nil
		if list then
			for _, item in list do
				if item.DrawWeight > 0 then
					table.insert(candidates, zone)
					break
				end
			end
		end
	end
	if #candidates == 0 then
		return nil
	end
	return candidates[zoneRandom:NextInteger(1, #candidates)]
end

-- L-788 (Kind « Item », Features.PlaytimeFixedItem) : l'objet précis `itemId`, tout de suite dans l'inventaire, sans mutation
-- ni poids tirés (son revenu est celui du catalogue), comme les objets offerts (UnboxService.GiveItem) et ceux de l'admin.
-- Même retour que give ; inventaire plein : refusé, rien de noté.
local function giveFixedItem(player: Player, data: Data, itemId: string): (boolean, string, number, Reveal?)
	local def = Items.ById[itemId]
	local items = (data :: any).Items
	if def == nil or type(items) ~= "table" then
		warnOnce(`fixedItem:{itemId}`, `objet fixe {itemId} absent de Config/Items`)
		return false, MESSAGES.Unavailable, 0, nil
	end
	local roomOk, room = pcall(DisplayService.HasInventoryRoom, player)
	if not (roomOk and room == true) then
		return false, MESSAGES.ItemsFull, 0, nil
	end
	local uid = HttpService:GenerateGUID(false)
	while items[uid] ~= nil do
		uid = HttpService:GenerateGUID(false)
	end
	items[uid] = { Id = def.Id, Source = "NPC", At = os.time(), Zone = def.Zone or 1 }
	local IndexService = lazy(script.Parent, "IndexService")
	local InventoryService = lazy(script.Parent, "InventoryService")
	if IndexService and IndexService.Discover then
		pcall(IndexService.Discover, player, def.Id)
	end
	if InventoryService and InventoryService.Refresh then
		pcall(InventoryService.Refresh, player)
	end
	local rarity = Rarities.ById[def.Rarity]
	return true, string.format(MESSAGES.Item, if rarity then rarity.DisplayName else "", def.DisplayName), 0, nil
end

-- L-904 point 1 (Features.RewardCashSpeed, Config/Rewards) : Vitesse donnée avec « X min de revenus » = X minutes de tapis du
-- joueur, le calcul même des packs de Speed (L-807) : MonetizationService.SpeedPacks.gain (gain d'une seconde de tapis : niveau
-- du tapis × gamepasses Speed, sans bulle, événement ni admin abuse, comme l'argent sans ses temporaires) et
-- Monetization.SpeedPackAmount (gain × 60 × minutes, entier). Gain illisible : 0 (l'argent seul). Sans yield.
local function speedAmount(player: Player, minutes: number): number
	local Monetization = lazy(Shared.Config, "Monetization")
	local packs = (MonetizationService :: any).SpeedPacks
	if Monetization == nil or packs == nil or type(packs.gain) ~= "function" then
		return 0
	end
	local ok, gain = pcall(packs.gain, player)
	if not ok or type(gain) ~= "number" then
		return 0
	end
	return Monetization.SpeedPackAmount(gain, minutes)
end

-- Donne `reward`. Renvoie (true, message, somme d'argent ou 0, ouverture à lancer ou nil) si c'est donné, (false,
-- raison) si rien n'est donné (la réclamation n'est alors pas notée). Sans yield.
local function give(player: Player, data: Data, reward: Reward): (boolean, string, number, Reveal?)
	local kind = reward.Kind
	if kind == "Cash" then
		local amount = cashAmount(player, reward.Minutes or 0)
		-- L-904 point 1 : la Vitesse calculée avant le versement (même instant que l'argent).
		local speed = if switchOn("RewardCashSpeed") then speedAmount(player, reward.Minutes or 0) else 0
		if DataService.AddCash(player, amount) == nil then
			return false, MESSAGES.Unavailable, 0, nil
		end
		if speed > 0 then
			-- Dans la même exécution que l'argent et la note (claim) : jamais donnée deux fois. Le message montre la Speed
			-- affichée (× trail, comme le HUD et les packs : SpeedPackMessageFix, même repli à 1), texte prêt avant le don.
			-- Refus de StatsService (absent, profil déchargé, nombre invalide) : une erreur, comme les packs ; l'argent étant déjà
			-- versé, claim note la réclamation (jamais deux fois) et prévient le joueur (PromiseFixes : RewardPartial).
			local StatsService = lazy(script.Parent, "StatsService")
			local okTrail, trail = pcall(function(): any
				return StatsService.GetTrailMultiplier(player)
			end)
			local factor = if okTrail and type(trail) == "number" and trail == trail and trail > 0 and trail < math.huge then trail else 1
			local text = string.format(MESSAGES.CashSpeed, Format.money(amount), Format.short(speed * factor))
			if StatsService == nil or StatsService.AddSpeed(player, speed) == nil then
				error(`Vitesse de la récompense refusée par StatsService (+{speed}), argent versé`)
			end
			return true, text, amount, nil
		end
		return true, string.format(MESSAGES.Cash, Format.money(amount)), amount, nil
	elseif kind == "Box" then
		local tier = reward.Tier or "Standard"
		local zone = math.max(referenceZone(data), reward.MinZone or 1) -- a598 : coupé, bestZone(data)
		local boxRarity = reward.BoxRarity
		local itemUid: string?, reason: string?, itemId: string? = nil, nil, nil
		if boxRarity then
			itemUid, reason, itemId = UnboxService.GiveBoxRarityItem(player, boxRarity, zone) -- vague 80 (a267)
		else
			itemUid, reason, itemId = UnboxService.GiveItem(player, tier, zone, reward.MinRarity)
		end
		if itemUid == nil then
			return false, if reason == "InventoryFull" then MESSAGES.ItemsFull else MESSAGES.Unavailable, 0, nil
		end
		local entry = (data :: any).Items[itemUid]
		local def = if itemId then Items.ById[itemId] else nil
		local rarity = if def then Rarities.ById[def.Rarity] else nil
		local name = if def then Mutations.ItemName(def.DisplayName, if entry then entry.Mutation else nil) else tostring(itemId)
		return true, string.format(MESSAGES.Item, if rarity then rarity.DisplayName else "", name), 0, nil
	elseif kind == "ZoneBox" then
		-- a309 (Cantin, 22/11) : colis de zone (règle Rewards.ZoneBox[Rule]) depuis la meilleure zone du joueur.
		local rule: Rewards.ZoneBoxRule? = Rewards.ZoneBox[reward.Rule or ""]
		if rule == nil then
			warnOnce(`zoneBoxRule:{tostring(reward.Rule)}`, `règle de colis de zone {tostring(reward.Rule)} absente de Config/Rewards.ZoneBox`)
			return false, MESSAGES.Unavailable, 0, nil
		end
		if rule.AnyZone == true then
			-- L-738 (Features.DailyJ2J7 : J7 LegendaryAnyZone) : zone tirée ici, puis colis de cette zone fixe.
			local zone = anyZone(rule.Rarity or "")
			if zone == nil then
				warnOnce(`anyZone:{tostring(rule.Rarity)}`, `colis {tostring(reward.Rule)} : aucune zone n'a d'objet {tostring(rule.Rarity)} tirable (Config/Items)`)
				return false, MESSAGES.Unavailable, 0, nil
			end
			local fixed: Rewards.ZoneBoxRule = { ZoneStep = 0, Zone = zone, Rarity = rule.Rarity }
			rule = fixed
		elseif rule.Rarity ~= nil then
			-- Cantin 12/12 (RareBestZone, EpicBestZone : paliers de 45 et 60 min) : toujours la vraie rareté. Zone = la zone de
			-- référence du joueur si la rareté y est tirable, sinon la première zone où elle l'est (ZoneBoxOdds.RarityZone, la même
			-- fonction que le texte de la case, RewardsController). Jamais une rareté plus basse.
			local zone = ZoneBoxOdds.RarityZone(rule.Rarity, referenceZone(data))
			if zone == nil then
				warnOnce(`zoneBoxRarity:{tostring(reward.Rule)}`, `colis {tostring(reward.Rule)} : aucune zone n'a de {rule.Rarity} (Config/Rarities.ZoneOdds)`)
				return false, MESSAGES.Unavailable, 0, nil
			end
			local fixed: Rewards.ZoneBoxRule = { ZoneStep = 0, Zone = zone, Rarity = rule.Rarity }
			rule = fixed
		end
		local itemUid, reason, itemId, gift = UnboxService.GiveZoneBoxItem(player, rule, referenceZone(data)) -- a598 : coupé, bestZone(data)
		if itemUid == nil or itemId == nil or gift == nil then
			return false, if reason == "InventoryFull" then MESSAGES.ItemsFull else MESSAGES.Unavailable, 0, nil
		end
		local entry = (data :: any).Items[itemUid]
		local mutation = if entry then entry.Mutation else nil
		local def = Items.ById[itemId]
		local rarity = if def then Rarities.ById[def.Rarity] else nil
		local name = if def then Mutations.ItemName(def.DisplayName, mutation) else tostring(itemId)
		local reveal: Reveal = { itemId = itemId, startRarity = gift.StartRarity, chance = gift.Chance, effect = gift.Effect, tagZone = gift.TagZone, zone = gift.Zone, weight = gift.Weight }
		return true, string.format(MESSAGES.Item, if rarity then rarity.DisplayName else "", name), 0, reveal
	elseif kind == "Boost" then
		local minutes = reward.Minutes or 0
		if not MonetizationService.AddCashBoost(player, minutes * 60) then
			return false, MESSAGES.Unavailable, 0, nil
		end
		return true, string.format(MESSAGES.Boost, minutes), 0, nil
	elseif kind == "Tool" then
		return giveTool(player, reward.ToolId or "")
	elseif kind == "Item" then
		return giveFixedItem(player, data, reward.ItemId or "") -- L-788
	end
	return false, MESSAGES.Unavailable, 0, nil
end

-- a440 (lot 6 du check-up a417, R13 ; Features.ZoneBoxEverywhere) : un colis d'un type (Kind « Box » avec Tier, sans
-- BoxRarity : J2, J4) devient le colis de zone de la règle Rewards.TierZoneBox[Tier] (ouvert tout de suite, comme les
-- paliers de 15 et 60 min). Coupé, type sans règle, ou colis de rareté (BoxRarity : J7, coffre de la semaine) : tel quel.
local function zoneBoxOf(reward: Reward): Reward
	if reward.Kind ~= "Box" or reward.BoxRarity ~= nil or ZoneBoxEverywhere == nil or not ZoneBoxEverywhere.Enabled() then
		return reward
	end
	local name = ZoneBoxEverywhere.RuleName(reward.Tier or "Standard")
	if name == nil then
		return reward
	end
	return { Kind = "ZoneBox", Rule = name }
end

-- Donne `reward`, puis appelle mark() (note la réclamation dans le profil), dans la même exécution.
-- Refus propre (inventaire plein…) : rien n'est noté, le joueur reçoit la raison. Erreur pendant le don :
-- noté quand même (jamais deux fois le même don), avertissement. Sans yield.
-- 11/12 (Features.PromiseFixes, Shared/PromiseFixes) : erreur pendant le don sans rien de changé dans le profil
-- (empreinte Mark) : rien n'est noté, le joueur est prévenu et peut réclamer de nouveau (RewardClaimed Gift - Error) ; don
-- passé en partie avant l'erreur : noté comme avant, jamais deux fois (Gift - ErrorPartial).
-- L-904 (relecture) : réclamation en cours par joueur. Le don ne doit pas yield ; s'il le faisait quand même (un service
-- appelé qui attend), une 2e réclamation arrivée pendant ce temps trouverait le jour pas encore noté : elle est ignorée tant
-- que la 1re n'est pas finie (jamais deux fois le même don). Sans yield, rien ne change : la 1re est finie avant la 2e.
local claiming: { [Player]: boolean } = {}

local function claimNow(player: Player, data: Data, reward: Reward, source: Source, sku: string, mark: () -> ()): boolean
	reward = zoneBoxOf(reward) -- a440
	local promise = RewardService.Promise
	local promiseOn = promise ~= nil and promise.On()
	local before = if promiseOn then promise.Mark(data) else ""
	local ok, given, message, amount, reveal = pcall(give, player, data, reward)
	if not ok and promiseOn then
		local partial = promise.Mark(data) ~= before
		promise.Event(TelemetryService, player, "RewardClaim", { `Source - {source}`, `Sku - {sku}`, `Gift - {if partial then "ErrorPartial" else "Error"}` })
		if partial then
			warn(`[RewardService] erreur pendant le don de {source} ({given}) après un début de don : réclamation notée (jamais deux fois), à compenser à la main si quelque chose manque`)
			mark()
			notify(player, promise.Messages.RewardPartial, "Warning")
			publish(player)
			return true
		end
		warn(`[RewardService] erreur pendant le don de {source} ({given}) : rien donné, réclamation pas notée (le joueur peut réessayer)`)
		notify(player, promise.Messages.RewardRetry, "Warning")
		publish(player)
		return false
	elseif not ok then
		warn(`[RewardService] {player.Name} : erreur pendant le don de {sku} ({given}) : réclamation notée quand même, à compenser à la main si rien n'est arrivé`)
		mark()
		publish(player)
		return true
	end
	if not given then
		log(`{player.Name} : {sku} refusé ({message})`)
		-- L-842 (Features.InventoryFullAlert) : inventaire plein, genre « InventoryFull » (alerte du client).
		notify(player, message, if message == MESSAGES.ItemsFull then require(Shared.InventoryFullAlert).KindFor("Warning") else "Warning")
		publish(player)
		return false
	end
	mark()
	-- Télémétrie juste après AddCash, sans yield (le solde est lu à l'appel).
	if amount > 0 then
		TelemetryService.LogEconomy(player, if source == "Daily" then "DailyReward" elseif source == "Weekly" then "WeeklyReward" else "PlaytimeReward", amount, sku)
	end
	TelemetryService.LogEvent(player, "RewardClaim", { `Source - {source}`, `Sku - {sku}`, `Gift - {reward.Kind}` })
	log(`{player.Name} : {sku} réclamé ({message})`)
	if reveal then
		-- a309 : colis de zone ouvert tout de suite, scène de la caisse exclusive (MonetizationService.StartGiftReveal),
		-- après le don et hors de son exécution sans yield, comme la caisse. Scène lancée : l'objet montré n'a pas de
		-- message (a297) ; pas de scène (hors zone safe, coupée…) : le message tout de suite.
		local shown: Reveal = reveal
		task.defer(function()
			local show = giftShow(shown.zone) -- 01/12 (Features.GiftStoreReveal) : nil, coupé : l'ouverture d'avant
			local ok2, started = pcall(MonetizationService.StartGiftReveal, player, shown.itemId, shown.startRarity, shown.chance, shown.effect, shown.tagZone, show, shown.weight)
			if not (ok2 and started == true) then
				notify(player, message, "Info")
			end
		end)
	else
		notify(player, message, "Info")
	end
	publish(player)
	return true
end

local function claim(player: Player, data: Data, reward: Reward, source: Source, sku: string, mark: () -> ()): boolean
	if claiming[player] then
		log(`{player.Name} : {sku} ignoré, une réclamation est déjà en cours`)
		return false
	end
	claiming[player] = true
	local ok, result = pcall(claimNow, player, data, reward, source, sku, mark)
	claiming[player] = nil
	if not ok then
		error(result :: any, 0)
	end
	return result == true
end

local function onClaimDaily(player: Player)
	local data = DataService.Get(player)
	local rewards = rewardsOf(player, data)
	if data == nil or rewards == nil then
		return
	end
	local day = today()
	local calendarDay, claimed = dailyStatus(rewards.Daily, day)
	if claimed then
		notify(player, MESSAGES.AlreadyClaimed, "Warning")
		publish(player)
		return
	end
	if dailyLocked(data) then
		notify(player, MESSAGES.TutorialFirst, "Warning") -- a286 (L-224 point 3) : tuto pas fini
		publish(player)
		return
	end
	local reward = Rewards.Daily[calendarDay]
	-- 11/12 (Features.DailyJ2OGTitle) : J2 donne en plus le titre OG, noté avec le jour (même exécution, sans yield) ; déjà
	-- possédé : rien de plus.
	local ogTitle = calendarDay == 2 and data.TitleOG ~= true and switchOn("DailyJ2OGTitle")
	local claimed = claim(player, data, reward, "Daily", `Day{calendarDay}`, function()
		rewards.Daily.Streak = calendarDay
		rewards.Daily.LastDay = day
		if ogTitle then
			data.TitleOG = true
		end
	end)
	if claimed and ogTitle then
		notify(player, MESSAGES.OGTitle, "Success")
		local titles = lazy(script.Parent, "PlayerTitleService")
		if titles and titles.Republish then
			pcall(titles.Republish, player) -- titres possédés et attributs remis tout de suite
		end
	end
	local session = sessions[player]
	if claimed and session then
		session.dailyClaimed = true -- a598 : HeistSecured (champ Gift), en mémoire seulement
	end
end

local function onClaimPlaytime(player: Player, minutes: number)
	local data = DataService.Get(player)
	local rewards = rewardsOf(player, data)
	if data == nil or rewards == nil then
		return
	end
	local tier: Rewards.PlaytimeTier? = nil
	for _, candidate in Rewards.Playtime do
		if candidate.Minutes == minutes then
			tier = candidate
		end
	end
	if tier == nil then
		log(`{player.Name} : palier de {minutes} min inconnu, ignoré`)
		return
	end
	accrue(player)
	local playtime = rewards.Playtime
	rollover(playtime, today())
	local key = tostring(minutes)
	if playtime.Claimed[key] ~= nil then
		publish(player) -- double clic : déjà donné
		return
	end
	if finite(playtime.Seconds) < minutes * 60 then
		notify(player, MESSAGES.NotYet, "Warning")
		publish(player)
		return
	end
	claim(player, data, tier.Reward, "Playtime", `Playtime{minutes}`, function()
		playtime.Claimed[key] = os.time()
	end)
end

-- Aura ou trail exclusif de la semaine `week` (Weekly.Exclusives[date du lundi]), s'il y en a un. CosmeticService
-- n'est requis qu'ici (liste vide en V0). Une erreur est écrite ; l'objet du coffre reste donné.
local function grantExclusive(player: Player, week: number)
	local monday = os.date("!%Y-%m-%d", (week * 7 - WEEKLY.MondayOffset) * DAY)
	local cosmeticId = WEEKLY.Exclusives[monday]
	if cosmeticId == nil then
		return
	end
	local def = Cosmetics.ById[cosmeticId]
	-- L-645 (Features.AurasRemoved, Config/AuraMerge) : une aura exclusive est remplacée par son prix en argent.
	local AuraMerge = lazy(Shared.Config, "AuraMerge")
	local cash: number? = if AuraMerge then AuraMerge.AuraCash(cosmeticId) else nil
	if cash ~= nil then
		if cash > 0 and DataService.AddCash(player, cash) == nil then
			warn(`[RewardService] {player.Name} : {cash} $ (à la place de l'aura exclusive {cosmeticId}) pas versés`)
			return
		end
		notify(player, string.format(MESSAGES.WeeklyExclusive, Format.money(cash)), "Info")
		return
	end
	local ok, granted = pcall(function(): boolean
		-- require dynamique : CosmeticService n'est chargé que si un exclusif existe (aucun en V0)
		return (require :: any)(script.Parent:FindFirstChild("CosmeticService")).Grant(player, cosmeticId)
	end)
	if not ok or granted ~= true or def == nil then
		warn(`[RewardService] {player.Name} : exclusif {cosmeticId} de la semaine du {monday} pas donné ({tostring(granted)})`)
		return
	end
	notify(player, string.format(MESSAGES.WeeklyExclusive, def.DisplayName), "Info")
end

local function onClaimWeekly(player: Player)
	if not weeklyOn() then
		return -- coupé : rien ne change en jeu
	end
	local data = DataService.Get(player)
	local rewards = rewardsOf(player, data)
	if data == nil or rewards == nil then
		return
	end
	local week, weekDays, weekClaimed = touchWeek(rewards, today())
	if weekClaimed then
		notify(player, MESSAGES.WeeklyAlreadyClaimed, "Warning")
		publish(player)
		return
	end
	if weekDays < WEEKLY.DaysNeeded then
		notify(player, string.format(MESSAGES.WeeklyNotYet, WEEKLY.DaysNeeded), "Warning")
		publish(player)
		return
	end
	claim(player, data, WEEKLY.Reward, "Weekly", `Week{week}`, function()
		weeklyOf(rewards).ClaimedWeek = week
		grantExclusive(player, week)
	end)
end

------------------------------------------------------------------------------
-- Joueurs, horloge
------------------------------------------------------------------------------

------------------------------------------------------------------------------
-- a598 : aperçu du cadeau du jour, braquage réussi (HeistSecured), zone de référence
------------------------------------------------------------------------------

-- Le cadeau `reward` en anglais, comme RewardsController.describe (Rewards.Texts) ; argent : la somme que ClaimDaily
-- verserait maintenant (cashAmount, comme les attributs RewardDayCash<N> de L-549). Un colis de type passe d'abord par
-- zoneBoxOf (a440), comme à la réclamation.
local function describeGift(player: Player, reward: Reward): string
	local texts = Rewards.Texts
	local gift = zoneBoxOf(reward)
	local kind = gift.Kind
	if kind == "Cash" then
		return string.format(texts.Cash, Format.money(cashAmount(player, gift.Minutes or 0)))
	elseif kind == "Boost" then
		return string.format(texts.Boost, gift.Minutes or 0)
	elseif kind == "Box" then
		local floorId = gift.BoxRarity or gift.MinRarity
		local floor = if floorId then Rarities.ById[floorId] else nil
		if floor then
			return string.format(texts.BoxFloor, floor.DisplayName)
		end
		return texts.Box[gift.Tier or "Standard"] or texts.BoxDefault
	elseif kind == "ZoneBox" then
		return texts.ZoneBox[gift.Rule or ""] or texts.BoxDefault
	elseif kind == "Item" then
		local def = Items.ById[gift.ItemId or ""] -- L-788 : même texte que la case (RewardsController.describe)
		local income = if def then Formulas.ItemIncome(def.Id) else nil
		-- L-904 (Features.DailyDragonEgg) : sur une ligne dans le message (« Dragon Egg (4.2B/s) ») ; coupé : comme avant.
		local format = if Rewards.DragonEgg then texts.ItemLine else texts.Item
		return if def and income then string.format(format, def.DisplayName, Format.short(income)) else texts.BoxDefault
	elseif kind == "Tool" then
		local Tools = lazy(Shared.Config, "Tools")
		local tool = if Tools then Tools.ById[gift.ToolId or ""] else nil
		return if tool then string.format(texts.Tool, tool.DisplayName) else texts.BoxDefault
	end
	return texts.BoxDefault
end

-- Texte de l'aperçu (voir Config/Rewards.Preview) : le prochain cadeau à réclamer pour ce joueur et quand.
local function previewMessage(player: Player, data: Data, rewards: RewardsData): string
	local day = today()
	local messages = PREVIEW.Messages
	local calendarDay, claimed = dailyStatus(rewards.Daily, day)
	if not claimed then
		local name = describeGift(player, Rewards.Daily[calendarDay])
		return string.format(if dailyLocked(data) then messages.AfterTutorial else messages.Now, name)
	end
	-- Déjà réclamé aujourd'hui : le jour réclamable demain (même règle, un jour plus tard : suivant, ou J1 après J7).
	local nextDay = dailyStatus(rewards.Daily, day + 1)
	local name = describeGift(player, Rewards.Daily[nextDay])
	local remaining = DAY - now() % DAY -- secondes avant minuit UTC
	if remaining >= PREVIEW.TomorrowMinHours * 3600 then
		return string.format(messages.Tomorrow, name)
	end
	local wait = if remaining >= 3600
		then string.format(PREVIEW.Hours, math.ceil(remaining / 3600))
		else string.format(PREVIEW.Minutes, math.max(1, math.ceil(remaining / 60)))
	return string.format(messages.Soon, wait, name)
end

-- Le profil a déjà exposé un objet avant l'aperçu : présentoir occupé, tuto fini ou au-delà de l'étape DisplayItem.
local function displayedBefore(data: Data): boolean
	if type(data.Display) == "table" and next(data.Display) ~= nil then
		return true
	end
	local tutorial: any = data.Tutorial
	return type(tutorial) == "table" and (tutorial.Done == true or (type(tutorial.Step) == "number" and tutorial.Step > DISPLAY_STEP))
end

-- Le tuto tient encore la main sur l'exposition (étapes 1 à DisplayItem envoyées au client).
local function tutorialHolds(player: Player): boolean
	local step = player:GetAttribute(TUTORIAL_STEP_ATTRIBUTE)
	return type(step) == "number" and step >= 1 and step <= DISPLAY_STEP
end

-- Un compte (Tick) de l'aperçu d'un joueur présent. Sans yield.
local function checkPreview(player: Player, session: Session)
	if not session.preview or not switchOn("GiftPreview") then
		return
	end
	local data = DataService.Get(player)
	local rewards = rewardsOf(player, data)
	if data == nil or rewards == nil then
		return
	end
	if (data :: any).GiftPreview ~= nil then
		session.preview = nil
		return
	end
	if session.displayAt == nil then
		if type(data.Display) ~= "table" or next(data.Display) == nil then
			return
		end
		session.displayAt = os.clock()
	end
	local waited = os.clock() - (session.displayAt :: number)
	if waited < PREVIEW.Delay or (tutorialHolds(player) and waited < PREVIEW.MaxWait) then
		return
	end
	local message = previewMessage(player, data, rewards)
	;(data :: any).GiftPreview = os.time() -- noté avant l'envoi : jamais deux fois
	session.preview = nil
	log(`{player.Name} : aperçu du cadeau « {message} »`)
	notify(player, message, "Info")
end

-- Cantin 22/12 : nom court d'un cadeau (« Zone 3 item » pour une zone fixe, sinon comme l'aperçu).
local function shortGift(player: Player, reward: Reward): string
	local gift = zoneBoxOf(reward)
	local rule: any = if gift.Kind == "ZoneBox" then Rewards.ZoneBox[gift.Rule or ""] else nil
	if rule ~= nil and type(rule.Zone) == "number" then
		return string.format(PREVIEW.ZoneItem, rule.Zone)
	end
	return describeGift(player, reward)
end

-- Un compte (Tick) : « Tomorrow: Zone 3 item! » dès que le J1 est réclamable, ou juste pris. Sans yield.
local function checkTomorrow(player: Player, session: Session)
	if not session.tomorrow or not switchOn("TomorrowGift") then
		return
	end
	local data = DataService.Get(player)
	local rewards = rewardsOf(player, data)
	if data == nil or rewards == nil or dailyLocked(data) then
		return
	end
	local step = player:GetAttribute(TUTORIAL_STEP_ATTRIBUTE)
	local calendarDay, claimed = dailyStatus(rewards.Daily, today())
	local isDay1 = if claimed then rewards.Daily.Streak == 1 else calendarDay == 1
	if not isDay1 or (type(step) == "number" and step > 0) then
		return -- un autre jour du calendrier, ou le tuto montre encore son cadeau
	end
	if session.tomorrowAt == nil then
		session.tomorrowAt = os.clock()
	end
	if os.clock() - (session.tomorrowAt :: number) < PREVIEW.TomorrowDelay then
		return
	end
	local name = shortGift(player, Rewards.Daily[2])
	local remaining = DAY - now() % DAY
	local text = if remaining >= PREVIEW.TomorrowMinHours * 3600
		then string.format(PREVIEW.TomorrowGift, name)
		else string.format(
			PREVIEW.TomorrowSoon,
			if remaining >= 3600
				then string.format(PREVIEW.Hours, math.ceil(remaining / 3600))
				else string.format(PREVIEW.Minutes, math.max(1, math.ceil(remaining / 60))),
			name
		)
	;(data :: any).TomorrowTold = os.time() -- noté avant l'envoi : jamais deux fois
	session.tomorrow = nil
	notify(player, (if claimed then "" else PREVIEW.Claim) .. text, "Info")
end

-- Jour UTC de la première visite (FirstSeenAt, posé s'il manque : maintenant, ou la plus ancienne découverte de l'Index
-- si elle est plus tôt, pour un profil d'avant le champ).
local function firstDay(data: Data): number
	local first = (data :: any).FirstSeenAt
	if type(first) ~= "number" or first ~= first then
		first = now()
		local index = (data :: any).Index
		if type(index) == "table" then
			for _, at in index do
				if type(at) == "number" and at == at and at > 0 and at < first then
					first = at
				end
			end
		end
		;(data :: any).FirstSeenAt = first
	end
	return (first :: number) // DAY
end

-- Un objet rangé (UnboxService.OnItemStowed) vient-il d'un magasin PNJ, et de quelle zone ? false pour le camion, le fourgon,
-- la Fortune Tower, la pluie (StoreId « Truck_… »), un rayon d'événement ou un StoreId inconnu ; sinon true et la zone du
-- magasin (StoreHeistService.OriginOf, comme le record d'UnboxService ; pas celle d'une étiquette). Sans StoreHeistService
-- (bancs) : true et la zone de l'objet.
local function storeZoneOf(data: Data, itemUid: string, itemId: string, storeId: string?): (boolean, number?)
	if type(storeId) ~= "string" or string.sub(storeId, 1, 6) == "Truck_" then
		return false, nil
	end
	local entry = (data :: any).Items[itemUid]
	local def = Items.ById[itemId]
	local zone = if type(entry) == "table" and type(entry.Zone) == "number" then entry.Zone elseif def then def.Zone else nil
	local StoreHeist = lazy(script.Parent, "StoreHeistService")
	if StoreHeist and type(StoreHeist.OriginOf) == "function" then
		local ok, storeZone, isEvent = pcall(StoreHeist.OriginOf, storeId)
		if ok and isEvent ~= false then
			return false, nil
		end
		if ok and type(storeZone) == "number" then
			zone = storeZone
		end
	end
	return true, zone
end

------------------------------------------------------------------------------
-- Cantin 12/12 (Features.FirstHeistEvent / FirstHeistEventDev) : premier braquage réussi par zone (FirstHeistZone)
------------------------------------------------------------------------------
-- Ce qui compte : exactement l'objet de HeistSecured, un objet sorti d'un colis du rayon d'un magasin PNJ de la zone z (et
-- pas d'un rayon d'événement), porté jusqu'à la zone safe et rangé sous antivol (UnboxService.stowItem, seul à émettre
-- OnItemStowed). Les cadeaux (calendrier, paliers, coffre, roue, quêtes, codes, cadeau du groupe), les objets de l'admin
-- (GiveItem, GiveBox), du tuto (dons) et de la boutique Robux entrent dans Items sans passer par là : jamais comptés ; le
-- camion, le fourgon, la Fortune Tower et la pluie sont écartés par storeZoneOf ; un vol à un joueur (PvP, PlayerItem) ne
-- se range pas par là. Comptent aussi (vrai objet d'un magasin rapporté par ce joueur) : l'objet tombé ramassé et rapporté,
-- celui que la police remet au dénonciateur (DisguiseService), le braquage du tuto (magasin de la zone 1, contenu imposé)
-- et le colis dont un admin a choisi le contenu (ForceNextUnbox : vrai braquage, seul le contenu change).
-- Une fois par profil et par zone : Data.FirstHeists (Types/Profile), écrit avant l'envoi, sauvegardé avec le profil (une
-- reconnexion ne renvoie rien ; seule une perte de sauvegarde ou un retour en arrière du profil, ou ResetProfile de l'admin,
-- peut faire renvoyer une zone). La renaissance garde FirstHeists (RebirthService n'y touche pas) : elle ne relance rien.
-- Anciens profils (V0) : au premier chargement avec l'interrupteur, un profil qui a déjà des braquages (Lifetime.Heists > 0,
-- compté à chaque objet rangé depuis le 07/11 ; illisible : pareil) est noté Old, avec Since = son temps de jeu ; les zones
-- déjà braquées prouvées par le profil (BestHeistZone, objets Source NPC encore sous antivol) valent -1 : rien n'est envoyé
-- pour elles. Les autres zones envoient « Origin - Old » (le premier braquage a pu être fait avant le suivi). Un profil sans
-- braquage est New (« Origin - New ») même s'il a du temps de jeu : aucun premier braquage n'a pu être manqué. Un objet rangé
-- pendant une coupure de l'interrupteur (écart entre Lifetime.Heists et FirstHeists.Heists) passe le profil en Old, de même.
-- Coupé : rien n'est lu, écrit ni envoyé.

-- Lifetime.Heists du profil (entier ≥ 0), nil s'il est illisible.
local function heistCount(data: Data): number?
	local lifetime: any = data.Lifetime
	local heists = if type(lifetime) == "table" then lifetime.Heists else nil
	if type(heists) ~= "number" or heists ~= heists or heists < 0 or heists == math.huge then
		return nil
	end
	return math.floor(heists)
end

-- Temps de jeu cumulé (s) de TelemetryService (même calcul que ZoneReached), nil s'il ne le donne pas.
local function playedOf(player: Player): number?
	local getter = (TelemetryService :: any).GetPlaySeconds
	if type(getter) ~= "function" then
		return nil
	end
	local ok, seconds = pcall(getter, player)
	if ok and type(seconds) == "number" and seconds == seconds and seconds >= 0 and seconds < math.huge then
		return math.floor(seconds)
	end
	return nil
end

-- Renaissances faites (Data.Rebirths, comme RebirthService : illisible = 0).
local function rebirthsOf(data: Data): number
	local value = (data :: any).Rebirths
	if type(value) ~= "number" or value ~= value or value < 1 or value == math.huge then
		return 0
	end
	return math.floor(value)
end

-- Zones déjà braquées que le profil prouve (record BestHeistZone, objets Source NPC encore sous antivol, sauf `skipUid`) : -1.
local function provenZones(data: Data, skipUid: string?): { [string]: number }
	local zones: { [string]: number } = {}
	local function mark(zone: any)
		if type(zone) == "number" and zone == zone and zone >= 1 and Zones[math.floor(zone)] ~= nil then
			zones[tostring(math.floor(zone))] = -1
		end
	end
	mark((data :: any).BestHeistZone)
	if type(data.Items) == "table" then
		for uid, entry in data.Items do
			if uid ~= skipUid and type(entry) == "table" and entry.Source == "NPC" and entry.AntiTheft == true then
				local def = Items.ById[entry.Id]
				mark(if type(entry.Zone) == "number" then entry.Zone elseif def then def.Zone else nil)
			end
		end
	end
	return zones
end

-- Le suivi du profil, créé ou réparé. `heists` = Lifetime.Heists avant l'objet en cours (nil : illisible) ; `skipUid` = l'objet
-- en cours de rangement (pas une preuve d'avant ; ouvert à ce moment-là, rare : interrupteur allumé en cours de session
-- avant le compte suivant, un BestHeistZone déjà monté par cet objet compte comme preuve, au plus une zone perdue). Sans yield.
local function firstHeistsOf(player: Player, data: Data, played: number, heists: number?, skipUid: string?): ProfileTypes.FirstHeists
	local track: any = (data :: any).FirstHeists
	if type(track) ~= "table" or type(track.Zones) ~= "table" then
		local old = heists == nil or heists > 0
		track = { Old = old, Since = played, Heists = heists or 0, Zones = if old then provenZones(data, skipUid) else {} }
		;(data :: any).FirstHeists = track
		log(`{player.Name} : suivi des premiers braquages ouvert ({if old then "Old" else "New"}, {played} s de jeu)`)
		return track
	end
	if type(track.Old) ~= "boolean" then
		track.Old = true
	end
	if type(track.Since) ~= "number" or track.Since ~= track.Since then
		track.Since = played
	end
	if type(track.Heists) ~= "number" or track.Heists ~= track.Heists then
		track.Heists = heists or 0
	end
	if heists ~= nil and heists > track.Heists then
		-- Objets rangés pendant une coupure de l'interrupteur : premiers braquages peut-être manqués.
		track.Old = true
		track.Since = played
		track.Heists = heists
		for key, value in provenZones(data, skipUid) do
			if track.Zones[key] == nil then
				track.Zones[key] = value
			end
		end
		log(`{player.Name} : braquages faits pendant une coupure du suivi, profil passé en Old`)
	end
	return track
end

-- Chargement du profil ou compte (Tick), interrupteur allumé : ouvre le suivi s'il manque, repère une coupure.
local function openFirstHeists(player: Player, data: Data)
	if not switchOn("FirstHeistEvent") then
		return
	end
	local played = playedOf(player)
	if played ~= nil then
		firstHeistsOf(player, data, played, heistCount(data), nil)
	end
end

-- Un objet rangé (après Lifetime.Heists + 1 d'UnboxService, même exécution) : suivi tenu à jour pour TOUT objet rangé ;
-- FirstHeistZone si c'est un objet de magasin PNJ d'une zone pas encore notée.
local function noteFirstHeist(player: Player, data: Data, itemUid: string, isStore: boolean, zone: number?)
	local played = playedOf(player)
	if played == nil then
		return
	end
	local heists = heistCount(data)
	local track = firstHeistsOf(player, data, played, if heists ~= nil then math.max(0, heists - 1) else nil, itemUid)
	if heists ~= nil and heists > track.Heists then
		track.Heists = heists
	end
	if not isStore or type(zone) ~= "number" or Zones[zone] == nil then
		return
	end
	local key = tostring(zone)
	if track.Zones[key] ~= nil then
		return
	end
	track.Zones[key] = played -- noté avant l'envoi : jamais deux fois
	local origin = if track.Old then "Old" else "New"
	TelemetryService.LogEvent(player, "FirstHeistZone", { `Zone - {key}`, `Rebirths - {rebirthsOf(data)}`, `Origin - {origin}` }, played)
end

-- UnboxService.OnItemStowed : objet rangé sous antivol ; événements HeistSecured et FirstHeistZone (objet de magasin PNJ).
local function onItemStowed(player: Player, itemUid: string, itemId: string, storeId: string?)
	local heistOn = switchOn("HeistSecuredEvent")
	local firstOn = switchOn("FirstHeistEvent")
	if not heistOn and not firstOn then
		return
	end
	local data = DataService.Get(player)
	if data == nil then
		return
	end
	local isStore, zone = storeZoneOf(data, itemUid, itemId, storeId)
	if firstOn then
		noteFirstHeist(player, data, itemUid, isStore, zone)
	end
	if not heistOn or not isStore then
		return
	end
	local rewards = rewardsOf(player, data)
	local days = math.max(0, today() - firstDay(data))
	local cap = Telemetry.HeistDayCap
	local dayText = if days >= cap then `{cap}+` else tostring(days)
	local session = sessions[player]
	local gift = "NotClaimed"
	if session and session.dailyClaimed then
		gift = "ClaimedThisSession"
	elseif rewards and select(2, dailyStatus(rewards.Daily, today())) then
		gift = "ClaimedEarlier"
	end
	TelemetryService.LogEvent(player, "HeistSecured", { `Day - {dayText}`, `Zone - {tostring(zone)}`, `Gift - {gift}` })
end

-- Plus haute zone d'une table [« 3 »] = … (ZonesReached), 0 sans zone connue.
local function highestKeyZone(map: any): number
	local best = 0
	if type(map) == "table" then
		for key in map do
			local zone = tonumber(key)
			if zone and Zones[zone] ~= nil and zone > best then
				best = zone
			end
		end
	end
	return best
end

-- a598 (Features.HeistZoneReference ; transition validée par Cantin le 02/12) : initialisation UNIQUE de BestHeistZone
-- pour un profil qui n'a pas encore le champ ; ensuite, seul le record d'UnboxService (objet de magasin PNJ rapporté) le
-- fait monter. Preuves, dans l'ordre :
--   1. AntiTheft : la plus haute zone des objets Source « NPC » marqués AntiTheft (posé seulement au rangement d'un objet
--      braqué, UnboxService ; jamais par un cadeau, la caisse ou l'admin ; le poids n'est pas une preuve : ItemWeight.Migrate
--      pèse tous les objets au chargement) ;
--   2. ZonesReached : aucun objet AntiTheft mais des braquages comptés (Lifetime.Heists > 0), ou un compteur illisible : la
--      plus haute zone atteinte (télémétrie ZoneReached ; aucune : 0, la zone 1) ;
--   3. NoHeist : Lifetime.Heists = 0 : 0 (aucun braquage, référence zone 1).
-- Lifetime.Heists absent du profil brut n'est pas visible ici : Profile:Reconcile (DataService) l'a déjà rempli à 0 ; le
-- compteur existe depuis le 07/11 et tous les profils DEV et TEST sont plus récents. Une ligne dans la sortie dit la preuve.
-- APPROXIMATION HISTORIQUE : un objet sauvegardé ne garde ni StoreId ni origine ; un ancien objet AntiTheft rapporté d'un
-- camion ou du fourgon (zone de l'étiquette) ne se distingue pas d'un objet de magasin, et ZonesReached dit où le joueur
-- est allé, pas d'où il a rapporté. Après cette initialisation, seul le vrai magasin d'origine compte (UnboxService).
local function initHeistZone(player: Player, data: Data)
	local best, proof = 0, "NoHeist"
	if type(data.Items) == "table" then
		for _, entry in data.Items do
			if type(entry) == "table" and entry.Source == "NPC" and entry.AntiTheft == true then
				local def = Items.ById[entry.Id]
				local zone = if type(entry.Zone) == "number" then entry.Zone elseif def then def.Zone else nil
				if type(zone) == "number" and Zones[zone] ~= nil then
					proof = "AntiTheft"
					best = math.max(best, zone)
				end
			end
		end
	end
	if proof ~= "AntiTheft" then
		local lifetime: any = data.Lifetime
		local heists = if type(lifetime) == "table" then lifetime.Heists else nil
		if type(heists) ~= "number" or heists ~= heists or heists > 0 then
			proof = "ZonesReached"
			best = highestKeyZone((data :: any).ZonesReached)
		end
	end
	;(data :: any).BestHeistZone = best
	print(`[RewardService] {player.Name} : BestHeistZone initialisé à {best} (preuve : {proof})`)
end

local function onProfileLoaded(player: Player)
	local data = DataService.Get(player)
	if data == nil then
		return
	end
	local session: Session = { lastClock = os.clock() }
	sessions[player] = session
	-- a598 : champs facultatifs, seulement interrupteur allumé.
	if switchOn("HeistSecuredEvent") then
		firstDay(data)
	end
	openFirstHeists(player, data) -- Cantin 12/12 (FirstHeistEvent)
	if switchOn("HeistZoneReference") and (data :: any).BestHeistZone == nil then
		initHeistZone(player, data)
	end
	if switchOn("GiftPreview") and (data :: any).GiftPreview == nil then
		if displayedBefore(data) then
			(data :: any).GiftPreview = 0 -- déjà exposé avant l'aperçu : jamais montré
		else
			session.preview = true
		end
	end
	if switchOn("TomorrowGift") and (data :: any).TomorrowTold == nil then
		session.tomorrow = true
	end
	publish(player)
end

-- Départ : dernier compte du temps de jeu (DataService écrit le profil juste après).
local function onProfileReleasing(player: Player)
	accrue(player)
	sessions[player] = nil
end

local function tick()
	for player in sessions do
		if DataService.Get(player) == nil then
			sessions[player] = nil
			continue
		end
		accrue(player)
		publish(player)
		local session = sessions[player]
		if session and session.preview then
			checkPreview(player, session) -- a598
		end
		if session and session.tomorrow then
			checkTomorrow(player, session) -- Cantin 22/12
		end
		local data = DataService.Get(player)
		if data and (data :: any).FirstHeists == nil then
			openFirstHeists(player, data) -- Cantin 12/12 : FirstHeistEvent allumé en cours de session
		end
	end
end

------------------------------------------------------------------------------
-- Crochet de test (Studio seulement)
------------------------------------------------------------------------------

local function findPlayer(who: string): Player?
	local userId = tonumber(who)
	for _, player in Players:GetPlayers() do
		if player.Name == who or (userId ~= nil and player.UserId == userId) then
			return player
		end
	end
	return nil
end

local function onTestAttribute()
	local value = Workspace:GetAttribute(Rewards.TestAttribute)
	if value == nil then
		return
	end
	Workspace:SetAttribute(Rewards.TestAttribute, nil)
	local words: { string } = {}
	for word in string.gmatch(tostring(value), "%S+") do
		table.insert(words, word)
	end
	local command = words[1]
	if command == "days" and tonumber(words[2]) and (tonumber(words[2]) :: number) >= 1 then
		local days = math.floor(tonumber(words[2]) :: number)
		for player in sessions do
			accrue(player) -- le temps déjà joué reste au jour d'avant
		end
		clockOffset += days * DAY
		print(`[RewardService] test : horloge des récompenses avancée de {days} jour(s) (jour UTC {today()})`)
		tick()
		return
	end
	local player = if words[2] then findPlayer(words[2]) else nil
	local rewards = if player then rewardsOf(player, DataService.Get(player)) else nil
	if command == "play" and player and rewards and tonumber(words[3]) and (tonumber(words[3]) :: number) > 0 then
		accrue(player)
		rewards.Playtime.Seconds = finite(rewards.Playtime.Seconds) + (tonumber(words[3]) :: number)
		print(`[RewardService] test : {player.Name} a joué {math.floor(rewards.Playtime.Seconds)} s aujourd'hui`)
		publish(player)
		return
	end
	if command == "reset" and player and rewards then
		rewards.Daily = { Streak = 0, LastDay = 0 }
		rewards.Playtime = { Day = today(), Seconds = 0, Claimed = {} }
		rewards.Weekly = { Week = 0, Days = 0, LastDay = 0, ClaimedWeek = 0 }
		local session = sessions[player]
		if session then
			session.lastClock = os.clock()
			-- a598 : l'aperçu du cadeau se rejoue (au prochain présentoir occupé vu, Delay s plus tard).
			if switchOn("GiftPreview") then
				(DataService.Get(player) :: any).GiftPreview = nil
				session.preview = true
				session.displayAt = nil
			end
		end
		print(`[RewardService] test : récompenses de {player.Name} remises à zéro`)
		publish(player)
		return
	end
	if command == "weekly" and player and rewards and tonumber(words[3]) and weeklyOn() then
		touchWeek(rewards, today())
		local weekly = weeklyOf(rewards)
		weekly.Days = math.clamp(math.floor(tonumber(words[3]) :: number), 0, 7)
		print(`[RewardService] test : {player.Name} a {weekly.Days} jour(s) de connexion cette semaine`)
		publish(player)
		return
	end
	warn(`[RewardService] test : « {tostring(value)} » : attendu « days <n> », « play <joueur> <secondes> », « reset <joueur> » ou « weekly <joueur> <jours> » (coffre allumé) avec un joueur présent`)
end

------------------------------------------------------------------------------
-- API
------------------------------------------------------------------------------

function RewardService.NextGiftText(player: Player): string?
	local data = DataService.Get(player)
	local rewards = rewardsOf(player, data)
	if data == nil or rewards == nil or dailyLocked(data) then
		return nil
	end
	local reward = Rewards.Daily[(dailyStatus(rewards.Daily, today() + 1))]
	return if reward.Kind == "Cash" then PREVIEW.FreeCash else shortGift(player, reward)
end

function RewardService.GetDay(): number
	return today()
end

function RewardService.GetState(player: Player): State?
	local rewards = rewardsOf(player, DataService.Get(player))
	if rewards == nil then
		return nil
	end
	accrue(player)
	local day = today()
	rollover(rewards.Playtime, day)
	local calendarDay, claimed = dailyStatus(rewards.Daily, day)
	local on = weeklyOn()
	local weekDays, weekClaimed = 0, false
	if on then
		local _, days, done = touchWeek(rewards, day)
		weekDays, weekClaimed = days, done
	end
	return {
		Day = calendarDay,
		DailyClaimed = claimed,
		DailyLocked = dailyLocked(DataService.Get(player)),
		PlaySeconds = finite(rewards.Playtime.Seconds),
		PlayClaimed = claimedList(rewards.Playtime),
		WeeklyOn = on,
		WeeklyDays = weekDays,
		WeeklyClaimed = weekClaimed,
	}
end

-- 11/12 (Features.GroupJoinGift, GroupGiftService) : donne `reward` comme une réclamation (claim : don, puis mark() dans la
-- même exécution, sans yield ; refus propre : rien de noté, raison au joueur ; erreur pendant le don : noté quand même).
-- true si c'est donné (ou noté). Profil pas chargé : false, rien de fait.
function RewardService.Grant(player: Player, reward: Reward, source: Source, sku: string, mark: () -> ()): boolean
	local data = DataService.Get(player)
	if data == nil then
		return false
	end
	return claim(player, data, reward, source, sku, mark)
end

function RewardService.Init()
	Net.Server.ClaimDaily:Connect(onClaimDaily)
	Net.Server.ClaimPlaytime:Connect(onClaimPlaytime)
	Net.Server.ClaimWeekly:Connect(onClaimWeekly)
	DataService.OnProfileLoaded(onProfileLoaded)
	DataService.OnProfileReleasing(onProfileReleasing)
	-- a598 (HeistSecured) : toujours branché, l'interrupteur est lu à chaque objet rangé. Protégé : faux UnboxService de
	-- banc sans OnItemStowed.
	pcall(UnboxService.OnItemStowed :: any, onItemStowed)
	Players.PlayerRemoving:Connect(function(player: Player)
		task.defer(function()
			sessions[player] = nil
		end)
	end)
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed < Rewards.Tick then
			return
		end
		elapsed = 0
		local ok, err = pcall(tick :: any) -- :: any : sans lui, l'ancien solveur croit que pcall ne renvoie qu'une valeur
		if not ok then
			warn(`[RewardService] compte du temps de jeu : {err}`)
		end
	end)
	if IS_STUDIO then
		Workspace:GetAttributeChangedSignal(Rewards.TestAttribute):Connect(onTestAttribute)
	end
	log(`calendrier de {#Rewards.Daily} jours et {#Rewards.Playtime} paliers de temps de jeu, remise à zéro à minuit UTC`)
end

return RewardService
