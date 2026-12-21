-- Banc reseau2112, partie client : voir run.sh. Chaque contrôleur est joué deux fois sur la même suite d'images : avec les
-- interrupteurs de la copie, et avec tout coupé (chemin d'avant) ; les images doivent être identiques.
local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC " .. label)
	end
end
local function load(source, name, env)
	local fn = assert(loadstring(source, name))
	setfenv(fn, setmetatable(env or {}, { __index = _G }))
	return fn()
end
local identity = function(m) return m end
local OFF = {}
local function live(features)
	return { On = function(n) return features[n] == true or features[n .. "Dev"] == true end, OnChanged = function() end }
end
local function perfLite(features)
	return load(PERFLITE, "PerfLite", {
		script = { Parent = { WaitForChild = function() return live(features) end } },
		require = identity,
	})
end
local V = {}
local function vec(x, y, z) return setmetatable({ X = x, Y = y, Z = z }, V) end
V.__index = function(v, k)
	if k == "Magnitude" then return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z) end
	return nil
end
V.__add = function(a, b) return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V.__sub = function(a, b) return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V.__mul = function(a, k) return vec(a.X * k, a.Y * k, a.Z * k) end
V.__div = function(a, k) return vec(a.X / k, a.Y / k, a.Z / k) end
local Vector3Fake = { new = vec, zero = vec(0, 0, 0) }
local function signal()
	local s = { list = {} }
	function s:Connect(fn) table.insert(self.list, fn) return { Disconnect = function() end } end
	function s:Fire(...) for _, fn in self.list do fn(...) end end
	return s
end
-- Images irrégulières (12 à 33 ms), toujours les mêmes.
local function frames(seconds, fn)
	local seed, t = 7, 0
	while t < seconds do
		seed = (seed * 1103515245 + 12345) % 2147483648
		local dt = 0.012 + 0.021 * (seed / 2147483648)
		t += dt
		fn(t, dt)
	end
end

---------------------------------------------------------------- PerfLite.Watch
do
	local features, listener = { X = false }, nil
	local module = { On = function(n) return features[n] == true end, OnChanged = function(fn) listener = fn end }
	local p = load(PERFLITE, "PerfLite", { script = { Parent = { WaitForChild = function() return module end } }, require = identity })
	local read = p.Watch("X")
	check(read() == false, "Watch : coupé au départ")
	features.X = true
	listener("Autre", true)
	check(read() == false, "Watch : un autre interrupteur ne le change pas")
	listener("X", true)
	check(read() == true, "Watch : suit le changement à chaud")
end

---------------------------------------------------------------- fourgon
local AV = load(VANCFG, "ArmoredVan", {
	script = { Parent = { DeepFreeze = load(FREEZE, "DeepFreeze") } }, require = identity,
	Vector3 = { new = vec }, Vector2 = { new = function(x, y) return { X = x, Y = y } end },
})
local CD = load(COUNTDOWN, "VanCountdown")
local BB = load(BILLBOARD, "VanBillboard", {
	script = { Parent = { Config = { ArmoredVan = AV }, LiveFeatures = { On = function() return true end } } }, require = identity,
})
check(CD.NextChange(150 - 11.25, 150, 25, 6) > 0.74 and CD.NextChange(150 - 11.25, 150, 25, 6) < 0.76, "NextChange : à 11,25 s, le texte change dans 0,75 s")
check(CD.NextChange(10, 150, 25, 6) == math.huge, "NextChange : LAST ZONE! ne change plus")
local d = CD.NextChange(153, 150, 25, 6)
check(d > 3.99 and d < 4.01, "NextChange : 3 s avant le départ, 25 s tenu 4 s")

local function van(features, timerFrom)
	local now, frame, computed, sizes, out = 1000, nil, 0, 0, {}
	local timer = { Text = "NEXT ZONE IN 14s", IsA = function(_, c) return c == "TextLabel" end }
	local camera = { CFrame = { Position = vec(0, 0, 0) }, ViewportSize = { X = 1280, Y = 720 }, FieldOfView = 70 }
	local store = {
		Name = "VanHP", MaxDistance = 400, Parent = { IsA = function(_, c) return c == "PVInstance" end, GetPivot = function() return { Position = vec(0, 0, 0) } end },
		Size = { X = { Scale = 12, Offset = 250 }, Y = { Scale = 6, Offset = 160 } },
		IsA = function(_, c) return c == "BillboardGui" end,
	}
	store.FindFirstChild = function(_, name) return if name == "Timer" and now - 1000 >= (timerFrom or 0) then timer else nil end
	local gui = setmetatable({}, { __index = store, __newindex = function(_, k, v)
		if k == "Size" then sizes += 1 end
		store[k] = v
	end })
	local attrs = { EndsAt = 1150 }
	local model = {
		IsA = function(_, c) return c == "Model" end, GetAttribute = function(_, k) return attrs[k] end,
		GetAttributeChangedSignal = signal, GetDescendants = function() return { gui } end, DescendantAdded = signal(),
	}
	local countdown = { Switch = CD.Switch, NextChange = CD.NextChange, Text = function(...) computed += 1 return CD.Text(...) end }
	local stubs = {
		ArmoredVan = AV, Features = { ArmoredVan = true }, TruckEvent = {}, Find = { path = function() return nil end }, MarkerSounds = {},
		VanBillboard = BB, VanCountdown = countdown, LiveFeatures = { On = function(n) return n == "VanCountdown" end }, PerfLite = perfLite(features),
	}
	local node
	node = { WaitForChild = function(_, n) return stubs[n] or node end, FindFirstChild = function(_, n) return stubs[n] end }
	local services = {
		ReplicatedStorage = node, Players = {},
		CollectionService = { GetTagged = function() return { model } end, GetInstanceAddedSignal = signal, GetInstanceRemovedSignal = signal },
		RunService = { RenderStepped = { Connect = function(_, fn) frame = fn end } },
		Workspace = { GetServerTimeNow = function() return now end, CurrentCamera = camera },
	}
	local c = load(VAN, "ArmoredVanController", {
		require = identity, game = { GetService = function(_, n) return services[n] end }, Random = { new = function() return {} end },
		os = { clock = function() return now end }, Vector3 = Vector3Fake,
		UDim2 = { fromScale = function(x, y) return { X = { Scale = x, Offset = 0 }, Y = { Scale = y, Offset = 0 } } end },
	})
	c.Start()
	frames(152, function(t, dt)
		now = 1000 + t
		if t > 60 then attrs.EndsAt = 1147.3 end -- fin du trajet avancée en route
		-- La caméra va de 20 à 380 studs et revient, deux fois.
		local distance = 20 + 360 * math.abs(((t / 38) % 2) - 1)
		camera.CFrame.Position = vec(distance, 0, 0)
		frame(dt)
		-- Au-delà de MaxDistance (250) la jauge n'est pas dessinée : sa taille n'y compte pas.
		table.insert(out, { Text = timer.Text, Width = if distance <= 250 then store.Size.X.Scale else 0, D = distance })
	end)
	return out, computed, sizes
end
local function compare(a, b, label)
	local text, width = 0, 0
	for i, x in a do
		if x.Text ~= b[i].Text then text += 1 end
		-- Même taille au pas de 1 % près (BAR_FACTOR_STEP) : les deux chemins ne réécrivent pas à la même image.
		if math.abs(x.Width - b[i].Width) > 0.021 * math.max(b[i].Width, 1e-3) then width += 1 end
	end
	check(#a == #b and text == 0, `{label} : même texte à chaque image ({text} image(s) différente(s) sur {#a})`)
	check(width == 0, `{label} : même taille quand la jauge est dessinée ({width} image(s) différente(s))`)
end
local vNew, cNew, sNew = van(FEATURES)
local vOld, cOld, sOld = van(OFF)
compare(vNew, vOld, "fourgon")
check(vOld[1].Text == "NEXT ZONE IN 25s" and vOld[#vOld].Text == "LAST ZONE!", "fourgon : le témoin décompte vraiment")
check(cOld == #vOld, "fourgon, avant : un calcul de texte par image")
if EXPECT_ON then
	check(cNew <= 135, `fourgon allumé : au plus un calcul par seconde affichée ({cNew})`)
	check(sNew < sOld, `fourgon allumé : moins d'écritures de taille ({sNew} contre {sOld})`)
else
	check(cNew == cOld and sNew == sOld, "fourgon coupé : exactement les mêmes calculs et écritures qu'avant")
end
print(`mesure fourgon : textes calculés {cOld} -> {cNew}, tailles écrites {sOld} -> {sNew}, sur {#vOld} images`)
local lateNew, lateOld = van(FEATURES, 5.3), van(OFF, 5.3)
compare(lateNew, lateOld, "fourgon, Timer arrivé à 5,3 s")

---------------------------------------------------------------- porte
local function door(features, path)
	local reads, frame, out = 0, nil, {}
	local position = vec(0, 0, 0)
	local root = setmetatable({ IsA = function() return true end }, { __index = function(_, k)
		if k == "Position" then reads += 1 return position end
		return nil
	end })
	local function leaf(z)
		local base = setmetatable({ Position = vec(0, 0, z) }, { __add = function(b, v) return { Position = b.Position + v } end })
		local m = { Parent = {}, at = base }
		m.IsA = function(_, c) return c == "Model" end
		m.GetDescendants = function() return {} end
		m.GetPivot = function() return base end
		m.PivotTo = function(self, cf) self.at = cf end
		return m
	end
	local left, right = leaf(-3), leaf(3)
	local window = { IsA = function() return false end, GetDescendants = function() return {} end,
		FindFirstChild = function(_, n) return if n == "Leaf_L" then left elseif n == "Leaf_R" then right else nil end }
	local plotDoor = { FindFirstChild = function() return window end }
	local plot = {
		IsA = function() return true end, GetAttribute = function() return 1 end, IsDescendantOf = function() return true end,
		FindFirstChild = function(_, n) return if n == "PlotDoor" then plotDoor else nil end, GetChildren = function() return {} end,
		DescendantAdded = signal(), GetAttributeChangedSignal = signal, GetPivot = function() return { RightVector = vec(0, 0, 1) } end,
	}
	local shared = { FindFirstChild = function(_, n) return if n == "PerfLite" then perfLite(features) else nil end }
	local services = {
		CollectionService = { GetTagged = function() return { plot } end, GetInstanceAddedSignal = signal, GetInstanceRemovedSignal = signal },
		Players = { LocalPlayer = { UserId = 1, Character = { FindFirstChild = function() return root end } } },
		ReplicatedStorage = { FindFirstChild = function() return shared end },
		RunService = { RenderStepped = { Connect = function(_, fn) frame = fn end } },
	}
	local c = load(DOOR, "PlotDoorController", {
		require = identity, game = { GetService = function(_, n) return services[n] end }, workspace = {}, Vector3 = Vector3Fake,
	})
	c.Start()
	frames(12, function(t, dt)
		position = vec(path(t), 0, 0)
		frame(dt)
		table.insert(out, right.at.Position.Z)
	end)
	return out, reads
end
for _, speed in { 16, 70, 200, 350 } do
	-- Il court vers sa porte depuis 300 studs, y reste 2 s, puis repart en courant.
	local arrive = 300 / speed
	local function path(t)
		if speed < 40 then return 80 - speed * math.min(t, 5) end
		if t < arrive then return 300 - speed * t elseif t < arrive + 2 then return 0 end
		return speed * (t - arrive - 2)
	end
	local a, ra = door(FEATURES, path)
	local b, rb = door(OFF, path)
	local worst, opened = 0, 0
	for i, z in a do
		worst = math.max(worst, math.abs(z - b[i]))
		opened = math.max(opened, b[i])
	end
	check(worst < 1e-9, `porte à {speed} studs/s : mêmes positions à chaque image (écart {worst})`)
	check(opened > 8.6, `porte à {speed} studs/s : elle s'ouvre bien (3 + 5,7 studs)`)
	if EXPECT_ON then check(ra < rb, `porte à {speed} studs/s : moins de lectures ({ra} contre {rb})`) else check(ra == rb, "porte coupée : mêmes lectures") end
	print(`mesure porte {speed} studs/s : distances lues {rb} -> {ra} sur {#a} images`)
end
do -- Téléportation à sa porte : au plus 0,1 s (et une image) de retard, dit dans le rapport.
	local function path(t) return if t < 3 then 5000 else 0 end
	local a, b = door(FEATURES, path), door(OFF, path)
	local first = function(list) for i, z in list do if z > 3 then return i end end return 0 end
	check(first(b) > 0 and first(a) - first(b) <= 10, `porte, téléportation : {first(a) - first(b)} image(s) de retard au plus 10`)
end

---------------------------------------------------------------- HUD
local function hudRun(features)
	local now, beat, out, reads = 5000, nil, {}, 0
	local function label(name)
		return { Name = name, ClassName = "TextLabel", Text = "", Visible = true, TextColor3 = "origine",
			IsA = function(_, c) return c == "TextLabel" or c == "GuiObject" end,
			FindFirstChild = function() return nil end, GetAttribute = function() return nil end }
	end
	local elements = {}
	for _, n in { "Cash", "Income", "Speed", "Strength", "Damage", "HeistTimer", "NightCountdown" } do elements[n] = label(n) end
	local gui = { Name = "UI_HUD", Parent = {}, IsA = function(_, c) return c == "ScreenGui" end, GetDescendants = function() return {} end,
		FindFirstChild = function() return nil end }
	local attrs = { Cash = 10, Income = 1, ShownSpeed = 16, Damage = 100 }
	local signals = {}
	local function attribute(n) signals[n] = signals[n] or signal() return signals[n] end
	local playerGui = { ChildAdded = signal(), FindFirstChild = function() return gui end }
	local player = {
		GetAttribute = function(_, k) reads += 1 return attrs[k] end,
		GetAttributeChangedSignal = function(_, n) return attribute(n) end, WaitForChild = function() return playerGui end,
	}
	local world = { NightPhase = "Day", NightFallsAt = 5100.4, NightPhaseEndsAt = 5090 }
	local worldSignals = {}
	local onTimer
	local chased = false
	local stubs = {
		Balance = { Guard = { CatchDistance = 4, GiveUpLead = 60 } },
		Features = { NightCycle = true, RobuxShop = true, Index = true, Settings = true, Rebirth = true, Quests = true, Wheel = true },
		Night = { WarningDuration = 10, DayCountdownText = "NIGHT IN %s", WarningCountdownText = "NIGHT %d", NightCountdownText = "DAY IN %s" },
		Potions = { ById = { Strength = { Id = "Strength", Multiplier = 2 } }, AttributePrefix = "Potion_" },
		Find = { path = function(_, n) return elements[n] end, all = function() return {} end },
		Format = { money = tostring, income = tostring, short = tostring },
		MarkerSounds = { find = function() return nil end },
		Motion = { Roll = function(l, _, v, w) l.Text = w(v) end, StopRoll = function() end, Hover = function() end, Pop = function() end,
			PlaySound = function() end, Show = function(l) l.Visible = true end, Hide = function(l) l.Visible = false end },
		UiMotion = { TimerTick = { Time = 1, RedBelow = 3, RedColor = "rouge", PoliceColor = "police", From = 1 } },
	}
	local function module(v) return { value = v, IsA = function() return true end } end
	local lite = module(perfLite(features))
	local config = { WaitForChild = function(_, n) return module(stubs[n]) end, FindFirstChild = function() return nil end }
	local shared
	shared = {
		WaitForChild = function(_, n) return if n == "Config" then config elseif stubs[n] then module(stubs[n]) else shared end,
		FindFirstChild = function(_, n) return if n == "PerfLite" then lite else nil end,
	}
	local controllers = {
		HeistController = module({ OnTimer = function(fn) onTimer = fn end, GetTimers = function() return {} end }),
		ChaseController = module({ IsChased = function() return chased end, IsClose = function() return false end, GetDistance = function() return nil end }),
	}
	local parent = { WaitForChild = function() return module(stubs.Motion) end, FindFirstChild = function(_, n) return controllers[n] end }
	parent.WaitForChild = function() return { WaitForChild = function() return module(stubs.Motion) end } end
	local services = {
		Players = { LocalPlayer = player }, ReplicatedStorage = { WaitForChild = function() return shared end, FindFirstChild = function() return shared end },
		RunService = { IsStudio = function() return false end, Heartbeat = { Connect = function(_, fn) beat = fn end } }, SoundService = {},
		Workspace = { GetServerTimeNow = function() return now end, GetAttribute = function(_, k) return world[k] end,
			GetAttributeChangedSignal = function(_, n) worldSignals[n] = worldSignals[n] or signal() return worldSignals[n] end },
		UserInputService = { TouchEnabled = false, KeyboardEnabled = true, GetPropertyChangedSignal = signal },
	}
	local c = load(HUD, "HudController", {
		script = { Parent = parent }, require = function(m) return m.value end, game = { GetService = function(_, n) return services[n] end },
		TweenInfo = { new = function() return {} end }, UDim2 = { new = function() return {} end },
		os = { clock = function() return now end }, task = { delay = function() end }, warn = function() end,
	})
	c.Start()
	local startReads = reads
	-- Scénario : potion de 7 s à 5 s, chrono de police à 20 s, casse (HEIST) à 26 s, poursuite de 30 à 33 s, chrono
	-- arrêté à 41 s, nuit avancée à 45 s, nouvelle potion sans fin de l'ancienne à 50 s.
	local events = {
		{ 5, function() attrs.Potion_Strength = 5012 attribute("Potion_Strength"):Fire() end },
		{ 20, function() onTimer("A", 5028.5, true) end },
		{ 26, function() onTimer("A", 5046, false) end },
		{ 30, function() chased = true end },
		{ 33, function() chased = false end },
		{ 36, function() onTimer("B", 5058, false) end },
		{ 41, function() onTimer("B", 0, false) end },
		{ 45, function() world.NightPhase = "Night" world.NightPhaseEndsAt = 5170.7 worldSignals.NightPhase:Fire() end },
		{ 50, function() attrs.Potion_Strength = 5053.2 attribute("Potion_Strength"):Fire() end },
		{ 52, function() attrs.Potion_Strength = 5055 attribute("Potion_Strength"):Fire() end },
	}
	local next_ = 1
	frames(65, function(t)
		now = 5000 + t
		while events[next_] and t >= events[next_][1] do events[next_][2]() next_ += 1 end
		beat()
		local timer = elements.HeistTimer
		table.insert(out, table.concat({ elements.NightCountdown.Text, timer.Text, tostring(timer.Visible), tostring(timer.TextColor3),
			elements.Damage.Text, tostring(elements.Damage.Visible), tostring(c.IsHeistTimerShown()), tostring(c.IsPoliceTimerShown()) }, "|"))
	end)
	return out, reads - startReads
end
local hNew, rNew = hudRun(FEATURES)
local hOld, rOld = hudRun(OFF)
local different, seen = 0, {}
for i, line in hNew do
	if line ~= hOld[i] then
		different += 1
		if different == 1 then print(`mesure hud, première différence image {i} : {line} / {hOld[i]}`) end
	end
	seen[hOld[i]] = true
end
check(#hNew == #hOld and different == 0, `hud : mêmes textes, couleurs et visibilités à chaque image ({different} différente(s) sur {#hOld})`)
local police, heist, potion = false, false, false
for line in seen do
	police = police or string.find(line, "POLICE IN 5s", 1, true) ~= nil
	heist = heist or string.find(line, "HEIST: 18s", 1, true) ~= nil
	potion = potion or string.find(line, "|200|true|", 1, true) ~= nil
end
check(police and heist and potion, "hud : le scénario montre bien police, HEIST et potion")
if EXPECT_ON then check(rNew <= 20, `hud allumé : attributs lus aux changements seulement ({rNew})`) else check(rNew == rOld, "hud coupé : mêmes lectures qu'avant") end
print(`mesure hud : attributs du joueur lus {rOld} -> {rNew} sur {#hOld} images`)

---------------------------------------------------------------- caisse
local function register(features, isDev)
	return load(REGISTER .. "\nreturn registerAttributeOff()", "registerAttributeOff", { Features = features, ProductIds = { IsDev = isDev } })
end
check(register(FEATURES, false) == EXPECT_ON, "caisse : attribut arrêté en PROD selon l'interrupteur")
check(register({ RegisterAttributeOffDev = true }, true) == true and register({ RegisterAttributeOffDev = true }, false) == false, "caisse : variante Dev seulement en DEV")
check(register(nil, true) == false, "caisse : sans Features, comme avant")

print(string.format("%d vérification(s), %d échec(s)", checks, fails))
