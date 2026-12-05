--!strict
-- Lockpick (L-604, Features.Lockpick / LockpickDev) : la règle du crochetage, pure et sans Roblox (bancs hors Studio).
-- Valeurs : Config/Lockpick. Le serveur (LockpickService) tient la partie et juge ; le client (LockpickController) ne
-- fait que dessiner l'aiguille avec AngleAt et annoncer l'heure de son appui.
--
-- Angles en degrés, 0 = en haut, sens des aiguilles d'une montre (Rotation d'un GuiObject). Heures : heure serveur
-- (Workspace:GetServerTimeNow(), la même horloge des deux côtés).
--
-- API
--   Lockpick.AngleAt(origin, turn, t) -> number       angle de l'aiguille à l'heure t (0 avant origin)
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

local Config = require(script.Parent.Config.Lockpick)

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
	Done: boolean,
}

export type Verdict = "Stale" | "Closed" | "Hit" | "Picked" | "Miss" | "Late"

local Lockpick = {}

local function turnFor(settings: any, step: number): number
	local list = settings.TurnSeconds
	local turn = list[math.min(step, #list)]
	return math.max(turn, 0.05)
end

function Lockpick.AngleAt(origin: number, turn: number, t: number): number
	if t <= origin or turn <= 0 then
		return 0
	end
	return ((t - origin) / turn % 1) * 360
end

-- Écart d'angle sur le cercle (0 à 180).
local function gap(a: number, b: number): number
	local d = math.abs(a - b) % 360
	return if d > 180 then 360 - d else d
end

-- Pose l'étape `session.Step` à partir de `startAt` : aiguille continue (même angle à startAt avec la nouvelle vitesse),
-- zone tirée entre MinAheadDegrees et MaxAheadDegrees devant l'angle de l'aiguille.
local function placeStep(session: Session, settings: any, startAt: number, needle: number, rng: () -> number)
	local turn = turnFor(settings, session.Step)
	session.Turn = turn
	session.Origin = startAt - needle / 360 * turn
	local minAhead = settings.MinAheadDegrees
	local maxAhead = math.max(settings.MaxAheadDegrees, minAhead)
	local roll = math.clamp(rng(), 0, 1)
	session.Center = (needle + minAhead + roll * (maxAhead - minAhead)) % 360
	session.Half = settings.WindowDegrees / 2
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
	local angle = Lockpick.AngleAt(session.Origin, session.Turn, t)
	if gap(angle, session.Center) > session.Half + math.max(s.GraceDegrees, 0) then
		session.Done = true
		return "Miss"
	end
	session.Hits += 1
	if session.Hits >= session.Steps then
		session.Done = true
		return "Picked"
	end
	-- Étape suivante, posée à la réception (le client ne voit la nouvelle zone qu'après) ; l'aiguille garde son angle.
	local needle = Lockpick.AngleAt(session.Origin, session.Turn, received)
	session.Step += 1
	placeStep(session, s, received, needle, rng)
	return "Hit"
end

function Lockpick.Expired(session: Session, now: number, settings: any?): boolean
	local s: any = settings or Config
	return not session.Done and now > session.Deadline + math.max(s.MaxLag, 0)
end

return Lockpick
