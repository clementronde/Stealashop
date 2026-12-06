--!strict
-- Guard/PatrolSmooth (serveur, Cantin 06/12 : « le garde ne marche pas fluidement dans le magasin quand il patrouille ») :
-- module d'aide de GuardService (sous-dossier : le Loader ne le démarre pas). Interrupteur Features.GuardPatrolSmooth
-- (PROD) / GuardPatrolSmoothDev (DEV et TEST), lu à chaque pas (Guard/Switch, Shared/LiveFeatures) ; valeurs :
-- Config/Guards.PatrolSmooth (V0 Cantin 06/12). Calculs seulement : GuardService fait marcher et tourner le vigile.
--
-- Ronde de jour d'avant (a518, a529) : arrêt net à chacun des 10 points du tour (pause de 1,5 à 3 s, Walk coupée), puis
-- un pas de 0,6 stud vers la vitrine, joué sans Walk, qui le fait pivoter d'un coup (jusqu'à 165° sur 4 points sur 10
-- dans les magasins du DEV), puis il repart d'un coup vers le point suivant ; sur un tronçon barré par un rayon, un
-- chemin refait chaque seconde, suivi point par point (tous les 4 studs), et un crochet tout droit vers le point le
-- temps de chaque calcul. Allumé, seulement pour le vigile de jour en ronde :
--   - il passe les points sans s'arrêter (le point suivant est visé dès l'arrivée, Walk continue), sauf un point sur
--     PauseEvery, où il fait sa pause comme avant ;
--   - à la pause, il pivote sur place vers la vitrine à TurnSpeed degrés par seconde au plus (plus de pas glissé), puis,
--     les ResumeTurn dernières secondes, vers le point suivant : il repart déjà tourné ;
--   - tronçon barré : un seul chemin par tronçon (refait seulement s'il n'y en a plus), suivi au plus loin qu'il voit
--     (même règle que la poursuite derrière un obstacle), et le MoveTo en cours gardé le temps du calcul.
-- Ni la détection (cône, jauges, vue), ni les distances, ni les vitesses (DayPatrol.Speed), ni la poursuite ne changent.
--
-- API :
--   PatrolSmooth.On() -> boolean
--   PatrolSmooth.PauseHere(passed) -> boolean      pause à ce point ? `passed` : points passés sans pause depuis la dernière
--   PatrolSmooth.ResumeTurn() -> number            s
--   PatrolSmooth.Turn(frame, toward, dt) -> CFrame?   `frame` tourné vers `toward` (à plat) d'au plus TurnSpeed × dt ;
--                                                     nil s'il y est déjà (à 1° près) ou sans direction

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = (ReplicatedStorage :: any).Shared
local Guards = require(Shared.Config.Guards) :: any
local Switch = require(script.Parent.Switch) :: any

local SWITCH = "GuardPatrolSmooth"
local ALIGNED = math.rad(1)

local PatrolSmooth = {}

local function cfg(): any
	return Guards.PatrolSmooth
end

function PatrolSmooth.On(): boolean
	return cfg() ~= nil and Switch.On(SWITCH)
end

function PatrolSmooth.PauseHere(passed: number): boolean
	local every = cfg().PauseEvery
	if type(every) ~= "number" or every <= 1 then
		return true
	end
	return passed + 1 >= every
end

function PatrolSmooth.ResumeTurn(): number
	return cfg().ResumeTurn
end

-- Cap (radians) d'une direction à plat : 0 vers −Z, comme CFrame.Angles(0, cap, 0).
local function yawOf(v: Vector3): number
	return math.atan2(-v.X, -v.Z)
end

function PatrolSmooth.Turn(frame: CFrame, toward: Vector3, dt: number): CFrame?
	local target = Vector3.new(toward.X, 0, toward.Z)
	local look = frame.LookVector
	local current = Vector3.new(look.X, 0, look.Z)
	if target.Magnitude < 1e-3 or current.Magnitude < 1e-3 then
		return nil
	end
	local diff = (yawOf(target) - yawOf(current) + math.pi) % (2 * math.pi) - math.pi
	if math.abs(diff) <= ALIGNED then
		return nil
	end
	local stepMax = math.rad(cfg().TurnSpeed) * math.max(dt, 0)
	local yaw = yawOf(current) + math.clamp(diff, -stepMax, stepMax)
	local position = frame.Position
	return CFrame.lookAt(position, position + Vector3.new(-math.sin(yaw), 0, -math.cos(yaw)))
end

return PatrolSmooth
