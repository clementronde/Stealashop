--!strict
-- Telemetry/Quit (L-811, Clément le 12/12, fiche docs/claude/taches/ANA-001.md) : savoir quand et pourquoi le joueur
-- quitte. Module de TelemetryService (pas un service : le Loader ne lit que les enfants directs de Services), démarré
-- par lui (Start) quand Config/Telemetry.Enabled est vrai. Interrupteur : Features.QuitAnalytics, ou QuitAnalyticsDev dans
-- le jeu DEV (et TEST, LAB), lu à chaque envoi et à chaque écriture (rallumable sans republier). Coupé : rien n'est envoyé
-- ni écrit dans le profil ; seul le suivi en mémoire de la session continue (sans effet). Rien ne change dans le jeu.
--
-- Événements (noms : Config/Telemetry.Events ; réglages et listes fermées : Config/Telemetry.Quit ; champs au format
-- « Label - valeur » de TelemetryService, jamais un texte libre) :
--   SessionEnd        au départ (OnProfileReleasing, sinon PlayerRemoving ; LastAction Shutdown quand le serveur ferme :
--                     BindToClose, ou ProfileStore.IsClosing) ; valeur = durée de la session (s, depuis le chargement du
--                     profil) ; champs LastAction, Phase, Cohort.
--   QuitAfter         au départ, si le dernier moment fort date de MomentWindow s au plus (300) ; valeur = secondes
--                     depuis ; champs Moment, Rarity (de l'objet du moment, sinon None), Cohort.
--   TutorialStepTime  étape du tuto quittée en avant (Done), passée (Skipped) ou en cours au départ (Left), une fois par
--                     étape et par session ; valeur = secondes depuis la 1re entrée dans l'étape pendant la session (un
--                     retour en arrière du braquage, rattrapé, ne remet pas le compteur à zéro : V0) ; champs Step
--                     (« <Index>_<Id> » de Config/Tutorial.Steps), Outcome. Étapes reçues de TutorialService.OnStepChanged.
--   FirstUnbox        premier objet sorti d'un colis PNJ et pris (CarryService.OnCarryStarted, NPCItem : l'objet donné au
--                     joueur par le serveur), une fois par profil ; valeur = $/s de l'objet (comme CarryService : Formulas.
--                     ItemIncome × mutation et poids) ; champs Rarity, Zone, Tutorial (Yes : tuto en cours).
--   ReturnVisit       au chargement d'un profil qui a déjà un LastLeaveAt ; valeur = heures depuis ce départ (au dixième) ;
--                     champs LastMoment, Gap (SameDay, D1, D2-7, D8+ : jours UTC), PrevPhase.
--   SessionPulse      battement toutes les PulseInterval s (30) de chaque joueur chargé ; mêmes valeur et champs que
--                     SessionEnd. Sert à mesurer une session coupée net (départ dont SessionEnd n'arrive pas).
-- Budget de Roblox (240 requêtes par minute à 6 joueurs) : le battement fait 12 envois par minute à 6 joueurs ; les autres
-- partent une fois par session, par étape du tuto ou par profil.
--
-- Valeurs des champs :
--   Cohort  New (première session : profil sans LastLeaveAt et sans temps de jeu), sinon jours UTC depuis la création du
--           profil (DataService.CreatedAt, sinon FirstSeenAt, sinon la plus ancienne découverte de l'Index) : D0 (revenu le
--           jour même, V0 : la fiche n'a pas ce cas), D1, D2-7, D8+ ; Unknown sans date. Calculé au chargement.
--   Phase   Tuto<n> (étape en cours du tuto), sinon Heist (porte un objet), sinon Night (NightCycleService), sinon PostTuto.
--   LastAction  dernière action utile (Config/Telemetry.Quit.Actions), Idle si elle date de plus de IdleAfter s (60) ou s'il
--           n'y en a eu aucune. Sources : tapis (attribut TrainingMachine, relevé), WindowHit et WindowBroken (WindowService),
--           Carry (OnCarryStarted), Secured (UnboxService.OnItemStowed), Display (nombre d'objets exposés qui monte, relevé),
--           CashOut (DisplayService.OnCashOut, sans Leave ni Offline), ShopOpen (remote FunnelStep « …Open »), Purchase
--           (ShopService.OnPurchase), RobuxPrompt (fenêtre d'achat Robux fermée, MarketplaceService), Caught (vigile),
--           Died (Humanoid.Died), Robbed et StealPvP (PvPService.OnTheftEnded), ZoneEnter (relevé des zones de
--           TelemetryService), Rebirth (événement Rebirth). Unbox et ShopClose : aucun signal serveur, jamais posés.
--   Moment  FirstSecured (1er objet rangé du profil : Lifetime.Heists = 1), Secured, Robbed (côté victime), Caught, Died,
--           FirstUnbox, Purchase, RobuxPrompt.
--
-- Profil (champs facultatifs, sans changement de version, absents du gabarit ; voir Types/Profile) : LastLeaveAt,
-- LastMoment, LastPhase écrits au départ, FirstUnboxAt posé au 1er chargement (0 profil neuf, -1 profil qui avait déjà
-- joué) puis à l'envoi de FirstUnbox. Un profil d'avant sans ces champs se charge comme avant.
--
-- API (TelemetryService seulement) :
--   Quit.Start(deps)                  branche les écouteurs (deps : voir Deps plus bas) ; une seule fois.
--   Quit.Leave(player, shutdown?)     départ (sans yield ; une seule fois par session, les appels suivants ne font rien).
--   Quit.Close()                      BindToClose : départ de tous les joueurs, LastAction Shutdown.
--   Quit.Forget(player)               oublie l'état du joueur (après son départ).
--   Quit.Action(player, action)       note une action (clé de Quit.Actions).
--   Quit.Zone(player, zone)           zone du relevé de TelemetryService (0 : hors du couloir) ; ZoneEnter au changement.
--   Quit.StepChanged(player, step, outcome)  remplaçant de TutorialService.OnStepChanged (outcome : Start, Forward, Back,
--                                     Skip, End ; step 0 = plus de tuto).
--   Quit.Tick()                       relevé et battement (appelé toutes les PollInterval s par la boucle de Start).
--   Quit.Peek(player) -> table?       L-1048 (Telemetry/Friction) : l'état du joueur, en lecture seule ; nil s'il n'est pas suivi.

type Deps = {
	LogEvent: (player: Player, key: string, a: string?, b: string?, c: string?, value: number?) -> boolean,
	Field: (label: string, value: any) -> string?,
	On: () -> boolean, -- interrupteur (Features.QuitAnalytics / QuitAnalyticsDev)
	Closing: () -> boolean, -- serveur en fermeture (ProfileStore.IsClosing)
	Telemetry: any, -- Config/Telemetry
	Tutorial: any, -- Config/Tutorial (Steps)
	Items: any, -- Config/Items (ById)
	Shared: Instance?, -- ReplicatedStorage.Shared (Formulas, Mutations : $/s de FirstUnbox)
	Players: any,
	Marketplace: any?,
	DataService: any,
	CarryService: any,
	GuardService: any,
	NightCycleService: any,
	PvPService: any,
	ShopService: any,
	DisplayService: any,
	WindowService: any?,
	UnboxService: any?,
	Net: any?,
	Clock: (() -> number)?, -- os.clock par défaut (bancs)
	Now: (() -> number)?, -- os.time par défaut (bancs)
	Spawn: ((fn: () -> ()) -> ())?, -- task.spawn de la boucle (nil : pas de boucle, bancs)
}

type State = {
	started: number, -- Clock() au chargement du profil (ou à la 1re trace avant lui)
	loaded: boolean,
	cohort: string?,
	action: string?,
	actionAt: number,
	moment: string?,
	momentAt: number,
	momentRarity: string?,
	tutoStep: number,
	tutoEntered: { [number]: number },
	tutoSent: { [number]: boolean },
	carrying: boolean,
	zone: number,
	displayed: number,
	nextPulse: number,
	ended: boolean,
}

local DAY = 86400
local TRAINING_ATTRIBUTE = "TrainingMachine" -- posé par TrainingService sur le Player (tapis)

local Quit = {}

local deps: Deps? = nil
local states: { [Player]: State } = {}
local started = false
local incomeFn: ((payload: any) -> number?)? = nil

local function clock(): number
	local d = deps
	return if d and d.Clock then d.Clock() else os.clock()
end

local function now(): number
	local d = deps
	return if d and d.Now then d.Now() else os.time()
end

local function on(): boolean
	local d = deps
	if d == nil then
		return false
	end
	local ok, value = pcall(d.On)
	return ok and value == true
end

local function config(): any
	local d = deps
	local telemetry = if d then d.Telemetry else nil
	return if type(telemetry) == "table" and type(telemetry.Quit) == "table" then telemetry.Quit else {}
end

local function setting(name: string, default: number): number
	local value = config()[name]
	return if type(value) == "number" and value == value and value > 0 then value else default
end

local function send(player: Player, key: string, a: string?, b: string?, c: string?, value: number): boolean
	local d = deps
	if d == nil or not on() then
		return false
	end
	local ok, sent = pcall(d.LogEvent, player, key, a, b, c, value)
	return ok and sent == true
end

local function field(label: string, value: any): string?
	local d = deps
	return if d then d.Field(label, value) else nil
end

local function dataOf(player: Player): any
	local d = deps
	if d == nil or type(d.DataService) ~= "table" or type(d.DataService.Get) ~= "function" then
		return nil
	end
	local ok, data = pcall(d.DataService.Get, player)
	return if ok and type(data) == "table" then data else nil
end

local function ensure(player: Player): State
	local existing = states[player]
	if existing ~= nil then
		return existing
	end
	local t = clock()
	local st: State = {
		started = t,
		loaded = false,
		cohort = nil,
		action = nil,
		actionAt = t,
		moment = nil,
		momentAt = 0,
		momentRarity = nil,
		tutoStep = 0,
		tutoEntered = {},
		tutoSent = {},
		carrying = false,
		zone = 0,
		displayed = 0,
		nextPulse = t + setting("PulseInterval", 30),
		ended = false,
	}
	states[player] = st
	return st
end

local function countOf(list: any): number
	local count = 0
	if type(list) == "table" then
		for _ in list do
			count += 1
		end
	end
	return count
end

local function finite(value: any): boolean
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end

-- Jours UTC entre deux os.time().
local function daysBetween(from: number, to: number): number
	return to // DAY - from // DAY
end

-- Date de création du profil (voir l'en-tête : Cohort).
local function firstSeen(player: Player, data: any): number?
	local d = deps
	if d and type(d.DataService) == "table" and type(d.DataService.CreatedAt) == "function" then
		local ok, created = pcall(d.DataService.CreatedAt, player)
		if ok and finite(created) and created > 0 then
			return created
		end
	end
	if finite(data.FirstSeenAt) and data.FirstSeenAt > 0 then
		return data.FirstSeenAt
	end
	local oldest: number? = nil
	if type(data.Index) == "table" then
		for _, at in data.Index do
			if finite(at) and at > 0 and (oldest == nil or at < (oldest :: number)) then
				oldest = at
			end
		end
	end
	return oldest
end

local function cohortOf(player: Player, data: any): string
	local lifetime = if type(data.Lifetime) == "table" then data.Lifetime else {}
	local played = lifetime.PlaySeconds
	if data.LastLeaveAt == nil and (not finite(played) or played <= 0) then
		return "New"
	end
	local first = firstSeen(player, data)
	if first == nil then
		return "Unknown"
	end
	local days = math.max(0, daysBetween(first, now()))
	return if days == 0 then "D0" elseif days == 1 then "D1" elseif days <= 7 then "D2-7" else "D8+"
end

local function cohort(player: Player, st: State): string
	if st.cohort == nil then
		local data = dataOf(player)
		if data then
			st.cohort = cohortOf(player, data)
		end
	end
	return st.cohort or "Unknown"
end

local function phaseOf(st: State): string
	if st.tutoStep > 0 then
		return `Tuto{st.tutoStep}`
	end
	if st.carrying then
		return "Heist"
	end
	local d = deps
	if d and type(d.NightCycleService) == "table" and type(d.NightCycleService.GetPhase) == "function" then
		local ok, phase = pcall(d.NightCycleService.GetPhase)
		if ok and phase == "Night" then
			return "Night"
		end
	end
	return "PostTuto"
end

local function lastAction(st: State, at: number): string
	if st.action == nil or at - st.actionAt > setting("IdleAfter", 60) then
		return "Idle"
	end
	return st.action :: string
end

-- Moment fort encore dans la fenêtre (MomentWindow s), sinon nil.
local function recentMoment(st: State, at: number): string?
	if st.moment ~= nil and at - st.momentAt <= setting("MomentWindow", 300) then
		return st.moment
	end
	return nil
end

local function note(player: Player, action: string)
	local st = ensure(player)
	if st.ended then
		return
	end
	st.action = action
	st.actionAt = clock()
end

local function moment(player: Player, name: string, rarity: string?)
	local st = ensure(player)
	if st.ended then
		return
	end
	st.moment = name
	st.momentAt = clock()
	st.momentRarity = rarity
end

local function rarityOfItem(itemId: any): string?
	local d = deps
	local items = if d then d.Items else nil
	local def = if type(items) == "table" and type(items.ById) == "table" then items.ById[itemId] else nil
	return if type(def) == "table" and type(def.Rarity) == "string" then def.Rarity else nil
end

local function stepName(step: number): string
	local d = deps
	local tutorial = if d then d.Tutorial else nil
	local steps = if type(tutorial) == "table" and type(tutorial.Steps) == "table" then tutorial.Steps else {}
	for _, entry in steps do
		if type(entry) == "table" and entry.Index == step and type(entry.Id) == "string" then
			return `{step}_{entry.Id}`
		end
	end
	return tostring(step)
end

local function sendStep(player: Player, st: State, step: number, outcome: string, at: number)
	if st.tutoSent[step] then
		return
	end
	st.tutoSent[step] = true
	local entered = st.tutoEntered[step] or at
	send(player, "TutorialStepTime", field("Step", stepName(step)), field("Outcome", outcome), nil, math.max(0, math.floor(at - entered)))
end

------------------------------------------------------------------------------
-- Chargement du profil : cohorte, FirstUnboxAt, ReturnVisit
------------------------------------------------------------------------------

local PHASES = { Heist = true, Night = true, PostTuto = true }

local function cleanPhase(value: any): string
	if type(value) == "string" and (PHASES[value] or string.match(value, "^Tuto%d+$") ~= nil) then
		return value
	end
	return "None"
end

local function cleanMoment(value: any): string
	local moments = config().Moments
	if type(value) == "string" and type(moments) == "table" and table.find(moments, value) then
		return value
	end
	return "None"
end

-- Profil neuf pour FirstUnbox : rien pris, rien rangé, rien volé, rien découvert.
local function isFresh(data: any): boolean
	local lifetime = if type(data.Lifetime) == "table" then data.Lifetime else {}
	local heists = if finite(lifetime.Heists) then lifetime.Heists else 0
	local steals = if finite(lifetime.Steals) then lifetime.Steals else 0
	return heists <= 0 and steals <= 0 and countOf(data.Items) == 0 and countOf(data.Index) == 0
end

local function onLoaded(player: Player)
	local data = dataOf(player)
	if data == nil then
		return
	end
	local st = ensure(player)
	if not st.loaded then
		st.loaded = true
		local t = clock()
		st.started = t
		st.nextPulse = t + setting("PulseInterval", 30)
		st.displayed = countOf(data.Display)
	end
	st.cohort = cohortOf(player, data)
	if not on() then
		return
	end
	if data.FirstUnboxAt == nil then
		data.FirstUnboxAt = if isFresh(data) then 0 else -1
	end
	local left = data.LastLeaveAt
	if finite(left) and left > 0 then
		local at = now()
		local hours = math.max(0, math.floor((at - left) / 360 + 0.5) / 10)
		local days = math.max(0, daysBetween(left, at))
		local gap = if days == 0 then "SameDay" elseif days == 1 then "D1" elseif days <= 7 then "D2-7" else "D8+"
		send(player, "ReturnVisit", field("LastMoment", cleanMoment(data.LastMoment)), field("Gap", gap), field("PrevPhase", cleanPhase(data.LastPhase)), hours)
	end
end

------------------------------------------------------------------------------
-- Départ
------------------------------------------------------------------------------

function Quit.Leave(player: Player, shutdown: boolean?)
	local st = states[player]
	if st == nil or st.ended or not st.loaded then
		return
	end
	st.ended = true
	if not on() then
		return
	end
	local d = deps
	local closing = shutdown == true
	if not closing and d then
		local ok, value = pcall(d.Closing)
		closing = ok and value == true
	end
	local at = clock()
	local phase = phaseOf(st)
	local group = cohort(player, st)
	local action = if closing then "Shutdown" else lastAction(st, at)
	send(player, "SessionEnd", field("LastAction", action), field("Phase", phase), field("Cohort", group), math.max(0, math.floor(at - st.started)))
	local recent = recentMoment(st, at)
	if recent then
		send(player, "QuitAfter", field("Moment", recent), field("Rarity", st.momentRarity or "None"), field("Cohort", group), math.max(0, math.floor(at - st.momentAt)))
	end
	if st.tutoStep > 0 then
		sendStep(player, st, st.tutoStep, "Left", at)
	end
	local data = dataOf(player)
	if data then
		data.LastLeaveAt = now()
		data.LastMoment = recent or "None"
		data.LastPhase = phase
	end
end

function Quit.Close()
	local d = deps
	if d == nil or type(d.Players) ~= "table" and type(d.Players) ~= "userdata" then
		return
	end
	local ok, list = pcall(function(): any
		return d.Players:GetPlayers()
	end)
	if ok and type(list) == "table" then
		for _, player in list do
			Quit.Leave(player, true)
		end
	end
end

function Quit.Forget(player: Player)
	states[player] = nil
end

------------------------------------------------------------------------------
-- Actions, moments, tuto
------------------------------------------------------------------------------

function Quit.Action(player: Player, action: string)
	note(player, action)
end

function Quit.Peek(player: Player): any
	local st = states[player]
	if st == nil then
		return nil
	end
	return {
		Loaded = st.loaded,
		New = st.cohort == "New",
		Started = st.started,
		Zone = st.zone,
		Phase = phaseOf(st),
		Tuto = st.tutoStep > 0,
		Carrying = st.carrying,
		LastAction = lastAction(st, clock()),
		ActionAt = st.actionAt,
	}
end

function Quit.Zone(player: Player, zone: number)
	local st = states[player]
	if st == nil or st.ended then
		return
	end
	if zone ~= st.zone then
		st.zone = zone
		if zone > 0 then
			note(player, "ZoneEnter")
		end
	end
end

function Quit.StepChanged(player: Player, step: number, outcome: string)
	if type(step) ~= "number" then
		return
	end
	local st = ensure(player)
	if st.ended then
		return
	end
	local previous = st.tutoStep
	if step == previous then
		return
	end
	local at = clock()
	if previous > 0 and (outcome == "Forward" or outcome == "Skip" or outcome == "End") then
		sendStep(player, st, previous, if outcome == "Skip" then "Skipped" else "Done", at)
	end
	st.tutoStep = math.max(0, step)
	if step > 0 and st.tutoEntered[step] == nil then
		st.tutoEntered[step] = at
	end
end

-- $/s d'un objet sorti d'un colis, comme CarryService (npcItemIncome) ; nil si Formulas ou Mutations manquent.
local function incomeOf(payload: any): number?
	local fn = incomeFn
	if fn == nil then
		return nil
	end
	local ok, value: any = pcall(fn, payload)
	return if ok and finite(value) and (value :: number) >= 0 then value :: number else nil
end

local function onCarryStarted(player: Player, payload: any)
	if type(payload) ~= "table" then
		return
	end
	local st = ensure(player)
	st.carrying = true
	note(player, "Carry")
	if payload.Kind ~= "NPCItem" then
		return
	end
	local data = dataOf(player)
	if data == nil or data.FirstUnboxAt ~= 0 or not on() then
		return
	end
	data.FirstUnboxAt = now() -- avant l'envoi : jamais deux fois
	moment(player, "FirstUnbox", payload.Rarity)
	local tutorial = if st.tutoStep > 0 then "Yes" else "No"
	send(player, "FirstUnbox", field("Rarity", payload.Rarity), field("Zone", payload.Zone), field("Tutorial", tutorial), incomeOf(payload) or 0)
end

local function onCarryEnded(player: Player, payload: any, _result: string, reason: string)
	local st = states[player]
	if st == nil or st.ended then
		return
	end
	local d = deps
	local gone = reason == "Left"
	if reason == "CharacterRemoved" and d then
		local ok, parent = pcall(function(): any
			return (player :: any).Parent
		end)
		gone = ok and parent ~= d.Players
	end
	if not gone then
		st.carrying = false -- au départ, le portage fini par CarryService compte encore (Phase Heist)
	end
	if reason == "Caught" then
		note(player, "Caught")
		moment(player, "Caught", if type(payload) == "table" then payload.Rarity else nil)
	end
end

local function onGuardCatch(player: Player, _zone: number, night: boolean, carrying: boolean)
	if night and not carrying then -- avec un objet : déjà compté par onCarryEnded (raison Caught)
		note(player, "Caught")
		moment(player, "Caught", nil)
	end
end

local function onTheftEnded(thief: Player, victim: Player?, itemId: string, result: string, _reason: string)
	if result ~= "Stolen" then
		return
	end
	note(thief, "StealPvP")
	if victim ~= nil then
		note(victim, "Robbed")
		moment(victim, "Robbed", rarityOfItem(itemId))
	end
end

local function onStowed(player: Player, _itemUid: string, itemId: string, _storeId: string?)
	note(player, "Secured")
	local data: any = dataOf(player)
	local lifetime: any = nil
	if data ~= nil and type(data.Lifetime) == "table" then
		lifetime = data.Lifetime
	end
	local first = lifetime ~= nil and lifetime.Heists == 1 -- UnboxService a déjà compté ce braquage
	moment(player, if first then "FirstSecured" else "Secured", rarityOfItem(itemId))
end

local function onPurchase(player: Player, _kind: string, _id: string, _price: number, _level: number?)
	note(player, "Purchase")
	moment(player, "Purchase", nil)
end

local function onCashOut(player: Player, amount: number, source: string)
	if amount > 0 and source ~= "Leave" and source ~= "Offline" then
		note(player, "CashOut")
	end
end

local function onWindowHit(player: Player, _windowId: string, _kind: string, _model: Instance, _damage: number)
	note(player, "WindowHit")
end

local function onWindowBroken(info: any)
	if type(info) == "table" and info.Breaker ~= nil then
		note(info.Breaker, "WindowBroken")
	end
end

local function onRobuxPrompt(player: Player?)
	if player ~= nil then
		note(player, "RobuxPrompt")
		moment(player, "RobuxPrompt", nil)
	end
end

local function watchCharacter(player: Player, character: any)
	local ok, humanoid = pcall(function(): any
		return character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 10)
	end)
	if ok and humanoid ~= nil then
		pcall(function()
			humanoid.Died:Connect(function()
				note(player, "Died")
				moment(player, "Died", nil)
			end)
		end)
	end
end

local function watchPlayer(player: Player)
	pcall(function()
		(player :: any).CharacterAdded:Connect(function(character: any)
			watchCharacter(player, character)
		end)
		local character = (player :: any).Character
		if character ~= nil then
			task.spawn(watchCharacter, player, character)
		end
	end)
end

------------------------------------------------------------------------------
-- Relevé et battement
------------------------------------------------------------------------------

function Quit.Tick()
	local at = clock()
	local interval = setting("PulseInterval", 30)
	for player, st in table.clone(states) do
		if st.ended or not st.loaded then
			continue
		end
		local ok, machine = pcall(function(): any
			return (player :: any):GetAttribute(TRAINING_ATTRIBUTE)
		end)
		if ok and machine ~= nil then
			note(player, "Treadmill")
		end
		local data = dataOf(player)
		if data then
			local displayed = countOf(data.Display)
			if displayed > st.displayed then
				note(player, "Display")
			end
			st.displayed = displayed
		end
		if at >= st.nextPulse then
			st.nextPulse = at + interval
			send(player, "SessionPulse", field("LastAction", lastAction(st, at)), field("Phase", phaseOf(st)), field("Cohort", cohort(player, st)), math.max(0, math.floor(at - st.started)))
		end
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

local function loadIncome(shared: Instance?)
	if shared == nil then
		return
	end
	local ok, result = pcall(function(): any
		local config = (shared :: any):FindFirstChild("Config")
		local formulas = (require :: any)(config:FindFirstChild("Formulas"))
		local mutations = (require :: any)(config:FindFirstChild("Mutations"))
		return function(payload: any): number
			return formulas.RoundIncome(formulas.ItemIncome(payload.ItemId) * mutations.IncomeMultiplier(payload.Mutation, payload.Weight))
		end
	end)
	if ok and type(result) == "function" then
		incomeFn = result
	end
end

function Quit.Start(given: Deps)
	if started then
		return
	end
	started = true
	deps = given
	loadIncome(given.Shared)
	listen(given.DataService, "OnProfileLoaded", onLoaded)
	listen(given.CarryService, "OnCarryStarted", onCarryStarted)
	listen(given.CarryService, "OnCarryEnded", onCarryEnded)
	listen(given.GuardService, "OnCatch", onGuardCatch)
	listen(given.PvPService, "OnTheftEnded", onTheftEnded)
	listen(given.ShopService, "OnPurchase", onPurchase)
	listen(given.DisplayService, "OnCashOut", onCashOut)
	listen(given.WindowService, "OnHit", onWindowHit)
	listen(given.WindowService, "OnBroken", onWindowBroken)
	listen(given.UnboxService, "OnItemStowed", onStowed)
	local net = given.Net
	pcall(function()
		net.Server.FunnelStep:Connect(function(player: Player, key: any)
			if type(key) == "string" and string.sub(key, -4) == "Open" then
				note(player, "ShopOpen")
			end
		end)
	end)
	local market = given.Marketplace
	if market ~= nil then
		pcall(function()
			market.PromptProductPurchaseFinished:Connect(function(userId: number)
				local ok, player = pcall(function(): any
					return given.Players:GetPlayerByUserId(userId)
				end)
				onRobuxPrompt(if ok then player else nil)
			end)
		end)
		pcall(function()
			market.PromptGamePassPurchaseFinished:Connect(function(player: Player)
				onRobuxPrompt(player)
			end)
		end)
	end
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
				task.wait(setting("PollInterval", 1))
				local ok, err = pcall(Quit.Tick :: any) -- :: any : sinon l'ancien solveur croit que pcall ne renvoie qu'une valeur
				if not ok then
					warn(`[TelemetryService] Quit : relevé en erreur : {err}`)
				end
			end
		end)
	end
end

return Quit
