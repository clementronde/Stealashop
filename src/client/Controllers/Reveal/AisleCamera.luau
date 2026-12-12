--!strict
-- AisleCamera (client) : Cantin 10/12 (Supérette de la zone 1, rayons serrés depuis le portage des zones, L-669, L-686 :
-- « quand j'ouvre une box, l'animation est très proche : on est empêché de voir l'animation parce qu'il y a une étagère
-- juste derrière nous »). Features.UnboxAisleCamera / UnboxAisleCameraDev, valeurs Config/Reveal.AisleCamera.
--
-- Pourquoi : la caméra de l'ouverture (Reveal/Unbox.CameraTarget) se place côté allée, à Config/Unbox.New.Camera.Distance
-- (11 studs) du colis ; Unbox.Clear la rapproche devant le premier meuble touché s'il est à plus de MinDistance (5),
-- sinon le cache. Dans une allée de 5 à 6 studs, la gondole d'en face l'arrête à 5 ou 6 studs : la caméra est collée au
-- rayon, l'animation vue de trop près.
--
-- Ici, chez l'ouvreur seulement (RevealController.cameraTarget, étapes Unbox et révélation hors rig CAM_Reveal) : si la
-- vue prévue est dégagée sur au moins Keep × sa longueur, rien ne change (nil : la caméra d'avant, Unbox.Clear compris).
-- Sinon, les angles de Candidates sont essayés dans l'ordre (plus haut d'abord, puis tournés le long de l'allée, du côté
-- opposé au perso de l'ouvreur d'abord), mesurés par une sphère (rayon Room, comme Unbox.Clear) qui ignore les volumes
-- invisibles, les personnages et ce que la scène a caché. Le premier dégagé sur Keep × la longueur prévue, et dont le
-- point reste dans le volume Bounds du magasin, est pris (la caméra s'arrête Margin devant un obstacle plus loin). Aucun :
-- le plus dégagé s'il gagne au moins Gain studs sur la vue prévue, sinon nil (la caméra d'avant).
-- Rien n'est rendu transparent et rien n'est créé : il n'y a rien à remettre à la fin, quelle que soit la façon dont la
-- scène se termine (capture, mort, sortie, fin brutale). L'angle choisi est gardé ; une recherche complète a lieu au plus
-- toutes les Recheck s, ou tout de suite si l'angle choisi se bouche.
-- Interrupteur lu une fois par scène (AisleCamera.New). Coupé, module absent ou Workspace:Spherecast absent (faux arbre
-- d'un banc) : nil partout, la caméra d'avant exactement.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")

local AisleCamera = {}

local UP = Vector3.new(0, 1, 0)
local CAST_TRIES = 12 -- contacts écartés au plus (volumes invisibles, pièces cachées, personnages) sur un trajet

export type Candidate = { Yaw: number, Lift: number }
export type Cfg = { Keep: number, Gain: number, Recheck: number, Candidates: { Candidate } }

export type Memo = {
	on: boolean,
	stage: string?,
	index: number, -- 0 : la vue prévue ; sinon l'angle de Candidates choisi
	side: number, -- +1 ou -1 : côté de l'angle tourné, sur la droite de l'axe de la vue prévue
	floor: number, -- studs dégagés en dessous desquels l'angle choisi est abandonné avant la prochaine recherche
	nextScan: number,
}

export type Request = {
	stage: string, -- "Unbox" ou "Reveal" : un changement d'étape relance la recherche
	focus: Vector3, -- point visé
	from: Vector3, -- caméra prévue (avant Unbox.Clear)
	scale: number, -- × Lift (taille montrée de l'objet pendant la révélation ; 1 à l'ouverture)
	store: Instance?, -- le magasin (son Bounds borne la caméra)
	exclude: { Instance }, -- en plus des personnages
	room: number, -- rayon de la sphère (Config/Unbox.New.Camera.Room)
	margin: number, -- écart gardé devant un obstacle (Config/Unbox.New.Camera.Margin)
	now: number, -- os.clock()
}

local function featureOn(name: string): boolean
	local ok, on = pcall(function(): boolean
		local Features = require(Config:WaitForChild("Features")) :: any
		if Features[name] == true then
			return true
		end
		if Features[name .. "Dev"] ~= true then
			return false
		end
		local ProductIds = require(Config:WaitForChild("ProductIds")) :: any
		return ProductIds.IsDev == true
	end)
	return ok and on == true
end

local function cfgOf(): Cfg?
	local ok, cfg = pcall(function(): any
		return (require(Config:WaitForChild("Reveal")) :: any).AisleCamera
	end)
	if not ok or type(cfg) ~= "table" or type(cfg.Candidates) ~= "table" then
		return nil
	end
	return cfg :: Cfg
end

local function flat(v: Vector3): Vector3?
	local f = Vector3.new(v.X, 0, v.Z)
	if f.Magnitude < 1e-3 then
		return nil
	end
	return f.Unit
end

-- Une nouvelle mémoire, interrupteur lu maintenant (une fois par scène).
function AisleCamera.New(): Memo
	return { on = featureOn("UnboxAisleCamera") and cfgOf() ~= nil, stage = nil, index = 0, side = 1, floor = 0, nextScan = 0 }
end

-- Point visé et caméra prévue de l'ouverture, comme Reveal/Unbox.CameraTarget (sans Unbox.Clear) ; nil si l'état ne les
-- donne pas (forme changée : la caméra d'avant).
function AisleCamera.UnboxAim(state: any, new: any): (Vector3?, Vector3?)
	local ok, focus, from = pcall(function(): (Vector3, Vector3)
		local cam = new.Camera
		local base: CFrame = state.base
		local focus = base.Position
			+ (state.side0 :: Vector3) * (new.StandSide * 0.5)
			+ UP * (cam.LookHeight + (state.camLift or 0))
		-- L-772 : même recul que Unbox.CameraTarget pour un colis montré grossi (New.Camera.FitTop) ; sans hauteur : Distance.
		local distance = cam.Distance
		local fit = cam.FitTop
		if type(fit) == "table" and type(state.boxHeight) == "number" then
			local top = state.boxHeight * math.max(state.tierScale or 1, 1) + fit.Room - cam.LookHeight
			distance = math.max(distance, math.min(top / (fit.Share * math.tan(math.rad(fit.Fov) / 2)), fit.Max))
		end
		local from = focus + base.LookVector * distance + UP * (cam.Height - cam.LookHeight)
		return focus, from
	end)
	if not ok or typeof(focus) ~= "Vector3" or typeof(from) ~= "Vector3" then
		return nil, nil
	end
	return focus, from
end

local function ignorable(part: Instance): boolean
	if not part:IsA("BasePart") then
		return true
	end
	if part.Transparency >= 0.95 or part.LocalTransparencyModifier >= 0.95 then
		return true -- volume invisible, ou pièce cachée par la scène (colis du rayon, rayon déjà caché, autres joueurs)
	end
	local model = part:FindFirstAncestorOfClass("Model")
	return model ~= nil and model:FindFirstChildOfClass("Humanoid") ~= nil -- vigile, témoin, PNJ : ils bougent
end

-- Studs dégagés de `focus` le long de `offset` (au plus sa longueur). Sphère indisponible (faux Workspace) : la longueur
-- entière (la vue prévue passe pour dégagée : nil plus haut, la caméra d'avant).
local function clearance(focus: Vector3, offset: Vector3, room: number, exclude: { Instance }): number
	local length = offset.Magnitude
	if length < 1e-3 then
		return 0
	end
	local list = table.clone(exclude)
	for _ = 1, CAST_TRIES do
		local ok, hit = pcall(function(): RaycastResult?
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = list
			return Workspace:Spherecast(focus, room, offset, params)
		end)
		if not ok then
			return length
		end
		if hit == nil then
			return length
		end
		local result = hit :: RaycastResult
		if not ignorable(result.Instance) then
			return math.min(result.Distance, length)
		end
		table.insert(list, result.Instance)
	end
	return length
end

local function insideBounds(store: Instance?, point: Vector3): boolean
	local bounds = if store then store:FindFirstChild("Bounds", true) else nil
	if bounds == nil or not bounds:IsA("BasePart") then
		return true
	end
	local at = bounds.CFrame:PointToObjectSpace(point)
	return math.abs(at.X) <= bounds.Size.X / 2 and math.abs(at.Z) <= bounds.Size.Z / 2
end

-- Côtés essayés pour un angle tourné (+1 : à droite de l'axe de la vue prévue) : opposé au perso de l'ouvreur d'abord
-- (sinon droite puis gauche).
local function sidesOf(horizontal: Vector3, focus: Vector3): { number }
	local right = horizontal:Cross(UP).Unit
	local character = Players.LocalPlayer and Players.LocalPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root and root:IsA("BasePart") then
		local toward = Vector3.new(root.Position.X - focus.X, 0, root.Position.Z - focus.Z)
		if toward.Magnitude > 0.5 and toward:Dot(right) > 0 then
			return { -1, 1 }
		end
	end
	return { 1, -1 }
end

local function offsetOf(cand: Candidate, horizontal: Vector3, side: Vector3, reach: number, rise: number, scale: number): Vector3
	local yaw = math.rad(cand.Yaw)
	local direction = horizontal * math.cos(yaw) + side * math.sin(yaw)
	return direction * reach + UP * (rise + cand.Lift * scale)
end

-- Caméra choisie pour cette image, ou nil (la caméra d'avant).
function AisleCamera.Spot(memo: Memo, request: Request): Vector3?
	if not memo.on then
		return nil
	end
	local cfg = cfgOf()
	if cfg == nil then
		return nil
	end
	local focus = request.focus
	local planned = request.from - focus
	local horizontal = flat(planned)
	if horizontal == nil then
		return nil
	end
	local h = horizontal :: Vector3
	local reach = Vector3.new(planned.X, 0, planned.Z).Magnitude
	local rise = planned.Y
	local length = planned.Magnitude
	local need = cfg.Keep * length
	local exclude = table.clone(request.exclude)
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(exclude, player.Character)
		end
	end
	local sides = sidesOf(h, focus)

	local function place(offset: Vector3, clear: number): Vector3
		return focus + offset.Unit * math.min(offset.Magnitude, clear - request.margin)
	end
	local function try(index: number, sign: number): (Vector3?, number)
		local cand = cfg.Candidates[index]
		if cand == nil then
			return nil, 0
		end
		local offset = offsetOf(cand, h, h:Cross(UP).Unit * sign, reach, rise, request.scale)
		local clear = clearance(focus, offset, request.room, exclude)
		local point = place(offset, clear)
		if clear - request.margin <= 0 or not insideBounds(request.store, point) then
			return nil, 0
		end
		return point, clear
	end

	-- Entre deux recherches : l'angle choisi, remesuré, tant qu'il reste dégagé.
	if memo.stage == request.stage and request.now < memo.nextScan then
		if memo.index == 0 then
			return nil
		end
		local point, clear = try(memo.index, memo.side)
		if point and clear >= memo.floor then
			return point
		end
	end

	memo.stage = request.stage
	memo.nextScan = request.now + cfg.Recheck
	local clear0 = clearance(focus, planned, request.room, exclude)
	if clear0 >= need then
		memo.index = 0
		return nil
	end
	local bestPoint: Vector3?, bestClear, bestIndex, bestSide = nil, -math.huge, 0, 1
	for index, cand in cfg.Candidates do
		for k = 1, if cand.Yaw == 0 then 1 else 2 do
			local sign = sides[k]
			local point, clear = try(index, sign)
			if point then
				if clear >= need then
					memo.index, memo.side, memo.floor = index, sign, need
					return point
				end
				if clear > bestClear then
					bestPoint, bestClear, bestIndex, bestSide = point, clear, index, sign
				end
			end
		end
	end
	if bestPoint and bestClear >= clear0 + cfg.Gain then
		memo.index, memo.side, memo.floor = bestIndex, bestSide, clear0 + cfg.Gain
		return bestPoint
	end
	memo.index = 0
	return nil
end

return AisleCamera
