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
--       Cantin 07/12 (Features.GuardStateReadable) : 8e argument facultatif `exact` (GuardLightCone.Exact()) : le bord des
--       meubles est cherché entre deux rayons voisins et la tache s'y arrête net (rayons ajoutés : `extra`)
--   GuardLightCone.Exact() -> Exact?                        réglages de cette recherche, nil coupé
-- Cantin 06/12 (Features.GuardConeMatch : le serveur voit ce que le joueur voit ; Guard/ConeMatch, GuardLightConeController) :
--   GuardLightCone.Match() -> boolean
--   GuardLightCone.Edge(look, offset, threeD) -> (number, number)   écart au bord du cône (degrés ; négatif : dedans) et
--                                                           distance (studs)
--   GuardLightCone.Touch(look, offset, threeD, margin) -> (boolean, number, number)   dans le cône à `margin` studs près
--                                                           (marge du corps : bord et bout de la portée) ; puis Edge
--       Cantin 07/12 (Features.GuardConeEdgeFix, serveur seulement) : 5e argument facultatif `reach`, marge de portée en
--       plus au bout du cône (Guard/ConeMatch) ; le dessin ne le passe jamais
--   GuardLightCone.Beam(fan, match) -> (number, number)     faisceau doux : longueur et largeur au bout ; `match` : coins
--                                                           à Range studs de la lentille (plus au-delà), et, avec
--                                                           l'éventail, gardé dans la zone éclairée (arrêté au premier
--                                                           meuble sur l'axe, resserré entre les rayons)
--   GuardLightCone.InFan(fan, origin, point) -> boolean     `point` dans la tache dessinée (mêmes triangles que le dessin)
-- L-941 (Cantin 16/12, Features.GuardZoneLight ; Config/Guards.ZoneLight) : la portée de la lampe dépend de la zone du
-- magasin. Le serveur la pose sur le vigile (attribut ZoneLight.RangeAttribute, Guard/DayAlert.Sync) ; InCone, Span, Fan,
-- Touch et Beam prennent un dernier argument facultatif `range` (nil : Alert.Range, comme avant).
--   GuardLightCone.RangeOf(model) -> number                 portée posée sur ce vigile par le serveur, sinon Alert.Range

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = (ReplicatedStorage :: any).Shared
local Guards = require(Shared.Config.Guards) :: any
local LiveFeatures = require(Shared.LiveFeatures) :: any

export type Ray = {
	dir: Vector3, -- direction horizontale (unitaire)
	near: number, -- début de la zone (studs au sol depuis l'aplomb de la lentille)
	far: number, -- fin, coupée au premier obstacle (near <= far <= max)
	max: number, -- fin sans obstacle (portée)
	extra: boolean?, -- Cantin 07/12 (GuardStateReadable) : rayon ajouté au bord d'un meuble (hors du pas régulier de l'éventail)
}

-- Cantin 07/12 (Features.GuardStateReadable) : recherche du bord des meubles dans la tache (GuardLightCone.Exact).
export type Exact = {
	steps: number, -- divisions de l'angle entre deux rayons voisins
	jump: number, -- écart de coupe (studs) à partir duquel un bord est cherché
	maxExtra: number, -- rayons ajoutés par tache, au plus
}

local GuardLightCone = {}

GuardLightCone.BeamName = "GuardFlashlightBeam" -- même nom que Guard/Flashlight.BeamName (serveur)
local SWITCH = "GuardLightCone"
local STEALTH_SWITCH = "StoreStealth" -- comme Guard/DayAlert : cône en 3D
local MATCH_SWITCH = "GuardConeMatch" -- Cantin 06/12 : le serveur voit ce que le joueur voit (Guard/ConeMatch)
local INSTANT_RED_SWITCH = "GuardConeInstantRed" -- Cantin 09/12 : cône rouge d'un coup dès que le vigile voit le joueur
local READABLE_SWITCH = "GuardStateReadable" -- Cantin 07/12 : tache coupée au bord des meubles (Exact)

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

-- L-941 : la portée donnée, sinon Alert.Range (comme avant).
local function rangeOr(range: number?): number
	return if range ~= nil then range else Guards.Alert.Range
end

-- L-941 : la portée de la lampe de ce vigile, posée par le serveur (Guard/DayAlert.Sync) ; sans attribut : Alert.Range.
function GuardLightCone.RangeOf(model: Instance): number
	local z = (Guards :: any).ZoneLight
	local value = if z ~= nil and type(z.RangeAttribute) == "string" then model:GetAttribute(z.RangeAttribute) else nil
	return if type(value) == "number" then value else Guards.Alert.Range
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
function GuardLightCone.InCone(look: Vector3, offset: Vector3, threeD: boolean, range: number?): boolean
	local c = Guards.Alert
	if offset.Magnitude > rangeOr(range) then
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
function GuardLightCone.Span(look: Vector3, u: Vector3, h: number, threeD: boolean, reach: number?): (number?, number?)
	local c = Guards.Alert
	local range = rangeOr(reach)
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
local function halfAngle(h: number, threeD: boolean, reach: number?): number?
	local c = Guards.Alert
	local range = rangeOr(reach)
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
	cast: (from: Vector3, to: Vector3) -> number?,
	exact: Exact?,
	reach: number?
): { Ray }
	local out: { Ray } = {}
	local ahead = flat(look)
	if ahead.Magnitude < 1e-3 or #heights == 0 then
		return out
	end
	ahead = ahead.Unit
	local h = floorY + heights[1] - eye.Y
	local found = halfAngle(h, threeD, reach)
	if found == nil then
		return out
	end
	-- Un dix-millième de radian en deçà du bord : les directions du bord restent dans le cône malgré les arrondis.
	local half = math.max(found - 1e-4, 0)
	local count = math.max(math.floor(rays), 2)
	local function rayAt(angle: number): Ray
		local u = rotate(ahead, angle)
		local near, max = GuardLightCone.Span(ahead, u, h, threeD, reach)
		if near == nil or max == nil then
			-- Bords de l'éventail en 3D : Near rejoint Max (arrondis) ; l'éventail se referme en pointe au bout.
			local range = rangeOr(reach)
			local edge = math.sqrt(math.max(range * range - h * h, 0))
			return { dir = u, near = edge, far = edge, max = edge }
		end
		-- Coupé au premier obstacle : le plus loin que porte l'un des rayons de vue (vers le HumanoidRootPart, la tête…).
		local clear = 0
		for _, height in heights do
			local target = eye + u * max + Vector3.new(0, floorY + height - eye.Y, 0)
			local hit = cast(eye, target)
			clear = math.max(clear, if hit == nil then max else math.clamp(hit, 0, 1) * max)
		end
		return { dir = u, near = near, far = math.clamp(clear, near, max), max = max }
	end
	local angles: { number } = {}
	for i = 0, count - 1 do
		local angle = -half + 2 * half * i / (count - 1)
		angles[i + 1] = angle
		out[i + 1] = rayAt(angle)
	end
	if exact == nil or exact.steps <= 0 or exact.maxExtra < 2 then
		return out
	end
	-- Cantin 07/12 (Features.GuardStateReadable : « je veux que le décor lui-même me permette de comprendre pourquoi ma
	-- cachette fonctionne ») : entre deux rayons voisins dont la coupe diffère (l'un arrêté par un meuble, l'autre non),
	-- la tache reliait les deux bouts en biais et débordait derrière le bout du meuble, d'une tranche au plus (5,7° avec
	-- 15 rayons : 2 à 3 studs à 25 studs). Le bord est cherché en divisant l'angle `steps` fois ; deux rayons y sont
	-- ajoutés, de part et d'autre : la tache s'arrête net au bord, comme la vue. Les plus grands écarts d'abord.
	type Jump = { index: number, gap: number }
	local jumps: { Jump } = {}
	for i = 1, count - 1 do
		local gap = math.abs(out[i].far - out[i + 1].far)
		if gap >= exact.jump then
			table.insert(jumps, { index = i, gap = gap })
		end
	end
	if #jumps == 0 then
		return out
	end
	table.sort(jumps, function(a: Jump, b: Jump): boolean
		if a.gap == b.gap then
			return a.index < b.index
		end
		return a.gap > b.gap
	end)
	local added: { [number]: { Ray } } = {}
	local budget = math.floor(exact.maxExtra)
	for _, jump in jumps do
		if budget < 2 then
			break
		end
		local i = jump.index
		local lo, hi = angles[i], angles[i + 1]
		local loRay, hiRay = out[i], out[i + 1]
		for _ = 1, exact.steps do
			local mid = (lo + hi) / 2
			local midRay = rayAt(mid)
			if math.abs(midRay.far - loRay.far) <= math.abs(midRay.far - hiRay.far) then
				lo, loRay = mid, midRay
			else
				hi, hiRay = mid, midRay
			end
		end
		-- Un vrai bord : la coupe saute encore entre les deux rayons les plus proches (sinon une pente : rien à ajouter).
		if math.abs(loRay.far - hiRay.far) >= exact.jump / 2 then
			local list: { Ray } = {}
			if loRay ~= out[i] then
				loRay.extra = true
				table.insert(list, loRay)
			end
			if hiRay ~= out[i + 1] then
				hiRay.extra = true
				table.insert(list, hiRay)
			end
			if #list > 0 then
				added[i] = list
				budget -= #list
			end
		end
	end
	if next(added) == nil then
		return out
	end
	local refined: { Ray } = {}
	for i = 1, count do
		table.insert(refined, out[i])
		local list = added[i]
		if list then
			for _, ray in list do
				table.insert(refined, ray)
			end
		end
	end
	return refined
end

-- Cantin 07/12 (Features.GuardStateReadable / GuardStateReadableDev, lu à chaque appel) : réglages de la recherche du
-- bord des meubles (Config/Guards.Readable.PatchRefine, PatchJump, PatchMaxExtra), ou nil : la tache d'avant.
local exactCache: Exact? = nil
function GuardLightCone.Exact(): Exact?
	local r = (Guards :: any).Readable
	if r == nil or type(r.PatchRefine) ~= "number" or r.PatchRefine <= 0 or type(r.PatchMaxExtra) ~= "number" or r.PatchMaxExtra < 2
		or LiveFeatures.On(READABLE_SWITCH) ~= true then
		return nil
	end
	local cached = exactCache
	if cached == nil then
		local made: Exact = { steps = r.PatchRefine, jump = if type(r.PatchJump) == "number" then r.PatchJump else 1.5, maxExtra = r.PatchMaxExtra }
		exactCache = made
		return made
	end
	return cached
end

-- Cantin 06/12 (Features.GuardConeMatch) ----------------------------------------------------------------------------

function GuardLightCone.InstantRed(): boolean
	return LiveFeatures.On(INSTANT_RED_SWITCH) == true
end

function GuardLightCone.Match(): boolean
	return (Guards :: any).ConeMatch ~= nil and LiveFeatures.On(MATCH_SWITCH) == true
end

function GuardLightCone.Edge(look: Vector3, offset: Vector3, threeD: boolean): (number, number)
	local half = math.clamp(Guards.Alert.ConeAngle, 0, 180)
	local distance = offset.Magnitude
	local ahead = if threeD then look else flat(look)
	local direction = if threeD then offset else flat(offset)
	if ahead.Magnitude < 1e-3 or direction.Magnitude < 1e-3 then
		return -half, distance -- sur l'axe (ou juste au-dessus de lui)
	end
	return math.deg(math.acos(math.clamp(ahead.Unit:Dot(direction.Unit), -1, 1))) - half, distance
end

function GuardLightCone.Touch(look: Vector3, offset: Vector3, threeD: boolean, margin: number, reach: number?, range: number?): (boolean, number, number)
	local edge, distance = GuardLightCone.Edge(look, offset, threeD)
	local beyond = if reach ~= nil and reach > 0 then reach else 0 -- marge de portée (Cantin 07/12) : au bout seulement
	local length = rangeOr(range) -- L-941 : portée de ce vigile
	if margin <= 0 then
		if beyond > 0 and distance > length then
			return distance <= length + beyond and edge <= 0, edge, distance
		end
		return GuardLightCone.InCone(look, offset, threeD, range), edge, distance
	end
	if distance > length + margin + beyond then
		return false, edge, distance
	end
	-- Le corps (un disque de `margin` studs) touche le bord : angle sous lequel on voit cette marge depuis la lentille.
	local reach = (if threeD then offset else flat(offset)).Magnitude
	local extra = if reach <= margin then 180 else math.deg(math.asin(margin / reach))
	return edge <= extra, edge, distance
end

-- Cantin 07/12 (GuardStateReadable) : l'éventail sans les rayons ajoutés au bord des meubles (pas régulier, axe au milieu).
local function regular(fan: { Ray }?): { Ray }?
	if fan == nil then
		return nil
	end
	local base: { Ray }? = nil
	for index, ray in fan do
		if ray.extra then
			if base == nil then
				base = table.move(fan, 1, index - 1, 1, {})
			end
		elseif base ~= nil then
			table.insert(base, ray)
		end
	end
	return base or fan
end

function GuardLightCone.Beam(given: { Ray }?, match: boolean, range: number?): (number, number)
	local c = Guards.Alert
	local angle = math.rad(math.clamp(c.ConeAngle, 0, 85))
	local reach = rangeOr(range) -- L-941 : portée de ce vigile
	if not match then
		return reach, 2 * reach * math.tan(angle)
	end
	-- Coins du faisceau à Range studs de la lentille (avant : Range ÷ cos ConeAngle, 45,7 studs pour 35 et 40°).
	local length = reach * math.cos(angle)
	local fan: { Ray }? = regular(given)
	local count = if fan then #fan else 0
	if fan == nil or count < 3 then
		return length, 2 * length * math.tan(angle)
	end
	local mid = (count + 1) / 2
	local center = fan[math.floor(mid)]
	local other = fan[math.ceil(mid)]
	local axis = (center.dir + other.dir)
	if axis.Magnitude < 1e-3 then
		return length, 2 * length * math.tan(angle)
	end
	axis = axis.Unit
	length = math.min(length, center.far, other.far)
	-- Demi-angle : de l'axe vers chaque bord, tant que la tache va jusqu'au bout du faisceau dans cette direction.
	local half = angle
	for _, step in { -1, 1 } do
		local reached = 0
		local i = if step < 0 then math.floor(mid) else math.ceil(mid)
		while i >= 1 and i <= count do
			local ray = fan[i]
			local cosine = math.clamp(ray.dir:Dot(axis), -1, 1)
			if ray.far * cosine < length - 0.05 then
				break
			end
			reached = math.acos(cosine)
			i += step
		end
		half = math.min(half, reached)
	end
	-- Au moins une demi-tranche de l'éventail : jamais un trait sans largeur.
	half = math.max(half, angle / math.max(count - 1, 1))
	return length, 2 * length * math.tan(half)
end

local function side(a: Vector3, b: Vector3, p: Vector3): number
	return (b.X - a.X) * (p.Z - a.Z) - (b.Z - a.Z) * (p.X - a.X)
end

local function inTriangle(a: Vector3, b: Vector3, c: Vector3, p: Vector3): boolean
	if math.abs(side(a, b, c)) < 1e-6 then
		return false -- triangle plat (début de la tache à la lentille) : rien dedans
	end
	local d1, d2, d3 = side(a, b, p), side(b, c, p), side(c, a, p)
	local negative = d1 < 0 or d2 < 0 or d3 < 0
	local positive = d1 > 0 or d2 > 0 or d3 > 0
	return not (negative and positive)
end

-- Les tranches dessinées par GuardLightConeController.drawFan : (ia, oa, ob) et (ia, ob, ib) entre deux directions.
function GuardLightCone.InFan(fan: { Ray }, origin: Vector3, point: Vector3): boolean
	for i = 1, #fan - 1 do
		local a, b = fan[i], fan[i + 1]
		local ia, oa = origin + a.dir * a.near, origin + a.dir * a.far
		local ib, ob = origin + b.dir * b.near, origin + b.dir * b.far
		if inTriangle(ia, oa, ob, point) or inTriangle(ia, ob, ib, point) then
			return true
		end
	end
	return false
end

return GuardLightCone
