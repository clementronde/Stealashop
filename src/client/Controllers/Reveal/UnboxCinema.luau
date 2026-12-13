--!strict
-- Reveal/UnboxCinema (client, L-768 ; VFX-005, essai 4 du LAB validé par Clément le 10/12 ; feu vert de Cantin le 12/12 ;
-- Features.UnboxCamera / UnboxCameraDev ; valeurs : Config/Unbox.Cinema ; détail : docs/claude/vfx/camera-eclairs-VFX-005.md).
-- La mise en scène de l'ouverture du colis chez l'ouvreur seul. Module d'aide de RevealController (sous-dossier : le
-- Loader ne le démarre pas). Décoratif et local : rien ne part au serveur, rien n'est décidé ici.
--
-- Moments (RevealController les appelle, chacun une fois au plus, dans cet ordre ; un moment absent ne bloque rien) :
--   On(state, "Burst", rollIn)  le colis éclate : barres qui entrent, halo blanc, flash ; le rapprochement part After s
--                               plus tard (rollIn = New.BurstHold : fini au plus tard au début du défilement, jamais
--                               plus court que MinTime, caché sous le halo) ;
--   On(state, "Roll")           début du défilement (ou des silhouettes) : orbite, hauteur à l'écran, visée, assombrissement ;
--   On(state, "Tier", rareté)   la rareté montrée monte : flash à sa couleur, secousse, barres qui s'épaississent ;
--   On(state, "Reveal")         l'objet est révélé : flash or, secousse, pop de la taille à l'écran ;
--   On(state, "Grow", fenêtre)  les étapes du poids commencent (fenêtre : durée jusqu'à Top) ;
--   Event(state, kind, n, tint) évènement de Reveal/RevealGrow : chaque étape (Flash ou Step) fait pulser la taille de
--                               l'objet à l'écran ; Flash : flash teinté (ligne du poids), secousse, barres ; Milestone,
--                               Side, Accent : flash ;
--   On(state, "Top")            classe de taille : flash, secousse, pic de taille, orbite ralentie, plus d'assombrissement ;
--   On(state, "Explode")        un Colossal casse le plafond : la caméra de loin de RevealController reprend (secousses
--                               et flashs gardés) ;
--   On(state, "Land")           fin : les barres sortent (la caméra est rendue au jeu par RevealController).
-- Chaque image : Step(state, dt) (écrans, orbite), puis Shot(state) -> Shot : ce que RevealController applique à sa
-- caméra dans updateCamera (calque) : Weight (0 : sa caméra seule ; 1 : le plan de la mise en scène), Sweep (° d'orbite
-- depuis le cap de départ, borné en magasin étroit), Elevation (°), Screen (hauteur de l'objet à l'écran), Aim (visée
-- au-dessus de l'objet, part de la hauteur), ShakeX / ShakeY (décalage parallèle, part de la hauteur de l'écran).
-- Azimuth / SetAzimuth : cap de départ (pris une fois par RevealController sur sa caméra). Tight(state) : magasin étroit.
-- Destroy(state) : tout retiré (écrans de Clément remis comme avant, Frames du code détruits, assombrissement retiré),
-- idempotent ; ensuite Shot rend Weight 0 et aucune secousse.
--
-- Écrans : éléments facultatifs UI_Unbox.Flash, BarTop, BarBottom (Contract/UI) ; absents : Frames du code dans un
-- ScreenGui UnboxCinema juste au-dessus de UI_Unbox. Tous Active = false (ils ne prennent aucune entrée).
-- Confort : jamais de roulis de la caméra (le roulis ne touche que les barres) ; téléphone (PreferredInput tactile) :
-- secousses, flashs, roulis et orbite adoucis (Cinema.Phone) ; « Réduire les mouvements » (opts.Reduced) : Weight 0 et
-- aucune secousse (la caméra ne bouge pas), barres fixes, flashs et halo à ReducedFlash au plus ; LowEnd : ni halo ni
-- assombrissement.
--
-- L-843 point 1 (Features.UnboxCinemaV2 / UnboxCinemaV2Dev, lu au début de chaque ouverture : opts.V2 ; valeurs :
-- Cinema.V2 ; coupé : tout ce qui précède, à l'identique). La caisse est cadrée de près dès le début (SetCrate, chaque
-- image avant l'éclatement), puis l'objet (Shot.Mix : 0 la caisse, 1 l'objet, passage en PushIn) ; distance bornée à
-- V2.Distance.Max (Distance) ; orbite d'un seul sens bornée à V2.OrbitMax, aucune en magasin étroit ; secousses
-- verticales seules, en sinus, plus courtes ; plus de halo à disques (un flash plein écran à l'éclatement) ; Grow et Top
-- reçus avant l'éclatement (montée sur la caisse, L-789) sont ceux de la caisse : ils ne prennent plus la place de ceux
-- de l'objet.

local UnboxCinema = {}

type Key = { t: number, v: number, ease: string? }
type Track = { keys: { Key } }
type Item = { number | string | boolean? }

export type Options = {
	Config: any, -- Config/Unbox.Cinema
	Reduced: boolean,
	Phone: boolean,
	LowEnd: boolean,
	Gui: Instance?, -- PlayerGui (nil : aucun écran)
	Camera: Instance?, -- caméra (assombrissement) ; nil : aucun
	RarityColor: (rarity: string) -> Color3?,
	Rarity: string?,
	WeightColor: Color3?, -- repli d'un flash d'étape sans teinte
	V2: boolean?, -- L-843 : Features.UnboxCinemaV2 (nil ou false : la mise en scène de L-768 telle quelle)
}

export type Shot = {
	Weight: number,
	Sweep: number,
	Elevation: number,
	Screen: number,
	Aim: number,
	ShakeX: number,
	ShakeY: number,
	Mix: number, -- L-843 (V2) : 0 la caisse cadrée, 1 l'objet (toujours 1 en V1)
}

type Saved = { visible: boolean, transparency: number, color: Color3, size: UDim2, rotation: number }

type Ui = {
	screen: ScreenGui?, -- écran du code (repli)
	flash: GuiObject?,
	top: GuiObject?,
	bottom: GuiObject?,
	rings: { GuiObject },
	made: { Instance },
	saved: { [GuiObject]: Saved },
	enabled: ScreenGui?, -- UI_Unbox allumé par ici (éteint à la fin)
	source: { [string]: string }, -- « Clément » ou « code », par élément (GetState, bancs)
}

type Pulse = { t0: number, a: number, hold: number, fall: number, color: Color3 }
type Shake = { t0: number, dur: number, amp: number, roll: number }
type Bump = { t0: number, amount: number, dur: number }

export type State = {
	cfg: any,
	opts: Options,
	t: number,
	destroyed: boolean,
	burstT: number?,
	pushStart: number,
	pushTime: number,
	rollT: number?,
	revealT: number?,
	growT: number?,
	window: number,
	topT: number?,
	landT: number?,
	exploded: boolean,
	steps: number,
	screen: Track,
	aim: Track,
	elevation: Track,
	speed: Track,
	dim: Track,
	halo: Track,
	sweep: number,
	azimuth: number?,
	tight: boolean,
	flashTimes: { number },
	flash: Pulse?,
	shakes: { Shake },
	bumps: { Bump },
	ui: Ui,
	cc: Instance?,
	moments: { string },
	-- L-843 (V2) : interrupteur lu au début ; caisse cadrée (taille à l'écran qui pulse aux étapes de la montée, centre et
	-- hauteur montrés, hauteur de départ) ; tant que la caisse n'a pas été vue, crateCenter est nil.
	v2: boolean,
	crateScreen: Track,
	crateCenter: Vector3?,
	crateHeight: number,
	crateRef: number?,
}

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)

-- Interrupteur ---------------------------------------------------------------------------------------------------

-- Features.UnboxCamera allumé partout, ou UnboxCameraDev dans le jeu DEV (Config/ProductIds.IsDev). Module absent ou en
-- erreur (bancs) : éteint.
function UnboxCinema.Enabled(): boolean
	local ok, on = pcall(function(): boolean
		local Config = game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config")
		local Features = require(Config:WaitForChild("Features")) :: any
		if Features.UnboxCamera == true then
			return true
		end
		if Features.UnboxCameraDev ~= true then
			return false
		end
		return (require(Config:WaitForChild("ProductIds")) :: any).IsDev == true
	end)
	return ok and on == true
end

-- L-843 : Features.UnboxCinemaV2 allumé partout, ou UnboxCinemaV2Dev dans le jeu DEV. Module absent ou en erreur : éteint.
function UnboxCinema.V2Enabled(): boolean
	local ok, on = pcall(function(): boolean
		local Config = game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config")
		local Features = require(Config:WaitForChild("Features")) :: any
		if Features.UnboxCinemaV2 == true then
			return true
		end
		if Features.UnboxCinemaV2Dev ~= true then
			return false
		end
		return (require(Config:WaitForChild("ProductIds")) :: any).IsDev == true
	end)
	return ok and on == true
end

function UnboxCinema.IsV2(state: State): boolean
	return state.v2
end

-- Téléphone : UserInputService.PreferredInput tactile ; sans la propriété (vieux moteur) : tactile sans clavier.
function UnboxCinema.IsPhone(): boolean
	local ok, phone = pcall(function(): boolean
		local input = game:GetService("UserInputService")
		local preferred = (input :: any).PreferredInput
		if preferred ~= nil then
			return preferred == (Enum :: any).PreferredInput.Touch
		end
		return input.TouchEnabled and not input.KeyboardEnabled
	end)
	return ok and phone == true
end

-- Courbes -------------------------------------------------------------------------------------------------------------

local function clamp01(x: number): number
	return math.clamp(x, 0, 1)
end

local function ease(kind: string?, u: number): number
	if kind == "sine" then
		return (1 - math.cos(math.pi * u)) / 2
	elseif kind == "sineOut" then
		return math.sin(u * math.pi / 2)
	elseif kind == "quadOut" then
		return 1 - (1 - u) ^ 2
	elseif kind == "cubic" then
		return if u < 0.5 then 4 * u ^ 3 else 1 - (-2 * u + 2) ^ 3 / 2
	end
	return u
end

local function track(v: number): Track
	return { keys = { { t = 0, v = v } } }
end

local function valueAt(tr: Track, t: number): number
	local keys = tr.keys
	local prev = keys[1]
	for i = 2, #keys do
		local k = keys[i]
		if t < k.t then
			local span = k.t - prev.t
			local u = if span > 1e-9 then clamp01((t - prev.t) / span) else 1
			return prev.v + (k.v - prev.v) * ease(k.ease, u)
		end
		prev = k
	end
	return prev.v
end

-- Nouvelle suite de clés à partir de `now` (la valeur du moment est gardée comme départ) : { dt, valeur (nil : la valeur
-- du moment), courbe }, dt croissants.
local function plan(tr: Track, now: number, list: { Item })
	local current = valueAt(tr, now)
	local keys: { Key } = { { t = now, v = current } }
	local last = now
	for _, item in list do
		local dt = item[1] :: number
		local v = item[2]
		local at = math.max(now + dt, last)
		table.insert(keys, { t = at, v = if type(v) == "number" then v else current, ease = item[3] :: string? })
		last = at
	end
	tr.keys = keys
end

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

local function mix(a: Color3, b: Color3, k: number): Color3
	return Color3.new(a.R + (b.R - a.R) * k, a.G + (b.G - a.G) * k, a.B + (b.B - a.B) * k)
end

local function note(state: State, moment: string)
	table.insert(state.moments, moment)
end

-- Écrans ----------------------------------------------------------------------------------------------------------------

local function newFrame(name: string, parent: Instance, z: number): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BorderSizePixel = 0
	frame.Active = false
	frame.Visible = false
	frame.ZIndex = z
	frame.BackgroundColor3 = BLACK
	frame.BackgroundTransparency = 1
	frame.Parent = parent
	return frame
end

local function adopt(ui: Ui, element: GuiObject)
	ui.saved[element] = {
		visible = element.Visible,
		transparency = element.BackgroundTransparency,
		color = element.BackgroundColor3,
		size = element.Size,
		rotation = element.Rotation,
	}
	element.Visible = false
end

local function fallbackScreen(state: State, gui: Instance, order: number): ScreenGui
	local ui = state.ui
	local existing = ui.screen
	if existing then
		return existing
	end
	local screen = Instance.new("ScreenGui")
	screen.Name = state.cfg.Ui.FallbackScreen
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = order
	screen.Enabled = true
	screen.Parent = gui
	ui.screen = screen
	table.insert(ui.made, screen)
	return screen
end

local function buildUi(state: State)
	local gui = state.opts.Gui
	if gui == nil then
		return
	end
	local ui = state.ui
	local names = state.cfg.Ui
	local found = gui:FindFirstChild(names.Screen)
	local clement: ScreenGui? = if found and found:IsA("ScreenGui") then found else nil
	local order = if clement then clement.DisplayOrder + 1 else names.FallbackOrder
	local function element(name: string): GuiObject?
		if clement == nil then
			return nil
		end
		local child = clement:FindFirstChild(name, true)
		return if child and child:IsA("GuiObject") then child else nil
	end
	local used = false
	local flash = element(names.Flash)
	if flash then
		adopt(ui, flash)
		ui.source.Flash = "Clément"
		used = true
	else
		local frame = newFrame(names.Flash, fallbackScreen(state, gui, order), 2)
		frame.Size = UDim2.fromScale(1, 1)
		frame.BackgroundColor3 = WHITE
		flash = frame
		ui.source.Flash = "code"
	end
	ui.flash = flash
	local wide = state.cfg.Bars.Wide
	local top = element(names.BarTop)
	if top then
		adopt(ui, top)
		ui.source.BarTop = "Clément"
		used = true
	else
		local frame = newFrame(names.BarTop, fallbackScreen(state, gui, order), 3)
		frame.AnchorPoint = Vector2.new(0.5, 0)
		frame.Position = UDim2.fromScale(0.5, 0)
		frame.Size = UDim2.fromScale(wide, 0)
		top = frame
		ui.source.BarTop = "code"
	end
	ui.top = top
	local bottom = element(names.BarBottom)
	if bottom then
		adopt(ui, bottom)
		ui.source.BarBottom = "Clément"
		used = true
	else
		local frame = newFrame(names.BarBottom, fallbackScreen(state, gui, order), 3)
		frame.AnchorPoint = Vector2.new(0.5, 1)
		frame.Position = UDim2.fromScale(0.5, 1)
		frame.Size = UDim2.fromScale(wide, 0)
		bottom = frame
		ui.source.BarBottom = "code"
	end
	ui.bottom = bottom
	if used and clement and not clement.Enabled then
		clement.Enabled = true
		ui.enabled = clement
	end
	-- Halo blanc de l'éclatement : anneaux empilés au centre (dégradé radial), jamais en LowEnd ; jamais en V2 (L-843 : un
	-- flash plein écran à la place).
	if not state.opts.LowEnd and not state.v2 then
		local halo = state.cfg.Halo
		local screen = fallbackScreen(state, gui, order)
		local count = math.max(math.floor(halo.Rings), 1)
		for i = count, 1, -1 do
			local ring = newFrame(`Halo_{i}`, screen, 1)
			local d = halo.Size * i / count
			ring.AnchorPoint = Vector2.new(0.5, 0.5)
			ring.Position = UDim2.fromScale(0.5, 0.5)
			ring.SizeConstraint = Enum.SizeConstraint.RelativeYY
			ring.Size = UDim2.fromScale(d, d)
			ring.BackgroundColor3 = hex(halo.Color, WHITE)
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0.5, 0)
			corner.Parent = ring
			table.insert(ui.rings, ring)
		end
	end
end

-- Début -----------------------------------------------------------------------------------------------------------------

function UnboxCinema.Begin(opts: Options): State
	local cfg = opts.Config
	local S = cfg.Camera.Screen
	local state: State = {
		cfg = cfg,
		opts = opts,
		t = 0,
		destroyed = false,
		burstT = nil,
		pushStart = math.huge,
		pushTime = cfg.Camera.PushIn.Time,
		rollT = nil,
		revealT = nil,
		growT = nil,
		window = 0,
		topT = nil,
		landT = nil,
		exploded = false,
		steps = 0,
		screen = track(S.RollStart),
		aim = track(0),
		elevation = track(cfg.Camera.Elevation.Start),
		speed = track(0),
		dim = track(0),
		halo = track(0),
		sweep = 0,
		azimuth = nil,
		tight = false,
		flashTimes = {},
		flash = nil,
		shakes = {},
		bumps = {},
		ui = { screen = nil, flash = nil, top = nil, bottom = nil, rings = {}, made = {}, saved = {}, enabled = nil, source = {} },
		cc = nil,
		moments = {},
		v2 = opts.V2 == true and type(cfg.V2) == "table",
		crateScreen = track(if type(cfg.V2) == "table" then cfg.V2.Crate.Screen else 0),
		crateCenter = nil,
		crateHeight = 0,
		crateRef = nil,
	}
	local ok, err = pcall(function()
		buildUi(state)
	end)
	if not ok then
		warn(`[UnboxCinema] écrans de l'ouverture : {err}`)
	end
	return state
end

-- Coups -------------------------------------------------------------------------------------------------------------

-- Flash plein écran : opacité `a` (adoucie au téléphone, divisée par 2 au-delà de PerSecond par seconde, jamais au-dessus
-- de Max, ReducedFlash au plus avec « Réduire les mouvements »), teinte mêlée à White de blanc.
local function flash(state: State, spec: any, tint: Color3?, hold: number?)
	if spec == nil then
		return
	end
	local F = state.cfg.Flash
	local a = spec.Alpha :: number
	if state.opts.Phone then
		a *= state.cfg.Phone.Flash
	end
	local recent = 0
	for _, at in state.flashTimes do
		if state.t - at < 1 then
			recent += 1
		end
	end
	if recent >= F.PerSecond then
		a *= 0.5
	end
	a = math.min(a, F.Max)
	if state.opts.Reduced then
		a = math.min(a, state.cfg.ReducedFlash)
	end
	table.insert(state.flashTimes, state.t)
	while #state.flashTimes > 8 do
		table.remove(state.flashTimes, 1)
	end
	local color = if spec.Tint then hex(spec.Tint, WHITE) else (tint or WHITE)
	state.flash = { t0 = state.t, a = a, hold = hold or F.Hold, fall = math.max(spec.Fall :: number, 1e-3), color = mix(color, WHITE, F.White) }
end

local function shake(state: State, spec: any)
	if spec == nil or state.opts.Reduced then
		return
	end
	local phone = state.opts.Phone
	table.insert(state.shakes, {
		t0 = state.t,
		dur = math.max(spec.Time :: number, 1e-3),
		amp = (spec.Amp :: number) * (if phone then state.cfg.Phone.Shake else 1),
		roll = (spec.Roll :: number) * (if phone then state.cfg.Phone.Roll else 1),
	})
end

local function bump(state: State, spec: any)
	if spec == nil or state.opts.Reduced then
		return
	end
	table.insert(state.bumps, { t0 = state.t, amount = spec.Amount :: number, dur = math.max(spec.Time :: number, 1e-3) })
end

local function hit(state: State, name: string, tint: Color3?, hold: number?)
	flash(state, state.cfg.Flash[name], tint, hold)
	shake(state, if state.v2 then state.cfg.V2.Shake[name] else state.cfg.Shake[name]) -- L-843 : plus courtes en V2
	bump(state, state.cfg.Bars.Bump[name])
end

-- Moments -----------------------------------------------------------------------------------------------------------

function UnboxCinema.On(state: State, moment: string, info: any?)
	if state.destroyed then
		return
	end
	local cfg = state.cfg
	local cam = cfg.Camera
	local S = cam.Screen
	local now = state.t
	if state.v2 and state.burstT == nil and (moment == "Grow" or moment == "Top") then
		-- L-843 : Grow et Top avant l'éclatement = la montée sur la caisse (L-789) ; ceux de l'objet viendront après.
		if moment == "Grow" then
			local window = if type(info) == "number" and info > 0 then info else 2.6
			local D = cfg.Dim
			local late = math.max(window * D.LateShare, D.GrowAfter + 0.35)
			plan(state.dim, now, { { D.GrowAfter, nil }, { D.GrowAfter + 0.3, D.Grow }, { late, D.Grow }, { late + 0.3, D.Late } })
		else
			hit(state, "Top", nil, cfg.Flash.TopHold)
			plan(state.dim, now, { { 0, 0 } })
		end
		note(state, `Crate{moment}`)
		return
	end
	if moment == "Burst" then
		if state.burstT ~= nil then
			return
		end
		state.burstT = now
		local P = cam.PushIn
		local after, time = P.After, P.Time
		if type(info) == "number" and info > 0 then
			after = math.min(after, info * P.AfterShare)
			time = math.clamp(info - after, P.MinTime, P.Time)
		end
		state.pushStart = now + after
		state.pushTime = time
		if state.v2 then
			-- L-843 : un flash plein écran, plus de halo à disques ; la caméra passe de la caisse à l'objet sans s'éloigner.
			flash(state, cfg.V2.BurstFlash, nil, cfg.V2.BurstHold)
			note(state, moment)
			return
		end
		flash(state, cfg.Flash.Burst, nil, nil)
		local H = cfg.Halo
		local peak = if state.opts.Reduced then math.min(H.Max, cfg.ReducedFlash) else H.Max
		local cover = after + time
		plan(state.halo, now, { { math.min(H.In, cover), peak, "quadOut" }, { cover, peak }, { cover + H.Out, 0 } })
	elseif moment == "Roll" then
		if state.rollT ~= nil then
			return
		end
		state.rollT = now
		plan(state.screen, now, { { 0, S.RollStart }, { S.OddsAt, S.Odds, "sine" }, { S.OddsAt + S.RollEndTime, S.RollEnd, "sine" } })
		local A = cam.AimAbove
		plan(state.aim, now, { { 0, 0 }, { S.OddsAt, 0 }, { S.OddsAt + A.OddsTime, A.Odds, "sineOut" }, { S.OddsAt + A.LateTime, A.Late, "sine" } })
		local O = cam.Orbit
		plan(state.speed, now, { { 0, O.RollFrom }, { O.RollRamp, O.RollTo } })
		plan(state.elevation, now, { { 0, cam.Elevation.Start } })
		local D = cfg.Dim
		plan(state.dim, now, { { S.OddsAt, 0 }, { S.OddsAt + D.OddsTime, D.Odds, "sine" } })
	elseif moment == "Tier" then
		local color = if type(info) == "string" then state.opts.RarityColor(info) else nil
		hit(state, "Tier", color, nil)
	elseif moment == "Reveal" then
		if state.revealT ~= nil then
			return
		end
		state.revealT = now
		hit(state, "Reveal", nil, nil)
		plan(state.screen, now, {
			{ 0, S.Reveal },
			{ S.PopDipFrom, S.PopDip, "quadOut" },
			{ S.PopDipTo, S.PopDip },
			{ S.PopBackAt, S.PopBack, "sine" },
			{ S.SettleAt, S.Settle, "sine" },
		})
		local A = cam.AimAbove
		plan(state.aim, now, { { A.RevealFrom, nil }, { A.RevealTo, A.Reveal } })
		local O = cam.Orbit
		plan(state.speed, now, { { O.RevealRamp, O.RevealTo } })
		plan(state.dim, now, { { 0.3, cfg.Dim.Reveal } })
	elseif moment == "Grow" then
		if state.growT ~= nil then
			return
		end
		state.growT = now
		local window = if type(info) == "number" and info > 0 then info else 2.6
		state.window = window
		local D = cfg.Dim
		local late = math.max(window * D.LateShare, D.GrowAfter + 0.35)
		plan(state.dim, now, { { D.GrowAfter, nil }, { D.GrowAfter + 0.3, D.Grow }, { late, D.Grow }, { late + 0.3, D.Late } })
	elseif moment == "Top" then
		if state.topT ~= nil then
			return
		end
		state.topT = now
		hit(state, "Top", nil, cfg.Flash.TopHold)
		plan(state.screen, now, { { 0, S.Top }, { S.TopSettleTime, S.TopSettle, "quadOut" }, { S.HoldAt, S.Hold, "sine" } })
		local O = cam.Orbit
		plan(state.speed, now, { { O.TopRamp, O.TopTo } })
		plan(state.elevation, now, { { 0.3, cam.Elevation.End, "sine" } })
		plan(state.dim, now, { { 0, 0 } }) -- rendu d'un coup
	elseif moment == "Explode" then
		state.exploded = true
	elseif moment == "Land" then
		if state.landT ~= nil then
			return
		end
		state.landT = now
		plan(state.dim, now, { { 0, 0 } })
	else
		return
	end
	note(state, moment)
end

-- Évènement des étapes du poids (Reveal/RevealGrow, OnEvent).
function UnboxCinema.Event(state: State, kind: string, step: number, tint: Color3?)
	if state.destroyed or state.topT ~= nil then
		return
	end
	local cfg = state.cfg
	local cam = cfg.Camera
	local S = cam.Screen
	local now = state.t
	if (kind == "Flash" or kind == "Step") and state.v2 and state.burstT == nil then
		-- L-843 : étape de la montée sur la caisse : c'est la caisse qui pulse à l'écran (pic StepPeak, puis retour).
		local base = cfg.V2.Crate.Screen
		plan(state.crateScreen, now, { { S.StepPeakAt, base * S.StepPeak, "quadOut" }, { S.StepPeakAt + S.StepBack, base, "sine" } })
		if kind == "Flash" then
			hit(state, "Step", tint or state.opts.WeightColor, nil)
		end
	elseif kind == "Flash" or kind == "Step" then
		state.steps += 1
		local rest = S.StepRest
		local index = math.clamp(if step > 0 then step else state.steps, 1, #rest)
		local nextRest = rest[math.min(index + 1, #rest)]
		plan(state.screen, now, { { S.StepPeakAt, rest[index] * S.StepPeak, "quadOut" }, { S.StepPeakAt + S.StepBack, nextRest, "sine" } })
		if state.steps == 1 then
			local growT = state.growT or now
			local left = math.max(growT + state.window - now, 0.3)
			plan(state.elevation, now, { { left, cam.Elevation.End, "sine" } })
		end
		if kind == "Flash" then
			hit(state, "Step", tint or state.opts.WeightColor, nil)
		end
	elseif kind == "Milestone" then
		flash(state, cfg.Flash.Step, tint or state.opts.WeightColor, nil)
	elseif kind == "Side" then
		flash(state, cfg.Flash.Side, nil, nil)
	elseif kind == "Accent" then
		flash(state, cfg.Flash.Accent, nil, nil)
	else
		return
	end
	note(state, `{kind}:{step}`)
end

-- Cap de départ de l'orbite (radians, autour de l'objet), pris une fois par RevealController sur sa propre caméra.
function UnboxCinema.Azimuth(state: State): number?
	return state.azimuth
end

function UnboxCinema.SetAzimuth(state: State, azimuth: number)
	if state.azimuth == nil and azimuth == azimuth then
		state.azimuth = azimuth
	end
end

-- Magasin étroit (sondé par RevealController au début du défilement) : balayage borné.
function UnboxCinema.Tight(state: State)
	state.tight = true
end

-- Chaque image -------------------------------------------------------------------------------------------------------

local function shakeAt(state: State): (number, number)
	local v2 = state.v2
	local hz = if v2 then state.cfg.V2.Shake.Hz else state.cfg.Shake.Hz
	local y, roll = 0, 0
	for i = #state.shakes, 1, -1 do
		local s = state.shakes[i]
		local u = (state.t - s.t0) / s.dur
		if u >= 1 then
			table.remove(state.shakes, i)
			continue
		end
		-- L-843 : en V2, un sinus (plus de signal carré).
		local sign = if v2
			then math.sin(2 * math.pi * hz * (state.t - s.t0))
			elseif math.floor((state.t - s.t0) * hz) % 2 == 0 then 1
			else -1
		local k = (1 - u) * sign
		if math.abs(s.amp * k) > math.abs(y) then
			y = s.amp * k
			roll = s.roll * k
		end
	end
	return y, roll
end

local function bumpAt(state: State): number
	local total = 0
	for i = #state.bumps, 1, -1 do
		local b = state.bumps[i]
		local u = (state.t - b.t0) / b.dur
		if u >= 1 then
			table.remove(state.bumps, i)
			continue
		end
		total += b.amount * (1 - u) ^ 2
	end
	return total
end

local function flashAt(state: State): number
	local f = state.flash
	if f == nil then
		return 0
	end
	local d = state.t - f.t0
	if d <= f.hold then
		return f.a
	end
	local u = (d - f.hold) / f.fall
	if u >= 1 then
		state.flash = nil
		return 0
	end
	return f.a * (1 - u) ^ 2
end

-- Part d'entrée des barres (0 : hors de l'écran, 1 : posées).
local function barsIn(state: State): number
	local burstT = state.burstT
	if burstT == nil then
		return 0
	end
	local B = state.cfg.Bars
	local reduced = state.opts.Reduced
	local inn = if reduced then 1 else ease("quadOut", clamp01((state.t - burstT) / math.max(B.In, 1e-3)))
	local landT = state.landT
	if landT then
		local out = if reduced then 1 else ease("quadOut", clamp01((state.t - landT) / math.max(B.Out, 1e-3)))
		return inn * (1 - out)
	end
	return inn
end

local function setBar(element: GuiObject, thickness: number, roll: number, saved: Saved?)
	local visible = thickness > 1e-4
	if element.Visible ~= visible then
		element.Visible = visible
	end
	if not visible then
		return
	end
	if saved then
		element.Size = UDim2.new(saved.size.X.Scale, saved.size.X.Offset, thickness, 0)
	else
		element.Size = UDim2.new(element.Size.X.Scale, element.Size.X.Offset, thickness, 0)
		element.BackgroundTransparency = 0
	end
	element.Rotation = roll
end

local function stepUi(state: State, rollDeg: number)
	local ui = state.ui
	local f = flashAt(state)
	local flashEl = ui.flash
	if flashEl then
		local pulse = state.flash
		flashEl.Visible = f > 1e-3
		if f > 1e-3 and pulse then
			flashEl.BackgroundColor3 = pulse.color
			flashEl.BackgroundTransparency = 1 - f
		end
	end
	local B = state.cfg.Bars
	local k = barsIn(state)
	local extra = if k > 0 then bumpAt(state) else 0
	local top, bottom = ui.top, ui.bottom
	if top then
		setBar(top, (B.Top + extra) * k, rollDeg, ui.saved[top])
	end
	if bottom then
		setBar(bottom, (B.Bottom + extra) * k, rollDeg, ui.saved[bottom])
	end
	local rings = ui.rings
	if #rings > 0 then
		local level = math.clamp(valueAt(state.halo, state.t), 0, 0.99)
		local transparency = if level <= 1e-3 then 1 else (1 - level) ^ (1 / #rings)
		for _, ring in rings do
			ring.Visible = level > 1e-3
			ring.BackgroundTransparency = transparency
		end
	end
	-- Assombrissement : ColorCorrectionEffect sous la caméra, posé au premier besoin (jamais en LowEnd).
	local level = valueAt(state.dim, state.t)
	local D = state.cfg.Dim
	if level > 1e-3 and state.cc == nil and not state.opts.LowEnd and state.opts.Camera ~= nil then
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "UnboxCinemaDim"
		cc.Parent = state.opts.Camera
		state.cc = cc
	end
	local cc = state.cc
	if cc and cc:IsA("ColorCorrectionEffect") then
		local share = clamp01(level / math.max(D.Odds, 1e-3))
		cc.Enabled = level > 1e-3
		cc.Brightness = D.Brightness * share
		cc.TintColor = mix(WHITE, hex(D.Tint, WHITE), share)
	end
end

function UnboxCinema.Step(state: State, dt: number)
	if state.destroyed then
		return
	end
	local step = math.max(dt, 0)
	state.t += step
	if state.rollT ~= nil and state.landT == nil then
		local speed = valueAt(state.speed, state.t)
		if state.opts.Phone then
			speed *= state.cfg.Phone.Orbit
		end
		state.sweep += speed * step
	end
	local _, roll = shakeAt(state)
	local ok, err = pcall(function()
		stepUi(state, roll)
	end)
	if not ok then
		warn(`[UnboxCinema] écrans : {err}`)
		state.ui.rings = {}
	end
end

-- L-843 (V2) : le plan de la mise en scène dès le début (caisse cadrée en V2.Crate.In s), puis de la caisse à l'objet en
-- PushIn après l'éclatement ; orbite d'un seul sens bornée, aucune en magasin étroit ; secousse verticale seule.
local function shotV2(state: State): Shot
	local cfg = state.cfg
	local V2 = cfg.V2
	local weight, mix = 0, 0
	if not state.destroyed and not state.opts.Reduced and not state.exploded then
		weight = ease("cubic", clamp01(state.t / math.max(V2.Crate.In, 1e-3)))
		if state.burstT ~= nil and state.t >= state.pushStart then
			mix = ease("cubic", clamp01((state.t - state.pushStart) / math.max(state.pushTime, 1e-3)))
		end
		if state.crateCenter == nil then
			-- Caisse jamais vue : pas de plan avant l'éclatement, puis le rapprochement de la V1 (aucune coupure).
			weight = math.min(weight, if state.burstT ~= nil and state.t >= state.pushStart then mix else 0)
		end
	end
	local sweep = 0
	local limit = V2.OrbitMax
	if not state.tight and limit > 0 then
		sweep = limit * (1 - math.exp(-math.max(state.sweep, 0) / limit)) -- monte en douceur vers limit, jamais de retour
	end
	local y = 0
	if not state.destroyed then
		y = shakeAt(state)
	end
	return {
		Weight = weight,
		Sweep = sweep,
		Elevation = valueAt(state.elevation, state.t),
		Screen = math.max(valueAt(state.screen, state.t), 0.02), -- l'objet ; la caisse : UnboxCinema.Crate
		Aim = valueAt(state.aim, state.t),
		ShakeX = 0,
		ShakeY = y,
		Mix = mix,
	}
end

function UnboxCinema.Shot(state: State): Shot
	if state.v2 then
		return shotV2(state)
	end
	local cfg = state.cfg
	local weight = 0
	if not state.destroyed and not state.opts.Reduced and not state.exploded and state.t >= state.pushStart then
		weight = ease("cubic", clamp01((state.t - state.pushStart) / math.max(state.pushTime, 1e-3)))
	end
	local sweep = state.sweep
	local limit = cfg.Camera.OrbitMaxDeg
	if state.tight and limit > 0 then
		sweep = limit * math.sin(sweep / limit) -- aller-retour en douceur autour du cap de départ
	end
	local y = 0
	if not state.destroyed then
		y = shakeAt(state)
	end
	return {
		Weight = weight,
		Sweep = sweep,
		Elevation = valueAt(state.elevation, state.t),
		Screen = math.max(valueAt(state.screen, state.t), 0.02),
		Aim = valueAt(state.aim, state.t),
		ShakeX = y * cfg.Shake.Across,
		ShakeY = y,
		Mix = 1,
	}
end

-- L-843 (V2) : distance (studs) de la caméra au centre visé pour tenir `ref` studs à la part `screen` de la hauteur de
-- l'écran (champ de vision Camera.Fov) ; plus loin si `height` (la hauteur montrée) dépasse V2.ScreenMax de l'écran ;
-- toujours dans [V2.Distance.Min, V2.Distance.Max].
function UnboxCinema.Distance(state: State, ref: number, screen: number, height: number): number
	local cfg = state.cfg
	local V2 = cfg.V2
	local twoTan = 2 * math.tan(math.rad(cfg.Camera.Fov) / 2)
	local want = math.max(ref, 0) / (twoTan * math.max(screen, 0.02))
	local fit = math.max(height, 0) / (twoTan * math.max(V2.ScreenMax, 0.02))
	return math.clamp(math.max(want, fit), V2.Distance.Min, V2.Distance.Max)
end

-- L-843 (V2) : la caisse montrée (centre, hauteur en studs), donnée par RevealController à chaque image avant
-- l'éclatement ; ignoré ensuite (le dernier cadrage de la caisse sert de départ au passage vers l'objet).
function UnboxCinema.SetCrate(state: State, center: Vector3, height: number)
	if state.destroyed or state.burstT ~= nil or height ~= height or height <= 0 then
		return
	end
	state.crateCenter = center
	state.crateHeight = height
	if state.crateRef == nil then
		state.crateRef = height
	end
end

-- L-843 (V2) : centre et distance du cadrage de la caisse (nil : la caisse n'a pas encore été vue).
function UnboxCinema.Crate(state: State): (Vector3?, number)
	local center = state.crateCenter
	if center == nil then
		return nil, 0
	end
	local screen = math.max(valueAt(state.crateScreen, state.t), 0.02)
	return center, UnboxCinema.Distance(state, state.crateRef or state.crateHeight, screen, state.crateHeight)
end

-- Fin -----------------------------------------------------------------------------------------------------------------

function UnboxCinema.Destroy(state: State)
	if state.destroyed then
		return
	end
	state.destroyed = true
	state.shakes = {}
	state.bumps = {}
	state.flash = nil
	local ui = state.ui
	for element, saved in ui.saved do
		pcall(function()
			element.Visible = saved.visible
			element.BackgroundTransparency = saved.transparency
			element.BackgroundColor3 = saved.color
			element.Size = saved.size
			element.Rotation = saved.rotation
		end)
	end
	table.clear(ui.saved)
	local enabled = ui.enabled
	if enabled then
		ui.enabled = nil
		pcall(function()
			enabled.Enabled = false
		end)
	end
	for _, inst in ui.made do
		pcall(function()
			inst:Destroy()
		end)
	end
	table.clear(ui.made)
	ui.rings = {}
	ui.flash = nil
	ui.top = nil
	ui.bottom = nil
	ui.screen = nil
	local cc = state.cc
	if cc then
		state.cc = nil
		pcall(function()
			cc:Destroy()
		end)
	end
	note(state, "Destroy")
end

function UnboxCinema.GetState(state: State): { [string]: any }
	local shot = UnboxCinema.Shot(state)
	local ui = state.ui
	return {
		Destroyed = state.destroyed,
		Moments = table.clone(state.moments),
		Weight = shot.Weight,
		Sweep = shot.Sweep,
		Elevation = shot.Elevation,
		Screen = shot.Screen,
		Aim = shot.Aim,
		Shake = shot.ShakeY,
		Flash = if state.destroyed then 0 else flashAt(state),
		Bars = if state.destroyed then 0 else barsIn(state),
		Halo = valueAt(state.halo, state.t),
		Dim = valueAt(state.dim, state.t),
		Tight = state.tight,
		Sources = table.clone(ui.source),
		Made = #ui.made,
		PushStart = state.pushStart,
		PushTime = state.pushTime,
		V2 = state.v2, -- L-843
		Mix = shot.Mix,
		Rings = #ui.rings,
	}
end

return UnboxCinema
