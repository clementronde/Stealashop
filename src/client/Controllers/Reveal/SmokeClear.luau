--!strict
-- Retour de Cantin (08/12, vidéo du DEV, 0:14 à 0:15,5) : à l'ouverture d'un colis, la fumée blanche de l'éclatement
-- (FX_Unbox_Burst ou FX_RevealSmash) et les nuages posés à chaque objet du défilement (FX_Unbox_Puff,
-- FX_Unbox_Silhouette, au milieu de l'objet) restaient là où les objets défilent : on ne voyait plus les silhouettes.
-- Features.UnboxSmokeClear / UnboxSmokeClearDev (Config/Unbox.New.ItemRoll.SmokeClear ; Reveal/Unbox : spawnFx,
-- startSmokeClear). Seulement avec le défilement d'objets (state.roll). Décoratif et local. Seules les COPIES faites par
-- le code sont réglées, jamais les modèles de Clément (Assets/FX).
--   - Éclatement : l'impact reste tel quel (mêmes émetteurs, même Emit) ; la vie de ses particules de fumée est bornée
--     au temps qui le sépare du premier objet (BurstHold + roll.Times[1]), et elles sont effacées (Clear) à ce moment.
--   - Dès le premier objet : la fumée d'un effet de la liste Fx posé dans la zone de l'objet part sur les côtés, basse :
--     chaque émetteur de fumée est remplacé par deux copies posées à gauche et à droite de l'objet (vu de la caméra),
--     à Height studs du sol, qui soufflent vers l'extérieur (jamais vers l'objet), à une taille au plus MaxSize. Les
--     autres émetteurs (étincelles, éclats) restent au milieu.
-- Zone du défilement : le cylindre vertical d'axe le pied de l'objet (state.base) et de rayon `radius` (la plus large
-- des copies du défilement, l'objet gagné compris, à toute rotation). Les copies sont posées à sideOffset(radius) de
-- l'axe : rayon + Gap + demi-diagonale de MaxSize ; une particule ne fait que s'éloigner de l'axe (Lift + Spread × √2
-- < 90°, ni Acceleration ni vent), son bord reste donc toujours hors de la zone.
-- Fumée : un émetteur dont le nom est dans Names, ou dont la taille (Size, enveloppe comprise) atteint MinSize.

local SmokeClear = {}

export type Cfg = {
	Names: { string },
	MinSize: number,
	Fx: { string },
	SideShare: number,
	Height: number,
	Lift: number,
	Spread: number,
	SpeedMin: number,
	SpeedMax: number,
	Drag: number,
	LifeMin: number,
	LifeMax: number,
	MaxSize: number,
	Gap: number,
	MinRadius: number,
	Margin: number,
}

export type Scene = {
	cfg: Cfg,
	burstNames: { string }, -- effets de l'éclatement (New.Fx.Burst, New.Fx.GiantBurst)
	burstLife: number, -- s, de l'éclatement au premier objet
	burst: { Instance }, -- copies de l'éclatement posées
	emit: number, -- particules d'un émetteur sans attribut EmitCount (New.FxEmit)
	active: boolean, -- premier objet montré
	center: Vector3?, -- pied de l'objet (axe de la zone)
	radius: number,
	sides: { CFrame },
}

local HALF_DIAG = math.sqrt(2) / 2 -- une particule carrée tournée : son bord est au plus à taille × √2 / 2 du centre

-- Plus grande taille d'une NumberSequence (valeur + enveloppe).
function SmokeClear.maxSize(seq: NumberSequence): number
	local most = 0
	for _, point in seq.Keypoints do
		most = math.max(most, point.Value + point.Envelope)
	end
	return most
end

function SmokeClear.isSmoke(emitter: ParticleEmitter, cfg: Cfg): boolean
	return table.find(cfg.Names, emitter.Name) ~= nil or SmokeClear.maxSize(emitter.Size) >= cfg.MinSize
end

-- Émetteurs de fumée de `root` (lui compris).
local function smokeOf(root: Instance, cfg: Cfg): { ParticleEmitter }
	local list: { ParticleEmitter } = {}
	local all = root:GetDescendants()
	table.insert(all, root)
	for _, d in all do
		if d:IsA("ParticleEmitter") and SmokeClear.isSmoke(d, cfg) then
			table.insert(list, d)
		end
	end
	return list
end

-- Rayon de la zone : la plus large des demi-largeurs données (studs), au moins MinRadius, plus Margin.
function SmokeClear.radius(halfWidths: { number }, cfg: Cfg): number
	local most = cfg.MinRadius
	for _, w in halfWidths do
		most = math.max(most, w)
	end
	return most + cfg.Margin
end

function SmokeClear.sideOffset(radius: number, cfg: Cfg): number
	return radius + cfg.Gap + cfg.MaxSize * HALF_DIAG
end

-- Les deux points d'émission (gauche, droite), tournés vers l'extérieur et levés de Lift degrés.
function SmokeClear.sides(center: Vector3, right: Vector3, radius: number, cfg: Cfg): { CFrame }
	local flat = Vector3.new(right.X, 0, right.Z)
	flat = if flat.Magnitude > 1e-3 then flat.Unit else Vector3.new(1, 0, 0)
	local offset = SmokeClear.sideOffset(radius, cfg)
	local lift = math.rad(cfg.Lift)
	local out: { CFrame } = {}
	for _, s in { -1, 1 } do
		local at = center + flat * (s * offset) + Vector3.new(0, cfg.Height, 0)
		local direction = flat * (s * math.cos(lift)) + Vector3.new(0, math.sin(lift), 0)
		table.insert(out, CFrame.lookAt(at, at + direction))
	end
	return out
end

local function scaledSize(seq: NumberSequence, most: number): NumberSequence
	local top = SmokeClear.maxSize(seq)
	if top <= most or top <= 0 then
		return seq
	end
	local k = most / top
	local points: { NumberSequenceKeypoint } = {}
	for _, point in seq.Keypoints do
		table.insert(points, NumberSequenceKeypoint.new(point.Time, point.Value * k, point.Envelope * k))
	end
	return NumberSequence.new(points)
end

-- Règle une copie d'émetteur posée sur le côté (son Attachment regarde vers l'extérieur).
function SmokeClear.shapeSide(emitter: ParticleEmitter, cfg: Cfg, count: number)
	emitter.Rate = 0
	emitter.EmissionDirection = Enum.NormalId.Front
	emitter.SpreadAngle = Vector2.new(cfg.Spread, cfg.Spread)
	emitter.Speed = NumberRange.new(cfg.SpeedMin, cfg.SpeedMax)
	emitter.Drag = cfg.Drag
	emitter.Acceleration = Vector3.zero
	emitter.Lifetime = NumberRange.new(cfg.LifeMin, cfg.LifeMax)
	emitter.Size = scaledSize(emitter.Size, cfg.MaxSize)
	emitter.LockedToPart = false
	emitter.VelocityInheritance = 0
	emitter.WindAffectsDrag = false
	emitter.TimeScale = 1
	emitter:SetAttribute("EmitCount", count)
end

-- Éclatement : vie des particules de fumée bornée à `life`.
function SmokeClear.capLife(copy: Instance, life: number, cfg: Cfg)
	for _, emitter in smokeOf(copy, cfg) do
		local range = emitter.Lifetime
		emitter.Lifetime = NumberRange.new(math.min(range.Min, life), math.min(range.Max, life))
	end
end

-- Fumée de `copy` sur les côtés : chaque émetteur de fumée est remplacé par une copie réglée à chaque point de `sides`
-- (SideShare de ses particules chacune). Sans pièce où poser les points : la fumée est retirée.
function SmokeClear.toSides(copy: Instance, sides: { CFrame }, cfg: Cfg, emit: number)
	local smoke = smokeOf(copy, cfg)
	if #smoke == 0 then
		return
	end
	local part: BasePart? = if copy:IsA("BasePart") then copy :: BasePart else copy:FindFirstChildWhichIsA("BasePart", true)
	for _, emitter in smoke do
		if part then
			local attr = emitter:GetAttribute("EmitCount")
			local count = math.max(1, math.floor((if type(attr) == "number" then attr else emit) * cfg.SideShare + 0.5))
			for _, side in sides do
				local attachment = Instance.new("Attachment")
				attachment.Name = "SmokeSide"
				attachment.Parent = part
				attachment.WorldCFrame = side
				local clone = emitter:Clone()
				SmokeClear.shapeSide(clone, cfg, count)
				clone.Parent = attachment
			end
		end
		emitter:Destroy()
	end
end

function SmokeClear.scene(cfg: Cfg, burstNames: { string }, burstLife: number, emit: number): Scene
	return {
		cfg = cfg,
		burstNames = burstNames,
		burstLife = math.max(burstLife, 0),
		burst = {},
		emit = emit,
		active = false,
		center = nil,
		radius = cfg.MinRadius + cfg.Margin,
		sides = {},
	}
end

-- Premier objet du défilement : la fumée de l'éclatement s'efface, la zone et les côtés sont fixés.
function SmokeClear.activate(scene: Scene, center: Vector3, right: Vector3, halfWidths: { number })
	scene.active = true
	scene.center = center
	scene.radius = SmokeClear.radius(halfWidths, scene.cfg)
	scene.sides = SmokeClear.sides(center, right, scene.radius, scene.cfg)
	for _, copy in scene.burst do
		for _, emitter in smokeOf(copy, scene.cfg) do
			pcall(function()
				emitter:Clear()
			end)
		end
	end
	table.clear(scene.burst)
end

-- Copie `copy` de l'effet `name` posée en `at`, avant ses Emit (Reveal/Unbox.spawnFx).
function SmokeClear.shape(scene: Scene, name: string, copy: Instance, at: Vector3)
	local cfg = scene.cfg
	if not scene.active then
		if table.find(scene.burstNames, name) then
			SmokeClear.capLife(copy, scene.burstLife, cfg)
			table.insert(scene.burst, copy)
		end
		return
	end
	local center = scene.center
	if center == nil or table.find(cfg.Fx, name) == nil then
		return
	end
	local flat = Vector3.new(at.X - center.X, 0, at.Z - center.Z)
	if flat.Magnitude <= SmokeClear.sideOffset(scene.radius, cfg) then
		SmokeClear.toSides(copy, scene.sides, cfg, scene.emit)
	end
end

return SmokeClear
