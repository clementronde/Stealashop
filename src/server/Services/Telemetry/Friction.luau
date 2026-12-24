--!strict
-- Telemetry/Friction (L-1048, Clément et Cantin, 24/12) : ce qui bloque un joueur, ce qu'il abandonne et d'où il part. Module de
-- TelemetryService, démarré par lui (Start) après Telemetry/Quit, dont il lit l'état (Quit.Peek : zone, étape, cohorte, dernière
-- action). Interrupteur : Features.FrictionMeasures, ou FrictionMeasuresDev dans le jeu DEV (et TEST, LAB), lu à chaque appel.
-- Coupé : rien n'est suivi ni envoyé. Rien n'est écrit dans le profil. Aucune erreur ne remonte au jeu.
--
-- Événements (noms : Config/Telemetry.Events ; réglages et listes fermées : Config/Telemetry.Friction). Cohort : New (première
-- partie) ou Back. Zone : 0 = hub.
--   Blocked       un refus du jeu ; valeur = refus depuis l'envoi d'avant (un envoi par joueur et par raison toutes les
--                 BlockedEvery s au plus) ; champs Reason, Zone, Cohort. Raisons : NotEnoughCash (Shared/CashShort), GlassTooHard
--                 (Shared/MomentOffer « Weapon », force sous celle du panneau : Shared/AdvicePanel, comme l'offre d'arme),
--                 DisplaysFull (MomentOffer « Displays »), BagFull (StoreHeistService, CarryService, fin de portage InventoryFull),
--                 ShopLocked (SkillTreeService), SpeedTooLow (attrapé de jour, Speed sous celle du panneau : comme l'offre de Speed).
--   GaveUp        commencé puis laissé ; valeur = secondes ; champs What, Zone, Cohort. Window (vitrine de magasin frappée, plus
--                 aucun coup depuis WindowIdle s, pas cassée), Treadmill (tapis quitté avant TreadmillMin s, hors tuto),
--                 Screen_<Nom> (fenêtre refermée avant ScreenMin s, dit par FrictionController), LootCaught, LootBat, LootDied
--                 (objet sorti d'un colis puis perdu ; HeistEnded le compte aussi, sans la cohorte).
--   Lost          LostAfter s sans action utile ; valeur = secondes de partie ; champs Zone, Phase, Cohort. Une fois par passage à
--                 vide. Ni sur le tapis, ni en portant un objet, ni poursuivi, ni avant la fin du chargement.
--   EscMenu       menu de Roblox ouvert ; valeur = secondes ; champs Outcome (Left : parti avant MenuStay s ; Stayed), LastAction
--                 (à l'ouverture), Cohort.
--   LeaveSpot     au départ ; valeur = vols subis pendant la partie ; champs Zone, Blocked (dernier refus de moins de BlockedWindow s,
--                 sinon None), Cohort. Complète SessionEnd, dont les trois champs sont pris.
--   SessionTech   au départ ; valeur = durée de la partie (s) ; champs Fps, Ping, Cohort (tranches). L'appareil se lit avec le
--                 filtre de Roblox, le chargement dans LoadingTime.
--   FirstSession  première partie seulement, chaque étape une fois ; valeur = secondes de partie ; champ Step. Pas un entonnoir :
--                 l'ordre change d'un joueur à l'autre, et Roblox compte comme faites les étapes sautées.
-- Départ : une fois par partie ; serveur qui ferme : aucun des trois événements du départ, ce n'est pas le joueur qui part.
-- Budget : Blocked, GaveUp, Lost et EscMenu, PerMinute envois par joueur et par minute au plus ; au-delà, rien n'est envoyé.
--
-- API (TelemetryService seulement) :
--   Friction.Start(deps)               branche les écouteurs ; une seule fois
--   Friction.Leave(player, shutdown?)  départ, sans yield, une seule fois
--   Friction.Forget(player)
--   Friction.Useful(player)            action utile vue par TelemetryService (récompense, vente, quête…)
--   Friction.Tick()                    relevé, une fois par seconde

type Peek = {
	Loaded: boolean,
	New: boolean,
	Started: number,
	Zone: number,
	Phase: string,
	Tuto: boolean,
	Carrying: boolean,
	LastAction: string,
	ActionAt: number,
}

type Deps = {
	LogEvent: (player: Player, key: string, a: string?, b: string?, c: string?, value: number?) -> boolean,
	Field: (label: string, value: any) -> string?,
	On: () -> boolean,
	Closing: () -> boolean, -- serveur en fermeture
	Peek: (player: Player) -> Peek?, -- Quit.Peek
	ZoneOf: (model: Instance) -> number?,
	Settings: any, -- Config/Telemetry.Friction
	Bus: any, -- Shared/Friction
	Advice: any, -- Shared/AdvicePanel
	Zones: any, -- Config/Zones
	Players: any,
	DataService: any,
	CarryService: any,
	GuardService: any,
	NightCycleService: any,
	PvPService: any,
	ShopService: any,
	WindowService: any?,
	UnboxService: any?,
	Net: any?,
	Spawn: ((fn: () -> ()) -> ())?, -- nil : pas de boucle (bancs)
}

type State = {
	minuteAt: number,
	minuteCount: number,
	refused: { [string]: number }, -- refus pas encore envoyés, par raison
	refusedAt: { [string]: number }, -- dernier envoi, par raison
	blocked: string?,
	blockedAt: number,
	window: { id: string, first: number, last: number, zone: number? }?,
	trainAt: number?,
	carryAt: number?,
	ready: number?, -- écran de chargement fermé
	busyAt: number, -- dernière fois qu'il portait, était poursuivi ou faisait une action que Quit ne note pas
	lostFor: number?, -- ActionAt du passage à vide déjà envoyé
	menuAt: number?,
	menuAction: string,
	robbed: number,
	fps: number?,
	ping: number?,
	steps: { [string]: boolean },
	ended: boolean,
}

local TRAINING_ATTRIBUTE = "TrainingMachine"
local LOADED_STEP = "Loaded" -- Config/Funnels.ClientSteps
local LOOT: { [string]: string } = { Caught = "LootCaught", Bat = "LootBat", Died = "LootDied" }

local Friction = {}

local deps: Deps? = nil
local states: { [Player]: State } = {}
local screens: { [string]: boolean } = {} -- noms de fenêtre acceptés (Settings.Screens)

local function on(): boolean
	local d = deps
	if d == nil then
		return false
	end
	local ok, value = pcall(d.On)
	return ok and value == true
end

local function ensure(player: Player): State
	local existing = states[player]
	if existing ~= nil then
		return existing
	end
	local st: State = {
		minuteAt = 0,
		minuteCount = 0,
		refused = {},
		refusedAt = {},
		blocked = nil,
		blockedAt = 0,
		window = nil,
		trainAt = nil,
		carryAt = nil,
		ready = nil,
		busyAt = 0,
		lostFor = nil,
		menuAt = nil,
		menuAction = "Idle",
		robbed = 0,
		fps = nil,
		ping = nil,
		steps = {},
		ended = false,
	}
	states[player] = st
	return st
end

-- Joueur suivi : allumé, profil chargé, pas encore parti.
local function live(player: Player): (Deps?, State?, Peek?)
	local d = deps
	if d == nil or not on() then
		return nil, nil, nil
	end
	local peek = d.Peek(player)
	if peek == nil or not peek.Loaded then
		return nil, nil, nil
	end
	local st = ensure(player)
	if st.ended then
		return nil, nil, nil
	end
	return d, st, peek
end

local function send(d: Deps, player: Player, key: string, a: string?, b: string?, c: string?, value: number)
	pcall(d.LogEvent, player, key, a, b, c, value)
end

local function cohort(d: Deps, peek: Peek): string?
	return d.Field("Cohort", if peek.New then "New" else "Back")
end

-- Une place dans la minute du joueur ? La prend si oui.
local function allow(d: Deps, st: State, t: number): boolean
	if t - st.minuteAt >= 60 then
		st.minuteAt = t
		st.minuteCount = 0
	end
	if st.minuteCount >= d.Settings.PerMinute then
		return false
	end
	st.minuteCount += 1
	return true
end

local function whole(value: number): number
	return math.max(0, math.floor(value))
end

-- Couleur du panneau de la zone pour ce joueur : force puis vitesse (Shared/AdvicePanel) ; vert sans zone connue.
local function levels(d: Deps, player: Player, zone: any): (string, string)
	local def = if type(zone) == "number" then d.Zones[zone] else nil
	if def == nil then
		return "Green", "Green"
	end
	return d.Advice.levels(player, def)
end

------------------------------------------------------------------------------
-- Refus et abandons
------------------------------------------------------------------------------

local function onBlocked(player: Player, reason: string, zone: number?)
	local d, st, peek = live(player)
	if d == nil or st == nil or peek == nil then
		return
	end
	local name = d.Settings.Reasons[reason]
	if name == nil then
		return
	end
	if reason == "Weapon" then
		if (levels(d, player, zone)) == "Green" then
			return -- assez fort, trop lent : GaveUp s'il s'arrête là
		end
		st.window = nil
	end
	local t = os.clock()
	st.blocked, st.blockedAt = name, t
	st.refused[name] = (st.refused[name] or 0) + 1
	local before = st.refusedAt[name]
	if (before ~= nil and t - before < d.Settings.BlockedEvery) or not allow(d, st, t) then
		return
	end
	st.refusedAt[name] = t
	local count = st.refused[name]
	st.refused[name] = 0
	send(d, player, "Blocked", d.Field("Reason", name), d.Field("Zone", zone or peek.Zone), cohort(d, peek), count)
end

local function gaveUp(d: Deps, player: Player, st: State, peek: Peek, what: string, zone: number?, seconds: number)
	if allow(d, st, os.clock()) then
		send(d, player, "GaveUp", d.Field("What", what), d.Field("Zone", zone or peek.Zone), cohort(d, peek), whole(seconds))
	end
end

-- Étape de la première partie, une fois. Sauf la durée et la fin du tuto, rien ne compte avant la fin du tuto.
local function step(d: Deps, player: Player, st: State, peek: Peek, name: string)
	if peek.New and not st.steps[name] then
		st.steps[name] = true
		send(d, player, "FirstSession", d.Field("Step", name), nil, nil, whole(os.clock() - peek.Started))
	end
end

local function dataOf(d: Deps, player: Player): any
	local ok, data = pcall(d.DataService.Get, player)
	return if ok and type(data) == "table" then data else nil
end

local function tutoDone(data: any): boolean
	return data ~= nil and type(data.Tutorial) == "table" and data.Tutorial.Done == true
end

local function afterTuto(d: Deps, player: Player, st: State, peek: Peek, name: string)
	if peek.New and not st.steps[name] and tutoDone(dataOf(d, player)) then
		step(d, player, st, peek, name)
	end
end

local function heistsOf(d: Deps, player: Player): number
	local data = dataOf(d, player)
	local count = if data ~= nil and type(data.Lifetime) == "table" then data.Lifetime.Heists else nil
	return if type(count) == "number" then count else 0
end

------------------------------------------------------------------------------
-- Signaux des services
------------------------------------------------------------------------------

local function onWindowHit(player: Player, windowId: string, kind: string, model: Instance, _damage: number)
	if kind ~= "NPC" then
		return
	end
	local d, st, peek = live(player)
	if d == nil or st == nil or peek == nil then
		return
	end
	local t = os.clock()
	local window = st.window
	if window ~= nil and window.id == windowId then
		window.last = t
	else
		st.window = { id = windowId, first = t, last = t, zone = d.ZoneOf(model) }
	end
	if peek.New and not st.steps.Heist2 and heistsOf(d, player) >= 1 then
		afterTuto(d, player, st, peek, "Heist2")
	end
end

-- Cassée, par lui ou par un autre : plus rien à abandonner.
local function onWindowBroken(info: any)
	for _, st in states do
		if st.window ~= nil and st.window.id == info.WindowId then
			st.window = nil
		end
	end
end

local function onCarryStarted(player: Player, _payload: any)
	local _, st = live(player)
	if st ~= nil then
		st.carryAt = os.clock()
	end
end

local function onCarryEnded(player: Player, payload: any, result: string, reason: string)
	local d, st, peek = live(player)
	if d == nil or st == nil or peek == nil then
		return
	end
	local t = os.clock()
	local since = st.carryAt or t
	st.carryAt = nil
	st.busyAt = t
	if result == "Consumed" or type(payload) ~= "table" or payload.Kind ~= "NPCItem" then
		return
	end
	if reason == "InventoryFull" then
		onBlocked(player, "BagFull")
	elseif LOOT[reason] ~= nil then
		gaveUp(d, player, st, peek, LOOT[reason], payload.Zone, t - since)
	end
end

local function onCatch(player: Player, zone: number, night: boolean, _carrying: boolean)
	local d = live(player)
	if d == nil or night then
		return
	end
	local _, speed = levels(d, player, zone)
	if speed ~= "Green" then
		onBlocked(player, "Speed", zone)
	end
end

local function onTheftEnded(thief: Player, victim: Player?, _itemId: string, result: string, _reason: string)
	if result ~= "Stolen" then
		return
	end
	local d, st, peek = live(thief)
	if d ~= nil and st ~= nil and peek ~= nil then
		afterTuto(d, thief, st, peek, "Steal1")
	end
	if victim ~= nil then
		d, st, peek = live(victim)
		if d ~= nil and st ~= nil and peek ~= nil then
			st.robbed += 1
			afterTuto(d, victim, st, peek, "Robbed1")
		end
	end
end

local function onPurchase(player: Player, kind: string, _id: string, _price: number, _level: number?)
	local d, st, peek = live(player)
	if d == nil or st == nil or peek == nil then
		return
	end
	if kind == "Upgrade" then
		afterTuto(d, player, st, peek, "Upgrade1")
	elseif kind == "Tool" then
		afterTuto(d, player, st, peek, "Weapon1")
	end
end

local function onStowed(player: Player, _itemUid: string, _itemId: string, _storeId: string?)
	local d, st, peek = live(player)
	if d ~= nil and st ~= nil and peek ~= nil and heistsOf(d, player) >= 2 then
		afterTuto(d, player, st, peek, "Item2")
	end
end

local function onTraining(player: Player)
	local d, st, peek = live(player)
	if d == nil or st == nil or peek == nil then
		return
	end
	local t = os.clock()
	if player:GetAttribute(TRAINING_ATTRIBUTE) ~= nil then
		st.trainAt = st.trainAt or t
		return
	end
	local since = st.trainAt
	st.trainAt = nil
	if since ~= nil and t - since < d.Settings.TreadmillMin and not peek.Tuto then -- le tuto : TutoAction TreadmillLeave
		gaveUp(d, player, st, peek, "Treadmill", nil, t - since)
	end
end

------------------------------------------------------------------------------
-- Ce que seul le client voit (remote Friction)
------------------------------------------------------------------------------

local function onClient(player: Player, kind: string, value: number?)
	local d, st, peek = live(player)
	if d == nil or st == nil or peek == nil then
		return
	end
	local t = os.clock()
	if kind == "Menu" then
		st.menuAt = t
		st.menuAction = peek.LastAction
	elseif kind == "Open" then
		st.busyAt = t
	elseif kind == "Fps" and value ~= nil then
		st.fps = value
		local ok, ping = pcall(function(): number
			return (player :: any):GetNetworkPing()
		end)
		st.ping = if ok and type(ping) == "number" then ping * 1000 else nil
	elseif value ~= nil and value < d.Settings.ScreenMin then
		local screen = string.match(kind, "^Screen_(%w+)$")
		if screen ~= nil and screens[screen] then
			gaveUp(d, player, st, peek, `Screen_{screen}`, nil, value)
		end
	end
end

------------------------------------------------------------------------------
-- Relevé et départ
------------------------------------------------------------------------------

local function isChased(d: Deps, player: Player): boolean
	local ok, chased = pcall(d.GuardService.IsChased, player)
	return ok and chased == true
end

local function tickPlayer(player: Player, night: boolean)
	local d, st, peek = live(player)
	if d == nil or st == nil or peek == nil then
		return
	end
	local settings = d.Settings
	local t = os.clock()

	local window = st.window
	if window ~= nil and t - window.last >= settings.WindowIdle then
		st.window = nil
		gaveUp(d, player, st, peek, "Window", window.zone, window.last - window.first)
	end

	if peek.Carrying or isChased(d, player) then
		st.busyAt = t
	end
	if st.ready ~= nil and st.lostFor ~= peek.ActionAt then
		if t - math.max(peek.Started, peek.ActionAt, st.busyAt, st.ready :: number) >= settings.LostAfter and allow(d, st, t) then
			st.lostFor = peek.ActionAt
			send(d, player, "Lost", d.Field("Zone", peek.Zone), d.Field("Phase", peek.Phase), cohort(d, peek), whole(t - peek.Started))
		end
	end

	local menuAt = st.menuAt
	if menuAt ~= nil and t - menuAt >= settings.MenuStay then
		st.menuAt = nil
		if allow(d, st, t) then
			send(d, player, "EscMenu", d.Field("Outcome", "Stayed"), d.Field("LastAction", st.menuAction), cohort(d, peek), whole(t - menuAt))
		end
	end

	if peek.New then
		for _, minutes in settings.Minutes do
			if t - peek.Started >= minutes * 60 then
				step(d, player, st, peek, string.format("Min%02d", minutes))
			end
		end
		if not st.steps.TutoDone or not st.steps.Night1 then
			if tutoDone(dataOf(d, player)) then
				step(d, player, st, peek, "TutoDone")
				if night then
					step(d, player, st, peek, "Night1")
				end
			end
		end
	end
end

function Friction.Tick()
	local d = deps
	if d == nil or not on() then
		return
	end
	local ok, phase = pcall(d.NightCycleService.GetPhase)
	for player in table.clone(states) do
		local okTick, err = pcall(tickPlayer :: any, player, ok and phase == "Night") -- :: any : voir Quit.Start
		if not okTick then
			warn(`[TelemetryService] Friction : relevé en erreur : {err}`)
		end
	end
end

-- Tranche de `value` : première borne haute qui le dépasse.
local function bucket(list: any, value: number?): string
	if value == nil then
		return "Unknown"
	end
	for _, entry in list do
		if value < entry.Below then
			return entry.Name
		end
	end
	return "Unknown"
end

function Friction.Leave(player: Player, shutdown: boolean?)
	local d, st, peek = live(player)
	if d == nil or st == nil or peek == nil then
		return
	end
	st.ended = true
	local ok, closing = pcall(d.Closing)
	if shutdown == true or (ok and closing == true) then
		return
	end
	local settings = d.Settings
	local t = os.clock()
	local group = cohort(d, peek)
	local reason = if st.blocked ~= nil and t - st.blockedAt <= settings.BlockedWindow then st.blocked else "None"
	send(d, player, "LeaveSpot", d.Field("Zone", peek.Zone), d.Field("Blocked", reason), group, st.robbed)
	send(d, player, "SessionTech", d.Field("Fps", bucket(settings.Fps, st.fps)), d.Field("Ping", bucket(settings.Ping, st.ping)), group, whole(t - peek.Started))
	if st.menuAt ~= nil then
		send(d, player, "EscMenu", d.Field("Outcome", "Left"), d.Field("LastAction", st.menuAction), group, whole(t - (st.menuAt :: number)))
	end
end

function Friction.Forget(player: Player)
	states[player] = nil
end

function Friction.Useful(player: Player)
	local st = states[player]
	if st ~= nil then
		st.busyAt = os.clock()
		st.lostFor = nil
	end
end

------------------------------------------------------------------------------
-- Démarrage
------------------------------------------------------------------------------

-- Abonne `fn` à api[name](fn) s'il existe (bouchons des bancs : absent = rien).
local function listen(api: any, name: string, fn: any)
	if type(api) == "table" and type(api[name]) == "function" then
		pcall(api[name], fn)
	end
end

local function watchPlayer(player: Player)
	pcall(function()
		player:GetAttributeChangedSignal(TRAINING_ATTRIBUTE):Connect(function()
			pcall(onTraining, player)
		end)
	end)
end

function Friction.Start(given: Deps)
	if deps ~= nil then
		return
	end
	deps = given
	for _, name in given.Settings.Screens do
		screens[name] = true
	end
	if given.Bus ~= nil then
		given.Bus.Handler = onBlocked
	end
	listen(given.DataService, "OnProfileLoaded", function(player: Player)
		if on() then
			ensure(player)
		end
	end)
	listen(given.CarryService, "OnCarryStarted", onCarryStarted)
	listen(given.CarryService, "OnCarryEnded", onCarryEnded)
	listen(given.GuardService, "OnCatch", onCatch)
	listen(given.PvPService, "OnTheftEnded", onTheftEnded)
	listen(given.ShopService, "OnPurchase", onPurchase)
	listen(given.WindowService, "OnHit", onWindowHit)
	listen(given.WindowService, "OnBroken", onWindowBroken)
	listen(given.UnboxService, "OnItemStowed", onStowed)
	local net = given.Net
	pcall(function()
		net.Server.Friction:Connect(onClient)
	end)
	pcall(function()
		net.Server.FunnelStep:Connect(function(player: Player, key: any)
			if key == LOADED_STEP and on() then
				ensure(player).ready = os.clock()
			end
		end)
	end)
	pcall(function()
		given.Players.PlayerAdded:Connect(watchPlayer)
		for _, player in given.Players:GetPlayers() do
			watchPlayer(player)
		end
	end)
	local spawn = given.Spawn
	if spawn then
		spawn(function()
			while true do
				task.wait(given.Settings.PollInterval)
				Friction.Tick()
			end
		end)
	end
end

return Friction
