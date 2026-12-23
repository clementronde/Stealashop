-- Banc unboxcinemav2 (14/12, L-843 point 1). SOURCES[chemin] = texte (sans \r), VERBOSE : posés par run.sh. DUMP = true
-- (ajouté à la main en tête du fichier assemblé) : imprime seulement le relevé coupé (sert à relever les littéraux).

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

-- Corps d'une fonction (de son en-tête à la première fin de bloc en colonne 0).
local function body(name: string, header: string): string
	local s = src(name)
	local a = string.find(s, header, 1, true)
	if a == nil then
		return ""
	end
	local b = string.find(s, "\nend\n", a, true) or #s
	return string.sub(s, a, b + 4)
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

local GUI_CLASSES = { Frame = true, TextLabel = true, ImageLabel = true }
local all: { any } = {}
local instMeta: any = {}
instMeta.__inst = true
instMeta.__index = function(self: any, key: string): any
	local props = rawget(self, "_p")
	if key == "IsA" then
		return function(_, class: string): boolean
			local c = props.ClassName
			return c == class or (class == "GuiObject" and GUI_CLASSES[c] == true) or (class == "Instance")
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
	elseif key == "GetDescendants" then
		return function(): { any }
			local out = {}
			local function walk(node: any)
				for _, child in rawget(node, "_c") do
					table.insert(out, child)
					walk(child)
				end
			end
			walk(self)
			return out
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

local warnings: { string } = {}
local ENV = {
	Instance = { new = function(class: string): any
		return newInstance(class)
	end },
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
local fn = assert(loadstring(src("client/Controllers/Reveal/UnboxCinema.luau"), "UnboxCinema")) :: any
setfenv(fn, setmetatable(table.clone(ENV), { __index = getfenv(0) }))
local UC = fn()

local DT = 1 / 30
local function gui(): any
	return newInstance("PlayerGui")
end
local function begin(o: { [string]: any }): any
	return UC.Begin({
		Config = Cinema,
		Reduced = o.Reduced == true,
		Phone = o.Phone == true,
		LowEnd = false,
		Gui = o.Gui or gui(),
		Camera = newInstance("Camera"),
		RarityColor = function(): any
			return color(0.8, 0.6, 1)
		end,
		Rarity = "Epic",
		V2 = o.V2,
	})
end

------------------------------------------------------------------------------
-- Relevé coupé : une ouverture Épique scriptée (mêmes moments que le banc unboxcamera), une image sur 10 relevée.
------------------------------------------------------------------------------

local function trace(st: any, tight: boolean): { string }
	local rows: { string } = {}
	local frame = 0
	local function run(seconds: number)
		local n = math.floor(seconds / DT + 0.5)
		for _ = 1, n do
			UC.Step(st, DT)
			frame += 1
			if frame % 10 == 0 then
				local s = UC.Shot(st)
				local g = UC.GetState(st)
				table.insert(rows, string.format("%.4f %.3f %.4f %.4f %.4f %.4f %.3f", s.Weight, s.Sweep, s.Screen, s.ShakeX, s.ShakeY, g.Halo, g.Flash))
			end
		end
	end
	if tight then
		UC.Tight(st)
	end
	run(0.5)
	UC.On(st, "Tier", "Epic")
	run(0.5)
	UC.On(st, "Grow", 2) -- comme crateBegin (L-789) : Grow avant l'éclatement
	run(0.4)
	UC.On(st, "Burst", UnboxCfg.New.BurstHold)
	run(UnboxCfg.New.BurstHold)
	UC.On(st, "Roll")
	run(6)
	UC.On(st, "Reveal")
	run(1.4)
	UC.On(st, "Grow", 2.6)
	for step = 1, 4 do
		UC.Event(st, if step % 2 == 1 then "Flash" else "Step", step, color(0.9, 0.9, 0.5))
		run(0.6)
	end
	UC.On(st, "Top")
	run(1.2)
	UC.On(st, "Land")
	run(1)
	return rows
end

if DUMP then
	for _, tight in { false, true } do
		local rows = trace(begin({}), tight)
		print(`-- tight = {tight} : {#rows} lignes`)
		print("\"" .. table.concat(rows, "|") .. "\"")
	end
	return
end

------------------------------------------------------------------------------
-- A. Réglages, interrupteur, branchements
------------------------------------------------------------------------------

local V2 = Cinema.V2
check(type(V2) == "table", "A1 Config/Unbox.Cinema.V2 existe")
if type(V2) ~= "table" then
	print(`banc unboxcinemav2 : {checks} vérification(s), {fails} échec(s)`)
	return
end
check(V2.Distance.Max == 18 and V2.Distance.Max < Cinema.Camera.Distance.Max, "A2 V2.Distance.Max = 18 studs (V0 ; 60 en V1)")
check(V2.OrbitMax == 40 and V2.Shake.Hz == 10 and V2.Crate.Screen == 0.25, "A3 V0 : orbite ≤ 40°, sinus à 10 Hz, caisse à 25 % de l'écran")
for _, name in { "Tier", "Reveal", "Step", "Top" } do
	check(V2.Shake[name].Time < Cinema.Shake[name].Time and V2.Shake[name].Amp <= Cinema.Shake[name].Amp, `A4 secousse {name} plus courte qu'en V1, pas plus forte`)
end
check(Cinema.Camera.Distance.Max == 60 and Cinema.Camera.OrbitMaxDeg == 70 and Cinema.Shake.Hz == 12 and Cinema.Halo.Rings == 12,
	"A5 réglages de la V1 inchangés (60 studs, ±70°, carré 12 Hz, 12 anneaux)")
local features = src("shared/Config/Features.luau")
check(string.find(features, "\n\tUnboxCinemaV2 = false,", 1, true) ~= nil and string.find(features, "\n\tUnboxCinemaV2Dev = false,", 1, true) ~= nil,
	"A6 Features : UnboxCinemaV2 en Réserve, coupé en PROD et au DEV (Cantin 17/12, cae6bbca)")
check(has("shared/Config/LiveFeatures.luau", "\t\tUnboxCinemaV2 = true,") and has("shared/Config/LiveFeatures.luau", "\t\tUnboxCinemaV2Dev = true,"),
	"A7 LiveFeatures.Hot : UnboxCinemaV2 et UnboxCinemaV2Dev (à chaud)")
check(UC.V2Enabled() == false, "A8 V2Enabled() sans jeu : éteint, sans erreur")
local RC = "client/Controllers/RevealController.luau"
check(has(RC, "V2 = UnboxCinema.V2Enabled(),"), "A9 RevealController : interrupteur lu au début de chaque ouverture")
check(has(RC, "if UnboxCinema.IsV2(cinema) then\n\t\treturn cinemaLayerV2(scene, cinema, base)"), "A10 calque v2 seulement avec l'interrupteur (sinon le calque de L-768 tel quel)")
local layer = body(RC, "local function cinemaLayerV2(")
check(string.find(layer, "UnboxCinema.Distance(cinema, height, shot.Screen, height)", 1, true) ~= nil
	and string.find(layer, "UnboxCinema.SetCrate(cinema, frame.Position, size.Y)", 1, true) ~= nil
	and string.find(layer, "crateDistance + (distance - crateDistance) * mix", 1, true) ~= nil,
	"A11 calque v2 : caisse mesurée chaque image, distance bornée, passage caisse → objet")
check(string.find(layer, "Unbox.Clear(scene.unbox, from, focus)", 1, true) ~= nil and string.find(layer, "RightVector", 1, true) == nil,
	"A12 calque v2 : jamais dans un mur, aucun décalage horizontal")
check(has(RC, "local still = scene.cinema ~= nil and UnboxCinema.IsV2(scene.cinema)")
	and has(RC, "if (scene.mode ~= \"Anim\" or scene.rig == nil) and not still then\n\t\tscene.spin += Reveal.Fallback.Spin * dt"),
	"A13 l'objet ne tourne pas sur lui-même pendant la mise en scène v2")
check(has(RC, "want = UnboxCinema.Distance(cinema, height, C.Screen.RollStart, height)"), "A14 sonde du magasin étroit à la distance de la V2")
check(has(RC, "if not UnboxCinema.Enabled() then\n\t\t\t\tstopCinema(scene)") and has(RC, "stopCinema(scene) -- L-768 : barres, flash, halo et assombrissement retirés, quelle que soit la fin"),
	"A15 garde-fous de L-768 gardés (HotCheck, stopCinema à chaque fin)")

------------------------------------------------------------------------------
-- B. Allumé : une ouverture complète, image par image
------------------------------------------------------------------------------

local playerGui = gui()
local st = begin({ V2 = true, Gui = playerGui })
check(UC.IsV2(st) == true and UC.GetState(st).V2 == true, "B1 opts.V2 : mise en scène v2")
check(#st.ui.rings == 0, "B2 aucun disque de halo créé")
local maxDist, minWeightAfter, frames = 0, 1, 0
local prevSweep, reversed, maxSweep = 0, false, 0
local shakeXmax, haloMax = 0, 0
local shakeVals: { number } = {}
local function distanceNow(state: any, itemHeight: number): number
	local shot = UC.Shot(state)
	local d = UC.Distance(state, itemHeight, shot.Screen, itemHeight)
	local center, cd = UC.Crate(state)
	if center ~= nil and shot.Mix < 1 then
		d = cd + (d - cd) * shot.Mix
	end
	return d
end
local crateH = 1.6
local function each(state: any, itemHeight: number)
	frames += 1
	if state.burstT == nil then
		UC.SetCrate(state, Vector3.new(0, crateH / 2, 0), crateH)
	end
	local shot = UC.Shot(state)
	maxDist = math.max(maxDist, distanceNow(state, itemHeight))
	if shot.Sweep < prevSweep - 1e-9 then
		reversed = true
	end
	prevSweep = shot.Sweep
	maxSweep = math.max(maxSweep, shot.Sweep)
	shakeXmax = math.max(shakeXmax, math.abs(shot.ShakeX))
	haloMax = math.max(haloMax, UC.GetState(state).Halo)
	table.insert(shakeVals, shot.ShakeY)
end
local function run(state: any, seconds: number, itemHeight: number)
	local n = math.floor(seconds / DT + 0.5)
	for _ = 1, n do
		UC.Step(state, DT)
		each(state, itemHeight)
	end
end

local ITEM = 2 -- studs : objet de 2 studs (V1 : filmé à ≈ 21 studs à la révélation, borné à 60)
run(st, V2.Crate.In + 0.05, ITEM)
local s1 = UC.Shot(st)
local c1, d1 = UC.Crate(st)
check(s1.Weight >= 1 - 1e-6 and s1.Mix == 0 and c1 ~= nil, "B3 avant l'éclatement : la caisse est cadrée (Weight 1, Mix 0)")
-- 1,6 stud à 25 % de l'écran, champ de 70° : 1,6 / (2 · tan 35° · 0,25) = 4,57 studs (relevé à la main).
check(math.abs(d1 - 4.570) < 0.01, `B4 caisse de 1,6 stud à 4,57 studs ({d1})`)
UC.On(st, "Tier", "Epic")
run(st, 0.4, ITEM)
-- Montée sur la caisse (L-789) : Grow, étapes, Top avant l'éclatement ; la caisse grandit de 1,6 à 9 studs.
UC.On(st, "Grow", 2)
check(st.growT == nil and table.find(st.moments, "CrateGrow") ~= nil, "B5 Grow avant l'éclatement = Grow de la caisse (celui de l'objet reste libre)")
for step = 1, 4 do
	crateH = 1.6 + step * 1.85
	UC.Event(st, if step % 2 == 1 then "Flash" else "Step", step, color(0.9, 0.9, 0.5))
	run(st, 0.4, ITEM)
end
local _, dBig = UC.Crate(st)
-- 9 studs au plus à 50 % de l'écran : 9 / (2 · tan 35° · 0,5) = 12,85 studs.
check(math.abs(dBig - 12.854) < 0.05, `B6 caisse de 9 studs : la caméra recule juste assez (12,85 studs : {dBig})`)
check(st.steps == 0, "B7 étapes de la caisse : la taille de l'objet à l'écran n'est pas touchée")
UC.On(st, "Top")
check(st.topT == nil and table.find(st.moments, "CrateTop") ~= nil, "B8 Top avant l'éclatement = Top de la caisse (celui de l'objet reste libre)")
run(st, 0.3, ITEM)
UC.On(st, "Burst", UnboxCfg.New.BurstHold)
run(st, DT, ITEM)
local sb = UC.GetState(st)
check(sb.Flash > 0.3 and sb.Halo == 0 and #st.ui.rings == 0, "B9 éclatement : un flash plein écran, aucun halo à disques")
check(playerGui:FindFirstChild("Halo_1", true) == nil, "B10 aucun Frame Halo_* dans PlayerGui")
run(st, UnboxCfg.New.BurstHold, ITEM)
local mixRoll = UC.Shot(st).Mix
run(st, 0.15, ITEM)
-- BurstHold 0,35 s : départ 0,105 s, durée MinTime 0,35 s : fini 0,455 s après l'éclatement (règle de PushIn de L-768).
check(mixRoll > 0.5 and UC.Shot(st).Mix >= 1 - 1e-6, `B11 passage de la caisse à l'objet fini peu après le début du défilement ({mixRoll} → 1)`)
UC.On(st, "Roll")
run(st, 6, ITEM)
UC.On(st, "Reveal")
run(st, 1.4, ITEM)
UC.On(st, "Grow", 2.6)
check(st.growT ~= nil, "B12 Grow de l'objet joué après celui de la caisse")
for step = 1, 4 do
	UC.Event(st, if step % 2 == 1 then "Flash" else "Step", step, color(0.9, 0.9, 0.5))
	run(st, 0.6, ITEM)
end
check(st.steps == 4, "B13 étapes de l'objet prises (pulsation de l'objet à l'écran)")
UC.On(st, "Top")
check(st.topT ~= nil, "B14 Top de l'objet joué (flash, pic de taille)")
run(st, 1.2, ITEM)
UC.On(st, "Land")
run(st, 1, ITEM)
check(maxDist <= V2.Distance.Max + 1e-9 and maxDist > 10, `B15 distance ≤ 18 studs à chaque image ({frames} images, au plus {maxDist})`)
check(not reversed and maxSweep <= V2.OrbitMax + 1e-9 and maxSweep > 20, `B16 orbite d'un seul sens, bornée à 40° ({maxSweep}°), jamais d'inversion`)
check(shakeXmax == 0, "B17 aucune secousse horizontale")
check(haloMax == 0, "B18 halo à 0 à chaque image")
-- Sinus : des valeurs entre les extrêmes (un carré ne donne que ±amplitude décroissante, jamais 0 au milieu d'un coup).
local mids = 0
for i = 2, #shakeVals - 1 do
	local a, b = shakeVals[i - 1], shakeVals[i]
	if a ~= 0 and b ~= 0 and (a > 0) ~= (b > 0) then
		mids += 1
	end
end
check(mids > 0, `B19 secousse en sinus (changements de sens dans un coup : {mids})`)
UC.Destroy(st)
check(UC.Shot(st).Weight == 0 and UC.Shot(st).ShakeY == 0, "B20 après Destroy : caméra d'avant, aucune secousse (garde-fou de L-768)")

-- Durée d'une secousse : Reveal 0,17 s (V1 : 0,28 s).
local ss = begin({ V2 = true })
UC.On(ss, "Reveal")
local lastShake = 0
for i = 1, 30 do
	UC.Step(ss, 0.01)
	if UC.Shot(ss).ShakeY ~= 0 then
		lastShake = i * 0.01
	end
end
check(lastShake > 0.05 and lastShake <= 0.17 + 1e-6, `B21 secousse de la révélation finie en 0,17 s au plus ({lastShake} s)`)
UC.Destroy(ss)

------------------------------------------------------------------------------
-- C. Allumé : magasin étroit, objets de toutes tailles, interruptions, réduit
------------------------------------------------------------------------------

local ts = begin({ V2 = true })
UC.Tight(ts)
UC.SetCrate(ts, Vector3.new(0, 1, 0), 2)
local tightMax = 0
UC.On(ts, "Burst", UnboxCfg.New.BurstHold)
run(ts, 1, 2)
UC.On(ts, "Roll")
for _ = 1, 600 do
	UC.Step(ts, DT)
	tightMax = math.max(tightMax, math.abs(UC.Shot(ts).Sweep))
end
check(tightMax == 0, "C1 magasin étroit : aucune orbite (ni aller-retour)")
UC.Destroy(ts)

for _, h in { 0.5, 2, 5, 12 } do
	local s = begin({ V2 = true })
	local m = 0
	UC.On(s, "Burst", UnboxCfg.New.BurstHold)
	UC.On(s, "Roll")
	UC.On(s, "Reveal")
	for _ = 1, 150 do
		UC.Step(s, DT)
		local shot = UC.Shot(s)
		m = math.max(m, UC.Distance(s, h, shot.Screen, h))
	end
	check(m <= V2.Distance.Max + 1e-9 and m >= V2.Distance.Min - 1e-9, `C2 objet de {h} studs : distance dans [4, 18] ({m})`)
	UC.Destroy(s)
end

local rs = begin({ V2 = true, Reduced = true })
UC.SetCrate(rs, Vector3.new(0, 1, 0), 2)
local rw = 0
for _ = 1, 60 do
	UC.Step(rs, DT)
	rw = math.max(rw, UC.Shot(rs).Weight)
end
check(rw == 0, "C3 « Réduire les mouvements » : la caméra ne bouge pas (Weight 0)")
UC.Destroy(rs)

local es = begin({ V2 = true })
UC.SetCrate(es, Vector3.new(0, 1, 0), 2)
UC.On(es, "Burst", UnboxCfg.New.BurstHold)
UC.On(es, "Explode")
run(es, 0.5, 2)
check(UC.Shot(es).Weight == 0, "C4 Colossal après Explode : la vue de loin reprend (comme en V1)")
UC.Destroy(es)

local ns = begin({ V2 = true })
for _ = 1, 40 do
	UC.Step(ns, DT)
end
local nc = UC.Crate(ns)
check(nc == nil and UC.Shot(ns).Mix == 0 and UC.Shot(ns).Weight == 0, "C5 caisse jamais vue : pas de cadrage de caisse (le calque garde l'image d'avant)")
UC.On(ns, "Burst", UnboxCfg.New.BurstHold)
local nsMax, nsJump, nsPrev = 0, 0, 0
for _ = 1, 30 do
	UC.Step(ns, DT)
	local w = UC.Shot(ns).Weight
	nsJump = math.max(nsJump, w - nsPrev)
	nsPrev = w
	nsMax = math.max(nsMax, w)
end
check(nsMax >= 1 - 1e-6 and nsJump < 0.35, `C6 caisse jamais vue : après l'éclatement, rapprochement en douceur, sans coupure (saut max {nsJump})`)
UC.Destroy(ns)

------------------------------------------------------------------------------
-- D. Coupé : la mise en scène de L-768 à l'identique (littéraux relevés sur 3d4b1ca5, même ouverture scriptée)
------------------------------------------------------------------------------

local OFF_OPEN = "0.0000 0.000 0.0980 0.0000 0.0000 0.0000 0.000|0.0000 0.000 0.0980 0.0070 0.0140 0.0000 0.048|0.0000 0.000 0.0980 0.0000 0.0000 0.0000 0.000|0.0000 0.000 0.0980 0.0000 0.0000 0.0000 0.000|0.3942 0.000 0.0980 0.0000 0.0000 0.7458 0.058|1.0000 3.611 0.0947 0.0000 0.0000 0.0000 0.001|1.0000 9.107 0.0881 0.0000 0.0000 0.0000 0.000|1.0000 15.000 0.0872 0.0000 0.0000 0.0000 0.000|1.0000 21.290 0.0846 0.0000 0.0000 0.0000 0.000|1.0000 27.976 0.0807 0.0000 0.0000 0.0000 0.000|1.0000 35.060 0.0765 0.0000 0.0000 0.0000 0.000|1.0000 42.540 0.0728 0.0000 0.0000 0.0000 0.000|1.0000 50.417 0.0705 0.0000 0.0000 0.0000 0.000|1.0000 58.667 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 67.000 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 75.333 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 83.667 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 92.000 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 100.333 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 108.667 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 117.000 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 125.333 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 133.667 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 141.938 0.0480 0.0043 0.0087 0.0000 0.100|1.0000 149.993 0.0750 0.0000 0.0000 0.0000 0.000|1.0000 157.827 0.0870 0.0000 0.0000 0.0000 0.000|1.0000 165.438 0.0956 0.0000 0.0000 0.0000 0.000|1.0000 172.833 0.1213 -0.0008 -0.0016 0.0000 0.019|1.0000 180.167 0.1280 0.0000 0.0000 0.0000 0.000|1.0000 187.500 0.1617 0.0000 0.0000 0.0000 0.000|1.0000 194.833 0.1616 0.0000 0.0000 0.0000 0.000|1.0000 202.167 0.1963 0.0000 0.0000 0.0000 0.000|1.0000 209.500 0.1945 0.0000 0.0000 0.0000 0.000|1.0000 216.833 0.2184 0.0000 0.0000 0.0000 0.000|1.0000 224.058 0.2227 -0.0141 -0.0283 0.0000 0.383|1.0000 229.845 0.2028 0.0000 0.0000 0.0000 0.019|1.0000 234.261 0.2000 0.0000 0.0000 0.0000 0.000|1.0000 238.594 0.2000 0.0000 0.0000 0.0000 0.000|1.0000 239.894 0.2000 0.0000 0.0000 0.0000 0.000|1.0000 239.894 0.2000 0.0000 0.0000 0.0000 0.000|1.0000 239.894 0.2000 0.0000 0.0000 0.0000 0.000"
local OFF_TIGHT = "0.0000 0.000 0.0980 0.0000 0.0000 0.0000 0.000|0.0000 0.000 0.0980 0.0070 0.0140 0.0000 0.048|0.0000 0.000 0.0980 0.0000 0.0000 0.0000 0.000|0.0000 0.000 0.0980 0.0000 0.0000 0.0000 0.000|0.3942 0.000 0.0980 0.0000 0.0000 0.7458 0.058|1.0000 3.610 0.0947 0.0000 0.0000 0.0000 0.001|1.0000 9.081 0.0881 0.0000 0.0000 0.0000 0.000|1.0000 14.885 0.0872 0.0000 0.0000 0.0000 0.000|1.0000 20.963 0.0846 0.0000 0.0000 0.0000 0.000|1.0000 27.237 0.0807 0.0000 0.0000 0.0000 0.000|1.0000 33.612 0.0765 0.0000 0.0000 0.0000 0.000|1.0000 39.969 0.0728 0.0000 0.0000 0.0000 0.000|1.0000 46.169 0.0705 0.0000 0.0000 0.0000 0.000|1.0000 52.036 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 57.228 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 61.611 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 65.121 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 67.710 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 69.340 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 69.988 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 69.646 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 68.318 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 66.022 0.0700 0.0000 0.0000 0.0000 0.000|1.0000 62.820 0.0480 0.0043 0.0087 0.0000 0.100|1.0000 58.859 0.0750 0.0000 0.0000 0.0000 0.000|1.0000 54.259 0.0870 0.0000 0.0000 0.0000 0.000|1.0000 49.140 0.0956 0.0000 0.0000 0.0000 0.000|1.0000 43.609 0.1213 -0.0008 -0.0016 0.0000 0.019|1.0000 37.644 0.1280 0.0000 0.0000 0.0000 0.000|1.0000 31.266 0.1617 0.0000 0.0000 0.0000 0.000|1.0000 24.545 0.1616 0.0000 0.0000 0.0000 0.000|1.0000 17.555 0.1963 0.0000 0.0000 0.0000 0.000|1.0000 10.373 0.1945 0.0000 0.0000 0.0000 0.000|1.0000 3.077 0.2184 0.0000 0.0000 0.0000 0.000|1.0000 -4.144 0.2227 -0.0141 -0.0283 0.0000 0.383|1.0000 -9.901 0.2028 0.0000 0.0000 0.0000 0.019|1.0000 -14.249 0.2000 0.0000 0.0000 0.0000 0.000|1.0000 -18.461 0.2000 0.0000 0.0000 0.0000 0.000|1.0000 -19.712 0.2000 0.0000 0.0000 0.0000 0.000|1.0000 -19.712 0.2000 0.0000 0.0000 0.0000 0.000|1.0000 -19.712 0.2000 0.0000 0.0000 0.0000 0.000"
local function joined(rows: { string }, n: number): string
	local out = {}
	for i = 1, math.min(n, #rows) do
		out[i] = rows[i]
	end
	return table.concat(out, "|")
end
local function compare(label: string, got: { string }, want: string)
	if want == "" then
		check(false, `{label} : littéraux à relever (DUMP)`)
		return
	end
	local wantRows = string.split(want, "|")
	local same = #got >= #wantRows
	local first = nil
	for i, row in wantRows do
		if got[i] ~= row then
			same = false
			first = first or `image {i * 10} : {got[i]} au lieu de {row}`
		end
	end
	check(same, `{label} ({#wantRows} relevés{if first then " ; " .. first else ""})`)
end
local offRows = trace(begin({ V2 = false }), false)
local nilRows = trace(begin({}), false)
check(joined(offRows, 9999) == joined(nilRows, 9999), "D1 V2 = false et V2 absent : la même ouverture, image par image")
compare("D2 coupé : poids, orbite, taille à l'écran, secousses, halo et flash de L-768", offRows, OFF_OPEN)
local tightRows = trace(begin({ V2 = false }), true)
compare("D3 coupé, magasin étroit : l'aller-retour de L-768 tel quel", tightRows, OFF_TIGHT)
local off = begin({ V2 = false })
check(#off.ui.rings == Cinema.Halo.Rings and UC.IsV2(off) == false, "D4 coupé : les 12 disques du halo sont créés comme avant")
UC.On(off, "Grow", 2)
check(off.growT ~= nil, "D5 coupé : Grow avant l'éclatement pris comme avant (L-789 telle quelle)")
UC.Destroy(off)

check(#warnings == 0, `Z1 aucun avertissement du module ({warnings[1] or ""})`)
print(`banc unboxcinemav2 : {checks} vérification(s), {fails} échec(s)`)
