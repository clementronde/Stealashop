--!strict
-- PerfLite (Cantin 18/12, mobile : traitements permanents inutiles ; Features.MobilePerfLite / MobilePerfLiteDev) : une
-- animation de décor faite à chaque image (potions qui flottent, tapis au repos, colis de la vitrine exclusive) est sautée
-- tant que son élément est hors du champ de la caméra ; elle reprend à l'image où il y revient, à la pose de son horloge
-- (rien n'est rattrapé ni décalé). Dans le champ, rien ne change. Interrupteur coupé : jamais sauté, exactement comme avant.
--
--   PerfLite.On() -> boolean                              l'interrupteur, lu à chaque appel (LiveFeatures)
--   PerfLite.OffScreen(center, radius) -> boolean          vrai seulement si l'interrupteur est allumé et la sphère hors champ
--   PerfLite.Hidden(on, x, y, depth, radius, tanH, tanV)   le calcul pur (repère de la caméra), lu par le banc

local PerfLite = {}

local SWITCH = "MobilePerfLite"

local live: any = nil
local function liveFeatures(): any
	if live == nil then
		local ok, result = pcall(function(): any
			return require(script.Parent:WaitForChild("LiveFeatures")) :: any
		end)
		live = if ok then result else false
	end
	return live
end

function PerfLite.On(): boolean
	local module = liveFeatures()
	if not module then
		return false
	end
	local ok, on = pcall(module.On, SWITCH)
	return ok and on == true
end

-- Sphère (centre dans le repère de la caméra : x à droite, y en haut, depth devant) hors du cône de vue élargi du rayon.
-- Même test que HubController.sphereOnScreen (cadeaux du hub). on = false : jamais caché.
function PerfLite.Hidden(on: boolean, x: number, y: number, depth: number, radius: number, tanH: number, tanV: number): boolean
	if not on then
		return false
	end
	if depth < -radius then
		return true -- derrière la caméra
	end
	return math.abs(x) > depth * tanH + radius * math.sqrt(1 + tanH * tanH)
		or math.abs(y) > depth * tanV + radius * math.sqrt(1 + tanV * tanV)
end

function PerfLite.OffScreen(center: Vector3, radius: number): boolean
	if not PerfLite.On() then
		return false
	end
	local camera = workspace.CurrentCamera
	if camera == nil then
		return false
	end
	local viewport = camera.ViewportSize
	if viewport.X <= 0 or viewport.Y <= 0 then
		return false
	end
	local tanV = math.tan(math.rad(camera.FieldOfView) / 2)
	local tanH = tanV * viewport.X / viewport.Y
	local local_ = camera.CFrame:PointToObjectSpace(center)
	return PerfLite.Hidden(true, local_.X, local_.Y, -local_.Z, radius, tanH, tanV)
end

return PerfLite
