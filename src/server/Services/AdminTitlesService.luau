--!strict
-- AdminTitlesService (L-856, Clément ; L-892 point 8 « OK V0 », ajout du 14/12 ; Features.AdminTitlesTab / AdminTitlesTabDev) :
-- onglet TITLES du panneau admin (maquette UI-019 v7), côté serveur. Réglages : Config/Admin.PanelV6.Titles.
--
-- Titres de la semaine (Config/Titles, Weekly : Fastest, Richest, BestThief), remis à zéro le lundi 00:00 UTC (semaine de
-- Config/WeeklyLeaderboard) :
--   - Rows() : une ligne par titre : n° 1 du classement lié (Titles.Weekly[i].Board : Speed = LeaderboardService, tous les temps ;
--     WeeklyIncome, WeeklySteals = WeeklyLeaderboardService, la semaine), sa valeur, et à qui le titre est déjà donné cette
--     semaine (MemoryStore, copie de CacheSeconds s) ;
--   - Award(admin, id) (AWARD ; remote AdminPanel, onglet « Titles », a = Id ; AdminPanelService) : admin de Config/Admin.UserIds
--     seulement (en Studio : tout le monde), interrupteur, Id connu. Le gagnant est choisi par le serveur (n° 1 du moment, jamais
--     un UserId venu du client ; expected = UserId que l'admin voyait dans la liste : refusé s'il n'est plus le n° 1). Une fois
--     par semaine et par titre, même sur deux serveurs : MemoryStore MemoryMap, clé « W<semaine>_<Id> », UpdateAsync qui refuse
--     une clé prise par un AUTRE joueur (expire à la fin de la semaine + MemoryMargin ; prise par le même : l'écriture qui suit
--     est refaite, sans doublon, pour qu'une panne entre les deux ne bloque pas le titre jusqu'au lundi ; écriture ratée : la clé
--     n'est rendue que si CET appel l'a prise, sinon « Already »). Puis la
--     DataStore Store (nom + « _DEV » hors PROD + suffixe TEST de DataService), clé = UserId du gagnant (RTBF),
--     { Week, Ids }, UpdateAsync ; budget sous MinBudget ou écriture ratée : refusé, la clé MemoryStore est retirée. Journal
--     (AdminService.Note « AwardTitle »). Le serveur du gagnant relit sa clé (MessagingService Topic : le message ne porte que
--     l'UserId, rien n'est cru : la DataStore fait foi) ;
--   - Owned(player) : titres de la semaine du joueur (clé lue à l'arrivée, GetAsync, budget vérifié), seulement pour la
--     semaine en cours ; au changement de semaine, les titres de chaque joueur présent sont remis (PlayerTitleService.Republish).
-- GIVE TITLE pour toujours (champ TitlesGranted du profil) : PlayerTitleService, qui demande On() ici.
-- Coupé : rien n'est lu ni écrit, aucun titre de la semaine ; onglet refusé.
--
-- API (serveur, bancs) :
--   AdminTitlesService.On() -> boolean
--   AdminTitlesService.Rows() -> { { Id, Label, UserId, Value, AwardedTo } }
--   AdminTitlesService.Award(admin, id, expected?) -> (ok, message)
--   AdminTitlesService.Owned(player) -> { string }        titres de la semaine possédés (vide : aucun, ou coupé)
--   AdminTitlesService.Load(player)                       relit la clé du joueur (yield)
--   AdminTitlesService.Week() -> number
--   AdminTitlesService.Connect()                          abonnement au Topic (dans Start)

local DataStoreService = game:GetService("DataStoreService")
local MemoryStoreService = game:GetService("MemoryStoreService")
local MessagingService = game:GetService("MessagingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Admin = require(Shared.Config.Admin)
local Balance = require(Shared.Config.Balance)
local Features = require(Shared.Config.Features)
local Titles = require(Shared.Config.Titles)
local Weekly = require(Shared.Config.WeeklyLeaderboard)
local Format = require(Shared.Format)

local AdminService = require(script.Parent.AdminService)
local DataService = require(script.Parent.DataService)

local SETTINGS = Admin.PanelV6.Titles
local MESSAGES = SETTINGS.Messages
local IS_STUDIO = RunService:IsStudio()
local DENY_SECONDS = 60

local AdminTitlesService = {}

type Held = { Week: number, Ids: { string } }

local held: { [number]: Held } = {} -- UserId → clé lue (joueurs présents)
local awardedCache: { at: number, week: number, map: { [string]: number } }? = nil
local deniedAt: { [number]: number } = {}

local productIds: any = nil
local productIdsRead = false
local function isDev(): boolean
	if not productIdsRead then
		productIdsRead = true
		local ok, result = pcall(function(): any
			local module = Shared.Config:FindFirstChild("ProductIds")
			return if module ~= nil then (require :: any)(module) else nil
		end)
		productIds = if ok and type(result) == "table" then result else nil
	end
	return productIds ~= nil and productIds.IsDev == true
end

function AdminTitlesService.On(): boolean
	local features = Features :: any
	return features.AdminTitlesTab == true or (features.AdminTitlesTabDev == true and isDev())
end

-- Audit du 15/12 (Features.RtbfKeysFix / …Dev, droit à l'effacement) : la ligne du journal d'un AWARD. Allumé, sans l'UserId du
-- gagnant (un autre joueur que l'admin : la ligne va dans la clé de l'admin) ; coupé, « Id → UserId » et le message, comme avant.
local function note(admin: Player, defId: string, holder: number, ok: boolean, message: string, anonymous: string?)
	local features = Features :: any
	if features.RtbfKeysFix == true or (features.RtbfKeysFixDev == true and isDev()) then
		AdminService.Note(admin, "AwardTitle", defId, ok, anonymous or message)
	else
		AdminService.Note(admin, "AwardTitle", `{defId} → {holder}`, ok, message)
	end
end

function AdminTitlesService.Week(): number
	return Weekly.WeekOf(os.time())
end

local function listed(player: Player): boolean
	if IS_STUDIO and Admin.StudioEveryone then
		return true
	end
	return table.find(Admin.UserIds, player.UserId) ~= nil
end

local function weeklyDef(id: string): { Id: string, Board: string }?
	for _, def in SETTINGS.Weekly do
		if def.Id == id then
			return def
		end
	end
	return nil
end

-- Service voisin cherché au premier besoin (pas de require croisé au chargement ; absent d'un banc : nil).
local function sibling(name: string): any
	local ok, result = pcall(function(): any
		local module = script.Parent:FindFirstChild(name)
		return if module ~= nil then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end

local function storeName(): string
	local name = SETTINGS.Store
	local okName, profiles = pcall(DataService.GetStoreName)
	if okName and profiles ~= Balance.Profiles.StoreName then
		name ..= "_DEV"
	end
	local okSuffix, suffix = pcall(DataService.GetDataSuffix)
	if okSuffix and type(suffix) == "string" then
		name ..= suffix
	end
	return name
end

local function budgetOk(kind: Enum.DataStoreRequestType): boolean
	local ok, budget = pcall(function(): number
		return DataStoreService:GetRequestBudgetForRequestType(kind)
	end)
	return ok and budget >= SETTINGS.MinBudget
end

local function memoryKey(week: number, id: string): string
	return `W{week}_{id}`
end

local function memoryMap(): any
	return MemoryStoreService:GetSortedMap(SETTINGS.MemoryMap)
end

-- Clé lue → { Week, Ids } lisible (Ids connus de Config/Titles, Weekly), ou nil.
local function readable(value: any): Held?
	if type(value) ~= "table" or type(value.Week) ~= "number" or type(value.Ids) ~= "table" then
		return nil
	end
	local ids: { string } = {}
	for _, id in value.Ids do
		if type(id) == "string" and weeklyDef(id) ~= nil and table.find(ids, id) == nil then
			table.insert(ids, id)
		end
	end
	return { Week = value.Week, Ids = ids }
end

function AdminTitlesService.Owned(player: Player): { string }
	if not AdminTitlesService.On() then
		return {}
	end
	local entry = held[player.UserId]
	if entry == nil or entry.Week ~= AdminTitlesService.Week() then
		return {}
	end
	return table.clone(entry.Ids)
end

local function republish(player: Player)
	local titles = sibling("PlayerTitleService")
	if titles ~= nil and type(titles.Republish) == "function" then
		pcall(titles.Republish, player)
	end
end

function AdminTitlesService.Load(player: Player)
	if not AdminTitlesService.On() then
		return
	end
	if not budgetOk(Enum.DataStoreRequestType.GetAsync) then
		warn(`[AdminTitlesService] budget DataStore trop bas : titres de la semaine de {player.Name} pas lus`)
		return
	end
	local ok, value = pcall(function(): any
		return DataStoreService:GetDataStore(storeName()):GetAsync(tostring(player.UserId))
	end)
	if not ok then
		warn(`[AdminTitlesService] titres de la semaine de {player.Name} illisibles : {value}`)
		return
	end
	if player.Parent ~= Players then
		return
	end
	held[player.UserId] = readable(value) or { Week = 0, Ids = {} }
	republish(player)
end

-- n° 1 du classement `board` : UserId et valeur (0, 0 : personne).
local function leader(board: string): (number, number)
	local service: any = if board == "Speed" then sibling("LeaderboardService") else sibling("WeeklyLeaderboardService")
	if service == nil then
		return 0, 0
	end
	local ok, rows = pcall(service.Rows, board)
	if not ok or type(rows) ~= "table" or type(rows[1]) ~= "table" then
		return 0, 0
	end
	local first = rows[1]
	return if type(first.UserId) == "number" then first.UserId else 0, if type(first.Value) == "number" then first.Value else 0
end

local function valueText(board: string, value: number): string
	if board == "Speed" then
		return `{Format.short(value)} speed`
	elseif board == "WeeklyIncome" then
		return `{Format.money(value)}/s`
	end
	return `{Format.short(value)} steals`
end

-- À qui chaque titre est donné cette semaine (MemoryStore ; copie de CacheSeconds s).
local function awarded(week: number): { [string]: number }
	local cache = awardedCache
	if cache ~= nil and cache.week == week and os.clock() - cache.at < SETTINGS.CacheSeconds then
		return cache.map
	end
	local map: { [string]: number } = {}
	local ok, problem = pcall(function()
		local store = memoryMap()
		for _, def in SETTINGS.Weekly do
			local value = store:GetAsync(memoryKey(week, def.Id))
			if type(value) == "number" then
				map[def.Id] = value
			end
		end
	end)
	if not ok then
		warn(`[AdminTitlesService] titres donnés illisibles : {problem}`)
	end
	awardedCache = { at = os.clock(), week = week, map = map }
	return map
end

function AdminTitlesService.Rows(): { any }
	local week = AdminTitlesService.Week()
	local given = awarded(week)
	local rows: { any } = {}
	for _, def in SETTINGS.Weekly do
		local title = Titles.ById[def.Id]
		local userId, value = leader(def.Board)
		table.insert(rows, {
			Id = def.Id,
			Label = if title then title.Label else def.Id,
			UserId = userId,
			Value = if userId > 0 then valueText(def.Board, value) else "",
			AwardedTo = given[def.Id] or 0,
		})
	end
	return rows
end

function AdminTitlesService.Award(admin: Player, id: any, expected: number?): (boolean, string)
	if not listed(admin) then
		local at = os.clock()
		local last = deniedAt[admin.UserId]
		if last == nil or at - last >= DENY_SECONDS then
			deniedAt[admin.UserId] = at
			warn(`[AdminTitlesService] refusé : {admin.Name} ({admin.UserId}) n'est pas admin de la liste`)
		end
		return false, "Not an admin."
	end
	if not AdminTitlesService.On() then
		return false, Admin.PanelV6.Messages.Off
	end
	local def = if type(id) == "string" then weeklyDef(id) else nil
	if def == nil or Titles.ById[def.Id] == nil then
		return false, MESSAGES.Unknown
	end
	local holder = leader(def.Board)
	if holder <= 0 then
		return false, MESSAGES.NoHolder
	end
	if expected ~= nil and expected ~= holder then
		return false, MESSAGES.Changed
	end
	if not budgetOk(Enum.DataStoreRequestType.UpdateAsync) then
		note(admin, def.Id, holder, false, MESSAGES.Budget)
		return false, MESSAGES.Budget
	end
	local week = AdminTitlesService.Week()
	local key = memoryKey(week, def.Id)
	local expires = math.max(60, Weekly.WeekStart(week + 1) - os.time() + SETTINGS.MemoryMargin)
	local wasFree = false
	local okMemory, taken = pcall(function(): any
		return memoryMap():UpdateAsync(key, function(old: any): any
			wasFree = old == nil -- remis à chaque appel : la transformation peut être rejouée
			if old ~= nil and old ~= holder then
				return nil -- déjà donné à un autre cette semaine : rien ne change
			end
			return holder -- libre, ou déjà à lui (écriture refaite)
		end, expires)
	end)
	if not okMemory then
		note(admin, def.Id, holder, false, MESSAGES.Failed)
		return false, MESSAGES.Failed
	end
	if taken ~= holder then
		awardedCache = nil
		note(admin, def.Id, holder, false, MESSAGES.Already)
		return false, MESSAGES.Already
	end
	local okStore, saved = pcall(function(): any
		return DataStoreService:GetDataStore(storeName()):UpdateAsync(tostring(holder), function(old: any): any
			local entry = readable(old)
			local ids: { string } = if entry ~= nil and entry.Week == week then entry.Ids else {}
			if table.find(ids, def.Id) == nil then
				table.insert(ids, def.Id)
			end
			return { Week = week, Ids = ids }
		end)
	end)
	if not okStore or readable(saved) == nil then
		awardedCache = nil
		if not wasFree then
			-- Clé déjà à lui avant cet appel (AWARD d'avant) : elle reste, sinon le titre pourrait aller à un autre cette semaine.
			note(admin, def.Id, holder, false, MESSAGES.Already)
			return false, MESSAGES.Already
		end
		pcall(function()
			memoryMap():RemoveAsync(key) -- prise par cet appel : rendue, l'AWARD pourra être refait
		end)
		note(admin, def.Id, holder, false, MESSAGES.Failed)
		return false, MESSAGES.Failed
	end
	awardedCache = nil
	local winner = Players:GetPlayerByUserId(holder)
	if winner ~= nil then
		held[holder] = readable(saved) :: Held
		republish(winner)
	end
	task.spawn(function()
		pcall(function()
			MessagingService:PublishAsync(SETTINGS.Topic, { UserId = holder })
		end)
	end)
	local title = Titles.ById[def.Id]
	local message = string.format(MESSAGES.Awarded, tostring(holder), if title then title.Label else def.Id)
	note(admin, def.Id, holder, true, message, string.format(MESSAGES.Awarded, "a player", if title then title.Label else def.Id))
	return true, message
end

function AdminTitlesService.Init()
	DataService.OnProfileLoaded(function(player: Player)
		if AdminTitlesService.On() then
			task.spawn(AdminTitlesService.Load, player)
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		held[player.UserId] = nil
		deniedAt[player.UserId] = nil
	end)
end

-- Abonnement au signal « relis la clé de ce joueur » (dans Start ; bancs).
function AdminTitlesService.Connect()
	pcall(function()
		MessagingService:SubscribeAsync(SETTINGS.Topic, function(message: any)
			local data = if type(message) == "table" then message.Data else nil
			local userId = if type(data) == "table" then data.UserId else nil
			local player = if type(userId) == "number" then Players:GetPlayerByUserId(userId) else nil
			if player ~= nil and AdminTitlesService.On() then
				AdminTitlesService.Load(player) -- la DataStore fait foi, le message n'est qu'un signal
			end
		end)
	end)
end

function AdminTitlesService.Start()
	if not AdminTitlesService.On() then
		return -- coupé au démarrage : ni abonnement ni boucle (allumé plus tard : les titres suivent à la prochaine arrivée)
	end
	task.spawn(AdminTitlesService.Connect)
	-- Lundi 00:00 UTC : les titres de la semaine finie disparaissent (attributs remis).
	local week = AdminTitlesService.Week()
	while true do
		task.wait(60)
		local now = AdminTitlesService.Week()
		if now ~= week then
			week = now
			for _, player in Players:GetPlayers() do
				republish(player)
			end
		end
	end
end

return AdminTitlesService
