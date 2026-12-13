--!strict
-- AdminSwitchesService (L-892 point 7 / L-857 onglet 4, Clément 13/12 ; règle acceptée : interrupteurs de Config/LiveFeatures.Hot
-- seulement, pour 24 h) : les interrupteurs en direct de l'onglet SWITCHES du panneau admin, sur CE serveur ou sur TOUS. Appelé par
-- AdminPanelService (qui a vérifié l'admin de UserIds et l'interrupteur Features.AdminSwitchesTab / …Dev). Réglages :
-- Config/Admin.PanelV6.Switches.
--
-- Un changement = une surcharge d'admin de Shared/LiveFeatures (LiveFeatures.SetAdmin : la même que la commande « /feature »), pour
-- Switches.Hours h au plus : à la fin, la surcharge est retirée (retour à ConfigService ou au fichier). Seuls les noms de
-- Config/LiveFeatures.Hot (lus au moment de l'action, client et serveur d'accord) ET de la liste d'autorisés Switches.Allowed
-- (relecture profonde du 14/12 : vigiles, poursuite, sons, décor ; tout autre nom, et tout nom ajouté plus tard à Hot, reste
-- verrouillé : Creator Hub ou « /feature » seulement, décision C2) ; value = true, false ou nil (« reset » : retour au défaut).
-- À la fin des 24 h, la surcharge d'admin d'avant le premier changement du panneau (« /feature ») est remise, si la valeur en
-- vigueur est toujours celle du panneau ; un « /feature » posé entre-temps n'est pas touché.
--   - THIS SERVER : appliqué ici seulement.
--   - ALL SERVERS : message { V = 1, Kind = "Switch", Nonce, Name, Value, Reset, At, EndsAt, By, ByName, Job } (os.time()) appliqué
--     ici, écrit dans le MemoryStore (SortedMap Switches.StoreName, clé KeyPrefix .. Name, expiration EndsAt + StoreMargin : un
--     serveur qui démarre le reprend) et publié (MessagingService, sujet Switches.Topic). Chaque message reçu est revalidé (Validate :
--     version, nom permis, expéditeur de Admin.UserIds, heures finies, durée ≤ Hours h, pas dans le futur au-delà de ClockSkew) ; un
--     message plus ancien que le dernier appliqué ou que le dernier reset du même nom est ignoré.
-- Chaque changement va au journal admin (AdminService.Note : AdminLog_v1 en PROD réelle) et dans l'onglet LOG. Interrupteur coupé au
-- démarrage du serveur : ni abonnement, ni relecture, ni minuteur.
--
-- API (AdminPanelService, bancs) :
--   AdminSwitchesService.Permitted(name) -> (ok, raison?)
--   AdminSwitchesService.Command(admin, name, action, scope) -> (ok, message)   action = on, off, reset ; scope = here, all
--   AdminSwitchesService.Validate(data, now) -> (message?, raison?)
--   AdminSwitchesService.Receive(data) -> boolean
--   AdminSwitchesService.Poll() -> boolean
--   AdminSwitchesService.Connect()          abonnement et première relecture (une fois ; Start, ou au premier ALL SERVERS)
--   AdminSwitchesService.List() -> { { Name, Value, Source, Scope?, EndsAt?, Locked? } }

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Admin = require(Shared.Config.Admin)
local Features = require(Shared.Config.Features)
local LiveSettings = require(Shared.Config.LiveFeatures)
local LiveFeatures = require(Shared.LiveFeatures)

local AdminService = require(script.Parent.AdminService)

local S = Admin.PanelV6.Switches
local IS_STUDIO = RunService:IsStudio()
local MAX_SECONDS = S.Hours * 3600

-- Prev : surcharge d'admin en place avant le premier changement du panneau (« /feature »), remise à la fin ; nil = aucune.
export type Applied = { Scope: string, At: number, EndsAt: number, Nonce: string, Value: boolean, Prev: boolean? }

local AdminSwitchesService = {}

local applied: { [string]: Applied } = {}
local resetAt: { [string]: number } = {} -- dernier reset de tous les serveurs vu, par nom (os.time())
local connected = false

local function log(message: string)
	print(`[AdminSwitchesService] {message}`)
end

local function finite(value: any): number?
	return if type(value) == "number" and value == value and value > -math.huge and value < math.huge then value else nil
end

local function listed(userId: any): boolean
	if IS_STUDIO and Admin.StudioEveryone then
		return true
	end
	return type(userId) == "number" and table.find(Admin.UserIds, userId) ~= nil
end

-- L'onglet est-il allumé sur ce serveur ? (panneau v5 et Features.AdminSwitchesTab / …Dev)
local productIds: any = nil
local productIdsRead = false
local function switchOn(name: string): boolean
	local features = Features :: any
	if features[name] == true then
		return true
	end
	if features[name .. "Dev"] ~= true then
		return false
	end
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
function AdminSwitchesService.IsOn(): boolean
	return switchOn("AdminPanelV5") and switchOn("AdminSwitchesTab")
end

function AdminSwitchesService.Permitted(name: any): (boolean, string?)
	if type(name) ~= "string" or (LiveSettings.Hot :: any)[name] ~= true then
		return false, S.Messages.NotHot
	end
	if table.find(S.Allowed, name) == nil then
		return false, S.Messages.Locked -- pas dans la liste d'autorisés : verrouillé
	end
	return true, nil
end

-- Surcharge d'admin de Shared/LiveFeatures (la même que « /feature ») au nom de `who` (un Player, ou { Name, UserId } pour un
-- message d'un autre serveur : la règle d'admin de LiveFeatures, AdminService.IsAdmin, ne regarde alors que Admin.UserIds).
local function override(who: any, name: string, value: boolean?): (boolean, string)
	local ok, okSet, message = pcall(LiveFeatures.SetAdmin :: any, who, name, value)
	if not ok then
		return false, tostring(okSet)
	end
	return okSet == true, if type(message) == "string" then message else ""
end

-- Surcharge d'admin à remettre à la fin : celle d'avant le premier changement du panneau encore en cours, sinon celle en place.
local function previous(name: string): boolean?
	local current = applied[name]
	if current ~= nil then
		return current.Prev
	end
	if LiveFeatures.Source(name) == "Admin" then
		local value = LiveFeatures.Get(name)
		return if type(value) == "boolean" then value else nil
	end
	return nil
end

-- Fin d'une surcharge (Hours h) : si c'est toujours elle, la surcharge d'avant (Prev) revient (nil : retour au défaut).
local function expireLater(name: string, nonce: string, seconds: number, who: any)
	task.delay(math.max(0, seconds), function()
		local current = applied[name]
		if current ~= nil and current.Nonce == nonce then
			applied[name] = nil
			-- Relecture du 14/12 : un « /feature » posé entre-temps (autre valeur) n'est pas effacé.
			if LiveFeatures.Source(name) == "Admin" and LiveFeatures.Get(name) == current.Value then
				override(who, name, current.Prev)
				log(`{name} : surcharge de 24 h finie, {if current.Prev == nil then "retour au défaut" else "/feature d'avant remis"}`)
			end
		end
	end)
end

local function jobId(): string
	local ok, id = pcall(function(): any
		return game.JobId
	end)
	return if ok and type(id) == "string" then id else ""
end

local nonceCount = 0
local function newNonce(): string
	local ok, guid = pcall(function(): any
		return HttpService:GenerateGUID(false)
	end)
	if ok and type(guid) == "string" then
		return guid
	end
	nonceCount += 1
	return `{string.sub(jobId(), 1, 20)}-{os.time()}-{nonceCount}`
end

-- Message reçu (MessagingService ou MemoryStore) : une copie propre, ou nil et la raison.
function AdminSwitchesService.Validate(data: any, now: number): (any, string?)
	if type(data) ~= "table" or data.V ~= 1 or data.Kind ~= "Switch" then
		return nil, "format"
	end
	local permitted = AdminSwitchesService.Permitted(data.Name)
	if not permitted then
		return nil, "interrupteur refusé"
	end
	local by = finite(data.By)
	if by == nil or by ~= math.floor(by) or not listed(by) then
		return nil, "expéditeur pas admin de la liste"
	end
	local at, endsAt = finite(data.At), finite(data.EndsAt)
	if at == nil or endsAt == nil or at > now + S.ClockSkew or endsAt < at or endsAt - at > MAX_SECONDS + 1 then
		return nil, "heures"
	end
	if type(data.Nonce) ~= "string" or #data.Nonce == 0 or #data.Nonce > 64 then
		return nil, "nonce"
	end
	local reset = data.Reset == true
	if not reset and type(data.Value) ~= "boolean" then
		return nil, "valeur"
	end
	local byName = if type(data.ByName) == "string" then string.sub(data.ByName, 1, 40) else tostring(by)
	return { Name = data.Name, Value = if reset then nil else data.Value, Reset = reset, At = at, EndsAt = endsAt, By = by, ByName = byName, Nonce = data.Nonce }, nil
end

-- Applique un message déjà validé ; vrai si quelque chose a changé.
local function apply(message: any, source: string): boolean
	local now = os.time()
	local name: string = message.Name
	local current = applied[name]
	if current ~= nil and (current.Nonce == message.Nonce or current.At > message.At or (current.At == message.At and current.Nonce > message.Nonce)) then
		return false -- déjà appliqué, ou plus ancien que le changement en cours (même seconde : le plus grand nonce gagne)
	end
	local who = { Name = message.ByName, UserId = message.By }
	if message.Reset then
		if (resetAt[name] or -math.huge) >= message.At then
			return false
		end
		resetAt[name] = message.At
		applied[name] = nil
		override(who, name, nil)
		log(`{name} : reset de tous les serveurs ({source}, {message.ByName})`)
		return true
	end
	if message.EndsAt <= now or (resetAt[name] or -math.huge) >= message.At then
		return false -- fini, ou effacé par un reset plus récent
	end
	local prev = previous(name)
	local ok, why = override(who, name, message.Value)
	if not ok then
		log(`{name} : message de tous les serveurs refusé ({why})`)
		return false
	end
	applied[name] = { Scope = "All", At = message.At, EndsAt = message.EndsAt, Nonce = message.Nonce, Value = message.Value, Prev = prev }
	expireLater(name, message.Nonce, message.EndsAt - now, who)
	log(`{name} = {tostring(message.Value)} sur tous les serveurs ({source}, {message.ByName})`)
	return true
end

function AdminSwitchesService.Receive(data: any): boolean
	if not AdminSwitchesService.IsOn() then
		return false
	end
	local message, why = AdminSwitchesService.Validate(data, os.time())
	if message == nil then
		log(`message refusé : {why}`)
		return false
	end
	return apply(message, "MessagingService")
end

local function sortedMap(): any
	local ok, result = pcall(function(): any
		return game:GetService("MemoryStoreService"):GetSortedMap(S.StoreName)
	end)
	return if ok then result else nil
end

function AdminSwitchesService.Poll(): boolean
	if not AdminSwitchesService.IsOn() then
		return false
	end
	local map = sortedMap()
	if map == nil then
		return false
	end
	local ok, items = pcall(function(): any
		return map:GetRangeAsync(Enum.SortDirection.Ascending, S.StoreRange)
	end)
	if not ok or type(items) ~= "table" then
		log(`relecture : {items}`)
		return false
	end
	local changed = false
	local now = os.time()
	for _, item in items do
		local message = if type(item) == "table" then AdminSwitchesService.Validate(item.value, now) else nil
		if message ~= nil and apply(message, "MemoryStore") then
			changed = true
		end
	end
	return changed
end

function AdminSwitchesService.Connect()
	if connected then
		return
	end
	connected = true
	local ok, err = pcall(function()
		game:GetService("MessagingService"):SubscribeAsync(S.Topic, function(packet: any)
			local data = if type(packet) == "table" then packet.Data else nil
			local okReceive, errReceive = pcall(AdminSwitchesService.Receive :: any, data)
			if not okReceive then
				warn(`[AdminSwitchesService] réception : {errReceive}`)
			end
		end)
	end)
	if not ok then
		log(`abonnement à {S.Topic} raté : {err} (relecture du MemoryStore seulement)`)
	end
	AdminSwitchesService.Poll()
end

function AdminSwitchesService.Command(admin: Player, name: string?, action: string?, scope: string?): (boolean, string)
	if not listed(admin.UserId) then
		return false, "Not an admin."
	end
	local permitted, why = AdminSwitchesService.Permitted(name)
	if not permitted then
		return false, string.format(why or S.Messages.NotHot, tostring(name))
	end
	local flag = name :: string
	local value: boolean? = nil
	if action == "on" then
		value = true
	elseif action == "off" then
		value = false
	elseif action ~= "reset" then
		return false, S.Messages.BadAction
	end
	if scope ~= "here" and scope ~= "all" then
		return false, S.Messages.BadScope
	end
	local now = os.time()
	local nonce = newNonce()
	local ok, message
	if scope == "here" then
		local prev = previous(flag)
		ok, message = override(admin, flag, value)
		if ok then
			if value == nil then
				applied[flag] = nil
				resetAt[flag] = now -- un changement de tous les serveurs plus ancien ne revient pas ici à la relecture
			else
				applied[flag] = { Scope = "Here", At = now, EndsAt = now + MAX_SECONDS, Nonce = nonce, Value = value, Prev = prev }
				expireLater(flag, nonce, MAX_SECONDS, admin)
			end
			message = string.format(S.Messages.Here, flag, action :: string)
		end
	else
		local packet = { V = 1, Kind = "Switch", Nonce = nonce, Name = flag, Value = value, Reset = value == nil, At = now, EndsAt = now + MAX_SECONDS, By = admin.UserId, ByName = admin.Name, Job = jobId() }
		local clean = AdminSwitchesService.Validate(packet, now)
		ok = clean ~= nil and apply(clean, "ce serveur")
		if ok then -- relecture profonde du 14/12 : un reset n'est marqué réussi que s'il passe ici aussi
			AdminSwitchesService.Connect()
			local map = sortedMap()
			local saved = map ~= nil and pcall(function()
				map:SetAsync(S.KeyPrefix .. flag, packet, MAX_SECONDS + S.StoreMargin)
			end)
			local sent = pcall(function()
				game:GetService("MessagingService"):PublishAsync(S.Topic, packet)
			end)
			message = if saved or sent then string.format(S.Messages.All, flag, action :: string) else string.format(S.Messages.AllFailed, flag, action :: string)
		else
			message = S.Messages.Refused
		end
	end
	pcall(AdminService.Note, admin, "Switch", `{flag}={action} {scope}`, ok == true, message)
	return ok == true, message
end

-- Interrupteurs de Hot, triés : valeur en vigueur, source, portée et fin d'une surcharge du panneau, verrou.
function AdminSwitchesService.List(): { any }
	local names: { string } = {}
	for name, on in LiveSettings.Hot :: any do
		if on == true then
			table.insert(names, name)
		end
	end
	table.sort(names)
	local out: { any } = {}
	for _, name in names do
		local current: Applied? = applied[name]
		if current ~= nil and (LiveFeatures.Source(name) ~= "Admin" or LiveFeatures.Get(name) ~= current.Value) then
			current = nil -- « /feature » changé ou retiré depuis : la portée et la fin du panneau ne valent plus
		end
		table.insert(out, {
			Name = name,
			Value = LiveFeatures.Get(name) == true,
			Source = LiveFeatures.Source(name),
			Scope = if current then current.Scope else nil,
			EndsAt = if current then current.EndsAt else nil,
			Locked = if AdminSwitchesService.Permitted(name) then nil else true,
		})
	end
	return out
end

function AdminSwitchesService.Start()
	if not AdminSwitchesService.IsOn() then
		return -- coupé : ni abonnement, ni relecture, ni minuteur
	end
	AdminSwitchesService.Connect()
	task.spawn(function()
		while true do
			task.wait(S.PollSeconds)
			local ok, err = pcall(AdminSwitchesService.Poll)
			if not ok then
				warn(`[AdminSwitchesService] relecture : {err}`)
			end
		end
	end)
end

return AdminSwitchesService
