-- Banc unboxcamera (12/12, L-768 et L-772 point 2). SOURCES[chemin] = texte (sans \r), TSV, VERBOSE : posés par run.sh.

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

local function src(name: string): string
	local s = SOURCES[name]
	assert(type(s) == "string" and #s > 10, "source absente : " .. name)
	return s
end

local function has(name: string, needle: string): boolean
	return string.find(src(name), needle, 1, true) ~= nil
end

------------------------------------------------------------------------------
-- Faux Roblox (ce que Reveal/UnboxCinema touche)
------------------------------------------------------------------------------

local function kind(v: any): string
	if type(v) == "table" and rawget(v, "__kind") then
		return rawget(v, "__kind")
	end
	if type(v) == "table" and getmetatable(v) and (getmetatable(v) :: any).__inst then
		return "Instance"
	end
	return type(v)
end

local function color(r: number, g: number, b: number): any
	return { __kind = "Color3", R = r, G = g, B = b }
end
local FakeColor3 = {
	new = color,
	fromHex = function(h: string): any
		assert(type(h) == "string" and #h == 6, "fromHex : " .. tostring(h))
		return color(tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255)
	end,
}
local function udim2(xs: number, xo: number, ys: number, yo: number): any
	return { __kind = "UDim2", X = { Scale = xs, Offset = xo }, Y = { Scale = ys, Offset = yo } }
end
local FakeUDim2 = {
	new = udim2,
	fromScale = function(x: number, y: number): any
		return udim2(x, 0, y, 0)
	end,
}
local FakeUDim = { new = function(s: number, o: number): any
	return { __kind = "UDim", Scale = s, Offset = o }
end }
local FakeVector2 = { new = function(x: number, y: number): any
	return { __kind = "Vector2", X = x, Y = y }
end }

local GUI_CLASSES = { Frame = true, TextLabel = true, ImageLabel = true, TextButton = true, ImageButton = true }
local all: { any } = {}
local instMeta: any = {}
instMeta.__inst = true
instMeta.__index = function(self: any, key: string): any
	local props = rawget(self, "_p")
	if key == "IsA" then
		return function(_, class: string): boolean
			local c = props.ClassName
			return c == class or (class == "GuiObject" and GUI_CLASSES[c] == true) or (class == "Instance")
				or (class == "LayerCollector" and c == "ScreenGui")
		end
	elseif key == "FindFirstChild" then
		return function(_, name: string, recursive: boolean?): any
			local function look(node: any): any
				for _, child in rawget(node, "_c") do
					if child.Name == name then
						return child
					end
				end
				if recursive then
					for _, child in rawget(node, "_c") do
						local found = look(child)
						if found then
							return found
						end
					end
				end
				return nil
			end
			return look(self)
		end
	elseif key == "Destroy" then
		return function()
			props.Destroyed = true
			local parent = props.Parent
			if parent then
				local list = rawget(parent, "_c")
				local i = table.find(list, self)
				if i then
					table.remove(list, i)
				end
			end
			props.Parent = nil
		end
	end
	return props[key]
end
instMeta.__newindex = function(self: any, key: string, value: any)
	local props = rawget(self, "_p")
	if key == "Parent" then
		local old = props.Parent
		if old then
			local list = rawget(old, "_c")
			local i = table.find(list, self)
			if i then
				table.remove(list, i)
			end
		end
		if value then
			table.insert(rawget(value, "_c"), self)
		end
	end
	props[key] = value
end
local function newInstance(class: string, props: { [string]: any }?): any
	local p: { [string]: any } = { ClassName = class, Name = class, Visible = true, Enabled = true, Destroyed = false }
	for k, v in props or {} do
		p[k] = v
	end
	local o = setmetatable({ _p = p, _c = {} }, instMeta)
	table.insert(all, o)
	return o
end
local FakeInstance = { new = function(class: string): any
	return newInstance(class)
end }

local warnings: { string } = {}
local ENV = {
	Instance = FakeInstance,
	Color3 = FakeColor3,
	UDim2 = FakeUDim2,
	UDim = FakeUDim,
	Vector2 = FakeVector2,
	Enum = { SizeConstraint = { RelativeYY = "RelativeYY" } },
	typeof = kind,
	warn = function(...: any)
		table.insert(warnings, table.concat({ ... }, " "))
	end,
	game = nil,
}

------------------------------------------------------------------------------
-- Vrais modules
------------------------------------------------------------------------------

-- Globaux lus par les réglages (Config/Unbox).
Vector3 = { new = function(x: number, y: number, z: number): any
	return { __kind = "Vector3", X = x, Y = y, Z = z }
end }
Color3 = FakeColor3
CFrame = { new = function(...: any): any
	return { ... }
end }
NumberRange = { new = function(...: any): any
	return { ... }
end }

local DEEP = (assert(loadstring(src("shared/Config/DeepFreeze.luau"), "DeepFreeze")) :: any)()
local function config(name: string): any
	local chunk = assert(loadstring("local script, require = ...\n" .. src("shared/Config/" .. name .. ".luau"), name)) :: any
	return chunk({ Parent = { DeepFreeze = "DeepFreeze", Parent = {} } }, function(): any
		return DEEP
	end)
end
local UnboxCfg = config("Unbox")
local Cinema = UnboxCfg.Cinema

local function loadCinema(): any
	local fn = assert(loadstring(src("client/Controllers/Reveal/UnboxCinema.luau"), "UnboxCinema")) :: any
	setfenv(fn, setmetatable(table.clone(ENV), { __index = getfenv(0) }))
	return fn()
end
local UC = loadCinema()

------------------------------------------------------------------------------
-- A. Réglages, interrupteur, contrat
------------------------------------------------------------------------------

check(type(Cinema) == "table", "A1 Config/Unbox.Cinema existe")
check(Cinema and Cinema.Camera.Orbit.RollTo == 25 and Cinema.Bars.Top == 0.082 and Cinema.Flash.Reveal.Alpha == 0.5, "A2 valeurs V0 de la fiche (orbite 25 °/s, barres 8,2 %, flash 0,5)")
check(Cinema and Cinema.Shake.Reveal.Amp <= 0.052 and Cinema.Flash.Max <= 0.5 and Cinema.Camera.Orbit.RollTo <= 25, "A3 confort : secousse ≤ 5,2 %, flash ≤ 0,5, orbite ≤ 25 °/s")
local features = src("shared/Config/Features.luau")
check(string.find(features, "\n\tUnboxCamera = false,", 1, true) ~= nil and string.find(features, "\n\tUnboxCameraDev = false,", 1, true) ~= nil, "A4 Features.UnboxCamera et UnboxCameraDev à false (DEV = PROD : clé Configs Feature_UnboxCamera = false en PROD depuis le 13/12, repliée dans le code le 17/12)")
check(has("shared/Config/LiveFeatures.luau", "\t\tUnboxCamera = true,") and has("shared/Config/LiveFeatures.luau", "\t\tUnboxCameraDev = true,"), "A5 LiveFeatures.Hot : UnboxCamera et UnboxCameraDev (coupé à chaud)")
check(string.find(TSV, "\nUnboxCamera\tfalse\ttrue", 1, true) ~= nil, "A6 relevé de la sortie V1 : UnboxCamera false → true")
local ui = src("shared/Contract/UI.luau")
local unboxAt = string.find(ui, 'Name = "UI_Unbox"', 1, true) or 0
local block = string.sub(ui, unboxAt, unboxAt + 1500)
for _, name in { "Flash", "BarTop", "BarBottom" } do
	check(string.find(block, `Path = "{name}", Class = "GuiObject", Optional = true`, 1, true) ~= nil, `A7 Contract/UI : UI_Unbox.{name} facultatif`)
end
check(UC.Enabled() == false, "A8 Enabled() sans jeu (Features illisible) : éteint, sans erreur")
check(UC.IsPhone() == false, "A9 IsPhone() sans jeu : non, sans erreur")

------------------------------------------------------------------------------
-- Aides : une ouverture jouée image par image
------------------------------------------------------------------------------

local DT = 1 / 30
local function gui(withClement: boolean?, enabled: boolean?): any
	local playerGui = newInstance("PlayerGui")
	if withClement then
		local screen = newInstance("ScreenGui", { Name = "UI_Unbox", DisplayOrder = 7, Enabled = enabled == true })
		screen.Parent = playerGui
		for _, name in { "Flash", "BarTop", "BarBottom" } do
			local frame = newInstance("Frame", {
				Name = name,
				Visible = false,
				BackgroundTransparency = 0.25,
				BackgroundColor3 = color(0.1, 0.2, 0.3),
				Size = udim2(1.3, 4, 0.05, 0),
				Rotation = 0,
			})
			frame.Parent = screen
		end
	end
	return playerGui
end

local function begin(opts: { [string]: any }?): any
	local o = opts or {}
	return UC.Begin({
		Config = Cinema,
		Reduced = o.Reduced == true,
		Phone = o.Phone == true,
		LowEnd = o.LowEnd == true,
		Gui = if o.NoGui then nil else (o.Gui or gui()),
		Camera = newInstance("Camera"),
		RarityColor = function(): any
			return color(0.8, 0.6, 1)
		end,
		Rarity = "Epic",
	})
end

local function run(state: any, seconds: number, each: ((any) -> ())?)
	local n = math.floor(seconds / DT + 0.5)
	for _ = 1, n do
		UC.Step(state, DT)
		if each then
			each(state)
		end
	end
end

type Peaks = { weight: number, shake: number, flash: number, bars: number, halo: number, dim: number, screen: number }
local function track(peaks: Peaks): (any) -> ()
	return function(state: any)
		local s = UC.GetState(state)
		peaks.weight = math.max(peaks.weight, s.Weight)
		peaks.shake = math.max(peaks.shake, math.abs(s.Shake))
		peaks.flash = math.max(peaks.flash, s.Flash)
		peaks.bars = math.max(peaks.bars, s.Bars)
		peaks.halo = math.max(peaks.halo, s.Halo)
		peaks.dim = math.max(peaks.dim, s.Dim)
		peaks.screen = math.max(peaks.screen, s.Screen)
	end
end
local function peaks(): Peaks
	return { weight = 0, shake = 0, flash = 0, bars = 0, halo = 0, dim = 0, screen = 0 }
end

-- Une ouverture Épique avec 4 étapes du poids, Colossal non : Tier pendant le gonflement, Burst, défilement 2 s, Reveal,
-- Grow (2,6 s), étapes, Top, Land.
local function sequence(state: any, p: Peaks?, stopAt: string?)
	local each = if p then track(p) else nil
	run(state, 0.5, each)
	UC.On(state, "Tier", "Epic")
	run(state, 0.5, each)
	if stopAt == "Burst" then
		return
	end
	UC.On(state, "Burst", UnboxCfg.New.BurstHold)
	run(state, UnboxCfg.New.BurstHold, each)
	UC.On(state, "Roll")
	run(state, 2, each)
	if stopAt == "Reveal" then
		return
	end
	UC.On(state, "Reveal")
	run(state, 1.4, each)
	UC.On(state, "Grow", 2.6)
	for step = 1, 4 do
		UC.Event(state, if step % 2 == 1 then "Flash" else "Step", step, color(0.9, 0.9, 0.5))
		run(state, 0.6, each)
	end
	if stopAt == "Grow" then
		return
	end
	UC.On(state, "Top")
	run(state, 1.2, each)
	UC.On(state, "Land")
	run(state, 1, each)
end

local function live(state: any): number
	local n = 0
	for _, inst in state.ui.made do
		if not inst.Destroyed then
			n += 1
		end
	end
	return n
end

------------------------------------------------------------------------------
-- B. Séquence complète, PC, écrans absents (repli du code)
------------------------------------------------------------------------------

local pc = peaks()
local playerGui = gui()
local state = begin({ Gui = playerGui })
check(#warnings == 0, "B0 Begin sans UI_Unbox : aucune erreur")
local fallback = playerGui:FindFirstChild(Cinema.Ui.FallbackScreen)
check(fallback ~= nil and fallback.IgnoreGuiInset == true and fallback.DisplayOrder == Cinema.Ui.FallbackOrder, "B1 repli : ScreenGui UnboxCinema du code (IgnoreGuiInset, DisplayOrder)")
check(fallback and fallback:FindFirstChild("Flash") and fallback:FindFirstChild("BarTop") and fallback:FindFirstChild("BarBottom"), "B2 repli : Flash, BarTop, BarBottom dessinés par le code")
local s0 = UC.GetState(state)
check(s0.Sources.Flash == "code" and s0.Sources.BarTop == "code" and s0.Sources.BarBottom == "code", "B3 GetState : sources « code »")
local inactive = true
for _, inst in state.ui.made do
	if inst.ClassName == "Frame" and inst.Active ~= false then
		inactive = false
	end
end
check(inactive, "B4 tous les Frames du code ont Active = false (aucune entrée prise)")
check(s0.Weight == 0 and s0.Bars == 0, "B5 avant l'éclatement : caméra d'avant, pas de barres")
run(state, 0.5)
UC.On(state, "Tier", "Epic")
run(state, DT)
local sTier = UC.GetState(state)
check(sTier.Flash > 0.2 and math.abs(sTier.Shake) > 0.01 and sTier.Weight == 0, "B6 montée de rareté avant l'éclatement : flash et secousse, la caméra reste celle de l'ouverture")
run(state, 0.5)
UC.On(state, "Burst", UnboxCfg.New.BurstHold)
local sb = UC.GetState(state)
check(sb.PushStart > state.t - 1e-6 and sb.PushTime >= Cinema.Camera.PushIn.MinTime - 1e-9 and sb.PushTime <= Cinema.Camera.PushIn.Time + 1e-9, `B7 rapprochement borné : départ après Burst, durée {sb.PushTime} s dans [MinTime, Time]`)
run(state, 0.2)
check(UC.GetState(state).Halo > 0.3, "B8 halo blanc qui monte à l'éclatement (cache le rapprochement)")
run(state, 0.8)
local sPush = UC.GetState(state)
check(sPush.Weight >= 1 - 1e-6, "B9 fin du rapprochement : le plan de la mise en scène (Weight 1)")
check(sPush.Halo < 1e-3, "B10 le halo est retombé à la fin du rapprochement")
check(math.abs(UC.GetState(state).Bars - 1) < 1e-6, "B11 barres posées")
UC.On(state, "Roll")
local sweep0 = UC.GetState(state).Sweep
run(state, 2)
local sRoll = UC.GetState(state)
check(sRoll.Sweep > sweep0 + 20 and sRoll.Sweep < sweep0 + 2 * 25 + 1, `B12 orbite pendant le défilement ({math.floor(sRoll.Sweep)}°, 15 → 25 °/s)`)
check(sRoll.Dim > 0.2, "B13 assombrissement après la cote")
check(sRoll.Aim > 0.05, "B14 visée au-dessus de l'objet (place du texte)")
UC.On(state, "Reveal")
run(state, DT)
local sRev = UC.GetState(state)
check(sRev.Flash > 0.3 and math.abs(sRev.Shake) > 0.02, "B15 révélation : flash or et secousse")
run(state, 0.2)
check(UC.GetState(state).Screen < Cinema.Camera.Screen.Reveal, "B16 révélation : creux du pop (l'objet plus petit à l'écran)")
run(state, 1.2)
UC.On(state, "Grow", 2.6)
local before = UC.GetState(state).Screen
UC.Event(state, "Flash", 1, color(0.9, 0.9, 0.5))
run(state, Cinema.Camera.Screen.StepPeakAt)
local peak = UC.GetState(state).Screen
check(peak > before * 1.1, `B17 étape 1 : la taille de l'objet à l'écran pulse ({before} → {peak})`)
run(state, Cinema.Camera.Screen.StepBack + 0.05)
local settle = UC.GetState(state).Screen
check(math.abs(settle - Cinema.Camera.Screen.StepRest[2]) < 1e-3 and settle > before, "B18 étape 1 : puis le niveau de repos de l'étape 2 (l'objet grandit à l'écran par étapes, fiche § C1)")
UC.Event(state, "Step", 2, color(0.9, 0.9, 0.5))
run(state, DT)
check(UC.GetState(state).Flash < 0.05, "B19 étape paire : pas de flash")
UC.Event(state, "Milestone", 2, color(1, 0.5, 0.4))
run(state, DT)
check(UC.GetState(state).Flash > 0.1, "B20 palier : flash à la couleur de la ligne du poids")
run(state, 1)
local elev = UC.GetState(state).Elevation
check(elev > Cinema.Camera.Elevation.Start, "B21 élévation qui monte pendant les étapes")
UC.On(state, "Top")
run(state, DT)
local sTop = UC.GetState(state)
check(sTop.Flash > 0.3 and math.abs(sTop.Shake) > 0.02 and sTop.Dim < 1e-3, "B22 Top : flash, secousse, assombrissement rendu d'un coup")
run(state, 1)
UC.On(state, "Land")
run(state, Cinema.Bars.Out + 0.05)
local sLand = UC.GetState(state)
check(sLand.Bars < 1e-6, "B23 Land : les barres sont sorties")
check(fallback:FindFirstChild("BarTop").Visible == false and fallback:FindFirstChild("Flash").Visible == false, "B24 après Land : rien de visible")
UC.Destroy(state)
check(live(state) == 0 and fallback.Destroyed == true, "B25 fin : écran du code détruit")
check(state.cc == nil, "B26 fin : assombrissement retiré")
local after = UC.Shot(state)
check(after.Weight == 0 and after.ShakeX == 0 and after.ShakeY == 0, "B27 après Destroy : caméra d'avant, aucune secousse")
UC.Destroy(state)
check(true, "B28 Destroy deux fois : sans erreur")

------------------------------------------------------------------------------
-- C. Interruptions : tout retiré à chaque moment (mort, départ, colis volé, vigile, téléportation, coupé à chaud)
------------------------------------------------------------------------------

for _, at in { "Burst", "Reveal", "Grow" } do
	local g = gui()
	local st = begin({ Gui = g })
	sequence(st, nil, at)
	UC.Destroy(st)
	local cc = 0
	for _, inst in all do
		if inst.ClassName == "ColorCorrectionEffect" and not inst.Destroyed then
			cc += 1
		end
	end
	local shot = UC.Shot(st)
	check(live(st) == 0 and g:FindFirstChild(Cinema.Ui.FallbackScreen) == nil and cc == 0, `C1 coupée après {at} : écrans et assombrissement retirés`)
	check(shot.Weight == 0 and shot.ShakeY == 0, `C2 coupée après {at} : plus aucun calque de caméra`)
	UC.Step(st, DT)
	UC.On(st, "Top")
	check(UC.GetState(st).Destroyed and #st.ui.made == 0, `C3 coupée après {at} : un moment tardif ne recrée rien`)
end

-- Branchements de RevealController (caméra rendue) : chaque fin passe par finish → stopCinema et releaseOpener.
local RC = "client/Controllers/RevealController.luau"
local finishAt = string.find(src(RC), "local function finish(scene: Scene, reason: string)", 1, true) or 0
local finishBody = string.sub(src(RC), finishAt, finishAt + 1200)
check(string.find(finishBody, "stopCinema(scene)", 1, true) ~= nil and string.find(finishBody, "releaseOpener(scene)", 1, true) ~= nil, "C4 finish : mise en scène retirée et caméra rendue (releaseOpener)")
local relAt = string.find(src(RC), "local function releaseOpener(scene: Scene, soft: boolean?)", 1, true) or 0
check(string.find(string.sub(src(RC), relAt, relAt + 200), "if soft ~= true then\n\t\tstopCinema(scene)", 1, true) ~= nil, "C5 releaseOpener (fin coupée) : mise en scène retirée d'un coup")
for _, reason in { '"mort"', '"personnage retiré"', '"ouvreur parti"', '"nouvelle cinématique"', '"RevealEnded"', '"ouvreur téléporté"' } do
	check(has(RC, `finish(scene, {reason})`) or has(RC, `finish(other, {reason})`), `C6 fin {reason} passe par finish`)
end
check(has(RC, "if not UnboxCinema.Enabled() then\n\t\t\t\tstopCinema(scene)"), "C7 interrupteur relu pendant la scène : coupé à chaud = tout retiré")
check(has(RC, "C.TeleportCut + 2 * scene.itemWidth"), "C8 ouvreur téléporté loin du colis : la cinématique finit (caméra rendue)")
check(has(RC, "pcall(cinemaLayer, scene, cinema, result)"), "C9 calque de caméra dans updateCamera, protégé (une erreur garde l'image d'avant)")
check(has(RC, "UnboxCinema and isOpener and not scene.pick and payload.Plan ~= nil and UnboxCinema.Enabled()"), "C10 ouvreur seul, nouvelle ouverture seule, jamais le crochetage, interrupteur lu au début")
check(has(RC, "local kept = if scene.cinema then Vector3.zero else shake"), "C11 essai 4 : le texte vibre avec l'objet aux paliers (seulement avec la mise en scène)")
check(has(RC, "cinemaOn(scene, \"Burst\", UnboxConfig.New.BurstHold)") and has(RC, "cinemaOn(scene, \"Reveal\")") and has(RC, "cinemaOn(scene, \"Top\")") and has(RC, "cinemaOn(scene, \"Land\")") and has(RC, "cinemaOn(scene, \"Grow\", window)"), "C12 moments accrochés aux évènements de l'ouverture et aux marqueurs")
check(has("client/Controllers/Reveal/RevealGrow.luau", "local hook = state.opts.OnEvent") and has(RC, "pcall(UnboxCinema.Event, cinema, kind, stepIndex, tint)"), "C13 étapes du poids de RevealGrow transmises (OnEvent)")
check(not has("client/Controllers/Reveal/UnboxCinema.luau", "FieldOfView"), "C14 le champ de vision n'est pas touché (zoom de l'ouverture gardé)")

------------------------------------------------------------------------------
-- D. « Réduire les mouvements » : rien ne bouge
------------------------------------------------------------------------------

local red = peaks()
local rs = begin({ Reduced = true })
sequence(rs, red)
check(red.weight == 0, "D1 réduit : la caméra ne bouge jamais (ni rapprochement, ni orbite, ni pulsation)")
check(red.shake == 0, "D2 réduit : aucune secousse")
check(red.flash <= Cinema.ReducedFlash + 1e-9 and red.halo <= Cinema.ReducedFlash + 1e-9, `D3 réduit : flashs et halo à {Cinema.ReducedFlash} au plus`)
local rs2 = begin({ Reduced = true })
UC.On(rs2, "Burst", UnboxCfg.New.BurstHold)
UC.Step(rs2, DT)
check(math.abs(UC.GetState(rs2).Bars - 1) < 1e-6, "D4 réduit : barres fixes (posées d'un coup, sans glisser)")
UC.On(rs2, "Tier", "Epic")
UC.Step(rs2, DT)
check(rs2.ui.top.Rotation == 0, "D5 réduit : pas de roulis des barres")
UC.Destroy(rs)
UC.Destroy(rs2)

------------------------------------------------------------------------------
-- E. Téléphone : adouci
------------------------------------------------------------------------------

local function sweepOf(opts: { [string]: any }): number
	local st = begin(opts)
	UC.On(st, "Burst", UnboxCfg.New.BurstHold)
	run(st, 1)
	UC.On(st, "Roll")
	run(st, 2)
	local s = UC.GetState(st).Sweep
	UC.Destroy(st)
	return s
end
local function hitOf(opts: { [string]: any }): (number, number)
	local st = begin(opts)
	UC.On(st, "Reveal")
	UC.Step(st, DT)
	local s = UC.GetState(st)
	UC.Destroy(st)
	return s.Flash, math.abs(s.Shake)
end
local pcFlash, pcShake = hitOf({})
local phFlash, phShake = hitOf({ Phone = true })
check(phShake > 0 and phShake <= pcShake * Cinema.Phone.Shake + 1e-6, `E1 téléphone : secousse adoucie ({phShake} ≤ {pcShake} × {Cinema.Phone.Shake})`)
check(phFlash > 0 and phFlash <= pcFlash * Cinema.Phone.Flash + 1e-6, `E2 téléphone : flash adouci ({phFlash} ≤ {pcFlash} × {Cinema.Phone.Flash})`)
local pcSweep, phSweep = sweepOf({}), sweepOf({ Phone = true })
check(phSweep < pcSweep and math.abs(phSweep - pcSweep * Cinema.Phone.Orbit) < 0.5, "E3 téléphone : orbite ralentie")
check(has(RC, "Phone = UnboxCinema.IsPhone()") and has("client/Controllers/Reveal/UnboxCinema.luau", "PreferredInput.Touch"), "E4 téléphone lu sur UserInputService.PreferredInput")

------------------------------------------------------------------------------
-- F. Écrans de Clément (UI_Unbox.Flash, BarTop, BarBottom) : utilisés, puis remis comme avant
------------------------------------------------------------------------------

local cg = gui(true, false)
local cs = begin({ Gui = cg })
local screen = cg:FindFirstChild("UI_Unbox")
local sState = UC.GetState(cs)
check(sState.Sources.Flash == "Clément" and sState.Sources.BarTop == "Clément" and sState.Sources.BarBottom == "Clément", "F1 éléments de Clément utilisés")
check(screen.Enabled == true, "F2 UI_Unbox allumé pendant la scène")
local made = cg:FindFirstChild(Cinema.Ui.FallbackScreen)
check(made == nil or made:FindFirstChild("Flash") == nil, "F3 aucun Frame du code à la place des éléments de Clément")
check(made == nil or made.DisplayOrder == 8, "F4 écran du code (halo) juste au-dessus de UI_Unbox")
sequence(cs, nil, "Grow")
local top = screen:FindFirstChild("BarTop")
check(top.Visible == true and math.abs(top.Size.X.Scale - 1.3) < 1e-9 and top.Size.X.Offset == 4, "F5 barre de Clément : largeur gardée, épaisseur réglée")
UC.Destroy(cs)
check(screen.Enabled == false, "F6 fin : UI_Unbox remis éteint")
local restored = true
for _, name in { "Flash", "BarTop", "BarBottom" } do
	local el = screen:FindFirstChild(name)
	if not (el.Visible == false and el.BackgroundTransparency == 0.25 and el.Size.Y.Scale == 0.05 and el.Rotation == 0 and el.BackgroundColor3.R == 0.1) then
		restored = false
	end
end
check(restored, "F7 fin : éléments de Clément remis exactement (Visible, transparence, couleur, taille, roulis)")
local cg2 = gui(true, true)
local cs2 = begin({ Gui = cg2 })
UC.Destroy(cs2)
check(cg2:FindFirstChild("UI_Unbox").Enabled == true, "F8 UI_Unbox déjà allumé (EdgeGlow) : laissé allumé")

------------------------------------------------------------------------------
-- G. Sans écran (PlayerGui absente), LowEnd, magasin étroit, flashs en rafale
------------------------------------------------------------------------------

local ns = begin({ NoGui = true })
local okRun = pcall(sequence, ns, nil, nil)
check(okRun and #ns.ui.made == 0, "G1 sans PlayerGui : la séquence joue sans erreur ni écran")
check(UC.GetState(ns).Sweep > 0, "G2 sans PlayerGui : la caméra tourne quand même")
UC.Destroy(ns)
local lp = peaks()
local ls = begin({ LowEnd = true })
sequence(ls, lp)
check(#ls.ui.rings == 0 and ls.cc == nil, "G3 LowEnd : ni halo ni assombrissement")
UC.Destroy(ls)
local ts = begin({})
UC.Tight(ts)
UC.On(ts, "Burst", UnboxCfg.New.BurstHold)
run(ts, 1)
UC.On(ts, "Roll")
local maxAbs = 0
run(ts, 20, function(st: any)
	maxAbs = math.max(maxAbs, math.abs(UC.Shot(st).Sweep))
end)
check(maxAbs <= Cinema.Camera.OrbitMaxDeg + 1e-6 and maxAbs > Cinema.Camera.OrbitMaxDeg * 0.9, `G4 magasin étroit : balayage borné à ±{Cinema.Camera.OrbitMaxDeg}° ({math.floor(maxAbs)}°)`)
UC.Destroy(ts)
local fs = begin({})
local levels = {}
for i = 1, 5 do
	UC.On(fs, "Tier", "Epic")
	UC.Step(fs, DT)
	levels[i] = fs.flash.a
	UC.Step(fs, 0.05)
end
check(levels[4] < levels[1] * 0.6, `G5 plus de {Cinema.Flash.PerSecond} flashs par seconde : le suivant à moitié ({levels[1]} → {levels[4]})`)
UC.Destroy(fs)
local es = begin({})
UC.On(es, "Explode")
UC.On(es, "Burst", UnboxCfg.New.BurstHold)
run(es, 2)
check(UC.Shot(es).Weight == 0, "G6 Colossal après Explode : la vue de loin de RevealController reprend")
UC.Destroy(es)

------------------------------------------------------------------------------
-- H. Colis agrandis (L-772 point 2) : colis de 3,5 studs
------------------------------------------------------------------------------

local UB = "client/Controllers/Reveal/Unbox.luau"
check(has(UB, "math.max(height / state.boxHeight, 1)"), "H1 colis de 3,5 studs : il ne rapetisse plus en grossissant (base ≥ 1)")
-- La règle de growTarget, recalculée : 3,5 studs, OPEN_BOX_HEIGHT 3, sans amélioration.
local open = 3
check(math.max(open / 3.5, 1) == 1 and open / 3.5 < 1, "H2 avant : ×0,86 (le colis de 3,5 studs rapetissait) ; après : ×1")
check(math.max(open / 1.6, 1) == open / 1.6, "H3 colis d'avant (1,6 stud) : même grossissement qu'avant")
check(has(UB, "adoptBox(state, shown, if height then math.max(height, extents(shown).Y) else nil)"), "H4 colis montré jamais plus petit que son modèle (OPEN_BOX_HEIGHT minimum)")
check(has(UB, "boxHeight = if shelfBox and shelfBox:IsA(\"Model\") then extents(shelfBox).Y else 1.6"), "H5 hauteur de départ mesurée sur le colis du rayon (repli 1,6)")
-- Cadrage de la caméra de l'ouverture (Unbox.CameraTarget, New.Camera.FitTop).
local CAM = UnboxCfg.New.Camera
check(type(CAM.FitTop) == "table", "H6 Config/Unbox.New.Camera.FitTop existe")
local function fitDistance(boxHeight: number, tier: number): number
	local fit = CAM.FitTop
	local topLine = boxHeight * math.max(tier, 1) + fit.Room - CAM.LookHeight
	local need = topLine / (fit.Share * math.tan(math.rad(fit.Fov) / 2))
	return math.max(CAM.Distance, math.min(need, fit.Max))
end
check(fitDistance(3.5, 1) == CAM.Distance, "H7 colis de 3,5 studs sans amélioration : caméra d'avant (Distance)")
check(fitDistance(1.6, 1) == CAM.Distance, "H8 colis d'avant : caméra d'avant")
local grown = 3.5 * UnboxCfg.New.UpgradeGrow ^ 5
local d = fitDistance(3.5, UnboxCfg.New.UpgradeGrow ^ 5)
check(d > CAM.Distance and d <= CAM.FitTop.Max, `H9 colis de 3,5 studs grossi 5 fois ({math.floor(grown * 10) / 10} studs) : la caméra recule ({math.floor(d * 10) / 10} studs)`)
local half = d * math.tan(math.rad(CAM.FitTop.Fov) / 2)
check(grown + CAM.FitTop.Room - CAM.LookHeight <= half * CAM.FitTop.Share + 1e-6, "H10 le haut du colis et la cote restent dans l'image")
check(has(UB, "distance = math.max(distance, math.min(need, fit.Max))"), "H11 Unbox.CameraTarget recule avec le colis montré")
-- Mise en scène : distance pour un objet de 3,5 studs au début du défilement.
local tanHalf = math.tan(math.rad(Cinema.Camera.Fov) / 2)
local dist = 3.5 / (2 * tanHalf * Cinema.Camera.Screen.RollStart)
check(dist >= Cinema.Camera.Distance.Min and dist <= Cinema.Camera.Distance.Max, `H12 mise en scène : un objet de 3,5 studs à {math.floor(dist)} studs, dans les bornes`)
check(has(RC, "local height = math.max(scene.itemHeight * math.max(scene.shownScale, 0.01), 0.3)"), "H13 mise en scène : cadrage sur la hauteur mesurée de l'objet montré")
local SO = "client/Controllers/ShelfOpenController.luau"
check(has(SO, "BaseScale = box:GetScale(),") and has(SO, "box:ScaleTo(session.BaseScale * factor)"), "H14 ShelfOpenController : l'échelle de départ est celle du modèle (BoxScale de Clément gardé)")
check(has(SO, "return (box:GetBoundingBox())"), "H15 ShelfOpenController : centre du colis mesuré (GetBoundingBox)")

check(#warnings == 0, `Z1 aucun avertissement du module ({warnings[1] or ""})`)
print(`banc unboxcamera : {checks} vérification(s), {fails} échec(s)`)
