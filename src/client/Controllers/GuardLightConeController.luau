--!strict
-- GuardLightConeController (client, Cantin 05/12 : « il faut que la lumière du vigile qui patrouille soit vraiment
-- visible, limite que ça fasse un cône de lumière pour que les gens comprennent qu'il faut pas aller dans ce cône »).
-- Interrupteur Features.GuardLightCone (PROD) / GuardLightConeDev (DEV et TEST), lu à chaque pas (Shared/LiveFeatures,
-- rallumable sans republier) ; géométrie : Shared/GuardLightCone ; valeurs : Config/Guards.LightCone (V0 Cantin 05/12).
--
-- Pour chaque vigile de jour en ronde (tag WitnessGauge.GuardTag posé par Guard/DayAlert, attribut GuardPatrol de
-- GuardService) dont la lampe est allumée (SpotLight du faisceau ou du code, ou lampe AlertLamp de Clément), à
-- MaxCameraDistance studs au plus de la caméra, ce client dessine chez lui :
--   (a) un faisceau doux : deux Beams tournés vers la caméra (halo large et cœur), de la lentille (DayAlert.Eye) à
--       Alert.Range studs devant le vigile, aussi larges au bout que le cône, qui s'effacent vers le bout ; leurs
--       Attachments sont rangés dans le HumanoidRootPart du vigile (chez ce client seulement) : ils le suivent, balayage
--       de Guard/Inspect compris, sans calcul par image ;
--   (b) une tache au sol en éventail : là où le HumanoidRootPart de CE joueur, debout, serait dans le cône (même portée,
--       même angle, cône en 3D avec StoreStealth), coupée au premier meuble par les rayons de vue (vers le
--       HumanoidRootPart et vers la tête, comme GuardService._StealthSees), recalculée UpdateRate fois par seconde
--       (WedgeParts translucides sans collision, CanQuery et CanTouch coupés, créées une fois par vigile et recyclées) ;
--       entre deux calculs, elle suit le HumanoidRootPart du vigile à chaque image (BulkMoveTo).
-- Couleur : celle de la lampe, qui passe à WarnColor puis AlertColor quand la jauge « ? » de ce joueur monte (attributs
-- de Shared/WitnessGauge, les mêmes que la bulle), AlertColor pendant le « ! ».
-- Rien n'est envoyé au serveur ni décidé ici. La nuit, les vigiles de nuit n'ont pas ce tag : rien ne change.
-- Interrupteur coupé : aucune instance n'est créée ; coupé en route, tout ce que ce client a posé est détruit.
-- Cantin 06/12 (Features.GuardConeMatch : « le cône que je vois à l'écran correspond-il à celui que le serveur utilise ? ») :
-- le dessin ne ment plus. (a) Le faisceau gardait une largeur de cône jusqu'à Range studs devant : ses coins étaient à
-- Range ÷ cos ConeAngle de la lentille (45,7 studs pour 35 et 40°, 10,7 de trop) et il traversait les rayons (un joueur
-- caché derrière un rayon était dans le faisceau). Allumé : coins à Range studs, arrêté au premier meuble sur son axe,
-- resserré entre les rayons (Shared/GuardLightCone.Beam, d'après la tache). (b) La tache est coupée avec le rayon du
-- genou aussi (le serveur voit par le torse, le genou ou la tête). _Contains et _Shown : relevé [GuardNoticeClient].
-- L-941 (Cantin 16/12, Features.GuardZoneLight) : portée de chaque vigile lue sur lui (Shared/GuardLightCone.RangeOf,
-- posée par le serveur selon la zone de son magasin ; sans attribut : Alert.Range, comme avant) ; portée nulle (zone 1) :
-- rien n'est dessiné pour lui.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GuardLightCone = require(Shared:WaitForChild("GuardLightCone")) :: any
local WitnessGauge = require(Shared:WaitForChild("WitnessGauge")) :: any

local FOLDER_NAME = "GuardLightCones" -- Workspace, chez ce client seulement
local START_NAME = "GuardLightCone_Start"
local END_NAME = "GuardLightCone_End"
local GLOW_NAME = "GuardLightCone_Glow"
local CORE_NAME = "GuardLightCone_Core"
local PATROL_ATTRIBUTE = "GuardPatrol" -- GuardService (setState) : vigile de jour en ronde
local ACTIVE_FOLDER = "ActiveGuards" -- GuardService
local CODE_LIGHT_SUFFIX = "_Code" -- Guard/DayAlert : la SpotLight du code, <LampName>_Code
local FLOOR_PROBE = 30 -- rayon vers le bas pour trouver le sol sous le vigile (studs)
local REFAN_AFTER = 0.5 -- éventail recalculé au moins à ce rythme même immobile (s)
local KNEE_HEIGHT = 1.5 -- comme GuardService : rayon du genou, au-dessus des pieds (studs)

local player = Players.LocalPlayer

type Record = {
	model: Model,
	root: BasePart,
	start: Attachment,
	finish: Attachment,
	glow: Beam,
	core: Beam,
	holder: Model,
	wedges: { BasePart },
	locals: { CFrame }, -- place de chaque WedgePart dans le repère du HumanoidRootPart
	frames: { CFrame },
	shown: boolean,
	color: Color3?,
	lastEye: Vector3?,
	lastLook: Vector3?,
	lastThreeD: boolean?,
	lastMatch: boolean?,
	lastRange: number?, -- L-941 : portée du dernier éventail
	fan: { any }?, -- dernier éventail calculé (Cantin 06/12 : faisceau gardé dans la zone éclairée, relevé [GuardNoticeClient])
	fanFrame: CFrame?, -- repère du HumanoidRootPart à ce calcul
	fanOrigin: Vector3?, -- aplomb de la lentille à ce calcul, à hauteur de la tache
	fanAt: number,
}

local GuardLightConeController = {}

local records: { [Model]: Record } = {}
local folder: Folder? = nil
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = true -- comme GuardService : volumes, vitre cassée, colis porté ne cachent rien
rayParams.IgnoreWater = true
local accumulated = 0
local bulk = typeof((Workspace :: any).BulkMoveTo) == "function"

local function cfg(): any
	return GuardLightCone.Config()
end

local function getFolder(): Folder
	local current = folder
	if current and current.Parent == Workspace then
		return current
	end
	local created = Instance.new("Folder")
	created.Name = FOLDER_NAME
	created.Parent = Workspace
	folder = created
	return created
end

-- La lampe du vigile : SpotLight du faisceau, sinon celle du code, sinon la lumière de la lampe AlertLamp de Clément.
local function lampOf(model: Model, root: BasePart): Light?
	local beam = root:FindFirstChild(GuardLightCone.BeamName)
	local spot = if beam then beam:FindFirstChildWhichIsA("Light") else nil
	if spot then
		return spot
	end
	local alert = GuardLightCone.Alert()
	local code = model:FindFirstChild(alert.LampName .. CODE_LIGHT_SUFFIX, true)
	if code and code:IsA("Light") then
		return code
	end
	local holder = model:FindFirstChild(alert.LampName, true)
	if holder then
		if holder:IsA("Light") then
			return holder
		end
		local inner = holder:FindFirstChildWhichIsA("Light", true)
		if inner then
			return inner
		end
	end
	return nil
end

local function destroyRecord(rec: Record)
	for _, inst in { rec.start, rec.finish, rec.glow, rec.core, rec.holder } :: { Instance } do
		inst:Destroy()
	end
end

local function clearAll()
	for model, rec in records do
		destroyRecord(rec)
		records[model] = nil
	end
	local current = folder
	if current then
		folder = nil
		current:Destroy()
	end
end

local function newBeam(name: string, root: BasePart, a0: Attachment, a1: Attachment): Beam
	local c = cfg()
	local beam = Instance.new("Beam")
	beam.Name = name
	beam.Attachment0 = a0
	beam.Attachment1 = a1
	beam.FaceCamera = true
	beam.Segments = 1
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Brightness = c.BeamBrightness
	beam.Enabled = false
	beam.Parent = root
	return beam
end

-- WedgeParts d'une tache : 4 par tranche. Cantin 07/12 (Features.GuardStateReadable) : la tache s'arrête au bord des
-- meubles (Shared/GuardLightCone.Exact) avec des rayons en plus, donc des tranches en plus ; coupé : le nombre d'avant.
local function wedgeCount(): number
	local c = cfg()
	local exact = GuardLightCone.Exact()
	return 4 * (math.max(math.floor(c.Rays), 2) - 1 + (if exact then math.floor(exact.maxExtra) else 0))
end

local function create(model: Model, root: BasePart): Record
	local c = cfg()
	local start = Instance.new("Attachment")
	start.Name = START_NAME
	start.Parent = root
	local finish = Instance.new("Attachment")
	finish.Name = END_NAME
	finish.Parent = root
	local glow = newBeam(GLOW_NAME, root, start, finish)
	local core = newBeam(CORE_NAME, root, start, finish)
	glow.Transparency = NumberSequence.new(c.BeamNearTransparency, 1)
	core.Transparency = NumberSequence.new(c.CoreNearTransparency, 1)
	local holder = Instance.new("Model")
	holder.Name = model.Name
	local wedges: { BasePart } = {}
	local locals: { CFrame } = {}
	local frames: { CFrame } = {}
	for i = 1, wedgeCount() do
		local wedge = Instance.new("WedgePart")
		wedge.Name = "Wedge"
		wedge.Anchored = true
		wedge.CanCollide = false
		wedge.CanQuery = false
		wedge.CanTouch = false
		wedge.CastShadow = false
		wedge.Material = Enum.Material.Neon
		wedge.Transparency = 1
		wedge.Size = Vector3.new(c.FloorThickness, c.FloorThickness, c.FloorThickness)
		wedge.Parent = holder
		wedges[i] = wedge
		locals[i] = CFrame.identity
		frames[i] = CFrame.identity
	end
	local rec: Record = {
		model = model,
		root = root,
		start = start,
		finish = finish,
		glow = glow,
		core = core,
		holder = holder,
		wedges = wedges,
		locals = locals,
		frames = frames,
		shown = false,
		color = nil,
		lastEye = nil,
		lastLook = nil,
		lastThreeD = nil,
		lastMatch = nil,
		lastRange = nil,
		fan = nil,
		fanFrame = nil,
		fanOrigin = nil,
		fanAt = -math.huge,
	}
	records[model] = rec
	return rec
end

local function hide(rec: Record)
	if not rec.shown then
		return
	end
	rec.shown = false
	rec.glow.Enabled = false
	rec.core.Enabled = false
	rec.holder.Parent = nil
end

local function show(rec: Record)
	if rec.shown then
		return
	end
	rec.shown = true
	rec.glow.Enabled = true
	rec.core.Enabled = true
	rec.holder.Parent = getFolder()
end

-- Les rayons ignorent les vigiles, les personnages et ce que ce client dessine (comme GuardService).
local function refreshFilter()
	local list: { Instance } = {}
	if folder then
		table.insert(list, folder :: Folder)
	end
	local active = Workspace:FindFirstChild(ACTIVE_FOLDER)
	if active then
		table.insert(list, active)
	end
	for _, other in Players:GetPlayers() do
		local character = other.Character
		if character then
			table.insert(list, character)
		end
	end
	for model in records do
		table.insert(list, model)
	end
	rayParams.FilterDescendantsInstances = list
end

local function cast(from: Vector3, to: Vector3): number?
	local direction = to - from
	local length = direction.Magnitude
	if length < 1e-3 then
		return nil
	end
	local hit = Workspace:Raycast(from, direction, rayParams)
	if hit == nil then
		return nil
	end
	return (hit.Position - from).Magnitude / length
end

-- Hauteurs au-dessus du sol du joueur qui regarde : son HumanoidRootPart (test du cône), puis sa tête (autre rayon de vue).
local function viewerHeights(): { number }
	local c = cfg()
	local character = player and player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local rootHeight = c.DefaultRootHeight
	local headRise = c.HeadRise
	if root and root:IsA("BasePart") and humanoid then
		rootHeight = humanoid.HipHeight + root.Size.Y / 2
		local head = (character :: Model):FindFirstChild("Head")
		if head and head:IsA("BasePart") then
			headRise = head.Position.Y - root.Position.Y
		end
	end
	if GuardLightCone.Match() then
		-- Cantin 06/12 (Features.GuardConeMatch) : le rayon du genou aussi, comme GuardService._StealthSees (torse, genou, tête).
		return { rootHeight, rootHeight + headRise, KNEE_HEIGHT }
	end
	return { rootHeight, rootHeight + headRise }
end

local function floorOf(model: Model, root: BasePart): number
	local hit = Workspace:Raycast(root.Position, Vector3.new(0, -FLOOR_PROBE, 0), rayParams)
	if hit then
		return hit.Position.Y
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local hip = if humanoid then humanoid.HipHeight else 2
	return root.Position.Y - hip - root.Size.Y / 2
end

local function colorFor(model: Model, lamp: Light?): Color3
	local c = cfg()
	local base: Color3 = if lamp then lamp.Color else GuardLightCone.Alert().FallbackColor
	local state, fill = WitnessGauge.read(model, Workspace:GetServerTimeNow(), if player then player.UserId else nil)
	if state == "Call" then
		return c.AlertColor
	end
	-- Cantin 09/12 (Features.GuardConeInstantRed) : vu (jauge > 0) = rouge plein d'un coup, sans orange ni dégradé.
	if fill > 0 and GuardLightCone.InstantRed() then
		return c.AlertColor
	end
	local warnAt = math.clamp(c.WarnAt, 1e-3, 1)
	if fill <= warnAt then
		return base:Lerp(c.WarnColor, fill / warnAt)
	end
	return (c.WarnColor :: Color3):Lerp(c.AlertColor, math.clamp((fill - warnAt) / math.max(1 - warnAt, 1e-3), 0, 1))
end

-- Un triangle avec deux WedgeParts (leurs places dans le repère `base`), épaisseur `thickness` ; plat : caché.
local function triangle(a: Vector3, b: Vector3, cc: Vector3, rec: Record, index: number, base: CFrame, thickness: number, transparency: number)
	local w1, w2 = rec.wedges[index], rec.wedges[index + 1]
	local ab, ac, bc = b - a, cc - a, cc - b
	if ac:Cross(ab).Magnitude < 1e-3 then
		w1.Transparency = 1
		w2.Transparency = 1
		return
	end
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if abd > acd and abd > bcd then
		cc, a = a, cc
	elseif acd > bcd and acd > abd then
		a, b = b, a
	end
	ab, ac, bc = b - a, cc - a, cc - b
	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local height = math.abs(ab:Dot(up))
	w1.Size = Vector3.new(thickness, height, math.abs(ab:Dot(back)))
	w2.Size = Vector3.new(thickness, height, math.abs(ac:Dot(back)))
	rec.locals[index] = base:ToObjectSpace(CFrame.fromMatrix((a + b) / 2, right, up, back))
	rec.locals[index + 1] = base:ToObjectSpace(CFrame.fromMatrix((a + cc) / 2, -right, up, -back))
	w1.Transparency = transparency
	w2.Transparency = transparency
end

local function drawFan(rec: Record, fan: { any }, eye: Vector3, floorY: number)
	local c = cfg()
	local base = rec.root.CFrame
	local y = floorY + c.FloorLift
	local origin = Vector3.new(eye.X, y, eye.Z)
	local slices = #rec.wedges // 4
	for i = 1, slices do
		local a, b = fan[i], fan[i + 1]
		local index = 4 * (i - 1) + 1
		if a == nil or b == nil then
			for k = index, index + 3 do
				rec.wedges[k].Transparency = 1
			end
			continue
		end
		local ia, oa = origin + a.dir * a.near, origin + a.dir * a.far
		local ib, ob = origin + b.dir * b.near, origin + b.dir * b.far
		triangle(ia, oa, ob, rec, index, base, c.FloorThickness, c.FloorTransparency)
		triangle(ia, ob, ib, rec, index + 2, base, c.FloorThickness, c.FloorTransparency)
	end
end

-- Place les WedgeParts sur le HumanoidRootPart du vigile (à chaque image).
local function place(rec: Record)
	local base = rec.root.CFrame
	for i, offset in rec.locals do
		rec.frames[i] = base * offset
	end
	if bulk then
		(Workspace :: any):BulkMoveTo(rec.wedges, rec.frames, Enum.BulkMoveMode.FireCFrameChanged)
	else
		for i, wedge in rec.wedges do
			wedge.CFrame = rec.frames[i]
		end
	end
end

local function paint(rec: Record, color: Color3)
	if rec.color == color then
		return
	end
	rec.color = color
	local sequence = ColorSequence.new(color)
	rec.glow.Color = sequence
	rec.core.Color = sequence
	for _, wedge in rec.wedges do
		wedge.Color = color
	end
end

local function update(rec: Record, lamp: Light?, now: number, range: number)
	local c = cfg()
	local root = rec.root
	local eye = GuardLightCone.Origin(root)
	local look = root.CFrame.LookVector
	-- Cantin 06/12 (Features.GuardConeMatch) : le dessin ne ment plus (genou dans la tache, faisceau dans la zone éclairée).
	local match = GuardLightCone.Match() == true
	-- (b) Tache au sol : recalculée si le vigile a bougé ou tourné, sinon au plus tard REFAN_AFTER s après.
	local threeD = GuardLightCone.ThreeD()
	local lastEye, lastLook = rec.lastEye, rec.lastLook
	local moved = lastEye == nil
		or lastLook == nil
		or (eye - lastEye).Magnitude > 0.05
		or look:Dot(lastLook) < 0.9995
		or rec.lastThreeD ~= threeD
		or rec.lastMatch ~= match
		or rec.lastRange ~= range
		or now - rec.fanAt >= REFAN_AFTER
	if moved then
		rec.lastEye, rec.lastLook, rec.lastThreeD, rec.lastMatch, rec.lastRange, rec.fanAt = eye, look, threeD, match, range, now
		local floorY = floorOf(rec.model, root)
		-- Cantin 07/12 (Features.GuardStateReadable) : bord des meubles cherché entre deux rayons (Exact ; nil coupé : la tache d'avant).
		local fan = GuardLightCone.Fan(eye, look, floorY, viewerHeights(), threeD, c.Rays, cast, GuardLightCone.Exact(), range)
		drawFan(rec, fan, eye, floorY)
		rec.fan = fan
		rec.fanFrame = root.CFrame
		rec.fanOrigin = Vector3.new(eye.X, floorY + c.FloorLift, eye.Z)
	end
	-- (a) Faisceau : de la lentille à Range studs devant (repère du HumanoidRootPart : avant = −Z), large au bout comme
	-- le cône. GuardConeMatch : ses coins restent à Range studs de la lentille (avant : Range ÷ cos ConeAngle), il
	-- s'arrête au premier meuble sur son axe et se resserre entre les rayons (Shared/GuardLightCone.Beam, d'après la tache).
	local length, width = GuardLightCone.Beam(if match then rec.fan else nil, match, range)
	local lens = root.CFrame:PointToObjectSpace(eye)
	local startAt = CFrame.new(lens)
	local finishAt = CFrame.new(lens + Vector3.new(0, 0, -(if match then length else range)))
	if rec.start.CFrame ~= startAt then
		rec.start.CFrame = startAt
	end
	if rec.finish.CFrame ~= finishAt then
		rec.finish.CFrame = finishAt
	end
	rec.glow.Width0 = c.LensWidth
	rec.glow.Width1 = width
	rec.core.Width0 = c.LensWidth * c.CoreWidth
	rec.core.Width1 = width * c.CoreWidth
	paint(rec, colorFor(rec.model, lamp))
	show(rec)
	place(rec)
end

local function step(dt: number)
	local on = GuardLightCone.On()
	if not on then
		if folder ~= nil or next(records) ~= nil then
			clearAll()
		end
		accumulated = 0
		return
	end
	-- Chaque image : les taches visibles suivent leur vigile.
	for _, rec in records do
		if rec.shown and rec.root.Parent ~= nil then
			place(rec)
		end
	end
	local c = cfg()
	accumulated += dt
	if accumulated < 1 / math.max(c.UpdateRate, 1) then
		return
	end
	accumulated = 0
	refreshFilter()
	local camera = Workspace.CurrentCamera
	local now = os.clock()
	local seen: { [Model]: boolean } = {}
	for _, tagged in CollectionService:GetTagged(WitnessGauge.GuardTag) do
		if not tagged:IsA("Model") or not tagged:IsDescendantOf(Workspace) then
			continue
		end
		local model = tagged :: Model
		local found = model:FindFirstChild("HumanoidRootPart")
		if found == nil or not found:IsA("BasePart") then
			continue
		end
		local root = found :: BasePart
		seen[model] = true
		local rec: Record? = records[model]
		-- Racine changée, ou nombre de tranches changé (Features.GuardStateReadable allumé ou coupé en route) : refait.
		if rec and (rec.root ~= root or #rec.wedges ~= wedgeCount()) then
			destroyRecord(rec)
			records[model] = nil
			rec = nil
		end
		local lamp = lampOf(model, root)
		local near = camera ~= nil and (camera.CFrame.Position - root.Position).Magnitude <= c.MaxCameraDistance
		local range = GuardLightCone.RangeOf(model) -- L-941 : portée de sa zone (sans attribut : Alert.Range)
		local wanted = lamp ~= nil and (lamp :: any).Enabled == true and model:GetAttribute(PATROL_ATTRIBUTE) == true and near and range > 0
		if not wanted then
			if rec then
				hide(rec)
			end
			continue
		end
		update(rec or create(model, root), lamp, now, range)
	end
	for model, rec in records do
		if not seen[model] then
			destroyRecord(rec)
			records[model] = nil
		end
	end
end

function GuardLightConeController.Start()
	RunService.RenderStepped:Connect(step)
end

-- Cantin 06/12 (relevé [GuardNoticeClient], GuardNoticeCourseController) : `position` est-elle dans la tache au sol
-- dessinée pour ce vigile, là où elle est en ce moment (mêmes triangles que le dessin, qui suit le HumanoidRootPart
-- entre deux calculs) ? nil : rien n'est dessiné pour ce vigile.
function GuardLightConeController._Contains(model: Model, position: Vector3): boolean?
	local rec = records[model]
	if rec == nil or not rec.shown then
		return nil
	end
	local fan, frame, origin = rec.fan, rec.fanFrame, rec.fanOrigin
	if fan == nil or frame == nil or origin == nil or rec.root.Parent == nil then
		return nil
	end
	local atCompute = frame:PointToWorldSpace(rec.root.CFrame:PointToObjectSpace(position))
	return GuardLightCone.InFan(fan, origin, atCompute) == true
end

-- Les vigiles dont ce client dessine le cône en ce moment (relevé [GuardNoticeClient]).
function GuardLightConeController._Shown(): { Model }
	local list: { Model } = {}
	for model, rec in records do
		if rec.shown then
			table.insert(list, model)
		end
	end
	return list
end

-- Bancs : ce que ce client a posé ({ [vigile] = record }) et le dossier des taches.
function GuardLightConeController._State(): ({ [Model]: any }, Folder?)
	return records, folder
end

return GuardLightConeController
