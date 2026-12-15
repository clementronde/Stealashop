--!strict
-- Lockpick (L-604, Features.Lockpick / LockpickDev) : la règle du crochetage, pure et sans Roblox (bancs hors Studio).
-- Valeurs : Config/Lockpick. Le serveur (LockpickService) tient la partie et juge ; le client (LockpickController) ne
-- fait que dessiner l'aiguille avec AngleAt et annoncer l'heure de son appui.
--
-- Angles en degrés, 0 = en haut, sens des aiguilles d'une montre (Rotation d'un GuiObject). Heures : heure serveur
-- (Workspace:GetServerTimeNow(), la même horloge des deux côtés).
--
-- API
--   Lockpick.AngleAt(origin, turn, t, dir?) -> number  angle de l'aiguille à l'heure t (0 avant origin) ; dir = −1 :
--                                                    elle tourne dans le sens inverse des aiguilles d'une montre
--   Lockpick.Dir(settings?, step) -> number          L-912 : sens de l'aiguille à l'étape `step` (1 horaire, −1 inverse) ;
--                                                    settings.Reverse : le sens change à chaque étape réussie
--   Lockpick.New(now, rng, settings?) -> Session      nouvelle partie, étape 1 (rng() : nombre de [0, 1[)
--   Lockpick.Press(session, step, claimed, received, rng, settings?) -> Verdict
--       un appui annoncé pour l'étape `step` à l'heure `claimed`, reçu à `received` :
--         "Stale"  : pas l'étape en cours (appui en double, ou en retard) : ignoré, rien ne change ;
--         "Closed" : partie déjà finie : ignoré ;
--         "Hit"    : dans la zone, étape suivante (nouvelle zone tirée) ;
--         "Picked" : dans la zone à la dernière étape, partie gagnée ;
--         "Miss"   : hors de la zone, partie perdue ;
--         "Late"   : après la limite de l'étape, partie perdue.
--       L'heure jugée est `claimed` bornée à [received − MaxLag, received], et jamais avant le début de l'étape.
--   Lockpick.Expired(session, now, settings?) -> boolean   l'étape en cours a passé sa limite (+ MaxLag) sans appui
--
-- L-604, crochetage pendant l'ouverture d'un colis (Features.LockpickOnOpen / LockpickOnOpenDev ; Config/Lockpick.OnOpen ;
-- Cantin 07/12 : « +1,5 à chaque réussite », « jusqu'à +6x, additionné pas multiplié ») : la même partie, avec les
-- réglages de OnOpen (une étape = un test, de plus en plus dur), et ce que les tests réussis ajoutent à la luck :
--   Lockpick.OpenSettings(config?) -> settings       réglages de la série, à passer à New, Press et Expired
--   Lockpick.OpenSteps(config?) -> number            tests de la série : les réussites qui atteignent LuckMax (1 à 10)
--   Lockpick.OpenBonus(hits, config?) -> number      LuckStep × réussites, au plus LuckMax ; 0 sans réussite
--   Lockpick.OpenLuck(luck, hits, config?, zone?) -> number  luck de l'ouverture avec le crochetage : "Add" luck +
--                                                    bonus ; "Multiply" luck × bonus dès la 1re réussite (jamais sous
--                                                    luck). L-912 : avec `zone` (échelle d'affichage de la zone allumée,
--                                                    OpenUnit), "Add" se compte sur la luck MONTRÉE (voir OpenUnit)
--   Lockpick.OpenUnit(zone, config?) -> number?      L-912 : unité du bonus sur la luck montrée de la zone `zone`
--                                                    (config.ZoneUnits[zone]) ; nil : pas d'échelle (bonus sur la vraie luck)
--   Lockpick.OpenText(hits, config?, zone?) -> string  texte du bonus gagné (« +1.5 LUCK », « +6 LUCK MAX! » ; zone 4 :
--                                                    « +1.5M LUCK » ; « » sans réussite)
--   Lockpick.Short(value) -> string                  L-912 : « 1.5 », « 150 », « 15K », « 1.5M », « 60B »
--   Lockpick.OpenMaxSeconds(config?) -> number       durée la plus longue d'une série (chaque test mené à sa limite)
-- `config` : une table de la forme de Config/Lockpick.OnOpen (bancs) ; absente : Config/Lockpick.OnOpen.
--
-- L-912 (Cantin 15/12) : luck gagnée à l'échelle de la luck MONTRÉE de la zone (Shared/ZoneLuckScale.luck : le « ×N LUCK »
-- du colis). Gain montré = bonus × ZoneUnits[zone] (zone 4 : +1,5M … +6M). Vraie luck après n réussites = la plus grande
-- luck L (au centième près, jamais sous la luck de base) telle que luck montrée(L) ≤ luck montrée(base) + gain : le compteur
-- (UnboxPlan.pickLuckShown, la même ZoneLuckScale.luck) ne montre jamais plus que la vraie luck du tirage.

local Config = require(script.Parent.Config.Lockpick)

-- L-912 : Shared/ZoneLuckScale (échelle d'affichage de la zone) ; absent (faux arbre d'un banc) : pas d'échelle.
local ZoneScale: any = (function(): any
	local module = script.Parent:FindFirstChild("ZoneLuckScale")
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

export type Session = {
	Steps: number,
	Step: number, -- étape en cours (1 à Steps)
	Hits: number,
	Origin: number, -- heure serveur où l'aiguille est à 0° pour cette étape
	Turn: number, -- s par tour à cette étape
	Center: number, -- centre de la zone (degrés, 0 à 360)
	Half: number, -- demi-largeur dessinée de la zone (degrés)
	StepStart: number, -- heure serveur du début de l'étape
	Deadline: number, -- heure serveur de la limite de l'étape
	Dir: number, -- L-912 : sens de l'aiguille à cette étape (1 horaire, −1 inverse ; Lockpick.Dir)
	Done: boolean,
}

export type Verdict = "Stale" | "Closed" | "Hit" | "Picked" | "Miss" | "Late"

local Lockpick = {}

local function turnFor(settings: any, step: number): number
	local list = settings.TurnSeconds
	local turn = list[math.min(step, #list)]
	return math.max(turn, 0.05)
end

-- Largeur (degrés) de la zone à l'étape `step` : WindowDegrees, un nombre (la même à chaque étape) ou, L-604
-- (Config/Lockpick.OnOpen), une liste par étape (la dernière valeur au-delà).
local function windowFor(settings: any, step: number): number
	local window = settings.WindowDegrees
	if type(window) == "table" then
		window = window[math.min(step, #window)]
	end
	return if type(window) == "number" and window == window then math.clamp(window, 0, 360) else 0
end

function Lockpick.AngleAt(origin: number, turn: number, t: number, dir: number?): number
	if t <= origin or turn <= 0 then
		return 0
	end
	local angle = ((t - origin) / turn % 1) * 360
	if dir == -1 then
		return (360 - angle) % 360 -- L-912 : sens inverse des aiguilles d'une montre
	end
	return angle
end

-- L-912 (Config/Lockpick.OnOpen.Reverse) : étape 1 dans le sens des aiguilles d'une montre, puis le sens change à chaque
-- étape (on ne passe à l'étape suivante qu'après une réussite) ; sans Reverse : toujours horaire.
function Lockpick.Dir(settings: any?, step: number): number
	local s: any = settings or Config
	if s.Reverse == true and step % 2 == 0 then
		return -1
	end
	return 1
end

-- Écart d'angle sur le cercle (0 à 180).
local function gap(a: number, b: number): number
	local d = math.abs(a - b) % 360
	return if d > 180 then 360 - d else d
end

-- Pose l'étape `session.Step` à partir de `startAt` : aiguille continue (même angle à startAt avec la nouvelle vitesse et,
-- L-912, son sens à cette étape), zone tirée entre MinAheadDegrees et MaxAheadDegrees devant l'aiguille, dans son sens.
local function placeStep(session: Session, settings: any, startAt: number, needle: number, rng: () -> number)
	local turn = turnFor(settings, session.Step)
	local dir = Lockpick.Dir(settings, session.Step)
	session.Turn = turn
	session.Dir = dir
	local travelled = if dir == -1 then (360 - needle) % 360 else needle
	session.Origin = startAt - travelled / 360 * turn
	local minAhead = settings.MinAheadDegrees
	local maxAhead = math.max(settings.MaxAheadDegrees, minAhead)
	local roll = math.clamp(rng(), 0, 1)
	session.Center = (needle + dir * (minAhead + roll * (maxAhead - minAhead))) % 360
	session.Half = windowFor(settings, session.Step) / 2
	session.StepStart = startAt
	-- La limite compte depuis le départ de l'aiguille (après LeadIn à la 1re étape).
	session.Deadline = math.max(startAt, session.Origin) + settings.MaxTurns * turn
end

function Lockpick.New(now: number, rng: () -> number, settings: any?): Session
	local s: any = settings or Config
	local session: Session = {
		Steps = math.clamp(math.floor(s.Steps), 1, 10),
		Step = 1,
		Hits = 0,
		Origin = 0,
		Turn = 1,
		Center = 0,
		Half = 0,
		StepStart = now,
		Deadline = now,
		Dir = 1,
		Done = false,
	}
	-- 1re étape : l'aiguille part de 0° après LeadIn s.
	placeStep(session, s, now + math.max(s.LeadIn, 0), 0, rng)
	session.StepStart = now
	return session
end

function Lockpick.Press(session: Session, step: number, claimed: number, received: number, rng: () -> number, settings: any?): Verdict
	local s: any = settings or Config
	if session.Done then
		return "Closed"
	end
	if step ~= session.Step then
		return "Stale"
	end
	local maxLag = math.max(s.MaxLag, 0)
	local t = claimed
	if t ~= t then
		t = received
	end
	t = math.clamp(t, received - maxLag, received)
	t = math.max(t, session.StepStart)
	if t > session.Deadline then
		session.Done = true
		return "Late"
	end
	if t <= session.Origin then
		session.Done = true -- l'aiguille n'était pas encore partie
		return "Miss"
	end
	local angle = Lockpick.AngleAt(session.Origin, session.Turn, t, session.Dir)
	if gap(angle, session.Center) > session.Half + math.max(s.GraceDegrees, 0) then
		session.Done = true
		return "Miss"
	end
	session.Hits += 1
	if session.Hits >= session.Steps then
		session.Done = true
		return "Picked"
	end
	-- Étape suivante, posée à la réception (le client ne voit la nouvelle zone qu'après) ; l'aiguille garde son angle
	-- (L-912 : et repart dans l'autre sens si Reverse).
	local needle = Lockpick.AngleAt(session.Origin, session.Turn, received, session.Dir)
	session.Step += 1
	placeStep(session, s, received, needle, rng)
	return "Hit"
end

function Lockpick.Expired(session: Session, now: number, settings: any?): boolean
	local s: any = settings or Config
	return not session.Done and now > session.Deadline + math.max(s.MaxLag, 0)
end

-- L-604 : crochetage pendant l'ouverture d'un colis (Config/Lockpick.OnOpen) ------------------------------------------

local function finite(value: any, fallback: number): number
	return if type(value) == "number" and value == value and value > -math.huge and value < math.huge then value else fallback
end

function Lockpick.OpenSteps(config: any?): number
	local c: any = config or Config.OnOpen
	local step = finite(c.LuckStep, 0)
	local max = finite(c.LuckMax, 0)
	if step <= 0 or max <= 0 then
		return 1
	end
	return math.clamp(math.ceil(max / step - 1e-9), 1, 10)
end

function Lockpick.OpenBonus(hits: number, config: any?): number
	local c: any = config or Config.OnOpen
	local n = math.floor(finite(hits, 0))
	if n <= 0 then
		return 0
	end
	return math.clamp(finite(c.LuckStep, 0) * n, 0, math.max(finite(c.LuckMax, 0), 0))
end

function Lockpick.OpenUnit(zone: number?, config: any?): number?
	local c: any = config or Config.OnOpen
	if zone == nil or c.CombineMode == "Multiply" or ZoneScale == nil or type(c.ZoneUnits) ~= "table" then
		return nil
	end
	local okOn, on = pcall(ZoneScale.on)
	if not okOn or on ~= true or ZoneScale.zone(zone) == nil then
		return nil
	end
	local unit = finite(c.ZoneUnits[zone], 0)
	return if unit > 0 then unit else nil
end

-- L-912 : luck montrée de la zone pour la vraie luck `value` (celle du compteur, UnboxPlan.pickLuckShown).
local function shownOf(zone: number, value: number): number
	return ZoneScale.luck(zone, math.max(value, 1), 1)
end

function Lockpick.OpenLuck(luck: number, hits: number, config: any?, zone: number?): number
	local c: any = config or Config.OnOpen
	local bonus = Lockpick.OpenBonus(hits, c)
	if bonus <= 0 then
		return luck
	end
	if c.CombineMode == "Multiply" then
		return luck * math.max(bonus, 1)
	end
	local unit = Lockpick.OpenUnit(zone, c)
	if unit == nil or zone == nil or luck ~= luck or luck >= math.huge then
		return luck + bonus
	end
	-- L-912 : la plus grande vraie luck dont la luck montrée ne dépasse pas la luck montrée de la base + le gain (croissante :
	-- doublement puis dichotomie), arrondie au centième EN DESSOUS (le plan l'écrit au centième), jamais sous la base.
	local target = shownOf(zone, luck) + bonus * unit
	local low, high = luck, math.max(luck, 1) * 2
	for _ = 1, 200 do
		if shownOf(zone, high) > target then
			break
		end
		low, high = high, high * 2
	end
	for _ = 1, 100 do
		local middle = (low + high) / 2
		if shownOf(zone, middle) <= target then
			low = middle
		else
			high = middle
		end
	end
	return math.max(math.floor(low * 100 + 1e-7) / 100, luck)
end

-- « 1.5 », « 3 », « 4.5 », « 6 » : deux décimales au plus, sans zéro inutile.
local function plain(value: number): string
	local text = string.format("%.2f", value)
	text = string.gsub(text, "0+$", "")
	text = string.gsub(text, "%.$", "")
	return text
end

-- L-912 : suffixes K, M, B, T comme le compteur « ×N LUCK » (« 15K », « 1.5M », « 60B ») ; sous 1 000 : plain.
local SUFFIXES: { { Size: number, Letter: string } } = {
	{ Size = 1e12, Letter = "T" },
	{ Size = 1e9, Letter = "B" },
	{ Size = 1e6, Letter = "M" },
	{ Size = 1e3, Letter = "K" },
}
function Lockpick.Short(value: number): string
	for _, entry in SUFFIXES do
		if value >= entry.Size then
			return plain(value / entry.Size) .. entry.Letter
		end
	end
	return plain(value)
end

function Lockpick.OpenText(hits: number, config: any?, zone: number?): string
	local c: any = config or Config.OnOpen
	local bonus = Lockpick.OpenBonus(hits, c)
	if bonus <= 0 then
		return ""
	end
	local texts: any = c.Texts
	local unit = Lockpick.OpenUnit(zone, c)
	local amount = if unit then Lockpick.Short(bonus * unit) else plain(bonus)
	local text = string.format(if c.CombineMode == "Multiply" then texts.HitMultiply else texts.HitAdd, amount)
	if math.floor(finite(hits, 0)) >= Lockpick.OpenSteps(c) then
		text ..= texts.Max
	end
	return text
end

-- Réglages de la série, de la forme attendue par New, Press et Expired : une étape par test, autant que OpenSteps.
local openSettings: any = nil

function Lockpick.OpenSettings(config: any?): any
	if config == nil and openSettings ~= nil then
		return openSettings
	end
	local c: any = config or Config.OnOpen
	local settings = {
		Steps = Lockpick.OpenSteps(c),
		TurnSeconds = c.TurnSeconds,
		WindowDegrees = c.WindowDegrees,
		GraceDegrees = c.GraceDegrees,
		LeadIn = c.LeadIn,
		MinAheadDegrees = c.MinAheadDegrees,
		MaxAheadDegrees = c.MaxAheadDegrees,
		MaxTurns = c.MaxTurns,
		MaxLag = c.MaxLag,
		Reverse = c.Reverse, -- L-912 : sens qui change à chaque test réussi
	}
	if config == nil then
		openSettings = settings
	end
	return settings
end

-- Durée la plus longue d'une série (s) : LeadIn, puis chaque test mené jusqu'à sa limite (MaxTurns tours
-- de son rang, + MaxLag). Le serveur finit la série à ce plafond au plus tard (StoreHeistService, avec une marge).
function Lockpick.OpenMaxSeconds(config: any?): number
	local settings = Lockpick.OpenSettings(config)
	local total = math.max(finite(settings.LeadIn, 0), 0)
	for step = 1, settings.Steps do
		total += math.max(finite(settings.MaxTurns, 0), 0) * turnFor(settings, step) + math.max(finite(settings.MaxLag, 0), 0)
	end
	return total
end

return Lockpick
