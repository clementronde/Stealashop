--!strict
-- ObjectAuraController (client, L-1054 ; Features.ObjectAuras) : l'aura de Clément autour d'un objet exposé, aujourd'hui le grimoire
-- (pierres runiques et pages en orbite, œil qui s'allume) et le Graal (feu dans la coupe). Réglages : Config/ObjectAuras.
--   Objets suivis : exposés (tag DisplayItem) et leur copie du socle du plus rare (RarestItem), jamais portés ni en main.
--   La copie du modèle FX_AuraObjet_<ItemId> vit dans Workspace/ObjectAuras, hors du modèle de l'objet : ses pièces ne changent ni sa
--   taille ni son tour. Elle suit la pièce RarityHalo, qui a la boîte de l'objet, son flottement et ses sauts (ItemIdleController),
--   sans son tour à l'encaissement.
--   Les plus proches de la caméra d'abord (MaxAuras, MaxLights). Avec une mutation d'effet : ni Braises, ni lumière.
--   VISUAL EFFECTS sur OFF ou ULTRA PERFORMANCE : aucune aura.
-- Modèle pas livré : rien. Rien n'est envoyé au serveur.
--
-- API (bancs) :
--   ObjectAuraController.EyeAt(t) -> number                      éclat de l'œil, 0 à 1
--   ObjectAuraController.OrbitAt(t, place, size, scale, page) -> CFrame   place d'une pièce, depuis le bas de l'objet
--   ObjectAuraController.GetState() -> { [Model]: string }       « Near », « Lit » (avec lumière) ou « Far »

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local ObjectAuras = require(Config:WaitForChild("ObjectAuras"))
local Settings = require(Config:WaitForChild("Settings"))
local RarityHalo = require(Shared:WaitForChild("RarityHalo"))

local TAGS = { "DisplayItem", "RarestItem" } -- DisplayService ; VfxController (Config/Vfx.Rarest.CopyTag)
local ITEM_ATTRIBUTE = "ItemId"
local MUTATION_ATTRIBUTE = "MutationEffect"
local ORBIT, EYE, FIRE = ObjectAuras.Orbit, ObjectAuras.Eye, ObjectAuras.Fire
local EMBERS = "Braises"
local BURST = "Gerbe"
local TURN = 2 * math.pi

type Orbiter = { index: number, place: number, page: boolean, import: CFrame }
type Rider = { index: number, on: number, offset: CFrame } -- signe : suit la pièce `on`
type Aura = {
	copy: Model,
	halo: BasePart,
	size: Vector3,
	scale: number,
	lift: CFrame, -- du centre du halo au bas de l'objet
	parts: { BasePart },
	rests: { CFrame }, -- depuis le bas de l'objet
	orbiters: { Orbiter },
	riders: { Rider },
	eyes: { BasePart },
	bursts: { ParticleEmitter },
	emitters: { [ParticleEmitter]: number }, -- débit de Clément
	eyeLight: PointLight?,
	eyeColor: Color3,
	fireLight: PointLight?,
	firePoint: Attachment?,
	fireRest: Vector3,
	mutated: boolean,
	start: number,
	frozen: number?, -- au loin : l'instant où les pièces se sont figées
	near: boolean,
	lit: boolean,
	last: CFrame?,
}

local ObjectAuraController = {}

local tracked: { [Model]: boolean } = {}
local auras: { [Model]: Aura } = {}
local folder: Folder? = nil

function ObjectAuraController.EyeAt(t: number): number
	local q = t % EYE.Period
	if q < EYE.Rise then
		return q / EYE.Rise
	elseif q < EYE.Hold then
		return 1
	elseif q < EYE.Fade then
		return 1 - (q - EYE.Hold) / (EYE.Fade - EYE.Hold)
	end
	return 0
end

local function yawAt(angle: number): number
	return -ORBIT.Yaw * math.sin(angle)
end

function ObjectAuraController.OrbitAt(t: number, place: number, size: Vector3, scale: number, page: boolean): CFrame
	local i = place + 1
	local a = t * TURN / ORBIT.Period + place * TURN / 4
	local at = Vector3.new(
		math.sin(a) * (size.X / 2 + ORBIT.Side * scale),
		size.Y * (ORBIT.Middle - ORBIT.Tilt * math.cos(a)) + ORBIT.Bob * scale * math.sin(t * 2.2 + i * 1.9),
		-math.cos(a) * (size.Z / 2 + ORBIT.Front * scale)
	)
	local lean = if page
		then CFrame.Angles(math.rad(-16 + 10 * math.sin(t * 1.7 + i)), 0, math.rad(22 * math.sin(t * 1.3 + i)))
		else CFrame.Angles(0, 0, math.rad(12 * math.sin(t * 1.1 + i)))
	return CFrame.new(at) * CFrame.Angles(0, yawAt(a) + math.rad(12 * math.sin(t * 0.9 + i * 2)), 0) * lean
end

local function pointLight(copy: Model, name: string): (Attachment?, PointLight?)
	local point = copy:FindFirstChild(name, true)
	if point == nil or not point:IsA("Attachment") then
		return nil, nil
	end
	return point, point:FindFirstChildOfClass("PointLight")
end

local function build(model: Model): Aura?
	local template = ObjectAuras.Template(model:GetAttribute(ITEM_ATTRIBUTE))
	local halo = model:FindFirstChild(RarityHalo.DisplayPart)
	local reference = if template then template:GetAttribute(ObjectAuras.HeightAttribute) else nil
	if template == nil or halo == nil or not halo:IsA("BasePart") or type(reference) ~= "number" or reference <= 0 then
		return nil
	end
	local height = halo.Size.Y - 2 * RarityHalo.DisplayMargin
	if height <= 0 then
		return nil
	end
	local scale = height / reference
	local copy = template:Clone()
	copy:ScaleTo(copy:GetScale() * scale)
	local pivot = copy:GetPivot()
	local aura: Aura = {
		copy = copy,
		halo = halo,
		size = (copy.PrimaryPart :: BasePart).Size,
		scale = scale,
		lift = CFrame.new(0, -height / 2, 0),
		parts = {},
		rests = {},
		orbiters = {},
		riders = {},
		eyes = {},
		bursts = {},
		emitters = {},
		eyeLight = nil,
		eyeColor = Color3.new(1, 1, 1),
		fireLight = nil,
		firePoint = nil,
		fireRest = Vector3.zero,
		mutated = model:GetAttribute(MUTATION_ATTRIBUTE) ~= nil,
		start = os.clock(),
		frozen = nil,
		near = true,
		lit = false,
		last = nil,
	}
	local byName: { [string]: number } = {}
	for _, inst in copy:GetDescendants() do
		if inst:IsA("BasePart") then
			table.insert(aura.parts, inst)
			local rest: CFrame = pivot:ToObjectSpace(inst.CFrame)
			table.insert(aura.rests, rest)
			local index = #aura.parts
			byName[inst.Name] = index
			local place = inst:GetAttribute(ObjectAuras.OrbitAttribute)
			if type(place) == "number" then
				-- Demi-tour de l'import gardé ; le petit pivot de sa place de repos est retiré (OrbitAt l'écrit).
				local import = CFrame.Angles(0, yawAt(place * TURN / 4), 0):Inverse() * aura.rests[index].Rotation
				table.insert(aura.orbiters, { index = index, place = place, page = string.sub(inst.Name, 1, 4) == "Page", import = import })
			elseif string.sub(inst.Name, 1, 5) == "Oeil_" then
				table.insert(aura.eyes, inst)
			end
		elseif inst:IsA("ParticleEmitter") then
			aura.emitters[inst] = inst.Rate
			if inst.Name == BURST then
				table.insert(aura.bursts, inst)
			elseif inst.Name == EMBERS and aura.mutated then
				inst.Enabled = false
			end
		end
	end
	for name, index in byName do
		local stone = string.match(name, "^Signe(%d+)")
		local on = if stone then byName["Pierre" .. stone] else nil
		if on then
			table.insert(aura.riders, { index = index, on = on, offset = aura.rests[on]:ToObjectSpace(aura.rests[index]) })
		end
	end
	local _, eyeLight = pointLight(copy, "LumiereOeil")
	aura.eyeLight = eyeLight
	if eyeLight then
		aura.eyeColor = eyeLight.Color
		eyeLight.Enabled = false
	end
	aura.firePoint, aura.fireLight = pointLight(copy, "LumiereFeu")
	if aura.firePoint then
		aura.fireRest = aura.firePoint.Position
	end
	if aura.fireLight then
		aura.fireLight.Enabled = false
	end
	return aura
end

type Ranked = { model: Model, distance: number, rank: number }

local function animateEye(aura: Aura, t: number)
	if #aura.eyes == 0 then
		return
	end
	local glow = if aura.near then ObjectAuraController.EyeAt(t) else 0
	for _, piece in aura.eyes do
		if piece.Transparency ~= 1 - glow then
			piece.Transparency = 1 - glow
		end
	end
	local burst = aura.near and t % EYE.Period < EYE.Rise
	for _, emitter in aura.bursts do
		if emitter.Enabled ~= burst then
			emitter.Enabled = burst
		end
	end
	local light = aura.eyeLight
	if light and aura.lit then
		light.Brightness = EYE.Brightness + EYE.Flash * glow
		light.Color = aura.eyeColor:Lerp(EYE.Color, glow)
	end
end

local function animateFire(aura: Aura, t: number)
	local light, point = aura.fireLight, aura.firePoint
	if light == nil or point == nil or not aura.lit then
		return
	end
	-- La lumière vacille et se déplace : les reflets courent sur l'or (démo de Clément).
	local slow, fast, drift = math.noise(t * 7, 0.3), math.noise(t * 17, 4.1), math.noise(t * 4, 9.7)
	light.Brightness = FIRE.Brightness + FIRE.Slow * slow + FIRE.Fast * fast
	point.Position = aura.fireRest + Vector3.new(drift * 0.7, slow * 0.25, fast * 0.4) * aura.scale
end

local function animate(aura: Aura, now: number)
	local base = aura.halo.CFrame * aura.lift
	local frozen = aura.frozen
	local t = (frozen or now) - aura.start
	if (frozen ~= nil or #aura.orbiters == 0) and aura.last == base then
		-- rien n'a bougé
	else
		aura.last = base
		local targets: { CFrame } = {}
		for index, rest in aura.rests do
			targets[index] = base * rest
		end
		for _, piece in aura.orbiters do
			targets[piece.index] = base * ObjectAuraController.OrbitAt(t, piece.place, aura.size, aura.scale, piece.page) * piece.import
		end
		for _, rider in aura.riders do
			targets[rider.index] = targets[rider.on] * rider.offset
		end
		Workspace:BulkMoveTo(aura.parts, targets, Enum.BulkMoveMode.FireCFrameChanged)
	end
	animateEye(aura, t)
	animateFire(aura, t)
end

local function remove(model: Model)
	local aura = auras[model]
	if aura then
		auras[model] = nil
		aura.copy:Destroy()
	end
end

local function setNear(aura: Aura, near: boolean)
	if aura.near == near then
		return
	end
	aura.near = near
	local now = os.clock()
	if near then
		aura.start += now - (aura.frozen or now) -- le mouvement reprend où il s'était figé
		aura.frozen = nil
	else
		aura.frozen = now
	end
	for emitter, rate in aura.emitters do
		emitter.Rate = if near then rate else rate * ObjectAuras.FarRate
	end
end

local function setLit(aura: Aura, lit: boolean)
	if aura.lit == lit then
		return
	end
	aura.lit = lit
	if aura.eyeLight then
		aura.eyeLight.Enabled = lit
	end
	if aura.fireLight then
		aura.fireLight.Enabled = lit
	end
end

-- Les MaxAuras objets les plus proches, à moins de Far ; lumière aux MaxLights premiers qui sont à moins de Near, sans mutation.
local function review()
	local camera = Workspace.CurrentCamera
	local allowed = camera ~= nil and ObjectAuras.On() and not Settings.VfxReduced(Players.LocalPlayer)
	local ranked: { Ranked } = {}
	for model in tracked do
		local halo = if allowed then model:FindFirstChild(RarityHalo.DisplayPart) else nil
		local shown = auras[model] ~= nil
		if halo and halo:IsA("BasePart") and model:IsDescendantOf(Workspace) then
			local distance = (halo.Position - camera.CFrame.Position).Magnitude
			if distance < ObjectAuras.Far + (if shown then ObjectAuras.Margin else 0) then
				table.insert(ranked, { model = model, distance = distance, rank = distance - (if shown then ObjectAuras.Margin else 0) })
				continue
			end
		end
		remove(model)
	end
	table.sort(ranked, function(a: Ranked, b: Ranked): boolean
		return a.rank < b.rank
	end)
	local lights = 0
	for index, entry in ranked do
		if index > ObjectAuras.MaxAuras then
			remove(entry.model)
			continue
		end
		local known: Aura? = auras[entry.model]
		if known and known.halo.Parent ~= entry.model then
			remove(entry.model)
			known = nil
		end
		local made: Aura? = known or build(entry.model)
		if made == nil then
			continue
		end
		local aura: Aura = made
		setNear(aura, entry.distance < ObjectAuras.Near + (if known and aura.near then ObjectAuras.Margin else 0))
		if known == nil then
			auras[entry.model] = aura
			animate(aura, os.clock())
			aura.copy.Parent = folder
		end
		local lit = aura.near and not aura.mutated and lights < ObjectAuras.MaxLights
		if lit then
			lights += 1
		end
		setLit(aura, lit)
	end
end

local function track(inst: Instance)
	if inst:IsA("Model") and ObjectAuras.Template(inst:GetAttribute(ITEM_ATTRIBUTE)) ~= nil then
		tracked[inst] = true
	end
end

local function untrack(inst: Instance)
	tracked[inst :: Model] = nil
	remove(inst :: Model)
end

function ObjectAuraController.GetState(): { [Model]: string }
	local state: { [Model]: string } = {}
	for model, aura in auras do
		state[model] = if aura.lit then "Lit" elseif aura.near then "Near" else "Far"
	end
	return state
end

function ObjectAuraController.Start()
	local made = Instance.new("Folder")
	made.Name = "ObjectAuras"
	made.Parent = Workspace
	folder = made
	for _, tag in TAGS do
		CollectionService:GetInstanceAddedSignal(tag):Connect(track)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(untrack)
		for _, model in CollectionService:GetTagged(tag) do
			track(model)
		end
	end
	-- Après ItemIdleController (Heartbeat), qui déplace l'objet et son halo.
	RunService.PreRender:Connect(function()
		local now = os.clock()
		for _, aura in auras do
			animate(aura, now)
		end
	end)
	while true do
		review()
		task.wait(ObjectAuras.Interval)
	end
end

return ObjectAuraController
