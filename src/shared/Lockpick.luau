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
--   Lockpick.OpenLuck(luck, hits, config?) -> number luck de l'ouverture avec le crochetage : "Add" luck + bonus ;
--                                                    "Multiply" luck × bonus dès la 1re réussite (jamais sous luck)
--   Lockpick.OpenUnit(zone, config?) -> number?      L-912 : unité du gain MONTRÉ dans la zone `zone` (config.ZoneUnits
--                                                    [zone], échelle d'affichage allumée, mode "Add") ; nil : pas d'échelle
--   Lockpick.OpenShown(base, luck, zone, config?) -> number?  L-912 : luck montrée pendant la série pour la vraie luck
--                                                    `luck` (base + bonus) : luck montrée de la base + bonus × unité ;
--                                                    nil sans échelle (le compteur montre alors la vraie luck)
--   Lockpick.OpenText(hits, config?, zone?) -> string  texte du bonus gagné (« +1.5 LUCK », « +6 LUCK MAX! » ; zone 4 :
--                                                    « +1.5M LUCK » ; « » sans réussite)
--   Lockpick.Short(value) -> string                  L-912 : « 1.5 », « 150 », « 15K », « 1.5M », « 60B »
--   Lockpick.OpenMaxSeconds(config?) -> number       durée la plus longue d'une série (chaque test mené à sa limite)
-- `config` : une table de la forme de Config/Lockpick.OnOpen (bancs) ; absente : Config/Lockpick.OnOpen.
--
-- L-912 (Cantin 15/12 : « artificiellement, juste visuel ») : la VRAIE luck gagnée reste LuckStep par réussite, au plus
-- LuckMax (×1 → ×7), quelle que soit la zone ; l'échelle de la zone ne change jamais le tirage. Seul l'AFFICHAGE du gain est
-- à l'échelle de la zone : bonus × ZoneUnits[zone] (zone 4 : +1,5M … +6M ; OpenText, OpenShown). Le compteur de la série
-- montre donc luck montrée de la base + gain rond, toujours sous ou égal à la luck montrée de la vraie luck (la luck montrée
-- monte au moins d'une unité par point de vraie luck) : jamais plus belle que le tirage.

--
-- L-932 / L-935 point 1 (Clément 16/12 ; Features.UnboxV22Fixes / UnboxV22FixesDev ; Config/Lockpick.OnOpen.V22Fixes) :
--   Lockpick.FixesOn() -> boolean                    l'interrupteur, lu maintenant (Config/Features, ProductIds.IsDev)
--   OpenSettings(config?, fixes?) : allumé (fixes, sinon FixesOn), la série prend AheadShare (zone tracée entière entre
--     30 et 60 % du tour devant l'aiguille), LeadIn (0,35 s) et KeepGoing (un test raté ou trop lent passe au suivant) ;
--     Press rend alors "Missed" ou "Slow" (test perdu, série continuée) au lieu de "Miss" ou "Late", sauf au dernier test.
--   Lockpick.Skip(session, now, rng, settings?) -> boolean   test resté sans appui au-delà de sa limite : KeepGoing et un
--                                                    test reste, le suivant est posé (true) ; sinon la série finit (false)
--
-- L-941 (Cantin 16/12, lot L ; Features.LockpickSkill / LockpickSkillDev ; Config/Lockpick.OnOpen.SkillWindows) : crochetage
-- débloqué et amélioré dans l'arbre (tuile Box Luck). Le serveur (Reveal/OpenPick) lit le niveau et passe ses largeurs :
--   Lockpick.SkillWindows(level, config?) -> { number }?   largeurs des zones au niveau `level` (borné au dernier niveau) ;
--                                                    nil au niveau 0 (ou illisible) : pas de crochetage
--   OpenSettings(config?, fixes?, windows?) : `windows` (liste) remplace WindowDegrees pour cette série (jamais en cache).
--
-- Cantin 21/12 (Features.LockpickSnap / LockpickSnapDev ; Config/Lockpick.OnOpen.Snap) : jugé sur l'angle vu.
--   Lockpick.SnapOn() -> boolean                     l'interrupteur, lu maintenant ; OpenSettings prend alors Snap (MaxLag,
--                                                    MaxShift, PressGuard) : le test suivant part de l'angle de l'appui
--                                                    jugé, pas de celui où l'aiguille serait à la réception
--   Lockpick.StartOf(deadline, turn, settings) -> number   heure serveur du départ de l'aiguille d'un test reçu
--   Lockpick.ShiftOf(startAt, now, settings) -> number     retard d'affichage de ce test chez le joueur, reçu à `now`

local Config = require(script.Parent.Config.Lockpick)

-- Interrupteur `name` de Config/Features, ou `name`Dev dans le jeu DEV (Config/ProductIds.IsDev) ; modules absents (faux
-- arbre d'un banc) : coupé.
local function flagOn(name: string): boolean
	local ok, on = pcall(function(): boolean
		local folder = script.Parent.Config
		local module = folder:FindFirstChild("Features")
		if module == nil then
			return false
		end
		local features = require(module :: any) :: any
		if features[name] == true then
			return true
		end
		if features[name .. "Dev"] ~= true then
			return false
		end
		local ids = folder:FindFirstChild("ProductIds")
		return ids ~= nil and (require(ids :: any) :: any).IsDev == true
	end)
	return ok and on == true
end

-- L-932 / L-935 : Features.UnboxV22Fixes.
local function fixesOn(): boolean
	return flagOn("UnboxV22Fixes")
end

-- Cantin 21/12 : Features.LockpickSnap.
local function snapOn(): boolean
	return flagOn("LockpickSnap")
end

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

-- L-935 (KeepGoing) : "Missed" et "Slow" = test perdu (hors de la zone, trop tard), la série continue au test suivant.
export type Verdict = "Stale" | "Closed" | "Hit" | "Picked" | "Miss" | "Late" | "Missed" | "Slow"

local Lockpick = {}

Lockpick.FixesOn = fixesOn
Lockpick.SnapOn = snapOn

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
	local half = windowFor(settings, session.Step) / 2
	local minAhead = settings.MinAheadDegrees
	local maxAhead = math.max(settings.MaxAheadDegrees, minAhead)
	local share = settings.AheadShare
	if type(share) == "table" then
		-- L-932 (Clément 16/12) : la zone tracée tient entière entre share[1] et share[2] du tour devant l'aiguille.
		minAhead = share[1] * 360 + half
		maxAhead = share[2] * 360 - half
		if maxAhead < minAhead then
			minAhead = (minAhead + maxAhead) / 2
			maxAhead = minAhead
		end
	end
	local roll = math.clamp(rng(), 0, 1)
	session.Center = (needle + dir * (minAhead + roll * (maxAhead - minAhead))) % 360
	session.Half = half
	session.StepStart = startAt
	-- La limite compte depuis le départ de l'aiguille (après LeadIn à la 1re étape).
	session.Deadline = math.max(startAt, session.Origin) + settings.MaxTurns * turn
end

-- Angle d'où part le test suivant : à la réception ; avec LockpickSnap, celui de l'appui jugé (`seen`), où l'aiguille est
-- figée chez le joueur (au plus tard celui de la limite du test, où elle s'arrête).
local function restAngle(session: Session, settings: any, seen: number, received: number): number
	local t = if settings.Snap == true then math.min(seen, session.Deadline) else received
	return Lockpick.AngleAt(session.Origin, session.Turn, t, session.Dir)
end

-- Départ de l'aiguille d'un test, d'après sa limite (placeStep : départ + MaxTurns tours).
function Lockpick.StartOf(deadline: number, turn: number, settings: any): number
	return deadline - settings.MaxTurns * turn
end

function Lockpick.ShiftOf(startAt: number, now: number, settings: any): number
	return math.clamp(now - startAt, 0, math.max(settings.MaxShift or 0, 0))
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
	-- L-935 (KeepGoing, Config/Lockpick.OnOpen.V22Fixes) : un test perdu avant le dernier passe au suivant, sans gain.
	local keepGoing = s.KeepGoing == true and session.Step < session.Steps
	local function lost(verdict: Verdict, next: Verdict): Verdict
		if not keepGoing then
			session.Done = true
			return verdict
		end
		local needle = restAngle(session, s, t, received)
		session.Step += 1
		placeStep(session, s, received, needle, rng)
		return next
	end
	if t > session.Deadline then
		return lost("Late", "Slow")
	end
	if t <= session.Origin then
		return lost("Miss", "Missed") -- l'aiguille n'était pas encore partie
	end
	local angle = Lockpick.AngleAt(session.Origin, session.Turn, t, session.Dir)
	if gap(angle, session.Center) > session.Half + math.max(s.GraceDegrees, 0) then
		return lost("Miss", "Missed")
	end
	session.Hits += 1
	if session.Hits >= session.Steps or (s.KeepGoing == true and session.Step >= session.Steps) then
		session.Done = true
		return "Picked"
	end
	-- Étape suivante, posée à la réception (le client ne voit la nouvelle zone qu'après) ; l'aiguille garde son angle
	-- (L-912 : et repart dans l'autre sens si Reverse).
	local needle = restAngle(session, s, t, received)
	session.Step += 1
	placeStep(session, s, received, needle, rng)
	return "Hit"
end

function Lockpick.Expired(session: Session, now: number, settings: any?): boolean
	local s: any = settings or Config
	return not session.Done and now > session.Deadline + math.max(s.MaxLag, 0)
end

-- L-935 (KeepGoing) : test resté sans appui au-delà de sa limite (Expired). Un test reste : le suivant est posé à `now`,
-- l'aiguille garde son angle (true) ; sinon (dernier test, ou KeepGoing absent) la série finit (false).
function Lockpick.Skip(session: Session, now: number, rng: () -> number, settings: any?): boolean
	local s: any = settings or Config
	if session.Done then
		return false
	end
	if s.KeepGoing ~= true or session.Step >= session.Steps then
		session.Done = true
		return false
	end
	local needle = restAngle(session, s, now, now)
	session.Step += 1
	placeStep(session, s, now, needle, rng)
	return true
end

-- L-604 : crochetage pendant l'ouverture d'un colis (Config/Lockpick.OnOpen) ------------------------------------------

local function finite(value: any, fallback: number): number
	return if type(value) == "number" and value == value and value > -math.huge and value < math.huge then value else fallback
end

-- Luck P3 additive (validation finale de Cantin, 18/12 nuit : « chaque réussite au crochetage ajoute 1 point de Luck ») :
-- tant que Features.LuckP3 est en vigueur (Shared/LuckP3.On, lu à l'appel ; module absent d'un faux arbre : coupé), les
-- réglages du jeu (config absente, ou Config/Lockpick.OnOpen lui-même) prennent LuckStep et LuckMax de
-- Config/Lockpick.OnOpen.P3 (+1 par réussite, +4 au plus : « +1 LUCK » … « +4 LUCK MAX! ») ; tout le reste est inchangé
-- (même nombre de tests, mêmes textes, même mise en scène). Une config donnée par un banc n'est jamais touchée.
local p3Open: any = nil
local function openConfig(config: any?): any
	if config ~= nil and config ~= Config.OnOpen then
		return config
	end
	local values: any = (Config.OnOpen :: any).P3
	if type(values) ~= "table" then
		return Config.OnOpen
	end
	local ok, on = pcall(function(): boolean
		local module = script.Parent:FindFirstChild("LuckP3")
		return module ~= nil and (require(module :: any) :: any).On() == true
	end)
	if not (ok and on) then
		return Config.OnOpen
	end
	if p3Open == nil then
		p3Open = setmetatable({ LuckStep = values.LuckStep, LuckMax = values.LuckMax }, { __index = Config.OnOpen })
	end
	return p3Open
end

function Lockpick.OpenSteps(config: any?): number
	local c: any = openConfig(config)
	local step = finite(c.LuckStep, 0)
	local max = finite(c.LuckMax, 0)
	if step <= 0 or max <= 0 then
		return 1
	end
	return math.clamp(math.ceil(max / step - 1e-9), 1, 10)
end

function Lockpick.OpenBonus(hits: number, config: any?): number
	local c: any = openConfig(config)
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

function Lockpick.OpenLuck(luck: number, hits: number, config: any?): number
	local c: any = openConfig(config)
	local bonus = Lockpick.OpenBonus(hits, c)
	if bonus <= 0 then
		return luck
	end
	if c.CombineMode == "Multiply" then
		return luck * math.max(bonus, 1)
	end
	return luck + bonus
end

-- L-912 : la vraie luck `luck` vaut base + bonus ("Add") ; la série montre la luck de la base dans la zone, plus le bonus
-- en unités de la zone (une valeur entre deux, pendant que le compteur défile, se montre entre les deux).
function Lockpick.OpenShown(base: number, luck: number, zone: number?, config: any?): number?
	local unit = Lockpick.OpenUnit(zone, config)
	if unit == nil or zone == nil then
		return nil
	end
	local from = math.max(finite(base, 1), 1)
	return ZoneScale.luck(zone, from, 1) + math.max(finite(luck, from) - from, 0) * unit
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
	{ Size = 1e24, Letter = "Sp" }, -- zones 8 à 12
	{ Size = 1e21, Letter = "Sx" },
	{ Size = 1e18, Letter = "Qi" },
	{ Size = 1e15, Letter = "Qa" },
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
	local c: any = openConfig(config)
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
local openCache: { [string]: any } = {} -- une table par état de UnboxV22Fixes (L-932 / L-935) et de LockpickSnap (21/12)

-- `fixes` (L-932 / L-935) : true ou false impose l'interrupteur (bancs) ; nil : Lockpick.FixesOn(), lu maintenant.
-- `snap` (21/12) : de même pour Lockpick.SnapOn() ; une config de banc (autre que celle du jeu) reste telle quelle sans lui.
-- `windows` (L-941) : largeurs des zones de cette série (Lockpick.SkillWindows) à la place de WindowDegrees ; jamais en cache.
function Lockpick.OpenSettings(config: any?, fixes: boolean?, windows: { number }?, snap: boolean?): any
	if windows ~= nil then
		local settings = table.clone(Lockpick.OpenSettings(config, fixes, nil, snap))
		settings.WindowDegrees = windows
		return settings
	end
	local fixed = if fixes == nil then fixesOn() else fixes
	local snapped = if snap ~= nil then snap else (config == nil or config == Config.OnOpen) and snapOn()
	local key = `{fixed}/{snapped}`
	if config == nil then
		local cached = openCache[key]
		if cached ~= nil then
			return cached
		end
	end
	local c: any = config or Config.OnOpen
	local settings: any = {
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
	local v22: any = c.V22Fixes
	if fixed and type(v22) == "table" then
		-- L-932 / L-935 (Config/Lockpick.OnOpen.V22Fixes) : zone entre 30 et 60 % du tour, départ plus tôt, série continuée.
		settings.AheadShare = v22.AheadShare
		settings.LeadIn = v22.LeadIn
		settings.KeepGoing = v22.KeepGoing == true
	end
	local seen: any = c.Snap
	if snapped and type(seen) == "table" then
		settings.Snap = true
		settings.MaxLag = seen.MaxLag
		settings.MaxShift = seen.MaxShift
		settings.PressGuard = seen.PressGuard
	end
	if config == nil then
		openCache[key] = settings
	end
	return settings
end

-- L-941 : largeurs des zones au niveau `level` de la tuile (Config/Lockpick.OnOpen.SkillWindows), nil au niveau 0.
function Lockpick.SkillWindows(level: any, config: any?): { number }?
	local c: any = config or Config.OnOpen
	local list: any = c.SkillWindows
	if type(list) ~= "table" or #list == 0 or type(level) ~= "number" or level ~= level then
		return nil
	end
	local capped = math.min(math.floor(level), #list)
	if capped < 1 then
		return nil
	end
	return list[capped]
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
