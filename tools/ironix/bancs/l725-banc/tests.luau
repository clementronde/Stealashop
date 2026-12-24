-- Banc l725 (10/12, L-725) : séquence d'ouverture de Clément derrière Features.UnboxOpenSequence / UnboxOpenSequenceDev.
-- SOURCES[chemin] = texte (sans \r), VERBOSE : posés par run.sh. En-tête (check, src, body, config) repris du banc a593.

local checks, fails = 0, 0

local function check(cond: any, label: string)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label)
	end
end

local function near(a: any, b: number, eps: number?): boolean
	return type(a) == "number" and math.abs(a - b) <= (eps or 1e-6)
end

local function src(name: string): string
	local s = SOURCES[name]
	assert(type(s) == "string", "source absente : " .. name)
	return s
end

local function has(name: string, needle: string): boolean
	return string.find(src(name), needle, 1, true) ~= nil
end

local function at(name: string, needle: string): number
	local a = string.find(src(name), needle, 1, true)
	return a or -1
end

local function body(name: string, header: string): string
	local s = src(name)
	local a = string.find(s, header, 1, true)
	assert(a ~= nil, header .. " absent de " .. name)
	local b = string.find(s, "\nend\n", a, true)
	assert(b ~= nil, "fin de " .. header .. " introuvable dans " .. name)
	return string.sub(s, a :: number, (b :: number) + 4)
end

local VM = {}
local function v(x: number, y: number, z: number): any
	return setmetatable({ X = x, Y = y, Z = z }, VM)
end
VM.__index = function(a, k)
	if k == "Magnitude" then
		return math.sqrt(a.X * a.X + a.Y * a.Y + a.Z * a.Z)
	end
	return nil
end
VM.__add = function(a, b)
	return v(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
VM.__sub = function(a, b)
	return v(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
VM.__unm = function(a)
	return v(-a.X, -a.Y, -a.Z)
end
VM.__mul = function(a, b)
	if type(a) == "number" then
		return v(a * b.X, a * b.Y, a * b.Z)
	elseif type(b) == "number" then
		return v(a.X * b, a.Y * b, a.Z * b)
	end
	return v(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
Vector3 = { new = v, zero = v(0, 0, 0) }
local CM = {}
local function cf(p: any): any
	return setmetatable({ Position = p }, CM)
end
CM.__add = function(a, b)
	return cf(a.Position + b)
end
CFrame = { new = cf }
local function color(...: any): any
	return { ... }
end
Color3 = { fromHex = color, new = color, fromRGB = color }

------------------------------------------------------------------------------
-- Vrais modules de Config (faux script.Parent)
------------------------------------------------------------------------------

local DEEP = (assert(loadstring(src("shared/Config/DeepFreeze.luau"), "DeepFreeze")) :: any)()
local loaded: { [string]: any } = { DeepFreeze = DEEP }

local function config(name: string): any
	local chunk = assert(loadstring("local script, require = ...\n" .. src("shared/Config/" .. name .. ".luau"), name)) :: any
	local parent = {}
	setmetatable(parent, {
		__index = function(_, key)
			if key == "FindFirstChild" then
				return function(): any
					return nil
				end
			end
			return key
		end,
	})
	return chunk({ Parent = parent }, function(x: any): any
		if loaded[x] == nil then
			loaded[x] = config(x)
		end
		return loaded[x]
	end)
end

local Rarities = config("Rarities")
local Features = config("Features")
local Live = config("LiveFeatures")
local RevealCfg = config("Reveal")
local UnboxCfg = config("Unbox")
loaded.Rarities = Rarities
local New = UnboxCfg.New
local Vfx = UnboxCfg.RevealVfx
-- L-1034 (24/12) : le contrat lit les coups des 14 armes neuves dans Config/Tools.
local Anims = (assert(loadstring("local script, require = ...\n" .. src("shared/Contract/Animations.luau"), "Animations")) :: any)({
	Parent = { Parent = { FindFirstChild = function(): any
		return { FindFirstChild = function(_, name): any return name end }
	end } },
}, config)

local U = "client/Controllers/Reveal/Unbox.luau"
local PLAN = "shared/UnboxPlan.luau"

------------------------------------------------------------------------------
-- 1. Interrupteur, contrat, réglages
------------------------------------------------------------------------------

check(Features.UnboxOpenSequence == false and Features.UnboxOpenSequenceDev == true, "F1 UnboxOpenSequence : PROD coupé, DEV allumé")
check(has("shared/Config/Features.luau", "Tu les mets de côté. Juste, il nous faut une\n\t-- animation où le mec ouvre le colis"),
	"F2 bloc de Features avec les mots de Clément")
check(Live.Hot.UnboxOpenSequence == true and Live.Hot.UnboxOpenSequenceDev == true, "F3 LiveFeatures.Hot : lu à chaque ouverture")
local function anim(name: string): any
	for _, a in Anims.Player do
		if a.Name == name then
			return a
		end
	end
	return nil
end
local open = anim("Unbox_Open")
check(open and open.Loop == false and open.Priority == "Action" and open.Marker == "Impact" and not open.UpperBodyOnly,
	"K1 contrat Unbox_Open : corps entier, Action, sans boucle, marqueur Impact")
local tools = { "Unbox_Hammer", "Unbox_Saw", "Unbox_Crowbar", "Unbox_Drill", "Unbox_Kick", "Unbox_Search", "Unbox_Inspect", "Unbox_ChargeBrace", "Unbox_ChargeHold", "Unbox_Burst" }
local kept = true
for _, name in tools do
	kept = kept and anim(name) ~= nil
end
check(kept, "K2 animations d'outils et de la charge gardées au contrat (mises de côté, pas supprimées)")
local count = 0
for _ in Anims.Player do
	count += 1
end
check(has("shared/Contract/Animations.luau", `-- {count} animations du joueur`), `K3 total du contrat à jour dans son commentaire ({count})`)
local OS = New.OpenSequence
check(type(OS) == "table" and OS.Action.Anim == "Unbox_Open" and OS.Action.Id == "Open" and near(OS.Action.Duration, 40 / 30)
	and #OS.Action.Impacts == 1 and near(OS.Action.Impacts[1] * OS.Action.Duration, 20 / 30) and OS.Action.Tool == nil,
	"C1 repli d'Unbox_Open : 1,333 s, Impact à l'image 20 (0,667 s), sans outil (ANIM-003)")
local inActions = false
for _, a in New.Actions do
	inActions = inActions or a.Id == "Open"
end
check(not inActions and #New.Actions == 7, "C2 New.Actions inchangées (Open n'y est pas : jamais tirée par le serveur)")

------------------------------------------------------------------------------
-- 2. Shared/UnboxPlan, coupé et allumé
------------------------------------------------------------------------------

local function override(base: any, key: string, value: any): any
	return setmetatable({}, { __index = function(_, k)
		if k == key then
			return value
		end
		return base[k]
	end })
end
local function loadPlan(features: any, isDev: boolean): any
	local mods = { Unbox = UnboxCfg, Rarities = Rarities, Reveal = RevealCfg, Formulas = {}, Features = features, ProductIds = { IsDev = isDev } }
	local Config = { WaitForChild = function(_, n: string): string
		return n
	end }
	local parent = { WaitForChild = function(): any
		return Config
	end, FindFirstChild = function(): any
		return nil
	end }
	local chunk = assert(loadstring("local script, require = ...\n" .. src(PLAN), "UnboxPlan")) :: any
	return chunk({ Parent = parent }, function(x: any): any
		local m = mods[x]
		if m == nil then
			error("module absent : " .. tostring(x))
		end
		return m
	end)
end
local Off = loadPlan(Features, false) -- jeu PROD
local On = loadPlan(Features, true) -- jeu DEV
local NoSeq = loadPlan(override(Features, "UnboxOpenSequenceDev", false), true) -- jeu DEV, séquence coupée
local ProdOn = loadPlan(override(Features, "UnboxOpenSequence", true), false) -- jeu PROD, interrupteur rallumé à chaud
check(Off.openSequence() == false and On.openSequence() == true and NoSeq.openSequence() == false, "P1 openSequence : PROD coupé, DEV allumé")
check(On.openAction() == OS.Action, "P2 openAction : la Config telle quelle")
check(On.swellStages(3) == 3 and On.swellStages(7) == 7 and On.swellStages(12) == Vfx.Steps and On.swellStages(0) == 1,
	"P3 étapes : une par action, au plus RevealVfx.Steps (7), au moins 1")
check(near(On.swellGap(), Vfx.StepGap / New.ActionSpeed), "P4 écart des étapes : RevealVfx.StepGap (rythme de VFX-005)")

local TEXT = "Saw:Common,Drill:Uncommon,Kick:Rare,Hammer:Rare|37|8.00"
local plan = On.parse(TEXT)
check(plan ~= nil and #plan.Steps == 4 and plan.Luck == 8, "P5 plan relu")
local stepsOk = On.swellStep(plan, 1, 4) == 1 and On.swellStep(plan, 4, 4) == 4
local long = On.parse("Saw:Common,Drill:Common,Kick:Uncommon,Saw:Uncommon,Kick:Rare,Drill:Rare,Saw:Epic,Kick:Epic,Drill:Epic,Hammer:Epic|9")
local mono, last = true, 0
for i = 1, 7 do
	local k = On.swellStep(long, i, 7)
	mono = mono and k > last
	last = k
end
check(stepsOk and mono and last == 10 and On.swellStep(long, 0, 7) == 1, "P6 actions réparties sur les étapes, la dernière étape montre la dernière action")
check(On.swellUpgrades(plan) == 2 and On.swellUpgrades(long) == 3 and On.swellUpgrades(On.parse("Saw:Rare,Hammer:Rare|2")) == 0,
	"P7 améliorations comptées (la taille annoncée en prend UpgradeGrow chacune)")
local lucks = {}
for i = 0, 4 do
	lucks[i] = On.swellLuck(plan, i, 4)
end
check(near(lucks[0], 1) and near(lucks[4], 8) and lucks[1] > lucks[0] and lucks[2] > lucks[1] and lucks[3] > lucks[2] and near(lucks[2], 8 ^ 0.5),
	"P8 luck : de ×1 à la luck du plan, d'un facteur égal à chaque étape")
-- Même arrivée qu'avant (compteur L-567) : sans et avec gains des coups.
local function impactsOf(moves: any): number
	local n = 0
	for i = 1, #moves - 1 do
		n += #moves[i].Action.Impacts
	end
	return n
end
local hitsPlan = On.parse("Saw:Common,Drill:Common,Kick:Common,Hammer:Common|3|1.50|1121")
local mOld = NoSeq.moves(plan, false, false, true)
local mHits = NoSeq.moves(hitsPlan, false, false, true)
local arrivalOld = NoSeq.luckClimb(plan, mOld, 1, impactsOf(mOld))
local arrivalHitsOld = NoSeq.luckClimb(hitsPlan, mHits, 1.5, impactsOf(mHits))
check(near(On.swellLuck(plan, 4, 4), arrivalOld, 1e-9) and near(On.swellLuck(hitsPlan, 4, 4), arrivalHitsOld, 1e-9)
	and near(On.swellLuck(hitsPlan, 0, 4), 1.5, 1e-9),
	`P9 même valeur finale du compteur qu'avant ({arrivalOld}, {arrivalHitsOld}) ; avec gains : de la base`)

-- Échelle du colis : 1 au départ, un cran par étape avec rebond, la taille annoncée à la fin.
local B = New.GrowBounce
local gap = On.swellGap()
local target = 1.16 ^ 2 * 1.5
check(near(On.swellScale(target, 0, 4, gap, B), 1) and near(On.swellScale(target, -1, 4, gap, B), 1), "S1 échelle 1 au début de la croissance")
check(near(On.swellScale(target, 4 * gap, 4, gap, B), target) and near(On.swellScale(target, 99, 4, gap, B), target), "S2 taille annoncée à la fin")
local notchOk = true
for i = 1, 4 do
	local endOf = On.swellScale(target, i * gap - 1e-9, 4, gap, B)
	local mid = On.swellScale(target, (i - 0.5) * gap, 4, gap, B)
	local notch = target ^ (i / 4)
	notchOk = notchOk and near(endOf, notch, 1e-6) and near(mid, notch * B, 1e-6)
end
check(notchOk, "S3 chaque étape : cran × GrowBounce à mi-étape, puis le cran")
check(near(On.swellScale(1, 0.4 * gap, 3, gap, B) , 1 + (B - 1) * (1 - math.cos(math.pi * 0.8)) / 2, 1e-9),
	"S4 colis qui ne grandit pas (petit objet) : il s'excite quand même (rebond)")

-- Plafonds : coupé (PROD) identiques ; allumé : jamais en dessous de l'ouverture d'avant, ni de la séquence.
local equalOff, aboveOld, aboveSeq = true, true, true
for _, rarity in { "Common", "Rare", "Legendary", "Secret", "Divine" } do
	for _, n in { 1, 3, 7, 12 } do
		local lOn = On.longest(rarity, "Small", n)
		local lOld = NoSeq.longest(rarity, "Small", n)
		equalOff = equalOff and ProdOn.openSequence() and ProdOn.longest(rarity, "Small", n) >= Off.longest(rarity, "Small", n) - 1e-9 and (n < 3 or near(ProdOn.longest(rarity, "Small", n), Off.longest(rarity, "Small", n)))
		aboveOld = aboveOld and lOn >= lOld - 1e-9
		local steps = {}
		for i = 1, n do
			steps[i] = { Action = New.Actions[1], Rarity = rarity }
		end
		local seqReveal = On.sequenceRevealAt({ Steps = steps, Odds = 2 }, rarity)
		aboveSeq = aboveSeq and lOn > seqReveal + On.tailTime("Small") + (OS.Action.Duration * (New.ActionMaxFactor - OS.Action.Impacts[1])) - 1e-6
	end
end
check(equalOff, "M1 PROD : plafonds inchangés ; allumé à chaud en PROD, jamais plus bas")
check(aboveOld, "M2 DEV : plafond jamais sous celui de l'ouverture d'avant (repli sans Unbox_Open)")
check(aboveSeq, "M3 DEV : plafond au-dessus de la séquence la plus lente (Unbox_Open coupée à ActionMaxFactor)")
check(near(On.longest("Rare", "Small", 5), NoSeq.longest("Rare", "Small", 5)), "M4 DEV, plan ordinaire : plafond de l'ouverture d'avant (plus longue)")
check(near(On.sequenceRevealAt(plan, "Rare"), New.Intro + 20 / 30 + 4 * gap + New.BurstHold + (Rarities.ById.Rare.Order - 1) * New.SilhouetteStep + New.Suspense + New.Overexpose, 1e-6),
	"M5 révélation de la séquence : Intro, Unbox_Open jusqu'à l'Impact, les étapes, puis la suite d'avant")

------------------------------------------------------------------------------
-- 3. Reveal/Unbox exécuté sur de faux objets (Unbox_Open, croissance, éclatement)
------------------------------------------------------------------------------

local blockA = at(U, "-- a593 (L-553, L-573 point 2 ; Features.UnboxV5) : charge et éclatement")
local blockB = at(U, "local function endAction(")
local swellA = at(U, "-- L-725 (Features.UnboxOpenSequence) : croissance du colis")
local swellB = at(U, "-- Moment fort de l'action en cours")
check(blockA > 0 and blockB > blockA and swellA > 0 and swellB > swellA, "U1 blocs v5 et L-725 trouvés")
local chunkText = body(U, "local function flat(")
	.. body(U, "local function finishGrow(")
	.. body(U, "local function luckShownOf(")
	.. body(U, "local function climbTo(")
	.. body(U, "local function rollLuck(")
	.. body(U, "local function tierAt(")
	.. body(U, "local function stepCounter(")
	.. body(U, "local function burstBoard(") -- L-941 : sorti de burst() sans changement (banc t2tuto)
	.. body(U, "local function burst(")
	.. string.sub(src(U), swellA, swellB - 1)
	.. body(U, "local function momentFort(")
	.. body(U, "local function onImpact(")
	.. string.sub(src(U), blockA, blockB - 1)
	.. body(U, "local function endAction(")
	.. body(U, "local function stepAction(")
	.. body(U, "local function openSequence(")
	.. "return { burst = burst, momentFort = momentFort, onImpact = onImpact, endAction = endAction, stepAction = stepAction, stepSwell = stepSwell, stepCounter = stepCounter, openSequence = openSequence }\n"

local function signal(): any
	local s = { list = {} }
	function s:Connect(fn)
		table.insert(self.list, fn)
		return { Disconnect = function() end }
	end
	function s:Fire()
		for _, fn in self.list do
			fn()
		end
	end
	return s
end
local function newTrack(name: string, length: number, markers: { [string]: number }): any
	local t = { Name = name, Length = length, Looped = false, TimePosition = 0, IsPlaying = false, Speed = 1, markers = markers,
		signals = {}, plays = {}, stops = {}, Stopped = signal() }
	function t:Play(fade)
		self.IsPlaying = true
		self.TimePosition = 0
		table.insert(self.plays, fade)
	end
	function t:Stop(fade)
		table.insert(self.stops, fade)
		if self.IsPlaying then
			self.IsPlaying = false
			self.Stopped:Fire()
		end
	end
	function t:AdjustSpeed(s)
		self.Speed = s
	end
	function t:GetMarkerReachedSignal(m)
		local s = self.signals[m] or signal()
		self.signals[m] = s
		return s
	end
	return t
end
local function advance(t: any, dt: number)
	if not t.IsPlaying then
		return
	end
	local from = t.TimePosition
	local to = from + dt * t.Speed
	for m, when in t.markers do
		if from < when and to >= when and t.signals[m] then
			t.signals[m]:Fire()
		end
	end
	if to >= t.Length then
		t.TimePosition = t.Length
		t.IsPlaying = false
		t.Stopped:Fire()
	else
		t.TimePosition = to
	end
end
local cache = {
	Unbox_Open = newTrack("Unbox_Open", 40 / 30, { Impact = 20 / 30 }),
	Unbox_Hammer = newTrack("Unbox_Hammer", 0.767, { Impact = 0.5 }),
	Unbox_ChargeBrace = newTrack("Unbox_ChargeBrace", 0.4, { Land = 0.2 }),
	Unbox_ChargeHold = newTrack("Unbox_ChargeHold", 0.5, {}),
	Unbox_Burst = newTrack("Unbox_Burst", 0.6, { Land = 0.2 }),
}

local root = { CFrame = cf(v(3, 3, 0)), Position = v(3, 3, 0) }
local rec: any = {}
local GROW_TARGET = 2
local warned = 0
local seqOn, animThere = true, true
local stubs: { [string]: any } = {
	New = New,
	V5 = New.V5,
	REACT = New.React,
	SOUNDS = New.Sounds,
	RevealConfig = RevealCfg,
	HUGE_SIZE = false,
	LuckTierStyle = false,
	ShelfLogic = nil,
	RarityVeil = { Play = function() end },
	spawnFx = function(state, name)
		table.insert(rec.fx, { name = name, t = rec.clock })
		return nil
	end,
	sound = function(state, name)
		if name then
			table.insert(rec.sounds, { name = name, t = rec.clock })
		end
		return nil
	end,
	startSound = function(state, name, stop)
		table.insert(rec.started, { name = name, stop = stop, t = rec.clock })
		return nil
	end,
	vfx = function(state, moment, rarity)
		table.insert(rec.vfx, { moment = moment, rarity = rarity, t = rec.clock })
	end,
	reactNow = function(state, kind)
		table.insert(rec.reacts, { kind = kind, t = rec.clock })
	end,
	stopSounds = function() end,
	stopRunFx = function() end,
	colorOf = function()
		return "couleur"
	end,
	boxTop = function()
		return v(0, 2, 0)
	end,
	hitPoint = function()
		return nil
	end,
	fxHasSmoke = function()
		return false
	end,
	dropBox = function()
		rec.boxDropped = rec.clock
	end,
	dropTool = function(state)
		state.tool = nil
	end,
	dropMark = function() end,
	showMark = function() end,
	showHits = function() end,
	rollOdds = function(state, target)
		table.insert(rec.odds, { value = target, t = rec.clock })
	end,
	showRarity = function(state, rarity)
		table.insert(rec.rarity, { rarity = rarity, t = rec.clock })
	end,
	swapBox = function(state, rarity)
		table.insert(rec.swaps, { rarity = rarity, t = rec.clock })
		return true
	end,
	flash = function() end,
	emitAll = function() end,
	layoutIcon = function() end,
	growTarget = function()
		return GROW_TARGET
	end,
	startGap = function(state)
		state.phase = "Gap"
	end,
	showOdds = function(state, value, display)
		state.odds = value
		if display ~= nil then
			table.insert(rec.shown, { value = display, t = rec.clock })
		end
	end,
	stopTrack = function(state, fade)
		local tr = state.track
		state.track = nil
		if tr then
			tr:Stop(fade)
		end
	end,
	characterOf = function()
		return nil
	end,
	rootOf = function()
		return root
	end,
	itemHalfWidth = function()
		return 0.5
	end,
	hasAnim = function(name)
		return animThere and name == "Unbox_Open"
	end,
	warn = function()
		warned += 1
	end,
	AnimPlayer = {
		playerFolder = function()
			return {}
		end,
		findAnimation = function()
			return nil
		end,
	},
	trackOf = function(_, animation)
		return cache[animation.Name]
	end,
}
local env = setmetatable({}, { __index = function(_, k)
	local s = stubs[k]
	if s ~= nil then
		return s
	end
	return (getfenv(0) :: any)[k]
end })
local DevPlan = setmetatable({}, { __index = function(_, k)
	if k == "openSequence" then
		return function()
			return seqOn
		end
	end
	return On[k]
end })
stubs.UnboxPlan = DevPlan
local fn = assert(loadstring(chunkText, "l725 Unbox")) :: any
setfenv(fn, env)
local F = fn()

-- Une scène de la séquence (comme Unbox.Begin avec seq) : une seule action, Unbox_Open, à la place Side.
local function newScene(text: string, opener: boolean): any
	local p = On.parse(text)
	local n = On.swellStages(#p.Steps)
	local final = On.swellLuck(p, n, n)
	local state: any = {
		ctx = { Opener = opener, Plan = p, Rarity = p.Steps[#p.Steps].Rarity, SizeClass = "Small", Id = "s", ItemId = "i" },
		phase = "Action", t = 0, events = {}, base = { Position = v(0, 0, 0) }, side = v(1, 0, 0), side0 = v(1, 0, 0),
		floor = { Position = v(0, 0, 0) }, moves = { { Action = On.openAction(), Place = "Side", Teleport = false } },
		index = 1, impacts = 0, strong = false, mode = if opener then "Anim" else "Fallback", track = nil, trackStopped = false,
		connections = {}, tier = p.Steps[1].Rarity, tool = nil, oddsLabel = { Visible = true, Text = "" }, rarityLabel = nil,
		upgradeLabel = nil, upgradeLeft = 0, tapes = {}, tierStyle = nil, luckShown = true, counter = true, odds = if p.Hits then p.Luck else 1,
		oddsT = -1, oddsTicks = 0, tickPop = -1, oddsPop = 1, oddsScale = nil, climbOn = false, climbP = 0, climbRate = 0,
		climbFrom = if p.Hits then p.Luck else 1, climbTo = final, climbEnd = final, climbShown = if p.Hits then p.Luck else 1,
		climbTime = n * On.swellGap(), counterHidden = false, hitOffset = 0, hitsShown = 0, hitImpacts = 0, spacing = false,
		endT = -1, endStage = 0, recoilLeft = 0, smoked = false, runFx = nil, destroyed = false, v5 = false, chargeTime = 0,
		v5Track = nil, v5Anim = nil, holdStarted = false, burstT = -1, backStepped = false, lands = 0, grown = false,
		growPending = 1, tierScale = 1, seq = true, swellCount = n, swellGap = On.swellGap(), swellIndex = 0,
	}
	if opener then
		-- Comme startAction : Unbox_Open jouée du début, son marqueur Impact branché sur onImpact.
		local tr = cache.Unbox_Open
		tr.signals = {}
		tr:Play(0.1)
		state.track = tr
		tr:GetMarkerReachedSignal("Impact"):Connect(function()
			if state.track == tr then
				F.onImpact(state)
			end
		end)
	end
	rec = { fx = {}, sounds = {}, started = {}, vfx = {}, reacts = {}, odds = {}, rarity = {}, swaps = {}, shown = {}, scales = {}, clock = 0, phases = {} }
	return state
end

local DT = 1 / 60
local function run(state: any, seconds: number)
	local lastPhase = state.phase
	for _ = 1, math.floor(seconds / DT) do
		rec.clock += DT
		for _, tr in cache do
			advance(tr, DT)
		end
		state.t += DT
		if state.phase == "Action" then
			F.stepAction(state, DT)
		elseif state.phase == "Swell" then
			F.stepSwell(state)
		end
		if state.counter then
			F.stepCounter(state, DT)
		end
		table.insert(rec.scales, { value = state.tierScale, t = rec.clock, phase = state.phase })
		if state.phase ~= lastPhase then
			table.insert(rec.phases, { phase = state.phase, t = rec.clock })
			lastPhase = state.phase
		end
	end
end
local function phaseAt(name: string): number?
	for _, e in rec.phases do
		if e.phase == name then
			return e.t
		end
	end
	return nil
end

-- Ouvreur, plan Rare de 4 actions (Commun → Peu commun → Rare), luck ×8.
local s = newScene(TEXT, true)
run(s, 6)
local swellAt, burstAt = phaseAt("Swell"), phaseAt("Burst")
check(swellAt ~= nil and near(swellAt :: number, 20 / 30, DT + 1e-9), `A1 la croissance commence au marqueur Impact d'Unbox_Open ({swellAt})`)
check(rec.reacts[1] and rec.reacts[1].kind == "Lid" and near(rec.reacts[1].t, swellAt :: number), "A2 le couvercle cède (réaction Lid) à l'Impact")
check(cache.Unbox_Open.IsPlaying == false and #cache.Unbox_Open.stops == 0 and cache.Unbox_Open.TimePosition >= 40 / 30 - 1e-9,
	"A3 l Impact ne coupe pas Unbox_Open : elle finit son geste pendant la croissance")
check(#cache.Unbox_ChargeBrace.plays == 0 and #cache.Unbox_ChargeHold.plays == 0 and #cache.Unbox_Burst.plays == 0 and #cache.Unbox_Hammer.plays == 0,
	"A4 ni masse, ni charge, ni Burst : une seule animation")
check(burstAt ~= nil and near((burstAt :: number) - (swellAt :: number), 4 * gap, 2 * DT + 1e-9), `A5 éclatement après les 4 étapes ({burstAt})`)
check(table.find(s.events, "Burst") ~= nil and rec.boxDropped ~= nil and near(rec.boxDropped, burstAt :: number), "A6 évènement Burst et colis ouvert à la fin de la croissance")
check(#rec.swaps == 2 and rec.swaps[1].rarity == "Uncommon" and rec.swaps[2].rarity == "Rare"
	and near(rec.swaps[1].t - (swellAt :: number), gap, 2 * DT) and near(rec.swaps[2].t - (swellAt :: number), 2 * gap, 2 * DT),
	"A7 le colis monte d'une rareté aux étapes 2 et 3 (BOX_ de la rareté)")
local tiers = 0
for _, e in rec.vfx do
	if e.moment == "Tier" then
		tiers += 1
	end
end
check(tiers == 2 and #rec.rarity == 2, "A8 colonne de couleur de L-706 (ctx.Vfx « Tier ») à chaque montée de rareté")
local upgradeSounds = 0
for _, e in rec.sounds do
	if e.name == New.UpgradeSound then
		upgradeSounds += 1
	end
end
check(upgradeSounds == 2, "A9 note du palier à chaque montée")
local prev, rising, peak, start = nil, true, 0, nil
local lastSwell = nil
for _, e in rec.scales do
	if e.phase == "Swell" then
		start = start or e.value
		peak = math.max(peak, e.value)
		lastSwell = e.value
	end
end
check(start ~= nil and start < 1.2 and near(s.tierScale, GROW_TARGET) and s.grown == true and peak <= GROW_TARGET * New.GrowBounce + 1e-6
	and peak > GROW_TARGET, `A10 colis : de sa taille de rayon à la taille annoncée, rebond à chaque cran ({start} → {s.tierScale}, pic {peak})`)
check(near(s.growPending, 1) and lastSwell ~= nil, "A11 taille annoncée atteinte (finishGrow)")
-- Compteur : seule la luck monte pendant la croissance, sans jamais redescendre, jusqu'à la même arrivée, juste avant l'éclatement.
local lastShown, lastShownT, mono2, firstT = nil, nil, true, nil
for _, e in rec.shown do
	if lastShown then
		mono2 = mono2 and e.value >= lastShown - 1e-9
	end
	firstT = firstT or e.t
	lastShown, lastShownT = e.value, e.t
end
check(mono2 and near(lastShown, 8, 1e-9), `A12 compteur « ×N LUCK » : montée sans redescente jusqu'à ×8 ({lastShown})`)
check(firstT ~= nil and firstT >= (swellAt :: number) - 1e-9 and lastShownT ~= nil and (lastShownT :: number) < (burstAt :: number)
	and (lastShownT :: number) >= (swellAt :: number) + 4 * gap - DT - 1e-6,
	"A13 la luck monte de l'Impact à la fin de la dernière étape, l'éclatement vient juste après")
check(#rec.odds == 0, "A14 pas de cote « 1 IN N » pendant la croissance (seule la luck)")
check(s.counterHidden == true and s.luckShown == false, "A15 à l'ouverture, le compteur de luck laisse la place à la cote (comme avant)")
local rattle = rec.started[1]
check(rattle and rattle.name == New.Sounds.Rattle and rattle.stop == "Gap" and near(rattle.t, swellAt :: number), "A16 le colis tremble (Unbox_Rattle) pendant la croissance")

-- Spectateur (ou animation pas encore chargée) : repli codé, mêmes instants.
s = newScene(TEXT, false)
run(s, 6)
swellAt, burstAt = phaseAt("Swell"), phaseAt("Burst")
check(swellAt ~= nil and near(swellAt :: number, 20 / 30, DT + 1e-9) and burstAt ~= nil and near((burstAt :: number) - (swellAt :: number), 4 * gap, 2 * DT + 1e-9),
	"B1 repli : Impact à 0,667 s, éclatement après les étapes")

-- Plan Commun avec gains des coups (base ×1,5) : la luck part de la base et finit sur la même arrivée qu'avant.
s = newScene("Saw:Common,Drill:Common,Kick:Common,Hammer:Common|3|1.50|1121", true)
run(s, 6)
local lastH = rec.shown[#rec.shown]
check(lastH and near(lastH.value, arrivalHitsOld, 1e-9) and #rec.swaps == 0 and near(s.tierScale, GROW_TARGET),
	`B2 gains des coups : même arrivée qu'avant ({lastH and lastH.value}), pas de changement de rareté`)

-- Plan Légendaire de 10 actions : au plus 7 étapes.
s = newScene("Saw:Common,Drill:Common,Kick:Uncommon,Saw:Uncommon,Kick:Rare,Drill:Rare,Saw:Epic,Kick:Legendary,Drill:Legendary,Hammer:Legendary|9|20.00", false)
run(s, 9)
swellAt, burstAt = phaseAt("Swell"), phaseAt("Burst")
check(s.swellCount == 7 and burstAt ~= nil and near((burstAt :: number) - (swellAt :: number), 7 * gap, 2 * DT + 1e-9),
	"B3 plan long : 7 étapes (RevealVfx.Steps), 5,95 s de croissance")
check(rec.swaps[#rec.swaps].rarity == "Legendary" and s.tier == "Legendary", "B4 le colis finit à la rareté de la dernière action")

-- Coupé (seq = false), même code : la dernière action casse le colis à son moment fort, comme avant.
s = newScene("Hammer:Common|3|1.00", false)
s.seq = false
s.moves = { { Action = On.action("Hammer"), Place = "Side", Teleport = false } }
run(s, 2)
check(phaseAt("Swell") == nil and phaseAt("Burst") ~= nil and near(phaseAt("Burst") :: number, 0.6 * 0.7, DT + 1e-9),
	"O1 coupé : pas de croissance, éclatement au coup de la masse comme avant")

-- openSequence : interrupteur, scène de crochetage, animation absente (une ligne d'avertissement par session).
seqOn, animThere = true, true
check(F.openSequence({ Pick = nil }) == true and F.openSequence({ Pick = { Luck = 1 } }) == false, "Q1 allumé ; jamais la scène de crochetage")
seqOn = false
check(F.openSequence({}) == false, "Q2 coupé : l'ouverture d'avant")
seqOn, animThere = true, false
local a1 = F.openSequence({})
local a2 = F.openSequence({})
check(a1 == false and a2 == false and warned == 1, `Q3 Unbox_Open absente : l'ouverture d'avant, un seul avertissement ({warned})`)

------------------------------------------------------------------------------
-- 4. Branchements (textes)
------------------------------------------------------------------------------

local begin = body(U, "function Unbox.Begin(")
check(string.find(begin, "local seq = openSequence(ctx)", 1, true) ~= nil and string.find(begin, "if seq then\n\t\tv5 = false", 1, true) ~= nil,
	"T1 Begin : la séquence remplace la charge v5")
check(string.find(begin, "moves = if seq\n\t\t\tthen { { Action = UnboxPlan.openAction(), Place = \"Side\", Teleport = false } }", 1, true) ~= nil,
	"T2 Begin : une seule action, Unbox_Open, à la place Side")
check(string.find(begin, "grown = not (spacing and New.GrowAt == \"TopTeleport\") and not seq", 1, true) ~= nil and string.find(begin, "swellCount = if seq then UnboxPlan.swellStages(#ctx.Plan.Steps) else 0", 1, true) ~= nil,
	"T3 Begin : colis à sa taille de rayon jusqu'à la croissance, nombre d'étapes")
check(string.find(begin, "UnboxPlan.moves(ctx.Plan, false, false, true)", 1, true) ~= nil, "T4 Begin : sans la séquence, les actions d'avant")
local roll = body(U, "local function setupRoll(")
local blackAt = string.find(roll, "if state.seq then", 1, true)
check(blackAt ~= nil and string.find(roll, "blacken(model, BLACK, Enum.Material.SmoothPlastic)", blackAt, true) ~= nil
	and (string.find(roll, "state.rollModels[index] = model", 1, true) or 0) > (blackAt :: number), "T5 défilement en noir avec la séquence (l'objet gagné aussi)")
check(string.find(body(U, "local function stepGrow("), "if state.grown or state.seq then", 1, true) ~= nil, "T6 stepGrow : pas de grossissement d'avant avec la séquence")
check(has(U, "if index >= #state.moves and not state.seq then\n\t\tfinishGrow(state)"), "T7 startAction : le colis ne grossit pas avant l'Impact")
check(has(U, "if strikeFeel and not state.seq then") and has(U, "track:Play(if strikeFeel and not state.seq then"), "T8 Unbox_Open jouée telle quelle (pas d'arrêt sur image de coup)")
local step = body(U, "function Unbox.Step(")
check(string.find(step, "elseif phase == \"Swell\" then\n\t\tstepSwell(state)", 1, true) ~= nil, "T9 Unbox.Step : phase Swell")
local burstIn = body(U, "function Unbox.BurstIn(")
check(string.find(burstIn, "state.phase == \"Swell\"", 1, true) ~= nil and string.find(burstIn, "state.swellCount * state.swellGap - state.t", 1, true) ~= nil,
	"T10 BurstIn : la musique se coupe avant l'éclatement de la séquence aussi")
local pose = body(U, "local function poseBox(")
check(string.find(pose, "elseif state.phase == \"Swell\" then", 1, true) ~= nil, "T11 poseBox : le colis tremble de plus en plus pendant la croissance")
check(string.find(body(U, "local function buildBoard("), "arrival = UnboxPlan.swellLuck(plan, state.swellCount, state.swellCount)", 1, true) ~= nil,
	"T12 compteur v2 : arrivée et durée de la croissance")
check(has(PLAN, "if UnboxPlan.openSequence() then\n\t\t-- L-725"), "T13 plafonds du serveur et du client : la séquence comptée")

print(`banc l725 : {checks} vérification(s), {fails} échec(s)`)
