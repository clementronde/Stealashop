--!nocheck
-- Banc crochetsnap (Cantin 21/12, Features.LockpickSnap). PASS, VERBOSE et SOURCES posés par run.sh. Vrais LockpickController,
-- Reveal/OpenPick, Shared/Lockpick, Config/Lockpick et Config/Features ; réseau simulé entre les deux (aller, gigue, ordre
-- gardé), joueur simulé image par image : il appuie d'après l'angle AFFICHÉ, l'appui est lu au début de l'image suivante
-- (ordre de Roblox : entrées, puis RenderStepped). Attendu calculé ici d'après l'affichage seul, jamais avec Shared/Lockpick.
local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC " .. label)
	elseif VERBOSE then
		print("ok    " .. label)
	end
end

------------------------------------------------------------------ faux Roblox
local function signal()
	local s = { list = {} }
	function s:Connect(fn)
		local c = { fn = fn }
		function c:Disconnect()
			for i, other in s.list do
				if other == c then
					table.remove(s.list, i)
					return
				end
			end
		end
		table.insert(s.list, c)
		return c
	end
	function s:Fire(...)
		for _, c in table.clone(s.list) do
			c.fn(...)
		end
	end
	return s
end
local PARENTS = { TextLabel = { "GuiObject" }, ImageLabel = { "GuiObject" }, Frame = { "GuiObject" }, TextButton = { "GuiButton", "GuiObject" } }
local API = {}
local INST = {}
INST.__index = function(self, key)
	if API[key] then
		return API[key]
	end
	local v = rawget(self, "p")[key]
	if v ~= nil then
		return v
	end
	return API.FindFirstChild(self, key)
end
INST.__newindex = function(self, key, value)
	local p = rawget(self, "p")
	if key == "Parent" then
		if p.Parent then
			local list = rawget(p.Parent, "c")
			local at = table.find(list, self)
			if at then
				table.remove(list, at)
			end
		end
		if value then
			table.insert(rawget(value, "c"), self)
		end
	end
	p[key] = value
end
local function new(class, name, parent)
	local o = setmetatable({ p = { ClassName = class, Name = name or class }, c = {}, a = {} }, INST)
	if class == "TextButton" then
		o.InputBegan = signal()
	end
	o.Visible = true
	o.ZIndex = 1
	if parent then
		o.Parent = parent
	end
	return o
end
function API.FindFirstChild(self, name)
	for _, c in rawget(self, "c") do
		if c.Name == name then
			return c
		end
	end
	return nil
end
API.WaitForChild = function(self, name)
	return API.FindFirstChild(self, name) or error("absent : " .. name)
end
function API.FindFirstChildOfClass(self, class)
	for _, c in rawget(self, "c") do
		if c.ClassName == class then
			return c
		end
	end
	return nil
end
function API.GetChildren(self)
	return table.clone(rawget(self, "c"))
end
function API.IsA(self, class)
	return self.ClassName == class or table.find(PARENTS[self.ClassName] or {}, class) ~= nil
end
function API.GetAttribute(self, k)
	return rawget(self, "a")[k]
end
function API.SetAttribute(self, k, v)
	rawget(self, "a")[k] = v
end
function API.Destroy(self)
	self.Parent = nil
end

local ENUM = setmetatable({}, { __index = function(t, kind)
	local group = setmetatable({}, { __index = function(g, item)
		local v = setmetatable({ Name = item, Value = 2000 }, { __tostring = function() return kind .. "." .. item end })
		rawset(g, item, v)
		return v
	end })
	rawset(t, kind, group)
	return group
end })
local function pair(x, y)
	return { X = x, Y = y }
end

------------------------------------------------------------------ un monde : un serveur, un joueur, un réseau
local seed = 1
local function noise() -- 0 à 1, reproductible
	seed = (seed * 16807) % 2147483647
	return seed / 2147483647
end

local function world(opts)
	local W = { t = 1000, shown = nil, sent = {}, rounds = {}, sounds = {}, done = nil, hits = 0 }
	local oneWay, jitter, skew, frame = opts.oneWay or 0, opts.jitter or 0, opts.skew or 0, opts.frame or 1 / 60
	local wires = { up = {}, down = {} }
	local last = { up = 0, down = 0 }
	local function post(way, ...)
		local at = math.max(W.t + math.max(oneWay + (noise() * 2 - 1) * jitter, 0), last[way]) -- remote fiable : ordre gardé
		last[way] = at
		table.insert(wires[way], { at = at, args = table.pack(...) })
	end

	local shared = new("Folder", "Shared")
	local config = new("Folder", "Config", shared)
	local function module(parent, name, value)
		local m = new("ModuleScript", name, parent)
		m.value = value
		return m
	end
	module(config, "DeepFreeze", "shared/Config/DeepFreeze.luau")
	module(config, "Lockpick", "shared/Config/Lockpick.luau")
	local featuresModule = module(config, "Features", "shared/Config/Features.luau")
	module(config, "ProductIds", { IsDev = true })
	module(config, "Unbox", { PromptDistance = 10 })
	module(config, "SkillTree", { LockpickSkill = true, AttributePrefix = "Skill_", ById = { BoxLuck = { Id = "BoxLuck", Coded = 5, MaxLevel = 5 } } })
	local ruleModule = module(shared, "Lockpick", "shared/Lockpick.luau")
	module(new("Folder", "Contract", shared), "Find", { path = function(root, path)
		local current = root
		for _, part in string.split(path, ".") do
			current = current and API.FindFirstChild(current, part)
		end
		return current
	end })
	local upHandler, downHandler
	module(new("Folder", "Net", shared), "Net", {
		Server = {
			LockpickRound = { Fire = function(_, _player, ...)
				table.insert(W.rounds, { kind = (...) })
				post("down", ...)
			end },
			LockpickPress = { Connect = function(_, fn)
				upHandler = fn
			end },
		},
		Client = {
			LockpickRound = { Connect = function(_, fn)
				downHandler = fn
			end },
			LockpickPress = { Fire = function(_, step, at, device)
				table.insert(W.sent, { step = step, at = at, seen = W.shown, now = W.t })
				if not opts.lose then
					post("up", step, at, device)
				end
			end },
			LockpickStart = { Fire = function() end },
		},
	})
	local loaded = {}
	local envOf
	local function req(m)
		local value = m.value
		if type(value) ~= "string" then
			return value
		end
		if loaded[m] == nil then
			loaded[m] = setfenv(assert(loadstring(SOURCES[value], "=" .. value)), envOf(m, false))()
		end
		return loaded[m]
	end
	module(shared, "LiveFeatures", { On = function(name)
		local f = req(featuresModule)
		return f[name] == true or f[name .. "Dev"] == true
	end })
	local controllers = new("Folder", "Controllers")
	local ui = new("Folder", "UI", controllers)
	local activated = signal()
	module(ui, "Motion", { Activated = function() return activated end, PlaySound = function(name) table.insert(W.sounds, name) end })
	module(ui, "HudMask", { SetSpare = function() end })
	local controller = module(controllers, "LockpickController", "client/Controllers/LockpickController.luau")
	local openPick = module(new("Folder", "Reveal"), "OpenPick", "server/Services/Reveal/OpenPick.luau")

	local gui = new("PlayerGui", "PlayerGui")
	local screen = new("ScreenGui", "UI_Lockpick", gui)
	local dial = new("Frame", "Dial", screen)
	local needle = new("Frame", "Needle", dial)
	needle.Rotation = 0
	local zone = new("Frame", "Zone", dial)
	zone.Rotation = 0
	local button = new("TextButton", "PressButton", screen)
	new("TextLabel", "StepLabel", screen)
	local result = new("TextLabel", "ResultLabel", screen)
	result.Text = ""
	local player = new("Player", "Joueur")
	player.UserId = 1
	player:SetAttribute("Skill_BoxLuck", 1) -- zones les plus étroites : 46, 39, 32, 25°
	gui.Parent = player

	local render = signal()
	local actions = {}
	local replicated = new("Folder", "ReplicatedStorage")
	shared.Parent = replicated
	local clientServices = {
		ReplicatedStorage = replicated,
		Players = { LocalPlayer = player },
		RunService = { RenderStepped = render },
		CollectionService = { GetTagged = function() return {} end },
		UserInputService = { TouchEnabled = false, KeyboardEnabled = true, PreferredInput = ENUM.PreferredInput.KeyboardAndMouse },
		ContextActionService = {
			BindActionAtPriority = function(_, name, fn, _touch, _priority, ...) actions[name] = { fn = fn, keys = { ... } } end,
			UnbindAction = function(_, name) actions[name] = nil end,
		},
		ProximityPromptService = { Enabled = true },
		Workspace = { GetServerTimeNow = function() return W.t + skew end },
	}
	local serverServices = { ReplicatedStorage = replicated, Workspace = { GetServerTimeNow = function() return W.t end } }
	local delays = {}
	envOf = function(m)
		local services = if m == openPick then serverServices else clientServices
		return setmetatable({
			script = m,
			require = req,
			game = { GetService = function(_, name) return services[name] or error("service " .. name) end },
			Instance = { new = function(class) return new(class) end },
			Enum = ENUM,
			Vector2 = { new = pair },
			UDim2 = { fromScale = pair, fromOffset = pair },
			UDim = { new = pair },
			Color3 = { fromHex = function(h) return h end, new = function() return "blanc" end, fromRGB = function() return "gris" end },
			Random = { new = function() return { NextNumber = noise } end },
			warn = function(text) error("avertissement : " .. tostring(text)) end,
			task = {
				spawn = function() end, -- boucle des invites de l'antivol : hors sujet
				delay = function(d, fn) table.insert(delays, { at = W.t + d, fn = fn }) end,
				wait = function() end,
			},
		}, { __index = getfenv(1) })
	end

	local Client = req(controller)
	Client.Start()
	local Pick = req(openPick)
	Pick.Init()
	W.Rule, W.Pick, W.player, W.needle, W.zone, W.screen, W.result = req(ruleModule), Pick, player, needle, zone, screen, result
	W.press = function(key) -- E ou X
		local action = actions.LockpickPress
		if action and table.find(action.keys, ENUM.KeyCode[key or "E"]) then
			action.fn("LockpickPress", ENUM.UserInputState.Begin, {})
		end
	end
	W.touchDown = function(kind)
		button.InputBegan:Fire({ UserInputType = ENUM.UserInputType[kind or "Touch"], UserInputState = ENUM.UserInputState.Begin })
	end
	W.touchUp = function(kind)
		activated:Fire({ UserInputType = ENUM.UserInputType[kind or "Touch"], UserInputState = ENUM.UserInputState.End }, 1)
	end
	W.claim = function(step, at) -- client menteur : le remote directement, reçu tout de suite
		upHandler(player, step, at, nil)
	end
	W.start = function()
		Pick.Start(player, { Hit = function(n) W.hits = n end, Done = function(n, reason) W.done = reason; W.hits = n end })
	end
	-- Une image du client ; `input` : ce que le joueur fait, d'après l'image d'avant.
	W.frame = function(input)
		local untilT = W.t + frame
		while W.t < untilT - 1e-9 do
			W.t = math.min(W.t + 0.001, untilT)
			while wires.up[1] and wires.up[1].at <= W.t do
				upHandler(player, table.unpack(table.remove(wires.up, 1).args, 1, 3))
			end
			if math.floor(W.t * 10) ~= math.floor((W.t - 0.001) * 10) then
				Pick.Step()
			end
		end
		if input then
			input()
		end
		render:Fire(frame)
		W.shown = if screen.Enabled then needle.Rotation else nil
		-- Remotes du client : après l'image (elles se voient à la suivante).
		while wires.down[1] and wires.down[1].at <= W.t do
			downHandler(table.unpack(table.remove(wires.down, 1).args, 1, 9))
		end
		for i = #delays, 1, -1 do
			if delays[i].at <= W.t then
				table.remove(delays, i).fn()
			end
		end
	end
	return W
end

-- Écart d'angle (−180 à 180) de b vers a.
local function delta(a, b)
	return (a - b + 180) % 360 - 180
end
local TURNS = { 2.43, 1.98, 1.6, 1.3 } -- s par tour (Cantin 17/12)
local HALF = { 23, 19.5, 16, 12.5 } -- demi-zones dessinées au niveau 1 (Cantin 16/12)
local GRACE = 3
local SENS = { 1, -1, 1, -1 }

-- Joue une série. aim(step) = angle visé dans la zone, en part de la demi-zone dans le sens de l'aiguille (−1 : bord
-- d'entrée, 0 : centre, 1 : bord de sortie). Rend un relevé.
local function play(opts, aim, act)
	local W = world(opts)
	local R = { W = W, maxDrift = 0, maxJump = 0, presses = 0, allSeen = true }
	W.start()
	local step, frozen, prev = 0, nil, nil
	local want = false
	for _ = 1, math.ceil(20 / (opts.frame or 1 / 60)) do
		local before, roundsBefore = W.shown, #W.sent
		local input = nil
		if want then
			want = false
			input = act or function() W.press() end
		end
		local label = W.screen:FindFirstChild("StepLabel").Text
		W.frame(input and function()
			input(W)
		end)
		if #W.sent > roundsBefore then
			frozen = before
			R.presses += 1
			-- Attendu, d'après l'image vue : dans la zone dessinée + la grâce.
			local s = W.sent[#W.sent].step
			R.expect = math.abs(delta(before, W.zone.Rotation)) <= HALF[s] + GRACE
			R.off = delta(before, W.zone.Rotation)
			R.allSeen = R.allSeen and R.expect
		end
		local now = tonumber(string.split(W.screen:FindFirstChild("StepLabel").Text or "", "/")[1]) or 0
		if frozen ~= nil and W.shown ~= nil and not R.fresh then
			if now == step or now == 0 then
				R.maxDrift = math.max(R.maxDrift, math.abs(delta(W.shown, frozen)))
			end
		end
		if label ~= W.screen:FindFirstChild("StepLabel").Text and now > 0 then
			step = now
			R.fresh = true
		elseif R.fresh and W.shown then
			-- 1re image du test suivant : au plus une image de course depuis l'angle figé, dans le nouveau sens.
			if frozen then
				local moved = delta(W.shown, frozen) * SENS[step]
				local one = (opts.frame or 1 / 60) * 360 / TURNS[step]
				R.maxJump = math.max(R.maxJump, moved - one, -moved)
			end
			R.fresh, frozen = false, nil
		elseif step > 0 and frozen == nil and W.shown and prev and not W.done then
			local dir = SENS[step]
			local zoneAt = W.zone.Rotation + dir * aim(step) * HALF[step]
			local a, b = delta(prev, zoneAt) * dir, delta(W.shown, zoneAt) * dir
			if a < 0 and b >= 0 and b < 90 then
				want = true
			end
		end
		prev = W.shown
		if W.done and not W.screen.Enabled then
			break
		end
	end
	return R
end

------------------------------------------------------------------ passes
if PASS == "on" then
	-- A. Séries honnêtes : tout ce qui est vu dans la zone est réussi, l'aiguille ne bouge plus après l'appui, ne saute pas.
	for _, net in { { 0, 0 }, { 0.05, 0.02 }, { 0.1, 0.03 }, { 0.25, 0.04 } } do
		for _, fps in { 60, 30, 20 } do
			for _, spot in { -0.9, 0, 0.6 } do
				local good, drift, jump, presses, tests = 0, 0, 0, 0, 0
				for _ = 1, 6 do
					local R = play({ oneWay = net[1], jitter = net[2], frame = 1 / fps, skew = 0 }, function()
						return spot
					end)
					-- Réussie si et seulement si chaque appui était vu dans la zone ; visé tôt ou au centre, il l'est toujours.
					if (R.W.done == "Picked" and R.W.hits == 4) == R.allSeen and (R.allSeen or spot > 0) then
						good += 1
					end
					tests += R.presses
					drift, jump, presses = math.max(drift, R.maxDrift), math.max(jump, R.maxJump), presses + #R.W.sent
				end
				local name = `aller {net[1] * 1000} ± {net[2] * 1000} ms, {fps} images/s, visé {spot}`
				check(good == 6, `{name} : 6 séries sur 6 jugées comme vues (reçu {good})`)
				check(drift < 1e-6, `{name} : aiguille immobile de l'appui à la réponse (écart {drift}°)`)
				check(jump < 0.7, `{name} : test suivant reparti de l'angle figé, sans saut (écart {jump}°)`)
				check(presses == tests and (presses == 24 or spot > 0), `{name} : un seul appui envoyé par test ({presses})`)
			end
		end
	end
	-- B. Hors de la zone, 6 à 12° après ou avant son bord compté : raté à toute latence (la tolérance ne donne rien).
	for _, net in { { 0, 0 }, { 0.1, 0.03 }, { 0.25, 0.04 } } do
		for _, spot in { -1.5, 1.3 } do
			local R = play({ oneWay = net[1], jitter = net[2] }, function()
				return spot
			end)
			check(R.W.done == "Miss" and R.W.hits == 0 and R.expect == false, `aller {net[1] * 1000} ms, vu {math.round(R.off or 0)}° à côté du centre : raté ({R.W.done})`)
			check(R.maxDrift < 1e-6 and R.W.result.Text == "Missed!", "raté : aiguille restée où le joueur l'a arrêtée, « Missed! »")
		end
	end
	-- C. X à la manette, doigt, souris : même règle ; le relâché ne compte jamais (même arrivé pendant le test suivant).
	for name, act in {
		X = function(W) W.press("X") end,
		ButtonX = function(W) W.press("ButtonX") end,
		doigt = function(W) W.touchDown() end,
		souris = function(W) W.touchDown("MouseButton1") end,
	} do
		local R = play({ oneWay = 0.05, jitter = 0.02 }, function() return 0 end, act)
		if name == "X" then
			check(#R.W.sent == 0, "touche X du clavier : pas un appui")
		else
			check(R.W.done == "Picked" and #R.W.sent == 4, `{name} : 4/4 en 4 appuis ({R.W.done}, {#R.W.sent})`)
		end
	end
	do
		local R = play({ oneWay = 0.05 }, function() return 0 end, function(W)
			W.touchDown()
			W.touchDown() -- rebond dans la même image
			local at = W.t + 0.3 -- relâché 0,3 s plus tard : le test suivant est déjà là
			local frame = W.frame
			W.frame = function(input)
				frame(function()
					if at and W.t >= at then
						at = nil
						W.touchUp()
					end
					if input then
						input()
					end
				end)
			end
		end)
		check(R.W.done == "Picked" and #R.W.sent == 4, `doigt relâché pendant le test suivant : jamais un appui ({R.W.done}, {#R.W.sent} appuis)`)
		-- E répété 80 ms après la réponse (joueur qui martèle) : ignoré près du départ du test.
		local W = world({ oneWay = 0.02 })
		W.start()
		local guardOk, pressed = true, false
		for _ = 1, 400 do
			W.frame()
			if W.shown and not pressed and math.abs(delta(W.shown, W.zone.Rotation)) < 6 then
				pressed = true
				W.frame(function() W.press() end)
				for _ = 1, 9 do -- 9 images : réponse (40 ms) puis environ 0,1 s de test 2
					W.frame(function() W.press() end)
				end
				guardOk = #W.sent == 1 and W.hits == 1 and W.done == nil
				break
			end
		end
		check(pressed and guardOk, `E martelé juste après une réussite : un seul appui, le test 2 continue ({#W.sent} appuis)`)
	end
	-- D. Appui perdu, ou aucun appui : la série finit par « Too slow! », la roue se ferme, rien ne reste bloqué.
	do
		local R = play({ oneWay = 0.1, lose = true }, function() return 0 end)
		check(R.W.done == "Late" and R.maxDrift < 1e-6 and not R.W.screen.Enabled and #R.W.sent == 1, `appui perdu : aiguille figée, puis « Too slow! » et roue fermée ({R.W.done})`)
		local W = world({ oneWay = 0.1 })
		W.start()
		local travelled, prev = 0, nil
		while W.t < 1008 do
			W.frame()
			if W.shown then
				travelled += if prev then math.abs(delta(W.shown, prev)) else 0
				prev = W.shown
			end
		end
		check(W.done == "Late" and travelled > 352 and travelled < 360.001 and not W.screen.Enabled, `aucun appui : un tour, l'aiguille s'arrête à la limite ({travelled}°), « Too slow! »`)
	end
	-- E. Client menteur (remote appelé à la main) : bornes du serveur.
	do
		local function at(W, angle) -- heure où l'aiguille du test en cours passe à `angle` (1er test : horaire)
			local s = W.Pick.GetSession(W.player)
			return s.Origin + (angle % 360) / 360 * s.Turn, s
		end
		local function run(claimedAngleOf, delay)
			local W = world({})
			W.start()
			local s = W.Pick.GetSession(W.player)
			local claimed = at(W, claimedAngleOf(s))
			W.t = claimed + delay
			W.claim(1, claimed)
			return W
		end
		local W = run(function(s) return s.Center end, -0.4)
		check(W.done == "Miss" and W.hits == 0, "heure dans le futur : ramenée à la réception, raté")
		W = run(function(s) return s.Center end, 0.65)
		check(W.hits == 1, "appui au centre reçu 0,65 s après (aller 250 ms, gigue, affichage) : réussi")
		W = run(function(s) return s.Center end, 0.7 + 0.35) -- bornée 0,35 s après le centre : 52° plus loin
		check(W.done == "Miss", "heure plus vieille que 0,7 s : ramenée à la borne, raté")
		W = world({})
		W.start()
		W.claim(1, 0)
		check(W.done == "Miss", "heure 0 avant le départ de l'aiguille : raté")
		W = run(function(s) return s.Center end, 0.1)
		local step2 = W.Pick.GetSession(W.player)
		W.claim(1, W.t)
		W.claim(3, W.t)
		W.claim(4, W.t)
		check(W.hits == 1 and W.done == nil and W.Pick.GetSession(W.player).Step == 2, "2e appui du même test, tests à venir : ignorés")
		check(math.abs(delta(W.Rule.AngleAt(step2.Origin, step2.Turn, step2.StepStart, step2.Dir), step2.Center)) > 60, "test 2 : la zone est loin de l'aiguille au départ")
		W.claim(2, W.t - 0.5)
		check(W.done == "Miss" and W.hits == 1, "appui du test 2 daté d'avant ce test : compté à son départ, raté (le +1 gagné reste)")
		-- Rafale au hasard sur 200 séries : jamais mieux que la part de zone du tour.
		local wins = 0
		for _ = 1, 200 do
			W = world({})
			W.start()
			local s = W.Pick.GetSession(W.player)
			W.t = s.Origin + noise() * s.Turn
			W.claim(1, W.t - noise() * 0.7)
			wins += if W.hits > 0 then 1 else 0
		end
		check(wins <= 50, `heures au hasard : {wins} réussites sur 200 (zone comptée : 52° sur 360, environ 29)`)
	end
	-- F. Horloge du client décalée de ± 8 ms (GetServerTimeNow approché).
	for _, skew in { -0.008, 0.008 } do
		local R = play({ oneWay = 0.05, jitter = 0.02, skew = skew }, function() return 0 end)
		check(R.W.done == "Picked" and R.maxJump < 2.5, `horloge du client à {skew * 1000} ms : 4/4, écart de reprise {R.maxJump}°`)
	end
elseif PASS == "off" then
	-- Coupé : le défaut signalé, prouvé, et les réglages d'avant.
	local W0 = world({})
	local settings = W0.Rule.OpenSettings()
	check(W0.Rule.SnapOn() == false and settings.MaxLag == 0.3 and settings.Snap == nil, "coupé : MaxLag 0,3 s, aucun réglage de Snap")
	local R = play({ oneWay = 0.1, frame = 1 / 60 }, function() return 0 end)
	check(R.maxDrift > 20, `coupé : l'aiguille continue de tourner après l'appui jusqu'à la réponse ({math.round(R.maxDrift)}°) : la cause signalée`)
	check(#R.W.sent > 0 and math.abs(R.W.sent[1].at - R.W.sent[1].now) < 1e-9, "coupé : heure envoyée = celle de l'appui, pas de l'image vue")
	-- Vu dans la zone, refusé : bord de sortie à 20 images/s, et réseau lent.
	local lost = 0
	for _ = 1, 10 do
		local r = play({ oneWay = 0.05, jitter = 0.02, frame = 1 / 20 }, function() return 0.6 end)
		lost += if r.W.done ~= "Picked" then 1 else 0
	end
	check(lost > 0, `coupé : séries perdues alors que chaque appui était vu dans la zone ({lost} sur 10)`)
	local W = world({ oneWay = 0.05 })
	W.start()
	for _ = 1, 40 do
		W.frame()
	end
	W.touchDown()
	check(#W.sent == 0, "coupé : le doigt posé n'est pas un appui")
	W.touchUp()
	check(#W.sent == 1, "coupé : l'appui part au relâché")
elseif PASS == "trace" then
	-- Relevé complet (comparé à celui d'un autre arbre) : angles affichés, appuis, fin.
	for _, spot in { -0.5, 0, 1.4 } do
		for _, oneWay in { 0, 0.1, 0.25 } do
			local R = play({ oneWay = oneWay, jitter = 0.02 }, function() return spot end)
			for _, s in R.W.sent do
				print(string.format("TRACE %d %.6f %.4f", s.step, s.at, s.seen or -1))
			end
			print(string.format("TRACE fin %s %d %.4f %.4f %.4f", tostring(R.W.done), R.W.hits, R.maxDrift, R.maxJump, R.W.needle.Rotation))
		end
	end
	check(true, "relevé")
end
print(`banc crochetsnap {PASS} : {checks} vérification(s), {fails} échec(s)`)
