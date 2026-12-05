--!strict
-- GuardLightCone (partagé, Cantin 05/12 : « il faut que la lumière du vigile qui patrouille soit vraiment visible, limite
-- que ça fasse un cône de lumière pour que les gens comprennent qu'il faut pas aller dans ce cône ») : la géométrie du
-- cône de lumière du vigile de jour en ronde, dessiné par GuardLightConeController (client). Interrupteur
-- Features.GuardLightCone (PROD) / GuardLightConeDev (DEV et TEST), lu à chaque appel (Shared/LiveFeatures) ; valeurs :
-- Config/Guards.LightCone (V0 Cantin 05/12).
--
-- Le cône montré est la zone où la jauge « ? » du vigile monte (serveur : GuardService._AlertTick, Guard/DayAlert) :
--   - origine : DayAlert.Eye (l'Attachment GuardFlashlightBeam du HumanoidRootPart quand la SpotLight du code y est,
--     sinon le HumanoidRootPart) ; direction : l'avant du HumanoidRootPart ;
--   - portée Guards.Alert.Range (distance en 3D jusqu'au HumanoidRootPart du joueur), demi-angle Guards.Alert.ConeAngle,
--     en 3D avec le braquage sous surveillance (Features.StoreStealth), sinon à l'horizontale (DayAlert.InCone) ;
--   - vu tant qu'un rayon libre va de la lentille au corps (ici : vers le HumanoidRootPart et vers la tête).
-- Les valeurs sont lues dans Config/Guards.Alert, jamais recopiées. Rien n'est décidé ici : la détection reste au serveur.
--
-- Tache au sol : pour chaque direction horizontale u de l'éventail, les distances d (au sol, depuis l'aplomb de la
-- lentille) où un joueur debout aurait son HumanoidRootPart dans le cône : [Near, Max], puis coupée au premier meuble
-- (Far). Le vigile est toujours debout (HumanoidRootPart droit : Guard/Inspect ne le tourne qu'autour de Y) : l'avant
-- est pris à l'horizontale.
--
-- API :
--   GuardLightCone.On() -> boolean
--   GuardLightCone.ThreeD() -> boolean                      cône en 3D (StoreStealth), comme DayAlert.InCone
--   GuardLightCone.Config() -> table?                       Config/Guards.LightCone
--   GuardLightCone.Alert() -> table                         Config/Guards.Alert (Range, ConeAngle)
--   GuardLightCone.BeamName                                 « GuardFlashlightBeam » (Guard/Flashlight.BeamName)
--   GuardLightCone.Origin(root) -> Vector3                  même point que DayAlert.Eye
--   GuardLightCone.InCone(look, offset, threeD) -> boolean  même test que DayAlert.InCone
--   GuardLightCone.Span(look, u, h, threeD) -> (number?, number?)   [Near, Max] le long de u, cible à h studs au-dessus de
--                                                           la lentille ; nil : aucun point
--   GuardLightCone.Fan(eye, look, floorY, heights, threeD, rays, cast) -> { Ray }
--       heights : hauteurs au-dessus du sol du joueur qui regarde (1 : HumanoidRootPart, test du cône ; suivantes : autres
--       rayons de vue) ; cast(from, to) -> number? : fraction du segment au premier obstacle (nil : libre)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = (ReplicatedStorage :: any).Shared
local Guards = require(Shared.Config.Guards) :: any
local LiveFeatures = require(Shared.LiveFeatures) :: any

export type Ray = {
	dir: Vector3, -- direction horizontale (unitaire)
	near: number, -- début de la zone (studs au sol depuis l'aplomb de la lentille)
	far: number, -- fin, coupée au premier obstacle (near <= far <= max)
	max: number, -- fin sans obstacle (portée)
}

local GuardLightCone = {}

GuardLightCone.BeamName = "GuardFlashlightBeam" -- même nom que Guard/Flashlight.BeamName (serveur)
local SWITCH = "GuardLightCone"
local STEALTH_SWITCH = "StoreStealth" -- comme Guard/DayAlert : cône en 3D

function GuardLightCone.Config(): any
	return (Guards :: any).LightCone
end

function GuardLightCone.Alert(): any
	return Guards.Alert
end

function GuardLightCone.On(): boolean
	return GuardLightCone.Config() ~= nil and Guards.Alert ~= nil and LiveFeatures.On(SWITCH) == true
end

function GuardLightCone.ThreeD(): boolean
	return LiveFeatures.On(STEALTH_SWITCH) == true
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- DayAlert.Eye : l'Attachment du faisceau quand la SpotLight du code y est, sinon le HumanoidRootPart.
function GuardLightCone.Origin(root: BasePart): Vector3
	local beam = root:FindFirstChild(GuardLightCone.BeamName)
	if beam and beam:IsA("Attachment") and beam:FindFirstChildOfClass("SpotLight") ~= nil then
		return beam.WorldPosition
	end
	return root.Position
end

-- DayAlert.InCone, mêmes valeurs (Config/Guards.Alert).
function GuardLightCone.InCone(look: Vector3, offset: Vector3, threeD: boolean): boolean
	local c = Guards.Alert
	if offset.Magnitude > c.Range then
		return false
	end
	local cosine = math.cos(math.rad(math.clamp(c.ConeAngle, 0, 180)))
	if threeD then
		if look.Magnitude < 1e-3 or offset.Magnitude < 1e-3 then
			return true
		end
		return look.Unit:Dot(offset.Unit) >= cosine
	end
	local ahead = flat(look)
	local direction = flat(offset)
	if ahead.Magnitude < 1e-3 or direction.Magnitude < 1e-3 then
		return true
	end
	return ahead.Unit:Dot(direction.Unit) >= cosine
end

-- Zone le long de la direction horizontale unitaire `u` pour une cible à `h` studs au-dessus de la lentille :
-- offset(d) = d·u + h·Y. Portée : d² + h² <= Range². En 3D (avant horizontal L, p = L·u, c = cos ConeAngle) :
-- d·p >= c·√(d² + h²), soit d >= |h|·c / √(p² − c²) quand p > c. À l'horizontale : toute la portée si L·u >= c.
function GuardLightCone.Span(look: Vector3, u: Vector3, h: number, threeD: boolean): (number?, number?)
	local c = Guards.Alert
	local range = c.Range
	if h * h > range * range then
		return nil, nil
	end
	local max = math.sqrt(range * range - h * h)
	local ahead = flat(look)
	if ahead.Magnitude < 1e-3 then
		return nil, nil
	end
	local cosine = math.cos(math.rad(math.clamp(c.ConeAngle, 0, 180)))
	local p = ahead.Unit:Dot(u)
	if not threeD then
		if p < cosine - 1e-9 then
			return nil, nil
		end
		return 0, max
	end
	if math.abs(h) < 1e-6 then
		if p < cosine - 1e-9 then
			return nil, nil
		end
		return 0, max
	end
	local gap = p * p - cosine * cosine
	if p <= 0 or gap <= 0 then
		return nil, nil
	end
	local near = math.abs(h) * cosine / math.sqrt(gap)
	if near > max then
		return nil, nil
	end
	return near, max
end

-- Demi-angle horizontal de l'éventail pour une cible à `h` studs au-dessus de la lentille : ConeAngle à l'horizontale
-- (ou à la même hauteur) ; en 3D, l'angle où Near rejoint Max (p* = c·√(1 + h² / Max²)). nil : rien à cette hauteur.
local function halfAngle(h: number, threeD: boolean): number?
	local c = Guards.Alert
	local range = c.Range
	if h * h >= range * range then
		return nil
	end
	local angle = math.rad(math.clamp(c.ConeAngle, 0, 180))
	if not threeD or math.abs(h) < 1e-6 then
		return angle
	end
	local max2 = range * range - h * h
	local p = math.cos(angle) * math.sqrt(1 + h * h / max2)
	if p >= 1 then
		return nil
	end
	return math.acos(p)
end

local function rotate(v: Vector3, angle: number): Vector3
	local cs, sn = math.cos(angle), math.sin(angle)
	return Vector3.new(v.X * cs + v.Z * sn, 0, -v.X * sn + v.Z * cs)
end

function GuardLightCone.Fan(
	eye: Vector3,
	look: Vector3,
	floorY: number,
	heights: { number },
	threeD: boolean,
	rays: number,
	cast: (from: Vector3, to: Vector3) -> number?
): { Ray }
	local out: { Ray } = {}
	local ahead = flat(look)
	if ahead.Magnitude < 1e-3 or #heights == 0 then
		return out
	end
	ahead = ahead.Unit
	local h = floorY + heights[1] - eye.Y
	local found = halfAngle(h, threeD)
	if found == nil then
		return out
	end
	-- Un dix-millième de radian en deçà du bord : les directions du bord restent dans le cône malgré les arrondis.
	local half = math.max(found - 1e-4, 0)
	local count = math.max(math.floor(rays), 2)
	for i = 0, count - 1 do
		local angle = -half + 2 * half * i / (count - 1)
		local u = rotate(ahead, angle)
		local near, max = GuardLightCone.Span(ahead, u, h, threeD)
		if near == nil or max == nil then
			-- Bords de l'éventail en 3D : Near rejoint Max (arrondis) ; l'éventail se referme en pointe au bout.
			local range = Guards.Alert.Range
			local edge = math.sqrt(math.max(range * range - h * h, 0))
			table.insert(out, { dir = u, near = edge, far = edge, max = edge })
			continue
		end
		-- Coupé au premier obstacle : le plus loin que porte l'un des rayons de vue (vers le HumanoidRootPart, la tête…).
		local clear = 0
		for _, height in heights do
			local target = eye + u * max + Vector3.new(0, floorY + height - eye.Y, 0)
			local hit = cast(eye, target)
			clear = math.max(clear, if hit == nil then max else math.clamp(hit, 0, 1) * max)
		end
		table.insert(out, { dir = u, near = near, far = math.clamp(clear, near, max), max = max })
	end
	return out
end

return GuardLightCone
