--!strict
-- QuestService (DEV-132 ; vague 80, a266) : quêtes quotidiennes. Valeurs et règles : Config/Quests (V0 proposés,
-- Cantin, 20/11). Client : QuestController (écran UI_Quests de Clément, bouton QuestsButton du HUD). Coupé par
-- Features.Quests : coupé, aucun attribut, rien n'est compté, ClaimQuest est ignoré.
--
-- Serveur autoritaire : le jour est celui du serveur (os.time() // 86400, remise à zéro à minuit UTC, comme
-- RewardService) ; les quêtes du jour sont tirées ici ; la progression n'est comptée qu'ici, à partir des événements
-- des autres services (voir Config/Quests) : aucun remote ne fait avancer une quête. Le client ne fait que demander
-- la récompense d'une quête finie : ClaimQuest(place) (place entière 1 à PerDay, forme et débit contrôlés par Net).
--
-- Profil (champ facultatif Quests, sans nouvelle version, créé et réparé ici) :
--   Quests = { Day = jour UTC du tirage, List = { { Id, Progress, Goal, Claimed = os.time() de la réclamation ou 0 } } }
-- Un autre jour UTC (au chargement, ou en jeu à minuit UTC) tire de nouvelles quêtes : les anciennes, finies ou pas,
-- sont perdues. 22/12 (Features.MoneyFixes2212) : un serveur dont l'horloge retarde ne tire rien quand le profil est déjà au jour
-- suivant (sameDay) ; un jour enregistré plus loin que demain est abîmé : nouveau tirage.
--
-- Réclamation : la vérification, le don (Prize/Grant) et la note (Claimed) se font dans la même exécution, sans
-- yield : un double clic trouve la quête déjà réclamée. Un refus propre (inventaire d'objets plein, stock de potions
-- plein) ne note rien : la quête reste à réclamer (Notify avec la raison). Un don qui lève une erreur est noté quand
-- même (avertissement) : jamais deux fois le même don ; sauf si QuestClaimRetry est allumé et que le profil n'a pas changé
-- (rien donné) : pas noté, le joueur réclame de nouveau.
--
-- Quêtes élargies (23/12, Features.QuestsPlus / QuestsPlusDev, lu à chaque tirage ; règles : Config/Quests). Coupées aussi sans
-- MoneyFixes2212 : sans sa règle sameDay, un aller-retour entre deux serveurs autour de minuit redonnerait le bonus.
--   - tirage : List et PlusList, sans les quêtes impossibles pour ce joueur ou ce serveur (possible), un genre une fois ;
--   - cohabitation : une quête de PlusList est notée { Id = une quête de List au même objectif, Plus = son Id }. Un ancien
--     serveur ne lit que Id : il la montre, la compte et la paie comme cette quête-là ; ici, Plus fait foi (questOf) ;
--   - Quests.Plus (jour, bonus, joueurs et magasins déjà comptés) : absent d'un ancien profil, dont les quêtes restent
--     valables et sans bonus ; gardé si le même jour est tiré de nouveau (bonus donné une fois par jour) ;
--   - bonus (giveBonus) : donné et noté dans la même exécution, à la 3e réclamation ; dû mais pas donné (3e réclamation sur
--     un ancien serveur, don en erreur) : un essai BONUS_DELAY s après l'arrivée du joueur ;
--   - remplacement (swapStuck) : une quête qui demande d'autres joueurs, encore à 0 et devenue impossible, est tirée de nouveau.
-- Coupé : tirage parmi List, sans bonus ; une quête de PlusList déjà tirée va jusqu'à minuit UTC.
--
-- Télémétrie : argent d'une récompense en économie (genre QuestReward, SKU Quest_<Id>) ; chaque réclamation en
-- événement QuestClaimed (champs Quest, Gift).
--
-- Attributs du Player (Config/Quests.Attributes, lus par QuestController) : Quest<i> (Id), Quest<i>Progress,
-- Quest<i>Goal, Quest<i>Claimed, QuestsEndsAt (heure serveur du prochain minuit UTC).
--
-- Quêtes qui ne peuvent pas être comptées sans toucher StoreHeistService (a265 y travaille) : l'ouverture exacte d'un
-- colis (comptée ici à la prise en main de l'objet sorti, CarryService.OnCarryStarted), l'entrée dans un magasin, un
-- braquage raté, « défendre sa boutique » (PvPService ne dit pas qui a repris l'objet).
--
-- API (côté serveur) :
--   QuestService.GetState(player) -> State?     { Day, List = { { Id, Progress, Goal, Claimed } } } ; nil sans profil
--                                                ou quêtes coupées. Pour les bancs et la barre de commande.
--   QuestService.Add(player, event, amount)     fait avancer les quêtes `event` du joueur (Config/Quests.Event) ;
--                                                pour un service qui voudrait compter un nouvel événement.
--
-- Tester dans Studio (barre de commande serveur ; hors de Studio, l'attribut n'est pas écouté) :
--   workspace:SetAttribute("QuestTest", "days 1")                    avance l'horloge des quêtes d'un jour
--   workspace:SetAttribute("QuestTest", "add <joueur> Heist 2")      ajoute 2 braquages
--   workspace:SetAttribute("QuestTest", "done <joueur>")             finit ses quêtes du jour
--   workspace:SetAttribute("QuestTest", "reroll <joueur>")           retire ses quêtes : nouveau tirage

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Features = require(Shared.Config.Features)
local Balance = require(Shared.Config.Balance)
local ItemRain = require(Shared.Config.ItemRain)
local Quests = require(Shared.Config.Quests)
local Items = require(Shared.Config.Items)
local Rarities = require(Shared.Config.Rarities)
local Zones = require(Shared.Config.Zones)
local Net = require(Shared.Net.Net)
local ProfileTypes = require(Shared.Types.Profile)

local BotService = require(script.Parent.BotService)
local CarryService = require(script.Parent.CarryService)
local DataService = require(script.Parent.DataService)
local PvPService = require(script.Parent.PvPService)
local TelemetryService = require(script.Parent.TelemetryService)
local TrainingService = require(script.Parent.TrainingService)
local UnboxService = require(script.Parent.UnboxService)
local WindowService = require(script.Parent.WindowService)
local Grant = require(script.Parent.Prize.Grant)

type QuestsData = ProfileTypes.Quests
type QuestEntry = ProfileTypes.QuestEntry
type Quest = Quests.Quest

export type State = {
	Day: number,
	List: { { Id: string, Progress: number, Goal: number, Claimed: boolean } },
}

local DAY = Quests.DayLength
local ATTRIBUTES = Quests.Attributes
local MESSAGES = Quests.Messages
local IS_STUDIO = RunService:IsStudio()
-- V0 proposé (Cantin, 20/11), comme RewardService : écart (s) au-delà duquel QuestsEndsAt est réécrit.
local DRIFT = 1.5
-- QuestsPlus, V0 : attente (s) après l'arrivée avant de donner un bonus dû (son revenu est alors connu).
local BONUS_DELAY = 10
-- PV d'une vitrine qu'un joueur seul casse à temps, par point de dégâts (règle de Config/Zones et Balance.WindowHP).
local SOLO_HP = Balance.WindowHP.SoloBreakTime * Balance.Hit.MaxHitsPerSecond / (1 + Balance.Window.RegenPerSecond * Balance.WindowHP.SoloBreakTime)
-- Quêtes de List comptées à l'unité : elles portent les quêtes de PlusList pour un ancien serveur (une par place, 3 places).
local CARRIERS = { "Heist", "OpenBoxes", "BreakWindow" }

local QuestService = {}
-- Après TelemetryService (210) et RewardService (220) ; rien ne dépend de l'ordre (appels en jeu seulement).
QuestService.Priority = 230

local present: { [Player]: boolean } = {}
local lastCash: { [Player]: number } = {}
local carriedFrom: { [Player]: string } = {} -- StoreId du dernier objet NPCItem pris en main
local carriedPayload: { [Player]: any } = {} -- ce même objet
local seenPayloads: { [any]: number } = setmetatable({}, { __mode = "k" }) :: any -- UserId du premier porteur
local caughtPayloads: { [any]: boolean } = setmetatable({}, { __mode = "k" }) :: any -- porté pendant une capture (CleanHeist)
local clockOffset = 0 -- secondes ajoutées à os.time() (test Studio « days »)
local warned: { [string]: boolean } = {}
local rng = Random.new()
local bonusAt: { [Player]: number } = {} -- heure (now) du seul essai du bonus dû de la session
local swapAt: { [Player]: number } = {} -- heure (now) du prochain contrôle des quêtes « Player »
local collectAt: { [Player]: number } = {} -- heure (now) du dernier ramassage compté
local windowHits: { [string]: { [Player]: number } } = {} -- [vitrine PNJ][joueur] = heure (now) de son dernier coup

------------------------------------------------------------------------------
-- Outils
------------------------------------------------------------------------------

local function log(message: string)
	if IS_STUDIO then
		print(`[QuestService] {message}`)
	end
end

local function warnOnce(key: string, message: string)
	if not warned[key] then
		warned[key] = true
		warn(`[QuestService] {message}`)
	end
end

local function notify(player: Player, message: string, kind: string)
	local ok, err = pcall(function()
		Net.Server.Notify:Fire(player, message, kind)
	end)
	if not ok then
		warn(`[QuestService] Notify vers {player.Name} : {err}`)
	end
end

-- 23/12 : « Quest complete! Claim your reward. » seulement si l'écran UI_Quests de Clément est dans la place : sans lui, rien ne
-- permet de réclamer. La quête reste comptée, prête à être réclamée le jour de sa livraison.
local function screenDelivered(): boolean
	local ok, found = pcall(function(): Instance?
		return game:GetService("StarterGui"):FindFirstChild("UI_Quests")
	end)
	return not ok or found ~= nil
end

local function on(): boolean
	return Features.Quests == true
end

local function now(): number
	return os.time() + clockOffset
end

local function today(): number
	return now() // DAY
end

-- 22/12 (Features.MoneyFixes2212 / MoneyFixes2212Dev) : lu à chaque appel ; module absent d'un banc : coupé, comme avant.
local function moneyFixes(): boolean
	local ok, on = pcall(function(): any
		return (require :: any)(Shared.LiveFeatures).On("MoneyFixes2212")
	end)
	return ok and on == true
end

-- Un interrupteur, X ou XDev dans le jeu DEV ; module absent d'un banc : coupé.
local function live(name: string): boolean
	local ok, value = pcall(function(): any
		return (require :: any)(Shared.LiveFeatures).On(name)
	end)
	return ok and value == true
end

local function plusOn(): boolean
	return live("QuestsPlus") and moneyFixes()
end

-- `method`(...) d'un service voisin, chargé à l'appel ; service ou méthode absents (banc), ou erreur : nil.
local function ask(serviceName: string, method: string, ...: any): (any, any)
	local module = script.Parent:FindFirstChild(serviceName)
	if module == nil then
		return nil, nil
	end
	local loaded, api = (pcall :: any)(require, module)
	local fn = if loaded and type(api) == "table" then api[method] else nil
	if type(fn) ~= "function" then
		return nil, nil
	end
	local ok, a, b = (pcall :: any)(fn, ...)
	if not ok then
		warnOnce(`ask:{serviceName}.{method}`, `{serviceName}.{method} : {a}`)
		return nil, nil
	end
	return a, b
end

-- Quêtes tirées au jour `stored` encore bonnes au jour `day` : même jour, ou lendemain (tirées sur un serveur en avance).
local function sameDay(stored: any, day: number): boolean
	return stored == day or (type(stored) == "number" and stored > day and stored <= day + 1 and moneyFixes())
end

local function finite(value: any): number
	return if type(value) == "number" and value == value and math.abs(value) < math.huge then value else 0
end

local function setAttribute(player: Player, name: string, value: any)
	if player.Parent == Players and player:GetAttribute(name) ~= value then
		player:SetAttribute(name, value)
	end
end

------------------------------------------------------------------------------
-- Profil
------------------------------------------------------------------------------

-- Objectif d'une quête au tirage (EarnCash : minutes de revenus du joueur à ce moment-là).
local function goalFor(player: Player, quest: Quest): number
	if quest.GoalMinutes then
		return math.max(1, Grant.CashAmount(player, quest.GoalMinutes, true))
	end
	return math.max(1, math.floor(quest.Goal or 1))
end

-- La vraie quête d'une entrée du profil : Plus s'il est connu, sinon Id.
local function questOf(entry: any): Quest?
	return (if type(entry.Plus) == "string" then Quests.ById[entry.Plus] else nil) or Quests.ById[entry.Id]
end

-- Meilleure zone du joueur : la plus haute zone braquée (record du profil, qu'un objet ramassé peut monter) dont il a la Speed et
-- les dégâts seul ; 0 : aucune, ou record absent.
local function bestZone(player: Player): number
	local best = math.clamp(math.floor(finite((DataService.Get(player) :: any or {}).BestHeistZone)), 0, #Zones)
	local speed = finite((ask("StatsService", "GetSpeed", player))) * finite((ask("StatsService", "GetTrailMultiplier", player)))
	local damage = finite((ask("ToolService", "GetHitDamage", player)))
	for index = best, 2, -1 do
		local zone = Zones[index]
		if speed >= zone.SpeedRequired and zone.WindowHP <= damage * SOLO_HP + 1 then -- + 1 : WindowHP est arrondi
			return index
		end
	end
	return math.min(best, 1)
end

local function hasShown(player: Player): boolean
	local display = (DataService.Get(player) :: any or {}).Display
	return type(display) == "table" and next(display) ~= nil
end

-- Autres joueurs présents que `player` peut frapper ou voler (`shop` : avec un objet exposé).
local function othersFor(player: Player, shop: boolean): number
	local count = 0
	for other in present do
		if
			other ~= player
			and other.Parent == Players
			and ask("TutorialService", "IsActive", other) ~= true
			and ask("PvPService", "IsBeginnerProtected", other) ~= true
			and ask("NightCycleService", "IsShielded", other) ~= true
			and (not shop or hasShown(other))
		then
			count += 1
		end
	end
	return count
end

-- QuestsPlus : `player` peut-il finir `quest` aujourd'hui, sur ce serveur (conditions de Config/Quests) ?
local function possible(player: Player, quest: Quest): boolean
	if quest.Feature and not live(quest.Feature) then
		return false
	end
	local best = bestZone(player)
	if quest.MinZone and best < quest.MinZone then
		return false
	end
	if quest.Stores then
		local count = 0
		for _, store in CollectionService:GetTagged("NPCStore") do
			local zone = store:GetAttribute("Zone")
			if type(zone) == "number" and zone <= math.max(best, 1) and store:IsDescendantOf(Workspace) then
				count += 1
			end
		end
		if count < quest.Stores then
			return false
		end
	end
	if quest.Others and othersFor(player, quest.OthersShop == true) < quest.Others then
		return quest.OthersShop == true and ask("BotService", "GetBotPlot") ~= nil
	end
	if quest.OwnShop and (not hasShown(player) or ask("DisplayService", "HasAutoCollect", player) == true) then
		return false
	end
	return true
end

-- QuestsPlus : une quête de PlusList est portée par une quête de List au même objectif (cohabitation, voir l'en-tête).
local function carry(list: { QuestEntry })
	local used: { [string]: boolean } = {}
	for _, entry in list do
		used[entry.Id] = true
	end
	for _, entry in list do
		local quest = Quests.ById[entry.Id]
		if table.find(Quests.List, quest) then
			continue
		end
		local carrier = "Treadmill" -- en secondes, comme elle ; son genre n'a qu'une place
		if quest.Event ~= "Treadmill" then
			for _, id in CARRIERS do
				if not used[id] then
					carrier = id
					break
				end
			end
		end
		used[carrier] = true
		entry.Plus = quest.Id
		entry.Id = carrier
	end
end

-- Tire une quête de `pool` (poids Weight) et l'en retire.
local function pickFrom(player: Player, pool: { Quest }): QuestEntry
	local total = 0
	for _, quest in pool do
		total += math.max(0, quest.Weight)
	end
	local pick = rng:NextNumber() * total
	local index = #pool
	for i, quest in pool do
		pick -= math.max(0, quest.Weight)
		if pick < 0 then
			index = i
			break
		end
	end
	local quest = table.remove(pool, index) :: Quest
	return { Id = quest.Id, Progress = 0, Goal = goalFor(player, quest), Claimed = 0 }
end

-- QuestsPlus : ajoute à `list`, à la place `slot`, une quête possible d'un genre absent de `list`. false : aucune.
local function addPlus(player: Player, list: { QuestEntry }, slot: number): boolean
	local taken: { [string]: boolean } = {}
	for _, entry in list do
		local quest = questOf(entry)
		if quest then
			taken[Quests.GenreOf[quest.Event]] = true
		end
	end
	local pool: { Quest } = {}
	for _, source in { Quests.List, Quests.PlusList } do
		for _, quest in source do
			if not taken[Quests.GenreOf[quest.Event]] and possible(player, quest) then
				table.insert(pool, quest)
			end
		end
	end
	if #pool == 0 then
		return false
	end
	local entry = pickFrom(player, pool)
	local event = Quests.ById[entry.Id].Event
	if event == "BestZone" or event == "BreakBest" then
		entry.Zone = bestZone(player)
	end
	table.insert(list, slot, entry)
	return true
end

-- Tire PerDay quêtes différentes. QuestsPlus : parmi les quêtes possibles des deux listes, un genre une fois.
local function roll(player: Player): { QuestEntry }
	local list: { QuestEntry } = {}
	if plusOn() then
		while #list < Quests.PerDay and addPlus(player, list, #list + 1) do
		end
		carry(list)
		return list
	end
	local pool: { Quest } = table.clone(Quests.List)
	while #list < Quests.PerDay and #pool > 0 do
		table.insert(list, pickFrom(player, pool))
	end
	return list
end

-- Suivi du jour (Quests.Plus), créé ou réparé. Sans yield.
local function plusOf(quests: QuestsData): ProfileTypes.QuestsPlus
	local plus: any = quests.Plus
	if type(plus) ~= "table" or plus.Day ~= quests.Day then
		plus = { Day = quests.Day, Seen = {} }
		quests.Plus = plus
	elseif type(plus.Seen) ~= "table" then
		plus.Seen = {}
	end
	return plus
end

-- Quests du profil, créé, réparé et tiré à nouveau un autre jour UTC. nil sans profil. Sans yield.
local function questsOf(player: Player): QuestsData?
	local data = DataService.Get(player)
	if data == nil then
		return nil
	end
	local quests: any = (data :: any).Quests
	if type(quests) ~= "table" or type(quests.List) ~= "table" then
		if quests ~= nil then
			warnOnce(`quests:{player.UserId}`, `{player.Name} : Quests illisible dans le profil, nouveau tirage`)
		end
		quests = { Day = 0, List = {} }
		data.Quests = quests
	end
	local day = today()
	if not sameDay(quests.Day, day) then
		quests.Day = day
		quests.List = roll(player)
		if plusOn() then
			local plus = plusOf(quests) -- même jour tiré de nouveau : bonus déjà donné et joueurs comptés gardés
			plus.Bonus = finite(plus.Bonus)
		end
		log(`{player.Name} : quêtes du jour {day} tirées`)
		return quests :: QuestsData
	end
	-- Réparation : une entrée inconnue (quête retirée de Config) ou abîmée est retirée.
	for index = #quests.List, 1, -1 do
		local entry = quests.List[index]
		if type(entry) ~= "table" or questOf(entry) == nil then
			table.remove(quests.List, index)
		else
			entry.Progress = math.max(0, finite(entry.Progress))
			entry.Goal = math.max(1, finite(entry.Goal))
			entry.Claimed = finite(entry.Claimed)
		end
	end
	return quests :: QuestsData
end

-- Remet les attributs du joueur d'accord avec son profil (rien si les quêtes sont coupées).
local function publish(player: Player)
	if not on() then
		return
	end
	local quests = questsOf(player)
	if quests == nil then
		return
	end
	for slot = 1, Quests.PerDay do
		local entry = quests.List[slot]
		local quest = if entry then questOf(entry) else nil
		setAttribute(player, string.format(ATTRIBUTES.Id, slot), if quest then quest.Id else nil)
		setAttribute(player, string.format(ATTRIBUTES.Progress, slot), if entry then math.floor(math.min(entry.Progress, entry.Goal)) else nil)
		setAttribute(player, string.format(ATTRIBUTES.Goal, slot), if entry then math.floor(entry.Goal) else nil)
		setAttribute(player, string.format(ATTRIBUTES.Claimed, slot), if entry then entry.Claimed > 0 else nil)
	end
	local endsAt = Workspace:GetServerTimeNow() + (DAY - now() % DAY)
	local current = player:GetAttribute(ATTRIBUTES.EndsAt)
	if type(current) ~= "number" or math.abs(current - endsAt) > DRIFT then
		setAttribute(player, ATTRIBUTES.EndsAt, endsAt)
	end
end

------------------------------------------------------------------------------
-- Progression
------------------------------------------------------------------------------

-- `key` : l'autre joueur ou le magasin, compté une seule fois par quête et par jour (StealPlayer : QuestsPlus seulement).
-- `zone` : celle du magasin, sous la zone figée au tirage (Zone de l'entrée) rien n'est compté.
local function add(player: Player, event: Quests.Event, amount: number, key: string?, zone: number?)
	if not on() or not present[player] or not (amount > 0) then
		return
	end
	local quests = questsOf(player)
	if quests == nil then
		return
	end
	local changed = false
	for _, entry in quests.List do
		local quest = questOf(entry)
		if quest and quest.Event == event and entry.Claimed == 0 and entry.Progress < entry.Goal then
			if zone ~= nil and zone < finite(entry.Zone) then
				continue
			end
			if key ~= nil and (entry.Plus ~= nil or plusOn()) then
				local seen, name = plusOf(quests).Seen, `{quest.Id}:{key}`
				if seen[name] then
					continue
				end
				seen[name] = true
			end
			entry.Progress = math.min(entry.Goal, entry.Progress + amount)
			changed = true
			if entry.Progress >= entry.Goal then
				log(`{player.Name} : quête {entry.Id} finie`)
				if screenDelivered() then
					notify(player, MESSAGES.Complete, "Success")
				end
			end
		end
	end
	if changed then
		publish(player)
	end
end

-- CleanHeist : attrapé, la quête pas finie repart de 0 et l'objet porté ne comptera plus, même repris au sol.
local function onCaught(player: Player, _zone: number, _night: boolean, carrying: boolean)
	local payload = carriedPayload[player]
	if carrying and payload ~= nil then
		caughtPayloads[payload] = true
	end
	local quests = if on() and present[player] then questsOf(player) else nil
	if quests == nil then
		return
	end
	for _, entry in quests.List do
		local quest = questOf(entry)
		if quest and quest.Event == "CleanHeist" and entry.Claimed == 0 and entry.Progress < entry.Goal and entry.Progress > 0 then
			entry.Progress = 0
			publish(player)
		end
	end
end

local function onItemStowed(player: Player, _itemUid: string, _itemId: string, storeId: string?)
	-- Un objet de la pluie d'objets n'est pas un braquage.
	if carriedFrom[player] == ItemRain.StoreId then
		return
	end
	add(player, "Heist", 1)
	-- QuestsPlus : magasin PNJ de la map seulement (ni camion, ni fourgon), objet rapporté par son premier porteur.
	local payload = carriedPayload[player]
	if storeId == nil or payload == nil or seenPayloads[payload] ~= player.UserId then
		return
	end
	local zone, isEvent = ask("StoreHeistService", "OriginOf", storeId)
	if type(zone) ~= "number" or isEvent ~= false then
		return
	end
	add(player, "BestZone", 1, nil, zone)
	add(player, "NewStore", 1, storeId)
	if not caughtPayloads[payload] then
		add(player, "CleanHeist", 1)
	end
end

-- QuestsPlus : coup sur une vitrine PNJ ou sur le camion d'événement.
local function onWindowHit(player: Player, windowId: string, kind: string, model: Model)
	if kind == "NPC" then
		local hits: { [Player]: number } = windowHits[windowId] or {}
		windowHits[windowId] = hits
		hits[player] = now()
	elseif kind == "Event" and CollectionService:HasTag(model, "EventTruck") then
		add(player, "HitTruck", 1)
	end
end

local function onWindowBroken(breaker: Player, windowId: string, model: Model)
	local zone = model:GetAttribute("Zone")
	if type(zone) == "number" then
		add(breaker, "BreakBest", 1, nil, zone)
	end
	local hits: { [Player]: number } = windowHits[windowId] or {}
	windowHits[windowId] = nil
	hits[breaker] = now()
	for player, at in hits do
		for other, otherAt in hits do
			if player ~= other and now() - math.min(at, otherAt) <= Quests.TeamSeconds then
				add(player, "TeamBreak", 1, tostring(other.UserId))
			end
		end
	end
end

local function onCarryStarted(player: Player, payload: any)
	carriedPayload[player] = nil
	if type(payload) ~= "table" or payload.Kind ~= "NPCItem" then
		return
	end
	carriedFrom[player] = payload.StoreId
	carriedPayload[player] = payload
	-- CarryService repasse la même table quand l'objet est repris au sol ou par un autre joueur : compté une fois.
	if seenPayloads[payload] or payload.StoreId == ItemRain.StoreId then
		return
	end
	seenPayloads[payload] = player.UserId
	add(player, "OpenBox", 1)
	local def = Items.ById[payload.ItemId or ""]
	local rarity = if def then Rarities.ById[def.Rarity] else nil
	local wanted = Rarities.ById[Quests.ById.RareItem.Rarity or ""]
	if rarity and wanted and rarity.Order >= wanted.Order then
		add(player, "RareItem", 1)
	end
end

local function onCashChanged(player: Player, cash: number)
	local before = lastCash[player]
	lastCash[player] = cash
	if before == nil or Grant.IsGranting(player) then
		return
	end
	local delta = cash - before
	if delta > 0 then
		add(player, "EarnCash", delta)
	end
end

------------------------------------------------------------------------------
-- Réclamation
------------------------------------------------------------------------------

-- Audit 13/12 (Features.QuestClaimRetry / QuestClaimRetryDev, jeu DEV : Config/ProductIds chargé s'il est là) : don en
-- erreur et profil inchangé (Shared/SilentFailFix.Mark, comme la roue et les codes) : quête pas notée, à réclamer de
-- nouveau. Coupé : comme avant.
local IS_DEV: boolean = (function(): boolean
	local ok, ids = pcall(function(): any
		return require(Shared.Config.ProductIds)
	end)
	return ok and type(ids) == "table" and ids.IsDev == true
end)()
local SilentFix: any = (function(): any
	local ok, result = pcall(function(): any
		return require(Shared.SilentFailFix)
	end)
	return if ok and type(result) == "table" then result else nil
end)()
local GRANT_ERROR = "Something went wrong: your reward wasn't claimed. Try again."

local function retryOn(): boolean
	return SilentFix ~= nil and ((Features :: any).QuestClaimRetry == true or ((Features :: any).QuestClaimRetryDev == true and IS_DEV))
end

-- QuestsPlus : le bonus des 3 quêtes réclamées, s'il est dû. Don et note dans la même exécution, sans yield ; don en erreur :
-- noté si le profil a changé (jamais deux fois), sinon dû.
local function giveBonus(player: Player)
	local quests = if on() and plusOn() and present[player] then questsOf(player) else nil
	if quests == nil or #quests.List < Quests.PerDay or quests.Plus == nil or plusOf(quests).Bonus ~= 0 then
		return
	end
	for _, entry in quests.List do
		if entry.Claimed <= 0 then
			return
		end
	end
	local plus = plusOf(quests)
	local mark = if SilentFix ~= nil then SilentFix.Mark(DataService.Get(player)) else nil
	local ok, given, message, amount = pcall(Grant.Give :: any, player, Quests.Bonus)
	if not ok then
		local untouched = mark ~= nil and SilentFix.Mark(DataService.Get(player)) == mark
		plus.Bonus = if untouched then 0 else os.time()
		warn(`[QuestService] {player.Name} : erreur pendant le don du bonus des quêtes ({given}) : {if untouched then "rien donné, toujours dû" else "noté donné quand même, à compenser à la main si rien n'est arrivé"}`)
		return
	elseif not given then
		log(`{player.Name} : bonus des quêtes refusé ({message}), toujours dû`)
		return
	end
	plus.Bonus = os.time()
	if amount > 0 then
		TelemetryService.LogEconomy(player, "QuestReward", amount, "Quest_Bonus")
	end
	TelemetryService.LogEvent(player, "QuestClaim", { "Quest - Bonus", `Gift - {Quests.Bonus.Kind}` })
	log(`{player.Name} : bonus des quêtes donné ({message})`)
	notify(player, string.format(MESSAGES.Bonus, message), "Info")
end

-- QuestsPlus : une quête qui demande d'autres joueurs, encore à 0 et devenue impossible, est remplacée à sa place.
local function swapStuck(player: Player)
	local quests = if plusOn() then questsOf(player) else nil
	if quests == nil or quests.Plus == nil or plusOf(quests).Bonus == nil then
		return -- tirage d'avant : ses quêtes restent telles quelles
	end
	for slot, entry in quests.List do
		local quest = questOf(entry)
		if quest and quest.Others and entry.Progress == 0 and entry.Claimed == 0 and not possible(player, quest) then
			table.remove(quests.List, slot)
			if addPlus(player, quests.List, slot) then
				carry(quests.List)
				log(`{player.Name} : quête {quest.Id} devenue impossible, remplacée`)
				publish(player)
			else
				table.insert(quests.List, slot, entry)
			end
			return -- une seule quête par jour demande d'autres joueurs
		end
	end
end

local function onClaimQuest(player: Player, slot: number)
	if not on() or not present[player] then
		return
	end
	local quests = questsOf(player)
	local entry = if quests then quests.List[slot] else nil
	local quest = if entry then questOf(entry) else nil
	if entry == nil or quest == nil then
		publish(player)
		return
	end
	if entry.Claimed > 0 then
		publish(player) -- double clic : déjà donné
		return
	end
	if entry.Progress < entry.Goal then
		notify(player, MESSAGES.NotDone, "Warning")
		publish(player)
		return
	end
	local sku = `Quest_{quest.Id}`
	local mark = if retryOn() then SilentFix.Mark(DataService.Get(player)) else nil
	local ok, given, message, amount, reason = pcall(Grant.Give :: any, player, quest.Reward)
	if not ok and mark ~= nil and SilentFix.Mark(DataService.Get(player)) == mark then
		warn(`[QuestService] {player.Name} : erreur pendant le don de {sku} ({given}) : rien donné, quête pas notée, à réclamer de nouveau`)
		notify(player, GRANT_ERROR, "Warning")
		publish(player)
		return
	elseif not ok then
		warn(`[QuestService] {player.Name} : erreur pendant le don de {sku} ({given}) : quête notée réclamée quand même, à compenser à la main si rien n'est arrivé`)
		entry.Claimed = os.time()
		publish(player)
		return
	end
	if not given then
		log(`{player.Name} : {sku} refusé ({message})`)
		-- L-842 (Features.InventoryFullAlert) : inventaire plein (Prize/Grant), genre « InventoryFull » (alerte du client).
		notify(player, message, if reason == "InventoryFull" then require(Shared.InventoryFullAlert).KindFor("Warning") else "Warning")
		publish(player)
		return
	end
	entry.Claimed = os.time()
	if amount > 0 then
		TelemetryService.LogEconomy(player, "QuestReward", amount, sku)
	end
	TelemetryService.LogEvent(player, "QuestClaim", { `Quest - {quest.Id}`, `Gift - {quest.Reward.Kind}` })
	log(`{player.Name} : {sku} réclamé ({message})`)
	notify(player, message, "Info")
	publish(player)
	giveBonus(player)
end

------------------------------------------------------------------------------
-- Joueurs, horloge
------------------------------------------------------------------------------

local function onProfileLoaded(player: Player)
	local data = DataService.Get(player)
	if data == nil then
		return
	end
	present[player] = true
	lastCash[player] = finite(data.Cash)
	bonusAt[player] = now() + BONUS_DELAY
	swapAt[player] = now() + Quests.SwapSeconds
	publish(player)
end

local function forget(player: Player)
	present[player] = nil
	lastCash[player] = nil
	carriedFrom[player] = nil
	carriedPayload[player] = nil
	bonusAt[player] = nil
	swapAt[player] = nil
	collectAt[player] = nil
	for _, hits in windowHits do
		hits[player] = nil
	end
end

local function tick(dt: number)
	if not on() then
		return
	end
	for player in present do
		if DataService.Get(player) == nil then
			forget(player)
			continue
		end
		local ok, training = pcall(TrainingService.IsTraining, player)
		if ok and training == true then
			add(player, "Treadmill", dt)
		end
		publish(player) -- minuit UTC : nouveau tirage ; QuestsEndsAt
		local bonusTime = bonusAt[player]
		if bonusTime and now() >= bonusTime then
			bonusAt[player] = nil
			giveBonus(player)
		end
		if now() >= (swapAt[player] or 0) then
			swapAt[player] = now() + Quests.SwapSeconds
			swapStuck(player)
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
	local value = Workspace:GetAttribute(Quests.TestAttribute)
	if value == nil then
		return
	end
	Workspace:SetAttribute(Quests.TestAttribute, nil)
	local words: { string } = {}
	for word in string.gmatch(tostring(value), "%S+") do
		table.insert(words, word)
	end
	local command = words[1]
	if command == "days" and tonumber(words[2]) and (tonumber(words[2]) :: number) >= 1 then
		clockOffset += math.floor(tonumber(words[2]) :: number) * DAY
		print(`[QuestService] test : horloge des quêtes avancée (jour UTC {today()})`)
		for player in present do
			publish(player)
		end
		return
	end
	local player = if words[2] then findPlayer(words[2]) else nil
	local quests = if player then questsOf(player) else nil
	if player and quests then
		if command == "add" and words[3] and tonumber(words[4]) then
			add(player, words[3] :: any, tonumber(words[4]) :: number)
			print(`[QuestService] test : {player.Name} +{words[4]} {words[3]}`)
			return
		elseif command == "done" then
			for _, entry in quests.List do
				entry.Progress = entry.Goal
			end
			print(`[QuestService] test : quêtes de {player.Name} finies`)
			publish(player)
			return
		elseif command == "reroll" then
			quests.Day = 0
			quests.Plus = nil
			print(`[QuestService] test : quêtes de {player.Name} tirées à nouveau`)
			publish(player)
			return
		end
	end
	warn(`[QuestService] test : « {tostring(value)} » : attendu « days <n> », « add <joueur> <Event> <n> », « done <joueur> » ou « reroll <joueur> » avec un joueur présent`)
end

------------------------------------------------------------------------------
-- API
------------------------------------------------------------------------------

function QuestService.GetState(player: Player): State?
	if not on() then
		return nil
	end
	local quests = questsOf(player)
	if quests == nil then
		return nil
	end
	local list = {}
	for _, entry in quests.List do
		local quest = questOf(entry)
		table.insert(list, { Id = if quest then quest.Id else entry.Id, Progress = entry.Progress, Goal = entry.Goal, Claimed = entry.Claimed > 0 })
	end
	return { Day = quests.Day, List = list }
end

function QuestService.Add(player: Player, event: Quests.Event, amount: number)
	add(player, event, amount)
end

function QuestService.Init()
	Net.Server.ClaimQuest:Connect(onClaimQuest)
	DataService.OnProfileLoaded(onProfileLoaded)
	DataService.OnProfileReleasing(forget)
	DataService.OnCashChanged(onCashChanged)
	UnboxService.OnItemStowed(onItemStowed)
	CarryService.OnCarryStarted(onCarryStarted)
	PvPService.OnTheftEnded(function(thief: Player, victim: Player, _itemId: string, result: string, _reason: string)
		if result == "Stolen" then
			add(thief, "StealPlayer", 1, if victim then tostring(victim.UserId) else nil)
		end
	end)
	BotService.OnTheft(function(thief: Player, _itemId: string, stage: string)
		if stage == "Stolen" then
			add(thief, "StealPlayer", 1)
		end
	end)
	WindowService.OnBroken(function(info)
		local breaker: Instance? = info.Breaker
		if info.Kind == "NPC" and breaker and breaker:IsA("Player") then
			add(breaker :: Player, "BreakWindow", 1)
			if info.Model then
				onWindowBroken(breaker :: Player, info.WindowId, info.Model)
			end
		end
	end)
	-- QuestsPlus : événements que ces services annoncent déjà.
	ask("WindowService", "OnHit", onWindowHit)
	ask("GuardService", "OnCatch", onCaught)
	ask("BatService", "OnHit", function(hitter: Player, target: Player)
		add(hitter, "HitPlayer", 1, tostring(target.UserId))
	end)
	ask("DisplayService", "OnCashOut", function(player: Player, _amount: number, source: string)
		if (source == "Pad" or source == "Auto") and now() - (collectAt[player] or 0) >= Quests.CollectSeconds then
			collectAt[player] = now()
			add(player, "Collect", 1)
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		task.defer(forget, player)
	end)
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed < Quests.Tick then
			return
		end
		local step = elapsed
		elapsed = 0
		local ok, err = pcall(tick :: any, step) -- :: any : sans lui, l'ancien solveur croit que pcall ne renvoie qu'une valeur
		if not ok then
			warn(`[QuestService] horloge : {err}`)
		end
	end)
	if IS_STUDIO then
		Workspace:GetAttributeChangedSignal(Quests.TestAttribute):Connect(onTestAttribute)
	end
	log(`{Quests.PerDay} quêtes par jour parmi {#Quests.List}, remise à zéro à minuit UTC ({if on() then "allumées" else "coupées"})`)
end

return QuestService
