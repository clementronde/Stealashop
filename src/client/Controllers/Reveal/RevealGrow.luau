--!strict
-- Reveal/RevealGrow (client, L-706 ; VFX-005, essai 4 du LAB validé par Clément le 10/12 ; Features.UnboxRevealGrow /
-- UnboxRevealGrowDev ; valeurs : Config/Unbox.RevealVfx ; calculs : Reveal/GrowPlan ; détail :
-- docs/claude/vfx/revelation-VFX-005.md). La révélation « façon œuf » qui suit l'ouverture du colis (pas l'ouverture v5
-- de L-573, qui vient avant). Module d'aide de RevealController (sous-dossier : le Loader ne le démarre pas). Décoratif et
-- local : le poids, la rareté et la classe de taille montrés sont ceux du serveur (RevealStarted) ; rien ne repart.
--
-- Moments (RevealController et Reveal/Unbox les appellent ; chacun une fois, dans cet ordre) :
--   On(state, "Odds")         BB_UnboxOdds apparaît : FX_Unbox_Ambient posé, rythme Odds ;
--   On(state, "Tier", rareté) la rareté montrée monte (avec FX_Unbox_Tier) : FX_Unbox_TierColumn à sa couleur, rythme
--                             Tier à la première montée ;
--   On(state, "Reveal")       marqueur Reveal (avec FX_Unbox_Reveal) : FX_Unbox_RevealColumn (or), rythme Reveal ;
--   Board(state, board)       BB_Reveal posé : SizeClass caché, Weight au poids de départ ;
--   Grow(state, window)       marqueur Grow : étapes du poids jusqu'à Top (GrowPlan.build), halo or ;
--   Top(state)                marqueur Top : poids final, halo retiré ; avec un mot de classe (SizeWord) :
--                             FX_Unbox_SizeClass, BB_Reveal.SizeClass, Rarity réduite, rythme SizeClass ;
--   Land(state)               marqueur Land : rythme Land (0), poids final.
-- Window(state, sizeClass, base) (L-759, avant les moments) : durée de Grow à Top à donner à la croissance de repli
-- (GrowPlan.window : RevealVfx.GrowWindow s'il dépasse base).
-- Chaque image : Step(state, dt, view) (effets qui suivent l'objet, colonnes, compteur, halo) ; autour de la pose de
-- l'objet : Restore(state) avant son ScaleTo / PivotTo, Pose(state, item, scale, right, screenStuds) après (ressort,
-- écrasement, vibration ; rend la hauteur relative et le décalage pour que BB_Reveal ne vibre pas). Destroy(state) : tout
-- retiré, pose de l'objet rendue.
-- L-789 (Features.RevealOnCrate) : les mêmes appels, faits sur le colis pendant sa croissance (Board : BB_RevealCrate,
-- Grow, Pose : le colis, Top avant l'éclatement), puis Board une 2e fois sur BB_Reveal de l'objet (poids final).
--
-- Effets (Assets/FX, tous facultatifs : absent = rien, sans erreur ; LowEnd : aucun effet ni ressort de l'objet) :
--   - copie posée au pied de l'objet, −Z vers la caméra (en lacet), ScaleTo(distance / RefCameraDistance), recalculé
--     quand l'objet grandit ; Size, Speed et Acceleration des émetteurs et largeur des Beams reposés à la même échelle ;
--     la pièce Ground reste au ras du sol ; une pièce BehindObject = a recule de a × la largeur de l'objet, à l'opposé
--     de la caméra ;
--   - émetteurs à Rate 0 lancés une fois (EmitCount) ; RarityColor = couleur de la rareté ; WeightColor = couleur de la
--     ligne du poids ; RateBase (FX_Unbox_Ambient) : Rate = RateBase × rythme ;
--   - Beams livrés invisibles : à Delay s, BaseTransparency (haut fondu), tenue ColumnHold s, puis effacement en FadeTime ;
--     RarityColor : Envelope à la couleur, Core à la couleur mêlée à CoreWhite de blanc ;
--   - détruite après Duration (ou la fin de ses colonnes).
-- Animations réduites (Settings.VfxReduced, ReducedMotionEnabled) : ni ressort, ni vibration, ni gonflement ; le
-- compteur monte quand même, les effets se jouent.

local GrowPlan = require(script.Parent:WaitForChild("GrowPlan"))

local RevealGrow = {}

export type View = {
	Foot: Vector3, -- pied de l'objet (ou du colis avant la révélation)
	Center: Vector3, -- centre de l'objet
	Width: number, -- largeur montrée de l'objet (studs)
	CameraPosition: Vector3?,
	Distance: number, -- distance caméra-objet (spectateur : celle de la caméra de l'ouvreur pour cette taille)
}

export type Options = {
	Config: any, -- Config/Unbox.RevealVfx
	Templates: Instance?, -- ReplicatedStorage/Assets/FX (nil : aucun effet)
	Folder: Instance, -- où poser les copies
	LowEnd: boolean,
	Reduced: boolean,
	Weight: number, -- kg du serveur (0 : pas de compteur ni d'étapes)
	Format: (kg: number) -> string,
	RarityColor: (rarity: string) -> Color3?,
	SizeWord: string?, -- « COLOSSAL! » ; nil : pas de classe de taille montrée
	View: View?, -- première pose (avant la première image : le colis au sol)
	-- L-768 (Features.UnboxCamera) : chaque évènement des étapes du poids joué (Flash, Step, Milestone, Side, Accent), son
	-- n° d'étape et la couleur de la ligne du poids montrée (Flash, Milestone) ; nil : rien. Une erreur là-bas est ignorée.
	OnEvent: ((kind: string, step: number, color: Color3?) -> ())?,
}

type EmitterBase = { e: ParticleEmitter, size: NumberSequence, speed: NumberRange, accel: Vector3 }
type BeamBase = { b: Beam, w0: number, w1: number, base: number, fade: number, delay: number, shown: number }
type Shifted = { part: BasePart, amount: number, shift: Vector3 }

type Fx = {
	name: string,
	model: Model,
	born: number,
	life: number?, -- s ; nil : tenu par le code (ambiance, halo)
	scale: number,
	placed: boolean,
	emitters: { EmitterBase },
	beams: { BeamBase },
	behind: { Shifted },
	ground: { { part: BasePart, height: number } },
}

type BoardRefs = {
	weight: TextLabel?,
	rarity: TextLabel?,
	size: TextLabel?,
	gradient: UIGradient?,
	weightScale: UIScale?,
	rarityScale: UIScale?,
	weightBase: number, -- Scale d'origine d'un UIScale déjà là (1 pour celui du code)
	rarityBase: number,
	text: string?,
	color: number,
}

export type State = {
	cfg: any,
	opts: Options,
	t: number,
	fx: { Fx },
	ambient: Fx?,
	rhythm: number,
	tierSeen: boolean,
	halo: Fx?,
	rings: { GuiObject },
	plan: GrowPlan.Plan?,
	growT: number?,
	events: { GrowPlan.Event },
	nextEvent: number,
	topT: number?,
	landed: boolean,
	board: BoardRefs,
	view: View?,
	parts: { BasePart }?,
	partsOf: Model?, -- L-789 : modèle de `parts` (le colis, puis l'objet : la liste est refaite au changement)
	deformed: { [BasePart]: { size: Vector3, frame: CFrame } },
	freezeScale: number?,
	destroyed: boolean,
	moments: { string }, -- journal (GetState, bancs)
}

local WHITE = Color3.new(1, 1, 1)

local function hex(value: any, fallback: Color3): Color3
	if typeof(value) == "Color3" then
		return value
	end
	if type(value) == "string" then
		local ok, color = pcall(Color3.fromHex, value)
		if ok and typeof(color) == "Color3" then
			return color
		end
	end
	return fallback
end

local function number(inst: Instance, name: string, fallback: number): number
	local value = inst:GetAttribute(name)
	return if type(value) == "number" and value == value and value >= 0 and value < math.huge then value else fallback
end

function RevealGrow.Enabled(): boolean
	local ok, on = pcall(function(): boolean
		local Config = game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config")
		local Features = require(Config:WaitForChild("Features")) :: any
		if Features.UnboxRevealGrow == true then
			return true
		end
		if Features.UnboxRevealGrowDev ~= true then
			return false
		end
		return (require(Config:WaitForChild("ProductIds")) :: any).IsDev == true
	end)
	return ok and on == true
end

function RevealGrow.Begin(opts: Options): State
	return {
		cfg = opts.Config,
		opts = opts,
		t = 0,
		fx = {},
		ambient = nil,
		rhythm = 0,
		tierSeen = false,
		halo = nil,
		rings = {},
		plan = nil,
		growT = nil,
		events = {},
		nextEvent = 1,
		topT = nil,
		landed = false,
		board = { color = 0, weightBase = 1, rarityBase = 1 },
		view = opts.View,
		parts = nil,
		partsOf = nil,
		deformed = {},
		freezeScale = nil,
		destroyed = false,
		moments = {},
	}
end

function RevealGrow.Window(state: State, sizeClass: string, base: number): number
	return GrowPlan.window(state.cfg, sizeClass, base)
end

-- Effets ----------------------------------------------------------------------------------------------------------

local function scaledSequence(seq: NumberSequence, k: number): NumberSequence
	local points = {}
	for _, p in seq.Keypoints do
		table.insert(points, NumberSequenceKeypoint.new(p.Time, p.Value * k, p.Envelope * k))
	end
	return NumberSequence.new(points)
end

local function columnTransparency(t: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, math.max(t, 0.9)),
		NumberSequenceKeypoint.new(0.55, t),
		NumberSequenceKeypoint.new(1, t),
	})
end

-- Pose de l'effet au pied de l'objet, tourné vers la caméra, à l'échelle de la distance.
local function place(state: State, fx: Fx)
	local view = state.view
	if view == nil then
		return
	end
	local cfg = state.cfg
	local model = fx.model
	local foot = view.Foot
	local camera = view.CameraPosition
	local flat = if camera then Vector3.new(camera.X - foot.X, 0, camera.Z - foot.Z) else Vector3.zero
	local toCamera = if flat.Magnitude > 1e-3 then flat.Unit else Vector3.new(0, 0, -1)
	for _, entry in fx.behind do
		if entry.part.Parent ~= nil then
			entry.part.CFrame -= entry.shift
		end
		entry.shift = Vector3.zero
	end
	local ref = number(model, "RefCameraDistance", cfg.RefCameraDistance)
	local k = math.max(view.Distance / math.max(ref, 1e-3), 0.05)
	if not fx.placed or math.abs(k - fx.scale) > fx.scale * cfg.ScaleStep then
		fx.scale = k
		pcall(function()
			model:ScaleTo(k)
		end)
		-- ScaleTo ne garantit pas les émetteurs ni les Beams : reposés depuis leurs valeurs d'origine (jamais cumulés).
		for _, entry in fx.emitters do
			local e = entry.e
			e.Size = scaledSequence(entry.size, k)
			e.Speed = NumberRange.new(entry.speed.Min * k, entry.speed.Max * k)
			e.Acceleration = entry.accel * k
		end
		for _, entry in fx.beams do
			entry.b.Width0 = entry.w0 * k
			entry.b.Width1 = entry.w1 * k
		end
	end
	pcall(function()
		model:PivotTo(CFrame.lookAt(foot, foot + toCamera))
	end)
	for _, entry in fx.ground do
		local p = entry.part
		p.CFrame = CFrame.new(p.Position.X, foot.Y + entry.height, p.Position.Z) * p.CFrame.Rotation
	end
	for _, entry in fx.behind do
		entry.shift = -toCamera * (entry.amount * view.Width)
		entry.part.CFrame += entry.shift
	end
	fx.placed = true
end

local function boltsOf(model: Model): { ParticleEmitter }
	local out: { ParticleEmitter } = {}
	local holder = model:FindFirstChild("Bolts")
	if holder then
		for _, d in holder:GetDescendants() do
			if d:IsA("ParticleEmitter") then
				table.insert(out, d)
			end
		end
	end
	return out
end

type Tint = {
	color: Color3?, -- RarityColor (émetteurs et Beams)
	core: Color3?, -- Core des Beams RarityColor (sinon la couleur mêlée de blanc)
	weight: Color3?, -- WeightColor
	bolts: Color3?, -- émetteurs de Bolts (dernier accent)
	boltCount: number?,
}

-- Copie de l'effet `name` (nil : absent, LowEnd ou effet sans modèle), posée, teintée et lancée.
local function spawn(state: State, name: string?, tint: Tint?, held: boolean?): Fx?
	local opts = state.opts
	if name == nil or opts.LowEnd or state.destroyed then
		return nil
	end
	local folder = opts.Templates
	local template = if folder then folder:FindFirstChild(name, true) else nil
	if template == nil or not template:IsA("Model") then
		return nil
	end
	local model = template:Clone()
	local cfg = state.cfg
	local fx: Fx = {
		name = name,
		model = model,
		born = state.t,
		life = nil,
		scale = 1,
		placed = false,
		emitters = {},
		beams = {},
		behind = {},
		ground = {},
	}
	local paint: Tint = tint or {}
	local life = number(model, "Duration", 0)
	local core = paint.core or (if paint.color then paint.color:Lerp(WHITE, cfg.CoreWhite) else nil)
	local pivot0 = model:GetPivot()
	for _, d in model:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			if d.Name == "Ground" then
				table.insert(fx.ground, { part = d, height = pivot0:PointToObjectSpace(d.Position).Y }) -- au ras du sol
			end
			if d:GetAttribute("BehindObject") ~= nil then
				table.insert(fx.behind, { part = d, amount = number(d, "BehindObject", 0), shift = Vector3.zero })
			end
		elseif d:IsA("ParticleEmitter") then
			if paint.color and d:GetAttribute("RarityColor") then
				d.Color = ColorSequence.new(paint.color)
			end
			if paint.weight and d:GetAttribute("WeightColor") then
				d.Color = ColorSequence.new(paint.weight)
			end
			table.insert(fx.emitters, { e = d, size = d.Size, speed = d.Speed, accel = d.Acceleration })
		elseif d:IsA("Beam") then
			if paint.color and d:GetAttribute("RarityColor") then
				d.Color = ColorSequence.new(if d.Name == "Core" and core then core else paint.color)
			end
			local entry: BeamBase = {
				b = d,
				w0 = d.Width0,
				w1 = d.Width1,
				base = number(d, "BaseTransparency", 0),
				fade = number(d, "FadeTime", 0.4),
				delay = number(d, "Delay", 0),
				shown = -1,
			}
			d.Transparency = NumberSequence.new(1)
			table.insert(fx.beams, entry)
			life = math.max(life, entry.delay + cfg.ColumnHold + entry.fade)
		end
	end
	if paint.bolts then
		local bolts = boltsOf(model)
		local total = paint.boltCount or 0
		for i, e in bolts do
			e.Color = ColorSequence.new(paint.bolts)
			if paint.boltCount then
				-- Comme le prototype : la moitié (arrondie au-dessus) sur le premier, le reste sur le second.
				local n = if i == 1 then math.ceil(total / 2) elseif i == 2 then math.floor(total / 2) else 0
				e:SetAttribute("EmitCount", n)
			end
		end
	end
	fx.life = if held then nil else (if life > 0 then life else 2)
	model.Parent = opts.Folder
	place(state, fx)
	if not held then
		for _, entry in fx.emitters do
			local count = entry.e:GetAttribute("EmitCount")
			if type(count) == "number" and count > 0 then
				entry.e:Emit(count)
			end
		end
	end
	table.insert(state.fx, fx)
	return fx
end

local function drop(state: State, fx: Fx?)
	if fx == nil then
		return
	end
	local index = table.find(state.fx, fx)
	if index then
		table.remove(state.fx, index)
	end
	fx.model:Destroy()
end

local function setRhythm(state: State, rhythm: number)
	state.rhythm = rhythm
	local ambient = state.ambient
	if ambient == nil then
		return
	end
	for _, entry in ambient.emitters do
		local e = entry.e
		local base = e:GetAttribute("RateBase")
		if type(base) == "number" then
			e.Rate = base * rhythm
			e.Enabled = rhythm > 0
		end
	end
end

local function note(state: State, moment: string)
	table.insert(state.moments, moment)
end

-- Moments de l'ouverture ------------------------------------------------------------------------------------------

function RevealGrow.On(state: State, moment: string, rarity: string?)
	if state.destroyed then
		return
	end
	local cfg = state.cfg
	if moment == "Odds" then
		if state.ambient == nil then
			state.ambient = spawn(state, cfg.Fx.Ambient, nil, true)
		end
		setRhythm(state, GrowPlan.rhythm(cfg, "Odds"))
		note(state, "Odds")
	elseif moment == "Tier" then
		local color = if rarity then state.opts.RarityColor(rarity) else nil
		spawn(state, cfg.Fx.TierColumn, { color = color })
		if not state.tierSeen then
			state.tierSeen = true
			setRhythm(state, GrowPlan.rhythm(cfg, "Tier"))
		end
		note(state, "Tier")
	elseif moment == "Reveal" then
		spawn(state, cfg.Fx.RevealColumn, nil)
		setRhythm(state, GrowPlan.rhythm(cfg, "Reveal"))
		note(state, "Reveal")
	end
end

local function scaleOf(label: GuiObject, name: string): UIScale
	local existing = label:FindFirstChildOfClass("UIScale")
	if existing then
		return existing
	end
	local scale = Instance.new("UIScale")
	scale.Name = name
	scale.Parent = label
	return scale
end

local function textLabel(board: Instance, name: string): TextLabel?
	local found = board:FindFirstChild(name, true)
	return if found and found:IsA("TextLabel") then found else nil
end

local function paintWeight(state: State, kg: number)
	local refs = state.board
	local label = refs.weight
	if label == nil then
		return
	end
	local text = state.opts.Format(kg)
	if text ~= refs.text then
		refs.text = text
		label.Text = text
	end
	local cfg = state.cfg
	local index = GrowPlan.colorIndex(cfg, kg)
	if index ~= refs.color then
		refs.color = index
		local row = cfg.WeightColors[index]
		local top, mid, bottom = hex(row.Top, WHITE), hex(row.Mid, WHITE), hex(row.Bottom, WHITE)
		local gradient = refs.gradient
		if gradient then
			gradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, top),
				ColorSequenceKeypoint.new(0.5, mid),
				ColorSequenceKeypoint.new(1, bottom),
			})
		else
			label.TextColor3 = mid
		end
	end
end

function RevealGrow.Board(state: State, board: Instance)
	if state.destroyed then
		return
	end
	local cfg = state.cfg
	local refs = state.board
	-- L-789 : un 2e billboard (celui de l'objet après celui du colis) est repeint en entier (texte et couleur du poids).
	refs.text = nil
	refs.color = 0
	refs.weight = textLabel(board, "Weight")
	refs.rarity = textLabel(board, "Rarity")
	refs.size = textLabel(board, cfg.SizeLabel)
	local size = refs.size
	if size then
		size.Visible = false
	end
	local weight = refs.weight
	if weight then
		refs.gradient = weight:FindFirstChildOfClass("UIGradient")
		if state.opts.Weight > 0 then
			paintWeight(state, if state.topT then state.opts.Weight else math.min(cfg.StartWeight, state.opts.Weight))
		end
	end
	note(state, "Board")
end

local function hold(state: State)
	if state.halo then
		drop(state, state.halo)
		state.halo = nil
		table.clear(state.rings)
	end
end

function RevealGrow.Grow(state: State, window: number)
	if state.destroyed or state.plan ~= nil or state.topT ~= nil then
		return
	end
	local plan = GrowPlan.build(state.cfg, state.opts.Weight, window)
	note(state, "Grow")
	if plan == nil then
		return
	end
	state.plan = plan
	state.growT = state.t
	state.events = GrowPlan.events(plan)
	state.nextEvent = 1
	local halo = spawn(state, state.cfg.Fx.RadialGlow, nil, true)
	if halo then
		state.halo = halo
		local color = hex(state.cfg.Halo.Color, WHITE)
		for _, d in halo.model:GetDescendants() do
			if d:IsA("GuiObject") and string.sub(d.Name, 1, 5) == "Ring_" then
				d.BackgroundColor3 = color
				d.BackgroundTransparency = 1
				table.insert(state.rings, d)
			end
		end
	end
end

function RevealGrow.Top(state: State)
	if state.destroyed or state.topT ~= nil then
		return
	end
	state.topT = state.t
	state.nextEvent = #state.events + 1 -- ce qui restait des étapes ne se joue plus
	hold(state)
	if state.opts.Weight > 0 then
		paintWeight(state, state.opts.Weight)
	end
	local scale = state.board.weightScale
	if scale then
		scale.Scale = state.board.weightBase
	end
	local word = state.opts.SizeWord
	if word then
		spawn(state, state.cfg.Fx.SizeClass, nil)
		setRhythm(state, GrowPlan.rhythm(state.cfg, "SizeClass"))
		local size = state.board.size
		if size then
			size.Text = word
			size.Visible = true
		end
		local rarity = state.board.rarity
		if rarity then
			local s = scaleOf(rarity, state.cfg.BoardScale)
			state.board.rarityScale = s
			state.board.rarityBase = s.Scale
		end
	end
	note(state, "Top")
end

function RevealGrow.Land(state: State)
	if state.destroyed or state.landed then
		return
	end
	RevealGrow.Top(state)
	state.landed = true
	setRhythm(state, GrowPlan.rhythm(state.cfg, "Land"))
	note(state, "Land")
end

-- Étapes du poids ---------------------------------------------------------------------------------------------------

local function weightColor(state: State, kg: number): Color3
	local row = state.cfg.WeightColors[GrowPlan.colorIndex(state.cfg, kg)]
	return hex(if row then row.Mid else nil, WHITE)
end

local function playEvent(state: State, event: GrowPlan.Event)
	local cfg = state.cfg
	local plan = state.plan :: GrowPlan.Plan
	local kind = event.Kind
	local tint: Color3? = nil -- L-768 : couleur de la ligne du poids montrée (OnEvent)
	if kind == "Flash" or kind == "Step" then
		local step = plan.Steps[event.Step]
		local shown = if step and step.Milestone then step.Milestone.At else (if step then step.From else plan.Start)
		tint = weightColor(state, shown)
		if kind == "Flash" then
			spawn(state, cfg.Fx.WeightFlash, { weight = tint })
		else
			spawn(state, cfg.Fx.WeightStep, nil)
		end
	elseif kind == "Milestone" then
		local step = plan.Steps[event.Step]
		tint = weightColor(state, if step and step.Milestone then step.Milestone.At else plan.Start)
		spawn(state, cfg.Fx.WeightMilestone, nil)
	elseif kind == "Side" then
		spawn(state, cfg.Fx.SideColumns, nil)
	elseif kind == "Accent" then
		local accent = cfg.LastAccent
		local color = hex(accent.Color, WHITE)
		spawn(state, cfg.Fx.TierColumn, { color = color, core = hex(accent.Core, WHITE), bolts = color, boltCount = accent.Bolts })
	end
	note(state, `{kind}:{event.Step}`)
	local hook = state.opts.OnEvent
	if hook then
		pcall(hook, kind, event.Step, tint)
	end
end

-- Chaque image ------------------------------------------------------------------------------------------------------

function RevealGrow.Step(state: State, dt: number, view: View?)
	if state.destroyed then
		return
	end
	state.t += math.max(dt, 0)
	state.view = view or state.view
	local cfg = state.cfg
	local reduced = state.opts.Reduced
	local plan = state.plan
	local growT = state.growT
	if plan and growT and state.topT == nil then
		local tau = state.t - growT
		while state.nextEvent <= #state.events and state.events[state.nextEvent].At <= tau do
			playEvent(state, state.events[state.nextEvent])
			state.nextEvent += 1
		end
		paintWeight(state, GrowPlan.value(plan, tau))
		local label = state.board.weight
		if label and not reduced then
			-- Un UIScale retiré entre-temps (celui de Reveal/Card à la fin de ses lignes) : repris ou recréé.
			local held = state.board.weightScale
			local scale = if held and held.Parent ~= nil then held else scaleOf(label, cfg.BoardScale)
			if scale ~= held then
				state.board.weightScale = scale
				state.board.weightBase = if scale.Name == cfg.BoardScale then 1 else scale.Scale
			end
			scale.Scale = state.board.weightBase * GrowPlan.textScale(cfg, plan, tau)
		end
		if #state.rings > 0 then
			local o = if reduced then cfg.Halo.Base else GrowPlan.halo(cfg, plan, tau)
			local haloFx = state.halo
			local count = if haloFx then number(haloFx.model, "RingCount", #state.rings) else #state.rings
			local transparency = if o <= 0 then 1 else (1 - math.min(o, cfg.Halo.Max)) ^ (1 / math.max(count, 1))
			for _, ring in state.rings do
				ring.BackgroundTransparency = transparency
			end
		end
	end
	local topT = state.topT
	local rarityScale = state.board.rarityScale
	if topT and rarityScale then
		local s = cfg.SizeClass
		local u = if reduced or s.RarityTime <= 0 then 1 else math.clamp((state.t - topT) / s.RarityTime, 0, 1)
		local e = 1 - (1 - u) ^ 2 -- Quad Out
		rarityScale.Scale = state.board.rarityBase * (1 + (s.RarityScale - 1) * e)
	end
	-- Effets : suivent l'objet, colonnes qui s'effacent, fin de vie.
	for _, fx in table.clone(state.fx) do
		local age = state.t - fx.born
		if fx.life and age >= fx.life then
			drop(state, fx)
			continue
		end
		if fx == state.halo then
			local current = state.view
			local plate = fx.model:FindFirstChild("Plate", true)
			if current and plate and plate:IsA("BasePart") then
				local camera = current.CameraPosition or (current.Center + Vector3.new(0, 0, -1))
				local back = current.Center - camera
				local away = if back.Magnitude > 1e-3 then back.Unit else Vector3.new(0, 0, 1)
				local at = current.Center + away * (current.Width * 0.5)
				local side = math.max(current.Width * cfg.Halo.Width, 0.05)
				plate.Size = Vector3.new(side, side, plate.Size.Z)
				plate.CFrame = CFrame.lookAt(at, camera)
			end
			continue
		end
		place(state, fx)
		for _, entry in fx.beams do
			local d = age - entry.delay
			local visible = 0
			if d >= 0 then
				visible = if d <= cfg.ColumnHold then 1 else math.clamp(1 - (d - cfg.ColumnHold) / math.max(entry.fade, 1e-3), 0, 1)
			end
			if visible ~= entry.shown then
				entry.shown = visible
				entry.b.Transparency = if visible <= 0
					then NumberSequence.new(1)
					else columnTransparency(entry.base + (1 - entry.base) * (1 - visible))
			end
		end
	end
end

-- Pose de l'objet ---------------------------------------------------------------------------------------------------

function RevealGrow.Restore(state: State)
	for part, saved in state.deformed do
		if part.Parent ~= nil then
			part.Size = saved.size
			part.CFrame = saved.frame
		end
	end
	table.clear(state.deformed)
end

-- Après le ScaleTo / PivotTo de l'objet : ressort (largeur), écrasement (hauteur), gel (taille gardée) et vibration
-- (vers la droite de l'écran, `screenStuds` = hauteur de l'écran en studs à la distance de l'objet). Rend la hauteur
-- relative (BB_Reveal reste collé au haut) et le décalage (à retirer de BB_Reveal : le texte ne vibre pas).
function RevealGrow.Pose(state: State, item: Model, shownScale: number, right: Vector3, screenStuds: number): (number, Vector3)
	local plan = state.plan
	local growT = state.growT
	local opts = state.opts
	if state.destroyed or plan == nil or growT == nil or state.topT ~= nil or opts.Reduced or opts.LowEnd then
		state.freezeScale = nil
		return 1, Vector3.zero
	end
	local rx, ry, vib, freeze = GrowPlan.pose(state.cfg, plan, state.t - growT)
	if freeze then
		state.freezeScale = state.freezeScale or shownScale
		local k = (state.freezeScale :: number) / math.max(shownScale, 1e-3)
		rx *= k
		ry *= k
	else
		state.freezeScale = nil
	end
	local shift = right * (vib * screenStuds)
	if math.abs(rx - 1) < 0.002 and math.abs(ry - 1) < 0.002 and shift.Magnitude < 1e-4 then
		return 1, Vector3.zero
	end
	local parts = state.parts
	if parts == nil or state.partsOf ~= item then
		local list: { BasePart } = {}
		for _, d in item:GetDescendants() do
			if d:IsA("BasePart") then
				table.insert(list, d)
			end
		end
		if item.PrimaryPart and not table.find(list, item.PrimaryPart) then
			table.insert(list, item.PrimaryPart)
		end
		state.parts = list
		state.partsOf = item
		parts = list
	end
	local pivot = item:GetPivot()
	local function stretch(v: Vector3): number
		return Vector3.new(v.X * rx, v.Y * ry, v.Z * rx).Magnitude
	end
	for _, part in parts :: { BasePart } do
		if part.Parent == nil then
			continue
		end
		local size, frame = part.Size, part.CFrame
		state.deformed[part] = { size = size, frame = frame }
		local rel = pivot:ToObjectSpace(frame)
		local rot = rel.Rotation
		part.Size = Vector3.new(size.X * stretch(rot.RightVector), size.Y * stretch(rot.UpVector), size.Z * stretch(rot.LookVector))
		part.CFrame = pivot * CFrame.new(rel.Position.X * rx, rel.Position.Y * ry, rel.Position.Z * rx) * rot + shift
	end
	return ry, shift
end

function RevealGrow.Destroy(state: State)
	if state.destroyed then
		return
	end
	RevealGrow.Restore(state)
	state.destroyed = true
	for _, fx in state.fx do
		fx.model:Destroy()
	end
	table.clear(state.fx)
	state.ambient = nil
	state.halo = nil
	table.clear(state.rings)
end

function RevealGrow.GetState(state: State): { [string]: any }
	local plan = state.plan
	return {
		Moments = table.clone(state.moments),
		Steps = if plan then #plan.Steps else 0,
		Fx = #state.fx,
		Rhythm = state.rhythm,
		Weight = state.board.text,
		Halo = state.halo ~= nil,
		Topped = state.topT ~= nil,
	}
end

return RevealGrow
