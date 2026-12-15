--!strict
-- FeedbackService (Clément, 11/12, validé par Cantin ; Features.FeedbackBox / FeedbackBoxDev) : la boîte aux lettres du hub,
-- côté serveur. Règles et textes : Config/Feedback ; remotes : SendFeedback (client -> serveur), FeedbackResult (réponse).
--
-- SendFeedback(text) : Net a contrôlé la forme (texte de 1 à 1200 octets UTF-8) et le débit. Le service, dans l'ordre :
--   1. interrupteur coupé : « Disabled » ; profil pas chargé : « Unavailable » ;
--   2. nettoie le texte (Feedback.Normalize) et mesure en caractères : vide, trop court (< MinLength), trop long (> MaxLength) ;
--   3. délai : au moins CooldownSeconds s depuis le dernier message (profil Feedback.At, relu dans la file en mémoire) ;
--      limite du jour : au plus PerDay messages par jour UTC (profil Feedback.Day / Count, valable sur tous les serveurs) ;
--   4. FILTRE (TextService:FilterStringAsync, GetNonChatStringForBroadcastAsync, yield) : un échec = « FilterFailed », rien
--      n'est compté ni gardé, le joueur peut réessayer. Un seul message à la fois par joueur (pendant le filtre) ;
--   5. note le message dans le profil (Count + 1, At), le met dans la file { t, uid, v (PlaceVersion), zone (meilleure zone de
--      ses objets), job, text (filtré) } et répond « Sent » (FeedbackResult + Notify de remerciement).
-- Le texte brut n'est jamais gardé : seul le texte filtré part dans la file.
--
-- Stockage : DataStore Config/Feedback.Store (« Feedback_v1 »), une clé par jour UTC, valeur { Entries, Lost, Trimmed }. La
-- file est en mémoire (au plus MaxQueue ; au-delà, les plus anciens sont perdus et comptés), vidée toutes les FlushSeconds s
-- et à la fermeture du serveur : une UpdateAsync par jour présent dans la file, clé bornée à MaxPerKey (comme le journal
-- d'admin AdminLog_v1 d'AdminService). Écriture ratée : les messages restent dans la file pour le prochain tour. En Studio :
-- aucune écriture (une ligne dans la sortie), pour ne jamais toucher les vraies DataStores. Audit du 15/12
-- (Features.RtbfKeysFix / …Dev, droit à l'effacement) : l'entrée écrite dans la clé du jour n'a plus de uid (la file le garde).
--
-- Lire les messages : commande de chat « /feedback [n] » (TextChatCommand, admin seulement, AdminService.IsAdmin) : les n
-- derniers (10 par défaut, 30 au plus) sont écrits dans la sortie du serveur (F9 > Server Log) avec la date, le UserId, la
-- zone et la version ; un résumé part en Notify. Ou Open Cloud DataStore (voir Config/Feedback).
--
-- Repli DEV seulement : sans objet taggé FeedbackBox dans la map, une petite pièce de repli est posée près du point
-- d'apparition (Config/Feedback.FallbackName, dans Workspace/_FEEDBACK_FALLBACK, jamais lue par la map).
--
-- API (bancs) :
--   FeedbackService.Submit(player, text) -> status     le traitement de SendFeedback (yield : filtre) ; status = clé de Messages
--     (L-858, Features.FeedbackKind : text commence par « [BUG] » ou « [IDEA] » ; sinon « BadKind » ; entrée { …, kind })
--   FeedbackService.FlushLog()                         vide la file (yield)
--   FeedbackService.Latest(n) -> { Entry }             les n derniers messages (file + DataStore), du plus récent au plus ancien
--   FeedbackService.Handle(player, text) -> (boolean, string)   la commande « /feedback »
--   FeedbackService.QueueSize() -> number

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Feedback = require(Shared.Config.Feedback)
local Items = require(Shared.Config.Items)
local Zones = require(Shared.Config.Zones)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)

local DataService = require(script.Parent.DataService)

local IS_STUDIO = RunService:IsStudio()
local MAX_REPLY = 200 -- caractères montrés dans la notification (Notify)
local COMMAND_NAME = "FeedbackCommand"

export type Entry = {
	t: number, -- os.time()
	uid: number,
	v: number, -- PlaceVersion
	zone: number, -- meilleure zone des objets du joueur
	job: string,
	text: string, -- texte filtré
	kind: string?, -- L-858 : « bug » ou « idea » (Features.FeedbackKind) ; absent interrupteur coupé
}

local FeedbackService = {}

local enabled = false
local kindOn = false -- L-858 : le texte porte un préfixe de catégorie (Features.FeedbackKind), lu au démarrage
local queue: { Entry } = {}
local lost = 0 -- messages perdus (file pleine) pas encore écrits
local flushing = false
local dataStore: any = nil
local pending: { [Player]: boolean } = {} -- un message à la fois par joueur (pendant le filtre)
local lastAt: { [Player]: number } = {} -- dernier message accepté, ce serveur (os.time())

local function log(message: string)
	if IS_STUDIO then
		print(`[FeedbackService] {message}`)
	end
end

local function jobId(): string
	local ok, id = pcall(function(): any
		return game.JobId
	end)
	return if ok and type(id) == "string" then id else ""
end

local function placeVersion(): number
	local ok, version = pcall(function(): any
		return game.PlaceVersion
	end)
	return if ok and type(version) == "number" then version else 0
end

-- Meilleure zone des objets du profil (zone 1 sans objet).
local function bestZone(data: any): number
	local best = 1
	local items = data.Items
	if type(items) ~= "table" then
		return best
	end
	for _, entry in items do
		local def = if type(entry) == "table" then Items.ById[entry.Id] else nil
		local zone = if def then def.Zone or entry.Zone else nil
		if type(zone) == "number" and Zones[zone] ~= nil and zone > best then
			best = zone
		end
	end
	return best
end

------------------------------------------------------------------------------
-- File et DataStore
------------------------------------------------------------------------------

local function pushEntries(entries: { Entry }, atFront: boolean)
	if atFront then
		for index = #entries, 1, -1 do
			table.insert(queue, 1, entries[index])
		end
	else
		for _, entry in entries do
			table.insert(queue, entry)
		end
	end
	while #queue > Feedback.MaxQueue do
		table.remove(queue, 1) -- les plus anciens
		lost += 1
	end
end

-- DataStore demandée une fois (nil si indisponible : rien n'est écrit, la file attend).
local function store(): any
	if dataStore ~= nil then
		return dataStore
	end
	local ok, result = pcall(function(): any
		return game:GetService("DataStoreService"):GetDataStore(Feedback.Store)
	end)
	if ok and result ~= nil then
		dataStore = result
		return result
	end
	warn(`[FeedbackService] DataStore {Feedback.Store} indisponible ({result}), messages gardés en mémoire`)
	return nil
end

function FeedbackService.QueueSize(): number
	return #queue
end

-- Vide la file : une UpdateAsync par jour UTC. Jamais d'erreur ; Studio : aucune écriture.
function FeedbackService.FlushLog()
	if flushing or #queue == 0 then
		return
	end
	if IS_STUDIO then
		return -- aucune écriture en Studio : les messages restent en mémoire (lisibles par « /feedback »)
	end
	flushing = true
	local batch = queue
	local lostNow = lost
	queue = {}
	lost = 0
	local ds = store()
	if ds == nil then
		pushEntries(batch, true)
		lost += lostNow
		flushing = false
		return
	end
	-- Audit du 15/12 (Features.RtbfKeysFix, droit à l'effacement) : la clé du jour est partagée, l'entrée y est écrite sans uid.
	local anonymous = LiveFeatures.On("RtbfKeysFix")
	local days: { [string]: { Entry } } = {}
	local order: { string } = {}
	for _, entry in batch do
		local day = Feedback.DayKey(entry.t)
		if days[day] == nil then
			days[day] = {}
			table.insert(order, day)
		end
		table.insert(days[day], entry)
	end
	local failed: { Entry } = {}
	for index, day in order do
		local entries = days[day]
		local lostHere = if index == 1 then lostNow else 0
		local ok, err = pcall(function()
			ds:UpdateAsync(day, function(old: any): any
				local value = if type(old) == "table" then old else {}
				local list = if type(value.Entries) == "table" then value.Entries else {}
				for _, entry in entries do
					if anonymous then
						local line: any = table.clone(entry)
						line.uid = nil
						table.insert(list, line)
					else
						table.insert(list, entry)
					end
				end
				local trimmed = 0
				while #list > Feedback.MaxPerKey do
					table.remove(list, 1)
					trimmed += 1
				end
				value.Entries = list
				value.Lost = (if type(value.Lost) == "number" then value.Lost else 0) + lostHere
				value.Trimmed = (if type(value.Trimmed) == "number" then value.Trimmed else 0) + trimmed
				return value
			end)
		end)
		if not ok then
			warn(`[FeedbackService] écriture de {day} ratée ({err}), {#entries} message(s) gardé(s) pour plus tard`)
			for _, entry in entries do
				table.insert(failed, entry)
			end
			if index == 1 then
				lost += lostNow
			end
		end
	end
	if #failed > 0 then
		pushEntries(failed, true)
	end
	flushing = false
end

-- Les n derniers messages, du plus récent au plus ancien : la file en mémoire, puis les clés de jour (aujourd'hui en
-- arrière, Feedback.ReadDays au plus). Studio : la file seule.
function FeedbackService.Latest(n: number): { Entry }
	local want = math.clamp(math.floor(n), 1, Feedback.ReadMax)
	local out: { Entry } = {}
	for index = #queue, 1, -1 do
		if #out >= want then
			return out
		end
		table.insert(out, queue[index])
	end
	if IS_STUDIO then
		return out
	end
	local ds = store()
	if ds == nil then
		return out
	end
	local now = os.time()
	for back = 0, Feedback.ReadDays - 1 do
		if #out >= want then
			break
		end
		local day = Feedback.DayKey(now - back * 86400)
		local ok, value = pcall(function(): any
			return ds:GetAsync(day)
		end)
		if ok and type(value) == "table" and type(value.Entries) == "table" then
			local entries: { any } = value.Entries
			for index = #entries, 1, -1 do
				if #out >= want then
					break
				end
				local entry = entries[index]
				if type(entry) == "table" and type(entry.text) == "string" then
					table.insert(out, entry :: Entry)
				end
			end
		end
	end
	return out
end

------------------------------------------------------------------------------
-- SendFeedback
------------------------------------------------------------------------------

-- Texte filtré (yield) ; nil si le filtre échoue.
local function filtered(player: Player, text: string): string?
	local ok, result = pcall(function(): string
		local service = game:GetService("TextService") :: TextService
		local filter = service:FilterStringAsync(text, player.UserId)
		return filter:GetNonChatStringForBroadcastAsync()
	end)
	if ok and type(result) == "string" then
		return result
	end
	warn(`[FeedbackService] filtre raté pour {player.Name} ({tostring(result)}) : message refusé`)
	return nil
end

-- Délai et limite du jour : nil si le message peut partir, sinon le statut du refus.
local function blocked(player: Player, data: any, now: number): string?
	local last = lastAt[player]
	local mark = data.Feedback
	if type(mark) == "table" and type(mark.At) == "number" and (last == nil or mark.At > last) then
		last = mark.At
	end
	if last ~= nil and now - last < Feedback.CooldownSeconds then
		return "Cooldown"
	end
	if type(mark) == "table" and mark.Day == Feedback.DayKey(now) and type(mark.Count) == "number" and mark.Count >= Feedback.PerDay then
		return "DayLimit"
	end
	return nil
end

function FeedbackService.Submit(player: Player, text: string): string
	if not enabled then
		return "Disabled"
	end
	local data: any = DataService.Get(player)
	if data == nil or type(text) ~= "string" then
		return "Unavailable"
	end
	if pending[player] then
		return "Cooldown"
	end
	-- L-858 : préfixe de catégorie validé avant tout (un préfixe forgé, inconnu ou absent est refusé, rien n'est compté).
	local kind: string? = nil
	if kindOn then
		kind, text = Feedback.Unwrap(text)
		if kind == nil then
			return "BadKind"
		end
	end
	local clean = Feedback.Normalize(text)
	local status = Feedback.Check(clean)
	if status ~= "Ok" then
		return status
	end
	local now = os.time()
	local refusal = blocked(player, data, now)
	if refusal ~= nil then
		return refusal
	end
	pending[player] = true
	local safe = filtered(player, clean)
	pending[player] = nil
	if safe == nil then
		return "FilterFailed"
	end
	-- Le filtre a pu prendre du temps : le profil et le délai sont revérifiés (le joueur a pu partir).
	data = DataService.Get(player)
	if data == nil then
		return "Unavailable"
	end
	now = os.time()
	refusal = blocked(player, data, now)
	if refusal ~= nil then
		return refusal
	end
	local day = Feedback.DayKey(now)
	local mark = data.Feedback
	local count = if type(mark) == "table" and mark.Day == day and type(mark.Count) == "number" then mark.Count else 0
	data.Feedback = { Day = day, Count = count + 1, At = now }
	lastAt[player] = now
	pushEntries({
		{ t = now, uid = player.UserId, v = placeVersion(), zone = bestZone(data), job = jobId(), text = safe, kind = kind },
	}, false)
	log(`message de {player.Name} ({player.UserId}) gardé : {#queue} en file`)
	return "Sent"
end

local function reply(player: Player, status: string)
	if player.Parent ~= Players then
		return
	end
	local message = Feedback.Message(status)
	pcall(function()
		Net.Server.FeedbackResult:Fire(player, status, message)
		Net.Server.Notify:Fire(player, message, if status == "Sent" then "Success" else "Warning")
	end)
end

local function onSend(player: Player, text: string)
	local ok, status = pcall(FeedbackService.Submit, player, text)
	if not ok then
		warn(`[FeedbackService] erreur de SendFeedback : {status}`)
		status = "Unavailable"
	end
	reply(player, status :: string)
end

------------------------------------------------------------------------------
-- Commande d'admin « /feedback [n] »
------------------------------------------------------------------------------

local function describe(entry: Entry): string
	local kind = if type(entry.kind) == "string" then ` [{entry.kind}]` else ""
	local uid = if type(entry.uid) == "number" then tostring(entry.uid) else "anonymous" -- audit du 15/12 : entrée écrite sans uid
	return `{os.date("!%Y-%m-%d %H:%M", entry.t)} uid={uid} zone={entry.zone} v={entry.v}{kind} : {entry.text}`
end

function FeedbackService.Handle(player: Player, text: string): (boolean, string)
	local AdminService = require(script.Parent.AdminService) :: any
	if not AdminService.IsAdmin(player) then
		warn(`[FeedbackService] refusé : {player.Name} ({player.UserId}) n'est pas admin`)
		return false, "Not allowed."
	end
	local number = tonumber(string.match(if type(text) == "string" then text else "", "^%S+%s+(%d+)")) or Feedback.ReadDefault
	local entries = FeedbackService.Latest(number)
	if #entries == 0 then
		return true, "No feedback yet."
	end
	print(`[FeedbackService] {#entries} dernier(s) message(s) :`)
	for _, entry in entries do
		print(`[FeedbackService] {describe(entry)}`)
	end
	return true, string.sub(`{#entries} message(s), latest: {entries[1].text}. Full list in the server log (F9).`, 1, MAX_REPLY)
end

local function createCommand()
	local ok, err = pcall(function()
		local TextChatService = game:GetService("TextChatService")
		local old = TextChatService:FindFirstChild(COMMAND_NAME)
		if old then
			old:Destroy()
		end
		local command = Instance.new("TextChatCommand")
		command.Name = COMMAND_NAME
		command.PrimaryAlias = Feedback.ChatAlias
		pcall(function()
			(command :: any).AutocompleteVisible = false
		end)
		command.Triggered:Connect(function(source: TextSource, text: string)
			local player = Players:GetPlayerByUserId(source.UserId)
			if player == nil then
				return
			end
			local okRun, okResult, message = pcall(FeedbackService.Handle, player, text)
			if not okRun then
				warn(`[FeedbackService] erreur de la commande : {okResult}`)
				okResult, message = false, "Server error."
			end
			if player.Parent == Players then
				pcall(function()
					Net.Server.Notify:Fire(player, string.sub(if type(message) == "string" then message else "", 1, MAX_REPLY), if okResult == true then "Info" else "Warning")
				end)
			end
		end)
		command.Parent = TextChatService
	end)
	if not ok then
		warn(`[FeedbackService] commande {Feedback.ChatAlias} pas créée : {err}`)
	end
end

------------------------------------------------------------------------------
-- Repli DEV : une petite pièce taggée si la map n'a pas de boîte
------------------------------------------------------------------------------

local function isDev(): boolean
	local ok, ProductIds = pcall(function(): any
		return require(Shared.Config.ProductIds)
	end)
	return ok and type(ProductIds) == "table" and (ProductIds :: any).IsDev == true
end

local function placeFallback()
	if #CollectionService:GetTagged(Feedback.Tag) > 0 or not isDev() then
		return
	end
	local anchor: BasePart? = Workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	if anchor == nil then
		for _, tag in { "RewardsZone", "PawnShop", "SafeZone" } do
			for _, instance in CollectionService:GetTagged(tag) do
				if instance:IsA("BasePart") then
					anchor = instance
				elseif instance:IsA("Model") then
					anchor = instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)
				end
				if anchor ~= nil then
					break
				end
			end
			if anchor ~= nil then
				break
			end
		end
	end
	if anchor == nil then
		warn("[FeedbackService] repli DEV : aucun point d'ancrage trouvé, pas de boîte")
		return
	end
	local origin = anchor.Position + Vector3.new(8, 20, 8)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {}
	local hit = Workspace:Raycast(origin, Vector3.new(0, -60, 0), params)
	local ground = if hit then hit.Position.Y else anchor.Position.Y
	local folder = Workspace:FindFirstChild("_FEEDBACK_FALLBACK") or Instance.new("Folder")
	folder.Name = "_FEEDBACK_FALLBACK"
	folder.Parent = Workspace
	local part = Instance.new("Part")
	part.Name = Feedback.FallbackName
	part.Size = Vector3.new(2, 4, 1.5)
	part.Anchored = true
	part.Material = Enum.Material.SmoothPlastic
	part.Color = Color3.fromRGB(70, 110, 200)
	part.Position = Vector3.new(origin.X, ground + 2, origin.Z)
	part.Parent = folder
	CollectionService:AddTag(part, Feedback.Tag)
	warn(`[FeedbackService] repli DEV : pièce {Feedback.FallbackName} posée en {part.Position} (pas de boîte taggée {Feedback.Tag} dans la map)`)
end

------------------------------------------------------------------------------

function FeedbackService.Init()
	enabled = LiveFeatures.On("FeedbackBox")
	if not enabled then
		return
	end
	kindOn = LiveFeatures.On("FeedbackKind")
	Net.Server.SendFeedback:Connect(onSend)
	Players.PlayerRemoving:Connect(function(player: Player)
		pending[player] = nil
		lastAt[player] = nil
	end)
	createCommand()
	pcall(function()
		game:BindToClose(function()
			local waited = 0
			while flushing and waited < 10 do
				waited += task.wait(0.2)
			end
			FeedbackService.FlushLog()
		end)
	end)
end

function FeedbackService.Start()
	if not enabled then
		return
	end
	task.delay(Feedback.FlushSeconds, function()
		while true do
			FeedbackService.FlushLog()
			task.wait(Feedback.FlushSeconds)
		end
	end)
	task.delay(Feedback.FallbackDelay, placeFallback)
end

return FeedbackService
