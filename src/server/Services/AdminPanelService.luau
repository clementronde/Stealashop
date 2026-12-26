--!strict
-- AdminPanelService (L-892 point 7 / L-857, Clément 13/12 ; panneau Admin v6, étude agents/fix-1412/etude-admin-v6-rapport.md) :
-- les onglets v6 du panneau admin, côté serveur. Remote AdminPanel(tab, a?, b?, c?) (Net a contrôlé forme et débit) ; réponse au
-- seul admin : AdminPanelData(tab, json) pour une liste, AdminResult(« Panel<tab> », ok, message) pour un refus ou un résultat.
-- Réglages : Config/Admin.PanelV6. Le client n'envoie que des Id : ce service décide et revalide tout.
--
-- Chaque appel, dans l'ordre :
--   1. appelant pas admin de Config/Admin.UserIds (en Studio : tout le monde, Admin.StudioEveryone ; jamais par le seul rang du
--      groupe, que les autres serveurs ne peuvent pas relire) : ignoré, une ligne dans la sortie au plus par minute et par joueur ;
--   2. onglet inconnu : refusé ; panneau v5 coupé (Features.AdminPanelV5 / …Dev) ou interrupteur de l'onglet coupé : refusé ;
--   3. au plus un appel toutes les PanelV6.QueryGap s par admin et par onglet (L-1055, 26/12 : deux onglets de suite passent) ;
--   4. l'onglet répond.
-- Onglets :
--   Log (Features.AdminLogTab / …Dev)  historique des actions admin : lignes récentes de ce serveur (AdminService.Recent) et, en
--                                      PROD réelle seulement, les PanelV6.LogDays dernières clés de jour du journal durable
--                                      AdminLog_v1 (GetAsync, lecture seule, copie gardée LogCacheSeconds s) ; sans doublon, de
--                                      la plus récente à la plus ancienne, PanelV6.LogMax au plus. Arguments ignorés. Audit du
--                                      15/12 (Features.RtbfKeysFix / …Dev) : plus les clés « User_<UserId> » des admins de
--                                      Config/Admin.UserIds (lignes de ces mêmes jours).
--   Mail (Features.AdminMailTab / …Dev) a = jour UTC « AAAA-MM-JJ » (vide : aujourd'hui) parmi les PanelV6.MailDays derniers,
--                                      sinon refusé : messages de ce jour de la DataStore Config/Feedback.Store (Feedback_v1,
--                                      GetAsync, lecture seule, copie MailCacheSeconds s ; jamais en Studio), texte déjà filtré
--                                      par FeedbackService, coupé à MailTextMax caractères, MailMax au plus (les plus récents) ;
--                                      Days = jours proposés, Count = nombre de messages du jour.
--   Switches (Features.AdminSwitchesTab) sans a : interrupteurs de Config/LiveFeatures.Hot (AdminSwitchesService.List) ; a = nom,
--   / …Dev                             b = on, off ou reset, c = here ou all : AdminSwitchesService.Command (journal compris), puis la
--                                      liste à jour ; réussite ou refus dans AdminResult.
--   Poll (Features.AdminPollsTab / …Dev) L-856 : sans a, l'état du sondage en cours (AdminPollService.State ; { Id = "" } sans
--                                      sondage) ; a = « end » : END NOW (AdminPollService.End, journal compris), puis l'état. Le
--                                      lancement passe par son propre remote, AdminPoll (texte trop long pour AdminPanel).
--   Titles (Features.AdminTitlesTab /  L-856 : sans a, les titres de la semaine (AdminTitlesService.Rows : n° 1 de chaque
--   …Dev)                              classement lié, valeur, à qui le titre est donné) ; a = Id d'un titre de la semaine, b = UserId
--                                      du n° 1 vu par l'admin (refusé s'il a changé) : AWARD
--                                      (AdminTitlesService.Award, journal compris ; le gagnant est choisi par le serveur), puis la
--                                      liste. Services cherchés à l'appel (absents d'un banc : onglet coupé).
-- Attribut posé sur chaque admin de UserIds à son arrivée : PanelV6.TabsAttribute = onglets permis (« Log ») ; aucun : absent.
--
-- API (bancs) :
--   AdminPanelService.Request(player, tab, a?, b?, c?) -> (ok, payload ou message)   le traitement d'AdminPanel
--   AdminPanelService.TabsFor(player) -> string?                                       valeur de l'attribut

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Admin = require(Shared.Config.Admin)
local Features = require(Shared.Config.Features)
local Feedback = require(Shared.Config.Feedback)
local Net = require(Shared.Net.Net)

local AdminService = require(script.Parent.AdminService)
local AdminSwitchesService = require(script.Parent.AdminSwitchesService)

local SETTINGS = Admin.PanelV6
local IS_STUDIO = RunService:IsStudio()
local DENY_SECONDS = 60

local AdminPanelService = {}

-- Réponse : contenu (liste) ou nil, message facultatif, et réussite de l'action (absente : contenu présent).
type Handler = (admin: Player, a: string?, b: string?, c: string?) -> (any, string?, boolean?)
type Tab = { Id: string, Switch: string, Handle: Handler }

-- Config/ProductIds (IsDev, pour la variante …Dev), cherché au premier appel ; absent (bancs) : nil.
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

-- Features.<name> (partout) ou <name>Dev (jeu DEV, TEST, LAB), lu à chaque appel.
local function switchOn(name: string): boolean
	local features = Features :: any
	if features[name] == true then
		return true
	end
	return features[name .. "Dev"] == true and isDev()
end

local function listed(player: Player): boolean
	if IS_STUDIO and Admin.StudioEveryone then
		return true
	end
	return table.find(Admin.UserIds, player.UserId) ~= nil
end

local function reply(admin: Player, tab: string, ok: boolean, message: string)
	pcall(function()
		Net.Server.AdminResult:Fire(admin, string.sub(`Panel{tab}`, 1, 32), ok, string.sub(message, 1, 200))
	end)
end

------------------------------------------------------------------------------
-- LOG
------------------------------------------------------------------------------

local dayCache: { [string]: { at: number, entries: { any } } } = {}

-- Lignes d'une clé de jour du journal durable (PROD réelle seulement : il n'est écrit qu'en PROD) ; copie gardée LogCacheSeconds s.
local function readDay(day: string): { any }
	if AdminService.RealEnv() ~= "PROD" then
		return {}
	end
	local cached = dayCache[day]
	if cached ~= nil and os.clock() - cached.at < SETTINGS.LogCacheSeconds then
		return cached.entries
	end
	local entries: { any } = {}
	local ok, value = pcall(function(): any
		return game:GetService("DataStoreService"):GetDataStore(Admin.ProdSafety.LogStore):GetAsync(day)
	end)
	if ok and type(value) == "table" and type(value.Entries) == "table" then
		entries = value.Entries
	elseif not ok then
		warn(`[AdminPanelService] journal {day} illisible : {value}`)
	end
	dayCache[day] = { at = os.clock(), entries = entries } -- même un échec : le budget des DataStores est protégé
	return entries
end

-- Texte coupé à `max` caractères (UTF-8), sans caractère coupé en deux (sinon JSONEncode refuserait toute la réponse) : les
-- octets d'un caractère incomplet en fin de texte sont retirés.
local function text(value: any, max: number): string?
	if type(value) ~= "string" then
		return nil
	end
	local ok, stop = pcall(utf8.offset, value, max + 1)
	local out = if ok and type(stop) == "number" then string.sub(value, 1, stop - 1) else string.sub(value, 1, max)
	local tries = 0
	while utf8.len(out) == nil and tries < 4 do
		out = string.sub(out, 1, -2)
		tries += 1
	end
	return if utf8.len(out) ~= nil then out else ""
end

local function handleLog(_admin: Player): (any, string?)
	local rtbf = switchOn("RtbfKeysFix")
	local list: { any } = {}
	local seen: { [string]: boolean } = {}
	local function add(entry: any)
		if type(entry) ~= "table" or type(entry.t) ~= "number" or type(entry.cmd) ~= "string" then
			return
		end
		local key = `{entry.t}|{tostring(entry.uid)}|{entry.cmd}|{tostring(entry.job)}|{tostring(entry.args)}`
		if rtbf and entry.na == true then
			-- Audit du 15/12 : la copie durable d'une tentative est anonyme (sans uid ni args, commande inconnue = « ? »).
			key = `na|{entry.t}|{if Admin.ById[entry.cmd] ~= nil then entry.cmd else "?"}|{tostring(entry.job)}`
		end
		if seen[key] then
			return
		end
		seen[key] = true
		-- Relecture profonde du 14/12 : tentative d'un non-admin (na) : seulement la commande, son UserId et l'heure.
		local denied = entry.na == true
		table.insert(list, {
			t = entry.t,
			by = if denied then "not admin" else text(entry.by, 40) or "?",
			uid = if type(entry.uid) == "number" then entry.uid else 0,
			cmd = text(entry.cmd, 40),
			target = if denied then nil else text(entry.target, 40),
			args = if denied then "" else text(entry.args, 120) or "",
			ok = entry.ok == true,
			msg = if denied then "" else text(entry.msg, 120) or "",
			na = if denied then true else nil,
			job = string.sub(text(entry.job, 64) or "", 1, 8),
			env = text(entry.env, 24) or "",
		})
	end
	for _, entry in AdminService.Recent() do
		add(entry)
	end
	local now = os.time()
	local days: { [string]: boolean } = {}
	for back = 0, SETTINGS.LogDays - 1 do
		local day = os.date("!%Y-%m-%d", now - back * 86400) :: string
		days[day] = true
		for _, entry in readDay(day) do
			add(entry)
		end
	end
	-- Audit du 15/12 (Features.RtbfKeysFix / …Dev) : les lignes des admins sont aussi dans leur clé LogUserKey .. UserId ; seules
	-- celles des LogDays mêmes jours sont gardées.
	if rtbf then
		for _, userId in Admin.UserIds do
			for _, entry in readDay(Admin.ProdSafety.LogUserKey .. tostring(userId)) do
				if type(entry) == "table" and type(entry.t) == "number" and days[os.date("!%Y-%m-%d", entry.t) :: string] then
					add(entry)
				end
			end
		end
	end
	table.sort(list, function(a: any, b: any): boolean
		return a.t > b.t
	end)
	while #list > SETTINGS.LogMax do
		table.remove(list)
	end
	return { Entries = list, Env = AdminService.RealEnv(), Job = string.sub(game.JobId, 1, 8) }, nil
end

------------------------------------------------------------------------------
-- MAIL
------------------------------------------------------------------------------

local mailCache: { [string]: { at: number, entries: { any } } } = {}

-- Messages d'un jour UTC de la DataStore des boîtes aux lettres (lecture seule ; jamais en Studio, comme FeedbackService).
local function readMail(day: string): { any }
	local cached = mailCache[day]
	if cached ~= nil and os.clock() - cached.at < SETTINGS.MailCacheSeconds then
		return cached.entries
	end
	local entries: { any } = {}
	local ok, value = pcall(function(): any
		return game:GetService("DataStoreService"):GetDataStore(Feedback.Store):GetAsync(day)
	end)
	if ok and type(value) == "table" and type(value.Entries) == "table" then
		entries = value.Entries
	elseif not ok then
		warn(`[AdminPanelService] boîte aux lettres {day} illisible : {value}`)
	end
	mailCache[day] = { at = os.clock(), entries = entries }
	return entries
end

-- a = jour « AAAA-MM-JJ » (vide : aujourd'hui), parmi les PanelV6.MailDays derniers jours UTC ; sinon refusé.
local function handleMail(_admin: Player, a: string?): (any, string?)
	local now = os.time()
	local days: { string } = {}
	for back = 0, SETTINGS.MailDays - 1 do
		table.insert(days, os.date("!%Y-%m-%d", now - back * 86400) :: string)
	end
	local day = if a == nil or a == "" then days[1] else a
	if table.find(days, day) == nil then
		return nil, SETTINGS.Messages.BadDay
	end
	if IS_STUDIO then
		return { Day = day, Days = days, Count = 0, Entries = {} }, SETTINGS.Messages.MailStudio
	end
	local list: { any } = {}
	for _, entry in readMail(day) do
		if type(entry) == "table" and type(entry.t) == "number" and type(entry.text) == "string" then
			table.insert(list, {
				t = entry.t,
				uid = if type(entry.uid) == "number" then entry.uid else 0,
				zone = if type(entry.zone) == "number" then entry.zone else 0,
				kind = text(entry.kind, 8),
				text = text(entry.text, SETTINGS.MailTextMax) or "",
			})
		end
	end
	table.sort(list, function(x: any, y: any): boolean
		return x.t > y.t
	end)
	local count = #list
	while #list > SETTINGS.MailMax do
		table.remove(list)
	end
	return { Day = day, Days = days, Count = count, Entries = list }, nil
end

------------------------------------------------------------------------------
-- SWITCHES
------------------------------------------------------------------------------

-- Sans a : la liste. a = nom de l'interrupteur, b = on, off ou reset, c = here ou all (AdminSwitchesService revalide tout) ;
-- la liste à jour part toujours avec la réponse.
local function handleSwitches(admin: Player, a: string?, b: string?, c: string?): (any, string?, boolean?)
	local message: string? = nil
	local good: boolean? = nil
	if a ~= nil and a ~= "" then
		local ok, text = AdminSwitchesService.Command(admin, a, b, c)
		message, good = text, ok
	end
	return { Entries = AdminSwitchesService.List(), Hours = SETTINGS.Switches.Hours }, message, good
end

------------------------------------------------------------------------------
-- POLL et TITLES (L-856)
------------------------------------------------------------------------------

-- Service voisin cherché à l'appel (pas de require au chargement : absent d'un faux arbre de banc = nil).
local function sibling(name: string): any
	local ok, result = pcall(function(): any
		local module = script.Parent:FindFirstChild(name)
		return if module ~= nil then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end

local function handlePoll(admin: Player, a: string?): (any, string?, boolean?)
	local polls = sibling("AdminPollService")
	if polls == nil then
		return nil, SETTINGS.Messages.Off, false
	end
	local message: string? = nil
	local good: boolean? = nil
	if a == "end" then
		local ok, text = polls.End(admin)
		message, good = text, ok
	end
	return polls.State(admin.UserId) or { Id = "" }, message, good
end

local function handleTitles(admin: Player, a: string?, b: string?): (any, string?, boolean?)
	local titles = sibling("AdminTitlesService")
	if titles == nil then
		return nil, SETTINGS.Messages.Off, false
	end
	local message: string? = nil
	local good: boolean? = nil
	if a ~= nil and a ~= "" then
		local ok, text = titles.Award(admin, a, tonumber(b)) -- b = UserId du n° 1 que l'admin voyait (vérifié, jamais cru)
		message, good = text, ok
	end
	return { Entries = titles.Rows(), Week = titles.Week() }, message, good
end

------------------------------------------------------------------------------
-- Appels
------------------------------------------------------------------------------

local TABS: { Tab } = {
	{ Id = "Log", Switch = "AdminLogTab", Handle = handleLog },
	{ Id = "Mail", Switch = "AdminMailTab", Handle = handleMail },
	{ Id = "Switches", Switch = "AdminSwitchesTab", Handle = handleSwitches },
	{ Id = "Poll", Switch = "AdminPollsTab", Handle = handlePoll }, -- L-856
	{ Id = "Titles", Switch = "AdminTitlesTab", Handle = handleTitles }, -- L-856
}
local byId: { [string]: Tab } = {}
for _, tab in TABS do
	byId[tab.Id] = tab
end

local function tabOn(tab: Tab): boolean
	return switchOn("AdminPanelV5") and switchOn(tab.Switch)
end

local lastAt: { [Player]: { [string]: number } } = {} -- onglet → dernier appel
local deniedAt: { [number]: number } = {}

function AdminPanelService.Request(player: Player, tab: string, a: string?, b: string?, c: string?): (boolean, any)
	if not listed(player) then
		local now = os.clock()
		local last = deniedAt[player.UserId]
		if last == nil or now - last >= DENY_SECONDS then
			deniedAt[player.UserId] = now
			warn(`[AdminPanelService] refusé : {player.Name} ({player.UserId}) n'est pas admin de la liste ({tostring(tab)})`)
		end
		return false, "Not an admin."
	end
	local def = byId[tab]
	if def == nil then
		reply(player, "", false, SETTINGS.Messages.Unknown)
		return false, SETTINGS.Messages.Unknown
	end
	if not tabOn(def) then
		reply(player, tab, false, SETTINGS.Messages.Off)
		return false, SETTINGS.Messages.Off
	end
	local now = os.clock()
	local calls = lastAt[player] or {}
	lastAt[player] = calls
	local last = calls[tab]
	if last ~= nil and now - last < SETTINGS.QueryGap then
		reply(player, tab, false, SETTINGS.Messages.Wait)
		return false, SETTINGS.Messages.Wait
	end
	calls[tab] = now
	local ok, payload, message, good = pcall(def.Handle :: any, player, a, b, c) -- :: any : ancien solveur (pcall à une valeur)
	if not ok then
		warn(`[AdminPanelService] erreur de l'onglet {tab} : {payload}`)
		reply(player, tab, false, "Server error.")
		return false, "Server error."
	end
	if payload ~= nil then
		local okJson, json = pcall(function(): string
			return HttpService:JSONEncode(payload)
		end)
		if okJson and #json <= 100000 then
			pcall(function()
				Net.Server.AdminPanelData:Fire(player, tab, json)
			end)
		else
			warn(`[AdminPanelService] réponse de l'onglet {tab} pas envoyée : {if okJson then "trop longue" else json}`)
		end
	end
	if message ~= nil then
		reply(player, tab, if good ~= nil then good == true else payload ~= nil, message)
	end
	return if good ~= nil then good == true else payload ~= nil, if payload ~= nil then payload else message
end

-- Onglets permis à cet admin (« Log »), nil s'il n'y en a aucun ou s'il n'est pas admin de la liste.
function AdminPanelService.TabsFor(player: Player): string?
	if not listed(player) then
		return nil
	end
	local ids: { string } = {}
	for _, tab in TABS do
		if tabOn(tab) then
			table.insert(ids, tab.Id)
		end
	end
	return if #ids > 0 then table.concat(ids, ",") else nil
end

local function publish(player: Player)
	local value = AdminPanelService.TabsFor(player)
	if player:GetAttribute(SETTINGS.TabsAttribute) ~= value then
		player:SetAttribute(SETTINGS.TabsAttribute, value)
	end
end

function AdminPanelService.Init()
	local remote = (Net.Server :: any).AdminPanel -- absent d'un faux Net de banc : rien
	if remote ~= nil then
		remote:Connect(function(player: Player, tab: string, a: string?, b: string?, c: string?)
			AdminPanelService.Request(player, tab, a, b, c)
		end)
	end
	Players.PlayerAdded:Connect(publish)
	Players.PlayerRemoving:Connect(function(player: Player)
		lastAt[player] = nil
		deniedAt[player.UserId] = nil
	end)
end

function AdminPanelService.Start()
	for _, player in Players:GetPlayers() do
		publish(player)
	end
end

return AdminPanelService
