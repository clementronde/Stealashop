-- Banc l789 (12/12, L-789) : c'est la caisse qui grandit, pas l'objet (Features.RevealOnCrate / RevealOnCrateDev).
-- SOURCES[chemin] = texte (sans \r), VERBOSE : posés par run.sh. Faux objets repris des bancs l725 et revelgrow.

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
	assert(type(s) == "string" and #s > 10, "source absente : " .. name)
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

local function inside(text: string, needle: string): boolean
	return string.find(text, needle, 1, true) ~= nil
end

------------------------------------------------------------------------------
-- Faux Roblox minimal
------------------------------------------------------------------------------

local VM = {}
local function v(x: number?, y: number?, z: number?): any
	return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, VM)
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
Vector3 = { new = v, zero = v(0, 0, 0), one = v(1, 1, 1) }
local CM = {}
local function cf(p: any): any
	return setmetatable({ Position = p or v(0, 0, 0) }, CM)
end
CM.__add = function(a, b)
	return cf(a.Position + b)
end
CM.__mul = function(a, _)
	return a
end
CFrame = { new = function(p: any): any
	return cf(if type(p) == "table" then p else nil)
end, Angles = function(): any
	return cf(nil)
end, lookAt = function(p: any): any
	return cf(p)
end }
local function color(...: any): any
	return { ... }
end
Color3 = { fromHex = color, new = color, fromRGB = color }
local made: { any } = {}
Instance = {
	new = function(class: string): any
		local inst = { ClassName = class, Name = class, Scale = 1 }
		table.insert(made, inst)
		return inst
	end,
}

------------------------------------------------------------------------------
-- Vrais modules de Config (faux script.Parent)
------------------------------------------------------------------------------

local DEEP = (assert(loadstring(src("shared/Config/DeepFreeze.luau"), "DeepFreeze")) :: any)()
local loaded: { [string]: any } = { DeepFreeze = DEEP }

local function config(name: string): any
	local chunk = assert(loadstring("local script, require = ...\n" .. src("shared/Config/" .. name .. ".luau"), name)) :: any
	local parent = setmetatable({}, {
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
local C = UnboxCfg.Crate

local U = "client/Controllers/Reveal/Unbox.luau"
local RC = "client/Controllers/RevealController.luau"
local PLAN = "shared/UnboxPlan.luau"

------------------------------------------------------------------------------
-- 1. Interrupteur, réglages, contrat
------------------------------------------------------------------------------

check(Features.RevealOnCrate == false and Features.RevealOnCrateDev == false, "F1 RevealOnCrate en Réserve : coupé en PROD et au DEV (Cantin 17/12, cae6bbca)")
check(Live.Hot.RevealOnCrate == true and Live.Hot.RevealOnCrateDev == true, "F2 LiveFeatures.Hot : lu à chaque ouverture")
check(type(C) == "table" and C.Ratio > 0 and C.MaxScale > 1 and C.TinySide > 0 and C.Cut > 0 and C.Min > 0 and C.Max > C.Min
	and C.TopHold > 0 and C.PlainHold >= 0 and C.ItemGrow > 0 and C.Board == "BB_RevealCrate" and C.BoardLift > 0
	and type(C.White) == "table" and C.White.Max <= 1 and near(C.Mix.Weight + C.Mix.Size + C.Mix.Rarity, 1, 1e-9),
	"F3 Config/Unbox.Crate : seuil tout petit, échelle max, durées min et max, tenue, billboard, blanchiment")
check(C.Max <= Vfx.Steps * Vfx.StepGap + 0.1 and C.Min >= Vfx.StepGap, "F4 durées entre 1 et 7 étapes du poids (rythme de VFX-005)")
local uiText = src("shared/Contract/UI.luau")
local bbAt = string.find(uiText, 'Name = "BB_RevealCrate"', 1, true)
check(bbAt ~= nil and string.find(uiText, "Optional = true", bbAt, true) ~= nil
	and string.find(uiText, '{ Path = "Weight", Class = "TextLabel", Optional = true, Note = "le poids n\'est pas écrit sur le colis" }', bbAt, true) ~= nil
	and string.find(uiText, '{ Path = "SizeClass"', bbAt, true) ~= nil and string.find(uiText, '{ Path = "Odds"', bbAt, true) ~= nil,
	"F5 contrat UI : BB_RevealCrate facultatif (Weight, SizeClass, Odds, tous facultatifs)")

------------------------------------------------------------------------------
-- 2. Shared/UnboxPlan : calculs purs, coupé et allumé
------------------------------------------------------------------------------

local function override(base: any, key: string, value: any): any
	return setmetatable({}, { __index = function(_, k)
		if k == key then
			return value
		end
		return base[k]
	end })
end
local function loadPlan(features: any, isDev: boolean, unbox: any?): any
	local mods = { Unbox = unbox or UnboxCfg, Rarities = Rarities, Reveal = RevealCfg, Formulas = {}, Features = features, ProductIds = { IsDev = isDev } }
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
local DevOnly = override(Features, "RevealOnCrateDev", true) -- 23/12 : rallumé au DEV par le banc, la fonction est en Réserve
local Off = loadPlan(DevOnly, false) -- jeu PROD
local On = loadPlan(DevOnly, true) -- jeu DEV
local DevOff = loadPlan(Features, true) -- jeu DEV, fichier tel quel : coupé
local ProdOn = loadPlan(override(Features, "RevealOnCrate", true), false) -- jeu PROD, rallumé à chaud
local NoCfg = loadPlan(DevOnly, true, override(UnboxCfg, "Crate", nil)) -- réglages absents
check(Off.revealOnCrate() == false and On.revealOnCrate() == true and DevOff.revealOnCrate() == false and ProdOn.revealOnCrate() == true
	and NoCfg.revealOnCrate() == false, "P1 revealOnCrate : coupé en PROD, allumé par …Dev au DEV, rallumable en PROD ; réglages absents : coupé")

-- Taille : en proportion de l'objet, jamais plus petit, jamais au-dessus de MaxScale.
local t1, tiny1 = On.crateTarget(3, 3)
local t2 = On.crateTarget(6, 3)
local t3 = On.crateTarget(4.5, 3)
local t4 = On.crateTarget(500, 3)
local t5, tiny5 = On.crateTarget(2, 3)
check(near(t1, 1) and tiny1 == false and near(t2, 2 * C.Ratio) and near(t3, 1.5 * C.Ratio) and near(t4, C.MaxScale) and near(t5, 1) and tiny5 == false,
	`P2 taille visée = côté de l'objet × Ratio / hauteur du colis, entre ×1 et ×MaxScale ({t2}, {t3}, {t4})`)
local _, tinyA = On.crateTarget(C.TinySide * 0.5, 3)
local _, tinyB = On.crateTarget(C.TinySide, 3)
local tz, tinyZ = On.crateTarget(0, 3)
local tn, tinyN = On.crateTarget(0 / 0, 3)
check(tinyA == true and tinyB == false and near(tz, 1) and tinyZ == true and near(tn, 1) and tinyN == true,
	"P3 tout petit objet : sous TinySide studs (objet sans modèle : illisible, compté tout petit)")

-- Durée : selon le poids, la taille et la rareté ; un tout petit objet coupe.
local W = function(kg: number, side: number, rarity: string): number
	return On.crateWindow(kg, side, 3, rarity)
end
check(near(W(5000, C.TinySide * 0.5, "Secret"), C.Cut), `P4 tout petit objet : montée coupée à Cut ({C.Cut} s), même lourd et rare`)
check(near(W(1, 3, "Common"), C.Min) and near(W(1e6, 1000, "Divine"), C.Max), `P5 bornes : objet léger, à la taille du colis, Commun = Min ({C.Min} s) ; tout au plus haut = Max ({C.Max} s)`)
local wOk = W(2, 3, "Rare") < W(50, 3, "Rare") and W(50, 3, "Rare") < W(500, 3, "Rare") and near(W(5000, 3, "Rare"), W(50000, 3, "Rare"))
local sOk = W(50, 3, "Rare") < W(50, 4.5, "Rare") and W(50, 4.5, "Rare") < W(50, 7.5, "Rare") and near(W(50, 9, "Rare"), W(50, 90, "Rare"))
local rOk = W(50, 4.5, "Common") < W(50, 4.5, "Rare") and W(50, 4.5, "Rare") < W(50, 4.5, "Legendary") and W(50, 4.5, "Legendary") < W(50, 4.5, "Secret")
check(wOk and sOk and rOk, "P6 durée : plus longue avec le poids (jusqu'à HeavyKg), la taille (jusqu'à MaxScale) et la rareté")
local inRange = true
for _, kg in { 1, 3, 40, 999, 3140, 1e5 } do
	for _, side in { 1.5, 2, 3, 6, 50 } do
		for _, info in Rarities.List do
			local w = W(kg, side, info.Id)
			inRange = inRange and w >= C.Min - 1e-9 and w <= C.Max + 1e-9
		end
	end
end
check(inRange, "P7 durée toujours entre Min et Max (hors objet tout petit)")
check(near(On.crateHold(true, true), 0) and near(On.crateHold(false, true), C.TopHold) and near(On.crateHold(false, false), C.PlainHold),
	"P8 tenue de fin : 0 (tout petit), TopHold (classe de taille), PlainHold (sans)")
check(near(On.crateMax(), C.Max + math.max(C.TopHold, C.PlainHold)), "P9 plus longue montée = Max + tenue")
local w0 = On.crateWhite(0, nil)
local wHalf = On.crateWhite(0.5, nil)
local wEnd = On.crateWhite(1, nil)
local wPulse = On.crateWhite(0.5, 0)
local wFade = On.crateWhite(0.5, C.White.PulseTime + 0.01)
check(near(w0, 0) and near(wHalf, C.White.Base * 0.5) and near(wEnd, math.min(C.White.Base, C.White.Max)) and wPulse > wHalf
	and near(wFade, wHalf) and On.crateWhite(1, 0) <= C.White.Max + 1e-9, "P10 blanchiment : monte avec la montée, éclat à chaque étape, au plus Max")

-- Plafonds : coupé = inchangés ; allumé = jamais plus bas, et la montée la plus longue y tient.
local equal, above, fits = true, true, true
for _, rarity in { "Common", "Rare", "Legendary", "Secret", "Divine" } do
	for _, n in { 1, 2, 4, 7, 12 } do
		for _, class in { "Small", "Large", "Colossal" } do
			equal = equal and near(Off.longest(rarity, class, n), loadPlan(override(Features, "RevealOnCrate", false), false).longest(rarity, class, n))
				and near(DevOff.longest(rarity, class, n), On.longest(rarity, class, n)) == (DevOff.longest(rarity, class, n) >= On.longest(rarity, class, n) - 1e-9)
			above = above and On.longest(rarity, class, n) >= DevOff.longest(rarity, class, n) - 1e-9
			local open = On.actionLimit(On.openAction())
			fits = fits and On.longest(rarity, class, n) >= New.Intro + open + On.crateMax() + On.tailTime(class) - 1e-6
		end
	end
end
check(equal and above, "M1 plafonds : coupé, ceux d'avant ; allumé, jamais plus bas")
check(fits, "M2 allumé : la montée la plus longue (tenue comprise) tient dans le plafond du serveur et du client")
check(On.longest("Common", "Small", 1) > DevOff.longest("Common", "Small", 1) - 1e-9, "M3 plan court : plafond allongé s'il le faut")

------------------------------------------------------------------------------
-- 3. Reveal/Unbox exécuté sur de faux objets (croissance du colis, montée, tenue, éclatement)
------------------------------------------------------------------------------

local swellA = at(U, "-- L-725 (Features.UnboxOpenSequence) : croissance du colis")
local swellB = at(U, "-- Moment fort de l'action en cours")
check(swellA > 0 and swellB > swellA, "U0 bloc de croissance du colis trouvé")
local chunkText = body(U, "local function growTarget(")
	.. body(U, "local function finishGrow(")
	.. body(U, "local function crateHook(")
	.. body(U, "local function luckShownOf(")
	.. body(U, "local function climbTo(")
	.. body(U, "local function rollLuck(")
	.. body(U, "local function tierAt(")
	.. body(U, "local function stepCounter(")
	.. body(U, "local function burstBoard(") -- L-941 : sorti de burst() sans changement (banc t2tuto)
	.. body(U, "local function burst(")
	.. body(U, "local function poseBox(")
	.. string.sub(src(U), swellA, swellB - 1)
	.. body(U, "function Unbox.BurstIn(")
	.. body(U, "function Unbox.CrateView(")
	.. "return { stepSwell = stepSwell, startSwell = startSwell, poseBox = poseBox, stepCounter = stepCounter, growTarget = growTarget, BurstIn = Unbox.BurstIn, CrateView = Unbox.CrateView }\n"

local rec: any = {}
local stubs: { [string]: any } = {
	New = New,
	REACT = New.React,
	SOUNDS = New.Sounds,
	RevealConfig = RevealCfg,
	UP = v(0, 1, 0),
	OPEN_BOX_HEIGHT = 3,
	HUGE_SIZE = false,
	LuckTierStyle = false,
	ShelfLogic = nil,
	RarityVeil = { Play = function() end },
	Unbox = {},
	crateWarned = {},
	spawnFx = function()
		return nil
	end,
	sound = function()
		return nil
	end,
	startSound = function()
		return nil
	end,
	vfx = function(state, moment, rarity)
		table.insert(rec.vfx, { moment = moment, rarity = rarity, t = rec.clock })
	end,
	stopSounds = function() end,
	stopRunFx = function() end,
	colorOf = function()
		return "couleur"
	end,
	boxTop = function()
		return v(0, 2, 0)
	end,
	dropBox = function(state)
		rec.boxDropped = rec.clock
		state.box = nil
	end,
	dropMark = function() end,
	rollOdds = function() end,
	showRarity = function() end,
	swapBox = function()
		return false
	end,
	flash = function() end,
	layoutIcon = function() end,
	typeof = function(x: any): string
		return if getmetatable(x) == VM then "Vector3" else type(x)
	end,
	emitAll = function() end,
	reactNow = function() end,
	dropTool = function() end,
	showHits = function() end,
	hitPoint = function()
		return nil
	end,
	fxHasSmoke = function()
		return false
	end,
	scaleTo = function(_, scale)
		rec.scaled = scale
	end,
	showOdds = function(state, value, display)
		state.odds = value
		if display ~= nil then
			table.insert(rec.shown, { value = display, t = rec.clock })
		end
	end,
	warn = function(msg)
		table.insert(rec.warns, msg)
	end,
}
local env = setmetatable({}, { __index = function(_, k)
	local s = stubs[k]
	if s ~= nil then
		return s
	end
	return (getfenv(0) :: any)[k]
end })
stubs.UnboxPlan = On
local fn = assert(loadstring(chunkText, "l789 Unbox")) :: any
setfenv(fn, env)
local F = fn()

local function fakeBox(): any
	return {
		Name = "UnboxBox",
		PivotTo = function(self, frame)
			self.pivot = frame
		end,
		GetExtentsSize = function()
			return v(2, 3, 2)
		end,
	}
end

local TEXT = "Saw:Common,Drill:Uncommon,Kick:Rare,Hammer:Rare|37|8.00"
-- Une scène de la séquence arrivée à l'Impact d'Unbox_Open (comme Unbox.Begin avec seq, puis startSwell). `crate` : la
-- montée sur le colis (comme Begin avec ctx.Crate) ; nil : coupé.
local function newScene(crate: any?): any
	local p = On.parse(TEXT)
	local n = On.swellStages(#p.Steps)
	local final = On.swellLuck(p, n, n)
	rec = { vfx = {}, shown = {}, warns = {}, hooks = {}, poses = {}, restores = 0, clock = 0, phases = {}, scales = {} }
	local hooks = if crate
		then {
			Weight = 3140,
			Word = true,
			Begin = function(window)
				table.insert(rec.hooks, { name = "Begin", window = window, t = rec.clock })
			end,
			Top = function()
				table.insert(rec.hooks, { name = "Top", t = rec.clock })
			end,
			Restore = function()
				rec.restores += 1
			end,
			Pose = function(box, scale, progress)
				table.insert(rec.poses, { box = box, scale = scale, progress = progress, t = rec.clock })
			end,
		}
		else nil
	local state: any = {
		ctx = { Opener = true, Plan = p, Rarity = "Rare", SizeClass = "Small", Id = "s", ItemId = "i", Crate = hooks },
		phase = "Action", t = 0, events = {}, base = { Position = v(0, 0, 0) }, side = v(1, 0, 0), side0 = v(1, 0, 0),
		floor = cf(v(0, 0, 0)), home = cf(v(0, 0, 0)), index = 1, tier = p.Steps[1].Rarity, tapes = {}, upgradeLabel = nil,
		upgradeLeft = 0, luckShown = true, counter = true, odds = 1, oddsLabel = { Visible = true, Text = "" }, oddsT = -1,
		oddsTicks = 0, tickPop = -1, oddsPop = 1, climbOn = false, climbP = 0, climbRate = 0, climbFrom = 1, climbTo = final,
		climbEnd = final, climbShown = 1, climbTime = n * On.swellGap(), counterHidden = false, hitOffset = 0, hitsShown = 0,
		spacing = false, endT = -1, endStage = 0, recoilLeft = 0, smoked = false, destroyed = false, v5 = false, burstT = -1,
		grown = false, growPending = 1, tierScale = 1, seq = true, swellCount = n, swellGap = On.swellGap(), swellIndex = 0,
		box = fakeBox(), boxScale0 = 1, appliedScale = 1, boxHeight = 3, boxFit = nil, anchor = {}, react = nil, lid = nil,
		crate = crate,
	}
	if crate then
		state.swellGap = crate.window / math.max(n, 1) -- comme Unbox.Begin
	end
	return state
end

local DT = 1 / 60
local function run(state: any, seconds: number)
	local last = state.phase
	for _ = 1, math.floor(seconds / DT + 0.5) do
		rec.clock += DT
		state.t += DT
		if state.phase == "Swell" then
			F.stepSwell(state)
		end
		if state.counter then
			F.stepCounter(state, DT)
		end
		if state.box then
			F.poseBox(state, DT)
		end
		table.insert(rec.scales, { value = state.tierScale, t = rec.clock, phase = state.phase })
		if state.phase ~= last then
			table.insert(rec.phases, { phase = state.phase, t = rec.clock })
			last = state.phase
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
local function hooksNamed(name: string): { any }
	local out = {}
	for _, h in rec.hooks do
		if h.name == name then
			table.insert(out, h)
		end
	end
	return out
end

-- Allumé : objet de 7,5 studs (colis de 3 studs → ×2,5), 3 140 kg, Rare, avec une classe de taille.
local side = 7.5
local target = On.crateTarget(side, 3)
local window = On.crateWindow(3140, side, 3, "Rare")
local hold = On.crateHold(false, true)
local s = newScene({ target = target, window = window, hold = hold, tiny = false, side = side, topT = nil })
F.startSwell(s)
local begins = hooksNamed("Begin")
check(#begins == 1 and near(begins[1].window, window) and near(begins[1].t, 0), `U1 début de la croissance : la montée part sur le colis (Begin, {window} s)`)
check(near(s.swellCount * s.swellGap, window), "U2 les étapes de croissance du colis se partagent la durée de la montée")
check(near(F.growTarget(s), target) and near(target, 2.5 * C.Ratio), `U3 taille visée du colis : celle de l'objet ({target}), plus celle des améliorations`)
run(s, window - 0.2)
local midIn = F.BurstIn(s)
check(near(midIn, 0.2 + hold, DT * 2), `U4 BurstIn : fin de la montée + tenue ({midIn})`)
run(s, 0.2 + hold + 1)
local tops = hooksNamed("Top")
local burstAt = phaseAt("Burst")
check(#tops == 1 and near(tops[1].t, window, DT + 1e-9), `U5 fin de la montée : classe de taille et poids final sur le colis (Top à {tops[1] and tops[1].t})`)
check(burstAt ~= nil and near(burstAt :: number, window + hold, 2 * DT + 1e-9) and rec.boxDropped ~= nil,
	`U6 éclatement après la tenue ({burstAt} s = {window} + {hold})`)
check(near(s.tierScale, target) and s.grown == true, "U7 le colis finit à sa taille visée (finishGrow)")
local peak = 0
for _, e in rec.scales do
	if e.phase == "Swell" then
		peak = math.max(peak, e.value)
	end
end
check(peak > target and peak <= target * New.GrowBounce + 1e-6, `U8 croissance par crans avec rebond (pic {peak})`)
local mono, lastP, firstT, lastT, outside = true, -1, nil, nil, false
for _, e in rec.poses do
	mono = mono and e.progress >= lastP - 1e-9
	lastP = e.progress
	firstT = firstT or e.t
	lastT = e.t
	outside = outside or e.t > (burstAt :: number) + 1e-9
end
check(#rec.poses > 30 and mono and near(lastP, 1) and not outside and rec.poses[1].box ~= nil,
	"U9 chaque image de la croissance : Pose(colis, échelle, avancement de 0 à 1), jusqu'à l'éclatement, plus rien après")
check(rec.restores >= #rec.poses, "U10 Restore avant chaque pose du colis (le ressort ne se cumule pas)")
check(near(rec.shown[#rec.shown].value, 8, 1e-9) and rec.shown[#rec.shown].t <= window + 1e-6, "U11 la luck finit sa montée à la fin de la montée (même arrivée)")
check(#rec.warns == 0, "U12 aucun avertissement")
local box2 = fakeBox()
s.box = box2
s.destroyed = false
local cb, cfoot, ch, cw = F.CrateView(s)
check(cb == box2 and cfoot ~= nil and near(ch, 3 * target) and near(cw, 2), "U13 CrateView : colis, pied, hauteur et largeur montrées")
s.crate = nil
check(F.CrateView(s) == nil, "U14 CrateView : rien sans montée sur le colis")

-- Tout petit objet : montée coupée, pas de tenue.
local tinyWindow = On.crateWindow(5000, 1, 3, "Secret")
local tinyTarget, isTiny = On.crateTarget(1, 3)
s = newScene({ target = tinyTarget, window = tinyWindow, hold = On.crateHold(isTiny, false), tiny = isTiny, side = 1, topT = nil })
F.startSwell(s)
run(s, 3)
burstAt = phaseAt("Burst")
check(isTiny and near(tinyWindow, C.Cut) and burstAt ~= nil and near(burstAt :: number, C.Cut, 2 * DT + 1e-9) and #hooksNamed("Top") == 1,
	`U15 tout petit objet : la montée s'arrête tôt (éclatement à {burstAt} s), sans tenue`)
check(near(s.tierScale, 1), "U16 tout petit objet : le colis ne grandit pas (proportion de l'objet)")

-- Hook en erreur : l'ouverture continue, un seul avertissement.
s = newScene({ target = 2, window = 1.7, hold = 0.25, tiny = false, side = 6, topT = nil })
s.ctx.Crate.Pose = function()
	error("panne")
end
F.startSwell(s)
run(s, 3)
check(phaseAt("Burst") ~= nil and #rec.warns == 1, "U17 hook en erreur : l'ouverture va jusqu'à l'éclatement, un seul avertissement")

-- Coupé : la croissance de L-725 telle quelle (aucun hook, éclatement à n × écart, taille annoncée d'avant).
s = newScene(nil)
F.startSwell(s)
run(s, 6)
burstAt = phaseAt("Burst")
local gap = On.swellGap()
check(#rec.hooks == 0 and #rec.poses == 0 and rec.restores == 0, "O1 coupé : aucun appel de la montée sur le colis")
check(burstAt ~= nil and near(burstAt :: number, 4 * gap, 2 * DT + 1e-9) and near(F.BurstIn(s) or 0, 0),
	`O2 coupé : éclatement après les 4 étapes de L-725 ({burstAt} s)`)
check(near(s.tierScale, New.UpgradeGrow ^ 2), "O3 coupé : taille annoncée d'avant (UpgradeGrow par amélioration)")

------------------------------------------------------------------------------
-- 4. Reveal/RevealGrow : poids et classe de taille sur le colis, puis l'objet
------------------------------------------------------------------------------

local GrowPlan = (assert(loadstring(src("client/Controllers/Reveal/GrowPlan.luau"), "GrowPlan")) :: any)()
local RevealGrow = (assert(loadstring("local script, require = ...\n" .. src("client/Controllers/Reveal/RevealGrow.luau"), "RevealGrow")) :: any)(
	{ Parent = { WaitForChild = function()
		return "GrowPlan"
	end } },
	function(x: any): any
		assert(x == "GrowPlan", "require inattendu : " .. tostring(x))
		return GrowPlan
	end
)
local function label(name: string): any
	return {
		Name = name,
		Text = "",
		Visible = true,
		TextColor3 = nil,
		IsA = function(_, class: string)
			return class == "TextLabel" or class == "GuiObject"
		end,
		FindFirstChildOfClass = function()
			return nil
		end,
	}
end
local function board(): (any, any)
	local labels = { Weight = label("Weight"), Rarity = label("Rarity"), SizeClass = label("SizeClass") }
	return labels, { FindFirstChild = function(_, name: string)
		return labels[name]
	end }
end
local function model(): any
	local m = { calls = 0 }
	m.GetDescendants = function()
		m.calls += 1
		return {}
	end
	m.GetPivot = function()
		return cf(nil)
	end
	return m
end
local function fmt(kg: number): string
	return string.format("%d kg", math.floor(kg + 0.5))
end
local grow = RevealGrow.Begin({
	Config = Vfx,
	Templates = { FindFirstChild = function()
		return nil
	end },
	Folder = {},
	LowEnd = false,
	Reduced = false,
	Weight = 3140,
	Format = fmt,
	RarityColor = function()
		return nil
	end,
	SizeWord = "COLOSSAL!",
	View = nil,
})
local view = { Foot = v(0, 0, 0), Center = v(0, 1.5, 0), Width = 2, CameraPosition = v(0, 2, -7), Distance = 7 }
local crateLabels, crateBoard = board()
RevealGrow.Board(grow, crateBoard)
check(crateLabels.SizeClass.Visible == false and crateLabels.Weight.Text == fmt(1), "G1 BB_RevealCrate : poids de départ (1 kg), classe de taille cachée")
RevealGrow.Grow(grow, window)
local crate, item = model(), model()
local texts, monotone, lastKg = {}, true, 0
local t, itemPosed = 0, false
while t < window do
	RevealGrow.Restore(grow)
	RevealGrow.Pose(grow, crate, 2, v(1, 0, 0), 5)
	if not itemPosed and t > window / 2 and crate.calls > 0 then
		itemPosed = true
		RevealGrow.Pose(grow, item, 2, v(1, 0, 0), 5)
		RevealGrow.Pose(grow, crate, 2, v(1, 0, 0), 5)
	end
	RevealGrow.Step(grow, DT, view)
	t += DT
	local text = crateLabels.Weight.Text
	if texts[#texts] ~= text then
		table.insert(texts, text)
		local kg = tonumber(string.match(text, "^(%d+)")) or 0
		monotone = monotone and kg >= lastKg
		lastKg = kg
	end
end
check(#texts >= 3 and monotone, `G2 le poids monte par étapes sur le colis ({#texts} valeurs, jusqu'à {texts[#texts]})`)
check(crate.calls >= 2 and item.calls == 1, `G3 Pose : pièces relues quand le modèle change (colis {crate.calls}, objet {item.calls})`)
RevealGrow.Top(grow)
check(crateLabels.SizeClass.Visible == true and crateLabels.SizeClass.Text == "COLOSSAL!" and crateLabels.Weight.Text == fmt(3140),
	"G4 fin de la montée : COLOSSAL! et le poids final sur le colis")
local itemLabels, itemBoard = board()
itemLabels.Weight.Text = fmt(3140) -- comme showBoard (setText du poids du serveur)
RevealGrow.Board(grow, itemBoard)
check(itemLabels.Weight.Text == fmt(3140) and itemLabels.Weight.TextColor3 ~= nil, "G5 BB_Reveal de l'objet : poids final repeint (texte et couleur)")
check(itemLabels.SizeClass.Visible == false, "G6 BB_Reveal de l'objet : plus de classe de taille (elle était sur le colis)")
RevealGrow.Grow(grow, 2.6)
RevealGrow.Top(grow)
local st = RevealGrow.GetState(grow)
local grows = 0
for _, m in st.Moments do
	if m == "Grow" then
		grows += 1
	end
end
check(grows == 1 and st.Topped == true, "G7 marqueurs Grow et Top de l'objet : rien ne remonte (déjà fait sur le colis)")
local r1, sh = RevealGrow.Pose(grow, item, 2, v(1, 0, 0), 5)
check(r1 == 1 and sh.X == 0 and sh.Y == 0 and sh.Z == 0, "G8 l'objet ne fait plus de ressort après la montée")
RevealGrow.Destroy(grow)

------------------------------------------------------------------------------
-- 5. Branchements (textes)
------------------------------------------------------------------------------

local beginU = body(U, "function Unbox.Begin(")
check(inside(beginU, "if seq and crateCtx ~= nil then") and inside(beginU, "UnboxPlan.crateTarget(side, state.boxHeight)")
	and inside(beginU, "UnboxPlan.crateWindow(crateCtx.Weight, side, state.boxHeight, ctx.Rarity)")
	and inside(beginU, "state.swellGap = window / math.max(state.swellCount, 1)") and inside(beginU, "crate = nil,"),
	"T1 Unbox.Begin : montée prise avec la séquence seulement (taille, durée, écart des étapes)")
check(inside(beginU, "math.max(ctx.ItemFinalScale or ctx.ItemScale, 0)"), "T2 Unbox.Begin : taille FINALE de l'objet")
local rc = src(RC)
check(inside(rc, "scene.crateOn = scene.grow ~= nil and UnboxPlan ~= nil") and inside(rc, "(UnboxPlan.revealOnCrate :: any)() == true")
	and inside(rc, "scene.crateOn = scene.crateOn and state.crate ~= nil") and inside(rc, "if scene.unbox == nil then\n\t\tscene.crateOn = false"),
	"T3 RevealController : interrupteur lu au début de la scène, gardé seulement si Reveal/Unbox a pris la montée")
check(inside(rc, "Crate = if scene.crateOn\n\t\t\tthen {") and inside(rc, "crateBegin(scene, window)") and inside(rc, "crateTop(scene)")
	and inside(rc, "pcall(RevealGrow.Restore, scene.grow)") and inside(rc, "cratePose(scene, box, scale, progress)"), "T4 ctx.Crate : Begin, Top, Restore, Pose")
local cb2 = body(RC, "local function crateBegin(")
check(inside(cb2, "pcall(RevealGrow.Board, grow, board)") and inside(cb2, "pcall(RevealGrow.Grow, grow, window)")
	and inside(cb2, "cinemaOn(scene, \"Grow\", window)") and inside(cb2, "table.insert(scene.created, light)") and inside(cb2, "if box and not lowEnd() then")
	and at(RC, "light.Adornee = box -- jamais sans Adornee") < at(RC, "light.Parent = fxFolder()"),
	"T5 crateBegin : texte sur le colis, montée du poids, mise en scène, blanchiment (retiré à la fin de la scène)")
local cbd = body(RC, "local function crateBoard(")
check(inside(cbd, "table.insert(scene.created, board)") and inside(cbd, "boardTemplate()") and inside(cbd, "v0Board()")
	and inside(cbd, "\"ItemName\", \"Rarity\", \"Mutation\", \"Income\"") and inside(cbd, "UnboxPlan.finalOddsText(payload.Plan, scaleOf(payload))"),
	"T6 BB_RevealCrate : repli BB_Reveal ou V0, lignes de l'objet cachées, « 1 IN X », retiré à la fin de la scène")
check(inside(body(RC, "local function crateTop("), "pcall(RevealGrow.Top, scene.grow)") and inside(body(RC, "local function crateTop("), "cinemaOn(scene, \"Top\")"),
	"T7 crateTop : classe de taille et coup de Top")
check(inside(rc, "if event == \"Burst\" then\n\t\t\t\tdropCrate(scene)") and inside(body(RC, "local function onReveal("), "dropCrate(scene)"),
	"T8 texte et blanchiment retirés à l'éclatement (et au plus tard à la révélation)")
local tl = at(RC, "\tif scene.crateOn then\n\t\t-- L-789 : la montée s'est jouée sur le colis")
check(tl > 0 and at(RC, "(UnboxConfig :: any).Crate.ItemGrow") > tl and at(RC, "\telseif scene.grow then\n\t\t-- L-759") > tl,
	"T9 objet révélé : taille finale en Crate.ItemGrow s, sans la fenêtre de L-759")
check(inside(body(RC, "local function growView("), "if scene.crateOn and unbox and not scene.fired.Reveal then"),
	"T10 effets posés sur le colis jusqu'à la révélation")
check(at(RC, "local function dropCrate(") < at(RC, "local function stepStage(") and at(RC, "local function crateBoard(") > at(RC, "local function cinemaOn("),
	"T11 fonctions déclarées avant usage")
check(inside(body(U, "local function poseBox("), "crateHook(state, \"Restore\")") and inside(body(U, "local function poseBox("), "if crate and state.phase == \"Swell\" then"),
	"T12 poseBox : Restore avant la mise à l'échelle, Pose pendant la croissance seulement")
check(has(PLAN, "if UnboxPlan.revealOnCrate() then\n\t\t\tswell = math.max(swell, UnboxPlan.crateMax())"), "T13 plafonds : la montée sur le colis comptée")

print(`banc l789 : {checks} vérification(s), {fails} échec(s)`)
