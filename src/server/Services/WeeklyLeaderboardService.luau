--!strict
-- WeeklyLeaderboardService (GC6, a409, MAJ 6, DEV-140 ; Partie 2 « classements hebdomadaires récompensés ») : top 100
-- de la semaine en $/s et en vols. Valeurs : Config/WeeklyLeaderboard ; interrupteur Features.WeeklyLeaderboards.
-- S'appuie sur LeaderboardService (record de revenu sans les boosts du moment, panneaux du hub). Aucun remote.
--
--   - Compteurs de la semaine dans le profil (WeeklyBoard, Types/Profile ; dans le gabarit de DataService depuis a430,
--     réparé ici) : à la première lecture d'une nouvelle semaine (lundi 00:00 UTC), la semaine finie va dans Pending si
--     le joueur y a joué, BestIncome repart de 0 et StealsAt prend Lifetime.Steals. Revenu = meilleur revenu par
--     seconde de la semaine (LeaderboardService.RecordIncome, suivi à chaque changement de l'attribut Income et à
--     chaque écriture) ; vols = Steals − StealsAt : seulement les vols chez un autre joueur (a430, L-325 réponse (1) de
--     Clément : les braquages de magasins, Lifetime.Heists, ne comptent plus ; HeistsAt n'est plus lu).
--   - Écriture : toutes les WriteInterval s et au départ du joueur, SetAsync(UserId, valeur codée) dans
--     l'OrderedDataStore de la semaine (WeeklyLeaderboard.StoreName : nouveau nom chaque semaine = remise à zéro), si
--     la valeur a changé.
--   - Lecture : toutes les ReadInterval s, le top 100 de la semaine (GetSortedAsync), fusionné avec les joueurs présents
--     (leur valeur du moment) ; attributs du Player WeeklyIncomeRank / WeeklyStealsRank (0 = hors du top 100) et
--     WeeklyBoardEndsAt (os.time de la remise à zéro). Panneaux du hub dont Stat = WeeklyIncome ou WeeklySteals :
--     remplis par LeaderboardService (AddBoard), facultatifs.
--   - Cantin 18/12 (L-975, Features.WeeklyRobuxBoard / WeeklyRobuxBoardDev) : classement « TOP ROBUX WEEK » (stat WeeklyRobux,
--     attribut WeeklyRobuxRank, panneau Stat = WeeklyRobux et statue facultatifs). WeeklyBoard.Robux du profil = Robux dépensés
--     dans la semaine, ajoutés par AddRobux (MonetizationService : reçu livré, une fois par PurchaseId ; gamepass dont Roblox
--     confirme l'achat ; prix de Config/Monetization), remis à 0 au changement de semaine. Aucune récompense de rang (NoReward).
--     Serveur privé (a485) : compté quand même dans le profil (vrai paiement), écrit depuis un serveur public. Coupé : la stat
--     n'est ni suivie ni affichée, AddRobux ne fait rien, champ Robux jamais créé (comme avant).
--   - Cantin 21/12 (Features.WeeklyDefenseBoard / WeeklyDefenseBoardDev) : classement « TOP DEFENDER WEEK » (stat WeeklyDefense,
--     attribut WeeklyDefenseRank, panneau Stat = WeeklyDefense et statue facultatifs). WeeklyBoard.Defense du profil = défenses
--     réussies de la semaine : voleur frappé dans sa boutique ou en fuite avec son objet (BatService.OnHit, usages de
--     Weekly.Defense), objet volé repris au sol par son propriétaire (PvP/RobRules.Recover, enveloppé ici). Au plus 1 point
--     par voleur (UserId) toutes les Defense.SameThiefSeconds s, toutes défenses confondues, même s'il part et revient sur
--     ce serveur. Serveur privé (a485) : rien n'est compté. Aucune récompense de rang (NoReward). Coupé : aucun écouteur,
--     aucun champ Defense, comme avant.
--   - Récompense (a430, L-325 réponse (3) de Clément : elle attend le joueur, jamais perdue) : chaque semaine finie où
--     le joueur a joué reste dans WeeklyBoard.Pending jusqu'à ce qu'elle soit réglée, même s'il revient des semaines
--     plus tard. Le top 100 de chaque semaine attendue (et toujours de la semaine précédente) est lu une fois par
--     serveur, relu tant que la lecture rate. Les semaines sont réglées de la plus ancienne à la plus récente ; pour
--     chacune, chaque classement dont WeeklyBoard.Rewarded[classement] est plus ancien donne le colis du rang
--     (WeeklyLeaderboard.Rewards, UnboxService.GiveZoneBoxItem, zone de référence = sa meilleure zone, comme les
--     paliers de temps de jeu) ; hors du top : rien, réglé aussi. Inventaire plein : rien n'est noté, un Notify par
--     session, nouvel essai à la lecture suivante ou à la prochaine connexion (la semaine reste dans Pending).
--   - Statues du n° 1 (a430, L-331) : à chaque lecture, le n° 1 de chaque classement est donné à
--     LeaderboardStatueService (avatar sur la statue, seulement quand il change).
--   - Protégé : chaque appel DataStore dans un pcall, budget vérifié ; Studio sans accès aux API : rien n'est lu ni
--     écrit (une ligne), le classement de la semaine montre les joueurs présents.
--   - a485 (L-351 question 6, V0 gardé par Clément le 25/11 ; Features.WeeklyNoPrivate, WeeklyNoPrivateDev en DEV) :
--     serveur privé payant (game.PrivateServerOwnerId ≠ 0 ; un serveur réservé, OwnerId 0, compte comme un public) :
--     rien n'y compte pour la semaine. Aucune écriture dans les OrderedDataStore ; le revenu de la semaine (BestIncome)
--     n'y monte pas ; les vols faits là ne comptent pas (StealsAt suit Lifetime.Steals : le compte de la semaine reste
--     celui de l'arrivée, sauvegardé tel quel). Les panneaux et les récompenses dues des semaines finies restent lus et
--     donnés (gagnés ailleurs). Coupé : comme avant.
--   - 22/12 (Features.MoneyFixes2212 / MoneyFixes2212Dev) : fin de semaine. Au changement de semaine, les dernières valeurs de
--     chaque joueur présent sont gardées (keepFinal) puis écrites dans le classement fini, seulement celles qui ont changé
--     depuis la dernière écriture ; budget trop bas ou panne : nouvel essai toutes les FINAL_RETRY_SECONDS s, abandon à
--     FINAL_WRITE_SECONDS s. Le classement fini n'est lu qu'à FINAL_READ_SECONDS s, quand plus aucun serveur n'y écrit : tous
--     lisent le même (récompenses 5 à 7 min après minuit, avant : 2 min au plus). Rien n'attend à la fermeture d'un serveur
--     (écritures en tâche de fond, comme au départ d'un joueur). Une écriture va toujours dans la semaine des compteurs du
--     profil ; un serveur en retard d'une semaine ne remet plus à zéro les compteurs déjà commencés ailleurs. Un joueur qui
--     arrive avec les compteurs de la semaine finie les fait écrire aussi (l'écriture de son départ a pu rater). Récompense :
--     « rien donné » n'est plus noté (elle attend, comme inventaire plein), don en erreur non plus si le profil n'a pas changé
--     (SilentFailFix.Mark) ; profil changé : noté, jamais deux fois, joueur prévenu. Refus qui dure (GIVE_TRIES essais
--     ratés alors qu'une autre semaine attend) : la semaine laisse passer les suivantes, le joueur est prévenu, et la
--     récompense due reste dans le profil : WeeklyBoard.Failed = { { Stat, Week, Rank, Reason, At } } (FAILED_MAX au plus), à
--     compenser à la main.
--     Coupé : comme avant.
--
-- Crochet de test, STUDIO SEULEMENT, barre de commande serveur :
--   workspace:SetAttribute("WeeklyBoardTest", "Rollover")  -- avance l'horloge du service d'une semaine : la semaine en
--                                                          -- cours devient la précédente, récompenses tout de suite
--   workspace:SetAttribute("WeeklyBoardTest", "Private")   -- a485 : ce serveur fait comme un serveur privé (avec
--                                                          -- Features.WeeklyNoPrivate dans ce jeu) ; « Public » : retour
--
-- API (serveur) :
--   WeeklyLeaderboardService.ValueOf(player, stat) -> number   valeur de la semaine (0 sans profil)
--   WeeklyLeaderboardService.Rows(stat) -> { Row }            lignes de la semaine (classement fusionné)
--   WeeklyLeaderboardService.Step(now)                        écrit, lit et récompense ce qui est dû (boucle, bancs)
--   WeeklyLeaderboardService.Now() -> number                  heure UTC du service (os.time + décalage du test)
--   WeeklyLeaderboardService.AddRobux(player, amount) -> boolean   L-975 : Robux dépensés (MonetizationService seulement)
--   WeeklyLeaderboardService.AddDefense(owner, thiefUserId) -> boolean   Cantin 21/12 : une défense réussie (true si comptée)

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Balance = require(Shared.Config.Balance)
local Features = require(Shared.Config.Features)
local Items = require(Shared.Config.Items)
local Mutations = require(Shared.Config.Mutations)
local Rarities = require(Shared.Config.Rarities)
local Weekly = require(Shared.Config.WeeklyLeaderboard)
local Zones = require(Shared.Config.Zones)
local Format = require(Shared.Format)
local Net = require(Shared.Net.Net)

local DataService = require(script.Parent.DataService)
local LeaderboardService = require(script.Parent.LeaderboardService)
local LeaderboardStatueService = require(script.Parent.LeaderboardStatueService)
-- Cantin (05/12) : comptes des développeurs cachés (LeaderboardService.IsHidden ; absent d'un faux service de banc : personne).
local function isHidden(userId: number): boolean
	local check = (LeaderboardService :: any).IsHidden
	return type(check) == "function" and (check :: (number) -> boolean)(userId) == true
end
local UnboxService = require(script.Parent.UnboxService)

type Row = LeaderboardService.Row
type Data = any

local INCOME_ATTRIBUTE = "Income" -- attribut du Player posé par DisplayService (comme LeaderboardService)
local TEST_ATTRIBUTE = "WeeklyBoardTest" -- Studio seulement
local IS_STUDIO = RunService:IsStudio()
local ENABLED: boolean = (Features :: any).WeeklyLeaderboards == true

-- a485 (L-351 question 6) : Features.WeeklyNoPrivate partout, ou WeeklyNoPrivateDev dans le jeu DEV (Config/ProductIds.IsDev,
-- comme les autres nouveautés ; module absent d'un banc : faux, comme en PROD).
local NO_PRIVATE: boolean = (function(): boolean
	local raw = Features :: any
	if raw.WeeklyNoPrivate == true then
		return true
	end
	if raw.WeeklyNoPrivateDev ~= true then
		return false
	end
	local module = Shared.Config:FindFirstChild("ProductIds")
	if module == nil then
		return false
	end
	local ok, ids = pcall(require, module :: any) -- comme Config/Monetization
	return ok and type(ids) == "table" and (ids :: any).IsDev == true
end)()
-- L-975 : Features.WeeklyRobuxBoard partout, ou WeeklyRobuxBoardDev dans le jeu DEV (même lecture que WeeklyNoPrivate).
local ROBUX_ON: boolean = (function(): boolean
	local raw = Features :: any
	if raw.WeeklyRobuxBoard == true then
		return true
	end
	if raw.WeeklyRobuxBoardDev ~= true then
		return false
	end
	local module = Shared.Config:FindFirstChild("ProductIds")
	if module == nil then
		return false
	end
	local ok, ids = pcall(require, module :: any)
	return ok and type(ids) == "table" and (ids :: any).IsDev == true
end)()
-- Cantin 21/12 : Features.WeeklyDefenseBoard partout, ou WeeklyDefenseBoardDev dans le jeu DEV (même lecture).
local DEFENSE_ON: boolean = (function(): boolean
	local raw = Features :: any
	if raw.WeeklyDefenseBoard == true then
		return true
	end
	if raw.WeeklyDefenseBoardDev ~= true then
		return false
	end
	local module = Shared.Config:FindFirstChild("ProductIds")
	if module == nil then
		return false
	end
	local ok, ids = pcall(require, module :: any)
	return ok and type(ids) == "table" and (ids :: any).IsDev == true
end)()
-- Classements suivis : Config/WeeklyLeaderboard.Order, sans WeeklyRobux ni WeeklyDefense quand leur interrupteur est coupé.
local ORDER: { string } = {}
for _, stat in Weekly.Order do
	if stat == "WeeklyDefense" and not DEFENSE_ON then
		continue
	end
	if stat ~= "WeeklyRobux" or ROBUX_ON then
		table.insert(ORDER, stat)
	end
end
local privateTest = false -- Studio : WeeklyBoardTest = « Private »
-- [joueur] = { week, count } : vols de la semaine au moment où il est arrivé dans ce serveur privé (gelés).
local frozenSteals: { [Player]: { week: number, count: number } } = {}

-- a485 : ce serveur ne compte pas pour les classements de la semaine (serveur privé payant, voir l'en-tête).
local function privateServer(): boolean
	if not NO_PRIVATE then
		return false
	end
	if privateTest then
		return true
	end
	local ok, owner = pcall(function(): any
		return (game :: any).PrivateServerOwnerId
	end)
	return ok and type(owner) == "number" and owner ~= 0
end

local WeeklyLeaderboardService = {}
WeeklyLeaderboardService.Priority = 240 -- V0 : après LeaderboardService (100) et UnboxService

local stores: { [string]: any } = {} -- [nom] = OrderedDataStore
local written: { [number]: { [string]: string } } = {} -- [UserId][stat] = « semaine:valeur codée » écrite
local current: { [string]: { Week: number, Rows: { Row } } } = {} -- top lu de la semaine en cours
local ended: { [string]: { [number]: { [number]: number } } } = {} -- a430 : [classement][semaine finie] = { [UserId] = rang }, lu une fois
local defended: { [string]: number } = {} -- Cantin 21/12 : [« propriétaire:voleur » (UserId)] = os.clock du dernier point
local fullSaid: { [Player]: boolean } = {}
local said: { [string]: boolean } = {}
local offset = 0 -- décalage de l'horloge (crochet de test, Studio)
local nextWrite = 0
local nextRead = 0
-- 22/12 (MoneyFixes2212), V0 : secondes après la remise à zéro.
local FINAL_WRITE_SECONDS = 240 -- dernière écriture permise dans le classement fini
local FINAL_READ_SECONDS = 300 -- première lecture du classement fini (60 s de marge : appels en cours, horloges décalées)
local FINAL_RETRY_SECONDS = 15 -- entre deux essais d'écriture
local ERROR_MESSAGE = "Weekly leaderboard (%s): #%d! Something went wrong with your reward. If it's missing, ask for help in our Roblox group."
local finals: { [number]: { Week: number, Values: { [string]: number } } } = {} -- [UserId] = valeurs finales pas encore écrites
local nextFinal = 0
local GIVE_TRIES = 5 -- dons ratés d'une même récompense (une session) avant de laisser passer les semaines suivantes
local FAILED_MAX = 10 -- récompenses refusées gardées dans le profil (au-delà, la plus vieille part ; le journal serveur garde tout)
local giveTries: { [Player]: { [string]: number } } = {} -- [joueur]["stat:semaine"] = dons ratés
-- Empreinte du profil (comme QuestService) ; module absent d'un banc : nil, un don en erreur est toujours noté.
local SilentFix: any = (function(): any
	local ok, result = pcall(function(): any
		return require(Shared.SilentFailFix)
	end)
	return if ok and type(result) == "table" then result else nil
end)()
local seenWeek: number? = nil -- dernière semaine vue par Step

-- 22/12 (Features.MoneyFixes2212 / MoneyFixes2212Dev) : lu à chaque appel ; module absent d'un banc : coupé, comme avant.
local function moneyFixes(): boolean
	local ok, on = pcall(function(): any
		return (require :: any)(Shared.LiveFeatures).On("MoneyFixes2212")
	end)
	return ok and on == true
end

local function sayOnce(key: string, message: string)
	if not said[key] then
		said[key] = true
		if IS_STUDIO then
			print(`[WeeklyLeaderboardService] {message}`)
		else
			warn(`[WeeklyLeaderboardService] {message}`)
		end
	end
end

local function count(value: any): number
	return if type(value) == "number" and value == value and value > 0 and value < math.huge then value else 0
end

function WeeklyLeaderboardService.Now(): number
	return os.time() + offset
end

local function weekNow(): number
	return Weekly.WeekOf(WeeklyLeaderboardService.Now())
end

-- 22/12 (MoneyFixes2212) : garde les valeurs finales de la semaine `week` (compteurs du profil avant leur remise à zéro).
local function keepFinal(userId: number, week: number, board: any, steals: number)
	if WeeklyLeaderboardService.Now() - Weekly.WeekStart(week + 1) >= FINAL_WRITE_SECONDS then
		return
	end
	local raw: { [string]: number } = {
		WeeklyIncome = board.BestIncome,
		WeeklySteals = steals - board.StealsAt,
		WeeklyRobux = count(board.Robux),
		WeeklyDefense = count(board.Defense),
	}
	local values: { [string]: number } = {}
	for _, stat in ORDER do
		values[stat] = Weekly.Encode(stat, raw[stat] or 0)
	end
	finals[userId] = { Week = week, Values = values }
	nextFinal = 0
end

-- Compteurs de la semaine `week` du profil, créés, réparés et remis à zéro au changement de semaine. a430 (L-325 (3)) :
-- la semaine qui se ferme va dans Pending si le joueur y a un revenu ou un vol (elle attend sa récompense) ; 22/12 : ses valeurs
-- finales sont gardées pour être écrites (keepFinal).
local function boardOf(data: Data, week: number, userId: number): any
	local lifetime: any = if type(data.Lifetime) == "table" then data.Lifetime else {}
	local steals = count(lifetime.Steals)
	local board: any = data.WeeklyBoard
	if type(board) ~= "table" then
		board = { Week = 0, BestIncome = 0, StealsAt = steals, Rewarded = {}, Pending = {} }
		data.WeeklyBoard = board
	end
	if type(board.Rewarded) ~= "table" then
		board.Rewarded = {}
	end
	if type(board.Pending) ~= "table" then
		board.Pending = {}
	end
	board.BestIncome = count(board.BestIncome)
	board.StealsAt = math.min(count(board.StealsAt), steals)
	if board.Robux ~= nil then
		board.Robux = count(board.Robux) -- L-975 : champ créé seulement par AddRobux
	end
	if board.Defense ~= nil then
		board.Defense = count(board.Defense) -- champ créé seulement par AddDefense
	end
	if board.Week == week + 1 and moneyFixes() then
		return board -- horloge de ce serveur en retard : semaine déjà commencée ailleurs, compteurs gardés
	end
	if board.Week ~= week then
		local old = board.Week
		if old == week - 1 and moneyFixes() then
			keepFinal(userId, old, board, steals)
		end
		local played = board.BestIncome > 0 or steals > board.StealsAt or count(board.Robux) > 0
		if type(old) == "number" and old >= 1 and old < week and played and table.find(board.Pending, old) == nil then
			table.insert(board.Pending, old)
		end
		board.Week = week
		board.BestIncome = 0
		board.StealsAt = steals
		if board.Robux ~= nil then
			board.Robux = 0
		end
		if board.Defense ~= nil then
			board.Defense = 0
		end
	end
	return board
end

function WeeklyLeaderboardService.ValueOf(player: Player, stat: string): number
	local data = DataService.Get(player)
	if data == nil then
		return 0
	end
	local week = weekNow()
	local board = boardOf(data, week, player.UserId)
	if stat == "WeeklyRobux" then
		return if ROBUX_ON then count(board.Robux) else 0 -- L-975 : serveur privé compris (vrai paiement)
	elseif stat == "WeeklyDefense" then
		return if DEFENSE_ON then count(board.Defense) else 0 -- rien n'y est ajouté dans un serveur privé (AddDefense)
	end
	if privateServer() then
		-- a485 : serveur privé : le revenu de la semaine ne monte pas ; les vols faits ici sont retirés du compte (StealsAt
		-- avance avec eux), qui reste celui de l'arrivée (nouvelle semaine : 0).
		local lifetime: any = if type((data :: any).Lifetime) == "table" then (data :: any).Lifetime else {}
		local steals = count(lifetime.Steals)
		local frozen = frozenSteals[player]
		if frozen == nil or frozen.week ~= week then
			frozen = { week = week, count = math.max(steals - board.StealsAt, 0) }
			frozenSteals[player] = frozen
		end
		board.StealsAt = math.max(steals - frozen.count, 0)
		if stat == "WeeklyIncome" then
			return board.BestIncome
		elseif stat == "WeeklySteals" then
			return steals - board.StealsAt
		end
		return 0
	end
	if stat == "WeeklyIncome" then
		local ok, income = pcall(LeaderboardService.RecordIncome, player)
		if ok and type(income) == "number" and income > board.BestIncome and income < math.huge then
			board.BestIncome = income
		end
		return board.BestIncome
	elseif stat == "WeeklySteals" then
		local lifetime: any = if type((data :: any).Lifetime) == "table" then (data :: any).Lifetime else {}
		return count(lifetime.Steals) - board.StealsAt -- a430 (L-325 (1)) : vols chez un autre joueur seulement
	end
	return 0
end

-- L-975 : ajoute `amount` Robux dépensés par `player` à sa semaine en cours (WeeklyBoard.Robux du profil, sauvegardé avec lui).
-- Appelé par MonetizationService, une fois par achat livré ; le montant est un prix de Config/Monetization. Renvoie true si
-- compté (interrupteur coupé, classements coupés, profil absent, montant invalide : rien). Sans yield.
function WeeklyLeaderboardService.AddRobux(player: Player, amount: number): boolean
	if not ENABLED or not ROBUX_ON then
		return false
	end
	if type(amount) ~= "number" or amount ~= amount or amount <= 0 or amount >= math.huge or amount ~= math.floor(amount) then
		return false
	end
	local data = DataService.Get(player)
	if data == nil then
		return false
	end
	local board = boardOf(data, weekNow(), player.UserId)
	board.Robux = count(board.Robux) + amount
	return true
end

-- Cantin 21/12 : une défense réussie de `owner` contre le voleur `thiefUserId` (WeeklyBoard.Defense du profil). Au plus un point
-- par voleur toutes les Weekly.Defense.SameThiefSeconds s. Renvoie true si compté. Sans yield.
function WeeklyLeaderboardService.AddDefense(owner: Player, thiefUserId: number): boolean
	if not ENABLED or not DEFENSE_ON or privateServer() or owner.UserId == thiefUserId then
		return false
	end
	local data = DataService.Get(owner)
	if data == nil then
		return false
	end
	local now = os.clock()
	for key, at in table.clone(defended) do
		if now - at >= Weekly.Defense.SameThiefSeconds then
			defended[key] = nil
		end
	end
	local pair = `{owner.UserId}:{thiefUserId}`
	if defended[pair] ~= nil then
		return false
	end
	defended[pair] = now
	local board = boardOf(data, weekNow(), owner.UserId)
	board.Defense = count(board.Defense) + 1
	return true
end

-- Branche les défenses (Init, interrupteur allumé). Services cherchés sans erreur : absents d'un banc à liste fixe.
local function watchDefenses()
	local function sibling(folder: Instance, name: string): any
		local module = folder:FindFirstChild(name)
		if module == nil or not module:IsA("ModuleScript") then
			return nil
		end
		local ok, result = pcall(require, module :: any)
		return if ok and type(result) == "table" then result else nil
	end
	local bat: any = sibling(script.Parent, "BatService")
	local onHit: any = if bat ~= nil then bat.OnHit else nil
	if onHit ~= nil then
		(onHit :: any)(function(hitter: Player, target: Player, usage: string)
			if Weekly.Defense.HitUsages[usage] then
				WeeklyLeaderboardService.AddDefense(hitter, target.UserId)
			end
		end)
	end
	-- Objet volé tombé au sol (CarryService « Dropped ») puis repris par son propriétaire : RobRules.Recover est posé par
	-- PvPService.Init (Priority 120, avant ce service) et lu par BatService à chaque ramassage.
	local carry: any = sibling(script.Parent, "CarryService")
	local pvpFolder = script.Parent:FindFirstChild("PvP")
	local rules: any = if pvpFolder then sibling(pvpFolder, "RobRules") else nil
	local wired = carry ~= nil and rules ~= nil and type(carry.GetDrop) == "function" and type(rules.Recover) == "function"
	if not wired then
		return
	end
	local droppedBy: { [any]: number } = setmetatable({}, { __mode = "k" }) :: any -- [payload] = UserId du dernier voleur
	carry.OnCarryEnded(function(player: Player, payload: any, result: string)
		if result == "Dropped" and type(payload) == "table" and payload.Kind == "PlayerItem" then
			droppedBy[payload] = player.UserId
		end
	end)
	local recover = rules.Recover
	rules.Recover = function(owner: Player, dropId: string): boolean
		local payload = carry.GetDrop(dropId) -- avant : la reprise le retire du sol
		local recovered = recover(owner, dropId)
		local thief = if payload ~= nil then droppedBy[payload] else nil
		if recovered == true and thief ~= nil then
			WeeklyLeaderboardService.AddDefense(owner, thief)
		end
		return recovered
	end
end

local function isDev(): boolean
	local ok, name = pcall(DataService.GetStoreName)
	return ok and name ~= Balance.Profiles.StoreName
end

local function storeOf(stat: string, week: number): any
	local name = Weekly.StoreName(stat, isDev(), week)
	if name == nil then
		return nil
	end
	-- a501 : stores à part sur le jeu TEST (suffixe de Config/GameEnv, "" sur DEV et PROD).
	local okSuffix, suffix = pcall(DataService.GetDataSuffix)
	if okSuffix and type(suffix) == "string" then
		name ..= suffix
	end
	if #name > 50 then -- un nom de DataStore Roblox fait 50 caractères au plus
		if not said[`long:{stat}`] then
			said[`long:{stat}`] = true
			warn(`[WeeklyLeaderboardService] nom de store trop long (« {name} », {#name} caractères) : coupé à 50`)
		end
		name = string.sub(name, 1, 50)
	end
	local existing = stores[name]
	if existing ~= nil then
		return existing
	end
	local ok, result = pcall(function(): any
		return DataStoreService:GetOrderedDataStore(name)
	end)
	if not ok or result == nil then
		sayOnce(`open:{stat}`, `OrderedDataStore « {name} » indisponible ({tostring(result)}) : classement de la semaine des joueurs présents seulement`)
		return nil
	end
	stores[name] = result
	return result
end

local function budgetOk(kind: Enum.DataStoreRequestType): boolean
	local ok, budget = pcall(function(): number
		return DataStoreService:GetRequestBudgetForRequestType(kind)
	end)
	return not ok or budget >= Weekly.MinBudget
end

local function valuesOf(player: Player): { [string]: number }
	local values: { [string]: number } = {}
	for _, stat in ORDER do
		values[stat] = Weekly.Encode(stat, WeeklyLeaderboardService.ValueOf(player, stat))
	end
	return values
end

-- 22/12 (MoneyFixes2212) : semaine où écrire les valeurs que valuesOf vient de lire : celle des compteurs du profil (minuit a pu
-- passer pendant l'écriture des joueurs précédents). Coupé : `week`, comme avant.
local function writeWeek(player: Player, week: number): number
	if not moneyFixes() then
		return week
	end
	local data: any = DataService.Get(player)
	local board = if data ~= nil then data.WeeklyBoard else nil
	return if type(board) == "table" and type(board.Week) == "number" then board.Week else week
end

-- Renvoie true si plus rien n'est à écrire (tout est écrit, ou rien ne doit l'être), false si une écriture a manqué.
local function writePlayer(userId: number, week: number, values: { [string]: number }): boolean
	if privateServer() then
		return true -- a485 : serveur privé : rien n'est écrit dans les classements de la semaine
	end
	if isHidden(userId) then
		return true -- Cantin (05/12) : compte de développeur
	end
	local complete = true
	for stat, encoded in values do
		local key = `{week}:{encoded}`
		local mine = written[userId]
		if encoded <= 0 or (mine and mine[stat] == key) then
			continue
		end
		local store = storeOf(stat, week)
		if store == nil then
			complete = false
			continue
		end
		if not budgetOk(Enum.DataStoreRequestType.SetIncrementSortedAsync) then
			complete = false
			sayOnce("budget:write", "budget DataStore trop bas : écriture du classement de la semaine repoussée")
			continue
		end
		local ok, problem = pcall(function()
			store:SetAsync(tostring(userId), encoded)
		end)
		if ok then
			local entry = written[userId] or {}
			entry[stat] = key
			written[userId] = entry
		else
			complete = false
			sayOnce(`write:{stat}`, `écriture du classement {stat} ratée ({tostring(problem)})`)
		end
	end
	return complete
end

-- 22/12 (MoneyFixes2212) : écrit les valeurs finales gardées de `userId` ; abandonnées passé FINAL_WRITE_SECONDS (le classement
-- fini ne bouge plus quand les serveurs le lisent). Yield.
local function writeFinal(userId: number)
	local final = finals[userId]
	if final == nil then
		return
	end
	local late = WeeklyLeaderboardService.Now() - Weekly.WeekStart(final.Week + 1) >= FINAL_WRITE_SECONDS
	if late then
		warn(`[WeeklyLeaderboardService] valeurs finales de la semaine {final.Week} pas écrites à temps pour {userId}`)
	end
	if (late or writePlayer(userId, final.Week, final.Values)) and finals[userId] == final then
		finals[userId] = nil
	end
	if Players:GetPlayerByUserId(userId) == nil then
		written[userId] = nil -- joueur parti
	end
end

-- Top lu d'une semaine (liste triée, valeurs décodées), ou nil si la lecture rate.
local function readTop(stat: string, week: number): { { UserId: number, Value: number } }?
	local store = storeOf(stat, week)
	if store == nil then
		return nil
	end
	if not budgetOk(Enum.DataStoreRequestType.GetSortedAsync) then
		sayOnce("budget:read", "budget DataStore trop bas : lecture du classement de la semaine repoussée")
		return nil
	end
	local ok, result = pcall(function(): any
		return store:GetSortedAsync(false, Weekly.Top):GetCurrentPage()
	end)
	if not ok or type(result) ~= "table" then
		sayOnce(`read:{stat}`, `lecture du classement {stat} (semaine {week}) ratée ({tostring(result)})`)
		return nil
	end
	local list: { { UserId: number, Value: number } } = {}
	for _, item in result do
		local userId = tonumber(item.key)
		local value = Weekly.Decode(stat, item.value)
		if userId and userId > 0 and value > 0 and not isHidden(userId) then
			table.insert(list, { UserId = userId, Value = value })
		end
	end
	table.sort(list, function(a: { UserId: number, Value: number }, b: { UserId: number, Value: number }): boolean
		if a.Value ~= b.Value then
			return a.Value > b.Value
		end
		return a.UserId < b.UserId
	end)
	return list
end

function WeeklyLeaderboardService.Rows(stat: string): { Row }
	local week = weekNow()
	local best: { [number]: number } = {}
	local read = current[stat]
	if read and read.Week == week then
		for _, row in read.Rows do
			best[row.UserId] = math.max(best[row.UserId] or 0, row.Value)
		end
	end
	for _, player in Players:GetPlayers() do
		local value = WeeklyLeaderboardService.ValueOf(player, stat)
		if value > 0 then
			best[player.UserId] = math.max(best[player.UserId] or 0, value)
		end
	end
	local rows: { Row } = {}
	for userId, value in best do
		if isHidden(userId) then
			continue -- Cantin (05/12) : compte de développeur
		end
		table.insert(rows, { UserId = userId, Value = value, Rank = 0 })
	end
	table.sort(rows, function(a: Row, b: Row): boolean
		if a.Value ~= b.Value then
			return a.Value > b.Value
		end
		return a.UserId < b.UserId
	end)
	while #rows > Weekly.Top do
		table.remove(rows)
	end
	for index, row in rows do
		row.Rank = index
	end
	return rows
end

-- Meilleure zone parmi les objets du joueur (zone 1 sans objet) : la même règle que RewardService (paliers de temps de jeu).
local function bestZone(data: Data): number
	-- Cantin 14/12 (Features.GiftZoneVanWeekly) : la règle des cadeaux (Prize/Grant.giftZone) ici aussi : la plus haute zone
	-- braquée (BestHeistZone), bornée aux zones ; coupé, profil sans le champ ou HeistZoneReference coupé : comme avant.
	local okLive, live = pcall(function(): any
		return (require :: any)(Shared.LiveFeatures)
	end)
	local heist = (data :: any).BestHeistZone
	if okLive and type(live) == "table" and live.On("GiftZoneVanWeekly") and live.On("HeistZoneReference") and type(heist) == "number" and heist == heist then
		return math.clamp(math.floor(heist), 1, #Zones)
	end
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

local function notify(player: Player, message: string, kind: string)
	pcall(function()
		Net.Server.Notify:Fire(player, message, kind)
	end)
end

local function grantAura(player: Player, rank: number)
	local auraId = Weekly.AuraId
	if auraId == nil or rank > Weekly.AuraMaxRank then
		return
	end
	-- L-645 (Features.AurasRemoved, Config/AuraMerge) : auras retirées, l'aura du classement n'est plus donnée (V0 : ce n'est
	-- pas un objet de la boutique, rien ne la remplace).
	local okMerge, AuraMerge = pcall(function(): any
		local merge = Shared.Config:FindFirstChild("AuraMerge")
		return if merge ~= nil then (require :: any)(merge) else nil
	end)
	if okMerge and type(AuraMerge) == "table" and (AuraMerge :: any).On() == true then
		return
	end
	local ok, problem = pcall(function()
		local Cosmetic = require(script.Parent.CosmeticService) :: any
		Cosmetic.Grant(player, auraId)
	end)
	if not ok then
		sayOnce("aura", `aura du classement {auraId} pas donnée ({tostring(problem)})`)
	end
end

-- Règle le classement `stat` de la semaine finie `w` pour `player` (voir l'en-tête). Renvoie true si c'est réglé
-- (colis donné, hors du top, ou déjà fait), false s'il faut réessayer (top pas encore lu, inventaire plein). Sans yield.
local function settle(player: Player, data: Data, board: any, stat: string, w: number): boolean
	if Weekly.Stats[stat].NoReward then
		return true -- L-975 : classement sans récompense de rang
	end
	local before = board.Rewarded[stat]
	local done = if type(before) == "number" then before else 0
	if done >= w then
		return true
	end
	local byWeek = ended[stat]
	local ranks = if byWeek then byWeek[w] else nil
	if ranks == nil then
		return false -- top de cette semaine pas encore lu : à la prochaine lecture
	end
	local rank = ranks[player.UserId]
	local tier = if rank then Weekly.RewardFor(rank) else nil
	board.Rewarded[stat] = w -- noté avant le don : jamais deux fois (une erreur pendant le don le perd)
	if tier == nil or rank == nil then
		return true
	end
	local fixes = moneyFixes()
	local mark = if fixes and SilentFix ~= nil then SilentFix.Mark(data) else nil
	local ok, itemUid, reason, itemId = pcall(function(): (string?, string?, string?)
		local uid, why, id = UnboxService.GiveZoneBoxItem(player, tier.Rule, bestZone(data))
		return uid, why, id
	end)
	if fixes and (not ok or (itemUid == nil and reason ~= "InventoryFull")) then
		local what = `récompense {stat} de {player.Name} ({player.UserId}, #{rank}, semaine {w})`
		local why = tostring(if ok then reason else itemUid)
		local message = string.format(ERROR_MESSAGE, (Weekly.BoardNames :: any)[stat] or stat, rank)
		if not ok and (mark == nil or SilentFix.Mark(data) ~= mark) then
			-- L'objet a pu être créé avant l'erreur : jamais redonné, le joueur sait à qui demander.
			warn(`[WeeklyLeaderboardService] {what} en erreur ({why}) : notée, à compenser à la main si rien n'est arrivé`)
			notify(player, message, "Warning")
			return true
		end
		local tries = giveTries[player] or {}
		giveTries[player] = tries
		local key = `{stat}:{w}`
		tries[key] = (tries[key] or 0) + 1
		if tries[key] < GIVE_TRIES or #board.Pending <= 1 then
			board.Rewarded[stat] = before -- rien de donné : elle attend, nouvel essai à la prochaine lecture ou connexion
			sayOnce(`give:{key}:{player.UserId}`, `{what} pas donnée ({why}) : gardée, nouvel essai plus tard`)
			return false
		end
		-- Refus qui dure : les semaines suivantes passent, celle-ci reste écrite dans le profil. Reason : un code court, jamais le
		-- message d'erreur (un texte coupé au milieu d'un accent empêcherait la sauvegarde de tout le profil) ; il est au journal.
		if type(board.Failed) ~= "table" then
			board.Failed = {}
		end
		while #board.Failed >= FAILED_MAX do
			table.remove(board.Failed, 1)
		end
		table.insert(board.Failed, { Stat = stat, Week = w, Rank = rank, Reason = if ok then tostring(reason) else "Error", At = WeeklyLeaderboardService.Now() })
		warn(`[WeeklyLeaderboardService] {what} refusée ({why}) : gardée dans WeeklyBoard.Failed, à compenser à la main`)
		notify(player, message, "Warning")
		return true
	end
	if ok and itemUid == nil and reason == "InventoryFull" then
		board.Rewarded[stat] = before -- rien de donné : nouvel essai à la prochaine lecture ou connexion
		if not fullSaid[player] then
			fullSaid[player] = true
			notify(player, Weekly.Messages.Full, "Warning")
		end
		return false
	end
	if not ok or itemUid == nil or itemId == nil then
		sayOnce(`give:{stat}:{tostring(reason)}`, `récompense {stat} de {player.Name} (#{rank}) pas donnée ({tostring(if ok then reason else itemUid)})`)
		return true
	end
	local def = Items.ById[itemId]
	local entry = (data :: any).Items[itemUid]
	local rarity = if def then Rarities.ById[def.Rarity] else nil
	local name = if def then Mutations.ItemName(def.DisplayName, if entry then entry.Mutation else nil) else tostring(itemId)
	local boardName = (Weekly.BoardNames :: any)[stat] or stat
	notify(player, string.format(Weekly.Messages.Reward, boardName, rank, tier.Label, if rarity then rarity.DisplayName else "", name), "Success")
	grantAura(player, rank)
	print(`[WeeklyLeaderboardService] {player.Name} : #{rank} {stat} semaine {w} : {tier.Label}, {itemId}`)
	return true
end

-- Récompenses des semaines finies qui attendent `player` (WeeklyBoard.Pending), de la plus ancienne à la plus récente ;
-- une semaine sort de Pending quand ses deux classements sont réglés (a430, L-325 (3) : jamais perdue). Sans yield.
local function rewardPlayer(player: Player)
	local data = DataService.Get(player)
	if data == nil or type((data :: any).Items) ~= "table" then
		return
	end
	local board = boardOf(data, weekNow(), player.UserId)
	local pending: { any } = board.Pending
	for index = #pending, 1, -1 do
		if type(pending[index]) ~= "number" then
			table.remove(pending, index) -- réparé : une entrée illisible
		end
	end
	table.sort(pending)
	while #pending > 0 do
		local w: number = pending[1]
		local settled = true
		for _, stat in ORDER do
			if not settle(player, data, board, stat, w) then
				settled = false
			end
		end
		if not settled then
			break -- l'ordre des semaines est gardé : les suivantes attendent celle-ci
		end
		table.remove(pending, 1)
	end
end

local function writeAll(week: number)
	for _, player in Players:GetPlayers() do
		if DataService.Get(player) ~= nil then
			local values = valuesOf(player)
			writePlayer(player.UserId, writeWeek(player, week), values)
		end
	end
end

-- Top d'une semaine finie, lu une fois par serveur (relu tant que la lecture rate).
local function readEnded(stat: string, w: number)
	local byWeek = ended[stat]
	if byWeek == nil then
		byWeek = {}
		ended[stat] = byWeek
	end
	if byWeek[w] ~= nil then
		return
	end
	if WeeklyLeaderboardService.Now() - Weekly.WeekStart(w + 1) < FINAL_READ_SECONDS and moneyFixes() then
		return -- des serveurs écrivent encore leurs valeurs finales : à une prochaine lecture
	end
	local list = readTop(stat, w)
	if list then
		local ranks: { [number]: number } = {}
		for index, item in list do
			ranks[item.UserId] = index
		end
		byWeek[w] = ranks
	end
end

local function readAll(week: number)
	-- Semaines finies à lire : la précédente (pour qui arrive), et chaque semaine qui attend un joueur présent.
	local wanted: { [number]: boolean } = { [week - 1] = true }
	for _, player in Players:GetPlayers() do
		local data = DataService.Get(player)
		if data ~= nil then
			for _, w in boardOf(data, week, player.UserId).Pending do
				if type(w) == "number" and w < week then
					wanted[w] = true
				end
			end
		end
	end
	for _, stat in ORDER do
		local list = readTop(stat, week)
		if list then
			local rows: { Row } = {}
			for index, item in list do
				table.insert(rows, { UserId = item.UserId, Value = item.Value, Rank = index })
			end
			current[stat] = { Week = week, Rows = rows }
		end
		if not Weekly.Stats[stat].NoReward then -- L-975 : top d'une semaine finie lu seulement pour une récompense
			for w in wanted do
				readEnded(stat, w)
			end
		end
	end
	local endsAt = Weekly.WeekStart(week + 1)
	local ranks: { [string]: { [number]: number } } = {}
	for _, stat in ORDER do
		local map: { [number]: number } = {}
		local rows = WeeklyLeaderboardService.Rows(stat)
		for _, row in rows do
			map[row.UserId] = row.Rank
		end
		ranks[stat] = map
		local first = rows[1]
		local shown, problem = pcall(function() -- a430 (L-331) : statue du n° 1
			LeaderboardStatueService.Show(stat, if first then first.UserId else 0)
		end)
		if not shown then
			sayOnce(`statue:{stat}`, `statue du n° 1 {stat} : {tostring(problem)}`)
		end
	end
	for _, player in Players:GetPlayers() do
		if DataService.Get(player) ~= nil then
			player:SetAttribute(Weekly.WeekEndsAttribute, endsAt)
			for _, stat in ORDER do
				player:SetAttribute(Weekly.Stats[stat].RankAttribute, ranks[stat][player.UserId] or 0)
			end
			rewardPlayer(player)
		end
	end
end

function WeeklyLeaderboardService.Step(now: number)
	if not ENABLED then
		return
	end
	local week = weekNow()
	if moneyFixes() then
		if week ~= seenWeek then
			seenWeek = week
			for _, player in Players:GetPlayers() do
				local data = DataService.Get(player)
				if data ~= nil then
					boardOf(data, week, player.UserId) -- minuit : semaine fermée tout de suite, valeurs finales gardées
				end
			end
		end
		if next(finals) ~= nil and now >= nextFinal then
			nextFinal = now + FINAL_RETRY_SECONDS
			for userId in table.clone(finals) do
				writeFinal(userId)
			end
		end
	end
	if now >= nextWrite then
		nextWrite = now + Weekly.WriteInterval
		writeAll(week)
	end
	if now >= nextRead then
		nextRead = now + Weekly.ReadInterval
		readAll(week)
	end
end

local function valueText(stat: string): (number) -> string
	return function(value: number): string
		if stat == "WeeklyIncome" then
			return Format.money(value) .. "/s"
		elseif stat == "WeeklyRobux" then
			return Format.short(value) .. " R$" -- L-975 (V0)
		end
		return Format.short(value)
	end
end

function WeeklyLeaderboardService.Init()
	if not ENABLED then
		return
	end
	for _, stat in ORDER do
		LeaderboardService.AddBoard(stat, {
			Title = Weekly.Stats[stat].Title,
			Rows = function(): { Row }
				return WeeklyLeaderboardService.Rows(stat)
			end,
			Text = valueText(stat),
			MaxRows = Weekly.Top,
		})
	end
	if DEFENSE_ON then
		watchDefenses()
	end
	DataService.OnProfileLoaded(function(player: Player)
		WeeklyLeaderboardService.ValueOf(player, "WeeklyIncome")
		player:GetAttributeChangedSignal(INCOME_ATTRIBUTE):Connect(function()
			WeeklyLeaderboardService.ValueOf(player, "WeeklyIncome")
		end)
		player:SetAttribute(Weekly.WeekEndsAttribute, Weekly.WeekStart(weekNow() + 1))
		rewardPlayer(player) -- top de la semaine finie déjà lu : tout de suite ; sinon à la prochaine lecture
	end)
	DataService.OnProfileReleasing(function(player: Player)
		-- Pas de yield ici : valeurs lues maintenant, écrites en tâche de fond.
		local userId, now, values = player.UserId, weekNow(), valuesOf(player)
		local week = writeWeek(player, now)
		fullSaid[player] = nil
		giveTries[player] = nil
		frozenSteals[player] = nil -- a485 : StealsAt déjà posé par valuesOf (serveur privé), sauvegardé avec le profil
		task.spawn(function()
			writeFinal(userId) -- minuit vient de passer : la semaine finie d'abord (rien de gardé : rien)
			writePlayer(userId, week, values)
			written[userId] = nil
		end)
	end)
end

function WeeklyLeaderboardService.Start()
	if not ENABLED then
		print("[WeeklyLeaderboardService] classements hebdomadaires coupés (Features.WeeklyLeaderboards = false)")
		return
	end
	if IS_STUDIO then
		Workspace:GetAttributeChangedSignal(TEST_ATTRIBUTE):Connect(function()
			local value = Workspace:GetAttribute(TEST_ATTRIBUTE)
			if value == nil then
				return
			end
			Workspace:SetAttribute(TEST_ATTRIBUTE, nil)
			if value == "Rollover" then
				offset += 7 * Weekly.DayLength
				nextWrite, nextRead = 0, 0
				print(`[WeeklyLeaderboardService] test : horloge avancée d'une semaine (semaine {weekNow()})`)
			elseif value == "Private" or value == "Public" then -- a485 : serveur privé simulé (Features.WeeklyNoPrivate)
				privateTest = value == "Private"
				table.clear(frozenSteals)
				print(`[WeeklyLeaderboardService] test : serveur {if privateServer() then "privé : la semaine ne compte rien ici" else "public : la semaine compte"}{if NO_PRIVATE then "" else " (Features.WeeklyNoPrivate coupé dans ce jeu)"}`)
			end
		end)
	end
	local start = os.clock()
	nextWrite = start + Weekly.FirstReadDelay
	nextRead = start + Weekly.FirstReadDelay + 2 -- après la première écriture
	print(`[WeeklyLeaderboardService] classements de la semaine {weekNow()} : top {Weekly.Top} en $/s et en vols, remise à zéro le lundi 00:00 UTC`)
	if privateServer() then -- a485
		print("[WeeklyLeaderboardService] serveur privé : la semaine ne compte rien ici (Features.WeeklyNoPrivate), panneaux et récompenses dues seulement")
	end
	while true do
		local ok, problem = pcall(function()
			WeeklyLeaderboardService.Step(os.clock())
		end)
		if not ok then
			sayOnce(`step:{tostring(problem)}`, tostring(problem))
		end
		task.wait(1)
	end
end

return WeeklyLeaderboardService
