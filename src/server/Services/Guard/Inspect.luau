--!strict
-- Guard/Inspect (serveur, 05/12) : module d'aide de GuardService (sous-dossier : le Loader ne le démarre pas). Premier
-- aperçu du vigile intelligent (Cantin, 05/12) : inspection du dernier endroit aperçu, dans le magasin de jour.
-- Interrupteur Features.GuardInspect (PROD) / GuardInspectDev (DEV et TEST) ; demande aussi le braquage sous
-- surveillance (Guard/DayAlert.Stealth : jauge « ? » par joueur). Valeurs : Config/Guards.Inspect (aperçu, jusqu'au
-- verdict du Play). Machine à états seulement (aucune instance touchée) : GuardService la nourrit à la cadence de
-- détection (_AlertTick) et fait marcher et tourner le vigile (_InspectStep, pendant sa ronde).
--
-- Pas à pas (un enregistrement par vigile de jour) :
--   1. Observe, à chaque repérage : la dernière position réellement vue (dans le cône et vue) de chaque joueur du
--      magasin et sa jauge à ce moment. Quand un joueur encore dans le magasin n'est plus vu alors que sa jauge avait
--      atteint MinFill sans être pleine, sa dernière position vue devient le coin à inspecter (Idle seulement, et
--      Rest s après la fin de la dernière inspection : un coup d'œil fugitif ne le fait pas changer de chemin en boucle).
--   2. Begin : une seule destination, sur la ligne qu'il voyait (donc accessible), StandOff studs avant le coin ;
--      phase Go. Pas de destination nouvelle tant que l'inspection dure.
--   3. Arrive : phase Look, LookTime s, tourné vers le coin (l'allée), la lampe balayée de ±SweepAngle (Yaw).
--   4. Done : retour à la ronde (Idle), repos de Rest s.
--   Bruit de la casse de la vitrine (Noise, attribué au lieu et non au joueur) : Look sur place NoiseLookTime s vers la
--   vitrine, sans marcher (il ne vient jamais se poster à l'entrée) ; pas de repos ensuite.
--   Reset : poursuite, retour, capture, interrupteur coupé : tout est oublié.
-- La détection reste celle de _AlertTick (le vigile reste en ronde, état Patrol) : la jauge d'un joueur caché descend
-- comme avant, retrouvé elle remonte ; pleine, poursuite (ChaseIntruder) et Reset. Aucune capture en ronde.
--
-- API :
--   Inspect.On() -> boolean
--   Inspect.Config() -> table
--   Inspect.New() -> Record
--   Inspect.Observe(rec, player, present, seen, fill, position?, now) -> Vector3?   le coin, s'il faut l'inspecter
--   Inspect.Begin(rec, corner, from, now, search?) -> Vector3                        la destination (phase Go)
--       Cantin 08/12 (Features.GuardLostSearch, Guard/StoreRun) : `search` = { standOff, look } : recherche d'un joueur
--       repéré puis perdu : destination `standOff` studs avant le coin (0 : le coin), regard de `look` s une fois arrivé ;
--       rec.search vrai jusqu'à la fin (Done, Cancel, Reset). Sans `search` : exactement comme avant.
--   Inspect.Arrive(rec, now)                                                         phase Look
--   Inspect.Yaw(rec, now) -> number                                                  orientation voulue (rad, autour de Y)
--   Inspect.LookDone(rec, now) -> boolean
--   Inspect.Done(rec, now)                                                           fin : Idle, repos
--   Inspect.Noise(rec, from, position, now) -> boolean                               true : il se tourne vers le bruit
--   Inspect.Reset(rec)
--   Inspect.Cancel(rec)                                                              Guard/Notice : interrompue, sans repos
--   Inspect.YawOf(direction) -> number

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = (ReplicatedStorage :: any).Shared
local Guards = require(Shared.Config.Guards) :: any
local Switch = require(script.Parent.Switch) :: any

local SWITCH = "GuardInspect"

export type Phase = "Idle" | "Go" | "Look"

export type Memory = { position: Vector3, fill: number }

export type Record = {
	phase: Phase,
	corner: Vector3?, -- dernière position vue du joueur perdu (ou lieu du bruit)
	destination: Vector3?, -- où il va (phase Go)
	baseYaw: number, -- vers le coin
	startedAt: number,
	goUntil: number, -- phase Go : abandon passé ce délai
	lookAt: number, -- début de la phase Look
	lookUntil: number,
	noise: boolean, -- Look sur place, pour un bruit
	search: boolean, -- Cantin 08/12 (Features.GuardLostSearch) : recherche d'un joueur repéré puis perdu (il y court)
	searchLook: number, -- durée du regard de cette recherche (s)
	restUntil: number, -- pas de nouvelle inspection avant
	memory: { [Player]: Memory },
	inspections: number, -- compteurs (sortie, bancs)
	noises: number,
}

local Inspect = {}

local function cfg(): any
	return (Guards :: any).Inspect
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

function Inspect.On(): boolean
	return cfg() ~= nil and Switch.On(SWITCH)
end

function Inspect.Config(): any
	return cfg()
end

-- CFrame.Angles(0, yaw, 0).LookVector = (−sin yaw, 0, −cos yaw).
function Inspect.YawOf(direction: Vector3): number
	return math.atan2(-direction.X, -direction.Z)
end

function Inspect.New(): Record
	return {
		phase = "Idle",
		corner = nil,
		destination = nil,
		baseYaw = 0,
		startedAt = 0,
		goUntil = 0,
		lookAt = 0,
		lookUntil = 0,
		noise = false,
		search = false,
		searchLook = 0,
		restUntil = 0,
		memory = {},
		inspections = 0,
		noises = 0,
	}
end

function Inspect.Observe(rec: Record, player: Player, present: boolean, seen: boolean, fill: number, position: Vector3?, now: number): Vector3?
	local c = cfg()
	if seen and position then
		rec.memory[player] = { position = position, fill = fill }
		return nil
	end
	local last = rec.memory[player]
	if last == nil then
		return nil
	end
	rec.memory[player] = nil -- perdu : une seule chance par aperçu
	if not present or c == nil or rec.phase ~= "Idle" or now < rec.restUntil then
		return nil
	end
	if last.fill < c.MinFill or last.fill >= 1 then
		return nil -- coup d'œil fugitif, ou déjà en poursuite
	end
	return last.position
end

function Inspect.Begin(rec: Record, corner: Vector3, from: Vector3, now: number, search: { standOff: number, look: number }?): Vector3
	local c = cfg()
	local offset = flat(corner - from)
	local destination = Vector3.new(corner.X, from.Y, corner.Z)
	if offset.Magnitude > 1e-3 then
		local back = math.min(if search then search.standOff else c.StandOff, offset.Magnitude)
		destination -= offset.Unit * back
		rec.baseYaw = Inspect.YawOf(offset)
	end
	rec.phase = "Go"
	rec.corner = corner
	rec.destination = destination
	rec.noise = false
	rec.search = search ~= nil
	rec.searchLook = if search then search.look else 0
	rec.startedAt = now
	rec.goUntil = now + c.MaxGoTime
	rec.inspections += 1
	return destination
end

function Inspect.Arrive(rec: Record, now: number)
	local c = cfg()
	rec.phase = "Look"
	rec.lookAt = now
	rec.lookUntil = now + (if rec.noise then c.NoiseLookTime elseif rec.search then rec.searchLook else c.LookTime)
end

-- Balayage : une oscillation complète (gauche puis droite) pendant la phase Look ; sur un bruit, tourné droit vers lui.
function Inspect.Yaw(rec: Record, now: number): number
	local c = cfg()
	if rec.noise then
		return rec.baseYaw
	end
	local length = math.max(rec.lookUntil - rec.lookAt, 1e-3)
	local t = math.clamp((now - rec.lookAt) / length, 0, 1)
	return rec.baseYaw + math.rad(c.SweepAngle) * math.sin(2 * math.pi * t)
end

function Inspect.LookDone(rec: Record, now: number): boolean
	return rec.phase == "Look" and now >= rec.lookUntil
end

function Inspect.Done(rec: Record, now: number)
	local c = cfg()
	if not rec.noise then
		rec.restUntil = now + c.Rest
	end
	rec.phase = "Idle"
	rec.corner = nil
	rec.destination = nil
	rec.noise = false
	rec.search = false
end

function Inspect.Noise(rec: Record, from: Vector3, position: Vector3, now: number): boolean
	local c = cfg()
	if c == nil or c.NoiseLookTime <= 0 or rec.phase ~= "Idle" then
		return false
	end
	local offset = flat(position - from)
	if offset.Magnitude < 1e-3 then
		return false
	end
	rec.noise = true
	rec.corner = position
	rec.destination = nil
	rec.baseYaw = Inspect.YawOf(offset)
	rec.startedAt = now
	rec.noises += 1
	Inspect.Arrive(rec, now)
	return true
end

-- Cantin 06/12 (Guard/Notice) : inspection interrompue par un joueur revu dans la lampe : Idle, sans repos, mémoire gardée.
function Inspect.Cancel(rec: Record)
	rec.phase = "Idle"
	rec.corner = nil
	rec.destination = nil
	rec.noise = false
	rec.search = false
end

function Inspect.Reset(rec: Record)
	rec.phase = "Idle"
	rec.corner = nil
	rec.destination = nil
	rec.noise = false
	rec.search = false
	table.clear(rec.memory)
end

return Inspect
