--!strict
-- TopItemsService (Cantin 21/12 ; Features.TopItems / TopItemsDev, lu au démarrage) : « les joueurs qui ont un gros objet ».
-- Réglages, codage et noms des attributs : Config/TopItems. Écran : TopItemsController (UI_TopItems de Clément).
--
--   - Relevé, toutes les SampleInterval s : les objets exposés de chaque joueur présent (DisplayService.GetExposed) ; le
--     meilleur = le plus gros $/s, à égalité le plus petit numéro de présentoir. Vendu, rangé, tenu par un voleur ou volé :
--     il n'est plus exposé, le suivant prend sa place au relevé d'après.
--   - Liste du serveur (attribut TopItemsServer du Workspace) : le meilleur objet de chacun, avec l'étage où il est. Personne
--     de protégé n'y est désigné : voir PROTECTIONS. Une protection illisible compte comme une protection.
--   - Liste du monde (attribut TopItemsWorld) : un OrderedDataStore, clé « User_<UserId> », un entier par joueur (revenu et
--     objet ensemble). Elle ne dit jamais où est le joueur. Comptes des développeurs cachés, comme dans les classements.
--       Écriture : toutes les WriteInterval s et au départ, seulement si l'objet du joueur a changé ; plus rien d'exposé :
--       sa clé est retirée. Lecture : une page (Rows + SpareRows + comptes cachés) toutes les ReadInterval s ; ratée, la
--       liste d'avant reste. Les joueurs présents y ont toujours leur objet du moment.
--       Noms des absents : une requête groupée (UserService) pour les inconnus seulement.
--   - Le client ne demande rien : aucun remote, rien à valider. Aucune écriture de profil.
-- Coupé : Start s'arrête tout de suite (aucun store ouvert, aucun attribut, aucun écouteur).
--
-- Budget : GetRequestBudgetForRequestType rend toujours 0 pour OrderedList (doc Roblox du 18/12) ; la lecture n'est donc pas
-- retenue par lui, seulement espacée.
--
-- API (serveur ; boucle et bancs) :
--   TopItemsService.Sample(now)      relève les boutiques et publie les deux listes
--   TopItemsService.Sync(now)        écrit et lit ce qui est dû (yield)
--   TopItemsService.ServerRows() -> { Row }, TopItemsService.WorldRows() -> { Row }

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserService = game:GetService("UserService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Balance = require(Shared.Config.Balance)
local Leaderboard = require(Shared.Config.Leaderboard)
local TopItems = require(Shared.Config.TopItems)
local LiveFeatures = require(Shared.LiveFeatures)

local DataService = require(script.Parent.DataService)
local DisplayService = require(script.Parent.DisplayService)
local LeaderboardService = require(script.Parent.LeaderboardService)

type Row = TopItems.Row
type Shown = { Uid: string, Slot: number, ItemId: string, Income: number, Size: string?, Effect: string?, Weight: number? }

-- Qui n'est pas désigné comme cible : { service, fonction(player) -> boolean }. Service absent de l'arbre : rien à lire ;
-- service présent sans la fonction, ou en erreur : le joueur est tenu pour protégé (une ligne dans la sortie).
local PROTECTIONS: { { string } } = {
	{ "NightCycleService", "IsShielded" }, -- 10 premières minutes de jeu
	{ "PvPService", "IsBeginnerProtected" }, -- BeginnerRobShield : 15 min ou sa première porte cassée
	{ "TutorialService", "IsActive" }, -- TutorialSafe : boutique imprenable pendant le tuto
	{ "DisplayService", "IsHidden" }, -- ShopHiddenWhileLoading : objets pas encore visibles
	{ "BaseShieldService", "IsShielded" }, -- L-981 : bouclier de base
}

local TopItemsService = {}
TopItemsService.Priority = 250 -- après LeaderboardService, PvPService et leurs accroches

local shown: { [Player]: { Shown } } = {} -- objets exposés au dernier relevé, du meilleur au moins bon
local seenAt: { [Player]: number } = {} -- premier relevé avec un profil
local written: { [number]: number } = {} -- [UserId] = entier de la dernière écriture réussie (0 : clé retirée)
local world: { [number]: TopItems.Decoded } = {} -- [UserId] = objet dans la liste du monde
local names: { [number]: string } = {}
local store: any = nil
local nextWrite = 0
local nextRead = 0
local said: { [string]: boolean } = {}

local function sayOnce(key: string, message: string)
	if not said[key] then
		said[key] = true
		if RunService:IsStudio() then
			print(`[TopItemsService] {message}`)
		else
			warn(`[TopItemsService] {message}`)
		end
	end
end

-- Relevé ------------------------------------------------------------------------------------------------------------

local function exposedOf(player: Player): { Shown }
	local list: { Shown } = {}
	local data = DataService.Get(player)
	if data == nil then
		return list
	end
	for slot, item in DisplayService.GetExposed(player) do
		local entry: any = data.Items[item.Uid]
		if entry ~= nil and item.Income > 0 and item.Income < math.huge then
			local mutation: any = if type(entry.Mutation) == "table" then entry.Mutation else {}
			table.insert(list, {
				Uid = item.Uid,
				Slot = slot,
				ItemId = item.ItemId,
				Income = item.Income,
				Size = mutation.Size,
				Effect = mutation.Effect,
				Weight = if type(entry.Weight) == "number" then entry.Weight else nil,
			})
		end
	end
	table.sort(list, function(a: Shown, b: Shown): boolean
		if a.Income ~= b.Income then
			return a.Income > b.Income
		end
		return a.Slot < b.Slot
	end)
	return list
end

local function isProtected(player: Player): boolean
	for _, rule in PROTECTIONS do
		local serviceName, check = rule[1], rule[2]
		local module = script.Parent:FindFirstChild(serviceName)
		if module == nil then
			continue
		end
		local ok, result = pcall(function(): any
			return (require :: any)(module)[check](player)
		end)
		if not ok then
			sayOnce(`rule:{serviceName}`, `{serviceName}.{check} : {tostring(result)} (joueurs tenus pour protégés)`)
			return true
		elseif result == true then
			return true
		end
	end
	return false
end

local function isHidden(userId: number): boolean
	return LeaderboardService.IsHidden(userId)
end

local function byValue(a: Row, b: Row): boolean
	if a.Income ~= b.Income then
		return a.Income > b.Income
	end
	return a.UserId < b.UserId
end

function TopItemsService.ServerRows(): { Row }
	local rows: { Row } = {}
	for _, player in Players:GetPlayers() do
		local list = shown[player]
		local best = if list then list[1] else nil
		if best ~= nil and not isProtected(player) then
			table.insert(rows, {
				UserId = player.UserId,
				Name = player.DisplayName,
				ItemId = best.ItemId,
				Size = best.Size,
				Effect = best.Effect,
				Income = best.Income,
				Weight = best.Weight,
				-- Au-delà des présentoirs du bas : places de l'étage et présentoirs bonus, tous deux dans Floor_2.
				Floor = if best.Slot > Balance.Display.MaxSlots then 2 else 1,
			})
		end
	end
	table.sort(rows, byValue)
	return rows
end

function TopItemsService.WorldRows(): { Row }
	local rows: { Row } = {}
	for userId, entry in world do
		if not isHidden(userId) then
			table.insert(rows, {
				UserId = userId,
				Name = names[userId] or "Player",
				ItemId = entry.ItemId,
				Size = entry.Size,
				Effect = entry.Effect,
				Income = entry.Income,
			})
		end
	end
	table.sort(rows, byValue)
	while #rows > TopItems.Rows do
		table.remove(rows)
	end
	return rows
end

local function publish(attribute: string, rows: { Row })
	local text = HttpService:JSONEncode(TopItems.Pack(rows))
	if Workspace:GetAttribute(attribute) ~= text then
		Workspace:SetAttribute(attribute, text)
	end
end

local function publishAll()
	publish(TopItems.ServerAttribute, TopItemsService.ServerRows())
	publish(TopItems.WorldAttribute, TopItemsService.WorldRows())
end

-- Boutique vide : crue seulement après SettleSeconds (elle s'installe un peu après le profil).
local function isSettled(player: Player, now: number): boolean
	local since = seenAt[player]
	return since ~= nil and (#(shown[player] or {}) > 0 or now - since >= TopItems.SettleSeconds)
end

local function setWorld(userId: number, best: Shown?)
	world[userId] = if best
		then { ItemId = best.ItemId, Size = best.Size, Effect = best.Effect, Income = best.Income }
		else nil :: any
end

function TopItemsService.Sample(now: number)
	for _, player in Players:GetPlayers() do
		if DataService.Get(player) ~= nil then
			seenAt[player] = seenAt[player] or now
			shown[player] = exposedOf(player)
			names[player.UserId] = player.DisplayName
			if isSettled(player, now) then
				setWorld(player.UserId, shown[player][1])
			end
		end
	end
	publishAll()
end

-- Liste du monde ----------------------------------------------------------------------------------------------------

local function openStore(): any
	if store == nil then
		local ok, result = pcall(function(): any
			local dev = DataService.GetStoreName() ~= Balance.Profiles.StoreName
			return DataStoreService:GetOrderedDataStore(TopItems.StoreName(dev) .. DataService.GetDataSuffix())
		end)
		if not ok then
			sayOnce("open", `OrderedDataStore indisponible ({tostring(result)}) : liste du monde des joueurs présents seulement`)
			return nil
		end
		store = result
	end
	return store
end

local function budgetOk(kind: string): boolean
	local ok, budget = pcall(function(): number
		return DataStoreService:GetRequestBudgetForRequestType((Enum.DataStoreRequestType :: any)[kind])
	end)
	return not ok or budget >= TopItems.MinBudget
end

-- Range l'objet `best` de `userId` (nil : plus rien d'exposé) s'il a changé depuis la dernière écriture réussie.
local function write(userId: number, best: Shown?)
	local code = if best then TopItems.Encode(best.ItemId, best.Size, best.Effect, best.Income) else 0
	if written[userId] == code or isHidden(userId) then
		return
	end
	local target = openStore()
	if target == nil then
		return
	end
	if not budgetOk(if code > 0 then "OrderedWrite" else "OrderedRemove") then
		sayOnce("budget", "budget DataStore trop bas : écriture repoussée")
		return
	end
	local ok, problem = pcall(function()
		if code > 0 then
			target:SetAsync(TopItems.Key(userId), code)
		else
			target:RemoveAsync(TopItems.Key(userId))
		end
	end)
	if ok then
		written[userId] = code
	else
		sayOnce("write", `écriture ratée ({tostring(problem)})`)
	end
end

-- Noms des joueurs absents de la liste montrée, en une requête ; ratée : « Player », nouvel essai à la lecture suivante.
local function fetchNames()
	local missing: { number } = {}
	for _, row in TopItemsService.WorldRows() do
		if names[row.UserId] == nil then
			table.insert(missing, row.UserId)
		end
	end
	if #missing == 0 then
		return
	end
	local ok, infos = pcall(function(): any
		return UserService:GetUserInfosByUserIdsAsync(missing)
	end)
	if ok and type(infos) == "table" then
		for _, info in infos do
			names[info.Id] = info.DisplayName
		end
	else
		sayOnce("names", `noms illisibles ({tostring(infos)})`)
	end
end

local function read(now: number)
	local target = openStore()
	if target == nil then
		return
	end
	local ok, page = pcall(function(): any
		local size = math.min(Leaderboard.MaxPage, TopItems.Rows + TopItems.SpareRows + #Leaderboard.HiddenUserIds)
		return target:GetSortedAsync(false, size):GetCurrentPage()
	end)
	if not ok or type(page) ~= "table" then
		sayOnce("read", `lecture ratée ({tostring(page)}) : la liste d'avant reste`)
		return
	end
	local fresh: { [number]: TopItems.Decoded } = {}
	for _, item in page do
		local userId = TopItems.UserIdOf(item.key)
		local entry = TopItems.Decode(item.value)
		if userId ~= nil and entry ~= nil then
			fresh[userId] = entry
		end
	end
	world = fresh
	for _, player in Players:GetPlayers() do
		if isSettled(player, now) then
			setWorld(player.UserId, shown[player][1])
		end
	end
	fetchNames()
	publishAll()
end

function TopItemsService.Sync(now: number)
	if now >= nextWrite then
		nextWrite = now + TopItems.WriteInterval
		for _, player in Players:GetPlayers() do
			-- Relu à chaque joueur : l'écriture précédente a pu durer, et ce joueur partir entre-temps.
			if DataService.Get(player) ~= nil and isSettled(player, now) then
				write(player.UserId, shown[player][1])
			end
		end
	end
	if now >= nextRead then
		nextRead = now + TopItems.ReadInterval
		read(now)
	end
end

-- Départ : la boutique est déjà peut-être rangée ; on part du dernier relevé, sans les objets qui ont quitté le profil
-- depuis (vendus ou volés). Rien n'attend ici, l'écriture part en tâche de fond.
local function onReleasing(player: Player)
	local list, settled = shown[player], isSettled(player, os.clock())
	shown[player] = nil
	seenAt[player] = nil
	local data = DataService.Get(player)
	if list == nil or not settled or data == nil then
		return
	end
	local best: Shown? = nil
	for _, item in list do
		if data.Items[item.Uid] ~= nil then
			best = item
			break
		end
	end
	local userId = player.UserId
	setWorld(userId, best)
	task.spawn(function()
		write(userId, best)
		written[userId] = nil -- il peut changer d'objet sur un autre serveur
	end)
end

function TopItemsService.Start()
	if not LiveFeatures.On("TopItems") then
		return
	end
	DataService.OnProfileReleasing(onReleasing)
	local start = os.clock()
	nextWrite = start + TopItems.WriteInterval
	nextRead = start + TopItems.FirstReadDelay
	local function every(seconds: number, step: (now: number) -> ())
		while true do
			local ok, problem = pcall(step :: any, os.clock())
			if not ok then
				sayOnce(`step:{tostring(problem)}`, tostring(problem))
			end
			task.wait(seconds)
		end
	end
	task.spawn(every, 1, TopItemsService.Sync) -- à part : une requête lente ne retarde pas les relevés
	every(TopItems.SampleInterval, TopItemsService.Sample)
end

return TopItemsService
