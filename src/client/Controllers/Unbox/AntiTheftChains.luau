--!strict
-- Chaînes et cadenas de l'antivol (vague 34, L-127 point 4 de Clément), module d'aide d'UnboxController
-- (client, visuel seulement) : sur un objet sous antivol posé au sol (Model FloorItem), deux boucles de
-- chaîne croisées en X sur la face avant (−Z) qui font le tour de l'objet par les côtés et la face arrière,
-- et le cadenas qui pend au croisement. Reprise de la fonction wrap(item) de Clément
-- (tools/clement/antitheft_proto.luau) avec son kit ReplicatedStorage/Assets/FX/FX_AntiTheft :
--   Link (un maillon : normale = X local, grand axe = Z local, à l'échelle 1), Padlock (Model, pivot en
--   haut de l'anse, face avant vers −Z), attributs FitSize, LinkPitch, LinkWidth, WrapAngle.
-- Chaque boucle est un rectangle arrondi collé à la boîte de l'objet, dans un plan qui contient l'axe Z,
-- tourné de ±WrapAngle × l'angle de la diagonale de la face avant ; maillons alternés (à plat, puis de
-- chant), taille et pas × k = √(largeur × hauteur) / FitSize × 1,1. Tout est ancré, sans collision ni
-- requête ni contact, rangé dans un Model AntiTheftChains sous l'objet. Posé une seule fois (jamais
-- refait à chaque image) ; seule l'animation de fin tourne image par image, et seulement pendant 0,37 s.
-- Boîte de l'objet : les pièces visibles (Transparency < 1) dans le repère de son pivot, sans le halo de
-- rareté ni les pièces invisibles (Root) ; aucune pièce visible : Model:GetBoundingBox.
--
-- API :
--   AntiTheftChains.Kit() -> Model?            FX_AntiTheft (Link, Padlock) s'il est livré, sinon nil
--   AntiTheftChains.Wrap(item, kit) -> Model?  pose les chaînes sur `item` (nil : kit incomplet, objet vide)
--   AntiTheftChains.Release(chains)            « UNLOCKED! » : le cadenas saute de 0,3 × k en 0,12 s, puis
--                                              tout passe en transparence 1 en 0,25 s et est détruit
--   AntiTheftChains.Step(dt)                   avance les animations de fin (à chaque image)
--   AntiTheftChains.IsReleasing(chains) -> boolean
--
-- L-546 (Clément, 28/11 : « Antivol c'est top » ; Features.AntiTheftTag / AntiTheftTagDev) : allumé et FX_AntiTheft/Tag
-- (Model) livré, Wrap pose ce badge de magasin à la place des chaînes, dans le même Model AntiTheftChains (règle de pose
-- du chef 3D, tools/clement/antivol_tag_proto.luau ; attributs lus sur le Tag) :
--   - d = clamp(FitShare × min(largeur, hauteur), MinDiameter, MaxDiameter) de la boîte visible, échelle d / Diameter ;
--   - point (OffsetX × L/2, OffsetY × H/2) de la face avant, borné pour que le badge ne dépasse pas du bord ;
--   - rayon vers +Z sur les pièces visibles de l'objet (ce point, puis (0, y), puis le centre) pour coller le dos du
--     badge à l'objet ; aucun contact : la face avant de la boîte ;
--   - rotation autour de Z de ±Tilt degrés, signe tiré de l'ItemUid (toujours le même pour un objet).
-- Step fait clignoter Light (et Light/Glow) de tous les badges posés, d'après UnlockAt : BlinkPeriod, BlinkFastPeriod
-- les 3 dernières secondes, allumé en continu la dernière. Release : 0,65 s (écrasement, « bip » et éclat sur
-- Body/FxPoint : ses Sound et ParticleEmitter s'il y en a, saut avec demi-tour, fondu), puis destruction.
-- Coupé, ou Tag absent : les chaînes et le cadenas, exactement comme avant.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local Features = require(Config:WaitForChild("Features"))
local ProductIds = require(Config:WaitForChild("ProductIds"))

local CHAINS_NAME = "AntiTheftChains"
local KIT_PATH = { "Assets", "FX", "FX_AntiTheft" }
-- L-127 (Clément) : fin de l'antivol.
local JUMP_HEIGHT = 0.3 -- × k
local JUMP_TIME = 0.12
local FADE_TIME = 0.25
-- Reprises de wrap(item) (Clément) : marge d'un demi-maillon, écart de la 2e boucle, rayon des coins,
-- au moins 8 maillons par boucle, k × 1,1, cadenas à 0,6 largeur de maillon devant la face avant.
local K_FACTOR = 1.1
local CORNER_SHARE = 0.35
local MIN_LINKS = 8
local PADLOCK_GAP = 0.6
-- L-546 : badge Tag. Valeurs V0 du chef 3D (attributs du Tag), reprises si un attribut manque.
local TAG_NAME = "Tag"
local TAG_DEFAULTS = {
	Diameter = 2,
	FitShare = 0.42,
	MinDiameter = 1.6,
	MaxDiameter = 3.2,
	OffsetX = 0.3,
	OffsetY = 0.25,
	Tilt = 14,
	BlinkPeriod = 1,
	BlinkFastPeriod = 0.33,
}
local BLINK_FAST_FROM = 3 -- s restantes : clignotement rapide
local BLINK_STEADY_FROM = 1 -- s restantes : allumé en continu
local LIGHT_OFF_TRANSPARENCY = 0.75 -- V0 : Light éteinte (Glow coupée)
-- Fin du badge (0,65 s) : écrasement, saut avec demi-tour, fondu.
local TAG_SQUASH_TIME = 0.08
local TAG_SQUASH = 0.85 -- échelle au plus fort de l'écrasement
local TAG_JUMP_TIME = 0.25
local TAG_JUMP_HEIGHT = 0.5 -- × diamètre du badge
local TAG_FADE_TIME = 0.32
local FX_EMIT_DEFAULT = 8 -- particules de l'éclat (attribut EmitCount d'un ParticleEmitter de FxPoint)

type Releasing = {
	chains: Model,
	padlock: Model?,
	padlockFrom: CFrame?,
	lift: number,
	parts: { [BasePart]: number }, -- transparence de départ
	elapsed: number,
}

local AntiTheftChains = {}

-- L-546 : un badge posé (Model AntiTheftChains → son Tag).
type TagView = {
	item: Model,
	tag: Model,
	scale: number, -- échelle de la pose (d / Diameter)
	diameter: number, -- d (studs)
	light: BasePart?,
	lightTransparency: number, -- transparence de Light allumée (celle du modèle)
	glow: Light?,
	glowEnabled: boolean,
	period: number,
	fastPeriod: number,
	lit: boolean,
}

type TagReleasing = {
	view: TagView,
	from: CFrame,
	parts: { [BasePart]: number }, -- transparence de départ
	elapsed: number,
	popped: boolean, -- « bip » et éclat joués
}

local releasing: { [Model]: Releasing } = {}
local scales: { [Model]: number } = {} -- k de chaque pose
local tags: { [Model]: TagView } = {} -- L-546 : badges posés, pour le clignotement
local tagReleasing: { [Model]: TagReleasing } = {}

local function tagEnabled(): boolean
	return Features.AntiTheftTag == true or (Features.AntiTheftTagDev == true and ProductIds.IsDev == true)
end

-- Audit copie conforme 15/12 : rayon de pose du badge qui touche les pièces de l'objet (lu à chaque pose).
local function protoWorldOn(): boolean
	return Features.ProtoFidelityWorld == true
		or (Features.ProtoFidelityWorldDev == true and ProductIds.IsDev == true)
end

-- L-546 : le badge du kit, si l'interrupteur est allumé et qu'il est livré (Model), sinon nil (les chaînes).
local function tagTemplate(kit: Instance): Model?
	if not tagEnabled() then
		return nil
	end
	local found = kit:FindFirstChild(TAG_NAME)
	return if found and found:IsA("Model") then found :: Model else nil
end

function AntiTheftChains.Kit(): Model?
	local current: Instance? = ReplicatedStorage
	for _, name in KIT_PATH do
		current = if current then current:FindFirstChild(name) else nil
	end
	if current == nil or not current:IsA("Model") then
		return nil
	end
	if tagTemplate(current) then
		return current :: Model
	end
	local link = current:FindFirstChild("Link")
	local padlock = current:FindFirstChild("Padlock")
	if link == nil or not link:IsA("BasePart") or padlock == nil or not padlock:IsA("Model") then
		return nil
	end
	return current :: Model
end

local function numberAttribute(kit: Instance, name: string, default: number): number
	local value = kit:GetAttribute(name)
	return if type(value) == "number" and value == value and value > 0 then value else default
end

-- Boîte des pièces visibles de `item` dans le repère de son pivot (centre, taille).
local function visibleBox(item: Model): (CFrame, Vector3, { BasePart })
	local frame = item:GetPivot()
	local visible: { BasePart } = {} -- L-546 : pièces visibles (rayon de pose du badge)
	local minX: number, minY: number, minZ: number = math.huge, math.huge, math.huge
	local maxX: number, maxY: number, maxZ: number = -math.huge, -math.huge, -math.huge
	local any = false
	for _, inst in item:GetDescendants() do
		if inst:IsA("BasePart") then
			local part = inst :: BasePart
			if part.Transparency >= 1 then
				continue
			end
			any = true
			table.insert(visible, part)
			local half = part.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local world = part.CFrame:PointToWorldSpace(Vector3.new(sx * half.X, sy * half.Y, sz * half.Z))
						local p = frame:PointToObjectSpace(world)
						minX, minY, minZ = math.min(minX, p.X), math.min(minY, p.Y), math.min(minZ, p.Z)
						maxX, maxY, maxZ = math.max(maxX, p.X), math.max(maxY, p.Y), math.max(maxZ, p.Z)
					end
				end
			end
		end
	end
	if not any then
		local boxFrame, boxSize = item:GetBoundingBox()
		return boxFrame, boxSize, visible
	end
	local x0: number, y0: number, z0: number = minX :: number, minY :: number, minZ :: number
	local x1: number, y1: number, z1: number = maxX :: number, maxY :: number, maxZ :: number
	local center = Vector3.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	return frame * CFrame.new(center), Vector3.new(x1 - x0, y1 - y0, z1 - z0), visible
end

-- Point d'un rectangle arrondi (demi-côtés a, b, rayon r) à l'abscisse curviligne s, en partant du milieu
-- du côté avant (0, −b) vers +x : position (px, py), tangente (tx, ty), normale sortante (ox, oy).
local function roundedRect(a: number, b: number, r: number, s: number): (number, number, number, number, number, number)
	local sx, sy = a - r, b - r
	local quarter = math.pi * r / 2
	-- { longueur, genre, x0 ou centre x, y0 ou centre y, dx ou angle de départ, dy, ox, oy }
	local segments: { { number } } = {
		{ sx, 0, 0, -b, 1, 0, 0, -1 },
		{ quarter, 1, sx, -sy, -math.pi / 2 },
		{ 2 * sy, 0, a, -sy, 0, 1, 1, 0 },
		{ quarter, 1, sx, sy, 0 },
		{ 2 * sx, 0, sx, b, -1, 0, 0, 1 },
		{ quarter, 1, -sx, sy, math.pi / 2 },
		{ 2 * sy, 0, -a, sy, 0, -1, -1, 0 },
		{ quarter, 1, -sx, -sy, math.pi },
		{ sx, 0, -sx, -b, 1, 0, 0, -1 },
	}
	for index, seg in segments do
		if s <= seg[1] or index == #segments then
			if seg[2] == 0 then
				return seg[3] + seg[5] * s, seg[4] + seg[6] * s, seg[5], seg[6], seg[7], seg[8]
			end
			local angle = seg[5] + s / r
			local ox, oy = math.cos(angle), math.sin(angle)
			return seg[3] + ox * r, seg[4] + oy * r, -oy, ox, ox, oy
		end
		s -= seg[1]
	end
	return 0, -b, 1, 0, 0, -1
end

local function quiet(part: BasePart)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
end

-- L-546 : attribut numérique fini du Tag (négatif permis : OffsetX, OffsetY, Tilt), sinon la valeur V0.
local function tagNumber(tag: Instance, name: string): number
	local value = tag:GetAttribute(name)
	if type(value) == "number" and value == value and math.abs(value) < math.huge then
		return value
	end
	return TAG_DEFAULTS[name]
end

local function tagPositive(tag: Instance, name: string): number
	local value = tagNumber(tag, name)
	return if value > 0 then value else TAG_DEFAULTS[name]
end

-- Signe de la rotation tiré de l'ItemUid (à défaut le nom) : le même à chaque pose d'un même objet.
local function tiltSign(item: Model): number
	local uid = item:GetAttribute("ItemUid")
	local text = if uid ~= nil then tostring(uid) else item.Name
	local sum = 0
	for i = 1, #text do
		sum += string.byte(text, i)
	end
	return if sum % 2 == 0 then 1 else -1
end

local function wrapTag(item: Model, template: Model): Model?
	local old = item:FindFirstChild(CHAINS_NAME)
	if old then
		old:Destroy() -- jamais deux poses
	end
	local cf, size, visible = visibleBox(item)
	if size.X <= 0 or size.Y <= 0 then
		return nil
	end
	local minD = tagPositive(template, "MinDiameter")
	local maxD = math.max(minD, tagPositive(template, "MaxDiameter"))
	local d = math.clamp(tagPositive(template, "FitShare") * math.min(size.X, size.Y), minD, maxD)
	local scale = d / tagPositive(template, "Diameter")
	local hx, hy, hz = size.X / 2, size.Y / 2, size.Z / 2
	-- point visé sur la face avant, sans dépasser du bord (face plus étroite que le badge : centré sur cet axe)
	local roomX, roomY = math.max(0, hx - d / 2), math.max(0, hy - d / 2)
	local x = math.clamp(tagNumber(template, "OffsetX") * hx, -roomX, roomX)
	local y = math.clamp(tagNumber(template, "OffsetY") * hy, -roomY, roomY)
	local z = -hz -- repli : la face avant de la boîte
	if #visible > 0 then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		local filter: { Instance } = {}
		for _, part in visible do
			table.insert(filter, part)
		end
		params.FilterDescendantsInstances = filter
		-- Audit copie conforme 15/12 (Features.ProtoFidelityWorld / …Dev) : les pièces d'un objet posé sont en
		-- CanQuery = false (UnboxService, serveur) et aucun rayon ne les touche, même en Include ; comme le prototype
		-- (antivol_tag_proto.luau:188), elles passent en CanQuery = true, en local et le temps de ces rayons seulement
		-- (aucune attente entre les deux : aucun autre système ne le voit), puis reprennent leur valeur.
		local queried: { BasePart } = {}
		if protoWorldOn() then
			for _, part in visible do
				if not part.CanQuery then
					part.CanQuery = true
					table.insert(queried, part)
				end
			end
		end
		local tries: { { number } } = { { x, y }, { 0, y }, { 0, 0 } }
		for _, try in tries do
			local from = cf:PointToWorldSpace(Vector3.new(try[1], try[2], -hz - 1))
			local to = cf:PointToWorldSpace(Vector3.new(try[1], try[2], hz + 1))
			local ok, hit = pcall(function(): RaycastResult?
				return Workspace:Raycast(from, to - from, params)
			end)
			if ok and hit then
				x, y = try[1], try[2]
				z = cf:PointToObjectSpace(hit.Position).Z
				break
			end
		end
		for _, part in queried do
			part.CanQuery = false
		end
	end
	local tag = template:Clone()
	tag:ScaleTo(scale)
	tag:PivotTo(cf * CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.rad(tiltSign(item) * tagNumber(template, "Tilt"))))
	for _, inst in tag:GetDescendants() do
		if inst:IsA("BasePart") then
			quiet(inst :: BasePart)
		end
	end
	local model = Instance.new("Model")
	model.Name = CHAINS_NAME
	tag.Parent = model
	model.Parent = item
	local lightFound = tag:FindFirstChild("Light")
	local light: BasePart? = if lightFound and lightFound:IsA("BasePart") then lightFound :: BasePart else nil
	local glowFound = if light then light:FindFirstChild("Glow") else nil
	local glow: Light? = if glowFound and glowFound:IsA("Light") then glowFound :: Light else nil
	tags[model] = {
		item = item,
		tag = tag,
		scale = scale,
		diameter = d,
		light = light,
		lightTransparency = if light then light.Transparency else 0,
		glow = glow,
		glowEnabled = if glow then glow.Enabled else false,
		period = tagPositive(template, "BlinkPeriod"),
		fastPeriod = tagPositive(template, "BlinkFastPeriod"),
		lit = true,
	}
	return model
end

function AntiTheftChains.Wrap(item: Model, kit: Model): Model?
	local template = tagTemplate(kit)
	if template then
		return wrapTag(item, template) -- L-546
	end
	local linkFound = kit:FindFirstChild("Link")
	local padlockFound = kit:FindFirstChild("Padlock")
	if linkFound == nil or not linkFound:IsA("BasePart") or padlockFound == nil or not padlockFound:IsA("Model") then
		return nil
	end
	local linkTemplate = linkFound :: BasePart
	local padlockTemplate = padlockFound :: Model
	local old = item:FindFirstChild(CHAINS_NAME)
	if old then
		old:Destroy() -- jamais deux poses (et jamais les anciennes chaînes dans la boîte de l'objet)
	end
	local cf, size = visibleBox(item)
	if size.X <= 0 or size.Y <= 0 then
		return nil
	end
	local fit = numberAttribute(kit, "FitSize", 2)
	local k = math.sqrt(size.X * size.Y) / fit * K_FACTOR
	local pitch0 = numberAttribute(kit, "LinkPitch", 0.225) * k
	local width = numberAttribute(kit, "LinkWidth", 0.2) * k
	local wrapAngle = numberAttribute(kit, "WrapAngle", 0.85)
	local hx, hy, hz = size.X / 2, size.Y / 2, size.Z / 2

	local model = Instance.new("Model")
	model.Name = CHAINS_NAME
	local diagonal = math.atan2(hy, hx)
	for loop, sign in { 1, -1 } do
		local theta = sign * diagonal * wrapAngle
		local ux, uy = math.cos(theta), math.sin(theta)
		local u = Vector3.new(ux, uy, 0)
		-- distance du centre au bord de la face avant le long de u
		local reach = math.min(hx / math.max(math.abs(ux), 1e-3), hy / math.max(math.abs(uy), 1e-3))
		local margin = width * 0.5 + 0.01 + (loop - 1) * width * 0.15
		local a = reach + margin
		local b = hz + margin
		local r = math.min(a, b) * CORNER_SHARE
		local total = 4 * (a - r) + 4 * (b - r) + 2 * math.pi * r
		local count = math.max(MIN_LINKS, math.floor(total / pitch0 / 2) * 2) -- pair : l'alternance se referme
		local pitch = total / count
		local n = u:Cross(Vector3.zAxis).Unit -- normale du plan de la boucle
		for i = 0, count - 1 do
			local px, py, tx, ty, ox, oy = roundedRect(a, b, r, i * pitch)
			local pos = u * px + Vector3.zAxis * py
			local t = (u * tx + Vector3.zAxis * ty).Unit
			local o = (u * ox + Vector3.zAxis * oy).Unit
			local xAxis = if i % 2 == 0 then o else n
			local yAxis = t:Cross(xAxis)
			local link = linkTemplate:Clone()
			link.Name = string.format("Link_%d_%02d", loop, i + 1)
			link.Size = linkTemplate.Size * k
			link.CFrame = cf * CFrame.fromMatrix(pos, xAxis, yAxis, t)
			quiet(link)
			link.Parent = model
		end
	end

	local padlock = padlockTemplate:Clone()
	padlock:ScaleTo(k)
	padlock:PivotTo(cf * CFrame.new(0, 0, -(hz + width * PADLOCK_GAP)))
	for _, inst in padlock:GetDescendants() do
		if inst:IsA("BasePart") then
			quiet(inst :: BasePart)
		end
	end
	padlock.Parent = model
	model.Parent = item
	scales[model] = k
	return model
end

function AntiTheftChains.IsReleasing(chains: Model): boolean
	return releasing[chains] ~= nil or tagReleasing[chains] ~= nil
end

-- L-546 : Light (et Glow) allumée ou éteinte, sans rien écrire si rien ne change.
local function setLit(view: TagView, lit: boolean)
	if view.lit == lit then
		return
	end
	view.lit = lit
	local light, glow = view.light, view.glow
	if light then
		light.Transparency = if lit then view.lightTransparency else math.max(view.lightTransparency, LIGHT_OFF_TRANSPARENCY)
	end
	if glow then
		glow.Enabled = lit and view.glowEnabled
	end
end

-- L-546 : allumée ou non, d'après le temps restant avant UnlockAt.
local function blinkLit(view: TagView, remaining: number): boolean
	if remaining <= BLINK_STEADY_FROM then
		return true
	end
	local period = if remaining <= BLINK_FAST_FROM then view.fastPeriod else view.period
	return remaining % period >= period / 2
end

-- L-546 : « bip » et éclat sur Body/FxPoint (Sound et ParticleEmitter livrés par les chefs son et VFX, s'il y en a).
local function popTag(tag: Model)
	local body = tag:FindFirstChild("Body")
	local point = if body then body:FindFirstChild("FxPoint") else nil
	if point == nil then
		return
	end
	for _, child in point:GetChildren() do
		if child:IsA("Sound") then
			local sound = child :: Sound
			sound:Play()
		elseif child:IsA("ParticleEmitter") then
			local count = child:GetAttribute("EmitCount")
			local emitter = child :: ParticleEmitter
			emitter:Emit(if type(count) == "number" and count > 0 then math.floor(count) else FX_EMIT_DEFAULT)
		end
	end
end

local function releaseTag(chains: Model, view: TagView)
	if tagReleasing[chains] then
		return
	end
	setLit(view, true)
	local parts: { [BasePart]: number } = {}
	for _, inst in chains:GetDescendants() do
		if inst:IsA("BasePart") then
			parts[inst :: BasePart] = (inst :: BasePart).Transparency
		end
	end
	tagReleasing[chains] = { view = view, from = view.tag:GetPivot(), parts = parts, elapsed = 0, popped = false }
end

local function stepTagRelease(chains: Model, entry: TagReleasing, dt: number)
	entry.elapsed += dt
	local elapsed = entry.elapsed
	local view = entry.view
	local tag = view.tag
	if elapsed < TAG_SQUASH_TIME then
		-- écrasement : le badge se tasse contre l'objet (pivot au dos)
		local alpha = elapsed / TAG_SQUASH_TIME
		tag:ScaleTo(view.scale * (1 - (1 - TAG_SQUASH) * alpha))
		return
	end
	if not entry.popped then
		entry.popped = true
		tag:ScaleTo(view.scale)
		tag:PivotTo(entry.from)
		pcall(popTag, tag)
	end
	local jump = math.clamp((elapsed - TAG_SQUASH_TIME) / TAG_JUMP_TIME, 0, 1)
	local eased = 1 - (1 - jump) * (1 - jump) -- départ vif, arrivée douce
	tag:PivotTo((entry.from + Vector3.new(0, TAG_JUMP_HEIGHT * view.diameter * eased, 0)) * CFrame.Angles(0, math.pi * eased, 0))
	local fadeFrom = TAG_SQUASH_TIME + TAG_JUMP_TIME
	if elapsed > fadeFrom then
		local fade = math.clamp((elapsed - fadeFrom) / TAG_FADE_TIME, 0, 1)
		for part, start in entry.parts do
			part.Transparency = start + (1 - start) * fade
		end
		local glow = view.glow
		if glow and glow.Enabled then
			glow.Enabled = false
		end
		if fade >= 1 then
			tagReleasing[chains] = nil
			tags[chains] = nil
			chains:Destroy()
		end
	end
end

function AntiTheftChains.Release(chains: Model)
	if releasing[chains] or chains.Parent == nil then
		return
	end
	local view = tags[chains]
	if view then
		releaseTag(chains, view) -- L-546
		return
	end
	local k = scales[chains] or 1
	local found = chains:FindFirstChild("Padlock")
	local padlock: Model? = if found and found:IsA("Model") then found :: Model else nil
	local parts: { [BasePart]: number } = {}
	for _, inst in chains:GetDescendants() do
		if inst:IsA("BasePart") then
			parts[inst :: BasePart] = (inst :: BasePart).Transparency
		end
	end
	releasing[chains] = {
		chains = chains,
		padlock = padlock,
		padlockFrom = if padlock then padlock:GetPivot() else nil,
		lift = JUMP_HEIGHT * k,
		parts = parts,
		elapsed = 0,
	}
end

function AntiTheftChains.Step(dt: number)
	-- L-546 : une seule boucle pour tous les badges posés (clignotement, puis fin)
	if next(tags) ~= nil then
		local now = Workspace:GetServerTimeNow()
		for chains, view in tags do
			if chains.Parent == nil or view.tag.Parent ~= chains then
				tags[chains] = nil
				tagReleasing[chains] = nil
				continue
			end
			local entry = tagReleasing[chains]
			if entry then
				stepTagRelease(chains, entry, dt)
				continue
			end
			local unlockAt = view.item:GetAttribute("UnlockAt")
			setLit(view, blinkLit(view, if type(unlockAt) == "number" then unlockAt - now else 0))
		end
	end
	if next(releasing) == nil then
		return
	end
	for chains, entry in releasing do
		if chains.Parent == nil then
			releasing[chains] = nil
			scales[chains] = nil
			continue
		end
		entry.elapsed += dt
		local elapsed = entry.elapsed
		local padlock, from = entry.padlock, entry.padlockFrom
		if padlock and from then
			local alpha = math.clamp(elapsed / JUMP_TIME, 0, 1)
			local eased = 1 - (1 - alpha) * (1 - alpha) -- départ vif, arrivée douce
			padlock:PivotTo(from + Vector3.new(0, entry.lift * eased, 0))
		end
		if elapsed > JUMP_TIME then
			local fade = math.clamp((elapsed - JUMP_TIME) / FADE_TIME, 0, 1)
			for part, start in entry.parts do
				part.Transparency = start + (1 - start) * fade
			end
			if fade >= 1 then
				releasing[chains] = nil
				scales[chains] = nil
				chains:Destroy()
			end
		end
	end
end

return AntiTheftChains
