--!strict
-- CarryZoom (Cantin 14/12 et 21/12 : « plus l'objet porté est gros, plus on peut dézoomer, et la caméra recule un peu
-- toute seule ») : calcul seul, sans service Roblox ; lu par Controllers/CarryZoomController, essayé par
-- tools/ironix/bancs/carryzoom-banc. Valeurs : Config/Camera.Carry. Une « séance » dure du premier gros objet porté au
-- retour fini : `Saved` = la distance du joueur avant, `Asked` = celle que le jeu demande à la caméra de Roblox.
export type Settings = {
	FromSize: number,
	MaxPerStud: number,
	MaxDistance: number,
	AutoPerStud: number,
	AutoDistance: number,
	RampTime: number,
}

type Ramp = { From: number, To: number, Time: number, Ceiling: boolean }

export type Session = {
	Saved: number,
	Asked: number,
	BaseMin: number,
	BaseMax: number,
	Touched: boolean, -- le joueur a zoomé lui-même : plus aucun mouvement voulu par le jeu
	Ramp: Ramp?,
}

export type Input = {
	Dt: number,
	Size: number, -- plus grande dimension (studs) de l'objet porté ou tenu ; 0 : rien
	Distance: number, -- distance actuelle de la caméra à son point visé
	UserZoomed: boolean,
	BaseMin: number, -- Player.CameraMinZoomDistance et Max d'avant (lus à l'ouverture de la séance)
	BaseMax: number,
}

local FIRST_PERSON = 1.5 -- en dessous : vue à la première personne, le jeu n'y touche pas

local CarryZoom = {}

-- Distance de dézoom permise avec un objet de `size` studs.
function CarryZoom.MaxFor(settings: Settings, size: number, baseMax: number): number
	if size < settings.FromSize then
		return baseMax
	end
	local wider = baseMax + (size - settings.FromSize) * settings.MaxPerStud
	return math.max(baseMax, math.min(settings.MaxDistance, wider))
end

-- Distance où le recul tout seul amène la caméra (jamais plus près que `saved`).
function CarryZoom.AutoFor(settings: Settings, size: number, saved: number): number
	if size < settings.FromSize then
		return saved
	end
	return math.max(saved, math.min(settings.AutoDistance, size * settings.AutoPerStud))
end

-- Rend la séance (nil : finie ou pas ouverte) et les deux distances à poser sur le Player (nil : ne rien écrire).
function CarryZoom.Step(settings: Settings, session: Session?, input: Input): (Session?, number?, number?)
	local big = input.Size >= settings.FromSize
	local state = session
	if state == nil then
		if not big or input.Distance < FIRST_PERSON then
			return nil, nil, nil
		end
		state = {
			Saved = input.Distance,
			Asked = input.Distance,
			BaseMin = input.BaseMin,
			BaseMax = input.BaseMax,
			Touched = false,
			Ramp = nil,
		}
	end
	local current = state :: Session
	local ramp = current.Ramp
	if input.UserZoomed and session ~= nil then
		current.Touched = true
		if ramp and not ramp.Ceiling then
			ramp = nil
		end
	end
	local max = CarryZoom.MaxFor(settings, input.Size, current.BaseMax)
	if not current.Touched then
		local want = CarryZoom.AutoFor(settings, input.Size, current.Saved)
		local target = if ramp then ramp.To else current.Asked
		if math.abs(want - target) > 0.5 then
			ramp = { From = current.Asked, To = want, Time = 0, Ceiling = false }
		end
	elseif not big and ramp == nil and input.Distance > current.BaseMax + 0.5 then
		-- Zoom du joueur gardé, mais au-delà du maximum d'avant : ramené en douceur.
		ramp = { From = input.Distance, To = current.BaseMax, Time = 0, Ceiling = true }
	end
	local min = current.BaseMin
	if ramp then
		ramp.Time += input.Dt
		local alpha = math.clamp(ramp.Time / settings.RampTime, 0, 1)
		local eased = alpha * alpha * (3 - 2 * alpha)
		current.Asked = ramp.From + (ramp.To - ramp.From) * eased
		if ramp.To > ramp.From then
			min = current.Asked
			max = math.max(max, current.Asked)
		else
			max = math.max(current.Asked, current.BaseMin)
		end
		if alpha >= 1 then
			ramp = nil
		end
		current.Ramp = ramp
		return current, min, max
	end
	current.Ramp = nil
	if not big then
		return nil, current.BaseMin, current.BaseMax
	end
	return current, min, max
end

return CarryZoom
